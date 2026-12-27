local PART={start=true,cars88=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bprq;?0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8sw8{f&i4{mvz;KAv0Vs;1=qd{PVos{I>MiwYMXHI>{Fh4C;<#qF&$=l7$A*y+;FlJ_%Ush3sycYs$g4)akp&teXeniqGNs5bceeG&rR~`^MRAVnAOyVxas&|sBeGXku#AiAQyr*2teIsQg2Q!$*ygbr&SP!`=dmQ$acNw}<@+L?1OOCRpnwzVicq-^QZSW>Tt%f|!Ua5#!3QW<q|Fi_!UrB8pt@iJ22cX1Sl|+1g5@dzm~f(IcnHCvI2;bQSrE}#FlSS7Qe`8k<0~s|-rIInt|eJe_Ekf}!9#}Vx@tODFe>@(xn|h-pvmk9&4z~4s2qr>R!7j4HX@D6BH4f#8QH2wq+H%eG?jx<y*fTJ9Xx0Z;6kk&oNTt+HAzM4chZrp*dP5-+AmIb_Br=SxR3d}+rjLk<bp(sv3u!v_>?f*lZ`Xnheh)6a3w$@3Q|e)kuJtP;RPggpgM(sfuUk_J{Abp@>I`HAcSqvf(R~*pnkSim4Oj_g-1!<aPsglZK{n`K|lso2pkZm+uyX!)u^KmusMY)C{%_1HH-wWH;;8!s?18sDs8BiGE7UZc6mtdAvF)FYbaD*s2!ip#stP_REdN_A3PnGNmOE@^KsYdR00r0@1P4(pdNlkGoB8c4m#HDMb~|zMmH@0bd>YIeSJB;#%M-e@96^({L~=U*?Jb+xeAE42!Y*gpi0M>NnTI|+r7X5SylUD+?Ei=l@f(5p#vG5&_5$=-*<3Nrxl<80W2uNDIf(8qC0WIxAkXB7s6_7yRRCHY-<g)oEBLYxm@Ldq2Z!_%=pJ>fzm=-fB=gVstYARi)ur#D#aCVy~S-4gK3b~y^Ur2?5Y^ml|`cz`dB<vD@o}4c}}<<*Kr=PLTHd}>&eO>%a60&7_Z5+CRBTZ7oflbA<EPHxS_q+u3f|nskzYVwUQv!nh}C=Rx^uQqB<M4zSCSMYZh%{pssaVaG=bAE~}$~7e!Il(kIkDmG~+yYX_1c*Gb2W%cC7t5+NImLYmaj;X*wj{Q@r<gVe-g#Z)r0heA?0>8P)LN2fmcAO(HhsnlufKKPhlbjpv=djyAw5Fj-8(18QSh5=;2aG}XyE*U;>U|@KYiA%L;?`mF>pBJ}WP!sc%bV3^pWcP3fq+o&wY@h|zIsifs$&s^`8SSiPQ%tu=A+~!xC416YQ>UaoMVpnF%|9_=SXY#eiTZ{T65)h0L{NejBCSOuL<&_SG=vX80R>kf04}5;lEo6CjW{7}Gjq1DnoMrB4tXdH5TIjI<F6D-*b}z8P*v`OkJ(PhnJM#xd^Q2rT9&oaGX0-7Zy$1Fre(D5Q`4q>d}TZW9aJyEt}eXE&%HBd+p@-P{jcS;JR!Ty2|>=HdqSROD{8M%ngt`uLdwo-tpEnjgbzdj1D;;NZx50-oKD1_5LVH<_Sy{VIiW0%s$6xVDypLC%_-|im~N3iIGW@V!0kV|7D~th2CNJAQC<k3@V#(mCoQM%^af}5$Am;f<2|7uJgG1%ZRu%*|Jyj6O^e*`m!7>%;ZDor|9u@r9UqcV$yz2LA{`W@54!=Q0Rsb<#NRe09S}~nAlu=rrPdB<WHcI$Mk5pusDdcoLkbY7g4&8x68d~xW^@~xb1s9ZR0@E}0xfZuL#esjQAue@HtVqoVU)HcWWstWUvwiM5)qHjNNcS*3zbHlsDk$M%Obm~HiE;6JXfNY@Hi=baN22GlhK{Pp5H{{>!lURhQkNP#0J$G{Dmwc0vT1)sa9Bv#0@qIR1(0z2<#Zn38928Nw{awJ)8K_(Wj;T9qfh>eq?;_bqZz7dgllGV393kB}@%=+RHrGF+w+8XRr62-lQHg5wuVOv;k*D6|IRds+A~8Y#>F6CIKP*^^VIYUM+E&7XSYfm3sE<4torYP0=xmgkVXw{Qnox5=-9CSz&|PE^dR)wD8GH#(wWD4FE|2{z(b|61kF6K|t17#&zEJfjfTaee@}>E;O1lXN@YO(O}p6(X-ZTGJ&Clp~<`l4wVK2(?NrGEdPHs`lV+YzuyhMZm0br=sxmKhR(V2$v(n%Y<+KwK07{#)1AzWOG(|o$Q{dc4(0bnUtBH<Wp|Q4i}3<pVC0rBLobHnBPjssI+;wJH|)1G$EF#(h_$BLGCOony6LWI=H?pdgBp#7*<nW|Q9VmLj@yv_8Jro&feM5ONMIW~xov}@uA_^c$zU|J<MSvfxqz?Poij@}VZW8V(^VulyHo9GS3aH1rTqWfd<?S{X_Lvfl7hXI$tfsTYc1LG8kDY{co&T2Eh5|%(ns6fvV$ZPpVt(aGld9mGR{@CgV42vqY5b_Vf5X$pHpHoA0f?_x}`6aCohd(88OVb#l3l(pFlz<N^Zk#Y`f}4%Tyk_n{io-&nYbu)19Fj@4BIb1`G|yZY&4PW;AnNn3|!%bg)nlm%nD7Kj<LW&Ws2l;z`USszh&5aTcn!W7o1Shv6f`d4Qgd3nZ+Q4N6s2Q4;dNDyVr}?W$VyR1P|w&YC!p7F0o1^>`M<m>ae8(Na~Yl0u}Ar&C3c4(c*wE7?`BN_+3PmOeTqn~p9<thIMt;n-HGP*m?66M<E(N_WdZ@p>CY3sHI0ZHUWbA*`D<;ot~eA0-v03R+qpID@@b3JfrVxF0bMKY8thBxD~jzzjtA;LXj%8C45vMiZZPo>}WBx>CuV>}(P{DN$5pW|6o+!Us4VSM!aMOWlx}fAnx#-|cfgl$PaOXu9ioyd7x<MY7}iEW>Nq@xmZ=Pu0>vE>wl6p%U%Asx?Yh+(zOl63s)ZmE;$-^x|-@LZWdHsS<4i*RFR|NuuoXAgy!KqJlUh&-LMHp6WFbimOsF-dZ8z@hmD-kE_km$(3z30?S0Zsh*K4jlNPlm4s-O2q_XvlvzhAvUh0i&|&hVGO{BTFX50ZO?^u^*XFV`k`m7D$acor_<mGc7V2CTg|vYqRh4vAkSq~iX2vm{Vax~V=ca78zlhK6q%Q7j3XZ18P8Bw2m8Y~J(x9UX!B(n3){!VT^6=Pv0BH~q$RHwI2S0=l_sQ;%mb8_KdhA)ihDaoGTe7Loc|NszPF9A+>65Pcq@6=<c2P!uj<aoef~u?%4UejMJSR}W2+m`9ppp2vHr)u%9h(YFw<szk3vT2ZA$<haW!mZ5%JqeOy{jf$IUAE|!VzK{DhbDNMo6U(r!{n3$vAG)I;(&jheN7JZUZTc71x$6uww<%tE267IwvYvR76<BaY!iU^v11`-gSx_y&cujiDr>nTgTyWE|KOd>hD+Dh^p%J-Z$@PX&ZG^RfN?m8qL_kMCjA09jDPw7Rah4N?arHB!iu8#AHA16c?BMC4YP}#u;P#d>uEoWcnU1rO-_ow>1UZoh$Qqbs8G2#3`i~rB8SE_Px#ixp0s10w2aTye^>(!Rn9EIX~xS(LxXiIydRh_UL#v$CfywbBXLorQ-^8b8i+e7mw*kH8QS@{GKgGjdTnzGMMSGDa@Mb!3lX*Aq(C8_b;0FiTU0pzx|mXg_@?($r&>*^R?ZAiTawh>RC;6ozu`C&aU`uOIpF$&o8_AbP!f^9dgS)S&ygF#(4ZowAf<pfAf^h-WYZ%mX$6c|HtS(_b0n{O~ddXoUu7|5ppG|%(i|0w}vsB5iafgTjujjgco_CnXe4VxPh>c2wf8y!oFyW?5u64X@_g4`C~48`|Z1$NQG0`w38Jfxpc4jH@j<nuq~j-_n$mt_r(QlZ*JMJIXixB(w@B8FYVb8L^Cqutz$k~W3zJ$ykKwGH2%L0Y~D&*+V#ZX>u901N4hZ3wLu2c?th7WnU;%~IdQ?B5I*hg`96BA_3~h|u;eIVeCOWt`}M`QF%4P(?YBwcQ2}{ma$a0a-_LaB@;r7y<~BOL9|UCqIAzBt*|815CSR}J<Js+?N2c^SYjPWNM$_=Y_u%}z^Hi@QYI<db%6Q?J|2Qe1th;ttt*WQ<n`fL7u&gPWQ6@#9kBZ*R&)%SaYfSwk2+foeBi%KMaSXdSVQbG6B_E~{QiktZuIv{z8jPbHogMR#P7AwATWBHJ=W2IF_b?<2xxi#FbJ9&q*DW8mn~{cq?mLKi-0pQ;cCT=-4Q(ggq|?cZdyq-U0K3kbRb>?ks*DDX>SFyjl-oAcK4xYdGFQ>Hn=Q8MevNA~>$JUmZfX}}V_UoC*_hnM1~>NKu!{Y!F~*!)46gLK|IN@DK8H>=?$2hY10#w@W4<VBK@8<NW%ljADx^6d!|0zy%rWfBHpO)|de#&tu9Km-4))KVO1RVAahp4z;r?`yemu7$oXgw}S~fK1`xre&ib^vE-FrjvxIi!%x;Nw86KC%z|5_v;4<0V3hV^70^{y%VUdQU~lMrH1n4ZoT7!|sA>*v-3f|VL;cmBborClWGl6VZVq7bKUNQ7Wcx?&??AsECm>RL#p9mb9?kPEA3NIdb%2qQ7MR#KBzRI4e%+N(&$-d$G=V(sKrF^W=%KvX<Rm8?k*CJ~Vj&hm?t(&_vEA75<R-uZllNU|A(C4)wVp+N(~;USZ0XvoOufI)*MLj%HtMr)^@m|sf0Wqi2Ld&Z3uK1fCR@zIgg;$JBs1|2jbG#DBT>&v0Kk_l)76Aq>QoT$^|cV^g;o89@><xhS&+ofcl-H`r_aymI>e5c(l=Zv!XeK#ce00A+P!c0kz$yCzAB}0SiFRJHNhNgpu519-P9q3P&&*z)+%@?Vh&fovu^i4{?`^7mav}isPW$dR8-TR+(?;hiGXsISfquuvwaFOwl5z&DI<7xZT_}w2FLMb6r3TMC5$#F*iXP%sS_lr<Y*iK_dhtn?_mT^kC(Obd^67rCk*uak_fJUSGj0vK84rXj%;NT&{0>X0H&~VA{P(`E~pV>v|-m!c3a}IenjZ#j@Pd<gS`B567W0zC9PYPYWgYg@>|Hm$!baprW@}jF83ZiTlzH8=FbMNdKKbqvhNik`q*PYz;v)0B94pq#AxYz&zqJkQ#cWgaZmJJOfI(W!n$=J|<;805)T(RduB9Gg`g-C3*_*7eMwVFkuPPN2DRjKM#p;P5hbC;;vP!`pBwO%k*pu_&%HrCK!Xpm8P=ulnQkl}%&3ZdyhStC>qU<DHjMKusggnP8Z8FX>{=WcEANR!6zB6aY+_uPH=bhEcT%${eTH%c$*Fpr66R=nt<1vc`|D^?^bmDU3jEmcK+-$q;@TDuA3vv{^-Y5j4=2Coa;PPEqxS;SMIYe8BoWf#?sN$p+L#w)Ut3JVe2K|$`Zzp}kjQmBP=6%NB&>{@P8!g9`qQb;x+*U>IczCs+ly(+cARgFYZ4y5g;g)ZqKu|OF{JxAD>s}<y;UZ}I74v2^fbvPXAZ~#KGAX~aX)`ixEs*&!rRzoEpl!?fsntVXO-=JuJe9IQJWVgqcAy0^I3-iq+pAnB#$zw|Ktf_L1>2JT-rx~{$3A#V`@KJ^tb=(deJEdqHt9H<1bTc~m&{2jHQe>ser)xSX7NRI^qmiYHA0rlmp$4Dgg4pYjIeET^6aK>{r|8;k9%JRXQo>%Pl(meWafupcvUn8{(wZEJqEtZ}6qO!v1#M82MxanBqe22o(7^@#9e#{3OF`wT6i|q6c6^z|e&<289XP}6!Abie{1O(0>;N)gLFIx|d>9|{#@CT2=>=P*aKQs#@)?0l>Eriwn?~nsI>}G^gDy!vA9zp+pal&`flt4lz0cy(DMQhD!^p4&CWt@>6$tHOJ6jK4_(%KnmRhIwU~Jhe8)L!v@HImNkV&O8zd+YVgz?@8j>^f1#?dMVHhSBc$*7)$=x7`lO1X5-*<$uE3#yV)I_kDvDJdx?b;JlpD^R*sv=osDcD2N&h!zF9MRXOQCvio)Hr&;EEzZn>R!}G=8C5w~w5u{2O`viQR&Z94V$%EYs_;lL$xuw%Ww8~Lno^l8%BO^Sk}XmmwIoLJ@hS)bs`99$)yss42mk^Q0K-rK92yb{L^6>;ps1p_2UO!s6NpbFl<*|TLof&_1&uMrATS^TBLD#g0087K;wq^XzE(t5Rp~zY#-)r~nGGXazqPtqc3a5Dv!~j&5&;c7U5)12C@gGO!H#SGrUpOfQ~Js*%I*$`58vPW{MScwfAm)m=>+GQy$6nY`EhkvV9aTwvcAPVM$_u0u2dPC#U0UkF%EahSAhk#?wN)U&gXoZ6P7bs+i)bhXD+M>tu|^~`#HrBQS2jI1yckyRMp`SOMB_JO>1N`+%q8<;!igl5+1a%V{?$~46k!TF#Xi4V${c7(}UU<DA1#`aJF@28byXxxFF7mT<s8bVOu+5EyR+B*?fv;ePE7Qc~Yrp1e-+}#cpn*PH73cBw&tfj>9~QLRp9YMRX!|)Dso$6J)O_<fi`naoMHT1nrrRU7Zl7rs|RUg({#8@M|lqzwaiO4Yym`=3lvo?U|?xGEC&Xq23p#FayUamF_-T@(!G*@VD{o25ktg+1K1@*VkWcy57mncWeb7y?yMVTg>Zn(ajKPjadwvs<<ojSr0sI80xOS=CZgf>AsV?36`s1_78{gHol27_lTc>UQ)*>@8vA1i$?`B5^&RVyl*D$+&2m!*#8>fai-|6$$q2G4Bf>EWPul{%=Jy)UQg<#Rc_z=k=t~)Z0=*R$TVrtKIqfC@8a<M+Nkb~Dx+xUT9g+x>WB9XMfAM^!jm5f$e{46=Fac>QM_*Zm2MDUugQxUCb9O+8TOuAN;p=ZjQuW*_dVO@ih_UYZT4^5simr%B+x=_sw=*Il995tn%*DmF7smMFtBxJs*zL0#FVol<T<1F?NAP@^_i<Ycedtz^2GvOhO{=*TiA3<LAsoNWbbBCwxw(1GH#8*6=xD;|8Nb;A4KyFz@;Srrx$RI$NLzmqNpkTr)QDE+|lyLnt-132DxX61eaW4rR`<fC}+dCY6BlTLvN2`IImi7Nq<%1+M9A(gF3yORkXzz5Jv<U6%XGrjmk>bwW+v_6Q)WKdzpeVH?u|Ckh1^p0!<VWw?I22H5c?^4~)yzD7MC@Q#_E0UAKb<avK2HgK8mzoJt}22*@GQIK?uUOd^Kri!0-l4Y(E{Z8L6uYCrFuK$doU?R_YCjB#;;%q)DUu}LF<#5VAGeJx3AJOVRzU7H8UDo15*3AcK-y{R$Zo(N-fpn5|Qzk?f!dL(KW!`m2i;hC#c{ADGQC87tjlB+OlDnD!noV5+AS$%S$l9ul`Gh5_`z3Ayi#J7pS;sWu_75E;M$Og(9Q>JJesHuX9YifJvS+o=bYMrrPklPB0EkMM$;}Z!z7QB?CN)l>AfTFpmomV@ld863ZOH!(MxqEvO$oMH#d=R1c=&*2_7tqXbAz(R}pIz-MW@hgF1l#Lfq0eiA&<99y$vy(*)HX|&3rDA^Je4h-{A~0zL7;@=`FpWtx_yU`(+lF0TQWLp=JZ0Jk~H8J|5M?Z0-^L{ER1TERbd`}j<f4MMA~$~LG2}4s{;{g3-~>jcrGXh_<n*W(i1B5ZR(XDPC}36w|O0--IH`LTyKmhB-k1M0Kl+CtP)jrsV|nVGmkJ0<9Ou7VO*0PsbW3iviy-&qAK)swwa0D8?5AxeokSAz=~J)zwy$tVYKu%$ev1}iyZt(g^%w=hpc?0*kC(wcdtsYaiZ$6at{3@M(x~f(NMw8OVP@tV?dTf*7zN2xT7bwA$FOh2(?-kgrw9YWZ)ZAO&6wF?ig@bNp;?{UzCL&x)!XJ1aaX7)p1PdP>J*<n<>rrUe?rfHl%D3^(63H#bHZ9>yE#QF%13$On#xWtKwEPZ{2lksGLB4Sz5oDPgH8sktjg59n?&!+B-h5-N|zDGN-;8>z@CSP_}Nqm+*z7B5OF6PJy)D_e?Cyfs(E>lO~~_NqHG#faZ{qgv{AkXwSLN(g@MH_Bq&AuCVk|R&v9>zQwL^e+sT#X9Ai8um_1b+I$E|!XfA3+EGvNeWKfes0qm;{Is^pFEJPutL<Lv4aLA&*lX@um1LuaL^Vt3yT)YhVoNww)-n#n$pD(_y%J#`f}NJ55s*9$oUnj4J_n(e`IBBg>H!#$0HFC62qMgyqDVK$)3@q9RQ`ogtxoT#2RGQNrOG2EP43WwGO`Rd(@r&GgyqmgU@J<yE2bl6!yb$4y;pxu-8#jWNZ1Z>fhDxjOa44U9Tt$aNS+{KV4&u{%#6TP0-GoI>7HQdWso4#I?!y7)TN96Js7qc^#vBN3l0Nw8R?1764OM@iJE7cYNbW({y!+Ff*n<e${sB5l!pxX&~5%;WTcbQXOH!=0hR~Y+%NfCAc%ror7eW1u$A128dy6>bW`wK2qRYKzwIcc(p==YrL)>lb`b%;ap-Hit%X}erD-YafpvFtJ~p;)w}@={x~My&2oEJep+J3Gi`(*B{04INhd440{$=eY@R;H3dWgS@>;gb0OzE==^MJB2N0bNT5KdbG`S+!~o(FHh)D-&6TII7ZTnVVxp2S$<o+`+d9-4&**dm7%;3D*xE#Ar1%Wz@b4*O)iBTu+#x_$tnsy_KZ_QlE8LXe}BR<i~srI#G6g`zgZ59cbJm%x)*r~k9Fay&ioa4b~7!NdPD@IGdJ&)fNq=-&+za>%6!{zr5^uO?O_;-zZk4o~lb6Ot5z9w-XS=EjZEcUJV)<sG8ksW46kd2=xsvfYp=7xSn{yrJRybLpXAnW61*{eQ^)aJ{v9)XTx;<mDRU>M74NUfC@*a??;rgK}LaN@!_lvIq4~EEkxb7hX1z<)kYy6m}_vz<1vGX7jXwI5|(M-v(qU0A(|3%Flmqy<L4^@z4r1=U!u{UkU*H?d_i`7j<=daP;I7;rTn%BlGcTDnCIkP}DTT60wdvjNX>}s;@16cpFXi#98=f=?CZ-acyF%dPUq@r|{j!U1b}IC`(bJ<GP(@{Wgg0ip)naXcOq=S4_@MHGC|(Llr|Pc5#0WAZ&Q8{!Q`f=&1mB#8v7DLK~jb85tpt*5&;yxMTV`XzpZV@1TD-<UC)Dbnv^x4qxn}<q@%U#LwHNzIh@uPVy`kHLVE+4&Bvn0b5vuhI&x7zCtisyd|5#VI}c?1&i2UDs1#Ij+UgPzzWF#*~9cz$Qf2t$v`ZjfNUjVG+r;ty4AL}R?*%WP~!1BmP&1DiO#<?E3RO}QZ5db^o%Pcz2hidNCy)b0#h~stg#!6w>#uvyZA4vn7e2~hTssZhPPM2qD7`SQ38lLbLt@I;_VKjJEI|R2M@7ZGxp}@tebY8D@**J_0$whgodX|oF*3aB`)-%_y~Qo!7uO}VN&3`dL-XnI!k1M>5^!M#i#t5(AXY{)y5(;LU03^E<j%(WYl(o3ju$7_20!SjYSQ8ImD*zF+Sd&1A;&?c=|FTmfjOEL+&-FsNpi|j+)(hGU5Uhm<(GJVqyk%e@7P*Ed??<%T*V{_j!2aMO2e70$5^H_wJ0FS7F{CzgT=o7*;Iwrik#UG4363FePET;H+cO@6P*Wl4&4o_K{iTBHzGSM^ECy$|$1={&pjOmu}KHhFeln-~vVh*l5yP03)PTP86z3yXHHmR4W-2?g<7z!Lq#Ul7>zft+SmL7VjA%SUiUl!krfvq{K(}AWBb|XWT<JXrwugnT+WgewbEdm?uyObF@yK!bbF_wKeqrFT}X3pkPy_f5|uTcS{{lJ~Wbw2!x+1Z1*j(_b!OmjWOL!ZdMoZw}=1jnD3WEg+>jA+X5G?%}b^^1y!-RW|+rhRxC5xhRjY+HT=~~rcP=~am{N!d>qC$g&V3t6ntn<Oxwv)7Mc!@J_&C}$UnkbI}mB$^YC(U76Uh+O4>1dWww6=iVZjp<DthdB16|35<1q`ZuOc)e9j2Sos(QHLLZE>ED+CMLhAidfm&@|-?7~tZ{xacBb<c4JU_#+k}7s56g~z2j?GN40AgWe1%`!KQSP^{#evYmrGW^Lc94NkEen&p^uFOoN~Q+ImnWLn-}YRB#nZnEYf3xF9VgXvUewdZMLRpq7pQkFkRsoU$p)Es3a7d;*`qW!9a0)R=_F?H|2iei!0zsLG!*m)n?^pdn?%-dYMT^$8No~&+=^+!;2ls<K1UhumPq$eL2M1hSkX~%bXU$SVzF+*2|d0FH`WT~sE)0cR)-1W%5At%_R~f9%JAY8q%p}(%=A9DpO2JqR0pIc4nVdl`5k=?^*(YZPlg|`k^Ij~1-8WFJ^cRbc@D(7iXx_Gy8_Ml;0Z#%%O4MN9723WsTYwL&vRh#CAE;gAsaw_m@_%m@mNUPs@@YoTBm1w=*JB+>UTFjHRwuo?XCuRBt^^lLc)evIyAFB2iu}2s*fsR(1u&N7p92FrV8I0+hrx<utioTxl#=m^%_Et;0b_Q<Q~N0)oZrhP@u+2mK6vE4JK~rN)@V!Pi3H><%n2FASu54hRGURT@W;Oe8L9}o}(Ag6K7bG{*4yog6}R0PGC(k>jy}doz9Q564H*9ffvy+A4j(t2;HyjT%n^J(nbuwl&MCnIq1-cJ5QKHMht-Jc#K$sl9*5POKk5F---hnmN+!H#9|3xZmY$rEoB<1*IF#2HsuTu*ntthI5SEzRqGJ5lS#<3wc}Kt-427In(JhIyVB!A8}k>H2t7*rJ>1~GKsWvh;!AP#508))Et&+blzirrl1lNk1&eId1{<Awd<e1s)fE9-OO~fbpx-sVsD9@2D|@E_el8=UaRce9Wl>133mu!eWF<f5zEy|bB|<^RgY02|#f>)o)DX2D$yA!8wMR>B1T}Cj_X#?-X7$jO#20)!(flp6|EW~$mZ)K1dAI&I`_%DS01wJw8kXIM+1Pn<)n2{tC;2}!!`%9vKP!(EbE8Ee>P|xmq&yHi{;n++H~_!9zpeg^3AuCAyTJ5tV5HxbZ2bA4Pn3mvd7g$Btd2qp$@Sm`Z`;?nj=0k7EAzYWt{&MnGY-nN1{%0Z`tCHR{OXO-7}pfP@=j4V?(hC(LP66W0$@rUv>gQ(&%E^KGEGisHXOQsl1GYpRqJvXiNHd%o8Ak+vdyVP6vev5n#SF@jPl`y6>;bvPpWmfvVmb`vITOE$`rEiE!*1vO<`|kvgiibbzosaG8i%n>R5DZ9%0+iD2o#ExkKuhuL~VHx}vl?o`fW5l>;-!N$A*!2SKVXf1yYb-lYOhIkKA;Ut0wWWQQ_@3tktbVQb2v%0UhrY###L31|@N*d0khE!_OjQflIovf%%k;K_*Z<PNPhKXeY3kSp-%9+5-@T?+!SlAlZyiD4J#tmToXh3aVCEQ){2t=Hgw+WgSu?S;S*sURQy?l=syv=;?HsXW7@!&Ns`(ova2MAZwsDVZzE)_jn~>0!WC5~`v~xV_g!`6pIcO3R@rV8t+L|ArziDat5{S|xri*&=v#xg}<NAyH}#;cB`*srpvB^lEV0-KqEEvEAILM2{%aEGe=inv;SB?6#krI&#_eD87gR`;`yu)Dl`;b$QBi5g*~2`p;PO{6vxY-Cl)q*3Q3e7hgKRUNQpyRx%2t-E)(%^8Xo__Wa;AY1H)(7V!c>izQ@9UfG9fEu%XrLKwhH`yqYPod_M<mR>i&#!j<;Mo2q-mJ8NtnX`MoOmhxSS#;6w2{dy;_F0eO0|zJ6slxddtS3kPTxU_iMeM{`0Y-{^P`uY9tl<O$&#@L&05U(q_S#phVFAui%ovb2vN5T65aTtSju(c-0TUlMQS4+3@4F>04+FE>RfXtc45g~f&2r({$nau%n)crPWZ3?Zum-U4qVx;Bcp1-aDlzI3Nd5JHX&Y$2bs%rwN5xz3u8NN;|D1>KwGRT~Z8x~WPrTm0{5P|yh#_|=h@?)aj*3Jp<q9^72<Q*Rp941kaMpW^+UB;jO$^s~^X29+D>^eO)O-f)yeA6LaZg|i{}YskEJgCqdY?^veru72NDV_d${bMQ;9bA4O-z+DJ$Fwk5+bz}&MF=l5dRD-b^u;K!eYHr)peQ>yF4~5yI}sF?n94Qz15b|{1S2^==-2ypQ;8vL~cY(UbbCQAJnX6&*We1a|u2Yrka2G;iBUUL7z8(V}SCq&EC)V*~Vu0aSLYb9#JAh0K+_RUhVH7CUVjcFfr?f>u+NQATed%%2CjXClJXp=hz9Bbw!@=B#M;-(osqkEQ0UhBJRE8^u~ZSfH=@#_$Os50Le(G?Sqo)IY*1O<x_ge({<yOiQe|e@aiS(TDq~RU{L|uuY*;#DM$^10;$A8I#z9Y)d70(IOofS($(?pu$U<mEVBn71>4q6d}~4%THjQM8jre5Ewa~3NOYEop~wWxtqa7CXG+cpHPJ8$h=@?EFNwg7>Rx?ED<jIHlHHSmTsSD(AgB;$=AxwbfSosRLY+2Z#T6Q^ZZKrJ(8%z%w-?HnNOrmas5S|L!>42uZ{kc5BCT4EOoZT-RF+*1`oU2VafA=>NwS(26-*qRJX3&!gVu69ZCNgHQjkd$MGhy$soY?DBpOSgtEn7^$Ji5+=4=K>TYm#S1!7v2D{b+D27~i8WEYwH3%J8kEkB@hTbP=OerW|>-6|LuI@Nend2<|~R!ShC?CTI9j#a|b48yvLH2TeBBK|IzuEA7>motK;>m6jyu64c$V7ZlIcyo~Wr{dG(i|`&1K?5sAnLRd~B^^?~*fPH1f?|S3%#sf}$IlJM#XoYyj37&4eE$)MkTn$nOFev0fMDGQ4|Wqm-w#LimxxHpcN{0*PH+@d?#<V*4li=VyI@~1nH40u5~XH;Ux(C;dibac?M0Q{{f$dxnB7~aVVLmwb*76dg_swqGKAx9z`rDKj6PxUdLpOm#u3Ft(l+07aGM2yp&xR260wyEXRYftD|_h*bF=4=C+$rk2z!CE<)xfX^y=aiyZB{?Pv4PC9>Jhs6Ari~)7B%(;@$!he`-+|MRp}EzuZ680S5T%&?^ZPrhqh}HaS9xslXRz7ZO`@jwPMrSoJF`Q`2ITS`|xi*^S92OsCRb0V20$b)G6{qY_F@4M2E94f2D3Zl@s-05FQW3S+th?g{-3V%rTTh6_dLm92>vzDi!B+dGE!(9{j*E>$!2s?Bx``u2@V;KYXk`Qf>M^;8K&5pJ;6nnp8w*M9=<pGm5ne-nr3EUwzn<e6cVq^?spNIMC@bd?3LF#b-t;^?ADx$yzvnYA)KfgEF7fYBg{Sq42z0CY_zC&5(lscF|v59G3j15G%bePa%&DsYEbL13wI0O9<9V8|=UT5S@)skn07u}V<eW;Dv*A^ZnvzXCX^w9=h&hyW%dO68SsfV10nk<*Et?@>3eTW=086#y5F;7_ady1Za|+cVm5|HumG1UcaT+X$rnN_~789~ND__nx!?qJQw)OYO8`Q_~sZ$c2wLU&I9ZI~Q4@nH~t#47?tuUy%_E0zUIOF!j@X@z-rp%jXlCO<Pn%tZ$D!&&&1uye1YC4`WFl#SV+?Eyq$)MxK#To`T2~FsgE7fm5u~35nt5a#laLE13vF1R-@$RofUhuCNh<sK1OEXpex&hbX{h!RQLY#7(RJb1)u=U{yvGVK$Adqe^`sBR!Y68Il<~yyyXzV4@lfLbO3POsgJ-*^(`kcy$98YbzbnK^Cd>0Lqy10kQkA#MdlLCJCv0spe2#+UlO_v}&aF1DX`-=F`f1hIjc@pel`+DBzzW!(!WYQ_>Z}FwMBS73gP!D4{p(c069lfXKlBXU_nxDxnZa2?JdVDhD6%;zu`BTs0ossPoXFO;N3HF<01{|B`$Q?ELwm33VA(10;ylu%w0GgF9g|q9HMFeM`(vBm=@{2D)p4Z}qeH<yB8oTmVTqa`EhJvRZ;P4fbe?=GLR(kTG!pwR2IG0(Ek>54ULm!=RoB@k%N;CnAQAe_&y9H)!A5DKIRcUafv93_2jCmqZg|6BlwxadL^7>{Pl;7qI6Ti}47AFIZ1(Z{Dda-GoX_+(a=^M42QF)d1|~ghMc9{XyJYXvh_`c|&=D8;=5v`Q<d8-Fm{UJGy_enZBX#R(-3`8_}Sv(~ulZDM3+8)LDp4iK5gJi+drD5aI1rps`DNGX$yDMGx|$pP-#96fCV~qGINocQ0xI&adsmZAI_?=Qw+XsA2EO$YcU5-R$0;dMSk9givd3=K17fZNNYk2kXqFLowr$v<&DXKjX$qSSUnY0F?gMx(5~f_hgwapA(=K+w(Dvq7`gki|l~W9e_p6oMU|l<RvYUIKx{;-YEQaUDmp?001ay$edETB20_{pfjf|^%>cyk-S_$ivC%o%o1~qP^NUX{MDQo989_5H*M*E@h5s?cQ&nG!eD6kOtaJhRy2Y%)3c2e^vBR@oEtN-*)n6ua7!GvK@l3mN2!=mSl999AOkU5EGaHI=UspvUs^8P3cxml0x7C92V!KR{Nt*WI3JRv++nl~vz0<4GLMlcI$<^bMIYBM!Fg9Fq7Pf*l~EzJu*bI0nwdXGRuiBU{xMv<H;?gYYa%WiUgBOSlVP38>~rf9?&MkH`-2Xq`Zthl4Q)tsk{h8Dpx+&et#=wqsuK_IMbL`Ql1r4B7fDJlmJ5-kZ9@Ds-lb<6b3<I34I3^o>1zF8j|lxJiE!El${OK3>d9Ya6_WYCe!4i|r1Dy~)k*s`64jpLJ;-_Kh_P8bSIs}9(rYEiiD|GzKyuC>oFgEVy(7ODC?iav@424$q2!+#oUk-OISo@H(VmA3km`<%WeG*I#3k>pRsm<N7Z@1Xd6xBL9G%XiUeT`g2Snj9%ThT?AmUlmNR^^Dwh{y}BZv`3Hkay{W@Zqye;B+j(ehTd`vq;a>$@Pxz>8x2K54RMWNbAQHb(%IYQa~JlWPiWo(=)f^}$tDqKTHdu&C5&p-Q7G71P=^{DUvttFW~Xse5x<CN5;SzO&S$7h*gP8Ehe}vWo3A#!$mRT9w;I30KW10O^}y-Z+u-MiSw%U~r!=t4ND_&J022d^5p=69Wq`G1f9V>)J(;8c~^36*^yhwd*k$vFa$6_uUc-U&5Bx`{bOR3YpzQ+IC5*E^jNSvNR<Pw}iXiV9oS33wa6b7iy^xt*^T2_4kz2_PcO8Is`|Y$jO_7b~<ky%KZpJLM<+p9yZ*^;vnc#a<a{*{*S?1np?AE1~*GWllx%g*adPGog2PG2e4Ej69DOO|CCQaRmtQt2p^^!jwfS!fn%q$hNZ<SD{`wz&hwc`rr&Fckki^&@hx^NQUbwZxv?lGfbgniajeqe`qv=3ih?e<P>>1R<f}FhC2VA`Lex;iB;wUNr4v(b);(h@Z?i7)zX#hcXJd*rQ*`3hfprUjB!qMIrN~oP-jA@DB;p3HWi)w8=Evt2NGg&c#>JCsRT01Exa&#;Ub$MfRBv;5>XB=}W@sn+`GtQz=lup{7{*k2<*`A@t~M?BdvV?8*}%C8>Zr6*N($XK%|{N9IO;R0Ej$RAC<#0S+PDxv`W--29YWCEXE%oSSH%_prKipIp%9Ss@&F;|^HXDegNu~B=aW7+d1_yvXW|U5v7huUB%tCAul#Sed1Flz%gfY-I?v0_hV2W2Dhee>1wPDS@a<3nuV_g9EmI`&w1MF^eZt2dTm}%_KntbIrPPhejkC7<s}lM6vw}KbP<{{97dhz_bCckNAJ|;2cfdAKLhK3(`YRgM0*OA3Ku4cVHP&lPi76Uv#I>@Y9_2z@%Uup;l`f2DPc2-m)6F^sNVQV`6g1_$?1QS*%PwjjD2bwcGd4(ZZ7HveAJ0Q)KE%<n_oP8=F;YhoK*&^gS`!DS$op)Y09ouUWX}Z8#WD=Lh$?kPHer^XL2<q7q^ZRgrU}c3uzE!#Yb2?{jUSQ0lP%O6*+4<9K_49k<;CX6>9&?xdM`8!c7`7=_H`~+iXaFc^ea42)aqft(ZFDj+GiYd2m{^odnwg%#Kl~IwTwV?nwtT?rBaOw*1P=sF3JX#Fsdb>Hh-Kb^7lDQ{jxt)X58z3gQNan^jS&2DpiHm@$F|6gi8er{3|}L-C?z`<hUgX(S>maA0rDz_OmeB59wny#tb4}KK=K#sx&5f?R@BPU02u+?#pBUQr}x=;zHC_pK^2Sa+O=h<>J#7ISTlunScQ^qm3&*9B-XX|9CB{)v%GY;(i!zy;qZoFEnH90hGT~hiO2rGi>+oH|t!2W&pV#rr}oO&WsWI&DOLHM^=RiU4?~587KXP7ie2vmNg?P%M8+3NSg%{1ZONg*<!2q744I(Qsob?o#^8#xp`$Us3?$0mfde?#O(d!W3=Y8(p~{=E_4PeRDFO;%;WT^d05jFqn8#Q^rh-D9ebScZe?`r5H=AeOqJC;%p5Gsee&T8?Y`?^CUi@`Zq}%L4(<U>if~Tv&cWo&^t~>8Lywuzg_e`TzLrHf;9ZPqbD$3^oZzyT$-B#prL#B;#oC0Mx%%LO3FO7ZqEYz)8?{U~)%83-{Q)PhT*+Kz4<SCyWBd8tkO(7t8+CbZBQ8F}R3lNto+T(=Obl~FQXWo@yc(LU5!x{xjy4-2ig=)ZCR$w3Y3xslRH`2gMlM{VaH56_{XynaiH4s<xkc(x`dY~4;?u-fU%bWkfq6|M^=7}%)>jYyM?aRQz22s2A!2Y9;i|0I%q0b3F)h)TuX_0ra>-o9Zq3q1A&QysrVi|cMn!oVKAE91%n6kB*tCX>C^?7@*dhwBW4g_v1nOU=7H_Y#&{H-q1On?eGX>ZtU?dYXLp)OX$k09o8cl#+&*h6ZrLYjnOU8DMAx`NQXDO_Kn|Ss3K7VSf6Vw>WD?Xn0u>+qpa`p4J7s=WaI3>zK7BmVKpj-?WNlDZ+a1|f-dG>fCJish`$nAI8$&(e-$6v1}3&>5yOc#aqffY0eaOM=&S4;dL2MVY=RRf3SPh}jR69fiV+=gbD25s%6f6p{UmS;Y`YEwqUtzjiU_GAz1roY9&uYzVTcQQyPqSP)l2Zk<?%%j;uY$TUndzmt2o~#>?+q>3hASl0jr}@wL?Aq(%I{s9@KpiY+jTvYXSavbK1mJVd5aPK$w&R@VoX==4bnunbce(1{+|}U`q_K?5!0}IL_7R+j_fFzQFmqnVsH*JkxSe}_HkJ*3yuzJr#tA#5jwL#W@%*h#*oy;G51wlzb$u$fs1qHrg&hkEEm%}5SS$N0h&{FGKtic#?@B$+HRmKd=#7uXe*H6PL9=Yk0t!nNF<(WU094s;T$^%|oOn%c1fzq9hW%&-aRR)^5{pF_eW2{>AF-0tqTtyc<61&AgG3LrXytoh1$z@izp%|pzmCM|q2(svmZJTdprpjMTLc%(HQ-T3d2=yNC#goI!&Ijj%Gj~Uw*a{Dibs$LFPjfxrW1KL5O(SS=Mz?|HGEk=mvGD2Vv$+O86VTw2X^>|(i3Kq#}<E(owjUTr6myC*5HY}QvMzRdK<v;X?7r-*0V%C-&*ur?ciMRjME>Xs_&ot?PMQiGqUuQ$)+;gyOA3T-jC1IOSedgyj9O(0}fw3d@uBMbA8t7$MKZkQa_)TdLJVRy{c~v*O<2A@g-tdaB5-?AIWsy;JSk|^~W<{+on>`RA%Mk;pHS16Kz4Mj%KK(QJ}hJXePmsBWsz}jzM-x3Y{F{Oxjx9dX>i_>SOuPZ43zTui&ZHMy?0WVn6e&u>A+@{E7}OBe}a1wJx_0C^Dx9ns_QQ0HXg7CLsd6+gq@+(Vs}&pkPHf@!aKV@fBDV3$4(R+R$*T$hIUx9JcP_S2h{(Jccssp-Y3Q%Mwa5h|*Ffpe8*Je@WXj0K50~eJu4&gRoo3l>e}%?&dB5Pnqc-5XlkW>uLdd`<_9Uuq@q!KgWO;(lNXj=Oa#M(D||YERYiICUvuew#g`6g60Y5NJRrAaDk3uboXFn1U(fs=ueFsNCCsFEVUH%EbIy(D_>8`vSY8!K1@mk_Ii9Y6!j92o{W&Zn9{*=2mo3Z%VqUFDT&_V+_48yXA+|rDqH$+6_jGH#HdS-RJUQ&tnI3%iKXOpaf|*CvLRq7iX&6=U017%Yd}mudN5o*B*MxIXNLjLDvpA5t>h^W_Co&YMc65+lT{>A*y$`qXb6GV1aPI^nfu`o-($u<$z~Sxns4M*B#^b9r_8vj7plZbUCJZ(F?TUXcT!>cXwzFt167rx9sp3ulKchown2NqTy6D8e}gdX4F9FZ`;TP%1Pu@AJ8nRyyQ)-PY@{9<Rz}EKm&D8{g+)8!yQ_EiR=Kc|i^meWNW4V7>J`fSQr9g%mwXS5fU>m!4dc=R*jC+!T^nfu|C{8#9IQui3UD%2B_Xv}7BmvlSgIK_m%+{-jV6J+@&>4d){yaaFnS>F!=jcb1x2EQ;s1}oF6A9c8;CO;)nLG6Kaa{6uB+eE!V{B=Zrmjm`f=2_`VoVWs15tnIG;j_a8!$kr>r``^nSJ+3!HODj|{2`cA`+H^C+`*A-3kWw<IeZ)l02Qa4;`EVnTDbUe`{X-mRs3rRsp$<VPce<jY9|QYixt79NgGW)E1UzvNH?*4sq?){QM`iaHIb(LKOrLyTHsOY+1yFNlS<b4P_-@^1FT-bakZmRN=6>Kcl-w*eBnV{s61F;q?!8>N9Kin~3d>d;d|5R}MH00pe8u^C@chu)Py$|krFtr$Q(6u?r99Js$H;uA;wf+E>Bt~l`(V4a=`#B=Vdt%G#|i1Xfua;-~qC<C;;Vl5mSLHr9_AC}O!P%nI&NxH%Pe}*L+*_`4C7!(HOR$6q3GRg%Z$zhsD)bOKtI)e{ft+~_-7|c@sBS;SpE8{KT)nTAc;ORu;3i)0~j?gG5-o!Ul#=7HJy?FMCsR&=+3P>jCg|)-o|LXeKDd?d;1bK<kc;7UXcOxrs8D*?7d;1GE#`?3u3DlDhDl%v%lBs_uQQ|}p{=0%;@{F*p)-|n_7vk#O9;Wx6s?a#5)lLAI{Pq=P|7VR4aU})HRra*C;UGGJIWfG^>p6kg@FK{_Y}N7CSJrWD((^=tU5-1w&la5cMf&Z>&E3FHy_*8O?q}gj<v;)KJoscE=?JW9wzWw|@l04A6}(#@jiDp$p0Ep7nIL+nZ{Ipw%>zYw7$XvQ<y1lDG0kpB6*d#}jS4Ey1Hk48@!BasCku4V$t4|^Fy|5p*$g?330+EbV13hk`H7qme$M^icM`C!f<)|kJ{EAwU@(o+7PwIqUH%E74L6SB&vga07{98o^Mbj4uLPeSak6Gn(tk6g#vLKiKJSl8oCck}dbTr+)gcCEU}*xuKo%hWQEDw8!5zm`6}sr@^2a9V%BBdF=aW&9wrVFOns9y`GI3cAC{H-q1+c(*`~lwGiKYa%D=QtI1AGNsyayO}5vCxgdS4i72cKcr+MLz%P5Spae~CKcl#`uez?d9??P%XRri%Ly&xO7$UaYSogB)G=&mR3+v4@FvIOn$F#exl)J?M=xqixuQ%JO=$Tr#<58-JfG$j@5UI?0hS(AtHVF(mc=QkOIpAB#m8B&eY(ufll<^<TI`6Ev5^&EhCN9aJ6glzi6Z_wh+Z_of{tQ+G=F3)|pYh*V#+&E?ug#wFpz%}1K;y<)kNE4qHvj6Di(V-$x`8g8v*E)4%3N6-~o05wz@djQ5~pac+JvI`l2&oxXLVB!JPk&u-NK>ztw-(Wc9k?;h;xZiy*QQ-WsRTifWOtWg=vG-+ceH{?2dpQk2zn9IH*u><Yr;Va-5jL)tt2#2qg!D@Oh<CP+GX#fDh4n)dC?(_3o$Y)_Lpdl=e6QZ=W{l5-5fb7#N=d*brBm)(b^3Jq6M$y{JzwdPxy?T(Q0S@W)%oBc96101-8vTU!Znr@L7F|?ovkt&ex81u1|`G%tT21~Ua;5*UH{(h0m2C#&i})iftIke!!OWV`+=C%_vv6$dKX!2=7N`#jj*u(K-C+5+S*6_U<Odxu6^>^L5`sHp1JSwk6p{vS-gs^!V~0Y#~J3IcPf{!f4g4#%HZn3|5Not0wA0367T9FOBh2CP@BOgh>HC~0&f5jv9fprz<w>OJFS^Vu{pH4_{FHsr%2yj9mwfQOS2B7)k$SKmv4!)O@WG_412ARfsu>=7b-%Pjfv|%YSsY<mbLO?=K*TK&e(Y8Cq@qvuzjEgq9BR$vaS0(T&P``Ezh62ebPVsbY+E4djBL~42$J@_PWMe93vtuMc8n1DZB;(<gFDT$S<|x1R>rW6!34PtDxwY!Wr{A^9poy2jv$a;Ro?*!*R?b!RK6H2W+192e+bBZP`-`S8I2$u#zuBac-UK&gjYL%l?ssmBOms+rJiBB=*BeNC)pT(_EAPOsbf<QH?_#i^LAU!bZ%L7HUhKCpkLR30eOPtNmGo?zKPdLwT~=ww!ZovrV|&pC`E!Y8Ut|{NyQ7k|jjvtlC(b{B<wUSaWI|oZV35FokL1J;@d?g<mDFLq;uW8cow6seU@)nv#ZZHVm}g`KY}90|^At3qsMEHLwMI)8f8Z;kL+w$3P8jY9HRATnj!I2jUKLFGaaP`A6GX1xUjp<mA8*Gf2JNGx3I^D`sA^JnD+}Rkm3{G6K!hV_p_x#^v1swG6U#8u9wv?Uqt4Z@f)?&q1*niF1}fC2RaCPDzI-vBQP4T%ogZIkxYp#F~7+*c2;P?FqR4eCmaWPFI1zRG>im`d!^o!Qi?VP?bro!jFQHRj@DV6o1nkhBHh1EeVO1bq*X2tS5;$)=fe1P)98*2t#>1&`EDtm?*bMji*MrN>bHPsJdR;#zqff47TfE*y>jDc5XI!9$uI`LZ@>73U-mnqDqUi6I1+jC}jp4*(3<_q<uLqa#rGWlEBzD)?Ra!;mu83zUt`65f-k-%U|Em*Bzheg<Uu*qn+PEpv(ml+KQ%H4)M#evW!q=*c>2?yB3NAW>YUbB)QG{dYqIWp-t6rlN{2IVQ)??DZvUI?=~R#WZ`m6yev~i)xj65a+|ZBbrU1J5F}#KMmSSUn)16z88+*KjDgNIb4-LK7rO-_(Tn58`e(q0<u8(C2LrN=FROl&LjrCdA^|78`3Z((C_b!B{##3JW+}Fl9GQGB##tual1AT7dQzHP6a#<<;V{w0ERoX4J#F%YO6Hiy+oi0Kcb?-2m^dBXWPd_jcMrH1)yIPW4`k`btqV#79g~3z7~Ozgu&LgKndkhc2a0$gMa(1d21YD3%IU_UQXMC0X5It=A#Ag9f=hulO+@+Nl<5IOZ(7fqf=61amQvP%Bb9+VDX067Xl7+LJffqL;G<z8H`<0fk)dhYHhQ>49dEren6h(CJm|;Pb$R_##a%wy2IeAC9eTo?ezZ6ui%G_AHYFpBBOCwW?RgI55%^wqKfQ5xDR!c#F-sd_H}d1dhm?@-uz~3hz#!5zt3CSS$^uh$qLL++@rV^QKpt6vURA5RzAMwbA{T#A1;ZP#UndBJ;V9SMYOI~>pV;UKg(MfSH)lUoyRUK>W}Q~(Vx0I^Ip6R?zt~UXAhw@-^`aCVWC<4b#NT{FFaWS!WdUqOh}Q=WCNUgqrzk-FE-g4zFgEU?!mh+K0Yi!xeghEIwwk2BqU@zwpvO<k*KNj-^5851u)sqsupf9F>DkZIO^TVF?z8kiUbq?~AyGJa;E#jO(-AnhxT3bh55*xKMKs9@&DOjx+ZZ3MVivrI`3)ceqc?(z*m!Qu@)#W##4pxUjIvQ<c2V@d<Jpnu-$Ed;NtS0F$y-Vd-yA4P>RA-53SzG<W>pjiG?+mm?schQk9GlZftYF8JBscc2<_h58u4C_Eu?b8+IdfmC2g;Ztsp(A!%ND6-YK|tn?C=IrA<e+OZu}}CJbB|l|)};Z(Wn0sWg0>4BJBe`E-Av-Ut?k5<Fs(5DSQ(qJkD18H7Q<1jjwmWk>}oP)BnLbvU&M>f(w<BrPttgrEa&9Dw{-<f9QEEk-e~q|NlvM`{_pzt>Sazd=oU*eA!#Y>+8cS4AFJ>1@_cc8nwVL#5fpi3vA><2NzQ+W(reb+iJ=ArD2~#&RhUw5A~d5Z}0Hez*sX6Xo1MGzQvV(ZoCI%L`EZ$NSH~nJWggU|%1UHWjh!x^BRCJ2%-hbK$rNW+sj~I<P1h`g>@PT-(J)7>|y=3w<-$WTzYggiUuV6YnyqDkb3ocr!{0pc(w^VQ{PQv*-^T4tC((OQTOZX6gKut9SrOJ=ES+4v-30@76G3>QT19NIG>5{Cl8@^rAYGwS<#}ekSFhV{^BIU7V1;1q_e5LUthnFrMK>H7(5}Qr?$Tkn$<1#R}1)U;o2HSg@nB?02f#y^f~=qVArA6hpr<a>AS_Ln<0pX2WBaHN)=~YkMn<ZOt8T-`nnEjm8ygP_|NJyU>(gFE7(M_;m;hsAB_GvsE>rXaBwiSdx9`R!h(r2StHmf6rH0e}5k!;Cs`REB<NH?vizOfl-A5G}}Ztx|r>ul5WJWF!2@{T5>T${1>f{Y_wNz-E`EEkJA*rB2itqd)o`?vR3#nrDP*e<ZrBYburOoc`9%Jx5<zY?k@at+#UR<r2dA-_R~#C-)bK%<d0GzMGZa69OV-*63^XXA95MeTe>)s1jq{LZooKEXx)``y@wH-&s;9TK7+UQBdf@~gg_dj-f94&C>B%=8LIf%O^Fngts5^+!C(uagop~`wb9`Lc$*Y+{p5-Ea=6AhpMS5?B&bYY2>FR8`q!EANP4bhKbt&OLR6l}^lptz(^V#=u>r9SOF`Z{w#pW+mv%~wHoJhF>yf`nSJ95y%@i!TEcf{doDPK|jj}M|Xu?bsekdPYi$79npDnrUW1)46X;+H^TNSZ*?|j)k!kU6Vtid7dB4_LhvVyBrH%JazGn{bmRuaRAq()zDh$_rZgzEZDU?V8M^yB-(CNV73Qu|M-x@^e7QH<C%`Hk1OZixm%mz`L|p9~(i9A{S<5_KRVjgE&Lt0h@p!yWoW&TtmBH8-+2LWi@iAx<$irK+73H_hzq593EsYo3Y?dnuzIdI4!!OpctYR#Cqs{ZvIqA!00gm9AYwd<;rUJ2id-+fjw#!jWp!b7>8!UZNjmHi|<piT?{wIZV|9Q4u(aE|m)HCr=(ucZKq*?no3GWIB~LKskrohsakf6QTk@)Jxke?B5(kD@yYMS<;84FW-Fb{gIF?=H(pHI!Dw>cc;6{8~fsUYbQSm!2gB1B+8QNDiJ!x367K?#-7Yl(7q$PD`uym7OEbm@#?08HU8ZJf`Nr@NuhqEHu$bymLp<8O~EZ8_#-?;)z_v&!Oz|S7)%0D#9R28hmSyW1sY6>yG`VOqhYZds8TlmxG*@G{tCc%9Tym~<nR)njn$RfG}I>ey!<UuQaL9IvXdYg>=GK=IgHfMaD%X{zq(Gu``WFsl~u6%=;E%cizSTow_K@mw$Ji!yc|{DuJ>9z1pD>PSF|aVk8OLT5D3KNB$i2Htl=h@WXoDQESzrcs<zQ^y@HdYZ`j1_QIt59lVa&#QR0O{QqIX8h^la1_RXqMNTeynf(^p)H5DNS5i;BHzfo4JEY7wv=`xFG7?qaHHRra>fQRhem7{pIy5;;#@B13D+y-Ix0pS8eIin!|8bMA3j77_*{Tg&n$^RFL-rhQqOWf0_?<cdHMuPqZ<ZUok&=Bj>Dm0wJTl@5D{HDQ|pOqX}O{<muD(-ZF_cf=#`0YFqua8<OaK;kt`~fbwXtk?T`wVUFwcOr+=N>S$*^2c=Jh|FEZ?b^_Sl$WQYFE#_#M?mRg1N4cBx`eCZk`-WzR!oM^cSxK$1sJ#%^qUO**8FhxReT7+r0@=4%TGf`09$T>~P8#8z(zHc@;YIM#i;;o%l^g)uvyEX6k!g+lG2N0sT>}P{8k3CJg!`oi-pc+MmxlQ$=q>dB~V+(<o@6Uf>4oKufA(nPpZg1@lFM0=qQxd=_)??MohWwMe~Ea{qCVEBYXi)`&9dn2-8!LuPDw!Gzdl;R%GOw|Dt(+(L<%YbL!ag0fpAda2`Jh{YiFc30n|{Edpi18A=IzvK8v$qK>WK3%NH8*#@mgkAUv5UUR6TthZuP$;k8r?K)9juA5+4CNT^lz9BA{6fYbF`HM>tHO_qX+KlgD^jLTyqPE>*3J`(#ZCOe>W5?2*a$iMy_pzIAdET>e>Y-J_5Ip8($T_YA_3Jf$FPvX5b_=FxI|8>X%8UbKEc`hG?hsRIg<v>czwvsJOX!-qs0Ye@OCmv=pA@H^wn>t!{cC~r2=cQH3H!9A{5$+NaY+KsSCNas+4W|TGF}k^y4hKI=$0O0-}ahj3TZ?r<=9x49nXRhQ(PjvxpS6++wr|X)lPI+}<4|gPokV6OwQp`{8;kf=yFPOQdlgK^?Jn1T!+^<#vWvUQFeDooL<-6ocjMp7z{hz(bXi)4)~DsPp}{U<745D5cmVa@9|gJI+<8nq{uRIf>HBN&wm>%J&&;K&lAiOX=EhKR8YRPCl2fD9@UVI50{l<P{t68UgFM2+@x)LP%V3-&NjC#n0!&U8lBq$3o9d?AkHW0AS|-Z_2)DWZ97W7^Azh(Nki1hM2(lqG_d^#;W<@Z}L2p10<%7*^?h$N<ASCH(Gr@o7nCx`dixCWu+9)u2Ov*H=r^{aO%cqoZ`R>fBQj7l>BR7dUXmUy$K9Y)z~B$wJKlomd6*Rv8-JlpMo8123Ig6N9FHH8V|$15%AE>SJ86%5iDVsB}j!IzE+HgpMnCW{gkNv@0G&SjsKi!)j-^_9{hTV-?;we=vJ#^Lx*uad?FSfy>eBjvP=mA#~Y>ab1hfVGrVR`PTG?jbMR?sF+W?6mc9Y0-Eo|AkyBqWy!Iwt`9yX%4kS5F&cUfh9<?Tu<h7~;W&&MC=^n30N#ott0#(GoK7LoT;{owUH8MD!t+hS3r5MSdm2-<|kB+1%S?^p(Ds?z&8ekSe6Q;O=VuP>@{==fEM+6SF&%SEm2<3NfumY`co8z|HjxX1|&HWou1qlJnHlf@$(e)VR4C<PkX{1WDfmVV&%_Nbsl{Z8M*!zdl;3YZ+3#C|b%rVD3jHhUT-o>)50yB<G4WqZ*&<T#J0f^3!*_hu#Jw}5QxKWgl2c+ip#EIMCu-Ip7URC+y>n!5T#KaLv<uCQ;85Yv9dIqpVF+3&G$e&VDvmLz=U(}8`i<Raa0IU{5>i*gkGu7snfjrDikBz2;cwSH90HUHitVC?5`o*iw#uiwBL5Nm@3K>FER2s#dzoOKIEvW#6+9J^8kC9oOWXHn!KtjlIX4ieiNY5R_Vk-&L%-S;)yathq9Hpqe#jX^(IWpwQW4YN6s4rgNF>doAi-g8Qnr9!7s^nMZPzvWNV~)4+QFk6eK!9B8wx5gBa9^X663~T*hL&&Kp%SA;vxmh9Afm|a8w>@R4540$XqDc&qg~A!+Y+#VVeULyBwIYGmeK6lN<X!qLwo%loVWa0nnsK%DwMl8aPOtG>yZ<>Gh*294Ggn#D1adGCdH}kzLyR&6;}kk?;pr*?*<Lm?~n@p%%$+>(?&-)3^7G}m#?7rvtdhh!h2(<ZfeKX!9nWrqNPN!$bFsfl4APn@K0qDUBaHG$krk%ay1ZnW&-EHR(B`n(c+?sOd?BE2Q|g#w>O|YTrF3%jsEtogB<B8Py_cNHs8aC8!t5dSwvfA;Y>T6(eF#M^8J*y{1*CjzT;7tvD>-aM9U?)dz0A-Cb{$63<ZXClAY7pWN9kye0+MNCjH!d^z|fl(^O!F?5BwrKMKu@CCEn(&aqMBj5Agx5g-#S@s0~?nTm>?JELX#Ti5<|@i{7S@VL;shENh)p0zMPd+Dm~7%d5<ewYb3*<67f>;;%#X~UQ{WZic_?z=DL0){PmoSQ}oX_MxXHl{)mwtHybKM#lEJYM`>?mZ$OpUGPv&V4W%C1AZ<nT;!I{l<5$lJJ0U-r7zqWYOb9VEBtZiI$O1@#hh05cc)ciLR;AwaavX$I-BCv)FW!+nF@v(**Eoo7qOKKgkt*t%SjYtiUR>&y#Dcbo##%1hZ!YZN4BTfx#X<qfk7+wIB#gdXs3|>Y5RGUuQ_)aC!RwO0UM*KJaz5Gqt*nG2_qye+f(U4X9CBS}MWJdmRkcn#rU*&?fdOkQoj+j`kRBZu|qIs}#`&Cvl>cxJ$uIZ)S5Xo&rVg-uX2i@JYuswoUB0oLB6f@~A}2agolAkl_Fjqkr-c!T>CqUxHa0JHc}ippU|v%ij3w*yzCX2d>djjG?ty1_#e$dmGJAPj3|r6p*>86N;u1)QwAFk6X3~>Ng&M^y%IiYGT-#x<vXGy3z7FkJ=C`x1fz4O%eC<SHR&qz&)cSe7}OD=QyF{P~<z{Y!2*ekCO0t@A3kF1x5AAN1m%t{Vpx8Fi|0gy8G-0b9R((wX6fv$Fy}3zeVTLgPVpQYj~2>9i<Btwa&2PsRXk~gAEVJij)VQ6Vi|Rr1n=~paoc00{;=$Q2wJFzLXYfVV<~nxWn<vc@!1|g+&%y*DO>jJhb)ppoD-O&iFh(&ttd1&4;P>Ka`>M$tXr^YN162?GISLOV8KSyMta+pyl&|M;K7~8H_ZN<G4B-{EB_{7t2b{-3}wR(m^?xSFxH*+atR5@(x3;EYk~+lS@c(8F|j@BAesoo8cew@GQk|MVJ+q9*#3c%r>Exih9C%#Cn7LlUHR;sFUnXE=u@j!9$Kk97ZShvK#3yiel_}U<fF~OURRsDssw}{3}+&Co-T@5(qr-h)Mr0fJ8%iOQ&_$9Equ7B|zV9A89)*0B{0`CSz6za6j9#1hL(0B}9>iLD3+^B~`WFJ@?09(do;1sof1-IjBJpR8Z<rFLX}%lO#t6_E6FX9zAlhT0MbbHp7$bThDAI-90hwO8-gl6poh~E%(jOJa&Ti&2<(`sP)f{|LlwN=ZexdNCnT8FD99!qb<8MhtpC|!uMRAjA#IdMiw&0y|B;`L}^-kxFWFdDr&glt?CI}t10j)RIUAz_9!~SaNW*SvU+G>dl!PA@*9k~mjwP`P`KD&yBUGPezOGxtgUTte$xlBf(rE#xgWqJms6CDaHLZ)w@LqNQ%L#(aJSgSkpFmc17S~@ZEsh^AvLL`HR?kA`{YHk%@z+X>>O#8+h|B(D<MqGX}=@(TXqDFywm{7701!z)yW*RBgI>aEMm)=q(sL9fcVqg`#*vj*nUCvqGi?}KyMgYYG*)@kxlIv-1%6YLpNCM=X1-!u=jJogrN!j9xAW~(G;#!rlK(2NV-1&vos-V{K=(qv8CSap|%9}p&Wm*^Ok5$7kQ^k+H?3+wD%f10J%=Hv^^UYL=x2Nu5#b5!e+28*aRO)5Wz-ae7E4z%otWi^{@FH@V?ZLZ9&$6M25)y5RNe4FVp7U1o;#wO7#mbtuOzi$G*Lx2MmWKEa?($fbn=@%N!;x7S{4biiJsx_k9&-rEVU{Fa4i=UBi$O4PbB|(vNE;e$1E<?X!cJ`jk=n*5{gCgibvywAgbFRIwb$fvD5STpRRW<$^ep4ZSEX8gvs^I4(G_7y_6-(a=jw2Z3T|x*g2k3AInBxpkOo7#|oqU&gRM$+-j$VWkLD3zBP(c*rOTq4o+5W#@?_P7loYlvyh|>tv1(iRuXjS3dxWdb2o^DiCHGid&MpPK$a4ucu>W>nB6*G~g5NjE#xd77`oHGZKc4S%a}NK~N-#H$0oi1q)DsA*{g9w)|aYF>`-m4KEaEnThpcM-;%s;dCevkFtVx^FKdGE=Q9*@LvfSV1y)Z1Y&G3(W^NIT&v2jA#Um16^-UVbXdBST7y3(Z15bBf_1(i&^U>}e~Ag*5i#uplc6?JO-YEM^+B!=yr?1W87ox-qgB)Fz+{9-xiv9wt-zDKMbk$OeP?2K$xlA8M3W3HG^Nx?>fPG?BHpY49Kk=Sj)e(#TAwDxHKEhKF<Z4cSx4Nz>rn2M9MjZwtpn~qf%19lfdZtdc_@Vbp)ZBxpYp(ZJ=zs^elK#^?VzML(IVK2)06V^iQwSj#M3vmLt#HtVX{1aWANf^y3AfPeVbI|RmDun(@Ewhc1_z-Ai8<Cbs}!OK;sV3gn6ARVwz35JtA?kRus=fyywWw@K!h46v@3mn~OC}%Gv#ZtCx0GM?+{?jvV12o<DR^h4*GOuX$c51Z%5IP%{r6kaAG)U_XUU515J$#Qt?)w<fpg!|~-!fRl{(ujPpB+hvQzIO&LG4#~-mG`!0K&bs^=3B3+i>A*?oiuKA5_u+`Sia;Ux#068{Zc&`mL7;*1otz)mlVn8-?9s2pZW|Fq#M4xtTFX5c@;ayCWi#q2tA6VwS5HZu7ZTDHWg`mO4XGX|F)au|Jw{ZdFd#}=^To1|N92-3|Jq^629Sm?YGFl60jc6PGdJi6wxWbKjKcHls8;XhQuqX2pK~zIk8TPi|59f)(7n{%PWA!B%+>)e*H*$Dx+T3_T|H+gR>iF!1vDsQR87UyaOi5dsPHALrt1OZuSg&HdmIbHSutT2pm@NiIYcp%Gl}fm8_&cDrTl{4)`9qxFTvA*XFLmdC=MLj9!Vk9Gols|vVXdaz|dw|o(qB%RK4RVRmhV-bHYuoWS+;a5?s{QQX<5sRpIADdq0b+J!~;w&S{dM1#So9OfSdsm-^T_=Vb@zNIa<sciLwnjvFgoL;`37E?YETZIS937dZxh*sD1aA*^NeTq6MEfRf%Te+y&N6q?!#S~8N)5CvInq2`07{YkL8>K?_ZzKFB2oD$747LrC9U)SLw(R4g`*T&j+fIDQu@^M_b%%uu1(n@|nHX+ijMy|RR+?v$pFsY*uYtx%u?Y6)I)c7ieFhv5(_v%r6WaPPj?;4|Z<E84BCx${QVtL%2HDpF~jn!&78O-2<PGY>rO=syDVTyIUJ-i>gBbqv&X&}@XwwIRV@g579bpsK}0mxq67e%b=pJpYm?Bf@7(8^g{QZG+smEf0ws2_Q@@0x&isY)HWhGy~zxCjeX6gci^aYD<@yRTRG&=1wPio4x=H+U@>Ce|i3JByf!<wKfEM)(RjQ!&zo<W%`&-{pY>`4qk|ict^fWPtuCLZQB?Xjr285)5;&5A~`6T<i*w`JOq$jYjFzK~nJeLLfkK01zfhW=(WGNhxxs{dfF0DQy5Lp)K-#wyXbkAI=AdACHtftE-0qd|2jVG?Z?j-8vyG)-;tcvoicwa~KI^b}G3{Lg}UsK5yMs;SDj=<vwp0hO5cUXu_GQhUoz`McY#kZkgBo(>;?{I_SRUTk~X?md$MdzC^D4oZ_5{g%+=<6MSA;5KNaDyhUq1Xq3AE{n-5la@edAOarxPmGqv$pZaaWer&FMlp9>=MLLNA4Mu|LWyXj1M!JNwfHUuk)I_p}`X4l(|F@urRmC;@I`eakqlMP#0-6A)YAqct=J}7<t5Y81W&PQc!-s8wA38=^A8#4_E)5Fbf+B(le<eV9%i0JA_B??K_Q5w-phC3@eAJxWVoVo{Apr<iXJK8#escqjP5Y+2`V)|!oZOt<>yX!4EEiH2EjkupcPPS?rZVHAf4P@4N<$?mUnepo?(;Fij-0+Mhj0*NIi>RPbI`;jXE%^0eHvhU4=#K2p56LJLd_UVlm`LFZL;3qhp9_xmq6LNSmfLMg{|ZjuhCaUZnS4zo7W(oY}$K_n7~6$o#yrlWn#_%Sb|NyxD;@)Kyc>tDL$Dc;uksM8uvS4i|-tcOK>+BcA`Sme_-OXMOpoq!by0WjkTkm0v@o6{E;jyR4Zc3Scwzc(yGx}S)C;L!HLXrpB~Osfh~7a!MoW#U#dh&EXRSy32V1Cb@O=qMF0;?fy04ni}c;|;Tsu{7_To6>Q|S{8M}m|Aua|brGT_DmVU4+I#Y~<?J~MZvO-4<cFbUN=vCjJFyv4u2(7LfH5N-eD&VLo-5RwWM%)^q!~)P+HN+m|1G0Zc)fCeY;8#GfWDl&Zhdq&5kUMYjloHgbwgn@Lf_FMsO2_|HqX_b*@29FcXK0jB@`HTMG{p3sk!c42f&PpjU9%w|?z)2Z&ghO^WE&)D<Z(#UCLCpKkwCNrBBX{Cy5XanKqrdr*k9PiZT6Lk%gv!A^AwtP1hJW?@eF`{GLPnc5OHaD9EAA0(Pj<(-qsKz*4bEjF$yykugKT~S^OdY+N4Vmds&<6k7;0dQgv*<%j1%6Cw**cvJ7P3%jDFOiCg={g=#Ct<GUV-X?0`opO`I?sIR<EAm4l}h)pqjz8=tB$AJeDEKNJFP4X~Tqe!4#LsI0b!`<L5KCxkh1udW4N^vB^)gAZVPt<ldXU<?Zt+d4Gn+U)&a;JaQG)(Q2Np#!)jtodB(Ux6HQ~Y@oGGqP3Co-|vAQWOa)@bF&ox&C)4fsa-Zoy<98lA)UN(egW!25){<VB4gclyPKzO?$7kDffNIhqYMr_sRe0HZpEM&2^XL?%8mh*)1pb|p<x6DEUYt!5HtroRITz8vrYRC?PT7Kb2Y0*#Fgb^x<M1&EGfr=`$?LDPH`zK4f{t$N#=n4ovz4A&g#lZF>mjRQSb&^}El8%}J!pn26$vIU7jR{7i3XRQUBLF`9^^mCz-YyaJYcpSI^2_1IrY|I!?PJ;$60MIK9>RA+@P&U}L7scY%;xroK*Z5@4#L+`!-oX^^epL&w;Nt#+*FYL+&;<RPd)#KA95%jkCC0oJBHmO2L4<6X6dG^lV;uz=`+>yE86uns4&$n~>R!C|x(2FI+(t=GOG<6p3t>Lxs<pMf#4Te+%4*&R?Nvx%E~VHs6@|{NC8yYjn$8I`Jk5+w{Ro>R<U+)P7DsrIGnZa#aXtl9&~HH%PNCWehWc|mX&~OzLyZT<QVZwn6s2+~xJmhr`Q*i%GkiX9?qCOP(fB_OQ+dAq47Gf(ro#IK7Hx;K89X*-N1S%VtEJ@K`KG$yqS|6ov$XKm{_FwOxw%eQ00CC}IX9EC(F(TRSL5#sfJsGEOHvS1NkKy=8$O&$sp12j-e$FGK}^Gud|)|@fY{xZiiLN9HnR4HN6D$y(`%mb|6(v@RRh`Huq_N0j)VnbS;chSx3@$QSs|~686c*fzsz8Ai3wl+-2JBZ+BWF$W*kS$;63pQ2X5c-B;d&?eTgpd;_zn&;NLH@Wyc#~gYppMWuFIiASjB*ZZwo)za%GxP3WX8_X9V1P+=7@xwfM4X*8$x^pH9LUwT_$RfACUNWD<%(k!tVDUhakgka%`TmWj;9$s1!wTgt?(X$1}E<q^h!ELa>vrCjU2`{M%Zm^n#{UxZApmGs?!d(d~B^?idt_6h$8Z=1~%aYiajCtYMGjdl0x-oT0z-=acKw=>)Y_y7_-5X#RkuGU&d5)K#Ka}LK^LuEGL!q3ok__9Ez>0dSsETw{GL?mXBb!OQ$YurJj9n(~lKmFu)On5{UOHkH7H48W>*acA=-agNMxpg|+TQXsf`BV)9x>=UAe$M9%S#u+4e&HCrIF3)1~7<vx<IO6z()cxchNe6lZeO-E%@Fgx~5QY-B%o^Yf^njHIpNRVnl_oF2`jF)E`nd002VOJ7XNYA~!@NefQ?K)c%HCxznV5yCu@PDCluD4XgT0@D@%OY3mH1XI<&Sz_R%RoDIDJNXI(?H0JFJrfFR{hm93@g;5C+6YB9a3(+6yc;IXO^o%S=ilk>~RLaqu1Bd9OO&T%WcDPsiwyG9Xt0c`%35vB)Q~#5?TuVgm<M<UA)w9ml;%k!$MzVus{?dx5qouiKy)X;u-zY?Z*N~T#Q*J4qUoh=~N&4-3MlxwqwdmfN*bX3|x~U0OGM(yYryhf}e<|xe{$FY_8E6vm;df(>Y=pUq!m_Jo!D8=NPh_fT?k@{i>IXR^_PzromO@;ZJrZ6Bm6lRwgEn69Z3B12w6ARksso|69k(_|nV@=%Bk8hM!Vp}kIc*TaNXg1J^{WMZaNpTXKI3+6G^AX>?Lo}^Vb(IE0?Jk_=@C?3x=c~*dIr)^#c{M(r_L$wb}Rn7-D<iZY%;Y)<nLrxvZe{TK$+-Kl$5RT1vG&Trivc1Ib-IdA19mnMEj8ts~4T|VO+|I<P~Ta$q6!4@CNUQ^y~y7lx5B%smBi%|4N#LV5l6d=qOWq#5y)DvD$S~g$JH$1XiE{Ssy`tdan;2V}(1)&id6xn#R=+$Nq{%)4-&PZ!llqel+3aNFt|}N6ObQdMavC>-S_}q9Pz(u;skRZZ`*<2H#4vMpPX!Hzt!o<<@bgc~)IZpI00X7$Q2T5u&HyZPJ#V{*+Azo46@XivC0Uj(^1QpF*oW;#^_OL0|+V@e4Q!*v7vEPKMUiOyJX~BH%vOvC_F-xEG-it3Ou0)060Nz{%gmCVXV1!z6^=ZJ9c7bqq{xDf!b-tl?!GWutKH+p1u;fuwJXEn1&^w5hx&i1MICQUt;e2^dZ^Ls7Ud;ZKs~UOD&Wt)=vD9F--lh)g1d12AwTsur6K`#52ww&gJsnx}@4rfESyHGT~eIGY9b=@-zcq=vY;z{_>VX#GKO+eCSNf%V@*PInR!@qSWzXzJ9j$3Cf5KK5sHdRiV|DML)P&+f#_A=Rymipv2<dnsydG954XKie<|NY9oQWb~Y?y28{UHpP3kbHUEMmSc2}x^Vd8cnf&v9kM+wcPoX<49pC|b7QvB3pbS3&Oy4(5?Sqg+c3=ph0HgKhKa}WVbY_whfarhwyYC~)3tYuztY<eBqSP?wx+mimn}ORcOhnte{t9Np{3A`5Mss5SUb^RQwhdIl*9w?>kyZrMM7pGXV2Ig?qd2gT+qQJ^UM4yreZ#+am)Jz{L)rRBgF1%<IFJ@vi=7$o~P(?(t8BuF)L0qy_)~k{ql>}iH%yJJk<LfaCO;P&a&-(X9jcXK`h-%E5IM3+9#vcA~f+;9vE+eFD#G01e>r42?8@6i-mIFU`_wbZ;zB4@cH}jli3r?1a#0FoI5jFb%$_Y`hVWg0p;#{KgS3(?mOmM$$bgs{_!($tCJoLK$>FVV=AjwFF|kF_sVH4lHFx+&Z2E()PTu2x3UwTO2ma`sTbHyE7%g+LnHWZTiD6huwY+%(-B()6)w5@g4#Dg<(wE91yv7h{z@3Ef9(Qo`qSdXcBrHTZL_!<Fl1a*&TP+6#orKBZ-5@J|5s#u(>{eN%snf-+qT0lxH4JuT+Kvpw|s{K#b{EJLG3=vO&B<6MiO)yFFkpS7u$k?tj8x`zw&Y3cseL{Pan0wQv)NYuM1`>)(+H0d=+S$3gc%YsB-%WEz$-{3OKAwy}qp2E8&GcQ_-xI=hDc`QYRnOcv>Aw6w|I<2iv%VomGmnZs6|7sCknwd1mY@BwxjTwGlEnxxv8?b-xx1Aczf}*Sh|~7Ab(@^a69O5|I7C3cUgn?Siw}1atvHvqie4p~);SpXTT$Ot1>t7o+5wKDRF4hZ-C1e|FenBZ~z1Eqb_d0k2SIbN(?+F6O*5pHHBfw{ICu8Vq#zL76YwAW}%k6BR@3t^6Uk5riCP%(jg-Ro$}DyWH5x56ro|6KO(>$Oc%+KUjk#!0Imt!5Px7TYv;KHq|%?{B)r%j#Z(@HS#t+{0zfXGw3$uE{8dnvog!qnu365^I@%?p>FFUzbAwX2uUm&DXhe{+1M;t|M85FZ+q4~d2D`#^Vp0ctC(PX<uKf4_XIsO&<Q;7^clTbCwhR}rJ8=+eLki@(9k<Adby*6VsI)C@<K6QOdvK%c)c#TIVYDag1kwXL06|guqkHF#wKDzM;SCNwP*NvSk^%;lkpi?^~1e3!e){WjgM;H<Bs9l&KqhSaEHeH(Q<3pVg<c$CMw3NfU<Rk@<Hj1^$K%!5Ksg;0h!hOB~mtyrkrQp0wsdRQ?U)fm8rv$D<nWA4GOiZGjvdxF_iZ)Ev6b|C?5$aTMkIL<Z<*Y8aNcouTrY*$`NC#E@RDdPs=lzC#VX$tH^GcRsv{yfF}%#Eq>lqxKn-0Wq+{J#vjlmKCze$8%HHP>MA@iz`{?`14esqs>j5s5_765b>K+ZS_MVM`$ff}mglFTSFls0r2Lv08lX{KKhqy;M{K$jW<h{i;Ovhk_IV=|wMq3;z9K~EiA7BnQu)nd&<q<mjv8%J&-%36srrqS7&=@9uwzZtfc>O2i*27*3F+IdCIGLE=zO5pumRF50(|Mwv3gD<gK>t`XEPUyZfV-W9@=Xp%fd=8lYo~)l}!Sa_YIBW)o47=Wazn-7pc=HW9MITdV<TCb1Z{J&AF;(+qA`jvpL2trnnBd=<4K`$^n6W87<uD^CASRu-NJ5LdrG<PanGjpDbH(mgvA_zvOuZ+WYfqKJW~3OJn1Cv!n-f*b<o<W4mXc#*#o5?-l`@8_2_7aDbO_+n7_jtPvdRz_A+E37ie6fv0^_%g~VnT+tq6B&B2LGJ^j6TnQ0~(j=rfa1xBf`O*R<bzTH3;y;v^>CDK8%mML5p?RJ|Q7}>Dw7SvFvMI}AYX-fmUIniQ21bzTqvpvOgOi*9iwXqFCRY8zQRTL$wI{P9oR+!P?w)PPLShJTb|efwN)x!1!iB+kk=rZjEoFaLn2^?K9PdR0O<O}$CnL<@!^tPV8E?0C;^*-GD`LXhQaGfCNgqxbc9MxP0Gk4<1+MPf8nRgvis*G-!Vm=^b}lL*;vIOAG|%L~$8bR#_eSb*$)i=rHyMR;VTUhKupog4>ZzogSENgq(yW!2S@6LRMh;TS(b!<K^@@hY!+NOdA8(K<lA488Ir#HSlcFF}I|ht<Gf>*t0^Bdb$a#4Qn&c7WPED;%qHokcVluF>TQD@=tW;u-5&-G)=6@TAkDECI1kF0rQHypB14RnZVy1sZs!Mp?tzqzgP-XXm5%~&Sz+5o%N|{nA*~50N55WARD9%bC>eej2I2YweYWd0wwxIb+l&lvDWwzZ9YeW&X;!urM$ka!<g)-J@XjE?+txl4!rse7*D$D4D6pC2+#1hzjdF1g$s(CC&DDGRo%t0&@o!3Zbq8%msdciOjJ42rW<$u`kpmzNMT6?;hEXDr0m1H`qFQ2PFwl3jOrewP!en8}Q5@NX-5TLDlxFhCJU%JbzA&M87Cc3l5&31!Z7$hYC(`Z3}iCkYH-!ww7)f%lyP_po@!l1PPXZ0VT0dr_~gDx;7sX7v|GMuA*ZX_kd6{=u@3NR%qaVBVts6cnfP!8UmJ`lt?usEBJ;hYVy1p%23hEacll}EB)2ZA*{QVGNNWjB|aM!T)oDKj2Dg=S!XP$jcou#qX9ec~KmGn2AL_9ehuL<GWh4LfeTO5Tla;gVDVZBh=^y_NSDDNo$RUJ44CcVY1&kPCYe0#k}wf&^}L#-+K^F&dG)Kr=82!A&o*-L#8hk<&tJR>9-8bVwq_H?B{BPMphDh}Wr<$rY7!;Gh+q3la_31=2kLIKxT5I}Kbi5Z#n7Ft)u0y4Z3WwH!2J)N-NlmDw4MgVY0*z?I>?FZ1xUa?N6gi*z(WA`s58>l}uL&2b%mu88r&DgCX;_~6h-PDA?2-nJ!N3*G=uFdZ!;Yp6SJ8qmd0xKYW=VivFD9gMh=tQ>X~a?ah5g~z?l7R{8F0A5;*e`__%y`bj-W&oX+dDkp2Q_g#$N_xf{^|wKXB5~*hLb*fMgTA(+2!4*eZ$){b+c-W6{5$(s=g*-=UcSrvUdof~4Iih~3k8l(ck9179??w#tI2A%0sTT%Rbnrc3LALI<o-LJlMfd{97V*qy+>TdKo1p~g$U+<it(%h{#ZZBy7>^KgQGy-R&nHwIs}t=kjV<snxP*e6B<ZbIw%O{!Rw$uIXqzDh*j!n3`j-C4cyqpT$_l9t87k0K2~I60lZkJ!@>_tSSp3F*ASK?z2VQO5pN;x)?g%7C~SEHNt#76=ubR>u+t_BQz}~rO|Gfq<ie+U8p;rw^ccw%P8)F$yfrQ5Kib3Wm>HiS-ejiuG(TTTyvi&U6y&%}Ci_PFtRo0rLkRzxGAiB9i?j^)+ngzgmJ&x;{#L=*?Yu)-MYhb-Duuodw8|;`a)4`5mS3dcJqa^t2X->`1CGU;<s>(G_57bR)0vqZB{@*_W5~d>Gq;e}jwu9vP}TO(|56RPh8@nW9O5#b>b)^6f@%URzFB(8{4nE`WcaacE?u_`Vk1rI9+2}Iz~Gs&%7$BGVd9h*&tQ=Dl<CjOuOwkM%mGr=xZ{+!)tvU_w~DW^nY%JtclqhrC)noj176c+xAtlpUVzYLa4MSs7;`DN<gqB3zC*c6G;|s#ES1YWi1-4j@L}?olv`#tvxuP`{Pwa}$?Olt_!GsbTkl*9u{JOa4YLC9c*HUwXX0J_FgZoby!ab>8j^4}uF&KinkTipEZd7?M<Hd@Zv;D<<1n7Qb_<h{4zPrFI@su9Hg$<kv0k3FawW3`*r`aedJf@<*S|`Hj~O|wFM-FbiQ4NtJ|Z*sd@V%o*(U73-dl*qj~FsN)p3L;FJ9O9t?Ur@B5o2j$5&XOXSWk=1O}T;)q5p#L*5zJMkKN%i7nK=I^F&ZRfNRgAE})v>8%w-0}s5J<}N#`(0gmqel!Kf@N>y2O9m^cMz7JIq_%^l?0cE;kTZ`^iC)HWJ)q2U6lE6GA+!l`uvk#icZ%vDg*q-@1akERs?&4R>{G+TmO=8@gPv-q$@bBUV%XrDRb^1XwK$!~&<N2N%IcHYB1>xX|A2s5usI=<9CN?M8uMlk${(rb(MR5b)A`C{mVnaw_Hq$Drf=+ADP-6lR5J?S5KM-+;8ExQYKF#WB{b?NI3a-Y)g4omQwCR5f#gn@-=3mylq3JTCjWktaYgz%bHSj)w27h8L~xSukcx3ElY4KlBsSboc}N<QokZ|&uE9Z7ZYw)5Hq%+4O~U$nY#Y}|>qtw4qJaP~9+j!^XG$=DO=4C4AYwI3B_%bHN~a=He2g`owAa?S=yV(CQmAe!=dE=<LoZQE)Qi@EL3q>_|1{X1KF?11{15^QD&#hAf)mpO@+B^Qe<{Gh$kSK#jkxDX?tDchvsEw)L>!k9QkO-1q*5V3VVLUd(KnhkP_e^{4>rUOj45^o`xnbgD~uYECeNg%TO5otd@j2XR)jtm|HeO@L6L05W1t7#lapYVAPEdId&re=uMrP02f%qGQq=Qgqme_n9%t>)o~{Gc9tFGc=ZtW@ZVr_%{d8waFG$}Ut4())R}inI?@*zh)PEA;97i5`gH4@%LEYweI?l#`*othnrWp6ivj=8fJ%F^5gJ0?eAJ|wJeW#S2WZ~4jIwY6YSzcZXr9L@tA8gh6C<e)LI?`jAeSd0!q9?E+_#W>nhT4Pv8~~GFh4XJ`nm_>@w8`J8!yFYK(pSI*7ilR{jMqp+6J5mIF7(59d(-`hO$vOH+xQMzrArKg;3dK|@8F0|()0aN97V~J8pyur+;#DQw^(qIQ9BGu1;XVGRVy4FnfHZ0AC{uQM=<$AQz}kiT#{``!XUYWLVrdJgRSNKtP8TnS%R!VyJi@%-#9-jnSIw*(vI5%X8tBB=AVEk>wMHiq?9(~V0(uz{q_5GLR>D)1VWz8N)Wed=k<|SOEqRJJE_l-*uxS$y>4``ryi%F#<OB(pcynut~Y}<6u0P*MWWm?2b^W#qX)AH(Kcv*irme|+N;>lSZ*ehfd`oBT+p_m+++0EFFzf5{Xbvb_N3uqstr=JX;U1X7OXQbJnGOZ%p8y1<A}E6NH5}NARzkL!Wv|QvR(er!Sc??_}j1>#45M}y(hPV03<K76g;vsLu*YQ(9yCmX+`IFJRvn&@zj%FQM`}9G&p9~fa&VRMsdELW~6M+Fmz)N6nR$E(D!3j>RiaAs5n1XP8KV696qRqc$*@13=>bGm^PX5e~BM8iol(hZtLVofV>ZlLn<OEj)bkUij~&)5jO$n@@`^h>fWaR>#X3yl1Y3lQ5GYbPSPEgdHqSVg<?E!wKPtOZxl7-xqO!$ks8bo&w$nNbfFJAX+zt2h6y<fAM^N{-*?WsSV^USp3l`33;nKCu;)(RwHa)L=mdf%c?Bm6wm1JkG1wVeArx-T6Vv7nK=tU<g$MD!<u{KPu#in4<w2ka7ekXF|EHP-s#w-Sv#Aum2>!SZ$bdD&g(&K0D+K1(m(0+=-2#A|Gq)?;*mB!}UZYZ{btKPtCbA$=Fy*I(oWM|3*A4A=)rwd<z!Zykbbv+sF9t$aIV(461{6qiL2H_(@(!}d401QVx>a(Sw>)-+RjhwtNRFZfU;>a3*pXw3$=@4SVzpoN5`PJIubO}#F;yxSAsCz!P74{#!6CZp&WSb<e&*s&*cbQw?Y?cu*B?-CcdG565xs?2$QzH^faN0U(7H(T@(A;}z6vCtk^OUeEN>HxT(jKtin8OnL32~vkaes)j6r3me%AtGoYYTm+6b(WYT^7u35Qr=g$CNE1<xqGyMs-@2I5k$U$64Pp+;1-_j-|oxsI*pGox`(jI(aYLqx6NU<eQHS$3hJ_?HN<J80B%Q64{^UE(BNj#aFdQ0lM!#SU?hW@1RM8hQ*j*txL{Lj}oa0-aVLcmgoSqwh3&qqW~v|5>ZAqgf(r(e~-_RZvbLqc37OHbaOh)>t;}pvDlm8Mb)tj;qLGCM=`Nr7O>e{n)3HHZy&yI~EY)i+h=_27+)m>uCRNqIA3EKCE>zkKSThSo88qn4q%<XCQ{AQ?Lq1Nz?K6DjW-^AS=inI}w+v56P8&V@QIS&IF3sIt={qMR0s1_1G*saMD%i(SsZ~aVYN>S$r^|93?dxUZg3Mw2QG1&#e@Y;ng$WNa5sScFmOpApAtLRr4XK>gGTE>ego)%z=Z8y;-QNMJr<S6G6_9vaLRw|Bu%a6&QogZS#-#>CE!v*O-a^6P0IQ=0|JQy?73cpvYwA6$(I=l}g9aWPtP5EI@QtcB55!w<BsW^l$j|>I<}S+<^&N_^Iy95G~WNe;dNap~oiQO{pfQpwA4Hp%$5=|J#m1d#gv$*p4ENly>zU(vQd}{4VNLmEY*SXbyWBFEiRxXhe3~;Yy=;<k#n$rcG#(gPw$>ma2`s!cp#_h*r1ACEa{m${X(dMpD>du&GEYXr-d6>G_=(iHvaclf^Ux0jS;v<<q*y;&u42MS0H``NGtDm9pAP!Nmz+gbaD?j92F#33x6lsdlEbH@J};<R1FKP2!6-A&}w7$lS;|uY+zO?0P9JH^?E=lxnSgVTlhUT4P}A0B+(s$b0K(x#jiXgdTv-z=tm0O_7vQ_WE!m1LcL`=}x?oL`zNWAFlBaerXXQl$~;iYKu}Rz}hHE1!MObOs}LlNw)J-SqnmxK07B~wlyWwIP0D1c;dMrT(757?{mts_^#<bVTWCx6#5xnyd90QZ*D-Vax=cp)S7X*bA;Q@Sr}5$EW($Ip>=!+q$R~>gng2&AO);sVzRfr5lEJ5O5aMKVs}bEI-^Q-X>l)y?7g{_lGC;}@^Q8igOg%yC&iuTBy#)Y3<o_2?6kUJbI??{+%~FhARkE)q4(%Y$R0IrSCFI5e(gs%l%zP%CaJn7N_o~@1q{p%${Ac6`9jev#}HxdgFS6OJiFr-3aDpJei|MO`fz-H2)9k)S3n14G>!urS5jdV@XysH2jx#rDTqa0Ya{=hr3UAK7#9TA+G)LRAPHE6ihN(d$GSi~7egcdrdmJf)anw%79cSKZ~JuPrv@V>C5sbR))#j6B+oEZ1I)F6=S7MBV~bhVFKrA`NUbsfb;r0F6VV@g35E8rTp9BuecY6P=p2gE1%=xzut(G&6JndOp%y_t)oduavFDJLScp>t7~w?#j^SaFk);B)ShjM{aLTOhP!7-zvIYUwt_;73GI2n|Z}sq2?SjsPnp1XE$CUS3jcI$n?RAIss??;gz(ikKaaJbh6-)yfO9@d(OfM77^;8^+#a2mmn@!p$>9~2C?tUO`tvU*#K-B0dpqEzkMBq0vlIV$_fdc6gas4J?a2V|!<2k)kdpHe05&i+yyHa}Gdz`TSmBU`jlW+k=rkgjpvMbd`1xO1HgJ!Jx5_)z8wO~(@@sUaYX;EB{HyiC3uj5B|KzRPzeqpzOf;~UFr;%YZ!H=73DnPtPJG6lK(GHpn1cVk3Z(v0p=AAB+$~tU$DOTy21e}i8kUUvpt);mJEqC?HNoxJvS(gSmG21{tOMOQuwmx6W1LXezx}WqMKM-rEIsiZs0KnZi^pwB82t|Nt5osgI2%rw{7^p<vD2@(Mi`#knoQPe2o7h}sk}0K>Qf^Z*u1ypG03twDl>xB<xdG~{y33pJU-SJ!ju8gP;+za7X4pSp|9y3SZwew3^bZGfz$#hEt)woi=dY$K_lp<j@t-n$z0MB({lQd-3L+xwY@(+9aze+jHP^xCx%w_m6+rqxWkqm-<rHGoe>9jxhDEmMrTrl*Tz6;JT~_ZfWqu$eFo&%3;Y5kQR35{w?fSX5YxkCW->=UKSWt0dmWfeyzw+F|=c~^fTvc9o6h;}T_tYWt5Fz=3`IqV1{G9vRzH|34=R*j>{i;pp0}(;Ni5ATWU0Uq#bsw@bEB|}HeO7NZ(aG5Iz3Tqo3p4xG^ReoPG}6H6rL)Phj01O347xww?e2HqoO{)MR_2aWs>9?CD^2V~h|u}C1zx`4yK@fRzvrvYQp`hj$$TK9GA8-b?Edtnwtd-hv%zoL@0-<CU!%G^4^=m3I9TVw6H_bNZks-JPj#E{^*dcb7N8P)bPXMdmB<^P_rHG6^ZEHxUd#7)wEUpM#57UDqTG))D?5MB2fN*EzeM%F)u$s7vy3OAV^Iu)&s_l>AZ2y>uhMj4L-!o?*B@Nr$`j#<L_FYh;6Jdu=bA$Ax3H{R?XMUDQ(QWgPk#kM*UA1CXX%IaLUUvcf5quI#EA)icIn<!A<|T1V(q?)*h7|yn2#pi^I(<?({!>=^!&o-)b~^S$S1;rLBKMb=+Jq6&TwG|=_K+9UxniGxoA2M5IPm**H*Xm&PZDh691d;>!3>Ht*kiMCPEXraDy+MD@$d=x>&E~80OU+)V%W2h+L9uuMX1kl@~~5Z9?{HdzCElEv)@Cf7xY2xICn5=6^EmeG;e}yJS2Nl?JP*qd0fzT=gOB?uG7kh($(+$Yd&2IJFQA2k#{^_n@b*0Fhrz&=%2<hB!1Kod#2R5b-oWhHzW|U3Vs`awt@qu<o+ctB%EzYH`WUzP|bH+{yjy?{RY0R*@oZu*?&oYq=zRu3ewA`e(jIa~xpoT>T+Th9SRB-FI7aK^d9&@b4qMutjlx>KyxXuC){)Xuzus`?wc~wMBUh`T4PHb^P|R>;4A<+L)lyI8+x+oS=vsNMTi&p3dF5Cc9G)mkeaGXu&+OBgCWz5*Q{7xI$MXlUD-+jO18Xt56|fV`C#^BO`G%$rT!rBCHU@h*ScBJV4Ju{ZRq=<9UBbP9K>1{&RJZ`8n-M0(0A8LBthzPWbHa{khfNl><ye^!%}0hW^f0vL^FlI1w0<2;=*oe_5Y5Zoc}?6$XPfwYcS7?B=?SotyhQ-AZ%uT!9wH?f=i+RN2?9R+~-Sh}~9*>qAXmOBo`z)xgqq6Y{nd@*ZL$9tWCEdPqJ#J~lo+tPktM{jYX~DL_h?d<wk1-wvDiwo`xK*1|}0fr0u!XdsAAAnfz8L=)IT$Yg?6R=f(Y_;#UC1-oSKb-TX5$sjA3A5C-q@@k(~UhRq%8wz1eJow!Y2!$H9=JtGjFr(>sVCOT1-r~R#k$tL4vv8rRTZ?|oFwOsiYDFrXEH)e`K4>B;8_o61s9sqjRCeuj-SBu7w(-OV-uB*29TY?yv9Z)-k(l{(957D1zUF1q$O0=^Tt|`kWH|32gqG^aqHeqLu8EmenC-qXjY;mu{+>dR3=h(2BhoNWUxn3!CyUtVI)&S%QOD@x!yJMp)6ryJyZt%l<9t(}0~aj7z&dBiQ%P=%P{fH#>|~XUkm$9azVqw)M9&7}&0@p@h)l-_7|emC!`F4mG7leqr<qIK<U@#DPx-=0a-p4EWa4c^_3*)D+(J~I%<@Vx@c>bMAh3y529Xa$rTn>MHh!tH3nsIIh@4JEw_1IhD^U#%QRr%R?R6)}kvb^6VlNPm<^7kf+59pgyK9E)p2BpFITLQf-1f&nGau%<u2On8SM~kFW#I3*>`qnn^lk=mjv?g=xtgRQm725*%A_HcGFeDW4J4FmbX^0KtWie8C}V((c3q{5t6}6Jp=45g8LlhUP#Bb}T_p=7bzLZnfa{{7Igr%oT978u6a&VEl28~XdokfjQzi<cFicF7wi+5Z)oXweLj#Gb1%=_#Y`893s8u1WCkqsvoG1W{_PR7m7m{Y$NOeq79Sx|C3Ccn<QBD$(1xqwJQBWe+Iz^e{Xef>*Y6qkmP@pD3F^B+=U}YND1qld9>PlU-2B-^lA)2HbP!m)tWm!;A6jBWniSulL5+H-pEJz(Ci<k{A$^ar56Y1m#Xc_GyW4Mq+6+j#bGzO1|tW?T`3DPKCRRtAD;6MZs3Mdf-u1s<fpvf{#m0>I|p+p-bj*A3}9v6s#$5WAMBy>&>NFApDAS6sU1t6)=WD+VeOp6Jqw6SidDRcq=1OU^L04y2|N5c}CRFzUKALPUflE}}d6v>j}7)ct16o45K7yxJp1VIo0_UO(77qwGEYVl>@!H*zT2%n^_15|UU16lqT#WhpoH6hdY97LO1m*TVWjr3*Sd<q^N-j*L{(O!WPLM$`;y(kcGZ-+?Ox6XG8a8EIm@_=eXrMemE{`^8wv&+VeT+i3dQb<MXi&}TCi!v<=OpEFzJ9U<kjdYaSS&)W>lV)VVjKcg{n>3eX$Wg@2U{JiFo@OCmVz^5HT?d*U2HK{|3jE1_y|3{I-hIJWA}j{y)Zr6X%P6my-y)Rq?K5Z__N(<wb6k#3`!}ITQKG0k(+oDQT7L{=jy5t|XgAE?Qn6`X&70V5)wsa7<(_Iq61m*=vOV^zjQXzPZ12xuS3n)9i<mEqVONzvS2wv>EfXS<AW=s)ei0jPS83J$_aM(Ik0K3tU=iuK%Z5$oPd_<TyJ+Jo-^HV&6X&Ek3)p4-*Z5o_0+PUK)V?(t<DR5V*I^=hNjo&m4zezJzM+l+4@6EY*zuyrIsKO@#FvbYpZM(X9^8en<=8?%vhS^@3g5DH6VZ$O$k7In*CKw2U7V8m{5Alh#tuk}Weth)l3Tt`HRwZw|6g??6oEc#;H3#_)Mai~eA?|4IEPK?#UOP+#-SG2s_bK>bw@%mt#1||^rMgsB{4kvUDbRzP~hR8Z2O87ltwbeX}9rpl(qK%{1jL_c>~)aN-3y~Nl~nk4Ql;_4oIu+NGbF~=A5V&i02OhfUHxi-28Z3e4|gEG^Dr9Cr((bH!%H7dQ1uP{xgpWf4i};#hynK<`m-}NUp1{#mr@ll%y~w?&Tx}1M7UW8wCuh_VOjQNcJnoR4!fs6TX=?8{d}#**EDNUh;Po9JV<_-wKO&r(qzK-AjJTtwbQu--h@{Ia?>rx<}7WP-)YF0Sw#v^j=T+lD9by)(2sOWFb6bg0~wuW3(*d>h>94AiO$w2fvL*S6L|p54<+^&>VS9FzXvR-1K$Mm};kwH&Z5?A@}}2W?xp8G3l#d!^$RsC?ep&xKR9CO-yBMVRrHGQwb<x0Dg&OMD|UY(9S)Ep=tDQK%a%8#v9v1W$H%toXDtIT6h##TFYNE%nxL(<N%7llLFN$KBuvZY$n7Ql|#)+h${s*aPw_NgQoX=y?D8Q?-__~kvKK@AqBVUe>hLTP;_XVp(I)uBP(gGlb-z5yrkBXT&L-!0Saoq*}6tOvFb7DdX-y>SA^T!Sb7sJ?L-O8Vn03sL`l`tO{io{)=T}vfNjc(C?F37lE)GJ9QFGKP8D`_mYvmZ?@+7h8`<8Gk`fSlu40Zdg6xzRT_zlf!kHsVYi`S2bvlpGjl<=_a7zkkLwy>TQ!<DZ{*9e+LDo<|<*#?cVE?cAjhHQ-nGA2LO_%B}UwEQISB;0gm4pn&FcQt^o9r0sj;yH}V1p2lCTkhS9dty>TeoJkFLJN|qdTr0i7W}!<TkMg5fe<_X|1?F2lG2~g3;1-7&5`QyB5$`n>T}pijdJIZ#ubUTbcpe{<SEhsSbM;*OAeIm@?+_qmIG5bZO~+Ab=QCA!mJ#A#1sY)|?JD1=u5H;&L)1nH%uQGd-Cke^7oxpz=FwYXUQj8Nu{2U{2n!qUyky3btWzX)a*ajW88akLr#ILbO>nOG#`LKP%6=bbNlY%A6e$Fl-|EMj@mYB0o{dpf<L=jL%=CPOH@BlV^UbmsX$^m0_>}MqU-v_e2e4_yR*>X`U2AzPJk#^&k#GJq9q@N?-R}Z_wn$KWmKoTWS*qJ^=S#8F5=MUx(iLRhA9^?}hMLj+aN>XYYQsfdFC*-tK!ZJ5XV)))kk?@hn1uuCgXNfSS#KZ+8!_<dRh0_hWi#CaeV01xTF7N+r{I6f5g#mZU7#vJcod+c^14s*xqtOf;{IZQ{&<!g3vlutRssaANEM&~W`~-SQ4RTf_X@WY8Dyl9N_%0^21jtYnX+yrK(7hyYZaBhbQ&bPIhx?+fATjEa?P6^u-H1(!~%?b_5NRIdUj?z&!rwXv0PA5>F17h=e{97FA5feQD%)p*3$mlf+0O`A!@1np`)r{@+J4n3`%dqS#h2oXJTKczV*njngZLy=V97G(z-F$7BBOJq~0qC#<iX>-mxB*3r`@u^T#fvjWPM&HD|BrXVe<kH)2!J}rTFpbpXi+3PB399&~Q4>XjJu}YU#2&?PXNqr|B*pQjEvPP==7-f>f(T}8Q601vV@{G8{==eZbef^%8zikBM51Fp)oXqWWoJ7fJ5v!tl}Okpm9R-mDUE~C6nyo6=)@FoS0vQs<J)zdOeZwZl&fhe*I<&7bfBp8LF=)X(V**kbPlN}qwhFq5HnypszKHjzoh(fG6*|>NNtOxL&sM4LWE|E)@X_%<4EU{R8&-q8McsInuZsm+}=c(nMyazkBtigJwU{UvVv~c5ze1}unZBZM9O?t&^?B?<;kjy#Gwj1m27`s+*Z99IAh3MT%Y$FPON28OilWaS!FKMU!<~qy_^m>)&Y+8NDho8@;l|_dbaz}Ag3xuqFaW)U7~Ea*X*<^Rb34nuMEUFU)RZ$Yx5RU^3Qq0MvH#q!dQ3@soC<K=02|3tpcF1?2wtutTNWvn&N*soFBB^)zA^Q=>3=J7+r$7+_&5O;r?&!-~{&84rKxi=NEZg07MlxOYKhv*sSvHu|{*e6Z@r6Yh-b4;k6)(3<pyT6<M+3oWLA^3<E!1L1nR%L3eEY*5o3%Ml)P2n{>jqkRYJB_JjbK4gxrfv$g<QIXN-uXghYlz*Bj7x~9x@;2+|k-;p1*1W<>MIN+wSFvt!pl{i!B1W<tumRnfNF4JLZs7KDAw&5%boAW<ECDmyz$h-#!JMts)R;=;}aphIT;U|?x3w$#f*E>0e`-u^5n8B-(D!s@6V_ijcPjye@Uu@f8qOlH#5eGK<0&{%Xf4^b;bKsWYz??OR(;r4Yb5@utpG3-PH-5fFxhvOTZ(FGK_hS$f@Lq5R_GoQ+$csflNftc=SUg9{{y7z@Ov_m4QYViB0%Bv5J-kT3LHoe<e(LYo17k5xU)w5h(H30=O&b&O1a%%21o-?Hy$DLi*`17zV$uXk?{XR+p~D*WTs!pAz^d7i(0IW+0o5}?b<o=6(Gq2W(j8sXn>_Gz^W!@)-`yL<ioEf<QMw?gkQ=|FQ(kQV2Trb9O+KyhS`w=9%DPq`V`{mqNvEvugWW05CZWl~iNEnnIT7=Mt@ArlJh!xRJ~MD&XBccwJX0jXSMJS>_8R$UWNr;;o{`Y8kW=ed-W&qU<#M6+&|%78=`5}yJtF5sr`R_?hvS4_^PEH2-n($I?cCF+I9D~D4+azlOU}n|(D=XdW5zPEC}*)j5#Q;<1>8B~k!L}3h0r*;<=V@s@49EnlXVE_to7?)K5Ee`iH!sMncr3JBe7u=>W2~)LvgSJAUEmOAxE0Sn>b;a!cp}Z^ysi~T9<`q=LJq7Szp=}5ZJRoNHGtlCd82Xhy$9ha^s>lJ-68=d!6Bm<rx6}xGjoST6&bTLI!@Vk0iB~Fx?8Lefgch7rh1M=W0>pV<48?u22jo6e0C&$JJvy1Wc6ja6U?Ngg4Muy*+ceIKmmxpWz><@sO-?;o@T(rTM;;hI--1rhddTQWzl~(lvm-gZM$zK7qi3<#?`;5n$lA;RHRN!~y=zvV0x*bMyLXP`Q@=l-aXf9Y2((&u5LEmRjIMLGlX+#CUCSIS}iThFfqJ0HFh+Oe0N!c3=||CgFhkWp7Z;$B=tiyCc4eV37%&r~n>s*<juhoR}{|IK8Fte#Nz7!CoQxA;J~^U_j>B`9R3ULSP%0Ajqr(&xj17L0jWMl=n6_X*c^Ep}isyDBK^cAd)nv)Qk*pZox?J@%%TCT$%F`)Xa-h?sVc+!OOqjB`5o#hV5b&PUz1T3q@pRh-6V3;8YtCa5X=<lS@uky)*2Ft^;_0>96_D?lnjD*kbzQi78S~a%utBodvV>jt)*&{l}ETn78_Gqe10d=h$)}J=B~pG8TH2SR{NC7IsM^Kd`W>k%{GJ08NQ*@ok0FFQnx+_2lZg@&Uw?Y3MWfgfV&;?C?ML0HmDFCmev+nNW3N#Qt+Ec5*%TY{4k<pjksuD*vsIsNHEB7;UW@B%tRexgVe9j-HQ*0HwR&XK0B@Ii_NGO*2G8)&XW;$IyS;wDtR5XeW{q;Caz+7F~B#S%2lKXEoR)Tpr~)idE{3)%sVHAK=<R_mpnSAx!dOLX8wMbk*7w;GdYgZ~}_#`E^RWUFg#R8oLg(ffi~3{m?xQK{Oyw?C_w4QK6OiQ2Mbnc_bULoZh)qLbJ+LjGo-o>s%4s9YfeR3}d!8Y5C#x+`{dhatmUu0+%V#;2#sl?}@S7qk&432{Yrbcp-svH=;}T9v8y5)ne(?e$#5A0-s!W60pM>P9mm3dp|0&OiUH>P51FiM!hghli-6s5iRH8J}g|_=cf&dSCkyq=e^!&-I4)ru}9m2jR8(G-K+~@1DSt!X_jgfTph1YL^XNlgW3OBjSJ3EwTfgiwqntiXx7R4uM(8Ca%nci?jOLE#Mjv))RNgwCG6v{D?5u*P{yX8B$(!?>JSIpDmJ&(@|Zzzj(8jt0xlqR)hIdLP{=;j52bI2K*^dkhu1r|B&(&wNo}gS=}yO-PUqQ_>^`FXAF7UJd8>+}a%;sE*WbEX7KYLOTa$<4S!h5eMMIlhLxi$W6M`&YuuvRtmv4G9fF@7zi7A$vHHW%2QzGOAq=JAnUdRxck%jvSnEG=_`|SRbtt#`3!cb1Nq8Hv5?5L)<9tgm8Nb`D87<H@cIObim8s!kqyD?b-P^pc<GCDi%s2rS5OA;V|St3!e4D~-{crsC{CV!Kh6vhC1gAUqsYvsgn)$c7s^fO<((jxyS56g4IA7AdTKf2M|EMLP1nEqa*<H_LMZ2N<OBH~B!C7zf|IFt{NQ-ON#KNRwBOoFp<jTj181x0$1)4h_E=uc<UzB<4CV@^FpwEXjiriG{~Fet(pU@1ndkjUvdOgU67>xCj^>Y0L3IVdIckiA2*Nqvy@(0ie@1S!=;G%+@0z9Fg?+YtDpQ?R?$6>>V0*T93IJ(&~((*C@;87$<2YSWlpIeE-sje}LN_hf!<$?QnH<Z9@-ELx%i)INBe`hHsIPGVv9dneOuis6vk=cP*QYXXaXL8;rmWrRupUfHC)amKav11CU#k-=Cyy}ik!S$Sr&fedSpEw}WaWrnRuHIVx&M9(r^d8vE=&@?~Wj4yUBM%&HFiL0pQp@DN5Rz{*Tj90*)-Jq|w$cR6lG2^}@_{`xV#dE%_)t61tuuLGfGc#Y^`qKdLh0{gvFNm4Q6_a;z<S}b{?;k@4@Gz_2V^6DQ+)oUYoJA$uLsFbgTn->Pu7(=2GSx&l|BA{fHWnaSV4~7?Qx%D$<NTpKHdQN~>h%vu)#L&J?v6wv(Nyh}U)4uSf_0kk1AK#nGJ_Hk1?CS}WSS;)2@{&)0bkQrRb3wgsF)3_xFPiz1yDyj2jf~0FJfzz7-)PVA!u<^#y;6Z%GLu5<h&rYt~oiwLw;<Ci9LQa(m24_3#ckq1@+@s01dh*GAagI;K;LI98Ll0s>F_8qqG57mb~N5C)&Sfv-I*h)wH+nN2i=1LhSn)6S=V4J;pSJymMqP;Oeu#n}y{1z<Sq_FYah?0|)kyI;UO)T!_yz$@bcCyUsfQAuJWLr@2R%?aD|2@tL{yiPkN)FwRZxh>>cPe}TwpDbKYL|LO#95nIn$<UEjH`-7BktI;2_H1u8U)bQgA#oE1vIPix|n+E%{+wc~Ki`U_siTEy0I0Gh!y=dr~#MKGj<3Witvh!XYYi1#o0U-farO?fwhmCHO40A>PcjuO_r_W^Ld9yJP^!crSQCk5~RjRYK>(XmdB&@DJ0_Z@2qUvNr7gyq9DyPR#dOFq?IJ|!bfl<v`5{<O<h%rl!B9~l;;fS0cqFJ5d+|Pjmlmh>0p>CdcJsdDv54A7GNr&yjqha_XQ>8Zafkv39^OjKq@|`vO?)NYL0Az)x6nq$SNkVx3{*u1cPV;zUAb$%Kwj_1a87=(-pLrDY;^`^KayJvkOx<@Ka%Dn7vg3>|bEbZ!sw=aiW|d<#?-Ae@lI$xjgOvim%LWeE*_rPW8mQ?(>`NXRS!zUth5A;NP-|2X|7q+KKzmJ0B$JhMapF(-aWk98^l}n*POw{c?^~P9aAuPeiEifmiT0oR=zo3(l4cX5I%tk-`aE4<n;Wp2u)ItY3?*U9DTE^L86DHeu&EY^AE)ITmk8I{U`BlH5*aze8wc;o(ARCh=S?JR=GqnW@D3-MH(P0<ffl0<#QCS*5h@7h^3IrySV@#7dh<C&b%Mi}c0D@Iae5Qn(SB!T4$0xIOcj5e3MU=+HVDdv<;vYH_rj*%<$DTys<}o-DdHU}>bG6ojyQ6Gw^fpgA%5^U?$k%6@_X~*fqKyBfEeXJhlarDo6{H?5m2?kZ3KRDd0c;_-8(w#3FAg=e=R~p)4Y^n!L9nER3_6*gSoa3`h+Q3$xHbH&U8*8zp&h`=p95~cYp|9?ic&dt5q=c_aAZ;>V4fdO_VFIq$M`?`nTb(3Xa+1dli@7mdfy|mUw9ItJm-#js<IQ7{)LJ&|b|)3?rV!UpmX|G3}<*EgM^h2}uix@u8^xfFWvRxO=>bMq$@9G$-B^X#9B*2O%`mJ9zc$fn5<7)X2~#)?NU}O_EgERwsE>T~5q1R?au!Apf8jG*!*`Fy50H{!Cjp=O8P)Xo^9_ZHES;N;m9k|0_L^Rl0K^o3kBg95#hjTCNqA&2vd#NdswBuY_WH%ZCLQnL{129dHEWZKPwlGWm}B4EUG1Up2KA&$D47&L2cCJpAvEzl?wm0%yy{B8AI}&2$M1EU+ceeJp)W$Ili=qJ@~Li{X>|gP3mIzRhNvcJx)~(jV;wPRr7*(%42UUhg_Sa>t<>8V#`}hG_?{vq?|AedB?D4iiYZnIE9B58g8Dd|0w-5UV?dNQTU{X&Xk^hG&AVr`f>gJ`xwvO2c)j@eaoLi3xRU7eUNd%MzsklNC2-a?GX-$NF!&m09n@z1cuy^F56x3=Xvt2MT0~a3Dj5QDiJ9gH)>lO3h^XbLI4~Id|WhTk~|L+I5yV=)#(5&s4qP44>F)!kR=m1fXT?tPs5LN#Lr^kA(<M@M=;6dz&jG%;8<}7FT#x6xF-da^bG7jcH1Nacuy|vdC_|3Oc7K^+f?C`Rhsnz8`V8qB5OH=&S!Q<JEeHW+jVPoVV7hv_NSFCaCvS{Fm7(UjAeg!NZT^dgyIl%MLWrN(CmKtFKTb7`}E$Y-P&Ml%_8JlWqdaLY<*tSSi6BoC5M~pV)@<fYrDr5eUj{XMrAt?UR>%@*do^MIi7aPURl6qw%b(rNJhf4^&9SkBYvCyQ$UW=?(eoTv7Tg0Bf2*dMPC3pjV|&<mpAARz_|02<3T|1-Vw-wWDKDQldn~g7<@kh;R9H8?N>$R<7*DRr->Y#TwnVY9hK~%IFm}>xWv68UnmuhzR3)^?V^AkbYM#qq&1Xx}^ap0vsH~J-^p#QaACV5Xw9Tl<`>YsMcHr%hm%+HmVu<1KNuQQfUY9;olBG0SXlUy|0u_{j?}st#N?`h)8R)C52VLrc_<@ni6!fi#VSPal9Ex-?qwGQN^kbYHJi(4f!dxUbv(OCLI?`5EwFf0kr`v<0^HFM`eAv*vz3)5dnIEKMYYdaRDoU=0z)6MS-@U#oHRbp$(O@bk$nFd`_k(r^P5tQdnpYgy3=q&;=@YlZ<zMI)NF6<}RitTa9s!#)8`HNtl<?nbmQ6(<S<yUgZe;bgcW$EBX=Z#3RzhXt&|1w<|bo)y(sLHFElj>WR|Qm;8w#t>Og4LPx-P<u7mgt*Hmr$j>KIfpL|a6lX{xP61DsmgMVA)M5mb3G^eEay@M3+z_UjH%LrXM`rR`zp)~4uq{YNZ?PR71eW$CU;^N^|Nq(>>bd~SE$hT|&eXPkv4Eu8!9u3wPn54QS=!a3>@>@o^0EW7^G$JqmV+Hc?!Im5*~OYvj!C;@PVQ@)5e8qht(5y46r|KpmIqzy*>~uRhFS-JqOoz<>_z1)TeD3IEPep$NSp{8uqVp_zyjj{uB8wpK@1Ku$t06Z$?t807Di8#0DAy>03R*F`G`n`{32MHAZdS2x;#<nZIEgA-1V?nQY6gs6?u??G{WJf_ea9OD52A`m_cDo%2oeKF{F0Nb;ybz)-JT{ck7@K#(jCjMrD*y@)-D`OURuVti8LpT0EiMDXAD|Ppj!?a{z!8Kv2NIK?ocI>_p%o0AZ+bAW7jcU?zlvfP(_z;6NA?5Mls>1qvDjtt+%YRqCT%>5r6B@+HU2>Lb>>9eIn4e8}b-$@K`QpQ<~qjNA4jF-=^`d-|m4Xi<E3GflH_9xSe-C+f<~d1tDBS`TC9L;9ID%#|q4lE%Xe^TUY7%BnE8`Gf9YoLDhs5e%A+q13U;8fBpTQc}ceD{_0<?n0HP$DNVRz55}}`vxbZXP)^xoKDv%t@ut|dp34CGE$7Wk-ilcr=(3@NaM%{YjlIFioFS;(8C7#a+7bpwM#+QU$wpP{QFMco}@S$TPLsIKgcgL3M`D(#bP^^FMqro9bdnw^thCkbAn#6eZ|TnQBRz^`&x{6O!Z22lo&+BKoumz$A+*C_UjGuhN_xGBna|y$qygneoR~=>dyTp5oL`Sr|S+y>hdEwSzGy&;7w9|-ikIP#1TTO`a<^{?}THttSl~m{z(o`JGmzRL!K#bcSCyF$!M)qZjy5IrDr>c-&%{$y672F_}+wJ)@L0znj43;sN*`mOC5vq2w=d;e58hP7PZX*)6f!1@DkF2kr|m05tB3-*3dlxScydq5^`_cD7xaI?xn>KA-Sbs5T+ZcvbnsKb$d;qtJ}%=iG7}Ob0^5z*4vQ%0JV(QZv~KYk)#F-8Zx7ksV1Yh0ALiSe=Ga*e08_8HrpYq(e4r;MQ*~&Zdod4aE1#s{Lf6TW*r+pGOy$V=v1X(-!J!9Agw+1JdD6Ix<nWSwuZ-Pa%ft3*c|-HkS&QZS;fHsc^`&H7}5r?jUF2|iG7#Sxq^}|m>MTkTwS>yBjNqC?L|Mg=Q+j#9Na#!>m9bWdM7})NB97UAfcy#q+$E@UMSPpBg4=j6L!^YVhH>`3=3ZW0Dwf|oV2-Y(Cq#}%R}(~KdZ4^7U$m<w1w?LI}(OUdlPUHrTGLnKGg5ZLO<-R0}6$x$`ghnVZxd~h?IBM#P29*Rr7&do>jR}V1aOl<JI6v<Sf^lme9rB-Z*rW3b6kBcH!0_!~|LRVPnWbhvDGehVik+1jn)a#<!B;YjDUuHi!U*bikcgF%`zgu?b5Oeh%3BeH&gx`SmGcd}ktx4}^$#mbMO2*>|*2wSVFL{3k!@KkirbKixy}f9Fs%fn)C;DYZTED=`uj^nsO(w+)`^cEr8Pqg%fPYFDgyb&ZO6Iei}L>;^rbRp=qsiJq3J)l9}gPI{teq6{Rf?G}sZew&e&-*OC%efwUgzUBOOzOj}<>Mzbf{NJQ-5YN!wAavu&2Bo06r7f#0$-dVp)+@?vz5GaAZ-;QdUd!JV%efEu&h{y6vG!$BTqYYS^boW~Xag+rub<@Nq!}6x@A_ERcuz9$j;ZFcwboVD)4B-O&w7ii%Gz+bf5qTuyXM<%rh9DJ<DfOcXzS2WPqQV{oO350beDLk)WxMY@)J7N(}JC&n$dvKs%aHx5IoNFnjP_~U``hjX<ockiwx#OohEe67ZhX>a>NJ`$b1u?DdWZtK!GJlnY9irPM#cU_D0o$YcU1E&A`vmXYN&T{)-lW5a$V47jKtzF8Vg!e5FCyu_X|uZa*i7AE!{Q@6af2UvO-h3yKrhIL1!faOx}hELm#NlLzyJOt}OZSlT@v!kNDw0Sh76kS|EuSDs($%;e@Sv8;ws0CDQIr!k>udHk8NPBFY9{2QbW>78v!DY9(E3*}6_X(C&jA0P$b03h4ghhxIlE2lb7*wZ`kr(OJvyoV`6I7FiOAA%R>5vrokh}U3m>^rq%)vQpFNLt|)@rq{pR&ZYO1W74}Nbg9rr-!qU?EC34r)5!|!@-?Dwy-1av*HQj>wh0pv5$|*ydeb(?v)Qde@w-D0+Diq=JaI~N-=)~S5S><#G`E?8JJz+gn1ia?BFSI`rk-IHm|=>Oa@&BR^-_ojK3(Rqn2c8?hwZsZcggFk0oN!rl;(SLJP^6l`p22M)^xdCXAAp)ZmwBRpU5DGRa#k?<cv@SqxSJA`e-`og59P=eRr*Ec)4B!WHiE;8ujT^IKc<{DZ<rkogGQQhXUGUl4Ac0DtQmC`{MNRoWH66!M3Z-T#O~1d&$reZqk^!8E)B1<4}rNalOW@s@cNi2d{hZCUCOdCxW&Mt?Lu5qc~=KKBTW67p+jw89B^+QIehtn5c~ozUL3X&Y8K{{10J6xi4_H^25-PhTKBQ&rOQ6vE&})OtZ<K=MqLN{S+$OoQ1t^PY@#H>ETmV0%F=H96q_YSEvx+>?5D)^IZSHTNjxHR&MhR%5Foq>;um(wV=~UE*shg{UD=O$pPK8^`;@3C?uab{W))ns<6xe|A0{fy-S}6mmueMgK%<wJ7sYT@1ys%IB$NKgn0d&~taoCqjIt#o3LmHrgs<BjqOgpJs!hmcU4>7dd<z4=eAAD1fnTRy^**c`>pAWH9s8qQHF&#Vv!=Q%wr9?1uq4^$Oa(i_a~?q2xtu+x6Y)`#6OV!M%(yEhe)tx4~9_c_`#)nyfRAycG81#todQr^8P^M>DdUeJw+_;}W3}ttfYFzbls^)JHE(L!p1MNr6-_*1X~##IZE(Rz8r7QL>@?s`RBYD8h7}dq4JVzUo~JH)QT$+ryGROR}-n5GS+%!FI_bc+8l~(*TZJAjrd?M5MAbkqnb=rrzLf7$(YA{2TUGC@Ahzc73E+wJvYf&0$)8i|$s<7o`x|`--p0N)Iy3^SNlibdPqbYwFxRJkq4V3zpPw!`k8NP<^md2D@!NNC`J#qJ@tn7&Q@SWY*({U#n_;Jn}d(@*p<K980{Oo-^WWXEV*KS#^LT;O9@cOgb+J+y#|K9j>XnVbQ27Ln>S5y*pfJm5UtqsUt1he9G=TGM=<d^|osU1NVeSU|at%EpZK2a;{)qEQjMkpPD(;fjE6_O!UR!71{?$Q*D-Dz$nV{vkc^*@h`29gcxFF9u4oy$P!ioI4m$UpKq39n*4zi3B}e0h)|ZFS&JRxtfT))8Emg2Bo+<&*O_+QBKdkHgBmuV;c?w<TTxL(lD~T>^&s7G9KNwjV}Md=<w{<?h@++WC~iD^w*!q?1vAkal6|b<1TD?&JvZ4bySh0rsX>X32uL}7q{ibO;px=SAH|SUt86Ne39rvjXcbs`QIA+-is!#>n6=mIp>WKZM50Ws-p3{J(Nu{1yY1dc$XLf=W2<;obx9L<Tu%66_MYWk*;zoD7(jQbHoe>QKC$p!jHay1Vh=*95T^fj@*TD?AJk_uxr?nNNzDL|D38S7Td};IifIwv<%s;}=)eT`5Xdn4gIVG0m|KZOJ32D`C9KS@8buBxSN{Wao)%?c!LM@{rl~o{tU0wr)Z2X#u@Chf)(GE?+)D@!Trm3suXNLWRxV}t!YnBf=*TWa+Pz|{IV`_V4O5j^MYgu71h-oZ(nI{D_$ej-(cmdT!^qQ`S#{RVxx9yTqZvkI&`8xMAIZZb(&gpDBf^l?{Lc!yYr&}YUxK>lgaPQf0b0E0_Xr|@R{d23gd`OF%e|k;M-G}bL+qM~rvW_-r+J44n)=EhE>`3XbYR;lU-}Pql!lkavJx<r&XL=#MnVLIT!w-!YZJem$*!dbXfBJ7w?Pd7L7?MDkcIGZrp6<{5S_p)!~$!6t*Sn&ASWM}jruq;{MAf+g=YPqf?St&c;;(|!yw%2Z6@gXSdG!hEav;OL~h4CBd0K!-IL8x8Su-&$&|j~|19f`KAA7$(Xu`HX6+E17rUKoiW_f672^^Ldj}qqLvVLI1KcQ#nsO2LJC#doQYMhu|Gs8*!GuY(-}g3pVlm4RkI}A${lf|Nvcbxz#*K%U>EPaSiU~QPs|?g>pN-ar*KuW6yEM}9(o4(ZI3lp`{LOwv_3Uz$l#!k{H-5gI)|x}Wf%33)M1#JN1&nfmx^q?pn(hxQEqg&jFMHzwc;A@<I*0j*@USIfsaqjoGbvy2FQVmj>Km%3j_;nymv{-g*R2Q$8%XWEs5nlf=iLsuTC--NrYEFODq+cwr%NiryBkQPwcyW>4nnO70>JiUR?fuIwSl@|WPe-lRU&KQCtTYJ0B8S3on<!vy@mmrng)6O5#8rT8oY%Wd23wzH}FO!32A<>JpAya!a}XDi)Ie2^|P!f1>=_Jc~PkCZcdfnb3+p;n}xZC_ozx^O=#%E;GLOB6c`+ZuWnpc8q5@CW$>owB3jWPJA8Yu2TcqF7LESa2T~)(fE~CvEzFo(f*b9&D#26-%UeB=z-=!?-JuPCH-=LV49;z~TZUGeJ8*R0Yp@`QV5E9e=bCjlW?^R3i1ENRJ^>wsfvE$!%8pYt4Y&&*SgNlK17}w^I1do|F_P-Q(OcNQ#0onv%g*xx-f@KgXu?dHEn}AF7Fd7UbV29=H#jGxO`IcvSRzJBgw>288$>W1Se?|8kjyN`IYfXq0*gcBJ|Pkh$nVie639^>jHf$L3?s((4OPWAtg5p~V-9=*Bc<QWD7Vzj@2@jcbBS1mME{L&kl`|P8@uNw2#6bJE?X%eyNsp#1s_uuzQyZBd1;=OC4b~_d3cqX92b$j#2G&}J*3>sfwz9a-57;@6jY_B{@vHKnbP0HaPOOYz^r|Lq;Or~@oe*Lf+c-OS$T#yU}f5efz*u(EV*N-)=Rgjc@0(p+N%|n<zVxDQ_3G*7p{z(|J^yBtWCCss9l4CV&B;RL~&I;noWA$Kbi+R6-E5xz4h}j8QSr?7~~!#{8Vhc5jhpC1g_PWA=xX)>y{DZC>CCI7q{CQZRh6eZ2{*lbF<?t7T%v@?IE!h5PT*fO*$TroiBeo-X#IDS}N3Wp1Tac_LoboWt^C;3~6;e<=x_NOzG9ma5*j&t-xdQ-Ax7BNK<qvm_d{OTE2nH)9iZ1FfOv!i+Hi2kG$((64Ycgs~Zsc<_mvhzb?G&F_o<H0qB+|RN%Cvi?jk?Jw!v&7?OY!NZsgN*k$*^?ha`$O_?ggP7QU<X4>{E=+(<kKgK1P_{W}=_+^vPwKN5gqWwY9$RV@oNkJ7q9=X9<FwxBjjGO=}d3X*aU`>+YgT|u7Zw^zzKfs0T07v7naL~#mlT0#6zYlZ-k|ekS*8tW4(*R|hJ5`DDTF0lMy^4^KF-OUeMs4GHs%D!K_cMr0MUeIEBc*X;_KBW#!>dY@G>?!n-g-!ew|qpb6#8>6`nRD8&iLVQOT^0Z^ynk+J0gRrQ?l!ooXI8Vg|;ythqEa$8T6Q}gXcdd8heH!5p29L!9hrN2#QxN!?=ncruNy&8mUE1QcOz|armPUIo;lQV?1qEHx8uIh+T;`#)YGlP|L&;GDiJ17N_HKFE$#Sn@VPI`%mhDBO(2!HZu`kPQ&o>(-5cCLuDw|s${id@UcO539^xo)`^oO`%UE7SEGVhWB2@HN^YAXJtK|=8QR>RDwQZS6>YK^*GjtL3`<^JXIw)mX&BF#DjO#bA|Yeq<fsvbguJ9gC3zT&5QE0}c-0xXLel+uro=<?89TOh7)B@PHDquO3u(3r8CIi*o6>7vE0J-@hHt$3wUkP*CtgEJKG9d!_ND175=2yR#7`XErPjvq>MsqoQVu8aey)*bRVe+5)J&AzP%5e-kvz5b+R0vpa%P>BO<jphql($Hd5tzAWV*wAa2Z0LFRPUXAzMl=PDU~-&p<0h_@bB=Qp2QKoUpXXL-Vz0<fXBrmdy*Rg2-4%v=|D@PRz@7f7bUxj>;t>##zY{BMcEPW-h~T%zjS3RQQrfdh)sK^~)V3BopOaoeK_YqoruN(F|ftxm}gcxwF}xl)PXQYW%8?quE4pk%&?CTl6U6%nhDqPWDKRlxD$_a=kvzY?BQ8{f&eVd4*_Rk~Fp)FW2yhXLwN7Vx6>-&PhnakHz;v?(T-~8A)_3lBSraU!okh*W8mB6(P1ys3<9(67QW5Ljv^x0t93c4Kl!B0tqId;DQ7SFn|CA1PEY&Ah|&W7AzpZ0TH+c0B|rwJa7Qv0SY2eAcBKCz(AZM%|tjAY=~d-QMV=W@k~_yM7Kl>)8{oA7aNLreX$i!#J{qH5AxKN`A0BHKJrOdLg#H>MV!$wUv)~VY^p(_kQ`sGNyr+>F>Y>zZxOM^o?bS0v1O{z3`aH!c}I0tV<F?j9n)28b(EQ?E*YHYSVH#*m87~YaP(DyokCcKA>nE41-Wcu-XoXj`<QshTg+<dlY(cuaM2<tEE0b-4heNqwU|gNP2mi+(0QO)Gth+Qa_qyL4~Mm=bN5sANe6?15DX{_%7r7^BzHCC0TVIvlEjdyFr}P1Cux$(Fb02|ZH2<Wf}Wi!y^i(cQl|BPfEDHx+Er^<KWUA+x@K8O3*sk7FJ6FLF0{2QbR8g^_B;xs)htZGBaie?%k;xt;3-h(Y-HaB^?@(HD}`Qo1|%YYwfsa7u36V5Noi#YuIGkj6pFxVsQGk8G$|OA6qV#CsFCzYyTrAvD~n|y<EmuFJpmb4ojsle4vJc&h8q-&Xi$2q6h)fHxJl1N^68pykwF)WtzC*VGJtjVa0Uw!HE`EIxmgysotbfK@K0AOqQ`J>EKnWa{|N~(MWkGbqMK1l(3WVJ<u1kl;slz#@kq}j67=0@l0HYH#RgFk2QiT6IhgN*=A%_{#W6+eR6jom3HmPi(xdlM%&;~KR6|F;&#9(N4J&ucvNy3L;*!5CKoWiOOox22-9HIqa#)V`JLq_b)==q^y$^$!d%s6U;}~2!$MYv>Ln>mz03qknF%{gq%0-SWYX219Ukf-MpoS+RiBOgJx3XGDk_sC2+E3y_5YrLEjMqK=t^)s|!gSCWuB6?C$xz3-R@$qOxJ`JMg4t7U`+IM}Nr=5L%{W33xsi8~f}B^r7)akYPj=cTTf@sKHGpZ^t^r33(GaYh%>F;_ky4lAl{Z5<o#qRRuE{oSd&YAmuciTuO}w(2$@fhUAbbV0a*WML4R0e)rTeeq*(90Ill%bzA5cEQu2)qZ*$_k?4<FdO`;k?yl8sE7Z)iEJ2nfJ0|Fup|mZNTRxgwR^PJf3G&p2vrh!6idIE<^mIatRDX8<ZRda(S$|9@9aXBhCnKd6=*T~tZtPxzNk`c$Vp$`Sb4{Zt0=OYnd@WftFQv6IhlAyB1Rc8A@^6^B0;(Rz7$TVT07uy;&#vht?LBRB|2OVE{%!-B&(&tD;C4pn3|flzLCm?n@9@T=9Pf2?a6N0ClP3Q0Lm@^w$=E)NgUJ=>C<vW`}ijlvvIa~<@6ad=)I>(KLtn6U(pcxopQ#R(a&*yzWLnLWa9RO~R`sDEsc!*j#$-2d7w_%i<5nUp0i#OlZKqpCg(?j9KqBs|h48!@q47Al~JFZ^Q3;~SHJBgYyq2kd~INdRKL^L1zOQQApi(WW*$rP(+L`Fq+wU1cIxZ~)Ap+<(Q*h}?@UVpnLX-lL-`UZn;_T5zGtnwHz<9NqfJPHQ7HTb-qrzXEKA=FlwUyf|B#b5L7b-=f`PGsmZ~)XSddAV9kqN59n|>Jq@H{U6hsUrmgDyw=V0o6|{{=Uuc7tNB{OGivUHU;PZgRK}Z%Xr*MZ+8{E)F{@@MGp-XuzL_3N=T#GoB`%djR~8*Ohfq0#g;O@%`FstkM~CAbE1-NNq<N(DV962^4_pI9N&^fkM)hl&0(HRYO0PF-fs!NOF`dQ~Wc&W(7=z6Ua5UPd&6CEr!?h@gu)`Z7X=2YvfxLNeFzb*(0ZjH<9N8j*Cl#e?Z%?hohE}Uxt;Nx2R=?rz4$Pw=p%tiy4015S6gSSsq--9b^5$%s%?1Q4pQi;nomm@%G_X3bC>>nSTXR&GaU>COc>olYjzCrIX4n-y$?zPfMW$>~(f}-p2~is;ify>Y-|@*H;rltXZ6%M45*&m_lrmb}{GtgA5a6wmCLiQdFlfI`<4?F+27!nlm&fzjz+4eJ_%WBn7mJ11q`pAG^jcHUCEP4Ud#+n6a<OOr;Lk7iqJjTdk3eOZYz%mg(Rn^-zgsoX=6xk<`_hxP1VNj60kG1z8EBJ8mhmlrBA!tGR(syOZqsr@L^kHSxqBfilkWQ2^`Az#wCeMYf|~jd+MwuhwmUYg6BF2u4!XNR!-1zOy57Rq)SJb_znz)6;<H#nElPLoNfe%V4*~_|a-f>G6Sv21!$ed5_Lchw*;`d?-aHft1@sAwvA#Ha216z}P=yDk1VlZaX=#7}RvSK5kwe8t-PH`8LfP`*WnIG-QZ%rKnY1KMPb~ql9+q7Z<uEl1FXL`c9o7S~@EgarE3q=%$V!CggKjcx1F7FmaMf5vVJ<I))z1*eUt32YuRjkbct>Lq<#aA!4D2wYC|$)R-c!<CT0PK_22qFkk5!d~*QXgWcu?=kn%5^Vm4jKQXd(7JREaj>4MjS!nM>l8l%O3syJ-+R$@(ETKWy)xb=!ET6?B+Wq7*P6)~(ylZ86VNIAjsP#?;Eh49$8{cPZf*($2HJO~Ngz*HY{>D1_H7O%Ut^#&J+GjqZ{5k(iC=q;y#}{Pd^FLG%iA)q5Y#J>q=)`pLf9?OGIoM%MI>XN7hno#6|}=y2qZvJyVOecQ^UUMP`KN`3~~j!l#~j6Bg%p>e6E7fXLK`iDu&YRuguC9d4<y~!n^Q06hiJz6W81+OU!$ot_!BGLQ_Ay;n|dW+);ATSEMY9M5EFYq>Ryy8CBjVQpTo)1@K>VHeZgjnn^4ES)~i`~ZLu@2*auiEo&v5LgPTi>YiEcEQ_$WmA)tjSvf0XOsMRhrsZd6)I@ATqRd#`=;{m|8?{hJ48zh|5L0RW}cgQK4+tLpYQWacmL@TW}MGF0~*Go=#rAJ@v>;qMZdvk+xRB=+!a;CvOI;#!GJEa3PCyOF|W6fsT{1`Rj}HfD4--37;8!LPC&m-8HLb-$@^?MYSSyA<BBb7K}isJP;566JcDlQ@S4|rp0V6YkP?`<3wv{Ng<V${e~G`e`vOxp`+<s!jl*nua6HXxR-?}ojt7`^loyLUt%#Kv~)&t<u_%tS+tJf==9D_Kz_yUr~yD6j4c4TH^^j<X#Q{iRA;}YM#x2#bD@XsdD|fU|80SgZ$MP9D~IUJbv{h`@L*#MCnOG_Z3!rbXxGASd5<YMRPAY>ree-?kvO`Ce7|8cjHfpo@I80Fj2KQP1-`Twe=C<?njrIL5wG`LDx(8)m}|j2Y;Nq{yXS+*3wxS8-UKG`ZJ#(7&{ddRkAEh?or<T46ry4co7KsEmQ_+=u7Rt2%RDPHq^u8D<iyW$RQGnp!MU=^FCm~AjoV`Sc%q_d<`+h@HqIFt$(9Zg<`9g_el@<=)P(urG??w}T6n6x`a*pEgw%qkE`h_df||g`#{98WcD{0t;_~+TKG&(UEIJu?f4}M^s*oE8ASO^{uGbzt0YH5OJotsr?TV==74h$+_mb*xz@l<vrL%5V){m)V<y^S12CAV}5hQzF&0KDv{LQyOiG@BUg+Z`kZW`rSeRRbbUa{Zt!kc&opZ|k3m<Q2_Oq#*qX2uXFQWGAPY-ZdrMa=>uveT#;G_i)w*woe0WS2_eX_z0c1|kb01WDOp5P{<6#989tVfBQBFkUwZ?SXAf9*j>+Ike8%y#ahRqHdsSIG6vK{|o{%z=4(Sg1RU5Ba4!Wc(q8p{-VKPa#7u6h)MZIK^DLzKOr2Gv8y;2Xxfi;D}!+Exaw=9Nutq%B}oR{2|xt~#HO2z@LUJ84iAi7gV43;c%g6_H~P=qt`{vu{L&Gsd5ZRz`UHJ`08E_C--itgmlq5+oqhp?Zezp{T=#xFgnOm|Kx7o!!XN71b@>AadMW;f3qXq!YUXLyMqrESXdqJI&mNCA#P4-thGE%hN743<TGj{5sHC}V)$1b`c&kYO7Q<kb%EOoq3AsjGbCCGzte<=U#r~L<Q$bj9;>!>XYm+{zFyxlt03lebofxjciP^;s3fqANc_Vs!#Xk~H)DiQxH3^rUv>6P5<l`>up%RBXxhNXf>nbl7PV~4q5zXo(ehH3ZWk{d`(};f%hrYVkiiUBVqFo<&jAwQ&LG~8-GKW5q%beUDet5sBK!Z^ZZ9tzCOPgbBUN$Sd06y#Pce6g0(u-AH%|?6HA4~^O;7YtK9S;K(A6w)|Y~8Vhse^8Uym1fX@3?ZD>GWtLa;4(&R#2Su^(2&V5;wy_^ZwKc5<O{+l&c@)2**C;QCbgNwZ%oJq<Xy!#O_1wT|K;*4hXvKF3)TRy;9ZJmk-5Rx!fjJ8Y8iK2Qw*FT!q3*l_Zkvp2=QTxX*V+QaQ4iqNKThohgyZGO+{^;{{_!mreA(-<J+)t^cGkr`|(cp@C-`GgTDb`&YFc+0b?~`B8|V7<0tzM{~p=2<ndpY%3*KUM-KGbQvZ2YSQQ0ZzFC4#EwitVIJntnB<^es_&G~O6_$O<Ggh7E0W^$&6sMLXTF61wemN>yE@zPVPPlzE-nV5eOr6)4PMskPG^+&t?!Gf_#;j;UxeEZrEl$?OrjbETt7}njt1INHAY_y5Y1pi;jTq5Qxgg6pyRIqiT;#YO1$Uh4-cx?1gc37LhDY0<dmHxC-sK&Eor&88CRZ{cg&MygL`%DW8stVYvD1^&|{@DiaU2T^obzJyK2@ZB~BBvZQBmZt1|by{nR0q>AM6c7!{}`WSw3tO>CtA$M6r5>bZ-><;e<Wu4xx?mt<LUOE=W@AFkekqHZgl4QIOGo762A1ERx*cKQTG@e}R-ID|ZtK@7uvdiXaL{;;;rk%JwIpEVGZytXq#V5hJYzL9y<N9L+yiC=<bk*^MH9?BbESF-P)S@ptqjX%OrQyKGb#`<fLpjDy8NmeTtWNd%l?j}+j{|tIxH<PPu2cL_={|>QGi+|jYl1^t4C6xjs{6Tidzw4?69tP3JJ=|Vt-0utc7`fY+#fMw-#5%5j8K=OD4>a&@q~l*K-zMg>CP8#eOQr8FOq5EMktwD#rR%xc*?7KU31=FMjk5XnJf$G{CCP|wz^!%|g3c|kjT?DQ_&|p2(m;88!sw?|hiP`%sM-3)SDpoZ(4acIwdztX%+4}}b^lGtoQ6dZwX#@e5~>LR3>I+9r`*c0`A^zx<oF(3i$H->QnQhjygJJ>HKqsTzK3|rq{__#J*^>ii^#}aGD3_k`VY8veE;xWrxzg^o!qhDQ-rXQhE-<!z94saBq!V;y&GJ_f(N4)+lR&TE&nlr(QSl2c2NFM)QjjA<}-pS>wcABY)0ZWFlz}gS{edAK<qFau$4gJSU~S+=&TNHht!L0m=AEN;6D)o0sL}cHbr64=6AR)uYhfVBpg^$X6iDj0h7wD<i8y!5f&4H7T+)7saZ+vd$YhWi9r(zH=PvPCKh<8!c86A^C_#$=Idz$N`S7dxYz1Q$v~yQL7e=k_Ko~F1p3-I7K{p3l~U7VWF~WXRoTBaC#(#Nf!P8E75niJ#E@QYsbp{+L_I`~;TmjT5mTwcbd(IV0YEtjVv*aCz_&_kv_DGR4BEK`&wr~1EnuCDT%X&|h;S7OOrZk`iS0)~&`PFC9%N00w)}!EJ6OVlziWI5*u=K3>9|(=z5Q+Tt=r7~+hp$F$iHpN7d|a1LLy;EMz)VI+;D{#%o7i&g#<_hVg%F<IrKz}Lo)7pUP7sx4Ntl^CHc6|sKU%hwd^pCq%B6~m;7|WIO%d55-loPlE=|$>Uo^M<We6u-AQY;QmE=PB@?!~0Xfcz@UK~l#wC^b#!2n<=J9A?b8e>9+v^!8<t!z_XO}s1O}!Pj_2Me$mmGhz(7QK$;}{EOMDTb;aLoqu%fWV;)*=fM4|b*BCUup1m{Bw61${zWscRJVAdR*wiIns@ajZGQI?1?Qn*UBzvfxJu^_xl)mL8ZeSog-HEM+L@Zg1BlH-09ky&)&mBJR!Ad*eHosf@46h|B6kQJs;pTF1%r=Fp+_oG3IWR<)_kq!G+U*tN6KbEMJRQ<F3-$=+W=B0cT%I)`RP3$uq^E^|m^NmR9LG|EUD&$Y(k`1SU-<=JIVNEeu0oMby5VT)jsXaI#S7-0m8Lt~LIUnGiAgk}69+H^7!B@?+!<XXupSrVsgppBG`#j-5R9eVXb6a--x2cz8EWTmR(D_PmdNh5FA<rysGnRw7V6=zaix+5wJCgKCj%4~dZTkMNAsYf$;hLX8$!!<Zr76m5(nxx7!8f96N7VYIB35Hyhy->_z2a>!)SyW&^N?3>LSeMr6xQAzSFs6NlB4}Rr{Np0ia8C$slE&ns9r6qRf0k>aSGl$?Dk8lxbb08Zq-2jo$~utLxqv*-+MPe4RGvv^jBwkJQcF!C<fF0tghqSHs+217ls4n0>^<5R7mi`B2b+}hgXwaqXsgh$peqXt8UWGaSKmtg%V-zZ1qC=m1Fl?!2iz8ExK=kXR2E)dzypAR3NRp}(&;gwo|EHCpM3-h6^2NA2*q-HJmV>CG(7J;w?H33Ja+hemUsWX(IZ_JSR!3+nUaxpkwpyVpS2IxOnv%GscVk;HPzO&m6t){(kOm;^|Uz7StTS8DBSp8C9OJ*T0N<h^~yXU5(^CwWGr+}I;XTBfv=XcfdNFlA|80U^aKkHJ_3P!?4Q=;?xnr=-do-~8kIU;a*O3uDFILSxQ_F+6SjT^%@Z?7t8@GKDqn)(iqy}zO8oym_LRu#uDR_PjaxPr>d=59Geam4GyYv+CeVtdz|}HT1*<SA5-c!aui#3pOgN}WR2+1*Hcv1-R1zQxWQFrH%{E)Wq7vcPN^h9DE<7mwd&1Qie*!8h6QAkTuIECf2@nho8Xy+_Gi$#$*QXJXXi$OEDV0`h2Ki!{DVEe3fq1}Rf#0dw8FoGjL@*$G?|%(A5CwrKxkm4W7_S~%+Y2gv66BOX0VMtc6KDVf1VO%$1BfaZO~aiP0uTnQCtSeCVNL{GCNvaZGk}q>07L=?n1Fm*1Y*0Of&jaG?7claS{7xoz&#Bb|1G?11R=8CdF{-oZNdrdQJk4avRJaW(n~7`)vLCsNM!kRTA#mw0R_c%Fg<eGDzW8^-dmV1vM7R7#Lk`;T-0oyQf6AEukD>y(rIt@*(7y~YfjUwo)SrlfIj!uy{|{&O=&Y@R*h|O&5l@u53e;Mht13<$-SyXBKOKgz9|+<%Qla+nVMx;)&;Rm^%_>WEcC9*k=&?~kSuPIWEN;ui(VCUY+}_8IVoh>z>LZ&SV59yRhDCxUzKAQ%eqwWQu%04)}^wjPsgIcxa(z(X>emM#~|}14FbV*4-in)o(~qZ4?{VQmdfIl1@4c#rC#M#jdVjG@COKJv~)X|OkOC<LL-O4M)FW3nP(!&TzgpS%aKy9!fpkt5e#`~G^*TES_SgyC<of3H1n#rr=K-LYFF{y)X}wjsj2IG_9;1|l$yqW^nc1o`Fl^kgBQEzS>um>?_kcZ!B*|P)W!}SltJo3@qpYTWtD7XHYEP>){W;J$<pY*!x_{{9Q)*8bCk>MNyfdGc2@edK1ZW|_+PuUNj(2i?KR~vRqLkcxi65;@V9$PaauwQQ}r>5A5Na~?`CLVU|0hajSZ)%Ugx20-bhi;>PTIybJK8?-yAyW0w3!@3?}0q_44!S+-i$a&PfXUzgvAAopM=zbW`*D({nFfh+{W;oxazo_m(Pd-@ZMl9fF=QAZPRYwED4)l=HMaCDhaJ@w}TFm2u)S%Z6>b<`=sRwju4aM!iuXh7JW4fF>cxjpI{lgFx6EC!-OK6cF7vM~WweT{h2bbdtM(vC>Gn4=J~i4^IX*3mdFYc@H*su&_TOjYbMdqx+QI!4W$pujHu>x|k8VW&vT!;LG*{q}DbpEZAC>z1A!j#f6PMBKhPO)^=)ZHjo^rhLth*roGOOeqCnImVq0Di8z`M&c=ncNjoF?w58QLmNzI8Wz)8FMAI*C#tHIllSCdAq)Zkzq%hBM!lMDT3{IF$t*miII2rAiaXIP@Tjs{PQSHiOZ%{@Uju2>SD_<nCY&sF}TP}<Y%)AU`dFrHJ{VDDq4G69~0#fn*EMbdC2kA@XL+q|L=10k>u5e#0$c{or-5n10cQb~IC_d^_{R)Wqe~vf+;vX|&smnR%CTlaxccqyrlI2xrV}qMCT`6<<Dc$tUyVRV!Gd`N1&Hh1HiR5UW8;_0f=8SR~bYr<XT4&`X8&%TAiVOJfoAYs;(BUb^>fUs%QmV>XpPm0y&rPw~;=M1QT$I}EjZf{}@|?dZ?`eD)12OvJ<-ul88+QivFf0o$H;yHIw8=4!*?ZfcQQLpf+K)CjjcL?1Qaq@Z4$laYAC9h4&$zZ_U~CLJTcdL+`beZ<3GIbX!N6Dj$r+!$^36;krJs$PcsuN#<}>$aewDSPaiKCWth=UtNuy7}Oqfk$XVNmX_(N_qBMHJjJU|wg+drbq$IaofI+IJ+bgZY&>$gj_l<_@|RL1>&zqWBJPWsVmrq|AQ0IM{XOOKj;?YK}X%}FJZWSzWQW64Gml~I2YGwiF*PW)PMm`*K2N!~pQgg6T&*+?iCdboM*Dfgm9X_8F}6ch4Z`Pj-Ub)Go#Q(8IewHD)=D-a|UBCn^^Hd{^gr80p5M1rkIkYB+|T9Ka<BpMp*^dPCnR`|-09n1y+OnFwGI#5(LXvFuVfk*|%BN36ffI(;>2Ppq&n18nWkdT0AkZ9N(l*}a0G?D`p1P+HHedtW_toBMhtIbwdw{$i)UyT2L{Y&q}IqQrywX%Mt7SD?Htx`YLIM<5h->ko4eW|@p>8#c<ozecw`txbMHPd?kzU*i`&5?ek)n-|5{Y$U@zc25+PaS7WvDNriitCK>XSEi`tmoHj_2Z0h%rs(ZZN^XYtWi>|ePUVXlvz?L<>&mDe&nAK`^)@T`coPubd76`H(s3i$GkP}(&s4OVhJQ1_5?+O2Zw)dayMmDDu|TxQItF<rglgBm-D^3oF4z@7#ffS=rWo(9bc7k&-yMqjJhdS=E<BiN-=3{CK(tR|2Pgzn>uGw5aV>@jxyx&cqoSjb5bp5ofq4BDb4>1CLk<ez_7pp!n`@xzck-U>(qG8OR;u3ugy}=irwZrwf%cD&JUy|v>93M;Vh0G;Z1m<uB2fHnsu5^$eFL*k4xDs8;{1vv3aYrVLm^uRn%1-M3|G(@g3B(7B+faN9E>Z>N2}}t(VuFaUb2i`Ms@q!?K24W@lhzoJPiF)C@YO>$sU++lRLIR!cFx^=`Cg(K!7S=CI3XzyXWqJ;wG*hjUzewayJwTd8aGtTV3E2Aiu~pcT)nvwi#WVy$b<_ifGBPF-=%33OhCiLJ&L*92=bwN-0M8LX{1)&-oerqpVhEmolV))_Y;46-*FzguVHK9w*V9E!Rq3i^C&Zw@k2W>F$#%zvBY6J8W(EDX&fBgP0t1jF(eg>*D9(?n&?(c@bKWM#bgcr6VL8kovrxgfk|Yu=os`F!)qxt$Y9UCrX`YjZ-PEuvgjyP8#5mtU5H{A$w^`dvXQ;~btT!a#cSj~v^xIU0qTCim<HF!t^!Kwvde{(aoo^uR<XK1~say*Zuh<Nh#sapBpU&Cb}?lwoa1gm<;9PP028@6(}m{mH}vPcB|`&`eVVOVVBaO{h)rmvK)hO@5^4IiV~P$#%?hCl&~W?fn3?K)hpO02>vCd8osbp*9}dVZmQ!B#y}X$Tp|ZSrg*FR-<1}=E1H`NpsV+_Bm3Xi^Abt5R)|Q5^c+Bl;pA#Ja%QGd`q`AK8l#Cs;Xuyjcz_rj)Q}$G;SrlgoK2tkuakS14$UT-80OK&^&^}oP}X96bgkfuR_}jeJqf(Ku=SFTm?#y{Nsof$y2Vqr*;IZ+SZ(s8Q<L#&LeRkiS)9psyxe$L@{A!2{2Y*f>$WZK^G2c5(oqmjzm%*M51YCo;OMFk*-O*AoeDo&&=S*Nf+MXc@-RY2xU(~4tnUMg(BTsptMMuv_MC_1-@m=(0-9fBobAwTh`vCSf&eD0VgS|99CT-jvuW$bmwU9@WSF^??}UMs_h*yGi5qr2gdHeb_Q!r$|v!OsiULAHAuNBS}yJ4!otEU;)YMjo;U%}WSW8ibTq#-myKQK)YulMfy3Dz&PE)KK0F+g-1`^ofZAkfv=K^-=Qw>v>gt8{>oodxy*A~9J%5uEMea=oMvi}7*L9=U%VLU>fkEd*Q3|}`#zw7VY!=JS_<<H58Gr=|-W!%>*gi0KiFk3B2u<c=d3F^+5JQxTBBp7PO$dU0a9lh%E)8}A{rKC#rw_NbhxITkkt|a>Ab>3MtW@$6DUvu7pbcAPv;Uc2<A%sKWtH)@Dyyt)q(jZz+H{#4c9;5o2j$?Tk%DQI$QwW^jnjuk-xOh(6576`+|u1I%`=f;>3}#Q{yx2eZijN%<UQF7-17l(45zNtPa-~}gY8n=li46UG2Yvpnc5Vq<EBv4jvLEy#@81J6t@bZ?B-YV1iwd>8K+k?&abMT^uESFC#{-h{rS^Ap#%qiz7K8Gex8qey#0mDP?@-~cN}eGU^rkH<muLQbBoC7P5<!s@T;>s9Y}tR{M@GY0Mn2vC8rs+c~HBuIK|~=uRr6{uhHM7$8}2mPIj`{rJSY+h+c0k|3m!mHNOv3VP>3Do<AjS*5}KQn%(H5K#NJ`p5ksP_bOGQFiW%bx-JQ)1WuQ=UFZqoBn36pbzK*vHR>{^du#S7C-EAIxGtJOHzq$krk`jYX%UK0MxkN;z)w@MA$!X3*+2t*IH3=p5{t>_yXK>}MIJK4dR-SL;vUmv<8P0<wy`07V`I0Ahj33Y40~Iou~-SRZ1>E;0>%xWAQAKC2~D&M8!3whg}CA3#z&Qzd?6M-9w-(Nc<hFRio`U`_yB_m0>bGia7@*N<{?3A9+7gYRL9o{Rk0F3pqQz{hvI=ka%dzJSo+B*TvwYE>uEeYH<oL7f`^K@uZJ{Bfrmk^4Q#D^M6ST{BJF>Lu-9Ud_hK)W(o1K}dA_6(dd|01VqE7x)N1RUkLN33e5qxr^xMB=D`~FOUi!MW(upa90-gU~?X(IN6}LjjhnIO$Td7#COJ83xf4z0Btl7S;^8YH(DM8na$ZuzDaP@0TrZUs2D+I1u0ixo^m`fEDX2sXe|I1)eOCQgt6_v=97|hgmN?Yka*jlf8?OO#+UqQi634$>5MSnFhrdB$wu2tdIi=DdS3W4WksAQ?2;1P?x=={%AW?E5E!BD{<<(w2^0%9qxxsugIUwNmD$P~{?Ws;DPc#xo|Ue;^L7))_~`}gtxTd17!B?JWz5DgC?msU(bo;I)&Gvc+pGQk9-S_Y{w@$f*gfIuQ50^&g-;vs>8M1zP21qcQZnSjE90319bBIrYcE2kC8;Ex>A3Q15@`WnTd@=wF0K!J*QB6}f$N6xq*mkY+`w2RygyzT@pH${a%cvY|!JoW+x1_Too3>4pFf&~Z@6BP&ti-Wrx?8)M>U>bK11B+5tZ3@Z4cUEC8iqD_%ytQI&DT1lRs8sa}oks%z07w&25GWv$iDn|1JWiu9Fdw7?OA|>EB((S}NmDe)Fe8mI1_lNI1`q%MAONE+6Yyl{iJ?=9VapWcq}4K^gj<vYFD5VUEjp$!$p=F?;5WM{R8BI~M3L>_#nXT5?CG#wsu|G;@`5=_1=L+9TL9kG(-Zl=l7J;U`XOZ#Z*<#0#XZ=!9z3-DL-9iJ3m9o5J3lAD`+zyLMAp|E+<T$ahK1exd@UX1+E-UB;0077=cF&U%4ubKZ!VgN8<F0?|4=!bJBkVcqLk2D5iS4y2){j}F){L07{4$^92I?G$WBM700fBycE3K%10>X3m0NKrEXs5Le5t9Kb~hc*w#&f@C4mzWyslmrPTUOH3GuwH+mzMx?%G?C#+A%iwS6YpoJj-;WO>&zY|SrTVJb%IJx~QXJP6D<|7LuvtPbR8q<8&ayH=i*)cvS+M!`RYpRNl^SII_(gwiKM<A84K;3ZZz-K$0Jx<@Cwna9S!d|p_z{Fh#mAiScCic|v|Whl|fgXlrosFSjm(&ZKwGw?TV(xSnh`9o}%biV-?%Rm+y@7qMd8Stl3WID`1zt4Dvfk67znk-KzOlYtdLSVu<?03=!1W3#!6!H-2$JG@Tb1QdBr<gMVV>yRUyg=-HmR(VM=uKR+n8i(yO)JE-3aI+S&sHGN`tS?XG57`qq3VN3BR~nX(ndNNOZ6_4w&C2U(QDT1W>q!<Kn^xnUo3AGY%2j7O)-#lfGz?EiqIme{#BS_mYDvgEtgOssrT)USU3)eN{lk1Y0<jqgAvCWZJuc-lE=<{`7I#zK@oMCHAfT=KIfY+k$=#$FIWO&S7dvWrzo7LXdM^n#NkswSdp5H{TgpX8Ync++JobJ3DR#f$tC{6a}23|yi&>rZ?-`8=20rEJX5<Bq-Ylcn_LM*czh!Alv0jLNm3I+dUw2g6JL{)4`Q(S%c*)mC;OL%@Sz*utvo|V#HSo1a<Zqx%!;WHP5j~RD5MRG1f?ZV2DRwaQ9H#=Su0)4rng$Q!$x!qHnbG1^PS31(sa#z5<u`J=oawxxqkHhO!2QC`AwJxU2rjA*l=nqmpP0Y2Ro_>F-x{FF9C_hruEytnukzefE=fXcn*JXC(q1k@K?AzReGE3=*}>x$dS#*)hx{wka`R=C&><}4D&o(B}1r}N;cTVqHZagsV({ZqbAsoBRy%X3`OmP4w~OIn1s95zRUHSFfMqFKpl{ao{AHdnA)e}akuo5^lE)<C`VXl<<sEj;gWr05Hr?RX!PZaRg^Tz;$2KnJw2V=W{lSHoh(+w_rdN0!C)j89ULpv&eGNh17M!`H(oWcaS-}UgeKu*V->){kQ}JowD*<EVpW?3;|&;Imut7=y4A<YBa}@rPo$o2=bn&pMq63u0|r(}tP%k-u4AtTS!U}lpVOhkW#rh<RE@c<8YZHVM?VWB2XR*?`b6v}3F~It@*rH}7eyggA%h7B#vFY*O9Wn7KHGj2SKPsSpBK=6>QlS1>mR|q^k9moilU6rVXYjeVydIEDi%%K$JF<d(x$32BNV}rrEgWOhLfw{%Tsv^)h<CzmjBZ<Kru)l1<S7fNM0z%;_j3noa?7R$`G$1HN{eY7{fQ}Tp^Yy7;ielgrY0T(voTiB@6h_!-RO1CK+@IG8l>nO`={c^czpbQz49}=`ZmPZOC}!!8BE(&CB{0KUC@)O;Q{>0)a7%Li<c`DUEm$82|t^w>AZv^b`VohUz0dpPHigO}@TAf1K#QVhpAaCbWFso-R4<4v*}Ye9(-iLK%o?)HPpeAl?Wwx6Qk9k;I%J*kQjZp-1|NDAB4hMkUl>kR2Pq;G5L^qo@k~<T0J|)G27ARmvfztGs<LHjCHIYADz@XpqDv?H%)}r_+Pcp^)j4A89nYOXOA5oNy6ohypEwE4fe&9zkUV-3G2l37(F~2L2C(t+6pXsV)wna3MQ(IQrwju*jz!I;VsgpmCM5C$^mymLoGOU}ev6P&&>zpy{UwO40GM&^HNE;>#`Hj*11!4(xeL1dBgQ;7<Ny@Pdn$QHFM+!vCMTnQBGxED{-(;<~yXq3;h*i{6i4Jj^kHcy1}!(oS(rIxAQ1G$O8*))%WrOiIj{`e4-;XBvTBi9zGZyS;S3FRPu`E@40}%oIg1tQ9N}G+Nwm?Q1zh_5o|MO%K46EbMQyd|VBiAr|gx{$CsBv($SoX+i1tAzj*4EMV);KLs@YcEj~R3B(_{Yyk*^2B;rlDvmiI2ofKfaaMlYsn0UeQ;GxBPmKMZjk&Bi3RL`TE~`@RCY(uw0O~>EiLX6vA>hOj`oqx``@8_lD!O6y7NGuDH=)F&0$~OWEP#f*2607me^-EjBo-i<fs6P<hkEEvIDkB-@olxQ`-STY+WM4}-&RGy8&?pLqqw|jNGC8=T`Ge=82PXl@r5su%=vOH^+$d4Y(BDv6OGw7<SjA&@<uExzIhb&$-!wGwYl)@=ET$JS0;P*IG$i#auB4$fN0Gn=4PDpq~S-c0OOTok^<Yfg2D+F4}lIQK9?o=#k%6TtMi-jxiy~@x858dCuzpfyWXmB-7ieo{OS`>=OfpZd^Hd%$D}$SPk&C#d(a;`HYXqSxZj#^OC$E0Y|jm>=?unQ8nw>RD}JqGl4+pA?Qpsv$rgtwxEK^VqKX&yFgk2d^K0=M^(l1i|6VgiP@RAdO}>6C0j9mMdw1_$7#FR^$@SJL#h%*Tn<gF8bZd`4k?_u|P{sN1bg}jW8}wP>V;Z=nGL?#=BT*h;E35q?JpvmozytDd3?eN%#neS5&1KV{A5ZkrT(r@~I9=-<cf+QH0JICGlVosh=wLC)COG0K)97>xb1E-T?D_DgEVTW|QaHByEYNjQGG?Ra+|@@8E51trGF)$gaC7oXH~}KHe9Pjq2eS#N*z1mR&&h;fKYN;?7FiQ2;%PQjN~E=zm~9Tw%Ras8SGWM%ijWlAmVS~0;BAZY>RwNqJ>&r$8bbD>LcrK(dvnx|UpCf$?e&rF%SpScz3N4QMp#WPE`~}$Nj=#zkPV(FW8n$%gdcesxpPb49pHi6LNA_1T{JYE=$BTNLG}d<I||w?rCZlVr-g25d6kTw{3KCa(OFBzZ8x4rR}g^+I?W4~Yak|i7MCa6lxHGnKw8&TdOoC>wKJgj#rU2XON{TC(*Ajt{2n7Upi@#5K+(+|3y7%d>rGL=L=dSlkzUm|j!^PT*-MHaC;rk=GNlE4aPH0rg;6>|1TPBlLx2EmO)n-_Ld1C(^v$ltsLT14Y7=+IFTQLUI6q}yT5hOV8W!;8Eq9$uX9I>WVEk`6UNZ&Xw^A_3QfKx{5C%2Zr877!&N`1341+FMJ|s|oF@scV0zYu+C-76N)d}+)r#Wod<oVNe6|!isyRI%5R=CcG(UedP;7v~qfqY(Ebo*O)v&RP#YQfC|(079YfLJg6ctlu=ayl6m5#(TBtq&h^J`jpC<*Tgl(mD4zN{9)2K;uuqISXq!=WS^}%n^%%5H5+K#M=~n`;~%-%^!4$$1z1k20bl^zJbZbR6*ozKo~jv>Sx%>^qsGD_VvF~<-*niw(mze!bL=n#WZO1ABU~KfF#;<j3Kc!|15~XM-PiDw{nU-<gi_jIT5*LuHc0=jQi!ba7P5#f4fEoCnP^q5cnklRU}CPC~4p?;y6XX@0(#J!b9Ct6Nd-ywDUbpqR2J11)ZqY`K5@n?q*c(syzopwnXvTbjF>JVR4<UCZ(a-{bOQmqF2>Q$|dSXKgGBS?neHsBrisY5&S&V8&<t5R4duS!j$%tquMtmL)qPPk5cyHGnSNV0+uMsrO7X*PqEPF^JnG~BwZLGk1ZPD2XH*F5vr%S5y^<G*}A`CuOoD9fWWNslklgKv@RmMK^D{xa2vlyn3u{N$`FZq<@APNn_8(8N$>zCPy#)R&y+d6xXhV?fN*-1Is=t4A<@BmGqY(?_$3k+Lk>nq>L#T8Yqx_VIue3|E2+Q$PR^3d>=?evw~^E@>#xe4lo#uE+76oF7gP?TPA*2RRQ4oyA~3?lr38f-l_Fsw!UM=5jaJkzkeC@@_oM*JSxw2OUrlSpC@?Lb=mGw=y+TY|b}dwhAkiiqG&jhy<{-FI^uLSG3x6nfF=b=odO{mFkGwo%E4EnBi9uH}xJ8kA5ZDi~Mp)yMK1yn`8b0yQNr9W!qrG;Y=?xA5TEBMBDCQK^o~UrdjK&y@75OMBNW?@9605WpU>h-zLUir3(f{cJkD8H*H++js46-aigat)*Q)xjJszAtu6Rt6Zv&+&sVn(k^+QVE8%5UZAAKt}8xt1-5-q}~0wo>NN%lmECe|&lSSH}p*z*yUM*gO<PoU+b^iSH8g@B0BPWeK2nN#WG28Ou~l&onR5GRwF;cx<xpTq!XQTI(0%FJ!ND2(|7g?@wzM#!51wf`cM`Zv4IHi7)9~0byp-M%J=sXh!k2QI6bwB}aIfT_plU)dQfq6v^?P!=iwr3P&6<nFr<9VW$O5W5B8?A)vX9^lq=Vr&vG%rKa`!Q}gqah_>h7E^#q5T0L(Q%a(hOoHtP>K?!ddykATd%OZS)7Qv0$XIl9v(M0dsH&FK&7{VBVaP<dxg&!whpHnyDZ3~Gl(W|Uf1lgTIm=P_<Q2;b#q&6zI_hAyC1=2y!Pk4y^Xm^ci*n|R6gCr}u+EVL#Kt&Fef#bgJr$g<$7Q|tO-#nt898`&hV9HGfm$t7BBukt#8TWDkfOS`3eCXp93(4vGLVXsDhlyLB=Fe3E+|3ak>ku09#)N;+tg3@$f!C!Nu9<5$C`;pMVdjkvgd@S?2ql@;ORt2NjerD=3bNEsoA%K!%v+H;CB%~ZZbK1MOc3mD4EoH_r*IqEoZ0D?E*%v&?T!aQ_!w_|UFBXyJ>TyN1q4nX9rtN6ixQ81@x$*Qv(X9<)LSukOX2>Vm)wl8l2Mw>kEcHCA=6FPrkWC}L}<!JX-b6Bt^;=(_-*WT;kDap9#<Rhj2!}m6vU4)_0`;!5v-r0u3rW@3P{4`?GgS61o_h4G@djlEdH0sNx`A-O9$H@qoCgiB?0C9Ng$CgL-1>X;Xgy4`D&r^Vrj<QQ`iw1SgT;7OC9<COiWTorU)SBj4QqOIy-iT@a^qXkEXizDe3p5fVR4VwRT>WurZGk)jC2V<W>ubP^pJRh+bQMZAgS>gV7Hn#D5SX)NT{p_OsLCKTR!s8=E<~g-G0QS%@r=p$vvh>K3vnmV?IXHF#<e*$&APuPYMykBL@hl38NF1d6&4Q0c6?0Pw6z$89aN=@%<zi9Hwq8IV<r%ED{}4)TIliSTF_=~<WH6Um_e+A!rGgzuB}ut!BOz=NehFB`^x;!5=*;gTFj47`U?&HU82arc!wJ8_6iEk7mtzQ%rys;6^~j}6+l7bQg7SGJ0c2s;#w0jJhYwRIMNyG;OUGS)d`y1RPhx$_P=Eka{)Kmf4a1q&K2n(n2w)MIOqfr|QKJ>AU4a_@8RQgh5MS}eY1R;f|XaSsO~nGnw5^?0b9pS+#D$A74eL2qP$qdGM3plKc>&UCTlJ!!z}0tc*CUVnzO6L;S2THH9i$X3#Zd+9Gia4IN1D}WPqhHFIEVlPI<7MqUmvYIo7wp*;J`dDQTB8`o&97oOKol}+nDPZDWPZJv2OJtPg+*-=>rlV@pk1QeP6$d2d=SH1i(N>yYB;X`V&wckrEqUVUZkxLq$#^Atry-bvUU_dpVQxtXVta`1Osf_g4DP-*PWu8XI=&Ph=!i6?CYOSEx+ZTqjLR80@N|A`Z0h_vU+{MPcZt-1)k2Lx*)R1X0=1PVvkwP2+qNENzdR?qR_OqCY{7DzUMDW8Npow?ms%re-Y>1RqCe6XU@y`}#OtKqdBnmnr$b0q@?)=ab+&z_X<Zb;<Fv24Nb2ERdOWtC=m)0i$2aTw6Z^yOyad$)FxmG3p$MwbMqqH+QTcsTt6Dw!de&z1T<vuDoP8O1Ini(w`sG4-oQj-YBxRavQXg^v047AQ&$hd?gYnJ>)NKBM8r9Cx^%*m5Di3q~vb&0aJ;$T>`2Q;}ylkG!<S__8mX}^+pttWNx}oF&Vcly5S0jnanXmb$AfcI$&_uwbM&u=aK_|a~vTp+7s6=!8zX!eFKx`4o{V_u6!0YD{C_tH!3w%Q3X_F&V(h3<>JBiR|;nA*W1@o^#=3Or|jjs1sG&nx({a?@0uJ?2Df>;&9dexI(p*awkvpvkQx79$ge&AMgtuhM55wa)JFCXYTF~Bq%ca8}A+ZY-aGJ9K({i}H<Xn^n|kwhu2PxRPjHR`d_i_ndUO-}t^Oenl0`iJ35AGhIGbm@vsi{wVlX>~1hg0b|-;n{0pJH|h|HXh)`F6hVuj%)xvxkZ?HU+)F!mkoj^a=Qh`K#^V_5#i>)CPD_ez}%`@YWOXXVvyc3j()t>hw`cW;as>lmcCu7@ejl^k1E~XyrCr=+uNa{PZHwB;nrMLbhU+2B$p9!l<#+AM0(>QqVQ?9_ayjyZ4Tb5{P$qk7A4Y*5xDZnSiWN~atJjQ3M;B!5oji2P<n(1b=TF6bP!G7KvAw00JZ_pvU1FN`{4y#Zbv~jVyqb&z`GeCs|m@u%a1u&7matJPEytYRr*yzW_}i~xF%+r;@n$`uH|th?MlANCD`mXRI$r_yC2<ji;bdrI3<O>Cvw)f;xU4^X^nP_bC*Y#4%p8k<4fCoTKqXI;@Dgf8_h(|rh@WN9l%IYQp`?}7J3dP`Fg>yK)cFRf492B=a?arKM{*qLdDtv#rk(E3JRg%Q0nG4O_3>M<HCI(avE}=vXqC|YUTfvzJ4J=BwX>A|MW1y22A+W{)+`$lO161y1R{kStLh+;^vx?%zJtYPZEa4X-%Q%(oEt4j4b1~<UVRwJynFSBjY_O&jlQkW7?m$e!@HHQbMzuS#f-seS-7-oj~#H)m<5&;CBj_KRs3mnmGNPB=a~zBHhLjNFB-&Tf9ratV%Gz6iRY|4qgzbPWD6Vrk8Hb_v4x2Jbvjw10HKz^y7_kkcTKT5)zVL$<>9hbC)BT0~AS@Ex0?J`f{(tB^jPIoD@!WM0(K{G_|Qv6?iwP-cmQ0(3R;$j{ypQUn#`VyU`udoE<omArNg>M&Q;*a8=ag$%LPZ`v2C&lJGmi^jAH27lh;kweOR|xTtS?{c)DxJOC2ITBMA_sv{y}`P2@S!+sH{Z)QkRhw0m9;d>i}6^zgC_^OjVC6>o|t9TV1N^?UKvH)r=&1!%;e9)BO)o3G^VXssxjS53ebA9}$B_yXT=nyR$&;doh;3id3FGYyh;mQ~60++FEkmWXw%_j`&A{A9v!Gp<x^e7b?o!o;;x{a_+mWdN3_01q^ygA~V(F{uSkL`1lR2Q90NSzdP3-90+PAwe_DU^8PBSR6vP6B3ya;Yf|Yl12jnG|n98_(gG+{F=N7I^eScc9t->arVqX9QwKcij){xZe=FBb*%IIs~Tesh@&WNe1<E)HF!l`PNID7dMN8&3uIqvR5Ji;aNZm@OxvTFh*N*6S9s9L%5lpi2){|2MUaCyAd^B{)=UDM5hQcF%5l<6xrNign2l2pbxQvhYBvVrD~4quRW1@Bj4EKQ^HzX{v&jMq@+%~&RR9~e>0$4k-mNTkL3e=A1a+gtL9*PLNQ`D;n;PDk#2oZM0UOjSrR2LSvp{-A!Uk4`)>G&JuIzkvpY6>fvDO&!MJ&XvIWYDj8dHNP;PAmVA|a|@v8G;DGGxXPmm-PK-C1jb$0+Uk=cp$qv>ah;$hDruQV|WkcPJ|VqcT3KdSjBZ%48;CgicbFK<!#n&b+@rnBR46pMtC`T?~uzBHxFb%r3^70i{|rZwn+3At+%CPeTT+!AC$k9}21?>bzg@=)e*buK4Q94KERO<K^C2)wf)FdGh=^)8VFzP*j1qa*#nWsZAxaNni+nATv_1ZgFTga{n(pr}m}7by=qrEx_JLjDx@Ic^kVF@_H)QR*21-PR<qoyVTBaAixc7HYn+Y86A!?vQoMdwb)Om&xM&!q{ly`4M!tE#t!UIyYRoxY6ZyhMvMuRIQiZ<`1BNS{}Pc9Wj$1TaJA%JTo+Kf@8agKvxEWm9{1i7j2X$uG=;8vR4Y1iP38RoRsfQ@p@a~qw;}wMq|~+;KY!<d=c!#Y&A2O7z6muK>^8t5T{>j1q7F1s+h3VKHNTe<M`bUzq_MA63fiYd?Tg~I*rj=olc5uzV}!Xqw&Mw6J~E$d!Km{rbF+^4xtoW8XqHv3KQ2krg-W=(Z%2ry#^(wH2aB5+3t40CV2KO8#GI{#GQDT9D@csW)xsvHm>;u|I?;b;KdLkc_VQy_O@*N&lS4t&Q@6@A$Ayr-<XJCGG?;RL704@3nlE^!@p|=7yCQrt0Of)xm3))Jd|w2S!igkIi^26lLjOZTa++j@CFX7xHkR)E{-KY4>bD%WcaKgohv=qlsoC!ft&Apy!*u3=NGl@AJ?%-6u)^!;N@a(iPMo3CexK4ODls}OhGokRGHS8MwLM^n2~!UD!}zpy`RGM-`OWT4!D^W5d=Vhz+qrWKu8z}6b2Fw3<wp1+co`-{jB%64j<uFMhx%|oyYS|g#get8{EDDl*l=-LmNd?wJ74m70RDutm_OM=7PjtPQZdk$5ML(A`})e9z_M3$*~O)6DvwZOJIUw2KC0IHnBv9Z0n(^8cW+U3~xi(Z1u_+`|AfG1&=^~<5im(rec~v`4=04w`lN3w|jVrDJnEiL!0T4mX6`QxfigR!98>85mZ2<sAuGQ?*7C17A3M)5*pdp-eBLERwhRJjTr-i0^qp2cy45}VNk5AOFZO8t>gb`A_nsY&!q}N&GE00L8>60-YWV=!eJ8OAwlUY^-k1oBM)kqjCM8!z#i4Ly>t2fSi*{mPP8xhe5G5e2@J~{1Gf)DzcZC%)jw(|3Wa#B)4UOmpV)b2iLO{n3qsuc9Q>m%YB9>2;y)$b1C=iJWHd;9DjtYUm3TR%3AGa@07%CDW(eQ57Wn42iqIU15=X4ezMeA%Gd=Er@C#h%6PGnI)dsC<#~k|qSz4z1wLV%2i+AHd)?}Kn_eTw#(|eVn5iOZD_nsw`EcZR}{5Y`p$zCCY2Ln(Bw7HOF1iQ<fC<L1PR=Y>y1nUZFWo6&G<X3SF!-x8<lNgr}ai?}hUXyOLfYKCnJai6K8ph$jz<#&vrV4rDBGM0_T*Exo7#GINi{>7YBnxo-cH4EJCN&ao<~&xjJ*~(_P4rt#|4Ug)l?0|W1+6aoY&`hKTUlF71aX)F(y9dycG4IFnm`om@k9u5@tk0*895R*X%r^*t5+AD3fBH*i!<GD&K&dHm#<KuTk`nxYuTz7h(=G=kjMW)-is7j{QHWHMbp{I`0u0S%KMC6WmkvCR<Q8EGZmR}uyk1BHO&>j#XOer$`r!nvj)L=o~bdMWNJ_?Tk<W@FOxL{-n52H>(ihw(-Q}?WrD9$3?kDN&lg`aTP>JVP5fBE51T;Qzyq)|;M+!pdvw9@l$a=RJzyBYRfgY2dmS;zC`JObg%A$FH*>cF<yaY5ESa*jjQ?-w(vA=C_%`L-MRt)e&j{vTsS1v>@pdW{4>i)L7ji+8sq%K8tw^L80RE88ggB$-ocVE>*a^L-!MVu3?J-yv9uP2Yu9t~GT00B(R)Nc}{6oTbicFtz7%Tnl_HbXiH~#_Sb(}QQ&%2p)J{p<Kj>bnYQ3v<|6#;^R0)a_C>ceGaHklf%O%p?aC#L~NrYCj-)eF)C#XhC~6IoyKeou;h+}{ljkN6kt<zYb#EagxENXKqyoos3nQk9c+=E?%fO9!Lm%a>7C3jXVELl`6z6ch%(fUw-`hy@HTg)%y8aSw)B<0Kd#5RvznIgn1{iYy|!?7V&C@u*3;BII4RTu$6Zo^?U)h<Xo=v<Si+otJ*{B~hIyGsL8GUbTZ_CGdrHGg?Uh>e3~<nad;=PUdVP@RC5t>QAMMi}R0ufaE_T6KB(}UcQM~`Y1_6<6&sUZwJ^nHP$0B(cn&20tAf^p=S`G)l^xU6H&XqghU*iAYOkwPK;c}N{d`f*I0_>cA5bwmLCTK@$_xADC`P3ZR;KYvgWRkXu>o(@eL6SVNFikKD7HdhD1dehC6A6r#Zh<8~B=`<2WSWLiAERLIB5cR;)&|Z!IZ&s5gbCy~+$EukI~LWKWqMcp_MplBkBf)z#6&9i~Qx_IkwHmyQ5gVe{=4T~?~2@UY2*Pg&vw!L9UtSxOVf{yEgObOulcK^p4ta6k7b-WrR1r350?32Tl%iyb^gw&gdlDF)j`mgWFQP5hJ@E~_?92sK3f^=dM>lyaKYIJHLHqq6mA9D_Erx|JqGkPUjwXd9o}6mpiI+rNQ$N|ZSk{`Dy{cA9Mbo;0bf=^P->@CzX<zyRRuxac??ZRKcvHd~x8=yx6;Pqec9Z!a(u+EQF31=4j*2x#(Gd-?>t7mWMd<jyxc=j(4j800NEm9zmsIN`V}a&}1r>0Y5hG`e87+4uLOzv)eUER!nqDk6g&wpv#6rl@seNaWaPFxPsk7+0X!=*I<1$3NPGI>iPGF4F2dG8UJ^VM}Z5+%Om8(PqQP+{rL;OB}cG3G=z<52Fhsf$BToGSIc(Ow`Jo+`qj02gB)W6<O7$Uh{n8=6n)=l$@c^f7B{3%`!g)4x_>83K<>Yxgy*E^&kny{)2N#Vc(MiYjB)*qQyWJ)$5h?HzZX8>J(aCl*Pn;Fw55vd9rgm(7;zGjcdFcLk5g6aN6iRy|ApR{>x_tNa-`J`ld;Ik2(_bD(k3LjNWSZVuXMw4BAql)MIVrS^1=Cr5J9mdlHa=HvyFdFeQl$r?j2`0q@6&4!JoS&<e`AcH!uYV9Y8=!#&gAD5n^{B(7P#s@lcJzsX3E0e46s$5Tw3qA7~lLNW2#Ji!6owY&8G4BU8u(ebL!hYxh3wAejpbW7wSg?eXR<AaLD^XjdBPcaP|WMSkOXz0^%7!Cx4BylX8+&nE+gPwF1O?176VT=E_%410P#K6>+1l&$)9(Dxe^(@ua%sj%pd?>|2+wU=h%WE2UG8h%j<J^CKZCFMWIj9p6@4e`+e`2)h+pGp9ouNLQvvK}DlaqR*16sh>pE^CQUZ2Uzk9kyOaYWlSp5+5D0!Q_(!zu6`joCEoM+G)qO*x%Z`ux{HLEdQd68uSv{zAf``b&9Oe}J$4Im4J?+|fR?`T%@CAY`NCeZzsm3nl$j6RADAjb&R1`mOf9ljY3@Rpl?*L7|C_W4WLkJp0o(jz7j7mug~Z2H*da6i-wQ<2}%0QeA#8s8Q`t;59hsc0U^z;IE@r_uT`L6QmDoExOv_A`%#f4G(7SMw!YDn$JDsMNQJ<)N`2vE2-6~WmRU!)^CnF03OFHa3<7A4ytbjo9>C^F_5;LYzjS!FA|RiTIS0q;*xiAP+DGkq*w)S%x-8+!3RlgjEBG=HZpK(RJn0?1j=FZP!{l%(&J^0??T0!l0Bt*?21=t{-#H{yZNJV_Xypgemh|wjGPF@Kz{1ElAMg&Ai}eo>Sh>FsXlc8A0BtnV~Gr_TTt-oQ4Em6<n=UaQfq$_$SY2V-kDs?f_?V(@`qj+gq4LWSFY^HOniW5wZLC~;zh5yV7KS9VTuQ|z~0?mH^<^Pkcu-EUtgTBi!PZf-ktP`J1gk=<NIr{KzF|K9q#7L+-^)`8zYkR-fU0Ez~eMBL1R3D4z3?>Jwh}L*q>w{pbO*!9INW%@EI?%9_TsB)#UiYCNpuRC<ZJ~CZ1ck0J^`+glc3aS{QZ!#j5LfqnO?3h8~xl6rN@Bu;0sx9@!_}!(Q*1x(PA}7x7FH59IqO-8`4bv#hSz#5GPc5|j&4x%V_B#SbeTH8xoCAA-nMBRZ<l09rakMSv0Gqj&iUJ5CheH1sDvL;T@*C{=W`2!S>Y36lbY4bNZr<NV~W^70$<hOr@HRHpiCSrrEFYv8E;yH(yja|^34OyBb(jxqatQ?#aCm0Dm3TXippuK452%#R;`>r=Q#A|*_5_d-0=0GSWw1}&{pXKmc$S*)DlgaKlj*nwy(j@ml=DaOTt$5~%n1#+Cne0SS;dgkf+?z_NE=m-HB3bnS4Ze)J}8p%2&q`<@1h;(z0w6O-fG2q85fMahf8~OU-jcKAZMjQ<d9Ms}kN>v%+9rz-N%2j~6l`nl}n9?*V0=KBJXcp0~8x;$h5jm)8$*W{5ngR7meaB=#`&<FmbFE(m##%Yv`l)xYkw!kermU*vqPqc}iTzrPv2ogf(4k{}*p^3~BvZgxXvqbr3k><RX~qGHw|nwFKXz|y?@Gc+6)^(kHq|<KG%$~Gsc?_;u%dZkDtG6i2XDM1M!YzMlMqgtdp1-wIr4!{K_w?f81AWwqdJWaBOk@+3;yH!HiZ&3Lh%8hVm6+P*!;B|?jwpXFApbnVoS7hJVaf?Y)e#Yl$#-mlJRyy5e()0(-^&JIxhkwMV?*H0HR>mQn-624_AoLyu6WKo`yZ5cKW|eIgq`0KPI%b2KEG?goxv@Vp7&k-;VfeyqR<r^6};wVAEscBF`J&>sKFwh>lrp>3)r~Gt$?@az<mewFEVV&+1DsNW8~IRshf$idoDtASq<V?a0rDAgdJu7Z=C`ItPoMgQQr{b^7V0nVld7)p$)#wMi@deONDK((d)AjQAb!(CZ+8OS0-(5=L+ex(EDvc_yoOc6WJ;vY^tzJa}g|8zo42{XF4RfX^KH)M!dwKVvGO7tR5o(Hd8b<e)&j<ai^9;}JmNP9GfMt`ydE2ll^4625xbUD4HFepHKptTDOL11>Oax4P|<*gGoXwc%WjnCXj;HaLLKKe<@&Mu$}h0`*_^aEYQE3Yiw~wE9m}`!-%Cw-A-&`>HGMIB)iq>|G4$ss}uRUp6OZv6Y{uKat)q46<O+KX@{F$^^QOsrToLQ(5l=ROn;iaHGpGy_{{d3|3P=#_IB`u4F?5oK(_nQKG8x37LIGdB0e1Vx9C0QYN4PuqNFcq8g!exb6#^T^BN!HgZ8jNQml&1Ko=ndk~zTl<nYz7rU2aYWxBq)FUx3T$?6|LdMz(F2RdW_VcUWTb-b^>kGwiWL8x>p5Lhl#rFXw_a1__%qCW!L=($P4WR`C;1p(&e@w*@jwo@xYR@1@VebO=hZ%6a!}t4I(j}@1m&#BmMJHe>|HHe8!IC|i>W*~rD0dA^zY_+^pW2?ez@IL`{E*sLc|NGdsiGEV8wXTy4pl0lXX#BE-0ZM8%5j}Hs3!zR3ng(xbd;E2mY;k@tYvG~iW^iLU#oe$fDmSn&T`P<DUV{-8w9*UBvQrpq`8d3{g3)t9K+#pp|{rIXHPW<^j5&=dFH$7sgltf;ENO}V!o?rsIdwg-jMrhU?6sb5IJ$h`*KfUNM;yI=}Vh+h9w0M1lJ~l?fNyl%|`~59|@42n9)Zd6_`xcrN32Lwh6XlS3kj-H0B}$cM3-ARjn^AK4TxO5y<`$5S9;!t!Hk)y_+g(@_)=GT#;cOZHklizTlV<>82?BE)w(m7Yw+Q=R89OT9cg@(NvTDg<B6C%l_x`ygNEqt;MdkJrRxLxXa=|{#`7!(u%z$OYV`prJy<e2~GgkTgXVDu&Wyv<E;V<BBJBz<vXRPexI}5Lrvc>BC<YA#X6g4pmmaRI?Yx76($i@cC2acM<8ka;AaDm6#(k6T?%HJL)*ugJiN%~=^#|8f~y8lV-*~@jbLrFG5_YqQ?D%rMW3#iYB~V}jf+VA^t?n2CLf+J(nY_cd9QWlb6maTpOc7>Z?)GmzW?G)qETghp!zDBCohL_^EEMuAFUJFeH>&&Q7_N^+CVm|M?ekGEKYPZO}x;ylwY<ZPTdtOm^JrW{yQ7pJmU<PI$Zr;xzrAj7u?P&_7w)W&=-t01cm{DC&F7Px-c&zN!DfVR6vrnXjTMuXi7%!kP0*W&_Bk@LUBmxkE;0M>qamfXiobU^_X3T{wKr&ifZ}837h?N^)!wsHrd0IOkHYsLhykN6jr8(0rz00TRl+Tqn+020=on&^IhTr+I0A!Wak`qMZr4##ac8H`XsO&M}hPD5XNxta<5(AFQBG-7)?Kv$IgQw+)O|wiAvLub7HdjP6Z%!Le|cz|3B|>l;0LC4Uaf`47T7gU~=(aR>wepkjGO+=(K1A2<d!&Sa`)zq52fg=HhY0vW61s_@F3u$p?AsU56~Cd<GQZgL~Yje$PbWBma=;!Z(c41<?w-n4R;y_nBl&i6kgKzoZmf8gvB@PO(Oi0Wfw@(7r{1t<f&pFIT7oY?%{UuTb}1FRcY3tzYh>Ki?@&mrsE2$Pre8S%&_tOR{4f%Vi7DC)<;1{7>TyV}Fn3(8$Zo>Z_d1(oaz+9*|A?2qxtV>Zo;^1R%}qmc)sabJ4ZF#aP-xJcht;ND%|0)DFECks6??HVH6!O#MBmU?+Y}I^1X(iG<7y0vlqcq}#l>npED;1vBRb3Lsubu0X^!LBU+#HtKG+!beS<Oqu4hdHCu>jx0D*epCJ?Ikf9Xb8ahG4_Ub+rO^r87h&owCtrn&cuCtMG}vdTRfz@QH286>YeAZSef&;1zTxg>Y_OvMn|rP*e+Db`X_Ai%?Cicn?BJfW0&UvFP*|OL5UuFb<hMWUFLO^H$Kv-?$_q_yk41=|=s*xRZQv5HV8b-+{RWQ+hXO-VvgY%S`L{LnN+^=6i#W4k^S@4TaRSrJ#OKP3jI4}G46d@FXVCH2!rFxeYl$xL3hQop7r<j=NIb%Fc1soH58bNHzK*!9*uUgM*47v0PR`>l5b~ZS^z(N~I7CyTwk^W%A-JN+row1KYksh#Zg2NxudewV$JH?g@sMV+XGA7Fb#)OgXyyI<I+r_SE2#-{+lNX8qE?4uari*)Xk4o2uG&2T6Tw4<!Z9E`1ja^b9ffF|T{KEYIv2l|RqQG5krlLz<!7klleUC*ST}bn9`!(F@6;pOcPMe8R4?PUfwIZy5LKMGCcbANyKLfmPN#YXhu7Z_#IlO%y_9$3VIMvVc@}X-s;=;2fV?N_<K9b4Kn^J(B3z{p!1C!fn9tAxBr;&_?mKIuwv0wTm+C^n`M_<ukE5*f_K)unMTz7W%~b{j@Gq3*BsgMvs@K~TYJwy_8wa%`BcpHf4#xQmj{4kL(i@E*0BKqtB2v4nqr2Ul+b;iHPF+DbIE0|LsAu6ac@IlLQ(8!|g>HF%0TJhWT#7kq;cX(QZ3PQw6Jpz119vS&SEOvZ^7x}Z$>hRm%^yeX#2%J@-C)M-B%d-<d)2SJ(U|=5mhdk{kK@7529e2=E@qpgL+skBm(UuC9rgz)2gJ7F>u<w9>$qW4-|9;_?WA8aufQv_5wWo$ylctThXHlIP}ZZSv4iHb#AhZ_mICV<CknJOYFriDABXS7vv6}HjFSPyF+d5Q4zrIW7$Y1H4~$5hc09iqK;l%8Ok_gvL}1!Y(!wbWC%G)1KtwUV1QlpiD>z<7y)FLFTc|Sv2}CoY$LzSrM^NA||6-#JgouD7net1J9)di0jK;izlL$_dTRw^z3v=4i+Zy_0_6$aNC|YN^{;#WJ)_HJ(2m2jy@Sy_C!Nz@L9GW-{kK!q62}_y^OBe6I6PPNMSaxMO@3NS)=GGh70sH%m1CQAL8PcBgGHQ85+x{!ND@!o-MT>N<&QW?eH>$vnpoZxe8>vsL?hLGaahC_#SL_6=seT2r^WkFyLZO!?sbOhL00)1ViIWXfn$Sgff9cvyp(ypH65|MJhGB{KlEYrT*(8<Kn;%+ae7?c5<xlA%Is-qhnKX<w8Sgq-$#u}k>#dDP5*egL8y%S$W5^U-lRLjm7o5tC@H086r_M;}bgk($z=1KBCInZtB6S)PPUDE7mUO%CC1q&Ko#!qe*nhb9w?s*X*);Ap=A2GPhA6qGX0ho<MLuh%hY^zs5J6iXQrI)D`{JYVJ2^e^D<II*^K=Ibj!&hKW8gy1QuGRR2Z`3*xYbo4RQ9nl?sE~N_h`NxY0h5THYq19sbRWdOo2$M%v_AgE=n~qmV=;+CDPTQJ34~e_#kH|k2V0w8#tTTYYv1*i0H{?9q1||{Fdm=BP*+==RSH%J-aS^GHk>gMt)9WN?ylD_xgxUgfZfwPrWt>!03<=`e|s_YxZ0!G^GTNhff#CXosq_jq<JXRGEOWPofsLa+opDTaAZ+92<YOSZF!<?-rhE+e-FO@22y`J3fhy$K9f&>m+b*%aIv~u7R6FisNY8dng+rR|gRC;V0xTEFX>gf{4z({#M{nn@#IFLXI@yM#Uqt*=BOVN_y^OH6_yuj~>UmZ(#Ppy7{bg443TUP?!u*_He5w6&$YhWYZ8q9}-jPI|?z7q{RG;BL#s5S9fKrTc5-~yQ}ht4AIpx*+T(alfwn~yUMFeVX?~u7Lux2;x=+~&RBT|OlhJi+$hw@R=%S<Tw!#R;y*?(?Y0&vJRxL{CuKmQjihcyx_a{VpruILU&mCK!s9z>zv7r5U*1?kd7T})yN@qOWWK?;yr8*B;CA00(c}s;^}Te2XyqbNi%`6ORb$Ne8Bv`9Dl+b;KMb+;^&N&PLNv|XpfLTE9AU**64e_+qKj=;tAC<nHm8c%NTUc-=K>{cV>{6+VjhXl`)Rr;_CkIMK$HS&xNU}s1IenCL3J|qoE!3cJ@2?Y(^_v`?^s%jir+|#$>ItAe)10!+j2ug@NmC>@nkC6UGiP?djTnALWtTVLpyt2gi*dn0?3pe{OycJr>x`TvJ#zG3?#*_{X#9A84u!gszH6~q~UJF3;0m%X<JUmv+}NdK@TBR-T!}{Z{!;r)|~WzY?s`Emr*G?pmqh_<L(5oAGEGzaJn1Wvv(YYw;KuwLfC>oKRXpe&io4n7MDGKssVd207*NEUNTi+vB8La15QY4dMO0@7&k%UYK&bEEDm}BI2oqTbmvDc{OxNKdQ7m`=9m|oTA<kQd3lyJmwDS`9{6ttISHi>=Gn$gCMNQv)RFx#DX2g1Py+~BEbxQw{^(C$+GSnoego_o3HXI?{WBGR+kx$d{{m}iVgXrDY)*mi2cYT@E*(nUMzVmR6i_P8&1GDShZbbY#hO#beAXz(1F;Ve(yt+?qQ^^I^a@^5diO${#CK_{&k<?GH?kIkb4qfx8o(*NXq05P5qH;VqDL?OXr5M2mkG3fkI>>IKa|srwU<lPWfFKleVHuMaN?b=I&htcPK)*!yyGk1?QDYmekR_vilhaSBeeQL8oAlpXEsJ?XEFGmFW}$g_!WI3GW7LRDWCaZpf@c@^tI0ZxV;zgmlo^30ze<ge}Uhl_bw8B+x4dz1<OYkJCP9biR@lcKY%A)s2k|vSUs`c`xDX|s75PaX4(uLA%z(ut&9+hP9CnTR!#eCPVpRkrQa_tFS-Q`bvwnc*V)x8v2H6%aYL3}|36P89$~*C3#%~Y3JdpacI(j(=7M{@f8eBm&6}X}%52Fb>c#XDpzl{Rfc~7StF(hIV{sT;V6XXc@L2~_@}SS)2RYsn-<dCVm(cz+<%Q~R(LoDPt(!h8>I!>JL!m2$uNQae|1enucaaiLL6;ImE^z|a-%H@7XxxqPjZF5gJfWU!j%|I(<P&4fKu>HU^cfmX3b0u-dxT{)T*WFjB-^~bR7AQF{DPuF@ZbZQQV9QEL-wI%1(Z&DY)Xy3FIhDzvclClY8Pbxci2?*_Om-fI_i*EZr7BxC8*AJ29}=Y#b0d>22sGUT(*)bdkBSfi=rQ043u39{6#D<=qdXxkdJ>(f;npDU$$CQ-Fo%B{E1m-pF%Ys<o#(kTM}rh(G)6gCA~+nQU8gRfOR~Lcma;cFc-r=f)gvOC^ddV0XhysiHlQdzi~ky24w;fgfCmeLV^tm9U+qv)D}GxQjLCSo|dhc7eDUHL0^nK@lMHdWqv?XtP<QnBeZS?@X_|!P{Q0s6gW9nOfWf$>v8AGxh@B4pn*hz*Yp=*4;yi#lragJHMeILrap^Ts}G$%Td$r*=<NKlD89%fEurgP!e!t<+S1%7f=-$k1~7j-{~ba9y_V0M7{M;+-<0Z^E7<*q_}ssq=OY{H?6tpqtk1#1lhi9#olZf+4!lq)rc~O)1ZM{#3C@oKSAAJ~L09_;cHm3=)FCCTR&0ARa}RV&nJeoT%l^@GVyG-UIJ!Q0Bn_J<Exd>gov-{;5}T;RKm7W^n|^~8F|}VquDw8K$fWrpMu4U1BV&!R1vsXQcvsNyh~60aTc?(+OHs0+F>c17-iZS;|A^<E!{>(&XQ!DvyGI&UUqBYOPEE5GeIXAcIV(YY>Dj!^2if5<=g6=w+_|yDnq!jxAfiMA_wv|{veYH;ZQ34<AP3|4?FDKq%++`!8OqJ%odhiy@g9sD)<wJ3&$t_O8=?DoDn1j5LRe;hufFqHT^YQMN2}+9u3Vg7<TK@5OJlN5s@9qr4?61@(x@$jAAy0*I1gxH5bw6?1R&(1PiuTe>CXlk8DXD_asZRifz&Ed!%1(pIsfdPKz!XklB_x}!f`M>U(76Cp=}5)FDM@HjG7e51>P0Ch{iaJC57CoKsfZSTeY@8g-3px>!R*!9yG6-fuYYB5^!Jki9Vux-=Mh2^meYwDjK)`*9^;oQeQ<>%E0D+;z-SrOIm^yw`n6w`UYuqBJ&0eSm3kG_y)B6N3gi0SB;N+b7re2{yhQ}UB?JD4YVeD+3fUEsm~*eH)+ID-(#!SKYh?{^iMQv4f@Y@VRzhiNi-_$2W$uvlg6)j+7%)T!B03m8&#*i0bo3Fxxu1p9nwfWFrgSKfPg+vJYhCPy)DN|*s1TWXiwxZcA!lLL8+*IFrO7#dhTf_=S!cF>`#D9MG9{0spw?0A2DAd!3V?j9*ic<UqPumBh@&_+)HMskG2g*opU5Hh3IwSNP@MaS9XUgDgOR*0t;Nb9X8i7BZaQU3eHttZ=A@R6`O;#=prd!9@diOjaxmrqgGE2XYC1zAl71Sx9UaX1ODG62_8nWn@qKqoBkEzWb7E=6kQrBnC!A|N#U1+a7FiFi?3Xr`!SCtPkKvD@Xl^VE=1fb@d=Wm+L)cn*_lIDq&GFe#4ihDi!HG4uc;-I5=!A51(;9uno2Q2>}OzMNF9k08%LEJgEa6T!JBFn3^ie5l|3r~Wv}}l4#SVPGSA0kC2K89<naz-QS>Ekk62DpQT=9#nL)3TSbZ^@cjy99X*YtF4L%6Xlu!b6?vYo`uGS(u!xB~qYt;#0xBnzVaO(NIRmU5@q&jfXtz>v?t>NpDY(RsY@PfO{T`UkY9Ds8k$P(x#T_OO!)zj#Uym=ihDtdyL5frVD=7`fMQ%E@5wP_wxAva!B&Qv)SU}oZew2fFP43qI6TP!Oz%Wk3vvAOs(>k|L~K3Lpi71D6S2ywMz5`VMaMyrFtl}}@>Vfk8S7r>z#^G<VHs+3A$kT*raF(+TlX7>eZUG9%?p30?|n{x#?L3STp=VPPLO6Qp%`h*ZhZ(+vcpr`WVmpMIhn3#ZoEeR@SeY=#Sx8)GIW?S}v<|WtUx%OT7Kw2d2eB`d|A)INhnaOd?Ky;u^gVzNM5*Qd46m<h4A+0nm_?AhBTEXzixC3yIh0$*(0+ml>#vV$Dyyd#VMb0>F(c~cyFUqk&)Y^ZolFl8$SP&??Q5Fnzz>xh5{34A*&0nDGVvOyaFUJ_QUtWNlS+n8eH&6pIiPU2NnQZVj!+b^yN`oqbD*Ne8c-f;AW={XXEYr+J%p^z&@(~!o!hrWPT&W5JW?tm-^tre<l*B(dztqT2isT~V2$Hx;uiDBx)i_xvtE^Ivk;;Km8$#{a?;;T*0LzK>f*H|y8YD6*hxLl+JzrSB-vV3X&!xN~5FQ7WO;okc3}^L{WSAaSRrzZY&A=ntz|v9hXv)0{Lmo)!##mIi;(FI{Df0;ZYQPe3xQ_}PspC)bFMLV_U8aUN$<8z)`~$)Nm|@17`@?%@LNvU-pjayLD$GDOM696#pX!HJ+GZ}VIGP|7FeS{i$Nddi)zXI9oUA#g4#grd+i391B4ibe&C=xMXCQw0rs$hzz<9aPc*biUH;@bU;x+fBqnO4K=1+NzRaUPMvZDwe-IK-8KASmCAr5Cy>_Lo>PI9P$FGs(*@wyTSEWm-?d9wR-YQ?7AsyB>j;t9eaPsPmTan-B8Gv$UzWopm0J^=g{PBqqi@QNRMi*g-jw;spbVe1YMdW8$>V<DUq#XO*uWFmVijEQfnu6acRfIp|>?SK|&(ACqQWXte4?ivL7CGJ_2K8DT&{sQZ$`s)x*!-eaMMRTyo0bDO(!hi6ZPnS@QeO72ap9&n*4!cf?#Hr9*Qtmq*y;`;x%c7|!vRNx^K32_?9Rc)qC5+c7PphJtHb*o9C)Rh}=jWTc5MKW4B4vzP3#l|~7U@jYjh<#VK$j>q5&&L28kB&92K2M-0qE4m_b~ED0`itGBHZO%9zemDX}gXu2NeYORyQjzL=c>6$b#YpxXNXD#-F4F(XGxQv6BQg6Fn{?rMUAW*h10#K_<ubx#B5CCO&}NTHn+H&7CDt_Fs__+LA(g#jiK$&FPj1)^wxYtREj-w|C72K_6rIzSc3jTQL-TWZJ#z0=5{lc)DgN=(Snko&dEU8{Q}Hg4j7(I?b$hWQq{L(7Rq;1u<0k5MeRB&7Y`hcc65w=CU{I-ANVT$e>>Kn(b>9FA3V^QgGw^knmku(Je*6_EHU;eg+v~zq}>Ny)f4@{m;NZ|8Tq+@;B>et758z2L8i*{3BQ~@P)<#EwZgG%fkzBq_wvbo29Zl5NCg9eWpmv4+54yxjHBaGbMyQ%obt$Jm%aIG(nGb5O@y;ZxN*k1XISY@%3~vj_xg=Tc4W0!z=ISvZlqL)Sif$53R=1@YG%<StTTe#y~Vk%Ix?gUGh<vC?e9T_kY%SWAo*Uz*30Rk3*-bI5=&i2YX?6t|4kq9Aq+k?wWu;BDJg?lft~mC^_`6t)us-3D*9C%@qwkC%{*y{=d%<e?GzNfJ^>$+TQd84#3MlPxx}W-GEsNfCr;xt{(gh+M$WoLBg<_4-W=2bj6-NKL<s?;5j-I+@nmEmWVVx1!$CF@cA>HK>%5VHNCv4tM@-Z8<yAo+Ih>n+8DYur=oC;L*0G5O|+Sq!H6bUchHHGF8@+@N1y1mKmvz!<HcTPZNe8FaT|8doO!B_=58WJD;{u`hd}8vr75}Q%o>q89mM#@YSl|TU?&S03Cv-Ty3{jd>k_6VIQ@We(_Cs>U0f&YOrS_Dix%y)sO>oj7bqd|)T6{vVlit1MFgaehPonaonSK7ia>Nir{P1xC5;-iFu(J-E!B~F=7%(})`DEmR7lI2KJ1CXc0Fqa1U=UHZiJ)1;|aK?(Z^#98kl}Pld5#iEC&GcY#ZJYql4;NpfYpP)pS@gX#3RU%J-=0@kquDslr{Hdv3;+4I4MdFxk2wua^924UK`iL5|h)6gwH#1go~*w$OJo0r*!2Nc|KyOAlV`6w{$LhWeg~QUnH*4c$jfiRpliocSFC$<6$%0d1+-(z#$1^C6)iS3%>(P~*r#Wy0onBB(`^h7n<);p($eT14A!=u%;0N1-Wr-F3O6mwJdoc_1gunJV(?lOYfM0K(#MN%`j#xkGs<=Zb8%bMT?OZIG~%@z%<#uwC3m?h<D^;9I1ukF;Uz_eox^NP#P!-HiQ*aP^29c)!Q{w|b22F>rY9wH6%A9}&|Is4y%s?uy;vK4vW;u^bLK6c>}@+WLmuQ!tFkK~*$_;46+Xm|US<`u!e*_$kVAqv+X+l>($Q+>pyl4xqS>(IX|y#Wp5&5A(cU0v0lOCFtz0(=)SoCp#w^7$uT6Q$6}A!>lUSfYmNEf$Z#-C7C8C-2k{l-$!54$u_4Q<w1TS`$t3gQ9&2;O6s$V5%NlP*|AW&*3j09#5=v5Oh=f?0EpENtHb3v+$}Ve%gWO8%)*<Y)pCPca6qe^pgAJ@5q%UKq9AsoVK7_;$lZwncWsylW`c7I8EGr<<<yeZXdvUzlV}7zWnoW92}8bz>B&jBdys<IY}28g;oxD<NrUT_3@D)KyYcQ<0bT5GBOUfMz!GOLZJty!8ANcg9Vc)Dg<(_qwB1YD{kN1D9!mo}@xC3mW|-?$VXn|jFM+6RDN*__a}_(aT!BwkEddA5SdK%cyE|R|F5#z_Kb`V6zWDSI%pk?$V?5SEN($2=Z-F6BFfWh+A?!&mK3{m|<Bm@UH_+;!u0~>`%kfM#x12|@B5Ky-Xrdlhtu%eS<U5%pDebghK&imA3_t`C2E=YWi>mm0yqPNB)D(eBCqI3YGy;;AP#I*n@PLak+<S=6O*@}ibARZm2UfV?_@7S2kB+pan`{9?unc0jj_aN#JP7<I0Q<JFre38#QV}jwHU;$kJ6YuCJ12$&Ksu-9sfjgfyi2}R{bKm*Z64GITNF-}o)0p+I?;D&|3M3-4_hKhf&;iUh(JsyY=<w&$GzM)Wu2auwxSthi_RaH{A(vqpO<D7JyqK65pG;fJE~>&PRANYk8UapI&e#XYKW?RRFOkRZXc-l2=8-=uZ>!pqy)R^Mp=Q+>Jt9&q`iQ*5un_GbbM@hszpnIj(au5r)B6tJYfGDbt%NM+y@6UKM!Epcn&CcnheJPnSFWQq`)!4<|_$^;)5PM-0d=D6MSNq5K*t%3IV~-DuO?TGf@Yy4bhp@9y}3Bz==U{h356l67bvf0ALXvRQ?s9_5TUG^#)>=0TJCxXR%esp_^le^y0(@>0DdXIGqHW!rN2(wRmAtrN&nt`(^--OAV*B!wvI1KGcD6f8MtK2-ns?J+nU;zonuz_A()a&$v9LHF_Q<B=TLb)quEUpF2sp(@Or6vQ40aQB}XrmZ0{VLeGR6&%HQuZQ9To49sfbnpxw1DBdwSW99rmI;R)1apTgLClog<cZUJBRqbI?ne%!Il?VGzYo1dZX<L~=wSd*;CtXW1hru|(&zFrS*TZlfR(ErK#FN(la@=~NK+8#F3g>2$(Y=j;XzD`Ea|vY8RwB^FvD=1oh=LEVOlu@|Rl6_-qP_FV9m*3qqmW8Z8O?66kZihB7^diC3C{&asMWyU9Iu<GGO7b_B9K>UwNF<S<K<GOB@7LO0I5;)1%+98$=}AIiOLD9pHnOYj2@3ev`r;E`WwQTgC3@yP)KwOzv#|m0X-j^<j*W#P8^Q&BkAt;uLA-r<(EK$tQLPVy4Bd&n9u4yb0fV9PN7}m{ZS9@D{gKmY!0xy2)vSt)Mz&wDG`wab`wu^Tj-WPs!F@|Q5+=R{0yfy{nQ<Xeejm!>1FV<h2^49b-H;8dxErmdUsd0Q!U2lkyjFCIY1OpaL*OwG2cJH0G0aJVL5wYq!E5AHd<%ru8>cLkTo4a$C4%>n0+L_N;3Wyc^ZSlvT~3k8Dk?n>(a3>4)6I#A<M+umD3HVg(}ihKk67~ZR~I6NDM|7J+PtVkw!qCj)5CJD2rIXAPC_Q^VY?s(weZ>nqC_x`5PO}%L^w7twJb?XvfPy8flGA$-NJaW9-lQt-}IlSnW4b1fjyi*Vsn0*z*QFj42+BB}D|II$=x=V!rlJbQCLe_6h2D)Y+vVZiO;~V2pOF;A$3+?YU);%SfW~e$Dv{iuAspSVr%V&5<J8iy<@4Meb*1Z*3R7t&J+57&mq{BKfOV?-t@{nVK(OwyGvbIma&GSrlG2>I&awu^BZO+ne2(+?tV_6V<%S0fZQj@~(<_W4?03SJp#eXS4-B*MJHo6c$ivLu>Yn-H~kgfA?zBt1!@Vz_*q2kp>~MfF|O4K2t1`pMOlDRVJX;viJ|HTx@H{@xAB;<b!B#YuPoOdDPPFgY4SWOSnd!6h+F{E!c{*C%|$Q<HZ+Ofy844C8|FX7IEV{#@2}ODT-&CM-YSn&t5)92~w$svJKXA%VPj*;(~BPeJC_0h__R2z#bwvb*y*punP(~Z???54MPxbJxdJ839{~^>*Fn2A72ZnT<`E$lbjKC`blAx*Tro%A~gS-d6JCULV=zVvL{`pqYobQ)gfMKv_D=sw1E-r*Xn+@t&Lj*cp3|4I$+3E*e(<kj5O?0f#VZL*zSOTX*qrCt6!dRhTA{=K!?<HdNt9|@E(E!&*O}dCh~s^tC~c`4GT^<q^rk^d8AQ~m!sN{;C49tWW2qD*0^W{4_!@6U9^TzqjM9Ij$$kWr?XL)yJ%?1c10+-AhC0oYJOI};xfC*FnwPqrx+I?i(sLmhj_hXwcxb^@||yzW{bWh7Jo7{5>KpDlus998+}OOS^3obMeV_Fie>8$Y!@Oy>=MWsKzt`cLV&*(BD}I>C5vi?VldbItd5TEi5k)LRdw3%9}gZc?IsgOFE{jdN2!daoGI)X@OIbJ5;3qNKJ$Uo*sI6+ya;Rr&ev!-OkHe+;W{e!4|bADwJlY8)eR}<CB4iy)Je9NZZ@{WdVi$BGA0UYoGTa_)X)kmQ=Nvuh>-?)7O|_>-6mSOpanqj)*OkUM*V*si9%1J>F}d1bmymcj!LJ8=>})dA9X3l3&TtiK4wcOIQ1m&ywg|8ee^^$c~(&b5E7j~L={xYy+BmCw$S7-p-)GIl=>uzI0=irJ<Mj%e&!%!zAxeuJ@qGIfV?ZYz?t)~p#?Cz*}N7Zp?YmPLe3)}i*5Cqhsjb51NE4SZqtRgn(9{5nE;MGK02*A^QbRZ^shEduW4~Pi#C%z&;H%?$vRdNVJ2FL6f#C5-%EyYQF`O19Uk*>z9lE&F>)pdcnbDN$)uuL3|J8mSimunlT4q#eB|jb|J7wL8NQO>LZJT<Wx93JAXESmN$kTGMh<WQhXgjm(}K^Z?aGv3ios(xt_-`g4jio|a;2~8tH~JSjskDp467xhO`UlyTQux<d8Yzih1h+)z_|huZu~asOLLO%o|H>Dw`4)I4%9d@XIfnNcFG7t%}L}5Ao=}HWyp+$1%t3+Kofzfva(fN=iR_bGuGiPpx}C6dHJD+76@;+t+Q)%)X?F{3BNc)+f5q|Gl67<V9lA7xWT<|b?cwbS`=@bAl?!QFtd%j6h8wvdrj<)8-ycQQ@mVzL7^<3#jpgP2-C<7AEqrB{xX_^0R4*Ql;JLuXhZQqm}68jQYG&uQD;bxzzjr*-BtKU?A*#@HfmO);Fg{#cluWb;|d|?2)(x>XSGgAq;q7ec2R#8%;B+UuxethTf^}SzqBT~i>Htqc`>8DT}!dY&iFZew1`Lb+8m)k4!sH~vM7oCQQ+9H?Q_Kfjj`n&K#m+dzUKHR1J}_`>8yk5J%#A#w_eB(DhT$(Mq9s|;n?vb&SeX<)UY9ZUz>P^V9A#kruxFMfTXcUvMBOmKwmVnv}VbGNcuz67k}vwaiQ#QD|-Q|5nV&rETR{l;Iq6fB;c53c45iT-nL<K8?OvYT)Pi{HRS*Q4;zu5OoHb4dNFFc%B+m*a-#TWlr~6polZOQp0rDgnlqd<0A|e8HKoops+8zM!y^dP{gbGAC#=};<VtTntN~q<#C@pJ?=+T+DcD)W*GPQ2eWrT$GkbgMKlmRLDFKDzYY`_IZaady&b#s^UstkVIky>yMC|c^QkyRGOiI@5yK!;Q<b#`6-U^tX0fVv8dJWHHNK{+1v!=L4)}d88uq0t(sS28~G>D`<TN(sWs3%Rm5<vD|@Ge_?Utk6smrkB$hmR+5=Iwi6P$Z-yvWu3m#rl)O(TTs68-zi4AmHV3M|o7O#~&_m72xF!$7&LtzI}L{6J%-M9F5cPk?6=aY<<vB8m`=cl*gtDuKA}pr%cO1voI*(T1=PnG=O7R2g;$)vkqNvP-2S}Q~P?u4$oRLi>hE)<d8Amy4N)bntbnkOJU?8io1AP7t)?u#ZA0M-%5zKQ#&=-pBG&)S4)&T<iysqyh%F%jS6lBy~C0*1I%mt^3-{o6ZB{jXtS8oeH$p1cRr65*5x#f_IQ~`wG(2TZnTS*5m`uqIjY&}*$NKfgH=i7HVDSQ<Z$5=^mJCoqIJQ`oH9%Hht07_TA!HNez#+rgtUqs@XP!y^2tyQ3G1hnF&zZLA^i6N@+E%UPu~bLi#7(Y#+{ai6=K8~w&Ar(J&_*Wjq7BWI!GLlSDCJBP$`5;&K<<CJ!}0KQYdaYvRQ8d34U}UQ;FhUxe*I`J~)>)b$J!hzo&+7gE-M_-K>4rW2t)vFs5$znJ-{WmOgt3#^MLfedURo+SY|fHas=;k|XbrD|_-_LULxL{+|H1`VjTw9$1ecF57!l4flO5C#76H>J>KaHox#jy}@A+wzFg{Zt{?#P&C_l{#r^i(wBWTG}as;mrEB}w8B3ty1LY!u)nZ%p9h5;a1)l$&|#ytji#_6n>?&Z7i<m0Cvmrb*95H4T-+~!DR4ywDoY*);ZGExWdm<qMvu_cxtO2YRtR83p+JUG1N*?qL>0fn;{t_;Ss;K?DfHQcnq-g=dUvI$5W~R)%ayjV7fN$1N(RN})~}zmiM^n4Z=Qen@8o<Ekd%0p@e?6MZk+zjI*(5(K818Hze9aJP;eJ0n`OD(BwZ1dnZqNxW2RIw+$@af9pT>TceV_}pc<wn^$VkB*$9A1%{n;cIYat!mgR#A_7%v5(c#laX1vl5^o6ZA`4qZOXGe!KV2k+`ZI%Yp(+7zNy|Y$W;PJhY{=0=TP$^J*Jm^S!K4ek+ccGqWBE8Msk?FHuPUTO)arF`+*UOl!V>eLI(|1yi_n@L+bPhAdd>&9h-l_cQw>B@}@doLDvQ@2EBb5eXSx1uxQdjjYWA>=<@G>oo7ddt8rz_&goS-Z`1Ve22QB;RJDVA<RSc6qU43#_tIH*u!ljv71qXBy4TkW=4ss`G7VxtXOX)xM?(TYUn;rl@cmq*ssbl?MLJ%l*(2Ldp_;>!{MPt<DZR6Se*^Ac`i32i9_5f}=vJIB`kXes0{VGa4-;jJ^WatVscjD}a-Y2Jhp0QOO+j823QwW%7ds3WEm&K#Q-AB%wbs{0^0cnIk1TuhP*2}6@r%(Z8WldY%Pk@_~XHmwdCA^`qGX%ji=h$!X;d}n~mpEntxz!oyV4mnhcs0jr-sABd6^n~nXEfn7FUtB-3pWiDr?s@YPNhD*2!fZN$0gwQ`)Qd@Vb{V#!f5?90?UhslSTL?(w)mejH3NlJK!Ynu^O5Q5{beO<)a%7pj}nEE5u{MY8lZ?iiDNiG44EM)MR{37Xq0fGfE??^kr%imBwb4hxFMr;<OriEnrNCw+7hq`{9^5YjIn$ovKVnKp+-`Rb$O+LsaYL%=&y^<`6!}}$nkB~tdl026Ll*&rNkmR5S3a4yTMC;ERNY|3??vv<ZD13)SwQR45d?0vj?p1X@c`oD6iP!et}a+rU?=ZPxoBeTQe@6@YOHOwxoT>BJ{^G^KB^OXXhw_JUzbWYBs1G{SU@*+Jyrtln_uN8XqF|v-sH2N--6Z7>($`L?@2nz`}k&eFeh2qD6(Y3YoQqKsc#aW%2b^(Bs_)1INt*Vy1o;=L>^fz*62;T7T{u_F*_+f?S2|ywR)7=yLwyUvOuMcz(%P-rbr)F*28AELDjsc;nMZ!q}B04g4Cju)eAGe-~G%ACsy$BNv%;Jr7{qG1omc8pcE$a*<pMH_GVc2rY>LJAkyxer$giJ_fl%_@W8f!SwRUkckS?t74GXXt}6n77v_@m?)F_xHl|0*aB-)3WP|8>V+7`6|clG`Ku&QL-2$$sl+Yj4mG1i(u>{tC$#wB@A<PBN&no8aB9#=ELYD2iO1)VO#x2TT=%)LOcJB``L4No+zYU;CrkbC3HD6DDc$z=JFmc(0HX8~``5J|E-^Q1YH(%dt4JiaCj!XpAbTFbfs+*a38u8rL<Gw>G&j)PQZ)hx77fe>>*W-Y<?q%#{;v+aPwT;{?yVyV%oMBp50hKjVp$A(GAxuI^t9<tGKZk<sLen<W*JUirMf*}6tFC@RqI3Me!Rk{VypiEDK-|e8x=^I3O9dThQO>1cO<4IUNtcg?XBrwdT}IS<Eo~uB?SraTC!^RO>;Yd@U{SOS{SJ~+K4@!#M-Y6a6LXmCO<IzsWJ%QIg14F5$F6d{Z;q$TGz`?46y)|#0)`indoKh!cBBc5+k{QD>q!~-WdSft;#l4g(D8LJ@wRY+1F`hEl1#9ZtVypAD)?Nrj!9o$CVxAmJRLyC}LMOC(~^Q1%}@zU+ILyqr&tO_0EnAAyOR8hu5wo!9P>ppFzr@jzH|=)g|;_*Ius;OHgFVm0O4^@A&epDlJ$d!or?XjA%1GZ<0GjV&J~bjZwtZYheTYnDv+aW}bVeP}sEF;=VmEgrak>1?-~Zn<y7rn1$~-i}V(Kh1*FDPIhprfLYm>(hbpDoQ!<tsQ1IFh5BHdJqIzeTxGbc?t_LI^28amnDFRvekyU0NCjFbT_MdQGB6>w^fq>h>~sHrBIC)J!CL>3$RGn8N8)%j_fEr+s&EQhVbBRSUL5TR9mZ_}SrRG7BVyI0|NBTMgYG?pXD@ubLIZF=S78N!fGe6jLBj<1^!~Va3i<48I*3na`x5ZR*z|=wGHy_$X`QZFM?aI=l&HzaqcfN7kNY;YP`{4GQOCu4tBA?wR6_d;*uRT6V!#O~qe%yUyf+KH5hcPs9?3q@xrkQ05~<A8GAN0V7}NjKvJ_hR{}qh998HJ-i93M>fY`6F4!0N>iXeg5yl4uL-mw`&iI!8}j6HPw>^JaJ4DQ!!cQzdK5rqaZ>-(DB)57wU{^w<qcEg+bVN92#hk8Txg>By(n%1>Mkjt)T7nRgGYg+{YOw1WW>I9Cp(3>j2TqgJ?86{s}jd}^b12LpPARQGG_IFG~q1ThI9X4E?tjYt78;o;%i3SnhP4ag>->Ta#5D7Dxu3fDZ1U{S7tg&;NRLB}ZId}sfJcik^$leDB#|Aq`GbN$lG6BD1A~|S9)V=tgA?ceeu*OA#$}3RiB2wZ89@8wqpBKBXan!E_{FFPeuLyoqD5|z=GV@gajjKIV{)bwo7wF3Ka}oA{IG4A5?pvxTrQ%r-6HW*SyEZssk+#NuGAyZO_j2&F5V`VNXvt*%Cw7-voG=^E?o&{PH)h!BolSK!d}cX$K=?Y(h2Wei3difG)JkTjamXBSID+O+WXaI@{A}EfmJ!Ou<w5es2jB<*1F~G9n!8)|SCuFc?UUoQl%b<b23G|>0Tu$PFriGh>&~E0QXzvC)Rw(_=gS<N28=EkfBrNHT=#(ELW7YU;bqG6lQr!4IIDN-F#=5)^#@T!TnIC=fqH+OFagiDetk2_hQ<#cj)Rr`(ValYxGg9D1mW)sCPJClmLNfsPIdZhv9K<(%<Rg4I~2j2GtP0-C!14gCBrJ;Za@+aK_`FqrowDeaf!k_;SbH8`)bZ?J(=w8BOW$oR$QXpQI$RTMm6I~!z1fWG_MS79+kPSN(d(@xSios%rNA^F{j75D@tv*jo@^}H+jpbo?B%P{sa$(i=sG?zV*@^H?tur$m)IsNa;F_TmeC;uuc-T7)V--aXhUaV<VI?rnqwqp=yT0cy+`)KS@&jIYt8_kM>%}+H$B+AJY4}_t+3p7K*+FJ+lojKJ8|C)qG%b>!I?)rm2nu0kJ~K^h7+Q8r}TaMq0sZ>_vb-jYOYTF-?Gr4R#b?y44Rf84Why51W8t8E=^_c|Kw2^Y2r&7QP;qUq}NKN&^pZrfhx2*WKpTHbSD!HTfNdvGeW9t9}Tx*U{q?<eWPTw<ekrQT$yyY^`qyp)*p!V3#@zKG__@WRoSV0}$4i0dg!ijZRj${M<pbDv|gEny@N#jl~WdyDvUM>Fg7(!d<)KpEsV&w<r<}g#!nCGqbr#J*OTgt0Sf;1r2l=yMF@fvOwC2Ksso$M*_cYcEqGr_SKFA;U7iofu?xNr-mt=21$2Gi<Xa^9i*i1K-@?&LBMMX=rBfL01esB2*>%wC2Vmvx`ML{NFK+xUZyg>eGAUuqQK7VF~kVLvXd-BuOnT@6IiJ}Ug!UK=bhoLqPEe?4=rwVZ3?sv_5^hgDLmEt;}7IaA@ll2SVPFt{YA*`ww{CqNcC0D`5iH5z5T$_6_?#fXkB%Shgum@@hIVcOnI@AOM1h~o(H>zw8G%%ue>BDv?z^*Sz7O-1}d?*`!G4Hx}vJ;X_@7nF=CAUMGkDduW3Dg$(RZr+LhYJq9HZDTw0sGI~ONG`edQ&`I1R=8<I9TmPH_`k<1EwbOd2X4b$5qD%hlJuqaXP|Jw60#z)@w^m#;(D&4PH)N?Wiu#(Sj$HkMFl!7QAIuh`5OgsJH5OaA(1v<VyMXpdV+6Q2yj`0#rmVy*)dT*71X_G~Y1O=xg4dzOH)7@a-YA3dh5Tu8_N&7>FG~n3<4v9dZhaXJ-4L;a9y8-S^UDUvZCqSDAN5>kaRf~XMmF}UWdbuslhjX$Y&$d>>$|GNcAwfJu1`JwKq}WFzO@l(JEVP;-)vg<S$OHtF!Xgf)@W2k=M!$0?NkSduAg{F*T4^P|h+d1lQ^k@u$>=5Bu#e)UetI=+)shsB9NS>E(hJ)iiPQinv&ydq=bM<#sOiJ9CHW_ENJSKG952Fy(qWZ$H!opMUUzK|wWxi4;y++CmKgZMj0`3|sL83;wIKe7Dh@79kOM8EL+V*~Q)_8$$y9DOf=sSQWVF{%9z+TZ@P?=9a2}=@?L)7P8HuuYGCn1rhPQosBxp_b_D$fUFNJ2-mGh|(JX5Zn{=1i)5p7x)^g@3i6&s>w``V_tUCg}1T*|HEkEry@phWPa5Q;h5B_q-7L=KyX(=<x?KlI;#d;t?cLa5A^R1xTbz8Ohtn1)K5%@t-5aug3GTzXz876YULqL7;$)c_}`KmNS}-&Lecm}8a6>o1Hp6>|SzebPyYKs+oomH1w?j8Inqagu79|2cu#Nh2&tMK<YMZ_!XW(d}{6%U4xMWz3!Q(C`I3RaRoZ0u1SG!SQ^ultd#4&l;u*{6UOnd;B2E5RoB>f%mk&>v)rCC5bJ1f~|AdT42G7cC^Id?7@AVYDCAAnmL)Mv`n;!_iRIkk$Yf@&vr4`C7WUHsqf*N2NfzpvzXFFBIHp<>13(IMgu3ut2#+Xj`|;(;xIDqL)TRnm24pDugJb-&71)~>F+$4<Keqa57ax6Yo2#8p3L~Q0k?cZG-ViS(6avZq8{Eq4F<H69G#tl@(Ca5z*fM}l3EYH1RkzE3o8i0PZ?0>(D18arz~7i-C+jZEhF*0*zPPV-aLmbA>r7S$?i75D(_{O=pj!btOG|eV0b*Ob!wq${yH~E&GN8uyfK4jQ|d){-gg*fl9fM;Jlrb__~ZF`WP{`fIw#dAF%AmMYq4YENh=6h<l3P7h>$ycfZ?nQ9{kVy(}M_X$7RvIydSdeP#w)KYa`iSYPj4EXjb(I74C>wM<ZHFzo{TsCeK<g|66uGNjIltW?qz8UBSL&bwx*%v+3>d!-N>^Q4CH~!qL9N%gXY7%w##GQaZC`1kBUbn0lc-@w+#WZSLqj4w1Uy$+MIT{fTn*Gb0rHmuWg>5Q0s^7;h!mFYBR69|ruARGxk!BM272KV^g205?-F(Y{YI@)eVCn<M9^Th?7Cu&UcK^UP55iLEIkajU5FsDjM<fI&0}#uex>pf4ziu$S2)j0`LpT&(eg4bKpmzL_3XUUsK^TNs3z6GAINjwRu}TGFsteu4C!rdTE>SdlJQ0r_wtdK@!sNEMiZfY`|G!)a<u2*3n5-q^onJ)hkYJV&ZK)1VR}Xz(6B1lAuqk2ej?KqVYwMQYpiM*8sdZ?c_EaYf94pT@t1EFodJ)&rKsTgbIKX!z-`<EELQ7&d>d1f#k(RW{nsLv+`K$H{aXWpw_~Qi^52h`Y`Qa**6Ku?+C}!q9WyR;mC!X~3%549A}ED;l!^DZZ)4tOrrd?KES)=XHC9e76WLd;${QF5a?Xg<|8SsfW6Y9ZATp@<mQk8wUT$q59HqmRM`QeD7chw@e;kfTMaRg&jLs;%l63zAa5;#H&d|P2Jd~{XGxpa9<b&&w8LaRkE>iY%Jnx4j6?DAP8Pc`!-j(?hN4Sdt(UfCD~d49V+q}P0|U@oRVTfYCW^~02k~x1Wxenm5^K9uW(}{mJpYPo=Vz|J#edkU?Ms?$&j0<4o6Pw!CZQ4%hK(#dinwYtz?jVt>#K7#Jq>L5EaR42^{HrfJCEW0!Q(!U>tPc?&HFBCdwm9(ji6l4l<XZ?&{HWm}t^BaL2vl$C&=l3j@ADP-%TJ+q#x4zV=g3&O?E;T{rc{6i^I(Ky3x#JQQ(?@clVI?e-mu;Q971rhkp6kJ}3bXBNUE6EcM<=uInKcRw5kWI+HH(?B5*(>DAni~;zpE>{0uG1tg+oIF<8-?yn0MNo(U095e|H2^pOIRLIdWVc%n68(ia&epoHV{CPmy|Ni+o{8SlZO9wL5Zc`MVg#lS2rbiY-r^@=;R@%ig&!^SQUMbwRBYVFS*qYROF6|Rn!Mv^r{fc<V5xAVk$0i}up^&P6QA#W^|dUPxyBr;GS+@CT9N_(pa;HZ^h!t7T+85ewhTuB)%nlNFhhPC5+<~@Za&XwD-W}{90w#Waa8Z92Z$ZSU=5=DVoSdS)lv$f>Ns^}g_9`O>A{SuADDxZ@<jY|IViJWN~JiF_q#7mPZ8&fAn1*HH0M(QAepJ34T96W0<K4CH?<aG?Jo-xtvzVh51&TH#vuMQ77RN1qPk44unU<u9Nx0ZU|g)mdfBt^7Wo(94de-V8Nu^HEMdsQ+f%VM4b5%2`4Avl;6LQJ5_9OtI~}Z7rg5rJI8uqSv0x)O81M2Hab2K)LV=Dd{<iH1O4Uk{VSzKT1nA?hV$e};#05wY8;c{u)Ru&3gAM<j<H>c<k484vEKPjfahtW%@S!7q!m86p#!Ze5C_51-Cj;?xxL9zQ)N$QxmDgj0-RdfYPa`cOB2!qMyH>v8+{>br0R)9P&ZziuY~sq7bfO3VvDIQL^&ItIMBK9hDzxkd2yFyo5DlAakC>wRnYpxeWq3N?tXWxJZdOZ6?jVEL)SLD155<5iDTZuG`Yw65KIV;~<j!NbGu;RSj<VO{2;8L~nmtQ0pYNh#15(?XaEV9d0(9FylJ<3DStuy5&j)Ud9nC%$fYxclaJE!3$)vdWZYsGcxCnjYs0Ze%INPcaf{~q#&>k*e&SF|ZuMkwtx?kR$EBr~K?+q5D?Ohtf_rF(gD%8nKm~@>}2r<OFRshEbA}owR-T9+1iwQd&RuodOgi@YEWkby+D_Q@-X~pD%6VX5XG0(3Ak%00rc%n4ow-|^S3M}VlCf<H9fDdCpj0bCWrPkRm;p4v)fs6w^M#Xs)$QzIixWCt&qe!A?Mp~)WPwl~FulE(DPm|j4eO-5z2HE@SJy1Lv(W-@1Mdpip*-rJ$7KVBS{L2X;&Lh9AMP-~F2i__Ij1iLy`D=co3to}T>Nz%I)2y{t&7)^hg`t^`ocarni;<&wRLqQV$Y80`trLXzjZ~l!vW*)kh`rT<^Ul&t66g$z*xcO~a;fo#HLAUzw#7Nk_k<BEvJBQ1mbDD~+z1tD`CXkr007x}Mt~bbiC_Knp`R)$H@_N_?*!@pvWf8S=hUk!dy|9vLlG`hKrZzE%j(0QQ=tU%k64cYTf%sR@LaWZydc5Z#A^yhL?JX+c1URFE)=JKH#3}jg-KBgj64Z!Ps{2s$)u0KRK#0z%A+ILcE3)fu4nmV?r^2Er4y25)xC`_Dtts(xA}zawVpOUZ?zrKVgqGxiK_~og%YBYrAgxcXlB!XL5$z`|D@CN*^V%3CqSezo_?5pGs11Dkt4#%QB)ld6Si|p%~lgH<sHdQFV*xZmykrvv`L-IX>`??m{~`luo!cDi^L`nbW-!Tq}rBEAIUrtcW4oH39-zMHmN*kMl{r+*B3a+jMK`j&Il;7UwMtssVfMs;|7`-Y%sBf&4mL|qy@t9k?lwryPhS>umNw!6R)Qb<490@A-MPeD<V{Y$iT>8{_zFzl?B*)dxFhGe`WYu1jK!Jn|}4c)kc8lm28Q0vw{TCI(bO&?5uK}&dQXR8)|1}DL!W<3Fd`~9xX5oGHW_#aVcC{#SICo(vcKMRotzLah2q9tbL<qhBaM2Dq{+x|HxyP9F+Ay%WU>E5HG;Sz@Ac+)R?QH>C)e(r~Z<sw-oarnh^Jouc++7#3GRBVH}akXPZVF#ue!Hh-WOVyQIXYcHPzS5axPmx9e12v7vWj+pz_-<k^QI*HwJtF$lo)V(*`%)f+4*mj!j<P{!?j8OD2XmZHKBKnG-oKpXXeN<cGiKr>s9$tiu8$r=d<@(}IIslDpBc%hmnV;+XJnz6fJY<TX5htWW>!+vL@bWuT2C#;@Ls)-xtni+*Vo<xh|cFxz)qb*H)!)|19i}JF%3|ce;!x$BP&jiu(Rw80(P=(KPsQ7D7GqUw-V%N>JFTLTbr#^`X6!+cByD~+B4@3I5mY>!aVJ8m*a=PaUi5#c065yE&yuyZN2p$&81wV}jK!ze!)ZA}GU;0)jx>E+PNjeklQb=0B?X~LzT+phVxDsvpOdWk&16reT1iGsMMhV@&+N6nLE4B+a8JBkqn*0Ox%$H+JN*tButFWo)>+0l&?=6rD-BUPRCVwZZZZYsoV0*yn1(obmU}x5rwL5Vyzh-L#gVl~LnjaT^V8!(9b@ywY=u0Zaf+sA^gcnxX0fUYv5IG&^Qkg;tShb%@gp#e!SbK8vhUUXzCQdVYQW1wv^@$!lYx+d`x&b?I&A(fj5mG(|NENgq+e?LBaZe2u5%?h7Z04d#``+UJa#1ekvjWep&wQ<@9RD-lXtcgb{wtb@Fi?6?5L{G=?KY^{PSG2);W<p$hl}%?HDrBk$E~IL6!kmN6X=j>tUxhM8HiXi*qD7ssl}yN1gcT2JcY=fKQw04S5u1<JSQ%a)4tJ3)Xjn9<wk_=KQT!E7a0{NAm0?8Q2rImuxG~%Q_;M7Mi_Q+>LsPTPQ?!E^65A7x+5#_>L?Fa=7FhxK4-fbc8mN}<^Y=H2pb<jbzwO$a~vDX6>5W}e-Os?E2T^_rIcj<)M<w40!-cknE{dkGu^NTCnys#)?w2@3>z02)erqu_$|MkG)}R~CTQ{rtvd5#4qXy{)wsxAjhI0p(vTZ!7(FJlIJ8>k?ZnQLur!MqLLV8T+EkDxQqg%I(GTy{8xo61G@Uz%lVzCB2#G1hY79k!+Mt*ZkGiCPi7H5fQ7sP<<5FT<l&+><KI7@KFO{^XH+D|^Q5^#6(#<2-*bc;+w0ZnEd}Mwq!&wmudPvPEF+q)3(L%<Ca}pFVI2H~L!hr)QgokHM(~7<(iPw!9*DK#~u2>W8^-g84k;`e?dXLX5EOe>N2t79B>c&M?Rqa$YF<1YfiHaF>w#{L*U@cw;0~sFwu-wvw2{oZY1*yOa{sak%VjLKb6(pc=3gSS(fv_d+l1LdMRK)p)s{cfBS)U>{-FfSb>#UUYt`ypp`xG*9Vp*h7lw*&3Uxqr5jSfdun6Ma0AfW<}LQtRxc7Z{J1q_Kn4KrY1A%h7Na6myOY7Yxyq8B1ea6#rYFASzaM6!tfj>AO~HabLv=)k~;2=l;D{5&vhW`PSIeBkn743oypYKJIoX74L1KXFDTGYul>0~QPn3=n_=0vrwjSTIC@U=Top2tELF_yz(5Ls&2vU_k?h4ImgGVS#(KW_7AHI5o$8Jw(Bs2dWT}^uM1SWlWr!iW2FrskMlbl^1jFk!Xy}qW+W@rX(1aZW=ODy1wZot*j?ATt7X?QV0RPjM7)%drh@1RT??wcw>z-YQhvnXXlb)sS-oRDWPy@n<W`W_*IJeYF*7;#3EnOH-E_8&mQ5=t%)Yf(}>4UROznGOC#fy{}>{hEM*ntrOQI3p2?a|Um_0*Wi&%a#v6(n?byLylzZ<&_9Vj`4xPHuqgJucP|i6K*=Z<M#2FD+H|1!(1?oURLIYpzfms5cz!7vDH6}<V6dqH*&)&z*%_vpAr9@=>DUo8Zl7EHB@aD!NtWOLTeS}CzuLnB02^Fb6F^tDU!CB~aq9RilzP&Q4<T59b+24`q;SXA@He{HHT4i(&KgAML#TTwFFRwQ1<4YnTr**>m$8n&$SxonlcMOrBDQNkO5OFwjzDh_ke=?BG3EQ)fs!|p-{9l8rpWudMpUN}Rn3^e5Q&@2+reu9eil0o-4~`Je#3k|F6kPMv<?LKL%2`ZQX=mhbHX*KMHZzV3{gH9KQ@FB<a%(f<a7xw3yc;RiW~VWSOwO6RVj_=J%2Rrb(~)xyiz<#dCY~v+rbVwhwdCTK7gMVDbD;I*&8bZviux*ZD)B@}oH@~q|C*#RGY*czn%!LymM2^+L}dD)k@HS%a*F*@hNtDO`|DRPW|8w`$}=^!rMU5=Vi6iWQe{dNeHcX<8Xd7In#QJByfbIh@+({pc|r<H@n3b6O$8l8wbF+)ZA;|ZR8kq5)m{b~MyK&%1IaLBn7N&(jTJXfsf=3txa9J<=R`tejxd#o=prsEq8Ra4^n0Qt7u95SmBH~e-$`tpMVU)T6v-(^qDOe{qF_BMOKq&n88uw*8Bbbl>CY3amRY<=Ef1;3Q|~0JgGT1M$RJPc!>Cg<EVWKnqjfSg)^pCZBeis9WpgoItHEGvzSEyt)K_bL)Rm){snAf#pJ6(Ru2KJEBh;$XNF+ufwm+9P+TzU79359gi0I2Vupo68l_=3KJgMV7oM`_d<PlFN4HL!_QzsNk>@KG+(Bo!BjYP}i8Wvfz;>Oz4#6rq0m5QnvJx?^AdaWZL(PoYxHqlQvj<&^DFQa(k7?adRRSpluG)6kBF2i~?G4`~@*ZIG<YeYj4#hyrFQmTxJj$6dnUzS(!t;|A7v3ZFli_mS76p>&|i5KKF@=_`>jImJ4@<gN1{94H$!=Q?+=#xm0sjg}D@mkEM4qq-MlIjy{mA9y9hp94+m}H}vG!!}cBAM2y)4D|`@_&u4w0Ic$a75TwPsV(Pt#-&3xnRPENFGFfiO9;e9OXuH!}Qm<SEZ;r9LmfcnW)dBC8s!yY~!csLEVR)?8V7Qu*6%0BOcM28RK;k|Hnj?jF52mn95!iw!$SVeaH^g<w?vpxy-a^T1m}QOfHs2^512&ix`SOBnlyuTNSe|>==<u1y#{-BY83;Z80^D2s;(QvGlZ+qly?#bv4AcBIur8;>?usS&h4KS;(cfvz%FfidkeHPFa0j>LoEViz*J6vG=T5S?4GuWurzo5AQ(%i&dyp>}{>R8&CklWdRTr3d7+@kp!(t<NyQ&%@RoqMdOeh4yC{#1PwF*7$P7M%}ikc5Cl!YI(&u=oh>%dzw~2PFr>y*tXyD}@&&sNSQ1!eO!-G6rahhe-_;fIXgXUf%;p~Ml3?_rvkHE>&2Z{BrU<~(d}X6ki7g|oVjDej7c~c4W&y1;iXU9hJD+&~?L^<&=ku!1TIQ-eh;U)HHliQ6n1{i|6Ka!T1I0dHwyr5!kuojKFdrX~AX0Uv@Jx3|VK!SZkiU4#T&%6!lnj^tWoG^(q*;J^Y>D6!4a);0$lX+xP5WJgD!~Up<LpeE95vpE+wOg61}&d39PFAl`Jd0X*AcPT&(n*QiS0q~M?K3)Y8Yr_z|yg~$u1rxvwamKNW<-)IYi|u#+?^zAC8n>F&VP8k}YPbf%Mj<Uj+fPp8}Z|>SSw?3=tGCvXahv=vGwb36EFYV(=W&T>x}<XfBh{v#;B935F&L5l@Sirh}tYJZ@PHQ4gpjZKPm=9ViRTA{Ukev>=%Pbxu|tz8Og5e^0a-=HwpJSj?8QrD)?U`Xn`A9{4oz3KFtDI)wyk`={?z&GAa~vDvYkwI0Kdx)0>Jk)LVAjl|B<GLqIjC17N|ioxY`GgkaL$x^x6`wk8_&khOv$4FB)@`J_0X?~{O;bK>FVKrO-j168E7L(;RvH$+eFVK_11Nj|Gqc7*BeOG%axb3D`q+D$IOY&7MDq2+q;EVz9vd(goP%SI<_C_qN64xm5-Mqlm=b+B`qnA_3v;bVV1f#Zfi~RurS&~Beu>y3%e>(l0b|pzNQJ>kuXb)M*IDkqiYQi39uL+^~uC00`4=xp@j3RS^!Nh7zK<4%HUajx<=m;$d)C&oxF0vpeNq{82!l_8=Q(gk(dYu}*Q=>8mVCw;)UrsxT)jCQokSqS&0Qivi{k#PF*|^t#oM6`6HUGWBl9vt=JNNL>-9yO1*&aF&a<duW4j4LYXkBXhND-~!ru%5C9(e^o1NMwR;9+|{zAp5`;ZcA$ACr2?V@f>40++IaW@oCl>a0|2Tlx>bp1U3#{!5QgFff&~SI<T<W~tlN6O=ffS;sb8S-uGg32d8*BfF0pJYCW^wza;kAu%oVBM3wNJ=pk!`}IS|1XlL1=*}D3&_bD_0dEn_1OY);(@>!r4mHZ$Jer<7P26t5(fWRDyZ)2(=4^d`Gs$V$(;x{t?eLnSpxyru4~hA=se~bWZE+6<Y1!)1>`qwy@08T%c-~q<OS`;7^Gm#bqumwoN_}ws)4qGBqzr7J@RI*&Gk!=2P$zF}iBdy)KLHxLK7Ts%J@6dDETXX&&~`6yGC<Xt*}~ovEoJ5~Y3Fl&>!v5}jtT6HJ}NrN<OgYw@|v1;jx|lg9v-Pd<wwU}W$VwM+WjAi^+oH2XFup#sp#P+qr2m^g_d~YMF&!^KkVwgSlbHXe$vv#;mhuDu}&>G6GB35BwzLlOcGuiI%7P_x1PZ$8(L}I@)#spO(=n#!B%yYgAcyXRwMv(OB(sA58aDQKrQX)#B*t$O7YvKqnP@Z`;!Gn&0api((t1Uk^+XpuOKW^G;(Pw?vJwF)u4U0`e&j-!xL3&HQ`mb=27h=BMSqT52ikpC?HMON(G7+t3Lwv&vi@e&Kbr}0Zr3#7L#jPcIQ{~F=eC(|DnJ-*|cKeGjd09`ig#7Py6+2hL4CPLIprLA~9Wi7ym=&K43n__5Yl#)FgTe@Ne1(`hMIWij}Kk`Q@VdyGb}2)?MZ}hShydi+1tUHj_n)TD<DU&I33FNfFPEPcYydtAWx#NBX-Fs{e@x957KEC?iHLz=#Mi^B$fZFwUZ~S9j9{6d9fHl;k>6DH$l^P{6k5|7(zN6?yF`K*aLcBajkQDaM?PDduf@tH$@5k`?W5{{}z-8%?MOF#CVxi;QB*$ck5d9=?%R0kaiA6s@^?{*@<R*?*bse-!*fSj*G~?mu%LB8&ja47JeDtG_uRP8s6gE31s_9&m5;=dy;9WnsUJESf5)J2!Wt)7iRifx#gjV7sNBhdvPW|3)0XLChn~8?iF29$lJoU?vimc-(m)gbo0%8ij3$G`NPahVhyhz<8+vJ~bFz=N&*kZs}zsq$Rd2j)!GHYW^=&as6kkh*OJBSW<oLk`idDO@-wdZL0V^8fD&D1|MM?`oOEm&CwqyJ(53gE5MVT%*~o7QTkddN|zy1O;~&k=Rp^oq*f1R!;=ub@FW<pcD-AmH@JGz&n(d9X_IrpoVR4H9T(}MpN`|z1)37@>-x6Wz-nL%3rpw%#Ch6TbSgQ7Z!o;NVV}wKBS5(<2ct&8*W~TrdYcn~wX)nxDeFc?FQa0PoW4XbKjAFkW7`g=TKHm)1rRV*+2$dX4dhc~6a<Lb+6w`msFO1ral(a>_@)k+sCIa#j?`WtzICE(Jd@~EfZhbPK0rmU_0+s#ZTiwSxHmY&TP~v|0b;2_uq5wYgKCk7N?aUUC<b7>?%J`eQ-*VOc|62GPia#zAs9mG(p_Al&1|*bB8cl+LoY(2MBxvCZlaT@EecF$*}~WO*O#0D=nc1_p18gFjOmTi>yUo~7~kkvPIS1Zb;{eFl?8tMdSaAQNG8aG!^)iU-6<Jn^uIYEAAoCmqqNicv(h>c%GCL%QIeAWTFfQMR9RNSWW`j8cOb%kr!3p$+k>9V@>${yaj=Bv6ZW$p;Ah#0Cg=SxQyH9~AmEXo-+2@@<`PddO;g^d_v0fePt+@>I7%{zk`JwSlH@SEX3NJ5gd-#2^w{d*`RqJp+#cca(yMnYs`b*0se0lPGg}YWlZfTZxx$4wnP)g5Anl%IyjO7!x<_pUEc5Z=%a!>ITE%6+mF+m0b73~enK(gLg%te~$czvwDDb40#oP7g8E7^Q>1TJCOrtU4U-FDn#iKt4HU7=uRI(~3<(!>&P=Uf%)`eL-q}eko)O20okWa3oUUo}0Q*!aXG@49*(BNh3T-Gb?K5m+J`CL4H>X`Wdz1<%uYUD+72<AOT9ng&Qm*^Txkz+4p$X>KNXLiaHKhM35MCXig<;#nObodexu(g)3EU})UjuaTr5uOP&nTOu>m_H9lm@4KoVbOO?Pel-)>2Nl@WE8k!da-rr!+iFUrxZ{#M!M(SQ~IV|<DR#i^Pe+gu>s+==NYUZ8!U#y5rKwMxsJJPRMhMQC@pjaGI7R$X`&wN5I~?sUsh!1UmNvoVj!>QDf%7k^utig{xK4&j}KvpX?Xn}K0%}=*VA^{VpJS9z(mxIc8chiPf&hO`V%&9d!#<mg2$}Zg;QqHjr;bw;7<VLIVs$?ihTE$R2{`;s92$Yu`o}1GFUU@t&-@VJoSpP4V^*n@SS`;Ga6>lKhr}{EaTq{>WG^1S-F(5a$ys?<SwmtNHjRnqIJ0;xF5-yIok~WQVYfTx+pT`N^a>|f?L$yOso`bWj~$Cmc^9ihC2Y_(Fp_;7&5d$j*7DnZxMI?p%m%)MUsq0VmZm8aVD<k6)siT7p87@gR8s|AIFawLckZyh;UI$tY$~h=X9GFH)@*L_Wit<S_17>d>ngnPFttJC1ZGT{79@8tQJ*$oEtU^fZys5*u{-tvgTonI2u7){b~hQ4+$mRAfTg&?D9<TwZxL*o3&{GPxlDLN|w$da6Z46%}&wrviIN_E6*k=`>(%t=>(RgND>kDJ^S*!Pibzx(*m^WOyi>0VlUtSPrgkAh4n;oyl&Zp>s*n}8#V)+2&`_A3^BH9cA7tn39gIQwSw|dwCW4yRD-ft@g_~9%eS=RBo9Frp(LQ$C8{(~e6&Nv=0F3RBQfz3cCkt5Msfy=Qn$;^F=v*zYu$sq8s;iyj47xJJLqVRt6a=|rkH-)ySKsB7YsXqb4#{gS=LS|+TIW|800!74Pm$8^duMV+?HYG_~tUaYaR$H*t3lJCbUr)Y@Kjb`uvZn!|JF#m;|{qh1B~R*ZG$RH*PsNg|rI<q6xYH0@2R&dt<r*QWD48$(~OfoQiLhANS&uXd%l`*UflEa8S@6ifKwIK`w#Fr2#W){<O!z_hs?VF-5J$4J7Vt1&<*yO68RFhm}(*rLS}?bVN?r9GyrLnManUE7E)0d+CuuA5yiG2jrg~3r#AlZNbe*x#SaGN5|9)YCzOiQDR}g)wZ#}b;Xi(?839Ng}=P{`m^AXBA2=Wh>x8)vnMj5u<<N`fwN%Cf-s;m-g`b(i}^nJx?e}T>nOY6>x>~!Z^zJ~@G-hh`Nx%q1iE5kRjEDk)ji)e`ERANlttIvm8l;?tRt`1g^Vudc+^4#wO1c~pL7lOBmz<-pg;#2K|x>u2vR!_BNBQtY=Bh=v$`Cw{h3bl1WJ%I16j?nsa0cYs#PXSZ$p`U0|;IkGz#5Q@ChurQUMiFLrY-BDxJKBAQ0%nJ$6_hqZ|?BKT$j%#u0%PAzcs4K)Jje(uCb>SPXS~1$_7@9Au@|%%J1nn7keE`rE#xQJ0%)jaPtaRGq%rE~W?x)SZCpIR$WfuW<mG!^gS3f-6~#surZCt4!3*iP8AKFW8(n=NIou#1w~3O}_|`V<IBjtM!Dr<1$fBF$yLIoQpVjula2G?kN+a>|1DmwCM<F8Fuuop-tIeNST`Dm;kMYfHQDd7L82CzquOT*d5*(1HOOrw(1t5W0=-rLgBhwpG@^8|6}E)4h-UqUdD?0WWTRSslx==B)){QAx59`xXB>x8-2*bU)3dLy<g_z9p8xZLtC5h>-Y$Dy7t2$F6^V5N%L#g!x5RdkMrp;LlWK%FLJai`)evKex&J5mz~@j|9IC-hrNUl_Ysz>eBnD0@84(OK01Afbo_7w#X7WpF-kAJyRb_uajMLo+`ot4*Z`#~q6J<3nyU~7m$NFk-@o^MI$NnE>t0{ChwBRlh1dr*sasAo@c&K9<K^$s_U4%sJ?RU7_Ylj)QEskyRq_x|Bd{?uAjA#(>M-%c^Xto@?wh!AD((jSZL%u|5gl@C>1_U-npwa{$(P!@V!VfChsupb=%^yR)C6hxa7P(nl2-s5T5;QeK)G{T<%(I{VEuA7R|_MM@Z0DY=mM*FQ3oRl@_R4<%K)eZ@Q?aEi-&pOuqONMweKdI+_#Ayfr?c__H&F`xlB-%0m2YnH`7KfM0Z&OdTd)yXVul?h1pX{HY@DYp;1RS04(Q5F$G%Y|3s5|-<e1iawNj=E92Y7fxvA9pr8N{K~Z3UmIJF5plX693_~%G37@b5^8&6Zm>|H=TWgx$0Q?76bq{>QPysksQVh;W4@xW1BQT9=Q9G@Hc2p-V(`6SX*y*>9ewfW%vKSUAJjzP}bnsvZ*vZecI&X%f4G(Yv-CI8Zz|7A$KMJHejlzkKu;`zl0PN|QZ#`x}(f`Ve<uG&=Sg3jC&G>+=%bBYvCt|>3I{CdXd&}*h{f!_C7*5xcnKMHLWt&2pOz{<;>tc702(q{9O+KKF{$I5(cTQ|0kS-F7V@Ek!fU`eHC?Wmtd{Ea3rZN~6fJ7@{Lo7c3U+>L31!uiG9t=N7{&TXw9Q}W?UrYxF!oJ@$n)y(URE0#NEB3tUK~^T*V`)ed!@Ycc(E9HuEx?!0I|-+Rq`&%XozSFf|NXj1_&OcEWj)Ff@?Sewo3MwDJ$5FD>#<V2IUammI*i#DgIaAMgI-_hK*mEG<o3=Sp3W+T$E#%5yB7=ZwHK55Vb%}z#r!G3wME#9Op{uSm&G$PNi<pMuzYQk5S@rcxUVTjS}^0hi+8A3Nrvy(H|8WnKG#RXVTZ(StkzCjC%b~CdI^WR?$*i&O1--{zS1pVX%f9>hZDtr3f9$S*rYay+|m@95Q_Y{2S!*3SKnPrO8yd%(WW<z`@U&W$a@&vGX-hZ=R(3#e1(eDjs;M<nSc$bKe8eMhC!&DITnACzDWdk5U0hhnz&y}3@$Mf`6URoz4N);gY+T?vjU(-dyOGmJ6z!}ED?{DnCMy)jEk7TJ}C8<Evqkmd@l^XEjw@++GMK(fF2GZxFI;J5kIyc3(60DEJ`D9;p;Y7Z?N7Sk;oQ@$bc%9#D<EGk7tp+H`Cm;DD<TP=l*Z5bkCq`D_$-1RK`g>davJOk@a~^iBss*0VOfgC?O?pqEoys{(<2?Eu5Ev&*~JNf!%}3(cDixmQ&Ebimv8cmU-`;!-XR4;rgQX3w1}zuG@R*$G46piq8B+edy_)Q2H-9SCXmpkCqgVRw?7Ap7q@iT8drWNU+<%uQ0h+y)XpgS_y#L9xiMoDv!s@ccOH>038Hs)Kwi>#^OPT-@BBQqU4x(+{s+;_@`!^)V--Cvq|kO=!TDjNz3;>p8Dp$9!{0^`ruL)un(6T8;=sBP9)28)`QbWv#0)h%bA->?`=r2U!Pw8<UDuF<pPJR+aLAP%8jR_{tkbT=y`<Z22+E>fZ%w)A@>c;fG|T5H0&i4fEZU_`Db#?5a)zP=rezdq)dko?fDd1e3U3r1rG=<?yo(3ya+0KpCqTBns2B4oJyB7<r5k2kj3u+J66NJF=~{2^CHwrsS4yU;|#BmUO7HJu+gaqeR6w-Z7;SnMnb*+c=nn&5;+%>okL6g%9`l$cY|rSnJMVVFlU0&{FpIgBQpj1GrYm*(K`u)trXE<)I&x=h%zn*UFRIz$slUr4wg@*l#N;tGhRq4h-L}*kP<{5dlg+C!_3(6tHceni9Qg;7k>mJ|HAmvdQvK{ls+k>@m5EDT23WRLVtxMzOP1m?H8U@FNBf`ai>%YmQndfuN`P8BiSx!FQaRjN&C5r#x8fL)GB%9$^S^4{v)k(o)iT<Wn3{B<9@K!$S>x+kG%oanD`{IbI8u$%jV42XKaBriZ=}7ph2aYDoGuzR7qF|I%mqHc0-9R|H5UURw{+4_Dg~dm$+rMp3f1P6XL0nhqCVg$GVX(vv)>9yH4@2p=*rtnQ{#u1h-cjA7qEkJ$zD8`XmGJgwe5jhK3cH!$VPn#?<Bv{9h#RIto%d;|&SW-%*kA0h!Q{z0PKkZ_+lV%dqjB)DnHieI?z+RvYo5<@zMie}V|3BT$G`)r||WDEu?}2&rrI*+q7EoS%lIOGiQ_R1a^b6|9Mj)8bk4n_R&@sVhxzivbyecSn@6e84~3+-chgENkvFwyQyqTveMk|7&q7zDdX_e@9yaU;?x1q(@Aelvq|hwS#q#D-huU-HN0*kRWlkql4B~?s!8(M$frjGr0XWID66~oRocWEkYP|R~N)+Sq=H1V%0#{jKCm1{tcK#7rnH*L2CpzK)(@BmFDH{3^)KM{A_CgYXEBie^e2bNKQY`Y~sNOapHMQQD}IG)ewn@ZYQK;Q^L_KX)U7-Y?z97u*P$kJU)73+=@_5(8{Tp@uSQ!B~`2iSGDvqvQ49A#waT@!HHftDo;X+4>ts<a>wS@3`^L1<%3?QN?#hqFOy4Cb#+R3xR7fy(SM7n=RDdP@;Ix;6rl>LSuFZbW-T#~5>84i`uFFZ7_jtkO;sD6%4!Fh)Bf<3mDo<BgSafw9Wv9*#ItPTl(K2B$=1hq`W&jrr^bIyN^~KK$UwuDjCsyO+J`BYw@=Z93<ZsTm@28nYLSVB9F@hKXcHr(R7W<(wEyjerannQnm>0Wq+UemsJu)y-J)Tc7DZ$@d$+s9Uh@!Vr?8YCoesU$(xuW`Cd>(A!1-#T%7ce03rp@;N=9nb)u@<JBkhP@b85sUEu~u3S=mS^LTZwV$~xT_Zp?&`LY3Q5(^3pNBr(gmSA5uqdQEeYyUvwQjT5DGtTjTWC~BR8g>Ht4)GgcMdC~~eHz{(}W@vV=61gJ`p>k0}rnHNRQ!*V<(3^f0EV=cpJ_a%svvf2S6N1&Kq7uD6f^z}_QHDsR7^No%(x6PrVwgdM7y^}1WJE*)2_z5^NkKtDk`DKQrKwxEo}~p@Je-Ky#skK|?Sw>W&FIw1wBM!?9;%rbbY32<%-dg#ysf6a(c$e3`^oS-0D#rN_KIkA1QNg^Q96oWR0|FIph|)LJa%a8=aF21>;7EE|2TER0OSM10?kVX4*qbWXt;6CIHsJe$81_Y4|G}~w}A*!;w$de)M{?JsMU2^EwM5U`f`ZK<FGRioJGs-@A+uidw1%)769e%jAfD*>)YHH9#)SRP?Zs>-AdD;Whik8!;r2tXg-G0GYy=LNDEEw)5PIs^uLK8jZQF%CB6PxpZ1^nZ{cW-Ik0{5>KU-tZEn2edLYHaGu_ecs|Ahbq?=a5ZH}XS9XhmP_g!WS<FmwfhP}u|YbW)6<L<Jqk^q`p;MFlujb$I}3ksm*W84fKm4J|Kr2zFo!-pQEx$2^uLJwhVo8E14_J~%;%sj&>j{`eAlB*EzBA~PoOmvWOAP69Hr=5aieN;ch*xj`u9d_*McgXel8mahMl;VmK01t;GLSCB(TWNl>qW@f~{FozIJx}K62J~W-A#{cD8e?-G$Y=yyxp?-KWVImV5N#Q}?R4@|j6sb=Oy<UO5oOf-zn&3whucpEdeGcTX6OhS+o^YbRfY%TZV_P~sOP1hRss*;g)bRC)Y^)i#3IA=_Sg9=D$6mbgV`S`aV!d86!J{iPwNik%~5ZrYP2O|n3ft3fDp)%Zgru66U_c1gPc#`v`F`vD<NggXzjq<1vbn=65+jimy7`d&a_tyD}LoNQ6dpGRhakdJF``vXg^c!P5^QUE$95{hRC!&UM6`n1$fcsdh$qIU_(hfH+#7*U%3QebHKjx;@akPAwc~Mgh7=d!PYSTfeI6(7D!=|K?+Lj!{)j4^%4#>!&JKo*Mx!qfxa0I$-KB}$QgLHn#lO17LFv`E`R}fe+>8**N>NH4<KMm+xbW~Z=$ln%_)be)qp89eRp4Q>oodI<{{?B*fL#ES0S)`?FRyZxe$|`%tp8Mm8%L;O$)d9m?I8?5s4T0b3hxz`~alMS#bVivV>iG7WN%4rlQEWa>&_Z9l@tJoY_qp1`mDe$EWs|e>~upEdz*N@vOW6ECW|9yp~?M)NFMl02x7?F!?NoO@<zaU9=WPeaIxM_vtF8MCGMt0zgX}Th`_P=^#m+kf5LJB7ho~n~*;OIu{H&+;lUMYLHi_cq0rOR=Q=WUZyE4YFYRS$kGae`B^1z<_DW=p^qrB`b{jMh4WsgGr;g4a&7%CbJo%HR^YmW?Knot0iHPd+&o@NPbRPyMDrjg;U&nAWvv*$$gU@NLO6w>4gkVCeC_q#Pv@ma-blQ#NnUmmxk-1`(H9|NcnE?)Pt51Tv-w18y(>sL&o`{kJj&)r0oGI&0MuCfY8*gf$@F7!lD^n;3p^G9!7Nh+K-I8yNZ~w~A5uS>PN`{BKmTg1zh`A_(=-`*u@>phRDyFj6)1<5keo2l#!k8}j_FpXkf4#mKbre+GQvy;*0Po-y@=urLH<L@uxj>Z@}x<jT2XxM#(r7ADw`~>RuDLbk`5PeMz6A#V3_dXt}&L(?=o=|^U-z(es=WDSK2TRUo1#K>f|inENekMRVOmOEJ@~C(vQR|BRT@mw%?#Lr@{thLc;>$;wr!<9s^|E3`5&INOQQaX-=GgDOI}rotuxT{_R6Dbvnadfnv%tFu{$-D7h;E%tHY7VPGWi(&pHg%0R0(0cwOvnuHf()UlnAlq4%c(0rh_|41BGXhK6s08{{E0Eda$*PhF-uDVS$!uw_S|Ie**Ucc<+e%=1<%-4p^yw|)jvTbbpd5zQ7nVB8+7W2}pmLhjg-LLRB4-@m7^(XVPw|?~H*4lA-3fq+3d9ZU8WPBb7DhC&(z#_qdHKr7UvUErW0f8v>gfb)k)^4raf1CG{eca!EMv;H}H{|wi_uKr_d$nqb&#wJ9_ib(s_qY+8Dxx+~>+C|pFwjL}7+>jt#50r3fP^a)kdS0dnP~%KijbH9SRa<ka{)n)YatYcVMd<{Z(fb2q2wS1W10B9x6|?O`p_~^xDYIqtAg>p?3{;nQ7V`bg->`Z2Q?dqaXj%;xm?<nVNxU_MJUmRB?Vk65eUQrH8JXeWi+1(ipsjqu@F;^%2Eiu#sAjJ#tmmf{`Kb1w$c0@?&I;g^DQ&q?Yl0wX5)T+cb=!3hnmeQwnWG5&X%YlXkZ9})~Mp#6iQN5C^QC=8H6E8kRvgSQ%Yg42Xde^N>d<%GKdjqh#?~)B7ukmA`&D?l0pYj*fa8Yqq-({stpwD7n6qe4`lH;8E#FRo1BmSHL(FT0UAWl7;FV&6cJT$px%Ixxga}7gt$$4xQeE%Nq9qYlnT56NMsXi7!Dv$riPiXJh-A!r7lo*y22`kZXj*AF<<c&eRzQqedBgcrmtTl*m}WBZ{?e{!^R7r#8y5jnB|rvcvkrs`6ZOv%}iRJ0Xaw`(9p`rI+#>%et*=H>WY2XQBMJ1-5$47dgZYy6(8xE{h+%e;Y39Rj6Xp=k`~bBLdu8)PU4QTFcu%pbb7?*pec#rwJ}xli$J+?St_pwl1W`T&}2`;bm4pQB$d7Cl3LASY&6N3d+i2N1;a3whf=lHJbV#E>5TBW0n>ymQPx<&PNPZw0q`rkjMe{1Om+S65XSi=1eH<gWTKHFUls!3c}>y~nloPw%I_3K6^xw2QlTh3?&13*rb>$BLV&X=$xa4Kg+JGHKR2rVxv`QO(E=s@k0F0rCec`YE=74RMH=-<lhr=X#O5`E(l?L`<Q6jnGUH}jb?*r$hgg%O*S|Egn@UWZUC<rI=Q&Q=U0v+tjZ$@gAt_C60HqB4UG@j5oy8S__xE7boFm{~*6{Pzp$r#HWh|Xd_(f}SOF^8+tj-}<8FqS-YcQ;nTe`qhcvB}E%Cvq$35ee*10?7542*k+04`x2-%bk$>XQaOjXDNvKvvL&cz}Lv#Qy(GOc-J*jo&y4s9ag(AxtK_gGNM|bn68tQl)GUTC@l^^8m#bX*<e?ETPn9@k5rDNf4}JKAjN>2nJQegppz}Y1EvGFi)5{?pph*$8QN{fpU<sVU%WznoX}kGe4yw1CqTD8<cSU{Rv6TbMcR$0t<f4x@!RQ3!7A>^e&ef$iZ^5W9;$(L~DROa&j|kG?)|U^JEQjT$tqLE$){o=ip-l+q=eI57;IR*p|jquvsG;;1M?UU?cRlSYFV;3aCS(DO?X&)`~i|<~)3k2CU-?<Wxd_u_$n2s##y#yHsRLbE*z2!GP(MK?z|v!j^0;@HFO{jZ5g!5DV-m7<?_>kMxOeW&MKG(fnqTSRB$?Tw;&n<7eIN5o6oD*kdcgMcs4soyPD!V=9;ftGgA5!LK@evA{G5<lo|LLTnm4h=5qOaFk-Ina&*$Q5>zy>j;YSwcM*BWt7LzRwmY;l2aQ00>KNtMawlqmkjjjoagWATo9I&_S2_hJB|7RH<CS&5>t+PwM~noSv*<Y{3>Z)&6;_RhGiokSVx=6aXGO#2^Pr;cTNDv99<G}UipQL$>8xZVg=YJb!>g45|6EO22yMmsJjE{C6Ec>5Vv*(EEQqJTgfsAWeN9-AMISOwEOl3M~LXxn@03GnbF291=Bgq_u$aS_Gg;9-^VhbC!{;3uV>olHCwrcsSy}Z?uu6K<*th%a?4%uUl)oN;QPo6FhT&@qlwoX@C={J$u&91g99VO=%7TM_a>CF%+#FGQ+@8mJ9Pu-BbKOmFX6aU+Mjg`h%f2<PCM#fsFcv|rCo4>Xw<$x_<j901BqS?vzJ;F;%&nbcqKtxtwFFMi-X*0RnX`NXsDBnP{Z-Z3I3#X3(0NhPs*HYbl4RPG^Egz;hOC=lL8~#!ny*psn|hN=`*eZs%GDi-yl3z_YaC|;vqPP#EK}dTtZiw^ZZh#ky|4DfOFj1*ZA$`D8v_d&St&08aZFmU29VbHK%-5NJfk4smkCL7eEY5|8(jJ{C^ql4oz8HiXLKw;ML@Q?D!nnrbEXfnr#;n`MezV-r@sE78de(jVKQm=GzdmKZD9aOcElbqco^p^Asl^HAiIHGr&(hv`8+3bv3U8cCya2VT~b&so-S4mHj`r-T#T46m<+4oNRGK#s;&p294J&5V_2qsQVm+uIw4s7W&^f2jaqPfRiSAdKg2r16S8Lj8E4eSQ!;uQYrjGR^O)nM8U9EyuEpRvwDdQbDS8a9AHRH5K2nTc|{a|;}w^WIu(I+m*i25I$$%eoM8-E6>25Zh=WiMs8eyhe84_H=$zG36_l#gDtOKsoQPfj#+w7b(htmBWbR!8*sZlwwzt|?mSE>V@d3TirlIN5<Bqr5^qRx0J)}>K`TDf*Rx&hlq~91iO7%noBpNZ1IepNA<)fF?*BK7Sy#V*7AG^C2YlXab{0o5muSdF2Y^n;XPYh0`u!ddu6^1`Q2N*A-W~JC2bLg^dDA8V48Kc<|A=xaqo;3Yiu2wv)<e^5C$I_g<Xw+lW;H7wtw1EJoYKJMnlGOu3z!d<1kSu<pW^Nr}1^{-c_P18UmXyjynjM$ELAFg%Ah>P@fB=91cL0*m1HF;Qk#ZAyTL}6Vh9EfdCJoZGFv~!f8WcJRbkN9)Y*N&r;;8aQoJSaPrsO=|dhckkb*O1srYRk2Lpq*ycJ`K}d)z_iC@vzSZwbJbbQy?!YI71La}f1{g@sQ{V3(COr_<ZOLLBfad^29c&pB<TO$5XSq4o4_{skR{_RKTS2uah|YwLEIm#8(3(wWxm2ixkuVJHkHPRs@KE<=h76=xNKl@b9z+-ww{MSmTUh{M6b#W>k?)0v)a!<iM^hO<Z=4i|pz$v}};Xb#Gs!k~CB`nbh4CGZJ@Luw}9)<li;ecz`w+5x_ayj1t`qhAP8&StSNcn!Hq9Hccg_NHF-I!E}bthFrqU8}MctNCKrvj33(jBUm)>+xd>1p%Hpkk$PFTx-3)!tWp*Ums)UW_wwB)v40e@3r2u<2p^3TDRt}46gdr0#_hcUD>*<UpvWKtACUP2r3yGLI`OH#Qmdv8Zwt!=1D{<22S<vH1^cpFZKuZNcXjkjF=ztTOax1!Te%&{(GKK2VLlNLyByZ#xUAVT;|I&>(Xg2#h0wGg{8*L6;_Frt>=c`v-;`k51MNz6w1~5@85e*mAsc%yQRG=1!0gdwL%_P_Z^y}SywJh`EZf_*jn#*7wKn(tEf{OKbxdbqcI~f5F8*B$Ac1aC>TU=aP9#^F(Qg+6cB?t4n=s5DB{S-2#JV@C`ghd!vWY<pn*ks@R?L#XJv_QkIAuB%*gmPyHW>g6fS`dBXbybJE%Q6V=FdHXE-+~PL|!sKgTLq$~`#{^lZT?Z4&vvyL`4o16845xqz`sWO_u8!nRWvPfxF5oG-@~GB6mIGz7bqxrDx;#Z&+oTDTP8kvpa(X>h$?cN|WbA(jO~;kh>!pMjCV`w2yOO%Vt5f}B8hNp_eOSjENBVx&<e-PzTw3WxXq%Vb}1eA0jeISeQH*GOjf*o(wWi@boEP$t(GX&hQIQIkRls17QYHE^27PErry<Y?I&wY;B-0=*x=5`$AX=xA_j71`^abV1>owXN0Ar|t5!MC(%WW++RH*q<>o^w-64;9$C&=l#9Sb2LLR;~wPdQt>z?dOd&(mHU;3Wq!REM(V!AN}XSX5mORAQVosd92`*XW}-z#6zExuchg%}jdTXvi1r4_k3}?bjUek$z5SoP;Jm11tMqDHGGK&22~*MNE~pbN0hLLqAGNFjSg)>}(qsT^l^?Qq7*4F(QVi`j*F(wP7eFZCh6MAg<rqfiMDRmx<c(Mk{G&83c~&4FiU=tjT4y)gvyF!GD1<(%JA4e6;`*wPqp;(fX}c`kM}VBV0Dv0+BpzK!?=^1mJFvMEejb;)f!&^C&#j1A-K~}zZG|qt`z=9CaI%A^ubQ9fp*s~~5}|<{c3L$!AbO4)!YJeR3`x)L^`n+}hgZ?!?~$2#2fG*hMgxbox?@9-a)ETgRfQuXi+f?NL;wK)n&iz`T1%NIs<*;$R3zBf#YMI@L)p9*Bxqv-jgAx8>1SheJ`qDRD{a<jxEirmuE>W6{wyOiw7!_V6)$36@Tp+=b0Bgaym!#f>M9+B6=po=G<jqkQjzqtpc5-1dnHB@{lTU--V@6Lta=_;Ji*Hs%rN;~jL2t!@Bp>da8K?ODv6*MFvo9eaV8EangtIXxsU&q&&wzjO*G;xWuV`#a4iphb!3nX;czaZyhk5c(Uq(x<q(kN1dXNL0t9`y0pz(T-LdgvKoF!HDz|{$#(+Py%(ZhTVyz(8#;YPgy*3g5=|Bod69wloM3JlD*f}gX6~W+i=GO=(^S|n~!9?JA58eaLfkvx!xuHKh)%)!M5aCk{S`-*zjKk~^rQn&+EB6RV#~Is<m!tWo_Q5T_EE2){0WO&-3L^*7E~Aml?UKHDQ9bv|%yLxXXa=q>an9W7+MsSxhPqg(XOn17`qLM;7vFt0_vp7X_*ee%qQScvb;lV>b0O~TwqhVgh+&`DKNx`sw;)t*<q90<(Kp?uGv+;>ImFljcmG>nZEl23b|p2oC+dm{IUGr4fv>=Vsa*X8j0fT>X=y&0oS!=uU(>FOX>ha_o|3O-(*tr*g)!VSx0Y&wif}0x9^2F%Xh|VdwicQ~@}^r({&cb!=^+!}`>kVa?KF2mSr=Qokoj^g4dJ)5Zap`o5RRy?*g^FceiGXRQG|=jpqft#F{1YS0pcn?{wGB*739KdMvVT<Tb}sQRft0<@TB$4KvV%<<~asP)HzceW$2ssqG_yiMJ&2NaLR>zHctEW@f5G>z&2k~g;*H3G`MPk`xH4}lN(we!JT%iQSgB{-7e1V?QSh&tXzHB%voK5SOPtX?kix0l8u*v_<XVe9xcizT%s|uNT@rtdV?#%`OOU~gZG;uU9)qTq^;*ECPNs}@sl#OY9k^&b_T#*O++MToiy9qTtG;L&S2EPlDfK;q0{Q;5F|+K_H&$1NAwX~PPwrG(b03F&z{NZ1#u}~GI4oHt=1*`PDEMYorA@$TDNz9Nq4a%R8XH(kUPalLkTPXBVCCW?En^%qa+|~)kQ=KgL@mo5e=LnB63j8V{K}D=6NQbHRCni#F(k=qgBnOk=AkDtt9dY@^Wz-Tt$l3qSi<KT}(ozY~Gi!=0)WL=3vEv$~>%{y~d^g2DQColVa`ugih@IC82)5L11s>CWZEgjYkBw9)|<M6(vk;uZFuMGN@$3OLdiFWN5Hwh(;^~t(ymeDt^9pI%;otL%7N56H6o1B%98ZIV>u7K;t^+7?d~nPZl9$T<Ap;28cF2F^a<}ExtYUv5iP)asM12rTi6WGs#^emC@TieZu}gU*p~X+eO-Spt)bTPiyrnKs<%f421)lS|g{j`AklT3Yw1%>uX7`I>Zbz{^A-S-KEqd7~4O=qxdzZ1Ma{YOZi3T4a5Hfn}JXcOnNLD>rA?Ic>C{|e2y6pMeSb79X=@#f8Beo!5@uv?(bu-le@U?=Cd31R=+|>qJgx7oJ<pJ2?_Q<nENUfb59KXO{4-TRdEWWv|CaVGpMoBtg%$)Tllj_lbKkXC!zkAtbxEnF1CYZ5)1lS(QwTMOr}6j5DHt#&e41xIn{NK!bsOwl8NZ*6;Nt329<=ct0*M$P@u#b>lZBEFfDiH%AncYUyLkVYHpy+bCp~)mLi6Pu+GBB@-AXDAb<hPI$qI-miGKUW@T|L?hrPFtNq7H50-g5|F=Omc2-`JRVu32E+S0`;_av_4t7O>2Zka|P(GeAbz{!WX%!od9F9HtP)saNOH?87aq*T3yl@tuexnPle~6h3jyBvv>$L;fb`%kSWDHMCl02De%8gLGN1l?~w4j0v+uQ|x2p{9Wn63#4f>;7?S!i0n*`$IF1^AFu0`b^DbMKahI$Ie+(1jthJbHq1ASSeUDz(>{-p>egOH@;`xh1(fu((;(JRNVC(SJ<Wa1!`iwb!uNmMy|)#Uu;)!tu~H62xr-3rOx2Xsh7`=tjK;jj3pPs68=uXK)2V(PY=L7DBM)xGWqL6QC$z4;<RmpL}X9UQ9~1gm{6|lOsyJ?ff;xBE)d)b}gRV4>J5)2R>)E_LyD}>EhY_5vMov>CY@Hrfa^s=j+9chmHhv1{14$I$mPLOX|Pe$t<ag7p2Jghpy56#vnj~0CKqVp{~Yyk39Q$fSi%X{#&k;yM?oCrPe%&av@i|#n6u{fVD4P9MX!)_B-3Eq;L)#a3whCfEnOMLu%zWJjD2?THb;9fo5I}87sf<wG6B%bxiPBItly`=cd_v`xr`zw9!c&AI!F-3-8gncH+EFA*P(VslO~-Ud1r)X9IF*B|;l;_TnL<-t~x#K)D;W&}b&ECOK-$UdQH#`+Aq6)Bx6~W={)DrB!sXSEIT5?CwKE2snW`%~2gaG-fls=gWTqciXU)d$M7^E4YC|`p@liWnCKGd=sWjQoC(%-LkWT^sd)Pgal9h=lZQ!@481w-xHhN66U{-2df*Om1q`qO#HTutp`}!hP)M+C*j)UB~4q+iWGT3+yPMh`Sc8geOk(WFn1&eOcJ~LZ*dB!XoKb;y2#-CNRoPqpdWXfi%pEQ1(h$P<Rfp$c>8_s)3%;yCLsOLEFHB|eHGe^j7Uv<L_S*^3rDKY5+Okt9`z~5?1j$W`P_I0Lz(f|*O!|IUzi65j?1AonSZtX&I}p<3?1Y!^QsQ3%icHc=VA;erX0Aa{}ys1KPl#Po{7O^j!M2eB^)bpOE?%QBcAIsbv#S?_GY*tehAKHtNnBzk-1jmm2NS^f19bvMZgMS-=7eQU;UJChJeF|jr#qBEdE1;*2)oFKA5?Yf}?wpa|HQlPoy$b9KLgMF;LQ0lRS7pRRS8k(fkaDAg4|8PN$@blLoSkZc{>dk@E+j_)|Ui7oOa;NHK@GtzsX+m}YbxLYscCI7eeCUZCWw`41LnFD6E4?=ZuD^z2mMBDREMK?)m+ri(AIMYF!qj$COFkxrcYE8}#f^WV+PF6pS!tD1V&nuxA<NAVa8F<l^;!)cfcW|bm6eg){46g2$%l3HaHI$_RG60J`x4qB!)4*+zGf4@nbU!Ow`Fj^3JwKJ&ACU#aHL&jLxyO*~Hz4eD~b)Y2^CJ<iG^_Qw5#2E#4<D^q3Wj@CzYD(<78g^IvAh`r&jP5(4S3rD=kqhve&f!P2YGOXv8g1ja_b+LZQiH|I#(mG4g#+IWstc&v7nTAniUJf_rl!^%5Da#hzocl}-XP0jor;D^$}X@>=i0QvPYo-08uS1$*&Mcv;s&u)4uDO&F$GV!=^+ot10ej+|KQvn1IzQ`f34c@ea!ZOb-(*M{{F?Qwl;%s$}JA%l#>ZNGD#r(ca&J1G;4U8gR7w%?P+|=7M&aV#zbs1PqtLwsG%obJ8=??MyuWP*sKma9hS7n?Hr$hV~q$SckNMzwA*PLg<TdPUrd_7^)*`$bkdxBLgpw3J19<^A9@B;rkVWRVFmOV)6&o!#hB30AxhOZFUA7vr0sRKJMVG&{}B0DQ|=tn;yx3LIvs@^k!D^Zqld?<>mc(ANlmNAf)?rPf}*0ryuRuiUVUKHCz{$7yE=at6?%F;onX{QnsnEkn!fM|djmF59Kd~Th(ziAU`=vIqK;-h*=J13H-{A97bAN_I%=(+P?Z-P5Sf2<&pO_`<1R|pVV7Rq02V{YQNI6}_K1~%_GUMqmcj0K&b5GV6AAdD&i0zV*R8SX0t<=hr5EtBp(gJpfh(!ot<Al+W6&6LLbbUGeWuz?U;qw||F+qrP@AWi2IgkRJDNVOT5bU!m2~w)wNXSNFKa*H5j6e*3dz(VFVKjN+5;HykUNP;4E@9p^9VjC;tZr3Xs2uj@L$SI%FIYpOWi!=nnkW=fT@`(GXm@Z>H$0Q-qSHb4hK>!$kEBtf$=-r*k#d%TBd2L5?1xyUfsE_WY?+bz|f#l)$uc5-rRS3LFL@Pt&gbfMZ)l~4-5|5!1@gg3L1OY?OHYmcVG?|3~gZ}(%iQ)p9&HctFH1^W|z+H*B|<uztKT(%<1dfxw;PO{v86gHf=63XshaG^FnFfSng+PD#vt9$W)}bsl3Z8>y>%Do(doy9<p=OxqEil-ByTnoDa-VI5-s!N|aInnJjqBmg-z7=}sD0yW4_*a6FKV4CKHC5Iz{i@I4ddn9IFzbD_>0U&*F~q)zAav5<6hj2w8FL7v{?J_sEef5a;_WCAM71R}!4V*rFE8oZDO6AdJn%C2<9RuveY%0!_aQw1LnRM%M%3&N%f9CmRdV3&$WMJ%O#z8-$1D(dqjzOH><u39I$=IdNa)2^35LE?GP#YVv{1gJVh0;JTlmM?*b$P*EXL|({(ih!ZXJZ96<fHIQ_A1*S`dlU$m5R3FCjDQ9U17Z{ONVwNRVmu7QNE8nqWJr~asq!!b8L$cOp-3o}P7-R0SQ+b)d?<Vzs6eC`Fu+>yA}|4q3W?$&5ukzD?xRRXaD=f(0vWQm5ED3IQ4tIjFu@c~BnUKwWTD4^?WH6OX6nz%>Nv7)v7nnU;aOe-r6e>X5z#;*Lgbg~k~BoE#>rxJMMNJsc@*-Q)75mptC<psg+W>JC`4#PEZ|+JB(-S2)H1ip@RN1Av(1?0+LlaLOZ9DQ+SUc}0wR$n6N!95!_hw@5@OMoi`g>e-N=2_%zw+|Qse1l_AHy6oSUc|AXe?dt1ix^yClajfNWc@OFdmerDnUkU2fdi+(x%!b-bDCSaNG@oT|adyjxM5uKSjZ>2h;!t90)3y}9i6>zvJXwb?e-yWS?(>Q+8$I(M7aAh_8--?>}OO>JMzb$NCtD&_+_#&l&aT+>FB{Zgk@CzDzEPRYyOu}9q(LyzJiL=kClq08NJ)yRYs7$}ONdQ?gq5dQ0@6eixYwRY}yyKQ)2SW975IeTAOx3+c1t4+1U&t2=5`_}B-eg52c%&eQGdSBOgpM&Q1LApDA+sa+opRa8n-8t<U6%1fZ0U0m1&DXy2RqeO`$L1JA_Bh4kw05LUm(qsI^t&5VR{z!#P>rohThQ3IY-^kB{tF*^B7|902Z8fZkb#ZpznA15<U%n&FsS_IG?^XSW|iMI*+q=1qk|osj0#}zvE1>xucO~>DqUvSR{F#?$}OXV$(EP0KE}!D@LJuMteUSjHNONYb#-f7BQi<j?4V<9K_gPGEzC?+yes=xbuMXDeOnXsjC?#CK?o2ed@uwZ{J{5=f(pq%3qjC2Q1L=A^A0GCW4PWk@}3G=96LFXBE`*&bvz5ZQ!Gf5@Vkg87G01O#<MUW42=Xb7(^Zn)J9VzL1=Pu%&YmzQc|eQVo@_H(g})MTZmUJQo;Z*3X{*{00l)RWpYp)5OD&oRXaf!7aR@h+RCe}y(SOoLXs*UZ<2u?9vG1hj*7;Fy(9z=Bu`;bNfho*)N25vtn7FtUN)s>t0q&MuJs#}n7Q>%{q~OjyT6!unX^@W&Ub&ukN&=vQ+?Hywl;KbU1oI4kPPQ;9b3E?3~RAWx4AZ?W<qqkZ=b!pzSo4g+b;iGYiCvGGFvls+ppW$`?a;Xwe#jyrlx}+kE-=LI78-d{md2f`@gI9rfa@TU-vh^n`%s7Ww2>e=a#rTX6~uhb76AI$H{kv(zt!LvvX|@@;fJIBi*~+cdfmFnLB2h+?uIs_AQy+=HIQ2c5@-SsqWULM3G#tXr-sFTdg%_kkq8+TY<qKqoTU{LpNvEPPcO#FWYWx(^fs~ZJa-2&fT(POR`ib6V<5tja$2Y@9uS*?^qr4wz|9Lb~~2a`q!;<r>p8VqHUR<jVW%&&gtCvo2st1DzYz4>Ec);5Rh%|cek$FnX)D~ZM>iXNy{wiWtz#k(AdbRp6xXkKLy&YK1kP=d$yGVT(~3VX;54bdY7rQE)%RMMj|~mL6Ccs$%4{p9f?kzhl&|vo@o(0m?+i2WSvt3O*wJV@E|~wDW^-?^aXpFFOA%-#@u+)Sac(h1(h_)Ar6fNtF(!HablsN5@*8Arj)Ux)>rQ)r_D{Yyb*`ltx3ckO*kqn9Qm$oW&x?3)I(5Bq=C9O69@-%QDJEsiuMnKffuET%)#V91SN=2EYOo+nJN-SWVP8MF}BJse?|Ntkv$a+Nu%jaI+7%@O?D_cPjVh`o{7Xk##td1m&*lG_FpZR?&{9<imkcE?#~|=k&JS5=c}=`&B#l4sp6%txt$#kDuoURG3yPR2p$8p0_PFI<H7+pgvJ9hBx9#zy}0_BxnUL-g@=vc1obF{8WadXak;5_Fs7s?s1Y$jFQVyKkjkVNG&CLuoBQpAC{SjSK`1qGYB_m`wp{O*Bmfe#rbbe0Bzfk#h~t~-3;+YLQ2-Q2QmomKMsfl!4A%D`2g`*7q#yykja`r`nx<5-Fb-h6XC(91Qjl06(VzeW&g3Cvf>*P$R>fKfWh&or*%VnKU9>#Yq$Ewyu~;(5*<R_AEtaNBWn%Y)_q%%6lQa_4xJIK?H-+Yz)Y534l+<?uw-O}Chep(;1gAtZeG$l1AM&aI-5y2SMu&?`g!lJ6-t)+1g%AWy&c(se1J(X*MUsjhf})FwNMR)L(u<lp7WSDyO(1ESsA4XVgpoXjk$@<9kK{pkl=P@TCX9$`8J4W56t;@un*ciFKmZ&Z5>6x%c|@ehLDPJs;);@rO@zcSEtbfT5OM|@Vh|uO00e`903ZM&l**McR)9*%iqA4P{?&b3_g)3_B%cy%5g|X332#(6NLQ5=pdIIvSX)Yplu&U&DkcBjf)yyrFr38%0mfRxDDMy8#hQM4L{UA3$B%$P@}z^YAk2}<y8<Grch08(&U!(YA|`<f5b~WDYv0&t1zoQoC?C6XApHz1m|!DiA3_-MPP$u$vFL0>Y3#fH;%+6)Mpo5H7AQQjW59^df!9|J)<|Ag1m69ZY%MgRNe*VwXIie7(SLEvh37ye-0CNZ7jzfgr{B{q9EFSOfq8(9xobb_@$78pvM~*m#Tvc`Ec_obE#W9&6-5WV^$os{2I*q%NfT1l7-&13si<1&trk$z|AkezV26!m5FW=U3n>wf<sPG?$4YRj-i-4$pNc4|cgU|baT2vyNNp`iA;<ud!$Hp^tl2JjlSHPtX&yoCiZj8kCs~gRfK{h3%!+HgMlv_qXflCBEg+7h8@Sq3^-TFgjHB^6lbj&m=JMx`cv&!uEFK5yNRt-^5~m5{DY#Y|rTCfE(k1|DqoZ)li5!&1ESoh#j#Z%e<9I++OehgB6}~8}m4R(>H=}o#YGO6UC>gJ|@Ud=-DOF3Hln5}BVGF9wRA%Ta7dh>u5;L)qin59s%v`1vkKLKObY6C7<Rhj8<V*?rtb%&?;>h)6{x58^goFF=c}aSvg09)$XN(@ErjhK0s5(p791M(X-n!br%c*#B4xMMQBL(ru8p*>w=`^gcJoFusLID$mpwa0$U`(HtP%(Ic&4OYVACRq|<JCAIGm}M*mBdiTx^--T5TbBlQF^CwD<Wc_rFJx4!&=cs=_s|BC-V$&xT#@jMwqt>Ey#Ci!xNmtQy>6^h5{4Y_>hiQtaJ#DdR)IBUx~tz6bvs4B@swZnP`j$!Sy%^)kzl4>GQNh1@=~o>eQ{H_|ixW-~FL-cBz4pVun|7L?LTzy5a4HNEnKW$6<(eHe{3^Yp6qb>ItkXqnR+&lcaQhhf8S(DkdjApq#-kITi*eS(vKZ@uGTLp0YD;@q~Hz07C~BY%V62Y86c4r1X&=tDd!S5KudZFp-{+GE>fx*#qL7PIHxuJ}gPOJ3=Gk9`Rt3{fs?a$^)_i0fx}Wuky@7#wQH>y=vB{zrtARJ{4<TY#;5&vZ~L_fC7>}36D4-dIU=(I?Q|Y$Ez}|?|QQ36@U_;KxoHg;;|C)Sd7Br^l&nRFtey#IYnWIxq4|*CByRD4uWx2Z{vS#LB#j87X$u#i<4YY^x;awSmE08;@QDkhyyrK82rntqNX^VL$^B3{i*@Qa;X`sP6%>osF_@&>l|M9ExgipsMdU(ySkO?f7U>O%$s$3G0P1or1DLb&V|8(7IHtK?MEkcYxd#^<(hnpmGi4iBPwG)35oWEDlkb^ke(}#(7a?LV9%Fc>k9n!T8}IO>onkn4Xi;)>bQP@&3#Y^Y_NEot)+M`I?h+D=3<%@LFYH@%7f4#y6Q%%3nca9*p>a=D6+n0VlhnASBd7E1&(Nl)M~ig98thUx7m6|yee=waHU(13EppaED=Hqg1o7t8*3I2^r{z78NrGnj*DB>B~iZYiF%)`Tx0lYQmby?Zyu<*5B%fSG_SvUl*`wqR>66NZRsNGw!6Hp#Q^;wY)a|YP7|yg)aGl?J|~0iK4;0M1WmO$Rwk*W5>Zx6R1jvw-rN@y{9*Z>KX)L@9LP}{EtnI?MD&jdSzwKxnxz=$%Wps8N_Q|W0{LKAjElULoy-lLYnE?pmk)fV@H6UI`*eo0{69#)rx|p#z{ExwY={n%gQ{%<uhY`ze3yJAh8)-s{pRsgiVK}L?J0NGeHuYk8O3i4Jw&R$HJ8KO06iGnUjZbUBvn=93+@Axb485B-(e36`X#I#{>?5{N$ibl^`5#kt>Jn({hiGrF=9@Cx;p(|Xr|$oH%u7eRl;30H$$mp&I>AC^{rG3{#SgH`1-5G)5?Yk;CTA-iLP9ZfAZ0W;TLFGWau#-dH=2t$bB1+%|{@pQleG8>{{Ub{}9F+XoD4rj<qY*@2b(XR~<A$5N(TH*H*&^Z9cZrz{~`i1^JICQ8xfeq%k%F?oD0jtwjFC1cmPmK;k4LUgiQ;|LgU)5L6F}%I))J{})&eq)5>nh~zxt4Kf$0V4*n|2%vQiDwq49m;yK8p=>efdHk~b0H+(gLU2j=*cGhf3So@~F<Bv;48DF9f~-CSsiQ+}bq=^mTHo4RXRYAU2&3zVdPMKqI)sX(G4*ipu1sh|fvQe*$h5Z(vdqEvg@YB7#}J(iT1TS+{DwMj3TfS{F1o35ZUvyrm8Mka6V!G#;@OY-_FC<-Y*EQTPdwR9vYQllh2aRtN0`@3xG1pLm;Dox%0hLC?b$F|JW3d&t(cQZ-+<yBmCC-;41|hgSzAzGU-HmIuFfi#XK<IK%P4f!V+<f{-f*LA2DAmSp)9mENRXaZ%t0zqZY>OI|4{315CCe}y!ha7O9I%8RLF&btBZg%T>JYW0e8H~gWWb&w@8*@h?Fl&o}r@d%>BQq_(c?QCzpK-P)714T|^YhYJpSkEUniknv<<e8~NMuX~)T;`Cj!7W<gO`0a|&Kh&=L`Y>TtR>bzjnYXFNzJWAKP9B!m5U)tch<^aO(UcBjH2=b2zDXdj(wXEG7CyT6P_6Lz%8Df`@p+(#r94MYS4cop6u=vFPFe1;7BJ@^qTyU|U(<qpfx!rPw_sT^*1{~yaUM+wYC@lcpo=$oGDAo=P&GJ4ujk)ry{Qf``4h0x(#|QQ=IdDgN-$eBI4d&MAu^~OTh>{hkQ@4#KVaE#1GWVPGPQnE>j7<-;gBWhdSXY5H6}N&L$x%#=U=rl{a{J%;0YcoO^37=dvoxUu%|WQvDk~dP1}_UxqKD5`>j-%G5`m##FXb8&v#V*?Y{C&_ps@WO<h5<%9VbPL!?>W(iBndxXxu4Q-Qwdo2`5bqIv3QSAuveKXPB{8+9;sd!^kP6Dzta#S8^)`_)3Yva`2|_V*Y(>({1>aa*)0DV=ve!!h?TPsKKS-jD}Z-s!_Z~-M}DO7ow-;52P|!?)gu9x&fhs9>^3}o}|7X!)D;SrXvCU+o89nTXvdck(5+fTkeNubxqci`D9y7H=Itp44LO3?PPfbW|k~~vnev}R!3dl--VWp<`F<31XdHq3RHY&8X!x1>#oC)+%;XR^$;k#9)6UoKtM6;^D#4izCR?b(>ta;AO$OkTe@QCv55+0?ka0CvQ<~GQ7wxwnfsOE-v`<(3PLDIR?88NgZeOpkCPJzM32dbd|R2ZJ}o9zc8KndIfkNMG^_wa{dUZK=`ld}#AW{@h1LwFOo$r5)6y+^qaGey4HNqxn3@Xb;(?4zu=E~q-An)*PHl!vB7GJ@9(khE=Ce9zcYHlKyNcq~DNp%|(GHG?!HQ&$=<!}F%xg0(^%8YQ{b}inLR9#6LE|E>S2CWihgHgQOK80IA>g6CNR><7t|cMow+ihoypN%{3wevEzD~&{3P3#PS1IPwrbknj5yutgEtVgtyNjX5GsDscEug=SvuWF3TSZ!<+pXL$dm=u~H<Kfz5)4TnHlkaw>4K&#_G$)H$Ew>OX;wAOyx}ox)CN30ffpDVbqnb+eu@%8S&dH5Y#zdEXk*y@;aa7@Lcz?qJrfs-_%KqwN4jJolFQ>ti8p)%gk|XNb`f-=^J8h`2wHg{19gFtFLgMg;5$L74?V2k<G7vwDrk2er&PL)FURY$>ChFz?AvpBRN|dTl+InXiO3m2lwSO#+yY_>X=F`n2^)k(Kwb<Ov2-t9(C52ft@2fIG}yHG!x}SaAgr=GZyc<kR|qZ7rb(oNFdL8A+n;|lc!DglB!T0ky6p&&dZlb?nIh{|RX-q2gQlb@J%A{t;sKg1$tu#63Egr_NZz1G5hb&|#DSFEPdY5O0|IXiA6Q}!&`@au-u@G%A{$Z(HRy4H9M%y;1-*>$NVsYEW>3##+9RC}OeI8fe~9J*fMd(|>znQ9FDb4Tn?YCp^oZg|WYAoQG#5ih`FG|9|3x<{QwG^q_ELOYd9?vRYjgl_FYC6ZztmX!%%QZK7C5UN=K87GIVUzd@jaP{z>vxVkHQ#^5m{up<H%z0gSzP^j}E(3-Ai}$82b`J`w+AnP9P4vM~gtab(c%K9MSNw+rj}h$>@J;;wRYL_qLv62`GiQG@6)k1Gu4acXW7`o1Qp*8_<Q5?LssWMxa)p4n<VTe_-s4;E323U=i7%9dW!$3m4@i2Bc7;@%REr_;e7!>&Hb=LB+E~B&0DM)3pf$EOp+}%&fLXvQc=;JTmuWiJ#ZdC%g&(-Q$U~Ei-85JRlG0Y&v;+2)ulYa_!Z@7tuTwjrL93HZjUNJ?T42WsT9~YdtK>0;8p6=GRQ^aT6K!4G>D8YUwwq(>@ra;yozQ1|g|O|4*WdwT4lC<FR+PmH<nOXsN$_Ul8zjHSDB^Cy}rsSM?`&!op`hLn?o@M}+HjeJKA4+7qRM`b?THYTJCJ<KaPtEDPd*3=%vjq#RFPpky=vR@BU+Bf%8j%)WE`M!~2*g(ACvi!^t3MV={Ws_@8G-t)l9S}k_|KPoOYFO~{m_O8ooG{&D=V=6=zYZ@Qqd5QD`mmn6*WRlkSqzh-$95V7(zknk3oJ^DI32$Si5Nr%M6c*;dzzyFq{2_s);2ofJGAI{&8)ptAihgNHM24kIEubcFqJpa6zDZWtrd$RKS^KS-Uqw&JU0fAAFwPy2;_Nv24gxnV!LXMfJ><$F+)d=EU{!V_CIuVtV}*=S>D~q($Q~>M0aMCvhFsg@CZ+*)gIa2e=pOoFD#mJ_tY$zv(Jb_1H~zqZ)@0-talM`4-g5Mnujb4^Abt(+g`ufb1_oPVuwTuJas>oQx#N%KQLX+BpV(6Ev8s!fQpCEff&tg4Y@L#kVX>uJrCPF7AXiAY!AQT^3QdnjcCyy_Q;HV+8ky4OHH`?rJ&itt&lpzN&~Qyu?PlGiRR#}c?*l7{MVE;VHLZJKEmGJuEo-Thp&5|u2XiP4i4Gg$rjzSKao9)=;XlE1r8#}>lYS;zAwLJ9Ff`41%uu={j<6Wu1H-0**H7z_Q4C$+W7uN1StuU|_G7tJTM#G9VbBTnZ_PGh{}DjAc~nm(D0&Z6n^^L+%>#ho%}~!<l-3{moy(mNK3Qe?jw|@spF|*C3-1|NnXT6uK~POVh{gD3R1N>}GOj&Y4Yv5tX%awu?McZKhbQa|1eo_L2P>NH+X}&S{fz)qXKHPL4a{b_^5{3T;~$+G1YkS6$}5k-AxCGqs_qi(L^9JL*~{AD<z89IL(9Bi<oa_{C|sUxgJwDa>o5*6c82VT!*Q4Nkg^x1IWL$7K*exc{dvg4W*{zNJTtk)7X}!GELoGO9#8i#k8in7)`q`dfaS7l-4H+4If$|&NN3r|<3L*@F%&L^*4sx2{gDVZRE~DF*d~V)aN~QsY*V<Hy~U8>g!fw(My<O%Ez7H4Wvze0_a{DA)aal`2?@T<pblcuL%Hyo<iR$l>F>Gk2s0Z!D;(TeY81O0lZrW~EJ!6<GGs<9J82l-TKVREI0v#Vu#p@TVZ6`A%w_a_W6MZ2wk1x$HO7;V4@>=){Smml><Rac=zWn?<mKw3J7@<Dfiv%Jt^Bdn8N-CeJx^*RF@F6NHR31{s?qa5T|2f35x}$+tr&fJJ@#fVB$mIz={=VZ+`Fk00_W;s3R)e61IlG&u^IftH7Yi+{AgmaVFhcr^#doHCIY4@3v91<;CagDrv>=YP}=hW`b-e%hgM}4hd>Gej=aK{Q{#1+`yCV99u8SlMR{jmkq7)~UjiBL7j;R4`|D&1?K+^V(kx=<GTBO|LZB#s;?bHa2$4{f|C7i>2m`fCJgon*h_Har4f4+vk^lP=+Q~{m*HitFl=AzSn`Own0EdwX56#bAr<?aI4JX!|tTVAGqeOXP$%d89h<O@HCAHhES*zf7Y`dDLEkSY6o^Rffxi7h~w}t+svWO-dAxk(<?AlcSYp!sv9#hTnQ-GDIGf`J1=O7Tp^vSO^P4yM*oTRThsi?U7H&f47K|+^uJT0f)<_N6)*nCxWVjDefsop6J8`tmdkr+*Zi)*X21g1CN7@18;;+NEZsD7ZX_E?oc8Lgrz4BqiI*jll!i0$l8NuCsMFauR#80bD*kv`ciC_7pHQdMBjJ}{2DCN$aAtnjXSmS^*wt9fQj3sh`Sf2O~Km%APo1-5;W^*=8?CCS?>Oi|9ayXyX7G@pt?DDGso=;NsH0gNjIuL3rDSh26OhUcGX|8AXen$hvFGhgW(S0a!4q*@n}D_1|1W*6?u?E+;Lj@&C~A>YC7GWPSsK9%)eGD0I;5Nv-*tL*bpq@-i>8f>K&FkU)Nz!=bM=}Z$kVxig8G5wZk)U)RiEftsFGq#VPGFI=GD#*=R{pwB6UekR5^|1jUS^_Ba{L+ruGo-iQ+Fm%V8jj1bAKyk4VPqAS<?p5L1~>bF^{Ix<MoNlChhjfuKObcA)fWv?3mj#6R22xEB-1U-r3!YyIiCI#Y~Nv`<({fvna^(?5+)zJX^cLe7_x9WFx;!Z^EWzAfepN$Q$3qS(bEM8rgGnRbE3h&Q(ZIuNB9*J$Kw0OP6Zpn(i*irAQj7)Ct-f}DuUzKb=M_d#_=1LPG}+S>kKLgj~=Mr+bD~?#@uu96EZ-=zy>g;v_zvtGD-+pvTsGA-hx?-d<6=Tp0gOz(DCGzn8`Y3Q3*y;5aXkdu6-9M9BL~-l?MgpHi|(k!7yyy{`Zn7HD8ByA8RB@dH&)S6Mn}pS^PiP?~sJPQJ^-WOVTCA8RBvX)UsNlnFYW$^$hLo%1s{J4FMyMY*Q0>w0ydNL8QP;-3?HY1P2=dW<y6CQwYsmiT#k616{B{LIw?hM%8q|nwRCJY~)aO1B*gDpE@Q}j_rn|wbv>U?)g;uROW2T=A!Q=*GnaA-yCq*wCAUZQT?vIxLFoQT-1x7NR3~pU^p|QDhZ*o3jpD(!RJA-n<KOizYgr=`I{a3u(5OKAMzB$R+n`|p{R%1yI`OSP)6X~#$1%?%#FZ`vQ)jdg_m-#uqr!&#~zhos|bNc)YuP!Fkr|F3#3g%2YPXm>-F0<^Y%JvYN6lj-eObgrD?&5?6#b*K?}+-$}ofkLASASg^a&PyOoNc$-_kZ$j=Q2?PbN4dj>MLanB(33eFybJP9<@cC4+EGY3QX`i2};P`dL7EWVWo(3Dz>*lJ##-`?Ga0vuc5Ee|FQGFSQ^dfOV`vm$Sd7ZB9Xh6n^SeFV0s9%*Hz=>)RPV<d0YJnm<~JTkE?9Mc|=5aQu*eOp5BeE)PXnd<N`9Zj4JXve%3q_b58Tc-eB%Eb-m5^sZoj8GwX`9CO5@}v<8g6$2%hzg9{6CmLfA;5LV2o!AuDhOIMoVLfQDUU^hw`Q9p=_m8VXu{<>nlCmeq;GVyZ<OP!JPIt&fpOBC^LxQO95#u7mnQ)9Jks4r1ZDA4!hV{T>)p*tRg12$B?2RsFGIk!g?RM~zvfS?k81;J0va30G-D*5mJf9ylKeRFZV+4|q{RIGR%1P5L&Ui#an?mUqb_f&tu~g-F=^3VtQx!F(OxDM&nRBswe<pHpTxZt$q9Izvdm0^@Vz>8f{3~@eS7<#gRpwAD9Eb9z0O&3hIk}XQHvqDNsw9asEKC2k;Tg@PUxKM;W4}vHjrB#{%)YhyTrS6g{_g&HbF6RN(a1=ulSQ<g3$owzSOA*-eu9Ms#7oR1B&*>c^L+U<4j84tst?X)^;$3r{pEVa4?LJXn`@k)0o$;k_)FrkH4P#-1Y1#o;vVqsQu8w4NCFj0zSUe<82bEt`uK$%W4cSqa`_LH>$Gy>h0>~l?I9Hco8w?`_K2YHGt?vjF&*jZVC~skxd&T;bRooe9-j~q(=AVBLz}E{?Ya%fH((z<I7x+td^uwKzVCL8gZ;8P=>xPP)Mt@1U=Dt+c?gaVw$5dGN~7tT<rrcUs(vrYxW>sdB_UBUlQAV`g}OK>{(kgTl2I+$Zh*6vdCAx!d4dFePieZ40}p;P4U-bjq6wwjkSlaF)9T^EHPvVsTpYPr;}?gBxp|9PU)bd{=->bZGF{h6$K=#szZ@Wb<8Ne9N~WIfPr8#8#)6Au@t>ssB*I~`Izqc;CnKh2MDCOST?d$)>O-<JtVVvmAZvsA#?R(EwSp@UcRv9F&oR0ftneOzCH_$kkcC`^_zu5Uih)JEf;^xyJQ%t3MCy^LO~dL$uYEVU0m$yLDGTCYDlpIsmik5H9j3YY=o%y^l2v?<(JFo(O0ztcvB2`oy{{~;Ze}UqKa^hqb>8seC8=R4Wq(2<ZdHU1<X)WQiAGe3<3pQWlPZ)w{=j80+S)|uJ5i9pASP079GoH)c+jqI73r*=9*WM69{<WVjS@GZ(s1FY!jG)A3$OKZe>x0-P&<<K=!UVw?DNRRBhx>8gMN5xZXjSMB8<Da}nZ#=1Iv3nTnpUOjX@0lZqkG8Yn3S{aeXhi8^KLFxE|Ax8m0$6s)Aql%w8W{7iNxhQO=Dk(q-l_WP5K-)+*FM0MfGU?=S)if=zy_rJ6~6V);x7(v!7SKE`kg5x&}F^~b92ymawR!`zle|G%3OGy6A8e}RN=qR*K)5*GzC~}X(qz^uQU9dO5<OnZ4&92aWPH<llwfxYcvXycFfCmbOx>NDxhOUlMWk)cg$T*4a0v#c6%QBV-bNT7+r9+;vyb^@T#Gn&(T|rP_6^E~~&@V#KFwKt`!cI0QONBTkr%IH5<;_th4G({M;bB)GO2jZ8h4MedY~Y--=z9{np%cC}7cY*Ts#a;XW+h&qdiNe<QqzML=X4x9X;>Cqrd@+}N^ctOZqdqTN)V0x+8Y5KsO2yw0@QR+O4q@t2rWDJW5!-j4L(lZg1Q)n0xfRu;$$4j78p@49fDOv`P9N5LQ^|I_PcHEvJzjz;<vn$8fIA}Wz$fFYPhvi3051l8B3z)#W<Es1t#XRC&xkP*CfO8tY}c8{Ic%|AR)sybji1)rt@0N$G!M;ECuQRjUeCt+u;~3agc{L4Pp}@5f?@+p@g>3G@Lw!kjWQ=VS|WWfVA^=T`}3)g=O|GcRU4Njib~uv2xd*chCtbL5{0-nYZrqVDpBf;Wr@%F&~djszhCjWWTA+q~|D$R+!E>`O+tIrf(_!3=!xlkna5OAyDFujoMNE9Zh(d=P_K|)C{2umnsj5=QzFvx73aT3<;WfKLv-x)Ao{2@cv#|Er|xPz^Odn1gGF)R0TQ|8E^K!G>Mrbj-bJHlcN|Sxyz=*_k<rrz(9oKW7E^FbKi_O1aF-OA)(Sc;~v_b-xPrG{yWvN-4=W3)GkssFwic^`8$o>)J0|D5QaC>--w%!n!JFgn^z3nVR1bql7PSr8OtFaELj{|m%03XIiyA8qYyr+IC5!By1YQc%pcG2wbm3k0E2l5<q0A5QAh~rI_No+)E$7q=7>VkAD{6U!M<L+8|)dZK$Nh{6de*;BAR)<;_L6@gsUi_N74dM+96@o<DXlojSp<H8r2~{{n5p(_>L{pkUUQR)xNKvy|`|?NpRYAw)0XPsX|45&V~|9{*$8T0B%lIQNhJAyizc19!HflE+<<Lg^5D@ok5b^!=2jc!0#QWNl!Q`)euNpYI?V>dg5M4B{uE8f{=%sN@E7AHBdGPa`wHALB^KI2{>TCA|vymj_c6<&YrAr#Zcj5B;1P!QMuPn+9P)|^`@6zJgpBrY#p~Fu3_FjI-4r0t$<sOiUVOS$$~5?=Uw%P5H8UK6pY6fu@cp4yOtIpO9NOV0a@Z(K|~fmgiJ{YccgeV-b<Eh$06J4uj$YRTci<jC|=6K`*Q0`3xqi@ybq1^JVfzuzgR{$y0w2!N3;Wm(bJ1bPP%RYIz@y4GJoh%wpY@*llB<A9w`>C#EQk?T6it0p|3TX8Lvv<w~oHji}mVs1{0amotCf_xPW?T2Pe+i2&*I&k3owxBlkIEFA*~4$3%O1#~`)QFweC%#>DWls|7>V&(8%I5NIjFIx%RA$YjU2RxOaWne7mg&H`^Vggc{GYP9E;zGztBPQrB(kKL^}9h(~10OgYMv!5kvXj3{AhX(0y+(cRIAy6kmViJ&MwMb#O5jKQc-J%d~RJnB%o%ie<501ho)0;2opn#l8a$-O-%uti&G(zmN`67eb`O&dJa6j6lkuHVTC;RkpWF=cC&G=7ifO_Z?-YNyow(JhFV-Xm`<;ujF!e0oxoMU;*Ta8D{7n!%tW3+Hb7BbueO%<P0R5z{dVJdgP5|ItCl}2HZ2{Om*J<qNn#$E;GR+gTva&or2b`+&8gwsk}{GjZh<(57_ern~k1t+k95E1n_m7QpV4*5^ngF1+Y3K}lI(FT%&40#28-+T6hR=c(}G7EV$MhK2Z&KRW+lE*9ju9xnnbD1=O|6OZ}834l1OP0796)H+evSd|Hr7CakurNi^C>VPA&?JJlz9C_|i-x?@(5GTM<@UB$fNw=w&=+h5Hxxh_)!B`jke69ublX9acaF1}xHQk<kGu)YR`=FK!iMaajv;N0MCF*ZR46;nik+k^#&(%C8b<X)Ej5q35KjqAJFx^Csu=UI&Sw99RGdU?bm_Iho;x|r+^mmz^UesUyx@|&!vN18ci=Dz2d@X%69C?yG80s<Iv8#sC~2`(R;SzvSiwuDE%TZ$JN;=2mGJS%<$z;-<?<V?cQf{z_epU?mvgJ9G0R344azna_dUZ0sHD;HF{fcWjN`7lj+rEv6c`_nPE*Q_&N2b7IRN$|X;8C^`MIX<3mU}cDnvCarVGB1jMtOu2Ea+vVR!DcDRSmlpWEZ)Q~*a=7`RBsK7PE-?WGbc;8soWLdUv|spnqQ#N+KV%h*wRNRt!;J|Zx^QGJe%c1D74YA=r0u+|D0>Xh~DY~y6W?ITtj2qDyP3<Cq``V!i2{L{TPjcv{aa#U?`;ue5@l%>$afNRj8{l%Rs3yN!*0_1clY67NnW^}ojafrttQU@_2T9rQB4`Q=ktN3GQ9ewGAwH<j8S|^!v18+`<D}<^J#ZlHXqFN-88~nAlNGpxiBnxCXtkczJoq1Mcp_^S95>R-i2P*OEhdW><s7Z$E3j=Az2?v*fCzi$`5Np;fydXz@s&q67m^sSAU>OyE$k6qFpxC+V|Fbaa0LYW>`iF3BBE1oo4>to#!L$0uY~YgqH&g?tkjz`HEP|tRvq+K9RyL=~b3pASTIkv+sIRxAZ8xbUnqq}(Ro4BiIz}Q~BxhZT_nAez?Rf1oW?Wj|Y{vMqhbflRBd6ljTGSk@Z@_3h`!H=RV}Gap?=|ADNXfa3xYpUy<~*h2CR-%aXdCh)QpaY}1Bm5VHGOKN(xiBuYs2SsOgQ56vVyRcBuiAEHW_nFZ_fDXsd5e+UXLX0?1xdlWOB)92>jP?fSC~38!KC=Kk)(@Q>xuLwLip#k18HCs4}GT&Bvo^l0F6wH(H7m2UfteVYJUPs7G?$zO{<gS{rT6!iO$Dt)wM#%Vt)o(>8s)qN#fLAyyJS7a#{ED1$6q%EaUU)>tF<%g$s3CSp`L<UO;uC)o_*FH|p;q45(*NEZA}d38&Nhl(7S^X1~TK)>6rDKcv5?UPanwVdXQ(TD;&3JzNb)Bj~^@KPUBZBVro*g86>brm12TIB&E7U`6W(1SX`m8+s7F>_wM(Qu2NrZ9)dGhkw?;$YEM>8O6TK#dSVS_LIsz&dsAA;WkYB`<E>{|y??WP3Vh0f@TZae=_a);8l1vmy}wpm>vaRC31LKdwAmL065++*BJ)G-`YHBArvEz+c6EF8@3WBNI|C8<~CnI7iS<6_~jv7KjiDK?GXigQFQ349K*X=F4`%%nuetcm2H(wVO{-a?*T$#&8!xQ%pjJ*~qzI3B(%_gwA}ee~${^#~Ikxb?0Y-CYX|l8P>|}H4a-v7ER=aT(>v~%paaqI<RI2YDckZeTX#V$1mI|?7AWvggy|UIw9}VuDLk$xRqpCO_9;bHf_bYCl;a9c_<0FJ$yCrnIzN6lk5@!+4zBU?45i9?m-0O>2GErz(j6GFeOymh2;fU=Sox+V*JwxYPt<3PmU)bH^&E4cUbt=uN1Y0&CXeNvz4o1J31Ui@RYt(l9YutRz`mtL=fjV8epr`-=o(t8xdG*`H+q?DW3N&e9ma6y_RKG6;oa-zW<Vo@(Q<)njEQve}R|a0|hg+2p$#f0QwntQnubUz1;9zRAM?drApp=e<%ZQl{Rv}A6h3Z|9-9>Pi1eSBOC?{KFlp8Kb6(`!Qsz|##aAFHociiN`=^l_GFWepU?i14&roz*cN$Qo_ADpR4dhN1dX5>DnxA{W(Ur@_L43+{e{hsP5)#imD4HoQQH;I5cP}EK>r=PRm>|_V41kqL~c1y^8xnYd8K)aY+qypl^}85K$FHTX;UmB6!e~9EYI~RI<3p_Kgpe&pKP~eK><<}$RZp;MIrKU&|eQ=sd*F$B_5+FrSEo!@HvpZNG}@<a~@Iu*ki(C&d><8p_3p~oWcTyf>OuI%L&S;Hn2>>;7;GM*l$Rj$aHlZJD1KT(0iNYC@8zxvM=R2NaWI>`P~JZ&&$=czIeF{4q&kBU{(wis?11^?|`#lIY~G1n;ET<sb+&=*Uav6$lfG&gR%)VEXVm{=d1%8Kw7HzCu|FfOyYQ8$6JX{;Gs-%&RrKTU9IuW>sk=22+|TFAbMpKBEFqGRcsfdn<woW!ta2v_`R5mG<o7@4_DNdF|Bj9bW{5z%#5F+^y&_Rsl$^M%`CcgL(Sxgu8f1F2^S2Od8@aR@Pm;UP4|={+s_V{k{moCn}AXMI_&Yn@=OtJG(M5Qn%SZk5`<>LD^*$8@RDq0uH^pK7zH#6ngo%!Dm5IHj3(4yay$(b-=YrFDddYMIr^5yTfrE*``2}9DNIhle%nDrMfb>r1pw`(kEHD~=%YBCCk05#v;-2$_u}Ao0HXpGT<w$8(_|EIv-HZ|M8QL=UB_0%Wf3UdpC~be*}-6{1~)I$SXnMvLx*c*NxKpY8S@{{Baxz<Hu>Te*i3}%s@-my`)MVD3Hs$AQ4%JQx4|Y;G|cWGm12mYS?cV=S@rLSKIXY?m(vJ{=4~UjG5CPlDqse3a+M3@VUuiN2BV84!by?{<hpw;0wgNIjF3j&Yr%X2B28&x(vO>*Glb=&Cz7|!C9xDfwqhGTsx;QFE+o>FvG&rhKly{i+U5Fv+S6N3o5I@i5Wt%uw~mD4LG6EY0D||Txmw&9sG46tY&zv7vx{ST*<kKMN+Wz2)YGw`!3PahNm!{@czQPAW#pBh`O!XD8FHF&Qh8L_1q4V^`XiCV^KRe>+e6hgQo<EaP8KX5#A;d;TMkCjqOd9ZR57XiyACfU!^R8n6`LlayT(SpL&33>x!^w?g6z2X6;sh-aNDBlK+8!0uFxvsTuYFVPkWN;+oYCRLnh_?A^*$zDW*xG9BPn`#d)Y+DEc>Alvr{bsa?7}i;CM^Oaub1@mLM#U%hwKPZBLXuwFxsCqhn;zntF#R{-%hLy%ALQ!VIv(>cd~kH!HyH73^@3}(wbA&?N9jL(dKPk2eXvB__-;{oK96r;UJOau^PXsE*ijGBc1{RAwohG9Vj>%GD(m5OlH)xY$-(W8|Wz9dmmWGMM6GT0q^_^6(w5j)-ef3AEAOcNqRL|^1(b;L*FfCX^!KhN0O5Qd-!%j|hlsgX-W4+>xgVaDPf{O2F<<<L$6J&WHKgvB)w`8r9ml#==)I6Z5I1+bK30WrkPAH)ACzho~?rwN2>brZy#jAl*6Ie!#G+_t$G3#Nlbct&Y?L9X`(T;s6`t*_p3StHK^H^*w~F0Bc1Me0Z8e(=+XdT^vnY$FbcG71oYn=1L>UB~np08QYv3V3^<G8p!#=^b2TcSWUCwM5okoBlf}6=i~y<tW%C{C0M)7jNwTMvI;Wi!L;(!A{%Fq`4`XVn&`wP~znX*5{!8CmHIn+RixHb|#eMEQ~05gwo7i@+}V0<mt<b)_vHd*)gXa<a}IpMsv=AiV92{Uy}3~9BoEF6TZ%u)2!KeTz_tpo1f$$#OVDbA18+cO049t&9hyF5t%dd{h1?oF|45)V@%+>d&wBn3!f}BU!9u+|A<^Hd55D}I?zqqK0GSy=v5dh{nRRqS6ZC;rQ&LlGk`MW5R?q4h;*8@iAw5in@RLcf6%5`^Zxd>s#R9c)zJonW#`E0riKrPo`{>$%w?*(fHSW@MsHY`Zxi!(B%b@wH=<q7Ls(%UJFyo4#)fOM%AsU8fvbj&3Y+T`Hh(0wmX=!}P$dY|1MI1lJE~AY=YJQHYfcEc<_{Eq!F{39H)Q2(uRbs{UttGm`#pS5pWBLTYTt<b*P(a8PsNbWzXYt}$#4dv&L;NcGqGS}+F0*p%|x)Gx~0<>>F7aBxBsN|tOXYIcO%g-DX{(dXDx@tTPqhnww%0+9HB<hB#o2s;~E==JcYCDhsrW-qO{7*)5xa7HQU_bHgfBrdpWqx#);GC^@B>hwCv+ZE@V)@3G-gA0v;BeK!J@C3GU7Lmb0|BGGLtgmjxr<;7{x>8ASGE<1m%%!%gCqWY1^HjoRJvM>jS1I3R~lk>bv}gxMKCP-OQ&L)#62l%~1{NQ&(>GeYbZd%g?|)__p(di_-VGj(A<dt2Bmu7S4uA_t3qn$UrOOs<HFTn5onL(7*;i6J0g_nio@)j=a@9_Ha5Lt-ulyWJ4(t}V-bz`By5$Qgy(gZ4vHe#=r)3hL%E+Hdz@K5Vii{*=TBYF{=hBc&}m-Tkbf#nXl8q+%$vn2XjBBB}`7n8N~kfz{D9P^>+3U1+l&-T9W1N3FRY<QWdhsDB{*8w0Z+2qU88gCQP51Re}B5dzm<U_z2M<a2phkT<660N4=wZ|E%p<XH*etGr-O)*8bO_{Dyn4WxMA<*bk^&<yjdNc4cpKKNBmNtrhs)*y6ei0UGKduA2K<a1bsa!f`I5jp4@%(%pTDmeoBD27bB(!`tI2)FWE6R|gLv=zF7k?S{>$6cLzwB<>nh9}U2toi-}k4_<~>&(M7TCfu$Ze6ZjA_NGF@Yf957iLV{P|-TOWVwp`xa2i42kh*Olc-xB+rFepou;z3t-%2AH&W`w1DuK{+*pB~Yq*O~x{=zJq7QkDnYw5EzoNg!(0Bj)<M7^?WdqWngkwp-?>QOt)4TTyBFDDScU+Tjl;!>=8Bnw3Ap;g$4!Rsw+wNl>6oCA&?G)J=_tZK9oPdP%@Z`c%-94Q)3o#Ar?5y2Sb7^O^z;tJMnQHMyC6xnem7wo;>#1(SUUKHgk!bzl@r5;v?810L06<KotXcr%qcXKY?1T!~R!_EUKFYDC!u6|E!6&&W11=USe)*aesu#O&VV!HA-uN_fRwVlW;lz=1IhWvGW&^OkIX)H%ROyYVexi1(C<_c!A`!sL%k+c_RHS4%<Tlp4PNujMzwJ6Gy+?LfT_=pMArJ{BmFEcrbQ1Y##QDVP(n@kFFGYlI?cZmXsy9<`!S)f1@`6r+!BEASx3=QU8kY$<tmEdz5WggiG;bb}DZu7#!Lmy?3tY^t7o0g^rkeoK@JIppne1%ph3#PUL}?s9<`1#&({fES>=O-e@d`0iEnr{P8*K#BE=nqaM&guRX_~cg?J&3e2<qpI6-uEiX>&2f)kDoe>GXSH#sW>#0|$Hy^BCsJaLnnt@8OsWmld2LPSRPQu~)>S#Eb`@3=%q;=4p!@&WfzljoHM`xF`lZsnBTO>FeEGEO@3EW5%85)=<VuQt5FDD>+DowC2&}04f3;GM%R(Uk=G2Xd=93a1ojFk=YAH87bUfkr??;C7xQvBpHGukPOQ|^UkiW<Y7srh_h47wJ3ZZI~N-oY<JqWh~GbmQ#LJ!IyxgN)bXxGBx+nDHLn2u$aH>F@Lii@JaH2=t>D4jU0AA!rdmYfO-O{a07Y`qpGu34phkaI!9)?DMC_XHoVY0J@NryOj&6P5zs)J2GRkbq8wd@+RHVl;8fQ-9SYX}<{27(!id3=lk6sGzsCTY0kZ*3eU?A%^74BiM*n>AFS}nqQ(!X;xj(n_V6&HBZ^CuwH(XOhfaj_@1HxUo<)Zp;`DoTS4vWTGePPf^@PJm}TObcPYurJyov0b~t%1RjTNk=t1LvX~DB7j=Lq$wIxn&hYNwS-K{8pS(R2OPa!-$i{R=7#N`ogz+7kK#OOgHIB0YEu_5HH<#}$OxuPQWJulW^o6bINHI79YUE`u_S-yP!@@vJ%)*ym?$e03$vsEZK$Iwtf?Ho9t72(_+Jr&uJs>3gryw<E?J}E(}6Giel+gr5bul6ue$fk8EnacwpUu*6pr?*p`YE;8hf<*wJ{rr42a*;HI$O8YlGQ<SwyI3LbjLe$xbU#0aUx2eHqnW_9`HFDjkf-FZ)Xl5^!aknsr5%ZuldkOmCMGvRZ}pU-fVf8zAb`hU!G`-^kd)O+LZV^Zg2Q4XB4r>WuW@&Bbu=EVW@<&OH{;Ov8=D|9wqbEW^4;3%gbij7YI-mc4K#gJ@F>0ypg?&1-l`jF*@h^I6sm^m4P$v;}(&8DpqhO+BdNsAsF%L+P}vlnwr?Dgmzx@a(w1m1j5*Pr~I~Ow1sJB?xSDx`-GnJx_Z_>X>ewd2bDk3Gb(QYS_+*OTL%}!%@<U)^Ta2p@VV{$@Vmhe{Z(H>d`vA%(ME+P5{5iVJVr$NVM@SsU{gbfNH-r6lEAZ%w|&EQc~&~AQB!a;xkNfa(IH-<MI`<x{p1YB+4bNXHpp35Qq7oYqPC?N&rxdH<7ZvZ@dF0OUQQFamp@I&<Yz@38(2HO*s1}$zkpys|_z;_7EA+SxGA_A}e__fcZ&um(>frh0ca1X(;d!s77*r^kvio1*<E^OBzA0Fzb9kFPN(Y!v}49%rsSckNidX=7z%F<7QONKm?r6RmjhcF$Nc%XNeR~yh-7oOnw4>@*znqo(Gi(_{E@hW!NQ85VFwM#*vHFY}~~^I1EYKhf5=jzT|k#!Uhm8oBfYB;~Nen7(kGcjzx5Oly@@-y1H&WbAWUSBl?|+0}1=-arDr1EYKoSf@6_Nj!oX$ao03(5w8H3NQBu22>YwLfyVst@Pmaj0kz7GVge-@k)(tuHBN~l3YZ9m)5Kn|9Z3oTP$cpCeI~*H(2(AGmS1rjee@_06qAIoEMF!>_A8!E0G9sD{`DIlQ2x<%&WL(;M!XtlU?gPK{~y4=##Vd00#D<!>CptFk3&5!jD7GZzqL3Tu_?;K+t7^$=r$Zh@Y`5Yfg!n+sqR8r-qy%2(2Gi$JfO_WFiJhZRuPhquPlr)KyFg_7hDvQX^UJR%;a;M;Je4e)dcOx@x%7)O*g;u^=N+1V9^j+SQGy_67G8bI0bgxAqV}hz+Nf6mSBB;1&w`la@h133bvV~1O9x^@D!}e&u?BuJoVLh$NS@P%bV;|SA!)M;-0Y>a0IYNrXUAbcSgO5KR|B1cn=D8q-0L=^O8{!taQ3@mGHw=W;)!JC^noU<T`YnqTmOCw`+^eM-nZ~W(ll8@i}goZ}%5^4R>Av(lA!zFqqEc8b_v{nhp+$u*6AN0PHxCkJ0Y)b_hw*h|_T=fdfHo=sC|6s+9nOq&I_D)@1bq6i+J-6V;z#`#5nanSX!Ubv*?6VpjIcM6Zs}{s$qPIu4GAAJ`gk)=^uiWiKaGETow(^a7K3&@i)I9gIfTj%vrpcQDmcl52<<i}t9P@q9FRUzeHb>3mFC*bdH;m8$Tv*`rL<l4yNR{kX`7q<?OOtkS#UngIVq=cY*jVi)N><II)R*y41<`iu3aM*)&CWw!}}Lf`RR)|OL9K{x##Z-_<>)Uy&}x2J+XcaDxNKTZG?CW!B@t<ECCsTCo;U@X}=PFpDnVmrNaSI0B|=piBK9C`s;zp7i!Pltrb<qit1#y8P3!e~q2(Zow6zvJJ^fJ8?ODx6e>yA&|cnL9)luvA2@;4QS>Hi0D-@JWG13&DAwv~e?mUD3F7lSp%49*5Tg`4(_diY<`QtZP!>Se?p8)VWl65RmRzs6wt(sr+i=N<h13!pPalBH@V*7`~ZG{IPrta%2$L%K;tkm=9!2jw$@UZA3bpyxzGL&6)p?A=PtNk{wY+%?72x(gZ|#0$RiTB0(T)Mr{BL01RLv4hUcb2OR>8Nf(e2_)onaoXspEqOqaR29-*s5>1@>Df*kNzf^X2_s+=Qlq3bm;X{BBAW#@J0wDq&0xQwo?W?Ck&5tMwu_tm)%6JLWycwaEd@|LA3m%CK&UHj1!I^g%ZjC0&P(T$y(;Aog*09s?cZOX?3Uy0JaJPrwUEJkcatMSZ_Z`h*btWg#I#FkZq6dfgQJK&Turdz{@d~}gW4@yJ^&k^<{6>$lYtz^?HeZKpf_d*U-xjE|nLLP2?RT`yKjzXjcs$V~oQ-l0+w+|B$fd)M?h?8+ovpnVV%T$DfHv@Rv#CoL{iV}6Gg!Wck&zxO^Kb}g7M#fQ9|(&ma*~U-$~YO)7^3mX=^$+Orte8w>5ER^x6N*-oowhXnVI9$DBb9md=T8<ix0Zz@DT0eQAr+;M@pCnopV(_`Ctf-Mu>iI;uQDV9<Vx`kirN1ln|0D)J+H#1Q(BuJ>fwqmG8m8b8TImyoy&$7?5GZMowxa)0vQ1Vlx+tiOoAS3G3N_fgz)SMzfGm;1$T&P!AUs2cxoxU}7=B(QF8)st}cwD(S4mjulF*JlK%pB8~GwOPn1&^j?IK$~T!zDh%;ptdvR%wa`kbh^h$*uUWJcRm2tS&@9S)W+gNg7LYci;owzCXc&{>a5xnfzyM(^$`irMj@>?_2Xh5eJfMk05Ya^aK!yz(IQytT+Gfm+!a=gW!aWv6l2hh~eI`aBTlnhaU^+?`LXUFRey_2u5>ilak$rCQ2Pc$Ph<d@D>Zmu1P$M%nWCK#t)ynmv*{?4N=7NC~Q7n${4aY8Th6z=&(FRyqG0o<4Na^$HEY=5qqp3Fzr09&>{u<rU!S^`2=)6KIC-i>M+d1_2zp*45wL7vQXHT7OYQ7g~b2I*b$n>E=6cqbFHZ~+wxU?nYBOobbTW+C4AnQ#*e_&MtV(A%;fG7}K*c&Gh<sehI&*svbWZJH6vhdiEDN;R2(1R@H9=rFjaN@AV@l@=xt%<c1A1ow38YZ}|kN*<VhYPzpngsG-kl@5lYq*#`ouW`-WdO#v1d1|^0g@V{1B$rQ>2zFs0I~}HfUv2M>PspNpf#~8!`bZ+M@S>0fu^A$T|9@h9En0=9dB>-Txos+a|*)QCMmwfD7MqN|70T1y<=?eYInSeT1?{XOE$y5?rcf?laV^_Ji>NiFYt2Si@*ReuWE|To5R_fG1tHZPrT385ztFj6pD~G@5s^f*1X=WA0mPQ+f%~Nky#EGsdCKTTv;;g=131fAhbZocXaSiyB-f0p`Z0r>j2rDnCzGAZ)aAd!SfI*WG)j=RWmE|U^Nkk%S#kI>~P@_2fHXE1uzWIpOJWJnJrYlq9_)zj_kg=biBJvNhhaMicyNmFvr3o11JNh;xRDAz+w=sv(?1a<Tc7~fa^v;*(PkePm@lJa?Q+`<B58Z1ZQGCQH+~n&c;zrVZDFvnihsJkJc`o&)`SvNW0VGbxoZl^BOdnukgfKj0fW;7k$QJoTqiZgV_!(!r2^+k>7g_TYc22NT+Pw(cQWFa~!A7C?E54j&0fp0uT}sfJl!kgp-D?LY~~bUq9*WU|cz2l#rczyKJsfN@=cXb1I`DWGQ4Bn)s;rn5N1&DoJkuGCAxIMal`Z^rLR+imSL#Rgi3lq}KaJP`8q*m8!cI^M#vT3+%i}mJ}OZ>XYl+I4gWat$T^<h*g2QraZ1CD*|Dxje@XMYO@?pAc_~{+e~AFY@%!!iGO)j_>B*9u^77})vb<1_$SP7Q|tLVoMghzSrh@;pI{GS*&Ni1*GU}MCE*r9MN-v{K_3kK>~ML>ZbSq{L6%w!;Ri*i&5$54f%#lm<8X=7;fr#%$sO=4V>~%^<>_lwSCc=E9L~F&dhchlL3U#!T8yW@D8&cFDCY7H7asGV-4=$r;qjnEA7hxf$?!2BD>D(AV1fV}V2}X-41gqQpn(7zBx<ErS{ZgJ#@H^%-VySe%vUV#l8FT7NJiXWT5Pi$5zR?rH-{oLI4b|qL{oWwj)!n~L1|j*^Kn06^Boc{4k@;Pi6C+ZaI~z+;0`GBAWi4L!};ehjSY>Z6BIfc?qqlqIb6PTc@A@$!{v9KttBrY+thN;k<fp$kaf@_u}MDbF-TG$iZ=H=^o`amvKF4wSdpr#phIUG4VB@rv4!#4RKgnlJ#UAwrF-ySYd^8!zIa-8VO1pC$a|lh6Ite58$R3|K=lZKE!c;<rcOR~)HQ_*B7ATFDJ4nVM<P5jQxp_i@$-*F0=3+)&$|E52D-MvttQ$D@3>;Z5<7a7e>ED-LI@aXw%>E<WEJfL#812VE}WQW7NZ^6?{M<r!A9~G6>Jh$bT<_3mEMufZ0fW8`4B(vMAy420)IA+${0iJP&>A`G|sq{`6dw0dqGHnutZ*;uRRItT<*vXoyNCDjP1E@)6FM+wmazbEySkv0=szr++$B(^qb8+zA#BTJ$kD(zUl7q)!udr9deYgVyRTz<-%o$P?24w&`2#4Mmq5cWkRE@vqkrH3Z=0hT*?Fjw(bWlF1`EVPJsj+NH?)0V8A4T^zb)5epJ`W4Ih=QGgT%ZY;pF^IjKxaH;FqFg|K1s1?0U>XR#P7<+V=-Ypc)MnZ};&b$7QoTh8X)+F^4Ji;sG@H)&H!273kvGGsyAKLft6TzZ4vs#l7oLY<>W2+2M7HMq}NbQ&j<vo0(x7;>h556f8#zC|}!v3NK3Nu6xh%dBF~dA;>))SoBxCX&)9E0dmZQXq^F9CT7vO2r|iQKUeqO_@+0<p@=atW;{Da8$dJQs?LnM$VFL!pX23t&>TmSSpnk`R0RB)=iaRB16R-TIt%76zhXw%XWqgV&)osX+Ab7AB1nV`>d7vddAo>oKvV282PoD0TCbogD?Ob9x4(^BqD({4Z|prKlFi#)5^{y)HpRDR1qO08A^~bfPerDzzl!^0suoBc+i(Q@PQ`6CfIfYe`?%f>?M=p2{7voF&-!&CxGZnJ_b1x@%(maD;_op>@kSizt3YnOWq%Q$01ZtpNN9sX69A@#17tjf6eQtcH8zh-o;PK4_7EYadrwCCN`2@SR!fTgeyp_*L0Wx>Ih8OLcpOl_GYcxS?d;VAUb=1QFhHFanoOj=1p>Pae4otbCM4^i~AsG(|#<W%=y;an;XTtH@5uSNzik#P3W{2NI|V>{G#aSaTEkg6b@?zWaIkLwB|D~XjL5fAuRp&kwZTj$cE>qVRS5Tu=(Z`KadCMq8yGaaUTBO2^J`TP{kM`lUm5G#1uAl?Sq2u_oM;m`uJn;@Iu+{v?D|@>6zV&;mnx<ul5}vX1SAAnBJ0KkIT!uqBfS|KNF$vN|jjyIKs&{0<<k0u3#aMRSV}y<lXpF=LEA5fyzgj#TtE+^DeOxZ3P7k2ZM8n<web&u1P`k#}dwi20a7mBTMARzdJHv9&NR}gHSJbHE~s^)KG0fd}+m$Z^wlIYf;p(BkqdCBHJdc{{!`S!yO%3zmf$8L1`o&{%R^bdQ*I&VzcX^-36!U(z!U~HxgI}P-}nv#O(&dLFw9^VUZ*WsU>Ucy*xUrAFM<5VQwC6znY74Tdqn-kf(UA%R*-Lxiv{!JTMIQkE|e@w!Al7j$?}e%MORY>@2OldW!<)>9etU*1E8rJg#6soJmyklpYexLGwb>c$*fGgN9r2u#e+T<y7b_F54!~O$yRjUDKTX{;AhBJ(Cl9rUe_|s<)M5&F~W|yQvn#%d44G-RFsdewTLlgNpi;mgr?IaU>EsOCD!X3xDd)*kUqZE>m<wySAzFz#eDw4kIC&&}IUg?3VjKGP<~s?XTh;HCL6fdZ)}$pDY6+NFt*Q1*Q&Y>VHJ}1?)W#t_pom4rf!HL4FNAg3#|DuBP{CS5Ol{A*mHn=&w*;VDhrOmE<m*)U+dC-$Ln6(GI|RsI6b6LOaX^nS&sMbJISd6!mm-5KtxUyE*86Pc#m)z|bkas{M+djU@6ia~W_SKISF6I~)kXeLGo}w0Wa6JpH8}QzEd)O|ZWUiV3`L0_4~1F)8mxJE1~N9$b2)nk>dMaHD!xGWw&;RUUSY)aDSe@D2iwYo2m7XT^@{Q@HWHnS5oLeBkatlLDZBEND%?twa8d18`iaT49cz)|wZk08O|(T-kDrHF_TC-15`LZrz4aEX;1;oVX?jI&v*QwiDa?W`yWD((*Qi3qd<d43u-E6f?kqEGP@+G=D=sY|9GmA6nZu$j}wS=z7gOV;p=61b|J}aiyZF&)QG7b&a#zurc$w2&h9oTu|(`$Dj!(z1B4a)uvOs*sm^8<jkaay|;{V*@o%}ZdH7<!#0`jHlLbjHzhR#EJH2rouC0Q+1mCtYn+C764q=lGZZt2jG1o}xRqkze*t7yp8%rzkgWg$26f#|8Kv7OQLJE`CYz)l;5wYt*qV6S7;<C4xP)NH_8;WQ(~t_(I5pMl1|<Jw%;`2jksDD4?%q_eO<BmoB*faC{<G~~Hg`~n7r2Rg$RBviaoADmn@Y8Xcu1Or&^_dW{&e^h%|9su>lr88VeW$~43ur*MZJ5`e`n*31we<*!doyPiy!EMV8%|})deiMh4NnJ(=cuQY0mmH{J?h%1$(bmI@MCDY~--}z^j~}LC1HMipkA4f=V#A*=wvtBW#o9@!Ge>D*w(TAfODIw`mx1pU??g-diC=+31@hP`!8HQs#)emhAY&j3%z1Et58MkGp$8HiyU(5g!<x%SuH*X_*0V@bFUCqr%<L@{yD)z?Xj<Sn0-#ri6q;;qEe{v0A%!#tvg#RfYSRm>sM_K6|c&sN^#8^mM|+QV7S}cHOJ)4&cQR-)Ob?9!fc~OEr+eR)+D=4U0fF-`<#;`WQ(diYey@z7S(D<=ZLle$=6(y=>!najI$k&;{Lo^fb57J8Y@}`*lVU?&w)TMp>&^=<?KGuDY9Oj1S<DaRzG3!m!Ig9i~a`Pj%;nEyOs$XP~5?G1Qxkii5jhTq~T1N{z*X3C>+9cw+vNJW&|3%tpFJ#31ji#Lz|_+no4j)zV}iVV+K+JsjJTJl8)JQGxGDrqpt8cWwK-!axibWBB7V;-K-Sq0orpZ6r_l$MoqQA)*{F8}1RA&X)ELo=d_uY8eys*-L8t>>41L<J2P@mIinfC(-5OsSo!|h03Y38GwVoT{P-hyFW2CpRDpmXnW|`%v{>=+3sMKc;L0t4^_&W6m^}y%)#}f%Mw0~e~1xOE1|xj6)Bkl3aL$~Ri?R-&ZbW;2%Ub?qq#4&89ypI{Y*?a@nbh3b<}dkMsRa?)c7YpqB#uel0K+qjUNf<UygbBb>fl*-`q0pt5%J*J@v7&)m8JiZ0497*bCS)ga@V6*1Q>6AYn}jDZJ~4P4VaMNrl8}&8xu95C!YS<5N+_gYn)H`TBGdfnE&W8Sjb%w`BvR0qR+TP$#d@qycL=bVsyjZ&lgkd!hkEHen_otx<iINR-@M!?sYb?T3iJAGm;lkk6P;js)XUOyzpj?CoS2fiM?ZOFI&Bbw_WR5)1-NGZknz`;B*P;yG%9qzvIm=(d?c0Mq9$P5im=u>r`?wmsn2gp;tqpFlnD4fnu@3$BxqI6|(})}0ej_F#;G7Jjy8EapIjDR8hdTFkEsMl?l$GzJN}U!Bt!EBa9}qp$HmoVWIN6_s&&XKf=LBiGq&7&_n;DRnF-K^Tp!@jn?YwnKk{kH?yza7n>M+^vz?C7aOJCmHsW3^$0_OtsTQxd$Q>^;tzoq#+P5Qov%thG_&ekhl2&A@-X5gj=tV`=>igIYpT^1U4`|!hq-2Xe?(qOF!Hae71WU26O|%`piM7&tAoh(HCOhZ6GqFo}CFhl?O@)IeTnl+c>3&tt}z`4Be)>1Q)9K6i-+bUnwwTWvMZWGt1f!l2&tGJ^PtUyW@bV__>S(TKY;-g?p{WnJJvi@OW%1DxB0QC-^q#i~b+fe0|{FSat%(b&{@gcU~Bo#!;!d6$)M1j#NdgHN+?|Hms0|{D7pX9qmbkh;HG~L<m6x;OtMK7}}YDRZ=y*kXtG}S^*Y9k0ke+Hdk5)C{Iq1#j`pbdN`aWR|RUH#f52pKbg_vk^Lf9zqZ?GHzM;Y(H|Ii#;kT^YYcL2)DPyibq<!LZ9+B*s2s3V1LXYD5{@n3U~k0k8)=|%*U*s-;7~9iM1X0d)hnu=c^II_5me6V=u&p$-RT#LY0dID-7~66J4-@_FF&(FKVWr*l&P6JiYhFjNB<exh=R`m*p(%g6p5F=HnEVM>8CI$3tPb+(<;D%h1xKwg`R#v?Gn%UN4xdE>DOY<azy2+*0rT(#94ago*e>WMz4@6n{1Fvd?o<tp2}7%0jI0EjK8}AG7iq^am)&|<L9mO@Oobslw&Y=(RS0yiBN0jH;~Q<Vtqx20vG*Jfl3}_6N3!{dW@U_Y606y0FHh^fy%|RbFlX|6l)zi$F_k~NL8N6;uNG`oc(g81M;YAc1~F?9xYnSl`C);lOH0%NluWNo+*omo+7-vOxNAWh@p0NR=qg5O%IKL8boMZgQ_TwlqL1+?mKMLii07^Rgp?+8GUV;T_~EyUbBBZ`Y;ZynB?jXxN5|$7xY{W1C~Y*pG6oE*egoGr;&=|LYL*GNYCMbeOA9Uquila5xCA4p9}-%4@nZ!8#4|oMfay<o!^b11rAZ?GKB8TuU)TrE4c>;IQnP!CV+M0pMXvyFu62h9R=&*7NTG2&U6t9#o+H|e~3C&q4i8Z0{Oy}fHMY<-_>^Ve?t^&gLAEfChrDJfcCfMXq5k{85%;H4%ij`GnKd-W|wIEZt$p}scc?J*mK7|vOYK}@Ea@YoUC(rqQg>=0wa7@@_dZ=_12dlm8~-s+$!-n9GU1P9TW0W@n2m5#1!2$KRUmdFu5h?VxkFPKsOrg5x@)^Em2i8fLJDpo&`nPIuzL9CuL8u&Id<GBBUUT_f{<=%VOvs-6*|l;|26u!D-{g#kZw?>z8MCKE#vfFlIH~uuReG9DyMwh1NnGaII*HHY?+;-nX{_qh=gB#HIXM5zu5Dl6lB6UQfW27^z!?a(FBdl%FD4!Ey1J|9+Suh%as#{~=J}{jF8A#j;La1EPjeFO=C}kT2re%Pty|BU>X>p4&n{`sX-U`$c;KwoBYT?4v>slX;A+j%8U+Qdnxt^pliVGkG<f>=Z~k41NF=y}H5-0uU8==L)LaKetC{0DI04133=IbV=l@IB4g#j!ECX#WtdGOW3yQR1%$8S<?N|>+O*F7SJodTmMGX=RN@?8T<ti-tGnAC79=2%%^huVGz)*L3#}=H57okD6C=)LS9ZBr}|o0JbYl4ZaUIQfUOR}Wpkz^;-B8jPPp<8eGQOKn?uw+2Bhq<bw(;+Z#qj|TEp=%3taaWi?$9PtHX<jbF>4+_MpY84@~c`L>jS7ts??ox)ub%|4M$ESCq#vd{}NeJ2DAByJ4Ci4bP(Rb*jVy0Qj(kLH|!s;S*P$>BD-KMGpNMevb5(K7J+(yaskyCgf`0$__@c)Uw(T##$9B9+FSEm*yHicJH;A#cLG?Sb?ZCxN-;KM=q)$_7#X1KY}f4S(C;d4%nZPu?+Yh=N6C0tk{@FfjMbtar5+N>iVN3WV!_s;=2U!eC|Olm#|*y%4@zpswN+fMu*0voQxFj&Tx3_x$F-+rRSK3U0&jGO~8nL4WjvtnyHKDMzy?@`QeG?4+D^#%N0K}5*ZiKVXYt^N}{N!*kNu98lI8JDO|Dj!w#>?C~O0a76~!Nb?9VWDq(U@>D9s|inK8$MEG~li-ZH)01L9)&RZVn1KOnQ;a*Dpn**VbMsw*v1;3#D$K!J;hPwn5tw)STKT^nReljG98H1edY}lK7XytM3L64l)-ae;1iL{#JEHA4W8EE;MIV9V5dLzURHL_z-($-}i*FTE|LA4eZ*&W0Dmd1Y+|D#|#0z$FYs*s^l;0XXU&$s`g%FBmo)&P1H&!l=5k9nX>n0pZB?!cQ-v^^J*45QQ1KpHWm?z|95Y3>7&{ox2^qqu>g3L_vC2O43=^Zfm0=TJ1?q5t`b7B1>>ORa)9aN@X1zUJ_XQ%Rk|Lwg;7ku*M_>E6_>vt7g4Rn*!-q~d$K=Por%mZYPcebya)SsVVNKUK-Ad6<r|swyWLKtWf=UbqbxVJiVPU^#_DWM%=X+uUT-C=_7rFGm=sf${zVE{IL#*9ze0--S7W2`ws<bcecBfMwm!wR0GJHWcT+Uv^-ZkpVYQ{VT0z=t@?#z_|sB_UT|k=b?kq!+fa#)n8#d;W+2-#uQ39L7@qr34KW8P(+vWvb8ocF<E2mfu~eBb?tq>X;VjNlwDP+as5fK%1;H!1ceR)i#Xfr7Ckh(NXywyQkcC6T#GaRTYQt9?rmBsN|G4t=oN?F0C`jHto_@nG3i1IYuLf-2x6S9W<bH8fG$xK_0b!0BegG4z=IJvXPr`o^Ic5fG3FNr!ML12$`3(JX-UjKxY_ZOspeCt7e|K*P{|b4BGw{NjarK!Ol!o{34YMv?9KEo^H4I--19}wi_-z4$b>*5N<<LgYOYuZ`%iJ7(kIh<<yjGhj8&Lb5Ub9kuoJI_)$gR&>G_-&CE3}0B!&C)B8{ah)eC;3nd3pbzdN7HStfWq&P06x1<Y*M?OZqIH3Cuk0;vZ)eRi0$1D#JN=8B)ntMvGy(V0m7esz_A@UeguZpSFg+UyZ=r0Hn~Dbz_}Mw5h#U^yS|TO=@3PMNs=X7pdK4fYI?p~to<bnhC8$(4t`#t$z`A9`139We1NsT%*x!u(bsb!l4{|Gko+R4ztsLI(cZD>j56e5kN-L%hD=^ipR$hE>&lZ2i_-jECOFF-=&Q2P_O5Dbv=Pf}JlvAqjxs=Vd9L+#@9+?$RtL?YdM@UHD56x5BIGJX??;J^*Uu(2<f=V8Jj$Fp*`!NJ(Xd<xI4R(JPo^lqb9#-Vyc1loOMY@FB%}z#P{4r&9S&VEJH@=$+}y+96mdThaZR8>NNG%##fPHyuoZZo><4Z<IHHF(bsUT@2o;ppREU)r4z@E2ZJO<Kq`0pwOpc92S!(bm|u{5CqhHZm<Ur*du+J)x>A^%_E8drW*sy;j4DurIs=&q_E6X#mmO3ik`UKU{>J2%${$B-e`a-AOcOX=#A3Wc#om8#vqDCrdD+vzoD9|=<Ld|hidbVuuAEZsf7e3KdF)jZaY|~Q8O?kcOS*a-&+9%8_&}e;RI4&v|w;leOW@jckn4QlK{nH&^`)715vi}K;AytZp4K)hCrKn5ij1jTwzpIqM9@hcHWk~lo?U2U`wKkQ6z~nprdL_k)|EC)3+{7+aT`Z`9dG2WdA!#WX)sjNc`ZDVYuwYBY#W{upFT@DT!eOyK}*u5{D{&pUFGv=aR=Qm!4j@<WXXg)$UG&fWf74nP!rfVAgW_ho_X7e1h5!w)MgKlT1mK3JA!H_CXj8L1^?o)*Zrmx4twxSG`behVhv5EYNUaWET+`3tHogGPcz=l27uLjiSQch=jKj+ZAWi8YR!}_ur1+nE&Y*-Gp-OQ)15!hrt(dU=+<{y}Y0W3EguD#(8(iM#t<EP}S{eM3%Hd?IeWo9rieE2R^77ULOl~ic<5#koaQ6YlDt*#jobzwTxqRfYN#5Ogdsk$hogTZ}{LxkWk<UUiIXnSvv{i7qzkUJ0mCV+)~`Ru}l;hw0eR-#wER2>aUjzgv+UGMab|S%@!<cT~oXFauTIGlK%R!bIu=W#JD}q6gbg}g0h6*(+Lg*I}*I&XU_A4UyCM|VE-z3aTgU%O#^<f&;;iNK8LMnwiu(g!iY2SKKiWatz)dG-Nkmd+b@?$x1M7KLeLv4Lu&2LDpag?rj90CMw#$I`6UjfAJvU+6HY-3BB0A(wE_3ZCaH2;HuAP*p2weMbGlLkwpgk58;}x*vCmWzPVg>8S{b1(*dh91?PtHKlO3w0qc<GA9FAE>48)P`P9Nf?wQ>};@L%j-@2D+05~1*U5eQKR$_XrB1S)Vsx*_x$7~9)~y#s=vfesDu;E+0P&g-H6Ju0Eff1+q^ZgVf@I!)+F29f{fv&myLksYd(EF7522UE3~d1uW%o@OLPmRw)R;JBwR+t>-4r}7^q#5ZJND*IANEWGS`cxlD(gMdjl5DeO#*=ox<k`MTH?J{;q04KQpKtOcQs3N9I<W5@!?JiMWN(5iiGx@{O;@t8PF;P%`JsdQ<?7q6j=1y$~jqL6UNXyOyb$;VOad+tr5j)kgp!$`gQPPs^qh|Vjp1gWf-Fb8>MUSbrOlV<-wz<wP^u!<&Qfeg2JGKQBBD-=zEZxA!N{XilfCM533wYGMfex90Fakb1pyIfD#{EU)a<HjBlx(BO%4?lctPj1kVv`42q8e>@lXe6vFG}#14@=_Iv_UXo;MLtZ?pHb7a4lL;<6aN|AcQ1(ZKF(MPtc6=H`C~f<K&bF_7Ra@RqNKxi;1ogb&k{lqqC+x_W%A!^r{hj=JRKOjx5!m?w5FLpEX&}yE5#Nm^<6bYtoGk{G)vIzWWu%?VwEchfS#WSt%NtIozZ0+&dZ#O))wyeuH@)`t%GEYkRwDckgoGVc9U8zWll2z@XFZ$+NMfSj!FbNx!q?1l0knhK4!@uow8el$ZjUSFpE2-Fh&DUHu7uIL!K-Q^=BPKTUy*kswg)X}w{Ytqb#qDPjD&4~-`u&hI!;#h-`aFJ5by6;Mf)ANvWQ0k$E9+E(`#iG)z#T&6||D4Q;Pkp$`dz1_(}67=R^m#ru7uc?-&imeq{g8axhNs5}AoqQMztVI`jx`u%9YOAK)Pfxkd)y^sDnuOh^Gyps^eu-2S!&nBIQbH;1lLV@_R1@BqM$|XZ8Cr|7hKjAJJxoG_PuoF4<6TfUWps2}j7#e-Mz?OCl9|NO7I8t<wwcyvri8SIY1CiJfMJVtbsJ9hGg21JMhC-1GQR+QM*81STKNqtEC!t^#ImgS-3K#>m=uwog6d-mpfSDQtiLjmADEWh@vQo7$R1YsbW)fVh43C$#eS%UX#aG-`7KXP{6Em@<tIAf#+G1H@Z?tzo~Q0Ke#GAMXtl7SK~h4lA<b>3zv`W%S_)gy0_R!IJ%f>ORtky9r5NKrN2E|IB_H!ewNhOUm9^OifAkQs-=^DuCT75J9;PJ^r<^g*I!L)YR?6%eF-AGL{|EegptxWn!Jq-zZt+8i!{<IoIfN#0GuO!x#*&m|Byyf7lBY<bT&IMCZgoN20WRvSp;5mDG`y4&r_)TS4~2_T<RwH`VC$hcW!W<0^;wL@u=!akP+Fh9<C1Sn*igl3tVGbj#m2?9Vo$~87UbB_CG87epU#C3st&BFWT!DRJg)PAriFCn&SAjLS`Up#%oNz*LAX-HSeO?Vb9l(b3Bbsc&65RXl>94{W)HE<CpRu1QkQ$GpX<4@&%lRAnfv6`z(FZ9xv}6$W%n`DJ%GqCP@aS2<xq3y;^`%eAy*-GZBm>O%W7IGQ8l{hY>sKBGCdbcP{>eq<{mkb&Q2`7`^}Zx29e7vaw>G9c~#lcLVCQqErpl>MD^jEfH}JhlQj0phs6=?#F=KmOd{;ab(;*5-0g5lN(b?Ao)ANIlL@i9FO&1!2c`aP#&4M1MF4JUM}uK@9It;|JMesJw(~#;IDkUO@#X~@avQ4*=zHMat!;E91~vJW6!&5R9>PwBF*)xHOp7rV&=og@9+%5!i>x?w8afJD9a(BYA$W$mBH4>U_~c-Y-dKcvPzmPw(t&Y!g$Ap$88(HIb`g{??4@kAXNZ2;csj8_HtD^ad=p}J`0y~I*I>-L-OS(J>c1Yxg97H!TH#$ph<dEr?BE22_o#@F)u@^33sL=*Dr2KH`=I%Z0J=g?iiJ_Q(%V@BI@P&Gcm26o+PeZ$Db5CdRVg-fNKwUiXf!JPt7;hz{3Y^gGYga>T*5YzWHR;8gtOc~yKy$Lr8n@5Nt`d%{Rylw#T&nSx8~V7F`-HJSrAo+-b4g>!}OkQ*-^NV8a98ivT)C0O8z+dT3-C*o8sQ1-&)z1EjMsDRL2JADvs;&#KEY$pFJkaymbm|T~7qqIFVIf(yw*ee!O6dksWp=O+Fblv<)PT9;LvYCu-o|1gt4z9?f;ZULqC~86(EsR?GwUd)NqYdj+bV8;;mM=S93O?9Q3Gd$@&37(v?#qEe90|NNpaj1Ae?zxu9zuhH|8;6kM6DI+HYWXorxgUiPu=jt06)YT*qzIxs8gXEW>yaN9W9S*rrGa{nB3P>5a<nsW`_sv~K&}S38UX0g0ef%lWD*oY8%8?Qv(Lb*3QsZ3!?A?A#PqXsdx}r7xwxvcVz%v6U7O3K3+aYY!JN24`=jG&n{NzRByE%OH0`gn$ON~aWrglGoOHu^KjpF_n7?fla;n%4}@;8!Z9Ixv&)cxWc)+>Ba?*z+tar6CHP~DS-D=Gheezmh5wzBfI@B@2;4}BDkg}1>qjcRKjm%H(N5_QLVTYnf3NJYvl>FI*Kp~BVmI0?D5Q!s12H)O%hH|uu!vEyWzI7XZV9ys^>|Jhd8F9ou7iYH>|p^JoTf7nZKeuRIjYL$-AoZqCkj0Q1dRg*3iz1_L=E<LKJ4cSCHb{oMud}2aQaEW}f21?~u8WxB3J!QiGmj5tz#6owyJP^&(eS*`-PM;x$lWEQ6**B?LrkdLybpRb3Cu(L=+NC6YG4s%Q5j0eso^@z#>k+rLPmSCu=nA{?r2uPHLT)HVhqyS7_9cJ_h$Pa)NDmljFzkiQzm?+WRelcFaGXvBi2Tmd2*xg5;4Kde(rU2f3w%5nCV4f@fxHfk;1NT>N?R$rR(f%0mK0FNm25T!9V1HM5;0tPAR}i76<)%s0&KQo0jMoF_RMmo-9((r;u3;cH-!p4r+2Qa)fGOIPpsrQtO#+DtsovU8S#w!PKGqz3C?ZGPhgn#&N)OOxnbbYd-x+SaB^(bH?E3ZE6kEB1~@L%1Xef3=v3|Nui1urGhWlV^|zK!FdsA1EiUESi$_Ms^<EArj-iX|!9koQ4KBy;aAgl<?*{_h$Wet@s#EVhR+Oa;SeW%%rJ?W_dCX$BW5yJWyB$wcUHKcD4lRzb)ZgDGKVmdLu1*zRDa3-^mYq?snfOmqRUUfhBu#RTX?eYm_;U{4Xgk()V4u!GWc-A%je)C2*`rtYRL2(V>qLDHB9z~Y=c}t)PrgGF<B+B$%WJ1?Fo=sbB@VW=Rj_k?r8mpWX<#$IQd*i<(2}4kwMlqDGN9LITe01Yo7Z5{;~D@3OIw1<X*d8lQqCHC$S52-9@S|xL)0%HPtA8{bYpXC<Ryen>l=?&eyI=Qudje-ISat!lRn1TURrqWKw@vY#!wq95L_hVA4CoU@hPl@#A4(WvtFtpY)~I?P;NFUhbPe(MmwxWXEW<e&NJHs3@x*-kU8&cc&?(RxH-VPepI0cPTEfdJ_O3{2-(_Js*|`Zu!BX)3n_g$-B!7i!w{pQWB{S}vpkG8xT^dtrgy}a@=wo#pZ{09X>iqH7Z=WRsmXxAWF01d(^H#m?@kjvQ8lbS3()pZRAaNT%W}L<z%?V-1&3qY+fRrA6albIKKfPyu&Fo_dnBKUk{AHDie!=ifWs;1|1cO%ce;mzFH*?~DFUeVV+Ad2!lL8Jgu?6=AeaT34EO`JG7#vXs{j+1ZU8WNONCBR;%ugI@3)J|#O6>0FkZNn@(~IV6NhaJs;!-CkrFKuD-g{9Dk!s+Q^{d5Y1#vuZ{<+rm4d=MLYzTT(rwr5h{W^OsN;s&cBpcIJKW){HFIBu5^$9sDCA5bInhW^3f^v#_+oJ22JW4aO?!V0qCu7ljllzT!Gec#6cw5vsbn%Yi#W_S*)J5YwBtnKJO4TyTfYh`wr3?m0ESL(`qhEjWe40%oBq(%IU8!r`QzzU{2rx_1(7~m2o<8G#2)f>4a>@6x(~zGBl~`obDtak$T0*yGb7X+`CRXv7G9h{;j!sRY*7cF88`2n#_Qn7XN(b~M<L`ig)dyfa6@czUZI{sU*d$G@BUE=@%b_8bLTSB30FX=d~4)t6DNW@>seUDR1Y{-NJuk21RAsr>U4q2bQuTevAgvX215sDC$Sk2NaXBZkq==5%w!N^4-G`(zrR$1PEmC$Se%R0?IEb1FJ@#Q)w%TL98!g0Y!(G&yESW(z{T?G`l!&xp!JLNGAe=;pLJRM^>pwUhMha3gIdrMu&g*8FCuIx-J;!wSh_V##u?#6aH!iZICy+DhRSk3B|1CQXi#gI=F?47X}f%%^}0ioUN^Lvm~4rK?sKU`e_G_4wWgtyZ|i;!XR+*L3_fVWbH|4ixUMvY-O%=xwoBBYs{<&zont!gvjemeZQNlJJ|Dz)a&%H@05sOC_CJvZBc4VR5N5YR;tG{Q3Uw{2$s{X^nBc84No$|1Cy&5i%PM7Ah)!vd$8Q%cTNDF!g@czwVE~k@g58wYs3huwa<BEnGyTebA>m&M40W0Ppgw<vDwFD=zg$1ZFS=f_`7NO@dZoEeB>W#V>q;J0NX^tUP;3&`^$Zbq)&2~ts(pZF>}1t-;c2>vn$?yBf)BrtDvvSN)cAT|JO_Luk2VJeakb|rV{k$+k%4+fbrOWY0L$Jt+Gweqj>?2KebjeRAO;Y9FRab?E|$o!3iw_-=#F59?=4QQ+4~PBN5SkqY4Y}ZHfX56a}+MO>KJnZ&v1%kcAHy(dCdxbd~6%6iqGPt#Uqo&uz3c67P*)9=OB(E-b=mwPs8Y6hG%^<-E!?&^&Wfg^R{wTPLbTU43m7gjO_l?YtYS0xP7Q+8t4P=3K}DW?F6{jA`CEedi#zNr?haA`HKbImg4rG=#~d>H|_TgISeI#G#l{LVD$tqobqdiSOyGe+t0$}8Q<U-#&zWx?;Cyq-gi<<Y6lRKGukiR1}rlx%v77k#AfLkceu-eIwG;x3iw}>gc`{4AJh=}GUZlKrimsKgt-uJ)M7RmPw1ZJ*v(#<X2w9cvmR`xoB*y3H-86#Qipt)n5jEh19`t9UZA~^A-Wz4AlrglL*)tH*{{Mdu84ry?KK0NI2{H!_>Z@_!|{HflIaGe81$DZthX+T2y2RMRvxxY8-B8eb^%OKYlUlMT&GjgT$4`)dy0ri%LHd9=SPfqB-2umx#bMew&fA_rrM<uVg4kwOaDI0n(GxKhs5A~Az^_XO5!_Ji&+JCfx=XsM_(sRmt-1N5W~H}D{8Y&dVPp$?LxS&4Yx$}9y4a|$|G!sY0AQz4{4k+`kK4NJT)?Ite4a?-ih)isb3-9h0gDB(g9j0@SSLswiMkeD>kl?<--Z(kmQ3oQtlWHp(g?WhkA$ry?JClDzZQQA5qbv!&4{IQJ)*L%0<ytE~(CdrQwQ*Kf|QD>9WZ?qea0CRqqTns>v{Q(8yd!&w(t|bodh=-$(KocyynxI4p`aa38|kpl7ED0~UQdQ`Ic8&yIYebioZ&Cri%il<|?-_3A-T7@*^9_U&+uK~+G-g9o&OowyYO7=VLwQRC)z)<T9wKZIIUQrDz9jB_)ol4S(1a`X>_ZyR?GuRm@A#TRl?H~jv#^$69ak_6T^GvLvG<g!Esq}d;?yl^fbB(RC2e>fufWuPug>=T4DVZ+b<$-I*Fg<%?V(aF>myh14Z-PF5;rd4jd&9MPPm{%{dDZFr`OMT<VqyvL*jBu*%3~nfaDm#^!DRs1cafeFO8{zWhk>gdfn$HN~1IA^Mkn`6~;H--wz`+6A@7D(zPzAAFQcu1J`Im=~7<q6=8VX}VG^g!dqa1fCv7ij%8%n3kOY?H6$yeofR&siY5_{FL{a6v90hqqzwZnKmPE_rlCsPxJ8SH+Kt1`V{wMfgUoK#KdVWni;6yWZ`Dy$FP_RwZ-rj!fFi<@zf$C}qekBwfRN|Gx`9F`}7WMh7d8UFW%;8v2renyFSz76DPIIuR>-3k9{Ph~9QY9(b(lf&{hrnzOWe#x%?UUSWvBxs1TCko~}<3>ubmGGHy52|}fA$o~@HW6G2sQQmg2D-K~x5Gt)l?N1z0{#<Qe(DTQKA=U3B@yl5b0a)qquiZ=cMkKruCUyj7s>wa5zZ$q_o7n)W**e-!n~3?5kgf@#8oj#Y$RmAC?r1U10>j@9+C03PAAes+A`x3a-Vg`j0$#8LqRYtF4YlqFBo51v<f$!BD{yHKHpmXU)rx82nopzLb&-K2=^#YW|hNf8<sImXi&W4rDRLr2X9(a#KO>dh(UEW1=&95h^k+sb&gvtL`yf~&Soj0J%6|c)A9HD%)9Fz{mbbceT@-ImKRSGkU?YA6g4e93c=T3SiWMIrsON%37G=o^&bC5Ctw5IsQari#-SGs`Jtq}=(`wYV2JsZ0lsLAYuYO6xq-3Z83DkMdjdAS{LIS?MrD>NH&JLR(5q8lI)dyoTcLz6?D>ff36CWXGClYcI1q~!@g-$BnjX2@oi>RZN3Mi*%qIUOz-?^l!0+Vg9z7}Y_}CuyWl}_-c8^X#`$hJA$0C)2J>pRJr&=br9lL>3SoOb5s=4|dv7;J^A5zM@xi{C!0|7;u2{}G(zp6`GbZOTE95fCnt*us<t|c=mto1Gfjg{9>_Irado)*U__Nh_GSS<)OqYLUrQ=IyM0-s~Dx1~uu;+-WPXP3}A4H*K<N1syDk9#LH>ZF2P_7KcuC+G{07`700m$ud%B)w8$7Itl|ifoYBZ2AEJ3qdUYkA7Y<6HJ)IEm8UL_(tSrmry%pAlfYolRWQ|D?BDQv9OHO?{d@0@0q2za7}CyC~*aorGB8jtL34YIU|^ir)`!eo*M`T|1`vgQ85b<1*ixMpqUBGb*sNnaBVe8&n3%!guhHAiqvXL2-RTfkPfjUogChGJW_o(Y~MSKMBvj*>+3h@T{`yp>0zt3rKe{MMm_a?i-ya<1Uhvdtm<!Xi@A?TH?#xge$x-qIQt#7)xpQMJ664+K-MJOhtT*LroiJI_;(ZmZ!|y{cV>Mzy#vNSCN!(;|Cc+8pk$e<FbSfBNka0zxJabpQ+Ui@EovK9OVBwdLJgUu$0U6qFX`!a#sX4;%jf!NVIcg5Jz+&ZsADm-vZ)BUoRpP72w(`i&QDP!tmVBWu_W+mWd(melR{@cDLs2;<C^M6)`k}Ed$I~OQ~)TWzVRYSp<O9#U7_yWj!XkiwcgTa`Uvo1Cl;HrYS2q~Bha|HkHIx!Maz6HK^kM&2bbHYy#C3^8BhjGx!~CeyocyD<F(2Qj3JDKrhgkOVZj^rFg^IZ*uynK*jN|Iz@`TW!cb*I>x|Sp`1yMWx(@+Hd|5Nr?3qsWQ7i8Uh?2%;H#6DjQAwNpC*q^uq8tUh0|YqA3YtvuZ0goJ)|5fh{RaUtDZ>p8!dI9kqc<SBsQ_LdCTap|hP-ELfH^9O&4vzX)y*3Io!gX!D33hjgfV2|v=EB!>7QQbLZ+VD{k&<67wR`^ZGZ9@s(y-vs1cA6BSUsrjladYNFbAS#Wtce)mgiYD^;NJ?^A2lM3F~Am$meeR>kmnD<d1iZ!adeh$JqFh9j&$Kl+D8N1}av6{Wn#1f&~8X)jOqk_*Z%%?q9z`owy?UYaqp5&7VqMfx!F4KT1Na*+;{3Ol65BlF>eM4dW00SruTnsO-p_R}yh!OlN?kZs9v;s293<6|0K`fYp@&Py10EnP8;f5{gys}(k=h$-rJG546`n>#i&v&84;kR;HQrBx&;rFoPBfuVnKE8P?nDez<<7w|D#lfoNtJN1@?G)pg_!S)$%GJZiICm-%>4o)@2LCO>_i3NaaFR<xGE~T~-y!+sf7pFk+!u+O2=sk8DqHrT*w?h4pyjVk6vZ@Z7eJW_-c;k4WGx!T$B#W|N8u?36e`;y`+BGXCvBUd=&C}~|?R2$sqB;9=cLwiATTR&ff>eYd1i{Lr5n&A55(y%B>SR=z2Zpux1P<p{S3qret<>}0&T30~WwIM$6AqE3NBSHJ#=%r1E@0BC#Wot4tzfRi54So_zUuKZ_{ua1IrTUle|Hj<?^`w#t;yQw>ALxtf?e*ti3BFFP^>;jUy?Bl?~J-4j=H$M`>Z;{u?)6T8ONzno$kcNXGdC78E?MxkXuyLFM!AL@P8}GeCQ-#x-!2`l~}wZa7ZSkvYZKmd<(a{H$<}25+On`Cvh!zo0^M6F*WJ%7o539)h7L4U_EavG6@o4g?4+CUb0slxrISVieE=T+NCD08K6r{u0fu(@Td!}hEA2U8H1EOn%27S7dY_XF9&K+XkswaYXbv>DcqL*&^7i6{-NYz%dcwyB)1@=woTicVx7klhxR#THt(FeO~O$TQbL0uc}^72FD+6Ej7K1U-dU#!b$ZR_yKEfo;#z?Z1c|TY<5Sj5^_1m#zF5%17tVOzHDh$7r1CeZEQVCSZHZDe3n<%zL+%dqh+fqCanF~y_l|^jx$M9;?-rT{WNBapv6ytLOK;r*Zp>N}as;00hevf#U_d@>nyMt^Ll6Tvp4h`FTj=}U4Q3|5Ni#Q-_&_f5gx3B^gyPD#{Hn)~Q@2OCo~CoNCbzZ!vf+BFf`SlE&0y;EYSj}Q2`1<j%eD-8X^N64mWNK;eQ+cl{%o6scKI^Q9FLO|m;YB@j3;3vAaI}bIWL~jUf4o!x2cjGiRDCoF8rLjH{c*68Yg&&BP;p1R-iyS82!hvNw*qd%}L-HVQ^=6VuUF|Hkg2bdp!9_$0qD>@f#HX;dsw?D_Fmb8j$Op+t;v`tNNCit0}J~Gzt1X*ZY6FV_l+L&#NIygm6Bmx~aEu4_KMjTxrtgOytI<p2d)d@;#1%@=H?g3jjWVq#lVyN3a~Wb8VAG1=VMHWbHJCr=vTY=%%-y8E!oBdzh6HRYA(8)84VU;18IQqi>eG{1CpKue0tBITE6p{Osy~xw5N(6M0Gt9+nWf7Svuh;M6D$kD$qB$ng6}nR9`)B;aruJ5||_CHQ{2GtlH^^*HV-S2je1FbG+E#|;?L0DsiKtR1HmnO2YqIX!yN`$O39J6cldb!?CHaABn&QepB!_k42-ntAWaE;6+cWw`=+e{MR_2#A|Lwg{()$^_NtLN3zJ{I|rW9^Wkpw<IZf6A8O!kHx*gS~Xx91#X?884O@?LSAs|p!yiB5@#lftkK*!=$ZkCOOqs3hn#Z58k3OLi9@`cWd|r$b+rP-lp|{1=kVibv1=VoCy-P!XH;p}m;ow0YT8rIBgKHR*J!xLuAhn-mXc;hDr6=gY=pE2%jaBScZ+cZyFDWhM7^z{=&;p?fVVPtPvj36&62e(ur0+h|3?L0RJN~5ExQIIGq2#8U&1lLy%Ow3uosX*z38aYZt*{C({v^?xF-<`8Q;)~nZ)rSwP{;GOs-K|1k=Pquw&SdfFiB{b)^Nw<5y-6nJh!uo}rsgs=R!1^jXuZJ`fE%|4#e;KZaY8XMzAI5EhjwY67)WgiT+wu{q)T4x4I&R4wRbbvhiEO?nx0M$PR&&@abj$yd$`L~pCFxT=I<HWmXSNliR1LOq_#t8*&X<v3R4WUG{rYHnG>TrEW6o<T#XcF0*XxKme4#%V5}%QT{<Yj^k>Lx=ieRa2XXVv5{<@3Go*g8-&q(E}S>tMB;rN86@0y5hUR<>?lWe<s3AE$$<#<PP@gQ7>Xiv6JR#>U@Y0(m8+F$2-ujI`^xA3JY>!sPQNb1#?7&<w$F}9Mc~kK$n5T;H_#OVB)RCCA_W2>4@u~WDKEI9reW}wee<Vg9ltYBXE6dn9=KlBg7H97X{aaqj0;SC7A4*L;084AUxDIikMXL;T;fgXN;6<c{;#?h3}Pvu5x8JM#V&M2HM$iLD}l;H)2V-R-i-qB<SVmp=H-);Prv>2S_uCCURB&E0|%vT=kN+C@|xT7KL@EsJ5k@N@v9KsVoF9Bl=&<+lzjL4RbFxhzu98KQxk_r#8ok#c>J>UXxhTnPS0w0l|qYSUTN_iUT?Tts-$AabmLY_m<EifEVqS$QC840S)ka9CMrDW`G9KWG1Ls739UZ7CiX%(mSL9#KOOjbhcHh26f)gh|<gMF(j}XefL3Ol}E9k@Wp=|J)(==_W))lpJ(((*UZYLg1pZ%81;tuLIkDO%~Z}K6+QV|A@psk(4?IrzTD%t_K;#Gv|{KU`xt~wZ`L{v=GC6@iEa;$SOV+NUMddk_{umXUS%9hX<3jCZR3JiOOs5Ei>A;lAWt^s8%ys^X?qkHaxC(5M(~ln;D+|fuIpFL0KRb9lffax#G^UikA};p7}|RlS(>(*C<Xb^79cp{AToEAr-yr$h`9%ftW8U&Wx7nVVY`m6e5U<cexz*{wlxOCz{<VAk^F?zNfiy}X*VmCZ|$CGXz-WU_RIUqpY#K_ndP;2;^BC@W8=b+(AKjf-ZQ&AT?qqD$eDY?-`Ye-n1|byQCEP5g`v<#TzkH&i)%ODn3d1YYyAAX=<o|5tV~u&qA{;cYXs9=xw<S|%Yn(UG#w_;0qQ$>pgLWivH(^|E8RlhEOtuhX4S~b$4W|5Os~K|gl)3VP;Lt8lqAs1a_YgL$9j`7*C^?OJS)R^Lx0x^DK%*qDmtoVIn<^;ipfsijrn$#W?7R)*iBLsy;BeC#USxPr&*K6WaVIBXx!N6#Mt%<9f?{=Y{2v!(S+Ktn)t-?`_(IaVUzwSF|_X#p~Dy@g+Um^OP2X?<zMZ{b$6B0HL+6>U*pYDnB2tq{B5kTsF_B^Ww-zwZj-f2=)xf6S6J7STGShIFgGpC@)TpZhSw|aP44-K2Rfu`l@v^0IQwUC9MQx6uE+fZkiMVg)69tI#!@lsh01P(G9m9hg#9Bj$*4mF14*WT02N`yBMh)-mh9MLSA}k5>8gJB!5e3CULG^#IsCg;7=fZrltpqd6H-?|ve&@aykR`J);9>lq8R^V?H=|FqYx<!r7R1G4j{0q#6?x)U$j;BNGK(n3LycMd;*%d<1WTbHp-o5a%BHY>!OhpR}BNsFbu;5O#HV>aqYt3raoezbf>~`1R=z}2XfN`g?hyj9iVY%n?Z^3Y<u$20(<ot8Std|h~W|^+H=Py2dmJQcyly=jh;|qG;*gwxXwGKiSC}LZQ)p&LkfOCwc1@?-<O-*bF92Xl9AUxPzel`=oWi_g}HkLpes&ADlzLvS9>0ckv&QPjxK=_&%17IVEd?BNmpznri`T)!QuwD?R0Gl7W}mjm+?#dZ<I^pndy2m{a}xn+q+TeTzQ;1aXr5}9=dw(G<hsjcAjlMtSYIf9jl4I;A)eslIDZtXF|jax41gbtFyYBwA#>^l3u!U$5!oiUn5b`fx{-i;vx_P<6UasC=lkdmYEY9+9iE<Aj-mppT?IfZ;#$#VdP|w6GCyxO7xo%$mdB!M6Oj|C2QD9n_Y5(;bBwx_%S08KWdGe*)*uvdxMKvvUln3IY8i+!8!FHYDKc8z{al?c0F57Vhs7E_eqk9G;?!kD~zt6a!2>-?hWT)>^tX7QILzwl4|C(r~*>Xwc2EqBAlbi08-JFZ+M?~L<}8tqvqU)b@{KLmpsk>`@z+50(xC+Tf)LHL7<N3q8JIHee46_f#|^?&z7|3m^*9ih8Wu;>wB@+kqzw~8pZcXhHm|{a}vDn?|&1}?z{MJQ}kJpK?vMrU)upJW}HvnFiUOIn&qnQR#cR{N&-gO6l35yF>W<GN||ue{5_>LYKe}UFt>dWM63E0ud_!dH#exV4>*>d2DNF{V_UNEHI7Gxj&csIhesDF7LW-43au1(nhVSjZ*|)7=q9YfW0krQ*L4(%52OQS2U6uo<B~QP=xoS1&rM%Baeu>|6650~cieSYw#>%7-a5afaX_9LCXN=a6`tjmNEGSRX1RZW1{ZG)<ET%-F<~6(x{c*R{rB=o*;i5{3>jkGz-z%l<q1g@yR0|ZrQRH2Fb41Jb7(5?`1Plrjgct?m%AKpV1pPey4_V`?R0x-8UV;6Z)+1rdEe&rP=+kh@|_uO%oyvJUaZDUIpT_2(e^yBGeIJ5rSM4$vjz&x5~Cs0CTFQE?UrPD24bD_=1h0c?|(B*8%(*L8WQsNVt`hfE)qY>KA&$WxDzIzKz$JKs~1-BoR6+8+mU991*=Is_G|@$){-M#cGCbb?K%V(2}nIJD|%P0a)JeEH0g1#wu&MBcif`i#ds>w{XF25@pM_puK-~kUC_}tisglL#T}IQ?NpnN-`kRxiYd2)JGtdFzLZrQBD&VJGSd@;#gE#xcD~wGSI2}?asHtqAkwd%Fy~IybNV~@9^`*Z^MUH)eP(UqF^F|$ep!8doPibc`O-@dgiWIv65lfV!;d?l-{ju3Q}cUJSzZL$x*-&4a-?PE6>22p_-n>};l1a=G*=xbP@-`$$eYGVw6?aJgM};NY|%7AZS4UZ2;wF*<<V9jL8>l_zbCEWAW}&Kp8PM12ctd|{JhEDkP1E<sgcXeEs_4fDYbQiEyn}|W6V~-<2ER(TG99VEH#@1*9r<!<^6)3Wb&jtoe~vU?Ln7IweH(P-6W@_3^AF?#%2Wud{NTmKlXY#Ey)cq0xQ;YfO#)QWZ02F*GTmF#XYW@zG_>Rx`;97GZj(eb+ifHC{=aLR=(%m&b~nGws4FY)rl0AUzK>~`RthYsqhH5PXiUZM%fp7Bn$FTsR7L55XD{A+Xl6p7VKjz)gA1AAv|k_1Eh`-E&M>VlNXR(Hj&ZjOQi0>vW|Nm3Pdx&6f8{lIM9ZWD5e6DQI%=K19g{E3MO4%JqlAInAhNv`@NTbAwz`i_jDPi`Yqp5Ma|xp+>%>m!b{D&!m+wtc_Y)wlf#nIvhgfvSYus^iI<onUZtTh$6QgBrsN*j*O&IEJh1g1q1#A4rTiRHkRPQ?qUH7I769N@?88EuplU-=?N!!aNw8lcw~4{so;FYm;W#>ISZAZ)iy|$S{e0z9H=h(L*K|PU$~trQ9=DECQY!L@ky%0g-UvBONwjyu^~#3cBkvLbaipDV6vY+zp4E9&2NNjB)5H9K{s{8*l|hy;@)AfZBxlC@o-^2=^GkB#2HIkvGa3qs1yIVIODZecXubb>*{9w~4;0$~FHc|~UVE1S8H>+eDRKN4O!P&zFg}gq=2?c#GCm%n6_mqPWC$8$LZVo4wxJ~%JixUy{OFfeeDhK(_<=2}#qFT^h^5)m6zd1dw)zI5fsrQuD7g}8O92=c`aFrn$=KCo>%tMYAD-3SF==Axmj0m$4+_AaY2Zhjh4qQCG*$a4Z0oN<QWEtr>XTwk(*LWz1ymE(Ma;29y@a&RghJK?0PmA0xXJt@I+9V>P_8mTqo=ASP~r`fSV^RRsfD#PNnj?Zk{F=w8+&%3hA?9JaDFdI8}AlzUVCdqvmptw7q$<IOWglpPX>jd9nqk0;?}2ICBX!aoh-pnu)!Z#GOikgL<I49kQJ|$b*Ny0p95o0_w?R-y=2hWKxJu)64ETTRl-nntYD=D*OOkB1D>ED%M2uk_C;oyn&P1eDL<|N5r*9c7|tzNP37m4fo_)VT>4*rQd)3Z(af6#AF7~_E_B7jnXk#YV)vmAi1dtJebdw_zPt538T!EeAOxb6I%@<T-++7V+KveDp;%n>NH;m0T_O33rC5@PDl@{T_|ym>1uBJc=3ddk2;}H3HOW~<%V%;}zQ7Z=2UbaC8((ZgKy{Fm+4m)E25Q@f;%AFU9IXpAf^-7@gL&iO5Y7y&5!e*1THW*N>A=Yt9FfBnlG2qjPEo%do2Z*mw@+a^%cZg80r_EBgHXF+Er41dT2Dt%P+md1_J$9nHx-MqA#T5W<$n;>?*&W>7_;Z60)_sff5-UUwCzF3sk6>sm4YhN$a(_yQ3PQfg+_#Y3;Yuo>r84&^GMkyvM05#zjcqBA68%%iETMfRztswuP-0X>H~Ui*ikVN?}0XT7nnTN@dlN_0?7a-J(E~VJlI7?L8_J$`+d{xZ~jF_Fj2;iwmoo*TPuj0zG0`y!ib})^a~WX?MG!HA_<vv-Lf(Il^$T4WXQN{D%jpqvZ3#oZbhMvwt{v8`HaAyXM;n;YsCTPMgA<h#;A*|t9}7dMVaR>YQ^=aKK2F;$$B+V^y;ySix2eTUi4WBAc-*q)dW<MCt~Qgq<Q0-x8j2SAB~DnR#+-B$fFmzNwdefsgFjQ#nE4K-S`P@Omxp&rE^^+!Z&_H*7>PpSx8y8FN33ulUtN72zs3Y1_n+;F7S2vPg+9u*wn{Iz0YgJz2(uPAY5f)jkKnq{nwYeAjYmKw=r6ID}ba#yjc93>Vdgb8FZO4Nz|;1CBP@P-@{Epjf_ZDvQnjD&nVhVsTgg<mm0s*dRqnK6vNg{`9gKY!KW#Vz!U2rsv??+96YUvWjV)e5tz$f@U_d9H;iGa<X1erl!iU+@d=Zuw*$Q>#WI{6!l>1ZQEDaHA^`-VkVyS%zjZ4?G{=3S&R-4y$M<IGR5=vf`~S+QU>@L4K}8^g^mW^}0BhdovB2|M$J{6c@l7627=Jv6oi^^FVmOEji74wbD2Z?Ffmv0eLM@&qfY20{g)H-DM0d8wS<g~eEpj7V%v%C>D^KqJSZa~7Ik^RL1A6rJ7-vL-u~T9ArVK{T2W4O^Hl<Up{tJ_KJ24&_uv}A;9(bEUi4u`uZT2rxUQ_s}aMK1%EysxApxczRR8xG9z;Db_*~dE)Sx5$#NZl^U9y>uSb8Agzhr*%w9yA+GTS|R~jzQ!Y7Q=L2CU`r8CH5*9UG&LjSU%c%fTc3j*diJ{Po5M3{60FhqiTE3u&*)AuQd>JRxgh*ibr1tDast`X=6l9%k~oop5^FgGR|y{trRAJ*%U7XQh=Fd_kHn1faP1_a(V+Y0y{Flp$u||9LG}zGT=gs7>HtBwq7P+*B2hfK;^<NLwxMUmiU%!KqNmXUdCVgfQ6Uw6CD@_G}+^2+B<WaW)p;Nn4y9LqMnQ_fuUp7B%BEoVrc3CqDB)qAf3wy?}KiFwCS3RicQsI-z6BF;;0AX)b<w_Inlm4bQUekl3a(UkspzHBQ?I!79~PpkH_tOZBLfWvsN8_P<0Z~2n%O8_A{#%4})DC624e&2fLqaT8=H#LaS6MyRu;86TWJ=3#<{eMC|=V$Vy4#24jJ<8oP}2iv}o!n)E?;MOzd`+(&`=3j19B7sn_NWXDFYhF>^wtB_H(8ACYAQXd0=A&az4N@oe3?PjjB9X6Yq*LDQ8%EsZsVa_<QTW*gEq0aPk+<FsT97&`70c7X?SnT0lUcFcHLBSIgV{bb{Ci(L+#Wz^_<0=B)a}Wn&DPoSaHnfiNYJqxFss;ZIJ@1VL!*2Ldq4t)ce?ZG_wN*kSd1D%!AhiY)pteJ6*HTHgD#v&%(bll$SuYe2uFBlu*DVzNsX0FYpBmt1Kl!AE!ik4>;-y+d9~>b$Z_ZX!o-x&enc#d8+z`HPVu#h|`tI^=*XLa>U@N6`-lM{Rah+*xUS6j2P(^2x{m+-biy#!lBjHkF_7e$}dvicxi$AX($EV~Q9yd}tci@xF+sKUUBgz5Sz0G9I83kHve5TWAO|M}t4{5gATKH$whc&UGe7FiO#|>4T2YvwVykp!V6)ic8Q(LpDRmN5mH2g<b6!#}fZ*xxKeni&7K4oYdBRoLqsyco^m4e~l=9x>jOvpAlb@Mdu_ZgDgmWCHD)Kq2rv~N=GsEEg^AZll-n?yU4Pj$OiCa7IhGJk@LGRC3t-}Yd6Qp3f_{>u<a9Pj`f#wRqzCxuTSo%&V`U&wvW83HiC?+*lA@9AwG(Jj8oF=_yq0VcKkvYsQX-0j$<zq{BrLJ0i}@eeOXvD+OtY+;xu4vvEvc9^WSE>#CS#%ntLU{amG4F<Lv3$2xSS_D5Ey#-X9F7$4<7z0vg!MV&ahwI50y7Z&@9~+*!AA`C&cg=$Fy4VHp@SV_d+#oIRJ+xAVYDB~S0Rm%aBM?wK*Uq#%Xa|ol7zW1KVvXl(#m&aDo{fd>77BG)ne)v+kmE^mc1z%AZSf8^g7Srrg%i?b@cdBVp}g>F4Ltc`Q$ZnK8X|l?bUYz7t3VKy$$QG1X=L8mAa>&~vY0?5BHj5Q0+K@*Z=Z+>Uy9{f1~yHw!2GtWCIl@4N(}KUIuNNiIYn>;0000000Ok90_0f>l5|FY&uD!^^i#a3AnON#x|y{|1ac`UDJir6CY#WPHgp02QULJ20<8ke0t`Y)Y#80cW1Y*_ME7Xy$w)LY(vGz@3%qi}d$u}ASgUqJwPl>W@Sb0Iw}@GOk1|xctEpn3)r&(aWXdG!nZCZ1Ycq!I+U2oR_Q*b*MPw6?=d+9(VoX@f?&-)yCsDQW+Qkt?uXm^4xef{0fgO^DN})N4AOTf&EbLg<u{1O^G?YHXsRbxkm-%+8qyCz8Ivh_XGH(au@jnR>7KUTM0);4&AOVq~2_zhJB;Y}!RAz#M(>5hcMy8>IhLB0GokwqC6LL=mdcfqy$*|UXp!R{`z$ieH`+!vDxerPEKq%7?%24Pt`Ph6Y3m2lOqoYCeVP%A5)Bq9~5Fs9vM+R9Bf&&Fn#=-{XyIdGx*kA=Hh-@|rdn2{L1;%p3C@|U3h(a<E2M$X$<wne>;a$sLARrr<4w>eSsNRB)4;z_{kj7C5rX-sMA)MEH=!<^Z?&_zPzlhgR-P?M;me_p#^V|_zJM6z+Z2HHi>9_0OT6Z}gZu+x(OT|pQRCn*D&G>ito$d|uaoO|QHvh)Y=g!!67v^H8>hilfc7D_T)`^<f?NIr-^;%ubbjRz@bN64zY;L~x)W%I6^AH_54_klZT}FIgOvJyu%S+eh)RyY$hm3gW-ml24*tR*3b=&@COMcIm?YOX^C;INCe*d#NW+!8EpI);5D|=!id*a<4`l%x_CZo6I-qbe1!iNeQFc%;s2u0WA)^`v~MdWI$Uh77_2*SfbkVF(oXfTCAV{H~XIazjZi>`Z3dlS*%qJd*`VS_>k#j-I401^H46s??odK5t{#X-V_2Gd4D(Z-yIDGx~k6p&pdlHiOlieO=500j;zEGjAzMY^yE77$Y3SuU2{_N#GWLIewy5tZH=Q$%190uhD6TuKqb;IUf6rTH*(N44e#L=chyA_oFd2aV97)^~d=@w(d^bMvLIATo5AtR!!{$MduoGnp@Xctoo?<@c7y>cg->SFX&vC&$*`%^B~|`H2k)q!@iLU2RrNVmo}$Y7wQh0&{HS#O?}HIy*m<$DU@AHb$hVFY+}<6D_wpy=&fht#?sCy|6Epda_KfH}Scuf5-3W0cku4XsM;W9ni6{1f12#oMdPPY&hEPiLBKa8N<s>LtcBQ+DoZi)lEcp^|u~qeJ1O>!?8*sgb@V{3~9MkDhltELU`O@+vH@*Yrk2uOxBpJt#8M@WPUd%N|p)rI#~vXa;%IEMhG_t<?(^K?(#gWZxb{U(2(8cXUD5tDo9z^N}ex>Twvf_HNDOA#GKdcr>S|6Z`~!(Jcmo+HFU30`l`t|o^hducF#eHOVRi(uf3kSM46O=&#h(BidL>QUOrT->0(LW1c%ihtrQ=sn6=CNEW*C{1xjb5c{<rfouj_oOybFQ<=yW)OTIns{cFplr;(W&g(=9vfx6UjaOhheqmU&xv9*0;uhx`@mEL{)QJ;1`?Ug%EddtsAYk3qK4mNxm>*MjB_qIYy)hm9PC><|%HlT<CN2~7U;;2H!_x)RYM_*}wDQEKKVK>hvF|$Ie@t?B+u?&&>i9mR9SP6Zs3K0xOlPJUk?{YiW2nbL_+c37tumK{%z@Sh|6G0Ri2Wd1<q?t_ESq5fAYm)#@2#F{nHfI{@*hNj3Z5%`zghKW}5$-NRfz~2BS-ix^tQGNnx{KMj9WhuSDOe9K*)9*`Y-TCQedGBDF{3fkL(<?>vqGjA%mxf0D^frLBiigfUY|}mY5P32ZS5w|eCXv%=|fI&yGt>%YY3s3w<ih@lgq+lNgf`~K~NhUjR^4Yh#*8ZL|ix5PTY3&dXosVA`Ov-1EL{Wy_F2YK!8YazTE^TR9kn?9<DuhZkRjH)X?yC-OO95)GyW3C^X;8P_Dj?js!-8MWlcTgUEvcERo8Ch?UX2QHJVac#tSv`iw8cQ4tj{rzxccFPMydn48Whp=t(;UtBH8xf&nG(~D35L{hiAw-Q>eCZ++p<q_*7(36ow*f6U_xY5c$++kb>MuG;BL=;(=@)T$Gl~n!0&AS`>bfHjGYLiRf7Dws+rp9?m3roGvl$=y@i&}PH0;6?KmI9>VBm&X??az^tY}Dgak<#zaA~|Jk!==mr$yHRIPp^%`?DX8(K&ZjV%4K`VG7)jDu5G;(8Bc|g10p^r6#h-*$1?L`$AA3RjY{d}YpN0Km70#2Ox0K0tF|<b=0aw9e^X1(<g0KpV&Kp1j7*(&Q5C0bjTE&gWkWrl7>=V#Nz_RPpOi=xDrX!+Rg$y-<yo>u3#3XCT2k6qwu*WWCs4T!CnnE^@*O+MHgmQavy7+(BCR${tdl=wD{fh7v%(=ElE1VQMVc&)*&qM%P3b26loEw460`KFmu{DR*XiF|k|vIHmQbGNlX-I4F}?L3-dvxkneT61U9PIpck#)v_BoW#_y;+ryE1aGXBK8Py}kcbe1^!*?(wiR{IR9pD?fF1OduUF8!B-vqz7dpy=XJRP<%VeIina0N!PFFzOM4OcQ2y40*Xb&#o~Zcv7o|%WU*X0xVW%5pj14#xKPkQ0i}Tm0*FK;3xo;<lnY4!1`H+(O90Y^6hK6U0tW;*hzMX&aS@R!AVeZSsCaN8MW9Fu8e9}$p;Sl}X@H33!Fm7!iwcVi1`MVFD3Jvg#()w5AVP{%IEY9Q%L5Aq`pdMN`L{bV>%!<#?Nvw9IGORUUA}PZbM8AEcfKy$^_KIk>o)6zYRsw^(z^$t$To6HDO$<Ll~DJS6cCh2r8a{kLx!bMzta6FbqNH0(!2dwuQ5LxCPLXR?M1WWpbiZqg)(tIKIa?ZcQ_#Th%YMN%0~k?2u~AwQnI0*ZTH}WT1_cj1Ee8CF_CD{&8P`y4i1?|36nVkdh_#K&U78k?(qaQRecl7TOKw}1$ih;z&=Li$*1h!)eei}v7!2X&hS9o(^9c1^5<oy|3e3@s#47m$lgsl<n4Lib5n145au;RPv$4{_SUw}Y`gdwrcxfIWX)WU>yYm`5}!xy-C?`h$*p7yty`G)E0gB>BZ0cqT;BiCdo-&#9xhEk>o0j1^(2qdTk7<4kE1#n*7`5c<7h4U>czZIu5bCMzV=WpB4dw=ASHnmzzIYFf>|FE96Z|aK<TpF&549=*!t0Ro%t<pKPx3;qC=~do2j$wqc5uDR?9g!d&#(%IO$>dk|%DhYf)|TeS1^Xt&b0A_nr?)L&_R6KI`_1`Fb4dp7B^Vhh*J)c768Wgs8Y7v)an^=a(2Quq^HBo_@Cp^McvP9+karV``@EE2}b1bO)o^N~SJm#8WlUx6@pEuF5qSb76#f(eCp$g)f?gzIxj^)4Og9DUH*|myb{6es$1v*yd)|%>7lRwmOG%+o#T*+O|nr>Fsn~$W=quUFB`}Y0?V!Z}@Gfz1Cmc@5@Yo-qJKScJs;keYv)T;~Etal}aXPvqPNVw^ZFeMjt+<_hXoMH}UCy$e^_*EWOrT*3(|xUG3BdEi43P`TGaO=hqAE(uK^aO&8gHa$qWEMI3yRb-A`LS%v4&Ay$D^Ku6-a2%>-(U_j#f)!V6FZYf=FD|)=VD{4Irmw>1QRVuYLD*y-tK~VtXKmZsTlgY#Zc{CnS13B$G^dZWX%TMI9KqU_~Oo*I;#GrwJ0SF)j03ZM*6*aqw_bv2%6=7s>h#<-esdZ3J2<s|-m_g4?D8$U|R%pQJ5_Rzc$qs;1<6+}C<G#O>#YUAzD8CbU6C7g<K1ha$9;yaLrFhYyyxoTweW1)OipU6=UO0+pV@4s=5&lcFs3!Eo)p`!AV`|GZWM_K2l3B$f;n=ItUVmjQo94Y|nl<Vzzw9b?pq6gvxKgr*PAvqZ8%%6@k(3dUcUNtZQKr+CU$fMGCHK@7U~d)Pxah?CoUh(7Wcp&kV0kO#Ymke0N(&7i;uEcw+uQ@9QG8xW$fomP+bar7nt7p_g?@0rneLSdsTZhfL6-6Ew|H_*(T3uc$mf>4MgrvWu_gg(LF(2_ySqBs4@n=wx}X~gV0^HR1|+Iw=s7{(O?MTom}ZsEP2~&V$CHhr`n3VK@Vex4i6o}`m$S`X%1{F~quB25!`H?hKfjqlaDMAik0~5*u;%8KWL=o4p~?iEgcc;f#|`qDQ7c>Et2^Wo0MC-Ho7b_+(K(2{Qbhm&CUhcf-^+g-H7`9Al-Ylf5Fe(e6<_(ya|0^)GNK+r3I_V69^dDJNX9}w;!ilDHnY8yT)3e}l=W$6C+*@ryhMdtOCqt^{^RamHCR(L_9+W<_bRlqiM$km<e8!hMQww5AeW13JutSXu!i$sf~2heL`&2TX<&i7*bM}^Dhpb_Lu8(QNrmbIjD}feMi&+qM$EN=^F4t5@hK8q<b#{4v99D_^?SI<y5*NW^U%WYxwk^LVji&iJDk*$Gfb}ypqMJ+$!soj=@L$(_}QP{{1b%kaNOd*m{x$l9_=*^mZ%AXHdFh0NeE2CsVlo8_j_1f3h{s#?^yXb*)bP#C*cKY-cksiG<#%0{Ago0Bz_N5W;!eUN3vlA$n)Pegy}JGd4bkYW}2hww~O$7zzVe#%=W5Xp6)RNNWy(9b#nW1T60&oI*n>}zBm*Y=BP0nbUvnj<gB4Pplm4YEFqWtD_T40H*jTWF`7UetUkMwFt65+OF3#wp(tpM>zk$+eQ}%EZfC_A%PhSL6uy!SEI_JcUHyrl_=|2lah8M_(Sfvun-?i!B*_-D5<aun$4gzo`D<8itHw8vpx{v}s8Q)cLYyhTu*I}vaHEvM9gW$n{cgsLC;n}b7W@B*qyUEL|D)d*k7meP8&Y7lJVz!ZFfc#_MR?i_My$HW1wdHPM_;s&xDE%(IMGO2oR|nyHVBm@B77{G%~CwBBly){gl~zvxO3?*|2t-ky0?%Q1`z<=S*FjoP5Y{7*Z+dCh!9&gcLL6S{vURe*%eJOwb_DaKa_7oBy!q;A-a@4N>#ytGwZ+qI*_8a*ZRUasNfQ~PNCBrh$k0(5iKr>BOfi<moh%`HxOsO2Kqv{wE&H*NknJ==}fQ#^GBn4@8<fXhX@~{_h+m+>wUaDwt(<a3H(GyC3t5VBu48|xty99M9AW)s;*8i)Ovf0AxlqP^6+l)dghTAI>)BGjfM#R-wN1)Rs+{-&sJ$66$ykl)(=cWo@}?(nX^Vxa*QSZ>3nb$b!P%j7!Yky$w^bl&hp-e=>#TSG)R>gmD4bqpJ7G>(H7e1#=w=~Hk?86QuF`{>qz6@<JyH-EgDVS=)u~Hpf-?)_(=>BV}0|QKXuG=h5wb^fvu30a76Hm+A3T2)_i&7@Ng}UaK!`Pw05UDz4>*EJDhea$T=KO>i!~Ljw5W}J%H}9WQT;kG96EC%+ZR7TmyZ{wfQK*E7jx6z}tw}P9ryc6ru0aacfPLCf)<fWerXCU#SHf;F#ZCACE4$&1F(2IyK8{raXZJ7GLo%JT}T^hj5RnjqWGlu?2uoJKO-&1Vggc?vI{04Q;>AWY7ZMLwn`cvBj1$P4_|<Km$~4ZHl!Z9{%m@ASjWhJw~SIq#!!YhmYChko{D(W)pmW0QFU7Q>Ym2+!>~)I_FB;hxI69NBAC=kbMLtiR|jwACf7;XOw9Yh~QEFdc&qp4#By>;HB40K&3!_PaHn|kqzJSwpDSEBBv`Q#(G@NP8wiFS|<flN0aP2-1)ZxZ@AEOQPWM3T9=`tv0DM@zF(6g>BjmEU<j{mBuT6&0D#<>f;F9Mn+n#_kzv~%Zi^H*wZ8*{4>jfGWk)W}OC9JcaD~o~l1xvXqgt>E&XOal5jD+gnS|*0?xh4FGDMCMr&A`g>tOz^Ak5@waz};Q4}6SlMcyUeaV-HorH{r)%>ZQ<72oJwFJpilR>+G)yVP$+^5g&4gOJ>yv7%ZlAC|6Zk>Lp<f9?ks7G&Imj*iu?EcvY`JQW29FkeGsP0kIp>6i<Mf=vfwugwVy0EL{#J)F9-#D4vbyR12J!7w5$6y2l2@rz7%F%^}&1Fcj+OOz#xJcZ-LZ7AK0RxL4uik))so*FkcYo;2Id>>r05PN<q-^5uwGhY(0+Oez4Ne}moyJ-*_GFT$`N(N2s8!m)`i=T);4N)a?z=LLMZHohYs{SgVv4SM4&N~xF`}v%P3(I3sw^R(~&u1M%7ZHrZT~i)&vRI-;z=+&}lPv^^!Cl9&t#CaHY^n(Sf>7jPvlWQer!n#0bJy%Nza5^@H_4NEAgUdqfXYwZaH%0qahImiuN{0(l}J8leZ@dsUdYpL+=Q=wW971X12pcbRJ{@Pa?@7OG#xkZ!jc#sH_eF_a+o>U=65EoWuaHVWi+cNENKYngXy;DBeK4!f%v7v4GnJ>(I_I#GG0kBV}NLKiRMa`A0$qQNyxw_+FaVA!aH@z+WALu3`w;jz~KNz51c-+@@bTc1%=R=AZ^Jw>Xmti!8S@%Idki@eJ%?u+frYP3ibuSMk}_;VVi$Lieb&B@*<rMvJl3u+(`zO94P9~aY463$t1+;TQlr((h1gvf$wWb&1le0E_Wd)`HK7V@p2jqgmZn2Q()L|suLJo-uSnHppU%H58wMkrZ0{6rUwko0UGrPLae*|S_M23r&WkgL-B`8DvhWCmcg`XI9suwOWj%%v-&*Y+Ng~G!A#>YJW*t}0Z+B=vI~&wO%6x0#@I?;BDl{j$H5C;2wd;Z(m}$<B=hYTCG9*l^XCMZ;bQv_ha@jVVamP*_K`)%wtrC*YQKwn^aiCyhDg6B^o#iHhyqUK-8r=x4Fs51ASAN>EAe^Z!}nj?6qwvEIjju2)SgbW>^|-&a*UT(`ci3I%LjD|Eb59*By)D@()uupF%8D8B>A!~zS}{u#ogGxGOf9RSq<|b_$emA-hVa-q2^L8ohubOujDy?y+n(NYixjBfI~YJI|67*f=EqsCFeyGiZifpE?r4b;2DNM0z9aMKcLRJyCT_KEXYA#6o6cB5J4!qRMly~mCIu}TY7b{U)>-9^~(ji)V0>dP>MxbQpKpPdfYxG5Y{jQ7OP;b!zpGGZg8iQP;=(CY=s9Jqkp!eyp&2Y4=H>}IImj`@8m_o7~LXp2ny7XR37s}ic`<5A11Gm>}?kE)i>=B6+bNGa3E)#qC_4yL{=_cxMP^&OJ<S+ZK`!n_4j3a5c7-$V}?7K9?|j-L!0Hd(YGKYsYr{tL3AVvjbV?0?<PJ15&4Lp4xl!<PW`3-bQ~IbRct&99^@ZV^TxpP1P1|F2sH8iNR~78a!hQhFtTelDtNF1?|HBBIx&$E$+$9PPSyDssW`TQrs&waBL(0JCCpnrjE#aFWpA}CRV<nv75sho8FqV2(rdYz+VE8(-q@HZWb%DNO<WIfa_J$8!2vF#&yz<lQdxM2m+rF{Gx$x)NM2-9<di65_i`_^SuzGmc}c4yBi|uK7P>Wl*-`9UP;-e{P1GhG-GRQwGtm(r<ta)EqJ~Q$L)OIhhf{c-{1^okcMxa|3ydr<trSv}yz=*PYLlO0Hl3h6&q#q`IzN9J<VWwG^BSSl*y#ZqsDhs-k=36^PItS)MbYueH+7Rr(-xSQN#&7Bsyo1wnYV#i*?*V>-~2NVMd%L|z(E#-(&A6+hby(Vg)ZgB;SO7q1da`u8)S@v7$k6?s(?hfKrWul0t4F5d*vRBN}k^8`??|oZQ;6X?;R*isrW@Xqe+Jl7D%bUDURyP*<rvnq}i#XRo*n%Q(`xgzA`lMsi(kxrac`77e_Qful8>;Xs4Og2GcVu>|38eO6N1{{AcDS6q4i~iP&u{8$8g5;{$wF(Fb8udC2%MWPE*jHM+d{9Uh~`8)h?En|&=c)o@fO;XZOxWIo(s4Adn4od}+>SKY;I3Ft}Kr;?dS^q)-WCAKc^)%q`W*dIVlU&c(@dv4x+)qH_0%6iMNi(df-kk|9V4}I*YR&RPqTZoWKu*@hwtJ!I6q9l$EbU0o0b)t_Y-YG341w4j1`~my)_nrc=S;I4vr>mo!!+WJSg@p3|+#~$T2NiPlBIrzG!lc`bTwC<BNw~Raw@w0`@11puBNwB2AIhasf;0{FT7ovC+a1m(u*=<!aXrYxVBBqQi{%)N`c}|B3L*7G{SEO!FvGo8evW~<f;}RwvY`o-Vnbt90!^{a5zhM(u%xl>JrY>kh0~SLe^<nOsO50&dm3F+vO8{$L!78NR&AC%qjO*Er?^K%-%O!W3m`B(syyfDi)-I;6_m!8D<F;O;YlsFTBj^s_J+a~<)3=oxMWd+i->vPfu`4w0*F@L1OP}EM4{^_WT(uafF@eA+W2PYij9mpN8hg2iCkt#7Bz7&d4dD#$@1rj)cj|WSdTOIXl>vVNJerX!ND~#k0kAXcGULOP(~N3GhkHFV#8QBvEL6^g5f4<_yz+45Z`C~G8e6s;hnxUsE0)80e9!?a{nH6)q|FlSFY08`YPIGx)WI<XDH#v<_R%t_lR65yF@+@csSVDQ9iiF3hFnBgOZz+mnCc0_mV%FD<=aroz(COY=YXAw7dRQP@cGi)Mg87q|>iAGid&;x#*~(i!l=C?nvY^!Wi4Z6SXo@$C)AVQ6(s9@O0xXBmySgUn-!%J;2rtRm<lOyQX|DTBfP~t2HCCE&7PLH2@w~(IeO=)N+Azg>vi^9$+K1=#E#{ncwiJcfp-|R>=tz9?+uRbhK_r+y`QaNiA2u15ssM9S_uxDw_<Lb>I;({80Q38_TJona}=i(k2M-3fJdF7|<<!uV*b7aSulBQ7arSWa8La>Bq?p8vam@dh|2f2tk_|!<h5DNL5N;?WG(f>+bW+vT~5#lD*6&Wm<s%UovXiKFGWIRQaH*LzX@MC4&8w_HMXBp{B64AVMJ!jdRcnU*i4U_o8w#TC@Z<7q`lb?xCyn5?IOuAiG{!B7vQ#-ydlr%u3$)6P7sXyS6I2Kg}}H>!HE^o?xrseX>Rt;7N@AHiJYzjlk!k_2WW<$Vj$Fp`)3Vyf$lErqBihkDq@}8i7Ccj9s0xH6oYlPW@}3AXRO^UvqN9^x>g!j1>AT+n96l5+O#xN-0~IdZa{qCBjAoe>SGk0bm_=x?}6g^lE;G4Y`<vqeH%WW1wF{^Z)6@cG7v!c1p{`nrsIdojiRXjPxSFkO;8&<6g3lsr<1A(o!{>#7_}{J7xu~n2)|c-sT-nJ#fjiNLG;Oo0wlK!60T2$B;2k2SW{KXM9|1rx*K{>D|7vg?<QwVqZ5oV5UR9p9U@n1J#HGnE#J(N>&bMxLAruToDI90b6h+Wjy0PHb0XKvH)8@(Z~<viH|WnCkF`pLNs?0X+*+E5PZ!3pxNd?o`L?+qS%+J+xVUisoem|g0eRHntNna0JCPLs-a$<LqPfzQNfwI8&&9+ZQG)`AUS&npHp_X>#PWn9?ySMZ3X<ShPQ~)0`uR88s)=#$1i&~SCbHI0%U+ZRdg<WtR+pwax<vGHSdM%0imq55+AVwUdCHBZOcPRC0TEFoE}9ZW>$tdq9Px;9`*>#oQpA~){si&kuJ9im&Q7^*tGmZnD1veDx6zNGvfVBS}-xr4URsy3>mow1rUftkKluMGs#kjGeIQKAT~eB06Lw|CUbuguau=s+fQ3MQUcuGK*QZF!NzugWab$y0MeG{)jn=kpSgJUw3Di)>XzKxGojs5={Scu?M8etun0~B8|nTU#~u(l?L}?``xDbNe78oIA8_)G(O*@ELYk5d;nJUo%EX~S_XLLp<9!P%)iSsnEkrF%tdYDd2u5w*RcE^=zJym$tN&ze917-u^<g2({6?c28Dv$`(AvfeBeWhP0&HH8G-TorCdLz~Pp+4eiR>t)6siU2=5TjLdRxeT3EhC+1`&kRJBbgg+?=~*uifYsY!ePnP^|_U$}xRd??o@~x1k>1x3tQ}12Oq@KrF!s+&@dKHv4BU!$|_CY2+~d3|yqmKu|$cRj^>GR+W_jZ%yz)4cFpk5*5Mn>=NJa5}bQ))#w!xWdp5?DOdi^74+S=iIji4iy4a{G^bE&qs)Fw=1Ia<D(Upt{9h>?G+TbXjF4bQ`_3hA?NFqy7jD)<yCBb_u5=W~gb1@h?_}~lh{VWm(wGeSPv-I$frZgqBjrNK6(>Ss4Z#6GOQQNmNMf@yoi1x&_;LMy(IS8(@8Tqf@Phy{)msfkO%|oCw>01c-jBH8*d@Y%b}+3d6JrIWVH}GO5Q?SYofwj?yq_XoKwDsOk^@S&Tmx)Qw`7QuCtyB#J;CU*iGde{w)3?xS-j{FMs*}xfm#atXN)Pf4%_25j@pP(1KTqVUz7j`MyA0SrzUDNYA(DjM;^2Z!KWaWsfpRN4R$bG+X^~67T|m=yi(NE!8QjGBa)ian(n}oV-O?aBt67fIIDn92zTqOfv(Dt^WOrI$~lHEmu`Lx?Fb{tpJ%S?vOEXCTA@Ou_vP|fPiED~-nEyUrqN^(RfO&Fb7drFy(2{2==Vjt;`1peYIC5J)91%K&bHkU(u(WfuSi@OM*N^1#ZwqqJ3>A+TauKlTbV*1%pYlRhvvR0cVO74C{HXZi{ick9TB|y0T%C&=p_)}B<m-6c1Qc}&L(`xW|Zsx4A9*}$uS%Rd&Y`VbrIu>#y&1L2AH8UoFwWi@y`EZ|67sJ|9Ce?f^v7e$gu|tycx1f_v%0u&R`{{r=-@*y43FQ2Ah?>K3?`tF%afM;mhR=S(wZOtRkQdE}Odz#W*(1MLv%!&`h*eU<xgHHPt30SWBL8pQw)9SxBQYtj_0JJcOQ5idi8{+(^Aa5(wnf=u;TI=}MP)K<SypZ3$A>7ojFF6kA9+KmP4b-=7JaIAK*l<Q3fn!cUzbgLIMOxzqV4xOp`^`+eN){Z~PNvAMh887GnBQ;GHoxT17~C6W3j;Vda8k*U)&W%XGkGJyVr>GDwzcx{zsQ-fW|Y3np^v1($F(v_z0pac6!j@zuK<9|P;!#4{!khvf+vEcCu8G-X5xsc@shB(~|3F{Uc-iyMi8a?r-rXJBtS&F;3+DGahYPK57%F^H7#mcyjEMTvNO}tVz_cq_M%2sLFr);dV`=joygw}tLw_%CC45x1_#>HsOdf6<`Fr@EUsvGTjH%aaCglsx>CmW*{&z1xr$nkfIlPaR>RK-G#LNBv-wM^S}2b;xedI}|+B24O3k~(ZJ7Kx|*KG>dCZGW8N_eSzBP+_uGe&8^6WN>i!4D3+ELF1>Ejj5AiBDN#83djNv=beE8-jzA=XI~TrHRiU({et-20wM))Zg6ncA>9O_2|QK7fw6{T^+rb}7>p)`{l)15!)JR$E#d=#t_RjV%jrP@9~&YI1=LXFeJs|;L~p92)6k5Bi*eS}h_1CLG3qaQQmuVP>@oAq*Mg$R7PfyP7E(?gZc*yO+y7JTdq5OOf*_UW_x&=sSL-{C7^K71EyF^iOYkabY?msKr~A)$|Jd5tqEpsV96IY*{e{D(8loMNbd?Ul&dQji0Askef-W&4je7B5xV2$OU<}pUIzihUv@~vJ?Gw-$DPfri>KUXN$_!wJ?@W<0GzeW_w%1#h=Q>3v1BEmcp0Nhthn+*m5IhR}O7gvx8zPSeSAygJbBw1eW+a#-3`rEd&4UNr5H=S$=Ey7em>R@o)P>S8)2GJ?n$o02z|l%hkCzawjU)nht0TveAa+0<k0<D`|7Zv;>S51~Q6W4malkvil)g^#RnO!>kH5ggyBIrn0(d+rfiiJK*w6t862i(B=LFhgwV4=_#WtXBB#U*skfLJCnKa=%v;${wMD9Krsgic_UPTk6?|kEbYrrI3bM%Y-ElLqU05!Yr#&T(ebslE#orP8qFlH^uY{Kqtd*ipT)^xre`km<gv~=**rZMkd8$88}-%#XC`rq`VapYbQci3X?Bo<JTieoN(VON?DPrEKCk)2P4irDo<b*ndo>O_B!<6w0GEVxE%S!>%I<08ATKcpo=KUZgGbdOAMJ4X`!0@o8>fMamE*bie9CXZZ`EU8XU3}42+Ncb;<v!<JOjm5&|3JKkh)sj@wLPoQt2H;QQ#RTu7sz+{4zLhA(A&~JLDKqAYXZ2qwIRvRQQ!ndJ6>EgpEu|WR1Nn&`z=9I*F^xK5LB~xyon6JUyfR8c@stXO2<6{=8{seO_(};63xab&S?DR{iAbF>LwI`7iQS6x9k;Z>?wb;A-rSe6WVq3hqrJkTJ9oQ7w@K6oh#+oLpbt$)#L?yAN);&=fFG&$P+%jdcT&Hj^vgx!ZCw0$T=ZK~_$qnPpn!Y)OB#hDXe&D+7^dY`iXd>o1#K^oGq1HRaGzF~WdrS>^(-`5?`=C^9fs-rMcW!BGE2Q<mjTamxTJqwmk1&cT|qsm=HwfF3|TAS?C)+b;VMVa-(_FhG(8ph?nhLP68KC~evRQ#20cT68&w$5r}uEiEHt?Cch&Tjv3k&dT#UgYM>%Z{1p9d&${Ml~*NyjN3%h{0=dC&4E3maP%@d|OCjf}~1T?I=NkGg#ZYiweU@RZ#CzB6fB7lzA^@ITZuzV2mjEgq_ijM>M7YA6so?@nEM>xPuD{!*QoMooM1EAJ1Fs*t(?E-ik_B%x$@bB}+9#rksdPM@eL#uT2FG+f#pe`svrt`B*<J44F;{TIFmY@Q$1o?d0hNm5$f~OqV0ucD9T2eve+fC*F!DW8MaPH_(j8ZibsDJW$VGGUPy0^a!)$%$LSXqfku_=ph*)CzL!rMwZ1hmlcly4rBQc`D3<@e}?kXDMpdmg`N-+#$0fQEzY8$A`DD$#)W2oxu)Ji`*>hK)|?XcOXc_md&)>I+wmZcg@&XDxz|9|^U@iIT$b^$`M1^G1BXuN|&}m4FgF!EL$Q%}$y%mKW9#J>;>8duK*&?RQVdR1rL00l*kg#Vhc@LR{eKcyL;}!dZ>uisWGZm)kT&nYHez$K=HynP>JuEhTUI+DjnGJ8c-{<Y$x6ln7*P4qGl(SiXw=Ml@vkh0Qv&>bvRPfMCrfP-QO5;$1IW237E;mbflChk^B|5LixvoB6ZtnoyBq;h5lgP6$9IojgT(mz-)`s>AJ^f+&oiK$}4q1dKSUQlA~C9{xHDjD9tzEhK2H{>Fo#!PZ%`fKEKDOlgb6ZDxdw`nj)+#1==27w3c=%|VK5F&a<*fx(Dkgj1^I%ZI_9Fgv`Z<q)G0P-yI;xz(4kq9<sc;-RkCd3qqmK4)!tqq~lh#Cs_YeTxnqh?xXco;rycqhekU)Y^9R_)pQ2uLyBgMVIa}BIfi7k#$)f>KNcrZ8Ff0ut`4lUsLsBsW>@!=^vy>fyIjjfh0z@o{a{#+w7Mvi3(v})=@uKv;$Ha#biE^AZw=F^zlhcxYr<;8%0IY;U{gVmm=X0gH?tKV7IgkNr6~I2ZOnpx@qqzpe;`d=D;y72zXQf$<V>2=-$?AvQ_!!1>nsd2>3s$8}&lWlD~uti=De3hvOB8H7}~M$|-a%*qE!Tqs`m!o9wBf#~`{?q`H*f<ld73?RW>jInOupwOqnlmtth;fQIF#_ef%XuvzlYeIR{+Y4jnz4?BiGS~m~@4;B9gWa#^b@x%gj9=QUF;bA`Du0v;dDwczM7GnCKP(N+;{0O;(IE`+j1Nvv2c`rFBNZ#PhEzXu2Qhpu{V47uW;0zl$;8wNBqar}Yu`FXW&D7S{Qa>QykA~MI?015Riui`2MUyNtnJ1tDkaItOP>9K<1ob>3mcuxM3&L(DtQ-PJ6bkV7G3G-dgue#iXjm+&j0Z2$_`Ioo94Fx3Vp01&i!FAB{yZwOm}uHQxYsB$UVqT5)!3o*TZsG=YrdqL%MBJxk-qoYEwc79w9q1v9Qw$V-p}<fxP;5^0&zmL+E~S0`)#PdL;N<j49W05S5w+OoVT-uT+InPg1;_C#eO?>G9&5Vt?BVJb`+^50Nh3CjH((DXgg5QKw|te2Jf5EO2?mLwo@hzJlvf&u>S)qj@(7q4mIt%B^HMUGay{#>#HhhW;B=Um`G<5vKvT+xA#{lVFunW6wl-#6R;M9<}~IJP!*mRQmN2NbGe0>H9?w1sW1%9u-O&V6o@Jvy6Nftq|KvFuA<Mdz_{7XSc7mXhZw50Tb7x+x{!5XR_HFkkT$QjO!AP9QCHQ!i;E}!&}OmuB+%&xyLxD*XNu%KMx_@V+r%TDcR=2>HK$8$cag^NPinR{OyAJs*wV;gJso0cc$_H-v4HXp_r&^b$7~#9MnckeIo{(WpgfI@*)1Ht>GxLckcFUO;fL>kTyU2QdwNbrStVOugYbECO0Yc3kJQ{BS!JOh<4%_!+AC?dy0WNPt<)1em+W($HyPcif~t}eJHbC?B6eI7gSCC-+9oiqdAE#!2{zQiq?q)E$qV|SUM)!^{NZthxak5qUO??Q!R7bpL<=7@YYhKSKn#M;6N_uI&?^gOF{flsM9*l^?Z4V(>FO#RH=Aqx33=p0;G8&wc)lHu`Orc~+^=QYV%<B-nu6ni|87AOLh1Dsa-3#KxCv+~2;SSHc`Yr9MN{H$y(j$H`bl9?41?1(>84KsN!{S~7=HVg2uW0F-&?S-=<U3&MW<UcH|c>5ki~U?YHT;Zk~uP(N6c8@Y48#W+=>H~yC<F;zq)M<x#Ysc@3;mSj%76*5S;f3jdcRCm5-yuq3NeVmvS!M3tlUkdZsy4v;cAAqr(xUQBnO(Q$NlVuGa!of(AiP0`YYhpm)hR{TJ%z>aZn?SVA_FuPhfOsU%C+6Ub2N9ZE7k1}T}%WPy~47n@$UaBMc1Ae{0!CRwm4bK^;shO~*y2s+(wM0wS@4c%BoVH9;bMt)R-E!VF8Q(4P_mVQGNa1aW(TT1AU5=}kwpz?rIv-l5CB_V4BSL(Q#`C>UaM{_bS+B@P=ZWjF}nfDWcc;G^1r#Dd8uaUznK0xG`F$=Q_jP?xmL>gxQy3)HE$Hoc2ap~e>GI4Fu>a|}8!hri(xDfmCU`CJ=`-S}Xdz60NM3vx!s5yJzij4kjZ(D>=*BnlXG82~x>vqOc&D`0!DhoCsyG^b(6kjg^+p!X-dx0EKVA0V%DKCv~UsKN7hZ?bM(eOoA0&tAJe$5^o)5C`s^O{EDNXmy2MDDD0#lJih#QvDOw5oo~)={>{TyyU0Wo3E@!%xLc4R)kkapu}iJ2yhNM{v1pst6}!wSWsjr={-XkADIz-GG|@IQoB<PIUpDMIG<`RBZ_~G||tCB$DYgKYy`bj_Pcq%nl`Jg4mrM0{Lu~8pOi6#?QV(axQ{4#ehE2yxR68<3$JRc~N$%VmD!tlNh7+#-nma`xtBhP})}S;U?bWOIL>*H`F^4$r#)2i#;7h+fO_Mv=$fd<sa~8ira{SO2MTYNdqCu=D!9+d_u(Ya9CPs+Cc3)EdiSe4eUqKjw)4Ndroc5$vY}mx?P>HZ7Zza{c_YDBVZj5RCxhJsBT%iN;-{%4&o6|n)rnLa^SY*AoX(_4R1<77=NS<eu(}JCv--_nA4h=?r<G-Gc<SW9E0c31Drwtk4}C_K>w&!Ud1_;N8b&AfZ-&wU>hbK(>iIW2I;i)El&r05`i4$;;OT!9ZW;XJuYLX=`?l6Jdxr|qetJtIC_|XCQJLlB-TPlvy87pTcBf)=2#+Z_!EnaOpqJ^zt1#e8=2Y!FYH&zF?qdI)PQe}+twKdTtZ7(r3Fz0++22nnIj0P;vf!u2ll?JklySn=uZ!W`U+R;E;*1HALroQkD744gQCx$mzx`cv^B?uoF3u83%X?A`MHebRM~@X;9h0Wlu~~W;a*%>A&6I}X5l_WEg1?Du4(8z1r%KK<3?-|Y;PeTkq1esG6>w;2xSz@`DwQ``FYf!%G(O7=*D%M%JW!b8b>!P<w}P&VH@B|A6;$4N6lpP>=Vb>T_*yBDN{yj7~vSL$89BfD%24?$DQ^*{{fV%7oMYcEi=v<7y&hhS)z@1QTuv+Tz$j}{743q96+7c6~6?kmJ}#2cHneRRCL@M?cU6n=un4O?UTJ*_qCkM3}J^sDYrG>MyH8!a<6!y{WL$#6TNl?qU0K$EsnlsZrFp*d-l-DrRVt0;O2@tjR~)DXRuMcv3ci%Ab_Utk}?zT3H~m`W~ikk(A38e39Ct8da^wm9aEeSbRS9753eH`@#@p;UAB<a$X8%L3Y~x_kst-GQBV{xm{czIV?1nckb&L?Iz(9C@JS4P5^jL=fmX9b#R0=0WeObD#6_Q91Wah27aQ;;8tt>5HrwFCvjWcmTo!JJ21z^SK4z0YbQ>sh)jpE)ts2WWYhABP+V(*#G@+>4KZ_Ngm%f7eB)Yw)ik?UA_?X48Y-%T|waYkH)liQxiUzi0?aTp6v`e^RQp{@9Xtl#zn|o{kT`fi#-JbCT7H8g=K#1zl5z-CqL|-n-cnWKnlc8@f&!)Vj)aQdtC4p8Y8{{Qau@XmjT#zL9s&Eg_;s!rw!<XI%LshT*a0drh=3AIVWGV~b5XPz^&KuCA3dnZ&M{FL931(A!+u0W}J0^6efb=`%sZ#w@o?|#XMg(hTBt@FRhoJ&3^o9=~)#*K69q)xU!87paxdG(x;WsS?)cS<_;H{z@d>-=@$Si1)Vs}Y0N}TPli~<RNSq}TMEuEFb8MGA?p$FlD7)ApcDjqgOv~XYiYSjjNpfsADhAJ+&63l>j<XXoxu$VGLrA9S8CbB{5gBv%m)ax<XBPuLDlT2KqCX!ab=DN}c#-uG1%+qtAH7*mO7H3B3Wu=J-9kc7R_a&H1m;OHK<w>lV+l)9By@Ju<^x_sVu&6_8gmvor28}vzJagSFaS(fpgK}lXbkWa;*HC<WatRY9qXUF{D*$~GS9NxNR)9rN+xw?0$phn288;1QZn$XziWar>B;3Ca`J&u1J6=ia3$%ZvVDV3-u6OkzTn#_`>s)vT>?~Kc{&NG!2^%ORIk=}gMu6?$8ZH?CeYiTR#~)zNTTjeEdk%iV$wn28dsBC9Te7s(D@pxR?y1h@w4tok=t0<gPN{!og$f>)4RBJn-3ojS#%H_=AA-Um%sX(_JF9Ua6)kyvx`S7CN20I)vQG!fB@QOmr1rpJ&81ExH{Oyt&E#S?7cVM+Afxk&HY@~_&FoYLg{>94H`E-0SAGJ~c~~t@uFBxRp{AJ(v1yj&e*>;6Qwb*m)k?~Ce47$#x|TKa8mgF-p$NB%pyYd7{v2U*-h}ny1gFUYul<vE>3}wqmn>__boiEsZGT6Awn_(G00cW6!zoUTv{Y!eA&bmporkg@KiVO`I=T2n_lZR&25UZ!A9}Z>!kGqcn}}gQQ3fZ0qjk29Wda*s+VQI;SUgUQn&gqXUudbo)m*29z7Ig&*}@u)1(_SDKWc73Qp&``5}j37Nax1KYZ7aCsYukz;Q`bOjf59Qa<iPT;%A^1&n@z2jH}vgP80bM5FmO3+Kw1vz(UTK4cGMMUD-fV$^mV|c%PAP7ta~VMaC|OBprX|ArLI=7fa<I`I*Z1X05kexoKrU@(W73lgT#3t$D24hqTh^bWvO)c>SnbE4azM1Oe-1SI-j8e(^u9@2bMnbLxAQ8hIrkfY>)CMt|l_jCAkeTva)j_#edi5<)x-%fO)@{^Q#1g%3js&p8#`@e86u{Y_Ujv>8>MS!m`#kC_KsZPz%l(=EZnV9j7>kd=_PiP91q@Iky^=lKR9@Z%uR);G;W92TmalaWBWO(zx_+1Y78fn*>huVVv?Xrd!j+<V$gI$N31%AF;XR>O0C{K>LM5Tf$lj^~8_E+A7cnNr5lE9nQqc1LO8GNTb!kR!lwqexx(Ys!CsM0hQD>lP2D%hqdei{S+UfF{Y|Go*WyD6H?n_*@DmH;vE3V8I!22FZVZV2m^B#p}E!)mI-LAla4D#bl&6xqLw>e3!qw>826K60Gb3jyjjWR}=)l>+qwEoCqNwY^MpSvk8r%rJ*!RX3DqjXVnTSF60~vg4-;<)W!Ozxn)^ywu=Ck5_7^ALeLtF&<<A|nn5|@+5(k_;y4^}_bz^X_&@Ku^GyH5A(`>->tPWzrJ9eKFUp*6x=NQft^6d@zfoYexxG?#@<V36o8!8HaL55hGSBCRHwflr-k9KF1f||FIbi-TZP-#uo7BY}m)h7o<VK)cQ37p#P2S#M#Oj$@IjhM>Ka8SbUthrA9r9BNF8GsRBF+e)SiG2H97k$fE{oBWy&sCc1<_8|AvK3Ih}7Ia9LNv+Oy3^ynme8X_A!y!?BvM?HjXmghqnN!tZOT@{5AuMF*E7?|BdigAj#w&aH*3ULr0FObCZxOwC-1vwrGQFC!vVwx-_Et%l*zNA<>dB&x~d}Lo^E7Z1cGds18SWvdc!M@TlEqkFT2XrCIH0Nsv_vSLvefUQK^|iB{9L=pb)xaLpx}Y;PZikTw{TR_t#))OLvxYeYbThDcu<gr7Zo0O24b=%S5#E>~#dxeFs#kOT{pVl>pG0Dcl95r_*FRqRK9DIgY^Hc)Y`4(D>553}UF3<+J7Kj}z6fBF?mA}cL2V2PHQ2kKCprU#w-JiZ4e7wc2lZ`(jWkq-cr_CCh`lL(kU{&qDoxi%zoE}&H~xD0PNAKs)(RDp!R&MdR#PetHGN<!I33CyWRw&YA#dbZOLj~LG$q<n&;5|q+y-FVViM8B;=?9sz2!R4eGrm5d8>jkWALr0AT))t&06Iay6wq#e3kpqf;ITKwDl`-Hq;pr;O(?7Pmih?M{&{d7AF8(eYQSCdyf_b0Kr<!4<E)Cy`u1@VC^Iou%P^xfvf>LpdrH**C41po~LlbC`z7FBqQV27pK72Ld!9PtQ<1b-pT41IUNwsqS>P=#Ys?W~y;mU37R4<&%OZ=KRow#B!LOM@rH{Ry-whq|5Y2MIY2f_Z=ir&szh#Wz{Q4<6NuOM)9f<j<39I_M0sX#8Ju}JLQD-}Yj;BhJ=*!`iY=TM2uOnXKN8x0Lg1nM#V+lLJd?d2N;`Y>tW$_j%JST3K8ak0Y!KXfIVdcD!2GSorB9+^W}M0Ga*87eYqjnK}gvYHY+1a%I5c$rL|5iDu^Hpr_ByKX6iM;B|>WgTxr)a*QT=Yw95W}kIm29qguBh`bJmkg*(GwuQ0ewZX+rPMQ?I#CF(ZJ9Ke@%;mLFNL6cVYn4(Sds`u+di}j%B9pKob)Z%oiFHWzLZpG<qnFqWnOsHzdX2}y=NLnnP>_q2l?xOV2qHZ4{OWAHsX;6&MuwuxYC8o*G8Iw10IP$xu9VTW`-VG6(}vufoLW<q&<JbRsm)-NJ6(h<VrCecLgKpT}kRcqIHaX%{ftNE__6vSMuo!w%}1r`meJjo3&<NQS#&RxVIQ8$v1ar+#*t;#zFKLG0xM8NK#(#9OgVVn~sncso9sd8lAT=)3}UDaF1%&G#iySp!}60ok6e5Z)PV!dQGV@DF3S_OS`%Pa3N5BETUq~+bK?1tVUmOR+#W^|B~0a#e!u3ig?SlXm)P+E*rwotBuzmLZBQ?Ewro)j&-xoMds`iPz1J&D<Zb8aEm4FX5LokD{7kz^K*9f6}e7s$E6noU|htKywMfVg`1^FNsgP@G)4Qq4YPEBL?SJ-;sJ}3aA4cU6>R3NoJ+e}-4k2uM@N=n=@qUNgURIq9#0$D)T0~v9GautgKnm!B?B`AP;8uwEb6VTzhyJSl`kHBQGvtblcyqf0E^jA-ftFY@!yzHgia$SIQA^!e@*`avgq<+9|Uik$Q;wz9H=GT*{}!EC@C91U_*33_t`}+j+fX`-3}LLgS6|V#ts$JL0^(>#{g^R-5MY-xpFmyj_;CSR(=-0mH@(Rh!z6Fp1AD)4OwG>8A}c~Dj@@{H6TPHt%0tQ5+VEm?D?H?6N}dJ9Rd>ZitGYGS$Kz>4;Aa)eiHuvT{H)iD@U(M06IwW)Ns#0*Pz3V2ih-%Y{t!*#CLhCP~qp4U3Z>cMHtbN{Jvo(jZl#Q>_=U0{3cAq?`F8%K>sOi7LpF}uNAo6(a_%+a*F3)J6p|75262XMFJ#<&gQCbK)Ih{-kC(|NS!Ox0(ZTQhb7ty^cKDFNDT+|i5ZBTr-4oA65dl38A(H<D45{C@<ykC8bLJ*_?~;`mb!7(JS{}&7uZI%QyiBmP%fy7nii1LTE0reNg{Zo33hNFsJI{y)US&gk~n8ysEOkgSoA1Z@P!7$>!+=0KjTGKxg&H)vSX57RQ^}Fii*oXJBjlNR-i_qT_EHwigp#HcxtuzELMr_0h?5#OmuBKDl4VTa@^6aLX8#{l-k+=pC?<9dJmXJ^5T#+-puMBwv5(fbiw{(c;$?=S0Q6(nqN;D+pc5Yi0(Ay8Iv#z%!<#_B_Q$0y`!zBWoP6lQ~O^)LqP+MU-Yg>k_9r+ApyS(c4b4?e;Afwr4r6CQ7M-s1}yiI_<@pH^*fT1suFQdEg~v3APgsp@+&&sVpo5>BvLf6YF2)fkHsqexDxk9EgO->%>Fh}$oJ!>M*k#rhe5x&F|S12l+GV41gR30Z?4?9yGbVHwsJT=#O~yYoo$f?fMvsKZ<A1Hy3P(D&Q5XrU83L{o%y`%GoX2rwGYvJ+|&xi8Biwm`v?VxMI8lX^e&H^O}qc#7_FX|p6o^TcLELC!-^LRc>LHx*|^TFLp})=9xk+gKub83;%6!Z6*2^W^RGP!T50zlIv1k{<mm#M>}Rao_eP@Lj({9JP8wgT2@}UHq~aC?kouV@gjZ*C6GD<wx3nvNgAUO=d@jl>@*IikfP?X5#fI*g<<Y5}3_wS%V3S&kZ8JLF6OJy}Yf-?Irr6T3;P`BlTl;xrCB%sT%))-2N1PtJt@S_mx|UlL`@n>8l3*I4b)JDp1hE*^aupEYT0{Q=vL{%J>J$+dYKQm<Uxru)#Nj+zT5$F1ZVCP$H#0DxMRkteJYFPk0#VNZiUgesyrIOm`Iux#$p^QJDK^Q{gRxUE5t!ddf0v$!7zj)QybTdPh(HH(R2Bl_5+Xbwg36!LSUYUzI#bDz5&U>s;K`YxJm^AFslI)?|C+*4g__Y}+XV?!9V5JcXnD`#&lJ?HNIViK|CDto7&!r@U2!l?J0u_L_5UIl$5J$mVjh@xc0t_Ua4}mxIul|px_yvr#ojBMgT=T6vqud))k^kH!9+`FcT(4I2~w~O`uC&b=-)&PlDVK~Lf65iv}r>ZiAZx;y%iMLFycrx>aw-Fm`v@oATqCtK};;8NK%`dS<y>`11eNSz+?0?83o`#j*Hg}fC@?C>ZeukPK3&oX5p4a*0d6YSC1l=YwSiKr~!(_6E2~;2{~fvNQ?Ow56y*pq}t^=4e|MF5Q8{bfp-5`K|Zo*m%}QYg`)$vmW6~$q`!9@U^VaTZqa9#T6qEV(P!W^<#rLKVQHXkWyW_4@WeXK`JD13g;LH=fpn%UCgZuep{F?_ICX@kQ5e6?p?W#8Hz6J74{Q|zFLz_#)(5~HZ<zHYAU8)*TPSN?0NGw*!#I`1$%StO%u4uJ^<$aIa}XD}ldjKjcpD}g?CVx;C_sW<t=~2zFQy=oGnfG=fgkqi=*%Hs1x`kx%ilk$Aebp&4G?-9T-5N?A<YMfM{l+Wl4&cn;XF17x@1Jjsc&WA(6gX4*z;}}oRZ(i2?+g!TD?hsJu%<j{S7%3d2xJZm_^b7z3j=`(0F6vjaxuv%56;U=M9qtlbW2LE&nZlJZLi>Rt>1D$Y7M!S~Hv5u%m8W410qC02;>8aLngj7{re{P&o8EY(1fIFNP8ZWkJilaVgf+qamo)d|{0DhBmN)p!VFtal1;ZIK`^Y5~Qi73`O}W>Iei|Co>U3KsI*=CyY7E!%>PJ4C-AO#yEA72$dR=WsnS|8M&y=12wP@kV-<^G{{OBFSH6uJX7PPlZ*mD+J{9k<eoN9Gg%o7YTM7sKwlW-ux8u1V1f2LM}*W4Fw*f}_wG`d%;0^U$~W;)eN^De)=MO)Ax1tv&lz5}hn_*Au4f=x?j#`hE_M>US2)yQ`8a3gz*hH`qp*j{UddIX%j0kKef$#DKAS^;Hi$gAjw|+hYNgJM+gSDhpI+G8tL3c$Ep^~`8hwAo4Dn;l1#ya8JR(CD@nD|oDq}7uv%1(LFcEZ-*TyPTR$=?hf&-z<u%`8hNT%Y^0vO~}|EgFP+SWyVGNB;RN9K;(2Rvbj=k-JnXPDlvR%8$jj=ZhUFc9=aqeq^`dZ!d5`HcJ1ooG`~-1A?y+@VfAavrNS;(WpNI&iLohFVoy;eAe^f{ZC4nO6_!gw?;?9|6m(Rh$gfl*h;RYd)(21~Nzl`0Jpu%uclIiGk?v1&)e(kZ6|H9c?cT|FLTD#6F$1Z~jRZrxgeRm~&NSFIf(TWx=V`7SDF3q`5xfKpI>P&cMZwbcy0loaSt{o+QL@p?HYOS-KFlr7KRqJ#nSbxX}x}TVdgPPe*>$=}BU|xZ1Le#$J<YoS>PpNOwbhy=e=?_WeVSrvFFrLe}|pTv#TG;K7ipze^XM96*o_qS9Ku(L#XGG-;&aBhJIXK*x25xC8q^cvoAnzR`O<TfuQhemHit>ltPzO_nQ<dunb5B3LUeXV*Mzk%RD{6U*5MkPU<!m~!2uoL?$eZl6hg7w8LmAINsw?RY_~-Uxlc6M2t)C38FC@Lw?rH*ku}TpxWoweb`ou_ZH5MPcxo<Lav9%-;xO+PDq!yC%Sajl?JZ>My~^_A2A*)#vZyNiR~B+*epzrWuX#0MYSnewN{eZx+^(Z+6lFxZxxafznE<(@Af5$bTIk29vVIX6skbJGXsO0#UO?V&!zxMRC6YniCdpbqfdDlC)7yp`<Z8n4&HNOVF0GII%s9T^k5us>BWB(gci)DoG({fv9%>mzp#P+UhOZ=f&nVCAu@6$jPG>F1OVZw5Ik=nI~#|FoO=s1sVnBHGhYl-U;Io{n2|>Qh+oy-L;bOOSNJpgG3M52-ohibtL(*3)2O{_!gJ(Ib*COq&flmpuia^z!q&fRHL60hy)t&_!q%tp!^8~Em4V_>?XTIlqS}^L60B^f~=!B7mfj%0gV9}5d?Ce!Gno|1`h)W<cV%+Sd9r00%g)@?57h=U;qJR(ilC)uXEUNuT)gg<87H}%<A~+W!r6LW8)nk^hR`KZD==CvG1Ghc65J+def;@y^f@~*d(u77ZHSTsdi2tJJ!6;7*U|8cvj7tZ?mbXI;M!k@VgM@5OR=Qb<c+aJ<E<J1||c<Szpr|TC90W_xE$Q*xX~V4o0!*U=myWDaRv>HrK%x9NZ9e^>yD?vu;nKn7<%zEAKd&@?_)@>n}fscWKOi+=-E=t3sW&yVTP9_%rv~y&pa03`bi3kwO<8BLm0-2*v|JaL?^5c5V|loKNbzHkjMS(bfMB{hw31-t8trFr#968>=4gs#Tf@;j=!t&ivfMl^Tm_iC7xeh=MCI*CuX$<wC-|!pNJPy(>H_nh(i`LpR~wc*;{TMq}yX<r7UN+#BhmQF1=#KgZ51;G>CP=j(plzq?POR$dHWhy4)Z2-8)fg|n(T=aSmlh<NIY7q+^7CQy@#N%tl$j%76*7E7Un$(fxHu8ViJW7hT;HUI4Ez;xAThlZ9?2)js7k^(Mf8tL`2{2Q-1(QGKQ1NlDeUB9H)zW&*{aLDDQJP}RyX$r`-<CGXHlIxwlt9f&B=jUMsc7DEcCf$!Nl>+2hPypiK+S2P2{jae)-B_A$JajW~h@Qw>dwFe0JRsJVoY>H@_K6YC6I*-X;aWVkUh`wp1LNAPo(IPR1m$FMXZhXN%KGZu`4#4vuab+p*}aj0y*t#~u={xkqe?=k$j7U#J5(^%afM$jIJj8AxLAO2v0&h0fkQGvF|to{QO}rNE%BVhNN`)uq)TQi_ySb0B#sUloaWP<V4mTc@I{O<@qdPXF;tiHvbA-WPLR2Sg-L8Ajw^PW<TUN%-Fl#>mAR&3c1Juvz6!}Y)lgHG;5a?T*k-*?-3s$pNqmhZU1Z0@#WduWd{|@-Ca*cgXJ%=hNT|H7Bq`V;X+&)V7?GSfKm}g3FuZLr;R0yJZ*27BU29Ku^m`<tAb?~LfIt!`P{3e9fdv>8G72~V06hrmkB=&boc?8_P@dAX;J|1&2fWCHiy`PJsme)=>+8<Jlt?@tFJVv_np4Q^a+H7<0~(JG$3%rOaRP%<l;mwhqLBeZgfY>a_-H;92)i&J)<iNa4_jUnj~Z1ar<0CV({}EPhl-(xj*qOTlXPBPuz2a3dS`eGHz)f7ER9?6!FU$J@aNaVVeR^QP9;Ll<?0GOy2ejS4L*DtcNakP!0;^Ht?uokAKI%@#C5hwNo-c^+Gx8TU5t6}PU@7TXgt=ghgqycb>eq0a=E07FnEpU_oXWCbE17V*Y9&*RdE?M@5YU$OT>b?*u{}-PzhPbVP+6ZqD23{80c||a#%W*c+F#aE80JLtPLQ&kO%-4L!zQFro+V;=uSz6pDD5=Cn{7Z21wrCZ-|!C&6m+TZCAPwQPco<AtQCk9VfMg?&|8u*LrKcx&;|<akuObtxsHYb$Cf`!v2=b$k7<j&k8T{_~`4-eeO2rnW|3n&J6cfO8<n~tjUb(ipkQf^z8kX(fk?%HbKtSC|&y!CZ=D@al|t@Usk+s@gH-uuQ%P*gQ=?-`*N*kD=OW{yN8m=YsgDCaKK>E%$_tl{<`!{ad#30g8clm89SXlX(|v62yDE+W-Ws;fymElE$gX1yb4t*ISiv*oRH&SL(EN+k$5fXn>)$ea;3CtML1}b5hBcT24<L~62T-F9_)`tzHF7BXP*h4>hrAYLWx<ix}D>!r*bsT(X3+Svgzbxel)Ll!vb$!m86Q2t0jDh{N_ph4qf3vP)GNh3N2FPoWl!mZ+0q<#()Zq3k_H0RBSXKk&g@OPao%BN1dK~?7Pt0QPKVO8ubpf7yI}Q*I`Br*w|%eQ|C)m)!W>?Wj9Z$rfFlX)r)k=VHY76i>f%_w$W}VFbEV-VHy)6QbXHH;R7J~>2X7YEL?{=f+FSTG?k@^SWePdBm*QHtPL$LmXw#Cb+u@HtJdnS-Caj*oRzOUFDe$5t6Lh*r^UKm$u_19k_`bYEKKTULfFZNmyL^u=UBAAyQwRT!l*=)>gBOK5I_OLKmZgF5emc6a5N&9(A7{M#KFjx&CX+UFeMh4;zEdJtT70If&mx+000v6Jqh_~I&MTSvk)RidC{H03Pb+iGBs@mR*eN+?wfjt#f7`j0sa^!p}ivn1|fQh&5?pbEZ@6`fR{IxMx~SL*u~2)>=7=AZ9B;5UG_sX8h#yFP6H>Xfc!5hy$i5|cMas0`3D5um%;Vxy=v*Y3rX@;<IFo!c1803LsR?IRSMK*J~Uvik%Va`7TkKl<6Rf<Fx~I~$<mHoA_K1EC;$nl-V7rjRFNMFX^JQ4KYs7Z@?tcHX13I8pE@^vbbWu_n)Z*0Jp1Qo7!vPwk?rCrevaxImMlUhXdoT3t1wbjvCK$0IHybsdye!34Tx26*k_&qyDk~HlvU@_94}ZluTSLO+j_>z^ita7Xp(-qA|#OY*R)!LIa;sNT1qWAq_okJi)C2rSlCn|vBk-k(aAv^@6=j?kKjM6esN<>cC2NdYX2+_AI5l0ltrKHV)4q4+_G?_t1p70^6T}^ui<*g;Q~SI7wmI0O3(rq@e7yd4J`$#Lpu04AacSExw}_2+CylzVr<<^86C=7G+0hiJ<#X5c>2DxpDNwTIWj(9HOe(}<^2CjHjy>mpe&oZsfJAQMa^3R#Qj2thh`OOYC+h4XlumUy4{qiqwkM1d>rsrSkL{vM~_xSe6REY`<jYclN^2y4>L&R>b5z5V;PK^QM)%Nxv@4epiS^y$votk31k;Mo><w=Jm8mB;$&%h_w_8gVJcyGOym7>@eiMJL*I1NuAUuK?9nf6zZm&!IyBDr(BkzD(HIWQQZ#+C1o!Y%G>-b$OR^v0*g|PD#VQ5JLAqjH&~aaszhg3Yv8R<5OXgasYH!zb%XVEaN*VG^s>?<8z{N%Sx1OBHD(aKK_Tw2{9=hUiMR6!UZ@D*-5RuvO<>uUb|9#HFXP)9`kIHTmH|G^lOFBE-sjn+x7n(FY8X#;U3UU)5+~Kw!qPt<KH!4yXk2Bu`_#1dv@~P_QzjbvpVB$7gGatJII0dvIlekG}!ypd-@s2Y=-=WK~+Waz_;WEU$z{%2v4NB5Ny%MigdMacYd<t4Q{I2WZJgGCeE77O~1#*woIY>>xve~v=_Mr8L$yIMOcJxoHctRZT-^STlZ<>L``^pXf<sYKuhU=77$+^+BePk!k+UpphC{QHqu^8yKbom&8xL5}v0#0euq{$Ow2(_UkK3ph>wm}A2{4ui)xDUVY@~HqNX(ZQyHOrx8LH4==;*)*3BHYABH^1rwAQ+1d^w=i@K6ezz(R*MBJY68onXh$QRJ{UmVFUbZcO@3Ga^nA%V&)*&;PkvNp6?-#)Z0TmhiMAyKA_Ip9G}ikmjdO%&Y#=DItpVU%V4@UV{w!kUVRDE*QS6DZp$-Fq=(~k;@UYT@Q21LbG>mw+T%amAWL>hqYQ`~6zo%t%I(lfZA&L7h5}@a5aQ&6@^^vqu%KVZiyEZVHcz}S9{z(3%vR$0(j4m7UIw;+eBc90M1hmBpb?WX7HTJs_7)M}ip55SNiey1N(VyjC3Zm$qQ}Ny{Oz(e=76pPBZa_eA&bh8m1W&~(mD3!7FsKdve<+#t33>;B%6>{a7^U&Cx%cnSnMPt`EE|-C~RUYWp`M0$xWd@?mvQ4^#tKW3N@ewJ2P@&TR+~>?L_V<QHe6CKX$qR!Lb*GF+^3h99Bmt(EnYsbILfZ%ZUN^JVb_|a@x1;?XWW@P%9B?+mj9Ng|2oxpZ78O?D%EFg6c8HUfTz2+sdj)6e4>8*C_+?4TW8R80!p#h2Qr$9R5(07pt%dgV&CT@}prZRc-Nl?3J%Yk$~4HxycD6mj%nN6VBXQl!X(@vrpmTqZ&d(uUIYFme9Xqm36pg+`<oDEAnj>aOeev(S?KlQs#n@$XH4Rh*9Cm_l21JUEu!PoSdIL!|4{c!G{g<dPoWEw?wA9heyk%j1GEwE=~0-0Ar49m}x*bS@1|;9zlV3sq<9CuSJF#q0n=G2pfVAo~Hu=R~N}(pC3c!iyI6Q594kf;B<_6;13tb_3QJ)2f!xgFeZ(6+_)o*!lA>-z%V+V;Iu4a93k366Y6P6<z(Tsuuq$ZOOST}5WA5`*x-YCAnd}0<oAr@N9)>Bm%xUK?xXS7W6l(m!$Pv@KUzqeoRpP9qRo?44re<3CLg$~x@R<@TlttTA%b@&Vg6Cym<vO=aFiAQ2dAz@6CAeCCV9Lt1P4kL2&tJ3vjMJL3fOlLL(KGN|MplG3iLxU#YQMg!GegyOoxTHF%JFn@5<$~zxC&0KP}i1xGA335t0zhaSye{@<f$*jd%v~@di?9`xaBtWRdhxMOfWkqelWUt6!9w!#pD_sTer~`K8CKe6f|Z5y(knU>PLf1h8&0R&Y7aB*lc{Rm<xrIF}o2VUZk`t?@J-Bf#??Hn7#Nx-#*}tfVffPaMGK0LK}R>iW=FXK!Wqs$74FP}yuI+{%%+RK0OmM_EMo$_GVgyS1;Hapx(pB1H;-5@tmnX*28am^M?Ky4>(*rUxp}oObR<S=RV@SpoY4`RG@(P2Q?#0zk7Zs;mKBwj~xID-nLD$ha%CPT2??00G1EjGeLRBWdAV=<WETnlbuW(k)}#;P@f)72$t(q_~6_mf}jsADYt>B!p4C#P`18pyXjhQXknq!Q!KbO3I@!2}t4*<b6>?f(gDoNJ5BDh2#yA-`DCGY~ycWraOgjNrQs(1v(fo^!Gk5%H0Z1c1#d_>^#JvK;e5RCk!8f*?r48WauVX`=|$4FL`m8z+3t{&IkEXhdN(Dy_D6_EYrH4qHK<W6|N~F!~TzTLJ{ZBq_GDoCR&+1R)V<y|3pEtd)Yd_&xGnZaQjU}S3T_7baoKvLr6$MU2TfOX-c!3vM5L`BwNaBPWM62k@WymZz0NQpWeb??$=<eT?He}kGA@69_4nK1O~h0UOG;Ui`zxXlE2$(LrVNl$qD63sJ&uA;#<R;7j*_W;8+bS28~wNhDrc0P@`lgbkjyd+yaU2<H5gKAAe&Z?LZJfA7N;1Q@fBS(PfsF3@_+832OC&(aPgC`im)S&z(FUy_6iUgM*-#wE4#D6nZMzs#O|SP->F-WE=gL#~9npxuV7r$AvM{bawdKLd+L0cD-5Ne7F+SXHq9&3n(}uzL0dXV~{EgRTNg(^F=cC0G{t*+f2fcDRh7o{>KM2r7cJuhka7qtV6N_en-bniDjrPQB~#tNPgl<+ad>WQB-rJLsrKCyBc6FK@QRdZYyYHaua-7z%v*6fy##XwP}{;ls`c`Ly3J)J8#Nl7x}Gkwi*9!Rj)+3xjzPEqzi-s9dIr*-UwfXFu*LU@Wg;5V#}0vVrT=Gn>E)WvF!ss<zV(g3?<pdb3=9etP}Tqoh7LuYcBc7G2d#C{0cf4WTjwyrrMOf)?3N3&B2<~sT6?FsZ#K(Tq{?WNo+Vgk19K+<5`h*Y?$N8U}<nM7qQp5bNCu?Uvm)8y>zFbu!bO9UuqRvAeEWW+w&CLDYLEt$C#d{zDs)n2@Q^?37Qqxwwu}tBb;8#;s1=HDw>n9=b2{3wh4&HvlWyIF1pt;N$E%3ZDJma!3?Ts!lVN-rAr5XF!>0Y7C>JtZCcHCJNJ@XsBSvi=s<4Q92E{5RGYiGyXai%*4#+*N_4oGNy(wo$Tc|j05QjuuCa3;Wcm!b*klv9&=hK1HOn=i9xUl20`sIyFHo`(VJ+ddJKW^ee<8wVI1piFBap@QPDla8WEr+!%OL2sbQuV$`p1UNj*?QtQ+uO{7?{QuN@h4YJ0kIGwI9&RyLYBy=_h~7Aa&=gR+}te69f5ltbW;2hq2*SX<@EyHOt#$gCgbWXEa=u3fiG3A)Spr){-95EnR-ziALB=*+D%)$h-$v;09}3GrRhZDm*@5y;iGF9vDP5TQPl_XtHmyaeZ9U)!$=qKwAgZ_JM8Sid3TdM%Ej`3$ZKO`mfzJSmpR-{14gy5V2p@viH-q{69kWJ1wP2eswHeIHM8t5M*i8k2T1{2@j|TsO@Sp6jeG$XS<FDS~;~d!PiZb0C2^j6@8D755YA$ZetUWg&F*7==;2w*PaMt<<+)<WS+|vAPcl7A|$NFwBy9sXrh8gYoIo(|Ef3AnA3_PO)eVzfqH|LC<`>=Delyn?z1KXEpUS$fxB4K@rX5zt5EBd@qT6-cQa1zY0<gZhSCtcPV%2iEEzs7h7^FG_n7)jyj>xO?(fi5VbJdK-AdD*bqZ_-;IFYhh31R@USgW{9PgFrGD!@v_*QNVL>Wh(`;~DlXSqXm5EvV_E)WZu#$@t8AA}iqD$<yXz%t5~&}UnrSO=_%$EhmmJ&_Qv(d=g<ao-&?m~hv{(#(X(MIj-93el$`bt*4_%l!Z%6^QH5o+6mJ@=0SlegR(3sue=9VyidIB@WuZ_}~2SV^e#MVwwPV?=G$hg7apnnj4HA50aEDp@xo+VSuXuwaWh+;lCFnh(bPPbQ{SG{Nj3y`Ga&7N>9*^LDgl1mXk@Zdr!(Xiyq`N(2f&r(LbG!ULO2?%6~{@XTqa5Y1v5N!^sB0C#vm5dO}li7$9K?P;t9y=s{an!pUudNM1jPglhz1Avy6T;zac&oNAlTR!0V3fc;vmuRq06?p2`Y{8S#a%jkq2b<l5_YqM8Rr^_}}gImfy#rd%j%}O_x7rjH^W3+ZrXgG;~a94J1AU2~>B)GjsAV$_I2t`di76?1g2K7t!?|k+33m`3I%A}Ft&N0e+S#F*O?i8G9r;uj3+2_@w`$SwsaG6@_6XL}lHH#HwPDZiOXXIV(_6bXA2<i(X*FgR5w@c;h;3^CPD4*92VI#vI3(?@5qOfyH|7Le|iXyd4BasDGJWuvClh3NMI8DT@IvXv?>*`c<B-JgoQ~8uu=pkY^WvZJ8$z`pZLIBpgIrmx>I&J6H%88}15BUB^=^A-MT`=Rl8?%-fU?*(~-2nXL03t9L^A<@m22{@4L3J|6i^~Vxawq`S^klf-+4?=*1L7V$VN&OQc^6mG09`czW_*~y0V==p8_a_3rqC@TS(A}vrzXgcL&WXyg<xW<&f2PCNwrqNQZqe0ZXGX2_=HN$CU7<)DA!g!Qq>Rbi|JsZBZ8!n9}jd?@efB_G0x8>=U*`|<!>oK#~;k8@=#TU&*TNJrArXXDXeK9o0$#vZ;WvYV6vq)r9>ZPDdR*0|K0)8Yiaiuj>j0hcHB6c{7Vs;pcjpUUa-I0iPL|OVP)M$<2cW^qD8DPJcES9i2Vn_t`^QO1H^~ONT;vUh|T92T8k}|iLjn$(H!#bPWqwED3LyDqDdG`KhB3>Qq+8N<w}U{7m;TfcAct3Em@K_TXfu0z~0H+7~=xWe0pwAaTT!GyO_{fK4cK(D10oW8<-4|>P|?ujQSy=gk^HyG_&WRPR<HElxO_T1JU0&H6wwl`AeL6uGe}Xq7=4lM(aN+z-l0G6=$JCiqVRBL+hnVMbyPn*oav?b#^B3WD#`Q(W`<T_KdZOzh(N1AAx*1FV`vU|9n|B`Pf-`QW0umk>2!X6d}z#*kIyB$!0q)(TP$$y8Fy5#8^0AWd#r{`BD+ILG~!q?I^0(@$}IH$^TQs>kfAI@vK1lgBQgiEm31$Y9LO=DGa;<J5nMQt$@BJg=;(X^l*WiMMY#4@Q6#nacVA?C>{&Oc~iis9x@{ufo}t?D$}DE^q*Da`p!LirP1)0&S6b-G=j0|o__D2vPsKyN5>Y;OMGCF&rl4!EU<GTG+c<?FDGm}Cn1{*`F`f8XL`cVk1kTkJJQ4!D;$yIyIR>m+h<{VH93*>P`@zP01nYDov<$CL_yUpyPh)1gvz>F*0M0=m{w&BcWV=l4nB-HpqEk;0Ec4aoIu?U2%w6=R=KMU1+u#;y3}*dcKXfpXbcf?rH6B|w*nhWjz+XyiN9dt_zB9z4#eT5EO<9otg<XCgO|JWR<_jAu!o&tpFz5#b*kyB8nIR;yJyK2WTV5g?aUSDRmgK`X_Nhg&f_>2bilMpY#o(Nud7h9#Brmme`1?<q@M-Po~lAR$bSg+P4l&*BldF&bp-GQ0YH4FmBaxem&FEJl`?A`EG&)^x91j=G=?UP$9EDK^US+TO?1o(47o>t!Y121d)btJs;{s@4p?E+-R_{}1!P-hVsU%_-LwvgU;@mEh>KTl1-V@F638i#dr%Ke>0RI-9^{GnQ835pu|T18yxQ{U(JtpMNmUf7DKME3r-_W6Ce1Ur9`Qag1@u@b?A2YqGfCRWc~O+L%_A&T$6dlJJ;mRWkmt92EPd>=tU&<ijz$DACIx__d7X~5b)c>oKA}VnJImjyzrgH=Qt@@)(194JF;3%NHakxUFQ#XdquStVUZRYuLKp!EsN@sob)SQPGm#+tcu3py$;%UEcE!-tbE7AJ?du?U5BnJ&cfKYA3XIQ{Xkmj31@|R3wL`^R6I85WBDPhU8u?5~R9(Pcs!mfZ{2wfrW|opn)5_wEcUShKBKdbD1ka5bLCBZgbTwT3>s8v`j9FJLu&Dwkl~}uySraf@oe^PW-%->iR(dS(r9+etK|7bTm5QSe_l4~pYeMh(|0H}_?b4l6Wheyora4v;fa)jxnJda)_o{PR$)bKb!3`ha<?pK|%oc3X;yZ)4%iX6vgMFIjB@~z#aOyTHr7FKMiC#T6qCz16=QL0tw>}@u$$eg9oiWLVgsYsU4m|T|r1`QK@BCSCRZ_po2Vc~JSizvf2^FDarTC8VAmm{x)Xg5)mna5A(Hedv>$tNy;_LJ^*iV6<=HOnK^~aaCg!N@!!GaIjuvMByhI?2C&EX_1u|2!=xrF~E3y;Kzhu4BqXrt8m<hW<y;-*V@6w$(eO-&3<$W}>^(QCVc%vSe%2d5CUA;6PJUWQwdS9UeI_0sbfxI(S<$x1Q8TlEDBW}$-Czmk^EC4F}$x(JYvx#dE@16w+QU{oo9)IH%cW&+SKf2Bw>4Be@f*AAN<j3bq>_qA+XVfJ72gknd`xmd`q_e2H!2CGYb2u|(CeZGvV=>qu+E@=lLvX>Aj18Y*NN_P)PD6I#fdFav>M$5)z=d2Zz`34C9dB|YF8pGEm^c1p?!)9fYjx|7X{ewTow>X?wm#Z?(GRIX$unK5@p=6vfSP-YLEgB2FFJLW-%ms2`4zzYzWyuJSES`vNzBkYbGd*z4M}NIv^IsQTB}vc~n<cB%$*q3ue0VGdyA4!zhd$mxd>#ssA~11n2&|YBp?8%*jg4uk0r(Y2Zu^ly%yRTk8>vB|dX%``XoKj-)uFwUkU@+WC=Hwpg&J*{hDC9Gjr_QE7*J&SSPjhO6jiDCseTvGQ3+0iX6u93;P%#+z+YfStAH>+_J9DnUAYBz*e+UP!#Zq4$yo8S_5Q`Ux8V26cT&Ql86{NRiZMjpfn^_RBW^;diYkWJrWQavvrp+P^|>bfvRkBIMsCxtw%D6`Z3l>Edt34h&gr68gX^A9jkY-Y7KDia4PJ{oRP*+Y((>xy4nT)GY$L#O)Bb{nP_-jA6og236s&<O(Ze)TZB0@%A(8DdE}@CDd6yxt@|`PgPlCXf?$8Yb(b|T-Upswr-XskiEvss&BFpQKbl8bo8h~tRVplj8I}jekN^8qFsdk(M!7rSPN+>q<0$}ssuiL1~H}=f)4uf;1-GWdh-hTDIX{L$hf$|KLZEw(~iGI=mz`+|sP5yB>XBN%T<5fV6-&AVo@`Mwn&Gfli9kJDt@l}a1eVXYF1f#PaIjIpLj~C4G20O@`YnYHDH_{K-jyV!kUVLQNplv8+@>wsTP%;{4y8M<7f&f1|f-k{8k1)Oc^wKT2ixA@IvAIrH!g*k26Vc`USXc32*l76Y26xNk7TH-&7(qWJ@T8HXvcv1X@EpCoQaWnDaaz`cG9K&-rv8fE`e5`Lvjj03VpJRg$M+!hwGB@Uf5dp%V6roHbB7gTgbhLXd9xoCjA$=MZ&F2;$fNmlI-Y?W)|sJG{BUfY$b8pEYYVlF;nRS@GD6EDZ3;55vF6XEeH1TU6EyVXHJC(Y4*f|fv;<G?Bz~~L82@$9={pWoL^DKOf(h7C$(uH&Zh`!=RfCH2pkcUCM$ANwT>`{d?+8smj-BbDVIm;ft%iXZoPnu^{mrjH|CkY=Vlc44tlS>}^q__m0%9sec1r#s9^%0Pf6d#lv$0~<#wTfOA4_Tq$~&+Yf)Rc+=Z~_V<n8VcUjsngqKeRY>y+L!zy=L>e;bdM<isD&#arp`0DWTXHh&UjVXq*#Lc@A;7C0|}KnY&puS`|KO&IOv_D$Tu!A8<(wCewbxX&&h>8VBMM}%>m&xWmyIxg3Q9CY~v)oYn9!TE~KLO6h5w9?z^dsk%|Y4Sl@V0Ocx8HUz>dx<ir+|#nM3DN}u(c<9rh#|aAty`hCRVVR+<&C_7@@?5RvDF^c(dKukB%kYG5X#hkaqTG7XWR>!p!16R%wh&Iz`M2tr<6PWw{FdM%*~^f^_fB3xB{ngP*%eulGLvR;WziCbjdPYV_IltENE&4saxs(CKy2qILi}{zcIm0HTIETzRa3{a=rt#G@L-|V}05casE2xrAbrfK$MPtOnV;9%yLW9ou_^|8V5N|5yFG^?<6|ipq6-KVAeRbU!#f!yIm)+XX#Xm?6}L1DY~3_0pdq!6@MWK<Asng%o$wMluj4S(3M-Zv~Oohvr{vi_kcLktbPx5%~AO*Moa(cfqUuUPcG?Fw5b_G4GA?!X2$*^4$|wxv)Xs^vOEfHR?i8V(@m>;B|oJ_lHD#`4RDr5LD!dJ;*=WchT#b_g_U$2$fx79DMdN^l+Fsa!9EScCQbfZ^)LJWUIX%vr7n{knld~U&JenSCy9pr4vqZ@zn1c~bW%iu%UyA87BAnZ5q7t`<FcyVhJ^qKQ_I(7mUC6$Td7-^loiVc{EmmIhCqmcZdw4l%c5~7Vq=KNKM2NxVelrjf5b4BR0u#zoh4U8Z(igrrYwZa<Ai04HZdAb#VQ*$oHypMseU!8A2B*%7`EU1W`5C@K4;t5_={ANNg0!5tr{UfZX~3oGt+zR>(+&_w>U%Ho?t;;RW1*|0(XA<VB&QB0A*!epmyY-Yc*2^ksb@xvwmdTF8m`gBT^jL+s{fh2(9|Iv?atoMKBgDMml;b65EK8iS7Z|aBom@dd0_Z)S*zy?hPTzYgZ{}59&<;d^2HUJ$SmA8`(vM=`-<0CV#%`gD^2Hq+pz3T|*Ad5~phqLXMUFfc2jXNGV*kY~qd(;*g^tLC^E~wu6=B2{M^;fX&Ny)fYa(<c}Ke$?eJqnIA{Lf#6VWvkN)83tNqTd&%j1Qr^Vsy2G)kRIib{slBy&Jd7B9ech19da8sHLYZRTDSw{#BQyBR2eC$vT@P?Hi>MxiZupQ0+~DI}`vZ;JG|_;`7X)%jC1P0lTUL>LXZK~N0YU%@Vz%1cMqRtIeQHZKM^CRQ_v^*cTo;W>cV~p`$wTWLs&RlmS!3g&unJ4g4l@Q&_v&6(7*cUFx)5&OQO)(jNeyQQ%NRe-bx2+Rz(;pJak@~jXm*wjcUyaylr=#EofbUbs=g}(PFmH%B{~>6<SSnaf{dI7sQzC!JP9Hw#h<R_AnreE1=Wu8fFHE`w6=&F<F@feY%}tufCt7$KRa_b8c5%~ZQemWX1s%r8mA*hOuhi((`kCT1d3Y7qr(9f9Ho<E#EX32ck%}tPK##$XGAD;yB8x_T55@615DW|J0i}%W|+Ze{)opY^f^O#7#AU_vu7d@aJ-I@m(fxD6RoS{KN=B77@4Nit3Cc~FH>|_j0X$D#K4h$>w1`kv=xr)uE9eP9LiztLe!^+9Y3QEkY<j25Td>hn4?-h)-c?zLf$|A^WuTC8|+Fms})Cg?}5WTUxwRV#(9FxJD}Jqa-D7bd8_lsM-_9vutA)YH9hZkeRn<c-a;E6^mya@!Sczq(YBT%lu53w$fwJaM331U_y}s0?>-jamB(GQUOpty3rMpJkfDsHL<6wi^BhYU0I_V%fM)0Hrs0UOKyt(-5zdGS>Cc%%S8!v!&F;VK<)rdwN;9TgKg9&XIeGO<_L293)fYxd;)YSPTQ`{5x1e)HU+qbWO&ug>z@kYm3$>@6*75Celq}RrkmC$_k-l{_3d@Rhj@K;n%aTf=eRV{HT;i*&<kdN2;RM~5IhsLRdC^3x0vn&9Ecu*al%-;P7e%2%?p`<`5`Y?%=YHCp7Rt&|Dxr()!Hh@NC_}x32@TQ|Y;y>_Gb)kIUb_Nl9K^Z2y6gfQL*Fn<?#zXn1u#U=ROt#Vi@_xRB%F`M><8IHX%B<pdenQ0-Iv?>a6(M|TP7pbVIhl^M>QGvgn?tgQ9HA}?)rwd`9`yOP<Tyj&ig&=K2D*Hm2V;=#PpEQOb+0}%!>}~8Nf@olF(Ra9E(`k7CAv#GuC&i`HHyKHjr_|r$7ay(Lgb+0QjVl=J#a#UI#}zYDfV(I@l<LmYU0CK2y7e$uyexL4?GZ$9u{Cj|a{7ap{}Q|CHR6yUf6G=brI>2&X0D*@8YnY#c|^b)hhQ2{)%$C-^+(5^~T$SwSP3@3%t<1EkVVZQzj!VuPTbeyl)e?WrNFt&-am>28O!Z)zSJ%_|4co!&Ac(p3?ZTOH0QS+1)-hGxjJxg1KtFjiLLapL~>)6c+3$mkyRMPsTY|JC62Wn7WRWi6XSX2v#%%$@Ut0kh24>6sNp)_FZf+Ko|s77(3uabi09UZSUS-8L>k*5jyg;+^f+H9+6GRTM&+t16b6->0biQO}V!-Ra)}N}sEy?-{ir?FI>^OF4i)b;B8MQRM;@QUj_DQ7=0%OPn^qzz{8|q@=)zLZrI2_%}mTeFJ_GYok_h`^Eh%%W9ANK+8PA9g*F=Q>OHmv?(#Ar<Q^sxCHb9!UFaJ(Rm|Szq@mUDj0Rn^qVzMKWiA{MM%@vrVI-CB&Najq4ENAG#3+IH5$ss0n*nzkAx1Lgf_Sa>NHOJ-a^rwW7fdmKA;-dg|RUg+1hMg+?Y|(B_pktsS?YD+%cY=bLDh%%3gNg;PKaU38>=hRV%8!ev)~e+jpV?+85Q*CZVqI;hzy0+V!5c)U$pHF%eo0qbw4uAG}GLmR16i>lM_k#+~2v0X{rDENEOKHIY5O=cnP>8cjl^pHmu<&d}0TiBEUv65_wkb3aNXz5rV@7#DVSYt#l9!V(7>RzgBTNzNi7E;T}>dN;%FjnFw(+{FD%Dk?o;bv%*4JUjQ~!Ky)tK;iftI(HR{h;FzmN*`s+jt!kT5vwW%YZSO6JirdnJ^<szkq2tfEFgcC@t_RAkxHozyG_pfy>#CbWfC0}BtwC)F(Xbo)yn7zwR1HB%v(&^(^XTWj%><r&IM_tP(JUW_9*ASrXEwB?+OtTp$t>f-;wu8Gy6M#l7tC{gbM^e&$DWp-k*vC4a>u7IEcX20oUnzDJYl(gi$LaEe66O6~j+tK`KWW^1zg4E(9#Aw&8caOeXJ}=c%a9Rj|&m3eM~TQ#b-kM65cgOcE4qic|yjc@!EXJRH1w3E)|cS_M$=C;OfQ1)6|ZyPM5svY0FsV=&wkOx1}=J+`ADe46kBa_Hj1L0yR9m&>-oQNgrbVyUn#C=Hr6O(u2S<B7`9xENV@owKxBi|g}9j}*Pv8cCB&6#Icq&?AJ><)h&6u$n*vXx;3nR;gCF`Qic;R*bg*y=s_RN*Vk~BJZ$9On664QAeY<R3(L{L#fqyr-|3Gy!BDFu4uNj7n!B75(415{D2?cNrM#}>hk2Mn1|W^x?G|~>2T`CS{=2!N&;b;92^P`5QZW}ot7d;y9Uky=5VX2ayq<^4nG&n^k9k5>qgyZnu$p*kYS(z1vL98bm!3DohM8@o4Of^c=Yxd@l}kXvu@NXfO<f30Hh%{f3dXy2OuyPB2<_CJsbXGj?d2@u)uexQ%3qcIH&gvO}9frLY+7V28I{uhHr2xk&us1{(F)IxWE8$4xhf+^4){eMb}S1D5xfiM01(E`Fpb?b?xap=ySG?P`U<jnNNUDSV-{LO{a`bKTg*Pb%2R!YEwfA$kClY$LaI^H~ZtJ%|23&j``6+*bW06>-eBM0SI7Na1?-mWCGeRW4EL(Cv^Or@3SL=4^jzVLkUB~!S~j&@skb})IMjFZ5y`f78>5{#~3~c<2SV^q;hv@1h0mSA0veic@X$d!pR%q@1gr<UN<3p4l9hGv1MW5DCKCe?q5GNwJrnjAybb_Aya;n{b9p%63!Ui-{JGc6TSu`g$$kGu)x8OCs(Mokh&&CCsi=@D3zpwDQr)f;&V?H%)qenF%%Tt<KN?{Z0P8mE=Z)LKJ*$9V?#(}@{4PET=(Bqb%uFHK^bd$tG=FDotY@rGu#>1?a_OV&G<C2oH06m@1FNHldwaZjMAKs{xd2kq|FQ4HQQfFX>)8yiIhcHQ33f|^ZAs`u=_DIQ2G!0JHtl@D;7RwC?aCLpAp*7&`g~|rt{gO{S%T<|7=rC69t;C7j;eDzqQYuKQ31(T5gO>VMNmZ_7Sh0>_{8tbR745MY#E(i@WaDwE1;I_(MD*A`;R++hMN;#3_}?$VVEo(=BK*h$rVi2>su4IiFuT|9(x<w&MG)cno^IYs^TL@I40l=$je~3*7)e&IrUYKqL%PLK<N|k2F5yNq*BwsgdB#Kmr00=o}5Fi}dwFb_yj=D!bo%Kgk~d=d<~6&Io_ulnmv=by5U{>)J&KMLYvOk>CaS5w?skQW$&5ju|J}BPkIUkUQr>vEKZiMeuXR7bt#YVuHT6Cl^Wz9|jW6dK+2ChXlkc!Iyt@*m*-8$&t3g#=u}`Luo{~u&``GW#HirZx}Dg&9~kv2ow;ycZ<lI+SyduVGfm`#_#v0#Hrv4cAXByQH#TmbzDT6R#9;D#RXR`wKBNaP#8=U94?DKPZqOuQufoXt|5$|jbAGqmWcI`X-5bY5GdUGbD6l<D93KQrkIl&t5misY^ktKl`d9Mv<DM~?{qpHeh&20at`FvY7W#B<fg|v%sZX+wasDf>p6lA^nCFX`^0+oL!w47+d)|W5S;&472-FW%|qbt@Ym&-gAl2;yo}-@0Xg6rAB)+Vv<C_rl{KB^;Ii3?FQlM-DAI?}d#E01+4@{mOYO=g7Zwc0F~;$LF<2UnnmAKD*ie{K;efVsGBh%nF%WJ2aM7WOgST#VzqK<K%_cdPvlOeEx`AP}KENn|(lQ&ymeOIMVaKj?QRBH=G_-kE9uJtq9zc}`j?O;RFpEtZ?O4H~R*J<!(Oj+7X;Y_QewW-Ff#1<<A7xEKtqKm8O}Kb?NS6#}Si;YR@h)ZBiK3SGg3#nSb2tx_bA8l!&Up7?qhIx{GmnEp-N<l;Bc-H{mbtnd4r07o=`|Hmhj#|0)0wV8s5^CCn9Soi`zYscT`VXWbxD9HMe$&orhZ^T1s71T&xP|aSMM}%Z%(bX)8T$NhnsU**OH6sMrT@Dx~Oj8+zz;UF<<}}TfzxMEDoS>?y<B=+kXRTYJy8Pr_>I|S|OAzVhRq70pKSX8;1xISXBoMMk7F#Fb1NrFiQq=R=kReOoo!VVDDubr+e?6|3%qaax>HJearE_(C^J|=a7ZhkoFF@Uj7d{gyG*ieE6iKQ0-_K;_VRHEuriN_ovP&KhNy+UVAG0sery4TPiYpj2$)@<3~E1H>J;Iy5n~<$K-wD5w^cEiUjSp;(M`0=kMN>F^jOT|NX)F-h&eOT*jauVUyCexv_{3m+G8Hng9n97=SQ*Q;k<s>|)mp#Iw$h-S79zey$^z9ycGk&h<w$s;IlQs8Sy7>5}_vOnTV-=e;JQ_2?pR#_T?uuU-hL6zem<gi@jo_uGKexW8HCc<MR{t$P<i%M>Jg#*Xfx<S=%VyuuX>36{<j6x(`nMzAH@UC6H6F2&w_K+CxE5Es<6@jOcvLvOZ!KNejyKCi*|B<j7Go7-tZuYH`4{bjUpM$6<gwIT^7wzI)@t=L0_BB*$*8<dR*RVwv~t-YmvRi{#|PL#b~QAXeD{fa1dBU}{K0l!D<=r|;vRgYB`%<@!Ry@%Z>wd-riVR2Zx0Rja(RV#cL6w30JD9TYRmytFs4vfcixFd{`OiUgjHV-8t0ptstVPHVjc}goe*sIqrgeshy9clJ8X*o)-O>L)XDX4B%XPS)J)TvCGX?Lj=e`y%1R2XY2<cj1pFj^%;Va{Y~<;i3+8OEIl&O>a_YD}EYgT#thm99y_;WdYFy<ITZah$D+Ek&!f0|9X?mV=CEdDj8EC@4ZeK(4L}#e2cJKAB7=^JFl4N0S0-0kOq4LCImM8~&n=<O{n%d7wNRvo1|t51Y+5hHq(O&B7?72ez+0Vz2ogJb$^l13IKev2e2!+U|Ui`^72)U$n6)sctl$9P53I-)y$Wk=@~R-bW9->manuW#c%zigV7v+Gf<bxY$Gx#hYq3^%zI3<y<l-<ANv8YbQoAWhOSK$&z^--ZVC<s%+A(>JWI7Q71xrXbuO&hQr~&?ztE7WV@}Ut`}@q^<hdv0L|8em?QN(&udRMs#eD)p|{9y;_xK!)Tch!kW2w8hRBOV2&D|&&{KW`rH-zwS8c!!Oh{xqW(hVJ`pf8WFj`mX`O2`U1vcSvY%UX8fo;BMqOGEmFf5d@lg`n|C#&F4A43M-tuF7fYx=<K)dz?O5VK0%YeEeA+lK=V!E*|SK?6m2JROZ1%}0k-2M>o6fdi$@sMMGFz1o1F1EVkiARv;7<l%TY8jRyW9e$*Nh*XP@g^1BoJgOoxhBDR|gun;^3?KjiA^<+22YEzA6@@>4FiBUFMZUc;vM4YlWAnZc05k{~NXDbpv05K0i)eWus0TD~gQ~WMdFYa~^5mavMH8S)521H3w8lEZ(O!ZxIXh_#&ub;q9I&X``N0nO&@1;(jHR717S)GSc)L40Al18P{<%H9&<`mb@IqD2I5rm_y3{Wzd~QM}-{7H>t5y<k*>=$gVePAKZ}gKCeM>4(W)kf(f00Ui9O8MD>s~Mkd(+3M`m80>e&O!QyC+O@f5XKmD#y2C`7v*OI}`mDE>oRo1mZro#5eX;%_>DNSgUj<n}eHqQHjJtO^14#&Eul}gdA2ibKxwVQCuI<pqU-(m`^ORTJ#x4G2<~ph25X}Rh2n*RBG(Y2aJ#|$Fze-xTV=^n%Ipmv{2So7@x~8`^#9$?cu!xvt=tmA0PM>IA^FG=2NKxC#8~dLjD`umyESH=vTuL)H@cVr<)U+?<&&`ky>k_hlqo}EEz6rQ9+8JPN76b*(~PMlM${TEZ4GJ1uz;rg!59_7rv}ttzqm}n3-;ZAOjy=LHZ6F>Q-{hUm;1ME9`0~(NnB*0q2j)DMUN-(8&ylvNWLc=tftW9ow|{o(S_~?F<b;uFD>od8ib1HIC^a$<TBJ)Lnj%*G$QxxFJ0#8&LDyno<#w3F5k#%?1CP@>dNU^O;gODpuzB`K)Z-W};l~a2`QaS|M-tk9qpMC0mKc%v>|)cBuX?YXzeX^EhNbQ$!*(-qLOYI`LRYlBYb9)Am$MFeE0%52e~rhxCX}%$X0#bzX=^+kYLQ5+f@H?&L{*<nDckA&z<i9guBGZ?F$%O2O89P>$ql8mfQNVMt*jSc1ZBWs8J@uRO&m$=AY~H-#0ezib3rBx{66Hjp;q`kc*>5iW_2R9PHPGAw^lYyoEAr~`0q_^E%D-S%q?ZNZVvCNHIl6k?y@-O%TcIf<+-F!@=q_dq-n3V`sbnh*;dL~K+jAW{nhJNv&yULn@U?~7`<=#r7R2=zu76xPsr4L?@R3k`*n)FDo6=erPME1d0rrPSoqbx2>eyNkF%WVC+f1_1-M;zJS@#*y!a7)uB?z{(7$INY=srM4mSm8V@Z*EmMWkeP%ey>nB40%)vIJ|LY!fSGRd1Go30F@p4BA&=71>ra!dbx*4W*r|zZ&z}tiXQeOUfBYTUOqEM5@%)G`b{Z=r-+2!#w!C(ib_2Wf(mE4(J56hyPQ_irU4vODkB1rZ`r=b=<JMJ{g0RhUc?l;*#ach*YPI;3cCHM^(K-aXgaQ<t1gZ_ZI8>pQ^b@MnnTai%Sdd`ns)PBrEAuhcWM_crLh{qGnY~^2i)*Lo3#=-ut2uMk?O0Am@TE<9t6VPc>Uv^ty$b5jFi(UOnOk7SBvQzw0O9o}aKV^nonCVbN#(+#++Y$!A{8>ASysFW0rn#>f}N%A?N7u*`&41@U){4kV?YJ!35hr!tuQ14c4Ed5gF{?GE>qeODV4D+hs-IkX9r>#a_-xvIG<-Jo1nPOhzNpjKy_C|__cgR%LZ3e-}G{d$T^H{4zj-g80-ZG%yKklY#SrwnkgssZvsQ(Jt)G&7uCSY|LQnK4g%#$*_gQYr`jH>`vL(-FviG3o=MZ6SFQX2r=)VE+D+=L>G%_WI%EM%osdO$yky@;aT|?u@Nb3agbUFT*DGl?(*m7dmRP^U?NRYDJ3JSm(2!2#3&%f(v>-djCFF97F^dfPJK~VU%JgpTxr`*~TO)?Z!*R>ZEw&sB#&A{1pI5r8XUEgZQkDh0Q6AMDYRs#d{McW}X2SmeLnoEM;NY@ccxw%%#S(A1x3iWvS+xJCGj0kB4yyjh$u}n{Q9E4fJ=8Z;SZn0O+?~yhnZ`+k_tFFAVNI1#eLB%-u47?14YYUcfi?z-tDvRjQ%tlHPT)*$*WGN9e4)ncuSEy?h6Pg5{8%ayf8CNeH#Zl_LI6sqEtOkp6`aTlRxO0A1rM%L4_5@zjJ~v-1A!A?zp^)~W$&X8P&&_dFo&<f#W@*aNKCozvR|Yur;9?f$unokd{A5of=`zyR#Y#N%(p>coAOve(F;yvv&f=EQtFG!3SSJk#J{emnt!Pc?`i%&3gO-cK1lvwAXv9#c-MSTI)>S11uYbN+`&QNSC#MH+uBG+A*|%WavPJ``Nn926?m~2Bvh0IRX5Feq4@yt1D4xj4J|im3waTeVMa5uAzQUxXe|<NyQBdq0-FGKIS#6=Dn@=p^8X*8S+$rB!nVOx&GeIfLWU0NWv*4`C553RmoLy|XGH}}tn?@iA7yDUHXCy-u!a+6#_J^PYO0n*skCQh&;~eBY7U@OQYM%9&f9_{hE~$s_nEmb<=M39W-57D<DZ5`3DOF26ysLvj}FXVv8cIQeqU=^mDXlYO<gjx&J-m!J!4G$Y^|-EGSc7<XW%*32OaOL{r}&kzpYDIE<3fBY&!mo@VdSt$no`?vpmnSn(}}jYe_TSnmF~Z*7W!nSogi2kmS*iE>og1Bvye_>>elRFk8}Zq9Ub~i69P>6qPAHe+kC%UfMB?GQA6B+gkH)(Ojun21@Dd_S@ab3gE0=3sCjeeO65PAS&=_sgU*keyL0oQ@Vv|J#wEM4(Y6)13b1Z(0ke3aq&e70z0l|8A~zTpP0XvhrA#N!%`XrQ3tAfTRyNm2~ru#7vd1pf0RN=5N{;l$SOixzWzR6g0VjMrJ!NP*f4Yeu4w+p=D&PXJa6>jGE&r$5&{3q5W>40N2_BeXmpI;k#7OH?aU1k0+z#O?Nhh~z&}Ex?uCf^V9^A1bcybt%MGH21Mvj=DSi(Xx%L>zB*2_L(s_r~m4`DK|EOS!V|Akfsw+|L>M>w{0^0w4cz-@EPbK$&2{#%Z*kRIU{68!=N%V-}vdHClumyls_-0{^k|AuwBGSyx&UJ+9MAFVlcmj(Ue(A}r;>U9xrjy0a_0e~so-Iv|r%dsCRG+_gB=gMVn``1cCCG^~vz!sPUW{Bdl;&iOZ3I(QJJfxIkn#Bf2l5!MtNOFGy!<4mIb5z*(ulDMXL|A6lQ+BrF4`-)_(T|q%R3#Nyf_1Ubl68X;RF9AqkN%wUgGwHxDSPBgxM+)n7oL?h?KQz7S`NreD&Jw<65;kzWrQ=ld^8NN?<Aom=6WhFX-_x=^aAUc3g2)hS+MjpMgAC$KozED43(CpyO<scAaC0Yes9=^HEphLRt*GqfxKP3rVSJkvwU0$))gihNqfu7}Q2&KM8<NiL!8@R?{*+fbWCLLqV}US-(t{4i~IJu@Ws8L*^)|yz3!RnSVZ<;ZU%O2bD@>q~+HNS9jV13qy)0#3!{Hws3AOD70nTPG9E4HR4LCa21NJM-LAUn`t|2T+Ba+fE)H>Jbt>HjwG!wPpFg2r{33VPdVA{)7|>r@hU+2R)544uU?IxOOw_D5Q87p*qNw&4lKmrKpyoFQaDJ8MeSVy8)8rsB&<a7T(A@HG(Z}m7WV+tA84#W3ifhPTu&*VE=bU95&PRL*4N}`K93~=l`k<y=%u15+Zz#T<9e|U*61q_7m~XTN?-iL0>7cjz{nV&{9RbC)NctS!!!4zV>t-`2d&K%pMl_*?wgQ-4e&r!N-H9aqX&($R)^^G!R6d*<|6MASWxjv9yK69ABjYyYkz_LA)%{b8hG;6d+Vwlbnq_51oCn{MNwt&2}-?XjV5L+kq^8Fyxjl#_xx+D_kgVPJ)~~CbS}7?Cd|Su0%I0jH2*=7>hoyvSE$wcx_1V{u-psL78WtIMWFXj8J?Sd4v;a2fa7?!>z9PUQC)r996cw4Z%)Y(0hM{DhyXkp0!~Jn%Qv89p0oZ*bH;E48N_<vQ1VVlaa$j?+7D+fnXgwZW+YBeZ;A7a99m?y{2_@_yy+_-FO@P7PMcKF-?%A?v$dIcx^Ggm6B}(!$IYOyPa3R4ejsK0eY(K}U5Nf%W-1wqJ`aN18quMb|EqM|OzV&#Yz(o|^d@{>TFR0FRu3Hj;{Ncjy=r2W&}q$dq?}p`l~pZRc2N0AJ*mChW*F)piKDBt&yawswJpEz!p>7UKsUHRg#Ccn$M)8gkFumqud+iB0?*N>?7XUuSJHB<w%~7-Zdpm;Wh}H)>FcKaX6Q0;6+g3`48B1&A|Q$i*42ZIZ;|}gq)xn|810<ZZIHXLG^upgQ+HG*4b+tDRU_m+qkWeV<H)c{RAnt`dQx1EbbcxFnN1Mv!|N`|381>kEHQ~GMyh4!fqG#9{Ix_q!@somAAoYfl^$}@k&VSEKElZV+9wc4t!b<dWgDu!$~7jMSS4p+G)^C1)i=^VN+p9+=(}*Xm-?LW{Z3q|-;T|u;Wd&fF#&A<p_1@hTqUMQI?%Y6FIh`f2d=f}a+E^y6^F%q?(*nt1-8O6hmlhnhW+;<xLm%trqhWNF-=}=1fA5LM=*LxD;H!nG+~_i;!uedb7ABBk7tGvV;CjH<U@cV9O&xNSD54dsWRNOkZH@X{pi0>EB$N2Mz-QVgXJ$+FJO~)z3~E;J~cV;qg6A5ccGxfnyMeJ4bx>zGn`e-`Ow(Ah1pC9Xg2P7Z=Ffwysx?e{u5-GR9zVgDz`kmn4DkJ75nkGUJ;<{Os4oC(7g6-xPDt99u+>tzo#kSCyl|_UK$dl!17MAauUMC?(WtD+y+NTT~A7bQtc6DS^{!|my{&zl9KqSKn`@dsPtXV^+&siu9`FE4)g%htVK*<&|E(mrzBPOZgE<f9L!?Kstk}kfIS#9)p#(~<b^ovA)eGy73i8Mh_x&+kK|>@9z28Q&&22IviqC$CHWpa1;yo$RN6s6P&?s{s>=WiO|6()cPOol;l=>$+@+b_#j9=J+{Dfks}|j=*4<BJ#-p_ch%5CDokoRGx;Gn*U2NoydVs^aR`xZgOzEs2!?VLd2}7eqFE{8KihpgL4o6jVIGSUAN&U{@AXTTRbO?hYJsuAA9`asbUS$vY2I_}t=<_}a$5P%Cb4l4ErmQb{e(|g}SWKTGlV&gxwz-9FvaJzGD+jxaq&cis<Dw#q|01i$Znt^lqaTAj@xHY~x*C(QS5=)U<u4RSTWTCjPCxO`_=JmWCUQN1qU0nfGOR894@Cf^sXgd>H)YaqUB`#mV+8D+;4tx8`S)3Oz}Em#^j<!f3x8fWZ^nhhUUXTmNd#Zxh)9YQg;$v<yyY>$=I6x$dPejqRXmV1z10j=hIHsb4UKo0=k-2DK}EvMZ%n`W*-cLWl<$#MNNScOHJD`7UUVsjq=U*Eb{;*irSJXHm}@cV!OiCzuTE{D!HCg)2J-Ns&LWwuop?M*R$dTNR&~NZ{e#FojhU0<`w%Fkvfn`rVyfv#6=9HB4?M0NBYhwZa9NKaZ@#r#1i3bsl)kItY6XTJ{HLi)rKLpye-)&~l~<YBCu|>ObE2rnuUrr5hvN^@u66B^VTws;RO3kR^nSfTGUm^dOpg7jBxplDRihy)9ku7;H7AZOXJ*2t<<AF{^Tao7>*+$^Gg^9Yl<_5be&|CXxu-%_MIIOpz$AVD!4Fq1>whJ$VpH3@jU-uww^gTDOJk~3GQ}zvSVpL#K|~Y{^^4T;4`h!{S(sphFp`{ETuv!X5UTu3OVRWpwHDKXJgPy{mGpLyHxKe^z?+%W+4#PJB4S03I@Wpa2FiVP-L8!)Gm98wBgQ{%LvM{K6nbHRjD#X^LP`7NcVYs$im+@aB=TP^07A6tm#Yn!Dd6xAmum{SkA;#*|5AQCYZ`17gtPSax?YZch7v3(0`dS<Y_pBm^c%jn7@^e>B(W%BPRR)Ljj$3YqzU`{aLy41x8)+3%taRm5`>v3nyglwE;jujGm-1Uidi*Mq1mc<5mTk^IafCo_0cj}=|jvp^A=S1wN(1&-#000Ut;wzCV0O3%r^*s*?^j4v};>ef!~rxT@pV-V##?%+g33GEp2b!<HegcPle~k*ty$5L1j}Q{w!d9<_v{p@|2(Kj);@H*6nL^AizCI?hPx?eT>6{WrQF6{T|im+@StgFMnKUBR0{%Xn#A`do<_k@}JE49sOu_#$$?T5&~$ZqoV`VK>T}r>t$I_Sn~z^+7?L>dUXf*U3V1Sm6gw@qhh1(B;SvqTDE*cqb{n*KH*0l3oR>C+$Kv-5vsue<I!PCeKLP|<dWcn@@NC@<}x<<?0!_Ed0HJpWT2UFx2qo(!2ZkqtQv0~^{s$c-GL<NQ5E>f=gB3a?Eo-CEr9BPq`aX@smtJqo4cm1KXdeTwXp~A|0#mZ+cz2c)8o(EU}F69PuAMAXz3HFCX3DeojngF4mt4M1J>VTsGd!Om3)bJpg^P9eUzGh_>-JZx||H+{0>)8_SPTVloBN*PKK7?L}^;~R}%zUiU?u`)ubd4PG>;Gvm!{%9JZ1^1TGo}t?+V}w%c(aRQ;eWhI3{6h#Ox1p`DYxkvLJ>LQOHh1Zf2wfc0;H7N3hYh+I@}jj~e@F|lm+pDAB-#p-FhQOWpuO|*%gfv1K*JN^(IYFQ#8<Cl8XB~l(aBiu>z3sIOd&2X^?Svr~J@hV~H16_PVu&&z~B`#hV3JDQTZ+#d}lNp)u!HuUu^TFKk9aiuHTt!gGULxT>pluMZkaP@XpS3)xpSwaje85X@FQ48<DyHtOp!O6i0V$L8dCnAi+Ey)j%5g#DMyeSwSW-+>cWcuLt7JLhK=OFZLd>&$)CC~Z+;GJy%A%14i4VfZ-G*^G5P<*C$jzum{Q{8+GE4)e`0E~#nwsumLc-N%xz5(lr6J^U7J09vARP&&`m*Z97H8le(+#*#YusU*m+*f;v<h{{z#;98K#;+|(q;S#TG8tsLqBq()rEPJex#(ZtJ5eEh$*^t<5e`bMFPZ=sNz-8q9LwuYk-mrLRz|K04z3DSNT@y<QeN9$AQpFHGPv75moYO@_3qX5mzU{Ga(hm8iUCI|Es2Rd{sI#>FM^QqL;Pk^QWtVYIsWe-o*?7eOj#i-Q7rEJy63Gq6Nlr1(}Hr(_2H!LJ}zRwt15Oo^7d#z>Ooqf&?L8k#M_F{uYdbu>3Cw=SZcxTWWrs_UM|e^OjB3x;Z0|Xy(#^jB2L1skvM0kTj!MPl;Fi0GfQ6K1ol2wD&AWa!&1t04STll!wj;QXFR^*ZB|owdz{m()EJ7gpcI=VP%e=&k+pai1ZSPH8G%BSgRe4Yr6g)_ez1Dv|oSc-k68Qa<;K@Yp+}G-t+~1VU-X{(FE^VJxXemfs`}4LEWVuvK9JwV|;Vcnt=9L5FfQpl(x?0dD9B`7aPa$yrQeFC0pLU2KmZgtJXSO;E<;59}^X8ZcUQJf{Q3u>;_imh5507=U4Uja>UKIrekp>Se)^8M70fk4;H_i>d<2i%di~Fi*Hwy_iUVde8S+(EZ7663=McX_ut0zp5(P6kp$hg(nE;CRm2^Ts3K`%2FvYEspOr8bPw-mTQYlBtb_Sa>>q?lKljjmRMUQ-Q!I8_*d8D^nP|ngEW=q*QMyPr!0R}Y^^+=7RzxXxL{e8Xir58=DKo+0u!mK0Q#1=eU^{4271}(VbbnaYThnvrL&+1dV>Ea+SXW)!quAhW6po<IT$%vUe%((Lk6%N=k0xRZW+Bc%o2~pnJd<D$P>RY>_1K7lAx&yfxcxFimN%9BDFIUkVXp^da1EyxL<ibZ4&Fit%VugjpS>}d<CaCt!+~mnn!OX>LNl1AXHRTNHbJId*QV7(u`@*L?2U@n)DDPQ<9P*0yq{mb<+^!2)I@?1&xZvDrr{%vOsRqOQoEi??;z>C^O1P3A}!pPwZM5r6O(T)fJd8bsVO8AV-d~tH_ajFA~D#Hnb=Gr9dgM+3V!e%DUrhqS^Q)C$}Y+N2@VN3YX%aN#{X6J(!jA;2i%wryCprI5DpO+m7S$g;(q>?k1@h%M7+L1-N*^@LduVe^UP<{I`z}gg*~bcVNW-FOq_z}v~B|PF`?-Xgl4froya65?ZG@DjwN8BMc0|%7ATj}fpHj?UtT{u5s0tD*B+|<A$5>SW~vNIM(7H|LiLn^#WywWngP1#SRaa|LRHvf`56+`vsAo<|2`c^*7?4_!8Z%S9tr<N;frN5mWk@4*97-Pw&}(i?9rRBuLsRX0+5P$1!Mqs-p4uE!_3t`m@C8$iG|v^oJxXH#eTxar}PRK56#aLjhv9H3dyZe4`i%ztXl*Cp|KE1l-Tf`hsh;NZkmx|Z$>Jf(AzV#N+M;CB>8h@U$N2FQjh69g9Mt8a)95UG0ZMmgKl<hnqzV`Im68+teSG5TRl=YX4fgqiu3J43vB~?g&h_zDWXxCTs&DsOvMZCRn|JF%o6_r^v#(ig{N>B)G8`EV6USKOvRWEL2GN0ZOJ6VFe^oBeCe`vQ8~V~ITXFwmJ|F|+{(-T?_6z@dGKa^6GF)Q{!D@`yz_(BU}YW@+d?b<ruuT!W(SpNGr>IczgV)nmrkTc6BQ(|zbzgK^)i%xNNSf33Y`TjxJ6?r4XMg|HmC*BXS<Sw1kpXj2Wq@D5aCvg_Ui~)7ZdU4{A!|TkyAXwD8`4>DU^QXo&(M7i=v>67$gC*uP3CT#c0bAu!VBsLL1P}C_73H_~cX^*gI*cF-U@{x>%gvk0|OhRw`zmQOxh6I{^rHqOX}5AuRxHtLc6DDS}`(+@c)7{ZGo`HErcxOL+$(y`K0-W9Shq-GPMi)Den;PB8H$3C9>vRHYm5!2W14`3jLjGg^oLf6v*twl<wdVEAIK3h^3nL~8{9dSggNi?=QF-s!Z+4|L>UA*72ruoO>HSR|Fw^vr`T{WkZykenk7N{mdb>XI3m(6EHzCBKa#z(xFS^yv2VJz9a&-JIXj{duV>t<im=QBB~l3mQC^1>m6LPJ}fEqDty4EPr=h4%5Z6sg_|VaoTKv!<`?~xD7^@H1qkumns90ESEowNknYvM&yEi{wb26Cf6oy2$iNnU<?l3SpFtJJ@-P7X24<a)?c?>;eN3gOHEpia1TD9-LXZ}h|5kVuw#Us!Y#czUM>`GEuT{8dc<J&EAZcZ!7IEiz$qc*nFDT=y~t0HrDvwa{cyHJMPLGTb+lvw?YCfUuFcfCv~N2d(+eKym9vU9;U*9lxus$oG0yiG=Dg+ET9)d2WssK?mXu)Aps&j?<e1t}*V+221Q%QTFSk)i(%Cucp=D78r=&^)#TU;^y+{fQafgGt4EhTzdp+U!&#mbK^*vr!O{f9dd*I1l8yXgz-N=;O@bNm(Nt&T(lpSC6J}dQ*F6wXq8vhK(Drq-8KjN_PP`uHk7+(Z2rSVO^(N*dQwBP;@n8x5H37!BQc6q-#Mx})b6J5@$g7z|O8{h~p;x~v7P<6Pn)=BtSlm93FyMh-43>D!S?0v$AqAaX|#Nr#)Kp_`SRURgqK1x%|=VWV-z*MFkniVE<#BS_V?#3Xi0ue)PKZm-p{y#q40Nu7=M)(8+Q>Hca<h~h6^PFNdfhpv%rX2I6`!CKmW6I2orwm@w`dE|$D#lLVBXj`+RLW5O!_B~*J3|AGll){R)O-*PSTJ8x7PpiK+Y-5upj&sGN33*)%v7pQcm?YaStbW3BpeCWB#gDT=(JK9u&JV2y$b$C(m+Ge$`(5L(aKCjL{w3vHC$^~lGSC6Wd4Dc=R;4FX#j1((#+H{qYt{E3Y?a~3)Cb1e2rE>BFev^){<@-<;3~g_n|mB(QUjtG1ustv5O%<Y7}<_;h?Mvz+AS(<1RFXD<s%I7^=fwj{tI!lqpoH@T^P`uFFRZ;-u0Se8)`~VY^+5nje&EuiOA|Sd;q$$-vWSO6AsI%glmH&`)F=_VvOD`fIy#>m503F+EO`1XyuAUIjp^EMZDcfhISGrYSzZ=bkMpr2WTlIfv^ocTPwGmhKgsWA4+ii(69_7H?>4gg$+n0~3isH7r*k!u`)TK$oxr(c&OqJ}e_1@*^Zhwg`21mgbt>nj|S{Q}JvOr=g9}G?ll65A_j3Tam{Uq(?K_a6&A+OjWS_f}ZUk(AKk5*Oog|)*7X5b3b3{sb&_-0f_{jQ8h-Wybh@U8n|?Z#DX@mR~!+ds@^D6LThVG5Ur9<291F3a|<)*dy|0&K71FU<Z>3>L1vv|6#9KkJ1ELeimVmxkqr3y2Ga6Z1HE@A>tlQqJr!KNloF#lE|n7RGHT;u&7KGLmD4|oAQwcZqSZ(=Z0dN=s(a`(;uI}%#sOxSdvhJr*!+Zx_(2oP<D_3{5KCB}#Sc4ed^E`iiDKg#eboL`P)BuOfzd0%l^jRGxT4!qR{{dA<RWBgKOKQEfx5bepz;&UbrZZ8v}S{gZ4r{)L)Aq+b)@kHX|0*MRB$SaAVP^5%|hmB;aX=y-qC0$q-PRdb(ZYdza^GnnbP<FP4d<V5raA`eqzee!{vHFKNhs>HmsEZ0{YYgf4K&KLl4JdPR^AiPmEj|s|t$K>=DFxTg|N!)CtW?&T?9ZDqDR{@>7`(Ro1S+5h6pd!Qv~{N(cRKZ_um?OJ#`Hum-j{^o&U^RMNTL6`e_fdqhB~;Qd3tDBd7==8{Mh;|;+ea_m6CDz}F8j^SWox&pw|0X(;!#bZO&q#J1aV{4w;L<zS9A+<jsiO8B1$1<*rinZ%BSewX7^?|69JxU*x)FcDT=z~;co;ejqGKP}mQ|nZZBgRIC|JEcpG~wQ3J}Kz%dfQmHy>OqHu>W08H7o+7BXI<kOdo&)sob7`Dsu*~`hHdscp`~%$T~IL=}7!M39l3%!@KneB8P4vt}-LBG{(pVv|VlO*!aOvy%1CY=<8+XbJ}g`+tmo9qZnSFsHViyU<9xyS3+MD89=6BS45@KiI?L9_8B)REG#dSbdRP4JsP{MB~#OijqcCTZ@^-o-WOo<LeM#wfb+RRgW?m4s0EDR6Yul(^=%XUHk3Tz<@$CrHqE-#XIrGV5uA(7-MNq`q)x60trRwsFatVT)o$m$_Kz!dyjrk1OaZM#jgc3xC`E4x4y%E1hW?=WE}_qQ9oUpbbjCNHm4(FvJRfl4e><n0LvAvK5_nLlLXU(|t~W$S<X{ls7|@U5S*x)`{!0X(1qc+URQ2f+&%vx~(?_KU%|_X6>|w<6tV=P{DZ;5(4J!7E?Vo7skYMV>9hUr7;yR}Ug94uNmc}M2q_qljcX~M6JtxAQP{M;ASI`@TSc;(N@B{ca`_Y42RF6=&-z8^J;{u}~lJWFRmdA0%9__6?SpjLT|L}kGhubprgIF+~@;J^C2n>%v=b~^Ws11Q!KWD;hQ-rET*##f|s_jC-1)ni77QuyF?Bu;U08Yc&Y5DYurq{@R)?uZQGQY9d*)sj<?%B^oh-2G#VIETGq#PIlc~Hv$9d}-G*C~vj0TcZ4f<%DvMVBBNK;RSk3Y_LqiA#;Y<{|s2TM}EtDJjz-^~w}4L$1s2?DG=I$?YkFsmW!Ha3lBl?&BYsT$4l|ktlJvOr??%OVAQtj=vZ>q}R_Nw$gvFV0DT&LlHy6uHVhR1A6d3gsw(~W8KN^L3Ha==8Qd>Tjp{h0V6EIODW0J;~=gItH{F3=h!O3?y?e7IsG9ag_?D;S{<7*&&>)H^_HH%g~>JoIy>pYsK%owB&qTNC?z|tHHx}C&sa_XS~gyYZeol?$0SR8Fwc#eU=<X}>*PJ9VO%Jcc?sbqmyj|6ZTJWmgAs_s-F`*7%Ac9|L~9-Dqq7@jiG-i_W%kbdZ~7HqK-X*S5YrKumJ~25u*9I>&+d%;S~OjM7_^1@@HDF%wc*n1QGqa7&46A3&s3HpwqEkJRa9lX!^AWepN=Kn<s-Cz2I2%3fN|=&{{8*&pTRbKQlUw`9-h%VN&hy}C=mYC<@vn;E1AKF?)-|-&l#<MlBepS&L2D#qDM`j_S&|;$Sxy)U^=I2((H=6R^_JUq{*#6o?P2kXkcz*rOkZ96r{YJjySlM<J&;nV>TX{J6SW&=85Z#n-x>wa9|g0Cs;X$WFtft1Fd@3;paypZ>35W|C94!6JL!NnQ@_)#x1Jrp^Mj`R!d}TqbIk!<31On8=>t@t|S?d;I$N-LJJ`+g)k-ltTR7m$A6_<x66=$C0p>i>DP4d20`Xi<c1fhvkP?L6l^t?=QGJ0EV2ZB9H_B4e~xJqgl?HqrBw+GzL{gRZkTU^5{oj~{|M)_y|7}(pNxOz`?}1j8JY)P<6s2E;$&!xZZ@*5JhsFsa)7}g&d?)ubFfPFhSnQ^yi_Yufui-mAdTJZLk{33GfO7|R(<u)6P@7uO{*_6;3LT7*#!FDW;hrQjXk=U1FN#=1moBhky;1lmzuD+FV!m3PCHSRq$%I<7(;VecS248b<R5=)5oF(zhvE=7c)c5$y~^UUk?6vhXl<5OdH5)GD0k7>blP~@4a!&jyg!T&{$Z7m_f^08fqK`X}T{Ew}#2JR#n?1V-8}Ct`;=V8sUBY<bfgt3Zv*|*x2h7YUhWNAH<VPwFz@QY3*>!%~GvYZDvbKVVkryEv(-GreM@Xfthx%mG=phwMS-~=4D#qXCyjz?RjM$B}a0yt~;J>na;?PgOpVgM@pdMM&k(3-hNDe>ZTJ&arpU8IWJ;Z$>Ba>{t?4~z1kNvT!esIqArwv3A<B!W`Q-D-S@2QjgDp4y<#)!G#bp2?!mMZ%|YpBsH6c{Ax<6w$ilAYBzg;GJ>A$Z2RUi>LUlG|=(uh!F#~-auFP<+3l2n<`f$JlrqZNfRyerdreSz`nH3^2GH>Ln|IF))1GxWrYhC*BKf*eN)LNe!7=9kEqanf&cd+QlmPYHRQqM+@rA0=cV(4m#BwcoEiT6ljc%E8>BY-0KR<@L|)w{EEMPmi_X9N$F_h9W#azc~a<8=cP+Zm#D!}1*;E>e_+wm!)wdrV>NrT+sSvV-WgKKQ6(k=j}b946r3aWed4V_l}?UfSPi+bn=|IOJL9LXU|)1x7;z3s}Hj&{BRc=v8|7IymB3?h0OLV3r$*#zbp>7x{T?rAj?>zX-Xx42uliP0iSpZ&x;I?~(oS8}Ecz)&XRvE9fG-ALajog7augolJule?*vjp@X>WI8X-C@bhvqXg?@EwR&$a=Ov{0y><|g>+Ghdqqc3LgCC}nzg9>WLvFOurQgb-{Y8VHmr_Y*q_pa{)~a)k6s*(QhOHbm$znMAqYjho+Sp>`1+|BNmCa2qgNFYKS_B17!e%e^83CBDQ<E?}JxZ-)#|w=6i77%r6)c*{mAPrO6O1Cn$(haXAlN`S5-`narax}Aj;piHbk|Ye-o-;q`P@pXrTkhuiwdDv)txyRPTIY|#ISL#o{br;C3o3AP?T~SG+T&#YI7sM;j@LmlsJ18Krnaj$1C8@ZQQrSu`ykIeS%?GdWL6EKqWg$^zg#OB$TtkqVu3423IKG2(c2F^exqO+K1PJ$>xRKa-)voPx{Zl=YEY$eX#-u0+-z925flzUsPw@kPK-)FRr6_i+j<B+K8~$s{2!-gsoISq@YC<Z7rysQ%=gRm#+LoB3Tml{I&5JPj0Wrb|CEE(+p6|pSzx{otm1Qnsy(M?=tw>sBU$*93O4@pS&=rkUk_vE>Nf=$4{v$UdL*T5-a>U5VPJ?3S;AN-)uYKwJivf)~wsexxqeUjplVh+}O)Kw{7oan}Axju`-TZ_u}OhD&q1g%PVS{Q!7~eIbwtkwVSg;W`1<|mblUrPaJlCC;)efMnk&#4nZI$ul1@J>iBA|Q=aA=W}b;Xgz7RBaL!I~4i;nZ5Up*g<PD+8_3N)HE@fYU$9%+HUjV-g?;lf}xc^}ePlo&-O#IhY7^u>_&|`=UeJ{p95u6_hY6ulHb-GuX0%KfS>O;L)_?!2(c06h5!LcFDh$4uvt%293!%2M?ivILh3!2=Ll(ID@iXC^*V&!JV?kY&Qmq)L!@L*yslS}BT&!iUqTnAt!B;bfSaxzG{3&G0g!7KF>XzE)=5Lt4?<g7mfU(~#r>KQJb8u=bsbSo(WXAy@GD~&3%_FNG$z&)SHt*YVIaxDxaFC8LuH(|?aGkh`JH`=#4Cx!~~*$;wyG$fI66jNgl-DiKYmKx{aF}zYcArSv05<IjAeCYgY%M?;#4p_D>Vu3HiZm`ByB&PlG<1~Y0X?)0&<IJdTNX`_hc0et_=fty+Am;{jf{Ap#xXouxF@y0Z&*F=N4_(NxQMeq8AKtDnyW%-<Sp9i(?~g2yS2T+%z1@JZd)8^%QoB9|)rGxCcGe<^JpjONA=1_#q&$;oNxGgDypm{4cJ9^G*QeTJc~M_TvqIM1E>pREf#wP-+!QAh@0tc7=$+cl@|T?}$6{c@9%uoEX$%*N7u#i!m(z^=2t@6cziW5wy1Wmh%u!D?=5Hm|y}#e_Cmx?Y$_oUPp3?=XQHbV&E;5WE8f^?ZR;!~{5@5W9crXMlBP$#v%*Gq@0<aPz0{9|mhWVI$fcRz=jPNN>qhtJ;sH)0`7JF%SI0w2jNV^cJ5%DdznhvPHhIQ%Ui|_mY%gbPg=QHhj!rmESkFBxafyd0`NGuK9^CJt)z0iq<_3fm6eW+%C=S#qpKAXZ=SMWGwR@ulWJ+&!d1P7MMJApM9`0HoF5zwBovJ{mAO*h_+ykooDsv%IeSn4fS85Qtd8fkWu3nkLeCuCo9J3ZxB=a2RSWIz*ADP#$Pj_R_}^xCsfQ1nj|(98yTR>psFk{bJk7rWzs82EIppq@1E%35T22Fn&W26r6{=iu7|qx^~3)j~@-or8y)3Zk&Bc(kf5mcCq+`+)5i!n%N=yJOdKTZ!O-PsQraMcb+-bKWw~YLNJ;IiBqQl|QIS?MnT2%HUnG5Ortm0{H)aU>G&qZzT$rew~it$M59pnpU+&CX)}IS4Ap{ve9s;)?r|lo-3cY$CZ~y8<~MzCH4osF9KVPGkdja#M$<eoa_dh{{!Mg;~GB~7mY#fpbysHOd2B^A%2$1wCx~`@f~imeIVT_{D;j;ZlM<SQm6=Uzj5z+9e0+<GuKFH{74D~InN`Jn1P_Ui~a<olN<J*mErcAb+ID}qOud^nC~kmmAtuf;E4&=qq*Q#g63?yuw)&U`ggA5D2#ybon{$BH5QrXLwVH$dyK#Im}!c6GKMcy!MAHduySS-oMGur1WI)R#`ucBYvo$!Rb$p2MH-lz`pFO=1-3Yvyl|RJ{n>JR_`Jx?J0XpNPBVZOEU*xoMUga-L-_L+ibZoP=w^S4TJeh|K$H*797#htc`Gd%1dg;nd^QG|k(E!i815$OnZobK@S4T^VeL!>s}n0PT45IUk!Nj0bRL|vrQUFuW<~i`oAIWnO$6k~gPzB9|AYjZoG?_`6(AEK62wU_5aQ1#MvLSc*oMh2Xz?U^8x%(P1O2nUv8Jjb^h2h=jUiO;k^QJjjsZ4?e-!eUn^0O0yuojA2C8h8EYDIpZ|I$(nM;OWtn2e1OtbA)nqJg8`S~CLz)W<~w8x}E*xC;*4j%hXAwin~930sIE}I;VY*yueNrhcinxPZvqqD1;YV@cSC1xN~Zc?Q3_t|Bn!rFn(68*!>#u+S%axz6O$JLK6mu0JWbdUB2vGA8LjF@8L&l%&RAJxaUMF(|>ghF#FiJ)81w#{bep07PA0hpnOWKT57;PIo^xo3JuQ(#SOCMMPbrz;HdR}H}C24g-!pEK_k;4mis0aXn6fqYcPx!2RZh;(_~qy-ndZtLEfPNO$q<*3*HVN{GoOzlpOhuueFg8SNBMN6%KfVLRqjVSzLP)jq(Aw;HsVrt(VEfWZ$7JcwSbiXT?gJW0eshSO!YgcRlP5X@9>^A`c%mdc!wCj;pM!+zlAd84=v;K*|+4{S#!$hVqHDHdFydVzsx>XKl?Y0BMDIT4f#1m_gT&+?c5wJ>9iD9ML`rtM3YCUSQd~e8T%^2J3=N8p-l`|U~sd`nTqjDf8*zJK?VKw}Neh0pYE}az<Rd0hF5FT8>+LjNf#Hi_&E~&Fl1@EB;xkLo<6#O$EpjFFao)sN%Emn~huGr&H64mT?$E{TZ*H@}Y1G=Lp$Em#=(4@kKp(;`x4!ybySYGG)>7c(!?aLp9=`}=vN&QN3tottxcPwfL<euyfvB3sI&K+Zt!w5kr)gs3rs@)0s5d{_hb}$-b6>ewCQA5>ZBgKLg_!8PlAEIK`>+L<AJUe%Q)ry7lb6*2?7q|^8Z2W-#CgD)>!rFbTeyFS?ZJR$(;P;fN{<rEnSyuIUb-hXdtBiF`IJ%Q_m)=3Fw%E-qpqvj1afBz|H~b0G#eno{@fPpghjszVK>uFNz>Le;V;`o}2>uOkQO-#kB|>62$B`GhGP0gYQ1A<_t(;n_j+O+}mz+<c29Z{tjct0z!m~<3RI(_83_V;VCsV#~qw&n#gLjz3<+z+gCRHJr5C?3hJ`2rh>vjf76A}|bWmjet+cFC@Tm#-X$00HbyW#-=-pot)9JN5Oc0t{M0{4GGNLKKTpmcd*6i}o;R^4bLh}|t)4S`mi^=;$_dw1&Ej{HI~9sG(&9c#z`+Ig~*4|t!<pJ5}!HY_}%g-_#}5iQ@lK-YysF99`jbCCf2kdXhNv;Qsw!JOOr+w(5ir;*UD&14+U4h?;pw6zhkmq<%Ang~(ME30-Gdr5cilZlg!t0UZ$6G^Rk%*$DK*MF)eW@4FJuT^5H{K~}wcP-R^`aP0ac4^l3HmQ03E*M(s-5Nj)n^6y+ZA_VPr`B+5a4mD36>$63HPx*0N3*`%LI%mfBflP$xs5@wlS~Sw+&|~O?q*R(HUW$v&WArJ{L%F-Z$#i2JjGxc!7uU-W6;sV!+!=K9#pNcRTQfX4#C7D?Me6GZ0W%-Jw)(1Q7nXtkG<mNd+Vk`S=>xJuStgxKZ#aU@lM&lr`tn@@$0K8ASb*gL4U+NtfJ9=oJqRlRrtd&*q$Rahj(*&^`kDtLLj7xNvdb=r}3m|(dT%qD`H$v*4j!F?n0)J;Xdj-{vs~)=f8(@vcEW%PO_Y);_8v@t7GA`i{MP|QfLUX3C*=CVP{A}5l7ABurV(S3crq#-J3X#66=Z#3Z^5PC?|)(9|G2lKd^o;wQ3n5EsMf0W$e?qb#HEKqf|(R_7T@vebAaO#yTjazJk!sbKeM6t8Q6<8z;^VD8l&IHQNz-9)<sTEwlZyF<a(-lfD#e4ZQ=q``2&6w^RITr2_o7)wcSoNQm9(TiwABmlNkM{ZGYW;qie1q<9t*6PQe}mq<V(3ZTnEKxf+@%w)nKw3x6J+DDvW{?sP!hD__kR`VPrNckEBU*y@}$z5<zUEtMd0p|gNe}LPk&2khD7Fvm(F)z}54StH6Jcx?|ML7xt&j)UjB*dG<c!|z(7H31F`yzOOfy)PzWExiv>f<#h4Jy#QE*$lqvL?YD+djA$$6w~C+F04`x^R#c<QZ(8=F;0^yeKa0I~qIY0$;icq{g@*O4-&TSegRsI$W{dZer3ESx;u{EY6E-n9{#xbS{k&_``X;Q~jyt*pny8|DC@69$ks^PBIx9fQ3-A8cca+2Z$|EvmSH~ND*<n{39N74nUi7O@x}R!P`aQb}K=N@aHRUtEK}mO8d+IuI*M9yAwz>%rUoeti;?7L8Ucxx4ltFfpvjRPDZmY^YgXAP_)`&)QRj-wYmY7a9!8DVOHWqjOjjLb^5g^I#Z_J4OHEUMx<3T7mrH++#=7(W&?TXVN0CcgS-J}cZ9}D`F77yk(Jv5Q5%C^=vcL`81<KBrB{Zmj2b;nE!0?HzgPn)xRPU-_iTZ5OtMp6rY5Ym2Z|kRrSeUn9?b3pEwjv@;O~@C$p%5NyS?Z51Pb(uryxzj=N(uz_KGqFK^fEjyPt*QuTi#jzYQ@z@d*ueZXJEB0CgR`YZkK2@Ii!dMwtcN>u<k-DNk0XNoQuOq<S|wq!puC)sEmK%N8^M|5j@L1~^>I%LPL)ZNB8AIN#$)$?RrXn6POWeg-1nzSEVEx!?DIHCiEPYlU9N=|1ruR4A}YU>F=~UJ&ri!I%tDq)273rQ{SEmF6G70vkIcj=cK5Q8Aeg9ybU5WKHOlJ4h^9VWnJ;;^{gWqJBWtf;v`!h{RTaO$efEwaO#N;k+&QQeh;5U!iAzS`nBkqDYF2WTGZiDsm(=3+d8-M7T+sinWmhS*_i}O~SEQ(pZs-&?$J_5|lcxA)zw?<2z&P%5dTSh?O+@PUF3c0IqoN1tnRkUm9r7JE#|!2^Qpid5h&oHkYzB256ZVHR>u|&p=qsHmCEC#*RJWK#Xyavseo+V4*q<4u-MgSVRCJLZJ-k2k)cokZthc16|@HNtS!Xxt{=bPzAB%wnY4vBYj@1_h5N_P((Q=Ji`cGQSo2u{ZyYg7}N(?A_Fh~?I?8gmIM+3$n(_bczy+x=Si^+(~=xJtT$Rd$rkxrwQ)+g+@RizfKjS)MwexD5^VVCVHiSgN?6Z5vnp27{ovy)l+u>WaZQ}qKSt##4|fT863zX^pv`m^@azTN0eBdMng*E+hr98j3UMU;5xd6Xnj=q?g|2GgSVO}N--Z9aY**JlFMF*U6sR;bO5VBa-Gn+&-r^hr!d*Zq9H2N#h`D9xhXljNTnisWCZjT}P0ri@G=8|=d-|nHn){llgCF;$a|Iz?oRaFM<^BhD&MbV``1xqdxO&kpX7bNGbf^SbN<cD(WlZWDahG+Iaj-^-h5y1!l!e{#ED_5Mfq@kSAt$I&dG(32<&*(*#!Jh!WL0}<+Nu~H_ktcIRQ!SegV=wjstaj!?Po~(?LjL^Q^B)<s~|4<U$vcmZ!M#i@M?w%QpJ7_72o`7f1O9&Ceq=@jctTcjB-0Uks_=%nv!}0+>M<^;yOM1f8Ea7w4=7Zu8z{1kufuIw5rWflPR7(wh=)OOuwX}S`s_b?WLpSQb-eIyub(S0YAe2q=eS0Si)-jtk}op;Lgg%w#)u6gk9ysmeM)JypYoIQJpCv2+(~bGbX<5s8a5(x`-DQ@<R}-r#|&V+3tQVQy{S6MTr4SwVpOId4G<H%~r>1?FKwD5ctw2plj9Lt<RC_`5L6bz~*g|e8$mv;!;tcLZKax2vpD*Au0uKiSJ*IG?8$=P@+b&+}e)jz;3rl>DWF%<V3~J;M!Q3yP)NKGIZ+E|MZho+sV{oou0fk5oA^dD8_SeP|UsMBuXb{uAZz0o~hCV7#}tW^vSB6?qg1f#uI^JpeyGg`Rqvk-F)IKWC-`|qB11iQ}1}w#=8yUeDc_q7tMwd{w{wG=nPs`jqst0Y9}b(R@*TOV8Q^x?vq4GmnOaNdHX0defP(&v68n<y3e$((Psu6hf1~v=)Xdb7laetaM&y^jYPP{R6Xda){C|=hO=TjcP9!5WDBJ6Vl4&(Rp^~qo5%NQ${#qoF`_z99>pV2{BOMIINuCvL-PQe0`VzM#(<mqv_h*{>KK&?{Dq3|4%U}7!HTFzFicwyYv>=^Y@3m%BL~0?z{sVqS=~6VhfMxc!hA#&2^toD&Pu%H%@r-P6)t)!i8ny`^IMyRdxkg|7DCo?bCxV*h<BP=6+vCXx7Vy~Vy#ftfp`)$*cRBD;DB@Ep^1?77FEC#XvvM}$&OXZU!@07MM3Gp7;r`TavV!KhoOgNLj=RC2;O){(0+C%mFY4Y^`f`sgH6G&Zoe8=7Q!nM0-sq(5yL6~7%xws4A#^Br}+%$#(T4($$D1Qmu`46rD7$7S@teJy`|g2O|@sti4-L|UNSJ%G%m=sK8$E{RSg7vvS*EPp)!Ls-NYvU(;p;4O2xE-G|(Rq0k;tNAnX+<0RMlXpngaZJhUb9M00P7pszJeS~YbU-{u)vG`QpxapnT+ETfM?e9po@Dpy7~8~j%eF*WKpsDYmfw4Pu^w?~W<;|P+e@;#D(>if@3_$P((F}JuIBt-$ladnR_=Hb#K@RMzZ<~EY7?pMbPp=FSt<eN0H>Ci)&LH@6505)d%T3m@_X?U%@Cmr&P<%EVsfbLRVCoQZO^XW7O#xQu!O>h|ij!7M1(c8@|3mrnAD>5N3aKKp%wtp^RTT~p<WOU0w0C)*fA_2xZ+70#RoHYoj434AO%5ZHUV+TxUWgMxoCbCa1pWlrtSI)D4OeLE%{HL5%C^c_vVLB4yv6^r2Px!<p1x{i;s<=d7*88belPro;U~E1X$g{o8prn!7S2zY&70H@FFUu{BO%~StMvH6KOaI6OzOlDp#F8mE`&Yu5zachm*nc)U>yanEIVhZdB1H0voZ*ZcONmW{^_GpNn9s;3B4H@{V(w;wlYiq8lU>F73kWJH3z~LP=$t|q(tEpaAZ8@B`$B9eo$AJw8Kc98Y4zI_VaYp|7ILKn^lwc(g3&{ryMs><kiK}6F-~pmaBcEhG+<cb$h(K;KzPY%KRj?0=$UYMz=8sIXxgm5Z%+c@!raC+Gj|P=%l7?_h3^%?8P)E>(Bg2{+6*7Ky+I3l<JFu5HPg!01%_LgBX~U$8}dM3-{5#@=Z8@vgl;~dI5~NeX^LR_{6RN6Xk&Ha#z1kK%!_|JRIn3E^43V6d?ONJKVUa8q(7lZ{DoOF85rLtDUZcYS=d`!*-%Fk+O>h2|E=8RfE=9&qgObb8pN!UQ6Ti%t*)C8pi;3gXBU#u<<1@=Rc=NS#htSfO_3grtIq^tq~RUZ0{+e6(n%Zl6~^TwDd;!$4ZMj!FO$j(VGBmS7v$gXA&pl0QlSZrDeP}s%uyuXIEXO_501^NT50tqeU`QfEJPKCi|@g|0$}L-EJk7wSzc%OV;B|{Jhlzy(pYpN)a%UKQ`!X)cf&X8knZ~eY1^#X^2ZsIOKcElgBQ3cYzpK=-pi?fhMp?(N<exe2r1Fydzo1d__^c?OC$r{6YaVA+wM>&U_^y`5&AW#-U*=$P9s1b-GUGUx3Kq-Uc07(Wb7f|#Hl0wBVDrF+a(aK=<TpJASl#+SGcy5QbCYkD#Z-yqZPB#?E?>rMLPHhIi9rF{8_s`)!<se#z);_r}o&VuHN0lc(bs4A1<VJ6F<jtr<djeypjd2xMpT0=EkP7;P2A0ZPK%_9^tAxl4(IYaXISbq|G)YDD~~Kl&$vXGMQI;yhh6SxS%NFq*t~Q%>MvJgS_nG7iyNZ!l=6q96(Cce>zH6i6a_vdA7zPpR$6FTZ|bafMF~bo@Y`LHVENUWhN~wi<|bNl~tz=q|9a+VoR*ZwTU$@#+gD^%-ImZ`%V*-QoJB1;8_Wl6sY(d>Jj3Af7wxU&yl)W*K(HjH{-f2I|G?;2J+K$(*}L!FmECZO_&qs4dr;%c-!ayR$DV<U}>$qr=YJ)1%<KFf@2qzwwSlxZ4s+>(kY(Qp5kjFSKUCZ{oXh0+`v9-7{{3xl%0fAsN64kO*E(uY1^b(jN64TNVn9=uFUbXaT;l%?>eLS#$w+A=zIDj@By&8RwGS^a}Tc0oPz8ctM0-=0$$`X+Vmh`8Cjic55|LygGN_`7e&WD##xZTLf|+v3HCXnDWxw1FEK#1=()oG`Jw<^{~5wfJ88s>07(Tm3AZcg(NO7S2Ja+%8-T2Wx7vPZd9VkpIHdHOMc_sC1`QtbG5AO~-so~E0E4dR-%7PPM1*R~MaU7Of)V4X2JoRjZ5vN7G>3ZA{7#vG-*=n-4XRK}_y;=qIPEQuXjg6!o-*%W%zU2r@`zTNprAZBzEd+Eay-UH3T@$y5+e1`{>Dxc?wXs}+8&?UsYSEFh}Hr=M>kw!f75OM_Zs5UGk;-i4BgEle8GWexnaJ7Po>Cev~SM}sXRslv9Er6OvC6!uG@A3OM0W|%VGX$y?|-_)K`$aznUA}9$wV%YHxz(vDwUNgTv7q1{ILhbMC8v{)Z<w5~Gl4Gg%eeM1zD3rh>?WKOppH_(&6MB-Csnyr%*G_#7CtUme#lKxlboClq=+_@3^@_5_ck1sI}NM-ny~kjui_6=KozG;M%}+!2w4CyC>F=iDMVtFJHQ96-FlB6@^usgLXYNU#XbQR?oC>rVLdA@*$ZuzO!M&LZVq*n-@eFB0u-y}1b>@Mn;7D%T>$I`^+^JZzW!-wb=56SdOcu9b@)O=Ke{jVP_RVb(BM=Y75!w#a7owffnWG8jdF4&Bg#ej*7+3-30oE=Rik<}0xVj*d%^{T*x!QPD6fshhXnX?@Wdmp4@{5#k`VgkZ|hOEa3Z0(--%%dg-;b2z>yppJSGM+ze(jIG*NwqNOZ0r1!LRNeIkj0QPYs@qaqjq)NoMtf&fzwcjaiyq@jKI*w7G;9~fWTcj)-U3D4q-_tsg0%&JI{6l=v<o4zmC_o38Z3D%mLu{7v!PtH{1~>fItIIJ89pF5%u5I&{^?#~prd2}@o2RLCRVJ}FB^`4ndy|rfmx_iQD9@qrD>kQkXHZV3}@(({a~IeM?M!p&AwfmkvZPF=9^ve1cN)s;~r0dpvq^mzGpv1Uy~I4^yjpt@sa4po};^4lLW$=LjTu?2-|GPd>RV=n|))Ng!xfi%?eIJM2CdntV}Rmp;bIDaH=Q@D`hSjWyhAWJEv>{O(;%|SJq|a-x|%sT>@5$Hcf5sWL?7BqzutLzzvo>@oz)P-q+U&yp58<(iUD#N(C}KywPS9l&;mtMu%+bq}i*0oNOdqDZK96;~*Id{bCcO0#7m8=U{?pFi;#dZSa`0bO1G2`Jq5hL9)G5P#r9~yGE~)&74cm0I5b8lO?$r%iLo1afOlGZX#XlAGH?$D8)E3j|7tbb~6sIL@JvEz<tJk>mA3xRSg4S8pwG2wl47EkOz(mWt)Z8H+*!{nM4S8&*pWESPsZVuBeR$1)@WMR0gJr4@NIdxhV|gApD_HP9?=S1%&bKc^C+@c0$b@xYIJU(a3rIKV@@r#vOJ#h1wt1q*dL*E04DJS)Pq{87W<l;Fzj;fk)VkxT#rU1$uU_JP3(65`l*vn0*N7xcRb@zruz8JJD!j&zS!iTvd(Sg9i*Kga)|zk!bc9T2~2;P%zP5;~rY^3>?NI9XvYMX$jc?TIzd)t0=)(XG3Y@M~-j99B%zb{_$C7FCr5Be6OvCXqcPLIchS6#(`Ogi`4rIrvp@dpY1KA+(C?G2^>qfEql}}?qxl;vgYr38xIhIiwR$EzD<&6$|#o|Xks+#i7WQC%v(-O|6<`E++Y{=p}CWAf6$9Y^tPq|M;tUPy}KC;Swf}yQ&|v#vYCo{`jvj1=qoE1!hhuxt{spux#TA8L?up#WNuZ&H^Dkq{8&X}O?-h0ltHLoA>t0y?abWs>tfvfIf?;;$Pa%?R~gjpIC`ZU{zGo7XgYqwz|)rH(#F2~2?TUqkl*0Ul}OpTU}*0}2SKI~tN^wIgy3qKTKEL00m?;LfU+cUWpoCaY9v%#<st57!%_ly<(SVoh+^5bEIJE9fq0JuE*8z^Q(B@m$t~taEx3ij$pLb_7VJl(6#?HD^Xq2maHz5YAQ*m(#j6ctKGm*)hVth2oSh_|?_k!Z9+859R?WiEF&j4NaVmkr{zlf|-D@DK;i%-HX%l6@HkXii@}FX`@X-NI8$es>)uxD%H18e-Ke+uP2&FSbZ68|@@0opd<cbE;TEvVZ{kq0O_@7soCKw5osfwv%E%iwr@8NZ^!;tGdT<ZXUp^BL5S#OzUWpSKoM*<Dzs6Cv+m9JA{sApKFWYray1L9oi-pF=^^O)Z7xKDx!1zRU(J}Uh`7?TTWkE8Fiep`xSzCeVUhWD^I9oyuS>NXR8br=Dcg`}cmaQhPn;JnB!b#Dq4O}(YBnXctZp^i>61jMDG9${_x8ob+dh+5&U>goy!${4rNMv989k9gDS?zrm(kc-FCPiDVjyc?9h1d8ionY?ah(k>`@Qh=ZurTI?uC-I6%T31%9M~L;0UZ^zrZ^2^`*yppS43C#)XBeU8rSK$}+ZQWIOxcyzU^;S;3JnV_1C=(xboN8W0=o<1*XYGf{|hR^TOe=dE@Q<Qk5PRXbLAV_2Ssc3%skUM*@+0^!vk7(VF1^gv3{dM7JkNbxQTRqj_H0thEhkGvLjCpidCf@5lg5ne1*l{JS5EFp`f#ejHa%_&{$x65hib**7n3dA)L(HiK{H4w?8fqMwzL?RbGKZ((Toboy=*gL}}=APn5idpKr&QLQ$iGEh^mY^%-kt(WHw{16|6+09jhcU{0ioUf!fZt1NRR+E80ezpQmO+i6^{(v1D@==zsIM_UP@yBHyaA=tK0bD(`%t6ig7WxYZX1wwBWXa$Fj;<(XNsv9#t_*B!Y1Y}fq^!**Y5C8A1aRC&^a$hAVfrrmhCTzSyJY<Ze_ztdVC_qHa90tD9LYyt&yCP!N7;3B1BWkB=d`W3iKj|wDw(3^&xw!?p$hV~{UGz7qHOA@X8IUixNsPZBw{6^3tj3tYP=)=18Fbo)|0vFiHF^XBv@3~1J2F<z%kV@6aFn%21o~{2k$jY3=+}8@vZ^B?AogN1BfW2s4#JCS^?R&+<)^~e;FgA*nq$YDa^Q~WvdJi!4|-ulE!RCzG$h&tD(Ln*P{=-}(5;YlQUR{O2=^A;3mHmhPP0Fdd0N#+)tu{bH}5iL%@?-e=wbNl`ox3$TNd<P2&KVF4!OL{m`>;=A#1*W{%a~y;&<G{XX6remK!`o^Ma*waDVl}q@^se^}_Veq?V}gb++r3jbIB!2AwFC7%6;jBQ%GGT`bQK-ac$aS+zpVG*oP3qTlqf+Y14|My>99=|t}T>?i_6#8j9&Ld)4fvECg0z#39(R+J;R&ca~TjM-}<-$!^Ke;E-YAm<Phl*czgS!$rOUMs-7)Ufcweou4x;Xy$ZW3M2j29xm-wh@mH0rsNZhltR<d135TI?lLoKj73*Fe}zw2#pIj8++ix?ydHZi2aTQ0W&ss2FLbNUi`;Q^cH@?PjD$^^Tvjr>x60IU9?dUx4v;~y&lIjlYX3I1?~1TIph1TXUu*?m$uN9V+Zo-W)0rApt-6AjsZ6^Eu)*+P?dQT$tu1j>+@bSIp?Y75EY+SCOCSk&H9btWC)5c_EHoA#q_`>NQaZvg~`7Y`yYOVbCUTas2@*((=07F9QtWd<XpejC~TmvRx0we72-BjynakK=j3IE|J(>W@sP{RA;BYc)xD>x^PIJ_asu2csxSt<;9Cm5+1R716U`PP?}%6Y5U&;LwRj)rx#qbTAs~R(SKsQh^#|N!1m4nys<_Y`K_<2JQ%u?tE^N_!ed?yT$Hq7cX0k^J71U^v)>B31Y<Rl%FA7|C8#*LEoZ`~E>d1Q4@6_Ga`gC+~V3dzk;2j977(Zq)0!VLMFVq-8S86G*^H<^3>HvS)Mea-$zY)h+o%>a_8){8~6oVXE5jsMMA;i;T^r?>@GNIdv9XRe$3!xJSUMdSC0n?8yKK=Co^I!73t$lK#n6J{Bs-i;jS)%Grkbb!xLTovBg7_cdx%Ud3u6l)vyW<+TsQs+}^p;MGYSGla#r(^1xjsx!2RHKPFQ>fD6|W*#22JQQGAIN6J%=YadpDB0)qOBh<ZR$>uXWIV(CE8c&U=2@q=XvLo68FDG+IH{qHUO+M?I;dUnG}`@k)J9f{re@Zf0qh-Zf$2jY6W=`*m`JiT;+CR$l*AdX*n^Kv3bm<wFZu{w_5%FW&s%RATX6;y{tLV>l4rkbtL+&{vzla7K{p_MZ<U=oAul{jto4Be>`_muC<|t!(qtlF$S=(;o;n`BL~d-U<t=A|uS>j*GQ55`vOQQBtvXe=?X*UsV|TV=WV*$1Q7+?%EjUchHzHUN`J#MaswG;hW&~L}vuv`XuR?FNm4V?IsTDr|S?n-YX%$mX4LGoh_+P@h~Ws5r1){&(Ikx;TB;};Dk0Ew}Yx%Z={Df<#I}1au#5wCFsW2ALBQm6`Bk!Tup&y5XFk@smHEu1o>wdIaYc&fYY#rsQ}b=Y8GmEvM#~U$9Ogs`BgR=llz$7L{#ZDF`OV-t=X?SLF_Y=&G9%siqfqOPrwi`w2upe^yNu?q??0UtUF&LR`{Y#$yyHW&7Anw*rsRuJy<>KW$>EVZuQY3f}Kg=(dROoQ4TRQ;L30_bu!Ryn#DAV^MQL}6&1kDm0fa!979heBK<7A?$y_3ko3uv&kms#{9D{FC=&>Gj}_L@=w^fEwF`nGd=%-G03JZE?UMV{`65q3c$KcwIT|MI^Sf~4c1~(~V{Rg@1Gqq#I7is~XE1c{soMT=g?rcO>PnJwfx1b%;h~X-L$X7mdz7qv@0yG4NkH+26(bO9U@fGFlmg@;B0mqy@90$A;oEuc#6EMLT_Kag85Hovj&K!56y;x%o-zkMhnI&v;Rvb7@Pa9W{gw3mSt#0m(VI7Hx6+(MIdE^oC)yho@QVD_EgIZis*ww^p>8=T2vxMye}vCnQ4=jp2*0AktBD|5W@fNMOHkRw9AGF^X`0k9QEgG|2HvJYlS5b=HTfVyXa+^2BN~hnG{SoMa$Kc=R#~PY^ctq}5)V8ZC#H)YccMD<&~c`NMr$$unM!;0;XRI19fQCiz$k~}sj5@*W+oEkmtwA_Yb?V}=xiZlq_|tj6IFJ$3EY8ThV_^l>}b-eVv!DqR4bGxW@p@|GM}J%hS}oU7@rgKv8(T(f8iZH?&S2Q{2~F%`Y(;#lud^&hp!?_E6|W3-dG?YA*PX%%8fcqy(dx4rChLn+F9NQJyE$dkQkmsph|O<4!1dZMzjW}h*Y*}yNKR`C}`aAj<VwNRwn_fO`}p#8RTH2-YyCa>Lje<L)E|$?CM;1JPOht@l{Vr#9G=Nb^Fz#6Vfcl18EikXGE2F9YGEz6{+AI^(FP9v|R9k^?|W?#pB^k<?!(Y?S|-%tc*FbSj4qF(OR^uvSXuPu7==<J>oL$C>H~vzlNhI5)GhaPR8(1hPAQPsRsq%j0^ye9cSINd-2=lxZZ+pW(zgRELIJ36JFB}JS0+A0~T53h{3FCD~eFM9^!*yr~tz<t%m@d7CZmdb)d$nD!x=UTKC<q4-cVbhJ$q|119uQFXW?2@1Ur)lNRY3MQuuo6227Wj8hb^^3_)gM_2~J<dy%rf%LU6Q;J%w<)rlSfbU$Fwrh&QsKN@i=>3nRpqfVvZx7L^T0O#|tHJbToIBNfs@oD2_Z&^ngQ79bLnwpGwDsep>uO=~>IByK8G3{Gl>_Mo1fS7#AWwOOD+U2vQ=zgS%dPM655xS-b7R@ehKq)^_`v1cI)yn9VRY;*P5PF{Sk-g1eeOxCdgK^hd^Pt;<w~=QVD-e~G@VgAlZbOz`BY#_)Y0Q0GGPjxi2h+m7FcFMFKN7s(NOC=wdZ)n+Bs|x0300HTh8FyEW#S5vTU%sDvV`GGi#_)74}jBh7cLO!kH!>9-on>pw&1>8U;s+mc?QrA82c(CnkqfIa|CaH^Wi_Mrfa<lmfVOIZp8P5aHq=s^r8som;<hJ<scf3EoA(JF{6zT#K`%AC&J-_J$beJeY8ui36OGU;?m*PZoxpdF6=U8QUy$E*<lX^Ivrj4)I9muB{{zZYxZ#YiXv*;wzTpXA!H}HT%;ib-r*oP8ezJj07Py;H9#AQ1pT3)IVHD?-aXfeB9o3;<(O!g2#x5Sr4(v62cAvu_+tM%#lT(3Ac#MB3GDSqcZ-UE5Aj%_*umeB7)20B)cFONzrC+zIP?Mat#;KudpjjL2}SNS=AA)nU{F0$KtJL{R)UI=yUD1m742*`ZWdS)d1JNLY4<a!**#^?MfV68%PB&1<#q?c|l8N*TR>aj4=8cd^=5$kc46o`i%u1%36T8HD@?zDCXAQP-LEEu2Zg8F%>vY8Kmx<R+%o)lk=+fVpSt&-bBa5eft1M!BVKZ4>vp;1O>9UOu4FL|J$DoSbUf^m5&GD9PocqO`Da-|JOtL$EfnG)Hp{>f-mk}JZ1T!JZ4HfQ*SA65~ALVf!=RG_Sitsb1I@=O)?UO^hPrTOhjmzn~W+YR%|Vms)uw_n-WeLl9Dyc9-S8+*b^`NwpYCP-Z&x=1+<-QJW}|S;wC8-e^&IR1VrhAdreWdMXUbf{IjgGPQ|%R!4F>No3ry?0EhV2Yo~9~?8-04S2y<dW@|?LX{0rSZp)Ym3oX20oj7R}BiS;W*}O1mi-OtEvk#oi1oEB;hak|T;D{#BiOddj+SXADP_NjT#KGr;PWLkJY}|~guLv{N8aA&()3vwb-9FgR^p!NrCjpI|4+g1q!fPANHssFZhA4+)Lj#Ft7H0rid*mxr4jaKgFr(877jyIu(<H4hQRORnw1P`($GD4x-tR4z0p4k7np>R1oKD~M(dLf?dO%yc)vrlHlHc~x2l}}ZVdKT`PDsc_Nfvr}46Hbo=!=lJ%P|kXV`bGxfE5wG!Hly!O{!U`w%V43U$#04by8Q7nmPBp<ZS5lQd2T#@ZzS5BCd)A@~Dd@LkuRqQp~-|@-y%}PN&Mbowtb~v=-bc^4uoQQ&F@lLj?0JZG`!W);%(#9edKBRK%VjH?n$d78lGQR+D~VRVq+(Agi7_v;LQH)An*ZSWp23`=CYYJ|NGTfz=S@7{i`*ITF99)3iUR_$DY}>1ygy50IdA{9JEtJesAmFBLTa?xw#n7d1(OmpAwGOeB9$K!8>DN)#ej?nU%02jM3&A{rIOx~mE*5pK_FoS>?zis*wrjR=<8b*%n&xrXGG=Up%?xogtU=D2g0Z^Dr0Fe)m@Y%n@g0#q+xqsfQ>m}Xu}TAqzZTG6#VEX@tb^2b`SnFkL%IvZUCPdT6Y?y6Z>ah?g~{D=HNT^zhe*16TVkc|JEs_FeWx}o_brfpkGz!JvxK73jAjCY~SO!h^u#b8U4F4|Y7aHm{5fUtaghXeV%qoT%ubk(;oqHvCc=s>~e4UldrM6vIl<yP)bb!#h(V^*EApK#_Y9px$5vhvj(7C|@I(+UTt&Kg`R#$aIzEpedC30_ZsX?`>g4V8qHpO!~Vr(XJ>=>u#aXkRUOWWJ_P?S_J)UMZdTiM$usDbTBy@3S=G`^APPkw#b`YSH~`ZyvV58CoHo=akMrVMr?OtOeyBPxvB(Aco6B*d<+-Hg`~Jm(`2Doy!*)6oUp{pD_XCaqdu_kXW92=JQkt){Bj3z(G-3!b0j-)Nn<2Q5Tl>jI|nvKvwqu4!;4r+lY_!E8p?5^MDgAqOPk)XD*M@y)#F`4E!-v?+JPgWsz{4L(pIWL11vq^nZ%t0kHr;BTr9OkU+x;`Y{j^UQ_F=gq4CCvcVYYB7r*}uwQ=46!@62J(^fl$AwG!c4wqP4LO-cSIM-|_<73Ha~$j_ufY}J|GWN`mniIAC%}v}_6BO#6>KoO?@>OfVP-Kg8&eF|HzqR-8pmEPL_G^dPUZ<9kX~fkM*Di1XOjU<q32ZK|5t?6bq?vJM%98W=s?9-a3>R!1eY01GGd@9G<VWoQ0P|rT&GdYT6Hm~u#qQbM-`9UDZ|O=y`HRocKtkjHr#Yh&^J{}%Ru_Z3$(b*xyy6}G~<Ah(mdbjfm<dWr_I+dmC(&{xqF9G3g^<HjrBLWQXPjyy{(OguqfNEm=&%sBVZ%~Jw6$PDN(EM`D5P-43W&ToSGRpuv>&N!_rnmzI2+D)M)SU!#H;B4j?n4(}Qe&>PlOL>^v6>jvh|jJirC%SApaQ-Vmf{Q+0Oug?Y9YiuF`;oYPQ%tV5Z}4d<8`PRMcrTrtU*2Ag%Zs#G*3V#(lzc7{c(a)rbpV!ndK99hc{`Z+JqP%#h?!g|szd#l`zbr?8Bowmp+RnZ(4$ja_ST9n4Xcdp3&t<kC<GPyH=P0<`cFc%&_)j)jN2#*#-lXY?e-s{)|LBiNHs~24F#X|u_lW-IGgjar@eI!Br{g<XU&U;}{aNmRamK}BpFKLby-h>h^;keb}IU{Za7r9Ns$h`$bZn^s6GZAaRjfps!B0tX1EfG}LXUSnV^2~H0crq*+H~I{NR#$waxWt79YKYesIIWQMHgc1S38;6kzZNxtJVq(n8lcFUfz>(%_U0Dtkm&=vydca-rQHn%YS&5}NB^rFSQ&nd%W5*61JaU#&p$RA+D+)mULqpG+;0)!UsS}!U<HAYgQ2YTSwP>2t}J(q5%)mnXB9h3=YpXiR<ZN)oD1ftuA$zS^(y`D>yxL?A#XeqOvAYt6}Ct=095n7B$-kmA(Ew8GA=UvQ6PhI7Mm!-rlt~qU#YU%2}|4jV&WLiQP{yME^${?7?QmO$)Ec7J;i+0<R+4HTut@agov1k&4jSdCR*@P7{OPKuCd8r-CRzoRHk%wS#EYfMM`4Fj4<ibAh2Tu*Plwkcd&Iz8o>A_QAFsU>UwKH!mwu)vy`%QN0y3{lsv*chjVc*ou-2uo9VP9e09M9G>NJo%2%v;YIM}2aWd(lgsi;U>^t15AKLDOZsFQQ<{ix3>bg|%n|DDXifL1cVLe|ZDO6KgKoby;gdP2nPybRf4y%IA&X$4Ia&BP*L3tqc@TrxdhKH=JHJoZGCQ=*Ezd`ruP+gO!e1Mn<3LmB((EE8D?V^ht@geh}L^%mJ;yP)feH$J%^ElZ~;NzOKs%A>qJ<6vUzq9+Q1T8!RgTFG2-T;s#@{1H!728)w{C+?ftislMf;aC~$~bLf6Gg8Y(-xjfC>vY?H{!dut2SUjIoIx$_3yWWsSi7VM;--?7imajUVx<hMwyNX!1dB)I_R?N7kbR{7@mGC`?{z|yJ1umS015F?JX2P_?1T&Ums#$=A~v}$Z(wuMhad(B9nBo2FK-ww6B)vVFGDKlKGc#08&lJi-m<v0rtqCAjWo3ZobJpTLkLI)4*sKiK8zhz=g7u0ob}8VuR-l*k~00dyuOPts_0Pec00QdbvY#A|o?mvvpF=7F>CCk0($+-Q8!7&#rf2l#}=C*{!yrXhj`zk>`%iVOdhD$|jQ)Xnx3vMZ=+)yvLTxR@`8ezj}l=Rlz6D?A_8NxmytG?!UQ(+-gTaGjiVFs6=;(V@Acx4VmVAu`g1`I7B3&Csef-9JDd7T@U>e`t_EQXTf-xCdwiPiVOY0w)~P_8YV+Rb^3bQbpc$@N=YlR7#EtMiVzdtQ(D`F24&foIVSd89LyFHuw1#MgMqvdu|&m3P_VT_8c$`7*Ci8Ks9KWD+&Q`vL;cDBm8iDy@|}zwUo?>5Mi8(FwJE%vG#}Xn6n6xARpC5Hz;1}B4JaBQ5l5UfDd6cRL(3r05TN&keevJEwyKDK4528Z+Q9no#q{~j{rKWEK<s`;WcQ|>l3J2Pq>0eRt0;;BRZ#!}oCCE3?*r6N2;qCwx$9Ril~Bj&Rw9wSWmUl7!8l`lcIJ*;Z_ki?`aIT#(7m7D{?0qp5bl$6M%j>lY}x)CPPzS@HpA!PcuXo6I-SpP;foyGKYH|c%KdQ0Nc+9m-kqk-`)~5xe*FAc#wa13{vY9ce@BZuq;Q+M!}!yGKF6MuGE0}vl6ou}Dcw6l=-|J|6iOI7GE3<HPiOqNlTHfXi!GnuzkU6Yr9b=13FW*0jIy1dwq)wBK_}d%P20^!--PX=`{VxJektYLmh$n)K9p0w*DpfpQ^OglKL5q&uQA?1vpjr5u|ozSe;((*e(pi)({<gbAW?(_eGZ+z`Tppmk&F_?f6w{NmepgaYTZh)g{UGR4qHiENn42%X(B9R<CCcv&g<$SGNK0&*<>+=(>BX2Tv*gsKS<8C3L?@0eJnUi%5=TFpo$L%i7V`FnGB{?pN&s6v9Y^LMC9`Ufu=@zAYi5{GF3H7IG>xbxzU%m)(;M{USqAn31zaDKgtA)d4n($2n51R&Eu2$H>=TnRcflK-K}I#)ia$Wz4PWiU7}i&RBN#EM55HTl^q>q+%lV?HrnUC&T5l9&KV=MQ<Hc#5Ghj9D+q<6fIcV>Q|cOw@yDiM785ZTb#Vo81{W4}H~LK~=-9%jkI^2i>Jc%;RvtpjV@OCy)oK14{R)lLkgaM6Gv)WF?L;@(in&8ovD^*@25gA$NoTco-6W+&M`3HZgd1#4jn$nrz3r;jZmVj(YAZh9b>%w*+NWA&H-e(Qv9Tcc`ZOoMhWPi0r>OO|Fk^(?rH>i`0%0GZh-30BheV0E+WsZ>iS-17(O@)bk|>_(+TuX%qAI9eO|qd1h;6P`d@Pwk=oX}cids=Yw%bF+m@9~@r&Vogb^1`B7&Dp7lrkBgFcQU5qF9}lVq<IDj@?Q}t?=@OI-;#2b`)>+Id9jSO6dzl1EO6l9F&X41QSv<db##ydE=%P8QGAB2sKivgfJ)$RRyBfLq%3$)!nQ_r!*=)rNYB18cf494>mQQw9m(*W2B>_e&`5wL>(O+%h?1ZgxLjQFs)G$Bdxiq2HU<~DTUhH7ZNoLM~HQ3a9W8$X($ZF^=2@g%6P43#33M<^pa{*bC_1KA`P~48x>TS$X1bE4FuX?)dO+?!rA4En}z1rx~nf*vy^*!5bEeyERigeSnbK{wxJq)j@rgSgGO;WhoQlUK3|HdezryfQ3e|Dp3C>y-VZ)F|1Feo{(><^xl7TqHyWqz?@<9LslYrV`TS)z8tN_IOU)(U4h@kfyT2t7c#}5eZ#bb(QRIN<y_zI;L-{BS%x(p6x9>*yv;z!CZ}}Y`ZhZb8WFxWBG9cQ?A3;PN_^+fN$ppL_hUD$Pt^LbTY7~P1CAyl>YG^<EO@Q087rx&2ralYK7Lw4n;p=~wOQ~F^7QVmbST#^Y6+{;z3?dFu6m5`fzy0V7-9xi+n&Q-CgiCk6eAm2Q%hfI`yETI}Ae+|fve~^{FxcgSS#9xJ7wm<l;3{YUfg^<GKAzQJGhBed1c`_8p#+Kv3JHk`5$j>%$@w}}1r0n9QjIO9{(8bZy(t>^V9$2U-Nx3Wy^t+MiA@#EeGWd?37oWTYkrjOAa(bTPMTiB`pzMwa~OUBn|f@5*l;(+I3pEdOM*c(YJ)|SWwOzf4R`UtqEa>>s~hdY>yotk;lqbYv8gWF<V(-7mebV_)xzS52nt;%*3r}t6csub(xTRuSgJ_w*kV#eNl>oujc=vZ78-F}Yo!9Yh)C0QY)46|83iRaUBsp?U~_4zQp4bO@u<_~q`7FHn$)QoyV2ONsTdZz<7IG}3CPZ6E*O=HMwGPt)_zX69qGNBSnX65M1s>0)eMM}SYUvmy~V)5SQe=x=rAl%^5M~8&yMff)3?*@d-#Jtd*g%D7xWD1(sR>$kSmJw@pH8OXc<@`b<%s(QTNc2jS8`;(=&>54=h4DliH~rHnbPc+T6D6(5J0Jq3BP(eJLG%^Ra9inLhW_y<cod-IOr8_?-9S2pygLzCA+u{sH}|a}`8ns2oM@;=%T3cS9VpCVI}^Oy|ESnddWv?=;Gn+y8RX**$$Jq>|r%Uf>NW%YV94#wTO!rV|%v5R%ZJLg+m=QrR&wgdC;+J_#c~|C13HCNeNE90n2?!ylZFk&DNWg3{IK<1R=n&P5j%o2EQ?xODhQN!&k4Q;)OVU((1F!&B=vn2`Bo;N=aCY^6>*+cYv6WLP>6EIcrXfPt}lfx7UC1r}&3R1yw@vqH7j5RF<hEEXt;gh<F}fFy`ihz5~aYpIiE()EEw-3)7xeVWghCBuoytY$*v9)JYuSWgciJh*66I*mnB6V83<R8o&o^nTu<@%(u|2q%a9Rrk|DxbO9xZz*qx3%&ddI~tVVl%0nB96wq*!uJimx2Q)LdiVnKXVdL4qm16|@WnYPjm;jrpG!oJ@IS&?O6ZB_f$tab@8@eM@%$4o!uTe9#M6%iuEt6U-*TCyGBP_c3)eQ)Z8lRwnO4;f3+F&G77S#)j8RILO{e!rT?zO=gbrYJ`j5h&uH~E=A~s-%e&c*o#)naUVBgc|(%)nmoy+dGk9v&0xMRD7(ed-TcFy-3ZG@IMm#htqtQLCBF592_KX)E$;WmBFA<yN<@<&3=-gP->_pU;23O0IO-i4D+2NXmUG(-^vhKLOk(FRcliC3G>yy320AR~5w0Oh?k5NH#vjfEzHJ$<Z`##Cx>PGs0fFi14_1SqW{G4T|1Mo=_M_(%Ao@cGhFJPaWu3mL3-K~Fq9_E-(9*j9nT(7762U(u$%7JX<ijB^y+hoyV{AEvenvKNjA79ne*&hb&vr^aC!{(sbX%82olxQq4x4iS-rNCOsF1%QAQq6I`A@V1yLzyXN@An>U!ATT$a5I#0bt(MD@dUmHXCCNevu^sS$qy^ypgVuOTjcSo%5EKLm%$+f<4k%DRnq3P~)39lamPB;A4as@+#BHpGp=o^VMpetGz!Vr*a6uvi5CUi*bTs@I{Gx>{(7=KQ79b#2f+2$mwR@@=%yWs*tW!39Fq6+`@?boeO7U>`u*tK*u>tW}7Qr5RgRtLYNt^xWiyFRnW^ZjDeJkC9^r%tV9^8gbF%2j`eG|}j=N6yR*qWRjsb?l_VCmB1q|KD#CZU|b`K?`TS9~&dbIb@KGO0VMl|!Uf5lgk)>R8!{Ro?p4B$3%3SnTfW*^Q%ZK>S}ml?6?rNf3~L1+)zzVAq31f&n9l1kjj*WvdU+1WEvs(U^b(CD1^<U$gN8(6~@a;j>`^3MO=Xd~i5Cm#WfafLt<sG8`cK%EQB@qRE)JAcG_0d2lGW&YT_^9LVv>*g$;Tlr5bLM&;wd0aYCwba;qtG8K<1)1h%eh2dbT3TFCo>Bwwka6X=j!(xHP#==3AnGJ@Jqx#V3xPWjhn+gvK&;{e;QkekSxOPcVPQ?K&98}(WZqX2NrqJlvNIHmIv?JIEBH)RMsBw^pCMH<K?mwa^1PE9o9AGplj-C4(=zh%}F(CT4%Z#6j(E=X9)r}y+bC*ZH-RJg;%NGxAt&6w#eI@^K<7?UTNfxkjNg%r$giE9MicifeR2jj1+*L3Z%$S|g@V5`{obtK%w|u?KZzWuB8vAYhc7KshigN7zkN+l?iEf;trrmi)UpX((FYy@TPG2qJ^?Z#sAuM!VI<0&>6v9feY}4sksx;rH>Omu;#U(rTdjTNRLk3;%g_I~Egzpn~9(PX4YP&%-+HRWAF=?^|VMUulf$k}GcUM*TItwFLA<I50$~=3x;7q?M6iTV6RkL;j&4yJrQCSn>TJ>sEy98sWZfELLv<haDM+5R`rri0m-NRts`9_>k$-eM?rcV39A_BomU<3vLzzD^K4XH0Agi%w-Bu?j)NYvcx#4Z&~Rb)tQgY}Y=Ce|J?O$hU=SrJB-kUoAq<#WFYAAIw<OUkf&_UqnW*p2EsSyT=N$AQ&`r66LYMp0`ZP^Hk=?V{UkqqIe-8ET_iq%^zXXfiC5c`I7p{qVrFw{V|(l8RE}{kK7dT+Ai{WHF(NI?6Wa<TAFBCTZLZ0$y-!Gb|$*7R`qvg9y_lsX~O>EEDioR;AMIT^FQpKR)>S+mkz=x_^7WySOVy^g-Xhp6#+El8D>cH5F4StabfRKkQ|t^v;<lwtJKMc^AD|1ucq8Y^qpAZ>lOy`yzBH_O$-o1O#e5&FCnf))dIY+{95IU2F&;8h3AOp{pOu+eOP?nM-39wYIpu%iKqYg+FTAr`Bu+do_u*#;MU)s?>5|br*+f6_iuWaX8WAq*0#-7E}f3vmVEj!|5!=uGF@j^UHpp^f4csl<s}uYdd*iVsr<i`^nqUwa>Qx+i>T9q}?LiH#bVjM{71z;e7n0oXrfS+y&!%$60L~h7-a0ywQES!`T(NAhS=+$J+WK9$0Muh*qO%4mV<|iAsHyZIWdXb!tbgv$8v#2EDVk?$*jC_R*DcVZ?-5TL?A&<c5lejAYvdHnF0*F4VevVJ$Rm!)cu5)X*+T<y5b&s;e&a))-||c{4VZN4O^Rb|<Ay3#G=|x5gS(u^Ob))G$p;+e6A-qwU54#;%a~aePu^o24^jiKrCgSoqvx(~7Kw!eLvfi8R#>C{tjRn~aRK{9bFtG7<!3T&fDD0)gFBrK+b=Jj*gJjITjTtMKr<a9Cw1DHM$f^K1sQ8B@KmsFdYwokYo`soGXi98O22xQWBzxQ1~|Vie`;gz-KoRlbtUc2_-3s%BJ7!zP=k(I8bMvm+~c%BCf0fT$G<nFb1n5f&k3mV;v{%*bLo?NgCdRA?9FrZ9_RMitX_+7NS_Um4rfjWkswakezrf|NVhM+SzB#HLk0KsIHnbQ6WE#2Ny2><kIIWp_1}v0IyEHID1p)%KFPV4mM}zLw8VVdOcfxBN&cg!DbK%cwN?*tHS?0001!KmZ&dCKCz7@n|?4hGClR1N5QDQ%nyf<X|Zt67d)WGteNT$N&KlAV3fRy5*|T5SC0Lp-z5;q`;7{K#`bcj7ymwH7;^loYKC@DA#3!6yON~hL-woAc(v}-qz}}b3l3041_@yL=n|0k=l}JTdR*d8y$8@B|DqycW9kcycALXj+mvBDpr<n<|;Bs>|@?}1Z4e<y}sB<?W{~iZNjH_TE0b_0;LGFYsIKjRROE}(M(_4%|EG+9g&L~Y)Z8;5%*|9wt;SI2<HV)PW%l7R>O221*3&wG{)mcfzb9U4H?LOCG`2(Hb91``fpX={G{-RQ4#^0;i+$S2lBID6D2m5RfsMbQ89I!t-)oaotQIuahl$!q0(Xh)<>e!UL&jT;HR|^5UA>b!SXu7^wa%Vp~;siAfG=pqRG&sD@y($+B*^SZ5g5x&=B}|hz{-1`sy#&yG~A0)SWFqn&RlJs%<B(idOpX5q9Imi{uo&+^L&9*a^J62UH->qz4M9sSBXuz%>qdPbh2En)jytp^XIXpzmVE;6*^^ylO%#<(s8$o*03BOEqKg$-k$UXNdQJ9ObbUS=}9Sy3>#%t9{|g%vLQa8t05{0T6YDQK1KOnsYF@&>*J`--ubxFA8au^}VP0dKPMa##&th?k!a_L^7^#an}~~xYya1YX2DDDBF+dTc{SOOvC;s+>TP3KEbxW<%Q&qGpkOHXE?{|JDnaT^jHsNG{IoCg=lB`RtP*f7wuP^wowQ}NPPk+0LVUU5`o|@T;p($t2KFf&jkZe=<QfR=MIz60g6tAFVbST@+;c9H}Zx<&0e(k_bvL{sb1zhoA4b>{!Me59{J_$uPX!zYwxAy=9z-L06%wAY}h*O@maZxU15R@tpC~uRZzy(_EZ2|)}$7HjBf+h-VJ$}`CA)6NK9%>o%LS$5;+T-?e%-odFV|Fi{p3GmUJpJ6+rbex{h4r{b=)E8yExWBo*D`3l0v&v4<lNPUD)s7)k3J|91hKTgyND1k}FK^Fd6>;&<)qepxfIBy8cgc-f861L(xcoFns5#AA^yA8_{)e~wxAb)&sGT}#4B+h#?a4E9;WSR3*4!P$8>*5gWAY$vvitg^A(DASNcsd%wu-A-6GQM%ORXLe`h<Vn_L_$QNaX8^{e0^jt#i8jYu)_<V)#)!5_5`Sh3gSvv+eg8i%ehH%_!C790I|m}Azwmq&tAIx<=uSq<E1Ml94$ay5hm*a~SK_ZWZ>3jbEF6SIhji3@-czASLdZkH_7dm~vb!%Hd;)3DbKOf+3c<2GD(3SAKp}@2a4tBDZ(O&PCPepHv}{vA3K7R|@SqSSHv)=w3dM>5#eJr&GDw7t7fPsjjj!KX^Iz_KG_a&*Z;vv;E{s3;?*!Nb8Y$TrVQleDd<Mw79TW5}Jdv-IYbE@}4h7Apd$E$gnn?LjPk*6x_>sEdOaNh33W11=G0?k6?I}pG_nvr`k&AL6aTj9!aiv1|@cr~vib4$NW`4sLk0K!V2U@Nl3yCC-`*R*}9C59}GXT^j+pnZj!%_RS>a6zjnkTn};9#<43*uV>ogs_Bl#76amugU1MdaPsZUCUqouo)QG(XZZBM%`nb5GFcPPGb*<x?Kqe5tBPf?y2z@IZnAr-VoJ#H3-;oyO*eh)JzYxG)Tw+9vsCMF7yovK6!dAbpolIBBhG^WGsZ(ESe;6^ihX;>6VJPgd1~Y9^v-YA)Pmf(g^KN$Xx<OGRoFqFt40!p(%f)Z{BFcEbJQPONMpMcN7I%L*1c_xCzC08Zq+W&5l$;q2MANKmZynqGriyAZ^fjcvRNyJSmqW`}E}fo|&G*_t>d8XlY{5Bo}rVe<5Uc|Fmny$udNS>^!+1}RBiKM=m|7=B&|-Z+X4$~lmBFmgM*lWWX*Xzr!QlmwwBA(ne8hiS^2@WZ!)e%_?{4+`6OkBmUs_@-`ZUrC9a7{$MKin`YtF@Kb+2vBG`(!0SQ<8f~eYYs4nvDO+GuKgOkjxrL)P7h)R%E8rjrc-fHt%6>N?7lj8&6h3s@=OQ>s{Uqv8FeiM9!slHb`8|VRH&6fGOvUV(?cOv1}dZAF$AbuQEIZA3v`_!M9d}}0xPxFr=U4DfFVQ%@?FQ!!pZDyl7IgPGD3VNYTV?w0h1Kvb4&2#Ng_M-&(t@&=KE8b2BFh2*usyfV>1LMY|(JGw1Q9AIdcrorZdYPR#A5t#8Txpd22B6t^=L*U&B+R{v6Iy<Ke7Fo@Y$WI-z{mXq!1(9&n_RDn{Bo&+_0>=9MW;dS0K)$Ju;FVho&R=Z0-6`yhRs_%A3DJIppaBNVAtkb@YIsO|DPFDx@yH28M~#>Ow6LF`DVW#Lb^7gYp^?bLvgL@xZC)Bn-k@=nNE2}Pm&r2{rdP|8Ya>ji`go@+_z@1)%VJ<RtVZXgFBu**@GS{K)xaYsr8!&0>biuWU601}}XhJX&@@U{y3#g}qYrhS|}k>po_plBbrCw0!5Mjz1`LB2V$%?-rK&aasm7y#2p`UOS?oZW(?kj<wr%off7)e>1VP>3KG64qK(=K<z?pHuBhulraA%Gt2a?1ao6XI>M@CRL6E)R_RVVve-V5H=?}6~phi1pl|_KwU2K93K>22%BeV{I{wA4Ug0<w)<;o21nz0M8i1qT*EEY-flCVe^n%7A{~@2ZUZ}#Z05S0njk3Kayajlr)m9D!^w~O_ghY;@8#(xBp+y;>>;15EMg&0QW54TVWEuKP!zGU+)MFR;!<7u(EJYa2{%D^g9!kg(euvom5djlk7!y08)|>Xo_5+m$a;pgA6t7T@^Jh&0~Khk@#HmkBkV?dw)7ydV;aaCz*tF|Ehd<{Xwy!C&+6NT>S=J&;vKA?X(D{q`Qz&qTy<I^u(YNgwdQiS?%3<TSctafXnsIps~_&NKqgO#&|y5`92umcgrOAVb$=5;iJid0LEeeZr#;`cXH&e>aUdH646H8zP;{=Nn0=Io@mgT>Aa1P|RQCIuU^>!_QJFTfKlvaJuRsMRQ7$v2g7BuMC$_6ZpjCgKC=KQaLqaf6)jA^;ikh#g5l!)tjkovc<M7p0MB_QwZ(eC&Y2N-(TD!ihpU9%g0ljnaVRS|bwC8<WayL|ERYZ_+=obce)}g0@pCI;WW=i})9$4v?C8nH=0kA`lS+OPvWTHe)g^}C!N$`*X>l6i5$PHIehNdY@?zs8T$tX;=f)HtTmVyu;<bG!*b?|%VpXzYRnF3M+zGq#RmRJYIB0w*{BwM$3ZzC6*%%j!2>d(A)aeGyyz0UU<Sk?$KlC-X4KEYr|T`>K6`WXdNj0mJ7A}=x1yv9*!c{-YmV}Cb#u$ANc_L(gNPqCNhqjXcocmg`@!52ycMlR?GUqfwf^Cx!<vLl|vc190aC+kJ3u)b;f-x-e8Nk$CTOuy|UaThC;Wjpc`9ZF3x;~cI0Df*H|UzE(lC%{ytE@<|La9mF^Zdp~70}v;Kshsf|Q>6~cw{9ntAlo^pgx+(S!1IG0F{pr1hd&$s`Dl%yI;Yp1BU_rFt_;9YIQT@=9|R>n@{=j0(wj*TKiH@F0<r1P><Psp0+R#nekns1jl}-wDWRC#Q~~ozMr}ZdW7d>fpMdQ!4WQiSh@%hFVFCO@i){;O$n!Na#FA;WB02K}XU5J^rGeUL#T{&DWhS3v1GF;@ybmBU%%mMofg$#02#;HN+~7W5%$ZpK&ClHZ1M@RGVxI*7%rd}IH6VUtARsH4UjbIzWBg}U&;Lv`L_tbO2+eGvNwPzPXxMP|*oH!zXt*EFMJt=+MnN>^Af2SPnnz4#5_#J+cWOis==TiY9u~(yo~^B)g{aixGto7WjHKwcbjh0-x4VDHY=q!q=c!Y7>5}!6KtF1IK+#WA%cPilnRKz;YAsT6mNW5Vo-wT~s68k$RJc-mNsL+=-T*p$(E>|2gPj(!1!|f_aw$NRt9mIn^0T^{CH@(vJsT|yt`(g=y>*EhBelqb|JyyR*AoT19n)9zLMLc^g7$r|t)<nGhJjq8d6p`f&LV`<k1B#i&*=?d^N{=k#gl&Fkpl$NIOt)Q??<|jvr7>mw;!f9;0(M;G2Fl=u&%sjLjTHT5MaVZ55`cUBO%mEvDmq%Ipl7)>Q}Hs#x&&^Lv89tGY)YCUCI`Ju{gm8#2QJ!!^|u*%z2f-$AL6=4<Rs*PI6yJS2apC4pQKw8iGe$;j*pEYVNm?=V71SVbmwbwuMou`y8s-_dR$3$uB<n?F>VCSIZg@+&lmKPQ7Dp%jy;Apa^>G9rwJWa+nSeX`S!=M1RUQoc>fs04?<%SA+nPP^lx)_d^5LEQTQEEv@mX$)O5J$*@a=W|=N!1VR7T=461xV-mZ9G4<PB4f#W}l<aV7UXLlW`Q$Rc%&`W%@mHZe?8*~f*_x8I^U_E6DgcHzWp<HLb@MMsPP5>*Cg=kE+W-|v?kb?Hv9fpPWM-<T5;*v&ruU3<dZM?5!wNu&YEvE>qp5_0^sq$&F>cclSeRL2u(O|K7s*&Jm1mW_pbl)-AF~fL(@ELZz1YHNNyO4-(%^wSmIj6&zgKiCl&WW?UHi`U38~3Yuo6wFmO6%B+dFmi8|(Q9IA)83kpQ~IdL%I0de!gRwUWhz)Un8Xm0|!~4=<J-V4k(ue3)!8wBrVjcQO%(P6nD0%hSazl!Yt#kf%UwRFLB77c#b4VF&~LlR^(Vf-BU(Pasf)B~p8K!;2gdn=*x%tZ-d4^gndy(oD9LI<G*u@0i}5`Q~cjfo<}#%(HpR>g+fu8M<hN<xL0ZZKc=V9#6;%BOGLR!}H5~X{c$0PmoSbVZ53G+7`Z=ctx0)z0?Gnf)-&-7&To*X<Jt@xbj%j)s3E_7ddF4z>2tIG%>&PZ8cHiV#Si0N{qJF<aTULTV$6Q;94TAANDUTXS>8p?fuak@0{rnq6fV+WX+?PYxuZ63%pg0goIJoyYBO)3bN#ChB|+V6FaS?QX}%Y+?CG^TQ}09%bMPYp=XuSJqNGe*)BZq!@^dEOOwv494(6OF?;kR3+*&IRJ>+VW_U=TN{9KQTieSWdF;d^f_}%wcz&m9I#W!HrVK*3)!-be!m*Kt*<g4jBZ$lz(>4^<3&xiv&7;+`J4(_}@}Q$<s{oyIVR{)yB4!53EBU+CXF6u>2izAgcr0@x1<adDZq)rdYi*!haPSObCky_l%N9j2Rl+~P^HOa+%C#VHf!sTCdP!DzKe8a~7+ylF$9QE!!5H?W<OxWTN$Y<LemB{v;EF7gXRmg3w(g>_@oSdAwt@T@wQ{vTo!xPhQ^dl^Ih%2g$fk>2ZGyl#Aam*Pn3(cPJVZb|5q*4Ov;5I_NZ9Njuu_EI?`R3gS&dqLxO)nhdAK-^Y~@B>@JS7$S0j4t!s(}S{Tj#Q#$)T~>6`7Nf<@#x^@D{j+{7NPR6YUT`kPEk0VX|1<&WTFQ5<%cNsax5Mh!edqiYhELk>z3N512=z!fqQN-C+lWIlNHEfgG1(mvO#@(&quklAo}rUe^#tz;C*%my`WU@#=<5#Rpesbu6a$Jiyy37Le?W=rx2GM3!e%Ny4xS7o-M=O*QYR&0+yEjfWoJ0>2<feWl%k}n`C5RH(lN{NBh?y+q}-dc(p6<UM|OG8q;I@<fgrfQih@bSr^zf|@pja-3K;q>S(yZ>%oMi%Y1yVYvCMa2rhG9OaAHoW(CWD=9#GD%)k*fKXwdUSJkEeuCdigr}oX7cDC8=lIPxinOGk>j`Q!Hoqo({t(7P7rAp>ikTVwYXIF{xB%)kLSBqsa7)h0b?Jei0$KRD14L>T;DsyFSePQgT3l6Qph&cC0*n_{b+CVeM4DKRcH6OH><W<R1#{<A;NR?AOH7erQ5{lVj+7_p>2u>P?ZDt93*Kj5pTJS3S-RCpo0-RT%dDo_$LA9_Py*Uiu`csER_&j{Ze)|bMjT{oPs6=1Sgpn30H{5LEc!!<3c6E{U0&BuNi6;pG))ujbVV^2W)2{L5^`OESDEb2@aUc*miGEKz#e}Xo!Puk_Ux2UU?K&_8^X?7)p!6^R15t6lrh`F-(3V^BOQ1r%`p6A;{S*S|{iE_CPaW#0uTHCE?$y>CLz$Z;I=Lt=H!aE6t~Im|>-Sx8qwAW-voUWE8P3PTNHi*GZr?5j*C66o;jPQi(0vlb)h|BIILoj)NMTjkipfFuLm$M$PGFS<ME2Gf?Q$Tw_eqq!!zT(O-xZuvNhrcrl)dmI?6^NJHr$a=~LkMQ|4e{r`ZJn~UmNAEIrhYWY|P^fZ~qi40!hqaq}fqYwKf0a?qliO5i_BIi^42Z}n>UqIoEDk<REzsKJrQiw<f0DUzjBv7ukJW7$GsUIqn$b}5V_ng}KE$fw=YCeP0ONH7OmK-_Beo3xRrMZ*T;h%5N!t)#H*=l;2Qptk{XV3#!kyBY@(N$bvnD1=&SB4Pc4Y38s4V2k)4XCB${*Fv3K=Y6d2W58e5BrtyY%#4W8Am7=ynYhM00}|^P?BK=-G%}@`5Sm3K!+cxY>;hFpaaMOZENm`OEUB+I|P5u&!=pDASPfkdNqc{fIV=b=Vgr1@sQzqekz~&_9|?*dbDQknkK05?5b*oDSs>f8QqT*WvyD_2KYP9<Puv%L`|*Mt7|x|JQ>E|fW*ALcJecesYtQa`cAPyinoyBU5B9{J!aCx9><PKE-;3T9CAJu?EUOR77qLtDmM_fTwQMPSyxx<9MeipZRRZi^|}nzYowJd_({$2+9w@u^CSdXcyU`JX*Sjp4XI=3fL%O?#0C%e@c<|FQV_$N=tR+?KL>F-Fw~^ibmFnpu6njXvs&33Ih~|;849n#o;JW8ST8W5l*+O3;X}phgazjGA4(D@1<vQ}p^<r<(yj`djl=7o_Eb<^C+sP8p}hr^qNnVe9Llmf5ris88s7tPfmz^VBU#-;scwBo-O&SGU2>5?^1VsmiKa|I;S84<+VfV2DhMyS6w6~yr6+|cyYCGTC0};3^X@8Ff>W;}a0yD$XANEJOlbaQC`9WH<0r!}Ojdl5nlmh6=y7_n6Bct{;g1HR@Yuz=0e$XvQ|1rBUr~)g9S>8BEV|_wxWiHv596Lz;V_V{^M2U(4k^O`IJ9{a?pV0%>8;)$6&px?^dOscNvs~_P3LL(1QUD{?H{o6w?BctN7QD3X2wO|+~H}c(;EMjM$+f#Wsi1;gx%oH%KMTNKf{0!hz4WIo3%6XT_D05PR!M}K2oY-n*f=t&9F_651E9oo6KUYyaIPjalDH?AG06aj`3k)VCf!52a}c#hM&{u)^^oTo>P3saK=UgrXMUEA!gyGylC;{g|xW(=bRFN85t21(+<=qB|=<8`yV^X{E&|U{eF2=B~;m`gw6~Xg=~$JXFduRcWYao+TVH&#7Yc}0~}1-MJZ7Sj3fdoiW|TB>2kppUJ1gH-N|St*U~5)Ui?wPg4qGgSwCn{6CRN*B4A<ZZY`Y?x@O;PZ{PchplP-m{f$mRIV`LS?|~hK*W{c5!I}^>G;5D;ljA%Gj|`6#B%vW`?9)`<gwl%;br{kxJ|h|W=pEKy;AxTs;}=W>z9ZH0=_8&p)Oc5Od6j}uVBm*L@U91Xgw@{})HEgJ>E2E^i~?8}4{;y%PED7s&Yr^v*>Jl*eA54*-cf?(lsF;wpN#8e4}eCqjH@UY%a3P3O}C{YXpOcaRx18t;^aVjHxHwq<&4jC{gs+}C(u3aNWtI`@YHzXd*A`@-$iU!&1z4ez6e_i$($Kn2_mqg0>e&?dZ1Pr#IaFDfll$iw;~p*E(7fHsuN<^A|V%=-brJqKiT?>ovZp3CSPb(5yyi<JG=Fu_uV`@?!8Co-P|sPCdPmk%X7KIr76)HAnevzXn!oAh#8}}S7C*;>d|jP9!bA=XL>znCMnLczsFaqwuVR-aTGPKczRFHPh>;Z1iaWl`+Xp9RRv6w1}no+p=P;`!;16xC?*+F?)eg>#wB7P26R|V2T(fKA8jot#=m`LL%f5*$f+<S7h5)d-YmBFBG~M}d>5T&Y0Cf>Y>oLH3b-y60x%}3xSv=vq%(siV&sxRHS1{Y@G6^q!F6<YOsH0EYQma}U}>w;)OFK?L-wW!kmOb(+JCB#5}D{)ltos7(DItdozjW0%mk77ez&qPQwHp=8r*{Sn7uG>L+i4n0a++S;798=RNk4P?)`Qi;n4OtmQhYFZ$s${?w$+~t`hyb9VuvaaP{gz!>HWfLaeG@BM$tOTr2grAXG6FQJk4{Jvg%k>5`M0IR4_0t3tqC55eK8X~4rb7Ag6fK2bmP7`xNj>0^qkt2cf4v#1<0EORw#;Kv<wgBcc(7S8hU+78+&ZnWXpRT^5gpvr3Vc)%U4S`?*KAETq@md}>%HT?bo-^qD5JEY^Fkjm*k_8rHdogZn8@X7jPEhRDOp%{#t@CtL=Wh?lq?lrU0`45)HhL%w{{d>F{18p52Qa5nmD8I2we|Sc3Xz9)pL3oQ{{Fz_=)<z43`UTR59g*R`%3{z$ViQSn@xh0r>^vPFQd=3&Gj=uV-Ys>kkrd;TF8aQ~Mj_{s(+V}hFbgR@iFg|=!BbLB3EU7R?b>lZ&}-=M@fOLsC0ZE)bnsMW2lq8>{%CeXVUv_X>LPPOQpUJ?#ERJM(b8QHuoz2KWh<SO8x8COgBV(QBB@;IJ%`sjU?`Ax>p@baT2KIHkbSPJUC7GSJyc#xxC1DZU_rx-eM@h9aBQe)OpU&&!bp9X6i%Rc4+0CZ*tf#SP&(+Z1fSR<2F>5LQno6?Wg|@bgQ;~BTL#=cDC-ny$sQ=U2JDIZPwOQOH?cp61M^xERIc8JC6K<fa(Plehgiv!Aod+r&|QlV3GxcmCx7Q@G4ROn>fnYd4+a@@;bvX1Ww^7*__{@L98F!(fJ+K9ctz$7ZM?YFUJ2UTs&*6#Xf{>%IG2?sMk<g^OH_uB<tT@7&QwoO=#kkk6VUWXdNQxEK4XD`b?>3_C-o6|Ata(^+cSS|F{2Rzq#wRO>}RP;$hH&s_x^R5t2B(dp1~eL-4$u(KF<s|Sn@ZZH?aQ1%7!3xy15F|vzAmb`R@z}%?@dB?-7Gv%YKdYV@}d50ab~?5q+RKk;W5=pjT58aHu!aZQaA(MI`8E7xdG&gvJ?LM`jtU1;GW1Jb!LB)i)ZPQFKkZ)Zovsd3RcEYCnG*7^r{GPc@DV)IHrAE_AwEp#-G|D>Rf5&;Gug9e9jO5<_&3B~_iX@TiU4slpfxhe8rOcF|3oa1AD)m+uny`-|w?RQ<LhBlBfT%Fh6#*Qd%5_F2WKR7F&gt5Bu_7+dk6s&zWM0yjDH$aPf$hPW<e2sSt;)!;u$L)NM{lL5{%qoK0O-wRt`+8P1wE6uVxS@7k-lV?Gw;@M*V{G1*X60c_g#kH~9nsJo7%Dt2M%4<iD2y9mY2$%QA08{gOqSjDnRvAB3Vnh&q@+jon=YlS@0?>KMJ5<($)|3uFtb<T!7mfECmVCb;j6=A?=Y_*?wcxd^>Jo@h8X|Rw54rUWXU8IRwvhcsrP_h3-q~s_B)$8|Wx!Cu@Cf$Nu?Rh6Fr2hAanm|jKi>Vsv{mq7Nyt&AK^qA8dqpkd)DM$CS_BS<PWuN8L>}Tfgxzw68K2>X9y!-s#-^?`I>EpBQ4$}*Li`KwJv97};v&$lDFNyKyt|0f@*a>wHV4*lePY!A^kl{xlqxV|jnvy)A*(fDDg&c_CX{mT>Ut0e(6YP7i)fVAwW@r6_x+!nrg5QuT2F>T3$u;61+5m}j}2+I!BSypB6FM4#010xPfP(Cl-LZCSo1w~IppLUND+EG4LirAL0MS@6aju4%y!z;4VctBh~CB+$I53*#GTyRn{-x|^57Fo6!nq3j{X}R1z#%+5pUZlYObUALwdn8!WVs4(!E5#kAvh;u9*S-<X(M8B+{=b)%TWE+3C|bbu{}E#2CcAH6<A*0DPhO9R&OKuOx&w!Oqn0^dKb0KBk%1&eVDeaH&b3-#FDWWbE<iu5h>l0vJ)RkgjWh2A#XwD|&_ISaOdUyQjfg$r1@+#SmpZtBhG-n;({i2;oLtwsDl$aM~EIKA`Sw%2GOa&hENVa~X;zF3~JK5FhAJ*+YkIJV-^#(IV!|$5nd}d=B(S%Ch`HR7{0Q?IB<2_zi5B<W2J#DV=w$qXf3EP3UnlB*)$ZyU6E}m$Ho|yP%V78)%1MWt6W?%un5F*(AY%7q67}cE|6%wJ0qF3K0fg(Pul9HG#2(8v$nWfKe<yk?fQ{Ql%E9>TiL4%H-6){O~sxSK9x{%<m25E7>dvKdOBj|Nms7H@5Z~F8xR<LIyqX&<6U@O&Qs;YktP#pJGdk7w|<B9yBuC72{L1XH-?GFV2(nVdt)$Xj?r~^xE?eH0u2*umS9TLH8uOyO?ib+L2_90X|s;SwYvbO|bO~A7Of~Q`l-38$nF)x0VpQmg5w3xdUUSP)`-{1x?{#y^Th7`2NS(kyI0+Zap2?GH9K)j~F$cschuCGp65+ClqC&vhj!1Pe#S<#Q{|C@x3&$*ld3|mvjR?<ZJL6a8B}mfg{(D+%f&3Nz3fZJ1V?yknUHc$;-tCYEN7L6*u&dU{uhf5g9vdQbfkovCf?TPT{}aS}K-|0?<vlTTqcUYCVgRTL!hV&niIBP8dc`g2EEec(cAJA8)OJ8}o`_LH3!3@chH1uozEOUbpmuUc%0#CEO>L0Ds~TuABv}AA!9v;-vLBAi$ekcvKjC$l0kAyc{F8Eb{G3zfPm*Gjym}MhndnyF%P$>la^y-GW#LBf{?(N`MYDUy`ITiFf=ez@D4&b=YYVHjY{g`8pRNk&&l#O)IOh)vX*E+Zeg3P(KyQNwo=0YWU&_?@Z%A?buUCCc_PrX;uoqgs<EnT;JcNkull|u3Ks-k3XQaR#zCcUU9P&lJqHKl=`7C=%ff0b(GbfxcB5037Ij0s#Vpv6Xy?O<HIhJAUa793)8JYqS&D{?d_Z{tx^_O!hu9f*a&cDXlguqZBiNQ#~9Qb#TVtf7rJzYuWAZ{Qo0$Tk=~h<dB>Yf5rnf0cANui8tt*I$x38+^c+Qz7kh$oq50A?2~nUcy(!9ktm+vP;zD8~xuFxQ2&1mzX%mq?N<#5^&$--*15rf940&X3Lhij;sDGm-tv|Yuss^tr>k}bsi3T*3|6A@XNQCbVW=W{kbB-m^J?h$)$kh+r05*Yc2INy<p(ag0cX>=vklep(UT3%NL5YryM|~9<kuaZIIiprQOLN~mv#&Bn1xWIhycB{nrd&yZ8)<qzx_yTi;ZSX8Eusq$iYnL&Ppp-M40SM*y>!TK9?d4)0J(KQC2K@kIUltE+XtKJW4<Po6~PNj#(>6;$%Ja*7`WxWqsE`*?srV$zFi|@N|E;q^xfVIP>tB%SK?nz$@^u2D$F+<ETXLGj;^{LKXhzy67U)rnpaBqrwOKJ$>gIrQDk*l{wH3p2=Uv?v;-X+@MiiMszWjk9jZ{2m?>)9l9JeGJTxSThtAWg3cQ$e=_c5r%v6flu_I2ooc?EKoDgm@)9y9Hd<GQB_L_Geo+!86BH<~0{DJbOXz{r?%0&tIJG=th`yq&7TPNb(<xM}-6Sf4i*%KfJ^DD&zPYxaq8zxssoME6CAcmkmvy=5WY<<2S6ON0`xYf@`L543#(v|!rpi<^FUwUnhC)0NpQe0u2HY8e<f?7+`*5dErO;eElkm&&@H~-cG$r+W8qjFlSqos;f;U8c41@d7KMh632*oZtNEjVm%oNVIW?LTD74dYQIq#_I;7~r^(1cUvFB?y8>Zj9;LwUM<r{&4xX`dyS>i7T!F%oKV!g~(IiX`l0@v)z^f=DkQFp8q5!$7B|;0ck_+z0f%|ckJ`yeYh`lbQPn*yU~m*ku&jb=(oG%(}ps9U?L51f$r2m-T*Wwb=6=G1D64r?agWNz`6}4QpK1Q8IFKoWZ7ltU*{19o!n|30seI~{xhTO$kIUEwXAE*w=Y*0P2!Zf9XCLv0=V7&ohFZVC))K<quJtck&QJmOQ8cyc7?j76eZ#dUix{g37AeOMS?oM>&chq%!SWe7nn|k2vPo+Tc}-+%cR6Ux41Z3%#}R6uQ6)pTd+y<wn9YNK?x5jVs)A;@|Z4x9D>#Cb$ftn@l}ctl*dU^H-^)31*kiULzzTf!O{6<LS$-?9fpnK{LuHsWnrr?OTG0-*(@VTf&p2%<b1h6sFGWw^r)-4#^IZTk>%#mT39Ee5sSR5JC#Px%_O!a<4CUffT@lOzH`_9h;{mvItmyxR4XUf>=AHtukG+wi5>t=CcBAVtg<demUZ8G%A#S!%W|u(rINXDuS)EOu#1KU1&c;kRsa-K2`6OZH~ElC0YV-cf(SPpf1Yawz<LdGw;OGJ5R|A7OFj$LZ_`v~3D5d%|IuEcfK`16?lQLyyIFJQb=VP_WXW!+Ac*y-L9N&vG|T(q6o}1a`y9uHP!_4MXmQo1ZksPYr*SClw~nm@vYh|kGD}cVCmOtN$-cg;1JJZiBq~Tfv8Fjaz9lghTh8E;o@R*uE3MWvI|er%RAdNW;bh&$EL3B-7pSx>4|0SrE*})KdQy!FuPLJHm1e{>8dxMlMq59c+r@%}?AhWTbwi@#-ZOdtqTV?}t+QFyD9ITFPszNrpJhi@Ad;yz<9=r5QWSZgMg+6I2a?z}UfZPM_!V!uSW*KXLa0AfWdoAf7Y86c8@!$fEw*Eac#Zqfq08+@_9#^Xt$&cTs&QGuy(i%N3OH6_N6F7fp($+_I!sJ)^|>irW-YK1>sYRYf<=qf^oq+mnh3HvlWwc39rb8rrvR+T-Yd7=-~Em@R^wmx`*028e+Svx=%p`?I-PTch}0cumdQCIRIoMqt=9}?)G4^UuKk=4*nBdlV^xmd6oWvq4y417zarwNV-BZr5Ih=fdpoHdnCU$LCpozNmey$zQAn`=Kq@Izrw*G{u<8L&kPfoUtYr^0t`0}-J)D8GI+Q3SODWzls&(X;FC>fNfo#Yyc~*Mlw86Eux)7$K>28<_$R2SvJU+VsPK8^Gv!F8k;8cUN82w(tEiQafal~E#GT5OHs}=T=WRY=*<KgFEksCbPP~n4ATm1rezxDK1<6(#{ptkt<gHi5SfjLL7Pu9;52WAVhY7=?oj>8VJ7n@;VB$0HRcrG`SO|@j^y|qm!6dm&0;p)G6`1K-kON!I-lQWC7bTKEZKOTVS5vCK7*m>g#=LU}r$!WmXC(mRz7Rgyg@yZ_Y%OZPDiCbeSh;-T@zGHycmV)c@WWYymd&|wKiTKm<dN_As?HJb$1n^uQR_++RgqmChvCT&ZY9z?wP2_?qV>*Bm2#qO(c+hNCt+54TZfg-R?2gd(Ie{>QQtv9)vLOnQ>~LB$fEZ}sLwzH;roDy(AQl2dxWiPoHpR%UU2_)4{0Q$<LkkeQ9Zc1%2g$sw+&RMdFJ;9VAO;{dY5@oO$oW64hnxvawu72%5;%rdLp+B@>_Lgf(1@0HlEt`Ge>=$PJwKGuuQ^qOx5{g-N)k>nUz=c}D5=STciL?q5@frNt5%Cugld1^!Y-5r)_V1>c)N9CP-7o;>5d@6_mk+xL;3(aN3eoJ7gZ=J&xC-Yn8K;(u3s4m*KQwrO=4M>id))gTt!ZEZr+c^!G6+7v%F?HHRB@k2BexR{#;!N<s7A0z{IE#KijB=%-;&)pIIb<&KcY!;Ef!j@fHhAQ>R@ftd(E4#PeN1#OqrGb<iWIzcQ***qqO4_@w_{;-Yx~eiX5evJSU9#7v|nO=bST_DI_>B-50@9Lz2PHB2Q*QqbnW7k)X;H@O|QP~$6}v8mh@tO7uT2C+$TpOu|9qQSj>kLC{pyR{{pB((Yot<XSKOJfzjo#}e8^&h@VdO5r8L6g^vSJ{&W*?uWAcO?OG5%sWW=tjgq@KL)_+{lz*4<mSkj`M}ueY7nSwA1xDgEe663?~<WX?|+NKCz2+CxMuD+_@a5Q}CMCCf2&vE>dsUz+k-oA3$}+tu7DvPYZ5%<Tg|~dA2^81P#K`ksO*f{6YN8)2D>4DdTCH2qaj*`M$R)jIR&?SY|l5F(Tq`Jkm8bL|wZYWylGYif&H?wUL!_)R=6MI4_fQg@471;t!J4r4vo<>ybA+L!A&)zCR_*jfB8T!~Uv2j=s^PYT*cmrdvZV0C>jGC}PVaszC@C`ww}RWSprXsf9%$3w8pXT&UAQ%Yo-9+i1q%V4~eJ#aJ~o1Hx8z-sUtt@~G?U9rTj0{A*?)f`D`$vM-<N!oD~<e#M?t(!Lpfuo@8|UM(x;XO{InwjTLYk}?h@#mOI$wqT6k=FDWMehh6XVV1LsJmL^pU$p=*yEP{|pJBk$?-a>E!d^1<lF>_QWk$smL#`d~Ey>VA=cO#Shct<vtD#bwuehRd9XVw|+Be&U)$KPL(fo;KQr{-4g?PK9d{0Q6_B=_v1hi_+^;8Sw$w~0c?h+}mpRNctS?B~)s8oGtqrHt=-q#e<4N2c2t)*lQnRg6A@ILv3waE|_JL8sagS4~&8rq$kK;s-Vv;*#7tMXj^dWW{3UnuX$JM^zmw+}JZ#Ko3m*-mqvIf-}Oah%s^X;Ldi?K2x0p+9SpRgSTLZ1E&84J5J!=_0yoIS#u+*`SvyS;n!_0*15(eW_WYC1$ELewd9jV|>FZIfx$|^~!=wt6mXR^=yW>mYTZ)NYI*(bn=76OB3Jn?<+SYyc>gNq3bC60J-5DZW!3KtERYg7G(et_#9!}T<WT~FcCA4+c?}&I<OL&@A(A9<23`F&FZhC_W<|sBbYUc6wbPMDEkrYL}*@1;jFeU^hePH;v~7;Mc{fN!yJ|*LbT=(cuzJ+q(LdoC&lp;-8KUKFDf$_1UrY7cSH?r2~&!ns4Os7FSe*XB6n=E?&=MZDw~r5fBZlBBrVVN?SibPD{vn28%s0mgkgEN+UlFF8Cf%0zd5y}%$WoVYh9>%dixB=D<Sf2jLvFl=rb5c!XWb|uwffYW3zIwVrA9}R_*##s+`qcy;{Vw^=hVTbetiwsy@KtX@DW11Z<UcKWy~woNS=ejkQQbjz0ngF{II(N8X@B8Yf#^UOjWu3f$cT&b7?PIR8(M;Jt8#pU$%r;yE8j0>b$?IAWFp;Sf%r*`$5?Ub$HCqJyr)&WtO?S0jB15~LJIuwqw32dHm@Ygky8PkFldGzb<Qv$UG7YE&_116B)&gIemwA2bf;vu`u4f<unamxsp(f(}%yVV9cQDG=YdiZob(_GJV<ACr(%ZgN>x@i@RxwdWHbbIc7k|2^xUUeG?>Bx%7oXi55~_Cna)*FgyB_5P>mcaVf<Jquo+kbsE(BTPLswk))tjYE@*I{cn)yI&tl^muRzPjNVw0jpA7sP%W|LL{3;4>C{So3O7hLzB$wP4JEJga^G?!3jK1K4u>T2KfrF`XSYug23)HT^w~Nh{*||T!CQH-k+c`eO^>)CyWSm@DWVKrj_-~s0f@~r1^trwG|W^+`A@lm^9e1qIr_-_Hgvou~F>a2ZdrtY%Y4sF!S!Yy`B*@XX4HQ2UP8ej6X#D-D?R?>x38Kiv}VLm%4qSuxns^wgb@)`|7YVzamdkVUwSfbTfIG6zu9}qS$NJJvvctVJc)fu1@_~EH0?{n;D_omUshhHm3D6h|0U7kK~mAM-NZbl1l<qQ4qQQ);dZzgLC0Mt|P#7<}}|;L|NLq0+aexAL@j$%U}}PBo4U>G>Q8(JMa`LbCvxl?v=h33&?JA-I)T>GTs(z0^glx2sdX#<ToW1L;ZC81dS;G18Y-u1Fx4UR<FWKP@w(Bu#I=2TLVM|O>Y9io17=?5~4#ck&cwLy*?fxp*yz(7kPJqZd}IZeQQn@ylQ$KmM9NSAz#FM`aJ2Lij|3CquipI961VOzid;p4FS|_Oxurx5lsF;I>HES#--8z11yh7MOXUaqHS^y7imRV+gpj12>QG_r_QS|lAEI?MM`sq`o(g0(aqvGAi2h5;tu&72T_$Gc1k7V)tH8Sjg)|1=Rp_j8UU`Cfq7B=!nys`;J^Bzd|DS<CbnkIBgZ(XT3?OYcSmoR0UH5k^Z4SRvYHjEX+sY2*5X|heq~1I)<llafU=4r`oF2;zmnR7)3f|PcJ#4m?}4XIR;n!Fi)=VOph(gt?)AB;J+cWSa>raxGD}PYGvx&vh5jB2vZNL1Tr)mEG!8-;#|Os$uC(#lD)VQx<u5*mb=c$SDf?%dZP?a;6c0)0g?6r0YdsG2^vREkx1Uv4Q40J%z72g(vWZvXJa*}pI;>xg7-)lC6e_?}O}gN<Qhb3T76m>^xsrF6>;>;mJ`vIkMWLp6-~UogdH+k~go**6>PcA2N;iu3LL>!;v#Da6C;U0-3M64(4R!O3X-<rK&GgGS@#c%4ElJd`>cTo)rF|fF;&p@L7d8KI@5kO;nM~T<TuJxf=<{S)xC9?NWEx8xK}wDskXzlSiV1Wozz1_+nO}rJ=SZl@*4j%FMJkB2CScxDC0=V7$P?!cehTsD?6Qzh;nX&MU&}=i9}R?uNkk14+k_BSaD4WpR;}1mPL;Z?Gs73%C&C8*4Q*=+f+=~gnE6|IA>jQvO?N=`wQC|deuR@635ZBqD*nk~io@L#7$_IvU0ce0x`(6TAau9{HkM7yC}We<Mf93ig3g=h0tHLVspu&(V0fR2Zk|bC2CQ(Hen?XWCdb2d;&MZPSDbhb^#z+L(-1nlqos*<!(1xRz*Af`PJI|z-E^b75$a)q<2UJu(o?3a-Y!W+>^qS=BAe3>NrPQ^>G$zehoi}q$ppoZKCgW=Ai$6OTTXV${+ZO-G%A`>HAwsM%eq89(N@UIVbJiL!aQ$?U)cW7Rjw&p^GYU+r2;00fGAQCWLV|%heI|d1pqZLW6bVQ0k?!wB5UDAOQLUTn#QcWZ1BQS$iquZYp|$QtvH%fVMiw*>GPb26&df1x4oVdVXXH8Sg~y<MLTx3@}XxjDnV(dwgNT)qR_py{ZlnV4qcGT&IKES#TY-69eS`>Gi7)9tH&d9luazyl-r~992IK9f-MRtT{4|OiThw^POQR*!uWa?oLiLHBaHs2w$QiCyub(`R19J%epCm0i%k}8<V;*=WPlvls4xg+oBT;icR&G_58W)^dtlzGFxBOb=3^TG_B4R9!?8^#9@Szp=mQr>x&f+!rV%_$Z2}3>LAp42nCo)4nx!=#L4%?WHy$bQM3S3)P=jFj0zPzZ@sSNwfITYcUkS!gKW2E~YQ_`vE@EYo7Qy*vd#bxMuZRKd;DXn%Z`q?1UJ%AF$eCHVCjTAQqnRXRhSwO^lZ*(SNp}BB5{Hmp#|E9y5926u8ff$#<0VO;j>?j5?8fkt(aV1Z7Wjw}bA`q+r_GlzSu1|aSu~EbiHs1R3NiMY0a(TvvCjZ=<*9{COQ`Ne7ho>xZv51T;XfL^HJ|OE1hNN@Ohuv>WE4?703Hy~4J#L(D(MBP^6J;@9o5)Aa!s5dq_U5U`uJBnghEpWI!LhVEP+O8Kv%p@^)#*tbuoOZOdg=ZYzZ9@EV@bceITV+SFqD{B6HV?enW)%jJ3KL{bU^IM>z2}lcH7c$OB}%rmsoTfD=E*X<UQgfrC!)`wlq1gTViR%&6>fLi7}>f_4WjJH{Ar<1~^+no^kSD793vIQgkONiYQoNv?OfL4*uY&?;bPEQD{4v^^JyR~UNZYgwXq=XW`Z**~^O;VIb6gVyl)>dZmB-}#2_qaK_T#acH8j$NvFv2mgjgl#J$&5{jZ<b{f@$PSgs4$=S&+*yOK<*cglsNio&asy9c9Vt-WX^yRkF-`Z`VTEl9hYScfh}m6h1Y`jcE{uZyU?fDCOh*MX`f+o?^*mS-r@F`pgh&F07(d86jF&oBwiN`q76`s<E~gI0E$9}MjUvZDU!mBF2-iq3Xj5(xxfI%=!@tJaNajru9h|7khyb`gRBud<4A<fgWCKXg+B^gYQ{8V8G-8^E%?-zkLGUe=Q*n&UqAMLI`4RaK2&+uCH3dh%N`EA5!e+aYBqWvW&LA={+7%Rrf}$RSPG4?65I>{HG;UCvYI{wts0=d#zQm<HXQxP^G%;urs=x!JM7hdH>=@BgpsGx#fQLnail!SIdyc1xDmr5RiDPDplvd@?S|votu_}O%VO~i5-ass$(J>XQRsnDlIPvrs2aV^;I{6Sal=a!v=_N_$<1XbWp!<(=li+6n!w(WJ(yR%TKoWW381HF-ojUI$Smx35&2(@qK{3;^a0oqpX>H>14;++E>wpe~)I!j-(xYnDOB~f_-;)oR3JV1P?>#?!0}D>!20quy$SxPJ+@f+iHpu4s>E>7*Z^uY)M*TTg@prYVsyd@g<oQgSZKz5t?uXLSME!hm=ZYzRhVr_PKbjiKAtC`dZ_`_fKMBtaaF*|pSe9vXf{DDtwbyadUu-6J-d}>JcDtImd{uP2RXT88VX9`~RK`(EHNMOtK#V}vU6oJe`UMEgdJ?;?Bmyx@^QMn6qP$!Sk%3idd`aJ$A;>qT4qYH>z1e633}rJ}jEq2hk2FU_6e-pLU!6c}W8>*K8113gIJGNJ)f8#!B0$Xhpr;Osk3Q8gx;mz4dgxE;j5IE+A6&7-F^X&VBaj>rs7e&`$LE!noKX8h&HYDzCic<I<|xOh44Qo|FRY6?$&J}&InZB3E9@^AogN~jOVnvFCZ#q^+vMX@+uS)ea1=ZW7DS)1Q)tM%{PU1CwbBCT)+r}x$)mzZ7Bg1BE)STR^B|Euv^NBk1O+u4k`Dpk<}i%#>07}Rr0k=(F#Z@gmyV{+4^d`f&sG9!Q`CG=;bd+Tck<ni<em9Y@^hI6p7P1e!CBB4h#&f^^T&{@7qw@k#RUWl@6ok(L6p(RCu$AXNxu+MvYe`QFg)ORb5{kCqO(6-jMAYWIFI}wnYqyDV8AdvWY%xrgDGg%{fvIEn&|);(<_x}8h|Ru<ni7S9l=5Hkp0n((qTsSLoWtWy%WJ&;thb<78Z}ybTpX^w*=Ly6ltSkXbB@)7n4fwq>)3<GJVkMxLWp5^eTe@s6UAva3PQDv|(&Vk8?$EA=-mN2(95+Hp7)@Hz#IQ#J=lfuyF~O@FG-{3dMd4F_D$B6L@7}B@+W^PgI5X4QFBes-oXg!B6Ih!!j47jkNUUCUnjcJykFdMJ537Ag%QJDJaHeRN2{W%64uq|6uTP-r_6>Q7(lA!7)Ap&)NFA3=dY9lo2vN<_!Qiu;O+<2(H)|Ivns+1gVpuvU5dN-cY%E+A~{>(8kKe_L1irf&44C={~LPAAC4e0}poocpU-F#$>9hNc7HMvT57eQ;xSsABG6GI{5yf5Ew^)fg}*)xU?20ZT$0{meCvm14giQF<|bM%&)@qfPLQvQ9oE9R1oj>{dQcO?==QRf(8q-8F=v}-bd*15}Q+4^De+yE+XGh1;Ii>szY?lU%_I&OhgPpfxdR!@vf{<S}u@cnZ*^k$Zek$h-G9E0?4mZ^Du5kd6ZT;LaA8IF%o|1!K<R=0)k>u%RytlRTaPTdT6(iMZ=wQ6k?U8>Er-dH)XOP1Pe;#W|7$u_b6O#D;pJ-9zJ{fin`V;IeCibi`LF*e^Aavz9f;`MmIsF-c#ccP#bL*vL#pe?zp!fgzw9cKrsocjV6ou5vtbgq9Dxu|6hbOClfG;P%m>xgv}HJ{=6oYSV+hy!5MAo{XsA78`^zW^`K@&kl8Y@NiItGb@70_&K~4vBD5-P5Q!*CVr#ti6It^tpg2s5!jQBR(S00g+AJatQEGh5&mvW;UP{u!FFV%&*$;VibT-8corX8xA`_rR2|mNh8A83G#V>EUc4>*)^7(A3*=STZ?zpA$NBmC@tJ8pWgQp3MhfzAXN<*u-lQ(t?e^j+#5prsDVb)%uI1v{p!|11sJE(0sEzHd8Uy#O`mJSMCSP%l}a3^*aY5?VSAMLR@7{WO@ir;6`vL(c+)MC1ZM7u}ABKnmNIcl|vWLY!>pW)>P1;bQYULLb<)^HRz$@pwLi6bN=NMK*Iggo-E?bL}`Z59UiW~N|M#v~D3=FMoGJIPA^ILLE&In)~q5I~cvZdh(6??5PAEalI#mieNTp`dR+fAAe=$A_A@AZU2Mj1fw)13*!WjJ@XLk>s0;bA9iJzx0XQ0{dl{c!LlEgn@He01$T66@c9XIIx0Q+eEcPq{u+^u5N>dLXIS&$f^e<q$Qa8*vvO?-v2+z)(uI8Vl`xuOkpOr3U#yFzi$iGoV5srWYK1ptW6=zw%VdJq5AX*JPtD&6|vG)Fb6-zti_?~^b`oTLAa5KOabGw<beX6(W!#*X(#0c;sZ#PNF!#{&T@Pp1;kl`#6Jm0LIOo2E<r@m1~}6)0eK3bPZ8kBhB!mWTLnL!&4ey4_0*Zc0NOE$e<BnhHS#J!XxnX)^-XaotLn`!M`uwk@D)7K3KmDopmcmM$jc7?K<bZY;U3%<shNggMI-s4ygUz~4|HrW7=}Rrcc#$70)a;xC-T-k4}y^pI3ZtWjY$rwGQ?|v-a;3|@3If6Oa0({j3qp&M%HT5BzveRpVoe9TAVg{X-p73Y5ida)+A!BjW}py6m9eD|HR89wJcUx-7}+)0{*W$fd2cg<W-AS7pPt__rxA<o?YP+o-MR@Y^_0e%4>Z)o`<0^4J9AcTcosOGc`1Nyd(eS8$TT!DV?pWAP}JLaPclz$682QnYD}jJyS+qAeI7Gn7!eU%c+DF;-6+baPS4#sb^cZR*~dl?JDv0b;b7{Ih@z;1#i!YLi>$`LD5hzV#$MwKI<W6Lihp8jRd_NusF09aaXA)k5(22i9R^Aa$#s7{@p31sg^H?IzBW0yc8x9{UO}cwIx1i2KO}*W6$L8+N)0(q$IkkTAp2AYz(kJW-a&*o<zACjwH32?TK6xg$0HQ-LZw7l<@2j6ijFs&*U!vvxTWA3wb&|)5g5VX0a||Edx{2WCNaa-uhSh@(&$t*!19f0&_!B%&+z+nLeVP?U%#>Xy-`AHqk(Yzgt}ZP^C(p{ix(fc(h&y-E%emdy?5uC79~IN)b_|3=&D*88(0i>qa?z&31#p$0K(}S#_CkJ2?j6OJQ9<5rE>jZEaKblk)6t5mPrfN;aYGeO3>i3sp8%Zld6zM)m`;atCQSB>!>rzr6PUB5?(P7X9<!cHT4&q!E<0SkBc>03Gi8AmT!t(4j}K@ehBc%aL%e1~V)>w>SG-fCetme45u$J|2D+x)thHKh`gtDc2}be5D2_QT9I=(ljem5R<4(p8aVq#YKF2SBSTbgNL2ehD?eykWPuv0BfFF1?+0Zj{^cdq{Vg&OXwrDY^^AKBaBCtWG$FAvxVa>(@$b(%-g4CsNkkf?BNwz)W6Z`D0wltv(Y7QZ@nkt@1Sx6yYd!I2Ef+%osI&Kca|EAwj8B;vTqOf!CCbi65dSt?i!1Vg4yH(t#7mOs5=|zg7U-qw;~I476raK!)6`ntWMr#Rpmh!GTGjP7HO1cSyWJ!r{{f9yNBf^j9J*2avmKHgp2|G)2tYsS-_5!yG-r|NKDj=)|w!<ZQIDghv<SwL88XH#s(ZV4t^4N*a%yzNXG+ONmliMdAOKZ?S^^qnu+&VVAi^ktN|Fq151~u%p2F-YNABc#pwa_^_)t+ib1@35RHs|UG`}igcX%vpWr0p5CE4dmp~v!#3p!}$?}RyP4}-A=ZG!vAZ0RfnSplGcOx2AvhOvUSlPTcRb|L#2G&6OFti_6<(?YO6Yzb?g)Y>jYwPI-W+kt_iUwJr9<0tr!LF7KnX%<ugy2?s2194KxLn9&xEznm6dV>-wuZpKFKY4BCXh+B6wdbUc=!$zPNY)_Q%`ilYep_<ic93UW2dyb=$*aZMAWj2vo?h5`%m<m$NsHDDZ8qL(;E2(#JKM%(a8xm1ft&51;)qU0zUasEX%v7`uApZ{zE*8x&=TD7FJqlG8B&m6Ar5u*4yqILmdY+2^_4Z?Y2VUy}E<ScH?%gZ}vu;U`+#}>BO)i)fucUZ0ibGSI#_?FjYBT&Q>ITuW3)=z_ceFD2b+6D2GS+!@xnI+t95N$tTs+>?rV^<3km!z1o=D4`hdEw?m<&KyVkbc$ZLYL!I^ni^918j9H3M3Bq58NjYRCoE~as4akYOYL50iWN!B61Dm}4;FG;o(R`dk^Sbd|_Esj!4#qAfg<qWxkWDwJZQ<nsz}CcE1u;k(uQfDX4>Xd?QEM_Nn04XyDGb>jcLs}io6B9S{;+IMv<nTjXc#dhrwA;6rP|H1b-d6b_bB%4dkJj+in|~-`TWlEdgFQ6n^hU~B?2^=g+Q4WSIf%;OenWMF?}f2BQQ0tT@b~BypPcLwI}G0!rVUd!F2s5R{vJqx_QXZ)WyHzOnBD|Fhlttypw0{R{De$l0I_mZP8AIW0`QZHv5IuoN$GB1q<7vX{>`>W0GS^)I?agfgOVKm|MW_>s?H5c+`uYjZnFv3Rxn<A2-Zl51~t-+e|7~aot*$B5FG@`xG)5)f$9uqLq`*t_x8+hZ%?vz*fEeSW-84Aw_ev;CR-qK^-0Iicx%fsg??avr-b<Pk|L~1J4OS16Eo1u^~Zb!163wO|2Z7^=rK2Aux>IhE&P(d~3Gc4qfIB+xMmg(xD*3!a3KoVhaTFIUg~n)Ao1FoI+Mv7Yf+QX1Oo`IWNbHp%zMwP&n>%NL^D1D06<sFt6s2jlV^oZSh}tn*W3@1WbW&)v+7P2Nnan7=<Du+iL_L77tya(T35N^CDd<vjCHU!~B+s*>`|J`Om4Jo+Rn-_X`Id-^1zF1AgmY9)Unlu+P?{l@AI^V$1{oRV2ARd$61RoM7JYgv04O^2PhWTN3YeDI*6PNES0&ymyHsXqkO8!sx1EMZBVx@oKu-d9I!qgwNn^E(P!e?<$qp8NYQ2lXKx0^F&o?^1GBUOZ3k3z-ONfD_Cx$`s*G)vy~qtq|>ul@Y8C<OlKJ=F7ti8jYbZxS4~Z|`rjs#NIa7Q{Y`z~A1CrXt;p^*=HFO`efm-*&9x>4@7%7;)*?CnhSU80|Am48p}KYa1M}u6gqq?Ej9i5gO-H6en-iELN|8w2xaxa_vmg*A_97jXYPto2$S+Mu2ceE}x?8rct=Mm|D7cVy-!{dPv}=ABF2QJ_QPn(OsGAUJ{wA=6TI-z5!vpm!IvJXuJe!6=AT&OJt(&(qOJj_QDYd-92PD;7(c8?t($Mn1zg+ez*@o8${@D;r1JsetRG%UTH>KI#x|%aSe8f$`9~dC{<>*zn{1S62$Cs16sK5)F8b;=;i;LZGIgW|Xjo@T8O0!2J1ZmV?;d~Z9_Q0NIIh46<pcXDuhf@@VFV_f__n(Z(!AKoFNfEqh0yTgfN(37M&53G03p2M31!3S~zTm8JRwcsM5E%o30e|UA%-5YLXMHeOMDY+CS;R@R|K_D6&+cl^lWhzh<Kl-`%sbelZhJN4YLHGidy&s7?mlZ{4J7GQ2sf76ToOcN9dg)3wo%nv&r6|f?<oZ)Xx3@aP}RVWAaU`>am&p(kb$GmrS#I_x-zV#CSnQFov}dSR-+XFDn5o>{veC5?(iw(NVLaX^C}8KHOP*Ne-wnXLd!vTnAkT|zskBdBxP*MVTPpMmj0`lsOW6rkq@70k{Yk>!N*fmlx>`utbB_9iI3TF%9=#ssrM|-v{(NazOC+<7tBKSo&q@rs`3Zv$I4Nb9x)a_d}g8a+`&B$;w{f*622J^pntOSpCd|wJX25_K-C`fRqRV{CgWWDhkhB<pM6up2<}7|w0*e{HWQ=a)rdz4hC_UyM2daG$$yQ4DeN7M5<t}XLe(NEyTy+(w20Xu&f&ct@^NSufRzdyPGV$Oa}3!*#E>)`{#+_;u8Xs(Np)*oNQF&?W1lgL7#oh9{JbGzPyk`1oPlyfJY9asfCQ}$FaMB~uOa$4w@XA^ciKLOQ4azm1=5Ag!jC(@7O2UPLR#Ovu0veubhxRVDKyStBnk#4qXmb)RfAfB<<}u0@G3FX1aaVuK{R9Ei<dyba^kdW5!~`V#5(v|C{!uPH9MG4TA~l}$`eAS5a%om#7pXSvyT~?M0R4~G}t)`(0<lwhnfSDA(r_DTQKJUwJaL0IeCiOSaUhh|HlH+=1yY$*kD}Z9CDSC!9QS(il`<0qw+5u1He1#qeMR%0=;|gyOcKVA$DGq8dLhP)6T0?fMCLhh0>&q4Ed2fc9f?d4oB7@E?(CY>_M>+-Z`_Z(B3UQ!qw)m1tP?uTUTE#2~@Ox!BQK;*<2%~K7vm;<|LuIHwK|_P&e7^Q-zPz5M03+1i~CEX-T&dcEbhTSYAGNLgV88jkkp#^i&nB`|r3A8eGgq<-O_v;EQ&=BTjb)Dk&4O*VRCa1&=MeTHZBT{lQIx*N^@{R2$cTHQ|16a0!ru*#NuA!~3;{L+cHcwKK}7_^1Lo1@=KpYG(i@2G9o)l=P?-*3>b+UuN@K#DsL9O>M6Rv=+{9$;Z?RkHg#c0{gw1K_oZ@E422i<vyNA0a7GVzdWMSx%Y$q*;C`HYof><1OqKZRRK>US7h!2%8#uBO=LdZBrR9pQT7II6qTz!8t&Kz;S>L;B)x>{bRr#OZh1eoHl}4b)Qu)Ph<o`!A(B|+5re~|{!un|5ceETqcZ+sp;m6ET}_!x)9>8RN%7j7H0H%!MDYkodzl^Tph9qVIza9(6OBcg>8@{Pf?y3KYfHzo$f;1O099cMTGsCx8bkS3_R9+N$Lh5=WM14t-b(~a;nUWjiVRYMxnrg+VN9p}Zi1J&Z-y{0Cv|E(t(T-<fSJwr$gAJjmcm*jO!kw@T_J}qUP;RcMpHYC?S1V@#?L)9#GO6XV<%ENJ_>BQ1E^Xw8mVf)9U<a$RW^F$PR-b%XYz+Fq{$kSjDx<8QtI*#_E>AJT?HFFYq%MNif}&u5sT$yFdJ7cUFk!}<zn^)T-ZfObb<V&y(3F-=)JvQulGs9H@uLKZU#k988uz=V=dRwD`{lB))i)oYDbC27#?nugSG1agty_*lOk^97=pVX3&1<!^O4`=>YXYHOJPBdU5?+{@kfJ@2tyg5%@OVZTe6W-R9Hd;j0pPW<@RT8w6S8uKE1^zTpEax`7;cuM_ET<8E#XMhAt@O3~o`ixx%j5T}E6zQqkC>xje}r?G)B*ZpiLn1wLtTtv(t$E+5dhJcmZ*y-}k&!wdv_@$uTD?lU_I2@u$P!M3}(_9(rEt+hw$Za8phD4+)%g=<tzy+}=Rk8VE!b|8^LnFc~tOd3cYnG3kU00L1P3M(uQan(uC!DAq}>|Yx20=q;PY--?<_5{5A)?)3mHjN&fUEuGb^fLO^_yEvks3G45*Fu=P4Lnq>-#cP?+|qi8a_u+t!jDQ>Uk?GVuYpi~y{#bck;#wq0=?RPEANwo>1g1N7N-~)f9Hcaqg{&?aj!VzyLTYw_c0HRf?fis^TheA?Vg#`0@%FW#<@8M^)>u$IO&j$z%ndmRD(+4s8UU!=7n;+pOi&`m*S>2a=jf<EN!=60+8M=zWoU=cx2?+N`pRN0EzJB+8|yP!;q-G<9+<M#G|G0xl;$=*L2T2Z>+&#eyU~Q_u)(h6+=b%6?m5$o{k`NAW@K$;~3q)*9uUUiO@Te$En7=<`OKnMFYLVmES~oznV{4;~b{EUDZl(u2P44?yOs9OXb!ASW$MALyI@fHE7!A3pIXfhf;*E*c|l6C(hr0#;WodD_N_w?5}F0Y2C&|dCeqV1g4^A(%?v7m7beH62lAKaOb;cg;PkSYn)9m=}^@CH9P3699<!@6qwpYB1ZErH-aQ6iSs*?TuNhr)XL~=Rj$cqsFfb?%mDW7Fk+A~g8^bsvQmfz4G1<32c5#4UbrDeV{h*q7cCc>)CEh$fVWsjS))X)py-XXj!chJ-N7<QNp)%e%I9Hp+3Hhs4`GOhv&@$FSIOf-=|m}zVB|CFCy<vTF4bU*Oo2-v!Rz(L$7hEd6QNC=DKi`$jOl9w)l=mcyO{OiY@D$o-@8uvvPnX{Pa1flz&z>A_H76e&Wob1<Qyt`u(gP_E2A@FOVXi}acygN97suff=qI05f6?Z0G7}|0?{sV3B@~Q?l$o-@ykJlu}={#dHa?#0+kHil(;E_c*tZ&gjK2Xc=YaWMMj^n;9Mu&<R^Uc%>)H^inWbPmWxdf;33Wu>j(wVZ@~&6I$OSNB~g8@DX?4tMHKo<eiba^#x1CNkxy(p77<QP|2IcAT~J!1d~6&8?tBuzR|9B2H1mk#IbvaT#s=Cq?4Wc}9STy!z4-0Jz6YpU63sleO-NLO_=JHd9n^0D^cLpMioc-1KI~(83id@4JlHpsVC1of9bIlqKZG{Wr-L3Q-C9u_2>YGqP{}K}at8FB8xRpqH3jhe-<4ngnT6a6*kVjb_#z#dE#JBn7X}f9pq&e9wAtDIHG3nY=ikP!?Rt#qnq$GBfTtho8R}?c?6f<pYkfVFG=t>x2b6RbOG-gpbOL&u9QE!Ixr_B>cNh=_JGY{r&R5oZVUB~n(uyP-+VSN2b-sBpI-qax&+Yhb8ISl@0D@A7y+4hidR_KlCK28&9!vnnB&XKi5K<Sn@WH7OU;Bl9Ih;YyyL~hW%&tv%8p%)Mxk!tXy4P;xA=!6#*&EtB^%r4S?2IFu*U1z#GDPy9Rs!(zGbiGR2&UXyDV`Hc0NSP{rU#NR3>kA}DaUgJ(Hj2g@%cciWx&*U4Y6A93jMChIcYR2&Gl%u<MIOH6z2g+1{*E5`7AI(a>soEO5Ko7Fvop@m)g5kBN^p&yk<thd`x!zosW2zSP#L4Uny@$CP8@U2?SxIP-X+L!ds7uGZ0dTc^RU!Ee!MS$dxAYJgOLVats+E_%iTOE4D1F`KOow2PoGl(1jmLfy1R<c~zLOJTw0x$o=o8ju~9zENQS{S*JQqUh9OvCKWvAqe~ryzG$$VgGcTWNh9jcpz-2CvI|f(Lx<iymUH;9!I~%^vL1clPsz^w;YOlt{W)`SWy9Pxx<CL`T<)GGJnS)YDSgRv$mWu%gjJ<kg=m7Tu^gA|S)cc&puW}_N2r-h?8|w^?OW@6XNnRg76F5#gC$P-vb?=mZ?C@KZLII6>Wg-T^}-FmE4adAMr^e(LAW<)*9052(|}i6A=J-!Zp=rNo${#@CLDx^_i$rgRPbUzdjW?mbhIZO8aQRiXXl|IB25b~3wnxmSr2j@t4x~Rvt2!Z>w3=;O+bfqa``BjrV<XBWF9yC=p5}<upYol3nhSB*>RtS>WJF{%B%p+gtp-Kw>5xF89vnRNr=uA#g9s`^>9CDTUhUz_Hny+=|e5o{Dau~4d=GQd(C>96z&$x<60W5LPN&UI@|XXAmiK)@HM0*@UhTs{C_6>Gwz_m+_4&wzIjAY4KnhjhD;>ptt>dmOY00?JhvH$XiG^l4E0qeNO_<+cOG<h)~p||Hzwdzfy7N=NKjxqXXx35LNoK}gbptBZCSk)*j7%il7>}TtM=|1(h?ChP6IKZ?wgTYmFi@pYg5G5S^~I^VZm_V=O#O=QlEm?ST3H0D>f$)0U`^A)ku*N73PAI(%r(1g(&4|wgKXfY^D`Z@Hveyy3nuouiPm%*&R3^9jB1h_7WVT47i<1gGE!=Z|kITSg}TcK!G6CZFMFwr$9%L5-}FaFSX~C|40^LB@d5E3qRp7s9p?1$=re-rs&(2D(=qCg*vqDS;EAII_DTja@g}ZnOTJjCf6H)NeX&2tVEQxv?Pd>j%$vR0B0c*<Ukyv_B;xQNzBsya=-?R523ir*LkgE*i+bn)Yl}SgIP*IiuT8lpf9CnBa6FoIBPaoXYGD^jkv2G<3hd?4s+K`)K)`pZEaGdDyPwxq1f&A?o??ZiVXu*8}wFFzyk;y5y>?`Ot-D;*#s!kG&(FJCLA*6+C18WgHsMj2+UPg(PDVmn<<&vNp|wNh4?Mw1!3wjp|T|hyJXnRB}u)Hm$Pvqje>xr7gEI+@){X{9b*hR@Nah44Vsb?VpvZO(rN!RTs~_a&IUbBi$d?Ji_N`N(52ub!&Daqzw+ug_JBP+$7n;z65rnCl`S%{$5bYYY_P?lk=WfE-~JK<cY0p(kq*DiC?h3xM92j8KCNwEXB59d67X=FXi}ndyj3mwchlUK${M~I8qxP$H-Z3i2CCQB@2ay@QrUVg70lO7?hzW1=$-mTdSOY(%!d`i+n9qgjZk8TKbDRvx*JN@Qu#*-1sb4YL#+k?!q|k#<bUnF4YhKJWls9VI7XqCtP2%IP_G6B7A^S7#+?m4(8xs4BIGpeocy$MNY$wRgi<rm7<440B3uJrmXeK6U<6jk+KIlXY!af|EldG$5oLT_%%Hcx&fFDTWZ|18cE(CF3ez<Y{ifhzynO$@oEH7+;Rn7~JRwh7U`4Bu+)SIF*_j7?^({+L-W(6sXgWmPFCs0y6zJNdsfIOZR@m@_eR@nXPukxhXFH*YY;g@GZ%gf_Z5Vd(Og<krWfL;#Q>2i~ojL`%jte5ksUDHFbRs%|NZDNyN7T7#<>eR2$;nssFO>wa-1kEqv!JytQuBZXy|OFbG^ZtD2oeJu7kZn6fZi|6OXYBR8E9AyQo-S$KyEwhJy_sB83)>)@l$tK{@dxunJts`Ve^XOy5XlO83WdDzh`d`j%EJLEq1pe{O1s8Ys7?2u3rfYz7_o-R6!#grqOO9GBYjDp)(dkWI-Xyx`<}b=<q@HwWLC3VK$j9gHw3T44R7n0gT!@*Lla25n)t3s`pJ27a|t`x5O@jLQz{XpH9&Q2=0lEZT+!AxN%`jFh$O@N;r#n4I}xPZ30(<LKi&sds-FRpG-)Ese`+5f}9Vx!au|67MO9Z5Wa=HRuiC{7Bnk)cD!@lqupo9YYaY?gdg?HFvk0<dOpcjrFA16KK}imR+wEU1EwQ6sx)<4qSVGk7lyeFHPx18xJ&XQA2uNPKoHO``312u!uEouGB|}Wh1C<@c~m>Q^~UW4tVSKVgJQK%0S>AS(;BsS+KDyxlq`6`*-p9ZDl8hsD4O$?ES9uaQ1-s&3S-liK^X<f&ms2h=6Q&~T&_v(!KN(n>j?vnW=vqFrl3V2RkpRDw|sSH5fQJCPG*t~Ay`(S84ru2BOFIj1mZCvJ~7kr2rp0Z2xhn<h<e1)Xo#oc+Ql=vyr(hpK0tmOhC~Hp#9~BMi-a&?_iphU+`N6qbM0PAiTRAe4C&~_1sj{n%L6<7f3Y_vuK`xMI(8n(MfBX1KvY{-8u#Hs*MJ2wbs7#TR-y?=$4p)p->cVDkdcKBi<K|%<O(8$9X5KFjVwlkd(X=I0j!qi!(V>Dj#I3w(TRi<zEmd%IJD)@T0cKLPfrVCGqBrCk^UOfC==x^kX7#w!A<&<s4fi;1fr5`EMFV~1%ak7(SBppYD2bn!nk$QNsEJGx^Y^qFj+7rwNA{tj@FevR_=N$cDzZZu&cC#fIIc(+6;5CAjZ%J`$BWrekdD0iwR0QhwEYWO<#rk#)sH<N}b#VXd5zVbhXZG=Gi3(O}kqt4L+yJpdn(~%B)hp&UXm=J6l2t5MfwEm`g-JnP(O6K-?*G-;r`XDwVTFwiGuy+DIJMo4%?dnc=e!f8#K(Z7OE^eX6jG@%+_T$h)GE#l~4M7N=+EVKLXzEm(Yq*7p_1yL$L&zF>j2-E6*FIli$oSvek(_g3S~Y`D;(vyZBR$N*l<7qNNYg5*W_qv0Rw(=qEGHFsz=(0OAIj+$ZFP4v=jDpsB=XYD_G>5?Ri=Ns`O3_yBy?Gxme_1k2Ca?<5RcTA7v23>_`9P)aE@_b}P%)lOhD9KpP(A4YfeICDs)w+gcb^Zk-qdeM3T&UNmT_S)VbF`<mdqXvi%xmaB4s<yP)LMRl4wu#`l%-i69E5mJ2M4w*4?7hAi5X-|j{?x;$!o~Flam82O2&A+p6T-u^zK|tE&<<b#@m7Pe7tp;6MDO57}<?ei0EccI61D2viUGEe7pvOMND|qZ5SJEBQlfCiYE<+Ea#!D8=e8_L-IeyLWiU!DKZo|pW`E<<3K1U_d&p^o;}XMfWL^EvqBQ{YAoClUwAW+0#NeuGh7u^W1VA3L7F)yb7I(FS9-VUrUCZ9;q?x`LRtSewXcp8_h9x@oI*+<`+d-aQYz2PfmBq#URV86ssk0N$T6*EN<?^`Y2q{+8^V2OleEc%sMg9f*RR!m-Ts_@o7O%zGv1N=t&m{*tS5sR%7e6I7;8rAOfx&Wt5BuV$e6JX#7QGfL2$rEKJAQat8h0k*;Jq{-AxeZ<g9*ywD+K=dG4ZkwRp-=T^Sk!u8@hPMU7|5Vcmcn9;^h*(;MYf7-V*$qiO#(IvNAll<RSL)gSQ^UlBE+;s#z_g>*(Xq(YIk3W+T1(s|e-SQ|9jUj_s_NsKIgyl#ZF(al1=6r!|$=Z0nm*M?65i^E?D-`=NOJ(MVg2iqBplZ9q-;Vaeukcw|ax7j$HiTd!(iDeTTI-RmJOH5vGeqj&7VjNsKtbb;|8BvBqCj*v{$wY<XA4Rg`d7+r9a)a(Is73|1(>{G7#LW)29QlJn+`uGZy(9Bv&C_s-advW%Oi;h2J2)f7Fc5cxbCJyi^nh~n%%q>}>koVOV7Cz?YI7;#!}@%Npl=xDf7$wthX1hZmGwZV6>0}^P_ef8Vv7`1#DU|Wt^G$lv*`n|kn6Tx&bBgkRiM_~mD5z`aO<@41S0)PjxJEAp?&1vM-WrWy^iZ{1~_vx26K)y7_=6q01&E%herH4(dFR}$Yd&%*lRty{b}2l5p%&pAZfvjz)#@9b|w+eUa`no@4}kFRHzNA<}C3))wmx0)jaHwSIt6f@NedLjuXg9Efmj=3d~N_jjjeprfJ2WLE2g*o8q%|Us1CgLy(a1R?8+|++}cz{6S_$X8myjwH{8Ji!Rdty&acsl18-YpMwXUR)mdJ6UqNei}<-}i4R$J0C`Lso~8PzlsT?^^5}{xS$IR%+-ttl_f|6op@C3t8YtR<V}}eeg<R_>rWz_Jq_;5dd$=J`4xhZ2sJgqqasSzug^V;45L?F7seP)LkVU+Pc1PeA=L<wx^=FU0cnU5W<)j*$z_=XDy&7=JN}p?6)%2vWKuE(s2k@(h&W#{i0&n<MMkE{CJKwON(Q!^7&^r%ZT0A;)$^3g6bLP~8(>*7-Geh{o+%3|*boH*RGA+%!DhhM*Jo>a~W4JT&i?+7T6@xh+#`#l)=M-ig*rahv0ZK-^jH=#E!7MrucXM2|hHL0X5R)dT;2k3KGGHLVD7B`fk~36-C3rf+eWG~+gI+e=NVSk8zF=0r`Myb)f?<`G$F(OWL@&HC`U^4b$3j16Qt@h@5MYqXDsoq7#MkY{QSl|BunNuDDc>p%XD4dhXr;c})APkw<F(8qzWIrZQTefM*bt5e!?@ATJ|=w3LfDal4y=BW@8L<mV4zK<ou^1Op%szF@q}QScYempoNZKQ>M#}iQASm_RyZF+Z7H%*ps6F-;);LX&=O|1Si3oXvf>|nO5w{xMbP08&#G8)LpQ^B=9qQip)5u4si0FqHHjmmmdgRk#7JXiH+D8xI_rS~7wYP$wFr#*+;@`)Iwg`K+nj1O`@@7RRK2@`4Fhn=1prXAj1n0!ArXGv#u|1bDHlkA$72pd4cpbmORp{5c~pd)i2bD4&f!OrqCfrl%{c}?NaI3MC_+57cpt4BeK9Jm3G0D^4^zK2Kl0;=TI#SaOlxIS8b=K##!m?$3O|pXoA!Ky#?f_3{iW^^o~u8X3s5qsU>HmWFg8XPIF-{5m5#jMRve2mPnY!F!tg`7C+{DWmE$ER%2}COm>Qd@9x{@v5=4SGGwy}6y_o|pQ6tLI5f0!Ebda!O18v1AFgOceGVi`%vl8T#eGG^*v4WeTm5fAG2tb3mPT_f%lemCQjpfxYh;b>4&sX^g`HEY`Oqk%ShRUxmCLajuu!OPuRWyIqY|UJy+_2+Z+0#HUsq#{Zt7jNUOpx(gX^v_-Fu|~VJysyahfcM)2s{(c!T{6Oxj&1K_XLN}jwvi-Ewpb|L5ZXyFCi5eLE+-HUmX9TNgwb@nnDfqf=tYorZzmk0#s#6LKOcn7n+*sX6fCi$r52OwU>kIFDW`K3JePO?tL%@LQe=xj-w`kyj5R%AZqtjsbL5<RCt9P#(EE4w*gA(7m(FX6``ok=XqG2{FbHCAU-aIx!?FUTctqy=n!iB6Hsv^IUbn(;Rez|c_eLa5YKcs*U0NARuYxuAd&AIT&@&EW1>51Ae}Vf=_GmyUE9S&e|uOgt-U(V_%EsGzSpKj)!Q|0wY(<K077E)6QHbQ?dIkFpWkqUp>c6Yc1^EWq+oa#&uS^KJP^BzoyDO}g^=Bl3*uE_$eD@JVcR4U;hdT9q#jjJA1x2I651Iap!cnUq9?+OVnsJh=KPZawbqCo#KbD-M#DHbik;ZHdHJg@RX?Q%`llfP3xPBX4S}JQ3qbQTbIJv%#4I9KpA{=9LdYqVd3B9V>q=g`rdyMEhVQV?g?@#WFcwu9o4+S5P%CvTl$(2(fyBzXrIbas(MRB*qn1aNvD6m277`#&0%?*36Hm*_(4c6uM%EmUkws286VMLJMQk1!MQV1xteoM^@gz)m@ZEkl;JCW<Pv0l8*glD-ED|PB$c#2*vG}~>o=|r?0O`OnVkoM*btMN|<zUjm3JsFZNQXx9j_FVV41iFSJvn}v+eChV&mYhhx4jJ5QfPZ}4^@2fWu!uT&Q@;$Wn+Bxnk#wm@K)6f!<bc(3C6O97IGD*K3kFPI%t&u`T5C2fdw*;sXm7*Wn4TD^8*lBErxIE4xN;1i{}8*J$m5UhSe0G^H-x-VhbqxANimFEY?%tP8@vzM4UkC%DdD$OrAOsJT3~>a>r71FQELwJ^_e7eBA0FFj=UmCbF(Cc&2Xg$TR>)58leD19(xUX7c-1_@Oa$Sf#_ddQD!J!RAq;i%uQV@k&EwVCaEDcFzsJiGmajl6uv<795TgUn8|&_f#gtl@vCp6TeWI3A2D_bZX4dBOY1v{LS2=Og=*v6;iYmcuV1zdXX=YnOPq{RVr~_c7p}rJJ*UWtPuawHsl^!|AH$$7Xi{F1SWdC_Uyt9^ncxoP`Ca+u1JA6LtyBHKTMl-sou2TU-~};zMr0-5GsxuIQ<6!TOzcIc2##zLRFTIy%_NA*#BE?$y?Sjx`UOerY=DrX8<IaFv=dWF6ft6m5NJG@=h<~@Gxx6yKn1=djOyrs&yxLv&|#l1sQ%;*$-&ttcNzC*zLZX@;6ama3<m?huwKNn|2&P6w^Hje+9ri4xym)@s~+){9whP+3X;Iz(GJ#kqud*D32BW2l0ur@e00WRwtlxrEfpjxEhrw9I@kp)r_A(Xj$cGuG{{DQka8yqjzkZmzWVeo^DQ&aH?DtLRwr;w{=9mh$7mpi&p%aWso6*q#0TQD9b@rP2Iq=jan}?Q#5y_(Kp~+wADiBrcH@7w;uyR6&|MXveLJe+W2@DA?kXv0b+rOh}aol(U=+RmQB~pUgP_vq;Y0M;PY)CP6`@(ipMW+LrQ-|k@SuLJ<XhqJ>?cyF!n01h>mbYFLp%SWmsVY`+*A2gRqoHZnDV8C|5dbfnfxAto=T@XD1)iDp`QmK(_Fp%5zN+uKk^Eij_TXV(z^pI)9#2vDs{`f!CI(_8chZrN+Ht9mlluQ`L_4teNH9C9)Cr?ZOswrFq%06mm38AyVZ)3Og4>BA8q4tPd$Ew542C-O%pC2Tj$#pJU9&L@d6bn(7Th=L+#ylv1+~Ow07B=l|f8C>xoG(vt)5Nf`+EvcNlOXFf+P#yk3+9YYW$5<G4e!SH4XKv+=>)$_Fk1hu$YNpR-Y%RYzK;kKA117PV~*ffQ5KAmF#jdl;G1+LY72I}I%*w4#WpZ#|X?9hZM>m2r)gfAl7awbkluyWV!rppjcDV^DQ+EitnkNjq|;Bs?ES@@+Q;B-Go^avWsT35wJT>31JQPa@JwUrrz`(O{03j1^qZR-;5cZCabb9%#K{tI9Qi_9z;s%xmVdFI=ocW2+@mxOp8ZCJ<5l*NyJlJ)@J0)p?XXrJ;yk(KWq-FFDwK^Wk&QhUsd>w>9Is3ZI1^a_E{M0fErAg`Ln6DFL$yW+eSWa4FTs+>p$bDc0w0(aj8*lJh>wYXyNI}A-OJeT@u*9RX&eTkW)L?oSY8~IoP3o)sl%28_wXLN{x0TyzRwW5^D<m;P+-13g`Iv;%`HssOX?;ZjNQ=fa~${IRz$$!_+yHes5L(ew5T73gLg-7*tTf(+2t7JEx1AI_n?B=k@=43la*Xsw5!N#d2PT8+5-o+dx-sz5Q^7Nv#Tf)?)A)@YENGEhn3wQ_<`%W-0=31D@_s~6||0MSNQ3`j1RmxE4#vam-rE_TKRg3aXG%Y5HvVxCxSwhge+oAdBOq<<@w6TUkA`4p?s}-=|M7)&x^p_j=Tv}uZhYHrDK$#lIw1^S>3NV))qS=OZ5Wb_cYvcU<Mn?g(>$unM*XIhq0ZIfNb19EX%#+-b?RXPLbIz05T1lTaK%)xM5<S^tz!=p}P+peeVP`~`IGZ#U(8B65?MK@}DPQLvByJdwFcuB(pY6amf?z1*A2@P~G;}NhKv_IuM68&7OH^XAqP}vRluXU_Y4L_wm(BulG{L%6ojqlu*e4ut06j?SAY1lXHze1frKwBemF5p&>V>c_tiLj@R@p4i;?cUy!!H-axF@a~gh*wPlx2=zrzC=S?}XQzZ~ncmGnF?77y!uDY(1Khj}*P#!f{6H76XI^p^k3r7kr|dSu#J_Pu5nPgUGB1cQgq7_w;A{h5ss!(`?&2ayXuZjyX|yIOUWRT(dg!J1Mq2qK78sFpKG(e9Ej!=rhTVQf~R+D)0K!SZ7Rm6lxEq8MvIu7(_gv8rdZK;`b7xPOo*f9Q*}AO$}BY<$E<vH5#1@PmS`<s+V&YQud4g6ASfxJk~-_L0WRBLWG@@{`@auD?+M`t!v!2bQ`Yj)=QS3sDW3ze*mD%p5mUV32bXP%(F*{J<8rqHYy7pAKn~hDU3(TEpDLj_qg$|s{PM%0(KAT;9~@f-=xz-P8riSVQ5r1{}g+Po1Da#3~mt~;V~I1*1ChE1>m-9_~CB>M3|)XxI0&;bA#X6w#UA)n`MEdG7+2&%%~<FMP!>uZF$F%PoUeGh-t^x!^)6lp`2G3ao|s=tk%M6uwX)sw~D%Co@nde%l?$Wr-SH`60J@z5NKyrj2;UskS_+Gyl_zIAgzC#-}aFKA1$`_^t_FR-mce0nT#@!>a<<V50H4~s>XRYTgS`f{IIxLXronFe0@FKFfvpJ!$kKgO{)3@aw_R3PXRA%%%*u1UqO;sL}qdL<lVG70tkNOrB?Rq3-mX%>d7UjnVjO*zGU*0P(QDxyl}b{pYWtH<%uA`yx>#246Tgkl?AiNJRKU^==7YpC;F%@GT@`}0rDk6twNx#?l0kjk|rj8dWRe-_7g@k6JI}$cZ{qOa<9N|VN?<)+nxmB^uz;50HV<YLKJ+ujk^BE@jN8|eH{(zDPi}Fic9rx?_;crryykt|501EgQRsY?TKKdxb4u4N<b(T(GYhglyQ1*SYT*`z;7Z}i~<@mQc=+B{{?X(wR8jCO+GG>2@AR}<2O4hP*wh`-xm{?ybs<Wgbzyfa_CzCHiXL6`^K$2LNFqS8#W4}@Rw)8<&){9(AZi-Q;Mt!G<BJmwuUk^*OEzaB@7pK1a$c3)xPmFT7<52Gh$64Qg3j*AYeIXEv=$>>#<+n53T8W=+`FqSQy1UG;aikZ*VyUA`3PU)DoAeFfjfWg%P^d6#(!aa8a>bhR2Zh7`_&~djLBgrI^W=5E%Y+E2KFdV6sO6xi6<i4X_M!zEbC|Q49v;b{8dPS@K%sBA*9Z@a@;@CvOD+(v`pqfq^(rBX-MvCGA`#V>skR6gg7{9K&>k$fXb#<g@Nk5c#Ye@=2P{gs_~tn90qKgDSmV;I5pjZf{&NhS%+-yhK98DaNUQih32NkR1n<bZakz0160J4{ps%?U|~8zjAh|i^xf1GNsBPS(F(j*c9cs?zpqz4P<SKB}xKaWSyvB!Lw7#I|l)fXM*FN$rhl&{4LtD3Hyf@vOFWU1!k;SR9Tmdb&jb^K-9v`PQU!~RE)RsZ=vrwg^}%B+-6KoM}(k$+IM&v=)I_L$aSf_J=_cM#lUeT@)ON}?qF0hMThnrmAm>tt`sa900e?-A@S+H4w`ARhW~!zmg_t~4oHh=BOG%%goj>BJn7yIjJNes3{`L&eRm|W^3X|hQ2+gKuL0$|a)_i*NsRzvmNxdJA6msAxCfOsD=}#;3-;dY1sOx;XkZG;bnL)R_r<};k8BE{tSflQFJ+nqVx)ni&Y({4(u6<uGgC#UC0-@q?J|D5OVJ0K;(}-!+oFj3A?^7Zj+=^kb=P6PzdqpAGIx3Q-?&H*J7&1J<@xjBl33;abi6~SqdNEAE$i`G-a9tdm!3D0T6}ZO;P5<O9Av?K0_tC%5I|vPrrAh>RDsZS(`tw6k)e(GM`LEX<kKG4=G*gU7Uh@!g(mrBM==-|{wfo^F#Qt4xr)NctSnikT@j2%_vqThE~4fmyifYf1yY2Zw`Qia;m^4D;fueu)zsqP-BUlA^g~`mqDWmAU7F9{NYWwnOB0Z3Sp9Gm)z`!02+C#SWsXK;9f4Z1QH=)!fJUHF#EYvqqXRtDL9^6B^%}M4EEY=hpd{-tiD|sm!h&yNr{8CkDDWRTKnCm$jg;VUzo5BbRt5Ha49~Xiyt25%%s0prJwT`{+m3f*Z6dez@Sl0UD~Bq37?cGz13N9&WPNkIehGe0+|kIfc|(z&qj-_8&dn4u8GCBn?}8^@&cq<GO$6BH1>~h{Cih0%E0?JY(@GTi5fb%dEZ~}prWr^VO~R5ogs8*{Xf54z83^Kk52{mgXw&zg%;3iG^{&?CxEHO8SP)#D!}3E^%4d;KGzHt6aA!5OdZ6DWW$>af9ONCri$A5@E~${Xif)@hO|3v<I-{vtctUr_<^(@5Oj)iS5;Pi1-^imH9Hax-BhMI!)75j!-<)rl6VChP(dLygd16a{T*G>?d>UPMy<!kXHGOOXkynZ!icl5}(zUw?QBg^0Hm2x6<6-d2AaY0iqY&*fXn}s?tePSNmk5T18j^z?<v!q*ZoLhgL%`3Z?C1Cg;f$AR_D+ngxvISYJum45+^mPmQ?}FM{}8ElU*1sKc8B&e&PR7Zt<3qKeGFPrX$*yc6f;m~X@thdK~dq??vUwfzP3hw@7cG$Id!!W&e23C5&qzIF;l5MJi!ayX*=W^`%K0FfO+6#&R8Uj9Q*1oU9lQnDAlMYT{zefN)c)XROxxYa?Hc3PS11lkic7tsyGHjwRy$D#VIJ+`ORL-Cu2uTeVP+bGnb?BtQ5h=f))0#XQ;w3K!8EHQqxjQ-Pgl%AnV7&qO1usrC*gK#y%~;>C9d3NZ~qJ0n$#<(ng;!5<<rY#^<_Pb&cbtc|-Vs1fzbZFCC4&;gjAcE9?Y2UQ<vXU7{8Uk>&D760+htYQwVWC>U{SQg9pjmkGO4w+sWB5RH5F+&gz+WbL_q!TewajLFERH{$s_4y5Qf`zFqYsEL^MVaYotLSk??1;@^=kp%X*Hl{nd$3>=0A&4gnQld{^#c?U5z&ePi2`sTy)RiR0IQ&b@aphM`jok<nT~&n0g#_H5b3y9^&dLJz7wLVwLczc>b}j`gFb87+ixDuu;p(S&X3RJZmwKZ-RZ)qQ0youS-CJHVaTA4=B(pCWnsZ{zh^2oeQtE0HrrWt6p>;3^*d8urPlnIlRZ&aa26m~K&9|IrXfN0Tj$R`oND~IF+QKmoNx!}nHDN5yV_#d#FTT1-ebPEFnAke6R}z<J$Nc?_bO^=L9wdIEvjlbB?_%qWNLrB^89)rs(K-PZlp4=D!SvykJ0y<S1vqz=484-Jo+N@6=p{>8q+DzufS=dHBaQSA!R*R|7fTH>IEm`eIp(k-MWYlbItE5ex2!r4{t5+v!>RlPMmY*JZrgi3(+}71bLM3%lZmNB5YnU-pxh!5sehr33;56MVj8_tgjwN~aSEmqd_<^Kdll)2p72oQPj5udXUmZd=Q=8wDzfM#Ts~9*djQ%~;cS}-1c?(Pt{BWc|BuL_0TsR?qlm1#-xEm%1CH8<{87%h+)wS@O4`(IN1cs(oWkYfZA$9UKyEQtTaPzSuOxQhlD)Wj3y6jb=mVmQ`oG{Vtcb5HQ`SgYf)rbss4Vo2nL!mjMz=wz(dGx11sHOh_6CAO_GAQtQK*xPo5Kw6o11$pV6khtGHH&`KAH0`=|=|d+-WDQq6!);3iw5!{u)#q)m#cKOf2*Tcku46QybZSz82EDm`Kodf5ceGT*D7E_Ze0HPcNhw<(MKgftKmg(9(rL)EO2P?w0MYna$IUek!*k?N9|(wl#nqwZ+yQ90QSG!i5CljSIYnA9?stRLlXEN$!t2xUg@bzul*129Xz<mnZ-x0*F!P-M|T`l)wszqA)34Ukd&ngYS{!eyFSPkY`O>bOnotoVegJf3aZW0Il%F$$&2-Skrjsg!n4%Jc86Axx4%?wt4QS`qK!of{l}|DwN<;C5}E1#s{M)^(%}LQ4H}Lz&-#zoIb<JH@HG4XGoRK;~w~gf<MY9o53hXOrxob*~^||9Y);isYyKorctI3(9U_&SB*wajqCCp`Nnc5;j>Bm6AkbAZC(A5j*<&)bh>;)5T~JC2pYz{066Rxo+XI8@M9t6<i94+p~afDGYn2oXu+P<2y#loJFOzavzaHs#Su=Vaoje)U0=f*#+Qyv1^-)2!djL?t*I=_HKENb%lWS+|C$U{QBU({MxQb`s5$#QV!t*2cBj;CZDl66<(51-XqTgUVc11+@O;hNS_Y?9;kE$>|2UyQqaTO}tJ+n&6B7F5y|Q~6C4njw*sVML#_8-4DVqsRSdEd8HM?KSNyxxbGe(5R9eH}$Tsm0`%K*yJ7gT}1`@qXEa$g{@S4N;p_h1=&jOF?;g<S>ZKWe@{qQ#5V%6raw;roI8!_r%hJJi*;+?zm~4xVfnROvSoGC#gs4km9~)mVc32Kk-vz-!Bk#tzNp3q2ku26J)-YVcory>mb~m*r>c1aj3}j+j_+bT6=?g)G!47m-gIR{Ed|1GBIuPS*l+)Y~efdyGO7@Tr#1ZtR$C{Wob^4(`V*tmFzW<wWlLpPUkkyNH<L^p$0k0F9?SWsOe38^2%AjzOXfS3n;f8f4{=hiA5K-hQeO?QK?GLb-1M3WtcREu;s&*_5b)3VzXL=9U5i==VK>2pA4<z5gStX@#lF#f{D{o0@ih6)LMS%w{IR2r<qhi2X~Ta9WS&cLebNVZXFyz)a#HQ)6rH&4XR3<>~WBN+;A~I0G8WU6>nmvqzBPXx>4!=uHaZf?lxibmIL;ej{+{0Pu~w!LIkC)y809=Er6ED)+}|9m6B>4u1W#Vjs3B;Uo1JB0<4?#Ke^enkFe9Y&UiAHzt{Q*hHgW&WD8H$!VwoMyPXRX~fERdH2VBhy$;tUkqNejuaVN)5!=s3!74x0a}Ecv^f`emQ5knuEU@Ss1^G92&5uzb|4;r9x}**VQrSv{AWdWkhJAQGRNQ{AA6H&S4LH)F%h14z&3(y5>7y>LXl;BZiM}UD#=p$@N9a-4Ti*k$JQd?>Oh}-N(z)oY!k+raUxq>Un!ONB@i)z#R~U{m39IB;7W1}7-B^_g2_C!hxDh!W@cxt@oc}{XsXx@9P7sbvoP#Pab(42rU&I0MO@8S8Kx+<?wqkQR~Ub#65%UJ3Ao)N#Y2r&v`v?^g1e{-T2Ijiy>1aWiKijorm{&vHmS0JQRCf3yT~|4R?ZB|UsOetOUbumQxPo1L~PMbf4E<p+C*dv5n$N69NvmqXwo*4r;)`a;`2Ddu~VFGO9=fzm9Z$XVPDfs=&3`1<*~_I>CPg^Z)wQ)fu^hHd=o14+iA);q?Ntpg_dqluCN}hji$O_d_p(kQv2nsBXq;xCZ^XQcVz;emC_k4ujy{rLT~{GiRqN*1(4`o-D264AGi1|4UZIrt`7O;7NN2I;3&ze#c7P>P$`O=qM0MTzn;5@!sF9NZ)lNNsHlIqn->9OfF;(ibkYR1+qx}cQHpioGmBW>V0^ujUcwU2^9x|5w4iTnOsM^FK7ck-gbDMQROJ_P74a!7wQNMyF(R-5ks9vDPOk(=8mWopj!yDkm?d%NeW+z5%hUXVrdM~nmF^e3lK1Mu&AdYYBm)Pk>e*>LlB)#(^u34ie!l#Ped`ba8MxL$J;qMRyq#=fx79q9sDY-lHaY?8OO=U3PL7%4n95@{_1Gd@+6}u~;Z4#i0f9(MON#VCVax#^l{I}&`w4fNOd~c3FeV7fk6cRt>l|r5;AfEY9exv(tK?GeCxhUjJaS)myhV?@0HH}33q+ag^cJF%IrOX6!bGj`Nsd`i5M+|lQ&tU<t0wBCOds`%+D}AUOFh0#vKDZ2d!Mg(hEmXyIDT?EB{8EsLKSU{p$!`HJ)t4_>@M?-0&VflVgbjkN;^sZS^UQ^n6F~8TJ{F_i6LuJ(A%62879yQvRSLV%royHS(zth`V)}vz##E161VKDCf><(0_%b-?n#a6ys$x50$kz%yW$c<y%y8Q!JlD)^L#t~!Uum#-{{C5r`L-76VN;tvw-PmBJaqZwjWuI9`@)HI}>QlFUsRQfwy2um=~sv!j;g?D=<DsI+4G#kmdJ)Ptefw4)PpaYEMxW^>a}!%*O^rQKAy*?a$61`eM6fBo(tL-0O{YCwgQ?Bl0N092tuUbS<mwpdSIef_vQZ?J@&;?wQs>;wp*_4gE-&s!aS$(u|m682V;NA#i)ap4+&hLlJ`I<))3OA3{ga*snL^{pKFric&d$Cl#Y}tsSHF#v+ceXd{dO$seO-R&%cE2W+f3bYc<i`7Ytc0$MorYN1toq)ci3&B>ntpHcu<8BfWV`&r$wC|N#q$8lz2l3W7iyOY~-CddyW_&O0#t&$A31U+m<v2p=y1UFXjcc3jF7c-6vi-5{r`Z0=3WtK~>ZQ@)#P6uDJHZtZ?g!K(hXDih8Nz|DA9gPbs+p+`CNZs-jm3604sjx9K1EugYUg?Ynr|3vlj^fVN1vaCqO(U((ZL}RqRQiEo+lK@9y@F{fvrHL_L#Z9m#+7vX4TfSDBQP!cjBH6^(<kAnvcF3Fiu;4K>MLeRYWldVHyIL=*|f*M5{vPDV{w6H6<x?$fRltj$1!^h>r}BJcYTmYLG&|45#K(<9n;u?;k^@>iT^S%0BR(M1B3oMegBbHbb^q}l2B-x&naKBp{SK>ldMrKy>Be+dzRlFKKcOU<<6i`TQce~nH`EkZ*NfZr2V)BKU(c1h%-YWVV0rUN}jMt^8N}ck?wh;Z{VT+Q7|SbFy9=@X=txfh9F6D;p;MplVe1j1|dIvKCB?Ve%$R98cwJ8$oUH;_;<A*v4VYX6w7JzF*w{c)B8UMKF3Q~N^?+qGY0Z3O=8!<$GB)dSRwr|ejraGdM9ToX9tj<kMt3hGc(&sD;8{sjM6}6=qvVEj*g)dNd)|L6ehJ6CEHK}%X?^+RmY(Sa2gK*1;GDO#yb+1H7g3O?+pj&_2kB?^eg9u?d!<@vZ8BzO?{D?WczMigsfPyjV98Q#sx5LfhS?|@jN@B+Xp5RxZcaF5rNS_;(Pn@4P*I8PH4B5*xx8x1{mUx42+2@2EIeIEja4m5ZzkUP>R;Z(b*nAq+(NZ#yF$etlXFY%XLJ<<dOM6tIPs)hoPsz|E^LNk2W6(M8Fd`n=L=)tQ#OwN|NOK!`}S-%P4%PCkr7!i4TJ?M@>8Wt5E<k={o|2B;_6rj32)Yln#1YFcp-6an*Ne%<gvY0@tx0=VY-9tT<fxDr4vqdK26kn@2P)oChsw?=he*Hs4>;7u=4I#iFDn0EIr|Dz*mS6ts5(>e@6ZPQVfowE-xK!W2bO6h*-ydB99nb$c^YrsSCtEe$GhFf2+jZG`>GQuMX>F92TBzD;SXB3%oug59p&-Q7DQzjq=c^iGgoMNt%xO#v5Y0-pkR0+;I^Wp;7SWcrX=aU~@e7XoRU#%RSF*-|SjH0MaN=ob_#E-9uI6et%J6o-QHC6g4b|DtsYg~myDiJ#eH8R==-htY}H8na&M^ryey>({+gDeJL*f2N;Jbf7ZFX7j<J83aUA;)Am((J@YsDL1pD`pihnESPqk(mX2F3UjCX=qXgU&3#kk_%6N`vE?G}?x3vrugarRyjGq#_mko}>wFKz8CtPY71aP(Dq*hhR#`2SBT8kp&EetnCG@A1S_?fBHm%b2#f~ZHC(IyMr_U<i9adNBOY<@3b$~U((zLwP8^6X{>-K-1<gA)Wbd7JNv@xxkiaBI$Xy={&7JFl_@3gYAI*j3p=ZzolcbplWj~n})(LEW9*6GU+7LptkYcQ3V)M4@Yj5Hh8s1vB$0nc8wQ>1cENBw>v-JLB$M3n7oBNOLU!(UE`Q}s!hO=uFy5#*k}pWpPc#)%6twC+y#>itx9wI|XC<d9rlxtyW!FBn7TF+*aw6RceP>}tV^VZyEYVe(s7^zL-2+vOBiS=Pg}5YW3%-E4QI+@26T(J4kS>n(-P**{^IUxn!Ch{_G&b;50xb<%7OI4TwGZE7j%&ZZa3N5v>nTM7gyXD;;8@nE01oK7H23uWx5oo&B9RMsev^1l8sZF_CK?!KW|Z`{?Lp3sM%ISGs)5yAiynvabRSVa>h%%&l-X=wDR>1!H$bKcw2Ozd}sWKw0>%yU+DmkYI~%9(O5@vb$?b696P1+o?&Qir9gvaI+b&BHmfb-z=0msI?8C}oB-%`<o9`;@l|GgH0BZK9tGkoLIuIQku>r*azM!?OK^x-Z?$<4e>hAJ;PDLSdCRoiAs%LCi_kV4ZbdQPHsfd*T3gd7wA5NO;nnjvHECYIa7sVZ#&ZB-MRVx&Bn|FGlC6{7aPDcEWnm#(98HWLY)1sAAUOx>B4xzPyOc0-p}_uzu%5r{7O$$^!9${Sd3=uoo42K&`f*2(v}T@W97lfn`Cz<jW3)LiNga)UuqL4KFQX*hQKpJNU`f#)6H&hr3K%C0*jtjb+d4JXvig5h5ieqqa7f;V=!h9Cd2uZCJo&v22bs0(~I46y{NNcka$rcZ<jibbI6iP?c4!h#yNO)f$!yA!#e;ZRAK#Lg+|+O#nlO3p?d2r32zZUWQM4E2mQ`mC}|Qsiw$%mGsieig|jwN^5i$osa9dKJ*~q`~9og;&yg)>G54ZuAJ+iKEAGv|Eu=DoU^0Hnx3vI>Y<QI70Pj593URf8$tmt0a}D=)V7UKa*F{-D6MEA{Z_P2#25|b|N8XMXog%(%k;tLP-3H?fUtsmjPd)w7*yI5ijhYk!wVAw`!qTdk);-SdZNU|ln>D9*tMtaHuja573W*E-lo_6Q(Qv72KS#94A(WhDygLMu?UwNwR?vESl!oC*a|Oi#8|ed((22pjnajCDGfO^ig-!T*9<g>OeZ2!QXU}^Ai-g;Uz`ynI934k-#HvSpaaN=5f9}})zB7nGl0MW!%(tqn1Ml)M$k&R1VgC)uxgm0VYouoCL;fnOL=Qh35;@daKyX8m0^K|0EH?9rW_AcFgG-0&>}?Tuo-j^IXdc$mKb)HumJ`sXz(J03pO3NMF$}4P&dBWpuhtivdhz+NjsCv2e);VLgla7n?wSU(wA5^-7h_qOTp4$28KC7!?SkE|1c%lVa=E*{gSoZV$Do0IpIYMi0RRRfHFE||Jy60ymyd0b!5&^j%%9~EGcOYrvn6}BBh*Eh}cFA-{o+}Zd$P!x6a*pgo>12D%L=jxq5N)0|=`hkj9BoV;XBqouc(|!HBZE#q4VD^p;I;4Z+T<zp>R3-%^S1(~dL50TibV#iQFJgRTyR(V@2EMnE)lE(k?P=zKcU1nVJ6=Tx0KCn!CgfA^NPqFHoX7AccF00Dyq7$1zla2APcyG(GGiA%=($4qU?CG9#+rR+k46s{IDERx~DLkm@vFDqC7ZDLaObFXjMEEyKgj<H5cTwhW4r7sFJj4{qZ?IJVS!@Xk|3oC`?u<J!j#s!rSLn2A=(>bI4mme#YG1g9pKCQ6CBF{Tfjr56_bIv$lROPH)UA_NUxassh9K9p<uJxQ><=^==bm`7Hvt*EnUf^o#-Jlmvw~)3wYhSxe!yA`J^YEIUY?mrz)2xwpqr&<hwb>&~HLX-<-;EG|Q+>T@mGM0u-A7wWmu;!5_d9;$I`ugxefmzuKXqJ2f4?$v7u%p4DK*$`*p2ya!<w)858?0TlUIfaE%Qnb3Z^0MTboJboOPq=;GkDNzK-Q>M<a9&>)!3IH|CtMK^V>`hVJEerJvh%m1S6^gqba4oMn-+zsD?o{oX>Vtz!wBjIKlaJXwVreXiZNT#dDyX%(}_9NjaehH9?IcNZ&}E|7{6+l69eLYG<a9cfsgC_<I&rxslWNtWNMxO$eg%E`B_U?Aj$U@IIb1&Z>D6x4-Wi;0!e%m)xZ$B$|BN~fjNWqq4+@?j354y~1bC$7|iI%T~@I07zJH@8;mQWVu2U$N|pN@=AO?3Lb=TZ@{h`!h|LGnr7dNh@JWFS1b4JXU_4s+~$EYHD?<nX}4=Gm@A{+`N!z(~+RqDCv^&pjKht$R}Fql#~>ajiTot5d)%*qQ*GwPEX`rdYfLLNpPBzv3Q*9L<B2%zz95`M!I3?dkir*I5r<Lg2VwD63x+@5hOMy3=lCpwmBm6S*)zAO!zG9XXL|(nv+F+?MDI?axw>2*32A_M!S2hR1)#5<x+|)MT!(8t}9g)Ktb#?QDQ!S$UDkI3o}cOZUSr5id|x~nFU=`oZ7^4cWozzS<LR!o{wkr@x00EPd0(hy&AJD%S31c&S^Kx<cSQ5C#PSq+@RdgJrJlJeJPpuoC388H8G;-CX=Yv3<P#SD5dz-GrhU>*-52I2%W>32e&Lm(#Wk%teZ^Hv&rM?yW*_g`%CGQRQ{#5?fagx){45YtX}b)@hN?)X^#Tv16gpZ+=*37DA(1w5ky-yewC|#MbL-v$agHB?)_K3ClvZtvC?|#KMaNBNXT9n$g96}_iKKpCxj=g^r7efKYqarGF1{flU2QGr26Q_RFqV_XJATBv7%pSr5$8Ms)~xrtEx=Jg@;gnFcivF>SYMy>Lkr*$yv21m+QnB5QPo6kXllbn%*xnR%W57wr<fWGoa^4IYY`Bw@Fvw{`X$SyzEFY)TE4M-o%`6A}-}6vxH)8D~1ZrF(T*hI>wr1yf7is_?VLiZ8>Ih?V{@zv0Rs&mNOXl8>5BQg5{Eq**bmtmpfqw3a0C*)OeaH8h{`HlP~}r8juL&;dnF{jD~R>=?BE&2-FHsM8s$%9+ko=h-M^VMi~T(z<`WkFh~Hf=b!?@+Kb>Oo%ll#b@bf5^%LJ(PI3h#e5C0nm+nspI)f71px+%*Kxny!W{!}pSovuPW=4W!$uJ%-1V`sA?(x6AvF;UuSqHD@t>?2)Qj+BpW&uJ`3I_o>ZpL=dJ6}AV>AnI}*)W%PZfjFvQPjfh!(gt9`!IQ^Bv_Z4$pP0~rW`5Dp+7)?9Mx&57!@7$5$j-ur-2_8!0F+V;q|yw4soU#qTUj`at+w{B*S-VW~1-Y>MH5>4I%LyNkYkk?N4n22G>e6WE4b7Ux%TZPnF8|*1Y`MMWY)%VO44cnkHoc)VZB@ExFmbOET#Kg&tY9B;&)TwIPs}J5sQt<97`$|F{(AJgXl};@Jvtl_%&zNu0w3W<b9lZ(k2DxJb+*32CK3lsp7B^Z6WN`n_I4N~9@CV->2zu+qvy0u&bEYtdlz*H1dzwLeR)grj7J#2{Au4rYdV2L<#&jx;)oZ2cMW(`I=lL+UPz%>}Ewa4BobIGbEhDRR8lA)a7eC?V594DP;WPndExYEEJa=i#*aGN&C2yz1o4Fg-!+TW^fiDow%a!K66VHKcn~9}Z=b_uqfB8w8<f=GLZIn1M={a=)?~{j_)+A-T(gn{b#z0BxF2zGzX$1T9eGv1Id8k+8W@wL3*KhSTg(85lcJ$4}LLicgyzxmrkhP0<knxL=jx8QO=oo*|2#{te9a2J>Qm>9`7%o~U-6=R&Tf_@zdEIlY1JC4A^6$?9m(nM`#yFr{d<oz)qRg)Bi-7e*JrOd-~6upi4><<~%j1q>x^t;_<$n_B8e4v;?wGf!0K2$w*Jp-bC6kz+Mk_)QNgbrv;N>>3x4o1jp2KJ~*XTI0cLJ_zX?6lbeH1})C@RHf-`BK4246ucTOA6t~FfIELzx}fkqP2NdaW6t<7q=@%mXSX60i+f;gJmK<C0H<W(@!WUiNCJNvpk3&P{V)w?so_~MEYpC3Rda&Y5d%Qx8fJ_rGk;b#+h8aK%zRV8h-zOx(uZd0cPDpY0pjU?{1|1efbh(Ds(`rJY^|l3PGs0iNoL$}`xGY#Y?7OK?U$44;q-6f$mFP$z&AjRy2!tljSSHa_6rb<c60xaJ~lh7#2b#0l%*u(08RReXJZh^2I4@{1mfkGS;&5?%;OJ~mR+!nh*+dqm9T~SNek_J?{{n}TRG34O}en&ONS;Z0)EOjw>0>aqG?L4DZEK-@T%CF2NBX{fJl10z%@rnJCrU6-m#==MYd;E!zVha(ItR`0Zi*+i^4=spg?F~r?4++9mazDUuL0tIInMk2c*rC1Tq7{uM!(wG>I7$N+LvEnGD*NC>PPuW_Cl?uIFHSscc~D7(28H;$n;@k03CJpQtp#qSH?I>_PO)^xwN{t2_x1*3Lz@{IDo`iW|un6BwZ$I;19^dGd2Y$y{1&3dFabj+@1ldeBG!6es5*A>@p?S`L0GHf>`AqMQLC@Y8&1ee^hA9aYhbgT=g3FUSGT&zZ=OcGKR<!Jx|!a6VKyY`;J>l1hXU+~SuNvJ<5+@>eX{09fH&EcM(yz~Uxzo-Lj^QJ*Sdqdz=k&E~tH6p7Lv^zsxUGp1cZ^ltKtDxQ&|vs_~_q%pX_W^lDwzE|2~7{6spxaV$HKs+{2L+arMH6SLat*AE3*S84~zTs)CX7-$2mWOpRy^qi?$P00gfa$K^#SOrGc~XSyfMQ+Oss1dht`TdrF?E5Wh-b44u78u^0gJ%McP>25&tcwzNVF}_lek2FkDi4FvBKVCeoNQvgB3yOI;3e)7I1`LkZ3^eE<5{k_ZlXMoQkuRxJM^Ao^Y&E3gR4k|0oK5QtosqTeA(+hCm+ED>HLwESW*ZXC82>T>>|LSbVMi<w-^ck@p$rk#2!X7+Xl#dia1KjH&PZglaPf{$hd{Wl2pt{D1AB&|R%;RT_kFX)q<4;m)IQ*H0W-7VAq^m9bsPv^e38Q?kM1`mxW$K67I5rh*r6H9^2mtb1|HRiqQ>xT`92BhVs+9!F^E@_Py;gLHN&a@$2LymX0HRBA7zELLJsT^Ae@WEv(3nafjR>rLzZ@5WD1U#`S@Awxu=x-jOQ%JcNybM%f0TZ9R#yW>heC_WG-)|2&_YXq3r)mY@<yw`XmYRpkwh;RRDCA7HG{kAT-c>*EmDab#(VM-=yWGH4VsQg$0aCK29gKqoK-wD?94(R<Gz#ao-cr~KxqCMO!PNAb2ed%_e6{lXl2rfN904`Wk0L_5(FkyT295vaS8ow-2QE4#PIyF`vH+9<_`iuci99;6%9RNnLyNq{<Xd)9CW4{e(2WGAh=`?zuQmf}gNXn<icsr+$!@m?y@Tn#kG;D8a|Is+y8r{L@xd0|eFNLrbogAH;RMVgmN>L0}*(<4#??#)JVJB%!R@PX}tqa4-MeCz-0@U1;s#Oqg10Q>qjizA$;3b2+7fi?Y%J`sh5l#P5OoRijRZaJvL;*V&VdmK(c}`WPJErwlk8TBXN}fMVFS1t$03u6Z1?dP(PQL|R&G^3vvR7-+s)A$MW5@J1cRU6BWoVgQwiGL(O|lwo=S7WmNIa*k5;n9HLkxt3&N>EYxDw-ou)<O|mbEJt?KVI22O=6%Cmvq3=hm#j+7t`7>2>x+#y<78X+U!W0k$!S-3C2k)!&AQb<M4?Fr?k3_J0*ns?!1L$i4w!XS1`8Y|&3laa5b%8*Zee+Tz@hE-N?us2MpwK5JjwOd-F56zIP5<pjm>kyh9v7enbn*p?QdZV?yDfX}YcumTRAJl+6Nz-dQIneUfKiG9&-&H=2LuwV-Uhy=E)q2NO^E5}gcrL+)i$4dqhveb3s5sDZmL%Ih3?N|I8;Ak#62+9OYJSU|CC0O5p-3DF&B^g^R1`-u>y}N1_5T##|d}ECui7zKwRaWDf#n$hp9#zdP+g6n^)7Y)pLyOVYKU!slzg(~QesEML;QoAfO>^@3rIg?3)xkMi7yA+jUw&0}m)F`k0%@VlM8|fTA5yhqPN~uZakwhh4faX}vFwhKo7MnYwKAXmh6Y3DGe}F|pi~X|lcc!auy-l>M{5qih`hq?Cqf03J^W;^39@cDN%Z%WqPCf=K^CyVbAuajDJYCg{-P>H)lm==f1km~?4G?x2Br@nB>`8YWClwv`wz$KhCH^VX4R**eRHow`KOvSA1t&CDFQ0C+}KF*EiZtj+|*<D;ZlyC{#i%2Zz8<ePco@lOjvHQ!g{4Rg~lM2B7{;X>b-<xfsIxSi2kf)yjrslHrd)G<!V7gIdUFnY&0E*#=D?yVBRd;k~Iy^awWfDWV0c-u&n8BmVSj-GT?~NYBZlf;*1d-^VqHmp73na1}1_*@GP3Q0gH8<@(bXpGYFGS5+1y$@FT3n;Y}CI;6k%vMK{?4V@DODPebcLNaro7{kM$))jVfV!i5N}S!0dQ^_Xo4X*DPPNMh)oUJVqe;acaH;58j6R&HhnH>x$k>M>ymn*#;`S}u|iq=wZD>SOX;z(xj_6K~_FTLYPvkK5Y@gXU$oI^8(eKFlx$sdZr3@peyH@m5X-!S*f1Zst7rBM=cNY#c~32@3M>;+w`GTBtA*7e*|lNCth7waYhZ+*fRk{&`i+&aSp4-XFtXWyx@qy#5!viNy9Q_K6p)*2T_(^7^@S5PwM)zz?Pg20zTJEBt&>0I(K%bPMhPvH9WZT!Ob9;Aejyr-6vU>6*UnYlH&CU+-u0BZ)qKQGodm7aEKSu(+ZbW&!$*56t=Nmyv=F_OA)88{$o9Pi=DA{D~a65myaffk|USB5UuIGwX0MKl&|*=?r{Pc*;*A;D@EA)=%-$e;1wt7Ex-`oRL6ilu8-IMUD?MXfYD42zB>^{rYgmeq!NHGJ%n*oMr6A<1x-SFgpA$#3ueIN@*+A{*T_KVYid989K{LSw;wB$noPcP>@(Kt^f~lfH@+COkqhH>G{Ovp*wN28r^^P^2)_Tik2BG8Aa<DL9;oa!r<vN-7SJ2dH%{pf`~>I`HFGQSM3nXAYME?FsX&Guzm$PQG#JECEto;D-ut)sDHd;>WkOAQD;Gl?P{!|=t>L3#De+ZBs?OyJzQcO*@}m17?p5FkDBTpA7YIeomlYY&2`cvrt<+ZSAk5YCrczl)+udraq;E~>k6u|5FAK@7DWfX`k0<coVPeZsJ@rz8Rs{ym+X|c|A}>tn0pf%eTp_+yr=51wGj=VL(JbP3dACczv-oJS$F3)%njkLXmw^Hf;%}Oz4Sm4f%%lL9Oe8zgyzeEm+;Vom?30$O_IvZfdVi;`)<U*S_sJ@0W3*UxIp0`_0(oFt*?@*Parii8+I`h&r4luUDlA1Z6_qhucX`;Uw=+1FWHbq?9(Ap`X<J_6H>EVMkPd(lt#s;vEX`BG0x)P{$wY0I=?IglwhbAe_IdWX%VU9WD|BMy;=`w^}z?t^Wb9*hY0_dak+{sH3yPyal-K{0BsB44l1}^luoAEyWF-zvm1pHWVPvWXQ_~NMN$>y=9+RvkNV-M7=LrkHZ$)g$0jn47lH`xuY++0*oED{oX|bJ#0%l0`~tff!0?oJnrMm3{DG|D7)Rwjc^-M^Hg<Wp=82g=m;}9UdFLM&k${Dgw|i4JWANc9;t>TQ>87M$`r4MR9@s^+$!Mupb}HB_*GSHOEZNzL5@9s@l_WP>+27B&syIK8&~C^uu>8%#-B(hFAld-TiN&T-F3ZfK`cKXyE$yuK>Y=JMy@5f*<S$(dn&y^N)wfiOs?dpft<zGfHg|Zu2Qh4d))6vc7xmdj0Sv?l8~>|4-JugUeTBoE!4)0B7>nGGX~Kj}B;<_E9@h<7heVhGIL^Au%@raU*-**EzhlBTSniyp@kst3`O1yveo_-)nEiLlFu*YzFElTg*tf}x@{rvojEu855*@BVfG1+{rrQ;yMba4YVc+Y&3z#L1l57;ZvQ>^sOFvy1>w5KaODw>`b;Xa9jz!|dY0EYW;q#!gK3ZR-Dp?BtElHgq^t|%jesMQ|&}24pHssS-`xfW5GAt?n$9=C1j8j?a(-clm$-N++CTSd7t;1FZzyi=IXr~%9ajb^iMbUi@?t5n#Do?O5S{L?w->0MPD|VWj7l#J^ILG4Y$^Yn~KU~p0do~9<o=;%3ji$Wizq`A>Ik=KPEi`B6=BNi6*{(`ITT|fVdj97(#Cm#!gnI=;?nxRF;L{sR-n5H}9a<*$1kh1fW{P5t38~Qks+QU?Nf|H%N)5i`#rsYy@~*yKU>w7(tXyD-yJ;*YwC7u@f3|=TUJj|H3|yVp^Iyb91dlMNI{>*F7;Oonl`F_R)jXNM5TxSIj|OYGyVLF0+8vs?Cj*|nue;wi2z<EG{OGjFqp3zHPI)|+@d+SBMU6=7K$ieJ{=5AqW}DXNp?y-LS{e*z^tyYHn^qCucuK~SKH#LBxF;x>x#myA-~ac6xZbW$%%4v3F+s|)TviZdE|&Q%YNNRoKJ_8Clh_1wI`)aCVHsvuC4Wp#r0_mHNFLX*&tHsjk&mEu3Lp;d$We@9ceagDR&}AIdEPuR$>AJ_UZ+w?1Im$mSl^QAj+)-EcOTAtk<5~cfOIaeez5sRgH5?^F)b#gSGf~M#&RNpt51amJeuB85Tl%C>>`ReUdROUPhLmyX~rtBN}lZz2yb#Glmj3E8;92oYuyOTvrwlD>M`j@sqyBLJ1!Gx3Vj2E#0p1EEb)W4uO5Q6nhl<OVpst?jgf&3YxU#$fGzh?xO#u&nmUov7$wO=2}>es|9xUfoxcN)sGcbQXpZmK8){ZVi{;J6V18tbL`_41V?1*##hY!E2+xeinnzmmL^nMFK$y;nQ9wp(Tq1YU0sb|ziB3J>lf}mlQ%8G-Vo&3w;~MU1pYtX_%vtISAby94^1`MFTrk|3eWVLSr?W#B5cy+C7iy>CFTXdqa;TY_bR@hINI%mEhB$|RFjYPMdZLONK7yJumg%f)$lncum3nmZ0+U|4b@hBiF{Kx|uNXq~kNM04@Hdpx64caY50y$+71Z4YELKpXA^$}uAE25&BD-Mb2Spz4P~Bpo!I*2J4#S#<$v9>HNO$Q);m3Bf`oi(4vB*8h1Qm=4C#VbSBN+|3p))`m|8l;_<L)IIA;V*S3u+aim7tD`NoX_BkvU$s&GkS4Xo*W&FjHU}q$2PiKUXYYqF#qQz{_;!dP-dXaWDt)W6ybfiVWi7%+e3y{+MeC7~l~yTRM0N-8V>oJ}*hVjx#7CZvzLX$mv%FZ1z#uk<E%EAJq3D5`;uZRTOg$@3QF9C~=DCD;B8d(w|#eo7k#b$n}pRWMaMv@LO0K1#m@Wy~v-|3^L!OOtxRhccv|v7ryN%o388~Wgd3odi`Pggfemkq%~W};HN!5BSB~6mk#b?qmZG3)LIwgW8g0ud>Jg?&ftL=rz}zeeOHbE3Q4KcXh1LDM&tI=PK^X!5~wvEG?v@|P_Hrg=3nO>BDOz99Hcro$iuZg7baYai^AQjC<6${kAc!`0&v>RxF^CjbXV@a$;${DH>Z`UclvRjeBTg9TegEPwnx`Z%0|fN>VFy{#Z|-=9oAborN&mz#!$G;%*C$GF_I{rYwfX^Zd~PCc4QI`_=m`5|1$fXKiH(x?z7)zVq>OoG>KLPU=`Bv>jn^7+VL(&<{Bx}d7MS=h40eQ6sic^_c?e)a8!OL^!2bRC(7_c9iTlGVT3sXSro7E+8sr!_USdHe#$>D(F(y1iUlq1F>lND4%i~DeNA1lJD6&&+?A#4L6fQLZVFh*Kej(NlCi8F2f3Ki^r7%LMP~JccXJ#P?|UqR1WTI+`GmS*vhZ%<bx-Re<Nk4<w}+Bw<BT=Vf9-WSYEt23N60T}0ueG(Sim7N!woypS_kp1mI9N5hNzl-5>A%;GDeEzI<Y)pfwZYhPt#H$Mn~U5>_R3A73Ov)&Mjj$a8reW{~)+6I)V=u2v<_7mTbj!h!94djszhic^JI8rm7cV%(>7P(+z5x`yg;xaf50siQJE0F<KzE4I}*5L1u%r!|{Eh=w4c4>b?iJ%JRLV(2|rdOnDR#|4pN#qKmc_%ium0f3v#x(d6!zz92sA%8i{dMW_kUzER}4x!2fQ#v6+Jf<pZS2EKW?o^d9yD5+dT8=Mj{ufl#Yi!0x-o2Vno`iM{Ssvl*Q5{!@ty~3eG%&eN#=BuZHwnQ0jR?IfZJGCzyswHs%n6%yfe9iw~nH}L?w!4qk5VywoKI-Q(Le7yzd@1zF9%8$AZmGnzP0*Ge?*a#rDtVMv$XcBu4CzDJVQoZHYXi=OB^^AG+nt1T<1*Y&sz=f+P#b~xy_uJFJu(cGN=0t!mvKVC+M`pawtC6&mRVtcp~%|tbRr{D&cF*}R5wWtV#k8T5KVZzO8DZ!jVlmfun|d0Fbo<_0|{)*J1&lX*#-%cI|goPSmHCO*O5aG$^s*V#fO~~f*8Oko4Z>@#l-7iAtt4E!^pI-e@9xI48$cQOsq3<<(NMb7$*U@@XJNh;Ap_Eu211T;;FOF<qjNE#82uo5|iieyuwaXZ<Y4yj5U-VgcF(b$Fy)~nQ4X<ckHkt%+u4hhP?>|pZ~TQ_~aR_bH$aLwwWz$iHx}mGWjlV#4t6^rq_t_pOYeWuRtu==fe~6Kc2{eo*a^G2%CIy_!Bjn)A2Q#P5^jy?jtN+;`ZVFeYehUftW`c3sg3NdLsglh1HjBgm5RupDZZW#f^a(C1@3;7Ar@oqyN#2cZ4X#l2-834IQo-o0ADUI!&6kUXi?(mPhY++L4W=h-4ne0xcl)uj6kC8;bW;IlTQsXUOPjn*Ty0Tm_sf8LyN=_E$?p{uoX)*8rjg5V_X1w5?jJ2;bRFWWo^!HqN1PqK7{bbThkQcqgBxqEZK7c(5VAhJka9ctZnStVgETgJ*ab+OmL)e4b~)r$KPSgOc#JRnQgwGs=fFA|Q65n4P!r=yM?_M_}I)PnpEv<86JSe6Vms8PEV{A02J)FpzlAg~9^xkbm=;KA13#{b_;P$<(yyKg{7tz)E0N!4<IH2)ZL{1ntGusv-=nI`4R>%aX(x9rf9Grl0mhZwKrkF}2U61{XTE)@o+EfSvJ5AqzGKyX1x?+Ijc!DJ^rORj%H`bhU-fY%}0~bRq(ELuMgV6@5x>i3NOi67ej2dr&^lNhMq5OTZU;btM#{(?QkIg4izir7hWecCCEDbIDUEc_Y#A1nD*YF<X3<>e;||;r}07&At5IsUR4al>&b(D{vdsWG;#2wdbk5drd}tC~Jx#Hb}@K!Z2cX3)5dBVgd71M<-OIk>Y9Uir%|$8{vMOH+6r-878}T)B+Tgco6(r0yd~w#`9W($M_F}o|g(=Jq0Y&4Lb7}c>V?;gfYz81Q!u`u@1q(UJejVflTjCrtf=)cb%7f_#L_$bj)=Vv|Kg#VA=4Y9j)RLrcCn>TQausit&DBIHs(rN`eU!H2zy#*OlIpm1C8LG@k{|bdT=n{a48fYv5><XlUb}GsXK;so`Ao6n9aj3WCJ+shnEgJfw_HsQQeSRoml0^<aN_+can);p)F5Iq@*&)(FnEz?ETS^wkd|A~M`uEEoPK)XEG<a^!<7MbKc3ubip+Hi05bnC3zUn5oCF{9=K~K30&~L@OH^T(F6iOzf9pEaqDvqXrUYWVaN@V1~2Pb+=(S*=vAR@`s}ypTh_vZ5R9OO;J<5dOnO{F7eQBaVRgW@ElAeHIpFkhL^{fd*kL0v$?_w?!0w2UB;9lz4JQs%ip<%wpGNAHZq-rh;2O2bMl6gYfnt`hSS<Ly$C+|dTC=Q1x7GJSEqi7=4IstpKZ8aovch(3u51Z0+kx{d(bu!i<8zcQ*oeF7O|8?dB-v^pjAYeNB%W6yQ;nEdiWnMoTtNo)`<DTa0IwvxkN`+&<3PBOf!HB`WtX&Y6-NL!$-B1bW)K)3u}Y1WH?$<Pi|SWf?&Jv@7>>2)=Z<K3ZNw<)zODNsvduy81g>!FgNRmxkk^MjR1U=LU6XIAUoSA**@AtAYdug&j5iYG1-%c(>SG?uT`E*Den?IY(?St4gipE!eKbtkiVxBstNzB@Y$&=-^UiKn{;7)@VDA6O_Be)k5TD`xzRSh4g%d)g)s)XDp&{Py>Z{-n!Aj^>H_5hF>y36J0dJuEd&1_0xL6U9({n)wxG^Wmm}6VQ*f5KOUI9uwACmYjO6HF9$tr`GO1nNnRr;q7JfL#wzSZ}Oyr-{wMYZP4WB9;WWcBq=%rE_bmxh$<Awgbx3(y4wM~c4YP-cccX}aECW;w3OqFw~>>96}L1wn~!^~_zEsGfxPAEk2MdiLl^Ou5TV(-!HCnoEku%lAf^5El|8OeQ5HAfW;%~SiCvZiH+b0dOc9Fn9cjK;-vUTCbCq9_=@lg_c`H3Oq;#z*Us-|7nMuO#~Hdu8B9XA2w5dA5+)WkS_f;h2;{f>)zEZ8QLRW@_@Rw-5l8aGyWF7;bE%&z{&(z=o&EBjK%bxecMZnU7T0^hh0J9p%JXyb{&6fC6#h0%#}d5X=@#VOGC5cEQhl2>p?{gH$$8v*?n_Ms7$S4GZ!I+sC7)Q3+~l2y}cFl%(XaY!^A=GlETw6(N{3n5t)R55xY<;MPxL4cel6sG&(}K$V%)FmM-WYzLRJV_@XLL+=^-;r}}VQ%O3T%jvk~u_}S4iUGA+vGQS6x53XXnD70_%)kl3ebqTqT_COIjb_0x^WO?u`%iBRTXPH#wEO3oKp=UXD}vS0utbJH&4A=kDmyzQF#pBIrsDT(^O~M%V-gXWZQW#3atq*PMTAIrvu4#$43+@VO!}TK;(8+RxL8-UjRT{k#x*+TZ=G8&YeTU#7i%OSq^bOea7dWSu3E{%eWZ|sC8a)E*1bPCmI^)sE&w4JfqAUwDdaIn1_&H!J_NmhvZfNusv+60S>3wa?)G%F8umxv*%9Wt7YiMcFzJ!QQEv_Y+FEoCyaOb$gL!*WQ^#-!b=Nl8=gvFiqittdG%600Ua8_2Ys0JHHXNsNi<3)aL^~7PJaZMsP;kC~z<ohoe!DSyzJ!7kL<c4h!)UnEZeiswi`Bf_EF-H|tk$`OmOZCSy<iGL{48q2{c`^f&U7d9N=5z{U$V&34Vw}4q*BS&!(IwBh3oA4B03S$HcCU{U2-XLU3Mm|rNAZxyNK_w=#pA3)}#`v0wh3#<|Bo<x`uzjiiueuKQj-(9e5Ku1uDfxV;&T7nb^zH9y_;&u8u9vihT3ck(ng==Kxcu`n87H#S(^WW<53y3z|BvenDywemnn@_Gd^lc;o8$-^<qP1SwD(VMC=K)Bpd-kWS6dXP>{zTqV=z_w0^H3hsuZo2tjC077@)T>g87i;SI^H;!)SQ<H5QllV>@?N63k-5$mqt<0N-WN)&EnJZklbQuesUeWaAt(=9DJ_&vD(fUG2P&DXVMw(Y;*JlSXU`TfKzLJe}L=p;Wch5ay3)3@R_=zL{54VV6+>fA@4P2$RkZ=Qk$c`%F+e?Q?0LMkN3^ts&WB+GK^ZBbX+pgx~qLac=Y|cD<@mSMYnHgoZh(OlfjsT$re|T-#H5z5)me=@2b$S<pZ<JP@4u*9uGbWWe?9?~!_62Q99F=M7D~%7cVcF=)J?(Tn8pdNYLU*Y*DMn2D5gHqBMijQ=kkAUw#dfna!&ng-U0aO^g%>F|ZNAr8mX14oN(Wu)3rrj5yR>W$tgh6R%A<2FO|%yAkF<U>;V5Z_pNdQQYQhXE$LERKh$b-Z>e0Q|ou&|76n6GOLOP`@@eXe=aK;2%K@2MWjFLr)>VsBFXbg$7wV=BqYRtuuw_0Htv=Q==UnkNkYI`2#_H3*H{%L$p>lkyRoJ4q0gQAt>jl5$mRdb$#>*b>H9xn2CRUgOtna~E!H~lT&;s<H~vfPcl7Y395V)i@5AX57Zz7KMd+yHab#<+9ke;YiB32&+BlSa>KSaE@KJPaeo4onN}(4P3`vSGn{_Oe6XR%eTurL(#FX&nBI;w%IsNeOC!(vTE18ZJh!ee-uqt<_91FLDfS0lHd!+ijSf?y|}dDOz}BtCQWZLKYyhF-#$iwn}7LnppND+cY~>uy_@Z0pYwb6evkHc<CyOg9Rzt90$V?R3d3c47>MPi@?P&G8`)tF^A{`BWI~Qf+$(k-Oqxzl(E4^voeZ<(1<l}u0g;E4Q*b}D5C$qXd=^6iU&9SYM$C{yyev;i{?i71t3RL(DLpde#p|R9Ge8&^L9s?9q-$>E_*Z=r-Q-7LbE%&NY;KcDvsZF0ep|i#1NKgW;|HO!LQHjvk#jwa>pbL2G3Wx$BlwgmgSUFZYX3_E>-pbq{gUz&Dv_{DGIRktR2-kRkZB27oeP<-pd2?0U|TYcfci1^FS+WqayYB6d0JM%=&C_Mv&`P+gHsx#|g<0q!ue1WrLH1#xIYMi{xK%hSpsuBU{X51O>md;b0BZWp7QRFRL-<er<e_0s5sG$qnC^u_*p4U;6wEKy{sZczhFK5<wa}kW(>k5PIDd677Yp&nPav_!J<5dK$q^=-`A?fv9up$p~0S_9T~pZ|*dNP|`D)GO&RmDPebJY#zKHJx3H?-0J=)5)8Vyhmj<8h`pby2xxUqk35<YFZs;|r9Os6Xo=`y_y5#Sr$&goN|EZHT|d>baxBOtFEb6=5(Um6S2#|#JsVXlsXuxlCY2Nja<v;ThyI}!R;GrFi!5fA%Bsisi1TLe8X#fsYo*`Oet;UFsnGkBxJ;AX?Ig}VUCw8r{)N~+uv}L+bUZ{!dkB#tkm?Mw-ranYgH+QC%&-X)^iSE93~<?W55akV{#s2i-DTJo@1={!fE<%xxicA#2;T`z$!&+PWXaDzVB=<D{C7ebbvcr{6I5WV(mJ--)=Hk(gT6r})Bwd`i5#w0B^<N>2`vRvrBjvt9KfIl%UNuv3cW5+4pgP00<Gr>sD%bEjx3k{5T@pHD+0!-re8%oE$sDd?1%ym!T|7J@w`Mvdqw|Ew!kjLJ*Og}kxgM5`SHxy6>Q8Wg-baz@x+z$aP|9TkXd0*$?eSd-8KmwAYrAd>O;P5NmFnU^fFYS$dZuZ_<W03(};mtuw54Jt_v>o@-Fp^J6QB8Q@s8^G5bkUv0SSnmB+WQ81Pb+{R8~EeFECr8}LS~3>~sq9$m;Hj^KH@8;Pd2AE~@w5KC1Fsu5bKw1`dlV+FkJ$12kBW6v8}`s`BOdaPZyAw9QGMUOLFF>D<N==kOur)S$qocTIkXvQhvd!dPEX?Y?QCp7OPUqkKBe_a+foyerzBmq`VLP|^jjT2y$CO|Ii`se#JIu1c57Z)`C#S6)T+=QN@D#K(={Lw@GV08-Elink3s^*n`vu6{e;}3L5iSL21j+Kjz5cU+iC8*j38-NfJRt<=B4eNltxCq7>aa=@GWCWRWL@E}37d4@Z0Beu1jc9eEP|r;O%)0N)6OjlnhSgBXq<h~r1W!eUVmBp$Dg<e(s_rxj;kHe1^5)J}0JT@{9R}S~EetS*&^{%q=<9HBmOSaak#Cmd#&S~nPz!IYj76QRT9OwwXPq$bKQ7vQ>>!+bn#<akilm9=ND{YB&E5GXoO4)3(1?Lg2<ZO`yT(sU%_jp<o5O2fJtuElttlWMon+lMjo^?*g9~qAPJ2`Z5TbIv;UQg4#Ez5X`}Q>qK&MRN_%$5Sr=pGSRmE?>gkh!i7l;5m;0rG(Ot}m5#mFPe@&_4dEP2H8*^5nsQrIVIqg!@yQ~t$M@Oxc%2gc-3b{x96JyJZi;I_e<Z4Z1OE29)*jj|smQ_6P6eVdFJEn(=1Dl5q{l;W>jAj8@dEJ;Pcf_EMRg_00njyG#mJIaNrUAz+=oWg&$TJ|NsF^}1z!Oi8{{g|a)D>Q2aJO-LRBPO97>~p!e!23-*`oAqtl^Gqxe+!$&`X<L>&CE|d4=O^B5!SqHLL|^O2VxFSU0vQEMAGC6p$q8-F%K#o!9K&g##(ec5xOi}yK>(X_H&{@v|tq90jf>s6D*pnFzT_n&$~o&U@Q^@lWxgaNeE5Cy9x?;(_N_iYLK9&R`3z}3Cy<7YqUo3&o}AIev8SMsZ~tQJN-*C>1#8gw2%hx$o=YDZ;3!2FeXD2X5`fzGBQbCI>mzNTJZOo=YfaT8|1(nj$_k@dv@Sa`m=$m2({E=Bl~7M!-ZVs?fh8cq%{9Nh$SvcxwX!P^dKbn+ghcMeVq}TszHmQlw!I>HZL@seaFhc_q<fO5$2}i(|i;Yo2o-UO~pol`gWKuJTuK|Dm5y15A@AfxZc_4uU3H9$WRGd5Wt+(YU>kmL*ZhU=<g;8{;ZTm*&>;@-&UnpRzPoeQPN?5yW%dlr~AtebMN*=ta2Y2GN)2UmNyd^c@zB(OI$jNU$C2@S19$(q(c{XliU~l334{zoo}36GnQ?J;onrIuSGf1P8iP#Igk?y2Hl^y{Dc=NW4GXZx<N*(cKXWUWcj+(Iuu?$S$8USH)a9^yA&4fr#Yb2_?Zz%x_$v)H$_zhy45KBL<tduff-Ng2~RcSUj*1~@Br4()9_MA_b%?XEES{`a3S}~Do7dhggpY0mTer<6p<l{O5D{>@Y|LZ;|bSkvXaU6Nt&esk_c@V$sRZep-|<4ud$q59~~pR)~p7!@o_k*JN&Ma&_0vz{`;9TFwA8cN%HTGm<GI{VZMd39NUlFou;eER{lu2`D>UuXFv24ZOgJ?Tv>=P6}`X8B<{_T1d@w>Bi6Irg20lDvIB>+{uxWX0>KuA5qbcBl(u-fjB1)%7qs!{v=f0(LBOZL{N8RYy<P8r2ODN=>zWW<5&A#0TRPsnW?PA3t2b=rpASa5LWiW(E^pHQ^cR4zQPp4msV7MLFzq@H=A`JSo%A`HB-DjDY3Eq)0BpHFRIB!nTDu{s&47=+vm_DGb!I3L@H#9fUg;Go!V*CaAd?buiB$jjD8>02WS25}>5{nrz<{u-cGzg7IDsfSQ-U63PU82scYF7nx(5-?h8lH0ixqiI2Ceq&roG~cr5oR6K5K1&$NMR)h64W$jSdd}u&Gui?kR?SX-jV=N%dfVQwtiiH`G(p`+5Eyk}6U~Ydw@QBp}jQDKBP3f0c~3X+p8iJ~;#}wlqtKPo1%2Ar!bCGLpc+8GS8nPq$aU8p{i<>o_}B#Gpo2{;Im|Y!sPy+V^PI%_q`UPYepGG$g1l&9;~sP23MCqTNP#zN<_*Y-DeD^<D-u%!s+!qCeE``c0!Kfp7OX`UdUSG4)xqgli52zv|aV){QDYf|MzyWPHwsfBe2nd+^r`GX+TgxX8rBfARr1N`3Fj$yE2K_*Ckxv53x9@+vPHiW$aO&28rSCQM!Dqn1$)n(JK#GhnA~1UE5R;9TQdP<!4eZmaen3j+d6SGh!c7aN=Q60)Abod%1^(u=tq$0cFM|LM!&r_4|yRVI3|Zq4;XDKQ?Q>Zx(t2}n-oZ08=*0{tjHX`Gp#6m_Hwe?+oQ!(!z0x5Tt}Nr?I%3ktA|1p}qCOXrj;L`Q=|e300XL@y6ks?uA+)nOKu&J6<XJ4WGFA3c&}#3>*bmz5+@84G;o%zQ(c9gme!b<dMVz5}uA?B-ht7I^-w-{R==@2X}@+ywKCQF%FW4wm1h14!!hX6Q-)zZ*{6%pC?OFQgiQd!l#^mxQe{wR?v!FVCj8ovks$-O<&#?*S4YkG!+lYsHGG#S_41A@6T0H@-^1|8cWhnQ<cbaQrvskIZHiRE8WU#uX^rsxK=6Tp69bydB|WSFh?dO;|RlJ4Er)fA$e)SYbFqvFeUc(U_@<i=yB2jOZ^qO-r+rwUO3Xht8@rHt<>#DjtkZw%T;ZT>Uw?YDD&rpwit(`XR-{foN7tkHlMc6cj>rP7*n_I~Ol9bL6NITw0()@@-j<NFo%Jh{=|YQUW19gtXev7V(@5P{bxqBHqF=PK%Z{I$ybdOHeA+fr`W)y+<q5<TFx}*g(GB&fGAgj6UVp2=?wkqrbV>@lOy1|1ZokFdzWN#H<1CQ8l)jBmF)}J$7}E!m5UZp*5JAiFetHLtTw)P{iK6)sg^vMvBx$BP&E=4ojqv5v|(~0$0;46JN)j&o3faso#VSJBgV(La-pXfzE)AwSI_lHG7WWt*Jc=u+X9P-xbFmUM_-DTV+X*2hPOR@Ky+AXN5V6jrtS{JU!kMpjgZTRxb&Q>SY*#M3Oyb0<1zqq#kkIx~l2D<{G)kh5!ajs=ur*=sQp=&PFxWt_;NQ2)A7EG2ZNJHPkm><biZPRK^AnWr`HOD0@(2_-)Ff2e0T!XSD;PwgcqPVv_2ii&EPF2x4>wWe&n8mEM@nvN#8l%3sSuCb(J=S1oBichdR{*?-JAm<jGbAWXbfWzu_#^Xt9$(!mUWFPOa6)+TVP=Da-=w-zV17#45F<U=nC&b)pU=Nm<^DAotTC*H6QVy8Kt)HS6@-*ng?Qfz)S03Cm@G3V|$-;!|}94o1tpMI|+w8o7Ha31(v=&M&Yy~)>Nx>y?9Vn6;otrY>4mLzj;rUEGoRg1&XxA+^|fl0EiBMHyNVJ`t{Z5ZCxELxAmN|2{JU{VksOOF8J*3T?>II6GVA3CX$M_<eNg=oa}mbX{#r-*D_I%o?*Da!X28vtyL_k%Qhi0lcXbG9`IawC9d!lD&~KxxwP-NH2Xkz?@k=V1rvqXbGc=??pK`BFphs=_iP5!mQ}Lg&WKBtzh52Qnp-m7g8FX5-Z%%w5YeTBG`{4{Nrc2#~PFIz@o<z=$0tC~JT$t!PL8WtoSn@_@M#*HAM99u9Yb<DovMgVRNBsN82N-Z-afhRaGKNWChXk3M$|czc3d)!O_uqvQcrLnC0(>_-QVWu*e!S955Kr7W9EeyV$NJ?ZxU!3J<4up^|_(L@dw&ilVm6Y~OKPa3O4m|BsE>3l0%ka}}5sxXX=y(?lJk<trmynLSIiMd(RF__K!n%;ATbDmAbsPe+_QeGqJR=mf0bIBx|_>;0$=a6I>FoR}AH606;+Z3QD4MI;t^N@Pz$VjIMMJzRtKxs0@e`fX4dxQu}Q0R7tKH{|m16+_`3tF6~CA(t!jzY;RJ+B=FGfU|S^SyMct2O}+!$R2b_~$uU0EqU|miY=u>lEJ-`pb<AqwO?MMxMz-9L+svRn@1q-?hP_EU^%X5J~^pVvjnH`NS`~`IhGi$f>Qu`ew`RWw-|`?a4v|f;e7<m_IRW2g#p{AZGQjR(|!R!g}nH<HeIb>y90h3yEZb<s`WgZdu|Pw;K(O8|O<>8*T4M?|`|*e=NHZbK)QSmFsq*y)=h)n*aG-8VRv2onDj7WfC#;CL##!|JuW-DF$<kj+;(}Bm`~YeWcj<_6>NQqCKl_GD-gHFK@qk?$W(m_u8k;7*$J9nm;;9{~1;<^*gl3pmbncE2nw`q-Rk<cOxl(E1A3>d&IqfN8A#86}@3<V@?fK&5C08**Kk~>a7E@gU%iYI!?J=3@3)`@QuMhK_vB_$+`DKV*;O3$x0wk&a{9l=$9(nlHdC>t0s3B`L~EYQEXB$ZtV+^K~iubED4R}p<8(B-txUeg9(GKfj#PHTCm0GCI28>Xw9Ck8QskjaF`#N-!A6}Q<WzF{XkVF@?IZjuJ5%cz)SDLP2i`wgHhs|h_szI3cp51FMI>QrcTYEietL3`~aIv*2rIRyL=IIsHNwNBKV^1tX9ag_qYb=Ns8&9!)>EOJZGH%ctdt2xJw9e#&v|1UzU}0N2wz4WW`0{$q1;pJ)bvm_svDeMgKEis=BIcaa!>7`LML}Ri(Ebc)`|Mwtj(+!C=oqYlsE1&j|@T`Q>z&*=w;-`;gNzw(P&XOy38KeieJ@uR>rbfr8Xmz8t|P3a=s;BnqYXzk>61f6Rk?1`LC!wEiMqv;*u?#I8Pk%vyIxPWFFQS@e877J0<&hCTU6f-XjIZ*<ts6W|xA_TIVjJmFjf%=1ereI+a|x_ZT<1gE#Q-v}7cBuP{Lr$Txe0u1MGStD(Al~x#a_gC*JLcO{oI<3P+SZ)W!R^lF<@#m1<z;12`W`oU~{qZyKhX;M)b?m4K2eXDzIqO$1>582G-+<@W;HfoTa45cToR8#wF|9&<<<ItoS}_Xc{K<#`i1DaKHDu<D#}Burd)?|NG@V~~rdD+p#KN&_OpRWZRH?A)4l{wM=I#sYp6<1P&ZV?f5e5KzxhnQO$PJ++h}{bOI0S)Cj>z=mc^vF<cpq0x{loQ?&5lMSS=d=#BhEd&h`1rR9?Zph$ySR$LDlKtWC>1}wa6$EVmKRWxWQQ9o}E?xHa!t8%1;P33=uQqvV1}92XEh#mDI2Uli8Q?nO)Wql4Z@q+J+>p85PxUBZE~Bu~&sLVrI_<mpuY0Cat#ii=`+(Pqb&U=mM%sue;xx%;y9sy%TwU>s;lG5$T?E6gH5S&iXu^X@IyE(J7f)&wifZ;Devj09EhGqP_S`C~j1VDf(6B_WfC>LDjcDnHK=c7Iok<o3k8Kg_Q$Yt*i}ZV@Nk)CakP$v4b!)MYtCe6Ws$rT}0LX3?`m@!&k<e%hLn~cx)okcwLc4iCHw3S$;7DKC&F^{_20`Jxik}3FpVRuQr{H5-^lx8W}SK^_CJiEYl)ZWA8}x*P^AcW#aH(CRo&%_8LDMv5Hw{0G47(E!GD30y>XoaqvAES)E2d@uny9-U0}Y6{Y&POG+_MyT=&cz}~x))n}E191~aeLlbL?Qs=b|Z|`p`6OdA!!F0MtY$X>p1gZ<4UqvsC8CQz9&iCRY^i|nbvwXhM4MXe=ualfh3`(yra_VZ@v0XMTL%3ps?c5m_4iJUG`tC?71^TO2AkyR(#S|$y0u>RtX6Mr6$p1RXbCLJy937a*i*=_vZ1xwmyRpo%dPax(+k0jjBT_!t%P4~6Dc9xPz6~<*n8mc|{nX7oJ$H3hI+My~rfbj;&)N-ZORr%yg<u2wC}8rG0;Thh)x;cSigTXB{wu)!6)lS)&RZ5!|GLjF8aP9Cocsa;sH7)y;v|z|=MmM$3L-G$GkjH8!0ESc<wB>U8Q@T451Xi!WjZU-fCdPZ^M@i@ZtE`UW5okV3!t(!>S-z3&SKIOMT$48PG6YJ1{b3F%*j`rNTZyFLCP^sjfvHe)@Vx8fSR7ERl_Iy>B2~-V|3flp2R3qTae;vnyI1!s}j*t;hRZUCf7C;q-}(88l8O5Y3n||kzw=cwWsY=2M)?m$$okOrzWQ?jY=TPb5#gG;dk1*6taUe=p~$3Z<U{FEMg()f!c^Ym&=rv*71poaHkjz)7tn62oLY06Gxqq3K5X)N6A$ee1wkxIjqa95QGs({T&5wCk`s9Vuz6y?NKpN=?I+@9ZZocM>ZJXQ&E@}QGMk1GzO*+!#U|<Gtq-%!Yv{^O+6dxkwIyqlQ@veELj@F1~TAc{r{9pM|62hkpkC5=6}`4R%9tJC{FWAca}|m>S+CWG#YP|-9o;62#e#YhF33)*RJP+9vk>YmPr=hL6Xiq%6?3{{s_zfUw?Tb(DV=O_$3lf!BmA2nT(n}=`*uHiMDAKA;hoB4t4lC9EiOWVMl_xji#qszkb9HrfJ^_<_knXd*8N}_&ugdD<dgJ(N(P0=v&4}kg545yUQw$6ngJ~B$F}68*}E6>3t;Yr(YYVA~!!FC9g3kHMThfr3f28czWy99i5q_U5F3RL3mSb%67U|9BozTm}jhTQWtBmo8fJ6OmV3V@<KsnZk1SjY~D?8LtJ<H{e+fh8LLtmj>%4_{YgYHl62jqcs)NyzA4onukEV?@EalGS0zRvAlFkxy3bR*RtuT3NaNhO7nmm(rM5xveOE-Aaks8?We>q>pK`mybaMk9sb@V<^urqYj5(z;JG++u+Ie{PjcM`IuhocvH>Y+xl*AZo>0<3T4(vrKiM%DqaongH8V4Qv`29ANI2BiZ`F8KO^804%l4uQB19-o5+*c`h<2eFt<?Lel$M3v^$C;qvgqaGb*ppVt@??7Moma2Z89gm}hC!cKlmaS&$3to|R9V4xdu)ZoUY4v}uKYqe18YdG=O8PJ;wf1*m4@<D4^S_$zkx9B^yWzWpauDq)BDTdbe3EgF!(w_wY*!Ua9zF6X)CHy24SF3V1q79AO~zr-mw9|$7wK@zhL!`sSEqX97Zr`TymoXucOq$2g*N^FyY!7i&V6xHf!~6S{+SiI!qP~ml4eM8-5A-;Pw?_^Hq{)vLR|TGve4u{GS_<yyQp2d2%sHI`!4Ad;gF+!ln2iSy$4Fq3e~WOk4w9UPt)3yYhU2<$VHg9p8%~a<@=3T3YHI9@|3#Q2)H5CACAivMRT-^m)}M1EPJw*3}Nn#;Ib2p6=c{g`8OGgEk4F1;RJ1nXM-kPRI;0?7`R4?`anZ-CdivnYpKK)7MYzY&!utVOUL=7*A9u-tWu+FZsje{>avM^4>kgdiV&Md%#Y^sW!}#Q(6=9kucK-JY_SaY1AloHNXfH3vX1w$8NqX?QY@_!!)1FA~-*OaGd_v4Egad%|#BxM!Dlq9+_j=^noj?#+Sn(AM<)|{cIf^k42;K_u_@d{P(Xox}uk@xSs*r2w0XqMfi8-C>0^ziNY~R`_`5IJfEYi7t1b}1lq;2ijB6Y@JZt1(t)YlQuKO8#wX1%gk&5keUw(ZHEu4UlhE7x>o)FomVADW+j8?$%I0e*wyY3BvR2u1bz;aOFS!TKiTzX_*?+ZdCVn{fBv(H+EzUs2TFuu|B9?|%ME09x(*ITT{U=5RXciM2g<wV~Z)daQ_816!SM_N4IA1;|1d3*1Fapm$gn^QwQCN%^A((u(3mZ&rvg4GmL{(;<gH%LO#<2J4MdS+{lS5{x$iraX2e8o%iJGO-e2Si`)M63U&)BxlXo!ZnG)7_7Wl=F(zLUs>yC>(a+(M5Hc1*Cp_@?1!P+V0wQ6M8cbqO2&=?Qs@W`)mDHQ4AJ4eD6u=&qkVR$>N;e!_S-xMeHdztmWNZpulBheQfsQq5-(Z~KpUdxa!SrxdIQ(;Y8T=k?*xnFz%pq##2mmP7u(lkTfwlupq?sbv|zzISAs<eW^vE_{y!T_fAAActRM{-@&Zel=uD7O*}I3Jon81nr+a)O!jWSq&+y8yh!zjs40n@wlrP1S-;PvMs385DDcgzH9%O5{8*aqp|cdnJKM4&Ep*c0!~~^l-nPB^5R+3SJdTnYmxX*Yhn&gW=-Kpmb~1~nsyQ@wxmaz4tb=`v<ues4RpOleFK?(;~KkL9q?z*ULEl0Uch4N?*iE0qa3Ix`OssS_$J6jHMzdeMUBNQZ;pb>alP$#29NmI`BG)N?(_;)3BR7hBC+Sp3OO+{?{hd$mXABBSdXy9P@ncFb#JH$SYMiQx(Hz*Zcc1{%`g;mvs!x(fy<50lj>nlYsoS$a(NIk+;IP?6WxJ(>P}h!G1aH#)i*UjgP94_O^Z%Ln>qhtdPJ|?ocqdA?>v>RjQi?2B%O(B^dT`}JKtyVAp{9D^04H>&)N&;UnG(4KJENR+SfMD5)do+7+vKpA66lMFRD4INY~b!2bkCC38g2lp9V@poduf;mfYtt%f0k8JaY8RzZ|T1Z)`i{0|K;ho^BLb^=KrjwiyFC<uNNPZY3B&RO=$NM#SqDm9Drgj?Utm{ZN5-SSOe<VC<=n0uVGz`?C0+;%3|X&>9=fNF&#$lUYh5PN&Gb2?&vq;|(ZA8e=vl#xO`h1HzrW@HZMwV-S@_=&WcS)?3aRB%tl)Un7_WvE0v7b3`{NV%->>e+H5agEnD}pPB&BEbkjozjYf;LUOU+M-zj_M6mTQXgAm_3J<?MXcn%(DPV>hj}ITJ?h=GqO^#bxFWW1JH-Rl+m@mGK&9Sy4P^_@n@c*;sr?HN=Qjwrg4thBcA!o`+B;=E~WXSvG=s{0Q_=48~THToTm#i)1WW(i^I`!wIZjNSkZ5%NBwyu*zoy2;zK_t+>E5K;?z*87I(N`<I?|lR`n5ZX*uq9vQ)_p)0HyFecSbHHTcT>T40c8<v<&OyC9AJuh%*qomL8Ng#&#D&v(Rr^Dap%D10iCG}bUc692ay0vJJ21@FZEq^DI!00=u9|fHrwT9pho7;3ChWZQ@{d5v_N-y8Roj56}g&9_R$)*o>o94B*7|<!xJPUB&Dr#Ft)p=%v+XJDbR-zzApm(jpvF1n-aN4Lz@EWpXVoGy|Os!e)^Ij%4<R^zlkAf!4oSk(h;44m2DuIVk@yC1Zhe8A?|t#=H_;e<Zw5qIF#rRmGu<o4+I9O6hTS|*?rV1l9t{AntV~@9gpJ3L<NpF-}9;0hyKtdw$EO2rbwzMt3{!s5qP7(Izre~$jPLl<##Nb>&z+Y1tX-MorWoYF5GySG7^`zkS0%R5@FNq&=I9Ox5KJ^x4<LVaDbQglc<ExYBNbLsny+t^B8aFt#B$J7hC=jypw7gD-E}deMXy*4q+MVaeHPHMD}jor2zd>uv?)f8Lv;#zaGBA4)$n(&L&?@L+|B6#T|>WyQ4!y?}$uj+-031viTVxDiwCB6Iy>-pTk0APjQQAssm<Llm1Z8>1KieGm&OzXrXXepYFeFVs|lVQ`PWe>U^#^?mm?O?hQFNgl)lk*{dOq`)VjMTF}4&99d|Zi4OH-Giotr7XGc6X`vU7f9W-dRP)R`Y>I!&|5E(BwvQeY|Ey&}WhPR`h4{xZkiT)MD0}4;b408Ejvo*IOjJ868oMg<z-1LCe}Fqd=b-&R2mh>Bi$!L?$s)-MT(jm+Irz7Gi@Ih+&!%7U30<>{q5;c-?ww%yXp(TA3tW^LfW6XK3JMVxhVJW%>Vu6^O2n7P-JX`(#*Wuc#>7*ieX1?n!71<AtsPX_JRNN5p85^l9n5pr)e-vjB8?5?Ne^!7N7nX&ekj#4(K$52!#JF!G0dX=YthE6%{aJxr=!xFoACmoI}tI@^WxnmsmFm(hh}ozatzHPYp&ap$|N*95jBTfP_Ik@%xi$|?zEs;FIBJK!8l6MKvzfnpF#<ZKK!eG95i?q$?tSFeb4cUFc^S_)kN_igLMV<MH}N0)w#LpuwqL<aQ>j2Mov1qg|)aq1Dur;cCbK=!N~5w9nhmWKn4XVKxTbZu8|TKiBY|`2@7$7`$Yc&01;NVKp|xwT}@UON=$crevFmIcJ+{7Y574CZ7>jq>_BnD2McAO?P;rWaYIl&NgZTIi7Sn;{RJ;o`)QrLPO6t)0HY_E#S@M(=aM7iG0~P7hvUjAOTDAQL$YD&>4UR3dd1k87TF^YF0kySlh}+*+Z?Ab0KV2rZu|Et)eQdPWg10SV;M~WCZLTq0ka(SR^_03Q4F5s1KeB;{jK$XyF**7&A>9R2|$Lw0lVn!7=eym`@B&YZf0oXJ5-?%UL`;|E?ZcZev<DjtW_cW-dV(Cg8>!MG~VV0ks=^D(|1}{g3sasamX<uvc;U%(1g%#47V^OI~yAQVmsT-7dD%m&(%aEZ*!vS>yf2+b)X~jGKyH%&mb08%_n(B;`AZVlA=3}G+^R=4+AM**rF3fT5$?WJIy<ZROpQ!MkE@fee+I87JpNAE53#wR=pDen&m@gWGcR`;8G}|`VHg|hNDY*b;u2?8n2<;mLR%A7{G&ZjNM23lYK-&n-B)F2i09r3SIfCu`@rc$!{!60s|u*BytortFy2`@c}0gMqc9G1RmxuyQw=8-)(2CP1NYW7<Wbb!HU=ojt*RrFQTquL(}nw%rZ|seGStt5_`s$I6Y!}lmPgCdFB^Iu+%ss_EzhBa9dpO2SV=Mjs0<hmxL>Ls_v~Cx580hzMIkFkUUE20@AJ#00`y<38+N?Yv<=xyUtV*0c#nv0?UTE^gY|cPbT^+K~ITTn53YdqQoq`zcR@|;5&m;oJI8O30K0CS@c|^>OuJRJj-v#x<DkwY=TUOa~Q=SO(w{TBXZ9G@^qYs#5mfJNQH=}kZHRyQ<;UV@4DQm*H2Bo$};S;qg3k&w#jfA@luG4e(v3<%n+b6L;wQG+@kkygfL(RW=}&&^esCvWFXe`!-O#Z0IV#)MIkCv95DYkG%ARfgv?XR>PiGq$_JNK?gyHH*kO!`7^G~(P7h#0v=Dd|`pQi0L&1%}IV|*-qOsX?UO+)n!2t_PmH3d<`x+zVng8&BbQLq3iu1t-HTmy)yvt36WW+=+G;0hkZqGmA(LxXPT~yJL8&isLrcg|Zs;q0B18!P0Qp{P@spCpD12scB|7nvz`)E83*Nc@(b$14e7U&6;8mt<t+Nsi@&^9eZtrp(kGJ?97lhQwS7{m~S31I_ta81e0T31RADaLyJpwB96@*zqCFHONQm=b{M_N0Rz1?;EMnTweK(8zgg!RL0469gTc{%wqfm{k}QG3C`X3T<>oQk6U6=6ytr>Q-WTHcU*jaD%9LZA5QHTy`Cm>ZW-kd-Piq-g(1QS8lU{cE&=MG=0z@Nq7OP04gfobRT_bUE0q*Khm`**O9a%@GTl1S6fML{-u{WYOkThn4#eq9q&MlCxrBslWQgdBReyC%Qp=Ci)M=+V!6l4<Sqi9`seBlfqb2?Bs?|vCUxrN4mv$C)7s1^_0z;LhpZfn@X#oc8$ZDau&G$=)W0A#044@1q(H~m?LeLkF%uf_uKW{aCSVUU`izBVJseCKce#fijPdxWSkX7Uh?{T5?Wv^#u09zJ90$=4QVCS*-S9Jz-5<-%3nM7Y2^tNi0?%s6aP4w0O_w574M#27!xl;=(-$cEUtmC%Ts0aitd^gelQXsDASdy-*g!Ve0uy*EvqAWdhj&jTUWal0l=oT}<#zrJA@Tg^85nAPPz{5~dpj?iLvmMYq=#^7qJ8K<@SNX1I+)w4Wa`sL+DHq?$}90{Y6hrzP4p*tj(oL2B2gp%Z3y!s@)&%02ah<`BJB#7`o-m20`5LbiuXHz`KWDKRscYZ<-H}4N$e1SInI?(a>OaP&vJ^1S2~eeP#PYR&2r>ZEL%Tav9#**WY2XVr;fYoHiT$fT8xyij7-OwjR5?-C`qQ>n7679ZCI)HZUR=F;JVA{p+RDg!W+s&0_=tG9kBAbfLf;N?Bxiq(P_c)TT-uBVm}sRc)wB0-uX&hE3;-tq)*F+6g}(p9$`ffjQ{l5iG7kdZ~NbpZ`31+CEC_XO$}oAvU*fb1UIlLO_`-qpsDE;5AF~_UCUJ6ng;t^GklnsV0AKUDlAfj(77Ov&_GW|uL3zM{5-)}JWRc%1Vd)tfT}a8KDEV9;-#<{U0diAFZX<5Y>CEBaEnNl?7h=Bq%yAJY$n1FZt@^4sbj9f1CmeGCX8i+nTUywVP2Uk?~RFv8`BpvdvuF2Sz&qIyVyLCYhjuJYHbMC8&iivmZKp1+9IBop<PbX6md=|(?TC@DdfO3My})?Qj?>lXK)@37uDI(4C$S8_Y5ia*6RL|yWt8OA~wTBX<>I1su8ltVt<vi!^l9?;@m!d14(BIzG&A(@_v0U>#mH^l5|kN_9231rYJohc{ifazNyR7o(X6wP#mp$-KG%uY6z_w<Z-NGFyQl8i8DB6KCd2CJA`14w^=HGrIn{^yb=TDa!8r-7^htlPqg$)%_yV?;lhr>I2LV6M4pMT#qA9S2$Jz!zM*{t>}xNld@ZyT1das|_1;3gkFs9TxdtPkY-~H?p*yCg4GS={0F<CmkWZ?NrsEizD860Bff*=j#PF!DM0xWqDP%x=8BRPpBdFQXGy$7KM32yQlzk26r%-N%Q9YPBhl(D4GlmwapmTJ`5Cy|1;E<XVb`QUgu=E|8Be`viFBM6w1|*q7BMAx;FiO_9ssz}-g)iK5(!5m-CF-G;p#&XK&wLrBw)y3?`3vo2a=KR0M<<^5B!ier$`G#3Afuvht*?iT-C{)Nh=bZRQ?^}((23?4xGz=VvM6B9#@z=&gXeLDW(cFe&@uX%!6QS=L8~VX;Kk^T-Mzwu*W@p)!Mtr7$jE_qr5e6zpmLT5#m{MP;uW{ZVX4y+$JZX#{YLtukFJ8^x0#+SzY+p?VUDvhNnQpCZa#~zkUri(u1jP_zq5~TTyj;7%`V>Di;GA7BjGh7oOCvlF|l60A?<Hf-O&R37?|Ey0LmYF>HMpL2w#`J&v`ULJ67u%TYO@20(F=cE#b1e;OT;=cwtWL<B3b9V#n~JN#S8X85&IEa?1owgX$LE9}Kr`%zaqcALG0xl_QLhf|9>O^<+8_Li<P9+vENuClYuukY7(u_e8I!>hvx2f|w$7oES(ME|u+2D(`xLj@cLxsI7kI+_9Z6f-Z2H&|<B|7~DH_VPv`+{l_ziSJgE0gAZ$EGZ@cJZW-`@!reaRi`0a1=G%pDIO|=@6YMjG=IPvl>{s#Mq#)ZFf>(VoVk^N97vRVY?Y^HfVp>{&d}Agxp<RkfZd*hm&1auGYSuMmlWfndCg8W#Y=J3uSSbJjeB$fniD(JpmyYgB6+jTB-KFYG#E|e+Y5883P5W`mj)Kux`s)J`c~x?@LQ|SrRbjLgX^;2@>}hw#XRw@i1npXmm}7MU3!MPU%EH>TP>d_ry$prJWXWy(tca*lfI6J30!KR#v1}W#L{)=>XdT>BFt92NgYCOZmVzQ1y@_-*gQ{GU(rGH2;tRF@m9k@(!<;5~CDrSWH_>9H*x|il<t81kk?ZFT^^b@R-M;xUs2R8(P#e11+wH)2SuV94n;Nc0eGfB5eK4v4UP^&ZHyM6=DvmV106eIX)=QII*q|X0qrL#6TQGRU`qxAg7%|_LM1W<FD5&udrJIYC-@R<@t5C+17fZ<c3!tKwgm~$>j**pi<gx`X5nt=hCy*e2uzpb8zY<;VGtqQJ-MZ5A9SVVSgZ5&#_XE1O>6vV=6{Z*5nQwzu0F&#Ii!LZqW~#YKPEBU-)xp{kO)kMAokta5Hi`lN8^21MNVLD;V`_GJb7;krw7HSI!jr9c{bm3XbCTT*5L+Z+R{C+b0f8VO&=e)+W5+HR3ERh<Ne4;`p~$||ez2*MGOw1x0TaAOO*;FjZsH6jDW9*)i+l}8muze&8=#v>;&y3{6psp&XtQFO@JLdbnBS11R!qzC28wf5Z*QI}_^8kRUu83=x%$RWUI@X2VISZ?C>CI?QLMGhQLz|QIFlsn+Xr_1s^4mU$?>wynd5U?7Xoloi#_b~5SSZ9Syv<>i-!y`!J=c0;6HJy^d;NXLLfCE+?vz+<MxUByq91zkh%Q@;wKhk$dl<`?O2^d=<lgZbf_vMHN&7vIGj+B+e%sk6znG~I4Dn2XSBDS(L0^taTMG0gEAsua#t)#c!hE#_#{2zEuihrV!3jl(ljoFyk2Cfbgr0)y12R6ER_>=b5zNzQ{cuzgYu!}gxgMH&`M3SKK)nI<n&_&saA)S7=(>HKfIb91w4y(^nYHzsQz^+SdPE-SH1q4-c+>-3|l4+4pb|`Kf@I}1nxt1@uHFO3Uu;Z39EDBM-<_Mm6J$3i{qds#I#B<m4fIb0fol}E1*9=>TBeQ83MYop`B3IKYD|m{hMe#A>uS##^dV=6dPV}tNF(JWV9=AlU6n7TxE$W9?GgBFTXxNEjA{aiAWbGo(nvQrI6+G-yD2<iPaK!?g2ts@`j|(#@=(D-0hx@#!_sAYXb@@utnpXMBMvG)xDVGM|=$UMBQ=UmTeLX%!nTLb><>gO9ph`$Aa=(4ZhFFN6K*xI5xx^Ihy768TsRg9A^CI2}@NVjQ=6P|Ejo!OWSMYCB^Rj#rldCgI_W)8yoMZkXpPwXk0YJnk6N_Fbt~_qG00sr+6`Xtgw{oe?xt(rNS~qIboWm|4aGNc7x$k|4QK?%F<I+-dap;r!hs8^C$zgvJV}c+lxGfF_i3y;GwWkMZV7|rf8lddWofO*!cApcXnC#IW3YOWT)$~dA*WGi@DLUSSc^NOZN0y?M+o%`AgiJnCdh(U&{ue)lQzreiI3XSuygYoU8JvK@~FYGLGXVd5{yZtWy=??2EH$uki54fy7U#w|>DNN0rTPT#Y@2>(}GBOuc_04xs7-aXWp{j<NXF_jUdKCnSuzI?fNITJ|S?1E^0T<k`G5&48F;26rTVK@6@<3MvhixP3qJ8|YjlC*strd3ra?e)ScKVr4<k%!f3C_$Xk(p7Nt>Vna&aw@{>{sxX^Pr1byJ7LpLSt7%`HAAFXlQs0z(<DG6mKbH{e^mL8&ipuh-icZz<;BU3=JuodIzJ|8A1q)7=JFM2xJTaTosAY=XD^}Iiu&(Bhct#zE%pWd6b1Vwh;fWZ*BI;itd_i%fcYSQuQTEe^EBHxRO3tx~lsATOj%c1$cv2V;_<x5uITCQEBH+``2wgqBEW;wVoZ~s*+l2HJ1cnOP_??asQz}aKIus>*ESYB{q--lSOt6jQ-m7B#2p_zWc9;QV=X^NGw??eb=&_vGh*L&VW@~US8|~&sw^*&m+MFLHewUMou86IiZV<!Q@auH5Ytg>anG*~>6cG%$=a!$?pcB{yJOU=IIi=d4fR|^)ev)c&9pvm50p=bAm4`V0t3e(al6neJ<i+xB3I{eQ+yxWt2#FJ^l(+R*(1rxrPeD$`3o42WsOPF}^HM2}`!ySyTFMm#dwZz70NWW?x#?E$8vS`oz3tl1k@sXBd;C)&MQiC;&TDu-QCg7%3x3v#QoCor3j#w`{qX~F<`AJ}ig+~ylY{yScLvJrBZ~oZ<kgD;pAJT7;%;6;DNX_(uq)8PAp^ctF!ckJL!-*8yoC@Ftn{vMDb2k=^V+*{Eiew1V8B!&ra%aSNK2*5fwkvJ^tm`AW||=(m*}&r)`-eeDe=HV37_qFH0Z};1@x^|E{He6^<8jqvfhXr6+%Foxsh2~+LT^Zo_?q^tZcdrkmLSC4W%I>kLW^JvmvqAsAy%}#N?fcZlYR1V8LHyHH9S&Ko~!WGy0=*-SL-1_?@b(uZZAiUh&0itOE)W2tie-_-I$~|Hxv}EC`h{;IUEv94n~wC~9uY!Oa45KolG}>H_EBWVJA!`Mx?7)`e}qBf`@U!n`pOH~5BjMU?Oy(g7KR!55=e-YMbEmDIe$4nD(=qXB85Gt?W&BXjFpq*Mv|pf21RCpB%UA+jtwa8Qx)j}Kz;Nj#CJ>8+Lw2kt8MvX0HpFdmKf2C<bdF<a@T3AnA*iwqfgP5RS;wd3Qz^b)C9AReL;K#O-0(_>o$s9*x0S=1*fRt}8YpQZEZ(!kd1KFl5t)r$N6I~<7%=&UP2ep??+M6;3rXFMP@D-7KkA9^z&`rayX*)W9*h<@B*xp)Oc9q~LsNq7!HTL#DPfTSjUwoADB%CiSH3Q-!~PbNm9ApCKPnqfET5<26?@#6Et3;=5ONLcSOz-7W>Fwn~ZCHS8$g{fi@@`PLOaJ6%^xNtER5nAELkc$SXOs}62m!~7XT$(f4=zw>GL`l-ct@Ko=Miqt3%ZM0k6o|OeUMYN3q>;1oOJjxxLqS!}U{lymq!x|!=1H7q>3&3uu6HJAwYS#j1Ho2GJB)V`Me1TS!^J+vc)3-Xq}jzvVR2W}`l4l4U~QP2uyw6mg7+JrqiSPo1{l^&%LNfc7B^Ac+Q7mPiT#OJ&>B&}{WCo8WXaC(&SdnP;f3Aio6XN7M~t5GTOS}<!$Z!RBaoZ<u{;Pg9?HV`UJ*xV<;Mb{0wpQ30+yr-DZdcrNs`1LlrXv<OKk5n$u~(SzkhL?GGs~8F5kh9x~F-}hZjJ6DbV2hKpEqSXLj;JY58F0k^@Q}(c>xyQMC4`deI{}(hz|sM_{)qIFhC2x7S;;@_@8)9lwcQHWN3^>~4O<*A-<1+f}7>Fpsrw<nE-U*+_S!K9DxmWNMz%>!#~!^x9h-rtU-iMN!>q5eFfajovl%rDv+=z*E=VNI5fAWync&^<5u&w(=K1bTG6Qew$#YM%8Pol#M8~ReU{vYP)>u(X-F=6%%>KHZ-UkTnmerKO=$KRvYwqh;ZEw1a15xjq;DwKOgy9{;VY8!;W91Pc}w(2tz_FoN(*Gfnq<w<Cdd3mhym@n|O813q+FEdc7&h0I`+;unM8B4loA%iS+Iaa4v4H<`$*I#_R_w$Dj^>nvdq1AEiH25+OQTueM`cnn+&a%}D!`5OuUkddot~kBKD_Dsr)mblBfYgvnA!nRI4zF-Qvr0^0bt%#w^+>`oc4Eoa5qYPKU6RRT?sWzHo%bAAZTivNsRX4`vB$;LeXtr-M7Wr#$H5EbV{g-=z?KSrnmuU3VY;kuS#QE+SEoMg-w8{>ksS~3flnc!23flxcVLJo5F)#zfd**Eh%5fm?*DSeukme>`988v{<l&D2_%97x#k!$hO4g(4iJ<F?hjrSk|im~)MWx?o9@O4Ap9tq`54@Tjx>I$h-jId&vsDd#l#k0Z*{{1^U>7vL*&lEYoQi>4E-T%?qmZ%gD9s$BfEKB=(P&tdtkjU?d05nenY1c-Qfb`yE-YW%01M{f8Jj%;*Bq_Fl7hMvk9XEA@CnhG{4ZV(mAP3^i-B0r=TJQthY`A3iCS)|Dvoi|7E}v-Kge*{vd4NVmFw&}(5b>r_=X#E=`&_zWiXEig0)?hZOkD4-P$oz&^OR2Rv9Z7dvV}9<UR<#CZ}aF-Le<WnUGM~UWEVd~BpODziK8q@Vw``EFC|Su#Jl#|`-UC`f{3Mhe4{cRJX33}6_p<_NSZvgXCK48@&_PdpbC2CL^IOZk)Hq!RD=^hGnDA}Y{Pp}Bio|bd&ei*5wdyToxo#mAywe`0lplh+sDm56E@w5`vy1@1VD$5fwU8@(E+Vjom;RFnaRwTOSSNGdqJj9!tT{4Q81?<2MwmtHUlx1Vvw@tIAXA0Y8~U^L5rr}8zpmk09CmU-IuV09rm6M0b4e)G@N^2uV_?9xS*C_jSFP5Ojy!AeKI=O%*CVm#QM@Ub)mVS@|}#(a2EM6Zk6*d3E3-NL}YD&aNS>Snx9b-SYS8i$(C9i$gIk}{d*!wFx}WuEV9p#d(9}rS*92fqc5`Dn~vO(=^pZ`44DolQbZiRsKz6@PI)Ve$TbyJ(PCDofBwKRkaDwRY&bJIlr{B{*~E242}|>ul%BVa0{m>z?4@iN^KB(JYO<|1o_+Sz&Lqqh*fevUJ~G-Lj%(O=cXNJk5~seb_jwLiDiqzxA@=~_dYXRmMw2vc;*c)o6p&nr@oiHC;LVhbg4*6~V#Tivr6T^rH3o5J+IT=V>NlhT!K90igS<%SY+}gu2c56ksskRR?hZ9rMyW{PTrhG5qwgX>GKb*%PB{S%4-R0l=z?zx?mF}lF((WdsoqG}yv9~E2vbsqQ&7|rGNx@u)itn*qB`Pzmc$G(Yn0tqsH7Kt9c(CF*H7wxlNH}UQ6uwcp2t>#tXZU!;5{D}aPzQJe4ixEqX5Rmtv#7y(*tvIMIR`lwuz$!c_MmSM~zX`f^m0el+a?RKs>{-|1>=E2ZWnK`~i54ZlZPv>}@NL?PR<G6?2IhpQs?`G}w@Wq!W+5@pN)qGpC|8;f~cQtY|&&B?L-T0Kzs{;+&K)1SIRgO6+?Cc%IVk6<Ud3z7-sGqGygw2wlXpJ^in$&Sl!PL78oPvs0!ul%T4!2Gmv|p_@X#N!j;Bn*uQCm)y@D<{K$<$=A4<MvjP6pfH3n<w?ObUyL})qSqn9ve7*r<vIe=TPY1DoTY_eF|kiHIIHgX>WimGvm+`qWviX?Nc#wdFc`9N0sCPI4!L@g!-*~60ZL!wd{Kz3m1f&g!x69HQH&{T@_ux7*m+h@9#3TiF_Z%1S|TtH^vSbJI7BF;TfwM9-5uBFSfP33^%7U`4}|zgbQB{()d*D^ig;?u5C@b;+#bO9lH?IP&_-3!Hng$UeMh8D2=3L_(E#b!Mkb3v>=kz~A>lfYxPdAVf>B(2=nc0bBk(f=Ji;1TmM%yg$9|wYyOrL9)6E5qGNj4Dh7+z*ht3%78!e=i-I>9yW1SWSrtj?Hvpm`nYBC$qrIK31Xp-B{q{LJ2LK1S&FPoaTLW7_H0!na{aQ-AIi2e})8~0$RZ)YN%t*gu2dW)jqI$0Biyz%~;A1JU5BnwXuYdGyNY;KrfxU|@?Pio{me!DXV+xd0v&xt})VzFO!?wFj}E5%_#(@b{q_kejJ>;UE!=lYrSaq5WG(WEaHvoa~2gvYGLwFbP=M6`A)ND)?5Y4k0Z-h_Zgg2!bk07An>Y46U#Pky?Fs+I^<wVVMt>CVuD8Kv;QW?5vS6!=U|YMN>}c6!<~g{hVb?s_#|g-lF&x|N@#)C!<61z2e4HIaQ~5*XW|3O2YK&XUVyL4UK7Sc=UFrhYQhp4r-=sIF;i!AOEW*^&Q1TBe4z{59}H&3nZ^51i&Xoxx3N9q#~(*@#^qQVI>li!7HIHVOvde=+bJ0nY5Px)Rym;IvBXSh_2e(pL291beV3L7u6&Wgs-Xm!JC381Hip4D^O7Asi#<$vU&K)Eb^pn94u^h-D2NPC~>1Wt-mu>Uf0WSSk_trqK=Bsk2ksU))nxm5h_f?c5PnzfuuiiuY)i<auJ+D~abiF|p+%7gF&}zF&)3XwH8yPw!`L@2}*+Q+l>Orm-&xI5WQ~#j~ZTRX*4w&ncQeoX0U?w5w;Q7rWV2winVWH3R-N4EgEtTOHiBNKh?5=JO1NB_611-cg|0Ru7I1Wc&6P#_}|!G2=#AZ{c%G0QYho9Kg8mw?UjVXdLMJ<5*_WzTa2-*5MV+kgnc@?MLv4UqZI2`{)c&&5`>}7iBg0z_3-SauXk~$11?X#qaS~63xJ{@PJQ}=AcW)El#KoqLD{nu%52u%e!YlrBK%~nY#W5kWjBw$$f^nc)<}QyB4jMhDgI}qM?d#i7K%7x?I-b-T0lyP;DxaIuhAX??j&uoSl4%%h0B7D~J(yJx&6#6GK?`egb=lV>WzT5~^=RbX#?Z*GiANg7ju_iyTC~3)u1*;T!DDqkI`Jn!e`hRdinyp5!5%ZLE~YA32J$tarRIh$y}&)t8nh^<l+#)9R<c*Y=VEiYJzER-wel-<%xa`%YB-rZS&Q=ew@89RC6Rmv<W@LuZt>I+)Nz`$xDf|J)F;uHr;tJRDxemxcy#UWP2N7l7Yo^O<3}Pl%_F%HI7sg3pjq5U8<tv8u1DezFBH3J*@~n23FuCVet=kH7diprE9R31!i7e!0>Q)Amz#8QM?e!!`4uBG{HCas`)~>)~7sS3_!Xm3=3obi{kE7QHNGIUp1!dZ6L~_;kOqMWg*DnLRt6Rmip>sCzngpcx0&x?h5GBTuC&&?uB8=KBOnCUPB^dtAfm-E(!k=O+2J1=#Z01b?)Iu?7U!b0&}?mf7;M@(*T+l5#B4V9BrNim<5P-Pd)|u>{-n*W?T@Jm4cnAZ4`N@9&XFsBl$VZ%y^qMME4>lUHTp;rto1lH~&gEQFsE<U6OtGFR<Ok!?_87c;X7SF7+OR@H^c#P$uREb~@fL8D&7WO9NH@l`eaG%JGE*UKC;O<s$fNRF%s=L@Q_m<_mA4Lf~=VKkN`HhH9u5Yep~%r#oFSdzFG!$q(wu*?MM)g)m~4gLksNsiyYA<vo;Z~Z0YiG~tY;8~C-hLjI3R*XxdX0%Z^UbY{*v?UFGQ|tLstSap`N}jTCHjhVSs4C!@dd6maZc|=KN&sWNkaHF7yXS?p;Fe{EVJD|*%tR3#OTt?-P(L6-qx?(hd=!nH@2xo{4QrN<X>`@Hl?BWeVY>br6s)(gv!lbCv|ga`D%3IzBFRB{Pk2+&*vxcc;$azJSnMl&L>U&plo6o58NuupTf|K|EyCCrepoo_PFe~j<_6K5if|1ww8|vurKzcazfQKS$tXJpXp0flE`Tc5HbLj{d8J^5%JfTnVJN_r%5V{f=6NkIVusp{lB$h@fwy2)Swd9v|6Tv9=W4~_x~xR~kV;(6C6L-bSb$&74_5CZMc%BNVVbwzJ-A115P2RXmx(Ymq}_)}gBS=QWWm3YN8y`3;eidhSuMakCO_v&lQ9_8ezCR33vC*_t}8b!DwwRaLsJLhH1yQXhMwI(6bTx7Uxo~ZW`OYG2t&rrS$#QNi|Unpiz%h0%HW@le?@aIJsVK1IunO~qAL(dB>pM%L`1$Z*av?atLKRlAayXg2GyOwY-+sU0D4={4=w<Ys10zJ{vz{@139zVyIXKVe8;={b9}!q1D-1RQ&MJThLkq@7m51+zxTfo=m7Ts@c=3DCWAfg@o*x<M5_-9JQWU_18fYM<*_`?lKdTQeIJiKB6$&3++`Px#()LRbO6`cKNgtvbKkbg2Do3aW3MvSynGvqsw~qkMI-v&Ewk|u0wI_seekf-QyQhh{`jO#nu6<48O}YqQ=JEFbDdZolSZ>-rnupo{%x~;WiM$Wa3$~RFr@&ZY(X@ROo>&MXr>apnV$XGaxf=<Z0WyO160Om<T6`sP0K7jU3>msvU}TYtuEiwO{N)~t2kLDbI1B4%G&MHIaAUdl^c3GTPeW;&R+k>_7Vbb_vY)&?AG_tH(amTWn;&_-&FhiSvf~kwLcPZjD9d8FVfFi-5(6Tl#RTE9imAa0W>{%mz@Ekfiwni5uq-y0)+@0<{jB-xsXh6Jpy!G7X-FPLZ4Yd;L)J{SVO$ebT7h0I#dA>snDO3v${-4aWV=eM}jyUgfi)piFiev2jZYga55{(;3bm_1E$(Ys7h3JIj^N$oa8Joa|frwWj!3MpwS{wrb%3-WPzD!k)eap^F*$WPP`R;Z((sH;<se(Nr3I&!<T-=tMwvu->S8gt0Vb8<`)v7gqR<Q;{GSC&r^y-*kOt?m~k+8WOp`}%~V442r({>caMJaWcWJyqu1Q72o$)NDVI|vM~P>XETt!0q|&-HtSW)Q;fJ&Af`RQ&_GOFBj>3(hfDo+%@jUq?2efQ3jukKT^~#gj96Yj7KoqPI8EvPQs<3}gP!x;?`7`ygwz@`Cn?$m{Rj04CL>=YbVIowEAQ1vQ7kHaDQVb>rDJUYaQlOABJ+$~_(}myjJwEM4YWzxh&dkDpEjGeG(HK*?v0FTnD<_uAE#&e3AK}JKZS1-+<`g-V@$G8Ko9GEwacy*`AyF(57T7g?`*Ab1U?fZ`l8S3>GMR9uccDTduTA^Tr~<RI!3SU=7aP@7H4PZpTT%UGWl(!Y_{SU9iIL=@Qz)<LPX$({R5_hE96B!up&6TWff^)iFfPjCd7F)@G3#WmSp745>CU`3!l5=xeQf!cA!EcYUv*eL6b&38uZD?|VxDR0=Fm(G=cNQ`TsjL%or{LTjE;gjPlrqAfiw{6;6>uu={p;Z!jtsfiCyaG-qMQa=04kUg63ltO~5rlp~kHrjqsb(%;%Dc7pd&>hum&M+ra#FqMLhOyvvZy^o;<J_L~Ec)N3l$g^8X>K~h=?6Y26L;VPv^3=h4E3fGDXer+pp2c_=^%Ajf8yNs2W9Rda2T8X)=wDhf&#z6t&Pyief5>I3TflwwXIi|o5I_Z2F)nz8}LZV~0{hST4k?)@IJGv%RPtd>lhCI9Lzk{Oaf<g^}!$NC;W`c)JCDMB9(i?de8of~khIwG~6+M3*O-F}CYL5YZ>YwiNCN?V>Q+k^PMp_JdVXc1#nasTYu@M}FEo~l^MAA#^2ualWbO=@DW1jT<e}+5dR?kuFwBO{_`t}6`PM*PIcZg!Y^D}?)SUj-VdZL9b!7TO|CuKQB5(<(t_b#N=rn)p{A#23RxtgU$Qx+Om9L1QEi`GJI1;i1@X%Jh#>got%Dfd=Xj?jL|&5vU430TiE(8EZVW*m*1?q8(ckePnpUGkY|rgb0ZS8)`jlR97ocT$C}?rF=WJk$5Mfe;}aB2ba8Zm-z{zDxpd`{PG1=_SDzAS3dIvW8PjOLtB!t!%|PuB+1bp}_SvZ*@5Mn3G_nA%dt!>(Km+TH;tV@*2@+NXIH!PKHNojDjn%2G90WPCGpU$)`T`fi-0nwwPq#w=8ekM;t9hGMKLqI}!!vNC63hz{XVfoL#U~06Gt04DvX)J`<nUUk9NG_q|?l3W+si4KDN}S7uzT&w7|NsV-7<`7h|r6`4Gh@5fu+I<0?h((?S<DSZ&4mzbyhi9I8YFdg)HEkK)0k<@`|<u#77S1AXTMFIAcju%vhpF?Q-sT}3HG#W31eJf?D)xWe~C4vNa%v5%ry2;H;rws%Phjc3&<HVY(5R<7A>3p<l_80asjSAu`f5Z@I-Bouh<|s_g3DPZHV!(0TN^BKP@&y^Peu7~axT_>P^+}pSoh$e8qr_n5UxFZLvu#S(rkEs6Na<(p*#g{^EQI{R_rdG;(t*W7d#WNE7@3|j((?SM;&Aft2Y2Tl5nsElUTktDG|5^hqkr4Fw@yj#r4Q8-d;Dj3URT0|t&P);BAqaCqN;VX+;chb3EzP)OY#%;*5WWvHLV2!C+1cu6`#SLGiQiE5nMtCS#BGq-Q7xM=BHDwKKqGQg;qp~ljJ-&j>y2Uv8ARC=Q}WXvWRE7t+5o~76GU06P{SWQ{mLx&#WmF?D1#Qw5ZWkk8TX**8Sqjh8ba5iox@_-hDA5*0n@$k`iEnX(*-H4B!7f1X0?v74(+GImQ0CtbLGKDwX%^(FTp3*&A%S6#xqz9--RAc)|^W&rnRj`nDH}p~5_3a(M~26)3~tqImDu;rQ1YLUs~gzzKuN_y}E*c6oYT_ye@KD}{ye`8}xo|1Q)N$>eSpS^oi=cu;`BY=U8QA?kod5%hTiez|ehj6-yj%1g#5nqLH-%`YPou_vx^YaS+AE*i$EF*7(^Qfv$Xaof+9qwq8`Q9`FiUuK|LX`ekE?evEQ+-*$(nXt-AaghVg)d5XL;>Fg}A7nJcCW<iNcIW3iqAGdV&RR)13=Ep<mQ8u&UPSj-LXJNx_cB&!)Iw&)-%iOfObAaOQeDr9@>PGumkzqmc-Cc3gC1(<ka(7jW(1V8b24Q;CvqLs+A%2Ih%Y8s%w!b^=SKT5fE2WaB=j^ic<lfKO`$3OY@sDEv-I2|HN8Jb>gNy2A|Hxekei?E9}H|4r~`=9;8s-Mq3az10Cl^Bm&{GK9bX2Fd^i^vUSi~v4r?1@EFrCBZxQ8aZk)>-vRj7<Pd5kyiska=^i3=M=kW-;$gdCXAfVTMi$6cu{HuC|3{>Ihp9EDj8I;Otp`A%bz`adwaraB@^dCA)@T2{<z)o!~c`7KLmGU(fi1p{xj1ecVtqLsxDsQVxY+MEzrSI8|-nmE;JkBYf=nJwtybY8%u-h=yCvVw>WR!Oi>;Jd6th${juogsE35W|AU*_~*2J^G@z$};M@VG*(91k(_2h^vu&XEUBxUnPJADcw*d>7w&fZ+&|P45a5CgoY&@u3-T#~!vNdRgrc+bbYM;uQVhEu{Ozb=f-nE~>AdWQw|-jGA;{=yK!>=OCOPJ&A`>m{xyoye35e+YL3>hjI<6A^M=2<?~@Ly@P_Zxq_~3zL&!UXGrN`Zk@43HWy=)hRp;td0n|QO`N1R3~361iv^afvVO2QI?|}<9()bVu%pXwWJcw?;JcMPf=KjUYgv0~%m~8uuVRIPIhsSa0A56Wviy^ecJPbliAvZH_kBZg$(yssuV=B=br>62Bqls+iSon$<mXMzYibxqRO8#c5R|(k`~{_?kZDeVCGVf2mVbKU)}x>Y<C97(p(~ODW3uO{UopXfE(yobKE~^?YhX0c0OUG;rHBffGlTJk4D#H*8ZWGHl>|#F0)m2pSUs}FNovJm{bVp=Se^w;Q)XxSlTVDqIV!U~qrI=Ag2z0=dIy4JwjR~51olI=mvfevbwK#5edyGo%0i>b!mdmEMP|c=ce<5<5RMwAJsjxZu;R_V>s#S{5`SRWMWgE(ZWUHTGdk7I8r5j)-t@lG**@&Kdd#Nr@^C?1#%w5dx`Px~4dt_!4;>(}=q|-V{vWOvEM3U*YEe`Z7nnF{8CeFfX_*k~kkDj}L?3EKC=L05PcHe^gzNnPF4T2IgtzEg%97+8YdjakodhxJq8@>{5(7)|l{4q98Y1T(%z!k&Ax5FB<e({1qk7<Z>IT3>={@^!b?~ER0XndILBU{bXE18ibKL}zwdg<zHFr4Wv0W5*sr*iS;|UiJNpudjua1iI%4y<_w8{ZVLgc84CPR*Pd0$dvCKUm_<g-Hm!aHm8sfR82Zc@lXZQ;LQ@`8ZGWdy*XZSdMpj(?YcuY%|;E%-Yj8P9NX)EuEl!kgVNEa0CBSGfPzocYYEhmpA&&uV`AEKDy^ab~oJ!M~fI+|24dT_7<}P<S3mHD$w%4cc+Z<F2(OM0LCMqDNoIv-329nI+9@^$0IuPjAT=B`&EEd`(|(7b-$7;Xc&AHY<%oIv_m|NyN)Pz|)Z^1jl6$Blo7A+$ve&AXdeoOb0=;Efx<L;nv4sH{^s%JTK2J^7K=`{J3%trHMdu)X>C32M`<$ZGrf)a<Yy<X~LPDr2tGVy5F@z;hp!<F^4-MkxHh=B-R|I?aXjDSRx65tq~DnMXqKJhyk^u*Uf>x2@jX`&~?Gb@+lQi?c#tco^280`fB@NebhAIm@8t&8|_=##0LD~aAvNNA=+$vtLSS@G5EzI1zJCuuf)vB1tUsZ9n+nSqVeg{ye}BpA|@V}ddneU+`}f&{Q~Mgm3q(ThN3toyb<cx(ws3<1|cAujq3_6ig@6yD}glfhs<kC;i&T2!1LCyJr%)eq%;Ea9rpAnlynjLf9Z{Y(nWlWX3R7&^<cVwQyF>>1uS<b(L;9t%I)r9Ll|NS*kUim-~-j~bDyHC>V(LtvQPn693AeVoq3s~M<{H=UQ~1Iy=DUJ-DndCa&zk)atdGGKXP<XW9+roR1tj6MHQUsXaxCtZn*{ZXt;Rx!YNPa<H^fzX`xwrmD_{qe2X8YA9ieqv*L#HkqpM6l)^hF-oVdYf^Vy%*j^gj-wNNX71X<)zg7<-Mh}=>t0iMSrmB$cV_*Q@r&o=?1p<Tqt_|p6+WD-b|0LW<6CqK1je81E1d7nySvJs1e(_O=BUd)9GS=7zr|g0n^K{;lROpFs+)PZ(0c>p|<2=m!Kw`E^<_i*+y9%cmB8p?DhIef#yn-2;E-0;~cP$DI-kmN;CJ~Qgsq?6zEBJ&LJs;eHCUSgWc_;jM=^g1m65s>k8q3*M4j^-DLUV`Bj?XnS=@zd*PAZJA);(NLScmn?Z!cn`e_m4iC;=Y$!j(V?W{w9yi&XlGBCryd;Ua*K`5lnN2nlN^u2Plijdty5Gul-?A&(goFPL8<<zF)d=9D$fVP+(2JH{_G3><ShPie)RPFpMwz4#R=s+$*&YWGU02r$GlvMoMPs}8vI%DNP{2ax|ay{^8n9cw>jqEl(aZDFIfi@yp{*aT1QJb!;HD{7948x6_a6Kp{94x}gLSsXUW<~@2cuoPcRlv^LJV;Cqa#0Vz?&56wZ0_GuoVV=w(CvG42Z6r+!c-=&`fO>F-wx|;i@jK!buhZK29KejnItjO!PG8KBeY30p2mtZk?Kq*6^yPh}LT7b6SbPc~I7pbzcg13sptNt^WO8)LwN}pYI=nZ@%qxsd_W9c!bjXY;XX7;ubW-0FO9A;T6a~*S00$DBbSt7(B7W%qbSL#VdYUZ4&?b;nu-aGn;;fb8_^By9VR10&wUM$5Icx+(<9M36bIr~OidX2)d#-UF(%U|)mf12Iy+Cw8X_wk1s0wrDgPE?9!hAUsrrIw4E+!BykVaQ*<M1C6#s?$KtLda0@XfAKnB%T-D_G&TZsH<TpD_TCwuMk3O}fd0@z0g)JQt)q^ilpaz^h3A?y>%&>eoBbQz^&#t~k?1`r3zc;r*zziTQ_ibl3TrpT(~f=mDK9^L3_Irz_a;-G8fIrN|}lStx=G0m~eLT{LdI-@zijN?AZK3JV%ov7of;5xO&RDytLQTarMt&#h2ZYXAl%vO_CDf0n<f=$%b`_llvd*1_R=1MgImo_ls5Oj6Z#yltc6p4zPfoP~F~umLr)5lf?oy>g=L?2e32n)*g66y09v%IJC$e-Cm!+0b_tt*vU`_(3aBu<Ek4MMD>KC`zLcm@7p(D@ECdd4pO?GISq~e6HJSX|2sc=z90DMDTH5-IUn8)sT0I=017xWy&HXMmq7w{K{QO0Y)quq3Wn3*@kDE<fTG42DC|gV1|=>i}k0?Y!2O7YNv4(JE9M$yB^U3>rb!u-I*fkNgtWQCu97SOM9aIv{1u?1Vg;?x4VG)kj<i^g!X|Jx0`H}Iu+m13kw2vjAPMA<R6g7EO5M*FXF0*jX&yi_q)yJrBGdqVh4*ac}P$viJ(cd7JBaQJtXSTuao}L-WxnNwQ(Pnk;f#w0tV77YEOvE>&<2%*V!XC_)WiRguDL8M>o<0@dT{uv9f>u?t|7aIEvx;So0Hx5HB<ye0!OBo$<PfN$VCkXR_fR2~@o?Fj^td`3#z58wOT>C0?c#)Y<F%eMHQ#AtlT_VyPRn-*vWri317V-)J>)`_%YM0`Lw}`PE`p>I8N-z{^_+7U9%RCXgH01HGb3TJ{W)`b$$~$KN6>gKn23lY8~$*wheu36Z^C6|UKXx6Ue8`_G(l*bs`Ro7AAYaz24k!UcDJvMxJmETg0Mu%+r%2Z_lq%2WIQXJOGKvmgbwl>6xNlmEBXj=wL))=mkX2XbX!$Dl{d1VkA^lp@w}xVaKT2w9$W%5Y7T5S7XhiRSvNo6TkDlrRC05)?(8_W`WwINPJLDCLbx4Vku*{^4T_>a|gyG{sz&U>hWq#xu#`YklAuF<A0dY3tyDj>Z(=1F>mc8#Ex49rU$O>q&y#0-xJ2;(0QRcc=qZmIp^t7RMdrRR}iaZuDzsRCGg5ov7be-{^rPcuub*^K!}p@nbW(ujfA%^X1VDJw0wznFjZp#i8vdeZSypuyCTAPoX$!&d%)xxdW0Ak!h_ZE<uEF5lJzeK57}mbQszAfUqW)ZkkA7YN}G{F?4cBg&csXVPj7pKQIG$?a7TG0T@tnt_?MT4*kDORRG}TA!codghb~`C2>Wj`5@B60kMW%(o(}khYb`f&TMt#J-s(#8d?(&Byl7Zj>h3gA90Zn+hAiMe@-A4PWidjs7uYA72dn6hKz@_?1+kNMTt^pKI7Z{-@Jp7wh8*p)5`2b9D%n}a_-y91m;go8Qje?nT{ax61yj=7k07T3+BaMmRDX7z5o<-y|`V>`B)nTafilj_A+a!$SJ+9jF!ey5Za@J6M+hc7(n?fMfMZo-$ScdJ+LEJre=WrEvKA6D^OdA%pH2^E<uhr6X+1Ir;cf=T|Qk7(BhHBK`*ORHwAjrdg&UFPN4qhT3Tx8a$>HxDK*=G{G<_qlJiA)H{q|H(@@k23I%KT9&|UNgEvN;TB_TjA5Mo#0*`x!L3}VhRrd)Sg{MY}r!&9(w6d_Xker{%^hcz7f&!HNkjGRjR{>aNVH*Zs*obMIU1yp{h`qXzBMoqpG}9&?st(vZObJPghstR*lB$VZqQJUXhCPM{#H`&Te%rXW`(GSPt^>;EYRoU@!j!vAW8BHa!8}QyGZlq!+oV<L77OeM%=4JSPJ+L(wkr@Y-qVziE!*GR3|Mg_nwiH0?L|{y(b8v|>_ZGp8OPzPR&!EQkp<$3qDD<nPQUe)Fml3(nP8usWt8qz;AWo>8t4_|<B;%}D<&LU5=YD?e=?a$*V+v-85pk&6AvRyqThS}cipq<Tuuq`nHA4S7%V-reX|5kS*dJ+fv~!QZ$e0G!8*EORSThUoIu3O0ASv7PCw{Qu{Y05QX{bk)!-ptjJ()-FY}T%KSa}m;*yHm=s+Q0riSF9b1f*wIn?#`;8FXl=hhhKN$TX%c<TsBZ2Z<5WXSSNGrkE>6Lt59iqrI`cHhnfkt6kehsm3G+Fcd%`cif>Tkl1s3B~ik`O&P2KH;Byc*=aa-2&y<;e^a5vx0b0z$<j8^WYL+=8+WUztg$xbe(O&0+W9BQSws7GPX@-6qkt~&>&YBZ9I0X?8Yr1i;-KL=z=kG`>F&65Cs7+-#cmj#AY<qHEASy8(BXNL3`^?!5;uROdAuSjq$&(7F7_T0s)@hm+a#Cg{o$F*MMBdW}=F`M04AQ1l>xZVi^{5fP1~<=Bjr|U)@=Xtfz^HHXbbO*Cd1j;bdjQk{<$;tLn|6qSVv}Z3aLB&^Pf_@f1tq*W#L@Tu3k?P+A3}!EBz2%OorOS@H@v?7+g)0WyrjUh1GhP*Z?NA6uUu7J>XyGqs;izl7yDk3{odmDB-VZOe~9=D~5-ye0IWhLxtUf+6H`m?+(E$Wb~GNY{uelApjKvH{^~gn`(_8YV|pD6qAM*ADg^;e0`g_^C6wY1A!v-6K`I{f+DMp6Dz-HvcKwGD=V$vGJ(<S86DrjtK7Q@VdcI^vW#Vb8FZj;7q`Rn$R>f1q6YGj`QS$z9nu#*5Z=Z<|mw>7&7mpwf}zR1;utZfMfgED0y}KP*d3*U-MA+J@~SpHdvCf!IOK~*sQEyxPG(%G(a4s2DSr?8cgsfmWlo!#XHUTnKDC&9W~ax-TUYFunyyjMw!m@E(=!qXnnnTnobfKMJ?;VcV6c{3ROk#_TBe}HVATR!Q{jr8jLLK$Y|2{MNPs?;{z0#sg`jyCIt9R(F)rZ)$~k3i_XAC*dyJ?(=>!P`s{PF3vV1|#t8FXMU`PtRA`_BWP?P1KZx$mI4@+3u&xv2i&fvxFzZjrBeh3pPHKHX&!{nFrL>|P74=?Hvo1?Rw{o_w40)Q1a^ajJaKaBsX=GWg0z~!CsN0-2*my5N`u@o8%6`cCT+eWH19|fMqaw~NPbn`>(26@vJtxMZ?s0LugrJZE1xW1|`oTO7M&ObH3&xS!_<xM)tkFLr_Cy2y$$@GxEnAFcM{CgTB#=#xepc*Z6p6Y`Ad{c?HvY}}<^nAAub3;L$ClQlbb`wv-+N8^;)TP=JymY!B7h9G`_-ihpR>LA;9IX|w`@|)kp@~ymr?)|)o@XLV7(D*sU6e5`~|Iehq((j7u~za_~u@X`~P4me!CPRgU3)YasrAE!4ul(3ZBgsba+=;E%`a+0MnReQ5S>~MP>psCeP&YT)4by+n-jpiwnJ!mwagjoS#hA@KOL+vRCL)wx<cwhsO9oppPXcg$7@$8<hCO<x?szB?KVoMsMbsS_!$>pophsq-t8OHhA3yl+vG6kIosnsrfS)o~uf8Cc&{5Yt*&0&Pr(bhKW|8)o625z{NeA19juV3qf3~L73fjLD<_^|G^ML?A`T88@bEMvF!1D$KHz5YQ0-D+^WL$bE@*#-tKU4^AxJiAKV{G&kv^U-rQ=T;(C(I1a}OG+t}^imy&DgN?Jg^{KO*C<+gVxBpL#`#qc0JFpDT1z`zQJ6oliTlaWG*_HXzX|Ao|n|A-t~%?&vHZ8xgZR`=dp%xDUkQc5YMNS3zjy1Y*?umFJ)3Igo``vJI2!hRshK}Y(MgvWb1?FCa)qx=X;eLPi4C|7%*PrO~1Wzy$Dl1C2trM0%rx`TrcHX)Y?f}6dEehKB}M+8ok1I(HGXJMwFN7r7X&K?^kJn}Vo=+UlI;y96m3CToHR7@ye&dJds>D8gwQj8<x;h}>=M8*ck;^62wiBsWFK!E{soDXQC9wjUtiIpuEB`|`)Z6qEO76)4#4o8DZ1Hn`p$%<e)nh{1dAsQM=B?JNx5x<RR<XCi=v=gm~#l@R<ttNJGPP&YMAhRMARwc_>%K?$#VpUhls>xbvn7q4;LBGw+D=O?o)aBNmyL3}E|4)5AxJAiw>=ykqP5XXMFu-=UU^;J)C47jhrN70v515_bfsPCuD!7>Yg%+~d5r^Dn7+Wf}sy@l?N|x*^JCrEre@e6xb;z{q24(9idTdlUfKjIA#EzC>?;-Tv&y<`oXyV>m%`k7akX&tKl;A3<0-|^|iDLKrksqq-K|-@GVo=2@)RNlY$1~Q!>@9sQ72?EW!v@738R>@}8Hf{;*kdA-bf7{!7TLta=0F*HDGT<10}|Xw8LuhE;F;@7I<XlxcFJPuG{9;}GIB3J$tyZLb=HaUXsoj9(TE(`oy-#)u&|W(+Ogadz`~+~I0XhH(ljEBgCWxZ-zMm_vL045dtinmyd9%nYJ%(v?sR0HD(>U?`ecMEwNw3iuQZQ>+c6R{IrEsxU#0Sg+DdVOY_G^_Axy58J`;1IAl~bxFr}|?QuMKe^xF*!9vr?AB9oY=1Yx$c-T2$t`s{j^DE)M2>huxR69hefZtg#<55%T)<#mysz5IF@#KE)HS`W-hmohp9W)#PTk)gOr^^F9CuFL=&42IM66y*RGo%NZS0_7bi{?rn~Q>D3?mB%0F5JgTFIfaslQq-V^&%0K=B>e)DP~?%-=C=%$ZCkqk;qmYjMf-=!tGGNEe57pI$%wZQOIB62=IcZLt1jJ~sq{n*IV=;O&EQ>3)MyPb&h%<#WTkwQ?RFn+UI=xYUQ?F3d5!nc$?9d@Wd8Z&N>FB_t<4f)uwC;bb*|6n{d;|5jrTdXvA|`hj?dFJG!hUHVpFv9Ne0TgaUiKMd7tYmOj*PR+*{7aMzPWKy;r9~itL7@HCATU3?mk?#gcjQ{ft;{Dzc}avW5BJY&5Q1U3iTmpxQas^ne$J7F4h}nysQUK@C#o<qgi`>Qd{&jZOMtP6~qYe<z(yVYchhbE2y%M!1U`I%p6%z$Kyhl1YY<P!|a*At{zc3Si+lP<JGbLc#(R8IwMEBxu5)DOu)(&JFTh38!y~($cey8vobaof93qn>{btHqHAwRY4Zh=j&yd&8;Sk8tM1l$Jg4SCNj|2;Fl5xlQD_HCWJyhr76=pvRvG4I+teCyO`|lrxS_ca#zXxq0h{0_pKOHy=pe!H<YjdHc4T-R42XnsO*sW)Th^D5Yd<7Z0L2R_g|!*tJiL+ZM>(?*wz)7P8<yiRA6HPVTyf^VkDP-Hk)gCw6eN#>Ch$}&&~4Lkne7WcIN%<Kc#vSA?x28R_ApC^(#-pC?g_4)r{)qJCZ2bK%142+Nh@z%Fp(6%}nmwk>|@_Z7ELBuN~qo_7Z>eMw2xtz7&9wP#0XvU`S#J<6^tE9f{QuEp{199n942-)ql~j)k2s-iLv}(-72=v!5o$=#5o%(!}KDWquIaUEJ5qheClGdYzuJIwdD4V(F3Er>RZ)x(fNz+0B%q(lVz$-yqh|Kjop<Zbyl8X?v#wL~(u`Y9G3kQIZD?7%*T^95^6Lg>n%g!bOB8u>mq*o-Vd=R7@C#vCv#ZkgSUc9S~MmzzP<qu~-~si3qVM1|$FojLCv=xe&qD;#ky!<$}dg9~BVL06kbhkL;Z7$Z}iJsgNir9t<{3CX)ju-lwr!W8OZkjgAHcW+S%Mx)}=%G6IM+&RB3nCJ)gh0%wy@F`Jy45A&Rp@wK-j6I>9%1r#^~e0XqZsEf0}<FVnPDvqN(APSgJ7e_)e!8s3)32WoQgSyJcB||z89s|&MU@<WPF{Vz%0SY`I0HcCJN??FIUAfQn&@*bcNRlYgKJE8OmP*-daAo#Bl7CAG*8^b?w)czeX=Y~Qdh2T4SWEpll%9($S-ta9Ikg*4pIu#vecNDDxLGyICw&q5C@|vYW=?W>ujIeoT`6LXnUP`4R%;t~iWr+Hb1zed4Mw~)Lw_^HGGK?b9xj531RKnH+TCaXU;zz^nJ-~>!EqpD&CSwVX2$w`gMod`hsncQjk312a|x$bEtO%q6!hJ>c+5?jZ@ZEB>s#%QpOg7-F8oRx^)<T|5Xj_eW}Ah4>ntH0GDt+r;v9*E(LxIe)=iltkC-J%(&^D;n0YIsJ$-5^8FYE{S&N?HqBa)<*x7WE5qX`dGkf_Ab^hdRnbcKE!iSf7S~HLR6ti*8?iiuqG#OP?l-^?a5ObC#iA^^9^O2eaMH=-Ksbn>dd~m}qnrs+^hGB+XFxfN>lZX%)1_5H?hzl3v;KgDW3n4hDn30inP^o1hAd&k8+9#@LDt(xZ6FqEg{`PiXbGF6B#>X{%`~A0_88`Z3gX%)V5Yif9mR?$7PP_eBe4C7efjGj1P{3d#5k#H{igcS<LnEclb8nUnu`)52YpnEDtaL^MIua9M02B_7O~m1VJRVXdsna}9@2io>H8(i?fTGSs&+(}Lba04b$<ujm(5XQ3dJ)+kjyC5)Y&)f76aMVfF?v7qp$Y)-64%*COGXQGOWF5bS?+_t>NAj`)k*!yk3$uvNZZjZ5xz>m;+_de^^)i}uTY3Auz$hQQdj^ipx_F*fBePlBXB_DKh92ra1yk;ltL(t-Zsx@Kmh~3H*Alw#@lI1J1Yy9wIHI$G@h`?G<^863Qm%TgB&Hyq{gjpp5?HJsp?|E{xxoZ%ID8yEB%=p^v&?RjyAu`DcG<eT4SO$DB})XsSuJpANW{YfVp&kJP+&E1eA3-YrVf;Rarc9<p4n$vs?gQ8H5Y8n7T?goWQt{ZP*4D`eZ->RAdw$m{j`w^Pm4};TpNm7=taB(3rnEC6!XVnl*QcjrlFV=eFdU*PQ-NO26s=>C(4k&43g*2Sro*<XnY}&_xVENLxZfj;|Zf6Xz&fsay>B*ulFe?51r@H?JWM4!c=*_`<E7o?PG3D^rC%aGLm1zwzNti${j<id(q3ZRZu$*Zh)XC7!B(7py$L(5VR{kRqQ0yO%4o!eoF2$xNP{ISqh^kSM@AYT7=%#~@j1+TN^!MAp^PCpA0`{{SL05Be5QWb}bZh@m5WnDHfMD;HxCkD>b*eZw(c`PIs;@e-ziMpMIz*wKbYIcA{>{;T%TB}Ou9cW($mtb5<3upZn;4yfzHI}xRLYArPpY7eXMCvMF4|J<maH7+MyaMucVCHn`qrhg*#mYz{^EGX~g%b1yg2aO}d_Jw!wZbHDhn3vDIXJT5q-uY5(sv#C=u@j!WC2Vn{`(06e^18%@^w)nu$+`$6>$|0+|GFf79H+aa(T8UM0vGu|B*c?qkTqaZFGzIKJ(5IlGOleyIm1F1>PX%qgL|yMk65|kLx!c%814;e^pjA%wr~Z@gH2)QP^S)r|4W1Gc8|vJ=Czp-fZC@Tod6_kxv2f&X5T&Oob(~vJS=uA@h`**VD0CtyxA7@7+#d0IVg0%1A)c%QD`!82>qj~PrAv$B|{{J!f(rr*q*SBj`htqcANnLq91}2(OXXzbOl_e|G9@ZmK-Epck%X1E4p)U#8qzMX3?osfOq<?{YIPnfhIpAfzh<y^n1B|-+cg3C{v3n=7c-#G!}EV5st;x3t4QtkT8J7EdpE+88ZvBCqK8gv~gLo573}-h9)PAb+lr<rAs=>Vnp-J=W%@gYqEG%l7~YopdFLNXJvq9zp}U@ZTJa~(79P3&G&Xc`<oGda%fvTSS6;jtL1YE_kx@L7S5)+5F{belTrUZE|&ELPf`bglq2%&%FFL^LU57lG&%q0Ob)tu-HR|j$8y&i{iK_&yr0B;0Z6a_)8k-dy7f3XjcPuRkn16YX+I<SOsO<1?s@HVVS{?(I-oz>Ib_L5>yM8HTQy|II<UjZ%k=azK=n>U{0?3`2Af{yVo@p<a>vBIR0@KLUu;~-nf5q+QhuPpVgpDbQP}BNnsDhw*k2~886rbjrW=UB<kG0OFnX|?$dESSmd!AyNAS40kQTj(IouI^DN5D|H2#aaF`9#|M`5LHn6=H=Dnrf2AkfIWeXtll{FW<KRvf}7*IL=g36wHD9dne`=OZZa?4o#QiHP4Gz$5I8I0~x`{C2gB-M%Rn{gCHMdFWxp8Ib@FsRm+L6O~ttS!kN`-%)*n<V?c#))Rf2)?@xlV8qe_@?>TfQo>`Kh9I6GujPZIvZ3;h8-t@&>=1u*rjY+=R%p^GB}MIuPNNA6%dJ@bY@Pcb$ieOBqmYO$$8ZibNS3`%Asm1MM>XDHI0K@We|I<3W()${U~;jHLnG&*$aTlt+7$NJKXU_QDv1H8Ftfyd2%l`n!LH^iw*|Ld{!eE*!|e1bxpbBP=R~zOk>OBKDlmH%PuZc2>zb5#s_|A_J36Ve2y$%5U@mjNlmt~c5^?}2EC<p6g_YKGKw7U!9U0y9pr(~_TASg9vvt_aeX;G6LC;+R6qEEA`=%`~RhK1()g1=R7uagSWzOb6{z-A4ENomCWuZq(g{+`^Zp2aZhDaU?Gc<EjFELj3L@Y}VREr}Wni&a>WeNNXHvcTB0$w)?M{qKwwyQji?iS*qq#3R1w{JBRD>8FWbBZC>;%F0I!*meb3iAy8PYpK1au5x`{g@?Lb=p}*G}40Ab>@o3r^NNxLf9~PJWN~izM_vxU~2yP2MEU!i28pJVA&sc8BPbHO(0kVlbToV^+YvAvztd(H!L>Q%}Ph*PL0Z$sO}SGxJB-hCa#tDoB#&mq;JQA(tvm8%=ROw0_V{ojEHjracy}euc~m36d_GXK2&QvDu}IQWNwuvptc3gcJHrIMql7wbQ#{`IL~Em!vibw@;Z^Kl~xcsAS*Neigkd5jq(8(kdtPEmywGVgO4LrKrne!XkwN<Piy5hEmRQoXr*1Tem<&@Dpk(6fFLr$C*@VhtqQc0*Eoc@`@430N1vguaT0^J5I?f(0Zyjgq!T_NwoKv13RywT6<av7kaxm38Hv3gKYViR2`+S2)<T1zrcJhe!)p;%(AIDa(^`Ck=Pjdw+}vMjLn_-41|)UKrXJ2{<jM#5G6FE)C?y*;ZyW=BD}n2%$TZCG<Qo-4D<n2nsSg#ca#+0r`k^u@+mY=eD0-E6y7x`w1rA0;45SzM9{mee4>Bo6U;?`-I#2rn)wUDP0KAL{{{mLG?DxOLiIW%*uB5%9?vJ!Wc%~P;jt_;!W0aN;h|gb`U+0baY@9YLkK5O_)Cz+ReG4}-?U^m&DU=7FpD}R=mlr?jPw4e_D_Aw9Sj;PVF92A3|9&>3sl)i&;lMo}sMZiG-}(=zFYFH_MsTU*d6@V40^?nJMumLDhwY_8fGdBn=TdEG2v)Z9mkaxx@kUCWktZ1;65`H%R1l<z{x3G@x?l8Xj}ULDXqe$uWk{^`<HcJO5+T+(OtUGME^?UADD;jUWLZmKaLsm)CN~+?@Yx8Y)F704z`22douP=wQy`*$2tM`jGYJmqua%mz`(Za|Fu-?5dTWJX;{YL|2k=;{f-~(7+-RH0zlm1Rws_AH6XRAzIM4~wj=5OTBql<Mb<hABY}@+LN<y*e)B=S_Kb;5D_pm|ca9Mb#z-P>|q-ei2DS163axs~t8C2XZ8c+^qjY%0&v<|aCVBaz)p;^XQW|N>|ni+AxY~U)04(<XMJ~*VY2bDQ(H}LAH&(aR}5VJsKQnJ1sg#09I5MjZao{7YJKr1(S%s5_0_}jbv%ze7d=patfeIir;%R7neaQDi0SYt)BJE)PU9B?+?J6x^Ppd}se>b|(j<PK6mGj#D{@=DCSVROH$4>%f{9k+UfM{tXX^GN8tobwKg;49KJ&5u4HaP_iF><%O<k3$~(aJ=q<zJY%(7K`!+n85wW8zx@UCv1rk@F=lsYl=JGFC#t-1t=m5eY0A}%SqG0Qc!WvjR2Uy?zc)z2+Z;mk2{xFYATmKt{3V;<Deq?ciV@a^Uwbe`=?_2G0yt){S^q%k`y2=-Cll_&#4`<>)Xq{r1%Dn_n^z$TO)r#C0^a-6_G3a;*#c~S~lN=^wM#EN+g#L$hSfXw$`Pbws&VQO8H6?Z<F&TI6`1TxGPA}u3^{!<HV>N6;_O+_R-tkAj2f~ILR&b4d2;pUUh({AQZZ50m|0=vI_VPtKi}_D*NDee2HM;+>3nk$pK`x^E!9*mqy7fxNraUp!Y?bdNI+!lRJVBGRIfp@eH=Oafcz-RQqvl*Gt@x@o?qMt2rocfTvV>W%T_jO(&ZJL>9IMM%qb<`mq=zKt6eJm&R*pu{*Eoh4B2mr~{pn+_V1l^1Gso{L&sqx?9Qk0Fx<HK%gqD@pT_bfGFNMYc!Ajc|?B{&^hgFr%|z)+IR*B0_OaCq-yF{Wd#hNqM1KM!b({`C}xja<jCxT6gWd{Px6XnB6WTaW*@)`U;*X|hkYBo`pS@R@&D!=qL&60#^cgg<3rA6LgDwxgQDNq!?PNZ`Q7H4zA<UqU@b8IUKJEWadc4--y@{S&{eL*i_<UV5~lG$VTgy{k!1r7K3QO<QsZO}+N8J>pmuC>@(i@!W6`XNSLMCIpadHTwN@#c=~JuOyUG8{p3?I4R1NK7#BLc-^Uk%gzW5w#PGEUHC!@iQ_YN8pab2k2LVrW9?rXy0b>}55idqRHCJdM0qh|~ES|jn>-hR6a?4o!gVBz$u=>zC4TX6bTV=FHD;gk*-7ah4R>s1joxf!RcOHC<E?3Hl#C{)2$u!cI$%?;|_dV@vZ(^!V{y)mK4Lm~A3-4SLNNs%~Wm*}^vScJlNR$o#gu8Dk6Ls<eP87UF(Tc;m60<H}6MJw$N$CU=d-!-?m5iKFq>@4*F(hQ?^4sH5&gWi5)F1VjlS|V6?pV0AFaIU>N0R(pNS&9E+d8vdfYD<Z(hD<kC>zs>c>R6m>jJk*|FZGGxMBDVT_z_@L_JPacsMZkKtXXZaEkH64H_at<dGwyb8J$U@Cfsa|{MgYKyq^Vo{R*npDPi0Ia6b>xs2T1k-+(=!l?ahA&uNH7iOfUCd}!4>6wPx=N$zMPm%_7vt2`hR$MP4PcYxGJ4LuGa7~QBUjpmCVmN^6%!+$CiKV=u?qGFWBEtWwyO9fli=SW%U=?kKng=7zQm>b9^fug21q_{=Hjq;KUtB-f9Jck{7%wv<{FQjc^5qPjs&Na=kh~s4M@U<0YuT}r9%)!dFYdfChQgVFhdOJwVBo<~_>*XIz{{9qBY@chjjU5;-Fx8Yx+N=P!s^ubDK^ks+32#SQduiuSL%_)>^EN+k!#uw|S?A(a3~LF=oMvs1NGh%%9QKgsoDaWwWUyk5$6hE_+i(CcBHT}^sVF%EvDMJbZ>(G&iMWs6?}@XGT5bOr>|M0nTMmthJ)zd{RDHE|hF$zicD}+bG9iF>bK~xmp;QMAXCWhb<Ya)aBi@#Bu7+@^(1Z4>e^|WhFcTyRxdI$lm%tr#C`T~Y>BUF7b__PlAB1W)bpn%k#U+cO46`?3e=I9C4<I`e+wT%s-WXE^DdBEFtQaM!X5?Gs+jE*_Nv=Kh%FFa42tO!xDnQsGbq23ctkl5Ue{5$yNW?N5h?$7zc3o$Wml94V>e!^6?K0P1SWd|+@A2GdB~DS;bi~8maz%ro=8$290d_naZ#!Lu=CrM^B9%l|L`N$@ZECl@Wt3!!c?<(C!emTaD&lbBJ439t8Q;!)J^SnTUzt7l^b+0nD&X<s1vp<`khIBToQ>WdI?X3X9>-!|fB+E<LXJ--jpp_Z=9}z<2u(c?F_|L=)8o<7hLT_9<v49Sn}_J0&V(*+HO#CU1i+;Dew&mE+T;FcRlVJwvDy}{juymfia2M!gl2Y0{`+TKe}~GVee<kMk=}2O-06hV-lXJ0=NyRrkc8Y$TvNVHm2Y(r0|faeK}h>=A;k|MpD<R2hT>`fcGWbK0mQZpz6o~Eez&|lUo9BifL^_I(sw-l$&m6)FR>&grvhqcF0H#Yjrl@?hvziW*PambjJ{yH6&L0;x8Uw|5=a~t`YdG|(Y!9k459;~8|80aT1DV_4++Hm*E&FTNDI_9q{$poC&xA&lAtG8T#ckg&)_uH4j+d|M&b$QQ0XJw7??pqt2e1@Q53tVy|7x^Vy)2S-v^T9NgTOMf(coQV<i=OaU-cvHe!d^9gzgXk1NPP)PiWQm-k4!HDrgD^W{BLB-nz;;FvFpD#LpzZVauckHpj4q71|`Gf>S`BR)fTsvV{iJzIf*nwc-ckz`ougmP@(JCX(lj8=4bBvJ-oLzX}@mD0wg8Ds7jEy=!hP^{%l;%{7X8p1TyTDD8ZpWt&VYRw(MQNEDN#grN`pNP$s0uMp-L*)%~u_2vS8PVc+{Pa3+8JPSks_U==O_h{9`sa)jQ;3u?XhcQmTs<HXLjeH9J||DCAmwQxFHxctyK6|Y?kI=}-B$W7G=%B@$;5vXZ(isWg6CvOCSTW*NI2Mgd7Cy6oEd?KGBHyVDdIJyH2wzqO;j)_Y`frMZN|HCyf4Mo{ddT|U6r%}o5+JIC&%$lX(lb_0!pe$%WL!SV9R!4Fg-jpaa~rAaj~~XN``eRoV?2g{zLsC9FMVo23iQrRT?x1xuVfZ14gBJA+Tmv9iRly+9as$8y2tb$05!gg9@7(&||ZGAS}9t1O*c3#1^@>Xw7nvv9&wlskn;_dkG{U9!<%Bu<pev6?}ZN8xRUWJOPxu^`9;-2P9xsp(+BzUfIV9sooYlc#__rOykLa0~sA8R6TGpy(MuKStor%w?2DoujR2z^x>mHHR1ge;?V2up%PA_S9~^Rda1P7YZ_SWTrXjbhL}nv_cbcvpSChwRwd$J{6E9dY`w@rXrt==+YO0fl(D8>vl89xpyg0=uSH9DP5FTj51X`u8I@5)2tJz)os>gk(${ZUOi*bEBwnS@unjCSR0%FIVds|zlj};Ci47x1m@*`E1yJ5AapO=6vz*s%FRl-8Ep6FLoFy^mBF^K88*-;xnJVa>gT$XhUGF{DXh4qxD9#>AD<T;53`Gtow?X$yCnLJX(jN;;8za?%;IgMI=<@@Pvk5rhs^fjHWDh>0v(H{ht=%uiVuc_ZP=<9WZD%2#t2*%zAC{t+WGj4(5t$DuOLCs3$Pqlr<AO(ALW6KQfVF<d?lS9S!Aki!52}PA{P*73KAj3uDfGu}n%Rt;C#W+&`yjx*qI@3~F2-4Z<Z~%lfn3~A<?y`^dVwN+3%TUyga&R_{kvGlm{UZCwv5UNzOFWN8(hZtjB7?W>|?Br$&Qw}J*E;pq4xpyK~g&(*!>SlYytwS=EV_tD-G~9q2|ug(EyJa9$+SqH{wrgPS<Rf-63eF@gA}k2$avF99TB5pfCj-ZVxuPxo|y_-BgEg5_j?kP!)MofFMTG$*)l;jL0+LF=<!>Mp6(Kbf)@+44y6M6Pwi;r6T2t$|K#l%UJC~+r9`2>2KOu1;I+YtFR6==V$(Ccc@#mG+{!!J+;^94Z^*XVX3SllvmF@)~_Bter4xw0yuTI4I<53WK%;?Mq4$FoqLsR>HvUt{6UIth53*_W!_u)C?&EaukJS{f~~f53Rs#x{U3JL>}H&wxuyT68HtB6Z1#DN4KWrZ3}@A<(66x_pq?}0rGHz3Dh~(ll$Q1}va+0fb3?o;lTLqk{ffBR&~nIOaj^@f36;MH1ra@H>qK}|5lR=X(`md)YRtTPR^v96gZhq`BSgJ`Mn#?5065*p6PUt=wYiD{n{>#5`Mm=b+PI7SW)|pwRp{LcBj{6`_X1KV(9JpomL-P!II*IkH=uXyQ~9*ik{2xWnv_0H9*=V-aRd?f$V3hq%AJ@97ZqkA7y<=*M2TV-|3TME&cs2LIjcIbLC=s&d<9?=cBe8fA?3PM6I@xBTV&xv*b9YdXQ;qf$VsH_0zWs%v*TWT#6(Z}NS5B*7#xA`665Mi_@y7Q@pJ7lT0@<%%B7wGOqDrd-4iBL9bQnTkZ=Eoj|aHGF5Sk^cS%(lj`kBvB7Ri?1da25jAVyhNf1}~G?4|?Rkyjkmm;ppAiUPMs<Y;+MW^B)1l-6;Zwi-y2NePJm1Y1M`BQZ|Ln+{PhpDJu!W_KpJ!%Fvj}7a>OI3B-kW3;h#wv>5oUjZ)Hq~-l9yLkCPi3Y#Lu54pm+BEoC~L_u#eh+R_zg&c_7OW#BDd`vM~Xih_SXpHhSgvNLl$jB8a_n=K#~eH;pvkdMr>tVD38R|A+<Ohi?}t#v;tQua!oKY;7dY)st3F$TCjR#4+gz<Br;COV>x*c3v6{+?nUFYQ|hZIl=j~06Z6~{RpriP_qS^j@d@!$ka#AOAwA}|Gf@^1Qyl3~A>h>N?ZF6Ijow^#a?I>_a!iGMxN_6g10pT$kGW@n6uY@*>W~8`@|SSOlWKEr`5(Gf!y!>G1`^Vo^Km(Lu;nUM)}=KHiE{uRf0Qa+Y|#W;wkq_;wv1?>NyiP_%qHFAMA~CEP7z<XL>Xwz+W;kn^LG%prh+draAd6_4T6d*Q5y2ryO5!PcSH+*h%!l?TS2ozkE8(F+%=3Z4AESji~2;Fo=*wdoPUO%!}9I4g7r)vr;ozX>cNhX#{8+Dp}#H!yuUTTB2hEwR?>j`3dz8ybE+ZI5j33ts-B6>#*Bqut6nm;d=GKjzo}jnSF+IpKM(9f0>oLFTfSzUdb)uiBtUen{YA43JY3IFitE+VikFCB#9&D3lFIBV%jW`vhH~WCwRVUVg&x{38Y&^;?>N@Cq3$9g;}{Qc<AMSVZM=Pc6*5A%Nsl`U-^wbp%Q=jq3z*#-fztlf7=c1CfX?Wwj{;-vlae^*_R@(DQN?XSbdAtDfN{3A5q6j8lq(E9l~AH(I%v5Er&=E19EBLDDLso4vi1i2?Hsslwi1)NFwvWxTim-5_J#8Zid}*=(=zksXI~6@qa>4|>l8UysfYxDmGGK4z!8ZR30k;0gIUIKkZy<){uAOoQ2^-(L;+=4-Vz;jm7b17L#l+H!xP(4h?`8MdZ$V6vX|HsTw0Mf!F#E;inKPH1%MNmh?iTF&UDBo-X2BEStFY!X7~DFB=A!1xNkCUnj@%pE0sIJzBQDJFrCOZh0Y9^tQ720C+pf2HK+!ALaU4B><fnP{$Xf_+)z%HXBH|t;x%R@&q{-<17;-lAbt!T_MmXp>I!?XrNJI-)dP)veMhFHqDhm$B&kWg@)<k!NhVIJEipXAd$?~XJ5afNF#*uE(1#Wia5*NF8DlqBEtV$1&%<AjwQZkg2nM9bFMEZ1(4PRVBNw@cixQ$yY@r&FfJzJq5hw0vwO><Ar909LQ41IF0d_GRA~MkGsjd5Qn_JPzHw6711u~;JLS|S>L}4iOHTwENMF`r8netKCN3K!oH79a6!0!{#WGhux=cf3#-)lr?!-DJQogz>*R{j5GJdXIMD-T8HF{g>cJK9;h5uk#rFvTovNl6Ph@2DH{iUQ+e-yh{jL0Kkc0Bb#15`V*Hp^is~AB)I~cIlLXT(H}G-uSVN>=QfwA-M6T+|LM@-8(~84WvbEoYqjLbtdniL-Cz)W}GiPLP)=ymJHDeRmv)_E!g>iwohyz7nb)wE90HePZG1L;CfT_bkB|f#j3!*GELXC^{NfW9;!|cD2zk?YvVfUvG6BO&nzj`D+Dc?m9}=F1~^p;O!V508k+n{$>C(J02C#}s9xmR*aDesh<sH!hlaLPqxBRa8EpoLo&=N?Md`JzJUny*mgWAcv&wfA!xN1&3%wIF3XknNQ0q_lk9XM(1bVp`x&1t))^&{C(v>`xp{2-n>!6h}er3gEm*LwPmyejT!pYu4Rw-B}l49CZUK%yxt8|}2ovB$Yt99ZdR_>);DJSsCVwOcYDBmyV0S=8>z0L|z?mIY4s;IQ@@GxRhDF3Y1iO!wvEkA?mL0?F<%r5#2t_tgYPEDNvj~>n~Tj!}*r8Ku*TiuMa7ywtTHO!p^f)agyi#6vsiDe@?u-*+W4Qf&~1={D<yb++CsRrF>IjMF}qQlx9FI9R}gS3~t`+S{RSh@M$Z)(Xs6-z5zGFE`ml#(l|Wx*_}*vj72_**BN#P)R=9dDa%N9seP!y%i!@XTGzPFDxyG--%%l{C;1U<;g{EI_4lOe?2?>Bc}7(oekGNWfk(y8!80(+n~V2@HA1uV!yh_(3#>IG6|j4aACKppq{Qq5Z*@;!JR;DM-_*y&G6>TG$-gNe~+tNSi~ag4H#aUxGmBgzLi3Z0bcIfqwz?@0}@IsE!NP%uvK~Jv_*(^AhA_$k3r`+^l$ujR~V<(m!T-RLgjVjIz3N;x3h_v<Mp9!CE~)_$o<d14jtmaA-RVe2=-Hdlyt=iSZ?f28`TfK&yr1z(>e8tge3HYk%vTu@UD**z56f{rd`|bScTvB9QOjMw;tt%>(l`q*YxhK`KK;h_p&G)gPMF;AeBDdFbGfJ<vYm_6axEFfE?%@7`uRL%pwLfF5EqmY#!Oo&#e@Y|+=U`!x}RK2Y#K2-~g0zpw^TIViQ7=)fR$Tw36&PR>}DdT@^BwP#=+6+(b7Tm!6WcW<FjD&$RNf00D^(EYteQEM|#>z`3kLwA)oX#NqFa<QBWKN5tg>5OSCP8kfj5SD-_)%NR!l?)i=(8QL4`XG><8@Jt`Nb4SPjCUVuu$y^23jDZ-X}6MyQmi6-k|yXtXUPFyrZ677*gOuK)gpm^Kp>WQ<|8_-6eyShgwNmQE!%)L9%9`pDSke<9|g{oNWgrnpg$54PM=e8s0@)w*2oA6pNxaps4~WQ|7xu?-tM!XY0YmL8Ca!F7}-1W#i-rcYNLQ<ZjUK5?#c3l<HF*Lkw@(B8M)g<yBDIq@v|f%4xUR%nLypdjKBIADrl4F&q;#}stubb?$u9gW87c`7&l{QVh&a~nNM%$798_;Z-PqAsEX}!w!3$2B~}7Ln9)g}Y+ZG;tCmJJGY(8DlOZ>RY_Ra#koJ5vJ=ND<ncf(FmzHmNBg?+q*E7)dypw`gjZ-JoeaCg@cYddzW<<SWG|$9)qOHrbzdR>-c@=9_li*lF@RX6)%}&6DQL$}h(|Xgt!494c;8B;JU$nicn9xMz0$A&8lI~9r2P<fm!J0j>GCquPf%98^AXXW#D!Jkh@DMHoB(!aW`uIfXBZKwJtGpX`AZD<Lc8m+v_4~@%JOY;_jQwO_I@rP7@=RQqN}8mGN6Fy=L3_}a#~^>zLQHvC^VsnKy~#-u>oW`9rCdK2V4$<A$nJ_M2FIXqG<V~|UAR1nO)BY(397`=WBjIuXt}4QvX}XJwe@`8pg7T4K>UzQBe{G;C<|_;{~1+e8~bNaQ=0@Ix~=d;lkeQnezrkFO@gG7NErRct7%`2LXu~N2OyPDZ8h+pxs!0?H#`gOYQPYHJQZ;xm@3`YiR6Oq5PiE{Pr2OoLyNN}$?_LzNUmK`PG)&EP{shIU0aG95NGaf@@e_r&bfmVCfo9KrWq8nML<y>L4ikR7*+`{GuY2^!$+580RZj*TsT+(YUc>6E&ZkjC)Me{V7>Z&QQ)7hFQ6hTJmRK+lUYu1*VoB?k|qGz)Gy{b4L!hJE!Q_`Ob%Mk9k<J+Jghsu{2b;-(hxE*czVyYqm=>z_brD!gOr%L0_l1E_h^@b*I9FRwi+-<%HoSAekn;>*Qz+e?d5x=Kx$UiaKQ5RS%ivMu@y<gwNH~c7d8B1rQnJT&@RrDV$!b%CL@I4Q;f)+v`y&TM>>y$>FMFe!dxXSqkN$wIQOheB;+H)DitHVVib4wl$=}oDC`uMkkffT_I$`4(HK4_w2mNz(?9^2!197PMUx#6OrNe`xDf?SKvtHr@=T_!!JHRE12ywS0VM9se&=lBW?G`*z91<1h<lEdnc{Hq*B<VJu8ZOF^A_Lx%*N!k$Sn#2Hm@5uG74k6)j5=RW)?uK;v=3i{i3VhU$!6aERwxn1_erNi7Zi(B&VN<%09K{n`^x18<r!NzJ7&6#}oveq8kC4u~Z~jjzJBX1+&Y=hE3W2fu8Z}p#aGPoGTbPgKu=P4TV8Qg1V%h<xWuWHNDWw^GR;N09lBGVZ|1wS4s@Bn95A7yy6g@-Yb2m1aJ^qdZ>D<*`W->rCAth__ngR@l85a6F60bFe??bPhXB9nh}E1W_jlm)hH-P@VwoYX$BI>Ep;2U8t}OWg+Cs+)Ld2$jTkazORS9O{9FvHc2-e(4wSe7b4+%7O&u$WgjoT<(SC>aG43$e5`$z|<5h*~FgA9guZOr~er4S4fBDSI1M*@H?)H?;3FF;Ns(V!}Bv@=$tl1lfD{_oM0e61bz<-EP%|97di;C6{3sJfi<4H@MNgD%0ggk5mdk}wni@(S+uBla2HjYO*KAai2*GHJrBLmof)yX_ZYEoE>x>0Nu0Z>P;^7X!&RJ{CYN_J6rHGv(+*vfLaOeg~X;pZSG64qfOlA>oEj_YdR#!!si>(B~r*)QEbRx4~=$jO^@o!4@$Lt7v3m<)w3s<{RhFg79+yQG2fNv^d&t?{D>h&9W*ns<zsIdRZ-M?sw(natJVn&DhR7<O1@9@F-55#|-$t@ll_C#zb~kGc|`x>DMI27x=2c0SvQilhUK)K?z<UieqdEfC(>TimCwK!RQ8@u5-Hr<$)&78NCv4T@%3kCAjfO)<=_ev$kaQdG%&1?smt@38FfqcM8Zt~mxizX?)*GJqoSmj5RR_Nq^vp3ZJ4Q%JLPuiK;>IK`BF(VFwjljc{0AJsP4tOv#L0tL?2Id~bqZgjjtMqMOc7vse&ueD~}`BZz-0o?kzM(Z3@th6S8b{4(bg3NPZgluX!{n@xCW<&wFfC9lE!8+On4FU`R2&Rc*jy!?{1Mj;CdI+V8!^Md~i$|D$DwePfoG7LR5{)j3Br*bx-@mcCvTlUOTA6ofpOM9fa%<A;p>p4z0{U4L=m%kwe-;qCTL2i#F+2F<K#{a7(_6;_l#s0Lr@`J@O4P86Vel&SLulVN^j;}fPqUG~?6r)bB@QQ3`3?M?id?~TLT@f7R5=>z_p8XQNF3KcCyF-7ORTIZ0?S+53pril1?rbsuLL94=KMlnlnLc9-~xVv+oL=3x!5LsE5e{kIO~=OUE>zM{<omBodpcO>(d|{xgDek-HfQ?ddBGH%<m<c&Sht9q=>u>+s}X?blpAx&v_<ud4w9#YUcHXW1|o8Y5%&fweX0q!7-Z;#Fhf44@8?#$9$S;Y%<px^&?D{(kn53HgwalcwS5Ku%;+wsKKHKYZc;=)OK)mr$xOir<bkgHRC-|_PaR76587F>p*clO8^T%20FefG}zBOc1!7OpDjhC#(%Dwt+b4yp+{t6U$rB~94|jF=A`~opNnB%AX4KL@Q=2k52}E7m3}>5yRF^L{mdT`gg{pE*IT(vA|GBs-+n;6B8?=hRk@0|6~L;_;6tpzlN@X_)Xp9zN@te5xmJfLSyFdFu8@oFF<PsZZgkyTUqtu&a|v`<T;H3z2Z~D(;}SM#4k#?hL%wnF1~zCS5ow%q6t00Qyi}3dKS>XTaGr)^YE*T9m?_&3!O0lwuTUe2xAokathK2{gW021<~QGv9u$iIAYhotb22z+Ka;K6rt}3o6QMeDm6g-Z1?@d=tC9N15X*1Iaje-oc}%pE1F8~KjzkdLgweh>p-6i5EE;926SXT7Sz7rq>A`r}&mw_mkWN;twI>WqaEjGIVm!&zHY@u_^>C66Uo{Ma>$&Aeio5gtLr$(*{F&JU5v8{-yH{b!)n@P16iZqpWS328Rf8gTjlB1-o=<G^KlL!eYyh0JN_Xu$JEa(3lR-?3=Ny-^GYUulCyWFm6eqLU3rE9_3kKn-uK%nu-8=nsKu-Ka^=E|VbPA+k1E@+LUnxXTz`mplGtgjl^#8-W2nimaDamg4YL2JRlnX;Yc_Z+4vF>)7E;Xp{U-&}s;lRj!I4-7#`LUXO9!ATW{Fn$ZvK5Uf5C8|S+bp=k-J538&IN$g%1X<kXMarMyt>yL5!}L=M_7E?5xn09%F?AW{%_Mihj@^`I(#EiGX|-qI=WWu90+yBfz=+eSwO2RV>!13hzb|+<2n43-`3CxiCc;P;&4C)7o?Y;AYJGK0EK-&!w!l-<;?lgQ?8j`vSl7;LfIO(aTsKEkLA<Qg15JiVatbhFN%*q%e);#OhT?gMksaj8;!Oy*R*FKU?p@qc}p4HrR>NF|9NA60>gAEgp~~5>hOxSO(<4{H3_EW@pZa59g144fuTf?hdUL()c2sL(F37!xY3xB8%4yEHDf{-E7cfqwy>{){*5fE`sHSpoRYbVn=%ZrW%XxjwRNXjcj{RaYpBb*s(C?_y62IMjfx`nm(bV9o`M*ADIIe4XjBjMh<DFEXYSSY<=usu_<e)qauAs<FZh6UNmSePhy!kR%(0)3l@HEw4alz8(@@fwvIeSCnU7x6D!2skM0@&|Pk_&$C+lF+7(XQtJ$m%ZPq&u~2%(0ghQ0>YTaGgx1$R?n+odK}0c`1$GSk$6m0D_0O`37?*qng!d-0<-bkC#4eLCBNLYE=i%7{tc$h)AiVBG^67wvQuTHfIAjg`Wh4AN-uJ--?(X`Bho0mhDY-EeVv%$ESf@&Q>HBp6yCtAz|(Gj_%av~nJgwfJm;9ROX+*;_@8rDYHuLciB1c6W$bx>ItaK$s6=!|ROyTMdJOga-npp$A(zh5EF9{xDmq+Yz}W7Ugi4b@b>hpVEb4w4GQVc_gba(^7oZR_~cQm3*_l@wV*n)V0b4@t>+CiWZYiN;xvhCI!C8KndLepfhDXCN(GEHLRK~y&8X~l1P`%%FesEAAUYhD6W6aI1W_BYl`Rx?~~|4Q_aJ#4fv8iH5yOT_I#<{&QbGb8&AXbH?miL4DP%Of_s4<X^OzWdfu!QA0CQ)ntJlok^`Uh?q-d1_&-HP{t*XYon^I)Vn*v}$MI6;*|e)f><zBVyJ`t64mSduQztSJNfa`XJ%}5nA`B9)+!&&b8bGu?x=1Mq5230PhD?qh=RK|JYnGDEUY?UI69HPOrLo4({v)57AlIHQzl^XpO)h_vo%UiXOO9S@jRKud@RHxI*7E^ppUfF;0=LC1)fKk8-tYIeEDWCKW(wq`QoFk`dZ&~Og^6af?!weFS(`gy4Kz5X3W!=+sp24Mlr?1lk?u8i+#|ZVXeu%y@h$Ktxn+nW8bJopc6C1lC=_)FgzRFIhG2qO9NuyOmR5C@DUer-S)mKgiGUh?e$<|DwnBE{e=DeGDX^8@Rq!-|K`UsIey$*Q06gh%NBMnxTh4vvejKhgv7M~u{q01Z6CyxdWHg5-Sxf9az%-PR7Bs_vi4CHsOgT@t?AfkaggMZ11z-5fu5>5!ffsF5IG0S+lw2~4Jo1CLq#e4mw8Ope>yVGY)CZWH3}uC0!nHO)bkCMJq{SCffQV;|)C*$8@z&5gEtDz#+iqWUEw-VApgoQBRQmNpP8Eakt*4Q2W3^pREGmC_fiz##gL&Y}D#iGNAD=gpZsL`8%hy$>^Ji=~V-r`*51x)xLrirOb&ijpz!r($;Zg>%sshdKZXOL$APV9_36=<t;z@Q;lBk9g?hizz9}uWTALMh25eBX2&vX+jS5n(G<7I)+kegh#QKpTLSeqtP5x2fuv6C~EX`eeR{JUl8K26|Vcae_8d+)QaylhgQe>8Cv45jXHUhkW3dbd_N8j7zMYV+7_j(p}wrEdfZD(u!QdNoBOh=#IhUMNv|lPHak=|~`Y7$cBLz=bmM(om}5Q8Dz3ogURc$ug_F_Bjrhi>sd!DP@c`4F9k{A$8D%1gk%BHy8lrille3QFS6BniJ{b3q&`s@}=SE@?~P9*i^`{#D*d43(u<`1W*GY?vQIHWeNc7;Xq)(u2DhY;HCR8>N*utcpL|-*oWx-Os|mH&t6<eOsrOX^-`;!S8&;20M^T%%}c$KW))vDoekR@=6|G6ZDUok=`#E+{~NW2T+7ZZ@vY+I)Usn}7lQChL4C7!Xx&DUWs`=3!&NJRLz)w3qZZVMn}7k*Mcp5#w@lvLZ52=DCZ$SXT&w^K%hnu<5Z~%81(DFcSvLMN5E)^aW6XvAs9A6&EVTf2kA>p>jqF>s0DEH-*h^Wa?QU-*(b%`HXbRW&bv}tx%!B}k1rr{0%$%}T$o-QrxvS9K8JA^pud(igwg0DzZKkKr9{fh#hjxNH9aCbmwQc5ZteB#-|6GZ;r-P7v{tal(`>|UmtL0*&&*IkZut9Q?SS~BLt$)ja10b}Xl1>QV)s>-mYZEnhl}lc<`XSAe11zdw+ywq1BR%Kt1m^#kt5@{iewuC)pql6mX%)VDa-vrp0wU>O-YazFCS>N`kJZvF2vhc#D1B8L(_7_$PHDtFKf3_lrOG<wOb%Xd#I64|-P1k0TSi<Daybe4hh+Sycm0H)AA)C}vy$>i-*pq<=}surRR~y@`vZ#_1;^XlBof@%E%tSt+t?N*tVb%QqjDWpI9t6k%*84`rIEB%+T<!=>mewAa<S)g+D33wf(zrNfAi<i4*8+x6$3rOJx`qgcWh>y5IyxcE%Ett^*pRft~!}v73+YbE8Lvih-p1d5Si*0c$V@Es)?yrC$(LNWS)C|Uy1apI4_p*>7NqxX6BQe-L?=_#&Su-LebM)B9OS`_)_hmT?Y@R<z7X979uv_<XYpLGhT&@yVeZ&envOIi9DrT`Gq(w=HQ^3n@2D^wsS=_rYwxPht5E$``M@<MXY8+3ByrjD)M=9S-yav>l|a*?#TTG3Z&2Z6j(aH%S4dY`97F-{wZE}zTpX;Z|IHZ8=iT--Fq{P@X+XCi2?jjr&nt9sBjVRZd%8Z@<Ux*-%IvkqP{z<IYH3lC&N8?<xn2~YC!a8Gb;-P6WyBXc^oCHM%uiD-s(}eV#lPy`<6*uNvUkg53hONOaWXJ`MyYSSFaf(%pXOK-y<+1PCG*ufA7o3iPZfeGmt$~Rp3t9Rz7ZY%qASY!7N6D5DNd{qD_U2%W8p+((o9p;O5oVs7DWHb`k1D143$oSgztK1ou8eZ%6rkvZh&8+(e7lX|O7J5vpJtwnJPZLi$5Rf>sVS<j&U&T}q7}pJ{fO9B({Wl<Cz6pt>>G=Jaa9Hbrm<?Jjk!a|Va;t8O=>ObXbjsp05t$P45C=64MAdkvLtMYr-$cy*SgGNWmGXr*7A(W=tf2uaIVyl4o}1NsY)8u|5yB`h5}Lb%{N@hbr$4So6$79P2ri9yjq0yQxsszb$1edxXR#&<=}HY<5U?>iUc0Zx)ME`5o`@kTGEJvjgv(8b+7PFQB_(0X&_ZgZE3S}n-90QRAjBoNAC$jw(U^%F-D%UxGxu8cfDdZfN*KTDK5f1L&ld6`S`lbjT$odqS{SXwogMl4JtF_$)6bJ|c_Fh$E^PUWOs|0ggzBa*Fh^p<R-O$IlY)QXNnT;K>HO`jXWHCjn}(rPCsX;GBFQJeIc6}vt5uf-`UEaI*DsfO~Hz5ItRu{@^%6AC9>#3s2~%vH!<sg4dX)7s};9c9%Ra+`_TJe8`u=gziC<_4NbZwGlY-(9^42wV|lU0S##aqdjc5O1$!WDbdT&!5LDQ#qsT*XRG=gE@2Emexr;M!%G0ROh;gfB-^FMCE7)pmXzxxWu{~Gw+zhBXB^A^H{)zS6YljN+1?b0+A>P7#Nggm}ci6M|moA3N)ift$s387eC?YC+pH{Y@O`=czSPE#d+r9i{@LcI^&O2ZAN~)m&5KzTq54W?27MBx_QbdbB#Xs-!povWX}jR&J5Z^<dYzvI7vj1;y}QQJ-j0r%@Ne5*C$`-ybM>5{9bYyxyTyxhRVCCC>VW=g0eZMO5RkvqA5!$o{$uuL3ECBcjJC|=MD*UiK*znBNFM=>5a31l#3iZICz#CCDOurXC|o^QDBmqT-Ea=svq+r%Kjd7-ctrUjs7OZnc@c72m0maikoympC~V}EZ2+Lt7<pF7@)H@w8HUXtE_2UP!EL8S`FCt&B%nAP^#^L+%bg1p1$L#g*<CSyN8DWIb==1B#U=XB<a+GOmmS9Bw`<&h=NzpG#YTU6P+bNVc*0JeuB!EV^z;O_->^-VcW^MDp^9{+RC}`$gZE{^I{!J3XI3_D$Lb2%9nLKL+>X#;g2YN<ht8?!lcGQ%0Rwj5n-)Wd83I`>Y+suES>N*hhiN#0eOnb{L&QB7wZrQ_+s;e*gEh(ic9o@+uq&ua5$X7p_q|50|g!7ef*H^CSI~?H%}^9s7T{lM>*+<MNOh0J+VCWnV~HK+@q|WTy4vL&4nx)9R)>$`+Au4QqO*?xnQ?ZIq64zCmOJPZh4KcUIr;iM@Ri~dZpy0zVly<mRxKK!o80O6~Z$zSNJ<#jc=sQ%ekT3wNJHb$x>;Rc?SFcV}M7ciNHOEAK<-`H8n&l5m6iTq<6U}B~r=nTm+`#SVn0-cR&NbF3?lo6b-|t9+!f-SQstWG5fbV;?nVr;E$s#>eadaZT-%lz21vtl3O1=>pHLN)d;To6-WODb-}hUuGhkg8DW(~BbaTw>!^@Fy(*zPKRe@{StFuAd<*cvc1iu-0}N4OEmtb8BR#eiFe`PggdlK^)1d>rW;^Iuu9=fwn}7Pxr5B(ufR!ByKFPM%7g^^TnZah|SX>KH;~~EZZfG*)ZVk#giwGD2kI-I6JT+k_21;9uBm!3nGD?<))_VLD+Dt3v(w&?)H7L9@ve%A`(ut2<6ElgDxQ`x^6@ixEzFcBN1-(h<+wE>9T9YlDVj>|88H68jo~FGJ)Sk_fQV>HhgWTt+rI<bOdqS}SSb@U|R&8hw;&MX_w}h+I=0ON2Qqi6}BMZ<sHnHiW+Bw<wwE*8%)FP7NT5Pnv5XS+Ee}nR)Sf)?FMlen~x+;Pyo~M?5ah(MAq4q-y{e=A6((M>R%}oBP<UVj9oQ6NO$A7n7e5vmW$xKa7Erb^$41v@lbvtyX=ohm+1n?I?nE&g(ay-gVx$Z9#z%76%Bqhfq*0WDmBK)e3%<cSA3jd!SRMcs6+q4@N?7SZbl-l1h6h3@Mc}NSa>FG!#(Wd+rQ7o~QMZR#KP)@>R=YZ<PzS{`x<vR;NLxR`~QbnbcCG|+KYS1YT+>KdjPYIPxGk!qS&$a3}R*|Kudb;|wOZRZ9c8c8n$YwfpYw;5f1%s}J{0vKwn=df%^iak{v-Gcqa5gIk!8s%suB?D7a`O7^3l<XZgEFWZK;ZNbVIfmUH!m8|j~cOKQ6SXF)-iKLeb8TGzLh{BcCS>|?#qxig4nLZgr4qeKqKEm<k7c`#wHsgr>yi+a_WlAapWV@(eYV}7hYi>Xf2`O&px}=y(Y+v$A)vo<5GH+88)Vk97c%8;maOKIiuOes8ca(wOspx%p@AD*pUq-U;Ta(u9r5%;xG92I(*ioFKm>32@z9*PMqZG#2sv7vp64!uZz>BiAnH@PF?>2o)Q<Npld=gMXhh=z!f>W3IIm@?P~HUce~xy1d*;J3`W3VCj3r!0hAw))?1Y?r73OL_Ht7<7d6foFjajMxa@fQJ{<)u=f`L79cN3@kt#X~>gRxs>iC|GAFVI*04`4U%}2JaVri|(8Y=t$Zs7N#c`{jQw0$|C`e{!6Smz7#|43}>^UN%2zi?gw@O1Xow`SSC;(tUk4oHkwk#^VZr<m~YGnL8(v}4=U^CGA;DYah|*f70>Cwg{StHuOLjyGkFeY9}_zgVT=pE@Zvp=-jkRrJPyA%uSXXcDH`!y*=7X)}3bXTvbbXz1LNjZpKj3X$6p*kOA~i)<<;13~fZISx%?(}A#BG4&A;d;I#^BtzNHzo*5w5h0R6T+&YhQ1G~Ssexlu#k1V0RGm<~d>^Y$cb0SKducI$oxrVkhfa{L6}e$Y4)QcW4}eX%&n$Ir^GOc|;{uF~won0l<^eix^b|hul+y;xz@tQ(F;{orRxLcP6VJ9!6934^8tYTz4Xq(v1NbsA`VddV(lIb1yEpAj4(WP;H6*Y&EGLl?0#^Y=0U7}pCPjmiWiABrv0}XoWL2+51~;Fq&~VLgH)K6f_3jgKifL|&MR$f*_>QVdt3DqsL`8{`NIG^)x5OP92Qe?ql7&n(SK}UU+ms`8Gl4>Ex^PF@V-7Z|)QjFDuXc6cXe5F$5;-Rw1mer(S}JC^1vgv37kbl($cSzC$!^oj=&~$5(jq4o)B>KNkI3Z`c0-)v={Hq*9+R*K9@7hg1=xeq3wAnL7~Xb~Ud+XbuxaO965kqGQ&pAe`gpV$6bsWlU@UtTU%q@RHZjnkKmn$?vPCcx=Ut}CYQG})#n|<7+BaP5dMtC>MFo4;v*4pu_DrI?krA5?HM02fWxh1;x#~T5m&mz0Iw3uj>SZWwSr-OEamEEcpc>vnJl6!n6eGleJI>;2hJuZQF}Ztd-s4MpjPtSG%kKiQ4HGR|Sa(F*kSMXeOC&%|jMbtB3sCbnKAF0|)JbDW)UQS=U;D#6tM*39&7=?H?zN)1OBXOXn-SD)ekBDePW9%<tzqa4rKo>ikx9-|buTzKpQ|Qo@yU(4tP3Ik=ogkkVW;c#EYByT5?oS0v1?`~g<+ymeH$uph^KlVkyj!mmf{$PIc)0^ftF?Dix#R%RnK{=KJuB02=d~+8cQUOE*eta=XxaTSrzHB$+o4KE5<xEDBiZqWWyAsnD2GX%%rr8L?Y1W^JGFiS80I))C<Hi%wxG!i$uK^3&@Ara%q-@X_kozAP~JPsvNe1dz|obEgnw0BU%<2OEGhT$1di*=iIw6dEa$H>C0%nB@5^HTA%tapV|zcPfG@wNuH79WhEBFbBP!t{4Z(Q^WD8I>)sl!R$i1Zp6j}R>cHz9L*@kh;@pK^Nf~G@EDPawZW1Y!#%d+?`93?!cWNVqb=n!_gm1s3X4Ak4M+E_fZdoIQ)aj(QzUA)sw+*X*ZId6eVaGaM)~D0*QyAZ++n--0jFwV3X`THZA(h{mUm_z(N`n=XPbn1R`@<P)bJM1D&T8qyYI{a&Yn67!Xxp;16iWFv&MKuxS>LUD?U48lACn`r@Z*$BzfS2eR;JRcH*^b|%8#)rlX%B+LMTu{;V3YGVj8*lzx}p!Qt1%(xBrAw#z-lIZ(B-8xyG-xVTIM(-QU_OU&2`*e#4C9zobKs%t7aY$_j&QrM`Uk?tWOmT06U|tu?myfBcWlQ+iuSr;XJo<@h$nX>FX-ZESWqy}pc8*3QESGsXeJ(Nx$dyBGGt0iyUdR-4WLa~Ww&80SlQn^R*1jO^|1n+NTECl9|TM?+QVOZoMx;Of1E4xyv8yukEeh<PA@!azlZLDm2PNohi90+xcI<oCx;)lVgr>z;{$%Q}6ZP7Ga!7_Byp?wpwy<%53R`_^Z30YluocRTThrM%`84FCbB(+yoN{j6{f81Rv4yEl8x;`3X#7*t<C2ty9E8<yg9pjhETJ2`QalmBQBLW2%lE;=7p56i=E+_U{XuI|tGV{Io%^0(j3SRUUSSq&|IBTt1!sCQlGRZ0bOIhqS$a~$PZrhq8*LLW_pG~(GTEuv{Mnn(k%K?Tq*1<z}kt-~K8KLz{5RHx4S5sGa%w*rBadyWDqfCojoB<yn{+TwN4Ik9!dmOkyrx3E7-2*0I;Ol^PHmLQ>XV8aH@f^Dy|PDp8$SE%%PH*Z7$07w9W1amL|95^^0kqPASa5zlDe2*W*AqSF4&jbh~c5p-t3sE?LGm>!x5ek5SWTb>m0lW~=A!aiUn064p4<LaM_dfI4PncV{>4J_H4m^nBve$|f&H;gha`zbcn*vw3=S{<XK9}9s^L*&>0LW@R)#o6F&4XIktdR807nlp(_Ss<>#s8Sm<a<SPxfR}qOx39ma7l(Edy|=xBwe%i-!tr<`7wd+ek!?)=Mag`A)$lD{oy$aAV;AvO0+VL);4WqHa&fCyJPDKB?p4swk%Hb46Sl!R&iv7)Xf*nPMFULVN4We&^P&{5;8%pN*ULBy{JIC@UGcte^NINg`!3soU}h^?p@S5rnzKPi3-KFG2OBg^3SQW`%A#1NDaA$ddYgEyQa^K`s>6l)VzC%f(AN;08j4Ld9RP5VAmRSX?gX6RC5=44kR|EqXqjqOB*=cUUV8Gnj|Ikr8MS*7n(1g=-l6Ti!YOuKoCu2if7&b^s$1)H6*!h5Fl=jpbzq6ToG@B;|rr;{^s)C!?4>Xdq=qRN2?AI&PDF#4)Z+Rcd+?H(``nQNYC*gf}2qX?p?tRLU2J?aWxYX8werS?=ZBc^-==2(4z5sMjg=5!#^(>shOWPB{CH=6aeHuk-V=NwLtW-$Z3G?f_UP)Vk0Ehz!!Wkm-koOQy&{cX(dm3Gngp_K;yzj(FhD-yze!pUdnes*)W0Ts!N#-z{xKGh3DYNf8OSnh#iI%e7_Z1O>|PXs1{Dse@*vu7o^9R`o-r>fXQ_N8qmIHD29O|bJ;-4sps{Y&-*dQzh^~v_K>JR=HNkvD@KB5k~+bI)lO)7>>i|lGtND5HmM5n%(g5|2HD2l@tMI#XPwYlgqtgz-ob#f0{Uf2;kCv3F;fbX3XQIjH)rloDrNDK3+F{{^v(c_QJaFEV={~hgq4m7Zi38CGwvDVU@NDT@yt@CK7n2fARbgtR0CpYs@W~p)=$7)UNJtM_{>Dbc@6jzP+ZDBNuAf(>hma-(O8_k7xV6mu=bOPc`el_NBe82vbwrHl(nW3gYTTneRJ|2i19B092!dq-~!`dtwMnQ2*Se3?4TYA_ytk~WZJ6+4abEUrzeD~bnGA~B2sFBUR5Wp8l-h=3|V!KK15LtSzUKP6p@Y$Yc~cR+`$)?orpaKrR2H!Q)Z2PNSENUG@*)<#74^*ItHun1_0;9n{NIw`}SiB-K}P^;BHJa$Vbe-tr->wvrmG3IKZ+3Dn*MwVK>|M&3bN>PQ!bJ8TSH+!h<HW(pnb}E>8o^rvzl4+HU=lJMe7I4IuY-_$TN}5JOw)tMK(OYD_$9OWn%lZ%RXsk(h_DzsO6SJQl(=(I!+4=&(Vz)bMKh;}c1=Wm?%p>2b06mKdSWI|;wW+i9^$c*Dx@(3HOclu*=A;mwqXhgnBcGkvD0MS>&)EC%fpF9pZGRnj1hu@h%t6k@qNR`U>?6F;QojIX|}OGV_@3i;84aORh|qBq>Jz7EbfAF7H;lj9YifG`v_rE#LL6zJ{IR88MI*jr<U_Py*O$YwK1f>Dfo*#>ROIR*9Zz4DnELMC7h1y%$Q5WJ@B_Omg#^RB$5AUdZUSkLQ-9FRG4`E$Oy0*%yeBQJ+YpA{K{*k_;?Uz*8l4=vru%db4c;vX~7j4nW&<2s=XCi%3a5rv|Pwt<_+5+FYuSWfx;cM%o|6(5V$3oQEMpzroEoAxrwTcim|8gk5!HsAB<C+zvsYR@3On^B3H-!zTYPslirs>wD4Cqy-uPjH1Nwx?!70_=+&5(meUArKmENc7&Dqj}U0_b%53x>&J`=}~T(S0gsiKjPO}6!z?Q`E|a5aTQ}o>|vI!wi@!Lzf3_sKVAON8k2yUjN6U5!5^%y(KX=S1mz)rU@I)hFmrGLhVm#o&S^w>YaMN|mD3)kvaTAmK9CHqx)Z7l-0k#oW93zSiZ=7P|I*C(QyQU;1@M*W%oLVDmV9Gk8k!7J$L568`zaJoL^2A}m$8zqO+V(pNho=#UdX9?a$t4lxru|4eCv@a)+}~P1yNi<%HxQfi`fvBQM8oIBZD;32K{t-9@M6l8z-<3Qscuc_2}ISOrnKrc0#N^GwxM?c)8Z<dJMn1Z;ZO-P2Uv}<%4CyHfQYWK2OjaJaa3xVtX+at+_n<2$})oSf#D5qTwL}%f8kHln!&T?;;rl7I5iOX26Ne>?a_o!uTnz*PdOq^ov<p_j?e_=0VWQW40dk6fy*uRQH6}FU~4O;=kH9#0xdPDC?h7BboWCiK-p|c{PoGt@IG50s{5GBLGp7=6oyEX=C=Ve!LnH1hJiF`0&jOZ_o^l8rRKx0DpBWq){GryCpp~pSp*ESsk5ECCz4d=}<5365gV)q)gErp<1Y0@WLWh8G@pLX}O`M@KN@Eh61sPw%8I{)G||HE2^n4a{e=_SjQ5w>q&$9&{0FRjSf{ieZh;lybMcP*#21}4SZ<t8eOQWChmA_sP@K}sCwmz>V%4lYCNq9WZs5j@yak&-$Q_V_bBOF-D|xYu2TK*CBt2!@HE6CPgIYd46&b-Z?nYRSWcw}UTp~`r{N`EvC#sIpm95#XUH@4dR@PnANy{Rn-p5@BB!$CJr&K-m)!mi9m+;x=mUIJ`&`y4kq``s0s3Yl#U}Py8kMen^o0g>F+IwJtbJ9@Ie0wk@VcExhc<{9Q}K+PtK~IZFPObiGrU~$KvzW?)_@!fIvApveF%(9ZVBi<PV{Of73w!-dLryELM&!Lurbiu`!RxGc#Rt+|2sJ8oAox-Z$}N2Q<0DklfYtx+^#`R99#t(-*8r-K`fiLo$-K{euyZ*wKz!ErePvSGR~Iaxjrg1N2AxzMc097Jq_*t+^!4y^>#tK#!81+-v#z4RrfS36?AE0qB5C1Qpcp0a@}zA^qW;Tcd2)f<O7EB=HnD9n4#tDFJ$4gPuPi-$%|ZBvtvYagJ@amOXZLug@<LIyHxxp$ax`AC|OYm<!G+G@eI-<NXuY2hIbM^Z^i%yjYXGbNppON={$r1n#i;-w!*BeO~&sOd<V~p(hIi?tRfrdJHl8>i5kSH|Hh?8>}+!S9?t7{L1ot#|ADLrOvp-V+sA}iMt9lc8yPVfgc43tu-5;)cku9nbw@<yh`KYyZ@c@t6pARR3_dq<zmgr-e5a!JRf``8$v5VVj4)1AiK8T0$|^M(B1276&hawf4%`~u_Qv(M3{l&+g*)P4xVF24(E_+m>OqvMcILK`mtd3sYr9w~Dj%fnh{Ji&L@mB0O~hgbPD=|^K_;7+^Xjp*o?xd<ezkT8;LgLUDwoY~f)1rb%nu(zc1pUPm_Pxh^m*flhSEh-s=L@Iy{nr@_!U5Q@!i!;41kinJveqi36S$8^{9T9XBs$VwTY#yxg78)h^(=Mcep575S5&490nGyA@*J;Vcl4^T(yt!d3;}i`_V|JV-=I1Mc3OOgY<zG_&$qO`-L4hOWjR3SW0l@Uc^H<&Xd;qU@8ML>92K|S<PB;D~BQ6b49%IPh?8On))Ir(gys90wo%%unHD~H*Wqc2j7o67Vxev%fU-VzzrRS`kui}-9f+&9j;RF&k`>5w;!>cme#KyN03_!M=&m^mcIp;fS){1DdnNt`4(*o-NYgPE0FTvCMTf6$cLN-A%wLsA6t&Jy@G4i`64l))`I+^3bIH<(k=)<!7CVnuC-fjq@PQ)oF(6~mkYy&y!i8_>S2eQ5(7v^kfIS14WDhno(tB%%l4ir-z;BLBnSieW?p>XIf~bU1YT6+)UaAm8X*b`@}NF)GpD)ZiYX(Hb3TYFsCb|CqpG-{TH)#Hlis%h>n~)<9geB%t}vLreB%=&$Zy$WzphYqVQn9C?g~yyV7MsP_RxKzMv~74CH~@Q->>ukYl%%sTSwMId+7zHsz@YZ3OYh1f1t{&m^hc80*cg#y5ozF3#?Y=9{S&V)?6`wn7-l9caZwvKytZ%JoFEp)pwhomYy5M>Mw7hPxX=P(&-oqzphb3*GOuBwg;Y`0@3J8EumkeyQOShCebIWDY!)?t5=}JzGrM%;4vBaFCeM%oD#vCI2sJU(sVPeF|}T1d6EkUQY%#?@m3i^{fh0jAR1|HNKL|OJb-ciV#S2R5-yDlt5n*wiau)T#=e0kfzdqdU|jS%;QL*!OL`M1J)Jx)-WES5@xMw~K2up>alZTlsOiSh^w1q%kj3*ZW&Umab6#rfNa|P`B$nt)2Nww<y0}Jefh@hLs3ipN3451V5AvNI?*#0-eD#;|kr5hQ;+t2SZxH%2s6T<L^u==sZD0smnQX%*`cwe|ty*p|Xj5HwcsJqMOYlaopSu=SrkRxKG}6n*FP1gGu|sOtwe%RKz|0N7^gpB6BhTUFKg9EOp+EWSRZ!U8YD)TnymU*jR|7R!|Gcx3sfo#YY|LtG5yf-Htfp*%VpqO3Rfhyi6{Wm>-?b@V0^}uT;6jwvm*RW5FS{@iHuo(m9jL;x8*&$@18dRPHL+<4u@S(Gqu55*8Lz_@H(+Il>c#_F{lK&5t2gDO#@@{er1|rzXEseA9pb)6SP!*)8K%^&%QY5c??jpAi~iqojEf0@!sNfr;1R0vRYraGv1wpBT}&^k)8=ZxP!{*+Jm_@nnY9+HBecxTZF>H;PF!QKbLZ)yFL$?2SWkOrzS8zW#93^Hnlwep$q&{Qc1OM4n+`%?-Z`r%YyjG&3aJq&%v!|HiZo3jz&wJPZni0BL48UCye!l+704z3Gdy8>F0&Q~OT7W5YV#^GI><^s=NoRcN^20T$!{zF3cikm9=}k^Be-eyLbS&q$>b{tYkD1-4W%m>#4=%^-T=WLG18CPhI9D#X2bC7X(?U~-=;J;lQHXxQ+BPYC@5lB-N^!idA0FAZnV`fxHO%;gGyrWVh(b2!^wzKdDIsbJ|MHXCd|>Mm%I%0N(eld0y;p7KrAXH;}IAu8%S?)Sm8R@w*1}!O<^N{M8<U*z3L&o<xB=<;m4W%b$tz!ORC|)K$p%6Q|@@&_Zp|1TYrJ84<C7K%EWUO9y}O)WQ~iwX1LmaGqgm{7q+0zOG;zkLIs8$f&hYh&N_133_Ma)B<AKLpjk_1=zgW2nfR(DrXgIWCxb`10Inn!MCq(pX?i)O?^8vmy|b)4+B+w^dSkl*M2^1eInks2!`{pp7UYl>(%D}S2VIv;pC3laj+Hu>dVn}j-e-dGv3$-a$dh}C-F@Seg~>&>$gJ;pw!sZN_&Sf><00~(Ll2KUi>kRwb;Aa)Mpr;Atw5_B_o2}HFK-v1l$JGLU@2rnc!z1~s$ta!6U?4Pf^4jW1^E?S6(u@f8i3MZqpmA3!K7g+!`Xb)0-~;RWSv>xVp;;XE(*mojl8VuIBd8yWM!MdsK~u<8%V3>cpY*FB|&yYkW_-|D+EW^#(cl7f~^jXH(W(uVAvXpY!O^+<kxe5Fw{dT{uuH7%G^)`+Ldnx!zM$kb9fYZz6W|)uA;wao08>g7}^lwr*+Hk^qkkE`*_pNdwKh_fc2&@Hofg8_AB<R;S4M<h-fl2FERc+)IWxi$P@sJhDg$|0b*RsvTu8pIxsJM`Aub0sUQ$Y;YedxXWYJ-syVqb7gwK4RwhF%*65iv4`}@-^Hk<OzeUBw0qyK2s9z+?|K+$VBp(7xfdZNXHk2pQ+6B@rqQjGhX{tM6U*noagPJhe4lpyOc_5nRe$Oea7@Gqf+%m1PXj;HOP-R=?xJ&5{5V)_SX#t-}?S9?S5(i-p4$=cKJou}*5(l_^WC>nrzs}GkK{_8O81_e{Pfa*<z)t-IXc|zqt)Tej0#!Cev0yQXE3Rj5p|2S8F;D%Hw|5>_y}Zv-C|Xb#a!qAR@rZkYl8_*6=FkTUpilNpj58p0R62$EvVPHH+^1=C=ZOKdfpDE2SwI8Ykg<jsJXaiTYd0r-&sxwEB1RsZmL+!JKCL;Cd5`GED2~*NH~)qvysee-eFNMs#P3^<T{3ww-|no`my8Lj>uxut-E@IaD4-t!4X!}a><_q>`_`po)vcvJ!Lx;*f-=l{3#nq%QJI)`;sIyM6B`LwAGnU@;A(=STM(4V)57!6<%|za>Jx-_7<s}W9)a8wZa>BjZKu<SRpbkAMD$ixj7TnAv1UkfKPhdJGR_-wCO|q}3PQiJmb-iiiR;Mtf-0-bsA9>c0Ob$@tEAvi3n-#XR#Mtx{_{c{Kv)7o$tl)<ZbyQosIs{$)fvc=#On0kqvDAA{2mTA;Bz=r86~Vmnn@|v{3@s5m<10dvX_2zZ{HG}CH{*iBJlA(E?CzkN56J-@hkDjo;|u4C@1u`*s^jwVIBC_labFR#)_O1tqxI$Fw9xerRGmCFWas>jbxG64UD>aiz?V-66P7?jr@;a;NMkA$nZnIo4g9aMFbHHIWn{u`#>3Z&^ysV2D?GeH8`nGHpM-K!<f&Yqc9l^M>?6e`Z!RF^<AG)qymDy8^)LIEjubk$RDVl@kFhVILz+zX2?<$neX;3-0lTK6rubH+yq0EvpE4T1@(k5oZ*n=d=B->do#L^M-x0nU-)NKZ#~h7Y0_F5BY&+5spW#pp0`+&Act}<s$OuTrR8jYmFqQa;^q$lUG(QFo<lHnCC%$lT_$xyArUdxC~b9+mz=BmEv;Jv`^thCoQ^{jTI?Pd=o5`QT)g!sQuJXl6y!;V<WGuFQ4BQFgkft9hBQl64b|gNFY_z}EyGP5(+Re&l}@Cp9F4FvMp9kr>Y1a09D42WoY7#dIgG(QxWQasC!`f`Jh#!&MOs$jl`PJo2^oUJ_ZVun&T>mJ1(bIc(!+z3d_bc(qe@)~rbqCaVjj$#p^ZZz;=-mOaD^(PJ!I{<c!|@<BV$w@_g7ff+3HHU(m7L^&^Q6FgNRiV35d8^7CvzAq8>*6e0Uv=MsdEWmC4&=f{`DwXPDAVd$im%U=Il#W3lZAp3_WkBZ_Jx2zB6lp3dWzi#FD3oXS}{1mi0pYeA0(`)TMUQs^zgaU%jZAPJI+b6ShJrGTxc4!0-h=*{i10ZKR#5%n9q%1fAJN^|zdG~F4c(EftkFo8{wgF*Q9lT_7|(?jZP3lFE)t|f@*W(Ao?#GM)ML=Pi}l@acHGPtvc(X8x?zH}-V+9Z2Z+DX9+=^ia;!z$bO*YtYtnhcPNCCv~yThEPPVT>qf3)RT^rwg6CVHXT*!v#j#_2ibya@@1o)bx_@;qn#sy0Y}W2ma>vpd<)1p40o!XM_3FsctrX+BjNEK!7<d=d@~30!O@avzB7$1wzp*-2*90vBVAT2<n8ifQXFQn7td?F~*~ZKoO}WWWTZaZNcU3s&axzaZ*%}PJn%0+h=?g<Rr{`u99}zM7*9}r~DWb(#LIBBq!Q2)SXUDMVkl-Fcya<HuKOor`{1wj;WpVwupSO-Awf{7kCt~0zm2mhd7sx1rpiT2r&FIt?YMr_}ht8e*H!<^@g2v+=YCrd8bQ1DXJ4LfZqmqdYG1GWt;{>5~ANuo$!v;P0O-bRRsj2$0*4krE=j&0Nk1)lxG>@3l6l5m2IO(7ko$Lizh*Tmf9^SgynAC%@`1X2XOp_aI6c9&N@>B_6#vPwczb?ZOnsCOK{4zpYIKJKR(wMolTA;O6banFaz=O1QE64JT;Hx@SA$FZW?^0PD6FLq6Xc^o`l{K_1jTfn31dfYXCK9op(ZoMNp#q#37xWgaCra@!iv4Kmd=4)pJU#V(~yc8Xwc(aQuYO{Di=s4*Nih2_7wddQXAc2kjjSlt-Jddj_Uhx!mw0wd5}cTZ?8(<%Ax&CVHb(1fnR{xn3hJNr2Uv?^scoazeuoA4r+FB>7@z4_;W0L1%z-aOm>_k(n7Fef=>5OkS$?;R+7;D-WEkstsK2;wShrD;l2Bn%_*LA!Q>K5epZ#qwuK)ik|=~c{mY615F3RFH1XKM3{}Ub6NDy^bkF09X4fPn0`d;nY03{=%ojVGy0T(46qzP7;m}BkbvBps6y$|H)8aZ>NL5y1@Iv1`;~_<{8i;k6Wu1LXc`V{O&)UulSdt41$i+XGQ;59YR;iRjhO5l#!`Wh0<G#pEx43Ldft1PT-}G8aqG!WH0y-`s#5*i_HQy!uYC}iIiOW1jf#oJJkic_AGtfjqrhFlE*{QD7X1WE^=xwfizF5<ATy46vW>vw;UrV*-1kNFZwPHO{w?PAgK~d5MMaQc<+-K=$uM%wJ#Y;07eaYLDU&D1Fg#7S<eF_Mh+#OD4WLv@VvHII_L>3HgyI<W%tl3Vr%j}cg`;4L(ikq>W;T)wvdaXHd<#F82z&U}0Qua>)r8eD7Y(^%FUtxj6ePgCAeK(ZQw&H9&(f}z^>|}%2R$o2@{|EE;Y&WSb>(Zmhu4MQUGxGg(9gg?#Ed{rm!0V)WQ@FZkNOLLzQ#q@03-5Kb>e7eXi!#;MR^d8@ZcuH`#dN9Mezt~ARg_GSaE2;V}K7eTX@?^xpyEU97<A}&Cr-Fkl}w5a`nF88$89~$y&vE;y&)m-@Gb_#Iaz4Y!1(Q%GZxs%@$9wTd|R8g9JqUb|TZEB`TiI)ip6N>un|pj<k{d3}F{Sw8guCVh^|U_9-8L+AsFQuFgXqu5YH}nV<I{&xC0T)&MHdTu;W$L=)kj<RL*M2p@mpNKX1KZVId6mX%GFQd$R9pFsg9KFX=;d+ela@6rGG51`%oqm9NVO-etLNbqPB-hmc_v-_X3l0xuLRGa9cVP#vW#sMf|=~9#7Czvs<@>&{oK;+ff2w1kQRcbhw>TwJtA&g^{6*_xKDM4TUa<-Zkq7p;ql1dVRRE`*W@rg$;hc@VN+S<n=Z-I=(xr(=o*MqVQ_#*d<2r?iOrdGw;!CHk*7ErzemMf>D!g6&^v<DG$2dmu~A+sYqZ$K6g&N1}Ek+kp#W1{u&;8$|+8IjJm22oa`3JPr)J<gM0`eGj~4`asY@w<=;wjv;vL4E6S$caZv7lqIw#ME=tls-7Jf<{T4NSG6Pn<0>$ROULVXi3r)<uNW}rb#`=K_HGGI8M-f_*Rzn-Gw+j-7bv5UnBw4q(DQfF-Ys2G9E_^YZO1WRd4qrl@-EX5knX!P}2Eov}QmeBQ)9FG91rj|D}WJpuE2QZsLI=463UEK%S&^-BTG_)-9xb2*1fn6CZj-A4DDEegvLxxgVxc9Z7&J9YPZW6>t$z=c7HRIg!`zg6Qz1ibi)gt8k}g2ko^pO9`mutw3XXR!Jb4a~tX%t?kL=64~5%@Fuk46!#i_X%lUudZL1_2s_nUA1y$A2avDB<n+H#)EL_?C&@YhB~%HLIAsd7qkId+Pr{5cKcW(gpHv@HamwYA;+UZk<xj#T+ZF)|W@PTdQI;sWaXRdb9aoPYK{jjm@sD@or}HAI3094P)L<IbwdBNXbFc%ra6W@tJ2Ie2b~ohTuA1Os3YL!?LWZ2-8v=*d)XuoRw?z2O`honV4nuhauqIKerw>eYe)MiP@do#Em#>rXd*y3Rq#}XHWmsrMvuzl@)rfRL$0{GAjr(+jpO>^NcBis~mfNN%cBZIDy5nG)Xj#L(wSn6ei3-%L%l>0dA$P#wV4t{j4T`5{6Gk4*k1~F!+!?8UzUsXKm;n1(cHq>qTRZHl;A9L(Sq8rg2@^RLcF{mFW}i$x=Sko?lBhtf0A&Sr2F9W=W7RZAFsC-t$oT{owhS5uG+0~Bb6UVi&{N2(DQd^#&2Z&39mI1RR>QaPCeRFb&TI=hn!k|LDi2Mxs2N~MFdfYz6mvZI;S-NnUv!@0E7nFYhl}}%;`|ncNiTS%A??6b?=PLK*Uox(Vaq<sUza&W*NdDimXE~HIA~4$X@Uv*8dUx3noX*=!h|o0U@BWPtU6Jsq=V{QiTm4gn`G4>;3bx`T&OlVA{Js)EB(lY2GRmUsWqZzfK$GROWyqd!Rscw*#mG7GIZM)J^?@16Xacu79R9QLwUflNbvh&3V06wYv+{TQ;DSUeNS?x0MJGBVq;OSko<!(txp`VS>he!Z9Xw4fJ&$^j?*Ehmk-g|O)(BVPn{Kr93dS-QKuG$RJ`JmRbD)wkT(mN<juE*G##@6#VT5eIRUu&%{5S`^pdlCW(veg-8X}*Sm?#Fk)VA34MZ+pRH?`ing_R##N1Nlgm&b|aJ;uNHsFRuRKs8*Ne;v1zf$6;QbH1*)oq5?fB_bBk#J<T{wJv`%7pL!g2>p&-w!bAw@3<N*Rf}xAdc3xlGUQv&Sq0i|3UgpZ>MmGY!|KLF`S7&;Tr4#VnIyi@8+C?E7rIRrRKmX9SiY#EtN1zd2TC2fjoCW<fKUKF=r^W!vFS#-ZB{r_l3*R)hB^RMZ^suhVmzEnMaCoS|O#%KC|K>eo7#I64%7gjMb4TJyOl(V<|U>^4@l?hOyCYG~lviv?sW-!_(3C&n-n#1n8iN${P(x5lE{3T;X79iqt`btlO4T+!Kq_Am8hLfUJsvgC?o$LdRy)`Tj|}3lyfbg|D72yRpF786vyODT^_;rVm`g{hjfQPPLFD%*)Hx8y>K2AiUUbD+K_h*1)~Vjyl}(PAJ%Ea7RHj;BdZx_7(E#8k6VQT}S(4xg)7B8h2LOgoh&;U5GE(!4xD3tr*nt4*ufgV@zLaIJxq4w4vhGOodaV57S&hOPBzPP{=`s8C_oOu(LL@nkgbcSeI2F{Gfl*LA+rVt|R<g&~4P;U?hNaFtE82SbY=+35H0M>g?N~Vy$QZ@4)c5U3_2%sCPQ0g2!Qikr9*>X~Z=PBk6tCNmS~H#ug{fjgc*dQk`W<sz6}CVdxXxYAvMC&`v3nJ%xoSxUNSlCAmWL+Vdw}+|ny5CSf3B*4=f;{6r=tog?sM31UO=8d?$fiXqTk$IJp0HXpPDqX(m~6+ZZ7qwIp@Fm*y76#aNP)p-*l=@#9YTT?NWS|jwx5PtO8DHKYF92O8^4!O7qIi~Nv<ruv3-~g&G=_D><8nPDGS!1{%(W0`LaD%$mtWn2P6_B)reU_N{_N>lfn}8DH9-(WYdOq5q4UYO7J1Ke8u5m<ogbF?Awlc|`7_7N?4yV}rhf`{IHCgdC&dsGOB}OA|HwYDBn)GVo<3ceph1-5kTCCA4rbI956A=Z2n{reBDr9AqY_C!S)q9*8lQ77cCM{4LNSy>4D=7L7Q}#k1{!@cMYYEILjO)|iXq5m`UDsl}l+|m6%rC7-*P|;W(Z5K1uIhsEAuB(};Tmw*FtaQfz2RbDIH$HKrVzhUgkmN4pyAv;P`K}nMmUcYc-wRdm)OdLGjU2eqxWwc-ZcH*)PZ8#@4;}qG#4T2bll~YfTa3WL;r0+t)6{eGeYWK&63dM9*L1rLhCAPAbn#(r@K^O>-C10_#dL?F}m3y?g;~R%TS~wA}gPNxiRI?aAygewh<pSTv~cd9O-d@<+ivok$n`O$IuvXC2-Ad9d^q<n4V|mRdy1vvJ^I=y>Fy=g79i9Wsc$<F4HgrT@imZP{$o|C%|30m6jr+EZgIE0E4=)EA-Hp&I1WP0}D8cRTSBzSk9hoSCz`@O<!<5DDx3XpqCKcPj&q0Dx^lJ!^Ao8^#009DRl^tXV%5L&?<FeU}an6r=;nS1FjIh4`KCL^SQ*s*>Rc~PTJObEiG6~zJG=29Hwl$Bc@0{(Cje4S2(`kawTbX7Ka{v*^&|b#WyZtYT5P&T56!Tz}xb2quj_v914gG{)#0Oc+K4BdF&Hj50Wv82h-7vuhe4B*%Cq?LMPmsz-#@0WEF~A`~@ZP-sw3S11edvILC!8cQbkvR7WXnpg=3O-#ATs)KnZY&<5ky4s;oqf%>+0+3-tXcDaID#nqE?E>-~<M?$#<vWZT1gTso<2flecHJCmD%|Kz7ssIq5?u<GA|9LJdMUSS)p2l^ig$G6M9SPbWZysp7TgNp-M1{&GdyQS|zv`ZEvJr**Srpr(4j}kkJ+>Ma3Vkux6A3J#KW~1MAdiKYNFpR{FZ?dG!xffoFt`A;0i<sqgja~#%L$jbLBBRm1F88zn2jO=R?8R2Jdk{?L|B5hk+|t@<zBnw2Qv|&$mKVs+>0UiX(sppqYBD7gtT67t;t~>vd_3USoKAk^6w(~u>UHHc*x$}2$Pd;hvpMVkfQ;IXl+nk{pA9IAk>XaJO0&wjRrg5%B6J`ArMKi{Qd6PT=LR)*IeZ?3ZVnZaJSrq;&))iiZZLixX$AVKjwX-gK~=B^pT^Odc*c_Si#0V$me`Ktl|Y(nm4TDznWB7f<?g8nT6p(|7v4P78W|VNd{#kw{Zi?F0^2P`k{0wcG1{_*VbRj?iT^{flH6bF{ZRGN2idr`Q%mdJXQhab6PWyI;}o560T8N#5fXR5p#Bogh}&EZI>hc6{r+>oS5~NQ3ejN9GDsn@{kLK2#B`45M>6maXSs#W4QfGOHOq18fMz)iqW1ljk1~gtb#xaC0s7nnb|`EXN@LY>6BTu%H{4#pH4}3uLHfjzK)8=GXOFymx~TAxYAlt>iVI=YL2R4M_Pg&iJ;MHv#j`y@#r1|gvJKo*@E)o=3?}2sc$*pOJ4QAiq9cizPaP3dfeEbhMFZd>yAHq=5P)ktQ>m1Q?;bFs#Ro-xi=|+U^IS?6hlk6JM2q7?2bpvA-4|r)4XJY@m$9BENMk^z6DqxFz4YA9=>?qQnVa6fE1>)>;)D`N=M18E>NdbTA(OHpE=s6q-;KMh#~d<c{~tu$>x^ZpUE84N;PQTXMDozS(xkTmu&<kw9e~_!iQ`(4Ft4&D(V_H;I55?TwrMrK6j<xZc1T;aDB^W6a4GQ0XkeK4?$!A2tAA25OrkFK*aG~DIB&Dwb}yQ*LorqGjUC^kA{cAujWHjT5nSbr=1iQ6)}Xy1LZb{jX^y;&22Hxji8|?xm4lon_iee+knoxC?fdPcwxKT-&EvxK{`pRZgf^g%2#y+hGxNpn>Fji1GY+^eB(7vn)0WTbK;7<MD0ZY+M1Ft8!0D|559(*ZI}{p)rWSPx<;d~HY+0{`}kkGHgeOcYq!)G0OekUtM@EAO-&+!n7s}kUK4<xiAHWtEKzgN5ZBQUNKW8?R-Aw4Z{m}4^(UEdj;J7sUI6mB4nPmIWcYJVQI3)rx{|GKwgfyt5@Se!+4A6<y<e+vvmMCS{9}*y(x-<lHdYg2(1&FWVkb1RwG8c39rn+++M>p3^Ic2XVbUpUxI*$llJ^h6%@oolIFas7@;1tnC<nW^JvTWXq|xN*;hqEOV7|l-$Iu<00QQ^4`JhJVDmBho$R)#Q*tv#g<rzyi@{}(Tn1jNtYJrpCLMEx%GA5HS@D4~ixExaGkx2^w<h)Y)0GLZ+lzE*<*<&J!Is(0g4KXSqkS)o=#+qw|hdIO+DoK5vyiNc&V5SzIoShdc*J)m3!`gB}Az%NUE3AGmjb0dx@~CX9`2EZ7ZWl+LA{&PHwqm1CfCS!qg9FDk)Cp~tn0!_$-PV_iL9T4;O^IyiC?;0a3lqs?!a@4vDKufQCZf5S8+Cz*m^RjQ{0n%k=Lw2d5&8nwwwO;EJ~%9jK^3p1qQ--XlxQVcMFBikiSi<EB+3{|_F!QEP5xnzE?>=2rYl&e;WBjxi@Sh7!D@j2We2W~erdREz5-{`2#XLyHn>U5HV|mQhMa4bm30M7SOwTZP~w4HiC|@mMR4+3_e8tWWq)-6WD}RrcA(R!`t2=qqR;-5mr5n*`CWDToSYf`Cfa~pcZKyQZG8cH4EY|6=`P<J5Ap(&vyDaq?7kQ!UG*3u_+D~~Mo0L_oig^0p6cUeDc}Xb&btN>hC0%33XX9oh#1$%3VsQ$2Fyb6oZ=H+dCNue%o}Pv1R7_zG{j$48g6G<<=u!5$4$jnc6q{DsuRYVKcG5aKDUptWbBAooPN*N@(-OVZ%EVfnuVBsCNs;N@Q2_j#8z2<fpbSUwO(&M-2~_%m}Yrq4C`6}<h;<`u8}zw{f0tdfni>G0X&v5es&J!a~vzQn9rRRYUEeXGsJxFXGJ1mC56tVeec&wq*~BIzyt~^9G7nzBY~WtNF>*ALlUXStUCuk6?WF*N54`WeCS6klD%#3PYmo)C<V+_j;T|Le$wsqB@jF+V|=|D8^kY?;0XR;Yc8h;yKv{u(8Z*HoTj8pMrj=IkRnxfE;a-2Az}tXH<o+<^#ak54)6uOt{kcJ4|^_gD;mVxwk{~YmXy2qr4(oCX#}B!zoW8eG{LHR?8Tc(5>NN^_!p>Sw!k*i-+`IUqwU!cqjel85=?6MVt_PHvWNUr(Cs*L@wmMYcioFdxuNOp@q3T?GDZ5|6dXn*a7D0x%=BxShsPOHIF{~c?tR?<!Jj=qWxKRJQ9!))B6qkSn+~PmV|`=}RMiv!fHBpm2_CMQpAj4ye((FS8r^Tu&KytyNiZib=3BRb9UCjwg8%+zeX0)R88MCKD&B)mj_ibna9RRIQk$vC0f1d}K5v$ljpB{P1<m1u^x6INxi&B8xE&iUZU@NiQYfi?zJ^Ws2(%?yM9HW>6B4Z4seZx=JJO&5hOZtRM_G0kLoATV6F(a&$mU6R<;Z1CMZn67r7?<+l;M`YCI$4y%mc5^6ksW}3H-7aoM}8uGwiqdY4H4*Md`2}loDEemM|#CUP9<zGFZV2!Buv}+@H_3M3qzo5y+VfWZyZpMq{+_oG7=lA_e}ew?;#G62dYC^ldjzZZ3?fF)%u|7=MW2qCm9ZY}enY7g9hjU|tZd1ddw298mKA$k9=~v5XLgkG^y)i^D6C6qZq^B?g%8I*Qu=L?k{)bNqffeNUE9L`CF>hRt4oo8brW)#ahO0*&0HYNQ^HENi8rrLX*DWtcK3;3V(&lu!He01yPgaxv!JO`wrel&cIEC$X&PL~W~gONRCGc9O2c;?*+D$p7HHevEurViFQ%8dgYT6PmM3IPX2c<)Li={8rcZpFHOTdf9INX3T$>Vz+bYRLuI%Hrlc_@txsR*!zzDh*wXmLoFweWDRcK4=`^H=sV;9=5qJRanWIsid&+mPqDSiioHXQt-=58VrxR_ODbL*K<L6ai1LY=pMsz1n-ptbY4=6h;cSEC@`;8Vw*$jg_L>n}eZ`+@P?${!l2l*{`)cD6R^%q`?)LD^#bu%Ch>A~4b~R6POBfr*kLlQr-o{7+X`t_e{k_0a7p#_Z!oc(WG}}|%WWL=E6FuSD<r*~%u($<3gDSP$)V8a;Y3kC^)B^X&;1rc=D(bR5yODwZz)U*IrV_tMq)ZD05%9jL-pnxzl0Thyvd2W-QAe+PZs1g|Vn$Lwerk%E%QaZSi+WnqpDe2}XJq;<S>1su@z}sisX?+z$Q`w!@)+A=M11UfD+?ZX<`7f<PdrvN|NN;ixGimo&GD|$K9qRXQUqz4@laizz~9*0b)(-wQWX$^fP4>!C|DXL^n6Dp#_rMTH0nmS01F%70u^{=jZKAGRxfiAJ-|3bpSo;w5_`R~qeHvV^MXGTG2D|X263_CPCK&QoZro)+5}Q#;+uXLO(L_7t@dIs-CPOfbO2>I9#sOIkCI+WjtrW`F5Nm$?fZ5V@3@^zf`+^FVdjo_yr<31`Cf^$3Avmx401HIsK~P`6T#h<h-m+-HpGS8497(file#7FNwFeRbKe4$DLul0dgyOHqZAl2(~mNM^94dtXVt=-<_?73@%Vo)mqW2?CR@~eR$4xgf7`?+!pPQwu$-uWYgdYk@*3di~5W>i;kS4$HzvT!+v(=>0i%`Fd8>C%#YH>Z3(-s5DO6&A-4+@EO`^+>5U0Cs=t3f9Sp3={#;S)b^xRUBE^8<iz(Z5c}Rct$qBKe26of~eSvl@yDog0*`9ZSW(@lQ5Op|X(Ff`E3WoAia9tSwltd=gD?K=ehpB0GMyT90JbZ6^6+0Zv1_M&2?;N&l!6Mc*ZlGA%w*g3$8CknS0<Fh%hq(lql!bYLv9#SVg9}uCV$&<J^^|p4J4$Q|`Rs#1H<|&-kn$nG`=RDsPg4?ZtC16cKmBYkh{1*ikTt9f>LP+13zvUsI``oyLf|csgsE;UC-fFMlkU$}R0rM=e6!AAq6QS4;3{x?(a5{~A1HQ(;_;dM3b5Vt_}tgqF0TZOXmO9TjD`&dp&>uMbUx+t!7gZ=M;C*BfFv$eWiNXbu%+gDY``>UKuRGjV6VkEcWa;~KmSepvRPPsnoJ0A)`bw@iZDyv@Oh&9L$BmQ@QYI`8JZEEN_=b-$&{dw|DGgciB}}KI8ug{)($u(n*=Or3ABh1aUINKxBCw32LV+yr<&aZ^oJ)?QCL@}&gVmN{|oMvdSd(iXkdY-oAu?+!@y?-22W1n6<X(bD9+_Vzs2>u=}69=wlgbQ!nt_58eFRydjs+XPSNP+4ST(r0K90~Mx?L2??G=LQ+fJK-dGPT0Of4Af@##&{r##9NIB(8n7nEwW09&?Jc14y!fOEeY8ry!?I~ay-lFs;oX|!{A@69M`_U<(l<h>_NIj7_>Xh;dFXyJ}YmDS6=(s}N;&~TzuHoCUxc?dMiv*Ppm43k!U7la86w&9NrtP&96wdu!S)+5isA^W*eY;W=N4{>&!i2xtO@bJ3EUstUG-0-1OcIse@2;k9wN>`ouu$Xq5%mGaITY`m;K~YTFL4(~BBqEO(kgxrhG75pe-gx~YUm(sgGconl^;|Fy>7cZolqF#sKj22+Y^t6(6o--WxvAhmHI*)&hl!H?3fE&_EPXAYtzAMLcj5Z@)2oBz->E0q5)K3rGJSCp9bZ?y-vl&#3^g8jPkxI;$nPB^^!dHcn@0trJD=7fIwS<GkSREyX!8kAb?+B9(+MBkF$b<Qy&44fWrUatuC=#dhKM0-`*W&KrwLTM!F#D!8gY?VMra^#TvXE!pL4FKFu0>G*^nAQfBLy^$FS1ry8i^yi?j`Tg@lE3n9D+SlUzdwxedI;EQ|W2PJf`gSjOkExVV%hk5H(0(9<VN~WjLZ516f0-yR|D137*fn7FI+BzTNfqNM=lcp3nU_n1lPC!ZxG&;H{tCX?;fJzKSpt$f+L~Q6h0Qw@(p;NSpID2?z&$^X}J!I=++SMPNI>}mW4=YA_f*V$zAbr~X$_6JhB4EK$F=CT+*-j5cOT&x9ae4+0k+xZ`x#zZ0K^G3#{U|?W8fzEn_l@j{#J_JCuUJ02lx7BpD6-?`hR7bf5Fmuu>UG!%4`d<K&wkE-DGny4mb*7P|LK5rO>&(+S<1TN6+peJr&0N*<0Dz&;$^fqj%wXiN%7FsdA+GaNrMHNj6}c?LF@xlNBFbpf`C1sHYo&2Urxlp2@1)ri=}aXuXeg^GQOH_&A`OMO{_<bCjaCpCcQ>$gq`5vUbArY_AT#?h}WHm%<BOTb-_9Ld2JUW$dM{IWpt?b2^hTb3&NSlE&mCPqhu+ZTI{WIyH0po=#mADi-PrTr(s63@w4Quw`ZO)d46@njalpAL%mlwF<#_nb^WB|ud#J>ePOFlL%zee(ep6SoRFG0%n4c|j3=tcJ~k~riLU|@f)<lje6fEfpu-0xB%g#WRE}|e>6Sy^H8p!-O;b*k5@M_DD$nWo(m%`(f6dJp{hoYTIbE#y|D1PT-(FL<mCjgeCfh8Qis3EWc|q?$Z%3W6A3FCbUe-y}oUm@BAV6eT#lC9{vYTM@{KJ>j3KHmq$wfu1BJ20)6SN@+*b|Oms)(6@u74m<f!JrXb|AqJ3hd`l4Q&lDU4dQj%&ho+oqxpRfveD15raCk16G{!L)xB2^{-YKYpJDUoDFyAy&g$!MC0!egK`Y`fI9+v43>dF9@e06`C!|H!v?Y|?HtOAtbhcb^DGybZP+MA3qLmEreK})+RF!jM{*#%u#t*l3JKi%U0aL{UI2oj1u<MVL~OsPvqP^F4E79Z-}=xx%;w$_=Z(T(3zr*V3%Bz8IZ~Hrw*xFYi%5?A%SX_;>u<9#zoPvX%geyHp9(~ZBaeRNN-@pbuKirK%~pu-T5IfS<k8WJX%aATt^%Zo3kq?c*fxw5y0eSn{x1_Ce?Yuck7*b`MBj4zOj$0QvhX-2EFEwSprgS7H?h5$ZA|Y*<CAAPI1WSRi8qUrX0{v;yZLNvituyrkm;v%zyP_Y`@mxlOA}lP)J)POd4r1vVPAIOm=-ugUfmZSm!JPt`s*5{*ks%QtN-369Dl<F+T}cgR4Wp-NqB9X%k(VOM}2I4GKAm`=bPuc#dGgWyM6s%`+|JI<n3ItfHf7%@O}_;cs2cy4bGHwF`iDlnJ6!QV}}!M94j2m`RUM709~gmfkPMetlU&V&0)EtC9~a&KIn4<5=`CR70#`&wS2VBg+IHI2>d$)iaq%`Nx*Js)dpzcWP#FnzIyVonJYE0i`^82Z=k}emA`3NYfSh~lfm-E6z>hu8@cX07m-&hRIJGEO*<oPlSD|k2MH{KAP4|VH3NqOcLTBm%|f$8IwiI_eO;u^6UXk9u2SCjd83gh4c-0m>u=fL6o=1IlZ}OmlB5B_9w0a*flv}Fq~smNO=|TCp43V6a5e~4EDNA05l|FnVYA_YF>%H1!x^8BO-2T(V$nnrAV8ojKp0T20&*qC6RZ^uSXJR;VgWD4vaqfx8-^zs4TBw5Hna+ZRH(E%^|p+vT;f#NLtVJtoQuL{T^tE?`E$N%;dKHAidCz}Q>nFars`@l#t@a_f&v3`7cW?tZ6X`LHmBNI3rN>m!O&pRBaM8dp<yY}Ct=Hft^_A+6ck`|-LU7}x#kTz$%M1n)Q$SHMXYLhP#f!suz5h(qjD$!bTAbvX1lUH7V5v&-MX7ww%I5$$Tk-qmtd@ua){*;XRx3mQ<Q`=4Ms94Q4~c{6ov>D6cwUou;7n{>GQ#$yuWwM0`BjW>7h(aCX`G!*`Nd&9}UZFiBrT7czlz|k<2)mPXc3mMTYmrk_Q2Q%`-4N*tl*?5&flilfd#kQYIY%iSvO!0VAA1=f$5C8Xbi2nKD2HC>2x!EW8H;{34Le2LJ&s9gl{^ITJ`AgQ3zn2JwNnc>m}dY&t&l-39vJ0}wc1Rv-gJxv>tYy@t-AvGF&>=-lIfpaBaqornNUh6fB4C=8%+8~9-UKdxXg0bVF)F~MT`Y(8*C_h9P40UM!9ln&B~HJCXcf6&1N=_2e=1q-j=|C|T-4L}x8lup|M1(-BL+U9KT11<qm5{^;`D2fCW1_yL7anLC__ZMe;vL$`dq5Jmv@%^N3Lg%_4jWqUy9^;hXE;jYqGQxh^4*$8oNS{NGZ#oJ6V}$WHDw4XxZb~PG?q5Eqvz`B>RKDokb1r(*es}57Iq1)+NMW4OeZQ8noyYz+owmP6*^?<pz2E(#5&F{!;X@k#U3Z``Gli%UC?+aQsIW`1<A<O-DkZ7o-~G;^>!weg2C2gxjSgKtd_G~E?-YJNoebaKlv8q~w7*}4IyYx@+4RNtUVD2+gQ<(KT}qELe)NqBPmj@|)0VWUgjBwUPB!$X{u;{4Z2I2No%T!l{!l{q-V^E5_z=2l_lEx-Gn;qW4WGKZIVGjuO}qbnJ|<z8DpXL2&?eMo!G=l{FxT1|DoB`Au$VfSG_d=$v53bYtkH0=$G&DQ1k5wQJSum;b~P8x0+t>xzpswg^^xsvO)m})9;{^yhGJPB+zrecAoaqWYnDm2NC+#*e|8XPPG(Q$HcW<x_X^Ta88)YppCajp?&9nVXloH-nC1Na3UP&O1)F$E9)I_q!e@sQNCBOU?2vl02rD{4cUhGxP^~=5qf7~6*bVtDjT1^wG-f5g#dvnQr>$ak&zr+ifYG*JuY0duY_HAk_F{YYuIZBhQRtvQ>R!trg{(L42BLJ^`Kv4rvAMRL*wb^dRafOYxyN*`;(xIx3WqQDU+?!xVg_iNIW#b>SxOcQhVu$6&c)$O@p75krfo`C^pJ$VazY#n*Ci8_$(74aC=)2-bJwP|C^@*XC2+pzlYO=Y?Q0kr#(h#s>XW?yTeF<tKF8~HnW~_;)Kf37d(mGywwfNoXZTpppQdPDG%OXZ0(CHWLQwF}bYvJ~>o~F@bZ@sS=vO(2yEa~9qjCxBwFqylE1*rK<ss~aE{|kZmRVTHLsy3)p$rzXJk8%M57pP9>Qg4->9D*ujee<0rS~Y69X-O1?whA{k$&tbzk4!_?H*1yAAOR#H<i)br-abw!wI8&j=J~Yd|jem!}y%~>=`p6{1@9j>Mx^f2q#7Vd(M7R17tGUiC&WjyFeajHA=PC{ir4rm(W~b9_Ou*0a7oOV{V=<lc{y69}*a2*i}&&!oMmtx>zqXIK=U8bg%mAfhNyZm<GG9>Md;5y3o;R9YU2-N5@n<Aii;%>Fnr*43voiD9*(5VZ^LlPWLZ9_NbVsvJPG@R#AI^dVO6LRP|#56m-x)gSSR7h6MJ!{CqY4MZd58YgSlf-St&*w6MgcCo`?bJS?Cq0^ES9YWUd0!}W<g9+wBlC0db4G`&a!If^!e*?n?kr=aQ`6Jc=jucGX|o!xBgS-MetSo7g`_ZD87PZc2+=f|&_`thK;)aucA6;pM<aM;QMXau3sM8hl05*eRL{ZuL#9#l{WNC&q+fCK34(dpz_wS@JF&5x5k5X!BjZyl8y4-gU>5EmB=Jr(5H+Hqkg6AqZFCO}QKLuF(@wM{M^EHI?>A`F1<yrQ72F5p}{k6;~fQNE7!x^LI0)-+frJ3@h$@Tg$x>al5DHIp{EG@}dbf@8G2Owx>)V?<3prlmUY0IDg&9;OL1#kQ42odOUl5J)8Ic{Yt9`yimqTC%A>9)ZCGsl$kM(J=}Gxhg@c1h()aDu!6=sDze97F%qc1otAG604QTc`&GQz~F#;&OJWZV(YG;{|h0irhYV<+NmDMw9DzZmIFo=;qwidg+-+%l0zo13ne&^dP^VTRf$rB3f>xlE4Xq%JT}IKEwDHXgfR%Kd+lDNA5{%z*^_OuP%U*l3$b9V59YuSiQm8;9OA7tD|slUB(8}1VU7z8>w&XU>tq<22So-75kk~bM#ip>TEx3=L@GrMiIi=OMw#aWk3P5u<B(+@jETw<8y9KBVbP_ML=z*djz}4G+C-{EuZ-0_WI=zSZ3`Q%bCEje9xgWWu-;`|E|<s?ZpHu`d!*+drcHlvD^roM&;r#<bb(~9tjZuFs-jh|QO2^ak;ckc6^wL&NT|HEgo?qe#Yhq`>wWP)i&NhR_7B`2VjX$7dmmxVy#`@qxnqnnbu{`Q`sPc&ie##Z#A~rwL>Wtjfhk0`!ZL_dmg`6dCaOpiJepw9M1_z>844(va0O|^m2|O4&`{?!=MC`_eMEFbqFQxc#dW)CCBki9%9ynmR)K`(3%wU%g)60R6jNM!6@+DAc}P`6dQFXJDkgTjy#@xeB9UlCPC_7cH#~T746Cr(uD+^Ar8dv94yXeHO`gnos}3ZKuX<F+k;=hSVoU8<Xp;a{UwK!_EJ|JYSvGCQ+c~@ytil;p*_A=Jvg*S2<6&|b^SY0NuYn>MDt5v2!J<In>Yza3B2Cyur2(Vh{m)wjd>X8BrcVU`Xsk#DLDWfB(1Ie;TY|HTYpW|!eM}@$2F4kr49;}1DqG<S#+44t+P&a{dV#oHFk#kKSI5<1xnj-W3rI#~*FuJkHC@Mr#{~i#VHy6*)3POP*l=-CSsH366k4ld9@s`M(x_P?y`gH*SbR;Mj*MoRFCT^9l0xX_$1V0*=$=}ctD+@w2F9cjgRnXo*H+c)lpK5;FsP&p3@i;8xV9K<|LRoOQrY6AYG>zl0|tD70c*fua@w&hyj9d#&0AR+2mNAAWv0~04XhiSO@nToOolDMu+)k-*ckep{Be32p?9c)sUN?V1yh0XD_S_PaU>c?YaoVjM(oUiZTsRb9hb}0?!p0L@IAiD8DYHPN*f^_!*0&9y+kagnJ^CC2sTwrYn3b5U#Zyx;V>n}H{?>uLLQ-er?H#izuKH1<^BHhA5!QX#iTySzW080A?gJQk_Z#feT1;%yBM9UZ}z|ZN2^Z>r#l#{Z2A<wn=V3+?{$UJzdt_Ov;N2T{@;_c`$_4jdp(^x=;DO#x<hyH{`MFl_38RW@1OoI+x181T!fOt9nMMN^OjRi_&82FBaH6klx}Wxps<6SpDDYga|+>naMFjg{U@XpI(Kl=kJB}!Om%p%<BW1*CK6uDgm<9`u$B(?vKbf-fkVinBpj)8tg_~#5iT-k>a`EsU#!{^d-M9yE|6*WVKk!Gh1WDq=yW<;RW$<AAefVwCU;G)H+EL6>8KE9=CEAh=$Ig$k7iU=GAh*sE>&68IlV3F$Igws;r&<vroui}5Tf&`o$Yi=`}|QsmrAI5L<0NNYMIa~6kfRTP@PU^D$xlMHoK{<gRz_Wu&F~)5T=kZWm#7FqOqV2k-oB)Wm$FcX5U<zHfjjS$JanOSE{Z{a}mQD_@|a6+Wlq2JVApK+6)w!A=}}TvB#VemUZzmwNK^YVu8>rlc!SYfQPdT!##<QjSQm#f8t1FSk0ER*|6c_VyYFyhCx&rRE$7bl{Lv96*sB791YGS79)Gl+Jx$nk!4wyl`dS<bM=y#Iu+|+TU{oPn6|n$bcxgur!5=~-mz3MRFyL+Sco9u0)vGK6c!mUh6yFf$U=DE_jy-B_uXkpBgpGsT}uQ((ywU5y@6gxhOssHU&h`Scc%K7`jX@b?utJAoVLIB5yKsuWN|JCPe>>rM8J4s!-`B+L_P>(jU9nwXK)vEJ+(JDL2sI-P)5fzO>kP`dzhw)f<konUWGupm|*X^0Yb~DY83%_pSo6!oe`6hmaDFJd7GGnPF<_9sfmN{$t{7mIRX@aINjN>r-AqKGIqJ@l2nk)R-ph)D5m;hL9w9BVs=MZ9a&Yx$QoT-tdl?&w~0y8N^k-WoWKJQB>d>!^p?=$SJ!?&$9BWv>xYmy*FBA}Wn^C<KKtv?*OqD1W#2_|eBCrKuJ~5v{oXq*6F=T~;wa8P{T-X~OWmL3(Kz?%l+-2ePH8%w^YGZ0yM;Sv|I6r-pMa81*yDuG`B=7l6wgKe=W#kW-9kv|WKvAm928(o8;S{^kQ8iP>{vaG56Jy&&_(gDfKN*P8KqCi-V;vZB*RCc;P@Ps*N{u=bUH25GBv{&nngnZ+*PkdsPxy#DH;I)0H6iKKmZsV5y&L+a5NZ8q9o9SKXf8W(~3_8)IcE(Lp%hb3?$4jf<OTb2nYrM007^ZBS>hcwNjADWsy=!;s5#4TWn&xJ1w>{86GLtm<lnnZr05t!Jd5-Uj#ltYbf~q8F@1Eu@^UTT>sfi6$u}O22!R#rw*q`=iY`maVITi%8S@$nZg6>2|#9Gc|BcK9FrTg7#0sBFoCTZeXc0s2bj7}r{@GS=<Py!dwoNjz9on8fNq1auUhY&8A797&gg5XMZBxf7BJmzYEn8EAqXu&gf03do-+i~bHYoJq+GZiaM2x%LlI#yV$?xq?82cRYUc!<Z)jiQ901XET0Rr%$i3VPEzD~06A2jUpU$`E_9AjykxtW-BZBN>wUV{GVyiCYHwX06To-aJX@zal+gL~34XivV<dXK7Ovj`Vw-=E~@;X`#bydN0$vABCF^^5Q$*~U-BoVv-PHYA%9_DpL)prvEP~d-F^a8C?cug_{#n+itk$oQeWufNjlNf<HGDr5~WA2g|ZuRw}Q8vRXS{~d;ea}|JBquK;O0|tQKZ|M`a$;7eA0?MBx)TkfcbSc4`k6ZRKR3(mT}Bf2Io#ilAD1dI7kC)<*qNx8@9`sBHi!4{=C`W^`3nnBF>8V2Vl#QK`700Z_#v~pV_{IW*jmUy2PpVnNgn-4-548!Zw`qSz^)b`Mu+?^5zA9BU;g*<<z-@{LzYThH`M>_(92;7cV3m@<SaBB#4_6;jC(cvzDesj_-$GdFQIat(F=WLusTNco0W@o1^uWW%nppQa*S9&7^+idW5uo@9m;?v9GZ9@4}%H3v=e3AIDYcdGJ$u({Ckh!MED4f3p@8LM5tBbrdbWxp=Svp=+e|AAO!|%_zfZN&K<XGrM!UB^bndwgv>RQ>TKjub`ujTnm4>QzpAK2x#YA`8weh>S_>|E{hnHjdf_txPHt|EaXGw{dTt`SQLYPgo`Njhy%Zr}6N#=L<$f<e63N|0NbomF7eZGJiYj=WKgld+<%82nxAZ7#o(QSy{bYErlL7a8;5=q3R4RuENCM-#3n?UvZk!FNP0A*Oqo`8s$Syj>YAC$Iegj-v-e8V6;761QP5daFhMluqfU^g|T|N-&5w=MpfCpy+9RJWs62F%Kd`*rEPtKSU7!!Qf`N7FYCRR$z+a~c>0R$V!Z(uejt+rFKPJ&RE?N#qOyJf9Z0eyOQo+?nR32YF0+ezrJ@z0K77{j9|QQ4mw$vU5o{`-Vrwe})3e@X4`8cn!ojRy-!6OApcqip1WcFou)<49_U!vkAwEF7*yIDtF}`vosGXeMB_|H!LTqTP!fM=1{xN<}RC-srTkfJ2xu9QSQTGB${{ewS^7VhB)tRLB8OA=!aL&Hc{_T<Ov&C}DGJc#8fIh@@fG(p|pn@6bGoez-WY;$WlwuAmI@s5ZyE0Q7)4bnqgdWR6Nh-mDNHhyE5(W6q;ka8Bb?H+&PhX+CZ}&TBD$p@xvUg})9Yeoo}=bo8cO5X%*Aaj=m|dL<_JqPAEF((7B{<jErHv_TV_T_cxIPI1B5m$la+78tO%kSe<MePM#Da|9=dS@p=)Ca>{$)6uwA<T9oG+^Gb`UQ7O@69@EYqLSeb*Nu}q!f7rI?0!U@BZm~thbN4`H%*h|mX>4fYk!dWO@D|MdA{RcxAjz)52m1_U10a?j4+JV;UzMKMJe=rVAdjC$X3TByMJ=2w)nStZ+ceFB1`$j$z^sFJy#ZYTr^Tyr${Vv!2Vx`{Y!h_#6hp{Cia2!b6gwrjPjcpcQa7TWk-niKGey_nul3_Tx8)WjWPSd(XO@!q7J~=rMC>~cXA=JoW?Gk`S7D%EU?C^1<DuF5tnEe<m=#lWs^`wg<y=q0C0FevdprfIM=iCJOe@A>#Y}wDJo$XKv5D|*jt9N5LT8mKR88j#4CzI@&iU6n73cCwyDIL=mth<z*Qq|4k9-oFVHTDRkRUc07Y443}0N<{1mZYPD0zGQJzBur_h(!R4*0bYS61cd_211#7;#$Js4}9WhY%fTYNloh-tWhGN;9R79{BkVxTTLj?E{(?{xQc4CA?XvUu%%4%t|{@a1M#$lY`9p#2>3G{63l-K@R(8!HOyil!?!7J>!1FhI`B0`&O!iOj^vr77~Pv$g~}-#pTmKkz@Mg3oU?fGNY;(HdU)(_hPYV-`lJ3W?zLwsy8EeYT}RKEioaU6uBU1PjqkYThPH)|$|FG|QcllG5QJJzkg(5485}mL`yl!(;zkH8>LFqzZyn2s;_(mFA=oJ}#0&OJ9s^_>zCrQwgsAHV3AgsW9o|LQn!}#BfTn^q1#BJx2mgzJf6fQOSb3Uf+5RBUYb~gW^^SYkXqFo4l3nIo=Q`5MQ;oO3UD<a3caFEpgV*+u69Pk_w7kWus6c!jNEm4aTlSc|G(*ax^(dnA_vVq2bl{*49I(ghQ-zC;bZ!C*%M#&F7K=l`HGul4(0QW2>V^&@Tnp>H|h4WM84%6(WR$6=A*kOnWQ>I=)1F>b7F6WJ{x<Nl&p1<`2!?zR1I|`@}-`zLvCG6>%95N~)S0Q6@_y4tv14>eV^NfU^Qu2NChvi|!(1h7jK}1tRt1{a`mig9)`vOt1roVK*`El2cOBT;(H<#)kRYZKtG7WA7<<rnq~rt{ecU-XP??53YZ{!uG=@J|t9VCvb~uw@Pdu#K5PzB0#bdYKr(^0?>?rNan-_x>z5YOjMTh;?$pO1{(trZ`4Q?i|AQLx~v2XL!Q3dE-T@c=tMx}X`7x3!nk-BwH@mtc$X_kxr;Ayh^*jw@-4_ZB#%!bQ~8OzCctQ_qF-X7Pv&{jh?~tG?tF7?#r+e2+>mMHEkK7%HCw5>-&QzSkVpUOFRCkJmIirh*$U^QAyMDD5OiGW=a(L5oR5(YlH^X8vxgd;6*wniVDt+)J?eUtM@frT9j*lKKa+HVLK9Za!;qVAw1{5$)Y(H}6MKQWGA2Ze9m1sg+t6p2<iR)MgfOk1q+N_(hj3xe>%zUEeZ3nxFM_Tvl<2iKl7o{`GxO#{;UZn3RdiGPfZXXV(*Z4Rm!H5>0agY~c^st<ckK0&u96#>X=g7fQWaffeaMB2b^Ov%?<j^sV+!S6RWZoK@b%XsfL>3mHSF;bTTd(se>DLi9FVGX3;?NuR#p>`>`wz)(2{0MZ`>|iHduXWdXH!Sy$oY1mCbNHeR~Ud`^A48p=ET2Pz<Zow8i4WjsrCGexc@L1D826=s2t;7;3mo3ehh3(T145Z2JzW8?H`na5v0}Yeu<M)ycOSW~p#D@3%QM38*K~OEVWifkPP6w6tre6Y3>&n?z+b<NFCd>7Dg;a6k!r{e8YnhBHWt0I)2f(aPt04BwaXz(feFdYJty0rizAcHrOp_0Nz{{ry0Yv<o;0YB#*|i<J9d2K{mySUC&R-O{=aAF>TJY;~V14LruV*ls(_7Sym1Sj1DVAn%<2?ge=f^hyxi#=Ibx_%)LPA*u3hRP<0B?~YOXN{h0f0hNB6a_T&u=v{mAViK+5&P!+o`mKzM8zlb-CdyZ>w8G(Vw=}O{G>!?$ds?gwbnl(iGRc*g4KLp)Ryat01ljmn>PQ^`>_2qZja+ym-XO`kt!2AoZ-DfZ(<m0S8>~s7zb?RQL%D~5YRlZ>^Q?J0qZY>6biBvjT`EvU<vntN+tNLY;>8C{zj(%o={L$H8|Fh-{g5bj=oBSVz-kH4<`?y>E^BmI7u6IHi9C6`{2bdj?bpV6H=eOi@@}UvVcqjbSxa%Dp>7g-$y?EASHt?(c^a_2h3pC`f_Mqhvhn5*%Dz6y4Nwr65Y{4j)K@3*uUUQU&~<a$rIrh+Hd?6-<C7rysr#F>R6$g{BDj9XGTJe&C4U|{-)oGgH;PRRGT+CS-`*e6TR5+vSXm#M$`@Z+FFO7sjMW5sP!u^?qvm<&ce8<PBBwKy^dFaon3iEPq#*Q8WWalW-=C0hT-jh)sDvf2{?aW$eV84&>Q`l7(tNIvNJM1bNG$5I`(#K%nW!Y@eIr@d*Yb`sYGyQ!42%)O2*crK^8~2@glr*|wEe`Sw((er_-L^a(%S(F1aVw14-oYV<g$$gZS~Tm)5ehLH^=@AGqEGdrEBgC{s#t@fiqwF^c4`gn>`KMo!EUXjiL*KpAxh>3UIr6@H!IE*2+BQ)G=#*Ge}G5NK+9+RT2T_p#t4QU&xapsvv(o+}MIDRaBmV&T}P0(c*8f1yLw5U1eAq%@Vy}jh!fXRQ$6#aRdLClNu+RnV!a=zy=XJ&~EOf%;`nR^9G)%U8-{D;Xz)k@1##%h!!2?LnS(Pe8(+#J!~N@z*cgsDvA=XL<3mj2wVY_AL)oL?dlkj&N$SHC2c$=QfiDgiRZPMrvY=(DmEg7S3N|DI}zcu2F|(bPN<PPjHLEyI5%w6mYtPco6PDr97rV8nSfy?2PN>@Uah?enBQG6L?#(7^z-|-s7^ZCU8SWFV={Udm;1x6+0f&%-m)~7^{9i%>FqXzxWA9~Ai+GmxWMF0H6%2+_wB=;s>Enfbh$}(F8A18LH?Kb6LxB!S_Yuwyv5<Ou0!wF0||%&RQRXX0nr^eGWBc6p5XTNy!cjU-ZO%k!Hu0x7`%FdHT0!;qJ&UdPtfy|0k&Srf~L>>8A!1>2XdC!&qj!?bgi?cf8TXraGGtQB&i;gfn!3|9}UNk*lA8+Cu_DSJo9f4u*||8E-8gUi;9F5c9|e-=-GRW_vJ(mu5}iv*?V62n_z_PLL>Y&Yd8O6z>q%zuLfTPr`-^H-+3n}Cy`H+c&`*<U5Oe_x%5AcTxMZMVLqMKql;6ny6hs~@Y)QzaAu&;OT|EkI#W}MUrwBThtonVbX3~7TwKQ_yfRW+2V}faddN}OvYI0W&|DlGW`T(}l8>tQ%b9;tHK70_qi+{oZ~RqL1yxSZhjP=0k%~h(u%3Gpb!%YdmGmA1gBC)5(!OQH{1y_=8uEbixvHczEP>3=i^nFUer8N)%d!}IWEu>Uj{1l#^n){zrL5;c7A!upR7EHuYdA3<DJJJ3msJzy6IznG3=t6*D?U+HgLK1Ll}flkfac)k6|R7;Q7+iPZssFg>q(f-1dV|W4617dmtK~77AG}te&ZSCSQbo~xmG?U#;pW483m@J2rr}-)M~v)9t7!kL63iGTzv*>xL6Y}45DJ>1dl6fHwWa(lS@Uf%jL2-%L~ME{=;N1%S6oY6R%)})?juszLhYnya?bo1{=vE4y%Mm1cq{*vRYXMIU7xOPhl`8S4=MMzy+oPMmc`I&tZ$Ao>ZKF03#@&M&BCJR*5K_5=fbapxBzEGs_0I2OQi??a_t~k0gfgty_)#mmw==aT~TQnbdwDn~{#LL52&6@mbjR$iY%JA%kN=Rc1$#wDlFjW!J>Z35|BB+$G!UweVb>Rm~V)Q*t+x$9p%JFCP42<Ac^WL{-@t1}<#Bov?{CN)2RW1S(j{(F)syn&1e*sz>VJLo1F9RX8<n3wV-~Fa#pd%|g}(r`G^@uqse$om!rsf2Th|XWunM?VCUE0^Yb+Qm(>o6X5H;@}WhzjWrxlZX+j;3B@H-!nh#OJRsAq0Q5Y$gic5xeWY4G#tI`~I$F*(W+ur!!jgvB(r!$7Y{MFv)4-8ReQ%W!^Mi6jZ%n`QqHJkIXtIMYC38*fy6_DsZJ#d((*00fD6%*tRl6BHH;B6Gy1`+cpIH<yQCbfSu~0ok>s%toQ|KRS6VK4*j1R<Ui_5`zV#jJE0u9s6$l!a397JXkLdYvOz@^{_g0vy&T~1*zU&4LW9m;_4Ki>JbiKOYO6YH$L5%ezkCc9dOgFS>Ju#e6T%G_4qj8BYTl&}rV!EA`wgc(%(H+nq?-9Ak{Hp?)FDqH4|%_e);b_SjaZ^VpWW3_Sb_MyZ3xN8(#OCbW};1Rv8Ce>zUSgD4!>(bXUNL<tscut5Q3<NK*7736*@JN?F3>@h7A%|Y<1Tug9Dk2P#K`Rn;;L`50K91`8F@pooR82_FK%(ZcYBZ-uFvp$xpTm1S4#2_AjJ>iy2i5xLSd{1%r^o(EWHbNyc~q151-z#ubD-M`mc)cw#BbY%^1Y)kFwlnSqJ6*JP}?hE9*hdgsp}S#)0{`A)Dy96hawjFg$wM^6WuNYa1cmP0O%NRSc#oKZe^|kguvjNd%(w&*zoFkM7QI7=jS(v5ij|HR2=+#1D%diF-J1)+oQ?Ee-wqFmPxwAxv&kkXTIv1D=kA+n;~0QCJI~*DH3UikxB2M7V(J{_ve$TXuIl_5MHLPU(3H!x~X%><&;cNVrZUok0KHgs+9@|$S|4|$c9j%#o^6Jc>TX^LqHchI~-2po+=BqL?u<H?$wLoKxttfYubXfTky~G#7hD3Hxxv?Y!prD3Y!K*`>L|!pD&DTV};aw4{M~^wc|I|IkNlzlFZ2*Hn3*~>v3{m|GiEmeUPY7){!rPI7Tj4jA~|<obYvV8yy@k9hmwtT&J4&%^p_f3k*DayHor<`EDuKUK)T99|b8-m`jRQS<n#LE&gMDUx<X&V0iZ?6QEX(LPTx7keJkRCWwI<N8MLRtUunbJ^2C)vJ(tfDkS>ODhVX>ZPmeL{yJK<z9GicBOl9vdXZ`+<W(mb)OOsJ!DGvKt?&!MWhYJ?TUihbeF$~{oK{0qXAPL0OsJ1`&VNNaoJxj5BTjbfDLBmEz>5#mv@CWVpb2&8Q+UVeroH6%(hbRN92k$Eis!HM4R-Ug8ijVrzefCiLnrxRg@7hta7LNh3lvZpTv_-$fy(pMw}~7Vojof;dl4zKD~oMl9y4~yj4g)^8uTc0UOWWscMxC|!w%nAo}UmK*yX03pvD)5n52~}eivv}#f)o8^6(WERLV%`fFyV<$x-;$aiCGACz#2<h45gmBl|QH=GP-ZOCWr33Qz@T{MSMj?n)mNA3e~b)iz?*jjBC?9x+}PzG-kcSO~7C@X@))0zZ2A!|rO1T<vm4WWw)F6UKrQT`r<D_`5q+;qQXy0jHsTd0YP{4~-Gln4HKW)?U8FMRIC!n;2_$Ov7lL=#C;5@K-1-B7P+xE%&^K-IOpkqvv+Y`!2Vz_U?r}U_X{^vYw)T{aWZ9bY{%wjMN_wVm7RP(K(wUIvTGp`A`tjV~0_{C$gYGctB#2{!LEpXdF&4RjHvi5O4;a;$nGqayF?95r{A8e8l|MyJdUE>RHr?n=V+9;N5fIT;H1b3l*(}_pF}9p?cu(2oi;`W<8RGY5o9Twn>@IIQvSpZrC^|lLeQ1u5M-q+xSKV)mTcT!{tsZ875mn?-$C@Z*j3|u=dQa2$*IU(Uv+lb<sV%xZHv*-FRe=J@By4khfQ6aA5rEW5ddeAoDW0L$PX=>T~JRjujb$GnXkE%~EyIO*j@hPnQ}!9J!G>+JBTMr7O^JenyS1riLipvB&zF3lhA=(Si+Cw?$C-NRd%M-3-F~W=IwUBdcYG;mghp>l^($e1zf+gK#X^k)qowcQLd-&!zpmH=P;EYgTt+^Gy)TYA40s2R$hABy`<UdzgIV_#iem$ps?Go^baP<*KQ<t;0EJVm!3#zyd9J2JPXDdli&;5zpX;;{(x1IbQv4YCZ|o-nd??r2|Q*Kwp<|a$!ntg*Xs;FumVdLieHztpMaR(5}vmcZcdTXqqk{Ag(3qkVkiIUvhLd%8sx&VYUWKZ#=GkBU^^Ba8&z<emKpaM9GH1ssEHO=AGLH3&)MoLAl$2GkE^DvyCc|XK&?6+!gG|>%MRo7`6%j5|#OylR?eOJVqzI@D*EUsr5j6+zOZ*3@#B-@&*q9h2!c2IVtvh2Y1##o#^3{15admSe|ypKm@q80nl81`PrR|LX#`FmtUiN2_wa%+IkEHjy~kk5rJY9amR-03G~{!&pZq#o9|B1WP#Bv7tiC-Lh0rjOzDw?!ro!46_yYIfCRU2Nl7YfMRSZW%YG?I{FjoSwpPvR2`yWsF!lS&=-wiyBM63`!Hh{r;sU%;Cu=4^G=T-Nhvo0eI+rL1mK7Syx9iHrWnDk5r12+<6?+v<x9D)9ajvKS%GH0NA2MyXk%*Z*#`n6S=ssbD)P=&175N<3Ek-gKb=$gCDVmA@!a`TQA9mgqQ0^}vnA%Hu$~1LKIZq6E^G-+<_-w4SA-@M5K4?j}UPc4lbApCPTXJW59ee4ICzwm)o+>&9{v}Sry-4;)0Uv;zdSsi9g2EN~$`k^M!VXbG33L?qq&1hHQcPwIO{pZr+dtyngh!h-3-Ga6_SQmL$+8DUPZZh;CUe!UMHEWQyE;Doe!(VD?!-<#qA}&g>p-|eN6n5eSn-GgR;DdB$aS4zPq-<-8<Lo=a&U58M7E!+=#d4-xr*N~NIraOc<QRZ$8n~-7gDSgst|nHiHJpFpnwITA^T@|)!;EY3M?sBkp?-w=>0I2H{u?Zo>(nSE=o-4u1@R`6H*L!DisRnDES%Ee!_{mTz}{hzcF5k2Sf)Hn{fF>q}YlAIPTgq>HfBPRA72+;GGOIV9*+6AoPfKgE-nY@+D&gFg_v{xXF82r3>B6LZvls%PM;tqdHT)!FcAX$5X#X)Q%_81yy=j>o8tNkQLY0j|MIR6=XvfLns&#Y&k37aTrXJsVyByE@my|>@(=W|4q0X3%`kOUwu_52G$i)eC~fX7QzcNdc|1L9LyF!WtzTrdb&z~sbSxIiWLP8ZRz?n#xciOKPsYCSC)L!=E?;zo(Lzxj%gSPC!)yN)J*^T#)k9!@$d(f7Hh|4xo0T3X02R^y@5aAB4wEZO*eX`0i&!C393R@PT$FUBBhUOm4?R5`9@f}vP3u}0V!6e71e2!n8|RLCkwL+h&dLF0rRR9SlQGWHC!&0cA>82z8HGefy(xDV}T&Rln3KIR_Gl=iZMYMAluI?R5~mr*0~DcpyR!o7`rV4KSthyF{G%L#zaiUeN(vdaTat=HeAeiI<%|YzM67}y%J}WcJ>y_rTW-}?~~&3tn;Wp*ygyDMhnrX*O)_J7P_RuLahd*#`KR;2m%<S*)U0<YozZe%xhrroS7Z{PmJ9um&?4HVg``z8CCm$s;s~;L_329%9W38BG^oP@{fV4EkV`34ea*H#GxpX)RSDgV}auVh=mNcGU7PQDfeW9{#-S<W8X?8TwgWZ@Um)fYE}*XB!w(UeuX<FR}K0mWdup%9^dlmfFK0gFQsZQ0jh{2N`Qm?4zMHk<F1#Q#}<wHKZ3X=iR0D|fM=z?H6jT%hg`2$3jHmn!#WsCDCsH9r=1}G=HM|?qyrqL3Of=G2e)AUv(srDyJkWLg`tXoNWBdUwp>nH<x5#gF9-HcIDp;5GO<JSQ`4(iC4d?ZfhY<NwARj9!kxNmie(R(m6PIz%wYe|MS_`w=;LDas`*0X$H0xWDM5?G`BWzy2h;Vk6%os^iDYVRtp6;Gdg8T0v|^ZGhSOhoWFqWO)F6e#gSSLRjImu{flW-@3tfWuhT)<!hn#hQX%Fm}SG=g-OVkNyV4a_q5xM$M>aZ@K|1I|?%fQ1ax@|n|>&s^XWnV_WH?GbYHh_T4LdvX^FTZonG#1fU9H)Cs6N(igFzUue*YLS5a&I%W+W^ya>l`ri5(qjFYJPMDJW-m?+<poRq8V+nVf#t2r!c?cufUAWrADn}f$6L(-Ol?>FU%lT_K)rmgQ)NB!NykLqT0n|ypdCm-{mXSXNk<7y{Bv=NS&!WHVDXhNO2wFDHO@1ee0EG5h0}+n>>E!7wmIzL32fiuA>AEjH%;M#UNht!J`5$u<X9LJch*ac!6Y;r&E%V3Vn1?d7NoV(!OKHF43ID5GQmS33#Z}L59FA^l(Vii#3Tz&1s&?eNTcuAQ*UU4xL6Wcw<Wlk!dUQ|DYzZ>Q@C&;Q%1TZu1L=7w<kj=Djq59qIoe8&9T4`XJCgC}6CT^^P1QBmV!42~qdhNRvF9Q9X~~>c%@M0y9)XZ=BF9@Ib(oSRTFVGWd5!DXUqMz}Autn=?&7c`MJ!CUXh3(?X%f;&P}7WDrD>th{yJpxj=LZ6$I-luOjCVs<kisA$FisOUxUXmLY!k9Z1mkpN1Rpg)Tn=bwWL?HR=EeWJhXe&{4-$u8*p(&%#~4BO!MXPkdx<@`6b57Kj;6&Ocb2&`Eil$q1i+6b*_>!FSxJ)T~I$&9Qs9Fm`Xx>1*06ZR-6VF@^xJZceb4z9Y$=i}8^QFqqsJ4?mWK)&MKmB$t-8&20&A){g(0A~44^txLZ$y59h-V-dHBP29OaDQ{;=De}P>Wf6y>P-g(lPlMdYs7M?4fr!C^s7BCC2S_rGs6->1(KAgYEVw29W{$Be%CL7vowlzgo9*(oye$gb?huj60&HP2_+f=2k^_lw0}8HJ7nm;E^(x|%#4oWGvA)FC8t+P3R3CX2RU=JaRFhk$5~~@JIL9!?bwe(zpDX2L{EIT-8#hAwO<;=Cd2Y5bnDMPpmLTZ3PsPz-*Loi;h_%%mZ9tP8Sl*w@xyEs4&V90N0U&(=S~X|I4n9}FR>J@mpHElrb$WS3PWL_%667ba6Oq7<m$_vMuZaXD~T_cmQQ+8BWm6yoDom6Dd8!IeWVq&CF!jRRj?I}Ytf2^qp_jHG2q_+>7k9%{^nR;flmH2EV<xx+8pLEss!#X<>m*FdxhvSpXGL>hQ7MW5rmtw^E=V}`1tYU03fk=f}o#0U#7AvceNC(<NxA}RZrJcHSGI5=xVGKX(~tkWVB$VxYr?IrEv3wT@~o|A1npEzg({Pw+chcnUCsP%+7?zstn^X`k(MJUnQPsCcfJ1dcB^@P+ch?pqK09Z%+AoP3YlW1CbP_5qfwkK_moJMAP%i-37K@`#CmQ(v_93|D@pLjM}3m^mZV&`s|zDhE)TDuA^3`#6i9Y7QDA>N38<GjgO?KaQ390qLr@O<}#5SE`4K^9}Z9GDZN?npr^$9a{_SNl8`*M-ZAZTC)<$AVF$#?$-VDvHp*}#hno$9!vcF!UICpOUE@z*a16@8t>_J-cJl8z#lSpH<9m}<$6$uGkN|;h1hYaSGX++nFxg`fz83HzdUE@3RddBubd;wz<kIlCUiC!Kp_QeHRO6@;;)Dp19q^6XvjK7qz+L}1K6_fqPC;Ej=)t0z4d1OV2Sxn6H3ef=JF8NaL9Z}?LLYq6wmNp~<8bDXC8KjGUt{?9D7l??i##Htl>H?_554G2D>IHEYs3UA8}AyeOLYpN35k<u93g+G%XarJc!L%r4QOjm?iJ{pWP9~62>+S&Ui*kJrxPc|IRg(1LC|jNx9Et1YPn)d`_!&lAB17y)RZun1JRXtwuFV>&D#x*-maNHGB7P4`J>MVd0Agnr4U%6lq!^SOnM03So->f7@2eI<-(hB8-Rh6>e_fz^7R<oQ~FdAfNpH}DMr)3Qr4?4ce-T~TOJT<?61cJl``u4na`npIO&QcK&v!Z-_s+X6_;x@KFL{`F}>0_n}{8I${_xGwBoD7R^O|TTtg8n#s>1M4RMHwwwXGZLueW$lOz?(>APW556A)MOC!qTtSX(+jpP|flr7;&1f4s{aBLfhVd3Nw<;`IRXD%Dfip8kD^)SX3_yluG&DhiSA+x5&hoq1ogo{;#-PFHx6d@E<1R4C+`)LtDD|yLbg3_ne+Xkp)1W)_;kc@qjTnuQMV&B2N`o>4|2c#%9MZQx%nJDASvWqP5YfubrIkgaiJ5?VDqDFTYMS$S9?*@M{Y$qeQVZ8zjdGdb#Z+h2Rec;e>bh%qT+b@-vDEMLJ=hYCyPdYcm6|YAAytt$DS809JquPSY@^N|DGD{{liupRGC^maj#{G)(KidK5(}LZkwt0dbfk~}9gfHxRZMJN-DGh3WyqCD^ebuf{g$<@0zL`hBq3u73KUUolSmzl922c=@U#8BqlqGLv!g*_1<Vo-HEag)~`n4B>Rcu)>e+bwWudxDub|zW3sBnbi3p9z>myf)tBmT(t?>!7FSCiBDl4v~jcn^r}k;nj!J*gBke!~BXt)D9+2X2d`H_E%oj*xCr@^<aj{NdNaL5h%J0yR^!wjh~r!_&Vh9aF>CL$3Jh_)$jT>ouq0K5YJRhCLR5k@=k5f512RN{4(P5ft<T>+cnUIo0NM1^Z`8ZXDQhkT^cz(jB?j9irtkv`(mWF6jhU_<asA#eq&poP%#ZWQIZT=42L;P;a!dkL{ko>ScKk@6(f{MYj^Hq_H*qu0jlv?|TklCGzy5t`KnbO-y(te!1J;(ZM;y6IR;WKXwEqtLReU&<`5v1opOaertsKbq(q~s};_}xuf9JLMfce=!VK{Q+<7^%=eGBGn{IAN1Td#i&IV4yW7J!HFTxT2{J!+jr>)>$HJkC2~c6OW2qcGJi*l6CAKk$tXzuu8#xX6X?>p!kcuw`(8UPHOXla)^`KRLg|d+H^7@tKWObP^SqR7Eg^;K_Ai2kLA*34xp9^yBs=QuGN-#y5q$1askQdhK??v|E`RnQ*-3F9LJ_*6EMIt?IwlEJcPXJO51;HaLAMr!Uu7~0`&l17iEhC(mT2EC(L18|xiOepQ7xLl~+w=z^h3mPY-dFYn>o_1)3mC8yTeg*2Ul3F+DEHK!T%{N9sq@2Y(Ma$r&Q{Ok>95?z`Rni}TR7G<&SY?_6<+6}e@yAU(-!NALy|pLjTKGh{3(-I+_sDq4=z9?Ok{h??g2!RNO={WlYPPhqg;2@zhLtYv$%T#7<%~-RLJK%XT^guPK+UaT99$8uZgl3pWi#PrNXhd_<m;!@!{PD5~-QKXr)S79Fe*yQktnGBQ<5UB@}j}N%IDgg+TQO!cOxI`Y-~Utuddw%?ni+X)&4Vy|?(yU0|i2e3m(U07i3R%iMsoR!(W-iUX$er!?vKLofa>J2M<#{4fzxfxd;cm*!f77>)g@rgx?&kwhwO%EMHCNN8^kR!;2jUt6j)u@w?XR*!>A+&k`FB<K5Sr9Q_)Fk4KHwG+y!6;jwA-qlgBU<cpbgp_t+S2a6JQEdva>u@+nPwR&?GRYF_+f;4m05jqnN?z^x5T1%lSZjspg9@+hDm9eC_7!yswf=jx4<COH#7E@}mo~3ygdGDoL97ALbp_57pHe#~>LG;4@TJyjP#47Q;_?%3cIhdIkDT~bWUjIWl8Q4%!A&zvt11-6O{h<hweOdCsO%WcmDqj6e=fuhAgIl!oc-XFJDTVL0qa1FB7CFJ13S?ulFC?|Wtos1(nbT&&{x=xacpc9My8I=eEo`;@pQt6N|3tDwdbq5&&LBd#%y5#V`KVs%ejxe`2%X==k9b*)t5XJC>8%$>Nvk!yk7=+{Z>Me&S8*c)S%Z6N7Nur$gN7WK5;deaSl=E_pV6szaq^i+VS#Sx9IDmR-cHwIg!ZtK4jPub7L)OX{F$w8#Aa%7JJkhXaHpvb36a197eH;Fvcv%Hibc56x)Ub+nm=|VU3tij~&X9xC?38h?wL<u6uBvnKGcjj<ChXEiegP7{odp;UMjpMz>>uIHTYIy7tqzo?w%l1DfMjY{?clTtJGvJx}C|wON>*-HKXv;;xU&+RU~)1xi#l%8ldlV@70g1uli7dDYfFnxGOa9kml%3V7Q&v^&&>2cQ42bHDA}&_V7BviUa#mG<)VkYB051x$M}bx#M&jMLuQ+XY`*`(qJqq);vaVBa|W8$nd*mLb13ok*jrFDN_UQ`}Y}*y1rKjKk_+=^7A4rDt_*Z@7uZ?^$U>Z{*m2_j|qL58nAf4?fmjC(1ifocTj8uG(^Ys}l8R;js^`l%Rk{>4lQ!BY2kmm;yb9Zksnq){;=07ow-(YC@ZdNYuAd&)F|AB;dY5>VO2*(8pMVV}b;QjJ@ip@|Lm=wXIq8JpFK^uX;W>y>xfU34dFMF8LbdnWB|8YslAniC>rmc*@_yXOkb)x#`lNYh7~HG^Q?eB9Fc*t-(E6#!l~`c~?&Z+0LE9jTEP}GuB*I7alA)rswC17n5KjEu?0q0^8a@2}gi*?tG{-F63G#(g=SItiMvBR?WpHa3ww92<?KIg;m+thGhhLhzH~y{O`S3&-{DkT^2TUE?*pw@^mb-v^|m4=}QFhTYMOx@}|Gj??<MxT;<Y=0JU@afZbQ~O!+-OQ$rjn^nVa@v7GA6vFQn0dByjB=ZRROBA6(VTUO|;EMLgsM4AJc2)P&o(GZpZF2<`wSE&FH)Ed>UU&lQhUx_{NV<<^Z_DVq#trlDiSpUDlBZ~5<&`|htmPgimW+=NE4X61SA6YlNst03}=mt3&z?P!?6~N9>2N0rb9lCXs&Z+WX5cr%*W*ic@@({%k$>^AMqD~w(!N|sBLE@_*Tqjxqgqy!o3D00M?@Y=9|JFpY--DYI<=WwjlA#+Nv&>hJ72zpeezEpLl|^-^XG1Q#&I|h<nLo;dYYa`BaQzr^n}%qdcBA9V<N_R~hi~z<Jtq(+LU-U3;_`4+g|$+d4eB$$wL){@5D)P^5OsLg!<|T?AP)Uu`p-CJ8CMOTlQHf!reXCwq`f3c$+O0g1#9P1G{1{k^+2+gP>;a}<D$Ag;wjcxcwj(ZwPw<6YuYk6EpU|Ph$!`sMPOwA*w$yVL5nRF5_BaT!@Fa>(R09e7d~|kU>~)k3Az(uXoo!ZrY$9HIyF+HfMqLBeEWwdTr|QQO7AF}+2@4Z$x)>|v9b%IvDvx+|CnfFy|MyJrXEHD)*O`?`?N+HNt+;RpmSE~@^B;%|2Chj`OXC?Nsz^9_+NoNza<xf*R;wV0js{dU9VKRjZmK=pOf;?>KZlBF9;=6UW&o7zWq1GA~XXejc=Fp7ani~5t!wE@!`~$ZA%ZfrPVbFYOtht>$X_jH8;4d=>Q4d`p5pTq{d`fr;2p_NbC<2d(oUB@3e>d;*s#(Aut_|;fl(w61d_xAy7U4ky1dO<+x7L<h<uux`_^O@F8162sTAj8YyiFFt*VS``_Ig!<_CVf|QF{sjNIw2ttlLegC#8!v+-wdm;g&(8``%SGCUu0Bw32X*5dnZ6;?NFd^Z<E;(P4!rg+I=>9n6K0FWaghPXevLonZaBqs^c{Ql%JOfF50MFJhv+Ez9I$4XgOAW!Qn*sHa6+^IbhGt_ZMkdK~j%sF;(FZ#R6ypywz5#T<V_dR)ciLZ=c4y^<E-<I@R@(<|dmmysUlKI{z$$U$2YHoO6pED{NPd*Kf$$F@;0;1t>YRbd-ge%K&|pt7U#j60rr+FycA6zb4tIjBfDQg2xrx^|1OnH`DSO~EvA@}$=1KW{>o(^>rXFQ%Cg0VXn&b}G_`{wTd0uXJo21=C+HXet`$vOkqdu&|#-*7;51_;`;pOsF33fKsCoNUrq?l#e8KrnbXK<7akWW`^C9qPh5yOWj&eOE+FEZfaKPRo^J{-%Mi07&EnHzyuTA=G_vq6F7;fJ3QIE+^S1bD=2=2=3KnXSdm)VR}Z5ZzyrH^93}QmPqTS;&GNO8ub&^>ZK=_+dHo(Eg-Jg#hx_Mw)#Lz!x4{=P$Epe6>$A^;C;a>L%p|Sn(CtK|D}bmf_FQ=v$s)E8K+o+#f^cc0H{BPprX*t@C0p&OoKCoM9JaF0=s|p}ytwK_>;zV;m^rFeJwA!&N~fq`?gj@|YPSjg!6R5_;<4u{9iu;>32aN^C?GGJyrNhRSSO=K`5k?2nt-o5Hb+k6oBw$VeLF#;)Whg{|}Ig6?zRdMp@z7HV}2vGZ6x<dDU}?w&ej({?3waX#?;8%0|N!pV4cpN8@l{=2#Zn0(n2254t-AzlHmARinaqL&3c<s6&vI?ZOw*T6$$3#6t`5GV^&00Jj=!tTIKf5;+1AJvCWmkQ)7j8Wb0<Y24aI3K-*v$Q{N@0Q};T3)eX@r&1E*Co#v?)k0ZC5?PN%A8C4q3AWO>LJfG`9gEr`v{2ykn$SNGjP-EEqrC>i9@~!am=`;y}bQD<i~yjB3oCNO&v9>duI7}guY&!fyGa55hcs<mmq<`WjQq`CC*g}GU<rNEDJLL!<A4gxeZX<(2X*VmHz{SQ&P3iPkC>kx*K^T|F7u$V!pi}6guP$st%oH2=*kHW8e*7UPkAy(N(96Gl&qJ<a!C)2A@3;cM#e^0i?ZXoY-`h6d98mVDs-@R$5^hQcks#xgGCW|L)MCF`qT7h&k<K1z0ZNs|D@lSw|AExxOjDD_cY&2P5ah^d7=~TrY#NA1voXx6dH7*@;}p_C)!?7;Ix_a9;&_2<u&RbUL^`+Vnuy6tYoA4E<avS?}j`o)NBetFLC4Y_41q63|rK3(=3~Sx}t+c8Mq!fdo+CiQ1ffIYlydA}AF0_53NIw*IkWs7C1p1T#YUQ+>w}eWsi(OzW-_JzRG((Mt>_2i*^tm79Bs6V}u`sN!A<h4JhHkrbA1j^-bp{50o7S~U5v=oWOeF{4|x9lsHj$6!K)jmKR_WUp^p1>MT9^gwXEnYwY3`COzQTL-&9h>YMI#})tCk0@t?AC!_3*G^a?Pzd1ciS$o0y1er$cNrtFk=F*ZJypXo5khW@)oZ0+YtPtJJdCWLY946J$&_V?0?INrK#Y7(MN+(qJl|Wb_1aAR+;snr8PO}JEeXcn#OMXC{H<{E1c*v7SaT|{amH#H+(2a=HO*BJc*>EPy50<kQo!QUWK4(&wftXsQK{Y+f-Y<oFxV&pu|Mh1P8|)X&_Wf;G&&*SAFG}HunI~rJ;F;_2*a5|_EWFNVK=Y(adhNss61dHzf*4V11LS)J%;!qzaLC8Ta&W}E1_oJ1zrK3seaA}v2VcM)K15R6dsUYIPb_S68d4d;mhc2ypJ(oK8#gd#4TUzKYU{^2i;k}0~$h56woRx2(v%lv7kyQGl<%Vrq;HWlv^{WRGfa#CP9p93igr^6W_Q@^RO{WH3gbr)7aNlF17&}Oj7<k1b(Kqf3Tkm&sJ6u{%}GTVXq?H)7v-#lrW4m1)`zRM0`wZHi-<P5x|-R0T2Ul4=lq!1;e-Zvz#?heXD7u3K?{Y`i^(#+>y|b3Oy-o$_K-7-CrfmJ^_C61l(y|BVq)QLaaf623!<n*hEcJ3vl&!y;&3c%v^J<(TFlQ&ZhN5+T3u(i6zRwL`J0Jir_4LpYbWgocy`Ry5VKtY}O~3epeq$a5r+XljJs>VlRi2S{^m07CF)3;8nAFn}RVLGSy{h99_ZOmj)j|wCOp8`IRba840Jw2CX_{$zxFgMsaup0bEKdAGWrO_$V=e9pz9HdynGCGo9K+ER!xEKq-*OVY<a)?F*)Uf1Mrb;-&s|Wk9N661Ko@OU^uGQWmFwMzjKkHC_kTummMG+x?!JB!+&C7bkmjG`WqR%QlT!CBRiktNY;B9y~Yh!8fM;d|7N_4IAnEA$d_D8OYJ;ef(00fU<@IfeHQ#Pl5S?;gvW|cnMO1)kXO1?!zaGL6XLRkk|z#;<VR8sU25&(r;Z6crTYsYoh}jeRgv~5??@TqXzjnXxoo4i{p1mdA`&^`5-`Y6+Ihz->b0lXJt4HI+F?BD#)J}s4cpQn7a?+{>H#%2Ldj;xqrx;`$i}l0wVt0Tw^naBkt`*%@w)z>m&4#OwgL%s{-9{!%Gv@76@)Pn1gC)Xm+EqEf`C~CxKU$NLts?s3X;>x0aykv;guDJ&GG<Jze&2i;nK272CXT<1%?mR0<tN(SN4LWN%Z;;+4UXbY*~J-4z*Z<wp^+^@3c;mJ@R@PF}SgMj3n=yA6^Aab=H)>JW<(>-3q+!Lb9bPuVflM6*!+j0dYs#$hHspLpR$he|hvI8;WMmMB^DU)VA5g8-Deh!YF(tib%9raNlR^WOGB<?6Ts_)W`|z6Ng90T3#Hj_NpJM_E5nZ-jp-LW8S1&dEHvY%?TFu$bW&VE7e>a}Ni=`X{mQmAsf2Z(+y?3m>ECgUIs?NB2B!%}@Z2S2An6u$CrY2yEbt5gj-$`sWKeFjtmqui9Rxn5+QG@t+s3#+&ouYT5&iUow*ZLnIAx3KpQvVtput8?{=Ju=bqA+AAH%*7C?iq0P38afkDDcX<a6Fn|_FOBh;%5$PQT0A#{stmtE@u7;n3xgQpOXPqI>=dR#u?GW~E@{>&6s}K79^-mTUnlpt(@=r+&_3J32#CB`EfwpE4Z3WK=)=W>AiY~H%s6gQB$~20GY%^aYlo3Y<JCX<n!a$D2N0^PNh<wBF{|@^eQGujtqC@^dvIRHM9tp|Eu1u3hz-4+o%1u5Wa3a!;Bq`ez{bm^Q%0keoi$yH=ude@*Y08-ElWcH3v@iK>T(HSCAf8dzOSriST<FHDeZVJ(#*tHFsldaeH&1Jy2iLk!D1>>Nap><1tw}oS+*$?wy7p8e9~Gc$h-gCQAjG=P1?a#7YlL-)1N#`vd1dSk$~7=|_9-s1Ny+Jo_sn3Ev+4ZY0}M&2=i)bt0GN6SS(C0W2{EDRzT3O!exBcjMXZ~h7VsGRZ!Ij;OY{#Msv_+SdUCH4bQ@>-{vU{wrkR7W>byN<mlT+nF0NWx-r7)oOJOEl=6&(zMB0@LwYkq;^Dx0%b{AcPR?Fz)wmFQx0%`-K@68-G%bO;bvb^ySi7x-9<6)tlgDvfq=f_)l|HKQqE+E4oQvF=OX@IWO6eDtjdOCp6skMs5AfFH$)>=7mK*P*^p?^}Sdg1$#jalK7!;OODk$_-Hy^2@BYHWP(Hg!?2g<O$Okqr+}_K*!vGXpz&eT<<{uOd*#W%I)+aqC(GtVJRBrdJ47IyIGnc_;8ie(4^GweyQS$n)**23!_^tUU<y>phb)tTzITcb>(;FC(euEzlAk0rcS0%JFg>_i!9AN~8tJ#N@!t>j>JZO3>Qra-T>-AjLlaSm=Pk=A!Vw{sv*UvIo0}dcWHHs_s{jAriI?3a+#-LG=t@u`7+f2wYj-wp3I8-`OD6vG~AuHUjj^21Owz-j5p`82~MZtb?KKKVMpN>ez&M66!{R7?CR6$Hjn@(3n?pCF8Eqwu0-AL=C^MM?tT~CIe&yhq9{y%2lKj$yn2^OSPg_e%}L$skV;|yX1UYB~%w#(yq?_GTK|CD@c;~_7&sg+};Zzz|zWsjEBU{ca`4vNLacwzu``6CKRJxq~o_3jXu{gmf#hT=xmEYvJ6S(dy<IplN4xg@X>s}Og3-z#pn;%zMg2sIZhghj`)JCe9N^xl;(^w(U2(X5KiMh!HY~Gekj4xWMdk8f=i01bM$2;wjY8XS*X9CrBNd5K+8me&tYTuqwb(9T{RWoyh|{?u(snG8Y@2&(70Ku%LKH;|5O1P>8Fn~M5Y{_(#I??fqwN2-KIBLh||&9(*Hw{#H&GM!wnJJ6cN?!ZUV7=wBgv@1lZlnm&8Yj^jpnA75{YAz*6+T8?hKT*UW$mwGu0Pa~9lG{C3w?5<b4Id<a<Pu^<6$)@%oDJo5jjRZ94X0nZLPq6FBh50j`-O|sX5NaGY&4e$RvQy}g=s^uGeFJpqnIZ0n0X722GPsI%Yd4M>TX`)h)7MSt}BAlpxw@idAwDW|)E>D)Hw*w6Zy4y3oaSc*Ph|vqcC1Va2Pr!(Xeh|A@5gsZi$-Q0hhOR{+3Q|b@wb!kk^sRugvy6FJXluHDf+R077IQoJy7A3p{sI98INY9w^JdS^rk*W1M4hZ8c~xB8XIlg4mYl_OET>5LI3ZYQTk;RL&vjS`xNg&WbMUw3BoOR4m>$7t6W<Rp4@OgRTe8JSoY|;+@*xO8G|pcFI^oT_k?O7k07bqDw3tOT)^v-ch>Zu7*E@7RR-7$zJ8!_RxV2K<O~S&PI#IfdcjKr`2{I%)>(`*)JBYBxc>Gch@V$s<)v2iIf`d^8URXo`>j|zl=zy@-if#1<{PjiN+gc@3SE0ErbvqC#OEZvBH)Z|w<ZvmTaLgJdkm?>SHf>D@Wg|}2E7LX-PN`QBiVUs<<sarDCHMh|T|Tqy(_jN;fuqj*r|+6Di&fN37)IP^L2nJFz4Jrh#yzkf_Gl75)fO$0Yq^3U(hGO*jDt)Ux-`JoW#THJlwYQ*sKYJ#<lPr-4WymL7MIsi&_C9NX$h<V!xiC#R5{;@0K8xGXSQX<F4x=JA%~@I>>vBZW;4*$l1DUMl)~e1F}gR_U-|<RHXanF@37=US9>6KC?-qloV%2O;R3XPjR$I5!LEsnJZs<2VRZ+ae$H7<<@LI`>MXO0kH##@#rVZ_a3<pv!@q`meq@@JrcsEw<NeDsQ$iakrb(!3FR(%`q~*@|zV*xz<;up!G@iUtC-Y@HwzW2=FG5(kqBYgO^(5+5<^FgQN`4s+@r+*^bW0(1^Q#5-o}G}R2e3N;`7J6x-!&|A;Bg0w>y}{{x@Do^se<fIxIoul(Hc=Ui8f^NZ=*$J#ktU*S&G>j%hR@T!{yZ4l}fjR%R;ImC|3o@PE)JBi}91xuX!*Zv?+)I%}_J|1D>MiCu+JBl{m;_h>!&;XC+X5A&Rq*9fq60-f#y6vl=w#?{xIP>oYh*l}araJO8q>>*G^J__47A;~CjS$lFS$WwtaLLs0mD?Y8GN-_J1|S>U+=;Sko@w2>aIP^6O2Ao(sb7>5pKRub!o@?-MAa)6_bJ}U?P?L-3RJjeHoMra^EimEI2&jL7y`3|~hpIqv=`2W`y%sk1`0~A$CGB}H#u%G{gDm{WeCRiBOgLW^@wUS6t<-s*tWU)ay{?VH^lP2PrnyUs-kv{-K=epO4U_Budb`M2<Zw=VRof9w7me$0B&nGQ;5nV|fgygDpeg;v9IEC3vWWfip-O=u2;<~HyEFnQJnh+_bG#pf^0IQ9S{YQ}+lf2$i;Z-K|()51~JmCMHlxkHdxKvh*15|xeDkDZeL#UO6z7}La{Y5pf+A;y}gLD};!8(9vI@_14h;FJ$5g$J_!7S_INU>_Tww<jqUYm|!9H$|Jw*~VU(b9y)4X6Jmdv-sibvmxPx@kz9L2YOan0XoPDGVq?;*webkI`8}n439cj?}oDk>Hs(yRle}jVbs|YCZNs5dz8W7xj;PY1hQSVaXt~w2RhB1jW)K{UM1DwV_ENZ)P5Qg(&ygfuABn&WvG%`hx%Wr2Qub^Lt3&(O&s0j_Qd8BuMMDS8X7a6?IF@I=!B=CNpZIq4PCNO~wad=dgJ=)abQE!C!%1BACoYRcn5AS(ok1)v{Zva@p~+q?IgdtMj%jm4ebF)a2N*sCd5%(mZwXS$5r6x9l*3WW!}VazN<Bzk5d=*3C^&v%K~G2Zb&aFutwTPyw^0|Lg7_FZaX6{0~ViuI{3!N*`nEa0~(po2X=u6a8TH88WwPtOTU0HGqLQECTtF_;@k9ASQFr`fT~@C7Lcld9oIb5`2aIS{bY+_YBUOGyt}emCx35%#6fw1Mhk!OVrx<580ZNf<*<+Uk|FY0>x5ssIvm5A;xK8kB`jBncdj@bWye;+B4`c<9&jt3aK-ViUL__BIN0ifl)MP&KDj7Fc|+t<~^}~x1CC(7bm*%Fz%|=42|gkk|?w>lvrDD`;?K9H&Lk6ZbrFe77@X)=6o>;Pl#p6V6yJz4ZN@$%3&Aft@M{B{iyvUZH?vd&Sgo007H7z1-t6*d(3MrJ05q|VG&m1VoBFld?nd;thWhxGC&WOgS~e)o3~hS7U6!o84mWMTfXzlXQr`$EfWegM@U`C6oy1I<bZbHa@u6uuWRi}I^6oxHJ8ony-I>TlR=b{jXq#<0x_*MpppncFuTL($py~bC~Ca;)pda4Y6>tC3T9umRQ5vU&lJocHPG%fK&Bm|R}ESRW5q_kiT;8L-hz?os+628B?T`4jT^Od4$Z1`uT|BqkL)_|bNxzEzBR#>xJSaZDRwC8m^Mu<KCIL|cE%Ndi1syzUGUNAJLAJA<fY{L6!z@K(xwD`7vE@x;5+`z=UZbnA+K*G1%_$y-822~VMC%JE)J=nv_<L5h^Vq)Pmok&8M6wHiJVzeQ7)yoFRGaUTMz`4;xcwdX@MF2dk;QgTR*Cd9r42}^B4lS(vwhrn5BR{J^a<YkT1Eq#Zt%E*Hp$}Hw^9}oceR05>0~+l%35QQE~%MKE_aZDj<lN_M}4#hY>K0zXV)*WO}k5ng#Hm>98aFA}k};VN*~-Fk`naGwdn^M>AhWbb71L7VwHVdj2JL84QyEs|3_}Np1$mJKz_WWDjEqr>twH_aPdUYMsvfy9J-f3N2qZ<g#Mjx~ik$sFocXfPh~VixKMS6oLr2CCH~I8KAi=h-e}D*$_bsT^hc73m60i+AE+?Fw%&^;d=l0L2};rG{ay&;&e=xGx<uRhLHzPk7YuWh1XEMg%0WeaJLZ&UHzS%en4_1B??o!{HvG?Hm{}x`uZ!KqTG3=YUz%hS7|W0P&a>oRzXk^_+Nn4m&n(f+X);gND>gN-g$8MoFPXw39I-js+WQ2vM{$KZHud|tSBDzGirn`>s6@4LOA(6a#McS8EyT##Z)}vQM`;M>1IXm55j$J^(ngOLkd5{CWJ>akZ_y?RV;7(TSkiiN;2|79Ut#G?B`7?&ljY4aOMK%ZjY&dbI+koqZOE8)c;TTiBOUY#&H`t&8)7Y;HcdqGj)du$G+m5W+}GK1ahp@)7s#r%DDkz1}_z{?m@hx;M~1Z3*(ym#fIN3dve@Yv;avmEU%r5_7&e$IBQUgMiubHp7V3xPO_=f2$a9I{Oc)bJ!oQTUcrQt4c4X58OQOelWIFaQr0sH08Qg@^NGc3az@w(MLg3{o}MBg$yifQ<S<lCpa+;>CxB*^N<)zyyS@Si9+%9xkgyhm6~h~=4ilL(z7k?Zg9f@EVjy;9E7zEd&QDi3C{4f)UAU}%*k0tT4O|13zR9-}r3N5nV8!5q$75f-5-c8&e~RSxO}4k%>J_GOGqpFl&M=MMf*YnmeM4H(oS25&<<6NbdMftv;V~PewLIkcSUtbj&-T7krw^~=Gu8d$8F`JQw?^WuaIc7hi<++-*=jbi79PlIK*I#XFX<xybZ=BbV-{cukbc10{a!gZeX{JdBSrZY@V5*s88_y)vU1=Q+g!elj@Tbw`kNnH-v3-g4<UVF<d7|^$hm%<o^s~{+}1$dkOys8xC_(Tz=Yq%0!?YS-$Dp5tJ6aJ!E$1seVZa=ZmUZASCoxT#1cvY5Sa=nz>A$sgO@`R8S6~fL6r%vz<)$QPzRwR%+O#W`!d}D63e#vG9jcBNLX60lGUX3PStAK&3GfE85Mb+`?=1}Q^C9Y23$OKhTt1o*iJ(U`xb5&!m>{zcRe3dgvmkF6X<oK?NGG{vI17N;N<y6&T|K;$FSlIaOd=IH|ufJUlB6fy3Z5d3C-HMl<v*uf#tKvc47=9MQI5B_J43*{81MSP0N8oO|kLv0nsP9q)_WNu?kmy&$Z^YU%WemX>rpeRA=lfZ;5v>Kp{aJwX0udDQOV-DM86GLJBu?2D_R-TwvNH19l)vz>`W|Mzx3)2@0v;h7S6te#rFmSou0;Y=iA26ZYa@%qRu3*FrOAkSQ`)phz-t+J81~3KyEHigb2turJ3e4fCprl$P*$Za(KevsMk5B6X&g{_*^gnq?rY^Ep%fI8B4{a4ztpD1Izb1+49FAtEGS{`;;Zg=UsE-*GwW$L*Nh^>}IAq$lwHsUo*jpL5eCE4$zhnosxTCkR)NH^+j8@xrU6h9|BQS6y=S<srJF9r;qfdj--nFdCXW$)6=b2REMf2o|7l!$FpUvkcgV=~PDT@#Chqd^A?d=4%1y*HC6I!D<6coTHHx05YJH<?|3GG9<tgTzSjz3T47>X~FPZB^^wi17&!k9;g|%)KvjpK^}B`x_8o)C!O>?`T0m826{|ZOojF~Jv=eKWrb@3fN-Jh@6+I9Hm7vR7e;98fD}&ZQ{m5~@t5vpUc`M(3h+`U`mhjcO^HDdt^*Ksx!@$4npw6!L5a?wA%Phq%!=nmc5x&AcQn?mEUY(~_5bpTrHaOc_WBREW>N}KF=Q%@_A5!#3_mZ%s|*hJ9<HQ`l{@n-5C{-#K&2Qm(Th{5gaZkL+#=NS4RVjIiq(!@yn+aeO$!a$*dNr!+T{=9Wl{$e&;5X=e&+eDUEawl$Uj3MTQy~ePxb9sXfI2HE6LCv$yQ}sJLiL;fhb|XJ2=-hQZ6M;*%U<%{p_snSI`4hmQ}xA=x38=V@>mV@G0q0H}h`ZmJjp|#q<EJ_2B|8hAFIHkoi!x-%W~>APFA?c!12f5FiDt8N3TcBt7YMNV!oe;n1^^3|$T#*1(`j#@(0^D#KKU8+!rE#;X-+sjs!YDBYCl72+0aP>t`3^_WaXU7?n|Vvz^urIIMEtC)}<T&ix)rjAr<=VHsDfbb!DhEsaj)<15dJ|d&#p&rLYfPw$y_xK*4t}m`!wiGquJcGJA!+jwGWV^qF#dJ$eV^gyRG#re9Vak=#dh&s~UXYJ=7ytFR?fcBlo#4!KPH_df4qb)Y8ajh;48{Y+v+=<=hoTHU3Y%zo4Vye7neIUm1lmcnKw62+X#kBN*?_gp&?kxj_(cogVMz6>UUKW3u6XtNhh8(cm@($`Op!MU?sJ*i9n2-d0amJ^GrB<!ur4L13vq#k(*)Kn&``IY9EI*Q`7sn$G<W#b(MJkM{kS`8{z8Pd6}+{THaGn@Tnf{IQJ_qt7enywIKcyRIO82n2WXKha0}joJvP5@24EsVJ4kR3ouCe#|I4m#M_GQcRt6oOwx&GZ2F3~A(nqzhVnA&qure<M!j#<(p^5TxZ0gX@ACAQL!zWVU>%wrg%b~F^@Dc{d=Zi_GQ|gOg1jMX8#_{HG1j&=<Qa%97iFgM;CtZ2uPAjz2*eVhl*0Di`k#7HHW9PAe?{Q{o-@KH7c{buDadI3>@ve0AlW;X$P*AVK-;(j;2)pt(UwEJ_m09tno&pt3emIU@1RHZYJn{}r7*`wE1VD1^8EMZvc9$hQ4e1pc)v2q-C~&I|CS3C{HppgNh#-r@h#7>U3gY;*Df_XZEPgMskEm>DBGd#Oo3jS|+yZbCn(!7B==ct$Ofk{ijN$79_hp9mIm6ws_bv=CSYRa=#3yTXIvE#G>knqW=V86Nn_b@>b6d)~9vXEhKoGef+~qj%1T8B?ApzoM$gr8bw%nN0{GmbU<b_i|8lWrfD|%8S;AZO%Y?I><(<uWASDm9H0||F?UPDB|kQ;TV=d`}!XAB=SA$pXeW-;?F?ghcV-O!*D=$iHRxPZ~jjsU$OnY#TfY_ggLgR`<l;%fqliHqUcwG5h&xHAP6?y9c$t!=|l8vy(yI^xf;BytGO!mfm!Z%y8hM8!V*i9DXpkpP)a(aP=xDAq9JZB95gUX2O|Ua@V~sv=V(P=18;oIn#Fo<z3^dhJr@;tr>5adN3vr`Ih(g=_IDY)u%CNyNBbPkL3EpNn443e!oS8OB8rm-0|_%RYLd=%{lvdZ=l0MUx|HCo>9%=|bM3vA|GgGAkb@9!Wj*B}riFFJhphw;Ql6@=$)LhIi^ov5K-_!iYqb+3QM`{7+$nyWU8MDXqW2Ji2<_m4L3sikwInUiY0;9gFB0d={2;ESffbMz=LyrW%il3|D6r-FkUstWHU5+*DVj@N)$|%rj8}HisV?`N}DIPe&|_;)g|!N*oZI7JH~9QC*^D1rwkUWN-{&SA4Ug#YwQNNG_n6Vwh?vs7sn|7Q~!LKPiF);EVzXz_5YC{aJ6<ndsOL<pcd&B(hA>d)@!w|Nf%3Q0T@rtPl}=(lorqQ(fp(h4>4xR&qW$4@K?C$?!&FvSejBJ*F)1au08kZ$LkqHO5Gt-vC5uFOu{W6~V7B9;c~QdM8fc>lrVW!@BI{@Ve;+5{4ukcY8q@SJi?`(A|5X<l`GtIn1N8g5NkE8HbutlZri`JMC=^Hm*5yR>4l&|AApwt>N`ttYdW7Wwm9&$eCzRAFQMviE-S%!us2Q>euV}Bc+VNbN3ZJ7()PJd%l6tVYP!8`pmMijlVX+ZU5P+IVV9GTez|0bl*~E8D)xZ)0x8#F+)yQX4pcfC^W|05^yR{Z$INeH#iVq0%9Zv8>3HmyzUn5@VcB0<BujbUgBZcq1Hw1%^k|SFk!kytoYfXMmT#`R0-D5HszmQfs!(EI3KfkM5zJzAHY<PTvUWc21^$i7e;6-w@y2B*y`6bVp2H#(+&cx)@vQ7X^K?dgHf{{H9XK`&`GP)$D9s@rbLz!z<9#&aQE8+u~wTBSTG`Te*u0K;01*p!Av%aA#0XcyY^G|nBVcB@}~?<{4Kc1YcPpxkmTlXCuB8(CjFB$*0a@0lbPns#PIJ*s5(xRP1%TdJCPsb5Z>?J1gm10R_kB0!}pnQ{Yoj0x$nM9gDZL?9{w-uBAbHhxY0kAasN*qH$du6mS+(Hs4sC&w)&c}%AK#(BI+Q7y62t0U2snh1TcNGdC=Jo2_?OK+qxLN5{b7O(kP*mR!##lg&ZuFr;ga^mV{bjP<EB2!sap?b=5WPFaG282wFCs3iWDl0~z6Rvt%Js&C7__JbEHtg16bG5aS8a+daWoGWe^i+o+X}Kv~D|*@FS6NL5vF1?sOw%NZs<#+5V!&=?cNq&Za{Q{0fm0X9iNZ_I?-Eu^~j8T-XUjl5P)%N658QS1zb$)JK;0B3|ez0$TK4vepaQ;5j%IJwyrLJ?fS#8ok1TOe<1erp>X-OG$MI>7rY4MY<e+1k?XN|<=@bSmEw6!?Ecx|eDLeE-xK&$`;c&YJn(DdRW@6AJ9_k1L27u58>7atJ&+YC`k-CO>#_5;Z0NvG+wARE#N+kMq=e<s){!u9C<v2d4ojtzQ=>SRx_N^rPK@ldJswDVGqh?e2k4IhVhtezKkx0?R+HXzvY{Nq03OFOs2Lr=kwmkOW}WADNS2Ck~Hy{w>bljNaVe?NB;7OL>)>Vx9oz^Ztq<paYr-y?;LF{rWx2@0aett)O_Irkn#qJfiW20B@4MzKWywFFy9IltlHW(@XKQD9o&L>v}&@<~ll4d>)}+X0g2lanh@Y<aUuDfz4&I`$b1w<e_D62t5O_1rsB8Bs~)<-3ZV>om3>Ta^97s=rOuk#;OOM%&yTo0Wvo-8)6R@5w~MfAXl)e6GmPPbLo9mDCWH(8+EA~&@B|j$k8egPi>^Kk1`in_c|kDBGybwjMuOT&WXhFH)7P8T-Xr4q0zy^SHRqxITf=}9+SgzRRkXtet@so+K9p93SLqA+X6x<aHm$b*lWc^3sma>2?gEauGu9{E@9KbmC;#&+q{-je5a@`a!yD{IadvK*5K>C%=x$PkyyL<%jN1^-TJQ15QAo*&GrCI2s46A!z#&O11U6a5i$ei^MBqDN_h$pbs#LHgZw<omk&CbbEJPs@#j}^+p-umIQ&h@(-(-nd;O^&0$-i(kxH~9OZI48tP%n@Z$iMYp4}OZk;b#HaUQ)oupmfqUw77C>1M?)JqyFg%ou*qn%#N}mPob$(HNwlZGfw;DQ0GbgmkmS7~G@#jY|wvl$#L1Rw;)tcFC@F;PH2$BJHLTTTYZl;NuMORlXK+yZu!RbysW);d!>Bswb|OwH$#AVzQ&K@@wFs(iO1ZhY@<_Qe8^lPia&2Kjv?KqDS$7>`<aTZA1G-n{24eW*PjHB}hpFo>flo@%#!B`2=lKZ!s()Jvn0?Q#9J9a#lpw*F#IMH@PYXZ+R)z2eYu>k}YuV<A81nz_~zy#HL;_ot{Xq?xRglu)N{gF$Au^2@S}bJVi*d9tw`?9S@M&sCWru!k*!Zee6oWiT>%N8$<I_Q7;+qRaO_+inssJF9<DOM2nsS){*|cSiSq@gOOQ@!7Nh)nI?O3j_bF4`#XSBvulnRc(|?J#ciA6ZPn8@zmExXDm=(3go9ci#2ED<Uyzrz9UL4P_r<Gs*BfUgNki#>)ZTq9T3JIw^k9kbeKetX8*@5#stE3Xc3w@4kij#dmYdZQQMR&50PFQKhJoNpS=U!M5T<zMgS&(oS5Vga3(nk{<M^N6hrfUGcVh06Lv<S1vfg3juH_jfO{j5lmwO8G%3AxItw`7Lc%)565avO89{vorH0DsG<|A{E1N!vvTK9n6{E~fTm@9V0kQvAiw80V-BH>~v+LrvBt6y`05K7BxQIX=SGu3xTEa+;m`K>BpepUh@YWbc*5q<q@n%2m?z!r~Xb$ju8s<FL;!mGb#O%_-{Rmnyx1ZkRBhkFT4QNJ#O5ve@01R<AK{hbP`Wj#ySh`xZ`S%*MEb0V7p$1%MN)b;M2?q3UjD_N2WGOGj(n<Q&Xg`#I#PQ?*0B4DdQa(*{n%1VN@bM9~o`pm<fGlfOq(2T_~O(ueHZ#s1`mvP-$V(G~Yiy5ftjk$0T?4S(E46Vhd-1BIe;eWw>5VmlV9R*osa8J-H)3R}-3{F47vw&bq^(@mksq#q)r845{s_6AyCy0ppEUB_d^Bgx+I#*Y=aXj{Nyg__h*A?HZ_^)kB6%?dYZusu^XR*2h>KxSAZLciUr6`vmRv3C9g8gj{jR8p64XfUOAX7Y*&qMhr8@jyxk0oPWvb9x`tg(`VT{VZ2y(U)+G#jjBB%hhTFT@z4;xNK`#2#UoEzk*pZ)4kEurgyN3Qm`VN=ZfbWj<+870)o8rgFtfVQg4V`e{CLq1w;+#_0C2;oQ{xjG}OE-Su{)d~cEgG#i1G?RH{(R|TdqQtIFA*6LjyIUZNRXM1Na;y&C#aj{?BowQXdZ&ZQXq1+MJPa$c697H_fJu>vm;oSa6ifGiEuWGeKm|Y626)Y8U2?!{PbDBoWM53Bm6BU`Z-X(kZf=z}ig00`LkclLde$)I91?r?w2cZe-Du*e(g<ehl!Vk-At!1~81NId&%`k%Tbx|8LZZIcVyp_fk(RmUPnl5Y&@)4*e%S`CtN@6vGz6#gR7f~Rvw<b0u9#sYxjL1$jakV}4sf7l+pk8GPyM{Q5_)OmDunH=L!66W%Ado9fh;++BsPN!97$zNA|I3-0w4^lYz?NjRS~K_<D%}dax<*G_`7`ioz3||Q$0!KgjspMx1t1fi;D0Szv30n(FJdZVtlut`)W8H@-*q6)Ti1Hk4K@@;j#q}?T{X#D{ZlCi1q9r-B?9#7BNxAM_{Ly(J>iIw6<;Y+RM!LQpd6^4<g-uHI&oQ=_oOO>wHmlDx<PtRP3xBKs?Nn}$}*ITirkPYX!wRJ<Cte1<aHZf_0Ej1U+5oa$~Ed#HIl*jJb5*Qbv+H2B&f_nJB=)8B`5!aBKNT8|CF_y(EL~w5=7pTn_#3>I<-W)3zfkTzYLfWLE5(L4nO&r?K8-eClE$+C=_je#-wdv2BdyKI}5lwYm*>=7DC93?rZ2N$+%%&**YS%-An<Fp_DnJV<d;8cK{~;!4V8Da9VKLL~TyNWqx%gwA)_r2?mnBBDJFPC}@cfMn8z%URZ7R^`7Pup*N3-8rg96@7iICtL(SazpYEe8eEC4x>6G4@_g<oe#QS?rL1LeJKq9B+M(y01{wy3@XdRN6pj$x<M{L#^VL_*yjBcu_&*@r45|1<I<fPJwbAAHPK{&MCfpA1!S&M6ZgU&vzb8@yeqve?EB<#`3}#UF3CAOguoXfa^z}v^{f6$}lsB#gX%bxJ%2yK7(B*Y>Bz*{c1@I7XQ3F;Fs1HiD-+fx*2ooC90_7*ZQ2wwJ&dFlvG}Kq8@WH8WGQ~Tmf)EVDX$T%;)VoupDBgKqSpK{NFJVif39CNypxH@;53MVub@)%K!VpM+-JBu9bbLHiT=5QzGPcIrG0Lvpxf?8PElSQjSYHJ0-ng+r@Wb(14a2RH`BW$2I+)cl2l$|xeySkcdZ^X2D{Nx!*0v?zi|E&lVzeD(o>7ds@Tuk-Wwxy0*c&%*Hj_(+aT9u+NNw+Bl&zU{T>#`013SA!R8%hX@Q^Cwh0rDNf;sJEX5A*4s1|#daGy#s_V}YWZ5Qw9p4>Ev7X1g*JjxJ*{z`Cs?bW&5IlNn7SDRZ~d&3v+(sakrKF2EFb*&j{XwB=lo9+kY_0o!Ar49`j=sY`qEHUF5P=tXp1H!E6iNg}}p_T*7LS2PE<z{3t9iovPYv|<kCWV0i8ZDT{uC0MNQh?jaThLnWl)%d^J|#+~a;U^f5y8H#V$z<M=pCdFf0U9&4%s4;FqX4%#ONG2Og)k57(!3<xMc}z-t2S5@k%{_vVDHX$OJ7Ya*1wxRO%6Pm#MptN9zyAo$*xQ^}9jl##ACVL?CSyDX5Ay?}cgLVR*)4-*p@{zUJu)T07}<Nt$Qv+Z4X9;ciIScdv^%hG~L9!~LmRRrK?@0CwxDn7A0__Lt^w5}~Y%5<g{n`Uta(L%%ajQM<+qFwkBgpaZapOxInjB>_ODiRIYDCJx6q?U`BTb`4PYPW4}~lT5wgjeA6TMy61=Xal&VgoONgjV_fhWs1B0>h{ioakhoV{c5o9#B$k<Jz|ZS-C!J#gZkDquS<D#zmqihu5=CWsHvx-F1JGMGQdbVYKwe%9Dll9WZ=CbDD-nt&uP*;l*2B)-)m3JyBIDX#Z=t<BtXT~#i3K}(xt|rmsC-`6pOZ%DB%Au1Cq9J)ckL4gd3LIBB6mOmpNTtG9fB1Uo{2sh!;ZfE=c!ao<kaQ7~>Li0whz~Q7Re|?~y-ORo=Mt6~at9_aq`9r310#w!|?aS0h6D)ZO^o`s518>ofja;Kd(5SDpj{9+jC)>co>&(lHG~tSwVA)B*gFeXNFLgK-ippC=nr5o(krrsO3DmEex?C3Fp`nm^W*-)P@Fu2NSp4m@kX1ESBxsZR|~H?!AbPHW4N$ra(E&Z-d<RNh-%a-)ma66Oq+<R~67hDl$e0vGPLV89wP4oOt_rU-)(unPm^G8VOCyv+JOsYHG03tF-st=0EYs-P2Dj}AZtp*aY_l*IHhW9M7F=qO@LIHB~6k#1-0_~f$3d0{*hms)<QR|8jtbHv?6Z;V=ozUt!#?~yd2xbHyyViX~bH7mc(;WLp%>P0a=@rV6ld0%CNvyKobCDmTs8GQF?EK6QX-^s7>;9iU?dD-vqg8J3NSTYNxFKu-o^bx<&LniPLafj63z}&G76^#X3EVOPz_HnNwWHlDL_=9viw^F}2lJ<y1rvUqpm5whccc57wIZcM+d8*wjnIVu<K6yXaJwP(RL00WK_)Lc9^E9RMBEEF2^f#=f`1je{)dJ}Pbd&1*K=3|@0XE8PDIgd}@VQH%?Y4dnq9($nFL6ZmK*stl@`trOtc}1qm`2OZnPMh_4?}p<n8zpoAn1f*ET0&)0)h!d@Z(x0t7V%wd=imsAj9jw%p(y3?N2U;!`hH0=4Fs01dQ58vna+AKB@3IerW$6z6ggdwPlHbd1T#^#>Swqjwb<FBj1)PEmGX$8XJA_!S!Q~RQ7B)=Vq@y&m4B=-d%W@%Z{79O9Ug|%izX_@MBXMIj`5vZ3<e3`x_gqw{HBz4z{{y>M~y)o+|W*CkXyp@ZYT=;v1dp3dyNuKC*F!VU8LY7%*8$CA=b92w-#;n)BMGHd@&J2W0<xb4fsr9Uo0TZ3k?rAFYh8RJd=Y)+#0eUGH5{H5&U`6P7wDtf2Ip3#Yb6B4I6z8M`u31dLAKJz3IC?rmWzt(2}@m)SukDD1UOTk4qYtL#^&IU+pK=FAJL!B%={bal>o8ctBym&OC5$a&J_;6_eEF+uF^VO*Q))d#D^ztQm?+zZj2l7`vb4`lN#lwCVljYIqz&<9zA)n=<(e0Fj#tGCV2)ETXx0P5@YGXQ@{kX&vy3BTWA?+p!eUT}bc&BTT1&@lHHiHHs^6XzMcN>a$8<@l14Rm}I3iD#jlp#)zbVF~e%zv`I7_M;!h``yRK5G>|d($vZIQ+_Tt`>1ej(r7#~koSn)seblc&h>u8e6Za|^66dWwh(AK-C{*CsXy6zzLQ!eE-u?yRlXqWnF@@en0_fhx9%RgqKIfJw<4b1qO6GF$X$&0<@DoUF)o|LtzjwYN{IrRW-bQPE>U#5Q}Kvc$vvVFTzoYpV~U)>#Jzzp6bc>Vp)T$K1k`n`dLdKd$_t${g-v!GztkW*l2G(UBV1T-2lM+BU8!tTp`k@U2r<0xR2cGvEOCjopl;kiQq4%dB@r#v*?DIN-%qW$S9Br35s}b*{!xmRIST~<)ic2!k%p1+tjy6x2<E{+<&opT$b3@d9Q&XdH$>*KIVqslZR`P}vGhJXwvZDiN9harjg{^MU%9Wlqnz~CK3<F>#9x3;C$L4i6p*@J8m@MkR0IPYm!pv_T%bltivdLAME8FZS*-GUJb-wXfSK($z~E%m@@W=LvT(?qD_aItDWLz4WTgN2eF)8rLDeEiZ2p6rsgM`IqaILCJ8_?OGPsH~7y=t@t*}SIc{xGfusvZqT^aHv>N5f?rpg*d(GKVW`lr)xWFqsZEwWsa9=Pw_vg}8`yi-XG9CE$t*N3qG3tNr#H<z}9`D4l2a%k(qoHlfRT_W(%nE08JUNNGwb>NNeV_CIY^CcSssRpgBlLr<J&uEt|uT7{0g?cH+6<nr48mr@PH~@*z^b78YMxM45yII6TBG<PfS11l$7M9J1s440~KT^Fc#*Gtl7gi#wQg);MQQn5c)^NU+#wjZN0wZ53!UCH4meO&!yrQDhBD;W3(ZZcNhnte8zRk>6VnC#;aN6z#y?UROgtQLS%baqY_~FcX4UEnSz2$ARASj@7Rw$^{TdD6%<i8jfQ?yI5S8k&-DuoZ{G&OPUOD0TZIjQ0=&k1vd)Ya%HDuI#Th%ue*q5=<0r5$ocj~_gIS&FN9Kr~ahk;8y0sG;z7+2Lsoq$&jdkf+gPi4=TR%t2?G6#j|0rVGHon)7|1J-$>``9kDCoemr|tYWN$bUJJkBYi)M+?tQ(0uJtto%U%u;QNTQ7v_*CAxHI6Q!QZp1fX>;$89a_jp9`YgO90`8czIcW8s_5`ldj=^BCZ;oKWet#?zsXR`DIC5m;8O1-V{0x1IP$8r$S*S_SdFd--vlg^uG-nFnce9FnYGl+9~Ai02{{xq85`$Rk^82Rl51uI$nnP3vNsIE+k^tqmX9ruuQEU$KHZq@Sh27G0X}C&v?;kZTCJv4@I-076Qeoc)73P3MtYw5NfF!U(u}!t=OCF9>b3Dag9wP|5Xr((uM%>yua(Iog5MU-JhpTq{*%vi5Aq0tGSiRRbd+Fs5M+%z}$c!$bq><W=|72T8J0d(#F|$p!L3LR7M6U^q=0VmOg5L@NU6B%<|AlNA5%%^t+t1z3V!o6Y|ir~;i}7B13O3p+IcVY9u<W^+d_;GNm*ZK8L^l&w+ec%8>{mpHeCT+^$bo@He^spK(J1G<dzUOrnxKX35P({GO>xEjjUdtu8CG?E*0;hLM8fbiu#Rt$Z0Af9uT9{P&YJ#$l72#IZb{|51*MKdK7cU6m;4EYU!e-@2ZpMVZ8+j+oZX$aNwdamP(j69O>sAxKxFx6SMONYfn5X)b>k>m(O2*<+}YEz2*`FKp)rt1tLI7*<gEKL?RFYT6iOc$9>F8mV%=?Xm~rnE4uLJdjY0*xf5rz9vGvDnL2<@F}c)hu^?=a(I~tb0^L!AMaiPtZ)xb^nn;I}b)tIbr(CHgMhTH$Ctl8>jES?J)a#dbsWId&jG++d4feq}dZQOL=N`E=;?~tw%~4213*L@ipkNcsqZ8sz|W21(8QOc3qiz{In5|tlnH(n;oTF#f98Is0XjsJz|9L5vMs4;L$n?yqqOSOH+F}zGHK~;Q*PBV_lFG?fn<OMtTr~-f~?$N(aoFs|E=x@5mX_zQ^IDR~IZwheYum8_8bZle;iN3D@C6fKmoqAirmVSgbP_#a_U6cyP_>rxE0HiN*yr>i`j<6BZ;!;0i-sj=*3XFze>Y%Re)z@LJ<%(8btH1FAd?=93T5l^r`(qiwC5e{1tUp)TMIGMx1r)toa$6=Jjnd4V$<!Db9+W+*Rp0mqECd`q;>ECnB9Ydgxf4B5_VcKvYhhJ^qUv1w20Zr96wh)~X&=Z2Skn5jCd1av-02P)$WR5MUdT2`p(m2^T&^rRxFY}r<7vJBj9C({W6_D9Oot3CXyC&Zt+^7f_jGW+i+E`v9mgRvC*Z4gmQBBmJ9SF_Ysa2Kr9@)>{)@C|@!!g8<nf_T?*YlSD;C}fC$zGDKAy#?{+RAK1g_<Z2!Lv^4mdvfpNn*Qq+;{$O@Bf~dYo*+POfS7F}2Hx_w;Vu^V<}orwAkW^qZAAOh6mdh~BoCr3T9iZAiyc(FPw~K-yxilQ!eqUZHJSP{$AJLzZbw&CKV@s4N8;RJ_EDomwP)4b(KXY{$Y{=`g~MPsFnK&&waWl*jMuFwwjbT)XA1(9SOq`G&Nkmi3-QcPa>h~)Hz&vCT1~3i9s7y3Gb}z;+hrBZdNCw=F|f<qf3s30zFEH>1@J=%{m82l6Tsdx&6{^<&BS0YC^t?c0TBXD@y%Zr2ElMg;U~WgWTsr8m|7k12UsRD9@sIj8jLYti)-<Be@e_|7t0!M%Z0y9hGlZdr2CNNVWkV=<@n&@x~4rrI&seAxw~oTg>4CjJLG<0g;<Rzih~U0TdXpAEannv)h$D^aJdhcE{`#T&CRNf7M=LB%&FsQ_KGJR2IO*ZSjr)j$#zx6P*sW$ClC#!2lapqN9HFZ0>vDyjbIsw_Pdk^<RvWAfH$pB!-MK(I-_x~!sQF_e<LJ?0LK4hPpuS#y5>2v4&`bAw}B+qYQPEJ%GhCsj>=9F0;eHlfU(u6z}t*ifx#D}l)Y(4RLKI~e@nWDY<70*VrS2kpU_Cvgnw!MWt88B{u{kPqAwWJg`0NSpn;86eYaNpAXR4?%0_-IX_8#eL;y?80zmFIc?w5^aAm2H(R*)+#zqtlta+k_hvJbW0_0GfQ(3G#XAZ%9mqMQX??4y}mtK3iCzi#!qFW1mtJg!-0L0yJ_vNslq!hta;*&F#?}V40MV<boQAC1{s>b%WO1*H~Mmb09xs1h)SlVqBDu!^70r>}4aT)T<cR_=+AKPV<g0?d1JPNq<Zfk&em!Y%KsKq<^;L~Dg!Jr*Sj5OIaP$aKSh>hiV?TmwI?S`9XfwAxlhW@!qV`IYs9p4pk0#*0%4_0g$-an(_hOIcRx1Da0g8d(ICZJ9cKS_QQgxTN(dcaFbps|5_3SonW!1y^M-ZDY1Bp@`?LcsyMgm{Bu!!Wy7s<u4h&9H9s)<v~Nicf03IC4mmt}Do9Rv|>(b!VU=cG~QGtRhO-+XZKtw8@;WdvvKVT77f$N2!wBUT<W_AYENy87Dh0=!c2>z526aI0lDMRkn=?IF~Ht((plRK>Zjf2oH%n=Cl^j+coIROKq+n;BQKY=%p;B)NIRA*o;N78ZIoO6;&tCKVL|+KzA#IG97$X`HgD0Q*woq-4*l}0}x)y4l?&cXoIL)B-QLhyuT3?QZS<3%8!dB2d@auVCS5yAIhaDP|a&&0F-D_VEWJChAl`CzWwlkCtA>!zIeUe%SwQT7D=bWx||zV8>v-4ju8S})>o`)StI8H%Ls_m-z`(PB;^L@6gnP?gQ0w&UHFKbCAxVqBWs~68^$Cwd{;#K81pO;ESXA3idXmJyJf5y&fWy7LB!$@ZHIt8xIs_ByqjpW38yxPcFOe)Ecc(C1p9da$u!*{rPI2GG!x<3A`47BjKKp2sE0$|Pe__4CCNLepcsU)iVrHn=4fS3JDuA;K_m4FMPnPuN3Rl=A;BitRI-1~MAW7VqE~72z-bQI!i_<DE@JpIpLB|xIL~Be_Fm&`7dfMXM6K|1<v7ZYiNlW(N$^VwlU54!5#wy1R&JKT-~w<UZCP0KU2ea?ejl<@ajQuDF1$ga1&<D#aEi8wsaFZm%qSrAy#_Xr1yHDX)#Ih0MM=lcK&zlYJ8~KUD!K$i4>1z4gV)@x^8SUdr~SvJrenjy8-%yjN6pvqRK%H+VI&UD9mTF0qys{2nn=yc7`WZDhndrf!#iU~jY0H9w)<i$pB}egoqoXkbI9Z+)>nn~Ef9bhWb`2V`l0zWOvjIHnOzivaa`o=nX3CC2iAmA$({^I!`AJqijs%-X-yJC64`v#1pML@DQOCilA0%jZlW47hUy|K4aHP-nfxU=+`S8yxN*kQ8ZXi{VnE@?dlkt42(FI2uP)xpo4a!ofQgW3Rr7BF3kN=qW*3B|tEeh$H!_AqdXh7%O(=p@A}>)-vO&K`vqfrG40ioO2>}h$_pb2)n}{EqG*+u{smddf1!(zj*CqC@NUA!ny}YKf<SLd#k)T~7X{En0FVK%4+^l2PECoS(lNNEX7Is3eV%0HAR6RAn6dq2CSQY~Qv=ImCqLvnghcY6~zjb>25)H%g;)wZ7W<gp-wXR`RmD>HPfb#NK$jeeEA7Xs2#-OMYttsET*Ib^pE0m2!!@af2FWCe_3Isbbm<qrG*3Y6Fq+V1Xq8@a@N>dOf2AyWh3jC(W7u-LDADMY*h`v3VsUb1~e<Go_OvJ*qF6p#}fcIUvkQb%aY1(A~Uc96|w?r-MuEPM6-mj_OZ8v2_A!k&yy3q}_BVJ$B+TIrH*I_VfpBR@V32Co@;34X^rb~DH{4RmLB_uqX>8@EPn|h@5qpu5_R}Z@wus~Y`e8l4Bc5Q?HxoZWHrn!Dl?n(BX0)FoM4?hMbkd;!cB^y;;#Q-Z0by=fNEJra^vKALBALg%)Iz_zKX)R5KcXL`+8&Tt!Q^jCbXvAL%^cIn!P{iP!n_d^Lmn6e@O#;V<-(7=1d@dMvc-(v**xCo>_SStg5G743kXaUm@*^ym_9v0lZnWwNK2p83PRVXOiUVz;01J|FERL}l$j=Q-t0qsTHKYB1z%p+h-1~b^%OS!rTrpcHIah8pUR#Z>nTo=xrrnuKC0H~5<m0KEki{EKq-a`$D7S{3V=JZ*9QN(rr+u2+z(in|-&Q*^VF1*|I;J!8)Z?8N7VXUmsP{-4zi4_XLKDL7c`ue}OV@T9jW0|<hQWJFE8T|B76kYha?t2Xy{D7O-X#nMp0d)oDW~Vm^?q!?3D~QHdS>y6$U=pXYiWOz_A>V*R@Td#)ZXbnC8wt+ZR?Sgb32%0K-}mF!x~z$kc;A5ZexZRIh7z}<`YJh=zEfo&$j>nMLxOAP<gFCWc@o@_=)6cebh8E>CqZsIN~6d{=FwjHIyE__&|?S@*@x-MSThAbg4wc;1A}cD7N?o5CN^t6tHknG$SH@EULGbhFl?0kS#$lHeWTvJKM9TdJz^8i(3d?=Osdwg%D^Q3+wOza9{koPxmb9>PL{vlR8&YEI1UU8`b2G6kKa|r-tMBXcgo$<Pj}?q8s>_zss9XN+51NER(u$DEd{qGNFkqmMNi6s#XHD^$(HY=$~~SVa1Ht%TA3Pbv<Zvi10@QTMrl<tjm|~qBOxTbkk9JsE&6Lh$BY08%k@q4>WKgGOPWcpvnrrArnBvuyWTV5E*Sa8>H}LD=-ftz9@$Q1(AwzgYu~9FPCX=u!4}tgB}f7MDUjmG-^0Pws125`@A?>4P9}d7vP&2Y0Uf++6iepgd}3%1Op-A6&8Mm^Bw$w6S@yt_C8eNT)6$h`d+P_AnjfxKd$VbbpZP0tWfDQtBy?vd1KMSPXTY>HC*dmk~G=@5;5-i{R~w~V?S1(JTyaXNkn-FSIaV%61sF$k7zXXx#Veek(*c9Sr9040MgH&S)&WcP&sT*ZN}^D<3RSYV>4&*6+l8XH<)bW(-`tsoEg#KAaQ3U7AT;!uzo2TlNuH{;Vr9n;ME61l@<<G50XFUbqs)M_%OL`;uQLs*L`#u>$4US2YH!iUddf5%<8(<`2Nq<vQWgq_Uvy++C~$asI#<$8Shb4Awxw&Rjk>4tar9a)70t2(ROp~DI%xrhNI)hv$n~}a6rS((YB^DhO})BEB;6MD}tz*xaJK-v*Iu%4ZXCW6ZpL>WGJ1nA&sonWT8Q)7^De(HmI!m@bNS?Z1o(Ddu4(oXQv8q_%qfu)=N<z`=(7*Un8d+?ZYFLseb6ZHGkw}LN7l4DM)1jtpdUIG9nVqI^j=lMs}JBS$rFw<96Pka%^Ki?$uhb+VSZnd1$rLuk`|kgJ0m8TT%l`m|f6aPoBXX<MN>e`nX8ZQm|bHx`(qID|(`1XUo|r+gi)KM$*gXGiT$k5$z`<#4xeV&k8ez-ogODsKVt6s5~9p9oOJ8JxDA{T|V8{M#pLrXBN4+i4#j?EWsKa)f?juOMh-jz_d`8VV`!(tR(~ii)0|~kI^38Cu7IG;yLu;diq&Lw!t_qtYZ^flt2+e{<1&x+ZA$2Zx^e;>yVA3re}lxHMCr@DQ5xg$!*U!L>Piem$0naPs5m=pDBU~uG1<RKq4HwEYMkllyMhvef|#2w9q2Kd6rqMqZPt9UH6~>ps{1VepLJ20P<8UKB|9ZAJ70)3V8chJ83NPO3><p?mlVX52-w%gvvTU;>8$+=h{y?n$iyw2oWdxRy-S;$U7Bu;qO5Ew_x({u6-_X>{eq4TgYg~i=o-iD?^;cAxtYB5;NcVR2)h0pbao>FqI(m+4VTZKyAEX@y$#>2{O)Kjb>$NFldM&e0OGO0kb46u5^INR}pvG#@7KgxIXAEX9>lc@*C0lZitR>GBE>A29+*{3=}|u0{S&DWQtutRYf-w?G4o%;p)Z=7cgIeIIdhtj4P03oZ_rSOY9naC)KwQ`C^x@VDJ@oVdDWqShlp*g=u|5aqEypx&Q%BD}SzOJ8l*?xcAG1rnn)nTE4#5R!#~;0A_%TnDTI;LIMQjaLWs9{eE_vas|Ia45OAo-Gaas48ZW8$rd)$J_&*-6mOGCd@`G~JDSQr>e7CAtw#V)C=rm4(pQVS-8<$GvuLYU6O<N-cl8vM)g$&pq}oeyOuN(<QDGLOCjh_dS-dE8_W~_~6k<r?h_#pNp9LF=49pm>qVGV~TB}M{jgELfKMSx41Tj};n7~cV=rAq#@#lA#Yott!UnT%5wQN?y6xMqL3cou0LM@9`=Zv_Ny%ZVmwip#GQJUBG>7qLQH(l}>5(Lm{f*67`gR{orp7ao95BLNc%Ww8gKt{^qLL>ZqT*<v5<ZTu`6<{mra<^{gi1yIDoS=NSn;)#@GPtq##jxtc?=Fql{%x@3W<AQW#qxW0ImaKAVg=;Ws^h&WJwVpUhs74A<f-sAopPvgDs><ro&!ab=QjXgDB~nVDsLff1C>M_rj|U!Qvf~O1OxgFV01b^e%SnlbP%C$K(RbvNNl)+b8fB^4a+<f5EiPUjB{G7p;Gzb@_^9Hq0mWI1Fm1V=V+LM-Y8|98ioL<0Q=1Y?)%r`mo7A%DnKQ#_;+Hdhz9)Yob482ucQ5lj9iYq%mgT#fS^>XMHtc1_fto196en<evbZQCrL&-JU_Z(p*45Y8v54X02aDYpBYo%T%8m#2OI80s~gul49?2Z4yjpwU2QFbMrwA1PzSNdC^_~X6dy2XB+~{5rBNSdM`&QY!os8?*-fhM)*i(Zh!^Q39Lb1i?O*|Z;&7oK8ylh>b1a-Df*N}L_3ZBL*6gigP3dn#XEoRCPfk^!#M4Ici3e<HZqi^2Ao}tE34w;H_ZXH6_kYx63CWY)DEI(<#+K9~5o-~O(KwrGMwV!cXdMa^)liskDUa(^;11*F)}ft*Q<2U^j$=Qh@%MO*W7lEY=A%ye1P7b!q~%?|ZSfWp_J(9?2Yk|})ArN|`VRC^G+MA$QB{NTcg%j|5ge6_xwW%Iz<tS4nHpE91Ay0Y88&qrhR_c>>AMXiRkUev)UU%%5U{7@1ASb(9aWBj#;rj2POg}DW%o#(+)nAQl=Ly64e$_5Z_~)6&3E_vDQhsu0jdTsPvQCq_SD1ko#;StT7!Fo;S&SazP{*AZFai^sWk~yQUFHTQZ6u6b0l_jPeou`1%O$#t#^`Th000k?QbQPwzO1O0xU@>Q%b4g$4((5iVRc%Jpe=iP5|wk?hn9qr3yZt3-90O?lr0fYdhGg&pBph*bNsG5V=9;f9N!qJ#KVe_W%(Q-`A<OzWD53Zq2^#AOC)r1e4RmnW)TuV2Yj8I{_FrGBSIrZPl7~J<KyfP-D${7iP7kVezxr5doy2(621J8sn?-w{i8K`w+u&7OY;w_}+OQiT#ZviHk0eWSjuRLZtaB&CST6*~3I24I~8v|40#}MVeB(;^h{ky`CZzKL#bkK5g1_%99Z2C1;IKz*g}vB?+AEnuC}*Lm;I{1QnUtK~WhJaRLq|YT=@&4kd{?u7hnH6lOh!ZhgP3ch-C9^G9-p!R%7m+*VzmC)s7VS2S|V(tMnVxN6levA`HIT8B9WgO9A@wKqv+83RHX2!a7w7-l&XBF30b>H*;ovK5uE4x$#z3b>l4ST2}J2t}2NY7W@zB4D_Z=GubBmLVI~rN)IY<xrluT7XBLxSDakk@mWXLfidpYjB~gYqJhq9dIzgEymELhk(N!I#1U78a=KTRuFsox+2s$bTtW*?w$#Y_D%go0Y%hbeJ5!E+B_wbFn_fj%)U}KGvajw)+j3AJYt}Chey5Qqgv3l9kE@#nD%0AHGv%~9~|0lc>?+2ytjDfOPrBldM4`?#QCJ2*|aFrm|PYIHwdt4&6F}ty<tE%<uwRuS0T6b{qqLwYa-6jd%lyteLFB7X)&KTN?}AA$#%qB+h}>ztVSfDKBs`lJ#GG3q@++l`@m}oI3HRnVcdIRKq#9DnL|SaH(%W>>P;&C7Q<&Z^}!iOq6u?4;e<$##8A0^*O*c~Mh5iliKK=xe51mrn~urQ{5|H=&sA1pQxkf;JfCx2jO6zqhmUjGCrra+{|uFoUn$+>$*sBGpi2qPym+W%-+h<_&6~QPWp5ofImTl*5ZuS-Eiy7o0Pgoa*O5D=9xDnuh1`ttkYP<8ov2NInJ_Int7uyD+zg{-tgG3Tg2|+sAce;K-1KhzW;L~cHfOiup=6~57_))gSaU>+ozxnk$XYJZsh2sO=-j!{FR?Izpyi0>?+POE>xu(rVmea@0zca%0xmj2SAV13qJ=8wU8cq=v22-{x-i(9H61X_2JIlV&X(^Xyak63<cFfgU$1<w74_G4WOZq-eLJ5EoW$z^_W`rs*JCHXY`X&%u(SZki2f7rs9B8mNf}<n&?JN9MA`~k?spZfDU>8=KLs+bGdT`hlW`^@;<o+2vxV-}@6OVV*BS;9Je;XgEAcT3rF`qM3vo<(Z$tbsHhrb#8bVE3Sw{4C(fJ`|L0#E1JfT~YB;qYE75EY<7-ChN$YJje1d8SZ*0*l&*qWGP8LU&jl)rvihxzH<cm8)(N1qpJ_Ml`x(RRIfErEn0cq&RH=rZ=;*miZI7)tX7!6Y?=ds)hmg~A1j&v2Kd)bF2vT39QzHiXLLlcyawKn$AoJMh$S?4CMEKOUjA_RB1?Xy(jOIUA4H_=?iKjWt_c+aQHyp>jY$b1Obf`-HtbOv?XddYp7awni+{Vqik6S<1@8hvAz^B$m^HXF4u^Vx`CD{u?+cD?gBhbV->?nm#9Dd)}av`{cxQXPJ(w{l3Fzc4P+!LSO<C?~hHgXf`S!OG#%(krN*<en~Tww7Aj`=3Gku)pi#xJEXd7sEvi$b{UrzuE;96B7R0ld{#yUYxFvFuHwD53<EMgLs)$QGT1!JiQ<>@xA`>Jb+idN9MkQM#Uc>dL}{j9x)0-7#Tysvi>`z;3HuC01>5_rd$wkif2VUW5!>#xizqR`tE+{sW$h=BVKFX|*J_*)DjE+QDoM<e+Xmea0S3Mr%`NA6J%^np+@IfJLs;X%V?ihF+k|Ge7ego1dGS!BP0qS|+b3ON(^5gB)z?9$z-?8}2Cx2~dHCQxJ+BUWN!(mY?4};yt-}6vtm)~<y^ke;9f&sb7<E_uN&;|`(Xs}oafvCWqFwmMEw!d0bEI&W)3XY;OCt({#U>-%r=fVMr=M!v@efE0ZVU{8vj6-&To}%a%(|%;k|KM&L{4CIr?-qL_Tm|t6LHAL5`RzM*3=DThkm=m>4ZODUWwg8uF{*_6E1kkLKohIlA&{H$r=QW3uPuG*0m1lCq2bo9<XeoNDMnLtY)qbO7w96x}a*@It}S~7LL1enNN)b1FJyn5Is7q*$hLS$&Ln!jM{Y;3VWR{r86;-tC9)|4Iy4~HN|mRh;k&NXI4^_S+Z!8AA&tMDoLF=>HL3fXKg;wSl?&{$CG*V;H<1;xlh;23xM0Z^2pk#bd}eHQc&h_tNAn+BX%^amdqr9MrRAAHF&Ou$^cyFvq9pEOA?|+cY9q*l47=bsEXzkAGk`}MIYjPgtu@R%p$nehrnBoJ{1?=K#*8S7xvMTdk{E876VCw{?sm6);cPWBJHs3JmTm|bR~UVYPx8#f9_Vkvj<$TvC4qx81Ds5v^1$C$7EqLk^3qgd$QMwL*!g-d-v_!PH1kM(=>~GarGKNYzE{J4u~~e`5o8Xn;S@gJm~O9Ji$9-m@{yg59!o63dc;fFWGTi&qh#C5rCQuTP<eMe@YTiCD|7yf}Q$A8zCNe&!T68;C6uqg!lMFQ@LvlS^A<Dc#Ib3uDP>K>C`DaQ=3L|&qa;ord|}v)LFotYY=McYc85s(i=pGtMo+g_d$owc}YVNY2lKJk5K$gL_;n(Prp4=h2k$y>a|)|L=f8^!0Gv_VkBL5Abe8(Jpdgn51^=C;p%Foh9A6|FU1)1=W<D&A2r%KA(pbT2b7I)&JI`jRcIMG!=-0?1ttYe-nvzUczgw)7@4vXN=jG~cDL_Sp1p6{f$x|JO>a-jv_>ce(q2=pP7Fa)O4QeY0G$b8=%mK6Bn+so;{mkWDWtTZVl(9<`&|vy^g)G8Fe{R1X$*5C$!v)$2LbA<HsZ+{ejP%0rO&)3vruy>-|myy&2^s5FAI~KD&8o^)?^wuJ`o?~S7Mb?DBt@|#BM-)-+-d4<ad(@$>2;Y^~Cgp3o*8&p(mCD@P8J$@ZRLfz(*?>2ZBS48C6oXhmc&E0@h`kJ(9yLVhu&>>|aYCwW1c116>sHR)OvXV9-iBNdmGHl>C6ju))_@fE)s&oGKh{35Ebe3o~>gZ|$V%Mm+``6UEp(fR*w0958YqOM)_kGx<@6hH~RYVBC6puPsA>FU2P>=yD1;vJ&b|{&8ymScvmf6Q?GDHamp%Q)C7$0_INSVza}<jilZWe@f<s(H+NzBc&hk*J0Ac@Ac*wRSiKxqjqziflz5^gScJXdV`(gof{M@SY*rwi|+}#4G!O7r{Plf#A*0>qhJ+Z%8{p2yIhbeT;`hjStO_iyb}bf?o2B|@JNWN4K$D}eh>&xNji>Nygb<9R;OUAzAyG4Q14=KtRjzp%JbqJ#@4ktumeP7clV~{mn0F&ae$P=;_zTmA-w{b0;2*C15**oAa26q)CG=r$P$StZ*R~6c99SMoZKD*B_4z65_MUn?T7Qdjj+0hP2Yr$Bx$nIi)m|+<!v;+*4<QCy1PCUG-MDDy<mX`oxmYuU{2ZbZu(oo|Aq%r0|XGIP-Ro8s;cU$B3(EAqa8GKY?`P0@)hw!#(htdL9u575gKqaBruh1-|61lErDOpcaGZtEtGLr6PABnNUTvZ_<I+%uxR)9ji~|0@9MxczQi69WPR@l^M%|VlSb5tpy&EZ$Q9NQ>5o};R}UKtMp!A}aEq^sZ?WdfHL6kNtD5?Eww%trAD0%x3*+ksw;8dE{_7FEcc}>9g!{131dWW>h!R~R5!H-FBkoBzNP^>kln!qD96kd2YsK?p?7tNGASR3r(I601JyDZ^iwPVd+PRukmT6*QLbI_V>SLP-p;w2rVPU(wv?5$LS5*WGFmYrM5@IcMNC`yR327#AJRlx{*oQoX@qLWcF*EAX5wm~LzV`{0c~B#v0(7(k0yBusqy)-_kNLj2wWpHlKvWf5qlm@`HG0B47lXgS?a{IB{N7e!gi+zPcA0cZR{;YE2nG=(NVn9PjKt00%!8UI>fTZYDI>uX5)%}YOr{;U4P3@Vx_~$%ZG)p>(%`^3n0aaxT_SNcxk}oF=Cl1@x2HAnK_R!f+fBDM-BXuB84S0wP*M11+>D18N>Fz`28u3`Zo3SsI}-{ZNw=pxj1g)OLm&i^NYZA2g7AQE#>@D$8$klX2N-LYy4PKbnH@#Cjno`K6$BF!6K#<paj&P+DwWFJOdt|229U`(Bo0tqX($!+E@k?^3eqVTe#sRuE)BY+OL86$#WFf(apNYTknW98RnAFJShx(yg9Hnjgb-y>80+(?1n_Y@a4v$xO|ZbBACd<S2lqjG=nl3@{mmEBsS5xJ%5>di5>bBn1Y_-DSsV5(e-S=$O%Ng)LWPJ?gvOc13#Y0+q2`7Xo+wm_9@bzLu}C7+Mi_=`0K;G`_gW})yeaG0hT|K7Fb#I0xm@muQSq8CpRj7CDDMS*X?fKA53>)O55Hdj?DP5V1x<iT@#6225Ju{dlFvJe5hK2z{1u)N4chc(lL5N7!sc4=#d&yifvkpU8f0M?7Y*nstaCDGnlY-3%5KFkb0<t{v_335lcBUupimGIA>D%sBJ$W7{FD%$vc5m($9Tf4w)mLK_;z2C%O<A~455`%zWF}$?_?xzy2La3-%guG`B=s}$p|IHtWR59>}X@BW3fno|LCi7-cMUt*c&|fCzOwOS?{&{<?=K_X&-i#{A|~+GFtlD<9*%yo}Fz!wix*&Z4AafOl%4!s_&`Cq6y><+Q?4lEtawZFP88|VDno`Vd3x3z!!P-;q)hUFG|R;Mx)VCS%VK$J3<Qrf!wX@GQ8J;z`$^WSYAw}aqDKej`!`{&V`!alDY^}V~Y-@(ag*1R4(#D`BbS?57&4_{fPc=LdiWcG9wPos!ItaJ0Y^c_}4Q@FeLx@I>>>9C@OGEB2mXim!y`{UI&K;h)MQn2nPm^UeExs0D}XWg3^Rey%eF-2wlebby^BFB|7bsaLyVjv{h31o~`ufKT7G7(rbbS1q|$SOJ}A2>f0x0oo}mug-}X3e@cHiE0h*K^=M&~U+sUaR9c_$y;>Tnr4QqbZeN^}zK2iJY9kC)s7hxygCm4CO}WYcghMU6R4C+OmvwGM1PSN46wc!&zZ9H?G$?2YNyK5A=!9WRv(~x?(ao475M@4^aDGN$B+5v;-Uq)POk8X03Z^s7KP@oE6%>v5rbgZ72-N|f9wPVQstv`gAf=rP`Q1=V55s#^FpFmKiKR6f_N-CGy62(Jb8#PD>0a;$quHf+7TCDA!1qxsdXs|(ka9dQhv%RkG;sI@E)JJ~+n44<iYVgkNZ?;UB#^k6f=u|&F#p35OdD2>3m3aj=XRRwd??FP;gq;h?w#6ZQ)%wPD8gbBaXTOh+4#n|aPz{oxfs?X>avUI2OM%4gv*?(R63G#IT(f9O8jo=Ysqk+OxL2C)shBP1!?GsA|FE;8@Q3B#D8@%Sc6Z&r2Mjhd7SevET)kgrHen-!yFJyJXyxpE~(Xzs`7d(Kkf68R?5c?>vYQVO-7cc3;y|ZbpA>`>@6uPbc?w%O)6W~*u_|j{JAHmgznkbmWuVG9$BHQU5u{C5Y_k^Z%rtEMHc<u(kvC0iYu}-V=Z}zBqONZl|y~)FP$&yU6pluXT7IVx2P{g@<eQrG4Sq(hKh=PK0gLhzYFXB-_)797EE~`qTcW7Nc)!Pux{q~G@Bf|LInUwR49?UMQs~W`m|Tednx!MWpT5LdPU~>t^MWqQeA89lKgkIgmK|Lx~od*NDY?QrGlu5|I<$U|MKYuH}<a3y7Yn@(s;U}G~!&Y*A{N<*))YSN_YAqp|p3>E{Gw;GG0yHb&Wg}u4ed}>vIo<=Sl1c{EfYB+(_S44_tXD^weCz59?-_P*~I4{ZYCW;wnUOD8gM`VPkpSOHWy?>nY>)q{F!~&~=k{Rky{RaH?>b1tsDTQE>aBIwQ`#R2~?S>|!i*8RBIjl#NCacfo~9oKb3uiZj4x`FgS45~u$ZJ%_{6+1@<r!LN<MRFd-c*ljf~7OKvgZ-GG*df8wOm(!W(C~=9SMmvATD688UzxrGGu(f8A$aLx1qdJXbF%qSN)KSL+zCVpItJR~Gya#!e`lGtdXryvJ{pzMipnNDDnU!RZN$J0>)8BL_rQ{Lel(znS_GgUL=?_XA(Pj`keLDR&qf1#ozQ1>TR&C^wK|T^)lDUj;>DRXs36T*CU7c{g=g{5VOX+I%m|1<eMA{jVPo2VOBec>?zLfIKcQcaJtU~<Vd3>kP&iRmzhqc*z)Ma!>RwLElMw-nkKSrRt7on^%y4a=cifVk&;oqz?hwkCvQ0Rw*ne?k6ZL;ivJ%+$NK$oanF@NRQqh0|{H>bNN&I5*`oa#$uaFtFeXXbV}mm{n`d2P2?yBMRb&F2<3@A>Ic#p7;buQjv$rw(G#(bmm&<6`-m+ZQwOK%jn9(XbP%a10fff;2WCqaqyy4uyj2CZo-@eA~Sq*04*V!MNhFqPsM!N(utinVhfIz@Dg4MAt27n7BP!SXdYTyLU9P@LP}JU$aL_2D8LV$?&`;9sO=9Ce*u;USCyB8q>NbG*7@-s)}3X62QRBsk+}}%Ed65$2>uYwTMBqAQClmdo$%iK}wIuRaHNZ7U%K?V;lyGhi-v71uj2OlLFoXKa2nj@lp)oUYc9we81AK!f{f~fa&dadc2?e;i{{OaR3(J0IC5EXZZ)bCwb@_A7**7+0s>2vRsb?+C#y@SIA{PJ0xKN=t9D{)>eVdU8yRVXzIx+*tRRJ)wayc%)O4{ii+;)HI;`#)m_Q@)BVE&mUSnp0jdEf;bOPaw*eBVb4y*(8Yq2r?*QBCq@6gnWWuy=dRSI7Z<^)O!bqokv1uEB-n<HyyS5}hhy|{Ts5IGXsQ~~20+T=h7#tEw1ma*c7>m<59>fpiK?u=F4#i2sm6$jR$|#s28AhN{zyTQ`5RfJSP*eLKz7{A(9b&#w<nCzs@EE;!xqD^0Dw~+{?6LV}^0q-WjA5{&#435(TaW;+X@k7<1wR6O9SM9da=!b&ojQ5ns&@RSI8YZiMvl+%joyLJr?kJWf0-^bz`uE6<vH;E41m?cIvtx~7-)GOyf;%WDZIlrFX(f<mzROUYg^f8N6`jKx~-UCumcy6t6{DBHvJ)uWYgO_fbV$x%6%sf@nhY)Jk`5Cf^YU}9(=(R=o`QjS4kBXr;(iV57YtNcs!^VmurqvuT64)A3NwN#(G1sBqjT<rN9>WvY<iy&5a`T0+h6LKwoe#0nY$+K=}tUNV{MQbO8^X6oofbcEV{1Rv>(D#5YvtKJ#9j(;}5xR&r%rRZaq^!nN2kkx#1H+MexD9xNG4TS^}seYeRy>-J|O=<lV7iGK^byLJ|yuWI5|Klw{qv;F{sDv*E`kQ`XS0RIR7fHxpC6R}$0i8<iS`2aD1YY_jSKA-^H%`lp#!3?hL=1+I0n~+zMAJ6G1@X>ooR59ZR22rl{OI)$hdlr;<hcbP%coF^YHW6?cHGut5xFVcAbt9M{@CqjM86A=@O)|pMaW;~t{#ly2uLyUdy?h@Kfqo$RK(jKCQPuJV3WfUz68Ot7uww4Gp}0;v1)3I8cOUPWc*jAvb3H(55TG!${;(tq2zNn7CnU7Lz0*@VqK5%kT<C&|2%^4~iG*jxz=cNS?T(7za>q31+<#L}>)4R0qN+h0>3kWYj?LIe5T@V6T#p1l>p8;f%Vtwga+_Wp(&d<_36E#{F7(!cnNF`#6Aq-fyQ;Q?^9sf^Wld(H;&l*<bFlJ|Zrtr}nPv^sP5aA3^c~8C`qU&JQNsvu<Lrc|S^jAi0GM@2G!JGkBMAWMcv9f1pHYf$GX85os+4}#I|e`z8YIj;CTW3$qr#69lOG!3Ew4-`pJk%qI!$j`5Xwo`&MKcS2whP{8GZ_l<J{BPTI0OAhNk_wj8LS;<~9fJFL&zikiizxkUhTP>Y2wFc{7MtyueK+n@&1jrSzc04dZDNR@T+<Ey_&Fndjmn)?NHVBC=Ux`+&x_#iBlja}~qj&kUR!Wb%N_fPH@TsL=b}B3RS}o5N7x0s<2y*?Q`tO~Or;luz$Y5gtc?A^}J1Aj)Q=Gk6XaasLVPjPj7?tznh19<}j9vv^TCRhuuEg@KgZZ`M#__4=7o<nb@h5@gr_n|{Y&&C&{LLE&!o+wVXqo(H)p@X`Wh?;QO!Uh@6Bum=n(&q58EKp<Bp4D$UA`n<$yjJsme5K7)bq86t+Cee^RRLR^tR7YEj4*At^!Bux2KF(kFdEh$ek=|D=Le{F!;6@Xg3MgN(4#jEIwBhH(T3>q%oQ@2Ms1u{>F=NDSyDYGnYpSn!>MqU#LnK<O9i!^hLN&AO$A8n!qbNL$RGD_jM?Q2BM_X$0y;`@~E4sFq<w6LlJ2$>gq%^D?U40VQ^1Zk5iEld?B=F%uT$p$C`yLTF2C2xKn~)t>DeT15sQf3VIs$XF_W#=(`W(KVJ8}|?guiZAh?zXDLl)iAPoLbEpojft=9oSj+6c#{@V(GD6n2rG_D%hB^w-bxmsThJB28nSg);}Nq(T4BLiK4uSxysWfT-^2IN3yJpaCEDr?W}KgdPcXRf0qc4kDc?D}_oqgD;mMqo4HiMp35+a*@C@%w3N9C6Cu|$Ry$r^SHxPR87DtvI#3`U7xU(f6HVA|9pZx(x*=h+x4+eSDvD=#YKjZ)#6n?iOk5bX0#8&7ae;y&)OrgVFI;q2?C+Wl+6-gaxPNLMn>ekuoFx>TT|6cqCD+pvJv^A3HaF5UH+|=J%+JsY4YcHN2XsG=A<}o9}=dKi4$f!B}|U8Z#cg>o|#(!i^vdIRy3iKrvK8psU>nF49yd=9!fP5L98tbzLbg+!=dcR!oOSuZ2>;Jg|tvT%k}GaD}cJBO9Itcl8(@Hb8yFp$r?=s-bUF)C+yOK5O5T}kxXy{kPsk+o3kx=W^*4g{VgQsq=;A3426Io8-~7$(*(RvZUWC93iT1w5B@qI{KY$PjyYi;>q2@|b)&U}&uI1#9+%2C17G58Hm3-Q)aC7>M2*(sHBGx&K$0KjpNbbm&<z|&)^a7MPe7P-NILU(;)n{T^kfBmg$Inn2T=Sg4nY4U6G&xEh@!xPF<Ob@C1aJiC_!<j0u219C1{4ZTd{A=bA|*370v`hrA6ipZI*dBm6Y31TZq#f!dnIb6Lij{=}VLJ)KBkJtOYBiz`v1|Se<$aW-;y93)Cf2yQZC*>9{V~AO)5;I?T)tIJOb(-pWaw!?~E_i4XuR*eHpuwCJtL76jxbZqnLBr!?67YbJy(dSmmT#-#M{E2<^+L!+_n?iKX|@2X>z1zYoLS@c=igD>=ln)V~&kHq!e51L~j^rYt<*UzFe>uRs;Rvb8c-LwR9bgMnXx}L$IfKng(i*)~waT$_GE;`_IoaZf5U=~NpbZ@&XYB*CsoQOuN5L8${BaroIsE0KL+0YD;JxX$2+l!)|PG?fkIy9LHj)B!i51%e#SE{ptWx%e?Q_9I=+9QkuTmK$NT^G1{T=PQDk50WN+J8a~n)MIBwUuFKRI)5wU01)(hWJo8<IEZHdof)^Lmw57NEC)p;KvX_r92<bj#O*Yn|!5Z^>G1yn}2evY!DF%KkH=E%OsO;{>zJ9;gi&vCm_M`y%aNEVpe(kb6H8$wy9`#6&K_VrO(8#yv1Ky$N&K_d_M<StVpIf<o7Ogold99GA{>qw=&oQ_+C=a^5gqq!4KRBK!d1^HfBkX@QLYZ0Qgdl*r&0Z3<gk3h$xlpiYRN<ffa$uq@SXnd+$NLWlVV<CPfgKv(u`c2puOp(V|Dl2dmWq8}EAD+cLD@&ReaXtq1Dj>nH5CG!OP0;>QN*6_bn!sd9cAu?}c)Rq~`n2iNc+A1`yurbeHx7TbLIsO3GmZy6-}dbWSLN`qnYRx&GbTBv+{`Uo$~R*7r|g{)o~8@$ESY;YW_Y(o{0P#|)YNw2!YAO=9~P*PncE+tgyQzcsk$CeK`{4BL{&+1dbA8zdmcUX-Wz;t@iQIQ~j604{s+!dFFi}e(E*-e!<b&84Yi74~;MKtY_%tAB}{-Z~c^i}h|1rQ5O#@7#zB)55J^vYg`wuq8B0!@U;sn)ef<j)5-FlCN&<TXOPpB48zgGp$20WK+X^zS9TnCQM=JP>*^T#tLhom;r4C6o)w`75pRVXfbRU{RY>m~XVArZG)4!fk74ZM=t}H&|#hji)I$Kx5a<yec(Tkh9;tnOQ{p1sIfqIyGF;tuo?XJd&=gj#^@u9H1Myb%wms?j^vAIUKP$S}g+XhVoJOC``0a<U{}_0to0t`xOE(5&SRs)2Pjbo8y)-6(8tf!ktA_*OAZaB90}&sYqD3b&;~ps+crLZ{mCkjI>puc${_Z_Yj|BAK7RuZ8-D?K~f6h0!)kQfm~)KGF$p0+*z(5q}r=3-TxtsRylzZR1SOO{@7fM<Bj5Wr+-0Wc1ZNaCc;TcLQZ&`O0reHU(7CK`GW~d84dgzncW{OapC5GloOV{uXhP`qs1c*N))SAGzn)BB0iOQ>}5p~0EsF;+zUJ6PHeqIbzSLvqZvmKV!j+it-p|!h^7Voho{=pT{~RoAQU?X*5AbZHwUor$E%f=vSddYf*V9;&TU8sL2ne`L9bi&<hGaW8|JOxywW!Qdd^ZBz~zY&S{2oHyg@8r`-qQ)^wuTP_pOZ#Vo^hYz5%8IN$cS6kBI>ntKOB}Yvd;5M(eYsCj&`xtBa;Eh3LK69Nthl%?`Z4(<{$(YCQxo&i1&kFY<o@8>7>QhgCcTtehr^oT^QTQ12oeI4so!=68}7D-Qcl1)`E<0*{iDmiNM$i2QDk7Y$W@@1oFmM<FH3mRn1h9*H<i{GfrW+1Tz?<<Ookk}b?J$npF+8gWTgW-lq4CD_{OOIlr#x^g?#j)pXLEZMo_^Xb07vIT-8S6bN9oC0j-jygSckGXk`<53@-UI}w7we8bzt$>iL4RFrFFpvps2nrCzn|0TA21R2-s`6-UiCbcJFPNE2!UojhT_-W0w{^|3_%rD8=ZHi*VBxo6V~GST(6YJAj2AO>0CKmeE10d7MS_WJy~xY0u{vxd=?S_xS%60PQaDv9H!~MjU4_pj7Ne^h!sBPj@kcU}O%N+cpgh~FjV1^-17auUZdpIV-dU`t3SQMPU~g#8XLG*U_f%p<gyUnj)<+KTWMRunFSKV~AJr#`%*%z6m;>iVDA3pk62aO2XjNA6GGO2uo(3W^_7A0N*zSq-Rs1a+{FeHj1pR*mI10rIbna^{L;A-Y6n0g1YY`09Q|{Z#Ny?%GBY<j*MH&<8H@@5D<v|BzEVIE)sFq3Gv(q8QN10NL_HFR-n<$ZtO_aBi>f{46HCuD_X``FA_GxHL0}vyMdU&I^R$Z_*vtk9mM3K$b(rr@|MW|^m?;_~)J^M!cdXU^L!#Y#^u64^VqU%}C`F=&n8=NkQdf<Z1gjoQ2!-(25nvwiT=s|x6SrD4`)~2Hnw}hw;a`GJR5ekh6$ALM@^zb>>4VxAD3m~x%QXo#e<N;Ma({wC6HWm5biM8#%96S*><pJ8#EFFT_*h?FMLQdt{>28D6duM9J(OJ<)swvs%!$ES6CJJbwuR2mRX;8m~DycALdcuI+%J|r?^|~1Zqld5ccDM=(J8yIkV6awXgCwjZQ#{3mSSHA9wx^u)g_o+d+aSOfK>2ji&0vn0bL~nWsyI>dqI`0ldeSMYU>V-f=yA6APAWT-Cb79fetos>CaE#y66>#O+;YzMe!<sKOnLfc>BypkOOe6n{OFMt$poIss+?SUaQw1EZ69^0f}z0;%awVK7$pBd5Vi%I-?!vmF%)3w=oz%G&#60zjJok*85&wpsc-wy4iwhp&TEGLtEv)~etO};N4Q2RrB4mH1XMp0`}T;1=GyZ-7_YbBxR@u!?+ksxZH2=F#i+b~05|vsG5*Hm=znVnRXw|bwaGNKpM?~1@|Fz_3AFWsGf4}bAK{Hc{?yL0`H2b%pW|49InA6+=k9Ew_Khf4_gZ`wAA=zkFx^L!=2Z1_*xRDP-)=yY1<k{>$1*N#y6ppZ7p$xnu%Cu6bzd3iGT&ICb<TZ#41J@*SyB-+oR>6qStFPvwTMYmw+A2vibg?0T(?La*%w>m<4l69Igq5>acD_d8n@m!XRE+jEu%UDrEo%{>66lp?=4MNEqnG{L8Uc&0Iy3HGL~C>X4qsu*5a(oCiVM`n?a!4FNo}YTRUUe?f-E+>`DPhCf)-Ui{}xHHQJP!$o9gTTcEu#W|!$aEicTsQA6Vjlt?z6FMzB~A(8EZ|B^l$Ul-2L51H~5>3nqVLF_x^mZM?>NO8&yR15f|c!AY+@rWn^6iEHt^2qeJ%M@YRk@kC*V)=w9{l?HUOpG{)P?%8G3%E_xK!@9oX})u72;v|vLSKy_zXiy^4~%XIls<3G@A1t^*T$lOiSdMSjH(!4iw$d1jZILTy%Pv~8KM2x>$WOo@3csLSft>Jc57@C>ovMiE$Kl9+tbq)h)8M^P_WIF$nqad$mP%p!bQ2#n`0tP3}XB#n~c=J@U&tnO*q0;PhT`ckMBA?)XsSbWy39d2Y9zM3o$K3uSDIrzFSfRr9_cbSejOap2hxWHc3Aw%#ybmS~X)md%+GMr@Vml#Rv*CfJ`vHDki9c$64j+-K$M;#f_m#-5Pnv53A0Q&qI;wh}75g(w%lbW9A0?Ry(yN)7nWR%QW{}s3xsU?%ydE^|5B18ts6-KE9vYuX04b=4Ii{23vg5P3=s^_#(IRUTTokJ3?C7Z7a7mA+bh5dMq*OJ-L!&^Kbl(L^EtG)^ds|nCx)HVyadci$~a>66P3(?Rbb>7PmwT$ULX>LZNp;5OEPF=ERjC%>i(zh6OS~SIK2-=nA%Gqh-fr$<F2@oCqzDQC*gDeY9o$Fq1yAgC+;?Sv=rYh;;cC1&5O>04Zj$_wO2U@SO!fWG-u(DvYt<s0I^uB;4`bmO!2moxJ=A&RH=LxgZ&Oj^JL-lS8qxrS-m$DmeFby$BKYX;f6S^1m=^2SFZ9&Hglno%J<5Gm(I1@Y7NJL`?)Y0?V}iG>ile6G2sbe;1A|QozlM*HA}ZiREYb;MOe@i5nVrmdR3Z3-Jh;QQ8Zs{r;6pI*PAQjUfyWZ2~o_lI&DJ#-6U6IGOOH!-n-T+SU!T0TtIwsj;zYHcy+hxa^W^Tg00D(kjVSi>o-dk+dxA(FE3&!nUnOmPiBU6S+ft80N;myVpA}+Kbq`@-*kZv*KMNdi2&9M$YBnV-hyOTd?tMQXaX*1iA!%SUCyI2iu-#7+d`mXa}u1sxmg)>}^15JKxWPCzC05VAJHLx8h*LB5vly!g!p}Gyy$eIAQd>X?=q3?L!3SSVxuj!&;wfiQmk3Du-G}a@jf3wc<L^Xp}31H>6y{uHadjZ<L$Lvd)Pkce$xi(<@B_LBZ%yDuJif@6QLjTXLZ$loF{p3ldGD6c(~1Bajx|Pf9bAHHhJPZ3FT}w}dC9P}~rDMd8o}gF=Y|-cq^0M1+@N_~LXmpY`|-@0&d+K;I+b2}`mZ)f)|<op%UMr|VW0lemT{ZiBXJ=A&sKbMugD9MLMxk@7eepHCG_f)IAO&DCLPlN=7r70!QS>-b3IhS5K3OPwgA+)U$28G3g(^tC(O*<yCVeV9wkJ0IL5{ekgAq;(^JVfu-s=q#P@8(MbVxG_L~#|k6^oKvU^l8ea?=BNgTe#)LP=1`9;befq4rOdcO=I=((+^&8#Rpo$VRhL+LC!$2=MErsx`qt;%Z_2#8nE&*!2%M~Ogs;spBM)`KcXy%g`LN1ziD*an<8V-j3W5)l5;a~1?a<6%Cola~H#+6^2_qXD|6*V6AfBd+Qu4Hir-`94)=Mp?u#v>WsvtIM;>oZt+5<CG+c8VcDu7L<;6_H1&cK`!6o>=8mJ+1oo=>Rcj120?%!C>T@&EX>sz8CpVV^xya-I%ZpVSz|vC+?65|Exw-xLk1Y)ew(7%<~xLl99POSE{B<56u)@F{S&A+j;u53+3<C?jj_`Y7eVSqW2b0)(~5>Lp`M4TY^FLT^XrrR#^fHG5E;`2Q-7TpOtZdnT&-x)4<G-dOC)i4d-wKEDsh6A^kA_jRBC*!r&&$XNlV6xjVKY$P%WUblA8n!8=-l&C?tci~2XW^*DHelmIW8>lWm2P-)+d`sFu)*}qX)D8~B3S^+k&?RP&{{%>2Ov`{mFr2ZB!-!@1szP2oor1XEX*ItzHtfRe%9tJ(7>|~c_*gP}(I;MD{x`PLoan?B1un9JgAf6DQ3xLMzdxwHv+;XiF$%#4%UdK7&|#t!BUp`bhWn3C7#i+;SYcvqj<4Z}mDO@pEG1Y-*{r5ZKX!p~YB6DP*g^<v-~28s<bj90(VrN1%K2P?x`Ue%P~IxIOHM-U<FJ<4MDp2A`PCQyBV%K9j|(;_u}?-){`2C78QaA3$Gfv5o^{x)r_x~L<WI9#rq;7HPJ&Tn$2MeQJwraiK`N@xE!h-|;vDyxZRS}RkkV(^!Qy^8r&32+VlrZ%wNTS#?pHk71MS-^V852;guHZRVuH+6IFDAxQc)*1vq$}gM`#|%93C%+V7_;0NTFuys}Asz#?D)`%3KyEho}?0#tU}+Tx5UPd>i2kqP-YL`_Kld#}X*KrC5PjgKve9zcr-nKZ((kNliCE;BCj5irPHaBxg%!s^{JESBwh}^yfsO@q)BBuD~hgR%Hc%V>d=>#oh|acgx|z$4j%FmT^V~r$G^6hb17wL2h~lKNF1e&CM(1L9nE?GL=WXqZ^@MvIdwjct0z?8$$U;PIwxItkDXdUW*G3{yp5N@blNI;|!7HI@TKkoO?}B;$$Z!_vLRUu}f0x+W@;-VgUdl;2aU6+J74r1fVblJX-#zOAbfaNzyaIj?-rAaO8xvu*@_J=6;$EYw<0zd~BY=jCl&d1KUdrt%4aNcU<qn0>t-BLLot>yp~9)2UZ9gLubgR+&X+fVih90J^IBTrMiqI0XWCqkZJ|^K%12`y~T=rz4(Cf&WxCHUr{sUy+M};<-<`oPFV-JEbKx8EDy>A9opYs9kQ=KE^Cp=;jDh1R#_>OJ>frg2!FMSp+?RP5|F1RkIOzZODi?$G~mQ``eS!<>di^bz*tVt@|L<o1AaNr{bF;t7%W_0!2YTl3@?9<HgMK5Nz>wcG!{O88MYdt;tEik7xg%Pl1yg(QCSgI1pw5Nko0hr+l(V;OX+4Of^Pb!7TBXo%&nH^3h?&<_3D4i{aXegQoZ&2rP1r0w#wqmC9&hdDiDd{zE=aEj?rciSidH+$nsLND9dr|NnO$nuu>3^vmmvtK%416n1$N0+FD<Ssz!&x9u?)AjFyH|Pf;jF_W#=$#aoFSh>Y>3(Tlof$@eSUv6^5O2#*>S+r;y7Lg!Zaql?VGH7)-Sm*YyfoNf)~Jw4%%T9S0I58_GXN~?d<5REjx37X&F{v#}_Bp<dqp1muQF^?oiGumv-Oji>f<2)ei4yuJ0x~V?3%Snh`x_z@%)lHH%G|_8U?8<}~;>xXtF|Bc1mW9#-T*OBrdALC<2!)B=yO7)86#<vVo#rmCoRz;}1k0^ixmCTHHdZlI7l&z4sR%+L9t*u+!!+Gy522IyoOYx4H1~#9nL7k+M<g5kyPLH#oG6F>88+hiMVg6}b|m&>lsgKa9wKbqnCtqpBH}mdPJk8QEriBZ9QF}>7a~Rhv+|^AWnpTD7e#cV@02_p;1N>>V@Y*P$>y`T<*8oSj=Nwd8j@Z66NYo&Q^)an2*ZhF65C9%R}}~!e^D#bblKAk4-g@@r&ij-g6X1c3>o@ff#)TJIjE2@neI7-w9qr9ae#DJQ}^XAa>zbt$j8hnv=tlBTIpMUe-(T)!;ql!^(#rMI-Lm+&51^+U{)n)A?3680ZOpW;PZe4<fmx=xNjcApUbz2&2yyvqw|3Yz;a}QB9hE~ad_4QV7ck5jREPuHO}>v_7QuO`A}GKS38@JQ+X>wFuweM`5?GI6Qs(<LPO>a!Iz!5lQ(}bB$@l!?*N0yJQUL!j9YF{3j!y&@NI?x)HctwhQchp3`ItW{xB3P(5Q*7EuqYX_a5EB2Abf^4_?7D4YqrUBwf44Hg3IS|B32n=uI~kfS~PYb#YQ4i$sa)`RS*V6F~Q<MS*9sz2Nw!H)BX;@FpvrQteAeX0CQ3kFWqt{XHjfMi7i`rQ~{2>(8r+Dew|3gfWdPX4zn^z}`7o7yvF9jdB7Tp8MBFRf;2M74^^K5YH5crAf~IO7EF@KJr&vi6-wP6Ull4WNguF+rj~I2Z>~U@-)@yc}mt?9heS)6F>E>i>@I2>|VDp(?ll6=QT|Dkp_c3F@UeT$gA(lA6J{ICTJq%fny4T4nRK6+}@K8wKzuF|K?6JP0ZsaJudatHN!Ae>TkpPf-Mcr-4Qf6Fc-I>iPv;7<Nbs$P})>5j(pjJ2%BCeR^KfM1|9(Hmz4qD;xK9}I?k68tb}w)_RLIQ(RrBCH=dR57Js7(%4K7ZB;YX43n%T|>BS~M7MB3@bO(Py-0ayzZGu%5csl;5HM1T&jq`Ku<KJeCm>>D@2-Brjz_~Ii;T1KkTh5a0chPw#%|XNpdfa*PEq>+idJq;7D_9Hcyp%C*RM94Xs!d+<4zLSR_)YuWJuYzm{uAz}i{7Q34ARJWkvBv{tlzvc6}g84$+OuF+YyJ_H4*VA{sIL{XzOI6>@cuR#a5LCCGNH15DNkK8-@1KE7DFGp(<H1W@y98Qd!iWSZ9{OOs+*$2!B^(Hi4L0bCRRL*tAhBFrAnJSQ<8?CwaeS)W(X#uDc<+z-i&M8u%!4cC*d^Hgk)1`2wKGYGUb~@rz^EReIBGzz6pv5g#_EYdJ>yJex-L=VoZaYr_sQC}NmyC{kOYS|Uet-SN684)7;!Q^})NYH1umi<tcbCXDuE*^>jhy+3U{4c=x;5`Tz2^qAs-%pTJc4;P=!6+oy0QcR>i5ozt3A)^|gbBgLFbbMM|pUhrsqwv|A4)_*V3mCPs&Hd3PZu}I90}}C~HpBB@bc%a33|h{Fo4j=B>F`bZF_hN>s6jrD4!oEW=o*7PA5K7h5*1Dx%wc7j!_)eOEZ?f*R1*AtCBN9s>0CYysQD5}ZdO@q>1bJ20oZ7UhZxV>FfkH3=iE(;#0yWZeSd9L(-pwtbIEd&tG|H{?!=O-UWZs9JW*Ej${`P`?F@*Y9W{-R-@%LaJ$2X^tO11<Vg$PJBHt_GQ~Tf*9RYiMCD=DC=TULnOWjdX?e3IF`~h_j-DVT<Tq*GB>?GSnt#1bafR+Ou06*^SUA>6u)~uSqOVcIMgfF_L1NMfm)B$l%AwxT?h<roPR2w`U>_kusrzF+SO+&wcFi;-<jlHmQ4%n}D%@AjCav&urFd=wZQrbPD6Q}jW=cb!Bi*cn$@CPIX4=zh#)gH3d5)E0LIoy5DLr5o%0Osa!({pD@bfS<d85rE~Y+9d>Aj4ujz2{!~CrmyFkU45g%om6+9&L2eHNIw6O)R;1x_U54&56*Zo_H7e5HLi6!<*a=->EhoQRYxG85+jEFF!7MCj;h-`qs9yxjF6e_0qLWZ&nkH?-&CN{01nlM6(`QSdD3V16Z+DpS&+i!;<7F38QBcX^d}Ac`A@<X%r%jJ)_HI!9bImnlsT&E(CTH5yvfjHdXoiAy&;=xIeY{qoM}zeAg2*ZxoO~@;I^agNSXcP)W><^TT8WAMPrM2X?O%=rZ3dw(*aKD;H;Y6TQ$fD8BS6r2q+r@!<q5kJ*Sn`|szH4u%0o?58ZMQ;meB<_q?H)3qe7ckE-=u6)Q$qaU!E_gXFeaSuRC6-Yei<X4KTrYw4Tf0^djIGQGSzY?%bGrU&0Mln+#97MCZY^7~CBQ<(b4J*-3gW<g;+d5|WSG|Q_9!Ox(C?dl?v`~gOg+WP1+TrO<+r>T|Rd3|Cs5WE1uYn?Lj=cAqIR`F{8FG<;7LlQJP6xz8Wt{&~cHSpq!;+jzjP479$VJ>q%IqMGQRDxO9{m%Hk;(ane{@c26UNb;yUy<r!;4bQ-NF>=@;K_nEOS^q)(Z_^O@I-V&XtN?@irIg7B7Y(r!7qljMAW-Wn1`C^iq-PC;u)ih)vW6!;2u2G?G)-`NQ;NVljmg)O2%Sw69nEXN%y7gD2|zjW=C(gOScW0H?-iz#XIAA*p@+)eOQ}5v-f(VbInR8iHs_W)Yu8G+LDNBX=SJmPgu9t>jXF%Uj;*fdu6Nt64nhnYJvTh@mgcDl~t;lNc?i8H9En&qnta1`H8S97d{6{gt)TsKXlaDAUrV{vJmr?jX3_zkL~?FvexXW1<y_LlK;y`uOYji<cmOs}gV_8_g(mQAlD7wx)KjmocN>Q~u1TbKlJ-4nYSiF#wT?4;0U}$QgJ~g+QskH^)LvA#-)OkwWscYQO;zj9Z)=l)^JG)HncAk(}lvuDsGrCsOWEZbflvoO`IlFCt$^9$nzjo&(JM*e8^IHeoUS_`F?)>(6F@(}-BAn*LoME%=!v$D!udL?suJhL%;Ya8nP6vM1g|<$BD*M*7bu8Km)><hj4cvMtn-N?EuZhRzYWen_<<^)V;Ti1>dv$2O69v{gYF!X(O_s%4{+An9cQyP^#@bK%lM1!!$?%rX~C>N$Kev<l{R4_rimrjgBF>Iy%S^v9h1D(hOND{!U+h5S10uH5T35ajV0b0D$oJ)Ek7@)LgXxX=dsywDMcd=LS1_LASaczn!*`w)~W$adtglXX(p@a2FIIIEf4Hw<hm7f(n!JFP4+EA|OEJ06v6Z;)Jgx^M64<Ofmz7n>oQ_8pI;9wa>&BpsC!U31f|;b%ye@{)22CGJ5A<m8u+nnXG}1|ioHBHX`>$07J5R2xK#1c!DV!Wwgvt>O;<1pNaZUPu7>S#K0xT)pFvoIeMsYz;1<g)cTf-b5-+p>{q~%gbaKxuGZ#j0d!}G4Br}4~}wp(TImng+u9U^NVeyI7n7bbU*j}`z-dPAj#w$m3S1mI?*;P_d_}Sul#q+z3CJe&yOG~KaZOFFM&8&fMgM|xRlJYDyJce%Lg^ljrHneZ@FjK4IrCFNB2<-bcq#DPCjOdt-V^H4;^V_k4;?<@W1r7${Z?>>5z4>F)qg<S<JIe=cg@VAYeoGpYpxV58TFO-^kwXSc|55DbzE7CQ%iM>;;?|jgNv<wiOtiIGLHNCBepi5dd)ameZhO%{{Z@0!V=yEW4o!9Acur_|zQCTkxkA;C`J!`?oA2VJ5ne>#)$9z*%EgiAQ^Gggt!gnzy`p4Z~|JbR`-%XYBA`H3FT<xbH%hN~A-#bH97|2?|OG-X76*k!MUeOn^KPzD%I2jU2LfyVpEBIvua6i-$3uwGATJ`WdO;zCl_)KUOACd7;+wiTY&Agl*-(*G-7FY%)i%Phii2A_5gt$<a#Zt7CI$g4buG3A{x*zrTqYhHLZ6`<%c*02-}5rFelu)f(y>!4QQ=fy#Fz|7W9&5{R?v7a#dLJ}XQAEoVf7zc>f#NG+#k;xnG?-XU4k8p;Y^H0{kew}OeM+sw*erCrc+O|#Pq+T!c9px~F-1}#1Q#nACUvGP{*f=Ev;83A^FXf>s8L#<5?Tzp^-O>&CYx&ozi?>UYvbFnakNm9+t67Vw9VGv6XE-F4X^Ty~l(M*q{y2Q#YQ{q8;H|tUrhO<n9*k1uvzzEp{gahz7ZD`S^w`GVSGURpJIo_br0eV+bhAchy(9U4xxYQ?%Ih95bAfX&f)c&05B%cg~e8Q#;R$!aUgubd!<M@|fm=9o4HQe<S^;Mj<npL+K>y7X**x=ZMfpqg^`)VM<ClW2Xbrfn#Su*HwOPpr8Z||OCYR7xrn$l(#hmAJF`1eulrCfnXM_rD9(sZ|Bah&xOQB{r|RrJfJ#<)HA8%a+*tVspEJGH?O?~ibOKYg~1X-I`s?K^POx1~dTe{%1#d;1|5WKjDu;2?=LoWR$~<xF2nfMZ~<0DCL*>9M?qf@I|kP}Cthj8z4MW7{qu__^Oo1^?GJjRp_6L%g7qgfw9uHm>k+<t3t}a`x$Rm=DHLsXCu7GvNd!wo_``bQ1Wv#RJvzBGtaU%JAHkL`rQ>+dKa#Q1vGl=~NHGFFGlX(rod8$KgO8t_E7HF!)S{D^QUvtVPT=dJB?lNpN$vH0(V7WC*ky=cFH|VBI9yk#yW~R{;kU?VvDHJ8|Q35``ep=;_v=jx{f_^~MZybqff-;aVOTk=e>Hx*MW`{>Y2gVMg?B+?)dvnRn3}7@48!-7T8|gwUH5UrUQf@3&&XDw+3~=xOkrR|T*X5`X4A*`M;s4A*35ji6<Wy=Kj1by3(@xw&9<U|G3*Psl_S8^AN!e-DQVV?URe8DT@iHyae(wigz-@{iPZ{y2`4Tlef06j>QWe?V%Qeg&O8gpQ(boJ5=3XtEZN_`bDod^s{4eeKHxusOtmgf}Fsh$HEwz;0tjkb<`vSFDLByrD-1uznKk6UvUUq@aZmu#Co`@EvC=tW+n6HE99Lyau#n?}eWkd5{`N!-^sBj0NqVy?p{avo*X#SK8rtII!erp^rzf7EIJyDR*pH9E5ll8?9GX)w2Okn6~8G?<I2=cM@!h^%;Q?5hMhG$Iu^Z6`Uopy?;F$=9&#F4K1V2Fl$3LI*gJg8#V|^u|GT_<5<kn<*d47^q2;@eLQuIEQgUdh%}44LU52&&V~3kPY;pVcIizGJAf<dpp^*?O%cx@jyS7cZrrI%m0`SWw==>CKjDX@(o6#+8f8hb<}}?_4bO#L5_)Tj`y{bVYbpr8#Vnpo6KihyvnA)M#uNB*v~%oA;LzSZJrR*ljtJa+BMoQql29X}hlE@{lE?*<^tiz^s+7mSC{ORx6~~CL>M9Y4SOcaT08nQRSgcljOvxhgt8}*bD{@PHDGks4ql>Pjlvgtf^p1rXg(T56nUV6MUTY03=0Lq<LAPk54FeMAzR@g4q~@_}G^KADVCP2qg%o5#l=nmQGpRM;6mXD$AwfhKxlqx^Jx^^!i$cU!+5<$s8YoGlxFg6oLG``K|HR+zZrL2S5IzZn*fWR8@Jy`UzJv75EjFz+bnZtN{whR(^!&=SnOI9EcN2l<mHgOQvPD-Y$PSXQD!S{RohE=?vY1zNi;^Z>amY%A(t|`Y6D^df-BBw7Mj$463X1B|4LVhkOu(VUU}KV;9_*#*DtK3TsGp#tfIdz6hhhw&6q=B)K|s{sS~xJj8{!=`-(e~(k!YIc17n9O%~HxIqI#Ih=39~+Vjb^e9v(ci?kA=gsK@^TRd~FEx*uhSz3eHTayhHGkMv0y0p&X#r#`D*duLVh+-QPK)jsa+ZAyF2ssYB02+$NbKu5<O`pE8?)YzIFHy#;d-*2In?Vg+m3#_qobO)ke)d|el0h7ok>^1F^a4sbuDDY2*)d5wwMo9jnWIc%KEHAu5QPp7Nz;9ZSJyI<Qz8nnAN#eKxip3@=q5y#Gc%t!QZD5P(;t2;CeXhHJS*-BYich@=s`2f?7mv;e!Fm;AJxzD@bw)M`MTDFN5+i8nzT9<R`f!fbOQJa&2?bj>1<&Iu{y1()3)CCL{>KP47>K4+#SSIQa2d=rZtj>}69XJ)oxLwzq;8ORj{je(eY@^5!0WdQa9rcN`LVMcjhjYs!;}3$EP6Ch4s!Nme=U)Hhk&!Vy!yyscI;!X%2YD{O<xIF)0n2>8xoT+pdTL{n3QDx%vCG}7K_;Bz!?i&%*<uWSITJvX2A7$Oz|3;*ecj)sc`73n9!~To^XUgKxhVMT{c1qIX_`EVN4|Zl5=Ca&Jk5OPBJH)H#f*R6Pr+hXan|V>GD2JtYb_s^zgsinB9Rrh*00Y1K-P}H}gc&S|;uXT&soELiO{?C7LFR`~n$pZ>~(}of`hKRxpeqVWJQ`txe2HZ2afFF0!3wQj*J55O-;_l{0x~-_^^lWTEn1nzB57)Wgnn$G5z`ae9W?)**Y!s2s8sARwYiTZGjpgpqZ34g3}{P|P5E-&wfoFcX2<f;(s0YC-sAM~IA6%ejQ@VK()f#kzG+L4fHK-y(cp7yO}C+Q57-`|wbZjkDC~S4??0@Kch~%UP9tg3^tK0B?j})LRT2S|Duf5CebKciH3?v|y9#O@0jJhn7_3*-zY<d8J(31YhSyUPMXLrzoR}UFGPK^8^0FS(~b*m?aCoDb0m;HxVSmPNp$a*R#q_^9mAhqMv96JF_C`r-luFd?~y5T&mCrbz542)0hQ#RwB%up_s#`A$mChf>XLC5qL{XXv_hZNN{`0i8Q+uawkhjn5|A-7)*^=w-#q;_ySZcIcJLY`Hi0Hdy&(vZY`PLVyY~#KXNi&kiV3cdQSSKrE)*#_t#&x5u(#Unn`Sy_0hll)j8RqDsK$f-8A$mqq<0%fa8Zdb&wz%M%|gI$fqWo+!A53i=8h{&0@!FlY<9Kcow##A0%D<EZ)Z`xCiVqYyjk0XPc3sJQJ>lol1d_n$k+9#ZAr@f`(!W6Kmb2PYoDxs``US6gWC_jDK;B;*1p5s<_?@*-fD@iYKvB+27pbkoaW6L!mpliMgKh1P1Z!O~p`DWyP5ffs5%Q`mwByk}6k0<rAForE8k%Bw>tfA|a)d#ceLp%{v5yBG6Haws}Ee9cz|i5G85^_XF)Ht_u$CmpdD4uV5p1OcO;MnHON+EV==@7Jc@Lok%8$yT4{hvl!V-d%*n~fnY%;2FhB9n|eoO)lsPV9F3er?Rde0(z$c1k<5c-$pNH)1wn)|wG8+(^$+e5SPRJ7ARw23u#3qzT$M!LXW9&8OPlL|XfJE|*)v+^w;Gt6J#j{?-#kwjjc#Kf^tQ!xMBTssUWGEOU<OqO8F~G+#vlma;gvh>@{-4YB@15w=FT2ytWIHz*Xx$%oCTsx9_~@RCFlgH1+^*&MjdtgHnNj3D;H3oJQ69a_hQ6qclG<6@3DYKFHMuqM?UnMo#K^4`0oOYQT&mvoZ)}dfmeT;vIO9!vtH^9R~M>y!wf1c>Lvwt7ldl%S+OB%?hKs*cMAk1<N}m1hlupEsJItNQ>~LKYeAmnic*Zt{UxKl{y1eNzh2Tik!QiG{q+P~2Cy$wD!d!7oM)+i1m!JdM}EVX_~VJ2cx)}PAH>+>%*f7++zLvGSoV#L0?J^F!82HTMpyd1X&OxC+EdknubhHbaP1r0cRu{DY5^nEfpXC?oZyTEM$_CBmf6k|EFeMo2jZ3rsYsdkC1(C%oE>&qt#}Gu;JVrl$y8;H%Of;r9K8JpJ_0c<CFGG%5*RLVq2*f73xIenffBZEy@2=j>=4@Pido?VEca@mf+zR7P+(%r&We}}qw5fYjw*LNVd#FnLjgQp(I?E&j(9w^;UbSSEucK&9I})U&FZlRmTMCLbvKeUIXF24T>_p3;+~+0ljw2{8%V`MB&FGMV`aw?o9`+@Dw!gQNTB+U%z@=9taTAx4hk^en0P(*L#ekLEYw}fw85Wa;YJR7xHiz8Ama*+5Tm4L+E11(yxUs&v8U~&-@s)P3sD7a`im<O?|=u0FARTJht~EaNYPpgR`na`C*|0!vfsHx`X9GU7a44K0>#kpB^y&#8oQHrM~RXJZKs^)0(ez`4Pp1SBzm}+QXnS>l&e2z<zuie7yidgOIC~#E@;*jEX%%s3=tL(wBMlZW~P9?&G(}0`qeDaBS@Pp!#Qc~;8+#uZQX#Uap^(s?TLFu5X;eArMm^@j5Mj;(v)}FuV+<VQfboqEZQ(7bdbUv%bRXDXQ<V@<%QnEm{|<xGAsilc9=j3`9?K!s2WY4kWT^(6-GIY2D2o$vH1TZv-!X~FGW8s;3`HvG5|?)#DE5)V#38m%oRZa#iNEnzA(_vzhxBN=jto5?4f6WtXX}H#btiOL2G(Irt+0s)#B-bj>xb+0Z&$u3|mu5bmyU6Q3;CjWs;*C86MkRGTyPZqmx6?5d&ik6BIKqU4IX39dpv~tB<}esDy2yYQSTF<OsV$rkqKt{;B!{b?)%hYgGQV&lc?jBpFA@Wt?d9vn^7U(9%DR$zv5$5~VC7XE0GS%>>7iFy!#SDg$7OIlTTIPYlJ>BP_~`PWx~|X<}KB`g;%s)z!knOg(G1kaCHkWRPFk*IPf6vg?S=ZK(gV4@~olet&Y*Od~?wvN>2Q9Rg_5qDErAeD8H}IX!_aQdBRg=d(MdXWbJavbJ*0QcGAYQpNSV`p=P#>E9etO6X4=q&h6?QAfBt7ASlo(IE+oC+%jetgM-rBR)<61hfc=Hd4Ry_SV4S^Or>wa=7X?r{c@%U`~j<UrTaChfBE4h1me;CJA`9S?rYC4WxIthJT;AMwh<cQJ1xo(s}9S8Y2S=R9^7}hQQ}2M5?ASUS~`AY({HlVlykBHaMe*5h~Qz19z80qIATXOx_ImpId+l8b3#C$Uk*a%yIhIcD)+hXY1xDK`TrIlOQQ9qae7<3`Z;}<*ci0CyU_jLPLLnUOTO{^q=YU8j%)HPbP^7DA&+oXom?^26A3#`Xy)GBm$xpNx0_~f|u$gq|9s5Gq9e#Wi`y1S+<Rn`?q!x7`yzZEqpD&fY`<Q-wFx@%ukROto~w$T$Hy4Q%Z;YOFnWJ`;&?YzB?M&-cmX2_L~TwozWf%tzTM6he<WKRG$j1p_GE7W#rk)7?w{{hxuj$n2Nl<72iuOYvvc0%PW_l2xc1fC=|qEaB$>UTlp|;Xo)ia@Ra9F=bwJp8P78^bJpY5-KN4N!d#%kVKQCmIFamsK&`FGs_L%&QP4C<K@x@!MS9-DvpoO9)-*%2|9wf1N(X_qu^O2dXtW&Ih8oUIS%%mfOsYO8c(Ure0~G*TyW|3#+^{(pKkg&~Frl(gGf2%LKCZvg1~?m=U|7zo+_`Xis}o6K`U4pJ_2sh03-Ak<R2c9)E^M=CUAQf{wwS6n6-F&}OkP~#n140!aFeY%Gy?qxN}?n!S~4*LW68)r{2B!OMpfSL<mSj?4N-WC7PrJ`o<t<7<bmom@P4hrf<1(UwtfviWt4OaO+Sucv#3z*X@O8>q&W`a6m(5-SuP|N4T?s(EJRGt$&cjer*@{tWK1K=)C)p&*($jwq6uoK#aLXFf|ay(LeMndu#5QVDu5#<|EQb81C2lwyxhbPP4tX>qLGe8BHBv`#uPr2uBg5vb1X+Pp%q@5^H(E+fP>?UBJnc19U#{cb^B6doXyXNFA~ljQ*usSRS_(hV-~wBzImBE&+2Wo-m!oCFptCXE@*Gb4VLBrq|~ZciM5JO!o#wCFU5rBhX(}ua`p>pw_+rRP4!Z1glR+YKFvkU2^mDi!x+#2pbSDtXOk>HOu$x7GSzg<hH2+@dfNoY$kLqj`&2GpDtSEPS2)(;&?NiyW3N_Dusqi_-_o?eOZ0m2u5%W{#IH6DI2rC^q<oNP#h<c;nh`wdyas@Kr7G?c<V(Vi_X3oVd+cE#gHHt{1PR!6xX?crH#vFpehpw9%>@w_5wchwup{nH0rhQ;%2CN^_XInS$mO-8Ky5$Cj0hWzX4p`mFS7x?xUa3tmKN{?xgSxzWe>`?mQgc<#&5P*KFIK+vH2}H_=<(a19Y8mWS8HTWQMNAqw8HjBH92Uy3tV@tIf(q`l8fNMFSa+5MGlR@#WY7YnBPi6#4@I^r(!v?{jSA*YDtxR7|-(-Wz9uw;~nTieHg#*Pl|moY{mTDxhJw7qdr1FYhmV^Qk~<5v58Za-}|j1aMJfjVTEgI0W2s@U&zq_OGAjk#5?P3X%>^fMFnNo{_#hD4PE}-Se=zB*aJoK8#3aF0o%fP13mMH1Wb+-Y~B;RMYjK%{prq^hqbKWt8&6kAxPeL0YUqcnX6DfI908HUsyq-D11_xV1d^ppT|tBRk1w7(d#jj1Xt-dFYk@>@mnWyAq^fG5@^F(;`+T;tq|&DJLRjL_|ZoU|r<@IJbYc<Pd90-j7bmX!K9e+1FCrm_CLzf;NQ3^Z2s6ZtCSA4Jzp;X;%dIG}mG&#F-`6j0l|^^p-jjEW%u+=mi$-**M1`$YK{o!~K;ZTwo4+fMwAZhA9S};c5N;R;&z)_(u0*6f!rc9r1e(P~TSYm^Xm@NuG`OIBHa`vZ7kW9lT^r<1C>`7(Fa|ID@k$HBC{a`$*#*v5f7~bxJ#fbX8WSQ8uYt^n<*y_->uyM*GV>%n0zIjLXr;0gPSXKlk`#sC8(o?*g5%E^9UI1~L!G%LkZi;N(;o^SWWO<JtLwL+n`mUOhp)DMw?+ZzXteflP|)gweE$-~x(-6mTSzuFw4lEL-$v^~d!Q20DTdUvrNjANO<Iv>SJm1$#re<@^M7E?pwv7>@dPn!*@wf&nXS^Sr|!D2t}2Q72x#7)qxKk2;1DBT-ZYTt3BkO^-}@uX8}Yjqv;B6!Sg_OcB#R)9ZPS%7I?Dt(qr!f-MB^mSYwR7O1ngBSjQOnmTko6Xe;Mt{vQAYy;(1RJt<if5hD!*e#!}M#cf2hd|;rrp$?h+*{|C&X;9>*VyB36_Ofgn(v<mO<WiZcjjJJB`p`RA`sH;&(SY9-_MC!9uB@=<^Ws|wR^j|Pc=t9{E^**G%KADX;VU3Kv>uA96Ov6E6>E7UKm{Rzv|vN(vJnukwhG=w}!(g1dNbq7QDAi4q1{=DK0mWyv)(V$pgjVMBuU}j96~h)_DUJ^WesE+L~|L=6UUCe;9Es^5EeBZ)`p6xtfHDdE(kwOw9I8e=RDB6N3VTbW6%bUOO#3hitwHHjaaTw1sWs0nlr`K#Dg~ib|J0lpE^f)T|hgwOf>`rvo;K!26{7J%0&8gW)#v_+5^d>6Zxs-6G#Q5LgiO=kZhvR@elgSM&rq=-3b?s&t$wHI7;;W6foCCQa?15daxt5Mtz>gnnsvHMs|0sT7@$zk*n|)|&!>3hQ4?1j8KeR3vO5;%UrjYSn#vZHl~al_FtL1A&^ru;0jvD%WErO<-`M0b0ma9aD*w9UY0*9hw4%;HVxFCEk9+)?kJEEg|`928q2m!vhp?NGYfUHrKezsoEF}VnUe?i0}Lw>fn+f#lYYF*!T7_u&w#I8KF|K^1MS)kR$@2j+vlUXORIxa(FmCn;AN3#e{aJA3CK(WgoE?ug8kUlVPp5KC4p9{5iy%4>Oy3$CLNjLG;Lr**$O(M7Wfg$45^l=W@qzP}Pyt#d_n%z_nH?-=iFZn6l26R*(WzR9I0WNHMIWXC|vSV|AF|PD#QQ!*H<ic^y1@Tx*5g`-xDwYJvpdn%tgXgRWn^=|g=e;cxoWuImqT^jV<QRsKpRm%1Ze%SDLwLFAh1bF*H+4S<osyRB6sNG#%P5z@jS+LRQJz_r|wo=2Lf*gc1{-pNU!K~Wf3P_8W*q1R7{RVR)1qdAcg5qda-T-E8r62gdnsqA(LC{w-X%K&$2c`*42iM;?X0)aq-0R;#Uh+sg*WK~;f%Q<9xGFuMeklw(p&H@W^h|<0wGN3P#_8jiy6Wr>7BC5LmGq}i^HvGs`f-d;V2?PJMl5=%b%%x1iU`4DY7rTYjD#$sqyWAv@2h4^pDl4;UENp3-w%Xq~gU75+HcAm{^_^V^zFM~GXHAA^#Vd;3#2nPCi~}tPH81_vEBSB%$JX;q{8PQRRvr&lr>!nuE3;nG>x{JjQ{Z`v4R<tU4#<aRM=!r1K%YpVF-Bt;cDaEA_vADzT!R>XoYg=um7vQ#CXT@>@IORGB~bZjTh$2(xE}>yRtnXHGgM=}LyjL#K74YWJcL)`dgiqo&X@1(+mNV!D@5{>f*Tm73%ZaPL;m`R1p0AQ_S5agC;lYJ>_j9M(>X}v<-rKuH*2S;5$6u5yx$7`d3`sLvQ+}7uIUeGImFx##Gbh~GT;PbKmm?TsaB1ALQV=Q7GxA<n~Z2=QEwD`nm!9FLblfui*DpU(ZUNWvQ&M0+)>c2FqUlq{2MpSKj<X2b9X%G8HAQI6<-;FDmQ*s)cloPp$<$2WPBSvlK30yd222juKAp%j7BI~&Z%PF{3Kl!g7(#<*Dr+wA5G}&ZYFXKl7R8zoRK35nn>PaDsiuV@ZA%kjBcU$Uy`mmOrJ|#t_tf6CfQhVdnGqQwnIM{IgbHIVov_$ujcG%VhS%glG-esb}%b<iHyX5^cIQNTgCaz<Zrznw5n%Dj8HtwmEb|f@BCGAky;x&xC1I7{+Y4%`Btg?5_yu$?GT3hc+Pwr%Bu^q5lI6#R($wQL1F39XrSYa6<hY8C0!;t81_ELeQZs~%!EGYSRDg$h)t#E^csy~YqzbSv7IRo*%wG25sC@pAx5LCfX~{zV;xx5DFBf`6v4c4E_4_AhyJ6z@B`4va-`2G;D3bN4Y|xPWC8Ap6okz};QL&s4iTNh4UR8?bAl5O{LQvF?q_vC&+c0P1jD}3U;jb3P#g2f(W88q)~L8kgG0dL-sCxuJMJyok}<{--Qx0Ni+{jGScF}71KOC0eDdL5`?+Tvq6pvzoT#_ChVR^ZSZg#IDM@oci(6Q`mm`+DsGLZ_#jB#C?XW5qLoT4CMiT)gN*gpHke7oW?Ld8*5mIlyKb0@LfUY2w^C3_J$Aj`A#tT-vM%Fkl;w%r}ooM{pZIg&~RFISSYyMpQX87unZ5n`cD&v--Hk0*u$`+dRv~Tpy+x8}Ya2kJmrDa#X;RfBx89M&~kAV8VFOVdz<SR%@xYb9gtKehtYFvfxL&@d(co1Uw%~EQ>X5s8cgU5Wq7u;skm%i$`pX{~3uqi^>Q%`@t0V@#&Y2gr(J&MW1-wHtb#GA;>(0%sPABhhTkwmgJznF1OnU;w*-Qd9fCgsHAZ4e0Qc5nGReFd}a2_^t<Iubgr#2qLIFSH2F7lE<t?upKk<!z4(KR<a?uH;e4)=R8xvkn&VSiD+UnkM8grZ)fssPrcde>!zXH{VxA-N9v~8Db%{WYoQGSswoGx5`y$-~lTs9X+&7cM}&q^$(CGuSkV+oq69ZGNA@!C1NvkKq7n}t0x(?gLY@}pQVL&#9_KG=?OmC(a++rTfP5gXs7r;?d&OK4(tNnrf^FW*&RO&IR_$6VBT<*-*0RnzRA`rlPF~MkCv|x)}%&LbfKA1ZC;8w7zb(vmvIqFgvSagbo|sv5ZSHJ(&zuyfCvr*+fz=m960ZbQ0h&vXFnArW<0RgxnX!*u03o?Y1mpTm?!M9*@|c*27(}$tF1#bJ{=g=zfrr7!Ld3!TBN20i8$)US&S}w_OxJ%Q{KV&Csz7EojhC055rG7$TV~W(MC6NqtzFV>!bgLhfQ)Oba^qv?&Iu9HU+=7o7hbP+qC%)t1=6UEw2b3uVU%bs|CD;@H$SjAf%KVo9QkSrc06Rxnot392J0~jo~g3D2bySS<PX3`r^n|@=b<@<39fRCKUQmd_uiJ`IiIeFrY*#NXxPb_7fM|B^0qzEeed)#82n0Z^XsOjQ<O`*=<%6EdafdvQXflKu)>=>%YTflm$sRwQ=O0?5+U#g0b=+^7q9lFmtjn6k?JgHPmFrjR>GAzDPx@KsM@vEgFI5FjP!Rri_|bFJ_Mq5VuIqh0{VTzcmi2SfmDAN;2vwfZdC3=+hs?pFj_$ul<^eFaMgNzA3oB7<8#zwU}_Y#oSG5^Bt5K-iKtzXEU-)F^odkqY@Z`YLE}obVcaVrTEY1E8%34Q9X;IKtGmzIuby7Mh1U4=I}??>kdf@JI-@hDGW+A3j4!$CapZsq1Lf1{aw?YKmObJP6xPf$-l4?V&W|uSAY%e;=b(`-cBtr6619O!k^a~fBK<lk&~@r!w35C<bqbnLB@C~h6QTj0w{LHKeT%a>PWvvUEy8|IX{?kkQVR@9ghDaRQs~?kG{Jr6RpkC!Ww<@XzgR~7uhVokgdW_GWy^-s>)sxX0;&crN(s-C07EyWSZuopIW;8-6W_4fHyqz0-RhIp=4<&6_Qvrv=pKfE|t+MnTzD+Q9Fo|x?4ZdH9C)7Am<|y;gZ2kFs#K+N(Gq5H6yPb_V{D#HVk)JBpU)!z}HBDS|g5jwp?1Ymyc<TVBfCZ6WFB%?VfBv1WgD)wk{ofzl$g&BIpfT7_g`jZvpzKi;e#Pz<ug4A)f(`8?7VmU`<>RV1v>cP8FwVJcST;F*N`9AqvV&O6jH0b(sdRcN37HeS;=B*=QEq6eL=&;i>?M2ea+h9fJu4l^yW7ua|`ShYZlbZ|5ovgoZ9{>HB4IOI`_=^JoW5i_Z^U`ptXXzJv05@d9fCw%yzxJP=FvLd4vDUUv7SGXYt@U{;fnMrTq6fWtJ33MEs-KJ%AL1fm<<@z4y3FL)_74S)kkLiv&FUAf*w0t6V29?d*eEQ?q(A(skm>b97{3>@UHfW8RlFhsvWgo@G`dI&e#+7ILZ|D#R8D*~}>5cwNk_bBm<d)M-)whDP02#we@rP4HeAMTH9zzV*FInz??7xvQ!Eu8-g`r9d^;sqD=!dt4u*PS5S7R1#h`)P7UpRQ{PBb^c*U8s#l$~OJ4c1ie7iaoB}`59MBN}4sfSbDD~fZ{5Y!fE~eI%Wx0WvV@b&s*q;S#?$U*$MQvH9C}e0JKbDUjAK1GN0LRr+GY%rT|R<5-OSo`ANuVDlaumUoCRD#kCMVGo(3sEZNgW$maTuDr6b8X$;@+*L+q*)axZ8ku#R`1s(Fxk_69zB6;yAD%#eFYin1=PbHr|^R%<GDF5n6nQcOxz?ShVpUkoay0~%dtd0OX{2<VZp2k#;??aZ=&SkvJRJH>`4E|BMy%6+@xC#5(eq+?_X(q%zf-WDqtp+PH;jUjR%#{Yu*dLzB#QqHhPoIB((0M>3i4|~z#;WKLvsm31_UJx|lE*k=?9bWOizW$MTD3so+643{fK(hPKGd_VAqgL>U1m_xE@|F^TAYcMZcwSypqjX*QBVJ^+;nwfIMu0Rq1qY=tK^oZPMg@0Lr(5|oMmwfGQ#0w%;&Pw^qDPL)r2eQ!`Y;e;oidZ=dGoc(y>}vDNokpzohcGN;+kqk39YIfYW8ux5PbtU^5V`O=|tA!8_R5tf%BzrP0I3VjS<2kt{lwC7F-+SonH&DUH;0uhiOk-x3jqRkf}e5p8vF7IYxw#&N5G@UoOfd|!Wyacd&Qr9=ltfKudl5@al$2#+HE`gcs5b4vYgvC<A9wnY}{?s-IB+>b3pVeaR{0o*~t50t<Av7-sl3?=D>TKl0OXHi|1F)}en`E^g_^obfvH80_=%vsl;L0ee*=O0R|3HkmVu1V&3&+qhu(OjSwi+-c076un57V~X%pCa(#<`0amOzhgBVNv5N=&GUoz({=cfhOu8niQ1-MBTs!3v6JetZ6QY#Z4O!YGwnW6XZ8M2A_?naWFc7@E5!}lN*Jsc6!83yDjoZwCt`j@H+@*1S2S)%&PWJmiKsG4xBd~M#QK`1f(tjMi`z<6%z*Nn5kLdfgX%iSGKIFnYCrH8q5SbI9hhlveXmWxq}2-lApE)UsmCgb3kHP_w`s{d)1L=@LxX%v;wK2ko++*;T;mV=#{EW+8Z@Nn{Z|#jWENA28l8>g~Q%0s{((Rj5i^?5HIq!m+Cbefe3FYy9>Zz#*Q&dvzgUHI_{(Ns$-UCd3+$ZvND8q;o*|GUldje%gz=>5)~By{fXcvT<|9P@RB+OqNi#vDnc){Dj~`JlUSkY)@*TR9ZR)KR%1dc&c70LJ|2mq&rA$F17;Wk(nu^j%Ex?Fh+#aG$1+Hj3Q{!5tUurnjs1ZjGkr5hO8QQ(_a=XEa$(CtCo|4rINN6&Cec*HC8SIAJ`8Se=~*s7GFwSOv}Qj(IV*U#%yRh21VQ|a81OrZGQDvN3&-gK{m=cb9rRl$zl(T`9qhdPTf!}k(8(`6Q~*m}ch4z)j??<iiXjgj-!f{N0_nH@huD?3Ol}^gl3-i~s<aP)C;KUiq6&(~v^%WI9PI+^YMqb-rxw(22OCk}!Qk|}k6<S~8EnIo%fs1qnbe{yRHa+gi3?P0Anr{BGom6~EQ`y>v~=%I00m)WX%zc_(Fcfjzszq_2-F4RzNKNo)o0Iaxu=bhW?d965+#=nWRi8-<wkVhxNVd3Iji@V0^z>QqJR!AQ(c9ZSvY>~BbwHe&CX&(tZCqHsOc&p5eCkAO=h$LifmKE4i+-d;Dn+=I60#eNz$6WzqWHpNrskTima+_XVH$Gr?ggCUXwkf=E4$L%PKzfl0bQ63|AN$RzBuZGcvGXA`$n}-mrNmcmZ;guxLF5+4*uFUMd4Bbg%DAF^jH*hy5%gZRIANeFp+d2p9st^h+rJ{_KH#<D-H%$L)bxE(jS>kwm?JV&Y~NY_tU(XqMaMEm~BGmsVXGwLICt(d(e{O@Ax2s6DNeI%L4q1IfD=Wl11N51`!1gLgM3I(y4uan%i#;?&jM1*>uL4q-W@Gk}{MF*go?Eqmt13@E3-a}zP-^Zx#+)#o{Pt-=(aY*;liSNo|`oJ$0H)2BQKymNhb6J_M&l33!6)a_f17mABoqq?;!ZzTkPlNg@;Su0g3n67Df9s;>XIXKm7hJtO{Muxvpg+76*NB^kdX^Vfyp>6fFO5O`XSX{Ya<M`@(cc<7!ZT(QB{yHNM4D5l9%4e^otsg4^`rjx$aipb_Kp10Ib#EOXKM$<bXb4Z!;$11MzqTgJ3EDUg{S$L2yj4UOiMKm#G=EgkmL?Vq66t3Mx?06{*iX}TPn*X3H9V&WeQtS^qZ;d!6t^s&A)ugNE-hK$5B~xM>s0jUFR^`j`<FVA2@4b#{~!4$<28rGWXbCN%p)$IAUYgR?DAf!c6YshKZ$+7>xi+)m?ZsbEo-385N#CCg=Piu7}#d2RwRxXn=}fv1Me+cuGlY#5G}G<Ov)W^gq-rAXMp74w41Ch7Jx1rl@W3@__2Q`cfF4CF#3{mpNs$+9!Q_$QTw%X*{c^Ni-HXZcr6dO%jAb2n4_kg4e8Tlmd3G`+U4K^0$M^UxFag84rR6lPfp^SHkX243+#UK+DTChCLW_L-Y_u8vSHBv$6-(?`CF2V<dsoKCu9v;3X}S|?h++wUmrdP4d&uy{Pn|KPx3=d{-1n{0u|ny&!=u&MRx#x)vDey2!ka6Hc`tN9>LfZ&jExP&4Dqg<GS{9AA!EZfUqGk*!p7EXF5QhY9zasRF{6JY|Jsbh0UWPQ4!fJqjUsDb|n#XQdx)?|8n`Kx7V9R0Ey$2o6%I>sLCTmIf@MOp+SLaG`(j30%dnf6G_W%KLfM><UtsK;->L9KNJmcI%>~DNQ|32IL|<+FW1^|btU=#nt{+Sl5I`}lGbdcV3@Dx#z+q>KZZ5d>^y1*G5jV_Zt4I6j}vv!4%JoC@;;kV1|uApOEr*~3~|{ns3N4V+>C&v1Mwh4<&@N+F@$BVePfzjh9GB%`K>cwfKg<CoKJSH-^j>f0mpIa5UL0#Gu}lDGEcR(Q*q*I$;X$8a>+PVq-5f&f7Z3IgZZ+pCQL?+cKaJ=w!~}nw}^c0`0J>o;zxH|3T#b;DP{`uX)#abNEOrm>z=e=1N(@N`V!Sa4yRJ75X3SCn5iT`0s-J27#(C7sTffBa{#VVBcD>OS{+&yf>5k>5;LHPHknaTkQv(Xqo8sgth|s<!o1(`@n6tDb#3f+F^~ypTSy_{aWpt{-;XhM0zeX|H>fGVZejAr=yT2-2lm^~XI%ATRs~swtbg#W#@AXzOZ1j|St*=9nmJ){tuAzcEEYqiJjZpx08LcmOBcQVzhfh_+dTC@Sw0f7jXrVKo2ziIjKbK%plnqH04GYKp-y}D*=_6f^^4{Dk4>E<3eAcF13AZ;(74c6jamLxeupA|6y`+Lc)3t~A16WBYBb_|ozY=!4yQv4%<m$s4xKS_LjjxW4}~IA`_+`7&J(_ovh=hTpifDW*Sbd~!eYh1#UtVF5h$G%5XmU=c9-}d6K}EnuaaY=J$ky8wGRTrYbmkS#1{Ey6M_r60}q`x!1w88A+1kJQD5&?LD<yrV<=BxN%NAH+0O2M-Sw4dLn56_U|SkwU*?T324zWP99`hP+$qeW@K$m-Xc>PI8{i2C<S9E3v5?{5Ild;_O>aC$ZO4+^%Mn~+k}BYLiJH*<D&}^FtF|e(0jGzY!XR9I4snH^dV?HGT|Liz>};cRM1I8I3|gDIb4Ou%bx<7BA>Sntbu~1eSLA3bf;bZ*6q%+Li@2?;lqCbQSYnan=Xo6?^E|T`gU%4&%NbJ6Y!#ie6m!&M2zdda=revx>%%}?ihC4*)~Dd3e=vGt)At7fvhIH|G&|fcqCO>{easddNr$5U6J_P?ABZsoQ|#jut0Z?m3^5Rni@KzX>C)dtcu9yBgX8%7zR~az`|GYC8W<8@OY;<p@-!o7@GCq>R1&oa6glR&1E5ix3bxRdA9;sJhhhX`(uKMu0lck`a|vBizAsoxC`5$4sNMq2x%@)J_$-fLXOdgokHn$Fk<?a^AK;OQuR0$m(pjB4ukE)s?mFLUJO$)t!voUiygIM4r?63QsELpv7Sbge$V~TK{|cb0vzy712y3AWehzlV=*bC9UOWJPh-wJr9KT4nfugT|p#R*<7SBao^rvnK467cH#IM#%9YOFzt?a*(8eLcqZ)3ex<<(Y$SXoClDt#XVr9#;(Hij%r6hsB;1CcMyof&xxEk<rnr7U&Hw;_?Dz!93h=kjzxmyLjWn@Lt>(NEmjTc5RM6jyu=W>pxQ+t+@<EX46+vyb-e2DbL9#hZ=M_rR8<1y-;*P!ARyU-t!i&kuKRFom!SG0TVStjqxlm7TE_{N?Sv%SU#N2JYRa@!_S17!)i30Tq79Cn5qyp;=^8-)*olRZ^vH-96S^NjpCsk~MTNnFuhqxroz}gsvtjev)=x1EfC5y!6viB7EBvkf!%NV&B@s)u9}7Y{;$L$YlHhj@hrr&?*VJM|K6}Vf!YGlA_J2ZNO1jmth+v8g`=HcMjBi<mHl;HUOMQE}&iqUE?4d4Ng=q=Y%3F5g3Mte|Ei0*mYa~3EB;)nX3H{Cm)@|@NPHc)X0V~1J%(F&C@qu4LMv1C+7o-7N&aa(H4N{_M&ASn&b16lo95QHyaWki~lr6UhA64^!Vi4?m?sX6dMdjQP1i{d}pLgBkL!-lPv>$iy93t3(=t>;+`9t3NR`2Mbx*cixKOSg~pGIcrdcELIY2z;(b0H2kAVF-E}auZ0^Dlnj+mI&Y=O)s^4rgnXAfk&heTWnavo>F->bs9no4<h0)_cZ1k+$MGSX<{78;XgJ_Z*3$9j@zky(|#N@Vobk)wJ7r9E$CQYX7b496~*n>XiP2*yYj8#1^@b}S;)s5HLXHX#6fAal>MP(3@jjFTBO!pPDnLinsMn7CLjd8;@C-qr?JtY?htW^Y*E>;b^-*1Gw2vPirRW+pbDEc1k4*?fYk6{-;nW7<biWVmXm_^l>MoX%=EWqFv1OIN@_;LGk-Ow+uIb16cFv#tgcME}Wn+^1fS$7H4yXt!NbY&N>06`xF<Nz$DMOaLw7&|p(WLCK)6yK2nHU(u1^uNr+#C_j1E@LrJYgYgWBOjwjE#_lc)ye7hBmDcRu=Bck&^E~7(W(ktcfzP@jcsTF$xNP0-ueN3`Vx3+<Qa;1kEf;N@dazjn1-(%ytOI;tVcgXe*u2@SnVhKMd23Ie?Qm3Wlm44;|TH`!%sivPbo*J`N8!EV%(o=!B4mQBvQ=Hg_xq%KMe!_;eF1XlGy<(KhJiwh__EEJ+s?xEz1PrMTkj{RZ-g3;{HmMEeKRVAobGA>haX-Nx|JZQ#WcL7@KVRLw6N8oK!YA^{JieCU1mG;xprx!}(uKtF-hpKPzskR$Vaemdj=pVqlhG3<994Y{qs1<f$_9I4#sUnou#Fa9L3lXa!BAK=>{zhffTh$Fktr{53}0Gc%TvKiy`iYqfHQC!e;u5ml}fyS5V#vLGRtR(p?nR5@k11`z~E;q0r1Kr{K0SZqXKPkYDvcF3=VNyPt(HN6$6zz14JBZf!0>@*#~SYwoXS{g5^V@g?OSTZlhG8y1og-N_jNlTSWvW>earQ#0#KFQmY+Bpgredx#kghTh)|2ETRy*>MY@DX)7rSf*gKFlj_XWgZ9?P!~Lj<Stn8~UP&HpzhMveWLB4?lM=QgJUL9>YldQT)UQt=|x*F4&godJ8^6K~|cWAPsItBubln#Dye@$p)Qly`gTMP{U)K4CT$x0`fW<Oxg)7$kn-J^`GGo7s+)Xy^1LdJg7g@GxqP#N}Sy+XEn1?cJQHOXlGnyb@XWlB*$FW$T~2gFJqPGn!tGTAdLDdJyCj4vBO56Hl%S9lxPnt5B1c<O3nNgQ)DoV;YObj3TA?pmSP(~M;uwzcOqu5hhqk@oR7W}8`4sgOgV&(0kg^e8!+f)FH<t(C@6J9PIw!DG*Ps1J1(yu>4VBv-~EGPa_udE`-Uk!9dgU=@7%@IyTB3PtaO6DI}iDQ*gzrVt~wJib@vW%uA$nY1z?7%;hE>Wr3q}&o{7+u!$UbmjKOi3?LF&Y&{xIK&hTUNgy5!bBjxa)eyzMeH!-c6OGQxGAseHSq8IM8umK{JFm%ATXP5rH5G=GEpNhpgF(?leZg1Oa{yY}|H3{*7YVpipuP&zD9CfV-KK+82A!_Jc=60*8-ZGOCJnlQrE#ZH_s1LlZB5NL$z)_t{oar-8E4iyDYu9kJS&5DcNI*6ARs|i;?4)c1`SkqiLP&+gBJxiMndZ3k2Jt>p`weqJ3LWj2HkqZP7U5KYbwEP0W!pn%8`0|T!~7d+A3jyk%iRqp1A7(K8Z7Uv9<nir;9x<5u$d8YgCve>_OAfYso$<3GAF;mI`L$cy%Lf(zUbn_)MGh6rNbD|=3G<P@jlF5=Y6LNR~62c0ih!;Nt@x7(iOFMo`%P?d~X6GD@VoE$Q#=Im<lSf@-~{bnrJUIn>j8V>tgKu&sUrweW2)DdkpYn6<~>^SYWMM6DBPx>dV)iBWMG2?y5YZtTNa-#Ia}(BIhY_!WSkIy-h1x-)8;b+C(}ywbj%T9ZM$=JPZccc?ZAJ8f%RL1z6rMM2(NJ!<*5#Zox%vRdx=~78v_QGLUm#;V>xM1;VuL0wP^Olo9A#{VPeD)}>3@kHQ$geu=hqc(zvxx5*hcl~ytlVObW(M_ng35KmoRcwizqu#vV9=M(~Le&;LqX%lJDYP`SvqA*GtK0Ule)kiV)Zc5TEoFz#$j*E0Qs3)tDA+hW7*X;<}c8;QF#3thIC5}-hj8C)6{EF0SVQRr5CbGnDnMxPc;d3ib8hi;f*9oTi*7DLFru1sZ!2Fvt&JC-Uldex4I|@X<b@2Q9f+m(zdeQ#Hb%XR-$|Y#}2OOYiEE7vH*h}Xd;wW&$>r`HKsA|Gg<fv0`U2Ha9gu2=NJ8HfN#L-kbd|Y<=6rxR@Gr$b0ps=?N8&ND{NVJuCKP}4I#CWW<H!H05YJ#4ad>jX}zDml5*K!bIQ|4svB7B3CmM+3I`~u=N!7X7Exp~vCTur_nw}uJ-*)a?5XD+x=4+F?NYFz<F794q%2|l$+X89=R*2P)75|)7wk|&ki*<N&*rKxDyevs+q$Jr**JN~M(`}#a;;{f$E&$?^X>Hr?_qoKS=pbF{Hhf(%jL)lNlzqvrSx%a8+`ZZ$IEw6!lXOPj5?!H!qPqfu`@3#SH!JqcU&bE-fM5~`AZ^5Txdo#?atuvY}-y6$9e|flxM1mV5xeoBgg^$CO128p!;%V0bnrVfhWy!af2pN;0eU*9pqU#14`FvjB6qq)a%76qTzNF>=CY{Z3dvq_Uk=j(Zs)w3GJhVgs063=9#KuxeNLx^wN+7!5>nN+9`Z7RArDa`ATdFN1KXL3YZaVj@gs+12Z`fdBx_<Mba@Ro;QlP*3StE>~D~501&{14iN=GoeGc>yn|HJlH1&KUS*^(qZd!Xzr$2$9f&;n5=$zhqGf_1puks^r>ckU+YuplH<1)B@m5xZcm^qZpDj>Ifh^ep^W@iI~p5Hh#j?roYZYRaQic2nvgZR^aX+(26UO~=xp>v`=uf`kU1!XW=-Fq{;*J_&mR?Kw2_bpblo0xbcHGx4rxJe42b<5<Dj-wtS=NHo`+UB-ELT`%dyPrLw`s2<++b&KqT_~mSvni1d8?4YX_j9_buBwcJPvC2(lBe^BXTRlh;mKd9U?u`j0yfDc9dN%G|Z_8B{+sT33qOEvuC6W1oW8i)ECI!L1u7V~a(~AfSKhETY9|U&8M_xeT+=esT?5aLeD%1Kbcj{7fD+I&bv3iKS)2mMqhIXqLZ7ncF<yj|6#U6=Gir#pEd-$1QbU2GJ-LPEMA+RD@Pa%1YEtP8o!0myHPmDVBgP1mfI_m2F!RVU+s;^VhTbF^)6Z=jWY@L$ywyzk+$Fi$7pavA^R3><%Yfep*NF%GXmh5l1QvyRl>lIhDzHm%Gcu{9NWOZ>@UU3UXV7E0jxJ1P_J+5BA_aJH}_;}JT@a(gt4!RITN{W_m$pSX}3OE~GgxDGA{dko<;VpH69s^)Ve-<hX#eQEPS=>}*r&!>#Rt?;WFIdh{#U|{U{j^KN{MQ{YR!=GgT2Hu37}Z2624AELufRHZaE$9`!85fAd}$1ZJ-MZPmDl*Q%@Z;_L!7?A*WM;&_M<P79o6KaUIx9g>>utpf8DC2w^WX#S{}&JUF7<@Ajj0O)ZP+Y{JO#4wo`b?&#Lk1sl)y$(FE}8u-@nm5|{Tk5#%C?`xSZNyf<i<s4?2rej<aLp3Y8e*|xGDzjOsO5Ge}Pm9?K@J=4jL@OA?)yE*&55$dYs!?bt7To7EeS(Af@{hq`SgY+esg0}XK*%Y*Ma@r(aP%)aP{cz?tGh02Jm@YVB=-Jq73)~Vef-Wue2a>#JdheWTZG}d{;#HHCYvMsu&#dr2ni?4@+~jtLD6LmQ;NGJ?x0gyfA3CE}a3$#zhJsB1X0spKtIj5{zmJ)f6;t_=#tL8;WM2iYEdQrgfL7Z8U4r`j+$T5l`6xjqNOhn#+K+TRF@8jCvP}-60sNM!8|aR!!2c5+ym{66cXmiLub#ZJC%Z#LrVKb`I)EbDT+^ZG(?PrzhB#v%VP4U92C92rcv=GKqqfso0_?}klMvhzI}EA3H4=8O0ZGpms@Kw!X*9xjCD8kxE>|-v0k~Gw5={w~f3JxJzaXey;gW(q=<+v--%=`u-8bOAXHaoj!Ab;pZWCo8c)4h)p6Vffw)u>bOWJl*|Jj)b*Fo{nT6H*&#DUTx&pXL)o%k-x!5#)UNm+p;PXzJivq3X}$Xe*IDYb;wfk{U?mbLZ{iiBN|{jKFz*tXU5snzlTHZ6>SmNg=h%6=EWY&|G^`ts($$zs0p-kvk$ZGJE!(s$)>lRiM+Q)|l$VW%RQ#eJ?l#E5Bp9TCl9(wp8XR99q+L9R?HT3CzJ5v_s?|3tm!85DW2JDfu>Cg7?zYYj5_EMxz}S3U)o{K>E!=-F7)>$&x@<wPY=mr@c}6rxDZYD%%vH8w}V&Ls4AtD0#fkQ&IT#%K6lZi=cdO&mzyUg8=pP)>N}Q|iC82K%fW9Oc{{C+BpqAN^pCjfvFTF#~F52j;=yhld0H#t}`!xV24lv02&2(a>JKBYdz@T?4I-k#KXwAn*)4U^U9QVZRnedO&<HA5H8@;Bnx>)(Y7WF=M7oe#+CPdm1GX+Ra&r1ttypvkn-;Tn81{-TqLFO^|n2iiNM5v$}PJ3Jyon9f9wHt)<EF*3<HFV6-JF)EZpv#T3S(V<5gvcqBoIgG5S%l}$8E>LtM?p%t|ItCp9YbON9tV7fus`&2b}0HzpH*m+EiIPjBZSIJ9CJ3=>44vtAT4o^+7u;KzcDKSPT`UP~N>gC>&HAk2M<Z`OK=KaVXTnwyr0zm@~$+|ZUQ@DfAhUUv8lw%g6RFIiXUP7k`f??ZF@2?gRE+oLmUdc^<HJ7#u0S?y$4gw<2pW3WN7v)e?GH^)O3T60dX!u+nR;lg#$K~S-0njrQ!^&-G*6o3Wb|q!E&!2b-UkG9LvKc0R%1?*1uyWNfov02Rahyqn<Gi#A$`|EnQ08LB(PTNasDBqqBway^d@Qi;5!TCqI&*i$qohQb_*BGkFaJ1p=$v~W*x{;q0AM<A>NR8yCU=S_3{YRm$<R7((Tkm)WL@)mWpG0VLMS8fqPtgKXpIXr(iK@Sm#HZXY_U{5M?T!9!cy>>&f{;X%+XodBju)5<k1#>E*Sg=vTyL2SMnx5H0J`!wF#Bi5fIlca9tNzDgEq{R(OsWkyGOs+vn;I_l2cA8?<^upDr`uz148ywuVuc4*@O0CrIeBN;FYnPeFp%i=MKKJ_%k5y8k5iBpLZMLyh|=6s%Z_Yi9u=8fq#?+nmGW0VspP3i7J}X9XcoUP(PRHYB~{3KR>nY*@igq=ArpM6ko5|BO*iG!)8BxK96aGniX>^D=SuRUfJ<2$K+W+By*ZMu^aU>rvqoW};n<GA1QjQKiJmkEP-uhkoZTJ<kdmP7u1Q>I{#IKXLY!wFRHc93GkcR1YluDS#h-Z_#*<RctT_Z-KKgXu%)3H;M)5YecvG>hBCZjeh2tmERaGK!04Y;Dfi?=pAQZBbaM`qp1=_Ln&XJwvY{MEro?70Mj<uJ|Oc0ir><nk@*A>6Ggo%yPO`xl#*7vGae74*=MU`OAo4T{N;*rTe8o&;iG?|XoY`oCp?U*)yEaQnDb2g#l<^%%Cd0f1EI7RV|no1P8?xX*}Z@6RR+!a)*+TOwRe{~2lI<gzR_MA_v?yb_SM0j5so_mP~FmBU`ws&u8c}2;2@a*`~fPH?yRc=;3#GC%%#=iKIR*4ViSkR#}L|o6%WTO0xDp*Pl$sKOtFR=EQ5f6`|yEf-=+HEXLWU#oUqV)K^+=;UVsMW?TsZYzSeHQOO|5bMGKD<>3?m9LPHe{bcwSbsZ;#d<VPOF3QHaNIkF57KCu5D(@|UIShHwHnB#;;yR|UX1sUw#!%CkOpseymx`k=_R~<<aYg$3f$dB11afGhG&;Bej<ndcE&nqDK)vf0M0ut+ZKf9AIT0&G=A+`D<BIi?Mw7>WOi9rU0?2RUvmSN71h_~iIzEFJCYX7(~GCFEPo~LtCgN*~}aQ?eW(6zh_l*=<v#_0!-NR{wzC$L=d+kPGVJaf3==roAX$W84nf}x+j#7FUXgo%SkEB4ad(NC>hTY4K}`aRA@LwJ6yHYffL`L&kPxp=Fpy{>dLc)b2MS{$wCuTd3#Q4sAhX!TVN29Oq+icf<h0+bt=gS#Ug==+z=j3WY99r7{I=3nL}F_G;J3w~i9%v6x1oO2m5OkYOM?l;IDakrzh&SjYH+V3GAflsp^l>oQ3uF(Ue+LOlToTLnLxNqP1i>Y?a_*OEOF?1o=)A5`A;k*BPSFFdIM1VH#iQp;Aq|!6$?4y)XQ~sxo;A*d>m8_A6nC$X)P8<b8Uk)dLWtLzn{=WTJI}83te$nRpS5#hvIU*U5=pqM2e9Sp3d`J$zx-7`_L-~+24o106#3F8Hq#JZ)j7wgI_mfk!qD3^e#TQKHBC)2}HeK*3!%qqD*E-7`^dnxWV5PEVWJ9(Yl=DxJL};UC62y}^Fc1_YbzV(#wu6a{8IluaS@{wDG+AxLK6aDJ897#=V1uGzbX7B>pybT-DT0W6^8Ywp=NXsB%PxDe`e@Nk2J_=!rvz1Aj90+Dc0^)aRARAAP(Xh{>wG*3;!k38L3UwMR2&p7NjuMb5#k`iWTqKqI-mq`Ck&93vYb{QxN8}UOkmTJD<2Uu0U6vNBR3gbL~F`h@EMehzJ*)OJ6jurvzQF}f>03RAKuD_EbiF(h&wd8OIi5P^f1-<ulcSde%C=P_!4bT(fiS{Mzf}ezxtZbbV1BK@HkF|rkrv6$P--imtV?2&|Lb+41>vy0UNXl<WnG`YR@~w(7eM38sJRYleGEH5gDH>VvJxlVzoS#^>{fO)RK(~O2lHpYE)*nb<2$c4sh|=wZ6ft*Qr5nzq#8W#xJCA+rXuB0IS!Q8*3p=A`+CKPS_Sub`{fEh7Z7{h)E<-0&%By7LLPusqMC52jikv;W%_d8E^*LFw&_hv=AyEl|Q5-^g4*DCGg>l1<T$rt_~E^Dt8R_+<OJ6+xlpcEq#1{?9JHpk=c31%4-{hm$&PXDU3^Ls(r`75?N-)CW4Qf?H0xb(*OAwri~kprsVX2F)CqcraZD<4+yCO3hal7(#b+M`K%ivKSArK<X(|KUd{ALLd@JO2<VIaLJV@<sqaBrP1`g?uaN&`AZe|Gek6XmKAj*3%SEw*7K{!o-sQwSKz-2UO|DU2uETH<B^~FZz``rT%|+q95GQO)s35<Sg`B^HN@P;+0D*1~SM`JFY?_Imo$_$BLd#pImC;}J3L$U8M|<SK7ZN~C7_&#@Kh?3ZjX#r7Ow+c$ZE|40X)=53a6?nByJ~TX7z{8%7|55x6fn;?dqb2HqKoP+4>g0*7&oLI8<}6$=!Y{24L=771?7z+HwPb)OCNnmVh38)pkkUK*lDjYkMd2%x}hsW<#xk-f)0Y|2mQ=M19|zH1mOqJ9@uprkSy&=s+OZ#vJ3t4JuEV6xL|)OkKIfmKD0k@@z*Kpl0*yW;{g44gvmD~3q}_CrkU*9(-fJG1NAP-d}hR3&c*5>qc9bY5Z})z=c%P(B{1zQxKB$8e#@xx=cQ7IqgXW<#F@D$Dc9|(RWx`|yB`(qbACiEv8?feP>VE3!b8KIUsVCBQd%7DQ`p8C>4XwI>X_-OHzga>1kmtZwU8iRIq)CWWOMre>Mey8)Ru*tGMl^D%}@l=vs~}EUGxfQH8QlkLV4jJe!nto&t{c-a(Yjx7qHGndku8MQe5W^73?n#3XH8~Jk>f6i&1E&%<N%+`ni!obMn5a(Sv*3xVFLdLBuDa$i5+nCDVU--Vy%=L_E4<hdJc-p}bC$h?9*xa(~W-F+R?pbj;BAu*3M<v|ka^mAiL?SqJ_l3XLzSy*K(VU2%-fy+MQ%o5?>-#R#@5fk6FIZJIk4_8n(K`hms9OElh~holKh!0%=P&tjgRrJBTBgIxc0ipkflO=wQX2N-+IHCn@A)kRM<_`N)X1wl9v!iLfC#4O6l*7};fjm6m(wva^LMt4&h#Zf`!0?5a0m^$tliBNvYjuyXC3`UAf<fQjMw^cEp`Ti9%56D-TKgU{Z#zF_f5I#?W7c`pz(tzuDZZ}N`iH(Cke6>d?2V$`X<cwU@P7h>Yr6jpMJ{Xa)nXJx2xf*-68K`d#eXDdR_L%_gKItF&&yb3|G3L$hA%LaN%#ri97O^{opgbN#4R|vR>@tAI5EwSHsj+2?!a?Ee?~G%|w3*u>z+7(;>q$1vV(@<&)KkH71-D~FcPehw|6AaaaXVmq#d3E+rKj|>zj#zr$2K3u7f-QE^bQWvi*aX`gz?5){M$&G(6s=RV%A?a5u$|olME8Py4b1-e#~KAYc}nFm8?uHPrBYZ@rMP0Tvn&9yHuZ4GTt!IJugZ=3x7_Modj)ltwP~$tw&2_gQVF4hc}Y?0@B43rjpG#&ALxLvgzdUFX_jb)$R3p0dcM1PZ&%YI32lvYCPb3vg;j`^u%uS#$;*fifpXEQ$qj%tVZ29+}Aa-geHSJE<+5(b*qj8_nfB|9cHtoZbT@X@MMbmvHlIj(lVv~a&?7j#{AXw3NZ-Lpz!%j7tj_zl{I)zoAI6Wx`#c?Q?XA_rCjY&ay1^XMCBryI<Ws1{ZsOl3x1p?L`~4F>ib}cfV5GL))gHZ4{G1xK8D4#RgyHACGMWZJ1{FSqtAtrJ~C->ayra<3CXLK8s=+bgoi2JRJHEA8&SsY$bVN-pFs*2SteQKACc9;o9{nAIQJE0Nl>Ocj=M+ZGajy|OLWjz(A_fIMb_HJrx_$Fti?C$rWcF*(GGQIq7L$%6p4l8<huk$W}t2<+#=}<pHge`(B1MOMd+BB)_<ty_hueJ#xI(8x>o{HDU9w}Dr4B7#?G`f>sm$$Vx$P5%u!f`b+<rlng16d?l;rM_B!il@ux}tPXKsKwQL_?I8YGmYt9}~=WTSO?865>1myj6ir`RuC{CJ_lB{G#*JxPFHeFK;=^%)}v&LC3&2Vyl)yFP>&FFv)szoV|!po@v-8(0JQst1OT_7e(0sLieZ_Dsoj))TB9tAra@IOdc@nfGuTM6y}G?XwpK_SXT)pt3FvdEcWo7t1z*e53)5Q8#S&0Sz<;Jr|RKaf?UpjcWtu=5YdxvKgQZhg;uG%IV4YpyajGPLPyZWRM7vHfOpB=&4cMU~0dsW~*4LeMv-BK@{2i0CTgHuUod)aKI%hTBdGr|E_x@Pd(rWDRLzuthYbe1scUA@YpxZBpu%o0sZ~eNLVRk|mAco%}U`&e$A9L6Jv%zJF7Ldv<w`ITy@hp1cO9VEd(E^!a@k3nqpwytm(x!^`p>3#Xt`(|_;`Lf>vBS_I-N%7lwRO~lp(iI(X}?b(G)OEv3&C=g6G^^K{vd<9}Cf9udksBlXfQuTt<kl`(K8VS!qkK!$?*HY_;mHdUGT7@HZ65(u_yr?(bGAT?o$oaZ)h<ZosN~gta3o=HO9~z7*G8Re^QY)e^i%ncL5KCg}XNX}dn-VPIaAA?#uo@*60g^tCh26#`Do}agz!E|aSW3|ZkR{a#1Gyv(4r$7}4!z5Dif-k_Au!eVh@WHlV#IQsC<+^a@IgL!hn!ywc|c?#%@i<zCqnPzD31`3s976u8U+$?oeOO&ikiiEp}w+=P=eu-JdjsuKJOXT!)CKR;;J_qO<Y5LN;8kLAWU>oiATMF;^mHaJ`BDa7hMz+DjXrzBJ~o7jlQ1{O3W4q%$?`N9B%V<GkwdlD)1Y;#EM7}l15LXsK7VLwG_vyn`8?&aT~umWU71LQ2de1f9u#&$jl3)Aq$vjMa;LgB(p`Px>B8h*mOfbD7^*W>wM5_t5W;4x@j+cEJ?{*7!9fWZr%lWmWN<W(vk0T>}YlfAgXJNW`Lu)m(0@(CvF*PPEYs3B}pR?JH;t!;}!{cDugv#<XCXR^lkfl@@XB)pnkC5&L)d7IUC+t2jgM6S^@KyZ%X|vDtg_cR2QpfPFIg5LapoplsU+fQp|<&i8AsR@7g{r370_Tj?}F<yCZh=c+A}e-|;>iL5J>WuwZR6igb(D_I~*mJ0eg?zg6T&5<5;zD<^or=u|wc<pNlyCiHvHq8APKJbfAsq*~@kU>Km;R?_~N1+TB6L2-&v3VgKN+Y6zgGSA!HKsAWw;K__M_j9JVds35;o8!<{hI%SVOR_86-tTZRGd*1gDHACBSUjVZpWCdA2`3~`s~zxrB-MZpl_BCQ{CRWq)D;mSS~+A|{A97tPOWx++cu!tBNEfacJx1BSQH*jhu!6_9BwpJ+G5$QnYYD=?>P0-g~G@7Xe|LTg~yhr-ci8Ng$sZt0!QUpvi*8k;JjI_69Jl?`P0Hc_t7{n|IP0~wnOOYC(EQ@B(F6<z&%B7<%_vg4VAd^^%}*9M03-I4u^i0OtyI|xIoG_(pmO2^`I|1vz%pEkh0#4w;u~UYZy+Xv;X8cq7a#BgW1IQY8iok4QzG`{x(Z$*@y~rh~ofrX#k@z6t;Wj%{wMW(=d7oDAoOz{g>HsD-H~wdD=CPL<B1g9y(IqRkM-^Dx+ovRSef+unV6};KGHr2u@jj@z)s*U?!&)i6I;+U@4FA0G8#0<ZCbDus8*5PMoqAQ>NCL&aXL2*aj4pj5mFI;V^GFCvdZXr=(Y@7|?e#INt!kl!8FqxnQ0nwu3ix2wIC>l9C1T9AqZIR*T+7t8+q&m7WX)x>%&0ojoS_gi+huq!3Fwga~Kv1%5{-708$3!C^^T2QCmHgc>WC4fb!}0f9zfX<lV-AnMZzL(kTrGU7J-bqj7o;WRXxTK6QQf=9$kx0zgHSA~AmP=DA^$5wj+?5YZAInJBs03)86SaJr6Bu4aXxV3r)w<f{n$4otXd|I&<w@6(Qj5W(t1}1TRx^1w^wfFkxnQd)d$zdg?NSPAXN|l%!R;NEKPWe)KjO=pBWir7pTsW+NO<#)mn-q)V#&H)66XOspnU#lENlB0bmB>g~tQ6<2Z6T~aDVb|*Ah|v;E1K`eSv2(<U@MRF2M|yOhbOZ7x-h2|5S>h9ImQVK091;(Z{wBgPU;j58Rd24Vy+vWa~8qRC{<cwUCQ6K%m$5)Rv$N|fz!+0Nli5P#Gk)Xa-*KQSf4ZinBm?I#gOEn0;;TtA3y+Yh}zug-$}y_xI&Nx!8{=uje~t-JZqH*wY2zyjm&W%KAq1!u&54Gzzua;WNBsZjOgCnGJQ#M>HpGyC;{mK;{o9Tu4yufTl-i2x*ld|8<#+<+;fsv2df)MgByN)-E-UVs@u16rS(mbmbo6k)f~vCL%I%8Zne66(cg2<O5VK8^2ORZCduRZxOQ|%m_r;h?5G~-Zamlo5UIHtq=HMgF_c)Y#G$G|9Y+)Y$hj(nVGu$EqhbR?#0G{4YEl4vf2Z|3ENVgb3f(XM9bO8F129Xh%>m$y14ysNV}7&fh+!*#!q;T9vYlqTxO!8y?iUp$RhzheM_*xe$rZh*!)fC7iKR)JCXYwbjPB@8_hF(b6pE!Uy@%Udcv~~HJW`hM{c6;D&(B&A$)Xbd=%|dG!I<T36VkOnOSfAncbX5tt!}n4sVtE~k1<XvA=`(Rhd)JWF`W=#ic)k7tTKaH+<F8Vt?R)qOw}gBrn*wBb%GZpiBQCVmWWv~_Py5vh=;@klo$rVBjUpVC?P|!d7w}(Wkb~gtQjv9FwyxQ3Y4Tw1PLA(EDsV8%~;3nXiV(*+rv}0V4HxO&UDLUBzWO=r;%tVE=A?RkQ`E%Xex|$my5q^p_7-B|JF4xyJpis48mZbHYn<f<TYum@oSXUl+xM{4E<5Y>ylMgO5L3@zs9!|8=X?06hc}Vr+s*chZn>(uP9+>e7FDCSIWdf1fB}`B6nor3Sz1gU@-Lt7j#!D8AifXRVeL|@@q?kk;BH%N)ohG9_-`6u4H+O<ym;jP{)6ie)N6r!i-_Xau^u*GF92Aa*Yp*CzEIoYh;Kr+>3d@%G12Vo0|UixIen5;r{kp;ljoGRY&XYll`l<N{iO(Yn891I-@oDIYTY#Gg?i&<oskJpR0kDmMUa*BLE-^GE{#6vK&}xxVSt9fhrKE`7b<~Uh@3{F<enhmexQaQpj<-g#3P)RmQ1G>fLl&=^UTB)$N;4Gc8Ze1!rNTa(Ec8wop|W&j>3Tutx^Nu+2u}f?;#ozFZ^5*YNpH{Q_w>=!E_jtRF2G@ynWFf)-H_Yn=8opv;tVQdl<y%c@<l;iBaQrxInMEN;tYFb*$t)t&SIPQTH!H(Z@?aB#FIA-$r=+|d3aSK=FuabbRli%6!2iKR^Vx+L^?ponuh4Hs@b%#)8EADaKA^mshe1%lI9wmaemYVbcs=-gwwp6*1)@!AC;#|IQqn00%_AxU{TJi1wG!RpnAPc=58D0;J3g$~dkrad5LQg5p@zv4I}8rPR!o;Bv^j;X&3tyYb>qE%xaiJM!;Nv-3!`n<-^h3ZH0ReRn*52xdea}3|D3Aw7Q5IsFZ1svz35(|5gtb7tthW`F%KLH1R@0vLthrjh*Vb04{e_E0)o=>m&LaZ}}qcFjNoLV+kwsTJKbjH?o#b7GOLvw~~*u^L)ysm#ZD~qJHZDV2&dEeHz)!~%aXgo8*OL5kel<}Hl<6eK`_<Z2RvF$u_j)U4^LYS9<=}^yRcFtc<Sz!lYLV7j~S05$`g<vo+p$m5y7)<|k;Q6wwuj!tf4tF+w(*a~60D+sN(DG}VlFJ{Qe!YAcD$eNO)(dr}NI^Ovo%-y@r>55~x<^~#TtI?Yy<YG|ENImXW^CR1gz{ntO#3n`C#l?3URCSZRlM*1r^_Q%0*Y3gn)cvOx2Iu3m)b?La(4QPMDt#3*DT8_lu=5u`t|a>qs`}2K`Jq+^`gv{m_)c&l3av6gAt*5quEkwn)2FgHXe@i3UTe|mi2GV`IbI)j}uOwZLhD?{j$`OR8p%>DJ8Ym`xPy>PUV29I`fwM?1xVCE|^)c?Q<Q7zh~12vLKLU+dnHRr1aSCAtL7X8ogSxPHCBnl@2BkK7fE{hBSdwV|rqVC$I^b1R~v@%@I&k02VBg1&XRBA*L)~S7Fdt?kH<Iuc^J%*o`a~+Rfa?&rwaW6j|Jj1RjdWWsf`hfDn^h(<31XXhWKxPjf^eoyf;0@K)E6)fS$H3+TyI5E?SG1471}lgS>AubeV6SlYIhRx80&jY02LFb~UxIMC?O!z^9tf%x(o#^V>EG|_)N;r{f;U8>8=U=D`@w4eZ?r+n(%@+}BTd0Vo&^-R0Y=x!^GFOn0|nc;ym75el@@mr!ZlYGAqJ)t`itZjMS3W%lvVVff+@tRbQ0REd1(4OnlIi*u-tWaIg`jVTGZli$34e6+Wvv2@alT){peow61Xh~~poe`Iu5Y|siney_^eXy)`LLp?7RgR{KC3TKpg1sZ;OFO4TvBwaO7SAo7Q>dzSOBC&u?|P>`d{sSYf5XUpH^<Jr=kE}6KbyX*(qS6*CgsW$Ul?*hR{``gki&Z*jtjjTnnK!u{)%mK*82Z4JU8=LHI<?yVOU!*42u?->hLtCoHW=%iN$qQWT;g5-1A)GA$e>#Ds)1paROGT6)o7_!!Y3VvDwTFcl0>3|18Tot<#w}44G4XE?C{Pyc;$b5_Rvb?ucb2auMCjsjsSZ`s03xs0<!xiUS6kYQO;r58Qs3P<K*6-HNVsIQP0p033+U<%rztQ@>=9W_-1^wpwO;;Yq94*iKEb?wzbiYeZW&Lc%1SR;+Zm=`8{PL688WKmZ^h6bZ!PU@Q`evNX{|KbE=6WZD5eIi$D|*A_b-{kQ5U4}HtpiHS?o%NqYiHsa(zr~q`qk|v>wy01vh#B2s^DpiZ<o@BVAk>)b9B>^FHms+O)TRtQP15^0!ki!1m$tziAM`FgW%T?m^AHF%LK5eW_VS4IrR{SM*D^b^;mGgj`Hfb)FZSO};Bj!N@IWpA*AN@e|5NYgl8$!lk3GuZj9c`UiJse<MAIHHf#@MWinlkR!nr2syhU^5E?CNMK(~_c$?f#pG(N`8kSyvYjl{S|dq?Xk(v&=E1lbi1n*q(*cc!AA4E2NWXivZxRbSOx-<2-}EP4Elx18Kx)Z5ua{)-xXo<YO4YnqZnq3|sM6tsM%(TrzhvK1e{3HW$q*I|Pl%8h4yQisNa-@)e#uG6{jis6XgJ)vZjVjFIca7;nhike5O$7pm3>F)<Ku6kXO1i{zrGrra1#>z)LZ`WSNBJ-}i@jR<s5j@?i(knXqiVxb6ozoN<pZwWI#(hzu07k>`*$tC(L(^%7^9+W(nzgS?_zN5E{Yl=M>Dr$dQplnD*bCJx-!Z^vi<#3IzC3vYhWIAc}DVi|Q=b#OG6gZnVQKP@4gRW_)-CWmupbMg!NIg$v(Dj7iIWR=KU%uI4R_EuJS@1cwbpe&aHtau0GaD0iVJ_{#03^|}udcyaL5#Z}dfi4GVLNr0;{7f4#AC9Quu212!fUgT+kcvM7JK|li%y)&%S+mY8_5h{1&|Je=Z}TjC0rAO$9mRQ>)od+DU=g_>)3Y`h<Y<o=ow^_$r)mt8L#b*(=H#D%OO_twikD{?Bu8blKfDx({ee`_8}1bf7SgUteCHr<`t#O(JeZ}=y7I=FS=IjjtgvThj5V#U=+FGNddyt$;td|@)8j2p4|cleObqsAyxD3i>632iqRIV`<H^=3%ipSB$rvY=1pS#<c>VxPf4w3M8={YarBmqGC|cj$?bZzpFSajFc|r1VDYujpfJl;n795C>QoXFabEC$o~hKPY$L-=?jF5=uBH`qYYCCCAZw1V>G0<(3V0d5WuVrjf<pH)wAG?*nOW`t)(3qk8P*;q-6^90p!LWHsk0NvLsEy;C?UB)22^>#mW2Gp5uA)MNMPuZ9hhh0gcFL^u)q|LonT9Fnfc+rF)`c7j$psfmU=FJj(&!7ha^Slq~&;~R}Z|=^wa+W*x4YZH#LiOo~@7{6CY~RPq!UQ$R6{4W0=X;2E|CU@zb7F*`z4dzM|t9i(FIF0L)-J!P}C7BbaD&@D7AB%{>hSSlL*56wDmsNFmPt)1u{-1zDp^h6=sb-;+w~QV52kS$D^vyGoQaO!4Dv3eDi3L^wo<sW@68l=l%!lixC0T_1kWy1MoDy#L0gYSutUr)s0Wtra0aw4}rjZU9jOl}|jg^*2ph?XkdEE41YSV{26|)M2v39NjSs{1KO-XPhYj8@N;0BLsF4n;&s-l#Ar6gUxPo9vC!uW&@WKgz^;A#tlE7Cs6Jp@I?xVKGnzQ;w5NdOxE_#s~RiE(o><LS!Hk$L|#nHoX-f%_37sB!k5XdDj2>YKvO)KAZM>U1X3%S&Y*`*j|Cc8Elvq}O5aE6dEn5h(KNp{l}K{Sr$ud)GTCD>6Th!ZVSd&YQtA=vcU)YEPuy9L1}}s^<hf|pa;n_m@FyhO#@S<^+Xw<6elV~kH~SH}_lL!r)7d}*lss|7VRbJ?8(=mag<A3o)f}2XE_N*PYfB0qPNm-VF@fQnbi1&EXpiNarARkm9Vx7Dg~fg^^k8&n`=j2ak2xF>bi$9E*bH~t%gb#ZC2(eyq@<h@gH{;KdgByMWRG^avnvFKg3+jgi=V$1$07)Im-=uIln*$X6Z-lphxHAr>NjB`sZhot;GTE|s@QkhAfb#$@t@4{NA5FNkIVVdCDY|(Qf%)-J1r2sHAK&xw6kX$KK#wQeGhUrmHGLHKFa^lmnDG@R>h4xd!b-ZxR&sJ+rtldTVgj(nmR9KD;b@s*gKxMNm6n-REPwlM2?ORqlBdrdi6saK{K5Ked2eZ-(a1C_zO@fcd<dDT)M-lV*?C`Kchd2X_&N9usY&bq0L0}z_A5VDAyXqtm}zKh&8y4D*tg++Drg0*h`T-dU>A-VAc|A0AZ7n8}lABRa4GLB%ZlXPE}&#X@pLOq(n=|I&p|d$@>+w(Up>i8O+HiwLy?gbOry$kI=n*l*J)U&=$Y>Y>|N_&%R!}qg1v*nuaX~Dp{B;1+k@iAhAk8Rk6h9cHRThG}+ivls0I~)PISeF{GdJNeH|kW`Mao>vO5JSo_QKb^3_48Dkn;m+=GOw50Egb;gP^a6cZ4Ket_O3zn7EL%7mvf&8G#O4w_Ldaimj-^FZ)m;o02(3(N{z}--HeSPDk^3t7b`+V#}<hsmJ$y8!Wx(kROg41-XfnWMzOLw7WLL3nU3j>L`B5>4oU8b8|`n(c?$Lx?cQ7fSBSBo+rm6PqL&a}Qi*;=eW=h5e^yVSszn<v8SALLpHabT<2Ti%QKl0JehWKn{xF7E$Xy^{e4dHnXYKzl1wNk45&eVui0i?P75g=(QzkpNNN*#mBrK`<YJnrHvQ`4HmzCE|ER=*mI)`lOKdA(veNzErc-x`h_cf&WuT!BGMn9ZUXY#DiQFlO%w_Ean-anKMRSvxmKXHTMw0!8@JiyuI#UiQi_Z;|aP4Gs9;4X{ag>aNwuX{T&#o7799$vtF*k?<hFOo?F=RvSPl5oZnWhu`2k@*p2P>_ENVP02%7PY^4UvYNVLYl4`N+*i*2n;kgchBr8KMm-nx9W_2`IGR;)S?`R3=Gs=C7@HKn}E$YCR{A0F)R+r>Vl_B%Q7@YZ*DWv%enMg7!ztF9lKBnDPApxBWpsBVC424-dn-x<>!-7udwF1`a2q35wkcfJ1`gKUBnI_Rmj*sX=bj5z}+a03hvQ5-Ectkos2}TQha(;g$DhNk480IOtTU#W~PSRKVp&fBB#=$^~d%(lCCJ{V8f`JEQ$vQeaiX?`}Ieyeip$3<DJvPYeop@y}nJXA^NU%eO*H7%^cFFw5d%+{jpUa|untiuee{mFc3!>hTjkhRq9%@*$5UsGrK=dJjjJ#D9O(tU2dOke~4QnynL~=tI8G{?)>JPZ5^nQh&9H(RWn85@0I)Fa{*0=}@lSxXWqsoU!0uU#OicFLmZ!SkjCtJebiM`o;JfPC=PjDx4g;I&oF{p7y9POow2be#)4psPWSqSo=3tS3xOsay1F^;#J@?>$rL3==JS?`%UpD9fnf&g48sh}FeEdh49N)=jImk3iWg%B8BOhx2S6`&vp+&_v7%^kentx!UOMY8;@!B!Y{qJYnkc8%gvFt1R+oi$$`DFtNAs?FbqQKNRv*A<}tmL2m7=GQC(z}ZN`$yHz_Ms7mbx7S}Z2>z^PYU6-<NDf{2yc?`#mfI60m{@e&TM}L>h02+>t%YK4NoKTIq@-b7Gk1HgNI9;uqyZLtq0dAjj$;(0=KFOt{aeF#yMcTYrTd{lxSE`dukoxem=1ty(V?Q7iraZez4R3ru@oSbqu9C8KylM#?HM_YXQy3BO#{V66~>Xalz!V9P*`^Lft^ig@;Dvp3n28^*ZtmXDXLdM>Q~Cn_A~nyK09$%Vgp=+?y=1_hTnh{$wye`SOnd$9VH&Xf+PZvo?M*P5_Eaf=F5eL-kp`kto-ICZ;TNR03u@!cD8?{2R?J4b#gaGyo${LqIq2=63;O(S|V_KXjV25T&7zxp=J!W<-6&Ehp05^LYp7*@PbrO*GmIa>+oT-hG$E$Dy}M1EbB^$O@|Zj0s!Uw4`7bw_ZN`qbG3$S&frWP<*<1>DFx7vO-vzQp$ws!aXgz1V^eU;OMP{h8PdptT-Z<=j^&b17FpJ-0SAv(_6L|#p2xq$Qni<QcXH|v@3j--=ozteof~y(y2r_YME5XV$a2y6Y5AXr^!#>x5Q|*>F4<E9vrK}EJC(^*)_8|@#y*s+w-72MY9ZRSvlWEX;lSD4qot@(%F=R-o1zARFf>C!QbkU%DyXQ2IwUf7AYLog9|VN<(k^}hhB^GEK8wG1_TjXt>UvW;aK~%hs=7`h2{?dE5spoY51hkZpj!GgO3xI})z4zSs%T#nw8ZtwuP}VIZwzR&>?zL?4z%*v#kzv_^GV0^+b%HiX`s9?Xj5|{`C7lkrY^`01q=96Yph(o_u%qNR(@PCmC~{jICrEsut+)RTEP{SbgV>764{^E&~<x8(QN6UFVo3<TTWy>dB9L|8v;aSzqou%EdQ22ZU4fT2*6F65Ju8pX~Ebz-W%s7q2?k(>merhkGEblCA_@etf$j_CQa-SROp+pcdKD+=if$UinrzUi>{WTWAWk&u#bdX20k51@+Wza$O^B3YWBF#-WpK}iv{cW3)*IFZsZu;_u;7SKeJFDLMVRXnFzoBfjQ=rx>!1z<^xq(E<(8v&60vJ#*{PcC<om0OfB@vr4*=vr&a?Q0dR=F4FyO;Lmuyn^*y}H6m|TePkKrRbzk{^`%=ZvXF2>HWayn>N<|&=KuO;638Sp+=?1X~xSNyexBid?3MSD)mNh!<e?i6j*|Zl}84dX+2AsU9F#85au97D0t8!cdxj-sH77}3w&uqDVcO{WSN!@;|{{f<hBV0RL$>+ohWxxOQ4*8su1(bfrSzLI~Pn@0Etvzd~Fjls~!Uli?bdT-L&o#)Y={G@&3g<&cGa@;f2UXp<y>SV8?FIXoxR>I$awrmj0$V{bS4)iS-w~#;g=iIUTE3ZsTog<?+7IxTm{8AfwH=HVW*|I~xei*sau%mdabZK{g<qp`G0~Qj$0KjpYRJ*r>E#NYY}GDC!MhTWv*u)iE}|mwz}~W^u#Ya$Y8&#l8PsuWla)$yOn~)+a~t)eA;#ERc1TZIxCT{Q8ymVq0DWJ;j0Kz@Lz^+khX(Nz(3Q=XGQz?PAj1;3_O-<Bj2Ui!JKlxJ!h+#*xGg;iR#*voh~~w*A~gy8`_cv9owWe>4`MKCm>YM9%JYs#kErjYl8BHK?XbYI0LNso6KKJ9($&&Zct%W@;LH$b%JoC3Ij?HKQrp;NioAH7^<Z17QKZR<3fk5he^i&>v52VbsBu#twF@~93mLaKgMJ&A-a`OrOcM{2sX%lUkHb(tJinP~7ERQlowsr{3<ciWwV19o&oBh~f@E<a2p%Qe7qXlTs|KdW`tYN&R&rY6rIJYoQT6e=eY&h7FqlRL01h5XDG8$i?TLdyJt~1EbtmhH{+lc3*FeUJ|25qtcs<=K!8)^gxc?0*zB8JjqBYQ&rgqf;2?B7@m>cZ!N&zhUWQo|YEAbwvqaVPc*{7Y+JU~Gcn{1zm7~5JG0XH~yxP1)>)2x?@g-B#?0uFU1k_XcieeE$hH`uFfEoCDEwh037jcqaq;>SS}YEjrl(agj`dc2s0AO`2Rs9ioJgrJ9TZgdDKPQ%d>gxq;Vf1g8+Xmv)Riw$yho*N>~*k_@}uNwJ@=bHHH4Eg`(7MJ6Nu;!fjAw-zQf{BO@3!u^_ed+0>LxYLS8B9!sJXVA0O~ZXj2!FBL8ZK-<3WPnc^=}`bwh(36H>}U6<89E2Mufpfn-_(1(?!jwsbl$#>|HP+gQE5Dg4`!)b*L1X(uDC<g(;YN1OQm>hZQ<LUs`4*6I^y}gX|ial-V#SOgiyC!(|#aO<<o>Y!h`yS@lUR1rjpM4ONrX4rZ$JK-~(0BaS1ey?vqFt)^dUILwDA%vf4LlY+|NxRZ3V4e!OmdR%PK0q3S->`Ii0Byx29c-x-^w|kkigKQCy<1ce!Euw#y`cOcBK@gtnY>q&$-S@ic2tIwgQe@u@Jf8z}XnjeBu}dJr5Cw4!Gw}Et{9R*8U?a>jf*>yzgA-ZK^-1rDV%;PVW+Gyq1k`nWglpc`q}AD{jHx|aQ?5YRo&c79_Ne4=CIkg|jHky9e^7IgtAYw)D5h&`$Od~E2Wjog(PQ30Wy1swvUO3_$(YdAd9aRL?R6^8Se<SG8l=NO7`52EAcllI%c3mu85Lv3t{A%=t6=39h3es|bswO^e!47~5Ubru&IK^4APGIW{7#rkG^?PfCYnFYJ6#HDPnXMH2ZGqo8GjxtxYY5w2N+k{?<!mA0l^`osd>@HuX1Af((jlQ2IqJT?Hf(s9TV|W=*b8C0}Uwxv`p?^5c71dD!dV>ZDEr1m3t)vW+#(wfWW%&wHH#l!fgH29vdEejvsg4)v4q|TU4R_j^nDbO!8oyh91R_)Ucb!hWm8g7S#j8N2Fn!PJ&j7kQ6T;4VVj+iN<B?i!v#7!P|ipT9{xslI|AlaoR&gW#ishx~8I;+LgN_P!<lwn$qVBH<vZ1lBC9}0-YUgFhe8o!T&tzH5y#ip<86*kpj7a<R+cKJ`G6EjhpD})Poo&^TK_+f#je$1d9Y!AMGLmKB(sMEdvHKk?ZR%fJ(9|e2l&$7^M|`eiBVf6>BI%aY3hv%+7}N$V<Q^lagXX)v5<YA~9F3BKhCNR#$D{V28y3(RE5me;b=jxI~(`;L;YO(}>Av7Hoft$EOC*k;-1+z&C!B{Ss-4KRDsWEw(a+Qq=pS`h~_-txF%^BQ?A=SiI+dq`%1O_5M5z?q(%MUmAsdk3QX}V_Q^<8nZI;ZRZcd+w6d4RBev{QjH&}4#joy&?^!Z;i+xgUmZ=L@EY=}KyKJ>DQV}c9Vx2yB)qBKWiMR`@0D}mF~@uwiI_0b-s++#it$unSSx|?H@N`tLPg$p3BOB)I^tN=MOp#r?&b^5yF$5ZcX#2={aWiEaKp@S{$g<^vnv=_9g7Ohlp5S!y?B604aBtC@$RmJ3DvpN<0_yr=?A!bhC9zO<E;)3uTy`!OwfV}9r`F+Ebd6x_We13*&Y$=ba2PuJ2Am}7Liqk5m^So4}0R3lUQCk^@HULSPCAwqu*B*IxD?s@>tv$$vV;XAx;HkfHLTrd&p7`YT*C=<`(UMmt`=@Xk_yIc(Rd&fu+4Nk+SRj8&S|y=yfwhSnT5cuX=ncJVgKFM*4QV+ubaG0hv6vN&w_|(d6z#+J`bgF5dR}Lw856fl#)5ACp?n?cF~RiSIGAgX6!6;KHAI2(w!vRrMViL<-i>wg4>7dK$LWj<aqCO#f=nO*_1UZ5D9U_%h=t&Bvp`JD&!=FmGGBQA;f$)GNGlVG*Y_Pmn8IvdV0)iAcn7VMmz}`;oS>tGr=WWI}{z?@|#x!y;rfndw$Ykd19z4>5t56{XXc^mufXt%YQWM~P1&E7Kra&hjbz<J35EB7Jzb>wU2Q&ytJjl!PBV$5RV?CyhE#TA`WcJrAi7VosS5Y`|Yh9f5QKx)WKk(H0N+jS~R9^ITw$PxkW*fipz8#fcg4p|Z&ytV*9=4$ZO_*U;a(*ZDiBwoBs(WwAYItcuQss<TqISbGk09(MVd2~hL3E|_ZG^9-R>gY@f=P*jgo<7RPK?&%h{5F+X8o`C4`HB=IGipTMRlp?d#Ej_z4eT?sf!IK7pSPjG*rr3Rx%Y9e8_A`=cEtoc5k#_b6a5xf52M=Xq4R_K?Yg*y<N^1o|yE+6rJ%XR}lRCgL8Yn!dbiy1_rC03&13gZd#ii`Er(FTE)43M^-i=Q|6`CuT>5?c<;}W2iKN$mT@%!reklt&df`K>|C#&@KUq#&Nf}I-Yn_zOB3kk+qYeZr}@$;ZIvh<y&PU%3z_-%7S9G_HiRia_hmuI;r=J5>ID6{^s$=rqYr@)ErHA+Kq9PVK%*&Co&qRdGJ+{8%t6G%YK%Ft5fK3p_u3#>Lc&C#>uts0ANrVK_fT}?S57UD_W3Szy(aRD$UJP8;b+va+H&;*w<WIOv|3VfKXjPrGq$k_ESMVrl1P}-?VAyZuP7hObt?JWClU)aqhi)hV6Rv$<9-DjFx((1tZ&`*g12&k&LCA>P&OwJ#NY~4b{@*&=z86TubMDEE=i21#OFmjH1;Yt-4eC84X@75<mAPzLdJwVgnhW>~LZo5u-O?g2*s3^MK+n+!aBvz+{J~m4ABt4qi$WmMbATnf}9-OfD(ZES?>%KRcra>h<<5Tm~H2W(f=lE6@ek6o@Jm28zVSuKRiyB&Y=m)BZyYT7ubJ#JhxFYQXhS(*ar+lBM7IVevk2_|P07*pD;>I0|B6ucHhy|x+I|`JcYQIp(kP?ZHr?0(WFe%`3;_dF&6eb>#2KwJz<h+H<I4kQiSpQrK9129(1Vz>eSc2A#qtk66Bn(&%sgo<wAJPMa?a_94fLor2jLXChbeF{r?HtLN2^~2lm;)Dx4N{}S5d`J-aFmtD3WxYsfzWbY8Q!^73ZlX7;;~ebA`sa4*~`RgL>~YM6a*>TrZmq;1GS%#WLKb>(h2N6r2+K8;d6`d*+vM`C575KF-Wcl@|L9ZQ7`J-q&M;cgqc={YO%BI^nM%#isFovf7;$mgdM)5mO8Z%hd2#gfglTBE&?{uS~y~}i7l>tLSMR{pdu6<tz`)}Buh)&g!Q#HLl#C(U3y&<xwD5qeD(MN6<J$Q-TU(2&Mx?HXT4Q#WFTtxxK}$odKQ1bOID}JEXVg-q2U}DrFsF^NYHBS_DU~tZvKxTr3n|$Dp$C61VFuEf8nYt4IREKHtg>&gCTUa+9KtUqRldBCj5i`H|Uj7I+O5_U*Gh;-ocbcRBM@?G(}u-!PR<8QQ!!^$x-|#ypvbBE2~D#i!B7~gGpna)g%*KGns#-bS%%+&)BQKC8m4t!jd<PdW=JbHQ|PMLZv2D&$leUBL=V6A6P(@Byyt{G9{}ZZH@Y7Q@q_%C`65SHAZp^S}C!Fn!vJvW{YkcVKXx>g89Nt0SjF1XGk%XGE|;<Cf31ClTP{62iv3D9Sg${LhXTX0$aP6-2lbbL8cGte+M?mNRNm5(js%mT1X8*PjWo67R}-Z5Sc6#XNrIsu2d^|J!`Q*rkX=Xe$6HyEx*vgHmK9$n-S@D6GS}>B2x>zXX`()3#<a)D2+Ppo}5_<LXR}~N6Tk0=AwT#UL(T9zUC}Sx;3a+zg;u$qAT(%k|_>y+9e5s=W4(H<BQf}R)lVS-#Wd_pM4C9{cVWEWeP?^82H{PtjlujWC3uYZ#I_ocUGAfV9Q*}eCD()z3W~9g!u8xSu6*?VK{gU>wkW##gC3yBI&+9TNJ2ltjaxd3E$x?E`>9jxdX0@Y>J##`n<c9##RlEb8yYk7usuYL<Qr|x(y%(#_<ZwqgGZM`CoNcLxwbyqCh<eeBkJM;GS+MINmtEim^)|jOZBhmb_8A*BKLdeiDM+3td#NZB)1;c+vP`Ai_vY&f-&N#P`49wgMqAz>h^JeHRGWXqU&vt?P>p6U$&zfo!`Qal_pWF5X!cr?a!^sDUnPzp~E4igU88JTVJprj1o<_S$6E6<5fVD1`}bjJ(`19sfVJ5geeO8Kjj?2bKJ;CdFQ<Ni-fztKglvZb(}bZ187N*f>pg5mbv}@PO9CY;GXG;nWw4(05{*f<EtwR0waJx@y$5aPXZ8f+ZII=)I-vAZDa-QuN0^Epa4re<C`y0$6zcq|~v!gXk%mSq`9az9v1+*qZ^^?5I(J?EV&`lh6y*q3}Nw)>8(2sA$;iqOlo_1}u-GJOs<+&84@{8_fawj=X=~^ikrljpk@~rRfw`@=o<W1U8Jed*<Z;8;@6m%Jem{@0(2f|I}TQZ2eJn0sEb{-XGG9ms~5PbiweqvH>vcvU|!kyMMQ+7$=Q9xwxZ?c%aE%b}|eCT`AB^Xx_dye&lDXoII#Tp6(FGQ~v45W@Wsyo$@qYGeXvAj!J8OIJjABzWoG!v|#IF^A1uI_9$kqo@dyN=%xLalA?0Psa~eUsS8MqSR5Zi$WB6tE=EG{S`l1GX8bAwv7ug-Z+##NjH?|^R<%OpTtXp<sGYgY!XK*WQ4p%XVVRn|7ZOE61%Mcila9dl+XE1kn#KNwL=-5Y*)MAl6H?iULi}Yz$hqmSeE=H$WkXRGKIvnCOVg`2e};=48fxtO(gxkHQiE;S0(fFJeBWFfJ;po9vYacX(cwWWkOVyZEO$8v@?|yf4S0JjSmNf;P2I7{NfvabQn*HZ`hB)(;CEal5yPK>=q-+LKi?dYfI>7Ub(t^9GAJ5~#<tss<r6krXD!gSPqkD;rpgvl?m&cu(fLCvhHAz_>rhf-;CkKhc5cn1J17#VKu!CnRC7y_i#=}ArAW4Q-E=m)h$P@!98?P$^Dd1f2E=bgpKSVD4Ewi?iAEhSawRfAauHhWGXxEal?kJ!kDzZfm2i{>NGB8LGCWr(K7xy_&Ivg!{4AJI*I1Qafiv4)TPn}^=7l!oq~q<4;8LxD!HE}=6V@O<*5;L|R-3lPYZ0+v39yb4Nxs;qisGoiX#)e#GUdz!hx~E!P`4F0wGHmrwK6sY{eCZh+PgJa^0b0Xq9$&!lAhycP^Wl(QZu67QIHp|j|LGwtg^1{6IhC2ZJ7Dm2jlU$<reIoZ`$5LX_Aq{&ElaI3S8bVe+EWN+~pb<TGF<YzjeVmL-cdP_2`{94HRX8i97?cna!G769B|P3qb@wWi*#cBGJwnV8n8w6oJB{iu9UDs^q-sYnpMyfFbL`QyQW&p0ul8<XyEYPo!KH#KTf%EJ|g7%OO`_e{u86Cc(|B9VFdM{OH>qr+)%t$gJC|E>%_M=?CE)`ier3sz#PlKS+na9qo_6F0XEO%T65ugUKkUn(U{7Ry>?5JVm7ks<}3f;ng@GbfX$|*~t{hjki^kI<etu3ay>35zZwD?YC%Sqof+%b=75~JFvF#PW#vuNu41je~)pbo#jm0QiZFdR&D*K;PqrIz{rJ`62Y$n$4h9-9r^lLMHsLxk7ogH6e8b9>A&Wa!l@Is_&!kVr|6Q&*>FZQP$}Q%FmLrYJah8?v#q8pfQcx{`3FKGHi#<m<c@|B<)qlb1YTCk_tzOp1zM)TXTd||vj`z5FZe>oQrGs+O?&*93XBtH3Dl{skXi;`TMl+6{(eoedN^P;0YkS~R%tAd-sWNYVv5d^&oVd}Z66L)yIFyJ(G|{`?zfuv!wC*<sU-Yr55kYK__ALBYp~sX8P-u>6^~qxIO%w%Ff~y~Mc#%(cWBMCE>x!mo-{;wZfb$U!F_q7C~cr-CA#kqSccQfnheJnw9<D10oB4yPP>98sVs0X%lr<&p(ZzjSuviiWC0Gm+}UmxHnsXN+u?N9fSgmNa|#SKbA)kwsNVehQG<Go2&aY^cP=9}tVfVIZ@rZ;D`z3>v97(lVL|vw>76VO`1*<WJIT)gXvB=0e?Tb|QbQ0*{9;mqL!V*m<DH|zb-pcE_DWLHJ5BY<d_4%LiS5$GL8p`&hcQKGxgA6W1pWpT&O2Bc%mJ~B>;^>-2T7Y~oI{wP&ZZW_<^yT0P^Y{6l!R308ylV#lILzFGz*P~gpp)zzNTeda)cXRA}dmE&*a&Agcg;h*Mj4+-%ja7zt{T|_$i>(Aaj8U4^5j3gAp2S8^6EcVm|wfRj`Mk0Juo*KrSfGAdF^`rUkWNQKUC1V&{yCI$W)GB45ALzRpAh<`V94br!)<(X)dB`4Dn}IY*Nt76~&u*5uv9nhbrVTDw8xDS`BYS#WN?ow{169^6PBUC$4^g`A=cQFdLQ3rN@A)Gbn41L4^`5WqT^uPKQzJ3Gti?P&tJkMM|-1Qfbh>i`2sF}^N!$x~gLd7bc)cvM^x<4@x39v?NaA{g)3#89Z^hsS!{WdsgZ^p&qmc^)oUgn@J71+l+XQT6E7k-rPW4G!W`o$LYTn~t8~*ZbDdtV=UnhgXNeL}n&_bRN-gOv*WusMtG@^2cM9E?kPlf;)O8=*Ax0{v#!s0j8F6c!f&N1v!Z42Ug7*h1bW>jX=b8R}=>Nq>Kdh+<6Iwj6BFIKm<EIfap~N6eu<(oA46Pd93YusQwHV=*T81hMk!nz{0A*JmU3ZcNX3lr(L}Kvt+x0nzw~G8T<97(5NLVy!%|oFm9Rk(|WHi53ARgw)9R4;yfVo7w?LBE=zD~v7j0xLt+%k=|c;4&Y9$V&O`=RoLGcUBvNg@nu)*|y;zZeVk2sZ;L0y>Cn3TxWS3^H^P#)oA>25aoZ8#jDiZFwaWCb5DvSyLfM%*cPNf4f2377O0_<e(HDb6-XbbvW(@tv`jy|J6l-{uP6zo}(x!eGNr80w7fQW$bCnK%P(ej)iM`gKO74in>HN;AVx=Ek${{&orX~oML@@8cR9KgB5YVFHQpOQ=W36J@i&$xYzMY}qoUcI8ZOcLV~9a^sx@hYA#MlU1Mh#r;=Z*p}FOQo=Z)TBM}Vnqg*xj`rVa6<fTssCZ&k+zDXc;wYTTh29SP{<a^RF7(79Svg5EyARzi*WMisWRNQ-oOsqPn=o8t;H&+;JeQNDZFG}Cb?;@l=pQP)Hw;&DbLN+UaWxgr7(s#8)7Xb0AzQ5g`Kh92{dCiyIJ~>|AoMNf#Ehx1equ{d_zz+3ifuJZgG@Qn1)#_DI|)}G@EhWxY!nH$Mr+^1m!Mu?H7E_%p4z%Ysy%L;7V{@jXI)QK#WmZyzLbzB}m8P;=s3J#Kmmup=j8;9jfNleG`kqx;eVm62x>rCPiaQ(JSU(rh2pAJR_Onx&W|5XROws8nQQ~yl$b@(6*QGw1mNP-q$pLY{m;6SwU4IwH6nv3e*F_{?Ch9mzR)PxtY(B<$AFK<x&e4(4{GM3kOyQME{^P<?JX{vvn>KcXj!c1mq98Al>!>DrCs2n&%RV$E83xrp;qrLZ{&3`atRYWr7M`Ab~2bof$gI7WOkO!_KunI(X@mudokhXr=}UHN;)YQ~AvcbxiICiL_S7(VqCE9>1X~1a;r@^FA&}5>ps!z9Nf@3i|8V@XmuJP(=A?BGG|D*Hs0Ou8S#Se}JeSr_+@29Kqh7^#MhrzXej`^r)*ItGtk$KbagOxe7-l%Pq8kA%)o-%;hUrPOwQouP0eHu9Ir9wO-B)j%wAQB^w0`{HFtsZpoD&Vta^?mX`_>&9R(jEW6&rWsqK4s4tHZiIFo)9Lq*`7U5X9!V8(OuJ-W5CIC5694Tf$+V|A@S_Z*>3#Rz)T{8#ZOu=JlRaX;LTg8YKGX76MQPN}j{`{;L)Z@~Wut>7I>k)Z%Xc2p=**z#9QIBTru|-#N-P#n!<=wjfV!$zWa=f97Z~fG<y~G2ywX_hc6Au<Qx{#GCHG4P`_tDZcl3MCD6JYIN`3nh;Z|-wajTI`NTRYjRSQ{zJeChc&4YcVFifh(CuOR-C=q1brL_DJmx#R<)-M6WWb8mi|UJVc`@&s*^M9q;RG?C4uy<aEIaf!Hc)F2oZafZ&n3nWE215&Y?CC-YSNj;sY*E*T2H#}a?PM9(TN_=~fY75}mWb&K9$M>}Q&_GqtFxjUds=c2pj$i4a5{S>uyi3Q;B_85LjU{-LYONYWjyt4|XUx$PIO?!h_!TXS4!Q`AsLZZ@w}8k$BR@&2bqTn|r3L}<>hzS^EK;W-`Xwt+vS6Qug_`vzm}F8Eo!fPtV_4dg&Qseg(o3A?wQ4am&TvDe;i6r!JqtY%*C*oeDs5fwcd&U@XNIxb11{e)t>A%r6%bv=L7DJX1ioaiQth(8qo@OIkRThQ;IH3uYk*C0GK69J3$CL5>HGFJOj=VE*1;B1<zY8*d11PcNB0oE=gOCntb$|PM{s)FKg}?PhdX!maKt&vyGlTt2>-Od&lp%SLK#q>*K*Sx9DFJT-Q%JB)KvYNBYz|1$7uXvgYJZ;DL&OM<4Xx(X0_jU69hH(aSt^Oo{CLsSb>RcE7HUF-mGBu`p}cvTP~dT?Oa0GB7LMAvWMOz_$kjj8A{%LGU|acksFN2NSzc_%fOEnsF4kqp%aV`jc^JUf%E#S%{Gdw=z^CZk1WgqJsOTZ-VZ3vFyJr3Teaz<jPOPv+OU_THFejJQaRwh4|kZ~W3)_8$p*U;F3uvrBZj%oa6cP~UFSbeE3Z)DS;&ef<-9AZLLSg20IXAI$wqKW#?TV#V4jTPAOXla^d-@nbf}Hcqst2ldq<1Cc;*!RF^z24uM^WO8onBTQ<~h48+5IXU^)lBJX6nzs*E&4lXO(p+lQ193#fZp`R-TG6Kkh$WQid<SvL0!$N{usn{(-pLRbbMh?Gp2qWz@D-;S0~`Z&p=z^Bo_jmb<F+tqGKpa}#aO+k7`U-hBJC4i1!t08D&5ZkQpFRP*kIi@R9E9*Zh>(T(hDY2BI^z7Z!-U@G%xY^(SHK@&0!@6?Tc;i4OXAjIW0=NG!0aC*)Iv&i4QGh)OM_SVsX<MohAH;CAb7OYP;tIY=P}Cd{*0h+$O%Xe#PY1t&m}p2)D`OGeFvH>%06qggs6Mh@SWAQBH90Bj5hq~<apPu!t^iRsK#u~MbLehLvj`3ZmRPYh+tViQBC$gaXLh*G!)H~gIyfTYl2(MO9$$;5ODfo?t9YROSQl4Df9RvcDaf)m;DpPK7K*lg(`|M(pwJhjlS0d&IJRP0R&9(6;KR|wn_?4ET+j)FUE=&^l&h&vdR?ZY;UorJ+fNueA`?E5*)%KoH^6~N1#2ei1C_65{ZO2GEVIQ4&1JF`2DM-26@seXoNB|eoPc_Ad9b;(k<5z#h+lUDCu!z_6Br2W;$helYHtv{p~~vj0!nP6)~;O~1n;62%t!^KNIVS>NUtZZtF6Kdj`+7l$Y4PFbrc5EJcnT50{IA8`h2w@OtnmOT|{~dO9+*MCPL`SYy|I0EJJ;(<se57{d6is0{4m+I8?xF$mV#)vRdg;kZt+|Eg)Jw_*rO7K&1_ktcZ#6^d|Ri)xA=c$zZ7d8jHNNzJ}dM=+Yr4BoRvTsgHmb{EhpIkojqVY8EkxYnXi0DPorg<C-im_alU{J8hJ(W8(tFJ{5r8pMO<a(TK_ZceFx%%8x3#sm2=6huwgyeq5XZ1j;UZ!LdXfbv1i@kV@3s(#cEAL62MR`5%LyNp<TrM*$C$3oc?C<t%hxTH%Jw*t8i&bu*~oM0LV{S|h-EH0J4-PMb`}7<-w$1Ax5XN~#F(0XZ%VZio%`=V{hub;+!-A@qqr;-L1k>NVs5<I9SiCU`jE?aC#SVw|ZLLfrsHx~|j%9#WORkJDbf^jn9CN{&UFPET%~nGI%k5IZB!8e7@p3{3N?5P||ke~5M<MtL+22(lPJ{MM5Q(nm!3p7`^>kE5}LSZR56K~5%c{LS=zD9kPQyCCAg8H9?EYke&nA_IEYaZqwM+ew5sgXYO;`HLSLCF%RZ2sv$cOafRU3jcR?&Pxm{zEo*0GC+({U?uEaSdKp!R-bsC9S`p1Btk$9`Hih{PnA&<L*Mg!ue!v6-e>vq0{!jA3FoPN8qVsXgWiGZpH3E8lDz4A%yAUcSd&+@8`u`^wzWsZM%FO!s6oCxhbJHHi)C)JmYkswiV3>&O7d^h4|kPZiLq|aq(pJQ4U7PQf$aeWH&vRsNs!-|7H!rvQ!6W@p8&~BeuQ+Q!KRskH)m2Cifqe4r4yd$3>1GLwSjQ8J{2r}|MX;{LrUFQDSG=v`yj{EHo2h7;ffo7LEvX=f0xA#;m%bGtA1sScHv>2K_aG6=|L_e)Zz%sUoJeMI;zpHVErNHqI|Lf@b%nk-jrn*drwT~WB-_e!KA@pIT;MUg6J85535uAEO3-){e%k~S@tSm9n_7U*w&FWUo2_(4jo)t-W-bE*5y+9dF2U}OwbCcmRivQ=rE%9iko;7oT$+}Y*=IcT^RD@6kG_S8f}wGd#_#uRf2Ri^tv<<^y#5(bCJID<V{vR@eXOQX|*sC^FHvmGgGp;M&&G2FnKO1Y1g~F&j2d~)CWq=_nM7-Y+bN5*gcg1>yF`ed?Jx&$cwEf42>KwM8cfZ84>PlaQTXS(fAEo;Bzo|z`{q)vvm~VCO$RgKVFWHm=ik<0>7#EREl&L(AMqzojB1A__#JdSUtS<kwx65q|Mg^%X$?4!^Ejk<(j{p<_sbf+)q))sOF&hYi_j}b_2d8*t}63VT>@v+q+p+J%)Udz04Nb`3_f1?~rIz^2|h<XC{$B_fk`j%NdGNhBK^F9)tZb>)mMKgoY98cR;3Hv*@_l$3Z4Q(?tc~$Pg(xk?AQqy?(_?xSY94fRdn&S4#lm2z}umiY0BY!sIh&HHs(t;03tBH+ZVHZ}oN0h>Avz!vd=uJj^P`6t3sO+0Pp&lKt#9aWX`pE$v%^W~wlk2-qU7pbd8JPx8fTZZo1{AidR9kT`-?wiML&<}Un?;;9q6XoK6kU_oL<bjgZf4FaAL@RF)i%++7?e_!%I4mjhM76~+o&iOFjpi$Ks8b1}9cDstG9VW+Og3HVzB1NsJ$ithm_&uwHgG>;Aq~4&<Na4hLUbK*82|+*oCxWkCAtCuevmELT$~M>k-xB#P2a`v7wOj;l_~EssyvjnViObwdTXMGkHn$#A3H?2ZHg`ont#NYS&L3`k?>{O^d>`4X{HL?RGBJ_yiv83A&LyE{LtBM{@AwG{TvdN#N#w&YcMJ^9Gu7daY|XH|RQuQ+@0M395v>MS2!_vE{Gy<8ozbPX%1^B_wVf`oE$3s=#(Tq1KVech`Jw8#-<DGD>KC8kwmtIT5VQKI-n@u5O%xJnXj6SeVhK!8(hlvDb%M54Te6Y}U5Ldq{cAk3s#;2lEA9?ot&hIG5prki5x{IyC$EY;EQ9vTq@%Q#7gZ@K@ybH9L34{k_jD{zr{ILN3Gp9wB%6MLUk){ijv<ivgbq(y;|SyPlM7UqrFnX4&Ar8p&Lu`PDvvo<_EcpGXw0SW$LabokMnyj0zIB6>d7{&hVV^5?c(g9;F{A5{S9uIe!~*&y4jFXU@}*#Ox`&QpYI!ffYb19f7Dw3^8M4NMa5-nYy?Q+HWCv@IpADkGM5gxYISBzMjz%RR=7ob=k38RMl6C!Uor|Ea2|v}|I0nc?c)HL8qnP^qU(h6NIW-MPJ&kwf{O?uF&>~d|60BkrtX&Y@XD)n>$S!*nN>(F=@YZ0b0bXH?8IdSb_clX(1Y@OWEPN121oDU>pz?Lt?>3eR1BY>y>T_aI)iYm2EKZZ_*Y*o-Ur73D#V$4?5t-#wHjDO^CSWiqA@DrfRVgGMq~^IJK#DrVLlV0a1loT2-AQyRqm?*5w+(#SFvAdgFb(6s`grL5NEfvF9td7Lm7}L_O7lwX$WoxK&_rbmERlGEg%UT9TDy3{ym2Vq8-IqCH6+toHi4DN4+qQMdCKN0)Klr6=|0Q+;)(znmJ@tSZ841u*&BgU!H8{!=UK<Z0zX%ZxvP7ag{vMjB$%WSgT6T1W#ef1iBl*z(5t4s@3DZ8TvK59Ruuki@G1HA%IA(0<(N{#&O<BDntvKw9a=tEhUpqF@;i{)gM=yV+vGq9Alkr0arx9PiM2tbTUXv<m7l_Vpf{?QW|wcgA17ekw~9ZZbMFG5yV&zpz)PFpdbj1O(q$Whrq837_eJ>gjf!fiZa1f1^6-GNnKRA|K5f2>^o$XzZ+J3^O~_F!{~7YWWa@O!gWUOOlhh&jC7SkN^%6(;N71imue@p=wL@yN69fl$;Wzjm_8P7h*P(`w|I%|L1OUN47Q4(n`nRE3EI+Ib&kT@M1rXU&(7g9awlL_iQube7d8nEsM;y|QXwifh3nhS!0xikyM>%yt5t7OlC!Rj|B)q!63(Fs1%VSn&|Zpc;pu=4C4f_s$Dd*L-F4yPJmLSv4v!XyEe#+G2|o2-{Y;j=FrZNj-wp+l4ic8NO?2lVA%yFbgAVpmJm0Wxm*7ps8D>0aDGkEZ(D*J@GK?8#w`1G9mhV4rc-WAaJ0+5Ebm}vNv{HqRynWw#4DBbMONO?%04*{F=JK=E)cj*UF145yy%7#5xMfNaV48Cq(-ywF(63PtAo)t*T0?LeUwCeU1&C;%YAy39H$+;}O@7Ztx|WWT+<6R6cj>y$Y<OsawKM^5@F32i++6z8pjLMRy-=7eR*-Xkx$dk<<bz6kbmBn>U1*C6sRNR0B{6WvV#t5sWSxaaqh0!??2kbft$`BIdm0*asi9k?Q3vI$<9DpUW5x7!vY_oDAkeOku2=~tiKMdMQH}%5)!}i<%Rjs8Q^8)f%{Bh&5aH&=feT7dJ0l{^?8_s<_#-mjhQK!{O&CH$Haml-%!V(xHab!nz;Q_(?`x8n{QCqR!;V`>fP?tI05Pc&a0tDP%P!M4#My>dUH$Nz7OX1SaF~g%@3_naLhJDsMRhT0S{fR9Qm&zrSSBo?v?|w1F<Ge2m<FK?3(|kyFV420jfxQ@*;#3zaZ)q|vaD&m%2d8yb^+FP5ENB)`$?n=CceUcn=uHv9VnK-;taD1;rt}#mmhj)LY?*tYkR4sS5x~(Q~V^(jDH(oHTs(GDX9a5+aKzej!72Yiq6b)Bj%2$k*2*vQuVQ#?XCk5K7i|)X@Ko}RmkcCD`Z7Qk7aeTc`+pWok9j<%J`iq3IF7WaJB+d$N*gcTY)PT*QZ$Xelakpb2dQ{67=IN@{yP?HG?EJr=js?^!+7G^&Tp_ZA2&TP8ipb_%esO@+mQ>WuxV4b&n#CxKv7WFu=G*I_RJ#pEZ7!EShVj>{amn)=y<4N9~sRJJe8msKtG#GUF@c#YXB73ll|Nw5cVX2+ml~gyMwfdyx|@$)deIw4r33AKNrnXb+5<WGQl??iWWhKv`J8zd{tg3?e1MP6$9NuF7NW`m`zSgD>Zup*K_Z^4&R@d;dm`uUU8Qh<yI)hj<4?%*gw6dNGw;c3!D76s~q-<(pYr+m%Y?P-9Q{vW<dV92HtaIS<lL*QFbK;$Wl4?hR2`6CGK6fU7IZ10)pJoxJ<PL_GX*tT;PuU1OO`j8{TzgU(kjSBe16K%_mKxcOiohQ1Eo_#y0+sH-UhN;m2z(x5Imn`($Sd{vQQLhPXJV*=jBOX6EqcWBq0C|a?rKhBIFGfgFU6h%86gcd3!f-4KGxZQk5nppP-&j9&*q1Ahpli?8;HB0m-<;^*FQy@d=+tCfdQIH-Yz9*}gRP+IvSJS=#0t1q7Q^cW}c%+3*z2aox6}4EGpu_Lt0D;!hF^*fU+e><A_Rmve%fd3qk^=Bsn^^obT$seaal;_ecyZR?86Z@ZAMPmNE%VUDSDGSNO5>9Dr)}sS<9O@v3f&l284Dra8ZQG#aUq<rkG^ycfC`1CAP27*H*%cR^;%!Y-OihkPEQaKBXZTL2Z}>W0_^omoip-fi~65lz%&*&klo8P8__tY?wt-GK9@75^y$oH1T_}Xbk$kLYSH?vK_Egoz+zoHhY{OpttwVv?Ys#7s#U`Z+@KRUhMpncP^@|GAUM<qsQVy~<&x`09BNpqEV$0R5f@<KQ&D#y!xHCYJuALN=~pwnD_!s<aRK-jo#`6Z=hWc%g6QW^Qh9QoYerdsi=I^EAM!dFJA{N<k2RZe!Tbd^Y|mEsi~K3QNWzer5dM%q-(xpk7p?QH3)Xf(T`c|8;^lpch)Gf@EZVQ}ERe@0Pk(`hvVy$)qtUM2Fc7%&Uk4VyIt|GHpF7r1<_x-<h&~3~q{m}(SBykCKx{Dv0tQBQ*%@KPNn7W8k4;0+8dIa|;zc5?TP=nuelu&P>y~>MRA*MjCmne5yoGU-k%_&e481ESC7i;>@Ke>r7!ki0nGA<>eB<n`c3WE)AWVhB3JF>-M)LpdM-ra$sI#DK0Fr#Y!gl;Ixmo}u4Zb*ru7sEhL9^u=VBpazYJt>xMhk~ZCj=fsd+2Ps*qN4~P4dPK<o|7Xx?xFHg^?(g;4}uT=M+GZXF;GL-^k$lmKJ?R;ZGYns-BH`gp&koz{P}V8U!5%I)gr;L4bB*7fq^}m^szAu7pf352)B*5=K&;rvxH!Dw*L>{5nE3FC{V_FHn93;4955pnzoWbhTcmvz#chwAEiPVtYK@59V}t`h$4|y)TVP!1L!PnB74FkU3SjU&KbEA5|V;*P*}T8XL807Rw^ep$VuP{7_PW?V#~8&(w4h++c2fdqll|N?HDF{tWLZytZwk?A&Vls)w0ic8o=EM&OPW^V~BXluO}q`m3Q{%IV&!1m1Kz04XN&+~3<+ve}TpSl<@5x`j;f%G#nYV%Q$TWz&#GbC3-0)`p|?1n8o5=cq#xBdE;D_U0ZoC*D+VQTH1Y?dEna+Jv{Fv4JK=fAKUHxz)FbobRtEc!0@%pj}d+=FX`Fi{8zG-?c{q$_$~JS?)P$`sb+e*SH-_AWt$zHYTpQ5}f(eE&QsSEAa}m<qhn<-zrn{+kiuR6a1Z4TY};}26RZ~dNutl^)g!<J1b}(OvM?Bh3_c0bVy=8uiJ?1B&oT6_8lZpLnaduv~@rxcLIkM6nL-ASMI7<cC>GxXlW#6F!#SFcy)=y-QftXuI+wU-9MM=4J&uRR9fd6M9Adt-gZKX$Vc92rARi5&*p#$WJWd)mF73R7}8f)E^}1jyG_Gb^<7f4romGli#kFK<ysDGu~6lBU~ybhIOG`?&&<(E#Z=r(95}*zQzKdi8b{363&s!y@BL05JkR*n`GpJ0X5~7q^RnUm`V@3y5PP#*EZ$y^Qrl;~c@Q-bSMUPC>(rEx3CjIY0z`qVk95-ro(eJE0bL@ocQ?A}q(c9PKCUb9`*V8IM;DtkDPf}95DGUWDZts9SSy2qywX^Zdf}0S$9q!93WQl|dvIeToG-(H1id{)0?<EyvBAQH5v$pVZ2=Yt5mq#FVqHZ);xrUu4#RuEhYrFQ)}eiBe(~m}RfT<$s~&jWc4qRXIM*ej=ik;mBw@i=KF@?bk&{@X$m3s06I^rOccbSWqQQcTdY~{f<74y7OyH=#3&>o0TC$7Q<p&>e*crNk{)==N^IjfZO(37=ZTc1ZSQ@*;1-m(~$E?GJjVDPCP3*}*oKMG6T{oJy)4DUc)GULj#;7IHPpksDsu^`P_aT`nT-;dqot$NhtByGru4)0<_&AYMN~4?A_<%P?hbY)_ZPC3E7CL8EIP|&h6-tVg=OLp#oS5%+1$k<}N(pg1!KIcX#BT0&g(?^{&|qRIT_M$)EKa)G-I6Fpk(TX`2gsE`6Pqd&x<Z`rm_`nLBox9y(x)jq3C)edibh<0_woWN{Ix7J4+s$t0;7{FDsd*DE^)I`2u$6xA)<WN`jYZG6{c!>L807964dObUQZWH8%>txp-jDS#TS25rtJIzfDOx8ZVAvM^w9mW_$wrz@~r_x0jNm|z(5qZ&V<6-8g3kfDTgkbKG#OWS_VWF#+Vawp~hW$xeebyAJyx1&i`JQO26MNl@HX1yiTO(6I!xH;o_3;RU}czZj>?T-uT$!{?UJec6XN@+eJ}kZ+}VF3+T+ZE51}TE$~Tlbv?PWe%KBepu*8Pu8do&D7eNchb<?@%}!hP8Y+WP7%MIo<usY#Po-U>9?rbQLtT-w+`em2%t2HkeMObPb@AS_qzq(VgQ|wmpSqSmAcjwzp0Y>;*y*s>i0sl<+v-{5GBkQT$Zg`;UPwe7NO<d<q}g+?Pz%SRIsNxg2~8=BF2l!amw<b7s5k$KBxJYHKN^hONy11dn~ZEV0Zc@B4<+$7ljsVGuUE*i5LifI3&fb#jWpv#T{d7Xw_wXLpFe^gp)W<yGmV3#l!av6hDbl-6NR7FtwjLp4%UMtx=>%g77~K<MD<Vha<|oLq6k6_0EiS~$B?beq8&~sptC?Dx}EU(_~m!#gC3~XpRjetC%#v2@eUWoob{<-2mR?KO}QK)T~3k7^l6`Gp%+r-ov3Fa6(UG6iBs~uMmO(A;oY#>gz(L^k0*ndcuzDGPpAyuXa!U@sJ=jlv3Xw_=EYSvRQc9p<J)q4?4JS0BM*3uv6P%0QU0g+cp5CwbsWp*8;t$8w{EQ-{5jv+ADBlnhU7N7;(%B8ELBh&s|l)(c)Y2mK$e%`X!wT@&^FWT(vlXyT_g@5IghxCK2JkmAAqtS+YLolmh^N-Opj@J1O2na=<g9CB}+N3DV-B;YoJ2EtSb5fK&*_C?A`Ffn!a{%Lp$VH2VUt9JF(&oo$661IOpNx@w*yMnZe@xwzU`!FpI8LQ<!7KvuISGzl14!9aN<4YG8legA%;5kPkpv#CZ5R129_DQJ6)IA?V+L%QPH_5gFhuFgG~qw$G5Q0Q!Kgxd0XXUx>y#JaeHroOE)4JP<e+a}wrDdQll7DGHC^aMIA-HjnWG3n4gq6CsFYc1y%C2|$$~9Z`nfA+d|aM3XebHC-hRMb;ic3_|`fRRTg{3euK5*kTqhRb0S`>l_T8Qw&i@O-iGyW#!n=)`i|r-I$^;+xDI~OX_1>?yl-2qF~Q}y`m1=VzL?cDDIxj&gr5t5{VShK>3d0%|~-@L@Ni9b8$&560JOlYF0r$HwnZTa2u!*4Ha@!t%GD6Tt^3uLk<W&tHCwWlEJ!AUtwB3nt)@kAmTkp-5>t`%eA1La%Yi;yL?epB2x6(W_E)@3{|5;TY*&3&yyp^Dsqo`Uv*)K@E^73Gf4bl9jN**gZfjA^_x_b=CEQuQh=D0dPF-pf^E`STzezoBme_qiqY0;0m<HQrQp-*`IKVNssde#==snFy{99gkEX#It6{JEcqo>%11wB?3CPm@hE5<XKh%h>1MUWlT(zDK7rUU`zEG*+Gq^NGiJk5Ym0AP5<s!{98F}o@=1v#Z(?%_QU6IR(^8|a))Q5%Y-+_SHmQwP9l6CHo0s)dly`H>I>bH&socN5WhwJOc>%-AYMmLe7=x!TkEe}AHqM_zdpGHtWggw(C{B5O<YKDPV`NHW{E2cUFS5c9$&_s7yxES=$ZXry@vhL~Zz7;q4Sb4X(Z8d;n!dF7fv*!0f7L%^u*y_t-Ccj!5>dli65(#J(h~7fX*fCcy6UTBP`+5|nk><W10@&D9zD2usJ%Un&-s;=7TMxnm7YQ-x<1@l67m0R%0FTVPOEwalo4&ZUW!%)yI%*$vq?Sffms`x@wj;d*Yo^Y-eAC4kCMtB(8fqHCE~pi@(V-6UC9O>mKdwG$7_dJ%OO98J7s7G_Q%jww6ceLX!~4;~aGWIkxNE6t<Sx`l8Ua!v=cdi59oL!ubjI|s$1(eISh9P{281@*fMrB7lF>w^i}O4drDeA8GMx?y09651kl{W<R|P$y<y`pi2tVocYsC1dDdvjz_l%)qO+bdV*~4`C-LH#*i!P5SU!*bTSa7s+OOc*va59CpZ#@fcH4_c|I&f-U&m5?~;=`%nlOvytm)Wll3xlgxnMQDm7g(E*8~pLWT4D5;85iyrNidk28!N5A5~5jERI1=^d|ThM&Tx}|eWw=?TiwJ0dC!cW$xI!*b(bYPNui4OyN_~TAWW`GQW?d~wuA0I_tQ%qC*FtiJ*Z$uxKoOr6Qza_`)E3SO)SS{kT1D}QfwXl^t>N+o_9NPSK+DN$iuDXUdO8e6<;(j`PP31FP_>5Tkr0<B9%~i2+wze=m$7>$pUNyfueXBG=+`n1jR~O<}vn@{2Nw9%2)Om8F#Zc(?}G9K~yxI6`oP~8c~ZQNMe#a{x@J5&SfFYI_@#2=1}dH@~qXGvG5No5{6-PHT8rFcrZnK{(BmsvfhM&A8O>0KqvbI7#i3$G$(YxYWThhVe~IC6<yGAl)i~`UH=1I@<4G+?n(|^{fJF(+BgtR;jCFsJQ0==@pKORj^_Eh(}Eb&89v6z+5{t1rKWk<CL6j^;`eIAP7pKzM#)+;e3YF$I<oO>f(^~@k@`!Rzhokab1&gT)e?s{XH4{`;Al;8(EX}r!A$$v@W3I5UK!hP&l(mIN00)@6&mvoPMX*5XDuo@0XJsONhXs0X#fD_YxMN!fXs1y#PcA!1i!2QYRs9QS920ES6CSF11Tj)04c<m0lf!;eE_qip5Y0~+}(yVu5&6_7tP_VKZu7yuB56-wn49K7xJp!f2x805dkEcn>YpBOL<R$Cz9=otD}C4PDZ%0S4XIrT0-U)>7RQ-6(iN-^wH|e(3J#0nYtKMLAGno^E1zI5g(|+JcZ3CRtjzhh##GGt6v<1KV9H0?=mZ)Fn-3Gz6uXPlua?^GSN0A!U9L4EA4*XSbhx@LXnhvZ+N%au_X2tyyWVjBjGYB0oG~CUnj>yLPx>|!hRi0QUqNdB4s|(n{r)~jAZGOtYED8CvlqakNH^w?GxzKF`pZiLf8Mu#)TeKaLqu7BK?E^5}*$2)SzA-Da0*1HFaoEVLAmHd?H$=NgJBWmlv5~2QiQzF4<R7xoNZww&vuSNAZHQS!QElIhK>p$5>6*i@{S(vV{eEcnWqhU`45wRGR_WNgF>mgSCW(RHeD(_O@@FI3QNdWw*Xd{ksVg+8ZKW#<AV~BgZmLYaQ}c7ok~h6b_HKU=?bfR49lsILdghFGkoLfjK*Ko8^ehPwarQ?|B4Jw@MaYy!-#Ks-eEb$zsHS0C2lU(rE;|C<E5w<gMFe6-N4W8E*Jb#sy0ze}5FHiF)>0e|m*<n9I3$X_zWV1fmbZl4yDockX8E5m)$eQ2L{@fH<u1EBPa07DFF`BJzNrMOc`~;(`y<w?i(>7>z#m)peXnRS1xufdyO9Y*X?MEbtF3@Nid)t|Yg+#a%&cL#W53M5Kx`Cal<|S#+o$p0u^r>yF0RHL^q&isy+tk}4$q)k?!m)r1%it_r*1-{Mbe9Hst#yy$VzuY#;%5CL;ON}OzBx9Lh9VMjHLS5QYIw<kaYi!B1!p>`Dob~}HHkJ9fW+`eLcbz5_Faua5Az!WRie@*|qT6q`Y%<@r(of0M8<*7U?bf(TMgH3$mzAkybZkG6CYhv5T>LY*rVIFt`*8CN&kAdj0k=kzz!$7g|*-?uJ4oN#|Tw5I?rgab76vdc-KlVvboD*>Am?g_$q(ryzdixG6t*qDdwa61&$Pfx>P%Z>;J*Nt=vRI6rp+uul&NEB!KoqcXPLRGtR`=W)WW|+T+Lxb+**$2PX9&@4a<&+?=DK~&wE?zCD<151yP|vvkt-NLKdoqaXV#yc`F6zh*gr>iO&T@P>f^N9HoOlJ&)`*aJeA&H65TFSAo;^Q1bTE%q4p=ga;)s^upE5Kgb6KuA1S~Ub_WzqP)sHPdKBFsAP`kS3OUjOlHW;_HX&UQs>1Hvl(|X5r!=Ji0000`0U`qH0pkJQa310e9lIEAMwa#vP3@!#YdQrSz}ZCzV|9siE*EGIhS5|rT!@fyR2m}LAffKd2?a8swGLC>YrU!55ECd<u?wBKgmhRKT_2sIc>@Uk4W2n?9NJb;Mc7PmK_fOm0g;GEkP0mjnZrMw`l^JI6o_&NMaL6nLM<(~lky1}KJo|`ZW<Or6jTt@SaGH+qBU~=p*)i)xZtTY($VNtIJ{uM00&IN^FKk%Lb(qc5|$^lC%&`4#LXUpN9-6Xg^V4P9uvOI@JN^#uz-QYAC$ln++3iPMR2-!-5?!xewEe`dBKWBu(XwZb<X_?;t(^SgscTh(Dgh%QVA2bE6t;RH{*DNo=Ji*Vp_Trp^;xFWFPy|$2y+s2<dMj<e29DLSy1c4iOXu!$DO@{Ajcf^3XXz@PQ79jVQY|&><|UX2~6gI?ftn+4A`0qr%p~^KcZ@f(<B(fxrTN$nSRw&7`M5{d@`YSYctx<X6rn_~#xXu5`32gl3BwEmR=}1ED8~!Ne8OjjK0X9nukTP)33kzRD+1`cXrdA~ewik}@V5GIt1_u;E0Xxmdt~1U4ZSt6)$8`ons@3D|)W@ZlGT#3-2l45bYS8C!ybr=kIHLM0RsqIwAb0?8z)U^b@25GDu)z(5G@5r|;y=)xNi>P+ARqyRJ^fC>NzK)?YakbnU^-~k2TKm$0?fCCU901!yP02Ba#f}IdzgH)WweNHT*aeVyy2tiLmW#J4nV|sjrX*2_!6-Vkx&@7kBc^PxD`L^!mB2&dC5hOSmj`?BrOobi>>+n-qsQG`$k>#ouo~XpXnV`cM_>b$zB1FO-*$5%sfNS8WPuwPcRH5&<4hsbXh%esi(jvHOs1-uX@q2`zk@C#Cna@60B<PcJOmV{^Rxp4eJ0YfN@BpUR1aSiI5pI*<B`m}XA|xnS#r>h0n@!XWJ@@q*vcw&B+uvLe8Y<=^5&gw~W{6e93v)tLE(NX=7Bhh~y|geP98Mm>B5^u)nA4qnCEDnvjcH5{qlh9lfEcn08LPsXiPCCBK_oZGl-b}8VF^=K0v(KogA+T^S&_x`f6Su{`$obm1sXjR=m|0ICx|J;jB3AoxQ3S9*E(Yy&Xw9lEO#t4ax&EvdkpJ!!YiuCu$%}6itrxF0K|B3voDKy>e2LEoFY!v5nv!Z>bTDoKcPY{BYl-2#NX&l%8A;K@dZV;GimK1q+l!!lFLZ8*8+REDt+h;TrF}qtcVcJAVV@TmRlM<a+-EVM?D>y@F)r{u>~>A3&DbcrIM(Kj2cVK$fDjRLC$44V!QH;-Y|LZ1c{&smGA%qv$=4nNV|_c)%*0rgm6NQP?2hVad$GJ__WA+=F+bvQ%?1e`2@>ESWue8B)Y@H4qitSVnP_=peBD69FZh9Vs=PO!b~Gcp3zi82nmx}n4p6$G#x8QJ#L6wcNguPFmvzC|0$?BW9ECroSIH(gJL4wvB-QZ(qDRQN7n?#MHDkF?wJ;Xm%B_$<Q1!&zgy6BdW9HG5Hi6Yl0;_O+dZaEi${oVLS`y%1`D#u3BvtmMN)~%OpzMB#wMFJsc?fe-cm00A<B~su`T!Opga33&iAC4nWHicg@$$wV&()L0A-40$}V<!%<MyWP&`uP$%GbBV>`m*9#1=O$OJ(YeAx`CCMYAgpdE;5$xNKGT`Xk9l^uT;BI4-_B$q=nlyhPvGoBJ6hZjg^f|w0{2F8?oV}kNb+Ld{7*?cz?U+uXur`K@Q^+t&WMGVS@h&0T72Aean#?qpkRzkEUL58Tm?TzU?Q|pa+ghQs#A0_+lBxkZGD2}=}zB&~CwDCg4%;uq7NP~!bEx8zmpf#OrOW}^0eldy2OkSZ~Crv~bA`OTWhN7H@GQ&Bf-CMD}pz4xO&X4fBh^pqVB!skdFlOyEh)*PD7LoWA3l(y~<0+Yu^!Q(R9d=VzEQ(;Zm5Z=4kdR&CVm3q=ON=l6K9XY0Fj!xotc-%xyyPJhb1alu{F+CYDDtObphQM26YOj%5oA6`(+X`Yu<|a**dOviJnR3MBc(|H${yFK8OY4GjUg%pr&oQe42K?v$9@c}3GY8_`ue5qMOEM<Tw%Y!NkZtr4`zF<(<?mc<<k99#{^MO%Q5BZJ#&$eJ}^Qd)6fn-=KM;SEP_XMI5sA5frBFGUx9t!KnXV?yes91#Os)cP>?9iK7?>67TIQaIxK#Ee!K8h^=`pwsfEu}A+ADV4cSIQu~RJPqWpw#NJ<_JJqW{0Ss93obD5AS4vgVd@x_-Y!^fl*p%or+IA|7$R>lT#xUPlkAc{~^EZ#1x*O>RLaRj#PSe-;?Mnn5QR8%BpTAk{HWEN^w*yE2({k9S_ZDY}G(IhP+CL($xsU2kxo~)sG)syfrXz(ON?DvQ%8SCJY3DNL$9nHi-R2arOn4wHKr_0IM?fL>yIH9Q&h`mEFOv8kt@<L;6FbhM`-yF_S7jltr5fPrN42xp4NPn0Ilab{+8KKa^lFNoNQ?1firy@b0g61764GxDq5Fv<6@+|xjbjUPzdFCCG=xh-)3$Y6&qGLj5dZ}DJtV~!T&g6S4q`b9X!^cGbVbTzd%BTeGZ0ze10OO<q2owd%!O%3&1JeLZJtScW6`vW&#z8SO90ZGDFa<LlMKcCa000002%v802DU^1xR@-(!BLH9IU#6X=Dst|RrBfS8SnFOEY#V(CdMek|77Dphpdfo7P~H$qB`fw$gA)1t?&VdWk1C}e+c%zOjZayQ&*Pe&$<o6I1gQVdaM8)d{#KxP{(GXG1S2H9h4z>?>=xql&bsVSK;3$z9bz*=bzt%7mJ$cPk2%<KQ$B@V#E0=<P5LogaYx~!?DL&g!#Zkp{S9n5g3f-f+^LKHOH=Lt7+&8E2Y%f^nWejJ{@IPQY1f?SQBI7+hEIpc)to_*S0M{KO(~fL+gh^l99HfOL+%k-E~7L0*Ho@br-MoJy)X?Qd*&NR@r`&1r#Zu{@EyaD==_2w~W=Hpki=p1x@|tI-zgz=$;kyc)xpXIg5hQ{6-5{Qcz7nQ(AK|V-uP69_BOc68k8e0MA(XN%*&q4HE#MMZy%0O<t)DIAnsuh&P1a*q}`ajup`R`{)a$U`JZ<;{2Da)m{L6?=jF2@v_s<CN0FaH42n2)j<upFw*X+<2Qd0eZj}K0JJ=Z%V#!vQ{zqKfRCvz{B2Qy0g4CqhE_-w-nF|_Sj?K3$gn&ZwN6zN%OGwHfC*<;Q3@-%^S#1aPSzq@V?|V51%Wwu6$>OSNJxg_7lR%%E#8ofT=Ctwk7sNxWg=JkKk(KKolulfD7Z!|swgL9Sm3hio=DKrI2LrT&l$U2T(N#h@&PpBk;k8twv8zYQPP1Rg`I8`Bp(9O8}*+iULy!EE9zp;?STf!Sg1ix8@SOk>FOIyBCMbolvfvAD(?ZW;%U%b`~k{NQ8o-Yw(!a9MN~z}5wLikH3NPn*$Rq^08#`B%rF9WsyZFrD)VNqLL41WsAJ6=zy#KH-Rl+4|F~Ji^JbX8ufu?f&1Ni!S_+gfAhMa?z?i?z_T)qm)?UTYG)kS{A*K0o#Ya|jppyLC`a)&zA4t)@LZL{8i?g-p_)%Uk2gs(_0g=Otp!89S0UOgoDorYzz;U&%s{b&XUBPcXTNu003$QsJXs8NO#A<*^WY7xT-#DeAey+|Gs~ATCVX~rzn3*<otO)~YPpFKvE0afLf=;?HBq1v<6y@NThlL>RaLE(2$qbNc&(O>V(tjI2)FX3N({(Io#a(5GLE+k30`=6iw}aX$AB0E~(gc<{jIJs18`gGOj2unU$7yiHr}B(Z$dg5?xUX3RX!6BcGDmo{+2VfEV6|J-X5!w!0)Vjz+471(Qh(oS&Izurr?I8H2qWlRURg`1s8wW*)3ZN+sznbOI7JtDC^KJ4)kqY^L817(qe5i%)2QN|6q2$sD)Y-_!Arcz2`R@T@qf_}w|e9Sqd*Ybsl8wIwlLcKa;Y#3=!E_a!_J7{vxz6Fz@*u1RleNiK-p8kg6h={B85(CykDiCZs@=FJ@MfQeT;dJXWlhx+2dfS56B=J!vb<pB8G&}tg^K8JEaYGh_R4s228flG=f9HxeKX5M4^T7^3AH0xee?kV~9AN>Gdv99Air^DtdT|63)f<HA#5~r`l5CMLH0ZM?e3}{U#!-317b?I|93wi;sN(cZno7+3-#QJsS$X{592o$#H4@eTb5DczbVE2<l$%0fq0?GY$^kP`~#hAbu26?ftkV;hIr%8L29P)tks@*q=hv0f+&zKCvnwS5dLVC<Z%K8<2lH#tzipsLD$i74Ti0eRTTGHqcmEnDp>Q%!7n4<KVZtGYjU_Tm2(vv=ZOEIJxz6W}mAb5m$5^tCDzVdN|gh7Z8Z>tVH&dYURQU2W+i5MTeV!ln1SRVf_@HsjJA<z3$0tjH!oU#3A^@ht0>BHG>1B1Kv<vYyC1Ti2hM*L`}Cf$paf)%Q_bM-;yYGnpfRPYWvj~%fjfMDVQ|#KO<Nqv;sB0gc{P156cnMn<<L%28S|W8u<-d9u;Fd9mIZzHx&Q9NH(iu8ub(ku+A^%-B_YnP*Z4p4G8~oK-d5!;F16)+pN69Rlky%;|(*4*bjw050(g3z%Ba*%&u{+5MzP#jN@F&&!oGW)AVU6bU`laA2<GZgN08(hcGPY_!dYQ&AD{(ookh=pwp)S&BuFYUw|WdneN^I`KH1JGJkP}y8A;+O%v}u^EmV`T&AWU9~ed}aUPNTs3Z$FJp|V<+4#!|F=nrG48ZGj+ei&!jZzkGI8?%v=&-&MG0XJ3t;kD<ZO>~WQ=S@?gOtlAY-KcdG|PW#Yc)Sl9#y`348+nEac2(`37LBHUoa(Jt}VPzi(Q1IEahkbahYrRUs2T%D)?|l-2wxGbak*h7LYd7x|^x;x39;>oIL`#|FoZFRZso3Il{okF{&2%Wc$-5DnBoLnfl^jHX-cIFd@Iji4C)`)k05oha*%j7KzBuwAJzIjP<#qDG~qwSrGEWq?HFo<*^@4Wx`kCuA+5qMip5UR%AiS|Dc3aBwN?g-GOSb){boW!3qe(HA?&=I{6=7?mhA(^qE$KNO~C362@{8#NzjF>*i_gwU!|qg_TSy$)a{Uf;LFa@+!0eW}#HIG#r6nF#$<J3WW~E@!kUNux6FoRYT-#%~|CLIhGHy3A)3X)0ag5E2a8Y2A}_sR*p15RW*NK{p8g~Ki1P~lQ#XjeXMeIK<yt%-lW|}otcSo?gRGpQKxuN<T+NF1P)b$gg|R{l;_m_gRv-ZA&PXk+S3PY<?IrbCp^=9z##go82M*A-g%;NU*y^H;;!cSJUbG<`fabQtrS>XE>LgW9b0i>omEUccCYDSB;?`Y*E;jp?N7hOHd<mmc*PU0p^A@#tXOwEbm;A_-|3$+*!LCeixPc5Vq!N{fcBQ5%j{Nqcst#HrgFcS4%+PMC(<hV3>lo~QtePV02(fOli0)at}**CekAC`>Lz(1K}TM|pabuCz652Aky?_63z9YO(Lj0W&af*1b;#M_uOJ<WV)y)BBDEzfs*g9$*}ikVcHgrHMEei4*#_%t`Rdggz}Lga^Xo-URyp;neyo>~_079Bnh~D!hVoH{5d?^CEav2Er#K!pj0j?Jo8^Ka(L?(YFFvwz7WGzg8WbK3;&5uwmN(;AcpPrBR8cb80sjbz3a_YO6w62oU;~9fFSBF>q5(~znYmgU%&LqJap5YIAW}OkCCAeLIQg(A4#VPAt0Nx@c}ruTOyYw}`}>L3>PYKAaUib4rtg=Ei7}#5wM8Bs>J;=?^d9iTRDrQMgj-Ho9Q#}yX=|eN;zde%+JhP@vx3Fy?TA|`(VKJFVoX<c^|35?#0^$zAA}B;pYQ+yr|HB+pL6f4o}t%kcyuXJBu<zLwVY^g_0uT!w<Zx{)4s2Y?OE>jIVFFqNm_B@cp>{x<EXHu=wqW_B^HItx%J##&=*^W!DA84RX$pP0!f@c=J2eknh7mw!iGmPg;GDpv9&(yBg4;|l)}h+OB5i;vwFz`nb!D|C|spNT9vqo25kigR>7@rA<DiB!LJy-Zk*j_51VdbpeG;|Xvkb|<^wfpBC^46h^{dud#<r@>;Qqpp`ns^l_265c8!L?!d<B}*Tcp|n7Ztv5{kZvMOmv`z^f^TE)lqhiXRFrBYONnuG3)(rjJhAH~tB|ST{JzX6KD`?QIbF8D%a`lgp#D$0O7AhZYF#UTP;LAM4QQeJ%|V|7s3nISh*2_&+Pkf^w%k<uHaRna_Aa^A)?}oe?F+7gxwZ!D2lb|GJ3r7U>$Mh`R6Ms}Dxiw5{oWfApsi@-3=aY~hVT+kcG5PyYWYZ<HxAqg0}Y?uKo--s-@YsJZ>1@APQ6axz4L#2}nRFd8J$e#31pY%19+4g6hX405GCJuSFb)b8j4Sh6PuQ9B{YaSW37kfh^8z)wpjsxuWjGAQV8J;b6X9y;*k`)4C2EH+UUUML4ExXu5`WSty}6@RgNhf(GHne{_ai|8VvX%NcpBoM?Uh$pJ?QVJa8#!(dMXOq@=gH)e`1ViyC!bN$RPdXF~x+M2WDV@z<w9~sZfx1tL=kW0ThpC(_x=ee#l(Ajj@!p<rW&mm^l0obWg&ooh3F%oK7#$r5tJLvUmg@pT%d<^wNhn8=p(j<25o{enOMWYwK~v~Z8u)<;4nF%FY>oCDv^Ny?iz=883v$~Y4on|K+4mR!&)FW(D6@;Ed(b%75pb+|)1_w%tAoa14$UH&FK(W0k)8aP>SoLhZw?xsToMd}YkeWm$cYW&MO(=l9dI(*yzz;PmL8-IL3Yv{sxzfI1x&-Q5EmDEEy{4ZM>;{o+k`c}{m_28Vl>yE&q4XxKzhcUF-yUJ223fi3is=n+JxHQfw%z-TL_Fp_u{2;SrwO|P2#4$AgaZ>DXGBva;kUal@22cd)|GvUO{Aacq?7ek5+h(IrrN|RC+ttq;J?F-U$VtA+1;NT5aUAeqcAFz13%*fo*Hr#a>nbUgF9<S@KK<cUPX$Xz!3O|NN$MVQDLmN3Nan;(sl9?dgEeQj)}J@ZW<2e8cT@I)rIX_<!90?5Uk~2z{3&0&5KHCxatFTLZR2XUG6%IYkl1_ZXNi<v=yvVs<QGZ>8hB|CThpH4Y$F0+39WVvYo~e8TZvs*Ae6s&01Wxmr9DsbS%XU##Nup1*I$+%uV!LnQDx4HQv^u?&g&H5ckI8&!;F8^cqVC~zHYlrG^?H}Z~nq6mDB3N+w@sy@Y6VhKBj1uC?|N6xKY0fA7A7P!D}i;R1>c<n$Uje|Cl6pJdm>=!dH@Ciylf3mYpXO2ueZ;g_NG&^lrCfHTxRJI9ugoQn&OK5VHNAl>&=Fkfj4UXzSH!AqGs~74=<*x(PC@6TdUEy_4M~vTgh#BiuB-JA;@5K#2l&e$*I?MzFxQgJedI|O-ME7Dyeb2#OfL!rk!oC3~SjXGoOSwPs2ZP|vpzZ@9UWVf&qx@8uAOCul)e>Zs;PfWqC$9JZ_1O-?B~pskBL*;}+Wv-Z(Jwd3I|T>mHVf-eqw~n+u7m&UJ3$QEf+xzuO^+SoOf|MlWYv2LSW`s@(SX+@#Eu~EE`eYJM6*V=X0EIZnzDch{?~OZ2uMeVsowYiIE-%qBTLDEy2RfLlt?n|2VKDdXbMJ0!S$2nmj{IU&*dZhVnd@_3PAt<nU#V#UM|udQ#vl>`cTPDx#sjM#98sAhO?5%Vz&LXi9TdjnWj2#c%yrP#Y*yz2?1CLzEy_O)8Q>O-S?<dDx`qvg65wL{F!XJR+{&Ffv(<dt^}Le!D5r~h&uF<SQD8ZDTJkOxt+(h>H}w1F^)0k<p4l;mV-(8)PjFp6Ha#}Z}FjlPi4|U?%+pGc8M(D^l|d4=``=5NDJ5}ZB8O=;~!uNusjuM8$^f~X?dh02mG~5BmwK~N+#{_pttOxO2&h1=@;Fm!i>D#p!*ZJ(h|S_%2Rva!J=FT9AR*ed(m8I{TZKvgJPNv@^aV<R>cQ57N9r>Hju(!lNin^Buo4>aYuNL|Ds4)(-7B%D05`WMmwWSxiyvc&1PV#kPjCu)II&3%2@*8z<9c2-~j!WE$6pgcJFmtbFxlgSp`zrx{LHR+mUu?4(6@`d8n|5KrcH2w8p0Ize{n6`ZC?3>EO*bUhf58Auu>~iYh>w{U9s<SbLwB9cBB}yBW6T0R$+#2KEZsX+UL0Ox;333n@kVp**|F{kHAY{7)3x-6v6=bOJe%T>OjUtD6%(XyJ-~Zbt%4{<d$FtWHLgyB_f9^{CVGL}sQmlPdn9*Ake1BZ>|@1G<$rfFAV&YsY47fp;S;FuThZO25<Y#<P0<B;XK|tZOsX+J_h-3ms@73SSY$9^nc%S+ztXh~jd)-$bF2S(PsT`0TM|-ssQJ8c1w(iYwoo|7$8i*>p<AbQtYbq%Hma_&wR750k~!J64|8p)=*3iIJ^iRDe7DJ2`l4u$6e=)gb!~nU*Doz5t1%2|)S=n94I+w*y?(Qex{A#pF}&WX2p%$wgT3lQkaA&KY?q%W?)dF<0nI&7;gAng41Jv7A-3iM(^cF|IYA&9ssn;=%s99*zPn4#3K&VUA+l4C)*0=l3~9l|6CJ%WyA1>vz;alxPaV^`tbp<junU{oj^r(nLLa<R4+3+JQ~d43;FZMs}nzJ?1}!47}LijhzY-12rwxm$c?lzQ{*1Gg2}&Cnx%KfZ9FVvP(!fxP9>iiZP)ir`kPEU^mC6Hw?)w0EcwXp&4SMw&xLpz)jnE5Q9JlbByx8#Zy=y)`2ATW$Vjom`UY`a_m`LkR~kbW0T+&f}YN_Y#6Y*|1k3V+)p_-rzm6mR(w!|H-V7;7yGBZ#U5|67pWU~k5_Z3oYZc;`VC=rwCikA9>L90^5PY;C+`d&Gjx3#sc}kWZ88y{IvABI0`evEEKn{BCcq=kAc^fIhzv2h1R>Vu9;;A;fh%sWe6|&}A`Me+i{1a^@Sj}}`hPHRYnC>b$FYiuxf9>ij;FiHBQ+Du(A|1po1pXC28nVsXrG>NGamjmkW0Rtsi`!pVdZ?G5;U*7%!c(K4m3%`*m8^LaYTZ?O2L1kARk6t=x5NPG(um?kB3NK`G5%%xL}(UNk(iYz~C!SwYq-^_q&^trCr;5W&!a157w)yGEL51(@hQT2#&FHm0%*i`OQ1nc?b~U^wViwV;X!7@;NLnt`)eSmKL!6wf0lo{^l7>xvLilzaeMl<Y4?J_<Z4A#AOJQ><jj7clS=a;&#^KCi2VoVP2vXvZM+IJoi}E!meOF*<^hOoje!2j0fX3aX*&C3WsdR?)wPZWZiOuU>@TlW3lzr#1nM2eFTYDVdr^js;JxGdSuODTIDCmu#Yp->hyvrY_vWbvdGj7uMOZ?2Zx*-$OG$yyWV7G3+sx7_Vq`kk~mph+$qUMsNz7(B_kl%-$z75Hg72GRZ7UxW%&i@VFKomDS%XYf<7o6gmV5(<R0Wkgutb0P6T5-V7O=^r9EXfq%5ko>VZ=TC0oK#Q@W~51cCy-<dNad`wtLe+;7TAe>n;6*(Y!MkA)Vv&5O9D(={{v2OHB3K-36@OS&2Be^O7Zf!{C4AIOoe+O-4gE$e{wq)xMOsUL32D`*#wz{G@E#u>>!hQH8Jv#44P8#h^MzZj{}1eL4yBzh@_W)_>*e!CA;_*x9AF9c5^Hnvb5MHmhn5T3@}e(g#&-P|ky2i0k)E$<F-zw3(6cGqMs+X;Z0BL(2eKaul?P(K?yq26L9#BI)$k7CcSv6laEK*BHuBNoF^OI|C<hu+7SW%1qBBf|M4fw_%Q7J6?h(v}iOioO#gk<$CSy?g$EhuhYmyaoF%r@Ek9H57UD{(myW*h(6DX;pVmVEJNjNF$ufWsifJAaS}!<*G7QNL*foKL&N#e9p!aa*Gf81v+70;B1n){h<JjA=aWc?i@ef6p-tTtp6H7Wiqy_KQ4nwo~=mJkA`6%D=k?l9F|KKUu+dkrwwT6P-cX5Bg85Xt=~7-_htc|UZNWPgDEUV%I$|l9!9-^5VD?l#;`6X;$nKxa@AQuglR-p5Hg(I!*MIkOwJk8&5M{Y%q$n<Tnw}p$`z1SAA+)aGBK*l{gWEWNvkvHsj_s#>$W%cQ)i&IX_YGC^)Wcw4-h+Mo#bP;&$&fF<F7i-{%jTj@?@hE+x#HpFeGu4FA@Fepf`D5ZL3h+*}sO8x1by#>E$8a12t}B{*+;*!tVv<p@<qg{v`hr-!ze+^w2K7N3abu6p&($)T)r~ja>YbZs!hzVAP?vCwwjLmk2~>0z5&Wg~au-2j_L^Z4=p~IIB9U^H<#wil{}^=X|C|b)$#j4$Nu;b}sESTc(Cp+OZDbub7Su{3P_`v+QV1KOB|e*}bOJAK4<X$O{;>GW3t-@Y$z3h(T@%ExfaS|4*6>Xmv)eSB|=hsP?8^L%^uE4Ud9CulXH)S2(y(J4^`_Q4MRA^X}mnaf8C+s(OoG7QuAW9`Q}bji%og|60M=(U+}KZFKGRb+|ck<F2RkaBI?|Vzj!o(S-aYE)h1q@I$*L585BeI1SbgS0z4Nz4Qm>V#F0iEb&3#d*dQ5#6;;5My(?$OMqo%sVU@GT5WLoW-L|H8j%77OL?`--~J5*up?uhkA<`^)MpDg;|kF``l;EB%n}tg!uN1(c3Dt1=QjygX{B>K0vnc5EtOhXANp&+1xGvXN_kOMB{%i0;`xe!G&Tb$9pAm%XyJ$e`<2Ru|95czp8l{C>`b=2yUX&G_0Ogp1Ou}rdV;Kw#7irPq5M^?Bi!tp)Y_bM9|5^(ENCM5S;?;EhrY5%Ua}BWm<6{w{dm$kU>hwEz^fSmLIQc{y0z{Mv4$!aA4H%_QvL9t@Og0pZV955@IJKD%*>>z_2x#eh&crW{lnEI+G#sik>^g8CUC+?6ZpLI)q0d5r%@LLM{4+BSXxkbn?hHw7oH?g@q%EODNbmONU9y7aCAarv^C@+Os3BN%-VitVpcdU#XC5mZ395g!SuDm?Kp?BZmS?^CAf=4TPw&#hdbJd>i&f=VhO`;({!t*X=?VtgYs;=NlpSlMa+P5X$!~(f0VlA&(546fcH_JG;tZ2iyB>l`3hYN8ZHRlTrkUY+mH_9I{}Ri)Jh}?4;>G`$F}{n6w_%Yq@1UH-pfp)=?t&a{3;%CI?9C%1^H-l=bKDkm+HVzF0HVe1eTept|;%M&DoD`>Z6^f#<UN;k2Q#gU_mniHM)Qo+YMvq;&6l;v$VxC9*S5NGy_!W8<c`=Qmx?f-QR|AZDw&+&bixA#MUDAr}Lh%qUv>d41v9z<GAz8soQ-jP~Um6vbo|vDh0AELOr&nns{0V!l-iov3zsWB>}O5a7eX=Ez0%;2y48m)Fu?k{9pB$oa+O?&Q-yCdI?`fwMb9yLxj)vpo*tyjoMKLF(DLasoZtyd&A(MXg2wix51F40bhCd)%^j1%R6;r2Sk|n&%evE{k?8$I$Zda=6){Yo@vjMlGQHc?H4DGvQRtKm1SBV3V!QdKf&{AExLw0zg8TXNA-(oas)2Dx?)!2U&$WDc1;#BXjW9pBWxg!)ECplK8EX$ce4Dm08gn>;}0_(NXF~<P7%(Q6FbI|+LFwjFy49l@*P2}XAQ6q5{mqdB1+bJx>0}VlH^Ag$qmqP@Hbn-o1Jn=)M@i<^_rS=OShapcK-|i&ctpzV!EDJHS{gbLqyx0o(_?StwV7G?)@mJP^VK$;NApWhxx?ss11@>y~IxZX7CeH@9BUxO=*IHR<TP=J~PFnlnanX)QYJ{&hmn1ufb$%<GH1&v3L@D$|#R~VTHck2jSvYbG20DW@K)I4P(*m1Dv2<tkO{CB!P}2_Vw!~!u_}G<J&zovS$D&bdet3gWAJ}#cDFt=3R^XnF&g65Kd-U!(xee`Ly$~a&y-wk5N(!782MxK{b(uNmWEC65Eu_OvXqe1D9+QCuSMr%7hA!pHg*OHfq0kv`I9Xgoc6+oLMJo>arsU*p^i7&eS0RQ?u25I&m}UZ-%Yb^xg^1Out#&^g3j2jkUgjnW5vt6MPo{r&K2>03-k<00T-MCPT(D5kb55!;Tq-AJzn!7$WB4G>l{<W{lvO31XmlW8}z45aI$i!4Zi-N{i`4CW2>;H=7kkgB@Y%<66c`C@G4a(3mKqG7?sMAkT<O2rViOJU$f<>!5!w+0z-G5e@%ckk_!bAboTSngoha&<r<4IKpsRD)@pXgxX;Ov0yMkM_6iYDzb22!<dB*onR@=fe-w`!GI@hO(|g+eaf;owxs-Wc4Ql2PiGoDku5nkkJM$kF-6v9%8Un{iR$w9hl6mR>WD<&jm3uK5UTcMBFaPV7zOrihX$~tp*NF%vz+zXIwM1H)NT)p^`nWLpdkYDp?ZPt6rspbo}<lZHUa$Xe$=+TL1oPhC^WoV_yo-U+2l7K##sg-;NjE81n0GMZus@C&_-47Y~{l;5s4Hfbi^nKjv@>=Mik~ux4whgrc#I9PFNT*_jz<l=Dcqo4lA}#mm&=G2@6VZTL})dsEYZijhW95z>ekKM<wjoshb@p!C7nh<xs#_jqe2?py3c@P?~I{u%l7i+s48lph&M=aqyF(D~U4@NGgE=1L?T!RK~~>9xF=mwNskZf?@*GdK*a1Deh)#j!Z<$I1{U_L-!(>?~Q6vYQ1rF=vbXN{M#HZF)fs~HlOt-ydJf-s^|s67|C35@u3tRf-*U5R=A!LV2;YrNdP;XEG3s2Q8HZG6D~8On=|qlq9*V3p2Wo{7&8(RdZ0<!B8}06ym{7Kob$#1b701t?e`<ByqjiThT0vTMNpdFHG{`T^lkC4q3LJg0}}@Tij*A8_OMfJUl@PxE`P%|>12=Pa%8s2c)opoaTNH_m_wKsUnq=oHebpjhCJFFG18hi8DWnaw@gS+>cTF1fNSlWh7lO&wCss7YYzkqc=6d3kGL2$8A!PDIP?B=)7gco9Ol<arEWys9|x}A9}7o=b4a^ryE#1}e(3(OP>SA$#1OG`1F8p<8vyoDEgE1~Iw1Pux*y+{VkLBtq)bU}X(OLW9W6r`AOIi$B>*q;tL>fDEAy?0#b4HL)tY$aOsBFQ>y{AN4$T}lp8{FCbWD}^Usi2ZdeKK`*TlMn^_6q3%AbvGy0!Y%{0kS&IcY?M%Z1`N5)WSAbQc*KJss8TtTv+E(R}vvQ{ACVwMrC}dg^%u17yHF0pu$*oF;T4ytD-aK>%zh6G;T3INT|ilS?pSNFNo;2~TCrc~XH8pb@&XhB*NhA<7_Q6cL#rvTh4r(AM@X#c<Ib$g=Jln{Ih`A;4@Keq*Y)*=J<tZ8rgU`E7`KGL8n^+ZwFo-M8A4nXL}iNY3>&5*-;>i81$CDJaY@-C`dZvKq~x7INi2w9ZnIQC`QZKSw0;0f1L)xF`y+M}9l1u>#!X2n3mmQO4CF(sFO0@BcDO)MLT`l1d|coO47&)jbJS3r@2LPZiX35(>SsWrH2InHOXwm$!2XNe_Bj-&ItL`>hE_U6|E`6)+doa%~l3x@8scSc&J_p3M?~o>^!humhmWRsfKxN6+r*cE&68l(mI5u!S$b)Ds}qd8R{PHWC1^!G}w_4N6CrgdWecqM$17;qUl*`wp7nY%7bw69hpqyEFs3q;j;q)NLmh%n$&Tm#+mI0!I7cfj-h1caAw(Y8Hj}umv+TglsYv>a#=nWyd~kcOgt}5Z-aj<PI$$t^IS2^DiRgZF<xnqU!gE&M>&zKQ`>?ACPVA$C$wo%gJnr<LOTkbT_{M=wS-$uXFob(OZ7CLV;HMS+)q97!5e2Ur)w*e2d`|K)wN+SUAFgGkhft@)Pl;KPMJ$;Q?QM2!7yDdEu|=F=jKKHX~QrY@!pCpruRJXJ`$#5v`ibR*!Ss4vg!zfu9fbc)>Hw9Fj;LWsWP#A?9x{Www|}vQS5}?+Vudu<_ti)~P1tWQEuuH5F!N2uR5&5^@YL+fbYv0+H&-)7H1EcN=g(4N&}d3T&rn$ZqxgxUOXTqd7!CI7k$=CrAJ-8xj)#pNQ|Jd4(3?P6k3jEbq~A_a|W)>k)Xs(ve^AMNeUW4~!fo2(}0bWAX^hbu4qYimyd5dve-(jG8b<4swB8*7zl;e8|v(8w>O=>795YJoSBdQIdU+z(5OQH@ie2<S_#3yci)Yz>sVkb5)RYt1<VL0<UdE=PqYC2eO|^y(VpUS5`!LN!p59s6h|}fiTTO@d4riI07I4AB?W8FH_Kc_j#6*?zwi+p-01jo4O(lB#1B&0Yim>feDbGkz`Ic!EXVWf{?LI<$tgM<iVR5*Hl-C>PlOoocn96?)rVh?gt;K7nvUgA#@4<$pZ5ITP_(EReoub5z5x#H5MOy$?wvkv+F|$V{;JmSf!WEycYxVe@Etz?$X~$jvPBAJHF_VyQzi^-$I6O`Pr8hI(L1yq5btZB?wrSWkuJ%eAGt*<KHpH;4Fj~iP0p8aEYUkhD>0dn{<5AVHX}qle3RjX_}&7ll-KNA0KRnEaht~Pl>+?v+=m|nT*7*TO>&-`z7664%qIgh999n<ifJK<a31a-Ptu;=nhoe&bh0F@Za?SjO}2%*(5BqNjyv>9Qy3t&K_hKU(1JlbugEAkOq(t)7ZxoCnSA&&N<s5Hv3SF#(SIHulYP6UWQ&)H9J^JNid?>ENfZ?Aa-|xc=q<rHOhW1n`6i4+Wk}Pxci+ubO#^+AkaNm$tY&0?k$q-|E|4kOXy{<3r1ou%|w}=6hqR?ON~5SO>XKG{3iWt)V*1-KBw``nR}sA+RvM7J#p6Zx?4-XG3~m?m`EM(tHfa)j-zQfQb!clOo1=qXf#9;Q%_cUpHrG<6G_R=skiX$Lx=r~U@tBXTwDac?z+8i5CR&(_gv(roVSJE_d342jxJHf<kBA5qZEA}8+SRX3Z4)C0d0IH$TzfA@U~94R?UfEP6cgUMyn<gbpDIqQYzK&qH4Uo<^RL?mXa&~QM}K6CFJO!bN%kY2;IHxmhw5}kCN>aJ1RDG>C}tvK?gaqzkCwHhumy3g?i6@;X7y7kMHs2v%3d7-~C)u2_P6O=w5~npSzQe@_tB^ZQb?b_MCe^88u#!Vjy_YpCLO(?tR~mYUdceBV3@|xt(OEV!w8c8&b{AQOq(%*bhnyQt#z|OJMJice{HqHVVS%D7c}F{^*>eoKL6#fkbc2k{<<S0ST0q@RzY$sM09By?>0Y4_^BD=yg>zrXl%ApN8?#Ze2ADh}WWoF)=9M`?qwjapCi4-n$(VqT}dDshK0>96#TMaUr$r4kLVbs*L+neKH=OjHVo2%Ya^C8<O=fQGLr<_*+VCSTMDS-reJdNxcI^+tD35Z);((9qEE;cb1)miLDx2OOdLoq|xop?ysRg>7AwE>rDJ%JXubDDnak}3>70ue%}5b|GR^)nX#PIEnK>X&Y|-I1q?_7o6B`h&SQ7f$L^;b6}Z&fe}BvzU7VMSq&RMDgzj2D2Y&Aox)EcbN@da+fyt2J!UYKttvtN5ERFU2J4eLBB;wPwFCuoinj|F1fHAqiyAn1*XhR&lI}Bv$u#Y9OES9`-iXzE%fhwBWY%1?(MzsQ>Q2fI{l}|-tpk*I-!FFOhbY$vWES9y_v^E<@g;I%3=)5Wt3X26~Va$EvYn@#dUCL5*s%Yv5h^B`0Nt!B;#p79wC*s-5RvwggnNwO~#BO4~Z0sep+KH%#d3G~59_~yN1X4@(bxm}KU7Cvx*W9Tm1`HS{!r+0!HbV&m1`INfi?6Nhr0n+O9ch`4wVLSyf%e*1lhs+ZA{LW$Hjxd}ungyA?X}q~gnIU~VGncmM3Fo+R5nYA=*78q66)z)<AiuO#2lv3S|*NAwew-J+<qRQro;dV`KEyd10qn@N|@!RY8FX_F@XV_1Y#fPkqQQ~c-?q*XwNn18skSm5^%@^xWKb#G{Y_+SW;nJ(*vTpa5R_MIFSI==<!?#<U;Ups%IqW{naP6#$0?ZP0@spN$*7ry?sU{>2zqb=FH%WHnGl{vom9Zdcz=9V_uW%Ne2ocqF?|)gKNM(;4m>fR6MsTmnVT8K%r;`4DG|8&*SsCG$Kre+tp=i)v8J4xLhnOR#o*~7>`<;X_-b@rC3&@niC-lx>*a|Yyr+|QAB}B1O*2owps+U^H^hofdL<JfU1}u5VBGTDoiJ$PzU*je^f>ulSTjw5tC?c9^86%&~^(^$Yv~uD&|h6c8-te|Kq1hqNeygt2XRKl*uMv>wXJ8;-r<{+ziRxM5@iB{Tsy`d#a^LpGOhBe%UR@*DGCwdumom2$_Wan_U!eVn_We)eIv{UF=_S2Q$T-x@8W!Y^x1ZM9SVQaa`<T!>-MR<}K`Hy)Ao^R>EcOQn_1so0dnD)o(${Ea9|{5NMgBbOAAGcwCyEYbDYJ+0W@>ers`;o0cK=dh_ylW|hgz4jMGDn;%QlO4KNsXd}TSBot$N=VaZ>>!#*wIgV$b*byiJWisC!PQ*YN6pWpRf2!pOF>{nmrg|<z4l^TzVrFba?=LoVW{08qaZv2iU<N=+g()OF*k%TXVoqi2K9xq8YK?S|bS|CkXh)ToeL*1BVV}5tIZM$C1MM|^CMdHX|Ambsag<Y8s!5?z28WV~;lZq8COny<W`%<ehQ;y#WjHifIkK}zd~8yOn>z2lxyVC!gG{RkJLV)2i*=f2f`~GjhG{f>bH^f+zKbMgNf4OHnkY+eDBZtTFKad|TRC`!__C~7Rh6ae?;%x`IrY^Xl=q#X&@~%QcFr_{Y<5_uiY`ra*-K~VG)<3)U93Wzx8m9<0__AwVq!L$R@d3~s;)w0v_h$@^vNX}1nSPjpH}%)BplPS6k?N+XwU@B$)BAZCg_9-yE;jqz$h*@QA{+mCJ_?}8knZ2^j3<}695BI030BY%_A~-Jf6iE66ete<ROSvPK<>lIVl{7fCfSt2au6qfB^s)2nG!RU|9xluZV;8__mZ548pRdM;$_hF16#piM*bG?Z9)pFBfveuEkOy=_A5My(4)hC7y=_$G9kq$JaELUGEmIRb0G<y3m?mtq?SsLse+3qoEIM{-2nj3j;nKm$pOQBW(5nO>kbmOUVA{xznO}^oktZ8dnZ*kJHhtFDKSKrFIwiCB`lT@nkT}p5}npaX1B>q!@*M8FRuis;d{)SS6{s5qYSE&OixrXW&`8tn1^#eC3I7EBZ&}upc#>s64LbYN04y`m$h25{=X~b`Q(GEiOs-rIY3vKdn@W7zymT3~A;Rq<doypiJomwh`Zo6(C}nYH=L74yJG9iN;p9%{w|pB8QTEwdIyrH1C4JyaRp#_QSJ?+HL(a(AgKmU-f4uvs-=XQzr3jh=}nJ?dTusLR+(kylHI;v+cH02Qm}_N%ukJNYwmc)o~cMkW;DjO7e?hNGATN>)$lc4aYc#1(x||JxI%{EcuO&$tGGLUM`ul=u!8ajGh*3X;Rv4_p6T*Q~Ja~1wKj}y%vozP$@OrME$<pZ)Do0w5oIP=}M&b8sf3>Sskqh3$dylL?Ru3DptKNwap@-9a55jhgi=71w76Spofw1L{~ewcN-Dulz8eaWAMBtV#tGs>=94rxs&VjzAmd!a111g&ind!Kqe;KRgGJWLNVn2j02KW>cUJl@O=rSBr}Up%q9b<Yoe3FTv-C4WADXUF-xl@i*(254QZgB!jaqT3a3Au7OA#JZqr&8?UYvx3JnaP?Awo`E7}=FUi(A21f^A|@~P|&Qh<in5i(Cr?%+Z9=<h)uBJvC`mF2CZ>&=9{4GNJw;thgU^sZoZopCeiOaIJaHaa4WIs5L9i2ew-7iGbT;m`0<;8IKG_nm>traWWaU0uk*eN^232mSxjdXf1c{AUTT1M$zsaZ&_yKdOrqp~A>mvT@?o7D8fEzp8`FGU(rlL$z~oI3Si8wS`$ry{a7LL#VR3r=z_F(#9zpfx6=g06mdWUuqW)X|s%>SK?SLc&$r(txjekl@19i{7h!Xq`aC^@bkupl4YQwt<~BrkL5JVt+HrmC4FH}do*(4b1fEAi>{-fM?jtCP7SBK3<4IuQR<_adCHP#LqfGZ66LqpVZY5#G4`sDB%`uzMrG&zO5c$miDPgtl3aMp3EHvc?Xu;DsPQhVWx|c_%RMQOAh*$$phy}zLb2m(ErdUEPfaF}5p<Pk(Q25qjf#Z7vof{|?4i$1=Ut>|r{b{Pkn%j|+S<B{?3R}``Ijeq5rlF>gq@g{%=UJPR^%z73VD5b!<24%9fYQMxU(ppYhoS8)UokmYDXzS6~SBO9(}Q6463nt-cQ83RIeWxv*%7ZYWtKkRewE;iOZlmZ05($I2X$C&xiCbfmGbCCzvKXSrK^7b{W5>F;_Y)v6ha|cML}!4)B;ZoE9NzQ#i`smtWKj9C4t7CF~d@Z__6vsK?a5E`D(T5fq+@2%hxX>5fLap$5fYo1@fQTQTXea3FR0i-IAoSMDXn;}FiI#)r!XE{DQAV$gF`&xba^DnXG*i-Fp7GyR{9oiY~*@=j_n4QY@IZgO$gBiZW=izDhL<m+Iofq=8Zz<!JxYZjjK+)kxyv%LH2&l#>3pjk%p#?U#jKvL;|t#6LSYqq#1Ng*zg8UC*ybV{r-7MOHU5fOmtdOk>@;1Pld4LPhk_uv_MiV^%b@$ZCGs{E;qwMn$OKep7%yDXNcWRZ*G53_l{*S};DRz-NBGnQr1kiKxZ$PO9}zWZ|Wv^uL(Us=u69KV!&1_jE$b@N$b_O6Bl){$7VS24CZ+0Yyl*5hRU#U=8VFcQTv*fPzABNZHBlr|2ANevjGbKX)mn&b0yCo!U()e$x>GvszK+NT9A4cF1KwGWxnpm6IuOo#Qfs=%V`sF~SB$a+wXrxoZT@_qeQhR;O5=Qdg2Q1uPMG%hj+u4#Ci*8oG5F^0;CsQ~R}LH!GSVo;G+4A<sn;bgh>^m+aL5eKc#M*BJf<PtoxjJuO%gDI94f707{<mb|8<QQl?Q{Lm}DD`d>OMGFd8%S=0tk>;v8~!9@rD2s*a3rvnEUQyao~NrJ#vor#4Gf(KMNFPT(<DaCONKtxn*tQyjQaBTsY*%=Z<Gq&9LSPyKrFX%UTdnh8gWc)`R(vv1t9?4{#IXWS~S(rN7g<n>E04{@|vyf&#R-M#$eNPpb1Ne&nN!TAS;~6<_ZX^89JIGNxETV%F4EdkWdDH=~zHY94+h{Ox%`m$ELkP>Ubna0-~;Zvc$FDbQ_$4XYV~PY*!9j$X*L}gLNhWU*w~~Em)OsB|w0tbYhzwJDy<*RvS9@P)U${1nB20`UpMSbg(73Np*uoM+D%2qJXi}AG=sgTu|c(I_RGmbgzUW8{iev<yJIuWi4KXRL(2rUM>|XP(B&+GvixysTr5kO^JurLU))>%pO<q;vU3mcPqz)&ytl5+39p5MKRx&EcDkJ`pwYJXCrbzk#s0z`aMWTq!34DVz|7;<Hmxnabx#JKTa=rk@<sny{2i~!$Y|GL+k}(Ce<eQmT>fvYiZt#T(l)FxRX3VH5?)5F6MG6UmA&QL85B>!m<MxQ1$QP`K*;{9>gUv)9PxsF>KZ7e4so}<@G|<GNPmQjMU{mF3NIiZOhrGUp#61@qQ+^<9m1KFZ>7)3Ci4dbd0ZVf?r644UI7I%x!XlqN5M)^pW1H3SVSf!O?`wkAoWe1qqG%{QLFwlTFqwl;VZ<e!ZW%b_apGoaWAP|J?(^nxo*}*J3UvkX(A6jYOa)ybJvvEi!sVKRZT=wGh}XVG8wmSvYDrb4w*U;L#fsmuLJuIs(y;zkwqS(`v(_kHZ9*mC9itUV*O&KKzVLo6<bi3RBIl!%bG7l5qX4ck8tbw`5IiBKWi^%{BlANQ;`%xLskl80`Yla->%VGP+*m6nRAbhSFZs*th=;wDWe3lz~goL!hH*Nr5>8(5qAV8UT05Sp`>&%3`1619>TPLPesQk!SRp?!!|$s%Y4FAs|)Wo?XyAE`rZv6f4`alHQKK-zl3Xjv|kQ9*q95WRO6W0k)3`p0L=f?P5CdEEuUVqevqU!fPe_AJv-Wc>zi`!FHbq^Z@y|iUt+46r_q^Hr_lM({2^{6^v?$g0*zT=vr)pR+G*O<C2S-kjl>6<AmQ&q69D$0Y?aKHf`Byk<eSzdE?VFCT}^B0;T7|6!-oxe(FWV$ZKz>#-t2!Cs^{<9L=?h29;A*jpN_*up2duGI~ss_qJO?;Cg{g{D({DVFtPa0y_1bf~f&{lP*uqbKyEijQ$tTx<lPEgAn6|U>TS2p<dBjFDB^>%*EE*Aao%vD>JH_E8dp7OLxD5QpCfa8B`oXI78!g^It8nbsYDG`28EIr36teJ}ad>4hnSv$g}S4g1s?m@f9V|t9m}N>Y09YoXg)^hFszoYJFbYz$rQe1MnkE)!o}1UIh_e(qTIXnWnD$hGLFTTWv55&}~u0Bl5n153o$_R9s30R1&ir;lU^Q6cNZ%;6=q*djKarLjtq0`4Tu0|Ht*yp&oJw_lxLQWu7p;5eoQxj+{B6maQT_J7Yp*<<k*7?>=hccki@R07aw1XmD^s1XlzPeakNhbOI{5LQehGpaW2RM3-K@Z9*?KO7Mq!H1GVO!ffCy)4c}syu#NUoCS9V4We#On^EiyQtW7m1irU=e)A^=^IJVV0L5fitN1cyND@DUN+@pSiHz7U=`QUnn-^o>$FL{dmMlTlaaFV#nGv;jBHA~J;Mrh0W<He8#C>MOVHKiNmPk{s;yb=8*D0T3Kqi%OwgYVLyudWNkg(Z#Bj))-i?Rx@xdbaat0#1Sc{*kT4kcvtdqYrog#F-5Y=6OvLzwAk3pGutW^}>OmXQ7*$-j)GFI#Cd3zYOMW7rqp?1Qt^mKqQy#J&4r2Ms)Io31#@d*%(qpn-Ni){NMh>17>i{JLtCzIAm^hHBcmK;7hg-*69Yy3s03X-n>jt>{vxc%#CT$^nNdMjEiOP&Z8)V3)L1M+?-&`z_BRezuE9vT>VkDMq`&;=F_fuY(7G0tqeQTt)ew`kHYe6Xo!C%XNh|?RBwlQ76|ln?YdC>4pFjA~ti$DX}d}A0Z`8M-)7j<Fc?qV4G!+7PD|oSOfHbK-uq?pH-U=Lr}gWf_MsO0y;6N!9zSZ?h9|&mjb8<R<v#&4r*}7asB}uYSFFr)7>A(@{E8$6_H-9oSDg28p{xN9};*MWe79({0AA|?zCa^YOZj)yGTd%Am{xwx1sp`r^eGmYjoIs536kxa~Qfhb(TScEwU#ZUh}J>X6c}l`7bZ5+>}f@E``SYduS!yb2Ro81I7jZhuAkPc&Y3z>B`@5E%W?3_3hBut?d~R5M@N{9DO!8J>&*i@pXcJ%I>qL$TLq&rzmv~TW|I=w5NXB0^C<V_k-UV(L(o4v#9`ndQctx=R?(YZ9cY#eSR=~iH|sguOoStD7MYLvLs6f@*JvxTTS+YZjYsMP&GTf#zK+Bt7f`Wi}FjPe@*diAnAe8N%@fG>X9W=w39^xRbU@Jz#xKr5Sr#A2NoNm7QBRdghDI2qXT&ZDYB${&^Z`jb&R;p^3ga=jLI{dMWz5%PJD4WXRcAa>z580PqujnXA722$a@znkUtY0tbyLmTlgVSKDE~2f7Z$*6jC!;n1LcWl+C}!A-j9VYV;cK#XR*BcWU_fT-$e}kotD@`)N-n>^)9o`AvxFU0gg@0khuh5xOv0Wad8NVWRL2_IUy8^>me!!xYS}?cf}#)pV34dp|P`5Ca8qfCOVZM44_jg)U@f?Fr#v90b)E!aj<b6dHM=soEFzITffBG9?&)wKYKiK;EdxJ!;Ji9}mHtpolC34l2^E-f*)V*@&h~o88}kAw=f_p753^+TdA@vF}z6&Kct&Z8wXhAE3&fvH#t5r>^Ks+BL;RV^#N!d+}tI!v>Zy`3k@F*oll9*8ixv=D%$$y8kMCuk<z0_09h{;Yq}aGsc|XE8Bjrem$a4$BVCY2dq_a?M<cuj%p_oi&B;bU(#}-jE}Go8ibzFRA@yQ8$`Y*LIpqe?{gm=2uNv;m|oS<urn+kE^MCmauROFM3>So2LO7mSve^L-*^vyCRxuv(0!oleEruWVto>O!mU|Swxul)@q5RUjDX+gkOBh<=-L-&GC|J`P5={5dzb0W1l&hS{Xpx`qOw<|JFTTqN*ZWRaoDP}!WouGC4~uW2f|M}hc-;Cc-*vMFIEGB7YfD0S&*CA<ng)od+GtkV!(b+hWrB{Gn7jX6p%|Z8qa$l!L#c8v!6rBbaf0Y^dwB@Pkapo_qd6K*W<sXDA@3zM+5G-d{x2yxLdopM%KY`&@tRN-K~n^3w{T19i5?UV2dW1beh9=Z8Hd^Q@0Dpp-RKe9(q8$Q*QQ+3WqQ$wX;WTaHmcm2O)K093-}+z_S{e^JSn)^;nUp!QmFg@YnB-K;*GyaB*LX9WReEWltUQ>Vf=XU37{zqGXHW8x6uk?yw)E7?WLD>zxmSZbW`)!lY{={W?S$<mH)nYHqQ4B9d*HXvt8nDoP2H_fm1wg%4F)s!InAXmJSL{6N%NQMo{-4H1yv6)WIu6p1#Oxr>7;ln!5^luVn^y(*w5DW%J^ortt!&KMs3f8l?4)T%u`u{eO9IJiYI-n4}Zi+ai>bk_!HHShNis&|Ar_(lQ+9|5PguwLhcX<y)`a{wG%u{r-E7zdx$U5pEcy%i6cQ`;;1bx>eIu$3&JmM{v3azK}xNwo@c73{RPmH!IPCtw--@OYpe!YjR@fcq#@gius-<U1%N=&){5T^)wHY_3536ok9Txxm^1%4){w@ZE43Grh{2+TwH+k6yfh9qc^oUPQ00G^q}QkQaVCXY*?4piLzXF>_nJCDUpF9Xbj_&VEFO(Z3hmVogGh&e}Onr7UU5vM*vWjJFs+z@*>Kl2ww5TpO=`2a#_f+Wn*)m6@4UyW75Gv4}0x?Bsk0>10yU;t!aa5PSPld5(!#OR;r>F#g%xcl}vt?V%6G%%$8mTvhffZSHOYp40nttjcxpETvKgv&Saw%?~t*T(GSYUVdt73UcKYi$&50D&%sSN=d!XYo5vT?YGV7n{3A_;%BE7VWwpjlB)FX&|0mU$22r1^-~Z}$8xH_cGK4a`@uhcQz4T*u>5Wye;FbeN07Xtpg|(;cNe<75&;0tydZ<D*E?Qkm_z}(#jnBl&+j-rJ~O=a>p4_!+x)Anh1_Ho5yGob1yB)AeM-}p0wuG!N~JsH{zyw|8Tqp!vD!W=Zr0Rt1Eb?N_@BfMp<GwEZ)R?a@{<$5*7K{r60Q8w$|v$Qaf+ysJ|M);1jU}FhFU0~D8lSe*wPSZrEb^OGmGb~$Uc`zMCQ1Zp$WuK%OP{#4BUtL$%pZquWM~zYT^Uf%QG&@!w|pHIF#|swb}KW7^P3GkCCH+?r3mxexakk1s>jFL0&sxizUW~M2s>QNSh=XHZcErNu3u_ZCgij6WAq8`M6<lyu{e2j#Wmmt7qpC(~IqGp8$ov=r~jo@fr-aS0=8siph(a5e)Z!W6;1`Cs9f<gc6T_`eF6pZxvu)eCUXds1(dM+A{9~Y)L`nuKrvSAOqQQ%xa|hxJugvI^~ufmZTUalTyWcmVRsTLw?u}KF6WBhkx2fq)t=6?V*+EXRtO8;+;J#X^#nzR!p8VSUM`SSU-remX|u2WbFfh06%?pGL7yex}M_o|EqMkE_z%Jh?u7Ri>1LVV>eLYgXL>)={@rJLD<4!g1!0xhMU`C$CbM5u~+4H1gF^R`Iqefn;Y)r_rQ<iABlEPyO4D_YR_FcJTEt?y%p5?JD13g#{eu?WeP*)Kx3jE<rX8;JPpkzN5d#(SQ00_Z(t~``Y9KxkZr{K0?N!I@hEa0m(2XZX`)K1xc+E;Ab-h!PaJ^(83^U8WjPJFYO0vNO5VEn8>V1~WZ}|Y6r|<XqylHdrgn9|rsy8<)DJ*^P4qE`b=r!oB^Uh_ldb}^3Lf*>Vy#cvs7u8pLl#!03~3_F9Jo4WX_*v_`bx0;=^v+B41z{w;iG8E35Ai<M7~#6Ns3D})2gNx)W3U4Y`{Vo1pMPAIFv9@#9nIW09wBGjsNFs+nM9k>m5t94#5;{qL9W6F@*2r8(r=T;n=7SHOJ;bg;E?t1&vZGrT^`e!Ha@h6Fu(a))b%NeKFEYOo^lEks8V)@n!vxn}Yu#o63)K?k-tU=hx^)zs+PI9NdoVx7%7FK9Gamgj(25UTRDKPlR;g)+1yZH$mOn8+hj!^MR^2w`mv#F>!@$J_~-m)f^LwS$e)jw2!#)fsrEpg|~=(lNLR=1c4+#A1MV61J0!cFLoUc9gSj<^w2-t^T`Bm5H_R&ZXke~oG$(x-`M5H-j#_woT+8~jSGYCWJ#Mh+&uV}AAX5BOsX|f$dRCj&af8VCoiEc0Vw^_lmtjh&fbLrFJ!=9F#rf=5=v98q9M)yL<UYumj-AE=v|}mO9t)Jc|dFvJl-oLxCKyjYTk9wS}}b(fP`@wI=b#Z*bTVL>O}(5=rr5k#F#R-O6zwQZ(~%FbQxxCf$I(X|KGz22s$%%76|bYn}+&jVlLE6MiRE>{-WCd;O)x_T5RhUyTJN*t&1>tjksM;>xe2aFh0GM^@@VpJehAyi6owgyx%)CxKJH#^-~PtSVY?_59zvzh+5kH9#Tjnm`ooKY6iQq8YVPV+`T-$2?43Q2H%|53;_#sg180;Pwz7x`8I7F)o!4}Vb8D$Ijjv4m9FjSnw*+VFLatOm&jo2K!cPFg?pNo*04aab%?87B7hO{VkXEfOn+qCAqVq!JhMlP4Yj*D!jJWW^1^e(Kxm;D<@fyTYyerc%8>HDq%F`9hnfx=6Hmlhhyw){p@hN+a)SsGWqFK&FD`k*Ad#otS4M<?V@Drhf^1Ry`~-<T=g$W#7bbO-v%k?}{liKiCILuZIQ4k}x)^jymgKWM0Rxs<`Ij-bYU;vx_2@f*JebHD7YwRf2XBn-(buj`&R&-ufYw`XqQS}N79<m41sKm8>>@pT=8LwE-c?H9#;Rz!vf*<~BXX6|4)_gkg!nBBU8ZAD63TYNOZLjeiL`ZNQFGu5gEsWa4=Htka_LYQHr(@D>!Mh>QATx_QG!ShPT*E30*yUcnV?W*317IloBB?Wqh#dgUfvZkurxTi16^j*zcTMX+a`fMdS}^&fIJd#psl0da{tk$K9%Wu5NQhHs0I;m6n`)LY=LB}(Mc%*?BmsxLQ86H$*d;Ar?a%LuoH_~^IR$aoTWXRW`*$)?<^~yOx6(ulCm0*z^TYuH~4jpm79wyHZ}&Xw9vhT7Jt62*nd*ZdblN#S_KAAbHE@YoGv6)=SOF>`sx)TCyxUm1(LLplQ(mmI{fq!51M^ZK%3HEf77*!Yy8x<c+O{PPW*ZDOM(gW?dzSe2=McE@dO0<gPS*!vloH6ja<bF&sMPS5&^<`Wu=zM&-9f)jPvPw1G7FLgmWs4h8KUS3!^$9A)i=JJ$N^kh4yv#>wC@d1R0GjP$=h15OmC5L2>_7s&)8xMi&jREY)^k7RDIU7@G)`^ZzVZAhM4KFm3#>7~y&@p<?NjcM7!^qKs(X$$Di#4z_i9uUHJDQp4><TcI{c;CIMi0lkPL@Tyi6x&GTYI2r6vG*OEwA(0|yq?`Y6%5)Fo^W!rN3X-pCQjiMoFBm*pjkkZv8`Xxv>>O}S0@3|=OEu*)O8KSqlpB~5c&p){2##X&S#RtlDwZ$)++y@Y)|KdYy@(G+3Lr<wOhhLp`k13kKk*{wkVjQVBdQugg)sT4lmVz^_=L3+(G1HF-Xqq=+9{v5N2Ov@709VLWfY+;s>gou6#^=3J4p3OSqD7P+(g>OeahAYx<cE)@4&d;h2s;;#k6$wAw39e$b-Y;5P4*vl%mdxfOm4N?KQM^wXj<SGa?rrayn^&-2CBm01i<@<cDeO$>33*MSUx>3|o;(%eE@p?;*hD+Dqh1J}I;6*5HhKOvwjc_(MA%_xL1wiKzqfolvSvxjz%<(qRBVNI2yp;fDTwvk5G7xPo0Pr8-K7-63StOC!R643#Ca0T~ILaar6Dz?IV+m8&3_!$#ofu?8t?O^r?qJ@r-TiWyV;){4+icuabNG1%F{v828EsN<OsS0#iDFbXch=opnAEu;q9J}P*CJ9||zJ7WOwdTd6oYnbhr*&S2yRvH#KXvmhCS8M$25RBl(=yU4i`DnnJ@iw4Wyr+K%!%D$UV2m3N3mad!%{i-P&BL7Slb<5)e4Hz2m2nc;<~!s-P_DXcJx5WRSX<R7V%*xpYQR#XIjvTRYlNwa!gw-=5jGg}`ubdFvw~f02yH@~0Ye;gSuFT)lWNiy7s)iO`MW5}h!{6d-ZWh|4?<wgIJqmAS%aIk*yoz^>a);+^KEIw@;lJsM_GW!bP&={RXP%<gPl=3>b~hfxTU4eO$R&VH7QKz5)p#=yKR|Oai$2}+E)uiDnBT4Z>E@pqKE<}TDJWW>9A!lj$}Zqm+A&Fo@V&4i}UXAbWH7;gN<i60m_xi+e8G^q&5iloA)_t!%76r0-@0AI0rx~9r)1Vzu!ysoN|>|PBqjBBe;Wg8AUWzw;(?Iog(vCLSvM{5VgEGA+A*rpy!Uuthoriw2>M?5~RyT%%>RV;q%*E_w>wewX_?Bf-k2BEBH_A9y6+fawJfwKX)Ux(0T-Gyd;4JF3*HgF8(!!tIB^Q=$*(c0}jNaeBPQb6U;<Dd)v>QoQ(<Q?eQXW^JtluHz66JY>T`BxBo)Guj0J%xUC0yMPqp+Fv%RKwm^SjRESa}g5Y*#2zw%l$$Vobd`~3<O!C5@Zm7DXuIjGJ@q-^#+FdI=6t^eb%-mQQk>^K{qPI}>g7}n>)7Dg%*%e4JUUp`!=z5Z$w@IGQwTo=6e{a*6PlhkHWzjftE#$MBv9iTIfYl0jH5m-u`59}rS|d$S?>3{jmG0oxepnH@iaREh6%hoTMhct=pffH<I?Nr~3`04Gj?+QMp)j#;p0(Walpsw_=FVl#^dOuS0;HT-Wxp|X$Q4~{o|)ostixvJvA}@$daTIRmM|y^1QN1XcVeGRn1ZNOIUAM(6~_V>%Y0|;F9i(1wb^<OvPBj!tcdn64#vIVJ}x9Dd^E{@;f7D8zT3tO=`dYN+#|W5FWg2jw?%r2UOGCeo8{$)_YQHZ{fxSF{fxE8EYmTG)GI%`lOFl9C&#7pypW!~|GL>jt&UR0;EAR$dq_!erH~-=D*9*78Km%h$x6_BmsB9@l~=X6MM315S4$BF%T!^9Xy0f^AwmQv{srm?<4G!c2+G#$Lfrl31qIVyS;Mq~mzTtL%#4^|#Bn~H$WTgNkxS;rFC?+S?Xqv}Tv|ZyUi_^73DFuucLlr^BGyn}z5lYMU6MvLv(}o=6eHV=OHz8Vz!wjhs3C_gR)TkdEk#+(4$Qd_32g*jdrNL6RfSyo#2HbnJf-KLMS@Kj19g`+Gm)Q0o<Z`NIhO?E$j|aEB=2j`0E<U=w4y5Fb1_%b!PNFmrdLtHp>{`XasXh)xtZ>+30UpVw^skFs#oO-4ua6QdK4CyvPUTBD_+b7Bwr-Ty8d!DFXk%~hh2bYygEtO(@yu~k-7&DPCBYsm>2F1O{3$M7_m7^YaVOy&Bx**kermP>1Bb?Gz*3>n!xT6LWTUsz6hk$gf#%@=dv_m-1Iy-!k=RM`(6`PRjBQ<8vNGr1+WnY4(5nFBm$Fg(8siIrUIH&EXIro62hMEc`k&CCXXOF+%!fRQl=)yy_3`BL9R5DZx2<>F^;&Y+|~qi-CAyIe+A55<+0@uj7{j;bIo10au7zpmlo^tWN3>{Q8EFA-jZAZs<5_c8UrcMf5h8PWfP^3CYUElm_WM7$Yw!V`ICmv@lrGaggVD%;rm3QGT}<~0(zW3&!*tO&(_5{Ngo%N74|1VxU!~#fc)GFS8aB0-~Wv`yg{_sF=5D{pZixMk6ODSt%fqC38vlaPb5R%Li#o?S_v2JDpuyCfn5)86+oE^0SpL)zwX8`PGXBf`aePfbIdy`@gsSYN5EK1ADs*aPACPP40QO;@cOZoYM=@mB?UHpS%~ik_%&oOU@urC{@et!vZ;Plcel&7Uxen^uKFVuBdfp9aHQOz<<w1%+X@PGM{@&m8L5euP?5(?8G0OX>y8c2&?ZA`#sMAF)|Y+~x&j6QYWKGjf|nfR>$3OMZDn1JgAC|@HFz*m=TWOfC0Kn>T-aa2x#b8VPt9Y1#EK8dp%Oa>LDe!Ri!#Bz%9+#!;XHj(b7g@z66R{B@Oue3COlv?tK+jkdL*ud#g*F7o{x9e!&q7<O7Z4(vJo3T5!gU17lR2-n;V0_PEXuuXM5(c#pR~8|Ni`&G)T;Z<THxiHou(ZoXYVyqBCnCM59>&*!T;$iJP?<W-o0sxTmGEiJj@IL65qLa6M)|S&(%2xSG|TP!#b?lx&+xC08d50)d0ZK1bSvC?QK>W%hTM;nH}o21@<=g<9{?BqhcH34PR!4QNpRH92c%+!hTd9R(>qO|2MQ2P{3L$uv&ip?f7gGv1=32+o70&)?W636*m^?MsY>JaIuTJ%h17cjMQ`d)nVF8BQ!#+QsKB9Wr|JhFj`!!Ta$1N|u4nLUh(lI3h9aL^jcg=9bwB;)?hg*rxA_7D8ytiP@FRqbc7fOXUf+g@dy0VS!94Kv-TbW~CxZy^$%3(Uy??G)GBnmlp`V`uC3iR_d`3MHsW$6LmuKI~mr}lI0B|6i@WvVX<Q(2@)QM1#J9uo+{BDiO)w{3=sC4O%1D~2ACR)0MF}nQi4i0{vYF&(_(f5jX}tOaRk7vh#NOwSriKUS%PdZx=$o0MLIHHO)wf`5Poemb^Sqv8`cj82gQkl@qW@(`^kauYdP5B1h64T^7n%5!i|~b3Gjyl+cwTuCU&E$T3|OfTHnee2z%|HF=tqYD6U>dz?%7i3h0L1fCQCs^yiWl{<#8n%vkH+IX9xbzv;#)ep!$!MF0z~jG6F&E(CuW9Q3_dT%pnJ3rR{Ce?bh9lQN%6NcQZ0VWj3olP_sgsyD1DjWAZu|KGDCYOF*LI{as>M_Ycux}mP*I%m~|j_u|_qo9*lGgiw-bZ`lZCAC|gdkcgpTfxR0@us+XWP}KGjD9?%o!!Rf&)P00a$O(1|1PCr_vpPHdSBy1Pra_&a(-&*uct3-ZoY;lRey<0^`UnAgHk)<kCPh?^Hh$cVQK**3H0){gf1K~NLM1NUFK$)#Z$SNdkJoDVklTY`<Cq-E3C&j>ON07h&>M%okN@QfoiC=K-{gt^b8wcz!Rd+I3^7i9FrDL&>ldImKWiFkfActB1~Y8j*ru2$%fd#D-5@<4=nacl_yZX!CrNkCv=^`b>SN;k|z!UNjUVxNH%_?!?nb=hg@7oe9<bV+BTqo=4al1)-+aOOgAKW<exnMmUHd`XN}^)wUt{C=gTEpbw)BmTG}lB#jdJUm}#VUm_my{B;iZ1o=nJ|{`uM{4r|Y0Z&Tn6ACpe_#A@uu)?v}%=0I_0c0b=8or7=wRnKQp@14h6PL==%We;^7wr=x@8?$*vQfU0?*Km4g*A!In6MDFhk{b_APm(o60j*f-IJMcLlbEw;V#uEhPfkD6{SjCxj83Rh7&nC4AKjE;eiDW~xNV&ng_*$RtvLXGc(+;1t+>1wg$Yl(R3FS(veE(g>=<+PxR^H7diMVw^r_H7%uwLwt*Px$9t0sdX|#eO^cX1tZ>!xxjOzGxf7M&yfrtN6mzV`Es7i*!3He_jZx@pj)}L#Y*FS~zcIBX$GKe9#-2s^%^efPb833&SL?uQaXyau5FsNTwzzC-;JDiSJ-Zc1vlw7V$aAFZ~anuuC^V5v?rs#8}3Qi@At?n6mU(yzf>zwVcH4n?m(WFKL2e%VSjJG0cwk(K8N-mAllMJsJbnBNZ3kmXiptsUNTNBqQHdf~f5&vlS)A+bn<P&M4@NjUKqY!i}8n)4@KsigFfDtKD{Q^?!g^D9o<>My)2*5fz%UeZ+%m5Bp;GK+t;?D3&Sb)s#1Nbv>Ab}MF%Wo*P>-dog`(E2cfeq@=JCCq2TtX#sMz+S#ao_(5nWFkcbtcXGf#yhk8l{}?y!QyD1B8v^to&U!IKt@(e^qpmE6kp{Ev-V}L&pySaNDxa!8G>s=&q4^d4%0?wL;<YXc#q+zj6v+=wqv&!!fk@5bWfX29$|A&~OZ04#p5^A~Q|0WTb3?WCfVj96+QiDPFX%3_QM^GKYsYwlx2HFUKK)*Ftv{3PZ~h{*}@Fs?~5<o|5-gU%-?hI^s>0c_OAo4_$c!t_$H1F91v06)p%pJfclwOkuDVrg9PV4nmg=*CQc~UKzS1khIvM3%cjl%0EF!nif#T??*S8ML%0Mx3@Ogsv8hNA^{H5?D=VbSzv-AKnNC2)S2vz=UcyI$S-yyt?F3Zs!J*VIFg#lZQD^A{-6-CYh4DM10DkpUp_N;DAy8LF<KP@A`)kY=-xCaU13Lu1cn}Qq6;;-hvxPG5fjQ6o45~QP`k-Bfw?f8&&IbMh|JpbPVg}hgN__AWiEY`2Pk2g7$Kw(7nV_4D4qtb-z;H+(A<G7h_p3*l#?>5)lSzvFBaB+omRGm(XtU~5+9+!c8=304&FAXYUG9MK!Ciw*W65xueM+W&lXB(*JVL?FYy~~huje=Di{-}b5KhTV{$L?Yt7CJTm%{(z)wPEr)y2O^pCPiD`~G<?WpLEZtI>rSZ;u&)04^UE)(yf{3)=#6#_!>&N8S2aGi!KW&hjz#^v;zb5jaQ_SWt9fr()=hIdh`U4OJ!JbZ+>8=paW7r83q%bbY;<&hRRDzeGhMec3u4dg2^j<rQxI2U*BsmG5(Q#NyA0>}Xc0|_)hhCom_HB1^_5)}EEuH+yonrp#$8LSu_p{sF$+wk)R{VO7Z#9@D?U325}VNV+>c0N7ApA^FWB?C~N8INwBX^2NH-5E-$;n1$`gken?!G<#Q*+Li0X&3TD4wr^b>v*J|k)%@y<)x;Wkw#;Ib5_=g7Q<x0cj-gt<t>NcmRs*t5eP)7J2wS$)n1==#!98q*53Xc*^UWnLe)#76!E8*H5=>Xr`I(h2K~=M)no}*>%+Pg1pL1613(G3`&LH+m*Kcq-QN&w%?mh9abHAYmhl>~E;GBB>hOF3pex-)Ym%kC#m=9|oEFWr)Qj{x?=`c~y7D!Fkt)6U_?=8*G{PnuC`W0JL6W=ZIKFx7Ef%VWK86q&OsUB6@G)gn7`_LJgw8Z|%QzYU@elPx9E!ufkvkNVR(YmHLw-P13^YmER6LMS=de227g{Cajy;PJ6k7n4X89cdWQ2Ps>V+qb@ZU2Afd9=c2AAxnDN6(ahXsL+HlxAhJ-S#WT2Cu+n&*npvPfg^qgmol9cEnn?chP+v5c&j<pSHWwyDN&zgdMqkbJzUxF2PqHu$aTmv1Q1`9t<ch_rgPx-Qz}SpO$56X-KKi;h58mNOx9<RyDhXhuq3R)VHm%s4E5jDgYLgj?WrgKMGF88*ubf}$X`m7&K90)%%!u1)IrnGhVqvPP~59A4$*6QSI8AkciX;yO~VEDEX=;I|1Dcnu4o@QYD(W>TyR?KVS5q<}#lwgEi_QH3Lpz0~5g&TWkbrz;3LWilrZ0!qc&WZlRRS@m=i=+4Lp!&bj`O*oY+z?+$!SCxVZ`aziUjqpGNwrT2NLL1mmsYf+T5Fzfou_}T^6%7Ff%mXyJ*1I9)I&8K1l#l~Y9kIiv;mAT#_0YG5Gwz4atxL!#9fT_EfLIv@M#+4OOJAPUA?_xIMPNg|OuT2rK%j=8$Lq%aRiT4pvJ7Fnkk6PN1U%1n4M-B8jA2RK!O$8N@Rwo!w}L_gPR!_ut2%btF2}dW(`H0$-1XQS{bsl6|G3p29^iooR6&mZ*OeC!xA3@5zy-Zq{9+;=qNSt*K)z0-4CawEV?I?iajZOZU8bbCwY7pldjk%tBNo77OFzQIQSU*5X%Ec45ZVBdqWOyL0Vj`vK#3hi{`SyLfJm>0zvc`CJZGN*&ZfN|up&%o3NS<4&7An@9Qblkk>#c_WE827FmJ>CNlQ%$EBGr;YY<fIbjyKXKJX74Q5_u}D%w==-6#Z2_+Ge~90lw>*^}gyVAHqp^(Adpc2NM*<l834M<z9gbhkT7tA+QCy_IykLm6uJ3(F960%kP}mFW?Rgd8Ds0?bTXGtN`MFDS6P99Pr}vJYAaoI?NG?z_qxINu*r`l=7x^uR05ivgjIS7vAIk0R))(9JcMx7;&SiMejKlS126S$HY>uKjD2|5&=(O`HMy!44j}>`lo?d2>UeM-%Dpd=YV8x8f9{SvwJfSnJzt)uX)p9wmB1WY7*IMBg*^%YAHz9wAUSXIkuN_dpxQiJMu1p%iEbfzH!;&W?DZC>oei)#`bM?`S*FrbqBIMX}Gu`G$7UgOe#;`1iHgzo3}{iR9*4IB*~qBJsc78578+x(N&;PT+L3NmxUnqUo#)KEdEOsd^VMo?&iR-Gx@3=8bad?XBaZG=64gW3cr6M~>Kc4xde<l;y5<j0o4gO&R8ooc~}x`v~-gupF?zS3uzj8Oy7wSsd{M{IiQ=9@cPe<PR&3gMFrp3K||9m$9gSc>g!ZIvF^_^}IJ{&<7qV3V$n2kw47_4~uhtUlyUQqqQsJ0%B;gMG|x|e1Q>?p|`z;*QMq`?Y@*Za^ydfyOMycL=W(?Js7e-{4_|;vkSNt$uj)^&xt~q?eOP7%w@pERO(XUM)LjsN;(-nh3-wnzm-wk?OC13x0%h=HrFsWNXG`@u)q`+sa59jJ>df|8*7Vwra7%#Zoi2YA;zf>B?k&uwD-7MQ9l~}sar)`K?(ocv(|_aY@os<?VbuGksXI=O*~jidzJpGxwkupU(Ez-1Z5NF&xzim((+62$O6Z~LY;fHG3)qx=_O5%`SmvGt$lirERb7Nb`sBz8Yyrtk2MtUpI0g!8I(bV$ZPjIBzbfVg1q@;i(`{q9o_V6bh_avZH85xR4c5>)4brd0ol9*lIWh`Y-m`KAx({=yxCc&F^qmyE@fwJogr0|<1kQ4+o~7u9Lj9P$V^Ee$0K2Q#O=K13UY2`)MdA!`-WQITyKSc_Nk!#Qsz<)I+qssjL}xAMkv#hNc6C&Qtq=aO!)?R5}yiGR3$7a>^tFnGPI8?NUL4W0aq<+(rE{71h5@+(*YSvFSv}rJ%pxv=9^fI^3>*W#*%ks`5Xs6wtf9tVH$QZ>*SYf58P9>9IdSN6oBF1ZVpflFj9y_1rI|I5#n9nYaKV)@_;L}IfnAVZV%JwPD19>eS+8F`+FWQnegrL1(w=YSY*@N?Qbm=*0mhY^@i*1_R3|=|Ie!&W5MTDTqiBDf-Tf_3<)VRQ)k#)vB$ziniJ)9GSkFstB4LVYR)mgQC6AFsbDwSKVs6~(2wR;?a6OEHwr-yX}G5MUq@#+Dc1Zq%Np_Z`mw4`$E~5Av>mIQ#2KU^x;A2%Dy?aL79kLPj2m~aGxgZctxA7)tRGAIJ_z(DO%s|&A^iFpn2M?KMNCc4O-v-;ffyLj(D%My-4AZ8P_pQqpOKosT3O?!C+3cc=Zz<Z1><lj$M={=1cmlvRQ$~e#n(w0u<9=ViZ^f<du-x^kzRBvr2c$)Tm;9afN4|Bv9TZ(e9;U667)GH+A&?Ab61|@Y20+CsMfb_wVt?W^#<Sf)V@phJ#LTz_K(zI0Wm80{svhuH&(#t2)zid!9g6YDbrW!BgzRVdpg4WQu4}VQmfh&Fv^Q{tX%Es4&QcIyX=@B$_Q?NzF~6;d>guNGm~cS_f*(jlsYoa;)Bko*pg&m=U|WksC$Pdg|NY-Xr60q4-CwBBA7wpmND^MJZ7*pTsHEsQ7i;12lif3Z?IKvf+Iach13@$$_RmtjU}Mtna0M@U1h4Gim~HAgektw5_%Nn8;i(_Be$s~7Ag#x*z3yRDTdQm;I#r;h<a0k1Ls3Z>$86{XXw*zS%4>2(S&E?F0W{{+OQ3Bd%0rvhi@RZ{ibOpat!EA`Vl!+mnb_bapY`^tqnSj)A4L48fXSY7aL=7SHyyDRs-;#^x4lLt&FzuFKoHHXwN*<*o%jlQ&N5rPsIaUOp-k>O6Sz`C|J1c?|mfn@-G`gwiE(DiWUZj5C<wC62d?cXTGEv(rscCNPn8_LM7R`awlG_<Emt&-a;N20n#mi-Rm6U^?y~QuP{8I3=|l~rXj&PiDEdf|La{oly)=J(9Zq6d2pSt1CFqhYB5PvK@X?_YHROa2WsulbEi8LLwIH!LxxG;U}~3_Z;1`ncK;NN*tOuM?QhZPVUC^4)0gSMj?NUJzWnqMGEHO)o^Z-?2o~Z#0znt<Bnaq1hZPSg99AyiS8P$O48Po&EWAN8CAFDL`Xwf31TY45-LkL8u?VOn|H#BRaNblRex9>S6=7mTU?g^E#4d}>Ds`_Y_0HgC{Sdx-<;OOl=1al5{)!9Gy&X3u_VsmIrb$kTJmt7`x0mRXLH;3zF^yv*14eq0sxPUNeRfaaFB$Uh!O&7|J@c4~?@o<6gTz+iDd=GDmDfW2q`<iTS*H<1!Pk!YsNCkJ2RhCVBe2N8Q^-_=-F!8@EzB9shsS2YO;Oclw*G1C-Yq%s5J#LR#QzcmoWw*e)EpuVLk>ymJBk4QcjJxb2W^_W1Bu157B%V~(2t#(TOvR|^?Cx~P=S{e!m~j9S5!ICy38c54yM)`n1ObXuOvtpbMZ}PonDanVk8;by$?ranTEKpV9Xp~FJ6JWGFwD{%tFKeLqExWutO5uqmjOmi2nwCKzx71t1%tFe%!$2jDS9S60r0FBjh6fzGdL6ObHyyCpq-11s=HZ!jJ@Sk_c&BYML*syx(9n;d;(zWV)ZS#c?UZ83a!7cU<H~c1(0p&uIC}_&y4J>G!DH^C5pIJv`O#9(vkPz3+#Gah%%z2NfM8^9OIwzR;gX2OB4N2!IUaU=;?)qS?{PJ9BczH|7(0H&KNR(T>P*^Swf~X^<O#+7=>Ke<^ZZfk{ynEOX{8o@o)_#F%V&JlTviK{2P~D3;L}Q`!`S!;SI{_0r*VWYhpAFyq5nDc{Bb3WfxyQe`MYy~{{=t9i1S3qW>%QCoT*lZCh7yHUYTGIJ!VTZS}8?jh#4EYZI+s<#%^Orh76M|z<M;^;>^jvOq!nVA)Op8%>0vUO><obZarLzWf5X2d`*<s6Fidk$q9eyF^xJ|8<Ws!)x-Fan+hdfvzeo%QOmY$c0cQzzZLhl)M&zy!AsUFQlBN(qksLdc#vbOWlN$#k6Q$0`&MQ02R*S`;B_z)5@s)@fz=i)!PC4Y(28+m<?3a$G65QJ)lwy=?fypf+6GK|~y)tw{VgZC|H6p19+;=Uk9kTSu3^>WOaQz=Yra7O=W^w(>5=p<;%@<8dL&&XWEcnk|mdP9v!d1qby+<#{fNlt-vrILN^!dPY1d(TLSO@DCLFo=vJ<5-d`tCr7Vgu<Ei>iZYq|f?63VyS=VNKQObh5_#0r13uOw<~1g^6k8V22V9Shfx+*kXEp?!e8!PS=3qnC7Baz(1X3pn8*tAnXM4>f{9?MM*|OR#2Rt?1JW~DA@CndWN5DbSI^r)5#4_OSoW^aEz;lsaM(*TUG`+kH*8k#eK-<Ed(|}ES2V6=ZJqSa$Y<5;^vF73lq<H`6F3Va&qS%Pv>E;J;)ME!xakEVQR`LtgWL|WQ2FnnpXc`ZGlL1&~Zy*g#f!ZQTdP2PzVO-e$!Tv16C(Mup7$r5;5M=n%;7XCbX8_PL)r+5}nICNSYave*k==I4H$Bzg1Tj&Q`E3DI2LQZ<f;`>if{7n_VuO>k+$HeMuPz)0R4i<g!(~-t9?s|BHF3!n^Vg{T)F)q)KbMLbjfjcHMA2fP5DXoF3B3Au0U~WG&GiB)$_8^$gdBfn<V#d$7)Aq-J=lSKIr&&F?=IS~SDv<KH?(!aq(=+1pKh@C$`Lpqur;2mDRY)qLE8V!U_1{EhtCr6E=8dA8zpzsipU2I!CDH$=~o)HR3&Y`ABY=d{p$^!G+Fs+iuq!tHQ*#h6YfUM`g<M~8cheo(p*0OEpmvS<#0h=jaJFkT&$;RkUGWYS!o+j`F|gERI*kax|DOnR61;kgtp?t;ipx<#WP&LNe!A^S?N%ro#S1IlO%)!Dc{uI=F!IT*uX{n^{rW1ItM~o4|ATOv_jYRj-Y>ft-N=6`BvSm6XaZa3^2>!7!h*3m@c!(R~YoxI-Fax8qzMt&S0(VZyZLe2q(eiSz09UZAE$B``4Zo!KxsFQjNkPgMSThXSM!<Q2R5>-6Uq&RxTkQG84oFkz^1IfUdM%fe-}x<pH|`ltn7SKyJ3hWtyi`g>QP=mhoK#tTPnCww<M!vU(`<*B_Pjf1H%WsUmS6F@IV)bo?pU7H&3mQS9ut<9!mtO_dMeoRNu=-_vWXFmSvf>fI1Bd;B^0^R!G{xAeKlTxH9J3OVWQC^ey)#_+{R4Nwnuq9=qOfe{L71)(3s1@~7KwB#D=<d_8Y-A`mgM*ms9xmN80-qA<!`<h_v0p;c%$T8XhkZ6ryi4$nEx2ljm?0M=yl1d<}*yQEz*1O?nadZo&XT=&PLC~IJ20Hb}R*Jms!G%%?>KwS;>fi(L^Zo@ozZA1DbN2!{)Ev^LWVYYx_J`>&M$hi=1P)YEVk~Jf1o-jS4JtLKq<xL&0vo}*JwXYkXKHVNX>;eD7CqX0^@M@wgQPRg{CTOl6u}!{0Sae_Qd^LsfGP#I)~ypeE2xUwanBMrUrjRlv?FmvH5I5knm;^FGpe22(<UD8e*?j_jgzDMH&o8t6VQ*Kw?b%T7mx;%fNph5n9b)y$n>u+1RA1Gb~GI@ZgFZNut%YN{P$iZt?fI)q!KDf5lt=U+zbDafMDh*+d*=GG=v=n8=}=W3@?-9*Q|wtf``w5gAs6?>Z|Ialo3xz4~*w`Fjh9n(i^|_(=Z6dO3WOTexv!hlhwrN<k7RtGl9G!SQFWqI_qhQ%f;2@aYQom1lTfflTZoBkIz;HO{8x?<hOSP%z^BT;}|=YF#>!bgyF)Jy(Q%aJyz;RZ&jGpBoGM3A??NMRX7s{j9-H`H7$Uas5%EwY!(DS_W9MbGpekZ`jty|W8}|i82odl3kkxYS-weH$rsQxxMf*2GcY~uD{zTpOPMGjkrYM!JdHf6B?Bm}a7vtxqZq9HXD$nJ_Y2Q8SO3OifnVMK1WnyA*KXGms#%IsP3BxAH?y>hOQ%xjqp%VXeP7O*+#Uw(9RV6mYz{aekDCKP5E66`6c>bV3g&E%-QN5~>mH{nuehD}2-{XK<}_bWO}-KlBBe~3nv~q6b~geE0Lj490Mr240GX+wacL;U9xY|{c$~;V5`@FaKn`+OH5^j?r)(S%ha=L|`63W=SAR{{av(+1QJ0@6dY68_ilIP7mE|$2&&I~HQA6s+R+F8R<tod`tnQxKTe!(gpJkiXO0k@Kj}oy=)5<b$Q*b3muhP;fDeqm=y7obbkVPpIIC+2l3Bu_YSCMIqqVJyN<71hn#g<FctN<BG|0rt@>b7`WK8I!F*~)EbF>+j;uGQ$|Qg?Nfu39+ODA%y9XoPIp3i|UdPmG`6x3(dQB7d5$p72FdlhzH-mAv<hTF>jzU**C(O4R2|Tlu6eEoRfCXgak*Rd4L3C>v9r_)Y0l#;x)_wB5C7dmj(rC$G%x5FA|k5vh-R+xBfg3<}i`Y^REdS6b-@h?R~vVM>^FxG9BgR)q@GWF3<l%UG&SqjV6+b55AHFxG{cB4(n|r){d`tFG7R+qMl;<%Av(TSP1v9u=q2p#{e%7BJ_Ql7tMK@}_*t**u(O+5CFJ?WSs$*({gNZv5&_emb1G;pJ?$S~2X`wr!XO1m8sjuhk~|INQ?^|2#<z8#sK3Pwiw`7PF2s6t<0-Hz1s<U@2)S&xo~-w(YATk1v<HJ=g<dWWn4@pkdxNgXDsxlx(nP26Lho{if3&u9~^>#03&uJeo<(p3iCT5lY?FZPudJ%|~uJ9(uMX#gqK{5)_csSzQktJRH;et$aSMuc-h2(*Ojb2oN9zhJXVC5D0)C<aFwUP)q$!^Ld0jQ(O=!VuPrFsdt&l%qX97SnK7d`R%(srB-#PUY^T*iRF2Ob3&=)X};`!DrwVWzb67l7N5@iDq2>YDF4}W%G`tb_<$CR_u3S)4NN@;w7k$2)mKfRo5NI5&=3+^Mg|B55S)n<lI{Re_Bn!*BO?;FUgAFji6}wM5bmL3x<SGoHGQd@YVbt^Ijvq7iaYFh5v8Q2p3$^A$apHYEoO{4p0P$9NG4(+45rh#Tb?}ZS&xx?O65M;Zu!n}RpnLWQVvm8tXvV*5mqVEDpFXHW`q?u*~gUPCSAnVW931{_#^CM1$VKcqchgo&MQTWhvP?tT>xAmF*v6(!f8d1-AW`OQnaw>j>D)gAtOOaP1I!34f8Ai8H`h?MEKb;3Mc}zFaRVTk%;5rfG`x0#vq*N{gk1`lN%k26bMRDc?_v2n1Mh6g$xt`z(62r008kUC+tc}>-)ZKs3Of6KuFlD@W<oHitA&}JzmK?=+erj{ojPHzuFG#UWE%*{c;lZ*djxh11d*|G;s0|O!t-V)1PqkTWzRI7CuJFyR}12*wM7T<<|cIHdvz*^9yY#`CUxW>bI>13Jp)fGN*u~n2X9Oq)KRmInC0jA*_Nvqr&*&1i5CFCQoU14qkB}Lq=KU$8+!fvN>~j6pQo&DiiPbTWpr-%Rdy>wxApW+bwwmrCHwE9{_NZj`I8o?Itl%SaFFV=EW6Zd*?xqQ%WkzTgLgaPTA%y0q?fkaR{U!g-=?r0B1I5k0obH)uiWu*}>IpU$>S`-V64aKam<+gK;`eUi)2qWljyxRT^d$!aT_H@t)E=j7ksUN;A1e0pYL(ok}KI5$*sNbnK$HLh!VVZp@%Up6l5;O|%;vYX$`G?HlnM<zzuc;~dcY<L`FQ=Y!3QgdzgaWy~())mz%n)3}+{X$XuLBN*Q}QJwr<azI08G{R!GSLUDgW1wc6Jru<0&*R^teuplY)S4Jhe&l;C0($1+2e%TW1YAiE?TRGz!BdbZCcxfOjdYZu9u;Hcr;s->a7#G$Z*NiUCYM;7FNfR2htkm;sU*xzScHN;3|M0708tBbow(YNduDHJ16UCC=v}})(+!ktT5wgyUF3*A0Y#5f#RHxQA{j=S4t8M`u+AL1vGb!`py9eRdzv}HQoecI$&+({e#e%WmxLNe%`lu67iGY*^RFuk^pHCfA!pO;{6vBRYE@{<6%S=5^cCNK+I#)SK86jI8kcE`36(fSX*YK)OQj6IQqdP;OPYU(iuBx^XSh=NnKI@XIWz}GXxA9sXknvbmnyU`7w(;PB#BKF?`E-Z6|eq9T@UWkHncg^m6t)3Yk>S4&yg33<FCV;!bF@^CZp7rw5Wl4^R59wT`C{SHCCxb(7;WCao(hjv`IrlG6y9{hnumjACzd2po-hu>Xi85xvCL_N{kR(zWP)Y{NILBt?vHx4$ne{PURWnEE1_kVLXqigtHhq_4#@GYF>hqE&@M<naR$HG>PfbB8EX!*A4-A{aW9$Ri&%>^gRvOM;mukPKBc3bCc@Z0V6d5G%Eyzq?r7_EN%x-2L#jyFBL<GS@gwVi3@=~0RXBTE|UOZ%*Y?@3su$(@+-P&&U_aRwlbTn3DD>IY>J7ekWypARY!sfdy!y90gerlP)7X*hjS0IEdx7M`)MdNoBqxUdlm@gb(!QDfPrl{#o#e4LpHIf*oqhcTMHXh`#6Vc7a4U8D3$dQHLE`QlS%X}T+wV|nBz9KZEgIg+&)z=YGF2{4+KU%c2LPl6OmrByDAIM<EhgCu-qV~B(HPH;8a<H{rvjyAOOwO{rgBMYM=L;Tc<r+7qfn-&LTDc9MOsHq5J$bpjmo|^6HD%8~dSbPA~yF@BW)rQg_`xOZVNGlhQ2x#QE%QUbo{qodu#|C2~1ejMye}WKl*{kgjCXZ7^so!r-5T>G;MxPiwh1p(LzKMxe0J+*uZ$`b~>*9tlTi{^iVWU7&U=)LE!8T#fWam})1PV06SFSPi4>3$a@y^sIdAT&A${NmGT<*zUgaZP^`{vjv9lW)W&pBRT{NBf(SZzPW%d^7Ydn^xahA)l89lO|TWBt_R;*DNE07NQNi>Cgmbjj!#A1`k`DG8;E&xRN1W_7M7}KElhO%poW2gsrsY6vp}zz9bEs;Bh;noj7o~pfxg9QZbL{3D@O1<G)q71BBwhTNo*q~+(9}i(8J$ln2{-3H7YqAUzzn?Sv-Bl6-{K9(sd+$7n6JPhR8#dpstYvE4KC6D(BGkIE=hhe_j+qfT*lj`Do&g?2|XESN|N2@S+(=wP&;?X{T#!7fAU<7ba{0T&pLx5S$+K>2&hqehd#|n60>od43eHi#zH@SZVj8C7>0NfSe+a?SheM7O(tLkOzP{WE4tyVn&l>^3aaQ_eFC?zA14qqH4!!Z=)bbj|1|3su>2F9pb)%1!MV`32M;46>x|R%GaUim)9`Sg6S-W)u0kcY{uV}wkEq6*cu8glC;!`V4~&G*j7OWmq+G1vTnRTN09e5$59)Jc#g<uokH=+h^W0RNDxNsm>*AukUy>ZuGy|eSL6UjlA#C|KZ9cP-hZ;t7o2V>uyZ}Mq327tf>#lsW`B3zlWr~dZ0$AxpfT?h>Pht2!(FYQJwJw}<KnTo<C~CZ(Axw=#DiCFsZR1i1s&l(R8wlS;oTjBcplZ1$k~?2<s*EwjWSmpYDsZ7ONjuB;i)n2vuEpXxkwW)<RBDK&|J(HxEgkJmUIuk(X{aK{U+o?DFWr55sT7v=tJR}2s*)0gE1&MYPr~GwM4Z`d}SEHJQV5BTFuIHv{=UZYej<Ed(ttL)DqK%HGUkAvR-*?v)Y6$t;~fc1;*lL=UNWs7Iy9x0&yv(3myP{ZZepfYZ?1<6M~D(E^U!8W(;{7_t?gCL4aA%<(~AtnY2Q-_>7h%aDTth<`CO!-Ur8V{w{@&5Y7cQ2e(J5XIeE^cbIPyx0AfY?bUrpH5Md->CJeN_WB7;-c~0N;~vrjM}ciA4%6*AjIh-W1OFSrBynBdb|`JI15?MP0si9sw%xd?b4tiPy+Fb`9=OSi%2iR>E*`1nO8v(WGiDjZU<VhrtWdu8J{W%gOka#oQKysa*GH>l##mI9Kh;jL5l-N<R+qf0XYhEZk%~^<524SKpk)3H_r)W)n3~MjekN4u{X|nWT0WbI!f?+a{dCVG;BN(3uM}h5_BwdayjaP4*-pNfm_u~({UxZzAgNEUA@Fn&0;??!vp*4Hw%Y*UA%n%jHo<tR@NBx^sz$k@w?9#NNHS(5un4eF*K4!~DrG4wK^c+zs1eW|8K*`S$wp;9^>MN4S?pnvp<f!xuN2t4w-z*p%0}i6gcxns7g<1+#_1x0$Yh6Q^7R!q-*tbp>kLabFE?*b&8k^bL4bK~Q6FM$Wj(^eP(^Sld7mReJDA1x$kP*LUnRY&7RQqp?q5(F1lU2HLRi+GIZ0Xk>H~-sIit`mKmeYJN^J{nETN&?7}4zYDccf!e{qjZkrRj>WJvyh8hnWPQL`!Y<jXf8!k8a}S)TnRG?yIq$iq5^{k84+4uT$ulvy9|@K(EJQyuk7Kr=VE4Ce6Dm(S&aVljt#*g1Z8B6rAqD{>3w<9{%0)ZJB70k3N4FfP~UZq%v`sS>8J_jm=FidujoM{<}DB$~#vK@j6$5oM<8K5j@Q_@3b)pH7HY_m0$MU`)aXi&T5_dbHxrX*?e!kK5Iy8%Q)$Qag-zL#lMF@Cwej2$T^#F7xaEjbTh+^3%iRKwy>P+Fm49F7d@s7~v|2RTRdbS_TyEq6+xa{Q1o=mK!Z@q@|yN(kpGt4`Q-H;$SIlH1Wnj@Lm@^wQzxsp`r<h7wO)VU(@Ed9{%-IQ@N&L_nVUCRH+ZP>leL9Fy8gaLcGUSdK{J@PA92x%!5RWMq$ZJ3o)Wf_}bH3a-seVXoG1QmtM1^_~HeDj8nV8gkT&Gb?dHU9s|YcIwsP=%FLG7Gu1B*$Ty--)!M0`9`fsd-$~b*j}OU%-#;|~B-yRnwJPHCTqdvF?>zefq8wev>)FM&BAGr(h@&FC_|wgaH0kwBsVJ&(>vGt!6VkwB`S`{y=TBg?UcDwFQExHRgh4hEiDq_o63BT3L60#>bR)b8%~vSe4A@GZ476^29-T_~v_#rb#OkhJboaM|TL`L~=nJr1j$-!MnjN(Nc?tTXVP#Xddv6H)<0sIz%K`X$d{UWCSJ6cyIH&vXIUck;gL^QKHnv|J5ZhcnV*PT=ScF;J^VlZ;kkC2QHR7i6YMJWfRE>w^lY<E%et-Du2|l#YCJ^5^3j(fUZ8gdY-t$nHdjIj){`U*~{P}S45em1?R@5XC>II(fikm5eECmm~5%)}DdPb|w9eNC3lWhv5xW59OP#bF@5OaeAcsVMI57N&K;DpCTrzdigQ1C8Kmvb2&oG72%IBFeH9EjSkMc?D9iivkWn)n5^E8fY6o#-M~X}rmsJ)RmDzyaM^e6h-cmMjjhGgG#+c}sER5nm@APTMr-=CDIV))Fs2FsTpD8+mYXgXBc<4|mtx2@mg~*WQ;UntlLcBky1J!DFm}c_o}tv&HrRIyNpu_7d7xlZR-a{*jgJIK>n<EE~@1SvH<``KA1#CuB9KZ~9&ll&B4rNIu&ls25aq`gNB7MS2Y7&{7u`T7Cp`vBd+?l19R(^jpy;mBtDxZ(?bEz3c$t^_YX%t-o-zgTw&sNj2wR$uRsS2>kItQ`<5Ao3~}pbE3`wOFR;fIfQ5g$P&=zDCnl^2!Jy!HOwQzqmm~{jymp33|iv>I}5TLtG{I3)s}|#f>4AA(7g~f+w}zr{)lHiaJyHlLWKB9ge$U0*SLfRE(&l*;@r`HpuPcG$5j|D#7Xd!>s2OV_)zt4i+F%KSy5_q*(mfTRiv2MAPitIFpt*NE~;Vyd{jbY|A{J14eB_E3X2LlWNO}!B_=(FzRF@=Uvur6-rWSqlJSP^Oi{>A#~Q0y!|gHaO-0?*Y2xr$dIFdmb|E?@ur5F3+h#!uEZ0>Szdb%w`Y6nci)6*->aweDu-}!SMt6p{)Tg4Kv*BJyQR<j9DXWb&b|A1KI?F-E3nWAZ6?9CWErbV_R3nQy{6?Rt03)e`00||<Kht8+iH3$M%${kINA5XO2X8P-uN*2M!62dmX#Pv0xY!KoR&L24qK62^@q-3sEJW-dLBH7NV&PXhecB8Ucjx;^5-v#bkY7eCbW^32TLF-|VUm{Nw07lo7Z{UZL!oiak)b1^Lj}RZw;S`F=l7^QG<k}Rgk)OtE6nxT6(2qVEG5RlpRW$N(oZh})%>!Xux_xqRVyqaH_%30fSF{EX?~iDlAN6Bqin?o$;F@P&;KC^&J{-NJEb|dc1<PSD&A2*vV*S7&S6*oqw9HA1-MYtWI7W%hM*4ONk<wc&~96w$()&BOn9yhZxP2Bs4^}%TEmUh11)8>0z}#fQ`5R_)3>djR5z(2@g9n4>Dv15A;88d0Ca1hY)Loqenil+1WM5xV3)0|h)osZi~R)Uh%C$w!Rt;q*dcM3O)Ktrx9HRqiH7?->*VF4TIH1G-1;_I>sDzka99M$j6AS)Bwg@Q1<}snTwPR3+lj@$;o`_6l$!{m#CCTjkjRNL+Ek0xmd*R`bm#r#Zc^N>j$CNL$72M$WX-v>_|(@9+s*G+5E=HQGDlXuZe_$^=KUj+xa+)@%cKEEL1nuy%RnZk+>ln1-beNhtmILxCL~MH%!{f4$AH0-ex2)2&}nTAs8WnsilAr^yiVcTqKqhzUqU5Ye;mp2etiHIb+SEQI?RUFIX?rdS*18@$Y+Uv5?t<ehjs#srmt%cKQ#`BR2T_A@;G^z+O@1m;3NG@LBf&&Nk(x(#75m#8x@f0d3S8zB?wWZnZTnLkRWDnAa!_+kQDIa$>M%SBLc5s{RrPL2Uqj@9NFq15XFg&!kI(r_G}O%og~;HMqr^ik6r-0-5<#Tv`X|eDV|eIBsX9i*hJX_y12#JCVF_FnStwh3X*)i=|hcXYqB9S61w9dLY57r!y@i4S8dJne_-nqxdjXW+7jTa6D9|%qVw&V#gQ`{&7dv>lAP(TZ!E$EDr5KhjM;gQ%`0yP6T!*Q@gEzDM9Vg<V(F>zL1othlf~hRCoc%AEwL>&3cJcy+_W3A_f@ig|E^+90?g1YHn|)$+$pOpUR5m4ngEM>ixg{p|HHP>(}XV1I%c`XBNT4Ik=%gNt~yis*5`4s|2?70+WsTsARTcMGr<RT6p=2Qr3huYMg-0GkxVoMc?+!(1smKyZF5eHiQfNCNV{&g$@r2qap(dFQhBq&xrTp^#%K~jiHwiVSrzuc3~Sl}jS2kC#nbP1{B@bleaVR0A#Q^OuYN2eu?owW0DVH0Wg$y_KyaA!pTy64xmxp0CC_jo#FgSQx<O8&lxfwcEm(cb>(U{G1kWKAeF{BOM5ZFxSIH>3e7^}L$5?2~`lG>H&ui3S{8E?Z5#f3>-#cP|!XDD{#$IOqe=Lvjg&ydbn~wI@Hw`-UR8CIjvRPj#AO6QXtZeLe<N(nA=LFr0)+UoItwj?}ZeA`$2BPX2`QEZm_R+34r||U#`lcp5NcmePzeuh@e{1+#v6m6bRnh_FMgvH06%%=zBQbWtX=Jm2akthpDj%m_jnh_GgOWr0ib};|&I~~V<%ZtAt*F{OBoDrQU#O>(q6);}prEi|pFxan)A^v;@%?-pR62ycTp>oR<s#w2uQq`P%{tKY1X2lAE@-t2aJD!dP{>HbC1qEA06By1YZQ^$i5N0^jnQ&>Xhnk+smVTCUacWCDm^B-4Cnmv6f@&A8CEGAtk_EQ*w6cCGEKSaK@77ES2Pa~ca(c<94|2JA=Em12p(yq+GbIyZAxJ*-MOuP`9=-Yx0{ZfZb$3<fT?w<;&yvz<PK+B4okZf-Kf$kG}IVq;rSpMraIN2!Pyyyeo610q>`~L(3oOMNVuZ2f+Ut5A37UC{6B9}h#HsPIw4>m6V(cRFM&$OQ`gTfGysgv66Qcxt2LoHDm;Cq*Yi4>rYuNDsY31~h`e2W8U!6ykDe)J!Frj-sKlTv8Hx^yI9b`R?R_4SI69DpBib+sNB1a3f>@KY+(@(<pMq{Ev=5+-{*&SD8_uZ`g0|I>r6gzypvOE|k86?SF9Y?w!f5B=0x$js6CCJyt`e=DEA(QR2!xQ&Bd~S6{7bvlVs`0gK(U4om2jOUO|#7w09fTXDPwG<q6Ir}=hGm^rMe{@!+2QqZy<Y=w%P{gq3Dqwhh7|rz7yC=3FbHTjt-eO-p<#1`NjIjvPs1gMok)(Ic|k2d1<5HYN=a!ZVCAn&)X~4n)HBaJ3eVEm|y^{n+IVVnd~|E^p>HriRO>?<aIP2Xb5Yz1F*uS?&H<$B7dLspTta};Pg6=;LP(KjL*a{OqFA8pt6W$@006p)DigR-T5(;OU*f+52=z<u#<3lHa`^0XbQNOee0c%(}MZtW5Yw3T^VV&$pFxmQLl3iSf5v}jFv4jz_GiGa`#5=GAdD;EH3S-pTSQG$qm?IW(q(a9ca|h%Sfap3rF~@Nv6IM`ag<jLi-Cke%nr@TFw7dt^AO71AculKP1}zu<{i{4ixRpfg@9$X1Y~Gz?S#>-5u~TyvmBb3F~|XM3d79@p+jGjq`6}2!c=u{O|xTGP1JXu~`UD8ICki;$`Jr;^kC(fs$xJ8*NDU{0HR!8o-a9OQ))<k2L^eu1rw(O}<3pOTcZx)w%8I7R5K%I~!@(2ZvYTXrW`r^qg%iSGLZV4s}o_@lG*x8fgnOjTJ@O?OFwd3mC5Z_d634aHK!}GBd@v^<!+9T<6A{$s(eA6fEn)<0f)idA2^NqkY&^ZW*l}mol6=HqykO;wfU_!w(og;?LR*ea&caayB8LvBQzbI;;>L>pyty&p`YPrWr7A46rJtF~Y1I?@HbO@(HaZ(q8ygQM%<Uord*&tvL<rc?DMzypfT?s@}+2YGk7Ty7ya*uL6dyRr?Gt5jui+9=xs(VIAB7?lEFz8q`)%TSzm-<4e%E`Sy3O`jCu}OQUMOplg0w-eCe;*_^A9{H!Z3FkVrB=83O7DN=@^_P^+H*5OVpxqO7zk4>CweXs}%`dS-x$#YuiXrk<7k*tsfZJUSXz1vY?oa!{;d)Hek=N{ay48Wl+2t1=<cDB$Mav^*nrP1-3T?a+6IFr$_GG-SECp%44Rnp+cs3%MW0U9OMaJ<_|gsnExF1u7_ePQu15a}+Y_$-}bVZvYE3|s=6&nqJ-cm5%WC_t(dRnX~%Lw&?~a^Ag%MLqB2Fd+1#=bU{12|>}jM0LjzvCZ&a!3eF8=;i%`n{99i675$rJCX|}MtxRw&`8GpgG!Bs6Y?et2ZXawRJfQUj}h%GXj!jX?SgzYAM(Shg391NAWFvy?t>VprQ^vhT^94_Y9<1xUgC!{kzZ6*R9iaV1{DMGObGDcjXb+?DnYT^x&Ny=zm^e?xKY!~P@n-W``D(X47#xNR@Hz!{IHyU{~Q~O5SV%6tI8V(tjTuv`#_#wH&E6tAlfm-5reHm0YEop<-@O83`Hq=YP;E>_se;iVn3|}ycCsZDPx&gN5PoLcQqyCEFRiLOWh$d02dGT%rTW^_BK^8N&&0LkR#W;V$URRJd(2KXFxa!`G}yIeW23Da;725WM71}16U_8LorN`72s6~@Ee&S&m+834rcBVz{62eL<dBnOJLEWk;U{GqLNe6Jho#~QHLQA9JDjxpm%a4Rf8$uwYGNjwk<TgD^7GSWad^dP+SV3yjA@EB^?<mB>;^K)v<+?k)dNbqOE*loI!gtEOMMcHp@U7d<^B5Y?TZ>$7hnEr^P-?u*T5UK;75PILDEp3nv*WXb#flcZ*W>7Bw-{Y~p`8G_=zauMXmR6+nH4COk1i!O=4mRIWjsrotaJLgUx-`-4G{Q{!@c_&TB#dJK^Fog&7G=cywRda3(R?f@i=cLj3drGf@Qm>81YgwOp<nNVPmX-c4#2|ffD5^Y16fe^}iL_<1|@&I9k-HL4X<mVufl`-d!h{Q59i%8tT_7IHh5mOC;mYs}B6`vAV>7hPY!Z}+bQGlT(i1hZuV;8XH6$F#kh?8~!KZmR}%D&D*fRw`aQDNl-nJW<To(d5YJl{=<hCGmTvX0s0&_eq8oSR4mbp0620?ck19KZB=g+Nm<GxcZ;z$U8$g67Ql(|`ioFR^x4x@@yGA=gvjjGKZH0v@r|`X|sAZ0`gHFuoh;0U$rPA@^OP9!S-ZIf$`yW$`II{mVf|<QsDxmXVXhT)xzxeeZLZ29X<NHbI6I3x+1O@bifZ=aky~`!!6_(7U1{?95XAU1y6R3Y&phmI3zJ5}|SBcldGLDRWnnpoE$4BM>?dTEMN)YU-o$9))p%39%5guxoc&#^ML;k%JH%k|?GR`a@`Kq+*4X!VW~KfI(C>*ZMt~!}a-|tm5NOh~XF5w=>xM&cqD7W%?%&C*g76azfsI;&hni{@sAc-t+!==&k?CHB;E_9nd`ouR#|g$!j<WqF|x=-&It+;sr}(pcUP;-T98WCdQ7r=q6iCpRcf)LWb_Vvjm<*xhJKiEEEUH8$@`6B@{+4q}y?6l%RbBErKX=UaMuZu;NjXUHJ=VjOvc|OpfaBs*kCk{#M4?xHFFkeC{S8a@t%(X`sTk_XSl8)~K*3U&S!;U9uM~^@HF^Tt)p_eIMiE0JGAD#oMlMX}IHz@(v_^WU~p`BnVcz3N3-R?Fq`QZd0euJ;3;1tM)t?bur5l7CW*UOt}`3LYBco_mGRvD|rar&}!dJ0{LY=QW5^kG-%2C|04khpZ`RY{Y=G*4k}Z<hFKZ3>z=c+Cj50{;OixKpnQ)*nGd63((Bl`L`m^lq2WOef=w?Ai1?4fmeD^7WY{Dpy>gyGj9|x74}xl?sH=DerI=@tHFPAursvZ4mS=L>@yzfdEEB>Py!3&SrD`$}^&^lZworvdNJ8Ldm__zT2+HHlXYvxaVpIx*&|P9UhC1yqcGQO~66t+0*#g<;;Kc&{Tv1nobu$n-9adC`O4F$kSVfAWF*^pBWc>G5gcZf2g!0BdkCf#B1p(AL1H&ZOlkl@1#npU}Ze9C`cmC#|x$N3}w7fg_ZrmpLYX-JcWno&SV;4`ra}*3SMwE{ZFt$5`L%sfU*|HKpl3#Jg)zk0a0TI@%RtPB6wFKl$?~0b};tS^2>Te7~6Zq?agD_;4HpDjCC1lWpWZ6x;p%pqJ{3Dococ^sA*{5MbTjGq2f|m5jlPF5W1TWOaNKm-&*f3`TzX8Yw^XX3g@k$^E<c{rYpXS;Ray=SLu8%Y4BY|U%U^tI&vVjHLv(QSPmw}$jaC?B#YfApzSVyfQI5o`A5H*Tmo9V{{w<{;JrFz*T$Ki4JVuCTq_n>Xm%yI}%0Z$=C45WWT1w|MV6kLh$_uBN*xgdEmUpdehpZ!1WJs-BjV34X--`VaHt6tdjL`Ry5Mx@oP9!W!HUC)4>D?Y@fh_g?=Z~g}hbRX<U4*6C8Fn5>rBWIaDRHlOMcW74Bn$#_V@2H~q$8fb=HO_oQSwRgKjX1!=_`R!cMcM8Yn|x!oW!|%Re3Sl3*1Hc0Y=m^(;FwE*>{2d_DfyLnG%s>~j|Wwu5qtk})bQBuBs!%Yp6p{dN|v{U`susZ#V_F%0p(MWz=@A`z+8F(&|@WduZ8l5d*S7>&AUWU^qU2vr<Q_$Eoi09bZYjwzu&THO(5;WQL7syu;|1bra+3uvZNo9<9MVeILs_=C4*%=al$)r^+%r{N1mSVw}Ep@M3c*zwh%l^$2|9+MQ}>yOt=e+c=mSt@N_40?P#W|d4()2JTQ2%s|x-HR>UY17RHCT_EPH$FkK@Z?;yjTCOD|E9)Fx__fi5d5J664hc7`Jmz=RWUTRdB&l_BK0LYYfYOtGef-$9qE4*wKC5{0k0|C~jhBoljv;oY(Mk~nUvrW2a)&+%{20T_O8o45B=%=48TyP>Q98rKfiR|v)T-ZkMjS9@bYqG)vc>s6-eE>LobJUh5c&r82u=D1eB<H4+(dYeJbQ=(b_xbgxMdtvnwxhdE`ebo5gb4urcausB2)a^HX@skNQj7IqPj{4KDpCxfg6Xrpqj|!m$D*xTnQF}#Ym=zT95B_Ue_Znrkuq6I`cvJxgf(fOz6FaQ5cb|Aoksx{G#E7{tZ2!k;QXWQOmq)p`)>3zjrzLiYy7jmi_84WsmxhH@U^cR+6kWXb1xY9Md_}QT*m!4b~>^c!nU~cSja5}2S!A9l|^h-eB8rN=&>Wa)LnW%1^G>S<i_jsk*DuoICIbAEHWpCn7Grz=%1c+W{)!O8Xzz@m<T`#SVYtts8C=^h58f<^m!he#ZWDjQuj%nv={X$hy=t*WOh;GK~*g_FUx({r1E-VH4ORPct_NEK<=J@*S6F`pLw+5OU>3>AzCrgv*PYH9c;eEGFdI5VdECsiFiURuY3G>(vJv?wUWs34wtjghji=;)BXld$;_~lm+#`5U*uyyCbj$CsV!YG&~ywad;KsJUB&q3voi$+p|4aQ9zR>$_nM&n&!_flZ8*Ww`K*BJrqpY=>HPa&PEk~TFQrt|ZT+>*@NhR<{P|paodJSk6+O<3w@q8$6^wRn>UVpLQ>c`CZZ)6)gCGD542MOe0@7qMmH`Bz;s+Gr$`(zLWVWak%|hA$0|WpAfB*y}00CAGc+i)H66DH_0M9SDjFFMS82dKS8l7C^0L_l69-1_ymxJlOKDQKx(G$-M@oVH*(;~Q^A|B~ew%wwU9mNpy`3ZgwJ}yMO=~?+G<k@>caSV|l$t(Z_N-~>AWI@?7_k<)tpYUb{!|X_B)(nLeB5)@)1_EQCvLdNREt8f7StTKkt(Ql%nU^+1A&jCR#|o>f3o8=`8<o-L0~Qrb!ueXc#NgU7SAW`~#%(oBa2n0NCTdx4^;=d!rcy8SH=W=_l~dp)R3Q-=1qAu1XMB8HfTYR%LyQR1K;BANGhqx^y?!pZM7+2j-v1mfK9;`q<AX;G`*oQF3n?nFlS{v~MC#uSVrp*?E2zD@tT04%HqU`3c6(;Yg%RrciMwnwvMt4(-V12*Oh!tlZXpET*mvWfjMWuY37q&hS6~mo8M>VV`|}HPLT}2i`p?y6HH6#tb-Oa9eXGOZ4D;n-P0!c_Ody3XQ-8m9R;VC8;Dj=sG#`)$nW;$d7Nx{iS^G)OMNhW?bwVwi+l{Jt)Z~9chr<;l;%kbeMBsfQ9jrJu4f(C_N)KrK9bh`}yFwd`rLdpRuOMOt5NxCuy*@+g!Xh%2?2TVo0Es8+_klQ{J$AkA&bzEuplTsab5u7<9U4ana*g(ivZ9gkwnC25g-?4YFfonF<t)EeGnhyil%JQktgAqkh{~;@L(Yiog{-h{d95L6l1rKp?W$$P?+`K6V0F_&NGP3~*(+qjg)}KC@)5eFK8B3HEFJA80DYmpu@222Z$K-9Ft1}3Fx)%KQ4MLMzJ+cBR=fc-WzIhu_STfaDaK%yRa==)K?DP`&R&KALnFy!`~M0asf#k{0q^uDt~XZZzUJKGbHmZWfS@10EYbf!c2`ii6r#bsjsdO`frv%3MfCMfT=}(wDF%o^4e*%z#RlFZh2}ohtdW4QH>_T`!RWA+av=Zcw!hZS(;#*vHswn*<1nG;ut8-(Qo)Wu0R=8!Mn!=0OG>tSSz`f@JKM@*4c&_Off<;#1oTbay2XyG4(T$S0$m98-|<&-O4cBVDTg@bPy)#ynldkXf~9QhRPKp#t7JyY2sv^$h5NDmO00GD)r6x(S-UesfW4-#av<8O7}aC5aJ*~9jK9b~w>R(ytujxq1;=fO#q4#^Ckp{K*D46~VVBNc{(%Ds=dAqeANZQ-($^B)o0d$vb>v)>gE*6}8td5Ij1xjoJlSymq@$AhkN)Z%fJ3{k#EbHFyF%BlNnJIc!wY`r$XUZfY~TzoHL#=GJQfVLytEPuZ9m#}RiYK6Phoc&WbnvdlrZ}}xb{0}$xYtZK-w%2b0y@l3?}>t4sQOYmA9*xG}2dqledi;RyQ`y$Z=8+0L)eOIHMVA3Y+i{@`YSrz<OV6nkyw`v6Ne+u-8D;xT%hRWgMly!zy&$bf0<AZV~ct(Lh02xENo%5%I{<Ex>0hx0*mLcCZ(jRtnRNd}&Rj!H)8cshNFQCPRHG;rdbFHJqLpZM!LHf1~?9>m)!sI9v4LJQdB?u&L_y_96#rla4kqcsc!=H+3$ok&X+nsx-F-g;T>YOu`Y}9xP<mCh~S*bc@SA3e|{5W2K5gBUE6}R#?G~nc>w4%X8^xMeA$cofD*b{9^4qa8&XML$P6oJO}y5&77MpqGv*H$buAz3>{>w6Vn5m!?~zX&Z5K~pOoD!wp?YU$RiU_rFbBR*+-yv3FDwzt;X6rw;FS%mDZ)L^D3V9zx%fPQxiKPm(o{W@E(kS{i+nX645GjKn@k#9QrcKUI`p4uYvZ^lv7rhf^{aP94pMGB1m72jg{{bW_F^?u2OaUN*4*>g1%|P@naNf4wBjmBA^K8aNn+ZAd6c`<>GwAbqdwh3xF&)ri5GJg@aqA$`jjT{pQ|6epX1p+F<|9bX8Og=U;&o4ILxzwAGuQ?QVb>#J&*Tkcqkrc{pyBuV={mKeSeX{%(_AIf3!=*1B@8jFSoEQr1lhr1-{~gn!!%6zG&!z2g^7ve#@6P3F6n$ptSqd&}QWKUO2l(dK8+|BF)tV7mluRf7$qfvTt=rS8mzUYY%yOQ`^rKOH-w7=RmtuAj`PL_|)3ZBzL^!l-9Xf6j=3Oq{RJN!W~L_JEM{<&zOLD113frZ@3hhQM_;&i3S~U8kZ@+@>r9Sz9weXH|9I%>3IuuX-bwZ>;>SSvO;`Bpu6V<OfVC7cVX|X4+qd=dGYg0fGPgf~X3a0-AQH`UKP($jeVh*i)lr6!%mYD(Q6_FQMf7g^e2Y4HMZsc`DSEB85I|zET|AALZIj43Q+|lzh_~#AqMpT``CQuD6=J`X!JYc4BnG-{sNf8l={SW=+cOcqCyz`15uog>tMnyL!b+Cs9X}vkboi)}~WJ;ib)(p+?TC4O96Eo?*RN%vT;b6l}R7xFUlrBss}2T7*T;)fNrUB+y652GvVto!*(HraT9>i+48R4u@nRv(3*O;p{?ca)NZ`%D6t@VW*ryThvdSf4uTGLCjoGmiJq2-#eI&-@kSf{@TokS_nk8>)S5kqw4C80>fHShTS$Q+>nb=SuLR5VEgk#kNBMfU12ObMy{Nj{{-Bz2DXer!^xtq0i`7Ijd&z!NJLfY$uec{hp4y50v`SZ!>K2)f)zjh%H<=*CeHU!S);d&Q4=?J63JO;moT&YXow;qiO0+>!yovSw(?ZVO|MEU5^mF;@-adT$<H)OMZZ>25v#Aozly6wOqGTwa1KGAaoXxW!4mi$k=U$Q`l0z67|Mb3W4wPtcXOO&51TKS7y##r=XOJ8VW8wnmg(ClT>MPlazq5F9V8mW>-`G(>9&v~Lt)dyPhu&Uis$|ge%3h&w6X-o3OBrV(<z_r%A107JW8b!RPMGI5A&m--E9rZn4DsDBDL7HB`R`QO5@5EY8#oLl>c;o>x&s@GcB90JN5c9b4utcQ!Dg_)SmmxvD*8pal9GA;ECNgk&H>CcIrY#%<@i?lXRu*51-jr5)Kr(J?JN41Qow}?ln{D0mt1>NLoaU{S7ZAh~!tC7Bhg8*78*#3)yP;Ebfp|9P@O|EBio+%!wNJNGtmEtpiy`$_qAVt%l-mdTO!0D?fpFIUH5QvEeNwxsNNF@SXXZqJ|>~$jb@**-vDbmrTQDaL+sODH0@L*?TDMJ#B^paK3L&m?_852H5_=-K<ijTh9PhcI4fuotE>ak~OLCG?mZjk+K(}@a&7kOOlWr585=0Y4qP~mei4tGB5QVbjztQPdjgq@U~WOGs23|-DdGq_g^MS%XMw-`zXv(B)z-+W_LA82RF|YTm^biQ)t*U+nc|ry-M<Aku)fHb#XyL<`i3k{D8D+f92)Fbti)4a#jIi$j6inrLKat0n&qHL0*w|vDCm$LQ<>zoGMZWG?SBj#`}aMA<4<&&V@zML|^zPa2y-NFnkO!iXgo@(W|7n;PoVow_k8}nHy>seM@~7b2{dvYT<L>L&I=B6q61F9qjQ{MP?ja?;Xm~6a!-5>&E+|p;5E{ajAghzc}Zvi*&6MuYqy2_~xZ^M>}8h7<jL#<}++Zon(53e?n7qVo*sN@7(JknjwY^q^l}#vo3nqt4Dm-+K8;B@u4F5BGP{FZsW#q7!o7Ex}~u|Q>25~@$E1iNcgs)UWKio=%MLfC$jJK;et+3g^+LRkLs6Vkk;F*L%XT!Uo|pF6ZWPtwXoRAR4hqM>k`2W^%44oW{^cMkqs3Z-BNbvMp~mFeWiXek~G|M(6iM`Zs-E>x8=-hf@TMzHMkT=0bKLRHg%x2dvh2o9gqLuyVv<=BKea4>wyQ#ompq=OZq|?U6P5~oUKw^lhFR+=`4={YQ2m5z#RneF3zdXVLutCk1&b&wLJ+0$Qx4@KpdP-u!ZNClFcz{2O(LX($B*&7~dwzb{7e~yd=!njSn9Vj_GtPH<D&-LT+4U!1w}?{C&R}z%^NYI7yV4BZiwuMLtynEcf7Or8);FR(1#<^vUnDqZkqBx5(SOje|tn?4+<Fsm>K<2o}{Uq}$GotdooJuAI?o+3|IBS{APB2^dFU6Bj1rDYaTYipp@6Xgn_x2<60~fDQzv71^m1kRn5ltaggd85;=;?N{Q_{bpa7=yS3?xa9zv`<h_BaR2dA=L31W-%R2|9yi!vBh)Zk7an@iCIdbH5`|)Fcd=2%9=T3XAaa0W`7PinU;6szd-E)9sRD%wS4?sOz@8JfSjrcv5~H8V&L*r(`e!w<PG!ApL}#;h-|y(q%J7~KJnC%(Qp)*uPqhdSPG#=5C##dA^?n;_7~>^R@hC^$TXt!9+1V3=8)a%4>EKBClV76kVChlLVdLX1<Z42>Rbd2>k2Oq9S@5mWhESt)O)H;Q>0C_^LHtLC4|4HUN9V$Nn-vr=Vk|bhS7!)3gA8qR#|GFinnLzjwcyQkZLNMhq1n76Rfj##=iQncl;x0^olry&4H$3H(|ufoIDDv01%cl<Xe^qW_Yf5Gsi4<-@3oL+*t^)8V22haCyERo-*qYlXns(5xm~|UfKcPyu!+TYh-g0~P3%o2?(uz70drU>KHm7kIt>=mn1&^2^lmVCaj?I*E?BXnHJv(l2RIKy|K!Fgx+uv$Kj~B2Zbz7?ZE6#EoRh~&iU6jS*VA$<f`bJq0)^X#X1Rx64MJfaS0VVnh%HPSRKgH6#*SIgZ1dTvHMSr3<UK;f#r!UHYuDZiQ9S3P>n+jILg!@q$<a6hFfC@PlRI~vCv+bQ1|Urm+&X_1h}4jV?Z-04BP$a;=pGUZO5Wlk3NC|SJf79ywIBhAgQ;GXNgLJl8*0dHPrdX7o{I)EYP)>pZpMcQ2x0PgX=`*2oywrzOX-;;ot8@7CTmKR>lK*VZ~sB5VMZNGm{xf6bOZrVo^1_KB=Z`7d^67YS5Saq5_|K*um*@<v!Hb#X)L8oT+*Co7+(}i`Ef;dw=UJ6o)W;rtN`%G&Zkj}Fo{bDB}l;AM?6*k&M`7jLFEgOBMuq2;I^c(?@kadlVi(0#td}Nw4w&sMaNw#|E$BM5dGNY8Xn<hal@0QsFtI`nwCk?EbqhLi;4?l`ivf`N&JS|wr0rsrwgAdP3jlD%Dsxgi`H<=N`Gbh6zMY~5iv~JXZ5GS!a0QEw4+!-&=?V*jSmr`Fyv~iq$h-88-?Ox)hS&3iV4Lrn!e_EB;eRTyS&tnFpH`fiTP)(maC3>1tTZDR+Tk<Hua_4b;%lvcNu`4P(-WLXu~R7%Yu!X)lDnC*!THA{paJ8;K&nEqeTq_*~f5omxUxw{?<_u!I~P@riz)9i!-M7hlrk@GAW~gw8L<L;A0a6NrJsBz2bZRlstmXI#gtjaQ^PXFuuSK$+mu_r;-39Y0WXB;M96sIjPt65~t0;xmE`-RVYeeL4_CSQW&~{R_30nVX~11-h!$cjD&N$hqB0i+&fC)!120CziItF;-IdR{<gR>q~x1+TC>XSbJfHD^-%c{W+M=c_;hbLPYAHRz3w_aSt<HXh%fhPuj6o)gy~0WuMxxufTp2DwZZ=x5zmQGVL`8JRxta!NOGP<TS=s<$%9E?=qOjh4bD9w%-QvJVjlwR5dgXmX4PI#8(!P8A$=QK9~)8{_H+v=qcv}6b+!P{@yUsL*GLS#H=o4PDQY*@h?Ey0K=zBIH)FV!y=rf*3Qd!RFYuLHUe_17rH+ef_d-LtwG>lk|Iv0+9IR4Zxi^$WwUYn<+uu1!RTu<sG&x8%#;p&*Q;dy!ItBbqN+rvNgaF%mkr90VEU(Ln5!;pH_>C3h8=T(yB;L?{L@2-4cS+s<gY9<@MpyCQKRFaN0MJQ9?dUiSBUh+^8epVXW)wgvi5|04L&|U$Fd}Y2Aw*7={?%J_07IEoiM=XGQM<}RdEV%ehx}NrD>0AQyUAfd!uFazP938MxM28){(PQoy5}_cHd~>7S#341EKwW7IGj;nIG%}{4A8#M9eNo?A}dhV#x&UQlx9?-)gWqUASz?S-9>zLy@MoCm;ko4`Bby>kGf&>_@MkyPoiO!4fYC@15%_o94dqN*0Uo)I0rKIySq>#4POm6Btg*Dx(>1{7<z&?JAG-fSgU&w`qjX!qLO&>=yYtzR$1sW!^Rz3-`Qx!sC021*Yp1{=c|~+?8}%H%|{YlShDbp^a@tbwVX>PNq*3u6uOk)^xDOne;^`G{D2tZQN{J4po?a+M}o_3=e)r)wMm%6&e)od`PHKOS%$aK_;Y`HkE7()hTe+~err+vTr3DvGqM!|H^>puVsi&0(_uu{AeQ+u0JYILWZ9gvu^1kPbAzvqI<Kol6XvF25&o4Ls@uafiuqV@*SdUkx_t*<pZ%q;c+05cXF;a85#C2Tfs|VsX>Vy>hPe9Z3v;2!B=@|_1agX*f#H~1j0WfqNPKr2vE=ABt!O-J-;xx;?4@k#{#z&-VY$E6866#fXpP;Lqe&gZmRGkri`JZxE!7xqPKEG=Q@ia4tp2X<bOdU(iO&h1TwYpK-+2t^P#G^Xxa^yZQOhIv&^L3+xZHS165YH5hq!ywI!YhT-%t~3(={<?X$M1wwNN5y?J)?5>{x|9Aq%7CT>%Yl<XE{t?9HTkZrJ<VN#Z5BA~}F_sU^7wKw3j>lTvgxf2bSYxn(!^b?^CGfEp0gogmc<4Cp^7?6^XT@(z=-;9CNZ4gW~6bdC)&l6};f@;Za3wHzpm0|}YzT@72{HJ5qz$Veq=(a@ebu)g5R4@g+53xr0QoZA2thOq=kd=V$P4DtPmyBuXbQRrby6<#i_@0ZEt9m4*?0QYYPt_r6p8O7$dT7}j_FlhmjhIb+;kb~X?vPIh}QRdS<s&hu$QWeIsd9t;PUWL7vA};kTVMW0oBYiLUco!0w5J%op`o>w(>nk&Ls#5xJjtB-~G=f@_Nl*V?E%l!IOb83z>6Tx0FDx(u@0!CsFM(i59~?bri$K2Zg>jePxx0#|iFq1)KuTu9w*+)RXqUVR=X+I|4^-#>9fGTSX-etNoBRV~xAwG6sA^{Pe&Y<H^<PG7=AbRD5$JjsN!kPjiXW6IVp=XZDLP2s$Iwt&X**%>ust|`4Eb~!WR_!8a$5M$4OyHH$h=LLbqDjJ{HfGCPC`R0#rMWarT-CLN^>s%I(sXlF64hzeL&|&M@`^@u%+!>`uI{^@6Z!huuJdrS_AVqHZOY?Y2%gd3$geCxGr6?LFu#*iei-s?(QqL<w%$Alm<GNZ<1F*u8sHVWbm%-oRR~VRJG|Ics?um4Lk&KQfB`b(Di$CT?3&Jt#B;Eg8R6IZY+uRsf;By2f10Y8eJcew3F*g@tF^4x@1&3jT3??NbrKR&5SrEVdNd_pmxgvM?VgW(colQ5-i_2F1sUvj;hfQMrsZuo0-+SND8%-jBtkQ(eU)-Ymwuf3?DCZ<}0osO?bmYv**tHj%S7066aVBB7i}EE$D(!#v*)5=e%wz#cHD^SK2_a>lyh~CtlrY^B-3aZgKZTE}^X0(n`daS}l#inL3;$66)2xQSX)^0mJ_VlL$bz+k|k%oZE1j$(~kV*tj{G1=X*NFnNK7q~p_EOnlg2yXs7tCJuM>@qK~PccFU++9;7YM=m+?gmy3I;XL4H4AYb7sd5xm<jPjbGk5u7)E|i`<V~zlZg=oQ(u7#36eU1^Z&vM+wfKyi2pm^x9q2|>3V@|YfVJHoB&h4|_lX%~K2POMluJJ~fIsqm<q5ep4T}?$xe{B8q!V7UqXmr^OA&Z@5;1gVKU>&=Qj4`az(8fFo5<#pkZ*!FRMM<%B<r$Hy+bj;9eJpzZWKaUt{0Q&EY!~{OVRAi*Tje!?Ds|<G7fBZX+=8`p~0T%E5)~>Ez`enexPUu-Tx+`D7to&^rL6R*v+7nBwzW<bZoCIfq&Gi2=7?{zdOWv6H$NTQd1INKqDVL9WJf21Ela$ydNx#cAF0kFh9E+@lq+`JCu}0R_>==&Tf?8+gs5hucC)Z`G6RTa`Zag#I(-)FN;t1%R$G-vVQLyms4i_u{TnXj4R($k0rmVQNe11-Qc9szUO}w$Y&8xWW$AfS@{Madl`Af<!QqY`LGOL55X*H>@$f}g6w5lPjP)6q8pY9e_P&~8>M*ss7y%sDn60z4U{g>$_Ar0aIC+YbFu@8fD@5*6jACpKyKr^hvaku;sXiEQ<|%He56l-!5?}+F-y5{xHAGVFlPJZD_96Zw*b3d4!uN|x{S}&0YSxeS=qL{PGTuv@6~+Sm&i4z*<0q+95946?Zv;e{~}%-wt+f-Uk30Pqk1hv4Jni*NiD%g&{ZbA0}BfJO%L*3cCOoJY{C#`{Jw+P12MQow#~rcYTRYrwH}UKCKx@E&{F@*3{9FbZ+yP15*et7{##bNceh1TQjnUZFI;9}0wS6R$=med@5d(U2zdd0@hC#vc=48=^`_SYEejm#0VebrX4t!1i;s~m`z5e8J!=|61z&7j8|>!E%0^dLYL1MR$tsI)$ELr$<Rub>t@<|Z!Ez#Bx2G-a)SDUO#n^(Z0=QG_Y5Q)!;>mJlNy_aITh|ZjpI4`2ov}7L@+24Pl!;W?{Ue7$uME^>sshfi`(GH_=R_R1K0RqR@`B3`w&~4eKJ_fq(N`HS6Hk|^9)<@J-^%4irdh`KILy0oI}ZUeHOF0_;hP_2BRhz*(21#-4Ac_308pSI2hzjTNFo~?mfA4`st0-lPa(DV81+mzV<0`Yc*bRnK9`{!Wvj7vX;XzET#>P`%HNOYPv&h5kAcz_{zm7XT2<fEFNcpj0E^OYmGVwm?1ZQzf&wmU|4*}^lt^6{*6K}3gnJ>pTWLtCmit*hoWj5PB#tSO?rvQZViv-}2bWzu(b+OO3qcBb!RUB7L#)+wCwTdyZ~+{_0F*B4rU4n@k`AqUWn^2Rvf#VjLi7Q(40V|A;@6Oq8n0Wz-2?RJ!^{f2vY3~pj3^2oX@OoN3i{fPh~ZY)cvNhZtQlwmfiuzRtRRqPrfr^COY<Z*$1)KXrE)w*mLh$5`-3{-=s=B00LUr8cF~f_eX@%TCX<D{O(okl&YJ6lZXE>?Sr(gA4Y7<+(y|leq_LZnv6BhOR=inRjMud56OmNz6LPM9&@MHL;G>lYBUNJs)$|qkQST@=TXE{)=<h@5RrW)_B4w2&Go}8J6k@L6jtCrfBnB39_%OD)TN`u8d^?Swg+P>@8@mRPsbnx-#g47j<K|BeT@%biA0&Nl?$FE-@mFh8!MZ9Vtfudok8<G5sSVk>RtI4%ZdBRB?I$^@{XFmBSv-LefTUgwOqhbBIxcA{li`f;oVg?7wej`BG#(%R{R8zz>i&r77E>zgkYOb#qbV2lX&rZi1ke}yALgV5ZpB%0#I`};DTdONC^C_-sdcSZYuyf&Jy0jOO~=bSjtTA|LMxg``G{H=OFm4U0fQ(IpGi8DffO*h_AHwN2|T*mV!4F5B^e6ENkUHb`Y=k=r^%{;W|-Q!be-XBnl1eyy?L;+phxC^<n57wjCj^;mbL!4NslGh&S_a?naFp-P$wXNZfvxdWrs=l(~}6_LLGjtIb#zbs+p%`mO$$xTPLGfl^dg|a-AVJXJghyoi2S4d8yL=Z~x%)nQC10XL=~hDReF+zamU0GE3<F^ZF<A^~pwFAkt8w`JGzjGyx~u)dk3fvhFjG;=xEa@66_&ZliQ#yKFUgoH^E4KYtQTtkc!R%P_3mrB#|M<&1u`3ckyx_3iE2#De*dPxTcjuuk*1wTk9D%oo*0(9<(o>O;PmcVZKJfrfErFG|iDkMn#p6O1x0W=8fI7zH+xr4K*VbHDMEDLcRMFc&K};?xetq#)Rup&MordcVvwz-kmI(fb4wo*qi*#$fHG<ygQW2usZ_XWBRB7TkuAG>;w3z=U?0>ob<*KJsdXUu6%iTWS*Qi}AO}>G_js-2ChW|44R9El@TG>srK40KyM5CSX|yFdXh5?D?#0!gm`P>dL|^hNMY+KwHWrQ%WTy!;4M_(aHgy87Xc{sRejBC<p_*l1O49iEzH#GqXdUn|-s{^-&sK_bd-d)X3%Z1p`(8Nf0m~01^-SGMxgTsiv_V3WWFMZ|yFoDu05SUB!aDye2s{Do4m~$UMi(xo=9A%AZlTr?gEe-x4pcjK6uD*_Ss_?9PXkwU3XT{nf9#{gS<B?bCyAy7nlxiq2gyF4#-?bh~naaom0vCVxoQ(qt}wi&Q3>gO{wbW=4$xQV;|P1j3LcO0qDliIC+3U3&bzd)POxg6O+iy#r~$ri-O886Q|A1Q!IJDPHzmp0WMJRSEzXRspC@H8{U>YTraqZp;*8_K#pOyfX$fX)e{Ldak}mCvLAYmaEcE)G|Dqq{oZlY3wo{#K}Yov}t<r6pAXZD0$EOTP)bnR+xkNJTcW@YOupVij<~HJ^;g6z?s0L+rY?TkxUlDwYj5;^~L{sV78Q|Z8mt6Vs+zC7Fq~Wnago+m2lhO59>xQ2$jw}Oaod=`7uZM46Xzx#FP~&8a&J~CLVjU0{v0YF?}}`dv&3#49Ws3u90w?4n~BSu4>IfB$e#e7*N55fILAW;;aZj?f#ApFjBp0?yiY&hu=Kh?7Oj+@&{VVHE_xZFEjrb3~lxZFK+(ZhENY+jnxYvlcxb>n!o|%h<6#8-8zAne)MkXqcvC$4qr>~EyL<%4Eb&*j9%IL`3AQG3YEW>joqvLHdUo$=9NDfb*#$BYSpYeHH{DIg+>`4(u4JqoWg&o5+6~_iuNX7q0k&+q^@4_%Nrp%j9^I|;;ht|f|$Md@sblTksb2^y9P=;oYhCM!~~%he`UjE9Ic23q$>S;qoTue!hT@N!cr?hpfA}e?N9h_#w&{t*U%LQ#8~I}_o2JtjwQ)!?}ZG$*$jHkyrN_+@#MkCs^iAf<R7A1)RhM|h7cx5#Wh}Ra3=?=YiIOT#w^gK{*jcB^YaqvTJn@quwkE0i>?1~OlXNB+bQD?0xP`)F0qdI0=)xXMSvd6&Uy-dNGeU3<ARK-pvg6HaU+B&ch_A`qA=Il>Dz*ey{!BXLAig4`Sc(CNnI585h8ep-8{teo#dkkyMToP4xH2(Ku`L%)$sP=%s~gi4XFyzTJgaOl&Egowe-?m^Na6Y%^IhM@C9`+FzT@i;_(Nlc_r<cAXa-V7@LW~pgt>YhZF+A5Q}0CIaAdoZh#;99}~tV_|y@>wpfQFd#2*u`1stTE9dKUyBK*q>Nxbz?ya*6v+69y#h|!*7E3Y6Vuex*k#U?k?WQE}*q{;lE-l`ad7QmZiy|U;5NNYA4#H-Q)R1ExY(P+d7OU~IVe_T$&Mp<A;s*GjQ!F)%jZ3|g&VtqRbD`enF>&{JcMS-E-H29!YF`8tt8ae*<qs^AW$j0zneSRlqQ;=tOcwLUn!iZApd)klcQLCk*ff4CTnQ1f>0Go&Jnzj&%=Emr93Z<)30435y6pGj60?&BiY5y&!LW4#iP4TJfzuT{YF+l@EL4bZ<rMoi`?66TdlX7bHd7|fVV+hYRi;)=<SHvBh|lPKPR1cr)T?Jq_6~*Hb7z#WSinY!-!14>G>2nNnO*CYsqI6P|G9|_eyWj!*bJaQC9$=0=5-myH6sG)Ghq4|J=6r>cX>AvU8=)I`rsk@YIIur=TZze1PGSHW^<X}S=OgSTBcS>zPuX&2kx}0;)R?pY(Q*a;EYPCU*(s^6M1zJhoSpI1;Ui|lHC+mZb-){LX(7g{@ckFYkJ<fULEz1xP>J%Pdtnl9zxO3{T0jc!<%jwKy7Pcvfc%qKZx}odX&Vel;N^^)>470Te411kY!Wq!a7fl85#4)&enMf!14>3tZbu@QiY(kXPd4T5~eCh0rPT<>O<&>TJ0d$4zv$8QR^kNxq*)U$R)Fi4C?Lgm@9E;4FRYI;09}@;ZN@;$*O?u;s#8hEkrqnn`d>yrxXt#I0j!vU1*$~0B4AJg6v4Ciw?ku@%(|XP0h+xTvOJY>&LPy!zAX$GAoi<{!Z%gVvt2B(-t-V(cE;?#Y5tvrEo7mvHEMZD6BeyNbYhZ&)sQGK5HPixPKxG)7~tvSfQ%1Ang%WC58*U0o&UR=>>G3K$Xk{+yWMloB0_7n_hlTN1%n)CL-WX_$7P+oKSsoRG%=QU(E0VWw)i>;*;3)_NeUg`>sI*>G2vx9Iq>w@oa^1L>ekQ$)AM%xLP6IbHdcKPT6VUjfCFQp(eO|e~#O0nvd6tj|Z8U>)|!D4q%#Rl9~86#W$3AmiEX9B%;yguCs{Jko6BtW;ic`kcUb#k8_%buksx&0r5~tT`LJJt5OJ7-8T@U;d;#{WD|u6Sci@eOk7aNXrF`tcE?Y-#XIF)p_kB1jg0{piEvMlmClfex~|-D3sTH?_JIhN49B}9bpu4TPkvRH3PPp1nXARz)OZox>lKI`x^R|ON&BBmhq1;us)UK6Q+*=?2i1{;V1L@>|Cl2Q0TB|+-X<*l0C`QgGiGsES4XM6NNBWB7pg^{Y-Aie)F+GOFS~;-?dREN0!3fqS0ENz0#a6Z3H?h-R#K0!2?Bdfo=LKvvK9d=(=;Hw;yzfy1#d%sAJlmWsGSQw4<`uUhseD~8nY|_w{-R^=#cdC(0%dQa8;Y<hL|{cjlM^~{Uu`t>Vl;3e_JWCSR(Dgf8A0?La>p<dL8jX_sR4H-VM~0(qY*3+8)A$u492r0?RA$$kV!B<BBX-v38X+s^f*3w(zEh2n3d}GCGru%|;k)a)m`e05hoiBluzpp%D;}_j6E~8KS$Mh_slHUyHYzT^Trt!3E*lku)<b4Lsxs@a?F?Lop=04f`Wo(jb4VpU)8)Zd~Ah^;Z;yt;-7z%@#^8re*+Iz*UFwI|I{8d;@U5FDYF9N347P4^7^73R?sug3rHcY<-x=U{1|1FYicbFOvJ&+$4<+E6fLxKPIcHiTnxV=G8hS>{Acfh9)3+Z`VXKV*+3jij9X2+$<0yX7SzsY0>P~mab(V#*)+&m%t~JYE<&0uWlCeXtfvhRsn%Gc=m?>>ETA!w1=m|4k57r=VaHlR2|0*^U-ZTfPvCv#5WkX{BJCa?+7r@GU4R)6K7u671{kIT^^gr?GfrG=HKPHkZJbFJtM9W_wGi#9_wYVpf`@;d#-D0$It>iFBE(m*F`29ajn&W!MmL7&33x%7S6mO-)d{(tG-QOE}#2I^#RUKRwpS6VvNcI8qTC8N8oa}IWWvH!yGLeRmo-z5s{Ym|75-Zh}eMF3YU-_jkg+)+K8-Qs49Imc=F|<iSZD1@FsVXNv6yul%!FAD8LwF^cXJ$S^_izHv;TY5u?Sf{aiL{R6g<1UEOMi(YupAghX4BDb{(*-T3yml&_hiBbfA#BGeW+nlOa%#fALw$9;V;ib8>WJTm=QEZl{8AAKVne=6J3CxV=<aP6YS%c_TZsE`oFbUU3V@}9^u5h1eie0h6DPrqcb^$&S@yw7nO@}fDZ&D3lzB=>+WmM&jJ*N~VRzj~fz8sKQa!{gFva`E28@~^p>n<@R}f$Lm!L=<?t9BDQgs%ev&Gg1@X1cBbBBea9FqK>JmS|ST==0UgLn_}#6I6N&CykHcpc|Pqp79t{(elV&}m#y8UW(a3iA{r6sZ(5J%h1&L`ie_HhZd~b56z>^rl$sr8&E}ksims|ro;Gz)dKM2lHA>%u8ZV6$*u1Dzalo!PxO*F&CgpjVCsou*ndn{iqH&>#@p%^-&NkA#xPYjB&o@u54h_X|O&t?PrELSf2ReCNai)SeI?alE*R|nnlcSs@O`R7U+|#t|@?wQEHD;P>${vtbWgd_RG{DHjvztD+5KgB_MMOkAuC2R7xH?nfY)Iy2zDH3V4beGCMj{u2t%6Ou5zo4=N{=snTGqia#?8lZ9EOuZA|2;}v7k9YAPvalyWCS_Yoyq98D;lw)OFsEor0$&Q5~78jCO%5Hq}kZGDYT8^~}AH=E<8d&}^pkJRnFXw7`Kx!W2D_np~NTrWt+FMTd%NVn{qfiBT86=#WY}5@}?fY&eaC3XLZO1_C7?JgOypJIsXeXNPxGD41yx07gS`CYX{B%h4gHA*p$UDCG+QE}{Dd^!`0vR@69@I*4G0h7WqzivtB5A3bir#`t$%+0o<_<Ji4W+aph#4=ksKdkvzgR^;RT>O<CCl@X*XN=st0J<e&OJcim04bZ$-5KWBEuA$I2X}0xuZ=2knt4{i&TPU!>v33s+Qc)`1y(8q;9C}x>EABHNv!dDcdw}T$)2>I^y^{iV<+_wn32o8$^5kQB6ZQH#W2Ra@$2#_I;lbq18XaTrj!*KtYU>uYmFq}Z=QO1JruiOaT_c`X{FMM6R-RO@B<Z5Gt%VOe0Bcsv+7*qGyM2&VZhtO*Vci7{U`t2Vw@OO*c}GvT_0um+8yK&|+KEAnp|+1ikU^d-=?KxF6d6*OE=mlN1X}WPB;#bmy=$S9jZM!Cr)9^UuI2rygv}su^h38Yc}Pmk{twxYH&&#+gx(voPu5{r9;*@x)CL`NxNevnS5xKFT{WdDQEjf?bV*E`Eil5DZCTVojL4D9#^pB+?hd&-SjfHZqg5ZRQ+d*oGMx8&XFk+s#1uj^wQK_g7a~0>#7&*1IZYGQNK`|Zh|hJ|)9HgkrA(scdmL2-byC-LUDrh+4Z%*kQ|=}RvPymky}NnQxy0@)^w+oC*h=}pTl7Ilag@bid*x}##|Xw;LavtT)vJDeleAc$6O_lkJ5VR}YnC1!maH12(&v4j&h*=+DhcCNop>E*$Q@_ZPCcsRndMg~@1-Tqk`t7TA_~A?HKE?zSbV7g%ia34%%Y-;N;ws%f($&4MO`K*+P6fH+FXdpvTf_h2P+w0Y)fKndEV=iuRfvg$kQc?6Oo?GNiw;RQJKWS6){o9k%cr`HZ3r3RblirZAz2})Um*Hq?3yPX-_ybO$$X*Bx%y6-3Xl^>oi5uG#BI7kU|$X21VLp^?d^{57H$FZj29aTCwToz&xl+X;+cb(Ki=s>OvE(#`piiU`HVUOmjOVWQFADAAL`>Tu?@j=i-1N8tSsEV)4(*#X1$Acb%dWwJ{V^n4&3-@Tv))a)ly24=x@X3y?}<#^(kCnGlCa(F=iC`QGPA*#aDxjnC4e&vL>U#?AfX^48mn|9(BTJh$z2?B`JSx`ez?JGL&rmXy`1sgU}$*_8+l6dDaJBB=Fs4Mm|bnJj$f=79SzHOLmm_WiwgL+v6oFB*$CY$;(#rwnJ3=}hlFXDIaA8d<5&o2`jj7`NkE-ljVw1TppB#>%jm8U2(D3+5+X+m(NR&zcwS42xJ{GCoRN8pV22i`2Ja{Vc5e)`o#9H}$x0@)U<}nsm~rsWDAy`$?AFK5{h{O;7<0?GJlZ&>BAKYh=w}>egmyrI7p~lqBy<4ma7Y9c6_3GE!tim!x(fZQG{sv1oz=e(K7l+n*JZY`E<T0<-=yZ0D%=|0nJE{}k@-k++q*4Xsi+jQ83rj}!~tU;ijaL>6|n{cefcH$WgAQ|1&PY>=i&-mJ|W;^VYH;)g;Tyl>>Mn;mtjP_dDLGe#2<B|>=cW!GLyT&&l>dK9MXBCBtNNFesZciF10GNb)fV$T>qPsHGd@}Xe6SYHvF9e=;9N9nyDUKPtjRXmi<J9c#%FIE$wY2x+dP`I-2WW@=_WKNk(hz%1NBt&SO$SeTDL&$lvhMEqIX3-XQbmsD1s<Sif_>CP~)0$%*r3ci!#yPSki<xG5U(HX_ii}NWVloxbAP~JvRW)h?0|7O$p+N$Ej4(!x4NXESy#$F25+FhmW=f<m;jVDP?rvpfkG(8-nbJ^&OtKHTFlsz}zZD=%htXh;4~)h}ae!U>aVQ!gT&ICPlog~?BP9CrY`JRraID!e*l?9irbY;=h!}GCufc;6<o*OGMDGr;_z^h)Mh$p|*jQXOfwPbhKT2%h5~EHa0tx(oHA5gN2G7Dvh5muGVvMYUY7l}qc5w<Bw8QV-l`Q#XtuXmp<jZFZCM{S$gf1goxi3*{Obgi(_ZO2A!w7Le2@(c`^b))BxJ)1dZ2SBOunEv{Bp*7CjK~@xdz)UL*I86LLlJ}VA$K$Dy?WcW_HElX5H2Nm?B&d*U35B~i`LP(nIk15ett4KMt6S5aQ%X8y^WOA`&9`AVp{Qm5^C0FyejMeVvDM9-AxZk#wJ6OI^wk%Sr;8b8DAH>W=3c97_&YHEsoOix93%f!j1B<3fnfyHn$4rEs_<ou(^8O_c)5fs@?j^!f_f8DHNI}7}j`n9xAvIlT%fdxaq*0nKxp_5fv3milW#XO0`W^o|j6p7OJnPq}jLOgg`(5lP~}j7!pY2@n}364u@fqNPZ-th7*>Xh!+O!P=OR!VKf671}HGV0E`R>1{w&B&!Tv^Hwv|&WE<Lx!)QmMD7?1AEL)a+UPL@eeXcLga$L~$cp6UyNUIvE+l52KY4+au=5wCw5C*fQSq+zf117ajJkMoaKew5`r3AgC;#GBssV~=^cFZ(Sug91<I6V=n*rjKz8_5Xv<uolp8QMr*D(AukL8XkA{8x_g{5Bi+TOTx#bjqyEtVa`N(}96@<1PFVNimL6_MKOe6A<^T0Ib)4*+2gsnrko5+nE2fAnWT(c(>mLie?R<?U`4~yL@*miP7Sy0Gr<kZbZ!G>l<T74HpNu!$W<W;3k1^I&>MT4T(J+m#w{i>T`USjJ7DIL7owxqV4%0eg%jO18r~GE8TVG+D8Y@<42n`H!sXRt+{cdBZ31(-~5Po<BVQjnD!h;kgb)+-#fIO@}}{lXkK0_OxOt`M@A52mN4Tfu5<=Z111djN+#p$Ti>}zjFlU6Q5|irjnC_5hM+T6T_*k9%M9GArKwOVZ`{UzKbWP9>IeNy#VVShKxMPz_@3<$@2g8u1qhMz0oE8YUz^+sV=6mJk_sks^-GGj-0HCn*hWBf7%kN)K>a?-815#@nu=$VyZV(8+}IUTw|<+e&;YhVGvrtod<~1$0G`u(Il<m?AYv!jUabZuNWcx*G63<1#(ygN0bQ;M^vdwNI&&t)Y(zi_uiy351HiDJ90ug5HfkO{8|f<Rn%#}p@h~xPY@q>AVyvuFYfHjp2J|0FbHI5B$sDEvOGVTXq<IOWdwNZUaJz1Art|6wj?{h-NheXh#Z;<2a6zL={6tBlsxiCWH$|V^9$++1(ZK$5#8Y$s(8lrpH&t>8AQKaTqaI+E;}IZ|Xx2wt7=IqgZJL$@RSd&&F>zUhV9dDt6cnujV}2?;XA{T2r8uer5kv#oi$`)9bEui4W-j?IZ@0hr^B@U_3i@?olgzWRn_ND&t}fMu#wlb0x>$^%qx?d9GU3RqOj?L@SKzZ^UON|g_4?+GFiwj_ONmJ?F|gBYYKw)xNsz16aO(N>)HR-pqnNvR<<*lFzy9Gv3smx;)7EYVy;xL0+Sx{XtRz$hJcMvj9RTUxL@CirrDNF2`AJ^;a;(tZ0bMyyyiBL<zx98$P`$D?awHl9O=$7vLSzhD2fWF~d_)a<#aZ~^Uq`v-HSqAXwu#H09>5C_Ak*Tu<s^B1xuC%SL>U?o-=&iCw5}BeW<e%AUOm#%d`+(MDk_?EV@9VM@}hDTY~sD?{Hs@~YqYy&%B7Z@?cAvE)v>7U0xICC#2gx+W|cL>*@`q3?z{LcR0&_^5Kk8d;=8)7t)5i;K3iBTTIl%+*7bIu)ti{QkAwB=$!FTXQl)nZ`9!mSn+1H(;WU963kY~87s=|iM!QB|!36F5m@e1ah9x3(EJ8=cc-@dV83Fn@EQ)nzr7|_-1-*cXYxlwi&mUB|N#^Ohn9j}f@KMW&P$4PO#BTLEKMxJ`@U51>DpE+^76~BOi6KFT+$0=ciRZb!P|P;6&c?*dVho1_wSd8kg@*RziP7wqpi8nf&dH)WG}DWxP3kQGP%F1n&vda5J50U17DWwI@S}rBhmVgQu&_T%>`r|blAzIt)Poy9@v<%P!rB&^%wjRI*S!5*iSGgtDx|ky4;R)Dc!6tpa@hgltaqW3QO`L>{wHv>nNKmf%PJt2YIU|RoT!FEGIe%brjqcGTZ?wdI6%NE7hzB0NJ8aXBy>V~&1e?YXQ|D9<pM}`(th)1d(ZU+@=D_z!{1-vNNQFSf*Q%&)D%EM$;vf`8fQisuY<JsVbtr9YX7g<MF4@GPfv)>p)Sj@mw~>e)D_lm3V}HD>RQ0zjN8a3m|A%wa<R-JjfeygN(i_a!5PV6o41)Byku4@(l<t4Bb#-9Yy(%OjFuBe{8CzF3!QAc`ovM;)iHwhYnn-X9+U$=cHZ1Lp`F>?R-Dn*L}2g%8iX_9+ztZxJyU`G!mLRkhKo~=paN&A-gCOyjtg|G3Z3$Y8av8IznXejmtKTTU!_qaD{h#!eV=OZHQB>OFHQ+v*+?n_*aS~<C@r3NY|vNEa6ni6605GIz3Anq#n~70WLsLG-zluX5IOD-y@0{7Jh2$>dY~ipygb(;YlbKJYPf4hLFqYv;o#Js(%rEku<{Y1QQIQ`WMEj)KJNwUorZJof3qYIeysSYyrNbBGaCgP@~4>A%VVv5GkyS#lqwP6Z)FpR3n8FXEGDDODv+CxDXe1o!|@1P8e)!WH{~>|-$-uTT1&YaWfCgIh679z77>PK&RsM+4|Of0w9}2)=+r!EJSM2<7-o_O|0HN!V)KQAeV?*h$Gfw+LJSLN`D<o1T|t)QL@2)&zK(NZl?mDuTTg{u@=-HME+LX@%l+|Od#*(7L?(p(7>Y~`ixQw{QE5OOu&GgYfG9}l-(xas2%H^VM8t_P2t9g67o9TEqR$LFtCN9g4{c}laPF+^?s$g&X7M>48-+7CHZr2_2I&P%S<Jz>2ah4Uy+Wu8N4bIp^Fg%rL^%FMWqE$x1bhfvh_^l9UxBee`1S1lDIB6|f7Hhac>%{^>;x;PaHk%Eb^^;xbR&w`<iVv8Ah1kM`>~`0+On$J5qm;=NCRVF;{}LCY+TxhaGNslF(~b)I<XcXj|t}qadbr<65$mWc4bFWswnj)bU7;bC>#p}nUwS(E=%InYLvVyG7xsj%$n=3jt{6j5cfE(NehgbafO=ujRmnz?bc+zZ7iBDWxWD?Alvf$ibrpcfGZ+eYs{8r(ZeO|VncYN!OLWDHo{07fS;tIlebx&q&0ybwyi6iJERok^XLt@m|i2%`krUDlbUb#d7CK!#aR<2)xfi|%jCdE&J9kw2yPbQet#Pf=*N{5=Ji)P)aQkmGmf-2g<Wb!fkKlk1xg;84P^Lv5eZ$2p{%bHZ$U9ke5L~aZ@cocO(sb(BwD>W+yEtw<Y7<(6#{xurf$q3G|r1pya2%MSkBn9oh5>8!4*Pt7J%*F)!>q*#CBmBiD8h22$gf2|Kr6hij;04pzyqJm#s{yrz6q;9rW-$$kCcG0{LqdbDUm#(E{Jo_31lwyllesn`@8(NDuIMcm!ne4h8!ieqk%Od3kh|HV<l*d%c-tdF2jdINM5oPF>e=JUHl2#0~ey=&KuuO2i}`NJPhniNv*m%KtLm@eBih7OX{bPjYYyrz=Fa$z{|n&OKknpu}+d23a`J0D^Na%fW9Fd&7;U99O@pcw!pRHIi5P#?({+JWEpf3EoeeSUotd0t#o=I7Lar7!MCPpgZrpp_GyPUSQYBEq3oI;9{w}K4K)~E;qGHvS5=S!=n%))SS(ijxBc~Yd|Ar&_ye0GoqZQ_EvmBVlk(EVWZ=7b<KNUp-ltQTqVqGUvXS<3O5MhLssxdZMs*{{0hZk45fA$PP+dM){xW9J9Q~~OL}JpL4btrWx3X(#HdkBFlRACf|&CQQ*vkKE4Y<=dU)o%MF4dgWF3B90h5-ML}Dy^x<c&hW!deOr&s6J3<mB`ijKrf_bJ)L%!UKy*R0Im!u2)}6|;xpYVKdWaXoGP_&jKKSwj0p($$eU$=sp^hct+ZdYp3wUfK;2DbEhm%*<jx-ebVEkj<zXC2LvV@DX+bi%8FR^~I0IwwgcUuwnOoKCs{8LH806l1wif_zg-z=%QOV4aWJMiq`gLkW<-G3Q_(jggyYCmGRfgfgzn-5qMTggNMku5Ez}ikI&v3;B?5=&f3np3??F4)=j>?AoA6mMJR|&X4e}s{fpNv1-N!NZ+yn^v+zPD1d(n3qSHR8?_UG`0ky?W)(clCY^Ws%j#Q+hq(xRQ`@iA_T@i2iZOO%<sF98xC2Jqo(h$c1QUZG94_$1>@i&#S;*-$*`sNY$-{}>#DTCAuB3}fIecUP5(Gp6L><vo|NgGg;zz-0K^WYhQm79Y7jdgw@@{?>bAG<~Zl>j5v3<o&q1f#A69R{ZB(sLnE1y57rBMso)QQ_{}!XWZ`uhJC^fbQRoH1zR4;^kWSulXKm6z*}#_T{~JW5eB#0=kiT+1b~E#hc$oI~+DzhVom^tx!$DG7Ghn?Y^^<SgYat59>^8qDSMu+ne^rL&<~!&$`^O*}Td(GM4Y|RPee9WE1w_pu{=;6)pQa!O(U+41;i%(3k`GjziFJg9e29Le~cU8A^^3Lv^Y{_9bEQ0~5=L@&1dk!i|*8K+|Y4c<cXGLjZX{3;aiO4|Dt?*-L8h(s0?+CQJJADJwO)07U-kZ4!*PFVk)SBd^1YfKF8+fA&5h!ks+yE<H)DNk0S>Z*^@SZE%J>(ZGjp8!DGubchPq2(3ON@j|$g)i_KDH}5%{jG=xfRr0P7o9W;N=%vt7$8TEX*$|ekPj_jwzQiM*8UlJ+B!MP(kTql}XkiYa`zxU~Y(bdDL~Ki<yn~A{LZYgTO#wB#XD;MWRoL&B-NrM2ze`|<$DJO)=iJtISh|lIglYzh-Aj+afl`Wo>r~upz%M?JIyM}PS%#@Dwe>aaQJfM8T~`}5P3$I(uNL!%w>$uOYDP1que%3y`}<xhWXxMn4SF~vbrb>{t#<0MuH9^i`$#ptl#+y}Wk6qHMZL<fVNI0U;|4f+L9F+o5N=;QjE`}5#%!U%1Z+WQeG`ees*W0frsa~?=2rOsY&J^Z$mI5VBR00&dK(k=HM-tkiXaz%T1MJl7OW^BMPN=YZ*UN814bfwtW&-7)u+P)glrBK&_lv2p+bR((~OYVy^(2*8zlLlTB_75$2Nf!`y?tbX0)4uUWL0H&H0dj2hylhETEB_shEv*qD^}ex0u_Uc$Na7*uNq%_!f(7W1nJg7G@gcsbuS*W3C|NDvSybEt0lIS_k0RPNA;!(J+xjen3jZEot8xSQK>!k+T&HLUf?il~`XxK0T4t#Ws@&(1t-n9dYJ_J}C&w<kQg$VLK==29{rspmED5e{yw^UOVmR%9Ezjhv|4aFEyZj<2~#(x3m)$$%ai8pW)FTBTUeLj`seLkBiV=GNKzGrr8a^#1$)y;+Jd?A?#r!DFQ91EQ3cjz=hz88((keP+?_Oo8<ng7?OHF&{$W&m>8qUALwTLcX3G9+ks!0gAk%9or(veG`zW?0Qw5C8oM(J3!m$$rDW6~qS9J|J&v?^f0d42>CU|>Z5njW>&P7%#wWc^s6@}t@SZtf{`VPaDB`X&V0mwIFp&p>Ai0Lfg?b@t>~gS{`$2I+V1Q3H8-X<pz|kr(pPqCa^-soBOi>dO%vq{7#6*#hA6l4b{Wnv)z?sf%$U}<bm=K2|{a^aA;STX;SdTGi^qZ^SgqsDg^g#Ex9#YyKC5ZiEZ$$PVK-#C{<k<wT%3t{qBfnD`rIVHisMr<nAqm>UNPlT)D!ef#)#G(lEIk(N+DQCRi!DjvXM`#u<Y|enLmjgOFmhNgbNiFTo04UvjelsyZHK6oAsa8XcOUA^wJL(3t^Ez$P4!SVwa-yJYYIV1DXC<WoNn>cgGOfA@je(jk>3iwY%DRme@GTw&LLlq?n;~p!(nwDB;)KLV^3ky-HH+iT?HA#d%=w;fcnZ)N-7{koVi))2;J_`*d2}~{u_ur+oa8Kzm>t(`PQNlZ#}9cT3SNMaY3ks?jvUHS+Uv~H>)#fxyxl;0AXb!v1z-32*}W6%@p}6v5I}_+CkBOtji@vM$2H;@BAWKek-^XH;gTFydibUo5hQj0vZivyVeq|+bb7Zg{rh1z;`+<qdw@(Vg8O{>!G|CU?YVSx0T2=Dx(&{Ue<q1ONZa1Ki4?hKroj4#CtCcG4hR8DL~q06B$eC1mG0*r~{{RA!;uu=4LPYW|pfkQyFG&opBnid2bghu1YNs6L5V3CYT0Ha#GlSuJo`MvTsC&C`cX@0=Gdr4C^n1_Co>t&uyd9yYd%uUlW+jNuTCrwn-Qw1H_aQhTE0TMcGB*!NI#i$a<+mCV(n99qZca<l$#7K$KIp3|_cSN-uCDzS(i$8U4nIMqyklm5M)4LhOyZ(b{`zZzqJ1iwOdy4|6AU?TSAi|E_t~(t8aK5%3Szt;?_moy%*`2<Vs|e1S87F$sYrC7~R9fvG3?TUn$``V<d3bX^3Q#r+pd60>m&>qk9wNCq~fAyN!+$C@%$TKk2xwDAZ#`Jky7TZ@J0-fTo?ccrGgm_%`;4{(2V{2`XST~*7T^A@qsR6R$MvYn6XHp~W-xJMF0XW^dsZa%m0sRtEWa05MJn0l`@!d?LjBmD*QnPXn0N2!m7In*!}LLwY`=OVrH8>iH|zXWyda2NEPx$VCIyN+y5V1lAcokqFqXA=E{r|k<wm%YFWD#5_sLiO0NaEF5a{ACxW4cR-tMxC=pU<qdH_RMEpQ6RdRe3|Gl@;Pm75-Fe6*@la3Gp(T@ain?0ni9JYS!8>o-bIO4J%)qAlhn7<$UE1ULS)#JI~+*({3pYB>^IL_@2&o&A!u>~u!j>=`n4#d$S`t(eFFdJV;>ixp#$u46<hg#QwTFOxUS&3!@Bx=0(E`$#w*y|F};E^jR$a$WL;x<1?vEMV8Oj{Kv*!=r(O%5?pI`)$B=clQ4kC{oe%szva4k$K@fFOXfg}JQvHN}SmEb_N$%B8X!`?x>nAK5un~Lvgt@9P^s-OrH;A9G-S^3m!840m2sm+>)**?&NV$Ik|AbMKZ&tXMtP@4R-ZeCXSKY-jQb;&rq)^L!2&@_@U=|70mQIV2!mBp4Kfx?gnC&Z4Xn|s$kYy6l6ADZGcr7%Fpz~4oBC$xhwA&CcIi(W>_=L+GBCx_d@5yYY<ohICUaiEYDsFz$k8u)2+hIw6!p1NAgyJbNm6q6Z-S^fs;};4q-O3e9z4aJwb>m7fI>hr03dxRZ#jt}yFKj!Ei9DGUSE1FWpJ-vgLYel>q97nwklnQ{+*ZeMWqxV)mFE=zq1RY~Dth*Bfd_9D?=TmVWPWWn(9tJv1>gLZC1?<BCLwFPY7KAV!gneuw3D(pljv1Q57o*f^>~Jh2@8K{Yd0@bBySTCtvQPWhu3&0V~M~~Rc|Lr1a<AkfjMU*>}-!aALpI_pyr=X8aNu3=miOyR|`EP<YGk{lV_jbu?Ep+u8pbR8l-dapvBIq1<Qs#ulF=E*~bokQrNjWVMJ-HlXA^a)&7Y<rr#T?%?K0PO97X84y7D;PUS$x6FbU@nW!oIXdts%Jf)mKRoO3OTHv6bouH|S1!UMTv#%7MxEj*D8(ri(iN0@hBQ}0~QyzZKAYdCDolMED)qq@_9GVsdr#1yq&%53{A56|4d`#U?5%91_<4Grki~``{Q>eZKs_W^^Bn3z_ZM@@vZUUFCeC!9sH1bkZnTAhN`sA^1cuZ4TvOpz2=h!Z36h?CP7_Exe08GzLU|UDs7TU_dzAfbT{niWDuz~#J54dszKO#nm=XMB@@8gn_FyY$Pr(Ym#dOOIn6(HEIVdfi!fGqbx1mB3=)5%JZCsY`aKLUfBd+Oz+XnQKjv<|E=JBv*wf0d->LZoe9F!?J^KvU!)z^c<&@&SSpJ-HDC-XZ8}1tZp*HLJm6#Y`^WI2bO!p{j<AD?3`dkvFm;xGJ@peB+L3D#$$s-_l2}huHY44~8QpBvziYv_$Sg14=={!wZeGFVI7?f3*0o6ys(;ytnOY+JqALo$I@Y`Lz&tEsp|iw7Wda_|!14=+rnj)&o4pyP_A;R)|GwJrugw;Mrm#woeE#UZATQelMuu+JLV?`$e>IlE=6@aF!o0d0ThkSg&H;>zKIhy;_r{woJ92otj*Rgow&utd4`N=U;{9NlgZ8As9%cf0Wc`s^&Wcq$w=oB2{%dhDT<JYTXN~Cp$4Xt{1>f=1-YJEg3#)JrZF`1mnI5l4*7N6AFY?IH?I_ZPA#36?$P6&mGfDW0FEA(0@=(h-Adeu(Z+f-C8*(5q4x#zl6xVk6P?>Z4e)web?5*VQs}@$jrnDFm9f-{D=ZOHJzRl0RKjS3`3b3{a`^dc81@Q=HcIk99MA8tf+3JJb@P$3^_pZW65^nPfNV&Np?&XbG4?`eZ}IB)5D{J+S|TBGoIXAiIRRfw*bKxf^H{xpKHCH@drh}jFOgL;6Il=2PY=KN8A`|LbbTS=LQN2F%bPqJCnyn)S>0pz6J<dp&1Fay}Ey;<$X2&&@xP=MlQe);72D5MA~1K<0!w}Q(#P@tKVXA7G{R%3JN(N%^wxRg?B)GeIw|^#TE|{ZGY%!N#|}MK`FoDHPK@A_Y=`+MSu8<iPkl8@twM{llhx7_lPKVff8!YT6lHuIz6u_+S&wpclw?+M}%SlYC}43Y=Hnw9Z4fYC2&$#2<!(D2p_Vu1r)s2o(R@KuLmE03TaQnBqtg&x-cb1ec7Em)b_bVdlJ;e(#mqF^4Sh6lNsZ@yfJ|83t*t0&xeavxE`%=s0Q3uE{bi63`0sD8e!Bx-z@|_`9gv32#X_Y>v$$K@6&&#$}U0Gu?(=QV~{CIfmCD3aWnNRP~mlS8Wl3hcPA?cezYz=gX_8|wzMylG*?KLa|f23w;iD}i^sglL6f+JJ-J}y3!I!EfxJZ)Vu}$-Pc&I6H+)*4OO6W(62-;{I(daTXvzr3tvvTYLnQ?obOV|=+ukqMq+ZiT3S<%h1<~WN_3>g>LdV-ZN0tkp9Sz+(kE3=AT0qe%*15dt*8bS5mnDl|_;(7kb}@36NCN-7k31mqSQteoQ8NsmJYqEC9do92_E<D0RHp}e2{nWorD^oZ4<fcl7Py|3wwHA(8u?`h9Hf?1W-XcGUw`q&TbYUN7TyekX7$nDsf>EGzB`vy`90jxh7V=S@k2JVxH8^CScc-Et~I24K0gwQ8nh0i3QO`=_E{2C%JfseXKJ|LFo@RFu+3TWF~y?WPJ)J@)b!YEPA}3f0Z(g#6qBSbs-kj@i~wp3e`emU&fDpavp_eC9&Wsia`4;e<dWtO+ik5YOs|bOGbP!4ZEFo}W-_5iyubv^m^Hfq1X~o&_BzpfOvHkoDT}c1?&hsQu?#3zS&_@t_e<`T5Z12?!L7yrVw^^!_@Eqt_y)J&i5e(84};Gl5T$}3Y~ZFyQtNG&x1F0R=rer$wEFzA*)<-=tViJf?NwtIvd}$^P<RtclaPF>d3+Kmh7-Q7SW<?5!P-F=*kcqzC>K9CHd4%sF$apUp~#zSibYyOBio{07wQ%z)F&n~hEBh@>2V%KnMz`0pk%PtlLHDSG8~|6enHm{{GY|tOo5+v%)f~jKh_DMpy*efDx4TORo;V4b0AKWW*LFp++H{|4@*75sRDIlxX!3PM!ktxRL>16$rPNkKvVaM4F?BWRF!&Aft5>om?TbOMw(Hwemnz$RDkM@Nl;(WKlu1l1@w6V=&v12_T-9A<3R&78Ylp@;ge92&=`{w?b^-J9ngsh<f_hSOm@~K2B?lDKv~3s>5?gvf8NrJ1~nEy(cO!Mz`@AqO;%GCg{-i`C%jVsd&=6CL=&amic)J8@S+dH*9FF_(TzGE2Kl<y(6jHXqo|3WW&Bp?#+pb~VdM!Kqh4@5jEe!n=yD?`6yZ-Py1#tjOfO~p$92-`#e$smX__WU2;maM;TU%mmqzp}54LQvG_}bb3+0CKWFtG(&kmi_gsq(k39+d}sqSff-}vnFqVDL(f=I@0?EpD4@N*ZqdUZOXVb6<|U7<b%4*Vmce3z8|(p5yc+3#LeisWr@0;ABK(Lddg;`a4&i4;2kroX)sV`a7Hx85vbb8`aI&l(*=lAorxiYn>3>mN(==RUIb%jyrRJf_s;iPYxktp*VRLnHdrG8ag{Fz)alJHkfWPD8YNhPpH9E9K|8)mg;`E(aC!65XUT7Pt4e5yYU~u2Bo$XcCXeqY?pOb>Kir6tq(CN}iFD^>M>$g%4gP=ZlM)i-{T7Mz$-nw_~<*)ubS-%w#|&0}LaP#|*VY{eq<tGdKC<`Qi_iMl^ErjuZyax{uIB5``1mHUE%=8&R7AvN|%f`2OHi*VrO}DokVX#W*y*Ydn(?Y@va*zzbIZSTl?at~t(3`;i*=pv3v)PfUT_YRlwzm7U9>#N3DqcRaKvgoP6^9Ct_aby(<d<GZ{)4qeP@LWluF^owgeC8f;5kVE;^@wP{>u3visUqLt;)+H!K&K77>lEoMYs|-~Q@Vya}EmJkuY@=@t=4F?eiiAF&TJ0#*T-vRVayV6c_?u!`XU=G#(rNA=tFf+MZw;(|nnUaH{;_v;A1z1MZ!0a_eE5qRx`5J&$<!t0f5pp!QM3ggbr!SH69$@)DWW6|BCvz}zo8YfJcvv!#r0O?^=Dfd#@a8cy1s>d3JQ$jobb5HG_JRuhPD4vk!W02gc%HLG`!<wT(=S9?8*Hc(12n+COjRgmn!b_Uq)JGD1<}jJlZXX4#n$mMs*?n-SrdkAvv?_R}8t1FdM#jwjGyE2M(uthcr$!JKR5*pHQQ4he$_za7xpGcCH#VRAt%E15plu8OK+_l89_DiRPOLgE4*Pf=}ZBIw~aV+&H70FLo8sLBnvsh#8QZ0h3)0^pLxVI-O^d5WDgL35_Ywa{ZG~IQe{kQYp8Jf*C9=-lJDJ3rlBv3a#tf*yl=W>hf90_Jn|8H@D0a2(;bKIfhX`&P&Wi=DM6}5b9%eta%<Z>zaulh7Wty^nj_M2{n*TQn-DV-}LogmYijfUOv-dB^IyXx}vZr<c4u`6`=cd_1ciq06x+vBS_-}BgqCMFAV&xQF%VG7@N8CS}HIGhSB&lMweoibnA5$+b!f##jg{VGaxEtZ@AoHmfQ60Vk0rw`N?I$2n-|ZUVsw-==s-dsPV1|JRPP!HK7nm@nVcCUsj#h<U@lRXd(-qYXK&ZyfS{}^5=D}Fo6+4k)0DhxF)}&u=v*Jf?jjIym9rw7CL~mCWmd(+))`bG|9nWJQ-BY=Kxbtrly9Btbjy4vQa`akrt!)Jpp3Tfrgl8zd}Qfe14BNCl^ET!~PUsTc;K<hfpw2_cL%-!iVHJP!&19M0ni^pQ-{c2+g)d|4HL>=8wkGm|{iZ2l<d$Y%Z4<fnCm(7uK=eq10#Wow#V#0(36L-f_{?b8}523;f~AQ>Yb3BRg~~R6VQwz}@k|3&$4~$z$k79{Xei+Oio@DZv`}blncOdAgmy7*kG3$3(^<x8O0$F)cj+@APE{O6<3q#ye5G7?0iP?kP{P1?2KKI%c^5LOHtS46*AS5&qm+w_p-OBO<CI>pkT`Yk%49!9}--%esVjIlnR+akfnrbPTKJKz>g&(sXXT1iG7kJ~3SCe)U%O`giDvG(6IyC={{ftRBo9_lk8i2>`3+1%ySN9$ng-34+zkk4tx425dZxwJ1ZV%NLn~)x4!fdW-u1rr2RWV=ngIdz^Cf@PRUo)IvZ5PO*7r%)rg$8nlzjgHg0D9%(SPK(<KA!Etg`>AqKSa}``JGSb>lv9hEBN<?GaXb(@tC8_W{EEty^Z4C3$!v)RIqEqL`(WO4_>wZGc;;^cPeFAY&rlty%pshpvb@bFgghuBv;}Q^sK?`7LSZ&4t4?tFy0?w>AgTp5Ei$>v8B~&s-MHn?jBPJ3?!#@GadH-A7Z8TMXMC;I$Mw+ZVa<U#2%Q4ykNaS8@o2^bZQ^X?IHUD|6&3eJ`(Rbp3ik3*@CG81aAgO(ummEHcX*H?E(t{EiXR{r++WZy8%PXri>7mABFF3+?fm#0kqf{HcNlK*38qkiTaX##cq5<K!m`fX2lqLLzKs&!I0)QFy&cTz`#%jPS%>9Ja>V~A&#^byF-kUCe8ec9k4g`{T{k;Tc#r~$tjgS`MUk@o!&X7jz&8zu@5;29|k#&<<q`LhH+Ve+lxmv`ZG~^&t1{je-F)tq^EeTjB-c?cVaj1;QH(XQo^**R31I>heL^{5DRbbvZWJAip?_^M;fW#vfuukZV=J#TR^jQ)lQUGEkFH{K}If1i36h)(&VkPCy!Bc$=>zX8^-zg?-)1z}^o5UQ_BS{%G6ls46x)UglkQ;dxpPiOljXMEsgphsYArG27Ma3;v13tAN3eEPsPE9pTh#^C1;uw_$vOzQrk|O4vmZyCKi=-Fid9hGIp%gR~EaJg!u8MSgWLRVJ2<G*#46pmqHiza`uA2Y`qmo4@pDE*=^W@x2+8Y7`Gxl*Wrje?HeqMQ!&R-$+$6mB!O$9m^BJs!`6)O#v|EsqdY=oA24oL@^TckMQrZHQ92K2};KcLu0T5f98hWOu2bgStK(m>dRl{wnglL6jX!Ms7YgX&4TNs=rFk!^;?*2owP>ODUv3rO;{DOhNLuWN!h2-oK4$4E_D<Kh&*)j>bV2==Z$Oa0=fjdi|-UrL^4Ij3XuOaS;VTz>{dk<QR{T8Yn0P$BfaZ?}uEgEXM3@UwnJ6$&z8Y#rc9MqN<vE~#7lcw*=kzKCj+!u5vdH4mnYk$s<cInTe|$BMV)&ubu+%enxDCBR42|3APi%SU<E5dNECA&1tgZFv}}@iKz=OpR2%tGdCoBU&G-)g`k3F~!m}fbu^Mh=+@CX%F(r^0&O^nJx81We1ocxnk=c*)yhdAt+w;#}4R_+B0xja*1ck7a^EYtxWN+O|>kVpp{U@VuOl8P!eqRH4jDqdZZc5At|%>4ZyIFTXcY);3C2D;B^N#VVk2eqiTG=Cdkop^3D|(B}6Qwt~9{!@WKnazGyX#Nr03U(r5)iveDXt94(S~_P&~T4)+J}99`9M6=thDSA~R+ED}5XGrLkQ`%wXVmWoV#&`S3R#es^-i<2$I*=Qxvg&&f71XB%~NDWgrBwWo11yd(2?!7@eVpTMj0P3~Jh(J3Zm_eRx;u!S|<0)k!_Hm9G)NYg10nIb30=Gr0N{K6l=lcp~D((bMR$<P3#Q#EcX#rcSLWC2$5vAcmi&dTv_G}Er7L*g~0(+J`)P~Qjl{lP*PgF*N_$JC9Hdb6ALiF$H(8Mw9c_Szkwu4b8oDBX!tY(h#fvNGQO2S}~X0pLUz)B7^a<clud2$FevNv7Nu4)b6B4|kHPKFb~K|JYGN}Z^|p%*Kl;XF8Q6rSiTI13tsM>eFDP2l5M^+SsmIGdzPs9&A}{k$AmCPorLrv0vQk78!J#{@)G$pu2IPjVpQH{|=->*i)h-rA|w)z!6;t{<43Wo&M|AWaxKEG=qPByZ1?k71&}&#k9Qa|bn<yW*}FfCw}yAr>{IOIY!7+6!<OL0V8s&a=BBUv9@vctjUKHxEFTCH}fbLOuKx%oh^wo@3>LcU={{#vF0Beet9B{<@(1k(nCu8cz6Hx*Ig^P(6x_fhwr?;qd?zXb|rq?||!obM|PlxN-}6jT;CQy(yG)Xew!D!e@SgVUV1Q+Sg}wGXU4fho`j|I4HY>*2E55qIJTnp%K9|FLVh{B#h9yE{4*$7*1|t&eHZ3=@NF(Zm2rk+L;Set2Kxh@6+6RcR%8>H<NcK8Hnbme~4KT-`TN!4GTYMA><%ygEWxDo$?Om1tI+`5i{<8HkBiI-0?r>s|NJv$WmuXBwIMj7Upg$l^5$Ux#!Kdz9n>+q9h3i0piR6(^aV+^wK1=P5*cr$>uPc(CL<FCBJQ$Otn;K#5KYi7O?=yQJExklP<a=j#^^~VIW?#ZA5y&t*lGD>QAU1n&L=f?y$^!<~wQvH`0U%MEQozLu8<v|Mz;cifDG9uA2c2?6}IkF4Y<o0=<N7fCHIi>}t76c8O*SxBp!Jj6O{75aai%ef*kR87y1E6v$(MKXzwx%Mw*lQ|sO(+ma)xk<4sX_zkCA)I4WQFC0u`;CQkr(hm)Xn|fS^$Ae+Euy2?`rkAXZ+<8}}gRbx79opZdgOsuOmJ&ubEk8j0`eRjDEqGt&5!_?YS)AI0legozLZV>rqB4?zB9U=tl8Wzue;x;5^$&qesMSYfNB367qAFg-O){4MMc<2fkqP3h46J|H@8sr>_S8%vUl-44U0^&HwgtO8;|+94C>v366{TJ^;r^}w=-tLZLNN#;%9&)|nfJT(C!usr0vbj(+SfyYc+Qj{GmQ(^BSYOA!;Mvlizcptm>9V|!NfOWbwoQNp)3|3-Cnh>z6Y%%I5s>9yGbk_G6|@}c4tU-W<-h|8r>Tu8P!C(D1r180qx#y;;>5IihE`J_ABN~>0L!0D2w6Hp=p)1?zJVby;mW#+Z#IxX;(B)U?7D%Kqc$Kq;)aG-d01jB(MNNMRo)RKy|sB@HNA5G@1gPnyuTLnBVOYqo~9=Br8(A?TA^vq=aZfZh(X;>pdPkXt)UTwp|X1nvf3YbhVhwq@SttH#T4Q^nq8Gp!aIt(2kAX#x3nhK9RSYi!Io#)a4}>2~byB6y_HZ&Loa3!a)BZ(<4ws<^+VR6KOGOy)CrM1q2|qd-fE7ocGhhAiVHxxTi5d;55PMLxPd-r$&*#h-ySq>k2VwarbA`cJ{%>zrl=$`YHtUa@2a2&%DjShg5={U#&9gmk*^#XH2vFgwSperWL<<5BXy;8as;%&VG3PR1-+a-XxxHeH#EYPoSDfaB2Yf`PK?_!Ie~89lVI=3YYS$1<_w(zn7AUe(KHRFS7jhB&LI)EiiFpMB*LJUi{n5<`!lHLn4s^#-B+<=XK6=kx7}<sd)iFpN@vD$&FV?R_JGbFGzJCL>hE4#PQ8w>@QOycv|qAOy<IoJRm*uNC6z~a>zS&)nKZd>`**l7_53q2L@Nj1*#9(T7&rMg;0z2x<umSX7VE1XRoZ2pw!$T)JD}+sqC$0Z%UGtQT}eIVTca%uOsz`;}Z75A1J?*S7iEyT6@l|OH4_3^Qh}44pJL_pA%$F>Y!uTg?<#VjS;~yG+jq^IG9cv5jm4^U7=A*X^l4|gsRfRX(BlE47qIFnm!Eks?VLp?z!0>w#01PEw|_(F>d4BLPU;-O4lsXc(>B&w;@fyulXY7E2JO#Sa+f!d~R>dd|vs$2+5jd76m?r$#+B87WrJRz=5F;#9KTf`o~T6J0P7Aby=&&Q6KR*wPz%4ukt#}G(l^I=>m;1mC8UXoK2w2JI$qlkP({|{7FjXbo4XoQh+r(UW;(qo`apM`VbdF`*mF|53;TX%Bb5w3v;=vS370(b+EScFVlF!y+JN_nV8L@vN5jM>W+u?xhlHdv}~-dV*<eU6mJu8O-lKzNWxEjzlkO)`e>pV4W`ahSuT5=gw(9m1KZlgkWn_(08q<D$c^G*A_p!C^UDpRQiOB)T#K=WtNV&kjm`XG_-Sws67L5)muzgeEE4$1mR!SwGw1MG!l_BFDp%voAADTkZ{x4Y@T3rat?NECWMwiBo^;&=E|?~D={AH3YABPpLlZ?%a~kHFAI`y0&^c(x?`*h&L&d@T9fKn^dqlR7)dWIk(ATZ~N~1#TW!r5er;xfk(03;2)6leRJuEWmlzoHK(n3K2Zbs^uQjZOqzAAtoqE5JP>H)cRRg%LciosdSN|Xx~VmtJOk_7tJ7FX5VvCK+jL^YvaX<ni`+g+z2UH^WeW2c!T^DnStDY^Org=8krGn;}+rpCoQtuAwgjrNzrJ1;>(E6uP8i&A0EvIDnVB;Cv<$KpyCft)QisAwuhFMQj4*b<_iKU~3!GEWJ&XO!U!N1`m{6+9#ySM5~(QU(@4#RMt3Z?{tDr=WesqDp`V32}+Z^;tM;Wq{<NHtgWo0_Gg~0A=<QaAovrZuz=NkU{YTlfZ?lxY(TF8=~0il`SxwPqj=|P=Hg`g|XOV<{6ig#U#!^NdS(w^)K7Bb?PsQS~WbEG)4y#C$N3O%`Fl0RRQ14KU0jWk;`!Q2kDx)u*VcoVlL$V=>}}FN=n%!A0V{QBR_|JuerLac=2ws_>z$%DnQex^xSfd<@Q@o*#<3lomu2^4~NjU-LPyEOeAyhvAGxqomsjY9*Wp6^tzT+O@bY$hAorm@7DJ3{y2k?0RsOz!zv=;02N=|ZlD*3Z0WO6w#!^syCrK7BFuMUpHsCpqy$BP(AIM~%Hk<EiGQ+{X_@AUqDCBh&Fp%`!HJGS-X(|-xa4p@Y8=Jnyj~v?-X+3+f_4P$kk^T)t)?dF&tgH1w)K4v=k5VChaX7e+?us|_p@cpa;U(D@5axThq&MP%6OY!_z@M0PkwCM3PBB<h##eY28viFoCl<RqNHG=@!9Mx_G=R~3`&!?s<^+OcBSCWSu5W9ci9Qk0gFA&@D+k+K&Y>|2jov`Ps0Q{iP3}y|2+8Z`J!DCT&J9tb-whgN`^>{cK6tyRg+fo!!zjNyWWBol=o!qMV26>U^s9GgMOU23pGY!KFNY^kj;79!;9Zi$V257jjib9TE~|$U!Mq1&wjkeRU<jjaIPJHL<Jj%;<dUy_&MV>4a__3WHCH<KSeO`)%JYfhj4Y6@48Es+t~HNmX=bh1Rab?w%Uuj0cD_}Z;RYEu8Wy*@$h3hFh&&9-|gs5(q~(~L=FiXH?Lp9c@&m>S_Pmz9m;+6k_vSo^-gG}NkrM?9Q|jLvu3qeWKRz0uRl5N16-Pf!ZsYou1ll9Tdavs!CYMJDpT~8vl%ws#{bHN6`Ex{j#l1^Kgcr&Xr+*ZrD`O`vBHHT%;MHKA+wm=Ieby*0vTm}@6<~XWCuXC`U<cuV>Xnw-V*R-qiNCGEd5BP9J7KKoM|3M-dj0h61%H{c)`I?T^ISnpE*eVgF6bKJZP%k@C=uxz9PL(a{-KjM-;u?Qi^0eiUc9xnb5Nt9Jw(YTP2AjVQ~r?wM2$3*0Ik@E^N}&qGj6((viftA0r`2G&f}0n{MBz`KUv1Y=HPbh1#=*q@9b1Yn)?8l>yEhV5YK>vf~B(mOw<4P+KFEhi37Kl1n||?#-s;55w2m$2`?#t|jcCKT|&k0)_%WI$wzDcKppU^HA`hRm(<r^uexpxPfK%8ECv?hH1q1WVU33ZyYHWs!|Gq%x_U;PeoE@>Q*SY09-~TizTehWDm}M<6(^-*G`P#9k+XVYnc~(P(YxVk?>mv)ffv(x*~oVm~eCAaw(8bjdb;-2ZfSTv&0MMcvtGy26OW2;U?}Ssqh#({JbEF4W~qi+581;P~AFnp?;I?p>M|uFWfDHvJ~S?>Dl+fQlh2-@09t59@nR>c{61w{(0e8w){#dQI?Xs*!C%En!X~m3{J>)@Jx@8oSYEYzbONt?50u<3E;4Jc0P`N@_~8TQ}xb{BAyLMHn4v--v(IIWXZ_Xs(*<32m~@W%k?qago9}Z=G6RmCLz0^@|5{Lkp=U(Rm8v#TUWJ6%oDCI)Q31?0v(mZli?Pj2qLVshB<Iw$OMIO(f!0~#Tlji<|=}=iKA|gA2o1!2v+_>ZKJOrvs{;g_@Otp%`VtHVeNIpshm`r^y;Tq>6Q{;k8x-Pex5ZR#y#eptj00S=Ma@-p7*zm)a(?%yxeV@$BNS`kX(%Q=YFR1QxO*w`vnR$ye}%llSleF)wpgbNa75(BsG!R3Nb3psTq1R;U7+Dx~oYBSllSd$mT7&1$XN&VR@y91OX<hR=C=XH7x<^6md71mi&p8Rf0C)0mr{!h&qe_e$Mt*vwi_qK2|@1voYieQ<Jz8R?WJsvS{{b3n?9cO2v^8Dx8M=dI^!bB8RB>(!uClqP2h%+D(PTjd_miyy9@O?j!z#fm@%$!bzjuQtH$Po&T}NP<(V-+!mXSJq4)2Bz7ZKoj1T)0HU!RBV$CUi6wxA?Om9qhAlRCV~z<ucN?)HHqcTCia?_E4-?=J2tN+r3oQpPa!I-gnUG&x{Au{0)gYu!UKYiU)7~`6768?yDzfW`?Od7S`)^&(2F7iVW_hJDP%J1Tv2p*GSv$z^9+61g6(WCNltXVVWcoAA(&Rd22ge0508Qa_N{0gRZD}pg&!1shv4?XfV~GUdgU3S+VxQr9&R696U60PrC?1Xw5|%0M{5nv@vOW$5{;o^QBh8g$fHssIiVhpjngUQxQZCNKX%vew5%Y{{(6<ziXLrUpWu0t@*_lTW7GVAi8Y*;Ufykn0F7OR$uL=x_vXsYxR%wh$8a9<NYKH&<nj5#g&M)x#8l&qE0<H!>!-S&W(3ypFSmgX^G=3N_0SvU+2<Sgu!0QrP83sK&otu#9I^#S50CLkC$&4wzTJsth`(FRzGhWN|Rxs{aU}K@|^Vc}DU*+g8Bnwy_`Re7>V*z2uCDKU))F>l?!X(YY`kDL2JUlg}vi6P!eeGIt64d|%c8+5buzK~9JY$R#!}GkZ_X!eMnS`8tYAWN0Yt&nawaGuzyS`mAq>nh?ye^3Tc$Ek(c@SmjsTmN{YCNRgNhrwOP|{f+5QAnJZGGQbU^@_+669FDxKB|5bN`$L_epiA`Xaj3s~c=-n+M>Vz~M4O7nqmFr#Os7XmvTJpZP1ogG{2YIR|Obb@&vcoVlvRo_OxT$8ij$Bo#`JndI&Bhw#$cN))w3{3;d3CL)#Zp29!-`vbzf9dnDZ<%%=8AQS=hnW5u(z>07RBx0qF#(CXp5?x3UVN=W#D4eCV4N==se<$i9)v98bfSB^i%PxPnB1tA5F-{VVF#^~T`KO{Yhis__3PcA66t>4(E-Kp|rAxshQmE(g0eHu*-2RfWIi4C2g6JGFlp5R5hfgPmXLCyrgIA@D56$C}B$6d~e5**<DiXfRZun-Pz589P!I~f}Ew838ivgLQXspbr`#6pwzY=w>eK9&))2P$J6QoH2PRERwR!A$$?Wp6E@C}FSsuSRv@xlSA#DZyXlWlhxl5;^%m0xj;;n%kpdw_UFX;lo_TkdxH#PbeEcUlI*b|qM~K@syHDd;!$e~4O<1i>-l3kGEjD#BeODw9bttpG7G&P(ro<5))7Cw#$ia(ktxqD9^V@C&ri83k55{qlbg+Iz{-<bG`lDuh^PP$Z3Fpeqytc$Nih;_O=R{gA6bkCcw;Jnn&$^DyvtkqTSJH&7~DO8j97Uq#LaGqRC(P5UxAU`_|*!3j467W)b6AzQ|Zr&SA2BDHG;6hGHceo>J*@GDO+E|^D@)ez-^NhDt}$#!e2RNA1@lnhE}$gpLdfCd|fXaKr=w4b5%K4oI~nF>h%6c2IFc4LxMPZy%dPH5cQmWD^V1VJK>U;xdKLKXa199S=M5HFR&h%bjL&0$RyZ9$l)ttHOSzG_<`=jSWbLbv;$C<u2^zYGaz?YG~6)`<x?4|@h;kqzOX-`8qhwB`oXutJ9LyU;BH{@kZuuMK?#t-e1Be`HMqIl3@xS75iW%w;IXXyG$fQpsG?KuTfLN@to=g*82rH&}o<6Xjgp?|1vhOFp)4WpEYDb17Fa=hU`1hoQocch~xCay(gkK~w<PV?V5azbM`|sL*SaD`wdZB;6z)<n%LSV`v!?i#ELW5JrYHRCaC6UlmdtcQ*4w<Bf+8GL2SzeRRwC^<)CL!QvfHM~hX!FeNFAd_@IgbhQ<nb<Qk1Su(f!1CN<vw-Vc6z}-WowSj*#$)hj$+NI+*opka1h?i_jt^EjE4FhaC?;$r9@E)AAjDstGIaXn2{zE$D3|LaA$3czFi89g1(h3pTLCBH-Ly>INIVtd`G;5MZa!xD&S-2nrUdRR?lIQ5eS?`<(RMa}JM^?O9rtT7R=!)uy`iLA}&f!a$7Nn3lIVyohkpMhN0HG7|w6SNj$Gx6wxho){t-ClamcdZCh|PwoNV+T3n~(WoTG}l%fVRfqM`-8IIG4e1*;RG)!2XYT+b%n7y6*#1CO60jp69?pV@RG5l}(9tkYIyod~>@6-NNTT+WPet$qN%%-gmA}VMD<CI3|TgRa$%&3|D=#XX+nr9WKB9|8KPUS8pP1qYC+UHou@@ygVe18L1d^Ht^Ky-r*0+p*GuXJo!gK{U2#C_@K~_w?kx7CWfybzyQtem4PWzV|N*KsA~l=aM4@99uuvx3qbnSf`_meWEuy&*(Xe5#Qb$b#{w5Zhu178w7wsY{A(&g<OLXxvMe|?Q^5&YqIf+}%5WzWb*JE!C-2IXIf)R%txH8Rhcet2{EQ-YM~`C)rBVqGLyMWGW+LHWHRZJ16{&fH6?YKTRfaJ9G@KbAdTopX5f+Wnztlfl*Aoo|-wh$)f+s5RPTFMbDkiW?1uJ18R9E2>!f3NT2}wKl5Rz*rwfK#IGDC|I9LA7c4_-ziW&o7?3>8v7L9CLl?xTx$U(Y(v*jS@Z$wmg1-9ZsjlQH+p<jng~L=)0H1>vBW0$tr+z0O>&6MOo<FBF3)>!2g_ea-&7AA9KV-JxyVsafvfgQ{b{w*T~YJa!M+Z?-cGR*WF_XdL%28Hf%)dF8eIm3#_?eTeh}D(4L1*Bb?BwS)?uww$a!fjDM{sxCqXlY}XW!e%a2b!R7k@r^$@?jx46w=M93>kcTAS8&P1Pk+35>K8bFM-oazF0}AN1g(|E2p?Rr%SZ(gB$BCAE{<Ju=qsScsg}=$h_K}sWf7a|F&D9`JY0yoD^{GbZPv-MfsB1QPYz&{5&pn-+H@Bp_BoVAy_L8%ZzSj+1IkXrosgJfoqONhCP7onch3J28u}+u?x9mwBOL!Gr>odaRM!uT>ixTp`1A+E#ImQ*y4&r1zfC-qtW8%B7@)W*`G{!?QE&nvr5cIbw3;+{i{NXLR639FEV%tQH_3i<fjkumWozIL%iS42CmFEmC_YyhHu$G7!_5HO<H0-2F<_5JP(H+@jVijneILt`Jb}+4)iuS+guH5ZX^pBdk@`wDQ9(N~1gPO2oiBjz8xVd}No8|dEc3Gn#b@GKhzQWBaxB|CHU;hY5?d)Ha1NJ=-~&CrKXc4!-oyIL*qsrHWPuej)nLtG&_n1M^(fI~{+cDpfzb0Bw&~!D`B)UkpPe@53e$TbihoPs#9|xsVcK{c99$dq|1jnAs#N9Xeedp)vb?bdtD*+(nwMJvL^E=p7?1vUJoTv`=EpjwHL>N?2;gsHV_9&rVi~1xaQg~hqgjEs!6!7!kn=#x`_L>goG)_Cl9bFuUYW3o)iHJ#SMulG>$wa_Q)&qxnI=izAu3wci23$shx!$O6K1IE@`rfqmiGsTAO~S&#a{;(SH`b+f~%DQ4-X2zrq^n^=vSOn3?2nE$h~XBRG>gz<E#q|XSp+?6i&y_Cq)0)Xn_56-bZ-?ulU)FRZDKQD2b2ZTN_5F`5?X;!|hSkSf)6x@kwxJ@$?`^L%EWnIrmWq7otK*!srRJq*juKDpk`0pP(vL1ToAs&n6LyeflfDS88W~$u^9Q1vKz7{_tji9eF<xK4ROFc;lH2sZ4^@AuZd4$9-17uQYr(pBq6B=K3IEUOi!_%wdPraYOV;uWU3PS)Y3}Wj;tx#2vthhwk0kMXPp(Y=QG?<`P2BN4x@}l`ELgm%kmUav~i^zHS6@1LHHKp**s1Y_^QCw?^qKd=@dr2!>$!^w+1L6x(YKoGmp_h9SUI1WsQKtCW7>snay(DdaF{px6NRL7%MOf+j%@S0n#rSs2RKU{DR9CUs2>q@lr7dkQVAOF8t?u)kh1KtfiMwNc!+%tMbY+GEIn!FeGn#~7#r(^$^X;8j!J-WGYngteT=z2GGm8fsYGp1d!{<rr_k9Q|PX$$S;#ZL;A=Utm$fpqrArY^#E)xhz&AbCu>R0w;-MRaB~v58^p5kXcSxmr%pW2lUoJiFKhG7ijF*gS$w46mw+;(YUxNr2z`S_zR|59#Cp|oHpahB}_SGgJF!X0{nG!&MJt!!ZE0{y$i7Kta2tr{JoM&J@Erhm~>q-;5N>}UlI}2I4v@3+69!?s{NHuY$-)UHsDP<q7w12AR4AxCuj2qQ1C_=40Lf>P2{;?NBac{$ft2@q#Y!>^j?zqhmOmale)cT$WLSZ=dBeXBU((x7|F~kN!FPG9tr>Mxuhd=%rgr-XL{np#+(*6Fxs=GJ>ttR!yu=kQTDT4p!@+Tyj1h5vf#>jt^O9d!qDZF*|WSMv{3e@MSwzAX@%(PUK$40yeiXaa2h@MnNCAbH>;#`EB2&Pjbl0xzNLMO$e@tt+4j=_;mKvSDGN$U_;sj~VagXAah7g^k(AOQgXbvXQnJzpJ2s{IFM(Ye%-ye}VaZLDTuCayA0=Kp<buMSLOn8867qzZ;JcWsMT<jm4t)f>(zcs@_|h`S*x{yJ@o&LmsSl)D8+@(v*hfT*dy3$ZA|M24<^p2Xc(~rFhhSfVsVtq^pm9-hVuu<xL97fWE+V0r#7D->Q>nojBSu;r&X1!p7w4163&I164K3$s!9S$PpfZl&OFdy?ifH;6zwIRnXuigk)>T)!eTIwO>l!oXN8*|zQl|Ey>1Phu4H#lL#2kbRM?8{7dYVhBk@`fdR=6d=U*`c#n<mOFk?#fcV*9vUyf9|h?cf+&Jn^x?rqy2<6V&q6^9k*<(L1Yo#w^{yFWVvQ+d7QYMEkm*Yj-H-b(o+=N|{;Nebo{-6pQrA{4=~Q&|r8H$}$Bj?)KZxH8`kg(KsOs@Nk^TNahJ18zyW2>pCeQIe$x<6S<fn=76y8LS69J4IX2v{CyIm-vFRi*E4i_SIIa*`n@e}#!;_&GKr)zF!!C<Dx%+UhD5+Y1n!FY4~6B2;^I1fJC5>ol&7YnCBSIqA+XMJ@q&r?m=fixJekW6e$!5okZK}9!78J9d1PTTw-8rnlPE>fJKAh`GzO`7m%P!f`eJM(4tqg}HQ{vAZ=nMDL`6=)9fbEn8;;^&Ss|ix86dq3SnfbZ39jy*1A#@2A}i|n-Re$!WQ2z*<)F`~O+l5{pjga<>u1z9HW_vSD3q8R|EQSo+Gox``$8pp5=G!YzdJ#D?&M0{N4iH=20J4(PhUwaKJ_ClfGoHwx<s0!=XZEeSbI1k{Xu|&*Lz^N6R}uXA`Ab|z@qc}EQKB0v5C%=J2%0ycrGko<c`U+?tEZ|942{MZ-&|U#tY&Xt42>wT<G@2<%=ifn2&JP5^F=0O`*O63>nY&=B@k&Rwjf1!J4O$4}c0d%%=tdv+<_RhMbthIdakTE^*mHF<kzRJ(hq&o2M%LC#JdZ>X<bf+&OD=80S3^9PV;uNpj0DGNk$X0+`3&+Swj!`0Vn<`058c=I*ZJR0?&(i>xL=o@tytMhO6P8Zz8eqc0}oSyXy<UXX)+SlQ;FmY;$cSmtzq%G?LqTG4keglh4}ZELjI@!tlFku|5?DAS@qarqa><DUChhuic+BL2oBhLSa8gP)^)m|EKaYagMRBZ9n$8m0h>yu5#CP!!QrUJd9DG?wU(a!`LZsV=d=dvnJtw9GtvG4~Wx!h=W?yS&<AN0o<cxsLtZOJNi77CJ_v(Qq-^g`l&RG65ZWkQWsYH5f>Sk(>2vO;rH)Z4P$VanYCWsNk!`pe<M|CZkP;KH96w)|8cnx8@Sz@mm;F3r`l$Ff!64C}k@!cp&mXd*py;q<$B$0f!09g_0LMjbZ18OG4w9;eTTVjV!W^0&qFz+aF^Y=V%WN*I9sp_<i_xkSi|h<$2dztshd@l=XfVi1_}dz;q!$&V8kq|Abwm5*oNcAsD~rzLoZ0Zt+-XR7?p496uYpvu-w|dj0@2p9tm?(~WHHMvllz)Jh}U#4RLo?zZ4d{Vg@;YH**Mvw&}C%wQ$>z<EM`5G*AlVX}36nrLdowt^_m>XN(jVcZm|^r1WVH;f$>J8b<I|A=%~NJml2zPR$R$StuF!_#-mEW@}0lG$@|>nE|PNDR0aONB6z4`H>81MNoqeYdm57lV@sS1;s|d$QWI=sNPp{G@ig4&|9k$F2+nmQPlQ0Se*M!>Bxd#vl&>Pv@q#i|jS>8^Md=2j;gWWyO>|jz%MXUZygR03}AqhXK^K#AT5RO+M+@2P;f8%e3e=hk45UWCqiXm*7!wejJq?-Z<fh>>1Q<l`ALqnAt9y440IFFzPw8d7$YDgHtEQdh};LO0!Int;?oI?k`02wZgu`qCFk|AAmV@-GIe-I3jDT0J8icsRbqjN8OS;r|lvIz}y#7Fd_w$iGIRZFvLf25lZ@){~Gv4{Q_lU7?vEg#$uiFewew)-V<*;y3gHUPkoLXQV2{0al#PH&Jm=*p@WeJDO}SB|0seo+-{Nu0U@QuEk{Vfebkc{u)Rb&h*u0!SPo+D+9Bk!RLMDf6(C-g=!`IQ@iVkYL`Xx@-%bXuuz?T{u1j*}ikFMkbvb<)yqDK(_%RTC&>&{m{!O1QN=Oiz9U&mZu(><!y28VI7j|nhXi@q0LDj&Zy$%X@0)YgU^`%tdILb%m<aiZ!`<L7Lw(<{AuYl=m;MPe=pNuL*sV6jKT<MCtBpg!5WMM9L>gZ2oC2pkue7lzaZF?&B_U87#xxhvzWXQ=C6YCN=JrQNE;xcDb!&yObIEm<|KseP+yfL(4H%PmFX5J%@+%#DbWLTdrYbN$o#xupp@?=W;PM*>tX~T4i+l(<3T3R*2V?5{0p+BC$nLRx{Zb;UIr!#t&lrEu`dKRbodv(vyWT<Ej1qw1N(cb4LJ{=TI513}?%H$eFGZ7ygWhU-@PmUU5(s4J95oE)bevHY6yf>MD7IZ{a%G^^12~4Cnbx)&<?xngJIBWjUWJ}ZmE#Dyd{ZzZeGIK@@0f#XP&>rspRF9F=QP{X6C?}8r-{<zFdJUdZN}&tcHLamLF6reTJlTPRl0wDOCSSUC9#G<NLIE^etq!1tpYvp>*GdQ*(s?bti<H@&x`nBzT{f%B1JHR@u2xER*BTyRwJwkLw-BzZn;9wBLPr^iclIL!U<)kd7WH2l^bIRJDMHT-<x3V#--+VP6whl8$^>(q&|p;jN$u2EDw`-R6^WiwQ5&CznVAqZb7wT&?A28Xr3bs<_E1)^3lp$sOJ}F&V7*Gy;MLX1<x0ptVZYz2IAbRd0+@^2YZj>tZ^+d4c5wM#oX;<5ie&Ucaa6l}fHzJX<En1srqRL1zVi}td*jNoj4PVu7FSC;GquDOy-^{qItIZDu4YZ(%1i)Pw2ugy!?N_&Y{da2HEjRj4<A|14T*epS{}$AS?=}_+{fs$Gytmp294O~AUDoL&{S|*3D@YsmbQh#2@FcndzwCD!qIT^3rHh{nf+qI*U~SUg0ryk{~$eS>iUrpbAyI;$Ab#&1%=2yf}|V|B^S63J%jWb9s-|sIvzm4o#S6P$OF}{qL+@{;%87cK+Vn>MZwc&3d%j*uFwep@!Y)hHsm^NWrDuTCt}ylD!2_IDVw(wQvqg!0MzOb=%c+>st|En&AB<3bbhfY`SJlk?(>E*K-UHs6ri2A?*O;go?VkZB{nCFxDE(kxxaPL5CIeeM(q7VSlIFa5`KLiN-IuJh@x&fY}mNUhourZ9|!pl>$V|<bh%}1)jKS_|IRT2-6upkLM==d`BL%rhyS#BLuP>B>OA83Pv5UfaX_GZ?j~^Q4VA9;^zfN?8Ie3fqpwCcBuZIXJMGAwA(v>n**8V_{GTxAkv9QT48zh6mNd0vYsIg7y-`eqVsN3R8*Or|<eaPXWF^5Jugg1-=#N!|+3&z{XS#1zrVc=)?63f9w+JJ0^l1#?8f<OG(KP)kv^Y%@Q#PmT>IH^q5;Z|dRtiTP+Eheb4yuu#1lMm2{Ob_L|9KRQ;`mh(kQ_{jW+?n~hXBP9ZG>A<S5#~Ugivuj?Zac&0tO^hyrJk%652<gEjEI|pXEo6Z=QE7#Tju3Kg+$H0Ch=ZvVHpjB`Y(yBw}c&MIC)fNs3JvT-q3lNQM;s5fX`+#l&$ibC(+?BRk5v53e>`Ti7wNKY$5Ug{5x8==5syU*3FCleF7aO9uU<JtJtg&0YHAIIN(sAa95Usz(A$N68qN+9|l-Y%Ne;>C%Ij7B^CHWm?rP)SJ}e=fs05)H6tAX`x~yDn1=Gwx3TH8eBW`xQ)SwuLqJIrULMsMz??yFwjq;0HGy=vDchC%4TA~fu-KF!|lFKY(RV40~`ciBdviNInqv3fcn0pO-2yxx8+evGSJipm_}Z)nh9<n8|3W1X{>=(#-JMg!#WaK>lPjvNq;>%Tay#)YIMNW<D~6Im$FAuZJq8nh3py-6T~(EO>7ZUnA`*5aP>MV+_+@LtLg3R=ozDIVvF+Zaq`zwyuAIKd}nAotuk?5pvyskHNGSG)ln;N`~#F#v5#o`!wiP7SgS7ORb4KB-k{{IJuM8!CL#<0%c2b41?jeyRhQQ?w{d!W#tAu2PIsUi&O`&VF7aeeo*8n`%YW|1@Pc+baEP-bl0&xx?#013VbojofGAN|KEq1-D}Q`NH<rn!((LJ{ZUh;Mc8Ln2W}e7e=ttINoj$3wuJg#iu;w6AU?wn^7DgT>X4;rul*QX=*SS>p6S>nZH{-8sZ)^w|=-jfW8(X)n8D5blAd*+?ePpWlSA{V5s$Jy}JZmy>=o9f<q!vR&clJMC>Nl!NE;@);s|q2EyiE8rg4I8iTG|JZQ(sF2ZQXSBS!jkT7|HHN59=V3Y@Ghqr$>z1OnhmJ6m>tqKouN1lt&bamgf#$(^zD}@QYef^(^P~B?PX^9Ik`i<iOPaOk14`HE?#8JW2crKX~|QF$5=;vh6{y`hHkA(P}50dH*n5P6{<W43B6!;3Up}_p+;pjV58#!mPp(v>S7AB7XDpWw_8QrhNfVMn+xf9A5X_Ys^9(EFc#4f8-=8e@;yt`qfjgg$nH}j=hPd8kuT0fNKH-2C(^;&y63EN4*CPu@@|e9DAnpecRM8NmC-CJhYLc_lH=&cNjS`oO1E4JLNQxl1AH2pQ;(ApW>V9SfL33@|nf(XhN)hN>B56ZDHELhk^P^fjHRu2XSc>)Sx05kX`%18;Ae`s;!0u;SCHL$jj9S3a(vRfHXROi+Ah@3qXj@6&{CI1rRyjlK;gUJOt^51&SmU=qJ$4NMsa=2R{AUoCiKzwkW*eDbSRb=~2SOUk;Bk!EFq+@!x&#_|<Ek#Hh#+K!8V_S^3y#7x~$k)011p{g9Po*q~>wvlvGbv_K*w3=mJP5^Xdh_y@)dZr#v8EfbT8N!$1iq7C;l2HYsOwCND{-sF1yCKDsAYJGQ5r;qT%*b4;&kM+S1y*j2qV@W>xvNCxxW6KcN`y`oqPIC3CSX<`Nv4d+H5?Ks_Q8aK|b;Y-rK?0lCAVv=j1TA8tR@w~5=B@DVgVi%{>fYMA!8V{Mv3Vw5o7?t@r(aaG_yJ`}`~u|YV@d7e7rxPoeZ6w{x1c|EpTNXSI*IA|=$alDAQmQdwx*Lx(0t?VpA$Q|5`=z}B?#SFg5Re?ebHT4&u%3PXgq5c(0Vn+5<Gq6=L;*w@zRYUEU@I%PPE#M|C2=jJp5m+pY09n?M|SHjg4JsHAGvH95h*AsZswyW^=}-9!6egbsU#NfDh!q(CW4>tlqocyQSddQ#wG<Y5pTzj0MO`Gm$Lu!dE{8^M_5IkgRQ0;<q}4a?GV3#AJo_Tgp=`-G}Z6BZ~Vw;W7u&eQIZ7Edgq*0s>mjqo>6**+fRiYcWQV%u0~%h+UC8Fkd?>jOCy0fUk8D51_@*mXQh#y-*?~y`F&G+`J`&WZCFi91kmIWnqn0HbmgOF3v`MF`yS1#t%S(rXEy)Gfe7!e+(6N_B}vUB^V~@%5T-A&$(aK!&J%r#lkU15{Dmh+2oFjll=%>a{xhiOA_LQsyKvV-(<536&g$<^~Fs(on_cK@HD~z^y}-*Z>HUs$t=s&WE{S&SPeZX(RdsQIj80@pa>ip0@{EMA_ID}d?5yfM$zPcn>`dRR}_C!S<M4Z`QsiQgk;Pxk90Q$@A;9RP8WC}XN|1Z|Ljy<3#?y@1#)WG`#z^Q7lOsfn$zxjc{3XEaAt8mutcNxj+3`c2iLXBXly?{lUgUdBR9p}xFzUHS-r!p1rV+|fd%=dK0eo;;9U4+p;Ro4M}~YZvjmyNq3J*C(EhW6zLi-}uQK1s3>$qgZNnrwa4ihBgn`jdjIbq4`BfnDW9jzUw>mcSce@0~CJ$?uRF7`pN3__n{7Ef98I44n8fVlITbD(KuGLpZLD9-ujVb<wJ|LzMAY7)bs*}tg^FetKSDPzEl!Btj;dO`u4+v&l+!xH$rvrnTw^d|ZNksyhGJ(yDPoP4<iqMx_un95weo`J!7)3aucs&z~ibhyF{h2jsB5$&;aDw^<vhu-wW`LUz$#c9pz)At$&-HIl*)Kb)S$wEmU#@gUhL6uKN8V{E8Z!3%UIM`y4Qh^TVMmaP6pK7VDP~w9{?v+_=Two)B->WK6CK9K==0Z)oH&fFmQ_bx{aSOpkQkT^0Nv19N^V&X?qPIyJYW?@ITV>JtuU^XPb#mA8V%YVd|gU(glQ7f1{^2EliYQCj#-dtO3YY`T^@jI&SUN)jye}>CE~GgZV87>B6rGC|7hCI6gA25fMt9Aa)1AhhavhE*<CEWLk=9iiiD}{-B9tASrVgvar)sqhq=)DRo^(M6Z{E@esFUlRFR^ryutd-kk7?{1j4Rzz>#Va#CSot>1XD_950j)g$x<m#6@GS`K6>9#!ELu893fBhRDKbguA&;ZJXVVf%0lz86xfWUxe{mW-kco6%ytTNsteZtlzHavKTu;xiJJp(Jc-%Bwb%^3gxKG0XI3x-$r3-#iy|;H<8Z*e>ss-lyN1C*j1E3E6pN|`uTFT*G*gvi70bFIz+h#R$L+b2*Bsp<(d08GXpBs@HGcPga-$rrgokQ%|C<t%l17Xky$4g2@7WI34OT*02+l_JtQ`1YJj9JOGI>LEV<8EIqB;&EJ%7cEO4nxno-ZE|0|H9Gc*4hLie$KQ0x{35y9X&Te>NW*sU0PnGi-VQ@ClMi0?e+Z_Ogvh_bFh1MC71r?pFZl?ptKr6X0Rg3sRpg8-cvTaeVj4*bC93xyn%8JJ9&h~UsUBAW1xiZniazEub39d^mDJXI7Dib?>3M%6beh%tB!Bgd4U*fq4BDM=c_@n#U!KS9GZ+Zot<o%FCNE;u)37@KGP7J`NeeCMmu0p7y>={9Qp$oN(tFktk)Q|e1@dm@afbpnzkPm>%y%Wh9UDf!A1rflkJ>po=f3x-Q24Ww5?Ol)~L%(wcH>Sasi>iq3y$A9GD;?gE-FVNfqYY@MeG=uS{yLmuiJR**1=tEH}q4NPF<@yC@azxg5Ysy&nY8J%Qx6{$w!?{q9MnPTMvc`pDfSd*3ZYc`XW5HmXX9rlRYR<PuDQNjscjES<S8?ms4IA0ZK`dN*S(xvry++uD#b<QIypLOVH3zjJyq(?Ew#1f*K5kS5641QtSXxXSXIb3tdMsn@Bn?ck=<+ufiS;vH%}d1E00+$+iBw8S2KNnf4k{QQi`X*K6Tkj%#3BE<q#>Gdf9x%yvWURWU=goPWB%%JB|D&RZ25dtah!j=t0;GQoG7(`cmSE~L55fxL#xt&b(x#+R~oLEAe`(e?wl{#?T+GVsv>0SD-z>MGZV!C*=w%8LDV%eRah8XO)0CAU8fO9y4L1F_knjSP!cUU1d`bfP~x8Ht}(~cUCl^Y?Mf$96ysL>;ma-wzz*r6ii|+fq#w?KM%6*&KVv#+Qb9RbehEAAiK_ailU>|~v4u2PtS6~$ZF-gyj(%j27hT9%plEAK+|(A#;n4%}s*}!ayY@4_Y*S1?MS}#z%X>=S3cF8?Qs-#GiAo+!a2aL50;J>_n~^!3^%E>o`M2JTGFv3%gT<IZ?8GP7jCJ`^8H+>o8EjBe7GrQqsXEuGWU_v_&I<MTF6SxW9?%!=UO1AVm=S^5@_1-EOnH8i$VGga{6Q856l1B7>{#9SGO1sLnLB7)7{-z;NR~i2jUBwoWN)(0QUTZjGB4~pc?j?TA7LSC{Km%6@eakW+g}9lV${NA0j?n<&m0Y``-B9SjMC)Wx*-Iog%PvZaj1@5x!&<bbO!RT${{P^0S#(K_uP|lb$7n0|D@*8OyjpWEpB8+1@iVYZ!O7o2*%HV$*OWt#yJmH5GNJ#75i!lp-dh>^GgatCm5H_x4BhqDFghvr(j+2(AFXfHW-Dh?VYDLgP^yJN)gHQQV+>vR!%vH0jnNSX47dx32!NS@UZ>ehn3RLLCov_;HJ`;8R(r8F^ThRl^xI}NAvnCOB7H)Z@N<3+0jrmwW9$Y@QamkzuiepEs3$z!}2UjuQP_YbEc;|#HNC<;0{x~F2-w33V)WWgnu``=S-@-k<*r2E!YId)%O;s9e?MJ3j+X=;GzihmkH*sfkep%<*#x`qI6>#IRpSClWZTiLvT2GeT|n*4bF0mOM8<4t9?nAjD<GE*zV_tRr!cl8PsDIGXxr~y44AyR@DB*ZmXkEK~d$pkZHSO9|uB=ll50zgW7h4#Xp=UBz3czm;!M<5W1(TgxC}^>^%pTUsGJJQS}%U=~79Is2N0YOCDZ@4K&>09B5>3J+}P%RJh+BG$H8T7)j;yUwP{%zJbTa18gk8bnDP;RHC%Cy!?aF_74HaOt0T>h_8%-DwMKW^j8v|GGWR_%DI9Vwx;BZ&R)`Yj7?8As5tUxPpIKMHcGjG9iddY#{RXC%zIgKECtojC+yA3KIvz}SJhE$xQ}01PgP)8{ICM=)|0f*Um!^Co;vml^|#t+YltoEfq_#uNOa@z90otl&oE9-@`<7<Rw2En#tG))HPvj=e-oYU43?)zi(69K2}a~^=}Kw8y0qw>TiR5C{!mw7LJ9nbX+%)Tt?}!<V(X>Gs>KCXNXX}JQNy$(#YkaB<p!fm;$G3Xj|krQ*Rr(|s+U)unY_MPi(~ElilnuX7)vO!zjF9(&t%SSjXp+f<_Ob9tLD>Bl@?hG-)uizu{+o43=Cu0nD+Rjwo*3|!|%C96IS<?U;j)D23tBGa4Qn-EW_di!QD(^L|_oT{J}4y?fq7<kWVj_@GIEvXT3s3H8uV4j&#(QHg9m%BW3tYOsrUOngpHNUJO>-i;tBRqTRJNMbC7W@OtNGYcp^$=+V9;Ati9_Vi><+v;eprY$*{gVWS2YOW-e#3tM|YmU7Kzu{j#p1f1aR?Y2apJyuvMjHT?WTQt1Q4Y6ftJLAJtJ>025%7&9n9iWxOwS?roXPG_cGEJVTB8}<hJ$`XK48<HU87@V4TG05_^zY#4Q+nM*SP_fJzC#+g!5%L9O>kZ9MX!`VJWT^ILTxml42t&*Xp<5e`741UHQJ=EXjOBUN-j>+J-^<frM0?|r)g$fwOcag|4$!Q*Ddw{(VJL3oTiUc;V*$XXbVXKcn^i?+~dwwlRC3Apiv=cEu5j>_T3iqO|a1L2JKY~(C5CHo$=>>nw;FY*ph|hbl&E;ua-)$|B^Hsoo4i$O?yISK|9&$II|q*q<a@hbIUEg9c)AW#McC)v;nt|^y0_b6`8p&P*cH40}w_Q9&8zBuJ*@_Z1LBs#cdP8Iao4PQv2W7qh_RUEDn)O0-l~z1Ek$t=tePN*c|6dlHFiFcOy1|qWA<6`2fi>93lEuS{M)IM9;yA@ykhHlN8Ds@BC{t5m*t0oOs^<%7jfiL*5Bc?pelSU=)b2psYNQ-H0jI;`4TBbTzPl6L!w3R|y1NQm_lS7wQx{JoAq$_R3pir3Y}I1dPtf-W8nn*kc!{zXQ6jNl%h7f^)Q@>OaAVMpyVI*jUpFo3E<C#ok2?eSVh>)bb?!ub3#`u5$FrTN8^%i^ya=luh?|_<9N~zZU3fmH?n01h%9K0G38};YY!l`Pmqcptl-NQ);Ie81Va*x31Dd7J<_$P^}Y3d3@ut^uPzG#7N+&xD3^kMN4c*H-X_o0@7eL@3qubNmna;Xn<?3yeHQY2AGAui4JCdYd|Pydu0Z0C}>iDMigexki8DKWtZn`eQZ%!Ye@0*$$dM+CJ_!yhdW`zMOZ;;o+Cu6pT1UGZm$l^<Si%~-{<O)!gj&}TB}Xj%B3{sidD$UB?_3B6WPPC9fvFU2=>4mP)c-5K~)W{2GQ8>(5^K;SC4*}SK%~X@#a+mrbF^G$IOHkW^cO}GA=MZ3sE3lB!;Qra+@p=*PUmFQ|<baQ{6sT=t2CZI981oWBDS-xHi1#WVO!05lH^A+6br-!&7|^KsZaj@l7#+uRGaS+kX^|3HB(V$W!<THqinK5ig34E>PHf#NU=4UTjAQSyq&+fh3+9(I_oVYQWa~78|&U`%E>@Ehdf+{NFa4uKHChA~(xwwB-H_gS!$|zl0iAm!R+ZA13QNNW?KV>e9dZr(eWE(;I9REr84bdKA8>_Ox~LyC=e8BdtU(=pIt7Jf$q5ROm*yn#7)FEv3J-F0J5#`o+7e8KonPF$QINW*~svgvCMS2&1vBhQ~*%&`y-0sNkx5VQIhBhB1BHv@&>@jf)BxHVLPF^oq`ItVu|g;dlsBg#NvFn};n-k8|?53X4yP2ndv+VMy`<2Fh}h!^be|mW;HXjE7Wz6+7sSG+~S$dI7hBh>;AB<&JDm^eL&F(xG*w2INx?sh%l`ur9t&3g3Dkwa^<1EZgzpn!oZv60s+d%Bm0CiFVP~wl{|e_nTlDB-qdZVdLO8F@ozskp+^>)yabVs>>MZx~qKzH{C+RfQvK0eVN4AB1@*_^0c`v0!hPgD_L5n4sy;(=M&KKoSMlI0RWO8`)7QihQ;2eWkFGVa?>)>ojzd2vn1iG=7v&xy+jkSgIp+FF6Qa6GC1TW%At!A2+J|ox-d;v?YlH$O2c%3P^M=%g^-}Rh*;|ydryBlRJGLuM3y{}7#X`2{+!>nkok$=!l=kh0}MvYKWu(Tes+A_&XRwu9EM?dJ(${?gp_YkZ;F18NZmedCYy;<fBM?+in4m{tQDYumcxK&F8(rO1gR}&6N;;0P;Tc$KMiAo5_yzM(qWWH3<rEf4a0!<GO1`OOOzYi9@tWb$9oWk;q+iSSvY8OJaA3w<$=`s&0kIm4rz3wfV9qvjdC-bR%*O=t-gU|;rCN5uS79*8MXFex-$BmVDXTnjL?-0s^tXy7I^Ay+J)c=7&Qp5`?lVjauYA}9WApB244C+_T93l4~rqKI4Jw`H${eoZp~XkHVkS6hwrc|HdNQ!C_e@^PtY&rcGlqm5Iy-$a%NOgE7S>W%uzQfwZ?^Kf|uVbJDAJs{9c6X5;+Qy#$CScAmGX7MMTC&O%dEeAQ2--WIYMs)0Ch=x357IX{1xd^ci&k_2R6To-OnRHXVZ@;g!4<z5YrR$HJ=~vgJ;YAD36uCHRK#MOn$`g9-ad|AjT)fG<n@*ka96GI+4J)oQIae2ZBPn!LK`dW1X$sCw+or<bW#kX6_bHPX`Vq%mbqkxBU8AOvc!`7mp2afyhlBT(pKobh>~ce1)>4WHz=;*#<4@YDWdk;@otI5vNfK@XD}&wIsOuQ(O!7C4NAV{#~51-Bm_QRLw!L`H|YijK}AB6;JUWu}hxbQz8_X9XygGV^4Y4>B3RC-dd#evq25M&6j|PHYW&x%`u__XD>OjvbD0#B2PHpTFpA%br{eCwAvWT+at*z@Pi^oIjdf=aZ|HW2<XuvGuqK=kRVsn>_j?upL<EIAabDN23$AKw<-l1C1}k2k=_snax>4p96lv9@HqAvQEHHsF|<^b`}0mN$EGcd&EZ0Y6EYE$1_`KAkk#wI%c*4HSNqG5x+hq;f_N4G$k^T=}*W{+)g3JRdSL+Dq*5MuN|?=M!vB!A2Lp$)o4*pmLgB2RCNJe5Z=Hz|6n1AkQIC@(D+CDnyEP!E7l12f;Fh0JV3f)j*()C;4rZUqvugNr*L>Y%m8pb|2!L~nR5)#23nSjh(7jpEMV$firxvWdk{f^JRYbqfadJC)@xnDp}BBv7bYB1E{r=Phk`fWcJd4j1RXw<L0Sr2Rfz}7KwxfD*v?QDI{<JOjs+<&Y$K$ESPXh3fU=M1t*;9UwL{~&gGsTMhboWl%`(hLWUTgC%U{KXDP9R?9Y1a1@U5aD_#0-Dg)Lg=_&iAJGE?D0&`QTp--m_DV+$9Z%e6L12dX#Wm2VaQ0?V0!(4CaoV+{d*>}9Zf<HkQXthd`RJaH9AkJggHFKW8=Q<Pq!&G+xi+9QH@XEGH}e9{{o`EU@&3d)Aj@ow^nYY^_<df>Foy=(VKd9);PRB@kphJhv9r;bg&PH?mcLB3~1AFG8HPBbRSF9XGtktaFzD`Zz(9-#LMxXkwpvSUV+gOv5SfaNfw#f{<T28=^SQf*lo%RAQIb(lm}JRdO!%B}&-21a?4G}^I_`N)M;VNvMVy9&Kc)n1hdyRYficaLCPEw~uFV{|;@8tRx#U&ET&TpA{wCO!&v(}IpY+DS}9d%YkMQQ$D*cZhg&L`dhsU1nP{>o5mTpK`-7cR$g(jOR;jig=%SgDC%}!8zuBWF5J*Oz`K`AS+rXFeP*nLadDjLO@1V8SOG*Al0$)+-0KvG?}?!^~WSTMGH&|N7iz!c@Y`ag;bgZDTW`SEL4Al?5Lm)P^AEFe?SCP5fbTz%sUXS0x!Sx?<ANKru~odglTtlPs&TeglehHjUNwH`~3}7V>=hReDv4?<<}F_i~OPPC!=Zyx?6Of&$-bc<<!*_%<|=8(RIdaU}t%psu5Mj)tBwk_|imu*grvIRWypKJM?jXEIEeyef@*aHW;knJJ#6g&GUS&`l(AoZY6d3qrkazR>2890g-rd2iKm4M`9f)*9{E6+lu^^)G@b#xqPC=p49~8g?;|{d6w~FKsQx%<_i}~hy(9ttndL1iQPLa(A{)*Tkei-k$RO*Z~8<R9(Mq}3liQw{>c*imADA4Y%@d1$0pA}!*a0z!8b%Coe8X~y-$IgCIf6<8fl32+rP%l;)eTsgdI#QL<mt;65TO4$N_E;A;PQQ{rA}q6VZ5};CYbvmEDCVRL2mgMQzW=@Pk>S8;1rp%5w4?Vx9TXFLeTL{IAk8aKM9w(DoASoSF)x0FC|(7Ybc7t%Ui|K(8URdIa7!_KnNhF)!_Hxox%8)G$M|iB4XM6_K|LPjdyFHS+N2qO?JAm;t0;*qFd<&6~?<)inDQTo@F8bwq_RY_b!;0_;At8K5EB?;u?0e#b*8$(H5&c(#D>Zz7WvL1GN<lOuWuVE>Tyy&wd{Q6M&gjB*0!`xdxuo9iE5XinDj4I!p|uk(o+3WtnW#YD*e1=Ao+!1%yKda7BLJ~ufmmy1qS>46apeKo3B)8wn|P266znEdw2>Vw8bmg%q7t@2{+CX3Lj0|%Xsnk!1;L{ebtM;#3Br>W71?iv*|+@&NSrwoPqv$9|cKUsf7TF1@M747*TA&k`DBrl;|zp0?^$_&j=fbs0n?lxqyG@1p<54wE3208smshM8biMBw{;{dh2Dtt~NA+S>opDea3EMKUUWp;jHucI7h-%k^q5kccO0O;S;Fy&n&TMONV<N+ahgr}6w5W89Q*Rm-f_Sy|(FTIdOBdLsuneW$VD$Hzxs3fnzU0c~&Gy}XYE{M;x*QKz}qLRUa21+1JLWGY{Xe*&`9y`L7<y@~&@xpSnECocGg^Sx?Y9aj(FWF;d$0NY75&B#>ire8P!xYp47=p@>@!|nN638Dw4g<O@zK?P7@rjC~K~Rv$L&?CerRc_BQym&)NYsYK?a*Neb1g0VMY^{G)i##~wn~Ti%%GJZ^I+ZAY%7~Byv$Y`+wf{0Rz09bs~o<~sx_58(sP^~wuXqMz$&R(dG?=E2L2L{hdvW?fKYYJr#&$6sR2N!3g)M&2tl$<&o~M4vplMY&F0_8LhiwVf-{GtSTP(BEPe8JtK^Y}Yy9BC-+^k3A0!*P0vei6E83wJ?_yDu->L|~7Ch^)9lY@TGmMcD-WF;lhV6rUlz??ax7j9UNJUH|^Dl~96l@BMIA2F0CFSbzH@!s<t%D@<BF)V+)BOAg5?UI{7uZll;%<;zVusdyfAD;@*tzZ111JUyLkt`pBy07Jg|Yn*!igIb=u>ykj>X2o3OYuqCOQw$F#8~6U&COp{=`e>JR)FPa5AM?7gQuV-vDBHN@#R*UtM~R>&4<P5*8Kqtg;W%`x_tw34ee`1Nil{KNlaLiiMbFC-G7kE`X1g2bB$(&hVipF+Q|XLC%6Ob`~v&+Vd&JfhFmP52^pR1}0^E;R$3(eM*{1Kqjon<4-FbBp0ee5s+Zv^rnw_9AIue+)^ausH^HFyNz6LrH;Hk)U_wbTM4&}`rSBB3L=zQDV$}RGHW2G)M(!-6soXIc&UofFmMdo8_d4C0Ei1iRfhit0w4p1{UetEhs+a!pW4R`_;#A=Za|r3vlh7w+H<qrH7vNg7J*}PysjUZ%SDxz?*P^wvinis9v*5I>R86N&)y$mXYeAh512%<X;~3D6{byMK(d0C`t;H0*7OC78xex-Wo(L`?)g?~fF|ZndPE9)r{Sgk#oL7n&~>G;p1THF2>@lyhoXeC93nPf>DmZMEZc+*pS$EGyF*nG=0Kr1>QE2r!4oDm|Elny)0_oHWmFIBL*INLx!=`U!?o+S0p$YiRp)TFNjEl*T&1d^mC~n!_ojmA9ogA*<olTVqVv;lq*>40+e}mtTlFsp3D1ipb!@U0a%yk&6t38cd0rdaS`SM^?hbBMC0oujH!X<jN^u;Ktp*t54s=Zv0U+oi1s4bw+RSFzydlut-1gC+MLWIb=r1i-bF+z$L=B86V$~RoHU{jrX1UV!T`dumcBUod&xbBdR^9h1J`Mi%O=qHO=9s|?5Uk1L`H!N2h?HbA=tpASJtWFu&Z2I#>dML<4j;A_^fd2>5KKSPldesB{l(eS^@ChzE+w^uDF=LtU77-HeJe_vs6PjR6bb1cc)?Bkw;X$Q^*?HN?|mugDn(n1#Zkmj!cGeL$K#z`*0Z**%|nK5-b|QgU;}Hs$-%X5gn~|xr=BVMj5zl1otu+ljvWQthNQ+(F3m2QnvvI|gll|HHh(a^Mif%;B_tFpax9)n{fz=SL*&T-Cm&yA08s!~06lRy(k5LUos+JcA)k+Ay%2p*8o5SBDC)$4IZr|$5HLXk#0fVeeW8qtbj~@aidM=2jm2#T@qzM|7sUa6QbB&>KM4KFZ8&1%{g%L-bkU00B``wc28b)<!-oS7pp>{e0+6Fa+%V+OJF5F*FcdPuu-RibOH4l)^S4V~<(e(9yEO~<Vv=jXAnZVn`jghLf^~Ku+M6u<?K6w!bExy}d#6#52ot^52%p5(+>j{rJONM3LOLVesK<tjo`=VrPiH8k;y9&9Xm4tWs5f2L#dAx4+Xg=<-Ww4S8BvLZM`5sLDl|1wPrGhL(S(sVLgsIN$ZEk%FlHDPN`=rh_O`Rb4G<xY=m9!{1W9Oi3PPGxTsokQH#w%aTqM4jG@Dsn9;~VJ<m5yvZd0AO46Z;9fH)k$IDp}SfxzYA(h&zVB{&s3FAo7c>*Dgz(}anP%88*sh>a8;N}RyZg>#puh6fN40|Ap+0t@d^@`?h9RlIbYb}Isy4Qx(iu)a#R!mMjW$L3{KZd3k|0zkL9{}p92(DgmvVZpoY&(Q&EZoyAVA;M{VI(ZCPlj`bK>#dk-^PR(Vub<3%?9j8QB78tS&ks4IHi@BIaz^`$a%Q$znPnGoIWxUw`EqVBY?>(>DM`v!6A)+Q=hP>X2OSL3i6B!>OF&k}G4?&18A58XOm3k5eaXsbf?v(o1edF0tjq*vsKf-{Mp&`ty}Q5hJ)T+U{?NJ%^g|qWE_S|Go41ZtNnP>9ur6`gsCqUSGoCPm?UN<YobCu&9$HFLo;Dw0aKQ3RlozB(kzXKIL9g>!2r5s3Ot1C?J>&fC+GIK(=Dv%<QyQ}tw-erv3Ob;zt2h0C1J%}`6){)-<tc<2Z}jeWVf0f)2}o5u^wdX`yDY%yMUMiwnYQD#ulT9rV`BDh&I~c#YL<GrfzGf|kt(4Q63gS-PgHi^G*ZX?p@RYTEOQ!cscgoxVOj+D3|#EdV*GM@*x$U73Hns~Ido7(q+Vqle5Nd}%AY|T=N^i_IiwHDo@5mQ_&E#h-3GN10<{hLFTBq%hl*`eTdAwP)16?WJXefZ98Nildvm6rXam~K3U~s;v^>DoBi$DlzQ(ZZF9k?*RnHT?4~DQfHzUNFJa!K@ZhEptQGy~xhn720E-_qfs#MsHAim7W*{ToV%x7`+r5KpNL>Y)e`zQ9=pQO<Exwiz432it4puoBxhMPSDNIy}t^t(C~Q1*8G0UvfejK#JsPK1J+{)oL^u@;D&A@G6zfdOM_L{e~UGelDrjv-=DY>Mle`#1P851!66`@f6hQzFInSjH!mv0}G^<SX5FkU$FvM+GS%!>=Ne8hWEnCL~tZ5d4!iZ)m4(hPx1estCY)7cS0t{4s8%)08xdVV^}hyjBb2pPv@<?^TYNvWNW(W7PcQVNLzRt9-o#;)wXQ_eH3Ix?aC9J}IkfFT`=RYtP3DUYvW06^t#P5R7#1lqpnxy*gm+SfhL%<{BmX3}kCk0O%=#u3YMh1+ajZ8>**20+3CZH0xx!fk)?XA~)un3*aD-2?Iy@&A*pe+3uriaVif%_d3bcoKvy^ua9N(xyDr#{_KiQ8vinE62FLzwJSW2l>*zzTFyHok8L<XIWel9EldPK{izeG$Y0!^%d>odyR%jT8z&WDC74YFYzX7%$o{kb^n`Sknx!wnk2n@th*PXaq_C9yH$-yxz8UO=80JFhqvDEN7UezEY$~cD7OgA7o-V@h2^_*TJc`C%)sX&b?5c^*Y~%6VzR9rccK8_i#IG^n&g!?G0$R(kE$d74)nuiU*u0g;?(|IQ0UIA80DEkKTQQn6ugxr2yg&>rC@1gmf2>pX@xl<hPB0M=HI$5OE(wlI9M)1dF-189OPpBwqw8BWz>@WPERI=w{YM)BhuK1#e#LwgC@u6c^}8t8J2G%YCYitnVmTU(_**iVd5lfBp6-3pZ$`xF*P}Q4bWSH)xFgWwUyX#b+WrngcC;jFBSUPGD=l;56G}5}u|!s`zNQCUYlO*SkrqEcN{ulO6*VX}*AP1Q_TU}3v=~m&Y>E}-fsEVh0w(X@9J95FUduWQ<dmMqRCzYS9*HRu>u~a4VF{=d)<Jjr1EL&Db<cmY?rpbCz^N80G8-ov-g06gN~b1rmA!Jp3q>DVsa3fPqm=iLJ%A~hsJdbC*bGXJoFKe^HiBeNutAecpMAqYk&#ZWrZI?JdI>dgwhjVyl`gsB3Hj0doy5iq1^;0pRvZg(h}G-HvM6@bW0sXI_%tTN9RN^=^H%CG+`+=2vdXme@8fT7rWCVjNPK%jgH|!n<h<wbFR;Zl$FwDn%&)=bp6`%H5CB{ClxUTRUg)M1H8IJG_9x$!kO<-a--V+7I@SOVxc^NPOUq*cC5bGEce&X12u{Z0wg{@FSGd|%)MQ&p+;Jc1&fEJUpUkC$R|-A4lJFaYv;5pW944LzWBEgKDGe^=Kqx?IzH!y3+wb?Is9?T)m;<!@f;z}*lBB@Q{i+lAQqi^0x2$Am-F>wyq?jx2BSS?`?(OY(T?>jHRYG7txRMlB_X}K6$HF)@yq~k`2XiqOpA4@>KGW-u!MYIwG#(!50uDbJfh|{29ddk$aFpHS9oD^W3c11hHRfq{2nXgJ{msSy@&vpe`PKk)41$+tm7)*@thHS)@Bzj@{ZTY8kWH4{&DZ*s_)qDmrs_41EVedhQ5B~dp7N*Zl3i`44(MqrxFv>=H3w)<h48j;ZtaW_(bhm4N#s{lO2+MVUs!bt#QaZ-wo>2<nJpzcGzlD(w}dAK&R%~EXe?e~3qbDcL*lDsOa_R2PagE}2HTjvEqZWatkeSGOF6>~xm7;nne2gLY)+Xo`6}SAI-KBuVC52%L3J6V;?+o23%>DrR*t%U40Qnu6*64@p|YT)TA@YLdF8ANE@c4f%A_YB5Rh=JN2t$rJA(q@OfaD*=x#f`09oRcC%JrE%gxsEIbT!kVOs#x`x!3x7`=ez8OjHBc<>e1IjRN~j;$I~zpUbz<0KpO(7=nx2r$9%aW-Nx1CP*Oe-eV<yI$rTp)QTlt}0S-9jew&Z}C)a#W_?!;8(l^KyL>Jiy%ZjbDM)lszgbOx25!z((_Gng4B&_^PB4vs9mSW1zsX5oq-ysGXJN8E}4Zb;6nQVeU3mG4qvOxMHV|0;KKJ1212zerQ%<B)UUx_L=<(_JmYVvrxqk)#n71xL~v?mFqW<Px43NA*7#&37=aT~OiAN_+n=)n=b6rox7`MbDsEegH90>-F?=Bt9vpSnxY9ugh8N?#1juAa`TXfz<xp#5b;3VG0*$Y7@<O;~>3jhKiYVeS>g9{<K#3hfjj=`6bG1RHOc?+pH>e@!Bz&YW)*+^1pX(|9h@RlNm*ciFa%-GIr27tz8EVl=B3^_4iIM2y8qD)Q$u;@sG6OU*P*wwl?9uX4SAKD{4|jx|4WonPaDL^16=k2AFmJ6XI8Fwf)Lxe|$`|Z$cLM7<0<1R-&lB6&V&KPI%NGSPV*DtJXaJBPf!GC!nJ;fLKtQ7q`yt?rWvSor9QA=h;7Q}9RwYu8IdX}|V9!7+gb5$5U6?>8#GRQE%m}Sx(r$i3)zA8)PD&2u21I4j3O8CE;R?C~J36qqyYn$|V2;y@ZP_!RRbVN$Rks@|VI_oB@<mK6y%u}adqFwe)@j;g%;a#gdD+T<;cuSQS+W8mX5Qo(vpha5>_=OkTwh~O6|$2Rn(>NcggEhA4+iXO7!*pV4X=X!a|*ODk)2u$C#v=vqZQ=HEy0eE!Bn&(jlF=Q=;032rgNP$j%{h5C%39RvC<IHO%2q7<Q}r+>0<_D{TgNxI|ZzR#o(ywH){25)?JH7neYu22mQn4rl4!p;KzJtTe($M$}{lYss~&6$T*7~o*ezhV^pewVvDYwnmZ<v(_sJy2bgwL6t&+{-QfeH?%)Ukb>Y^aQsk?@U<r0do7IlCkKh6C*)AqxDEd9TU$D6fLu}~Z7%%oagHx=`r3nUC!>#?au}`F}R^9A?q%jil>J5N?36NkJVGM#LfrRn{L>5rF+Wktc4j_<`p)dLYDEr3uC-xR*feqToMTgKRVG{!*$aZ^Gex9A33P7T<gv?2jlVpi?3#cM8VZ{FaNrKgXe17lePzx_V@#9t#bYyeLw1_#o?f!7Q3}X&3Q5)l%`PYvT__SC?Me?csM?+0Y>c5E=<e%==gTL&mZH<`ITN(#TG36#=aZ3SRFh!I%gZ;bz8OL;vUkQ|}+60`zF$)toirh{@lgR82IC4~;5VuGmag<##+Ej}PEb66_`L&cgp!NT=9@+i)RT{+F1w6oJ@k3;P6K}v0)cva(QKL73Kfi?pc3=G#l}#Gd@x)z;VpMP-{b$sCUDnO8gNGH()94N8;*T9u8d#4MP6x)S^drXz@gZwF!Kg4rD)EhwtSC**kp+c~wNRd~eunSfnm7{ui||*t4ecsD`POK2Bi@{2^e)IhOMH$RHr%KT4*fuIxRcPzHrQgz8KSGNXuYxva{P*W_-wm<5%Pe0PL~1zR%nDaTqtA$Y9A9w<z6WD#Cadjed78q$3H5|>yYe#6ilJ?(vqIZNM1J0xLc@gFa<@K0Z7!H87=hFF5u?SXzWd^mqZSjngJ1!bPx8~+5dlnuUyg!8mqur07WE#6(XSM^=cv&yI|nudXA@^M!5?3wlus#JJJ9^RP<YPJfb7{yQDXAAP2aPJK|?guQw=)*>>+McNB6#PyPG1PkU)>Wp~s9Lg!L7v<!kpCcmfeylDJ?7vi-Gw=!8}-9iL%E~x}Z^xr^<U?@97qF32Q3aR79Jl_+rnMSXm#po6>Fdw<7BDrnEWEh;Mt9yql0nsxsA|$0X#mTn;hU^iZ&<wugx=cusA53ID^rmoEqwd<vxL%^oTGJFJ=@52G>Cx9CsOMfgd+_IWDaj4gAl(QZ)IhyoiyZnbsurc|1ZimB7>Z&gYl8VllGAO=0Qrs|v2*{x?p?pTCM2pIjkOw^^OA`Z-)L`adZ_3#9WVJLN#9_6&qQZ<le5l+mL}!E5@4hQ*=fZi9Y7yqz2bP6l#s;c=Nnena(uE@L&p$|w)-Aw_|f=zn@FB_5_85AKt&Z?Rfw;$mBSW?m+2-(D}s+$_H;|8nX2)MdUNx4t^I;bh(FI85$CwU0^T}0cd6?^3vr$~Hh|+!Y}AZ*xivBx*d3zuZPSB@Z`cd-is0ST_<?g`LemmaFmOGma=|iB)`u^j3yW!n3LAthYc}e9zp(~*=G;@}4Pp`QL88u7F+WS_Yz?4H=rl@8IH8+L*^?R&j{k95EnHODFi9T(SG9v8jEn@kRv{^G0wu9==n}^xgTLC>Dop3q@dCl4bTSkqc3G%Fk${L3{l}@MyY=xlCc3$wqzDsYewpu)X*9E%VNzNHuvGQRK!DvSS(HN~GZi`R$fE*7@ZD{$8>KqY#{W32NhEpixVp0*ZF@DsL|MkU*rVYd<a4k5yxD<Ncc1hL7?w$eRGza{JVbqiHoN@}L!c`GM*P_1x8QObpsG^~5I=eZZ7u-{col+z`A6dfEIkX|lcIU<bigUrdnKbHraIuEp!e5EVjNV-lb)(En(XnU$g66czSY<X_Au`bx$_`;ZRf!>A3VF*?pJOKEfKqErZzhJJoqy4F^TKU-<E+aYk~ddgV2ei5*Vj2Bh8Ul=Y0h-#T0qc`BIarPl<Y48!FPJ%evc~>XfWqAI{-nrY-@Zj`+ex$>b_J{s!|}_<(r8J+Nrewn`9~BqUfzp?(%HKUSx%+0!hqyghfNm0P!yG$K#yF|ngs<5MvHFIxM1n!Ry2?{Y7JkZL&UQx-SNzM1`qbN(>Zs;S2EATe?d;XyR<&L&8VD-<Hiysw%+g`7@BrO4p##Oo|G|F~M?)1-|a#;o*A8iGGE52Jl-hqfCr7Tic@Wt$%n<SbZH;etR~Zn~(?krL7KhEvdU+)vZm3MJaE9M8m7lX%TXP1=MSY}(B-DKJ^sg|#VE7EmEP)l&waB;3@xlIM}BaqSQ2=*A^Epu~WAU6>jOv2D3(Im921iqbkgd^}xOXGv0Rdc8ebh~QI(4s=9|(*>h{rlql7s7^3}fR~)DE^#tDB&sd%sgVVD_nJ=uvU3tmBU`6|e1kE|qX|fyId%QkOxPgVTKRkmxO?9@3WMoqZ13N{L)G?nib$^`8^vNF@37aWL(&FOd?qy%P{XycTo-b?9459~lRXm*a^fV;42KMh6!EZBo2thFXFEC>ZVX|Wm$^`^sE=jjSyMzu#0PUTc^<y=$D%irJl<3y{$j;b7Zo|toDALrm=K3C$jDhSsU3R>*7ocGhS+`;d~Fedg6WT@us#3OIUbb_Nd07V3Pe7#zE~;QP(`jl!W5KrFkCs#gf_fPV`xW^QO1Xd=<6Pz>Se9bSq5E=I*^p$Ke%|;7H;Y}u7ooCc|erCF|;`;ys?0TuIVrMc_lg=RW=Y}KVr~b_k?i!$~16_xJp3&NY*U#stM8*rmL%Z#WWx*K+EcE0lL70h|22TNq{MTT`ym+1Rqp2**ZaS%T;t@9V3Ow26yu#n?E#OLK#?ZZpBC;6oCI5ilYVRP!;G7jz@NLP?}vgHyD#RAI96F+^OKzD6wV^uy!Nk@5pCY)Nog>K2d(LVf%ax1mOVDE_#TK#jZjqzqYVz_p?<IidzZjB!W6u<hDQkI{*lj^!yYS=NqA$;Rrk#x<AxVU3RK?5OMbH2NFzi1E7FA7l~V_?dby@R{v(g|2?GQHTBPt903aGUWdRQS}}nP*YL)2m2iQLiPT+{T+WvV^hRD!#JELxvCKIU&krX--6Z=M8l`G$5iEWNa0&~~;pV5MkK$ZTLzcY`7bbPH`i#pUeW)<hH0c%>r6!0Bb$f`ACOYXh&zp8v;g*g>vbur<L#$Mg<|93KO62?|Va-HAASplQ@6~HIT9i;UqW(^silCe#_e9k)7yW28G?FYb6*=6at3Es<lA4r1R_dlDuGV6r3oc6`K>9<aPn0G~6cNS2;<6XisOCTX<=`tzZ$;e1F2;s;)4Md_d=Q-SpsbT+I2>`d6Rzv8G|OSESvIlWuN%+NXI+l4P#a0Yl*~q!#C}YkyvZ@N;}Mm3)%YCAX*${VbA+<#WrvQ+5zZBe%=1(Le#^*7!c(}3r^XCY!8Fi3F#1)?wwQEd|MGc<NetHrj#U_&K>)GjP71IR`?@3oWWX$to>)#6c%)__Oc~e_`!>0VID*$)XMz)mZ_jmQ;X|ES^SjEKazq!pGsH?G`;;!k3b<*7;V@?iJBb60c%QrWVGvpDI(vs|n(t4`oOH_@c0n>ctJu>og{C{RmN#8YOcqoqGFxp7=P>N#%7z2hWXFPw4V5P-bwb6W!G?zz;3CHYdu6I8Zt0Bs^mfNrukbS-EmnhGXW0T?z1Ehx`FBU<^y`vaR?L0(-OW&8`Uw&-m7T2TtGvx@>T00UA(azTa+%d;0!qm>ZQbaHBnM`z@o9=N&CVYoK8%E1_FA5d8A;~F>j>5DEAh9aWM4e@!SBAygwpl|ZzwbBS|@$C$!@FIKM<@IYeA{pZIi19q9Hbw>ynkkhGt{)`N4DE0{OKy9<YQ2C4g;gak^}Q#RjNn0T!GMOAH(kiaeVoh&DYm4@zWpqO(KB+SX`99Tnf$$h_DN<-^*O)+xx7>kM0T_o@cqth^{oTkNv<=cK>(dbAn-nkb&NiFcKno_xk}tG~2cXO7?R{`?oTa}%*>#U185Qx-?4WKZc)zp2n~1S-N?Z4_NX?%6SS7B1ebtRp%DTa7BG#@K?K{5Y^&wFM;OW#DlV2rd6{=kRpH7N4tUtlX#bu+{&D^n1gFt02Q5vjCf76zp+ED477FCTM5mxe4v2#M^eYJ5?wasg-JAp|liYOkzG()7gAMtGTf8=z%9>{r?&Z!E?!DTt7U5l#*V&hN{3En%4W9&4SCw>{3b5%RIAOi@{cf;7GY{9Zxz3wVa)^ek9Gk7T|GNOFJM@34Kbcv*w0>dVFAx-_)PB6t<jx(6kW;&T6l1k|S+VcGBVvlr-AhN%MBAG0c2Zh>+)hD<oieSmR2yt@vh4$(z+vxCHNTp``(5eqSSsni9A;IgY%+3^3@>Ax&dUG42+!vMA$G>6h=@&@Rp77w*1f=D~IrzToIE5444FhSWm6pULarstQ47MW2V8DQ96VhOcoX&x7w?_OQcSI?7dDm6D}+8U*d-TsEqR8V1D2+d60zh({sMScpn_)aL>mzyzi-^L$316^JTNVU(FYkU?`fbV=~wDbMk~EiBch7YWeK+kEN#&_Vbc@tGc2%yz_d56UV9Wy}C(u7D{}S301TQ<PJs&i+3R@a*0YC5NGpWkj}5%OsObDNR6nFlhT_hK_0ih5&N_X#n}Hwa4yXv+8eZ8Pi$j0{+G-e>YuVv)QPPh6sfRDBwAP$SCT-DCo(&!c^CX19M5tduIeh7rkFpV+;u(#EcJ&6oih#58Qkp1|!qpL{Ai{1I!2FFklZ&9mOzex;zlFJP`^)2&p_!geEB-&U&H^NW(@^g%c4lScD)XEo^Aua?~>tt)FXs-2W~#zsZ_5cIz0o=KkJwWw)uxZjDd--qVG&68^ht+sDqg^`CNU-;iR0m33_=)95W8w)B!~e3_GQa<VGE^LF=Vy=)vJg(V#%kpVtR4LIt-$T$-%3SuV%BGbtVWMc5$%8kGCRoj_&756o%&AU#Y!(>-oE#-x4&+ldD@^@>?*_~Imb^EXGoOju+rmwoT-C(q-b2W{<*8cZ3QcIeQ?m~X-)~D9(yK8;&YwNx}_uJU{Id!UvPQCZnO5NqC&P&^U|NG~g`#$5%-@e!Wtef);YG5NHgB%<d8U_JOG%k}gB<V@qpo9j+d*`ij)$~v(z=RZCA}$FmdD-&oT5By`%<iwfx^#{IpSrJSF}dmDDR*-J?z8uHr|z@&_uV~}Jzig#X_&g7+}i%x+p9b3)7@R@j=fA~u5;gKx3_9%iB_z%IUJ2pQUKFn01y@+6-Z=KX&MAUn6vT&PxNyCS>gyfAG2XeGH^0oEOWm%CGZsh39gIRK<o%EK?_ZLh()ae-M+WG<!P)pk@SqWdoSI;L}Mx0IE)%|obY-JwjJcKZxCtTg+~Zx1Fq6rP?|NHK-3_oaEIf1w%ih8fVf$Le5{xq>^aU<AUAaD5^}!Jt-CB!s(kCxZFnX87)IqT!U7j}vJQRx^chN7&MiFYMHM#ZRF`ztdadEr@T}<P&$U^xMvI4Q%rF!74{ddfle|RVP}+wpgLEN@xT#L}E%)-P;z=tr%Pj4Vl^Bo`dir~?tSOFe(VRL1!<7FD!{IHK0qMCB)0+oY=S;PZg{0<F)*<D`&vf8fZr-vYxB(<o1Z4^$4o0wja0$)qZcgAy9?B>FSQfz}XHP10ah~RiBN|e(i{+_8d^6E(nvXb4&@^vH$24<9FyS(e)$wjMV9kuhcB4*p0lhweVx3J9T-hNUR1`n~2$4Bhn|g*S5{{b4NrnGI8W;=vv+J0TZ)^Ei`V=L4ZdAIcfn7Rt2G7GRTo3QOo$$~Bdz}G)-}gw>*3)5m)x^8$cXT=lOa(7SPdT-#;s$0^puf8I7GgTk#pbal`UEmq0E*3xySYxIBT%nZ6e4^ZJ#9I2R{~(W#xhW25d`}wGXs^;4<`F5Pb@O_wX4JGXd~tvbQec>dB^SAsNnT{kN4xfDXPVmWt1=Wo!`}=>P{VEazm+#&_|9Gj~l<KYRR#`ME57KhouF!G{&UFiM$>V*mKX=!mx(V;_i~hpjc<}iE=Liw*4?;qL#39izq4KDA5}<T^1WGY?<Lk*Hu86VrJRM{l|2JVENJNnCLugiT#5<=<Hi^4gvm1wVhu%GC{4*M<HhnI&P4wS8d=LeVa&L1_|H~1hEbz!JY6jbS`TzNA=4;I5}yiHGO1{#dHg)Pd8&5!Ic5v{h)iFi^2kHv4FJZGUy&N&mtAW*!%%0HD%O4@o8XVA*2eJ0Pu|BmnLT(CO#!FQ_>{k9rneNw14oM{3Buc{FJo+*mIn1H*<UjK1;wV^sLa#Z<>&~f!R_vlS;y*j+vk$$vASBZ3uK-x;oa49-khgORo&#D2pA+1;)bC?!z(r6@rH`4D>fho)6*oT{xO`rAXl!3Msy(ZfWDF_c?@UZG$gVu74Y^*5;jxrKH=&!i5LX>TW<6N~KLrkXfLo3L^!WH-__gWQvc&O3Un@GN5n0fta!!(u`sUfcCB*voqr$-3%8@R{0bs^B*0n>z9B7NO)mjHqu3Gg#+>WjJ;ROK_+q5l9Aqp%XQ%Bg!z&>jXnfqtQ$e&&&$)U*fNL~7$-t#l8o)-*lUdM^)h2=dho<#4E?}PT4@MkW*0CJ!=frpt2QkrcDiqNsTR2>YHkaDsn!Lyn$fTofhhEzCsO}iIsxa#+_92C4s&xS@1j^{UtMV;-#{7Du$IVI#uJDJ;x7>3bg~HxhN?zaIX1GkH5$sJkNr~EpSHFunYYKZp^Q@A(@AOKfcPG5KyTS`*^`$<$e~5QlPDBNhBqDA_RF@)QG?MRed6L9RyWh)24VFkc>6{+rKA;i4r$xn=AUp*T>#Z|+=|wv>bX2eMG581v5ZQCU=QxaFj5R8#Fa(YjBD3i3NOKg>ZS-WMoEt2Qv#q{<-*JyopYx6Wo>@Un&}hm84$#?XslpiUsPq>yJ(#_^?(f->LQUurOwP^hyQaG=pa-wOC9TbJh2b?pUrzedL?d2=*_Dhfd@!_9{mbEn^QEvc`jEO*eJ9wW!{0I65tRuA!;fneL&&yGM#rrLDzE2CD`%lR_3J1d@)ab^phU`<MFH3TL=w**!Eg#GC1j3uG?N`y*RSKWyCbt#*F~<&wOJfhc?Wy7kLBb@H&<T(*~{<DGUf*i76_ZD<I1eZ)3~|iZY3O{!Oh%s|^LilvS!6rp&37u=l0u$8?osB-OfLq<zO<6X!$*PY983DZIu;6Oyv%Fl?zZAWJ&b8N6^-<$Nu04&xdOxqtg&iT{5)a<?nOfgP2Q08@2kW7pC^O^$W6=;_8|fdJ#Bx~_D~0YT@t)yqT3^T)!!5v}1=4B!ta2eI5n1Ks4Q)mEhSO^H^QXmP8kYeIt?Im0Zm6EXSp7+L_&Cv~NfO6U|f6m!agl2K3-uWl?cv&5=dfx?1V!8x0}mnZcoL{w&WwlL8Zacy+kz5MH4QiF_TC<`Zp;X2uaod9Z(yL&^09L!0^eR@-dAZvsO8M+E**qHG#<=OuNN{((}dnj3W5|UQkeIVA?p(5Q&1u2}qsT0cw^m^MoP(A4DonHO2f;8Xtu<7X$;7%%99WcT=4h^O}tm|G4DDpIAM^7`*OyhsZpPG#yFm4x)P+33v=<x}>DyI4FdYD;-X!CCW1w=6V<6gzrNpd-&D<$#ppx#B>|KEgrO;CZ#;%f7__5jdF=iZ>Y!P7>XCvKSrmdwT8CuRSz{ZmQOJp3JJaLdy%Dn&`&F)-j5-E;xCed6gJM;lgpH^h3AfSwFi@R)_J%r*_d5pP4#Y)MC~I&!L#jxY?))n`}1?xru%ab~%g$N+t(-xcGH7V>#yGv1l)zGdj5u#AGz-6bD+s9AzB47rAMl;FSxT)F<<3DHwB>!bsR?vff6MDd7zJaTuL%b-Lh!C7VUDHu|ABm&&Ipp{ha%Gf-b9^Wf4{rh!AO0`JPnT`n8Z*FshXeP8kHw(L4n=iT0EMus&XgL~nt*l!eeH=I$!w@r7#Hd3IT`X4_r+}P;92Ep>;_@m_)sp`>P{!q}G$=cy5odWE2N4EP{-#ozq;WQW)ug88Tfw1k!D7nf3@mqCpWL~SLxmxCnXxXa7&^l6l=8A+98~krP}e%`F&1L3U9&{4ey%!1Ked#R25>T~@|_oon<Kv#7?>AvF~Bc+Af|CMMD)tn1xsOFI_w!DjR~EfC;{VMrILM<U*w@9!6BltyL2u?S^e+Hv1EoNE&(T+f><{j2wTbaH2^J#D&O9T8WJ@zFDho3s>1Gn&$p^5OHAJwRQ<t0zpw{%i}fvGGCdx<3&w1pPz$qY%0L=}p1!THQmcIB$;LIg3O78ED`nPy*4@HLIUNGckTA8ES1D9vGod30HpmfWvO`<1^2ngv5(jane7U(OAlb#yFQ1xkjfY0mf{WFocw7;A`jQ*WNA;=DA3wWsJz?Zftbq8>QIdMJ>kBhHI59r_OVaoQ{#5jILgYz9!n?{{G@|Y-i0&W(7-OoS9tkg^a#)Pc>s7Q|DLd^bE7b`5)qa*kdz%uPqdG(k`?<Di+}~F`%+-{#aK2YK5i8I~kCrFMaUSj-b^^ai|DexulaXuJaI?Ii-l3~TEodcqOiOxMX?U799Nr==kf~&>#9+@I37cGKdpe{k+@^d8Ej(Ws?Khcsw1K1ME_J_gVTKpKP7`>c(p=R6VQ{mt)oo?sY2idoaR_WJDNr-CVA!Ij<myFfa;?YN04}6TH)aLSWcT?@rk;dp6N!P$Qk|{*$8ekuMXFzBEAtlCTDfK#z(-{9UUb&?7YICK?uq*aoSTBsJ`4Ke%VIa!75%fT?t!btlKK?mvUJ0=>yJ1Tf-U`0!)Y=hH9&#UUH9$%JW28LJ&Xf#$sc#-9}VlyeTK7T#?snJuMV_<8gG^P_YyQ~qFvgjyENBDY?Ne-1Lc#|sl|^gi;`1$wgO)g2{bR3#f17}c5J5SDf@*!9TH5>z(o=h^N|LAkOsm8kRKnkXEuVU1+0X;((k?|Bx>Dfb*Ken_0^PhN{7h-lC^MCA<riJda&$~y6S;ER{}lJSvKe4p+F-JPR=Z~A7ZrPAS$LhlXF1Rlx&DWf4Hj1(A&+*gAD0qq;(hqFjTlw8iBl-AwYUJm4zzQvDHZqYrVwSmaFIc-@vUps7zCGWm~ZUYv==WFxV4g`~s~yQgTh%UhQ2~l}*{x2{S_R09s(K2DjmqRdLO$Mpkp7s#mG;(}#cNsJ6<V42Zw7tLF^V%T~Ap5ZImedT?v9a_yIU%g2u+J8G|SEqa0Hi|sxl5XHL#%DO<iG^02LB|~);u$cXVrPWe)IchOk%fzh3L)K)TJrOT;X{QUv)Bdwo<XLkFv-hO#aH~VHP{P!TBGj%80j=aTQ&~;T!`D;F;E4!_QgBChBH)@Y%QJQ+6+@wEi@Lgw$(B)Bj~AxsG3X#{MLyfnu)&IhasCx0(cR>`%7})&6d$~M|99U3&<kQ?r*)^s`ZOA5x6%;JT8TH3s`-_kmgi087~2>5Kr0107~rRWAoGY#ugnUC5AA~Hz8WNqhyzLsIa2;RNQ(TMwh9FRsBN8cTbb(r`Q$Gb;Y)c)Vu89}%f=l;-gp};6->fD?`we&IQ*dzM%@m=F7T=2=YA&;2i<<ovB;4<g^VJAsDj0h1(EX!M#OwQsMX@*<fG?w<srwo*RZy6Lt27O!(FvK6d0uA`vzBIn;Yg{?8gjD?+TxEw*3<NG^4W^jeA}of0v2I2_Z68v1C0qq5FQMfp$MG`QeZQEG&0S_biZw;d!BpyW!EkSu)^1J}uSR57D$$!aWN%x~6VAoGW;8SEStWm@(^dT$K*<!U!%nTEIct;kCDfB0HF@FlC&ivyIVp@Vw6pZCqOQ<39p-F<{F9Serx@i44FIKDy@1xI(#++)-Icg07(36|k-ifo|gTzQM1S12S8ko`SGDW`X1J9g=5TfMCr8gI<2>LL(G3Y3w&;(Bo)Ar!n`Gkcm1JQ564J0(|cwINlDYL}6gg;KB$@-=JtlB>O|&2r87~<O|p<AD=-F@WKwNz<oCPP*hBB#21nzu$zH6LSU_~P}HajQc%UHV;}e&dxE{gFbjxb4bwJjXqR}>Wl7aH+Gb@`iW4hSkfS}-NE7R}8~oSmybQs|#PEg8gfO(yHx<-OYBYG0%nExaIV(<du}~e-^>^@+1v4u;(qfRXCOl&_Lf6%ULToY$Ia_|S(|a8TrZc!>2*yoO!{n5lv~=~ve_8Ml&os_f#J6oBGfXu`3$igNiZ5emAgSE?E3^1CPncE(nqY;D_H<tG+upLUMgf{ndoKE(=&6-@di%HN4s@8l;D~1Bn=sAmHHvsM7)r-te2*N9!To~+3rLq>0kF~bK<T4kEhbf)?X+!=;zA*=+x6aJ0a(yY6fXCNz1*empsyG8(LLeP&WHuJ{#;o!uv?5POj;D1O;Y_Hj@umu+atm0oov%sWm+IAM+H1(9;}A1)&1x|DIiwOANEm6tRlx2n^a|vDuJN!q#L`nGu-z_IJw?YEJZtaN@dGSW-y%lv}f$)I@RrknG2eW+lw{|GX`x-2DfNr(DXpmp`eL*XQx9yl)13bi1*~=t94n6G)V1@kAp~l)FgiDhYsJvdYF}BvI`?5Y#Dn#QH|BP!_X0B-<B=p<2+iBCR)8T=WXdEjtRvoCs;MK!bMq<iD5TfwVD>YCebhOt$_`_@hK-m;qr3-JY-SrZyX_BEv9Y5qBCt5OJFY_2r;paXo{Gj+vKnW{0;Wc0~HH;>TiK?F3~o%WtgEuf5?*yg5nZ4%#9C<`v?);5PFGRFsy8Jx>G~(l$ask28^Wz`oK!1j3_Qy$){byfU?)cGe5~n{XWAmY2_YOE2#<Tdrd+7uO&s08#5<6t2s&{LbJhuP#LtLRp3BZ?Fu19zDg?vj0N()wwfvgHayoI<r$eS)tjKEd0b|%o1#;I5AJ{ho}E+%v%|9W)W~rj!aTa_r6GxBwyWAFk2apX79B0eC%%p$A2ByoK|aYu<djcT&`;+3&*tg56OP7dz9wjF!0H_g!h|W%jGLx{WB#e&fO21>Y06rsRA1*7dM#R|)OyFqL*>{;8Yi~2t4U+pRICQBUb4v4)({reKQ=OHf<%m8Pi#-3uc~nzoXr^d>H_{7J%>fd%wjGEL@xDK0TyshvUz3<uZS)k_%nx845Jn(lu^_ok%3FWe*zanwC;^dZUlsLj!M9u7U(kGEZ)OLrf`!sENG}>%Xdktrx2IJfBd<`<73AiexS%7M-f4;Hp|{LnewkIM<d3_Viq??OeXQa($SP(h(qYaI_jDv?Y3kmtX-p@;Bc*JlKHWzpP{RaFO*)z9RyT`wGAW*Q0pq8x5gA83Mf`?9R~nWP~5;oN6<<x{k9Grj&G5$i$u-0j`Z<<lga8twq)K60Fj5mK;mjyp_s~;!R$sMCtS$UN8?37%w=~M1Xz0`|5*a378k87Gp-1$$5_Tng8RTCQBr?buQ~BF^t!p%SF6+>awN|<3zF0<f4sw7pyXa8d$>Vt!Y3k=q2IKf786vykdcS<>A`zZVhuze7StibA}*B7WbGZn7T-2_My(E3!E0;I)dvbLkUV}q`NI8qHr~z3tQ#bS9t{(m0%KsfFCK?hYQWyyA_;bH%EwReg2=>?6`KFz7WCE1DWV4!sXgPciT*uvOhXJBXTRxsP{6&j3R|_;XIf<NVH2y}p_(g0x|UWQTH}Ir8tN&=B&uW$>MfQ=X7@27!Lsjr*W<7Ok6BHhrgkF=UWaA0f#espS-AvVgO1`UecHT|3iakT+!eh!LCVk<HYQ~;I&Lm2Uqv6P4ed~D2~TV5`{Bq7(?NPCV>%I~<vg82+f36{>cGnOXZ|pdh+N<#QIH6NTn;W3mZKHVjPI)act_VijI{N0Q?}+4XQ5#_mImN*^kh{8pV3R3&?@of+h=e#VYe!KH)AWXMf7GT{ub63^7$TsfU{wIlH+KTX`{V7sDTFTF5{Uw6ol21c*pAzVqFlGo#T}q#q~oAW>p(R_AElzv<CIH^Qa4)KWm<$4$Q^%hyPc+`rK~xz^(S6M37+@p+>9Krs+}G&Uu1nGL=}x(QIA6%&n%2O6BB_68%`mc^_WeAI+2Qb!G4fv6c#txGs>emTyw4OQ)y3!;9_}Ug<7kP;_+%PN%TW2}O`m;bPvU7xR!Q(bgH*;u4KJMKc)`VBAxw_1}*Xx+zs3HaH9FMymBHbe801T}@QOn7Zm8AkCj;Rs^d+9p`I6<f!_-?#946h=;$vK0;0gbz5n*YbJR`y-}~_`~Gf}4DNUEU{SmA!je&X*^jKZDEecBJr;tTZW3g%Yv#4bwhw$CWZn$yHPU--2?)RrhABNkEJS!V;Vq<sv{oxnO#eY*jjF-~(v@o1nXgi|3$8_(LwiL`6a7kSf*7St1Tq>hs7NqdQDPp(up<+~rRCEcO~PNN+Q0cj<LiN?NrgVec6wR?(|yY7(sXr7nvoUHmdA8m_TxpY9?WX)hM^<k@OVE{M5BIOI#uoUUH!C=G8|gv?OEgm;^|ly#fdvS`A`>3PXh=Pn+6iKKL;eudVdqHq1fxJU?ARduF_VA=*}1@jZjP@4FJ_3+y1lJj#znjS=K@{DK>wl<k7PUN(t^#c+Y!>SJ_Mwj;0^k`D~pqFVwDJspAnDt77%kfl0V!g~_Hf%DgLyP}!jKZj;4d(9-Cckd_3Tg(+9s9+w@63`w0%XQa#{&Pay8K(U<cWfFWeY)Md8i-O2?xnQ7YOwT@K!Jyu<?%h20VX1Zs%kAb~jH+XsFgtZ<B7a6P!PwsW0At8?Z&3`dUcecR=Bfk4F@FiA+;;awTfJk@gT#u|xsl~X{4oOo3T64VI~*z4=PA64fdL$>#3EX-{c!KZJ;Lb?k*vU?SnK$jimhc3d|3HfYp%<y;=3@IDdf6@|4zU1pxjf1o0G$!2|5r8l_u#*>Dav)_u1_%F0^Aw)P#4?o#$~(zswXIEE?8A%|teEw*r~z@?g=jvVnb18?YMU4G*<}pCN$&",520459),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",12401},{"Liberty",24394},{"Story",19570},{"Motors",22093},{"Region",55882},{"Dynamics",27011},{"Geometry",147276},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88598},{"Mix",23980},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109009},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",54885},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67473},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("cars88",function() 
local V=Vector3.new local ids={"puck","kasten","stamm","lord","treff","funfer","sek","evo30"}local d_ for _,d in ipairs(R.dealers)do if d.id=="yard"then d_=d end end assert(d_ and d_.open)
local E_,Y=module("Estate"),module("Yard")local stock=E_.stock(Motors,d_.class)assert(#stock==8,"stock "..#stock)local last=0 local value=module("Life").value
for k,i in ipairs(stock)do local m=Motors[i]assert(m.id==ids[k],m.id)assert(m.price>last and m.price<=26000)last=m.price report("CARS88",m.title,m.series,m.price,"stolen",value(m),"top",m.top)assert(value(m)<m.price*.75,"cheaper to steal than sense")end
local cheap=1e9 for i,m in ipairs(Motors)do if not m.hidden and not m.street and(m.price or 0)>0 then cheap=math.min(cheap,m.price)end end assert(cheap==9000)
local t0=os.clock()while not(G.kit3("evo30_v3")and G.kit3("evo30_t3"))and os.clock()-t0<60 do wait_(.5)end
for _,id in ipairs(ids)do
local a,b=G.kit3(id.."_v3"),G.kit3(id.."_t3")assert(a and b,"no body "..id)local m=G.trafficModel3(id.."_t3",0x1265E0)assert(m,"no street car "..id)local n,paint,glass,tris=0,0,0,0
for _,p in ipairs(m:GetDescendants())do if p:IsA("BasePart")then n+=1 if p:GetAttribute("Glass")or p.Transparency>.2 and p.Transparency<1 then glass+=1 end end end
local ext=G.V3[id.."_t3"].dims report("CARS88 street",id,"parts",n,"glass",glass,string.format("%.1f x %.1f x %.1f",ext.width,ext.height,ext.rear-ext.front))assert(n>12 and glass>=1 and ext.rear-ext.front>14 and ext.rear-ext.front<19 and ext.height>4.5 and ext.height<6)m:Destroy()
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
