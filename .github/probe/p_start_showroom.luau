local PART={start=true,showroom=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpcLdB0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se98kFi3Lbfz;KAv0Vs;1=qd{PVos{I>MiwYMXHI>{Fh4C;<#qF&$=l7$A*y+;FlJ_%Up94HLC!i8`InvMiyv@prw>a%9J9%+}YM6m$qly6va8NgAlv~as&|svR78HjEn129jHF6nPnM*!*zt%=CK*hV{QfKu_V`VX<WwT`y!nL02ElDfD`J9P`M9MFqMd0MWtZE1w4?!2Pjyi%@QEO2Oc1xx?lnZPy(n};1Xbh<thM}aH3{-2*IH^91gcx5YbsMXH#)fWg@8KD=Tf@+jdp1C0S7RRYSwULx$+OYC2djD*5iYX4v?k$?ONshKAFq9Ehk^N6?ivB8|!-*?<@s*{VgPT;51Dm4i{eIzBQTJZKEyLaiK}Y_{7qNk!^+(vhs#AN^6<FHU#%IrmApkNLaX!R({tf<%h3d+B%hlrY?rjWgVbMe^`)B|styQc3fXF2+6K1tfH!I)#9Np<;AC76{hzRL@T!gl*A+2ri7EezsPXff0O#M@ijq^6)Tis*P1aKn7I^91y14-?YuusG|<BIfW`HRE7REj0CSYk9Ak7%u2~BZK#$qOiQkIc}VUdH4mw4C{$gj9iPp{1jcAoiG)HQJRO%wRAQp@ao6co0uV&+pbJu<9)3nMo(`K1I@aw)*L|W!H!T2kl=HuReL23yXhvP{=>rk`)F9T`dKTNc3W&D|f!%GOO2?Q<UQh+wy}$rjRr_MxmJr635``_H0~wsqKO=14cW_Uq6`%kCEGWS#AO#PiJ8{Cd^=C^L!fI{1uNsSNYYnuV7Fia#T;+hF;i7)b_{V60(n4E+0E-i<3nf5{YD2Ip#T9S8#cdOVX^_^vjb;1nsu<OkMWYn@SUglKN$C4|PPiV|aUQWkXpn8|$;u$hkF(tvugSC~RC|IKpuhql%G3L}p}p9yUBnBixzOshk|5QZ5rT16GmBcHIvcjW(_ANO7Hwjnu60^)pv-|TtD}JzMN!t$C)7Tb_$n@I2a+MzNym)Kqa9TeAtOd1O={?Hp`MU_fftQIYGScsDw)|sA*q~n)YrbFQy+Ygg1+ul>a=wqe9SL8<wxi(f@6aaAT;>Ufdj^d0c5~%p~+w_89s1eV0e>>OSNe4YF?6`7q?tc6Z4dGLK_TZ_izWKV1fv2pas=B074JRk+YT=?W|=}Ot(lOwtGD#d(v4`r=&eao0XW&KQUogSCo#4`i2q`;e;|oP=XdBtwke53RNRCgbzRg1y>;eE~Frm#S)>7I3a8^bGEOVOm4Lfc_<7Jpkq_xuM|qy6SlfgRqlh2*-prrDf5JUHUZXJmbKC{{hv2)A97=+Wwh>7)24lVWjq2MR4>A=F1*Rly)$Opvc_)xujRBnA-l~9LC&IkLY`(TYOhh61tZEr%Fb)800z#44@3Y1o?gLk50W;VPQ;%OR?)lm+6?PCp)8N8Ty>%<s-o%5DeFm?ZjnAXn&c9|?LWB|O2`5RtPA#0UI?J@y>MnHEvN7F250xjghWH*J)s~xsW2;T>1l-j+c=y}i`?&*p1n=sPRrx}eH}#|ACgeXS|%VO9TcPwy8)vC0|S@D-!>&35Kgrq+u^LG)(&Z8G#ZUYBNPy*f+*fY3J|G++KN*W`g~kwbQ_v;E`z943V_K1EpeAaskz%xNoh$o>#+%8l(r;f!g?uRbR!=U5s%MEYppp8l}4SYg7)*vBD<<4g2RbCSE82iI4ON_+G$&p(Vf7a-$di<r4`AB!w1L22Gtt;g)AZh8CBD%R#=O~4K@l?62QO+>=@1op@c3;xM$EkoA}bvr=|TJ?1m72WPI;+3T4cC=Lh>>ku78;ObvG0%RJXHLN{G!ulJqaq|jp~f)+}EMl{ZfDq0g^R4Y-G*g%RBosk#;p?6$9@oI_FwD|v@sO%1V42(^Yb&Mh*SduOO|3$RKlJ|2~7*X5BZP1w(KAFkb@4ck~ASu8<NdZ72S5hhn$U4io&ig)a#}B=aKIPSgMpNdjQDrn5?0P?X)_P4QFqAMfnfJh<(qLdZXz-5Z|F1^B^i1RTyTRA(v_AyhNB+ssIafZ}N7#<7?`_d%$LDamlbLZTsrwhXW0}sO{J!Xm%SEB=PV#3lUcd{C-124U#ZY`C1t47~ld1ED{g&p~G-DUB)>K<&hwe!?-8IeJTqAu@qtP%s?5HHFXKBZA8}FaNnSmUrK!|_@wy~4jHYn;ky4aZvMngM3kCKuL_?q20vvd>oTiH8ZMRKz{)sA-M)7f0g|G&-0Fk6u}nS3iL*h`t5f^xOik}a=6>FSAh!C2lR!d)SKwB0Q`NJ8;>O@TR6i0~%kTva;=T}wEskTMcR-);LjB_{I`(rl?)`a*f~y7-k5!;D+po45H1By^(WHr&Rxt8TPR<*~aNm$mqu(jqb48LIKF8#-vf&~WU=a=>gxGv|e=85&Fn3-xgMYv%cb5pwN}h!7h*iFrho=q)PFLe+NcTGr(-d}KHe(9>~&gmp5aR8<uvArGvAn#a|ysx?pLpwsEBi4$o-6;xG^XF-g)Q9B<kRfQ@kL<)I2RRrmvE<?7GT?MPO_l|4nqf@f!=wifLd)F0?ZIuc|_0F*ku*y~GZW$<EZ=+}-Dv!Diad|9+b+aZM9HHx@q{37|OX~w?u-8g~0cH^QBc|aeubq&D>;ndvfe0VGxtTblYC+9t;<L^(YyCu5D!G%LO=2e{ii*rE5*JAL0H@<>zEN_i8#42c9!~4Kea?r{vYZP|cO8$nBh8>lc3hujcnv#V7^Lp0S~|#ust`3)qP<tOM#+lXNIXTNc}TUA{Gyg#9PU*}G!7zFqK$CvdPkKc$}SJmIwvhEh%@qBAD-r^UK63XDi!0c6(SzbqC)k!+8mu+*=8cJOthQo8L86fE45Qeh*pV^BC$l7b)+JDhvp6)CQm9OJ5uoy4$0Egw}f+TE=waR;p~oVXPk}iN2O(<&Q(!JBOIx!q^p8tiSRNrj_C|zK1e?|WxM@Fd~PRoabHt#G(~o*FrrnS(uPQbjw%FOsRCI?qTI;CWAg!|K|mmbY~VWhA$+(`c89d2twhvg&jL0?B9YsYO?}Susnv6`GAvG?bj>I29CEXZGWv6zZNn2(WtC`nRL$c#feJ=&9?Jub#K*PiMtJVnRA9PAQ6X7yBi9J&V<aG0muaVKE7uqD^{$$1<!nr<2}g)+s3aW686lNEoYv5BCF8hF>#PED91f`>xecT&R$N=Qz>XD2ua36U>71xwQ4wJg$04DZ(;K%&de<p#^mbH7Cz?fSZ5@ZhxkQ?;sJ~xnBdV&?d*8gHrESzvRS{ONXf$IB6QNJ1cAQ2#Ss<&HC~=L%lMHsY5tIG2Q(Rp3m;CX`7-x*_^L5<VlIeT6ltMRU+}0FqcdpFe)oEz75~q|}ls?_r+xIs6=fXY43w#*Y@VbOD1gk$r=lq<TMGHY7=-i|~+oR*z99!ay&Ly%Vm5wXW&AnN?Ts)>D)yTLq@_V)%HPSJ>$Y7?!rZ8)!2PfoNg)DUU-@j<yC+2&b{APX>YMMqTXUx3J*LDjg>TBAnXEo7vPD6h<yW+DgX$50HzwGAIL0HXo$SwP1J)TY*<MA)iVvDu^%~LjeW7wrwR=R}zAEWo&pX}N-4a0wM#^%&T$d#lr+xGe28pdo!xU}<cna?v3UgU*lzA_}^2EsxjbWLOk`=Twfv$mb49j=|`kGb&ex9@5q6;5T-PF95E(!J*2?5_2}wtynvfAWmo7Z<R-xn;xV?D(}wd-7(#v}Z>U&B%<mj`?Vf&CV_Gg1uqW`2RMrc`IpY*As)UqlMNU>B2zQhzzFP{}TH$Ef+C!;(|RPeA?Udee_uC<-ulQ$x*`i&b{aN>x*w=8ngh~Z<E5K0`kb@yttUYpXtoydF+DBZFG7+2+9I*%8pO6V;h1^zFxb>v)e(BOzCsh<TmDvrs0F{!TEXTsa{3Y^vVjA@xn3xaZ)~6ckQrRRZr(P&p0JuSyM8jOo~Du6}_3Cy+QxhnEFQ$nkgqnx@#2U7<O^O)}AR!K1?H|4Bxd}*)M7|7)LoeJLVys7Iu}k&_b}!)$WS!VMrEofyrRzq??wmTRv<zBMkxFcM$Wq-RrpQUg2OH+D^Jjr;``=Ad`>*cAYh=$|@3684VoO#rkh3w{56>%*;4suA*x<TWr_;8rNjjX?ywH)Go%xwsy_4F}aNmZtTBd75iUfj5)O!T<LTFo1rs&4xMb=pUqAOMih_6d{Ned7|L_X?Aw1;NOL}h(LalrW7w5#itB9jtSL@hCqr=^?4LiCaHqTDHg`V5{plk8cy32Hm$@CZY-r5)F?x&?m1YdO_lDwefnYFnZ^pSN&fZb}wMaf5JX}r<>&ZUqT~qeGj@8>IA;h3CJ)JKwDs=DG&#eapD>c^c{DVnLyGYO_@fc)9Ax_<p2*I3m#YVzHFo<Q;wUA0Xj2&Mf7go)Xc;b~2Mq+ZUq$aJXR#SwvSCNdpyRI0-+R3Y86r~V>sCbkrS(6@A^YZbFl+x+@{~up$+TQtmgh;X(ge8MUg`q(M!{H&5X=upE=zu|kCPM?lgGOtoo|s=sy=8p3&wIv=6Fx{q`SH<_)Z$+$AO;;YA~YBp4C~9Gx{?WKgb9bzeooZs@jEl@$j$Ej>+&bRob6IF&u&P6Mme3FGQQL9mUBkg{JtBKe1L$MNMWX=$7Cw$;gX?2^%vFiDnrx3!-q_UhYs|o%jfe=`R0pMPUr7`Z~7*s-~Hm86k0T&i8A(6hwlAPx_6K9IkZ$0qtWjBHMq!l$ZXJo1LJA?)A-#V8A2%`QwnFl)5&p0|7V_@dH0J@PS{RkM~Bld8kTWNxzSs~2@>*<nApINCV)nx`iu#pdJbl6VBp{(!vex`+0byw@K8mh8lTxk=-#n=_Hzz-HjPqF$xl9ov-wdPp<|a*x=#vSzJu`_y8p*6opg3L{qmx#915ar7QSodQ*-a^89$oj!AUV`rPrO@^|RK-4GvYzgt*uM0iuE$s&{NXSC$P8B06};V9D6ffZ$L|9bB>JLL!gb!i7j|wfIz9ZMB+3qE5BML{+KkRiRVmP;-~4+E5nNd9_|JR-nWF-8R<HU}%t0dFW7G*pT6YqY9zvKv^SH4qycn3Pm*#Y6JIZhcoEn_|M(i;E^Vc-$m-+d+)jX?&)T4dzd}XK5vv>(qSGG&#ZXSMGI`?omZ?#R4T0pCR(bB{Jx2}K(uxf#%J+t$<q4cj168FxSeRP7xD&AfvyE<t(09<J0`VvRU5C!N-8Wi*bWMEkNuVHm6Ad&q^ock-eT8slM<G5E|fyD0lAKLaq<=7;O$kZ4X$b=igF-rKP_}g4~YfJFzPwN#$2r+7xhA&4Rt_7RH(z@P=^B$k_Fk)1+p%*E>w+lr?na?`JhZhCe`Ev0{#X?`{P@-pe4IKz6^OnbX%BjCi#qbq)HxBif2ugYfOLp#Xilr?MTr5xrdK3%&6mb=-4Sm>sYme9;2Jl!H14AoRA_bT|QmYNwE+`X&a3!UHlla5DYc=6c@x^hs??IJ)H0#HaSJtZu1x`&y^DPDy6Jt^o&c?Fq6frh>+IgNED?C+MuZPh%0D=qBH`9N*NUrP=XFF;P3EbgjotISEYbLbhG2jEcQDOs_noTW)Du<58;=vC}ana0ShV@oZ`dykT<@LJV`IuDuoLk_>#{EWJ({ur`t3-XVXc3(jRn5^7+7nN&qcrKni^N_3V8Xmrfaq&KpLCEigd@I;cQs7u(r-@WMaZr?=EPwFhI%X4x1E#)q#N8h}hHo%sd2J|c|wL~vA2L^O_8Ik3^&&P+!2Bt%E!xKPTabIumChgndSjM7oJ?Mg{WF{vU(Fj|4qt)iufHegpvY>H@6pj$*&0eTWwv}?m%t=HnrENBIVVv<pnb49x<qtOH^_h1EQ6)7gY53dT36q5|aq+J$UF{vq)$)bEps3+MX<xxvwBp<H^s`03#)yss42mk^Q0K-rK92yb{L^6>;ps1p_2UO!s6Ua{_l<*|TLof#^1&uMrATS^TBLD#g008LfiY-PeUaV&6Qlo9;gVy0ygTFk)S5^0Y?~Usgx3YCcv@Bh8qv}jN$CFOrHVs)Cct$e8HBA6)7eT6P{-y>$=M(zMG|CPRh!5D``~25ObARbq59tKwnY|f~d3kbmMqtcsqq3&O%|=t}rQTFILdBh>c`*+6$mf6sw(gmR56<U&niG~YS=(?Vx@Rt|Nvbw-OZz#-uu$wQTLo1FJ9O0H5Xg1uw@qtgGu$*Ge6~+l91<Q}v14<P><q7SLohwkt76p0UDJcwzbDZ1vT(LZWg10>Rk$F|h+OUPbwOJ@W-Y>!hS_q8XMJFeP<c@4Xar0p8O3fcQC}$uIwfGfYrexgi$dwg{~|gXJGv7U?GR+IFyvPM`eoUr*MQcU%dSFrrmE_h`iB(I4e&uL*PrjUON9F^E%M*o+xATCg)&U?9#HO!qcDTXDaGzyEqM#>Q#iM=?FKXi)a<M6wrk=qmR;{;<U2+JkIs(vP+R<Ux@gW2Xn|Qwm{!~s@)-x7H3W6nS3?OnERnvGyor{p;QNRBARFH_GWUp|fL>C^DDPz_sf$MiGv;s8bG&aR=G-?5K#2cZ;BiyrugQKRjtpJI31@>BtK9Wv-kwjIrgd)KYmwV@cW&-uvFJ2OP(EnXyZ7SooZ8s#tSYY<=X%N$HSCA-OhxqGVBxtRNywr=%jVASI#HZ%`;~SO-v{JH50kov%qeEiEl4_6hm8F$j`uO!;*x@&>TU4v+M$)Iyd;o<ZK_|sVUm&3T5aw#c9(iRbEvR&XVoZE#l%#zBD5i+_lZyrz5SUhId`|_buz^gU7V>l=Pk^2OH;bMQe;o&QMM&&<1%iI!4;<uWdCpt${$4Y4Zx)&|0fl2jmP^KsiLSU{kdm>!rsyF$cccS^9H$Ri3FEiVWEws+8{^6uxcY8J40=cbvVCTk0gIx;@X>bT7wEb+*Opt7!XGQSQQ6fvW?26)3vF%j1yi;P<xqzGdHtE*>JMo?E*~{61PA*BsCZGVh@bV)hM>cr&GL;id<KN267t!*n?^zgPcks`3T4%(m2I3nGDK>>WM4olnuBp0BtiCe(F5$rcjo2yFGoVd(^RUgUhUTsG~_EfW*e|YJDwAYdiuo#$B5W$SOr;Zke~jw*9HG-<|+tbfCIJ5x;{OiV8Gp7s6W^G~t=5RR3TllP#hLvy-bZG?hPW2FTh1Rat#<r((<Nn<-oPhhB8(MufMC$l@aL<`6g@#K;1L8ds*M4Xatf%r(_}@>H}F18vRNcaYeM#4o_apyLt=J{G)$BuWy>A&{cE$emw1>3O5**H2Qbc)5Fc63F;TRCExr;pnVznibH@a3LT$n4ewkt7m5J(F7aoZK2O=g5U!ra=tza<<u}smP$mYt2~zt?fY!>JVBL&@A-SNWxBgK$iWNZ(_6ASYyQYWhmtgqR{T?UoPf~uV|aFIomF8TeiE+hDMZ>BKs@a&TB`%)X^Z&fmADpE+xHG^Cejmf^jGS+6i!Bu<#u@;qurBq16*&6C?wb!{{RrMMN|@1cBwBGpa+jI4dZ&`#Q|Is8L47@<+A*dmY*v0bhep^g&VBoj-K{lro)m~_Pue^vU#5Lz73p88;KnJNrjK^MTf6^q}X6P@O7_BuyLa5v2qUmBu4GrZP8G{&P&mXrDH(8MArBnYPh2({~mUkqy)867R0916J+2UR85!RR_+!6SOImOv|p5k9<LUxl>~9&1=U4N=unCDC7Y?vH(tinbcUmB5%nbSTg72ZLF?YWiZKlS1WbO5v#a7(G;e)$Yp9$+ehFIpIZjk+(vT=XwFT4+s-inSu-(aW@-nBs8tb0_kx;g7zL)TYlOka_y-vZV()Ua(%fXMXGm|Evo=N!`V}SmUF@((hSZJ%cPt6F?x%N5OR<5!%qE)iP{=CJmaDNJ}TxSBB1h5B*Iof;(O1B~J;c8J&@O`4&fv5?|vi7u>v@f+7Rh{i#>kVbU+0<3;T9qX342d;^&{u<Ij-g06QPy}1#K-^|?7ebfAA*?>M<Wz@8aS|kMjQ-64f7{ZK58Q{A_GAAEf6u7HH$qrynD9-5me5pp_+*<Q4j8_RZEpeN^abt3kn4o?4_M)#t6%yiNIErc2`VC%!WM{*L$!2oVs6%FOjev;tNY?qbH<!ggPuBRgpYF!~j0cy_Ok)sRZ6m?$Z&$(90k}rgcEr9;r*e{(CTNHR|sbuon>f<ucL}pJk(oniDm5G}TIr+Wmh>Pz5`F5S2Yt-YHKE_@vv+!AwIZozEWYX#*@5u(_X_w?GmpI7M3sQ(+*v_ua3ykm{yzw-83F&Uo9RN#zO1aq?!>y6hqYzjf$2W346gg-T6Q)``FF29DFTuC|Em`#PxmsR&P0f<nIJwx(P1Tks6b><=Zf8~)|nOF%lq+4~Sf|JVt2Oz_fR7wQ4636419$03|nq44u1d2Qp}ps6XmgSF~sUo;I+t38Raz&(|lD;+co2e4`QD8NPNF<ZQ6tC!)zxE*%HdPkmc6Lb9lL{)wAf$WQut%V>*DXnG=OiC|#SPw64h#${YJ1>d*vTpllXXSW$;Ne)PfrCf?WyF2V`kuG*9nrrVB;+_t5&Vznd|pkgM#M|i${j}D1t%ma27OQzoXwpZrSGihEy_DYwNqi74Dv5vFjKoBQ!cJik+?v^>F0t&!7xMH<M#iI`{BuJ^{AJF%gM_%#?@1vXS}joYUHM&k_Kh9Oq9^l(1Z@^pI9z1JrlfaBFjlvVkqoV3W4vu@y+IG0daEfQ~wLd@%~9>)MTH3-EwwyfrUXUV2-`UX1}xmaN3(ZRe02O>HX-brGe+KP)+93)4NiFT%f3_gC$~Zco@AY;Z;Xl{P8xL>WlO6&%_VXF{atXRP~Aow@%@^kGsk?5>b|-M#ptK&H8N++ZCCQO3*IQ%c&@wooe`4a#t0@QR?C@96;FcS$&)0<<VOK>xhfg5r#G@rz<i-8m+<mS#!tsb<o(!#-xKjhmiApG19^B@;H34kCsQo))7B%oBHO7%s9!jSk$y86gYHOzXfbH4La#T)%ps-XmKlS=7*I9`IRhUeW~#1V<=jZ(o!m93uI3@tFQ-G(Io@1gaxvhh|zdGDeETN+FB)hXF!RE>ntj@r6oFlX|}k6g+;kO7}7JY(0j+DbdU~4V3bDL1Q264*s|{MhVA;l=wpT=1R0VqR;}Jy1xJgR;!6o&<!q>fq%XH0Mt6=w;2s`gyQb;Q&RI9=d9Ez-bk?&cFwq(&C~=xt)R(x>kK)7fjRL>G^L|N#@4|b0cj+vV1*S`)85W;%=saV48CLTu&j=9>V7dT(fsj#K3NA!U?e%__tu($g6y*?cR>t^vdkzSq!{CX^h*)}0stmc;oP#FHs5@$Q=gEi*P+&4_O^AsZ*!>+{NYoR^XiisM4BzMBkrz=-obq3ZQQf;UZeE3XfBa(c3t?EX(2yd+qsFXvz`>M+?Si+CWw<-<mkFkUq_dCYDi>J~xH`It6jq{)BlxRf{Jpv<<M?e!8G#EP32fs?OVx{ThH^qkF6}zsxu;rT(6}cU>;=Q}^6415T&%-(vaq~oh+uKVO$c{hUy#xt-2@{&VV)sL)*ubxIOZ&-YnWhKkzt-dp~lfVNeUa$gVxs6|KAYf@K%DAljtSiWZo^sJNbA>8X^!zs<7R+#NM>@SvSV?g18wm#LpZ4!()D~4HX>;814zIV0i{I%@w4I%`w9qlUbpb(LH2#u&3d&4l;GsO^RhQ^AY7RHp|*jP@>?YOOd@M>j7x`IQk^KnH&EEVC_z%fe*pU)ma4GfQkvm?3LO65iE8vILwD0zjq8>Z%F7^U%QoR7C|{9Ah%0$xk!C5%2Gc(9|)=UM+FkK34O<Ucb$#vwvBKS((?Qa$I7JGov@%3{5v)`!2$?{krnI}qQ<k|x)ugP3YP{3An_mtA*U=n@-p`g4=Gs*C>|oly#Ao)5-eW+Rag~*LGE#mO{b%tHZF?UX}UnYZh;i}223`{yi+*UjmaK0S?G|`;7R*1OPJOvU>+5Acc3AzZ`feu8n8(e45yY!F_MwYvcaj?`U~Fc1nqN_cWH^Yj|#`uQjGPEhNGM1+#(ojG@Jl{s&KisFv4$aSF<`wSXXYtowD02!c>MWPDdJh?YT_*aQpd42}gB6YT^K7tCD}w*HG^xd2;0X0X?1nyi{OIJl@0azn+gktg9$udPXbIj1Qh5^t<}zAkQJhP?UNRiSaB4j#*N>DH^l@)W=+rQyI^N)UDz@3&eGrwugS)*rJ~E-BW|EMAz<mfJaibJT4@Dh{;29^<}Uvd!l-&5{4DH6?#F6h<xfXtFcjLA}(3vWs)m*Z&BA6dIUF6(*o{65U;yt?}j2ZR=lhL^UmPlwyspGn&?y(3R*(M;vX~d-8W7a)aruZvC}6uXpkHIi<3CRlJsv>9~aDaQE)<Ql3G7OvaEVMPM?r=v;n+~j`2A9OgrdcW#^oZx=sZ#{8FX_vF4zIAnrV24g)a&s^bM>F&<*Z=8V`nMtm&JMl9mcfDwyyf4MCYtA^xgq-s^MjM|hlKwu|~;BA>9I;lc@m<jqIi`JA=Wp*D7mJ6*D;M<iS7g`)&RC4p^?Dwz+|3wP%2XZe7(LYp@RrJv$aN*%Il$2JAcYRkRqjqfU<niH({Y|Y1Z8fq0H6l!|k?r(j*<9H>4KQ&T8I2oASB*tWa$V^C%q1w%G54VjoGuXxdK+X911xT|>8A#x?U<#~B&|7`5+mq?bGuLJ*xE~m?j%0j+mGg>p8ZPYVz)yA1Mj>2zsV<?&jNT*M$@p~Gt7=okPG(ceLhM4nHlDO@BCSLq-+~4s!w+kN+9IP*ztEAu)qQM-TiI#w@b*Ko6`lR*8(H`t_<VP2YsT<(#!MIx?o8ZTF9}lE_f@x#&yJ%4qurseRuW9u9<OAt~JmAQ_^>*d4*Q*k7l=~_?35xx^aK^FB1xy$`Amf;h^mjxcK0uKR0M{LbKt}^^?3z%&S_L!$<@cqS^FbfR(LIW#J{(ElxD<#$kyMXsL*Cr+AXB%a+Xz8+BTMbJR~EcG<FH{NEJz)*y>+fL#X`CM0bkqo9sOx8@PH4R^9AA)gPVj?KEzk)tO{spClq98ozibDV^Zjd&2G>hc$g6ySX+@RS(4Y4Lqkut0VwL%85|L29+89I71Tu)+2rz@2~wAuHUG6x3491TCcyE@2D)uL+(^I!x}+TJuBEVC}gAukH~|IncEg5Iy<rG|>ucaSm7>d0MEB)=iywRNH!(@zdH5RmfiCh#{5oE7~0qT$X-OK$SY+a&$iGc8WJDw|%IFSep`V8QFS{tT;RjICB<NR0*v2S|@+JDog1z6a}FeChf^k#Q8)KI#I90&oNL0FDbX8j9*A}Z6RDs*CSP5OqW&-SmP!2UOXo28a3e2wS-EFuY=}Muz<AUC%=wdg!05M(_X)Fe4ScCi>oeAnJeNWTvJaOi=Lk-GQTUUP|n)<tnK1U;MX5Uz~3H5fwX%LF;@OG1Jj-#ympMb{=ouXplGp>EXgZpE3IX8cSMLMrnD!d@BR>>hl0}U2H4nX_Rk1u=g)G%I<0ng&zEV!K`DzaIXi(;PRKs(QGMXzggjL^-h$=isGZ9!D!53UofW`HlMjsdl!P^$VBk5{qFO)ZN7!EbiZv|28HyPL@<ui$6%S&(rql7lus9&%3nyxwY~g*g<l$jpSG#5qU5uer<+vFxJQf*VOivTtyPpi(KN8jeHeQ^5q8E?ixy>I&Ujn(m<}Yn`?bi;(wtG}~E8R))QRSc4@V)jGK)lxmSNMt7`<MS_HWe}CE(MXO3Dr@NXr)}iW>E(nBlB})=nwCD?@`-kOWee;8E>-O9B0L6MlqphP@M-vB08=}X<>eX$~dKH^jYtniPvu}%@BcBC|?-|R2&?W7q*R_a)RgXNkjsqmcmKJ0|#QC;cN~N(2wBwtyF5AW@49>hG7?s)6;jn5sSClP=sGZPDCUhbnMfrflrhhQOXPUNa~xKHQ00dm;GFTkAzh7L4FwMSd!1D7~p77zhSfW^Zhie8EV{j8Q&vH<OpDh2F|Yi8>B=|DgyS*n&H}Q%makx>Kix;2ipV!S#LNtgKb@rt2T*TjexX6sRBjzJzR?0?-1D-WcMFV1PrgFOc8)G5|(mMdOhd3rM6s^Ub1x2_+bLKJ(6F&bi0OFYyzxQfHrGem23)9gP`bpun>+_dscN)Bp&a4xl_8@za4%ZWm3!O0Y*XF+DUK0;zIwMZ%gA@cd0D)`Uwd<WMX(RL2~N?QSeON8KF)z+yf#UitQyaaAW#ZA7}+csi?erGH~ApwKf11%FNo1)G*-ZjhxWXM&Y$W!F3yq=q+>^UhU078M??07mUv)O=b9&Y<@_b^MXiK%aF++I6BI5mt#M;Ttv+60TxMA(?JE(ql0IPb7jy<j)yEuBu+FkSw#_HNO34E*oZ{Jvgqp5#^D&#gwh<$)oA~307`+FO4>@xwxDD14TfwXYjgp%HLB_d#6k=6GooLrz*CC~R)kI+Z>nsLE7VyDER_8m!o;ykc=};jR#8U3^MZ(z3)VIG%5Z%~sA;{!%vn{<7X~adO$_V^5`9m6>U%NX9~x+2r6}<ihO?PN>K9wPH$YHK(1=;`L6_pWp}71<4v7&&DZKAL2oW--B2cM^4+0RZd*Q)vLYV*Xs{S?+$=!qF<l6~@g4&V!8mi%4j{Fhq2#8sgM3<uEZ0hTfiqW?ol}Wvrvb&RUfef8{doc_XKEKX%k)jauB2|WP+zt4b<c-lcEGJLo9Njpgm`K{tdroe!06g@=C{Hl9P~offg=U2VT~R{zJb7|uDMSG-Fkif+)1fk5j8_-G>~Q2ebIBk86mPcyyX4t=L|NQhK;lm=>Y~W5q~$mI$2!33ejR!xfx;A!M${%pXfYMoLhV9fYtEUZa|Wwcg=K15Z2GEV6E3?k+k}u*S}SpJTi4;K1Z`YGiLa3ipVWB1@y~D?f&pMg@seIl+uk1WzCl2{F%)oNSYGj({K8SmHLtzXu#}WK5be^0Qg2<^uHoJOp$MG$Ff2a|7h7+NKp?jbwpwU3Q%n69;Qh0X+VgKB5naSp2u)ryjB08+bq`@D0Z3O}07>BQlB*b9l$5z0kR4R3a}vmNvqixS;@D!)vH9QB#KRGoiVtG2*77Ru(HeLI-)x#~0MvWyYzoek!Uov8f4)Lxfv+`_noQLzA04agt~Mk2{SM*3<Mk_oQyweblz{;-bf46(gbUoeZFhN^Sot2MdHpryaFhN|x&znwt9RxFz}ue7hCi282ovN8`Ul)U&{yi|%lI@9<_-6>@CWZf);`b_D>iwZoFi99yx|j5<&W~ks%}b0pm{L$ynY1`!NBv(M~0x5=7YaNi&;M3(QMD+AXi=X*qgknALZp@F=?1e@+fy;q-;5sk}~p)jPevju7FXMBMY2jl}<<uFPF3Wxn0Rb5F-7ki>leixp#$)1SI`sbU-@<OirRmmj$I22opD3{eyV%M1)mIP=u*8vR+jxf)nYw#Q8YP5a2}(PzMwFVGyMa5@3q;oM200p&-+ZUaW0($PTjDr5_~5)DMu|hfrU0F_{FU^1YhF$Y`q@sne;E_5|ossEh0=Z!rAJFM+BwVxkp#iV}cr)9sB`5C&_;>Q<164eo*7VAt`y9z!Al28nvcu~G?L;LHm&T9BN7z=QwY5Ot||Y@^OYht@;2zQtTMYyKbd9k6rf2P1rCSPhUclEXq4eh=={$OwbEyyY$VIuQ(5i5cXs2)_M~f0oybNO7Se<;cafvqfbI(lo%M37S`rW<$or0oCqBRSMV1*gV{(!Hoj-RERIB-JIwc{{Dfa$=#rRYp1}lfO^IHrZDh;v|cjoicMU|CB?}lX0lW2axUPXV^qft5C$|o(fM|#vUC%BG;tTjBoaB2G*knyn^O+Kn)NSRZ{cuO(B=*01#UbFFy@!jcy{Xvx9;dp$!7Y7{#f-*L2rbBu1-U8G^GUPFHvV9HYJMkNi6P#<UxeDSAoVZjm;35TDLpMFMWb`u28VFT8oOAZ{EGA3vgx)A8r$R=ReBXBSZ~nM@AtNtbDV6d+wzZf^$Nxbu;6WDYQWYg*aF;(+*`Bmqlbi6ZwuCn`=TLbpbv~Uu!*x;lI}nx*Se`3KY+W)`-?(@LEdoi@xeB3UluC9bhkRiR26e19_M57wS^$)B<3j<REj0<_a@00BX*RvQ#@{^G5Q*0<!ePA_Z!gLxeKYmE2cjVlV{d3f}a2{}t!Z%e!;5KCptJ;4_^j2Y68w$4td5POLwMrQ+Pp#Ad6EA;Kkb*ao#|2p@%FMsQvCn}y89Y_p`exSZz%dVCSNY%2iU4F98~&H#v!iSmz+QsR6_l5&U9GR#&AjmSJkqUeNG^A~+wzXa!<nutCOh*w61)WROyB5P*;95C&EQur5e@m@E^r>%*&Y<P)#olJXms;$qhOS+TmjPDORnCjm^r#18*%}H*APJn24C|=%ac&J_`yaz!uBugSu0$vU&JyR}37O@HO(^%)7>B9nXYc@9A(xfx>r#%u{qYSrc6excz^XM&qMSqag|Ly7F0FJ+F8I&aL(nu6|gZFT!OUGc%Lb+=GkV>y*vLU9y5&>B>e^kzWQ1*_TU7(CGg}&!{-iMNZW^h8y1kGu9h-4!kR>4tsXw*umnk6s!x>^OCVO?P0$U3pCC*!aj9`%ZLtv?_Nk69MQQ3?<*nns@#y#bXVhz>z;*s-}#!!#>{p#8((b%~3&vV|{bm0e!|K?Yt4>-TArH6vr}p0G4Rp;Y^ldYoJnQ1f&PfUXa&suE4K41-0bP775UU8$I=uBpd+;a-KUB}m<y+tP0#!}WbjJ^B#iamatuV3k#Dr!j^a2GXkBHcGf^#`{O#_VUKrn>UgOZ3Tn-d|5?W)N^JCD(9Oi9*h`RNQtqS(OTC|irR?IoC?qx*{fZT!N^lbvHa|oQ21iCyxu40>@>*i9@36WQgwM-L6xN`X}Bfa^{#5BS6PV5W4~}q1!{fmO|QGBB(>jz!_gsl;Y6OMIk405#v$I1;1VivMf9-4eGCqQoRW)eUiCi=-qNs|B{Q-a5}MoxBmORstLWUY96Erd3Yh>%*ZQY?0;)<TM?p9<-FP$^Q>Yp{rYbC*{#a34O;R4uOfvmmNQ9i$1c-0iv65=36bpbwF#!aZDhp$k4&I*!+1(WMyM=;m*d}jvc_?usdtIWYA|{@x)+wEsa<k$Yn|2#^f&abPb~PJAmYJ#(j}EJA03spWOD;uEUHN{5`6Q8Rw>G26vvNE>u|QIl43RFLvZ;#ry}?~q4Diy`qP0$&vr{izAq<5!qn~T|;&WbaP$FQgYATNgG<N0F0=`?+eV+~7oli$al+tzRvuXRnf5h>fNp0cbzC=mj_0Pt|{n0P}q3W=J?moLQwBIWBP$%6LwpZ1E+==`LL7$%*>jhk-<R_o>VaZeb0(}byZ;ky-Zy^B{D@^78v)viHnOI(?E~t54b~bEZ5Jn{^Im+(gFL-Z<5_p9`>TiQ0k*^H~x9Jl;{@^pv-<DboT`r|=Mnasm-Cvc+$Dh5^`GWF$oxb?-u9%ywCj4OKYP|#YeiCB;Ptae{=o3gpafCX$Y-#{rV@gaBUL&qO{q$%Q;%4rCFr#$g<a)}(_1N1?Q-Bm|@=po#1<5|BG`*an<_#r9JZ}bLwAB{#M)UDLbjgPZ9owEX2(%$}A_1&TWv4Z9aEds}HVBYp-Qu21(4Hwn0E?(n$7bhc*%=hqyH1)~Y+;(Pd<d0SM6yPbD%|)H89dp3y%DYw)K&4(TKHXTj+}05nWgtavtVcV;bPz6Vx<Uz;6cB_14XSK1{@6x^r$_@F~=~_y|kB79Y<VD0$9rkM5npI?|Uj0t6;s$z3*IpP>F(C0&4Tei6VcWv(zv9LuJOj?l(B<4@RGr^s7=;m>S=HmO!{vu)x3K<Juio3q$T&k`P@OXYetyP%J+SnEkXqRtwBP@p96CUaNXzYig&Bw$`;F?BKsVzOVPEb*?Bxp?cLjTGy)4IwBXJt;lJ>H_U`-FLUj<;**)yc}mACS*=FGNGtQ-MC+ZJNIaoE#-5;jOghX3**e#DUtd_~x-)}u{m_B28V|<Y&o8&OS2%J?nD$CosFZP)UwDnSC1n}fp@PUDjfJ#XFhOv}(vvN=YG2Vl$tqR;@Y;z!u9BNq27`(MnPl1h21cabKOjbHKP!zD(2hcfphD#bIK;e9kD`Y~O)+|D;YnYrF4HmNMDHd>#}Z)^V#1=Vyu-}Fw%{i(lF**J4rW5P{p)67%BL_MP@?_j_3ju<(oC=G0yp$n2wiMB>FjISDhJ$!xHbp+u!;#T3z-}{$yhpz!%(bExS6XDzL-E>Oe`9iAMp5O`cf?)^V1)2^2${>s9Yk%@$qXkKOYj|BX5H*k8gy>YnW;zYS^;`#dV2cZb-_*$)8t4ku}0Q2E);2Lqrh|^v^_#3p$PcDUr(WgTu%LYm`c4aG@W>5|!}qleD);9c5k%w^)2S82^jscs($z>80M};n{Na*#8K}as}7hniirHuA*I)7MomBDlFa-9lq+4A4D$MtJtnAeKbTj6WG-4anLA~r)7>A)POme^1hi?k)b6A>3~s0F(#&AS(JeM3u@=>RSTtZ<^@6EZZlVaodhgpf>wyfln-3&Q%0j$&+A;i=%y4ILTSm^tTEIR-NGyd)Na%M9slvCHgt*_LwN<q6FzqON#mD1Z~3CEJpyN<9Lj=5K?C%~a3LvKO&hP`={`@7WyAyAg$LJuDm#0UgZk*}ePtQB$(Ze;us;xj1^{BtVsf>C4`!fnb?0p$X#Uj1aXCp~aEq(ZOlYjF9s2i8Q>6ImBda!*h&VK?WMfbD(B1T7!1tAD_V!MOdr~y*UUOjP0*O3YJ;VkY>GhV`Q`X749j?7cQ3e9^m3Nx|jL)vU9q!;y^$XMiaMqZCCV^!a<4d4C=L{hp>SHg?dCvKa_Cg0=Gky1~{{3AY9zh?=!~q=lgywF*iS3spZUi&ub&RT7-j3V3*XLc?;KwW6*=C%uL+V(fa~RFv*@T7oH}&ATqw(YVVs6oQ0EvxYtkt$AsRqP=8C~hz8>M3vV$nt@894WjldYzEE#mZbzKI8-sK!085mf|#tws%uWe0L?G9+2ifpa674o4cu(Z1p|Lh)HF16@1-1S|jCm7I&30DBD45~vwG{lrvz-cu-8jF|d`byo7VCQhF%H$k@)9o7UPC9d5fxL~dUk21=ei*Y1LH7XsZI>k`Njzzu&z>QZtf<$=Pd<Zk0$h(2CQwKPouv)F*%lf&5TgDcP%u>#nm<2qr!#A{^5R(kH_=D`kWrHd$f!MSLPv@2L_Ylyl0FF<y1L3ruCF=RsqTgx<=Xz(H{s>ilPvmbW`zV`{rKe0bmEqov+)(g-e4bwVO<LrwdR`lF{OaNRp|5M|vra#qd;Hd-`83u0SV`nn#bdbAwAE*p2noUIj6LW`zVkxVole3(o&wvxj{>AJI~NZqr>U5v1*SSaLoG#t>YJfE36>n$%&ayEvUgJG<`8ev7IEuHI~G(Q<A-i%K=6JA-?27wJ+Kygm}iCU0bu7>SZEo^-JPg)xqU#9D?QM}`;Y+;{eLhC5#Zh4f}M^2MCt|&E7F<gZddECz^zzp6^_)8hD$}ZB@yGWg%ZEA$%yAMlvxj58cbc5QW8OwmNEg|=y~`{+MZF^;jZ6fiEl~>+(4%MgE4nEcL})4O!I0;j`&_%3)tJU47!A6=^p$!2DFfl;k`H?aXN#}kJV>^lxR1pn;o<zqv;Yn?>0v)8lZp+WE7jb2LmH$sHj1I=+?jw7-VIQrKme$R{%@-dRmqpdv*5l`XRX2<D+rZoq#klg7RWY4VFd#xUyIl>+H$t@|Ne$J;*wfc*RiRyoaG+6ni2@ZE&Qz4WnjlS2ay6C8vv9^hY=iiJ{hxObB&dRt>H}G6Cs;;j$nZRz93vgEp(Q5u|};rzF@5`$sRrZb_Z2B2~jqXBDAgvAc$XD^<tb4=48?GyX|7v!Ew@Beo)gZ1Fs0##K#FB~I#69=VUXi#fWJ3e!iE-clQ=<`gvnfEt$MFNL=a+5<LfD@6L6AZTZKDmC7JEL$gN_(ES|13KMRrSf7!_0U)uK+ftUCZi@S;)vJXuDiF&g^gT1me554CF)hL5Z-UQZuz<7v|R+4tqtfHm)5{mb$fQLq^0=B#P#K{28wfl^QkHfslKwPnULyI!I+5wcJOE%{@ckLFfEXV&Y!{Pg4hr1SfUgJ5*4&x69TuC|4`bvZf{hH0lW1)3ZJ#E98L>QOzygIEuoOdk>Ki&7=}bQ{8PvIR4Kx3Eux>YngrAR*-|X9+Z_!uXe-$1;+u{}nSF)0I@(^6Na3<x3NGEjs`!Kn&D}a(FmW2TmhKg%17?#S4F{4hCk;rY3^-VLI5wF*V3j_QLkU=K{rp=uwxlWQG>S&|0GAChYK1My6X*OO7Fx|66>=H7+5LJSF&0~56`HGSDBj)%NWhNGK}5wsISn?R2A*i<_Kd1SPYpp(B0B*Tu&x$ne8m@fSCS~3;6n6Y0QXQROEGfQ{+@_W9PtZ^WZ$^r#8-fIdL|I>xuCWV)+M;+-Q(oiF43V4r1q+{5DJ3yFKm2VLgzxUFl#1sgX@nOmThFUheKfK6O>zN#v#fm7lb5-X&zC-kK*YJesHz!k}rTTQ~8r1T{t|9w}4lNfiHol6P+vMc^xsKQ7Chh-XIw3jsx`K*(atVe0?h*nV=We4tM{n>tm;&hyD=cB^u*>(@?e>S;1u}3ytaRFW3&&pCLn_{&Y~0K|7I5{X2<bCi3uK7u1nwgl)C15v{NgKi%yyz2{WOjAK~sq=3mIuPFXMt9^(YDG*&{XZs8X(Yelv;m}^s1H^_4K}KY&Za==VzH1YP=NjyC-06L`;AAe+KPhhR27c<@6yS9~3s)-t`FH2RC;Lc8U{$j%&KyNMOL?@)-GVd@9d0*--LT3e(K~;e*4b(wD9FQDk+^H83ObKzc0&@_+@NnHP<b8zuR(~{P60YCplePp@wk&Y7fJMH=y81LrlSM*P4~c0{M7Grdw$<}z&Z&Mx%<gkfGUHQHA-8cMp1nEM}!pIIEp{l71ZMPst(Qz?fShEe0s#mT1CnFn~)lJB#Cxoe^li(=+S+%U1F9Fv?>Fo2@D3Z5%CqN6&(ZjT~HO@MMsw>H?b?5B5|KjMn&4Hos?+8`CG`uWi_CD<75%Q3g>YIVs|HQ65Ot$NO%tTY6y5&Fz#YNf}EATaHutWh#hKkSI?Ie-sj{cdWc(2V2Xn=8KktMeCv!V?jJl1eOW$JUyTfMyw*Q^M{D&SCf-3r+Y%QGGFkTMH_D8*VHYaP>&bG-<eqK(a;_jhYgOw!N9L)u7Gn001o%ru(o}pY7IBcUhOoS<=OGq-;f_|MTnLuMc_cb$JK!$)T9=E*Hx-FYyY!_l{p4@Fg6k$y{bd`-avK>}gHxLixV6`c<xsBZ{HOzaRNuxb4(2i3NXfh!{CV6#m#Y9Os4CU~OwX(dAimTtV*vidux5an2T&{F)+zw?=XZaD`F=;`3F5Q7`&*(w`_ER{P8*8mt9`@h%fNMXK)CMZGyuV^HCtj6lYgEzGQLG9xLQu>$QTpSEBPbd**;DS96A-&4^5zyEJk;>^BoQ4pg{4bdZ(K)J`+Yri03FJ0UMMixoFks(}hm}o(1%LrAy{E|C~Ufzn(W|gM(Mh00wsJSiF08R}uj2@N|7vY0>EObmBC~43o3M%q#cmV)1mPd%Fh+CmcBc1m^}?0u&5CTyO0MB39p^15NQ=V6m7BTh7+NLi+<%Z}=-~AMt}3HDxsM$!7;Sg4QGEzQ@lMELUgoDys^gkDnc9n19}>Y^eU|dI>9ovj>k)<qye=Y|bU#-9;`|3{OCv2A?1;_Ad#%14P8o;vE3~TBPm*GZ)2X(dO}sEj1q_eY4_^qm`CreMl>{%CrQ&rDvN46^}CPwZaA#85vxt2~{48*8Qlt107h(%84BU)B!tSgYBMhJwU+XK;=bo5+BR9Ywob3mM~kKKXLmcfA%SI3Y+vUNx(3^%JJ-Wg0(m%M3ILu;@ML82L#VsD?rd(YQYIYyfG-i-w2mJ5zd1nCUd40=;#W{7eM+CqIHGim`8!cx!?};Jk1VnLAlymk1AZO{a|4yUq0l<I@g`ilhK#`BMB>oRSUO&EwV`Lr)Q9!eP*V)CjV_zF>|9DhdLIC9e#z4m?<sPmO4*z^sW=O=o!ZPvk1p)f6s?<U$qT5=gVfBaHT(wZ>LKs@SF8XQlhv;h)YzpvDEkLU!tSt)Htxa;mBc5(879rEn42bMpK8BF4D9*r9o5ubV79^4aIC2XuI-UdHn}M2;vKlqC;!o1vsV6%&@|3We1aiI$6&?yhHT>d@#1dUF2Shasly=wzKXyhK0z<fguKvdc9}ju0vPM{I)#mChfaGvj*h;nWx9REXIt>`v8i-W9u~Hb+p?prP|ndn>wDOVsjGrDuGJYW=@=r4pX9w3un1PXXA2A-%*V<?Iy7)R;=3nZyov63lW{J0)eSOf%Nsex}$=@btIrN6O@8K0~o8QU(zl9Mga_9i}oK8Vl3+%IJ#EP60ua965ydOSym7(^7x=7y&K@1+#)rK?&K;-RY#%fdTkp8J%};bu4!SbFUjBe*<f~JVa^go%KfX-MJ9kMt;kMH+tZ<x8Ej;eAi<ONxwyz#iPK2}W7}98%vFXrHZA$8qd!M@xEe2i9X@Y&JfatH;i!zpeG7In7cyuonrb=3FUQI<LX}}`fH00(C=Qs-yzrLfHtYX!Qoe;YQNsyxNI!<XIklt&D|EcufQXZY%Qf*bM-^2EUrfnuc6!!LjM_qwh)EmPOf{*>FWE0_uMau~B-g+(5|&)<CWyo@!j0&^sUGH3BuT#t;2^$|`lf~kxG_Wmk@WSmwaD-sSA+b&mfFueY}ayN=efAET)HI~eY4|<XmTfd0GxiqL>t~5C8Q(T*b^^~<BzvNLm}%t*AXyrO1i-Q1h~E)SQ)B-1>YZNA&=WQC_!{gYR+M_0kU9Uy^Ar(`9_ar@I;C?kK_%E*mWnTAB#<OtE8EH697WkR^<?vN@#i!<v=Oh1B%kLt~EuEa;Z8rSr<nt19ehP=buo=%0%mkUgcm$<1TKr4d)<1(==7ya4Qbp`ezztHJTt0jjiYMR`iLx;y`Mbi(D1p^K$y7;;1bq8M?!ij4;k@JcqZ@Igsbxd)fW;#@!{;iJZply@#F1j}ISHLcVJTu0H^S9MimX<BKZ`OjQa?rcK5oR^KprWTkjr?d$rlO!IVH%r6xTzrRkMAW(y&o_MRZcB;=|qazfOtiPV^{1E77%3;`YTJef8-Y?~R!(04fKP`gTe(u$aQb>>~SXdK(LJi>n&~_F8Fcm>w9~^9JTrHfUgyvlb;7GyTtp|v;k`Dq7DSr4RDpZR;lJtr)mTG|-KPF$;j6t-6gEU|P@3Fvp)$ycfKhGN}W_G%d(*JQWYK(+L;pBnm4LVOp;Naql+O|FvhfuW7Br7yq^S)MNe6)&L@E+#hKLf^U?v$}{-WuUC*6Ev6jJZ^00mdpKpi>8T6QZw$OEeR2&LqOOej0jlpjfFVQ81Uy)-GnSs8rGngR|JxQW|{MMa3=RpxL$&J-Q0?y{WaBy_+vc;AW_s9vDm7SaVuAdRlQ8L&tfiT-rPR{RO+5Zfw`Hqh^#aurgngbCH!vO^l||<wY`V1@$M>(UH76%?f{TgBdQC6+fM&D^cx(Po)wm_vqJZy(g?*=7hxI*%#=B7u`q7oolI#;(It8+#`aIZttc*fnG_v$=(}kaNd3kmTZtKO^C4TmyS^_NUG%((=aG%BR%WBMo>q284nJ7X#yjB!yelIgaPVg*$*nOLyQ*SdLUiR5CFjXZXtcA+l+w1qXB~siof<S_ty7}P<!_K&$XF*1+-uv36#!@`0E;P;A5Q|y_q@VIICo)+BurIC@}gRXPa5u#YPy9j=l?h+t_5M90G(*7b+9)GN}|L;Q@FDN(!JE{On<HmGR@~j~EVi;C)J?PYz~j_m!(+07;G0-qi?@P^(@UF5xLpHV8&KtPT9jpNaIMFO#)|(}QRx<)C9|w}V}9ki7-=j`=@!$pJ9l-bEiR%?(n1mQ;}EDS?>^SDjxAhbK^9r-$svKD8UgP8&k){wx$@ekEtZh#f;_1XjRs$0lp`vn|lzR$ADaxNZNpO{9v(6#JkEq{ukSlwBu((s}rG+zH4x15mTI6G9C9T@7f&`Tkcs(HIJfK*Dy!ms!6b9uR?g%ho7<WYWTtb!&l9g$f><>^Ew*_K;?7#Dg#aRTf%u8$$dSO^$4yS8vC3)RB+V6ulx*F}QkLTIi%!_%AKV8lZ%3EOFJ@&}L&QZs)i0P#f-U`EuMH{HLV;h6nW1O-bKs3nJt<QXwx5J<A;B6EG5Q++iO^84y{zAd&*e|L5SkIA3VHD{Z}n5h9;oE@FMgxA7yXNV<eb8iOxt1_mkCR1Fxf_<Bso5#+6zDPCz{FJXj;iruxv;Yf9N(dBmEiTVP##5tc|nbI8iOWp$cpZmG*Fohg?+{1ovJQm_omWZ704@c9NBc-wSFam0V*f4hM6;75mN_G|tfSfy#&q<fj{@KlxG`Vc_`Q4iiX(El1*x(MqLKI>WA6$SxQeK}a8SG<=b&C;KivpVxv3T!L**$8Sgfy(RLF@ttuq)mFws>YRE@)*qh25<VhS(jA{@GAc*qR8{^+UjxJMq0u55!r(DyV9oD0zP|4Iq{w3ns9bIu|R_U~$fgKl}sUF~}-^6|PGs#?bI$$gvtb<yC~C7v%f~P!n^rg(GrnwlBFU@=dC-Ln+f!$^Nz{6gA<gh%uj{qM^)=YY=B4e{jApMqRIfHnep!(V-9P{2f7c#Wskb<tqrHk;pYj!y-IO49+`%%)GKV!<8#6yf3kUkm*%s!1E9H6_Lk?CQt~9w3k)~4ywLp*lZ3WUMKxIE?GZ^y;Qz=t^4mGS>olC(>_PjN_UUDn;Z3F#cLlwXVTw=f+Pyl;1Ur!#0h?#Aa<SnrJ%VZTUW_Ws}_nLhT_#ti8TJ)0m6cXYDuAf>^7)fgDgkHf|`O`Lhwg;imI;-hk~8G11MMo;E1>IGY=nu<_c&wsdSqNeni9kZeT^(JLAIOWcn)r-*sGINRz`%xHVQ+YSU1g;PUdfM67bMC<so1V6jU~Z09giL$?jWvi|Bi5$|ia##UCr>Z6Oht}d1^(%*8W%K1IZzwvTZ`Mcg$@eu6SH($}FP(HTpkwPF4lap8`iLr*8V3I9s>9BCRxvSbZ!}SVIj=o_Nv&T?cR8ESee?^HG3Q0L9cOa|6McFs2MkbM^<O((j$JbPZ7(~cy$NxrIt+F`V#iYwDqG428GS{5jaseK)cUO+$)#{e>GrjL?#Bv*i*$0FR4CRc1{A+YM0WcONpZ06;Jth8AB${{YL@sepqrRWaZW;;t8<4lbSfL@BPwUWd0&nfoui={pZ+=#CTs5^-`m4Cp1>V=3{^GauM7%y~rLP%Fv~vf5;G)&8PVF<axz~<+|D9{V5N1o(AMxaCm%Paa24Hz7WUF00_Y!XdkqhR!LXxb_dAWIVF!??os?uM)4jjWc1~*HHC1KwH5#mxRXl?f<NI6)Of8)0+y0YIXXKb9t_~cdS%o`ck7Ixw{8C9Ep9h#}{b!`jk=?dmYwL$^EUzsrIk969A$Y_5)>r55B4do$Yu1zzbg?fP-umfeO%3YROsT9l?2@34e%=1~y!M87Y%+(_GGRZy0L9Xh9Kw2Zts9`>e!ws3W<wX-BmIWsepx)l)dvOaTVy>C=stDR{vFN3TgCQ1!)Yn~igR*ZZ0uLa$-u{mFA0_JqR{L~eMP$SshY@z+CP0jJFz*_&34=n(e&5DQlQ4`J@L;H5xKqL7t@0f*{)id8idc1iT+IES!d#KsI`Njah*&!>7#7FzE303OX=5Yi?DS@4w1F`C9Q@vhJ)H+@=S+tSmx>Hj!vw=L3PZ?uxZ@Hzsir-Eg!=?%@6%K!A>>RNG~=}(GYbgZ<%JdpAj7tkX+rPC>*^Q0osJ#{OO^^+i`@u-!?sW;Dk2VNdZZ5I*0fUg>2XQ-jnEIXgzEIJXA%@OtTBqL61^_gvKuVdmT(q_+RP$S)N+f_CZxTfadLZikPLQm+D=Hqb?k@htq3+v9WAlOSps#$+7ZmikeAyTT6rOr_w}N6H*g4+w|iQ1j{zQ4N=^e?HKWe=-GUJm?VyxikH}TOOYR=mplXo02IVA5Ju4k(lPKS3uyLp&s4t}>#r@zo0XX?wzM?#9GUC7}osd^-z-t7o=ORQu!U!R8#eG+KHx)mh6L+23;vEY;H?eESL<4}C|G%mKrV(UA?qiJZ&Sp=E<r!jP=bxrkIgL&8#oy%iP+pLjdSXvvcq#3KxZEh@`D|jlx5#g4E0d*CJiAKuecV9G9O=}Jo^i?pFTC#uDU|Xrzx328n)DVJSXEP#U{s8J$y**@)W))Q8GH(Kuvu5Zj2xA}Cuuwk{YK<NH(zth=|{ALUB(~<et=prByI{CO#4-$`rj)FPq+Sarl|vQ`+899C2C{;m!nv%X3P`gI`Bg*eDvy9oxmC;431Zn!k4sMr)Th*JvnJ7Zp?w9;l+GyJyMzmBzMOV=aQ$sqW0RGl;;y6+&GZrI57vOG<npROp@2C4w?~kIi!2MA|;J?TMJYX1N-=0&5j4eAJxd<c(&H|+?HY_e^$&bqC7f_rewWyA*s~isA<J4q)n9K45|iUJ@^lcs-6=#-agC9g$v5txycGt!fmeGYJ0w1^R~lpL=_}_G26s)TSQl4loP0Ha;A}U(FS;V_N0<h!d6}o5n%5;l!lk+2rP`^#WB?!XE2_k0eTV3whPQaG9?(jeM2X#ss<oBLuO-s5b7`*oZv=HLL88h*Hb5Mhr?nYt$9`Dzpt~5GaVC0B$dC^pJrG{2kIHH4h8#^NF#qrS<QBIM|@E`;%ru$a{{oM2&sE&Q^-`CWd?$oJv~;M65@G22>^&PbF$L0ooX4cHjb^e0D};%2Pz2&O;KqScm9e}7q+AV5NeA+lRrjgb&?$m=K~2L$C+LC6(cn_h(&5B!_X@08Twp#uOdfj)PAxnh1wjEc=FiU><8#eFEEVT{G0+p<FV)2dq`Evl{}R4T!otBMSj%fk06joF6Hg#_Gy^cSV;+Y;R&IUw|A(-w4>PrF=B`)<@OCjK_-JxRU%q_Z`~2DW{s@`tiUjLkCu`xo~mVP_H5Hn{m-F2{tnJ9e>P1cV+xPuF23mZQW`h12;C_d_WJ|F3?d3341JRyYRlD22TnaKL2vp8dfUH2!~Hv?VqbGT<oUhPkrrl=Z*4HXA^^L|km_99#*XgPPOZT~=;K35iDtol9q1*;^y~1S%A{Swo=TD3j8ye%nDR^l?}4p$r^=&MqKQmImZ}bVi_dR2V0*Y4S7jUh_nrqi+*6<fe?x52!^bvWX#H7;MrPqmcQ|9;d$aQPDUJLV(&>EfQFvpQx!k;#OLBXY*%3_g@Z2m4@aQBvr?W}YR2qJKdPYt9+<TPkTdLAjAPm{2i8D9~MHfeqj_jUe^2Qlwttt>86J6pR7i*ag5<54eW%{?S{dMtiwBg`!p?3|jBvzhvVLyB6YTYq92}=Et5^(ak0y)?VFkfkdF>Pes?||I*FXciETl6?LjS|u%&5%Y+r6p|l>b`&G55;hJ;l12@L~c3<Z~dM7b2ZAqdbctgS5*Cm(_AI-fN#3Bomj}C$BDr37kv^fBOmd~Q)-aW>!;3LQ=Mxz(*c^J;cT<9>5$tw(@@g{>eF^JU9EnSD}Aj50}pb*Du2I|>rv^>zY>aO{{wAdK`4P$J$j>1eSm9@Ah7f%(Tmlk5qW=|p}pa<{r_sOh_fB;>uqPJb%-(BK>_0uPV^8^Upcf?iJ5C13amB6q#U75@hVs|9Jw6rRocA#ABL+GxeXF=q5*Lsf=O&9)U|jHiu`=%*?8b5AJc9-um?DA*sJmg5i#FIItd|*13;wy$skm~Su`I7vo!67=OTzc%r}?q??JKAfzJ!NMnf4xi((lLHV@@Cno&LVDj?9j=B6$b-9%6~mcnLkWf7!bIRM(Hdo}clAu@HT>s#wa%XBnq!z#Z-8$C}!?&Z0F!y$lrMvI62ffLSguH+EQcfj!+*z8gz;pg7vE&KsRb&!uds!)AeT7))HAqVyM*$(D*l;3Ju2d0l{tDwJ4&ZQ@t<~~+=lAv2k7pQ8T$-+|+W|73k=gErH0?)ChA2p=;SD~dnSXU7L5pL-Gqx__l7AP=J9C^4qcqK#>Ruc*vi>=WtY$`mA^;V#SfDgy`JU`E42jFJ=RKY*W&<bM|V>Y!Q6@&Ilt>2~B>*?J=uPN~IdBLL%sQd&*8q0B9sSW<gKKqMhg>$#V5L@Y>9OSE5Sx(y*x%IOAkgM_OCCJGoxVVNqUv!a;@gke?4|}*QC9)z+bxRM&86#$!P)kKUbv|OfLH^0BvL@7|_9lxGF0<evz#@*L6Tj?=^ot@g_B<E@n&HLv<VOWOWlMo8YQsn}pd~2`JmiR_|1O|JLwQTLb=Mq;sbnR{+-~P-JuCol0+1$SRtWH(?OB3YXSOm#v4+9YAi^b8wdUUT$3fBQ$!V$G4P80aAP6d`>3}YD&iRujM+f&%(nlT*a`IYTfnhqso9tV_Y$c67F^x+9BnS$Dml`g2&(AzKar>rq7Idif@6G@0%k$@&(l<x}&lN8wlBC0yUFwF@PEW%2T#JnS01lyS62`r@@DW6HT6-8Gx$r7cxM8gJ3EZ_Q@L5!?`I2@!I)ZZD#Z<EM&_H?@qMz~^jH#Cd{$Mb<*kHREfx>1p1_Z9HVQ+rLceH{E^%A)sz$BMbl#OttQ!%$m|7%l7`T}sb*u{|lcya?_Pnm6RSH$Txsl_(xMEv{ZMY7En2QK^_iI>|5NZ}|UOU!D&BlcT%gpPdG0O}Oi(c{($9h4)*TZ$}F%bEm4hXVln({T4sf*Rj`0rjF~(jTyI7<OuAKroR_Z5Q16Se>J8u;l0amV*iJ&wvv{3wk|NU<{%lT*=HwVY-n-eE_obAZxtJrRHMSz57GC1U8`@WU}*;Xw4USOIO;1@JY1yGCH8RPP4W>3l&5rsFz>m&aN_KurBxn4@j`V24Q@+;L^-COh)x*`yBAT)R1jK)__EY@cmGZXx}fx=GFx16exQ63oorN|D?yhy`cvTha@cN5^aF-cw);OHZ2a;@@0yJb&U5N6=$Vx9?8G`pZ#3NkP!i3a34~PYo&gun2_!BgP8fGQ99RWnOy`<J#4htcMcG-49MZAqsYt~^iJi%IFg;cC@vcG5?6RGI3O4T7(dZamzV{CVrR-7%$5taPp7$cm}>YwG&*0$u>Z=r1PNjF2vbLrYma-#WC@|<3Jpc)iQ`WW?Dv;hD>>?9j1P(G2?atw;EZ~+G?F6F<`fE361q<7dIhVOV`Xbk#@uPBCqo$<<Jd408_hEkhK*T+u`@wXBndY>yT=6&P=F(>z|OYyU1l+Je_;(T6lj@=^<qa9z{KHnC=idbf_C#iKS(Y|lRWTWi4<UjAa4X(Y%t%MIR;Ft%C8}A>)aI^&4DPfw3NyQe?-{eGa?0hz96G<62Qk26WtIo>;n^^HWE!qkD<jut_fVIA?O(^Hv^+p-|XjPghaVDKaZ`zm%K%@h8nug#P5=Sd|=6wj4dRkR7&dI+WjKltN|RsKdFv|33pnbCdD<O)4nlVwK-Ww+`sEk?v)(V)OD=`?mxKldFz1!q^Wr*g#Mu~h2)>|z<NE}6?T3va@g&lq&M*)*oxDW^7Dz{;Nis6H?>1)KTz4T9DZZ*;%K_eY%_hEROD5~Ov%$p<|lTiZ7~rYdv|q$HnKp|j%>pGO;uo;P0BqYF<I-ZX9B!8$S`=T3)&XRr9YdCwM^pdPQbxSJF3_LXjy|Cp&`CL)KP`^VU*WqUN8iAt8`Ec4;GMcP%yBcgiJpeMF&FvI&in1+u+0Z<xPf@4D_$yi16ESi^Vc2iDeGR!;Ut5$pY?O{)U9k4p(#FEOf>7%8&c-jk(IKkj%t^Dc|lWq|-&ffg+vk4@*hXB8B7VLt@t&(L}^kSD#YL1q^+i)AO=f^^{px>m+JUNu3uG(iLSR3fc{+9w;%h2thqYRHQH<id$>NvXDpQl0^U7@yG^{hA(PiMM?pw;x;ok=m@r=gg1=R^XsTq@8(kY0NtK*FxHQL2qgbfXEo5h)ZI?@0mRJKfiBlh!W_D1y<8<d3n*6Utsez6XlqnWXKFZbHQZGA604@`0pw4lPxxOP3&UA4;T9lxz~?!HF_IpM?Asg9#7L?9g4(8m(3CI1vw&YbBX|f79J(G!A=NXY_7RGI@{G<9VOpLF;uU1QqbXI+lR$IAO|E2~$F34w)YeiW#HUr^=R<oxi>f_rF;~utBtgsE2BU;tj`1(`yK~NEN7s>bQjvGsXCe+8>$#u=Pz_u*XTHuN<ueXB2Jf<0a~2`2Mf6=G4C8<j-fMp+W6u<r+6!_rGM^a*S!$u?f~EaUu)69R#i^c%<FT9)%`z5}MjBt&;RVrjKKR#0+ed&qWYY3+T)E7p3NO-1en2)M(yd0Wx*Xh^)aG!hV-{-@j$Q4}!UELzDupmb0?YU6QG8_Nxqt5(qjlqz>J}y@LMmc;+@3XLMs$tUYB?Fq;DSzKyvI#v=^0^)mA^esAG;%(I-hBv)Eu@Km*n{#3(vZN@Z=!KUfmTf)@4ugB(GfK7ZlKnU0hO~r@l(?%OKQmJlk<SK+9C6j$C3hc?3L!g&YbTceFUc<!0RHt9!`DYTU(L?~NP0ONNiNsv@05)x`55sgh271)OP%bm4Kze7f)TK!SdXE+@sS2O!x(R}`Ue-&7_t(R>ev0oa6k%>X`hg~)u*oOL6jdMY7FcziJsz&HX36DRW~x*nyJJJbF<ew>6hfRxY|`5N2Rzq=3e!C{Zb%DvImLjXQ3^D!Dq_t9=mp%!a46_{B?{;L&?1Tq_yTqdz}QxBiv?y~US80x~Dw+qA7WM(wsOjX15K$@ccsW-PwX#VM**()7fU-PYbGEB?nHUL{9S9ngbPQ^oud(;UwFRchB$V}e8H5fGNU4Wjf`2sm?Rtcto+O$f#!QfB*Heo+DS3b%OF7zUuB!C7N!L%~t&wC?LLR!w5?uyJr@<9C$lF$D;(8E^6wSJvZI>u3icIX1C0Ig~*87*e`@7b#=f8%}q*`LFQw(t*yqpX9r46ZH>3SYb;g0R05rMw+%1QUCnd<r(;iz_%owF+?5JZ>GPi@}f%gsZ2pZf?K1A;y0DP~Q9<kRP1fn%(QlYjrFaP!|*(i(+>u%9LiAaZ$e9D>F)<5>&4f83s4^F~W<SzLrA@2(nyK`FJ^KVv}PVNRmD+u$>3%ym`;DeIp@c3?<65gyS|@@9)FZrL;?+Y+Wq!ZT`Ym@`~5!t0Fhrw64u$5KlJkJw{C6A*W7r`-CzvX8<h0CSP0%xL6=KbNUpY%o6d79C3~Noj}ER4#&l~8w@*9ndv_;@!6uR{!8H`yv@eiQBMI6SVjIw78a^yv1P2pNn>f%=&Y<xlKkLAX1PxfXR5%KyQ$#a?4B=Gq9m5%K;wk9+nTz0JpLkpho->cK($5s?)mVI3`mUEmk0H$OXiGS!qE^HgOXA}S{X|}*cF{AM#A<PT|8N#>jpb+u(|lEZ$ucfIuyiIR}CMFB^VWO(3F0S+7Bacols(9>8u*14)OunKci}j=?CyDAXu>nM%KfglUdlE$9PKD>Qvi;k)_}rn=7T@f2vUgdDHh()toal$|(6kzGfO?`p(F-1AssuM3Ao85DxcUaeH@k$1k$YNgDY$JZck;61zwsLjn;}LkivS(M_Ne#dhp3?BX{2%Eaa7P?C8HO*?|v%+q)Vz&@Er^FD~UWOp2f=)2P9hw$EO2p{WUth|7QnX;E-Y!F%S0RL;oC49VWO#R2;VHi?#Y`@Fnn(jY+Y&tRwWUtHQ_>qZQ`^AN7D}u*&I|kDB#-5*;HIl3kzn(z8bu9Q!0eik4r@M}U9}+G(c3#`$VYEgSK)Z&d$W@2C!CQP{!w3snKDm|RK!z(j?tMQ|%iWAPgWbB)j?p*ufM@(p|7y@MAx$RHZT~wmAfZG{c14=v&1;aE^%IZC#9D(}=;2tSl^=HsTa2{l8!5X5(|u@s4qqxE;GlEwQ|gizwRYU+7aRKA>SI58@~~!THdId|n%e<JbqbBVWs-?Zd}I)@zL4xnnxrO72FqH_B+N{I2NHZTAONWRwmU2cLD~dj85=AUW`jBq9py`7&@+Rk`DlC(4<g(4ws$c>ci{}HIqZ`UFQ^*_`mUfoP3Sh9*m^<ms!?SNQiH5=w5{J71vZ1&j|S=ILM7M!y9dEIPy-S=?AqCwF`%3V4O{@AR~po_C_bTVuxl@R#BIiD)WomR$(+f@hRD3PDIEG$6=1=@eG0CDEYhGc`ak!$nt^g^eC0|Ec`GEnsnmi9d1X>G-b}_S3Uv1a9WH5za4I;=tKO=2;o9pOs78?+B|0rBy(uq*`IM*j*7hQ|j8Q48xgV@oA&<HAV$;+Mom-1sVjpfg8)n!wGdl7kY!i?R5er%z;YH3|dacFz6i`9G1ywkOY9kox&+VjvcvBBG9vDk4oUc=q%AwdM<v-?<7kbX{`M|k@9kfN`|2RzL`Svr^@_m{LFA`X^9nNO(*q9x0+7qv~l6Tjes)C6sifPT_!rS{Z22|@NI$;3>SZ(FpOv*+p*mhryzb^nL6;~}uK@24Yjht-waVnJx4>Ww6)v5(C4QKL!?Jxplw^}MDUIg06*jpYYw^~oHX~y@9#FUi=@_XO5uvj<}3xH)A({<mj5=CN#uo`BDn0o&*g$XhyeE4(sm)fhgA%r(~Tr7jv#3vlMegBh$C$aP;xx|aZmkoe_pU99M?}ZKOLvWQ{Jk)`pC?>nnzKZ>loD?>pleXLs+~h%pRm9}lio&PSoYvDr>HvJ{ZGlzIL(wPoLa0l##Ac#!n&J_Mg(h+Vs99@xsmawU5^_h+7LZ+np`eGh!2-|jDBmQ!tt!~Teil|slum-qMf3@~a;%hed;ncj3J+A!BuOkKu{Rm>fn#^%Rt@ULv?T%9O!$e!LauOV6<51Ag<V9jq}=j2UcUZNmBViCp*IeNUcyQqY|jHLYF1Gd(oxS;7P>~(C-H)tAt*C<LEJ6-EzDKtIX=A9h?!W2i3hEh_t?<4W#x@V>*;`d%M%0vZ`M3+(04*MGbERnE`%H4X+EXVn$rznIQ4XaRKtLeEMo4Ybp|I9kt;2zyh~<Hq2RbLI8Ohh`i^R*LkLwwg|JhO3lfk&q-+2HgsOMOICw>Fh)DYG&2Opw4Y_rvO8a)}rFBuz<!T;QshQv{oG{YX89vXt(uIL#^9MK^dIOM-cLHe4+Z9aFx^gNTE6@s~av~<w>}mF*&)M<7*ZS!hS&kH2&(f$Apa};K(Mg*$Vg%cvUdh_3s;F{F+B>BbYni6~FX(cu6S>dvt1_zRJ6pilraFvd2g&@U6;X+n;hI%p7V5t-hzhSSFDbFyQarz4+5?mH+xLth(xhtDy)l6uXh8K)6RON~D$Y*5Mrhws*46m`)M7F~Bw~g~iaFvD7AA_yyP5@;y)!(K3DeA97GtR&iHz9$4v?@E;_~c~(85w$N|DXBapboJ+>xryZ9C8&jM{YE+BwRA>RFDY+gb@haHa0#!4pO*E8FO=7O=s6Uo-iPvTM+gav8S=G4qF6(~MduTd<Tz(0a);MX~GoNJ9w+(LS9zr@Y*)^zU}mw3)EUm=>`=kX=ccCTIgG(L+&Q_QDrn0~>HEdbH+@nU8#wZRQj0M*^r`bjAmAsUnhBqg^B?$l$>ngd@_k6Qod<Igg|Q|5?l{Z3Y6O@}Q!lOz9Ep*tEoW*I6n&{8S^*0u9po2>#Q1JYbCF?kHR9HydesS9>`22Nq2WCNDnJe0}@TgtH?FoLU}vUq9)os7bA#l7WeefOx@{^B%k19B>MJD@_Wb>ImOhPKF1!j-9qywJfE);xJ%}=-|x}J%Q_!w&?VyYC3r0rVK0k5A8etk;H$huJ(xYBV!JHBOq}v&?H*x{v~i4+BGwQkD>~O`(4LLXMN#b3x!zXvGPSvqCWs9zXqG|AR`ARA>?k#l!2=wFtw%RqlV%PF9Vc~Vq)J`0<%pdeJ(a><>cc{<u^f;1}!oo5J*VCaH1KC!hH#Uk}UVixi4=mrGMk7ENMk#66FuTKqFDL+ick1gdw#qpP4W{WkQ;U1!2|rCrIFL7FbEYfM+GU#LY!7S0AJA4}#Ms3h4{hR}VR@@rj7nQ|Y0Z)4Cpeq~!9ko002jS$wSwG0{G|^Dn(rw=OC!2ORCCsI|#-yxjk6!yF(zTUxZybD$~;JBQd6@7c}`JMn&w(IM)>;g91l@SS(j_O#xu6e%+lGZ4>(*-9bYFj_kYjW$bWwePoKG7}Ut-w+z+k0tY@M{f_Ej(E0oClIG=@fd$4wI4`GG$?INan}-Cb~f%p%o?BKuJHp$p&KE@ikY!?qQRyTjEN|T2j15qE<=li%tX$fu{GQU^>@0U!6b8(`87<%R5Rli_6excrb;8k?`ngY;}){^2R@#^=xWk=1nV&?C^o&C|JD8Si`I#aTA@7D`y6m}*;~#s?tW(mgX%#r-AgOL0HWF_qtzlb@l_reZ;CH09e;^8p#lj4lQ|Xz<-o<7{;uC1lpFB>d(tPfCzc8Epf@^qHd%Ei;adEE?4bkt+4nw=5j5_1=DL#m7RvqkGx1gjJsPkyb>YWc*3e#p_OkEw(^^Ek%jld%ZDQ1b)i}4a6Cag`E6q?Zu$NY_654Jf_-=dO$@j2eZ+kNlTND*8!TO3?H9*sx7#Rgs5A6C%7_5KI0&V!yBE)v6qy%lVxEXL{T-42M&r!wS6!mX_Ca?cpq`qm9LKWbiRlM7x!!BN#Ec4vYL~px%hYiKZQj!7gKI2aqxCSE$YFaOSy2T6If>o)<Ctttvao%t`pmt9fwZL}*BdD(nW-8VW)JA+2XqyV-XCkO_`w1=521^P!tV_MVtk^5zg+5c!td-}|$jnkF9~6699ZDP1E?!63xPzTlinGq+uE?l~121`I%qt{a#eTIBGKh170}ge+5(^-$4V}@t{=pWh5(Vi6##$wi{eTL+0ut?tvsnamaYeI5x}~AXEHA(1=q60CitZayaveUmPSS@O8}5I0*kU7#1o(A&xOxHaQ08y`F-<P!yfdFqpqaOC8BH1tboW7-FWMkdNXQcvA?&UEVYLy29B0h7jW$)?veCQT*ohB}xjYeR;v10%SjlU!22McgFAj$@v|YEr3utXha1glZL|qrF!i+=YZ8H21!$>peX5~JI8JBp4m(Mj70q^F;Iz3C>UPFFQ2;T@vbQ&pHiEX#BS@8bjA5q`_tb6j<=nCPnj3O(TV0_47yd~}lKD41Dc;NLjd$UgU0JoDhb)5QqP+_2<TUvWLqJzrdC@<uVVoXdRaFPIfU2t_y?pwrplQ4p=RzG1=49><)#0HKs=q$DK@QJXZgIbT{GqC5!yf%u>JRgpaYR<Edp<A3c-a6n6&HT}EYnaFkdf{wTv{iuy>k8$A(i`g)=IS7#DDoOItNSJ5Y#dE_&$<Ch#E++f4Z)Tnhb3o7fF=zVwEHu3Q<(AO_c1M|8e}LRi78tSNVw>6G%Ol86ic8|s_n`VW2!D=&2mr6Gnpr-3cIVwZkSdAXnTMs42vy(-c-0#eamHku+qjK&?G*wH;Wo4CA`&DI54WiPtpTMQ*Wxr#HliKs;Y3{NZDEiMaKI@#i5qxr=eG{Q>3IEni(3PQC&aOA9F`+ycDKEuvy^j&oB15BNV};3RAu!#OR4dO$}1{O=HvyD;!6ic2m#zG|;K~j+7WYTm`dZHPyiXBp{1zpH~U#)2${3Z;9x9pjW#A(klXd>Cv%zP9%eIhSX;>7m99a+QQ!1Yh=m7N-vjyw?mb60<?Dx4dc})KhHGu+*%i*)4XEmUvhea%NTPkgQ4bFm1euN^?|oJ#xAB93_0lP)Rf8wfhQX+-0AZp1S_Z5>E=Spwgyi>yW^ZJTXB}?z+}JVc?H`0^JzZt4020j<9V~B2XxpHnHgidV4ud4Ko;*80h=3$!(VZLm+{+}Q@W^`9Baj~8rBJ)1E_(ZeG|*zkprq|4`d|KvE(v>e*Ihs5rEPpqzG^_jKuiTW+yc-f*0|hm&0^JWTegk_eG(8o?B5cQ{+0j(PP<E%VKT@p{uHbwFed>$nB@*-5CRooPdi8v`Q!DUE!#3+tarvzXMLopw|ALb;v?)2sk?uPCm*LxJ}`*!Ap?aE9os|e^{81)@dB?MFdS-A*w4Q&ENybXTBMKwRYm?@ct`e!nCD)NDo6Fo-*u`iID)C7FGi;-L*CHSu=|0)x5(H)j;eYR9eP6kRm;Q<iN+_LO1pX)#J&dS;uKI%5q_cFF~*%fd|)<Nq1KCOP8*hDwSFDK@LU^a>~(pAY|)B4bQ{=P}M))k}CR|g{^Y(=YNx;EmAuWjC(gw!q|e|FTs%W@)9J;Bfy=Stqr1Y<Ue9Eu(4Y(Hs5SiVva5V((>kS+Yld@DTV~iI@6&R?GFQ43eaGt_=>AbaNVt8@PD+*?g}IF3tYfcF!M;6aw&C(WvvLn^hZ^kjX>1REIuF?<uGca$_t*L`GhE04;0E=-VaMe5w+r+8mrFKr*b-Ftn1LIY8tIdny;qi+9N8K@dtT|SpUS@u={e#<BNFmSdNt3x4xOPSRy*eNcToNOt$rc0W5ZgjsnU*m)}9{dI7ZdbTwIu{c}0VbY)*YSAT3>(xYs}c18Sv$n7M=ax)-6Tla8B%%Q$?mr+9$E;3zoe~Vk~2D>mwNdTtNf;bbozCylfgkXy`dXpew;a!DKYXPq6KcE5f(BcLiU`kRxBw}SaNBi7JN{A~|!2}gxN>t)Z{}_>j?vUXeygPkhh;w97n~w208vqLecpXeo_XHk~WVsFqYkQ;;gYQ#rE<KHQTklg~JbFsa!v3I3W<6zNQ+oNtIj&~5W{vGjfwzbP1nU}pT)URMTie1XsS4Tz9I9O_?<rE=n2Ws>6f*C^;zb}A_98&0P_+bU+@g$2ZzW?iBKd%3Koo+~UShjx7sVo{h1RTs$8G75B#3WZp8%aWm#q-3Q!$e$D&oLFD>@hK8?Y0kdjM>PM1FS~xMU!@DPLf0dku84<uqzJn8c{1L*X&AGX@8#ZzzE&!+n0{;c4ZX#SS&;=z>Hb9Ag(b3=PZUcK8`0W)G+IT2b@C*^k_Z)RnzzE4UW8;hbPLTE^8-cf2$pil6KTm6ydUUb#DXaV3E{>?)L;gJBDgaGfifDJ=nfv>4~sYL<IL&x6hYJTLLCP+rKK_e7QSjW_adg$@nk&<TWchpY#EZAB6M9DCo2@<O+9d=mI~_HW9cLyf$Am-W4rC)pc5P8$~rDxdDwe{(#dn*>&q)ocU$g{rE=UMLkd@RG^>cRXVsF4Q=xi1AvFxQc-uDl`WX%=r|<S%v(uK9Y6IAxH;DfxoTh$QyMCR`DQ{6@oQ+KZGPSu)TCp4a|epL1%J!ro$0?(9xKZ3XL21*u^&6h=>b&PDDOdWMTolSf|6n4@_7pg|XKVmLt8X&!`b^A@25RBvy!Qd7~uFA{hKntU##Knl&lyTL(?1siWjJr+GTd5R>#6<O)q2aTL5YHsuG}<LsCiBOu;nruZ~JUrM~nEEN>wxJ;(|K>N%h2wg)6|C%x?-Oh`&4ENidDTtO5M_B$=!PxD*Ls><(%+o4`z7Dj?Dg1JvYf+Zpr{GNqGk6DfGIa-z#hc|MH+l8^pEJ{$wHzfmQ1xTTz_T;Akk^hW1btA|_R#;*4Ecl|&aE8cGM?(aF)V^=0xZ5+ddmDT<CJ9hv1~3~v<;#nP3azx^BTb5nX$u$TVrA3lo!uHmWGt+&B?ETFgxb}Now4&&)ce;=;il{rLmp6GMaPw>DedP=I{ev(q^^hY8qaE&}DEcn*bPdDZAvcDVdH#*-CVD8Ye6j$UUg|0;%y~@|ToEW;Qd3p&j`4vzN*2C&oA&#pqk_TuiYyFoXuT0`PdmHXwWAUGR`NRm;5p4SgC?aW<~d>K&RVwWKWhi(^M2Wz<gudnAW2o_u!;laYR~gmOAq=pr_CxlXZOo~?2vvjw=RNTPZU;fdF|N(7G?Ijt|j$1IH6>%2W8v-W%}M9$eJ?7-erh{laLGClQigeNav-T0;K5clG55;eD1SfFXQ6KsS9n_ty?V{=2^8J|WZvLuNg)V@01{tQ)w#NZ#Poha$88$|;!yqV`NTdL4=YoUHL1;Oxh!YRuJE9pkB*`Fl01EuVHnedb|pHN9J<8%$+%=;DP7S$lM8F6SVDBE}X>LATJE=L4%@dPT^bJOKh!^0LP`D=nowWG=Q=|yqa;F(orP~f!~oygP(Q5MQ-@z^3Kwd;Sz!YtUFkVTG}Ut@-Ovj@l@sb=USZ_w%d<S`3CX+3+nm>$D7cCHkzY!9j#g>DEYLtOBv>wh&{W3&<)ZWNplK>6y9Da!GJE2=<pC(Lh8Q8>zxe|wXEN65G$eVw^r&|%)h&}bq$Nw`bJ7?#n!H`o#zZm2v6jmb_TcqrH4penbO9T=PG9?&LX{XMpgYov9gB|_0a02q(TRQNL`7{Dg6Dt{2Mnx&GGnn<Nn5h*^#8c*75Yg~4^4RtA$H<i2AI-jAJC?)De>%bs9YKwmwY)_wOr+j`0VFVR&i7&yaX#(LA*S~)j;2`q!wfaV!bEJ3PqLSGvm~A4CYlPH(5$95|5MT{Vb@u2R%^IlK;l&3VVh6?)JA?g;<)sxyjYyMcQqwIC#u+}BT?i{epNoIvAI_j!w&F3=1MlP{h)c8thMhgkO89H72bcrkJQ6wT`L@wWBAkz@c4$x6fohL}-S~4xxL!9G%a?wlGi4W~kB-%(JO3+)+0u8YP*dtZig2zuk33;h$G)oW==&XKlR$Vyj;$NUz548dwXPmGT1mh!UBM@8EbQ)6%388;Z(beArPG#|&q66*&f5oDbv}wgvYd|eSZ3e9S)k|%YzV&pyUL-4pg#w|<X7SR+nFX%00(XIcj_=l#fS72aKS}diWK8D6468#F}4fc^4;EaKVp*-pR_jKgI4KMfgpIBFwHwKqLuV~yA)?p(o+Q4FWPBcJm4)B)MV67gHnMId4tdjM@Qy;q0fh<Xz&e8{>+q$6PT7{wIne}?na@XqQPKiIX~)xta0WcYtXJ4M(h{o*IH!XwUxBvHi4PHiHi9r;K@24H4!PL4LR7};Y)x0ew`4P3p0U`XR{K-t=f5g<kdlq8Ou)Uvn2Mg1ZS`N-m9r^X{h(CI4Ecajgsok;0?tsI^>ZkvCIKyA^7OQOhPnf+MkoVnOJ))_BfWy$z(tQW;ztKXDIguJ@!SXBS-(wt=p6|JeX>m^laLUqo)Py%nL>x^a?a*V^<u}qB!!4_?ZBR9=5Ou*&uC~KXkCNGm`%{{06ZKZh+~@ts(%)%Pd8Y+|1BWlZSNlEKJ(bIsQ&att&ru<!2QCBQOoeEHyA)4cI8=*XxWl^cjY3?13WBiW>TU%u1aLnG_Z0$I8iK#g4-l)etvRq>f?YDU{PDF#a#`qgoNX^YU$-$_SA6p>aq>B*l@iRaUXm_<rCf;9TBK{7l{2G=H5HTv#%Rk0r`tMAJ#S!!oZwX|_;|=c$&*Y4MGwW;mB`w<A)c`Qd4>8lEonQ77%Ro$o*)XXRreU-SCTSr;p*bj<TPnPSE7%4GKJ$-6Ft%@CbP@F=g~e8KwWpC|@9p%vo7-8?bL+ySZ{ZC!W}{;V8k_<}mJ3G_S&q~c<jGUQ*XS)od0Eo?TO!l&VnYk&;+W>|<KQMN*Get5|Y_qQW($oX@-!i^-iDbQ;ubzVo}3~3?@9tG2RTF4L>n(DgQeiy!owF6ACh(`xlwEtotbe^-kQD(q^R2RCYX)Eubi%cPR<EvLCmwC%=XI91f&xRx@N&qHM36ULHrWpM_bEQuEMfmWSaQCVS_z_d3ViAJDIpMUB!5kc-tL~g=1L0>b`h<OP&)@FbhJ5`2^>(1z4jR#0h=siIs0~;Wq7JQ#G%t@ZpX;kY@)^-Tr}y$U#mEKAO{*vyt{YT8wGBzf3d0y!cIt2~V8+4x^rnr#3aJ*(Pn2+o6;^1VeOmC0(z`p@1Z*HK_4@TH9~^2#ReP@&IhgC%dOkB62gNw+hCD>n8V-i=;GS(4T8d+d0K0=mJs0Ki^Vua%%H^2DY8j>e>R;>=2WcjT^s1r9aD$y2+b~p+d?wIo^?@e<V?6p!qc>XnUG<-}`Z}5=vKDQh9$y7z3R(I%hGR99m}1Rk(-t*GftzZJ_wE>qEOudGUG}>6eA<sam9(4br>bKC5ntTP?rLBgck_+*-Wo}_FZW@pL-Xscr6n^jSHcACJtzY?w4H*b09cxi=U3tQI0d0X?%N5vjC@G0_ZuT5jOiv&!`6|&4@CsWJE@0e*};>px*l!hz=1<~zR2c-3DFT!qw(TTq2yicfB0{uiVRPl`KA;e7c*+CBn;t6G#i-@DOLCW;ZZj~+iDKnS?t|~3Q)8nW<L=`hLmmg+5G=_O;Lm~@Z2c>h)rjTC$Gj#=zmc?`!avDrtZamU_?bG8(yIpY*|>kj3xv8w`KvOvyvOFvUfYD21ERYuUA>1jYAGh(1jns&J5QwQ2V#xY~Xlo@>P^-asqv3qzpBYIr_i*7_>Kel!<LA(nx7n&>@XQM(OvX&Q+<6-izk6m+>^?oq|VXcO0%aidTMlzG>S;ix_lONNT70$cq}~KNMSai(1l`Z%d&e$?r-E0|t|dn8H^oDw>|ydC|yNiGDJhW)OhtZBRI^ds!TZPhOPmIgu|+y(d#!yA(>C09we<$I5uM<&og$qSDmPbaI0mkcZq8f4F&k(LMw+gpAA$IOny{E`(hurErrR@=dkY+8>tnK%!%8Y#l&NTn9;S9X+>%9-P#J(HVZ|;@v6IKFYEWw=z(qFg*RlQ<8Ei)c)a`{NR@d5kkc&_fUON4Mnew`cyD>Ucoe#G$+g!ekyxGywYd?#LK?sF&byRGaXMn7liBeJ?ec<Sr*?l-6!m@>ytu1!;810QTELZXjN{;*O^)~E_aS_+gS@kDw?(Raxt`y4}r9#*o?4GmKCIcl}t?bwl@OFQdQ|&@l)(iX+vjJi7qYf<&eEMw^DN2)<!<gHezs6tnH+@^PEI(pPb>K=YYLdIcyr53ZL7Cy$!7+DI)Y9T?yHv#_bAn)Y-572#1ms=h-Ax_e3erx~qVJ*+DsjYa?GMdgT}*G=8wB?T2S~+#(-)mgJ`agF&B<&kt?e6n+SdT1MkIpm8M?Mgc!tU2;(V<dlL~<h3^P&sl144v29<Xsw;@>jqZ9MySZQ1aPbi1ah@B;(x0315d54LHq?0BYoQ^8?S9JR8qP)@nn4=XHVt~LmPmu4frLL=s&iYW&P5|poE+%6Hs@In=ujnv6oP2|H_pyPtwOt`G?M-IDJsK%>sK!4Kg7}85?R5<WtRtk{f#tS&4_(G=LFa1mGARCK*{OP>W?N_Y9}Zq7LN%?GTF)Qtiy}izpL&H2k)Qw`v^}O~{_IV>_n*&uUED^KGv?tXHKbg#{-1(u%V(Ij>+E(1=QiLSlNEXs)N?P%O4es@rVRK1s*T({%R(X=~L{5Cx(}PXWEOq9+2sk&#4C{0tOGmx${(34_CE?-<YNo!Y}`_=)fjtlpKP<KE+h?XMj6Ql5khC^Ff+$&_80J}N<4uo$$krcL>?D{KXOqKwZ>`cH-8dc4_a$9N4_^aX_1udNHaa}@0P(LId}n+bm0TvGw!J=&oK#E*8+WFR24cz6RV@-XjoF{!N6mX%`F$0Xo%#D?T?CDxjoW6*F{zc!@S&zyB>Ag8holC#t|gd&sowLAm>0qUO+9Y7Fks5$^Z5dgs5ICNM4?<!aXm==*Xl8gZB@Q#5><c;F!5Vg3Sr_YJl^|y)5RVJBIN-5<w7311O0RSKZR0Wj*u>rgR5n@u+S9O;+;lJklg%?H{Ad7P{n3!SzeEs*;`MoQMNYFnV>;bD}CAX5gte*d?>B{}$#d-Xv3}3IaLw|oTHKK};$U2*-X}_G%F>K9s@OiGjOOpkVLQq)~WMDakSoI$bHj!bGEqZBx$O_lp*>#uIJ4~6MhzaZ=>wGwI;xCoQuxq=1?(N#W<=*$}vjP}YoS0=|RNb#UxA6Ju^9EOy*Ik8?M(RC%$UsO)zF_`kx;8)OzP9h&{mc0ff^ffT)A>Y5RB)n2GeVaZ`+MDo?99sl-fy4PTTyf}wtTPpe=p4JSI@_)BhqLCqnFMm%Q6q#MKS39c(=RXeRJ+r_gR@cQmGD;JFGOZBSAvv;}&@NhVRZfbpM{OI!iGS)g|+Zh{~AcOSAjam)iDa%gqMAX}@n)SAC7@?m$%CoZ(;{2v1C{XuECt)IHU0!q@L~1zmtj?9nxRAXXx8eBS^1J<sRoPkAlh-_i1e4inSF35#++)~xLOJs<3LxBU~<|5l&QM9eZCiH=1vEY3IexdWuEPXAS!PHgC&gZ}!1D_nUbJP`>9oDO^lmiJs!==~R#b*udqN8pM}r}F8qK<GNz-{LI&ux4nEjNz|1org$4;m<DJn=C|{YD}!%R}q8AG7<C9q<bFBl3|)o_KBWv_?-HFY9IMXSg;6KW)mMeug@7S>>!;)9^tE0Ts{{~2O>hJqWs$Gmfjg@>tW)5^L-suiM*8+2ir(!A{TD(rE_Jea99`X)f~gTnuD5GUK^21a_!YYTE6lEsjN-NUTv?ECBB8VpXM*S><AZ#bj|!vhP_V$bz_%|C!*3|6?GKnE}g4Bgx$T+y$-q1=n$DqB@3q(lJVgEMCKm!^c5g-3<}yJ8qyGlD5TS1Di9)`=Eo3j>%Z&HL{$!jN)*;zc6!yZSW+!6n|*!r-MN$d+27;jtgT{2++dkULf3Lh_*}a_XZ6qgjpjVS*tz;cm<&UHox1O~=7Kab5#rxRcwvj;{M0%2=Ui(kO5lK38TN565NnI_81nOD*XsD~W7qu;1jJE6rFp0>nn+O*H;}@rFg=~Sb4_-q9xfTkWYL0oVh7m-iwrZNfx>_*bVV|GIW)*fj&(H)785u)I6^ow(uF3uLL-ud6>1ofN+6I2$U>ik`ojY9$MgP>oIWu1{pac+^K;tO1m?B_gNQ5cobcJ-`*W+ks|VPI==o#04E>$0WKHJ9a3nA!QO5T_|FS-B+<f(&D+~r}YH`cE*v)ktJ2&@rx|IgwxdJVY+y9@tsj{zItu~v;5xcDr*N2+CmU2XFyMbjw-nK&CLrlc;K+{PN$;ZbB$H#~DVSTv&)vj;_NC}f)fw%YDVe{U0>hIfP7-=vvP@f1*1knkEeLj|m0%Hi7OwdY;XW<s#F4QdAf?YEAx?SJjY>*YqkES_)d9}|guXaU?4TUl$9{lbHghCBlb9=r%n9+1Ru=ANhZ+T#m$Uar2S-4Qutwld(nC8FzgK9-AoGv&VCqif>DjUu9%&1;jB2;$mbmj1P6}It22;TPIO&t|P7h+?n$s#fH={#VZc74surjZ3!u(*yg@yT%BK?p6?kwx8h<y{jqtuWhtV;Ym(kNrJ`AQ~Q|6Gx<Bp1ukz2u~)l(RB*9OQVj_$A@_YO{SyCymtF@%qI(E5J3hFWMBaU>zpM|CAlq95h*UQlT|cAqSt=<&adkeJsXTSixLnbG94vgum_e7U)LqeKz#U}W-f7)A0cu*<qRiDhIVohinkIK#0Qgc8&P>O%WDM%L`3z8z$jK5L_QIf^5>G-_@&A&n9M37ayk{=YV~cdL^n1>p{v=o*PS3o>Zovwy+AH3@4sx#=9dZCT{B$w6sB{`nQ$BCw!a3N`7qaYmD0Pps_!3e1AotDcdDwVcQc4{3@KO0)g%t7)TCihCJw2T=|W<1AfZ&F>l&bBjWira8Utvw>ndSf4kHf<C6nUYa9yc}%Aj2BDp??@>q1!sTo@M3fuu&)f;5Sy8Zs`Fgwilsj0sPgGEoqvVPcxJ<>0`nUIUC897t3zC=HjU!-dg8tqNH^VW8;bL;+y5*R@f?kTerVs$-Jsa6olTP#Btta*~KJSfa^^f)csbDazD^hPu#1?SPa63e+U11`z-gtZd`TAOQhMT`7#_0Ck}-M3a;QYJy6otP2XNLdszxah?uP0%%a$1*xNS5!1m%89)SMBApxoO`~CC4HuHg0_Z{lt-(VgE0r=~f;LK5b-@J`JTO7T0!jpdE0bIVXtGRGWf;p#C=mzg!bJi_j|<em<FUvz6FMgdq>fVn5fdn!0+3i}0*eT!q_K{tDRcq=1OU^L04y2}N5c}CRFzUJALN8fk_eEdB*~KE7)ct16o45K7yxJp1VIo0`=;0;p7Bn`S|Cgro#ufNgQ+e0TUR#_A%YdMWoC;bsX2-Q7F+^hThXRW=&&#6i%qStcuIUDIT<&f;zx&<H^<q$7ovn5%RK#_yyk7OA@ctHqb~=1)}-P)aNGE;9!EM+zEB7|wlQsM_rEb!572g3>n3~=UPj9ZVSP%cyvST-j<InH^ssQrs|=W$m0#16YLc8gia-%giaB-C+`@$bvhL5}K#9WwHMfj|gKSZEEf1#J7i?a@jNst9#T;!}#49c>0-F4PhK^zX9iD04Eiichr6{sVBr0b*!|HY`jseY)2X=|R*6~|x3eDXzlfSK68+?G?)8R-Wm)q{O$NrB|yQ?hi<qho0s3TbsYh|eH!j-`62Iwk7LR%W7pvb^4lDXTYv{io&NLH2HNCQq&1Os=Mw-NX9B_H`7GhL+(aa8msMKp;6>=gPnP`fH<XhcRaN7Z7KCTRzEm}p$ew#Dqw-NoLI>gei$sMZR`Q}k5Qe{kx1XULEek1+2*x8Pb18?i@r)Us5OUzQwmc}<TTu>qi30NB-qUlOw)Gg;KQi1=AnZBg!U%f%_1JYRSKqCQR$0A|fwnL-SJ9L-uoyJdqj;VIn}d=2Ov`axS^C9GO@gb=1x=HjFMth2!+rh2sNoDWAt5d36q-x)$FL8e%K!@mxv*4~*vA8SX|7Q~?-iI_Jjaxb#csekWAX@60Iay*`Vp{N`Yz#ZrbN$SK+2fM+S@!F7sbj7#nT*doq=`p0Sl$G~$dUsHCIm<D^OmiVlan_(cqf$jQFW&$-gktkzm?WgUHlve~W23ucK%j(V4{AH|GzBn%t75Z(zpyZdipqf?5QoHZnRWE7mw4wMc2wDaou}YH1j6_|(jS$tYT}F=^Xvnao*fw2zCBOP^^7n1`~83%O_ntAWinR1i6t`TWieIvv`_`%O2M!7+q5!8T}9l&<YQvZ5#j{szC~b6f5+^qV$QokH0cH3b*f|1%IX-yx;ihcQeu}Q$_~m3$X{8jCj%1>#>3`8z<4n5OAf=azs)4xxo1i=E&P7yQ(08g*iK)YZpuF^i^}|kZD8-(K=gZla@O_@0P{I1aH(iNC%UlD#7(2TV^*<WsfdB-H)O&xUE}M^a{VWmf!`L1c0oreaIgM>^Mr+>L*NW0n8nz~L+iTq@ULE8wO-X-P5%<@5cSP`F%t@EuS!>%+{?T)+-CR38*%BkBw!2P5epz;Dywc=CA(T)iX7@}b5X<$`Yx~n&gCbNvp0&U(yhb(>_K}6U5$px_87~<y_#|@`;ZY%$5)gV@g_25&UdSFtIA5^#1AhWE-AxpC%`V>6SbW1Vf7Gcd=W6R!g`edA1nm>@0$O<Y*ozUy{+1G8QXk%Zxs=0Jm1A8v@u2j(PZ7c977eTGQE8c1Ri;{pP>0D<fJ^jHG_ZYhXo{DY)zGD?w+=i=^zxARq}%ME_idWzMd24_LHN~^Tpz|0EG1%z&or+?Og62%Awlr0od%LC6-Nf(5q0hj1DTr<r3X>%zdN=mcfDeTPza&>#K(>%XP8$boehw&IBXK|DaO2qE8;K*_QmwqC6qI$yrzl_+WerQ!W8ZI)t^kv-b2Cgn@p!fVE<TBZxYUBdr2)$}+Tx#Dn-2dDar~`JJT<=!}4=5fLy7A+=cciHeNgu%=IZXhw=y>o>!nd3NZY0-mT03=O0ap&++pXNb-hs2@x7tqAMI%@(7_N(i{4ftjcIx+QpnUNZcHV`92>=Q9ujci)u}Ii&G*^$s<yZ1Cw`h=%3pcqM(V?sF6fSjONbUy`wd63${>xXfD2BHWlt#?S#Ac?P+-du=KAyt=wS6iGvL#eps$F}YT%4bJ0QJW4Yi4Y{6kaC~bM*RNjnEU79>c~Or6ljh{CMJlWgu};IudZ9j}^;`3nU-N9?Cf&xtS^O?1rg{@|fv6VUI#x3PEkGawdvX3?0I%>Z`uw~Hgo81{Rf4TbWLK1uimaBlO|4#~0f<xw_2sAy*JgT9l9HCt)yQQSXxA1lsdv@DP`)x&<fLf2kR%4ctMybo_u)PKwq(Hxsfr;)@F@Io%{gHNC`JxV(q#e4A`X}kib53;ggF%#hyyUqIb%LkhJ|RR!UziTjsQ3MJjasuAfPo$r;!Q_F*8xqNO3XFf$2q3MY)HXrWyR867|-8N`Rah-ZmDL#6!09_-R@vR~dp4YHN$)6Ig6<GADEd8PW1IYq~c`U3w6np6N>W{1Beb3Io~6L<ogv!hWRn^jY?598ps$x@CYPQ}9ons5UNcckL|Q!cbCqt+LD>kc^lIMX3iZ&|gMl|LV~_q@Bz@XP`mDDCv;cv#ul()V0Y2$Us3#T^XHhZ1s^MG-lHp<%lI>bcpmrrEW2>1>Rl^cTvXDH-w#`=#u`}j3m&L(QYV9=^q{G>?ww2%&3J`W@07JOK?x@t7;UJC_Jn@Zad*t|4N)QKIMuq$tR;kQKse8{eMG^q?(+?v~6SMDbZq0=V(>Pm)K8!LSBYv8=D4}Rk<78y7}$zXj>7t&QbaI)tudRB#!v{?@al{YXMt+&>KD)4jTeHzzdL<4cO`Nx0>Boz{qBI$sBr>55U&0{44zYK+Q};7uh26SE9q18PsAuy6wCBr`C>>U_bp31E4-f$d#upg;0gGE;gb`B_AJa7Q;J{T{^Qy7N1t6@tkJ}*k9=S>JaCILip1d?P(9H59JNIm0~cF&%ux0kZ(Ec5Vk2*0Hv^JD7Cc8;7^==r_Orn#F&hR#q<k+i)*Ld%ibRMVTk<>^VGtA3e9~3v&M=~c5t%9DN8577;Gxn!Wv4M4pT#UZwA%vVadIm@bO%!PIZOlg^Aa-3z0`@=|{0E{}68~RNj4niuroo$s6iim}9F4g_@~AHii;wDSmrI5seeyHo}HRD;(iD@YL&<mjsOaEl8iER))jjyg_{SG3kyo?kM?WsI2A$|1HW*Nd*6|LRM!VwKTk&f-|sI>&rvlPy$M_=ykyQJWar#6Hx_P#>xkLb_5p?+mZlEmI1<aD_!+dKR^TwR5^WT&U;JckSYXJKnoF6@Tnlv<sbhd6}e>x$!IAiKcNMeH+aE9Yk+`C8orI~4vj4y6o7ulM{ljy9?f2st}fbwy@_C^n*hR)j0?PhrSLPq8%r0Vo^Ydd^y}3|V<2jAtBKYcB8qV}fUE=U<3cUhaBs>46M=UZ*#z^aaJH7b^bRo@*sgp>mT(J1&L<xc*ktgUY0vl~d>^<O+P$bBd7?=GZ8&nw7W!{}@6E9bzw$2R8p=``e4WLIt32eal8pQ2H@=+kYp&=JHhLGFPG9@@5a&P{`uP{BNy&j49s>M#cbjoQRwOQVQbbF%zkqGsc)V25Fe5b7Xt@@1k~tz!dR|JPn+<#&z>hL}b+pl)e%87w<VZ=3VjWxZdT7Nv2-7BE9g<CJcsq+Xc^s2Ii;pM}j)JmC<GidCE#!q=;S4r1MD%8(Mi0e3pJG6XR&E4p6UMDOGXFPxxIFa1ABc+*s;P%=hHl_H_`peR(0W_cv`61b=h1J7{QL}xRI=PsG7s%=vMQ0()wcSoh7v_ppNq#UM@&X$C^qUZm$a@B@fmJQZ5)ZzC|v2(qBP1&zEUsL+muv1O8_ITLb^hrAB`Vc?b9DvBpgo`a?b`%8%~Ym;&JNVtjUWFe>|@e2E}6OLzun9tCK5F>bGa38qis4HxdQu7aX+nwZ#>dShp8$(z5`J4g?R4WFyZ(KukFD_VnDnh3U7f+QS4)|0=wTeCtHdK0fvacQxPix{L~X3p)7~8OOq7HRrSlo$~L(BF7d9RW24!Takn_Ydtt4!te%-l>m`kk=%Hv?D4?%D<MgELSE4xX`WWoZQ9cdF8Yk;nLsjl9Fh?0DY&$w$yBA6fBKi4?GHD!3uY}LZMN_qkz5eTm(pgZ8h`+#{K=YLJ6YYGVK=eP#92-s#y52qINoEs@MqLeL_LyoYq)OCzM(TZM7wGM2^3~VrB56Uo@y={_CTUEzgP8G7&Eb8V4<+cN_N|UMJh*3EI$t>C6dFp`KMo0%ZIcld(Tx4?3+xS&%7p#)?x7C|A+@7<!q^NuzzP()x>bS&r!|Jdg|RmAn}7*6Gkc9x4wvWO*VZzYx_w|J`d%7eSo`5K2-*Lc0tb|OH67Qi-9D~a1w$NBzZMS|K!uq?0Y3U#7e-%MY*x)+^BLn%GE0Spn@1kJ?G$BrS_~=%^F_;u2Q-}bX)pkl3fmJyq2MHYj=;o<ID~dPzJ+^Q;O*~9|b_)b%YECQVVyK?y>&RfIM!8z!u61ZHI@lHcKBU>4@QNpQXxrS4;);)TUzQeBf>YqP}4Yv;D32$FJ8IZk2N_XtSEiWvdnh#%L3Vi${@4({W{np6+4{=QR@i?nKwqH)%!M)QG*6a{`uoMJ7}XGn_|E#<qM^b9t94@J&_oLJ{?<?vX$Q`cQo4$vkX_x`-bDa#T@16rOjz(OOp~zQqZ*g`)vxXSS^0i?ues-IbOKD>%qr!6G_%RtIzNF%{R8lVBC}WW<R@ZgNs5moH0DrmUE<vDrV6eTi@T@}Qg!I~$mD!>;5Oo<ONJ{jljYhjb?$3`zFbR@X7p-8pn|FzT&<`VFISc|&LUG=-%800E_|q>Q<KyON=nTqhM(I@6?%^)`uQGr0Sx`Uq5ime-ddh~*|#NuU3pW?Oqki#J0aO68!{o|GbC`2ry1p<bkr1^x-|Czmv0a6q1-RTDlc>khirr!3@cO2vw7Dv=>HBNX%#7v#^I_i_KF1}gK9f>vC%;upjpZ2p|>7zp@w81o9JFep^nXUvV}z)P^s_XSxQTd3WPB{VbaQDHKjt0nk&*}qX}jRE+V(b*-cZT{v>ESmr~gAO`$$Kv#U)y6Ds=ykt#*A4y;9#)0G&%E4gJ-WNwAYB8WqC2{XPp-qcmiw(~s4$9BbUf)vZYYDmdXO?ccIf<X2!=(^#T_01pMUwH)V*w!K!tKq+d6tf#T;3PXxUW~ZHS#J<XDtBfV6z8LYk=OpfpE?(0d&zk!b~Ea?nxIA$krBlX`ONkvBj|AFiocX<ow5`i5377Jdz(@nL<cE7~@j2-{Qhre`t@q=b0kW{}OD)?(#^(*H46G_J2LLTM1xQoo~CC9=8ZrqU7$VE&+TaQDf-JGqMl`iD%AQ>+Ty^a}mWH_lqD9JYO%{35UP%W@{Q;Uwy9q&O*HP7LUFSN5jxw~`^82EB%L47#O*rW>|C*F4rAw^;V^3RGp!NK^UQMn1f@7};)24#A?DrUp)*o-)$HFqg1@4hA*;LPqC!HthCgP+|^Q6>qzCG*|~7A!Lr&W|jHo;ZO5QUB|2Ye}TJ6pqNIG(Z}4z0uQis9*$WG8hb?5jIYJE%2}j$L*w(Y;t~?k8Ee49DeD=W^RG{aV*3oD0%j>^GnJ((I%l4qP18ZWRFUBzQ_U?9=k7!%5|65ZnN*FlBsfYF=D;^y5;H3xM&RqviHvJE7ulilA8-O~ozOi1YKlp)4jxi3Q2@2Ea|~7mad5TPjERj;L<B7|Wo(nT=+k;cCrS$v+?sH+jP+v;F|qfBMrH=gk$^g|Dtb4LI?&*S<fCdJ4q`mZ#+4M5-ddDOHR>8zCyI9*W=#H_gYhqK_>jG*%yVK0L2%!HH<8}EjWwnO=bcvd0tkHuy=zGBEv%P`eA17GZEyf_sU!SF=!W=kl59~mzjfAz#=#b0U23|zS+`&max3X-hiKgb4dY01=ZREyxdueEdVj9{F!fGwgBY;R!p?)f+P`SeTaEv+rcvM`dQ1$yu%zAljAPqr+Vtrk*@jv>Tux@bec}to;Ea+n3`8&4B<oJ}UJn}n$kKX6M^hW24MIj1hC+Ian>4zn<dqe<&Yk;tJ-ynBcO;CVp~-LkigE#>=BWVj3zvSb$Y`U!KG2Y>I_f7I?}HMDZ0R0DZ+l+0z-Irk+>7egKoruhM@%gF)toXrjB0W|8evt{b3aoQr&Ro=RjMca^?HPUCaER7OJ3MMijC?|U{xvz06@Y7H!l)#gIrw0X}y0P4<K@EN@0%i5aht~LP*m6(P^n}%u2KXvL%@UU0jK2^qB-f51yBTkhhs?$kcxyGFyLM(*bdeFY8dhONA(Nld~%GX5|szp-ATUEmH@<pvznh*a^(HEDh8*E%qfFoLO^asY-opq{_3D4j*aUkFLF@Pc);IQ*oS6pl~x&#dPfz20j>2y4PQuOxtFY7m0JG{Y2BBb{~I!2a-06;TDSG8vQ(NANWnPFkW6x9_A$x;|fB-es%Y>OVDx@s2{6k`cjVLY_fa4mWi{Rp^d{|$<W7bzvt})Z05=oyYLP-nz=iPgyaaLkm80=-f=3(#qu&MnUn>TW{Pv2;vK=}OKUkT&N06UhDCk{WezcMsH}@WVui&4_d1HB#?t2FmI`8G@zMx@_T!qMgN^|ml11C@e@FBM;Jq_k!I0F@I3D%iQrRX^??6m6mH>hB<)$G7<C|XCGkQ@?!fjW*5AwKiReKwWq?&O}Y=1fHLz~Q(VM|PfkSLSWSm0jUeto(W-D_`s;XZmzX|QJAt@Q4quNMFo55<f0<Tc|MYIYj(jqeWB22GT=SIOlPd-15@0SJ!CiuWqYp1I0wu9kXe1*w<35QCGoIv9``!uP!zGa0te4qSR}Lf@!!#}SQ%hzX7e2+_!me=sH1GR)0*p+sR~IW$MVrH~-Ch(aPX(i6N&>_I>gpKD~+CgxiR<U~mt-qurj)U-&<lWfjM`0etb7g|)!`Y?i%8TUXnHoq__yL^jf3~mPl`l2>=asN9#kU_XLu!1uVG(K)5RWvn|Ey9!D9|jV^o7T$oeh$+uG9Yyjbo>#k+eqbd1?n9gNKh|xEovJperCfUfj@{|c)(vDV?F_0Cf{Bi3on<o?8hbCTOehjyP^Edbe}m(ti`=iXKg3v4}RTne@n`i)#~e^AAh6^9F?bA@7RWOJf(Gt>Q1F<kRGx}3?o8Yr-T}M_?E{`93~&-@cdL`KV)S@!C{O+ZFf4(gc)Yk#yq5Ko9YtuX=fuS_aUK(*00s2qPqa%C;q5gk~3niH%oLiJs@tJiJec%aP3JqU1paY?ojh0YxZ<Wzu^{@7l^JU@&E=hbs{qt(@d_0ECeS@T`S+)%t3owZWDW%0IEy#K__Qcd#3&kXXM0|8+N(LX$)<#vqIp2K?_%zK^9_0f>-n!APcRG=2P!Va0J9_hp^t&Y1hPb<)>|rhHEE4lp)0GjV4bTV;>5n=U-I|ko@DzWh>J)RMFntp;U{mm=&R3&AXML(&7LaNQ;B7Zf;_$^_v@;5GvV^tFA+NEhT7x)-bRv6MelS!7w!zF*ql7WN7N;pA^$mmcAnZhD8bPKpr07a!U4g7k-JWA(2lWHyd{VZl8TJR&#vUcLcoeaVonpd(bdneQk5r`2b6Dil~U+HCC<hNN;19oD~Jo0u<DX1()Is4l*x$?|4uVYjtDmqb(9vC6Hz1Ks!3ABqhWl7HB`XpBxyc8*;TvVjasK*3zpDRjl1$YB_sWn-}w|4YU4zYV;A{(n17aO*`HZ2_chRxkTna1pLOJIDyCKAouvfR=Bx|ani6v&`XiAQp9b-#oA>sEXNU^XFk9$2#_r}fKWb5^%ejJThU#)ZHm1)-pU2|F7OI1-qyiaU5H1uzE{&|<1Qy~T*T!)zzuAb-irECb^Tis$!g_?)b+wab8I0lk2#OX$ct1503Fw_TL5qSvSTwxu0;gs3*b6LC4ehd0X{F9#A*cSla|{K`0Y)ooW1LI{c>5Eo|YDaHc26&J%}Qe4uIpR>{B^5^YRO32%5ThnruJDnIbysv?nQE+s$ymDJQz<b$Xp6+UH}P3tr8QcqiUS4x*i`@ZN{xu;nw)ulVrNBx<EZi`4SJhu}6PHsu}p)+>LvuAi$ONGFe&NE74*GysV}(hmyUTzUeJFCxbw5PyFj#mM#eg>!6f2C{)ltCaMb*UrRJ#sO<Vb{i9HcrYrumcSu~*ZS|*4yWrL{I_gl(%G2Sdc`o1ZU9S(MfFUG$9zfGjj|Iz%g*Z_*x@(D9kdQM7`e~3p|>uUGdw2$hdEtT+gw;gySCD@8IzF0LV5W3t!JTeH*g~$6BK>`8cC!G8?YzK0ZfboxRyeY1Ti?sB$G@sCBL@~qcC~`k^p=FdjOS>7U6tEq(XiXtW1!!KPO$DDD*bSw0rJ)SS%?LX8DRdNI@Fm@Y4GuVPKTdX<5vmFec@y|D+gFJLNiL#Sd#2TK2njPzd9`JYu6V$|!jZ{Lm%jP7K!G-CHf5(C(B}jI*cJ^s_MlKnNTlP~ac~4hB07I4~d#6%HgR90bgSa0qZvARHVBBLYGQSfC(5k7-?@{i#wP?Mi>7l#(wwW>z1u-tEX+WaL9O-$<@UIQ>-Jab?`LABkz=Qr^=iMMsO`yPIj6h4Wx>9X(N3X3jfP{nL6FGau5=tYNN1ah5b5UYH+7G*(uHxy>JR2jj$wDT`pxbPT1ARn{m2<(HBoPFs=N({>jM8_hjE?u>Nq-4AKrH#i|Z^UUAjbh=Jy#dqr3v$4yOkz&k^^sTTsC2jIT8b>}@qZ?dR>`e%T9yZ9An|$l7T?)GXs_lj6-*@u%B*oF#I(hy6L4KK0U}3B-7Tc+O`Qzp2`1(bq$E9*k&?~mDSa~GsiF0>fixB}~khs(<)lp&)5d&3_3?Cc9HrTH>$Q!C^5|JRt%OyX2jQcThji@{Kn?#f~Vw|o!6sgOP<YaB-Pl7i|@p&uSkPt@*sp<>ebG#Fd(Xz6*`1vO}JniI~{117iyxk4yWhbMxQn^XW&6l3-Abx8tKI@`qNa1@EhFPC=42QF*<2t@e9fR@+V93FIq=s=8wao$Jz!FmAlG1^d8JQ6glQbFDMkMBvGtAzK`xu}k1~EvWo|I8^>q7Cj27kQdmd+qjZ&KxMc^~Wc_W)OSXK@$%c;y95fVQo-p?U~v5wG70Amy@24Hg?RqnD{BBW?k}5T}1D`*VMFakDnKA^SP=5&&i01d6t@6p!$R>qv~AnOw~}HhxrI$p=oaO2K|t?vEg<eCj<^5A&2585KYpSf}fuY4JgL@FznwCB|eG2Lp&>05sST+Q2%V+GG>#ESAm{l=Q&VI9=oF%Jmcp&lhel`nfpIDRkiA<}JG(pjN9l;#+zI4D<*RLP}Q}wn*=Va+)15OB^%ft(qZ=gOO$+q2@m%K$O@ftSFl>`@hNZaJ=QulF%iKmDCG*Lv*2yghZu%30H~IeDWV3Dsp9^9=6s2g+f&22}4PkJSUJq%CBnTdK4(C`9Llos$3|rK)A#4YVZVdmg`Mh(AI7@92!Oi*#GEuLE8~xf`t6AF(RbHaPVfs_*-LwW7u8eyUE}+IDF6g1^`1k;NGhpE8z23Vk!y0hAaNQ4KJd+S`;ySF%gwFKtwWnU5BW`cbsvtfAM$z)Bor{?$!1`-Lmt4=TJ0(v+l-jt$^*8Xg3P_@vV&44IV3(`Q6Q_o_`(c=~g^^y^44|eV(<}gI@ky=qX=|9v1CYPsUwVHPOpl1_Jxf*3odkIe*P>CG^_9`TnQAHU2B#08Sz8|7RTj?gBViMz3$s@n6UWqkzAq39BsKo{d1(ThMR4{IFe5_i(=+k=rZG;J(I{?E`?8+Gk0@nCzy|L(&!@1yLkG2g#z7X0;vO<jbn@Mm`WVQ;mOdt(Ct>Ya}{7Yen9bHRt8h41+hc&bRrQ>&jA_1FP<#Er|LQ%@&&GTrtI<yUakPJ}$kJpWv}>3)~dch6QYhn@&VJ;BlS4?2cDwbGUAiT@Qg+#BpwbFqx!Xvmk#V*R(`rew*-&0T=EJ6fH-}_;qO59LsUtYkmur#grHB4hgqBnpY9|@7mvU<0k^$dut@F+`d8O%K%Mpc7T++D7jbmI769QL!;t)fn$iARdoE{nK>=SskWaFkd;OEyx=Fy7b?SnMF@Rx1Np)<vm3!4ULq%4c~TwvOsV!7%gO)+6Q@cW8Y6`!7o9un7(*zMzsYq_-9fRGtmS84C}k$uWHPaa0TKh^9yY-C2_%BOs;a<*nVt)LrbTa__dTBoM<W)z5@e<$LZ~@|?j9G%w$V9u&B`m1OgFp|Pts`LisvDZAgQNd=^ahG)OH4vZNCKTG#9`M9Jo}%79_-<jeUYB_#YoKX7?>VZzN-3zw+T|iz!<#5jSqAhQ0tzcS4Ua(5M+Lc$5}JzO(zCS!BnI)%^t9@f(T99{-1niP!$XbUer5@~6T%YM(6a9ujfU!Rg}nAxsR^^vgajV%VIK`4Vf$2&PEMWGRV~xpxN*)*W&rp?HJr{pdF+i}A|A{z2BebECoY2+wDNS);2<u)=vfuoaN`{EpNt-=KI2Uf<&D`iykf5rjv1^Ska0g>tQyW*-3*L;et}-yd;^SX|V68X@P6F@5j&AsK{C$$Wn~zEY(Ep`SjXNfz`rnR5$6M4HB5gnCH5&pGhngnZwXt8fFZcD}wjyZJe8d)l`)*NRO-e1DjV4jaejDz5$03kwui3w3%PMHILZ%^v6&kUlKalH!Ob+29z*+2gV9ys5$`v@WQHf(HCwE&5BQdqU$58ivGu%{iif&UnZ=Vhn18G>5T8eY%%=7imrU5FG?gC~=x+;{bmlQJQ|*_kvouW?drl&&;bvU~*;pkDv2F(Lc{xEy)B_8b<N0^0{K!CHa++)a-7VL<r4vaE4+FjlN3%IJ(Jya-Lvl9T;zuG7jFxXXU>+is56M6~X&(UW}<98SF9jl|mmQ7)v7b5+{X4`C%v5yvcUwMRv>XQ1WcH9s20>JWdTmaO6f5Op{sfHrggH4?j7YMjGEEFBSK@aXUxp2jT0_vH9X=UzcIpaY1MYD-b%qU6soTRioFYk;uK+gg^=yYp%ElbSy!;r5#$HDbbL3Rd{JcGr~a3oge@9iRv&$G$wbHZI(iBC;3z>%gHWIxtpx9evHWO(9p?6jqpZe6iv=n(FVrVtUl|O5(>&Jei}_ImQ!3>(tU#1M_tgWi@Ub`7M)h@FIpkA`YQj2o*pKd2QrxuXg$~o&(XQtc+|;&1}&-7cC^FSq55E#4EDD5&?VfKy{0^pAPQCiVAfY}JyKltG3etA$kW-Vdn^%nezuxpodztZ<`Hs^z?~oCGR3@ra3@rrb(f|theboK6q#%p{_1d{Q(WbMZymGP^JjMFfbrx~YP($_sJSOP0<n(|8;R?4Qm)<)y6i%$jb4_+f&ts~(5C2xvo*R8lDxGQ!03I7`KL6<_2Z9QpQ14oz&rup&XkL<I(B$q=nQ58$Cvqopb2HKLpnn7I=f5k)4?9Cb7w@`7`e8(`Nc!s@kNB`Bs8sTKwHO^wymQE6axSHQ0zy#!*KY=E)4`*rGrQF);f-qzN5Nf>{S*t(kj?QPe}41hZ?lx?xb926YTQl#0&;;J8~yw@I}G?c(VCavwplF$6DWMKsHo9ilEiv`^7(!hA0sKiZJWBiVsCF=MxERuS))rj3bjmg!XN1BVj-tCz`32eXEO3rEz)EpRwyD?~2YB`lJEbDZS~_M%s%h?((z^bW03`gyNf%H(@M%!dy|CHS#Q$Xi0QBKxjRtfA5OBb}Q{B11=ZwGa?=nEC)auDLK8tg=1n1D{yMDm@jUnxbguVvfSebygb#F&c5Hr4Q$iX0LSLc(pRgC22Cu!BU%@}32~SFIJH=A2DZ}8u%TSaKGm|IG@z0-n{@q!swsefEj8vU@d|Pc(+cid#H5ncNas^Zrm1;Q;)j7}Gjnp5n=_$fmay{yXxKy5!TyJb2O#6S)+4^f)ohnly=$SU&tF3D=llkUy1`F8_xBdi##Xc%0s<5Y(1*MiiD&MXje_l3m8Y8)4X1O5hE83VL3UN-0Mx)%(kgw9#gqeHs$^ea{?@^Jtp<}wVJ?}1OKVfU9AwkwCTniAA7f1oBSGEqK9Jw=5vDcsKnGpLD{FB#f2E2gD{LkokBwR!IbOyLDutptoHDLMGkPX#!-*2^^{N7TURPr|asl)CRU*={pYc$T=i$lrsEqS+a5AOu`!CCK!H??82*kH1vsn`a-(p86O>xg#R)x6a!r8#bL=c>g*a9~Sqo!SSem3ROoRkV=_rI@MUEne4_xn<PPAumjQe(So$bXcBE$nk36}XV0b2_7!oUQ~gbOnQ&+DS&6^15v96qG(UoXlwHoI(WFp}*M)eGgVHlM&L(CeEKP(*C9j42Yj>N6u)HvcL=%c=%5(AbaZ|$Z{am=nb14;1<o!pdd_?2qRkvE_D~g)*rJ4;(b_NzrPZFbaVDhu|!3Hy}_CQxBg%!0~NExbN=ogcQAV<eqoYLQz;R0Jf>t4BD%r}tp$62bPyVv6hK!kqjV-BT?NzyBRkp|*9~p^vf<iZ0GRzYN-SNh?+px)JT=JFk9Ri%Y4RP(NUVEn-yj=x$>;gK`f!6U4U4qAW;7%4x10r{5sI_~#YLdDznN8W-3*&Z(GXS|-oGl9p3vBd!67qOF>r7czj|=kYA{op)j*q{i|9s!e*UUiYc&x_?KS$XPw0&qlOpiP^d+OPEEkwWRh#J#me*$hptSu#eRmu9?uAna*qnQ4w+L-Dc|f}`*MQ*4z$o*E=OjCBeZgwfz41_SJ^>Acfq52mm5x(3Ex21gkg6aV0(UnwI1O*>F%{MGh+EJq#{@fzWsrG+=qQBad0|<ZK{eJB6|`a5oIuDBS~#Sk%>yF=SW-kv<fMTi1;h**SZ%7alVTQwGDHAV2o^Hreo*KKuCLKd6V~xK7(sU-hTV+9yH@2jPgQu6{0Q>^BSYTUk+$w_-vDQ(1_-f|ME{TAaOGuilDHAg3f$Xf0k#Olr_9*!r8`d6-PRjKNqLx-CFcmi_HZh*7#C4{Nf@DS2uK;cg_mOi`}&1^3^Zk@{@qu!dDYY6xJ8>QU~P>*vS6$5e5y(8k)^#;*<O4cOg`=LK;lNlcFHkRyJcV0e1p6|?6rx?ez@>`BIUiV0aM<>|Nb0LX61^7s8s_Xw_fajUh!2WO$xod9~sA+>Z0lK>QDJM7ux4t9DaGEA1Tv%75f*Y%&*0#q1zk8#w{>tQ!Kfv3b)TSTBhdL+XCk<^Op137M3f=T0mlpk$uQWniw)3JKg2Byh~DKxm3vGJaYqn{VtcS<2^C>7n19G<z2?%h|;UXaJg?1t-xdQl}-iPSj+n?oS;Sj+KIc%$n1K>FfO`R41BR6j{NRmGI6Cbs~Zsc<_myi|0}%gwUw;$80eM+RN%Cvi?r-sy+lJ^3`vyzN8RaN*yZ)YZVhRVO}Q#lrv`S#W}5b^=+(<kGsY#D?Z@tv_+gvTy)^odM*G`^t_qx-0D5_d4kTbrlHr5KqQq|wQx*FF7P0~@&DL?kN-2{}DM`N%bOe$lxB}P!)&SH1HfsiPH05EbW;u=UpUY0k*u!MhQJZ|1D%qrZlMJm?1nJ92>XAG4)9^BHpepm^2u0KkvM*C1y|fv+1ru?vA=+dlC?g36dLw3<#BWGSCQCbfES}$=Nm;2eRInXFD=Cyo^<?mJ(hm}egl6OyVH-gQ6(l&6q=%TG@;k_@NQ2Z!HnXI)@W~0WXYJ!Oc1ZC?7IKWlpXH4M$0PmSuwz_2JPCf+H#$ZU)mRkE%~8?epwOo(!)>C~A1IBQCN+_@q|yvRD$xu<Gk<W0Vy&vH6@wH3?WDAsC5W7k=tGXCa#RdUeiMm8Om34RFB@)#%1r1a<?*om)NGx|YgMl(!YY+#k(aRM404f=yK#NYlne=)M@botQq?o&e2}-p7>+^mm1T3696I?T)ytGb{@CV07?v0+A%lCo9N8*5ti}r`=4Vr_T6uLsa!{FOvz73#pQBZhFuAi$9x=I%nJGMiXt<$!TpQynB9Dw+Q@941_8Lc41@pAFM8Y$<!BbPkAxUHZv)54-Op$r5e>~58HWmA2LbaK+bKZl{a5FmJsjJpAlnkU7*G*-08D?fnD)xLij+19`rTNcggytG4dE^hj6Dq6<t-PFB2usrvLiM7P%w+03Txvv&GS3@QM$3f=RY;T5Bs8bGB+p5HC83UrsPvd}J}hxXTu@jW-x~48Gln5`d*vbSmhJ!Q`GQU;IaSfP*+1-yGmP@dH54_J-9Z`=nqOK{k1SZN7Zr`N|I=Yar)^4#k~<@0k~6v<WX^HvWuRc^Vi9Lm3r#sf8jEC#xkq=LE}MqOB6;?tA!?Z8Mzxzb47Wp@5-LpgQvJy5Fai)1?1B(Mf_clq1{zdAK?N3Mpnw4f6p+9G0uT@+JGcM?1_nSN0L}pb9t;r>9z=-1f(aG~-~m0*KoG}~wUi1vdNN7j+tncXK4TIMZ_g|~Bvk9Tn6Uj!MZ1>>qM21vkThPML=lWCZBFDX!TTmuHI(row6d7vPRhZuBuA?IQ?f>K3_2$zxn@}Mi>VWO(e-ghgwk!I<V_LFvFNzoa=wZ#kKJc{lR*iO)uBtr<oI@h8(I};Da0#`#>Fuzl)Ck#OQ~Tp#d;y>J<A?i3m5U?HH%<b)6-^@>3A)_AI{9P6d4!14?IhTS!b`uXb=jAw5W3jRJBP5qk<3&D2vI3Bhn;yHRS;l5d)LNkf|`GoH-}bB$dK22lo=L%@pK3Zu^t;{}TcVN@!1MRF)r+tfzkn2({^-?OL}sM+-XGRhos=UjY90CX$NFg`LPk*XrQ(X-pWcXJHC%c%*w;rXlVEh<-x1ar!PL3VeAnDYU>dlZqd#<p%=5%(@sxN-I`N{Wg7~P>e=H$wy}_lY&_Sph#AM<4I4hC7!mWvUm+-+?UL_7m#r&uE&!=l2D7@aD&>22Cbn=5%zeDH_5p`K3wy+7j$8!wabx4{;-}NZm=Mc19$xuhst8x*$2N2KIzIt^Z*Wyg{|ZJcOD^9M9vjaGyy*eQW6cX+@;|Cnn1G)9%;Qng2siJq|ec4kwH|%Ks@Am?wWnjezYpOIHp*c>Sv%ILBkqf`t@Fl5!Pn0YUt4S``47YVWDjC{bme_xNtNJ1>$R7>VGJ<^GAFv0ZVOuwObD?+Qqv(@8cjZPDmq@Hr9>KaViGwYea+@@a2>^_N@1XnVTa*{J-@3XTiD@(C`FEA~YrbR#pp1VnCxn`$<@cVv=NtEV?J#HQ@VI7z$d+O>cKH8P?ez%IX#AZu8_4SN8I4>it_RB>4BI8IKSY-^e#YocjAN^rUqL;0`rU%ON?X0C3&gHQW)y7_OByH+~TF1?o%-;f<DyX};H@gKkr3&Un!Qw#n6!6Q8VB@G<E@fnR=BG}wi&;dO+gbPq(FGl}}h%O|ea1IcIK^*JgA8)}Q=p%9C0Kh(;mWJ4#|4Gq~55davme@%ju9=#^Ot=zN!!oQp1<wjl`0^*-1j$ajbU^YD}FhC0(Iow~t|F@|b0$4oxQ)y0)5X(FBKl-_nl{{&fO2LW^n!<vo<r;{n^8N35eAXOZ>{Jb?J>EBq;l3{i2s-_6K$?IZnEzCr%F!=^hzi2+{=0(H0b0Ra5O#9`q3X7pdX(GhrfJ&g^X=OB9!p|8jYz)fB@xg0UgvZk$1OrMWm~Ld-XTZ19-oIvDuf>6&+3-Jk~+g6rj>$YI<>7raZSdb>iA<+W-nA5)fDVBiX3m{K;58mj(Kf)lo@{&Op_9)Sp6ONQGyT0`^F3q61%jd*O-XVT}7a+FLuA=*^9|RH^*bp-1vYWPXGp5(7GA_QBGZ9xu|_ywf{Ic(>*1guHcIm^8hm_{l5Z5v$x^=<tn@u`&>|RQ%VD7_7xID(;mYX<n|W`&hjURcN`E-u36Tnd2h5mr?0KdI;h*$xA5+h(UH*D(u?wQ0HptkBffQ@_kO^r_>c0MaTU2>xS{6E&3_R#^)3l0tLU1A8I^IuqJ9Wq^5fk_G>|mCa#}Y*qAYYM|Fl7dkUJrkime_@e*D(Sb(Z7qq-dC7t5SA%azqW|qq*VlE>`|9(ic+lZMP&+58?+!O4=DzNc3yi0(D|{MXdX6LCKNnaV=w&x?S*b0_w~xQ#bDuQoiwHaxDrXtoFt*TEr7C5XmSGrpm}9faSfG47R}F8J!~R#n)@GgEdfBTR0xZ+%Lh02lH%^a)j4|N**4^Mbc;Ujy4aFcw=JDW&#5i&({K-B8d%O8W<5klm}c#t~s1#^qmMA9v!+%r=ZGsGwkr51Yed@J5xRiX%v-Agpdz3#l~9WPYGm@%>8uQwi3qy34Vn~TZywbN2j+35a7Y+FdsZAH`YGg_%f{$f*=VSmv!?vHdcfh{A5cKdy4_lYrbHOX{M&hC3u!TyQ1SM^1){+>W?b6<m5xF=Vx6UroniQ-#tIHAAfadJ9e<|N9n0r20`n3C$Q3aGmx-K*7q%GM}bhn%N`rkfA@FeMBdH)xWCq`ByA0n`JX0o>FaX|1?%-s42U9A;Q*Fu<-pS}T8ROe)WPe_U2~J@j>KkReR|m!u!>ls4o_O~B$^`r1j47!MGG~2Cz4|qo5U$E^cCtW>8*fhejpU+0eT&&UjKQXKOhqvXd8iLfg?P~u@qkbq76;dpP|}Foi`t#L)Lom#;*AbnF-i~fVM79zZRodcgwCW<t{aA15j6;`d9%G^^M`TM`IyB#43f62bIb2oYa>|@J_6JV`!SP*~Arxwha=Iw?A)B@C{?(u<2dETQNE3C~b*3-b>0{MjtSxaSPx2&oGr%>qC38e7aym&3~aVm5VG>v={sStVDZyga4d;=D_tz>f7JWZZl|7vL3Vzhi!7$-?|~30<$>@lmZ~mx`pkWEG9ICgDe8$cCBoiVPa3pt|34{ns{=yiMYl5`WSoVgjunr4hNmO07f#^$fjp;CT8Fel)fdy-`uKXMbAZBZa;=YN9+ksKa(DIQF8-M<c!`cZJ-$J&U}%A4%zaGl>z6sXqzkb$t40xi_QQhu>hHy$!{1Hdfc^GWLKYzRbg^;^|O0U37;Lj2T&3`lqqa96D^@x4C-aEd2cKv`VBN;ceP5Pnm7dlRHEp&2GB;=@ZQGlD~kQ9Xh81!dEym`^50^Zio{;TR0JpY>vmfn_Hfhiojq@Sp~yz;SjH=_f}Tr`@c~~!?Q%;8adRjQy-AJA(^JnYL@jUetfr(CSqtXPxt9nPalwE0yP2u+o|X;vhl2$X8;b-=QQXAX<x_-F($$l1Dj3;DG>cTxYa50Xi8V%G*Gpy9JjrdQFYJHXZm1Gj=xkCp3;d#J;`9kJ!ZQrENT@$tCuCLhor*uCqC)3h2v5%k3loTn2k-E|R~QGErNduh3TDSS3zAq|Ct^HH98%d^pP9pTWM;t`Dw@tEPKiN$HTi(vSXoHvY}neXcjHI-Fc#CBmB1vQze%(qMYD&)ga<b*&{iyA4H9yAZ^09EgA;qChWoaPYlD@VIxd1a7u9!VJ28>@@92dL75{(T`=aBnbL+u}@TF$>pLjVgmGCw6Uv+h5J@)ueEl<fbRRxmk-_bYW=M6hyu->GA2`T40Vz{amm|}Y!t;cwd36j$mA+e|bV8$^AE-ggE=54peKfkPbaY^;@ie(Z+_QyF2q2}a<|1=8vMe$flF{{+DAv)b=KPMIB2-xBWo4=TW&iW=p9`Rgcb@wagJ=aiq6{Nq@7@PNq2Wy#zfAJ@)#r(}k+R$Op9Hh8RMyqi(O_<qEgTdZD$>7=xiT%TWh$o+m2`tYF;R#eJ=CRvV=PM?PQ@309!%oR%VZaFaE2ZN&#@z1FGQm*hEp@IF0K_5S1t0tQbC|NM^uC_tlFX9>u_}jOsO#pGB_=A7p6i8Op_-H`uE0L3W6C<pkNRejfZ`8HO9;I3W23<9t5sNwSCMzz@P+^w!rxp22WuA6tb*$pLka;O;o*guk%uWtZCJ~l2xrjs8n*VP-r5shs)0{nzOf>REQk=~WQRcks+|+(h=YqoB_zREm>7cxw&-}MCNV*PH)lu<@L7<$j;f&wkY}(mc+BDtv=9VUfz*pEB9!9QLs0z1h=Uz&^~ey@=Nlzi8JGNoJRrx;@mwT&Ki{o2!s2i@FS<!)vW}Kq5b(7DofwEC-N?e0Z*Ltu7%S$ZYvi6n#cKfTQ}()EP>S>|KZr~z3S8<5di(*faYDazG^~qQfTZaV0yu!Bk0D;t!<ZNMjt2m^5n{^#)F0LbDGn=9o*Od45#?fL!K@Ay3qsLIrbc*nJQxw{SYp><>B3G~+bp%{NSIMb^QNlTKv2+4^8l=p#PX5{gpEybCAQ{*^%d$l3jw+PR$4;k%i_etpbBd~eb_KiEjR#?y43qN+=UZD5;v}Frwbwx;QcNBaWm01Oy8Co4hd<KJFvdT-Pa=pUUx$2KkkaF@GC)war{KN)V2INGR1TtAspsX{y+{b&|NM*N;p!fK1$|LL!tyXTLa4j{R)@0ayRE8K&e>4M?u=KJlRiMmaT2uTzCO{*6Hi!c&s-U)43)_+o1m#9Rh*9@FMnr3*b67{Yf5alWrjZL3{XYli@fl9QgF>A+mGvI##5dTIs10;k7g)p>T873En+BjpbK=;1T7<!=p=2Tb-DTTgfSUmx!$lHC#o);u;X7!MTLnjCZ9)UtGS6vvWBoT0JJQx`x{+R)GozmikC!?4FlhS+mma3`$Kh*G8$w{b3e7m6))Ea*Q{(iEfTadw)6|hqZ)~2AkT8xY8TMZXQ&n9q(UcXXyX!^~qA9)nYmkM;r};!7HdglFilw99*?Mew;E;s;i67(tf2lVh}rm2?>0d3u8ht{o<TQJ`=V3RgLSX2d_3$>6=ljpPqct?5OEKbnnSo0h}=@=)(WNy>GW0*&JYX?GQ)lob}zP3P0j5?+fF%@pMt0!Ii3&frU-Y5otg!bzb|W4#Er~6eL>U=p&JB9YK5_@Y7G3Njdfa|G=lt0BAMcL7VPRkchIM<bINIM2zH1npfCf)-lqM&3xC*9Lwm5Uz$f)7muTiMA2~<p-%|P5tZDXr2U$7wv8nuT$ynnE$APqjJ+i)ghpVS=yifw-qKD1KFWU>ph^%nBmXJryT)FwzBIs^yxtJnd{BCqibAZ|wlW*OZT7dEDG;7#q+1Xqgb$7Q;Q{ijMrjy)^aH%<;B(QMig^0V|ICZr<bmuME<0UOsGH2kJ{(sL(|-hzMalXY^AHz&4MTfy;pP`%YkU9-nx@WQ3L31JbT#<rl0aLzk~LhpH8_zB`R6QsCE2KwZtxHkI(2q+wD4o_C?TC|Dyb!~=MQo^-d)!gcqf~_-{C`+Mr>aN$J)IuW&ZjoXVv1!!#=gA_;RCnQ(An^xa&ukRf&URnz#DQ(?>ENGA3xQxpXC>)5pX8vpYq|Zgk8I$QAm*F5$2-@i?@@5bS(;CF7viM22O^qz3EkW{pHgIsCMHfu^tzqcZ1}^qeiHOK8HLmtj8eA0nB!aB-2n?ivYL4FQ4e2QGz*t}J)|sgMmLAHY!rb)8aqHjKj;__?R*d&t@+!nRDD{8gYO9?}>6n9M382-CuTfM|#8|J-H0$c9nO9Sgo#NFQldb+#u9a-@fCf&>!Dt<=Ks;Qd#7vUmpGKNT>73=s|vGdvWDBoM;9M<~kWUuBM%T09?Tu>khlCJckY9rFYB63#jnsSkvX;n1^igg%=S4`@_~4@A&}enBuhq3~#PJ=~mEytZNz5Ggq`b*ZVrTlJRAZ&#fNgUL*n`pa}mbcwg#;4pA+;2H&Le~`|mWDkmWE1-LAY@xL7dhtM2z}~KR<SINF;`g6&lOG%Sbv|5a9~h2<(ZdpJh8Y+U<_Hhg`OnqKQwGOC!U4Gg{J;rfL6f(vGdva|e+j|3o80FfQ<2;}N!k<upwJo!Q`nKfKSXn}|49rC+PHa~|5^?DU}%x2grNhPi4{md&`PFC9%N00w)}!EJ6OVlziWI5*u=K3>9|(=z5Q+Tt=r7~+hp$F$iHpN7d|a1LLy;EMz)VI+;D{#%o7i&hy+UnWCWBZ*-$&=&=V~V$++iv38ii}Jn7z)<l{c03Ns_svcou%wiuaT^3w(5q|0qcw5VuF9!ICC=W+g$OMTpQC#}^=p{mc6OxWrM<Txk7zh)^KmsH{#C$-m`$D@JGxtUgPuV<W;vy=#*UFOU+^;X>0i>sVpa{SRk@80l@V=R~v!Q&OdH5<$?2is*@i!4Yy*p+^p)K%(XM$MoX^a*XHu2Iy3G}^8tQqt?hvE~TtB;$5z{yS00f*&E&Zz@e#dSJp}-5Zm#l%b%zy<L;s_?evchMZ7~xHnhtjqhBhGQKJ!E~^tobw<i+9VgG5Lx<LLqR^aJ)uuL+Mlc&;*Um=Ikw$M%P13L=dw&Uu^t8|G9GV#|%pP{R%ps8_QPr~1C?jn=*BXc8*W25cXO}%8U0`-`lI?heErLy=0TjAmgb^r=Lt~LIUnGiAgk}69+H^7!B@?+!<XXupSrVsgppBG`#j-5R9eVXb6a--x2cz8EWTmR(D_PmdNh5FA<rysGnRw7V6=zaix+5wJCgKCj%4~dZTkMNAsYf$;hLX8$!!<Zr76m5(nxx7!8f96N7VYIB35Hyhy->_z2a>!)SyW&^N?3>LSeMr6xQAzSFs6NlB4}Rr{Np0ia8C$slE&ns9r6qRf0k>aSGl$?Dk8lxbb08Zq-2jo$~utLxqv*-+MPe4RGvv^jBwkJQcF!C<fF0tghqSHs+217ls4n0>^<5R7mi`B2b+}hgXwaqXsgh$peqXt8UWGaSKmtg%V-zZ1qC=m1Fl?!2iz8ExK=kXR2E)dzypAR3NRp}(&;gwo|EHCpM3-h6^2NA2*q-HJmV>CG(7J;w?H33Ja+hemUsWX(IZ_JSR!3+nUaxpkwpyVpS2IxOnv%GscVk;HPzO&m6t){(kOm;^|Uz7StTS8DBSp8C9OJ*T0N<h^~yXU5(^CwWGr+}I;XTBfv=XcfdNFlA|80U^aKkHJ_3P!?4Q=;?xnr=-do-~8kIU;a*O3uDFILSxQ_F+6SjT^%@Z?7t8@GKDqn)(iqy}zO8oym_LRu#uDR_PjaxPr>d=59Geam4GyYv+CeVtdz|}HT1*<SA5-c!aui#3pOgN}WR2+1*Hcv1-R1zQxWQFrH%{E)Wq7vcPN^h9DE<7mwd&1Qie*!8h6QAkTuIECf2@nho8Xy+_Gi$#$*QXJXXi$OEDV0`h2Ki!{DVEe3fq1}Rf#0dw8FoGjL@*$G?|%(A5CwrKxkm4W7_S~%+Y2gv66BOX0VMtc6KDVf1VO%$1BfaZO~aiP0uTnQCtSeCVNL{GCLk1FGk}q>07L=?n1Fm*1Y*0Of&jaG?7claS{7xoz&#Bb|1G?11R=8CdF{-oZNdrdQJk4avRJaW(n~7`)vLCsNM!kRTA#mw0R_c%Fg<eGDzW8^-dmV1vM7R7#Lk`;T-0oyQf6AEukD>y(rIt@*(7y~YfjUwo)SrlfIj!uy{|{&O=&Y@R*h|O&5l?D2q%@ps!PNna@fp#lH99GByz7@<eOr#v~2T8o2glrWnB>4RIg!`%R=v}9LbF;3CZFXNoIjowdhqr$0k<okds1|4a}&lf)ylLR%JP6`Bgb~v8+q=E|rh=WL+wY`gANBjJsaum<BiIattzG(jX8__W%J!?fGCq`!JN_XsIk-S>XP-Tk2I_)krr40)K#jMoYJY$>fEyEHrW$Y$Ojwl6fYQ%(aKLz8op#D(qHp8o`i<Mx)9trBxuGj&h(qN;9u|d-_>3q;?hGO&wjkmzui1XP=TYN~vl5NB^gcl)v}nJ9x2co;CjH_YUUl8f?|xOKt4XK^dej6c5NfQdY@EW<%m1Z{2v#kt~h=JDfqS#Ia8fHb=S4o@Cs6X=kNR>vJ^fhyS%po5b@U)m~E$Q?+i2p8Epn41c?)6sIM`FjXI;_~GO!|89l`28J~-(b#aB>UAF4=8Y8ftd7*RIyVhR`OTq|F7UAq#9%V+Q7=EA&aJi><(#Cj|GU-4(J7bZM>jRUKRx%-g*bMj*XetWdT*)X_U+q)+9Bu}19CRMPpco>NI6f-Q$juc9?!d}Q5h#LvuxO=YkslIU>njtYt$PRV(3s%0ca9}+&Dg^HVA~xaWWdwNCDA(bEJ4e*k$v~Mkl!o7%PpG`;c-Q`S4_5v#`PXl=onB2MhZn(rBcRG`dgO9UQS!@=BiCpo<xyYZefu48CkXKx%En!h)@3*=x;mQC!&ABa%;kVQr_jW&_D_YFHU_Z`$kp=+|ZTY#F#gn24kK;A~u2o3t~MPg`28V|jxjQ8sN$N8~PV#tHIllSCdAq)Zkzq%hBM!lMDT3{IF$t*miII2rAiaXIP@Tjs{PQSHiOZ%{@Uju2>SD_<nCY&sF}TP}<Y%)AU`dFrHJ{VDDq4G69~0#fn*EMbdC2kA@XL+q|L=10k>u5e#0$c{or-5n10cQb~IC_d^_{R)Wqe~vf+;vX|&smnR%CTlaxccqyrlI2xrV}qMCT`6<<Dc$tUyVRV!Gd`N1&Hh1HiR5UW8;_0f=8SR~bYr<XT4&`X8&%TAiVOJfoAYs;(BUb^>fUs%QmV>XpPm0y&rPw~;=M1QT$I}EjZf{}@|?dZ?`eD)12OvJ<-ul88+QivFf0o$H;yHIw8=4!*?ZfcQQLpf+K)CjjcL?1Qaq@Z4$laYAC9h4&$zZ_U~CLJTcdL+`beZ<3GIbX!N6Dj$r+!$^36;krJs$PcsuN#<}>$aewDSPaiKCWth=UtNuy7}Oqfk$XVNmX_(N_qBMHJjJUAeW%k3Z0<>Th?Se?nGYdY3b=k?pATFUqyM=IlfzhB$96({{@HPdV7JAhRh%cV!nzII$FmFA?9NU~1et+8YyiOQ(Ih#B@(XD5CwI83LOp(O7f1wx#Kl58ZD3q9Pt_LO_k3b$6QEk&R}F(L1jkFC5?=ZPafrIoW@Yca050zpC{@_I^bv(;2zDiat$B-n}s`4zmR75O<qqM^Y~50ZLpg|7_R!E6w~lxO9s14U(nMtn~ih*WSq5)p|D7=#vbfbx%q`DeQi2?>Y>iH2RlLCH+=Od~l!LEvyG(ud9z&uXvKv)XKRbxUV+^Tqh@*T3{moU_hYQ!DFNYVoXC-zxP}jdQJ7{>}O;)|cArl+J1$(;4l*tUsUDTQjZq@5_$H(;VqnT5Xo~*1z=X|NHXJ`_ys96kCmNrMS*0e^zU8%zA#kRzJ@8#!Mro)@J-P&l)Ag+9#HEPMIa8Qhv^V=|}z<vA@iZr9Y)nLf5#~c;m&Hf6QCsE`5&jEtWvSVNXybcyRdVCU;XdrGiK~A4SP?VrqA^e>vZq%jxldj-dfbfG(qn)A3aq_pI--!>F5LWuDAQqZE_IW|D!C@sH!cw5f9@1u;%X?kGbZkB4$tFelY=)_Jk5m(u*NU;@Gd1`G=vAk3R{{Y&$$v`&rZycBDv^V%%+tk`Y7Q`^5c<NQEcLYtB09?s(E5#EFs>Pi}RpjoHsgq-=>{kW9Pvhiqq9GkZ~8|L%lT18#eL4-Le9p7=CPHSPK*L75GPNpuitJivY%^CO6-J9Rrnl~(K$Ypj0M#gDmTt>~HbGnY3*|mLWdvCQA(_8OGYZi^uPhk$bj0POAXx?LNuXH%awO8xhFtwGsM$bCqN^P*Y$^}~SygJ*rFE7@*)_mXAeC^Z~=bS+2RhZand~r>%Hd9-*rj)_jiep{C`D#k7rrBZzs&Acf6T%>SlkvNCHttgiv%#ULi=v><xAx{BBV`sPQpWtZNj~94fyTnnJThX8P(&~+k5NcR12auj<{Uk~H9%Izi;vgR(4c{-ES3wxYqsXiNt(|$pPbt{k<`^J&b~G$B-$d%WwonWm38@LImoXzJ)z$fv@*`&nIa6NH~+}7J)5IZm}zp)ZUAHNjsgT$Bjw-6jZF_sbmG$#aoC&Fxjya>gBKT`z1i%HZA}^0hD3N*%jz_{1M)r{TGyXUEb!#wMF-6^MX)5@)!&5L6n`1_gwo_kik=h7B9UyzJa=M&P}trNPz%I6CI+xkVVH+HOc`q9u^krtWk%wNtdDGS8l5#E{%bY*^<*CG>XbA$U2C5s<+&&v&IK_^!!FUbtVT&LJHcaDCd#*TTjQgMsj8}Kw$kY41LZh4s7m8j!b?a<m>LN)$}o_Gf!jU9ya>%BILuiX21B7x2=gkmt<c8;ISceO706Yf1j#>+Sdl#C+Iwn8u&Qm%DVg!zJ>fhO2a-rH%c{z=+(;A?c9sBR1txffvK(~bpeBJpAmK<P1wtg6X6AX5^d9M&v<qTy^7+gRew=jS9iCUgafeX$B;=rnPFg6^y#-2(q)7{O)LY<NwhZkTi9{k%<t=OPQY_O2tbmi01qmFXgvn!nwCd2Eqq)Nii;KM@4Zo?jcf`z;>4+T|y93)9tTid0#3!bXjt<u#<)&!4w2KQ13$KV9J|%nN1VEE%3Ifp4{L)-Dc9~OSTbu?CXL~psaWwkya7=RV{tI?MZL&1l2qngIoIWFU^}_mf8vVLnn{vXQzsZRr_a*})$G@)Yy3y-pF-6J1p!1?A1zvGuqgFCDi{)ngK#PwIz=8zt4a+iYADFvDytqq*CiAg8yNV!)AxcFN)3nGY1i?NyE*>102D^cN{O#b=hg;jjdYF|+mMI+&K$dw{DtU<%Nt_ALhOM&M|IDv(Lu8w>%J^E9RaQ3Ap=NGvy37r`OMSnCa&Xc}!8A(b4Iq`q>BFLLiZDzGZC_Gu>F$^2nMkm7KpYW&pI$+?Lpf~np6mtg`G7cvQ&;LI5uee)cB$>jY>>rxZ*yj9Q>>1gLQOkvEXNsNUm#H2Du}Y1U(FNz9#v+XUd^wnp7g%PKPRo4X8rloKA{ATa~%BnKD1H$c|Pv(_7^fkW#Y!(akP<v;ecU~r(4s_Eh48k{lnkGug>mtAo(%!bDP=&Ohc-aoMzPKLG8-o6qlR5{)|t*Mt_$c*D3Wo*~w;?a+)F&h+c0k|3m!mHNOv3VP>3Do<AjS*5}KQn%(H5K#NJ`p5ksP_bOGQFiW%bx-JQ)1WuQ=UFZqoBn36pbzP9wsLPn{t=XrX#A_ttx@ZR7nEddVexiA#MJPfUg@*Y9KTXMo>?y-%0}b@ygg$&qEGD1tnvdQVdB_awbzPW<drXs!zdi2S#)kBbjomID!acz->}`?8VkOA3-7^OZ7&m-^M9iBfG|?_>q%0Z~;)aVGA5~`Zg;@A_pjbfQu^SR964Nl_0}Lhz2&bdKF;x?qhXk#8M9QgB9bY3<#Y+5uVx|rsiU$hGp^;Ev=_jLbU2RgVr}6CESgzp-9xCF#9?~cU9tOEKu(k3LxdO|JwEq>tUW-NEi@jJ%FP$~#`I1KHIp0=^ah?BAtF3oFp09xMrIw}AZ~v05q`6Xi>Fe4`C#DPvbpC&}(<)R{+zKHdUgk+{rDC}*eSO9J_13krX8X3v|EoZ!1YI*Czn!(g)vqm?%1o=S5V&duh>9O$E>%#N6<<65FM~xbeLSC5R3cYmFjLzpZKeNUYrX2VZxu9s1qC}L2*S)4{nf;nTIsa9R)t$HcIt{N1fG|nlBI%zM=bWD^FLFWX+=c^Lj{ABb5e*2h^4gVN>&$r<()DjQ#>n`NkT&6L4u-sS+6ByFva=p-^c%Np>oQX5EMK>G(3P@S}_56+Q3T8h}ZJU1QU>I8KlC*!vn<v0*QzShzEs;hXe`|4I&;CAQ(Vo0tyELaPWwTpbrVIoK`4<KXOPbBtcQ>YZQmdKMj)t1uEi+?1cm#Ipc<0E*P8BE^;^Ux)ZqE6czs9Rl!#9*b5jK5KL4sP<)dK79dPaR3IEI4(@KSCyU2|Y1};wEJ|6mDI^QuS%tYMK7YnDsl%vL^$VRx0{{R>6HyQ-Ad-n@BAGl+qcAWZq(h4n3DG0O_$*0NG-sHR#ux(w0{|j`001BWQJ0bOaK0WGsPe&rX~tDWTP6mctd(MnOF?q9T7I%{i^0GPlUHYpdLY*LV2A`Th+UM}i4C=0WIG$;oo~I^bT~`BBDxHD0hXnL52}+QXuG0xiLh6aamlxONV$ZJJ`Is@RQeW-1uf@1bO_?k$Ul)?+F8c?pf$9_2#fdJ`^mMzG~Ih$77tYBtNSf@!D)gynX+r)w9@a*<!_>I@_HZ|(l?vUqMEEIb#$zVUVdk!-&i7B83`B0PY4hk6_V_+>q>M0rxG-zua9y860%a2OLXk4g1mnSt|?@@+cTaG@Zf|u0*4D;-MlPX-K>S7^Sld6$|~#bGFUOsLCsh$d?p+@CW6G5e77>d&M#rZrr7;GFcmpy{$@LWGrm=-4&-2@cjR9^R#udRUa3{1z%zx9T^DRuNm-htQzAlxfNpO9B-S;-tIyoJ2hO3HSI0nnUf8sJFTG?UOhqvisSF!sD6!-L=|LG+05c>jPA)79%5QwqMuWY3K5Uoien=~p4;C8lw~2xo;7?IxK$wBP&v*s{f%L1DEYD1sZm<`Gz(hOb@5F};u$)U2635by(-p0DEA^Dl31>oLc@9auK&-izUAgwqg}7#u#Z4}oR<vmq;G4qFut4bgFcf%WMgu}Yb)b<3K`A|@4RVt6^e%2{!`&#N7rEK9Dt`pP0xMU)Ti!No>jF8NFp%t^E&@~(p(U#QtDs_5nSM{(mYhP;_un3|=njdI*le_ExOK6E#g7}^oM}sh$BujXEkNpl29;&jP81$7$1-2ie*k5_vpl0$B=;t+D4bEzsut;r!;65h`kItZ8gIlNQ0ULv^T+oK(%EKGCBme04C#Knl9UbJq(Jt{S1L+lrsfrNw+n%wd;%hNd?oS}Do1HaSQbKBJKnjOc+Arybj=S<*28onU#1e?YJ8pd3<&Ys<(PnzoepuRn7M1>u?~+y+VLbPEdyncMW-CKQ+&!=`C@i?tFs+egj=wXsbHo5RBn=`YyFb|GGF4gfHjuuNAKr~Z|YZW!gT0@n*#=!Q{=eJ@u&gVQMC~B$i|8ikQ&>l-}aw*s{*rfUi!{+{DV7uW_H0JhRaXU+t`jqhCwTiY;#^S=3D{cG3=ZqIi!fp^Dva`uwF{t*e(vWrD*iE<ntdjWj~JoNn;lj1t+v<wrTJY?%Mcn>~F#yATt7WOfEVrPCzj=N5v!D(n3<y`Up#ou+GXugWts^`+z}YKv!sxmp`j0X?(?#nC^Odp193et>Zgot*FQcy9a_nNG>=yR;b-2tl<XGJd$p_X`seI=phLS!p9aXz`~HUeB3n8m9S<WHmk-PZg?)&YRPr0@0UktnqZnpRo~75A>(kiqLL4oypmWYLS~%JUX7N`)@?qELx*d~r=e4gb6W`xqmc_g3q%g)u8#DH*iRC+W-ZEtxyB=kPOg6j6BdCvT5y)gys{#%{pbhW5qh5x(EQYoc4Oav1QY4O7EeJ%89~BY!A`{_M`hJ4(zcH=<t3$?YGy`gF-Ml(s+xwAN3~Z2c?;4mL6$84lW9O<kiZX|UBj8P(1OMNDM32dc!8GTQA5B9OC4KqZ`83uoKY~^bcAViu1H8r#tup(;6ttY!;4Qc<Pu~s2@fhny;{h(KNX)Ij9JrP;@#Mgama(|engutTP%L4)Hj->I6ML{#xP2knBY_z@e~;v06K1MYB%*MB>n6<BR!m&BJs^+ePe#((Lcc$3?5u)d8j?za^4*t(J%R+J*Pr95K*WL4bni@I5UIIyI7IjoFLs{g(;y$dQwrMOJfWr)Yu?93V^{Msrh%PHvL2~&E}~C&_?T&LyT8>i?)RpFPqiqu)je^5`(lmW>!yE2d~2*b0s{|XmY>ETTySfMT8p)<OEmZp-Mc0#tNDVTu&1G5|JF#KajRIW_(ht8$iN^cAR?j$AMvyb324m2{VPpH)WS>dn_!^W>y+y&s<RY*g2r%O#w>Mk+aZm5_ICnE#K^l1^OJ=aZALHFHgWq{$n_Ri`G$wVxq$TU%N>@Me)fH8J3E=x*ef!4^NBUk5@dLF(G|!slKI6aZNZYQSLM;u9ea!t435x%$WLM!xv{8fq98R@yWZrbb~Lejn~d$xGszrMLF~pEaC`S+;8n@IYagVd$3Irzzr?zZ?Qa=3Y#Ssj%xk~8s@OnZFVDq()b~cwX2vC>(2uP`2V)A^+4H(gIq=c#6Sa79APSSIUqP59~v{OyzP{-GSSD10~9aDem#u2$v6rW`E0JJvhF5mOM^h`K~WK3dmli+l_T_vqbm-00hU#?fz?}pg0F2>iLC-*91kpjioPb|iX!-~0Fg-?Fd1Kq_!EbEXtr<wxtzw^YG3Ua#TAT`Qx3kZ`hz$AAiRWbdB>1WNR+x%2H!C9NiJdtKO%?oy|qLW>RYh+$PRZAGuqIbWc=lcSW#y4Xjvi$-?r6G<k`zfrxC79M%d%TC3MLFhz<iHnoG=`F=tN0k3Id1PmW=<*2WKJ6auOM{Xu*#m*m5B#Zy%0H}P|8d{f-MS$$m6%%gXkRpD|^m|*$VC$LOHt}FA^AT%G7>OfxjlUPTfKj_%g66kTiXu>r`>?hft7FeS*7&&ogougO$TF)dCNLkw<>4Ib`4$*ZnC~fT&FRsJru%PA_#%t6k=-S7<W{RLX0UetB@v#JHaACjhPPQ<1T91?K_S1?zwR>-xJEjHK9{(d@x>uo!^Wo`Y#RoQcv%<$Va1*sD6&*36{J>T=`$bX&_FK3I<mVVf_;!k^ib|T3O@F?8ct`W64IZ%R`i8h0#w7&UU8tQT!)wD1iAlzWBaWFyr&E|eV}WANh`(VW@<)_Hv(-n0u2Yc18a?NyJ`xzkw*(H;^A-p<DDN95;8NAMSRD5-8-Pkb+bB0XnNaNmT{Bc7YoQW6^`lA&wieT~%^`Z(w^#kT9ANtqnL^v>UvdC^HZQNxE4A4x9?-7g1}-WNjJLBlVeRx~Blyf-AL+WBm`mBKUKD7A)wJVcs1yv;lPv?u;ED1Po*+;7lh@CkvjpA=9!f3r;&;?VPt%EfY1JBJuYlpApe<6mb!c>2(-kdN$-$GIB-$07Xi3~A#`AC$B95Tbv|y<QXQC%@d6G+cCV+<Na$TYKLx@>8!;4>x@tLv2_`WFZo@B}IIZ^{SC1n5<-CVJNtg5%(6!l94(Hj%?s(yQfl10j1UHm(-CLLu{THu4{?wnDW*$FFnQOG?67{K53VtZvqyoa%`b}gn{&QGa0aY6jz&6dIWDb3Pyfcm9jVHe(V%(=8SsQ3bR|CZx5Q}BH&h370aH@^gNBy(LlgVW@!<5&SO=&IyH0`(U&NVPuj1D<{YKec+D_|I{g!<J2&A6-`>iwe6db-6%==6o1U3Dp4J)Ws0U=fzdGzl8vBd?29~{5$~ZZZH8z_tJ$&gtRE9;!qKB4))dh@HyuLRh%SW1%(&Ny?3L8*rNP1UINaUSj*YimX=|NSagJSNgE}err_IO8AOc!piw-InN>v43qbT0_*qO6#L|X{k;Bh@hOPA8`C43G|0`84WG%4$exxH_G<qyfgO>Pl*!l}dq)oP14@>jUf|y>AVexYlr`UH6+jW>9k!#46U0D4^zZ_7O3XF!eYh-Xj@<RoIUlLG7fE0j|2LB??O9cGB8D=6pR6jK_crZ;n-(?bY{!v@p32U7h3Y;}GqoS_eb0fONiq}od{Cf6^;cU?;6`Iu@!D<tAvR1%bqR#d4hM#B;<j)H8VnYnV&quwm>RX}4lP%RtX`DQ$eN`D=U@&%%qU9wdmSk)0OVZ0F;g_n<xX_pIb7zz%jhRQsRy;BX(0O=7zf(Fg@I<`Xy3Wa7O{8o9FbQ}WuWOX_Zy%fV3x)uoV)a8<m&y#zkVkQ3{03l~SgF$r@ChdnHE5zoj5(|xv6(Q7a0)9rgKq^PU4^}wUwl!hHVNwl7mQbmh(#HrZpRT-7s~zBuE2nPXGy;A7*5I8eta);QQ3r)o5@XR2esiBbh4=1u4}7Qha`767!}3U+`<KwqN)%%pTZ%pRum6Nj4fdGd%x0drljZ(qqRzCF#W9PHGkVuxzYw`EhHq!!ZI8LxALeta8AYbAK%3>e;(7FvM`t)kpwqSBG2X(TZ+eFpi?n2M$vpw*AGzyqw%o=BsGl;pD@fxsm+V-y4EoG4X(IMUhB|^35(L+6&@yjm^v{SrR1aJkccOWNUTzs_1d673QM)mR{y7~zHbZ@Z^Rav$jC~9G6;$UoumaqjvpZtTD`^;+9OLRpRu(9X-{)C7{8UFe|YN>C0e!|dY4~mno60c(aQUHd7D+d2?*$n+6vV?>?2Ou{3>GtiJ2uJ0hU@=pC3~i>PL&Ek)mhHU1Eu{F8?2!j8|1kDocuujq%6CE1fZoi8b~|kA<;d%}K$bZ$CGP9&CzB>h*wNy#c~*$s}k-MB5M{cZ(wjTV|&g0YczGC-xDE+t1Njz|w^yjDSpx^6R?I0)`8~>Y5PH3XSx#SMyUWSOKM``u$b&^U3zM=h`kh8Jeb^Zj)!rZI2Y2C=;NBXIR}Yrix`TKEj9KM(s1Nd=%S6|M(jy{1_NujKC}P8N5P_lW*kIYVo!?#z5*-wp0Y!&LG&eE5}O!x-n8457GO;3DBX?LF*?xkNs%tk7?LU0Z~Dc6+La~_C0`D4uqgHzV6nca$X9eg2HcqM3o#gjAk$;OpZX?-vkmR&J~Q?<N%PmiwJyZ^vZ?goPDAG3&w-QEt}?tDgpE+6dh{_4cTL2=4aNagGGVAQVdZuS1>5c;%Oo0X9toa>1Bj+na+<_f|f-<f@lTV*H4#b&@bq%sD(1bl0&ym5ep^=_P79j#?Uvo4X>QpX-g%Giqm$d2f=)dKfVrgucAKR?}h>bWE36uHJO(ZM-BMl_m3IV3P&ufm^+Jb|Hn&il(CW`P3Dm2ob?dcO;%G)ja5Q7Wus<Fgk;x|c0T+zMz-+U*=n9^8!yHV0)!Oc$BO%E+?CPOPf_4p20a8M;pOcSe+mTo=}sE2X+>E4mynWzA>W6swLfDvzo97sCH;{=GJl5PYk|Rkrat)UL1kDp<KA1|QH!yzV6;me`JPQout%l{Am)unz4vr>>@dK$*r^_v>RLC_?>+&I><W&Qyeh(e9woBmgha?~780RS4v7%GHT~L<2vH5jA4G`%L5PsuCR^-hpvC{4TKFb8uVV|5z~8bE*&;(36Pb)HWEm_U6ViG?gGhBq7JaVB$bXEsnn^Q>k$V*vLV!?b^$cjUPC9N+Xk!Dc;CSIdm1OGwEb>;Z2<U)MtWxdK?nqBBN!%u1|6^ike_VOb<FF@|amEM1fL<mTkJ+p1Be}(M99BVxU4Qe_;Nz~8eRi(cO9g)f?psyxYv7yCi9B}K&Rdi?+Olq|@CO-G5e-fasj02g0o+!CsCirG?AGpTkoC^lkkdMig%SdQZ5J%qbkTH|*3yoBLIx@d6YG1kH<rK8T{X=ybz!lmnpv$z1;@QL5a~QP53k3iVx;8l@;?3{dkl(^L5Awcfya<}97U#UlIlqluX`M@-17Pv&PBNMv}@tu@FHwU8_1=<z=9)CoL2xx>I}bzuEo9>87(#)yUQkL49RY>QpIBRJ%|V!U;T~}i+4aO|C7VSOFacNwCR{pmbsNF#T!J`h94>G%PSP|%TFJ5)<RD+ze+eHi^yI3i`w_Zdv2TS8OieM)J_941x$HvK|$WCVB&cT-?3IrIGB}v-8m@>=yZGuJa8##UQI5$#FK-(MKO*ua>v{J@YvM7b$)5van~g>0#<`B0?mVzzX;Tpe#}00Q5Q$O9=Bhf6T4RF0CsG7aNJfWl+>gpXzGxfE)d=?t@NTl(ib2p(u9cXq~3YN-oU9tNLJQkuXFXbVWnv$3dQ5Jue(X=;az&Xww|a5t?EZK>lqXK!~gsN)fF(=^Z_9Wve0H(aM@A%eN?L2Jo5A`f#$s0ar8O+xbV`_a8&fmmGWE_IsHh=1QDV>=l}p-i0+$hcWDRXoiC@^`~fxUoulhBX4+I9=D1~k6>)q1N3ZeyS6^7!ESJf95Y8+uy=Xvh-$`Uc!DEDFp%vVXq%B;&=AVLqW<Ej_0h1GZm-q#p{07Rt5uBrP&GGFXbbbSgMHKhP1*HRZKW9Jz+KhbQ6N-mTPEtuOWSkmFgr0?4yS5c9e~mMBebJ=3j=$F6@U-W@o>jZvpUDeiRSfGDPkx2wykO4uFxTF$0>%36wxXZPI2A|8o<P5RAnwBe(`4K^BJ3|?XxK>SZ6Wrr?wOz=#*ai2>9ju4W0%#ahe|I*HwHF2)&F9G@RH;o_APzdh7XaYE2dK<H)>9+YoQaMrAGzNUJKhz(%H4~05oes#~yHG1MtZ`!o2!=FG#<P32h>`TTZkS>GhEmZvJaxVUP>Vt-hs*?*RP;DIVkK$Ln_}m%1N@3va;EHzqaWff(ko<=C4yw1i{3I8=l)Lfqinnx&eqoKTANCnCP`ovDdPZ$?BkKMnSt1YfSr*;}1I91Pl`{54}FR}LG?Q|v{2p{BxNMb#?;<wOi>kMN-Gx>%47UFjPr()B>SHUOGdj#+Pdxq!><ILJnxH9!M+H-BU`Avt&XF%Gt(aW2$J$`_z&zf#D|&!!dE#7tA114^-7JT9tT$yT`pvE7C$cDi5prJGKhQ8W#w#IP4c&bn7zMu0YL(~fb%^61h5>se%f>6%ZAH-|+$n=5J~I_KF`P#&rSI4Mht;R)12z@Z|aFBleRRhjDVR(tpyvt;5YViZfLSQnvK|87M=p%>gw-Fl%ZI%Qy7sP6;!Le5u~=@2_@eE*=YU+5YMSLo$G+$UIr86MkzF>7nG0qj(FukkP2<S0PhTvL#lpB~{!tkAfvB^0gdNL=pA%D9%?N6k{FiuXxmywBu0fkSdk`|{RLcqd&-NLDjzj<2&%unoTxDgIu!D+W~j&Vli#z=}Z==RZj*k0V&5Y#d>!Lrr4Oy9Cdw!~;wrN-oes1_JHN{<QjfY1Vw-o|(?$mJU3Cu(m@#gi!{0fFdJUA?uYqT>v|0xsbU*k#xy|J10_K^h#VT!*hX?s$@Z=7ezr`o610ecZce&>*f+#nO@)+ps@E<LmWL8-4WT@fpZuF|8`>xZhZt-eNCQ3*e#>~UtMeozjv7a)`L$$NIFpawlj>Y`Zm{h&eF{T$S`a&lyR;)A~M>~=m0tF8G-s~hD3CjzAYA(w^3NZ==_e)I@w!dAw{=}SJA;VH}r7|pr(4P2B^yi%?M_VMlu=pMwQa0u+%gc$75PTbV`E`(V+nyP^1jLQ5E%4goqukd;u<S8QVr#Zu8lE!mutPp>!2Im>f8dRzlFpJ*cGH2-_@~IM-6&45G%HBfgo*pmhD%J~t_K(aD6=sX@2*&RpTt(!r2|hbKNV6cOwsSym{Qn$ocDsZu#faUQhsoQcUD95H5rMjv(un*FbCwXt_b5N34IO~Q`*4Y51I$pNlIVA`JgDN2=OP(Mdag4CsNJ+yi8v#8k2*Z3fNCc+Tn1*8D6Hzo>WwKazzYp8I5d)b*AU=ezdz-Vqaq{caXu~d%e>_BFyA*_)qn=Onn56=ViX;kn~!DY8pt*v@TPh@1sH|F^CmDZ;J2%R6PrxU5OK23eT+2~eu-@ber@<HE+N*C3_IhZ}6sMt-odfj26TOSS)oiCG>M9u>&UA<^XbtBUL8-8IA%OY#+j@@1$s&^$=Zk{k{fwC&2>`pM0I~xI*c6U&`ioCdr0#n5kBuNTTF+pFxJK&JWti}4*>9bYw&~xA`O`jDAnp+pSugTUM75$U9BUu^~@)+Hhx2Q8s@}^<b*>O07MM6paaNHPQn$pvChB)pz;>y{kHTG2rIZ9(CMDrK?vtmM<zN)x)9ZsY2Q08zumlGxl#4m-WFX%~r-q{eC4TsG*mq;Mr*2d7#vHsvX$2~JR?=pQ%YcS%1v=UrGa?W&6*d|4bXa~L0xV-=&M~eL%x0bOOQv{SK^^AaSYZBPbW5L+FvZ+@KE#KI%iXmusNV=uGy=}?MVDWxtZ1nNe^0~{qabfhQ1+IMD=yE$lCkZI3)=O`52T(FCkKLn=_{q;K$F|p=8BsXFv0X%<D}%jC+mnZfHu@7+?i!WZD}~F%XtjS%%6F%D{jKm(`M?9CvF>B=V#-{)2zX(&+L=rY0es@1fMh_3(~pIEf@?5UAk6h2v`?aO{BDQ8+)*HjWq)Sg5>ppAjnP}3PKsQ<_skOGu)(mCW*=AkoOvRqPw&kRp%q)27$aAOIo3I@cs5Xk_Jd3410_<L{m8Fur#oN+Z1!y%^d+0bqj;B(frA}0M=-A&*ZhO$X_G4OA_<Yakr)<xifk<BirjZ+D?gGD8;sIzOhhmpv+Q#m4qxcJ6ShuTm1`cC_B&>GA~l@6RLr0}^lbE5=rpc5CVzOQE=Uwblz?pT1`n)wHvR!FZX`evG{XYq=&WFsD?QkpJL!>u3-3c*`@~x77q#&ZXR%2Xzj+1#C24Po)3Fu?(v=@kD`QwpA-2C%+17?e6+tn0lY1LpsMJgKehSfl2b%CK;ATc-C>R2Q1%iSDApxLJC`2GAFf;&e({wi$vp(!Pe1uyWIl#a4p3XZZ0wB$7fcpkeBB#U-ZJJHh;)n}ZXn&5qhBL6A3qpUnfdwz1rS=9yC@kXtj|w!CV-_MNR+L&xU}9(nHOG{8vqXk$E1>CGL)&ufZbPALb;=pU>jxnPk3fIpRhu1_Vwzz27Y)JVHTa<04S0z=DpW{Ao9U2{jv>Ce7qFSZeRJv&*g&Ib&xnKEeT4HZNMx)eH8ZWe!91|qtc>y-Hv|BMz;RFU+`weRyjWMan8=M<$NRH{jOGoNdlj5o<53~QR6(-5RrHO7!z98(g3{N{ov7YM9@||q8^URT5q)LL!!i9S38odO(Ux)lm(H&V2^KvJTmeSElP$+^ta7Me1ma=q<40^iu^Y<T`mr{as<?|8>5#tMa+GX~&-irT1pvpB-5@Dgyb~i;HgiaiZD9uk5XAqj_-$Lw_&#s70|pu8PAo3-TE-Y0ajXGi+~VF>T-;`g57ep)Gwy#&088(pWov~F&-y^^$%L`5jT(y6*DXVNS~hF0hmtTkZj|Eo=)nHTzQMs2CM*o-ej$4Vo0p0xd|dg>zQ@4{Ru_~?%H8XdH)A!!=ha&$FfKDfrlyQMlapux<rH*$=;X>YjN?awJ+<sh6|%=L(jP!xba|>V62=P`O&_{R7C^khwiQE7HWF{oeeBtLTI7rxN3^Yf%r2#n1ol4#tuFg8HSptIU#(6AIoko!s)ZMB(j8x&K%CLoM+mxj_p$X7Jqa~w3lsaRs*8>X%l@t9Gxc+3j`Z)Vuh7#i^U(QSZ51Afs3&WZ$M2x$juavG8^x+c-|@`wm!cZZ`}E$kU1xFlurTPEPML97f?0x_=8NBQJ(hH3BEmeg2ITyasXb0|8q_8%85QuCsRSTzY)7{BDG=9BiG%tU!SCq<BnlMI7he-wZOk!D{2|~Mo<M7G0<aqJ^+sZObYXaum?`)kupGfJ!}ms09x-qjIDxvC5Eei*+_Zw_xj9TMPg$Ce<5%g@P6gOlfb!fKyYO&jX4X+s1?l^E>nfXvy3?q;BuSD}`E;K}BvcHxe`q$Lm{B{4;c?ikg`NlCtZU!)7_18q92mFS-9$3&ouzxL#Qj%(ApyG~qt7^v75#Q^xGTMzKY;Z*B+cOG-9#OY3{5A8(J`3R2K2*60fEpUK;)kL@G{tp3~hUh!6?wl-2fu*3Ex2ULiQlBPv!qa)-xI3lVTqCcZ1s__Jw)LSO|klJWL?6Vi}reo0x{w<YaxhwoK`gU_RlZW$KiI&$`<vgJhC|!ay$|mYX%PfI+A5M`tZueqm-f3DO3{=AARKq;p(-MFf|fw;y>JbyKV8WtTOV3%8L6U2r?1#zUhkf;va%-8%W}QYS<Vk<&RZ*+Iz=7{j_5A*2s=>6jhNWflu3KYJ0FBoLnU=hWrJ8ALxo@}H84vq@Jk-$bl=lq96VFtp;Q1MG?#?~#~ja3?DPgGPv;Gl<aDR9VW2C|z$uBF;|`uRa<lSS~}QMQ)~R48*c9%>Z=EKL>(%_;y+}lnS}Gbq@g9YN?PoVVa!uhKPi)qoHjpv{f7<qT&t19nhB3oZqPld_~aXIOK1k^HMw#RO5IW{-T+9EggK2H-+ZCW`-nBMwX;yPXQZvB3zX*r-rB1(b2>ird9^_y29Euj{sR=$L$tfR$52Fu!)36Sz-j$t@Qc=OB2WbIaIZDMo<QU8tQUuKldHp3X6QD1R_-lV~##69VA7z)i<yy2Kz*orU6Gy{G=JKp*Bt+YKYkMYO--D<p8U3SB<zr<uhg+0bObJl_o%t4SLMp7N6Ku<t!iCzk&EmkU1Xs^~f=Hm}>l<Iw_>-oF~ulc_A!70buLs=sFz@&uDEmTbwWGcOD;4w6Oed4=@ziQd}ox(sfM;T=G|Y`UE)=jQiXq%r`ri>u*08<Sn_Av<VbAVYw@Ec1Z*2UZFv>wqUo}_xGc}>4m&0lPZKPB8(k2t5x%_sC8sW<iTiA*Lt@YU!d6G&jm}zG1`MO#Rl#!(&}6mi<84kOKb4aFt_8;V#CMKzA%C68n^ff1G(pf(F!9>^^kAb_}Wh<YGs?;zvz8_;pA&o*-NJU=K03UnI--xIYXiUP*on9O@0cTN0ZYLGCIO@Nv#2jK@vQj2IrE((9>vDaGZCd#YffE>!Im4Bvk_HR9YR7#l(IvtE&)s*}1)KuvaJTHNFjK14a!vU38w}^(0ll$!7s1_L)_E(<Ht}9VvN*b<{3KZ?$_dLO~P;Z7KNaadz*lXwtM)%s1Cv3CKX1fJOqil0$}*T2DZL_2WQ?-JI=d^~t$*a#Tf-Wfh@eJ#*ifQ%o}w*I9e0+U>```AEosizSfeDJE~xR77l{==f}&;{fbBUOIdR?xVnfQL5jEt8yZ>*ac`*O6UTHy3U-&2aUz_>aBiHF%6nzZzLP&^vQ8x4itnWaV?vCJ}<2{Ptp~kv|ht7#s6F6v8Q`tZh}h!?j|)RI|6ceR%+{K9wAgHlp>++cbmbrYr1zbn2zRs?lZsk)FO%-)Cmm3y=bq01=@6@mVlDdP#@0OIDeC=Nxjh#E#T{?&Yo7Q#AFr4JgTyIqIr#H^#NGGS-tDSUoI>gm3|PwMxZHyG)YhUI*7oN+C+ih^`gJRG*o{(AM1~CtAC6s7=}KoF{lrK?+4u2oZL5TP<X_npEMDg=iky06vBbk-gdGAKu~f13L+@*qxg{vI>uyweB&I(xZ?s8Gt1z6G#&AT0WjVJ-6yrrZ<(5|Jq}*SbCCPp<f42GYF^(z5Nv|>u%<<O9lk&UCT!@z#O{=-{-SxtGmg}xK2D6wPGFr{{aC&QI@bOwgoE}t7Ql2uok>t<o7gl+Xdbh)<ziFlv3-$fXuvRAzHpbklC;wD&fo+FFu`#{85BH7c4KS^48D<y1Eb50!$2g5orkiHr=K2Nmbfl>JTKWq)nhMSp_y+w<*peVWp^Lw4sGp(_uS>g6Kk?li>u&B+yoIGv#FI~KvVUZ64>y#<sJhvIo*O1S>S?!v=gMK``NAir9nt>9Qw-yGi&yFwt+u-VGzt!P+p?GM=)^$8rpkCSRHR2<|50E#hg<F&;~p0$ger(JVq*%srVXjK0aVss`y*dYDB3(yC2`LjYZx0NOriIGhur%0Go_Ua(lBqApnol$OK{W#5=ftwDkzmFknxTMSw1l4{)@qkH=@c%6gzDG^)w%51Y`$#iAInFqv3x;S%WnZWF4JnP_3z0Te^m?}B3Xp&NRib5dyL$isXGCwgI@uyMWqYU(Cvur4B<A~cXsQCjj`Ab(kPvx#e*E+l9dq;l^`QHmcHHfn6J<Ua(-)-&R%Q3JH~f{G9$zz6N}1$LYjt2FdaP=+|e@mQ+pvv>kn8Wbi41{>bLWWxEuALS)B<S}DYn5c~P*Mcex-q*kp`j<_4_slK2zA$~ylQ_rh?@rNL7gTD(5VlshAcA6yFVjDM&aF@3E}4`t#oa6MObar9m>Z<DO0BAKvuCk$h8qTgX`)x5tvzb(?57zQhZ|>OZ5_yQQ1U%(<L{Zj>zn)nH<lw5WGIx@HoB430yJCeu#o})U(3?XUDL)K@Xmk_uK*dnt-RxF1Tv<T(%5k{G~TAgY$<(Zh<ETsA}Uu6>Na2aOkv7tqzIf*=gTZsyKGcEXhvjT)e^0etpo$=^ZE{x0rdGpt>;>P)wpTp)b&$OVS~+icv)Gsmy2EoFcbM}F?8dk0U<+2`k)t&%1MTRv5=BGP!|yLIn#`S7H@a$eSYko*uIm5lPY2a%5AE9@MvKA<1*kL=V4>>vQ++^iypG^jxh0d3QIzeH23^a(dftn9R`)~7y-Da2#)GBIt+X?qc0eZ>$n$9)ac?vK*ij6GJ^Eia#)TizPvn~$cZhH3GWbf4Wli2tubzfDoV!J1;sFwGfrc)reVJbkQ8%vJp+ixT1(-=nLJ-%Leuh0YIzMiVb}COm}tm)aeVC13LDr{fqEg1Z^g9ln7$qH*B~?LD&*tMGZ3c7#zmeBes``u0udau+EV-)XJ@3Z3FVCbY-$N<3SZTi;FEZ7i>&}4G6ZHZW5ANdjLVUq?Lk%}1THS133Lt?Jpf6epz8G6OEWt`3aZJPoT`vk`n$AVNTprrPZ;qp;Gxk$2$y8n^%jiaG`bV`^(H2(eWva5A7w$QgJST`j0#F{@;Z6KEdZbSGN;jyntnD{K(CWiKchBoAIYUa1fB6_5VazJ!ks?2!d)q>=??6FjSPJCGPa_tH}|L(|5&4Oc?X<e+HQ5*6Y+FZ>}kWT95JI8A8j~**FU*f_(lmU3k3S_^>7kJc@r`%@3j7(DEl^EO>Ut*<ol~DZa7cYE9qSf>8b~G?!Mek%mS64&v_!%FU<2@(F;Ii^vDFNj>-4ui><QW095#6z;L6K;d=RPv=~-VKepB7tFB~2Ae?a0ZBQbr@yVEdHF+;sZ*ZOD7o-ZH7_cV66rvfSXt?SNi(Qv8mo!pALz@u24F_5m6?+JrpM>q?gd%p7WNQBcIMf?4FFY|#ibBTR3Vy*$o$U8l{aZglZPy=)|H!N=c07-$hsO6DCgnY>wyY+uK7>xoa}6O0hQcWzk$+6f5srv)y<*Q8NMY}Se}9;{<h1W^r7uw+1XPAgDR82t;D6pxjLX-fQ+KDcLAiI-bWa!nek%3Mka@Z^^CNwIRr0|GP8G5^+j~&LB?PI=cGGXtbF+BHQU7(DK|SFpEwtl^HKR2_vwY1JnJingwrEf#eErOu0)^N;I@^YXr+yT(LJ;s0B4HKJllCVHcR%Xa@(zdJgwCzs&+gSA=q(3EXO!=nr{YF$D1A|&D|4^nP~$2rZNu9K0)$uxPxQnVFPD3VAsJv$G+#Qu42vv)4z7uatn1grHXq5Md?!E{VMc*_RLllh7k^cm*e2SJxcZrA(gPPs+$n%!abbPB_%Hil4NLZYKwx}8450`C_uf=dmj5@K(2I=pC{Ub)_XWU=2na>tkCB*<f5G@W`R5rn(3+0Bh~k>;FI;-SvFv>=@7>Y4QZ1$`Z4uENXI)kY(tl!5E34QqDY72fEj10(pWp#7-9ko!hh5&V81EF=5D|TzUcLi8{o9=F9%}lA0g=UFDz@1~1ErG`(`l~iuW*g9vSUqiKPZsw2bs-yyZ~^A?O3qWJlH<Q<mp9zOb3BV6=XGl9IN2NZ3JhVjj=a3o@#9=DEV|0RMQ9;cw9u9r{^VNF!}I&nJ)Sb&3i2>pX=%+|C_{pe5bvi@%@);5|t|B^L<wlJhdE-8>xvgevD3Jm$x8;iF*0s*C?l16#{Cg#y|0*Y2t;prTn%Xap|t`z@)ji^1rje%@fFQspHk7%BA*#yx?$FWnW>yrM`fOVGt-VG;zF5(Vcl|lDsZ+UlpXJM4K0=Q&Tc}hg6<nhdwu66*7kue^kR4Up9i_Tyxr}sK@H^^gkgMn^DV+PPps`_f6wQvB@5uWa?706AB;LWMMNs5V!|2-Kv4|UhAn&ci0tJna>#y(5Ax&B|GP+E6UgD57wfIP)-8dD+-*`hcKpkk9+MZ&j59-hkg1%xam9s;bcOCNL1;CoD-8x;#2^sJtTHk`rmnrqx>|%(s;z)W3+W11Cxt?WaS0O2RS`eUq@iWK1k`u!{RGSh3XeOo6E+Llr@wkn+HYo?mWm<?^?)`%4a|bU)^Ij_iH8+8<~epE_{P2U1+Va#jKp?eV$#0ok)W6`BOi!)u1(aa2o4@462)hg7z;8bj@ygez`!!!j?JF`UAE1YH2N4y8Ln^{rR5qw7ma&QG>85%rZ3Ix{?~pv2<F1d8a+W#{U{;xcmDpERBrJT({<Cmd;c}@d(+3jbPHgppJT{=>XEnZXr%YIfJhCSd6VLgklJIL#i1Vjdm!ti1O-GwMBsGW908aRXh1>((OjeOe92RP}m$ZF5Sw-Ra5zWF4#FQN&uA(awQ_32?BHbwo!L;6&5wIWXrUk?ZbB;a(Ka!{+puT$f2$uO><j8dq~S=mqs&iUy2C>oO~8e#8YiQqrsk`21+b2<Gzn?1Pjvs`*AzrxQ4r%v49;N*zWmN`D3iWr|EoLOlQ{};)DB!73gWRU14>m!L*_mlivEUzKlM7OcuXWsb6T~{T3l`q60zRw3SQ1;=`qBml`}E910Fe$(qkS=H1rNBB5xmF5=9F)u%c^#0f=Di_c{)a<VdVF}TX6o?XXp3u`wPa3#9LEUdWYT>uZ3A=L=W8J1L#4@j%peI4Sq{(Q+FSz9l9ot)xbAl^MoXeRBFpe&_CZCiwaLvTSmO@+~d*5qJG)!yBgeORkG&QhBgL?F#%(S1xh?!F>i%*yxUbxwE4?ot!xwhxu`L+uaM;+%op(YR92UA+4XOdbyfg}qep5MYgRdKBU~yV$6W#9Yu?R;j1lBU8|F%iqw9Pe}>wq%Q7MeAP3Ry{SjE3!%g%sosoR1PYU}A>w#$O?0n;ce%ukoDTJj9;Uw$h@~dTdns=U!9J`k@GRhr3|&2$0J%<tk9+$80Xb7aM4(C^V9VcaFrA?VmdI)ZyKnA>+9n!#U84&H2LiYGK9;iK&_9ktG$j)*npfEd=(SLmqu_|?NnLMJrU@$X**GX285w-f`x(bG*z0;{Ic=`b|D$Pnh)6B3j^=iA?hE{LIz<HG;1GgdqmG2j<UK4!N@*v>7P#8^^+cR6<5Kjbgm(}@w-qegN{D4^ZMbXcSRrM>bu*9pB9n`zHUDj}6Maqkr3N!%C;10K+N*x$vBu<=y99hadK?c{Hi=A<bTQkd9%9#4J;l>V=$b#+IbgO8Uw<3^WycMh`dDAeDJT6>c?DjVjYy3h;aN+yC=6)xg>uF;4PP;zAwF}JvH;k)KG9MuqwZCy{c+4Lo)RHPVlWO+lmSY}(=aO}!I<Kx@BoO!OULtn0VGca%S0vwMGS`BC99pzFxh4O1R`Q1BB;Qux`Ja;?Azk&yoK5$g+P=GJ?6$ezJdaO^=BK=K+p&zNhrU>^c>{DZ#0I@Hi?RKxaFp}v6$1A)_&0Ev+o4LBce-|>({!TrkV#Wcn~fT2OTOv3N~6JBM`!Ad=yWr*0Q9ku$1urJAtWGiELM9^Dfhzb+_J79Pqy{9(aWH&z1J|mQk2T+V*SN9a@5>FI}YJYL3D~xB&&*2sKRC*a-f#iq5FY7k5z*zhcM0lImBOogY3N5Dc<3sTz#71#t6+nmF4)u?gkF=a<Ia8bzspDgln51{jt&FL~_M8%&a{zxmKIW8|AEWB#-*sx$24nn?q%$=I%wja&zXyr$ZCB$h#awAzuWF^r7hn!5ANbjhjI2q2S#+SHY3PM4Za;~W?(X+q#tD?FzW;k1qzK1rARUQ&hj+<7kdf&GSie@m34m|f#;V9qIY=z@|{Y8G35RP?icdYCY&01-6yAqCyxx_vzwy_19!zXAe1JwbO+;Gk5BIr}Z_EJZKCaganVjax$nLVq7CTRj)CSdZqLk>-rGZIgZ?l^Uiy#uSL8O3uZg?AoLf<2VSoSSTGGI->)qi4XGZ<k1G;cmrD#d&lwc0EjNx@PVEpf^LakKf1C~dhYYLs%O{2Cwq&S!^qE3OiAhZ=w6?(DKbbr_|(G&0T>+=LMsjJzGlzLgvOMB@lfdkjCMekwlCkRO_ez?mL%$ND<>Iab*pg*uw#?Y9Sb2RU){pvZCeQ)D%^CwddDZ>@wj`GbnOK0Z8<sv5jJoGNO2r{dyjD=<mv!IKKz9Ih2^MmA0eVMqrVj$VzXIYNys%#FsOK37TZiNSV_m7ET&{%;ZfsQ_YJ^4cyB&y1j8j>Tndv9${uX>q>96}o@@#t>qBBXeMce|k|cD`IHv&6a&`A?wd<4oXJb{qmm!K;raTl>YI3^Zd|!EWDXhXWfsdqimUxHU%rjQp4O4P7r5lYJ*_7|-jwlS?r2dZ~AiFI^3Y!So`$;*FIFa<4k-nb9J!mP+_SZ2rrhuSM+Ojz6$Co#jP+n((?(XIb5}9K#F3x7|5qR9UH#xb2Onon5AzJlFlp<8#zp63jdPc-$fM$*R=?_C}eSL?qiXfdbw=7JLB-dE+r9`#EknA?wmFl19*ygMvHpl?N)TKZP<HAlfGnmKV^LUyr@~+1(Qx7F(4Oh)DMj&OCC#Y^Fo^wNfuIEiRX4>hk;vGXvr(!mWX|i~t|DOHh#J*&x5gys^FP@spyK}y4dM`qbOfXTJY-n?@hcHU+O#q3~gTI~8)@XGcTvnqK>w(NzwO^)%FXK6!PEAOUJ80UCXaT>9JZ<yoepc9(59lGRs(b&><BfdChCe5Lj{Oq1;RSj{ht;m6d%~Rn)`QTs3@9HXd+FUr;q8(Ff)Kan&reQa$Tk0hz~ZuqoNB-i1}14qir1$KEH)dlKY$6Lnk<Px6UIf5cpGDDfW?6>07HhUnd<ylg}<HJgccJF+cf5NQwtXxGB3}O^0H}r$^)sJK~6%c!9BHcl!=iH8Fb`7O$y}CGuHrumJ9r#!=L(-m3Bc_I&VOGMgqU&Tk_1sp9WyN;-|n}nwUTqj+axg`vI&vgiD8dw~;(BR0T}McXJsR>(Hu9xmk14n94$icOZhpgUo9P3h41N6}_^T6yLpw!|+|A>bpW(@vW@IU{3j5-3Dk%A&nqeHsboan#j?{AIwwT(`A8H?jKr^<cFek<L>2BxCR0rdoS}uN}PCSsvcY?veH652I=@pc6*z2@1KizU6Hy#atf`!;6`q-_W6x*%UKMb=L@<wd47eT7=~W`)X8TM80bw45`B$YKQ8Y@;5EfMuK@Z7@xQS5=(~$l-}3s?hJwS9wN4a;d_{KE)er267U}_X2vAQH?)`-HZmOY_DT8NLM`&lpP%9(E!js39)kerZt5Z4$U-kP1<VAPEPzV3N!oNmKuQc3Nj?2b-?3(XFFmc6xB{Hl)%9W4q*#@pxKPw-c$oh&W#f-lMfKgUU=_r1sm)32+)l>PSzV17%QpRrP*aBRR$1%XVQp_`r41dT`yZC-&u~WkRZI`FkpFsz`P-`7-v$$2Bg*Q1}3SME?6V=042)@OVcpADJ&0`OryTV-p`e}>Ygl}Xbcjf8xWOGdGnJk|;>jimY0g=zpcrt*^n%N;No1s*!x}n+T?V%#FjldQZm4OEj(UhY2_nNUsEh}Jj(le&i@O{aqQ;`*3ougDiHou0Yu9u$M8PaQqlybR->|27`Y-V8f^eujDb8v_P49g`d=~+QototkUQDLCzT3{|>)kII(Zyou_bMnp6GXE~nqSmUbr{z!lI{Or<`JnGltJ{)5Q%$B&c`N8WijDeDtOT^<X~YWvM27hr{z05rxkRb88;Z1X5NceUO8boq`Y<RHh#-8~3T6@PNN5R|^q{uro{)0%WAn6Z#k}}>Zw~rmL@9Pk<ty_8l46zM#vh?|Gl9>x>xL50Hlo4Fv2=n7P^6DLm&<h>_yP?i3cRkr2z%Iw8>Ng%$gH_N^DgySykdRs^wD~G8gXaWkEQWNCTxjaqY^Fy2bz}VJ`r?c#4v#QWAX0@`tP-M=EMlLLBFSD&s@Q#Kg93;^&}tJQ1+?)#bbUB7OtdTu_|>69d_V_N-^cq9ws=856KdJ6uIh4+Y7qdPw)d@;-?M;;ad3IXp5!?*LYl6aV)z9J&|f<p_I{eTamOXp0q<U*tm}IPeyF#N^t(`1m4gatl~3%t?=iCyCHU(A1E$~OrIgvpe-bFx{Uka!9$<M=wdXrq`WkqJ&my&1M$u(5Q|45?_54V{x~@e?AguG5a$A%I50I)X;BP$7^<@p@}<q@ZT`&;2Qx<&>w?aW2Ua~Mc@PmrPT9+MZ#YXPfe+C3Xc%WO&O<Ly!@`^f3dxW*lk#M3!Q$ay9I&qJRu}7T0JjmN)>FxuNH4;k{k`;^Q+1hrF&=$A8gvcf{0g5a=Ncu*x<@r@#ypT&M@pks5zYvVKI43$WrMKGsw)7I>v3B0AEka~$jCzbRL)^cLIo141PwF2S?2s#cLM2k_eiqZya@ln@bO|E@dj-}vb>mhKr=d06c<?6^`aZ&2$mG`ssgdln{Jic0wFxg)2uSOFL}_sXa)v8Q%Jyl*(Z{6?sbFGMW)-aDqy9!wO=bN3p#z(LQ=*x_Y*5MM=xnWQrxBuEvajx(TL0&H(<ffHsc@A@_)h7l3q1V^3B<%p7iesR`iY;)jZIefn~F&m!&?3tly+zOMH*7UVrpKbJIW3taZFUH;3JE+a=McwTH1GP)u6CqG?-*ECfH}@T^vydIx}sZRLiKs&z^u_0oi5xBvqB{PTp}6m_>AD@CV1wxT_e7ubQC+=Akv`oVk_Y3Z@2ot#g7#<G6_G7&Mjai*e^&HgsN!~`P@_q#CKG${q8?u=CAAk!_GEk4>h97WC%#T0_pi6aUYk6PJXswDe+%!w<I?RME*Peu}5O%|M2d3`*Q_bZkU)S`!^OnJCVwl{8t<c`{!9L}{T1VL=X&TbVSjSr}Qlf-`=nQk&^J#M-w#MRj8!6~{lR500P*OJmL2jPkC%@*&uI`?A&OP2JPnqZjSj9iL1RN@mT#kEm8owGB5tWZO0!iirV##UQE->Yd#wkMR%IRzM+>NkaAme^;YU`RO<BMOdcHU_!iKZQ4F6d!70#439up=7Vi9t^{eH!{!rWF=!QON8)_V^Q=a&5T&CQc>k*12aRfk^p=$vv<e^VpC}ZjT?Lj&5Sw%6z&nOdR>i0cEyrc+-kK6Ah!D?LQv}Yd{x66pQL6$(T(JLY^=5Gk$`}PpYWo)%v+ogGaP_7&&U#V6Dbiuxz*F?8Tok~D@uBTm=P4Mj|Pa7C{s8%+hfzLrY<*MRBlx{6<}r>ezg5q=?xR@A6qOdHOp?I0@1nnH0x6XKtEW?V-;zjVFYuv;}d^NZ;{pE;LoS9*0HoK6AEC^jTuh2EqzL*I>?Wr;L#;t%4YupHE#4rI8WkIOii)^JRmy?uCuXGW~H-C5Pd=jW499HanMuw@%x-!IZRAIz?K9RbA3C=(bsZ_OtbBJu=A2>^4$0?Tp%rsc0O{~^bpQ8$IR?FCL%h>r@^a&1%U>P1Bz+`B9T^_GJMOSL#<$VWcC3#%EIWs6M@PgGGh-VMBXCD;4){NjA-%@h8O+VAd2n(R!QfHU@QoP-2e*&I$-$z1;&xaq2Mn-b}`1c%a;?3re9vc&5YUb_Zz7Jfke76fJ`=cn_)hq1%*KsMU^%5CcN??I@qV@U^dgNMobf=gzynqVPQb~8E#aC0WvRedG@*68<fNkIlpe?XGCWakqDAprCV*~nrfVkh*f?m$Ck<gsSN>kY<H0W5irY%d(DivJPpzrm7{uP^qwoM!{36h>1R@2HOL<ag-ulD&J3q|NitdltE&7piDrF7SM3v1@G_0w`5_OSbpKd9JaV<`IEZ<KLN#CrxWh*Tj!gK2>ld0Qg3VK-lqA;@5pIBhaO4={Eq!=n=pY(OUr_v@c$FU@8{)-Gfv@#VD|s`QOB@Ly6wDHq+GEFttZIpCY!22OP={iXm~S-5WD&9o#%O8s`*9q<d{gwzGhn=2Yy{&qj~B><df^)D(h=<92=k}B#wx2<2-#7DkM8keXrIj-rx1rPDD)ss2q!tTz?ZY%#CTl^1Qy`HZavv{I(1^xZq-}SG_eF>fTwWg>bU6D$C+|Nq%yVSN<IL*7fu0dK6J%TyhWpqb6brg?yPkW2))t;^sxlaiTWSV0x*$1o5skuRo7&q0l=Tr@pj+|H0bK-PKIT;8g~tX{F3%8${$0*1Qr47y!!VLrm@1^#iAov<N_|wU&4EEnopJx#sXG&y`KsQst<=w$;7A7TT*^I9-&&c7t7+QCem3eXg;=P>Kg&{b|r$>Do?AT`7=ipffVao-Q(v@bqMd}>mp^0S_`S0Y8vTK)s3DWH$ayt1QG{cJR6jZga-Aq?E%Kr#`iGtM*@<TA0XUiTpswsmub6>FZ>h~_f|J6FGLcYYRH0O1h~rKdB&fl1mUg6Au*E#HWU3WBc{0XC)h&K{7)v=^}XULR%SkcTw34M4$V2sQTCgW0@{*7dWEkx=*{Vt1lHt6yR8o&Ter8$1zjH__`Zq*yHh3<yk^?H>H@YH>v+0mDCo6W=AI6<9~)kD?t<DmTRP1wcZ7>D!O(+VT?r8?+>l|hyv=V^XLqplq2|Ij{qD31u*{$$_Nwjc6)zRq^-_4_e39^7S?MiF!4^^toPGufVL!bk#=S7sa{HfwH~(<C8S-m(&sJ@!ga+QjcKqX5G4O-Nf-SP0Ey=^nair4NluK!6Q;rXRXDdw0%x^1}r|z8>cr+!DJ@OXYeKvI5EUiXcJO~5_gY8=>qKX}0SJ;|QGIn}H&Fw-R<!B<OaoH)wdeq*rS!99E;y<;Ml2{1|g)opBE@hfONiX@xB?b|?>NOK<oUnQLB5)o=YU7YmRRm63+=E>hIoFC>C$5;pJ;x@XACX!{#^h$+^o|_<YxBl?jDvN4!DdDSmlOS~bN}B9#2=qvd_W-oI<jlJ5(n_hKR<lAxZT(-_29v)Wv&N5K6TKdH6vlj=EDJl`CYMJ$)AG~Flda<L}g4Sxg|iFo&wrSGkpA+ZV<p0VX0o;>gxF)pn<jPeg@tGv^EL_x2dRfjiK&d-R5tm%x**j7K!J?rOQ98pV24rTDXQo)_C9pv-VC!N4O0;GiRTwqr)~4&x)^$%0p1POrn&eIb)5eoel#2v9#(X57?Ilj1+SiNL}g~hII*V2@ZL{xH6YgtuEJzekNejkadbUZQrIG#wC<kJT*|_SS<EEfocL$K%lPDwN7vu>*5eSp_4h+aH*!IEsXCVZVT#Y&)|^eRJ9=KnG&SsrVks$ww?c40f5RHzm0Iv-$??_)#&aRBL=@;&rMajndJcKoh=0KV7#EZ0#wqGbWMvZ8Ev16apeGCdMuhTgR5j0r_RmD%I3z+F-*2`<kccS{f5R-H!#O~u3{&e6=2myWLps3>;|u$0aL%r%~HpU?P4+1{!o0+6cvF%XG3?4DLWkyBZuB%FLtw@RX{6W7IdDEdfvto<krx*>1iBWP)u0$P6V}R(lA~aXj-kVl$KXF6i=+EUZL;-@9o+&(Mt|&p#+e#b;bpGxyzf!I*hPcIIJvlio_!d4rWFB7A*Kuhc>8I$$X3c>UbB~AqPj#4)Sg0>qGM}qWj5~EBgG34{gTVA)Fzi1KtGlekLAcj~b16^qLCJh7XFc16~`Jivw+U$Of~TNsNc11bmC{@L_%T>;o<l381nXLIjHAHV(^tuDhSfAn+}*>?`VO#j^ksBv0b<5(iLO=jfUemavRTZNt2+mjnwLUTHr2oBWyPowN=z3~Y%^n5mw7%5YniH^gcUyg+t#%SNUtlWuU_S>LZOJY>7mPVyk1kUh~5{HPF%dL{MQ+X4xsp6oQ#S!*b3MdE#2PAWW1WdLGzv#W#UvD_^Vg=J;edA7j2p~b_3S~-AKPS6~Y{fj;d4p9)h(J(l!0_5%_fV(!#b2E#%MU1iy?Q&wXY9x?hI!QEwp0Z<4NC`u}hw0%Y%sog;Y_{nTOl$C{=cI+}W(E|n^u2iZuYg|cV<QcF3P6c7n6;h6SqvJu*p3tU0mJaAeA?rsy#8B4?2nb<JbmAeNHa|Jsx()?OqW1(yOb#Xm${04TdtrdtCoX<XDr9@(uJL_eV6FdYoAUfHop1v0L%czVlkd+A*X+7fw!<Bt}rjS0TK2jDn2(n^>N3cgKM~SP(UNGvE_Kinp>Qrh!Hi>e>9*TSFD^qRq|a;5+m(2E>K!v+5{ko2tQ(DJX=+KJ>E<y-_(h~CCN{}Ng4x5OHmnQB<p}nG1>cV=VqLPS$luzDF#+R;P_vs;<H9t<C|;&1F;HXq>gLPD?BLtX5f9>w5Fg^KUNVgD?2ax{+%om^PL1k0wA4}^VGzexY#9Ms(&&1>um<=i7hIiO3$a4U6$y(wEv)o(wi-jB*7uv7{qd=6R^XV;p1K|oAORiOIy{9u|Q|KmHeAikDo6x8a>tQItDkaCLYx=>*vf`8;?$v9eQv}fM^KldQ`D3N6rsa`3V2H?7>E@o1}o<bfK)k&guexIMQA~+Xyi3Ksr4({OUqWp^keU#iu#+AinVYjjj}8Sni{PnVAQmY(EE-D@}%D0MWi2Z6e?pWwVt8L~%o39?o`|G6`<63y7$9ZH0s2e-*<Y!!xJ@ScYg!Di2-><>AB_aE0<(W>NTMdH|4!4hsJY!2196U48>J%YcsVrL)+w<Iv8rMSAgJ19Yw|Y8*~%O~LJ{{aU;*iBjXMj(ux@$EAkS+Si789v|w!xPNb3e}HRip`OPdOy5$uwR@S6!Dl?4#~K|ElM?wX*y>tbvd<Z$jA<o>Ntq|mfl*PvPL-hcO+wE=jqhG;xg^@anF`EmVa=>_zXb1?IAf*#AMMl2*0>?kmj@KLmb*ix+N$<2Da^S&h0TNgyEX5rjkK-apqjv9^OKmRxWZ(d;OEQ6lj~ua4r{x)KHy2?e<8j-SE%JAGKF(9$?)EWK{dEg>$yZ(wDk~Z;@E4$K1A)qDAQV;UBxb}f!N-AC5PTbE>Xy$Q%1AjS4cPAE(~+JTJq-t18Oy#Z|>`+R~g|!n+Rm9w9==yit%_U*Aha*L$K6n`Ch^-zvS=aFr#wD>gN`l0i?(C5M@(|jS>yv$w7yyJG2s=!mqneTR_jrCiydqmlKEM{7AOD^Xq`X%J?OiAgkq{j4m}MHpa8M&)mqa0#Im|K!4POJBphdV4H*NE&`~eQa0KRBSl2y!ET~c-5k2*N4040eG~wRA3w{fRX<sWVHmWfd3q82Vqv*Os5;%eyggysK9{g7o2VAk=aE(tRyhC{P*CT3@`&$WV8BcL)M44Zu;mVZB{r(F^HwM)LkKk;qGNFr;LIkHUwbnCh&&mC+Ol$yV;Ex{o^=+lFoyShM<LI|&-LjBs3j`mslV!&V0r8>b0h+z*F7*$^0P)DPusvvACyH|grEuGX!F+1rP7|b*MeSK5&1hC&CLTR39K@SM4aQvFpaWCgydcijc4rt`3=AVVp!=bQi1^Cp{v-&E$n#)Jc22=#S$T+QJn#%K4Mw>Dtd}8bp8bEa<uG{5p#tyhAl?7)pIoqhxXhth-3g!f4||}1qFWJODuzPn9V_vjm3l*rz5v%Wp!<*y{$&IpNJdV8<F(Yt8g3Qc$wPgFI(LWq!h<2;5iC!HZq0pzS)clY}=bHnB0_mn?q{er2&KxkIHU~cmv;Z!dEs!p=b03Kj(o8g%kp)^h0Zwi`_^d{Hc4j>?Igza?E$i;YgzpnMD)l`kyHi$xnW)&?Xa5t6A`8sa$NM<G5bL0`5T&x3%n^c06k8Hb8c5=p|eu&x#_|>lSQ9+5@n#3i9%cyFlWhf-=P)8H=Ft9Aj(b_&kc|%Oe+rz|Jb4y9v@%LD^jExg{@vHE~I}uP78M6U5sow+Ii>ojO)KcUS-lIW>D`-h$zYw=_!#<V0HcvGwtGt&gq+Q?567ERxiSdip?1mB->Z8_|dV$UH$tZ6QMs5weRe)7=M;{p!%JFxnrl9Lm6m_G@iF+t#Km0xXRMGi)&ARhS|alZq5;O@a4`ZEbhJzqFh_^s_I|Kl|;Tet<)2JiVG|Z+Is`f#-3?NE7bAh1E%-;)dBKT+r3yMILFiyvt#2$Z<OoesV6}!E2l}f`={>n=V?zr}5klNyjmOf%Dm@Mp!hwWWFL4+>zM1TQxZ=e{q@JWEfwrlT`JXMOIMcA+E@=@_DU{Ts51dKE-M!#D79}#KBrBpih^zjlNBI)?X@a8+&h?aK!pUq*+MB#|T6Q4&SeksGzTfh^Q<X#-g;LI+*K>(l4NU%0y^-nkowXk7vY7i<7A-k{dC*Z&qGY&KGtHc>DNihEdg#keR@b4CCb7QUpSR{WbayQ`cGHd>u9WgJwLb%B9Mrb#u*m#h3Z=>M+~Y+k_%9?T?6IXA|Wc=OTv&2?ArwsZJ9%V$@8YMOfp3w~4+jTm|C1HBT|rJpNxB(fTJ5WccJ3694JNQJLPubavn~Th_!Nz?f1RkKSSzHu8)&dHP!CKA<9+vVAEB=%Z&3p#*if7j)9rrjh(ZVAGL62H!i;OTxFEhmSb2&p%}3ua3A*r~bqVP;n(iICGvgv`}WZn%B7=R7;ym$a&^ty{%p;U$PXdK)zAYX{7K*!@6ZU1HjzJN2fLS9ra~`mes!LHK{0PQD(CD**}{;S;tx;OhgNjP6lS=d&!V5NpHNj!(%=Uwd6F$BIgF{PT?OZnN(DZfhvLl2RJ5j0@L=F4|(Ft4|Lg+3|}EQ5a@eElWwso2z5XN5qq;mBL@(`p$Nn9q~Oz2yE00gV&s@BS4Qrv0!Q1@ywX?vN@R?!qo7+W!)k45Q)^z!77hDd9;rZAA$CzObgoB)8^1yN(xBu!Amx(IEm#nx12>NRnFbf4eKA6yW)pb;_~w3xGNi>~f-S5t&`e;jtZXPw^KRy(!RzogP;ecu?0%@N1wuF6(AjkzwHJ4C%#Y5{yU>OgOd#1ISaD5C+~DrFwDnK77R7T;FlC7ZnAt{Hih}{Xye4+X4dKYODPFEUp-?u@Vp#%Tgj?i{1k)}Ie+5lJlygN(%J9%6I#GPC<`|W%RLQ$Z)F~n(uoF>ccMAW=om+YAjhamq+;V5io#vIn+(O8?ruRnVY^_rh=^Wd-UDTTeXLvmBtGZZg(Qs^mmewYB;S};XFJ|Cx*C_V*IX{Qr7E!78HAg&<LscPl7F8lo7C1JyeO@s`Beo0!=#ksU|6Knh;c~RookdVRqW~R^mJ4}7J;9#YDC>7^I97dxxh#Q}dNz#jYZI>!EP40B6km80kTmv43q@WG=tHwhYZkc<Nj;?d;^zGj1C-&mme)UZqALlQMf<`Pe9PMc03Nf;E-V>Z+eS=o<CS5Ev-{+)hVuXaVWZNMS<oCquSTb<%&u__P8$D=m<FlR>9j}QoOTUSbB2=!z=xT-CfV5<l~R2Wc!YtvdJ<K`c@=Y>66rmMH6mt`h!0i%oyPic0y~}fs)?lAXGYHsW^-@-6X#>H5=auhCgLRHZD&x|N!Q-w%Ssj@=eFU6h(#VWwd^v(OUb%@HhvD8e{jpn+X3?)1Q>f-FD91^hq5&x))d3YI;5JXlq4i}Re2MZ4pG{(RY7podD5vT0Z85p-m}#A9k#D=@6>7N@bM&P-aZZtLS{PRyXXtMST`;l?f6?+L3jxdBwieM1dpn9{NWEw0lvNA*e2=I+jm4XK~DC`(L4>G5*=BBq7Qnd;l>Tf`DUu%ntzIO*0g*y3)2#=#dHZy12}?x;2jb@)#3C8<+ik9YF{htW>iZas0xlnP8s8)dtHd&6Y$QrFH9LkaaT|GH`-&XxT(|VTM5bbYo{LjjY10MVu^AwIk8D7Z_-Xc+rn5u^RQ&d05sUXFm>N%gCm{<&a9-Q--e~;9nWK>Upb8<I9}sX{e)PjJME&SM21oTM>Si$w4y^OuquhW4TABI9Ikwlp3dkPwf^ujp}~?ZusJM}=>r9|U+-8Xp;qw${33siJ{hjTVSSP^rY(VR3;(};e1jkM&^IE?qKU!lxYMIygBTr#GrWdUNu)<@V>~&fP7??6UZ(3BREAL7xq&xqpREr=T8dkOY?fO<f*hU9RHCR?KH`U-kLJ<@UFjeC?Wv^OP);=YHEZoUEcK89yr~O*<~xkZuMZv~vG_-Gzj<6!+rIGDhP$R-YGnO!RZotakkq`?-xJ_f6rx7lBI_~5WqpsT;JmMeq>PnEb;6e2#%JCrZ#s;^c9kr}jUQ45ipD$7U+XlZ{Iaix#-bzaa_cG!SM6stSC?uNHWs$7^B~XwZp0D~Eo@}l&=fiZlZVymg5QDo6ZiJ-YQRdHi;D#?1unxt^=ZN&{)qy-Y(S06_z}7~7Za*&<pD;u2xMytun(L}g!2nLo>F*_bp%kAS|2~CX$A?QcV3D}F&s>YTqz%Wp%Ag6{GecN{rM@I*b5r)=J<#0&Iu&}MTb`#9}!aG#;M$_%h5^WQ%J}1yVcJF#dd+RSuD33(iM4`F$AJ3rb?B_&A^D=k?x&#XG<^)s$o)6y)b5$jWC$Btb<gZGpCzpSzc5yU$I;;ojiSIW-I;7S=dUGPuG2Rc62xaTg|W2#%M4+{hEm2J8LxsX5Aa<4O^%Kl>)WLL5zgv!xqJV7wYX0((Bv}nJ%kyD*pr=QZFHLrHsKZb`R-1JtyUO4=M~sf0(h(=K%&JoXVSibn^lpZ;%csTg8htQt2a>cQkpR#Z=!jZg~pN*V00Lkz2=py5gVA4a)h$F~o+CqIS5DV(BJ@HCS}RQ01YFZ3;CjiG0;E8X!i#)$W<43ZU6j8f_p=gGCXHMkERzydQM9JTj@K0Ut=fL+F`*V1NM@Uyi_eqE$<0>tPaLF9CLy&`ha_KvRI-6}IL_O95vIOOfvhZyhl!5uhk;Xn4il=1Uj>U_XT_=!Ar*n5yB*I%1vB%(1ojvj_rJ-2=&khd|EG1tqDF7@DkL9(%TwtUbey6mK&NX~o?T0mLV2Z^(H^L^U`5oe5mxyvYOwmXiTG<g{``QE1pf5VJSXCzO}9q40)(k^1p|?p~>N&zqNcBAFNp^XY^Ppak%-UTmtf%dr*p7W<XAN2(HK!McXu^1qzv8Yu4n8KiKV?@U+kl@+Z~uj{^gOcZuT&_k7L03zxvj^O|?WQL#+)x{B^RU(7}ax4}{THun9bT1`=g^c;gqekHf(NrD@OJE@Ii?yFH#`}rLYs9pMnn*3?<&_eqW_{SfzAirJqlh}PgSVMka!nRa+O2#_j74%RE43JQgO~nT6tlq?Oi%*BSAe>!0Ua(GN~iET4_MvP1m~?#UIN8^1DB9N6D$~h?zx_~YFzx_t1f4N_FWC3zs=CMp^ra1#|V1pv7f88fyz-oc#cyZ4z#0$fQs1o5Z=$j$5s}_WRb*ZHU|@(IM#p#@L%XF5aJax6r?p{)>aRM6JAw|-&?sJXCLHoOcoHDy0SPd4C(?+iMBGF=k7@lqX;I*MQrs(TXjK~a}NKyJ4@pEN@9WT*3`wCT#{m0C1645PfrqzDhV`@YK+DD#<jm)TrvHasp71;$lK~Xi~~lw9;lHoCdQD9j#{`-xR-C}C5G$(cGdi`^<8)~$Wgx+Rb&m*%Mox)G)TF?Ab|$rqMG>~I2~f5Y4UN|u-G&UYy>E<xfx1-VjNq1634`^l0Xf?8H%J7x0pG!j21~F_Uo_E>Vv=M&pIUib4B6wK{v5oy$M=A?m~72C{=U)=SC7qjN<pZ&gyY0z`mX==ffvhE&;dn%iHg~0#O2p(o6I|*IKy5+^C_!m4UA^k=ULHAg_aLc>og*Qs^g`$3h#CEc?(L=yFTd1QA#?FdM#?TSOke+n4vhD)2s?2d%oljw~=ktfoIsZe@#QF|5fjP=4IgmOGL;f;y!(1NE3?IC-Je_DK9+dBj$k9y0#13Zsav`~w8qSkG)!AY>|7_i-%*W)0ktmd1G1!~nFTrXJ|Ul7x*_rM4CnB!JhFDB(B5?FRbW4!~)7r21$p_H+_pzc#@2=n$L#wea_}Adu%w6Tm>6@(1)s-P3D9FFP^B0?-sQ1Z8F7mo<f3ikBp+&H}#N@TvP}25h}58&MUGIL!9cQ@dqfr<J{rz`wS&X^?yvGu4bz2rNxksF7Q?wg01tT{-PbcOKLpexGQX6E4pR^Goa<9vMQXm^U9DyE27-ps_!bl=B^d_>WwH(66q2eQhW~k;GMQFsiKL%d@7mY)P#NdrC31&GbA<{uG&k{WdqFh)J*YR`+qyU-p}M<dQ<+rtOLQdS1{)=OC7}i-~WlT(&R=zUNF5TJ#kjCpE~x;G_r4Qn{2q#BMQU<PS%^536R>2hZ#|*vK*}!>$@1G-QxxUeLs}N00d_i31}QP@#7PX&jNkglMI=nM-6J`uY<Y4+ad@`i?{f9N-u+<CWh#jYz7(`D}&ZPOutqv?_EM&j}<+q&$zDRg>QDBc1HJ_l%#t(C`Wk&h1>q6#^2jXtD$k6VTK8<K8JGwX^9UKAr7Hz#3yy6wb)Ff{&(gI%FOFOKQ`mCLb4_k!<qZw<$yYH8n167VASr3^!L{?LT1iF1!&44xr2?9rUBTS@1@b2;+Dq`$W%0oZ?T^GDFLNNrc+y{TGzwc+dYAV&vgyNQ5Nb32Xp*zm|2lRlraO3DD-F=|p;sjSnSW&ig+0=q+c@z(+B-3$KmY?4XYodc>^%YZgxnOQHFng-Os2FXabgx+y)>L#khF`##WI*A&65wVqi?Qvcf3DiB~{&KRW=I<|$LRRdO;z&FV%`NB2WTbLb)W&#57cc@`5SSW>V5_fH(;bLtl`7ab0=Uyd1Tzr?4FM~<EZo3r{W<R=iZzemcZcdvn=d?!wWdx<;4a~d=GwO@|ia1>xtdhr`gnq$f_>M`%D=WHsF>i+C%w$$FUK6xA0l$m1i0l10w|st9M7SbRe>?G`?!Yc1*qZ`WwcW+6Q+X?{E~b2cwLDRvKhG;r*k9CKzW2Fgseu$pW?|}YGDApu--L{^x%s)aWO}=o`yN36nAd(K6PrFEu*~9ge1A5af+E<M+fJuxR2TA@_nZNO>6|QtQKo1&9!jM{GMUCTbDZV~m?@EwL;dqp{ciM(&^woh$hRNBLIAko<g(cO-KvLDL<wl0e5a*M@m#XFD(DF?5Kx5)WxCdJ24Rv49igDM?A<$G=HxVB9KrbWr%~X#YdjSy4CM$f)1IHKVaLZ={acR_Xv(Nhh&<wgn2|ly`^$s{Jj43sn^AT&I(%qcR+dM%1p3BpDfwpzf1fZB3cOl^1etW&)8~za)sbbgEC0=*2%Zl%$6cQ+PNk8IRQWaof;9w_{OOwtd6N)J6!3&=X!fL6vu5kf9Cjb^uqmbD677zv;K4Vn6;~D)S#OMabu{xh$#q#mI7z|n6yIWoArB5YJ>FfBYP)T8rz5^eTSoQVDr4|hcmP}!;OP05m*%;d3CTg$_ah?ZD>8Bo2uhhXlJLbKX))IEsBerVmW;_2o#Tb77z)oT74v)pN$}?w4`_|qYa46Jra~>?-Phh@K}bn>_AThmCan0io26CrkIAiv`VX6+IuZxO3MJDi!jS4u^XE0v3SMItJ^nOeeOj660$e-TQF_s>dZ5W5u(?0n1f<J&OK$1;hC!cupDMTTdsse08h}t5$cV6K>yy9kp4Zw4$u}3t?;y<1S1YgjA<Vdr9;aY)+gZ?>XiF~f=k2z&@jVDdNHv39`YiZja}4vXmaxu4Sl<T7u*5WaTfuU}2GOoW;1f{7snBl>JB-|Y{dlD_OSlSk?FxV1c{1Nbkw6p<1n|ww<R;-cH8{DBn5q;q&}HoY2dv8hc?SdOpvfKy+`8ExlUCW+dJlwqkgW%r;XR*<rgR!4-6<_vE^_vel81q~Bgq5;uO*<v7=i&5WIIC~?U$Fp#n~_gXE$JW9MO828~FBNHG`7^JCnz-5n{_GWf?aesf(RJNcHkMbizCL_HL!L4gY*-a;0lupl#S3sC#JPr@oIrurbA%&p%=fQI;+*LiV=x64pVgQ+dwsh&%i33;V9PcBi6w)m;2)1xUq4si$MAiWQ#E8yx$;>KdjM0Y`r2Wj3LmG#1{{$`v)xhsE88$t~3tRaH;T0Pk!OW9lz-VB>yG^YJ^z)bK#B)K1n7De&de+U&htoCeZ|g{}vYY@!>Gw8^zBf=&%(R^g+g3p?tV-WE~8AYFq-iIV@<l8<pdGQMZ$5lO0a-)2#hlR3gl{(d`7Pi9yO@&VB?fR|&~=?#aN<{2%z@#Pe`l7i6^P$PATmoQnrRj?_(RR*R_7AevZoRTz{EA?I1!F;Qe*fv9$9?m9h4gqPzGZZ)g0l*u6nfx*MV2kV~+?xtf02h`3dmcO=Yf7uy1HU@mLml-}tC^4HWPh7&KZcb@4hKUHbBHh)v_wa-heo;vg_KxmH9@MKZt#%F2qwiv98ckajkt||=io@f9poUdwHexDC8`nK7J0{tB_EP8OS&N$#T5PYYTBwLDcm`>0czbBwmTB30Z>qtPYvn|F}u*shh<ChPvnq_7~CjcWCsN=Rr+pTz?{6^+8%0A_xi+7z;G-v{D)a2Ongw2Rjp@1`~y`yT$&&NT0}tVTX$2)QrP0CTy2C*j*rL+uAv=778u|OPgCPOEHN5~UWpmCvU;*OCCd#*`@~2<P3!HO!dqX8X09v8QxN1*t~$-T*9{}Ov@GaDe;_M1MA!DUrMU&nu*6Zyea9}R^v)oP;H!`nbCyfy(d=vvn}gESNcnoG-+(*<Cg?$^%$C%#=7GK$d25)4N?Xkpb`eq(1SMR0UMPzJQUaoon>^J3=hPq1IaYUdRwiJvqRA@_Mta}eKiobqB)nxNEKVgj*Ih;k7r>DOXqwVFHH@QyfsP_cdgVnl9ESDlxc%jeNlY>VClNIMici%lF<l{sbhZF^J|Rld6NI#er2_vTmf1Z%xnzh=SYcp4t)of2`LvQ_TRuVS9Jm%hutPgqGjR4IyiOU>^`vH$OjKDWQp7VGP#fG9nBub?4ED)-m@D-?@a9Q{ir_4UbdivFlu-g%Dv@d6#__7o>B!O2hvqn}jQiAeurDP`MExtWpRAc{fKPgp2X`=hZqoyLCvna5D#nKyyEew{ZzxS!hnlynzg`rF_s@X==Om|R2cT@0N1Ct~FtkwXVV1zdaL-}|;qg-j^adKvHN2FCYg9LwAs@>Kz8BgZ%Zfkdup%TJyE2ly4Y23E41+x6RS4^ABL)PIr(>NcG|gY<IH_0@HqPH=&}2&O2#-4qqe{}{&yt68W#NBZ=Z<WU{J`KO8l}cTop~&JOe|gnAq!X=bRQ9JaSuT3bisrFdChqcfbF<KbW_=fY!`h((Pd~f+d~b9?0^RRju2}dQR--3OR0qlGRiao>qQyL&ew5sMrO;4meoa-OP26*L_b@R9llG5y*<jxG{qd`JAD2tU)-3iRjNv7Qbxc$T`Z`V*b_H)1Nr8T+A|QT8lHNVTA@D?S3i@4V*i?^Q?4LbG>q|8Lj6)6nzUh{FG=NTPh^5%2mD_)m<^a`Y7*`5BqLif3AZD1y1QlFbporpEj!Pwn$OspGILwiI*%%*ybmBmQ!uWG9uxZFl8AX3F2abxj={wmO;~tdi|L!$QB@6h3bzG82tOfI5#(4B-mN7Ho7oqz;WX7U5rUNza#fHIAEM!y;X-zSA;^G@966k(wuA;uz~hendlvE;mf&aPyE9EHA%mv(<wJD+r1N;w5KK|RB~~Q2U16jfPwOU&y%e{^47fD-TgVa#%iSKZY~Dn!<%8yl{u*wY365cNb0wJGwXd?rek!87GCWRxw^82nhc2Zp`<uAad>{tM&4^`ynJ-M9`?gmF=#hr5s%^ONgm2N91t{@NeatF|V)jlm@;$HFD<r!`aKa~Gfb8Ov4XYL#D@}W-yXa^_b`>si65BBNO%B!OeKW*byES`<N^{HP2m^ezIwh>w!O~x&?CouNBI907n#t6}F75AmK<E3wD0tV2Chd=n7hYo%S8)I+Xuv@bQrfb)N_J-eZ{Hh1U@XZN0QgXmXY`X!J#$Hl6H@yb;|pA{;SeZ-Z|{WMY<Y!?jo3n*EPPMWM(lw@{R4~W(n^Lb7<ITxS`X&ZS6h&7pLNm~0B9wH<O?)cQZeK`G=-?hRZHN1-vcBX6>~U>X9aGX`(_CjZZlDyQIbw6s#lP?BotPUy~9V-zJWXM6+guEe_Z(R1%j8>m)6#GWbL(|cyb;JB<-@PH@+ZY=o?=vNav9-Q-tqNNolw8O$5)ke>uHsJbip!AiJ5-3Xc~wA^?I+DHkB!0a9%)SGG0h+N*sw&7bliAqXI_R%N=2;xt`$Cu6BK&yVjvuK3RIQ2uDi71?-l$4?4mF@QmuUE8&7A=|DkY}rK<-)%zMK4?f{xCZri>4wtog`xs8pJ5OMS+?`M;=Ge|t~}BR@w<G7UV-M#`~t}|)Hu)kUK;+KZzbuU?9QKmXlM%xXQs|Ljzs|sN4VuEl|?-i(is)T7M}3VARmEe{G(KJK8$JS7Re^1Qg%A(o?c31`z^T=RcZ4%m+9!jbYeb_%;+)Z{I*B>4}>(~FP`=)+kMGAuXbpWj;mPGo;E*t&Pp1}tk(ybWVYMNY*GX$)~|SpN2@E~uA?BDfZAYIjm;gRpy)c`cthL4eskSTwXp6XlUH63U8DX$^Fpxd0hUKl7b1HlLx0{2Vrmx1dwXP?iH>BrSOmts?l%4EfoqHaFDu!K>1G89qIL3+;Ip$zb2<woFK4KonYI3$l@ZK~BYL#Q5=e~hoW-TMw2B+Vs!Aytb5wC(73(RI>$3KZs-4x0`+SUPg#IIsU2;^`18uX}(?Glk8}mJ-5UFuV6%7jgZF<&U@;CNk9!wL_PVp6yJ+xSaGd+wWGKp-{Xv6p#-LB%jrFAQf_|#u_b>xG&UE1v?)hkx$o!EE84mTOZHORS0j(D8~@ZhogBWc$PmfOpix^O7tzP=cSJvb9l;WGdr;E>TreNzc&#vN#8V`*|q?=rb2;XodCeR;K49WGu7Gi=Pmcv=&77mN+mUEpDEQ0%bRnJQgW6x4ZE&nDf|jdRhALLE<{1$Nuz>uRITOMAs`Byx+wvbq?wXaa*7b?`kC*YegyL~o-CJ#V4nr#)k2>$izrqF`S-1YbS*{5+s+$-TVF77{!@>ED|Ep1ue^c@%)tJxWOBIFXfr&s<;z8yY@75G)r&8V!h&i{zW>#pQfypbm8>4MwwcrnyTYX#u;}E)Q@?t9s%}xani+XxbW>8df9FT@5fQbm!G3O$;-!T`*^Hc`<16C#X@rJT9qdsVQHLr!rVqCmFuC<UZ)G!QnFbAGNy0;In}3fhreNvQLklS+T5LU3>X!whoxcc5Ko7xab3;NYq}3U-LwNrBd9>!O}%|MU^!K_-MoA^l~nhDwLpE^wdh2Z0l6ptLPY-0m4k&_~@;2fDXkI10vS+MeKD$JHTAKhzS@57*)`My!RJ+#X2=qLEwXIyyc=V`rg8)a#1<WXN8<tgZWyK9PBdRC}_<|@mCZPVQ}e18C+DK>^3M2PLVWbb307<!=>|DFk~%u<JR7M>YO{#3v`InSU@pNVu)CBu<;^QNNs?(_>6K%HAFUopfOW^HC?olr}bj`cH$g`qB?rK{zP!%Cnn+lY%s<83T+*a3jZqU4Cc27%Py}rBMgI_s?{T}Ys<yDd>Y^JB7LDWL>~ZR#~B%5c>`cBDz2z61A#!$qv!ws_iv7}ml%U5vWXn8Qc~1$Cx|abRknGr&$kTq51Po-tA;-^kq@C`zVj=z;^Tbl_Fro+oP^zP0rtaOtN-@0@8K&;o)z`srkXb_(C#1W4f{YS#(`+OA#WYju`Gg)L@d-jJ=V&tFrnIqg?@MwW$YzLe6rxKCtqmGOa;4OrNaR(D{COg+OL;gRGT7yE^ol5kT)Biw_`!139n9zO)6+^$)-F2Q7QSuiz~6CQGPgJz08eMgu<~zl&1w-d^Eg$sEBL0(?0?KwjCWz)f$mu;nT4MJ@8jy{V3MO1<JExLDgewNFiy!!@v1>eh&JL#O5xoiJywxX5BP2bi_wkb@|9o<=7m}&V%wY&^V5Z^p2`Jh?^~8Q;fX#t$I9*DJlZf!kWA_@QuX1U`W{jD9X`{l-FpJO}<QzjsVM|7GAmM*#9ERo(&MfXg9!Wa~Z}mX|9RNXpd&5D+?)u(xtOz_5Ti2Ev?sGG3cn?8h)WyWZIc9WVEEW<X!V|Yz#|o6~n#VjWBbheG*4tU0Si(LnZS$7Zp7qwa|o1TvRTg+y08QuPc^9eS!ThaAV-;_PNAbSsNDAQprRn{o*TAiA%u+?i=@dV5?$jt4Ro^b~Z}8zkqPX^b);-P*v+Hw>f9=Cz-xCc;U5oDTeR=UcqTlCoN%4S56Vu5YM%OSsz$oWTfEEi^5b)*mM{xq^Jo>c?1<3>X)p9Ef-FeCKsHD{^20=j7N|KbcDes$`ZfDK-ySfs+%`~`+)&&7y~lyEVIj6N56#0e^me(2zs@O|EM9aAPaDRS<|CP_}+{WsdX{62OT8JE)sn}b|miW+Ep41+*j)`@hn6e7E+bXFYaeM-I+}o&ffQz6GEITe_I>NcsUN0RRkJeCI|J^{00%cBALZ=Y{aHnYfYI)Q&NRdGkcu+NyQc;uX$ATjB${`QKefF#F`tyL9?>iTPZkCtA*g1(HtaDNQl_+yDj8i;{gk*T>#o6PMPlsMy&WUSW}p48CGcHWR>ODbpioXWZ^N1Glo=tzSD=kXi08<HZI=@(qCmG;oaY<S6B9~0{4d-Tqcd&*x#2m4u2Mc638F176R;s@d)9(YHN8xhO>!N6^w#HXs-N_@XlQnr~huIoqNTTA`uul5^RT-=_tvhiNLDpvgXXA+^X%mPUKzB@@MX-N@u4NlEBoxWnENoL^y8$gw0<sH9l{(4bgrBW$eVM3fV#lrE(%9aaT06b-$p&@4H#j>GNy{2eoTLgcy7t;lK!XliH3hY+nJi<^USzC>tL@bzwO$a~vDX6>5W}e-Os?E2T^_rIcj<)M<w40!-floB@>qwWFNH%yh#VoS;m|ScgpqF>G99R6q1r;kW#D(m2H`o1n=jwCc={Idn<*RpTOeHDU&ZNJDO@Vf2{H;?QcDw-Y;0!qO}bp^pqvZ7N6;sp!0q=!f^}4T(i0n$DfX$udl5gv69$HHIQVZBWdIM_tmtL=_~#sFsI_aVfDaN?X$}pYe3rmrB~x8#^cds15;j>E;n^YzJaZ+B|+7J~BU*;j9P+J)~xon4m_iXdz?6ISC3F918~r;lKeD!o#zsX+>X?#Op?l>y_^~SFDNldZ)72$mKL`y~pPj7P?esgdQ7mb>pI{s&=ZHn5%!#M8%9b+vYG@uoka_feep-SZ-;;gql#Hf>dAye}V)>F%AsJ3KCE_1#uwYK-dy@Nu&%BD&l-Y)qkS6tWOb}?!0xzbyiAxR|@UQeF~X4u`JRk%CX12FGHQjMu(#+OjwL0kWhg~At+D;yTBmA0*1t(h8Zxhkii5BIG`XCwTA^U(F+kKxFB<y7Y0)yB3VR#$KfIg8yzA-bYNgagn3{nejXS$v%rN9K5+RkhDl>)wL_FPv-cI1pEx6vnFbN`0Sg8O1_;0b0S<=%EEpm{FbE()1RsDod;<Z3AuJdSu%H3M1`q=FFG3#ibke<AvpUrpoSNgl9-`pR167Df`rprvGA2$<MTvCR)LKNz%8NPoNHj)fQGdz{QxbGox@pKr>H4OVw6dPeaQ*ZkOCbdG@-2O>@4cqlmMV=LbG)&}88u;wqO)^Ju~dm6<CIXiv&|Wb_p4HTwXWtaVv(=tn?L04XOHmb)<l!#X~g3vs&v=prIB&Ue+-dLma>ZS(q$o1&t%P~FOdg@GMb?y;|)cPcI;p;%Ds1CPcqEm(5V|eY8Cqo<(w0dorY3HoDp$#Q;ybKpbi8iH1O3Pm?hu|96`rXV}fKt;W735?0xLqj8f%WN<_w=5-A2N`B#VxZ*Dxo`ovJtM~H;<dZ3e=P?72r!+1OtoP}N|Dl&E9+bg3=E^`u@{T+!O{-DKbLxzc{RYvFVQ!Fu6eBtWy@@lg_z9bTIS|_Z390$6a#dIHe#}Emcf|kz+5r;G9tAr%;Cj;4>ussW@DrG^#|23%k32sRCsXQZ%shKi0g%y`#O4g^O_{jwQ;0W<dToT_+!8K1^&dvcsQZ{OY^Y9)-m3Bt{W)tFCW;5fs&>tDsJB2H&D7Q8v4yROo%)60NZFU-S$mE>4D<<+tr97p_I2}3Xu&CmQW8#_8YFhNFQ%f#xc`>DWKL=W0-kjR>p{TDirxH(u#F-P#_^(MCGvnYWtl8ZaVR^#ELPVwy8aeOOCa2ghWq4Zdy1#z)Viq}1Oq_Y9rnVF}o>VMCqerStsiF^~C_|$oHbv9e6pMG}Y+8PW%OOulVJZHrj<TtsW2jd8kfv>kT$@TNL$lh;K*Q)XK5QTvW(+g86ScA8<|&m?Yaf?f9`~F`h|CeD5)oa*MMV@N{)&E2l;onCtgbRRp5{A=t+Oa|35g;(<w*1h&s`L(XJx64bvdJk>pkO1i!J?mg4HsM7pdhT^?2%?WOdNUTo)PSseKrAiiV}u$!fGthQ@l%nRcX>&a7-MrfW4AY|VH2Q;Yg)t&h5L6f+eXD)}=^N6|Ive{6(WbsCApD8%;X(nedHIhv#6iU<*X`34rG?xGSU`h_QTyoVD5uT!NjjpCQdWx{x3dM6Z0>@KG+(Bo!BjYP}i8Wvfz;>Oz4#6rq0m5QnvJx?^AdaWZL(PoYxHqlQvj<&^DFQa(k7?adRRSpluG)6kBF2i~?G4`~@*ZIG<YeYj4#hyrFQmTxJj$6dnUzS(!t;|A7v3ZFli_mS76p>&|i6f_xmr{vgjD=E`CmMz3*Gm2v232H5pG1O8bxo^}*J3_(_;M+cRG(O@yhTMjOqFTGBpbz~p~%S>$+S+L)-5`b|7&!m#lz5tBf`FVGUhXEwL`YZ1rs(z@*wg{L{_flC^woLroYC$Dn-@dP-gDPM13ADImKaQ8$U%4>OSmbFHS~+CEg+&@rcgM7_W=?KPIYVgoL}tRQ9T{6)sunLw2YxPh!5wWu`^bN@|{Ba<Md$|1P6l#8CVpQ3#pbs+e_Q$B1MqsEURg$&(>zi>Yx$*r^DPrKhbNRm5<rt0A@(LHG0$XQqtLYTS*>LN2wP<;?n1%p&t}%IfP<FNv8|m5IX*(o5@Ev$D=Hi&>~N?2WCx8&Ck_WdRTp3B%z?kp!(t<NySO%@RoqMdOedhf-t@Is*-WAp#PS%#a2EK>)gz*b7gl0|pi|tUUL$Gy&V?8OC<D*n0oc46R_78u=&}I1Y*4+<>LHRi-x4=uEaBa{s!z0+%&TYh{``hkHeu_(KqyDMJ%Z9mEve?6t1^DwSB&3N`GR4dn5AP=w%XLz*#yl~$ymho(oz7#KueVLnP-%Y&e-%#s<)Q>*5IZ{-1)thk|=&}EzD@2e}j(F_a40EyA#aeGtm>{RC5je*p3S<Xa=?xrzy=~+XWKPtnhs0TNDo@muIkL0?WqREY_VyQSzysouhWay}VF>>2%L+{>lo#9{(yp!$nc?qr4^%`TOj+K-jghIFjPEu24UI3QA+1Ksjl{wp&D~L4QL7N&^77{>t0oUwEQm~{ru2!;vke!IIHoe;oJam4MOHU_TW65wq0i&P>sfUK5GB4pv)cKl=9S=5_?k?R^U3xx#n^3h6daqYDEfACrzsn+=<+DR?QHd6jf&zBrgd6NCtXn4E5CKX!S%tr#K$!kr?&j2!AHri*E@vXWSV<bGT7x+droPHpWL@!xYu9WMzSGodBT|)_Om7x0_zP<);>SY2?nizAJ4+NVT61Tqll5|XE;Gona>^u&+Ui9l{YOc~%|LRH1|uOT*47v!oI1VRyWw7alikW7c)=+q!g`kZ{AKo)jxKKLG#)FyjNJBJt7hR=^I=5WdCPyvn~ala)r+h%mLbc77PW9U@6OxpLuu9fj6O03t7|YQcfOupPAmHZuq2CuwAPK$0RUt@3FRl#qZ@Wn$nOYOlEf0l%vPKBSc=ABdE#2bwTbp)3e8V#Rb_S)+mvP$F*R%!Dl33vUX%AKeZL2fP)guBL^^eE7deRudg5b7Ig&mF2p|^{Jmj4qWGVoM9&oy2wv$+MIG%W_Qs+jJhbxc7B`|H}mGfT~%-}`)-|CiN#X<JhhNs${+GWZ1*asnMn*b@m6lz0jRny@@oAgoL@BC#BBme-i<A;C;-;ME&t{*<56TCl7>O<NK#N&k>3xXLCQ?(+?N;MatA6e`9kNm!b_zC5@qn?dw=87>p-|jgwZsWO1w%OKFPDrrevY8MaeN^7-(m9}?&uzRzJ3EgcS@hp$BUjvScsnK}*(d3o*PBCoZ|VxXj4=zcV&49;h2kA*uBJ|+G<oh1E+kCqL&K!`@8Ye@_1%^v8g9>t123XXYf3o!_iuGbTi<3=#Owu%doZNUR;BnFYV~MWQrmWW=)f)g^Ny-`@iGMM4%t}h&0n$%Np#4~V0(Oy|EKxBAWHzkc&QDwjn4b|?w~6y%bUAnsXS%_gdIdg@NwqOJ+*#RVV@dc+l691A6{NJy@C)Xfb;Z`hIbGJq$R6K1jdoErk%iBq;8e`mDx*v|18$qKW41;TCWE7bE22F3O_~s9Zw(h<SKJ<LcMVrcbzbaI$-Z#m2Mt6pV7hosbxvj9n{Y8WgA{b`Fq(dQTxjdZeN(rQ+H^kQCHxTHfRjaZ!A89n{xon(LeH4k#!H|08`x2SdF-Olj0jnqGAGE?@#zRir@XvaJx@bkOXoBuGG0s(b!9q6Aiz!s}T=0@V7&ShAB*~Ro1Jf<<P6<BMT;2e$D!5bXZK+{vIgOs6V6OpCv8coueN={4`z01erKv*t5b~9|hu{{J#S$;ieUa&y*cyIV<UhP4%42Vf=WH2*FX7{Pl_~#s1gIeF%GwzbT_-<&IELz#nrXN&QU?E>@0AwaG<`T$6B=g^*X&G{N^_F1n0`+iV~jRs5>EIu9axOA0=G3fPl2R%c3ok@UA9lv}J=H(*jqB+9fzfZ-AllO{a7)7D01-|wae6!8nkDUm9BDOqwepnx%e|JU7cRkngtfTKS*B!D4k&W)K2-AvPYD<<eQ!IbR(Hw$Zl^Cp1CRmlIO$d01i$m}qD%&5excDoCp@4r|!|LT>mJcWJlzfk^U)?zCIhtCpwryKy;FZ}fLf(%c0QpR8Dl_QDk>U!(-XNkkxvH$_bE10UOJ7;;KD_LE4p^{q>U|z!B(3~9Vzl034!TgblF5Q_{11W6)m~n<n3~xWPjt4MM4P+ZU2)5yXBJ1yZ>oV})1%vBS2atHT^hW||X;T)*W2lgd-U~HcKQ<lov=y@0R5y!r@50oYF?@z%DE;=MWLqyoRe>XZxNq<j^arPP<PQQ0&=x1NdgjUgz9xvKO*`WgCL<7Dwm6x=jyY`@EWoT1_6&fvRtvNau1xwpXev|vR-2^rw*A)*2P9r&pJ{C<Q-*#SCNUgXfo!MXI$cmsp2m*O`wrpT;EBet`$FwA#4by&P@`fs0rt12<|yV`S;tVyLX^?PokluIUmxTr5(U7=D2G!`ftah%HOy7Ra0q1u`4r1D#?q|?CBTz&a<)EZVHlP3)X_(^isA1_mj#HeD}pUG$xL>4VNfXtDEGC<%`5IrUpkk2LqfdSWi$~WiYr8#<le~_PI=grC$NRH$i{;|G1GcdIG0(+g9!YTHU-y%A=D_{B7DKjCc`a)*sisEp@diz>JXS4GM?JPI33Lv0>~~tdo73FfXnp6BZ$w~yWcA0T=6#LE6j4<)q6UnykAjLV7ToUM>zv!QjS<YO)cN8iediuRQ0j|fa!TkJ0*NLt+VEi-8UPuM$@;)T%zsDGBr(RWtEJ;5O(&;G8@4k@-xd@rRfki40sB|&#n>G7+Z33SyvlDw}S$I9+C4-VEm}4cq(r?Z53UNaK1eCSux)u$=pr0XkD$7!_4A87G3}d*%zl<n1!R+S&?xM-Dfeb(1r=rYb;as0JqF+9<E0s7PoSRKjLJ@F93w8B!@oV&^fy<wvjx{M*uHIW(R1^mmxzt<6tVqd=h77l-&$c^p-&8frx|_@BSCJ#9wHyp8)fpwF(K1#)p5&J*O6r+8C7jo55AdD%3o4cHW@_sIROev$)?X%dDK!b%%2~xeluA?$iu##k&}1YWzWW&eqlIt~81_O|$|r*VY{3;{SJa2gifA7wH_B7e+WB&gf6DYwTc-IU-Z)1nfDpQd01YE*mLJXNFcjlLo%vOT>$Ho5Sd0Wr;d+^*&E5O?AwChOS3Kd4LBb%+Z7u;5s{1=9Wl@V@2F37@g_6xdJ|ZhE|>uQ?auiy>dz8;pUjwaOFJzIn}`i%~g2bDksWdQJ_8%!0pnR%*igICUvpco41e|V^p1Hd$5lIyh@iHk9oi~R|sqX`B2^yQDdj83bj)tQ?ha#X@-yq)pM*81em~j6qeVFs>Vhxa@usK4ZnVdV0%&@VbiupqM9>!h?_XHXG7n(Z!d#>0xv3q<Gxkoc5eZ)MlPk3(eY=3xlT`JX@>YHXE7+f61O0rWAsDcfxjpA{oU!pgAAT!&hZ#44wX;hwjY%%IH4Wv(yko|Scuk*%hlnA^In*X!{9G4Y|eKVMQK`ctFuIK%lBq-pZ8Wm*SQBxfGo(rtwqDZX*H=k-kZxSZkOId>HLvXB>qJ*B8`-4lC5#3{|q8r=CTi<?w6jcW+1-%j}?W0d$thaq9|7VTA;6Sn-^90nOOJx;m56@&{jSgmh?;88{raev$(;klzy&7t#<eAr~jp7^|gz~nMTb>5OFaFO^wx)IDbR6x}k#T7R&sV3g5fqD0awF5&nGN5Wi~UEPC*1yex@}zCU}9pT){g)!9e1s6{8R42~qR5d+AZXV1=a^O6=(Zf9Z^oyP<#Bu~~sbD>LkV)i#T?kCRKE1k${hS{UnYr!?dh}7)NIkV<b7X5}lkCEY(FR&FzfZiAUcB8RxDW5Ohk}OUnU^7XmQse4qn#5p2JDECODQfH@OmtBnF(gbk&22De7QJgpcs@$zCfAH9&kGxKYAUVVe}B3=0ox~B!_^lIF$fY;6TVnxSPAU@5;NrFIus3Icf;wKA1?Qn4ebxaGQ9gdP)ORdynNH-J&bysaA8OD+0=3-)NV%(xgMc>rx`Z_x2zkt{BVS{vvY70sxShf3-Ui>5;r&%>)Q!YpO~DgN|f7*m-9)K<f4*LvQ1DArvB1D;50ocK~@66r7<vSlKJr9?qy(yZmz6}*Amlu36B{crJ|Aa6<aAqud8%ybOa*HgifS3&BHL$HQW2jy&MN;5mG6k$FOe-gC#uH_D2AuVdT@GM?cpK3L=^e3u1KdY76N<Qn4jFcIedE>o?D={agJ;f=b=+i$k1Qq!Sq-u&&Y1T(IC9N$#L>Yw@g;77IN2qP1@LD$1ka2akbx1>lyG-1_jRyl%>%hAyYE%CqiIb<geXA60pWvQ0Jh8ezCV>-ePAB%{f4EMTGW?9~R`7uUp&L?D<5py4wjNU<0|%xY&1TcP)X2B=42Q0td&Kcj~%fzHFsz(+hbRq9MlDWqM{PpZ*sfayyMPT_3|AX6n*Dxe~2YkA~Fbrf<4Du&kG&JKPsVl(mm6MMgDCW2HMdh)PRLc(d(#MnK9{ZQvrfcc!lQ&(zM1`*&1`P%_OzC~NQBe<y{wZEE1WrKq6Vk&i`E<z?rDJbQ=4!QKBUO3t-+|Bx^YKp|#etG#!w4499HEn-$dbFOreR0*-G>!lZBm&XiSx@NIIupiyk>@@DLd4?snvctO>de^%pX~N$*+f8FVMk%UOXU7*$`X9!1PZZ#jFH3q^qo8W{_}Y!!|?ntm;Ku?#itNAuuXNd3)gFHh|h2RA8)aBpx5&AG7j@6`F%u6O~CY0LK4cCoY$Pkc_{1O=mTp0Vn(tS`~70xagQLs0kt7|9ruFLwR#PFhkd|;B>zGaPBp!16W92(TA;dlBS$mq&Zg1gr~JNY=K@vmAMG0HFqR>dAAz(=8omwje)?DpOJEn>fFChX)LiYyymZ~Ti?Xy5AH?vUdpGgJmV$Og+@026z6uw(D^<C}{XOx)w3VugZ}oS0puXVH=Y32jE#$Nwzn!J*TmFzVH;YWsev<po7fgH{Uc42*t_SBo0{D^#3CO?=h7}&(b5!69%ZAIQ;tIfjDWh>d(5qSB?dcEA0RldfV+6P>#id!!RBrmNf@j^k?7_ejGWP&>#tY!A5~mCV>XHL(ikZdD#z>=bN+bdasf~VtF0hIhO)vtH-w6Y-tQ14wKB(WbJd6bnV~=N(_FJ^c-7C%@&{H+6?xr<MQ3<LxKoFwu&BQ383;1Y&rEKdddvx{qHhY@M0%Ls0CTb7{K>MgFrl7-o7im=O2qvE@Bl{WNV*EdkByg4h#1w!>P!JgS<siAIuqH5_NtoL>;cdJLF3!jIMgq@zYuPRzKperUZfAkIRsdH?3Pdo{)9WRAjBwT8Ov<QVz&{|GYsNsBy4~kHCE<4ClI8m8nr1%&urhW<z~*iNwq89}4G=&x-J2>5Kn@73%oRv&AI)i{V9I}D0@$<I-+CG+#s7G6g0S*JS{&0eFT(-e*mF>!JkoH~^l0uK7A=QC%Md}<tD7$5V)aY{3O1#tp5hOG$iVInRj$aMt^I&A{$p<E-gy9r0I5hU?IoFafFuu)P#pOW<DvT#Oi>w?-9#&VLoCbr|K^)_)?2+hjSLh%`%kz(^!lCJmY5E<*Z#q{Nfk~N($OoGBf@uO#I;%22TPqv4D0>%f%+ePTI#qm=^&i8PJc$Rb<!c-_;<G#!V>9YEP*JeuD_FWHH$syQQg@ju5gut&GGQ#(&5cMY|v=~>+AJV2QD6JNNyA7@br2qJl;xn*}YhJFM6@f4|V-e?&nVlg<4!*QI%90dr8|c&+n2^1}I+%38fS<a{EePq!Acjy;wapoQdq*ecN9``nf$CW>y#WOKNS~valO8)sb+_b+;BipzGa+KbCv|PMBDBcDrcUe_>q~hTpM4aLYevf>z`Y77Upo5DV=sQnFG=MjL8rxO+j1GSjW#1u4kte2W;C?pM)J?O6b&oe7xX`XehMT^WSpnZxrZ>BU8G9dS|^s!3@zhM=I3$c=$e3AxXN9)t_o1T27DwAUCtYi9_5G>MR>#Dor-V5q@)?Z2BRZ9%o^gL?sh=d#1c&>&kKD)exu#0^DTjq(%wv2^^<$KrcrLtiAO^{(~qG6}-sAr87!NsLzfB!4#L`>@Vk^G09wJRfs&C4vU=wpMZZcQQ`M(ir%A%(R~Ooj8Si9Z<_AjoMlAAv)#j;sF>w(!%nx?5s}E88kj1RLuv~W9bduBQcPC3(9rqx?d;`VxdoPyx=)f_=+2teGxWx>D?zS0S`stgn&CsC6ZL5e>6kOaY%pJ>_|WRxTV<CDKPdk@EbAr+8gw0sJ;cU?P0gsMCFRs7+@HjEI<u^jrEtoV#E*1_I+ffWN?610Xn&`*LG@VAMOXYWUA4A$C^N0;9My0y9;0X6Sh)OI3HY7F!sZS%`Oky>b#q=YCSvs75n?Yjeyome&2>v_w`*=w6suexx8?=Q~N_-TDf>i0!b(zU~-Spl)-9ngb|GU|H_F0W^9omg2um>#hB9-ZvL6am4%Y!0rZ(aKxv@ChtijjMSRqhs6qyW*7X6~j>ZTo^quyspDH%e^EtgPXDTK#>5#?E0ao?Hy|L3MdE`Z?E~To)VTK%DA-Qq_YO>6NQn4idYPIc@z!=H-{$tB^AS80SCtin^(3NG;3-1QQ-j+o+C2-E9RP!@j#>T7^_<9+MBR%irARDqo>A#1V0uW_18oCap)lR0eAvG*qPAOH(f((B-SV6#;xg<&uGdA!Rx7mE5<5!j&uKv6oiXZ$D4E{~|(w?M<UnzZZq~=z1eOh!&nna&MQsz;Y@!HRv)Zc}Y&Hhf=9xP)EV_q+`P)6&0PcNf*nMugGi?D66nWtOw%7y=ti2X;pbB^?xJY~vZFje+HvT<bQTp#Nj)%3%Y1R#!`|JBNww_e8rEA(g>*_4M?YN}FoJf}+97wCcvlinLvwEUw71G`ruqB2MlY`EnX(RvS#$bb-sHf<=W2UY*ZtTH=1l4y8}M~tq`k<Y~Cd=QymsS}bNaO>g6qi8(YfHO$PY8y0<ie<0sB((G~XKa62aMwANTAMfIL4VC8&WHPicF}dNyS_=|h?ZgDa1u}a>yImmFSN*r4_neFd4G}z7<HCFBtYG~5MSZTqmMj$jsD%=4v+I~NNDMBRD$c_?OFkw$Z#tjV2aKaGEbJKIb1RGe(<h|QI;G3v&k`Spu%FyKT~Wq7m!!IY5Bi)O~hS9b@F$|CtxTr0Zw}7OOqtYs<EaJ9hV^yHj`SBM+MR>ui)swQq3K&-jESF4{8QK-v(z`dW7S$FU}?6ja}9SceJb$IG(N=AT-8sg^$01zL23yLs?!e95?_+ylra$YXEHkJm(?p!xYQg=Z`9)63OZ3nN2+SAWl4wDGCh_u^J)~(d~qEY)UwqC9P$&felmf4%T=MlgCGIj9U?^30gT7Gk%mgrlg9s;Hs8hMz(3x%ot^5COFXxN99RK@!^IbRqoi_nqdihuY6F_j_5U~Mr_ii>gts6a3R-ZqW>0C&v~>p<Z)JwDMA%gvsm<>%vxd|C7hI4^zY9*F<|N8nyNNBmDLV1r~Tn6E3utM2XR@VJ7lJriD%iwDP_}MldX^K^f^?KPmTWPq(m2zhzvAb$v9InOGi^N(S-~JjeeLasl;lLiG>`M#hhppBcxPEHpaC7?S-a3NkN)FcO;}<MChozOf}u2VVM?1WH@`byTo4e5ND^blpmcAz1GsD(po0W31h(FrY5RL(C|=mn6j|sj-_OzMqQ1H88rd?<>aZ6d|Ikiot2G*BBUm%sI1d{;l@k|DO9-~H7&)ULlU!`d&P%+sMj<Xx$9i{)HqQ}$66y~ilWvjSm<V$NZqn6o+phkeUl<rZH8v|Dv>+F5GofnWJ<f3I3?2&1-<E4!IE3g>SG`Qg4U>_61_fxa{>ZUhDfCtr6&i{ph(JM7=#Eh1S*5bh=>FdNFX92NkKu94(1BxY8jIAFx>wVI(Y)t17z?f-iJOl)jgfTv{<$Vg{bSGV;tmCP87=;P7ROt+g?Bc1-6vV%chl?xQ(X4-M0hr{Lb*U$iD)pt{SAS2py(C!eI^?NAZhbry$EJ2lnfFQ`0n>aDhAY=dS<1lQZT;2ptP<UNc|v=jv9&otm66on$>{v+_BjiVC?3X83>|#oeY>-G&gg`f026P=-M-3lVi3bcTVmXxaUrkAS^=r`~7*5b!&TOwv|;gZn0*YN!R2z=#xT4e1bDsVrhXq-z^6jUnuz4P^b&LYw(%{%{%nU*gA=6O0y<F1RhFZJzSE$-BuWlebNjU^VJAH(qBwfa2jzcWC=+6r(v&O{+;T2T`{U9on$-Ftc6pO_(DCU*xiEC;2|(u(NLmqK$R%ino}f@tXAo1yKGOH-Ap#9AvRlfcoP7g9pVdy3$6J7XYf5-u11-4+C;*@fV8vNQq&MYYBG?ptMBHb+CCn2q1H(ol<f>3O~f&-SwRgU+m;}aOxR)()js2;EEjZ4`&4gfHn`d()?sa|8pt%G5fN5p3Kh;=*1|*>k0!k#^y4}XdFy`dE><dYC_2oaWVMYs&%CpgBppL%#G^;l~J#MJyY)vx1S93pt+UI@DVh2Q}_L<tdGdup29p(&rAQVfpY@Bq&rS*D|5*ZQF<F60o>&nYy~x`rw7++e!9rI*j(_=EVMyh4lCqwfUQiHbgK&`oM7}90l;|{C5b4Wxfc-DjMfg!U0}nkClTJOcgYwa;7ohPu;SM)lSm}OQC0AMeP{0K6YbZk-3b5?p=FytT_>5=Ajyz3t$-Kd5U(7G%U~#p=VmY0|0|RL-W;%}ytxoL{S8n*17TogNTbz^e}KXS)C?)C6i|W^JFxvNe!Ye>W*7;VK@FuO5TI{>Lox|&8gd4nttK)qsfEW0w+LWZyuSm!>-CfS%?A;%;O%@kQ#V%GAf3e13DtlDH2v;gaO>3fnT$fL4Y6gkxUR!u`SNFCi@6Y!oy<nJ^_8m%@=Xi(@R3Jc1TzvZ{Og1|#CZ!~lha`4$D~+0^(^c=UQ9)iS>=$u$2!8M*EzFAdI#_O)C*4aEAnc{En5hX-tnxwCaeKh&Ab-8a;Zk#Ps)A7Db~|seal$*ut%ow*Q1VP(>-00NmL*794)j|tYr=0Gz}6qgq+OetpliW69f4Wp!30?tBq?WDh=|4+#8|0VP#n6gG)nMQIw6ZfGn*bnV(tmW`3|;i}i>=Hn53eXfeH)s%98IgQ~5I%ZI%*Jyl$HFglKra)2jJJ~ywIlJyj##b_SPNqC9-W7#Ff0@*bRA%qhXlnRBp!+3~C7tnd>kv9@A8p%s#A~#W2KKdm@O!rV3{zQCcc$&|&vUdfS(|p6`%%ePh)WMqG0zi$mUW`Gfm8?G&C+Uklx4>f&5X>@F08~v{;WW;J`H=prZAxvgcW~Ch?t4_i22Ga1i#1<&rpBDZsYf}i1d_&B8!PFmEOxgFO`O6T|7h;R$p|wYSj$>&RAtoW6!Hv823)fTlRHfi)#~;;Z|sBxtg^}CY6XE~5b1ECZ1j?~Ji~+!ca5>+ewT?+%!hYcz(b>NzVd}}_+mi<QYUBmW?2jBsXCT%%}6r8CI7`7F|Q*4eft$Vb1G>o7#da)3s<2x*%%<w%{<)AgMfz1ndX$VO{t0t*|`}p)vJAYB<`$209M&hAn+PDcmYUWtJem*GeA<-kpjt;B|8m!s0-z=I0UjP0Yv~x073wx<Z`h;WltD8LufZ8v#3L&A~j+Xl7`4olpZD7$+=Ocbc@Tt>9kGJY9s6D*IMiMWZKUDT<5I+_en3;mpZq%Un}hmoI*<5Xf2ec;TQzoY{H35fp&>BurcH(8%J*|RdsXapJsd$t=_lP`uAnF+};8rIwlNJ@;zk_am*7Ll1~PD&)fOw>D@<u-aB0{eOs@0A$Xaa-sVdGE7MvlGrd1)wP5(qmYLsqPUi+gI=l1!c5A)!1``#EGyy(&x&S2VauZSbjbVc*RIU#Jl0>?1tM?IkpyJyUBh&6OPP$MyX`vR19kAnh+6$B~0D%A?Y^;_C7+fTTKqj(ja>K|CIF3M^7h<`R)5Uo+Gnw|icCy<Jt9Jo{)~J%jj3g;46dD8K7=%Gl5(GJngNX6iJ#vUN2~#A)LW&V+2q8p7L_`7+5ebqcNudLFGUXX8%TX*#TH2iE%U6Ti+EcSIJw5c~Vm_rb2W=@kqZTf_oy1S58a?c|?u>PXbc^JuoalJuaHykUa#_9Or`_<j-4Izh`J@EdaM$p3!(8O#cW0n?*#x{jr|9gq2u&*L@CRoAwZ+(j12!SCLq3S_lNvsDSep3Lc<|<m|BT2NiAiaL9d@_0C~+f+iV)G4h|q(UqjHsag(;!v`k;ge-y8Hcn&@XhB-)qkg+|i@{!lc(8;zbO7|jHtAp7<Lb)!#LVcgG`f0zE*Yi;|Sf!|0M602+mRQnW3@s(AaBjJ}0yo*!ehhjBEqrJzU?^*JjSF8ZZ^6JA*+4n`nboTNnII8-Jz|1abY6QEHe09-&-mdAZ>Gq!gnYCRe2^KtCf6gKOhPD?$$X+@2Xa!uP4MO-a$tjHjkHI3i;*9BmFx>KvDb&pnTkQ2_U@6EwZLhSzNn<fqaM#v|@5pL0isF_Y4-|2vUIc^R?ke5d<z9;?x-*mw*gbNG*BAnjhiAv$L2hM?DO^<Cz>NXUhn>(O;t`tiz(%wEN#c-v$Zs#+6Ipm0CxiEhHY|09GyLEuHA}Elc)!Eg19{3R^Ioi&?gek_8~B{-Pv<W%iTq<BukLkOh;az*IAp_17>R{d8lw2FL%5nDYdIi?;y203|7ZXs@NVy)Amk$0j~VL}n&5VzP6Cxrq*NiLs=LLzr{OF?1@LX1OQcQPSx*_S#@p$5<i^5Fb8A3e=NX|LjFge{Z)=+2cCTbFbrzX8<xU^kknkaFSTvx)B(+b&8}vPHdWoN+$FRHIpn^SF|9(F?=ee^2go2om?BF;Wd*k-2kf$ubRP%_LZQC`y;zSQUWm%3pTpHq#><+)zHQOB%!4k4OR@BCj?EFNfGp}x>+~=Hn4$0GC^;NPu86AqU?KIhT^JSYE?DAe9{r^K-*{qQ$i%%#pYpdKuIU20?aW-sDt&JqPPx!KUK*-vysXDHcO9s2d%WIdL8AK&JH`kF4)AdA2nz2ZS(M(xKCM3@$!XP+0a+GAi*E3-eAh!Z)(`J0_hBZKF%!%-Aidp^I1f+DpmK76uE^>MZ=3#>MHEuA14cXnz6b)APk);|u_7Yo=;a<yj<iu|9L9iE%Vyk^R_EFIriq42ttk+?X53omBw|^IUF|PL$$JSZ`{K>04{u|T|8X~d=-TsL{QXks`W3^bwJOmc`v>m2HmXv9;P9h8byY>spd;{S7G-CAtVZ;Eu6X}JLVr%K8Dl;<*>Li$XD)0QlEX}em*XA_T{<Oe3qltFe73g*{q(j8o&-EBMXM8s@8ji_Z=THRpxfIvNDKOg-!vgo=Ywj0b-fLbA3i^rf<wY!}2aJ-JS7bLh^rV)-XhC+gOc5<}2nDt*%UMxZ>#+J_f4g93TWp@=o^J|fXL%lv717|vL9x6#C}bnPeCE&-q-%Fr#&3#*DgLAy`MrKBT-ykecvY7n#|KVR2Boqc8h!z8#m(>5OKe1vCzaJbZtIDFRTnu~vor+}V@c;!@T%0j&VEf$9;cA@#u64=K1(APImZH_ZIKf<>E<yIXPapv&Xh59N&&YvcQFTaa24|PIlI5q!Hl29Bq_GmJDn6u*gtX3voUqSdmp{ZXQ10$$Z^ZfMRF?$g@OJ1({VReosEraPaXV8CB5R=YMj{UJ<S30NuEfPi3Cz0`YAhtL~hIukx5}72KqV4ZKW+(lWkGo9%Yy#meP<bCyTl+z(m9CzB1s6M{RhepF4%@?zr0o$JwnKQ`IVCu@4xy=@%rK*j3dBS+pPmoU5R=w3tyFN0wM<;bq4_09(yyBJ%FY?45?>t=-L<TR_oNLomB|98gf<B+0fyf+}WUmOjYt;wC;~wi*ez8Bg6us2#O=rhb?~GAS<~{lZ9V30sB5N^JKV2Wb<YxNy5gzQdrPLEf&ejI@BgKK;Gp06*ArR1oao)G<&JDcJJ)dn0=<6D;GNKlf%kGu?J!oTA#MWWhR)+LB<nh1(5jye@h?r=toicqA;ib6cc=h}4A?Qi!<ULb4!}D)Kp7OM@%mo)wlgGM|NVn`1@EI})x_o9T=t8|uKS-3PatKCoAJ@{RB+H5ANz9$qE?g>8O2+gGlEE$%=nJn%uF&Lgocsm9W=51M?@AeGm9#kWu>Z*?{75y9SV%cY9Rc!N1FAt-`nl%lLI5}AqP`E%U6rPxv2V(BW+!QUQ{|KTZJV2f3C3+oMD#A5yKc3)w~@ScMb=0h<nD&v?czPtEJv^5Ja)$AycY!=P{rW2Hd0H!UDAmCazKqa+8_MrgbykN&!nMEv{MDBOHb*q#ZV{C*GUWfpR0Du4m^IIoRxV8${O00Srocpp}&htF=MLXdf)ZBS~JMEdGmZM1|D1HU0iJC5xQ|l%*H7V+vG(}ODscBUvlaeIrRjX20p{{b70Znany3OU8t`e4}9Ilq8Z@u@%*gDN*NKzL%U8?%WU9PitR$b(ddfAnMy7?9mw!k9+;O};s6(o&KPe!BP)wFEGe8Kk^;(a^%Jhb#gFch_V@Acm@gu)=PE5}L$0Pd&EsX}_qkmhIWHV;TU>7<)hnf5p1tATKkO=mKlCUpj%K79Q(kuDP1xCkWjUQ-aH+c+;pZy|twy3v5lgg!g17Kg<uw{5WPro)Le8x9xJY|4b@cGlsP>FFX8ZFxwuI{&T|hON1j-kkSZ)-em-)oKM^?7x5St$8(ze(}!sz8!#)eKuUdM$f-=X+doeze3Dg_=NAx?}22`fmh%vjY92h%{$;+pXgy6hW5;%hwpg7JmwJp1OCAegQFP!_v2%6a7m+j`48W{SA6e#OZ89uZIfgWi`a@+^Yrzc!*|dFno_Iesw54Hq`?yHy_UPHYC-Qd_}az*<z)tV(Hk$mKZ+RNe@)wmo3#wkFdK@Dtyk`DKG9a}jrctm-vd7kJ-2#$^!V1@NjqjmS^iAQw1F7#!&8lkM$aSW{v8~24NvMel?61K9!KjLcm+i#!)!U6?I%|63%`oWpf?(}g{`O~D|<$gf*R=)F%TRelLurXaU>XJXl(BRLtzqva1sw=I*vqm%pl{4AtNLrA|jF`NrnSM50QzaJVP-yI7DFnWoT#4?jPz=8N6=N=F!kUVFF}2xTmpSYGS{Rs10y-@I+@xT69XwDX9iz&upU{41TUb+pX8?_^F+S2~fqB&E=R8)%^I>MW1c@Jf>KT3VzOtQ+P<&BYxC>x5o;&S3!y1KQV=X>dnA4dH+VMa;>M4xuWE2RTL-UnDYv&Dpn&42Yg4y-RAC7=oWk`C#(G&aI@ayE2Lw5dRB3XI{ss$^U#TV2LqsVxq6?HkWHs{-6R!ml_3{~oC?+QLn22iVUR|T?yxLuh%5bSZZ!vB24uJek1|2i%9GKpc^_v8ohTa1eZZ^CTu_;ssz4~tT8SA2k+T#ca*lMi)?LswmQGCh;RNU^FsX(Xvh9izp_}x`*>^Yk1jyUIMai0BFvoR$4;=4z`CFXJAQ=RZdLQeBs(;GSTd4oNwTVJ!djk?RWP<|8WRh%gK6W-TfUTFW9-@E`AUqwT_<PzBd*I}igHXC=%rHhc&b>z}+ema1_;gT(0Tg@iJ&9`rUnXuZ@G+=|A_HZXqr#6KIM5lSf+`{sO0(<KAa)X+-4&FsTn(eU2Qk0Mz8{G4G(L?s(fg|_J0aAd@gW{w;5hOjE28)5;7AFbYh^Gn6l0t12ct(C3kqKnJt>?q)fx<pVdUDDn(>nKX7y6<R6zvaCHF&Nd*2dXU@<Y`UlB8>$UZ!IK?=I0Y)Cy=ZN~v)6gXAgMOEpAOqYIpI#-Bs-#7r>!XLEHQOQZ^<*FrQ-aH@yN(-X~04<6Shz@JgYARk4Jvs$!;E?sGptU#3eLp`08a~h!>d_U@oy3VN@?{mm<xyky9o2koGuNe$6ILu2Nlb)={Uw<JMAv{iEtB22yoXJZYcnJpH?~}Dih5dtY2%z7iMji=e6EUOB-4FS-uH7C4oTc0cfpUyhocz8c<0L@9MZ%+($SXud^|XS1Zk&Z*A!Z917bEjnp{~wZ5L5yYp?i{8Lh^Tum_E=9O~H@oJ_GBzhxD2(XD19T+}=+CgU(6f#*giY$B<q>=4+_*b_<sNssxlM9Ms)ma!+nbPn$VkCc!|LJB{Hq7g-9$#%0Kx6#4`{iM%2#m7L>sf#%|XLdX+ZFDna=n`a}<^faly-t*b_;#lJ?&^n-cmG6*!G6whUg5{CcgynWv`Y(+T1pW1B0G>RNtc=)8m2=0)(NQAk^e_O6$=NLhx5dV5o>ApwiA&vlE6h2DVe<{trxT+ghO*wlSL47+8NZfxJ$h(d<F9xBAoaamS-%s42v16-XK0I94x(2qjb`glqgCATmJW29h+JT&kpDx!do+3cBT(-eQZRWn-3c_O>Q%^;h0VH`vH~Uyt~*pATlpT>|54b4H~--!#8>97v``cAvRdjX&8~!$LGNDvQwvR>!o$7J_7y$ijoY%!nlRS<E)N9z>tA#O*@q(ar_gOW5U+Rqz8%~<yk|{^uMf)60Zpe`lvA(%!K1tON~i>D&&812RZob(Qsm|E?Y3kFR~n>F~6yTP^&POJ#f_}HXuWv$w3F(Vn>9bRVS8h?FE#XG|X+lC{mIIqvL-w&;_$6jwuV#6vi>@4|2?km}Ag5QancD0a-8|T4N+vyc$!52HG0iP(Y5^TQ|K%S^%*XYNKjCxEl!*qa_xs3KHp*VWM;yXn5T`jiRxl&)(&p;>>h9&v|r30rFN|u|35SSoET-JaPpB4ObVRayG1nGlXm&v1Yb_K`?^;+KP(>$_yB}3c$&J$&P2euG&=4x%RmDjP;RN5{PkdK1=Q!MlgY_h=yCS0#rO2s9R-X*~T-ZP%ggTXB^3Dm@Lye*d^xqigmE)6WT9OFfAEx-Jcj6h2#RcG>s;{=a#|OOfWwhe5o;6%BW>MKxZ1VQp)vN{9B+U<Evalq^JfaD~C!&35q)^%436!suZYjqk&fZ9?h>{1yM%VS=-Jp`zM3F^-vx{HwNH=7ECKfW_WV;B8^9cseCdhz;)7$=)M?$Pl_MzBpl^shb`GK3O?xl<<fSmr633e(wYh?N-8gWZRHbTJA;Zc7AIP5F1kGgTPP@;coYV~GCA67T0QI3d9UdjyZE+HU6G2bOf1ERNm;RWUCs;~7I!6HekCV%H2dE$*C=h$9hF2}Fg!BFl4gZ6%{t^}#8v@seX|fe(HKrbUOBajT@U-p<82ivFOM^bW8mmTH3mn<hF&3dTclyFMTL4(3%^%N6*}P!-Yl8n=SZ<L-#_>;xM%hc-OX}Ft#skNoSDH)iA1~{G*UXl0cn|-y^o6ujAJDu&W?=BKV*bI5g%MNqYRN0=`+epZuFASpuA8ya*C~r5+LSBh=|H;p6`_-s(`(<7m-wgbu&bk8|y$s>`*n8+LZqPrX!x~W|q1s36Ocy`pTwx#nJ3mG%{j&8M<60l!Buu4Wl+KCeu?Q^-J1Ek@D9ERjXI!t~C|;%<cc6Ek7oTSPVb;KPcu$k@wRGq;_ttP;GaMNR4oVP9Sn#LPSZjTg#)t0&QTRtKy8T2x|rli3Q>jZF)ifPq3Vh_lD6AH+S<&q$S8`Q~b=$R$&Cfu8WufW@i7e2qEr5?`6WPD7O>Sm(CXP5TQ>ZO*~=ug|NbOsWLDVvTuo6+sF$W_@Mpu!d|?)3|j{-`b#_X`oE1+5;<oec$BCK97z7p$`5g`6}1VzD#le*oK*fUaH2sJl(YgNdzWE*UA%O97+6h|k9(eP_&?|j9_7snSEZiLHcOqSpN5I9V-Z8!9z%(Np9fLL7s(@-s}a^6#qXaea<QCkwq9>h7p^3d(Q0xss%_(!zT05pj?}V!VDM)Ke1?X+XF%q8S6TJ?XEGv-Df-mscYkP)1I^c1UV~beuLF648rXi;_<qqaMMH1XEXB_UAte%#C}hq&EmTV%g@LZGA22r6mjy!wK8PkSQ~=~%+R&jTQWl9=Tl|@t)g|k!8)4*v;H(sxN{X>^=?9lfwJ@g~99%@)fEdp)y<Zs$2)e)nn2Ta4mJ$vCH~)D%-4f$F?3Zl^VZJt4ddi3HCfZ3N2!9z83W$Ws1qMd~p&Tw{BE|z+14W1&gqcRNhGn2Ujd>vuseFA7WWtJx#oK11^1}MEYk+WtR#qKM(&)n)7&CLix$Cs>Oq4=QTGuJwLJTTjn8{su1|)Ig6BRjB75ac)1wx<ut(U1f^k(Q4)rbddn#Mflyc!fdLKBPw%P}65os}@8Qwd&Ys1+cTPJu-sn7dfxFv+gewB~zgmWnaEUqkWnRp$==RAwlqvtfza!Xc^zWE*z?d@R<J2}<SHIg4ch@cW|op=7uXn8Dtmqz#eArkh!p;gBnYcS914Rx7j_CON4b_asVMMiRk+lhuN+Mf{qx@W5Z=cC8;=8?wV%Lm<w!wuqJkpW=yo-Db&_I3IB~GoO7JpMPVeBni>bc~DFPRy?i`V^saZkhi2-U09F@8&O6L8G``{nvlbQCRrWtO=)&&oolSb0}z41!s!wRM7c)~9bF+S-W>$4U0o@uMK@ya&=0+^3Ib@r&#DpN44sAT<)Z<?{m=-!06Dh#Y`fx~@2uPZ0Z}SXa9x^mB|Pvjk`>DYVh=mJPaTmxofrw9&AE2(yshp(TuM`y`dBBv0P05=T5;1OX7OR-38)B%3-pn>5xsB;Co)jk5|zEk>W4<Nihg=(c4^IOoEC$r?C;3FvE~4^1COZZd8G3xSXGOpCd<IjVR&PIxIU_ulFH{}rt78G-er$m<u7pCY7vyfurF3Uk9Bbn#VJgiAbuCkwsM5g@$B8v7lxN@wfUFAcG6W3Jep<e4~nH$2?5RP_q7|8<*}vm>ds~WB_>&4>WV1HV$e_W%NrAK*zd?3u0{6*kbDGJ!9Kv9_56d|d?u2bUl;C#-zE_^2#_x18UMAF_3*Oqb7*4(AdYE>&mT1~@`?Kwn~}w6f;3ngmPYDwi5G$oeq&vxz@MId_Hp#=4l@y==OUMgPxb@HXyULK33*lW&i)zsMG)ff@kR*157akq;O`DcS>{pX>MaR;LL*=}tcf9i4sPFl^JroybT|~30ov=UbG)N`!eIE%WHx31Lze!+Mh1<OtKDJ<^EIp{3LzMxDt!W1eEY$_ApwaC8~SH2z#2)!wkywYd@xgr1Bx%J8p!ieE972|b6A68-AGA=^fml*bj-GOn*Z#8;FT)#)K0zPdVWf^)f#~C=!xFp!6AcO7NpGEiiRI1G`@U_mdSo@V_;!Cmz>z8ucwERj~SEHu%JgM>kz=E=y2&Rf`){zJqq)hfPRm_l5P}ZJ94l2N%RJ8O-Axd=TdGa2U<s6eP?TeGD9wsbwpv%m<C13`E$cea8r=bB$o6&mcm;%vVbcim+MAqhp-eti-U4D{RaRYTitI`9?Qp&gG|W*(sy6lmR`=VF0UCDBFnO!(W1OVN)slRfheL9wl|Ow2Qai}rPSj5OYsI5vqi}F81~jhJg89um4E7OYe{do;`OD4)A^RkspuddnvJ{#%KI;UaWo^>61GgR=Bmr@I*Z1rUW(oGjJD@3Z&p*HsP`_{#f@c7d;5@;y-uP*3S<VZObOYvVW;L!5FGU2LZvyh-o-7mcwNXBHZ>?8|I<Uhg4H}_Z28pP9+}JCuzcmwe@u<`T<LbvLKO4j{WU0pfaNV#WX>lY$j$<M{sGFyq#-pBX>4);0001>kG3}Ps#XIpjiI%kCw$)F#^xQq0QX2?IJ2)vSrMs?mPkTM7fn@F7X$?YF9P5J?E!6JW~$;{*}tlDNvrDHnxJQ-<KYNuXhi5>3Od+<@2La@@&PRbK`X(;1Hq4%KxG`m^`4RU6v*NodGFzvAZG(97ToA$*}(XnW$dyjLoL%ZRSB#5Zm;fKSF-EWY*=7Wsp|NdFK_NUy`XaL-&RM|_99tuScip%Wng`V1qO}1>vk<$gEz2-iiM_-5ozvQAD;{o6|1iDR%VyZ?$;gqo4?U%IOg>A?Ofdkb^oq`txcOt3)-r>*}PDiH<tUEn#wU<6EYPkZYuBc%6fe~UQY%O4i4G5>D)ax>~8BrI!*`XC>xv#2PH}+cuWL%%$Dk0Dd|oaSi9SLcx*h6iwoR90U&%bis5@E$}yLF;if{JIlhuj2}zyK=R+ak;225p@B?{zi~AsKX#5ecR1gtVmdOKz3x)uMA{;yr2N4b=m&&em#a0s*p2{Sln5lvfMqOtaupn&8pkWuc0(O~*RK!x+=gZ+&s-iwm;_KSy<*Id}Yrf8<H0^o|5+I%jRcsjSQh=&KB0x$#Yxx$0guF+EghU|^L_tBY(0n{*)53s0CKEbTd_eC}G%_F-=}nkh1vpq15SyS!!o3vI;#puul6dgoLaJO$m4_GDfQh_^B9T}+L8!@qb+H~vM?yz}2}BA41S|m_E<iCMQ81DL7?|xoiev;w7<(X)A$$7}fe{vEzyk+FFohF|0{tLa=s{q6DT#ua`m?e+j;vcO=tM-GCF{DKDQj}m#tImaw9KMjrkR`yjg5@z*<N$;W1!vYgLG}VXInWyg*#>*2E{dFmTOxwT`kqOt!Y~q#14c+nk*!81q?_3j}Q=xwp`4XDQ`yZt7iUNCYKmbC$neS<mB8$)$p)t6<&35F5M-0X2E0IdR^-25Gpm>-R*MY#^y4*9joKbRL7EAW8+i|M&{j$+H~EwWK5Tvb6cfzpYP3Ow_oRMuB*+qvEKDIxmLIGS<|`OwD!Qw{`t<`YHn)#YOc$(J5ezm*fFLnbK#mYqU@JC?N%}?-zj<7JNBsiV(3XcgeV~nDs;J9t{Rz8WPzd>sz;@i0pY)XDk0)MTWjZTw_65>g|!k^m9zJib!%I9yxLSt{M@x}xo^$R-RIAJ$IQA}s`qt`_chSmzDIYbZ(F$w`}4K!qdTWPV*&z<B_QMFw)xsuzN-E9|JWR3$R3w?oYs!i=~CKonSOU;%Ie?R0;;i9X$lzomThg5-GAXj4TLhQ>NGeX1s}+W{(DL8Jt`El!-C3hPLtWOZC3ehlU>B9I6BC|$>@Lv9m^cA`#AdDrqX4GZKY3aquee!m~43|>tmdY4zJaH$*TEkQ}auZQdhUOH6oKV&JH@(6fh#?0{(49l8PRJqKb$}VI=X=i<&wX_PIb!AZePYW-gGFkvx@&fGBy7<Y_!gdQ=`$CPcN|sR1cc%s8Hf-6a+zN%&Pn6pJcI%HmlTkOjs97Y!mz1GUi<Nf4S`9P?_vvXm4mqgd1r73l;;tu4f>6e(c<8I{S0NgzRyNtqjz21FFWwQ47*qGE$VU0ZpTwbz7^DkQ1W@g^6D!DK=>HYyks_L3AlkUW(^B~iFLQ4fNZQC4=m5-*!lvsII+P1pL3NzB}Or+#}!|J`5Ayv*6EKIgl?<41pA%c;KVN?RK`w=OTbCCG(yw~j5|iiM?ErrTT@QZpaA-M7!)UEgcM+-;Ztt+lhNbD6D~y6x9(?ETu>+}e3_D^t@!k4M#d8=N8Yw|?e|`TgHjd($;vrmy>(-%T~9uRgG8Q|FerJ7(^w)^lZY%E!rfh0?fvwzG3>4)QxECnMdv-gm8?ftfpIn%tVHYW6Le-R9q|jjC24yQ%Khr9_cjuV|&Gu3N1s3M4hD`A%dq$f&5U?$FJdwbSj~)_B==W1F_>VQ=I78FTKIC0mlELYXN2#;x7HclWx@cdU+iTixAryB*7I{p;4b(^YjD(YDOb#uT?>=X7rTO;uN071@`jbaAYahsQSey9*E`3;*uHVKBq7*OVG>CQ&MMcxvVxI!sDWDYSrMA_B>Cfka+fL=>bcQ9S5frp~%du%a1>^wb1F?oB2NN~d)sI&~sc%sBH*tKh*zDF`O(oEm7#hzka$08OTxE@{&j>}9?*a<>|D<4I%DjXV@o(kO>EG!(4TCi2Az1%^tT2{)Tk#*SKFy_=jiH_`G&9A>vB5qC7%n6Pl<yS5nxq;gWPp_)hob#Eq*4X9$m(liq7U&aD2N)uTFQv)FwAtb`1SfCfdGF7BZ$ZE4iVr-RN{)+fPB6}(rl19^;bR<b)o9sw*p5#2>JQIn7jI%%{E|&|W?7vzr-PN7z6<c$S-Jd%yAs@=oov+5$HX|?HrHYrn=5}&Cs1i6J%&aqPAYce+1`Y!OQ_%qS1BL@GBx9#zy}0_BxnUHRgollwh<X%43=9OIxZG4Rj47!JVnmG4hiEv~qcUj)42;LY=6*XNiU{;E`9LT&acVg^h_+nsmm~lZv!+H;Yb1H*x`^YO=?nk^uu%XMM^dcGkVaAjmj&y4P=loc0!n~@UdAd&6HQZ^SQZH^-ZS#?)=Gd70D^&m2AqilNW^MZ)|yxgp^wTpTsB3PNEa>7G$~0JbS#z+<ZQ2W$rek~r82Qw<o&MR^(2i1HLlSp)h(fUCbcx0Cnfd0z^w%f@}UuR3Bd``OrHVBR3Gx{0Nox%+Qx>84+!t?Vcx^!vO-8hlXGow^gwl%vZzFMisG99<3Io$91=}L5_v?V$VsO8q~eN_icO@{FfAC!kP>3X8A1>sFaQLDfgm6NyU$!uKBg4h>ZWF$$F%^it}&ioMK&A80n@D7^K6yB)Q<vE92`p*;@rbz2Y-lu%1{7`x=nX29S2OMSUxxT45^U`2_+|Su6d20VFkA|l)6y3D%%QtlOn+ooX!jEI<eTC#hHB6?Vy?P;jAOwPH-_|GIoBqJ@CTSaB5i~Wr!sQ5W}aU4-MpY1s;%{T0e$;WZ%Q<&DVg%1TDPH^4gDOdun1o+6T;hlYd|K>?ki6dJOWs1N}@<(E1k)2`}d&!tHPd!i5#wTs%a>6M|{I%c+{3mosw<2b0&~r6a_v)!JH#E-NR^Hf=c+G=+ZX)_*{%C;L=*Jc{Va*jmc7*~J)sdq4WR9(T>c@wyOz0me&ADQZXyOm?f7kQbtH|L9{3ObA3#=Ne3!2JLBt&|_c_T0HT5T|P)G>#?z#y9L~csj7UI2XYul4sY6@RkC+;Cqw4;v6T1F5+FYmNTzm#YR!=3yQlyeUP>N5^X0{Wz^=K7N)3C8i0PTS{`O>2YWZ~_5+RB_4Do3YO__&qVT{<MWsri_1xW&u<5FQ83p86&oLGi)JFSE<^j=yp-}B+J_7^e=GO5NS2l21c2efu}e33#)krzsaibCJN7g<533`25W`)?LVqL5=}Efn<KV3fZ33I4qaf|ve@btp%Q7YUFFdNbb!IE#f@iVX=^fXMH>SVO>7rn8<UpnTq)L-jMrz=VgC$rK619(9#Cps)!esMEzY$+GKAHnLhyGUeov&mnpY1ed=0yhc_oLBsc761NbSCUr3j2-DJ}JpPMETss%>ZreUd63|!Xet*w<;S`)31!%|E7`^u6o+rqHm5qTx9IU}JT4K(pwFI62HX!ux_iykwG+1qh*8*|c!ay-`5Uy&zw}gQj(icA2Le8{G?A1+47WPCd@J@{S9R>NE5{u1Ud>$w&S|LBlD@e{_ImKEYkcWW=H)3n4uG!&?Aj6sArU3$}>rR7R3-yRl0TxJMEUNl=P1W2a%*%jkTtLi7-^Xgh^-Q-Tq<+?+Cv$}?<&s?l;$<|81U^3Kz=M8-S*pqK>8BQSCHymMgQH8*#!*<&2Dz2SRyH6Ii{%sF<N1J0OfWw$CI0f(dVzmgo6)AOG{g$hQ05*7!D`(uFQrMGpo<?%Yzy$4#bM}6F2|Zub!1~D$YgCpX6`bIr|j%q>Mm<h!$M2}_)Nv|S>t<iaS~g<{}(p1q>g>}dEwSlL)Y%#6h=?Drjhw#{W{BBP8tj~uch0_XN^AlhmNs?lOlEmilcC^C>km#4;l|i#Df|_&_?MyV7+fa$o*e%g$0#~qsV0H@xTpmn9Vk4SuwN<d?Ge_*jBiRDJf~Z6|vaIW;puRkVCY=Im#}I!4AV8Qg4{Ck&;?<3B+82@ObCWHxNL8Zoq-<eJuMMD*uI}hpFv9$Gky_6iUB=)pW~~CmO?mU_DM!b&`$G`20{k#Z{J~QtIz0PH4Qtw^^wiUDd#Z*n5c^hsnO1Jaud#5>~e2xqPDihvM@Yje7{MJwbd0nTd56B(b0DaA|;psbpt$dedxq3zJ1mp0esTz7%f@lI)Tg*1*0!0Lbu#Da6jDA_25G74OOyf@iS<1O$1=Yo#aA&6KcZn(H_xuv}&14huJT6VXVC6*;bCIc2X0CV&k=0Gt{2ggq0~`oyqCs-Uv*-5ARWrsDm(_jeLm?CygbP%N3jpb?=UTrg~k<wuMYf87b|)1Q559S4IA5UdI_q>0`a*C>QB)Z2LwCII6q!XoUPtCviwMC=;X-)N!Yr{sU*MSSnQ*zZPK{Ny2`16Nwl3e+Yy0v%-pB}YFw<ny2R$;AOEtfbSHullrMuH;ztjcS#Kfguow?#2<>>h!4t+oT%M(V$c}NDWXW5+Ay2aJdoRrT+c?R5T&?UQ0<(zhZ4EY)v}cchHU55;SrjW_lqJ;83MwtV+`>B@>(cY}iEn0<YBoqI*q~MOZjZdszb^QIZC(kHb12M+<M2S`)n#MIjFI?bO@>KoZe;^LGz(DhRJ7(VBL6+IH+#{vQ<mXO@Z&6Mc#|JI9h*Gz4V@A~%>6aKu|Uofj_-9IjT0(-wla-px&fqXm{XMX*}M9@u8pf2pjsz{PQs)&pq!tufJpCsWi|rGTmE_C1RS-|)b1v1822tQxwswy6znUePWgWO(L~v$8l~J~n45y1&zK)rO^IZQd8CWphedvXNjiYQ~=Z%|}8?cZmwxjG#C5q6t=5Hthc$$UO)0;eZxZbSn|vRzf3KbD}0SM%m@pPpZ<n4Hse8rK;V9NL(g!TIagtTj}!2B=7O-I=U;Jfe;&U5^B>7V;5wyNhTY@%*4KG+x^!!X_K2v2I~ba8$rJhT*o_p^Mv2!owcUX5$~n@wuodEwYKJw;TvQjWAjUZq|&ri#PN~)u*nMuWAJvo!!mz~V=iyA9IGVr;M)30ZJ}#8Q^{|&s!thF*Dj^Bjx{vn@Y5Tr7U8*KS6$P$sEZ?tOIOWns>MG_2$%H0)dH!?ri$RWo=M`STn;$%Xw&!#v|Tpz0H4u+HwH-3I)tys4OFdbRrewLY><Bz#yY}_9UH|OGx>%_%lNAT8bc7Z99mb`;loTHWT`YW!3~0ZUX<uG0Cdz?wgc{pC4^8Se?g4;cLvzv(Gf4h0f+w;qFM-Y4wG;DJm3Edhz?Fb;%P*3jd<gC;Un;C&Ur;_ojd1ppYk8zdpyV`Ej_EuT=V0kioOP{3E!xKgZLUK&=9v?1IOUv<~7jaL-5UXs8`2;s|5A6YZ)vSTpELQ1*u20-jYKolWbED4i=mVjVB1zB@R*3qe0Ca^u8Ea0mA-6ogr55&wi2Bc~nT#iidcPqSw9tcCMIKg_Iz$dl1hz)DOaL0;W47Ha$~bqQ_IPSc@VXvJqi~0NQ216W{bt%2XD*BqRoUVS?}ffT%D_vp=0lt18uGr`AXvBIUMDT)5s$6X|2CtdjbQN3|itRmq`d@LG^%u^I3edLpct$Y0@qW@r#lYc14y%}uRsAOUI^eUf0SjDK-^6mpqh<oDn8Q4fsxU$+|@VzyZ;EE0JDid-Y7)D#O?l~0w*BBG6aPi{-pvbhiAB4R~W`znSrp<X*^1-7DpR97yh*(ZDS_bND6is8D7X&Ru|_{jHU+YXYFv&@-Zfh>6IL0%Z)BqB}dIuEBeUk$spcrAP>@FPS?v5u#zEOxWyEVm~!k(ea7;bQr4Tgv7@viL69I6bZ38?X585P1oTSbiqm8m3F8ykJ7)S(y?mnJXs4eI%(yWd?2ig8fzpqzK#frJPHddwp`InB}DX{zh1U0xWI+1G^>hxWj*+D4O|Aa<l2OK|RSt$*|NZz{Z!bp9;6k*PC=$=7L_7qchsUNup!y>i$ho9on+vcvB;Y5Cn8~UU1%eNveo@p11yHPKev44`&9*N|oZ!Wdi)|;oGXk0x<+gNa?1R7R5m9N*Xqs00kLH-y%)q+Qw|>chQ1YtX^pA1d*%{w_^Wx;uA@=lRAcB3hJTW6c*1H%~<i<2w&_Ic0{T2_<g7=#ft2~q{L=9nA7kn4_Ddg0nSEA(8YNo7F|@0g7{MKfy?TQCbq*}V<Sc7fh_PACa2<$rZQ*_>$Z7g0U3!N@-52PLhT>Jrr^5`A_4vT2)1UmY#JdelveOsu4h^G;noEC<XhD;oVK|InAeB4oOuL5HY|X(X)+GWVr|#ng;tH`7Pu-rE;dF1RG46Rk);>ZtB=$=Y&sXKg-~cc#VJ<;fFjoCGox%{KR}YFcay|@4y-6I=ETr#5*1M15Non>D;&X6G&aKI{|m*x&uFt$KEa->E+?G0^<i54Gwz~@9#2p7)@jK6OIWY$DAk>)7`hsp5oUm<?@aI_y$5vnUbf&;h(Y}Xg*XDwQA~-y>H&@zNGfkP60fi%b%R+26VjUP#gxSk(q>po?4MBxa*j%R`0TLK#dij0-=UG5|C9k@v;&41>{Rb~JJ(Bvd6A}N-6HO2GcDaY#B|S7&=_7-PKH7~TuU*r1c-+pq9589y71J=g%vXPCedCA`REc?BdnwFu2{M0o(T!nD#agm?o^ap;$YEyjA9)fcX5kYOLF>{ukYru>EHgfPk>&8+(-7yLd8dPvnhm}1A|e!jOBI+wDy#pnP(a1SiSlqs-mXR7+hv4GhE&2>t~_AiARUxizqpi)x>aSix6H<D}W`(bt{z?dS&MD9J=}9gW-K)t}F$2lqbe63ihi77{;>Wgy0|Do2Awf-peC%s0T`ZuDghG<OChs?XdnHmf!j9ZrZ`gQt^I#t8i6KSS1C7-X7)Ao!%g_bpESN#44V!LvirsFo@Bvk@gB`*i>14q9P{MzMgnd57v^iDpEC~{stlo3%E>2SmkiWb}@mW5I~*{2>6Idpj&ot5RaPREnUn>N5^Y$+f(I^>af@3l6q7L^MI@j8fWA30OFR4C*}7fGsG<<bi^$od5SVc6k|IQ2Qqd)=`h;d2%vR;;D|jSU!^fHm5-E)zDr@%gvS9oto0C8a+z6TeN*?%_Re{=N8mk}c0{rE@a6$P#LD|GHXHRX<NO+%l=1BRh+;jkyuYw$E)xYL<nIRmS#Bbu0wR=D%DnOP)eZo;q1sHD*kMg`x$)&0LuooKYgQ+n)l(nQT=1zORWi{Nqc{&mg>^VqO_627(Y8T3#ituz9qfd<XJYht_|lH{;Th#__z5FM3xSq(A(sX{YRbs<R|D+p(MxXP>oVA0_3FkFiiUt<wwcolIL&W&bn#3#U8rN5&^I9)NaP}n;!%)fMO2eFwBU@xg7_`q5l7UV47?f>E~-fkyNAT)UjgX(WDr2>$HkFC;#smsNL(CKw7~!nI!mP)g|;S@19;1XWWXdUKWC>;cnX}{n}{PH0I+j#UsrC^l==HRyQmi6iO<=VxA_H{`ZrA^m`L9HeM=Z(%b?{+dvME)Md~us;hXuG4H>Z!AOx<Sl?l+5*yoQTZ&I3QE~!3`o`f1le~C1Q{f>7qz;+AExL?Q?1Mr<`@uY_@5wRLqMI%s@g~}L!Ebg0gj=6GAVDg<nM`T_0nanI|+i<1h&q2j3E8zeP6Fe8vo@ZPhFACvE%;eE|V+!A%(xbGNK!Xi}^?GJYS4DFg&s4I++8rxztijY+i;aF$)Y1S8l>~793hgzT`A-d+3XzJLix2v|LHdCtXazIV1sZwMMQj=i8DSn5pszds(scDEiMbKN=K)9i>LnOB`3}ZECdpEK$6lxWav^SJ#-E(%m#c{wUF)fZb&7wmPM6&0@WR)6%9)VW#hUi`b_3kqtJr?%+;KF{j;r56c+;Ys!SZI`r(EEQO9csf8SKp>$iPoCWDsW+8~H$funY*uEx+IL43kV;IPA7=$tL7C@{_JOy?OTNgX%=X+nxh?3l5~h$lwTjJHzfK)>lpgWQINw8Xm%6#P3W{HD)D-{@Up%S6I*zZ@s>{&LIo(bP?5zR9!8BYOO;R4Cu|3@0{EWbK9-O*OG+<x-y&EMR5UER(kxoDz(&~&bG+Z$fktXbW-?@bac2dfQdj518ua<a_XkqWblH&Z!<wG<|cZK6kEHyt{SYVrfXA%Ts^YighLP}v^@As=lh4ked}ox{}j$~bI!dO@XAonylVl4A+Gb-m2`Dquo(IqBS@X6Ppg-q7;diMF#fP=m<7-DgIQuf-A2Se=~L<-&L(1?4VadBRFW(xdID4%SoSoc1K{)4^R+4p*&qCZ%gV?)yYkmgX;46L5@C9BE&o{k);SVEP)I;f%=oCQO8x;fQl90FqWjM?h7tyQO1l-8P}n&WZ)$v#hcj2aLU4F}Hjv+(QH{Vx>E@f@CmW=@DXtZWVg6PG6clx6M44SUj|=ZZ^1pdDbAj~Q{j8+Y^16_?=5y)wv5VZ`rv@x^m|ct=5Ieta)AIj`+{JXyyWaQ07u2f%2wATf{1r@22)EerXCa&=Yo{*oi1_96THnap^BNAbyX>@g;Y%H54`;AZC6;Y0;jO@bmKL`X`VowNY5@%5Lo2e>b|N>F`b(B=QI{q?E)qEE0B5|`>1@BmQnrzd!XGTX?ax&!p(a%Rhi{k0QPuEtDtt<Ru+i!I_bn^N%x2As26x69WzLhNY>rKGqEeR(ETejxblO|HwRxdxdnyZTK!@xZtFbQ+6Rl3aGE$8#i4$UtY2o7wl6wDsEH00I*?l9oFOrIzxw_>J8bM9qFx{;tUmv|dWx$kcjoKuyt-pUCjw&Kmo<yZ?2bO>em|D>)qi+yn*ieN;S4}+MR@n)9S7Ce8AU(K))<JhMTtQgu|1CIh@`7b~j95RYVAZxDbh1rGq$XwU?QIQwN%(nMKz%f$ay}rRc1e3ARW+un=M@}~H5ssusFe!8V_JGl-BpArkK`+#fxjGACbsZJ=hBemIyP}E9Z;CF^29(UdCHs&i}EUXH1A46Xo?b+u98?|pa%)CtQkzrLlDM;^GsLplP`_k@CfcQs*g%3x6jWUgUlw-8;S60BHZBJ?0H3Se&u8x5>FXP)F(a{R_4deX+#Co_H1o!2Tro>)MDE{8dO_czz*cD?p9t(IhIN{5^en1ML4l**YqDP2>tbVVl1NqY)XxZx>m_PbSS24eyxeCui*1OebuFI#T|kbcD@P{x|GvtIc+vaQ0>v?tGW|A^l>;^1pyVge!fpeoCzGRU8UtPRQblp^eY9wMEl_sI%u(GRc6O%v`qN#7O$Dsid7LS=T4VESKR_astPBt-QkGE%XK$9W%@2ElXdP0E$TXyWLL11cWu6&_3vEMF=IbgY%Kkm$pSB5Ig<zx`<UyaxrixWcjkb6EO*#dKZnuIYMs<K6~m|Rqr#ss?j@`W8}+cdt{#WyV9}nUC5Y49@UY>um@lm)6!rd5C`5@VwJK>S_y-S#wO=@LS5Bw$nu-DD><Rl>>pkR%i|!MU`~}R}hosV!jx$!eEA@4J>^?#Bq3W3RJ#?%9GE=YmEv+F+&jZLRt|8A@Vn5T6uotMHww^lGD|&JrdIKmP27tQ>%+d3AIwsU0y;Mit9&6<q6oY-nHaZ9?5^pZQ7j^%+*%)L@7dIQd6wMZjg=6*kxb~MuG^inPRMHBmws6wtdA!Li*ek{H6aip6R*9AgO5h~ej(JE0ee5b@XftHRnp4i<{`8%P(0R~KtsRQ$83je}5;mC1;(N#E2A@t{^ZFnCD<+Oji5r><b_U{V)b_SiEPYSgL4I<(Nc(p#`BEG|YUxxL;>XU2!tki7vCBr)9Vwz=CqEGbBtq!)BTkDq%8^kh$ujsBuj&HKism6j;qY?SH4O<)in4^PI~J9=C&e>9{OGE?I^Z}?fv-FOU@mqTNES-N*3F(Mh(hXYSf?zN0+Z(sSTNaj%qC0rgQ+-#(f<{T#M^Xn5i^F!5d!&E&uM0o+r~yi$GdWn=dxkJNUd#Z1Rgz~t}tkzm??`5stLixBf#6xX`>oKb5`O$1nGh7EPy(Px#z((w?flhdFh>Ob5*b%A%0TF5R_x#A!(zuN&<IdD)*I>m9mYzcWd;LXQ{L#mM$m3bdgohp>I|!tJ@8?%_34n7dnQ{42iM8sO&gESt!;SFuArQjlrLZEq4HBr!cG#9T11)2AS8T3Q;iQ!|XK}NOqJFJ}WmD#j2*Fu%ei1>~Eo@Ln_Y8P8+vJ#oFqM&p3AWqc99O_Ra&D8POzOT&;RZQpY00TFh(oUwCiDlNf2*2jFij-`CufGVC(`LK5gkESiy#?73}Kk|y#1*FHmX!)$x$$jaG*<ZWCsh^4`V$DY0DWN14Df4DREAw2d5nkt;FZG;rx_5)H$ZAo}3kKb>D_QT@*7C5b+Nju6-|A$$&<$IF+>+J;~`sXpRF->!YE!4lJ#A=#Mw%3Wos9KBrwKad`E31=1|0ElEcp%@F(<|S99ZVj#9jK#8rY_tvuLbIC)xj1bI7)D(;mo0^fD<fK7=C_83aqV9tb#%py%eJZAvXg`I4%oW-MImCn!XASEjn!5r@|C%kp<Vx!jd19`G1-)XdO3*4V3f+Z_<Wx6qSb*OJU#!^o9ilFb}gPQS0Rx0JTLLxM+A-E1odFrlERgP>FP+sc%VCj5UEFFy2Bkei8Qk_)5=pZ%sf-14x;%iKiW3x?mwMAH0(Q7gK|n1jcH7W(Y^bD9Zj&WYnnMZDx52n+GFM<b~B?Y)G(|Zs4>ZFLur5R_xcg*H|*4$L%VYAlY57?@bV#uGP2OJlbG-UkMsqi1LW@KRL6Gt|jUTB<~1*Iqvdk8gt0<TE%rbM-`4OD}?R)4UNBxc`ShFEhG>%5~%Rt5=yy&5Ajugz%m#bVBPmm1utE;pejk~O+GlHy$oE=qM(}HglKCL8+gDDq41$yqDl?MP>Dk@_Hvr>S~9uF-XrSodY_9vThLVtQlvCtEu3elkh$PktGOMR#K-F4YjUoh^UDLtGi~Hl7JC_7m+Olsx;=brX@@U+4N@Z1CVL{03J6o>B0~5}`AkSi9R*k)lmrCH`@IHA0hjN=P&WcN&Y|1*lC?+KC9f3_yIR5S9h(!Ex#<E?Wz`_)E}hRh&SHF9SAvmQy9npHAFYCfg;-oS8%Y#p-rW6GBDAl}hx5VBYa-#aV=ELxe>g>IzOvJ|lI$+VnjAe9vt+04Up>~aj<wWSD|8K0DLrB*AxlW@t4yD`U2{=E5rl0^`yTZ(j`M1ppH?X<V6Cb%lp$5ljMnB5sHYYTgrM1w>F~5inR|&Uz6giMbi5{YVfY9XKXX+uvMpGKRW&Om<3x3FtII-^%fYoU)Df1k%p(6UZIU6g8I8(534M~o!jkpZLDgLN+h`js{usF=CaR8-oLxcz4Ef-YyYIlb*y<hY1j}krv4g72vh5mo?-2G=sC)Ue6BFoTWw)PHT>u_PcF7g!oUS%CkAe(|H3{dA1DXFu1kc6Ob4ucnQ66<;Q~H{9E-;37K?gvCpRXl1J_o=V@F^3+ezyo%SP^EhxMe<9{Le(jnJfi2uCqy=(!i^9V6^T}`RYvBY{4;pMG7lg3$vzwYh2Pjn@I@Xx}wd0wJCoR-7znYY7fE-+FL7?=PnmCb4p&zR5Z{sY1OApS`1NZ%$zpp8cWWTN@#SOu_^=h0lp5fFiq+yjw1W=da@HROocM`%*0)>C>~(^$dhhXR127V2uZV|=!}Dv^#__~T3-GI<6)a`COwTSnEZYagB-A#0iVfCcO@RLXUFR<A^IO{YE#Lh6QFfXC(C_AK|KzQK9JByfu8V7R`8Nx_VL~4t&fTt$`6YQbyWLDSt#h>ozUM7bRA!nVU7`2pbE+<fDOSymi0x1%FkmS0rSR^Ku}h0_Z-ny6RL!nGkjfszkEca!oLuRCTgTC6fh{Q>g>3d_mwg~y!PmNJ#T^B7sK+D@c&SdO>#{{Uk0ID)@G!izkEAslbD?vJTv}uEQ^EW9wW0@{;^a>L(6rUL0iqmwmnp}i-}3bB4}jS$`K$=Z8T@XXkdaGRtV}IWz$~|=lG5qTz~QuieRu4(<`Kxb3TM`Wgm-i`+_3kQyc85OzjQwcl)Q_ZhYH^+VV~nn2jXur*l85rTeE+_BIeB#;AiA1lSrrtIPflk3gAyMvvuL>Y$4G)!D&WLQ8K*M}kNFH3_j9e<2aFHc`tvvwu4xhjXoj2_D`xJV=0BTp*HB5^e#}3i4P&CLRVKf<k;j*3KJu#YS%zsx`X&g3NSP7p0cOO1Ad&K_?^xIj-7O!1^pJ`WucyogN&*e0(<f5|=Lm+jAB^oex<Qw{V8HNgqy~zTn2NgVQstR_$SgKwBNGwDa9WH0v^vnybK5Gh5{<Cl3+Fall4y$r=UO6I9=1lL4j1Mmx=4uDmh>Q;EtjCMTZ!UBtzT3XUo=*Y16Rjo#x%&?c%3=ifno7n{!ClWGuUBNFbgPJOw~eKS%KymcOggjz3(vuk&SqX1-j-&Mqtuh=P8yOL7pMEiOw-t6usASw&LBhuvAMx=QZ<3bcY5HT2sW#uWbga{1aSbh9p$-#l@n9D~Ne_FhM3#~~7q)PKxrx+R!gm^|zYDxh!6Jmy@tV*Frk%R<VhsjupG=O}XSt!>2-Z`Vy745}?WnW?igaqHFa6qBe(b`u#zIq=cT*V6=Auar*?b1Z8{oL`|Xn>Qsx;jcK8HYF&-w|XQ%H#N}*cJV6<8{NE1m~`kJ0pb?H+*DsHl|=oKPljYo*as#iUAzy`GL)1AL^fRm~wAWw8Yw91|$$33aRT3mfi<>!K6_c4FT99&x=HWCyF7?fu{5;ZRCej;LlM_1`6GYv+q+3GJ}|WbU|-k0%5*#S$FZz@B|CSgi2gQeOQpl6@THRDRP-=X^QIQr*&#Dy`dVh5;H=hpu{&hcW^VUSSi*vAYW1!-UUVIhKB!8-92VWt4u9+foY+jG-zlffhC3-#EH0~m+1~t^P9KgpCV2#4tY|42Oih3g;`OwVo;V`FUP*-0<Cx9oohtp@rjeRi&^?{S^KCCWM^PRu3kpvWSys<USxM5HGhv(zEU|ku6sPls2`nKIuMJuYV}j}PyZ_`M81B)FJ}Gz7lRwRfg@(rJE3Ubx%BzcY6v!iFDz*)pQy=cM&9F;sdC3g9pkk9gh6Pdy<DR<n3N&x6;+oCoc|dxY^0^~p|9o@k!HhA+b)pB%y!R`@3i)E;Jc$2YD=fKCFfh9-DS80!-!jLje+jBJ?fI;yf!5PXfO0zjVS47?^&|gBEV+Codl!?Coj2g1js^tYEcU`>QuTh<_ULNyO#JrYs{tKpgku<IFT4KnAKW5BoH!esLL?!{E${axgTOu&<((=$*Fs2Y)actCe7x59CTcS_xSI~KzHfiu>{a&a$RwT{;R|;zQf$^t;YF|Kjy9TVJ&Qug$5TvQ-vM~l}KwbOf8|XMr12&Nu!9Dft;4Tle4{#@kK%1$~3Okrh<04RXC}F;k4F$JuEwjR<R3@Ur{+*!wGtbNcnw8%cixFQ2t5wKo_E41%2Fax`CXBLDoT+|DIl;)p~7B>Ozhiv<34cm4DoG<?+D3hoxlb7$n`+jCV+}FhI_olqFW9)J-YetXp;cRZWHt2y{i_0K;rN&510~Z`ezH(S~>0!&F$N@VPM*&QnqA#-h($hXOdGdbwE>@&ITIa06)4n}IhMmgX4zNSlG#m~I+PT#=#QF~)liwA|41g%Zoq>6LE95-x)vJ~&RgaLw>8QB#=FPV2(93}fDy*&N)*eaDC@FFp0xLrllRG~{H~p8%pNY&a*cmB25=JzQ~d|4IY=1nkGBbORM?lZHnH#U|z?1DZP)Rw&Y~Wp2>x5T7iVO8R){<dCw)=@e6-k$KuQTA?_U&bepP2yJ7~zF{wmJMOOlXe0$uE2p3jjOFmXzBL|iEQ)+CCnz&VcWd-6axi<*br7<j{Jf>^Pa4GGDrz*FnV)`;jQ^8r0Knhri#rds@qgw}<J)6%`GIeFos^dzzbFoS;-@Ps_)%T+f@DRM*XAoV8{<<v%P=E7HuH<hjPNmWQPoBra~5rD`WFXkm~at^%E@|EwjDD-h!KkkL^W#2-Iy>mDiP&}y@P%m`nBL{J=$qFTML|ipQXHFpnXt={cVmaYrsuTp`lBBTpmHrqAq<ij{cxV+V9^(84^ePQEWw0CpU(Sqfe-?tctDv@+5?A7{T>WQXp|7sIb~b6l(Dy<iG4LX_Z(_Gytc=#=Z`%&EcPy_lC$qCJfKjfJ$Bs;Ewc^HIh|bc_5uQVZvo(6N@;+Va<j`D~O4o+Kzg{UvAqmSfRk5Wtje7P#kwD|DKE{01B$B{~^3h18&0d-K?`x^{n#$3ml`ze$`Sdq;Bg87U4H;!Ac}t3d-rxXjHI7@LjVGrRp*A^jfq;zU&>Sr(ORVN}P&|F|KR8zD1G!9a=oB+?Cd-Ohvu~D}|et$V59Gq@6wNvM>1_1Jl~OblC$>al9B;`Er6IPCd|qHghRz#xIvK96^TELZhAZpv(e3heBPF%qor^&T!O$X@dCRDnV#{n3C$#qLz($0U3LGNSy;vACYi7TVYZlnI$#~BK`3VV5R{*cV%w`CkH}Hl(Q>kkcZU5Z$*+u+zcr!EeO#~8jc0w-AVz(0R@<3M(kU~+DMe!cUQ4WYd7Io=+Nb)l~_b?*;Ffa*~)>JBdE6RZuLXYGp;%WW%!*-u^j#18oG%2vZMN8`WSf$P0p;nNvePO6wQUo&G_l?BOm^ry!X=4RU!vXG`g^-1Fs^VNz^U*!%3OP$)Fo!^ig3)YQtv7^yh{e95cke1FJ0sTt|nNd*Z3FsXRc$(hh%-ol_^M9iGT1W=^a(>}+As6s8b)pRT5-JSb34L*$#S;2;JAJ>e2gv*p}1>G3y4U_^NvV>;|=f}5_J0Hij0e3a0tHP#V}YSDy|6GfvD)f!{cA1ik&7^_BgH`PQF5z3wsQ2$gZ3{U2c${L<yY;`eY|JeKgW*2lsX=Uz}1?EgbQb05LQQRys)L_&l{z4$gWF+z+Xn((eBjW!kC6_(lXT%FgDW)VJYYQfnh}(^b5$Ca_y#Ku7BLrmGb<bzLCiEm}94&=nP6oXqPz`^>%~LXFh?_ciJoP3;$7(TBG6WHmA75mqv}>to7&0_=BY5<o^zxe0de(_jO!gzCZM~I|I+sG}<FOiSdf;k+Gh?P-B>|z$QG2!X>o4$|8;eA1hQIkv+=n6^``55+7lKYxv4cl7#<(p-lWs{%s*NXLZj1`1lCbf0Unwgserf~nlq%<EYcL!|;kmz5+axj4>Oy~?Rb+2S8qjX)CpIIQ#t79|K6YKrQ*Heg9%i!BPRla$%Zb-o&XDB7YV28T$483bU!+CwQG>C;0@b2D3cZ~!DdU@+UM_ipIyRkk5Rr%8AIVo+u^ZWs56y@OEr#>p>Ap9g2*(XV^`cVpMrGwYI3jbRgX$lXZSl+qQV5VCNcv{M&%D3ggWjC*wuRNM^S)0UIjF)<y(2$^@^%WJ?78sN{;}iVvOxLqz-`#1a!RQ_igyJKas6Tp(0j+o3dYLa^dBCiNahEsbk9CLFZFMs?wchb3S^!ef6}-<Em}zk{oYdyV7W?)$>|dO+~fk}52f3%K7b+0ONg%bPA>kp^XUT^8J9!aPqmx-^n+al{1`}NQxZ?d3@%D4R!sE8ZtmV@R1q6We%SiSD0Q}Yj20c$M%!cy%(yxh*@oZ{MO~G}o{QN;VQ=~xOXUc{bVRN_v=k+C?spvcyi-l*Cy}D>4u<O-p2T0_+SKqs6%30B$8#IM{n6r?!W|5(n#2oKjLm?w^SU3xa*RKiPCK{><fj^Yz_y_5q=v_Hyp`$%{>dU|q*CG8u^3;yDhH2=99go5Z8rtG0oqB_#Ps~RdGe$oybKD9>x;Qq6HK@1SgQyb6Oyw^_p~=5Wqc;3_iiIv9eZ-X;FVr(aEOpe`Y~dFKnzo10<;~3{?HwENf$-e9=OL@5(iG`BVbei${XTg8B|0NO_fO1=F1VfOt2a2HSrHNyd2#CRD!=XbZCpJrtKu|rIrJ~qDz#^)#w6?FE^*{J@^|*j@PS=TOfw^{p+ge6Rs1r-v%MxWffG!0sz}?LDF_PwxB4SkI*0$S^`k5#NwOk=eqa-*;oztn-@N~oqGp20MNtgp!%wA<_B!WB&ry~bTGJxg41PYTyhxJN--R=gi5|breKce0WVQbX?gJq^esYi)$Tu=`m~bt1O0N42-gqD0GNhp8s;%7N+rZ_c5>F#Jp1(f8;NS$=QIMNcstaB6dcKH^01oRqRMOVpd>b!0ro}G@gzw%;=>Ui04PfE4W#1tnpVD44DD&2sP3kW458WWiSX?V36(;PEAFeLanfg57aBN4pVjs2m8DMkET8?ps<*1IP5A6ti1GG;BRe7g(0JV$1=EYG=h;-4T{LbYc9>Zaw(B5WyPErv#W-Ku3g}q!-~)p$7hd+7I@bu;CyG{~|4|Fr8FEV*oRn5}g9qeOn3x{%gf?&;=%GM00^T($C%X_2>Yo-hHivO(kwZ}zikM#hNC)R3>rocyi<KoF%}FDiL!nWs)d1rTA?vvKhpBooMBAb`(A0UjQ|Obhm4U|SPn4vh{DlfaLmq>givP*>*=(etoGHkV={!_HNScQ>mw=oCDFtHAmg6=dCSu8Ocy$ox-y1vXr`g6laIYbVCqgF(!klk_-Jkf4A;d}XlNB7f>EPqPM>Bv<9W!eU+@@uiSj{v~ModRQHqCglTk?mSctBW6p4k-|GXkJ8nW#%RmMq~voSlRRU>GeKwOe6=7{Zb2Iz1u1wON%VF<_<PGn7CVS?=y2V7pCzq#K9&e<Pnw(*z&#)t9H(2-%wLu{aCew8^b)#&_~lPSWNywQ{xEqyWsIOjz85|NH~5T>PlhhVV&gz*sLSU*|}lR8lFTw&Bk300DC>z(9BQF=XZaj>g4Z0fE432%=ag<Nj1&+>ZhTrBx=dU}{cLVGb-r_bDQ!L;zd#6~H_0)cUjF;F2!5OaCB7flGwx2TQu52SAhwT$}@<m;=J3QI`*r>X@35-K4WtW<3m=KDLJbRwEsGp%2qeEuy;{s%FiEqChKU?FNg--p=UtNlfV7=*MOOmI&x7N>jIaL~lyQ|Hq*TYAyo-Z5*`!B(oi|wzKE99fp#83lJsfp(L?Oj*KCiT)kV>!VfmV{eMK#ITLsDOq<EIxQS`UNQxfA@y_=%I}m{jHFNoIt;B7_$xj3b(sw^m#>vG^5-T}=@odOsw9JsccV<{GMt)Gk7-6`3RWb(j$|p<EtEVw~ZxcsMUS%|!57ff8C63A&yvmvSd9_O5MHRoWQ~;CLu(>+8JtzYzwViBjqQW=WW*9x61FJV=yuYu;u8P>R587~N`9<TPiQ&T|Cj!?rbC>ES;LHJz(KYLG#KfE*iPJuGL^KQX&<!dwB=#CGzp#0Ea+d0Z)7qdB`{Et!3mmChOG{xhRLD|4XmDzkiYlTI+Go|W7j`Cl;RAjt&LQ(MddgBN>H=r9sBe&NpI!IvlUb3C_l>ap3gk}^RDAn+`y5Z|8O{iXW&=_dCKNnRTitj@i3qY%w|)BJTpQ%u_Mh!eE^I-6_bKh*1%#bEn^z^gSh;><>%~y47b@^e(w_&vj-+AuDVWMob(V=7npaM?DP~FL%m#m*kqHaBmxDVqPCS&n8tli5OM6A~A%pbfmwR#*fFKlvPArrN^sJfxoTjy1mT?+zSuplZePZYGk(ggI1&%TQh=8Yyc{--Nmxu;DZ&RDA1L*97EI)7+%+8L1@O2M1+HOGRG_@P2Pz*{lBgF5^Gi6{-24{hD<)`A?pK|$OIk~*zeXZR$2UYyjbWa2%?`o9SGKtjaR=#9P%mDdn@0hTyeu{L`@u&tV8$mA5C3+}(-O0%g(5r}%qi_FzT7#vjrjsb)1$E;x%2RbX|2<g{eo86Qv9p>L;gTRC-F2@Zcy!rOAK4Yb3SBwH2$2Nt^Dd%ZpQ`p7l!pF28mKA5Y={-h!LDxY=*dI!#BB(s{<F+{YEf4XVVZ}YWYqFcgyS5RTOk1t`GdUd@eO-+a5SXh_hf4UR=og-RbG@QYmM+a`yhA16e_%@byo<3XF`Z0A<v-V0DL{C1pE92X@}qm50r}EGqLgEM@`_^4=;%}z%S?X*|AU$%?}%WgekhZlIdM|XtYwFo(~s0EEaiTk?VK3hka|ens+jEqad(QEc!P0E>0l|XqdxKv|v0U{wiF%6+{o(danxFMtZZ_P|@{NWT~pVQsf~q$M5RQ<?6PGZ9i?3nkkXIt@D6T8ENd|*(}AQE2qF#{p$(<+Tz+2k!^V&2%&4frJ|<BP*==*+rHa)a061HghNR{<T(lT)6IL*b}(ynn@U5R%Y|<ZAy_l+p$L5$JzU;iJF)VHCYW8Nst_4H^3+$)N?K;Yz;+>Z(hXgkjU5em&~AFa&A`=OioCPC8nS0m&`KRqMCRm)@|S9&8}az#2=;hL`3eNXPaJ4|)s;!=6*xf=ZiC&|5kvAw>d_OFmZnwa?kE?Z8xix16UMKqOi9!dJN?3l3kE&RGz_bVwV9E`F?ji!Afl%VuMeJ5Dg;%UPb#0YyGzO#11cwiiudwz!s98aCY--ER_sGioY9Z>=<~uO7H+c>2F?)ti8$ri8e%%>@-%2W{1mK6dX^VI!nfvMAj@$&FT=riWRKjSy~8rJF#=FKGKa*zkOP}AjRKLMlZ|vxk8l8Bqq<-@%gs_L;OIs6oTRik01+Tt00M_d=Iu2*$UafB@?G{t+_&#t)7<^l0R5K~{;AdJi*P@O2D_ho+5rTXvWtdWxUC(tmO>!noqIz4@`V%^KU{UUpym#K@61@zG@*C2jy}WEl*q=Qu0tM9&z^Lk5q=)V`qY1AJYp3p@F~iYYs5-6q}Qy7fNrd%%)AwrU#gy=nT`|h7GT*-lNDBX_U{4)l1G^L6$qInF{W!otpW_{*H8BBElJ6MkO*rtR7CH5KcyeyjqJI<i-gx~S|1RKNlh{#Q1#D0gPaYlxNwS+!`WCoulRjVGZzLL>}RTE5wLnlnuc1=GjxU|8p=_K!qSK#=%+ya$o~FRa6UHEICpapdJyW_y0B0YmL+e-n%8<yU5b06Kl~J#;EMjfgo2VLt=P50JLFW<=`<8pqTc$FeFIluVmedyH*h#kCQ7F?fo0Lg5zIVncxP$!75O9DCrb*b1d(rkqYxh$3=+Gv<4()77yxU7rnYS`1G;AQc{abyR1X-YK@Vr7p+##vhF}kYK1Vz*tC9Ns=?vP*^hAK<&aT<wJAf30q^rUZ1YcI=`CVIUGa^6lo$#8R!fSky?tmInInxlYnE7w<--rClTA_m)l^qwN??xdh=BoJ5HX;_LkH<Vo15XlgYTOhsw*4f<$_S@S78>S2vki}5f%@PnPH~%8cU^K8Fh4|}_`?K%n7|bJ3$stiG?eKIzEn=>)je?(S5d@lYCZ99YUvU<iV)f)Daz-`RU905{C!>ISMYuTMq2`Dc4c=?*h402_+a-O#U45QhNqSyqgNvdLwa%{-J!QBg$niH%&-JV3Z<1D)N8lRpMP?Yy}n413TQ?64T#AX299jgj}?bmhrisYsHq|<iD}`%pFI3<&y1Rv{Wx9y2hmqJA}=WM+<XOIL$XRqW@Ej2n=qU+Lo0G-=pM;`ruU}x-?M%#c7QGtf=twdL8N<{ML1ly=yQahFx0LH?bTQkyOvDacqZ$$ZKkp%nqIty^T@Y*BQYfU!ZSi`DAba63e5RBkD$;6nC_f!hvz>KjfC1<%8{{zC33!TAYO!ANzYn18exRena5oOMxj5=Tr*wfS$e@VTpaeLNEZdSv^2!ndnxH6@b`XutNyJ+ky@*%-~`||Rf&w-ay%DC5gL+V0;pwAilU&KhgpCrTk52);Q_7zP1uC4>IY;naIn0BANSa!$wMwI_Dr_1wQvKE+}bS7r{oF6ut=n2&|0U7$&chTqKx1o)pB98i^ORM1<ie2N^;&%VnN4CTi2ruI)0>;JF-&LtX4UMt7lw6l(&JRNdf|XGpea&Z;PaTZe6x=%tRxs6(*b;(+j3W0@i`E$DB(w?6Gwb^V~GD_l}HW`l&D_RRqGVF_40b*2)M?gH_u5EXm8D5{6K@i7+09Ha-(NuM8SY6A=62+6F0iHIs00w}1F+tC<1%v}BCdEZP79vKiiZv%-TL^ochJfoX*fK|$Q?&{o$Kl}3Z!`g_nr;RZ!N6s#Qo9Sd7Q+UG1+670!SbbJWy)!-s<o)VRwK-vDzF7yAr(3o1H%yaC<6+)m$LZsCpiZxlH=nW>4;WVKu@Ps6l18Nt!&Yp<?fMZK<hUFIAM)?VfIf^5KEfbdsmi-FLCg6q)vwg+M1u4H(_yDvw2_TZj84?n*(tmW;uWzfNFZ7bgq;1pzY0FkC1#^!g%4sc6MyQn7fHQPa0dx#G6U%Mv<y?we)KpiBeQIk!6`V!QNFF+6)iAIzkXErJZ<bgX7RcTF{n?ZU_R)4NKN#faHj@*H6RY81{BVy!?O}Bq;fHCy+hFMOB>)p|ASV8La-2e46cru)SFm0LHzaX=OoCeJr}4JkA+(DCqn!Gil~E8#oh8e+ik=NiQ!c#>*?Da;Q7I2E?21~s@(3q`jqi8?0+zF+(iku*>guKfJ1DDZ{O3J2#p4lcH9W?J;ZbW0QRLXrC*j|3XyJDy*w{wt)1Lh3eztFL^JSdzR5ow>b208r2=_$P8fPXD7->dH)uJtaC@B%fVFA61&wgs`kgAJMB!?_2HA~b9Iz#WkOu@846Lfz+gJogU57DU*2Q=FO3WksvIsj{k+nkF4u)x9s0N8D|N34x?$fPQ&I@qfK=3`pD)*{yMIZN^9@wI4aW$%pq-rSVv4O3NBp=wHo0e1my0nfr_Gkr?wIq0%C5kh~Qy6oxxpkG(%z4$sTTaqeV7dS$xt5Z1rsaHw5U>ctV1ufXNsRnox)w6j{gNf&X5PWu`Q({?Xr_M+vC}p#Ejgi(Va)h(S={5et>~<Q`mhP09H8`)<osiM!z&*wpC5#LW&pI3ywApMZREZKoIMGNQ>>$?JpktIc1NZ4U<m6J4RXW%u+JN$;Ldk*UKn2InhTy2R(&$hi!nbfr;>0B~22i+wp^|ArX)+LBmZC&tFwgKF?B;?+1r-6~O<W>;gbR#os9;qV*2DvniA-g|3}9KEN*PSFN|V`h!eCCKY{>x5I;AKbrqt6rF-|!vjS`7u!VRLFQ?1mYI@F1Q#A9V1#BR@KtcN9-q1!_}wHM1n0?>9W8qBPVg)3B5RSyYRTo%l2Ab1%vTnFS}mf(m6)&h9|VtKj&3KuL?>xcl_Zp_b%V2H4nfU!Lf<P0QE<3z2>wlYpqwXrHaBP*p(Doq{ZYdcXHQT;)pJ9rEk&b&*nA=g9J)0wh9@5xW}*O1ry^*12EfNd$luR$>e3S>cMZ=RU4?B-byK%kSr#&2x!N6Q=z$PNqv{jJ|EgKSdNXn$mXn_`cJ%{zFYD3XmeQH)x!76=37Aqg91pm0Zn;iON53IY15%R|dNVe*!9?P)z3{^S($?y{qhN?u*7wL)<<F+t&?P)U3RI|W#4@HA^hY(+jz`U~*15RyI!+wPH6qvl{Uw+1<Ke_g7mdE^?m;|c?vOJMKc%OY0cisL<s<}cXsG|+Cucwtu<q27Xp`UywXRyGwF!RIfw0yj_dn#%TGy8FHLuG8#zo(^vw2%(FID$RS*=?I6iC@3};3J^BLa$)Kr#ci=X6bi5iu(SnI-xh`z{-zjGP^bHH;qDDTq(I6y1QF;!@HgHB(?sy{G>?XL9tU^WG09j2VANk7W}Tn-%3Bf77EsT|@ANr)>N>m5=j)P5D)Axpk6jv!WWjW|zwxO53MH;S-@NpU*A220-eE9^Wm(dtH;ctxxO|OOeCkT&G(ARdm$E60^5c7-$#7>JZKGfl+7=SuBd;LaAe<r@Pk^OUrJEF8)*5~CHm4{*qpQD4x+=|We~j)4WsE%Ggg(hiCFvcdH+1RoKZ8Xurfx_El{(UNJ1NFlo4fJ<KO&C1B3$D<GBO@aa%<DaLoQ0^V{oNEob-k^MJ|TERmkP8wz79dmxGcc+@<H#UnJU|UNqseA<=Xlv7}dgtb>tZY*-mpja3_qojw+|hGxUWg<~PZ6Z`p3Wo@8Xw(+2AQ*o)Fsc8!pB$wPtn51QZ#W!?4R9jq7TWGF_H5!cuz6NA_aEAko1T=lbs<>EY8CC6eN27xQvB1N?fGWHOv=tO_S;*UKJzJKC(A-HWy$G6-HP=>x@HrGDy7!##;nW*3a;!nseq<^Bb#E-<917Ar^eG?3Qt(zWLRehP%!=mo=Tdsz8eAZhN~A-_>JB}D5){@$WH+c|&%O{9E_Ku7re&=8O3dyAhR&e*>Q<L{iaVu;f84^4z=mKC6}H>JjxdOnb9zq7H#rP*$$R<s12gHXK>W+>;deGjtj*aCnILNjgg>hMwqwt~0V5KI-X4g@ey07!^!e3{7e*LZ7U2is9>{9Q7pH=s87Lpwg@ADGv5xVB|AM%^h#-)ua42kHpiIeSoK$*|Gq72<h&1ZS*Z5ppkw=~y(7W5c_c!_;o00LX#aCxFf^)T6p?m|yR~)q;tC%i0qJ(PX3JH{0IwS|9G93sY1W<tl69B*fKoA8K1aRRpO>QAZVb`_RmPz)WkGD`iad3}F9xy)?;{Fh8n9YEAFfzNj1A(D2`F|vq$+N~kDrORj)^RxSAz*&v0mY@`36%#PcmO}kmJ8Ng)L$0Ozoz=H8b$`j){F#=g*6mo9tO&5C|_~)7%0E%jWJr`vF#ZAib{XXJ{C%c%opLX$QN~-m58X6xXG=OfC$h5gD?ObA}A6`<RO7P4Z|ps4+KKV5sS{mNF&vNOo|C1lCcIM1PBCR00w{t5daW!($Y((t%4dp-y%%D>{9$j<qj%K?h*QVH$H~#eM9?clPqWVtZR#{5cjs|u2Po#iBv`K+5Y<KC;zcLRr=LqOpjkxku@4X!YgBEJi<k~O0f#CY{ms`W?{@VG2w3%9Ie8YEW~N-Ap8z~!S)9Fp9S}?I{{|7nt4>tTIq@<#3$UjG5IcvH@=guQ~%C@FHoJP)p>L!SU7Mp^D9$1n5gqmYwn>`saWuD-!?y_@w-JkrH5|K$7jMlq=FP#@nCGd0lAngANGJjD$YV}Wwi-m0~uvYtZ{9<Ww3f*1)<V`mXv`wTdfvsXn2v}*#H&h@69WL*geBy3v~|CP)!$$5*G$EbR}gs5MC(xv&(J5xI-anrqW<0g7{Qc1FY_BoRz-mdWQ{7k;j*&<-yF=V3Aced>5q@hFz)<Fm6m-vxLrvpCsl3X6pzu?)Vfuirb-bgi$;i)06{`R%j9QY2}`J)o(Z;xK4e`{0Ts_UA~xg5kz48&O2j^MC1ru0gGv3zkBZZ^vOyU6BhZ9y_4%2@27<cJK0tKHA14N82j;vERi%uG;x0~=~^@*e<|+-v~`>JNAI~jn+d|>z|;r*fMM3N9Yv&xMt}}oGkTz<J!d%(pn}uNT#?Vb>ZdQdu8|Dm>xQ6xn=~->?Vw;OiF=fdMY`}H+de6lXi>OmJ*O^zi)!-fDQI`swCl^#fn<oQJhp&BSIdz&i##kVemHsh@P2hl3z=^<(0I8l_3uo>eb#Le-YW@8)nb$;WN=|g!iw<YZHkBQ;sps_D>Xeeta_hg8*O3o@Nvm`e28NzA{V!1|AJc{tR>|w7kxr3f{I+00mYDzR_-xO*t{g3NLySgQWqELVWsd8-NY6+iQh#{EjpgCk}Vj#6Be~B$WU@vVFA82e|tG{())y@c-*ACGqt|S$VW&KIN<4R`{`Be6Iidy<1uH#vK2(n6;KO5mqJ}AnTF1A)J+E#po{Uc=38&osH#Ea;}YYr!RPFQPuFm5no7y4J0$%gc}ikbA<1HL1+5|lPJ&Q-?+nbtgOo^hu!`_G-YmW`|8!%}9KP+&`_xh>g>=u1TE47SgU~*g!ehnD%e3$<@r^&Ih9K}MmcLPw8jBg4NB@&j<P}wov8hzT7pq-A?4kDB38XYLSO%M5@~35DhZ`R@QZ<7$CESwu@sA@Q0^`{zMUd<13or+#s?P+lblSb9j1f>QX4yw!ZUFUF9>KFS_1IRyH$xQ7e1iuz?y4}5O0<v`z|M=ZmpVaIY;3)$h(?<j2|7YzDazU*nDkws2@2w_ns1!8l<@zfq*Z^W9tjDV8)jzyJ#yMa!V(Hiq@)VVxO)(o^8~5*?{m0Q^}KSdap|VnlZk@OTJ+ta1Ptbli#C<E1T(F5Q(ajC`U&qps9qn`A2N!WyS@p&*au<m1g;VBX*p!hll2ALF|w38I1FaalTky3k+MYq<YWgIk)5Nq=srnT(ias9EfUU&b*?ygs}n-9-;=9kv-kTEbQ8jCALAZwIIyiwfpKaG_VQ>g+`F<N82`wnV4bwjDXN>e5%m-gw#gR4f!*WVJv*p_y{Q)1D+-REFY#zU3k-aeXMcGF+ZT>05v4!$nRLX8(77kN-r(hj&CuuHQ8l(jkJBXfPpGYX?ts;+3*4*6c$uV-=XuO{xxsv~4B|@!<jSf2(%>V1rh&{#vT^vHVTt-j4(U2}&h;b3w6NKXEhlQKWh_BG!83>e@xkk2<|L2|u<yVUfV>K-+y(GcGZMeIF~r%*=QQ@2wjK0#QKCrh<DU~f8-_c!yQ+5k<{|;<emWv&2;xUFxYkuGwPJNTqcwFWdO0!ZaN?l+p}SH0a0-PK1$2w54FPRw-$!o0k+&Ja;QAEqqbm}yWlJ@}fF5z|e+IJQ&ASA_%BjnOtpZ<er~jK;*?~wW)57uhu-ZC;fw<w0`XGi|%cKO7e{p}QqYnL%uu{&89(eFIZj=C{t5_h?-Q=`z-c^g`&IoS;p3#H_hv?G2RuBDm*Wjj}N;tc7TX;326Q;KlL`0h5=f!AVx;*G;IDN}Uh-$2Ps+*%bEk?vwGB(K2Z>Im*pr^z`@f#)FH<V#2`*qS(nB4Wi>88dH6_Y0r47XEZwelQ&40w2*3_En8A(+HKenQMh#6);HpzY{(MO2$glu*-s^T#-G=J%*DJ!tj11e&?s>QsQ`Prc$<tc~N0`i>uU9_8#C;zIir<`>I?#Fe9HE|El{=Jb7!`e{?ldDfJo-c-L#G%-WZ{O1?+X^>y(D!}CMbq+JhZjtanZ)YT(;#mkFanC_8>$p4MMrPcbfUgJAIqs%$Yr_N_tn|kvC@!-6dQXZ4BD$_v4@OIrqKr(R{$Zs<377JLN4%Ie7^T;nqB_T2RR%XiP78YK1t|c8XM)$}lR4!g%^<k|TE98Y$@1JD5%E<yb40sUw125{b`Kc7_1>e{#CM>H{_KsOKRpm$tv}rp#6bJ3v7SfUuxDpbxJllZ1+2q{V{QBHN+{TYV5<K=p_o}5=mF;Z>%!CEC?Ceh!g0|7tmfcP&(v7k_f^_^4+uxK;Y0eY+6{jPo$RN6V>w7I^X2PIWFixE!bMsVGU_b9=JS#eDjr_p*oqzN!Sy<%=t_uza^Vaj%cy=DaI*C^M`PCL4J!!%c?_%o<L|lPdP&$`$9Wll5*m4Xt*4rX@>iTtga7N;_6cuWK3gObp|Eq|`Qv}jxd0Uss4@6<M?p!rH+?N-J-Jy^(Vi-{R!C*=g~jn0GB;&1UWl$1FYj3t9^lcapSg){oAOf`O{v=W)lX?a@XEaSs8&p_4Ai59R+1#MxrPdxP$4zqo}tc=d6Z&Q+?X&yJ~X&kk6&oK12s1j$L`#?l<Jz~<PIm9MQ&;l1E4ynX+0(|2of`mz<2*2%OZ(k!})whN_5+(Y}lLgi&#(XU%>Q<t*y>tP?rK!W&QG+FoS@Fd%P(*1pZHg#Owbj%>TPXj7P;0-g<~zU3(YwKOsMhTNUk(0SNam#7n;AvBdw&TfO&7C+xG5><XR_0919Lo#c&8@jPU()zPp@pmazB<;GgQv)W3v6>L<W&&(HC7lucRF)4{L3U%Zc_SU_TLlo3#vB9#<deo0@A@=jK3XQ~!QqE73v7v=C&PHx0dIw$rTq(bjA=b=5)58bXE>b;ORfm>38+g$}1}=`z<ms{cj=*=9%y^=e<cYu(F59C?W@wX8s8rJ;jtd%Ep1=lUlIeI-CYL>Gd5XQ{_t5oDeJ1Z%X8)e;&kDugs+r{Bi91fmv%(sONXE_97OJMTsMp-PS_eW1>9)ju8LGM2)mYYnj!Jg1nT6k>4d5h-ie46ONK^Bz4e}+eZfl^ef`17gDK6!@Yem6MBDt25lVoyot!s0GlaS;a{|3S;Oi5RC(uge(qn0GvK-9$ilC&8pRdwRR(O<85WEiFA=H}~=v!U?5Tz-ky4rkH_H~pp3E|n{dUVfWynq^4OJQ7qU)acxrPOdX(Nq@b$`m@+>7u{LOdNdCuTgFb0zq7f-1U*z&&&Qa9av{wwU&>g>(XBpH0GN3{4iK{CI?3RUP*VCf7sm-9D%eagE9d2%Gf_|ma<BZxh-W?kx$FQNW^*U-k5xnJr^f0$Rbd051`W33K%r%0=mzpa+eT}6#oJ&b5BjjaCE$IWI2dck)4;2krT{8(qEOxP<7{OX*PT{Fb=o6KA}DufC`R&k4ii3al2FBqh*p(Ao-a>^4$sQqI-6<gCss$Zgu*Yyhdm{<>Ws(C&1{JFZrT?VCV}t41ik$+>ke!F<*7eq98VUQCrd@Y)FNusYd>NV)aWSUP^M8;Rd1qfl<L!>Rr+vwI01CHN4cu`aIGYo=3l4>)v7#gG1F%*q|VL)|0*In<p*Mr??4k&Kvk9a+KVVM*=8P_BkB=0wIrMR(8ROcd3oc=VpDj4H6}4zEPp1j#uR7#cHNpcgTCC!*=I$RFM8WC;6e7i<g(Scay7_*VY3a*;+4kZD7;YkK{rL%3BOseuURH&xS7rcmn;s}<zd;V?a#Q$Y~HGcWv3@#*-K=Fo6Kp$wv}A4WzJsCFVjp^8k_(FhKPQ88;Jzy31>BjAxTq>5Ru5xgxk{N?jfd$x%)Z-T3)q{v_?$C&vy}K6xI)*I2;a*zKhk|gA7xN^KL$wFGPmsl+VkXdbiZ`61@<y_mt6r==sIxZo#F6Atu8LMqTqSSp`~ohM#F(Lhs7<Gpc6Dam|P&;$?!o0vDcpU~X+rU~DuS;`L(4_VjIr5qtKBs8Rwo9X;M;RS73IIDT|+TlxTW(q@YNP})H@^kFbFBGP(N93CC~|K6$j6D~kbn&T&j+r$mR01}X)D!J6{k|-_v16Y!hGAg)wlOfb38w6XYCJMqxlY_9X+1Sa8Hv+D>z@HN}-o+pGV+nO{7p}zp`+3&JJFIxhKf>ln4DR*~Iu?8g!nm!ieOm5D<x{^qmO%ZBK#(m0U`b>P>V(S2b-X2{pXfj%>m|#AGjB0k`(wxcz{Ceh=?HM|`Twi2+};QT>J&xCA447qxBehYaMu|BR8i>y!E=67ZyDgnj8fg9bb62Ts~7i3N*j6=E!@ch$J+}g<Sa|%Cu^W0zhaE=s2eDg&6gpDu@TO;3mkO>p3JY67Iyj{V#Zp$EX}^b+fvr5Zld$m0g0${C8a&3*Fu<s#}_G7aTeO4f1yWMtbJ~%-jgS7me-Gqsyo@i36{dNah?Ey^FZ7s<wbf{fd=g_s`1zqSYCza&WEh&en5C}Q$`$I#{zH7upm)`KE61?gJ`BLO=FgfgOPe-e6jAUViyo!9LjwK&~>?~db?u;2waxh;~%l64B_JzP!;gzly1PNgJb2Bv*h*5xO^@lLfyO#!EE07DT>w=Of0dE=OF!rH@1Rs_TxxO++{7&a7S=n8yLb#==SGOio`4mhu%OlvZ0JWY-V4}-#XXATxY_$rBP6^3C_!^QBas|Y@4|>ool`$`P%;2l5Q!bT$19cc3kVrk;oXnxHg%_9j8G|jLsi+LhK?C$dlw$XcB{(;Ym{_*d&TQ&@~zgzms>QcS~jPf7}g#{wMko5r-DpjPu6=PNc%Bw@-yFaT1$_XU09Vax)l)OsahS8l+{CfN2toj0ocioYD5Ux4rS5gVFl=VQYpWuaiAj_NgW=*mj9}J{+6&3dd7djUFfm-9{a>Nqvu$gua;gt@Uu5YimHQl!^(Knaj{cOJ$D2F4UysRUi{mfaFh4pH0wq&nEW`Ci8Rp^^$?*Hm8lq(n&c_N-CChI6ze48_r|D#GfMBt)d&-rJ)wwmB>#vT2Z0$jlZA(p7AVzj!S*aS4O^^*z<IME3NnvY#&^B!GD<#+xKGKLZT5rDqSxT5cbChY$%%@=I~W&3{?(m=Cj#yRAx)|V60_+VI0m*HXL3U5EcZ(MK>NJgOg7r0u6DaI|{URi|T?NixXhc)P)o(<KDq``u%}_K+191WGm*P4ZYj3mFfTcO7Y)X@qf&xoX%HGnF=fOT&m%7pHPR9TT0Ys^SaoHURB*1w$jlavR*pDjF%68>0~qDK7RmiNPFu2pSm*@_I}cea~uu5#4hiNn{SbCt4JoU`2#q{;U9**=`MR<Xd)FeHmv@mek_F5J^(v<oKV1kYz93!Bb`6M6`%nnbYH+kOrCxLZmDA_G9jBe?xl6bFvWH#3kHv35_LlHg_HwwK}l+Ejw6+e4BC7qm`2=e!>M2xSIG6%Vkg;&(ih?U&i5`^9AUIML_wPD8TCv<eZ6b8Z;#X<A!@oL0R$Iw1bE<#P`u9~PBhS;xMC6dghA6j44XDG4X;6yLd)WT5W?k$n~8D=RH*sL&CWV-m=r7&2WlHq-~|3Q#~fURdK>o>Az}}`&-61y)w6><W~}}Y-gBO6xii>wbpIZd+6KXAHt;~`nGy<U>Kc}o&Akr8r?>I*+Uforj>tg?9j0?QH`BQuI4ykAK>B0T(bxb7JZ&_+@+)4axzaF6kY1ROp%iFx34Osz$r^?JOzp-JJx2V(OUH*~`p%bSq@6s@MDz-iOaDhy&xy@)#HRY#Nkb*g_-fQstt@p26hg)1LBHI&nXjxeX1Zsc0pT(yuSGsy2B5uzzPxGxf83yUJ>Vz6Q+!!7Mb;iVs^`Is6sbCw?rK1GVMv)prEInu7YWw%cSUR!^X9Ph<W`KLL5dGtmVU1tfW`2SeMzw<Z~{rOpgYG1<$|gZfgu^9jQ$NkloJkBLOBNcJz62g-1Li1nw>M6eoS-d5>-81{sWxh;GG^D#&n#?#KP$b6xTc{$kON-gHP`y{6X7G<`SoOb&~5{2`Lb=(ipga;JeZ;QiH<|%&9t2>3G!?h(~zi4qN&;BcPJ2<(?C@X<Oa@M3hJTWwwB@K^2m$Q67q$pL(<;0cs-2R$db7Ad?dE2xMxVP_}Y;6)AoEHs1nkFF<U_PI(pvhSUwM$?#Sxi6T&LYW*;#ezJRj>z6=)uYNz*V^Q!DoQ~<&#3zzM*%MRUB`AVk373<)UaRJLj15ez`RU9f5{7l;L;M_1AIvHOA25%KSru#lHTgtk8cSA%LoNJ<M>A_azEVA&VBh?UHZk9}RN!VG913id4mzlv2tp-*?jjrT=pLstqcF9N2EHhZ0gQ|bW#$QnWmQ;tyi*O@Aq?8{iLq;`{)6wJpn`Wz9(hFzT9iK+{pO~+>JaHO5Yhj)Rts)kgUDk{2di3C%=8Bq$KZInvu>M%28<z%?*GQ($hmvq72W|Xf-=a1UsCuv%op!Yk06y%uDU4VY|UU|D3_^<IVA|nkKk(2he-#Dgu7IYQ4UT5ykHUj8alImUxZVNorEoXxw9v6R)=TPgL|HK@ktIF_;7>`AvFX&s1^$N9XL7pQ{s(wBvOs19K-b*cZ@k6KfwRpYe~wx1O<jBl=cBDg%tsXOk=|I^NeG-20+bd0^*AMuN#2wz5<@ftG{+^W0AB%vVH?1qZW&1aGrRY)%p0!R5up8JNvOEIf;*LxYh{;mOK1|g))7n=SSPk?Sk!%Ow#qhaMIq_8Y<rK6Tb=rK6MLh#J!GK+bLZD><hks4kUl+lSyYRiS%1WS9|M9){D|+N;1`WU*cpiaX7(*t5#TwzD=iDa%Fz1{JKKG1_R<thMsyWA|pz%%r^hs8V-*zC{<aN!~F4OBl?<H*03dss4|7~aS_S&XNm93%@zrFDF{;?jlOc!E~z!FP!IRsWI}CCdQC8@1$h~+hTW{ud*sX>*JEo96O<fx7#T3b<7*xi-&AA#uA|jc2q$tWsS|}Jg@)BbGly4B@SSdywq1Si6%^OX@<D|9dvWClPc%3TAtM6tlM*5VKttnkX(2v+ZA3-$ho=D+mp+4Il>ws5BB{<~mgYYq<_-gXvuP@Ktv$euM@#_PsL7Z<gT~|bS-4O$?k7HeO~};X@p_u$qW040d<Z~;BAp^I4DCMG(h*_RI(kMa5(P~`mXQ8a2C!M`r4L1kKvA$ex04!!41tOR4~R^5s#XX{fD33(^=~`Xl?;pdu(eiUNU0eZPBS4(mKVcc(LbVZ8-0HnyE(eSk#~{X@WHmVP1U6s3#_Fa;4uVLr!-PX>seTE;XqT!3_6#891;GUliEt`GlZnDL3$|?9RA*gF)8Ju^QbGPLZ~^7)N7Y!s#JfQLj*&3rQWY8G&rD3J@M0H1Hm_Db*k=$9T=S@sg#&5I@o-1hb63yNcr-(Q%^grX9Up!<+5ma?R7JHd146saff#G)dvu&poK5M$ycv`i3_Q74~|JgWmJ#)<hyH_aoeQ~lsj6RFm{bJFO@p@l76Qqr=P3Xn~p7m%_R!JWCMIH#Jf-{#r}CRmnh7j`w_3oCWAEviKVop>ezZYaX#Z^hzC+w_~_PJ8-bb9F5l%dYx6adUk^R$xo0g&&Metj9(_uRJ1r?%_9r^6B)|QvBI4Z*1g2>t9d5b7`*g2nu*b_v-5$YV*N(5bWgmXYB7d*Bol7Jds!WMOW6`jLDA+Ndv)60UUJ9pPB9v9JD=lmNSIJPTn#>t`(Xe@-hUMeGh*hD&@gxB_38aMArG3!CBlg~154f&Wo(vV1aKRr#-x(hGD1tJ2*Tl^8&RxtZ9<vbY#e}ztiOfbIvOpmpzOQuw2KDF=&r_VpPzG4WEvW86fy|Jw$I1q<Xp?xqq`+dnmC>rYL8{H9QspPs%m1aFGAf)BH+YFMzg67pzs%I0x7x5&oIz9Z&eoEx!p^>@)+JU_&cg_+Gd{@njw3qH8qHwb5{#BIaAh@1J!baps7yyfZeQNrsnEZ2-qHUvVg%<g4FMTJ7Likv#-<Q_?}er1plSM$LSo6_5Kp}L?>Yfn;0E4b*Dzq^VC>Ie_M+d#C?B)H3mo{ON?lS^^!H|vrBDU{q|Rd4wESlPV;GfLQgKb8sgK^Ced!luA0`SFd}-E8<Q*QZLa^q+slY)jRy$wKmN<H3+U{1ORyeY<U~jtl#~E(JubRF*eRkG~USS7Is1**9=u~&~8uBqS-}OUyg;Wv8Q`6}#=j^i$Z<xpjW?skY-^I(+*ffOd$jwuBEeJ?hFVS-x*g_N!G@vC72dGy@@QBiKE4O82QWWbw4S^}5LRoo1h1_z|B~DEB3SbIAmW(b|mtTAo6ADn0$?lc!dp30_@QQv%Q{QF?QjXrdc7=P#Z#zf=S<DeFsUI{ij0o652dOGs!z+3vrm}CXNrZl|NIUcafHna!`X7^BvO-jtK6WCC@%V@s#PA^s%2u=^3X>VUBI?y8H1V>G=P$NZPrJF8nDB)^Bd6kM9!mXGdsp+Jzd035ROjcGCsJ$(21Fa;%u%r!MFGvl0{>)!qjug{m`-zyy62LfK4oK)R)z5B<VH0+Ipo5KLX!?o(I_;y8>W1RNj=B{(DVB9Sw$-zGS$|qt>Ew(@v0}ET0d7auui8|;;8w%w=tJ7(yh)AyU)2Nx{p0=Z4PkC?2cU&z!~or_Kaxf8L)h7l>OgJ-~$T~h9I;4*x~_$sDTMQHu@{j-cS2XuqHtrFmcF_*)FoNs5;b6uVSH%tmVy2^lcVc{J99Z2giDPlF3I(aHd(Ef6C8Phdm>rf7daAt-h&<a~#JrLU>`JUEoepNWSu~B=H#dd}@V$J{O>?+9DxXGXq+6ut*2(_Z?U%JtxkPZGYphQfRF~wk{X$+<2y;SzK?==W}cJ=o5?mkzL@O@HRlQ?aAP#(JLc)E<q*N*Fl}z2X>i_=jd7n`MKbb%XBY$O}<)z1*0KHLW{Ny4AHt<dzd3QFCKD@N;}r&G3fY(^DrFQwz@0$eq;{kT}~$0KrGS6pnIkuefC810aC9q!X+1*sZ;_c%Ak6mm-XgI?~?+&ULBL~o=vh<h@4~V^!XrQEt5B>f>6f5DLL(ot`)%Z->Fl8k4W@x%*n=^>{-+y)w@u_e=@R|pl!y=;Qa-4Q74G#ddBB4r=TK3$SqzGi4`<))!G467)13cZmRKcGKxVP=(c#{T)HOHykcuoXe_e~7>lHm-uFvuK1Z=$LaS?ul$NeY@-@S8gi{y8I!=jgL4zAu^n5hKCXQWwSsbPCZq}zCqR_8p@R9{}on{m-2t9v|T_4O;8K8XCpB4E~1r0DfDH@WVL4_&O;_+S)!b_cOTq6v8W*R6c>G0D8Sg|uHKHhxeaXb72oUv2~eclVciNcHuFgUK*#(yvtNWCeri3E$M5D{~Iup2{cDw;&?=U7QRQGF7}8c`LL0)Sz^>7BcjVH9#?r4$A*8v^zk0iJpsfHX`mz`%Bi*)#qgU`9Ty3Jp#f#8YMJHi=mRo7aQs50+P22^juhvx_F6co}|CBJ`OHhK7P0kG9bIp`KU+rgB*wjAdG&81Xwi;5L#4X70s0Uz+%VsXpwSdnm~qmnU)c^g-Ivu-Z+~{Aan5h|fSbO=kX`R8%2&!HUZeQS7!A2;CIqj8vn}NJ(NU4i{(ZfeO6a)w9gbnqIwH?*?L%8ASGvtU46%A+IEUHwn;HH5$}ZFrQ!vR~;L!LQyaX)^vi*KTcbI_rC1=5*k%ji`r*&Ht{iek^3b?_>&PT8J`0W$pH-KTDMyTLri>^qI$!u__gzq#|fiO$JS-ERa#T=a=!brTdZgez!Q7Ye9PYK=|jPE$iB`vF}vsq$Ox%Y#{_Y(1*Mn-q`$NT*`QdH_~(gA8|8(LHHqR2PT)}m{{Jp=JZmb#1c|b;)i$^v>=AD+;b*AG*D;iKl8I}7Xwb>E!IM5XiaUF^^U^HD;E~0pr}x)o1|F8zl4>sW>D)At5=;&Rw^@H_8oPs6!dMCZ>n4EHE!eB=ZS|&DD@^KM_PLzR0ikZIa$)NdM1Y`|6Q#I6C6EH+b7arkVr`^f_|kj&8Wvq_76x-Cf<O6~nKe_JtL3ERqmuA7H!|+-7<~|_5DFB*kh#BFN*B#>l38$QaEED8W@=N8$bsySBk?a6$6y<ti*kW-0)9c{2GdYQtf#}lkY3uRGdgwj2M!A4k`L!+czN%4LXE*De>f2eeSnF+^oUr}3<?w<kd?em?H{9nc1r56z2aBqHa*t^?>MfBd2LT@sGX{JAb>?T<m}X5^)Cki!+14n8%z%LNJ+@#aiO6M)SRw;w$0*}c{#%zLN|!Z^f3_$lE4zDcVGG}D-^VMG=;*qsRWM%p^E&Z_4(XMZ*UurKX`~+R`R2k5^y?q{Uu=&+|j$1#P83$-lO2ny8^;4O+fxVo_wSm7B*hBI*Na1yx03PtPe)b%hB9P3ozETd+V8#ROQIQzRPab&_74V@KG+5S0<Fmje7FAsYHV_SlL_iXS{Pp#*K%bL6OJRd+ZA3`XKjpLqCA%S9}RivF=*7wu!@ndSs{Lb(jKwbbmRzlI_P1#|pePtu%mII|a7W3y8V%2mJ0pL&}B!tG>nFS+(^7Np?fNzPNnJ8drf@aVZ6@EFmi)sLhc9m!tG@1m~0?3(poMNjcT%pvYk?lCmGi;``~#p=Qt4)N!x8yD^{jUsk^wa-cl|{M}z&dz9%Te;my5^t(y#FSp^Ns-%+KvAs+3!g{i#4!DPI@D>Rg-rmJRWYj6jiURb-`JHIg#YlWK5)M2nOsEfOFH%r(qQus^{j_}At)&<vI(F9{W6{&PGhl5#xb>tNOu^!O>ZjdU^^va<MJ8peiS#(AhJb@#3og~194W(^K^WDE<5Nzc13-<s<_D-FN1UADc*oJxE;$+y;jW}^RPnMg<Mu1Ef#*D3#T<LDQE`-9a|;F8sQ?Tnh<habAJP{V+;bIhi}4KBH(3wJNLXxyswsy$Sl{m{%<DgDEQ_gtj1r6g_LMKEc-+xiMomR#A(5H?x`T-HO1us67f_WbqH7G?U;p8$2}ow+o@5@#TALdr54eX->1&};2wT_7LW5OkeiJ}4fw*EfB$_eKUAZ&l+ic(V?rsXud+L*ec73KALo}S3U#{QJG2Mb-CKv!4(CbZF0|=fX5dQjsaThLjxKNu*LqiLmGs_?A|IQMkPzDPGs5nBEvU3JO^c?(Z>oNf&W-$Oysp_~^8uDC$9p8T4ZLu0omQM-U<mN#H$s#2#21G#w2Z6QEskNF}oaXK9rEw^WIs$8;b^Yg3hc$C3H_46nUeC@QA25-N7TCUz(z(z<Y`e5knC~VR8#bi<6WaetvQMs(LJ*&eGpj1XP7+7s^C2>x&e=gS-nqJL+^+@*EXWN*hdp$CCc_nz#kdo4rXL@TEQX08tdPDZ<8$^&uv(8Z9@lY)7!atFa1m!_<MG1=k7RK}ce=)5@YigQcSU3`>Yj2%r7l2kFxfT-PLMSqES#Me7cjrk6c9ILM9f}UIzWPjl1GECDnbN)K@e~O+NI+Ji0LG1fG%vU;aGXh=tak&_4Bge8Abks^|K&kc~sskSZ2Ola!H@?WD!e?n%`;6fu?|jnYZ~`5RPUR@>)wo7T1Pj<zAS_olC<Xd+E(1VU8IJm4ccbE!c68CxaOS!L3>lo+^n7CS7-05n_)x>{{qrOC}K>M!VU!#l&jR0{k_{+*ddZ;1@QfMir}iycpDCD8G*RmXwcF_!H$|t>(@g!21nRuFQXo9LBEi87L%q^yr_w*pUiG8S9;;4lZA_9r`miLqw_M`%F-y{u3Vvx73FWL#-p+`aOt353?$?*V**T^S540DCS`+MqiJaABrj9N!>)d+Vhh5_8_lCwSx9i?9jm9O@{a$#<i4|;wq3f1~gQ*6DW>N3XNx?V<_LldT;OBLxn2iz(427#oquo>_%2lPu&do3Auj{WQe7h=6E<7j!!Y!?^)f#QUgw-^1mn``^ZD4)>R%)e_bI40X~`jmPeGytYouxrE}G&`IBSNBpC*3Sc)M8dx0<G({smCFw@g5{#Pg^b<Ut+EO+>C?kfW7N4sY1BkXYD^xd(ygrmgPArXl)2tHkV21rPaz3JCx@ucHD>N>#{V13A@Z-{GO|J&kPij!pLV_E5)K^){OMHJ(Y+b&}Gw4NHB3MFHTwrlyC9H&eZ1v>D)Qvp<$;=To7NLuGD%43N%gi@91uY47?HwCotyFp+{b}B)oQa2-;G?Rb>=|9#(5AB73cV{gWW5@ShhqBa?yH3%pmQ^*I+6E@OG&kOpfHY-Iny{OL^9f%I$%_TdgVG#UnySiyVJOcu=8No|70?n@L~MZJ>FtD?ZK3&z|NN?URKdXeD1ktwW6_o|O5B5_<0XrHz0$9yk(;?v(hXR9$}t+jfiYRf`4Gxj0k0W^TF-D{9B$*aMCd6W!!}C?D7Ao7WrQa5H&PnLWDTz;cbn`F*95HOYn6AH)^PUd;4-31|1QD3C}@3u%?f3pa>k^B*^7>Dw4ad22vM;S88d3S%0P13Ur>s{@EC)AGzz=vs7oRB%e1_H-JmfS?fm(1<{asi9$dvyht9$|7}d%uchYM*CWJ6*E^3>N4}Od{St<f~$j~bk#9f7TJ<kygRYE}(-xtmH9@%E8H$qnd9X&x@x3r4`n><CQoLnR3ZSA7Ow?)|iWps_<0`SW{stI&~u^CUB^Blh+4#7B<ydiG;okm~bkPh&&v&}$kJlno%Psy%6H9jxVJ;lAmUF*3^oP#C0mD~*eXU<{jfkEyN6xaDmn&`_DJu6DePEs(8Xsc!K^$n}Z&Du&ZlKgnDff`|`L|U=*6=vN_EsN)OQioYXuL2z5LioTCa9jmOFebaT;q9Yt<xQWJm>`x~JMtOR64EsrEb`u*JcM7W{~?#DPhr<n=3r0sQ1{!?`CuQjo)&oHuctK3X_BpaSSSNJzQ6-hmDWE#N=4054blQqpOK7tu1@tmpUvuQKvAPkiu&NfjUhGHLyeH41BZzK6HmYhmcJxVQ2<S3EhCOJx@+v&>cfpUztdC)*|NNqGQ#O$CKlvGN@O7+F!RxjAKdf4@+`TP5IanBzynL=L&}WI{7DPlOmnMnYuSxxoqe;rWCNry*o~+MQ9Qt`8yk}lfoozl=}qL9fG0^drI~}EO*0JoX$?`SyF3E|J0l!OMdRKuOCFfhH3@b&sc(}3O$tsO0?0sM-&opr$S0QOE6q7K>yp2)U0-tiBL>&w1T=N;DhaD$g7os5H$ktvb?A3R1f6TXX53j*zcu9_h9BE5_&(~jcSn$}wfH(+LpJ~R9QfD0_h0mB_c&W@Vf_j6A27BsX*+nVb>+f0EUA@MW*L-TR@lt1>XN%|8uHZ)U$jyhv6##;{N>Ubv4w!!BjtQv#7?z`k75tMX>RMv_FY)o8fwF;cZsoDYb-+r#0nMKP=PM;C!`|053R(+0So-BZ}sm3>q@MG3@UXdtaB8K1H0{+4zyt;@-8sRbvCLv&oEyE<3@+W6FuUi^Xkr6&}Q9U&x|+Hj3xsJLB<W&Vww>`Bq4NYv-~xPgNqAhWXvaGnv9HktHbh8{eIcj>?=kP5)I+Yp=7g_^CVC;Q?6RP(i%gv4`T1^H53aV`Pfg`#-mxEt=XOOaF|$`ZsV`Sa`Ld`dpMAzx3K`P@qXE<1BVpS;zXt{%^349!rujy8o&VEiUwn+-b25*_0P9MrWOf+&_@eQm$L_~1(YPr47VM$ed6B1=XVl7vrZ`v0cs?F!}M`(HOcEKdp-y3X#-3UvU(p7TQ4lbEYE&>+L7401Vc!|_0#|a1tA-~D&`N8qUn&h_)Y2=AJ1iK#`9JJqe;ozC$FM3Uf>4o{jyqDJ;M*@=%{6(0Gxz%NBJk;D5=-hmAY=ZhKpeSdcPxH>d`3#lyb{QeW{|d(zaFH%KD#}3~{vd+R2<y-PhLVr0YkTK&DrC`hz?5uiRJVdnfeY%*Rt7pu3(Dc>$DvY0v8Va0aZ94@-A>AUW`cNpee>zZ8mkRLebSNvVrFal5=n=USwQOUafvD}hMF@%HEQZfDQM<E}YQfJ<|3j_ge)1#DY4CW~2HnPzE(`q=}x1muNVdaSM5id5BheotC4C<HJEJh2zBE<$}Ml6jMzpekrKQjEdSeH#)c32&VwZEJx^9vYN6HV4I|6&|==t!C4xphSn%e!L*>CPjDbmgFCM8|lX~uj}=_HaBl6*C#32C#*mLy?vRZ4?rC>OQ{#k!HTj2uIVVgE8rLNYn1epB0NQ#YIxg29s4`yEf!Hb>1bfx=qYtvLB0pk&Js@S);MN}Dm@CTS|v`%A1;3R)Img(wgGUJmVj&V2t|-5ssYBUAM;$?W{PUpj31+As{8Z)Lgb7LrbwM}QTV}MCuJfVXfhoW7O|dV$tJvZuA&+KDfm<Ou-=AHB5EDNH0rp<K3XWV6b4XcFR-7`%%0+sf!j+Lz!39|!E`xL{I+6s$4$L$T#`L>f@aNRv0Ck;@{H3#lCy`>0`LH6fW{!j$d^^tUnNj5$MK*_L!%GGH~M-)hTXc}h}(rpt>0dWpydk2bv}?*VG%)S1*<Jz#ogPoq}hI%RukvFJqe)R$ZdDfV?9jyn?SNFyLQUwWxo7Tnc;xdm^ZxQJ$49*EL6+~BSR7O3k`Ck?bzN))N80G9@UiaiUX0ZV#3Ykdtdi)I^1K^!khZPN+Y1*SB6T$u1VmWB?lkSAI25SU6Ld3wZ-?&Xm}--fKo~>2^qI$as2zsK3$g*TkOwTOql?`OkDz``#)ZZT)h2j^@(gfW{SSmEr!if+835BNI;Af3EF}lge`irp$Snh=&LmGs3_}q(NkM|hV0dh?K3S1-`V68iz>}F<%R<uOA{pstm?z1bPKfhllTEA(<_yBMI&xXR??%J#XO)}FdGxJsmtE(9T}1K$Y+df6q%&>wo<#jB+x^lCqFbv$B+9qQB8P$FMR9uYAiR20@maJ-Y<Rc_Srh5$$8vNuC_oQr>asg)n!6)cu0A#v$SRxUCd~Bc+2j4GOy8g7d03%g^Q$(bc?JXw-wQB>`3f|3cBKw_xIGL4_??KnnYio6>SnDfTnUu7+DO>w}~YyR|8UlAWRQ3{=70N6$JQ0Wbf&o$a|ree8?9@EX{#Jn#C?p7-`O*WFfxcS}$$Dqm!kgB$9Jq5vh92cK9JVJP;r?X{UfU89F?w)8~_~mFI4j$`_KbRbs+fL9>{EY3SPx^e`3W>(CUgpTX^e{fMWyX%vLTy?XBpPQraCo1tNgHDaG{NxP(M`-sH&IVmI;7msh+?ASsc?3hk08Jl1Ahz-!bOA}Uo`q5d-3v?n?|14AB!*B~<Akl5Mjd9XJOPVo2BuJUr86|AbSID6(XK^G1>_StZCEfpV7Hkj;zz3=bRMxjvLv%&<q`(-wRBBPDv}hQokhbHIsFED+bYUCh7+EGj#!%64x81dEN$dIRX)g+lQ-7}$#yx4KD#X|ax0_!1Un%u_RFeX6_Pk4=_*r!SMn2eW6{1APS#nmTAQ?51klcGT1bGumh#+QxKj9*uNpac)F`&ulEb^*ZH`Xk!3hW?(l;QziI8%(N<s%<H+2<yn@rO^-0rNL!DXDG;s6-^B4q%Fz__M_0Q*`u|L^%=CH{s62ECm0QGS-s1Vciu@DR0ybqx1(#j%9OPD%^G&_y=JlWH^VA3HGV?7}GTH45_KkV~~<r#m~ee?mA8iD(|pkeShBM54x`v=NLcv=A88;D&&Y^geR3iUh<;$B^<TzA!?A>tF~rO)s0DENWHUOq&qTGUU-3OPNFGK^yu9$+qzPr_q_i<MkLQ)?<sNQafEAx%)^JN=|(IHjlX%_2}oPwQ|D8qUz8Yf5x>!Dm#On9M6A%1L662TELJZhzOr)Zf>4tES6zN%PQt<1dht;|=rtn#<*%3%$_YQKuIXwoeL01yAPdT|jJDAV^eAyPmJp|!f=gm!A=|jTnRKy)=>p`<*MOTr4vS6JSSs)sMcB|?g<gDV*LQkqt99xs__--M6sy@Cw!&C2Un?a@jGK(YQ(suN63lXex$ZB!xsKOUp_RsdRo<5(^=Yp$VQPBL)4NhElS$ePU!8~&EYU6tAPosg^;ha`EeV=9?(5<_UjR70Q%jfPkfQgGCJF%uhbx7wOa?9OwgCZ*pPdH}U%L)TqLAEILOgL}qXn)s?ox3$sB_*ZYd}(%Z0#9cAvA8*mn?vgl*t5&$1o9d2FTe!sbHR16I?3Kb5$tC6M0&T!3><31qBAAE9K3{u4aA{VsoGjF31OQj;rpaQ?G;wGj%(wbSLbNO_BV-I;K5JX~IW8U&g+mFt5-@181Bhh{HjHlHkim!yH+@3^mRB8$Q{37&aoWE=kRH;y~t>OcENMLvK22Yzy^C@y4HRkd9c4^WYbb+gVn=YkhRlo-Ix-X^R6(ygk5nw0EA&BLX-`bZW1yiG+szi%EXnM$EPF@>)pCeOYo*j;P0&CQ2&Xj~sZ8BfvTzBN|)C8xuyyybw6gVz1qQMNk0CTEu<4paUiB`1N)e!-w$)er#^h0yi;`jZ{oU3}>M)e8QyV0)rtA>5weGZ#Kj6AH#}~2mI__#Ry5L%b^Z?tk`#(IlY-n(R49)e0toL341fjR&`}FnXVYheT<JdgBwUmXT&>#igYv!b83yM`AE@r*NFLd!>PoV9%oQC)iya>%*Z``N+TcJ^F}GY0Sd7Kw;sy2$8Qfoj?FC{ZJ|m|A{%ndv;VU%E*>BvHzE85xnX$Ux&V25=1N_N9~M=?15O;?a2IzYXcDpa7a=Pp_{GBXwxR8!#xJ^1&}veNZcJO8)DMUEe8uYy`ai`;Hps3?uWE0pxLqN9wHds7H3-KWVBUE-O8Y^OHO#124q>+L(m4+?XAyMa=g&CdTW*Motj!DWxNj2O9ZCCr0Az16*xtkYM!f*oZ4eJ(Y<~<0EC2cW;+uNfuu3vta;gWx6u~2{Em|48+EIO%YKK0cJ?~StpalG_P`hR@9}qZhwYX@TJlhY>*Wds$$Vg~yD5<1HV_*puS2nE8q#weOpOrg<?-pG@wM9bPr&gKl{|D#~G)MeCXjEOf9v3IOpYw#k@uyl0ua$2EHxzB3?7;L~tF?RueLj>6spcXX_V}52_Cg>@Gx-lcaMl~=;qY7I?L>Jb#K7OaEyhA+4k*due<b@*PQIDrQj`R_@leGx;Uk-g`k-j%e;IRhxyk;DAShnxQOu>sYHR0;jnz%?#7Iod0{T%!H$yN<HR-^>Ks#sVqYERD6a!dQ+qm7YjYb-uZ)+ZUgkcUll#KPi{;S#_mJsqxYm=pvQc5YMY;vbfgdEoz6chqg0%8Mr18)PXZFMoz9j`y#e;u>A`Px$#>o0Zf)5JVPN6y35zj&7s-xm|{FYofwwK;XAdio(F9=i7{GApia&STxRxPEgbzvs$!G+gM3zI&<P|E!ML$(Y=ym#qKFp4iBqcz1_>>WGZV=xez*bzRU9L52<(2qI8K(KUJXUBpsEuD0r}ZsdC+A<l6UJWm1)l{R2l#*mT|%kFE@b#G~BA{<nBaAY9Rz|c{-XhaG`o{zqwmeWsvo`|In3J^GmGLwofMQK#>FtLCE)jbadSA5R|4H^tAfMCJEq5=UI3siwB)C2|*sP8Tnm)-S?0l|d{3{px``dUmeK|Kg~C=%ud51I`tr=+#q08eD1!1I6rWFi7!3`h~U&KIXGUl+jv4OoqUfVv~0SkD9nTr&p)hLo{H4+;m)WIdDA;gQy(OGPwvtb~CPNe`Z74m4odi=^9=FfcHZUNnLsxywXeoQb4}q|w11KZPkNr9lgm#&04$5iC|901U<BKt`3sGM+GwUt+uoOrPVC%;T{z39-i##V60oSeOT9Iq!y8g1=Rpe0x)+6S^ecL^Zlt))IEAWc^NdYp3hObGs_nsa~CoeYh0;F~FWbN24JzS2oESE?ccM4hnnYqWa%#MBMyKhpwo$tQAY8g3L*ip@g%xKJs-->pFx`1o`r}TEv8r`(A2_po^-zR0}fRMIbI90TbW_SsE+=Sx6!llaiLs{o83es}0IGoT|1jbwiboPDyNo;;N@-8YD6|HYUyPM|s#wUwxvX`ChBMyHnf8t?<;LD%5B;9ZzNZdGulUp`j)*kwAPtG@lGIDn<49k)`5ji+f?aPN_5{HjBPcYfLVTGfXuomkN@`WTH>TDXm!WlwtegTbHcKGz%@EI>+1)k`TKuSD<U{NOdcgF6NIasP2)CD*hrUN)Hk87OuQoq7a#s*d1+gDXZ2tJ>?HUA6een!r7_IkI6jHzylf6@XGy3B>NGj$A_l2_RP$Faf0!z;#AE(#Qw_X_3o`&ZMA&YGV>HyeL6bp&FXFu(H?WzHuiFwCE6-ViePYY&_F_x_NvgSdbKu%mzRvTbQ8BOtD)l|tM%@YTIUL#k5h@{+I(PaI-3nf=7MFguw248L4tyMlFf<GB|^PURe?h}tU~4@g!?0T07138yb$*50)_<**=>GyJWGWIE9+{>^Axdw1cC?7BWdYno+IYGW<Sl12Knqx!A5gv39p^|jij%p9M5Rzv938MaVZ*q<*nCKhboa)u(`cNYEjFr#mk4umKsm`BtEP`S}8zOF}BP6>cOt?3MVO<jiys&(oxixTTMLGTHgJ>tK{3`-oL&?dKekes&EB4I8ZGe2Z#RUG3s1$6I<6ewyl*ySbF#IKYiNStWQp9(pP>?td&QhLBWO1VtqW`^WIj+RNdm2iO{h*MZ<Y8aJ1@f8b28<zVE-*JNiQVrmQSVOujtq<+&hcR>v0qQ8Xf}5Es>PHxCH54@(EcGDs4JVepxFLPGE^uXBx%;6$v9QW*{%BG1JIMY4^@p{Q`q#zymOOiZw=3RvN>j0L<9B2h$Kt}xQ6dzP-sK#;6RLe)4E?k=K%wIn;SczKaw7V&+$i`lpRG*|#yU=b>ET^@$A8I~OPZV>w-Jxm;2YSs=LLhNZE!Nrr=eY`%6GSc;VX_xIP*odIbE$KT>al4k7)h&!9=Ix1uhe>0=z#tDEC?_Fxpy)#Y4;~%~k`58q%e51?U0p>|f()a3@UWE2*F^WQRFg5$#78^KG7h}*!h2;ODA=aeNNW{m8(#B<cZ;ep>Dp4oIM()&36-jedZw>ia&4th-MTz=svZ>xWf7G`<Jqj@wZ`h2j$BKOltk6Vw#E-d+dHM7avc=113M<D6q*wgC}7GC!w$O+!@$76Ncxde4Nk7E^6gYg`fJshsJtm48vmm(!8Y6j8ZbN$g#?iV5IQV`n52{;@j+Re5GJGY_}~!|={2R%lgNZzQvpL@GDG2DW{tBzFdqtoGdU0^Wi$seSs>_SEOas`w3z^TG9XFA^K^7Lcp|V0AsLB*1Q(Hz5XnOZvYrG83!V%O9hk48qQM3YRe%MOOeSIPlN@+(VUCyvCNwafkmuvW(o$~3Y!=?Fd;<YO1M?xHc_pg107wKH85+A(nq(FT;k@2MU-Z*<S3kY{MZAUTzU=u{;_~&+b4Oh3u>X2-sq-J7rr)mrYF%?a-1KMnm5P~osqWrOoAK{Zz0-YRJ}!IS+U39a`P>=Tu3;{AsxH5)W9KjJU!ACly$+S11F!f(92HTq;xwVWU<E>WNya|RO=pBqmBYm=TrbIKjg8~!MKk~cO1Hab>6oWTc{pbtVK;G_jLCxwW9z|vEF*GvaTP8UICv5~&xI>rab{mg)hl>;_hOGKDiwuR<k0uU5xT!<aaQDoq2A|8Mhf{wFT0=MVs%a|1&D<cl1TfvKR;=bNso~QO25Ag<Q3b6rsm(|DkjgSEkj{-dQQnWxPcRvtM*W(twcmywOzdw8J-Cx2Z&I`&Zk7eKZyicX5-}ekH5N6E8TocRf27)>4>RReRX|Wwn5P}WR>?9t@KPj3n$|S{@kvRsnIT~Vw9_~q8F`bq{j1tLeZ2aN=XVfIhiC>u5b!9L68HLSIPP~kP1O~NoZfyD(W??AmuKUm}oSV@6=Vc6-9%kZN(}j$v{A>%@AwkUs;P^7TUCMNC@N)ZB&7x%VPG&ulTO?f<8*9!WW1c`bug=uZn%w=-(THB93&GPM&6y(d4pYx?aPZ_KBMD{jIC!ni_o<n+(=-C!g`paZGn*<X+D(j4i!A=RXx+A+oD$LYT*&GE484k2*Ud5FaoaDbd!^b26TLG7}hzZ%T5`NJ@pI>sxeRSNYq!7g2pdg@HxI1wzGQ0SgGw<?;Z+g9jG~6^jTDEF=#WI9O0ofCLnfNT7=Ziv^Vj&;S}Vh!|WHfF3{!L|80<KmZ7m0Wh$5Ab~6-NG3?Ii0}ZKP=OXWcu;^##R9TG3`i~!3<42gV8P%)g9Z@;70Ch@)u18)Km;VQfFOY+mk10N<f)1ND(zPO?T*Z97&X;irEDxtR{XZh72Nuq`xK2kx65`tbG~)mW|c^bIrTbv*PtWWMt(l%gYK-p+q1;$ZnyN-n41s11(BV@q$PRRHJ+!vn5o<nE_(3r*z(HnnFs6JkU>wb%DW@S)!)k)?~w8m8WTtH0a3cztd~p}Yzm)aOOldiP>zk9*qtFtXXkhBRMQI5#fTO4Mb4*eJj?4&55p~QM7`B(7*H$NO`(o1(d$KguIcR^zn=y~<3%FLv1Ho&0UejJKv|5;2@b0O8WdgENX!<aQh1qJ$hLQ?Z7JodZX&X$KWiNOOxAY_$EJjn2gAjNyi`~$3Gb4ggvSi7O-`k3`>pIYQ?;_kRLi~{w<7a9&w~m!8rDh$uEboMxcL|j9n3L|yvf-+@)2n~It#DHS3nq}WGqdnVzF><MIq&U&WDbjR{=;f!OqtOxqo-JR9bm2z7G3g#1%|ei4xAL<{S;FosEd6zIb7)YseBcsVM3Gg9c|~H5{fDwdA9v)7>P6<78w?%VENSgKeZ==>C%WM1nTy-F~dsn4b$1oot7;LbKzXjt$02CE|Q+&R4=u;c(m~zNmbbjR!9WPt$2~qLG?i*Pui)_i#KiD0E`tp_`E;oH;%+9wAI-4(Q9z(_HCNHg=CAXKCt_FkgANI2A;L;R5zCGDjX||E_*8j>m=R_nAWzxn`x}QsmFeO#gSzS=E%99T0mr@gZ-|`<|Ej!gDZhA$l@5nYU-V*7y~sRvw{b&9p~5<a>_9rb&Bu*q(OcEY&*e7v_CSv~dlhAYH0Hh+eZ{%kj`Qy0O3HUDTU2Nzath%{7in;b7};p2x8oa%*GWChb=~s@oo>MO3OukCP@&132MOfWR1t#D_l}A|zdvyE#Fj7p{JET~~gK+s#7BnCOnRaw~Oqee}hY+{yfdvX_jDiIE<LFFE4XYPOg*`M$j?=?nzK*}Vp2(vGUdjIVmVRwB&T<FI?iQ`sC7J8LdK`!7OFypTDqCHnJAd>mMYc6Cp`SA<!C*{B{>y>4S_rtT}NDou0>W@9axx|kAA-Ee-L?YSn$U`#{3XZLx#!WA2aZoTVV>0PgN(gvlEFCQDpy?xmDu+7b?mHTT-ZFLUHZJ#=K>e>aVrMJ^{9Zw5cca^u@qev~>ui>YW_F8{&zb`ZT^K7HBv6n~AZ>~MzxJE_9q!Vp*h!^}!)9vFE!6)>73iIwH-p~(~V|KyxT60-XdvSNQQybK<5sdkJ1c}dYoi#ONPF=dF?vn#kG4^oqP3+RPFI9%-&>fXQWk5=T<{l0bhr)T_fdtpDZfxsPFE^B~w-!BKUVB<k^(G#SJsuAR1q8-q^(>WxiGZL$`E?U0k(S*xduV&?yfAm1iGktkx|wI0)Gt%BFf8AzkX(HoDG4qj7)S~rX&{Nfz(rz-5MdRX_o<+I7a=A|O#_}#s1#Ldm9Z-TBmn@!KmZsRl!@dafjAncd7Q={<Uz{TicjRTFe#pCn2vG=0z(QA41fRv0Du6MZ<SC)_QK;&H;kdq&4d6*Q-I?TjWd20*$m$m+~6RwD>IiJjg8@pFiX<Ng@&Sl!4p%JwZKA%GEz*!WwDr%i0t37hXEQrDou)gPHxMCgc#yv#^TlC!2*y+d3*8c&3|q%c96a9zigs|O0%a>941!5{T^j~)S&HVeZ)7K7KE6P{7l~fMCSA6WRBb(bPLlO3%*!m0%4JuRKu~@Q_a1Ii^lejdizdPz=aq<9nF$QlEd9ae$NBnt7EidJrv;6!7T;?X}FneIeBk&OvC1VP!J@+b;H>&u|Z>&cv0Mz7}83~vT}zR&~rXYY9CUsW$4^G&oVZs!z%1TRB`EzQ$QPj$>us>r8Y*m5cE~u1u~#==?4c&*#td;pj|)yL<fbUhKRN*yrt899?k`nJ=SQ<7;~QKu}DE_wl)Ugbw)|bb(2F|t{U6D;G}lOs-1Y?w|Ml^9pa<O>^*9OhDu5PR-+}!pj%m!T7bjlMoQ4)4upe&Q|9a58Zn9_w|WeQ8>jYJKnPIbW^v?up*6L2Z(Sn0hj>cE72Gcf0`vn~1y7~@saT)=dm`M!^&I$2ck(mgmshKKdImD$-EBaglrPFRG2%?3QAr2QZn*lsJpV};DLybrltMc51?hsi3PmQ+bF&gL^9>bRPl!PyP{Lpb0MvLmew-1~KM`R=>WKgE(B5?MjKLF<A=T4tV9(+!a3OD3CdO2qx#uD%AV~?QvIfja3hMiRvmXrz*}7UAVYE$6Ps2RZ>j0ls+7*t`6<XU>hQ4XuW(`<7b>fqWN;Sv6?GKkIdqgd{UnGMKmT;1C<BKkxuvq2Vb2<5?+IDjEx&kjMyhe}C=fiyU6Nbz!7VPr0LW-80#UWSJphFx2Y5B@Mprd8XE755>57Ax`h=iIq#4Jz}2Rx-LmNa_dfoxZ*-+jFG)9N-1qC~px*QE(q26jb02Nl)#EH!movlB!5;6XvpCzABR7igkii+{*8e7Bi;Wo0+3(rfm^fE-CM#_I(h6cxxN4<_=BZi&v0E&@Xg%#7jyx;tM}_oes+1UdL+zuJc@{NU})i)7tBQ$t;8CbcdSzcLs<e<QEFz&UkDFaiIUe9b-V)_TfruT;kyz;xDZ-<GkKc@;-xPtSCiy|@xA#pJUBI{#5__zb@@>S3s!q<$IoeUA5`g1ov<_=Gk?dz4&QqDL$Cjkl9>Qayi!B3(;@yvgL_R-kGyr)cP@hPk;EqP&T{6v|hC!h#}cgV_x&7p;8w*n(k@&Z7rOY4#JXMLA@FRjy$-fQ3ptXuY>l8CN6Gr4JaMnHVu>VSO4g?FRnp0p*WbBEjSjdZ-#JLjUsa|4!a7U%bpiMgHo!6~gON0ILUw^DG&{^lpQSM@Kx<=c1V|#u`Ni{i(-4LFkT?TKxCr0!$6l-q2u%nn;l@Bl#{VfoYn!a#h6H537PgjMB&*Js+DDLP7c@x*(m8l+Y<MkF3%kBCCtU`=H27TNnOOFN|2~<V!RWGzQM40~&!$D^#TIqVqmr7%c^OuNpR_d+-6t72HbKxvMzmxvQH<quM!N0P2Oq)L3&m2va{|)=(=572&lwkxPXY4PNvcyH02^vOpY=p1l%eE*_0;plBeVsB=caO^X<PaiKxm&bm34!S5<)f2B!T;JGqdwNqBZmv1_877A(k&Y{WqB#U@#Bo~8<5(%##Bz5)aFC@9YHJdhq!gy`sW;}?AcXRaGmIPT#C#6I<Dj8#?cS$ln!ftD8v0s2lA}~w<BKmak_@=D6AqCybQ^tgJkO3mUc%ct#$Ha)G`nVXyg5uKR@7Ox@n2eKmR*J;<L1nX3H6ohXDr=T%e;r|6{Z)P4-5o5KD*4~q!KiNunKUQ_sFBhz-<j;Iwz~eRj1@Pr72Jt<w)TGrmNKr03Ke4uuK!S^MA5s`T|;zuVJBO%2b^Gs?youqZg6L^&LM<Lz%-=X>ad?|;ENw?NgT-tk^ICTk*|k1`x+=7!p#;mvPNQ%Geb+8op^tYls8w?zWk7U2%A46hgs3%MZp58kIGIa-YUTr)8I2ojLKz*7&a}~`LTah6P=W)Rf7<FOP^Bm^xUZW%wsfk`KJ6I4YTLJRlc)N1Gks$t-?(z7KKh$4~Y1lN^jybXRD<45laf!`P?Wvk1U!fG;NWMOMi%f)jcRCZwPMDl<{EHoFOy+!HmeDA+|w)fiq#raCYLP=;1AxMH;)u{TlK#(da;<=VdQq#6TXMGhz@%^i6jDQ)3?S{4djk>A?=d;g74DscQTH<jb`OC2G0G6@UAtRRh%N!zPbgYDrW9&LL4!^$*X>A7#792&DWATOlki!}8R0j`)elN9k+bW=2F<I6S^K!bbkBICAxeqHuhAr?#rnBt3ALtf=JNl{&H!?%})3^QeR~IVN>^r)DFZDJCF6=PPK1SZm%a7Vg=!BECL&5D%Ek5e}eFh)UMp>LDPfA^wL!Mpr<12xX2HWZ80|anUF$Xv|_`voH(d>buN|phS#s`~)<o2F2|>b^0aO?l+Q}%?HA-E%9YGKZQ=GnP9@!dBw4PX6n3bkN33>*$<eS%PwdBA^8|Sr7=zVh#obo_utp#ur3XT)%02tB}?Pj;Rx@KyumGxKjLP6IbHL~z~chiNdsUcsHI>;G-<uU9c<uFg6a{in7yj4b^MSnb_=!c(}d(yeeBi%VBsYXNs{FhaF89|Wlf)lO?_IrW7x`GZjscR+MK||Lrw5`nb+s+&JGm9wnEYeuF+FwQ7zsDr^^wgC^hd|5F(Of#L^!KL6Mgfrz6TNLNH$pBWydGCg?+z2R=G^MejbodzB#1(x-#sj2se*ig$EoQxSn2PV8ZzU8dW__D}v&LdY!8cu`*#Kd-OVlHr*@e^v$-SY+Iy9UZH8Zu{4hDisAtnXgPjKo;=T<d6%Gf`bNQ0nQ0FU<Uam9U66Yg?{5*%B)e&1$(Pj!@6{>hu!=xMp2eH5Qi$VRCco1Sh!bjbFQ2DYi2U2B$R_u6_Byn%U6TW_rYEZ875NYQ#8wA=1T`wn`T}K{NbKuHVyh;2I~diq@V@qhKqc_<r5*+@WQ9#2uSkQwoqfwo38dW5I}0@lsgFYwh!xZ8O8?c`uV4XSs;dh<_Lx_c7tY>C?;UH?|5WAI511D8?;Bb-kfa&0`FHCSlHZpDtp$LFzB{cBTFlh-^n+fNP8kG6QF=ZgWTAtVFJ60S{&C1{A}bSpJ}~-K!r-kJ2#$DU*+9OReEDK?l)AIh}h+({LrwBn<rt34vCxYh^_I4Hf+9VWWurlGq7uo^%j;40vf|~Vf(?gLTc20jp0V!+pkE6NYjkVQp`O-R9PKzrOyu%5MtgtkW=<7Z6N@>Ln5~LM=M4`bvtqRLeUSQPmTFmaitPkb`~O;B(i!XxWkE!cT^?$YTEWK3;DOyUyI8B0*TR*u*$E@@5o_N%cf39r++9LvEuFkpG1a>$jk}QRn=nxvAA0)_Eq#zj)MpH!Jt_UnwE>I5I75p+xU1`{UC$~J;pg;ID{&M2Nyd0+g#Ac1O!>%1tI+|MS0V^j(q@)dIYW4T`WQcEQu2<#8E@>hD!#FC}1puanESB@|%0zdLXUl^JFrqd;fz&8?XB=q*K4dVP?CFIzX3)BOFP2We9m8%PAKh1utMAaM?Nw6{bE$<=bzPBQVnPp5r-LHay!m7=&~|l%yQKKt`Z~k$v==aQJ87(Jx3I*`oTHP$R@Qwin<c)XoXkXqL!4dL;3~zXr(*|F8erqQH**Sz%?!>g|Ql#A^MnL-Rx4+t;jZx5U>eFkjcKM6#Dlm#c<R>><i+bCNmj;^Uo}EvR5!lnI?1F=?2Gg8!J-`v%@*9jYbO(okxa^GXup*E}t*zQ%ZV)i<<b$gxDzkauax1wL<8p${;)>F!G6WM}vS3;Wa!{!j_dZANl?!FvwV=`!RRy|qswtEx){wvtCA6XDf4imJRCiV!X+c-Ikxp&afhm}+Xbl5o2gKoDS^1y+G{inEw0a)VeWBObt2I2ay)M}L<cy8B3rk6bB8KzrS4B4jV3V06pipeR*8rg@B%$enuU+pxYuvUjs^ui<q0O?tRIhZ72CiURn!A(GNeiaT10uOpLxV$;(3r@v3o1Bqu6HD=soa79Bqj0Y{JjlMOEgeUEX4U(WJv<Ft>ifh*q_>vFmbciec^y;sd^l@m#tD?bKv}OJwvo{#}O5k7z<v`P-M@pZmb7R(16c(9PHR=v1gLkV}XPp%iyk*?}X-@m=V}|3nQcbw9cbf|Q3kH~XUKlflCW6;$rK^ZAyZ!(BY=%{YlbNLca-VC%g+@GpW1^)0mzkPSdPwflqcj8Mx{M!ACjD1sf%9IvcrTvGZ}NHaBCsLiMM=B!z0hctF+0hlR{IY5PKc@LhX1wXF#f>t5<O<3j*{+Nh(6f(Bi=AiT^opMn?jzqCMP`HEVKUeDxTaQKx-gj1cqt(ruOnm0uZM*MLUXb15$a0h8U)?<^#L$aQB=bS|~-F3#L7f`PqrA_?gHvw=-Q-(@#F(Hz_El1?EsJd7Mh!={GY&4zTe3k6Hk)e?m}%2BHEam^2h-ZfQNs)loJhhH}~9&d_2*#|8#8h*$<Pi2Hr&kyL(x0-v1ZfDEGAV%oc?+~<souO}iO7OoT8z6>oUtx!}*wCNDi5fT+##8Dk`HvWl(H2-&0<4vY}aCSIIpAn4>^^`z|Y)@-L;fPkyoA`GHZ7j@c;ndR=_FMYL(s5>eqij|a%0D?MA{Hf<^>yu$h=b2j^r6h7-W(sywO9pTjn+4R_m!n{hgnju%|c5}5nLA~M-Sy`%I7zL2i2s%Uv=l=#b`0ZMEw$W(C4Tk&QCsn#;qv!YNMA1?)%B<OF1fbzL>XDHCVtNGTuUHuGftLY%*JTNgq475;oyO{SkyBSf0yIeMA?DC5e^?Ix?s}wCQ6V?{q6t3Os_J!@@pydn1F8SvMb?&#j~E<PD_vyb9%2dF35~T+I^^Q-GlFc3`(Q!Y%lXUv{ULK*7DU9L2%Ka^8pA(g+}tL%pQX29fQKEGFc^ZXe1X1T=W;wqWPu6GVMmOOA@<Ho=C=?d=>?E-=I6LJE=EY(re7_J+p1J({AP^KI|TB}wDAJyK7$3!AL3{tg|Jxt7EB_Y}7-wU=xZXq;Aa+}zx~OebHQ6`vP0eRHBxzd$j1lz7fjDXx9vDsEdWX+WATz>^YWmDP;7&8dDVIwmEl4a17TMbQ1w08KZTwTN_laR3<Q5QW*%zfMh{oTf<o-uQ2o6(3JWju))f_j8$%7d7E0d4d|$1MswopH<GukpyRq+^)t4oy>9|wPB?yJ0x}HaB%QFr5#V5i|L2ZWDH{<)9?LVf)XWZ{KNtRl)gBuIu`}0>RoqhP%7ol>XYPubN{Fn-%*n^H>1?q>Jm;1wPmwJjIV5B^B`pw^@x0lX`!D7<amIwqXf8^3u>6e29uizz9Va>_hLVqHzyr6uwr}F*n{RIsb0TkP#&9vu=f-e(&^7>ax{O;%pjaHjPay%?@8o;!YHtUC%YM`qiBktsY-Ni@R-N?Ba}&JQ57tK0k8=TRpR`&S5qt(&C-bdYOzXWi!ox28e{IR=&|T0H1FKA&N}Ss)UeSBb;pkD{AqY}^-i379(w|5ywIY`^k`jy&x2}+$zC?UgK^5ZIwb1HkxgVV>lYE#{!keX|K$|EnRov#u!&cAg==FG-d;<8(X*C<xF?)@)cl7bnQwl$1T#g0QoM0SJ#vo(KL`^-3!|Oa8WtrGMPd3N>3yEw#q^OIsZqY%%Jg->Gf`@KF32-JkWAFo0rQ^g5`A-6eK)W|;e)XClS-%%y*UmAUnb<;FQ9TBt*(LsmrBEno~A3SmX<^lBMUB>WI2YIy6njOj4Ipx;gamq_qLjvKcQwgg2P}zIpJ2p<z&Ajz?h8rmVgBMOvmT4<%L#A?pPPlkWzh{SzCsCg8`$TUsIaN26@n3ksusG^;-k|v`}z%f8!phs$sg?2=8}_2$gNb;^I{(M#)NIUzk!-0z~kvMg&AQrfUO0FFWdE>&Wybeq)VwOhTa3vwBmYU$gT6$-{QQd9Y<=l!uM59R$0}<9*QawS$oeV6nni_<o7<XB0F`rLg;-3<C|!3aT#*_tJQq8ed@G3UVu1c+&SXy;cr`7@i$NjyxU>H6%LYN<%Yxv9=7x?JH8$L&$IJEAZ1uI^^0kzCoCBZI58~|8P^XS{sAViZ4=z*!wZxf+J4Gv-7d=K`sCcu+<m!Rv=I1jNyxLfZ`=YgOEt`6~=|2Y_<c<_ytFd=`R^&c|+YI?lnlQ1was#71e*rSw|+A!B(m&_c9U$<c5d}XQ|UjiM{~0O^XZ9uy^3Oth#-OivZ>G)Hl_79L`#Ki^y7F_&uvpzPx?3uYq#42*DCS2H#VybE%8;5jiY31g9<fUO1}@<v1Jj5zFAxy!Ferd^qtW<AsaMkpg1o;Fm=V<RhQM9sx7Qp^P;8JrXU5%fZswu?{@mR<aRh!bt>`Et0An@iLGW>=5TBTfa$$jG&HrkTcQa`MJ1|WNGCY7GN+MoBw5SIUP%rdA~MRnwi<`XYY=5rfhFFaQ6<dv7kV7@WStzQKk>+7`Ob+{99eKA+M$w#E$OaVjnMbB%o=QWWFRRf|HWObZ?Dg8Hk+VB6o%TX=JI`QKf?nxZuWU->TypO^Jqq3In17;LsYK;IqN_34)5J3~pr~sJN1SL`el<P`mL%xZD#x8BE7AFNYep!5k2E$RX*#z)*<{s8rG|ZQ}wX?2ZvlH!nyMGGPW23reZ4KcplYHA;aA)x5etT<A#o2ogcUZaPC3nL|2Bg69mFQ=r&u40)B=G=mdatI>w?qYtZ9k=@HP3d3VBEf_qwk>v)sI~Y*M=RWJYHqDDTCjzTQa~N<3d(xhB;DD%VV_~U|&PtxQj_|?Yqhu@Wir5@>3FmjoYIu89j~5u(z`+-@s{BzhsJ(APLo98g9ztBEt_sJjyp&B6N~MNP2d>Oj#h@AbuU82PW!(E*qG|`|>ypY%YPq5@bZA9&amY!^%E3-vUrvM#P$rGeki+FBe-Q{U+GV6rgr?%TNUTpdDzzk>euOA&^y&0$-K8J5Y*l>%NdAto<Y1rmAcDQscGc80=rmA1;3V3yOV@z*Fl`nS<9gGuh}8rLWu!rk4VbQUpG&-uoWXje1B%%y07Oi;Ohs@eI{Uhc!RWRUj@Np$(|y)cMXK~3ImslWmZZxtM5|ke=Z_nQWh<wO?HT_U-yHoI9WdKkgBnB4{bbAGx;Bygq!7y-#z3ovM;We41s^*@<0C}f2G#5s`=GE0(x1~BtiT3G9iw0pB*cW37194^9&^@UuPWU99DyL!D#JgQLw*b<2qO$U&w%`(cn+97ZbC#>%H3EC(8iMetQX9t`I1FU2~NZx%LKr3L!jLc_XR|Yzf(|rql1i3pW!@CoLzpVX|U!!QQR0ud|Sd{gD|Lkgk<U_B=KACC1swJA7hFg+I&&$C$H3_JkctP<A(P*V(pXt0p4NJ`wzaKzQ^Q+gZ4e1?eX!Ny>c=Pzt_>vF$4&H?+QD1EnSxreavo*Xv!TUNn|b&g@2j-x6<o>{K`jyWWG)K7%(c{3Yv?1{Xp)iuo0#IR%>Nkdhc$6g-44Y@9>V`5ati?<+^`aXyaV1B8Y>F&)tRwkMl^8fY%i;E><Bh^_sl&>JAdrB|p5++DB$psJ1e!!*i`KW}VRTSs_of61_nq2qd-XQ>aCAF-klL=-J1LNLXAOMP*_rDwz2E==||qa=yXA3I75@u;|7i<><j5Jj)zU>+{cA&CBkU#LhoyQ=2u5m|8&2I6dzsl{k=qD;^;1*4;Nh<%R!3O6tf+tAt1%04(Okb*3KhuT{RHelWyR8w<BH)C55i!J5)e2ir%L>eyf>{O{-j4u7K{HL(aeyNqBP2)T&4-5*{lvMBEs6)PhBRK1^g2U3r2hgo%9RfiSlb{(K%tXlseCRWwWk+p<eB5>C@&Bx~ajlWg;_>PH1p#O<}(W$Au?u?yZT)L>DIJDGwEgO13LK2Qkbz7cyOUy1$zow(^)LqoD*<u<9!tkCx`udJ~RcXg4^V;h@>t^!}VYAe5PgnTSJ4u5xX<F33cs>UGedjGTgPohQ-5YQ<&@w-^I>_Nt+~%Z(8R%vN^v2=}8^s_4s%#S8G$PJ-x-aZ(fS+Fu`|u+SdtFsKeQ6**X;sHS1mKQ^b%<|f8gCCT7<sJmqk4!~KnCMZp}^Eu(D6wqQ8RBK$m{{N=jk%2?_)z7u(cHJ9)S1JkXz}bG_*N~3uo5UqifAsjK5<%2W#8g6pUg-b@3{CqeGmY3W*~R=SN-OasR2~`GBZbL6DL8eHR(rdDt5xw9}DSMT96_DmI_KS*Ze$j{ba0@U88vJ7t}01leR<76LRx675{l<f#gFhLTA-H--v;(95l2h|s8ov<V=A(W+j?3329tqQ)(5p8%tg{FVuaXOICysS^ef$#jB6gD`>FNU`NN*NJ#aC|CR~!8ZVF*p?=SAd0}h?!mYh&MF6rL%GLsIYvw+W;8&O4_Jwyn+F1JZZ;QucYBqdz4NiPT0BvVN#Emym(s)~pkgJL7%$(gje&%_J*MLbJ9YrY<DEo5{>6o3^{`&XC>sw8=d&H3Kwp3Ig=f+;fzKNKuGn@S0YsLRg)&iQ*g*6M5&+Tm#{*!qMCb*@!lofF9P)FCPwmK-BPdDM!zMzPMP`zfE`f`Oe5G^j+(Xx(X)xyKH~ZTZ5vGc0y70!?XOQ*T$=)%9xhh~xShDGaUE@x2x3C)0#(nHNrQ@f?Lsm^k@_()Ca2H>L=1cm~ke&fl@gLK$#nQ>#>5-9-xyatGM4y7X(SxDP9fA^IZkK~76Qs`F`o0aSVhdovMr$+HwxKN}2}MlE0ua5&O@}xhnL=_pTKob*E4)C17+n6z<iTn(`Q-k@C}j*-BouYb1a^^KKQQFEa)s{1wHTLp1EZ<v0r1mtGND!;b^hkUY~}Sh1gV}OWt|t~v$`Hj0s&OaYTw9EUu%RSmQq3G@Zyvo;6;izorc-~$#LTfuq%^U&MGA;c<RrgUh{9}Mrz9XKBa_?rNIfNaPt&Ak~p`TA%zfx&F<BF*I3%1{uT*J-uz72cDUW;=rG~WJrue_CrQ-rW)Sx)0E(ug$kEw(HJn^30Y8@bP@qz`?R~$ayfcMpY|MN*9^+dmeB(T`rvOv^OTXErh%1*!|8nG3`!a9=h_)BKv$q^9Jv&fP*MU}H-3(Hx1Gl}nf{Rq~(ru06s9D;3Vy>k9>mc9>?dystCzXqDOu@jn80O$5{1VWC0*Xo2wf#b&a_AJtD%8hkvcT8qjV!^laqCd35xsH`r_GXvD^FInUKvXlnK8u}V07%$hD7Kfo?%-dE5zNnCE40-<094fqOw-XcEXIw39y4t0HLc66T8^Qg-T1@pXGyZo#kOM(Buf0o)D7{%Q(W%obm>U&N#pg;sDH2C~<5?9S#s?1)Ou4)M!p@0?I=Mre>?5e*ka7ekaTWZhTH-1Xbl&pT(x`N8N4yg*h+8ke@_WIzQw2=S-7IsQ=_tu1&0!a6L}j!krGM;Asfhf(fiqEeR{~A!qr&-mG6SEMc8RjI!eqsM)a<U<+D%E4N=3+JHL3-&=`>u_-IxvNK(!0?dLfq;CO!%11tvHdALDZTI>p1jxMSUYz!wSEdN4CMZnLiPR}K5JZR9Fq9f3EFElQZxd{PSuSUs44}i3H$)6`viGdoeuX;7L)#1wDahA{-vL?{(YpI8XkJ&YVYDmXu|+rAP2e!Z%PI6yj?F-CGQPF-X*$YE@LUVfh5_|e;F$vALY|wxs~o1CwWi{TOS!yyXfDgFHBDVfC4X_<|BJPhTA>$~fIinRT_}s69b0BBkpFi8zTL36)ptiC(U-4S4hxf<Ik<t0G?%bpuIb`EP+JB(rBXux+__#RS_r_9fOq`aay6xyF=O-GkeAHUJe@Qy>C(8ohFgZ}5D_i`?R4}5jEq!eH+z{r<Z>3-mMXC=1ddp(XBjWH7Mqnkrm$GmmImJ@GcyX|zTOdA90$BOvdIww;8xu>IY9sz_>>}?Gm>3CBqdu*8tIAAC@Wn1mUgN%tZ2Szbn!V?Y&|``Vx14Q9wQe=<>NCdhCW0m24anXdQbdBxu9a23R7x3R{f_asaFIJtLdduF(L!+w5ULdD^fG!QC%JAw`fy0_8(XELfF(YboCDwk^01oB>??KHhPT)<+Rz7E=YxrmdP1E2ZjSz8pV{|AR^IBzI{rfC3$IRlmK;!LE9S=p_?ifGJ|cA3c#|oTvCB5fleOgX8cg`2vb`=5X`|~*dO4Df3VRPGiS$9uYXic<^{<2UIV;cR3P*MCSzab78XZ)YYmN+_B92nWw28;P_TKh?x6b@>YErrolYvc^hCPkz6r(q1}5O6ev^ea2H677`p#8+m;*YXpK_6ek;7&^nfqX!f@s!jy$`qy_f*d61IBRrYcPY>SIQHwah^j3NZ}Fo^js(BJhZ%nstB>QIuO71y8Mv2gh(T*(E+6&nF;+hDM{WatA5K$4M~yh2~5pm4%dY74KS*js}XSy!={xnv_NZu>*^oA??=XK2evW6v|Qssq2dFJc(MgFVgng%EBh=ZI~5G#kw^%099$o}p<v|<0X)#&-@_QY14a891V_VSKS3U99F0#$8)IPsXA!gN_XKR}7WxxNWOxZ^`(Uq8mNAuVrTMx<2@8n+1Z(U|&X$`aOigP`vN2<AR3i~3p`b3B%6@?Sl1aE+5*SRVWG8jy>e2=rI;5GgWzY=6a5XEtN1bYI|7wol2;u7zRqP*OFEjG>E}ei+Q^v&Ucg9_apE00uFn4>tCLmF5U+FQ~AmaPLKyL|w^BAD`2dv!cHnu_4v}Z_6;fzr*T;#zQ=%<VVE^YncsJX%JlS*&buh7rube0}Dg@w$^8Z^xbnJ<8<P)>MH0qpAM83fY=)wZSb8(Mg4w6I^0Sn(lEPs}K7wlBcS5S|2q%tpo<O#k`#hf2{h^wfd2-8{?+FoFYV|E^`!hoBf$G0M9SJo&$E%daC^o_^xhQ+j%a2YBONyx^8XJmPnUgd12Xyo9@pckmoY&HJ9k<}GLIO+;8v!6>ATQ%XYoro6)?u|Cx`;43B3m-KKBHgOU}Ps202ZG>;SBC9qdyJx0gz029x!9|z7U|eadWc1PwImmY6>wZ~5d|Z@=f{dtq9@^nr*(tcb2?v$>^K%I~*RcY)eJQBEa$@KFZ6+(tVgFRWm(FbhLCsv&3sRF}m^36kXY#2Z%In!2$tpeV5FRZc+X;XjN3Hy&%;|7gP-84{!bjb6OtCnc1tVFoP~emxVp~3n9)8s>!|to7q}kTtPY{d`K^H_t#B*sZ%y$U;;(nUx0oyN@!Ur6m_wNWz^ii+(kmF9v*iC=|jo=+8&D-MpThXT#c&#V=_xj?51%tq*OTwlf03<uX?O%R7C~-nWv#-mtu;<?ii4w<F(2fL4r;o>>K5^P^4s`~ynMZuJ$Y`As>Bsr$!_wcHG`zYY1(|q)!Ay$@7|ztAIRJR>ql32uVjEvai6iQ3jDzwofe^e-EY(wUrfBinW<lXlJcUqAO7nOeI$SSa|AFSmbpo+<7eIH(F#Lz=clod-gS0@tmiH_do!}Rv(y5anX)ya@WMW}VRseg52||ZaxA@q~@JMFlo6J36n&z~|S(;=fG9Pq--)OPO^#vBNVPSf7(tiBNDqF9iZ90j}VLuZ?OyHvW((N$mj}lG$W}&inQ*rpIQG_LHtf`b+6X>EF21j{izCrIGQtl!2`yhA^8*%4?yr(zhvtPT1S#}7KN5=|oD$MN}7l@9SeXr6#8n=v7e&aHgi*d!ZJEYfwAt=pjQ;?9{bHWTJ72_}Rk9!yVhCiw#15sS;{W21Sv%M@JTwQO`5;aQf5Y{v5el>m0&bTa1CtDr4+S2a4n``P=%`^nEE>A*fx}TrzwLqqv4Id=2!U7nmu7poul=?M`Ix-PHJkIM4iKEk<lpu1%+ToX_hO+Yq>P4!SSvJ0EG~$nQR_`jCjxY^sYifWaq5^~*&Jsc+v^fM1OP4CrqHGI*Ah@#BeLnP0VA2gHRqIBV*3xV%J*}!^yr1fyXBG<mBuFAzoaV(ZzM`nkipua*2^tdfwm@Lg=CXEP7fX7j*Wu{ipUs)IsF$uIeLB17n)g)AkSgI#*s~<YtCgvx9MV1p{LFK+^?SIex9+9;>c;i-&Q}1##$BWrN6}Is9tW*uVRfB#-am0mqM#89sUDy`cBJ`70a2e=UNN(kGHhU2k)02KH9{GCaI~X7Desq4J9YAkiVJSnbhoob?03IYtAr82j)%p)(2`A4gIzaYETT!F15g^~0$(^7U^(d3Gp2^85D*qJf&~XlcZL(VA~D@*4R3NTg3CKJTU8wf4~PR0Cjbw(CoVt}sFh1`&QPYG27X*>IxcPilb#xOI*9<bZ0MAp_?#2LJj!Lln$Et<h01$e#<Fi?+H&!9<fPI^-%Eo#=z)KhUPUHxA%ZYZK0(?7iMxZ78{y#}5Ta{>WCZ*k>J=n-nIQO<za5Tw;k5+yexci3y>-CpT*_v_4kQldY7&?$MSAxR;z)NOio5El&00a*=kUWWg$jh612DHg3;Y?#gmZA9K2QEam|<>PQ#_XDDMzo^(Q;0(Wzq}Q_T>Y3i3K=ULfmUVTPZ1o<~mHD3ip;5nj_nS3AjV-$0gJej4~h~A@5MeLJ*nWG(*q76}e+O_oE?L;ZwB7b(d!C5NLoSH4E#N&Pt3tSCx~yT5XS-y?XWvj%mD3tO*mEw@?_vG0IJqmHQMfln2Lo+HvMFC*4vH4h?IWS(;WYqvn=(5vl3<S^Jt5_;4CbN`Y;z&K?@7CN6+EcFF1dP2&Ir?SJOL>rfMDZ8CqibZn_n4WR;C0k`FBW8*|PxerXzzBCT!i5k9=C<fchiL<iXHk{@2hbeXvceB1TSh(U3tz^gU4A34EY~BPXS)gfDr`^Px#&b$+reP^mbcqaF;s^Al$?KZNwGY2R^Wn4lL2$$;UOkkrvxU6E^c5<%NGJ4@yN_1>y>VsgyC{hzvAu-`jtrI%p|gf>BJ_#0|CJBo%n~Qg!Uich(6^^+$YUXjKyO=Yz>`nfpL)vdjL)CkJmYd%ayzuu?3mYKHY-uoLNm*sOo?k%XwF#fy-06s4v^4nN2#f^c+?!+tHt|*dw$sGNpj|mHO5twQc71Z$GJ*|TZB>eu^n$`K3Srrgez{FN#h}Zd(zt6uMBq8Fm%Kv0{dohccUEyTZfh+_H8G8)E}K@L#=2sq1(JM7R!_LyehMxDyK;Y+_9>S#HEJ|(sGiN)^lA9=yO)s()(nn>Wd!^<KW8bj+Ouk|3EkbSXETE@s?D9$PUo>#&0vrY^r*@`?6+-lI|4meWxT<#6RV*7!KiRg0;h)aya+^sz3{cp<;(5z2{3u?a=1z95`+s954X)n~n{&I;PdPrYOgnUi_YAip)p>m?ZbgV}~uH6z`XXT!y%(vy$WumW6;YFdq>lno~p7&4#~y?(1Buwq*~5pjqLi;+-kM;*JN>l}Uq$DT5O!Y{g>&8l+}))6mH=JthD|fplk*$-t;PofJs8uKGolZ_5Os>1lh$WdgE=p-J$vdPZupae4N>?6LIm&y#kV#FA#45!j*xMpu_!B@wSg9oi>Wr?ziU7SA$gZbzp%f3(af2UZjv_>eFNqiipPFab6?0O5rH6qKfctlj2<b))Ssuq#P)<ERhH7!KcVX#!>@>Y*34zZyxR+>2UxUF`jD!HCAhoXS=20-Lo3de}AK$IZA*USR#lT|g1izL2DrpU&Zfra>Q~WB}LW>Y@RElzfEl=a1^UZsAjU6oc<g^))xiQtT@E^)Xl<oy%#cnI`B#jPjOJk;4Hhs240pql3B?U|SepXl;yWlH8cLi?cpf<N8yvllq*f+U<@w{{G8u8Xb-mpI8Zp0qr)V`gZJZtNt|e&2A=M{BtL!oXh86At0MsZHfAo6+3AUIH|Aj2}HYYNNIp9Db-dWcGH}b*vl9$T)JBGj&;bu0SYB$k<g~(AziCAaxoQ1%J6E+D-hx%FaO7IG;fl9f!UnW;;{N#aOns(IhP<E%5>>;RDIrCU|)6GE&xhB9FrX<hQFkmt*!48{?EgD$r5G#)z|;jD?V*<u-Qt)nore-7D>CBmv70H+a{&#CvW4#+-Qu|u>?qRm*(!y08ot+i;Q+j_6r0maBQwesP9`txJjg)NYTs<z@M5MSSsVh^K&)QkR|E(IBSSCY@rnE<yHU{O;KRf5Dc>%Lhv)7uMFPPlAt2pVL&Bzj0hNQz!ygh!T<~7%Ld$(%~m!vE#)9r!=cXzriQhdQF+BEtC0EpAl3j2Y|Bz5OFk;Bo3+*!NSsT6j_5-@X3I1U@#KuF_R+S|kGd%CBY2JIKPve1ZZAUE%Wl;2TA+sK+NxEIpW*6zJ8wQQ!3APfn`j`JHwDs{htr_SAL4&Ee4`MAK`jI4eV;$fZcBU!N*L)>;f{Zbvi(oplcD_)wa-HHovllj>Dg;T_G@b+g#<O@7K4<f7);tr?9eCGex1}(cgTQ~LL0DYCiAXP1veRxe{3puYDhwY0+A$Re|a6*NJPh-IO5*Ql+lH<Nh`+}7#cmEFXAsWlZOyR#de%3i}xCkz08vm@cKeM5VAj!rjCh*=oA40JT_X_wOCW)56I0|z2~zik-F@@_x2bP2>^XeG(SVsxAcVd7m6N6xOvk!JWL~;5fI4YxgsX!Q3u}YTbRH4;2)Ab5?$aF#R0O1F2alK!LUwbaV&O}Siq=3_Hc=UsJjkbw80AR;)8!1WBoi~IwFcN<Ec-16#BMXk?uC&2p?Bw<4b+lKMhot;h(OE*-|=BFeSvUix~vCV%HfSzo)sZJd_Rhkj~q!!3U1K>zh0D&k%AG{#8qhpeIJyclDvj8BSNpn<k;1g#Lw;|Ml*beolUm=esfI4v_T%0NU}KZdg!&O`eL&4<{A%Dw8wNf3U&!q%`fl$aJZ)n>fn|P<=$u=2_L-`(0RV%g1b$|7}sSXld8y`l}>AslWwqA^3o^fHf9xsf^?B+A5ddex>dsoS`6E-gRi;P$MB_JBL#$_fE3!Bwo9SkBr@nGByD`+1duQOn0Qmzsc4SImup~s*bX43MVqja5F|4nCCRnj#h~wiHSWMNOR-O1-=|thPGNF17TF6>v|MX{^hxI%M`>(fHQ^bkRb&M+O_q))3d-4F<C|M(mATfv&X1rd_5{cbT7z$gFC9yFEV0&d}U})Tb{dbEr8|{6t+L#6_S9B$xZN)$9}lP5FHV4K|`eA4&g6s#Ql58YxbPR9oH$^cnr+Q8$iWYpu05%tf`;mpE%h9MT+_(x};=yPF+-vspB&_&S<g>8Wgy#)z8HCy<hwasF9U^!|`GAGXiqdCDZ!V?u6{&n~OCpOp-d_=LmBR(I-EO|0E?$6#vs2m|U5XIe(y4le;W5oZZ8uNyIuL3MZo4kyihbpp8V6P{DBlB2*(2a{4W0=d`6qOs(;9A3>-jM(MUt4I37XC&D2T_Nb6|@;HW=ZqK%zKBdRF0_zwq2_9D(W2Z7yUII6XU^xn1+5{LtIm6SDnWuYg=NKcm80EZ+BfY#bvZ3TVp_zFfnNm&cvMZ9WUsp$TUp#eS=bb7JKFU-a`7#F{EziIZ{m>{{t(X@*nqON=ww1?Q6Lss4Q^=r!e0JhNR3f2PZd|>=*HH9n_&$7ZV?}!9Tu|aySRKSE9}5ycfNdk~j!(Ftmp4&Ey0{?dKZ-N&Sxb{52w2SofvqYC{Fb5+7>h%O)M^J7J7|@qy~Ck2&+6)?HH`hYTe`$&;8MrlGmpk%>q4MV>*IZqbkR+|!P^}s5L}sojKK2eF9dQ%GDcxLtSs7;y^QGlC&b<qi4$ZF28bw2E0v)hbY=v2J^`gEAyrT(^Cy_eY!MYHq2EHHntFwH)D&*9Wqk+nHWtS7p<CO~i}vJL_hozuOxG#(WLwLCYc%5`z^%h19TYH4&vy_-cx|&;b2;H(zI*A+vKJ;>k&0r8P!RS-n&2LaTLPf(wr;{ut4^%0g}ySfm)=|bUG>EV?b$n@XSJ=VZ9f3CI@Ue_hKL#?JSZ*?+lYghjaP1_W47MMo(~hz1F9neC1q2QnxT43RiM2B1hR}vk9uW=G8f1<NR?~+ll62u+&hY9`9LaKL{W^MS?9)5N_dYvY2;IMQrgK1^^>=9HYROc>*Rqlyl+ocH*b!@C@PwJfU_2cph43KBvM}9j>vmzIolBNQ?tpi<~kz#rE|v8z>+H8G|Me-P5qUeo&kxN@06Xiyr%xVTYiy-qScN9@I1HtzoPQ{8x(rUl3r|do}Ead{X?;arKV0YC6-G~HOFcY2O7e*s~@XBv_Lt|jBZ(1dTWrJ#j|-U^kRN_l?Z~mQ&`3Ke%4l}S6`bFk8MtGDL|UguBH!Cke^k>`_Xm33ZgPmbDTD_`38IaDzrqFoJPys)lEhG5Fk{u_J3BhoGXADXA^4m|02uW^zN@f=t*ZX5A+%0{{I=uRE=BiL6Zr}m8F~ZFrZjiQE$$&%GC{5xVeH$JnmaBGZn`{{Fp^_CzD!`%nx!#@u`lOC<n7_{hCG_km(AL848Rrk!4e7gIqW8zhMuzQ7&%0pAB&lO-?tx94}R&dMzY42imNcz#Xce0ewlLjXfNj3tK>55~Bwwu78)HC-#l{wG6;a;arG6S90h4Yh(dL^<TJ~RY?t0H6S*Kv?iGoY6tuPxb@S~<}9rRq7abahp<}(Z&5oHe5lBH`+<z{`=UCODSf`9Rp=mVr-r|Qu2E8MJknoK+rdjtt#3;oDOH(MrggM$aA!;<Z?Qr*yH9lQ>UG?e_#JVH{N3TggS+!@7DnC2pHbi@MZ=x|goWo*PHvYYtC~6BN6;Xq2HM(gK=C}qe35c#l=}J533uVKhb1aepdWqV0XN5*5;JU=r}2`|l{`o&StMo(C&NHa<;`J0O{LT*tUOn=Ed|)BDa&p$a$tizPH{F-!E(XVYI?d{8@@_-G>HI@TKKCTL!pJ@_-v7C$U``HO_Pd2xaje8^A{R`u)m58{7e_w(2h`L$&UHp2C<e<CHo%_+NnGySZi+pQ~^bLobYbK1kq~qE3rzl4p@g8Wz%cBta?&OmLraCRcdriE|p}1n0xZC)VoO1#gl@uxFxH%vt^nH1%(Bi$xCIV-4_}ADZGL*@~&7Nw1Yx(Q%+%m$GJ=)t1ba3#x@)qRqH570WW?<257Vj#<-8(vq`QFBdinfOXDJzkopfK=TcDOIEhN*PGVplH*ax-&bF3<cv9s!?!3f!4jRN6I7!ng@u!G?!xo<u&7zvcqW#7VrTwmCeCx^)r%aA~Ei?r`<utg%J^F|F)k>nyjb)WGn__RMLWJC=d;!RfYno&-dMg{^W8|H@huIc00q}a5)UAi&*EL{+{OrU@KS4a*kc}TWB?HW}k^i9PM@#L9j~Q+ffKM&B{LouU#^iV1{Jh}{)NC~ZwWeM~zZ0PC#=Lls#IcRF%Ti<o98!Lgz?-Py7J!8f5I;G+p~OHC4u7wKMV<Ck4ZRwzF+Mk-Q=nsIW$%#*&J-j^(mCLZ=P(`9LesaJ0JtBCLezcsONiVkebD^;9k-5#<p)sSl=oqKe3AKW606joAv9OYi2(IpD<RtK_6_$QF&fTaJA$5N$Cm8F?q`W^Nz}uI5KH}n78cuF;aA-asQm~VEP$G52jCh98EXLf^(<B*pb_(wi=p_r?3Njj(ExU-4kj+2E&NRQIubr0fHR-uz}2hEh5gf(nUR4Rs;c!?u>bd)eGpJELHgpBp!h8{1`w%r45h#qB^fth;*`Pw<0UfkQa=L_QfeqfLp%t=&;uNPp?qwF7!-$C`=>P44gtQxR5ogafTx2y*)eMJ!XQcb+mqmV6Bnwt@)vHoplmhRSl(YM52To#LTD9<234(BGVlsXS{vXl1dQJf!PEHvzn_A`mm0L02kh&*nD0I=NXsy2!j^?@d?X98hs6f2F@!*e(OArRB}Y-fqK&i@?lno*r!1|1hS7WawGqR8uH=jy1-LJ2dexOF2@b1on+1zR)V*U9TkF6yAyHp1DCY%N5Q|~V!qfzotVTKRQ4}gl;2yH2S^!uO#z{0>Lnf(c7;o916Cn<ou*_tpHS*jE*VG5cmKOv?9!t8U@2JaBeX1hoCFD}hNHr-m4I%6ciS>;cLA!}r_#b<bX<^wo50(Rpx`(8g*9&l*!fPdVM%owIwK{=vpi{#EWne*3@6kZE0`~j%cu@V`nS`2`YvNj`VhB)(lgVxZ*qR|8v^T<-!VAT5H06BqCPf$eUjc>J*)=X~-3lBU04tCL?M)|>OS6s^AlXDVj4Ohizj6EnNZAf6eym_}Y;j#E;fF>p>;jc2Hn>LrVN^0%Ey*@c3`QD}iycCg2|nTZG;`uqWk<|enSW0t)Pyl=5ZXGp#Q5bc4POpM1%n+BH+&}odp6`<P9T=a{^B+?NZ4rRsNL>cDL%@xTjB`eUU!pf@v!Zkl57*tasy`2G19=is7v27{GQe;*+Auy19!K|9Rcg&PI>t(PrUmYVvZ-|n^s?2cF9QECKT1-2|7Ol)E@<WP>f$HFu_G$l0Wf40n=lV!UUrD3+kl_h^xNFNe;+kBUUeQVT|4iZT|}bXt;%Yc5R~winyIUrU|VywesHJgbIU@nXpOMHKl_=4APc|0znVr);k`?ILRcD32w<UPN~w233U;H8aW0?_sKR5lM2IES3&E~)JW+`#z#=gAE6Z;QCCogSFyoJyGt3N1+#roZc3<i(|3=dP&-JIj)U&q(qJ-+`&^WD;(L7>!j-~{R-lG-@OeFX?XpdI29CP!0JFZ6(9FAdh~Uj)K?DECxfBSr&2Kqk-M3faJObKU{EgCuU!v!-IqKbSk*Di%Ph3yk*1K_AX&UnJguO**`37934k#WwBd_5lX0Ht=4x)>PI}}Wufakh^=5hz2F2W10i!QcotWtzkXq&NrAgrmbDKR3-)HIr85YTB#ZMTIsIH*r9FYL|K=g{?lCsDt-Xk}NH?38M11_7>OJLe3~hn`OH$RAwqbRo$LcmDL0HU*E@;mpYd6#wJLTMEZGU$HKS@O99+Rj(?%MG`36m=eqS>Oq|FdYAhrU>Ru@jc=Fm_^{rZ54(Wj4RRv<buhL`C+PdcfOYo*go=7-HcS8huSbV};WemWIEC3hW+U=x1@-}~oc6drCeQ<OdX&w@C!Fceq@OSy!LF8JhVdgiU2-SFWfxoT6=KL@5=dh#UA|-Kx{y_mK#;P;^+ExUFbgz>BOklBMo3>~nhi!{<C1ZVlo>EsGSxlMVGG3eWgwxZ|C8Sz?EK0lEE8XFq+ROL<pWcVCg2&-6<Xt;Kb&a}X;C;N=f-BB4{%%bsbC1ft3+54^kY0*foR8OIqGfA46{(1OqKKRsTb(}8ntwQ%M@FLG=9)&Ja2qq1MO6(>lbz5OI^s(nRM7?dqJNHB}s_A)QDL9jz@|zsE(L`ujm8km!dMRv%cIDlu<aXN*3Hl;mYQ??v?y)qk|J*AiVI#PT;_eVMqS>S9)W6y)oNb@%wlZ0;xjot14Bdxrn=fVzX0D%5Y;f3x6debVvbkeMulqX{Ft>4c&MMW?dKt1G2?h?KjIi7k^TJak+D0`#8^UxH9DW`ryemyIWD%_Eiu#&}F2}bOI&L*zFV}Ge?B8oW*q0L&MjGNK6&%Fd{&p20@YDaTchqmHg6#?nYY)#nn7yjMCv7tP|N!w7%tb4g@XWZYyYv8m4A2B>A(^LcFHLFy}iV9)mxc;7W=|Q=H%SSgDj)+T(t#eF-RVlUPTof}J_^Sbs~EfZTx;4z1g(eda(q6e^~=`WE=jM<sK8?4N_a$iA_BpfNcch+l_aAT0usceV74m%=f79WtZY2Q1&KB9GGO5bw<sWh8i&JL*qx0Hybjx%JRaWlxSL@ssl66?zwrtb)D;8v!qCNmA(KI!HLL9svUo5V+SuPz-3y%in5Wth=%?%eetKvTJ9F+Z7>N*o!5?o63RBH-beUAdof>IiZEyEQ8mwRkdSPRklz!aws>-fiDcj+K_RHqE8QzAh=7EszN}L3J;KV<O4}7hrc+?(|<0|(2oRV)cMVil#_f6_-64P?bYRa+(R0E9{$P+)*8SnlNBZ-Wx(Fy6ap*VAv*N${GZ3Ia}79Np?sy;4Wby+DDCSZ!9ZhN?Q5Xt*(HUHy9mFYv6mMh0yawi@xjHFDOm%R`PMgrA0U}Ga8G1Wr{E=dH-*$Uz|2NK->dxaUEgwfn6#4Vf&#~riE|+7<roQ_NkJ5DiRfnnmj*hI&;WxAW3V}U6s@%Z**p|)5m$jq5323-OQe{_?GO{#Te#wLAUmGe^u2h|N1(vGNr%09*Jm|@5TZp6|C)+}-Gr4?tfYE)cLAB8gb*AqSV`RhG;dx%WxLaH5N#Vyg(!6i1c^cQ9+}Ppik+!~A)7VYY|W`-m8&uckdr>RMulW+vz02oc#<=!ud9wWI(e^m*^FHSR2UBFSXEk4;4Q8%I6i{|Ptcj&$+s(r8%ISoZRwT%GQcl1&1#c6<e<jdobLaz%doU?78tSZ!zClc@r$Mjv-)wWYZ4`A5M^4m1~3@%d!lDp-D>yt@;Xi`^7*o$zl*E-i{eYMNoT-Gc~TtEr1>)_EBxuH4aD}qTq1S6yN1uCXFVGMyR?*QB#Sp|w{za{B<Hgbvy6ySQEOJPsu!23aQ!jx1z54WVRGuoQ2F2D`~tj2cM}T@Ob+v3mABK36+!3@Ad1X5PrD*!bfrLZwIw%A?We^T2y5nhMmpjY^0LVN>ZeEwyB;F&8&0_PnSgW&GOYg%r>L|_&<Ugzcl&-|&nB&(bc-NZtWf-l&Q=ojG@CR)7xv;Abvrl^u)dvFOA4|v4G#X|{6iyXk-I5<7ih^p-{jyFNnKiAh`nsWn=wyxt(pwx8C0fvDEa)O%wL{`j1+u`IG<1;kDHmI`Wc3Fs<60Xy_SA0NapxezjA@1?^v`eKe{9F^bEl9QFR2kG-1h$4g}P75_n^oE=U19kYZ_L2XznI-6oau;@ND39BA^ZbG2Qz_sbMHXO7^zv>WYLjKWB%5aU1!QMOpw_p-5FenR={d2I_a(h-kyxx$<%#yWAJd4cMvo>6Qk=5^Q(_kq~rHpX8cP*)|mo&K<)hZq>sZL8s+HoeSM525^%<X*TdT+8U01g$SBz7E(9gote!HeqK#YAQFvEA2c%b1}c#5T{Wrhj_nj?{yh%+CpCZ*}zazB>3o@(hXj7pgoKjn}b(fUsf4i*eIc{z(uYm2`wKD5o&Ca*%u5d%~{|iVCat5;OVDHKeQ3(RPPH=`!|r&{TJ0VK^eK1O`$ernFzx*7Wwq&N!9i6cFMf~Puhd?fHF`9;@Wsq=~RdZQ!cV?`3-uZ!)tB+Q538TF!^Zaepfi7Y)hLu-J<=D@DTkAZt~X!ld@PqS3cCz%&acJ?YCIJ7wS|+iGIt6{$jstoxSkLYqd_b!Bm8227UZu=l8fDT%~-N?3Sj|&F$(n)-l2cO;0*{&votZ>~;7RD7j-4v0mUO?7cUFphnO)(h%@E0Ms%^%xh2Egwj+hq9*P2J+56rj7@VT`&?KwkXH_VvSQZ2!3mwZIuv_D+lUOVAk6&JIO<)C%5}kYxI5=*(vGWHW(O1Rufi#NWi6OOTzRf&spN`xdIB;r%}IgJbKOHg2N1#$@6$Fkbh9YtQfo5UdSepZFfPc9H_N$c5=Qb*F-3gfVK51VOFMnqk2><!Lro4ZKH;=-=%T*1Jc*s{79m7IXPxnlLNuNrv!P}pd3g$^DDG}X*dc(sSWPGV6bO8#vw#L)+o%DDIC_6$v!>JWkuNR7khs+y>zcrgLK0YXOmIb&ttXa><gOCOWp-KpFobMnB?dNjAag2+RZ;qT(|Onu4RUPP_S{-i<%;qv84H#B^|Wm~D-1NSl9nH*kb|iUfa)-cpU5D>FVSB=irpNqwRj!kYXf-AKezifP8s*<GbA-?*p(}=)zlt2EFB;eoJ1$zQ(wLRiqn;{g@=Q_T}Ym)VIKY@jVu;M2*!5o!iESwa(7sbcw}4of=*&2<(eY~An1kiA7zsUu^jA&Iuafk+I^+UKoJ1Srh4Rlb2gLYq6Iv-L;t?`C|;ByeLYM#3$xpIb)eO#O&rqTsIA8`q7_*+l9Q{&+kPzOza6l>*Xc`!ezU?9t^otn{M*O4R+T=#-ex`Cz>vX~5b7Z1wsU^uD#EN1QtgfmOVFRLB}oY)F0TSRXe`+I9iP|IGA(*<$m4`fNKJTnXU4C%pq4K#1q)gb5Q9?)rm?Ub%Z}^^(wZ3gJ)(mgHX+YZt>wDPMN00bp(t$9)}9F851i6KNG{AMr}4OyK)D`n-cDXi*tw8F`le7M9KGpB87MK$|3kakS-MLv@jL<c7y^LMcQfG+W_UlP*N5OE3mBwrTi`zlvt2<v(D5)_xCb%rdFX`?^j)c4a|BuTaJhkYu%#Ar=s+w}U{5(;Ohx<dpBwF4JXrgx)|RV5BQAyx$HNP6?N6yu#+99oL3NA}x>|4O5oDw@S<Zs6J==MH$}6^mTTidUT2{F9;-Xo3aSD`dfLqVc!cTI6LG&~=K@%LSJ&bT+357(8z{E&Pi>aJV1J%gh%a4Q<YR(8BdY$;EB@D8(&oo_di)s1+KizJTBK*kqAWHCf?&;9)1`<kyJ54Q$NdKY_!q#OJnN$lv!iwzyQXyX+yWci5@@i{KzMr8(RF^P}@lBf`KgGCbk)nQ#M9jRbh>N5-9hc>gi|up3s>Zg$1Va1DTXC;d<wsgA0~o4qMTwC<1%%wD@}lKA%+sgfn-+@UIPmQmZ0BQJ#^5)1{-n^=>XALfwz@O}uV&)0#@m2{-?j4*j=P1=iM%K7OtYQBY_u~wYn^I(b#7OBv_x9S;z`>zsazK>u_T6|lxK-HG}CYzfhcccD`!j=elW%bqjN;h{aV~6iqW0dWPh;a8PB&{X^f6+)Q8il(`i^1+JwH&L7ZZ$cG-T}gj<wv*#)Zl?l4gDRUEQ`KpX~Y5utXW=mOI--#X`rWGW|0bdudMP0)9TiP{oJDtgpVR!E`~#(ao@?C**d@=2O?d>EHh5&shU<AIM0Se2#Ly+bAk7Z$aDB2xhs^9{2@)GC@l>Dq9sMJ~VS&fhNPpVjfN?$^@S*yt3guG+wJaaBDlr#`U7&>d1nldZJ|*n}{;qHI;sKG)6q__zva{^0z=F^i}*6pLPlmw35mw!-O)c%_pREovm-HmF$;+o9-ybx~GaqB218Vkkiv#0Z#B3;tCVaKr=!9Mxx6wfFW=2rG2%zX7DcE068s<U+p)MSH75Ac~$fL>VI<5)#ODR{)pEFCsZnP6U~zQp$%h5#IlyL#L1t9NK}v@HeeZe+?K7q6%GunrQBnA^ke_J65BWYDnT)k;1jCJ8daYDDM7I+uv)H8MP~-{1gZ{JH)n^2wTJ8RHLWQ+RYR83fAx?RN+{ZtRoZi41K;g>l7H`gm|cNh*TU4179?fL@Z*29@Z9}d|x$P1cC&(ku~I2id7&}uZXMW`v(r6_jS|Bddzn8h!&enQ)0)!2ED`X#T9OPZJ`*Sw)+gIB}`4{dW288asuoC^Xp#hI`)$PpJKhxxwhTLw(}F9qh5V9fqy0?Fh{6ApaAbu%QMV^wMmzBRPYF)*Zp*+jTO_dMaZ9A)(uaLm$-51V1cSVs}&!kyPl&Z3cHnGWoR{61e^)K(qczmYV$h)03js={a5GL9+(!%(a>Ac09sl*5Q<BwtfO%m)j0*IlH~O4Qu5HHf*m3$KNZw`Yy@=#88ThoYJv_Y3EiW=q)cs2gI>!GZ8SVS(Dqvso#|F%kR3uECEWFyqW&C_XC|Tb6h~Ss9z~n4`QG;}JfMjT_u<U2cPaD=hEHuiOBb!vVSS6+QzAG#ni1)@132)QH0FO4VK!2QXNlL6Hi7Wx5~oc69OwxMlSM9+G2S3V5#5*FI#fp5EpuYShIzDKRIpBq_L6Rw1V8LAx)J?5imS0$vq_4O-kD5~F5)AvOf4ND`3yWSw?(m4R3HF-0y|u3RmW@RWg0k|i(|m);HWNPt*R87{Eo(WZZC8|thU&fuBRRRGJWfaxgtX~EjVnJPKGxy-|z&2$<5f^m*dR#O;DnoV{lq-PZ@z98k(Pg>;fu+oXCqcuzop7Pi1Yv@<^C?cFoLmZD6>gaay7&l33`w@=1_9Qm+AG&>Vs8KOn#k)Y+>5cr(B13=Rj*yu#dcE;<fyQ|*gz&h-Hu?b&W3FS_^FQ5yG!pkofcULOb_{{}w|55$Q7eTLj*IO@wJt7e+d^i2_e>)OPs0I5|XQ{DqXmQR#9BZB2iraYwB+Rx2g$=o!(1{RPRB(RIcRTy8^L4qMZQmP>Ix}QjvRWvjb>8WPs*Gh>-r2{2*Sr<M;ZY)vkU{(}=3nY}{BrQ7F*$+^L1Z*=7Rd|eq=$^*ToV45GhJ-ce`r8-m-U9vNwE|Lq;;<9PR9^JtHRBs8Cm~0d>j-_gR|=<RRAgu@;|nGHS%yc<OZ-U_9So#Fl($hsw<7(CE6q^3omu>0B$ExeN-LB6DGuSj68H!sS%sO&!mZHo{lJeBk$W6l=Bit}HJGRH)TpoiWTjL>3{5$+;XuTzF(n~1uVZ7P1KZVRfrRiX2G)Q!Bzu^95Pl1s^!QkiIn#kCR{qQ}P=a>BhN3m#sm3YpuHMPeK`|CN`;#tjQ1mgufr_BJnIwF!^dDuK$Wt7uoEC`qntAHE?VKiLivZGh@Uk_suIbH0wd|&iY`HGm{FdO2Ci&f~9XSR5rax;LsxX-?<hP@o^IpuBb1n)qsj_$sG1LQd55XiFm<#bV<`;%14tfbl8q7$Y<w>xp*pK&rIL}!+E@0?uh=t-fOK&kRH@pSrP?Q}qci0#7(=CKL0eYNN87k0JZ4S^lGXQ4c6)cQp>_M7yUorcRFTUE8l$4|$+d_Ivj|;BwO1_vGiUEEBiUF>Bxk^QJ;9^hMd$H-VM$=G3H9Du3vp+F8^|Br6z}X#*qJx{Q8@3vva+`laC7MEQWK{x$&{iFwLUU4FB0H&)0eENg^n7h*jB$B*`^Yqba)7xQz%U3BBw#RsfPx8y3jz)RNDnS1hB46Kfy6<BhylYy6EY0UQ)NP+NIb6}SF#8S9AG4#Q=2q?Fr9X$n`?^RPc^T5pJ&c}%-&Qg?K8^v<oxV)i7UJ5*c^8M{BJEeD_p#b9%_@*(dNZ0A_)O?4<AKuhS#b1BuGrOUJl>0_wDU|DhS1B%n}8YK}LE1HKIrn_p^%8WPER1)h;dPG)jcW>0rY+k7m>HXjD@)T+c_Eb<m?JI@%#DZ(DB19EOb0rZ&d3V~VIviFEp@w{b_8h<e?R?V8i;?@F%6%=YvgyQwnzzekJfn-0ZVn^wXJI~gz!m`TJOz}Eh-evmaQPgDEMDh;yp`TGqqzeTu~-*ZL$K|XZnroLbAVlyvZt0`scjgr43WXY6+Q!Nn|$MS!FKO23Kv9^#g6&8rxuA0P}Cg1PV3_?kNJMB)1Pg=KLiIJ8qpZ~$8%nrWlE?h;tOGc*jo67ZG?auv8W$|8%*B-g^9zEI0C$&{wrDT^w_2<s7UG~1Iqetp5$HTllr9RvRN=OA<?l@H23;X7YPKZ<4?uTiP>CBI6(Vw-}kHs^ns1!js>bNRE`LLDhoKU}r*M9H4wOyNHPNZwowykQpO{hzOi4+iE9H5_S8%?e8^*-)6&G}f)$S_6I`#LwPKp#@CLm?X;d`)#GzNW9U#AKYf=X{TiZfJfTUfl3(kR+8z5Ko&s`u4W{c5NCBc3)G}P|js_uVnPQ$G%^>M@`B}L#5noZ06@0G$sst;x85)Tr5m379d<K6u4OEfI{$2)Nz$_@w$Ic6Cc$`_+#HF)P^S-15~i64h<QPH?B%j@sddzr=Cc@wU!!BcDWVR*O%E!vRi|t(R85aS3l};{82;}Ns+Jn)z$r<iI0sH)CIaMPQ-$cV}UB5jq^*2i$y7_h<|aOBQM6wjG6g!orh^#uND)W>lZSPrzr(PW{5r22DA}?!qVuXs+6vciR#ITiO)^km|2(Yw~Tf*gWFJ@l@!-1MTUmsGo*#8WGzWZ(Or+~<Y$OaDg=GBM1`?399-Ej`;?Ft70!pp0}|4JgkY>qNRcBDM+Qcu0dYb`I3t#ayEG%tiDa;k<7SedTw5Q7+{^L9|4q!DEM~Us#g*tcuL4fgUtPpYWXUSwCcxrYGMYpzO+IQY>Nx*xi;u>Xt?c(#{)C=QPdOSh@?>TJ(}PPqg~-duEg$pRuFYh4tQ1Y})xVy{ELzs7*#1$jPzmRQF@K!pJeI3&Pev{mg^?!Fd2Noms~w+-BUXNF%58U(T{`WromH0zMRU2!18pp27<SwpV^Nf;Eo-FcDcf-hmnJ$b^?mbNwAkB#ab_X_U<}R8>r|MmC;3m&l}%NIK_L|;HUp^l_jZ}5^zXUzU5}Z%5V_3_kQa2?hY(wB7#JZKB^*a76`4k4WK>`RRA@M0SX6|dMFoS50+Vnchmi~jB;*uD$W2r@WN2(OCsYC|u|jOfh%oTb;9@}twT+V{rzT4P8TZ)OOHy`Xwj^6QbtnCGRH>;NW1k@+2|o8~hMcXXvN}5J|B6zVd80CZ_06>vMT{t_&6mw~BLjwGS$$mM`Pmq%=9K?OQ6%Z{n|i0~_p8<A!SRru*wEp-Xh1T%^<vzM%Q10cm(q^QNm;A(Jn2%m<6NlbQ`_zzb$`l~;>98vcG3uuhWjEf4$_Elki|!T^wV!g5l525-6-N;mQ?rZ{ln+s*X?k=!{JR0RL8ZoJ6c8O4F&JbG}JDNGKU&7yWOjO#Qc>gN$L|e)|C`0f)A#}`+Gkc4@boWhXqIPdL}B)h{%Ww{E=g8L!Vq<8T*;#`{(9AGI}mzu5&szVlvDN7f@mD_P+f_&D}*-X5{{RrF*L?jPY71)C|nYSa9xU1+ug5P-qV+K%;R$Kqv-3R^lrdZ7TZ9V_5P_K1tJdgd2?0s8kfo#VtG#Kmo%*02mSyO2gr3G#(X@<xn5Q0ZEt4PK1LXB^Z_hJIEr|Aj1H`00aO4fCN87<YPM6<Lff`Bf}hrHUQShF9fWrp~H|Ve*q9CAb8A+*mKC{oyt8<+j@!T^2#iQ*Sp6IW5Ou$^JV8YU{#o_#L5u-t;n83O^t>;if3L{$e=`fkWz^<gB-K2mnnW@TgptHJ!q~Nu6!&D%X38CBj|`4gh%Ld_KwF79*>6%R~#a^OypZ$XV@NMrGS4Px_OiI>`u9u_EqxY@SC(Z$!V5Ifp#Wj&#-WbusDRNnX#S4z2JQ`%cm9mItpA*9Nm}z7vh0309a!~La>+_tpRYoqsmp5t=BxYFSI2B^5xs?Co*zuY_@3S?B|sy^Ou3i>xO(LFT0Lh7-d#|)wtE>UZSX@^ZDY@xe8sFV&7y^h2|SO*EXDb<UIkZY!jMlY|qn>cFHSrW(!ToBb^0_y7|>nd?(|8Zbr^+EwxaWIIgGzPKIj^hJ7=2tawBc!a^<7g0nW}4eT)g1jmg^$#V+fM4G5S8Y8%*ey}yWq!$m9kw<mPu}tg45owC8l`x76Wu=Pb$+;<eyWp2H%!`kSQTS;&Gy%KfCEUEK#g9@4K7eEE^%+mOf>(y=BdF^nAsrmunW#IxKT0$NmU*{h_b3)blN&*B5UMHgMg}^o?XS}@D|*<4FgMC;?hLvy<ezq;Ei$-kEckaf>K#B9+Yvh0Yp+`E9c>I6)Jw9Aqy|R({zU|8j}>4lg{WiKy!?!haEV{rQO@2a5u$-47peYee>&SK-;~n408i9=f!Z>2Wo^3}T-V<BWUH^0B%gqOE}9a$ee6Fz)z`05Lv7}m0EbgNXggWi)+-k8y?_U4!yHIHZsfuuz(J0_NI+CVQ+cc+n?L0o64t=#!+l4_i-9>bS3y{J-npruIr?_qwDX(DGmW2DlX$I(tj40~IVv<PS*dT(OgbblVI+WJDUxyvI4o)Q9NG!2FpJ<QWu7VUx<qmzSDk0mouJt~4zEq2fK;YWt4%Kbo11P27$IK+t~D@?dfjm;XMjWQMq6B1hHu9!r&{<EetH=l2jYCG_Ll2aexmxt3@N;{CO#F*Sv+|dMVNRAeFBfgZF=N3!YQo2x{j1z5O;pPmO`E#+-ASb6*nV63mA#ta6FH(6h)op!CRIH3OjFjugqW%bEsY90BbUGD2mccIYk+6%+=ii_bYysx}BJ(dsfRRHx$ZK{<RIgtm%rfOxjIRHOcondJNp#&m9g`6^^M4!m>hJ7su(P=CqD}gU+HzinqdiQTU!ITJhI=#Sds|1qzeoByf1JAw5@D%K5^@p!ZDjzvRS)+7f|*<m}qY5O5~Y74UeR$r$B<lhlkS3mnS|YVii9^5H)X6w9SE`Lvt*HU{nD<>0{{^=Z4q$ac*_13btUNN0qhaR8E{3FQ)|ho|~=)DIMCPDs!Qr7J0xV}M**NotRdd!XMtCY+1CTWNb`u5k_b)_hiBcm1NQAy;YLk;)z)_uhY-^F-F6KGfLG&gib8YtAYng;Mh-)F#SmWb|Kd-Z}T*uPyxjD}EQKY~kX@odTM~aEmzwwj}6+8&gyR1X9fDZUR<RVT(fqCoBbMgbKw|vsVsU2wv)Xs=EBvf#T7U0S#`TX!cMha5<p0CiaRnb%5&dgYNhl*Xp_Zt1T#_nKDDnGn^zhY)B<3)MfEnr)R(|0})3nGs|^dyyw>@_9ePX;EUXIc@CE;gl#quHv(Ey@^V!zjmhw*RY{1$`L`+BSs%sB@Un7)*YfXdxxsfjXv(?4l0FjWSygqyQ#vS8s38aRWlcV&7~9iyY<c#h>5Gvkh6lARA(~m}N4u(nDDWZPMuNxRcMDU1`e`I{z#0IrEh#I3oOn%dRs?0DpaEYM6WGH-6>IhG=gklb<Vroj2v0R2&8LqQEUMlDaYO@tYIo%rvf}Xnt71kX7(jaQUp$KtDRt~YJoju06KqiDH=9rAE-eemU}prs;yQ|+V$1jWF{2ff7FV6%=Np412e;2W5def^E^sZHjPVDqFZuU4q4x1wHwYQJq@WC#KlnnGjLK$^rnX%q=aAw=jIhDU@ALbBx~ibx8;ani)DQomFUtQ{4WeA)ZPI-A*U$#GV13~FN+g?;u{#lEFcz?m0DH?K-^y{L0vj~B+)IZ#M~Qui45I%^_Cz9Ezt?pg07ejk7Lw}>86#5NCC;&ZZsA?wiA4^4*{8#FO0tiq6;$9?4qyoN28&sV!h^4Nd?!P!@aqoOoZP_j<DS}_#!e7Jq_7^efSh3~Y^UcPAx>mlr>ICEA;nH&cpS^4@Q0`#$Wfu9M8V&s$W9s2yZj>H&Q}}>UQ-L_-VQ4%0?iDezCGCxS9G=8`NWQit)CA>c8nhL0&O25+g7!TM0V{3U>g|_5rC`<kd%(8umF9J{rwNcWyQ*raBTpHC|xw{n5!*nj=gH>gd^ViL<i>t;$$h8QiHYok+PPf0AD)TeLQ8IkQwW??-+E=!GH^+kDd7tT1Cht{_0+)6o;_lyVMlOS4Jy${ah6+>_u4ik0?WawUa3TPFTiniDF18Zy3nG!b@WmF>GpC5e31*V_%5A^)QsqhA|DGVFFPEYC-+WO&zj{e9GCm-v%%J@el;;eC$W}+gh}S<a|DvRk$tCI!v3~eg!a7xH2py4;ndN1u!0%g*7Oi+c;JjDpd=I1C#V`z>2X!UW5+68MLg0wEBbP@E8dgmT;t+-+N;T<iLG~b3cSZlSO~>h0xY*<)1$l#t_(7GS3;0g;iv<S0F4fNfpV#(&qdl3+p(i$^tB{ZizEU%Td0PL6=v${`-PArM(mk@aRP|L8|uQYlXgA%2py=z+uri!EjUL(|#3~0k}l4W>(-DeiRl4q4On~`BAPP(0%;;Y+=-GixK>Y2)f(3&*3?zbpoSyRBB;vL1elt=BO>oo~Uk<lZ0^|-o6w>6=M3{4<kLY5q2fU=viOP+$T)?G4H`57b9Uoei1P%UTmY*2;lBl6d(Ztak?3}g4#F}*i0xJTAsY%IXTgVW#X{17=!Q_dzSyWxS-a%D_c+IQQIXs?*KF(I8H7R_uhqdR;#*~g6nT6D(eA*TRgedRBs4&)IxOo=Rpi^H^{BUbSVW)NP9t9VW!2ycxJU-G-ryh$_w+%=s+!+S)NXmpMn3_3WW`gn|)Q=<g<$A$!d0`N)piBa$@0hC89`XjJvYhlwG9)5Rg327=Jb$m=+$t-i`{@45!c1?PYAWj~|jiBK!o86o-RhmF8y@pEjOPD~#eOzW2cd;TeCBn##xoi@iORQEf1Vh9ptA@)yY@=$BfzBiB9^5pR&`hE^9Ijkf@1u2YCD4K_L-yMzHx|K1zC-0h@iN0H&~p3{SF2%lRy!A$~(_?GpOAtS+3Q2AN}f{R1vg`}??aOkUYxa-TumNHPYjC=JVCgn!fw@nc%{eMgmWO50UXT2md(Ng0>aNu<Ds)X*AVCzCZ5}Ns-_M2FI*u!%Z=~$t!|4`2A>S>PCK4muryWmAgHa*L5=njn}YgM0anVA7Tt%Ske*C1_P1+$$Wo$=pna=Sc8vUXX5bli%ITga9rA2v2eN`9^64B^VDy)s2gP1l=eKA`tCap3HNMqok@mF#xfQ3BT8v@DQ*fyB;u_W_lyUr?9}2x6Jx*D`FfQ!7h!#nF=A3wk?3y?#eq8Dl`sV#>&JCw21^#$pd}5OO4K`zkwuzDxFsmFfjbA!I(eMo)rTj1}ixpJTvr4;X29IlN3@{$ha{v#K{A)CBlU>Py&yV~*r5q|5CXzX}5>y%b!&cuYN%@jYntEO3;D4oM2m`1m?$i-qGz1u2--)i$%I)UjZs%p@OGG5C*6UZGqsa=<%9#fY@P>U71foXsV`M;aX4%BM{0glP!)3ZY+M)hKllOyHbCQ_!?>rB}kvOD<u>z}6cb$Dd2ptAtnc$6(}ig`g5k&U?li#A^=&g=Ga#<ex+YjM5eWZ4jARiL4X0E!L-2W*CTto(*{ZsE)36LYgm|D>bmDo*p%ZEnbvg0tZ8?6pX!88@E@sByZd~*p#}R0?3|X3;tW%%i1%E>CeZbs>)>TmBSqbbDB&RMImk}`WbiFmlN-64qLjH>lCo25M&ukjp3GAnTYfrImP~E#y4OlbmZ)JX)+k0LGd)fmBnTBrZ(aT$0|ym4*pQ5I0?2t6OP!pfF3(rLAK!{rPeRu6{g%Kwz(Mepu;9i01ykew5AVs#B2Hh^o=D=-KljRQZf(aq|Xr@26s(x;V?$Ec_;Th2AN({8tHzC_Q}n7aON603Jy3x%u`R-E4U9nzf<Vi&=2nRly_X6a}7uzZ1fQ!LrEFgAZbL%icq#Yywti{h*0PaM7RZ8juDv?I>9knMzV-w5PY?l4Fn7PWA><9@`|o$WoROvn8s8kGe!0g@&D4odsw--JJS`K%->tJzjK!SP2R1Efq)%Izifbfu^K&^=C!?`<?Y{~{CN7C4LeJf3(_i(9!N-p3=XKuT&^ymwKG#Ds3$0c_uvlPfNX202i;K~t^=vqm~_ivfv;xsTDk-lAloUOVWq$P>kN)dZl~KH*v5#7ld->%fCAx#*cH3}WpoXeEPmO4x3z+Z2q0@)`gGCmr;&ZqOKC{Ix{xkb1pX`}$V}$PV8}zlYpS<Yr8{FaK~Zq1G*Bzs&`KFC3BFjGM1-5~dB~k$d<d@5B@10ZcBLbb===SdSEz`8l~>w`{5&ToAj`C#6yaV)vg?Ym$BX(Ot><l4EY+JAcv7`y-{e}-A4D@)^)dr(N^w8T)%7;{srWa70Jx89x;w$3@fB(%YVT*y{MzE=A{U+8Z73JO>jeM%h?1}1XjFlk^FD=#*IO6)+y2g)8e8k`;8uFuvshuTGyWWhRN%gN*(F9;eCj<tkV4@YV)(6W;%*Exo;w{#Ecc3)bRh5;Y+Y0qJdDXEf4-5K$dsh376G7@eb#46p-6YI*q&1j&^?h>3@4CtI!W(7X(lW_m~@d1a#1XoK>ze9pPVgZa49)}ybj_z5V{DKxAIwzj&A^=$f_}+SP806<P!hb(;06m@FS}|AH+0icP|vK38Y5T$7r^Bj+fsmiJ(Tus?m8DK=b6^8sUQ%qcVb)GHN>sH~r$Hff<2x8cI+8#-N%gLYo7VzIMmRHlZA(WuOhlv&et?kLDh{F3bOb%I=V(H%+s{{o(9I5Ea#45C=t5nHQio1R&y83+jQitbDy$f=CoGh!lN<i$aoIO)M$%5?*PWlUPSaT!33^u~U7Dqg<vy4|r2qO)-29J(@wkU7^hmdUtxxhN{`6oNU~{MvNJ^!<hCRJa>%ffuaXV48pr|y$$IPGy;U%{saPGts=9i?Xf^04BD~Vg#H1n-jM*ZoubT@Jnd7Dy!Ykg_#jS*GHr^)uq|T#PP%vEG77HFrJoQG?Rm4HK|r$R##^S|Znr<iN{g#6PO}D|?tW$}2QVpNV2hHyZX+Az{8+Fx&gt6DX>{+`qtg?qRUi_%Uhy%qr!o1ghkW$G+<MPysohtngho<T)K0IZ*PI><JyWLc{FI#Wx^;V|x-;kMR|OxG*+LeUC}W@a{o~L*_J&djjCb{7O*4R@v?*8t_%TA@KwbjKNRp1Q(%Jziw1pSE51{f~0chVnyFbhHU%Tna`>=)yCHD(m+!_P)ngImtGXl4k{QAg)1zQQ&*-8yIhQvIz5PqCHx6My86HEN8O&mL5)G8)rq^C8nvgPQ~tCVZOwAG`W&KiiMe&{RiC%{Jp;fefkd0AXP72;ZUejGUeGP1<qvWuwxd~;$$2Nk}}3Jyz`fss?lp?wU^YzVSB#w>u_`?1|Y`$#7lCp!GZPHcUmX(>=YPCOBD<Nf<r@R<-=G`_1~KhTNO&LD%Q-GRnmp6|}YwXHV>iJ}qviU+$&M!yW89+E?+W5eH<t2Sb)svaZAPyvw}Anp<L!?00eU({Tg#~0m%55Zi4`G)069FQ#J_!%}ptGOi~5-n2Vc&32s$t)gB;Y#Vx;i0%H6FWZiaLU73L^%f@i|RIBc6_BC<bE32<GHX*b%8Pxc2K8NfhW@$Waok2YMiu4AY=Xl<a4g)0f=Y^+78u@oHvDy)VIpA(C3xWN_y6M>7|P3sTkM@koZslK0vOJbQ;X7asY<uHP7E3`pX<ytDJYwiJkwvshVPEsXnO;YO<vV@n*D_oXj#};;m%EN;c?dsYZdLz%{QH^kZ1Kg^_)!%-bL*6l3g2wbSuD^gv{Pc);rh?Cevl{QZL~!6B8XZ7*uvPKHGXZvh^Y2I9;^zKRFg4rMDitm-MFy$!v6B3Z<lxLnXY(u|MIZId))2J{8p1{z7Gf9~i%vyt~ZXQxVo&o9k_oX>3pBi8ivk?q7yTJBCGwumQjfkjvhMf_8KXK>NLIo7nCmD`qwY;)AgY@nVA4CQ=CByUD!6XjNuBU_KZFbC_;g7r$uSk~*lFugh}Y*lfv?!k#-@webTWyl-qd$oqkisibpDr4I9NI0_IVI+i3ONo91icx0+b-U<*D+_E<iP}(bI91WcopZX-Z@G_V_Ys$O7>Z?l*m&W1hgQ}61zWx0BZk<^mr*(6MzLa*VOp)doSwI8PPUi5=nR7c>DskZC0rFgIbs?-^PnI>d;{AWtvEOzp39#$85HTfwR2GdCRT~fY}xd06-xNoG`bZh_C81Yhx6I<Y$4tLTUg%&zX3X;axNQ>0JtE4dOlMnCO~YgU{^ytv%G_az)`{W+|?zGw@KsmopdrAcHmNgI%Xw8?qogzA~p}AY|1~?SHl1wl3L&{Jyha_n=Rv^vfg(~I!+?^14W2PACy}GR<2nO;uW|A)k8CC7hs8pV1j-W5OZoQV8=dQX?672$GIUel|?cFlP$z)%C*yc%NZPayswg(d7rqvh%P@)5_51~TgsZ62+MfxF3Cu5&2RbQ`ScT(zNDGC0XD*>F@P|V0&svS(wmtcQnbQj0IQK^30n0jn*H!JUH3IR5Tj}^(C4Mn&Qs;Z1jS`kHUgTL%26dLBOn(1dfZ(%9R$cHl6tv^NSh7480$>y3Ez=pe)7)0hC+O}S9`ICYBHw42&Y6t7+m1vzF(*vK#^+-#u`-3w(?S=pdg8>58zAHDPfiM!{yQ#Pz-6>$xi3)DnC?~Un3ChxYt00Y`dHO;35`?|C4mYmeo}a_7`x{9&3|51_FkzGy1;lQ?%NBrGE>2IYgO7sPE-`DE<5Rzc5qDozP3ic!V#WDZ11CheCtiv>+q_B>tpk4AaI7xoQxKF+e|+yu#P@@Aa+;BZFL0{OsVJ(fMglc%Rn!r33au1v_A+M9*&o!!(HH1cFfQoasW>g6pMea!<D<r%1Bb*%i-J+?0hcDQ^}l+UhO8u+#zNgCz`v;k)Vkh6;X}T;s*vgae;4QL|0YOH^{0U&9Z`I><IJlwEEOMpEEcIJkGW{unkYVcj~fkZkm9MBPWpxFoD2Iebi(ke(d}E{*>sAV-4dm)D3C8eQt;IquE7<EA@YM|>@RO(afA$O0qC^mUg-X{(xh=RhGKA{dJO?c<e<XxWz1!#B86tbeks9pSIV0!3+|LgZhm!ROArJ49aulw{^AAwVOPPS?{w3LwxtA#r8`f0!SlFc^lB)HK=-gCDF)UfcUJ+xW!)FVYCbX6Mu@WJB>p<$i<wratTk_hV*!d9>+5)_2%*2T^7(IVgkYlA}uJp^*S$50cTLOB7t-#w6^ti^&xaR)JjYFyJ*7=(6gxu#nzo3Q21;AiX{k@iewLzFL>7U(PavsEkMnsKY`@8-O{u{ffQD1>TIS7SrZFTzH3CyUYPI(nS_ILN}Wmu)<(GTqD*G+!g;lLswc7Kw{s^QgXtoe|x?Ui(5y-UDc!i!-)UGLPP{EFA)N_b0RygGVvic5qgbZGDsdB2{b<k&Cw<?7^5CLZWquXYL=n01tsDkY(aqLm?1c$En#m_jIWU#ZX*iFD#r)|b9BX*vOg8O3kbg8ilKdIQ@h;WHk82&$OI3J;m3wSn9Y@UU}x-$7B?*2Hdiv#EL$bdg)atQd;3n}Tr8)A^;oe)1T9e3=WIk%gQ}2rZ*AHGi?g|OMWqfh(ogLc-(@7B+F*;lkXL8{ENE{5&tMsH<*B%|3Dqo@P`?;5#Jl)w)o}bhCPrsn9g+r!pbj|#jH}5Jd8du}rvOQa^ehK!Kok9?W*5)|oF?S(Jw{=af8zXRlq+BL28_leV6nIi2+RrjHnh|g_$Oy4=@`+o9OYC6y#8!5H5}Uj1Wdnu#k<%+P9k=rwhZs;lNSxl$5T;4bx<#WZ~o4^ajJYHmxXtzI4Axq2-WrNSMJ;7npqyGN!VXQ#0DDkCoKgW)C6kW?Sr>(Xq-+_1tjk#nT9S*oOo9z^lAm6&!(ANm8~n%Oqe4WEc7_O8u4hnFb<^JL4aHZfE=lke&9Q1lA!tGSFT}wLuHe1x`ZN;(LkR|Z?z%_;F0im=lprB>4mSC=yL0zdk<BgQ8Z@G!w{Ru6<*Q0dJ@Bi;-5P+Tc(-FQp?E`=tqGk{z>X^PUgGL(E}?bo(3GBWxXWh!DPW~AHS7Sj9zk<$U(!4iUY#w4^j=-@Ic{@s+Y}ecGhg>SRs<Ip{AYpHG4Ln+sm<4s*Y3fa{fGif8d6H1%wWdj6vs1C2Dq-Osc;8)Mt*Z(2`l31{tiZ`QzF?3I^BMek0j#Op<*=f7d9q1g1{78!SQ0@fGyxn*$Y<8KO#pO^T(~cRr?W0{MwoqnCL@gR@y6&47+w0-3F+2u*^x7W8Qxy+1=u{|}~3SgIlTO)a6j&gG$E7+YXRmMs8irXfWQm=gqcs&I&#VaMRI#ysqJSKw(wlQhs{sX1!R-9QmXgcr&=N7*HH>9fF@;R5$mrF9FJ=9`SL!Nk0*2F>z+;u*PcP>?&Ao2<LVOo}Y*&xw;auLn+&&I^7ix)=B>u3HHcM%%e<K6f8ae`ngGgnl8bXV)WJUD3HK5?$xB$9%*F#cC4<U7l#BS|$>>e}L)*oXJINysiFKBF4};9i*j9q8HRMv=G@#+{f~sR)9@3AY+IY5KoVB!mD|u4Yi^4YUGPkk@tv{()m^!>5eweq0#cWB)ngycDd3bm40NWp#!>C+;$wAjv(*aF>sh9`oG0$C1QmhEnAxf(N-y+la8{Q%19FYFDTxbFQrSC8jOvl!Y;c>36c$^`!r$%vv78ew*KJ+H=Nif{bDui?W*kV*3x=`)*<w1KuV1ls~FR>GB;m3<}ocaH0PJwMs}W_%gKI_Ga)1nw1=<I>CI}1)`F{xlgnCJG<fC&f%%y3LFAKPelpSJG%tiZLL1^2O8hPaWroS+nrQmz0v5VTWDEUUOZjpr3t_*AYno>F0<SrikFK_hpVk792d^CEQlzQbW_lCqDK!(f5C_HBhhN&oIb9|wD?BA92!@W<`YJx9#v<7%xf-f2MFiq5B}7Bf%h`qJEQLi3bs(k3X;+F8?PHo1Sc3f%4BO#!YSoL9`2zu@KbD$695h|jA-FDd|4bf+eLfxgzcrUqZ|UlXbIYA-ZQdBZQB2rvk;i2=k^zfIT1<&8n^}%lxZlcFVFIC8LFCtS3={(44*F#Q9F#TSP6T|fk;M-!DxG60(f=b8m{qNd?mCNFgIVc{7kGbg!9z2aGfp)c4zqPDYB&I%V&i@_raY!=4Mt9CePfSk%fGK}D6Sz*?bKJ2!Uj2>jua3W38^Q~^j`bgJ^O13&VE!NtM($W2Ws3oZ-R#JdIs8ub>HL2L9f*a6hyKN)nbOob_x8WuSM$~eb?e}8cExOgt1?eJBwig7UMQ{;j4Py$mENI`vCl442pt3Aapn-0r5_Vay{P@F$YJZaE_RyP^KN74;|AZ!zc`jj>jL*`5*=j3uPP5z;DQlWI0o`gAkg^UT(el0_ukCE1Pj4ghX-_%0Tpd7Vco>`@pr#sj)XIQ8j?iK>kL<g}GgFklEqr!%+_vA-OO^cW2GfLtOH!PtJa*iewy<TMG0GSAyGXJsuGQuNxZ#+M6oiLL{x2bLFo9eq<i*<w@4llkf+5Lo6=JS03Fui@<AroNa%g#Wx`u5Z8i?O|V2DBY69k<O}`bC-<RE18x8c3qz&fMytCrFEx-lNAp?Jy6Ya8+lLt?Q)h(oY_riEPvZbvMlsT%q6<sb4$%&v@x`X*BMcI2birxffl!6TWCa!nK`4H<>kwV~nw};;Am~DE(JbW+Gp#*nC<8?UVJ#@V)o>>coK2L4u@EYj<a<;KLRt0?P^i9ckb(b|;!K<6AaEbQ1>26}BR6dLbZ=Q1bFuNx#Aak_!=sL`Wp;WSji7zA<s*XnmPQ0G7pEh&XQmM_{&c1~T@K!z-RX&d5t`D;cf^ZdtaquVgVs*7D`!M7ED9n<(xlXq!-k@?UiN^Vf9@cI(fpB%f9D#WS1%XB92YbZ$QHbwJF+NLTu!84RW};xkMIcEQsp}S)=Jdp0>(QE!^ouwAnSVg2r*27E3H%NAYcMjMuMo2Pqk}CHB2+pdJtsaO3G11JBAx>M1cE0RP%nqS;LI>XVSKh%=fsLo-bn8UA1|FG)lI%7rC|~{;a=R#wQf>zL1FYU^Kk|73J>H^EN|5K1f(&R)7`$iQBg38NNoYoxMnxB|9HcHc&9A(ae0TZdV>@IC=X3I$t7vGr*2ACjbp#`<^)VH|%22ngM~F15Q2=W0~BDOD~)eZ`My|jxXT`sx~|S7*w%2;Uvqvb|f&6Q**zuiM)?ky^NN0a~Rb?rG)uMf^JcCKTj&I)PeTY5$!v$P}b{!75|;%b{kc$94B8d5}>2*FbOQ~c#XBcY#A#g^-M(YjFwmpT$KnoIiR~#j)rV2YjpN@)Gbs4CFpZ<qwI(Ay*~?mxl8##B<M9z{(IV#s7*%20>n)N$_lM6J3vXCHp8%0!TdV5E@O{Ft;N3?qSgj|*dJ}w?J^F%RBUmrln(KRbArkuyL+ch=`CqfL0Yg_bsZoF<pR0_@B-_k2nyG=ix7%<1$-jG3-Tju8DFF@_L3blPO?W*A}Szv&IPmH{GLVdbH*1ae&oRe`re*gC@Fjxoi~E@&(`kl93cuuoiqJr4b;yXzIYMR^tA~CBcH@HxIR=~(0J8oC>sYzU-LW?I&>1+;2NmYIO%%}ra8x~fxm4)EwBq?V=l6_*}S+hqoPYjS}jv0mJ7LGJUgeHZcf?D?i)P*dM*J~e7$N#wbxHFuXFo8Xn^)bwX{j7D}4B821C2v)0TSHPvJy_mYYx(iPaC@Buz^z0m=0W>Q>{<Z~6cq9v&7nu92F^9^doR@NA7Hvk8%YPH99sLrYgBKHZ^9h`;mPj}nP5z}5`LNCGeH?AE9YFoY!xG^~V#gp!;^L|ke{rFu8R?v2nnR@}t>OeiWnVRbx_n0R*X$%9pcl0o7496EOuOhh-_6{U|bX2*ukoQPEw!x{zd2s2m)?F<+%jyzC<Rss1dj0c4QM=GT@>^3>?_tJe&lu2|@kPIclMvOS=R12dg)Xvoi4@~S^Oxe>_<2CBYru^nykVXpS^B!uCa{g=TG1d955FruDFeUvRd7m`1zw;+ac)*Zwf#BzPR!!6UQ*oeSc~}hx8C)H3ovs&yVG_`US{Z34AS_ZR_=zk?<p@I_n9?V68DLqp4ZrhcGI`%T4@Gs3f^~*baAp^n!Wk?PvFfBUNw6tW3)JUPXpr!5@Y*GSXEkaSK)s*rdkz%n0mRzfY&M&zVyaL)F~R+Ssrq12kL@T3pC<f(9I~)*P!~?{%VkU9pkUfAu~gU<lm<<kCX>4E@kC*0T#PKd&RJTm#r1ilM~dESjikvXiv7SQ=n+Ec@=<VjSVf=#v~G4(t5hl6d@%tE>&07uUNuZDr40Tgk#|@l9(YGhQAeY<Bq=-{O0CX2O}vift&gg8MYE-~$Sj4G5CGR@2>kF)8m!<@mnTP^c$n?4%OwhJ#rI;1&fmQ$W0tY6|NX)F-h&YMT)v<mVUyCexv7W`m+G8HdH@Cz6o4>%Q;k<se04(6SvP7GKs6vS0MZbfzt~y;0}hxA8P#Qf&xZe)<MZ<dEb!gwl#xCU&gmUP)9sLuP$$lTf#F5E;TxPvB;@0h|DI$4E-*lx!>4byeD~mV(e=|03aW`B(Of2P{@(0JU3>Zt`kbvJl&(Qs<`bY377{#m(<!6VkJEKRW$<8XQ$q>J(VaiX=?r_m|7L&OwAn|>(J?<d2-{JBV;vuKC%^y<3l0JfkVHWHW$c#J<%Eu(^L=(?@Ifl!YbareIQZT=Hh$8fg4*YdvTegQ-9p2g{TRasVf>~Rg;ee?jo{Ug@nfX$ArAuoNjP~U{5^Ev%<CqE&tZk}Gqx%!9Hks9*8S^;rq)#eK4j`~DP+oTvOjEiPQn?Z`#XHTc*56Uq>!N#927YC@nj0M7E;%w=p+iJ9;K2{Foo?YQ+)2Jf*BZA{)K{~d;EJml?@%8(*=o?)Q4UpVr&SBOnz}KkL&)ss?IRaC<tRsZ`Ic`t1}a&dWJjWx;=W&u^FExmNQ1D@7?phW)gO2lTn)U(SJtegtU2KyJq_<DQ%7oDUq@WDJUR+Yd)W{8FoL021@@ye`omUAjQI`3`In&_cKBp8k(t7$aFq?w0}Yp>OI?-X`(>W^`fq+`?vPF^T*{Xrsc-C6h<WdZy)j6$&R#PPS?;qUlDFT=;E%sHEn*~5dIL4h=_#r&vw|W0dYztGV+mz>~srS4C2Z84?=&><$QkW{QEUY+lud-;w|X)t}!D~!uJ^Hqi<>~EOZ0>I3p0p0Ff|E32B7=Jkt1(C;3e$rAC6c0tp91pmQ{wF4ETz*(sDfsqB95{Um$*pU>vQIV1dqQ!<nf1H0^+J}`Ur0U`rpLg-!-V$k0{7;p!kQ#cH>HI(sqIvO>aj}EI29u6miC7ktG$A<*31YiEqVdo8XBuCl``{IJ34W*G`*@UXV!yDc(UXYt_y;Tt~5W4q@$eY^PRM}w;g`mdo_ol?5U<!7f4zy}<_^}R)NYg3`j<&Gi%B9u?78}ZfiGssr(dWrxmQKok+SN6L5w!6ug~JlD9y0A10TTh^)}PA*i;Z&Zwrh$xsj*6BtHPEF+f>P76{bO$D14{W>F{%)pO$kVpH_3Ao**|p-eKP9tgmejb6?L7Y@lb0pV%kXvmX-mf!Qv?`iJ2Bzp4<w*=#-ne}}&=$6SO+t>tByhXmw+YkVwbYtkSnXjIm8mV?V?C%%w^_Mu20Lhqq^<krWcT54A|v9L@`IG%7oU<;N;qbAN62pbAhC>+pM4u%E>^8`d&KU{QZ;^3`Y-EZxTMYBnc<t)Xjrfy8IS|MBzKxvr`V@v5Q(6D1yx~TEoEgIT9D-Q_FVGy7S1V?8dY7>i18tquYp;n5;f@!YS>a?k2nBOHgXYf0E?W3$os8zw?vI!Os59yNO3`_XAWEk&KrkyBic~71*hx0%=*GG-#jCU<I`c>aL^EfEfjSOdaHYid`>S&p(%i-X~tCe0;5p{TDP&%FIT7<e&*ENxO9A_Wp{H;p`C8I6~@T4#hrfKR2CQML)1p8b#4|DZS1NY|CT05N%_rp2doXfhFTvRtY)6&vKbpz*Sz|~6u3|wppBM_-D0OQ<aX_dDB2GZ07muya{9gej^C|kr79C!kNpImGl9!OwS9VR9;0#pf4Kr|L+xnNEg{ZUY4GL(!3doR;C-Fxr+FUr=Eo0)d+TaNdIes6X=hb+8?w0F4m@_*1F4FBHY!zU$$YDdEmZ->xs31v69KXp#|dB&$(_+EP|`=Nlo8(S*!WRJ1K24nn4XY;1?xlDKbZswT0PdsD$8>2|j4)k%YH0G<7pPsaasq3X6p&=phxP$~&kg6Sh?}jb>#&{c8fL-jGfq2&0vHSg=+0S+4(&OeM*SY?PMiq6p7FEilJza8tjY$ui|Gd{^v>sjL&6wS1^VJKX6zjuaLMc&)`)$B!-2Y;0XOZKn>m;=9T?8#tkn9;dx_3}=7`sVc;mU;sOJ@p-ZN(YEmTY$+yKcJ_d-DM;<IY1|P#e#)R5A2s`}bqfMdR}td{3g@i@CX-CiL3J`Pg4Z3um-UK8qlj*v<yqwPFtydLY&f%0`4LmHNci-qOCRQ>j)b%3iN1qi^+oMVQ?P7p6Mk_h=m*hs3k$v8sYuo{FpYup6azeJwdG4of#gz_3%b!goPg-V#MQ%yJoN!{WI3i4J!(p(GC`j}V)O5`h5nh0QK5pz1uOl^pEVYZpQk&drWA`<k>IrPrpm)3g*+H>)#E#%$_TCe5_F)QZ0}3{@(OH5GD2avB${lA$nXGPUw#GMNnH&I9KmHfS{_PUk^lMXXBK^x9Vihu0j!^=83b$8okQwwP9H2Lj?$EC(3R@~#7RQBZ_{fLvV`ir0d5eKMI$=D}e0jwS?D0%D78f|A2hH~d8#$rpBk@<4esW?h=~u-SZL_?9--EQ~UGVEfu5_L}d(^Ou`DphIeu3O75U?al|eU#v3lMH`!{8;vK&dLQFAo9%IAcQ~E*(F25*xojL~S8>icSlf&`78aWb!aPN%+D$#iQENGu48pMB$@AKYVW!N)<}_I{kHeeBMpczf+SRHz8FeD0hvslVY&aYa?4ElOPqy1y>UzO;RUf7#1kh|fh&fWv^St(CqiS_*5_*gLCJqk*Pkkzc4apRsVu-v*giy-R4L#*IQ0nN)desKZzypbF#|*&+Lw^_@&PD4gJzp3WmB1!Ej?HC4E3nNMO|(^1(uIXGcG5W-`D7Iw>SMUTyVd2TnyB=5={?(k9-}Y-ARv;7<l%TY8jRyS9e$+2NYhFXMX2FYK&V182xX{2Mu8Cm0T=-QKmZ8)K2a=(+-<OZ%`{KUffM}_HeC;D4u*_jmZtu7aNti`KG;J)5I+!(pz{1TDdz^r&xG`mC7)TYfF4G-L>OO;q|i6_SonqE9zq`c;29>BcS>$(1<Rv0%My!&NcfHa1+(Jsq>T3wm-QM7Emwy->-8kLD!mrx_4PUezO3LizPK-v2CVPa4IwK8ZTsAtJ8l3#2PpD~x8cML4<?cM^&T#bSGE8G-y0}5xatu)QM-j=zfo)zXvqIF@Fyl1cwO2SX4Jpjw@j*|v;QWVXM={wHO!eZW`JtX<N^U$P7)2iN9LGS<~!ZtR?*-lRw-N2HY0(|^lIlzcM@~s#%q+4TJpYO@2s0Fo^PmcKry2%3zJAkO+US+QM66^nSnyi+@l%+?6=|4K~M&!LJrK^ze|(II~NlljR@nMs0M*G5H{nQL!Z!o;LZp&<+pIwUDA%Pxp7hCD<vc4cI>!IM0)}hT3XuU6B@oA(XEpBb2U_KG}$r_j(s*N)_Y*O=>bp*>gQgudv(OCDJ2fH+zj>5DyN}Z)*g^9Nz9x4lULD1y1@{7ONG|hMnJT;a3=Ro8sXDh$;2B(RKz~mD)>OUZmUQ+XT?^1ICa0fGasaS7xT~6(+hq`_yMm{IU_=IG3ioON!N1|TJn>JYq@HWc-giiUMNIg_4h_iQZ!jo0hx)l%e;$JisEpbM>%^z&F4)+oT_9kndldASC2Vi8vGe9eo#4&6-x;7*4qgN-$HMyJB>i@(;@Mld{y&F5jfUroypGOW?$4VVsWN}0L|uctv|F6Xa(mEbvmPPKdeC$2<yiu;$rdf8GbOsxkA;sKeMOGFttr;yp#`&NLT1-r$V@e+NW{szz?k=i!MevlV7f$^W|sZiGf+RmBlY})D4`|wGsVPz`)6Qlyao{o2)N6#v6Xu{rmG=Bu0t969CrZ=!U|pwF%t~iGMK#F7!}=&OjZjgz74hZ<5CjnPOPJUaqe>Zs)|~65dv@tdm;f?03yfUj>$dl&+wB2kmz&C+3fkq@XKawR7w#*|`AZ$K?^C)OlFX4A^WM&|!3>3%DKI)MC$sd2a2DOpps>N&OwN6v;M@$&h4ZI`ZT$56Wv~WKm3%9@GcaJZ??NMP$fvU9@w-^QQb|1DW_N2S??~JbylWo4c8)r#pN`5QA38n>AyeK5fY@u`)B*%%L5se@9x$Xv2IB+0Pszv5m7dn}F;b3n^CHMN`X~bQ3I`QS<w$#wtjUBx7>@A(@s}7}0iJHdNwd<$Oq{(ue#$PZ<IYPvA$gb%9=>7-v6(EqIW3@>vhnk<noh0S_h#&AqaXPvLwXhf@S=fz-RJs-nNt1I-{m4KEvXPdEVXwbBu8>PISWj;B$Dziep%&Q{bZY(0J|>dG%YD~8s_2#+VPO+-quow;q0`42fMZw)mW7Uk;!HOV<ZfPdE{iEbi#WCdjL!f=-TLdh$L{V_PBT0UGE+ZJi)5r*TsIj_iLws}E`aKd!rBq?|ojIkPLfxOZpntCJd0d)vs8i?4|&om=oKvaAP3ra#YZit4&%ndR!!zhQP?S+?Z2)6Q!bcPP&2pKXpRq{DMi0KJ%E=WfreN4CLnfzX;8+9fL`L?E6e_EN=Juof6#DL=>e~KBL)w%@#arb32aV)i<^G9@nX{^wEXL8Wkk|ti-e|Fca>r5c*G_Ca|6{8yN60D#+9)8HXU*2^)weDI954Kslwc&Uawe_13s9OV9*&b)_(Bcv*teljqGqGi>qC@4UZKJa-Td-p3!5pe{>EAl@kw=rY0>LU!(~(nq3+T%(PBFmXRWMg`=I8BLN}%8bPP$4iS0dN-MsGbv)c@a~2%h#gWA>C3l6N{p#+wLq1K5h2vlc@oJw>U<B!r1<NRMWwcw++GN7x2C%ip`2h{yM-;!wG|+Fp8q3h4=nc05`sECN`?jNulCxB$5Xvm;VbrdJ(g4q*2V<TB)(w+-QZ)lxR8ahqTf1owyP?uz(psg-~Y#;6|Z!6_nh7?T!cz4`gt%NVHTIM~>BM#wQ!?(6>qhN}1QgozQVfhzwi*TfhE3YD@xt@c;h9@hH;c|<VAk%vlG(+^d0eLklIa*WAMn#**SyfWM(CK^*`N!(<??DJ7!qx>Cw;s816duKFr<xkCbpmWa#;Fo-Rs60vG3=vwqlO&4}`iUV0v=g>uF6S3BCquJc52Kot-sPN2s`7b7W7xd|x2$!?CbD2htqSsMr6M{uJS7BWh``&@QQhFeyw>Np<3iFcO!_Z03J^P-vt-10tx;L5?>)CVYb++iYl(7mlbGP3{EnP!bkczu;Zpff-=IQTBPWFK%x)1;oIbo!4+sxsYJ=+MM1dv(3j=AOi}M~xW0AOOElVC^pq23FGr9nI$Mz)(GG1d?bm%m^i;8xMEs#3uOqIFWlO`boP@?U0TqiU*#a0Gr@wyhq^-3D9h~{R0X*n?hyS%=Y9_doDzvF;1ov*<TwFc+rlnz4@@w-c5(LGei2?|E0o+am&;%o?*@;A|)eY0c+25W6<^#nP#aLSvAEE<ziceSjTVAzPT)V<dH6J&UR`Ts~7E@(%B#ry)5x0R;+FDD$JkFn;gK!sv?_8nBktCGH=wl3>Nhjp(oPB0RlZ=<~XQ7;yhgc#9a*rpkSG?xV5!g4MwRJl2RAzq<?NIHWCWGm8(*51?IOBy6aU=3iGIj98*Hw^z&L~{Ngz*)77b->lYRUP#w+d_tp^kuH4%q?Z1Bq#2*Wv7aYO|0=KwI7|*U^km`t+IwEW@gq&@@fix5~bXJW>9)egp>m(b(YCZm-F%gT1J-iGJYoR3-vb)x)+T^);OdcQ=T+asDp8v`hx=FS4b4#mS5KbR;9Dq6JM9is56CvZO>p+8Mf9wKpE+}!x?@Y>$|4()s$G6xpUX0+n4d9t}~r-#%fKKVtIz<3sRn^T7C2Y8oZ=L+!_xhUTd`cxm)*1otfm(83!ZjKBTX}S>}!t?J)bcZwir8uS5`(c`ubI;kNvxbuR@nnKJDL2-`OKw~1WYVZKK7RQtVa`Vth^PEf3RYq%?>$UqtRSWO{&`rcBR{iAftYpvxzIU2I8oda-eJD~Tn+;Oo*M>adIW*KQQ+@6@d27tUEP=it$1)&a9WLvJVJBOz-bQR7J(;`ZJ)gsmwa3ceu9cX`__rO>d|D|}BbZlr2f$NHYJM&L<9z1L`W!YDC1hIgVfDhq1fup~ELo_0xH~UL1-Zbk2-~s!7R=W~z;f#sUhvFY%R9LJ*9bKUNr(lC<;6S7?c#5=#1YLU!F$vI4A9lLK{tCjGf__wV#j(0kaoCmUcJ&yiKcV(N6TLr|mTxcjfQuW)0}C)|v;QBKUlKiIxHNJ(64(OZAHKa<qxJ}!Nr^OsvuGVLDbXf=5*mUbhEjU+R`D~vj@ilLfqnFGsAoHq<2h6OKGo;1{gZiC`R3X<&kS-BmpNs!rS~(J4JABTV;g6x(hhYWA%yw(AFqUll&WIyEH8h`@e7x$J!xWW!kS)~_T<~%0hRWON<NXD;_^jD2RY6-G9C7fBm2Prl2H!qHCMSETHF~Z8u4S*ZcJX-FtW{B6+&LF5yrcS?c=LjUBiBE>PhLgt1TE8l<bGX?<dvxNc0Y=Zad<zDzt4iO&?;ub<*Ol4cJYc)1o6hP5sZYftoSU#mrF%<3cwE@X>Ot$s44+uB4nOTnJKlOTtstFbsO`>~A4+Aybkp9B9mRuo%#BU?CK8wIA%4lhQGRXvA0|>|$swiq^VnBx?MhIc7M%EdAjkSVlr)DdreXmtbKHc*5MoR3j2jH3fyMowj?*oJgU#hAM<jvA1FN$fTLZjEzg)2hn;XZ;Z}Q&z6zQ^W}ALa&6VSVVP5omBG8EeuKUWz`oTVlEc*t<mb|-wgB4VuNpgJk<Vd*Vs^+eJwyp^mZDH=Q(NNz`UDBTk(Uc;cAn-F_G#jozHR}1eO`at1(@p<?B_oTf^NiqT^64j`SHwSy{-tO*66%cGGu#6;vZixK*5?y<l!&5Q%vb;ys_hVUk|_<A6mJFMWc3=%q6<zJ~~OM7&zF|OqmQiwYm6&46uL)I;9{Y!T>19=ur)VK2K22T_YDojl`lVpCqsY0(D3v99#SK><@gdM$*93*xr3i;2?^30}PRu3l@bgQ(90Amynt`lZnh7JK*KO*T3gKW4&Lco9|IK!KK53yD5+<ToWi$a5?{%AkycV#ZQ5#<#nzzm}8k4qAe_5XsbZ4{Qx;x{LCQhoC3!&Z1;%?k)ug{<QzSaKGI~9;|-O8qZqPzvN$Jeg*^OoWS#@!lm3t47zC~W_fUch;&4rSvm8HWEpc40{AMH{PqB$#kDQ8x0PsV)QoR3_Y=4$As6(5S=-+rODz3E;u&oabv(v=32BF2ElU9MM4Lp#N#@&oTC0z*B+(?!15q(aPVH(5XegA`YQkb@#nKA}MW%v3%o?J>gY^o(40H^%Go3UwP)ziFYI@X+8x@M$eFRoL8q^PI&ZSykf6^f&uFv^g?y0vX{uR;P-y+JqFKotET*vIykmXB^po2?Q6!4I#{7uoq$9fPEGte)U(m1fya`DHAyQ=vR1`FhwsaUndp{rAC28AlCyRjSjYj2BA2;#f#rQ9L|oYD#dVelcYb(Jyzfm<Ae;kE$WW{m?%7NJ4AaEL8QDG;hK}A7cCt=X0CjZ3M6TB`3gSGqZ#Qb2zS<yay751u(bYG>ffhfqwuJ0#~}@MTZ1^rTT@D!Sk0uoLytMI+SWg_bT6*Xw)h>o0u`zU#TZfe_fS~rI7E!v6mV+;ln#|qkel%HnrE7P>D%l`z4fw|Ke&OJ)%I2d%4K2UmZxTJv~QhAz!iW=JS@vwiWb>%XAb=`x_Qt+%(2({3u-^&WdT$ZzGXVn>kX^v#p%c&(M^E`66B=mPXh)2J)pfY=&WE6_XhNVsuQZN6BH1;g82~JRuV|h3wA?U|JhqUrpPJ>kJmY|5pNrkHLaGvviMr;H|DY3ebfDZI)eSxHg=~(#|k_QQ3!k>K4wMuyWaW<h=(kjp?phu>NBOe_mZxq$)-T_ugt;p%g*lZ;cRK-dL~LN})CPlySFPA#5s`ihm-fj30Bxkct#4NI}${jNqhyiCEmI2jxv=iM5`JqMjB{5U_0J2Jdr8WGN-ATmSUy!pNY9{iYHw5;}BF^&J@lJ}(w;F^mZ%0G39mX>?!dLef2|A*+WWdAfcWxG9-~snH7&Mh}r%>rAvYXGSb?iIB<5XgeqvG{23{F_&fB45R#Z8w)DcAE}O00zuWK>J)SI{V9&?MpZ|2V}Ort&MZ!T&j!xiX#R->9imkIZeakxZ$8iiwY|II{(;5Z8`s8;Fd#<jo5L#T{F*|TQp1ng*x@vUp@|QL8=wl49^p=h17&nL4&1(^80T<Qs!kjb0{81459fL#wzD#M*h34W`1qM%t_ri`C*Jc=A-3LFmXtgnb@mIka!Fi?4uE*UEUBAZ(~_i>zq(7`98%W8qR`>=BEutO_j%;#$7sCozS)q*#-y`XHDrn8YZcH_G>*EppLi>L!Y$hpxmKVk9Se#qXbb$qAprDi5BlEynG{afaU;qY0W>Epv$|FOq1093Yq$`-bDzugpBKiPSs}3#UDnhjf+>4Mq(w^MiA)su@`7OV)v*0eBl^rMJ{)M<ctn+P6nY4TCLOYP^?^~Kmyn@bxR3cqCgeWl=gKOaG)j^hAlYayy%dA*pzlpI_MGKXUOxvOXH0sf>HC&VCm=MipkbduGw4!hsqfZKVuj^N6@>0pJ>rA^ARLa6!dRtU2xOq_#}I>()O6T13}RcdA1AO01;_{7!6PV}AD$LLSewhl4_R^b0pkY#TcPaeiK3XkiZgJrs^s9%Z69AlqA2cbtH=C@$cOK)wfT`PiXD7v`N)6LxVGZC`Lj1m#Qyvzn53S1+|U6<?ZK`!r*n-uGs&mr4+4^%;;XRrATaRdCEhd8_(q&6^lgx}S0U5LgU}4ZN#}p?gO=;<`@(Nnqt<UDNk-vq*QwXCF;yyju}b~R2u)}Z!K0yjDLeiF?9na<CioL3k~7!JDc=MksEm{@n%+_iNji{+YS6rro(}TnBCm#IGn<)>(;p}!Hs`1go#(Ege5>nmZBCh^h_P(M*lF8(YfMg|7YF)Dh;S4dp|<3AmIAppu_;W*{$Fng+Oq0rQ5#TK5EcJ}Ysx_%3+zZ!DZd%^47Lfv8Mw1hpC3PJ4t5ja-2f_<*aEejhUfc2M0x~CFNzooq7!|CP@*bnLNGtdC=0v0xrkkItq=#&cOdAd9r;S<())W%B6VTCtwt*D>8Z`dpi*|uOPh*PX_;L55Yx}RWvhWMmHzzuxJ8kdXb!6hgs%eg4dO35peEgRdh06qTk=eo1gu?HaYED9D%P>3ZJYPBk){n(VZs=@&~d<^vLz6B7H~jwhQhKu<zIFe;v`+G_q7Kg;GUj)%gVDJ)#1T2#)H4Vk1{&9u>RP~pBJi#O&Bn=zsmKF%lUf$$&|gL|HRJtyNIT+d@~&!9iRo`UdFeA2K9tBU(m1ZkrW|RcM!RDH>bO@P5D$RG0L3e`v@v%^EdSCq9@rIe$-;2#V|#5WXTbsOdnu;`Z1|d=AVuP2~H?`ZNNWXmQ6k~9%D2=q(g)X5*6;&^<M%weurV^_nU_VUyTRN@F9}XNfotIpc7<8y8{48wSXoAUwP9jDa+uDH+WsB$N%UvYGW_d>r=Ryw`wwyxA`B41Bt=uHmrVUW28?|C5yxRae5wJIb`D9gP^}JCn=i-Qt~bDKqZl87b#W#1td9N=yCvx^Rqfbw?}W`l@Sj^ei_KxC#qkupCBMm5+bmH<{*&(zG?@e11o|=<<5P5@cNO#hG=G^l~3-{Fq;WN>51AIIR9}Uj>DT5+B33ujT22J)Re>5&sNa(U9%1U@(E~zXht2E!g|mU9hO@E82d$Ww0gRUdyJabJDcbk^0XRg$GN18mR0P_y#&Wr+VjY{?|1He0fRBA83uZgPbaZFfD#gX;DJvF>H0d;#KrHSkQCwTt>0f`ZX>fgxN$XTYN!~#9}!-h8Sk0zOYGD)+D7%*MTw*AJAo(FUiVo6mw55*{nMdH#T1?5vz%rnkV+Unj{|m2i>f1iI1VXtquyLeF{`*+ZzpVs<+=mXnlG!CXPe_Lz>6l<buS*aO?L*L3hi@c*4ZK`|K1<ZP~7<oycc9x08xBz14L??x`%lW*Y<K%xqdu`Na-xnTPd0p5ez@env??0pgE>P<3eq=ffp&8|9}+~o)iN;u{T^4gJmVk#u8|x7Y!z1oQW0;gGfcn%kZX7OC_)zbW7RUXJotA>kLo@<Kct`QQ_7EB^d*0>CQOxWlE~@X41(6tUZncsg!p5CUHbmNz>%vX~HC~PTprih>SHh**ShtP3QV5b!NiTjijQHwV<s}M?;EIl=P*=44d?6$pzhAlVAPdhT)<G#&U%-6C0qnhAv!43P>I)`H{??nh3-=A}mNa0v0XLXOzFoIS3PraAE{mq8Tg2QqzmmE=I>g+nQ7@W@dzUn)w4{G$^`$Dclx}WKCG|A{4LB(d3KJCuy1mUi2J^m)a2lP&UC;9(pcFan44rGe7K;cxcZv9|c#C36d)hD<^)wj9><oqB$tBX+V|X9y@l_^!8uoD=$5%4l^$oF{g#4-p1nAUT58H_eEx584*eqV#EwZDX9yC+cLVD+^RkJFOI84NfYba`-xOR#^Jg%&DP6vNt?_s42_}X6$@R9<av=&a)7_btxH>jg>)o*+%EpursN`p$WBJ+8{nKb=Eo9Mzsl3g$Cz(}#`Kk>Im_Gisty=soaS<@3!vxK!*aYJzJn<5o8z7y69%6T!5#@^Xo3@QA3t#KZP@lvJIrn?{f6kSGVTBk_K`MbaNX`mCF?Y&doVrQg6tKLIye73#6i^gDTeNmGzBnfhhmqi_5j4opya;g2BH)Zq>HZue8f@GKdCZU5jk8(q)0Un#*W08CJ7EozIPG{U0?wYwgaqH2-@ld`-4@Ljh+>rq&%0q>IqNidDX>)bOYW9;<Rw4gGrb6>k}f(m?_SfVy;<O4)F_a+TRC8nQ*kMQ0XYuqqit)r2z*e>X#RprBqyz5+-HfbN3;GE}U8>Iy{kb3@jYK1E%Ht&5bdETO`5{hd~yY*}Lcr%3zx6_Pk3{6vW7KGwHqhDkWOyKE}1CQXyuo%`2eves1L!ZnS#GB@zUh^RSSe=7nkerH1b}7kesK3`vVMA1Ql@gl%6o3(jk9On`HKA8l$kOi|hg7Hg(Id=9|{k(8d2iKPLZt4kIr;0NzZ2@kx`=#L4(xP-=jaCpkg8Cy)6=2zMG!KPUq9(y__mh{&?9HB0%be5dN?f2UlBMhSvVLgYo5fez=lus%yk^f8UUWRV#+=M8PT@BbuTpj&rUFKseA@;XPv$I1(WRi+@zziXtC2XOs>z3aZylL1aau`qRNZ;9&&Dqs!4><fG|B%Y(3k}gHbj9UD^__vydW}YJI{jd*53Eul$=b{KiIN&z##j1(Uo0eRe4lTyItw;L!ajj}x|zaurt#6k1lNn(biclLbV%5jLG#HXKq9<kFz`F?_c`ccW_?r3LUCiyV%jxMWxZ5EmdL=TSOdmO^7A<13`A=N$^EPczE?SZBLYA@7E+E9qj=6!=fz8|XQbFMQYxPH?@hP3N3A3I@SN6H9JjSRVR}bH0&Ju_!AA`YQ$%f`h1^x4OIl5`aI+7eQ?BzHLDE0jMHOQltPUokZ6c=N!`hPKCu-A2!HS5W5Cpr*T5(hc;y=J;b7l!%O*nyC?TQW==;#8pV!T7pTA92&GRY9kO5qx?bopOY4m`DagWe366TTI-@_qj&SGCDfc(r{KBINP@1i=>C^P_99GS81_;hBF^aXI?fL2}wyFbDcyb*I{CAX1}=3KAF3799!K7;3*yYBvuGgMk%XtFc6x6y+rwl!-{QT>wJ@upZ)qC|inrxD`SBt$@fwhV(jTHR)(^E1oqJ(L(C;1kjL4VuyC3T2O`uk^tG)j46vsv~mbofimMp8_;3Y97qoM;nV^^IyKbT4N>l0EKcu7JjrJ|%{I>j&vd_?0CGD)W@ZAp@vrPjy_jzuwbqx4asbqSMx0mEukBh&9Ukd@;y)Ts4`JyZB)F%JGvSk;8?XIv$G|)){rishM=Qu!tR>4LB2G8!+>h&%bmkt0U<Xf7)QBqTv*g!`g=9o|+rr_?O~fCtD3=jJGUmX7e3C*%LMcrFJlN7_bH9aTI>O*=WMZr>nUM(%%M361+Y|w=LAyqaZjbI!A#jS#`8!>oE2`33-Or6G2L9GTgM%*sWf*tvlas*ra?5b{cc&E5pjcD2Y=;t;aOND|-7%coVBtVFpBuhZsUgWy7${6q{+F(^R(tc$t^_r3d(ehzH<buZaHuizmp`bdJUt2l4&!dsUfX5F$C|Oss^NuuP%hdX8WfATJblGGHedTq<f3)a6JNXFDIZ>spzpqb-{i}c;q6nl62iDSV5O{>{_nHQYFd0wO`Tz65~x?Y@e62$1h;Yorp3~{V23~tB9mUZXRMLAKpe?A726nassat?@66U>Q-72}=sCf`3Dy&R-GOIeYQt}xka-VuNxGlb<O@n?*NTUhZA6|)hnUSs0Vbr5YN*h)t)PS-t(uknXG{e@r};s5A499|)v#5sUrWEf#zV~RrDEAC>>dCFG+`lPk1w8|l^e(ptO@{!K5V0hw2$QLHvXLyZv-pG;6X}hoRe>ul{x|Jx9tO_F~Hhg4WPlU@0Z4?z%XIr<vcBDFZd1s7x5x{^YH<%t}1JZgpZm0pX0w%@Ib&o49~#aCo+J@!WtmFX~P<r$%Vg4Y*^D*HMRVV_QDakOc^^g?f%o9=??P<?=Un@;Af~^&%hl<|Hr?ZpxYH@gpQZXv5=vsPOYl;wCPIoO<-LzqnIa)esNcdIaV>Ave}Y$$D-`P7nc1VK@6r7IR;r}ZU=7BQ4Mh0R3|c_#)D|^g85QRcoDcO%1F9|xQO5mu~HfqrczzPyI6;ix@@;mIC9x0SFCk@4wPoVMmKCtRkRmLfQbo|%TUz{l>Q=qq5{#>=sSpVy{k1#Z3Wu-hkna+25rCPW+0i-`?_EXOeBLB?h*WaJFG||sx?yjZ*V(z6q)C%^oQcniEeFoVsFDWL!BW;GZOf>elQ&?Fc5)R;(7{Aj4MRwpNx9JUcUiyrH%!=r$kn!f_}}>u%D;01^t3!jG$?kHaw%AmJd(=ZZ&Z@<P1E8rc7@Ak(q2-f)qwJQomjxK!25$Tel@=J=55jh&urn@hRkWa`P!Uf|#79XUy#UUbnU%kap94yBe;;+Bv};c)nN8j=4j^m26g3IQqS<5qo;2?WMdqRQ_CnAa^0(0AWzYmc?~_DYA^1=0|vXwn)G`3#Ls^i_bmxrlhUH3|c{h;-iUP-qIdw5kiNFjdCb6&1lKjtpYJs0rFct+ZUj%?;_L+>`WPIsBZH9zMiL=xhxkF$%%(Ij7nYytsga9y06TDcs4~GVs#1z?qN`>d6aIZppgfSQ1{#_92B|9=mz$^i?ElRoyH+fpE3Ggx@iaI@>`Kn1^7sYu)cw@|Es~QyOTDFZ$d-`S2t2(G=xi~xL&Pm-B>w@#;4d&P9n$!afmZA5DhCGhqLO3PNM~8i83Qdvt`L#=bD5{970lP>TbNv7Z*rL(a++CofIFd(uPFYxWXU7{#3xxU|`7TkFZE0M{%X-ZmA<U^cHkkoDiNOAWWp0x>m0s3Fa;Vyr8v+V89MH$tdy7<&ZjZ`2}f{Y_d!_<3Z3uDU6;%l(c`Xv*Fxvv`;``&a>*wb8x*SE5QQg^#2pU)A|u#IlSn1{Y}IDduWb`XIBPTp#UHHU<U@SL3&WHXfdbhl@zCPTpE;$$!Yd9Vou7lEgIBOHcAdf*87o>-W9ozY_ktIm)~!X^m4GUidEmhZ@0;1)=En+#4AsuJ{@{qbJ$exT!(=s<iW$@pi031aE;+b%v@6?5fSvI^jhmKfZ`n{3SErhOkv~-SJ45?Wc9{FI@Ki4)b@v5UbdkWZi%egANW9o1{8;4tc;4a>onMA$j0@7Xp%iD9F)`}GiCI_P-PCBB926cl0;JLydEuMBlG`O5*$XtJz_p3=umsxShxLfpV-)!zCLeQRHGxY#d=IPfCE+z|C*FIe__5ISs{8N<Z{?^>iu-&__9)>6e7cCdPGi#0Yh9qBRzYuk-gup@!GM2fuWuXBK;}$GEzNl-Rsb5RH37wkeMi7BD}z;*eBOlA4v_s6L64UrNhZ@<Ak_8b@wRr7fL#r#)MAL-XX~pQ^f`j%#hrG1xpXZU~)&Ib9gbbpJGw*DX6GL?!YIo^LBE|*p;^6JfNnOb~QF#TL;dlq>1M^7h>JHxDlo9NfX-dHghrqI$YH%;6C=plXSd>TyvO|Mu{4z7q1+JZZ{m(iEzdNK~qw~d+XKRl;bt`Z|qeTJ^~CZ;Ck|QyS9ehya+saP(Px8vQY8f5K%F~AVzUYKZd+k)xhtUj*A6og-@wOr!zJO<gTWViaWHovg^Kw2jwX##7N16Qyv=BY)iC%@}O72RG0H8>7{h-oJb9RJ>~s_O}$8PD$Ff;I3x0$jXa?!4;uA(V$dHbSkcW5I$pN@17cUtvvJ=@0#z*yjN<Bish#a~!w=h9R(rSw6kq>6@>mNeXW)RWN4lQlI8`7pGC?P(!gZ<*fgYXkWZVW1RV&E_zlkdUh209CVB#@?z+8OhXLA&p>~(%g>=hetko}ZHjYiJ+CZ@B${OOuz4-vSHe%}_}H%NI2XPNo|vH=M0QF3kEK|a)G#^i+)<?}^7O=JKeNTdv4%sUOQ8h>3PV<LA;Z>`>!EQHk4E#81!_pq}cNF<l@6u3xD$Th+x>ycTWJ|<ud26@EOK#XOwmP9r|>vfK|1E?n*pFtp^|FDadOykzz^PCOEo7D%@>)8mg3D(AKA=`rh*OasYTmg5@rGxP@F2Tz{EGdJ77ZNxr>9j_tN#QugN=z*9w*(i$ty6auJ!PI#D^NTc6av>RcLL~k(uGHi2T({-%Wvb7<M`Al>gqgW{R3dxctKl`7!ktAz3su=HCH-PP$loqd%A}4#8c+D_$yUKY;vJ-BisT;I1Kmud-N)QX2ufDb*RtIVw7zXzNW|1fS-FsE50+Y*Eb_3ePlZnwp8?udqrQS-~3vf>UwQZT<QbTgd=W-m90my!Sj&5M+NK;oO{W7iLzBhpD_WGWy~)H$^bSe9J~N=0!Y~7(2DhUewQaUm~a(^14Z=kJUd<CZ6+T<c!tX#_hPJkG$LL77eh~BH2+AR)sOl=czTGBnnQG}^$wa{1~7r?Pt~N^73^B2oQ9KTTmMw@ZO_nzxs2(Jxv`r%=&GXQ;O^-MfVMwIJa>1p{5;bqu1}a1^U7g9xVW6)Vh%}6IPIBQ^=u74CLz3$Em-j-#D`(%)r80xN<tV1{oZu(3ob#e=E#bp=V*7weLh4t2HNwYq*1WmYw>uEo=*BWkxR%}T>b{euRtN$E}wxVpx^~8UsLo337Jo|8eX)66zDKhuy!oZXOc45`UzS&&|`7@`Dl`bVloA#=@OWKbE45&m}dng5@oRe5f{q#f~tFeviisGYkW?mP#$;<i;)i&4?_{U$&s+yV@rgh1O`(zLmJu5fOTJAw0;6IN&$%q#99yb(%2gwcL29Kvk*w5B3HjWLGUdn^!)DO5kdaX&Y|x;fP+!c*kk8|R_HPLUT#uNQ0u_=QWJIVORvgf(=ri}ZOJ#F1Q1eIvXHDr9qkUt6R>EVE^&9NlgS+O_Z2b$m(%~<>Oyny(grd}D$uSGo9=^(w{Bc>r4AA#tQ1xNC(N?-Mk*%^X}T$JkHTa!s|Gg7#zL@uQ8F4RVYp!Z%0edK!rq+GZR`~T-95QX9<nC+rwQPmbQ!5K3*v}UG_&QOSS+n%EmU-XY+zI+!2I27{qY21?@_N!qn@t#GwPhG_PkOZCAU6VM>aN@I%lBeASF~1EzPClHgSY6Cpsp-YWpon>Brcm+6QMyNO_-tp<#@GS=tv27x5prxE9LXgWW^+%$PQskm11BYL%~fxT6_0X|$Om=fN~5T0zNYqNKH~icTKs09#khNj{||HL|fS2V>HZSfe%c=s4e8asYjyGc%Zn1qbJ@z;FN=R{W&e)_Il*(=<Fi>lJbFD=&K0f6eQFCE$Ll)do~B|8sP9r0{)eANzS$r$U4d&R`uPTWZ&zUOkxzmZ})_grQP9677;(;df&jQzr=`h5!P=w_{6*y542;Q}iyFEhDZr?t|BMl4VWbJzk(J(k>J2mDWBMxXO_XMBVY)gE{4Fm;O`mz8oIb`lu^_#m3fhbC_U$$AkD66pNUk<kHxqZ33+65Z;3~E(~VTf&1Ce`d|TPk52i$08#0&>)<%Uav7MJ1|~R=zH?n;JMi;Rm^(_3{i4dvIfefz&QjjyQ@gTh%ZltbYwRoHz78Oxe4SVKz%2is9h`qcT0-aB_9KFdf3o4S(}yyi!_O(#ps|C(5Y&~foZlYBFXcf<*4c46k=i!)34Q^R{G~#=RMlu>zkVo(_D9TiBJBZcvBIjato7y`sadC&F%ogskO|<}M;)4E7i^1>2h{%9B36)G1`Pl8X%R#?37fst$bDeGr6ytK^p;wM9VZy~Bc_OeDqJ+3EAzY2P7%crM>Cty0kDB^PQWzNC|Ieg7FTCDQ(s4YfiCW2>T`2aZF$!1KvZ^JRd~(GNYZ8k6XVCVx@>y1X5ZcRftGR?Xtt<)YLCXhp|f>=C2?mJKv=ilk5j;{+xWMNV>6w3eHO!VMutm30rTuA(C{FRiB-;AMPEZjoHX^`GGgT=^g9{Sw1?LdlFdtPxq)iKpT^EV=zfhlwWJCP0=L}fCe8Hfe^jT!5VgcNuYRL=ihCLkwKYoCI^!wh2SDaUq~Ico@-5KL%_n8iFI#>ZAXyT79yUIsOaHg*0ge&oL<8jW4}CYRolIFvjaCPwLm9^jPOn5<7)@d2C+}lKOaBXs6_(Xe!H<9nPku2d8!P+^U05$Dg^@ViZML1~+7`g1HKE(cxWV4DMu7>zgVht{b3(W6+hj|#EnDG69JlD@<&`QT(=E#@D>SGWTbncjWZN{$IZ}S|)4K{G?&T#GbbnKTdw`-rwCbulh$F9+QXMlEHGHRJb54F|ayWz%G!%-nQ?>@<b`*k&ZK+BSLQ~SiR4W5z-+*I2y}Q2SMHgOvm@c^gX989U1%Kt2E7tg$5|NNe=uKD`f)P46^#o-o%`jatT$utkTQj3cy#VvKMO!;d55^;_L#h*n5W*n?tIdC>&2khS=dWIVvNH*9TdXLy?w|$9&8l@*knk!Vy-iWT#Mn$#p?Z2o9sC(LkV;60BckMFkYX2tg7W|~#}mrK*F>PO1j*#=F~ddI%uV$%{!E8`ms|7*>4>ukC?2a<C8=Fosu*DV6Dp``F4Phi#^R;(1qCLIOSKDMEVs?bt?m)iKz#PXTD>&MLM6rI?j}9lpKNy3WPpub5S;6Pf0B*i>;b$Ay*@A{nwWT&ty}Tz%dr2fv2cr|E#;a>O|rH>{Np&YpEE3HG?ek^KJknr(7OSD;7k26w<#zo(!%&NVsXUtL+d8KNL8L`1h34?T&0^hZT`@gm7^VaMw-Q+o(C|To%NVj`CT82>cU<EJF9qNdvHNX8R>NfDd!~mffZ(BR~><o-MyOq`t0^t4%8RoSID|-mx-e<&}2acp5kQ7U8X?>MW=Q%{cLCESOiRf2Q7f%_{$Zja9kXDxo5~FLH}-fwbqAS*qec@o%LLN7OZ*Q`_#*Qz<9?|Zag6HBDsr;Li8tSgoF$usN(}MtU^+`dC^1wgQuWn%);rw{M%R~z>r8gK!NIIs$fhqr<b>s8=d(24-+{Pl`#tx?R~W)2~cplr>iE-xjnXFbim@a8WEQTKAHbrJA(k8gwx&v_PXYKV2nKmJaHz+yJUaQuUFvUg`;A)`c7JQBV;D-W@bPMyD7}*B^w7tt88GBPHws%frSM<C*axzbUjTtQny3oA1&<$zKW}mced}SYG?>ws%5*s)&bfKkQy%L5+&603C(_Jr+52g{?Vyy7Hx@N!YxVBQ3-9os`xB5pn72fGGq@wYwSPSOhe1?>e%sT<ZBLX&<E{fWi1t+K~Dtkm0PZp2ldopr&z?ZL0O`>CW*sM1-P(fysl~mr(F)^{=xPUVLf2>>ZY>pju8;=m9V-u(6+8Ka~>@ZPe}YmIYRgk%HP!Zca?r6WqucQs<c%*82o=(F^takni5q@Unk1&@ps}OrF2^(yN?eZTSX$G?7euERs^>ekF#8!r_ak@jm*qkg<?bbA_CLH3Aa*dv~PP#QCa^p|HP?@RB8P!@Be}jK_6_{3;-i4LjEk3Y1;vS@gGjv9Z1G0JX{*3^WbVnNhAW?_nbw#!aIxenQQ1Gel-O{AKj6tR3NBGK_AR8iN^hX!f*r5&fk&50@=^ehx^L)QU+J9z+_@EnsaY6Xl`{Ed)MKxfBCyu?g)_HXc;o#j0Hsc@UVKrV|0{$GytSxlo1YZ4q%=%tH;?jHY~Y_p43YlWFk~oNOqpRX~a<^)v7r;q1I4f%TbdzbzJVB-Qt5jM9?@5#3^u>0aRuoYr#lV%tX%fA3afEy;}hW^Zk`$+k`;GQdoN-4Q0dIYtbO#r~ToxG1!dEd#Yu)n?T=0{(e5zHRkwcW-3^{Sl!Y}v!IV0Xd`0f;mLT)#;oZ{lwUP4-gMh^r;OX`dGzGRC7{U(`zi+jnGBJjF^K^oo_u0hgsXgYn07gf1Jm1pFhU$yKkErCRTY;XvTZkj(7#9al1exZp0fQ>$X`wmsWATl|Noh&(<;<X59z33UCL=9`Eb#@Z#<aswp%)SQS<~)g6N??q*Q66B|TwlXY?DGk*-04iwtl;e*;9f6OOFCR{nA9Ta#wflf<L59%`z`sFZMKAoJ;kBN_L!GDlmrbCxB@qt(W6EPAC0MXrL?Z!MP{t5<y=qy}krF<}@-3cNpOVu`W}i)V`t@<{DMr&Q8~cd;#Q)3$!Th7bWBrwU{bHzD99)$55SV22=JZQqO{)*}5YjFxu-fQ=S59u8jy?=8SAChi~A0{pOfXTiCb=MEC-@^6aPi(N(zs<vpxVl02u%MHVbuz{6voz=6km&C;Kw5SS-S`lL|7s!v;Jr}6EW}+cP#(!cOts1K*5TX{oC^p2rE7yfsSLpx^J(bc`bpU7jjQ#za$QI0}6>86|D;94YFQ|}3EH~r-M9gQE+}|*rDi*Y?i7P8`ntI)aL-V@$z;JFDo!MjuweT*rRJ(6hRr$rRui5(8gs(y$HFdUYVgO_e|N5bi>fuYn8ylZ_RRd(3kQ3qUa#<@i{EU7Vvp_4w5)+y3FF7DCT)>Q$5AkS3<0M_;r%naXLlb?8km4yoF}bQ${lz>hgrlssk(TBu@)9d%+7H-J7B#$3slox2^Q(BJ_BTM23e7@Qe0MnPbz{KtqW9B5b1k~76ARM|hyXkIl~S@PFFo#9d^sRR*%e{24~8apOuvT_B4Ijfi9rm$6OKfto**_7Xn-b2olTw^3b2jO1@*$?q7x=k#Y|iMoz7S6WPos$zu+fx02W=SH>|+r#rvCtgXH&XceDB-W&PQ<1)xCM6H<L|4drBA)!FKTP5QYqu1dAhNzN)Lj;4FsZsuxyelr9To*c5_Z=e%<)vt|y{MCJkn1cm+^@<P76rHWzFr`BLUyRP-9Mf1L9>Y1hy^txR?inEkzd+REU8U}~)Ieob@MM*UwAyTJly@%PH6=`&Md8Tm;c{m(1p_zw@XepR!(?8nijyRzDxe5)@H6$fojEP=&s;bm@o`6XWu1E4v+iX$z@c*-GNv$EJO_Yjw)ov~8wlA}(+v^;+~mVR1t18@izg!iRUm_l8g0aGx@8>{Xw6?QMt(f)PKnr|Uy12}vIgr}w*X&#&+hmDfKB^nGlSU1agSc{X}mJx$M-Jlx_W3Qpg?Xu2>=3;@*mLFf8$e^<XU5Lb%l#G5`w3;ucykyFv<N5x~__U&}egr;@sHAF!n;SyG$9xi-2b8I!~V(mSZ-=y8Hc=6fu~~UKLZ-3Fd1Faj0vH{?i~OvlgiN+}FzK`Rih6d1PyVDl8M#;OulVL6GvmaWFK;Se0P(PpJATe{9x|Dxv`&H1lhmj2;*i6Up>Z$}My37jD*f{1d<kwtO&vg5grn_eQ)4iKbYH5qu~+F&iDdn*S#O;(cg^{Xw<I4iHp4(x!9|zLp;F(qjZ)5j7|<e`{9Q{8jgQD0|Vga{_e;Hz$b*l5|QC?pl-5530W90)GB^5@hI)hc22m#F@l8S;ZMPf_aWWb9ex!T|Wv}EImS+khFT*dKz!0m3@w2T@l9h)Y(>=_a<Zt4fj#U<4>uS&wuJoTzkxN>Ga7D^sOF^j5i9V*MfkUOJTT;P3WR3Y5RZjfP$hKFAi?8S&}L))V-PDFmiTeP+&SD9;R^we<A$Fq=9v;R;wN-q-|1qQq(>TKtITlY?R3>v^wHCL51LWx|@Si)mL2YJf|C>%IZD?aO3t<f68WzUDE@hz%%{luVsEM1G8l=GwET$R_h&jcmI+b^~!)F#1O#$w%T^jiUP4aeW@FW+j3L8viPZ35F$SCiJW^tV!o3Jc8Lfei{iSV5YV^%d5L-#%Zi1(Li-1&E`LfG-GH&qZ8gsg1}Vou{zaz$ozN@?)#Y7{7D^r<mJV?1+lscwAZ`oPGsYk#uK^iRGpuk?@NSMmgy(}QNn*W8XfxtuodvCsdS6N}(0h4^64!B!#6EkoY@h@2hrET`lK>MiVyhpKb6Co#u8sZHu1f&T89lSs{VlyW;_PA?zoRKuFX?5X0QDG0M%@h_BG?perQXDg?<RDen04&O#y|L5(UiW)MyF&Vfh%sod+SfL$BRFyyV*hK?-7t_<0hGH0}IO>Dh%MmW)Lq?OFw8ipkbPGIY%Vs9H=%mov4^Dz&oRSc3%RD@a6kXJ>3N0O7@qdTH7rx;>$!dm}76{T8S0>PD*mR+wM`Yz;}T~PE<1^^Yg`ER&?G%)QRS(Qn~R;c)6}wU=|=vhj{I*y7YP!JakD7Qf<hI2Hfvw{iC4%m?9M=nL&T(0Vhsw5x#M-JG#gUO}l51=E`kdy4|1`MpaC%EBpmsFe{%ZqkhPy7J0153u~ZrC2s`Hku4BkFXr&eFw@nH4z4j;7g!1QHFcL@rwT0-{H-#I*!iSyLvAoW4T0Ar6#fC@-2OFYuL$lA_Fp*O_H%n<G-B10)ocgQ6OUkOr~7anH?Avpt%fWakcg1Yh_Zkw{pmM2<%WcGXUv?&INboKXlXRF+-aK3vSkA(PBCp;fzJzu(pq6&D}a0^P2M<EGXGZ=Xf_QUj%nGtL|S!ZZe~3&_N)+)t$0`;y(!*<DSKAR>~*6LFVYf0EyN)y6h|8<gz!C#mb?RYT1I7LFDR`v8Yah)8rpE5lC)I}2eQ(1zyj&mII*YP2M-JK5McQ{it!c0*F9`l-Mp7M+^*HH2U<bME4#tJ5z?#jm1JUw3o1p6@I!F7lRnEtR5PvUDr%9<pqs?dh$k5k_lk6!wvPWGnY7;@YCB{7tJx+KAPYuT$u}c)VtTcBYOJf-2MOVEvAR9NK{zdDq+o@ESkMUvT>Gs;K!}Q^rN-wYGq?6@7S2DVlz4InV)Q{yan`E<4b^Gzk1mI%69Giuf-)<CypI$@wr!3dXaskXjP>f>e}d<rrqZv?4If+7e~8$s1<Nv_h{BiX2#Rt&#7<JD5M#n=P#;T)IC<5zBJrXZE?@$XM{|vsLp(q&C&e<DmNeN>%4qSH?Br+N#_7-1233^=j4YM2l(CGkpx2%rd<jESgnEHBPaTrvD+Xt|pl!+M(!|Mq|4oWL-0Q@Xw8~u+dT)c2_r?KT{)xcUG{{Z1@D5i+rY~kB6k{vq9T)O$*jfWOi2zRa(U|dhYwTC&+1tOdpwyfx`9hKIIt+EH73a|ELjlR)0CiPDESF(FBq%=SdiWrijA~$QYS8|N^yBs3!4F76+t<Vn{J6G8%ChvN$+eu8>lfIWm+)cZ=A$L)>IGw|n9smNf0f5lf~P5ij7d~RDV9s_=8aSk`_>DuMivsnv+Th)1f#1Upq-GV@;V>RWP<@{qL((+GXHGkY13nX?q3#)DBw@Y-`4&UTTNP{3uJ?7u)9d}whNwx*e~$UCO2QL-~}arHN$IZyq|--zCZ2DdCc1+Jp4eUTP;XI+zv>jh^h@PsrQ4sF{hD;qi4Uqx3h|Nlx&r&uk_X%Y$P1pzB#VROyeHA8_)v=0a8&MH0msPMJ+j1(gYAJuoZi}i)VjApsgwvq&7Z`AK>D3XTe(RGN&vAq4FV1*&^{u<*;YzpD8Q|5Pg(oOs3cARq9f8)DRVB3qeeyy0bTOy9X^(2oS?F7Hj_2y4%Qn{T!*yp^jCMhC5_<!lktU8K}F<F!!wkHK?P34bLU{%&GHSOZ7RO8y$~VsDKn9$b!}spG%JHA!~dAgA<dAwH+_Y%C)q{vHXCRiD)~6z)_03K#KKg(<H3V(NDs*|0hOOo4h9?$XabCDrew9;quFg<2mcBdZGsItI9!OeET5qJyvn=Vw?~)Dgw=|`{=#ovwbOazr}rzB3!^l#anbAs^ewo`<4*%k;g_~Jn2H#cKOprXAoI6;M(e<%|h`uIgUXAc>)M)CW&H{o)p0+=%di|+aJHYO5Qw~eWsm8w}5U7E7>-p|7P;|M!0sv5u&(cB-0sF(Zr`pUy#Nxx<cyQohSwn^^pD-O9%j~g6zcFAKxdVf8gpy5LNv0D84{(XX9nZX){0!%>&gGC`fUl2VCaU3VF>^%e+j$7^rCJSTb1?!bC;AVX{J4SpRRz=8ObBat6X?M#_Cnw#9kpWRjTThNn@HYgn{6qC}nAT=ZqOdY2b3@un<)&aqjb&JdKw>b3R<vY7CPxK2|8M?*h+Wt(Lq*3FldjOQ5!o4XCd2*~RlnnbhSjS6_*Sj-@Lf||;vDm~v*)G1w97On`xj;~19EuN3rcw{z}+8e(L+UI7vF~ycuFJ@al?36aEt6k#?4|t10_LBrD`k4ww=e_|mgE_eW=n2Egc#%*vspq0T+YK+Rq1a>|%WU;ywse`vH2WDl$wB$*CBwR!r3Dv_g%QE2s!>ZH4_Gr=c>kcgo0Z%DehlJB**LB6PW!tig_c|&#NLV%BY$29)$gImh&F~i$L>QS=mE83tw30S#Umrj6%42=T)4t@LUeu<W?T4jtB4Wp2KSXi(nkFqD)GMptx>T&(TJ5}hJs`&BF7it{r-a#lcG@4J`~Om;aq@W+)JYixv69fT)a(UZo?<l{Wh}PXE5`VXc?LqPPDJg?LTTvPxIaHgjS-FEQvK_lg_2FobIp)^t)u#iI(*uO*(C340GUfgzb88jMpM8M7^0=*nxBHp_%mpS1iI{+sP%&Ou<7nMz0SviN`RdM8G%<yCGE0c@Uwt!ErcS8O{u33;`KH8Ry!iiRa1X{#m2q%7N@3v*BKb;n7)zHk%k}Oh?y_Hu4Rgx;`=Bz*nnBg^=jWVqB_Km;@me7`LQ_g|oNWTN)wr724yfep!>^CD+ne$j+MVZ*hfs<&VVEr)T|ZS}Fu*)=4<yG*jbt#m~m5PFZKt4oc}KHbhbY8f<rwC~gTW>uZ;aEHf?-5{#lRk9RkJ@;e^!v#Zno0%9*^qG>0LXjAyYct86F0vAcGFVq|QsnobKH&C2mP`@n}mi))kMy?b<HxIaL09K=Om+=IH`b7jH;}oeL*_bbW297Q1*mP*r2os$4)B}f)o(c~SNGM<qC!6)+?MYO);K#TIb60`nvJk%wNzX%Y#_4+*nmXKt(e{DcR9YH0j^!jF11p9k@K*W{0qQ`mAp(7!Q^%`aKY*G?X!$I~;p8cEQ_|AMJR#WOkrfj+(23i$V*T26!4NpfTQYg_jYx#RfCa=r{|N=)4`xmHC-)7N@>pR```%QQa{-dpt__y?-_TtS<HCtBwvWRp!LmxC0-;8t^z4LIbu|h`yO5JFZ_FT43&(b*UI{D76e-7X_0b>(9Ns}3<G&g%eQ^t4VO)M>g??eb;F<{d5~(~8mSN=gf@&|l)M%xADzwCyqUW|XKT7V6^EU>e!?8j1R@z*op6kxPmZ+ki_zeFm2!v*z#n=wA<#nDvmSI8HBW*C3jzwRfUYEQ*-7biUH+<rTo4&75+60<KKhEg6#PR4GypD-OQy?YMUQXjP6muC<0?HU&NSPkrOU-hi(<Rq5L~`6ck?7_@sOIH5X?u>1(XRp1PW)iVG(z*y?T1*q^>hB;nlTjwFfZ1PjvcKX=@O{D9s>DAZ|7(Oo<W&CA8Sui9|U<#DQ1K|LNSZ}%y>|2$H7PF@ua!tumANaa@xwzJ?tJkwUvG90`H#vTMOd*aFyE4@Ht*Py)zf&l`N*qHRD!dPB$S7z9cefQ$4D64p&4KhH})2`cNnHZ?>^Yso$CmYlRJzJA64|Ms3EZ1x1r&uWT*4=6^X?`|1}5gEN^Fin#0M0DBSr>$RsOKSA4<PZf(C#4GrlAI})+;JB6bJgZpIAhewdF{x_(chkaLd3Nf<J#Km+ki<@1o1n*g&d6q!XA3dX*=;mIVh}mOZ#5UB$>Q@)+Z{&-ma(;c9=e;!jmi>qsjkbHbCU=sfgd$Dt?9^|;+cTqzH?$XR)|}T_kB*rwY5w`7OfRA6r9VTs8H)IG<LBIh<SsSE@D}c-p@%bB)+bE)rY9H$@>b=iGpWMah!5NNtVnC5&I?Oi7D09$2KYExQ+ON?5^6tm3dzqjqw-ymMX3uBKAmtzo*|69|LQ8HAda3Dqv-r)5>mR)nj)G@WL>QGn)hp7HjV8!H`kl;OdG1Ram3<Z_KU%*LmVWlGZw!lKn5kVKD4i^w9dxd{G20y{2G6k?><iPUxZ=gzGElY^eP*^IAzu8h|#ATg;xgJeUJKHz|$NB7m-XgK@`vntVnYZzOUz07qA$ZzYW!ny1>*T_xVAy@>IW0KV~0o8dEAW>VYq*`XEik8MY}fm+m(GobrKPvIsbn*0sIQ`3E!CWPmEeH0Wq6hmI0@A`~~M;>EYg|=y<#40niKW}GbU+yiod5lc$R8BS+ytNkk7$Y~fZ~CJBy*4!VOdzb~q`T!{t^?3XZrDxmsn^*Y?OR$g_>18q_T}Ami8&<47~4)eDG!8W37daPgcgmI`ijH*YrD|x8MfoD_|4EfHk(n>G35S+0Rkd=j$I098*;8n;t0utlhNc%D6ht{2ADDUW2INl$4KF$b&eM(^;)51&I^OX)ps<ID}mvNesa&3?~iK?tAH6TSQ5RGe!^f4aamFu1je~A(}so1HQTCwSqYTlG+TlTp2$D=05A(IgpVh!-tnd+1Y`kulx*)sJ&!T`(Vne`RrN;;SCD(9nw?uPBKh2@z27edT-O|DeXaXg*S9Z?&F!MtXhE29MBCQw8vpd8<sER+<fQc-W`Anyybo8ysO-xAP(QnF2BYiGp$S^h8wqhV=U21N<xIEVeg)RR$8j36zXO0FDmlz5b@SG8THkfXWk}U0LL8cw5VkUOXhs85U@u!$<X12b4spr^)VUABks`6|aX;Xd$)$WM04}Q@vF_pr)&fhF>I~J^P1`jct9fU=@=coB!peA?kNVDJP346#>D3mJf5T}AlD&`*y={R#PrhlicHw?(1%*!4K$SKjNZ#DdY(NVqz6e{fi-AEN-5U_h#1aCDKWhCg#CSR^JbGwZi8WPfCC-K;XUt*AwJ8<Ypu6;;VpylYeYxSFJiOnE=lYOOzMYP2*Gn??x9<98H$K7026>3-0b5l0Z>03X|LqOgfp7nu3@koUV2otC5Np;(SfkL#`w*R*4Y``e!GDw3(2OvxVWe5XsrG0dAUNfa*OrIDNei6Ei)~Wo0#J6A8zUy7O`t`E&GGu=tb9SEsk2J}0nsX{MV;P~@W!<v$^&Tweo7qf^jYlnbs9aOG$z;hsxgcc>xa|R)V|V<sB9GO1)5yD?jVehgzJaDe4CAgL!mIe3D!QH>_}S=DkU~9E7f9c)3o2koYaY{p(YB-dWx3q{elXZ#4R3um27rgV!lLm!I;eN#aPPrf{rVU<aQHjeE(>-_(unfUw8!H^tYaU4<%huH2|(K_S=?o{9A4q1ZiNvw>9em30WMt`-_o+SWDugC(a~|r#<_<^I|#dFLEJmv_6QQ0HlUvnl&)`Ucyb`(GJ3iD`oB}_D?`qyggC_;ieOc0fLq{hc==eumA5dXHB}pZl+MX1KqVMTX<#O77yQ9X%{EO>Jeb7nvd~F%@a3}B{oFQuFiwNA1C11nYqkI6FHnvE0t7lcz}Z(O{}AWTw|-hk$b&hL<-@6JN`&-H-_9;0ubPowAQ#=R`vx-dq}yD&IVc}Hh_lg-Y7DfXO7l1yTy^_Wtjuo%8}z3&{al6mY)xm=n&cCthpu{2I+C6Hnw8<t{K)j`Pyeo%#k}VZf${Mf21>vM2j6*4>ne-9AdKuLPSxDHTG4E<T*j^+W}sTuKw{hrDiAPB<;H@NC4k<Q5!}V92^hcX&i4l1=wA6!n(U#Jpv5Gv_F-75R@dTs27gs(}BLSr~3aZ*Y?_h(i7=!=1dgvZKG=cAgBn|A<82uG}gqORRAr5lu8hv4BgKBy<ZZ=-8>@}keB?CM|l+_?hXm9B+q~7TE&{vX&8=*MlQ`>yJCRY)CFIe_0bY34-mA;il`D~m;h<9)ic`N*kx)HYJj}N5Xqu2AB~mK3u<_dR5LFJTb|871oFx@uNokTwQITeTnh%`B@!4Un&VTN(bgoon48{H{YA<d?0D@{fW{G?w+GL!>!8EQW&<>3%D5M==EVe5yJl3BACR<+B0bH4S$ld!@*F5O3l};zY_7+V8>*5SSsmEDMzw~E87IzbI|DYaL*g-c#WJZU0fKD+?Xy=KM~vjQyCeLX_GKVHonf~=kU+eX6Wm<~K{~n=>xh?!fbo#f^JE<|=B6?QnmWv-UheT-yk5|rwob#fO@IQ`#v;tN%QS0><K#cSPd+#5nK)cIJ+)x<tmH6PT}~X3l}h*KPgl4B^oEuC^!}m9cOn``m8ii~BT{>e`S$s@T^I9HM5rxM4-2$@O(UsDGrd=b@!~(&W)KaqKXGZ!ExAw9bFi7Iw>ULhU7%Eb93)Xd{4)gUMNL8Dn;Hj-4Y;c^u8yFLm;~3Du5irXYr5|4v0i|4fmr(R<?|S)K<R_BSKTL*v*vc%1tO0N5R6b->O_AUuZY!E(Kzy!P53bgm3GK-I+XEauJXBX2sd-a7;4@FPl9D)Vd!Y~8n3KmM@}Yo!b)WzQ|K`c|D3VlwqW~?y*TRTKNWZj1e?9fSXIS?RUeLreM9X*Lt2b8&s?zVM5OHDTkEzk;CeF#+o*8uot4mRB9%5UHV=?f>JTbR{N$iD<EN`Y5-KZ?O8bL{gqwP}dG?%P(N%oJ3ROL{`54pM5cwwrk$Kz8I*91=$K}x|Gn{ahf%tp5D%$zX96K?9v^~Kkj0^bZ_Kk)^^g$Oyh;e&O#oC<E;?@P4x44J~7>m;XM4IX4O&WK}Hdj6e&Bc1iT6?*j#v4+aMgP65e}O#a6%(|G5f&bR3H8Y7w-5gkDKb^oE4WcK^t6FiaPKLO6HTMBG2@#r0==$NB9sH4#o_w6_|BX)K=Jtds&&z1_)KKt=PSev0B&mH;5Nh}M8te2kk&2487le|5mUfWTWTLs+q)u`l#_~0U#a7(Zri_ywsYV?Al>9wC<+*UI58kUzJsIWQoe2MR*-;^0foxS3}(2-o%$@C72owJ>YOeL>~vFDIVItPO|!}D9uaoDvy9x7V9g!PVZBP2^m%x!$c)tAAU%K=#rKmL;VQNYP{Udpl1k2Ha}yAENRK9?KtAY?2qTp0kj#)`2~^9kuPMmhLo)x;-kf&8l}$o}1^0;>1{pH@qd2Rn^ldb=5_iKd>X`F|xKBJZe_b~`h=XOp*@e(?ft3tn_@T!gS@W@tpAE>h)(Dg9&8?)jT;V~R7fhUkf7J_Ntq3aD3m*%UT8M?OD;++D0k(Kb=|ttki2A(^f+HJ1VBw4KHrgtcRSnck(~fLRbQqttVG@{Yc;~*mCb#|%3nyR)OvO1@vppXav&LwAuOYW){xWh4AsngtREt2Yea7^0P9tgovPv<5NBE|}PTO$Wy8`T2!_qu9a(T+nAC#gPYXu;+nT(lO0bjHw99<4R6w4mX3p-mGy^K5A0Y43~TXB=c&KTupV=<h2zsVAwu-}tN0b^r>@X_Ya%VS)vFv2gU4K5#S-q_T0oiI(jX}byn$2X3x$K#lC(xEw4M{e87dA{$uji*NJv;>%P>_eY!hk<>QG*?yN81zPtWwbXNs<Lk)S<ANsKHmB@ZL0nqcH;lY1b2d`OtTT3I|9`#UFSkzlpeT{bU1glFp+jL>_-OS5@(JCnenP}N!+5JL#-D4lgq8e=ndx8kct#+g#cq!hT+rQIa{*xId?990=e>Y;Qm#*g5HkmJkfUcwE(wDB#d#c`C`R4Hue;BQ}e4BIU)l`z^}ys7%$>^cRm$s7f|T>YPdR4f55Xx7;#SFZZ|7<kV&q7s)KgJg)PLdpWYPU*nu8{dG=L?fjTGBqJ5DIDxIz!f`X5oeGf#|Q_$D5x>K)RJE+?(AB%(+qa;ify8~1e`^PL^WztJ4MY9pqycUa^{dT{#4&p8!k&3DA8xuXy(R2k+LojAcG05U8(nULCPI+F8O78flKq!1t8OJ@_5akp>ILZWA)bv9$Prn|Z{!9L2uumowbEvd@u~Mjd_C&PzuEVY~5nD1(5ZKwPZF)V1D+ZyG?l=oBvA^}7j-{kUC1S>Iu~203rjL%(!H@j;;*@uB#jXgMLBo&}mC7)F&*l~9?MAw8yU&Ld8DzLy)7;Gu7Q2X6<DLtflnVyt&4B<cw-G2*w2QLy&?j}fi{#Q`yqwsRkP*`_Az8ZAyC3X2Ba7&@ejP@^svpbIj_3U<)yC%=04UnsGV6AhKkZ7N7l%`D@T(Z@3Se#P7&gHhLWJj6Xh2Qi@FU0y`+J13{uEe4f2`m}1b01Y-wlM4m924Tse8@l)DM9t4}Sj!w}qpxLIpFJ<HEFtnODs6owU+Um<()`dEo-}#Ad?lq0Rd2yEfzU4u(wD>jsQj;pbhv(j*;m(OE1He3E463wmZryAK08)7=Ql_eA7e?PEh#WMk^-c-WLUh*Ny&1LzEva7(%;;X?b4i$T@DH_}6%az7<483-_=CFn-bAI&$Qc~S{2Tup&yu*8Z8smF?Mg7{||Iab?v0Ow>orz}8sDwCRcGG@U@$H);X`c<Y8vnw>%%&LtvF^nRaCrPQgA@+GM$MrcrYRsdCMxKKfM8Sp8^yS%fM0b%|Y&&1$taQ;k$yyGfXPmm$SoVkheP*2Xx_D9B_V-x@-R>2L?(?3_AcvS1Fysf`@)amIO=23Ak9$|bDk=_wUebS#@k=ftRS2cm0hNqYnyd_V3vIn0;(p<xI%Y>*b%myys4PoeKp}`nk+_8D0hF~%_(+Mb`J|S&XywnnLusFyi#+Z`QiB825TT8L5yBvIj=NKXp+TawzjTeg>)bU9$v=TQoJ8-`$O9zlrO+)bBR*(N4%_3Nc#{z$%6o3D!AXF^V5Q2>gT!wGDo*t6aER=mIqSAaNa27bh7yKghCfT?X0phV>7|dPhuzWGrP#9YTGsfLl>aR3+J2#!T6Acwl|<QpZ_5*Z8WnU2`K^pK%>2>3LZr!OIe`aNMCw17!(DL=S{My}#lx$qOtcIW>~KD*Y{VX5C{t;ApfFLh2-*eCra_$nNgGvF5Fs>!Cb=VehY~cT_4;z$M7Xcct0DAT8sb9?JhV<sHwJg2dh`P0Oh@8mmH(M)v*;l?f}|Bj!hnTQ4+Y?zlhVy>Da0?$N8=(~hNE=0)H5BpfB6nowmpHKBiC0ORo%nU<e*|Pp@U2nY8uQg+^51mK{JQhBEJ})68EvIbI{+yiynKD_NK^U0haYD4ZEF9pDxE<B};46(17095YQn8kkXW^I*hd^QO%@WxPEH0ybnE5cxk+tjYObLbDs_;bMlPX<fn)O-^ja&`qnAoxZ_o-SBpfav(!zaZc!0bgN@qTN12L~>xIEmVKd0+BzrvSU6}K{9*GG2xI1b^feRp1P?7~QEm}@qD#4H13nq0(f`{!(Dt77mQtB#;v9BU=WtXzhFg)+`o3^NoY0F}cYa`KGF`j0EN4i`+W$@MLdhJgagGyhFqo@@cVq~6+;Tsqh#nxXBRKQs&0N!!jVPp2Nv_0B;E5+=20U#4ymGVt6)0*&*y{<W0ESe+P6NTL=LfKPDY>KIe<;%3jH*i|F`0{6lx>a@f*4SuPtGbR+L2T`T_)w;wkXC)YkAS9wqWaTD&^C%{xumGsr6^fWQI3@npI|r#8JjY2=<k0vHrWJd%HQ|>tW3tD`UipOb8DAj3Wq_j>-qZ+Nl`Tq8Q$KZQPq1yMppywi#>Om_u|gNEYLTa-Uo`tn1>)fiXrdE>E6|%|BWGx<fBrA_*Dlv3JE`>$6=n587>C_w5B3vQf#Ka$S(}{nMaL9FdHr-cH(zsYzY+JKt$KE0W|6IB(oyT(MI^EW5on9d;!*a)7LA#R|IPYkCSLY(Js-)A;r3XwNXcH3ITZGaw7WP9aTkUCHvCtF3xtWJPUBV>S8C_=rA}quD6`Jg;t0)Ooz5%cXfefspr#BwT0Y*0t_cI9nO>HIt-tQra`N6j!+7Y>{E7PA)jk&b$I3uDKhVC30C=95TwucR4VmyBW4`IS0GVqJ*s5i%s6iS%B4J?7p^V>9!uC~>&0qyZA*EG+@1WqFwWy?)KahK<18ZWjDEC?Fgbt75s@*r?b8{0CCu(m-yu0Rk;iR`qRQ*6U3l5j%(G=uZ<zljR@2#RPoMOAVeG`;fO~5NWJPC3xkQ4^khq&T{9s*RyJ_!{{oq6o&3-cT1%|+!R0GsoP5`l~Mkq6-9Xu2Ih|F59Sh+?O|DJ1qix&2?su2<aE0dFibc~Sbf4qZtrEYy2qNL=oK`}L%LHF1SKChX4Nvz?MScmKixKz+batkmuBZASd$y{CyAzGFP+=lUKRe+T^`)Cr*X&r*|1IvPz=5K_ToRp!yJoGad@xlt_VEX<D?2;d6gq4ACa7{C;X%GKS3*32KuP7C`dXfaXv;T08JzHkHB)QTkXAYx=i2I<2qm+`ryN`+R3Iyenx6CN2WEE_G?o*n?v`I~Wx#{_Tzv-0C?f<Xpl<{`&c4(aA%e5}yE}nKh>zy(sp01O<3u(aBH9_yMP<tdD#5oo7ua+1IGkT**4Xj7N7?KQt;w!wC0;)%|(@edjsNGlf#{Tx}5AwwGzGF$Qoo_jkh?cfZ8&4|iMR9YHTCY0#DgkG@>|Qw3J!sWNKED)-DyQNCt^9MZbLfe@_t+u1^`FoOYWB02gU6jagl21K{xmx@6K>03h5PQIz!N93iWu24q}eHrjFQ6LP+AO}9sx<82)6)eQcytC<3z;{b75;x3Q!ZUGdaMO*-m#=-hA4OkxUWh)*3FTLz889<K6OWLxYku>n{P#Kt5RR>Xgbhx^Kv3#0^;(QijIlUKD3ATpN$CIvqCdKk!b^3l{_R9p*Hxa9-v6=x9YOtyh7LgdpEjUItia&@^a~!<>k|r=ys^<ZM8<^ha4YLXz<vhoOIkQoroQ-%d!#M@ddbc?_Z{mZ%dU@nmC6lw)P*Qm7SH{E;kXdD`V?W#*bK3ny#>KZ+z#V?wh8yvTUn>7UJ`1mwjj6h$y95||vFVe1`C+$<6IDhu$C)Obm?<bG}wF=-wjQqXiGo~MG^m5U^ENZQD?CmPt8jfVE5XA_v^fHdWW^%*V+gIG`f!Xm0*#(}H>5~%uLz)joR-@#%FAkKpcG1~zVwHcTLmBTQ5mhN_Yv`*9Ep+pivi6P(6r4y`)(y{D%v-;7j247aF0YIAmx=y4f38=j}z%w!X1G~<r?p2~tiQ*_~%Je}ik=ZvY%xK~%ltj3Vt8r=ZPF2tY`qT}Un`FKEU)&nfGSBPOu;jL-p_SwAE>9aqLW#>jLDo#Z#<?^W=tvVOfNPJnPPx1ux3ebM9$uOs5b}qsVlxjOJi3;;AD+2C^U<zBu~|G5l`9STKeZTDkF2Mvbs(AV6RPR{IDSJjAf|m=OTiMB?S1%q^^C_tpPBGQZ;OE?N#wMzI&r7oJ1AIY_ztst-e0BWl5|xp45e`U6hfVF6AEY;DHPauhi@z6r$*OC@CZ<K+EX~=ln!Dj*gibbR0%QF*b~$Pgk=q$D~-Y6g_ahed=p-({?c%iBN`+F=qKZknDJhUkm;Umz_za}9))z%WUXw%y)G!7oy1BQ{60{)mLaqJ;jQ92O=2pn8?^}CYdsHJvH7e3I?svcpP(cS?yQC49#3GA!D}<$A-|F)OItDOscF-TzRP738HB+FUY;=tLOXXQPe^o69rN{60PDp}G?<_$O=2PaD|)%2siF%DbxbuHhc{#US2n*<zuPEM+LVt<!AZaly`#3&qYIWtao&nAzzj?<1uO_c4E2(fheOb30nvJJ@bm{ohyZO1Ao3HED@YRH6#5tl7_P}WZN^GN4OuaU`ZB<m51=kT#S46F)*j7WR5zhZy0A0CMh%%0L|3(Fb1-d!%CndssFT5!%>JJKiqALLIhV(S^y3XwvK35Vb{C}7QNzGyS_**+%{Py70|Y>lt)ZTUi<^D|sNxqw8)m7vOtxe|u?c6I%l{RRT~08aUxR=k3kgsx7Tk6Tw}MM!CYcuM3e7DwaVRvFL~glgv3y_L2<sTc?D*%A8<F9Zdpn&hp@niDP8x2KC1~Z<(!-Dj<O{@F2z8hF2od3c$T!aq+hAhJk<;e*{zzoWa@kMelw))0Imh~J^eBMCqMvJ1BCh7PtG-g4FC!iz0X^mpr76tnBli)u0_QHXENVM5AlfYz7zSy>lP_T;A8PdP`e9zXb|jnBq0@^uKh`B8o$Ng56@#9OE(AcGy4yzb+uIOTwCOjSY+;_)5uis(GEN2*{Cd;`3?L|6GW7pKDB+6PkHE26-L6VShy<0my}SWo(eB=uI26cNoIFQ{0fau+CU=|+v<*8hhsE0}+Odvkr}Sxq2uf9*!vccxBWV+j8<^HB@~6aE^;25zEMwC|0R%_o5uut`Upn9sVryoc9L{^~n>COm8$<Pi*}dT^kSGavC_Z7XuM0(DkMsY!@<!@jm~`%39^6J{N6yQ}5y(F&<3&z4uy}&S^>G*XLzucZAlxnMUip}~3>sr1fK2&}RlX(SVcC>U*@c~{E(BD@jmDu*!=T+2i4;F^SwKzXH3_G+l-`<LbYcSS-K(ym#w@`I5>W=)W({k#ZV1b`X&y0Jpz{`#9s!5^f+4_FjN|B}Y8xx#0d|>D2IK%JFM|BX##6f!dLoaAwlDryg!qdJaTu(SKg30qB|hukH^R8Hi?P5x(D1Bc)6!Ki1O!&>yqa@?9;)m6gR@@!?7ohY>2v6e*9FtCGYY{a$%a#wRxiCN#U#W;nquQ(q8|xl3C=>3B5c}K;@4tI%5LDf&954b`nd{JpK2oBQ-xz#h_H9?N48~&ujDn+ImeAupCvxgcWl-S>pY|dZORfU)%Su+6tkO4yRl;^S8>bDjMZ5Z7-ht9eGGO!Mxe@_DP~5gHlzXE;3P`FHk}q*!+DroMloC|KNk*D780>cxLr8sYDcFnx@0p=D}=9Ia6pqp^+Pem8UsyC{RKt@3Ury3$B=#Fs`{a@`{@=&o2aw#GgCigDq`~?NW@dnR3z3jQAq&LR1wg`<&l3!e@5wF<{G3bw%OSMSS>GG*pMg>Bt85W=VtcEnzsH_OX(sr<M}7Lnsw72WXdP~xvcPkGXjduV+Jm|=7>R=4_%;>a3hYBCdjs-Su;n&b_rkiNh{lOZZM6-zkUZGY<2`XRFOPK&~ApP4FF{cSS&~FK+5<)CH}%Sp!|)0;J<xsRRKMqS~RIa8tlV0OqM&I&OV$5cikV0?B29fQcIGE6qx<vY6iJq4>bdo1G59?1N&aj`Ihp2xX{bb(1StwP3dXK&++4>BYfY`dy9I6p@)z92_bxsI(PjlrV{En-AW{qzpM%vJQ!z;&(8cJcjS6|hUC-du{MP6{q**C-l2wYpPVzwhV*00_UCZQ?dP-^K9Nqxq;jFt`5YI%$g%ySM}Mc>4`+<D-;3?-Y3jWHCeQ81&yQt{64L4a5x)0#ytqROx2ZdfKmF%(>^Uj3bm=Uq$Ymp?dq)Tz{1=%*31dfQ3H|@+j30N>N#T33<@5WuuRpT%XJ0v?eD|MGw)4}LO#LzFgxj=fyZPvwuw8V2+~3<TrJUPRJ|5YJa?1DmMJRo4IwRHRzZm^>#yQxm4&PAZAcK%UkMmzY_aOD@x@Odm2qJ<$hfd#ofArBvMhWA;=lo{NDsri6-Ab{2s3D*ZTS;3<TZs#4A<UBT(bP=mb@dOH=siR>Sxo6P&a#U7Y6r==RzE^Kpic!yNtv#f7ew*lAaRAgO{2-Q>XY$_Br<k)g@k-QAkfq(5eS*7hD=qB63*vlY;N@Bt+j)Htk+m;a6*}^<&Q$aV&0(41OkCFQ)51<f3q6RSEZ(!+TBX_R7Iwfq<7xjr%O~zl4=cBo=BA1wz8vxjGJaP)JFTf*I8|n$2nu9c4`u@_8~<|di|hK6p#lc!jw7&WBjoxna#w^MO|D$oPkB%ev=A1wl3;lJXp0O;)$&^Ldzov2uS5={u})YjZ~1WDhM;>_o($mH`$7rgQ{Y=o(tFy)%V1+TDxwN(xRiVwOqmswx-7FPMh9#Rcp6ZHD9$ApYOWz9RlrBt+ES2(ay+Nkb8ZalV3mlJH%7edS93?Lhq7Cg#djp4^Xr*iR^|%g}B=Oy~IATo@6qcizZDHMWihb)GmsG+SMc*qIlTmYQ@Kr8H8>>20&3M>c@6#RE)WTxQeu@O|4EJ>Jy_zqnVOM<5NbWSV|PD(@tb;ZOgG+;iwf}-Vn!D5j%=G`<%CHPNg&kL&11xn9BwQ(=o~Pa&68s$4whDvZ0O;YNS#LT~HjV3Pi046<LK<ce4_m(x~_p3K3S>WLl<mu&Mc^eLfu=BODyH14oD>;^5#|&L$tB%q}RCX^nyyY0XVFxUW}Ap*Ht{L@l!sVjMI$t-PQ%R3_tkH5pH3yjEnyA0C+Wl4?_PnMSc84YqR`6;xNq){tEd1j=Al<ip~lvjUIN=EH@qOQ)5O2!*gxF57f^mnzNoscK+YT3oVYzZa)-7#fV|^QD>UXKy$VZQud#xqP4P{osT1-$DuJFBoH#yAv&&vvKPF9T$L-3d}Q-&!2{~q2BVn)LioAzzBJ=`&%-BH)&J;h7<Y}MG$!2t4U%vl#kND>}CLW`)-6!JJ5jimf!K=#^>)pI1wAI1EQV$(L>aM|4RCiP_WvC<n6z${mW2l^nw2+x|`5yXg~W+fZMYdzTWqyJ`2tklF+x|>wlL^sa&TPzQ5&IHB3YUh%Q7JL>!_h+926}`_UJA$7bU+#i_{%m+pM|u6ezdt6^4lYX)sTIIS0kvx~u8FbpQM+Tyh?*b7U+RnPzeM+nV*L{@{XWVir>2@wzFLkSZS6A=*;AXY=-$@x501r0<Xq#9dH{q=--dQ&#;!Jh4yyN#_$Yav^T5}O7v_c{1nCveiXt@%;9gVfzWI%#?h>pOpt&Rw_#Z0bceJ!H6>Vw{nNuob}`8kNDK=`zXa3}^A6qEa#-s~OG0>yotEp+lwER2OaXrRP}7>1u~+VX*`Rg{~9xY-)#z3LXntQEN*qRU~(8F{z>?DAzZ~x6*10jX18gQhi`Tr0F`gqa@Xgf)bl7VpA5dxinR&U2wy6)ai2CShP<~@>I)mFg9@Ng@xvL8JtD}vU3{DMWuofB`v?TpVO^JdhaGyJyrdX;50;4^Wiik6&PS>Z!az`)<x<Fx{FJcczAT!v*Ww=^zC%}9sc0Y-uNK(1>FK&dTx3RxuQ59|3+JnrhyewC%s1<b&Zx})CW$To>828PyynZR8Qq#Lu=uz&27sL{bPIDDin(T<lC3h(KjE<rjhA$Pu=^)hSW_7ql?dZKaSAR$?w}El<ywUpE@^EGgOY6#e?n7?uIzxP2|tno9X-)CG&iS@SR5aa{FISI=iPYg;etU&kMXEW%*Bc%J^iA-BjWN4MGz7QwY81Mk+f-hLEH5-zQ<@=YJC7f`sMb!eJnRGwjjv7_oQ^DJWfyKJJ3#;#_1=!D&iE1H-{jO5*-WntGh={*p$f7@k_U!351G121oAWGi*z*@mIXz;f|CsOZ2T!o|hz1<JxF7Fe*UP(`?l&I;99K`?5yTr5xs0g<4=07(d`5A8v-_EM+Ir0au<x*FCX`!t_1ONKL}+0BH;O#lhhv7R14cwo_{beoE%CY<}ysiYpG=>41n<N5P`5Ka#HtL~?RFdfISt1U)j!92g|d@Y}!!pL({Z~2i@2<iL$*>pLWQAY1}_~M+D#%7P*&m$s7_z&SMCA7o?!S{ps_wzN3czy{OVSE!F;^{{M7h|P_ubpNoi)JTQ;Toqp&T48%)2hl*;oOI&f_<!)F-qyO>GU3{YXKpM&;hJY|55nUwVX2p#0Ct}Z=7$+_%O;4?0Xtr`kO4HbJ_j&QIF9VcWjq1I(}Z)&iQ_$jnES3lC`0c)k3e?W&2bA=dNQd+@{Yt<hlG<{z$0VyRHG+y{nMBf{k96cj3g-K?M;74N)|K0b)Z$v_X_X;?<@zXSiz_utW|dKzVNs1mZ-CQ?ZF)Pao@~F_jve5*auW3=z#;0ZOYxNc;qy5EIQ2{t*5qe7<xP5rz+vg$!1^peGuSJ9Yypwozm<bgo9%SH!8WMIIO|;~WL&ap_+Fm#M9OEN0_D1<0DHb9_|vsc~3_{~tA;GGaU>&Z0$t14JYt;s6HL0UjWQr~wfOyep;)ctFAc2|!?OI3axW=-Q>$3uZ|@+vAy%WFdUm4}d_@0`UGpYdob!wMelC3IYV?woI!73)IhM*Fw}ZaJr%;5uGkWa$Y@g8LMGv7#_P()hrcw0s{*!L}c($fDHuChW~<Fw2%cFSkS=2!^282WH6zpYGEQ6h|M}>(<d|ed?t~MNTyOmIDFV7lChET@L2}I9(seY-(yLe{pX7szISGCZ6AFr-GcO}QQ98dhE6dJC_jA^(01n*pVHWxoE@oWCT(Ep(&MDfl;S3#q`>*DU2Ru<GInpw_z*Iw>%LLzMo6t8muk7yv9c4Zy!EL`A+tTG*xlE&+eXWH_{V%I3tB{zC}05%Xd6<%uEr(80VRk8(3rwyD-TcwPVk|@puhts&_KO^lko(=z)(uzvw?yNCUAIobT&jVRkg8vU^09%Bp~{#LjzOUSR^j6Y*=1Lhl2CW*@4l48y`yt;^U@#@n9}0pN<Zw;xGV5M+iq#>8Lau7#CETPNt$@rXCm$O@^iO*|=DM!MPY9N=*hsxKVjva9}<<7Y;?o1PF8CfvHRYaa_BkXs6nM7Xwt@dw#(Pah|~7;7B@%T(l+F2qa($iKuaih$JLf#O^(!XaovaBOG8fsg0fc9q4||9yuWTx66#5iV*`I!PSirvdbgi?sNOaWsF8!%i=A5U&(*m_*(XSk_N0?6Ugoc;nL{6;#2bqRYo$OO66if%WMsXzkP70obtK%w|u?KZzWuB8vAYhc7KshigN7zkN+l@iEf<Yrrmi)Ux}}r8R(aIjB%&02Jw0Zz5zkeO4;mEoZZb}{M)@JQE6(a&FB4Zu8*l<q3gYn5+#K2ed5mJ&PiEqGpI(}O%pmMO|~GcXj3TAJ;m<sstTWHVdN@w*+)g1XN?Qa^qWGV6pC6mYd6?%SY;BGHzBT7Po{PWMo(SO<e_L3%p{QwNMtkR&X?_8CiBiWVoN34!uOdvZHtOX1WSPuAOHX(6Bicbfq*b-0-40=oC=AWdz~1Df+-4%)HYZzIcZ|;5!-|^yIB!NmXJPvJmqu02_Jm(xl78hd-m(zUf7N5I#tvT2G@brhOGc%q()I|AW)^y*zKa@Y@;kn%}^WFBDGmgXQN>n&0Ep(u180vy@mVSlT?%%@4pQw<YqV!ADanP)KRuUCzr96G)d!T5AcF(Yq^YETsEJL3?fXIqzVygyHLPisjNz++q*7E-+p}X^|vQ?K6U@LySVE{<U!xRo;$xb%#ujBoqba?mBL!r4z<H#R!Z-jiNtnqQa|saH>;pUajC+licvJDs?xMCLYHDs>(5O<pw`ojj`C?ufkc>_IO?N|4FP21?u{*U)nj?HX!%QnX{@5w7Pohq^WdoPM@{?Gn$2LZCb8B!HTp`GS`Mu4>QIe>a;mvbCwiPT>hqw2q5yqX#PRHOJUg)~wQcA8vfn5D%*Q6Bdtdn4PF|T9-NER7@^*CXv#tL&-1#4Aw+Q#mjZ)&#n+;VsA3rH)GeaqN!T8>FR@;{8L~uTDbYIgQ&aTJ>nSE|N*478nV6ojJ+Rdgp+?c5(D)m*iNmfPVsU0=X%Jz5~bkEwlTPu^;M_0;)F%xQSA>8<r8!8$a$+injVnuabsCD<kR%{xl(>mL!p<R;Nsa{)ES6%3>F$$;hS~!(M_$KsrC#6mcrN-K~#u`Pj8l=<IFilI_L&{yF?ZyGdrjYn?d{SearBic(s1(~+_}pUChOC6rVOyz*G}R3#Q(%-Fi$+?0ueD+t34$z`s*<TbU^i8%DpDyT%Q7yEuR%(q5aEaEu*y(UC>RqavYO0VrfN}9DcjjPiIPcEwXLE$9ga$IQ>W8$E#sKPD9YCf<9$%7d?lLgu6mkOwNz}wCY*@TA2md?BP)5zrX^{3s1ysC1`3A}1|ey7V`Hhz$Ywn4Q;}3uXcwg1RAz0=sAjrO8)9zrD`T9x(WY)B&K3q+kTM7Juwc+gY+AJgWRs>!H&M7stRG;<wn)%-HD=kZ?Xp_3+o(kN*tHS?0001!KmZ&dCKCz7@n|@lWnr4`1N5N?)635U^k69<Q4twMGmt2tzyJXN3;;m@0Aa_e`kyaO#{$__C~9#bH2yE8-ceNId<t{=BNi`TX|pJ=Ll(+ggh}uklzg`_IY+04w4SPQ3XC$CsFH)Uo}j2`D4l6wtgmb^Qg;l0Vj0XY9}A!!7Qxo*8HFZIn=n>&4y%N^g&?84c>{D)h_2m2<DP^&vN~+=mz!H^r(@#*ZRr}-2;jxqCg7MnJI_iXnSLo1Wc**N7%mZLbC%>0VkoDYz-&w(_+#t246&^LT6<0PNDB_v0SRso&E@i@V1=Q9Irv3#h_jEzycqyY*t~Iia2Ilev~XcuR%d9GV&6s@M4yBlquIG9$2XfOiY>lbE&MzdHp?|9Y#_gXQE!hI6*%}QSE5x^G;_F4O-+7I+D`77wzCO{B2Yuu%K&9)eFzVeP{lW~7a-@bcv(3qrgtrJ?C`1fn>5bSGZ)nX$ixqy{s<f)g7}PcBKzMs?4w?d)iFhhP~C`KN2L33jcUe{N!(H84}=u>W)_%@X|{1G^HGnB%$HO4n?&Y1cu0YPu%gg{@dmOXyX2{>4lRefCC#20M3g9UPbCr<VA_VwahI~gu4eM!Q_%!{<rG)PNxyr(bn=e%_e&iKBaGy6s7L5pf0LAeo%WoStEeyW@l3b3kkY^uF=o9O)kRh2s6IsWNtO8^G@v7bqa;PC4krTtKgcT39Szf*)5(s%k-!2>r&ch^8%A?GzAKPzuM(6IS%`$buiFN67d46-!wH)d9#u*rJ~Mc#Z`DEa>{o`wM6p`HOGa^~o^5NK9BC)QG%HS{HEMY2fW1?Zw%R}b>O0(|5(4U@dLLL`B*FA&7%M2`%OK0Al14;0^s9<q{}7kJ5yXEognMZSL_B<lwrPFPUuh{P?=6AOX8%obbgZiDiHl7y`u7ODQHDiwiq7ZMO&+WUFNcs?R_+-Ef|aZVP&+mo2kcLXzN)47Cb7`k3hj{Wk;K3WSa4D_A%!rTrSzW|9ezvHhQ^b&r-v~Fen4gAF$A)!6*)cKkb0$k;>j!@Eh#YPOklytb;exb;&Qq&7?04Psm<SrjgKl3mz3ANx1xF$B7VkL9RlVpML9$&vftXJ<?D~#*)nT?nBJh;lhM^srK?Qq{7>kLQmQ_our`H-<P<YP&ZSW}x8*xsP>k~!4MlM>!UhFsXV|R}9C}LcH>WmQ2t!DHIw=5OKYSd);4IwZu#c-1dYR0911<FS=t*Y_eWL^Pow_elVz|;N+PYfg4RX1CwAuOR`rFH1CYw#%8I0TlIFBCr=IqfGf{4`KyX5ADg1i79cSCKs^!E5W-0dQ0epxyGS{hZ*=+?lY0QlIX;_?`7>B-*BgD~@WV<92YaeAC~T>J?+Q<?27wTkm@feCx+cg;?5Di-43jTzm7{JtLzRIlgHoH&n)#^i#-Zw1+F429E3t}jNV_{O_*0cWYJ@O=WcFRSuFetYp8{JP`T70cYc@GD++BRm&QKxNJ$`+#|{u$2#3zr>%#tQ(o09{)KQ!iYxXqBx=Kv!bPq_{G6(I2_h8OImC|Y@)T`ur*O@A<1;mRatgBeS4yiYx3)NN1VxH>oQs;lNx94jY*lm>CNHr9M8&shh7^4-Hasvsi%B80DAZ3f6ntIoQ(v3d4YEhM@rw~ISI1=JRST_0@qoZbxj;1XU7L8YoV`zthTO7uj^PiMCA#Iv2DDkHj#r69jV%q?g3+W$-JFZY7h52E|=71W!tFW!Pr0GhuKY+WQ!XI+sZmL@>v8k^&b`y$9=%G5XBoeiZ%sB^kK;ToSnLEDvB3QX<kj$SJm@<rr>BGre^Ppf`MHaEck;CFa;X=!x>?o@J$>8^3IP576?z&Rm!Cj{#u9f%T+B_(l>fY`H-eoP;uyyx^8A?!m5x!e5i@-vS^koNN{^k^ja$men*lEX8m!ZI^4nkWvi0P819*M1z#M7fV>%`a+MYm0gbohYj70eq=j|>t4rQnNr;2k?$@VT1?3{1d<>=GICd|HCkV73(*mm!R2;mAP`x2YHDbHbw*8#2gmf5r*NR6TDrM$Iu>G9NEkNN@BOmxHs)CPTP$cJpgaZ5v_puX`2Dy8UnxBqIDowbEFlahY@~4gfu+1{3Z~*|eE+68gwe-vm4msH>KTYf{+7w9nlAzT$uJTgN<V#b_$u5&>qDh-sxEExpNR^<QQKcH9`P!Envm`EOp(pMHiZv0^P9}a4z7D&;Uw3oa6xw^L&$=(1FT@r?iq($)HLJA|K{RG#UsoYYwr0*;Ge(-%rtU)>C9I>t!EyGmkEfhUp2C;c6K&cf;o#Fd56EK>NV59j;o}{H=Y{Z1r`Y_R<5LA`x1)|+Q}nF^-L0Pl?*WNQIkj?dQ=Xi^ycN%1lQsXHpkjMe6(q(tUlYelN<h03?0H9SQ(3+FulqWIP$qH87W|n$?zO8kf%Sv6*2S>R*SI>-5mm2k&@%c!S63~a>H?k=-6pad)Vb@Ww(y?kMj(*<H}lJ=n;=wMS{?Rfpfsjb?Fz|~Pw2Q90<jWr83o58z@SPvb6_rzO@R=hk8y~upjw~6;rIc}J2D7$9kOOTGnIM#=ottg#OF!lUeApcNl|(QgV!b))+w4{Y^t3fkjga6?vAhpnnKfNBvsISAK3ndfv~fVw*woCl|AAGPBBPI$j8arL;hW7XjZX?CqjLEz+StCzMgBGx!|Fn;ulbif{kx>KkzCBg%OPM09lU8l*V#ipY~@DpV1r)T+Yr7@!V93QF`WIP$bDP8?;6!(k?9qF|ea(<<(jt>ab|;@7%mDUp#*7cvEYiKhZC$Xfw7`$40wcc;r*}w{W8{4PHGaJXw%r*oL)W9`)<*1{DzJ7*(Uebtm*NBRA992cSZ)K{IJxuye*8i7M@*aLM^@UqBP!MKMecItZW#74U-srcvzr<UNsKuL1{XA0g*jZZAbUmSzMY^(`Be5+_T)W+FQPrcwIEC<D%RfTTV{OJ4vG4m<F)w&rVz04@pRE1I70Kz6<iPL@iq_*w>17})pI3Du4Edrgc->Wc(UW&#9bj#P&s3qNw2gf++#P=Dw^0A1uota7}Nh@PbjOvm$5JF>HAX!O!l4h`qEg|&s}8YiI^evA41qd;yY(pTx?2oSdf9xk@jCP6M6g40?@nig_8Kl$-%za^;}NS=>U;o*ssuky)}MFNbpNMKG93d*7lMJDzGu@qM&F2kk&n%@E9V-s{aFmj+X>gg<BpYd|^wxvpOhjz{qYo}$yNM~3RwzUi=ua*DCZ-LfdPhK<Zhuwf@iw=SYCX2j#_)5})W710($!(H-R>^Isszi_$k71NdQQ-5OKg2kWRR=Btiwg?oo9nyqwpYfcBih1;#zEyo3iC<i6v0E|b{Nj7j|}{0!jOY1LmLesHZ|bx7<%I8X`|YvW>XN9F_5+O1y(=+C`xSfB?{$&el0?35HG8R4EEd43ObU5s7%wE#e8ss6Pf~(Z<HA_PxxtriPcm>sMeoXPXiQT{v8Y`waz?=q9&{IBv52z<2|}!9KM<n(dZ5Kn_e22pSQo3mDP8Ghnu)HKt-=%G}0>J>^zB<_Cw!O6}|BQ{bJzGTK_b1H3U5kafv@_fu+!5&6K_Y0(R~(F|COMDJl_JM{-wvpA8uRkNluLxgie9P&&<&JDNU9Mq$EL_u#T_svv}b1foWyvm*BV5FIv=Dd11wdlKrxCGx;nGGxOqLFiW2YvhWPc{F@i5i(D2eO5(Eat^M6C6$n!q;<dZ31%Z~#<-8J-&e56Kt0|f5<D}E5l2JI4?n}W0lCpTTRARoe{A7-*nfEuftfP4gU}5Rrcf*}ctL3R8s50gU+YF=!tx{>F?tq?RWFjE0YcM*&v5ikG7_n#y=t+<UD(jB>&QQKC{@TT0<9cJ^hp+dBQXy{fp3+u;Ob8axN^z3)vD+Xpg6cob(Cm~l{%GgojN@QXXiH+^c=^#%J5s9{3mJD0j3RzeYEOP<>)ol?JG}FwhX{rIJiaB-w0(MTg{Zh{G(2AKbYTqLHav1vjgezb4e`hvy?%LMjn6kbhnsWuE6+6Mr{T_U{<PHpR(@Y0&uQ##QDH<AP)Ya+V&#p@O%y7Vo6-I5<2RFGvk?~hGlJ($Q|m?%E8V784xl{?=zzr-ZCA2ln_s3#a6AH@UN7<^f5^uJ;^-1z>`dXWS<2cX1PLky0E`7o|>#nuK=s95-pj%V@oEUqaalzgm4pOR@tc_8um)+Wuww2o?d}Fe3ea$uTGhake2LQeM3y{fxK@shigQJ`n~^e4;Nq{T5Ic`fj?A!HKOa6jHGzqh2-tVt^SV@0~om2k=3aVbj340U=Xzq?Cs~L{L#vsKYH1o^^x2+r<s_SXRIw_SRRzq##OPl(nTc=6NwHxYMoThVC4h`fstt(VGa<b<X*~K^Q>NE;JotE&n89&*KeL(Z>{M0NAy+eYIje9>uKn2NAktI(BWbPg2pu1;!{qfp?xpVJU&W6>iZz~qv~DJv;PL59}==cv8s#r$o+x>2gS#g^CR7W!=VTm+Yf6RaJFnxOfo17?1aN+qIt??JU`*ygGDL1kPwthS?zGt9I_4W-7n=1d53b0@<7$SFwQ`jE+qE&B1L)%#M>al^wM9Hmyne}ssW-qxk6xePI4cCt}vw<_@wYeH3W*N;ph@Ai}TAL&%-_==B#(C$9tS?`r4*CzaPbgnqT0<Z|CJzS9PK@fPRh~JGB(Nt&TRMgHq_&Bb?`5iiZh!h&12v*On>j+FPc00kjAlp-9SrHFZFu6%6%Sv&frtSjx($t_)SZLdGtsjIVUb6qx--&xweMZ%%W6sq44%v`-Ap;_Vcwc`~LD<dZ9~f<z5?Bwsk~p&d^MxHUy<=K~+zs|qlzp4n}lszY6nw37wDLO~Lk+_tJ{8Q08Y3@dx&?q*gU8o<!!HXX}2Q;Od10Ie>QRKD_Xj;2CSrH2a2gf&1%1iP8V!9x6DT};G!(LYP&MRj1X{ur(prjxRT?#0%omk>akI*|eL7?GgO=&sVO&}?23?b>>-Pa^h+b|e~ACDt)Sv3Jy>-(>SCr<g4Q82#uLLng6R_*KVLEhUQ?e#as{D!Op+sCOOP-7jmgC~dOEe#Xr??_}c<oor*R#Q()D<O^4t$)`Z<69gUi3;El8Z47}XEpCUX1-D_~Cpb~W2B{TlhYN>@P2WX+jCk}jLdZg>+f1HQI$cw^o|rH_m(A6}fo=P;PPKW<)Y);PG7HhS<xSiEgwJK(wNA2<B^)GQ!t-mrG}QD$9*72{&BLq7e|$A9MVQ#V)Fhu`Dq&4XPgmh_T34|a^H|e38fN4-9PY8eiqbKf=6*w4O{v$#ivJ7X)V9{7IkqNI*CmFfrV`dK`-hg3*{!7p?$KL!&T|OSJ6k%teNp6V7+e_9-L6Jbh2aZa_q9?5p>Q=noxik+9jv7SBe7Zb%GZBweCg4iS>YY{Zj~ZD2d_HVG#tFc<W6TxleViIEsE~(d-OC5e>6ILyk=9zJw&jjv+;9VTgn}k_-Q(VcE%oAac6-$*Cj@K2O$hR`W)J!6(h|G!CE2nNoEbC8jb1&(ViuZq19_U3~4BN(4l8*fXulNnvA0j-vsGP{x0jE9Wy@y5{sEU#>%&5*;TL1L6QACn_{5MI(TTYlOaEK*)lZrDA%UIY*}-R3@(V};oQ!%y@WU3k7NovW|5%PV<od;9vb^x;t44-uyWvq#io16T#;Sd*(;6CR!C$me$9+x+d4i3o8xK|DMbGZjhySjIU>Wo$aNwJP#2P2heylILgGOdh{x`)1VHk~w69~n{{R~kzR|%+Q_kIL>u`sxC#Gs~9OIQ6sPFYLv|f#<&V@q<K&|4mTCI(7I(o0eD|I|fBovkP^<24u1#YZ7G?w)9ObP~id1g$G5XZ0%n}kVCqZcTqE<z(hBwL3(lO#6QMhfK$qX={%l8xSe=a*Y(GMscq3RW9DoadlKr1!uFXYpD=7s>ApX%X-(NV1&Y^#XJ<va;vsl2r($gz}A;00c62efORhCQhz?w#w<I`#~#wjybIyD3x?f5Xk`wtUD)PATAKAB3F-%frZ>7v?4=VN`-`?urW+S7H~_r?9-X5o+@~W!3HAm@A$+|0ip`^kt)0Y-#SCq*ln-HN;zwZ6=2?&r6k($7T0lMC!g+|I`rYr+^qCQ%BWfp2G$dWRJLNce78Z^lquuYP+_zNZ(~1>1(RQ|pyxYzrCAt-Pn9Vbsf?H(hUd^soGMQxgRP8xNG7&VM4rW5N^tDG?tL-M)I8I7zgQvLp-W<s@I*&@%hw*tI#wOLhuh?_)vl5pZT=7(i$B`jo034ojwS@T`C-~7(B`QB_Gfn^c@pP}OEhk&M}ri^%TW|!4&gn{oZEtzWut@w2Oz10cA}TE6A5}Br_3otQtO<_x=5%(Gyrn96pu^P*7HBbsk&weUK6g)2O2FkdLMy@g@hS;SlB9Cs3kajKGVO79T6;c<6ygusmWMjxAB)pVchCA?xIjyZRTx#G^4nD>raEyQ~2z5OI3l8*M&h&r_Y;g&9?`du_K1;DlDmftEPA&EZO^ACv3f+VXFk6o<`UziMxH-dNRWdNg`83cX2ihN!-!`WC-|}e2<!)p-Ihc#m;+7^ogJylQj-%YBsuL^6lunq{uL4Hz{Qn?@dgBpr)uXiB%+STTWX+4~wlSF|ei7OfnPcFM;CtK`6w=g6Tmm4Ep~8>E0Boy*@;HOjY+W81QRyixWL~#z*}WEXO+RQvtx1=k}0Kvn<Z1CJz+mjz3cI8&wkD6Le2dPdP-_50HPc5?GvzSuRMp$|M{+CfOfhrmvZ1`7IU3b>e(KQ*DKsdP|N>lI@bN4+*o3uESfO*7EH)D%e)FBBc^vhsdDUSfODlGSF3o!0_*E*;j=$D;lDQ<0dHIa}794@%~Pj5<v6vDjby6y#v^<cx*9sRI>h4t}y*1vd;=av!wLL40@@84f1DmAP|KwUd_jYp6CNe12)zA5SK#qDX$_ww2zU>{Xh)Ls`YB1mI!;0L?1}xV)-G%-}$Kr^BqOl?*C}V+BN-B;i+hlbtHdv{HLoQDK#Zzoi+I0oN`Sfi3nf$q8I1HMEL9;0|^n@w%sAXEN%+LR#<mB08;3M<=u4v1?iDW6Z1IzRPwelM8qMDVodK}txBQyTgbYBF6P328cz#%wa$=Ma->760%@UQ(BC=}Ke(T?yzqT;?3PM+fp|Bvl^o4xP~wm}27mzznUDg(11^4c(hLPL;nPV>uqb_iL<feJbVes0yIO_7_HCw{VI#JabhdV2QLv|baR){Qj9sPaF1|<TDGg|`f?7f|U=+Y4yGH0?exT`9v9o7z`VXFpfr6=lO5L*F;wACC`}V+>tR9Lm2E)g93lv=n_3<z$N9Z|Q-!5Np4A+#r6maluLVTj>Vo(>uW%%}>1EC7Vi!NmOnp5dYVb1PvA3|x%9_+k4*h+QkH3cX^DfqQPJD3U0)11TEA;NH@<|UIAzoh2FdJH|KFGh^T;#HWV!H7R{SU1kj-3r9~;n49^M^cx_)S|rOIBxA6s^WRw*##2@B7e>gXuU($OyvlhH<vq!=XwSd`xkqws*fH4v;M=?9evL%l}|ADZle2xLjLw===(o|7TC;q%p10>25m0+pVCFDjJBMl-HEmP-mGktoNH$g6spx=*g-WhNIa2o%Bksp^{sKr6t-y@khQtp^r(~%eBF4fHpG)jmursqxOc(4pz|2N87+~1Wppro(!q>a8vOu|`U!N30Ad95m4N<(>>&iQa7~|6JZIS{uGv6N6=23j#H@4xL6j0`6w%I)MVTKaV?drSk8p(=_;k>jfi!SiW%4{;F~{AS%u~AyuW^sWu-JpAw04xzaQLbtpu&v!)ozyy@qLeIm+TUaE4h|J;oxGA3Wmt)p(E=D9W~(t*<vFLOE-B?n;_2m-FAh&uLznhtI@sD5|qrv>UZkbQ8-Pe+4ZZ9prMuaIGG$}ek@1^l!D}bER9_)pC6&LM2MP-G#IZD4t=awxh%||vK&elt_SWT>3vSiUKq4>R|<Ir>FrrqshQx}9~co<mosR=oscK)JKY<Vdm$c@K2w}5FIycwha0jHc7Md&^3kiK1j;E*LG0xi9+B+=4Q4X#$y{KF!#<hX(iTfbb_*-5UQDLsKr#$tTm$mf6Doghrrs%UR8aC5tR?g@ihU1UhyQRBbcVCq8PutbmVz*AMqWY4g{U~2k5Ol+PzL!<R3$*Ci}zMULsiQF<H71gK3hk~WuN<F43z}7E@NjBp33ACUMk|aDzr1V9?ZTQWyg|d0zI7DWfh45p#_s){<$=%ekTY<R0-;s2q-^q7Wc}1Ag$WU&66X>H{O}5XP6{Zv+RexmFm|JNkX&4K^4!Dlh<dgA#0MJ9O%as$m6I2wmXCMbkvwxUO-eqJd_lZq$zEHjm+>1C&(mGE#?A3!1b?FONq=UoXrFsU?glQjJPY5J(+TeoqrT;mSFru|6SU0AAs#@ex>M&%aj0&mzwY=R>;ovKQAG<`_B+L@SXX~W*_i6I_f5*sWzBk&84)oiptcXq6bI&trU=ets#<pMuQUh2wIfQUKr4#S*vQ&t*{IQ*?hlRS<op1c1>N~f@jU}pXH!jv!oF(BtYPJRSrs%Ga;h=HbnT*cC_T6Lxkm^L<J`#2V_+%{sqV5RgG1J@}QSgE^N5f($|PbeoCH|!WjrvJ&Pz-C+QyU(}MKvq(*_C%Y9YFid>>rH8)4#-WDlEVqDP=UC8eA3N0~Q)ym%j7cWP{tsSez8~7=MZivr<35PQoUbjFS+6@BS(7g6fCF>s@FOA&)sT31H^)NbWhJ3apq2Y(`E{#Ll7D|_)k&dGqNO2?y`gNpQgm2A{Stg0%jBugagjd@e16jdWNUw^b$rrG+5Pr17Y0=}|D8F@_`P`(D(MjVG{fRrerV%^qk?L9ugU5XTtqr^t>X)RZIy4RcVHCr%*+sj^(hojVEn7M~{A^|RGj<)1J@C}A%2gxJbM$>(NA0c_*9NL)m|GO36~P<*-BU%q#PAQsb?(#{5Y&*y@fP3O(yojE&^0Pk0Qa@w{5QKnF-i15>Iy1}q>NFwl|*=@(b9DbT#TivZ!6t2jTZY*S`4kiNJ3YloaglpAPYpnsE^)SE$AQ&va{=IS90a*B+6^;+X2)LENFsb-@4o$P7XDVxTDh%Fi;;R6-Os-gTRIm_N~A*k`6jAfls6eL9?^1l&#M2*a#E<U}|vU=K+@xX*fkYvIh#TOzFrzZoQ=M5&Khau&*US<nC=)l~q$KH<BZBh(#=kW8Yzs<ywSRkZhnTlD9mJ9*zcA2V~H5u&}5V7>)kb&z;5DFJ2V);;AdDECY0wVawc1Hibj>;m=(}wWD0ztRZ`jxe755QUO<6qFnh{#Hod&rPfGg5qbUc0D2J_UBVirX24NlEgdR1q(1M~L?WtZ>&%~tM<01X`l&g@S1eW4*mj!6_nU&bYL8LZ96utiE=pwX!{p8>l{W)i9q%7jCJI76l0q>5wWOxW4#|K3U&;9%ju;$hiPEqO=C57}u;a@2)DP7T(|BD&h8rpY2i#2b?Ff5AMNTmTM6>@{6v22wWU7Ht5M1!c-fgp~yq_HyTi5(j13d)Eb~Lp)+Vf|ELH&FG8f&zo?rEz_Ld|Y{rB^+;(p20%Sn=hgAYEKy5~4%psoG19<Drq53W#7hqABCpNjL6<Yj}+;y9cA+527zO!aH4#%$F{iIHMmKJ&EAa^FUFl4!}34Lm3vpY{`R*jK<jx+~k=l*VU7(xGtLr>5#F?PiM=8tW|+|3{*9v0ktvSuC~6!jR4aPDY5og;aT4XXF-L7k+*O5tX?Q2mS<(bwK1bLgGrt-b=UdI-%YrXsy#XT{^<{Ejw^2xg$QKo4-2iNPY~tjQAp%-SueEeqVsaqDr-zrN(YK)GfxsZ)4hfzcOgV0WbW`0hr`e{cwDQxLZiAoYz<+n+<L;eq=+uW+iwD|v^VQDTa7j9-5*;9jR}S?L?0a!r-upb2^xr-oT2qYWhExRg3miWj%po>0n*>2mKd(??flU?>~QY1bEZHv63>CTTe`;hC^q!e^Pgm_=T#!}>di(a@y`~bIeD**$G=ou1nM;>AoHJhil|=R1L|UvV9l>zM!}z+*m!%Xk{O$kTKx*yT4SbAVAN+qDF?2u06765yNkKVBsN`a)!?a@zw&bWDcAq^yb`pqUYJ~<Y4QEoA<Z@@6;4fLwkb|*fcWEy>7W6Li(wLn-%~LsfqWZvJjc`6IaM0$R~G3A*lA?8r_4M9lV;$ZdsCxB`KI)^6ExnbFA#MYd}7I;K02-=@<ylONl78XrwwvVRV*Zl9)HG%q3>d<DoHlqL0yzf5I|lz2Y!Zxqcx@986;0u)-=wuWPcI{22Hm@Nd*M%B{a1I+}}kj;rAw3R`olL3-Ph<G+S$DR8KJ!XVT{PO!d)>y>s*x4mSiZi}zQ^DLOzi;I1Nyp+dgr=b?n%0w}FyPLJobhbU9cWZKc@N3$FurV$r54&F6<yM~JgR6LtvrsWQ^yU3_lhN2IbXpkOAQFJK9p~Ir_pcX0Ti<p~_Q0*f4I?xL#&GHVSE)_Dhmwcn+2VgVFFU|j?bR@(&l|Zev2|Z3u$+6==@x?st3A7o;u4Iy)f#xoJg7P);zf)H&n<RMQ#Y1_I-GM?UD(VY?Vpsq#`YSt>HN#kh8-<xfz#tY!NM1@WRH;P@^|v>#!Q|mze#AF|E7kwW_Ir!+6>S#5k5;>l$A7ZX8@+T5NBfaJ0)rlKZ~}cKO&QFxYX$h@pHM9sC=QF)cn~w(m7J#vV^q{qUw9|UHs?yA*tvRE=oPw;VLZ<<r~wH41sxI=x}dcsxTll70Q_5pa0Np^+lSyKA}R9;r`45i?0wAZZzSPKEyEOZy94u6sHY!8;IqY%^wa!U$&h^0k#s;rPfrIXCA3cCk9yIUschtX6HIN6Pi!&?-j74xZ;gs;sspId;&W+2*p&Zp?sPwT@YmoKa*pQx!bUDj?k0T2guv`Wbwn{YNKSXI$;-ut(q5?ViVM14U5v=Xwu?2kT-(JEA;?tt*70B0S}Meg0_di=TUMmiwVrp~ErVLwXA=-=C+wrrL}3YNyjNe4k1x{R8S_fKAlq9*aNS`Zuo#sp99o)>(%bx_8Qj;K0Quq&S<ZqRjzC2UagJ*oF5pcho;TJ)$W_z~FZ09}o4n$sxK3m1`<+8r`Nf)C*F#Wan<D<d-PKsI8sV3Ol^_Ucl1<Xw3h$CtKrWZrYwBsjcE+_ve;tpolD$5%rqz>eh?OAb_ZZo{Q1cGuB)5qHH9F!6dj{iwH-@Q8C*uvbX?BHi!mr%0T-D#Dp)s`z?kqLboNb@YR#+IvUV&6eTK|MK%Ko9SI_!gjI!YFvIP~O|*aVC~X;pFD`PPRB^67{q9U)0z3)7+CQH&`~>2^Mm_9=s_;XtxoHy*h1HLV`KnpBnbc?{Zz;>q&e8D5cuk0m8RDbI}1Oz-?<{^CuB0>Xd>JI;ZnjrQ2+WGQkOJ*1+D_dT0jxVZF9LIO0I-W05StVSCX=t7%F9?=PKgn?J_bc#G5<w5ao&%4}-3{h0Y40&WWA@|!^sE)rTtv9-WEClx|iy5JLi9#@x=UetHP=xR8V@bg3DZ`VbVAM6m$W`(kVm5*M1`rcLq1Kte_*9+(m#BHyfX=?zp+v`ikE9BXcw$0d*+8v0NMmX|LyH*W1?c%oyb^*FzZ{2(8EIlRT73tLa0KqdS|sAs1P_=UE!IjBUmew+Jpr;Z$0H=9fZSL>C28oa#EhB%lS7}WF<%|36@dyy#;nG-$pp4=ti8qGt;KuiUSmw6urVS-RFRhmG+p-s(1ry3D{)aimiL=Ob<J}REF!q+PPpBUeavlfig*n?hsC6V(qyLQCh$>MC_1{THV1!Tgn@Q5tw9G3c(eEoU6ai34pp&3%@i@;l2W|=cXuWTiH`LR418Se^B}Ca%tUkSb`z%vxcFyIe+bdCiCtS0aE57;nA_}bsagd&TH*OI{$S^(BJp_~<%SGE0lWz|Vnz@{w$A6>9Z&z?6A~Xo+tXVH@GFgnot!@OHcS|hAj7~IpqQXOn~<3}O!o7wA5<bXqts?cAcik!q{IBBLFLSAwdr*+4|o$061xeUHhZ-wi&{(4)>7}FnN*PbA;W-^3;xzx$o+!Eg}-=}PO0@rypLb_misWEMh8<bOtmD2&KM>)lWgMHc4lN84a=w!DiLrH47Rwa1cSF0SqIJ|H~i?@HIoI4Kdb?F;vz>z#4~FLMkS?CA@c8cr{^S6)b3?~S3O_C%Xt&i7G-q4S+t?@E_5OqiG9A&4qQ4qV2TuBx*-Qq<VJd2)V{l9hRF>d!12>@Rc;g@Z<fayhJxI)!r8#_mf$o?Kv(w^Su7?*1|#7YQS378$2qKlEH_Sx05>xlE|*bexd<!nnyhPV)R+4eO(J}5M;Q>E1{~Tbr%7rT62*6Dh}oirR8AYQtI(lwb_L8TwR!KEmwq^>H<wVObR%`>*OTMTITF5=E-;x=NE7@hvEZN{x05n`Zh3jMLRU=jzN*F!x?ud~t!Fi4;S!z+RdqC1#Cu%=Ih(3^;k^N>udfw^pc*G-oe8I78kp`T4)usy1<&W5iGry?LKrrR>jTvnccHDmmU>$SWiyy1`5I&$lk*(|VGeKC#G|I_8rvQnjQpNQD{P%+M|oP(-ANibF%#D6Ouabx2f8qtf9IB#N9u)9QWK18NJ=@(?ET_Ky!OVedPl%myl=BFx#_ypC+j%zlo*i_*>WpUOC_Jey~NlJ+ZTDq+m?i`EYK?C5>6!aE15_ttAvechz4%3`U{r`;Po16?v&nY0FF_+m3)$^zM-kM9XRFO-bTAl)l~HfpG)orc7w#lt_yoR&$B_Pf`GY45Nbu$p;;n})2TL-FmxQbP=3|IcE**odahM`8ONRMXUnEQWU2U*)qEgUo#@1G$?7Mn127C5gxIdyn40D!-BKScwuZsIAC!?_TAr*PJB)lh&}1mDa59{Yad6M@T&U!I9;Dq=Tx=+CX|@_5UsH(HgP9TGGzN_fDR%v6eisXJWRDj2ly?yQd%w{Ghx4u&n4Gk-MM+LfxN_z-{wzDP0+9^08Qy<p3&-Ty8_An>F^FPY=-Q@y<EO0Yddm%H2yOil)dn!)WSqwIX7+l5u!N}{;zrz$V_k0V5SK*swf^~u3am^7x1QkaEB9D|9fgCDf=_76>M$9`r*l(&WG&D`<gr}l5t`Pm=@s<rXo}M`CVi=@b}=BqP66^hNpEhuw)-8dj@Dl})~<Tuf5#;UbRl1SQ<{N7be=obE%PuV)MlF@Td$9m?Ne~wUHea>v3UZB4*NMIq!_A}I(8j~P$Obhxon`%K@i$F&)dmo%%b<mpXA`yw=}JC52wWb6JJT;dK@;xjj3lkp%#>fvk@EYxJDeo_lQoKT~eahEXBTKR`rNu-qNhvfNYT01fi0V+Xk0yr9zk(w97PeA$tVe@F;NsPzswY?t;qjgHsO<PxShdZE;-^6@T{vY=G4VSdF|(l0{-N91rb-MOMJX22~%%)`kn3i={p{lOr2K19kE8hKd%I2b5wmdfq)4_yF5r8b|bsmkdGV*w_q*63(j}aZ%jN=hSlG@@+O!C_U7Lz<>WH@Y$i_Krc=UpJ9q%DJt+J9sn>7B%K_=&byhOZI&)B4gp6$U=u%aE{=ral~bF$6qn+ZSSELM2&WB#iveOd7R;CR0BmvDJ3G#B<K{}z#b+W*x)^C7(0+MPQo2YKR_4kR^Bx_XumpYnM6PV2pA%&gg+W04^IuEV8uOk$n;-**X$T#f(*#5GWvJ4H5h7A#Dvoc7IqaF;u<uC@H*x<ihc;mQ2A#?bt}U{2GH3A;K8C+t)|tby-=_{WgF7!PNzO3-t6I?l#h1e_TK<7PBrS(UAZKvE?I5yEg3hSYAa(yk8fm|=|KX+HWFD96%MP+uD-K2ZHBS{$D!y7>Ndk+QUjV!fRbVh+NF(h-V$hV5l~7RyB5vE=+&jpFwf?;;-YzE1+U47o?q~zFe$r+<WKUz~z%4i;QH3DNGYKTFPm~ky`juI@*X_gmmW@=LsIjYtD_0xmjQ40b*e9JL&ubp020=ugb5efA@2NweT%+&^urxLL?}O@=iDeyLGn*u^#NZ|eY{|W|G16yA@q(*&mDzO*guM$WyiS0`4SLM_yCFh~$9$=VPjc*%D!LNzs|iOZ`{8z}$Q)+U)a(zgM+}ESEV={C(c2A-rngCx%&^&MaSI3ZzwPh?YJ7h)nv%PMkpSr5pdktO&au;`C}h>|-oF;`TASm39*RCg^$bWe0M?c6W3C4$|FyeBAeS2)G;5l9gFQQl4J&0XQWCsgL~Zxkyf-kgd{jP)8<iH|Lkpgw<G4^efwtGRb(TIkV+}ZxG2R7WA=V8+Nf5ht5;V{n?p$WlWpv}^iKTGu!odP|XY$eo+Yew3b*rNU_z!~{im718L0AnSM+Xg3z+ujsCi)<D=jl*F(=g*LJp>Nef|I_zDaTWY0a!B}*cgfNOCISdB1GN38ePr_RXn$+X|<8nb5uJSk~jmCG~a*bMX?8*OVWvp_VrC|cqUCor+j~E<_4o;rGa@>Go#&zi>Pn}L(`+7mjE>}RD;;!0M#G|EdGa#B^jG)lGL(#kcAFFXKQLVwsP$Gm2D_vD40mDj51ZNzJR2a9k)4kkNoBO@(y~bQeKuBG>`^e@1=JLxrVbqJ8!;IR9bX~x$+#+j;9En{LIf?ucSwk6uQ4dVW{%E)Y46&*H~sUD5YMv^v-g=B_(h$?W;x<PS%<|o##caS#fHO@OrOzdp+y*y#J@xW4vjnN3t+3Y;#%C?eU)5PA|wL%~z#RUq?=mhwINSUePmw{yrx}o76*PWFc>t@bzyH={;}ag(e3VPr=kt^5i^trgw=du$-=dBUzBdM5xq8XCnj|rR-}e-P%gu!H|Vl_QfL%LV%lmnsu*mczfrzXOpnBU<%%y8*lO9G_>$`oLcW+6>Wz$nqR2xUpscMN@x!;IEl{N1M)?4$vJB+U?(%F(SLO<b<w1ZyHE+*lCB&>UM%nAF`7Gg3uz*{BO(s6OSOY8Cs~HKjt&f+10BAs(2vSgiRmaBZ_T%fcXAM99lwZZETSw9>3+?^f=kT<03^kluXZZOVqz5!`K>6AmZCc~Yt5lw;DEB>s5czk98Obva%L5kuTGmWH<5K|wJ>=y&(k<L^{H4n=sHvcx$bNIhGS{0W9R^v_z|o#6a{5nL@4_q?&MU6*5z1%o!Y1Q10rlesf*BhY41R4Lxi;Ek@4;pa-`u#B9X=R6bNht`b$(I5CxTnm9)rG%Mw<KAhC!pmx@~yJR<IpVHx#?j4zv$0e|yH`GhUc{Oy9Mq$@B0t{TfC>+)fFG1_X%)}E{@T8Ke0smwVE^!Bb4z4UMvl~=7}rx;<@Lbqo~$9F+;j2EM1bjHWx!M-X`MOVSqRFhg(v%0is%XZbIuEE%ZNUQn)i{p4B@8P2r=zf^`-KkqMrw&b-h%De}4aBISw`lT49ZA(+VeaaUGb`L~hy&MhAH)B@K7#872iiD~nh?iwIf4u4+u#UUiibn+1=f?c|M$vKwiXTOf;vrIE53~MDo7BmW`PB+DD-2b4XR)PPKwCXMW#V8XtkrAbM<LRY!C0ODvZs#8~?36${uG^W+4RGdUkW)dWv+QAKSO66+$t5;{($u^)#Ol_^6(Q+`6&PvI?dnf<Zl-|H}U}1o`iw;pqj(>HaL(g_b1&BWgjy#(kX_l3r&lie>@{dDf2Lb+!Gp$T_;#AI6piM%g&Jx~Ti^B5e2DDUsv{r%<qf?+(B|R9>xmJwwR0gk;d~^HpM#wE&W2o@@`_dM7*>nYB;Geu=TrL14(Ix$19QJQPIDP7?&GLq}VJa1yF)ChZ{vjrsSbN`EmTSqC4XtZ!OrO1(qMV2d;n5N$ArpusGcA`ahzB0m~#vbP?N_&PQxyQ`p3-iY%>Zy?NkKDQAIxiJiGFyQs9J>l$!9=`#tv^SclTW?WIgi%vVC=}gV8DH>F(qT&-R?jOUombeUCONuUg0l#umXm1UwZ5LnD0d?j?2fC=v8|{Q$jsM_BHKn_1a8WzMfs8{QE0~;Bw%n4dvwZDQ>xg7Tnx1i{G0S;@*ditWID!_?<t~q&AaGadmS3;Ean_Bi7}OgM23JQ`Lt9p43)u<9Vaf2zFqCfZbF_jf_WJ~5NjeTrwf)l+H~bxkctTZH#b4&6o7@b%esLZ%9M^(!6g`JPr;zYo5!s|1qE%Ns^H_EXPF71lS_z?l!ZSE-igp34YU<;cTBgaF7gH%RST3g6AnxK&b*MLgerZcX+0&pnKDYs&$9e0I<sF!S#yj8)Q&5tk74vB{(U;a+M97HV3&uD#~$TU`XS$za{oSQMd97I65TKSOLa~TuENM}QcL=m#vOI1<*sr!i-v$)gUMf<lsO~@JBq**qQ}*kzWN&A1n}p<B)A^HTrq>=qW{7P_NT!=^#jRlE7m2p+?)rE$w9TZ8cEeoyG<H4Aev3@xq?dVC(fabbHt&<yLjQsR=aJ}7M}sEu@cFDBNG30w~4VA@Bb*K&qDmiP@Qm5WhqSh#i;>eOfop@&+YceTo?%*bN7{5$_p?nchMmJ_c+gze34q2@oi#b5Q@K0Fn+2YOz>5i5vwhC#J7$|J}W7<f9AHKoCdUWNP@y{=cZaScIb<?d^#-m?3jvD`*DqDXvCyHyc*=ekZvh;{fdg2Sl9&%0cPW*i@%kKyF$cr^HD-5lf`B)x~hH?a%PYTb<6vX_i9?^zbFD682}?si&B7egOb-o4!Dm^Y+6*qZ-Gjnh<P=pH?fd?M4fByQ1pn(Kg8KwqJE|>%;78T6U5G6H#l4=_=kIs?#<P72k+*Jmq!hsCud>nl+qz$R^oUGbYVc2Aa<%)ThwUBi+j%4;b%HW5-3^4iy_^@I$U7_Y>_I_q=tbnagH5Qh&#?M-xg|8ZA0E8x?AEyEF3#ED1u@e94QG}UsTj;F!q%Ar0zMx@R=MHVS{r+8;k|jm0Ts}m8~!Z@XpYtwLo?AH8C^p7?^elB67rvf6YO`!S|F8B1+bdsF*#}AJ8tq8A1Zv<|aOu5l(73dO48;&CO;vf+d4AVTx>Jcpsc@(JC;5P&iC`U{eOm^Kb<oh1G$aBsIfp#oYJL^ga?lpRu|4ElAM7uUsRizFQ~S6wuv<)M5i?oC`$Fq)k>2pIjd{naB(+$LT`SoZI-2Z+xK-XgXxNuV53O_fiZH;%9ARXOXg4%uXA-i<MLj(m?#OZa@<42zjRg8rI2*XNUMD;{U9{#h2Es{|TdB$(utMK&sCfR<ilSb6b^yr#{OV(*meKLqd|sYT?o4Mr$<cVAdZtXzXO<;lWI6j?_vwe9x(4(Fp`INzOx6d7j1FMDt8B*3W}jY#Rc^e|NUh(6Sf>MF1y$0UI)*gs`=}P&GpoT@Z;r{~`kZ7@8B4_h3@Pr)T-=;}bdKe<}Ep8(2ynF-n7IEqbUfnLa=X_h3Z4lA?sdl>P9HPn6jv1Y=a2qYqtq71$z5%**<Aumy9<L_}>0Iap`p9ig*r7{1Az{7E-=lmaZvA*q}z0;N?D#E@(AvGt_vsWW9qGJz&yQ;XH64_>fpCA$jRFVvP!1|)0&>7wjmuFADCme_oR3yShxM5Vx5X-M+H2DPAM^r_n7(<4xUFDk%GCAbewmf<PANe=0EktFL_1Ztk`uk6zPB?gpT|8}LmWpRoO#*3w(|4i^l`R~%oQNnqAY!@z<WcYc`)NK~Y3g;yi8)`y7#J0%!)9gBkm!y+AD%ssw@9^3o{C*FV7#HSz97eRCVlH85R`ZsF4>-<g89|Yuu;W!5fW@h4pN-_wk`{7KsH6`rz!vGQ#;MQ67uZ%c0FypZvImWrip~o%#e+w{Odz13E0?k=F^pK{9jKxCkC8#-x;Q~d0Sy^-{jYZDnWp?TkYJQq0w~jfyzm<4)9@B*4)}}%d3c451*;%fA`;&Fus|`dV5bQvW#ST91}61M*Xj|fl5s|lPPI+*#6;dP6G-QpJCh6pPWrT_aot7<G^+)s<WTbaX388`h~A15@=Z7@uRF-V!UcmHUP&7Kl!9nm6y+46%s=ud!L%kN(cWbbB4opWhJa!F$htA8?E@eZK%AS*{t?Y9(d9<Z{s2XaHDSbNwZ`DDCJ$Tt<8KbXTWm*Blyu#2>^j7;jT6^lZ-eu<jMPXXFNA2N0w_RsoCRd>&fI)0r(LC^0v>yu8#;yUuYZ(GlW9fH=XB8<TGn4A7?{n0z%E;3Y88-hXcXuNBb7subU0YIkC^YR2ZD(h$mLETL=Z5?=!58Cw$#tEtRR4E0qbRQIdL$0L8zc>lsX0oikwzN{}g}on^cN1l~SEDjBA`lU~WqLAV{E$5P+)@bmMSjtrqtp8~Azl;vsOFjC_-&5raHsE^)kw9%(6)igRQrn$iW5ADI0C-^!$9Q&94Y@4vz(#5K8*<WtG-3`#CWck*Ir2kLEV{EPVmIO2+_xWdlvr6|Vssu_SX3`P3mmxJ7n!i550Pz!_v4^)G4wHLADc#nq$F;4>b7R}t3sZe{lu96neKM~nXt!xwy<qEL~IlQv=!9azC{2K^3Q4n*`)j9wtL6DlV>YzEX^e>-Ag1SE6ogy$7eBLFFLTsO=Y7*)WV19xG*P3=i3DT1nD&)O<NTXwVEN6Z`pCdY^Qx#b(3xv>nEfh>N|FnV;w+?QCkQf9_***G?^%8P@b`SaBWLyHP|K2AK-$>Od+zjNJa<a?f%Ce~3tUhFOE}jC*oz59C=TVC1KK^y0L8>pZf;`{ZY=an*1)flRnyA<>2d;?d&p=uCK#GP>*heH_f!mRmw@*SLgH_1)WQAp{oK4`@vCeg8DLppG&c`Cb*Sh6st}4~(%9G%CeV?jfGsAEkBOZTl2%ScmbuXPz-TyuWvtItLI}(8)sZr~rk7Qr2MOe^ILgmyw%Iu_^Nq$3s=-#ZiEC%NoZ){mWsYfb;r#jw*0I^OW_c1~`n#AcK$~YS&Lu+bj>Y^a#1JG@Trv`;;8r>h$$$sdMvyJ8#c5zoMa_Hb_^AUUx2&5I8Jn?x&N=_&qQFC?CpH+RBXLGxADnntPiwM>=PjZ$zuvpgQ5E}bSk*W<V;u3-y444uw(+2YK-EBINPB#P|{|lny*eRS?UVb`~OlWQayoIKd)c&Y&xy6ta5c3bGKnS9!4vjX!q+dau4WWVn@NpQP`}D0~YETwST$q0poUfy)l>?Po*|Y4y!x}XoIKO0D!;RVPXk%wSdVcn%fs=ePJaASf2V#%@S~MlZ)Qd^AVqwJTs&@-5L`cl?+m;f*EzmDy)icb9@)Wu|p7vD%D(LJ-uJv@_2dqkd;9xGiI2cSs>zwtQwIB)tbw3EdZ)T7jhLMOWa~c5oF&Ro$hYE2Ju+(^jPbrF#4N@<L{kan_TH@P-tXfz*)F8B+OjwBst%PDblA-m6F<0#W--#+_k;S#3HCDBRL(yv?dr*Iz8{k5|9uLCUju{Ss;DTxoZV*C-XZ3wO!e>r&RS~<clbFVpLBfj|ZYtK`EoQkY{RZ8YZ<TBY$DXV@@0*^5=~cyIr3LT8kq((0M;j^io1M@(MD#SkJcOA5{7$&h)qGHlL%Fgu8x(J-UM|A$<-C2%_Q75X%ce0ttsdR_I&L1Ub}3F&^0*B=Ij{gmMF^7H=)W%DX~&LJui$dyWVzAYdaBZpgDkVP<q_O~g=++4_i9`D6x@sXZ~z>f?EICrCMu%Ic(_QImfvL4cC`;2Z%hA%2qr`A(@+SQjQ*nDh;jT{iyytr^VQg5kH8pfSjiZ0`JT+L@^HXzc!MZx7YJ30mHU29F3#&uClU4l3lj*uI1ul**Lo!@D6AP(fP+ukHBW(DA+pthElyP63bd0phR9aOJ1$IDszf_iWC<IQl~vJCpQVn)F(@0zuc}!a4-an3cAQG7Sj_~I4<I~O&E>*Xv8W^<SvT8CQh7a@OTt=oowIvFmZa%J@UPD-spbUvN#zb?cEkl_E`k+}3G0EMy|-OmtH)0LqLtxfLu`Kt*5WKl+$`QrUP0Z=IP}v-!$wl6)K|MK><6*?GDLw*0&C;R#`!34GJ_;0bHD#5D9yP93?jtK95KS$g>Zk~NjVnG<dd+BwlaUvxAq(DoU3}MSutd=3<NTX68@NYxL;>$auuSvssLz4)e2Efp6H1ndlp3)B;7jz*BN&oH)z^?6U~>R9@Bb}NUoQXyKrZn3xlQxYdYd+&x}sZ%~p^}15tu&T0n-xY9fb&x3IhBC~YZ!cHPV{s@!YbzWiJNH;(FVVBO%U6T@PZE0Ch07F_QcyTuVzEn0+HG%jKpS7uKG0%iDr>FhjdMvg%-BlQ=sa3-$ljjkPHtKHg^k;PytwAZ6Ob`OTom>dO(Yznf3G8#q9lOb{bgRtm%nUte(O@J(jhJdzd`N7`M2(c?~Dre1s(ljz|<<1w<zz7ogXD(rC{e_(RK6}r?2fUdbnoKVBh)bjyEv`;-%^!!x?;%Hh(+L6KsC0&T%ps)a8WK9|R%0<GetYA=cQm+agm%HDA$u9Nlp+BD6&G3V>WTvCr~PK-y`Q)AnUTr&3mxJOG~@;I?J~7MAfp-xyGL{&DBG~f*Fz@A5cjArhlY+EIijbk_avlIF!tE+H*ewjF-hASqCmktWEoBoCL>j5)8$WX4b>C#4<)q<bK%TTA!S>Qshm`u=9wR06^)>H@G7_jf7)4#6Ls(uD70y~k;|Eq@!9Or1D)|yj~{9G@`CdLL<@=$Pdm*;J{VQvut7vG%Lwv8V+H_0R`|hzX^OyN1kh&+l)B|tBgj_44`kCL3YTBE%n$&5OyYRD2yl(Oiy(A%n_P3#Ih57-%`e=t^fP>=BSEKzKr*Iu4EEMF5`We7C$Vr(BNnh}gkX}9d_uoGJKYBmqhMfPgTRp~Al?E&^rlC=>&uc$sSuiw&z25P4)Yiy*goGv3*tBLhm^B^Fs_Y-b5blLGU=9KXpqk;erZ}gHu-P}5<TnnQSEq%snYI_kgTX}^Vt93%Nw<<S5Mos4v*seuQGss@h+^Ig_F*$UX^?D9qzJR;TImNq@`=*wNvF)-j2vC(4Qg51NHV$+FwbHFyGXuaI?V=XTKAg78$CCd-rv`8P&1tByH2$oZe(%sB*|hU8?KeaA<PMutEe*3+yzU0aps{mKNcp<uOZ@`1(-s{YQT1ReM3%<3wS6Q(@3;2o_P2qoUk;c$pA!Fl=i=V+VAO)?k!U3dkD;Y(XMJ4J}+48i>7Kj#8^-%Asz~jNLAU;6z^tH@$3$51qkXl*HCE`8n;e;R5MMlxl)UmG>F~WRFSay@Ov;u7e}F6wXIPE{SzP)r79!LRKlk?7$ApY8cn$Z!KoaVke8OJ3iOOyvb%UFR4y`X=(y<mvh*9RDC879Xr)@=X!*>2~tds=_p#*p>FI~#R=ka)MOiIAi~|RmHrk}rGIaCIMh5^+r#6zn%zB#UDy^(aIdm#6!{1VHtvjUz(aRaW`4chU?)PDJ0pHN_S}Amf&LaFm0tjWUT#CvWV%Utxm(WF;~s!bnDQpq!(|SYvW7J)S*U&e0IM8XT29P=(Er!^{eMba!EnXkJh<c=rIDtSswBj0{v6r~@Zr9GBCd%O86x(={^5RvoCx>$FvAV=1Z&Ls?qYDwr)4<Gf|H4%TLENU$NCjaxi(b=VQO%WHOU8qVY6ZvVmeFc*gx!2wuw*QC&kz}jI)#G@JUnyi7&`8V9giG#;#_|aR_dNSfS2g3H_y(eHF!Sgc($6)&j+5##NkT`Z0(fHGb-k3hw<FK2sv1^Y;yik`_}syIe}lpm!ktYA83bdvDWZ=QxegfG8L-WGTUj%VDZjGwN^{yvL;>(M^=^9#}yrj~gp&{N#&>a<LdL6h5XFE4}z*mB3f$*~9~o)!i4XTCCwhBO5(@l7{k@O*2&4^}LH|_pqUa2@BIt&Ir{&oUtWKn%$^N3)r%9hsn(VNn`Y)gA?S1Z9^@5NW2bFcWb=gZV582p-BP{PZ?-2>3I0-u8P4ihu(=*c9@55nRv$w`dI}q8SpVY)c^7(`L0?=O_YfGIQ?L%o~y}MaKx+Mk^bVq!JVRpuoCHRr)#2U<g%6jr6}z1u*sjou!uIP#kFWz904qNkn4=qWgz#$+8DV?&h?h23!92f%^IAT!Inukebc8Oxo4JI130eUYK&S0ZN2P4KZ%jAi~$O0H)F7MfGcOJWZpS9A-Ln7G1{;#D$g~rt^ecF1qX(u)(}7VMTEa(A!O1Ag=V}v>b}FD^4p}%6g5imn)#rsf*4xv*nzG4dVH@pue6Nj3<_KDJuA}YalUmzHBG_cG#q?WY&7<iNOtxc!ihI^-!WIV;K*<x7W~Djw(%z&>UT}@NddHil}QVYMtxu{hr?V1>b5)UP^URf0s^aP>n%_?t)8H=J-VIkH@DGAu&x2o#A5tH^%C}fwsjQ@FJB%SP7Rw)#-~=+zt;v%;exOy-DU_>Z2X5uSu$`0+pUbP!laYRYxX6u%Nd$$SOT4vr39kFXp2desd;cxS-krzwn<#g2`1xQX2$HhQYi7RW4;`+4+0J~L=7l?PnC!h?~^mLfP;S1{^oM9rI;3+a`3tVzwD=pGKl#tbA?~g4Q_*Imz+?!n5|Y~29=7Dv{!4mRs(7D)3H7>D9*L&Mq95jhiQTcY%?yq{{HZZC-N0~y3rsaF3t~FG^|>`BJ0?#h3!!+>w5`A|5|lHO7r~A!d|g<@R?P)flC3@PdkHhKA?{ANs;iiKWjB5vF^#VDUlEJf;b*g@2BO-*MWULBj$|1iG{jV+(2X`&lLWDg@f=O0zfbEKX^9JDy>NKNJw<lq9;Eik^#gUtGKh@X2LgCo-06V^0U)x?A9J+m2ZhKnSmpObj&foyX5!}q;ELci(YY~a=V2LS%#Z$n1EL`k4(22DktLRS}MhATVeXslVJRB5L$RDCpbebWbGVeAVB~-K>MFKxu}Em-VKGrt=-c4c|)tA`~s(z9SE|@CpKs36KDl2CVK;NtMGw>#He}5qiS8jfHbln;9ZVPq2ZhHoxJSU;NW&BFn3JuO?-$$K{aRPgk@}*8-<oe&gcgFU2W2lRroT5zOs!_8o->W<5yG*B_LcLU^=|6K|<U)Kk}JZduZct!)JRqFHFsU5E_apAiMh7)$(D4VY(PhjsfKrl{1USuFy<i^y$11uN7E;Y2YBbGa=+kG6=KNbTB4K|7^Z+ckw;c=sg(Rfy?7(>A~95OI-3ni;|FTn6uF&bY~29*`E_|8y@8Fct@`BZhK2`_qtSogN+wwX3OE#anLQZU5zjjR5%ges}*ouSC5~oAqJ?k-GN8}JsAwP5)<dQu70BS_a>TnB+d285gdt%^E}|$yCdr=Yv_O7?-9PO{F*!^^D$4xG1G3*!F7Kxr6&@74VkH%Rwvu!GL~hMr@!ebJb5BPY4yooC;uBu!maNIQnocIpy`&^3HFg2-o2R|{(VtUB2+Vve^AsMxlps6fsv>X(R2(dbR&T|y8;TSdakNm6$?Vp#NMc*QpD;%Wcd}3Tw>}tJu6?M)QWv07Gf^M(oRj=lIrJodncF!`aYEBYcMmD=5LH!CTiRhO?aSWM<GK`Ik#!}9)-sBzIEe!25F2fH>EyK_<(f16}@(tR~j$>@081ql5PGN%by9sG(i2B=5#!uZ%vzy)NTTkeMjNS{J;RH7g=Ywu_Q&O5>Q_3tp&kBTjXp$$hiE5%Y7P(+@J<_LGpUwu8_v{3Lj?iiyz)MlUbTW1+`Em^|FFqsBszSS6j$-em^RtOIYAl6Q}`l$ST+osJ=~eUKqJqC};x}^NF)EaVnX<p2!#pjKHM>W4`Z1Ip4wHA&URl$RJL7r8jSqynB~Dr?xYuiwhil!aTv2A?%(Z7lJ$if0r{~@2*sxGzLkh)(f%C=7b=!%Am(?vXQDLa$X8$drv4ZLArc`2CN2m1cQsej9X5{AITrLFX$JI<|4KbFA>W~cg8w{?}}C&h4?aa>4T}ix^M1CAPEnJW~-P6)pd3x{tM6(igE;@>S3Qy{kiEbfb_7q4y%+}%iyo6L}jyuM=E@(IcmJR2cJ&OP)6g-tFnvlXL@|1iDnWHr;@UX6WPozgiwWIUa%3>dJ3EYD3w2?V=GTtddjTpaHxe=b7$nJh^;vk(|X@G!0xQh2OUwG!F+vzwet5Wt0<AzXNis4Kj6*4Ir|I>BM2euq)neM-h3G)RtEME(nsVmwRC0lrtGyp(?(WjNCEoYS3^V^atk_?p-q0rpTqk*fW*~WxMv#jzC>DBGkBQ^h}SCM1-KNk+;-0Tkm#&EA(a7{nEi1Uu_ZWj^5G4EuO|tkhd#;;VQBCp2C%mmUj8>&zJ=)Xy<J+r?u7q2j0zJ@DSQ_)O%KjZwtyw$0%YQ*x6W;)jo~U5q-Qu5qM+I-c`LXH7CmZrmOX(RK<dO*oyPuyZP!Wp3@?GO&Ua_UB7nt8NRMDgq0o$=+3Z&$dWkVxE20fqgV?h$U@Y6~=N(m~f+XCY)0T5oM*CZ*OLja*J-36K#K4>c)Vu$;_TwpQW6kA2|DTRTpDBq|v%!SKIW(9^2G4*YDrT3^M`gJL769$2jFMuU2ekLxbysXB$z!gDVIY8^u*+8b!s)WI%8ChPWMCs9utStCyyuvWoV9!;tZXwzSluOdp}mas2!}NXCXiGOJzPa<Nj}lu4(4tQ2Xl?|`Z${3I0Jqvz6*r*LCj=xMHT8n19k-?w;`ZW;7Y~9*=e56#v$Zl=fhd}%kMoLtV*i{>_6l}$>4%CDsNJU248%A9m&1ZP)V5xy`lyhHW*FJMdn@msr5}A>V0DdKGdMiJ@fgw)+IppW&_MSPxsfF55a9HNS7f(^F}wwDZ}cN@|+<PF@TWxnY_$P?2|4^yaZ;<h!kl_=V^P5@mj#Yg&tEYWMLgJL<z13V6Xs-VDa^yEV=*lSb&5?;s-%gI`_QYFM9}Fbtx3N`*C0eQ6u4ns0e9nK>1Vaa2c8G(w7ahJDT9YjV>YhmyR#DL4d{oHpwIrGnf&(Y*C&}4HyHX9M8t14wqh_P>2Y-cf{bDsjta~6M}!BlPSaj5T%*hX`dP<6Zbp!XPUUa9ZhX<3t|$46unF-bx<*!o$d<TzErZoUwZuammo_6N!n6T7CBXvDjd8pWXft&L*q*>iT#4x{ZD<?4H*%Kkk!Sg(m~qNP$dA`;RP|%lNi$m|4NW{ZaYKF%Siw=R1QC42f)ljzT~Ih29`oC5+>`(#jFr&bFH*8f*Dae4CsCBo5jyfH^iN87Enhb9lwrjx`(XsvnQ!)Mk^s6U6l<7x%$o6^=HS&6XY@sVTswjz8iJ<r*WWZWm=KjHfuB?Bt#F6c`4rHlQMI*Q7Y)8w9CbI2s6`jM~MLq%IV(D(*Si6K~?X)gzt_ZTigr+vtS0;TLmlE4qHis=M|zb7*s$=HBNpUoRZh7fhYWhM-LbIBTx{9g-i$D2|q@DBU2NXL<)t8R=-6EtsPJage6SffFVct7nsq;PU#W}2N?BTV=k;T3ZoX#2ad&wYy312J?5%$xHjrKoy$;<!Zk=djw5$u^~DvoM)zZ8wvj=<jqvSKf@`O+vhqQ9f))6s0cnAgw$c574w^YMU+vkB>d-S9*_+kJjnocuD<s%ZPXy&R*5gL*74;oAGTCt82T;}zLKm(?ntH*2oEt6t1hA(>GG#_cr1-7?HYzW$hyeuo=_H}ApTg5GgFeRt!A1X*8W-3_x)M+WM<Pn&(prnP(}QL-oa_R352aV3w?>DACPRVj6kH#|I4tVHZvDQ5WyKa^0EBD*@*YXF!1@{)dwt!y>gzayTpO7D2o~s?{X$HhN=tL&X+%7~W&G`rR~zkom>ZhDfA`+q{OQYdV$e$*b)M)oYdbfS+9Nh^MmslQ$B_+xPlo;3&sm1$xYwXw992q@y(tlVuio>SueX^tJ8`|W6B4Z^UjiNdF1}3&FLld>-b%wrK=U~FPTNGUmSZ&h?)dTkTkZ6s@fplyHwUyEG;i#3Fh9_O>HD0ef~3QJdIbrz4G~AsHqc7QHFB&2TP^`lWvX~@@DPu&*tmX%z1=|RaOGj^^;qOn-#Do$AFA3voRieqpMUN6+5+4vDJy-B#ML5L^L<UWeDm+VHY`P~jz56r_>`Car^r{%WhGpdmg&_eXj-Q*30^ZFFL0>nm^3&N*sAAbkj{rfbMWS!TB#Q1DGg_XsXCNy{+bRnE5~aPS&B_fk??4amzzw|P2zmXBtU6|BGb+2o+|UV**8gVo@RiOcJ?vI2**&R9;H&Gg9fac_7qMTKD@3V#bR#_9HuP>nKa~mg^|}7M^&SAt&r%Ew2n-JBi+d|Xh}6s|Cj?my4>nBa!+H3hZD_~FQc5x1&&3aknH8N`V&aVBQn%ri<QA7kmR-a#vhl3g^3iW&Xkz}4s`Xk(d(&-NL?)Vuo2GOB5!o3EFmP(&?^bZ!$$th&8{~jqVw{(E1?YvA8aAT3d3kwu_evWd2Hx%JBp(0iC_v`S_*?%2f!$NAhon3OhPLMga6KV&U}TU!g%-1OUC^xjnJe?bBe*PK|I(SAi^%G@(6mjvLd4*un^u!m+&J>^34#0JM(qJC7`9L56cjh5>Hb988@;52*S&^IVP%4Hw9KvxQN0w$;|>OZrlv27k<HDk0Qy<7x`vM(*;Uvg!7GKzN;tkYH9$D2X-EDJV#Qg?%BZOiyhDvMMJ?(+>2O0t$UERl6cgEJ1d#e&`KCi8zXFioh``D+SNk=b-1T|3bNNS(BC)I-q>LedyL$M;1F5^{SW#w>2^hpAZ+YBPbFV#N&(PU+<<sA?O4F@e^<WzXBJv3Op7rf;evc?0~hMbMRBnh;1}9|P(gv6y;!rKW|V$={`EpPy{@yY9zJ<uL_LF=Mi5Msv2xZ2X8NHn4pcxjQZcC?#OEfU;mOh99>uyqS9a8ZF|hk9is}Vqy(#8&(#xvIv%vsQOn>K_bw&q#OMi~XcORpOZ^a;}yB2k;w}yUQ_Q-ru-Yo34f{RI#p}kXySi2XAQxU#e1<K}d6Vi4WGzhS^HaBM^A&Ms_Es|34_0&UUt=fll)!u6#!tne>M_yg`SLkFQvH!gk`{##J<oywBueVY{j7Ugj2bO~m>>&lha%I7d(rC)s^o7UgYe*Z1Y1$g%sa_Jwxk~4x5mp-Jqq)n61jI?s1DMPvT5$7OU<;BvqDqi^WbKB$X8WXEYA>zbu_5bV&FlpInAG|^(e+NY9xDmIa^1L2g7I)B5G0GT`4)f`-m0iL6O>9YFF&2F@XPitT_L;Y(Z^9I<SE@7Uv7@tSC&<rKfmGN03nG2-0;H}ID^zHCg*{rD02hX+5a9D%z#Ty96btb)ztCiPbXQGxFBZU!s;mfYnkQqdjLKHqoU3QG!IX*odeYyIuzZboWmCzyou70mC+~vln_1!j)HTne~k<DHq5<I4FXoh<?bmMRnIJ!!aF&KVlJ5^XjPi{M1RN{%W*|#{h#*<ifhL>0{7KOKgP4QZ%Zv7c}f`Q1Z<QJcB%A@_3d@KD_zjZvA#mpm)>#d+Z#ThAaX<e(aN3(;Ze~pXON|N0A4I4SU>5xJp}M}dP$w75MF=ik*K+_g4+SD41B22p*M9ZIqy<}9f3z&JS`2;jTCKaJ#igOlQpAc2mWMBAv_|wMTdxWxh{}Wr6y!pdT!9_+~tCZp2A8GB``(8V|)!|h}%dqbpaetJ)p<8HOvUJeVJC1klys#+bW|~x}PIf*y0(oal1}wqZWJrIop`c65)>bn(1x=?9I=k`n0-s0j#kKn{6hh<4h0GHy}#jCP~?@|IxM0tyaRlu{I)gctoQbjO4q93?!zm{HVc8=}cWb_cDM8OG#uHTEiwtU_o=;JP<d$Of+Aw+u+_TiCf<ha6vBT(X-4#6Y=SU61b4tGQCyXcAOmHN<GT6_AWLA2N4BJ1A&#gZw*^7>anP+X~c20q<r<kLjN#<TWVHin%25l29+IGWFy4@0-=W0QjK~PhKiF?$1)QO8{=ui0qTD#LmH5)bL!8!kgUd_+&MPkIXIW^jF445=?J0>#?PdbMI-OGZJ{cSu|~^4fjZRH=^W6cKvs~F04|i*WOugzNOLiirpK@gKg}6b<A%{?1wlbf(aOdbcc9M2gSEM`(8V@#&N)eP6jPL$St}4s))s_(3W{X>WCUwT=^z0e$7^y9XTdATH5j7eTokU?|Iu(cNLCoHMR9c3dCz2+46*~Urb!|Lv)FH`)9p#n*Rh_F#T0WmKpU)%?S837%qEX-A#(!`V_POjt6^+?Hz`uRI_D!$R?E73DIp*V34&?^dYK4qh8UZO<Srmpx6$=%K`3Y%y_S&-94K>bz8i=wEeFJ3OlK8nF}&%`ntw71o%~ppDyn%wxbPIHtYpAD8FuuNq|oE#NSx?!K``ls^znt1Lk8PpjKmI<Hf3}JJxd8;)sr)FT8W1B&W|V5Zp1;L&;{y}P;Xh{Qe=@atPIC5_4<`P5WD9(+M!x1{=0}^3$WN@vI!qsXz^hr_T&vPUzEX}=97HL(GN4qD3sBmvw^)uPN=sW#Tc{%B;2NoOeGyxQHx>~C{LKOSZxMJ^q<t#N6457bu+}?(=?UTY@SQ0@`aImL_{R5r@qlvSfX<VVTEvWrdXL)nAlMsrK5`O#L_if{-HpD2B_Z9ssX?^HmNen-#;&hS_xvAlY0@4QK%&|LWR+}t3x58F}^ZvXGIV6-w`z2l4_lkiB=AMGu5wAJ`Oe}pF=7ZYs8eLq;YFPmBp}j@*P!1LYLjbxDH(OBc&|d^gXcKv4T%oIIW2~SY}6|r-6s7DEP3v9HcLCi+=U{2aQ)`l4lgq2St&~r_CQ+hz8P?BFjU5dme0R9fB(~seE99Zjz>^A2d<e5Md`hrkf|hcgVJ#5FlIB@RPS=?dBWeTs#vhA2wtYuJbASkjopLf~T_u5#m&PI8-_po!q4CWr?HMxq0&HMUv&@OZu1G0W9kMkT5K0dCS*4Sgu!g(VOwmM>vASq+g-;q&3mIgAgg@FE6KA)u0CsFn4m>S?R$7<H<PC){Gyz`*z)A8=u)c@E+DHO4kh+O`zHneEWTh9d<0T0q*6y6{<flpr<1yP4Z<7W8QWA1EC6<UD%m6jL7sAF$*a}jMC<UsL;igL8Hyp(XrDNA_@Nz#EnFY&CFMnO9__J)}Wrx_&8Cidbc{t<b%1t0EJbv$SMK1{qT8?t~9t}?7-G%Ygn%+_Q7iBoUw$As4&diXFMhnB*=8ZGu^k=T>k1jk$eFTWfmmLa^XZGmeJ;Oy+;^Wh&D7K=F~&_lHZQ6sr$EkrTlyFjVAnl|BTJtM%BTSbQY}p?(p>Q_q4$5IP#4za+>(4Zxr1*HgREi6{x8uF5_g$H-fzY2^NBYekm`Aj1$-wWGaJmgei=axWc1q2(CArC+9Q_$Q{I1lL}N&QJ99P#p*iNh)l^s1!w#46{@H-iurENmuIo4y$9<~n&*u`t25>I@ZLJHZw2xY8*>f9va_36w16iJ4_X^xD^FdHK#Fx44{WU?!m_xnkN#z12O(H?p;r$pN5>;5Q-tM_AwKaK^1wfnjRNw%Geo6v<S9h@4d-eZU0~A~9iLL)h9jfmF!B?ToJB&MuzR=o=sG@u<H;E>rG$D`VYG7$Vw1Z}^qqcP{J*9#ra}&@N*x!A<l6XjXW&dbJ&lQQhs)Ulpeg_kCL34+J|h}0gXJ-62$nkN!;0nCtK_;}QHOnP%3>Cjz&&UGe(+Yx^Vu&Sz>Ygs*XRUXsamSH1Le`0=iJZRpQmR8v1i$9rjoy=X`G4j1mx8FCAcX*^;MT{2ZBVCZHS)_Zy<o_JA&Mpwu+H$Wtg7cu+idxm=23plm0B|t=8n{T@mRT$I4;cN{#0w6WCR%De9-*P%6V_UM6vN!=X?eY^cS$Ps9Wj&5wFmyKhk;d)J59MNp^s5ZZ==G`dx1ob${c0@IAijb5KqHfUsH()MTjTR7i|HIW@rD&62NQgeAOpiG9xJKA>ulHM_4k8tFy3Aq#voy;W0UZ6Li<Y#F5;V%`;YXXbOPM;_&W1Z1A7IIg5WU&Dw#^QtwJ}h3mv<ViU(58LG5m$si&F6+;+sAw2R*DbojI7Lu6fLW9mNJ#Hqb6~_60pCh8X|1)TY&WV{b>9{#qPe={6iBuUv7<2@mO}Cy?_cU=ggI-{U2Yt1k&QUqWnYwD4|Y<fc>s>dlR518of`A;F{Qwuh11wRvulR9j@pZcwrx8=~CxFdZv2eow-0-*U(u(J^k@sgf{$^RE=8S1GwW&d)ka{OC#&N#@Xu5m*N7BN-qe(^w7afd7?pE2rG1V#CD}~hkx!Z!L`&>02;g_h0c~l_|rt13Z>Vxjvm3KovX$rSaxSF1PJ?&w`kU?x9deK9Xy4IyyrwO;~IXadGvSpUx4KZ6DD>W=0m>`!DL6p)50Osc}R7`H#vZR&;2n<W=dKXuL1t^IR}C`+KY0MB;-_O=1C7czChqOD};Amz0!T57gPZ92313T#-oDjvhy$$q$#9nP7fPueZpY6ECEh!*sH^fDC?P@nxqatA8dvcugwz3Palw<TIIQ;_$KPs>vF%8x<KgMKZq*1iBy(n+B8LDLz15GBs-aq`_3iJ>$Q67$iLTbhuY_6z&moC3G(DV2W4Jec@T;W%FBP9VP+?G6{=Jk7c<ylIBBaX1P<27mz{Afd+r88Ol7mxWP<oew$(3SjUIHs&s`&L8ZSCZ8ipjnU;wV9>pYlRS`NtJ<JNB__*74YN5&XBGxOg@gwblEG@+tKwMV?fUPSGrnEGgukgE|3$$DgsB@yX5fZeCK)COJs%Yv&_A(AkBybgi1X_@zi7b1b?<<aqIi^eC>>F`$t+ujF3&9x|dgY7)S$yl@F_+IP}o{FC(gn3ZSo_+WlhH^A*&PUmqZ6;rDez1G67<H~3Ry?!EjHuzzlL1T4GEqx$h$7kZyjjdu*+KsnRQrPaX-pro;^;bBFaDdLWnhwB-q}1^b1|G^M?1N2CTJVeEY6(3FxIzmUj#e?;!L?=VE|9;`a@OxaoULK$XrzTtUlkm(iIBwuVdAs;d$EiPW2GhithtCGIX1h*douAiXc_cUjFBuSx$jij=GI4PQn?x(o&P%wRP%)kna@U03!WeI+sePAy%^7xBCwTd?+gw26#MLC(n#D+EyK=umM%eqf>ri(It^b$YeUP>YYBi*0%M?P`EfIP_(#5a3>tG-CZPiudsRMXd#fvJ5&VaFpKtosxBY4YOp#zqh@L9^aHj8#Z3rwtuW731#Bna2CN2t<dx#jLJC@>F5|npuh#6|DoDtDtHr|?sSLiz6Uc<lEPULc#)s1e*+s}+V#lqUq!De}*WiIUi?A`*M6Un(B7R&W@$Y~HAcG->*Hs^dl*Sd`QQROU0p5`8_nOA?z0Z&3+AqsZA>}*3>)<hy8<#&iH4sG#T1}6*U+e>i^2zIorn?&&^^d;H$;dtdqh(B;{!_)^TGnfLc0_C`UqH;NzvtNdmf)ffoKz8s%gb-vD};+zHeD-9%{A2rAwB8C$O3y%+lZhg@c3_~Omcot@eRAtE(%}=TKdrEh)0`C<|l<2%bbEamOsf|A*7t<ZVkG_uHN-kqNQ=RB5O`wWuMj_VsXYm*w$98QZi3q4|J-qM|@V>HhZTOhJ+E)sA?~5gvFn6`<s8Q;e~DlV=4<Sc<IPC3?w9QOYJFH@(iuWy4y0~O*B0y)$4{c2^PY`7tG8LzE|KF>M*9|nf4J2QIv0to(jXzvC!g~RI-|<9fOqi(spl*_+q;*p1dp-C{g2Ya<-k|Z_182D5mLK4ZirEzLqKFo8P+_+aK%t#L<yt7?;)Ay$N$Jge{<;gXu4F|J7(G47854^RZGr<5IZsFXTm4=ZAPH*hU<te$8@;k~DQ_E#d<(m7*{%m^uQf&i5CJZEhc{u$zpJSp1n?5$t(_2#O8y02iy?2swNr9JA6f4JHXb6(lOEkvKBlayf=hjKsj~#?<Djbq`r^R$aBQ7THmsOM#hjQ`1pogQ@m=r;3o(MWS1<VW5YO0RY-$l;ROn6j6L?Ri+%}aDfbWJY+G{K*ek*DB3H}BO~BMOje5J2}L9+p3;ZkoG0>w8-S8R{l)lw_%PFy7Nbg-ux?HHFrA~Vkst4erIzZ#C{#wPfetWH{2YdO@bjp+QSTEr$JATZU-CwHF2R#pq2?S4pTVf$WTR2w7fipXbddbcB`?ZU_Y@x$i~vxbu>1+Eg#F><m!+#BY3!6u65Cug-4c+c@vWS9n_=MniYS{!U;#u&haoEtw3R)FVYK6tiT&dCmBo{!V<D~*6CWu0#R#Lq1vHKi3g^1~g$q8lUS4HEY~Qm`UqvJ2ySU{!VbZ+n4G#HY{6JHOg$lcAMZ>Gg*3#9=4ZHTrfQAH%DkqgVdWHeT$XVa2=BTa%3x*~9m<3XB=vs@5!ZUdm2H|aq`?L7DCvf;In8LDaPWvF0jjt&35>lB6N++!C#q}TB@&O^K9Mr%HkO^O!nwazJjVe=uP_%<Nd~#1COYBBVmc+r-A{}IZNx^YZ@KDHiZx6~IbU|QJi<*bzt;p3AP`Ri|?Vzxs*ej&jW|83M4R9$G0<1201&jKv=OgGmwmrrM0&x)q^>z!hk7}!rpipU_AdEZ9A(8>_0}v*PP-%0E;#_odwW-dFl70yh(&a93xjGXWBJNS6*yIRL2jCUZwZ$6x3n;V1-m5zdp^|X#u$?PRyzjAx1!p1_fD$7d0YXoD8(!k``3*NMn$aNStLWp(b}H=R`IIb~0AZ*}WEk>Rtl4ErJoO!9FvpDP+5qun_%nkUYJOel@%8YP0FYq=3h$97d?y@?Rvf~N&mhsLwM^K75sg7~43MH@&xx(D_p;SpJuOxBe+(g5N^(}{77R6Z0K(6KQ!aq6tcbh%l30-ux=yJmS5<6UMsm^xq%{e#Ne48}&PNwuv1yIiygz9{SgEow-Q3#;635mh3@c&_e8NKtbvT-XA#Bk!+XEb?g7j7B@GK(f0f-iB<mN#0D$>B2$aaM;!nVjLAlCV1g`dX>^Wfr9?RGgeMx^E7z%;B1ziBsR5jKQ2<JpjfthE}2LMiOv$p?-JL{T-Tk~dazP)V&KXpjR<^M1q;fK!0}lyxzDh1<+LW{(ii7EF8D@})=OaB!;T^ksxW?ln_w14XB)SRBWwp#N62kHeT%eUk>Yi+yk|r#>r5-a5>RFL}DyQZeahimARJS4w$2YIV<#m27|xIS*5mUx~RM@vUGW*ALee74!ER?P3cY@W1t-fC}r0I45R4Fl9Ie<W~3Ex^13g5yV6k%yB7GRyg4CB7p@EwfML_exNZ+H~?9}SP<OVs*xoC4mrG)YX{JxO#OiI&G3J22o^(wmDeKWm*K&$Mi`w+jAJ|lM8wbyg*R!9Y>1i=rJ#C<G%Yv;MWaR!zwXJM5RobDP#63{VJ2(>p5fG)p;bI$<n5ceg)$93DJq_rDDV@7ztjR+KC;R`e(I0JJ~`_ax*a*e4RZy@m-cjf0RP4BiK+;Y!%(o%<F#kUZovQRPK3E!{z*j&+zf#u6Od#Qprh(dx!#{YE$~U~Y4E`6=&|W%SCI07znH{Z2WP6X6zIi(@7w<0Y8bp_>7$+k2v{%)dShoiY-3Vk5$h^l#a9WxHze<NQUVX-xFSB>9dUI5%`m;9zh&Vb`CiHJgR4uxEY5l&&0}u&8kE0|{*KQIJFC*(1+!^mEB=<60q?Bz#&-zC+DzD-kkbGw=2y(Td;ACj2Chk&QN?P+>U)z(2XvRPEfcuR)NK0pO=8awF`0!meXLFR8HA=PM;nRFGI*Pu_Zon+OkSds*hq*rfx#huRj6aP*H}d(@-Y-KZLMa-(OI3$QzXx7sZ*BOsgP|0Zz-y<)OFGPdyVSAWwBHXv6vPm+PQrU5Y=|b#!J4wNp9oOCPc2Qi=c<KMFe8!d_yy4uv<1kGmDS!4wA+k5rJZlc{usjhAE!hDU6hs7sc>9g1BYoEa|zqP=cXXiAMwxSJcJsiKh%JRA5g~;kgi&hU6BKjL7Fofh_=vKox7h<$HFzF>Nmk8Xw3H&pde~34%cWavRsxh-+9FM-h*=HdTydQ9cl~=%_u7n~<LH8(1fXF39ior9I2Q65t-q2n$oN#RX|zN>K`XnWjdgav+hNi|!FvtiHdy<a0YF_v#9?`yqnHm^#;(=VOA#7ZOvwVQ5ex4vP|RHj-&#KkDg!a7&b#OdROR1z)2S2hJ=HPqkB?Cl=!!-Oi3VMo0{`Hm8`e8Cf8X7NhEUTjGOCN>K7RbB$%C!@ZSN3{~N`byAzAJjtiGplqz&?QFg2?+`;$<*q67yj4lRJ!WzoXTEigGL6rRZrhxRI44-ab-V2Xx>Jgb?7TBIip_((8SS_n+rij**#MkwXr4@h##+s);vZaMHUQK#_QT6cMO}9=2THv#O|!P;$dG&d33Bn?PGbIuu!6y6JQ-?QD5!bjZ_tBfAO4GlQja$D><@xfjn1AHEiV9x=B#?X^Ff-+_p;oh3EWW`h_a}9%otbX_XeM^O1(h8^rVBJX$tW&#=2@s>zC-?-DF-1c~TO%kPW<Sew~jl^>!}k3-YjPy11ePbO4{|nM=Jjdh-a<vLuwF1cVtqTUUAo3^P|f6_M6T&*+^81_*W0OhtS}<m(R)iQ;|kb-q$bs>|cZ&)x?Py*^^an}O&c6H?btZY9Hs5SiIXDBF#4vLV%nx5RN<)_*ok0+^@57}KZttz~-$t{2UZf$fkL#xN_}<=!5n-k2TR!t|mnTEZ@(A;s?dwuZf?cX((K`=l~3cP)&8#n63BElKVBQ3Qv&l{!!e!CnL(O}A@jN(mtxsR1>H-36uXvPkG%w?kWL7@MdMsay?1G8L8?^CDoui?}ZJ>6{&2w6sVC4;4J3m@~o2w8$O&3S=%L3E0_nl)Z<uYqIq73q}F-xwXf{ug_J#0a^qZa}|$D`V+ZD?06eSWzMs(RY{*VKs5@)5<U6HL>Sd;D=(b(!`2Z&;;d^dAcfVd`$uho(yE=qmpE1wVP<;E2ibwIgn6U#RXB3WYUrpDfXY0sMywbtOU|&da<g*0C7I&rX|WD5kj`S_Xu`WyoIUd3s_z_d>>b2>AXGM>?k1n(z_~$k`ew9X>U~#zRn;n}Y}qc)#iO&#`#bmKxK3SOg!XBXRAnN+PAjr_@5tND+59=KGj-h@d;>_r**eZIM&`WT$UCEYiCIG9p^nVx7toNKSuH==Wa|vh;hC(6j5JvI_f$~)6@C?=11al=a5%Q>O-~eGPdOO~uJir)WfR*nx<iw=wAl0>elb=pdZ{dpl<WPS%2@pk))lKfirfRODL!X11_>UoMs~@*_`L)t*K20`14YAoS%a0Z9ImDbB5>1ri<X>U_3~7N6h9uST~W#pIjyzDxJ67WMBF@y3~o{R5>ijI2aDU*wc+Y*y=1?w^j5VS8~}9YDK4G?zmmaW-hPzmmf5>G;|d|n1I}R<U_4T`^acv=9;apB>2dQ*c=Mp@X~<ylFLjzY7IE4pR?QRUpYNCMX(iE=xlk-DaV!sYS$D{7fx^oMF~Uv&Vo9QY9PjFs=#y*Vwnrn_&AC9rpA4N%+o&dwA~H`lw!G`>6YTFyLE6dWVWsG^aQ<6<Z0{%BrnR^=SahT2K}Fs6=yO8uWq(Q_v_Zs32{We`2-LH>qQ}Al$d`;yUpNRjG}cebZ@<dG(-vDxdfrAuGtujQ9Yz^osn{;@cF=exG~>LcZN$q&`LJLDv~l+qUjY|x7y+uo{hJqClM46+;s1N}6x3!~IjCpl6==mG8!Qf^y{y#{;NZu_o#f7ZfsTe2qg{gilhajHO7se&wDD?6hqur8Y2O-io`?wZA`E4$;$_B{%z|O{)3HOFx}F~Qa3AGagFf;*NH5{TLJ8E_{MIhmdSY`=hscpCNW!RO@$~{`$2d%4>6KdxS}5yei<2PiPuv5kAR0IzqhRfA)Z=dykB9QVilN~*C8Bjk#aI2?{g_h4)2K{AKh#XxfzIlmJ#hvpE+B|aC9Hsoh|4=ubeOm|Ofb|SP@0HbRj>ldRFp*gzgV2uxo!Y<vyRJPLPPi6_|1e0RG0rE>jiDeyQVh?{R6|joNWu7?XYqsd*k*-@RSI_4Wol76x}mnp_y|j{J2P<N@XhOj0c)ow+16r4asbGB^?*vJm?U`^S&|UEW%Ie?!{gd>1$wF5KQ}2EJOqBtu4Ns45^dE=*M2}F)Ktpl-p?6H(o0R;zVsAv=A53Ak}}1JOh!{8vuC^xT=_1hR0}oy#5x%Jzxco(#-Ui8W?=~2_zd2Fepa>sV`@b8ZaBE5>RKap&0te^(;!PWrbR#Mm`_1;JdHa58n#l(3N;01in)v9k!M|RoZzpUp~Ypltfd;e}<?C5tk75-%pOKAYyI_v^g8M3*pCf^poXA9jcHei@TMsLPxndAzrI4O)2uDx{5FYdeSvYLZ%&6(=E;H^mj(EDy}sgYUfk|*M_sD7Loh1$u23!Wl`p?7*dpzbBFwmXVAPUE>Q$@>vfui1zS)p|35i^r~?je)-Ribc^xszCiEIwC=Mf@UJ_%?Mk9S`EF4o84Vf5jR`lh=ix?lucMFNn5k}D7@^8jtI$j0U)7(MMbe^NjK&~6*rjP|3DP{;O(c{rf;0vRY-E^qS+3)%dmP^4iAQB+_940U76{p$K9sT!Xf4PzXoxnb#&4w|TV?PwNjgjs>)1oaJH<kq#>boO}?V~N2BmMV_dyTB#l}9E8OEe;^w6vYK`DZF3gL^);FqlbOT5Qw3-pLq2M?+Llre<z*NnacfesE9#XwBtIPUWU-ASJ~Z85eb;JUuwEyO|0)FY!77?>h1;U8X-AFfT;X*oH;iYb(i*Q`{8Jt1Axk@znudE#}JRp@xf`*@}gW>z@w}mrRgP(Gdw{57mqJQXwJP@|Lg-zSI(twDFrOhr=_*!a?3{M^B;kH35`8Gf6-aq!ffMHeEYZiww}1KZ-0nGoLmtZN5)GvkVX6T{G4%J2r!Hn@<|SSLm0BhpUKjX0e^+-=$!5x<_YX>mq6f!rRBcE>gwFd23oq+yBtL54^Zr8>hNh_!Fp$S=A=5lPEHfi~cIHHhL5YeTNCi8&>~1iqP?%Qvxcn_nD)uS-hY&!KkBwJ)p6<4)J0tzU-hF>e$&ZP#uH*0+fQgOo!AyCgE6cE$qS!+v&#;rFi_u8_33cqbIc;?#`$!W>sttt0Ql#8H*J}S%QLWRtMPa`fa>3SU_X}!GG@f7bjHRh9OxJ0oZ@V>h<mRYeevSd5w!4dy0wll;g#aI<!fl@>pdhwcY8&=@JP@?CJm%Je&B2%_Oc7Vl?98LL@BZIf7yRxC@9mYjhmatxK{*ofwrP3|bqRE^AbL-Uls24jsC!A*(!wE0mNkr5v}SH4=-Ct7BL`ic01z(&NT%d&}*tf`>iMK|QbqUfO}<b0T;JQ>U9y3W-Y5ts&UfS{~Ec2UW|%bob1h=mP^^mTNabBeL|RT&i#e=@)wv5Cf=mb)5W72n=(a;QivYcJT_Hn8DxG?O#wo^Hr8tY{)1*lQw~QHbjs~C<%{s?Y2SGsGJ@fL*PJrx<O^|%UbcFmUij1Kp)qqrpT0vVE#Z5y5f9#^#k6~t+MfQ2<n+7{T%-yocX01-cey|P_-7Y&r6kn6Z|k46YR9$IRv7*FCY|9?a(pC`E*5~R!J_@S1YZk7(*dB#f%Lujo=IBpcMGEOJw7nuN{Wp8}6;2rml9Q<Y<ha2p1!EF<p|XJi&9_X*~r4`_zO3f;mqz=UgPrj(yoXU9q|@lxi0zU1-?Q`yx~}RH;P%%B8}p&NI(RnZR4a)fkLqwK+x$ce66x-I|T&I1K(OO8Q?<v$vz#Ge3glf)(Z&<Vy;UfDK%ErlwbT-Mfd`!PjrYimZudD*mcaZc2L2=__6CxY|0|DAJD6^hVz%5)EMn#^<_P+>6U?arODE1vd^wC_1XGF_X7XR_qP~9wwpgS)wKoilu2+2>D7Lw8JoQ6#V-*DVT`-s|33;3x)xf5beBrZW%FTZ|!+xmpwED#+bF~5oG>4^otJJYZG@t^o*E&49QE4kT~8=!OE~}gpAa!-E<XGw+Jm$pyA2FO!R4~I9-ZDSJx9Afu*@B$^j)SirxitxBP~wu>)bE>x~dtk$~ej7nDArtz2Y>NbeCVL>M>}PLZ+#(mWQ#n1Eq7S7nL~qto7S^>3^QRaClGV7}VpowJt=Z6UFenD-?s?3{QRu^3k3y{;=v=fIS0#i@gE%Iz6bB@S>~HGSS~Ot*;HeA9`R^nxwm=s6<7G+|t-EfQmr^lME~N5<k5=<7;Z?5nxeC$~A(h>h}k4P$Y3jMC3y29h?>v*M=#OHi%&y|&MYhZTh)14tA)8fC!BIC1z1E+4P3Lz<x%;LueX@k-kFBu!cvkYl7txwt^EpVyirjq<MqGmqmG%@DENiK@~$uCSp*Mkz0PrjM9ZRvZW$g#f@2sr*b)4oc{=F^rzcirXnXcnQnU#KZ~6CP@}3<_tvcyJX|?)hD``My}K_R*2R(HE3*hBGl_%6&Z%x`=N-?8wKLCx5-v>9n~{cfOHZw8LF^-1GFdLw#|72$q^%R41Oj4U)iCF6~1nxNUi(1C-wwG+S-Tkx;nZ1N9}nD-PB10osDXo62!CH6x&2X4!w;Yj>oND>HF4`y<d2X0mGw(4Zn-BSMW(}mawzTApawR^cs@4D#;bwLH%Ei#v9aAkNtvejOYzfYQJ|nE@{7q)G5Tx&xZHq%~dP7*r!yPT#m4x-2WGX@qZ`RG-#G49snB*{8b)&HB@djEkji&7M(K$oU!XZ@V1}CWl~-247#u!v7YT^HE-njj9~B6)zNcArf`kGS#@c}vW3Cb4GZ79Z*-4f^ZQ0~b*NE9p@RP{jbK)7+m<(hfxmaPC4rCs0=@T-Gdxs9L4B2yd$t1%`de`7g?T?iyWBDa1#&>3Z6Htd%PA_=SRHAuOp4-Ve=EeM9bw#K`s=miSvdsa-{nxX796&p{M!j26}~)S@MQ$sh_wt5C&}GK;2*LEm(juq+5Pf5jbK)=aPn0p6MU*f1?Sa>F)sJ`7AJAp5VXnMqr!(1b*x>3Q*?BNrIJ0~11M2KNBLAUz)?)DpV8TCn`2FxaCK6XlL*dGCUT*js-`iCbF8_p%NJn9qL_sLBdrr1-V;#l_9NZ0T(;^o_YGK0L%lNGjEewp*epEniMyz>LP{0PCVoQunYD75FHdN?J?jl}N{BnHsNvZND#1N?AUbkxo0^YG4BYv?yzx23mp6}$qfBO5x|7KuVaSrn?q5xo^%|-ovS(+;B4sdS%+Y*AqH8?h4pDb&lKNH4ReaLUE;H#x-VSi(`D#lzxsa`*cLPrS;{<?;Qm{o^g`2gTLLw(`yE)Q&3RKDP!&=a9obxVbv6-;WY7Drnx&K;5LIsxEV?<x>IHJp4veJ@Ewo#5QpbGSr125CleQ~ENIgE~7w`AzQWY2k>z6wfq<Z&r3i?=u{FEs0g6$j>D7M`4RP!M@C5|i5xJR4z9>2K_0Anu*K3BCSR20iR`?svk@rIQzpUC#|J^hnNz8Dtmy$d~lAZl(+<<Ik1|+!~+^aIs?O-WrRpL8$mGBB@%f%wx-(@}<_)mz?s+OC%d`j7Ng$A)mf(+j!gbpU}m2a0?$Ukt;GOC)(<NT}mjZASo25^(>oDG@g$rYXk~@%I_na2vRa!0dJybh)O#Zo>87gJC{QIxY>OP1v51#l_K-TmwtFM)2a(HJWZGVTapEk>3cm9Z~!QEj|ZuyafShYHKt!)s)G4dr0m21TbVGU!)B%+g)f1@X{{pf7(DooE-MjVWWp6$cw19!9_mV$r$!zrl%Wpb3?M0Yb;zLh9zi9>xpuoEccj21Sc-kbiGzjJ8v#)VAYj~0ZG9?yWcG!bi7(4gI2fY^5FY$@$k|WV`LLCOkL)vqjaJ|zx~$9*W{mluuhl{9KYHRLCfeq5Y^4uRPKz2~z-SwjM$Ej+TOYIX4ZODdVepDKq+r$>4g>Bih+<u4;<1G`=g}~$k(fekJ7UoEY4!gWW;zkKU`rl=JJR@oVVMho`r|!zaJ1D27{}TnpL&yNd`3m4O;*tM7%^uqnt+~?EoFS#hGPU(BBk=NAbm+(42}qoElY;$K)QTNeJhiO6K0ShzQt+MS7^f^62Fi|!oS$}I5CkfpntuRe05M!<Rx^Sr><A6Nk>ictVzoDQQCtkmVL)29bjHXM72$+Y>Io3>Y{i@^KK$e#Xb};cI3|HujC<o1t~1ITfp>C<BPWGEBLnubwTScYSHT!oRc`?{%yLO6r@g-rI`SpP<pVQ`Ilt#vHW!|nlMiJb`D#B8zzMu-879VYk4g<Mvj1)yxT3UNc9XIm^_WOxWsP8v5lS8NyvpzX$UPGl8w$a<-0E3qOlO0WR-<1yHo~koECJtKIWUlphus!ghS#tTV4p~zUO+HJvD|R6jU$Ub}c>UK|I;EtgU)H2RZPR_Srz3(GqFhEgzx}IB1$qdtL&GhUpeLho`tjn<0ConBj^cWNy(mTcHXi3AQ-RO0I~aAfssfr8n!j4^e1*n)?ks5{sr`hN*cGa0ak!)5;#rn(VfgAO<8m2V^u3hd1ZfD}CiAp<8|dkpwRE4X2|u8|S0$R>YG2iz`)rk8Bj5xl)5pR29P`8xV%!bnN6xfOjJ`K!c-`(7Rc3-rYwjv#LCqUjSS}SDU`}(^WP}t~>Ke_fImIQC06x;{=9Um2+NMurB9ybJ({+0?2^47PB*Ug758|CiX7ofl&@L&Am~Xu>Pw|C~|W29>){`t7*X&;VIE;m~wBDb_Imcw6uGqzYxYW{XeYMdfKpXOUf{0ivVMS=={j+1R&3m)&~AXIc~yVT0*w*1b#9T4+W?D0%QGL?E)q(VO<byT&Kw(^s-_;g0=^wkR+#AID;%h-rT85E?3QQ%gnvr6{Y{Qv=&C3+hi?>=5~0#;wp2U3*q=JIc3Bwc{E$Jn+6rM8V|gAWZE4*^`mpC&tkcYTSMAu`?Ih{{1<!KW3{{?<P$@Va-AbPNis}(RglfX|7D)Hns;TM`|eK|yu$>Nq6k*YZZ+hN-xC|Ovbe`l{NZ8+?H=Hg1E>xcjQUb1eH>7R#eg@`i6<oMZz=A`o}szljer8IsSxuctj~niL2W{gD8{*a^tn0{NZ|Idai%9)?-J&vl;B`(=ne_2!y>)b?<}nI2;kdk=!uEUahBSHszv==xC--0LYK=`qWbx>84aDlZl6fS`4x_JBgPZupON<rFZ~8-5rKaeAUn7Y0E6P5t$Z9SfWH0^>!i5Kde4S_tlu5$WO61XiG$p37*eRYy}<9byy)0~S>U%kBVxw5qrvR*oAID?e`7_dBEJ)=IJoGJ@p^+1PgtZBNdU;#pP8eX$NOPZHX=H)-1nRdxU2?kocg)Y>OE3MJ92}<PoPvO@QqAaQj}|nyBLaugzaK1^A<@i@$y-yx|k8Y2U7g?dkW_sEL)zAFFUPVCN$C*D>6G&p3k9x#dr}**A-2R0*5jS5=EP6qQ{4WFFTD)EJ)yv1xI!j>PIAMS^kcyew9V`q-X4J5>931YdBIJW@a>(vBhuY`QQ{elFd=!*}BALN3}_$bx{SeLs_4GRKxZGz<r=#no_LW`C%Ta60~t2y?zN=xy1|2lg^ec$zy~}AgW@n9p%IL!BphK7m}LR+<{wpAYKB^O|D2|{BspWS2~~z%?ntNLCTTA9%DUSZS+#p=275<Knc{e51M1dT@<|6f>~mm3^V{48Q~zOPp0pm<P)19a@ivk+UIjvK{hN6zAcrLRZA5bGyb0CX~Rbp1rWI^gwoE2IlZ#E3C}K4$6S)^cJfDSAZhB%Tp-NiF<bfGizG`w{KC>1H+t+J>Z^nCJp~dwwwxFCDrgFl5Ef%BlOs7i#W_R%w0la6^Rk5B?G-mfr|*&T6iVdYvq^F67A2nnq*(+iHnBKT;Ep!xFw9`W3^UBd?k;E_@ev)q2XrlR-X*7z;tkJg{G^})8OY*Q|B2WzYQryucEV7j(o1;k`!<Cwh$^L&DajORrOdXP98mX#7-P(hF(H)$eFJd=zAr<0W|}x0k%?2ER~8;LFka^bPzhi=BRdibc|xiP1K7ZabZKlOU6@BHu8{7@&K!?x%<HP(Tw@_`LqaeR0@#$&=58iDlp+xxRsaf0;1Q7Rdd~*@>_-2Gju9M&@XnO4{$=@g!isv{RE%?fvhJrH-z_k=Qzfu%p+)#m!iP;!sF-J2vjYINJGo?qpy7O!LJ=aQw&Ir$l3>nfp#>}ARSVcE1uSeh+km5zhKde2Sjfp0#s&@;Q~<u4F)9#(3p{Mt&<@U03rjhcf(%$-StD>&ph5)pLj%{RejI0HJ5Vj8U`<eQrqBlLQ2o@<ZaA>s;=<xh3d|H902APWse-;m2oCTI3lb2aB3eiZSm0S)L={e$Ae{pgh`<LXKtcu}aJir&SO5brh!?(C8gPOOB$IYEk7XVc3@o%$X{2_PG-zWonIDu)7z2SYlt`?jW5PI_D|Ep_qC$j9BoHpfI3$lJB0!joKqC<$6Oj-W64D=!(X~Cfwj|;L$Sw!%lC~rt?Yb~{KD@o)aYFufZl04T^Oj1IU+nGrT{A95s>S8f0pqI&4;2nNU|cxZ_gsU+i(gDl@m$q}bxr=So===8rn7!r8rhX~=ZN~6y`~<e*rU6c5$biDs^{~jgdmKyKaC!}ne&`OqDpaO0U#f`8r_UAN(VjvkfU4;{0$xV|4ZpI?)D>OJ1NuOw7a@t(b*$xW*6CKt4as=Y6EHmRarQnmv%);$+Fu;(BtLt*wPvQmwv27Y60Uq>C?F-<)s{(f08gVYSBo2zJ9a!x#Yd+Ql9=eQ>`cY8*-q<(+Yh^KQJXU8c!u;?TBcz3xX@hOY|PPv*&pM$fj?GjZT$)c{~`$3*68lEyV_%#2sj(z76Yd?Y-ah!iVXolWaP3<n4zWrRbxB!{DfPVwLi)CzLv-!8J@^A~&(ul4=B$2`kKL8%1rZdc2tZ?6O+2CW>m-rLk$VpZPM|>QgtvaUXU>2#ad@t})pn%CM)3i;=p{RUcSrqC}Mt2p%atIrrs{Oy8dr_Q-p1Bvi^^Qz?_5U@}%yCL+<sx;WKpm%g%N8>y88lz1mM`YWf5lbJ&yl9z5|evoh16{CX<94ZQsQR!g0aMR29P=qdQgf3iI(SF;18)Cene#+ZcY1EI2l9a}%$|jSSpoxKM<)Ham6Adn0cF~s|pkA-tv-?aF75jESTK+;?cdKXQ{ZFEW0EvXf33Ch^D{3|uK6uuuP@$6OQ5~uh9^4hdH_GX}aDT=ONUye+QWvk~LpuBSxdsRkqELv2T@7_pVZH>+OAHIKVF6P)x3K|?2IDJG?Lsi3NrVwOn89?jrl?(t`luf#WKe<#O1MCX5*Wpy3RNqxDx*rlyDiXyYR9q*(Wj1p!Uw7mT(pw{1{jQBnrcPWse3&<rfsb43PMy06s=4_h3H^gJ-Cyt8gNlc!I--ykU}-EX3Hu;ji8uSk#K@C!b3;F0Xb;D`;*<UUwrsp#9+REqL6kn%{uXY%i!+*ygLzk+{ohWR)RVIZ1nLytNB{@j<Bb9<V<#JttRRw!+J0)aaw*lXX$>KN!gZ3E^4VVm39-<;4&lu_iF`8OLVdOUA`Xr*Y%0M(^Ap1w3GKEe66WxwqFPtu6!0}U$kZNv%7zPGx%DBVfeT;$-|~)`3r;<DlO9D%`B96rMrTgd4n?r6i)brnGpIFv!$#Y&^=x%7ZyKZ)5#RhW&a#oNapQjwib7Gw;PMD<f&sH4SVBvUAB{?x(K18genE2sE^9cPx3nUhBT(oz7O^AOm^QglIX5)Y+0WOl^9!k)%w$`{OaS3!^&4Czh=|=fT|4%4nmcP5bjttL8qr;!gZb#k+ffrNpMJNYmr8lFxWyMe4x=ZED+dc<T@3E5zjQHq<Hb4(oUJ$(#_a5f``qp&SV(--Ul-i|8tGPWsqn6nU|(jXF)XVgbLM&HSxZ;T3N_ZfYge$lC30>%j%vWAgl_5pVb6(AdA^|`N&F+@zizeL?a-jU66^bW@>KlG4`-04_+Ig4^($93<Kvn6xG5A)2kDxsu3VfC!K-ffd=C=NS@w~zqkKOR0bE27+$29MM88ZJhhZV!B4;wgwQ8=07W^jV8i8bIB~*dPf?8dy6Sos<&8B_nbXwiLb)|S2UcZN9owN{*Q%L@X>baOGHi5oc$T7o3e2idX%W5RbDahu%0!5Lcs3Y5Sjo~b?QY$z)9z-d9_(tU8jMWT1j3_4N_&A~8XQa28uGA@2AyLcTQQ&n7gUz0RwIlDrqQbFk46%SN~O_KEX3p;))D^viF(y}S^W681g67e8rx|gKyPzTeuAa%W5}=BHjNln_cyI7OLrBw8+so1VLSIwrlsC)#|*+tS9->O93{HdRxX1zHZSjT;ju=GXYrSXlZ=u5xua)*FSbR-Tvp;8yX!4Q$R>pjGLN;59X1hnVMw}3JQMQ-c2C~*#38fkak@6Svq)X*N#~W}3Yj4c-9d+rzZrDLk>#V2QuY`hgzsB2r48A2h%>yL{bCoT`&nu4f5|fXg=5_Iw~?c3tV0LR-zLS6@`l5I$n=@{zbV~VlC<eRj_>kebcV5IiNR*^=GjRJc{+{HHd~Us8Q1`<6fZNzXQdxmOGgSfj+Cy?$ZDU?)V)Bv8V6Yn1QM~J>qGHruY|~zp=!fS%S0%z5+lQkdxY)$aez3OPdF}T93n#hF&Q;?MOQDdbx1oJjXLsm8f!WqboO=D!dND19o|p7tOv^hV=*Kp8ioX<<0iL32)99eZ;{{pD%@gmX^jmWHmGn|i@j{%aLFh@2FJ+7*zhhvB9Yv63E33bC_0N#J3D2E4x+=T7;d7xVq`8Xv%Wr`4X#)HjF5~NF@i%?mEr+LoYj;EDY~{sb4WYss)_p8!^Qn*P2Q6dxtWj<tp~--Ryuu^X*Q$Dcr=*?QLCvQj<FV>L?V%FJOUWIrbGfiP((E7JhAF->NeIkn`Pfdl;&F6ENH|jI*&o1PK*){4zmgQypBxS5K}DynJ(xYW0cZdNK*Q!z|eX~20gBz42!LLKDE~Kzrlw+U#@H$V;rd{j2x-^>;IOO)u6$*4dp@;1EJz4q^dCUZGPd>HnG^%+cbxUXpE%JyggxOIGkP)31udBI}Qhi;K-`laO8%}T)D<G9O^E9yG(a$xN`G>Cg>Q5ni>>h>QLIXNPI{%Q{1SIsK=9!Zvo0i6cG_=(<BiY0Rv8Lj>D-_sUe4gMgLIYM3qE2!fJF%v3ZS-j*{~>q)^qwkE~?s9a1)peN@UvrLYiW6WwmDRf<;GhvV!=wJ6OgKClgja6(Z{a9&)>1Q0N$=y0=rFV+-DSmFI^3egEmF-3?idu(@uV*6oNrBE<W5vUVZ?buf(e}7M=JIUt#H?%5f_JeJNeSn&P3Km5NE^xg>wHrlc7c0esJgHZuoKibFK*EU(oFDVBk-Wq0mQ@XD%^N1dz)E=xzAh!#(Xkj97alxJA0rWo3?a|DRxuhYVv*<=`yV6fEPQv=y>>V0ILnd5m@o!$m1wQRRaxXhgGnzeQ?u2^f7M?vk<>jy*RV&v4==hW^mdt#n@Rm6pEVYS8!wmH9P0>gcXdA-jXYzv>W~lfSW$=%2<GZk3i<bX?w(z|{F>7p<rv+YTXOpyH+9e_bn8oU$@3ENtAg;LvEH7B#9A|5vwst7MwGEk35-a~FcD0NYePh?j7T+s5viFHn-N)zCGxW=QhFD+;0P;V>$s9OR_cq$kYR<7JE&izj%^*CdH%jOY3Gy8OrxcORxV(Rbp0g=4+Iz4?23PKdUNO!$Q+@Cfx-DC26oNnt36aV4XKhY31f|Qi)|7w#^!=%hH^NuIUJw;pe4!-n_n{_&-;hac{_B;0ps7>XQ%HUo0oCGkdzri=ZnR)M1B@{`3hON_--4E!{gl(kdfCBbQqBRsXamm_g!9GBVwy3Qq{^lvKb$Z^vl~u7%wXC)1df)$bj&+IQr$)t_zRzJFbhyvp$)ddVj~R^n+JFi>1xKeqOw#<z+^xv93pwY$%n4!*@t(%`%9Mw+Io88QlyE$S^)5Q))8k!Jf~)(CDrcC+xtA&x+^E?ayO}VzHe$ZW2nU8Rx9{FLOVa|D2P(&h1NKdkd}j3V9LxH%bw^WLO`uIl`y@t}`?tEG{e;@;wU+3ui`2aIW?CdGndXSr+*$#Q-H9pX>GYn!ZbZE<M8ex_|!kD|)57e^x3H<SR&pR(`tg7%M2k3#?3wM~R1(D4w^Nl0U@ca||9kLIi1_W=<^f7)qGYMo~m!w`w278O{b()KA@4bTUi2sbIOSfyLKGXVF_SW7mkIGi+j+(P%Rq48uY4MjF-3XnQi^Xe5rsaBu@HU!O_$<O0GGeT>^^1Rc6KjYeQv9qot`uae<-mUuDNS!V8pM3z)5DfaZt;YHKg$(VR|K6bKp*f%K^TTjls8nqfyc(r!Lo>-jJMH0Lj&bZgiMb7z6Bdb(gE+cU)$MgZk|NI=kyV!0dEeK|sF_Pw|GGqP;arIGkL|P3A_6H4>qwzHMeeg1BMtvD9&gsDjsaUbliuXe3FdB~mKAhQxh0)FW;qGaS@WFN&V)O{Gz^nuq+N~OZAOWL502~+)Nd)3}I2;bMG>r5E-CrUbk_IIk5?hphDn3dFX0a1oeI1O{q}CeYiG-pnL19RG^DF~9Nwc001XLFqX#z=5A4(0q0p=nuV2gVOifQD^H3wFm^Bw?D+>2eEP33;rJ~TlLRPX@9T$rJCXEcD4{n2_u{y)v;Ms5!@xrs)j@dEa%Z=)9lsC`dW1g-VQQ}rEvOUel~Y!dWNe>GnxaF&aq^}PY0tdh+7D&}iVhN{Z_FC-jT%o&zM-H%VFn0`6}pL}jH_mRZ5_G#)<Y!?m}04K@5`Ug0!(f(B=T7X1!BsBK!3C3iYpD9XKK-z7CdM~1+=^{o`JKdN*!4r%y^D0k*a*o<y&ckT)1s<1<hBxZG2cdS2X{czn0V6p6W1<N=*dvk<!xH@D!Icef0l1K*C&!^?mMR3c<J}I^t`^x`ro-Lp#4#M=hm8qgAI039Ky30WoJoc@e13@*M@EFWgBWwaMu4HmftVU_sETLAomz3K^g_0YoJ3iMobP3c85mBRmmfMZbFEl`?D!&2Bl7_M%6()Zn3`uiGML^1j2RuX{4%o0sFWA_o!yS;T#SwU&lusNG|*V8{;`YLEDwC&QM4i`Gyy<>pgW+M^RNXWIy1N~9FPSI%@k1rYx}^56@C3pn{E}0$cwLiswJH<T3l1It5ll>4>!elp+mn7(lQzQhgz^rZS~;cAQA*x3qc|hA4H)dKg<xl)}1-LxmEClG(B+g@qO0;fgwon)4OHQe*FMGBVRl!ZD-S>0)+$U9y6)6Q)HmPz}z+<CCb%rVwU71PF}8=95hult`cC3;jd_Um1H1JlG7k#QJr~R5wKq5<^)9|G<S3Jj%Ijz>kcMl80lLoqH!yS6yt4-+FQGxUw~%%6X)MJ6_k!0zz8;C4;}B*mXbV`?h#6e&^IDrTvvCMZGv}`V7&hLFG;#z_yXO6jwtJwI%{d))Uuu}0Y@KIIwQ<vZ}VN92#q<o9cfG<Dx$S(>Y~j!mWsUI>@(q5MVgc0j~Js^CDw?t{d{PL9w7M$Pn}~;48s;X8@7Mtt@}83iw+oU=p*z*>044@;K?8>eZ9gC1(8rP9%^hdj%+nn@!>%BAb8<c@7pqkWQm^|nDHaRGOm-)>LhC_iA{$5$M96uEKeoj5vu-z)}M!@JOAi~zEq-XHDJ{v$TuV|#)KL#6o?7~k#eM3-yAX7tMr1&QKQtC7q9jVB!{3&PlX6GqzA<W5v&vhEvZXgO&BDwOs;h5R4O-FS~5gp0ZX^RF_2hx)mxe3BOUA`6?}M~QA4Eh6*r^rl;NslD;b5!{fyj|#tfK5ZY6#d)n<YWF@44`Z0>5(PWd5Cq2&l2bVOyKNHoP5Y+;-F)~1~#g-uZ@A<>M=x`UHIkl)fiq<_EkWudTdSja|`%&MW+a`;toc;@garE@Q^uN}jdG`W&ucr9f2mD9S*Oi4-WXBj1K^q=8*qbE#EC7GJAbi#R}s@?B&&y~q1m=b8%=26IBOM$s>rY=Z}sHv{xu6)IRx~zIqw1lqeysfkCcIr|ZoqIrI+Rq?WOeyVu@#dh%(G(b(I$i33qu0TRhDTh6+f=0hk9aYyGT{XUH7Xh+_VZT@g$8A7h<gh0ZX-m5Z6T%!nnQyXK0kS1*)Q0LEiJ+3T7n8pq0$GPA@UWn_QV*rLQ<ugo%4^`*aw+QrBZY~nx|R7K4*puJ6nKvg$KxKV$9BsWSpU(hxIF1D9Z}-<j5V3ZN9(>2wZ5z`%jL4iBZVJhA&>ifW<z-q)2~pD)jP46W}f^f~TG%MAho|2u)d+U6VNL$I}o8r3NP0U}!9e&|9iQKdoV<HjZzGKHVf%$r$MQC5YMlK1HIo6W736FNyY>=yqyL28UY^8-h^XK0V73^z@l1;Y*`0{Ag5^S*t~H_`@N0Tbzb0p(aU5i37^(;PFSs#G2EefNh2=sE+iW-DU6eEi{nZL~CVq7$=+KkWD$O_`}PUkR#7Z@-pt_BE*==Zs+8fA!M2#P#xy<sH={9xhy(|Um(L{i$mr-4~gfp5exww2xlYfIR&mEu^rCK8^To?ELO29zmxhtz<w2kQ))hd7L|5jBp~Q<{tWFBm?`sIEj8AU9nJO5JJSbpq%+z7dfDzW9Kfdr(^1w3bM6QO>UQm~VM({`E(1;h=c0}m6Zs_C+GdI+TeP%PMvkK3TyMzk1>xy%Y3~yTv|<<B(}z^)^Ts1wVZT0Nuou;EpU)2xeg*F#0~I-XP-XX-45fat(BAS#U_F{V%-yei@%&I#d5k*QGAOk*<S_6ttDD`hA%@PWy^T25nl)MigFaJ-G%f?8Zr@9<PN2vnc&e07JRD^0^0rMh0lJOxK6!M%n&^n4rvGoB8Mt$zsxS;uAi3fKtYpqKWq|oCX)?>DBRtg6d56z2&JfgVzD{ifPr@yY=>E7ZiuwDv&I7+k5Pf=<8~o@x;Ep}-Hh1q~ucntZ61Ja<5b1IBGb~i?<JM5t;k&551X>(=1v4tE1Vh(~u}x$Q8AXE!Phsmm&+)>;ELljXxssM^f*4{1*=G3)>}hwf{B5q-)wJ&{P2dTMd7}ho)RPLu_}ar}j!XVGxin**q&Gon)&lRmQ%Sa~zb!aYVYKNUBaLHkQOh?XQN&2_z|9_kiReweRrS(bqm<VtjC}%gbc7BR5QxgL{4Zk$YSaMLJiqhkg=*e<C(9d6k6+JdW7a=ej9Z*vQ9fL65#FHpnkdcy)7@>57nC~{ew|X%SQ%1%mfk<b>HMk8!9A3Fz&^Jg%WxB*z}VdJ=AVP$(3DhUC@YT<YQS2M>m;Gfg^lNf@dXU>nZ6n=R=BPPd#SJl#dt;(xiwHtt%#bRv?hk|V1XOT@T5QWhf$LpF18!q-ZwyT!F<U2JPS!py?Ra|2!U)bZkGM;pv_m?;8Zs%3*AO7{l4*ACN(^;)2%+#x1E=!!vP>Wq3F%{>lFs)Bz`OG;-PC@Y*lbWW8K!y8gaFC|8QSvZXb4m^x>wF@`N~{kYYA*Ebagqj{rqwuNXQ>#mZlb#qU304lur0>Q{?jHFg+dCoMy=k(w6NSskiP)~NQm&j_L+kNJ~(-rCe&8Nk_H+eY!0PoPeh<XcFdOa4xB(7LDzd;Dq-mdgAw>8gf^?GFeAY0!?CrDc=Dlp-~(2LQ57030ekoR3lmB3gWa0lR2TFqG;H%MtaETLV|M=s1N!cUa^tU4Zc6{%P<d5Pl6i;2emaElP0L(_|g_gaeY2$RmoTjU0p{F1eZ+rJ<J;rtqxr#@Z<AVe_2HP)MV8$A3rjLUr#5^Z*=F4R&`(0wY}kPXy6hJ^gZkBs|02s4Ii8kOZ2IZ-8)<_SZ0Hj98&C3PN);<&U4e_7cwlpa~c}n?!nyZF)%E<}GO^r!|k%o3izdLECZVfwnb~s=7I6iKkx3*ZF9=j78(M?RY-)rUuU(N@TAQR!8=3RuutFcsf*-HY*E7dM-jBg2c=J2NNUlR*uW;ihQn}+&5ccK&;_VM;)ZHEm6{pz<Cy=35&t*WQ9vpyBwzE`Fj20d*ueo34!LM(^Ltat6<T!MdhpIgb#u^9xt%bG?yy69}?w}@HEuG^2;LaMmg!BIE#>yCo={pEK!BPmc)p#LRK>u#ejFw>mo;A!^aJJ=x%{x`R)`*^O~WG5m^K(daC`w5^vM^!(1f|tzo{kOl(O%{4jIPgG7sGubBBlD;CqS$g*4W_^re$kZWU<w!%&;Gm0fZOKPmZE}QyfT<Z04Npt_2K!_L8z^Rn$JaZ^yl%d)%2fNbVdZyr^MTw1V5tM{@fIwG*o5;K;uUv&|BcDf}SFk<32B#&`2y1m1HIHJqi-r4N%0jB76c?kJ7&LFVOS|8Pj5kAp&hDt&!yy1=yL(tWhFG#~F-(#AYkCjvL+uDSAre}KRQGX3_gpq)Hs@1>!ujr9g{r?h6O`8tR3N~b*508}_;ULrm4gctL_yPq*v(m2LFA4$kiUA%Z6>4Pd?dohcmj(jhr6X818oEAex^6M_|5ji$T^%XZ#V;CFj*A<@0_4;Y5Fg|mnOx%Y>RJ&0wn9U-2;8Cnqhkn__|yrV>E!O&{ms~rB0!L4}YT&J-Q`r00%(nvtImf-whSG&}b^|Svw+pMRP~V2DS2w{6Mo@8N!yaszgCq1~uvFs3<_t<i2n-ayOsAHqf<TA<TOsF}qN~0*T69)hdRF(~g!sT(JnR05zckF}5PEg@7N)p#u3N;vvg29yNT6zg`jXF%)Pt$K%W5+~ET)-7SwMycO4wJr^a;WmHY*FF3OIrhvIei&q3YDlA#+9%fHir&au~D8laxQ|bCW0e*hrn#8)aIp(u~E*Mcn%EV<v1Q74}y^h52g4J@aQemreR(-S#?KFNI4{tl=m7}DtuNg>k>IdDyJ|t^>^%oiq{(?eN8lQhDFP7hbOhSsZo0n5HeypiYR8=C|pN7EVhg}%Mx*~3pSDClLPjq3mQ5j+;3bSTjFzK;1{#Wn525g{0iYk%*Oen|0jj)~JSu>zF2U5|5XTjJc3-{<9$x<{W$}t`;<>MzY;wZ`FE{U}6=Q3FOSf9*$Z?*ln&yzIKgY*H;#h``5M`uAilizN<woPld;T$wMvdXXo(iz7Y6}}%E_w3zy!bF)kF1XZEDnwtEgB+y*LPWy!f0u(<h^KvnmF*yu*IGe{x7Dj8ogayTto>(G=r9@Y%4Xa&$Z+~z=Yr(3lskByY27_$=w0JN5>b!;A)VC!7L?=#hBkt+(Z#Dlg%2c?l-Hkn*%P*Tq2EQWF1}%-q;Nbf@FlpX6V{*i6kMRoYl3mMMW%fMDzl~1=(X-KkrZtgzbfp154ds}3iJ3$K2;dZC%Xn>9?~p_ZG8GeuK7?(yKg%81{AYv@R4v=J_T#|Lo{*SRLL;_jkbkZA^C9=2ZPC1B6==J_Rw=pI>0Mf|9+~nhz8bcMo)7bgTCTSVCgFe&e8V+(WU}^=pMQ*?EI`)DNye@CgUxpSEVb5@f}d{sFJb-UQ_zZ5O4+mnHG(!{}>MQayz`Fte)ld{+!bHr?Pp(_gn#$zZ<u|tk}$FUTC&8!U)QZLxos8(^^#Ut`%Qe#9*B3;4p*%Z;Cu047)SzFsg2T+jbSVwL1<RDc*2l15w&WT{IH!Jrk8|w|{(&gm0`x(M=JFM*S0%Q5K?Ua9<g;w)Xer4mtvb!rW_HoajOf*)ghvP|`(amFVwi-5`ib&h5iTKH=@71hP2@DR-r;%6ys^i%AS%tJHM~_C7iDW&I*NMLLl{OXW3E&=!kkm%6PH&%(2v+)E#6CbWU_!0cA{ulK(@Q`<dg#LH<=i#4oI4lIdY9{s6Z-<`{n9=^FuF*)X^c{*qGQ&NTp0)|K!-0nDaJfDjK185brnEJ`W)u}i`FU>eeV|>?*L?R3Fi~<ag9g9wt*qHuidTO^>Pbn1DqQSwiB~>xhL|O(Ru+ZD}p4LVI?Kr=B1?-K2#GblOP{x?)>k1gtGt}pZi-tiDhkX4f$NBes2?_5vytjGLM9T!A>#;a`uqmL{7#xkn$12A#gl=Es8Sjdjy&2C_E@`dASywh}kU)iGfzfgW^8?BRY(5Ozm3TZG<Y>>uPYc2<TN8nqXFw3qEPlUjtxFKdHR(4F%d^J<pV@(TFbz)%Go^iCaR=RbD+vw`wL=MV_4Uk0oDU|Y7)Z^fL7*eEh&rH0HR&rZ;SzG~fQC-8*C4-Z7DDUnZYB9lI1W2y@lxv;ba%<6GBVQR8$b6AOd8w3?_K!<e%(caqc2LUHTh?mQ0Xj4RwwIVbSdfkqt$ZW7u#<uh0c(1<-3--+swpSWr*eqGwE=imEZ-k+?|yCnzRR%0xl9wq#KnTq2r&)w&1}+5#M>AsFl96JzEx~bgR?@)K(HSY;EDRHcCz!nae6^LxsZWnHKq`A>e_CVZ5NUd+^eup<IBq!KR=#x`R-5(q~}2Q?cBNKlggX(#6o=!)AtZHYhF4^*|z%CD@c*qicH+MeXI<=jz?7_jsTR9@Ogu^Kxcg^yj2#J0pK%%s-ND%k;Pt6;d$4EDne};`{!qafA<KYgl-`HIdNvV(Ne|5Ro06#Ee0t7!g4+>@jM&k{w2be*lR>mTq=VV5+H7UC7V^Kzwqfp4zEBebIq7;H3d>1v$)_^bT#%6*>;fRXj-xehW|enc2KUz@uxWt~vDQ$~2N@RS;`3m$Z~Xbl9L`B}=E0ct7tw3|MPIFC^g!k=Hn+(+64Pw+uEG-E)GzVdBr6#;p{Fv#Rx7H3WG`>pD=8wdkbOgWvjg4ZCqmjM@e-Xr6XS6LD1EF7c5h33h}(D7AAp-(?B_fn;}2yk7Y3R!>+PfmmM2K(yl=5CIQk1z8+TjSj{C@sPdXT37ir_gq=2v6RYtl;9&!c8mcO`BFqhi@%31SUuoVS7vK~e0r+*J!eweJQyqXqPs*KZzivYte?8CRlB&VWNYzoZKG#Y)&+iU9g)_wlkamdDG)mvT~48So4~pacqfg3kn^Q6U4*+0&c&gwFC=@r`=I`j9=!Q-YBlkkmfI{>;vC@#6~r6!sk#nqXikkJoQ^N;r=ErJ3JLg`><C2i98eItZ{nCYauuM5>qWlUG4L`){K-LlTn=|^bb|G_&F0WF*NCV(82VxEgtX|TENLVS8@aFo%8nlPC_jm1?W1GDX36gFHmI!wqN^yDFmoY+yU5qL6P|;Kv<zgP9N}+B%Y|DUeMdd9`4us#{$<^EC1Ai&C?A{GU#lCCIugC*F~NvKQ^1JQXI%CnzN9XX!<VP|-Ugioq9u&_NaxM<`p4*Q?u?nBNDdza=nUQL^`D+O>-d2xJhjCzgqpx1mXet=2TNCdgC&|`-(f;kJd$U<_l4JWsm|4U2cH>&i{uOR%tSO~RMv|!AO>>96>dO;ObQ~QL{^j$lH(S5EyJY$Epy$V5-r|@zoe&vJxCW1@jCKipEurl*_jcYI4D@e&AtQ*YD|?UkDH{RNOWk&x9_#~Q7K&GkcST^+Zw-=kg|<uwTAL!d8%phgq{_3A4SEf|EV2+m>|Nd?`K;K#7U9wu-e73ql13;JWbFk51di8CW`n!`S3hiZeM`#LIOZ`gDan;f`Fi0Sbt9aV1vf;trQ2J#<_5gXNdq|(&uxOky1?=0+S!b1n~zp&^+#KjBb@R<JLoxmD@I5aN8`WDuF0OL7v#r$ylEForZjqM%~-M8ReknC+OVo1Hk(<?Lugk|8=#gK#frb<pb?{CaLLL5eYc!=9Z`9E%?gH2h+|bs-UzfMsC4kLjaC1`J52Cq+=bLg4aWh2*cwPt1u-%Kvu~@vXCDF*sI#H&xC2ppq~IR22_#w!F!5D_*#gqkO>JUM<}fn`<P~3x_lG%4M=t#4m%<|Jper;g_kmD5aa|N^zrWj!<6#NqtsS6{qh3iJXOda5=muv1y6oUGB_Ked696qTx(0n1AFFE!ld1<Fpk1iAVEz~k?IgAkul$kZyqSTD21~{b`(yv(`m1Lmf|jl6dt3_-nPb_UaDj5tfZ>OMR`xS7Fl=0RNg{IAYfvfqDohaC8OB0bRXhRI#}7bCHj!Lz6WiX(({;<13sad(N7WbSZKtPL-Z}Vh|Lx;oDCp(VTXx<OCPPl_g*e24(<bp>*KyaKPaUpzdt_n!}xpfq<uPt>Ecc&v|(d|tlwe%XiBuGTrq9ePWm;Uz!}(?>2HJIj*h{qT=B&0^|x>x`seqf!#Gc)NVQhW;#L@Rv_`rZ=VBTC>1}W&!DjA*;$eGbiv3P%!;xDPY%=lt2JdGjAL#e=C7T4R@py_PRO!)trZfmgQGmCt$@I$N9|F=W*WTy~gx3W==7idXstkkVk$G36{4pqk|3_yA2JJr_M4*X!Ufoztbvg(pqQ9wt`yC)B)b^Ohq_zf<42vnuq>UV$nC(|rsbwh}D?d>yfI?$X&YY1GNaTl%Yb<433?OK)r3Ski!-lsc&O0u@tKCDEWvx?17ttmz|87KIO9zyPWDo(IRxEMH;(%V-TtX1Q69vE~zfc<HWoX!4C{RXZU`zaio(@(2h}?+=KrJVt!8GIFG8NaD*f~HpiTKIIUXw^-+oUf)k@q4FtIvJ_p7<5HlIl2V%}8f$IfP*^VZd-<=4={D<jy~U*lhPFqbV|l^S&W$z14kbCOId%rBmusP%t^fU9<+)<B)pT$51-NgwVXpaR)Un5;U8L%|kUt*idEp=BW^oA49<(Vun(I7_`|yo{{^JZ@9{!65=ToEREZ&n}R_iEHhZfvCfWqA5KBH4@Von3#EDq-}|B^=J9-Fy)Fe<g&hJtvn|Zd9T?-YCzS+H`q6`AE`t&uS4OD}QbI&Pcl~BqMJg=`E1ln10Hd+QxJl`rS4y8_deq>r=AECR{VGzr2#h9b(T97bc#ffDM7&*(S0g4jO<i;d2!u5*B_l4^ju9q^E?VPl^k`71qkXly(FUPq(YTy=ybh2RvQm3%DUY?rspn$Ia*1})!eb_~bsgZyp_KYbyPcJr{7{LWG&4dMV_^{3buB6FZ^_7aK)alXK`U3)7%dvNO5j?I&C37YhG@m$b+y|Xep~9!tW5ccgC<~@*de5YaJNByJNy8Fu7)if;ajn)&OgmWW(my^-Ixw8wcsY1+;c8Z!N>E{leBY4_)wDN5*q)wBK1S)9XB)7(2f^J&m;csRN~MVQEro~yrig+`eS{r!M<juBuNQfHPgOpoTq#$yGJ`tfFP>Vz~&J(_tEPh9ZwWL6|(&xc0=y5Gg)qcG9kSkv2q2_eIm&Ylv#q;G&-7edzg@KM*}x9KKoNWe!&uEzNCU+smf>j`E!}%h)tINSoE<m19?ic0!?Rt{s<n@kVtO+cS-WQxFktdPCB+Q`RpUna*-5aEODTr<-$vGoX_fKTRa;Jt`dSS8IL(kr~qHY5$$^RPZx<^Bq7}h#6(cg8=nq@fcNbPDUn)ulre5fft4(U6JVeS&Q%68yQb3sul?EaB^=cm0*zSljy*rjwiM6@J~`(&v)T9ePR8ZgY^iUBfh$sX;a^#YkuS-ma^nD8hn&EIQ%It@c<WW>j?~gQXk$2?lwbtM)i;#3{_^6<&B1gFVjo^(1ZHWFs~ibs+SI7!QGH853XT5$o!@i_Ju_~bZfOlvy3~ZqMrhOGmxAqG20!7j9s#tEpWIZ7HWRd<jsKL*&lq7*{iD5zW;~l_rZK;ciQPMWdk0Llb7ZklVQEC93e5kimalFHOJRmAdipmx7Z{i#{My!4+Ite*a?XVun&S6N$Kq51jhFBUMv`?ygU*TS?A9s8Bd<y4SQfGreq9?~`?zRI*>JF_Wa6(I6J{`!3@%z1SX;H!c{va`2dkd2z$7n`f}snv`z;-q?DM7vB0P(BR&a|8$b+D_GkcN_r{s+XBelV+bJ#dr^f9(5BWW-*P7^7i7!BZG(SB!9ngUVut_%R>w;CDzvUqcbACtg5+s^E2Ln!b7YU2sVp?oZpg%`Q+%<(q<9zeTd6#L-;eW^jZ+PO?G3GGZ{AI(@!#)p}UfwQZuY`QWx3e0>H)QAtid=wAOvYI=&*l383e*ATmI{?Cy<f-zbO!GcVF?B7&?iZPH$sVIP0se_+<m_Mm)x&qa0Vk7#EP?MAYSc4-Ene5PU1SNmh~`GWk(xC1kOkit#^U72#4nj@75~B@(2Qzfmnp^@n`M>#o|9)0s0@gp3Bov+36ltd`iT@iir()wR5m)hKbw9bqnBTrsEGZ{oZD&OX^Nq(fM(y5ao}DJG*LuIG=V69aSGdXlIu{q61-zIsui)%s#Z&M6451~5MnMTO-h7J3V8w{vxLIFoOKwDig^J|^l)tAE(kkK>>DV6w_ee21O_5z&|adnyE36@OO$J^I!)k&7}JiYbfRpaX%RF|bAVqMWgkHVA%0xR2n)4#I@}K;7}MXs@vZXC;H{lIy7I$bbnzM4F(xq5J#++5JR7>_>yNn#Hz^Q-JslUoR7NmqicK2#BmsbiDcnJQrEJ<d2SjZHLO9VhTl(lR%BY=)LkElbAROh8!Oz*2kvTOlq=V^XAag#nE!!swjU;jjf?IU7LiVZ@MiHG?8(=x!#Z%8sgUHoP*Rw^A6Q!e`b@Yc&*6cOMfg*=nBfUJ7$c)t$M3(~l#547fAs{!q7*Yf-@T%)sx8E!H7>4p{Smx%zBw3g=ZLICaqL#`8{n*uJ`3q~>%r|@<tI-C{W$$5~3+f}ZTkt~uV_}r`caIBT`U)nRIS^Qy>coGR6-{I^+M-YpC<55*$m1W=@Tej%syG)8teoMXAm`tfnn^s~@6flPL6m^^ke`QZc4Wnxbsb(>R2Faq4<v4#J7%5xgL^6n60xFf(QE6(ktaJTC4x8yza1q5PfDRJWq!6PYzR1*Ua_0QWyuVoe$Ih`3Weajhi<Lam-+UQz4I-_dHf!z$_D8Y`W`+&?8MY>--Noc8~$Rk7>=Z-!To=BaIu}~ZB^PK?07Ks&Ie~|xr-3$EQ<}FRRw6bH!WVQfs-uQWjyWku#=o<w5h<*JyhVW5^J*<J4Je`j4D0O+&HpG;SnP=Mg5-kq#&L7MQ&|$hQr+q=~QaPQx-dA@rf?bRLC@PiImHeVC&8I_}{%vP+uG{y3`y*p}Mg2oo?qT%5wx>o4UUatFvo}pkzLj5^Dep&o$<muhr<_qT1I8M${N8F2&DZwGxyR>2|m7AUuJn_5=&6bVE&MWMrs#Ey#~ple}6%C%4`9aToo?RU78{8@D6lWVjSj3)Z!5DyOldnZb0sy)RCku?VhSK;~RfJ%M&ZI-Fr)^|XoXp^aa*+ff5C2bg*_=Qnk14m~F_Cl0jwH3L*evD?A>nkF)}IDWBQ`pdzr;Tn@p1NNzbcuvIf`P_%Mxb&6$OCtnHHHnVKb8)kbZi&_i9J-zQRRu}udqJ`9(fOn;4XSa9%DLSvMulb=-fRggsWA?=#tLg)IJk?JR^{AKEyS|&A>A7Im@aoqLtGRu8S>x2{pu_6scj;fUxZ=_$BC?}COk#t-b~K~r=#$kcs1xy=&$~LbId7?|1cfOUVR8eww^<y0x&tv7IXySKOx8hWj=SNhvAJK!=x$dg>Pd*Yja7ZSlKnn>a<-Wirt~L4Vfz3(EAJ)C=Z<p7@)x|-Ukr_OC4XNZddGWer6WLBc>i6G;hx>kal$soYlV1*_Ut2*5CGk=7vMq21o2RFlo^KHejrwZ-r%@?JmFmtJtS{l2FG(4nU?&fz|82ea(woZMffX1CMHpoQ4PLWz(g$wwd`%b8YFL{EB1H{ZPp!dSsQYuzQro$(7JH2l>H9U(|7!wZsiVE7*6u;ei5<BwEU1TQW;63w6^PV1-KsTOc|T*yM&nUz%ALLIEQTgnS$=WFTQsT{lxh5n~#jHAvQem1$6k=8{aHCU9Y|Q%WSkPzF3KxHc$B5yd;cr#7~(tFvH~S|lhKKm=WUL2lLFCBhdHeVMDgYHrzWRVn3w-HI=?811B^V^;Xy>J=u%QC%DNCxmO7>(4J$g&eOAj@h~xltlUEH&-udt=$A5EfkyR7`-`=s>SLYDa{y%D-YdZuPLQyR)5@KO|Vrp^bs2xE_6NsTD%A9YDs?recwiVm(ng;i2+8;5O%+)E1-<oPxfFCI9*91Jdlbi&t$d90w$f?a05=M!pI|Mv>;Kn!+QVeOd_*ut{xe1Kj0_{wvdu}ENk|Pj~^NAZA)IZ9;i(cy^{JHf1*5DM44R#R5xW~Bl=s84X?Q=zTL^E96jD=9p|{E@@D_pgh&41t`aN2R*I`=48Bbi#I>l$L!Sz4Y={AQyS3~>%kG1NTdagny(^R>_>mwa3uPFh3pxxO$ii)}=D=CbEh-qDxD<{VyfgxqnnOJqY9(hinoIx=Lxt07wcQGytQ*(ditvyNi;jBW=z-(7+_G*NY_Uk1LH%^S2&;4W*2NN()~o>1O?LLA@W;RD*!zH3Kue0?ZR4YwkPLP>dqQi+7|FBxe+_$Dl9PTnvAS?b10`y>wo^^;iaNz=786lyRGY$`W5O_-1EyoJTo^}?603Ej-{iSZP8nRzD@UPj4P072#<wjeEz@2hlDO2qJTL{C>T=kfxwo|<pxlmN3$w<$nKR;#EGAIY;07rR6xig8Z#Pk8)xCts8WB3Bo@6_wJBtxJz+yl8=dj8;y9%B6hm55s)mOt&#PA>NCbGk;*e4#a0wX&M=C$v_KK_yh0)AS1VDO{FOyS3i0z%_Rpj&VP#O7y&&LwAE`j++k21fN8oSI~3_a+pe>aBa06Dd)JC<<`>!)eFG1ejf^O3VV>UJuN?*DnWyp7*Z_dpC$pNOHAo3;c=p+!kI1sDxRYHWFmr%>&Shz5M8NA^o#W-Ft{n4$0-3R;eC(=|5|p0zQXiu%RFw&?wc+cSTN*<pW}x)^2q>1Mn(x>_5b9=Y-&<#+XT#@S{n|Ot}4i7k(34JTh=7)qb(V(waiZs*h-8by*$47*q7(GVn;OZ&bgACXSJZULvKYu;fm}@k`A^0>sT;i2VG($AOJpS$HggxUvic6~*-w1`Dm}ZtwY#CoV4%oFL%Grx@oxV~1EKVYSF}bS-2*^aAf>mCK7#X3r82o7i_n^~R7)sc=U3)~o`ts~)RBZgqiNQZO&w!lTOV$rZ*2S3F72!2-Ydv#Bod;k(%2Cl)Hdd3WoPwmd+_TOgB<lO>(F>XMzeD0H?q<^IH24+nEW3*G}?U9D#+P9RR$S6^bRi4!)yOm;wkM-l6Nl0Fi;Ae9vt$EWHw+*qm8A>45`5MmMLUsqC3U3X`B%ncPm$Q+o6=ub|N(5;||MDbLMjnI0dhvqv9ulmq~UOQy}z8_^<pa+;AXH(Kf?YZQ5!FiITs;E$>LfhMH98yx%a-vF@ReaY2cBzlAZ**Q&t|2)}Br*Ep8}h{R$U`yPKFxrOkLlfeD`UDOR6?LhiA{VuXkBlv7_vBWKM$r(=aSt8B{=iNZ2L$47Lf(cg(7Wo?0;tDG1#{$61<@>JmJ59E>{U-R0odB4yEMdS)~@z2Nl#_lugp?l(20tS~m*HmNBJSpQVC|rIV^4y;ops^Qldp(DTk#n4|1gb5vTj@xsyI7AJr{z%J}P$~W9nzIfsEE5D$60T{Z*(#%@oG6zD|kf$fu%{u#fmjV~N=hL^02qr<_CUyfG7jdu&yl%@=&f=oyC^9Juf?B1dpystL4|-tP(`IoNMkQ6D6S+oG?vcpsf|l^;KP366$$s{1o_h522JKdy1IyEP=>0}_3ZjL=Tnje6aMoKERqAq{O4YpDt1GF})rN+)$gnkIXqsD6RreSORRwoUY@L}>b%IB&8(@ZwWjaErb`h;@6vIF;u`#mj>Bw|KYgIYVAzjf+8Y5}^nARm+6Cr16)p%$)JhWm4XrHT6T#jOfkqkK^{yiXk1If-28<))gjIZ1XO+sn{(~*2j3Zq>Pbn*6bS;;dwD-X3ccjV^GiR{b*0vsY14Y*z56iMR^AGW*xOwf<KA<4$ci)>gF+{I~<->ri#?}!BmaYyiRLSd0`C2dI*1>$Pwq>q+@RBJ2+tR<;fL=eV~+wb}fRJr+vx(#U>YmAG^S{e2f?QyRv1jng}qBMny`QE+2%=k2#<m*6-1AJgT(dtx>7sox3yDHs}nfq9Vp?C#0RO>>N?=z`Ro8C@;@nU+0-`q7}Wci;W;SZhYo}S3z{Fg62T49srf$r|%<~X?EZ<A$ne{($Ie@r%||KAkUaFzXI46%1Rg2ttxgX=T>0r=-lD+cHGV{a{+83O1oEVD%^#3WVN{;Dp`kdz-7BPAogBzS9x<<3_t3ykyPM3jYH;jRjc2}68Ko1ZOSgvY@(DR`^S>eT;YBV{59>c}7$_EB5nW>@^p;wI~<=!EoLkjgTClt%g7Rc;^8?rlbj<wN1$*F(SU1U~H5`~hvAqp6lF4s{TY@k2-{NsVX<5UT@w`$PS{X3L<_eSK0JA`Onf=(T;23yfl;(H(S&9@sS-9K07IY^uZOXMFIVTo~0a<4*_k@gZe3E+GkW>;mwXgwb3FU-eMaN%vu$?z-GG_k;OW$swa9QYx<xQvP+6m@g)>$d{q^HHbS2ISL11I$c)QE>uJ5o;L-|syVp<?Nll=fI#FPxbIQAL#;Oq%a>=cU8W>ZK>5qdCg}3(gB^#rN<EX(gnLJ?vAohC^~dG{UKei?_)uPeb0NX(U&zGzr?9j4%VPCUCC}v~2q!ud+5xwK8{qZNw(gMS?E)zCd(fJ$%=E0}h0BDrLf`zLD}|#yDs9Q<I}PHN(JRQG7}gZ0G45c)O8mI~XN%!c?7U{At4?Gr3<RmAFi}Kp6+W?^`Qy?NRe9<I%~|xT7Nx2k%<=|d)_h1KQBGK>8c2?dY7_D$f`zeFla|&zKr}Bc2-ANkE6~u|oXABUfV2jHNVWBuWULN&>L|ky`e|f$e8<<?=S~91BOQF##cf11bJ$dT7sD0WN0{*UbQT<U_A-eH^=aZSP<tdRYo>v=YhJ0wM;oziT=qYhpiXLON$r+6K}`V@aaM5h><!YWy6t#<m;T-Eecr2>q9gZ}EJDPge3k&b1|_C+*HrvNMJZR6hFyOPGX#N+|1Oh{d1fb*T_yQ}41xQ+x`nyHgDb8bkj#U4)bl@zo93s`?`yMqO;2dY<{q{L)tCw2+J!$Op@!VN+eqJIx%B06n-NuIL@r-~`hd_%z&F2Suo+lIa6EU;^_c{;(Ui0fQ$P+<0Pr7gsaXC{Zx4BZiL~bRn5}>8GY3}Bp0j-x86?jQ)1S`u^lAHW^bta_bPy6s=OF!|KY1CAJHS2G4jddLKHmy&Y-GX?b}JGBXflQ_31iZMD9JdyKFp;dKp^ZmA^vur#>K7VO>FZi<oXC9`(fP?U|Coe)}__edJz@XjGewoNw;4w?*v<kucUTZ8*`aE%AxF3y8aTff#&22A2k@rn4t~Ecw%R?mrmefqr{;=Y7GNF5cspv6`2gt&hUU4GZwu7%~p;d?4pv;07EZZqQP9TPR&g(Wo->u)QDsN0XN2TUc5n$h!cE79;r@5$8gkFyj)FDWT4cQ(7@pGV_j*o0T?*tHZ)<0g~~l|;?QEbt?MxAuzp5Qel^7b2itimw!h{EWGm!@#6KM;Hx)>WGXE`fqs9}cF|=MYS$+@6k*+A7Z0)f~$D!~oZe(%~{3KM~zfAq`9~|Zl?z2bF<Z0;8Xy8f(v@FE-*SREw?D2+AUXKhM9<LzxQt!TKeoh1Zor52RVC7+j6c3?rqBwb26KtezI?P3tMaA{dHcYh8Sg+~IQ<mZ-su1jTvuxW<UmITU04?#VT~m+m4(Pp(yK?CIDj1c}(*xEzh;9Bx!Y`}$fD%*MdlhR>k*J=)i#bk+ea|eAraWK}M}*<xSF&3=yQ^#e<xkvc>~e{cac&ytaqo2rXi_P&<Hj#_gEWvSg!>_K*&9gNTC4W0JHX+f_SE2?q%#Y8;UY!W8>Ac~XSBIXPG~TY6N+zN>;fWs*2~rt+m>-V*r39|aQ@j=2ZB#05MBzWM%{|BLxi+-I&!y+P;3O|nlxPmCvl<A(!Ht~<H7o}f)pxS5*drX;_;xnZBTI6gUki83|VoyqI)ZjQTb+TmE?<#(km(9FgH-Z<{P626`}m<l)=5(j>al=M%%Jqqe0%VE4O#bh)`cd`=W^FW<FM1ls78wn-=;C46^*#Bz-lW7%$3H7dVwucFe2)SIp9-H>||!0J1((5rXOmxJt<ksD)lR(IGplM$_iuY1m!23_m7jEBa1%3J2<vMj9rNca;kBjV&`3+{=9Ti45YF8Q-rSklEy1--v~PZubP+<@+`&Zgd1~)qWf}1XEdlTt(38vM}Tdl+E@LEvpS;T{v*1GII7LAr1LbegcU^tswRYgy;agY|<m=K?zjki+&>)g8m-Gaq90Sziu*{{|hkI4k1n?b4sfcZbrQ!$qGB_SPUTw4>BQL+`4fQVGTCoNePBs!>K?DhWYf1gO@juH0goBK@gU1CfYl4=25R)LRi*7C52!Ga29emX$;i74mrrA@TUGQkyr0mnUdW|LLOq4qjiq?-vZ+V(H4YU01b8l>~e9ryk|Rh*n-@F=M+gsea1raEI(n`iRz_cucE3o3|`Swi))weEV8JLs_do13hUF0;+k9&3O<%;Gce&9sc%J-d(LJnZFd>76}0hPQ^XKnCl1dNeUp<Cb^jyA$>#&qioe;(aYG!^cL|%_Sm_e=nbX5H*(LyNZRqhRnc#lr{a9PeYyl=u9SalzMSTi#h|S!W?SpXA<Ifu?wxRih8O3K61;y&B*wY`^c<KA7S8*<w?>-B!ji+StI-M>HNw4U#cFXgA)9mEN(}-jqd4U!##McqqgpG`S;|}e<5W-&cw4uMG5vKyVO1hQurv25H#|Oh%@ovCe$}4A=n00%rP{es-=BojT_LH=8I6BYp(Ke0WhBmxgrFl?205B#txnIMj94X$tql@X7^t;4!)nHjoa&ZghnXoWWPI%xgl%v94@bROrCXEPY7i_ZKB{^DR?Q!H(*f;mDB+dDlK4jEIblFfAHo)}2)7T5jy&Z~B*j_vmZ9aPj$J5vvS-9>bInA&Sa~fq<513VW0T9awdITrw^k&Jb3k+d9mv|_ICFqTgQLyn~PW!pHQ)j-H`Pg8C3v@7|Dv)s@P{pg_tj-*){oDSqb@wr#TcFWWuGx-swQkOA(_kMv5n+8p#tW+IbV_bF1$-^Ce0Ht&ppPR73;Xv4h8H^dN+`*pou0{pa4+v9VC>oKMEim_yyw@v7o2y#_S=}4KYmE+sq4GUEzDMPnf%_69qiqve~YR1Z-bpNh>zt(>#4m%2pRQMXo~R@$c#k<m;~S!W?r(`0_IvBMN}kT#nXlr?O!f1LU^2)xBW#;jOTu%#otomF;*?XT&T_AS&4?npdEv5mEu{^D;B8+1f~EUe*<C{DBIdpq>NyIhak&D2S`+bOc^J$>U$@zCiQH7hhQ4C20I2V*9|^fHk@fk@^J}h&>G4@8QYl3de0J`f(W2W;uIp(fUSksm4qrQ=MfDut^=H@6Bz8ytDFRDJZV%+v~hbfrTZzsaLDo0u&5F#2=4W%Y%R+e7)JD<>dTPT%7dZl!Pe+)^BD*UPyS2Dnuh<}8e!LxjSM4OUj6VVS;x)g4gEhcuFL?4lL*8qrUqm1iau3aDo|7i(?oQDD9+=vKELt7RxQYvLBwXw6IjPe#^)Ce7JDs_0|W_EyxabbmNWhIDcUeR)oXB2^2cdCXv3F*xzB6n<ztMxdOirk$m0P9l3f1X6gh2>H2*8_7Lpe+cj5{vvbkyn_)ko>l#EG|-dQ{Ji$7dL8O6N@DKZt=UR%WToa2U4VfUoYhSSDFR|WsSnyg=wO`|uV$EnBByb4|9^L?PK6U69hXW-kMK=lUxK48-!al&acB?P2ps7ksh??mGSS{12z8DBd<S9O`L$MbWLd6aKX4VXU+NPrs%mFNfv+EAhnvlHM#eFJWnTEap(M2SI3ZYnaR!o9&*)q}oh4HvCh7O-98JEd>Zsl9hpfxrt%beLqH(c>>8X5N>`nk`yeuGN`15P)Y_2&(*4=(CMX+egC@3#^~|nbOcCF}oDuWTsTxwaUY-<z3T`?JFE>0{}XnaM*Givh;L@YJ&F)1v|mf`&a<W8O>Z5@K#F&jVOIxO)Tk!0kw_b=Ady_h53W*7py~bZzQqBHSUaW>H@HX7t!|=8vz`1wQQUpf=rapp!onTcB7U(aaXJ{R5A4<OHFo3qNql(H!`Dnnl=t!1~AQXX1>Boh|#urWJ@D)nTgJ<u3dc)<M08-A;xi90~K{LgKn67{Ve<ke_i%TOWIH%pr%;}b0<myO`w>P!_*m<60Pyp7#w4pK6s3MtL3c*)`UVzxTxH_XuhO4c+1<G{m03AyB?&}b+h2(k4$af3(iq}gA}O;Oj-A`lX7DuV;odd6kd%Y>yH#kjA#l5-6`&}=8XV4Y==idk$10ItMn=7seWY;5*<x8EEU=Am`|zGqJd-5Hwj*!5NSsN&O1{>XT607aANp3@PcV$>~Ho2w1O;n8Yh4!pUdq|byEaV-M3kGuIk4Vr}HFK+X4&|g$v(J)UhyI;0bfXZrFuo<|Fz?UMB#tGtIFrK<up-^wGdV{@NI}v5$?-wLU#hXF(Y&IZVJsj?9ce8P6iqCItehXFNk<e+In0U#|AqqC?csOg5kl0@W}GRiGgsTzX@4D-XWd%W8G~?>M7+HXPT(arLpD^`;_&qOEG;u%m9L&vi00zR%167=i=VIj4$AE%fbZ5fH#%5(-{MZ{2M@Ac<+`Lh}wCJ)Nt9&C!5~ys!myG+qEYI|yL@Yhs|{^(1rhp2?IUHks|sgtTN6;Aun*BeAAN)IcYh05y#Io;Y&+a^Gqbs^*OIM#<qd`p4&)TkmT_F=EbXB%ra$V2AKen5sp!+V|neI0rcd;fR)de}hN`=Ue@k%7}WxK*kmnvD*R&bO#>-u{f_L6SL}^?APMKx||t$mRKd^5@7pu57*NP9dR)2O0DQx4V>IsI5*yHf!HCaJ?Y$oI;8S-z}aWrySYxAYRNDvGDjg*@oC!dn!qXStYVLI5;+N+d#1?j6k{NG%^yIXpt66v(>?c2ff_^~tcRpE+*Nw{`3uW8Zy?Vog;(rRJ0aQL!=)aGf@FT(+8DXqe+AcJCA?B$JVyUnWbGYIH+qu#$-uD}K}(4retj_|5$HxKehNq~iTv6@CRY`@E)BcrIIIiFvlKg0DNugwQbO}TA!=Q@FW82}q{>evL2$x}X-(Zom(iFvq*^A{%aX*-Z9xym7H565(ep1RgnlT|$f$lPz-&%gB%7&@ls=fI($rUy8nWI!{Yg0*GTEVV190xG^;)6OsZ_JU<`3`x|2Cuxrp@!%51H4Oz~}eYMkG}@!$FhS#tQ(^Oz&&{YYAtjK^$cq^%_%_mw<WkPVDx#PVL|xIvhmIHBG#?+ULx{F35Tr<DSyr^yE{W1w5V%eXt|_LWn}q@40N4U(T-6o?^h@;pk10jju!!w%6`8dqf#b&z|suT>!jpQH^n5(qbRsthSI1P5v@Fj>LzNxk&@Z6-W#$m$+k_4<D81HOp+@s?S9f3dc$Ae)v+bra5P31|1}7NWF9C&L)4YwYH-&%F<X~`#^OjC<MNStUA9L>s;p-Dr?w@JMZQyH1#l3rVUTpTQl6U%O*TCWyx_6BV^ljM{QDsjrb8yw%yb$tid6n33!j~GHHh0k~iybwGbr=pEqsd*n%u&IegQdkm(B!8>i0G7!TZ3T}s@st)_5`oDe8d5pDWr!ZD>`!JsbX*Wt=+Ickn{jZmR*SFde}uJA{e+N0A6651-A)9>(pL&Z$6q{SGr!kFJm$@rj^JDM7T%_haEh#HGxrrW5f1Z`URh@B^Fl`cK*5|V7V0shx!PLmjOTb~5B*h3ALGz7#^MiuZp+w0}};5`eGzh-=T>1W_JXsqe)*5)Qq<I3XENT-mR^w(9NUkrZQ7x5V(7s3YmpxEN%l~BGxC`>?V+}SgFPQ!`;X2xlZG*?q9)~4WzA2FK+k1H=bfLC?%VrI@T*DQ>~ZxfF}qzEYia!@8;f`)v>$eIR!cir(!?(Id6Z5Ga{)zcRZlZaiG6e6XGM-K1EeyFeskT#42B(DY1jC>P|_ab|Ss*@0}vgQoR7G{K!)PobCvOwOl>NSo$%vb)hW`LvN?d}kD9!AV1l!;CuH^HPXb*G3<i<<X&!z}?it)U8*2$SV7&doIn7$Kx&>s*Rx9~RAN@kyBAW+Uc#xXp;X3Z+GJX!vD`M-%k%?hA*=5><{l3$`P1N2?w0*%K{w(~Ku~!Nh)NH!^`N)fvT%xOE=*p20*?Sdp35u{Mrh>+TpIHZA0i9n(6ViL%EHqC>gLDOa=M^HI6}vIj_)M)ecGZjGL+0Bfe&`kix7>rVo`?)={*J4hcU7_)q5E*ms|(#je_sehaT!xv@b#^x}BTr9SI=d5!NNbHc*O0rQLoRsSLbO`JS<TXNQkhzSMKqjL<@R|*W?U<Z<rx~@Q#+;(H5=90D7&9ZcZH>iC_)oqR^9ca*mFMBP+=%xCU+zHQ`f`JC=oXX8A#CkU$g<cc4?(F{5nMobS2$%66@pKGfpyNW#0mW3PD=^>q`{gi3#@r2Y-7eY;Z+FD5nC4r-#tn`gRcBAj*_}d)z1wd(ArCngqU$^@>35=atsZ>fuOzY|1p+M-HJ99E(M?6>#CLPEl7vOn2Fms1&)s@oW!&}wJHy*zvmEwniLzp+LOx(w@q7>sY}F#9m>i~S}RtY^Tz2ikRJAR@;iD5p@v{s!aL1gUdHMb&f2HT{8@<Kg@4ynnywpaUb3Wp9+4urIs;Vi?zhRIRnz;)=n8xKUD<UGxOlp*vAoZ}e_ZhECGi%Y+r{I6=rmZqe6nB&0~ILjw$SSvZrL3e&}RbsPDV!YMjzctHyA4vVV0YVq#CUKZ%~aLWYVehAXm$zgEmb<TZAcxRINM*@TjMfEw)%VS5lOdM5;Vl>n%Z_koWVD4bq>isX1D{f2FGF1tOjS_BzjWM3DkvG`p2JmyxSo(GP&F#|v}kRJ1H)Q#d0(YDMhY90>_zQqE+oYCU?m`u)Oqb|h0II`h44o1h2wU#Y5cgx|KD6kHX(3`5LS4l^7p-(u3ZV(=II!@>b~!FAv7;hq7IbFLZ3EBX_&za$km%Mqy<y4=-0FD3Y&$-iz)K-<d$2gNNYE*4937xLqXy)4(t(X{JGCHJCXY5blPLkrxNyD5LLpv-+b1u?F2j*q3UF4bMh+MPC}oqTaJKf|YC>yJRk)1`45X*(q~U-yA#h5~$Bn`)Pq9aYhw=6&e(to?bMkiw=HS*lG!$;u;1X$gpN0=&`$=faM0e4mkyi`nGjj>h$L4l>u9xT2^&n55!w!KfdtSCBm^9-&s(#?(&^CPX@>!q6e{{Sxb#U&YD3cH19>QM;@y2$5DbET?NY1ndX}FwU-xi~K}J;GrWzuxc$P6PgDWdotU|rxP7?ZbF!?pJbjXMoclR<JNO}_MMRqsSB~%gifH!CT#_b2+dUJYZLXnl5=K2O?!Lg0Y$1sE{q{hNr`@a9r8c3PkJ&-FiX;Dohf~q!WAp?QLBuW^mjIAD9r5;7cnq)P>MYb0$oMbG|`$QiOZ+p&iUq_b1@@m<ib)2sD0(Bjh}Ajlj&HS17=>m7H?aL88{z3lifB$a46luMVT<Cdol`OpK?y~M4FEn!RhUvuTfY>owARxQTT40ifVkX%4EYDhJ~xYj16p<FSyGvrFZki)W<UwDM~$xA<<shiv<UzU?pnPYIZSx|6<<pd;M+)#<Za<Gjy?Yq&RQEZC}=GOX2%yvr<&bC}W<?YTFqp6eTk)hX*REhz*t@U6!|yAVZnYNh(@l-gzDZ4GZBJ12az5U5=h{#W-{Z7eeROt7JT@8m|p#PC=q<$}9b-Xz)nJ*U<DC^)$*tK9{`&-T~3kM`n3y0jVIzY$9o_4+e{6W<EU<5eQ-&ZKx-~l>pfr2z@-{yTrYlq{*6Hcjq=2EYvuHy=z?(wdmtiDVa)ZceMcQr??O!(c-?RRGW~OQCuf$k<rfmt>qNYqCOD{`j&h{nqf+!DhL5?y8pxnB-l(()93$_f7-szb#k}O9oQY-#bmD@YkZb<T0Ao8IRZlIfDGOX^{Wrq5^1q!Q37HNBkw+BgwyhJnhB<?z~8f(2mV9{C<i|8n4Uh2z5^e3dVW?#h-qDjnzz>s`5KkCEn_l=s9pM?Pr*^L4JMcF1zETmYn2xFbxL_$K`e?_sqS{Oc@uN?9XSKl&r5H{CzBIvk1bK%RNcu#P80*wYoc_anQ3HO+fmUy@M+%6^}e6Kt^*vFq3E?Bz@SNL>mz#O`C^t=caxy}Osk@Jq|8chtHmlAnzx%|>EM66QpD}r{xYE4yWJ71AVr4!sdSL#*#)%Tbl-s=mmc&Bd}aVBN-gIIY~F6#{(?1vMgtD?jrl07vWQ^-mC7)*7>{fV<8_7{xIu+Mx9Z0}!$nuzE$p3cM6Ok<xH4s9d2(tUrxl+J7!?s1GbMtRjYU^!&ZVYgh7Kefbpbb~2o*s!x($1;gq$%z@T7v}sb=mKfq4ydhc(_b(BjVR`?N)%;-GPEt=h;+lEVc29)WD|Hn22BNQoi@?`p^Bwq?&csFhzlG94p{xKzv~0`H>#`@9fZX<zuJ<rMpoKC?!fB@%RxJST}N?yd>qGkH7z8)q3qA4}53ev!m9`e6$-Tao3`{K!3Kx(aOVkCZQ8->Z8T0Y7Ppm5auesjZ)4_g9(vy*XN-GwDAD)iRf6EElMHaQMWZG1@B->?jPR2dkq5g{RG{ruDiY8_!NHc=nJ5{Ash%?RLg>J()XMWMT?NYp4sM-$OUYaZVM{$|v`>iK_e~Yox2`kR)*V6z$KkT!Kkd&Frswc(;$-T}R*@g6g(25Z6fO>X?t;IZO_q$@NHU)#M1PNU{F<p~^`pNf^D(=oUP8^*qE2U!fv|$IL-y=|T6AJU{0JpIQX;DWg?eru**<2s5>VM!H0B1h;t{ta;hgJ!QK9-2HBI5K6Np+TlmCqOS?7+Ma%Cub^cqvAfKFuI=dYewo!!75`x))IklM(@2Q_VAz*z7tNeh5BzFsLA-QZ`QF}B^PwQALZEoC2gD%(8HTy?7>ww@{A_C?)Z*F41=GA1mh1M2jU5|(fpa&bt_A|=mC{z$i}yua(9zn&x!4MaIsg8H)~$4-$W*C}NB3?%rCL43C@4RWph~wm6$~_SZ$Oc?ZG=Vhy;S5z_7WxR$uf^XY@LPtLoK1-v|^>~Mva}_pdHkhpJ|s6wV+r+zdoAEkVjL1PddTe!!`U{X@~TJR%V1KaQR=94HN%K3%d64!BI}8!K1?`2U+Aqo_XOx;{g<OjIr8Vaq?X<J)Iv5a9otD_ikojU{(wCYLdpeX1n0FqS1V-e3XTu1xweLZ@f#qNqdQGpTYfs8q1i6T#oY~VF&tv%MP=~P#P)|F=buZ^+YaW6mRGC=eAQ{PG_yoJ+#yI)iQzVnSH=7k)r<*dYz_e1mnN?PjAi;B|I*bU>PySQYTwzsSv~v4g2APglU9cE-N6VSc$1)2~~JEsMvQbv|A-w7fA!BFkGTkl18mrpiwYK3uPZVR{qyLFNpXKe5|u4EC*P|if28oh*tf8!K_X<!2+Wo)yL1k@!NDmQkQ28%>qE)K>5wwi$DP&^#zWRkn5Tfwh|?JeW_o5OfT2-WG?PVM4)e1Xpeuqvl&`xbJ6c4&|Zl9lh2Kh5b*z>>{e;q8Lv0kE%+0*83jZ?POxzWQKiT?NC3BN8{YjMa<Y}a^YR)j8&`qVcj~73wAJ<)PLHCx5mYp8l{8n7_dJvQk&c3M*0qL6YouAQ78?}3)+~w5iYHsaTx3@7=1IK(d!9to9lM1TqZVnLm>!iL>u#W=I;WC2wSVp*$?S}Fyqi@w!bWUa7epciI}wu;N6!KwBSIp!pB<#rmO{j4XC-oDHXm(5+UOAEY&}7#cn2zBdjtkrx&3x_$pM|<4Q6!qu2@Z0jO=&6*MH||$3G)0wv?D|Os@b~;QtIH$DJ`3InvvcG_9*MZhB{=7uw37Szb5tH*n8T1;VV-TP-^vVFWHi&dd$kEvrhTAdW`cPhzg7XUkh(n$Mpf#J+yxKARU$cZ6U=aD&1EI;Qgwg+s9C*xyDyU4W=Aod2Re_E2`=CE6;RgTECfhKbn?p|mYjjY?9Vy8Wid5+qQmv4E573q|QW<2rF?5uaqL;EPBLF0F&KdM`(V39=`^x1{ecD?z;g)T-skN=?vk_8r-mBVOj4eGx=`^T8bh=R?ZifYByqwTIO2HLl+FE&9h|5IQRm_|10cVqhiL9J<K0Er>+w8T48Z{&ndMWY(|q0I2-M|HuSqDu$}H=8HV7AR+r#uC!dU{|8iwM_-xrshasZ_g)!bh7AiAiM6!_-14-ym-RL=5G_W(n=yCNOP2FIM=?aB42oi1B`C%o>ma~1eiIm_6e(#B`<ov&zb2r&PR#P$Rp(nemIjwI?&kO0>&Uf*(eca&K9_~++os3)wU|+c$F_LDf1VyiKuJxKxz2+@%97D<c=Rpa9@{a;f3BldYrm<K;6fWlC)F$xjKpS;r_(Yi@Q$Sq8*%I26nq6d*760NRM>H>G5j)YN%WRGj^W1|Ss}VuD1#}=_YM#MtWx5ar#(b}N!mGk*y(sRfaYVN70h^P3;FAYH1@vA?oNzh4zfoZp#8)cwk+jK)xoWWDoG-+p#!C>)@H>Z@N>%MHvr1>eMYr`SFfU7&2yew!MACz*;3yeT_5Z80FH1RJ4aAd;Y%u{9n8yl4^<=t=DJ!#&kT}r00hpHn*I-Njogrr&y=-bxsn;~2IU@cr(xz%iaY7eaDA25jQSF=>LI`)N5c(l%L)hsU(G{XxJ1lM^6K1@>&Z_0$2K?*K|jK6oiXH~;JoAoOBuRi&n^~+qQ|-vwmDsNLF%!JQ3de>_ME=*h)6FATlRU1mo_&mjGfiIdZ^Aq&NSInV3a<Ghw&OI)x~oMZ!YQECN^f)>Kc+P|IMI9M4&68b8iLcIR~Ln)slBXIQ}EEh9cH=_~#%QV;5%iP^~*0%o`}*3Vp<}%2-xGf;nk%-kTbVk*fpkB|Tq!Ld(2gtCqD(r|xPKtgR@7EdqZYb_)g2Uh&AR22%XQw?x$yZ6T*ltIs^Orxr(3=By@t>b1Hynv^9PMWT=-JzIRJGX)>y%km$E9=ikCys4Lr-d=`ouqaLz_6UvgD*pV596L~XF=%L3|62JqDiwOThY_!6dDfV?n5Yv8M3$30L%4N_@4elqc>FhC(j;g@R(b~_B>v;vP0xwH@vq$6iI61_rPKV3xjHFwS~{H|VaO!3^d|BV+5^hNs8S4P6dgB`3dy^+czyWT_&f(z8~|8rOLD^SFR#44`YaKbf2ClzHzP&OJ8N5XTmKpJ&f#~+&!Eg=LsL$514!?(f^G&-zGO3bZaiz3$8!aPLwWcr{>&Uf8;zbdD+2eoI6HF3TL*JTgMQ=&PJdmD6wq@soot{elgcgR+=JPez!0lMC6LCm-P#KJpjy7<cX5VQlS{?PEpG=APaY}S$%P1BE?NkiQDbSK69&4sY~D}6q(B$K9<DQwV~dk4-YlDyq$h8FQDy*0$d8|Fmomf@ijZGEpsH+gR&PDmAG;?&i0{KY;-|fX(c*f5v<>GJemzIee8c+9>zhHp!gOCu4>oVmBYz1I2!og{q>aA#GX5+|x1z7ThZ}%fs+c|nx6L1B=B%Ui&e@e>T~dm(5KmYcv8*g|lp4vCwIB-qjDTA9d<qv1UxssB)F0!e#;Y<cPM=R-nq1oXRVh#>yksSiZM^_G7>sA3Wwt=ZAR#Fr{cbX5_Wgz#YCom^|NKqge--^I523#j4cP=Ysjp6%#3u@s;sO!{ee8cl`qy##g47NEgO;@0?_E=e38sjhBl_`6J&>FXo~p9Ur#zMs1aKpI@}T4uBlznuIL{NXFH&jQxzdusx#;EdOE~>X_^`TqouUM%vcc~F2C)}8F#l7a`WgZZXZ5m1_SIF8*{Hi;<xdezt1F^XZd;5=almgS&R<9Gncds8o706^B(hpxc?P~)f<A>9J36I<8RAmT7FRDxgwFWih|&S@keV`hT)y|tM`65}GDdx6+4@4Yj$&v2q@e)_VN`P;d84?;H?o$tjOZu>cqVv8uj=d!QRCH^5H1nvU|}Tyv#Sr~_6qAjZW!>#ZP+R&4E%awDn@+}076MoyPYs`NIp)L$n=(jH(2BOk8}j_4=0ihil$1k8&9;R_&q%X0f%TlAd4o7*Y%&G=xOvE1~MU{grOLg;~C1j!S=z=5LCi8JpnKL&j`y8cbRcpUT}wlKqruu6j%o)w6FA;9rYumJvI(YK$0dI6`i;f#z7CUZWWCn-g0)34Gp9`thO7CrFi^l=s`km3ssl5yWdusPbw(AJpBCj4LJjdK~MT-8-kP0MBKpyON<23DHgh(^`E>T5<e$?RaljY+4h+b-nfJ*@P@(d`wOK(RY*P=NCC>2K9>RkS!$)iip26Pz74=|jW<CZRwlRDOlY4X-HR!XE;I=jy={LC5l_a+SAv-3y#&UoZBoa0z11UR&N5a5zf=Mc=>T=N>PzN5xzR5pP87G(G@TtK5M44^G-iD3EnO`vTf|gjJtFjdCMk^ZarjFK7E_$|+K`Q}idkTQS@CWy%m<VLCXePgxI9^0on{B|#v$__`veeKsZPtaMKMp@(<9%&%6C^$KP?B@_*0%k6aR#s=5HImc3Ckc;QqU}Ri!~}#nsLOFc;oiMK8NDE)QI1>lH+K-fNu_<VnR1!}AUI^qeI)ORtYLb@j`UA=6WaP$=^6tO+0tkX*3-KH4q?`Y#d?*W?oQ?vxz#7{T#bCo`eTirnsWAaBGR6O+i$cP9@v`<~jhu*^|?Mvsx(c$mh(UxO{1xgvQf*EO>JI5hESV_@n198Jo|T|!lM$=Whg*yulp>V~C>>o95xy}_p`V44wyQYwRm=2>#MbJ>G^;UDy6P8I`~u31c_>L6b<Ig;3MdMqIPlAfl;N%jcQM%;v00Z+#JRRIK?xm!@CKOM<&2X&RRIa*oPOC_3Y$bxc)sh`SiL6G|7K7e`wR6fQHp%i^**>8#tiZ{KhvnMUcg{V|!^A$%s(NZ%2<rp?&>S!iw!_w48O|jI~@RffcXQcBUU1?}xVw9>a$aOW}RI$#gJZfp=%@ns)vkkp)8<`J@lQig5gO6ut*rfBCxh;ZU1&^tSKRqLp3@Hnta)9OeDufQ>HR~>!x$Z1_3Fo!j_>UT=EhOilPuO$0pAxop{A&@8PmFR~n`8p2N5`n)U@%^W2z2}1<F10w;YWZU)+GgmzzC%LP7b$&8cIB|!;n_`Q87>8Hk_h59wJu`G#JpTq99pB&5+-#4?su^2cwI#{0oMAov6_?z1-nI2IUPJVv1a5%+g?*km=2_|1Y--#0)dwXtyqA9;f<P21|J%%4t4uXE@_eA+E=ZW|n2iW{@w6vhBbZyq2&oBVaDjW`nE97Rll}<jY}>m4a{A{|Pg|9x6`+t$(nQzeG4vFnJk4=3TQlo=<WnF`A(3p~AW%JteyiPhjuOSO7pdMLWNUzCC;kBG<k>@~w<Td*7H+_<a_o4I-_e=;~T)u(o?72CMl#Jc%P2DZF<hr6iLMAi02)>HQ>Yr(eIxH#a{QCGQb2U3^cLP@guw$Mn`Y_#d;Pox4APLsL^Ne>Q#LCpHUoBtKSQP#4Uwn<Y2uCX)1!B|<7Pw*pw3W!{x<9<p_GeL~A)IcQD>Wil;Pe(D!oAYIp{u*%N@myz<sK=#!GUyQ)|gNUdgAnZs})bmNaE`=DhsCVuH2uy3!DZ~uEzf8oI>jqRLWe-#BZ`|(aFWT@&>a#wIej!D9rbwymVAtBecJgMQoEE?1gBLM)bMUrjg{WgKSgcLQu|sr)7^(z0oQ<lw#-UmtKmElavc=Ud-)<(L{66Bk#A*ZfJnMje+(X52J3j*Ha&`sz$E5nZqlgeAkEJfH!K5xGUs5&h^{>>47(KmRoJ*g#U`i%|>xa~2sI!Cr_gD%!?EL*#xc`M%hViIG=b-l?3Xo)Ntu&N1QU9b8>jZ>hf^M5!uC*W}IlW*RB%UPz%ZV>6sH}Uo6z)OqGm)aI$jAZs4Qx=Fp}K$#j~$zQd~RBu{B%)outcn1%p(MY!}b0s!96W?_tp9%1tm<VF?gc2%#N#8PJ7bCy_06q*fqLcyKua)jbFY(Jg1V*Cc&acS8|V?g#SS(l9zTgo0EWP7pXC}!FwF(!OW2d?K(Ru3eBj*X5y~t;yA)@-R1b(#_xaMqI)kUfZamLSoBiwaBL5q4)V_nl@t;r#WuB-<s+*;8Hzpt%8v3ZF+L&&`srrs6z4>r4@?rg7TnyhhHh^}I7S&&FnzxEuV*a~X1if;v%E!3Mm4|IW=n$ug<%C49Xu7BD84fQywL_l`q9{=B!hcCb+fB8#mGsgQ+>>m=d>;Ikzh|Bj=^Tg6gWe4wJG@H8@phzkKNG{mm`ZqV5gnQEb;j9YvSB`%@E=IrCHu%3N+U|bT4yUMH_P^YJ71zq&BY?;h(KJ_fiCj{+_|mm{sH!LRW-uE4FPQH3C)+5sMYg97+-5MN)VVX&*)rpXYn2%skoU+<|tRR<Sc$RQN3MQFe6aHe`G~BLQ<_uR$Drx){}zZq2?+;7dGg{XuTrEiio^i@WH}4?2s%P_U9U$fj0K$<;c8pX^}|>nHZHWu)+Gi<<bs>0w>@*t85As#DG5OBGrgOt{={k|xbmfp$b26<{@DHwr&9LZNnHPT4krl(?!oU=#Sl8{B6yg-HYB^&w<SwxTd*N`xTg?hYFafilF2Oo>jjL<-l3>&D>4x+3BRAdy4ot<b<=-UVzIkBOM28umfgD|I3Fbi>#-;Xw)|<6^9;Hprs#LcWu0q+CzVP3MF@8|<7RT)s{7w|a~zJR$`~cqbF~-;)Bw7fp(0QLGTavZ!`s%cAK1>?w#z2-<VU;ozrP>3&gT{h_%>Vm?wBfJp`LwY4qZ)^;3{NHjcPDS_^I;GNe)pb8?qLuil;sayi^56<3+16!V33kS<&{rYZ@Z9oi}pB44?3E@UI!r%qJi2mlpnA}~6H;2C{`v$7e6Z_dcdx*UhMoL5~tOFu$t_K2<;nPs57_eD8TOMtW)G!GBvwCOwV=5dbhekthF)}|he42re=)uUk7*%y2S}Nl3(sDcG#?vB!NvmNF?u3_e4`6se!%I;Nb(~y82I{7mnzVOn;z^_9CRosz=R+`dH+}Fqo&`GK@pu7;>+jM_e{X&uFy;G-VV;B_mlf0cr;F<*SRxNAmDD4)85!W>W1mZj>5?@n8-9L0%!|ZEXI3bK5zL>%Vp%8NrBZkxSP?j7r})09vS!G(6t#;GP~+yvwy_gtKlfQ{Z+*bI>#Ly}>}i!*=4URigbY`+|8z$sn45yq`^ZgW$J!KqQypNiwV>9Nj|;>$oxga*qt^nbq;j5j-azg}a9kT^K0X!OgE*$054QLW9{!<R`r*f?m%<t2mPj)#YTl1DyW2Q_K&)Wv=qj`RU_H9zqS}|{asiumpkbMwz<X!>G=M3NQ@v^5VE7QR+#Al1hmOAU%kdNMt+lHTYoIjFgTnP!Js2srZN><0VJHcWS&7UbDzpf#VB&QJPVU<yN5^liGE@N`)&-;^7<-3D(FkEp`=Y+3h?||#*(gTMNK}`Nvs#KNPPe2x9S{PL<9!uGG5Tr>nSPLhF**k&;cwKYu_RcG`K(OctL2-+NVwn4J4G<5YPp|(<Ji4W#Ctr7Hv>oV#O1I?s!iZwmaj_~%XNND!ZGZ3KFfa!B4~B{=c=+<<_wplX2!3;381M>Y>zjb4U-XqGDq*QUM!Hq0|$4&F#diU3CF4=P{v+d<NVLd@Ae&U_##1d2zptmA;KhBB%0GE8NPm~=|P=K=E3U-L~cy%mPGq>s&ILGo#LEy)$y#Z%@dh@^TvQrPo-XE5=l_l6(I8#^Av(v^p!^Mdl$J0vg89mE|Rayx)0D%?Ls#X*7g!H-2D13pjreQ*AZcR2AEPAv+~LXP||tNNA**Fgq9T%cP`gDpga8no%H{G$P(O&1KrmF)xJxwB9^BPodwTmO5LCg82Ege;1apQ1<X681-i^HhplzHBIm8>kF-dwOFYyBLXs0FDGKbMmC{yI4Y}@F=I=|Y{-kFMYcJyRvd*R&i$HnmLpy-9pL~2^tyvruH2q|V#^u(^?{i3A_rz>B(HSPr$$B6vF%vPq1XuumNh*aRYJSqj@o}H!ITTA+-a0ns1_X*ziWZf9EIlf2O-*lM3|Oe^j>k5XqcZKychS^qc&}P%EVSR4Ta)S|z|hZmYuq|y9pUu)Q6p|P`~8&vbmkPxqT(#i_;3qz7K1#l44Tq*w|$WYN3bcL(DCUzH@B$9-Q@^27l3Q`Ey}=ixy(6AM(X~->4`ULYZ7&di*4z^-$@;gF^uv>Q9&RaLQEO!c0HpE;`FL?O<TV-_>EjQgP*2Mqzjs$s$MhE-AJljNL8-CxLu6%ug*};jevnFdXlq>ntk)8l7j|vZqZ+*bFlDi-nd1?>cY&ccYggTxS6rwIa2L@Eq~qKr&9t7(iM_6<rVL!Z$1}Qcb~)oXMjvELV_UVyAMEOz12{}XhF6UtjKhbGBoF}`4(UTQ=IkFm}yoTy?&b4x6w&?!r5^Bich$HD6MC%mAv)qygn&Bk^U)LKYQT!becq2_MYQNGM0OI*7_Au04qqkknh0N50e6g(!h0K?|;VnalVFxtUgOZq8+&A@t!i)&+jp~msKyDer+$?%T7?kT^)2U8^n%bf{NU}qs+wamF6t$fp8fl_*GO*Hc9{@zW46-_SKr~c$Jw;WO%bc@gf&Q;{EB43p#<-f+)JDc3jg10l4d)2pwPmjU9Z_UTNxvX?r<5l$!)`n%j98XKTd@0bBnyK!DpU?ph<IQTfMN93RmwMa(llb7U%14j^mYG9ah6xn;<u(AA-L;Fh&U%?S;gcUu8$B|&$km2KIrs?OuVxYJNTS4sRIp@cp9@Lm0A+t#ek@9QjgPveP@qUOwk`T0Q*hXgW+KYk!8x;g)0#gm{&FV^Nph&#GvVDU~dn^`C1WP#jZaB~2A(33Gh5Go`<!F|-H5v3QVsNT|~lDJ)cB5*H%rz>o$kP^$TB~>LUwmcm^#umqR#XP?f@+~CV@GTA*i{b{@e@YuHrG?|-1_bpaB?MlXS2Qrp1uuonOp>FInA67!VUHoBCDmgth9l!NpOfei#}#l!@@|HQl!~dhN7*QPMUXQM%Z{(PzyihI@yDil!zpYI$etv2`hSyZf_?d68da*Pj3)3+K%knySPt-3<pAWPFh8FwBy+L<TkB3+N?S~i0UWO>hWPvj42ZX5VmWpl7o$M5nT?I_vKI;gn9k-;PLi?!l6<GCR)ub_W?_~TY^lh?rkeDK1_F|E{BmUs*c4k3XHNH!PDIHNO-PHI+m=?@IY@){r&*l&!nes`T<wVDJSTdM3Ii9fH9Fw$l@ZI*D`N3Nl_c*zoIcDzQgrQv1x#e@VPN44+y6w7L>xZVPV;Us6?&V8@<oF@Z{Fp~^1mtjh_CrWD)-evnm*KsOo<m2*bEZNz5$Rh1i7U5=b2gg=rzpiZbI)7%lHPzSjDJn?O76XCt)aut;TRDl%Ftv=+q$-(XpNv7&v~AxH#TVG~)p!Bg_D+d5LRGpq+n2Q{_lXg_><QK|=r8I9t+9RU~&%p>RbPL?!SMn$a6d%T)RF<w_%dDDiUQ9LW|80)T#bbSjEqwd{<z5Z3wpXHl*nLhc1K{$tYa4C&x$SyZ*;hWfsIf1`Q#A0^Q<qZJY81XE`T=S9KU&BykxXR1KozJ@WQnwK7o61T9P@ulGKKqB6C;ZsDymy`S3B%`F_&ftT&L{EJpMEG!WJIgM5_`Yu3a$Q*02uZO&UUa~XK^a98DqzW|?-_t{x!@@RM;lXU{CWzBUAI%(v{3L}bDP?AvZ?fj4?9<p!aX6f<gHu0B#^O~EBeE-Y;=bBKp<ra$?*Fc2E9amjxPzxvT`4X3QW<FFms$^m4&qkyF!7E8Dm2)x%l>wd7`bZ3^YvntkUGZ(}YwV#yAv%6d<-_K%GPj;}?<^%Yd#8j1lxejK6>y^?SnW8b~epy0EJfpBTOGEK;7=56K{1cV<(OeEJ~EpL&m9AgBx&F-r^0!iE-(PM&IL@dS*EdI6-~l;*DoYLb2{E7#Mho7T}wn2U-!_Nbf;+G=^C9*80vgK%YW>?lLdaM7-y)KMp^v5IRaaSQEB1W~IW8eFEjdpSidwN!%`U}Zum1RcDS+*0dfl0(NB%MUug&YjGNmcW=vbquBxzPmjD(xb%vG_?;admeT-lNKbro$^g!VAH>~Y$5gu13;$i42dv@&db|(2id$+im~=egpm!Cq!vzz3aBW0Oyjb_5z(4*i_F$<o#35opSql7rFI#XUQ&}mgMR`aSUE=o;nV%XrOi2gvTJxwp<G8+kHAr%?QCtsB+xH}Ouu@OmaHrg$DS|*^0I1B3zA%3B0WaKL^r-+0>5a-(L-YQST{LcCh`8QH6!dtgCUnEU0?i6S?&;|uNkdP0z)4SaZHu*VGqZNBDwM7e4d!N#9#d!qy}$dM5P7Pft?5BhN`k?2JZ@J3CqOvy+k*V<IE3dA3rT^&_5Xe2o<Yj@ro4Ez*s*uyMU`X(SVssWDpVzCB6kZ<8F>e#-?kLecZf>4yoF#zSpna%+ho>ZUi_<qOEr}l7ChKrMCjk3H?=dVilo(^Wu9<mK@L$Yl{uS20vba(H;SW?@Wy7>4(vfryt-~hNv$uyI>MeiXOm5tpZv!2(NbvvN<$esWGaCQ}fj$d4jy$!_k5utVU>`{(4iffNDv^r(qkQhKSOiz=bSoaEL_p`?mqnQzwsMwWytM5+$@_E|_18{{g?dHYr}#{^h$aWm(ArVk~5ffaBrbK;bxKg5O#f3ZLE-lZ?<HuMjRwOxDP0zL#w93&ld>!ZUbI8FDJ9s@p!HUAZq(!W``5oGv2faiU_u-?y;5bL<W)rh89*=P2rKf9o01o}S*&((X?p;Ozz#p34k~?wn|j$uv49oQF%)Gn7C#T-@$g-?A56sVkRR6G_~2#lE4}dehP{ya$v&J>Kwp5}dbPZE4fvA<!^X+e%HzVW-Q~s6XTv*wn$wPF27=bG#p1Cn~TlQ_b5GEajRhnqrJa!>ov-ST2OF!RH{0tvLfU<*d!;K{Vo-ZLMw!E5`shIg=`w9Y2W;Wzgu_QlGp!+zBEv6m<e#M9LwFom4?8`-%_EM2|s@2T3uy@cJe9dggD!Xg5x2iwG9xm4<azGL(B`@WmoTw*xaKyrz2>#ez5+rU6-NlDe&!bAm6^i3!%0_i5SeI`uM9Ru>sUwYL_#^IT&j0Phe=yp?ZJ@LasS&W>O#*a=N7M8-}<_j^LQ1FRup7JEz+;zptRl0_WtuP9VGmQ2LWzS|J@a)KfXT16ylbMazy9b2C-hw`uwakvbQ`1ydl5q;V<T@IjUf*3`JWp&Rr1R|H!r1mVhV-+O~c<f4CaRcw?1wysB5KL~Hr4r4w@-i5&BupS1s_7)gX?ZHCRWHtbn>28cvdc0?p$))#<|C|bJCgwdZ*(tq&`AIX+E-J)0464Z-zA81ouI!&SydE0hpMD(3^rQf>S5Bu0t8@iYPteQJyoUv;RWRie=cJ=3^ck9zpE)I{d^D43|vO!w9pwH6%Ohv$8oA?8(n2dWH1fIx)mD*MgTb<s^&KXZ?HU&(|P6;3=L<O+&KJh^?k%r4WU&^*fJKNw29S-Qy;V~*gzgr)?*8H7WcPs;&TK|UTn~g*Gmjq=!klC%jjX7AEwQ(Q5xp8YZX}Nl)r~rl^LE?adj3MuX?cidc0XaMwdn$K7=Mk?lQD53y#B+pSqO^h1P7G|7bHHxfWV}SPcBS$ls3~GN>H1Or*iQnBLgBSNy>>{Fm17(9JS30Dz!o4|^T7ItyWe=d|$g>}}SN-PFp}Wma^*f&SP+2b}orpnk?LM*wnN$Elkb%3y*RpWG|7k3E;G6&b(YQN9`%qN;k6!fADe@!o$Byokt-&IT4UEz53{{e73`T41G?ncNFNfj}=^dsTqu!KLrFx`rT`)!;<pUI90{W~~uWxU4xSmE%OulN<ebB3(dOka&1fcoRPvw4@z5<)CS>N^Sdt;Vz8Uj~Uu)Kn|Effs`mh_-{KxCWjE(wuhdc$MrR7$cusV7Hr}QPCZq}YV#KiIKsn;fl+WlG7o9_5&?|G#sEo8%EFxc!TDnGVx({@)YK@!y=yIujQ*y7Jk#{zn`VMfz7K4wB%H}8Q`_`g<ivb|l*i3ETln68y=xnS({5-UgALDaE54@)_BJkfMS(!$67^6Atnu3J%PnG5OPh5(42&jym#PSSMSv^78Az_nP|CrOgJ;sjv{0Iv*1{Ky!fd1`Se8wok`tad>1Jj)Yfp9@kWNR0h6?FD?`5TSiDP*btbzr<KG-jHrI0=j2@|CX8(t&rrEJ(8xXoY}=0p&$ujTGNQ70YJ!CF=p^0kHHSMt_n_!e1~-0;r&AX>t{V~^Kc@IZvUwgGD&&o^~eu$zj&y1`Iw|Dq%(C^FNV2twmf<oXsHa&iEUUF$zpc1%!ZQ>D*Ez3%iUTDXdw+8d^A|KK&U@vpys#75BVgkJ_T1J|o*6E1tZ@inf+s0Gzz-_@u|Fsko^L{))(6M)-<(Wui#NQ(==dX2PbXt19$iVDQ&F2Lvqh7jFeiwFZy?2jZ7uxb#Bu*o58bJ6!Bm#y8GVccJ?YAcEgRCF`(EF+!!SlL!yQXCSU5_I~r3G#>VgA&&((U(0Fl^k^|6w}!d3&>kg5$k(DAQd;5VR@|(W$&D73Chx%Tqk(p1VuUmG&jl7WOm{9ovDcF5m+SDxC3TVV8B1N-}_A@!VY{4Jc+rTw&M9<?j~8`$)CS|GYN>f*=}ZH3txX$_v&^=Ab=Bui=we|vC|?!_#i{41GP8Wg#9Eo*i;yq6G>r*33jN-0R2}t;ciK;=Tv#5`%%&*kL{=dq-PR`Us{}bQA#D+b({<qC^<>oG^D62He-37#X(!tEzTA6*2Di-@x&jlwRn*T>C6V~0|W>~46OCJB`9-L_5_t0!N~gQK>c5Jvl<R?ytn47F>0_b7IJHM4?XiRI~zroD+(ivEgO)5)Q(N~a&q<SOO{j%*=<5tyVG#V?UTeKmN@l_==q{j8-g)xC*aq2RGNeJ_tbW@;R;D0FsO1jobb0}vS5J1^+^Ftkca4uK1DK`t}_fCJv-t-X$+X#I6H$xLEQ;HNsf4fv0Wl5y)tQO5}tjeC44GnO$H(2-dt`<<$`(-RUXzUfXqT;`_QuXZHK79Gp2bi{fTKD0%HXMP`6DC7epQ!{ON{*UEjK^epJ7x0&ppS4tVWQOZyzXshS21TPFuUTPs3}!WDA}?$xk(5p(kjbmU!$m~$czQTT)Fzz}_vh;e^pF&1#6f>=ZXO4@?mjX(GFHFC=gVcXbXaoJo>^aiZ>o1kez#0PO1!|I7b(s<%lb30GmVpq5(tshUs%7|2KN}xqn{f0hg3|*QSI9;53uJCNuNLJkcbMQSYdDdmzUbI-@4M`b{jmz26o5+rqL~N^TQV0sG#lY2qpnJbca>zz{e4X%#195+yZ88V$KpW2J^CDIg%j-@a1Oa1Z(V8J`IgPj1ZOBjLs42IP)VD_D%*WCbo~lBb|NR07Xm;CoZQsaCjmG=S@rtVk6eUE~e@v%{vUmm2m~BXmizP*182Tl!-^BG#39&^ipH!J~tG*Vyg|!<1SF_gt!gsvdU@DcR(&rK;tt;MMi>bmirkuNZ)PAi9Lx*5^k^Er{vG>GEs3}x2;PZqDl_wEg(vaXOzqZJ#p-lL##?KGg8a_63R#MFf6*Y+e@nuu6r<W&himAO?qV3t)NMmzn*^8`p`G0JG<6yYT$dkrgm6{F8Cvlf?j29w>oMb#Y)sJKD&Zg6zhY#oxKPCC~D{2+0oV@?l*b=zDVjR!w{Z;7zS{{(tsfMP61)wIV>wgR(F6x?bmX(y*Q~M2oD2e2AeZf8hIvruRlys9Av03`_BD!#EaU{Q>lcgoD*Q+6lZ<fXJ70O(1LC>s*v`X_)z=r~^&B54^(hnAjl&TdrbrY#&ghs1F5@HxMeTu!oXLKt2Hvwl;Q(B<pB5M6sU1Qx)B|iAbp?(KvRIB*iXCn?Z;KeN{Q?guRwT|_9p*al&Cab+-t*}ntm>=lpaRkf!0SIy;H?WB($_p0p_gOW8imiH0pxM(5PhG0`n~s#bfK8<97+Ok1Mpj|pVnFQw9YT_Wz?~WZr=1BodU|ogE;rDN=Rh+D(obj%1ts)zA0t5Vlx20OR!Dj>H*~MpNNl)08`;>a27aVv@Yd}xgSyZ8)XA6{vGCEgIkCS|eo}wb0J|*f4fJlYut02-K1$#sClOT<R5_jMA1}}k)$P^dVWkl#7^cu;=-?_6|G7cuYZLG|7@#?&N(6^@!-$<V6<i(Q+by#H9=DW-SoPOL9vl+r6z&O&>)TY&TWm1nn_xt@oJc|5hG2mtBtTC;ax#-(h`9KAt|pr=wQJmO{j|*~SG4Wzfd~Ocl9-nb<$~Ad=0vu&i=VXKoI2X^X@wMi(#1I9@Ef4C;%8(`u_a1P1UM+zLsixK)!y6>5tV@WG6aH0bqjYQ&BT$zfzdG4i>!zaEH?3Euc0C*@f$E1bnhS$Un-dSkZ5=bx>nvIiUcaXt6ZjWC(yXpVY~{ALz?$Lnu0l?7=gH@QUiSLdFFjCDvC8UkNl4N*_97O<te)#@KACGd>$dxc&yyMwXziAwBUai9Ng3!VPu66uV!vwC8-O{qo-#g>I~a&P*!u?e``q^A}A4E9BMXnSKERYI-O7{%t|xjLzWf%RiLJ@V}MWNe{isQbtZPyB5iZ0s^Jy!hvrov@fvWTz|^Fp@^8E5s`qd0B*20o`iw&?r+<!tH+sa5T|V$!#|+TJfn(!<9~ew63@5&?kOAw$z2BkmV1r5C7}E{b{;g{e9#iU+nD86t5L2J?j&SZ=Ma?_l^cis-&9gFeSbC$$B-@0Vlqz^*Q1|@W43%W5Q3i`9f3L`h$Cn}U1g>{R`>mFo19$xlB8X*V7~hVUgV+{9nyvi32@2KKOBZc;O#<nFsiVuk;8EWpI_woCmzKekpo?un83YqA*Zw@&u_9n(LN1-{GYjy!t`+vM@hb)M-ytO~DzobX^0W8p1ZNcuI718GtdiJge4n?@p@3UO>z!v|&LOos3}znZ@Sb8G`h=1bE0#g<JEd)tzAKYn-_q<+qtI%{``yGS1HuxVnlS8^yabGyWNf(nFh4+rKaz~Q3=fsC&>QGsnUZmzt@l*i3VEwlb39+EQ|!2yxDnd(b;?D9VW!K@rOOkC=`Q$87Gl7gL?SBEl{h^Ml;B0-av#Ix8ifycyH^Um@SPzB@{9C;m(QQ2ZeI#30Sbsp-n{eJvy>VCp+<HlwQ8NL(+5~qls1;LMkCb4FvG5V4F7V)GtSvXn$qChrKF3Ntr5Fj*|My?atU5<e2&rXvev+_Zkl{R9Xfi2dDc0L;gKlLS_Q2;)l;v$14z_b<sC9H@RWBdu-RwxYwM9yPx;9X{bb&GXw4D%n)yAxHZ&gP!ug)@4x^Qy2;B;lbYTSn-V0KGbLUBNoIj{Oq`fS$tu<cjh)({DdYiIJu+XYsnt5~EJS|5eK$=p>;GzNLs)<L~Lxs}Z!*?VH^lL=%RSsxD)I07)&rhUbE1n!_Zmn^oSj~H`w-w4`-Nv<uC3=-hIW!}^!HEwZ%J6O1>U6z~4cf?6(r(;HQ%QZbKtxlweokw>yRNqUJ&_?vAF8|<OssZ42<PGwUhVwtnQCz0sew0UH#5~5a#>xKs}HqW`7c5AVOopJII&X>)fiW57==RZujkLhm7Van(sN=JMBY&X&BwmeTF1-ZK+xN2`#m0#Sc3vVcTc1(@FR7p`^+tWS5oM(b0yNJLZdtU4u)9p=GJ4Gv7aj7<}eIu(oNW@Msh$3psko9-s7Vt4EI<p4(Q`S#JPK}-W})9_s!LS3B#~~`%vMB+jvhg+pM+|;FDJ(v_Q*h(nWd*>cjqAA$%4NN1MiNeQx=YK4hUH3)Dx4(yio?EPIrRFdN4ptum0s@qzCwiQi&Rl`-0K?wadoJ8G_i$rO6#T&gqY!3Z$<XT>rQ-fJRbeBqUv|KKS=BuWq&IVWoQEIj`hCDa(%3N4*QoUB{|w%{C)5mGFVi*dDVDJ?S_(>4R4fUH6exbC<(#B|wFW@sYl7ZNCacQ38Y)w1c(1!0IPOh07_=BttH^3zs>7h@iJDuu@TVPb%FRCUUt%bKa{1bI6(%3FRg%23^s9VazlMQ{Qy#-KXS04G@7m)22JmW!T_a(=}tLd3W~g|n$RrT8fV1Ri2h%JrmZU@=@weuo4YX`S9OZSg?B_a=iMRJab9N3dU&mqjT>TmtiSN#Aw^sT*P}pAa_W9&ZF0L}nGQdsH-J4KQ?jlGJTCqZwh&5{~A4o^&$|p!(+lDiz^vt615?xE)m~*m_0h#xqlhk@Yhaa!X89y1N3Oj9m6C9V*9$;Rn=;Pl&o`!@!s0QKRJ0Zk=|)^X}{=tcP?N#@AcXeOF@Ge*Y*{PuRoBR@uLe<OpC7WAtdYl5Fr9ZLMWUejxM;Ha)x_Ly{{B*TYuz@tMU*6yphgf&x&{Dt_i?s-N*2-c60<C8UQ=H566IdHmSGBHsePp#1<}<E6OA-7}Lc-H@>c856{&Nyp%w6UHH!tyhEoV1fBd#(tMlz)x@mK|=`>Qr}%L4@`9!gi_dyHI`bUWX%s}Y`(+=<3pvELBBWq%t@`P@(a3CY6)fbP(FlNZ!*eo{)0pjvg&RTTH`e?PGFhH&iyT9Gumw2jHavg4JUQ4S%c&I1O?$x^0BNX^ZgJ)r_>K4Z3pjlC)~ghNFqLA_wJLey;zdjl0CnSgh*8Dv9DMLA0U6to`<t+B_jBIu5vXU2}h28Nbr(49igNTneY;h2gpwG75Y%vRPegR#*TIV*dtJI^Jz>xvkl5t_{cm;%H<486*s`V6di?ZxRv=`ku4tEIw$G@caA*kuTy6voEF^T%+21&AV0LXVY%LI5_?N^>R-CguX3fn=n4&)1OOopZ7<fAky~jsaHX75lACC<n{t!AnXV|EcHJfmX?$Tr#3cOAAlyv@K4e4xLm?K-q4>lhmJmuO>^bm3Cf97ZfCuL84xyJJDv~Y|OiVD4T;xyYkpI3D6=31P0UC>bC}BaoLm#-!32!4!jbx{5ZbgG&O1gInGc2KNvO22ySZGm)5yM#-W++|5&4WTPJ<jVOOzA2&0`@s8FGEA^$?ti73W5xv$UpCTX1wJlUMIE&m)M6N#(S-CV~TWl-@GC{kVMUk4-I*O`L^C1qiDp0erL4cfvGrn)UyAaW#kXXw{!iW<$#=_Yy|dJpT~A3-teBe0*B8#NN{d)NI}vCq?UCO$L5(+-<l_Y>U3abng&~Ls=&eqR}&|%hp=^EuwLH-X&*#EysRp%%Tt4+1Y+l~LFk15*(?4w>D<(&4TuoBH>czS4JE5OQ6b8z1l<%{P0C8VI1jJ^z0lh90zX%oOHLR!!_N_c7L-qod4d#7NQM#p#CaXD^e>9zihLw66{~zewFz2yAO`6f5BsP);`1WF(WQv)YuQdpr=wJak_d)u4ZuLS1V`wS<lx<KIl$j@H#-#~)6RZv>H{KL1(c(dUA&ym%3UMNMS>HA%nzkado87g2P$Fh5=0%!a8xiVukJoXbgXVncqYb0)NVk8B|6<Booa-lhEkm*WJm_eBLNRMMIsQy02rgBXd8Ui{B|I+6GG`8!f1ftM=eIJK|CpL`2<vJ2;%uyfzYVplGBIWJu(8B3?LF|=aXCq;NTwz*5j*D4=%+}(7(cVbFj(9o;uXIV)bHcG<0`5+&VjH(M$SSE<W!h2tq}32wfnl^^GQZzB81o^)B=x2TfvS5x53H8(h0;OOaG+Je3Q$9r3r}53=~Cm|(EQzI<CR)Zbg31&_#E&DZ;3mTi+H<TOr0bBDLaU<igD;|lxOB3I=rapn*uzAmwx=-32OBvjWr1_1F<vY625&rb41C%d=+oa`FX{2JhK>foYfG98OiFbSkm#L&lu^2JCrx@(3;+g4T4^etCxLO>r-#F4}vnZreCd8MTsev(G)%2Kf_@!UtkXK2KX5<!r`YBN!SQU8JZURQ3kZ1YIub>(s^SY>}-AAy~7pGiu90?tG|&KCA5GWCoVW4qt<1?Rz8dQPb2Z&rSm5<MXlP5oJqtsP=wXjXz?B+!fOh_wUhgBqOrli<gcC5liy?wTvzl|?cxo&gr~7R#<uYG{fPSuR0nCXS4MG2k4*sV#hUCH&oh{a))>pjLh%D8keUhHgUy6{n(=N!##VHuWKO+-Do0?A0j)7zDM6|FSu)HB8}{%Gdy?ejBAnDdOR>P3a2M@rcFLR}k<`fit$Lv+|j&xTpEwCMPHN14mS2@(Xw=mS~m$&J#aeNzUuGV#`oppRQQkb-A(td#J(DdOx$hQza4)8`~O*#y(GAFh2lGkA+iNcW?^`Cxn6#niYQ<`LcG7{qnv3)3i$cfPeH%ernlzj(aT$t@6Wsjw4hl9m>*bgwbpZ1TF=5-~K9Kc_P9{iD8l#k^`PN>e2)vV4TxcK%6w!1ux5P%p_@_=&OC*@rovxuAV~ZNAL(vaJBt4aiY`A5%x{j18?xLuvNFUCO&A!s>j2n{&5u&wSf%bVai>m*_RB)CA7Su!5o3XFI~Zqce_qU9kMZzyZ$##sMoD>_zd8@;P{c#mY$b}@3Ksyp%5W0Vzc+^y5xCx<Lh$~)I3D$$TjnNr*ScGcC~vhqg`|y+lx;3xB^?wlEJb!IK&~MXT$m>fu%;|K~;xLR`#nCgr41O<S73x*2`ziXs|yWEx~w!{WVsvBBC{6K{~wI#yS$ylOrY{y`wP$+~SKKd1*OSYprfIt+vSTWqwJKwuvR2RY+*^yW$7<EE81=T$z8TX$$r(w`{=V<yT{n>5N*p4yH4Y{1IQ%IycN%S6QQi9~@qhOM@<)yF*r$7xk8+V`eg@5Srd^vUe98!3AX03aCL{tVQc8b=lIA!o!p{Caj;aDT4g4$0WWYP*A91O0efTzbxp7@cJpW9@-z6a82K+L!`nIKZ_e__;9_&YD6JQvR_7&h7Zr!qF0YBM~A{A4ph_vSIcjXXhPqGuxHJ)inr+!Fg)!$NW^hu-S6tTQC2B<Y7knA`2d0P5?K{!9aS=Qc;b1%xJjY*1hxR$1YcW1%mxJK^Abo0%gk?CIoLC=NI97_U-Ii|LEY-N=jbeSY|3`nH97hvGWdvQC>AZh_j@D~TvTf5ld06XvWO#kdL>po>^<r%68Wf=KlW3Vyquj`3>ENFpcqu|a`0>-*D557RRu#b$+vma7Q8<$wy4)ibgwG5ru5Bv@aocKj&mk8iWH^7#-hdoa4d`it`T6T|1pdvGwBvlQI|ft6%OVw&0{P{CXV4k@47KFL0#D-@u3F1;5{P8fLL57ImVlcg6s4}u_)TvTc=r~4Hqj%*-%XFERUCxXP4@ehT9Yxd|6!;l{9#rhdEo8M+8pQi<z40W+iS@&d6#2!>X{%D%y$9OM(OrnHnD@oqGe+8Unhym>)bKi>NsOND@NA2f+ymz$-Q2IcD7(rtmz_Xlw9m2*HV(Ll8^jrA;Z+0A!LWrIaF7Zua+Nw1EID1^@%|0nh>H0WT#UOcIF^>Zs#HtPI9tC<R(*0}DuE9Rx)%3XBRA8`VOHC~3k)l{VEXT|cKxW%W)~oQl|UlN*&DNtA?7`xKR|nPpN}cha9E-N@-uDk-mX^qPz@!;N}niE@*ZT;{#U-uwfUQ9dD^Aj#?~Dbo*#lwh|iKf5>{MULSjvu9mnI#~E@_9RQpW3CMZO%fB$gilmVEQhYO!=rKZXt-L(#$@8*0b+xr13NlASOZl+6KFVS5cDBQ)@Rccia>qJ8Icf9^3z}}U`N9asN;d<xo|8`gAk6#Gvcf#1OtY(lp=uw@%%WQAd3$Ylvre(HzTj+2Z&Lb5s-9PM1!|M2oVBl5_{LJ?Okn7z0_vr)}&|e-(2aOx!ms3S$EYT1jgB*OLrc3{5s(v-L-||%9wT2EEAo2#t`}y@YvwNlGt2^7m_}CP<E#^T*`MjYnV~H;oruxS+4&pQ?pn)kNK0-mp3sS7b19Tdb|zHUP{OOs+4O|)slXoIJ;Pt*R!)pUX%r7HNIvw_WYqAyEwt{UQP|WTE#-@J^T39Ji7hG+0&IN!F1@b8ndB}C1xYDYE=8wY>h{*Ox7ZrPhvYAmqlAZfrh8;WN$SG-`qE@>FqVPEO4s;&>QV+N5`6XjjijIEX->bW{hVB9C<3^$k!9XKuPt?htJ(X;7O-}$m1LYAQ8!Al2B-URPF<!k5=BToxjc=4)RcCyUCH$-$<ui>apd&?AI!z=*Juk)mCMW<(b9uEY}k+>@0#W#8GtWRZ}HPYG%%rt~h(G6wVq$9b*mzFddGk%tp0UN=kK#-SgSiH)8yzDjvD3ZuOJol_Y(?vhqj0k<==6+nAxE%wyCb5)mTeq<bxHr_<<Gafulls~=teL{Ju089*5=tLiHZI9=~|S0rVuHNSGICEKN}YN@D?kjQn&W^0>VrJ|YC^rV;HjJ&>4m!U;$_6YBDj9YHwhs*zgi8`7lewN$3i5Mp%N}sxRCS$1^UcOrSO?+M%f37X%64X>P;*DlbO$;vq$2pGPoxPQR^fBgWy;;iTx9n}xWo559S_wM$vNrdskus(FtnY&&PCn)xQLgwA{%f!KTluj_Zn-X_=yiA^C{m_Z)-_TG+x(GeERM2Qd`sK*a6O0)$&6b+pUr30@k19>ggKh`db|15uxWSY_;qT^y4k9ZZNt<F#NmmIBH6PNmb(tDCYfn@fd$yXn@}Y^X}h^QK#^NV`Ksrmj-^(MlK(7mb*JfeH>YIm4SI|}uo<fZWn_*xAsQKNgn~#kNz<}-V^~VDGUvRhQ&2Vk*>lddrb~Bkr;VTIoVo6TVB2rz+)}-LNgRVZ_U^3Nd&~ib4vuN#q-r!PpAZfGidU+4*_4y{amCfgnN!=jV=JLrqH{}|d+AkGAA4V&x_(!^*}uf7kdNZSR%wj863=ZcyV<(xmpPf~aJBxTI)65;Q^&;*zw@!%#FaoC45-NG(pEcW6eEiJ`mpjPS_`@*^WjN6zTf55CCAJg+;#J_KU=#jB81(02XtlrU_B~x))8rPxwHIvpQwsH*oQH6J(n$&^wpiZRn>OJBi~FPA8txA8MbfSr+ZeL!)m4toQRc4Tqi>`LprfBvO^K*F=1mHZJ|_M_Gk9KT|$?3opH`GBt$MrKDqW))jHkl-K|zro143%l$bgBS2e0sB$s}xZ@sRfl{7UKQSPehRr|{;xyaSMZDlF$){Xv2&87d!OTX?esaD+g&<CmFr1!D7&T1waG-%MUJakAGOXY$Bg$oLg=7V(5U0v|&sE|00gTQk^p}`9Z9uv?n<b{j$TrSYMK!jYD1HyokQC%`J86X;8pv#(EGF+hbabY5XgEX;_KHIgr%cks`Pz6On5oNT6&`?Pvk_c4?5uAwv9uo*+U@fGydYD{*fgoHI3s&$z1QAG}2Ns+L9KbA!0|pFukVHTM1QsZO4@?J!m4PZm7!J&`K+wWa2AEhGD59|dF$~56azL0YX8Fi$P-sF#Ktd2KCMKlT7OIF~00aRtDk!J|0#LT7991uU=lYu{sxoo(o+E9#71k$F)j6WvKc%>3APv%(JvM$+RXy4H;`7&>^2kZ*l(T8CbA8=)Pqq>BqNX!`(ktz~J87hjGn;92rn0I;wVyFFQ&W50old9vLiXfpYE81;&aLH>Q{!&%_qN)G{D3%N4oD>6=w7z&4+j7$aM)D+rdtLGlCpU}%ecEWf5&kE|4t+m#8*Lnk2xwUUr*O*i%W7>PUbL)H)DSyoZ)-c-|GB78J;PgoIT7Ilm_W2y2B4<GYs*tA!0%c21Q^_m=+Puy;4zb>ZT}at7x^QD#HzT>MEzSNg1vhMP{*L1L^vfvoo7rTjwy-mt4PcjU8QHjVtn1W$oCeKCab0Ml_&DrwYqjhAm%e5K~l>u=;C6JxZE(@@m=!Jx4zJX%~+^ZNlTU(=Hr+p2yM52~L|pk+@7ubfCPzc7Zv;85v<H*WwleGC7x#IGQRRi?h@RnxclR&(7}5`*B8Y)%~-()}D{!d~#)YnnK}-gPU<GmxruW7Cbg10v!nhVE_~kkBY?MfIJ-0Cau#vQPc5m0~!Eo5vUso4S@@4@SS{gcTv3p*=0Ges5}ZiuFf~m#Y-Ckh|z+Djd}(FodDbK2M2`YfQIVlsEd#wM15hk+#-Wl0D^HrL`*mQ*ve5~hh95#^u*J?v5$2Ojhq;6nu$1DkkmIDgOwmpiCv<xkEiS;kz(zi5J49mW!u~QWbY?ez9ZiMR3NW7^7vLVDyDJSwbQE2c7^yjT4T?ue>!VMlYr=4@BrzkfKa$BredUEB0CQ5?=wMu2gKa+m?FM~El_T7%F4SbQm<yPbO2a=(I|vq;-A?}%=nGQDbDl-9!B324^U2;VgUwI^K6`nu)skvlR$LH2FS_X2i|O!T+R}Zm>5oS5*H1HS?|y<^k1=fb@OIDx%;nDUsO}ZHrN}=^~>G_9lzn)bE+PhsTEe+ZM`;5X5=b$RL`;X$@!oVeia+KInKSq>egcaX&2-_Nd8Hc58YJkMt>uHa7W3xW`m<8U2N?n(M&WSfDOW38poCd1%IxtJOKWZ+yh)%Ah2?Wg`2~2tCP$&4*FnXBaq<9!>;XfD=}*M^qmW%d3qNfiCoop@MEaqOni<v`c0>qI5tn`hX&6Cn&>Udjc@|<7?9f4%E0jF)$Ydo8O#)fM}J$JkrtU*fPH0U+Lc8I29_%Wl3D@W|JZSGe(GYI`x9w_I9ec?8W~*@oxl~A$O1230530#9SgqvPVV1Q%$^0VBHrfg)CDIv?|vv=CoN6t84bW=YVHkB9ACVJN71v!aA^!8UY(#&88VoMzf{2qK68+xu$k0|`qbkO@>t(47S~@>3Fx2tN!q#J=_mRQJg?2(xT<Cw7C<u<HWCxzz|#QPzo7*oi;KG|!pHLqT`ois9>LP@@Ap{CzzjP;gn-iv6Iy_P3x%h{#to+uV-4HbXriBztN~@ls0Z}RYX5abELxr;hcVu78qoT`7dod>Vy^J=u8@_x?ath2-#5)^$)xl{7?9p=%U3iYMSD<m2+xF7$lzS88-%nc*N|iK7I`g>vKxu3fUg}q(4(6cpT#n+a}Y4(4Z#;K2xz41TMipk*yX254ga?owy<bS_^!B>8;|XDQhj?bsaN8_{=>MHM+TirIs)nL6DjxVG6zovC=P({NfuzFOa_TU_@gGAF3b;-bxfNH5+Ch_mOf>})8Gssr?1=I;Y8*q5Y#cZNXNLo#OCZ`#>C@hXQFRdf_HDVa$;V>FrsDFu!^bZxg#^PP-1_o{i4t#?`wC|g}Cef))ZDi=*WSyKBP)S0jKr=O_X0qb;*gFA^KBp?9Q5!85Z1u&#nahfUQ?2;&T>Gw8MgHJM}VV7U4l7LM(o{8NB2WunOiFD8Eb$ey>ix1Wk3v0yQUW4^Z&P;%@DCLOt@`L#58I;eis(B@jT#mKpx53;GL=Eoo50Ga!Z*`N@(Mj4l>yOsW@j<CY!?F@l+I+Xjd^hAxhz6-5TYdhR32^}vy#pD2{}f;@T#Auqge1&_(5*g5p7`?zn+;E%iBV%_UnY({|Fr`iI6HCV2wy5VLD9NZkiA^RUJb~f>EktnQc4^0m^x2PiVf;XYo-N!MQcqQ(}{F8wrbl$2yYv~7e4Hz+yxGiys?b<dHmBQW}<BVXSdI%ne-+H2}E6|w!{Vu$*?jGfli<ei3(1pFhSGf`=iw^t-{DtoMZ*;k~=dI>ZM6&GNFD*AD-LDXZ!p^9oyKsw>U1A>uf|uCjAK-2GkDp7a0sRRkGK-7tp8W8PwDo4mPoP1^7!?dAzR*g{Qx|K(#6<J$P~&*OsbJz$NxlcEkOYE>kC#E3{bAzEw2db`ws|w-n(uM`OlU@U`q0cVXKhYHUk$kBeF#q176$mtMx+I+Bt*$Fs_%o^vJUekRgy?KD`vO8{F9SZmm$#PWX;axjPC1!i}6Y5(zVi`w1|{<uoy242<9SsoSc5C9%r;Hvhyjqh9^ub5oqU3Nm^p{$DNxU)Ej>c+-F<1?B>(TMx((M-lMV3sHEm)uD%SA+KCvtvoB`DrcHAZl!}_$@$IHB1!e4C>`lm-cbqOQvsNr|D<tU_cB+>qp!&J&mx&3(<?WUU1@VKf8ifmgeq0kN(<U%xF3j0DJX$QIpJ-xEcZDZKSv>;1dns)UZ7>`qR=Ntat|b$z%WT{Sh+lUV7Q>20aqlt}hw%SeEAcvka?R6R9i{$!Izlgd=Q~UB_)Tnh1Y;3MVYL9atL36F`$e&+kjj;^ANYtfe*-+^4TOD7EUxIqLh8=HGxdqO0S22`PbAm07X6oC1D1wHli^)Rod$9m!a#z&$R1e9239++29l$(Gxp{Pk$*L=&<a=>hw5${V}H()J2>!clKTsZ>+K(+&>LOOlN>OSOunr{IKWgDGBz}vf&5Q=cRG|LLIT`ga<Ps>L-dH?x?@VgRP{bSbs%JnCVo<3R0*vRzWff&u5yT}*2GSXpH57MDb&1h%_{#=6xCWD#-Y%!0CSeEvcVV^F&$b{VOeqQP}24yX4sIyT;|v*0%~VeL4a%UOVM0|Pgy(xX)z&nB;WK<rj?^vt9rxPH*BW3*!H1Rg}ZnPKpOddpeql52OoB7#0Jb~{AwL!&SOCST5)@9Y+Tu7VS<#gtQh;bsUkQglmQCUnvtpW*$^9HEDH)mrNbVYNpQ!q0cL^ub{13&y&DA@c%M>RD2+yU6LIMRM)>t(wB88^&fKG!Vw52_YzDK#bOB?9X^HS86E>qch<a5&6sH-WejqG^VzfhlXk1Wwl3k@O@DdHq8g_4l|KLL&m@+=^0s_4Og8L@~_~*ynp_2yD%m#bjQ1hEsk0evHoAaoF8Wu}+vm{Wt)2DJK?E6}ne36Vc&kfr>5I`xM^cT>HZZq7O$9xc~;5|CT6Cw5M-ymS9uWDTyDYTn10;tyL)KvvC0=~*2sMUaG`}Nln(HGD~ca`UHp65+%;sNvV@;Z>Jl~xk^B3EYo)f>0qLzj!6VosV0Fij3tj0O%k0)pXDp-DN-JWUj%baO%6X{G%@{Y+3H%T!610YOP*vXocJEi1H5Uf~ep+;6tyD19dV%Sj}$1q#UC0*sp)NGDQ+{F%a~6<R<|eN#kcA*c((JQ8VseCx>-9b91Ptkn&I@;8<D>u)PqOj}xrrCoi4xh<nnxVdLjdZ{E41|aK_mma3k$ms|8Py{?TiUc5>=sV0n$r89uDxcB}r2J5U--X0BO<i2kv=eIppg%m*-&e9-WKU-gTeWY(Y8{N^Mv&gAdxU8qb>L1hVi{v^@3Cz^z~(mF82~hqt{0Ftvhmgxx7gs+pSvZqS7iO!S_l~WvezHN=y{ApiDRwF3Uli|vDn58XAru5saZ{J(5nXFzS5o+MZ7}t;E!RXAK|)|lm5`E-EKRpX0!!PC65K{x&9yg#x{S9KZ2YjAKuilVYIjY5K0gGOD85zQy%6$MWHk=eRYPozC+tf<<V6Btj=|{)e@}M&cBaUbi8UA9$x-qo?}RA*yFzu!kL)=%Y3=+ANtr)!yPK#V0hgOt!e!a@fM4qhL;RuZ{;$J94?p%y-x~S!jlZw%oYfGImS0cZUibX$W;$GCIGPWT+wq1EaD#m#K^oS5yI59-VJPR>qn0<^xTnlBTTT3b*1Rm*v}dp%qcQ-wx;Bt!Y*hVuFJ&CJ5dqJx*zCb3M+CeicnYu8pNT4?TNaCh)v#W;L5i-S}OLiK@OMA3T?bj0c*@kODV6vEBO@`x!~`lSqLOwv|kQp%t{&3Zw|9yeBZJSp&5o)X2JO4X=b5^*{G`^&R+aJNN`9agumBmTkTcfK2sg;6U>6PNpb&nc%75lRfMG@Jrnuwfm9jHFyqMF;X`(NCC7G|B?sZ4`vgq=uXhrw;7)??SjUPo?w}E(a^Tu{pm0lFW3=k=zHZA^CY!GUnzV~$ma}5!4Ve2i`+&O8?4oHcxQF{C&i~m7ea_z&kyxae$B*tOj`cEFb_ZlDk3S85*s$(`Oe{GUiGBG4R?z;)g5#*U4dBFx#&yMHY;7iL_RF~qL;H<L<8Id1@iKclB;W1ZRT1_~fbh2G!&5K+&5@#n`>kA7I}m$oh~iRcH>gO2wDG^g_^1Bb`3$-#!jQgGeq{s9NDLMuX)g;%VFC&tKJ8^+iWk*GIS~H#X4tQ-V5K8DA#$HzT*zEhqwZ&2F?7~XiQ#g!@-6g%t)mKbZO6H~Qa-W-`{cX@8=*EK^blmF>o>-EoS5K7Hy4v8eax|U<S+@~jwyqF!^SXRNp)Z&5(^z6fSWZHtHQ`(9bdeT+<b7a2ocfVSrIw*<dl=kuGzVxQ5uto<G$pshul}9)XQxHJ9UI8vQpWx;6OI#xaox=*Zldop6Vqo&Uiqg%_|U#vfsW{Ud01mrIE-6fymNkff+grMqd(RWIdAy4f=TPkn^ajUXIT%j!e+0|2<uto@!S#l%LUoQ}<BDr)e?;@`38W8V~eHCa(BNS)<YR=W+F;;O=QeJ4Z8{8PPNNaWE%a2f<QbMY=BN@R{2aDg?^*!9U~MVzf*Yq<>3ddot?%5%vcunB@ZZ0DBf!`1jrCr7c5}9Q`+AnqF$P7|*D^8eg5uB%0s%1BzJ39?Shjc61xr6t4+q=4xm7zp8MV#H0I@k3HoB#aX$YE>4W4TsQ{|t|1;i9@&BlBRGJ-z|2g*v6Z<KrGuG<oEgAe_C8tBtRSvROu%3fI1sW>rF>7HXJ)T*|6@I6zSA={+GWIU1)~r<7ts6S)2TU?dEQNC>>2O3HAcC=9KGdxSFP>?!QuhqB`}K62_v8k*E+0ctm?IHz;DHV!zkEA`b6x3&$rs6$!-79swjh_T*$-Koxyl^gxRvDtalkdA?$Ce^G~lH`;~$9K7;Rbm1qY%+HoQ0p53dqQQu8<h-KOjlxcmCtf2?ub~HVLq(vJZU-ZXRtWzO$RtHjIvx#h{A88a{%u*rZRT28GBe0Z@y(cKW;=vRS?<!YZSxe|N8&7$BX@*`yk2Yny5pPH^S0K*CFA+@pbuj-c$g9<zPT&qcTyY#MFBzez+7igsn1q|lXU@gtb&PivBT>{?Nzov-FK=R6`~Ynr`(Wg7Br-&{G*ugH1xV6^levUn9^F%TS!Z&o32Uv9PdoZT>ywgBzXF;eC2VkD>fx6*4M<zSXdn#ec1a{Gx!CY!BD3X~54gIqqDxdMwL99Rrvnr469HrvTmHQ94iM~|q5lv9;2V9T5hZ!B033qb;Qt)OzagTWz!+)bwpi%qhr!m99BEE``T{UhMiPVkHJxc;gQBFDkOE!9_4<;F`cJ`D>3|*k*&|uuFT^&n(LAUc&NcI~s1LGt!P?M`B`ZR%CvD|+wK30fVJ?65qPhrFZW?BR=HwqYe}4zZvCp+Z#o`(-0N2e(+E|dSD!+^NUWVIRVn*oOUVi;KGH~+Byruq-J<p|+)f{;hq%yP9*js|x_jwcqm7ar{^DmP}7OA%NIC)so&JW;)2zNuJG)fNATj`wnm6ba>5%=FFKAPG_f7d^Fdj}`?4M9V;-BBxZs;~P-!ft^jJ9UwdK?n=oTtjzql<NB7EEkd!Y6dtQ@eDBM635As9kgfvP|WQ?VM-GcGjLp|z<SW>UBO(%*AnU4uGlPPNEX@DA51zbZY4umVz1Hsgk5TSAv+3fFA>-gV>AR(`rMGM7(G+X+AVr<&k@ZM%@Wt9LU3T$*<09I76^;1a_|aVrZ%?qWBb?zsjLtK@liZe*Y%`)gmJo99V>OVi?{YdeoMu7U2-E)ak|5%BR;m4n-)}Yhm3R#$Tn=;#t8}y+K4)J6;%==qF*X`2?9{t?Jb8S9ZW4SpesyPFwi3Ir`dpD@y+;lIO>@ozm3W)_lTe9*7XBwA3}KcR_CP+3(|5F>|oOva<+mj*2C5tV9}>e6Y@ZF>tM#_<Wxkko_v!R+QG?~acM`&<#{>pY^Mb!GM=8$>01pWq6XpKSbRGtg$wPwKFUV}-80A@3-6%?w=u;aXKJBYPZD(YGp-+_qEFvEYnDj2w>Bpmw`mZS+>W_5<bJ3px6=xhZ<B|&y2zYi$&<*X{k=-@AC*rxD`8G?g#_y=&BPCJU(GiK_bgB@uRE{S0ec2lZ@RP{H~-+k{mej&a>=HE+L`9-xTRyh$l&{&Chj`$W+kJ`Qr)Zz^NTIH_L2l5hb4ZNenzyci}8TyoWYIqEti%l3f@DCaUW(!DjgEvy$z{&4#}URjt)sHh@+^H*xCnjdMF-Fhe#a+Mdwf<qHvQUgH*rXy4^}qrdRvGY6<UKsmuBgr1$$KWODK?WPXJee*3a3$_Ujqc1YAQCir|D1cO``V|$(d$8D{l7POj|Cqa>z6v75C{#I1m-&>L~P(}MB{$-1r6U*>yHB+?s9ObFmm`(_9g+gj(ptz3&%D+kG2)lQL5OWqC(cw`_R;GV2(P`u28sqU4?Ua#q@LL`1#&6sx4e^j_jR`lvpUN{FwT1-1?OzC^DTinSE@lt0$yBhTAmE|DiBD|kT~tPLa6AojN4C2szeDQYPrXx1O4jIe+KH*@Ll`t-GISOnXo+V6EV5796E~!3T82neD8-7~SaLE7YE4&FqJ_@U{lC#nH-*hBjUw-zEZ8Kcsuab2vge@5FcB#)j2?zEV5^B>KbulJnvn5LBpC2yn^Q4OL)|~UJ>u#a+GXF<lD6DUg8`M3#dy!qOvH0$B^Cejy8rN~IeZi&fWkv(N;FgO00APj2G$Jg)Tg{lW%w`sust4weo|W)it7t#kf1Q|BR$)cgylzh#F`14L2V#CodlI0@8X4ZeC6CBs4%btW;WYlVKF|CAa`+2$I@tvb}t9TuPq3V!(E5+OCaL%qk7(kb<ZY*;J-(2Kwkj!1W=*m^2E^`P;{%x3K1Z_RUe;Iy{p*4D$o>47te=J<1npF6qGW<#jh=i|C4o|H`MX$t?Sy#xJ2Iu8r+YTJ4Fn=&>kxBBzoob0;X5;i@kECi5<fSs&){QAxZB-C0=PObKk0j!NtEf91V(#Y+)Ov>_1pY45=Awu9}q?;x(2-#1h!XT==XrAHGe}IA|0^nJwcqMGVnFjF+#kv6vwBkWF}%j>I+?VQ3~?7-54h58}W|x3L*UE|9`FBnMEcP24o1)|8xA+6(aoz%-3`iHo-89B3Zr#E?_o3Xg(r21fjOQoZ-`P6K*3K*`{tWCg&W*QiL2@;c}#dNrcMD*fcJ(xRxp1jxx}K_?>seL%puuR2$ICH3=voli+3rR{zm%Q^%p02ww(X@~7Pc2)O7Tp0?s$X1Uvwpc!lF`0gvB1iBfC^8=L8yN)h0M`8-JKxN)f|cOoEJF!H<lnQa!*nW8r6?=6$;f6hIG{`X>@ooNO7(q2xR`wX>CdHi)pRvuDhJ_y4hwwh^T#CzO=y5-)zHN{v^_=SYRlG@AcnFtZpCE;m~mxv;{c7d(IimDb!aM?it8U>FO!=3z`i}CjwXPYeUzBX1Dg1{3H@{y#|`*lcyKWUy}3QDX;zD|?1VsBw)b#bAXYw$7+s5b1%W7FbNjYY&IRpA@=-a3i`uClfUhcIl$p>(W7mIfJS^dv$SY}B$|5O!BQyj21>W#2ZjJeLMiEQRoASu|cUex8)$%SH^YmQoY)$Z{BdzEMSMYQG?=+MRO&TD9*`8WQ^6ihMlht;uB6!zh9&4<o8^6NdZbFbc*akH7+S$~QBcp8&V+TS?HXDF1QGN|ItuR0GETekk9VPFSoXVYdMH8#RPk|ECrz677(8|OQG`Ey|nju|{hRyN!neW05!mzAb9sNpY2f#feP4p27py0!pJH^mCj;wklQnt9=5?iNFNB>03G*mU@p*Z$JAy4H;hk_EFDeEtsQiRxxmv<W9OSS4>ec8B8=rD*8bG;~L;7{58HULffc-{bE1Kh2mm?olf;9Kv2K|4nxVaWpBUlskRFqr;h-d)v%0=%rls9R#>j#CC*eA9m?RHdiX5t>1{fb>AGRr*!U16NKljvz%1nF#P^{D6mWQDJ@uL!hNcl<4L{dvsXKHknxc&MGcU*(2u?Ss~fE!D$qifW79a33AqUEf;VhDN7}OFhm)Zr@XVIz`+LL+;ImjX1bFCCrepxvK_&^#CYox?$X<^aU$(;!GJpX$|altOc6R^!6r-)9$tV*2~7LHkF~hKZr?USGo-4HM0w5;!CY1UO+o&DM6%l}cc)5zNy^^3>Yf+&ipN!S!hrQwp=w^P=#<^<pOXXgj&TV{f$v{0v=h#XKh>cbO2OH5m<r|-=D^OqZ!)lX?NQgiRTWi3LglfTWKr~vgate4t(L*aC?_EC6l%@!6qcU9u~vuZs3l*2gE|f3YMcsMyRSouytQ+aG@fIaaNr+mR)b*}vcp)+@WTy2QedD7M2Kuz=xJLhLn!z|K88vz;?v^t-!4|jl>#P>FZ}^3T3~tQf+f;Cee1Q)$*e-2J6a3(+tLX=7R~J+%c`iW+5UhMQFS0yMI-^QRrf+*AHqVAuu^4(^hBj+b}HgwIFgPx;FKuRA&aRR9SVUQjCrxzLWNE^P}7wKMDl5}a^V6Jc5|O}AooOEKp3w()n+$@KXjR9UZP%;*kcFJ2j$zb%T?;HM{5+txz?UnD^);j;hI~P6Z$o@jFQeI+lEqWMzcGSh9Vm$g0D+Zh6K%9nvx>pcUZcnN<A`|vzF0^pxR25_Vkin=sw{cVZje$PEwCet8rs;pGZoeWL>@RT_J$9hUgB;?D&*m?)>wVIt+2AAziO-Y<ycBtxSywX}XX48Ao<mM8B;p4X4_a7m~)$t&ptibX9ss`iq8h)2j8@EX#QL>lI6P7r-IdmoY7g0_CPt;M+ldNB}e{ZOh#3qE0suganAZwO44CfrrKiNAZ~_n!l1NM!-}^PE$cy1;M_KomE^8@WzgF<In@;#WgBK`gctEGN`-gdQ9N~t{YQ;VNGwJYeR<VYSN&WxNhpq%+;+A?)TQn$2`*h55}ECFhE+gCxnk@PDx3ab$f~UvuL|FL8*rG4q!0Y+{iYJV$Bsgol3~CG99G3pQ)B);9MX|K}rwmge>vkZ-<b$q^zV(`AuZh&aI){0QH5_$6l@@&5)S!`q|$Ky@kqTIChHAS1Mw3!Af=z2bkxtl5N1CGngL@2hj&nV%Xm6od%FjBMSEh-=*oGzwGJg8d7oSxlnAkSSV(`^-m`;$^K?nbZK>KEcamBDze;c77|WE5HE>lYTt;NsO|BJEGcHnF}v5C$l^}9@qI(HX<pvETZz0=wOd262%Z!9*3g-u&sJa;|FW(XsmW@v?Ll2MwZ5u-*CI?NJUfe2NwDyxQ!{z1sQTb~afYD89?nCA!yZtk=$yhHdN<gEH$Bjtq;JEtR5fi>XOMYibfC8xadWwqv|ZFZL;|zwD0QHYc`<?0T4<>j6L^jZi;k+Bzx5Xrm&era!>)?YGlRsZzb$)(OVmFA*AbQ6gL4UpA8A>eh#6Q62(9Dkli+t<Otp@*ePVb5UIn}S4pB3-dSFyCPTN*=7Dk3Y!$4-}BV<N@i8#WAzDBWDRD`d#;x|50`$$ftUZWZA1~Pd98n+rF>fA2>^!FMOMVJ}=ybD7_F}D40#uJh}S(_nBk2wv@-qG&fjVusc#q7vJ6e((t^R8DzUYY<e_Pwk;Uhwav40@~wi}M>c2kIEI{6dK2w@YU%kPB_YcUIFXBm2C=Jp?y&%Kb|Wl=h{N=7|=ufg?8j#5$8l>0`cw&5RJ5M@Z<KSxW|1;aS<=+HgC((Dq3?io^2$^=!NoM<i{dD!2xFJzXL(pg1J3y7h?>ZE>~XKn)JdRE_=U7j0aJCJTSM>6xW{y~4V^u+k3~YME2j!9){eM>SCuGa+kzfTA^ws#u;y6v*BXSySa42yG2Ut29Cqz8N4r31}^fT5ele9lGt5<=*94CD^55ipCkj-Z>hD!FC<F^(XhkyKDs-x?HH-_v@ksx_s6xCAE>+Zoyj_bg{A`aT)fVanFb;CY)?|C?EyLLQ+gg<)u-~ze;x+>PVY=xNV*IjLL0nx95p?<&VXM9F#N4dCNmEgV#A4s(z<cN!9mz3J>p-g6C^wy>J@Y-Z};x4-6rIWlU9NL>g9ZrCContk!0lt7?6=7E!UR5!`xgbu-RlFraZQ+`C%|8u<Om)tn<ImW^q^dNjE-*-6!!ZJb-fLGTo&n)4<)l4`2?cqJC%pqP$o=W||nr&6aDs@y2CH?`oNfTnRQO;v!wPO%r&Ixr(tY+*Lls(X;FadX{jf7mYXNbS(*QgUc7;JJ$x($$SS78+_-^%H0g*dq=Ji|0}+Y1NQp@)NuR6%#+!NKsbIwQjoRHe)D50x7({t7&gL{9u@aGv>j+1hEz!RC44)co>X5&SreG0%^Jfu)#Y_)8f!x2q1%jN^wLhn7RV_B_V|_KV3A;X0Qmv`QiYMdXqv3s^ip~8HX^}LncykUivr;QPrs$S#-tiS0}&!*sDZ!&og|>>biux6pE!qUvPzZ&j1-z31tJ+Xcbw_&;|zEVeG}2i|)IyFP4}&K`~(DxdAORCkI~CyYjj^`K)~!a3=QXya>KVJJ#z~7{weVNnZpq$=gUlUEn=f#D=tYNr`lsKLqzwLQ>zL&A~i_Wt0zG3$o{=Ps%>b#TqchbHlp<vmGv;xs<BUwHckv!7tK5eMn%=*G&5L4TBLV_y;%JHT8dCH&LvV8m8#b5<7NU;FwNM$4Y&=p_!{^{EmttSQf5N&a`%K0Z*#_raG5M=K9c5Nuz*U&qzz0+oFcjmA6R#Axpb%In}SoPg4sG(^z7<BalmOsjN~B3#a98h5g|0^M4tHY*1rRl_SsHBTlgQO{1}yCsZt+<j~j6i3BSIkJd<Yaee0G_%gW0qzi`QaI6-A^&ePgi93CU^C5+*nPT~RcA6DUppC1k+biW}hx=Iw&-wu7gAMw_w8NKAJfeLWO7nNyh$MVV2ZcqI#YUk_UTLJi&myvo?_pqQlzL%gUXlbw+t;K`8!UtCnR0xO6+d(r7GE2AgutCV50z;9g{Yr@mKEaQQz&U*qZ_L8SCxU2HlY7GS$2b}Wb^8L_|r0t8`AK`O@09}Zx2qU>+M{QpZ&m_z|st(0(x%gDz4<jYKjUorgj`kR|$5RrHRbM;<;xsq|lK4d;AtN&sS5Wdi0f948!k2`7f`V+jp<)nR`8J)q=-&>fB@Bu{(xvepj7lonC`9FU36(u*(xmo?Uo(|G26NHYpc)I@9B3voVlpJ5-s``s3@CF53;_RmGYgv|>|n+uLI^SmSK8t}hJ-00es=fIYGG&_gn=^Q(NIY^AI!QDV&eA&dk_z*=Oj$_T?uuzbZ;d1Hi(m<%c7DJ~>H-?nGpLXE+h#>segHiKDsbcr#MH0c~OBZo49*7mJLWz5?VM8#PBae(qvVscWS^;3d(ht-b-i5slP*<BHd!6_&lox3e41>Y+#QzxCVE|ti?vc7^5ExTl?3?x7AWqs-!Yr{ti$eQ%9k!&EojV*oD{_QGa{{1s9s4a}9+%1Ex6z|-4ec1+wO)^49xnS9sSJQa4hAL~7zyQ*rYOC4)=6t~lf5S6ZSEGvn#Z#df!BW_5P3P>E-QTa9$tm+}wv;Q2f-HXm+r>2(ZDf{HLpvEDD{4!{)@J6O2>X;9?rs`5VOv{XW|~nXD}9Q}A`1LB6aSXh&R}l`HiC3nEWotRll!!qB|AqvzNKHkYpD0y(rWJCFHHW)u7DDt2v`X>#c(oPK_`73#QHMr$fo|7O9E*C?l-x<)R<_{at70Gx%03OzPuVkOVYpqFxc$bn^gO$6}XE(<cXaU(JLlA$2@hG>Nq+}YG)&XJmd>sT*TaGOdD2Jai|;L<jhpTS@q|DZ9uaKGvaluNE~XPcD0Kd#x>KRgM&VSZ+1Pff)E;!QVw@RHldpw>ANJ1^l&BY=gN|0lq(&qa0Mj^G1El^DImgaivo#ZT-;Jxgk3i_JN@QI_>Y<+x}9^Pas)jEG(Zg|&@Tu?v|<7R0<On7Xq?jozm=sNib-*6TBkdacFmYj;DS3!xASr1PFW%izb7=1#Un=wO>r>rwO7QVs}x>-k_kAU2~1x3hoXSS^QyVed0|XlomzRPYXSNdhw^3E7oDm8N`JT$c*J|r5$ID(Jcvr0Gk%RKt5|z>q>c&BupGzqg%l3WQIKUtmjr0WnMmL{2KAYRXM>AUoA&*IdE?JRfh8k2M-s?P-x6t?BL*4Yh@sZTonZ7eQJY@lldKX2WTDZA)pbN=De=u>sxGl&z?5`);DtRU;Gn@}H&sQm!|G0!X5pprwu&JJ5$W_Nm{x@D#ub#9riCGL2|>bT)mHkHXeemzyxT2P2}$TY5fxPh@D_ubtPWh>9Faqlh0H{nSH}E=UksXHR;_x*2+<3wn(Ps$TP!JIw!-*l`_A@qxI;)1gA|JK@07azmoGm>yuu1eG?j6ff1sz82Xx6C2s)R|iQhjf@0C;?wTU@I7^NEr7dgfYS?;i61G7k!`gB54i{`9<ZAGN7*rNS7gKrWH`SP%>vq2o}4*cSxam}nE?&3hz@u8c6%dV)@@yS3Lp4-pKJmF<hSc^JGD-{6%*{|}oqnd2A{0TL?n7=W=9LK=Qa%CoGz&rSP-V(|7vypSrGp-(2HDI|Y2GdKSb!-^~-F3Dl*tp1XZ>ln0i>@77M!eT!=;ZR13xNYhHZrk*G-S)cMerj&{u}@eWzW&PZFo8R;B9AA)v3hfi7c)m<r11<`!e%tY=(;uZs`sgI$C#{sSAEIjPO*<(hAHVl|!lW8IGu2G+^iq+4J{fwky*D=a_l4eU&`zes%IKc4I@YfhEbJ9TJ%Ous_R(l9;6$UAwC>Bm9MWy0fBydX3KOYtr@$jfS*Hjy31^Th#vtKxDk7YCVCT)sxecvl}JK)UBrBhUvz;(nEe6An#7n1mW>xy19q-3>9AJ&}^MgCc~G)j$fNmR{`wBw3uC6>vH3WRGAM-z0CPp=V2^KcLT`BqSw)omFnuIxNv&mxTen#0l1(A!7l;;`URZ@25%uKV7Fq9+yx18_Z7MxLc#5DbYhU%5$rz>OV~Un+QDjQ6Bizdj7C59ZB|eAi3n87=^eUfr10t7nqGQnXWLV7G9Q^61+_{kWf1;b0A6y;{{Q3RNU{_UK{=iM9gTaXw#f~4mlD^3tn0A5y?j>7Ay786yjKj=(*TP_mOmr^01c|C#C-k@7>R<Iir#h{r3zDw?9-RekxZ=rq#)Xmm6-S`g5tMokaVI3!>kWvtq@F63$GU(qg>~I02hMuHXcn!pNnqdTWJoOnzQbW;507hb+pfSmWqJLaa}72$8v+*OgE@H^PV-jeNa?MrVw&}8!6CJhI?Q@a9p=l0k5T!%{{`fXf;thQJdt4Sh;^8Yi%xK$-z;a4=!W@(_zpi8fu@W*`3YQ<ogk3uE>@68y?f^uuObQ<N*&aiqa#ll6(64dmJ4qF(P}Q%$C}kTTg`i?%-j0ZSCkf&{5Bl$6_T0+EnF?qvsv%r3%|893oN)&sA+JnNjq|BQo9B@WmLh3-e+q)nCfF7$*z-HBQ0jXfx^j2zUjEtbe!L%(w5(JdzL$WH`9qO3EY>ML+dvpz5zk2g#glB>*0W0<anuK4hn>k$TcR)!f5ebl}b#7DI&!PKpR}1&`=&j)P})&8}<mMNoc!4xG-))nBjmAfyzrGhu^Dz+ypR^1B9an4c!l2=SDoC<J(pq$*THCLLRtiW7PKO6}~MS=%;52pJo^LS!cNn0n5VtfkeWap;v*{vF?wo@t4X8?Z>^X&aa@?^Cr|vcuk--`!^-d1nLUH|?bEVheiDrr#g(|K>Pj&Egs))^<8j5WywVMNr0SyY7V9zAOK!QBa-qL?yzdMH{mgMqYFliOrRF^2Hi>(p3<g^f*YNC%N1{nf;BqtaZcZD8sCtZTgW-t|I@%vFbs8X528Nx@VV`*KR%6W<Uxfrr1dcI&ONe2371j=U!nuHrTL!>I{T7063xk+_kSmN-<U?gP1Cwb75sCmK^;;MuNFiob<3K2~98hlGLG3x6+}}&yM6Iu6n*~_lC)8=0F4+Ko9g$k^+DN5hHP)o<6IilH0{QMDV!G0_J8{a~ut(Tvz&l4Ys$7^?Zk8MzQ(L^en=I14GP*<5WEi=#Al*@D;4d(20QOt?2Co0SWNI=7lR9!Ca;gE&%$avonsKZ4HD4MYqnh;MUI^@!~3uxBV7{EM403=h8qIZHT4$t7&h<9fkv{DRQnAb4PdDB*3$WbPKrGmEq?WP_DuS>^LEA!-qBWA2D#^KQL^?;L`hY6C|R30MM}S8QxVB<eZIAdYV?|m*!`VGf}m7+IWH-U3l|r;NzXsZP;>f-TC4pkXfz|u>v7il@WHE>|OP(f(2R`U|0$LoIK!b?n)!^<Ui-mPdWhGyGfP$vVz6r9y$^&R+vSwAv{7%7bBslC6gFr^!VNaRa4=kHeE0XmE|3cslQQ-9u~)hOpjEz!r8f<3-k}PsA|!hLfOalxQmMe23UqHTWYZNrq-Q$cuO_ZQMoGIAc_I!B*q4=g8d~>HL}_eV<S$76!}?d2Rx$vvFC)k%Cu}pawZmT(6k(w%+?Kj)4C+I>ph~FF~&$Rc)3Vs|4|L!wP0}4KOj3~Ps3%6xSUQ;>pyzgO2Gx?X`|r3P5}IhpRC@zLj05v^yp&@3>`5p;E$TY8u}VqpL3kC4BQ}lYO|UE3r0#{^ij7<meJaSsstD^)-=<C-0<VX4^QY8j+*aua;ub@jM7*5ojMdL32F+~T_CsuO=w38KrU}%`&X0P8x0E2uQ`8>V;ga<utu+Y%3B_b8-VCNAUi=QUkhYdAtP&s&o~*aFCLGEoM3a3T+0PsMFDKoBAI}Gue<E-5SetRW}^tw4@$w~8OK`<dx?ZI41l5cOF0D)w+jDZj&j|8ay4Fb;(l4rQN2Ey7RG2hanbik<`br+vKaX*nyhL%q&7?7@#--7L1nVSPh?9JiC=U%9Dh`mLY~YE3yBj9bIK8zyoSCxRW&QIPX0~<B3)vYoi7^9#t@(ozy1}r5aWu!DpDN0pV5Wxw}+)R0ABi#Y0Re4a&dY=M%AsOIv$=V$~>gXeI~dT7%}bzAUHJ1f;Dr~EIz;$`HbNatHqHC>lG@;a)d321peUEVx0x}ik4<QrNc$38f?fZ5!<Rq-_@-IHiH|9-zkV1L3+VVWOFrivV+ry)1MBshzb<9$G4;u%tI*c34@#C_ij(Ct!5djvv)d4XhcLS%xJ6-+1o;?N#@#9oXdzo)8xu%8rnan5^$79tx*thz%RLF<@t|k&Q<22O|b6>Zp9sYxZXbYw*GgubB6+1YUzh>9O5q}Yr$l7g7v~wfK8PkA#OA{taymkvQh&jDRoV0D~sLZn0ny!gY`_;MJbVyhHn9NaxOvpcbE_IU03%*Aruv5V+D1nnr{eJ%tp36&|`@NP`QY*kr;hS@ct0c%FLhHb<VD6o&9g@Jpu}B*}DqnBzUJvKj~+4f(no#{j~gfAMfQH^0~Rg??>CoqTV01sB_2z1VS(l|I{x|kP5(*AR{MeHUs%+z%NdjTF-W!HO#7(D+ItFHA#n=4{~VZ_SVljP03YQ<h?tXOS(|eq&D1}<Xq|~O?~{&$<WEibyw>uMECB%HtHft0pdUNQZKlxo6APH)4$B)-@-h%HA@=`qV_b3QIYS5nT-E6Ur(_xbXBu3u_)8>0!0j~2Sb>jRmvO(Ke96t9paT<0?W0)&Y!CmOk7uFasEK6ahvK!?i^q~fkmbEQ&I+>szL$oHXPJZ{E|=g1}qU?#M5{7NnQ=7$X_9)hc=)V<;v%D5e7P&Z$ekw96;rSjF$_VL+)R4jxu>Y(A;=d#gt`t#m=!((f2u*<q=y(>scP#b>~7XUV#sH)w7xJjn}-VVBo(|q}#s#Cb_lFrUHDPV3;FqY2!23P2bF(NsqSK(W}WG?=+O5YCwtdWfCR+n0Elt^Ed*64=$7&S3@}t9!0q?b{DGtDbI|{wJ9;4TnTJ@NdF9x+3<(`DeFNKXS(_m)SCfNOSp5lj;d1_(f6hGU4Rnlj$cqjmoFtYH0MZ$C1?&|pXgljAb=Zyj?mksKz9@X7RotbpQ%wn^57x&VP|hDEIba{R<YMJ`<bqg<jjIDuu2Rxz8VIr>5{gJHc<DnR``2fbLxsO{bqyChsBQ+Oxg68#{VClPBTV>Lv)B|{=PLnxu>iq+99tniGVpX2WTBY(P<(LXMt;NqEU)c=daeP4>!yK(gEEcK`np0|EVXs$xSA%z_^>T6_(h1C<3X~o5drc<z+VhsUR{cn)|J1``gU55@w)Wb2~$Q_`BFAZQ=A12Ypvcrr|Y34AIzLT`{{$`cx^2lg@+^#|x&kc#B0@D?$2L#@nu;yK|l$Z}+f%noH)hZg_O0HW|OsQ7G`zoK9R~!Ytd&!K|2Xq4HTD>!#hAedHU^#QhkIC#%K7D9a+cyWAi-^p?v8OwjKdpmPhYr{aWIx^4%!woFqauT<qlgSZcqaE+o0I2$@27Q5$MUa|Q<-BA=R+fUL`8W=Y^Lr{eef~d(Wj^;}Gk9mb|2nm@9+oWnOyMPJ*Wv^e;#vE8VKo^ay=4TV|y3ksOTt$tSo9NYyCjWQOt|zMXXxk?d{*b<piqLQJa}22I-_;8q|Dv1${MreHqzZxE<nCihir{$rZxW4--S&4~hmvj4nDw|q`isk0g<`8K-yEVMsI<gdAtv_%{5_-jI~T)IPun2U5?rFM+M7ShZEiCZ9EA1=#tL#S?gY3vA$<*TTIfq_Ymcxh@z>=Jt6P^IT}kHzC#JPF*yEG6+BfYOsIu8z+^g;Kq;u|xU}L3M^1N6|(?6|Sv`ks$1$IO563cE93&lipxh(5)e68Mtw+_x&6L1y%duUVw17(FyPGE-=&ZwD9-3--0X7rR=^NV&`NXJ1iM_pa=Z0CwHO<9;P$DDzH{qYJyX&@Fg&z3P5j<l)Bz{zD30YL%ZjfLyT4R>^x_TzUjK)y97NrHUvI)r?|Z6Tka>5$LqBJv#_MZV?U45RbV=(!*<e$&A#d#Wmm16(()GfDZ8SBl<B`Y=U()vMMB?)&qBp1k5QHF`-PB56GnU>oM2waI7uFScE<^YU!l{Iyh^Nd@j*Q@N6&QGyH`-n^M2uqYy5(SlyRwqy(+MZw=ArkC!Vp<$0c%g2M&4NYd0o()0Z4vg$QZWdJMw*t8lqs>G;X5eV#ri^Pg6jEt;J}bC$C<WAR{co4M{BZ-SH$kAR0v6(;pTX!TSfA|ItP5^t@wySLDqV!?Z9{j6TN2TyP|%>oLqoaqnwd1E-ofLU2_^w|94s6j>qA=o7!1W6Xu`ZDIBxA;EY>N2v(+288^SG|>)X_DB4WyGbS%wd0sW8)m99p&LlR!q^-|feX<xPS8*9GmwAl=$Z75zu2dELPMW2%N+K)k4x-x=SM3MNm0MiCMeX|)JiyZ$!-V(0kn0=^&-bSSusP-wk0^&An0$%XFe2cLGC%w*oU$C;9(X*;2Edb?p>)l-l%h5Y;-W=~u?k%JmK!)AGxsQvaMW_j&BQKfp`y?L>%Nc<~;^OoVplVVt=gkuHc&0lC!#8se{3M^iZD-?zZ7hv@TO;lTv6(hyE-hTnY4f*0AMK!=0F$<+Pr&<(__WIJEh|ai4W6i|HOL`@BoQ*sIkDPE-*82jq#3Pta#}HiI$GOJpJy`O<=Cfz+NVz9P4ZKz;V}~Q*Puap>IN)_)Nuw)a-?9cr7cX2I>3*$&k=Rbs@~-`>$Q1`fbQy?vuQc6m`Gp_vOd3iR+D<Tl^{51**akE>d#1QZ;Ip`@^;TVuPZTfPv$4(f9OFVTwqNL3y-n9)n#P4K6gX_sfj3d2m#37oLgLqDTj%7kllH4V0m7eg2}$er9-550>wDKfkca7;P5QQ>|~6mOaa$8JOHSrN5MX2UeSI6|C5%aSK3;`2X}hh?8$liVnt0zeK;cxNomHwcuyw8d-P4jGc|kpcWB*+GhDhxfc^WRyw&A1{%1nM032fP2LbIQ??Ipg{p{EmZ-EhmpbB~Y@<N&Ny_!$e65NrSw=vzTyx)qV>Er0iHY8PYr`lo@3#B+cDRvd%cgCHs@8K~c60Z|eRPY@Uw^wp-oCWqQ@+sWGvz<|5QP(?s$+d{mlhilw&S+Qt7>Fp}_n`5SGRzA4Hx#V~6#^b8pSI+=<|A{Wq{_A2c+?W0yPshIc59|N5ih8+CZ=F*^pTcz5ZH}3QH0S^nx}!>mCqqdKUtE6W;dd0g~t&&<ez}O#Y;@IJhix|xmp8u*f(dTU=TQT4Jh0xO~#-1H&%ijp)&2!Kxf_SZe<%(d&zTSP-e6hzVGkP1yXkXUQZY6VpCu|hDBlYuF0gVD>+or)cO60;+Jb%y{INN-c$y%f<?5MR<&-M2-=<mCC}1^FB}F~2i0?(RzJV0fM_vraFqNqKhm}i?xR3Q^n&cwuiEY5Fn@FMj*&T53;;$IL@~gg^Gnt`l`!jkQM;B50mYyv{L~~W4m}p+kZui)Kyi->@5F*yJ`@)k(C7dc4M*2Q#FyguErqJz#^E!0)cK+Ti{@V42;?$INje?%$aOI#6Y?FkFtHS|RpRzaML-b{)w%NNc%8oCX1&0TZi~Lj`X$S!dH&hw|8N1`k~RYOsD8lgl`Oa+>PJL!(9?~}<w_&~8*=+hWilDn(76Nd{<_vreSbGJacW!&^I{ORe1VxN{t*j>Km<od*NRt6`?oQ77Hm{6lA{WDq(zs8Vpb!D>L;Q8YwLpXb6n31zi0$k5^cb??cAYyf3m8C?McFncd<qb1A!*+z@8Gyy$3#`#8R$QIF9ttDl}K-t{^}dKTetssO{`jvHVF+T5kUB?+PzK3ITjO67eL{T@)Oe-!kmYN@#I;qI!v3TQF?NI?fDG2)1Rwh!P?1Iu5DHiTE&WF+diWA`KpVTCZi}DU6wxmn(B}-U*<VhQ+=*GAk%PmJep6vf@6RNmit_6X467Bc{ij^jkXj$!Se&8;aEhV`SLfi9OBxo=%0EMMi^|>kOklkD6j5zz+<R4q(JKtUKjUe$cE_ITU#xNe{(CofzAD?rC2hvVlXn?R8Ezu0~|BVG_02U0^hX0vt;`#R*V2O(=iU0D2yO#2V?~wFsiTAGNf_{Sg=rl^j}v&hdSl&yLa6(Bxy28v_SM8UDDL{LOZ;p*|`kGc_o+=&_I_gw<N2N9dxj2#8rV1aK87`u_KIp?-n=aA_(}09!w=kZ=cm?1oMfrHCm=nH#lIBrXjWchquoTV}^*Z1yq^=)&JI9DEq?@~{-F>2=9Pd7kn+QD9?>D0<=RrQ)o4>40L#zMX_<@?D^yA*hG+=v5{=nT8%0tXiG2fE_Ul+T&O07DGda{T?aov5Lm4j3-bY?ud_~wn%F3kHZwvi_}Zq@I#E5YFIaxAj9{9hG)7mTGtC_Ro!D*i4t}oo3M!DU8Rz$KaN<Qqz-LF)u4r&fA|XxMGo?IW63d#Ul)EtjkYowXD(46>cgvF0U)2Ph}pHjW#~a{u<I~GPnSDT*;a^L_br3ign`KMm0n$jl49mKBFuCIMXkk__p=Yy?rF45PkeMQn3?fFaX9z5s8qS$#<b$YXoiV(*~67wl+qa8R2;LGl`hB+q~-xCacmVm;IyU<Fw78VtW>3gOYlP>Rg~ASF`z#(a%;{irnOms`Bqw@pLKK|-^0a<?B2Aw1Y+6I?j%ga7#oBUUR41}0V)9&;`<+g63%yb=-j<EO{s8{Rs~b%-Ky%>ji6zw>OQCBg=gJ`eKhojq8oFfIl-{%<I$nw*z!1vYg{z!k`o!M7uClxw};}(pguLtJvHdgv`XI)MP-zxWgjL+j6i<f(H(V%rhyDhw_qQVtg5NFw{6N0x{*AeCRMnhjC+F&>cr7u2v<m54uwD~LZGUW?(wwsa-E46m4b^Y==&VffXH}lmnDQGn2=>#U<d>$wU`w2{AeJzN7w!Isi)r)#lkJRR#-?d2NYZ@BbcjHau#^AL@Z-*9&Dg<uBdN~tf454C6h6=G|ft17*l=w_NAJn00R?~rnwT5*dkF5`USZY-pet<dO6Uqv$!u@_>yw5#qKesFeZWSM#gJarjYB~xBJpCR}`<X1*)nWDiQGs#n?$ZXSK)Fm`Z{+(L6Q1eXv~83KEOYhVE3ZYp53i)5hwPc6=M-v^LJ^Ho|r}y}pc8*3Q59u%_{$qM@!3cC8Dh=Wl#Ab%&{w#t{f|jZ`x9k6~BmM*aY~nUp;h<@j1EnY(lWlfyQ|bYb&|3B{p!hTNKd-cN$yPwIk5EN6+j)|(s6s=-`*HZ)nT!pA?lb)8ICiECS>Z(*O0LU=j-ysVj-({+JDl{HN04;G3w5FU~8I<-u7`Gd{^dA2V|j?P4#DE6&4O4FVuziEgbDwt~=i8{VyKw-^dkz<jgM7K${?bJ;*Uo15>rrtJ-WV;fay02x;%$QJILLiVQ6w)#gU-)3LMhX&`VBUpYEUr4aNE5p_9v-HPl{t51j?@GWfcS!_>blW6Na(l@N0r@>42yl8x*Gv^CBw{B#nvS+TP2jfjMkw<QB{4NR{!Nwi$T*|Fi1@Hj3SJUSPT3T0|8h}qAR+z63`ZJgHDO9GeYUpeti4jNBN|EO)Y#_Ap{5=0~$1B6fE>A>wJ__8mpDm=lg_FzEd0DtJBUX=X?7O=San7ff7#20Sgey8sDQ%C$;r$L-_s{zUp5g$qor0jCH!KPp9ptFTP8+KflTsEv0YLI^lbKRDNgvh>RjA3{*(8(I>|De=}CtkU~o5td{<(7S3pGt<p{#XN(rwmX<y#-^N*`^eF4Qb*~)}pP^%ReD-~uvgy|;{l(hV;iK|JDnCX@Tf{q-10q4n2`52;6H@5K|LsFdCzbvleCR*llrd8J-diZ;qg~_I3SWKIp}W7eRla<){(JZ^k^d16HLwPql@yf)m`Z*5?hwL%^{cfL!fI=c(BXglkFck7Xdeyy8MROp%DqfD=Je5hFLaP{KqN)Qop3Ff-$D+^bEtlKvCuOdF9CeQ@fFUD<?b8imj{<gQwPPbk=ktj*=2+=Uz{)Hg`5~7UTlZ%zTsytm;8G;IT@%*U&^o7gd5<R;+OCFi3?0jj(%4M0w)VnQWjtg4v35*j3QjFpX~R)O4UoFlv^=L0n3#hmP-993^G}TFS>JPI7)tQ-TO}4QoN6f@7+qhT__CuL<2xTsdPWi-5&j{Zw?snu_<(i?GcOLZ{4-0zJQN@oM%6w?Lw(+lsJ(hD=Bf3lGieJz@XEvij@wR!*%$r;e^iI)&2WwZYxQVzwoOW=aD(&;B(C(KYc<bwr=GV3Ke5jH1|EoaZ}Y7Oh708Xc>qo)DyNqkSx29fieIaQ-JJd)Rn-(FlOuYf5=C<G#RSY;SZtLhI1znC{<iZ@C21bsKl8k5sd%<kPslC0CO+^95^^0kqN}{a6Fo1`5r&CAxBclPlU)KhJZW_%V0P{GZKNs5D8%5z(5I`0`kHbAUJ{^q#86Kk&WhG8WP9Rvt8qF??3D$%V>ZXM%QOZOKy6mZ_N>y*^ArRaH{p{91#=HaJ{Cw>F%&`Ru?;zsK09+YvD$ExP^`rh(BUt2ItLW&xHn=1{NqCKGYSVWbn$2*&@v+Rp%QHn*`!BoyfA8hz1-iz$Fg<{1~uf?3iQ6AtI>Qw^EOKZ}-jKf;7do4P|StIVGp;tORSLyu_QoH22$~I}klOKoQVT<9ZxgvHl57$RS<r2LA)}BDM^PL@X>6qYl_=B8xW{(P9-+Y6#|llzTcAox`{>ciMAuDq`HmIM72HzdK+IT!-1@U1owLXf$L;xa#WOi>I&vH84s$D3d-2+w(i<+xAdVRAa5uR1Nb7!sa9y+{DM+@4*PT(<GItnuR)8dA(|3Q-xxff25^A+rWXvncSnM*BK<Z*iB}dysv4F>Q$g|vCtXF72W7;htSDgj{KFP2O3}+cnEu&7tW-O8}$GxJ5Z1V^q6|Ul)So?o_ZwRiLg;lXuCIfePTd*7suZnvz~bFcp)N!n9T%WzJu@|Kn_R5`^{%>VJ6T`wL029@L)ME@71tyj?oOt-NPJjii^TMYZYepT;`&l=TVO*C06UXJO?q1AJn>krKNARz+Akx4;_Y4%*TvY-z!?5Tfu8Yj81(XPZCEmo0%y&>6+D)p4m3c!3y;9L#d@Yv0-%d30)QU$HuJ(<bH)wlBsfZ+O(1P^v=KA9bWA`dkN%}WpNrXbmTkRif<}}I5Hs6i*Y6-WukCH-y$P@7pH|);I>NoOJmi9*Nu&sh7xox4mIxh()`Tl4i=qsL?y%IR4B!eaJWtkJg185&w%44L*!QKCEGUL-9M4g&l9^){_drJ80Z88w7*-2UmpYOTsNRg)6~61;Ev-t5XqD}7Q{4*tW9T)L7n6y^yLt9!UWA1tmvG+?-rIx&Os1Pq)1KO_w;$X#kHKd4^SNOW6x#4cOn3cLUzC}DVVQtIof-zC%fHoaPiZ(JP>rm%;w2vJltRCe4^iNh!YmiktwXts5bA7!+kr@FRbvI>4*&{A=lP0l+^k#fg56Ic!E(G(9qWplEkf<pPQOY#S8^C<R6i|-;7#-d~D@(L8l;|_~h8g7i-i7U+{~Q57?86jjynhCyfk(DFPsIaigdRh%CH+jZn|4YCti}+NRXi%rd}PA_4W{m&iNb=C%?W0V&wq3Z~`*soN8WyXiDf_p^lG;}vCv=b8W;IRX7^-}5GhwUjwd0OWM8^>EJn3FF^$KzA&XD1YYQEQLoSL7^K}7gjrg6QtCT@a{KYx!)5d6(U~bl1+Y)9k@s8XTa%06KzVk2@=6O81^dcyc}3~QJ67izJjEp(PiX~Q>G@BvQ2Wid6Bcr`Gv(O_>gGMi!p(DU&jQ?FJ_O7dnPd0x~!R;gOo_00F1@Z2eT8D10H%jMJwL=d3l#L#%FPS1fo)2<9h;nma>mu=csH6A0-7Ei}Uh*xidRT->^Pj&os)>{TigKtgioM?Wn}JDd%#-oP-DR?8{V#4kiXPfg@O-5TNe_VNp9fsO11RffO-6?NyJ4V_^p1dcdhWc0NVmm)e|OadTG9Z`}$at2Wt&C~|?UE*TI-gVC~?bAbl#(Dhyq%my5#X>R@jx6T&Q*|98osN$fs(fWsu73dosfcxZ4|NTh&b}@zSHX~ASbxaxL`{hrbQ4|QnPlA0qfV*<GvDLq3H@m~ldY_a|!?3~xHv)*};Uu$UU8k8YPY=y20ur2>Z~c-u@NCI7kQ;a4Czwi*MqBjR@02iFOx&VAUEuOJp&`$Zh(Oq}<)wlji|d*=Ij{@#u>r9H@Q(Upj?BGf`m_oBxOo4TE1?lL_}$0bsV(>&l=0u^%6|fsP+`{Z{se)CJx9}$c&7gFJx&IUiq?#mQF>oO*B}$4j>f=J#Bx{&<sI1uKd$6(Kzv}93c{~D@<W1fw&}PcIaJsF4$e3~bchL=n;M_sWXLq7twkYi^!DVgnhXcn%f)*Ay{sU}<}it3qgW%Lf(~^#r{s{mKSN{@FoA;8ngW8S=%D?~9^84AH$6n><_FegJ0eGLCltTPkD)*(wQU5+A<}0>#v=9^utk(+c<otB`+E6Y9<aE_gg2ARALp2vA(1J*mNc9oQAGma=&|JJhvk<aC;xQC+PWHLp?iTC{@8RJ`v9js2=W$rMiPnQ#V3#59MLAMd}%cy<mg6UiCW4^V^tNh<pH&_4ebiM;2;Sa;ni&)JPT$W9U|4>sALO3BRLZ_+2&~0Wgh$Gnjz$>qvC^<+Z~L_7id8II+MaCc`1G&Y@nrL9Er=ArJHU_I`h#fh!HP}uTF(JpeEk!Mw{S|uWNq|<u~Cx<d4t_rDT|KTtGr@XU8FuC@<tiu$o1tqC+*9|HwJGgi5FavA6Qm44CfpvNXfz{!ufdvTg(=7GQ}PCkGgZENzS_EHxSUj?LNf@kJ<{uw*pSAY(<gmVVB^k<ixO@Q-u%<j?BJaMMR5k?cBCfx9r23L3b2m&XHgU$aqErf4ZNj|`rqjouT+Jg7G&H%`YPWbKn$>d$to1_USb>{Qu!X58KU!GEpQ^B8{h+!$R;o4zal$_LB5?akQt{;ks+Oxsp!L-%5;TMBuI2%1aAv3grwv4#gBy8c=@P&({=yNhA~EC8BInZgs9GM|7}1?N**U3&&%>6yvW?H4PS4UnMw#3Xtgp|liW#Aa*vwm54b5>?mMh!^s9QGPiGm}F+2OoTy3XNfn}T1gLFEeKSSN8m%LOnocVyF~K=A?8(zti28g^hY-`yg^qi701-M7@gQw_)k@%+n{RPd}>G9$kIHYnv<pQvXt)o6GBE|nlg7c6_h9)`xzcXl-`i5Rkw!Bgb#cF=kO3eihYylQp;ZuTTyMf$TZKWhEkT0F)usmM5BgkEFG%G{%XNT@={4!T-LKho7lq+8eORF`Im{<P~96ZQPs*5Rh>L4sv=qyAaonfpf6#F-$SKj)zS5~+u`>9tx{d^Uk0i~A#+$?o~QynHpIx6Z+#PY51h(te6>YIZsxU}W{DO?p+<Q)&-7+k>-9b0{Po=;D^Vh;i~MED<<!CuO;Y<iQPhA0)`#~s@p+|%A(1yAe$Yxpnn=XYa_U|C*aIr+VoH=8GWx0-d53tEhIJc;#Pn1|ii#(4o&&ETygc^A&BSw!4_#GQt?OkA&|(PC@u;&isTGiT1i06zRH)UISxXq^5k)nN!S<m;uYetb;T1N@(RXmNZ`M0ZzkPZBi$y}JAb}!<++>1WR9yuVzSpck!&x@|U)MlA{g4q<TXd^ylgUJmwr9)Yz7U!%$Dr5G=B{94)C@=eM)?q2c+Oz9W=tPggJi8yx_zuIwZAkmjIm_BYR9CUa>a5B;5RpT?ox4B@&PYJbHJ$}n4xF)7k%);ClbWU&h;&e*)fKkE3|CL%i)lD#KW4MTT^@v^sta9Az4vN<!I)-aetyH2*lu<j{82JMP&e+m7+T>q%oM~={%9}8JYHvO<-1Nv*tTR(ZLr`V!|zBQnBaxzAct=mIg7Dy>Uqt<MbZA2j@||Akf-^Ib?L}-dRa$(iAYu$mlzABcm9j{s|{3vh}~ly&Ya~+7VH%V|)g|+wNNTLJ=jC!RMy=Z%W6N?;OxR@8Sm{`B2c15ygorQ(_@YS(Ta$!BEqPa=Z+<2X05Vm4N-N0cxww!hJP{%WC)j)4E?LRS{*iok{Y_OF;PlY=>aQaFN>>QG1>&Q42ds6QOhim)`=_+ewAzysA8{r%vaBU!9KV*Y#ml+2z`s*q~UC{^3K=PD%F>6D;AXK|1$YP`dg{s~7G<qB@j>Wdg`#7Evw70H`9h2bTntKrUa#Y^1%^B-K;a^;b$+3r4c$3oq}Yq#&$0nLiAyU&GhRPQtFS%(_Zi#^(up1;9cBhK?0}wrhKLaeQgdS`fP|R;@40ZWd2BCAJ6@$nA)SX1wTH>y;@CWEQ_x_GUE=#Wghy>B=SXr=Q3@tZVgzqewIFo(8fvdc!K%25$`evpoL0Zq(;por!~2fq<J}n7#K5i1m(un;2ge=$|E;rtSPLcG|69KfvH%El_V9m&zs!F7W?(DghLeoaQ^)G`5L_46h*JzfFcfg<(GAT!au-V*a}x=?@wrtIk03&eI3^I1OYdK_XqcfP%w})2`)fC6IpE)YAHV%OOp}hJ5MgOWVK>H>w6OOpsbdNF*-Xjy?B^fhSrcQ%)vdR67j=cxGNs-Z|3Of&}86$SE4zAgy#-1g}gUxumAKL&OIoPm3Nz)mOYL@uRBBKd<m~^+|uW0ec^^#tp|bbyrAcd)@dX5TuA%)ks(9kRYA!?C%O*ATYcl*Uis9abNNo-`B<(>HBr_*D`8T#MD9R*iGmO4Ptic8k8`FSE%H*R52wcL-`Z)2$e|-@zvupm&o*tO?PJwELI{WeE3}tQs+TW_V<rW|2J4&`=)`W!0aDmoM-hZyL4m>WwWkP6?WtePws)$;~~Mmd|&$8y4zORvQ^LCNI}3Mt6ozi7CmFj0uRZ+|8g&t;*<!=#NA-{ou(zz8UqGpRw8M3U|K0f5{%6d-&gEs!9dsAF*OOR@ehpalNHqtOEx$%tiW8;0JkU+9BYDm(v`-p2TY;9%XL_9l62Fp(dOCYG09=8gvm0Mg)|N$zknj$7EKtt3k*_V9)y*@l7F&4#IpP~SZ>bUI5&4mDbOo_qM^`>Exyu_ip^)%9-(*1iy(2?aUD#3hpzryJ~BKCR{Z8@<1;?6Wb~I-HMo4aq0F>EiIVMN3GD>n_Ei@x#$&3r9^Orq^b#!g8heMl$}~n|I?aCh5X7?DYwR%pcdb3<gnoJBurSY_J7_#P{sY!tD)f_uULuA0wVF~6FG@uLW@K<2DbGSHnX;R##f@22oQPOu%t}zQAzs~EQ<F1@R8fY|_gzZ^<^TaS1G7YFX;Tp|0%cMrymKGSWuYn(5<TXD7_inVu1Qm}hI;`#(8@OYH(n?8+<=>ozZ;LK>c<(`SFcwmjrMK^K>9PKF0()Vo07sk+B|FW-8aRaU9P#4;WRofpW}a&V>QkEmbm^ll?|u{UPtsaVWXt;D8!Gb>?2px3}ul%S0~c3Cs0(Z&Yfj$`ljdK>72FE`ksfGzTAm-!n(`uOhdLsA(~?|!aiasIfuP&N;~Q8-sDLLj3y68PX?fMs-ggbvuswQOQdPi1I*Jou-QgR3fZUd1{)iz_AZya%p}8Jxy)b;mbK{|)yBTSj3DcNhGV#qQCj0)mVSBpS7;v9d;C5tjZ=+z2gwzKfRZ*KtXX!4HWavs-7OQ@@fsU{#Fnp6yUJPGo81b2J&b+59)mMssIGXHYt_4g;!E0{EL!H(B<Hx%ijHo66XZVGdV(9~Afq>&v^cd-2~mLq-J5H28*MZeV}WBr6v0lXk5v$`a4Z>#V^}x%esQelI&!yaFIY_xB7fw>F@?Ejr$-c~osU!Ub*;3?d7{+@0|B1bQ|^dvNi}9yVZHXZK9tL2a~;o#dGHqVktGr7#?Z}g$DkiQTWzp9FBiqW<q9l3)BprwoYl*5bMQz}iOl#TIBhLN(5?1<Iq_BNnTE)fo(#Y86<iftT&%OI(k_%~_q2*mw`W;Hm1<6Rwa9kEk9fZ8_2NhPX}*~=9LSKJLh@$m>!M5O^TSuNbD@q?&m&F(-kENElFzvSZsJ~Iw{LuUVHS}sYU`JsZSVpf<j+Io@enoWn!_VSAJtr&x~{>))fG@CDo|98%P;h~mRAQHrDeO<PYPKvc*lL}N@CTQ6U@*?fGn<r1yL32DoSHt8u%rBy{@Y(z`S7z!&&jD#avfEvd)jbr3LCaV~JwQ>?}DK2~1ytV+Ge>MDa;(n}1fVxo*CLR>Niyom8F9ECgq?#{9dkGPw?&bEHZy`1u;jTm(}x@{+mcFtjBVpPl$-9p(;n4Z=6W$R@+snG-2`zQ=gk2GCy)Sb^m$1)YY{S?iYZN%}QOTGadYUPk;`;QDbG8-VR5Nt2A1ae6E-WzmG4m)w8C)ISPJWJdrCu*jxi7BNe0**8!{+B^mCepA$`lm`l=PHBubjN3CXRSd1n#n=ZrE0bClYZSBQAzJ^Q`H;EFZxJwexH-EWRJKKV%p7-Y)~CRwK!MBw_vM+Q?SM3i=#Wf9ER|K*)VL<oLCs9O1Kbz~9zdpfm2wJebxq(7ZcS?}Jgxo@L^A+6t{t2<2ps6>Sr9aVb_@QFLkVWKNNT|LVWcvbIHlzy^myI+A%-S7;P`;LVQeZRG~sYO0MuWyrs2xA75Hz_#Ih-P0TyFTb4IQBJB;}_KYmHsI|El;_nE~FU7{{D4wa$uSdW5|SX!vbi4O|kPpFPwXTSi;N@4J`Ueb;1^J#PN#QbT4U^+W&L4&6u;~y~~KpfTfZq7%Zwe%CBXC9nrPwZPh(42_s9@h;|9G{C}HUVvOua$8tqt-5*-_sqAGI<RPamK4JSp>S)-S*!8xHO^|%#Gj$XhRZIAKWPS=1a-)TTA=|VGBP=WtcS&nTnA_WyE*lx(^UfHwv*XLLHlfs|iN8d{Ev_d(RQF87G;vPc+_P1cXC847muq{Y)J?okpXrIv3uEU0YdTPBOv8f+2+ak+<Shp*IG&0O=+u2zQO;d-;$huA|Na7FcDBD$d>lP-O_nNkJ7Cz+ac_ss7abw}Lp}p#-RwQ>~B8jzp!X#JR9=N2Q6+)j+*Rr66jv9UNT8ZE_YiO2`3OC8bjMbe(#27Cf-aU-~_I`^Mtv;U7KG=8yNeVO{;|`Fdp~U%5y29MI*Xk-|4(%ewHeRq($SMn0PutKl^C97J)$NX)964&RD-Yr7^In?=<yFzU6p=ENRTlGl;9<bQvIf8R<%!mq&x6uIbI1j9iFwPv3X1DSm%oX}u;YgCORbTaI@M>x9p2RaJb!Eh{+d5_!yuZG@-W0Z}61ObL|LiJeZqlEkc=`&tYBP0%Ewb2YyiX#6xy~VJ5!8ArFFo83{XyvR<z$by=G~zMzZ8;yU{<{~2uHezET*L@xjV9I;eWXX}vy3FJRiSO?-_W%xE)&S1_KT7iTDCOs)*$8jV4Lo2O+c>rxqQzdm<*F<b*L_rx}lJWv1=5zI><~;S^cusbh~{;L7WA~Aqt0ny$W<iV*@TX{RtIaTMPy9r1A16EL0RPjpE6$g&0GcXn`6E^-!-58G@GQO<bXRYMVkQQV}Rds5C}WsC3PlBTf!o>+mdNu$T>FpdYxw(dQo0b~c`aw9!SrRd{C>=U@vNq7v*ew7t%nshCE|U4<m-)02FQxSEAeU5Tb6cv&$Ie$LQ7Tp;?!rXjOJRVoh|1_`+&ZRF`dAzj^9z;s@9bso>$!_3dxf!E=T)rt792yPZR=<i|;(^NhJU)KknL#&m_Wdb1b*E(pJQWks1+_Y2=0~|Zr_CuUgi^v<1Z%qhQvkOdTvqhqfb2sgkvu+?<W0Xy#$732b^a>PuTZd7Oz>7f=q@8nGLih*;ThA)oo?-Nc-J<}MSP=*H8zht$mt-hi_Qx{c{-x0DVrrQ1Opt>?=K9$NDj=t)Qr12X_t9=Bw&zg=nWvg(X5~c>m&2;Y!Fw_kHIdOQi>I6Jf-N3P_Lh%H!3)$q<!-|UyYkm;e(y#MkcuVE5Gh-afl#!RnYRhmNCgV9IZ`zY7}jn9jQsv2QOHWao=yDpl90gdeD)f+^lbtx<_bZ{2WY&6_n%>d)u~h8?DDh$wHA#4M_L}z+EFXc>dxyeMb!)Z6eraNQe|L?3*!jt3u!5djG480H|#Oah8{+UNO{D5ly;{A{pu>6395^e20*I<tnyl(_$p|SFps=SB4`ugHoflhV@!CT)^LyvZ>JFTI`IlNnIv!~e`1pwaOONXq6x*_IZqyuLv=T0eU%O#0#pE~%D^F`rDMj)wxTkIUjml>CLaDCyUMSaC{u4+Paw3d0h8ObD4;<*r`Z6fJccPeM#qOCiK>XNCDgIH*<CjAQ~}*>UGy4$oGccYZCjt@`m+o}l_Xk*r)`^|3z$*j#bafkC5;LS0f{etb1?$Y366gXj&&jHtY(T5o}uQW7DO&dn0t_c3r>~)^PQ62kH@t|r^&5C38l7yU!cA`L9KR`r^X^ze%&xu8H2CYX{d;sW6+_HkWerX{Z?u#I=Pxv4mSqsc_(aCG9(ly4%v^BDh7|c<(|fy0eG@pJzw5c9uEx5_%8;}<0k}}pAZ(%y&Y(A!NcU|aV8jd(6mE=;%LEi&ww>n?r-6%O8#<O2CmRjx!s6dGtyrww26mnxLz|O{esnr`%Sbl<&eXVib)wn%KT|(YwpNwXMo$~Q2Yf7%nZ<7rC|m*Tps-o3J&p89;mG<4P0%+PYh=kH1xv(-daaW%4QuAtqR-Ga#9UcLV#5+J5fVG6E^Y7(jF8MYNPDjvi&oGB4ApXO&Q4QcMA(AaIhM`{0(uAeoDX{EH@wwTFyTtAm=8kBD%mwuy0C5nv`vs`~m9P$`~2`;_eF--3BJKFo!ixj5&hI!;Y|&>K87VL2*tr2UMU&aCQ#0az-d57v>=%EzzR*<-JUmZkx?$+LKmva@WD1s$ODyBFs-FA4K3CfTnn(Vv;vc@Uz6Erf5P2cM5x6I3IBJuP8;O$$2OeSnz;M5YJON5{;Kbrd#L07vZ=gv^Du#-0vsc{b>;uL4uX$GX*50$jS-;7#=MsNnVIUMv1JCk|oy&Ek%fUS1AIjez6+&MjF3%G)=f3<F_YQx9-47DaLSGWKo*I3rLv_c0rCAgNoe<k11de0yUtQJMJ|RcIKkVcT8ou5ejXD7B2|XDftuwk>Q!<gJtbz?C%W2N{`0y1SWiq28O15-Sc5|0e2VZU;*%Xh(l~$<a7nuMY5xn+x)11`)9E(`ZY7&ID;mRc7_YhvU*ev;qZqD8Jo}ZvtI-w(g4M1cd)cW7CcsEP_v=iPSCvrQQ=U!(`<%SE~*S~qyX#o<-WnQ3*}LSo8M<%`Ag7;NE|6lklFC8?0o&)ZMLYLcPo~bX5k?Pb|f{2mhNWk5Uxog%h;J*9BEWV(A@oSO8D?DW(DmLQz9R!zFj(X+bTVc&hd;cdyr>3nqs9*T4*kohqHtN;htVRc$64EKJLIN$E|hiouS>84H%_#zp5`m8!IlAQ#CktJl^q8<FV$#zW>q28B4sBep969XpHM{ivj#^=Bxw<_$OhQ=rUrRTd2k*C}Js7li`8ANgMH6JoQ*Ix7Y})x8K!dAeZWq1|$&1cRee#WUmC8M}z{k0~G=SLvq+k5_wdPs8sO*kJZBoSipfb1(64VjK;YNN>A(`o;vr*J(2`PCKJ(B0Xf`OL7N4!_m0ao=Ky6%a84KlVbP^^H_niW3r`)8OQGff{U{_Y+z4Z!_2AuADEW-IXIo>El_-=_HYHs1NSJ=HhnCOSWAykw3xVwfKrvX}dVIi%hkW5tcs3%$J4+b_M@G;n!H$GEA#XDTvQtWpli}PXcda}IVa)1N1ULws0KqXY&HG&yS)VJ!M@_dYHJD=(0MivHw;DrRoNLBTi55fgQ+icvKUz5~>=o#Q=>jF2t|l}C5(`38!7a!2O#Uye;115~Yj`RiFvj3m4Zzb$qA5|8!M1=x>g4d7zBKXSKl%tA68AIdm&^Smjp~>NWG{og1y_KJ^qfz8r#Zl*-^H|pOqH;%a#kUo8U@;0Vg_*t$TI->_4tJ<amsDLb`rLSRX2vY$?%&Dh)3OPP;RT`kLoxaUlGHpYJGG8^D%(A4j?BJf&xptcF7LwAd%3KkT5S(tOg}szkMoZ_x#u<mK3R=Olv9clyqwbu_(VEu19VWfEr!7EJyi8(UR$8G&WT|qzCgH*KcayjRne!{7#T!41|Db6l=)|VQ;_=ki^LcYOP=amD%@^f2&f0w|UPt@{bJp`fX@1UM{<}^$Cc;HX8|Km3lj6JAjoKT75K(&oiKRm$c}*Cq=%_9nXk=P?3tMB9}qdibmNmRBV6H)i8wk=I-jl%YI&UtJoD~2lZ#05;SLuQR!}iX+pAwowb2bS0wHzgf7*OIc|4=Gza^3=^8<s&ypA!OC4osgL3By^%LklF);zuv+Unh%WeSN#_RhF2eKr77t$tj<aR+*F_d<UY&lN?IFd_&8n0%>HUn`^2y@l6qD&*3X~BE~!(4`#0nN+a@SGMr68aQ$)s))t_}i15j1Djz4XeR6-UPSyoD{cpJ5toeS`}dh4`~KW5=`~7T*Vw;`^bce)fYRa_#(8~OU4C%A|XGs(0qzUY3KnMmwL^ft=G=iJCoQ4@mE1k4tbIDg5`5J6d$xGfm=p`z8h551*1uIL)n2JiM)}m*{}L2)YL)wUWtR+=O$T)6HpL~Q7+Vh9K#DKs1?F<p;21ArBt?4Gl0owcXye$It<@r_jaJk(+Z099N$mIQv<)9k<RB}qkRH6wgG-iPP3mgVcH4g_dwA^e5bsuF97r;LTW6&7218NOzSHHHo$m?{Ju|23P8OTLdNNk^2-N3c8`p^Sdo?%BB!)}DY2-9JtK_p7Rrn36ZK{}OcwjLG^AsiK{bgMa+d&ZtGPz(^iw$~pP4zaQkPuwIu?52Z#-g;rUsC&s!9#=l;(woc-UDgHRxIV3l8_Gj18@0QMh3(I0C)Uv#ykoKOmO~Pj%MgHOYa+q>zuyUNI~>R2dxLFGwIZ^7jCven){cynf959Ss}1R$5xf8XMV^pg&0B1KZJFk?kVVK5*x&U$};qfLJhA`MYK3;K?-ZqHqy&)&Cl1t0fX<Ql8rjnLwU95qT+|J>bkYtx%tEp}R~WM&ZJ3bTuN7QkmJP+<yJmT1G!=gjPs(|1&o_7()rsokSoRnz6cWQV&&g`9{jifxNeU)i7i0CnrOBG^Hn_64=wx@60_!QVOWiM9X^#NO4Gj{@mkWYM4-52-&tRXWSDDdm-QJ{Rml!kwN29*~P|Y)BFC7b|-}?L5Hv2Qn@*SF$|GG%6Sy0Xvdf9gIye;vxL%+BhdcK;Tv{h+f8)U=ahm0N-e>?IYl+!^2JavHMqe+G~j=}N&5=<bv+=@+x?GrY<5Stuhi{JX~7W;87mMS@DlT5N{8Y<4sZO$Ln1O?sMzGz6VL|Y78(kts2=Y*Z!KK{1L4X+UNibhZM=VZOe<4lK&)$9AN&R003d#H)vq&tAyD9W=4A>*0Pyl>j5SvdYmMR{*f3>Mo!uK$Z21Q82%OFB;(6-GaknX5d*lUF7|BSH#;!Rqk{)G^i%OYjG;})H7^#wA$XSxC3IygKHhm(%kU)|Deq?0!Bo?NStR8)pXBf?E8=iDg)+>ORgawIjyz4OkiHt!yXSgTJ`VAo$v=aH3L?FC6!o_=RJ{B8vj$L8v3BZb7#$}Vkw1hqg^}TXTy}(1FB${S!$Y3fAN9J)QeB?7$D3r_6D^SK9MR6N)Q(t+@G04l80Tft5leh>sU@fjIjrHw9i<HH14d*SnqmFOND!4(oQr^b5$2<pkYLpNc5|RhigH$_haGf9Xq$GMdSWpFOD)dxZWxlZ!^Y4l0aB;hTxV+8tWb@ko*e+cukw)D9!61amq*tr<38i6*kM^^5{YI~Hh}p7F_!Lri$_@WZmzBZUUYP^7`cHoVL#H`xngl^{D0Y$&R#0Rbrco7I)t(yU#S%=XDyq-1(aHs+`ePPbPgZmlGHqHBqerliq`64YT-61|&tZQ4hwC~nFth9^tb^-gI446CQ=q<5WTukCv*BC?P&k;~LmH11c#P;0PO+5<mvKuuK<}Rk9+UmE)#1V7*xUcD)E*(b>A=&H|4e$1rI*|gT7^7c=}3;e+MGfYMI^34Wvjyju=8HMwRJs#ttSUBv0UKBYjBlA-1`I7SI`9|BD>Fz*qG8rxON5ZG$Xz_+#$Uqk8}XQG9_G@|9+He$IuYC29>5;*4?TPrT>}vjn5w@mck~fhB9)T7_-_6`V*o<xBFN?SH#}{pyST+32=>WrM-wKi}pA`!JsbOrZ#l8^I(Es&jNtNNJTcOl4noeU8N%R#t^O#s(h3r&=W*AMjStS3TY$EFc^L~z2hY^J*@=v$su=1SEX<atfLnB88ICKqZNYKhrs%*LN4*(>><reL1J6Hh6|R1FTP^N!zO;aqJ+3O(CaWHSIB(7wMw`;`wz|gvT+Lj2{A4KYdO*f;)US_#J1(9qY}%d6ADNxe-#Oe{bthVk+CPdL6W`21K}uxuhC-8<<TdeW>4Ijw$%DNaqvVxRsmjk(dmDM0l+MIo6UyA_9=Y`>JT%_;CQRt-=MBNCMwDqXu@$?j=Ky@f%+zQ+0ZJmHe5kjJ?~kZiyS~jBB3~eY?_nZ&`q`efhQhM3re4WHGbC)D{#{%x5iZef1ZiTc#dXaPnA9MlouxV{!3Snw+m@suj7s)qKbKu{fu2}jOs@>*+f(QEOa%g2?UR;r&J9awZ2gH#0pN$=WnvP!I9v7BoW%SBV%mske=xq3;>5X0O8vQi52Gb@@a{S{fnQ|P-=dVwo{fHXt^LVXOgFth(ypH5jT!o8E%(UnTar^Txd!up#Wi!dYQQ_)#n@J1!*0)uE{w$Wbe5uvYK-=h3Ja*VgDMJamXgt2y?jGn3gB3E;$-rC6-1#%B5X_Ai#r6Q}@%y8qH+Dl?dx9j3APQ^7mV0bDd?dTywi*6apTMaN@Kn!#~3`E6T8ikpr<O6wUj_2}RxC^q%vL=na?LKZ1=_kWayQ*pLg-Dc-Q)e>Ew8JVwBPFbe}Z{=>$W01F)}dIsf!Zet8e?YCeQ^`nGR?C9fsR)k*((`NwsgO{FxV@#1RM@J!n`Gl?H*<JzF$Z5?3>a=($lDQ#B#BC(34(7s)ghI2XZI@a76(BG2aFf-dQ3k%TTndbDzT{FyaG@;&<nXCBuB~xAhVw#NXo^lgV5Z@haoQ7$Q30vXFcHe4gzLndnFJ>A2pS2Og>0*1xiq_i(<$N8>wug~se{JjEnMlBC7Oc^D_Sd>x>mk$mD4DgNLEe{{b_W0Eh~oAcyw~u#Ml7oY(XIebAcOM?rS-4A#eS!67MkOcw8z|J!I|gz-D!u>)ryLQJsS^Tb<CNQ*o%RMk-Qq?oIY<RHL2nLUai?h-$>PPW~J@!`6X)X*MSSpUa4zmsUIHGXWb<A+F#l2`?UtkCuZLAb~b~-J1eQfhcjH3-l_v7tCUqX^u9N)ZHfz45ZgTkI@vDlD{?kvl=IWt_G;tXAelCX973LpSDqy&;r*LO&rqLR1?rTvZ!n0Fn4<hMM+C<@Oh-)F5U~9NBUNtO)Mz42XN=c(-6c5N5ETLHBe{E3`8_vW8oMYQFJN5T`~_oVhXGW><A+<#Hn})iomovVB#j<qatSfc#w+C(J;J+)nsgp8RKjyVPaJX8;c7QnE#=(7^MrpJ-)E5|C`DkT~Lpy&#jl0(QLgR>7`kuVr|VjgaP!^Nnf4D$*{hP%`8tdOwzpwv^E{;H6i8k$%m(5rVS$#xKt6B4ysY^PnMNYY}5QtXm_`BRnl!>3;?_r5q6cuiH;%#K+OIOA0Y+6XXZqjNfc{@Ia_s>2e3}4mD!j-pb6r`a}APAmW-&Bh^_<j1{|#qlp(xxPA`s<ZZw;%if%x8K)Ny0iV*bRJ5^pY;$|z0uW`z??2M;}Ox&gB<gtupq>G)9WosGXraENbx4N%}r}SLQ)nW3LHC#3MK<fJk`DQw;B{+HCC#k$-NuY*Z+?Ja_4YDlq!f;QGUNB#1hiT}}NdTV<tvRSh2vM}=Q00<&w2WONT6spH8}Zy%rp&=?i#<>|v@F6Du$9jyVGsroU2r*s*CVQm{G^(t^sSmpk;w0wQ036DC3XUh87zn;Kxnok@5Wk?<q6t`S5%UgIyrFA&;VB(GdTz^tiRJNjZHA%35mb@8^2P<dTAWNbSRJfvWnkc4fo18+bPnrhxh4c`b2l&y&XI;uEA++v$XQ*w9svRsTkX^t*<Gvc|=s<yfbr>$$(?=i9dv7Sb=Eh<~HggH1YCS)9Dv*UcVy<z1sC5SX+NSX<G2PC`MP1mI}#(iLQtkuW}i9aT4Wcilc{PZ1KU)cQkpNUAvw%SDMnq!U@mR87%G|{MU-+@|SeDI`2#3ws{F$dl*5T7<u4k<=a3+1UBrh8CI-U)P%W$ZI)6K<l+ccWD3FmYb_$$Q<vV=1*K;D1A>E--9$sT><@kOe~(nrf{y;GpK^$t(JZqKnAsH)p0MT1)5m~5U<~*2yYT=nOwJx85^(ooWV$lJ5Xm}{vvPC<&^!0pJG$D(RHuLifSv0ak~r;1zbZJ2p<qBNAk+U6Yzc6K;6cqN+`la!(wVuh@q*D<0;KbQ5oXYkW%?IObO^N~THW0f2&cMntUZBg`SR!c7;9s<i%rq@jDEJByYYrG6;v~w*^4r>l@tEZI0f{s^B3Ix^yck_S5G&W9)j5{UyO;mR=~^)KkW-LnPOomF0v8kT3#fGY3HZAG4>n>jTZCLv%(JfRq@Qe?|p^<Q%Gf@b7tS`U5S(tv=Es<bHoAHP3s@Xm54_P4Ly=5%FMd$`KgfTTD*x@if}_e;(+W~_x?m@3VbO{u5u7Nl}JhL)0ZTQsNBcvA+TkBtAh#h2dbG%Pv1iII%|o^UvhewE{UFTK%G)o8L3zTzPyOd9J=8K{o4zqAuY#OY<1<B%K!1R8(YyJrfuDZPFb+-PL@(3s7D?8BD`9asiSi%q)3GyC{*_J;0~og-9roPBmEuxY-XsQjT@TEfW_q<J044=35Fl!BLr=Wn5&v_eYm+VQICP9cUj+i*q33_zbRN4k+8+UkTJDi6CNIiMd4T;qIm_!fFFPMLgKQtZDTa?*4f+P#bP>NVcPYnM4+m!0st0QjhaZDax(3BXc&Eijn(?PVWx6GjYo4idC}Qk1S_$z7%liKoAqfD;N*yD>{Ri_>O9XFYzU|lSPY5xn!50CvHfT>o9u!&mLX_W*Pwgt!zYZ1K%Ww3qz5}Rw~At_#(k&Q3|*k5at$Q|{Y==Xa;LPJTl|QZ37nfp@FL~qFNUuOXAgdksW6;J@5-rV6PJ;-<S)iW-VVbZKY>nNaB`Ay;XqaZv(zTDW-XYf@t4M5Zu8UP`LT-9VH;2kwBlJc2(m4Hpu428g14BfjF`FQ+dj;B4=+UCXTHd;;>3@}|H5<PZDxcN{Da*(6UvilOS|?3sd4ggVN{J_(6PnThggULy5(oP-bSsE0<r_%1qn<%s2n?ol3(1R0pT{55l?viU&n$UUU{kz3dI6qfJ3EG)UHoN;we(#i-Xg*PjQ7+k;2lz-s^u3KftCUJg6(sl$%$Lbi$DWtW?+ZmFZRSDdP*K;r+xLMx1%61kteU8dK{g5c?Djs|~|RpHvj2_S)MWz=C}{8P~CRwese#Khe4$V>T9pLpGC!6^hw}=HdyW)9YU+v<<S~>H+_gtGVA^7J!cm^FPtqAHTvk9{PtEZP}Cf(m*P#eW_2xv!wM<iwKsi!J+p9jJF2#A94VBx%+bSbErwh3((WY16t+S?###5|L^IsWTEt5>ni3Tvk<~j=8a97!OyTN#ad*E{>8&#aD(LiL<5!E0q2wa0En}F#ea8Dn5hYpw8vEYYC8*S&rNLacIKJ&%Pi>_h)?u$HSg_~3pb1i(+U{9(WnO&jI$4RdNsku4uTFh7NS7s`yo&DJ>K!=6WTD5glm^WRLB6st@)pasHIcOu43A#%Z;YU-6O*&)!nGD7SicP#{2^_>4Z7zlFK$_vuO~*<WZxTW8R$nRfEYMQ*}q-d);Tzqjr%QN%;Axg=;ph!P3sCH<<o}QjNJZu}zjL4k*x{1YU`YSE^iIkG0mv*n1K2;j-rq@QAq$F-7&n?NvjMW(<#QOKWU%e17di9j=;^A$?>#bgs4h4LZ9{^gE_h!4446_2D6crC~$QKXWmbl2%2hZrly9umLV=f#=rvO{it{nv3WGj6*ckWgC#O*E>5p^c%f1cpnnOb*UN&7b5PpktJ*XcqUvdkXjHw`(Y^)G3!`6FLu)BI+W7|lxO}ZOyGW$d?|8dQyIH;)cI!Lm`C-F>oct(+%g|CUt;k*4O7ldCDa_!<>_K@p&vypnu_gXxLZU-8>(hPoar(+E}zgTnrplv-ZuV%^(TBEx%J?V-nM7fTE`%Gq9HkClFIG6=|OD5*=n-kB7apiC>eX5106Dv=adN=!}Z7#m<i>Mb~5$Rd&1vOz~cvhT+~11%rnwQk52?~i2Q7hr`J2<*XYO8a(+}iw<WY);Y)}ch0HA~u}nfdeJXRL#NVQyjuW=WX<fnZ&;iH;B1?kcYkjuq^GJI2$=PC$cGkI5`U0(Yc0GN`-9APGO#}BsC+cv*(FbDn3fj-Ja6J-#CrB^A<qbQBFJ9Bd89~o9yu7{bL)>ANH+Yeoedn=d4~to@Vgd`WuN6pqin-kgv7Ua~!7#&fUSJ+%H_TWDRG%2PW7V2uU7jaaE&7E0AT*6;5;LUsi1rWNnq_yG7f!w!xd!~{QhSUT8X7>RVL?+DF>)-t{Y%qxA3zbbv``SHdSf{eThvV2D6yhi?`rYwI)fN}r68=Uz*dW9>)H>oVpk~Y8{k)f8J_19zFtZ4O0Y+}duq#Qc*r0$r0}KV={*nD1&u1Ya?sC(jHxR7z*cd#)EtQonC^@}DTGD#su<_C4b<f3zi3|wN}W%$2?5Z`f}ny3GtLcP?CAc2l?)Eza%%Og86KxX9UF}>z3c0bAz_zzA|)3pDz?%JKF7pooQsx#EKw~kn1SAH*Ts4|z$(p1XLkbq;>lDP))=Vs{E(jinjNK{V80)uEb#QVzKCj=znOs@lA7?2=^X!a<Fe4x#dX{|id9cr)cTLmR6M8#TdKx#2Kj>VAo0V(URO>4Q5$P1rkA|$p4)p=3V$Z=tEUAh<{Yu&Cbf0*U&;m&9QLXuuLzN`2&-4rpo2!vHAuah=YaV3bTSRFC;=1hXk${yI~;>}ES5<rzfuXLo_riar3`~7a8nf&v)L5%$GDb9XczRN!Rc6R^BInp1XYKz{J;}6zpz+`qtC@n?6rs~oIksArIYZYqgma%c6m{He%%fa+yBBf2@>ZRDV}X34`+Tck1xGHxte;*R#{oYLfi9q)fXIhR=jt~D=UP%#N&ZPa6|-(R`op?0{fTvQ$(XgAx|_RJieZeybB42b=!aG*kFv~4fa}olz8ldrWNLrlnPp|)cZHcjH<nNYc6otOR;B6TR>J5<ilyJ_C{v`2H6SH2XN<bf22f27?g`H8WopwO)<YR>-(nQ4C71cOaiLMA<#mB$}H#$0^U--ZM{3$UFWre@WfE^;Fnba&HxTh9f(LmzW6~e^;sRpYndSq{0<@mikg%wl%Lo*yg5dVH<j(a)3E0detDI69@eO8u8dcD+}1|cI^?k*S@0aeof7!A9G^r#jNm0_X+vXo>S!Rs7yrZ`lnA);@>>Zl-o0!K%v;M8ay-G(mNSh$P|<ON-Zbk$;qy+`tFe(%(W#9G+smMMny<l_3g?(Op_KLzxRHV>1z=$eD)FbDzO_e9F{6s!t8qZPPO&CXon14l)~zG<kp9Qqu0Cw)yJ|FhSXtzWSy*{8bS<wa_d9iq0E<V(NX<e-E<I~44Je+Q(=!wayv^epS2n8(IwEEjKn*|zruC}dH>)SA{(W<K#oFAZh8aAOA}}{sMfSKw0YZ;nFYXQDR#8^f*-s%awX-o5_q~hqKfS1~N#E%cT(7Ic0jL-2=`Z=GU!OzpW6NkC9M#D+LQh3g$GxeGlm-h?y~XxbVCoKgIJ%u?4?w~SK@Lh386X=aN$bia&TlR|sVecWeyJG_v2bgRI!+_~If`jJ5r$wHgmIe{Lf`(5mqo;Db&z@8!XZHrOn$2EL4<51JEx5N>V1NMH#$(*<fY1wf+jB6Gh8ivtMsA?HwuRnf%`?l>bGN<rdbZM<O|v}cWv_Qx#66L>S++gYw4A{^=5S!Qvk0Kbu<j&V5Nb52lk@PIY4Dd&FnBItd8_9DscPQlzpOF1-1kcOxpNj?;#L}&v8f+2wUJNM(op#uD-6+?58@`a<)r|GuZ_oXJnV+dNK9wGh*~J@nv<1w30w`=6QX~r0zAEG5@HdUrdA7O*VGH^nu=@KWjXE+tWEdlMtS;zDlWqG_XFt3khVcV8tA`FML-Ms8^FSqO79p_bd4S3HYWTLF|Z`5MAX!fnKkVc<n$3Ls1}m4sU2%(rG$yp}AoN_3OM29=EUx^op2iDLemh%I=`;d8vQ$gi%*5eHz(tJ>R#;V`jqNvM{dfS^!pXhcxh#sMwIMJB#Ylr|B`m-nVj}K^OLn(kb5qrqKP(*osjf{iU7A?(WS6ty+$WXW$ulQ2}NEX#j@+`ut*^QyJfhhRsvrkC%7SZbLgxS263?`t<JX_Ks)j(zNehSy3OtnfR*Dw{2T*_MT;}<*|R3%VBH0<==+8c+AZ@3~6I4X1?sVM7(xB_%%!HznHiCW^IOeMvP4xX*3E9s04ks)ii8-;{DI-acv$|Q!#|I{ij(scNXH_o2`!Ay{A=IrMEWx_ga;|OWLWdg?6@Ubu~PG+wr=_lT>}f!fVZAb0%ghVwr-@4uwJh0+|fWMu4=Dnj(aJ_3jAhX!R_!#xBoDgjWZZvwQ>3=SNYkU-86*fDTAAfOsr8pvhbSsS_uRc#~$cksnfN*lcVlqK_z9kAh-S5(42vx3Vb{2m|JuPD~7JY1#x0$Jrq=V?Yv-j*#x#L|C}klwD!2)XC&xk}M5ID<r9fbfCn9(g8H8|CIICwojjhc1FEI?&7R6yVh2_yecnRsRbeqib#}Tgux#kL&T5Aa0rue;k0mFNL+Y`JRNM7XLQB&F6_X<df~IA+BFd1E0g6o{3<WOCZDp(l+okftVPFNG2ARh9EcJ#QWFH|6dBW6nTeBhAp}N4+Q5M!64QBjzzCqi2Pov}sCx0C!=Sfnl8^#7Xs9RoL=ZLB2t!1nqJ%?ui1cI_Ad!RbsM6e8Nm7uc1JWo2fk+mrSymxr%p~gp(uiCQWDrTCOduj6A|g^ykfc^x1DYdBU>K1;yLI|PX?a2W;yUx0RzbuX9kyX*rb7Iyg5|y3LS8wnvmhDRw~jK=qI*zpuRQDie>NKS_CK{I_JlwT2zD||Z@^C0&k{RG-C-K451kOCDafk94s2c1e<7dX?kdbTbCDtV_vlXz!sz3tgvyb)3D@#VryjSx@1&<)l$v8hixplFcjEv<n~Cc{fJqi>0`9i!MpYvJt*GPC4Xu#AzVc{$yP@C5g8_eLEKB0nE1+i~>WD3t?tXqPv9BN`jJGLnvrgbWmi>mH4Cd8KBLqx_i-7wuYkpswE}tWTT4`zoz{6AYX9U{WS6cXq20>Pe1VI+rP&&Zh!B2WJu^7TpN$!MN`3ia*ZfEL9TAQXybaN7`jT_X7Qw1r9k#0XI=(+N(z`f9jnqFt$-ObSFnv@OOeuqN9+PE$>(sA?LU;-a~+FPsCP&jF_L1w}0c^}n+Df^QsU^kjT9egmoGzCgFJ4XS=i2)u;=9xG`u~a`dF+r=Hfik1;|8be3WR3mQ8&eKC#-Ng98zl$I3FFxcc$%p=k!qSCb1XsKe@Wh^4kl!Aph*DD+914EGiT9ao`Uk5D4u@M+~y^MxLmVBkV^ufRz1el%#+7E?NBr|CxYJLKR)9052k^$%ivxt+mx=2GulB=jZE_kPfOO;W{V8GGdV-)sO%{m+1v<wfTvvPx|C}?XTIMWC<ap2A-h?eAp%{Y04-&);QINVmX&qoR$*_IPo2|)kcM|;?YZ6jfDkw8(Xi4jd7x1Y$1$2AU#3YAGH(Pm6BMQ7&uq*7hwl?&43!W4QSwi=qdIu`U9@TRxT7^u-7SdsOLYQVDBZm1km6nPBjAu<-vzxAsoczHpGHm&*?t#m1hg%)8|-2{j+kZfM%L2!R>%xwgCH2DubLgn_WZB@YKb7f<>)%A52{Rm5#yMgMFoI<@n^U1Wl&d3!H`EXXRfF_I8HY*69X$uSF@7>U3`=nCgMi`&IB4b_K@*_lME0yPnJn7A0TKvyL2;AfB6UfdDjC___HE`sxRG*5msz}#!ib|Sv_bi@zYNQI}X$w-piK;MyZ|`x)D)%*xR$MftwJ>k1`|_1CuV0D=z;Rs%+;C<D3Ys64>Opj9NJx#_(jpm^Tz3nLjCbt=MirjLQ8b4h{`&9uoQBxj-VQewo%NIwNGukE-Q8IKGCed*HUfH=jO)MnEBj+J#eYK^GWE@=&40Pd{ht4+N?E;J8;qg}Pw%_dcv^D7bKuuws_}o&XGycSkUPuKJ2D%wyqXB2Wa*0&e<xNgCN;i7@W@cXlad(<Rn82c4njMnw6>jj`=g^p+j<cm*iA3TajEHdp3j)ui^i{O9YJq7|s3&b2+J8RX{bhE|`A-JIL60D7W1C6jFw8b$t!%orUG$?z1KAt=DPsJj%cof=j>Vb7X$fXPQe)j1rjeo{Awro$Nt*W}n_3EGj@eFO)q+^p@5df7C1B|E_}LjsMV(#*mrvc~otY)CqkCUl_ll<d=cl-vlCCT?O+hXVi;rm2MzN2})`Q$!?X&Kuny7~3XKaQ-Ljw5|WP1BG1xJ>tIFMxBUjhEg;uh!n4vjF`3i?<IVO!i^0{@D3ph&HIEwnk1hM3S>Sk{WN8{dd`_D%9xUz9hN61F~fwh23^#8xM{;!Un6S%(}#gmJ$iP2%lzAt2@Q?o2OD82Xn7DkF5^t0Sts$?&&YDK8qVh?p3_#*Z#&|#ANR&u<hJ96mt=Ug>aNBH3<JO1^QfeTTp@#k);Z-EEQPpyEQ3Cd2_s&zU5?n}Q#n>VfdkuL&PH#x7OXW;ec4Rd$oie4F=vDzAQJzquqyOg3?MKnO+F7QPnwMl*PtxzlUQWMG`HW4j!`9*v&h>`#B(Yci;xCKb{Zp`CDd$?fa#ma@a>wFSxYqqEYbq8$uU~leX`%UZ9E0~aJ4z>Cfk5Br=ZuwkO%lfV4Uoabpt0S`;Ky8*O2z8mnPI{8uM;b<XOOd&sV;ITy%#nYbJq-@=TrLX;WjBoggY4k<eX!A21Cfbc=EAYd57KT7)_SlRX^e0CAV<7r@jQRQICl?p~ZvihKZn%%6e*f~}l>)y@=SUWw;jLiwoj{lMH4WPkvCKQDsVRoamU+Q1Jk5Kkqf94{nIu6#kj{2g$;u@1OhB#lcPH>)wcEo8)@GfK0+W01O{0@I)tNh9AW%^b<XvEg`QRRwX1T{RK|8soL%lBW|7lGv_BjxzLP9v5*1RCb0E&LX0eZ-6eZ*mKtO*Yz5@-|H@?kXXGhk8pKFba?6?CR_j{y}VHrMuZ%GsSHJB?NL?vGLyy-(H~(0FtyI?)gLdrl|ZftR<SA0NL#9l%O|6>GkH%-6aS~ex-t^rM3}DS045Vd_xs55UVs!&D{hy#oo$6b!e8v@2N+^gjn@ZmSy8}{Fdw3p606Wo1WEy_O(869HQ@HW=C20TsEc^a0bd-z`3GkUB-*EkAPmK*o5)9ma@s8?|0S2s;re@4IVMDm7V%|^-^TEX--WdRwYjCoJGIEHV&Mm1H8cgI#YtS6iV~DjQ*@G5_(D~Sj>swCA&GDo6}c^zB~cuK86#wZyO>%^RXT*7!a2-Bh65vKVL$WS?6*w5Q~c*0>S&})($6q}GPP_d_F&;h-~{US3%-c;=BWK*>yz=gEk+DWt_h{@I14&Gmrk5vfRu$|fykPfSsV-EH{$;RpTJ{eH+M^v^=xrrG5Gmsm%8nFjYK^M#-w<z-gfmnJ?Agi%V!~e#%gN-ZZlpCD_1nXUcth*!BMiMrMbm&!nXb6#HQ$v)Zi-RUCj$+6MR_Q0$h%~%zARDIV|VA8D7Y`DgE083=W4a8g8v75hR&pisyMlSwpJLEhtbx+1ckxhP@Zk<dOvj6g%&LlkK59=SDobFKW?-u#l{e;X*Ffz*9WO<(24}+$o)8PvH9fgO7$0dX-YfDN>}76=1)6m-zm5riTJFoC*&rS&V-aEEPcl{&kW#dDlVFeq@(z0ek^mG6aezfi_6cPKc-t7@^C8@j(uA^8{TE%dj^tG*9S1rq;^0LUpk3J|?GXQ0ts)h<R+#J4K-17b0-k-Q7DQf0IN=x9<`M_~KD;wE+QE13&{<1OK_;$NETCWm$E7{$u$k^1)o6isKz!^`8s<bH8CC9FOX++xZsCTI%zs^!cK9rEl6eebVS&TTXvb)>om0)c(7r^ZhH8@@te;P70rW5XuUDG(ndWzWwTTW=t93^at%nI-g5fCmW;J>X2fPCKGPfYMjd=K@V$;?!6pBO(qYKvA8(zUBiNOE!6AwZk9=N8g2;0)z@WFl$J7D*qv`)3k)y4=J_BMDcGLIVd~0UmPJ99?p72w8cxFp8+mxN>mhx|>!{z)Qm{aoBw*6Cu2DWz>S=uuPS_v!0%825_2vb62PWv2RRMKFDnNk-4K$kXLxVtEvAJVg-qEtrEsj>Dt_c5gt7oO@RXLbi#p|QuiIxPq0gZAA`-9ULf;b=62Zse>5D3&F2qb%gIHUW&_UyMFD*gq!WczqQS$zL~)h}3aC(-Flr{h1!(#mwGDX&@Mj5l*T8(8k;Xux}+G+Z#4n&1(^XEf1xtQ#VugWV2>U2JeYAd*M>I{*Um`{&!*mGTJu^{R2!=19|HY9T*MGanrwG94@|T5_(3!`FiXPbLuPsRC2Gn<)e1xo%?7FrlRpj4(jP_tYdQm4WyCedO}Un-qE^;{2jNH#w&PKkAVSIK&4fo!^fR*Ech96Dt$4xGXqA+}xr}s5wH@B&6}Ap$9-UOmArI(xzjo;x;$ITSA{QU1eII-?ZP2gSpaoDe)P;v$H2I{~tE==+vWAUcxs`I;zX0qD+VW=+GYtr=^t42`Y(?@+S9wL{IL-aWo6~U=;;SQwXN%n$XdKanYJ;*XfLoM@L462&-_Q2o4-f6&?uF!#r>FI&1P`KN;hqFbKIk2|)9us;I0=-K8fN?xJ5~860&<7+~%;XO~U4M;fd*T$b#vv8;5J1zn|)$fvPZcq{%&s6eUi<#4d}d!42mWw|;h$d#~=xVZjJ3KOcEP}k7ab~juh`MubMMvI^*^dSw6%E&@0oksXZvPvgGA?I^<!T0YuckkqrOf(%GcjLzDBGs)vrVZvy={}_XxSGj=%>{#dVW%q2gd3rAckbR!U3C%{vJMKcM{?e38-#n*7AmIM(<JFEbCFC&(=<)fRN=wIG=W?T6@3Glwef5`p2o?Vsg0CPct7szNCp>!GwRCSRIG#Wc&LcQhh-JzvW!{Qc=P_6X6(W=EDBMXmC3I%%DT9-p}nh{U*}2aJdq0bx}b5WC@3rs3JOcqE(;37Me!ctbpGx^!pwCwjh}Zgupm=KDB0mQdOhrk(07Q=tiFyRsE{TSWn7&h%Fr}Rg)!FH)tJYHRoBCO!3EdqV7Z`O6;qan<x#Qb&1efL17n_Gp`)tL!{hT|b+|$orlZAi8H+Mxu&|&i4EOW-aCNT_?Ba+e3b{(eGh7Urs;$QH$Z(Y!DYP;=wNk#?d3<$PzG$oLT@Z^p<ElPd6zUGuCc|RtR-4gt8woQ&xFQP(6$S{;@#W%ZZK#Vab<;xm_xqaxLR&y+3=rDeO;u^8W~TCHs=_?^R%dRvwU2IG?qu!fZiB&e04^#QdnaAXueIZBkxu#k!7eu>a#guZT;7@$jdU6a$Kjl(B~7TmHPW$Lp2fprY5pu2@{;i<yqeI}8*j7$0$aLwma*l5uS~l*nmKZ{dvWge#HCr&4@chgx*Q3k(u?Sl1<O7^<%@5pd&{P;BfRb#PVey}jZs?pp2Xxri6M+{d8E-TpH=nNSsgLL?#`{nv0+2SeYsGo3Y46o8-sMM>pfR#)I~nmh<=Ry9#5TApHz02j1BQA$)j!Q-p-B`iN~)_{+rb=ux`rhs@})9K7A#|t_f$v`41*>;)Bu3*e@qiLOweCrR8K(e!qiIw#l!aQX|T9F-U=wN<A&zWka@eLh%T{Fm1>e4u|WD{B9l9{op$WQ*hzfq4R^#-*nJbcL%474_ftUM`-1f5AB04lUCw)@6KZ_`+G=L7}Gt+o9PX{=_u>=ZU0dpq&mXsP2we-9xWIdN@j+Ky*V^4&Q(U0%EkK%DvhPlv}v(4*Wo%w*Zk}w>3B6C4wn3q2uf{idRTZunMgX}Ki9Zo^dwK0$O`Az{_5Dn(B*778B$8^Pnd#q-n2=EulX(aG%@wan{)GvplI=6szoVd%XoQ>t%9mWqcY(r&!z$ggyJK{BfI+Ir=c$8gUnumL+VM-+K3t()I(IzJ-lCD0j&ZTwtW`SkYomR8ou?1FwRT+bWx?Tq>hkCICyaN#zqyXA{0tF@AL;f-NLiv^XBhl^}yEJC&Qz)CTnHJ4Xrf^iun)1>wsbr(eF2d1D8Qv>Y@ENzgL6nLwmG(lm)GK^?LH{b9egGAP~K_M`-qzz|<jcxw;E#@XpPBS&y<Ll!RgGBY=rSyCD@4?7{GbIdt7nMLmS7kc9=m$YZsOXc9+)6KvoF8*D&joDbG_Dt|`G;^^=%-gpT;N@><99fo=a9{ML<hjGoq&_a7ccN!Pgj1~0`<8K^hcHZ^mQQmhv`gBTU`wu11&dSkNYG3mI6u0%gkDqS+W68C8jC8&vMo4NW{c~b#g-!iI3HWA5__MxOA4_TNq)OE1932u7A3-S>zv+{L8XeDz)jbyF<Aj8icC3?rmHi&^B#*X)6p5aZ1A{JE+-9?J7>Bu-rr;_X8MIRlFb5*h1UVh9C5Dm*!<DRg=N}+6X<t6@n}1E0=UoVUAug8j!D^}EXCt^Q!WUosB0M-{rPsyU`)Ciw#ReXH{}W0#o%{8~NCD(#ZYPtuo6C_Jv&O?>j0<W?_!+W_iaRyYOYJX92n><)D1yKXF?ul3d>`~gUk>S~UsyT-l~;ML_FR`OW=j-9H*?|UWF6V(jy4>YDwisxF<OG)m_d>s{b{~88*!$dAgqVmX%1(Bfj4wEa+~ZT`;f3e@c`tGGBWr>4r*o?5{+g?B+52Ip^U?!LmZxSVPqNSBI1HH9kF4FLYf9yt_Tznx^766aa%{^LO9cT|38&{_+hWE5WhF=lP^lXLLU{hDvQN3d(z$&q+d`3pF`_#4qsug2rMhlwLlgLV`bEZ2#A{1wL+MxvO<{(Q(>3LB1NFyd4zkpD!xP!F8ppa!%A}@hkg$29Oeyu{EHvD+=I?RsQSMMVQwhI0TkV{jZ_3fHBob=QUPHqP=%(5Fm+vsP}TE@#|5H95gm$XP{fr)Aq)i+OnO2T>MOETAna!Y-8X+4f<hiPAkd{Y5PR;di%rSiZ2PL%YG=MM=~Lkc!YQl9+^3DAn|kUIyq@bq#SvYQC}wUXGZDe=qQ>RIAP|T_k4n<zjSYWY)ODTZ*8PVM?7HV4OasWh7}Mn3g+|APOkjXOL2dZ7s$Hrqn*fkaFgS;CaUoDdXvzeJNd}h!@)te_DXi1oA@??Rk(gq-8Bp$hxb5=r9wJ5{H)1j&l@l91@G?dV3(!y!K_w^?_#VAWpA#C&5Wq+QuMh)If&w%E0n%L(ZL<Ka2LQoK+S7yv<!s#w(11S#K?tM;2Jl=a<U0vY00K*d1Yp3`5?TcbvZ7T3V4zJsL8+9NL3@hjVAVcABEq%_qU@=$3${rZs^C$_eqaF<q>m+_sNEy5pm9*z2YQ;M>2}8rkn@wv*c4odKrJynPE1f{gzUaRC*Z_n#>qrPwGuT}3@%h~Dk%~Ylo$ai5;;duVr{>r9+Nkrk{M~8_R093zjgGb-v<>FJ~G;$@>#F$fgT@??(;neA*4~mrvn46rO*4JtY4-7+knximOgw_zI`is5FuZjQu>T<&POk-9wUv=-mg^Fe{x>xHd+~9eY4sLp<hWqdYsUDy)jM*V}y`acSz~84|;w3<eOFga}BQHJ^Ifn?bqjUzQ_9UsXveNy*DN0_?NX>3Eyd@Rl=Ut)+y&dTIs7B8m!bnYo}6o`rb-ep{zDa>mRGMR=$6-+BoZTYkSfFr_VZRy-Xy{6$#KX5r8WZU<+ql8U!yTI7xci_ZL-FXdm9}#$1cx#gQ+HNB!<^h_gtI8D2EzUzS#D5;mI+Q`CKsoOC^i)}HlzgDce;k1KUc;Kn#Sn#Ad3LKK#PQ4)G|DRpaouec#xd3Hy0oE2QCE6xf)Hl4fS&1S^0L$1eyeeOpfuFky`2@az)%MQ-8*=*X#N_f!09oKCxxTC_WZKg?Tij0<J*=>skdoo1a$}-Ao&Z76IZCns3PUt$kH=-<yd-Kv7eCLiJ{6$Mgw*(E%hb>TaORS-j^+&A`6@JswT!-3VsYv-)<6syEIGtq|4?=`&WEY$($=Eay*>yA4bY#e2VbSjG(9s>J3lkwvMrDq62=*qIS)<Vz1YczFGbiDGWMo;EWg`k!gYQ}pZF8^9#gwJ}Lu1O~k0o+H8n0+D-sk96psuD;On4B%qQV3T5)~J^!o-Sbgr(;A9GjWSf9A%bkZgXCE7K!IkwKyM4Az3SoUYLkX8msUrUkCss3f?#DH;I?06+_~KmZ&Z5r_oxXgC;3qAU-EKV)JFRLV~U)JP%ELOcYq3?$AlVn_iPAP@`$0061A;{2Lk!Zw;zQhC$&GpDS>ISI%@M@cX6Ye3&`;C!pX^j|<aN-)n2>e<a!f>xm}Nx?v#6J*-NCwd!&oRc3`l`<WOkGXJm(3lH85w^XJ25HhEAd|fpXdPvxKwgD|I4mLZe*#3vhQ|8l`u&sWpwbaoo<~`I5UJ@j?^z5g1N&ybIO;ZpTB@;0xhL5QhJ~th%j%jiz4RA{;><=)Y_<7-U0H;d<E(c)FG7^jG-sgj$A}(>1FC1RGbEt+>-Xuwt`)093+a+zgIT62n2PI@yawxDdoMdLcCD?X99G<kl(|W*z$bNJ)&3!rlrKrg2#H*BI|Ic9UD`p|)S>*kNnAN@KQ6;Cv0}jzRZ{^<nhPnwWsHPvNpXF&t?Se$$8(L<NbVlbN#@3J{-;I<Y|SXn3?v|d%M)3sF3fq&Xa`PY=~|QxNK^_Uuo~gI(_qSkWPmJ)y>B$<%z_}J(^@oLR^PT&jpdwWA2zvx(^GThPc-<5m%mcFQBQUlIcZp_M=|`te}!1kgUG1mgt)pbu{q2PN%S^RfdK4fL=d@By0)P8=hgOh)=?r#IYlRh5#aF`K*`M;Ev<{F#_nf6!G%QM78}sl0e1jyu}hcM3Wt|FPgZ-4Ub`%;WSqY4C)_whG=U+#KHK)~o2o|vxvx+9rd9$VeoA&V|H>WUZjhO2cvZj}1@@e`2fcGX>J1;$1<mY;_1l+W4}?||u-6_Aowqz;pu>4>5zmBhMrusYBuqhEt?HQw;gY7uWo39jVB-_!lCIk@u#$-yx0C_MEk$<ToOp#_)y?@%%J|WtdZfkt;$WeB8p&0pv2C=X1*;LEQlFzNxTnp`)P2Pb;3npr19U>GQmi}r5#VMsaUIYQG3F~mMZG_XP7LqamJU3M!-P3`JRxEv8HW3hh^d}2G8EX8Dh*@k#tffNbWB<peUEwexysHrHDSU-<RjZf0{As@D9m{(gxxWz@(cyYFA7_7v0L*=gC-#O3-MTtqJ0P;n!D+Kp1swJ$-#_nAiFQyTVx-zglSi!D;l9y$XIE2N<fVKkm0lGZPIwjFBM)}XV>;`UQ1vnGS(c~m0C}5m4TEo=4Xa?@HNXx?Z0s#Tk&?XmH=<rz}Q%Wi&o51JcO>b&elm-r^q*F718R)jW}cB_=zQsoxZEz&00>OGP>$KZv;=aN(js;Safx0b&D2D&iip1bHJu#-k~dt?SbYThS>&PU;W(>9)hy4=Ckr4Gwv6De#y$%ID2JXsB81j=W>yVdujWCz3v<7CBAHX5OS`xGRVC7w|7T<VDwMg_o_QdhC(NLR1nMkHfc>kED0L8f-JI~(!;c5oFNf$8~y5J3+UAk)oMI%8Id8FI}?13@G+vV@}lx9#Fs><4H+I|(^zSZLlIK|WhCQW4vk3nuP$DOBy>xf1iyz$ao>mPju?o))#VjPpy-FO#;A)vwr)hRKX$nU<t34H-J^4oedkWAI{M{>8Z;<ZEWGU*FKQub1Wy(<34ZP$bS+t(7%-Fu0`!T;5Kd_+MHUJpFyS*?Z_3geU2WQ4D|&4+l}VPT*KSyD&^+qE6Hv#D)Vp-uBeXBL%+eptY~#p{4aGkq3fnarYaY7m!F!BpDo+<S*{TLmTkA?-;_iRBv2oH@TO+Qt7?`1ze9AgKp&^AypvtK$D|4KGVr`7~{ZZj$fc*Rx;3bMmip`v?ZN>(pT$>Z#J7;y=Y`+IEz)m>qA_Of*0{deLPZV4Qv{RDOqv*#6jxT9gN()&HxqwT{ztZWV!A7Yrw^AFsX8T}Vy0T)RG&e#BA-QMe;G$YyhR(sp_XuG#8J|Y1zH()-<0c1=UnZ`0)H$(_#wYi=XFIO|4g_t9(!BlB_As6RyuVmqHYKFmu+LmjL9zc&2h4gCzmpc2h}WHVi4p@abOodPtnCR;Et*T@ksFqTQl10Pl}gN#uMF-Fj|i$XmbaWOUC+VNMC;Fg$jH*@$Ky#l=|dB~{JdzMQ0KOX7BqR_F8e>~D{O5QxcVqM$iOwNWZ3}KcVuA?EvF~qK}m_*Cy3qT=vyvaosQ*{p4_om0zw4>p2zC%syUFLZgN-Fp!P1YVjyUb|A0-cspi2GqLkB<6}&d|Cd4f^so|y{iq~-(OsxTb1`*@Ncq34NpUH>o)ytNtUz$VUWRGLy#42}s6%E%@pC~yBL*!cm#hOI1-VHcIzs=O?M3*nG!)_t3mrZ3t+g?caVqys;n`MbN4LA*>$=r!`_d<Fd58=)VH?>$dMm{j`H;02oznM#6wd6<R(2*h?k8osaUitKxF&GD82jXMEy7(}1XGx5KY@>E<go3Qowa*y@$uBF?1p3G;Sq??@S%`OpP4Ai{i)O~c^?Z};hEWLAnHh&$HR4){+6U2eosJV{lON_mE+LHZ{<9wn0JrniL>8$6v%Kba${B}Sl1>J=M4hHzG86Hj(G0<~avoJfWze}qHb~IMn)IRJZ?B8Dq{gHV^LBH>2S=rag3qe_6W(HDFe~p?rwqIW^M`o<B7(Dpbmcu-0u98DNZ>${X@l(O8P!GO(b|s3`&>?>L|4S;OHCI+?4QG1c`FaN^07_=zGhPw?qeUON{#{2G$bfe@_u613323HS@!N>t1jVk+pJID#21&JAF^gZR>WOk4U_)7YV_s?LPp`B!)Nj&jf`Pbfx{sRjmEvgv99)|gAU<w0|l+%p(g9F#VqCDY67Z6^M&c9dp*Hmg!pJ1@AD=&Yq?!G286Bli3aDcsYRA1YoQN93#sdo(++AnlFo3_9PYWC<IwaV#7x&9?pz>trZ+wTudp|Wv&-%iy$K7~JLi2FxTJ;S370AUCZi$O-_vhvs!*yGOqWwd5z$U606gal#z?BgK=?IeD*&P-699+G0auqfCF|hTyv#A?4=a~s?5NSmghwf>!pdtTD|Wb2qe2_b8SZDc*Yp%LDcM9K^v74n#K<<T#FG+sGSxOD;qHB38{&9SncgNov__N!4qsEL4o5*#Qm~|eIJ#ibps7KEfp27YCa2270nyu)fm}h$+Q}#LcPLcT3#br?p+&wIiZFMWgp+7-aDW2UE{(ikuLsgE^u=5QxTs&rw^_*enwzs4lEs;wYB$O;kVx}!Z!3&)xjjBE(v?z3x}?W8RX|jbQr}nbTX{vAD`#2*i9jBFEpU*AHdsO8|19sazR7o<k5-j95WRTJs2<f`J6Zr0utsP0c*88>I}}aEzm~bdPltp9uNB!-0o4LB)zUcE0k}iZ_#DT8#cRHoIBRKgs+POuG{me|dg(;CYH>*arZM)ID8zsPaK?4r0ri2bUuOpU$&Y3-lpAd0=gNCelnjBrOL0I8qHqE{vP>3@uQ%G`542zsW$%oz+&kd(oif_3DfT#WhO?e_A*6J9_;UsCrLHT>Hgf+lcB+i#F`??V?{A{U)o5s78tmq*Q$nQ^JM<B5Pl0%jcf#UmnR2)~0f2Ri*}%Ogm~&N1l%8=|z~S<{FnA44*Uy`*D!%xEY)>({Af39*1@*&Qt_nxF-{?f1TN||ACf3N1J}9;Rr%`V)vrX_EzU5|kbP>bei`9G6CngC6%cMvVC=3g|l&}AwCM%iis5dv`pP5w#_g!cJTuUWkiIwNv+j$}WPK(*#5qm2Kcwqm5+)jtrp$)>Bx<PBU#W%^t(V8{?RT3UQtGnZIPB0JXu0n5PZ)k&-oEOKZ+aTic>%AKnXh+N$HyUcGcQ4ukrdv_8ND(6hVVNL8ls-q`4EwQD>Xn60Zq*LBoyNimV^^#{>Y$isv8W+hbVla`?F%jk(srGuGNI-+FIQ~~^8xZi0<L|~RrL^V5xKCV)AT@z=6$T5KQPyd>U#L*kjxuYLM{<)RImh1pTl_rCl3g@WJ(M>#G1y<{m3LXD^ek(t+pf?XHGum(@8Qpu1Vr_LRf$^zaf8zd8WwgZkh%ZnEMx9K<ghelk|Y%!)N(P3XeruDBD~GgA5MRSpR`MJq5#YHTr0k&FYHI122}|v-Lem!pq3v_OQ)wtl9=Pk*U*TDUlZ4q0~sT%w}Evycx4RH!JrpgK7KBv){pw%_}jlc-Tf9nh?wPNR+KZZsYLUc9Ded<#bT7f6d}z`@PrIQc*$vknz*sFEn0kEzqC?5Pz=(2K@=C_zZoX!z~J6zv=>`S$>x!(l{_*ym<MNso2~iOC{jO#(z5uIV=&HS7l^!Mhy*O6PX5#n`YmzrS+hHn|6Vhpnzwzk-mDVj{oXaY-y`l(6j<ZiBT3DKK24;Z#qg|-zru|8L$+GCQid)peSD2i5b_AYx*>q|D7<jy+_~|J_7N=&YMYux@m4&Uju^bS)wytTI2~x5y~2oq>xeEakF130Z^(T1c*s7=DHRky9HV2NQs)}&ucU0Dhkm|e%jauf*y^3MM58~M{WT}v?ai?XvW7ahnE(eB1kNh2m&1$L6dPCL<k63q63I5-^&6++EODV@r9+h*Hr@m7QA>*?JR8a!N{ar%_!>ih19J-8PV&&=lONxJc0|A;#dTvwD8^B4ABWU%7&k@q<w{>cqmw<7h%L|=Ay&D0eTkFV9q%B)f__;<rVveor5ZUlLkR6A4u;C<2mqr|7-Le{LqP!^A}&fs_qCwJbDrU>1ftr^6f=t6HBW!x$svn*am71teTTH`BZFCfa9XGlJGhOtd*2UpV^M@%8FHh4aU9A2yN&8G%?@MaM3&}*QhU%%%_91PY4n#{7v(h4&Gfak$b&(utX+;q~%sLBn~)UGgvZ?SnY6|!In7W!Nn0Lj1$6sIZJmM##qg|@TyM0>c!R3Pa%*}a%}qEXc&{>5GJ2E?)xb@FNo=VAC7~P0?@Zq2!N+hYQdq2{%0Gm^lu7!v~CSMrau&sI1$r&Czky^Nk>r`4u-7wQMBK)mLaC>O_#rC>n~0RFQG{$t7&UCEAZv0Z<lS%d7cRlT%6L*xBpG^U+HmPXZZ^ugw-whbvPVP$BEMjuLc3Jd~l0@5t*bDvV<2s3th-j-@-}WT+v$_gkbg#xg>Lniy^;EtcqV?z)?c#<@Wy=1eY2j_<6IMFI$_9#^vo-<57xB3SslE1oc--#-tMv=us3(?hd1yBzJ<-To$wY5j#fCHku(%7)NZH3Rx~KPw9_;BIkE)h?Wg}M`5@BRF}U<LHD|C>g(WS7z*Ge!h}UH^jTm=B3(GGjwL(B<e+Uax9VN=y!n+ZnTnGDcI19VEVoG12C~)_vFMroqXfp6HhzdZ9{(-(16k*oZRpMAZxA)-YnZMbft&PD{~zlkXZfD!%|9pU@%h0~R@>vL!)H7dZ>j5vTnM{QV_}4N_{k0|un?~WJ_6~UO0@Ihby#|3Q{%=1Fve^FHar_yBHKU>(z(PsdvKswl$WY0DmV$ymqiw1RE9SMc5E|0WF$Bu5rs<fgQO4a!S9J}vc#I`2u3N+H4`^y*V{g4wJX4y*$7Y}qNp|<FRnE|iZlf$5$(|y%22^6#!E`BPlxau^eViMM|d$&ry{2g_PWl*Sl7>HAJ0z5B#WTT$$C%Dl63tCs4H1=eU=kD-G}bvc<#nv@fxZ0Qe*$w&bIU5NuJbS2A+1zKeGSYt5ab`VX9cUa-%k!{Q<MAp>5p-xJ2WpXA|+0rf6i$+S1fHP`oXFn*Nxo2EWx$rbK5)61~z@e^+BIT~tyPfCD>sJ=v;$*pUYL2;}AJsuVzEHbghSy|!Ya)}|latmTbVknSAm@k%~CY_<QoL_jhUAMCS%!H7UVybkP1xbJXI$u5mB@gh0s`(oe1H~ym@HsI<nZD8u8!o(gIVhp4~%PB>QzdV@r93?1;%8o6GN*n6>d8;Oj06ZWEEw)nf_{83S^0v3<$VZ?6hH76a4QQQ0sR-~dz!^JlC#|Z=8T0h)Mj=?j+QE29jCF=O<#7kdQD`p1+;)#ck*>ZcQV$)Hhqmra`WHH?$bn*-pHd3kSFSN1L)_quWJisJyA)_vuoD)!zCu5DiL`hT0&Vln^q73;suGcR*aBn8<c)erA;n^uf+BYy#URII6O+6@Qq$X5#YIN|Qq_YIgA9~lA`u(5Kj<6-Q5cXqPSnHxcNYPOD7@%8e(QSjrr!k32o!L#f_XR$+ok~*k&+TVl`oDoHuTqSVH9l|7)iNv;*P1VB^L*I6_9r===^OIJ_Rn#$wPrg;0dSzt3&&spMUZd&CN>KD8k7Ept}Shne!TG7JZ;+-fi*Rne$xB-MFHVOWht>@y)uSY9&}Q<XO7yilv8=j!3F}W8+v&0Eg((jgtvFbXmFZx#&esXa(<0egt_)@<>V~Pd_<!1B}i_^!pZlk_AuraNqXOrfYR8?h^$N7+DT^3(?T4*~;kr4P`P4@~Bw;MRgJP%>eD4R6%64Ip&LaG#yus-NmEd^O5C)8PVo)c%w#_2j|2+82wbyquv_jv$SX(!Igl)&m@IW$jc~2n3wX678|Ry7XG2|VDr?K@f<Jge3SCFDn4_`gG3T1Y@&Mf?V{p!2nlmui}$ANziybg54uuNpsj653^5tC6sHFchYa;kL7JftsQzzH4rpO$`3V*buySa{@uTXn#$K;w)jg4!HoDaKs^mh}C)b|OL6VL-`WT)YQxNZ>&>#~XtbZN>05h>xgDa0%IkA}k)kKeQK=P1dprHyBnU+{a(*-Dl8q=8G({tf^*q_q$ew~T&GB+D7n|t-#p)C-&L;TR0mKTOlthp4x#S*q12Xg5BR?Wu->|-F%aX2QBl5m+c*e>`P0;IldTL)4%cusEWo}LqHM(TAr$+v2Udf_gCLp$|RL?LiahYO8>Ll^_JoYqhm>7{m?1iPB`@soB^HGLg9Kna@uxW7zhA0+7nEGxfih4qFEU)6aSBm`n}nDZ+?`btC`Q1$-wH6&DjcA!bx^%7!nwO#Z@6m&37zswG-%fd8sX<fsI3<M2K-zQ0L9D^%X*$$)tm{)qH;z?t>tJRM++g;Oq-3e~vS&$3;n#lnnDbqHJ{KfIDM4^7FMbV;<*qu@wJ1-}CTS$ycBB;3I)~rBJqi}J9>L0;GL912(9S%oG^9qc>G2y$Xg|GmmCla+xuH>ifa%`}|A?aU`{m4?sOh88ep=U92A%S=UXTWVi+pTgVrJuY;v5wwQO9K5&0iG4gO*K?osEcDV*X<PFj`i~KuJyL4;Pxpm9R+U7{n-*PKKS*%86%G0D93FI3tikp8rq>Vkz@iJOSqd~YqPp;=(5qODezbYHV``;+o;^Hjba<mm__n_SC|OI^9M4!YSC|O5-!Qj@v*Cpn(Ff)+2)DtDgZ&;3eoE8=MT#DK8Xb=$Q@w|+MV>s0=}lizcTBwBdJ^PE>$O_8n{vwj!#@qtnSZase*L%ieU5|YjwwXoBVl-zC19VPAxuy$b1)FHoUu?-omF~ma;xy$`@bm3rh1Xf|CM0FpC_lxp^LDyV)Q}k&`tgeaK%RrX|*lJA__U8OB~F`V+c*E*s3Ym3RQ3AIlQdF^0k6`E2n^n(hjZiL#BSj79zLKAG(>8<m7)pB$@>8hS}aO-qd<!7`8@VW`32)hEk<UEoy2+fT-88wV^AA3HWe=?>645XbZKccNaM7B^R{u3ok+Z44p*rt{A*BhHjuy3X#Rf8enUN%N&wuK=0Dwx_V&iMg*OD7sLXl%V<Lp4<HguK)oMTA61|9V6zSLRtbeH5H+&Fp8cJ6@VX_6)`Cy8~JO;#+Fs3;^-NAK38(L7Joink3or7UWQdOGU5$v>|Q~P;-9yPTlYWT)L3CA{WOjO8)fWF(B|IjS}$svpL(MHQu%dD-R{nPCmsHtvd}EHDNECc9a`Y^4GL+!TglN@t0evs4UVMvy}m$RP)GFC6)z&4n4wlr-trtt^f77@v3EUBqv@iRVMM4x^<atn(SXxH6Xz~mu_Dw^JhgAoIh|2k>^IllWG>$SATUFn6vIrOl)#&NL3@+t{0__z@JzT6#OP;H&AP9<%Ipy%4RecA{$W?yK;3diS(?hSl3QfqaGSljzen3U?>ij0z}#B3@8P)jXTY8+VDzKtQaC%8O<=FE&&zugQ(sRl2+(m-qerak;Qe|<1Ezoqx!gJ+Oan)1enYVr>Ls097T#>o8R^5|#`M#!&m)1`X+ThvsLdV;mU=S4$}3gX^vRilB!)9+&m#NTo!Cn5wOab`D+ugivok4)+v6c{v5jh-LH$8Hg#;$+%@#$9{>uR#S~zvwr|_;qB@AK%3SlZ1dk-9!OKWhSX-Li9V?ekBwQbip^w&l^B|lb3@S_Pe9wRuT4KX&Ix38S&@HA<?QfPc78kPd||0bfIEqrYJ)I(lfQ0=O%F7m}|($$571BECm21a$Vno`g|v4(dD2x5gsr9LHV9kl6{)oUH<^+x;v_3^Ko^##xjIiR$_<kO}Pzx&;rxT%_S2qP=^tChF5sG9^Cr{`0-`O8Sn;TBjAy@{%3VCCQWA9ITqs-NF|OGbXy6+;^GJ*Ks)1bvY}4#WD#CgL6C5}IbaB70;5!%pLU)N$w~Gv~V2LlX<OvT{1bHevB_Vm(q!&gjc!3G=-yNx2LWkq`?_FiB&(IIYTfxj-=G;L^3HfUY+#RmE<`7L;8{w$7m&q3x`yH6OWN&{#DNBJV%r8TCj(kcKtHMhfHg1n3NR)4?#WmsZ8feD^-s(C_Ys+i1{RVri^jQxyhL#wi0#Ry@oB;hHBGgFe>f1Du(HM?3%FgD%T7&MOkHz<|CqQW=Fy7*;I8$%}(+-=nP69U>oWa9vcbR6(5ACY!0Sk%Kx+mNM|4I0eV%FUb1E%RD98M{I#^XdHb&iYPI+c5)&^jgGBy3S`;vdlQq5RXy79^hl!N-o)3=au~AmDQ+XTB|{M$$i}FnbK7tMR(zrdB3qdb42ZXArz%rXlD2aFaM``z;yXhPD*J>ddM!XuXZJIp_fhV~x&-G2GuMM6Y<zb24H24l-hm6Yw!bTp269gr8AgI6j@C>d)MQ==i5>}j)?ak}(1&AlKY}NLz9A3;Hw!5aPB#vq+3F|7>h$gWT$T6}l*U~{sNU@Nr%B^pvDj&Lo1j<LiiZ}xHeGNa+(vwRO!bxg2x){Ydq5+++Uq>Io}Z9Ww1Vw-;1@<*yY+kyEry=^jFJJfcWzAG*uLF#z`(GTdci6q7sbj3T{HcjNRiLzq2Umo9<z{2Z=nQsEuEko2+*us&~_0}s`_T|d=S~!bwf~fegGFQ!7n{9kWBSx>Re(=jw<VG=?y}gGo%nhG%g3x#124_2r-P2kwL(rEa1yTnh+4W0iA*)_R)qgznmg%zJ#<@cP<a%f6VNE6iMSfC)VlxM&RA<o9wa-=Whr{{5`54lvP>%jBae12p;?6!EE5t8yO__Z_s;4czv2&pJiCuf|JpcnaC;&qoOF`4SkDWqsX{-NYddQ{xu5lr4TXY;6a{MTWez);wfX=by2&c5gKdBIwwTU3xXGiMFLDDcmzv71IEg5gbyPIMnl=GBEoocfWcIJPwg(tf1;)mGZ^qpZ4K#J0*S<`;qN-IICQfuIU?5M#AiG+mX0eqB370hCxmJdcp${IFEg5-$ArZ1(M>g(13A60yCn-Feyud{=N)Z<fi(`7Nh{lI^-;m`U?l!dUALJ0=5Tb%sR(?zDT3}7?o9W;TKkBBCV>Pez{D5<9Ejd=jdBf|3rvCTS3aKp1Fxh;bie2OM}8y3cuo$a(&9%p5XdMGb3NleFP-$)ham_$8LvykBvQL}WC>lPrls!HUSw-b42{bn29dxpGM$U4)jqM$rhPI++^%Y8LjS4j2Mm~$b?TtslCl_-7!uF9wTMK7VzvbWGUk&4=Nh847CnIpuXne9D9vGKiGxYpQ|6<Vilo}q1^H4qH1V>r%@(ZMLc%;xHZTxBa6v>}0|`pk7H`0=uPT4~e0#_?CZy)u9HRiP2fMN6mLL9?GzW87`aLr&$KgKw{u+?LL89Img}#K%pK!UpW0+Ycg1trj=n%Ygc<v8~PIHj{6j<>t7<kqn4(#_N9Aox+{xT{)il7WTmy~Q}v>>!;{KtiUH3^_W@9ldgv{x%a%-W(sawE&>AXM4-_vX}qAo7&<<l_|N6Ua}gkkE*WC0iY7ssntu>S$HK24Pc=R0G@fBBhd0R=ve8-IA3-%9fe8{tH3VPPn_Yk`yMlz?uQ@W`?jin^txsq5h^h{|W7I;sW7BknPsPATV5jH#-nmT<CQqC-ku2@J@@L_HvC27bK~1fg^q@<G;@N+08pO3M&N-5ul?R^hh=<1h@w)V3cz&P*Y`e$pZ8VR5I)0HT6EF-teQu`xGf_E8=Zqp0cUPk?phL+D<5QE<6O3cle(w1_$53JU_uH=!-@=L5-pr7@<M+o!t_uEEx9{xiBh~_)9a<0Z-sZ5=I&seh-yNokS-81%wB2kL*EA#J`pVEdk&IE0A0iBQ1D87(@CX_~}54HQrcY9cPdPnr*BWJz-nnoC&Vm^U-sUS3i2y!>(wKq}se+WWx7N6J*b6T`qnan7b>X@b`TG0Up`D^&rl;m|`Z9E_taVNWXk*ECX=dJ|Zi1OrxTlPRAAt_<v0oW`5}}Rk$ethDrc3M$f5MWS94#<nHl$z%Hw85|^Src2&3>Kr`lZPSjs2h#GeHvNXvdoHt${d?+wTpMg;yPh`1(@W5h$Z-U&;|2N#i?bH}CFk1_DT1Q5;pkq>n5r~)Ye1y!$PK$oV+E~EGumQlhh<W$G8*AP9-Zh1~@IKM=BB(xw7(rV(NK@}j7+A;a8#V*kj8tEl-VK|?WU{c~wUx)r;1u78s~JoEbhxBy#VTZLS82gI{}yyq4L}dr2?0rc5p722rdhg&M~Pcdfg6v)vIpMr40%{&1`NipAvCO%2(loPyON+*kvx~K@K`aLC3Bb5pi!zB-Gm;Yc)HYh5|QJ{(LSZqD8axO=Qogb=`=)%sSDF9nIOS9j~1M_bz3gwqlz-ns++;hZw5vXjB;9LKzKVd$lSP#^AYMJ48keFj&iuI+}XSRnV<HvLq}#PNn732pt=TRP(e!M`%n*B0tqdE(jKOh7$3yEP4$6D`X}7I<g{w)=<9HfuXt>UG~ll4kfA*scdvr)BoG-E*!WnYQjUGUo0=ko5ci^2dkJq75(z^jyj|Flqe4K0MojPKEFrz<Vk-jj`C+RU;-w;=(6kX*xPGk7bSU~ZB3}ocW@67?9HA{QR_Bf_+c2F^D>l`Rpu?C3ZlWXraPmCmi}NO9qw9r(IZf_1U=+{)9kx-K^6cGsvgQRl8sjaD1%_=)-&$n8x^Iwona4v(E4~KOSwcP0wYCBl3${w+V4eZ9IYEK?G*5~^UgVwqr&a3k$$%%)doE8i{6GO(+dyWnz5MKaqk!Y;?aQw*UyzYv3hjA-f@2>Nnu$R9MdZ`Uf8C*&{?ySPS%HQW9m<ME>G3?yDC##?>(ou|Rrd~C_^>ob07!DXOTMW{YsWFdPqyfi6u*?5!qzIGo(i<(1;d{`hHfPiXGCV`+4o~Yf)YT=dcto?0<BkAdsseMS-(U%1YMzlrD6}nF6&&(ikv^`M6ucMadQiYUUNO=RgUlrO^{Xb=7`4RG16`kO798dNL_I6SfO=X4=;>mxZ5^Gr6@1{>J(!2zQ=jDk0O5ob5b>wr<<u$JIVE$D|bS|f#0*zCiot7`yoDpav6=>o)f?xZ3QFKb?nW5tjFAy%bd|M@Dc<G=R~qU2K)hY>iK@@C_+ULOr~HeXxb3<5m=yb%E`RsDHW_~Z%PXgZ?B1WCmL;*2!O@#SVtEUdX^2+WIl1cU|3ME7O7BL=hc|$?~6Z)K1l487mZm8uLBJm`geBhf)$SdI5FMIAdl?GJmGW&kAR7QDo4Ju!UDOU$~lY@ekw%5=>9;`hNsc~9vm|TeIa3`2$<kcn(%)-f{w5t%rgOoZ-#b8@4?2diV~M22jfR=sTcPs`x5J><l<*aLz{^uZlo`CSp`oJKi+4X_p=i3y3DhV_zeqn7l@7mZ_4l>NEwHml%;Abu>0%JqoT>NS9V@9hyiOhKy-+98+eIrB=7?P0DliGaQ(KJiU!>rX=Q=d#8i$x4(WJ%zIx^=ZmHj8RAG;g1vq(FZ<x2jTa}a7I0g&?O|W>XAe4<rU!N6VJq*5N>Phz+*A$i_diKhDiwQ?>Q8Cf+X_X4iz}iEK&)r+zLfB#6Qw*m@nc0@zOy9LroO=3Yjb6;Bu2Ai1OVOubO&`YHQDIlG<?5RzDpyV1X=CE>Xtr=;!bQ%YF#Xv!98Bxy6@MB`xdPAFo{EwyH046@RQ>@@DXUA^v(cXhXk~@i!~1y<`%dPAlpeKKY40=VGuz3hCBmVK-*yQ|QSC;>3=Vgtvv5a1%x%H&lRwE!6-phx;c~ET7wUrhVtcdtOt#yz;RlB)53jFPIo}!4R|%hi!hZfx=@@NUTkCKZ9S>w;44e%7INA*cJ=I*X5({SBtKiB9$;<K8pqx(3(XL?sYEl-dBpyxLX(^WP_OUC}Ck4f`P6L1NfN?2hCqyGkV_tiey2J+SNKs}j4!=*xPMBoRhUr1q)IHTOFK8o?X2SgMXB_!lu8udwR3cpws`lygb78{(Hue-L4;vFtFf}pCZw$b&1Y~nt1@qA!C%i~f)#7O#QC<S>5H@(q>~Wal-IGlT<IZr(MHp!9&frd_Xj!gyh7Q)wKpmM~vEWyD;o{D4*CZlH$L~pMJ{@u)fF0;MgAAx5p($ZAIy%IT*w0{TYwoaUH0Fpd5%7)0aR3sM`o0i6*aj4B8BsK(j9zvciQJ!OYu<Ws|IOvarsxdNnkp0>Vvt17SYY$n4=j#d7mz^-TS!237~co-Db7}TUh+~empzdYFw+^9h@$+|H2!FcYX)an5(VQ~Yjc%wo2;6Wv<qToEZl0d?|-dGkbMxnXq>(TUm5u^x+85cT40M_&_wG{V(+?QuN)$gh>wj4p82SByd4y+$P#Qg{Y4F#xHO3x<cG-MEs>sKYy_-of(iJ7MDU&iE)?fxS(9X10y}Dq=k$9?LjesF^3$>>SKkXBzvX2g;oijzTs%d|$J0W-980+LWg7Rom;ZtT1SIFAOk=#dJIqYe5`D#m97_`sQt^s;+yr+GSFk1X&NJ2qC!<>@46qgHqyxe5!wuj`Q<TU>pzsjdC@34we6q!xk&e$gQ)@1DWF-q&r%-V}?-zdI2Mw@0b=MvuRCk#Zg92)5E7FwLaf<fETXMRK$h_?(pKWx<A$9kJV9$dT)uEh1F;19U+i4aFp?G3*;dg$p&u5B*G<2D96!B2ex`HXl#(6$yRImfJ&MB7%^Ee(;kc9Gdkqvhtj}BQ(W;#LIN6gsYnyw(tLAB8bhIaPYfHn&h{9{^Q0!DN}mzR2zB+vx}gS(Hzw6QnVY7ZeYJ=iKgt_i91zW`V|0ch{rWvMCF4W37xmu{{_Y~8-$$rK4AB#1{hQY;_i&PqPwwR}zxb?F#C$+KnBqa#XPWlg4JB?Y%TUo}fSVRF;Un_OK6*_}}^XqMQg)xl?jzq=*R<+<COE}>#mD3l2}hnmHQV<X+l!sRo{?P*!#OO{T_-knv<utqwH=J}6`f-4@aHpKK1>o6AqLy>~vXK@kxZ%`mT1DmB!e5ZrIe1b&T1@%`N|6J+MWcqei=i;E6{%zR@@pqlo4j08B=D44nJsD*Rz4?v!nzokJ@$&$Jr(pXd>;C5AXCG}8^?1T1L<%<o4p59Q#4rvW_v67K>k_Ax>Gf%*;+YU%af;^ALdrHAYODAvj02kheJ6g+1w!)VI0+1)LFZ^Nnj=i#9Np!-v11JcxM}g$1A;}BYv45%KWq(~GWPJ-JuZcJCeksZ#fB#No2Y6~NF#hSi|u^ZFLzlQwYc{|`huM(X9{&nmL$zGWtJ!s4GjhS1!FoBGKL*&@xNJ0DDI0@i{di@pRy&O@sh&5bnWU~F_PdK*ayw5GTEJ9>=r|=ptuPG{gZX#i|eN#z7}cwDE5v9L81G8xMs?+BuG*8F8&ubUJIXnkRt{^=Xu?mef9zmP{dyO!i~%g3B@}tVBoM|zly{Xu3lo~vXL$)>4ks7ZOq`znP68kyTwOkEI(~XT$(gi@P+8a7Yf_Lm->P0WK%MUhxDlzwQ=gLH<Dw*8Mh(f49{bqz*fMW-`t_wKK(*)qypXiJFHQBnsA)v7=8&JmU795QF(=^o9l8rf;TT&<%p!t*-4&gHh27RbMQQ|_(9UouJF;Mm0K+Z)A4`A?$XmiR5hUdwnk|~6h2o<y<$`hQFO!*3{lYf#uW)H{5zu1?k@{){2jcY8H-2%#=<l05k`mcKJ!ob*H?*8l8N8-x>ipB8FVW#8mQ(vCCn+eyEi;EY9NBIwGEGz5=58-6$JXca(#iLQ%VkpORi&e^4}{sG@!y_35q0e%5V0~Er&(AK<`i4QZ}Fw!LrgHqo@sC(DNY|DI$ErNO4-%al6d#25sNi%16}GU&<xXKYuCIe$HXtwhE{xvv>4%@az`39LGR=D0A<Bnhnfus6xEMU|(R5pd)l~D-*m^8@NJMak^Q<=n45RphrEAQ+jU_^Ei;9<<m<LiIA<Ah>pOO7F0f_*RLulLQfv~t8NZ51s;XR&3DNhBUI@j=<qUT<8eG^2^k^!<$Aa}mD_-*=I9E3xX$ja(53hnsx^?PHU?_zD@Q>{5t@P#so7KtnUT>EbK-7H%vOG@)BXs|lqHI|YgtqMYZT1RyVF0}QOc(CK6kP>K*BP<&{f1lC<pEu&l0wj*36HWhmMdlskPm`^zbH&>kWWxPe2rai=_1Gof-Z!2H3`kpVNsNlQv@y3qhgXcE6BBLFMaXv3+WPuNQ=2@of+=mzmO)BU{3D@dl#nN^h5KPh=36k0jIQW4Wv^YOfGjiDeZ^VN80mZybO9Vk4~vc46W7xDDXLN%i$OEcs%LOIP~H>VjSX_9=$Zzf$$pH%{Z0Sz^lv<c-aGOc+&0RevTw{E3sUBMYFBhWdMYva@};g2qEQtAXSj^s!Iau~Ig2I2l!Zf7sXe5|g-4#8!iDAZL3HNuq6?1$_{DN6D<DqO*KA^rZuG*i30eNjR&n8Qn}u!w|3#o<#O_z8ItyA~7s)E>R{JOCmH`1FcvLs&BoK2zxJXPBD;O);^fm)Z9t#0wJ6{mYocOcS8}vA;i((SGh&i6SVwZa(F0xD!ZpbB}eciMh^+#lcdo=F_A+DJJ2^iXMQ1BQB&kN{V<}8uQOdfxZj~bCd?GMknvQJHRuJp!xjPF-_{#7!$69R{Putfpfku<;=j^60O|vWkGjj<@(F*bGz#et2d}CI7>d!);jDO8^5@+gk-v&$P<O+YNv-bS1&>*Nv9Zl<uz0ZfCS|%;oZsFCHa;x`eX3c(R~Agt-0`z;4n;jS4W{|3T_$@`d3aZAeJXT1-RwIt0&2D`L;SHakNBNu6d!;<M9zPmDK~@BTBSzomk7wc%eR+LG4_8F(^VB?(tIc2(O+X#zbR3IyG4cWKR(&yvz7~aPOJ%3Mo8~xji<suYnQ~J)Z;TiY+pnMpn392Oymg+SHyn)_Z+yzL2ryqG*&{oDah>_B>uyZ3^gcd2FlJ-<hIb8Z?=SgQ`f2C3u~_U#yk>6;lpgx(3v{mH-|D7(4XeR-hbS0@R4VHa0*ZJgZ9@E0vb_s^@1Hv$}$duI8@pPAa%zI+zy!VdMqb2b?SQ>zV=5BhvOhF)Xu?yA2Mfg-l#H*&%M!VY_Z)lUmZ&C;nP*_vNS0{O==9&|0{$s_`a(Htdydcn!N$#Zo&a)Y4A@gfWfy){Ai`U;b4v+FGRl*j^m$7Cs1Z9?^`3pRJW*})p)W6C(x!xeFN-KgE#g*9W@fFkP7@@QhQXd^!KQslaDH*P3?jCs1qq|Gsyg^Y2@$OztN{u695pCG#1G9@C0G&F0pAKGX6sLhV|1xrK|Eq0I7*Zw_J>ndwFqAfCsIzEtG{IFVbOIjzyP+$U^ubFNBG@1L|*{3*pRB=vol8UG?=+;)eygcPZZb5<<?};4iYx&tFIXa0a2g&q*gfV;8B=W(&Z#cx;ez*b#+S*~AZ(*m~%*d6rLlw;WV2s(GpcAqwg9nq+lpppe-x*o8j`1+E<k^`^2vS;xVmT0kr(#Ivo|`hu3XM;ww`<Ekksk_u3GEoTT`wc5%NPk#a1prAU`W=v-p5;&Q}&cW-PYp(QKciO@}aRLeL%DW1yoIeGMRkk1_h3LeWgo)aw><+9b5-V5XXObt(0LH6P)e+$QWEM+IP!_!e%)?`{pR+7+g%h2S@wQ~#?CL`8#fR?|Z0T|Ab$mlkYK`&9vj~-eFIt>Zmx@rKC8ZfwWuz8UTS9TSWi)SaClc&D$lhr_rw^Q9vtiGz+qzIwNQ<SaIvR^F_X{NS<g+~$A1j&*LYW&rdjcI@QCtX}Kcy@ET6#bJvTML`v^PwQ73i~BJJ(#>%4o|!MDtE&Nu)|?LwZQ#hqT7#K+Urb|K+4g6F(tQ{HjOg68HS43wXYTw~|Nk5bPF{>4>;;WmP=v57%|n6WhVmRCJ_Ws8pz(rHE7kyfz%<0@3>63BcH2eVZrS>B1=V&C+8yA23o#(vN^R`AFh%yGj;Pn7pD+EEfN*<HN_{K+IOshD+PMM%Yq}6GRh0jIO{z<Wtd%6ZJwfGJNxET<d}ewz&KT&Gw&y_|1u5N`H8)GKmG)6tA1f+804^+%)J1vi2382ZAWkUWxIp`VoP3m~!p-VYmm4+|i&82*?g%4UrCoUUL+U`d;bGSvDcb>1Q+m3#h`59mmECVPp!0&ey+(n@=ayiP7kk0d>B*@O(VwWz2TsFgAQox6J(5OFrrXKX)m&b^Y(bi&F8ATj%#3#QW(O<Xa_pP!xkKqYiR*IF<&D1_)K7^|5rpjEsmnkFPjdyv0%B(~dXi+Jb$IqA_yZ%aKOL>mj?Am>4TRP22`=Zo!}^S*(F;pdo|d$0Pkh93&c)zKmIoZHk$?C}bPLZF3&B!WyiezH%-H;d`Zlf@H|8|9Eg-fihQMiLu4z5O|6X11cSk5GHvvK(AmypHZ;6Ui<B>C&)$46B@Xqwq)q&t%Cxx9UbpSYG2JZZN&i5x5&Q9I)zkC#}Y}8%)8U0G9u{;+z3aLSDVp~CK$^qirKu<wobo0%ngs3oxx6b+u6_wT=%!BW(=y?<>{rma-R#>a4~>x2OCA7y|shI$DZ~tkz}M$TDsM~aYr{A6zrCSDmJ7@I`<-!9lW!mtt8vx5o#F6*<k4l+=@yMU~O+16O9j3&_QYR*nf3<?dcCf^n+eL)_#4IH!Ym`6BpObs&0FV2WPQ&U#gT~0gck5M)MdHmlqrly-44iH)W=&aQ;OeOvAOHiTW-Sxf0NPC$;`KDX<v&=tYKMiw_gf3o&e`&dIlwHB#G0)$`Df8(oj**XX6IlAOp`%jd6`muK)=scu8Qq<s7~=dB0+9_E{VP~NpT4Z3v6lNT73ly7&?Dj*Hj6JhN1jOHCXJCI$|RBog=wVkoxvN~%x%rQMd?pRF1QPK{j8Px!-{X+o)<eKv#ZMabG`bqfkS0~BML<GfOeC;dgbw&sPrV`9cUmIc(=*d4Iq{8mrU_G;4d^dG?Jc82VfMnmX1f=Z=ukZn-hBx5t-5~Sk##1+*VFs;`)9R5rJslsrHRqYqFn^@Rf)wvxBIY}D;>^O*lV0!Pd*;puSW99s(Un`)$E^G)<nWUS>Uax)N3gJn<Nz-I%Wqd{!Nh2}9VXrof0PyyJMOIlk=b@iV<uYdArnA<`~Js+vSiAq0A{OeE*I;jPM^!I_{c(fl?TjEA~VU+P_Pu`Zvd$S9YBD+Nb1&&5vS^pLEz0IFMB+JEBF&b(o*N#i5qd)7Du*e1m%5%6g!D1AjJ4jC9!21=#XhRcoe&<{oZ-LEZ0UW;f7}Gn3VxsSp}ccB@=6pG3KYTJR2IZ>kQ_pV_3up=0IqgU{#^eQnYSzgxmAJ%xXZ^dUT5KwZ}GMxOM-j5OyBku#itGBVb<hJ62dI+zueVB~h>1XN%vHj!w`Y6#kv3ESpfHaNvbI!W2Y3g=zCFCE|QDEZe?wF`692%)3BdmQc52s90W|2ytr5AzaQtL9LmV)0%d*Nedj|b4VxkS8-q%{;~Hm;X=!m>I}L#j-jk|v5|d(dlzHCIp7{^TjTA{;b@0g=BAY-;d_)wrGRC)haCS8&s^F<29O>`HnWcy2`48`c`RpFi)fweI{sr~n`32#lT1Ca3}<sxwD&1V8cFSD)<D)-6&T=19rD|>WM?`TX_Amg)9^q7d$39_1nX#(^a1eVWB3iJ0y{!|jC@WiQ1SKLK))hOcpfXmy8ij!B#UV#$aLK<r@wmM_FbST_xm+kUcQbSkSeWCE@Z(HqOIFzHP$R}x#0&ScmxmbMEMz$WnxsMy(6hVYwShKeo?0v>UT$G?+%ISfK69a?sn>rbAgTO{HK!k^eo5Bq%!9{%F<ms0MEC08uru_6Ivt^OLDM{wuHaU-MyG~auGlP2v{nwM~a0Iwx|D(ZA#hTh2frbz$r}Gme<V&wGE&RnYJ2@?tbaSitQ!Ln;ng*&yt*N!K@O0++IJ>4`af~j)$@}I@P)9jQ9dGs5$<}B|cEudN0}aOed(UWwE0`!28W<ePj+Xl%1iQ04N{>%h{@$Fv#fJjv9*WjZxnKGVa)_EI)qQ{g^Vd!bsPH(|GCI2Z_By@uV*aHBh!n94JAx$}1nj%H9Y+O2k|KkC14CkUw?KWLvkL=S65(0VntLa0>ZP;elDr5;BK7sV$(5e`juD?i)gS^+&-T_<8KF<s9JD<KMa|rgkBWvYpBIgh)-2i>v%0&-*+tFS{+#uCMJkgM|GfzXQ`9))ft7E=TW@<TwE(iNtz*7L_M0Gf<0I(6lp8k%`2_^%n@7j@x%&9~dJBG_;z1weGJ+!9#jZPRU6f%fiFwsq~mj9<Q^Y|7o)^F1W)7KXZYM2L%Ke<!k1~M1?b33o)s2RI@2`AxpdT-z`bSW@a-U=kI9uPY#5)f!E+0i<vk5@j!|J$ep(6yfOeEV%T+mQv&SEF<q~xT7A-k6kEWGUXhOF0Y<Zo@E(np<>)l!>Rz~7uku9xKN%5x*x^yTID<!78KK0EB~cdScI3%pgIFIt$2d^b$gqapM=pfu=LR=IBr!9@U}t>oLg?XJ<1RQu)ROJ^U9b_G`V13h4dmxK9V28`@EWIuL)JLu8xtc|(vmcUhf0|%DQugo3o>)yHd`=!pagZ`$MyKk5@&ZWH)TU#J-Rp_@*GAOTn551o?WtmJ5~IF*9i{0?2-f8S-!MhRec>J3=hOhV5D-6mG3%Dc+1z;Ap*aoCgu?+3sit#C1PQBpgX_aA^{&ogHB5YQt^_gD-p?%7{pi-y@j78@$gnJ#eH5DEL~!z*W<$_PX_M!jJ}V`ydKlcrNLn8HAY;I{cBahJa{`v<~5M=hU^)5K9LX>Wai0Dz6h<KaSd|mx7lN@T+kkONB&ENnms<#{5!${UYs>WOSS<GYr!u;N}9F_1b<TEa8Zz<D;_mi7y?)#47IA+0A=$8d*oR8dGN|27NvaAd&8J_e{I~#e4D8m&HM4m``S3LZZi$Rb_+8@ya6;aI<NWNsL8kn2?F2O%ZP38)xcIq%sa?hnngpzMq5&Zh13|F|LtYv6!anGnTpKq9EbHi57@%_gs_SrU_`xs83A8GX@{F1I9uJFv`qkA*|I}&5Ta70*b`>QwHTDNLD3(&WCrP!UFdqq4z3@J58G%A-cFzcyMCPZse_0|y9l6^Lbfy!LtGCfocNdPKRi}n?I~edxuhYWiNq7OjBg@`IQF_FA_jv5Fyo1;YjzxnWQ;B-eA$QmF93o*0mo&HNKOL`a%6%p1)`wJ*`l;&I?+?<PPPy<T5{8Z4#m=&>{k$<@OKINGT-pKK(vMB-=YBkPj~_HLnWFHEV}ouW3Vufw6MSWk;gP4!aC-!BQmLPzJhL@SbCUUZ^r*S$?z@G7s@)iI|$BTO5=*p;YT%Xf*)71UDHlj;~oO=?lI)U64l-Ds=EwnY~X2AfITUXNeV%9vZS}`*UEAu24kIwnIClrIzHK8$)|u4pH_%*#-;)uby5CaRXtvt9XmHwzhjp0NZOKe-<#a@0`prBW?7n0F-Dy^acZ2kTBZWHtfZ!S3nEXsYo_i!3&HRg(J~nmXXY>AD=%o)`y$gtQgy}<MF90DIkcxo0~+W!LPbJaBE;Gne_uqwmcz(o1q^EzvS0MrAYFFVd)|>x1%Cn5{m!w;4`S(I_88)s{C+!RTqiR(Self57g+^(O8U7O#9qSQlvT%tt{0GB-tWkJF7#{YR4fzTc+;D)OdH!}^l!daqkLm`2OU(u6A2+m6Es9&LHL_3gRYUxAk#)vU)$PBZq4XYH~Kx`2^G|2?_wYvzHxbkVPm9d3MztQ&_$P_cmiM;rbO+K9*h?M!36FCwq^t2b0%aRWD$}+6^$dt8pBLeAle>HMBlV#)npKD39Lyh06GA7H?{szHKw|s+pOX08w$l#pP(DB6R<-#i-ZPU=t*&?e1QDXo|rVyYxegHaHm8Xml2>24le;3NGZzjJd#Z<kcYqZW~=Qp6U4Cw5oHK}w#^f1EW;J2Dp3aN7!kKCg6w@E#3u~O<j+0mhKKXbrg(yZ-GL~<zkpnSM7QAtc)4xZ@=iImoLYy2my}hi6bYz+H4eY)UOwi&5P#r+4cP&hUrDZI#8nb$xYaPMS*RpWPLc4al93Pl?IJD?F@Q%o)FHh`QT9xO<RaEl7Z7>x@bSPcb~mxWg<sI_jJi04d?gu>s$8P4wA+%A4!x8`nm@j-fL_gu03$3xgPX;;r>4z=X7r-DPZUk=`*UVf1*`13$^p9%?rl%)#((6E_|KO)Oe@F6vHj2oRY*p0bPA7OiW^X-lq_L({=HIQ9xyy-bq1G#lw=VLUc38nW-*|oG1e8kKyIAi@Wiv@swn-|v4IiG)k$r1pz6(TF8AV_W^J4-@h5uu5@rE?sbb_qbdWRzNP?m*Lc1;=JbKnk!=U~$;0y(s=u2pek%%YJK}2n=wCr}lWw#ajylyubHbaoY-}f4GVmP9oy`#ATs(gKfuFC{=yS*xKr`qmSP;CLzy8{bWP0=%518k9u%P<!4suJJyI{Ov2Isj{RI2{hauhA2%VwT&oH(I2*;;q;UeH%l`TPj0z=p^MbJ@35DuX>jZ%&aRzW_xWBz>vR*kZmyZLbitgfdlfYJ@#YZjoZy%Qp!qsC@P#=MoiKNO%9>~Ai2I>-~m>i=wR&0c9^Zf2X6Y>9_Gp*4kf#3iKZ6)V+0KRNWhgY8e-i$n=!wYbjg~t+*@~Gn&8(C|C~9c1z^;5(1i+oSQ)6*QHY-^H}qDjZg8oO6K>4|2QXmA@C%jqD@JmU7=ZQTVmW{e{K#Ewz(H8FjiQ7I&<s27N!psh0*?1|sO_p2O+E|R7zQ9Z@Q(EF2s*GYmTT*@VyDn`0fys$DW386%)_n44cJ~X;&(<Q&GFX@(0s8zlERIeNs{P$&Sv73j$jM1W}?^TUdAZQ`8q&FfH|2Q1?&=t)L^7SM?pWCDj6%3_`%gs=Sb<t58tK($%sZ6_}VN2v75Yf>}A5|M&453<-ePpr4k8WN@9**p@|X`uNe?%vj@>OYaqc2jPx7mjshA@M5|LUC~Q%bZ<_8#JPu??s{hP}1Aa4a)*eNEZ1<mh;oeXn3EY$${uHv2yJ^nTAx$!*jmYPcWeN&HT8JqlCww+VXEd<96p`4}#S)9%H(vk3^kppeY23I+ZKwRMTA1Vt5zpv+5)?fDmbdZBIY0=a@w=$8EW*Q#m?w<S1CiY)Adv2x6X2hQhE4ka+}eeHT`g6@7YCrLgqlEc5JF4m0(|5_5#q2^7W-JliLwX=oKuU7mdq2;Po?XD_YdC5$0>XME~KSI(ga&!KwMiXR+FH{2q|yoX2iSq{gvOxMXaZs%Hc73jyEipkZg}2s%qI;h~y>$bYz@D{6EkpO<Q1os?AmD+B||JUEw$t&IC2$)+}5`TfQbnnshGIh|gX*$OJE3UUbb?%b@J-OjsQS?FKl!w-RhGZwf9|f8!y@^Y1&w!$LO)bEqh{8*c@jd<coUfNU+2P`PBO0ov0^wayJH1OPKnYZbjAd?GfivB-gQm$9;K)0v~{)v4nz7Kio^Hv*(aL>&iHy#kg@L-cM_oO>;_j#r9oQo@IaY_ggeFl^Ds7=o0FsP<ID&!QN#uAQnDg_oUPAveKgRzlM|fin4}zY~_)U(k>fo4=bhvH+y%F{WQ{Ny;eS2++=Xe<Z#PQJih%)qe!FM=7n`nB&-5rN4V3)g)5~4$S@|Xs=U(=Ea$M?h1)1jQnGBfdMx6hyMB-P~FM}?4s0r(7t0-U(lO)*fxKmB)H<!;#``$()~riXTP_lXkdQB9Yn(7LkLd`aAXL3UYnSB2;-Uv%qV4sjL6Ra5g@0Ivo@c&uqaqfFg#r&az*i;t+P~o;!BG*SpO}kVefhrx7FBGutrRZ{2T0)I0~GMwFL7=E8Cj&Gmt>i_OawE;7+B4Y%xnF>H<|pd#iSlzKguiR-BvzzY9Vwtt|ZU&~o#gi~1gst4sTJqQFv_leA%rQRnA+q!PTA3zcoj$l{QAdQXxM-!FZ=4L&;FH)Zn^zYO>RyVeu^pCct?*Ad^GmA3>Yf#Q@Ao%IPy2jOK-4!DdIqBJEn=`S`T4j6-pItyP`GTB2AHw(4mvt&+WU1O=aX;W-Cm)4c;d@9~yn_zrtA>-<XdUz(F<Y~jp1e}NeX$Kjpq>nS~EDW7eyD6}I{SI8WDKJ?G^wHY$e-Dr-r$?*<9}(Lfgi&?L2N5}fq;g$B?C$k0;-d)Mt>%Um|A1`wDD>aW%ksPY%-?sml3R3hm)sa^T~}CI7>jLq2w2*-AVv2Xgi{;u@PCAx3;baKPkbCv0=cmdlR&8=#%n>Xar)_oZZ(H_svV_TzMAhPMi7yb>C1zQ9Tnd*c)K&*3`1p_Xf~t;hUP%x8<p&qi6?`0-uSS~D>%J=)u=&tV&5BgSqfzty;vQ7ezl@9B!Tb-vBHY*JOstu+eJI{lNaxRTWYUx-IL>9mME898e@fart>UVx{_!CU-;U*sx}$;3p*I#5-%t`m_0ix^=us>>L4X4o#J8|2?r3%l5^m-oZi64sUSn!qI|f`y#s*q(bn3NtR^&3K~Txzbp(BwDE=USFq&PpB@06YBpdaTd$9rH?u-)9DH_%VRp&5pDDq9zVird~GhjuGU>Q(e-61?CU)jFhKSaOcqPqHm#J@K^aA_#sieq*vfMM=g|BP<YAX%C=@e3Hh_bAS)(-G4JC!|8Xu>6mfi3K)jAfbj<`RXbBc17M}WmN!fM&l>-Xd}v&W}pI0S#NG~xUq*Z@<r)GH6EpzmV|?{ok&G1%{CIU)GJ^`2DggxAm%|4j3(wTA5iu^XYbCyG37n!yC%EDDhd%MB5ow272{=Z=uh0ZEyNFd^bVhD{9EMKtzd|>!d*Y(Bhy9Xrth+txSA`+naL>XutM1Qq>Hu#*=MnZ;0zR+j<tGP0`g(F5;_f7&bN7hx4HQ<>shh<1@pFWSkxK|$9^#~3Us{WEl-P%WZ!cv%uNoK&WQ<YFpJrB*z`f9#}O!qAtp7GE-}CbJ|4XBkUW<VH9-h}!u0OKx<gD~C@RU(bYiah%M8VRV`S&vejPeE&vOR(UoSpC@&w9>QHVA1{)Nv3TVRY}l4BD8izgS-Br+{-J@Sd-ys-(6C;hAw<}#RDYky&TOsvvq8S~%zoK;oD8au=EzSKi}>A#1{Qb<SqYQ^5O`~Bzv2^~1UMK#MJg^fAj-x1}ycL<<cBWM_|*WC$)(CJr?izp<e4H?PLX_c_z?61!(`?@*zsBLWGavJPPg~`Fv!sSVai|1sgmsWd^w3F~e^UxKvsh<OynK9<ldu>l9dax8KaggW`Ax|nIzt2c%7t0|#oG|lVKL;gdM9|<LGxUZlk>Lz|>49AA1k1{n4|Wydab%0OGqMesa4$^QY{@i+(BcEId&)0AU<bM7zq%%y16qezBYi?ck#fF9Qe0$kL^_xe0Ba~jh}i>kfb@EJRt`GEi3Dcy9N$SAp+0*QNUr<N|J7lbBLHciA(cDI{D+r-oMdSXiX@eKoVA_k#(yj-Jt`Ix><j0xp%>;_0asCF?3y=Zu`$l((S<RSHaQyORf8Mkk2s)neZ)kt;gAU{fYRBUP1ucb;-#mh>GLcrJ&PgIR>eP|M3qi(iY!-w*$l>l4~Xw*d&b1It+G#$S^fwiQuH(&NK*keg{}QZ;TV%FVyO^RCKQ4Czw&~sUrs8sDh4656}17Xg_M?z(FYT1)kH^!AfW!b2Ud4f8h0sOCYoT4;)!JYQY)gHwMkK#pV~#1MV*?9=dJR>my8Qf#|p>M%D~)$dAF-<LWqXb@5r7-nbLY0S6%Kj-e*u-r(sx`_g}GbwO>Gx(b*fO&FV2nKHAMlyOKA%r3p$%D)>#NEH9zR3RmqH^((%#B5>d!WQ<u_ZR-GnVrlRGkc6SyN2-uhGmo8HF!fx54;H7eul0qe_r$;_25k3I-qHT|SA6P;eIiKfu{Q)jD4P`}W^IL@vkOGEIpe4`Y=sOkqrsv7&?C@m69?)zh>GApE~*;#Wp7>98&=D<*ve%E%aWdC+0K)<WyL87B=J7SmMxw8b)4n_7oTOZly%D<8YF92#@7Ud9{;<y!?14NrJ7wE?ms9xVTAD|RGti&&Hi7vhIqMcx|n=OHsWf{fvRK-EEoPdu)4QNv^&<1vpz%Aca1X1Z;b{J5C?H0Ka$@sW<`q0#99A${+bBkT!JzO&)W)KD`SDlt;AUq2_~!BvMPIyl7cvHa$L`O61C<w6^n3EP>jI&UrKehQ?axFb=F84$T+?5^O0wr*|eLtF3R>adTskdxon6^A$8f-p{^@UY&IPNNeZwmw?*O+62-ndyeD?)m{TbV%q1@<jJpOkLz6iuAc|x70X@})v|+6BP2`x`)hU;*K}2=OtU0T}kWpjZQQq*qYu3(smu<h@M4{G7+FIG$ozW#}2N-hH#V6I>x0lzL7$NDbLrGVO3nE=(|B%^tLczA~DLsB@K7H@}X6|$0Y`>xC#*i_KFn#Bjo_w10iWCavfsk61^%?AE$g%OhE40bxpL^9!aX9x=HK+9Jy~>Ea=pedfK!-EgDKX6fP)YKDU^bKJ<pSyz96DUA%5{(0G<7Kw3cHuJT)$A~FA6@~&Gt8T=SnBh>j|pCWSbW69DN|tZkLgXE|;8S0@7}PHExAtoZYJ77E#r6pWk)B)BQ@Bd<wwhCr%d=DK;zWn3NVzIETtTHiRpFRQ7c@f$-7&Bjdvw;HA*|beGw!-=+k6BlKu4`Hqd}v!Jn>P|CNW28L<eyJsNpVPK~r4joc~*rNP>L{w+6B$JfHSzLw3N6xJMF(F0Uiz=4@TSx**U5{;`v;YSG4v*yU(2o$9N&N7dc?>x(H6#?jX6XPw4gW}A2wSUZ>xrR^wzAS#FeW%r6hHULIgbycTtzK_BR8P&F~)=EHGtSw?>V&KjU&T&9pM5GX;0RVPyqT9B^@zpEM&w&YAZbii|m;)lUpB(Xl4x=5xn}>1iZ?oFn<wi2Gapx6^=SDZJNPo1iZMV*rNjmmF33tzJEofMM9K+x7riIgBC>&`LtO3uIhOHs-;Q>F5z#aV%(*jA{+tA1^MSBL&TT;DN+(VD-pC)%OrO%7K0Szd+{ig)EG&o7~PT|B+L7rYa#YyM}K)4E|lfzLV4r#V4vx2p_d#rS>7CNBN9Y?m7PAGawV(`CXP^~7;{Yt$p!S?9Gw=Kc$Mne9s9LuFziAt{{THzP?LGt0Bay|uQ&Gs97zbX5a<3qcOI;C&M;R^f>C|d^)g_7SrS_M+uhYxDhhu3nG1r)det;U#OIqwx6y<}-v<2&X$UV0D4wat>E2-7ho^P!`xRY`LJHr-CWHtXNCZow6U&>RmR)KLWw!Zjj;r?^+Ve)j^9A`optvBov&R%b+Re*Js|!_O^#3R92(%~*Lbi>#%xhRj+|k{UrF9+%dtb4h{U}N8c4w^AgWBMQ$GHKX!3%|1_tf6gA;7(o&*Pd~=U!_4JFDDR6ikw?s5qxv%NCDMIBR9wpo4Vyo&33Px6IUOj*=f{G~Y=j1ynmVFDX;f0P9ko42*WwNh<rYfktOs)11H0ZTlvNcQu-32oN~pW9})+jJ&qC39c%*Ix$6=j9Vylv1d~ty|{dt3#&$4;HaFc(&3I`V}gVbYtXpL!w2F3*?JJ>T7#Bq@oz4c)qlr}{PcipP~10(cA^wzb`69JV(@q|jo0dh9*}=P7Dc_cwu-{faFg2ijVFFaCzFexL9ro?W-dR&ad9V%`gSgbd|aE|+gd*08K<6~k<P;3sk0u>%$Y#rrbX0$#Ve3zDkAGS6ryrb&gCgKp@s^`>YXsD%P(CL0GC8mqI`Bt3DF)-Py1RsSo>sKZ%5euu=_WPOER$JS2*SJi?ul4DD~Jdl=-)SyXyYih#tFpVNfBdS@pbrU7HHc2iEqkenW~%s<3nN+Ipbh#<-^R{NDr!FbL9O_d(-h=XIMRQ*Nth{8t2CC*oP9K;pdXGxf#J(%|K2V=Xy_-Z_60`ybI#sDqjjCTlQJl1%?V*f7%{m*DVaB3Ra|a0NsCHdB3AjbLXk<>T+?_+uUdkGnVEmbx>UZ)mo5=1EJEaJz$-xER^!`JFmX4kATBzZq?-szo^juo4O<4<m9wx*Sc%8la}#xLenRLN$I-FKZPXT6oXVte{JUZ#FZQ&swRIa3Coi1LbdjvFC;l7r|UD2NG@ykCz0{1d>YtweE;jFjwAuZ(g&|yP=p4In6{mqe^*8W(NaM39_hNi!$40gSekKN{(5pa1$`t$pq2@BU`3dUt#oaTX`8DBLpNfsv?d$aGv`4+9S%!*J`>AASYqk%d9b3W@fJ$XU<@b!ePGR$3zqV{<tGt_^PVg`DX(qK2|a$7bK~)1iiTVTyY^**m1RLm}+GE^0#VUNZ4iQ0Et3+6w1Ttfghp#UyxEgVE@UHSHAq$ceK<AtJ{1R%ux@6W7?M`rExnvZ2KSH+zx%t1xj?;g^tU7=*tiET(OCj6f}<)o&`>wVh6N;$x+Hf4oy3|P5u80psS6j2W!Hg#fOejp7v)fJaNMjmNw2ZNQK50M(y3#rcit&u9O|u0^6^{GjpxX4KN``BcO$o04l4kCymJ9<r}b_R|gTm2|LY#;lU*x^gJkKcoZ{Ga{{TWvgoRx2<2(&BwSDQ(!=(1oI(u3F<C`v;FeK5ZTOZAzyw#}Lfzj-gOheH=^>qrkiPRG1JkFsf3xE|x--1C!`&2UOqu8vBsR(t12}xXvT?a!pLj73ZA%d@I@^!vYK;<BJY#jgrTmx9a3$q4YnX`sODo1G8duqiCbnie55*ZGFwN~(l5iS+1{tqX4EMgMenyze_qQI<Ay@&GK1760rcwchV-Ru^)^Z)>K3x?n8NGOEA`l}B744)SqK#e3A3Dp*4-nvfAf!&u^Q%}sBzKqJPpDkA2E*I-@>nPaOM`dGa2yX%Wt)~Jg&G5*1TXJk0FJOPrOHz&APqg^%-ye)LsZsGUvr`#n`UE3qdmCV@F>8%8;n~x^eJO{z^L`(K}QD^wiRSPlG^X4;wF=VN&#%zGNAxS0nLo=UJ*$d^txbfl!7?6uOye|AP#Fvm|WJ*Ji<#*$5_T*#Io_HinLH`ZJ$XUA-zHy#R{qMoohYGlfEn1zE>=L;Jg$DrF9xQS%PP&n-j8;J?dO0Iq}dVgetHpkNWx-oDf80luxLtco|^-yZw^ilcy_-$FVI%vJAtbu5QviWUg%Ym$?`RsA)H~bAX29F)&QIVXbvOP#qTF(T(E2;M=~p#@vax8OB#02bZC%Fjqt89geA5pr$qw(!PNk<7fqIl!k^)uZWql69TabR3I(Jry4*5s5IoZP5DGs1Ab8{co-kcr)RqLT`OJy_@UQ)>?#>^;!Tl1Bln9l&kp8f!U5K}K_C5m53ux-)6HC9k)>zVp=hXktQ>`enfw^#DH;p->PRI8<j?p&6Ym=0Zv_uSls3ozCMkt~U?di%(fbj+i#h>-Iozm6hl9SP6Z{2lLDkJKJ_C@Dpz<WRKc7GsV))Aru;UH9SQCNH+^8vk4Wx$Yp{0nW_}aK&W!~e2>69J97359aYoMtoL=<1qorR9~qyeW~PLE08<wTIG76wqK1ckvEt!a5RM{~eEBzc}`cmyw(^bQ`DL)nZw!QWJ4s~8dz$A+&?==@BbotFaYUCq><D@h4s0lbUID1+YMyKJsct*HBf7`^VjrPjYU?8-BK;(<~qvvOErh+vw`aP_CiAEse_i!ThJMHO8W06t@k<TCT9Tol~|c`v?G`&W(8)U7%Y@P@;SP{vSv2o`uoWao;92(WC9_G8oHp<iN8Q>4&DfcEIvVm9Ot3qZ)5!9r1}<D+8=HWST%4bds+gC(}l)Vg7xv2c7?0`5#ao~*In<jO*sKLPli$9el_c0Du(sCesoh!&xN0LMSLJ8|GeW|cmL<eQseS~F5?Ik(#QNrTYw3CF!OKvCCN^rWhQH_1D&0pFqAQ<WC1ItM{C5w7OEj);OEH|mg%iG0OJ44*n-MqHt0VHtOJL&559Xp}PWs(O2^fYBTt0pmq7^@uENCp8U5vsSOf*F+N&*TJ)Evd92Fr+iBGsxH;7?JMqdYF^d0aEKrtas|%9tc1-y7~YR=1uOfB{7mOa57Q~9w-^D+%&HhCC)}xjirR)tv2CV5k!2JVDiC+NZHbTlr*Z^Z=8sdTBUQEwaw-1lwH;I88WEMk6UM8D?_94TuPVw$(Q6`MTHR*`aiZY|9*RJ+M+{Nq>HI_w{5P&h*KZ=|32^Cs@)qd^hC0ctwo~y)Qq{M{fvGtUO%7={V8XLN`C&%hsTE>XHU$&*BudR*H&s$Tg^hTgk<fs2<OODj)uSp6x*AX9rutXdcj$X8@;%3sT;9Jj2iRFI|9F`S9TU-g(kcSr<&nQm$)|C(uCVZPA-IGG(h1nie`sVnm(M*NBbc-giwX<PKB!vk(Ui2iM7;|pJU4wqHH4knMphOlNy8$$fZ&Ir)vl*5Nsn1<bt3)53Oay71~`BK2Wq^`YF%ecVSk5r@XR8Sg^=EB`K$f|XI;w>H?FPXS?~_i@J<hNp;HUvFC?Ur<K#S)rR^reex-Lgc5-?{S@`81uB66*eh{kWrSBb!w?PG^y{PuPDzJVRfK>~b`^ulNttC9H1}!a@W8zeNNa#(K@AedATvZ7#L51&y2DNWY^e~T10Dj~6$M0xH%_;Vj>a=$=*tkFDthSvt(x;AHwYt}H5ya@;I;$-=@nebtYa-F0qsoqNF{phdV!i>Dk=N4)N*Pb(?)Q2y=F!BO^Npv1H4B>TGbb4veQl(+{SYMvo&@n!@$W*_eJh<slqpV4XU+^n{5V}1bPJuU(HN6Mz^P2$eu03%;K1z+h$$HIu{~0X>!R7=ML9Oi15I?hM76UKs`vHHzm<1kyt)O7_}Q37IE7af*EY0$?Vl<^w~rjo2NrLzYJBg*DwQqQjIg_4T_WT12#tm*pAJ2Pe9a+Fnn~}|(G#mKEjY@qqV@1#T*xC*hh99mO6ruCQypu{(rG`^O-3D7zFT0)YQKVQkBG@%fH})*0Tv@LBO4{b<{;Kie9Er1?;y1PNtGrP6kK#Rm}Cc1Ve?E9ItoGD|H&E)_-b7<(>QNp_IE<PI$4ng*62hSF$Cis9*W%rN5u$@$se*qXU$IjJ1I_Z-z`LV8T>|=`i0lC2L<JIqy{R<{Xa);KwO?I#v%mtUcQcO)uhI%P`_3$s)NAjp11TK05TZ^K=#doI~Q<Bg68d8)y3%M?4Q*@TcQ1`ocgzGaj;2GosEB03B|?0?@Cuy!=-=ha?-RG{>MluXi01;Y}IN8qR=T&WWh!#M8-`~=?SI@He{QU3s3MN?TNCIL5bSKM%jLZ@jHfAJs8j<RiWw?5Ou9e&fxPA2%s7I$5@#m&H3^erGX?))8rIlQYN%(<LVYQ_PY$~<h3AMt{^%Qu`@_bpa*V&N+aa^RZ<plV8Bf{g-DKPn5$VK6v-7#zA7Hp3i4tOwYJ&lUfQWe>J6{afE&Qb+AVEj39pOKrve#@4A3J~^s{B~=%0)EUQ`RLQ}f`L!iWT6qL3^7Zfq}~l?(8L9F~WV8fbne@`FyCM6cvOKE7x}9HVg*JkWmlcvViaD<k<ODm2od_1nb<mIwotXS6$C-l<Ce`VuPCcJ&ZchRcBz3MWj{VfiOa;BADurcxR{7e|n<Q_<ZNm;kf&KXTHHHOSG?Qi$s_k?-@*JCs+aF0XQL%o8tN(QhzB$dH;W`X`S?zxdcr`t{t{3eA%tY8*S0;*tJe-b}jP`ZaFR50vJgswA>$OXrNAMMP$u;b!!&!u4Ox;n9TtS*lknIB6y!wYYkaqz*FKU9cmJJYLyvl|7rBTw;tGNl!wh+jNjg=M_nu{ktcrdz|je*w~Rv#$_}~YA`nny0-_D7T6OjFjX+NiSBy}<L-Sm1m-;)8%0tzR27Om%F*74rxPKGq0G3sdmSWVR%yadj5kIEx0b~5C}dokSab2Pp+CyQSI(Zyysp{M-gpBgDq>6uueYy&;`iTJEM6h>+hPL4?=4TZU{l3J2h`|+v+}bg7|<n#Emo(RmC;R^3!0Qua7O{?kt3BT;ap|!tYNSBveJ+5?n8ai-ObfG-}PO^5eu4u7Rv)pXfc8`2CIz12C@%o5jr_=qu&r9C<hB5a!TNo4!V4pFCPGV=ZL0Dif5=~XhAU;`tUb6PgHbAQ~8&B2nFhNk1MebS;M2Hjiv^yIMo1+_iQzqP8u(7jTiL_20{iwxUOS%>CMV~>21QWjUnEFUUpkA`0Q+<Ph)(8mUTD2W1iWvgviViAA1${8xIXoX`AB!LQ)QHb^&VE!S>#P+S`A_X+buPw9Xm~qwzI_)%Vvsd|k1I81QWGQ!%*yutkD0*qe^RG+zVvN`77W^+tG^Gti}6KUJCvIGaD(M32h@7D9=3u91?3&f3r!`!e{1j7G5^JSj=<@u3P5`Cqg}rX<`cJ;`nzQ^eY)uvbL4)kDiRH@VslE_kVc54f-vC98Js!GP-rz~O*`BbyYAou2z!-9nx2i+TC0JB}y6ELuKS;tQc<J(M0&bv&rD(d`n2i7vzc`Q%l_)%+(38@<d+6<?<9^}a5!8E^k-7ldJ6L{ZN{nUUsyQGNGIj*;Dkky-A5tSq}Ji)+edCU-!!=CWK5VBoxtgPU{GHe8`?avxJ+D*RVdNQYWW$QR->UL`M_#W`9Tc8U$}t`p7zl7OlC5psvK$YB$P$_Y!&`e?q#8_0p#ag(S2oOw0p!d%aU@@Q78PT8tW0IaSuhF!#!vZ}A}8%^=R2a5|cx1+3ef}GLKUHD(VK;9qrk74er&^md)7`DUP-u?`8PAI6v%su6om9_RCcG5>Y9+4p<=y*sz*La53G#)Qf<H<Y7Ig%cFVtUX7XC$j<a3}-Ckg+5O<zNYNBkMNkzYV*HtKV0#3nfS8gi_(Fd#Ue6EC^zQxo(wh|E!E5ig=z9f>nNhx|q?wz!rha>eb?9s&Q$DfRSJIsuftkS;@9?1W-7!?)p+yxzxJx(Yxxi1VPGI;q3#c^0ig)MZAFBP!566=ETnwXxf++pd-<Xz`ySM8B0mVw)p@U;*vz_PmTT+bf@AdQR`Fx+91Rqt(S5xs5X>1G`TqQ;O9)C^*iKP9Hg0#0CA~UT?8N3B~Jo;-LRP0YI@rjoP-@zJ(;x@uiWz>I%DR#cMwkCF#Ask**sh42V>c)q>O1lf}w!kNoAL5_^a|=$)!@}>#E-UUneZ|^DGJfAoJWDhRziy+uR;!aJ=E|L3bNxuJ}(gK?+K(R2%#5t7fr`anPJLwq37`8S`j}AVLfZATs^75{&^A?1r^#Kx`?Vy62%}s0|DL>c@sQW5AsteM@7Vf?ef(N!liF26__cWgM@+FBM`;t)f1nFk(+W%;lVfkgkC^Ul6bsg9N859DtA^iOZ)nsQPCRNv3iomLgRV&ixFiuux~7b8B>Qu`y`@{yR{}ZtC<lik@YX0W%wcjPG_C-&Izo6L;$G;x^>nlQ|xXfY0i(S5+Towz$}z|4yz=5MykV+K!waaHRlmfgGKFbC0a_<#3Wel8tZF8=Q)M8lRmG1Pb~KApr!G_&KzrW#(+n%!i6>bl){SE@6|$)v4;QD`fBqMZIaBL%~0J)InhKb-BcJZ<tr(y-?qhU(2Rea<zR$fHzDuK6kaT!3~#^#UI$Xs^6CiL5{FxBr|{}S=yn4=OR{v97(v|f8hl>q&0yr@enZRbVRn5iA&+3)GZj;1)1tL&^2VY2-Q1@gG(|x3J%#B1(8&0LaHkZF_~maWSE}UdO2s(Fq6`J0NZlW`XTxIYU-Bs>V7z4-`|^0E8Ign9z!T_Li+w+3Ajc~g6%b=Vk2O#zVoRJ;*N<_ng*2d`n*AWbX^-&AK6eWIbO*<J=K)(gij@Mlo8NvYZmmng<Kqi<Ee+R(*(qn0({p_VR#QX(mBjdDWy~t!hcq>RN_fx7S@8iFJg%FCQK_dl3qOwr|AVK7l2yaRKD;HPQo#5{r|d+C-s~eUq{#<XNo=QR4bC9uRD457wak-q#>xxDm#rNXmU<$0g9AmNB$|9p3pP07%eENB?J7Om35&K*)9x%aWa|Nj7VeCvO5&uhrwqYB~NgUVoIUV+z6Al0U3}Qfc914u3ek-fEM|X8Qs*-QIhROys~XXY95z@D29XP46l&{UGLB+|A7jo6Sx*!R;wnw;C{c|5mL4nlm@eszKT=Pc`;~N5B@t?YA@7m_7z8S3D28%wMKS(`?r)ZMNsyu_oCLNBMq(;LR~>Xb9spDDVpLhSS7z?aDU!{o_5=?GlPCZ)GOwkLJE1Pk8%7s#^KagCSEsUHQXN%wnZvXBAwVb@!RNfGNrsRYv0)6<#4@Zj&9Q#&fOCk17$N62mse`p?&sb`-GMw9CG`?3JhpNo_;frZ%R|HrPy?|%9WfX<ksb#>qw3Wd}lBbaFI9&9h?q|&G&p-`h^J<i395=&QSjJDV#&d(2><w=k89_7jEXA6PXBxz%&F2F+A>6GmCeI7kYo5#7p2M;Y2%sbkO`H!iSeHQfg?e#bF4UU~<kX!bCJoDcX3KqZ_iu8W?3`{W%)uX|+&>IcO__GjH5uAeb}Q+Fs;VNo}f==ygcJF(1O<mVV+OTy`k&+0}E>eQO(pfA*a(NHMY<BnKlHb2-!0ZN+R^`mwhr9&4sHhjF7=K9OSI%kZw*VY~n=5(CS0i7==x^unqt<3$lg;01e%$;_-w;!rJ?AK^|UCG6fK)U;1}%>}io{95#%)cldb!uS=e^|hC9xlVYuoLOzQti5tinbL%hp<OH%Zx6Npf6<x;h$q|+R`t@#btw<7E--m^dMuHTX8@6bQ3Zr4q`nPQ4oDwaEqPZ#7Ueo(@hZZ?yfoHxnusQ#rAD(&Epb+TZWQ3O^48NzI3;lDW1kXca}_FqT|^4rdhE09OLRc#!=se{k;7w=iQsTHFg7}eJ4|87bX6f8J*TAGnm2=G#ZBh`K(Rf(Gi8F-8@WWodsHfgi`}Wa_t84<2)^;ucKxofxlk#QLxGUCfD}}=+PQi$a2S8Xq>p%vgRlAL3R<!|T^J@i@Zlww)Yvuw?7O0fW!pW$pupWzt@!)-JPF1kRk&0VMds7^>JgzDi;@y$TK5RE!b87IO;JlD1sIGd5Y!luyG$EitM>*#CR1?Coyji8IC+-!-_{L&_d-olu+t*+)NMT?z2Q@+RrCj1QUxBqq6U$wxgrfNe)V=+#yG3t{C+&(JM~-wCx|9sG8_Ej(f7Ww%J1t)?%z`E{vEF2J)3$e?D8s9cm|jwNA1R!$Mtu&izMDcf*v*(1+OMekaF1N_Iv#)K^MdLCS(fVPeQPnx^i^7lrHrX^s+70OM%d~8o}c~Ads{=x5nSBjZkN~T^bq))Qtk=QxZtx@~J5?53vvm{qh+hZ=3%|cBavnm=1_Ek{zX%aBIKXb5*IvgI5UI&D>L#a3%r}9vc&9k6i7JD5LJ?+z3pr@h@}nZ!r^>|6I8Ns4lEzGO6Ar5vAkXh1jl`lFtM9|N2<_lI<uXSWZYb>O&|ZKYq!j4l4VO@oRn!d2auxse3woh+HM3V5DW%002Z^1%yuxf}qS^!z8U8Ad{QLMY)R}r=XG=y5vGEQkEc4A9+lX!5Bv9H7cC&V+$KWWT22lfj6%ptpdVVXO^jUoEN~~CpD>KeSuom<5u(v8X-V7Ys3*PL1=D<U`m)?BHA&79x@>q%DxU=U?i!tc5k`7r@R<E6djRYYV&icraI!TQ16H>Jzw_Y2j9qkP}~>4;QpD&Hk*yVThxnKN<=Zf=MP)3IUP&GdL7|v^3Yx+yZG)SM3%g$jF2z!;Ig4Bc~zXpMWh>nabp$=FReeId?S8`FnRJ2;TnN<gBM;l+%cH8SP&f>*;l@b@XA=|?FXs3Ze>StY}>yJwFfjAE1i}m-K$xi`ZOsg^Hf8l#DPYjO7EhsumD;B2Rr&n@Tm{amu^ZW9W>_X;BPoB#iD1gu7yMwwoP98j^ustFKm>#rGRuC!Dp91-nNDwD3=JAg~YL#3Nngik>A1XKO0}?G>z^tCpR;xM~38-<^%6}o3K0%w0tbpS`w5qh9B2bSw7fQ;)95Z#;88<WggBFXkUCe7}oYYX)nY%0vNUP&7$~97_P!+;T-+{Z6v!w5G)G?3?*N<G)C=$UwjoO8R@iCX`kYx)>z|9$gdy!qq1SUNich*d1i|{D|6u+?iy~&WFi<mUq&f5grAwp_!_-#QWDTI_TSjxdg?~O*ue{6rY^&-!?Pmv;F>sI3)H&>f%sSbtz9*>ObrH4X_%v61A|QDsDxew+W}1LqH+e>)F%1ue}?YwZ!QU_vEy6h(-MF!1*2g`rxW*mskOvOK;Pu9qejD;)*Yt04J$DGlHk-jkQ!YJV-CwZL<EfEyEl@B$UQNbL95dR&}BA>2`cxx*On&6`@Q{Ydxi;51k1c2+Ms$b?Mt1@LBol3_N8_}E9!}mH!PRamQ4^Idstzvy)?yY*$?S>kKjUtv7{kyE&`e0me#HvPU8?<G5LI}!m8VXEc#CFk@tKjNu4ou3(UPhJag$kHpyjPGT>7>Xx@-C)`<hG)Lgbc98Pny`1s-An|PkVYifnsEyt&ytYUvmrnPv5loHH_9IuELd~|0HRUf4@s%;8BS^^9=d#z3`GUexT#2*#@dbFJ)1Nt6%o$j;e^11gT_T>9Ml2q?%wS@rFMK@2BU~E%;CxJ{{D6+GvctOsYioZ|kd?^5IIXuv_NTU<CB0Tj4i-_S*o16D#^W)zxc0fYau%xF>w*ju^Fov%#QPjK7?ub|iJ)+PPa#Bjhb~%Abz5zHC3T?(-UEF94sB5lq;uT6tzB^}XpF14CkRX6bLJ>wIcCg-1=YJ~txY?)#rA31a#LM?Xyp<<ZhfAywYAgfElt(FB61f;;=M9?i{m{p~(lP=ZoWzymA7yTtv$h44-UK_JGz><+F-He|AUF>ydmIlwO&LX{*axq}V*PxOPyzP4jXfh8tK;KLgq-+sjGK7HIB+L;ZrOHK9LJ4%!i&+l;sWS&0-Kxbo2{#*;f9t;0fWa!c_G=t?Q4{57(l!vp8qG2mH4YK0p!6FFonXH1yNS#pJvl93rEvj8N^VP0{i`uZ21p&3~A1)9QlAu{7r3>9r6M+>VbK)6FdF@gL2Z~Y<|u@4XG2Z6bSSUqbE#;l_4LCJ|l_6u%lrV-#8Y~8#(=56PZ`q;#*u2aKtgxANhBu5)K^li|Vfr5xz5QIz-0YM1J3=Le>`Ktqa>XbZ%0KV23erIVHWGp|aJO)7ihWY7yfl(+cSfT3aWffEs?#=C-`mi2mvIM2;)SO2ar-*WNN9iA{1EI9nRI!}7gZgj6EGt|Gry9EvoSfkf^t>f%3Ay=shG5^}$+M3lPhRzOkr3{tIeyS|MDX8i(Dz9d-!dh@M_<5=Lzi}pnpcb-oRN9Od_P?GvKe_pu&kuu@*c$e!{q*4-Ed7!;>&~cuG1N$0~$N7EBow?u&sK4bFRI65sd?vEK*rKVoOYHS=qi0hJ3z=VPF5#C&m~~8^^Ovd;<`k)8dlZ!bBd8IhI@_EHJeo*5v}1dnVJM*#!+Jo3RpIgtgD$9{O?DZfk1&u53H+fJqnR%$SfiL-&NO-dlWk2GFnl#<_&%F*sj2{l5M6T_U}{kG5C+kCKodv$z7;v;AJ_a41UGgX(sZE25$V_4Cx1b%>ZO8OI`{o+gNqkii%X@P>qPVUcao=*P_)7MO|!l!Y44m?W+>9MezhoQIFu^B>uv-VOj9Q>B|LAF|INiFteV!2@LsU|WEUKS#o5filAsJ{(=W=@s~yDCEUXK9z|e>dmbFwVJOZ!mE}LBIV#qlR+Do?fb7ULwqxq)AC%{dW#6JDG9So)0PmUa029Ffvw1<lG0X*iEMEeIVPRE@aYEScmQV{^5!OMe1FW73cjT3ssA<Oler6J9s<`cRsawmYdz2*yCcm$}(aC<g#yMk8bt9}tM7N%h^X2IUlFk1x*h^o8$2T7!xO@RWbk_<qC993*+I|fS5V5nTkLse>Y5+PuLlEeQd)(Aq_1$}~^M$G@nSOwaGEL@OQ%R)5(fp2?vM{`GB;56Cn6h3i|C|h3XVm6OwL~?EkWlSPHv5J)d(&$GlLns!?dk43MhQHYR5a0Y=@@l22_a2n}Z6r6sh1)fi0pUv|R^9sQEj()`J@hlDXQnVQ6oH6&{tf&KP%|Y~?y7b-DDqnXr7F5slL1{{rtrYU(h$zpn`RwfZsgN_heRWG!jwB(4ILH<AQt}9jZ`7<jlqV=)20;jGs`e(3#l`N;>$qKvNSQ%!KK}%YJ{1SGylZ>U2)opNi4joAVLj?MN?NOltG4YETk;V@Wq7kn<YlyITpt)52r^pMx(G`IW#x>$GGhqTA!kA`ipr$)a|!HV0s%+zB}0=r{eD+*+J)FUM*+q>hvmaOU!IP-f$B#oL9ClCkM@^@dFF!F}gbcgjFO6Uj=<29n(5Yy)USRmoDvG2wN2mUB%VMzwi&z)=#3;Fjk&)Bq*4?Y<Pwxm`79l4BuVTywMXm9>E$S$>94hdAsxS1ih_7SSN+B5RVOHD(}b`p?weUNiVdElhgw19UClP-&4NwMhRE<i%Th#Es)GJK_u0gYfvpPBeZi3`^yOO1Bu1}b=l_;(Gq4)jKCyAD@R}?ewlT%;PjoDdFEAWXXpKW73fq%o9xw+=*mJmn9|nKrF&~LIVB1>i+;{(QpgONq6$Zp>AZk}OzY2on;0N{xb@CRT)tIQryd1|vb6=}TRqy&>P9~ldc#5w600>r?QR#BFNF|uJ#y3EKFqE<ssK7p(&m=&GpZM;M=dKry%Rg3J!q-)SDOiaE%X?OPq1Jgq`b`S;lK2R_=l*SHl&vs=j7u?v*FzCQ0()Hh=>z0JxgEBskQ?DVBO0dC~p8{0K|iQyVrXayO!S&o@nzLLlpXsjX<|8$VsP1Az;JjBRvPH105s<zmH4%uUo_oaw!z3*hJIM0J(|H)O;RzBglr+Sm0|VWVk;_d+Qbu?NdEP+zK8<89Q8tcEdZU{2#@GjVJ@3ER_-(Cu@@Qf5(A}>D`Xyu6{~-p6Bb_VK%5y_S&=jc677K^)i~uxFf@0lUC!o$oXVXU;Db1sQryxe)dH`iB;%Yva=S`PZFH@NjR4BP;;^&*LsPX9k=z;X5q*a(XIi($ScLsMislk{!ir~v2C3pC}1yz@IhXdIsyNp(wx7u7dVQ0!MSnT0T8ipisSr=FbF&x1@h#Vjg0C7zn|4XjsUSliGx7Qy&)Jbz~@@)9dpe%$;D=di{Jt;lVRTz(u^j{a$o6!^E)QCxS81KkItVn;d@o-R$x<tSs8NkR)yfg6D5PJ^tWg;dc1Inv=x?#XYq9bE)^UPgRPs{j&|btvkub76YCWx9d^s*ps>^<Ta)eD9@VKLAW9(CBmc+&8@kMoVpO6z8Wce^xI%C#HHk!6)&z1|Vb^B|XL^BguSv`D@PD0?LJo}AIb3EmoH*yHS@+0gLD*DDECJ8?3dUGHW=B=~1PN>*lneu&gq#4LKw*Jzmy~@xaJ&)~ykCeY8vQ&^-^HPx?>`|`ClLO({7%Xhz|S@$g+!kn(}iBzWqb{6H+{>n;wP%k_%0jy?>>_(g^7Sfn&|^9F?sA84eZJiaHGe%osEg9a3J=?01w5fNzBTjSYc)9YR;T}{tgl}`$CqmZ@9GC@I){+43D~j-DW;V$_B!x4OicmWdusmNykZ!iDWpuL@sL0UnU|FPOEC1e&f{DYe&lGN6%p|?t)r6SF!bh5o9aBdUeR9`OY**)z}|!Qp}%Gr&573@6rZ7cj-49EeNquAKdR4e%Ro}*Iy&E0mb#&gzs2~*Un;3Yd5%YD-aF87=nM=G;S*#eDO14o<RKW{=p{8@K|Rguwgr5T-#=q7uZVTU<DaX<kr21NjDn>j0LC=2^2P%uHtRzkQzVN#E&L`ZwLs5RN%WJLm{SE5If8likB@feYfT^k3M>B&(zDBU5*n1qhpGEla?nzbM+ahSe-C+lA^2g=yriaChZ;I>yBG0SQ6fxpi!#uZf_0Qp&e0I*ssfF3wmPWj=kY5?~`CZTNP|0m*<*XxikvV4ygZ63MoQ9ie6c(4|WZC<S{lJ2lzN?06NqXwi^7U9Bk%Ze8<DbI84>@^Iu<sF9_A@f;0zTwZG^LG#aLG8oyfFVlbw5rQ^(~@yviy%T$`3RPW*hg=C7TQu+C8$-&>fGI_d&^@CYW3RF|m7<ds)52pWv8|H-sLD~=BGDQpatit=-y~GJ{Q;~cfx68SO^-6vF<5)8w8hyo{ENdhb;HDr@TI*iL3KZ6GuF#>cNEymAZ2d=kUW$VU0{IHM@_tN0$+#i3k74Zs!PQhkPTKlde78c)a6DZ67+e&8s5&692Z!h#=H00+O&D`s+N0Mu6u4hgpxk!_&@JT#z-<sTjF?EAxmkqf@d*buMEyDBUm@H0l%&%w1x0d=p=nTP*yXIaTJO2-BQsKU7=hc^`|y{r_z8BH9m)QcE25@V5E+y<|ED=L6>c5vxfa8h*|qlZta)yn*<FpZZgP(b64ipA)eVmIMjVRBB>^*1pjb4~M=ZoXk<CPa#YNhox9zYf?s7|@Vm>w`hgRV6Toiz`FL>0Y*Ztc1p*AQOG75mOcZo7_7G}}ns>hb{8ztSJxfHJg3FH(y$mu#5`j&}eXSHVf())*CJsTg_pN=+vXrShHkGfmOsE9*ShV?nfcDP(qPb<6HG)v72FmR*o8Z%oG$5-Z$+C%g)w%21DpO%2H?mp;UR4)0%dZJ<7Favmm0NhQNJFp<_y5q5TXy^W5l?&dz;C18V+*&3o`6sv1kh*;y)a3Pjj0tFvhnkNX0k2DWku+38UCmSXSgz?9k-WT0FqrIJ3E#0eTxke4{g~pZ1|5lXF|hsP7Y4lh5kr~$(R#I)2en5aK#I^~Nys?|m<N;`Dy~hIUROP~smY8I89e8zn^NFbMZ7RRJ)-)oDdk$nKiDZ3t^;h)ckk>6g%Q6c6R?WHFjXEaYe54*kuGstML_R3YUedkCD&UL#SrZrX>R&!%Ypv(0A-!AX61tR7J|n?FzmWqMO4Rvb2znS0zYgcBJ2QonvFQ(9=F|u0b~;ddi6LgJpgN{+T^dQ$nJvu_jUm+YsaX51GdutS496SEOfqdcz#gD&cWwI+j7y<6WQIpY564yX(>tq|Noc%LkZ0SrUJVHlt={HmVN$W!bAhTMFX{|-@?NahX)){p*&2}oGP}$s<k$V(RWx17-dbecwAB*1x7fTK14sL!fjMsh_Xqecz7s-r&;tEji~0f9s-yqy5~}^<rQzjD=N4&pYz#~#>)Pr^9mnr{&+h18b`&tqBXCbmi0D1#M*y+=OV+*RPw+fi-2GQ4v4@7JY)$-85w?uo#S(NfZ&KQKtxG|>0qj=s<^5+zD+J+1o%Zd7Kr)xM@!N1&T%@Z1#K{)g745^DpmgJ|CuSQW9h9eJ79^j<;t?rub)5)V?#T4&5R80b`F^$EOe$1OQA<hLLpLbrtJP(OEPgr5EyceKfbLnp2U{Oin)U5JRW@21J7E}RnRNOdo_!K(C8|r+<U9%^N-Q-u@B=PbPQQbLQI4G@&TOV=PJCzNEJ8{UL<OCkw%k4B9WFY%%O>e?l4A{tLx_wu+wU#L&*M@=py8U9AQNaQ1L{`1T-ovjNsnNQe`Fz3JOl=AweDM!1tQ=n~?gryW>NmF>h66(10b9MZ`(1FA^)0Smm2pB_f$LWm0|O??LAf&WOxr!wAgWz3RLz)W$syg$pmjk;%&@HH(!O`AMX6UW-AP%_pMbeUK!0Lj>Uo1O3K2WG%_3cI$uZ0%_yITh=efbNmAc5fKn3OmKXOH=Bv?*o}vHC+bTb9Gi)yn4qw*Y&MpIkI*_M4ozq`u{uN?EDi{?$nH*-1(!IsnpzbrgVmDT9W#hIP%<YE;$?2rGlzNNlBlEMF$~pZzvDanP5&k;>ZNP2;1b7k>!A2!u@I^-gBY|MA`b23N$77FjpF14C<zMeceoA=>nBW1*1=-dQ~&L$-E9=dTO8Iy2r~f11O;bwO#Fi|76yaCe8)1Oph3W96Pa*8ZFQj`_ZQjjF2ufQ*5h8-fM_`MrRQiM5Va9D_E>AJO4nkdZ-5#GQAQ$3JVO(ewxh%rm~MEk?&TnN2Fi9ha*t<YtK4yvdrrBcqKZ^=L*@tMF%fMK=@=R~B9D+=c3zFx)B`YanZ8-35!F{yEM{FBDWv+NokUYylLQHta6y73!Reh)<EbhP5idUqZX~Kk4znH|?Px+|kuZl~8*Krsq9XI3vG8f8YGa*+jugT;m<C7l%MhdBHC-(q<xDWX#`IX1#On^L4wL?zUhb-E>Hb3$p%T=zyW)Fr_N3JENf2&8=W-phQi4Mr?sPgr{}(!+v6=>2(iM7G7>7d-Ohdy7`FvE$1`h8=l~LJO>o#wp@PV<BH=8+W1&ap~u_-V`P~0{Im#{fbRz~XWdL3K&E^0x?TDH&p94(uAM(lev%IKu?to^g8tn+iSE1gYu?#UBIw-M4Q!sqc}4-C#U$gslCCzFZo+)YQLd<@RWK*-w>B<u1;iFc&`8P{lhLh4?u{+Pyfm8sJR>vY`k9W%sYoo{btw>7#rxuT-F3J7^RU$7B%PPrXTq3%#8em?%#7%}hK_@453y;h6NI{W51ildUAE@yL)!e%)f4u{ID=R%a>tB;LBq3*}^4bFWcHY%1w8@~c$t;N=(eVYIC9}Oj)<7^WqYcoC+ha)xagV96{)e{CoK}+F}SOVK!g;IkeMN%T0(T)^KRZgPypg(A;Y*gIscL;%r5e(o<qtU0rjvO3i{f7sK2umj6hzAG}Hozg`00<7U2POG>c4@*V>wKKjl-0#2C57`<8fSE_(&^IOoYTeFv;c<(5UT4sC7tc4R~IFfUTHghFUBWb#`Y)ai}m?z7#)mGt2?AK)|Swl)(K~w{-A_i9h7o9e=bg1;S*sf3}@f56GR=Rn#J9+A}jk9$U?<jMe4FS!~u`TPt*d`0*%6BkKtc{gX8lhzOWW3Ic?6tR@!2n7ILM6tZkA!9=zMJ9v$n0b9#-A)oI@jV;tRuM>l@Nbq`xgEyh&vhSw*C#rDDi0^MX$&%6^V2R%VhUec<Lg?tn$T(~t+f5$?C_WgyyGOSEnG8V+b+=GOv&4FeEX*`50y~bi-Gy4nZfKGD^@2DNQ2>}Hj6_H>ME<z~~;lU5kL|OrBc}ZI0$O8VS@?0aLfQf6ViG1!2(lJ(IC*(mP!?g|L^B=2yFsKIz<0-9m`Jb##r{X*VNg|^o@t@E{gg9?#mY3n`Jccoe`fU=dz=~QH(X!Ssm{0V)2b*uL(t2n3GaV0?=^vE!;7Ww58ciH{x<t3nVT2JHDN|a%J{!z>?tz@^5rQ?8(ls7C;X+E+Vmuu7Fu=5OBeb~Ve6XWvyu3yX3j-t87~S@xvgb-?A!T?nG{~qiFc|har5xsu80qWBE@qN5S{Y;4Vwi*Rs9keW#@AeRoWVSt#H5GlvVMavIz|*ah(9cs{!s=y&sdp@%*Br~ycky`qqqZ5=IVhuZjZee<&8!<d8^G+iFw3-skqT*WDuGe!r`LYmcFimgPlh0cIVkkea2p#i)ORCKCyZRHjH@}`po1)zHkA6i3=qT<`Gv&j4kWM@!w({QW>9h!v($Iu5`=ttN$sclyWJ$yEs0`;0@bFV{9CdjhKdpsA(O8d$PL*gCT2eGkp&Yzlc*Jc{G>f%vuZT@MW_Le^?V=tS_=Yw2#^dFP`nXNFWOr?{mD=HOPXm1@eS-Ynv;Ko!FfUVk?jZo_H_TVayGd%W`;`9mZyfwh~b*l4uvxXKlP*!!pvQt~Q=J99uq~D+_(Ic&nH*UcTv~Wf>RB1LeW<MSVz~*I*<Ylq?O)IP7V=UcH|Ctnk-yI**Orps-L`RMnSWg|TJ3>^I?il!7d<_v>1pd@@GoTm`yprxn^RMhBzh(btehT;i=tDy&VRu-#Gj>avni39NJ_LSdCIA&j)EgihOQlvGNy3PpD8OhS87GDv~3z1e0&^1OXQm{HoWR-BtSI$J`!W)sdReL8KjDKGkqk*roSiJa5DQrS*+i?JesPsU1Jy6O^AsBHHt5m>WHl`VU^lQ2?$(A#;$Gg>K<Y~mEym8>K5I-Pp0#7U&o*Qk8bxqjW<JjO;diOi^^E3ryS^x5;lN||(K(PNBGdXtolW^~ftt)cgPRZ2;WNNUZTn;l_CGD@NC70yi3=#cWdIrt)lut6?mKcdjRe*PI}{hB1=vA~k}ve?hz=wz7$bBn=0z$NOdU9TE*ln3Bp_AvA0fvBLUrueCjrLiZ~yKBAY7e3lkQ|^jc*J9JMr0d68%@Tu47*IEfIg59r`)m(`ZCY$qhFlw+^ZXSSkOay}7m(T<WU-6ZaPicHG3gta*d%x?9(=QqI$!s#zZ_;^Z^6M91A4%wu^u#15~$DAds!j~=0?_K^vwW=X}MuW#^YLd|0GLh{oxwi@ix3{unhdmX60pJ*x$LRK)(~4x~j5pg~eQfw?ajxs@AGn1P!~MikaIvxtGT(Hg0!%4dYS6h+#yHe#E=n47zA6#0Ubls$#eB;kg>Jn5V(QUt^dpfL{n|lE5*n!x(6QPpyR4@LE;xJBA%*p`@4s+1yn&e2mA~iYtn(025e1RRC!j&s^YK1%e+sEaM_?hO4TSd5{GR!esUmwX7wJC>RjZa9~TRg?YS;sW8}R;;E^}mFc9ka@@$xf1~!|g1K_{&k3%BsPuS>sQ~~40tll(02mw+Nd)3xG#HE1I32_f^dX3m2~NdHqm`I6ipnUO;TT7tL4W}mC>W3?06McEbS+`X`FOCnV>}1CzgkshstXun$0`Rl{2QQZf1=dG2SAU@`%cIz4hfk1qSf>xl9#SjA3MrtUPpB_a&qDn^vWW@0jjSkkl6Y2{V26P!mX-UUmR<$0yoJH2Q0JB^<T4}H!Ry6&Mb*?*y)gT$5u11&>eMVIn=}__;oGf>t^MAY;CHIObGHvdG3L?K=Y@U`q*;}8)<zHGJH0Tn?)_&;Sj`O9BR#wpLSijO;I5DfU&{>>N$W-RN0icDoeY8U6=1#X=N5`ACO!#aK>0z2IXjg>x5Mx7uh0z_L9{?x!9KA;~%ggku6_DR$_B!ApW835^sKHWA~(F(;@8KBnr!F&Gq^<*G4N#OMs1bTaEHLL@^kyJZ+Bhu9N-?^DUt3vOHIFO*$`?>O-K~j@@U8XK+0hmX*9cFS^}Ah)DwT2W}oTu-%)bq~&J!_pk8p=NCL|-^~IPuG1Z%&x+KF!`B*aj5*Hdv!y#-z8kmm?r?8fPh}H~hka6{bJ0iu#u-05)}YJL-hxc)TO8!orzHVU^xczs$!X~ScKPIW#I;kQ;`~nBb6Woohk2QwhiTtjA479Uhd+v8J!bf1;nmv%o1aQMRx_I&y*D`#GVibh&?>v^&?r#snjr1}i?p%mUI-?bwed^C)i9Ikb~soH$-4c%`1!yO1a`&XVkwd^daBg(fuRg!YsTBFf08M#(o`=Vk(`sL1|JO!kX0WwV2+ZD+w6aT74)=VJ!FYb(EE-nc?7<uR-ZjXp;aV34H-vNHW)uvs0k}9|4ANEt8P7Vz>QO(Y5<nUPOF$`=X)kT%Q5GlC*z!k+gA3?z_tvR1lKzO>r$5=7;B@n?T`*wCL0@LfQP>G^PPRvvyo+Pyk6n|gWYc}MCC1M<uD7ggf;8gV;oat=+su<GJ*PE;xi&s*i6J20Vd|c+cQftlVx-Nct250?r9s-Ni|n-JAI{3(QA-blONAb#Anfap{SUV5QAvl`ej%c&^Z*8utqQ+Eh3SC?>3Qf8MTxBQCJnu9@ADNaI}J{b4CZ=izlh@^qh^9CvleM9aV&T&|X>)5P=NP+CVd!%cvsH1q%8716SZ>m`O2rLV*}gJJp*O(!|GmJl^px>|Dp`8U*M7t^Zdl9)!DQvJ(=@ZtwRm9o@tKDk{66Op73{GS0(iVBi{@e7&RME$*1W9Jj?3r8+876|-txmz*y{!m$|+5`?^)SkEJ|J@p*FzD!{1k=&<?)VgHKHB<1!;G%uq$msxA3f3wGb6?n&B(E7T23eCURJ`)U;yhO#CjQs^C(-O+nm2rT5q*zMa5lC15j8LX*qEIfG|OiP1$KU5qUFK07feFAKAz0T__KtVUdDgQ<lSX?y<;~jLSxFDFiATW;i$Cn@$o~W2lC1c@LBp5Pe*af!hbpV?U2hc1R-Ko&h>$37Gckht@RO&GBj=F)+opR*xa>z_~KB1KMc0oLw4;O?hSd2%bQW@5*n(R?B&uiDy0V#hcSMWFeF_KhF(Qd&dMB$INa|a5<zFF?E@OxM2fl?&J_m+#WNsoaKQs914{eV|A$^n7H>r@2XYv}OF($el-ASLZ4xyEO8H}k3&L@DF#;G`2YEId9p^cCiTf9lXE>5nZ`G7S>QT!cI^m1RsXCMh76t`!Uz3I!OHt35lFNP_EWt(t9GE*MVU{M>+J=j&kL3vh?jCxk7?l=4`Z<~grR09^LRB!RPzq^d0>Q<eFlcraG}#iXEAKjKlT<(ljcg9xk%`iKs4WNbP+QyD4qPyhg*CcE_}Hv2V*+QR#|U2S4>I6B1MxN?MPPpgx)G<KrVSd3wTRba_<aP6QFn%}n*$KHNYTUJ*M`1gs=Ej-43Q96?f5Sx3!AxRx&B5xk0kPo<uffMAIaRCKH3)6_iEi{UBR{WlnYt2?u_Q^^pJkA=t7fhF5kQDPkh6{4AF;6>B0zy_C3ZEA0$)<??a|mU9q!TBYdCi>PX*FmoKO{L>wUS-1SNH34hbOg0}M7own$vF@4lsf+u#gnaB3gB1bsJV!VaUp|Fefl+tTI=U<-ZA6uOafHaK>3n%@sl7{@B1?SVkwmFU21X116ce07hfI2^%i?d0n4m~I8swRmP7v2t2=?d+H2VXISh7z>r0YRN8bCJ9=Si79;B^|EOlOUoF^SG)=QBT17WRuDgIX)qm7|SdR|MbLo<e`rc+xc-{cQ?hi#YF}&(ZWuAlkC7SC!!C+IXd<lkG!MAqxVS*5@dW-D{F}~F(lIRM#f)xVev@`TT>sBa(FhzU=evFV+65fxVS_s4h-Q0(&S6fm8D;Jn3LiwyGod59jD9NDPK8?&=CF<d3SFCMIwWGS<$FUn(({Erl!t~P&7~AJe2mRg&ejh3R5bU>u&7G__z!aS7qw#RvMvts_R4FtpKK^iv&ulq*$QoMybH_i2_Z9H;wWoC+w2SAmAK6W0>Fuj1nN-o3kqO49z}b_ghHeKYXWN6bj_|8fJ)tl)1eWUjonK3-!6_2itW%9)*Z-j_s(QAt61o%0_F&W`MQ^9+v<XL;C&@8v+r+=-h2YiBW5@zNX(SAo-6D3dIY$=O`#8uWS<Zn;=XKB^`!)aYV^ddeQ`X!vjX)XHfj>rknrL4^r({h~i(t*a7|m7zQsYk?`Hwb_SBK5~yMB8nYktIirz+%BKXw8v|y>F*9JC%A4p=+i}zJ=Br_ruXOg%RMtFu&!^wr*XrU;;IDC+KxHmLGEDpM0=4ecE{hIII_MQ_5ZcKb`CQft$6lq)WaU$bEiUE|qB8&s#0s;mthY6Bf`EvKakaKnDGjQ^RC-6tiP*fGm^3#0@^4A0je*9-f2{uJ2qS>4cV}5_TiHV^Bu7n?5iy9wrR*w3F%a%aPkL0FB0APpY>e-&7ol#70c~-sJ+O6c$n}6y(&$~e|3`K~T_hI);d7$%7H<d_pLx2snJ;R@Qoyaa)m0QwShXOK4NItpi3NY5Y>+*AyRHF^B0QbuRn|W==?nV6(u;@BFR?4wX9HWXE1Oe_)F90#;Xug$<)m&DxOv1BLBWrLyw({qVGOYKUzfS{v@`lzF0M?sV1LCzD4ao_Z1ueu@j*kIs%<0|hY(T4&|9T!9?mJL)@c{)s=NA79DIlzdaJAgB9fx4snhF8Ca3wY09M5(p*c?zf#bVU%y1&F^1{!skf?{Rq5)J~+8xTxC%*nLe>nllB47Z2HnO0vq`1W9U8sICPnAV@4=QJ~X9TP|qpIb{cf>3|a2|kABFOCml5q1A(|AC~Ad3jqh&maJrG^<%YTFgj)+z!k3YO8IBJ1zC2P?~X>T@PV$1wfQTs=_<oIpm49%>&bt2Z{0>v7PQko|TfT0Ij4sB=>vq1!SVT-;EW4RWuTk|ren<Y<(8KnronHYK`&?htvV#P*w-KAos;gY&&A@8J8EspfC{{-seG3~6?f*_U;pBJ+twcu{SYofZ^l<rQl19-U^s<5-{>a)YY^@l~?FYT*TO$7_eh>M|iHp?*(?-71)(+^oaT#v%7?S4H%2vsO5Vb;J-%r&k;mxA_yaM6HHhaaibB2Z5JtR51dbqTP5Riv7Nbn%&4*h}wYvI3Xk*^}I>|pAf$BDWQJkwyj35LDg{&ev%V`(wUrMaV>)P=UWw-l35+UMhFU?6~SaMCT+O_H^R{R*J@q`-M1DGY>y11<GXNYjJQLI(*?EqN-I0S;%`8hQ>YZ?o>p{g920$H+pbO<zt7P93oT>g;pE0r-ME!kWmk)F_S<h}?xX$ugK|op@>Uevj2IWANLN5cnb;*O??!G0Ltgm3#C>C~(%4*<dy<g7=!E?}yQ0Wn08<DF=&$*ez%da7IKpVuvqjG1#y1sT^CiL)i=*o(Wg#SvrT(-mEZiUwOlLh$_egJceF~_xRrwV-E9&3FWjoAxq~UG@&HFA%#}F4dR#eP&iIJPM9I0?uw}MbwpR=U=56M~O1f8Lbu*N&G4KOY%irYG;coMS+MEsiKbIuYP<8gnJr+mMMb|EMq>?38g$!o;IJE7QZH3w;)Tjt^LO4g4SCBiFF7FN+gIXe>Z!{@zTR_6dHV}7_y*oZZ;l{2bir(=aCa|8&Zs1UW5j;ur)E!PZ8u}XKXB{~NNcMj%&P3hkpSfM^%>$DUbJIcD(_K)VgOgf0EF^C7fT~$vCy<}@LZvpj{-eit*761UQc9c+nQEjJ7;1D)feE6idZX<oiG_q+IHL&O#cnwmu4%oil47iA2JH+FIYGQ4)a;#uvATnvS8ii?v-cg&w_&2B76BKCb6`Y+~olW4`N$zA8`QzbR&=tbv3V;DiR}%}WXMIM9c#o$SNi`|?(nwdwVfR^q&PW2DN2$5x5jhjVdlBNIp+DmyCn)VG<RcbxYZ1Q}kx~LHXkhhhtXfs&lhZ{i6z0BgJP$|TxTJ!!Wr#Kkwxn>0R!76G^u}5Zp^Y6&7MJ|;Y3i>`A#s4Bg`E#qfX#@bPLJF}VO~?DsE?(ugw;z7`!s7Q0QzAEAhN(4-w7<30zma<O}%vkMZ=IPFgm*6mYCZMXXcWU!R&a~SIpttGP5iz4y63afoTUU{5WVVk%EO@Ho2HhV}<}AGf;E|qpvbpV4}hoIlZ+l6A~i{!8Rubh!I~dQaP5w<-+=?@cG9QdUXTN_?avIWJ4l>u!4Nyvr}!Pez4gU>qK?SC=u44VpJ<+Rf80J13#b5_GW`xiB*A09&@|?XTgz0tQ)<|e$M)KkR;;1TmaJNI5)=A#9~hbDg4ncw~7~X1J_U<hzPTPY_37NC!#N&PfqYV-1ivtYZ1UsC{|eGzBU@k9TQO4ow9OAFshzn+qzLwmJ^JiTjMB+Tg<2NU6#p51CY6y4GyAOO>w<WXE;8#mjbyT!N*TYi6p?}!s3<_pUsTYno6gQ!encUhPpgpPSjPwlipfy!P;Cdmj5M+c3VqC8@wp^PZRkrn9=vF7}^&V$sG*dnzDC^MSc;wXE~4dm18>JL?wR#tJ|E<s`m{JRC@+DDw>480C&&;q3N@2x__c!h~FS5Ylj0uxtnm|nkRN6pSW7=S(&Q<5&)r}#3@&*Q2jxgPV9)LqTrp#(;mo-5^)nPKrLr!21sfzWn%ip4*a(TclLjE-oZW5cdh-|=mSi0eof%6(6==rH0Dshp)8#+W(k7S-O8uP)_U75LfucV^{~1JJ(!`p2jsF=JVz3)GgF%40=URdM7F0<Gl7?SSEmmsi9`8x0?S~I&$;HH*Qq$EdQtXro%oPb7A@!6h$U-UoD`Lu$sVyea6WT&#7)SUau|hEH7=>nFMWa6QQAG0vvgF`!DaHx=WX!F9ApBQ%X&yINgwO&$+nptM}j%!p5;m^ju^&2J_M2qmfeKqUTX{ZenjQ1>tm}s0HY4Ruz|*|sGV>7X9wRkx$Z&|{WF!bPd^kP*GJ7Fx6(%rCB?X(ANw|pLUV!hJcQO;R=1cxm-o)R_nAO3B3eHHJbVL;ztLdyzd1lvf4jljAWiL7H?y0T$~H|{xAnZ4<OW@i@GeAl>P|KLxOpJS(UwqIv+$*%b`DVchQQU87@vi721A0h4n>(6K#b$J4H|s9A#PbvJxqTL#`DgWH*iPD%4&Z5Y4}q2zCio&jTNkL?(Y}SH^j39nCP{<#JS7H!z2NCOxof00QRZu3L5UZ1!a)E*c2b9A&lh!>vD(e^I?f>z0uzo>&>x=DiCOj6I7-zLN}gdX^OS%iE~($)6xU@UGk>*Wx>j@Gk<`Kvk9=&Z#{0-2HpDMx~JaS>9z6y@8idng2EE&^)j(|QXgwHb7t1E7p8AHh|QSYtMlky%)X6khik2Dndy8vvNnZ9wu||f6li>vaIQ}Bu`aXhh-wdV(;>I!6(igmr<{(rfCr1AS#7uQb_pzk)Gw3=-F~|q8<sj+sHK#XC#a^64DB{C$BPJsw(_+=h{*-$W$l<2IIjyqyyjy3YL4VrgIq`8=-hf;@DqN|ew=hY7yVU?CqOX3Ld$DmTa#MS#LO9m0L3Q<g?b%Ut19-+h13UF2~K}kY<pd=v6^bZfMt-*o;J%UA<dnFZAKz9!NFuBhmH%DW0l^~7gaDQ*q?^UNTH9X!h&4l3fy_ziZ=Qj*OEf*tRS=%+%gP++m~i1)5P^})J^QWmm)Bm$V!E!W7S((+<#^h_T$xA*~ZXV8S7CKtSG{a7ZA2aP#6YeBCdlo!DV@p6;IhamWhr$+bTA#!F&90m&1oVHmPvrftq1O_e)pu!HjQ}yq04+I%yPialeadroiORn_?03tW&Ddv{>asxI_J*k;wN)(tHD8Lo8~lwWWwyL{&Z{HAH$xfN$BV6{i|!ST7(Yy%@oqNXdQt>-H8;Gi=gpmd#X6c8Vf=s+QB@5&MVAIXcS?JkcqOL!xDNp3_ueQ}23+I4iGgLPU@za5z+50Un}I>`676>Zm5h5+q7qoy#NKlNJb)x+GoSzJ>gdmmXqwLI?2e5qB$qbQeZ}hLfw;DYT+@YfbXt*9H7qF7cl`Kv+Osj|n@np12q#fDkArtnvust)zflknENtFt4S_p>S<EyDym*ocPMHZGa@@pDL2`zldpnqgp1aKTY7B^9`OsPJlA_$Q1jaCL#=hC93}mM*PF;P}O*U7fziNSi6GBPzPM^`5E=#rp^=MCLMN`WFNVOs0f%;g$=1)d*$XhicgWo5Xc?vay6=CcPg01o?1?1obcnr!g?KTBMx+cit9{?wy~27oVHsWfaKb3VolC#mE_9eD#+VN+7$M93+qZrZL8>2)C~Em+#v-Fa}(w6UBHV*jX1Zwce(EbbT=16P;0Dh=cnYe3!5xbY;iUzXl{A}T>=Obn*=VyT2C~>2tNfIgVubuGLkL#YIw7K`sZDe$;^1bYtHB`>tI9`b9Z9d8P;f;IGOvKOFE{Pd|WU6LVnEeqsmK>$){6^-}0w&2m{FOGNq(zRUCBnhFg(md8&q3@HCij95kI+2a7Wbai-bmH%FR4>(Tow(In^3tXwB*c1)Hf5<(Uvszl*Y$Z|H=De_B7^D}D@YI$wn<IBVn9+ptdkiCk+J&Y*|B^V5p%3TTZ!cp5j^Z=h2@eSEGTPOj22a`oCv2s+en|(W}5S(1yj;tAR&5o!qZPnWcvmw#uAt65QN17v{jboXfDu!bi+RAM%xus1W>cEY#@yln9k7OIhfFrPUiQeUAS|jOncZZXg-QnDp)3enlU1A<faF0v|jK7#Vv;dg*4{aq{Nz1-1*>&s103&UzOb>9;LEYK8m`G!e3S{U9@QiT@C1c9d%tufS<JL2OX9x}N>L+Nm4>+EDwWW(9P-RY3ASj|jf9ihI-a91yr-v?ZGM(dEZ8D5LsSBQr40Y89T9!*xJG#%np+Z#XeVCM-@iM4~W(GTXSy5HlDR&e20weg}fB6JN8po89UH*_}i^f<%YB`{dWCuIuAxpDckA2Ys%n-oG7c{G^Y%(3gkLFd8IVE5a$L&~3fWbW<P?0mTs1ccoNe$NjV*&R71<3$IY49%RIgs_l#^{QT?(C9a*Xi_C(V!Z%yEI+_GtL@<i2q1L3sM4)eq(~?0(YCR#dKeaZR155?P+62DF>02P`Rrp?5*%5IdPN;#3nNEcBGQ7U+h}Lt>Og!S8-&S*&elL;`-Ocl!6IH!>*iCapg49`v5VB;<LCgn@dsG{LV}q9YChQZau(8!rtL^hl19Yw=YbYbHe?W(+AoOH(BB*69L{p0{AM}<iJ35J`D#v!Vs}`a2P9^jwWNAU<R3IK!Rgh28D(}!iWzewu{deGUOX6h^=l-^HX4p2eUhjv9iE8L!HE@k<shWc<AuIF-b>)PJD`7p)ffJ55QO<=*GAHAdZg1??F=ngAeZS8i~*ju~J;YYV<SQXMDoYaIeDvGir1ESw<|imMfx^plixzwI=zoOV$O%tm9#eZmfNqysY>O57|_$VKge|S^?@>+*Fe?c5>Hg2!Vojbzu{oXFI#Ez7QS}8|(`!XskqSjif%$i&aC!#Isv|i$y%8l4Lz0YkkO{7F&f{&mcPqIw`et(%E%}>j(!YsXmi!Q!p*(xD2?NFT;Re@4^n&jp>|C9ckgolzY}fP?x!P@njvgZ*!3gTAG9N(iMcDF;n0?wjfJIUD?c@`wb6udd3|7affogcWp?aX6vgy@Qeb@d$i76mO4kN1MlNpcKu|rKWva1;R>+57<c>72B}96P<U&Mn^=Qrg~z@%Sel>{qwPpd%7B1W$Fmf5lCFtrv;S4k=;gEHLJadzLeLmM+G|$Yt<$0C#cr&>m8%t$uq{UsK3<4+L&nh#oW@23X_kjC9OTq1r$lD(FgGs`k4>eEl?k)NyL*ND$QmHTJp9D)1qZVjY2{fEvX*P`)GIEy^!G61!M$Ir#b$`a`tDCobM7^W5=R-8%$L7ehFy{xZ;{P)`UUcufFvSBMef_t8^8n<@UZm%E?3yWwp2z$1P->X!xa_Y!ZO<!9Qr&saRjN{^6T;xUgs$l4{RkZv?Vac-+n#K1&IAKA;kunavUO|@~#lnhfb1XwN3E>y@f}1zQT+&N_Fv5^2r6efzJwEKsqaFl86<p^kNF5#f%8#zCy{6mvdbnro+*&fn_*yS%?d>SssN6I>f(kd&oXNH<k#~pR;<fRb^$UdfI<%ME+_&!z4NPAs|mXBbR+jomOgs(||VH=`qyJsW&Gzd22cSOk3&(7E&jz?iUXM*u=s0<^HS6LL~AiXai@sNt(CDqdDRC$FPPIHCBMyT~UvRlZIrLqlp#a8~{*@Z%37}BAF{uvaD@(B3jcwmCGJgDBNlhDZr@?sF%1|?y)ioG4w6HCe6Qd+A<bjN^uB})B>(NE`wq`QAV2);QCo3<19tZ;<%jrp2SZ#$`v?3E)J<V<lJTgVdl?{72WmqKQ;P=J=MuK8ATcndy1mi-~Vs9i*Fb@kYL7}v=`;il7L@XH;QKi5aul|Y>EHnF3zp}M<dMGYEJS8mjF(<N^Yah3wZ(%wQA|094M5Bm1+MFGpg!g2|BGo$|D3RFCTUyyx7$*+m0m15^c6YhOLVj@^+B*OjO%xx|zS)<zKd3+J84w)on>ET1IPEonV44apgACnAR~{wxO5-t~Mi)yuLxJpu*@LXvodj6$D1(KDnb<8I!-^;>oRDIyAl6T&wqJ3le@&EB4Mp+t+WVTgV}FM$c*12$|+;CM)Bl0BJ-r!N0pf3$}?0=)Ww#m#?Q;lG1)+V~vWVkm*i@jl*#Le|8CeBcue_3f|^vT%N=Jh<71ME96q5H?3@_N_kO)ZuA|HM*<!r1tW^E#SpN37Uc@kpRnVuQ=*|z*S={uuY3?VCIMj-k*ti(Ozo<=;^TK~?WN0Up8@nDZ1!X;F4UO<%D@n~-mCIt!@7f}lAzNGppX_crzux7cTIR-zO94ofDQTZOjlbmMw%^sd(v04GILBKZQj>NT2N<TEYmP)q=;E!1+7A#Jp!Nz=nSeOmKtOsdfX2p1Cz@am(5G3x1w{^3EFTZn_^4m<8XNJ2H?Nb!HfY}(>1vB6tGA$midiYamAg+r&xKbeG^}XKYb8Qp9xZBW~r082SLEj)#)j}92)!kaeo+=h@lnc4G?xT=nR1q5%`|M__f57R73ts#|%XVYTlB)6m*ohYmiXpZ+p*$L10aA{==rAH4W&Mj})%mp&PemwA4iQGkBw$7m}b>v^sgxlSQ(e?)lZm$t%F=QG=i&*{{I&W}h+ipbM<BGPU|tLvGuvozZhF08_CKNJNu>)?ZI5&y{In29{vq9Q1}_wj8Xb<~yJYjo=3}P>xE&lX893ab~EIqW&SQPNrB~n&ggNsqAOui+r`!-Q+1Xx2*d>#x%{gVGoEQ_*kY!o_0C?qGVIjfvFh?=ij?^?xEpljq669rWX^VyatmW8D%^?=;r8(JoFv>akVdLf>u%<R+HiDarN==_MV8CMLubaZ-C6M6dq68<4mtE4Z{#J{|P}Z*bD&0j-dNcd{Pbfcui**@28YNJWU0LAeTK?cwc2|^$tN${sG#4aTpMb!|1yr<a{Yr5}Z!5$3^;=&%+dL<5HP#@i$0N@iO*!0S;qZI2nmMt!x62ryfC14gVL!Ii5|hCRpLXQxl3>zwEICbf&I-#3bA??;~G=#kzD6oGU#EuOxTfasb)>c%65m9z-m|$6e&oBIEw9*WsdA5p03|Oc?_ioni7XtjSA$0J|6uzuUCC&jsGwVc~vC&|ligA{sd^@@AL_?KkhHBKL40_-sCJyVjxeCV2b_)u5ONZ39gd2ltz`u~k^0#GN)e#Im1$qvRg-MOw2FszQQei#Du4FAKqmbs`$fB$iQC=PReoCa|TiPI5YrO*e`KQaPqrcE-Xj7|&})9mnIa8*fB&Hu+7fPakFaG3yy&GdHbWW;7I8HAe3|GvZjAN^d|L@ClV9BDl?ISB}w^WYckYc{4Pz*|dWUnlVgQh}7Mv8j+)wcf9k84y8idRG?6_X=ywU5i|G@6Glz44CFw!f1WljbqQOO#AneSdQ^F!&l9%98^oun1Q6;aEGD*3L~Pu_c_P)Y&As*}?90>Qwz8C3hr+kj^hVo>TEO0v4fPMjxbe~`42a{4q?x$?3R>L9#~@WqxMBXGcM0F(%23WfK#gd;bKvzW8P6D8c=!bMC0^n5FGrG{KP>MyWl*dtk4O3!p8U&l4vu^Trv^SqHi2`zQlw?UG%(W{ZeagzBR`l|&M%!dke8fs?T|IDrYiypNEgekNq&!4cU6@xM|;8&6VwJXXI>6!-eVCz)YFDTayS<4!RsLkU<3;F7b5_OO0HKWina`KIs%sXYUpS`Z=>S4FNGsf_0TEG@dsc~d&Nf4xpHx^vlEaRUtdH394$F10N$dvH?kC>Tf>)JE$~aS7QRlK4zLMdjRWE?g^YG#D{_LM_iZpb*frn7RT!n`7EHf@6VM(%EIZ8S93<(kHA9R!Iaa)&bR#fU>Z^N1lY3ix3PzMRi>JJ&i3cQ0EV88dbs=!OQim+gdhR}FV5~`10P~t~(;_)8I-U?V8Q2(nBL(^+qr~|;(a&A~sdYXGFgsKw=HnFhJ1#mV8rd{UGMDo^v3mfd+6IrM8NCZ~kS3zO<zKGBcPg7kD02i&FpX~Cw;q>FgaPwKeQVI!%#U__dg&UXH;aizyNm&ba0AR!3R#C-SWP3n+p|hupRAK*eo3$?dDCHtBFFU(8y5t%Xv%JlJrm=pV4#v3&za~ZyV5Ff$ek_3jw(?O9#(%^$ckEUR0#NZfcMnp&GaPTKHdcWBx3&^YBX{Kdtfrc4R=-Efn`=SE91iu+ro#+mAf{)nYn2h&R>s8p+JHm>Npwa@ngg@75D!p<ygR1`zhz+RC{QtsiD5ybO)i-9lOix93L{P#}63x?TMHEfCF&L0*RBm{7u<a6ZW0nPs#iWPSYYTVgo+WRIWF!QC{kbckBTdPkdWjQe#LqU?svcEZ@hCw!s;G$6GebGZm}@inQ&+bjl#AuzVRpJABskYPV0F?~PP0s&UMBVBkGAhyC4Y4)6Ryk3ACULO7JtYAGJ180VwQ<ed`Ou*_eH>3s)?Y!G*nnjg~`J?y{nsQ-?^n>=a=Qs<G{lpNiAg?vw9NG{a`L6|}|K8^}n{|(f}=wkQPL}*0qbEN`7O#VW(eK8brO3~E7G7U;yw}o&;e=1TX<ln7=xQ{Xz9t4pTo1AvuAGKE{#<h%arn`R`cD-^qlL?L}d7@Uqxb@0zQ0>fvcxp;R%rV-Xlib%|5ruHJ01~DW1|=7v;ZIZYc1jn~Wl_$E+?oTF6lr5%-Ae6RUSm!VbSMw7W^uxvX?I{1W@%wv0qp(0_Yi_+5L$6OX}h<uF+`}`FwW!DU+|qK5k@Lc{;nqVw*zDZ#la<i@7n-4FfJ+{6Wfs(l;8xz$3LBZ(FpnTo`6ee7NkPADn@KImby+?nL3*7(8G*61bJq1A?9I;0mzh%d*Wk@E|UH25GeI}bF9-eY_9H!DkM{=27riQ4#c_2X=Vn7Oa?$YfYYpMtt!o3!<C(0EA!ipbMHF*BJ#<I2?dh&oX1&-eR8MIHWu@M&)cGKeclCF0ujr->7V%#1;0;nJT*5eR4Po;kh;o$nR>wb+3Kz-^VQrplFxjSdK$kcPu2P*+d?c<N}PKcNRC76hlCa%8Dhm5k^Y-Gwmij6TNS4vOm@CgW!N<V!bH};KW!D83+Fsk8rBwP+qqcIZq}0#v0!Rur^N*~4UX)ERQLg`Kc@AUxEE5oLO4oLpkJq58@=x7K#w+K4tABjhrkLVKUpJ>>u#{mEgf;x2N4cuspYpfj}H#L4-rn9en$?(w@wNTz8nq$&T8iJ#?NkVv6G~;{FNnOg`a?%$D{P>4HAZ@`~I#<{t@+myctrD+wrK~K`H}-1iO?fYi>Ra|CuyaUdB$Lln{t0hl%o$!=$5wD7g$F!+oH5E*?2Ty+O7}kZJc2*1xu5TAcZxpvR?<i`OAP2eroq^%?<bmFED7Uc(r@VEBzE4SU7Od*?4}q3kkaR1~E@qfT49@P2)i#8GA~nzrG;I+VILQ`|-h3zAht_rslkcMW^eq)e`(5|15M$MQzyeki~{kNzD--uL2SJ0pma;?Y_!9Hu`C;E$jdcVA}l%4sxl`OGr9NnAnhExiou9LUDk=uQ>}x<>7xx1VfcYxfak;wO!qBvY4i|8~7C-_h^&09j|TkV1YBtDm}eer`kzR)k0Y-oMvL;x@SWMhMy+hEtN3LJ9+@2?il~Ukc1<*(yjSivsz?NvOG`l4I;wK45JxIOQrvx@V;>U=(pft(&Rf5FP48pPJ92<$h`h^tK%IKFT73GSO1G4!^y${3X^*Jd|)6&cnA3xJ{ksGO{CFSK_|&iXk3mBampWSH@JOpp>w7?t=~7r=Z;A?GYNgC?g0HU=EU%31Iq0&d1&E@SeO*TlMkcA;aV82FGvxUxu-Vl?LpO#W_%UskD5$d2%4Z$$@bCXlz?Ind9PPtY_H~N6%D>m=f>RMLY=LyR)>!cERrNd&CU3+I-}dN>C8sqNPiLe$yEl{vKFMgf387M_T)A6nY1dS^Z)qKlsTr&fao%R`}67pvX`wYQ}TMlwBxDy5D74oQv>#1MF7(@x;;W!|k@q#4fLOS`jRG{0US&iLxJ~A)?ZFprGKb$gMJFMk5}8eo!+x*qv#^0!+Lg2R_ZmYh7>YwfD$CmU$w~V0Nli(H6SNbl7R>!B3@84XqsAnrJ5Ls0^lZ8jyI<&CMoMg+YqRC;c~|K^PgC9^eFh#tkhSbdMZjRvU6I5{Pebl(@Z>a2?aDpHZh>9ZSmzV@|{fBFHPp5G6PRH~}boSf9bEuL^AQ1HrQ@$hiD%2&)EIkcN=;L~j*Qtr69k1*DB2JXGtzpoktYiIR@RrcgzTZqN!rQkJZAZa$}34)r@BOzqr@Tc5Y=MPsAQ)a{cL6^1UD(h-Ow;0Ghx;2n3KA_9?6M-{8`sqxu^%K+$!2i7P@yPp82^L`&@1ftKMG3Tj}q<%+v`gU!&@1OKSySK6Cg0QpC77l`}hN}BI6+85$64(+XA-JqiowAbG?I1tS4@Hhd>5{5s2uIs4IiUFW0x97Jk0E-mpmV^Qs0|yZJea~u<O%X^=vf#ycBfL|pA}}JEF~^pAWJ?81hajCoOwIVShC8%vlB!Lx2N4Z|0t<?FgM*)kD(VW7e`?f4~Bs4n;vC@VO=o)_+bO6$YHobtTcLSlx(THIhhPQq<%6N+Kmk|gtgs<k`7TpT%4;21??l?7O6II<J#yT^)@DS1E7v(mlJx48W_0@&C~Ss!fa(J`huv?7pZX_C@(!MnSP)u^N!yJ#tT%vVMR8$5qjg|Yef+0=T$7&!{$9^Vj4X5st%Sy?$4ZO`tx5Hl@;x*5x6X5uNjprHu@8*e#)s1EUPNtBQxP-1Her7;NdXC?Mr7fBVK5sfuICe(vJc^wvfWlAE$O840vjVUslFuZ%zp!Po|THh@<EOCqY;nO~wsWZr?VJFISDDuk{=-Hn(p8?=@hRz(^_+6K#kHQXDqpVq>B?Z=4Zr5I?o_`QLDs6l@^GgriY&z2ne^mG1<xmKLDWYv7heJs~h7kI@FwFmTeIu@X9{w~rppZ2ik-emd?v9F+Vl{_zOLfQepG%AG9>1Mo~Pqh%ti>URbwOfUJSdrjuz4n3PzJ|m1FiiV(D7<ovo{%2&ob|h!R%x1&(tKF+JtZ9H-6;85b!-`gE?1#r^9E%V-jjJw?9@8|pk5Ap2rSk6vSxsYCh$zy`xlozi>9R80AiYg#GjK(nw=$u<DdG9i5&wtf_H-VpN{esV?J_9%PxypXy4WzKQ5GxK46EA;@k!VvL))6Vo+LuFrk22OLAocCvzp`he2luPU4w}n%KW+s6KdO~CwkH30|WIpsiAGWFlt14NJxc`pj)t7-WW{dit_U>$}7s0$5Fd?v&uU%)_}E&4D^@-wo>yQO|r;+Wtz?YiX5WdN<-lJ(M4Iw>+2hZpo2&KRN`>GZ=`?JT&)X>Igm72;4dn6U;xuOPL#r7)I9bsjnF9rxNW0e(O9yekLl3-PGuT!YCR-g=nNtZGb;PJ=K)*MP7|>;{Q&u|22RpA+z~uHP<`p-e}M0HV>Z9H5DWq#?l8y6@B~+HjgWTZ7P!_Do%k(>pAjOka(*T7nOLUDT`u8y0e<Xq*`iAgvSV1RithVor+mXMmHQPPR6-f9IGU?aKuIF`jTUO)cN7o-AaIpDnR0dMz>biR3^Ohvd}HoU53161MS-g-)O3SUKsn72p%^_@3Ovf!#*l}%7G1%u3h5j*>o1iSG+L{9kYtCxHk9&-m_1CDyK#~hv5tk9hvk=97m`p6l;6KVQGC2ROh?&KPPV0<iq0yeH+>S*f%1usQ=8+;uD~iGY_xHv3c|g$NogPWs@UyDUNpH50M}!$InI0H=P)Km#_NZ%b6j|4J7VX-q}9_dx|?Y!b%<sJ#<aHyo_6je%$<^tQU7#=9c_w8hveTg@i1Z<;AO27*&e(%2r{kg9J&@iEvJpP9dSQEv8C9AxB<X?JYm0>GuSdJU&4Jx-{~%3cni2%u~84*YJ55PE`miuundf`ed}&AospTEu571)(1;W|EjQDbzTL6<UeR0xgo2k%LGht&434(aLQD^3FEEc93}B?ru_MbO%MMeNn>(u2#0bS%_wP$zQHbOn-2X3S*lwu|@Wk7hj`MmqKaR;6S5ug7crp*foE{BK@q+#AuO&*~p};IIqmMkyPM27pGnHtt>6<-k8ak=?rnImY(8fmxSxVzSli{UMmPLNiaK?ffGnKHXYH!*gG2o*OQ%nv`Wd|E|V-9UBCN$mxcsODRm^*{>myK{y&QDlR7~m^?&ABm)%Mq0&C;1i5QwWKi2|*Y+H1YOlXgShwc8t|tZ&~LQ<0#mJ4@%he_y$f|AfqPIWwNfvQCLh3N+e$CAvL1@FExRM=gK6}QKKTG1?dSlCIXA6bi|zW#(&PM+SgGcCHYSQg<LvSb0#18Zk60h5MRCnDa$``{n3oJd^PHuf@g4H9YIbRG$HF80wOp}fD9QqFtQ%kz^^z43WPws`xQ4HW}+us@b6SsEqJ2rW+0=?qQtPh@=cp%u?`y*{xEP^Q*mEs!T)IG3^w2UJr4zK;4Gc_=}?9Y{7p%T1gp9>L7BlJAT&J|=@gR;{S6y8#vniI3t}<>ElhE}A&vIy^Gd1;>nAjtDN-)(@FQs3E9%hnA=I-1svJFYo&o;>)TSaVW@V>uI`%@+Oay^>7Sm9u>w#rQanZ+;Xge)}op_P-s=@}>*vYP~O67r}ZhKeY6t&o%RMCwy4Cic@Au=Z*%qjho$gd?L8`6PGOt^V+;w~<Q>PeO)%z{(*Ri;J^T8lFsz5q=tRhc45`HetoZG_ZTrDVzLJhimg-x|}2@`qW$J||siRqnx<e(P5nA?|XJj1rrHf0{4(Xi~PX$~gmetA;j{Q4N!(<@n)djtWQ=OLJyclWSA0>O&&b#cmdNXR%w*<Ur(aJPYs1`p5-;h}SR*-vf3S71;5tb7^EFcM4Z4O2tOlR%yk)#SO|9;zEoMd$oF^Pi+oy&-#RD1{_^9#=m!sBD%$G5xGi*?4;8#=1KfV_BX1=Az(7$c!-tUBty^Ff+BzBq2dv$GNqZ1oW=B!{8-kq6P~M}<Oz;-=^6^vD`5;Ykr3~k%<W5bFB<|Xk$w~pZQ?+2)oErwh%#cvJwQ9Eb%6()SGC5fR4^92{?rtX)E(HD25*p#MW4DroX8|v=_gy#e1L2Q9$=?-O|Xy;)2kNZ0oYNAeH0S<QX?m~J6;g+ptf7oNG^(5a&!1!VNJq~+I#$&k_)Z~<oKg&5D+OKoW~?IuG)fkVrvHUr47PAw99<_>{(dmw+_rpoj8N>Z=R})CWEm*d7GBmkA`1=+JrI`Fp9IWi>Q543lhjLy#)EEyrj*4B}iTX{!^7SmZ-3W=xfB_R048Np65`cC5Qs4MXxG@j5>4smagA4i*x8#e%az1ACWs}de{8IDDg<qX(H0d3VjoWU)dKw>%p*$%jn9P$2Xlc^QUR40B*|kOPyu8Vo1<tP}xJ>%wTs*s8)g%8@A?7+Tp@(figm_n1sQaNIxrziz7RgomAP^<XIAtVr<6WWMkhSuB?*v5@AC=XMXLwM?h_XC80vY*cj7E57qBp-nv=X`V)%(o;ZPEYe~tZksdlmD!{O+hDsdXZ)_+~1`~PDV2?Ap;9b;dFgbqDQ!P+%3Y6BhZ<N0C5#ELcLZt&`q{cHEXK;*We;qzE`$@2X=*@2)=crOC%N#N>{|!TTVDG!){DIS|H#gO(8akH^+5>QW>_5l|#F*AJMtDh#T;jNuD~PH9l3v2>CRH7ZPut5L8`gWX!ud>lwX}jKdvzhx#2DO)n07>$U<f*FhC3#;%KF&?NN3a!T|FHuo?3AsG1HN@@8A`(SWt*%u*Or@fKc#mS*abIG(|4yo&};SL5Yy)ngcd4*g}A$*%BXRmnb&+R|J$y@j%f*^{LE(Nqt!B5M3D*tgkUKH|+CM#WGkl?nwoGAF^;S40~X2-~y6y<xYrUp=Sytqph&pTIn%O+ZD#Zg$W4JDcYFgN(7Mz1&A;7f7Lo7#U#j-t>v$38^|YcjIFY^a!K^}ZJ9C>Y%Kzz(C^_Krd%4k<97$?l3i`5DDDELsel#$_q8l~xY<`AGY5n#G-zFJux=wh+?wdDm_Rsc)|Fb8{e5f^7Bgt2L9fkB0ey(?McHhsNuni@HW|9-T-%NDQncK<0l(u4ADOQwrHUwQBe(*0!<aMDRJ%b_UhQAcs=B14DfL;@U`pIUk~o$(eQwSysCi=+G7mAcC^}DJ21dGJ0woo;$>vaHX!1lq3Eoi{ReiLmC54T}qdqcg9NyU&eZ~TIV^nSfNQ$5oXsa#$D=s3brt=>fDg`1KhVayvkxcws|A}P}CpNA%ofj`|JU6VA)&*p)Tn$ytoWLla42vM}NEgX~HKha*9$FP8LYZKki9~dx<DqJ$$u+hj{iP?aCh-`@0)v^EYVSc?<6Nqu>c6i|D`8s@fcLK!cmv5j?A1)INU9dI{bOYwKUKh}{EeM$#uu0z7$HaRM7zee$Q7Zje;x#nRU|o+GK-wSMGgBC9BV?5!;4i0tZClx!gT;KG?b5mK#X&`!wH3nrJ>Z{g9KBL7MeD-rrEN=DFCH`RApbQ8d%D%U2HDt)1UoUQd0E0$LKQD5bCz2gEf)qO_R1^B$?#<#tWC}3EW9hF`N-T=cYQ=J<*f3-zT`P=3<3Y(9r{b8aCX2L!$DHZ){Nc08)-RlCo2w@NtL^2|8@Fn~6&3T2~q1<CGcDBJ;A5%9^)#03n|?x`=uPhuEBYURKA7A@X)0$&qke!nrNX_Ka?h;n{>>r`$bQu%lrt?wlK);_LNy!9FS70$Hx{WI%`K6|d4j@Eqkfn#MxtY+Z+KqGh)<3~?B!l~j%4prRh2I~W$FBh|^|iNycI3{cRN`*kDlC5mZ|Q>CWRtGPb=I!6hZ!$c4Uudu8D&zG5yIz}lsU6pNA1m6=HqHI{N6Gzkk%x&)s+3}RmB+*WG2pw``CZWoN^DL%cMy$IK5RsCE+nhp3BN&9<UejX<))UTNbN<}1jUKtbLzjoK%NcFqVOSUt@>zd}U-7`<1WCy1Z#jC3eQQuxn#{lCQ}>HMsi5b(!+_^4m2=(x_Uc)U_NM8ar9(O_KZ924Q&|+HAvjh>p7|MjjyH8U+w6g<o!6)Fz4Ux$J_N3Hxdh)i(+F9i!K_OMmq(SA54)F^>iCDZ5@u@t=~teWHzQNcdK^33Yg{6P1v>0Zo?#pZ!~S=*wQXHh9o-)Vi3TY^!tWlTpK<u9$p0u@$k13{-lWIKL7-=>Mr;&l04>0@9J>fB&~7l<?V#3^)$j)z0%#YI3(#}JCL%tc`3PX5kcAGA8XEXG<CVtmY;5YV9B^%OiSbsaTZ)h?Vi2;g#~Lq>FC2oxz|C=i5=HC6ZPC>YQN67&YN})F;u4Gamyw5?Sk<9H=s(bk65XN&h7p)4M*d;bATBqi@_q-oMAX;Nyr;;hq($>2Em1WOOiu$1p$ZFyCnQMbYxXOnWLs$Zar&D=g~C5AttjJW9K@D;*NiwoLyXa98tEh>V)9P@n@K0NA3f${8UbL7264?+Nlm;|P=hSSN=u4i*P0DN3VkClqSdQ`jw*S?YmNgp0$6b45<_A_Hu5x$a~4TxFWoR#d`3H>ddp3290^4${A$i`N(2HAj!TNf%hBy1SVuVfl09<+KOY7qoI7F374xbh>@dfC-CfV-Wb(__+xTFI2;0$|4ta55Js~$Z90%Y~tKJk+R&>&LWa^s`6Pg`(Kv|cw52Te9(Kl$+%BnV|fr4)}i(t+gL-f`dTiO6+Xk?u=WcdsM_I_%mrXwMy@7BiKh6y9fa=P9pH0+{8;~C3@uYq%tm{mV&@@2yBj@NuEL<^P+*NbbfSq#fvZSatjSjPzO$f*_lehU~Pn5t14Q1@V}xTBVwgdL>?+)R$WhXG`tB9IWo<fCmlJQv2~WTK01KzlTIO;}`@#e0C=xs5W^w;?J=DP!2n-g#8Xt6KuKVJn6^*l3wyL(O)X4UyvBJzf4X;AwF`3iqzuI&WwZO@^P}%tbz(;iKoKTW~O{#l=(fPWT&3v&E6K)dJl0?kEv$Oo(ns(i7UO(t<rv%1fOEnQ7>7GVvK-4)hS0DS!ZQ%TbAN-)Cs#v);iyX)on^cF&w$b8Si3#=atrss1#C<FpGEt7>tw6Jif1yO<O2ou~rcB1&Z-C=d0y4Tkc`8iPtGCJ>zE;6VtE>|d+T2)Sf$3{(xI1co=%JTyxBpy=>-#zFJ4k`T6n<xnD-!DYXOpd|jDW6%p1^9ClQ!H=#7ed&-f7L#J87SPKZd!#7PjcKux=Vt^z2kOZgjFQ~L-J*i^BWU^DgGf#BjqD&iA%3(?J`&5?Lx+F)*&}M_>{5`7#Qe)#aD}f-#78y`$NrM^B3BLVj&#B6$9c=yKEYU1IBrxm#;<>Or_iOggYPli0NNZG&x5?(b!V2tKMqN!NE=U%(A>f08_FEKW+Qa6-&=}I!44Z$iX>RH|Bg`{0?%9*+WJooofC7o2*rxF5JV4kX3gvOSAAuw#W(7YQE03|Lc}knfVPP`WA*?DY(inEl2^N?Dy!%fcQ+*CFsB}ygl$-M2M*6V)B-`34o4X8y+2J$ZIrA%($)5h8nSrqr=Rl1;@l?l8|~xF(^z8<nXRLdATWl&-`YbsCHl}-+XJ0}x~$bV4bUTAlw)tMf&40BjN%Su$E)NE&Q+KAy;KMBrb!w*B1rHk9%SNICmhi#5)@Eurhw;Dy5P?vu(YV()eqN`%*hda_?mkJ`M96sk{!95tjz%BDCaLIaOs-pV`|jV&{V?s8w_}9n<pIpgjh70i8^uP^G{k;xK;g=IElg};OHsFi+e2PR$9(rRK%^{T5<U!#grBO2fc4K@)zjY+3HJm6KooIXBcz8z!9}R6b?}sp=&DVv%6;(d{v`6(i{A2MI|_+&Pm)&eRs>tFkvh~W~fDZg;#PsVA?w0=zQ7i_wzi%maO<g(|Z3sXrhF{;8O2pRcN^wDuOXx6OMip@V-b?^KkTj3k2YXP`k&d`$cn<4Ii0f$XaPxuT4?H0#x0xb2Q?VP%%MrI>X=+{+<5DktipC{v+b(+8S1-fM<k+vS4m8IRwvyl8oH6n4c>PnI0(S3qqpl5z%OuQO+xaNP+XP((2yU&hr|FZ%D+UkO$=f-iUf=Co~C@<cVu-F`?R5{fE9J>I#Zu(#<J%yms0}IiSuGYzhZ|kPTC&0g%x0xD;<8DJoUrer>|Xh*=@|)NX*N9uUqT0_>COXW%6W4TkuUN7M34rr#+tbvu0PxWby}&nr^B&S4Yu-qREGw_`)hsFHCu(^zk*49d#t@H7p7oC0Kv!HJQ31~%I+<>a10C9|CGWCcoH@1Ftz+X{43d2MOCQ`y)6gQqc+)XL-vw^Ae+s}w1umN+$`#D4V^U6#j6;=<qz1++A-Iw})$`5%%CKlF8n2vA)wuDtzf*OUtP8$oiM3|dJS^8@acqo}L|Ho|fGdGJ68CPb5N>pt{a@&PF&Mdu%PvG37u@UiB<VT78;>VJ;)AOvJxZ7}CjdyxU<=kN%g&CK<sbspNs51qqCmY+~90@{kkFT(`J`m91R^XC(9KG`hl9WUOefapOMv%#a45J6UAp5k6I4!s@Y4^<ali$x4S2D4g8`<<fzVoEDpx_}h4QDHlYAlYFh%bA?W8SB~vF-wi|tp<gSPx#^H;&xTYeVzyvtwxRjWX$aevKYR|O)IEDWqPAOZC#_EqhAbKfx=%Yxzvq}wbTv)1w`1X8p-Pg$N)bZINMs~1Ia9>V}No5QQ(<*-mc{?cOL0mzk3e8dI~RvW{zTDq1A#jLYqIKx2j^~8O=$VNVRbWg|^NxmJkv2%R^H=;C}eVKhrmprAP7;U$gX`cbwxS8+7GID0wzE7qy6##{q<&%r=K`2yWokvOoj5fzrN+7-L|P_C*fr367$HGN^9X4`}6V5`JX!tQUOQ2?NNsl9NQ_=hCWHup;&)H_nCB4%j&|z}%!z2h1k=2FqP_9kvOYwqkyq!Dg&ZmR=D4^qpl9JSkh1{F+>Ri&v`E#5~ih?9nNsE=T#SS6-nC0i$=I?!S8Dtvt7*PNM;QtrWMU9~`N1Q()#THs%h`9B2(mM=wi)03L{$W1Q76>{JF0T$0l;0vp7z@vR1aR02NtK(!2Dfd7FuXi(*2X2AjyaL`fkkrg+cqVS85v_npSH8|J^uQb)nYwtc^KIFC`-~DoU*(al5V2B-bAy*8!8ND6)YjpM}u^V;%^poX8QY`8@$o}%+W!*n<r>Ios4*0#_9R3n~H>VkJA~~w*FS;Bw?gtOgbQ>8{!I-%UzIRDBjeIl@9u<o}D8x-h^kh*#i9K{Ziw;1xw`u!l)I!nP16E{_Tzh<#Un_f-Edl(BpUwY#62iG*9aI3R$uk;XnQxUFxmOhADS5W;kIdYt4NXLRMD@(k+#N2woTd~-D23%z@hJQx!xiHFqoG5QM3zY=aO_SR_AtWU-ce{|M+ln8;o6kAmqhSoB%zG@2lGFXZf~aRq%OAr>x}u?$a8xHZA7<1k05e*0tn%O{pwt8uQajjmmI+md#oK)70)5t<R87dV&T<nKEV06+z%z|naf8gzIY}0TjO`)s;egTAEU#HE0O!mIeooy;eT~92~CR(BjxzJA6t>Vhh`{gnnrjZ;OQ<{y#G&}6f<GVUd5z6Nv`JJ+u6@(vm~3U75PB^z<A>RNz`6R6k_d(D`<j~^pM98$p-lt!sNtYa1~hZ+B!aiWt|*ISm+nTj4DD>v3f#!;x0DEUDj&)=>wXM{@Recb3=Y}Poy7g7LeWtJM|0coKE0)37iv}c&_hJ#c8vvLwa`C`6m(fG5-3W*+RdWSBc)|yR<OkE)@v`&Tl@+0k`09Vu*|}Uxr%zNw&NPOoZjJ%WeP~GxI0k&udrrtV&cf{^W@Yn3Hgn+k}OTM!V#O9MG8|E=)P1wLI2|lvunfBKi(%crnNYlyWo?RigB)F;cx8^6>%nWo(>!=0j9rvJ0#PML91bS#Ufj4;X)7wQJ;!^90Uz_{>4$*N*!{tSS|n#9!6V)o2!2kA8gs2&M{d={qtR(Nnf)B_sPrJG^aA@_Uf*x0fxO3U9cvi42?LJm8TWzPg3X#1#aGq?d2?g>)5U7q2>EXv9i`+{z1L<u{)|4J04@ZJIq+2|fy%P4wuiMES{{*d(1IdU{>`_ZznoQI#CFp`;^c8UI*Mp|f5X&dkV}b>1%3KUxyWV#vjS=agTa$ZIKH<?pGSc)<(;fvoN=2c@q7wzt8A=1mfzdrsT|7vaT<VD%y}itiqUS<}4jVZrAo9+fL)D%oynh9$(oqEJg%TSWnc2*r@Y<AC(O4I_<Hce>^)b<`b1jx=LFgm{Lb>*!~_?|Xk-g=!x3N$K#7w)p|wk-Gk&Rq~1mIM*Nan{^c@k(D$zGq*8>?@97Hqjr`zpZ~L6cn7_G@v+X@qn&10Tvx02nhotV_op4Iq|Bu(;BN}I_?rFpM<nN9#Yz7gZWa2E4SX;gd1bRgT>jBA4PpB+G{ria8Kvf>)PUwdt@I!Lr$l(tl6c2Y<phxxmoTdSza@&W7ji3=^FX!o6zH$M088zE0i9w!tf4myYI2L&mQ07Og)sDE5!gKSowtaApmn+BJ2a#0Sd?`dwfib&sIyZc;s25d?QWb=>&n<p3)YzOS;l2yW%lOeo~5iX?ArmqqCX*ev5{N4>~Aza`Z#z;;&7sp7eiMcPfZ#qV0Q~5XA4X{Tahd^TqT13vH<w8JZc)9Uo^A`yMs9hPA1&ghOS|9x)klsOl;KTXcR&S#zcWY)sCIW$`KLL*SF-7Zz3?T&v=cOgHV~~JM|CJc@Cfv0OhlgE^<h)zr2r^P&7;hP|&XC!&JDw*(+#g{83bEx4pV$0q_r%g~BBTa;6MeA0P^&EFj_Z@FVx6xgy0OjFnT!;Nu%*t1JvQ_U#NcnNb^b$>b^0cO_J#1~cVE06X#ulg`OV&+C5J<7>n%^3uaeGM1l(qsxoxi7Q)H8Y^M<(oOxtPVuec@#<=I6PxlfC+a1FTM5iAl>t^7$2*uC&TSOISBN)8nECA1EK}f7&`neVbx;j5f;1TjJ-QaZ_IxFdOzP-oQ4Hh9l2%7@Bt4_R564t4>G1hVlER4c9;}qTsYdR7*q)kJC_U7FY>qzP7-tUuHmaj*5-!IVR&Ch5ox&9egLbicp^sNvH-cpG>Hy(qS&KXUI$N-1s~~;~9&%$rs5*EJ-_cNY7GFSVFa8I+jNm8f?C5j2r9;kFQ*vnPeW63=mVjy>cK&?qj^*TapIl+9zk9Uy9peS)<wIm|_)ca$_(heHmqt@tM_Sa14wA{0K;}%-^9Z2U#{O<tl?~wS-Nyl^`;9KyzEUCkR4tN1RpMf0v`d<9vL(g^^%!HyM|4DMVHf6nB!Y1vxQPpvco(UJ!ehnXYr`J?*t$_gyezU5K?+}M%K%;xw>t(dEotOiGM2q>#T>2)yEi@%FD3+#*C__y?_w0v0ea(s0n1?L+n|pY*Tf${%coi;<QL$$C4I+z`iaiSHi-9`QPDMx<*<Q^w)xUIL_i6l)LjZ)plJ;AZZZnm_pzUojOLOV!=UvV&KD5Ps@q=OF=9~Q*8xO{8zq&0%mCGUcP`h!Z0ORR02Y3#JVcjB(9UIxEY9neX3-R~BLKa4>1=Yfjn*GLMoadg#GJ`ICGR<yW?4eP)N_Q!{UkepTSkg7l9v$sBwij5+O^^10R)Mo<9paNKnzH98AUEn&h?TLeHa#eG{aQgmS$x_U=`Y)v;ZTTZXB92zCmDFNDXie!B1&=6mJx&va9>oLqowUVq)21`O{waEb@#y)KXMi1$i3?Fl=h2QfYP~_s6Bdh<pn(8u#)a;-~LdIE@$dH7Rq$3--!{w=wWHmH^2XxZNcOH#uWouTv=|EyW3H6wWX(y=Rw%iTPn%Io?`76qGb;*_zf0J|tfHp|q&=_r%#HScorvNIP$7lOWZ#5o0HSrAf;{<N+w0(tP=MClX3#Bzxg;&ze$i4ofKa8{}8@(G0)TFv4n)%oe|g@Eak`6<}HUn(UgmH>zXFc%hN!hAZX-6|w7MDv4(kLJ_p(p``$x1NrfYPfV+A3Ad)Lil0{Wcf&<mlrJ*kXPY=6u!UMBUZ(uXN;aaOpGJTVKoDp~LuD%a_aSz*b30yUve*I95A#*}Ed+6E+?R4~e=-90COWZ?)U$*eRx=8A;TW#r<-Ng6?0L;(Rv)y2H^?wQ=v=sw3<@}IV^trBSxC=^{j5)7^)aeF`%19&Vv~ihRdt|ntpUBY0CB^vj}2jKXvha^%?wqvYkFz18izz)H&*g);6=F6tP;d4H)V>Gs#vJjggh$uPiN4;Y{_R%?y}ErxS1W%+|cf0p^OYJlxS)i3-iNIq)E6p0=>f4;ydYBHK_<s*6+XMeOygFS)Y$Qe|bpIWn;I*T^q0&%&SfH{@TJjAla-ln-QYvg5qKvb;-!wol7nm2vwep-r`I{inJHi+B0wIEeyrO!i*b<KpQ7VJP@Pzn5%){lreO^um54(x{U%O*a0x26oE;?pj$GCqgo^Xz}4oo{@tyI?Qj^j7$O_<o(Fd!mvcEE4uBle=co5&9|*;THn>SIq-yJ8EsJWV%+<sk!Phk^hfLH4)jR-qWyV%NBif+TKfnCh4dnTExF!?Ldw!RHMstWQH+=_9^&2EkEJxIMnId7w=^ruXGO=kx!y?MZpsxn`fl>2)0h+cULsDFhkh+1*FR+1`vgTP(1y_DR+RP2IC1S6#7{D7}#tv;n*XcLTSwD(u%CB)X?KZlf!b)H9!|x#O5KL=6$s^rA8OLK?IWjNP5f$c$sFM21v0!5HRSX6oDN{3>2YOtq`wRzDv;CG3Yp~pC{wVFi+R9H@cUKfFOnwR+yx{dp&QTH4yXIqt>`ezOL;Cu;H5C&Lh4?9R0}l|qi(Z&z;@+r9#f&>aX!J6S@RuliD;?<FIuQ5+WhN4L2k|0F3sve_F=TQ)vb)j(W-L^&G-E{tlYBpVR~>eEmQMz91C&t~u^oCD-9@2LSavFvNN%G7(1{3c9tCeoyCqpyAlOvxD@EvPk8Y6k_l!}RZo`%(7L{DPWI84~C8<|}*and}TKv?&Gn5TOfE?9UNcq@&g#fc7Y{WyxpdjV6nUxLy(5N90G^nrTNKrxQ^*-hglNYuuYss8KF9*N$VIRFfpdwwO?P2iV7Lw%x+_aSp;dk}planBK%hZIoO;GfofdIc_&s)W(kSiV(V0Njq+svb*9lOVPj59WWTUWN0MoYIXJj?@$N7vIHro|^+aiyqLi>v%m!-s0d4gKe^%$2+dvq~_|1-X+0keA&=u?Q&U#hf3SWtMjVYmJ{2#T5$bc!Q0w>|mVy%XzSq@C<N^JxzUD?K0J3{ZeHn>L?3T03f<1j+r^SDCX*N__S2J6BGflX9=V}Oo%^4d$!CE8KM${abMO&;OfE0Z0XU)!n5uIE)wd?1`1^OwrdgH!`?0;?cCu1*I8KqvlyU*uz(f8xrTIq=%}Xkgr$?aBSu&AH^jM0$icudVsja-uqWHp--3lmup3lVs3&JcQkJx&_SaTUQj(A|1d&y>sadDvXPVZkvDai1sjFDB!qSZoy&y;|8B-R9kIE=4H6sKpm}vC<<l}GNDITEQCKt_tLZ(3A#Y?S)Ze4{g4nx}&#bG~tq^+K$)9FB9j(};`L0&(~zcrg-ZU|NIhOc)p%XvaZe3y3gH@dhP_XI)ELbF`3-a?Eji~p)i2EQj87^2QNz3C4PEwX6Utq#ddZS=g8D<=;i(<zkOIsV>_VOq~|>NBlzUz{qr<F*>}?7$a)odNiWdvoKw=qzV$U5AqF2se=-pW5#qQr$Y|w3TDwlZ~E76SWRet%-KfJKdylz$?AqHxXP;?&HOc__%r0coAQepj5X;@}@@sR1(9ZnQMzE1qYgjCpnONu`{h2I8d;y(8zG$ssyJ&di19ss&0|uIDW34R(*d#D1)n&c!RH&?$L^EG*h^csPHp#P6K<Sqw@di-U@`3fP*(8Of+ffgaV_4L~j2oi8r*B#)k0ZBi@xW(jT_TnL`^#QNBbBg%1|dg%7*a7UYkL0cjXukPC0~z@b%a>HSpy?rBw;U&ABXpdXfZ{a9li+v1ib{LTpq#yll!{NeAZV4ap8eTdkX@Ap!dlbLklqW?(#DdiK8P$_A>Kl2E=5k%kjiCwcx)gJ*@-2YMocpYOcE+(;k%dxsoXNU;}r_ihjq=89H)v}C3+mow+4&c3Y0u=jy5uz)$<fPoC)SjbGbm&SR4waJCe*q44(BvRW;U3%1<gW8j9!6g&=aUgY#i7h;9;#70Z)){Y;s&Mxfo1uCyW)QMIhkq-Q%LtFv*aXmsmBj40O{aT!5zD>I$g3YFk%wlJ9Z}YT2S_r*KQlNAoUpS`G&!Hkqrale;fu$&)+^_1f`6^IU(23QV8VdI;SWB`#S#|^z8;Iqq840dQt;Y^?$5e6y)^YK$5yKf4Tz{s#ax|LHH~Iu#3u(VDH7Qcn%<z(Hz*M&bc)?_YwM?I>LrJ!PXa}IMV?Ns*#knG=HgW3aw+}4p5@1IVz%8jMDivva3a+iVMHR_&N9gE~MTl0!SDU-K;0+qAGU?WC$fFrUnIk(ex(x7Xb28nt%hl{XR?}?+C(xXg-0*DMzWS(?n}2MH0Xbz$-?){gKuzvP<ayYbLLL^{_dWu(YN-h0}apGiEfj3^%NKZR=K>!*5ok`3G^6vivC>Pv7u3)qHJhJuxj$*_6Oxgad(o4J3e}o&5p@RGdQr2m*B=9{8>FkvcRPu*?P4n5Jna9EO;+bcP2SysU4|iOu!f6UYy+YAhXL6=5^;U9{lwRO?nMB&n8xe(flin9)MY2)_E~UyB}^FR=|_=GACdv*o~+yvC12XwZhc0!u1E==7|ppSDdgQ-iNL^i+&gF~MH<*atUsAE_)U066@Zs=h+d*VH&uks<?MfP2z7ya7^Sg7W(ST;)byrCPr_v^or-SmPw-qKGzOqar3Vv;$Q^<vv*XDW8Pdyy2_ApaDm1gm!Tu6PYhaLB6qNIO0B3qmTlCq^UP}QJ~(!_Knd{&Kw`?Z=VkcwN_IlS%rdk03S}M_2o99t^e{&lzsSg!g$R@hzRK{22XjW?PV;^NE1q9yk@%tWwyV0>IXH+CS+^9Xx6)~aFZCbv4^qP0t5n1D?|gG_S&=C#Ov!d%=O>=szP*3)*Z}y4)dUKkzO^%%d3zMUH5m)DXb0nLJRGJgbS<PrS_UuhqYs-4y_tLSXiBY#&bZyOR9Mkistr=DnZkntVYV>s}>*;N{ZYTc=OxBk__CJgmsU&>|BFL_RF`M#0OcKi{*or{3Io$r;Dr|EHE&Y;zZzE<ZYWkQ0NXEG;M$}qnDYqK3V+wkE}ws5s*hlPcBaLV$i{#-R*bRCu5%=d6U4lMaaG|9$$>*kzY8m!CewhVGZD|gb=-D{OL8oQwHQ&KptW-hQoS&jkXQH@vO{_&9;{exWqkcXuWMU0bZ(@dr(*HM{@%XEYTfrtoqz)Wt*=<EtU$C&wUiP(fLk(W?%-baNN1Wk9v)r2BXi}OHy?;^t-<=X)98ECq&2=Of43PT33lDL(H(mBErw}%0@g3XD<bvA+eV;B%M(YoU>GN)Fh1Z0z%4neoL2mATEt{L_n*g;G=(#DzWkTg8(7z<}X|)?gLeyBBK4^795g5(J>Zfb?)zlQ3M%b=oIUgJ3kXLP{Ku_*M)QGLSlYNh$DmJy+dH(@NxdvT@($>0lZ4*6pAWt(=&Jl$|BK-T3#q}#62>g(Pgn^;g_Eqhe$DBD*)1kZza*8tt*BJT{3-NkXeur5q43%CGO|)i;2Nmp4rZ%Lr^~wtizEsq$0n<Bf+dXFS|%Do;p9mZ*8^fd}BN%ikl4=NawsduV+uuW5FSET!vUyPBak3?l~D1Ks|#qljsDXg>Jzd>^JfxCu9!mzt}`Ia79S%Ot)$7tJkRL@8z85DpQf6Zs`=O9&_T?_)?#I{ZQNW-$^yPMkBG|sa5&vt*#7P-!dw&kAZ99H2qpiN{CnSXgYwMH^>ow(SklkZh)n{zU13Jk)q^LBHnX(dO?>APle5-Mr6^C?<`rLJvWLgz6Ll|7#r$qzhpk*`0_-1`ZnT$@~XAW#@KKil%&O5u=%S83z)Byf!^nWYctS6h#g`UJ=s~Yg8s?Qcoly57QeM2yGG#mbklg~N{3_#768bueby!-V(we}b4BUiY)o~mLO9($PWCv<PiI==4n-yc!#zE5ijmNXPKuxDo!3yIPcl}Wc$A36HwARSXc(1p3%(mD$AE~0l{h(!KVvZabs!W-hWE(9pp5aCbwmjTxwaiRii0v`;jV!Lr@h~S;zu4^veG$#^CAO^cQ7^5veC?3@#P$9WF^Q6{brtBTeVkr=GUVBukTdt65#7`$C5t2AuXzG2yaszt*UwY64hvnD>>^EKz(7V4jTmp?rtygs6(TC@J-Cx&>UvK|1{>j-m%H(@yTo3khaq)Hcs%`&*~-P&PdBf)@HlgT!;A<MH*fpB2Ps`w{B=eVsGZFTHi(^@~lx7nhhH9V3cWvraYnQ9|5`^QiwJb(!sE*xl6<p5;}LCL({Fiz4Oh?bCsvgk(nCR&sJ+P>0RZCwW`8Lk3+H1b9fg)-U0GeIW}!XV{#B&E!6`8g26VE+t$(*at2+rlAf(Too62^QaJ$+`q+ZTMJ}PL+PuKjM>mlhs<Y390+(jvTd|9fgOF^U&L(5sSL|l~WUm4Gan1B|P2U{iX8|@!E^@P0aa+o<I`Dtb19A}}^|MxmAuVI{9n*h^PcS`(G=MU+hseniP8OI&GhG^eg5t722Dgydsy5l<9OXnnzvJd`%^_d_-I2jt2s0E()sL|55=QQ-?$zU!d|m-^L=X@TuoyvMF|oyr2s&KiW|XXG$JlTS;vay0{RykA2+%;rVt`{7={g1rtmNwEW1LF|=;k=s^=q-(x_Nw~$>CY3Tw8Z!D8{zbKp07<JXd)219fT%c+2B}j(Cr9OX2Z_ddQb{oOW<<RRWwxKc;^Iet5mwkL>Z`7K;CVvV)VHp6<jEBz6oxR?HtxN2rYh*Ppn!Khc7p4(v&!80&=?W>)`*0sJR6I(Hhq16J^#X~`l!KBe>!whLNF5{TaylO8lrDM8EqNwBscA{OY<36j<0uhsm@yLGm9)Ie@)^7TW9nsHcW+2|#aols5QP_D$&;FgK}FBnt_@|izp+(wpMFx@SeO%-AoJ46@+Ft2RJ?F3L9GV(H=xpPdiVme`2Q5a}OnMl<bVph%-FglO=;0<|aOu1*CEW|(E4p7(F=L~N?IdvndUnw?i2OeZ0LgKAn9CbtGltB#&4v@mhR}DdA@+HaGpuoQNuH>U6zY`OU{1w!BD<Xvtw4O!`k75UDI)JgpboXBxFRf!lsb-jEUJNoBU|U7M{$!F?6;HB_D^m18H<CU5oae!5hOPBs`uwSf?l1n^450PN_5o>9)OAk1*%gx`uTZ6>PP4V6dCfUuj>6ID3kTZI0M#j+f?YnmV|S72eMEdtMnV?x6EEofmVfSMTR+yDFocHp(!_K$_=QLmzceBj5+o)AxR>=6DsK{v#}pdW=sgUOw$Y%oPW~ZR=`D+e4M$@Vtpn_7mE`Q`eKwh~lRpbVcC&8P>>usm(;-6>y~@DX=gv!xp{tQO!Gu0^bDnF`<IMvv>W_Fb*Fgmjn|<1#&q-$@fvhIfQ-LKl14v8&!0d(_^@LCq3s%aAZAd=iC}3C<H#<5Uvxen-7YtI!O37hiA$tb9P4?7)LEpWMml<b|j0(}?ZD7zBqH)?m!1@t2w2Aso6^hB--vUTJOex@fwGeVAU8Y{@j1YHaEeLhzAp)og3L#^~F#&UP?}{rI)y^cqYKU^rQqEgZfh`y_5mGp`NvDVjb^z1TvyRR9N{ssqze%1*H+6Sk4&&+9s`~>F)9Q07T=f{T(HJQ@;SPn1M}+)A$A5c<>)#`Sg~rdRSjZEDhN^IRY+E&+=l0PCAquD#NBnxVZnv9O*GBN^KhPPX9-YhF#QN;5S}DPN@9Nz0!~>!FQ10|uGnYh|)yd47M{%0X?QpWfjrhh&^qc@0S))!>!sAU(3Of+`zNapjgd>&`|3D&J$E9u%;)c}TeJ^{VBj0I5SvtZSBnP+yBp4Qz{VZDot^PP{y`k7A!3vV=Zp0Yadr(@V@ZLg1@C;*|z({d6Gv+Ii%uq4^{s1~57X^_;<i}liO$ymDL(*19S52Yy7~@mWjPY*H<#-)W%rDS+-$=L=;ld;!2f~uPV0d-2REy`&@i@)*I;C4>8eR>iqusAy!RB>D<4%^K>}A_5`a-i$^qtXs#jDZ>Hu{#20SvV|mq>aJaz|@|=b{>Y(Y13>ZJutd>M6?F2HON23+;nQ#3k<T{Trc^DjWy5StqYe1q^Q;0i96?{{(gi?%=AQxmVg@?TJ8v%WaD_;|^(f^fWLnxKy?(i}0)r)3r#*H|LcSJjZquFmJnnPgD?N1e!(HEeY$o^ucx%Fd<)IqHR61?UlIO)J#C7l~hDn^5Ae$S8^ZVQ=$v^4<s>r1V7|Cg&>&U8_#jt94$T?k1xMgj*^m3W^YUNAtv2TX><#>1geHB5ws0TW%X|e`YNQYE@ENPMa>!XNwoG7w=82>rrBYB#p7yO31D$QS>gsv-9**oIgsZJU&5hV{;~mUAnLB9w7esHyvP|d;Z@5OsHSeX1VX_&!kKq*%;k(-wCCgKKrZWk65jp;J`(Jbp|6<Mr9Tg$1RSNin5{a9+tNT})In`sm`ltHHFSSlY9b%RVU!NTwCuDLq78V?fLO4gu;;ocLKtI6YSVf@24x?J5wWy?RTAqJ4u79~fDLBdO3FrE%R%6#%-uyqI1Z9IhX_Atf;$T=2`@VWP2?P#-lfvzYl&qf{MQ$2aKCkG8}-m3hDGbDy|UmntI6@H7iPka;^Hozv8z<s2NgZ3M7;JQo{383zwNKG-eG7r5sZ_UI=iLMqvjr{zj>m4s#Xs0aOfoEB>>bcT)uy@?-t5FD*OTkG8MfqXkFJ3qrBiXD0Q}shC9w;RrsJpZMT0Lzb5=?yLYxd?B!YXvtSDTvD<qbMi_NQ>-qjTE%eSpy*d({Pb5=<Hzph$rj&!J;e<~s77$3QqgaNyy>!Po1MPdxyB%G3-@xbdhJj!DSTYnOnD8Z47bsbdj+3Z+Wk;Itb*s|o(8H9)^8mDC$||;-Qaor8+q^WQd#uj6>M1|t=A1g}B4ALh8~OKRe<Rbm)kyepu)ed6i0S4>DXL!wsgMFj)ekdk1l1V6{f3U>f({*G*#3_-bod|Zq$*IPjf!Pd2{;2OGXd7wCy}O-U`V26q7ih%<z|W`CUocGQHPx{p&r<LHjdbb_ToPh&2}bcvA8qyzq%nWLO_(ch39YQ<)|sYWf?5#1L+ud;K>bC({Fl^23^W)*AXH#%#=d?le6KZNcBnR8))yLs;&#ru@-0vT%5@(Hk$_h@g9Gp&VF{F^U{XF=S&$DysPxUUHb82%GvGV9h=pYop_2|qtw8e9UC1W1A-S@Qwr|li4v<{=m1G8Nq)kekVJ{GIpwy<Q0|4no3G*H@2Fa6Wl@C~Pc5#0&!D8quMh*D*<NJO)pZ@vly$v`O!#pMPWX{*H^O-VzvdQ^xs4qdW2AX~^sSa#x2Q6kJKnCy`?`7nLTNWr$;tvwG~9KtSM0&jOzDlUxrYzhD@VHs(+O&_I%GVOPYTJi*<!oK7jWY_g2YHG_k__15TUMKFHFA)?EUH@y(t_>YGSj5%dRQOP45)rB>2{H1O0$@oXX!DjnAp+>$J<Nw3^F?`&+P&E~{$_)2c6g><53}QG={5E0qp?!3YSortSezp-YczF!ml4kO@AhG!=RFKuZT*bCJUKsw(loX43)^(M3D!3?w^V6-U^A9ofe;8`5_q6$Xsm7kG(#FzvJ$_*|{BTk*BSWeRq-UUn?+B0m3Rf}HB{rdI1A@AyWal8Y0>v+ynh7z!NYoFI5gSAnmghAPs<lrP_!qii@qhG!tBPkikGBYE6tN3!#tKV;azly>mLALkRTO1_@Tk(|f_d2|=K78gvKx+}H4B#B=a^|!4HUUG~zK0SKaL`oEaAUfPPdIiNi{q+XTN@BL|EGYN$+9l!|?WLbM#7&RiiFX#fvcD=(0u7W&A@z#zQ#)s${3YIQ#+Kcr-gklOzI=ngJgwx%@TRZH!GLpc#XbgU8JGf7c*oWhv;mUtB;BVNHsxkGrQ4LP9zQW%!e@$X>?RA``!9m-EA&UPzGupAnR{*jjf4e>$VxORgH&c#I2|n?8R|_k?G6jEUOB<NcYUsQ%6dLjr&btB?usx}zp$LmzWZKv()ezl`CK+EMc0iL3@GLJD#Td+ZL9ztYXd|W_4x-r?&kAMLDE91Q`u+_*L#ccTQv)9N=0K)U8WB7PKMS0RXJ|Yt1hOq18H8J;L6^`j^|7n!pL-3NHnyj!`DxT^2r6E-992bMc)flR~hMP38Y7_ma_!Qe=sK@Oi=7F0Y%S9{Cf>(K3i<PW>}RWp6yC-@M~N|YgPiTtw?s760qf76JYy-c(=ms1bd*z-{gGzt8DXPV1EyVGO?Hv$=o62`10H2;=Br>_l2;{-yWuP=FM1eXWq60f}ypvbRJ2HLLYGM`rkSUp^TJ0%w)1-1rjI0!J9vdX0XRvX#b|v^sNIN7U_W1PYa5~yaE4PORcbNaicrc@*LR|F$P*KMDSJ?&Gq8;xcKyy&aqdEdEC7{bCS0iyNWXI%4y<Zn4VH=OO^t!isYlWTziNs($cLsn&r4Rz1yj4QY{X?2v)TAf9kTNg5W=Mye1KfJS7h2{4gd!Fg0rpj6VBf{{vS(wdVZcu^gn@l+)|!`q+(x6sT1ziB}e)J!CaASSeVdM!|FjLu;!VMkEkq<WvIylvlQj-dmb@jlR89Xzin%@C1+Lzd_shtjrgM*&U}fsnL%<f0pn>O3>*BHB$|yBh!b6NB<EaiidHpfUDT7+QMpRza}+5n3@M%nP>dEsbx9vjG1ILD$%fqx=0URU@xmDc0ctvK-;=i8KBC9QYIg$)10106U5TZ*?huyhD*~vf1#m41^u1mkQNc-&MU<buU14)Ktctnqv#%i?^<iwe;D+1_&6|Wi3qiLt@Z*5W3eR=!=wii?T8ga9Pyu@8+aBh!JSMCT=*HwtC2bZCJ`{9vFu$CHTVyvj}$I>EJS$dWXM*#OG>$*n;(qF%odITuUHhu1?4ZXu}-=LboOz%x04VZnjavSBM9kg{iPciSmOx<+#Nu5Psh&W55DG_FQ1fyPl$3oSGc1nPLV1;+wbqMb_*^8!1%mvOv*8r1_uH5bD%H6C(mC@PHH7`e=BsLTGvixw`*t=xq4Qq;`pbl=M@4VF|~q~+ho@5K>{H=Wf!ME@h@MvgY3mMNR%UI4oRVM)pDJv-w|<~1r?5ys|w0_%F__d#dOgm?p@Ds7fPJ0pvCYkq%WC=Ul4^N@8M3;t1vt&Vyl;b@;vG}_xS9Psb~OAIUj9m$chfF`pyYaUj^hd9ja4ToyEwSv=(2`H;qM@fxwGeue@1|3#8S}S`f;DDWYvL+db!L7&e8~@tT__Q>n~BWn~!^OX1|vqHvB7yxhpXVM$)eqkZ_@8)$h2QC^t{SbxBMP+)1zvx{BfIjdAk;}{{HtK;s=XL)94^<I6t=HU&fG{J3|qArO{%?UHO>AEI(vOGfk4A=-gTFucmHVX2UEZ3Wi{HTq_GboW&tSM@R%#vF*6@=Z=N#Sku&|n3HmON(#dyRETtr{C2o#V=g1xai;U&G6=M?T`!!!c$?Wv2!T1y8v6f4NzVTRh=kQhLD;xh)t;*j+ClF!@Hf+&}lImJ_+smW?vz@~x<#j+1pz@qk0WSTFTv!5a<*x-00p#;2S(g;<aUUtkZ9JRYhC?)53)PkxDL(2v7yFkoBYW>%=+kKy;o0>n0=TgKJj2$GC`jxzgiOnE?mL~6mev)V{M=VA*z9AA}<d_t2cUp&G>Hj>(13t<Jr6xcq_^Pv>i(w>F+1S?CZdXYJj9xIiSw%VEM97dC1D~qLNm`(5H_;Oov&2z)I^F#@ZU!h6|F(z04LEbUVTigo`x&Ks&!{t7N*e~w=;(I=E^j94z{i{?NzV!r541m;ZLHSOPp*bJJ(q60O^@(BjsOLT0iR%JLX6Y|ImS%Ll9<59U{~;FK2I7KlxU2Kw1eP44rBmS=^X+~D4!>rO0krQFZ;Vxh!$7l7)C3)vwFU?12cd}jNWik=@?lA^#`37#tI&G{Iy4NvKq*Y@a{yR8YF)|;iNwJ1g|`;zCA1y7qG|%@5)B_|D8BsU$0uk>Djm5eY8Rd{D0}}10bGV`vw$khMZsN_wJ;6~GNg&a>OU(mK;{3q1=adjHIgEdQbA<Jf!VY>ilxAKe-^0=Uj}&KyaFVzZVgfkkZ8*LshuyhbZBL{)dYwI&SS<X?t%dlgTN9pH(K_zOLKl?A)TZ4McB7G``VXzQXP|sd{C1bdpP%g{NJ^O0>sO>w&V?E9L7MZ)P{E}!O|@+`|DWck%W^+<tIW*ZNAxp5PGDSSQZIFh&=FF@v)v7{WQue>Fw~-@9}Sx;Q8ItoE}@kuhmxPLR(e4aZ5)_<Gr)B<P1H3)l%V?*`R`9y|2qKz;2PL5^O6%8M%QSoCWC+-M?%C94&AW$bx|`|1vVMh-_b2@XL={rUXe!oy&(|Y7uf)ecN?JcRQKuG<>-oQV;R?dz#y+g!O~#8nrvs4m18H70Qsnef!2=OzpMjCyYTBLl>c*j(;{Lz8~1TiaFk71r%Ff6Ff_%MbAjcCZzY83Vzz~S0$QOo{qr46p)$b1S2T@ww-`eY6+n6&h}rqwcxGti-6}}A(0|vD#?JViySe^M|SX|dZh8+WkH!=s(NHy!PqZyEc#|f!H`tOyYezLq3K5VT|~Amey(ON5;cKsL&T><{*=6Ut)tmN`|%28S1Qp)HuuedJfFu&gbd2`As)+tA0o_H=T#^t*+BeI9&rMem0!u9CaXm(Yd48}gkyCStOy%MS0iT>gv}%pi69zW{$BvB^Va3@`uLvw5uIo!<M88nCQPddFX5G`9no`Kl%ZHArPE)KJuXjm@gK1bRCYlT6$ca9q@DM@ggA&Qm}y3x4k#6O!XPB2xYOo?yM|+NZ*0(0*yB{@Cxcx!vO<H4-k<W$vj!!TZ{c?H&PLYY>?woJAT)*ehqr<uiy(9^+a0p*GPE(vJQ^YXYrHFo?sd=>e0im(=znyqt;x(otG-q>UF-%AoC#dvlry(f<n7=5E>k(DGiyIGb7G=nz&6_i5-t#7G#eeXXx?#z1~{YdQQE$9L{>!>F-EX>v2UKrTVWF$u*gQmov3JOXjHap>y|_T7n}I)TD`%mch$tZf4JMA9bYhDBunQ2<y%|EiiI=}fuJ-x9b-T_s+hJjd_es`1RwDhxP{t>H~Q*SZI|sj_^mp4!_f`pi8BcNkxr@5LMQmBX5ks3KZK|X%U58zSoQ|zDxyoQrel2VUMoOL)<+A=`o+^m{aQ*B+RihauK5;TULbyw5*C!EdO8k}k!6@_BK^48w7|GbfS-?f+PI<FDFr`5M=PxMDUZ+f%pX;z13rs{n|SHub7KejS(<(@dqv^l)r^oPW9Fy=QeWgFV({0!dk^dD@}{LU*ZAMuNXuxfAUT)2Y1KGkxhTk5I2-D%9{n<--3Co|a1GwoILa^n>7E}2-mo%U7K+^qaU8Wo6>^O%-1<vUMJ9z`Am{e*PEQt{4Iq(NDGzlkv>gbwf`4eQ5Gz}NXrVmXBazpHQGP`Jt~xe<?$1QRY24PojR@>FP4;e`Zs^Z-S7k1-fI&tm1N~Ci#O7ws97J6$x+wG2RWr;QEr<PMIMdJC{o#TTqj@?)1#fNya99Z0eX1l$ptn_ZDy9L&UchGYEZ%Gv5}kFZ+!Q8KI&ql3-Oms=kd?2g3%3B;!_}wf$cj|1a5<zUThQOXhee=9nf(9-V{R4V!}IAD$9_nXCxDJz$N5TN@=bri-y+`}g6ta!)1ZN8FEZho!|CGB)+0_)6pqN*&ye%NrQvHZtsQV(zXjLJ6!$lvLe5dFC}4{-LtFpW?UCxN@*tTW6+Utmh+6DV7B-<4m=Pl1g**4D0+g`gH}vk%#*Wen_4$ag$5n4Eo2Srgn3c7V@V>(MAC|T`%?E8^Y7?l<hns>gcd;1uhTLbN7`X5BN@6t_fxJRx5a6VKCGqylD%bAmJ+fZFDi8+^bPGapaS|#*K0Rm&Tc7e&WgZq2(M}nZhnewn-v&Y3`?hKi?rY;$2G`e!PhXMnLXad=-{rjH{1*_(aK|O)@JqY#P0hPbHj3f?oG2FY_$TS0r95MY@p{vK-$+;P@C{}?_bpKf`>6In^p~y#0~C9|2qzX^|1ymc3|1aN`K8)!JQfyxoDI_lmZ+C#L;^i3hUkEb8y9$%M3&?=iG>Hba?~k8yb?RqoUUcC%Q&df8i-YQpJ)jD!Wgpsa6kwRW|x>H#T5~bjDgsoW}7-&Cm=SwPiY8=N}R1KA9;qUW5>{<j!UNQ-bx1;gmPOa4S&wiO6|<RtQht{{`~wo)}nc>mv|$5w+WJHHseYI&fvKrnivopXOr;Np3NpKL`};XzxbUV$j?ip6vk9vIG{R!H``bZ3|?el#O(N1*$D760aSfyKiZt(6umKKz~4gvLq9V|$Zb_-chUys#uPPR$*jf808&pL*~sQyS+;-=g|NRf;yb2I+74mqvPCRq*);FfTWH)iRild3j?vCVi%rxe12|fE(&g@gPfzLnvhes($Cljv3SVw_{v8~2GgzH03FD2q_!A>#LTmvk#XxJ>M1%<QcOVGS)y3r}mzaNXty$RrDll$pd2_ur_V-Q=xh&JKyF^P;$=J|_d*n(!3*VeZIEmO|t-_Jr+KiTF1ELug4sRsY0>bB>=t?%zgT*fOK+<*aiKL%8Yt`$k4%u|UAD^)Ua5z%`)cAt$(JTX$^nl&68Ut^s6|&_2POSkJSe?2P+(%Ue=~xDJp$z4VYgnC4w<1o>voOGBTR1PLCD;^YU@bfl<7G-C`Zk4X_UsqT75Wq+f&%q3F`+GpRny@;eM3Cb>mK%ezlK>t1$?#37_0GYQjUvg0y6%aYo9`LE+|);_&X6+z3{=zh~iLsvui6fUP*i>`!b4YB{CAxd{{e+*Uqc}N>+stxd>*9Q*xN=J)c)j8s^I{BRtsY46NIqZiF>fmH)25KC?02u?#bceM~7;-!T1<;rX{8o3KoGjkXJ!Pqp2@7eP>53F0)ii>aj=pJvT}5D}l&O|KETAI;L8c^<-d(j8{WI6oU0Q3W<jP5Y{^7fOTV0e87ae386ntA7YQzb7)H+Kg!4Sg$-Mr7%Efsf>}q(J@n`J<#G21T{qjGDqWyDBU7tOXoLFao>=}+K*eP$De8WqXIw~cw(cSgMorP)<f~uI>ynxWgiakAt8~cWdw`jYH&h~6c{C|dws)Jw&@zhkOmP1x;GH^ng^rvJAdrfH%=35P%^4;l;=Qg=u$dWk-~!1dx7MsS->27t5_b#IZ8x?I0_6)K**fX^zRA|GZNg@XsBOw;Daa!)_18R%5lsDd$^~9fwxaOXbwG1G&fslfPjUf=0FyXLKA7_MCTu(7rWIHaszw}#;i;|4!)I9qn@K%a0|OxiLq=ZM}N;&Www<3shC4^6uN$ODzf)!WrEMuVCZm>i2LSKEye~sDNgf&!_f;i&utAkfx*tI9r%cuT!rX7zTeW(EoU#)*X=o3F_Ik^!Rz>j1-i63O57q(oqYd3iF;1;9<dk9r#vMMPC@%i!|3z-B$l)cTYzT2Bes|4Jr*uNrONzZ8H7x{L}(F!*24)Gapq{FLlG^xtJ<?^nQ3a)4beU@*<m*tZAoT>*8kQuj=dtAfJlJ}r!FF~aAD^mhofu~3w=gA^^^n)TTdf(2jpx)UR*UDUJ6ru<J)?Ch>oLm<%}bo#YK#07d=iDNiCG}sTI^Ii(>98WS8{lYGUw|{Rk3qI31D>vTBqp2Fb`*fZb`hA>{KQ$`V3RSXxuX$P3l~3b{B1hbqgvZr<fOkP~)^C@|IS#M>81u~s=wS0!D6h$HiMha4abdO!q`MjJ5hCqmsZQcn_43L`a`JhCVFI~Q6g%8|u*=Dre)P)yP#8I7*eoWNbHRy=+CYN~r+Y`ccao7x_tK@4hclEr$#>A4*5q73^sXt}6k#4&QN%hXGHHp!oG%@{fkD|X}@c{uiUWA?_E1=w$;B^Fsl7>=F>k^(Ox1yb~@&Xg_eh$}>M$bRU3gZ4)!UmM4sZ{A**23cr{Rzy?5F2>&F>Y8*@ZquFop!DARz3v3PD9j+!vy#2^V<}2rV-$Ve_kV=OITMO9$&P%*_(QW=093CniUu65r|LNCZw`>5<|MioZcGw^*d5+Y8@x!sdm}8V;wpiQrf(r1xuX$p1zDnl_jdO4%$~F10Uf%B<;n*~y?krXtXSOpi&8MGGI_evED_4K2SCF?#mhDqswB!_U%b=#7-6`uoFkAcesqu2>#@DNF@eYX4+fpXqp`&H$|(9Sj`x!CEm?>_=YDJ6k|Y*Ak+7U#1ku@gSW6VJ98LbVghecf)Y<<DH;`)Ci@>l`W@~}{lOA4Q8jku?jE4DW&9^gzhVq}cqX92LG}md_oG)EZZ}+4oqbtXuJp(r@n_m)chnd60?8tzKUYUCdAlJ;fJhzRGNdh6^tac=Nq|yciQ-;Vq;q{xN*9ao=wQ`7~_{l<gcGBBf-?jm~2NM$q8`vL)VUhkcYiu)DE8H%l(stWUVD^(E3*oR%7xEnYqr?Xl6!tCO_CO(A2O<EN=p50`V)yIe6ZrO$PBywy%%6XPzOPKY@NIrip&dd&KUt6j02#(u2RoE*E8p$f6)M5Z*BCC{Bb=KyYBcn7h{-l<!3CPMikxMSR}ZeT)8APJa+F@pc)Yg=+i(^kJw3EARfZ&{5znT+S4$VDYe2JG(6m{oWiyhPLmbb969<f9qp%$UZ_n7cntIVoh+Owuu&~UOtk`Y%jC9vLe<Mi7;Q38?x6VqU7a4&osE)hlfCX3sfqgEtB|c@%7rxYG;4#g$bsI`hdlWog2CyIwuetUj(ZwkTbDGOud~IGje5C^VuN)vh@NA0OERscoGD)-rJSBsEaLLSt{<W63q9#KcFKry>5kVyx^Fn`rCk#Db0BB`*?~LG<+%nTkXy6%m8F&cr0rmmy0r7TxG_$il%F%y6H#lGjI<pmh56|7DKi)-7Z)ufJF_aLQ)|FR&F=ptEr@IV{QjD3JR9l^hn;EA?jMJF%IL5Als7LY?bIv~hWMfTh{NAg4Oi{J5%oQ<X@2FSRzYR>&5@1wwEl&DSn}x8aVaK;Qw;qnVeJRsPodm%!mE*6hg=jotYtUpysYeIhxz?=2$;%uaq|8H-IF^p7hlhk&q%l7a%6+b;V^Ij<sJS`hf=8F}lT>cRAgVtNM<o7{)+mr=JqeVI3l0qsI5a?*CI!6r_etNQ&idTxbGPvC?^aA4U{xSx4gg;qym>Pp@>#<R+xYT*=9-kPBw59jlc;sCCMcm;gzI<Y>7yQ*n$`3tN!%`RBt??c=|q{4J94EP5uqt4DD3>`JIvm`%bH(xI61!eip}btowXrRozZ;QW`vBfnB!#;qFZ^DZm&>WNj?CVx);ZUs=)aiLMUf^5@h?Y^6w=WE6)f5NHBt4c{F0Iid&x$VZ9wIgG6a2Xs8=ON~M<}ngGF!SAkZAu<yMXLOv!Uyl7bxJ|KV?@GLMDng|MtOQD(Q09C>a1xQnVhvG#MW`f0shDyYQM6=~_IU5o;eirf5>thj~rZLShnCMx!y=5esid#W-G9rJ|B^fHCTh+TTSmwFy!{4%}``FLNvh9}_7cn|)caactJB3cGq%vBbAf*GzgAX8JsS!<{)R&ex;s_RnD+-Bj%jO8CDF6(W2*Wf{6A(`paHBM2DtF}SDJzM6#JG)AGO&xej9r_0;uxy53(>iF4&shfn39m_1Q<xY!3EtE%5|}jC<;Y8ob0+XVZ<L}XQSv<sE+07SU0MCrQ#|qBdFoKIYIimcHhOdWn^57MWU_|$~QnNook{yyrB`=aIf|8C@%94PG<U<<9^s&hWp#^1q%(*ry5#sp6ea8G}cM0r!=~bsDxGWGiKK5650%`qV!-OJU8<w9bH7~LI6G%@D%dF$8H|Q!Ggu{=R<uq&2M4Jvx@JQcVVhRsxXHNa6Y~ON{^4<Es{nk(Kx+(N*kTwPnWuN(q*J&naR-XgP<P%!KyJ()Ws4$iU$0Fu`ElY*|1oal(sA1fbch5zE8g(T8=57e|_{}^$>rg8z$%w1&~5%AM?S;80BPjS8$|Q^&Bj8%-}PcDpTdI7IX1;U!$&+|5tjBmd(*<M+bB9%^QNu4($%&N}QuJGRPNc5E3b3VkstERq=H?FSNNE2McaH%#()>BbxtX>~uOE$s(~~9N8UV_F?ZI!q?m(yPf91*5O$7UI)kv&3AP>)e*%{0?}wR7;flLUjNs1aTtfQ;l~@wQ$5;b^>)x$h^Bilbw@Z-AS|JKH`GxSPJ>*K(3HUgJ#oN5PYpO=@xbkf$#f?d)4ga4XLE0Z2w<bRaPB7LPJg=Pg7f04t+muLTMNrcox=8sLcLe2a8d|eF9eH;L`&aL0YfRL1jAY)8=WMyp}*hRPvC*wx8@Gl;a|TmNNK6)%Nn_|{3)G?b<SuND725yY9VDSC5293Y+KXIg?2<VYeZ&Ut71M_{Xa=L6s=_(61#}|uHV(eDL#|wNcir=S5J|K>kdtG{j9^|dD6yq^UF8>>2?8KoW`X=Et|PDcP%4j9dHq8$ub&smINen$+&<lc+0q4`sD*lcU@h{=9+xClChHyArb)z%;J32D@jT!cTalt(Oo7e;e%HP;z)3Ya6&lL*@r(#t{ZfRmOi<F1duwdo`a~b((7Gp-MW0SVhKFkBB>^!+%#4c3wf4?O~L!^U#c8}N<OecnduJ(b$1-(^N3j@8zrZ2C?v1NHodNkz6hh_qE9c&JEHM;s5d7jlvWh7Cngi_jiLs@j>(wN%+YM;B*|E5G@1@WS%H`~^jiO`lyB!xcPO9aQ1x`WS9aDo<E&K17^ki86|~Ga)Wd~p%vX2W|60ZcmO?ly_?7(XwyLblmJ<eAsrRHIsjcLsmHj8LkhGE7t~FK;sid~5WSthVR+LsqA+2V0Co32$V4QAamDaY`cX#jVD=OV3gb&_~$5POzqBPEj)*||>EE=R_8aADZh>%=JI0_UXI2IfW$pcrAa1~Tv{<tF`?^)F;NhKWuR3#sdNP0ZI35jqZKt6%5O-E{DbQ~<a4u+E8fRP>&G^CtJ{%Cxoq@lslwzZR5$%SJ4ahGC!)F$#Up}!7ubR+j+i(?s%9ej~A-|>Xo)1GFbEKY+rn+gx3f`pdwr*p@z5_9sdk$QceO(k@<bixls`KH_u!5I2nb|Uya(HJSd--xEr91CkZR`)`pD@fR82oqRMs73()y$E2>^rw{3DJZ-^TTA+qi-}F60LB$*s6fMb_)wDDIlm{?Ev(U6N+pCUN{RZ?Qpjle)<8H?I++p?MjA&XiQ{aIe}cUs#E(|WXkv#V3^ANzIIloa>oo-JjqW;!Mm$A7W<Sfod^f|!IOp%rYA<_!qp@9><>X|_6W=FNy>{W_uFr#WpG~KM+yzM@Z9qT8vM4G2cN(30Iiz|<Fp4azE0$$J3=Dm68!}28Y@bBqfibG;f<mA3j&sRJ^r7jXO!<7m2#+!=tdBWoWdxmltaP~Pu>wE<lRy9<Ae0HD;b1HhiLx}&G(WIFjub%2*ahym^h+Cb6QhV=Pu`MX@?~HsXN@5~IF033PQe`FGSB&USzZ5qcF!EaDb34e-23?i7p1mq(k?{!i<pG6(4(#_l<32V?Yy60qn5(iA?rT^Jk#fI6Hfd(fFR7yZdEeB>hy})#c2uXU{v1_!4%f5_QixJ3|kAWuk$+>OCTBG!mH|i${2@}^L3KsGei*WW7Yk!wVEx)p7){>5m>bBt^{%tfGBmrA@ZfgC53*<s$E$mIOqz3vd)`w=^_BT<jO*?sha+M%jjbr-EO`iG0B#u&kx7_beDUwZ4P$UyAazk!~k$lSfRkf4muSAnn~DUzNPHkizF6UOZExSM|E)=2+ouyBnqR;$uwg^w7D#B{|#8l7Fk}9u?CZIQM{!In_0`TcCAp>FPB0#VB3RZHCG8i8JWBM_E*Rq;Dm6j(n=4Eu#ecsX(HUkvJY@ijn#E#!XiC9*m5BabVpjdugmvmCb>5VDfQ1#5%HSfe5_a3Cl8k14jp0Z)Sbw}S1RI8Y*PtlULgqz7TG4)vyA7;b)mB<7iW1azj$O1(Jc!ds1BUbMNM5wfDoTl?aj;%S`G-b)vbf$G=d(Lt#7^TK-JbB>rT`mDnKlL0W))*YjA>0DNyo|!U?LjIN#9)s}3#nHm!Xggfv>#@i(%%lmA);pp!eAghyN^Me0yYGr%@Sw8#v|-W`n%7iBF@u&8s<q5`nuo`6|R;d>UDcDpSvH}U|9QBGgAKYSLGyQ%`2s<ETC45Z$*gO~F7uLw74qj2$edv9u*#)AZKBU3f{=rqwcy|F_##O3}<aBfffUF*!blU2JuwuD!FYa16eMZvEXXBiv~SqCin=FysHC1n8Hc_)F<S0{*MU0u*9ZFU{#EvwPYayX=u+gkB2;ulUUNt<m}Ad_f|bl|RlQ_%2^JGOtBAQbBlw20AaH*QAP(?1f(5m3Sa!8F-ST=CzmWedZ|U2b56lYnAiubO3d2ojw2-E9LYPN@*f$9VE6xq{w^N>Nd&^N*?wFzUn@E97m+3!|T+R3n6#7zjAVPS);5asi5z93Fb=o`#kB7-HEy0Ok@-1bSbB&QLLx?ziZ%P}ttDy(a{3i5egF1l}`^Klkp*B^sA${5PnFE1t`<S1@bSzAfWgZ4ZX2+Q)bnb6lZuoo1_J9J0KxT%$uFIF1}LAZhwUbN>Tz&^o<o9^$uATZE&79xK#LuInA!1xQV#E+jJ8^@QL!bf8^lqwFv{4)V+7_*`{ez)oQsjz3wMkbT{nk^NvMNVFWQYfxkm<DVaT4G=G|oj0c#p3BzonE$#_RW3_7*%-vbA2gkdJ^oGOcjt2H9(Ke=GUh=6^n|ecGgs3r9fX3HJYd%%_o+_`B@ee^^^Rg>Z?>0qq}gN|^cd%&YrB*B%^z{;7rWE;;xdt48x=r~KiA<)Tw);m5RomfbPhtX=2NP9#Z0+di3T!y97*Dut`#9+5gXgxE^=8H1<P<mfRAoY$*(;57zFFH8~jLJlz2C!Du`Xvl)Q{$;sVQlIUpxt_hAQi3GddtuvmrMk<D0~)FOaiSh_?U3FQJzP$VX~J+=1JabysbBPb0lZ11Zq%x((vg4l((dUYbs2>#EZDix${1f0n|O7EZe(+XNIH4_%3{Nrm6{4I!r0K>PM*T1PAuvy0FTC{6smJb~7(IrYsw1?4iN;?2(TG5nswhHo)B+(lRWp0oH>VAGAdA&G7AY)vO{XH@e^9=vQQKCz-kwV=!wNO?jV)&<1h?>EZ&G*?-&)Lt>&v34~IE1j|YLN6A0MkrA!(RaK1EBO~G_CUqPW&-(Lv4oWHgXAhXBHW7EGumcC##L0$w};{U(vX$B*w7Fr2q{86x)W~mf2j&M9YTcV3c#YkEC`A4(p(x)l8|BSoZ!cDhVU_I^Gna&})D?sbsi9lPJPEa!+>+QPNO}A14F2!{1z35Fw`hIE3imM<!Z2$!Ohp!fMu4+px;98Y;B_fW$kDz42`&iNI*db3G;oBmh)Q;i>B{I&HPjB0!eNT4sLJ!Ys+d<e53T@Cr~OHN#MHri~7OPoY)_a71i=YJe4_v_jz)A%p;bG9+d_8WJRcRK$i5emwV}L`I543TY#%Pr#yJGHaaL3Yu4Sl^jt;p`vxow8e+Kn4&m82)F;~&hEk-5>{0(W```KcxXt@kn%gEmOW8L^G<gLG_TB181fWoztZ=>F;=57{A4Tn<W@q9nvpW)Vll(Dw52e))^jPqBY@5>E=~sFOk0B&a1SUs$h5deZfO4#Qj^9>iJsf|2Oxa!Sd#L7MDAV3Vuh_jAYDryopD&f6{CMJ$A&^Ryh3R*?H(6<lxeR;3>Q}^r+tiuaL%w@SkAO3OwH2HO;AS)KDVpIesyCRoyz{G&8?5QO$41XgF<YEE$!v4D;_00u?7+pPKoXm`mnAz<uTdgTsVI#H$p*Asvx@0U#1fyLQ!jdcm!n%98C_^zRFE~gP!|MXaw*f!zAEdRe?zMoyN2&;}OSi<4?%(8LWQg{E(vBy`03Y_n~VGM0XkDIwzUg+lGBqb)T$9I<rKb{6lZ{KeRwe;7O~CF$OObct5O8_<nQvu}Lfu5GQ4;#nMV{Iu$PvPlh-tJq{Hzhf%`H1{;ZC(SgPL07lSsqd;Hv9q2T)&b8jplU83;kSOQXp&r?I4dTzLNAW^T8uwR6fL9<e5%n2cpbT#osE4-J^#tPGkvZ(bg=hU*3jxO5YiJ(*%g+QTt?+-KVv`XpPCZCpRSzScsNhhJ4P$j_#HT_@i58@zC=-!V^%b<Zl)Q%-Y{DeJgP<K{1^>{BP=E4J3rC3*(|A5xgMlJ+<bGMMr!ax7j#~`WmM~ea;*$o@_Q-+GvDMG*&H=P(v9YBbY|xg8zY;$qN<Za`5V-qlsdSg>vsh`d*e}oX=;muP5NYsc{|<oPPromgn&V+eKV%k}Zo4d55UFO<;6tkg0)r|GveyicUA65<9^)Gb2Hx;nb~vyycSF?s;KqN-cz06l^U;UMb(o`))xebSE+AGQr<qklK5A1f=0crKb3|fP2@;8$z^{9(Oj~m))`|p=x<lGWtRUNOPiMfBPHCf{$*kU2%f0?go<378Qkq%|{1Zrj>}gR$O)VTRXD{MTg4@)pzHVyeYW?rrCmA}(?Ax>LwKp0{`XTzLZ=n)ft%F%DJ*!?tl8y3OEAT{y$9yPho-LK<Lx|;*h@+U$^#%1JrI0BzF1zx*#H<y13oXNg|C2?*MZqvSmSAhZ0}85x1g;S`+ZiI5PK>-@9QH=ll|u-7b~+7ldj-3g;5N?$C+KR;46EeRP?9B00cQs2YnM{(2|AZ&4P1rSCOCH;_xbW}#Kr<%#g@>BA$ZW(op*c7Q@2=x8SKA7q+XWfNHOP<)?(R#8GzHHl0AZ}c87P2A85J$H8c0LW~yWC776Gx;l4%w8lD?1>cyA***i3go#afFAv41moSl3Lq!E>X05594klC9)H21Cg0wa+?Q%x6K29sDRONfuo1qaSA0G#7^KC~~ev3qSo?hr#$Pa=>kkLZTzipk!$yCBJBtG_|*pmdf{jCNM!EdNc_RE{*};)zfPS|ny=(wD<S72;rk-A#*oe1&a6Mv6WvpgiHw<prM<Nwnjr^r)q$2FrOpH^}Q&xc%CmD;QhI<{?klH-18gWPYJ1z#}ZfE73n)x-hI|9fj$>QP0}OTTD19H7rz!Rsdii3X)h=4ylU9?mcTgi=KpuX))aNa6`!3nj4|#54b1vdWD|orepgh!DDwFU?>9CxNwC^cBL_6<)dW+5Q9V+U6hbFM-r%5aO&TQGwkMopyKS|xieIS;%4Z$tznWl!=;Khm@m2xRk&?g05Q-7F7-O*8i9u)j<-vBa&W<2JRqSS-poDwC(#T+kiC>tnKgt49qe*k6<QBRFL*`@A*gvV%*-JcpqCIR7*`90A3VLWp@d}bWcjaytx(8`0?VQFLE=)_S)srZX1=ycp=Zo$_OoD6P#eV8<(vMlRMQXhYyIG?Y^3OL)paFC+##$FWgQKC0M>HOaX|Y>`7Q>?3~<UUYbKjcEW+Dgl6xwJa5J4*3*BD?=54V^;lj8UaeEG=9G6H*V-S1M-$W?R+!O@Z{W`wxo4}*$K)y+_`vE1?J?+Fta+WWc4&VlaO0gVaYJY^|eFgJk$sugf^W12~RAZt`M()P5(_Bev1I6_d#u1$4kZld%V|Mk34NPbPbvo43PwChf)q67tb(esSSIRy)F+FsfI}u9a8MKA&C7o^b+00NRW>}^+3A&LRRXKnF$?uV#JbY*ga(^mLoD@EKbM{>rEYM-z;7T}vh>SU)YySvHK65zkr8bC9EjEKZ66X~#T1N2VswJKfThc!=p{WhFWxo}}L;5u7vd#~!@q#XRacM}Sb@($`10PGVrVh&#YoM|mO@~KzEk`E*1K^_hjRwf{O0D^7ao|jaVYi8yl)^5KO%EYoSq6}1IE2kIvMK2Q)4c@BjF)8LHEfWEV|mUYi&X2?V2bBx`%}${=)+uMY5s+$J2{L$^x9z@J>&Q*0+|~HGu>m?0HS+dMX@4lyzl<!;Xl7ke-JB?ewWj!+^kT+MX$<Al{JKf-e(_#>n(_vT3d*g`=<xm(vx*If1~By&RJSm$qm{DDH-}vkYJY+j3F(mQ5cDgvD~he<_`g(ZD<$&mSGOb)#t<Y&JGkeQaj;Ihvb8bTP2E<Nd5<q`2iy(U7vH9D5y4=7CdKPbM>>kSJg-q1+5EuWzHD#?ur4e%0-}6g#)cDeX(3Y3v(W!|F(-1J`J=d4B7+{k$mkhv8f2Ehk}LA)*34hEbkKhB`aSW{7HNf3I?3y8dw($T94q$jE>0y8Hw@pnxfpE5i@Ibgk|}emz5JKNFI2dxD8cnK^Kq5<hu{$Pup2=G@^c!CeEPn!&ruPju&DyX`#7T%z6k(dIDnmpA=<YZ(iy&LrAN81r;ju^=>hYz4LEtOz}Qv{U)kq_#<A#4(uZikY!89ko<`eB*NMG?U%2I0|SI}Tf<kkU$7~Qa3aU3N)AWy&`dn_p+fN!w<7%d2h6da)Wt4snh!V1auLmaXbLF^X;IFwyO?H`XKJfgmr__4Jhgd|5qJ>%UD1$+hIYIw=o7rl63y|4j`WmX>b}}T@}-Kq&vMj0;m|jO07bd!K|tQ16SmRz<UF)ka?;Jo>bIWLfCdxYeq|pWYDSQUIW6sXuFOXsg26j)a&`8N7*zbE{nH#2An`~=vxP)B$}^d~@OR3sVFlWcf&2hr<p_8FR!lmvq|@b}@IqegG=b7b;u%YR@|-iC>K1N|=@~0aU||Mk0lK4lV|)#YE&5ITGYy9kCo>|=&4a-0EV^+CH+CQUm`F|W8#orphq<kwSZhI~_U|9lC?#4IHm#-1K|s<?I@1S$Nld6GxE39Zg)r>NFD@in$DBnmqd41e!r^yXxfsEM+2fH7ZZ%|rE!}d(PY$MC%;Po^Fu5*l!X=_MJm71?D%qn8VpW8UYX*(R)~0*XY$m`uzHr<1qe;tHTg$uKEL=BYTN?+vlK_4HV8$YypG2H7$P$D2A@Is(nli%34=`MkJLR>+>MR$g+h)r>%CgzB<Zz2L36`M}G*;)uB24O_`sbvtdUy65+&|jE%3yZYDVJ{>k3LtoPpupwr`d(XvH-zk@DvEacK#KjrSNN-E}@el&It5FnREWufCbvkGsVdANa(>fzES+ri3)Dk8ar2)2e&B9>`1!Tj`B{<!^g%g?n94^OD`S3GH<>^EhrEji^pN0eV*S$IzuB`XXl-ah5^}R+vRxInpF#d_Jo|>Q)d(j4}dJ+hE=1}WBvP4S)H8L5~^erCZayR>rO(dC;&Ij0f3~JTZ+tRfHBc9sN;ZzN`1>SqW`Lu^S^-R#Q*G@1h+u<3b_=79@rj&iVqY`aH<AM-xNzV1O)*&9pVPN(4+v*Ie8#EFdAM6H1-F#==dpQP8^`1Mw9IcA}>S(T>vbOrEhNl$R(qqx)^)yO>hE1h~(ifMPF_Vi<{(XyHnX9fNk2sd$mpGMf|wRg>4kpQ8Y7gM32T~0q_|V>(`z|LEI}i*Y!Y(=r&q{%*s4sxX)2{9L;0sVqsRDr)){1>$4E)YfpY+$Gvq`lKii-#kI;pSnpj)2~kYLf{AR71)$B6zNETlputvE2F6;18L7e6&2V3`1Ano`8W)ZaJ>kh$^)~=iwg5BajoM4z@gCNq5q|U8%#3j^uQ2j8)pnLhwu_vQVaEVpv~q-6A1X<YnO?oHaHgjoQJ`0^z_Ld3OUv3~f<>#DCA+R>r0k{&V&%V=Tv}wK7X(#`Rff8=swmk>p@ppZ@z!M3gPDtZN;jM6hyw*`rEN#<R_vEL4)Y-tQj-?YM2Kf_{3hLQL;uoPkIM(j{M=M-x)NoPyb`S+@AxC&_M#^3kOBho|7A`L%JlDnI~34!5a3B`%F(6TU3ga=iJ)(nTK3J<=Uspf);A<Db_qflBAM4POBi3r-bqXeeS}$OF!Ey2u2kT_GKx52EI<dsj3VZ@s;=`!xaOyvv;yLEm>RM*Ar%PQ4Pfa%k4h5GgzNxD;`F!}4{Bz4RnVvy`Z7%9WW@(RAH^vdZLBzGshN;PwytQ_5(CmY4=yEFdo;uhi_k3qAH^^bA{3ez#7rU2vXn(0M#Y%f6=Js|fs13IP=2^-{9A0;&zdC@a<x19?4nTxtM17~`Gl!Nfd`_|0{X+U)1@HvbXn*+5Cr%f{^v2tOTC%9H{(i;T^UQmmFKbYHBV^#N_i~r_8qqXJdVefzR?KXF_k`ru42V)&(<Rlm3j8~F;B`>kwOwm5ay$=oGdaJolMR)0_(~xG|1`-vy0B|*x=A}e7f_lt(6XK(IoA6+bhX3$t8u1=za2F!fq0l(WmPa#`TMaM3UNc;&PIcM1J`jFc-Zg8ke(QlquH*Ujs^LL4o1OC^xXjkq#AM5%<Q`nkos@u9}WO**g?#ialDmdB!;vuoeLoCg$L!*$ku~PV}Tjqp_2IxkYY`P=lu<pL7CbHLmttWk+8Z6ofKS5nivSBX-Rp5T7}?QHqnnL!FUFF<^)lY2t4I1eH~X;xV1aQQGc*n%%Tt;`-7gXLf2}Ds7_2Yyk#ON?JZzsoo!n#I$1-$t}9rO49}`c1MgVx2KfERyr>cF4A5iC}q70y{#d!Pd`&UUIBQHr0x8LwOFE10Tvcc8)|ZeE4MPGK<fRy%?rU)Erve8S2YZJu=qJXnwRL3>-}L2F2(?d{EUG89pBj}Qd@+KoLL#~xbufjwxNJ!Bxer?q#z!t5{q>5a7iTI#L;fs9}L}FcrDw?jNGtODcR?%9duOdC)}#S3tzfZ@0ELSV~#yF67n$8qRK^*i}6$ztd;cfcTw5AFiGCW(cTUJjyTr4NZX%ucdf>G*HGTIyII_}U(@6*Za7UiLVV4H?tT(hv!p`vkgi6577s8N1u?Bgyu0F1T{x?$whCwl`T?@UB+Nlfc36X}b?OgW6XY||J|9IED=Bhz`+lZgLPx~f+i)ApwMt;0MdY$!L^eV2!;5(3{+3tn^}&#T@bc_$tyeMTg!hFu@1WWc7&wvOK|}@QOfuX7$2mC<ZAg266WH1Tqt9Se*D&|wJ=qwHLDGAjkg}Whw^h)D(Ca2SSnLw`zrAZJ21Nfrjr3vI+lE;b10FYRm0;W0sP$sZw};YdLfn`9mUl-EgwO~15|b*(?dN|WUhgr?fp1|GsfIs|5Z+seSM{BTK?>H_DgXwykr<fjIG1l0Vz1Snn?t;V@e9J$`22B&=Hr9cJCO#yaC}>gRFs_>R4u%EVS%JQPmpt2GMa25i(-i3hK{^Z^)cC?QQq)o#E}Tkgry=%z+%X#mkCgUk&P{;ClW%jO5Pzz5<J0_`T{RB3d84+l}VXeqVh)madsRzk9>Up`o*#T-;8T~N<t>6(hLiG5A7PWt<a!)&(CNRVot3HHpo!vra-#ebnmX%IEsgSogIK3@?5azgZD9pzzd)rGR@3-OxhR$yhT4*ATxcdHzK$4>Lecr*`?7-De@jP&ZBcx>*lF^tUb{d*H}KLb?AVa0*;&aT%hno!|QdtO~|9*m_}HUdve4Zgx~^lPe3O58YTvP;BkB`N|8BrOKt8`XW~0y>MVc+RvF?A2X@~yaNiIg=^4pF3#Lg|q*c9}8~zEU&4Zq?hBaxWC9O*PFk6AJwJrc@;eNm|`T+O%4;21fI-!=R>s7lz?8gZ;x^&dUnaNLHIZF;!Z`re5ujXPf0}@$iTpHKtPsaMqCqD-spc7g!U?7gIWR)i4tBB$GspAQL6YPw0gTOdTjYurDeje09mj02~DXo{7>u*jN;FBV*R5UEr^6d3AJ=WneW!AxO;O}1isb@loMroHEM{!_E_O7OtXd<ZqPZH_&0twi%GN`KDXNeMQfsqDrIr{m$6<a|mZ`pXHYegu<LL8o3ah-QK7{LF8C+$$jHgC_51y!OGn#r0U+z*rTalQ)?8C&2%=;+x;P8k)E$Y_eU(hGpEoo&AA3%iMI5p9>q>gA+;JDKJNS`9cK`p8oN;X|cjgjYX9zj>Qbt6PXRKg9bY5rg!J$TdY1V%}Fe9Di#sT%|)IpScg>-S$AF#9`ZU&S?6x&>!)@ZM&7%6c?xm6GXRL@Gmrpj6#Y|Y@>8c(xbnPEX5}PqN2vB!3pb{2%O80?t7JK-dDmid}@9Qv%j)wZfs?dFavRq<PEN>50IgAQN!mBU3nF8T~Z<ZFf*q0TqMi3p@hhX?cayh;t%-C<6fE60al1++^}QO0MCR@uteQ#M;bB_?3Y#<QtBn~J=;rCCN(}Mg13vNRP~71M=YBQ6Sj~BZRJzi=#0C8MWJ*}kQW;PThI!OZ0i_=J_E}k1$IvQLk<8rOQ=00aMR~8a9Y@r=&~6&=aA25!Xc*;=68XNgJS6DvY-%qxWBv>dk{`45E5Cp@{rt@f+&%@_zKBWBm!Vuc9-Tn0TrMR1wj+A)XFnbedTAQ<rOqiphCQ-)DJdr_+UKnZ6h@Al2Q>)4ASobd2f=S=taFH=^Z~PV?^pujWr*2dJB>=QYa{8-nO?lp$A`5qh2j!FQ!2IK#&ECi-3-3O@-WSvVD1<tajl~HwpbfOU(p_(bCRp!j@Z`kwkYBtzH+r?p(W`uO81_bJfbP5?|Td*=-;0{I+T|3`D*D=_&>fz+#JULF^hU<=|~A07eHx@Ln|6JT!zkU6oH<o&T?(G!gu>%5YqJ3DBYc3te>uMThUe4Ewv3F@)P!TR1qR2xkV(KriC|8^rpo&g34lNH@K8?_gFTsx{6|st`noTx#8+xHy8za$t{ye|i<7WTz7IqHNIeA<~$KZ^<;?%v`S^V3p_Uuj$oKjOpHcShD=t!f+PE8q6VnIjIRl`4*8h@N3oUuL_tgHMtQ_O!z9uP$TS^7v9GyMp5IVH?DIFdIYh=M$0s(8Ha8=e=9S-9em-&SBp&wyOi?su$d?!xam_mZhbHufE=3`=n>Q&_-fzU%>mC+Y_W3spwD-WK}O%$(=IJi@vVgvV-}3Fn;mHu{{r)5q0lK<e7I7s$RSJ10x}gk%J?;&e6$im2g6`Ti-(2CaGM?BG~no3;B&k902f#t|Dc5IwE1%8Gh_^;rynh{f-#~0*&rG@i+xRcQ4&Q#WpLZTd6(13uS<F!WMG#hB+u2F{f}R|#jJi0^?g_UmUtr?6w9>W5|_y(8p0HHr|K@tv1J0oLdR?@tKP{XFF>-nlriMAWcRMp1&8s!$yZtq?pZi^4AF1kR0}g5u@ch#^lU((GF_E>eI-WVELsX@?z#h>8QD}rE+wh^HO*HIjvrWa^u>*5U_?LT&lD{d1Ea?k@S|3Sjr<#SXF!I$l%hZe)O|dJ^}wq+C>ZHDp21i#APn?a0y4H?-YqE&+<X!O!i%1$pl#GA1|w%gU?9RJCg;wtGh+DA7*&A~!uf*5VSg8b*l4{W$yU$B^oM0It#B??8%I*r1{v=x&eEC1bkvwGYhT{ZktgS59&nJXlNN_XD0^+G<>Sge&YJZ!jag3ar7mDH`!pPepC3}2PH82-u_whIsY$dMOsklkxok*V`+WE(vI|rrqbI0C#o#ry#cXbVzu}sQMQD3snrt}l$zKTXCtal)&Blqy1i_;r{^+%(Y#xM>_EGewF{G3b6|F>cCJeB!vPh|;yn|RHF<EXw<9sJQj@X+KZ1!HGLi_%fKquiPs>Ag^6DOvOfU0PEb<tcSjAr6vR-QC(@@CLm=uN``dSKc=Z*Hj*v_^B(JEiG7R^6xO3V}_9chBS;VC#=p11sH6>^oPc!#|x}GQR%kvA}+hO)rgfqhQwxRW2BUEE|BwEj3TM#{YMVt#Q)yM<jIgljJkm1*Zvvpf3e_5={%p#*fo;(#Zo!=IQ9*cq)UAY*LMP@To!5HQ10fYNi~TAKsd^W|5zuzdCo=HSQoSNgKtS$AJtxjXX7994SlAIOfYF1$6<t#cJ(ih~7yyYA&R>T`O-wgvN|XAa!cF@~tq40&}&I$$?e}a#l4YL2YO5c=<y+dKBUF16bxT?`fe($Q}^ml%ym7{dNNTsA0yxkm10-GhEAJVnWWHm<sc28aqI+RxhB+{2GM1aBLp~ux@&F7R+#^;T~h(i=09Ccrw^Vk%hxwvvzZBGGV-{%kqJkmTM2%$|>N%<#Lx{@Fwd3z5({fg2fCDuhd&xASecBBppu7OCit34nTo3r7?In5$^>!H`|zRl2EAUq%H$SwFjX^(f@WzS+?+5n`o}KeL$rm@}6uVyBrQ%!sx8YQKe<`#*T#Ep1}c2zX0<&8FpAmsIY4YPpM{Eid@&`Msp6Pg>}>IlkgA(LE}Uo!We@zl20Sa3;T)IN5YW06a+D1d6AohfpuzYvCk*;4OS*c@UJk1>FQJjrUAmq#0iFH6f8zGvej80iS>nrPwN`*(klS5?rKZTo6)?`;GDETzY!qPIxv9yf{YLd@}pb+C)MiPR_o3U>n*X1Fd~VGjq1gi37mE!@T@l-6FB5I$R(hyKrg5P<Sq|`H)xdm?Weun2W!O&GRq=-798>%SD3VF>ywj#+fK*2Mm`$c^KieqHsOFn3~N;8Yn6}3Lm;<cI(^gn2gylB`g0Z>xlr)FUq~=8dT<GATzZ#nCqLE&2MW;-{Ex49hH0Q$OU~jMaGxjE)cOHH9J=tP^m|5gSrUoXXMhor6J^H$k1EnDL{cT==~%;U1Nlq4_n*?RE+a0u>V@2>RY9ec%YHvBKGDLXHe0fJ1tw)Q6PCC)D@<9&*Tj#ij%y+k_#(3o%i&T9nArAk{%@?H1gRJ#ncIVOc<yL_49xKACR%p-<S<yKLDf8eS<;GUtnl<9IZ%zOaZCr}U~3!IM8;00K=r<@8qK7XTuq_tZ1FsU!L;9^;Tt94@vf_!jb4Jak9XQ{7p^*2mHZuzBW*or(v}pi5w&W&Pr<{Ju^=NCNIMI^jxS!UEq4H0U6swiSsu0nyP^;?aiq65N5`l3Gu^w;v7dk?Q)Gh}5l5z!yTj<y-xFBu_fOYWUjcZcB)?P;67fd_#*@2!7(q^64<hiqDfyqBfhu5L8ZZm4tBi|Kh4RvS153E}o^FcZceTJutd{Vc>Ixf4@U`n0WKwl6Bp43Cr>4eqlg#?Y+UbXPrZuMCEs-w#lhF#mfyz`X<cszovx#tneLte1=%7o&{Y^yp(X=l+XRrpF2o?h)^i^G&>-7VUeG2>&Ua3&t@R>tgein=>HSowogeOwF6&zHJ_v_b&O>L^X<N*cn6|I41@M^4-3nQRlaFb_HRmqzH4$;c*TsYL^X3z=akh%a+!3{avRbd0o4>LQQuBec6nslzfaLF8Dc+b?Ee+Oz%uZVCG7vr8~qy~Hhap$RA3G3wIggw3O-7WuyAB;}r^I$Je6mw_53=ND(y!mv>U?3F`p~N93(>SzsY<<OZROZijud>c0B|+14O6F^^fST6DT=nUcO2IHDb+)gAD9nI|fWlw|>w`I97!lmi{&JA3Nw#wc+27feVr@Q9a@Bge3k*p}MZdA(w?azpQmL_Y^pN<Z%VyZhzcoj=0bFE7==MyOfq~Exvcg?(boSdN9ntSCPwBfOx(c!#G2w}0b6Xm@#B8(R&o8F5&vF9O5fp$j$-T)n!<naONYb=uXB6f7ULqgfQv6_O%@K(|quJ|BM2wek$=B==Kvf|-T%P~r7uY(Q9JNT8vtuXk7%Vc-SAz9FXsr@RC~$*wlm0Y|0>r`1*3nhvz+0$O%}{;Y@wuSl+MCKrN=P6)&jUei2lEw@A9GcsnVvgM`1Ju*qDW#xZ_&EL<|szcnR@!rm$tmlPb5|qm(>1~$hb*HO^yn4IW|%hbARWT9oHtnffId&TBST+3l{P3Z0~~jcU3NZbkpVcX}BTAxP+2D;MJ$2H2pHXb%<#2$JVj$6pqMrrH_tQ4TonrrvtUsH&y;PU%;D7VXk`zSLtlf;fjCsk{JzRDJl-N<gDGHCqJVqQz*Qv42Od4Es3Hq=$-r!)E17QdC2O4{2wBcvi2t$HQ)@D*JP6?v5_sbJw5rKU@t~C@x`!<=>rya8qA}uA9K#ai9GFM%ZDY~z0|yQ#k$$AcLYT(DZ;y99mASezMWQ5bxCQxzFvxL5zQG(<WICq^4!PZ1ZhFRl?+j!{Rbmk=ZxWz^SKZijPu0eEFzK3`6?s=dh}vJ0xBC(CxT1Az@G#y!`LsH*}(^Qf)8@zIBII|4GKuOC-`1U#;Gu-`2!+a{Q-FwI2}CS#~j#+^lOCUGFKb=bNxF#ga><Afp~Mfx2IqWrtc~O0D8*%Tj2@;A)Ab}NJc9-K`SZ>^JmB#ZgGfN3$+dN4D=`9I-}LRtdTj38NdNp9IhEJ_wy@Uq)$O+p!sa<e=Js4&snQ~Gnaj1f6@1P<0f9plNQm7m#petu%RM!)&MWXf@$&R6Pc|v;m12WdDtfBZ%daSrXtc-XvM48qR*CtIq4bMqGNhgc-9d}tZ4xm3Xvkh{CQf3GXM=tfBQ*5OSnSu5><fv9?&vHhH8>q(c$(M-vyN*p<43XjC4yfIA8q65XU0cQguT2ZdhSw20DSxoXti`AJTIO90oAlYJebfiRBy8jg5k6Zj(w!6$t~a#TJf41ohdBkTm{mE9mBZ;y4k6rLHA{uPvJ6H=lEi$OPBqj^(JY)qLp~)!;ctfhxdwJg#JFJ<Khb)H@IjbK8N^nB6y#Ram$B)LJ68?gy4=EGFT@xMZp)?o&0AX<jJ+)@H`)A=E}Lzm%6VME|DkC8A0)Jm*_2{9a}~v0fF$lLl*X`zlH&6YRgAF{=j&nO>WG%uCmcWl$~^v4F0OVz&xobvpD9L|V>{<w{=XisP<2o|0hxpi8FPa-c#cs#@b*TJ5;xht}FWj3XHaF5~qto&P7PU_1g;vFMqh=Up*B9}T-S?NS8K9QjJJ!3=$<8KH)dN_mt$R$yT2G>|xK;B>T`oK(t<^Fxr*dn&JwOOM2qcqLn8p`ikPu^8xju%xLdA7L1fC<|TPfL-W92lh%6)#GwjGN2^b`$ZlQ67{!kYMdT*)<dut5`QO?9}+h{BALko3l>sG%{}kLa?5;8<dZ^-W#j6ok=^j+Y~E3B2Q8T*SYW~*{CNYexro6dVzN9XOtdv|Zezjo2+I_B34XqeM<h09eBvn0#WMoJk`P`<n{~Bh51WPLL@!g!-qYrb)>k?Rk|LPW*t;e?fJ+HlrR-dERE3DYQpk^24FzA1mv>udb*snIUc(~D?%hYk+t4EWsAk=uv_d@^q2g99VqM}X?DV^#{^CJntcRSGt1tc3zx~1iceQkGR!bW!E=eJ;OU>>tiTk1gy(Ja<RTN;A$?~^r9_!+Bx*RKPJGZ9VI{1v#?|ixOfttYS4qVr)(_BHEfaqmg7bKri0CdSW7QL$JYR<hjZMrx>D8mUl84=AV*=QntNqdhZCFByZ%uxdhn2ikm*9D%BaK@lw$wZvVok=4)5g<BQ3~$+ZJq@k1>LHQl3gi~RPm>7~fse$r`n!TkL4%LBKZtcoE>FF>qY`khn|Tr49M>VlDF93GCaMo=3>l2MI{qO?Pj3|eukh2cEIQ&MI5(O7x^DsDUq*gRWb0B{i%SZ?$5rX!n$AE-L-a#-p=9Av3oixgQ!omoC~~*!TI4VoA)P1k8j4pwDQfvJG_Jg%q=)^tB77FQeDY4jfl}H!=y$MrFU$;MwFg|XXYk-ay<RY+7M(KvCkg6_1SIoiA4gHj+8{wOMj>6l<%a~D>Nn<G`hTvXvC`k{Z2-2WYAjE!vC6}MySy;Ikc9LQj<0;VH&~k~IHt4+Dv$doCC2cw<*uG1&T)BH8EE6rPka1~W5oy_8BuugM7MZ6s%hqRhx1dE>eo#Djn+Lnk3VMFR!{LE;u&8`jx(!Z-%Wm^u}}QSYw%QXQp1Q0>K2y1NcUz2vsdRlnf=t^w1=oA#AK(B9wvLJS%M!Sv6G?N-X~)WP$uYu5e?LRYqiYe4FRp#aFLi`eD{P?mk69YKSb820AM$~Rd{590qCKO*yGozG{bbi2+xd7Xk>&(9HMRB0?_2NhTI1O(!I7r<sPGha;j`_mB-?m0lW#AC77tAlz9342W{maR3-CU@ud28SzgG42n72&qn2zqqh!okLfyuNDh>h%-$S7!AV`Ox3Q6jcYT;+m;!p1j3VyMXO;7jNG=YZi;NO%!Zf|2%tK*%nhcBzqGZG#n&0sMdDdY2yqFn)Xr&hk#s@Ht(2v{gY!^f8WRReOcRBY2lD5LJnMF}De8B?^o_4upf<&z;N!A3{Y+^u>t6J&R_ZwoZxCZv%i@91Ye)Tr#E<Nq4cCmQ0USmH}8YH&)ra<c06N97_7kZ(#XU7wykXWCm6tTs1$i(Z2!nQB-gXN{MPRC4wPUPj>l|Aj$n97-i%bT$g`loZod?FieF`XYS{Z#$M}x8zlEO@gBOfUr)BsZNU6seD%TL&W1jpkD@y=oDa9uSJzI5Q2)6a)Pyt7blciQI94GX%JHGGw2E!$_BVmARCXOQk?Olfq=w{?Y=#2#;!{{)HY_Edy+nZOR?l8iE|=Cl=t{znk%XBs;+X0hGSjTG8$taWe7o*wGSs;y{K)PNgHhEc|$V3fRLChgJ@;DW$W5;985*dBHmQ3kg7r_RBdBtAR~3{e^TCMIy6pVXte!Qq9ao36WOF$fvN*`MQTwq)INaode&H#sK>%robYR|Sz(a*vQa{>a^O^LmcIySl1mTGr6|ST<UmB-4KxiiJDk9bApH*7CIR!$;5946Z!IL^i3;a><RH8i#nn(Mghobk@PPDs!u#7ATyVsmE%`j;pRc3v$zMGf$OZ03$WpbJrLZbyqRt}4TiCa&G&2!GDN9HQ2E^Q`!)m*8AVNR1!YbmpF#uB(Fgv1|jj^FBJ!WK^iq-|A)f;HbgI%kP0m<q#;ZbiA<E?r~Dj6RPRa9dpOHtOKO+puP=Y*UhWZLe5vUSV=tB9C>8jzSp#C^Nv6F5br_F(jLi@6`UF{WdFg&jNBSnN{?==~Y1@`@Ii1b;^u>QkDi+Rc!z0W8ebT=k>kL|7=hD4Y3ZHzs8$?956=@wNmU(SMh5O9KC6Ff&-)y0=k4jJe=K_UhgJZbXy2AvneqhU?v2G&r$IctL9f_z8o2Xz3Kmbj(*>CT#!^Io#@s2l#*yi^>gQ!2W#1x>%QtKQ^=+)T7vHKl@xmi(qI_ku!{kKhdJOL!=lswTe)uX{75^J>UVA<L?97i|2mpSSX#?i0Sm?)|vfaW_htQv=yss7)j$auWlhI5P<hi2h}LAalj^v0WN!VQbzjJD?f5I|N9DhY}u9cSJ%O00>|9U&xd;1y1ok{51d075i->`v!SVsb{*RUq|LU$t1?!eoCdY{38tjFkBN|T<{i0?B|`dpu1=`Lu%1(mor}c8o&{F&JQo&?2g6ztuOs-tSWW^ssNs#VHLa;Klri+}c)nL@b08y@zdq1kL^$EpD4*V1T|kpN(CTND^_OIZ`+96R@HOJoD;juh>}$#Ph$E5V4wh>$tG>nqMmxnaw?3;xD1<ylcU~d%JO1HkCD&xETX9OXx?dr~3~-&%LcvY_dHV}G(9$xTHH~a#W$Y8+9?6e@7HF{P1>nuCYeRvyF;MA*COQMhkAnjcMy*e!MZljfOhh<PHz^PA*U>&$uDW_I=rsIs<F6(Fk%{TD;E?#+N?}`H86&@7sxwF!L#6Z}0unfJJV0ytCRD05`n#_`^lDK)k3hDWTiuk55H;B2;C#F`X5g+gP#h<J;8&_W19-;@ihULUGU7+V1yI{e3LplWMo)nyTAD99ozkI$)Rs3VW>>vjUjDH1h>{76M9ONOZvh?!>-8u(SxK^Y$(W9z?t<U?QDhH|LJ&2npnFv#*dU;*qpwTD&Zk?p&_&^$BW?y?iFXi)v8&5T%!l8Xotg4-M#@?6$#l4+n|8h9KJ}~+nD<CIkZU#sW9vfJVA@oIJ4B4z_(U|GA@{nTFpuVd5p6k1)rc?<g3E)aTEK4*f}ewt1{OY&zFS9;k{Hn`|AXYfv)tTiFzlw@iAJPvfwq3-?*u8`^v1PG$@1~qUtYv*7R6grQ0h^rFE4<CO4N+&G-vSj;MEl6>q`M@S#w*>m=n}n&^r~y5yMCz-mVp^>ha@A{*$$Y&UfcA?W9C8kZ0!7JTo_qxtAJ-T+YXo>Mp~|_TcQtS${>FM`)l~VF97-ngzv8O9xZ}G+itJhe(XVM5w2@?kfO0;;t+?#Y&WWL@puR5c=vkB%YwTitx={)Tr<FIWKp=vhh?me8|`RFhXhM2t|F)!E-B8Q!IUAW<QDGrtBwd^^+k^x2bK3sHwt=R=^gKgf@txe~~X%xy^_hgQZtj(Zqi=yHZf!k9YBW6wlAMB2wJm0Sbu~$+cNTbqK&pz{_o&VpoHr=Uu1+!RAaamuhGbjgv4;z<!k-c0Khn?RM3u9k!lDg!8mTOn@q=_}a;_5IuLs0dX*Rq&_2`LBZ*I9$DGNs-VyLCzP*U`6=^Dws?;KlugC|JteX)2a}cbs#j}lMB}yP_cW2tl*GiBEIIS=Hg{AF3Hq~vHg{t_t#Q6@#}7B2(?6<3zK_#Qg45a5V?x1jh5b}MoC~0WLR<Af+xQ9CxZ+PANr-EhJH!gUc6}d%Y|T-5W&83^JZ!I4hPJU=6o(a)?;;-`h3Hb-;7{R9nobvRAJ4#|T{^>1e5y9o)k0rq4NKZtp|4_x+xEqQN6hNkdRGx`SgDZJ(8kLVsjZ+xNjsNM)*9_Tx4<Luxu}JI|JN9^su~NTP`EpMR(<q0N601X5z8~8X}v0<0U5MqijFd0UX&G5;_Vwc5zQ^`&eJiRU1$^QO_AWJqigh|@#U~UU>KsnPUr~O8V4zSxVeDW%<a=t-R~{tF_##_QQ4X!qSs%hzzSXZerT>+dz=pf$>hn2qW*ltX~<72YTdI3;WekX^l$KC^cy}m*3E`q0+WecYeMKOe0ksSNt}iytXtD^8Q=dhT2#F=yhecJzL8iZ%1wWX$#8n0NQ*mTG7=I_V(f#oceOuQS;Qi*>q{n-bH{@==zl@yxKA3e1pq}sF<mFrGf8u!twiujCb)<oa>fI+@~<5yyu@W$J6?5_ZQa%&ldTHX;y$sib27qwYj%6`Ed{fyr92D2IcL+fWDxWOUo5gI(F$*rq2dW++8dwvRVomU_u;Ey5fS@p``$7JXudzw#LgQ3*|32cKX)N&L^PU{17PIhGSxyXFgtEl^Uu2@3XCw?M<fkcbA&I-frNX$x|QITyY%Syg0<K3hnc%IG#^j_|MY+)tasJ8lV+Y7Y_)psvi$3yPLSg;;)p0s@$VHMh>}l?pfnl@%4wti9j$>`ToSi21^mszsY<&PaN9w2)!>m)VU1*SfW@_PWAfyXkN>29W;0Irx~-`9j>pI&J)6@S!rJ`g1oFg}Ot13-#uKXe6}zs<o58Nxtth~5iJbjd6#;~Dm4M~LV8(f&oDnTxN9#P|>5LoYiYb%oB>uP_jw#SM$Fb>b3t!3vKb_Aq)BQnGA}7a_5tB{9m%ykamRy7e*nRpWx`qrVyAfl(0V|{AwSpj&Y=UD<9u{9$zyNBs2eBL<EXo#85x{SNC-<VtKWG-ps!meo^nJPF8&5QO414w=XbCQmgzM~0XNre8EhM275*?(cq4)lTK-io-qH7*m-T7lAV?NN>p@&$!IXX3X48%(u8fF9CGK=+rZX(#_F$h&RR!kJ$;u;(pQagvA&z<UZB~GuNyI~T#p=zZt7E`5Y7~pR^58ct0cM~{ytyUe5lBispJR?itEgUQo3S`D1yk3ed;pspf1b`<t=FhawyKBJ5dA9$H9qud;+bZRx2n+FF&6}hz+@+|6`^yFhp$NB6Am%<OLg&|(2OVrwJRdN(%c{*n8fJ`mX$>;G(0B?(ax5BWchk0ci{CbHc>a)woDy|*bjp1Qhfvjwyma4s=<g?=3Wtrj;9oLhki}+9sbI!XR%$U4^hP_N;3AZK(=_MfOj|fMLtmnRndU3eZ*Af<UT<!A3J`%1s!8TsXh`%VxcuZAuPg&4x$+pC+v@l_^ZZaVlxzg1!-H6kh<WhOq`FNBB!D(#abE}RrAKGY{}2A_??hQ4bVXJINF@@)il2cG#BlQgpSo~78j+C(*|!68X$=g(q-f68)tqq;)SMDxwwgZ9Y=OsH)7J?>!9NDB0Xn+OTkeNO%6_dKdpMw`<CLO)`mRqC_Noil_!C5gYf)=hP_1@G)XR4VhKMnHYSBiOJ1NZ@gvQ#4gD#nUS^{izqzu4u2|C`?Bq{v&2|k9ut&jj$?*Bq#G9cj4?>44frrm|J?Yp|l>o@JWs${M(qg|+UnGJ^a>n*ClV)V3hV|1fjCzH4ZaRTBh2TL(uQ2j9tgffhx-@H*AbwLRgBS^8M34z9`XbN0e(|^^fhkKC*Z0`UYs>Bf`k)E0OiuK!!#^m-<EP+dAn2q`V@j%5~5E1cd+W(^2OD(ZZ?FS<)NjTf>+W^z`3ofCA6$rN;)GrMuSupfznde4K;=c(E*N3D^VKw_m2O!J_uJ^(Lw<oKRRTiv}Rg4}B6$$+5OZGb!FQUQtoi!3ZqaVV~DrY4FbURxCeJZX3V$H$7iJ$`6nl2=W>Ac`0F<^=?*@r=f#vA7Qs~6SVs_Zr<owx^KTu|}l8tTerXAEi>u<|>|<q<ayGzkHWi_$^gX+p5^tMt=cd+2BZb+>*ll{sp+#or+q*F%u>A+RvM;!$j*kF_uX&_x@;Kn-yP>*-RQ2)q|L7fII5qoH*qqx!MMx<Xr@Q4<p&7s`8af&-KR0RHi%@Z}GwEOw~}P~iw3E71c?#U6a|?z(6*+?SvZpgB(`d2DHT=MLoOQ-3sgfX9qfI%oY7_hpwV^^;<?Z7DCArQ5FbRPHpMgfAqp-EyVS5(;~ea=NbG*zX6tKXz{vg*A1O#izQuvM@tpTVKS8mP)k5+hdv7X%jV(xx}oM<P6kOQQRg1IIYR-&EV!^`L^gfc-V)q6QZsL8c+)OH?anF8PJa);!x;?64q`9ZS^(qHma&`wcVkeD@;*vTm5my`<baGD57-kHVRrDmk8ecVHNG>+kmm!*VO_)^gdSamDjmO_|)v2pOh!>+|7i{WN#-p1P2Ft(CcunVw&h9bx;5*1=5&CzRdzpBjPbCY-$iEgCx{q6GEHc^{wPgt89F2wLvfGRjW6irj~`JS(X%}reK2bXO%FC`^GJRK;p$&gXfD-MSr-X0zWaI37=;!!P1C6ibJ-co6_+X$15kJRb_0-`G33tx5cCIfB&06M*x2cO?DkHeB3<kBq?;HPHQ`F1#3M)NsP#!s~$8C2S5pK*Ev4Tmn|v|d_mQq+(1VN+-$^#xo~GYkMdmXn$jlIun~+wM9&p=87pAxvrU3S<?1VA-5`wERBP3@GLQ3Ot5;PI`*G4v;Lut}W<rDJxr`tUA3*hjJU%4XH?fRiowDFG^hQa*kW58=kqld!$$BRF7HNIcSFK#fmjoXuLUg7uvu>jXZw1jqZ%MVud5#K%0$lWQk$*$$V3;B#05+`IhzjP<d1ZSxxL@Rt=tUA5cS86R{P`Y+=(;G}w|=^YD@I{)wK)uS6SE#3eUL=^eVqmJuHfk}WKfo-%Rid#I)#D2LHu<9@2f*i2Dr9k{n?xWSd;R{OiX$|Hg_+RKm@oF<2i6TB2DE8qcmyjO!Xcrz)mo=r7m8mWN@o+n2oo*X1cb!hoN)kws6&1NZ~ErZgP$oKFU)Vb5h4CQH)|$UHmxWXYP~HdyY<NePeGci2<^IpQ;F@^kX3Z)&3^osrW$_twxI^_A9iL7}E_;K+<rKW0+28oDgod+$Lfit*92Lt!MOc$f@MxA%qv*q054?1IQ@T?sooPqt_FzX4{NJZOKBT>UvIZ#ri#T2K9|h&4sbhISQxUa8C7XY9=e`Q0o^HET%ywVW9uv3AF&P6T7CQl1G@S*}4*d@>oE{uBHr<n12Znxq69eBXqYB+Ic6D=y-v$J;+B{M}dRY`^2a<PUi`<ip7=wdd2Sr>Li$lyAvGD@Am#XNkU;h@BHkJK1}8wfOHYx8cFIk0K4}3u?u0;0xkWEIEE%z2`ECr0XARbWewA;lh1>>6==Qc{ZnW8v+%QcM`3Nt$-Z-|mAKxrg_svs*;)A=OXE40>8qp&m$j}I{Zh_js}j_v+tH;s({sOYV}@q41jY(XSko=!*sHo0)Dgqo7%qtkp`0@{yxU$l*7a-)3U^95Br&@&n~>UBKbs&|xrKX;E}`C3TYw2~#h(X4fBn_b97U^damW0Y9=L(D{lF<lfjUd>ELgM<*gb+hvQegwy1?>LPmiCY-mK|!FuCE$80qo3=1OAbQ`hyYb*|!7c$YVCdw+{g&97*VG*<jO1vgHL1Tmofgz}Q~GuF#&gzd!DY?rt&6brbcjM5>S_}p_cvIDH9<k=QTpfm<pM9?JzM%@?=t26M<kdM?=u}f&*Aflx)svzrMP_gPd5W|ooxWwG<hg$z!ls2rK5L0Q+_5gX6M|izS8Ih0uBZeZmEdH1i2C?~DkW?B=Bw|EK@%x$Ih4pU$BbFCY&6*s}IM(bRF;vO9lf^=nW6ljrX=lj8EJ=aUl+aQ^Ba!q9?oCm44>T?=LoXO(l)v}4Jor50Jmy0!;4_))l>cOV`1L8P#(4K;cTv2(21;k1)rcw76bvF02;OB=LKY~O<O*biM}4GbBPA+;dDjJrK;PZS*^|Q64}D#)!0*o4Bsg7KLyLrmZbvA*zN7#~#Bg&M;OAIkLDvkw1siKiA&U@J(Gq}}MPPmk2ND+bR0{w-|J4UO3On#-BZdP!6KkyKqQqK#G6G8gn7NYj_y{FLQP|1#Z2aQk%&focZHGt>x`dcDnxHPLU(H6X%qXY@!}ZvQJ;+~bjiRpahN6b{r0-D=V2Flem&rinm7!<z%iL0yybH*W^i*J%N6SnfR$*rtz{M}pN#(udx|(poJa6ay=pboe5(xX|p&oY*Uu-;yctC+52aElH1$PZI!=`lybU<0TQ<xEb1V*d^&$Z^THTP>WQ#Em8RpaCcEN+WwTDht}vhlGe7?f#NR^!8LGzn4gRNIQb5r#Wwu0Hfh?-gPfwa=4qdzxa8?PBEV*eX@Pcr8#>EW+;3>(nJ^Jd;~a+pJN|$l@f??iLAB6ql^3JwUz<+C&jg5Guq;%rt`g_)f3}Nvno{km%VcteWQPd*~EUp+ckKZ9s@<5_n#&STLjd#D$ynAu#oJ4T1St>x`6FtuR%=3ktJEk|1Jk>hW~J9yD2Z4rS7WlDx1rwS4DSQP^+;<!U&3K##69OQb@wF5dwlH9)QVCIhK}icBc%>Tu&Lyf}2(kzX5UYV8q~XGJ9B0vmSe)NS}a_fZ+@?3jDq75#3|XFkn`ylMeOpZtji#cD2}-$J79s!<mGJLc0C$4{6Oq1|1>iCivTHu@!*Hl}F4UF?gBX_ud@sO!n5^}|}hRE49Hx-t%6#qXM(GWT-AXm$$S%Pu}f`B4c|M4)zpKe%k&>M>bZhaKvQ<<>5Q#vD#{&V?v}qr`jCk}{}$q-s!jz0J*iRN9;He~JSL07i$sA+k$zZL4OHYi;f1VZ4c_cOel3X!X_sm!=U-b#917L-4^vB}z~hkB5)NTmnv)LWle(82N4?L2fXzJP0FIZZgu}1Tb^u?GzQaZK5kgL%l*!O<*B-Eq}Cl8)EGi0^E37u7NGbe98pw2$>cipF1Y4s_X=iHXi-frX}PzT`2;kJ6M|vE<<=hSTP8e0#!HJ!^f%0^caLXlb|ca4rE%H<+x5LP{#u8#D2o(Bb47kJbIwDKl|(KMtrZ5#rsSYGheD;$3>?XO64+Dx=bsRsW^7RqE@8L`G~^8jU!0$rvv$Wjc&G&LY4qpIq=OvJVXXB37*O;p3r%`(Teu$eqW$>*u1qE<}s?ydvJ^g<J)$8@1Ob00Un?iV=0u_t^A4i@f@^(ejH2kI~Z@bx8hzsP&tXUKbVwc44H0;IBhxjUrfKV6VQ51QLtW9@jxXn!-?e&9~f??>7*q+07N7%VB#Kel?sf8zD|Ww#Csa?sw`=CN9>LZuVRR2nvvs?^-PvBk;Yah+@?g;{IbeVMT=OOE!(@Ph4H<1am70iSqEP0-$GgOMx7F?6WsLSu>7vJLC3&q`nENb3^0p+RgK6#;#u_S2abfvcpdbetz}?;NrB3}vIHN1g4XfaID<yh(NU;PEwJcFfy>k~h!Fz9TQYYnYq7JCtqlCIt~s$b^e==lIv{hQI+kVfusjg%7H1$PO1`Kpiqyg*_MR;0?uNvKz(NSPy@^O^;kXttOma|5NJqG#G$fW%HqitPUsIljL*cm>70Zx+luAG#q#(m41h$x>rTZ5G;yV9>=lDb9s!56ZYMDAV^mftJp*5uV%eH+NuSi85AG+%;4;1VrWUtu6wmWRbO~tjlSt}g_lHx0DGJM@?Fz_ki9|6m;aV~C(r6%JKq9RoGjxvE56yC;8q(_CE9qS;Us@?&TaY#7RjW~c!92u++<YAmv_X{{)XRbgrsrw7D|8f_!Q}!&f?ZsYAB^JV*E7|;@pHVe_Xp505{dw{Tv6}AD(yL+(nX#i@{!ElVbb-pL%d(t`BK;Ue(H(|nMQR+A&5dZ3qX{OxiYsAsKmuA7(-pT$7Le4*D;=K7z@~H%n)KbJ>pfRp(CHtE8fY46Sq&??eav8KIKW1pm%>ZgV04Pi@>3AHcHtg{a_#VRWEB*Y`a;nppAk<}@v_tE(EruO{Q+Trrp28P4%Viy!)=Aq*D<+_m`s{N^A0<xiW~?WX{i%l@~(3WE{KvOD$_ITq~7RQ#);2~dbnZT4nAC`<WLh0MfWpOlTRXTDLozt;c3<teqnR?D8HlB(cPgNC@&2?+Op3bf=eh8vjpVM2QHC*z+2ds;VL(g=WEdo2dsS1+_nsGyz!L~an?Kw$YS>OTX8k{#L2J3*1dW1fFvJs0cpSRX{_jqXW~dQq`H2{u%x+yKL{JLluvFasMMfTxkHu6!qS6q-y)Sv`j{$VmKX}(w&I<hmXeKpbJMqfZ77=*U#o6EAA=<qsY{##oQ;Y0eod(J?%U}iFS8T6X%5APnyX=jp}Qb}cgep!?C&r;bOsVnD#GKH$o8@Pz!Vow7HPyNZty#bD{^euFzg$4NO9MzQAmK)i*XpP0LMjvzNdjP?BNaGLKe85zQL|cHo-CmR?=#s(#q(^O9`7TLUzT05*R9=Rw~?I=IEirXgTK}TH%9Azg7+(HBGE|!^#*s{iVUczdc-s-wk9j)R4;&_eEMo9}CXZ7ivlHMwHB0o!STFhBL8%U#AES#4rcWFL*crL~`T<`9<_qV_{7d3Z}7n@nU1gadY1Xt`+9;lHtM~@Cml8E(6pGtVX1+3aKjC%eNo)lX-0NFJgKNrB=&XpwDx}Ga01ISoiaUk`$`qyiZZ2m%llZBo!^)oHXbLem{Nrao|3j3qu8BM$u6;I8n?1v6rS7YvMOwlQ@xMsKC~qpL{{1j^N!c?k>F3D|y5I0dX;&Wu|$9x0!8t%+x*<w(ig>(h231@M<?m82Evg<iJJ*D2i7?Q^r_m(6g0gyyH&!yfK;R;BbGw<JNf79Ytk2h$>i2(laW2rBEE#NlaqN{0}U{nJk1^rTymA&P{|A{S{9$=Ioas$(aPMj!A%k2Q%^K$w&i3MmJvIhgv=@=wumyA<$jJY?2nN#)6v=zW&XoqN@>pX*WNM_LuRNR|$^4xsqe3AF<3zOBBR_oVD8%AHpJ{gAQ$<!~7BxRFHW(<6OA0Hp2*2#PuH9WVf!A$h;b{l?2bgC|YX<EZJ>AM^~OroU-}xrT%-fDgy+S(Mx!!TEgSS8^3-CIH@TP$iG&xNE<&JZ8&5YSEd2D*TO;&3{o7p#xnnack_~Mrqzp1z)#J*50RMU0|2Oba5A6f&>Yu9Jm01pguA+)#vH73EhkaR2}=Y&G*E&qu!I1a*n0%<0x(<Z>6D<%dfTvjo$i8l;VQfVB?*)xOsd+t4V_b<A^-GNUJXhg5wH`0;ygjtm(L3Luh?ExUAAxCGr}QX9YO4=CDq&_&$-Vl2PptfAMXCBt}Fv(>fNDYvt59BN_jd!jG_MKDGq;P-cnsaYjl>nesMVXi3D%a5&$Ka@iX!CVU8nAT{K@VlZ`2nLpaRNXvn|CWoxPs+M!%KsArJ<m@;3%16L0nF&9lyv@SKwIysH7rq*F{u%ChHiwNi;GPIBMM{a7!c9l9NE3Cyo;iU=xn2#NxeU+V{^Enhy=(;y-TqS`WDjEnuq3-)Hbkt$H8nBi}YCdJAQileNNT)!y3ja4Ps?fQ7VPG@77SsR3WulU5t%i0Gq)tA06wkReCyc9=A2>NMj4Cf)42IE!&=`}4rv@hj8JxyTwLu_j3I6A1;7g&VD$NbIF=mI8A7a(6?bbKczxytsElV(E9MhhIa*W%AdWU4J$icE0g><|HeXQn5pF)iBQS^9C6YwTIyc1k*!;H-QP7WxI&Lh;~Dp^VJ?#~%_6ZIu-7bCU{z-@;DNb~hY8CDi2pS?{MvD2rs^2I+{4xFDnX{SJq>)C6x!UsuYF1OO9-c$evL?22^qTwiR#?98Rti1X`X`apkPO%uTqJfCHuhv8~kq5CUZvec74Ic;v4I`K_0{GY${y39fAwaqZ3o!h%n3dOA;0mztUR|w>!h3g%88X5Q1)g~&CJ+ZKtl*s)(V^;_E~q*qk~=&c0m=?(9vx6il0ptMjic2xXuza{P=$5xiik+$*mvk=W@ZiP0o?)C0WlA`w0`Y0O-f5o4bOoDx1ff7fgK1QR?rc#Y95@4(cczqch{ZxZ+%AMFn!_)!5{_)FCf7Fjt`EoC#$8hTzUz^=ul>Ggf+`I9SM{MuO6qH(WMDPlfAHbjc3pTQja05mMFp_`alyljK-Sj0vU5UOtp20;9J~90tL|QhjHbzzp?JX35~Jp1x5R?FcQf~8roNY6><2Cbmr8yfyJ<y@PWw#BoK;-V5{Ik#2!S(<BP1Q6a!Tc6g{6X6a28dNgJ|ggG>m6L^lp&2n7vTtycHmp<bg~WU9{;Vi!J^COjHR#RnM(5D37S-$e#E3!Y5P;PplSp-gHKshdd%AJuEH#F(FzghRdjM3@i&fIx8(JmA4@24J!?iti9!C6!s48T!J-F+6PRB9C+;3h}@ZG^lH#!QLOCOgO^uzoilS;?109KU0J#Id<<MwN~a~Oy-xca9*YIM0?o+bxtFe1#{|14`f3uA7oK+p=nD93EsH?1t35*>3VkP10S+>>7G+wXXaeLK9^SLsQvJLItub&g2uQ72*AP+xp<=X_A`)Wmk9e@VSM#g=FTQuCXBelqgjEPjWb%Xf<O@c00l!4>8<lOo6qn>oQ;Wa1(`!8G%O=iB9U5XK;d#|#sn1IeHt^}8TQ1E{|mB2Aq%NYR3@Ry8WAf3!|qwm>`6db1ZR(kpiEqFv<qLQidoywMaIulZ(PSi46p5wh&lwpm;@zW2Zp&+$~=LpLs*?rE?qoAbIK}WVPL-qjs<C$nfG&1m_{Rz)ar!42--t*cf{pL{1w}`ghY(REf^x4<+)3kzgLt5!9105Ecg|XX-5x{HGb%z$Y$7wHB@AsCq_o_Uuy=2C+HlyN~Ug$3$0-B+z$(b0+dl~i8O{=4!%OLyUK(iXstdoZ+59AJR(RI?!0k_ksB14))P35!wXE@1a(5?6Wtc9L>S`>5e^v4>O?5Nn=Rx`zgzs7dQcuF|7H7tnu;S6q(xMby@7MY$9Do9B8AQq#u<>tA}tJ~(}e^+q>kt3JD#-SpiN8I9CLbDBZgc7PHQpda&%^D*qTrX$#>9a0(szFN9b9aXQz50sUya*h;W2%m`of4p+Y}lZW-VdI3xe!Nf1r1-{MQkd63T4WDyTJN3C6qHF3h}XK~08Q+LRQMpQnH0xE^uFM7nsAC0A>G}Oi100QtMuamv1EGmY?+Kb!}C}MgR?n1V#l(A~<y}cL%2Zh8aHn9LELFBMd;?Vh_i=_IprD6i}I3h?U_LT>R!+9zJ3?X9DXF-JQ8DmcLy>cq(*~pm%PNE9+oZuOY<j$Wuh8NYn6-&i%<(i15!l@St3kS-*7&R`vT7P!;;w#1-OBf>)9>XwJT5t-<gYXZZM-w=VGR|rtVzCpFbd&oTT!fiMl0NGzhrkGnSs1XuqsDWE@aJaSz9*qcC(Lg7Mnoo7Bjt=t$dPJ1!4Be(_dH@`9+HUr*&c}|loBD%G|Fch1H_%^y&}YMxg+8&Xgn4Ljs_S56H1DhX<|<}c^ZX*-Y{mYZUhVZ+X>N$ybgtfj=gHNe&$wbY}dlk31*7j5XlngN?XSNkc-dWGZCx1d=h7NI;K=GHIaaO2V9_{Hy-19oP=<%B?MvPYeQcw`cO6h8HDor*dt~PgiyHXFT)ye89uND@m?`QX>1aY*6Li(WyXm3SOyBwshEazIEq=N!O(*Y!ZW~`K%}7@cVZ5!@9po{7ZTg$rYQ5jn<M?q)AzRq7eoqNGa?*DE)9QYam}UC9XqIA3$}s2Y!h?5&-fB^ggj%SMCjJyN!ywJVbzf*rp%{!nYKz)oY_clM@c}+XSd@tu-AC{F9rEn#wjB9RupE<lZNyd6B$5VG(j@=W0eSQRn-&BsS$DoRS4fQ<}oDu`xpM4DKESx#MD5JsN*n-3C_y!nE?t!F(1}Wco&(BB+eTIv-r|FMj`x)LKus89*r4AG{P`7bQ!CmikNr|>)ALMVwbM(6>KilAzq02Wm*aGT_Q5?gd1TI$AqF)BZ!%8TLaxbLi$;<Ii}Ok`T2!YYf-rf|6U{#wk2eR3VBB@3!Nea3ohZcMe|t1k1QeKiG<Gyp&+~ShRE_6iC|blNioL3p31ztIKpBKU*&06bKrvqk-dmQEf$9=x?xoAa3_M|b0kn9=)RV~=rkU&4TPEYyecD7*(55KCEnPvs|A^{7`GUl8QTQKN#h|MT^UBFtwLx@LNv^{4nf2^5<^|q*h3>sMGlEa8xt0^qx{7Apgn?itPb%Y5{>tR8c|Ig#a@_2^U8P48EV&ac|q@`sfox`bOdK?No5I&J*rv!=Q1(A*bdIL%|r5srm#ycLj6XPy~ZSbx~8hgUjzvPhc7~q6ZyoeSba-yOrZJkJeuLCDoi;GW*Uo*^zLGQdzOJ39cml{)$+iGaTwD2sJSMXg{gYk9;73WArZ2X<VWQ4A+8TeB<zC4=pmDq6g6HUv1!a$bC>~*d#D7>tPJc4<Fo+)6a<RF*fbCn69EW41R+S2pcsfvqhfG42p7YM3Sw9cXAGbK06+i$fO1nk3xrxL!BO(s_NjUJDm-5apo(hf+`I%%Ftf`eoJffF{Mjba4Wv96)#Nf7q@*y~#vK0ynP~!~uVFYK3v4wPr@i@qW@F5A{#YQ7n%92|s9B;x1l>HaCwSai-*!^S0e@h8b>cwc^U1;QG^StyP}tAit1-4|CVMVZk=Z_nC-(W`%(<a405t(-Qy8b)m(n4$KiaK4(u|eJv_~;pTGNv=X&3!kwpJv03XIc~h=cKSk7fnn_u26xDU7F#idcC-v7c^g>0l}&{CY@qBkjC8i0WQt9Sz{VgTu{ag!r4dkA>=`YFLE0YVooccCG}D7NneXF@H|)3@F%qYNd>qkQfUE>!rb%EU-_dEGui<2uE+%07F#QlZ<rwYqk|mI6(XWcl3WaoH|)y^QSI;*q@6tFNYrL&hN0o#YzXxo~n&iKgUpG@ps@DFvxw@K|F=~L&e$elieh(>E|D<VB`vG7@F|JEI%hDG-$wSLuET&6${n+PXu0%6^dKvUZL5ws<B;0^S*+|q*?5xX`_Fr23M#Yv*6FQfLc1r?owpH^~P|LjU2&K!FV5O#7+emAbk;C1ViD+K~kTtrKRMwJ9V9#QcjXRk*teXq99jelkQXDK~_O@lLcle8h!$%t18rRp6ztgp?qrJ2h@-VI&X9*1WLc(&)6MIL4N;m0g5VU&(f5RK~lK~;lg!3=hVPH))1IS4L_~=Etp}m0A6>SOY;N)*ns6A>}5wT!$28y)qGNsjGWww&`2Gh3IfhZ>>Td}An6AQg(BXBv_(mazxV^E(nUw_&wMLied-;B%a5czO$%_7-%I&?YdGdH)!9`5aN{xz2QYvl9k<a1L2@aj0EJDM;?;)TVaRm`pCSyNi~+DW5Ea~5(?8!StY@<VSxzeS)m37y!3*w@1Oz^r<zEatpgeg)d}mDU79X$E#wjybP5tP)ZfFO=CyC%%{8^*?uONlWl5!$pHXMuitVu}{T--=?N#af-QsLufB%Q86)fl#YAi+<!#pFY{dt>vx5HChhOvR8;xgD}GGB!8Jode@iOp2mr8*xs+kMbfUoJa3DQ1KkVZXK0nCqEn393-FMb)~9ky*VsibiLqLD!_5K01QF^pc6*pI0)&%Ta8ub>gV41gqkpKttqggoVlrZ{L{1(&rF2*w>yL@$~nVT*;3GGP^)JCpTGX<%aD_=Mny#*(x_-Zf*j3HK)X_5f$Az#?F-m_;2`{y119$jP@{(ZbSexezyXma5#&lL|I>-$he)a>sDG!Z-xfvksK~0>+Se73V%3DP%lZI&7sI-$px$r`N(mGbs=MHy8Vd31D1HiQf0-m}8pO=>S;ubDkoH8grCnlu^dt!2g)<jqqmu;%eu<9}MAQ&HL3|Yg66Vct<v@=16GOc$XO+5+J)>|}!eKDrpM*d?EweeO?aUxV-6l-{EMVxPGUv9o*THc#0qM2Ds83mVj6!WsoC1BahtQ;a*OEz(&~C8zLjvcCRU6oHzyc~`yU6t|!Z$M5YQTQNYfqzoyio(W?!Ld4@Tk>51gCO+fAXw{6t+hSJXA2Al;Yl{o`WD&-tll-_SfihP8z6c8GU5-6x@L~#{|i|NUB~m&@EnHFtZJRveVsFGZaQu7048mK#kqMP1~6OKC6GdDZDhr?8;Zk4^*dKDyXcr`_;`Fa<7t4i2GUQKJg*|hA~_4%nQ1l?upda16mzF0SyY}C!S(L6*t~Gb;vbbGh-o^$R@IdLZHWM=kBBw5n&h+b(=Lz<~GPnKIb(a(<}U=I1Y!yQjq#IAI@p}TKV%%GCQU~Maq4PS3iC=dlTu^B#)ZORA|>io~X~yU5Zv(4e#u&XQRr8XJYlg0xnhOQ*~;pYwayQB+LCCV0O5AL(t$2X`MR)3M*2o0|HTpP2^61&|_8A0@6EeP9i1+{Q%T$WMZ*OobyUii_zG5s%OXpj>HaN_oxb&Nf`MKrH=?tBm65yEb`ExMcp9zZ5&l!Tou8bQI>z?9&P(AYbUps+U&Xd7&A;q94v_kTMr|DozFp_gpk=5J6u0sIAHhyDQL$Hq%&w$qFho;O*L|^U9%@A)25!sBhJnbAdo-DX$Az4X}rPXd-SR(KMqH+G)uSahsRS7l69;P$MvipEUs?eduGtomVxN1H%J5XXM)iOTY2;HEi6Qkh2<}(XB3OL!O;kqanFXGp<+v?I=AxU4f{S=5DsmQSa^yC!Rf!WS#?nik+C+u)$o5IK-y7&T#^-SPSba7->+HEaoCL9{!oyMP(kbnxG>|uMrgcVq=H~?J6==yy<DsLKduu+3CO|z@q`~gSm6_94#NW-<1GmzolC2=bM0^y4IKz*wq**8FJY0K$=!>ae69iu&0iE#cQ>F>Q?LCFJ|ecW%Oroe4_wkpo7zDfl^-c4Nx?PJGX8=g#@*|r1n@X*8|@&jt(4JN!za%i9YB5{XA!3246$@rp~08v4O1gZNVz--TZxX3PWw+0TJ7v@M5XMZL!ESmp$<DvmQy$Kk8Fu|RzFi~v2mZ2ABYlQZ|366D{_~I`Uy~lEHI4RGc?#V1SFrDtQk;#`&wwc$Q~5_pB7tI{ZlU@N9gSxGe;q*et#0K^8P|JR$rE~NkP3SMC8|{+<wKwV!_k|96=tjNT4B1YX`4VwLU5F5)sSC5B_iT8I9nmuD&;_>|z*v6#=AXv^TF=(fW}7ClHd=Y~7_eD(#2WhtwhiD_G9gnEj8K#ve}R;)p>gBCY5Onxmsiz$7+^xzxX*7rV7_SVoiz>m*{lf<o-*1W0M})kAfD#Z|TPaa3Bw1PT*^r|Ho0-yRKyJ;`BQHOjG(%_{j+8>!4&pd0;3MIiYB&-5+5X+CdS7N@ya)g1XsiPuz3u-*_%dg)gRXO+c5WdBHH)0U1pdrf}Z2LPQ?hP6;)I$5u{iK>x>Kw}t|b8?<huBfdL%{p8b=mW@exI|@Q&r}LAi2h9W|MV?(e{GDJKuxunvm5r#?!-R*cI~_<2+5*2s3)y@BcZ+W@e+$E?cOv=jB}~nV*a;SRDbbsOBfHv-GuAy9K~r{=1q4xM0VGgoS%~P2M)2(!25pCV>j6b;Voa~Lp<uV7Ip)+@?A0=G;`KZv{UpF_L%23=}=k3J6QCK%*FGXz4l8ktp3E}n!FOiBd;9Lq1z%~eh$FM9umoe1fP3&#suqL!(xa!6wg;yw4g#Uv~w>Rl&lr^$1&*&YTi7GM%4jf7D2Q=ffY0!CZbODD<n|9#F7)AiT?_Xbs%I7@~$0zGjbm6&X+JE1JPXy?tIPg#G^(#K}2HeSP*J?XtT!-Lqq|Q0VZgQZV;B77VU6Qx`N9_mL*clXrIBZMriT+V4zs8Q2^>e2t+)?BoIKO=cIn9wZ*I}_(H#+;|d~4TPbfy{<E3E9^W8~SNT*vlpRoLnF9Y0o{7$zR>O<xK#M^fBf*z>l-pVGrC&^8bQm&QSD<jfC92Y|Il!4}uW0$yC(^D)X+evGX@(yh7;1Hx)r(d`645$`oo3ocY`=1BzlmT4)X?r=y)XzUubMU(@<#V_(9-C7jkt>@L<*&;s>zA=+YA~S^wxx*IotPE3p!f}lCM0snt)hbZw0bn6I+VnJU;es@mn#xpj-Xjb!D-|u&XORUaiOmC~UXJ`wHwRRYMgxDD95lOrQI&r?S@ei75Qu8Ry}=RdNP+=T<KqA=5tp_l2WmDVvGA%a!C0uwmQ!lu23Idh`3ET^$D{+QYU}IPe6#11dROK>!1lrVvTumz>!$Nqf@Rbfw%Gfk3EKZ1aRr5Bt`aRs>8cJ@&9p6Q(ZHQAtCVx5Cq^R`3cALNf<k6x{=dni0K1k?VFa1<a?AK6k$t5qD<@Wjn$oT`uZ9eukWj3krKKP<XWGY2-przu&5nlFtrm=Fg=;lfSxI!y!h2d;drET2}7NQ+{I!6aH*#Xsl2Zyz8U9vAB5%k5*_;es~u#Y9U>#8BwLoejLF(n*s6MZ*YJ5BtMEhwaq76{9f24`~>EwcMI-|9;FjE5hASR^_KN~$-*QC{<C*u%gIPL5<>@xGh4`G|AwJbNTDQe(TXq57}SCGw4M2|V)Rivup68hq3VPr*Jg8U4@m~jV1NEBqDrLDbwNe_slhg;;g+{XXEVL$`7EMZ;6gd-OI81n=XP=nHnok>9iu8SKQ9k04R4G7+Ey=-M})=YXi0RiqSCPtail0!KT{v(Ta62c9+>p#dW-r7ZE^S=v`MC@Qrq))W_f-oPj&x>=hVu(0Moqt<C;C*KK@-E4RL>okueRPXe?V)55PSjJy}RIb->`!k$I)gL8*LW7`h?qQOL*%l`5nGDl2Xs+2HKbqVrLuJm7~29MmZ+utn`DHf<>2T+|h>7nIyLDj@EQ9{s)OMrjk!_=de4dzx4{?iN_{D$;ieG60QWI`nihj&63TkI5A-Q8R>v_pF!`<;l}KUq9of*u>QHq8*YGhc_FoZ(N(A#poV~-_FWI;Y4Xp2g&#q$6e*3<Brhjj(&pr;5Y@}eG6`e!swg(zMArtQ|TFEdIH|Y3=kP$XYbch%#XBxN`C{GI`ZU(j{l{m&6AF+KWWH*S(KN$NfB6w(NwjkFAiO-ecm0mq7)f9oGUFUj#j<LB>&AqQQ+r+voEJ4IN?Pv{x7>^)kRvAeryrvz14)e+yQ`9W$&&5;wvwoTJk2d{arevjdut+|FWs{hqMwuMu?}hfWNk0d#?YpBqbUeJd@81-<0<@4!E0>8lS741@oF5@b2<W;LHGcU~sml-Gc2?CSL$2y`qTVhYz!polI3R!r1}DzHzD7f4RqyAP&GNp@&RRV*d4ld{Wcrdx*OEsv4?{QUf_2sdMZ#bXM1B&)VU{3~80eA*}Q-4GB@Epchrz6SL#sfT}37rKG7p&`}Oilv?mo5jSRh?122zGm9oADIdfJvH0<@R6p$yp&wK-fDIHE0~d4<<?xiRsU5bhaZJ*`#iE*){gWU8AAL2_$#87CIbph{dt9;8?0(whz^*-~T!YRchkJTGVa0>=*j_FJ2Paf<Rw0MNQDfWANKhG6Sq{}kb%&c_DX;5?3_i|qwhy$Z-sY;j6b!GFD;f-R30E|eDvlcZZ)`44cSaNa3cywsIX?gFz5z}%iMR2`>J5(#W}lnQ1P_D)tQ81U|EcWw`1Yeymk>S7=`D?)k>>u=C+(0fQDn5@DuA&7>|bGv!i!NpDSUvme@YJCofigIj`%Os31Y-X@Naf?_1G0Y6C{*j6Y~{f$4QR8HQ+Ubg$?9M{lI>JT;GUJ_==Oko)-{R_=UG60_ljz)w?$UpzRGP&Qh`~mw<SIW=h6+5G@V>XThpbSS(H6;(+H~uzTGfd}MT|0I=&nv-Gk5<pNWf(pEw~h)U`LT2Ze;{=1QoG%HEr`1aH0Y#_7l-jq$sAi5WuTgjDRLI8w;UyM;Y&^RDYs~>fyLJE>BK>v0jxppo1O0%Y1KtTJvQ0{lZS!@GaI#oY@)>PgjUAX$8!0XtmOO>Ht##7AMhcVFoQczRAeyX`MVSBA)kR$;3?~)|JT{DddIGY8i3{HM9=XqS8w1BwMCO)Dj{|+I69ZCUzf`C$Fr$>UL<F8i|DX@N9G6|xCvOp`U!5REdzbI@fOvcp>f|q0(S>p9yc~BoX1V$byEx+~{!p)VTB1^))XiBUiAG08IY538O1vSQjs#6H7!-B(zr6qn|nGs&re|C34I)sG~Xds+SdG;tX$PG#-rIBFR*@rti>ZVL?N_Imyw>sTAaH6_}%$c$`?mh9={?>DZ$hs+$L&y98c4*;Mnz^MU0%r@oZ1HR#QDeK|R#9+6J?mT4;ePXp=bgjr52l?M9ib{$Q#5<JkpEy5l|ypM#^Sv|f=>YKX1qpr6_7WeI+j7YC1~YC2qLmv&T)r#Rfu*^t1O{Qci2b&?F33CA&(OA5FY=6ITnSkC7#5MrjSZL@^AD~O-8#~j|S4Qpvt88#hKzJC3x;$!x_YlfDC-2bX&wikJ3oi-agt|>PAv9b;_3Ey3^juyZR6_;NbnNyQ~7xYXpCG9Vpp6ObV$!9&posm1sy*?~m`%Dm3a<k;eu;KB3HO=rb0idYDen<6He88m4(HU&+X_YRNsy7Z&TKo!@E?^<cV-z0=;+9vULv(GJ;qW(WA~-x0*)?5tE6uc(l$5OUdY*b7`uCIHh%fU!^Omm~@oCJCT*iX{1Noy^n6JwIeAKbbpZ4~)ZyG682@60-^dwc}AXtjvF<gIktS^uy7)&`frk&zY9&9RR3)T{lO;7zY_<w6H}nrVeqA_6Hl>jmqA!&_FmgQv0szNS#a}1m2V;7BlOU56rh%mo)u`-ldRBr}l$MQh=Hi#FiNur)QR@5EIYwyQh57NkonJ+meJk!tUYs$qfTEHH%MlkN~xdXUmomlHK+S3Y1-nflHKE?eHh?%P|-mj&=*wW&LB|p8jS)Mr~Dp|G`^YQRMxHmd!CG|Mo`#gV<6_>Px_fR>!O+N2s)CQ7D_RUWyHX4-s<dy(JNi)zsFR&-VR5Go9vPtGB{4;OKC@vy4{gC+{}xL3b~cy`nqii`)C8a?{<a37L{?N6>mBj~ETbrD(~(%dhZ11U}AYzuQhr0jHhFHU$Y|uTeEEAYX}nV9I4#0Uk{alCUg)XjW$B4+uBMstN?j4RL!BW?K{$>A-Sd**zqr?(FXL`PwltNuB1>7;8*6hd@(|(J+}j&0H%6-Rm>Ai4gyi@eH>h9?~ze<5|`{x%`zY`Ba)^S9t?e#<^EUw0^8^LlGuoO>+@71EIp#*6?#SyktbR{UkD$J{_kk*8$tF+|a1RVQ~WKQjCaIVeplc>MQ#a++6{grTyU*vncf&Ld5#pX_`v8reGRuMsKSNZD8WoGOTkjGD#ES{2OP*mJL2W>Sr%5G4rlSG7A{9mhETPp2ip)c2`Zq<5Ob4KGGe@4`0|I(r<b-ees#RySCL%hy?T;hxu(gGfEV<jEG=l=^jge*mkUti|iAi#B<>e;}YB^=6@xz)xjOCe(!-OC?&aJ3y*n@F*o|i;*qgVbFQRU=W=H>#qis_J`Q&dWaQ)5IhL8(mQjR|QM8_0;m8~qr5g8GKa3n$$aB&OgLspf&Q?}nw!R)67r@D{q|eotNL(Bwe#snz&G}J?$UqLMI&u-4yiB=(rvk(r^9$%wjE#1SgA&d^`@%z1e;~M2g+<WN18%;}uXKUTEtP<(Ehpg6q+*cY>@00kCW5kfKaRrS$M|Cpt?oAEK%Z+%k@V?Gz01){Z^P=C((7hMpYZq~4p=UP!W#NK>i@JH>GXJ5%_N^CKGBh`%(TP7@?VVgo<D(1sef6;s8C#7K?#$ztUQuQz^#F!7FIR!ZJb%^-e}xK^5zxMh(4UdBa2O69o#1qeCr6+KnVpwsGv|{h@cQQq?}HQ{n|w{9dh#rGANX$F2_7A_{u4+fL-cd_7MPsj}!nV|J3anq8w}RFmwelXKvv_uFXb%`AGhUfq=mYpOIJ{rB|~c{11AxTNc!SI3zsBW-ys2WzmWyUTr5hdhJ&@5-FtFRqX;Fbkeq)&Qot+BdQX*1+C<u*H$GWlWq8+_*S*`1C|@5d{0ExUG{n3MkBoVQE*kB86+;Vwh4o}L>$lVBDny!eg&OybkGdRp1n>`R0?Z>jB8F0Z-?bl3eaBw?fZgz?2J2Tl2w}1^`k)8w|Zk!BnOhaqaVHcqy1XDcAj)WbXTF$heGq_B6@Q{>L~HRU%?cmmhw0e`j1gjAR3DFol>i-fkc>|6(2M34^I#T;2$QyuAOl^KQqp`(@m6^g3l~h=DAn249kU)S0%@xdM`8TMX~oEJljIt>sKRN11Glg^G}8Va$XXufPb@27*xP6W@qDL<(q@63ZqGwITz-u0QuxcL$>?FGx#Jq1eb_U=m1!fs&+mq0oY#$iQrl<vjC*GD&u6JI2c*{=Uk~6-;*8CO5?TVoGy_;(!%2oI;CF+n@$E1PuPjh0=~Vai%-&x-2*)sb<1q4uWk1dWcN&1<pnKyy9xv3H3F-VN868@rbAdY+q|#39bJ)HRQBp#dX)M4<H(x<13-IF4|$rzb5yI!g7%H;NZg+e<@+oGt-ObmEj;_AQz(~s7Qs&~8>79eUpd5Q&D;SVVl>(YzWP2c=?b9Lom{mX#VVpoO6#x!Mp?!%U?}v8hNb3f12$^8RoW0IvbH7f62BccP^MMYTgl5ljbU1oIjy*{{M*uADF}x8N-U3U<iue)l##fOtDoC&vAY{-wCSXSt-dVo3O1~~hTT5Gcb=&v4R?gwEHGTBdWYv)WWFJk@PT)2u>_9Gi6}2>)LPQ8)Siuiuu>shkpS0BW2p+K(KSE_uUG5#6SJWhJ977V!$^x}eYX5Gu2+=MPtBRe?Ac)>RKTRoJ#NY#e<eYrq&Zzk5#D9Kg!Ggp-@g{<<LIvR^eKo{`m_oce?N87#*P}Lz1@LL*CwE>Rz%tE|H>-7FABB`BV-4#yDU`M8q(h2rI{t(7sZSuOs?85<sE92^mdrkk~zD41O)RC;t7gp(J;;)cFNi;m>{&y?1QQ^|I@CqZM2$&SAn#Jq;Q1+)w)Bt4LKUW-k4OQ`e>Pc<TY<NB1OyT`*_CXJ+ma&%L~2S{Rbf87eW^%qy<rhr91EzCXF}Vj^}NtHSh#~40TZ^;nV|Rq~(U)Jen81cLsrKDg+MG@}O-%vZ$j9Kc*N<TfJOLWY_t&uPs4L$wHdNiwAvb`wcHRTv%I4x!~aVZ3#)!k2@)73w4z^U_#4TH$w=U+g5h_7QU(@hVAbgSnUc-$&LU5#|$W6wxksAkH1^O?IdX~@qE90EkgF-!vL!depHLXMnXo>Zvf=oj;D$I+$+njkDp74N6^D@!u@;OFL*JVyK~8Tp7V~##GrGKoW5ek>@!;YVDOMHDtCrG|GEzZe5Py)%1J6LQbI}!d)=IU_GY9CDmp!^x(Of>_R3}mz%OsQhKB8|?(x`|u&w1_H-ye;KD*7a;TCKsweXbhDGScEyNEO9oZAjX{}x?(TCE!Em>P@s7Obl@yvliU+L%8LtM5ET+C7IKb-qSsf!t$Kd3i?HXw>cgn7+5woqp}Kj!K=3At&3Dm)1&E2|tt+^1s@XFvBH)6-smRlnswWeNs<uGQwy1XBAILjiLb~1wiqP#FzsbDjhUM5KS9(0Du6?>6St9o`Y;(ClJ*}_rsnZ-<Isg2x{LxEm$7(&&XUMjk%Kj%pfAhk70T#rA$etBr9dw+j%f_002T&-RuG-15yJIAS6J1Mw2<+^t?^5G7@2%YyIB?#Dbp})m*(GYpJ9a>AJt|YRB*Vm@RN9AMU<<@3q_b{NqD>cgrQivevpZMfhUN@QuNL9@jhe>+R+5J=omC{4U8Ovu3?`>&|f3VRvkIap6J^MTQR>F0<sv@Ad6_UEkJS&$V0bG^DN#r-TCzhr@|pek3m39ovhJzK4kzO$81ubrysn6fo~5JU!uI6D*KsM<0#Su#~UG{TQLcf4pyFbPe4(>7OtgzaGzIq<wCY6k}wU)~0eib}sojeC-emmQ59X;e+12j+s6eK`pypru03Juvf%`>@>Q^ZZ-*v)g&5BNH~^nGdKIU4?ahKTY21tn1=pNoltDuIp=fk$VMLvqv72qvui$&$Y-pIL(L4FC1>MsCg&lds#C<bo4Z~x@^j>c4BxSHm+O|<UH5Yl5CA})`(BaBUAMYh6uJE?y(mkpi&htmgjOpPWq4W_(#m*T5ynz;+iLl|N$#4}-7I#!)9}{2tgq$b@8%j$9ko1jW63urRriaDmRt2Db(p8)Xqt}15ry$mo=-ZO3X!z(V}<pb(lnbW#&s=U->biV>`H-Jun=Lvf`tlJR$bCgJo?z@a{}ZYd~u=2j(~uN<_J|-D2fUM2bUEvS|kN2Ugas6j%>;r4N+HZI3zx}t*R;@7(^)am+$0nzm-ldxA(t(@S!tHs4e|T$L<^5H^+_N?j&>^<&%<||Cyb9_~d%~N67BrKWB(P<|zF=_#fYYv-IyLU2;Fk|1V$UckU<qA$%x3{(H~gAEEP$@j337kYzi#uN`(n-bd-!Io{{|`NroEx`e*bAG5|@mb?GnHg<(b=g+wZ|8dKQus6QQ(p^93Z(r_%@6Q?fbH{a$?%cz5-0ry(U6c=>^nc4S%E<hld?`J;bMIb^-^;JxJ?>uk(S7rBL-t;8>0CnS)}6VX{Dx4vef?Oze$OAe`+d*37a@PF!JPc4P@zax)v0tM#M8r_q!U`z&|;WEYMF3^D4h)^beqozIVBn-;!g+yG(eD*PIlvmYL*FgLE+*x3B*3HB^3;0@!WQ1Xz$u{jqN*#4*G4wKKOQKWmse<)I~KtAeu|3b)o>Q75z?yKq?9zEqO*0R@e1XYs|rKX^Q51CjCeIx_JgAt?5{eGiSzHXcV*=cXVc4Sluv)tD2}j8ekm&5<L(AQGlvJEx<4_Xi)J^SJa&jw1Gld8DP*p`}sURpGpJ5Tu+(0%tbY7B63_V78bhJT3=;arcrcJEUH0G3ZV<sVr}%H^DT0Cn1C>V2nVH<g6a9ykO0x(4iS>teZ03zQb1um5yfgyZ}ewH$z#%(-~xw<Xl@?ccxG7a6tW;XLlsje=8~>ea%($o?+xN$MepCiW$BtPVEt$4?Krwb6%!Y3xDBP~^Vqn`K~?N*&>zsoXM%cTwTe|<6x^H?%sGIjE~8Ns5!UpF&M_{@?%>iiH%E7W|0<(Kf4TbI8s9?qoMU(Y;A`iRImU0<FC({HCn3L%Eg!mn?k(K*`0+h|%WN)1{&(wh*W1gXH}vS+?w`k*-?6M9@_+!4S@-q(ZWo<wc1Sz^ZST7IBV4eG*2Tm2ecKC{^_`vMUI?2ZOpxEPd)dWp3HjNz<tKTale-bZ$N!>y@;$n9gl!HrbGv`A$@id>PeU2(&^aevOGp3&^4~D-ZrqnIK186XM0*TX8bvp6hmhC5YJEPdswx`On0%y9yZ9__Otp*1Hz-}q3ySCM9Gx$y&(|~F%#IlGI6P5e<_I~r->MJlle*mxK5w@cTmDd=jK?QqEp#p8b%kw6oCXtXImcPFbC%q&V9O%%?uHkpNEvoN*G(-f)FWA7i#@td!a!aNHkP8b)?)77?&sGZ+oSTmXW9?jxpD3<={3LaTNo+sH~0U#w|mdaHcoBP(fM=zTt_@WM2Jn*YtGJZJL!<wrK9pxzPk7CE_85SDp4-nQ25v}?0d)O9J>F5u4(Ja*RA>(D&sqLupfrz!LqCzAS!TxfPg_Ik1^+o#->tN5ys<Ls!pop>3IdFZ0hKhiXOXC*Sfxdv2ZL4sx^&fzR99~Qc0?b(I^F(qOAChDP~2+t!t@M)X}Tu+6R=les8kQB588CWVt_lu1Uml-x;-GFIg<M_>KAXwZuspySW*Px{*+u2e&uL9COLiw7w(Bs$AFU!e@<6vOF=P;(Kh{nN<{TS|{C?<b9Hr6?2!`u`8KdP8Y*crqpIBqP5LCaa7F0hE*HQ>tkiC9C?y7K4q?2QI+a8IUP+Leg&=F_$GCPK)MSh3z10!qos*a=|rj?^Ep+!uNGIiNjIX^&k6%$Qkl%mP@%%Q`LVQBi5evnZ6uh4#JW({IT^FAx{0^aj$?g53t93epiIWO(}@@;gMzKYSf7jI2<<MM%#}QKABLHcK`}EnBJYR%dbeL_ejJij8cf5ZRF)#bznOudm~%08pvRJ|<R!^4@mxIWS!;D$K_KSYo|aoXO1UtQR?}yKGWu!P*E&*Xbtc7<GUzv%7Z?~_n2DV$<*YD(=fYxnfHE7Jx)yFT34As!hnqa^yg7+Sx;?fi$vWmH5)Sh;%_L<c%4iy<so<?0lT6DU<46(A#F?apHxy>qidk2)VNuGlGqe?lGbxJVtnGhD6lG3aH3!98XDC!nesf*36+JdR%tJ+&rn%^4PSf;=Sj8$9uU1q#MIfbsk(d~bCSBT0S=Z7P$*c;cqOqrzU=WBs(|%gzQ;~2?&Wda@5)7K4IrpOzgM=kPg6f)LOJEcgn;2)pVMUCADwT<1I$$!$V8Vn5l2vKoj>FMV40q>nXfWaMX^Sm5s4g`{s33z0s~SNo2x$mIvxk8!9`><B9L~noI7QK<sz8;M*=#EBGqY9&M4|MDfhwPh#6ZeEj+s)>3@n*E7Ym1@oXOd292H7MLSfCSGNG_oKo-Wjr>(SEWmzgMl!uDu@(H4;5qpv*3d4edp%@GahF-MtptQ@J(E_7&)9z(MFCkqX$--b5x|th{^-L24TAavLMS(r6(pb1qO`Ujp@PKtB4;o-l-Zy#h;6dh5ZKV~R6jh#@B`xFOsAj4_Agwl>iR015k#N|=vyp6A1>H9*j#itEMiz#CHUSJM!9xW4Xz$@8I$I!`i#EXbL!c1&fC$<{_xl461;PA48g_JWffxeEM|bcNB1X6dUcYpBxKN_wh6e}Fc{_N-JAfS6s901L5DonuY{Yx$*B~hjgmdt{2+`m$VBv9u=zbo!z^FhtJ9LDT@Zm)V8POMb4IYY=(jh_z8VASYVHk<#xeab1-nxTz4A_X+aUFIg@M6Pbz(B@g(QtqTG$SAZWGC==WrwZ<5S9JS-GRpj6nX}j0#P5LEbaHS`xo7O*qm%6%<LkP9!~pg*>^;&m8ulgsJAIq8X1lA;Bcy?k%;10+$7hM$Q)U_u34jr6mCI&K-nlJ(wy4I_Kafk#wb{1Mfy+^sTyT*Q;K$DRg2K7MO5!?`mU)-IJ9{vtkpmx+=PbTHRiH$s}=-;VQLZ*TWKa{D<ETH4nFwgdq-~X*5@K1feJLo3{@(XR;e_jBBQDs8lV|r!D+p^q*RE?tY~J4bhDWm2gN~Q3E`ufSr33bQ0E}qngD+<zxSOT8dr7d(+3C-93O|i-Wsa8v1zMGHL7xl+qme5W39vIdPWc)Ak*Ung9(lc&KoTkvCEFny}Ew_2Z=%ktYJa`1`xmj1n`I+{4a#zcfs!GtsT(NYZ6*RyP&bl$nfSGGVABPyw<v-;)dqNvGIl|CgOjm&)e<xPn2`p$U$ME(i|c0*raR^a{IbFe_xQOdGfM#apQ>M!L#?YB0HQ=t@2#*3C;P4yV@?4=<8GHj^DL4o#U7Jy-eik2K{)dD)WTRIx@^icSUQXiGNHFWj%@vJb!*q&?qjV1-N6CknTf@tWW_)7E`9BRCJpA&9Mek_s3bukrU2qocE32TDUHXlcqk(WHOxToIMni0W;B|;BU+<Fhyd4!n$s9Oxa2zchLfEIJ8o!c+Ux2yKrV~LK@BG>Ii}6hHfZNGMNnJ@?g;eiA@$2SrI7XxXAF!W%6+kwX@F6PSi9HrvU<GFb&gcelAS2TavjTfi6g&2|L3>bz@K7WPzCEb1|1XB&m67k0z%AN>Or?ro+O*VKFhR7+D@!8j1y~$ldiywAe<*>q=!+=9Ea*M3JOXGWIE!>RQN_)3)B7#N}i~jM+oJB*GqV&km?Ns1!F^z7qft025IF93GE}0}^>S8YUqS2l5`|!3P!2jD-nuN=TdnB8r9(P{a`f3;@7@V4wj2O<A)}Nij8Dn5s8rb2upRZYAD@O-@q%90q^*NgR77ZN7D_f;j>UADL{F=xkU~feyY!3R^%8oRdXmqx11fBklzOf&nOXeQ(^6fqn_U8%3F|3shF}4FsYO0>V&YzU%lJ^5)sUk-G=_{mPAZ;FXOpODRo%@8ks}H4;HzBOqe9*mksvje@nXv>gHeM7Oivk!IFo*DfIs)H#-QV0%=KAIs9wM_YAJM?yM3n8XP=Kv)wk8LHDYax7Ud<ZWkKw%LuWuIJX#7b440lg1FsuFR(l5y5EeW@nt0(I*?-0+f-drd>*CmolFxb0`klRaXQb$)r!#aRqg>0zVed%a&T4`YQVS*ztn&Lq7n_lg(jD{dH12xq|PLB^;1Av6w@H4b0KAF$Xa_ja!8bClF=l#;zb~m&^dKVoPiF?eZrF<A|E*V|}hLM`#)Pezj&7tn08564TMsM>(`}nnzMytS0!28!6nwEtH%$%CYpFh=`N{lKOaHQl`MP;}Sw;GB6PSk~t>v`bxd1$KzXn{}7xbg>_qW+Du`rLllxf(VFt9ed?kbO8|Ys|J*2PsatU|KH@V7{LS!8i4rh!&}OTCmZ05f_P9F1BYI=rNhi364XtSL@)3-UCI8>ffWa70n@QS0j1(|JdogXs8fd)QVz>!&b2DI596y9#eGC&ueVQ2=sKeB5nNG%VHd$Yv?2SD0Ea)M>0XYE@kQtw$&9XL^rf=8vu5k@XS6Zf|b{Igu6Gp|H{DC!QWVuc(etJUUd*Sf&%}k;+q53?T%mA&Afc3FqRS$K-xz3oG@c&%H(8U|Xxv}iO?;kw>Otp``P7md^LNS+mBE-(wCN<evLa*TU4<GB3jXH2?sLXm(t6a8#UcX`paRMdifJX6c1P<Q8=DD{~qQO?Xotv6tweI|>J40%&nd%DL+ND)&odM~QR>5J~yS}}%Hr2p9gQtA~CF?ZbH=C2U=URG*-jfw-2=W~7#2T?rs#ndtPMTfCd44hzjQ$Q`B4_(jU?XCB_^HZ>F_yCPwmRI0I*HiY4uppwP{>S-mGApyobOl^T?0?U6YB`IeRFy3A-Pb%A#RrXUCxY%xy4aLNLsL)&*f(gT%YN4AIU8rU$;=LTWSdQrQ~n%-}8h_W7zBjB_umh1<G8HXPJFhQqaG@-EnI1Y#BnrzJ<NVMH#2WoQu5@EnXK$Hf=~IbX|zLu>5T&$L43DnjTwK7&Ra_fpX|LDT3y{@<IIxHNMq$<wU5D`S=ibs974V6tBnlN5uwf3{h>*41<0bqiJSsffX7~JS?g8lwz)Orch#$5#}^sqgD+CeUpXB#0j#`DvgQ~%sDV{09Hm><HrKt`{i<GdDM^k!MrBkzgYv8tjZS(-L|0o1%xdv1Em4qavA_bla6-%2@NK#F-x(C&BKeU!d}~fGN+U}(~nDjtxnl+t!z$bXW_V~-wK~B#sXYBn&q+N>&YVy8oWy>r9PICO`b&dnA?#W^NDe~WPJ3y_`{qUFjr~UDo5r)632TIHZtlxG?Zo%5hR4eHgPJMa7DP}xS+p_-U^VX<+CvZH4<Fk$!RII@eC8#PSsb=29)y!6%RR}yNSQMIG+ztofW7%fUq$;A60J&I8S5EtWG6hTo=La#))r>#ib#bbWDw~`0%>HlWdI6xLMB}t^4!1^r-hCD;&-yHY0>!q?U^;==cyn_@hvH<y;?0qFs?6dV9(R<sPs%)JRAD*Q1(UAJBOdGgk@6TDP|-%}p-lrB9}9j-hnqi&T=@5*DEV%K=NwJ>XoJ8+Jz27WtIfTW1IgqOP!7uwuHw*jooz>C*|0Y7$Vy<WzUS6KzQvJl4UEi2>^XL=w~5`Qa95MctVo&7717-@H3{@)=;{@hRseq2*C;8&0o^c7SDHFCi}U1a~Itvk^Wz6gV&8M$JN7?0M8S2Cw*jGkdQkTwPd;5<eu3tDq7yQ0N9AE7%0TQreB0SO`c9+wenFgyv?CLv59xiOPJyp$IUBy2kJj3prH0s7QLa)Q(w4kl5h#ZWfxZ;^q6Id(m0iMu`s;WpSqQ8nyn$w?v)AaV7Be08gA<lERTCm-J76xSK?fD%G44kQG*uV7N&Ho%e0)Hu0V$(^H7(PzKxH14W{^RPnE^PU${8R~~^Y7bAoLUzbz^{(nLg4~RdC;aMsFsqES~iy@6A%$;Q`;VfGYa(>>}%{xvPg=2!Tlwf9T=0th}^mVbvAZlg@p1gidV|_B|(sUaC2^JD<kIL!XLh!7b>YJLW3;}7CAtWj0?w17@0P4Pgy3tw10BNm!B}n2zh7&MHmBUvMAmSO(MEm0PpHcV~RU+$ZsnBzR1!=No2Ys&B)8(G}jT)m~SrY!~3TY?`EYlVV!`*M#aPASZ-EAknPeYkv({WkdXX>Ctmq`u-Gq5p(7~O{H=`j|SzZei;3zpq{UJY@V+Tn_f8Ugi+-Vv%zAN`JZ^SA@lY+|&zbld4R_>x7Rs@t+Kn?;`i(H$pK$s{HsMRIr5R?X{BrvL<H+)9!U<dVUavIO<>y5~UvH`LW~r4;oN?>AhhL+kLee((;Z`RC{oY<?Huf7Z7(0nPG*D6bD#u<^jk>H{X|<I8@-lhhr|E9gF*d3u_qnP~?1Gq2mX{$#^rtY$9Pu|}*5IkJLT&7hMt_8W0E7UAvV^>lozJWs3Jn=vm!0`W25t)L%7uZ7;-4x9IjBlKW7vkxp#3j@U@)EMkXI*q9|`!Kbmht_W#Wg?AKMEbM$tutMOm5(L$JdN!GRg!0S%#tl2$!?bLiW*Tum@*RlZOk_Z_afJ);1KTSevdcc{~!PfqE6`FT2rOxUP!qm|2C)+sGL(#8U0Y+2rXh_II4wL58#%nUo1@J{dhtR15@}%d*}ka7C&pTIOCvrF1IR*V*z^W<y^d37|bJO@%WU(+qI`Vm}_SvCJuvi>Ol`LH%tgAQco)AIKHd(T?u>okSm&4w3O~uoVl3n%NxDNEkP|N2j=XpVJjA<>v1abQeEjvNH(If^z+e-7%*o;*4zA}GXlzHk7mtii@TjJOo=_>fG$j01#q+HfQ8^n=D((s+x<A>FxI|O<ljdwy?`rFM%{>7vKc`NMS=v4z&&6EBh#{Y)uhfGIJAw4EqsZV{6!{@0y7q0wi$VX#O;d_{q=nCR*oLYWaO!4rZk(&r9ufT?qepJLH`QKB{raZ9csV4rid0ybj?{!32(~4wD5NoT9Z9eSl^oEvsQBQfM|KtYpa67<*|K7mcQAbBPjb?2~Zm`yo4`jIYaS@8!uh3N?;DLW9@uxL;ker$*7GD-AjZVNiuk__#P-`?ENP(e8E{%!gpd5h>u*lRcjRi`uSb^Pr9`mPo%p501fp{q47kI^O@NSTCT<ra9lV!cakS$7hF05vYeTf^(hVb_`$<)zSZ1p+VFPA*gubCN))x0sPkhCw2cO{3~EWkZs!t_k7>;?tF~ur>vEB<xPY)Ipup=wC|O0Lh@B<9KHo@6*pj^wrJ>-d+;eeLk)1hIvOp0S9MuealB0%7l%ORZxt}X3C5c0k4z`+Dsh2IrJZ@`6h<!a(OeOumw6VB9Ye%`md8}#Hgsna1LUajZ-d?L9$8`%kG=l257J=9uF|l@J(VT0E_N&u^i!=>wk^N>2Nld6_8`Fyb%mSSuHk4(|O0dP}KMTJ5d%Zh{fVk#8IF94sVrRqvTwwRRB{}s_tm<(Wyqm-kC|=?um~;Y-+g5ctVZ2Dq{RH-ItAmJb8PWr@z*&gHWYKkQ*y=>UzqVjfcbB)sC@o8Yse?za{001t+HsTQl+b%IgM>Mz-;#SMmri9nf@RAU|Bqo8%yQJh?p)Y|`+N->+?M{CVH%%0s1xve3??>43Mwmu5A2hT#M%gVj##VnUL`YX`AdN~hkJ*3^+}MF@`hX0Be)UG@9PtoP<l($RF}zTvrQG=b4W$F{|fk93OG!P0pCU(*kS%$BfhqiFYkCObn=}=P>p1%2&f@&h6sV3vp7U|P>3<H4R{<f3@mKNf$Iv-rVFlMl<o6&p2`y@!(S2=0T$;{fcC&MoE+>-#>+lZ0CcCuaz>q~QAH0|T&(dHdk|{qmt69+1rXj#6p%w@+wliNNM-~VQJ_j|=<b8CWp!lo6&0J`b^nj+3{-FEFh@@v6;)H~0P|x}AH3Z<JHkS<b;a`VKKFxmfP;jQ=%PlMF4wNR<UFgq@YRC1f`B7bA%tbYGbc5RU-j`m5otW$(zk$TqM~hq3aer$=Mjl}eQYhk`&Qh&QshKek3UHMB@I5KaMY%hdHnK?GiA(ahglxD%9e{W?1_aBXzNDE(+fg62jpwRb!|;sA=QU=n$WM>EyEoL{qk}0K(WVRUQimptJ)j@+(P9A^I862IA|SJlnq|huzZNU&*G@nyFzN1g4)N6a#YkxCL#Hm38C17Y&HmG94rXVG}y<DPl6XS9L-;ZXpY~J+8oBDT(Z_^Z~hvs)8;f-fB@s&bd-YMnu&jhPrV^8oqD{2V-|tp1&@ofe)`5RcCdBnYjPkk$M6-eAXY9zVJHM~736Q4!W=DYnY-8q8Z>|2XBdl;7B>=7wID~z%mfB80a##c>NoL5NmC&|y)GJR;R4-<iUt!ev7I!(rn&cs;a?y%!)sbwzbU2km7>>3{h~V&4BPq?1^jI)Jsv7SoHQwR%!5M<ccB~IQrWBuUo-WVJWK*XiRdkM={18DUm%#jn145T6^wtTZXNkCPpLSc!ijW&&TNfsrskyq!Dld6%{w)$nOy((U9`?T31Mw;jVCLx#b{L=tRl{xWiq6j;@RJ7l-u<iJ-bjB$z)DK9O?ApJJ{TAvsuryL($q>m!%!klB`{pk7M1^(Fu&`>NR>2<rFjB8RV3RS!QRkK*lFRdVHM39f2k+TrJyXCamNeD00J=H){5jUP^m7v6|`^wf~mpc47)9`ob-1L@}VdXPvA62n+o&<*=QbdvAF6nXk~cdjWiXoZ&yGuINSO5g-41kOwVK;Ce7mK-(|Q{B16GTfdytScK*8gxDtkl0OgBHONil3NzKos?0vgCwqsYet&rK1iqKhCV1Ysxlc~X$ZETSX!O5KJ?Zh+!uXth<$bs}56VbKYoZ~t<mH(!=r993WU2r5Ml6@abkJIj<?<LlBTgWocXugtLT%E7MCJw;5OP!&pG}=(!^w_|3Qpv9jsmefbPk8`@KlfFx>f6lbwSkTaQ8jGYE8U*#*5ceyW%C;ABs-t`Oq_Yp~nN_0`KT<aS!xdTC&KvuDsjMMiz=AjQBdCaL=eg_k$fG*H%s%d<q<l8?tf1U?e9ZKHR<E38#{W-eg~v#ND50w1I=-vWhZZQ+yJ|8mOT36g69xqfot#ThCtN@mI0#8mNztB#uroMGwp7vfooSK3x92z32&`J#b9d!hum^L#36UB@Xlll|22rgr5jKhBEe27rGSdK>f4D6TIXT<I^n`x=E!)gE~&Iw2mpOC%j%JFgqn*n0AnuNXKcA;U;#jWUT+N5crD%O)U)hZ%*N=MP7>mCi;XPbJ|NIpyu!|XV^`*Lf~p?snr@04Jx`NshaWD*!gE1T(rQsto<eH-c@PnAjk(IK(=zs*)AL;RwF(D;C6rD6e5I9BJ8-ug~mNJ@WBAwk*lg5R=vSmCnkJ6#L3W<@*2$0U4S{ts?$t_6%UfB=V51~(8553bY=5T0E0now62{>6$>q(65?DmT@B3pC<qLT3UOF?*pOvOdJKsZk-V|y+M~a_X_X~ovmd^vx1EkdM^h8cV-_}vI^Chc(WLYQpzI5U&QD;SWd7S`Ng7yQRADS|e5j-(6qDje-_6x&vbsS#N>KBa8{Tq}no!0W_d<l~m@-URP2iX=R0hxmYRpDTGA{9*P@rAto=r7!8M2Yxv{K>{V-|);=s(l7KqrP8s&HMCJZQB$dvd0}-WE&em6y5zStbskVcdkTcn;~-$dVz69)gC)4@Q)Qsf>R(|6&J=1-<h9g)=tXoj!;p#Ge!o?K4_AHdP9@6@c;$lPVXS*0-E(7RH2ScrsygWbb)&#US`<yP>@^WRJszCWMHMzytRE3V3~X#V{Y~k#gbS{_Buj<_C~K4coG#P!8Di)}$z+5_kh#*igwH>HKuRBsov!p=|mm5|}>>%pc(poLY?7-~74Y?ixy(QoJaD%7d(%ou;n-A4qss>EQxnGCb`+hM*$ElN>cnB-<7;CYSdFX~Hw=@a}sImdcJG+yhY$SmC+poUA+q6m1k&6Vx`hxA&YJEbK%@4?(sRZFOY`z;O!1-TIE`(i`$#IM8YW;pz?h_eYkFO%=R=eUzfDEKr2tH3%8(kbz~DDo%5E!_-L24fpxhY4oC67-`c%ez&QmTU2YoLuFZ=kq64h{R&?CB&~)sS4UMUEU|PQF3IJrawD}Uu~UxsF>j-cuB$dq%QpP)bccRYSW?`X9=Y&=4|)U!d(AQ0;?p!GY+JiuAp+YI5OZYJ;O0jR-@ZS55_jm=V3{zYD2T?I$~4kiqi^p@TH>Q%$56sl^AnOKM2ZJhoMXY!OrQSOpKuRq4NQ{vu#TYUEMF&jZI>O4kzcw=wpK)vIr)vbe$mGE5xVjW4LkpL46{l>b%?4I;S##s>jJeCSg5{EbNJaipq7eT`0>}tGh4A6l|Y{axF8Y4DQ29F63~o|I=ou4Vp(%{ZQm*j!G&hRwO)XVn7x79;W7rG0O}`;QZon;*cH|Zlzz$ent*e})<Gc3+;S90E`GPSc^K*b1hz1u5j5x43%a+bc^p93$%8hCM=CbT4H%_u==OltZgJM09;!4`8a+EC?a8wI=V6xJc!pdyM890nU`^MY-e=Ep^^<viC~RMmgRufY8wk=Wz~mqRbf#SsJM9~SW>8T9NvUbF-^YXtq+<74D`uxIHm}%bu%;(NlmFP#C)%dnD&CkHKQ(kMP})zeM6zOw1(Mie#otvn=tjE<_P)aZU)WXbRDc=kOGcN2UR>4s_N$65VxCl#B9U@Y!#~dxdRo@<tRr4BBTL~n4oMwW?3U9%-<ThL`yWVXgWErWaS)EMkD0N7^@z}wkyB5#+$~3lqGNudxfoaIfLXACdpS4fq<>`iM?l)KcDIZ#$y^+|gt)rAJ=_)HpW`_HASfi_ql-<Asbj+WcYtEN{!O>jS4RFq=F9sM$(l^;Lj><qEF%jUmP`R#;+*A+N`2flkMy7Xp5eJ#gHpxeayrSC_-S;I^R8t<_vHyfCFT{pLkiw=z=xyYbu(~SL^wp8s+=1+;C>T<?7xI=)kzKed*b0><BGa8cZM~PdC?gA6V{!Uwed15wZ{*J8|gq-E*&AVJ^|3?3v#kOcVW#+J}e!LS)H>#lmkFKKF4=#O`9Y$ycTOU4f9$W)r#<E<O(eNV2*YjY#gsQ!qYTlfOfxy_eFE%=dCH36$?+tT<1zCH$X;m#!F=3j?~|UnIhXA=)biZNd3p^jyt&oE>QBZucK5fX3n5AP_FVetQ8gYA$i{E`$7=<!K*+Tj+zvfPG)X&o7CsOF3``%@zQO=1q9*1iYF2-Y;F@dXdVWcClGx{m5YPzh-dr50}A*yoRaLSz(LOVzDA~Th(?Bt3WCuxdT2#5D^g`Xy0ltDSX6pMS<l7!{wVH3ZDfW@;Rt8z)#EtlpAI%P+0!4^16MqD5bl_Ev4yq3=ZE@s7$JE5QF)t1jcrq^0!Vij>Q{H8hVI+VWvtqTH*PSwbs2E0XlV3Dv;7ZCi-&Gh+f`_IG0-CS17HYs6hJ?-GgkE_)q5tDj06CUD=4j&4!D{XWbCrjy0fbi|F4M@a&YNHolvZlP_{zYl|VRHd=C6BbR-zK^T_F0t5t4uR1md$p1|u!WMx4bs6wt|5_voB0tFJN9^G23f%S4+qLLF`i7%=sn*GXtdmd9HS@k<>Jods-aYV&8lFt5~<!0g;^RT6%Aj$BG(SIUuuRf=$YG~W7=aRsE1N1lmf^ounTr!Zv6-IU*F0PB85y5>u&$Ttxb6qPICjzZhdIZ#-myaYDeVAPe98ml4p>SDe`ERxv0036JeqphrQsu!8w(}7z$D7_#ph0+8bRm#kDs6R}^JMF(4~O~&qOSyOCH4HCct>TLH{_VF7cPSJtF?g{PZ*LkrgaPes*uD3<<t_p@?5>(S37S@xYpbOi{B|?M_?m>owpa>KQh@#_VgN1*$m}Jd!jlTb2kKL*p4*;7q^cW*3QfKNtY((X;Qmhs~Orn3p0F%onfjT*9N)@l4T;h?j}D%<Gee+0PCdY%;Xc{b`BL1ywBF5CSPQH_+DSm&PUx`zR_pwVM>WFQbl0(Ail`f^9HO>*5Qj#FEW<$zG&BZ0Ri3@MQ@rcWDBjWhJ+Bw4V=f!R6`z}x@Z!95i*gMkMODAM)iikK8i}9{RJ0(+e)NJn!i|;%JA`qYJD*GKe+u)E5#6tL>F}6$S0?nY83Uc<!#7T2Yh^scxi7U)_x44$!kIfd70P7c_?uKL9}piSeG{i*}a|$lLk=VBLxVSSm9O(6?=Q3mFR#rzDif`kE#C}!asUWLRB9ytO3BeGRc9y-BodX378gKmF*t?;;4PQlaxw+#SkctxH?{#9v5886%qNuQRmI%_AZ7FSlW+PVnt5v_PIbI5VE>|qci;jj)cG|Gvgb7zxJBRc5b{iSww&5oAp?DTz_$_#S80%b<~7S#n_|O11W=@)0;GLBdA>Ul(i)nfbk2x6kXP@*%AlI9s!N!a3o^HiVax*v0j=6l-yth115lhlnM?^xX<04UR}ulB8F;Dq(Abj;$TZhXbhJ-hn_K<^I~3!;f+jaczPq7Yy3ii<?r8&uhJh~dB^}?BJ?Tov~gVzXT8GZ+#|)x)L&brW^>LIgqe^d-<#gOG=^lPYa>~1RmODvk(PIOU@H^ga+{ywP%W>rGdyb)h);Y?Cq=3pBK#|S(jD&PPIiwk`cb1rwLY$d1&wl}Lh_szJxyFAi(eGK=xRGy-n*tM?9O(Ypt<YyDjNrZPzG^m%a#IY@{uic-#o-$NHysAEZsrTDNb{AEL4+3fR>#esjA%hfz%UE;s6>Yx#l<%li_w78BumAsVaE!FwAv3qxgtSv6zIvzTUb7R-8;2N$Jxeh?D@TR8$d18%}E|<;g*NAC0Nr$zfRNNfNJo|3?;~&qQ_nh!D@=JrE<rE79LO507o)2@-wRa&{!hlo(yqs>5?I{ufm0Eu4^QYvGJID^QuiT;5{@CktAlSFIutC(ehp%&LN#;67rhV+FN>CaR^=hFiL9k>_eAN2+-7!wJ(bst%<s9b(uEKs@6p9lVjJ-9$)Gv^e*~R$VVP;sI{d^b!d-$EAC=X}6#YOE$)`6cmb&<J0deva#_#;Cse+xe;OQV#!+x<oX33O3Vs~#$_BapyE*c*3CE{#5LfdC=R4{k?r~qNtZ9nG?t)#QF&-&EK_z4WK5(&Q@dvIkSkj1E+PX`{9sSPnaV=k8d?WRP(y}jbImFCZt})MDSI%C>hqwv5jal?<h!w)0*R*Xi?`<A*HL6R4Aa2{=&v~cMncH*0GsplGfxx12r|^su~Zlszzj6<SRW`Vx#*k67i>D%p+tg%9!fZ<e~x+8V2T@~#gA^Zxc+rqiAmArM6m^QjnKE3%<mtVBSYh(N+Uz*_G~jUbS+1GEANRjg1DKKtPzMPneYZahMpD1N`_WKdXk}AVm&EeV<;7%ztKmW=g80plMFp8$kRT1MVa)LCy`@s@qZl}YCMVJBfB2gjy^+eotU9z=ou<MGat@S!IK)H=Bek0@F!4_#s&3Q6-}v2V!+e)4lz!osgA_-uWkTx2dhA1S7eFNm`+g3gqrlG)%5xOgHi{fQ38BB_DD~NV7psDgT$*$G$b0(Nl8R*R|H|Nk`B^JnOPe?q|MO&MY5TYGdQwGD)b_?>_b$lqY?sL<}Xl^BWXP&0$PBf|48=s!_6)TRTc<;TH`hC#upA*i(7mhivTI2Z|Q^;7f6tR`g$sLm^k=uVlD)QB;lG`T826v@Hx|tRATD5!z|#~EyM9ir}+T7!UI!}e*kyM1JJt6cyWUW_Cbk%4&z#yTSBfMfHN*TwgH&AtvWt|K`^yWz<%Q!D|#URgIg$CMN|aH0hxnycFG|>DXxDx$f;^AR+}=Clqh7+P|(`*kUv3)4U(N8#)}1EO)B<tMG9v@E!FtdrC8e=R<p%HDQ>Q_H8BcFz$~0%ewOjjxXRP^5#Zc;R|2qPa^Hu|5?NZ%AGBKgqwz$-xN>4^)GQ)t4ME2Fac9MXdQ^poisi{6fi_Z0OUm&ML{ox6G&GkjJz@U!X}hfES99$C3k=&C#Ca#ez!kp!x#x6hoE%9&x1abN#-M*U-(>IUeLQrvb>*5uw)P^?0%4?}4V9!nz#yQ5#qYl>8%!YzA}<4bx|!C_4_}?gI_9J^*~0t$!W^(G)Xuv$@FZg9<Z;SEr#bl#gnO~1R~&^5I!+iRD5;=D`eQX}>EA4UIHJgIc|%&v#P#&l)bR)Ucj!JnU&dM!GmD6b+@V7dyScj4u!?Q@i{LF-%Ics@GlmiAlGO#N5eZ!4O6u3_VoVPytO1ORjGF3QVVmLpEbmF0o(ghFHt&$-1%U%sR1bJnJ(<4M&+c4)0dfC!)v%9Y?$5G>Kt{F(<Io}wPHIbt94_Q{1>B%ogwl7*mA|hx)mgtd0jsP?KN4f`VN8VCpMxmxpk}hrFe@wFmIqi_)4j(I#6QVxl#Dn$`B-8>dXD9hP%GX5*j|uDk<w-Yo%|!vEOGnMF{30WsesN@MzF$S2O*TDNK-uVmST>OH6<x=O()Rzvd_n~3e51JY-{OJu=vA>{b;fq^&_*AexacX#Dmyp*j2djpr6N^!t)ZeV$>-R$h#bN40WF2jBuVVQi1!z$recT!8-s-az(Ea3k*a)eDyRTZa@YzwhgRTSf9Cl44lgNFR}<26^rekH%xN0Hjlmwpcg0@o`OrlI`t@=`5>V6>_?=}H-9CUUDr*^+b90(&TfCr!2T+EOe=lt>J(^>f_l@IR?`6??H1!DUH^h?S>p-%ujKA(uHV0dca~GDFsP_nhUV0}qD^)21&`NCZj9Chyn3)f7;<+u!~}L9)YF4R-@OcSgO29@2*EZ^|DqOwVf#UKx|@vbUivsBDvy|;&$Tfe${Rd3ewl!+02IM|`l<e;CQw=APAq7j9^Ma1dKycl_cM1uVph*#xSDT@2MhLQp>A+q27XGllK_lf0`QNGW$zr(s3ATSqQ(%#GQAscyLQx^6o)<D?Ks?@FoPK6JZOt*UcSoHvnX^_11X)5q3E^*1tuakd+j7U7fhTWD+g+#&(57yoe!NNBBZM8?`)HbRoGsAqM_IX5{~LdjN%}(USeQd6&G?TjI&RU%|`_bbOn~q3;AJum`g(YvA7sKR3^{%yC5rS71wpX@2KAYhH$l%Gx2=PtmtJ#qew_Kn(vyfFx<r-MQy=Gy_R`U{`kPu$6)VH6IgQ6b#8nv0hUxcWTm{X#CQRb^XxRJ3U}LodRS|Nl<~OTNm|Mtp6uf+iY!|T^?RJ$;=YB<_fM{ZcqcBY1HROve+Mfe_gX0Qx)-WpwmAnPX!d2nNbV-VmpZi4dRjI2UEcfD#F>y^anzP_3B;I~%5_JfVmaUMa2)T<6AV0yweDaU`ZwWaUZA77l#wSG_M6(FC)|;%N?UwA>zU{NZxK$`ITMh&g>rAV!NKlis)lA?G`}#p!b_z$prYZwY>EKb7h=3rM>(}lqUoB%@eaP&)7&t1@toGh!M($vfJpH~_IU}KV96^M;N?Vx1;1&#YXgbVMh`bLZau<iB?E{Bf-PY1wz2pi9(PM=DuM#G^zcWB!KIQN;HB4%upMlis>_Gm(`zXT#C1o2CwG)fl973CL78>TVqrDS9M)RBt9%y?LcMMc`ccR=zoA}D?4zOIoBxVTJA^@$j!T<R_h^$nK()@x_Y^U3ckZ-aU3rC0wZ<eRc<fBltc?63YozuT$R(ar28P5am<i1#Px6x#G9=a!`lYs0%BU`X<Y1j7??%L=7W&8~$dzV4%d)P%fceUJz^xcDDu)v_qjJ%XM`y1_yZnj8l8FYxMR1S*T4PB9-%(oP8P;Z{En*}FbJ^a!Qt0^XJ3u>VCq^T_C1-%wG6Baybsa+9fRhYcUz>N#6xl2^^ocDOWP)**`-69yE?{On3zYR26JtC3XlPmgu<2&2^Zm{wo(-=6yiMEtp)T5M>gj6OTelh6R_Y%qLxh0HAY(GZe4OsVhArMyDlwXTpb*J}f9kda2D%}x#-Yfn^eH;hq9$kG=r}Xc!tKi?t8R|~Pxa^-@z!OU+YCWMVU(Db5eFsHxY$(m=&%7BdcS@2EmN}b?6!EdpvcEmTDtd%r|)O|vL4l9RZBx6ofs&VRb6T~MnXHTbP7I<*#yMOxT}1Rgu)XYc?|k(F{D!l)OnV{d(F!c4<5K8UWn%!SNTUX8SB9@kWo82^zlGsad>CkxaA)*WcR0Y6*-A6%#8EzOCTXO4~(5_vV2|>fhay?i8~!wFUE?gS>dSA9luxzK;)Fw-2Rmq{o&C_Jzcp?V#2n1ykbzdD*$DWKI&Cb$}4i^FUl{JR+Y}Dvgb(wIbKHyI9<Yn2Yso(J$VDkGprhx=h5{t(A=5qH|+BeYf|Wncnw4CjGGQGg)oP1^dsqQ_C<dL_oqC)D3MM~Wco&d(k>a7TLvn#`HcH}b|EJBQJ?-F)avWxMUqqa&v>yAh&$7*lOja%Xk4TSZjrH6{lp<4ghU_wiU%%-*>WebYVqK(g;<Yg3lmI*t8(;+cx4Blj<Oo4fm1egF2(2v^kk~O$ZtE+#uGztdB#fpT7CFxoXkia9TLy-nPwW3B5z6s<_%g()~_a&Rx_|Xq|+$J$RZ<4`dT~fG48^r?ku+~y7PkGOAXtddLDOi4lF!Y%0)8}mBovOgn)Yl&=0Y~3u&G**&8R42+GA-c%CCizKQ-2jlt1hb0I`d(6g5Hmz5o6#=CTvi8{J3E=GaG(ncqpB0mC_Vu#gQ2tC;yA{D~9(q*ZIsU^|}DiY$CrFvZl4~nOj=a&ML*#~7q3X^iKS}ikV$E+;QeVG)8I>;L$tj3gOwo^-50zxr*<fY6yrf<@VBQ)p3B}MV<BGx|?b&U;E`>jGp1oKrk^ov!;5Dl9pe<B7>z4(E7J(qE)?Sq`DI(!xhmqFnwnX{i6SP0^uPnmal5@5UX;GNXLihx(Pc05uVSEUOdz3B*{Y`E6pWP=XFsR^k=h4ajP`AN{gSqC~lz)n$lQ({6sdrbdz?W62}aN!Y!;OVcO?kG|XYS3?O0Z6^I71*5#ClUv_$cMB$r7bA|4t)z|e6T3J%ah0;etdp=J~YHu$#xNGW}x6W(*lUWR-Pn5T2l?kkj7xaeHZsQlD&j;d(zm1d^1lq^f)Wv>BnfC!rw)i+zFQ2Tyb9kIHOJr)~AtVFmx8ZKte2F>tkeb%d|Lyq!7dghDZGeB^7IIyTu&Dj08Yj&%c3CY=xkR#y-pm*Y_ED#Yp})`gb)JUH(77+ObZ)0cpw0>skM$d?6Rr5370G)sJjprlMuS03*wyp}jG-=uR395IZ;BwX!8eUs*jhkKfflg97Dn-F$+X35VezcvPY(s`%LSZ)jc@+bHrZi>u|9CKAQbY$>wgXcL$*CLBMFNex4xV{92e66JZiGclr_4D<r7GGusgyUz<+8tkKGVS3m~m*Ez5<PGa7x#UFI!MVV;LRN|bUp%0`B=(^UqIGukp7poB?a(*uL|<f**-LnRe~5fa<{2ty_yX0%9Q7OUi4l`m4AadGF-wP0^CA8F3jtc4jrZyZ&=%aVj62G*!K6-$U*m0@;d5yga>yC4y!UoK(X%S5B|ccxwB)ye9MnCrO<)ozl24WC9SPi}tJV5t<<q@@Nsuk4=8#S>B0(NG(_E99TdL+`n*wMGrt<OwR8eaTGbuIqr1p|8Xe{+GM7Kw6HR_ny`t5O%7XScg-{-%UZqZjBAKCm-X}l#4)iqmppC{CY#lfaJfM#(5ubcG`=K<?*nPexZDKuh=#_5J^QC1SkeMGs~Wn%$pNS0xrBjUF4U8nX63FEQ*2IZ#`2usl(Z-q3W{JrN5Z$8H_!>_L0VDmiY7y0tI1$7d@?+_l54r;Sg?-9L#YZF=wmBjG}68&%l5@E|W4<-d}HT`N4AU$BX!iZ_^T;nH3&ThjwdeC$XjGzPx)A|+Sja%vF$_`wGZ^<hrsa!!;pa?U@Xt-|08UPoYm=aH(uw58}Fbl*YT|bBy-Dv?6K7&@GWJkC=Q53FiSp&b;$d9>pe2lmc;aN)9#+{J^Q9vA-yl{CAk9!bZ78=_ZeM2gRip;OO>zkh7j@pE)ZDKFRXefQqTLMI{rj}UxbI}$d!JWDZs_`2dcQH3h6~|3h3+}7<7dA1V1X+JBoyodB`-3DTPFh_x<z}QBony-LI=r6wuAFsw&&Z8j)Fn*LCp&A#^^2eWZoPGr+o|mC`o|9e;vk~ij(+FN&6*dauo*WxdB$JPqv&Xe>;8|uDwQ|V<{wR`yE@2*iY1}X%_Uq}KN-KeO)1XMpr1S+b0tII9-${N=$BT9K)_)se{2aC6HqO=XCq7N1nffRLQ7Jdw3(w54yXvh2Lc%(OFs^{mNNh`p@YseVWLt7e~x&7`GGkQ+lJ}n(AFOt%rd=l6WqJO*K0ICfoV}Re`8g$*>zu))fY`ztn1ySm*Gs-)IL$4Hl@f0@B&OxQ~2!)gF2&KA}oh-W%$$eo~OtS_FGXBT?$SeFMDR{?j(`IB@+pBR7DC*O#tCAl`nL-+nkj}a#Gpp$_L1mGJg<>YDAvVab1Zg(x{@r21G!rw0L&GP*@u*5cBOr$x8Ye{hFt=S24c)H^hMS2Q#KPRR(m*N#@65NZZ94!ZT?|)tw^Eg0NOY?e$P;<=Mb)n3ADIyK^5s3<g(GkcwHVR1vJ<1fzk`#aey^x|Z;ni(I)}J2keLboQ+;dC4rvcHSN{?)^j&fI*5lLO_$Yhx<vN(cAucGu7~s*Yq+8K%Ps!okr<E+KY;zYj3CiqzK_IprpRJoog59D5or}$G=y!8?}yd>u9O}ZPyxN{sNm@oR>~@0$o7?I?hhPuz|cui`Ae!X#=(Eybj`CjNzqprip!6D}rSVhjH+Vs`X-IXJEdy{+-wnV#1=J{bI%2rn__xx-LchyLSeFW&_T`;JW$m7TB6<d_!FRhH7bns1}i>6r=}*in%YVs9ms5Olp5c33sYRENf%*qcd^&`_IglScbCswGD(LhhSlpnW;LQ&7qDV3MC!(vz~R|b;{7r@oTG1%8<84ReuD~H!uvADNVzrL;%L5c_aMXB%hvv90Xoe!P)~L=w&2O*C;E2RQ?|)dfMe7p3GSx+NuyIjIBZed!Au9m2j+8+h=DoXnFY|g44SXn+Wcm)(weNTNnj$i2iZK`p~y>c%Tyo5tVZ4`VHDf@liN`^~wpoOe#H5?$O%wffZ&$N15(#nCI546yWl?Gsug&y`+p{2c_5zLxkZv>Fw@MY=ArI-2oK4SgnG-l)Gf*5mCaCD<U#t+oc27sM#_YJ2!?4VScd}s#31i+JQ0{_C|<nC&_uiSoE0>eK2{d-*AeB=v+wD={Wcn?#k7)6mk8@$28jkH+EhiN*59{0dK@&zph7Fg_5qsMx3Q2bhmtUHp3VtWDWm@AoDSLaOT~=;ME(<bYucGO{r#d>Op-F2mk7u`(3cI&#b(Zzl^(&=w{qKs`fV^%$4@;$POBQ*f#t*$^-0;;~<?mA8UWiCezFKXIwDpU%qAP-iGQ?s`#bJc`%N4iasUhTD2+d;-1*tTz-(7sPODLI55RVSvD3*tt1!Np_b}afx1Y;@+^k2T|}Xd+q9}6!3`Fugb#Qf6ab0{JhF2YM}6w|8a74`hM%pRE>yj5jXj>9Tq8mgz)<prNI>*6GlNr8Th<LB{h}j6E|s@g<o~cO-9y1lcTrgbBmAh@51CI_LpVfYWCEyonqdOLgsg^N;(@&{{b655sJ~Yvj>!^0cTkh;19sAiqjXPC^esjM1mvK&dbsk~>|SXskJ^2E$9t@yin$lQwEuP<kj<5Hg_G<;jtGPFt}x_;-u|Oxp<W7x)9$fYZ3E1S(8#If28}F{J>y}LUlDMYF*<qa^ytc#V9M@N3YdT2E@>^>q-P}<7aTuPzRmGc`M#u!$cD3>=NH+ZCd@u+&xmZ45y|A5wZTcF8)Vhj`Q}sH&Yl{_q%e@8)ODQxk<ZW>?kNl4zRhskee;OqzwaY9mGiL=D%n35s4Be8htt^b575`?i6gZ-`c{d;0NuNpWVt2Jp<`gK$sX42vC08e-KkgkEF5^{;hkDEl}L9wUB162O?nq|LcDJ|pUChC?7GoFU9T4nzYyUaga&4w<H|6oy<heoduT;p{lWAQj%@$l>YTu^N<&=7a&Mfbd}Y|?M(zj2Ow6kC87>_>*B2ZaA9?eRsg|vd=<j{Cka*@f2#?;Qs&ItReQK?Yf7YrC6u>i2*r@o*keR>EiHEzzzVx)GUp(5=_9^1{%y0&RLiz{L@28ATX!bY}h_~yex7gzO7|f<-L+HYW#S}!t-b@-_-HriR&rF**^_b#@S|J?0T20BagyUzlL2{rVT9EjphbXgTYf2Y-)}A6bdSOLP!)Fg)CWY=#sH*nekW+!5Qb-BvSAQS~BajUhd3Q#bdG_FKh<qS<05%m1VcU?Z_{>m_rM2z-4_rj=1a|P&5N&XvMzil`1t(qcD7KSD&JR#SKkEOSRZ<U;Mfw$)g#x?o`|NSeDo;0Xz+`#&t-BK$ovMEsX4cHwDgFK}_^xHY{%SNAIN>SBhr*OGzgGtPy)N>4La-NK`yI0O!L_%9rm@|e2I1pa(psJsjj|iU9cU2vk0xOjM{IqMpDh)f%2}X{YBKnuVLD>E#-m~X4-Z#*p7vG{E|<y8(k?3m^s1(i6oOWG50ji2J|<BApyqtvD}2D{X=<yt7P)LoNvZg~3zSyC?^%$t4oUd6?+=c#d{{e)PsQzhY6S+|*d_IY>BO1JUiWtJq)<vBXij;UYUlVE0WnZ2AJ`6ll>`QDB-`+~=?WYlO$E^?G=-C~XBPEHhizs-qC4A>4OA8m4t`H&^Z-bBluLS)l%*NL=k0n~Xx;w7pF>$<WezNKESQf^3=(VgAVgdkU|}f=s8oS$3RfXtl}*0HuU-6vb#S!kSQ(detD<?C*&$wMLY2`Zf@>z7Sde-j4MJ&jJJzV9DC1@if5bbfYTqy65E@N8dt8G%RsU4+9;e}hI5Gt%t1{<HhpAML<3!Dlx1fYQKS~SOjx8_3Vx`ct#whCl($F5%+iP9rr#K=?{87@QVKn3p?Ln7f(ktuKF(imFCJ*gQ+N08av4?D4$@5OhDt3BA{_LzQ7RseYc|YM?7TfCK+bAvlq=Tt#ai~RB12?VmFOc<z1i7p$Yakek*EXqFqZ^-cTW42Zp|tnS=#~}GgO2IaHA+NU+G}~I=wH~vqn5#Y5Q}H!iF{oq<4qQ*(3?!TG_p2G@_W1e@O~@I!3I<)ng|@jD&BC$GF1+tboqd1D@NnroN-)h-PPqgvTVgS1KRf5em4}~)!B6mo+OO2MmYo&%p`6FJp_A0($4yd!B4^w`ygqc-o`8PA^rAQr1vtX=EisGC+N0gw3QIXe(ex}z$J*I$hqD%MU>6PsM6h#jG2DyTUKl|7mvKCgdJ%+tB;7505EBM2B8+eoxt;I7*Lx^6rH*4tn<%W1s(kqCda-&h8^4su4hfkgU&i^w5lwr{4z>nc@>KqzZ%s3)g-G_BWmwy%L@{C3(>H~GM3d$Rs*(usj!I6OB?lb9;6dSsfj;;$JFxnCF>l;{V_EC^y&C#zn=AHtL@Q!OS>AlVjHd^`;`{Eo`C06+Bw$DFnF+5DT&!bS{=|2G!rh^W{fX4ZLtul6k``r@*N-{&%CNuvrgVTlf2r$JR{v?vX=dyoi+~pDx;ND&2WeN3*LFxV`D=;#ZwI+*X-*zy)Upo{}@mdGFjZ^PYC%95osUAq!v{S^65VE0>CQ~5#!7WGRQGK&zmq4B{(kqYpVTB9skJ35AVL71Mh8{U1cr*px_okP=&gLZc_D~Okax8W-;ar-6?X`UqUzX=h~FpMx@!SsZ@sf>ZkdCN4G(`E1b|-H;uQ%X_&2vs$e8q`QFM}Ab>bUC-x5r`F|qgdQ#gi6v7oT`_N=*h*wd!tMp*NMk^)dGO2WP++uhWKBo1^Rh)tQ7gK#0k@>oosO3!MgLyx@S03j6Wsk!b&s-nZYkCKLgkA_au3C`B_L&R&{SEdoB^EfV8ZEui@krG0{zckklVLxx<xKtfp;{oFV@zPzGUa2^;J^~w-#Tg^!LH19BMvKew|xQy`qbi31rV1p^u1kiDJdpdOt>)ItAhsZ$QlurkD*P{`llbJ2me0+n#8t6bfjJZ)@A_nuE8zAnmVfAPsk;NT8=@EuaB$zyP&!7W)De{`pKj-V?77mTKpzIY;(%4XuHEdNh4AVDP!oN!Spk@25(Pi4-dLA0ZL->+&P+#`U%z#0Bd>m6q7oA0HWZhUn5iEolMsgja?l|hxfQA>A&c6S}Jz6nbmIt)j3$->@CHt$JY+m`iNk!YAk>Tr0iU%-5z`Ob0#>YcAtN9`wMTlGpfhWocPF5d)g7KL#sVE-ow*!%lB4L2FqN<HW-6w!C>@wEN_ibQ4viTnYJ{9l^p(}lp&xvY0(di+Nz(8Q-$<M?+Yw$9{G<9=E-Dm22KbFQt<ktj{*7F{?l%>8GM8AR_#M;U|mzi7}fpPy;n2^IwV_^_9CATj3zz!&`)wI#b~nffOl0ekkQl~bF6+>Was7QS4=z=04NBS4~kKrvJIRHTv=4WKxJqRkvVV`+c`0%m3o5G{H55Z3Z5#B{lnja_9oAf)2ROZ&9wA}*s1YldC+V}FJWN?&J>7<myf0uK=MbanFF5v+Mk%u*WAvCtJfPQS2`Ti-h`htF~}isCQ8W#Lm_02f<i*tyk8Lx=dOS!)I#j$IW2mx;AUfwdtz&f-*sQiXNf65G~216yf1dt4|%}+AF}TJILN&zmefaROlIqt8duS(uf2e6twi7O$2IkZToav|ga3(GHL%118H_wb-P#)ra*X-u*qa+6)B>^K!f<>nzurzc)x|8Cc#8-vZq&hu-77prO0{W?mVL=4NiZIPCxsyaq;Otd43Qm;Vo6%5AHH|bbfH&QrXzg1vzek@967Rp#{k}46Ag2Y?)nQ0gU3rl%-y(ou#_J?c^Q4mCd7yXfP$W3?e#vbLR~6a`XyBXlB%%RPeJR*kSmV{VKW+~skYLPR(K*FL()nE#8mGZMW+qcRQaWSIu}Tb1djt{47Y%pTIO8`cPoxh2l(`qWq+mmB)xhp@EHU7$2s>!5U+rY<@j7x>_Li9WmJ-+46_Q%jE0l{?_GqyoEdWpv}J`&LmdGz*Wr?pSX=YGs0#O>tR?M?wdsmoK-}?KJ`7$D^&3k>TRKrv7Pm7@Fm0Y#0aGG<PeeX0zy=q;!>!mKL)xHdn?sgj8NS>_yB{kFeF2kn2gYUsRaW$d#KoN<$2SGR&i>3d=RSjLKx7cYII3r`Ss;9yPaM^-3CP0-q-l#;x`$HK?R6TB0GM7V>&qp*TRt#FAVcArOiODW6kBz-+9e5$5C>+0NQdeFwH<QI4e=x%F|O7w%c(gQH4+z|ga$$bV#K<O-KYI2g%vmD{kv0LA`Z<N*{D4crzQ>*l0XTC1X|w+5)*j_M9D3JV~}Xq?vpCQKa-<5VS>b{SNsHtRrKY9RSz?C<j>z|_5Ohhn4bWv7m9jbcb*P9sciDeeF1Aq?EK3XTPx(k>U#9;RUU}R2n$xOrvh&rKBK?TCg(&fy_eR{Z=%6p_17d5{Q|Vi8x)?NVb0g8LA)VBX=9COdEW3@d?9k}Y6m>TjWD2ALZ{+5H$`W=0h%^)aiVbDuxbvxj6q7Te7C2LpI$m9!)N#OPhAv4Zj7THWYi#~2L*8}1fVgztxS-ra+V=n9C$qla#T+I9A5NIT($%!cgK8e;?UUsc-;%QHyg{gZO9|Ffai2>HTR!wQBqOWgUBEvjwX?Sqbqvhj}w}<8vT?KKoYyB6lPZqC9@g^ch1rt#!f%ft};f>220yun)R>8le(;VX0kRQca*h`1WZO&al=s8Se{%|v9V;JkP7CPK=Efoiqt37iVK%6reL7JX%1vFLiB{h`TY4M#8+=ml;m*$LV>If;_G%6rz<|agX3~v6c|f$6qM<H=Ni9PPae-RdI>I1eqA7Yefw%9EGmBRTsUr!KLW#Ap!M!BHxsH@4O+q8XAyukD=X(SIi#-yjWJKx*=N?$GjdL~gmUOMbX8Obrt%iS)`N$`hiEf*zh2!O4<ae&0wn{!1hAWUg+%+OFu242C0$IOWff}rwwJ^V&_L<_%c8MtDg|NjcqO#)Elw2waltcIj=a+<f1YKe%{8nm_gk>7A;!gRF~}NjGPD(TOAgegGN568apqRF{m6B1<3LZ8hHghKcKs6lo{?_fNA;$ASf7m#Wo$^k9#cUo|9@C`G@QK1g)ge@tW^zk?*OiCAzC|6VZD7uC4DJ9GM!S3w;F~J!BGr1M~qdVuJag<zw|z2)ffG)GWlRUFLH$7MiwzqxH*dYZ7yQ2BPx+JqD2yFg~{)IjR7#jCqz3@V_4tD2*Giz8Tv^wDiussVCyRUgZoV1dQ2AOF;Mw-O{(cD>&p|(Or$ULDO+pM6*X3R2RM1x=SVCURiWpjYMj)NCl;R&c_;*>I$cHq@0<|WyYB63p;!e-MP3)=^eh6o=;8Ds82N<A=Sdoq!EJdKO|b3_wj%Aswn(;HAYhTpK;%nCErWDnyl6dkUk_XOLx>-h@=1(|sYCIOE`v(B0}~(8VQ_&=c<!SAhW@6z2rM?c;;dKN9HrsAg9$06k-|T`%M!hSd=Z?z1~&xo$Z77SstD#V?Ab>#70Oy;qmw^+$0|$l$e_Hn0{jymL61lbcFs6zY0vI<Jaf)f2~dM}!SyrZhl->D`-E-J6qv!C87O84qW}Z-GBc^`<aTU%$JCA{8nklIm|FzT&Kq0DYZQiwkDICI<2Gx?*#V)3@L_{>Rth%3M_h5pvo;BW&RKP=Is0s%)hWtO<GBKjF;Ycm-wwHDl&b{Wv7;#H)|MZ|B)9gM3|P*Nle7vE4>MKC1}1YX;7&0#Utj8MX1&V|p$!fhFa#c5mYfea!iY4wM>0*a`MYW}`^Al&HVu!P2a97(6S*q`S+lXVd~!``^;w}o`)z5e@=c&)YuUMv>2QlrRojWvftpcU7k$&=@|Ir7O@{?cpHY(L4M7N|MBCEQuu0KxYitWdPCQ6EYf_eSQN)C)H9M?`bXd2yC^E*?OB#Zhvqkx^i{tNbI@Io&gVi%hH|6@`ZDI#9sSN=8<@XqBqYQ#(8!5B`&*`5^hZXdR?>AFFQ<fJ~R!Kw{q0z9WR1r=0ZKa<5+Cc_9LSy{Evs&K4VsWbhLvI+Ded1!ibi5jIF{R7J>8C{VT=m=BTl7qCwX}1gh|BcQGyh`Uf~hJ{j$(x><vE9~GLK+`mZZ4A<$+L|=wIdGs`y8W_lb-EaA>^m^HwV|!Tj%L-ThDyJxnk+KIWf4AFX(KZIcmttN@6>?bi~jNO9gbZR;T_qp@5SSY;lnE#kj03WX`~L2xr}s0#SP=&~`B7MM!KPV$yOU2k<6q3W(Q3xnq~+FhYM6yA&7ENNF*2;YpG3AW@FJL1z!r>!I1Mpq!|ec4%r=z9G<Ax0;kxvs#g{ykhXpA24Y%Yty^TF7a_f|V^I#qTPn6?HT;=ZmbBS+dP$m-hE_q8CbcAZtH}klcqq=90xN1l=G7&J&?Cw@C|YjW)v+&!M(-XK^Sw=ACEFJUr!A?~&ZU%$a_~S)oA6nb-F8p@XRC!t=}&_u~i3Y|2_qtmw%aS6hxj(eIIvMYmJ%WP%lls?WtQ2P#$ztit9y(`{S;`_H<=LAEH~QpEEO{@8ll2Ssu&M%vuxZn!1&-JZ=Z8Kz4QqJW3TD1r+R%p;_y@J&aDyIEfFd4J#f+Rs47T|eWF&C(r{D30c5&-BPY_-wHBoEMU&_g`H+^e=FNF(zK=<{r{vR|;jzB&}ZGbB4omzN8MUd@3E#xAIEuPDC&}a{^L?;WAa&1@bqV$_t3#z`tNPVN8-L6#(}XbRqBla`M2OKTsPj;blT`JLbns5ObW*cVw0!%8<L|jfXz5p)Vu1cCHGcchCQ=z5x*mhO`3m3lS?(n>~rSrB7=~w5*n8pBc$uCiGN#lT0WcC|yI&zjpv<fi1K-%l6oK0cmZ}xx_@=ysDnR^f_iIvCxWC7Z>0-%79ciou+mQ@UaXMrwRG0JdU`ls=}79Uj<;@x}!&~B0eFy8Zb<4MP~{V6&##A0wxDIGvqDP6@h?N-1#=?e|7Y#Tya;YQMZD^V)%Qzg6_!0C?Gk>MAo&LYl1OfVRTsccor6u1UlV!Pu{nC@Dik(frXjXy~1g9L=z*#V`<&7G`{&JE&}*S$#P$o15GolGMYfXf>hzKM%RWk%s_5wRzs|T_0MH?2*;tf<l}#eRo=gzu&QQniPhlmjxRts3>+#W@<;+EL9E+^ee+K?PwCE#PzsoJz9$F>g)5IB@bsxX%8<#(KouwT%OT&FOxPaknXw~*O1UjN=%Uuf3Ci^|E1$=fc)?`e`73^wSIb~^!0hzWc|GzBZOJ9d901r`)Gwt9OH`UOfZq8}yRAnyQRrxxc^QX!*+D}#i{&dOX}BGii$;M^=eRGvPmEMMTyveG$2kzwG&np{YenbM$3=C8-y{g%Vk!WdpIgnU#k?K&e`6DG&>A~44D0IWK4qlNY&WiIJg}R;guMcYO#B<h-^PWXa3NX+WY{#Y^^mllA=4x9LLltM-8CaC3@;R6k4Tm|=7fs#(c9#a3rsnVPKFqqa08tTNBDSq{fK!rP=*Z<MK+zQBAN&Ix0DdD7e-3U+<(l<mT(k;YzMSo1k$lx?1x{>D}SF+%v(VFsIwWj)df;e&jCs{k_r2rii(>uOdYZ2jt!-VBSUla0Pk)`FGUhx1Ooxc*MyTaPZi|rJG!siSYC}Aj;p?!Eih8oRx3l*v_2^2=&xS0bq2wwqT|X3sISYBICi^0)e0w<!~}N)*9#YfL;9rVngUfM{h}Sx_c3tn@nP01<A8<TB2j59F4u<kLfl=?`O-oZh==3IMv}TJphmG=tWgMVZq)obUE#WN+mOc=1vjmN_Xuv%kTD%nX(;Ho`IVh>s*YC>tzQEnbIsAg#{0pIN!DiA;Axvtp4N+vf2J=yJjN!%Gcr@6f~3L6)$Vmdag^N!V_%z8@&jRr%VaqAw9+0~32ls(6F*&<)5e`@ptnEp)q2-Y3Sb=AQD)uvjt2F)le1dMZNV1OQGnyqgc5^msilX+GmZN;ba&e`BT71oKt0y^{0)cwp>oGFfy9`QIWCChGjMY0D!+bgn#I|P;jD*>U97#CLdIv_a0wn4TpQZ2WL(f$GP7oUArgP;U1OVQsmxB{RD@ksZTiY@Av82OfxObHG-Zf{QhCm{WTC8ETXZM65*E7`v%V1}qc&5z$V|xo(os;`<)PE7Sb8IFWo9fs6s9ZoMBQ8Yo&43bWChnzExDv{p}z8BYHLN(RY86_k1CBHiT~hR3=sThQ$yU#0!$6}Ao6-0?m;Dc{I8=O@?vxc?I66VaRl5d;sz>SSrmr-uCXt;`V&cak&Zys1ly~z!mmw5)uBYV5&p%&VRbSIct2^b{bY;(wHy|01h7$0@{mEc3}e=}1~_DlwpN2BLpG|)F5k@!+pj#LYOn1I^0{QX_G%pgQslCNfNsbwAVF3~e{NgjpG(G$8P~&i&W)P?n{JH8?-6pP7{IzQE3+6-LGY@}!C(rD1s=TqjikKwFOpNUY<X}a5-!;9x&FL(_>#tv3V>@eLFgCe|EG)>RU#sMbedy*Fu|bZ7Yt{pOVoc2b}0!Tev7gsuf~m9H_^cz63a)o9N;YwR%eBb`QeRkHPr|aTpAstNP}GN8_(KqLb!EQ;H%Fmjl@II?a=$ihn_!m*vom`O@2>b(%gIvb*sPRni>x6_Bo|?o{Ezj+dVClq#Jc(z!CJ=Yvm|U9M!H(SaifE(ZIe02Qu?1SP$^B+c}2TV+ZO^Puqy8N7kG}`~03E)LNkKmSTE_#5>>#MNgbagTclm|AVmyP>=E=dG9lP8i@(_84Tm&Gg-198^{XL?Q1(HV^RSLNZDYY7UuawosqgRX;!3}93o8KbdpCYkcF1j64L^Q_%-+%s+ejFKmpB-W&2qks{!O~ND%9v)Wj_-s1S@WN{4HUsUXgaYp~xCCW4gHEZ>E_s-#L5(lkt27y(q_OT!hp#-9F9+Sm%C<uH`>^M(b(P54A7ySd@8=yfw@u?4%Y=Z?-dZoaEW!iM+G{FamZnuAh|T7#|IIK_=IJE|5MpZ04wztA;>T>SVV+(&fBf(~%9CS8DDcP-92TXe+W{LDQ5@#93O&vbEuFN#}&Dur=FPW<Qw4YrpsEH~NKNl=*3xx7mO@W)M<#kQ3^6jRXS#Had##*%Fg&~wI^i|FNQ_lP_H_h3j>Cu4@fVIEjjnQDUwCI?9?s7Sw(5|EMFEtsMuUq!3l!U&Az&$7g<d4VIdVkb<0flTO_oXLLR$GjwHbo=yzV$M<$vAqsRJ5Rp?1Pl(+N?}xDVL=;n;SUqY>w=AN*03w?c%_cP7p~%R-MWZH4Hw5vbj^?2WKOm_C54<ySjG0iQZlwz<YMHtq5ZYpLrrrSR>Lg8?es+Rw?1lGb{|_>E{*I*b-p6_<)cs*5&?8M{;zXzO}wTkSbZu)d`Y`x5FfoF8-WI8M5VbLh2X7d#2>8+{+TNX7(Eau3!(KiRE9#j9yehc0ocZ7qE!U6io<XQIA{zM%Sl=L36PmU0Dq(*6R_H0nT!%0J7Acw&1<{VVS`8XMiMp#-c%wp)Ycd@X~#btRD>>3Tu3K=);w~zM(g*T<2^#p0CVD4Jby(Ej;L@tTh&;!!Pz~wm^K8a^zlQb*tQ3`%*4L2?i!m~9^p<`SW{^{qCkCiuk3|M?YEWaa13hRGInx6Bj@4{e;Nb3Q!-3z+A^JlWE`b<)dH*u4-l*?EpNA42EHpTnTtu<nEqEY9>@O!@AJFr0%ObZe&u6+)w(*CL(6-S24~7tj(9oPJXu1~T&=u)>cSMni+~mH6)t}u{H;P`rGvKy^>YFA4JwyyNF$+&UKxcakXo_De{@-@rF^H5R9~U4-j8-N{+_37eRG(zJZ^A9^~c?6$n*WaWw8qmM<G~B1%ya5emyBOL#lZ`c0*xNQC({PaU{)5Zcs-d`y<w3*VRlm3fwP4QTY(#P`qbb!Kms%h_oy-P<b2>DbG;DB*56>bhnUE9!z|X9Zc5pY*0Vs+1l`Y1SSx(wQM{w(9x_(e*zAJ5!9Lyj_1<nw?GL4$q3^^T##gGL24T8*DO<5LX$bR;I=h=Sc5WND`~DPDi$7pou+VM1f1Vxx*<@Ydc`3~9Go@?`N&l3hyz)-*W65>FRC+wXA8Br>yjV<p{^US(aMAhg!u;WKW-5PF&eP=mBd0wK`2dU;0If#u&*!W`e>@OboPwUBo+O}O^C^@t9D@N(qOaS%L2I4e==r!vl+Uxqy@<>dz}a?1?+d}meVU@bz@eiO_1zCBAXf}X0S)^a;aV11FtyI5!N*pgz~oJDo)Eh6I%{OT64upQ<FR0+ja!Ji^2of#<*|}=G+4geiW%}6vV`x0}9;<)LDi=0C{TqG!rGL;TV$SAm7flAi*A30FIEa(Sq9&@decsk%Gj5dO}ijW4(}?4NZ2wH-VQa1gaAHE6)twXu?E|_J)>rk9iN+z;0T?{6~4~rZn`~Ul)PME(Ay}I$Cvt`^a2YVx2n5DwtxLG!hEVXOo;%877O&q7U5_@0EjFP`p=l6c8KP`8d9-Xnfi!pqfM9&W`&3QM0mM8YPH7rKcZPXI8zg3Bc-q7Oy7zSgr5<RuC+W1wtSs#6asgj<~06Uhn=3VK-Qa(wO$eTg`CS;-E4!bgH}j0f(+Mv99^uuw~IdkwsghS?a0uJBLsrA*Av(8<4=<eELo%G5TnHHYq37wSsFpzN1O=)cGw`fA3g;z%djFN8d*(qr%L3{7qUx!&%1BF9^<2k6R&r>KiHEKGMNwT87Hxio#5@skUp>k$D`DCZGOLR?HTz$h`n4fBAgJ$*_zQ^~jS(SmhZ5&n@P(1{d#5rX_-g!-8N^o6!*HJ-)3{%+pGc&vWG_S)`G(Yb;1whZ)y=J2>!ai~#C&?3;CtiH*P>-EB=()hjs}Q`K6Og<`{Rbt>ObQsWOP8bYMRSyUCI$*XKHfuW!&LspdS36=c}JRGi)p%rV8axj#jX2f%z4P?fcYg)q9IDOu=B6Nl?W+i+SWM}5TyV3-rTbOGT0Df=?#IUT<AAxIAwLTI0)(*HPk4w4M?v+J{mjXO|f`zPMA+&x$KK)DzXQ4YVghUHskf-AEQ;17pv3-_WtfFI>(crlRLFaqs!yquwrZ!ps0K&DNZg*XO*ezHlu3bN*axL;=wa-FXN(TMF>^Tq~B7&{&9wxvFVkpg)3=>4BKW`KmA%Tj9@B!vEey%OE+2Jy_+C2Em0U<%`Fx+rtX(@jkw1#8(;Zsvi)QHPNHL-yB6~2DS)JJV!p3(zNCq`ProN}4?W&{+VhQ@TSo7Yrj4_;*5!DJzyZF*2*v+Ze25@3(PmVO6Q1{JW?+Wl|DLIdiO(NooQ?D8*XX^$tAMS!|_SWJY;PE3-=`FnWy5gt&rGdf>aeh9a4wM<|e-Ea@03c*S>O3Dey7iP);8%eWIsfq<-<(KQzCdG})${E^QYf&v#0r*|29VUj;WGra)z+`~X2D&dAFR(p;v@!6A*k=>k5AEO~(yQ;URRjW_bf?GJ8qU-!X$Vch%`mi?r<=}!&@Sw^+^~k6B9Rm3BDg>KQN^(Wg6^~iiNc+3H}J^<pZg=KpGSvPn=0OoozZ093mZr{4^Jk0a-9;4oiY4^gf(=>D!bqbq>0+*hL22u2IU2J9jk?t8QYUAxQn_p?}kzli447JhaXZFilp%&tYZpKTN40Nz^_s2v68KFHn<N;M1)EY7rS4QH{fmAn9`6R_Rj|%Jue1QHK|P3=rYQ?r-Dm9C~s|?OA-^c-QL1rQDwnU^lSI8L{4DonoY+7M#MfpbTLTDpYn7=qBj(&j=qQvua|L(<<@eEVWE{qwv$m_#!t81#tYhk7qRLrak-Ctp$9waeq2lX+8O9R!HN2?!BFztu}FUqn3DtVM9mfMdz`A;glCY3P6u-JFnwlLNV2KC8rJTC%_S86`?7c?=)r(Q>O2=5c->EtV0(9f#a=rM00uXoj5O*`)BzyCwyfJ&!H^jeWY=^(2JRzu7px@B8p)}PcSnihIFd??&!(t8a+JRJ_}LkS?sg5p&}rSBlwsP+4Ij++7J>5-mIV5HMfhB?#PVuk7B@}6Z{wuoMM!uwx?zR>KrE|@jDjJ@WuWK3yjGQ}x)B`6g}m@*&_fz2y0Dcx$e%vjhmmq<KMx&QM~l$n0?n|}Yah%b9)Uf$p&;lrRhJkC{e9^6^vkcO&b^a>V?<AJWiSt!Xz<fY%zszT(L+}5|M@x!VP(fK13g!2s=W0qyEl@%+Fy;6;bzbQM0{FV%iXQu6SrHxoL_SZvE73kgu`-B__0=*X0H_pfHbhS^E=Jy$a4F0TM;i#f+#hku(7>qwN<jC-=Va%d@G2(cRJHRj3B>hTD;wpHHo}&n0{sOl9~PSC(Lg{$8g+CV4a{MMAdV0w>a7N678^nad4qddf%ElzPzv{P5=6O8}k-WnvX1)Tkv)g;zzYCaIS<J%J{#P%8d-l`XLIn`<*tAt_(mDpKLAK1XG<i(KSss8VZy!ii5)n5(;NtX6_3%;($Ef(?>OwY*dq`Cg$FRc4iEJU#&>lnGR>z?4(Tt#q2Hm#Z??by5dlzqzm%x!-S0$z2@q1Ze^{@Zs_cWlD@g)j{g+Hp#7P1kv%k`4JtFuUYdvir!++8Oi5^}MtruSDc@QqQEJ*m`C&=n6BEvhq<wtN)pmcbx{6mx5^*4%P`-nfGT{FLQn3gW3DK9&d^1>4qTFwvRr9U{WpUscw!g$+OTjN*LjC0$ms=DnN6R)nA;I|PZvVlww6!7|iHHwFr3mqZ+iM+xZ+Sow+L#FCle~v%rKi*96AQuXD>wW+UKr8Y;|tYqTZG7__3LkK{M5AwoC^<^z}qXsnE#)zGR%TcpSVt8YXv(A*BWfe!Kj<fcEuiZku)a=P(>!?Mm^CM@X(x-%$=$^D@^j;wf=~)){QcnTSm?8%DYjB<`0ZUyrgv}!%2(N^2YoTUo|}S>U88|Fiv5!A}G!vQu>t5Ez{cs<-aDB+sC-<PGhE;tftko?~Wm`2+*E@nyD$FcTzULp0tc*8d@vUNZG6#@;;>V=S=+E_Y404#tEeq`5I>o`KxJdEO=t>-fwPjF~~a(cWiu*g)44Kc2T&}4h@V;asey8{EO1uTkNq~4+?r`P`LVImWvS_V*(bknq&EbiuOhOhd|Tk(6wVaSDmYNT%=)^nnUs4wiRe{SJfN9zNd05*^6f#3`ilYot+V*s`poo6~EF2jLhq;bPY_#QE`fWD<4Z-Eo9$Eq$)~Y0h3yLO?t1qimk?#KV5!o)5KOOJd9=Z2N1<zIwkQ9_ub4S4wv)5uo22PqH^)c#MReiGO!!SFxEYL2R{m#$fU@rYf~@AnDL=3fu%3w&2VW>Tx(Zs<ef*c45J)yydoFEHhcGs$cq)Se2}X~2mk`9(2?8Lz**%#Q3c&mW`j2VpCj}^%3h}I1xKt$OIR%ooVeFD>QfA4p}@NqXeMed2{6uw*1D5^WX@Jj`=?@_SY=T>qjqgYU)wg?Alu6o`+xWbQ<_y8_poCC9Hk$nVMR4%N63x<9(8R1o^d*)?Mx;&gXe!D9GpPjxtps1{F83XxoIm;GyRrZ?k>^09LV&d!z{nBAUocV7pj;D-?l1pdY`v%bJfdQY<m9NhG$y}=jsRyqZy&1DzqURfo^9Oqz=+`2$CTDH0MGk{JGK*FJ?C+>_|q3{HSiy#U;Bp42YlZstBjZ@SOtC<d03;DeFLr;Y<17ZE+|`&rnl4_xB0T?;-^_S#&uE4Q>oI!w$e5Ixh><n}5zglmRe~l+hScKJ?Y6<qP?Su%XuOA8;dA^SpWDExI{OGI4o*nTpuKs3O!BpY9~v^t|K~)+C3xb=*S`>O-Lf2YWb;;^CJYHf_)<4b@5oFTQX~lTJXVSXl`T#N@0@%|zM#{tG6Ha3`(vOqhZ5rXu2d&hDpZtw#h`u|q5D5@c2x_gcPi22u8W@fDCq+XmMJA#m3JZ2@+`#Y7+ry-{SEte4czeYXzmC2BI;f4pGiaMWZrIWJPtOlp?Lt_=7lM)-S4v;bbuR;H@DQv+g<n0<H(YFP)!>n46u)%b)Jw+T|r*UrZ%Z?mrlAU%xa(E@~4#%m!)Rou;^Ew(ggG@q0<3+hHymr7mV*ydZi;DLT|fQWx`2zn9|<WN%^@fpY{setk3@^=?DA}G-kxCxLhowcY&_khRPDGw#$`fIOeaXb~I^jC+)$bW^~<<wQ!(uQ`0$b~Yvf?yhgteB(!Waj9FdSAo?fQI>iUI8k^H7H{uXPfg9+(X%#-7uDw{@;fu(PBGP;tLn4M2Yy<?xQXyfd22&!TNE7D`jl#vuA*v9*mH9%=?ygS6OBp%1Pj`s|7gVhTRaP-V7Ad2-h@UO5SgvCgIwmX9#s)-{Pbc${8Y@fM;Cd2JIMd5z!GGE+YrQ>dyA4L(Vh#kh}1AJPsU$hVb42t7X+m_dlqPKvjRdufJFDNi%jh!A}Edj2v#k02wsvw{lZXT=Jwp>*^+nup#1+J_OA3se%#o#(!?g7$GjzSXW(HR1wHLI*V&s^kX)r66+Y74@_&A9&#kg$ix&S6o|)-ZVmN9a?Z%81}2#E10qtg{{;%6!KqA3icmX$65h}}q05D&-Cy+vn1>)nb@1Kx*hv;235ynU&5<L^95h;YY{}~1Q4Iw2Qu7cmC=wa{h|;x#Mc8xZn+_1xtD~}YDT0*t48g->6bSFc_$B4tifq&mT^s~(m_mI;d&9oaJ^j!H_RHitAsaNK>QT(fBV6$k5%hXW84zIT-djg56$Yfcj_x}MjyhDbtBc7VkSV&Vh(^FtUsHwU7f}jM&sSg#m8H`~8+bMVn+W<g>#<gFrMyn6Q?NwJ#x+c~;o>eOq84qf@ZYpPb;^sx9ak*pf_H7dsPt7)>=p)Q(%^4s41lwh7m+!H%@9I7Ubg61W`f2jC{kE4(Y<aMolaEFr%U`59d!%8_}rVPLr+?Xiby(8=zlk*<Wjy!1U~t^W?-tTOI(ycZ&7xVx!SEUCHlfN$4rn$1vuWY77eb=u|?l<el~Dj<6Vqw!2`8Sz{wUz9<T}<j;5q|m_HCz8CHN`>X_i5<Nnr9at|S1W|nC=jNG)-2H)@hM4w066<4LuLDE|IpDT#p;l7<SH{o}3LA;E;+p}o6JPNGK;+6yP0Ow>dHtF`Thd_D|RBI{jtdv;I&s5;~{>U3s9$k<qQ_Wg)dI0w$c2K#SWg%EKexXO^q1P0#Oyv>T_~B}@AnRNWq}djzVHinIqz6_Q7q-)|pJn(&yDfpAq^4H4409SKDO>L$6SR!W;^)W6$FP1akQgmuH#QWdr+RFIA!>rDs{juN>E1#OPd8CyGFYDYrAY4Wl790mVusNw3(iZeG9hCg0dx4Ac*B<e*Sa1CTVI1Wd8nC>h)?6SXfeYbjD5fa9^rcqkv7ccu9J#<mKh--$M-VwwZRO-lmYSpb|CgnIu?!HMeD=yrQPj@Cf(Gh0k&y@R!28{9dl+5e(@B}6=u$o3oY$`5g1!T!|AYTdB;X>`fZ#$NfCL)K(HqT0`@z6QCUgO`HHU|$bKLLC%qPAnsmNcJk3C2v>oA!#e0WQLqlkMm}xHK-y+2uSq^NdduWyXgg1D+4N~>kJV)5Z|NHN&G&<6X3QcRE3o7Bec?HH;;Nv@2za@IOzO@Do-LleQXy@c!h?6D+;*^BdYSGgOdoTd!`kPtFS2~BmflOiE6bXnfrjAG{lhl^LWzA=Z&CaA3;F-XH-zNJ^@^V~;a^BqFxPqFwk9|+u#XMNB74~*ZXf6pRczFaP5`#RZ#P4lGLyBxuh=nqULh6pBTELvuLg;}8Jj>k=X4y_Iu~q^QRs^4A_%qf?X?q_LCj<!(SVT}3Ll_2RBcZ6Fd0JUGW!t!nuNSb6UkSGDP0f_nLup-qRKkDCr6e$l#CZh#>00RM=U^*boYg(Dv(us0hnu0PoEEq2OiX)EFSEkH)rKT?FG)!8XC=T7&WD12;86M+wk{R8N~c8W2o-Kjp4fH3>VPM`Ef`@io}|_>`cWivZB;>|uklV*RZt(EL^fpe&+^-9)hc*Lq=F^aw9X#TjGHINC~-idmCO>1(Jp&qA$xwzQ&%OGu>N9`o!zaY%1_himKdHxYFtFn9%vfqw1iE*^0xmDrC``Sa1(`t51?=Q7ohm17{pAabH*uKB(5Y&{53a1OnosZ{QsQrgh*D#daj53O+M1YvgVXnQR6v}BH*xx=2qz*ku<=Ry}9npJ=((cltuKhq%&}SI%qEC{#97Og_9#yi@-rZzXX4(J0tXLP^D}k9?ovQIw#jUjf9BWUm$L1fbiPQg6iDfws>6rFNU()lZ?-wuX2W;09^=L49n7Vfxuc`xN(&H&*v48X<uCk<)lw;U^+0-;?&{8h(Z<PzonJRx66b{eYL2C|7jNTUN}Sosx-6P8_9uLA%i&B(35?`;4rCp%~~&zK7599<nwW=KSdWMU_9P>BRp@Dv9jrz-nj9ehIxsrU?x)ZH=578k!Kh$9zB!4gX9%Kd^Dn|vyvP3Ek&2d%8-#i#Fl`YgoaM`_>W{@B7O5AetR&C0$Cayf9#Nq5nupR7%tS=)RAoP!y5kTttwkhT9II^sP%HaYG*RT_?>y1s})$9s&h)gX7K~aKFU2i`^d`JKZj(uYjwyDNd276n`m#7<@=o~`BsYtw|G!9%U=)sCzrTgDH8!8k`eW@$(EqHG=O3fPRWauV(>OMap_5pJ(yf`mE34p;5Pz?x2A3&Znw*a+5(DF{hW)Ou(jA7?^LR03MUr)0aAWKwm9da+r_f(fKAQsE*V4$+VGpC2gqk+qV2rF;N`a|^JFRmnzI%j@-7JN$*9r6>LPP}#dvgNABq^WblXxdU+6|1J!JK6P-^7LZ8e>xV^CfvUi~>n_i@-)YwjYnWsm%(`o@YvmrH_7^<Bn=h_qa-()YW}5-k-Zl~md!qB`eT`d{}XkQSUdqVQA^JPG$lc`Al7%;Q*=++5D{d(s2YSfa`l^@=sQa;ouSgqh8ZL(IIR*Yv}p%&B%{J=gY;sb@_o(9&)W*~+#7dV2J1jGgg{gR);>4eWgR{Sk0P{&7HHKmq}5fMF>#DBYw<i)V0{uj1?P0N=g?>N(qH9JCMw&6qSG-EBGA4r%?#1r~o-;lCEl6N~l}q0c$v4(A-wl8PR-0MT5r$q1xRei1wN0e2znHVAJV%j7N&Xtn;ibmcFisHR6rimLxecZP}cdMGzd|Jb*&|33|ec=a+HV)TECP;JQwu*MWNgXeaYkre)F1!t>$|7O_46b^GpKg9U-crrXtAkSeNJ{9u+B<o6w<xfPImjpO<I7hK;YsUPJGku%3wPBO(p;#tw;0l@oP5{sFsXbOIUHbJOJ4P0=RW*l}ql|Mqc5h7>_}k|_UP^EC8pRRG0}^pX7h%TyJu^;8tWk&PT_KCLarAiXVaZK3DXGjVWQ!WQnfJuP7<M6t%w@D<xUfD|Sb+g_ZdW}tI1M#`vOh#THOZ6xea9TYNJROs5>7zy$`{xZy5HGa<r@EQSKJvdBtJRa%IW#jw7gd<9?o#^!$GBkGck}I<Rjokk59x;Wk!y$I6?q}k^oqn#j%XC5{OxZwEgPt5d#%-#6y7%G=2l7QZbIY2}%4*YWh79PrfUPT7F;vXgM~!7mlSW(6U+v$tlJ!w$yex&5AZID|P~xNJX{;<OY>?%I#gGnJKD$$P*2_x1%`7+f<7c8L~px5x@?S;gU=QZh(kUHT~`58oc8wZ)b0o!(XfTHbZdWZV&Hv?9<H~K?8c{&K>vIy5lv%haa2Krp$>k;4T0k`0d^xyk@3p*)gCNKL7pZvneO=uw%-gNqChnAtpFLD+s~_M0r!-K--PHx|JQ4Nw}ygp^w*s;K2QP7$s=nR^0k9YJ;RoKs&`Zq6+zPKuJc?Pa>`;&U}~31n$US5GXPB-~uwQAwk7zug2`)m;{iwy^rRuA^`^&Ggz4T5(L2&xEwQOR*i3i=ao4QQ6f>&C?JL1$+ev`7A~&ME|#h&OPRBy?KY!P!63n{8jdrNj_!&KqY<5nkx>e^Q<{1#MJ>`g43KDlK;@+%M<&n`h$vTE0QDl<U(tBT^7dDTUmM%X3n9eeBXkMkTnYq|)@GhPn;EaE))oc|jt&Iu^8jYzbu|!^+W>&{2~t}=R1y(50{_YJw_^ZNL>~Rb-Pb+qQbr&X005|y^wP@SEV+xH-ZTIJ000hX0BHbb0I%~?`zsFmew|QiKQg{vOln1vDgBpM>b5A94jR2k7<h*oqYWrKD48Wkmob5~Ok5qrXyjal{7_`>U-og_fVetHZ(j+#HL)4m-lmE1(bsp5NBU6C!TdC9B*=(+3ghO}*qT<V1u7H8C;TN^rwd~yRXDEZ4t*mfMv9noeB-O4`d~cdzLNK2QC*Ae!^dTY7>c{I#E=sGn?X>O&=6{MMiJIIz4)0@QK`l^e9KH!$76a1Rlr<WlP`qg^J3!iof=2PZ(;3LeXUB3K{Yn7DP+6VTGG<mZ~vh@uO*ygTx->JyZ%~Za9misIm__HKEWVeQY~*ReSNc?ymYIMH-C`8fWd(TfG40rdftHZbO@a15j+H&<0h2ssJ;m^#XZG&E$mkfFeH6AiDqV$8UJ-$v{vgHJ)eBKzSNGy7JN5|i1C#*&1tnCh*!;a>(3oyj2y3)vxbiY1-&1d5usX1gk|GwwP%U4>tWh3rutTfg_L#yUw^4Yv^j_St_li1XW%?szII*PBhl{ucB&oU`$;$ii^Qn3+g6UC0Am0E3=D^aq{88BMA-piME3#opbFQ_(WG{`5m7?e5C{YW2mk>9A`k$VP1d<bM}pp78_y)iQ)UrVGDQO-C2qiyBo*IKb_4Pd7VRAQJluAY(6GE0R3q~OkV|LZLC4(Z^V}DYh7-c(NfZ-3uev`1qHm6wUKivFztc(|i?!k&=eMXGL8U@`BjtKS@uJfwLlxLEFs77)Vcl!Y2-9At1hNt~uRI=ku<JFR$!Qh4TjfyeH~=OZZ-a<HZHe<?=lkA#!044Lz5&4q1XWlB7E>NHazXBvwPA)4@p>?66^5P`O*J<%a4QBT!dJD@3@dFOas;y3J>vHmMsEmRlr0COEo;OaY4M9L#OLuU#m(0Ig2U26xfWAL11{ht$3x*VzFr$p`+W&?`5`ga`4~>AgV9dCL{RYW-d2VAkJ&K4LCZTwdv&>Q<_6^$;)MC|Bu&$*%|!NexjCt`%JQiXV-HPu_j|kU%#199DXf?u771D)reSHh|CMFiy_YVqZ?u!Nid*n;QpF{;^tEL%N3AMC7<l^y1jc})8;(v7hr6b|W~wO&QP}^4>|>VrX`8__Ui*O(DB(rC0bC3Ju`Ki*f!Hh~CzqXY^ZHh1!(Z|{k9Z`YBh(f#|8}05va-ikGFc6V2OB{UR>WR7-njZb*Vo#qqfyTbXZg18B8rU&V5<=U?^4<;+38lU;XE1gEuZwd5^0+dGVsf#`rxt?#8<I$xrbthCoNa@11x_*WsHd|!r1qv)|lkt9;iCzAT%jfUJjP`E^faV220!=;@3!`CS?158hb3LY&+aWvNVR61T^Sb6}S+4gu*JcLJr;ojw40_S!Tf?kYzUQ$byoVx!)uSV&Py5_U#zAStSZPBD5woHUb|&_av#0E|Y-;St-#9TQBP9IX^aZL71l?lofi{3j2Ep3-8f)16CeP#rbr(#B%L(S1oOIaMLhMz((yd6PWdAg;`cn<^sC3Go6k^1>1?2Q1~KV*W~467=!t?ye>_KAA(#mD9Znu2{~Y8rYgaU?Fnw)>Krsa6u<f7$3|rJ>ym-x4EL|COTU?dly07e?cES7gt~TF!H?=b&rQuidsdeV=k@$N=d!%mvN<0`F3{aGHA~Ol0y0rz->pB)RdrNUnq=IZz$OHzc<T$4=XcPA-Z)?7A43y2#Eo>W?PW^)_J{&!Ff7+K{k;k1K#E^v{dKo9UQi!!Wf_m01IR;RDor?rQVOfQeq=7re2bQirIsvqhAP--@;^}yhr#u|wFOdQ;C+HDtcax{e~>Xjg*f%*08<XX7PO9768r!B9}y!!%|`g?^+`|{oDo;D75s_=2v4Nl2U$Kl?YimCt8}e^)oPjqRDX>+Oh*WP8VxGS3MJz$fP_f*E$w+=z8c}nss5ESxR3xT|2MC%E1*!n%B`V89ub*_Oar%U))3suIh#0lC8y#*2mx?fh0WtD;Ld^B)g<7BY)a1XafTTkL%v^%j`b!ueIegmi#8wcJ_=B<^RWt6+*;u%j<l|C;@bcM-hjC>6BDF*+vOE%QYcIIl|>2~82EIyU>I<VBtP5#Rq#j^WvB;==}d9NSvmX~AjIcpHiiL_W&E-d{{zEZ0Vky}9_~E`+)6|e+sqdI>uoOe&<-#ROhFXzM{SOczh@22{obstfS@+~7Y1U~Y;bcRk1=&$0Q{E^(TYuok_<dd8abR&S@2SDBv8QBC10bWkS~dZ?Od)b;Caqj?W|#0i9QSiQ^1h9sT=>5u&PozE>3}(P%j*x$DD>W2nNVmVxA?S38E?4q7OsLqNbviD7Pxs7>^JrcRSo~B)=NP*BibTU36!L0DR89#$q+AIjV%s(({{@)PGSsw@>d6Ze>SL+RAMN#cXlVXHkF+>SxI08&|a6A_50-`dIm&KJc6A)~_X4FzuXd<H*4%=a|A)mEJMj^d<O6c(N(_P)BY3kICxIfI+*S#F@%=6GP{&d9K>R;dg%D<qY8g8aNe9P3M>vT>@K4#aKy%=0}%Z!J`%EQ<gal8J_oICCrWs*D|m(xi|V6*eeSJT0+#80m*sPft!DMt0?1fvOam6Y3gsy+|Af1wG^ob26L%c%ow(svMCIJe3=V8SU1<YcBLF{&CR84>@|?JFx53*8Kv}F0t>oz5(nB5r5E3Vl!d$a+KtU4b7}$pRq0U^v)KJ!EVOc%Z{&+uehXHY)1OxM%lHfdQpWK|*`nd}VYE$C((*>Q@6VY94NJDDrg^O96Tv3l)#f5UYEO?IFn~Etnzy=K2taBJ^i?Tj4!TjpSSDc`-5o5QHQnlVFuL`!PfoSIajpU}2m%#AZX}dH$IS5ogxR^Uv!b1CuF4ZvJr-vGyctx?!$Psi40$FrJaThDTjZGuy_Q9QQ#MCKnjzEUI)|~S@Xp4?-k)@H7h4X%;gHLOO=UZfgUR=BqY2|sW_2ZN?<_XvY&R{7Zp&kN&hXv0^G^kKR9#xEJi&Xga(k;%z?Da<6hO`uyEWm<DD~RWRsMyg!%|LJniSTV8BAAgH+him`Oj5}OF-=;HoLQ`CP^170Pw!yhoi#?(mW(<D@a1Im0Epd^I+Flp3xY+n)rt5;Dtyolcj{4F5uv18j`H6V5_d*JXgq!6$e;XcB@QLRfOSW*QaUdHsVP)p<1F}0a_6AO7;yMb$93CdaL}DhODQgwTkk0+g1bpYo52(KXb!4Es)z=H&c)@jkU4<ZL1V$CPsSYFQl^<+FmLvyEe-O7Br{w$D$wBk;TwfV9<ZSse#SW2-g}8i$|lXs329{nfiJK{5PL69hJW+Hbe2nja6OO%m_n7Qz37oeE(xy&K$(f$VH|W>zzs1*k(#VDF5@x+!_>K%7U&pZCZxl^Z`yA^3=YfqAc8|<N;Zm7@%2IWy_iQ!+W~9AeT2*Dy=~_BPvOi<yH9sb<+!N(}~&sTf_5~AfN#8pI=O>LLjaJ96BG)v<mX-bg(_8vP@t-)tx2ry73Y)eSTr14t;ZgB~PB6>Pp=p{&uGn2Sys@T5C*ZQ%;^@U_r+0!>H~{eZZxn$tzs|$w9^d5dID~AqLXV{h3uNy-IlAupj!c90A33TsK?8m6lF|jV5;yeuZ;p$_Wmy^CF!ZIe|7zC8&LdrBdHthM|sN%TNIb8D!|>ByD677E`Xaz<4GtA0eAX|0?TLJS;V3#@H^5vkBKYBrBNG{0u0DAS+7{gg#fM*9Sc8mNU3U{e<Y_mCroHj0B~1KV|#gWJ>vcXn*3btq5v)CjPso?IMh-zq=wD)~&Mg+Q^{<7rV0BoxQ=*@<hML9glW}B|0`-AvfO^&|oEO83V=1V7LaLlKBlQBuOC}RoWwDrtj}iFT(mCe(d2?CU3x+9e<kz8Dp9_KTFA+=VH{2o6STNSm<9E?b0;7Ab}Ex=C<Vz{JyRHt>vqm5{qD{G*&*?5hMIZja*UIDy@j(Yw=eomncF-_LR<H<#V7`dY=#+-_sJ0AuWC)yaq`*=sbUnmo^u%jKW69We=cU@u?di%mdV2c~1W{O2$v@E$0MGjZ<1a-0$}wKOF}+G8D*m_({+T26*o4!8dhIVv$*bz+;V~-Qy{rt%ps)Gmk;36eD*})WS?9=)A33WrtHxomOq$wkAcEM#*hCpf(^T2+Kd6gB>$V+01d%*`Qt@!kiGS(uX2w$ltj)0ju>_o5z_U9-i2;iJVPRYyU5_)mrX&PC8#|*$|n1B~hSA=7D*#Mo`_=*RGi@KT%zNLP9{q4F2@M9R3w&Ylfec&KDK3M;h}U>kfoMj(H~DN<oQ45^+Ww`R%QvvsC4gHE7X>+&8)ERbMwdfq9NK6#*1@3;FM(g(jS5&Qk<)q!r$B0>Ah3cDZ62W(@A}AU<A$WGV*@r9IQ;Q0LX}dkj-g8``kjKYuk<8C|9tU};zH4)wG+n`+*q2+yh9sYeuE+~L;@eV1?@_wcI1H2?3>BR=vp=9PK}mz)~sndY4mUhz6NBi%6~H;V@9R%8;joNH_AqfHDrQn%Z0c3Y$FaMQ2A7SN%ZT4AfTH~*#<Qew;^#i@Y!#r$-!wkRSTXytxoxeo^>!oX!v0dUC1lnEuEf?WU}K(Y(^iZ<SA_Do{bvIhxqhi25|&^hD%BPWt1xLEDN6f|93a1eMO4cQ|P7T}5q^m;`9NOQUAxiIj5<m^^A)Gqoo^_g>8muXMo<CqV^aC~G{x(_JS`>W2(*KnJ6mZOQ{#K>JgE+*PT&GzR}L4yC{>~&p`T8ViL{}aE*u4udQe8w^G|5i=V)gC3J^f~`TvgjQiMmyZO%fSXi6bYQG>T5Hk^e*Tjc<b7j<?kBb8Ij-zKX2UU!|WJ=(=49_5|OTIH@CfT0MECxdKHud<{ZlXwI&Oo&nd_RRT#OZ{_0+;2Ps0Ebx=2u{HulqRl=?;rVJJ%Gj*i_Yq~6WL8?N(U<<O8L}4(wLJ!JfZjUu#lAKc4nIP++u+?j*fgfTdJCny@ji|x*KnjpI58I9d$#MgP@#T1`fT}&Hf6ygG5?`+(Q0{nj7PO=<80g|pRDU*gajhHef~Pa^AW-XR+_&x^1b3*Mx*n#NG5v^{i0`gd@IV%s@`4!Sbc3xb$F?lR=nf>aewB6)tikwZ0%q4{MC45{Luq{R@Om85vD}%|v5C~UK!E>+T=MsG&C+Z5^|whl#2m41Qi?29O+fB(w-FTykXd%}KHMkgCzoPW_0u?B?{OTM+q|H#BC7ru#t#;iH$rC@9a%pY;|V##wXAp@V^vhwO$DqHSgQ*!@>;bnkHR%1N<5y&3`96_8t9mW<q&qP08(T)F*sxg8AW14YnFH%_xkbeISoC~Ir7ccNiaFwb-b?m4!qq9lb9oq5H{F$H6*DEFTTjkK<~YzpY+&u+2~_$q7%4B4vQGQ1w7v+%>psabJNygD6CsCtP_BHUf(h)A4}C$KmX6BVKCSq)+9%jpEg2BpO?ZbKOpGotmgxddWS&O<<$4o7U2@^sr~kNtbS;Y-(C&7y!47k;pV+<*Mk=ldtxwA=9ZB)M>0IQh$jI{pK?AkKHh3hK+3HmNPzjcU}|{7x2hu4w6trU`MfH0HN}YOKQ=(*(x{G^g@tbBQNV}=HUp`SAu)IVS?Z4EmoBuU?6B(R4YXEC{To0tc&}B*C9mV%I5)iI(9CWY5eNa3>$L7W5wY;0mMw_)W}$H=HxEJ(<)`Atb)qW{7LxBWHNlDYB_{%g$UZmKc07Ney|jRStbkCf)X>6~<IrwDB&pb&q{O58rn1gq)%y6x*X-0<$YMH{An4s(@#2L3Vmz>-wKWYo_cw4J7RE_|Qw&j#pPvn;w7T)IaNE?f;V}%~=aRY*rfW^E2xSG42UWHKu-rDU##kjwbtmH@(*YANl}!YVtwZCpG4t7Djm^Q-c$5(FVSXpNHQGx+6p#D=^sLj-g2`m`$tWKI_lvoslfYe{h2cXn7%)liJQfhCVHuVm%NR{o2zao0L?|eshl_eHH^Fi|tHf)8`Hy$5UckBmmF;%~=(dNFzKrHV4Kr$DzV!>@BL$?FJYMHnDu+&-Q*T8nvm~90N}Yjg0VvlWn8vrCqtw$3geBZMyLnE6fhf<u2+)vuhd;?0XUHoCz&OOh`MFrbh&+wYULaAHG9|7tr{Rs4#ZnwpNxL|g+@|LPurX_Lw5}^^sBwBq7rz7-@Q7BVlD@Ns9aK<q0qRI^+~;qb8f)AMMHwPn?tqvX_oOc>mR&9G()Gu4xCA5Xx}M<?!T}d?(mbsx6#}K0SDAS2)edPa4C@&MP;HfLs4Z!t)_-0293tv}h1Jeg45;WCPNMx)&CDg;%?Ki<%D_}#Fj$O3082ZFm65g;0Umvb84D{{qbfbWisdMr7iX_<p;SB<$8Y+QbCMv>9?j*_Dw2(=7>y>+`YmO>@QPDfcx~*X?F{Od@|}{cGK~RPLeZ;|M4PK@E%DlLRtBx~Vc+gQNzVUI0+Pp6Bclek*#|s^OJF3<bE{CnjWsourf9B~3kjXt6^C7VP0BhzA}|a`aA|@BNzs>;qWI{~z+=~}gNp3$CG0LLqYV7JZ0j6)dObjrmX5KbPQ}`SN!6|=G%XBfX$6B3NRdAa9$u_VsnG^wWmHtn!A2Zf*ePNV6D}*dheUJl2saFl+i><<=YJv&N_J4(_DO~meACX{ta3!I+3?pMRzK2gq{FC~?uNrafXv(L^Yq1(!t?~7+_&;*4Wmf_KaxL=peD^TlqK>8-!&q`6QN4vug<)J#&<bobH;8}B2|qD=7EW$gc52vHz6|5R@<t5xMA@EpglTPdopdXZLuL0FtmPbh#J__)s&HCUUXF{z32PO$zm^oQsOs1wxw0nD%O;gFCygjd(#Us+{#|to6iaz$<fyn$!$2-XWdet#Q1vQ!)<MAic<z?o1Nnvsa5U`X3^^;Ai?%LCs)0Q;IBFGrbeGYOjPTvA-J_xzDX%}*<=!MTTe1l?O*b$PCR70@-wc30z&7cw_m~=+JOi~d&MrPQ$Gs&eFDMN|4ktWqXrBmo!T+OX;QgVI;cS=9WbLHPC2eL(^Lj!zyc@YW>bhX(%#?v76z~@vnoAS<xw<H<spm!*CP-9xT-4>_OEUdtBM;D3CMM?i*gDZLck1$d-dpfA7;y@NxOlBqKwt@d4Wys8gUe&VDRxhF`-?|b3`H{D_7RQG(32sW@t-K5V&R_CKKoGLA*pgj$|kN0k*XIlwD^>m2Y%i(1P$mqG6#8f)%a<Zc^+W+TdZ<vykX{N0|E0U8qY#RYP$}Ag~d+4pJ2iJ@(B`=$bJE>Q)F*JM*kMv8Wk3-5XL*?0K1CYDdX;IvQ*A3tWfwG&5}YDmD>tGiFC~o}d+yEDR!@!fLsebI2sg1N3KxE+yh)yMXHtBO^|&#G|VEu+T;I-6O%}cBefZXSPb1!_Lr}k5Sbc=vkV##d*9xde2XCUqeep2fx**er_FwaT}SCz+Z8oXn#3?5ju?a8cdmQ7N8Q1!<NmlH+JFSJ2wVx)InaQ0b!aN9`J{1$~q-XmzaS7x}N_ds&aR+K0_pZ@a?q@NvA7ijIbK*t%T1q(Rqt|8Qe+WRv7%8UM}cPCXiIj0ERWS;u@f*3r*Zj#jc~fkSg)4e*;kjGwJ?P;@=`@g!BGN8y{VP_{WYa(byeYmX>TnlJ;zNqm<cjbHatMrncWhv0}RB(>YWdCq7q#d+vor^;u)UK!tUG!42O;j#>%uQQpi{h<)QB;pip=4i4^3w^KS2{k{7-HY^$nmg8VxArY1cTYHQI(GpfECn)Bhyc;Ni!yYTAiM?4gH)4CAo}`^5*FF#6ywQQ&TOid?s}=V)Gk7Ssp11{@TYm4kB2Y3SYJYO*1qbvWm>uUPRk*{Y?0(B=W5bscWSygsjOkrBqrEdMXr%-BIA(uKx-)KDyvEPt0K--CC>r35oh1<5{D9R`0T6x4<iZR<VT{!sQ7&|~v=GN9u67jlh(bTNRM~Q4aWCjx-Vt_17i6Quz*dop@}<~Zv{h(d2qtfU>~Ky57c$eElPy_W5oJ5wZ}~A!E%ji;`IDU*>eb~X6)~4riWNnF7^$J?<24|G!uZ3(=zC?^y?<qFLnM`pp@`@pMgvf55_$rM)m3k=?}Xsdoq>K8e4#rd@DY<nM>q}hS_qvIL1mH);~c-T>Sj*!dKCC*E>VO70&sw#UDzg^!&NCA=*s`Q1g`pmMv7YyVh_yU)6-(19i7qB7-z82e;KWrQ@3OzK=*!>v<Vz2eppjvR4xiq#UMS7p`x;q9?0H|Jy?J2J68u;@?%tTI_s|*viJ;S)uz9>1I(h33h1ttFdzo>*A1lJJ_0D1zh9@gm#Be!r>YNnd2y&^fGfMNm`_ov_ztnSNV;U7uPH`e#~#SW5hh-#`$CVOiAT{*`-W~VL>PoJ!I{2-TCVO=qO`7a`7db|ptX6aNQT$i&htHCR;_BYJP<xBGWvN4_N8S0FTj(J)%DW^=umhagTN8ox*8irduwu~3w57au^Od^Nbck&72nT%xFy5&y&~QeOz`No%`6>HGxB}}P)p>fq931rG$@A!3yX1%?{_2+Q(^Xlky>OivtfA`8Cb2A5n2h?>+-MG67S?VK(c+l;!tQ}ND492?|gTDRt8(*=HPV%yy6`NwH3-9ntkZl>k?8#+i2-aQ_UU4$S;l0t2-+HZVD8^&88nG+445xOIj_>!TEG(sUp{_yZhcPV*w+7DMJJcL)i=cVg~l>%L1Gh47S}I&A9GYhCX?jKA}_6OipNQ0ESUZnP(bid|zzo+t4L}el8@=qfd@Jp?&;36bAfECJRY&sw_nzTv@0j<Bl<n>L4G5yrC)Z?S6iM8Wjs;MP=9D+p1kbi_fAGfrFHK03C`71y}<<SRd}#f%5Hs59j&f)1;!I0O&Ug@3*?I+*)q7VR6&Wt~Avm`lL&SX)TETlmbtN5o2`fvUNL9w%FYT*g(yDBFCi@^z-oj5gTOT%DRlCJ{d>@lcgw^6+*eAUi8q9sh?K}5;LbyB!*Bh-i<tL9N5f2huE12`Fql@6#t60{QScC1x54s{<klo&n1#%CVC-^-IA0&`OW{2j_u|p@NIfc;XNbjmpXCY=BU3hH96oIp~zPl4o|3=pfN?M>mS35cAJj|n4Ya#Q3{24m`Q1r9{12LXR#podMi@MlhG@uHWm({+`Z;zF+k_tm31cjeURm2S$yx?lv8Gk85!Y^oGAaO$2nKaQCZnGZX~I+-|}A&FwR=Q$@2GM+5Uzr_Mj!jg=ser5m`pAhu6Geh@)@RL55`pPszUOsT-D#zbB6eo=9zeRAz?pwSOYpt1Mlh?8}R^fg}D#&L<m4gjNa0QRJx;jXWD44r$cMfX^l7vxsAKM3e3mI{o}`a9Mky=?>6{ony9Nudv74IhEO2=Fp3BZe=xBYlxxY$~N2DcoIv3^)}1Leu<m`P1|x$jlBjemGr~^MZCDf2I__{3=p<P^(uzOQDjS!<^>8txJ-xxH|lbmuIY$n>kN6IYFXg>!m*3mV%<hy01>;g;I)vBTqcViDX3*;W~(O67U@U6p%MnD4m7Lmb$5Y9SCVKo14??Bi2{g(Jj`z$kFy^GQAdas0Q+kOZ_}SKm8}N~5IEEm*u&4hVN9y}eT*diwH!81y#g?Ee1GHG44Wrg*_d?IF$h|jtfJI*Z2wCo50a3{s&DFto)dfB9^S&KN68qkX0Oi50Q#EVx39w$t}Iu+q}&{0oBHkj^NK%~AofN_o~pu@GLdq*zi~&Q*WtFZn1GMC@UMh~bKO3;J}7CnI76f#Y|}TBsST&h)vq!NG;AwdeP|p=JS3M}oaYJO*0A*EIqW<HxhwA}Z>13kAc?2JtC)<r&|Q`$5R(H*F|{R;ErL9DYXy}Jypc}{YOEghOiILjdSiFM%3^(<Lpf@-&fcYslJ~zNqiogOesnWw*BJf`r8oE+i+i0K{~EvhzUx6%D|QT(cgnm&qF5rB@RbPUBmlAn6BMvL_|8Z;qSz4zCYi6I?XbZd3KvMp^5%~B_nH(r<o6kmm<tUhwX_G7FiA+QlZvsVRBN0fSN@(3I!HkCZ~VnP<;5otPI!|G3W2@2kykn*Xk?y>M50NVkhG|vpir6)5dDv{ypHxRC|0|fG@H$XZ=Y>${|bSdA%>Vwe5Ygy9)KVEk4@tyc<2xz6jmDjUeF|N=zKGD<+l#(Vl_{09cTSn+B&1cv2PapF=Am+eVIClm$018IC!Err-pr!a%|>^=u6(4!j3N9XHZ0(2Ej8s-C$}hN*KCW2Z$hx+k^%9+5a@=<Fku5DwP?v{nKFTDC0uv46~qk{#|I`AxvD4FJwRnLPxZkt-a|vSc~=tY2!yfaH)hRiuywbq%&np7PE&n{|f$sxSPADi;4IGtnt673xNmQQH%Dtdapk*!}FqZ0P@zUgi887R@U?4ezP|Pimxn$2g9ZW@}o@==w^4Ata<H6gisJ4&M8K1_7F4c7RPXDX@GKWJn~Qr2}%t%Q4M9qrY2Wxek>OCf*TX&P;h$gK*O?utrx#}P#c<CqP1mqy{D|)M>PG~O(eV*6uF9>0WM&CP0bnUGQ6)DEFyhWn3>Q+tm69;woSB@>IBmVQQ~EzeYJ;_VmLYQSq?Wy;j*kXC209amE`8#AsB)?|Ej1UH^Q#QhKEd3rG!_OrSarwUBq{~FSZ?~vEH|vpK`I#F*!8#u+08AIliVVIv3Q@@`#V{nt68-UVtGav)z|ijvwlEyP&jn(wOKC!5@r!+dNj{P{nYUJ#s2gwU)vu4;dR)Cp|nhWMp!HQ)^LR^J*_-GOLX?Q)NR_&(^702w_45DUiAxQ+*hDLaTXlO`yH0i5xHCYy+epBkomU^>#mgR$^ccBM{yY8w{1kKfMxvRs~EJH&6p@lb{Pr&#H!x3;2wI<NqbtrGat6YletdlN~4ZNQW87oti^lQxmLW!^&pnT~>T$^F(^AS&@+P2T~8%97O%0u<t*@GVfWOo1f7VhNn<|{ibSBRCU-$E_6xS?sS(_YH+o<osoqpn>7?`ziKQWkMP0aRG?7UE-s`OEBgex%WSxR7N?u3XAHc1d0;vSXlU&l0>%pK2w&R>)n}nX6FBsDhItwgTh<oeszvN|?cz!8+rULIMA7?o%#5cM(5y%kglGSj>?f!>>82H?wCYq{i|Zuxo_I~r&3z-)tvQdI;v*h1LF*xZXpO=gpGmg$Z3<^7eJt@JBd|sF=02Q76nEASU^1V1p+k<8<Sgg09<;tzXL%6Hztp{Rjk1drvsL#7KCSL`VnTWpMp!pJzEE5kWNe<qXjT{F<Rj&Xcg>Z4rpv}4wTW;)$TVkYjJj~{`~?l>)BIwB-v)UXRd*?>vL?SkDi%E>m8J|<j^?IjE*X37K<Lm_S=vv#!7g2*HXBqW;*?mf2eMHRPtp_gX~+MrM-oz^0s4VEzj6oAXu@dBo3QE~+}dk{Cd*nODEgq0BX)96w#Z-811;_Ad!GS{J`Y#nEc^$g?40m4xddz}0D=e~9&mXB+`o1gZKV;4Rn6!4n6b>UCXwBXI2dfL?gkuI((hGG&PtQ%EHSD^7_6#?75Mz!I(I8pe9z4}S?-JGWvKzaqlquKMH9C%`W_0#SR<H=*Yb>YSM_c^Y=g^X>MKO?uN9sU6ar}5dHZz<s9%5QOM>#}p8hWZfxW09E42ne2myg0rj#+rI7epc4lx`ENy7*uB*BP?h=?Rfk`7lZLYamPbW45A&;lyx<2-Ie7q&Cm^gG>et<>OwP?LWWN!dH?X<;(nu9(20D-Abu*D!~mQ*C^N!Hrb_-}p*g8_|ztIOy=r-g(JRSQTnGkZK%t!Gn5?0i2p2wbAf2Kjv?;ZUftzX3;12dp65!?KEg0Yp?YvGhN%HLp6?HsZO^B^=ZbvB|-EC<eVJ&eN25r`muqO_nEY9CKSe2ona6XhL`PS+k{YPg!WcX?pgp|&sb~|^=vJ2k7<?TKIfU^AZWmq;!H)P4a|yh$Ujj8VTZ0smLOQbGAmzma01<>VY6O{XbGV?`pSEEo1*bGr{sGa=YYS#=xkxPD3&XAkH3^f7|XOg(evRC5vh)L6*H5+eaAG>wXQSB0|ZWz;rUNb;4CE#G3ZBzceE0Pp0gy4c1!Q|!!fZnKEL#Suwa@?Pq9|m>p*AEzz>SJcqtze<^cG({XGRNeTz0Gs*HoMMnYl*-j$~PCtxpwzL@N8%kLk$YODuP2Ui{Dd?z*aW9LpN^{mZ3=Al9RC==#(H_Y%R2d*)MVnUEl&y+kXi#^O8<fNeMs9WKrW<Hl*vZ*0y?F-jTONQ5Qx&~1I;Y+2(O2Fu-USsv<3_+J(Xn%h=mro-4&ZFLeRj^@-r7&sSt9HS~1{@g1dXJy6^>Sa};KD+K3PpmE-x<GJwZ{z52m>NyV0yo1w(HYEs^^e^9K-F9jHRj4K&oYxY$6HcLiMp?Jj_6`FgAS{Pu(S<EB<*8@LSwmLtiuW^Lc_>f1%i6R}?9Emj)OC0UCgS(}1Mg5^u2}n=G!jxnn%mVE^@yDJf0Qeegh68RuuUL`Wrf32v2<Ju+b$c+vH)3z(*8{dmj~N`fmvjhHfF6qSd0unC|&wgS0@N2c#az+O}+%bW6i6+k2uqlb|?CI+opU`kbNjlm5rDag~gi1R7ngxv`n;941JYCG~lh2K0a`))0zuz{BMHKbx-VdkHY$;}?Y+a1By_UZvdM7;nibsE6l0uJB|?{Z;w>m<{U29EafBy6_BGXgMSD&8_ovW(G~4~B7D)?oy<gP%?gj3rX-6Px2uGIO3kyVO~p!C%#^@HE_mdZ8)fQ#V+zab)taG$H8yGU13ZM<oiHk8xeSTJuK8&Ip#?VV#wZFc{m54^*uZy!(agEgK~UoYlHmVhL4?zq8?TPbZj*N*$Srpu;oLeqa}yT7k2Y>^%Ju-z{H|-)iUzfgbC;`1_dctYAqp`Y&V(icRt~^U6uI#FJ4*e0eoel5<<N=q`@Y_)h{LZ!}&ENpkeRc1A!Mv*;ntK~h2qhXLtYO6rPWjUR=gq&Xau!#=|HcAP*6(@PW;!{9mdXs;sFK7a@6F$u{|6R_M2V=7Q`ZI6phR_@MBPNL`6*&VdSqrL1oAA%PoZ<_wYxYI>(uY@??VOc!%_f9525mW&y1~_S{lW-fj2>9km2UxiQ$Hf30^?{)Z5nRPx1WGgjv1`ZeZg^<L)f<h|gYa)1Y$$qI=LcNI0}8^ZBS-LZ+Z@cmGw__xnhL+i-&N85yGqq{c9F<fbI{`A_h(@Gul6tIxm8bJg>(2Y2Ypq@EpSZkB$G^;O(;o&X;PTTCL8CY0W<;?0vQ66YM<Uz^33upmN-jJP&SGv0DskldUId#rSgc17%O(|=dxL&@`;b`vKdB=T=XF=G8UL#oVVPKZ+}bqnmI~xN$)5!X_2D|Ll|FN$R2;(mgkyQcs?-oSS*``c^-Wv8+$6-kq3f|vG6QjR;MW>M6d01MBWp5CL$cqmnZb}c}w<cd3n6QZ5r~RIj7CkY%U@n`CKYpzKE_NF*R=WJjpcB(ZI)trPJi%J&EO8b2B$Hdh5g1x#)-}@OBx}Y&0~><}@dyCb;?eJWVsyW2+#Ksj6B6>lXW<+wVy+b~qfK77AW2%GErdavTpLB9eMAs!x}z-JNC#XHp^>5$LmeJTH^B4^=eN(pKY2XQFsdXrt5YFsp>kIo}jrHKV*t;@$_H*`(3hNO8@JMpOrEs)M<=QAtvs7YgE{4D>F0$-0U0E;Nj7qIq#yq2Ke(6B5nTVM!hmMkDR>-sj{o#hLoys5GhVS=NT5O^$9+G<9BdY%j~O%ZnAx)QDx8DUW<I3LE*1d<GzqcybcR7P6@%sfdUOXN_QWX2jXFn49_D)KQ(Y1xegG*!m_UBkR#)OJ9b0Y<z8V!)#F}!fhWI`<e6e(R@aHmwRgLjTE~sqwL;|y3YHtQ}C>!$pcdf?E+Tp$udReR2`YU7tuVyK(m?A3qjH#LcxU&q7o$NebmItWHQa@yYNs!O-u`qP+rr8FFYcW60Su=GEX*JMnZ*VL<9x`B_OtxU;ii<HnnYu+BZNT{ZeKXAnZ?;Mc&-ZB0kP)Mf|Sg;C&;zgzlTq`?q9OQR6W3Ac7qlKIpwTP|)!)ZokI(cVF4i++z2_$kGM`%c<F3uh38{0`h(tvc{^A5Lr=H@{;XwN)qKU)NZJGuPZb$I=gnACMl-%cWau|o~ue4ned`pD6qk=_7A^;npC=bN64Q!^rmD}n+G~Hx&99>y+GRaD7kl1z^+`E5;CDJ`d*%ZNKcwxe`Cy3%kNmf-aULEd9y~p*t_GC+^R)w-8xd%H|><4G~b&lE8{uEUkTu0<w<2KimXYyTKKR7s3z4Fjgq;2kX3GbE^b|%Me?Af^{bK+e%{d2?T;i5j8{_aykON%0+o1lG$=&|6(oxiNuVV!Ni<G4+&LHelAak#%YME0rxJDu90k#>NFyyu%zhBrk2hANzJ%TzF^tM1RYHN<po0$9+?bLoo^GlsREa*xl9x7HV1zHbvZ#k3ktCUoOB&oAa(fUh+#cu2C{Na@JXuAV&HKGGo@tXIiO|dp<3O>6L{qm-m82<66U|zviZBs><FKbv1`3U^XqxYFCe;rYaU92S9MowCIc-jvn;*#!p*J@#I+xg;h5q`M`&ua<c#A#=r;V}~Y_B{m0m)#@rE|4V|N10psXQkre|>+rs9&@Es3g@ZsORZSzwL>VFj~}!=?uAJTgKc}RikZY%*@M}u`)%_gko<flr~u@$=PzZz6`4-=z>xX^`RgGk5f&T$$|DQ(3>_FBQR{cdh$U^MtN~HQu36i`;I(aqBsHR$(${u7qAJ7I*1qu>%clqhD{Hcx2iCk(KPbuc))a`6N`XoPdc(J>!1jVvdB^{LnX*6Nl+xsz4$kx&f>nHNLQ@BZ@~3IMj3(|1H_9Y7Mt!4%!9g<HWeuyeRHp#E;P_;eE+QrHWUJYG`B-SNFd44J^CZjVnG>4Myw7Pq8*1>m5P5}F4m{`yz3N|rr1RlBxpt?P!m4o3MG0UTs}4)R!|x<J~<G`bQ}^vuM4sAJ<p4<4$Q`9Y0+mn;S8hZ{&87r?Ztn${#u@z_B!@+D0^K(UZ@>gmtV`N>Zm`PO^w(<vC+^nVp?C{P!t=I$--xD-shJYWD8&W{@%M`cG1m?#T&Miuv00snPfWByU*EmAH1$eR_gQSN?I7V<67RPJtPb<_4_qEOpShuh6m;sS=*I=f3KPsZw(KT!f1e$urzwLq!y`9yZTvJ_bUwpRch*S-{dI{pCqZ2O&ijTwx49#?Ic!T&;%90(EhM@1+C$uzGfhGYqP9UME(#)lJ_Hrn(Wq&GQxcsDYBtQGP{U0O;h+64H-Za9Pm<CEZz37h-AZU*ASLrJ43zyFKNgBr*L<ZyrtZ2XqCEQyw^^73<+dt<OpGffB<p80hAJ!$Kxh9St?X;WZ;a^ghUAuAAH%h*An;Y_16uC<07kbh)5vz!*|)Lu2Q4@RbI~*zma%B55+^dcCWVLH9P)pRgcnZJ+vy-$W(d1EKZ}vYNDGaUUMj1S$M(%V=|>oMg)fm4H6?ZPGlAc@u72Gtf9t3lUcHb9*wztm+I^cJ$_@y)^z5VNBIFYuW^p7!6KGf-dFQd#6n|(nV3ukGzdV?QdNzbz(7DvaBPr(A0v!WV?&d!1PKiiA-V`NB~qAhS2$sJw=(m`S{6J^X`nh23`8!Bnh)QP#RtP-Hn;->v!PKOVApO|4rL=`<FXHkvVL@KY|)onu3Aj|YW54ZvdP@&ppJ+khyNNr(0~NF&%p#KL~jqS=n+8y#tnFe*jHRVVY8GFKgw(05~EHqLJ9nDHA4_72H(O<g${zOVvM|k4Z48{-j~HHWY7-3dslMgR>gwkZ;>ybEtj-h{Sdm0aOJ*4!67YVOWfZ}$_qop0VPNn(CH;M^>L9_2(azbBY-9Vx3vJlb!b2p3E0!r@;uH1rL&6{j18HaSg+NZrp4H<X_^+orR0vioUyWt&L!*U+)R>^jGr1EqdPxjxNbq7qTZ)UrVtVf5R|Sto6(}G|EaPyH%D4%Y&4?CBU-D0anT`^@pUh2W^_V-G3#%z+9(~#uSyhZly^~=rct!1RXA^nv<g|+{N6@!NVQi_S+-5{5p~@(!La6o`%n?8w5ar%m)(FsKmda<02CGxNaXQwJQ|ILVGv1vBw>dV6P<_{h0TC*7*<g@;|v297*GHP1_Xl*1nbdZ3wds0-e}$<Rl8Fb#Uf>^25^+dCPoca%j!8B;JF$LI|Y66gbeE6k)e4Gc#K<xN03p{lh-g8XhMs8e`{T6GBTSqiE)`{R?B1VR3Rj4&a}=JUAY?AuCnb#D?$ri-NAAJsHa44B^B9n!}@p{VEp&6pRO!OnqJc+K%HiU*Nm1eTCP*0*$$M1WL2Y;cB?^Uz6rd_;~xqMfE(7ikZdb1FsAb6!xS#TJKS*DrkUT@h(tLP)SYTao-u+L)b5_AK|(Pufvl{C@$B_WGHuWnck<Ij0WkYzJBwCube6~4LV_VB``(xC^@ml-A*7<uW6ua@VN6ZYMp>Un%K&HZHP>`2tLQzE4da^za_L;wl_E9<*&0uE&<G%&^m@h-o5d(A*pzHjLU$bVSv?yURi0WCVp7<HyXDYgfxD+XKWnQwRBv7+ckU5$k@G_p!oL(BlwgOpzu3lSiSyts%JP9^)7FZ^Tu0)Bz4mmLah4rk#9*L4m+ECXu+fb_B&WqltD3G+;oHDz25o#JHdhzCw2W!3a$ksn5v}En=SJ@*Z|1KFg<eu(t;*2UDdvq`z4W5jBXkZ9DG@^L((~4hq|JOeO_x#{PLh|zSsPOj0`npNePS4To6YV<hvvynnU$a((F9v^BhYTVg)d4{j8n?~g(?;a5O;h4lJ#FU4}Z&MmISmrne()o_vlL-gI@%SRz6_unOBOgd}Aw#(O6<&Nv99a_+u_dH=`X*QXCw9@SYm|^yOy#P^MDShVh<GqpZEg_Br57MgxofL7q85(Kf=s`3excfi~jx-rWv@)aNtjQ8JOtdM?jNS2Oa)M??c5zWWik!r9!sFp)l-AzQnSzh~GjRYBvmk%GKbC)f#aiHwlfEbUomUO4~;g8&=ub<ASX$FHT6HY_)$t2)}<x0vVp3_-VEacA+XV`^h-ou)#0dgCtt{oG3zVG{HYK336m4wcQG@jW9)yl-Gd1rew11MH&8e2s8t$5i&xB(+KglFtY2u2zr5V)ILMAeU69k>U4|Biv28Pb!|t?{zNYxUp+J-L`FwMFV)aX2@}=;Ok{k1338X<;41y11&cZ_-cBvIy0o4t``u02!CDJN1ElDu-gpN)tQPZX77g0K=ix5k^&67$zjMG)ka>^_bat+t=k=dQTm91Lnt%{O5Ms*bPf8StV3^2ArB}Y#oS>k^Ht6{YHD68;GSMi0(X1wvUXR*za{Mlxk-3-QOo9AOhw%T7Zg?E+e;$-8Z+M|DAxS#0fgfe1MWWuZ)%!;Q{0cgsp2I8WE=_f)bny%9p{ct2H6XX*B7wFNX<xG#juQq`Brojj2Wy?fumKY%uf@~*=X%s436G70!$$L;-r(i<4{|TO1NZY-e&ZI9EBuY5Gd%xJ~GdKZ}LjhTNPs$nxK#cZDTQjjxrA|qJ|?gI%y#iU4aLSc}Xtvs_C0IWY!kvEG5>t#9^nWQrijtCgE4BsowKzSnGW%UooG|%&&G<bp5A=HblvT(5<})dKyvl+8KBDSi4Y3ba#-dL0^{VNpm!bL>0iWPUlQ{56ZD3<Q}vtKjC9KfIrbcM*;t8#IQ)N7-$;Tn<C*hC=#GD8<Q5bA}Sv6f`0@G125(=Pwip!d;fr5Ap2a8+g5huuH~Wu1Cm8Gz_e?EoTqTD@R|kR@py$zOOu*hkziE7>2pS>YsquU)zid#uJf;qrZTlV$dpSyH`|+u(rcoq?H;rstN!$C4$6v8RkJ&9DvZ}GZZ%7>Oz2M+UIruTuCsbltUfbb>nfp_0c-Q!otZVcaR-4lr(<Une|4hwDfy<dzb^~h&>?YvnG7M|4nUIC*JAC0zRZa_@IkCxYn3IT9;+cHR`7Z>J6SWtacE55nKfkUvkUry5ZCS#8hlb{ic6%^_e-bS^9Z7%q_2<^`*g6Xd3GKeZr)ohrCU-??cpX2-3gZ<BT247jE%>8oDeRvxA^|IjCrJm<Vk9<7rlnmf5617g`g&KKMtXQ2r;WH&^D=i2XZR6mnqld26n&d-O&=UsNnAp;fIeeK;p35miC>xT;f1ohSXC{h4{++#t3U$P%>M_#C}EUe;7UpT&RWCf;~(~v*!n9pkrljWT0MwN(NzPB>4>h*USn<&@QWG$uoGf>*1I*tT?+F#d1l)<NYcsl|VW4Dj#9Ogf<BkZ3v-0<0nnbx{nZKR-teK-4msP=WOq!UXZ6WuA%d7!<>A~_QA6;Z~_Qo2EtgSxro**mNm`oELR$_eG==<GIQSO+so+*(KS0{IbtN#Z{E7XmIC6bW~DnWpPKD8M|g~u_0uXT>!l=-KEZ3xGgEp-awowv!vjmsq~-I*VoNczD7n}Gp^%}S#}V_NmdsL<ZTE^WQMBZ8pmUyPa?gV@lrPksfe<D$Bif3iyPAk0CISsaOrD7V02$!+QeU089U#@>)Ii|EnY!R}H`_sOlBq&J_o0UJ`;n!l9&*1I;ksYX(ambsr;FKVPM%A0pwf#80%gjQ%HW*fN!Qcj$qO3Km6JQ5t9Zw1a48o}``>U%$0)Uj76{N(BrrtvJ6NxV!F5k8t_K|mjC9uCYmsrl4}6N;;ZYRY#a~n~bx+{#*l=4nh|p+t5dbm}rD#`rf%<{Tx%bp839UbxJ}UpH#m~$}MRLqj5b0&WR`Hx2O~z8?375ABNH2vDNYC=~d4UI%o_W@KQTvfU!WJ)^fy#b`gZ_#VKu=C%vefFMG{R?WRZ&U8qGnL$Jcl-V2x^(Dc3S>lPt4PD|ALAyd$RIimt4fHFdsdH`$XNktvj1l#8`kf-<nx^3ldCD1o;bJ>NuzCGQpXS^eVAfo-Ea5Pa?Uxxj(jO=}O!tvd+*S_t#{UC;<v3j1AC(HZ`ixA%X(_J(jyZP=cdHDbN_v-s2Ct=n{w)9dOuL6&aXT({@&_=FSQh$1_}u#l-7~Bb>*vk;%FnL@wB7!3N?GcnsOo1Y$&X6c&V>_n|EeA@<wKHtADLK#j14gWF@^1ppSDuO~5|@gb@}k5-L{7jT?+Cs^wWcWV1U2_g#7MVY?JJUHU|EX(|`A4?3Nja7>su`{)Y{}=;XFF-7!#-#y-+oamZAhe$<rnLolZ1yL_vz9oL2(Mq*n;oI4qSX7NBdA<aI9)o(B&7;*S^6_nqvT6uI@k+l);PU7E`)$V;hm*a8Z%}_K&h?WSop80-52>v#-f>czQ|!Eu1(!ne0zHYO%YK*(I9P24;MlgSh0UQw`>3l5Js^9HcIBHU)#Y+TEcn-KOXmykIp*Z20a%SQ$ZqHnnz>HRz}QzCo=^QoHaS5Fjz_UmN0%KDCML})Mfk6kGB;9I$TN8xtXugR;Ef}N6K9R9Oa`xaVJZmKM&_(Cj7khLUzPZcB%Ulf@18#Oa-W5V^s`VS`Mr-wt5+EfY2LRMyxDW7g}3#Zeybc=fx!6=!V<z**~(89YIyW6|U#&$WMQQR!plC+r?r0W01z_E1T{3<1a0W{Mo`LB!44ugCY~x>4-dm{ylsz184{K5iqqZ2oYR+QNbIMuJj#BrxXb3wnl;g_(WLrqG@YlxeVv<9XP~ResOtRY?}$S%8k4kLV4wW3vjTMe73r-T0FSvPed&D$BhfRL?y~69blv5^M_<0oXS}+9Tf}%5DTY8a_?|cg;P4jLCKYE7NZ`_Vo)NvX8tCeX#n4x{N+^rfW7ZV+sD;^C!X9E==|hWZ!xuD0MDOP{@(4!EwTE(>ZQX+P&6jS?($#<w|V;wdKtOZ;a;bBvD*d(Truo=JtGM{m(9DfN;wiThY+EQY$N1lSy!?K8DfS|TFIKxaGsjC;%^eqx!ad69iOXf-F*vfx|lBF`ehZ0m%}EwBZO~{={-i$y^0L4$2ek`Wrs-86y0EbkZzW%OR-SWs}%&nCv+&w^;{4KMgajgix~)F&M8db?u`rI`tRxD&B5Oc(rK7=_-TDYTGkec@$i|IIM>S(+pAP>VXYZZjhPe>#cS-7TN6_bH_CTedANmZC=cbr9_k>zli=BU+AQJoaKp<IK2M5kI<sE$M+?qfkP!7V=Sp81F%ecgJ3^De0`IIhdaEZ7MAdMtWvzegY!xgb!NTfsAB|yE{s?qK?|r_IenW%W5D+gi@ij2R%|PslSGW(xjh#wf8@C`+nJ@`gCdN2@Y52n755<8Ooj9S=RZ9Pc$Q2eCRliS#-iY9H$kw-(dW$V4&X#pTzP={;>Z~F{qBchQ8!{(xQ7>g5JCtvb#PCD0C?**q+Z54h8PxZ~1N~b~q%-XW77Dv%X$?oJv0#!$tCjs<L0Z?C7Vp;c;?NUF2So$uev#7f*#JcXYUB?zY{$Pffw1Ch(*4@n5%+iWO13EjMDrmt1oFPaDb|n@x{>S+s)i&tsDl6oh#+gD!Weq5O8qZ?ej$+G)g(T44GEP1ch!^*a8SmGu94~tOta_-AyLhqDHKp=;H6k08rkX~dA(EVvJ!yp??xf|cpq^LEzI0}A2bR-ImP(${<^UZ(MJKg&%FG{*TUiZZp9t)g_a@XEov)Nrwo8a4P?72?DwqI1pb3_&YGp8@kQ)S6XUsI;((W5ZWwA_W#Jgh7k4_mZtSyedT<1Aj#)*=`vqV~g&qb}IZNDp06$|0x@pkeMSUTrLBE2AV#M%7-I01pSTOR_vTfXdF^F*^E5%|ss;m3+>2-5by`L}a(R{*8uSn*Ra=kRX_q559zJEqa4S%?iznVCMbk0b#8_3AZx(EnV^}(OLBt#H~hyK`|)SB*xhGJLOws6Bb<O$Gv(6ymb)1pJGaE(m*ff6q)DT$EVFARCl&14MSy=x^e8*!!+X@K4kE%kjD<k^^S+4^A+&LkdUY6z(BA_?oigIGf?K?`*VExHM{Bnm?MKSD|pJpL=ffF`OMDjcYp^e9;lFT#EkTNk_j`+aD5JmK_Uwa)F%VJU@CLmg&P?_SIYHc?7tTfxP>hJNuGxxeBL%rYp{)z;T^h~i|9xvJW@)5M->d?hh|Xv=L6rBXCg?wClxzVMmlC}TGDsllZ}QuraT;ccfr-?ckT+{cfmmjX$6QV#kGZ>m@4rlon%9_Pi$3$l`jLRj;QSNj;xGG^OsOu!C=)*K@dT6I*{(6j`3ZTjH+sAZ$XjCySy3R=yuqqi}L(uQmOr3kX%rzK16W$~2?s2wxN6+ZfK$x=x~33sY@l=>9ufzUx&0-7MalILhcaheNRk2mO&76!dOG)$Es{n)N2=Uzqy*cjSo5U8rIo|!S^-yJlfAr=torW<2f_q}P))6K~?VV^Ysl;u~1?{$kP8~iB-o`sSGxSDGH<CrVJ?E*I7q5RSoXsv_TyBt(B`e>>&%TJjS9yY+p!xRPXAo6=<F^CRJh~x6>il>*7^3`Sx0NPm5P={^~aae<()c&-rOeawXV|eyO1$}ID<WGBAByQ7=!#r*({q5g0XHNtAdc5CnpCxU`BKf*0`imbuX@vRk=NR)3F+6v+Kt^-`f%$GcQ2e$Fqab91j65Gka%7@~wq@|>2e?qb@%-zJn+iK%wMi{sRVk?rf#!GN!o--a{Bdu#&lk6^-cIoxco15O5~_GGcwja+)SyC$&#^lrlkvGOS*lJAN>q9T_FCF<^l9!$p*t5%Y11U(yvuZGT))U|BJ~{%!|R$;3y;e+!xbNQWdX~33E*|q9fWu^Od<@OEKLW6wP_DV9UlV7CsYwi%LyDk67xxU$59z)^kV9JNH9myw;|IC36ok_w|5)R17<q6AwMbBYC<(c>L1|GhB?F=VBOb@*Ke*nUeD~@MHAg4Hpvq8DM5T6EhDlg6Vg7iB<T|-Rn&^NP^6vG;7(c|rD7Mdha@x=qx(ZZQ(^KNP(5B(Jf%*-u1(;FTDVgRKcrEZ0#8c-9qJGy3nPdBkK3Q1ZpzPnEdF^fZab#yG0=FabLZNej;kUL-P%83cT=?kr+tq0U`?T>R)Hyq0DRIzC>nQ`F-7+EF@{dml7cTeD`sl}$@+?OG3!x`#EIl^M6S<fbU2vmStVVhDE81*7BReWx+$TfPd*u{HidYYn_I_=c89CG?<_&yIPKX4tJ!0b8Ec(yCoSC8qlZMRO*B6)7*za?FSW6X)lzk{x?RiNHPPh|R;DD&*bR6fuudRPy;q5yZ68;xivG_fmzZXh|MjxZFQV|Ru%)=+TbbjDs1qO-&*2o%a2L7SPH5G=a(ff1azB92Re1n4DmD)D=O_aw^IiZ4DbU}*Lq<axjRowP{~)*Yjb@m0iL-VHFeLwm_mE@MGd|T=I;9Pp&sbVC0I$QI9ypbCQF{S5%zDxHzFh6R$}mxG#%W$wue$tjRk#B&A?_0}i)p}>Dm8DjN)vk_ogp&BtK>o9W*hGeP)#0;J`}M3+%_t`D}N#OHGv15G!zDAn`k0>M|>?|NL=|`KNo>dcD~}l)Jq*lz`E11ia*ngxH@@~Gxsj#)ON{*>+I<TZp1%34$OzFI2kI8YeiA<2N|QQxM;1t*-`H64qjtirSyTTMMz!k=hwe$c3ly#twRKK2J2QC)_}h98m{n%DIQ;_4=^TGl%ymP7cKzw7@t_glu5g&+lCj5ARJuuoljyml3^LtLp$t&%^gINCGJE~#)^S|o|ZO1-zS%vigEsG2+(FDhH+PFG{a0-_k<qzS1>(nCugc^iF2|-?Bl*ChAw;faY^>Spqq<LVn`!I5+CQwBz#9up#a0AN9ds>xIZblhBdq}l42N!9P?CrBwIAhVGT(L0b#s%uJN4TG-{YLKhUP#TF_AjZU1#KQe+!t5)@71G>R2@CedMd;r>17l3J{eB^ci=R3aO;O(-adzwG(63BAW_XydFKmjGnlo@iND2cnyaFDum(J_8&yq7Y|w+0auq(`_V3>|usjL&EMujcjYLciqM9kNr`2x%zfC@Xp&(NXmQiY6pp&pNBA>Me{uU-m0{8OB2Z(whDqbzZM)tx4$5$5cmfw`?w7agO6Q%u@wrpgIID8r4n>^Sl0y>sB275tOT7K-b%1e;{m!Pi=v*D;5A;WCCE1pZwU%|El$wjenrPEhO8Nmf}riw`5NzISS|Y$Ld1(gLv0YY>L>I|8XjAiCl;54rGNOBOTq{P#sjC4ut0Uu?v#XD4_Fe~YJW2DzI;&%K^~Xsy+$I?Hx3vwCSmU6n-%O!)<qGpFAB}*Rd*TZB_ycLOQ`8S1U5zrSc-6UL)e;^&`BH8w`b%fMD_6!`u=7lY##)UgrX*XstSAdCww$KkyyN!b_>QSr*wXDBw@Bg#9x??L^7KxX1_$SE0@Ur;^qVO_9a1d-;Kf~6!)Ey(0odOYKfn&tEIJCx0EoaTgk@Kq#ncg5m!RS!L}BZ(DS(7kc1K<vF)$mqbEw(6I$K$gBk|xm?_vSUjztc*IgCErFCRh@`Wb7^4{}6P)b%+-I{s-2{swYp^zl?09u%;wLVQNWhkukc6o==M+H*ts@3-<&W;`{pizRw%|!TwMxoXWRkJ7Qn6M-qTl;Hy#p}2B=$bQ%P}iDS8B3TSRed-~!co_*BHTV3;cI)`$JinG4+^}r84Vhiv;hgzt2up0RARN9Nq?W;UW4d|SFNevpd`idpq-{u3yckWO811A>|>-FOt_Xi7evXu%N%S~ab5||p9nbky`iRzFk#9)w_0;3rNwg!x-y>VUQW!qQ}*$h%xcJ#a-KeNJ;=1&0QE|OrluH>VJ&7~`FZj*q~bDCiU&!L{@9J^tZ}aK@N<WN?QC>XQx>j4K5>!=TJ)PJ3ZhqU`uTkDIDfDib(KZHvmTA7st{6ez{3ln9tl(zp2tSAkY<`>fdHuq6t(g(vx#ZCOHrW)K1uR(#%kd)O=o}w;{2R|ae1XM(#T^JVZ8?6dUgWm0TET$=npfhP}KihFD!-)*o!}qS`7RM5+NSqAw;Z;ONw-a-nKrcAhPK_D9biPu&uz%_aE^)5C=`Y5p%SXl}<?z7;p-BgZuEb&u60;C|T4x5X0=qn@q-+wAqD-iN0VmDozljD1^jRJ!A0$Bubs+U<kZ#(bb8JST*ax!DAeml(!g}e(rCmeM4q|9kJZlj;u&rRageqahGR`-92`0<wvd?+Ys-ABp@X|E6?p|NsL1SN|$irg+|#I=pn(cV*V=(agY5+ZMSuxUfK@`_#Npx{mHZthl-H`VYCYlGsd|vu<)-nH`e!`<F=xg23Cj*$bN+`8sOO?4Aw)sHC~{!n#~L9FuQ;+g~BMcak9&}>f@phoO@fV;8^iNL+fyITWVF>Yptzn&z+2xA+dzYAXnLm)^mu3=80QBm_b}T{eh|)qw2vB&JAY~yj0a)Fg&6qsybg-4cG|{<$A$ycK%`|)RO9>)}sMaqD1by8JQl?zokG0b&#4srbT1QSLlVNe=dM#8pjHq!2Lmml1OF?AJI0&cR|WIfrj}={o?A|_^5TQMT7WI>}z}v2mdO*p@E4J?6W9oa}p)EPt-N1@UV>lDGl`+{W=**Qm-Q=vBS?BvJjkU{x|tt-AEN-N-Y>tMa8<Z?WCNR_>q(Am}+vhhT*<q{f{Y!M?s0VeJ~Rz-0OXse!0&8vM&U2TkyW<c{>AVG;-l0Ex)NhD|-$?ka-WkvaAVJ@`BHe+bE=netn<T$3=jmMLUBHkX)fT8ft5G|H{hyc>JNsOr;84fG>g{op6Y>50~RpkeqCRF<Dl>g?|=i;_3>};x}p=6~Bb{Lw!9X=)`G@GZEhRaMW)iS4NQjE1t0%r+og&0<GjfTw|h5M(&EIV#vw-N}0B<O>h8?F|!oAvU9PYzbMp6f;=?cPV?Y{T>)yhI&e(7g$<mfk%baCOp6pw1`!AzirE5cZ)PkJtXHTbdwq&$N5CZK8+y9%5Jv5>2RPJyxI}vs)I~GPa#`}(PLRpG;>1-k0JjTZubxj$i&jKDS^=g8Ac|fT>lFD+l&mzuxbbzjkXdr!0>2U#N7t6KObAh*-c1!e5mh&0fN>v#43`24z|!W;s6wDZ?bGR%kV!I40}=dag7^%Ab<th4&&#CwI$2I=EIHdbLfsROMU#W(4-5PAf{|f3Is1k@K`g{~Ba*V|?^3#7Q9zf>xDq5Xj0gH}6^0P0;E%XGH`#_tS}^GPJaINrzu2g%wv802r49-r(Xn+uVpiynw+=^^<TN`P&SpGw*i~t3t5_$?S_l@YTe~LDYnQD2!ZXa;k)Diq5-dv|%26MApun*(_a~7rJA7`$XueVAOwaAHp(j-D1pp${5HU)V^2v`9wnyM_J*!hX>r|KaWycYumds}@x$$40^~PJ8iSrh>5rZc1(OS@)d$bkVS(5Vebw~RM%1)E1>||@@K$)-%-$P=SDbsv@3KUn+ItCS%)VA!iq@|QuXZ@aOalc{gt*M!uv!pG>qP3kQhRLbv^=mLM(#{-|eS!idNlR3Gau+cI+EMYW-L9Un(;s4iZo@s?*ov}-w^7ndn)Be>MpxL1Hs)t8r}^3-HMH5234HMa3YhWq%(W0q7ChS{qOUL!I(jB*WB;9Nz2;>Zh^T6bT+Z*8+#MlorwjRBi?>JzjrRLNIYY!Z1;P{IQ+W6czLh|f13_3hH-&92W|lWF=dPgT__(fW#Jy+NDC4YL!2JtRjdZe*l$M(ECcJ2vd<yOO!764Ho<WSf484rC!vpNG5vFJEPVr+`ifQTR+zA^P{e7C5<YZ_EQDmq>#iC6A2uH>c=jSrb?NOQu1Tiw)7@R$cKtXbb1D=X6DEt8WXEC8Eu+xq;HSr?CdVdwz{Hk-*CQ47A_aLnu!f6gz20=iA3&+jFQX6opkZz2YXH<Vt?_rCoaic>rDRBm9>W*c@ITcmqUiy5hqrl1{J*XWAHzUo!vOYQkLN7%2NF=C<=^sn{Y0~j|6tuh@<a*+nPNSxw9Sv+0wSkpT5jsXPC)(pp^A3MU3gpvS6(+8A$sAP2Z>1~?!4yxI$v-mE47(bOF}lbFi$F0lx@oJ)9i_an(h^=t|GUcS>S#@+U8hrv3BaNcW0M62uF;JFA5wO!Mb)#D*0t5-lV$uq>Bio#s&K{$s-Ygb9zN6n(cb0ur3S*EKf2%etIV7-k&g@0`p3eU^>4#TlAv=D`EZOu0gm3ZI&UjmEW|a3VF+2wNN^)N0GKhJ6KGpI#~j~Wp&HP3iu_R6Y@}+WWt9lWtsU+=GF-k3h_4Zym{QN<@vcy704D!&sC@rQZ_-tS(d<`Lm2!%OaEMo8e4amANaXwa$|6;;08_rbk*zEZ_?1K~(bL?{^fR4<x%p|pRuN-*PV!?B{^=rXiBo+{l}Ab)x<qYmVHGbT&^Ka9TIQazI>z1nIB?Tws~)0Zn^<?oyi$I&tj=(3;1W17FT#yFWAS=_+Yk(zH4(MwjnM9?dCpM__8k5d5~V7|!INj<vOYK%Sm6WuaDS0i7nqpw*~qLkdy`43txOe!#fuE+G{7(slFd+W?#Hk+V*Hl3&KEIJX@*8lW~DIN)=9#;NZoLVUH*q0x!>KS7pWs9EWXbob)yz3S%7IQk&NfkyWYTLu~}#^a;9+w4mHEb;UUJEs2{2LhrnH>B7la-TWUA?T}7){me4n%0?WVGgwQ(?lXiDhPKN~}+-MY|$3Ydd`afcQh<@7I!KA9Q%H<Gnb$s3<Sf$s7;j1tltq2K9&ASB(RI<3=!Fq?PwqS3>sb#7L7Tc&*gE{vy6BD8LNv%r?H6^>%We%q#zQ@f2>uhRnB|f4`=N0S1?AvjXpC+^(k3IIT#!%(y`nRQp8xMbRL>CaLm`u*Z{BvIxjI74^Lt&$v#lS!#tb$Ec5d0kED+k{rcBAt2SzLD@ucx5OD6COLRn%Kpn4v%&&IxfZQR8~tX&ALW9n#We!7yXQj7ECAjC3|)terHA0~(5~#{|+LycDhbxaRN5km@*eCPLfy&>;g3XY4D;-(4dhJ~V1}g~X6;5f;Fg-L_*B>A;1k-ciYkjl+F-@)L&+ci1TH0faOi@Z_qoUip`uFc1X^xGTO2c+toP6Di+pw2bL<7e0*^q@xsBzwH@q_+lRi9i4`Q#h3x08KBMOa2L6Yc+mOT39;vLAfc7RELVLJN`ap52`lARSunfO;(zpXSXerzr{KEe8-tu<O^c)gvOSjtc5|^jfgmrmb3R(skFbfkYp%;d4nloWnl;bgS=Z?IFnqXIUYAS_O?ZH)q@aScjHIvcWy#?O`S_U*+{B~_*A-K8P{uHBel6XvrE5d_4tPkTT=vBV?2rw{AL{y-Al`YpD>f6$YbkdyFw7Or2vxdT(rsmrU#bd;0`UH0AOqq{p1|d<jJr)27aNhm&X0T+Ltq&DYX+QvgwX%KhZ?U<;0ZGINeG3=?M0FsSN@lIP12`yE>0Fa?*J1R@9KJ$ek%-6n83^vJTu-OT$9&PSiJjOKu@|}dbu#Lg@q!m$!eQ4h}3?D*K#l%PfD%%L|`iNsOgi)3Wlh2HcCP!(n5*f(>uvppcmoUi&DtwUB#o%$%UN!uz!pF(5VGLqu)#Oc%?pB@ZFFcs1lrCA~2mJpZWoR3Ae0f*Gao`5=NtWOz~CX4|z%~2baq)z%GBu3oDY{;pqc#ry*Lr;Gaurcff1vxmeT4LO)-5Dka=##tx{3cF!t5aCgMGaKu?f#26}($Np$QTiA%G6p;q<T(^Urbl2{OTv{gSm@Gcz76FnEQ_tz~H(YiAR3EiDvJ=0HNo{*~y7JUBKp=mk<SZBBlt;H927SF_-k*DO3+5*Pv?>*qy{BBa_6qGD&~%Gfyi0fy^GkQbvn{}4Aj5jg351Bo5S`mdpeNIhIt-U`tlnh)@Etn9hDZL2coJLA;=#;aUFo49;7vmQJ0=eF=rX&RAc9zvI6%i$z(&hiiwcCge9)7ynxoV>QPlqi6+3J|&GquV$5ESyy(y#c7BCwq0*<ql4i=bP1H4qmA3*DlD0VRgGW|(8t&yur=Dmu=TLqW6L(25YRmN&riD;HCV4<FZB^8E=)}olBE{3`GaD^_kXpv7Q(cL=oE&mAVZ8K{Q5^(`)b{2%DtwVit?Wuu_=H{_+BshVq1rTFc-G^cxTvJ(!+Y;?F9Jb#tClpRMsgU^>VH63Cu1XlC_=G{{{nH{k&`A6d#WGVeVzL&Zll8Dwj?rg8B6mP!w&JmwQZaHZ_%|}ztY{1$EfEh=x<qz5(q4)SsM@#KlBrK(2-)x@#*m!lY*wRJn;0$e@;)j}($#nzT8{7mFv~ZMZM6}3l9GB^&$oy)&eu3;TcR8Xb7@0~vJ|8cDCd_)XAnx-Z1JQkSPhdx#ZO2E-B2Aj9y4q|S<_{{@ns9nfk5I@;FmzP+z)lRpQT0EycSA=XXFxl^E{tW7)V)kyf-!$@9p5AV0y?cUx|=ULk@$K10zy1=HrJ2ECXJ`yQh_V9!eAWh8r|@y^r-|pfUX(*+p1g6^L{W-;nC)`zR<RAOXf=-wDHGd0tE<jU_?K56naILPi446FAGGD7v!=P+soTKWLX?=?~-jol@7XgnDeOKny)Sl1`^lmiD?Joq*!#$&n?o*=hN(!3|&|bJ<6Baai>!C~naiU|b8L6juG#sY%Dgk2?-%;^-<1WKJ{<avJkaOR@bRi=^T5inCDtpcIn|_Wa;Bql%DpWH>Q$g!20L2Jbb|wL`v@tJHvvan3UM&miuNBjj8q>kYwyY5TZUvs0*peo=Xns-GbC$4xY`ro!5VXb3XAEToHa71i5c8-hzcOOPf_7XeJTd6zAK8G7W(A20jfZH^i#5GUv+YGJxEG!WKd!HlBnNdj+TG%*;Apn4eJq(zp4RGXo*M#gw><`DRt=0TD-NYRZMy=4h-p(2}~E<kEVwfRl+TLl(_jL7YRuyn9^cv|PN_@#tsmcw)q<|F{+!spH)s?r&vnpWbP$qqta$?Y^9R=WYJRc)4`$A=&h#@>Mf(5MUP_h7oUYd}Pv^0}-=hFZ7xyko?aakX;rE)#p``=A;u|9J?6ZKYhraRvBT%AYXkvV1JD8UlASdD5@71VbH0LX?akxtT_)xvFlaB?_8DwYp{4{|MVO4Zr-4L*n58Uh1>Fmi#TRJrAT}e0G2tBv&xgBVxw%4+N!F{gVzIN_$3@wLJSw3q}Ylpp^+}Yl}XMhFK+)0XI-lm;#80Ujs<dzg=nCa7fC8eFHG&V@(HmNw|>hG<dz^=2>$rtXz%n-2@rEl#Qdu#h%7O#w!g>9o@X}886yTGk{ic5ou&0kqx0*kh3Nvp3S}Ho!tKec=D<`WZ`VAb5)f7k>yf$_zzRcWuXcv6W|Sd5L)IQ@!)`^yqLDrHzW6Rxv(rLUcsb?iK2mYLw)ueLcx)V#OOE3z?jxXA?JA2FqXCR;cLj#M{lEcGoCUe0(s6ES?$)7&!D*>b>OyWy-?z;@qCGdr;0nl$>#f+Z~R}#V%n~KF(b}9BazY&++x}EgL5{94-3j+EyiaFyV^{cwW5}@U>KEYA-=8h$CwpY=0rav9hz2#J>3h!X0tHrbgT67JH^$^8ONU*zdn^Muo#(a@sNg+V@(osU$~SUf*%lj(zB_k;ah<Xd4)+lh+q{@W=gqE)Ibc16=LukoU#f}3=0s!C&4p~KxLDD^duD7swJMV?-B|x|3g2eB$fg&iAtuhYn=3B=8DGzkur0k(i$gu5b>+)_1r^nvracVs&!d)ZBFh7h+`R>7~YO1kK720>M9bwr&ig3=<n<9U!|}+myB<5w;MnN7?u#rGNnt{_i>jCP$xlJ0ww3`OC#OAWA*b0YM>j_Vc{jdxQ$~y{KC(dK<?gmO~GYZ6(q$R)wX>x<o6y^SpCS%8RP|J@Ws3XH1MGMNQ?m|X!qf97AQ~_@BQwe#DH^~Yq5n11uY~U$gMLM4(*_oH1o(oexYE5F^bwhjMeRdYh?dlyrO5I?6M@p4l&}7hPOZ?_GjKe6G@O%LhH&f?zn<HxvE)O+gI7O?xEdK;k>nTDoovoFkXB?arN##l*e98-jTo_noeIKX0^N1aXX6(U(-U!fop@fAaN%vBa}1i9HNhoSUlMN=dT=LTaEwWT`&xOjyydVk!&F;TNq$dshq6L<evApJ`ULXqRu27^%J-Q%x9%~p_i7-HfiJXlFdO2g-&QPmHczVWDw|~5v&M{OvHM%M`g0Pn{;7uIBG6Kg@L%!J{Rd9XJuX1s`a5t)D*17?9DQ7v(i-)5J{64pwMqv10svvJdxL@L_~u-U3V;C2!yNr=~BI*knbg|{IWTu)z_7)d?!GgFa1;IWBri79jAV;LE_gCFc|4}jHL~37~qSqVs5ZSRSaRhxwNX3PEtajJ+*I=<)Y8?LeFY2VWUHYrpPB$39jyCWgZVFv9b45YD-U)Hr8XPS_yp>6C7xNO9u%f{SzjPq}qpodemoL<+b3wq$60vpkr}r(@Gw$GYYBD-bHJ~0E!~xrY6X~(|7ZDPb+;0WL2#`N0IJ57{01_y_;m<LK+WI#A{3=Z)Irz!wwUeew0_Eh0MNqMs|VmNZ38@s+&a8B^udIij7CTDm3>?YvJTZI}61iI4Eiof@ae1)@Oy%RRc&wPHJBdYT&IYK@Mzgg&r9SZar_TvRMSKfjEb9d#FIZ5uSnONF!M6b_({YGI9vC4vlQVCeF_N-_Dl~b|vl3AQWaq1UodEG-@xZPP(WJyA=V&z1^T;m3)SKb@KLW{>Q*ww;d>-)X<@h%zE8xySp`{7RxRXJLhTlY)@bW67DJ|>(F!SvI~2Uhv?BN0~?Ae1Xux8yql0$hGAtirJXcew|Fssw@0w3q;g1B-Fh1~17A{NHX(N;LX!24I()F9ALjkJ!6a&w#^j7@F|h<cQ`~Qiu<q%ASC{DT)m&@G#wx~*!jsV;Z_RGDAoNm~nk+_vq4ZRkz(P2`JF<xI{|DobC>A*~AX!di%m`j@<lP<+01@58Q$T9oaTbv9!n@&qkPK|lP|OjGpFedkvn%dTl3K?@40d@xT-|2>#{3)6cqnh7YG*nv&+<uQ4wjcnl=7IWjLT_Cn%@~yfu9hW>`~0EgmOfE13|Oe#ied<zkW&rQW89gz*|=b0?n~h&8M8Y9{vJr8l7|{mBbBi{X^hV5!K4*FDve)WIjCg^{|Mfe|rMLL9h*k9FZsS&Z8F^=B!!m*`<(Zxq!tpiP?EyJRSR}>;Qe3YXSN}Xx>b2a6__svP*LTEn^S~uoOd1-)z9rof6T*f@;Z>7mgl*^kiBJ=zo`s>C{|<DZ*s`;qk%X^s_$jM<It$S;^LR;_ns$ldJb45`#OEH^@GFkv@s9W*<-+XjVg|Y*Ph#I>=;$&dKIA4AC<==r*yElQ1Iionke)Ql=jr)t-Ml5L0sHeDAvX3#e7U&qP;~*U&L^(GPQcZiwKxfc{Y(7MPSqM3W>0uF$%Lv=$o@LP==iG%+1|mL+c7Y8{3F;m;i|<hl6|>&Fn=%`YZqSnF|)RszpMv1|6QH(S^A8yZcZs0ExN1C$ZOj4qKjK6i(jB(FR*Ldt+;vIZX;{9Ovz7JV+~@4%D?LQ_0*@yFHronFhFU5Tm3l}_*)zh_`>LGrqeG{HLa^aar}m1UrFI-6Y0Gvre6kP){PtRkgjI(i9eD!`Q;k4(7Bp0mwWY>f+vdvzVjpS-RHORL+o7v@H{fp*Fa=O9h?UnV_;>k_$Kp_q+aW&3=EB96zVe^vax1h>>(M;8EJYQ0T_W>OjkMH33^DJ7a{)uV|DsGd5ptGVn64XNEx546@6Kt_3F1Arl#kVn)@0}gdLn19<{HO|gu?=8j(t9zYBwMFJv@6#Y0B(+UgZ?aKbut?ykE%_u5sM*732~j1vn_R(l|G>xmzb&?!Ok@h7{8NX0gIOjIz>_8=Z~^jCm!=`ij6<2N9h$I$n*3p|d5aE)qMyUPJddp@I6OYH-!XzfK%mH$Mh#5p^!GJ3zS2m;UVe6ahkKar4%Uka`ZcsATMG+VIwjL|wbH2H>q*a{mgJ;bZerR1dV)IP#?-rU>!2hzOB6GjTIQciQAADXD<uK)rDan&ThW@8Akk`Ey()Z(1X;UIgE{}5R>w|*N9JGeW68Vp#f4;s0V``ZNT&Zqom*YO6^u4E$8}z^VS6Tq$sGV?PJRk*bCGo8o$MDaT_k+A=u8E!6g}o`^VKFqYW)x}2C+QVKcCT_FX)KU${%>3H16$GfJ_;<fwM}aWShJq;huu3D<CQXa7b=NOs?*V-O8XS4^?G{&BCB_tONkr&-hA#UUOIVCa8v*8ccE*s+zPp`7}ggqbplwxE|E<Qb7bxQ60u&0W;5GD*j3I0`URV_3K}jX|or;Xlm7jLjV|UOfJBN54VOytU`si8~3O$YC|r2?GNs2!flTkm&6>iOQwr#vP$Z*OAbKT&%*oa{a(Vfs?g!xWP(e6N;CsapCWTF8@=1w?$~BiZk1VNm|-E{Y+Ju<c}yf&;tq3L23_2{OFdNFFKfD%6;pf|?1qhd>MvgQ@5pfmEd_zQIK!$<#GQ$++-|WKhw13GQE$myx4I>-6C$eHug|H-8d9biKxpz@{$+uYo5V8}%Cr>lgkvMlr)CJRI8a1KiFXNd$Syhjjv7NTIbT19gaCHo$Dy5AbIR+W$JV9^<g-|3Xj?{xin@vdio;K{p|oaz-@$G9upFph!gnLQ<z-xLd?nkCCj2xXE0Ui<Z8oTZD)F<&pAm~#CeEYOJ~^ZiqVZ|=l=dk+Xy_)pGgm+r=lf|_1>Zbh@s59#d2Ci^?BNYx;fV5tsBQNE^49Xx#LG?;nd9+)9$<T>Xm5h+0J3Ktt9}*R$biutMA`<Wq^0}t;`B&;Z^5(o9$$Ogl>u2dP~2<KkALq%jbhAavseI$Zr<|p;u^&nRAoh5L3C1)_%bceClb`{I^K}gNKQ;R%iE=<v&Q8DbId9DmG_zkmpg_cF+6=geKYWt<$Rx&a3{<TdRH#Djr75?lTzYgFc_cN!Hb>)w1F=57L(hg`!XZm=f_rHBwtK}x9^3d#lC!r*jYA4SwAz(qq{^kHRQ(AF=AG4s~Bff@8o8hL{uf>+MljFYl^KndvYlC`jf++z@=%T7RGT5Od3VL#hRQF?C<JVnFzk0&G4ZA{a4Ufp@HY%Xe+PyW^v|qRtkAoszx&$D{F{_SsaiPl8i}&!{3g@k92G0oqG9g*I2*e(QO(0P}=H2z{ML)DbK8ugyaNfQN7@RdK_WgVu6X-U6tkq2X*hduoeC+EA_9%gnnj7Q{xTK5KO(|^weey=nPJQqVpBWI*JY_;F-*`JdW)#8>W)PEm)kgjas792I`&9rWQ8Y*rIgXisMMK)Q@c;Ng+2;+M9-N)I_U8I5t4mKZV-6AyILW(=}e-QRM+ghk~hW6zzD6Z;9?`(ze#Ri9(KCJ=&?)?w(1MT*mX1>9K+Y>!67>=+B7bK#!q7vCh9z-G12FU_1ak+^AI%(mvS5Ru;Hn_L(B@05Pp@PX?B3Y5`V?nORCpAn+Es^5{nzI(LPF2f$@;WU*x2?7|@aHx60jhrri>?ijzLZmoL3B9$E!GXuY6qQ+Q!5?ArdI7J^PF0PGPq8_qM9?dJ~&=QfHYY?eh`xZ-W54UmeQjy~Au<`m4n*pN`Bb*Je!Mk;aCq<5I5B`i5TDV*8iXp}siSyqJ%Vtgc-YF9wdb7XI=F!Pes^^8W?Do&EM2=D}vEM0bPJ9J56P&>F>}o8rnMu=}K=yBjn^J9|mWG6SSUd<mu|E;4d)cUar$G@<0Fn;aKiH^LUtsyb$Z5F`;ra*<8Or5Cn{7hd+QHA%R69dF7JYdNw9j$DJW3TYX3JKg7K!PEn+x?Jju=8m<>1L^Kqvw`R$AgfxPLUkgVU&fLR)ck9DS=5`EcS^GfIyXTplvi$-~1D=O43_QV@6R4Jorbny0mTopdUPCqY0R(&2QF2{6Do^nlN2jR$ofc&DXt<RL!96Pfo2LsnyU8ZfW<yV>#fWDg}5qkisx>HPG;g}YyXuEzBj<?<|&nclMa4F%~c!y%I<$nxKqR&#=d-c<O9X)t|yl7X5VCCzNn6Wxq%eKIV+e?-cG8QlsmZpKncU?VABOe7_ze9eYnN==Yjz+kIpOf4M&bk25~S$70hKG!~g%lq<#F_pOdtaRNGWzo!(6;g_PNyU+bsIUt8oe-(K$qZ$|D?T|G<)*gQf2!~%leqC&cKuZRO15eM|DdPV*H{?IX#5g&>a*v6>?1-R-50k%!3Q&E)%Ic%xrlU}cNf{(Xe^$QG2&M~4ky7XUZ|ypeLi=i<_Uez?p~!dK%@{H!o2m55u_0uKMvUo6$fW?3A70rwO?%iG+fbYsG&|4i<-)5hD~y-3F=Z}v1^VMD^n={SJ|^c)3!&=y;8YBEaFLQa{o)*4l?6JArg17<<A<*p>+$m{|xgv?oQbOcEJolql!AkH-VTcO(FR8`(MU3rQEr*L;(2UTv}tj&v1hC5V?GMN53=2!x3r;ONu-H1t?%y@&h3)AJTH9nNBi5L?y$v!w+Xq0brd33(llAw8fY}>%cYWE1$;`oH4;=Z6XAK&ZBh;fPLHz#j3LK$)czP5X)(Y01OGu4C8<&*@amkHr<TcQSpfs!?>Mse#dvGG3Ndtpc(uOsT8}0&VZ+*Hs>#n@k7fcz)34?Mt_0_ydtF)$DoVR=Lj2IXG{kGP`guKnK8(#H80}@->V%y3%oMDJI1{UY$(XS{0jK&=Z}8BWI<1t@5Slvm?b1|iOSOe-PcG8Fez8JAhvwW$<OOl?xklyU&B@0Ud<FS?>MUpt7l&-XZ|r;isW^--yk9AljzB(yBI&<jVglJLjK)G*OkjZeY5k;*@C3StGm>ahddujy%903Kp-cbghIlNM`!&LF^Jq~>-2&H+uWQf!O7}neu~P!`*#*JC)NGgXwf@fy+W5nGXVSq4k;OIfK@X-#Vi&=edid9Y3>&uMB;p{IY@)PLP#;^%o7^+)N>E!a|{KCL@JaD!jdP$jO^vEl_(+;NmXXESwtG$z0?1!$OnY#cHAw-nI+D2M<^O~XNFp904stlsELtuG|tmEk!T4;GFI$j@}l{aHiZm-RQ!o@P;ISPc@R@^<<+#eTamVN5-~{|#y|mfr1`06e8X_+H3QdiVD2|zb}pVaWTlI>6IQ6h@d5Y@yW;w8*_?(N+QV%QzZ7(&j1M~|N9LxH5QFzmodud}B#CTGNdH!mAyg#7D!YtL0(SRpu?8(c@hw|TU(^GcUVGe{QOJ`*k;jm&t$i^-n}6gE3u7k*kaWed;Q&_(4DrZ^*D<XpH7vd4v4R30L9ZR8@&YJ>n_NwYAvue7%KnPShi}@(-2)vJMX6%Q-g5V(;mbolx;z*VqCdf^CkmM>PQm9`^bj@NBshr?kr;_$P!ULtuvI2OVg)F{xNUOpJ0kyN&GZEi$n9*QiWGTxz&Fqm%qXm#`<FI)4%16o-u-LIRUrfogCc1ZL#;v~h$I#einHtYvWI;Cd#rJk<8j%XsDXhGEvegOCxKF7rNkh)0!{)8OB0|T31${|*+7`vf;=2>{mWwCp&o+7Sh-rY$dkxstr+ohC&(`{GzX4Cq>T&ac3BOHVK500S4<-D+R{oJJU1mX5Lg+uVkAKC<8IO-MHa0iG$NmF5?(pk&@aV93~9Ro3)ORh__Gu0qc&`YM=wF7i(VL@V)&32{Gte0cQ}a0OJQWjF~sJu4n_wn%qzwc=Qpa3`H=GyG-{!6|N9XnS-dYpGj!_h6A?5qyQsomji_QnAn12;ku7$%0aL7yLHoOec7;Ee@>h@zy}4Guk0Kn>IfESCHQPC3w?*dSlE@IjCgiXbj7i);1cTGHV48~|)^H^+O9EjM<&<`>cl&opT5R28$`Q=VQm#ng)Sh|{xd=ZVUF%c*c=|#Ip$P0AdzhXfqBv>*rrRi2cw{$=w3G0*i92Kfr)Ag{?Pl#^I2p!NcDS0CQ88>B(acYQZ#*o>G*t2B5h&xA=LpyZba(8J7TM6b>#QKLlzYeMOjdC4IWys8ncS)lJf?=-O5tGOQfrgC4m@O%C%@p^mu_r2<(21m*$XeV`XlHz901UH4>>NtI5;I`99+k8tHQ)-3F%a4yri%m&1-B5-9#fPQHV&|LXHj$MW9u7rhrqWIZPU9N@BscaIpuxZW`T@JU5fG&v^+brxj|B9PVaG-6iJ26-9&kl5%(!!Phn|?lE(6iUb;af}SKnf=&o^bIz(BH9A*1R~1NG_jIyYMnYi`n~$m*>DsP0|NrV}DNpG0(3<Wap&Ne2gA9HvS7p)zRy^YEblIWnt_w_=b%T6tm<I=qLGq+ZY)Y&_f~+Dr^5*VnH?W1Tw@hD{K-9i-+m4M{@8eJk?X+pp*g3BHN|EV$xDs4S@_)W)^P=BG;zkt$aW=1|p{?@J9Rp7==4PfY{mid~r+S^v*z(6t{T~G3_@KBS--gH}TMY3Zz{Jk(6|U89##<Qy)KvoYW7#a|nDU=-2q67_fe#_>&g2cedD6?n%=rt1DFyzT4m%q(s6jp+eb>~J$n!89O<7=TrUDmP^zjC#RI*PdI#m6YCzl8Wa~dJCR$qvg3}qf7_!)L~M<jPTl=9{tX4uS5;-sL1Ih1pTE7Jc4b?ywMTZHho)8IcKdJT>T6Al{Vbg9R*QzII<-wjb|!FnoT!v8>>>&X)NQdSRL7DCww-^`3QqybCXWX3BMb;ix#2%8x?j^Hp9?0Pw5G(rQQ>>E@_?h|~0bgdg*dH2Pkd1A*%>y&rot*iiwgoq4!za)9y?;H(K&w~@CiDl5$A?x+^@+Gl9{*|G4uB<bOqVMbb^B!^I-|zNnqf%y>@&}AK`=#R3d;Zu5Wxtu-Fqi-YvHx-02B)!f_%TtU{I6tfDE>nv2DC6|5Rk4{39Gla@>b=h^$7%)8NIp)v8)zGFA5tZRH4pJ+A4MA-=j7nOsH#FE?p&{IElPSrgQpln0sH~=p9ME@T-uj4N+wYGrD~+nx|wch;+%QQu)LD5=I{o4T)QxB}5#~uP%$&!7N-vX!CG!?yMME##$#%mO2h@uJhz@lZ^1MOpXnCAtLYkvZ%BYU3sJW@G+(AG~k8AnCtxQjcpQ?-hF5J58+@siR2!7vl=n4H#vL7Zukmf!6^Sf_lUPV7>3{7>Ulep&ZpSK^V!;DJ&*v!4Vo26^C|@=N|Xvb+}6XSO&@~qFi9zT1P;L7f1{GjqYLD=Kq%-3?(pi)7&*zfn~o>BqV2(d1kCURusureEFJ@9Jc9ZVlXg@I_U&s<2IdI~4w0`Z%p&AkJ3(vk;YH&sKoS*4VtAk;I~tBszMTO4QKjML2)E3?Arz>Iqah-(hh3=(bJG;<@g?@~lu$feY`{1CLVp;smwC^tGn1l5#1(55GBtuV2O5O_0jR-vcJ0ahUvrWJ8Sxszrh^auSQPz#b{WjQo3B4aU`wDhi)~cGw6Po<+8p)&UdpFcx%80tJ&KFja%>Iud^K=uezyW>#7I<QJo?0Ob1v|ZrFBd@#Gl7KIJzl{Wlzb9^@3i|?JInbW_;eF&d|(T{t+$jEoO<)zQ{GWq-1*W%7RU-e%sx9$)CON&ShGfa!Ocynk2Fvq6(`n_}iH>)NBDb6+?Z6Ke$^@*&jFqIUFOa`g-TMGGxWsOsx!2dd%XrA1m*oUrJJO#n{zA=B^FTj5c?{dfm^QCCn%+oQ^6!VMSuQmF?3dK8gywLe*wmBsr@^;XZ~3&$v}=2Z@Uou)Tdv*%ZfZp5!=-=Mh93epDKQ%KgP~A=XMth@NOvsTELAIW<A>2{Kf34_&5trXbsh8^4%(t$K!(^vu{vKm+jchfn~>q4&f5Bhf8M^;nZ3wIoO-rDgknJS4?Fm9XYBw`D!TW9Lef47@6p&W2NhG-D6DXGhr>Jjgy1H1Tqf?h<!mARZjM1VvNr3{i{omdqu@B#);CMDB$}NSD7IPh~D0+qiB7&W+BqOI#k=%{H!#am(8GEHD=tpM@BP;@huJ#geE*(@?S0Kskm0QV1Mok*X5jfTz4qV}6~(V6}=3;0^k8Pkk$xuojJf6VI984fAOkBoRm*U4sE>u$*H+p@j!&)x0#+LC@`=-7?8S75Ba~rbm2^Y4TsRp1I0F4V0B>@IZqfC)n{RFK_j8S%f>B16**9>l$jjZcko~^#n!%fXV1!`>C{wK`Q!f#5iUV|FWA7yGVqBX<J#^Oy(-9DnQx4dS+A=A@%X0bWQ;>%ZZ~1ML78Y*BUu7KTrb~jblAnaC{W87AKt`7d!N6nJT40i(vfawOSq>YI#)6_~{aloO0<KV=x20KKil>a6WYmQhV<L<2x(9NrC=eDN|3pp!||@mkg+ld-zKt1T|KR3`SEy*-N#*{lqw>j*wM=HHxTY8rHMMsaD`OuM7q6E#H4eEo>r>9Coz8peuYDwIl7|PM4M?iALy{aXEvu*DCxp9Y0I7BGgAqH-3{0wUT7cjN*|{ch3cl%)y*l>N(RyAE<L$JPSr4BC8~Mfz~erWv41o_OmchjvwhGi1O&N;F4Xd(}`T6>GF!vEa@P$@O;yvg)CHBN7(&dX#=mX+VJT<jb3i1-O$rTQPR1XJ*kxEnED7`mTv)IP{+h<`$s@{c5AiKgpv~XidG4o@&)CVrDniLs=6UFWE7oCacPen+lKiI!7jI~rq>DC5lw`DSSo>z5^sNl28B?e9*WB`;RzbyyU5eA#i4Z$J;l6^wVU+tB>-eVaZ_&UZw0ZW_t_i_`e3BaBi2Og>?yK_6vq%S^98t6qvm=e3xPd!Oo=(Q!NmpQ#EyG!yjUj)vgk_Di;th1=f8t9q>L=O;6E0~{GU(aCWu-nHVDZtC$XMVf=YV?FX9PP3PjVddW3=nki*I(jbNR_H-16FnBPW?dijxvlS`G+-l3@k97qPDFr4%paGVx~?{3@EOrsh-?6qoziU5B;4qzf6D3`x{ud|o7;^G&<P_*9sgubHdj|~!A{iT?&g|Bi?XplzlG|#in8B+Z+1=7^5!=5MFFZj7Wz-h0;*lDEHnw9+*EpbD&WTnh6N1+9}6pve3Mz&&=e#3-U2Q^=hXCf3H*|Z$VSHa^eS$k|<C#NNYw`88kMI&(%l=v<j1Rv+%;X;)kFN6CHpw>z-L#GABfL2ex_pJerx_>A2N+RR#+=+W5s2$gt2ArVpZZiL&Bm6L4EcLg87hgwMYBpK|{8b)44o&VXm^2Pk;-iL5p8Ond+WF#Gog}FFWfCuslreK*;F={7i3i+n*<~cEKCUH5g`wn4dIJ~DBXI}|Lb(Y?Nk23dXea7K3KWF!9!Wz*IF1z}u9bl^OfRM#$Po9{>FPl3s8L)$Hr}<mlhKU-P^IkijM_}`@|quuX{dfiQ^qD7-B^W^1I0gz7+zcFB4=Nia8IJ5{^t!6v@$!n{(WS^$cnWy!m0HAjz8(3J(CvD7l^5a#6!~au0&9#Jsd~;K^lYCA28guL98qZg#YKuqVt+8Ph*=w6Udc2Q!%XQPwYh0ycuW-`EW`On0dO@44CnaN9?Yud{62e;+F0*5hvwPPPl6Fw3E)JP+xjM9{zi^n;|tz<u?FMFCGB>ILrwQ1g!C<K!=<N%sFzI><x0+;s7qsh&_JSp$(}j@F#X$cs0kG4LmxZi-4_R=zAhu;>8_EQqIv`DB$(wk;hNDv#rwb$@9es-w!?J?n%cfOX>&^Sxr7X)7Uc-A^?+V3Ea^}w@k%ZoZ{?_A}3Fn*al0QDvdk9&*^}Q*azB~qVEDih4|yXHQKC|UpkDT(60rk<BHsI`FCZ7voBJ;KI!U3P?|>!nsj&tevagDU~OZ!-bT(m$k$>KcLFGq>iwfAQG_pfH7IasSmH3{pyF&&&0>K!-u_Ui-amWcMKOh5&0Zh2Bl2ojiYm`%%dzceT7^xJTj(GU62rB%3%P;eOB?9WM_x=PYOt3KBRlKIh^heY+g$9f1Box+R>7BsLF<)RjIs|&d@GNUt$<e+?3xR}qp`Q3DD+h<>&Qs3JaYsF|ARbojHL05J>3Nh_%K1aRPs8eF)W>-Ei`^9{x?>D&9uqD(91FReml-M$IeKr&b~Jg<l(ymxq4YIw^Hu_{m#NItn;uyB-Sqlra$?W_Ca6pqjQZ%Xs?6PYIP0!R`S2xVuyf4(G#j`?k~t@-7H4*!D(hbCCn#`HL}=^96T!_fJR&57T*!}FTodV1vTfE**-TxG2hU_gO!NDd6I45UV44Pl>7LAXln3)ia-MClXhqNxG81os73cz!6k~W-Ln_}7~`%`w5Y+fxVmAHC1E8-`WxCT!}tQC>^ZsctE>r?j=2;|g*nL5;V%;eK1ci=u(L)NCYT6(6LQA=2JKl~9F4?7t~rWA|H-9%t}Ud6!`7~Wi!|56RsnvFAiz11?&#eR$ui07!g1pV+qN&t3L1;UMk(HwOlo|aN{rwL)?G8i1tKAsRE=LJ#4yn@)1nTBAs4#o157er!n}Ylaa1zC(b+fIGf3PjeO$g{k#-3%T+-Vx^3hCspy^WwM*@#k^=JN!KuwX=mW@j8V~Qwq%f6YQJ&#CC-JmjEH!v|Cj@BA0^_CA_;D-t5s9VM7w0}$iyZ1s0WKv*jqR&+pl;*i#ghRgazXl*xzhG<(!&;GPrC({=4>v9wXyT2B`?(u5pfhztij`SMmYiayIX)?JbU5)KMMZ?*A7yV2w<EGNAf!x~{1H+BZf(*E)_kM`z{en^&S4u}JEUKhD&@mhN%6Au#OSw+p@DoNLKc_)b{=p=li+1=E#+Y@b}nW~*QW==dwH`BKSqELnsJ8j-=1|LWdyO=8UjLj_*nK?3q6mw!!D9Ri=A(uFbE7<8AIXzj#sa8E2Rp-qI|sfjaMP-YAUR!m3N4GK~ST>ecu8&8Ius*l|YivLnj{v)G!;9#bU8j#eZOu_#u1d+a2V$tx@x~H-Z1%PGFD-k1h)*=Oyw(5ar>DySz<Ju!7=zqNmLPMXH-XVQ52FP}BOEyoVn$z6e3(u!LTAh}l!c%oOv{la=f{*;kv?hEE;086TsTv})XAOz*`?13N`AdrCcSP}hV9O>}e?OF}Io3*5YTP0xSgzG*oYoC%M}+;b=X2^39D`0$>1IM$+>u@8<qCeD3Nzzs32x{JgJqQRxoM=(Ruo3x$<F;gIAI205FCf%Dl!jVA_Z6gh})!@+NC#r%7T(SB6)Lde9b4JerhiwK(0Jlr(kdf3uSfnE;Q;>nrbNf=82%b_JFIuy)U|{?OboLJ(?!dvMLB+humkT-%s5+cbh?*@T2hiH*JeksK1%?fwSOaj0l-UuAqf}Hbo7I>HpwOs%B4G*5Wax+0yF5Cz{BdPn%%nmp%1D21mn5iIU}2Wk|G`n;u+^ogJTr7xvZ#9}iosK6pgAaNnPVS=VeltKh_6(fSz0R4J*9Fod>Xzp5vUn|G`-QQD;^Mfalyd|tzc(FV2Lc920bVKRhqBY2q))CLS}`1&!gfrI{BEveBE9%Vr8gAz;ACS=X?2lep^@MQWlDn+U4VEbH5n3a2ux*9c)&fm(W`qSF&JSzjs(%8{e5_Ph8#I7;*Jss77#&rUkAg4RF<ah@clNYgWzHD~Y6r@gMx*^TWB}$yN)HN8k@>!=Au>Czri|B7NEM2948Ob9vVrs3ADjhHI2=OZ#SU`u?Oy$=)5K!DzVo1>7kO%YFmlRN*fRU|W>t{~)W<{A!*N<Aqwf<KYVIt%AlMt59Z`tQWXGNI`n#90G4%I_n@Bnd6_+C<kh*MMREr#d)G^U^<&sWx^A!CMc0{yK)$y#kqN>d&qT-i(B|EpXpyWtB7{hq-@?rOj&>p8K6`{phSDEokBcnHFw%v(%E8J@ofi)w9iNP03SEPpdiHFzLUGXcAcs8O}9BI;yP6Oiul$+-wKcl7#Z!KBVo&>NcidDkaBUhM-(;Fu+hZYDlC<**)7OZvu@8=nC~HKt7yaO`tJ!5RDVKI5^5oLGvC18{-n;CEMx!(uErC$`1F0O6bGK}qizCQ-ca$hN0raK>JXI?&1yOc=V6B611wuk+us=?jHWw@rg;Cs6Xr_iCWZ>YC=-GEr{?Th(O9qN6!V}?F5=UKFqH&whU+{PNpPb@8Jsrszbkqb_Th+Sdc&+-1t1SPEJOegn~8`V-5P3e&A!bbx^J%)8cx#$%I37XUV$N;rzUcj2}KxBZEA?iWmV)S!Talhf1MC>qf^*gY8`JOF`k1%q8SH&?%<+0B7<=8?jedwKnT;1hc7&K8^aLAg11mlQglveiF`dW5o_!-rt#HN<{b;mOb_9~@-HR;V<a*m)1E=e{(L97%rewMkLFTV#xe$%-HT$Bv5tNrk<fiHaTLrHGO1)dlCtjKsLkfuRG3aYAgt+~N=VoskX~)xmp7Me-n*P>$v`-1zX-s#`C<Mu4l8J?;0^Iwbxp|cD2;tnI0bK+t%bIgF5cm#h1OlI1gTK7I)YmKA2_H|V+M&Dy<Ut2yr)?mFXu_P!L<YB_?M#ltQ%jCQ(%t?z@r-7(oMi{PK*M?mkh?BId==q#DF}iyk}R=V&)s5^0o({1YV<CNi=drH%&qI`&JJaK{(%*St-dt0W<cvyi%q4n?4rEvHLnOj$1i{YP5zcrAcc7dK@LwdUiTuPO#JK@UR{y$sJwPJUQCh!arW6Yw9LQTC6)!MusrC7eV*c>kK%@k_um$Z)evg*z1WErtiiHTr=VH?I&|#1L?Gw#OZp=8iEpWK&-5e7;yI=rmTu}L=hflFoeZgbt$i+a`|HfC6?_V!cZR(;mbf5Ww1D02x}2{d7X0`r*pHZP%(14ojd1DwAognGjKA5AqUd(w_*%0T-AX?nK~lb>k!~xY+yk}drJsJ35|swtR%8R=j-}5ESZC5oPO$2B13^MM<EKGJFJC2^sp?i56B-ij|}P79GnTvgwPUagl1wUMd<%5-lllVO2d94r}c6(Ortg}b|#xb!TJfb)!LeoFZls)cUA8rRSmu>gio)6RgOuqCKG|4i0>fv3_>hwvGobQPZuSXivz-ZRlkQVE^mHRA8KAEsrkWs>TBUaOSe%UqJZ$}&iwcN!z;wnMzY`SdyL-J#Fwx@UFv}>^mviut`SAYlG>r`G)-m=zo=xIm*pIBM&LR)gv)O}DV{carj6vB2F{izkINrf2Y38h45f*s@_UViC^}i42-@L|nt$&tCk0Ip!xA*Te|hGcz3kd}qdACbL8Wj2wfnI69>22$GCWFEjC(=aBbQp~T&OGDYczWijN%vezw<OIf5dSf-)aD`1*_~lj@pT)l9?_x#x+3<066*^$GNZM<C=$s*bDzeLVLygzFo#I2|FU9{IHSZ&4*Y6U>G_6N!k9^o%tOIvO?R<=+z9P!QxBoVW9~+dDD`Tl@Nu~*1HI}wm=Nv*!b|3LJMsDjkq+LX#pY_fG+;v4U+&g)m8$4@CMcla-tgy<&Iri_%}#j)jRga4?u|A6&}m~29P-3di>&zyavOC1^r|Q=qI4SNMt+^aeSKZoCiNzwuo?e3V1ux&Z@L~%3lurd%NNk6Hnv6({${aYo6d%9Q!qf;l2s+*k~DfIp(0^E!cj@H99uvX4hF@n4DQ4(W(Q)`Yll#rIGvx<ApYEXrKmz$-+=>oFvhPi<mMu$}G`z!oD~8wtka@Xw_nUcSNTj@C(>00tBxka7bSrgQZm@<MT2Uc}lR)i0duS*hNlq!Bq@~dGzMs+FFP##>W&5M5(%hgO@>G%p;IK4-Iq_0g<g(RA9SKxUB=~k8S1*K)b;<7FOSC5~a*D2Z|?VZKNgvS4#Xs=IG-!?cx`@(TaUUKm1#?J!Vf}K9dy3<ot9^%Nr1@NgcWNq!P60z53tuPp$-$-((3&cb4E-tx#W3*T}P2$pXsvng#TRrdWcVkNkWA#hl*Ov5W=CsXc*_4ZO<$m?XN$@PAW(wpVq7>;wyJY`8+JJK74Wuw{Y8SN#V8n=_s~9MEE#1iDLuI2|2{vcSu>F09@ifxD$3;8Qxl*K7VG5@R9rrQvgzc;TZD!Td!h@2<6#OZ=v^P>xg9gE(-)hE{pX-S?q8gAqkzC*0#fbcePAu$C|ZSOEbgW8%pOmXs*O@md9=BC`@4KVlIqca{%E&3V_^&*aUmlUM*P?(s${6!f7)C|x}P`?v{Nh7tKw**G39Oz4C)y4Db3BD*;I&tf1ZFbp?<1fLIU!x<((e;*AM_WB;+S`!SDrh4>h(nEz`)dNr&>ny<~MH1&b<Qgde6;JyS8040r`$ZBmgkCX(m|Rl!oIFBf(@1`ClcuwLAP4M>PXYaEde1%6=$FZ)7HfjTw_}TQPYD}@BU#C53x-dDQ-;7Spz}dMFO)A!qOf%uYQK#rh2IqjZ;I&Ca}#}*!9!ezXP8Hw9m#wC+S47EV{mFjRtkSMscX#l8*YJ=8ureE4(FR-&$6Z`{Zw%I`wXq5%uy+$q0yT!!CR(;tH5P<Y(D|#@t`N7g_{BxK*>7i4fiCfJp7z9gZwS+o6Af<D*Uo|8Vh5k-#6zbL1y7o`p;3a|BSS^GK=bgD0Z@BqfbDbTLdjIy05>}1~-F;{8*`D0g<0hXP^D4W0QK>CBSc?K<$$1(M@-s7CRI_sZI05BE~8zj5-2#Sw!qwkjwQap{(sz@h8MBVp0W}%aqLe7X1+tbOdn|TzS4i6Ojk6vL6UQFcUStVAg&E7|hOAq4xS35(LU5@RxjobAXi@V{$>`#N-=Dc|Bp>a75|DOe~l-p6M)X)+9~5i8h22*Bg+^W-J{8U=q=NU*rMSE0FYDVS373*`v*3QswA!B_1+70(Lp_O$X7ur|(lVkl)}va|9JT(j=r+<QYm{X%*t*SeeKi5pomKbrml0!pIqw{raJktg*4Nk*I>Nb?yshf!Ws4#n)TPEq=kxqr0PzRc@6-IkL18a-IDoUL9S~AoangsDu-4F)>!aWhS1^UG?XfOqNq_j6>|w16&Fp3fz0tFI<hNq82bqcy^@TDI4Su(sl-+nH&#rpw}<<_wRU^wXaz3V$_`;;CQ1*6lm{}inq)XV)PfMDlRb0h2gIHR<AmNPAK$)D-*3Eg_-3IDBlc;UJU3FRzC-f550S68iKWcq8uQU!o%?PA-E>yqT8BZdQ?Mz=myVe!W(=LnF5Xw4A-ft)m>XqEX_DWWbpp$Z@h~^gAkQMl6>C?a_*6p-lbI*NsbUV)<i%$fRhJ_>l>RwCu=xBUxN0x5xK1Rx!AOvP%QAd6HqBowtW%%2Bm>Y^PPc+m#6l+K379%$@RyzqTCxRddT(*9`a1G?Ea0?Af_6A%t7LegBwx5o#*lApTYkre!7tNtP}Et1%o!+UQYpld_uX-B2Ancgp_6RBszB&IYzBH=^HT!AiXIpaG_GprDv}HsYt*x5BVCx4%j{@V2kQ#+wLD^icqlF4IO&fZH!)qyJ?`t_rT_FV?>@r*+4<Z-32~O%Rss$75H+c1y-kB&)-i60iPLL?5nsPxGs+;<mOOiAepkD!KrgZw9yL`FMKF|KpmU`IDlWVR#Chl?F9_Xs&6(#j6pH5N5=VL1)%L5i)nb*3xS~hkB8ZBr?U6D^BGX|aqg3OHqRWq2sV<Fm@bu$b_;(~+fekU@SggBsnYw7P~&>r6ND!y1PmoPnFQ-B`~5nG<g-rL%%&cMt~qO8gt!Eyfu<T+V$0vbeC;2&l#RWs^KUmY{s{*cy=}_92rCH0f%v`4+@qiFivqgg5%`!!CxBQ95q&^1U%xsgY=-siC(-NPs09doJ0n`@aP9$)3DjLIYas0ykVXI+E=56Y<P@~?>_9Ae&G{Bm3L3TQPC;JWS={>j!$vlA!W-A#Uiclgh!K#mvKW5M`)JnIb2V=Wg|WM;n#@zt#|4V$1~dnwOADwGETeCe9&50j<fH_yy6BB<eSWU1nGi7(;Gp;;(?R|CtGrXraWuxq?tB^PmS3NgIP)L#B<b?sk8x`?_ARiqS;R-J@mL+M3P<J}OPbF%j+d}65-s*UPSgUB4`BB_TL`u>G_4N=lXKJl+E^DeijzHMt@919?x?P&Y9~|Qe=)8UL86$Gz2@2*L|p(=MMkaFlz}eU6`+Tt3u_*9yL-3dEzyz_Aep5HB?{W;8gtg@E*U8<<bO_!Vtke_ExVv(zmhKH%mEZl{9PVs&^TQFGux9U)#d{!C}EA3s2b~ZDvKK?TR1L@bq=+Sb<c8&=tolNB5N5C6pW+9MB92f{A++wRlg%{3jB=SfOwOoXiUR#a!YB*uzQ73Y7|XIsPYC=mr+t6Knglwvsn(e1i^x0{<-#BG9sBf*eYl6Pq={1*rL8vR_0i~pRG&EqQpr|Rj;~Lrpu?_S>eU^nNLCTftrBrg<}EKMg;hlm!jz~aQR6#7mv#{16f~CjO8HNadl(#q<(2<!k~Q^#*TlwSiW$24!p_+XQJ9NYqtaB4(vMV56}xA(IPqa#&yuK0E!KIubACMdP(mEEQXAPx;m`<38{S_r6UXFCKacrB1qVAXdbz=ddHUymgV1}Lsp-F?%s?xa!<zU?mV&oj&{&Y-nTdnPh=<z^7b?5C_r`yBFwzWymC;+IS;uKCzZw(dub`7OhP~NeF+1m8Inz;Ioe<;ocw}I!C&zZs6_)d7#Ue@&eOYrShUQdh@^U{Kh4utJ|4J%Ro@V1)5T+XXsJ2Wu>I=?x%6kjCi#7EQ>>V|@y?SN_j!iOGVGG0sry$J1k~S;t|WYRG^$JOXcYt4u`&YR?#3Wu#7_0F@D`=lX(9cdX?TZFvmg>>*W*XO$VFYlpM@sj56kZ%AbH-%f%R6eNO0Etd*f)w>~qI(03e)kWW4q(-`v3>i}ArRSD8eV^_xaF0kCJ1P1ki1L?N&8dznE7=OW|M=K0^yzWgKuB}9x>`1wJ55@RYOv7Z%#mY}tCb&{{;Alo}^@fCyew^|Dsb29<sev#&{<`suf+olKcZ`MKzZ;%esAnpP}bJmm)oAMuh?fl(qs>(G6IY!sN1d@@PK~z|hCsEkQggY4u)aP3dEWdkI+i!D48FrhD1PlEjZxO@a;;~s-HkM%CI_rZ<G}c;PJYck*BD0am>zfSmC8nShYHBP(RlcVLn6Q*Gt{{5brc_oJmvkIs10^U_iTraiR1O{+FuwebL@H`y<1Hlfw&x<1e`+`(>^P;_^s_asDmEKpj9>XrRY1}4u!2JC;VkqQ50dMrPLD$UQ8ug^VpBhG#MF(9ZoC$b0bBD+$;mx^UQ|UG1X1a9f<wG2G(Gwct#=#F(nD!+i-h^Xl<He5FU?vPb~<&}m=Ht)SPD$|1Tb<c0#tNp{Ccm%e;H?u91D!qCld1_H4KnQu_T-~+=6dO?I}uLDMEGjwJc-4)cMLYkk>qWKD7;gqBz+|1QLpJ-wqPJH$YCc?j9pHKg6`rfV}uqO_{8vGJ7mn%+H+?1D3HY-X5RbR_gqVK{oH&gcY{(>!QQ}?4|P@ZbkB+WlWYJ7|of82q~hMnc2%|i)IxI*|Dl5q6FKR(<>xwSkrIPNM-kuh|POGQj|G}%ZmD)&h)0Xx7^kCdZKDSbOxKr(W9CLyT0UX*bMmXM<gjJMF}Q$q2o7<1OT_fEhW+yHUxCB1S>_*(rypPRIb?yHb?VIKoRa`-G<X&W5uGv7^8h%NyGc5AyFBwGd{HI9EUYXKNtNI17w%DRy^-bEVIyDVni+*Nn<R$`z`JR%SaA@{iS<I%NW0!Hah5g8flLRE9DY-c(8$stNmi%z^$tp_Dbc4VAB9ckVXR%;cYE86RR`{n%9utHmO9kTyDieA0Kquk67H?+5-G)8guUPje*7d>AiL{EZ&Xi;G-Un(L+@smOu_-jf8NqXKgw!=*|_f&PW>27#*}tOzJoMZi^8nW@zY?w#Gi==bDgx@l!vVJYZaGnBwMi-oo5hlSJ?S+2mkd;^?8IZJk7d;5h={SdeE@{zcNj<A>h*14410c>=4nG26d*@nfziGP4b+q4=Z$Kp+dRTE>}9`(x6!D70$*%S7M^79Q2W{x@n-=cI204w1~a=cEQm2d|V1-9QtD?c`)ivJ2;P7u+U5EBhWE4iIccBivr2h0&*|T&7f74*$!kuZ|j&OMm_bqzY&=;vEMsND3R<FQ2{>GhIT)Vy^U&k4d=>klln?u3@KP98y$Zesg4<MII#(JBxf5SXHP4ad-&s^y~irE3c}RzSDh;Fgk~MS1{OPPZU5s)nJS!J#mjaoTE*v{{<tQuJF~dd7oC;8C8LIdlzyf`>rIYW#aF@cKUVO-q|PH&0wE3qO&nUM)>1_{S<ip1JDy#0)Qf9+L9^(I2&1pAHB_p&+R+{0jt4Jse@t~$=`3UK!S#48<<x$+B58^Ae(d(VthzDj1``WhpwLUv^a*@8n`1gj|LM#t03k-bQD^3CFX-nbGSWPT{XZg)|*~1b5jFCgix|saT8sW`nX2x_n@-Xa9h;8lGeu{!dgQSPm$acF>Dey!F2K`oVW;^Nb^KNrh5Hrb^GY*FiPHnCgZbTJ=|<3=+Lzm4O^F#Ev~48tQ?jA(>M@fn9L#K3a$tCWEx;cbPU4MhE_#xEToWILq0b`KU1!<u3vHHRs6F<>Nm$ZgB3?Kt^m#!_r>_-k%`kqLQI8~+vHg|?mRoVy6ab(;`YJf9>hMykpxs7%NGb1*zh7=t96nG;`zs6M)*ez&)Obmp$<5*7sY_Q?(|(v-M6W;U~dhTJZmFBqs63XYtiOKpwQGK{!q8pVu+|DWxkIAO$w<&S*1mW8nDG~@j>=+pQ*NQG09uzGHMg(vLEPyvWZ%aK<*zK+;wkV)=+~75&EwEWLR^P57%#Hw@ZK0PfTHtwr<4gR&dO~e-yrN+M{*zpCE$7M%tuYz&)heH|?~9;@9n@ngkpvSu%fBF0Ft;P4l~;Q93He#JN}E=|Dgzh?6;e48ygp>Jg|_iJH)%XmhlCK{=nOQ8;}IIc4bBj*E)fZ4!=X)Y59FTWTbQ#osf+6e&<2@0MX}hjC6mS7CZnBK!zt@D1xPU@A;ba^o202_+-zk@1iZU&Yd@ktVItW2JywVKb6VwR4dUM4$3Ar*t@`RLea1L&!0uA@ji(m*lO7(iUSwfyM4fT=T^~=t%A*Qu)Mz8-rc+z4q!5!SE(nj$j!YEVLX8OpI_nXylyaYK_>wUmJi&y2eR=%&p`A)!=9uU~eXIevwAgN1g_68%B`$$byxY9|x&=vh-x`tW)80#5tIJWxr`(AOx^mX(m?mJQG?zzq1IK@eJj^QFFP}yi92#?;sb2%lDWbD;(#(>2&C>1d%-E-Y!tf5`33tn39DK5JRaR&bFyD*CJY7W8h$)3Tj^U0B9Od6eHtMg~Ivq3gJDSy)Y`8X@K>2{PX5#=RwBL?JTLm%Bc;8$A^!-6(Hra@|&{E5op1ug~`U^T)jnGzA~@p?vDbOU=|E`M&mCte2p4$#)RVP2IbcL=%=Jipnsl^k^~whD#Iy`sNo%WFS7wHWgoXDw}&ldN!}Mw80H8DwrzsxAD`A1Jua|4zqB>DU@{clHJH|kd80TArylH6*ZTcH27W*H?iGoex||DpiKLAFAb2Yz7bkAT4plj&xCOX+RlCM{BI3~I1uCs~H8-+y{-b5K;=oIg$G*L6@nNmP<ELhSzVMMDeXJ*ye?z230`U%Oa?|QE7^Ty|=A_}JTn9S{09?=PM9z%r)pDJ{L^&%arM`CI9k~2nd=KWjpWjPYmzYoS)l2W&7z0wJ43%WC)T!Wp--Uip{0T{vK&=GL`91Stta0lqCfkSyD3^1pq_NP~9TFW3skh{<XZovu91D5+e}Ox}SzNlJ_23h^7yU{;6(*o3%`dDj1_fE-M;&Wc$^e4Bt*3Rh+xuX(^5oTn*CT}JK-H5n+j-H2f~*Qk)UK$wP9|996v~9}4JVlQ+PgKjuwPCpa|AD1a?xO%h;+^Kw7MQypXB)Bl7U0`X@#-KeVH5_!!Tc<QH{ROb0uAmF%??~97fF%Hz-{Nl!r(BE_V}x)#zD82XGOQ&KNhDsRP$^ng5xK1SkP<d9s}cnJM$hq!``54^3EWt|@efm<GLM{lM$dv8NS|86zCiAztDWae{0X&Rz^iyYqUso-YlEa@WX*%Qtr#8kKS|bnPOxo{Mk}QAV`Mc2DniniUpj?8V_3TAfxTHjum^`epcV4^pGCp)?G*z$YAr8ueFJ50iwYA*=yVz#nSaOt8b4*vLUO;LY%TrV0inYHT3M%<)J{yE`D!uTLttqbMA6iA=s76!{PC#2Z=iL0&&dCDycOk0VfYglNFxlg9}OnAjKP*igumq-rFfi6j9ShcjT+TwpNY3ZUg^4~3dzu*D}ak6^v=2^Taf=2#jp5o{1E3K|sk%PR`ciL^jlqu;>RIisGYaRI0rjkIWVUpEPc&xPq^#ehy+@&*k!2I@jU(|&8ENlQ4?FI>AY;gI-+F>vHJjR#=G=DeBf1KkP~s=Nx^dr3x;dvMXVYA12EJwRd?J}}~1cq8PD&;|rcB4l6BTY#JrR0EF89_3Yi-cKG|_cC;l+?d+8k`wWTMVRzvU4I(D@wY|;^!LpK1jw|=@p+8uTB;`xK?{uDJ~<Y0lbr?TvyOqG3Rl9ytAx?|OOP{zr?x`|j5P%Du}6X3Td@D!0B`rt7>cl5W=u;8cPr#3peUt*pYI>$)`SR*oyokN_{5TR<im<MRx~?TiMz?wRA#t)?MS0_de=^u6C!%z*v5V08ed6va3VI4IuRO+(C40!gw_$ut*q3ZhGT-&H)k+9jnlRQS;ggY0#m?ce7azoYD76et;Yoj9A@PB7}lKzF+^F_29e&pV~MuIB%4n!DKtRYX@S{5kT=Oe9_y$;uIt!`LbLi+u*9(Ic_PUBnr?mb2<EEbV*NWt?-|$ViBTm@7P6=>R$$Th<@9Zu>jODXVxnL5g2RRahcADJT$F!6wgBAy(ND6@iSSgRHyq>o>95PMr_`pf_RRaE^6xP?M`A|S!Izdv?|C)7qGjT?^bjG$Iw;UvWMoy+E|Yqxjv;lI$<0qglN;6yCfP4qV4Ca5+QZ5NM*~?(kdvUp;F!<Cl8?YR6;u-THBk2nq@XGcBjCw-*MzHa%Re@Y22%#7^ii&A+8w^oR3Tv^vec%07Y`N9@eTE=%L>ImVUGpc*b~!Z$V1(?qiP2OT2v*^xj`cxuZtbb@}*wsitYutvvoNY5mg3Pm+dM%Pa-Y$Pl&H#r0g1Y^s#PXat!JFxWH#uG+4=ZXxIsv=lRg>QwbrrIBC8|$8zb+hm%l2WJoaz*UiH_u?`H>bq}|11@5}zh-T<q4N()hT?FLSl@@+AmhqyZo47jj^@IiUfp^c4WKaH(g1tkp-wiId<v!_mL+^EZ6FlkS;G)L6;P~z14VEBO;zEeZt}~{5+@HZlmW#*q4e`u@>r<-Jy4sBl+;j}M<fYL~EaLt(4jJ5#-^09MLM1|oPDwV+&!q~`sWtomzGLCDv(4(`(SzqHAlG)6fKVOyK%LuGAEO6mjU_qMLKv*9lnfXqsDAqh<n-Ugp2+|YmQLHt$~iTnSONO|3=aygnONdoXaZkjSRILv7^sbv?P!(Gwk@yPU)3;Uu?btA#0sYNVjkZGoXY_KH;aOS#+QMPFKm4OZ1*)cxoQS_7GGr4e{TdTW7rfDivvP8q$D^epgZs{SHDALr@+5_A6Xyd{WT_%;9-n;KafT5j_v=tzH^3v7zF_kBqt~OeBa`-t-1bT<eX<qUh5kIjD4@*DZ~^G!C8f}kVX_tLlpsIauSKQ=2%N>>QgQkqN|z$#{cJ4%VJIOtV%R-OAm{)ZY!$m8jM(`zf!-dhov-GlGYR)M07+zQPQWY0s%kj_<6&PX3glXaiZ)jC1Em!Gt{*!3%=BobvDw!I4iCk&<71+x&9{M7TUE?MTD=+S_d3Prj2%AS0;AFBT)V_7sczo^dnu$)KU|%yT)s^K52(mV4Os9PE0i%S!`D?f8knY-uZ<J?kFcEI3pxR!Eo2VDP+nGmID{M3!n#0APCJVF2g?ca<4W80kM}Zki8T}7L6^lOU$^nMpJ6$o1<2Bg$8ZqcW6>DUArK@VXs$(eKnPW>m8s2Y4VsF1?BF(h4Z*euF7$};>HWh5Xn-2bCx%5e_0J_VYzwtl^rh;h7HS8<0xx~n<%Xi2HprdgA9+1@<|}~16+*qviRJEi%-o|9F3WRTOLRTyiVZ)23&P$WJ98ko{$V3MoCL)nW)jd9b9g6d6`vJMC=BS1(}D<zRtK3+0aXnx>JMD=5Ww_8m#2thCO*>`|>c)$$o4h5G;YVQnSkU*>V{8YYKoq4W;H_>X=U-Fz~72k`N2tr>XdaB%7WY3G!4wsz<cVzhMixM?bJy!g~{i`GNTH$$MTU4-~KQvkQL*repkIJ-R|hXiqQohFrXkQIt2ALW#6CW3nCm=J{v3CnEt1>xt)yzC99Xed#ybgbk^P_yn;<=yQMbj2wrZQAm5Zl5*1<NkR)nl6f+7^YS*={{y)%u~G$lHzM&9B%YX|3cf#dUoCp*dv$|iFvgyMqqC=0KX4MZ9|BAqVM3p}e|D@!yk!z&BvYdE1{r2w?;JEFU)-NRne(>UY~AcAEkqD^(WeP*mZ$Egmwk1)j_cLrFA~Vw{f@j3o@_pc0nusfBW3vYgrAF#Ud2KwBaPTSFbd$~@}ROhtuuUpCC0~Ay_B;caKoYn$$CDe24J%s@sZH~){>x%FUgWBsZW@u8O&NExt~@rkqgO35s)$Z+-=F+oG`auu2CdJHpSbL+(xd4Qbyh$>Dm*dt%TRfemBe|g$ZRA3FkFUnUw%3CAqIC3ar>(d8z6(44et=jn~eDgu=!1l<IGfglPote#l8EyUdC*&+KC-N9{C$+t`R@bBUY?8ok->s2SWjw%f4;W^X@m_l2pJ?+}4KYU`rFk9fSbP?y9Ta>Nk3@I_$##N^4Q#U(~TXqfc@+{6H99$Z@hP5@Z|&})tGMO@7dfx0)+5{DCMk>$}j;kX&%iK-W(FCwu>NT%t;f!T#Xzyyg9+l2IW*aqpGb50ellmptYj@upr#N;h4iUazjuK11rAoM4<VFt(hErB`VAQm%FyKU#rAxDU=BRcHpjvICky`#GS1-s4!!)A{yFZEo^-!64^Yqr4d&Me$}Nv`37umd^jOIg1P*2#fnPqOT{PYjyRq0YDOoJLnbm>)t!3<ON32`#)gNeg-z*6D;)KQ<fmK0fBt*@aNsrV|P6O%2fWB+I&ZZs||cpa;c!BqAat8kO)S3|4G~o}}q1$4v;DF!Dyo{2lortK~Aem|;{X6$S%jkiZ;JNrQk$h*r>xN;HE+i*9lnB9c^GIv<WVJEXT<BEFC`n@L$8s;TqjM5#?vl{O8gJ`Q|39Kbk$@j(Iu0qcWB;((^arede{A%It1SRZ<tFp*I?F%%HNk>W#%6BxTZHv)+eymXs(D+2H4!%wB!$(Gygt{7D#HX(NE&>Ve6!ok?bet_}Fb#E+&R|jxL)0I-EnIRZvXNOF*b>s#wNUU5mH?ltAkJ%QWP$<5350Sb)FH?#X7>5ItCPAyK4_qhi=T7fovRaB_Eez6^T~MyT>&htWh!waNzKbo=k!MNx&-coMnNJtgtP%$4(GgNGG?!On#|X`wUnR=omfcBW5vhYKJdZKyWu^+l0^UL^BH)0L3jC{bf<;%s0Xu$*z*@{(2el#j2nT%8k%0(<Yz1Z4ibeaCRk_6eBL%+Q=5|)H!T^_%d=&-n20cdy-MR%oB|}6D<BRjOW=%@gqu1|Z@aAPElU_fWMs%C!QN_D}dR`7W$To=~SaL?QL`5<|S(%nD0xdJ0L-`dq7*5RYH-sc*2J<1#Xmx5KlD`h7;2n}Fr<5QoYaG{}&FoC-ye5fJ{~m7znBbTEi<HY)7%L8eSytkpZzGJZdH-1Bb&t1lx~aD=gY+Q|`^rw^JmsZgMMu{#GptBlw&9-dN4+P^0I_dDXetE+F7G`hD^HuAI69#6OazNY#DZTC3()Hn7K)XLLoQsKNDm!<+hj65o4F4;86C}8Pug<tiv<<Xw$(lO^a7o0REn6h|B@ZVg*Tf1(=_^d#92sLJf+lGl)Eg|n4;(c^~4rfCeX*!<)iKlZ_Ydq4KzzJ+s*H~S(EBhiF)ML`c72V&LMQ{-c6;0L2Sf0^|w?i$EPrQB=gWI_IM7CbHm-=9Fd6?R4E+zq0+lvWk)`yr<mza(Z{)`THhSKFJND{iU8m_3yW_R+7Tkp1|1GoW!Q#DylJiEtATPy2EvppYHR@~`q$qa>z|MU+C2lDHN&(daP=DZ#ih70yxU8X5=mY4aN3b06iK8PmL}i42b-WCwgD+YxuS#2ov4z;LYwMQv?GWtbMn0E%W>u{u9B%3=wqTuM4_XJy@oGPA@zwj1da)WI5VIC&(}$AWCqB5B4$Z-b@))$<oE-e?1<-uZQG8Z2REJdN4>~eu&IVn2POmtjK+wV;MjhORwf)nP@%^Z^wpA|=juI9I(O{+E{<0zM#y89mFQw)LGo+3oi*76Wk+ig&CyqPNmIT~C-4$0ehB{9&80Ik?urqUoT?eX`%o7n9w^U7a9SoeKMeaL+~Ku1#?|`i&L93aWXeAKKZ8*(rK&acexCew8i*m{*KU3tKp_yX#Q2O<Qm=&|)~@rv{CIH!%Qj<t=|sRtd8aI+1nSlKti~Eu?l3bb(JLgj-a3GupdXaWE))Q{dAY%QjNu<m2-D4xEVuvYoO$HNTyfnyq%mROV7~bmDONUFRIQrIL(s*E@G6l^O$6`!==EpW>@%el^VU#Nr17s0O&SZ)b9RO2lTr{XSqrYn=)DccZYM^C*up9j)L-$0lK+cat~`rOaCg?<z{a}*3<`FSfb}zu4&OiP5=+!rsaf+9d|Tt1g|e|)qJ)j(zpc`|_wHa<^?a_QkLs_u1?J(QHdj&2PqePL_G}2lCqIO12`Rc^RCD?3+f~y|vm}b=`X<AA+u_skt-i)u_mW>ZDsN5Cw)~U+SCf5CXz?jd!>K-{32gj90QQKFTX7xIJeXN9Zb27VP%`hl2UsVI#|xu&odU@W&6SMoS`uuSIE>LZF;zJPOPo&?qw9~EWy#UpJ&p!@)JNNf!>Nomeelddl=k_Ux?Se)9TqqOlT2a*L5@b5{P_*$2V?U*-LMPNSW_5I7d(2Cpfgs9>$!mzF{_bctL?{5$bw6v1{va$T=kM0cS@RR?$w3lYNR>LwJ@11o3yg?qn;R3Q7MdKb6TM;wg*t)=*4RmxuN)v4P=m^F5u7p&0$#U^{&gae0Tq8n833U0WL8`Zikbc6_(4Tu&&@vRItaf1nT(;-@R>w2b{1&1qX4Wsa&3`Jh=Y6B{Nr-a{z}vv{Q?P7e>MDpC7;!22ppzT4QrU4mwfA{@H_MkK+b$NuN!QgD4}Nz}OhXJY7OeIHC>$i%M3x(zX29e-&cm<%0H}h)YhE9Ae5fZdqJewK4C?5BM}zatC10A=XyD7(P;%%d9ei{Z)L#cO=Cu97Ni#*PzuRv<t5|{A*A#ZO``YqtI&>x+liSBjCYSB_&$_L<zd-JerbZ1^wxLC42_LjUI&-`Z`Jk_*eg1t&|qK6qF(@u((`IN~eZP>b4+K%bakvNYv!)5}~3xV43gnMgF3e4jw4<?ResER%iJ=dbm$i8K&~biz|(rltZRKq{*79Pk_D;Nl{@E^C9Wbt%d)<c#_PCnZ)&R;76isK;N>a&br*HU4$_=*hhwvPA=Qq@h=w?t*L~-b+D4usqTllVx)y_Ysh=fst@L3K0hI;Mg9}%?(u-EqB$O(?gD3j;t02_GCAbr6XE3D*B93PVH9%bieu!{?63)JEd6>>CFaSj9}m{ZKMZs)Rh4oZoU3_WXYjwupZ!sqF1Vc5xSQAcm1vXFd88OMODwDQN2!Xl37-F<;*wo5h660>DsW5;l{E*zo(l1{aM0Qr4ABBY8%g0S+DX*vV_%XwWr3le7L$U&b%iY@3~3TuByWjB41~A-oYPp`z!u<#?w`nAWsD1Kd`~ueDhBkJNGEzMVZc&5gfA7vj30guw@mi*!Z@B-W+Gh7TXo2QmV%WAlL6iZ9W_!bR|}HN=hr!E`Z2%*7Wm0<?yv3INhpODk8VL{t+~d*iY`jJmVkDJvxpF3*6i#Qz#F6qeFoR7)6vKh3f?T_+e*o7t<d=q6*jg}F@WCy`Iw;xRNa6(Jjnwdah>zrH^QfC%%02288et^kXHl#M8ts!4vwppRuvMs{Pm%T=ic?_<_L)uU>{VGO4Wh2c3S7Dt|-nSCj<uRB_P`xWUzQZY-CP2cvMVOu6QDpzS5sFCMQU>tv3BrC4oqHdVI(WMWvIZaSZd?bkJ$D;RRf%1-Iu2G{NC}U~XqIq5u~l4Pl_ERmms*vQZxe_QG6IgytDUmwMJ9ky(e%Y$MIHE(1!~Dt=REy9W4V)Y1r?t&1sn4!GcU_F&G+nXyT>LBFb|Yw?=OPf?6c$n1k7Dvc}q2)OXj$qN86!33W_RjcqNH%?zhy{bU}t9%K<rC;ZZdq5FLJVqUSkqp}GLnv`_hH&RfhfEnt07i;N*KSF8%`nz6_{BcAwD==I@GL0D?R4Z0)P9Km9h@L>(Ms5TNj|)@(8X#nk9iV%vcqK^(8Y+Y28u`-Eqz_p$kG1l2>B2;DU!oAD-UeXKDD}XYZb$BLgl2ET*_#l?jCn%$ixxQ&H>;&v7;@*JQi5Ks6!EB<627tfV%`5RFGoaXHyse69nqt1!v@?K86SB15n5}CqmjOaru~wlz1%otV8je@R9k2DKsIrongU@I65XZxSMjn`#5TyBz11&E0b2K(P~tp06VZz2Nva=Z$yXZIIS4tp8?Btd}2d&jiQn(A*@a>N?_@g%%gq<<*=<o){`+~g_G~gR(HeSIj+vL3e1_g#4~2N_@vP#n!SW?jn+`8*|0RPSSCmi;kRDE5xhgXD7tKT6*`lsOF`O{#c*R)r;QOE$+;!)$6TljU3yY2sZqFHhWYGVhaA^Q8s3wmE6b@gbhJ<#wq&%2Z+W`90a?Z%I^iN#pZ9l`oCE!$RwrcL5%FjozTL(_f4pi0nXekZNcGu)w*^Xc0go+zu!Ss*vyj=7qj(;(TQyN^aaw+JVVIn5KY#-r=VG||A=K`8>j)U!%~#bBGN@!;>HvpCprbuM<J2ehzUkR2i5LoPGI}X^zA`~<((fK#?DmmU99g7^&#U19J3rq~BrNOr*~$4}B=!|J0R06Zu{3E6g8TuX($GUX(5u@0&n*Z*AYMaXqoGjt(f23gEzIH@H1&%P#VTPJ03*oudsTj3Rq6pxk7G%^lc}C$$x5#UN{`!*{q>dv+J8KFZO);#H$TzhR_oM}y^~ppIa|d2y;0K-OyF;At~YZLVMl<}qJWA7g2F>x5vz$seduUi{^?W6;4c_$Tko9SqI0lR{JAd{x6J86B7Apa3V;32a!l9qm4LabJ#Yr6%}?N{YIhPmqGtF1$Wh`#+{>H9QHO3zsgY!%R8L}FYAIKg*2T{h8Tzr-e2Cm^@Q{V$he*;U-T*A97q1#I(l;=A?uK+%82)90O&ST=M5z+R%(a2^8&UIhZZzYY|45Vv87&S=tJpD(MT<b;^nI*K@8%dGZm@O|jEV?{64=(6G2hUREEwIm$;$H`%kcdmy&~gY4Sp2hpk1XV-<mczW6e20?*c|ozK5>(!j8(|(hdX{a1z?$#t>W3iLM?Fg_Szt!moJ$v(;S_A<wzz^bY{AXd|?Zi%e6S_J=?!=0d51$@{p_C$9f;++SH<K(aqbe<P)r*62+}_OfY)a-p6FQ&eS!KhaM&TIjX9fFqtpgSAvI2?W4=238{Jbak`sL;kivxg-cQ3j=3?7D@eWM~L<HY8oYW!QadE3bCC=f$HjZ@w`Gi(g3Kbf44|Iq8svEvN>`r2e|k<;=8BU8wiToNbf7tJ&Hk}=lerXrZg78?ks@NZ8)`^G9Qaf_0#XX*vJ2Fr)n32%49RTB>?1ltprE#-$40cC_6_!QQ1dgsZnE|(-*KAE-%hv^s*S3jk~BS0m8;)2+q^Gc87aKq7N{ImJ;^jG;9MD*&|GB2A^bI?vNs%NaXmxDU!cY*ZO4$hUlQyG^0s6L|;nN=<3VVGsVtceddBwQh@lNdIVT#N<Fnj4oQpM7CY-3G_<c6YER{S^6=M|(~D)E@Etz`=l;X*<+-OO#i?P5wHle)lF?3lab84vsEd<}Uh;tq{ds)P5LS3PXP$)ynv{bJ9-!m2(+~~=fJVg+;Nx9#BXNMAM><_?Ub0qC!D17+_z+V1qq%btk^E=0b1Ba^F)6sp6W?Sj20I_#(M?n<LO)_vl1HYWs{R7$%}q<%vw}<&IO5SnVO@g-{5v{_f6RFc<YsnV0r#EQIAx&a)+%gZJ9I_bk{l7=+Y56ngLg0E1Lw+wrXQnVEIp@=fMpKThY#R|#cYL&B4nkk*+Th#!x)@(?h(Q3%%aC2KLezwdQ0eh4L~Mz3KfN%&}qx=NsXIR^f;|tE~=_9Ng9BwBBlr<<APnQu$1?Na;3O462}vV8Nk;nPm}66AJO@$BUIRK!SW(cK*W^z=V45F^yoGd-Fr_`WCk%mknfRMI<tB^$)kY_$?Ih)!0wzZPMt=^FggD5iy&S4?&sHyl3Ntg?~v9>WVeT|?ra|0UbSZISZ-YG-k|97xmQ_6K29{3s|a+OWs;PdxW!4URptTbZf_wLI)8x?A38zhi4!rZO0NL%d1rc?+ayd^DkvD}Xq<4RXHrknndgqfo?<<*WK={{2mAr_{^}&gbuW3+S2f04Jf1|pS_ai_>z!bNcvp2h52CN_ESdDcv$^dB%S|sJV%279qq4UJUuGVYl}^KL$!E&Xv447<P8{WdkqKs}Ir6vO10hq4Bv0=zbx`OtPrWU|qJ4B&_u`4tNow4yIXv{_5-|CQY}h!GT(;0RGF?jqhzEiM<}2FPo<MgvgLSm{|045arQ9|9`tnM;=dQ1~4ZBw(3}_D~Ak`Xdj<Nnl>vTWaV54j|chwK6wxjOX;s&yau>3e@zUi-;)|dx5EN4nQf{Aw?BTM)XAtKZJs-aW7w6&-r8T=}|&dU7bG98~LHhS2RGC9Eo*OPe|`jH4)cEniPM>@;wTx5{5K9LI7Ptx)$7xnX$&_O7?Qawka=~x+*u<VN8Ol%FoGdOC}B4)y-oh*|cxx#)Fn=Z0oID~hW5BcQ1r`8qtyeys7i$I4uPKg8REzIkBsDX%W>om$C{!msk)#<_g>AEaRlCJBe#8D}N4>AO&BicYW3H|e}Icrr8Or}(7aw}V1;beBm`|$E!jmB8$YLo=XftOH<RE5sr<Jc}MKtLLwQy02s!UV|{&-1AO?tPmn4AwDY0b6<3ukD>Lf>lR0cEv)DVlP&Qq>6lejy4ofoNZ%U7jlnWB5b!VdtMB3Vj*XS3ku7Js9UOy!sFn)L%S7jOi<<`Z-p?Rk0;0rDpC~U%W!k39)2reT{mBQjF(t>k>RO}QaW{<Z0n&VEYTQ+$hpJR7QQi7<8lCo7<Ux}s7irS)JGG&J^yJ@9(5R`ei=GFQ69a%wyW$=k!yNf=|ySDkm0;BwBd(jfER>|g87+<zFznqUm81|Wt66I8%Z~R=rZwuK~z1*wJoy&0}A#qq0QCp_XHdSjei@@E1i?0%Gx3Ji=pniV1!#jUPCj?SCr)s{fZB-svr$8U8TM+rr}Wm%Bo%zPGX4&SD^105G(SR*aGs3;e)D6b|hA9sZb|YkpzZpa7Dh$_Cw<(On&vwt)~bfC-}dis21l?0|0I54!$e9*-dhH-HaVf;?js{Te(w#9HYd}Ilzua#y8F<W@>m^Zg`@UumKA{1_Hr>_$KrKi^VP$Q2Ms8E8n-g4+_-~&|yKHUG!yq`sV|{p7iwDH1>I+qCqWqYILd8XtnHgdPU;w^9J@!u>@EGg$ds_md)zJ1H3C<vi=_O^AGj6NP{dabY+GR9*~&8#mo2may`6&kti;$s|r|7^(pa2?heV?4!lBgM#O`~Nxe6Td+!@11X={+GE;MksdE^w(^5`FTFyk4y%rZIyIC!pWvIR=wQHKpii;A)L<Y1yL}VtKbDQTCbyuMZ!(>z);(<X(DlGmZjXTBEze)Wv(N9Rqj`_WMYoTQm6s=g_RaQ}kQ*fPlvp_|&RbRu@B0VgJ6}q^ZFyjBouw#@nEx~K8RdcCgDPxpARFA}9qPP%O7OXXUG2{w^!N2mpO5R%$uGqzt@P<X6w#^4YDPv^)M8i2KPEJAv{=&3eYirWY0?_E@IrvN|qb(FCvqeeI+>)~&lOk`126P@#UvG&QxSY-i$9`c_R;mQ4s2pKL15Nl#1>iC=T9a@(R$UcDizql5G@69|Ua5;|^0Al5yvrnpH-bYI#$GXiSaT<HScyd~sg)lv3tc4^C+h>LSzJ>dcEkdo_!{G=6$Uq*3#{97%`~~{W@~;|Jx^Jt3kQY+X{>)r7Xk>l>9TNu8Qf1Bf!LbQpgt5Li`CQKq2kP=sbx-edPArqfSj50G`xa&XV%}QJ0k@PDvK<l)CK1lq~*#Ug_XBs4UetmlX^Ny(4yQ4k1{}^%768k>Z#$@8GBtmPcRg549sFRE-HJj-0;=VG=k6#&6U?B$CQ|h?mag{mHY`IV$__B>ZiNSKXqiG(v`~TWU|cKRs~j)D-_+thrkqOE6k?}HS;-tgj*8nyzEs48EcZv6?Io!+xMm4lCpR)jDrjCuGt6L7~W7qQ`fo#MbO<=;rdLqYODoC!#tQYJrFhhX<e6WA+~iJtLF#LBu34zP4fT|d?|sJu*Hd^c^A94p9R=rmMj!^K&XS+EQPe`2|Xy$*on?a0tRm05%ofdF(dtAEhq;Wp7c>ca?edzt=+r&OfwC)KbocZ`JW?y?e%6e{55SnYm@H|Aw7nS<91o<>do%H-~IA0Oy^u;$%8xOJ0tdez=)hmA*rd5Xf!4Qx!Nqg1l>bruN1z%DXg=0wl>3!L9O3{oW=;S9Cii7<Ygch38p;y$l-8cqX?gyU~Ju|3$s-TgwVT6g&Qfu#<~FaF$(TKBjikk(*#vV$qdY40P>6~BY;l_JnOAgn$t5APj8z3_<kq)V{%+VTgoI!rB8q)(~7|!j?k*x2r`k)M>PkR683DD&mojicZ|{D^Es!~1eav5^trM5vDj^BpS{mxd{Mx%mQpno3k9?d<NaHx)wU2{elUWqLQRj7Jn959;XRsmI>!ZNo?QH^%$6^<E~X@qihcWE1iz-0gIi3<)=?Xonlh+8E32pJvxd{Tut9qZQ^o&(un&ZYyz`xHI%kApiHY+_1ENT)n7|5Wnf7WMxoBA{A;0|Y>q??Fc{~oaa8qA<)>AsM9U#TaDTh3pAku?HEp_#SSX&7s*I7m@jrH0)PhHMz?T47*=%AQPIprM4G$}TG&>vzeGS2Osc@{%B57Igi(lZoFQ5r$q%#bB|9m>KU<Jju5vrwNhwjfF^_M3`c2X&*-T-gj8uoit_pN87R{J#)bwU=C*+XHx4Rqd3Sov>XfC{PJ=<#QWTu8V6#HNvfhvR;+{Pv7miTWtxQ6dr%Y)H%CNWl*>;0(&++6jf`o=$bQUoA2mBIBE@}RrI3O7yF9M6UEJd3NFw-Hi`!*8S18*7sD@DH<lt{juHclU(A{ih;C+$&jL#;?Ibv!S)Ddbo~@iDy_a=!wjdM>4WYs<LY<5IS&uVJWt}y<FZWkcC8B9aQ5{*GfMY1jN!FiKIb}%m>gwt!TP9eKx0|A0kTGoG`(SO@%cU|S@hfx@iHQi6iiSNGK6oMg-{l0*{o=x^yOXN=Gzw+6qKIaF;f?6l(n?PQ@uoS(rYw(Xr9hVq@9E(?kJv)XtgvwDUC^QrO~NQ~tDz+rv;I3+ODs*>3pD^J?J*r`B@_HRCx3C-TFQqA%LniG?-9ok|Gy9{6%@lK>~8|mf^ZcoH8Pqt*Z}^3__>D@#Bs_$0vzN={xCB35Fz6P&^56Dj88C&m|zc6ZBgvv#8J~#2FDl&6`L}Nke1kJ{;RfIbv>jbgd1t4v$<j6<^Pxg$P$#dnAyIhy;@gfG5UU9Q1|~t<9rnve=J$$Cv@MlwEynMQpY*upqQ4^fISNw!0=o~;%?xfZ`LL7pNUTAG($A;CESCHjlH3p4rWW9+~<@##*=0}j%CR*ZU9_xB5oE8ryZ`XRTbI6Q-xV)l1`PP>)^JR7ura4>qmMD+!cb&8?Y9XDuNndBYZ6I7f~g<x!+N#Bte(u+qJQVhCl;wdPT)=h(qsIr(Z!C$LyAb`z@1(ZLO@CVA%OixnMGdMPt8V#ys{WbbfL(IXh9V8ij+m3*fta!plu~P%46jGuHyvOev!~MkLEOr4VM6ViIk%S3I7<4DiB66}Tdpyoib^Bk@In1a^7|sqj{-vqX*Rc8V*EI*x(Q&r9ANhDnKx!C~5uH9W7$2#XrJ(Jq8hotjuP1qyp=dQH6AUib^nybSo;#LOZyJvyY*H?>+Oy$eP)55c07{1b9676LXZ>o0rBf)gvcCToyzB|f7Fq3hxf3b8aOB>wwNM;!)yrlDhqU(9R+<0<(;&iABsSr`bX7-vq358C`*m};ym`)GU&%D1spN^WgiCi1C(Fb%wF0uVa2r@O~*dn)0NB4T)OE_zqet5&M#$=nj{KnM1MqmY$va)s#Sh<GzDUdLjUi5!b%pW(m)$0S$);b^;Mec`Yco77f!w(T#tP!vTRH*T?@Am~QS<(^9~_eMMDw^koLC>#-tSP;+;C2I}438H$T4L4|#iuG_@DGau`r_=k~rrBg#K*>>opK=eY;Tv_Hc%T%Mpym&}R1zbvV~e$|%u!ttG(NBNwsvOr{SgkPcaS668B;1FFPXu>eHwDuOX{Ti!bA&Q_o>&8!W61(OOjPIvhN<)Vk(H1@9dQ0LrtfJMqp2Vd={4lNeAj)d?ZKOg4+D+I)wY42FUCphORKeLW`%j5H(DlJLHBaE3|C#A7|KtEDH3};%`eg?HDRnSzrx7Tf1bX+c8jw1*@5jYj*ttl^TfG4}5gVP%jww&x0@O^u}HFYC#4YX`N}h=mmTFAZubUA_m25hE0cMRyNox0iakhp#By=H(_m(O&a9eq5pY8il8`X8gAu-;^Yv~Nq}Ag2JA~aYBe?HSz^9?Ut_Fo(g&b4$Vk}*0r@(ed{PzZLWQ4<so!ulOxB%=D)DPlJ+CRKx7X4WwqgdhGehPjA~XdI@5-P-Rw<O|YT6Jm?(3PPfGHJVYU|`e7~r`sRi1jOOLP<WX&&P?>$YzSH1H0L;hE87uske!PmOv$B=zX3!G{c$*$&fwB-$YQdUQ>>q4+v(^-<AOg)2*35vP2Yg8rVquPslRJB(l);cEhI0<76#1}5|uTHG}iobgWu*8=Z9F{W~zQr^xjuZFtesGY~hYvR}<jT0W-l~E&QDpnY-eqLnL)+d7M?-rRfRU+o{iL(=~FLtpT&Sn{W?E-E!D#D`UbRmfW*Edtk4C}I!;yuTO4u~QS{C##R`p_0A=)(shW8qQopMeXRSofq%0@}j)O%VXF1-ek&pun(^uewQ_4OH&fa`xmGlQ#|zzaxs%93S`K_yx+)IHC+p!XB~$lcjws<p^So%x-aWm9!+juUp#43rq+STSuBnR&Ps|ge4~Wh{LtPlRRCfR);QmbVTW!I|#%TrEOah%vv`bXHoLr$U>j^1y~Hkioy&gI#MgS^H(=?IDjMJ0+}~kI#SC2OXjRI+#=cx4$;$KAP4G%qsW0Vr|w3Fns7N0ipH8$oz^^2`1!&{_P+?pEJs?R)UZL9dR#kJId1pNR{*s^y>^YK@>g)LNvqT|UK0Ls{ugH!Kiy$Yma<!1JlstK!uQAo=U=p9i_M)cB<vyJl=NOCy5^{FhstCaeFr7ew|2g;%(so?qgJ0)lC8<-S{4)&P%OSb3WWPQyx--^%rr;}Cx;1Q03&y}93E#WYUAEq+XNfQ%EwQ+AkKDdg|=B-#=ctABAUZ6wKqHHL=;aTzJeF(HhmN8VZq*kQ(LtkZCd0MW0PsSLtV)X=^99NXx)W^9n@3kaa74#=@v^X*nP}Jj6|*ZvZX?(wIZCA6xlb^b1kE7Q!?9|mE%ecI$EYmY4b`d)X#0yC%rl0&CnN1L}f8D?p#*J(1&XMbtn$*X>I-f5WO%R7VR~$t%%ZGKb_S!(>RHmP-XkC+z}wf1)L;wCxRebhoQo9v*Lg8{RTeXJ-VStn~|C_4WD3AM$v&Y09PGL#R|MkA8bNv_|3y)-fY}&&h~B)##!6i=57ua)_45*HdYdjg+V9BL0zVejPm$*TCn>}Gjq@st#;_0nM0U$VTRZ#UeQse|FaNSwZT@8CER8k=rYfvE?NGpZwxjtx9bl-^D*Y0H87!vthI-tQik1mjaC7Ts^@;Y;vt#IG=CL`cU^lkwc07FZX$nl`QsjUAFp;zHct$zYv2(gwJ;dsx`51DzNA)eoSwwPi(0F-@?Be?rgcZLQ&>Eq2stWT$h(X)57~)r9nMymXdIkovflvX?xn3ibd1n*srrC%7F0r>^{THdNu}`s(fcwrz&}6(pJmpdR)MDGYa}@;r>~<J*dO9q*4Gop&#Jvna7~#R|GxU;`;2as<nG7uU_sb;X@MoZ_ane9$}ls+zJ{QIn<#mqac1AK)dJtwnKx7N5cHlK00L_b!>K2TPZFL;c#Y{SEiYSaJbiR#-BzgzWJ0Q_GfLOo5S)Q>BCVF<LXnolcc6XB4?%^1K~;on7DX<}829*x(DoA2AYXz=XSRItcjD`T+_Z+CFkq&60CBODRYeo(y)=)lRxSU)9`@r$OzEIp4IPGzkN~dnvm#RJ*QMR+c;CcNjHuJ0(%sf3Cr~~eYapB*hbLO7sLyj2K@*#Xd1{{qB+cgEge6mkb+Q@wx4f$>YeQTyACyMOtkDR7K1g%JaCSi0XuC!sX`NyqS4@wdNh$TtU6A*Te0XB37NpdOkj+118}^0T6%5vSOU6rqbn3u~+@xW$?~HP%@(q=FJjFHx|Mj(W`xDZ7fUjXGN?QYzYlxzgN~epa%p=-J)xJP)&fe1zG*hW15m)2Hx3Aj-+dr!Gd@l=z(<p%wJO&+P0QR0w9AHn{p(KBxP^*8y3+TY_B6pI=-mKlfJphaj3`zh)06_pN7uU(9sjP^<T(rkjpGU~o2m&FLn18phbB}u5w^D<Vm#0w8xdJ;nDa6p9qjOAJTHYnz>wnHWP!feEWiFV4AqAR-0B9l)Kr2$iXDw#r2U6&HT<7AWrFulA*s>QcuU^KL&)(a+OM6#jrR-2W-BX<|D>wJiu=(+I*4V9QN7vq#_Ud&iH{>}6iRsE73)xa{G3OWGpRN%RRr)$@md>hSv#DP1)a*17_j;4%@03CY*~QsyYOHIi=by?JE;8TuiI|IL$NMcxBn_b=c~~5eBN#9=p#x1IC}4?_7L!KverbxLCJHoez<>$|#R1`1qJzn&lu}Bm%)b}k+OA~Q`&B!ljUaugmdc3i@b!DkrpU<u?E-{}tn(WyC8cEyQ=te@NQfv821es7g;5*>?E_Era{p-ng3cR!!_qT&R9!4tzc)?blLRU4i`TH!k(Pj>oAwfmT4lSvdG`#{SZW4IgP{w1z3wF%gOZIeYRKmy*IOj&Acxf;(g@rZLNK#UrMD1htoaa8BVUF45sKMz%X0(7jRyJHq7tg7N4cFI*R2zCj*Z+pZTYR|Ti4tSlO8|jFn1C9B{Sgiv|=V$r&}mxyzKF$2MV^OQ(Z`0YhMhnm}13w{&;M)_gXw8j|?+<5ztouGRaGdKxrSAFi02dh-2b(K;*Ffs(5RiVzCRm6C?&i(VqTLEkm56TYRbEdnb)wVF=!0F_)g37`=HocFy$6u@H7LW!+VNxI7(5#LZiZ6x=*ZZ-6qzAqOLPU(iO%y2BH0yN6;Y{#dy1$dO+vjGc$)^N5DH?2z(Q!4*$5o90IxAZ3~tqGK9zL@-%y94lqJ)#8&!iqXwF)rIu>07}Z)6p4Tx!r`L;3O*B=BWzQz{vzR+%s8p|A4&s*cl+!*Tg10TsYsu~cjiW=3cp~NzQ*wDVJ7I|<=IZS$p9z-RUcFCkrb_`z2;RbxtsQgPN(vzp#0HOc0I%}2Qw-`UM;<auymk{(Xl4z1RS0KWMmt6GcgUqKTW52i13B<z|Q0r0<rPuxoZUvfS=3^6aueLc>)w-xJL1?5@^J1RCjTuUdFgx#dUi<-{bwVHbu1>ER6Ckp!2&;6r!UJ(c@f7jL=6Q4$C#jQPr|7{w3s2V4LgEaEmdS5+}6l0kJ$|g*FH~8f@n-X-srGlMg-j5@P*_8RMkq?Utk@!jaPtI<>EsRXde#v;*%RreOpdt$&UiIMEN|W1-{uN$l-%qS^7}lyclkTH;?pnINl|w-6Wz8g5|Aw_$Zrx{Z;<CBYuSZS~H9R6jdPpU(et#7{wk^OJ$Q{yBRVm~tsKT;^mT+@4UP*8%x_I0Ls%4f3oLqB+d6ix`Hn86uqOQq(^lY2?R5h(O>act$%)KOUb6)k^rKWUGz0)rY0mf7_dU5du77sNz4y9Y>JU9GSrf1+a)-ESedu4uNjNEoacA;!HA_wZxNf3y%fKpzGR^s6{VRJ)@)N%uJLO)biqE0na9d*ZW2I^DzuM5FyXx`0<8xW>hH)Jad2)UkNr<ag03}f>7INGlcZFjdGFSoLFjk+Z0?FlC5MDs!(WXY64%Nt1GMsU>>N><Dn2AXUouON=PW<X)$Q-%d**wT}Sh*w4ckFam;Oo2PX7&rc3>Yt<~j~prC6JO*4=TJ-P!S!`P9pctIdEZk(>*NKfH%h;TGuE|^b4hQK}R_FZp$?)$|ogKGe2B7`Vp_%>gyvG15MOoFyS(v)HT54Zu!a3GdvU_=bS_(?;PUX1T_->g!tg`E=87SN4aJGPRe;UEIi(Hy=~{p$S$iW>7@DuHO=W@O*(g#|}iEMEMEHZ=`9LO!dWkQ;!J0t6@MO`u`O)ZobpM`o=~7>d5<Yv)cuYf;HGb9xNQsBHJ1Qkoc-Z!xc;*LQeW^2Ha$CjC!D9gYEZ)3>%?dQgt?NG|lm{WlnIrtKSrwHxvN26<5(4JLnRdu{ukpif-@n>zYN>oV-Q80t|bl{rPF(iA9zGxLXRd?1<?)onn7pQZ3O6DC9RV!S6;;qwN-a^+|-7u~rt{Ak{Bzm{TV@dL}9#V_Q7eHNARaWT`xMF5Z5O!*>Fs4JU(T>nLZ9-Ia=_BGn$SHkcQ*!Ny~MQlkZqg99Cup}RtU)ANd-@-Wn^IWblumMef`u>ig-Z4asAZn_ZB7FFoOvm57#5GvCz8&B1nUaRfJLhG>-{|2v-XPVIMJUk2*VjlTaL1-xeg0v+I9akYVrTGgqjUQY+!)EV4W<1>(4L7Dm!-`%kar{PfzYL7ic0zd#Q1v~V^9bvlj!1aPkn4{C_8BHVx@ei{8DMQ_a*noN|hPcZ!Xs9-Z9eYB9TWEs^(jIqjA&;Ng;9;tw$rv`#McXKB|O~l`|v2mB2M2`2RL$jsO1<bLYZwDvl@A&QzMQYi%|wG=UPIHD?6cO<f@RcB!mZx}}29?QKGNBKUle@NXn*IMs*zA#&K1yEM>2`GvY8t#A9bzKAlK2cxMEcsWKYv5$j1N^A=N<79=>4-%q?+cD>3eZ(Xz<+WWTM2b^k6;HJ6Dh6gX>|JE&z%x|UJzJPnMO-sOYbf{j&29Ebn8Dyy49oGy^#)Lbr{9~e$ib`x!`Eoaa<T~!A)`ehlNlobQyz!k!pX=MI*tO|C$ngcn-KDSAylM$ZP>-5y-_i3K(7PodFn{7ck1hxm8$ot*`_B=z&#0Xb&!PR9il9`R%4zR&?hvPZBJ9TOe25DpOY;T7Pm_rQHy}S_wfmoYQ+3C8Z)a6+HCK?fJ>wA?d@{ICk;d)DG`kwdLNTs^@E9lb5e@*Exu+>a327A==dAN8-NxGp4?y>ST+}Hbk1Hj_rZ|VarirC*Vd=UR*F*C88GlruWVZ)FzySRl8Ju8to9~>J{fJnH-fILHO0trX5;T$p(9p@FRhUh1Y{lef<#!o$xCybDEArJ#O?(4VuI0PK93yJceZXB`oY!Ju(0TgQE!e99s0TuRYM|4M;R5aGRyU+g+uR1rgmI|yQ)<zXo7lvJaD_<WVDjC!$yf^NDJeR+zTfz#F7%XZZ*$S)hfUnuh;XG7Lp*YJ2)&3w~9n~6f{G(vB>J(%b|=0_DP$FXd2fpbgR?I+hYu+&n!I`9f)DEpcl^i=Y5Er;Br*h)%0XQ$Qn!j3xwt_?>>Wa8jUz(;b@64u>YINN78*e?yHVZx4U4<)`G=eq`Y<+-R8~(U^MOAr3~vLm+uI}O3KS05Ky~@hFa^g$5;kATMf5d{hB&NQMHtT5;#$<Qp*eF_K{zUQuAWEM)1u-!y<B{Bf+$F!Lqp?u#63nwV}?B)PrNMQi;9TFY-9a({O;XRtY)}Du;S;mdt3tB_MNC5JL=b!d6848lc9ZN}+e6LZT-AgdZMLRUk(9e2ZAhGT|G8i9a~l&U-+&guW$Atc~GydC%@+qQ6{EVHCyyh~GA$QmY8{aG#o77d;+mlr9-R^?M7WaykS*Lc&x~U!^3?X2OX;Hk1$*SZG_XbRpwzI0vmPesR0zV7{$JKDQcEEd$M_g+A5_<KJTUlsPxtaa13VQu)~};)&0RVp)ejgObz}>Aq06fi231e@Ht0z)L0TPKa=!AunC!us+G}Eb-kz`Ynv9f_@}#h{nTW)X~0*UQD18EM=v1;dW|g=6Su%XquxF(hX_cihA$2v3MYADzivzuK*+ZK_5N81Hs)>v>#w6n7Z~qV2(98J9^F1lL+b--2`kw8_1)|(p5^t-o7!bw`c|qDjE4O;JDLxBo|btLz%&CnuqWZ&lm9SCi@(1psP7*_W>=f;l;Bvl)TV1Q{{lDrSA~!-~#xxfU2r?h-ESkxc(B#YnMxT^~Rc9<Kt{#4=EWNvl-50Eci^uBngursYy3W6}IwYj^lJtr22jyX~rQrD|a~!U{+Z?PkY1n7pR`O(GyE}+fPB`J_|C&m&I;S?fJ*h-CMg_l;)E-kKPSPqd4NaLMRjAHJq$H-vD8S?v!7J&(lx5e7kWFmtAoO?FTX5xr`kx-(Ok_P{#o3Tcf+m@}ld8UD3|s%Po0TI5tY?$C}Egcs>9>s8I;ciQTrM;6&0QFXhFE`(s9YCSIojp-)+gozRmX",519992),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",12357},{"Liberty",24394},{"Story",19570},{"Motors",22093},{"Region",55882},{"Dynamics",27011},{"Geometry",145640},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88598},{"Mix",23980},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109009},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",54885},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67473},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("showroom",function() 
local V=Vector3.new local Sh,K=module("Showroom"),G.showroom local E_=module("Estate")assert(Sh and K,"module missing")local pr=H.profile[me]
local t0=os.clock()while not(workspace:FindFirstChild("NYDHall_yard")and#G.estate.halls==#R.dealers)and os.clock()-t0<60 do wait_(.5)end
t0=os.clock()local cast repeat wait_(.5)cast=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDSellerCast")until cast and#cast:GetChildren()>=3 or os.clock()-t0>40 report("SHOWROOM figures ready",cast and#cast:GetChildren())
VIEW=Vector2.new(844,390)local cash0,owned0=pr.cash,table.clone(pr.owned)player:SetAttribute("Wanted",0)
for _,w in ipairs(Sh.way(V(-36,0,-11),V(20,0,12),2.5))do assert(w.Z>=2.5)end
local shot,pics=shooter()
for hi,d in ipairs(R.dealers)do
local h=K.hall(d.id)local fr=h.base local ch=onFoot((fr*CFrame.new(0,4,-30)).Position)live_(2.5)assert(h.crew and#h.crew==3,"no sellers "..d.id)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={ch,K.hall(d.id).crew[1].part.Parent}rp.FilterType=Enum.RaycastFilterType.Exclude
local bad={}for k,q in ipairs(h.items)do if k>1 then assert(math.abs((q.at.Position-h.items[k-1].at.Position).X-(d.open and module("Yard").STEP or Sh.STEP))<.01)end
for i,home in ipairs(h.homes)do local at=home for _,w in ipairs(Sh.way(home,Sh.spot(q.at,q.half)*V(1,0,1)+V(0,home.Y,0),h.lane))do local n=math.max(1,math.floor((w-at).Magnitude/1.5))for j=1,n do local p=at:Lerp(w,j/n)
for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(p+V(0,3,0)),V(1.6,3.6,1.6),rp))do if(o.CanCollide or o.Transparency<.5)and o.Size.Y>.4 then bad[o.Name.."@"..k.."/"..i.." "..tostring(fr:PointToObjectSpace(o.Position)).." "..tostring(o.Size)]=true end end end at=w end end end
local list={}for n in pairs(bad)do list[#list+1]=n end report("SHOWROOM",d.id,"cars",#h.items,"in the way of sellers",#list,table.concat(list," | "):sub(1,500))
t0=os.clock()while os.clock()-t0<30 do live_(.5)local n=0 for k,s in pairs(G.estate.shown)do if k:sub(1,#d.id)==d.id then n+=1 end end if n>=#h.items then break end end
local n,yaws=0,{}for k,s in pairs(G.estate.shown)do if k:sub(1,#d.id)==d.id then n+=1 yaws[k]=s.m:GetPivot()end end live_(1)for k,c in pairs(yaws)do local s=G.estate.shown[k]if s then assert((s.m:GetPivot().Position-c.Position).Magnitude<.001 and s.m:GetPivot().LookVector:Dot(c.LookVector)>.99999,"a car turns")end end report("SHOWROOM",d.id,"drawn",n,"of",#h.items,"and outside; quality",G.quality)assert(n>=#h.items)
for k,s in pairs(G.estate.shown)do if k:sub(1,#d.id)==d.id and not s.out then local best=9 for _,q in ipairs(h.items)do best=math.min(best,((fr*q.at).Position-s.cf.Position).Magnitude)end if best<9 then assert(best<.4,"car beside its place "..best)end end end
local q=h.items[2]ch:PivotTo(fr*q.at*CFrame.new(3,3.4,-13))local s t0=os.clock()repeat live_(.2)s=nil for _,z in ipairs(h.crew)do if z.serve==2 and not z.moving then s=z end end until s or os.clock()-t0>14 assert(s,"nobody comes")report("SHOWROOM seller there after",string.format("%.1f s",os.clock()-t0),s.words.Text,"figure",s.rec~=nil,"to the visitor",math.floor((fr:PointToWorldSpace(s.at)-ch.HumanoidRootPart.Position).Magnitude))
assert(s.rec,"no figure")local feet=1e9 for _,p in ipairs(s.rec.parts)do if p.Name:find("Foot")then feet=math.min(feet,p.Position.Y-p.Size.Y/2)end end report("SHOWROOM feet over the floor",string.format("%.2f",feet-(fr*CFrame.new(0,d.open and module("Yard").FLOOR or .55,0)).Position.Y))
pr.cash=1000 H.economy.add(me,0,"test")live_(.3)assert(K.open(h,2,s)and K.on and street.menu)live_(1)assert(not K.open(h,1),"two cards")K.press()assert(not K.on.sure and not K.on.wait)if hi==1 then shot("phone_poor")end
pr.cash=5e6 H.economy.add(me,0,"test")live_(.3)for k=1,#h.items do live_(.4)for _=1,40 do K.frame(1/20)end
local eye=workspace.CurrentCamera.CFrame.Position local m=h.items[K.on.k]local rp2=RaycastParams.new()rp2.FilterDescendantsInstances={ch,s.part.Parent}local to=(fr*m.at*CFrame.new(0,3,-5)).Position local hit=workspace:Raycast(eye,to-eye,rp2)local own=hit and(hit.Position-(fr*m.at).Position).Magnitude<11 report("SHOWROOM view",d.id,K.on.k,m.name,"free",hit==nil or own,hit and not own and hit.Instance.Name.." at "..tostring(fr:PointToObjectSpace(hit.Position)).." eye "..tostring(fr:PointToObjectSpace(eye)).." part "..tostring(fr:PointToObjectSpace(hit.Instance.Position))or "")K.go(1)end
for _,vs in ipairs({V(844,390),V(1180,820),V(390,844)})do VIEW=Vector2.new(vs.X,vs.Y)live_(1.2)for _=1,80 do K.frame(1/20)end local cc=workspace.CurrentCamera local m=h.items[K.on.k]local half=math.tan(math.rad(cc.FieldOfView/2))local x0,x1,y0,y1=9,-9,9,-9
local function mark(p)local q_=cc.CFrame:PointToObjectSpace(p)local nx,ny=q_.X/-q_.Z/half/(vs.X/vs.Y),q_.Y/-q_.Z/half x0,x1,y0,y1=math.min(x0,nx),math.max(x1,nx),math.min(y0,ny),math.max(y1,ny)end
for _,a in ipairs({-1,1})do for _,b in ipairs({-1,1})do for _,y in ipairs({0,m.half.Y*2})do mark((fr*m.at*CFrame.new(a*m.half.X,y,b*m.half.Z)).Position)end end end local cx0,cx1=x0,x1 mark((fr*CFrame.new(s.at+V(0,0,0))).Position)mark((fr*CFrame.new(s.at+V(0,5.6,0))).Position)
local card=pg.NYDShowroom:FindFirstChild("Card",true)local edge=card.AbsoluteSize.X>0 and(card.AbsolutePosition.X+card.AbsoluteSize.X)/vs.X*2-1 or nil report("SHOWROOM frame",d.id,vs.X.."x"..vs.Y,string.format("car %.2f..%.2f with seller %.2f..%.2f high %.2f..%.2f",cx0,cx1,x0,x1,y0,y1),"card edge",edge and string.format("%.2f",edge))end VIEW=Vector2.new(844,390)live_(.4)K.frame(.1)
if hi==3 then VIEW=Vector2.new(1180,820)live_(.6)K.frame(.1)shot("land_card")VIEW=Vector2.new(390,844)live_(.6)K.frame(.1)shot("port_card")VIEW=Vector2.new(844,390)live_(.5)K.frame(.1)end
local id=Motors[h.items[K.on.k].i].id pr.owned[id]=nil local price=h.items[K.on.k].price K.press()assert(K.on.sure,"no second question")if hi==2 then live_(.3)shot("phone_sure")end K.press()t0=os.clock()repeat live_(.2)until not K.on or not K.on.wait or os.clock()-t0>6 report("SHOWROOM bought",id,pr.cash,K.on and K.on.words)assert(pr.owned[id]and pr.cash>=5e6-price and pr.cash<5e6-price+9000,"not bought")live_(.5)if hi==1 then shot("phone_sold")end
assert(h.mine(K.on.k),"the device does not know it")K.press()t0=os.clock()repeat live_(.2)until not player:GetAttribute("OnFoot")or os.clock()-t0>6 assert(not player:GetAttribute("OnFoot")and player:GetAttribute("NYDOwnDriving")==id,"does not drive out")assert(not K.on and not street.menu)live_(1)
local was=pr.cash G.estateNet:FireServer("dealer",d.id,"buy",Motors[h.items[1].i].id)live_(.6)assert(pr.cash==was,"bought from a car")onFoot((fr*CFrame.new(0,4,-200)).Position)live_(.5)G.estateNet:FireServer("dealer",d.id,"buy",Motors[h.items[1].i].id)live_(.6)assert(pr.cash==was,"bought from the street")
end
do local a,b=K.hall("auto"),K.hall("house")onFoot((a.base*CFrame.new(0,4,-20)).Position)live_(.6)local was=pr.cash G.estateNet:FireServer("dealer","auto","buy",Motors[b.items[8].i].id)live_(.6)G.estateNet:FireServer("dealer","house","buy",Motors[b.items[8].i].id)live_(.6)assert(pr.cash==was and not pr.owned[Motors[b.items[8].i].id],"another hall's car")end
do local X=R.origin local h=K.hall("skyline")local ch=onFoot(V(X+6415,4,2975))for _=1,20 do live_(.3)if#G.copter.stands==3 and h.crew and h.crew[1].rec then break end end assert(#G.copter.stands==3 and h.crew and h.crew[1].rec,"no machines or sellers")
ch:PivotTo(h.base*h.items[1].at*CFrame.new(6,3.4,-24))local s t0=os.clock()repeat live_(.2)s=nil for _,z in ipairs(h.crew)do if z.serve==1 and not z.moving then s=z end end until s or os.clock()-t0>20 assert(s,"nobody comes to the helicopter")report("SHOWROOM heli seller after",string.format("%.1f s",os.clock()-t0),s.words.Text)
assert(K.open(h,1,s))live_(1.2)shot("phone_heli")h.paint(1,5)K.redraw()live_(.3)VIEW=Vector2.new(390,844)live_(.6)K.frame(.1)shot("port_heli")VIEW=Vector2.new(844,390)K.go(1)assert(G.copter.view.id=="meridian")K.close()assert(not G.copter.view and not street.menu)end
pr.cash=cash0 pr.owned=owned0 player:SetAttribute("OnFoot",false)frames(4)_G.DUMP=table.concat(pics,"\n")report("SHOWROOM PASS")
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
