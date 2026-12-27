local PART={start=true,boutiqueclothes=true,boutiquewatches=true,boutiqueconfirm64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpn_){0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se6|6)pe!Ft;I24rFwEc>;~JnZ$nqeqIZ}TqZw{t!%@MsZzshh{BWp&)O&cxH+Blqi@Pr@AzHb!p&m-_1iO|a4Txn@1BGmgSk}$)DVBQPk0ptPe0rEYWI(2SYFGej5XV+HxAW%M>7*N1S2M!_|2nfjl^5N0J5i)`zlHr<0aO4drt)K03F$c|nP#D`r9!}FyC+$!OVvIn61}eOUpw><{?TnvA?c-;U!L;g5`oFhPmppCqjNrvUeA$R^$%J8_Upyx2!WWKZ!;yd>0_3{RlyDvQHuzd2fC0nbiP}{Ib(v}f6m3-W&pBhuY%<XbKDSXKDJsQq$+cp%=okGm-g6Y!#>RC<Q`|&+dV#8|s_HC*>Ah1U`_}m#I3sFG@yDB5PRoN*(7=<n{>zYf-uaDf?9Z}&_*Z_0t4&1rZ@4<6rJIPW#STIFFR-firK>jS><Wbz+yx2{T9}x=dZDb{hEoZ9ajiKdt+qO(w-S|+)bs429Lga~A*HIz0@JEfL4ny6q4wXB)itXrJkTq&)Mifr<9=5hOP^udn8J$xKM1&JfU`?ft)*NesYzF}_1=b?jRxBJmvTJ*eyujn$a!zew;|5Qg&TE+zzPco(~b0o4h<q5wYzztX5?Afyk2R~rZYKvx)za0Boc{UK%fl5$XhX>PJ`;V8F3#K4s3k`boY=Di4=e-Q!}=k0|`=Z(TLP8n(k;g5mJx15!KByX}#s+!qWM)KnQ=v+U@WmiMY(*Byp9h>va48PzckJK0cXS+b>vP!NEJJ5Xq25JfG@=uC~103RE<-0)UVaLcX!9hd~Heqch4IPMwZP^EB0)z=fw`lLC8R4b)grb4mftiOV4FaaTetWj2MKrcS!>MXE^6Ws=9#Mi#WTj&2>?y3ZW<GBW3*(Torgi5?5bjcgpt6dH~2eB3&nL`V_3URQ`g-Fl-ICw2^brPxDh{l7%Ejw=A(X87KxO?z7Tm=-nvKA~7aPq1Pin@0QY*9wJpg6@W(>#dF1Y|w>uXFQO-*V5YltXA7u2BTXv;KGZ)*w&|gz4qyZLJ22QXyFXRkidG0613sp*jm?`tA4)^PL_rcf_n2TJy|Tz97HsL<ZC_XwKh|;jHbegjTbMYMcsI<qRQ0NkWHa&h&wud1^zdj8NAWT81*kxLgGFd%H{0B-M<s#+M9dmY^hZIN`ED@JXd<kP5)!FO{RA7ngkX~s8ZPMB(L27rG1AW79{)N&@#<ArOTN_1U6%i8<|9TG_$%M=$;5SAjUwSGZw%>(Lq+_$w1nW%`)l3!Ovyo<?$VqiLgo>Y<r4Ylv6~65Q%`9h7K9IL`FF($YYhln7vFR9OaA4RpMj`FUON*l@+4}UCte~sMahLmsbijVW|UP2!H<;<t`MhPS@_)Mh0y}o29bB?McXjv965G&KfKoxq%^fEQm!VD|Q5d#ZYT9jok$`NrI=*3A}8jTrxI`Zz(%z2S{mkEGu0t-Ez^<rpvrWd$h4MRtCC^Hr*}#aigKFa>2-Xto+i2@b2Z#(&#d_a$pbI@gB27rMtLE^ur5cr8m~xwtNiAW8w)z2>3RVNvHtM<0>S*mG+KuQKzFBS^1TfI#)h8XWm+GZJE8N>#kpjl5=ywBoqpHk2JZZZ=amEQ$>=Yn#}xX>7Ca3(`{y{^cnkW3F=j&lFozMM#2dj_*QiQQ$7x{<7<OEIT{NvtuR+7fVWsJok~mgon7~n9h7g)9zC;s(y-Gc-ocH*JKZ_Q`fw7C`y3hV0DzGK121x~c#a~5X%zBD#c*+f1TLU}QFR>`Sb;)<6E9<g2dDvF3ci4g${zqON@NlbCmU+BL2*qRV0~k5G#aHBL0FNbk@B({6mKs1;NT&|`sa@h8IhM=zcYuJjC^?X$cIUZmt+$m3T9Dtk|tF0Di@6bEiL^X1PO~mmyc{hlr4^mM+Xlj1Z3oFqNM46f0x(&^~}4<{<TzU+DnTmofPAiS#3Gz{eQ1fWdzc7*8X=N>+jgU|KAV#;n7sP^QjgwY4{E|lE&mFCfL2#2fJUN{W~W{sd;N>6!*P9E1gwRTRnsGZ^RzYt@fpZ(SGSl6E{}HUOpd9&Pn^Pb#)laSuMTMVid!y8JmQA+S2%#l6&Hdd$5;R(wj|hEvt<w^$BZVOh+n7shqgq*2dNCd(D`XV0rDd)W(+8Vy>T9^-Etm*2?KLt4nNgpJu$S&D)jB$Abrs)7M;TsnO3QTFSRiw#;f3p*kMZ2_o_yAWlBW4BJ94bT{6N+-pvERau@vg~UD7jgyg5l|qo-(-?6bEQ4Ujg4Tm@%O*S?Pmeft4a%UGx2-`FbJ05$HTAgMaUHjLo?YQ+9uhm7eqk4s*JmcFct)DHZY>7k^}kRWUKi$Fr`QMVvaWv^f|1`415Ylgd7oIFt~F~K0TdL@QW;^uCwx|o%virG6B2mA_O;l@l$q7IvWOle@WP4_`V*QqqP#(2JL1#6;haC#NhB{dh8b2OVXiDzDH$w0*l;XJ+h&vWU+0`xbStjzKgIagtg75OOr0ZVztv(5WgP3q5c&13g;kAi?=uQ=?ww@r04U}A5>jOwrd%ooZUK{0sN{A!x+8+1AOM3v02mx75lQ3$c}OPk;s=!D%aO;A1hfb#2}CdmK?)*ckU?NT1PA~GAOHY|sICWfJ~h|4k_GVG8k?FLu5@xClWEOaotONVK-gsV92Yw`p+5<vV4K*+YSp#Qces!#SN6054(~f&7+?$ho}QYAD^@T*uWs@wriz{I+7MR;dego8=ErLoEKonG`+OobWjea&!er5c{}%L^H(aWJ=ewop@IX^Tcb!-)Yf9ib0Zmg^&_bev|MV9pRA^mO+#W-#GgL`hprUBe@*qXV5EWTSx}=WHi)Ax24kYRDR7UGruzS>p^0bq_QyO=vO*usW*;=uLdUU$;A5s=r$@|;d`o@Tk@P`wPKR;^cxLlyAhAHM9LFnx$r7!HF6Yixnxsi!Sc|bns(Lqt$Up^{#2@Pgt5QLCj*=K|;TnJKf8^Pakuyl+zqy`}7@H@!tg=&8de8zFh#yVfi9%6F(e0gqj5Gm=B7vt~WjKHTNJ@W!L1%SzY`DEvier;xv2v&Tc;TJ*HzDneGT|J<lW_ikwtB|=R?U>2MN`pI518xJv^go3Bw+dR32(~3Z8@k1`M7lQbDWwc6xGk-4R!H<vb9L3~c}5eV|8>=%^$W$sRV^{SOG?k<g5^s9@DSYUkVmAk02E#M*>Sae#QzZ+77%}qY+;r<vxHW0+bO)E46cLU|D7D6pTne)g;f%m8*9CEV30PArAfu*?I%Z*oR_d^mV<aHl`QQr3VHdpgf?i+o0~Va>uMm~tWP~F;Ubcbo0EU5uVnpNxsqPD`Q~!!2J(dcO8XT4VRgQ!Rtk$8hF(}%3RH*7F9A4Kw>wE4wJu*HP^FfR=&?>M?0o;qctO~87uo28%!T%IxsWwJjod}Y-La*D{STQKoEK7pE8xXm|3*d<Mw2I37AAa=N9`pg9-77hrux390zOS9z%Qi|lUWccMDx>C{ZHngf_LD~Y^Vw9Km*%TS4z8Mxcn7<4xy0Q(Rzz+5C5_F_;R#FPi8qx+9=4S`j7*?xsd~0GLes*wy7SVJos`HFa!<7y&8<XmcTk-%h_Xj6pA&G{D_F^8e-GAt8MawQ*todh<VRukUzx)3y2+J-X3lkbs_ZU3xXYf^FF*;JWeuY=ciWnwumqD!J`Pq9D}$&s*lXoFJ`Vna!hP1Ef3jAI=8aS(-gaXeEp5u;i}iv%UXioRBQ~%rwLo#D4EwP2#oZdBXiam0b6Myz(t^@dvq_^p%gnKoRwYNnt#x>;{fE~ai4eHx<sv9TdlqFO3i*_?qqBG!I8JBy7QQ}7eHUBf-&`8Am8#h?B~h8pf&Q8Uz8n0H-&}7F(rU>-K_=xo_naxxa@ny{UNgO>b!M3caqmQ3)V%(e7utBw@Gt#eE=x*W6LW@LyiND@aK5ulo0~q%xTpC<mM||xkS;0E5t!JN9$})u!$nKztcq1<mOY|DMt<Tires|Y<Gc<WL3Y>ljp5u^-y6UGmHcEX<;qF27EN5`1|pe-vk~-N&aRP&3PPtWf=Fjg8VnB*W>IH`>xs{v36p}bVnex#1s1*Xswi6+GDm{zX0o4G${wPHNCRiOfk_%3xT#K2ZPHhiEr~*oGM0qAi$^1dVGmHN0ESc(2w_j`mrt66MKR~!7`KwSHxD^Xc7s*IRJm=p95jL&tm&f$dq9jVhaTN?f+V|9Pj2tdmr1iiMBsBc*IbhFu&xVXsdd%Rdbk*=H@9Bp+G@5kOE-(w8gWY^MHJTE}jr3Mi0^DsNWZgey-k8+h6I3CwgE?xtIBk8+zf{B-+)t8ANlAvL+u62@V{~fh~2>3O@LAVS@i*Q;%LGmd+I9(kirTYGTB__h;~7C+)40vM7y|Ru=fT@J)Jiv)tnXPj<JZWzo9UrObE=Vit)ph;DWw7f3VgxC20)f3;!^p>y8}k6!PVKPpo#v>^%Ci5d?_EU$q?A+Vq@(AJdNd!WMXTkktcD0x$i)A9L{`~~h=PN{z$Y`&F3Y{t}5g$!B{vwq7T)^qR<lw`Hbmw_!F&|?n9DAC`jTN^AUgBXfyVh-A-B6im(-1SE6d}>yI?Rksoa*J~5f03V3RD2KlJVMBv<6WEbzrR+N24*(6A!`jMHBRUCP-~&y2tn0(=MPEu&E~mW**g|34tHQ0$U%=s=f4mWg)T^9>_Bh_I>Y<z`Jx^E!bYuYMWaO-0A>OVp!(R8@*R_;hjr_bX!nl9$hVGhowi3R0t@V%fS<{X7y`6c_UlEAJlafR3&9X#XmFv7T6ci|@z`uO@?Ij{U{y{<2cib)b`%LZ>;B|P${BwSdekRm+y)nYVd%jy!0t@|dXj`<7}iF`B;d+~hzcerBxD{eV*8ezWe27nho)owN&lP`Eg0;>bLWd0kThDYZhLSN*3-$Jw>P5`-~_WoJmdbTboFqa$39MkCS8XPxA&ELeUrNY%XZZ&Zqd_6#}2N;O~t)S2BN#L{*>cjPRt{u4rXjy+uL<35{Qj)kR5HOfmsr)ik@N=ddj{0c+`ob7^E>yc-&_HUz?IN578F+!@B*kz{&xZLgZ&pi%*JBGij7?-rE<%245{bztkR!ZL^a|5i5Zs=GWb5`Ia2dB7ePq#D#lyLhVTKxJpc;s^HSjEEk130IZ)9w^s?;@7PPz&Mo8q2zSE@Q~3&Hu9GUb;0CVKc`F04KS#$KmcP#fix?2l>_KrJq<y$``2)LHjex-c&MO3^ImT-;7fJA}4;1g4gR*y&BdW=Q7x|sSw2R<5iR~kFNEDrxN$^D3gH_Py-}sQO#87lD)&w6&%)xqdZKwUiTrrvrRlV@@t@~CZg;CWojO?HNtlf;Wmpx{gsgyWRET>PpC_nHdKx5l<)0Y}axO;hD`9gi-xEvm>&e6jseT!ohcaWWCRX3SrtjW%_ww429*2jQDNKvjO{pm54>njFP|2v~ZtnX%aK^JpWJXmqg>{wFB71V?x$13yK%5|S(A?6cA4MNlunkE~J0Qr5qW}p%gC-4Ux2+NYe*!qlV*4eT&wBHCP+Cb~_txAWu%R6Bvri1LW4_T5BX{s}W?oZ?OHHGB(WmrRwIg$P}qI*J}=!cxqXDUa=2mrf^IF|s|NyEMB6uAGyW=^VhbmH*`MFSjDKBCb!<8^3&Yn6WwJXMj_;W>ON`Urv*CB<Ev+F3bf=8T6CJ7oY!2%cvmGeE&CXc+*E;tOw&dj7m0BaL|Apu7Mi1Q=0-XKe6*KS%|Cjk?i<TIDNRnb*LFSa6hnWuK5PxK~L59Vn2Bnj|o<#EUMAm=}PFxQyaU#$o6n$T0vjH7I;v1(pV7^_e-_h>+>4-nrC@RnI-tOls8c%s52;E`S9gSzzf=+BT`JsPm&Zj0RLe`z$FI_MX=3G>oq*ouyGZHOuKZWdD%kwpT)ArCU7?t-r@f%qJcb@?JAd-28{m6N^8`p>FV~Q$Ts9h~sSg*4h+?fGMa$`14`$Utz?<F|`0{lWAzIPQU4251OWV*i7SO`gB!0QZsZS_lfAIZH9@E@25JzRw>ZdX}c~YsW7=nQ|ATpSl0FUjFuNqx+=gbr~e{B`}4S1VWn1X41m0JP|{P3me0u%GQ_P9@MPd=%<w+&3J;NJ#S%2;VFc)wNet_Rok#-bbl}IZ&g*9Mtv-_axao0{lm2}jDQK2xu}dbuI%Xug+e;iMwm{A<e=#A;yk#C36kRldQY#!6K(0Cy5;=J>SnLcD;PeCo=+yb`;WG(hqz4<lOl+Q!s!aG^*ST(q1OwX6Q<_(^Tzcg9b+QvvUY=JAiDlPtfa4LU7L|xugm~$XGw2_P*fx(?D#?3zjOZ`98DRk7fbE`Daw(vxsHf%t`;}`@1gSVb4~`1+o@{}uQ{}@4!~4-Rmt+N3cC~c2I-irkfbR4h!&DVWC_%@!h?}La3R~@!xub4@!?I}r0|lxHg-(NST=~2Rrie?r#9xVZu-y7+ssP^Q%|VB(BT6LEv8}^h%ZA!6>ZS}3r`8Fs2P9yG!1H|eXv_8+s7<RWhtBvLWwsg*F6E5DXql#WowDyf8YL&s)pGy5*1=#|DbY%1IBPw7FEqzl!dgs=L37e$1*%~jnB4_(WRIvqm~&q?1`e8{iKo*j6XBz&bfFSJJAC}8`P)UYo?QnQti^83P)uD>K;RlG1^kJ=!}`;Xc+*V+k;=~ib{5zp{0$m8JnSREDpj*;O7-HUbzB#1Vqi>Bw9n2#r7DSkz^UCgz5oKq=E2~&L)%Byh{$yN!DB+faYmdP8_kmR<WQ-LtJcQ5A#G^!ji>%qO43ve)6tyA<;Vyk`(1AQ%ozu4EhqsILovrwd+s6It!qg<L(L!sjdV4=mTlVbdk+adsM~il>Dc3dBOwN)mUMkjN#5^bNi-XpLyo4-6}hmn^5E&HaYZ+8Ap<Qf10r*OjH;HcSfu)B(mdT1XqKClm_<C(gg`-9ol}8qTySS2x!0Rsb=iDaBUIe%UQ2`5<Xf=RH+*NInn^m=s$9a?wez(~H+@&+P<_@cqVqEY%2OhG(4`UG;siAdCX|d3=20v_z&_N{47k))#zO<<4$UXi^9?!T;eUXb#7;2FsvMEo`iUiNW_-SelvC3NmPj<gXWpMaHuSpj4f=TMyf9ti0q}i`BgT}{Sh2Pbz+wQ?3Nw-HzdFEIQDuwLQEBEf3h-Ozh6v9tC0%-Zb^$(3={^(fZEEYDBO<z$THcnzCcoA55=uw>CI@Q*g3D6G7yya6<$9yKj|9@1lWjETr4xcVWTj5RIv0$KCZA>|ZlAh$z2x0ML*7VN67q+wLm5xz%C2q;>q3Up6oMfZj8#Zfa@W{kpvODLt~lL98_WGw=k3QsIow$-XVBU56HYEPybBluYPZ@Lv>4zwX0MSHk9PzoDbnV)wSDrHT}h)y=(sd+c9E(9jG^LEUZZ^jk}ltwf@o01l^9c(3Ug}S#|vspVi*9Vb+w_sVgK5~ky58Bj~)l`v<W_N=t}TfR?D5hiDboGZ3ijoCnFajMCWbYM&`%@;qw|R$T(Raav9T+bJhc7Opq8pdP!#(lsXNdu)G9VHV;w#x^uBPL!vW87NzHgYc}S)_b19pc~gSy?JW9ji-L$;hPmjVL%$g~r_J4%ZZy|j4NN_!pKc}d$(e!7R9I4ry1*N^IHd#2^;s6h@-c{Pvx&=35S#AW!v16pZ2!=74aYD3^e`j$+v9ZJ-Nl4a%mEBo|DTuT3l$f!_vpa2U;L_Yb`7wWz~J47w+@!FN&x>~8V~k$4ENM=5NAqKX|oD%g;2gFzYS>AUU228L~{;*8{Dy6COpVfN`v~lyLG4;4Q~P;X#Y$!@O&RT8KvC8=BIFJIzsp=>j?Mh))`+-3D!FW^vS7Wu&2UX5hSZd&I)Ci0%u<tk%4WcnjZqafa;e*HN^-9WGM!2+C$wJuS4vW*1=yMHU0in*7wsncQHW{WBfq1&mjMU4O9jDWvFs0Fz9KVN|<J2NwGiyP^4r;CpTowl2@_4Ae?)sYC&{{3pUNxNTU8t5KI&~q!ansb_m-9%0!L-HZ^pSg*YL)wul95U*5trDMy5y`ejg!33nwAhzM0xh*|i&M-6!P_glkeykbMclgbf*95;>}k(@0vPtA4N&=)|{{eV}POyU@IVe5Em<5mz`sWOWgr83)IKoEqT97QiE1i;7HH>49OORmIb`xfW?HVOPbFHM~Xe|4Rm-<k!?<lliQx%Sw??FynA-r74=3y*I*)b_ABE+;ESILVPXrA3hMs3$1>zGDtu*9+6p+1nYyiIlD13`u1e2_b6fzeS#}j7Y?`c?o8={Gz^Z5@#f4wFo|Ej=NF;H)}x2ga?9Au}qL&r&*=cr~@+B5NY@?P`ijeORhMZ3`=@@E@n-;Yxz}%{?k0-2$7H}rfok=N|Qk!DiS9r5iBncZHW^&tl}Qn-17-?VDiHcB4rML!{V|(b04%WI33&tb5I$nOaB@QV!`sWVf@ARX7*YxNNAWPYKn1|@dW3AAN%*~w}{^2hsQ6DIfZ$cAQ?urv|bMYqVN@5_biy6?R03$zo_HnxhjuK_+AdC!VqFDXny1OPFj#g&G4Dq1z9Wy*|VX?Wit9xxKk0r{s6(j;7C}hHHNWI5)=V=5(Vu9TqpH303lBz4yGHfmT=fXSd<dh9zjJCOCoQ7AcSnGQ<IiGf3s{(t!gZX0~I#+c6c$Gw^-)3l-YKVn~o4Ny;nw40)!oRZlRCJqLmhjkmu<Z@HwAuKK$vnK-KLDDr9|HIlSOOr65jH_1%_4<yQ#fqe#bK<$;;s`JgaYNC&uRQ$K?-@kC&TZocU?;Y<bMYKO`UHzwFAPhHdM@!*|%)2r~NXX3rN!S4=#3w<(fvBMWMg{ofV2F7ZlbB+ETgni9h(${K`2EuI(gp{yZ(Wun56M*ivJd756Fg$7l;8KKYJ7_5fm>shL*ze(_sY(-XHN*0IfXGM;ygKW&$PU~M7MSIb=%8=FfdYC3Vhr<FOU>aTfU#8*C-~PrR@vva6_$5rz*>Rm1X*mF{p{)fQ@4EGtt8(#O11EJH!+ms@>v5`h@s{FV-5&H(RCYr-`20AksQ-!Wef7qNA6Wz8wQanC?Jg%Jx>*=Jklkz3vx9|B0R+l$}HWrCXt@BmWLaQSmT0<*+BTw$!mDmaaAgdj<aNG&L7NR3TNqP<_ea!De6F$6h=jRC1L2K>%?Cbi|HKRI2QwU2Yr@w5CuBSGh%GQ*blj_eSI<7A~w1bZm(DPCQqqyh4nbWij4K9T6*eY>>Vr>76l!i{ZB|DRRo51KB@>8gF04@qQ0>}ZnUw&OR$D#kR+ato3>v8-%Kq>32%$=ma&m2vwC;J-TAs>cLQB|lFPGvm>*D!%d_`<z;#)C=lXI&)W=3sp`o_oDl%R13}!oB=L1UKqsYtsz(s4scWzsXkw0YU#0Y1-pZa5JCjC#g2<12{G4Y3X0}w}B?<CPd8Mz@K>GR~@QoCOA?@s;wc5w={i$d4&Mi>?w6TF4bBQ1j9^Q@yzB4F9dfD=V;#(kQmFk?nv!5G$+#kR4ME{uo^EFsuWyAw@AkI7hM9|1#gq(SpGMx_9>9XJvu1<(k9Z<q8+%~n+)zmhC-3Q?@^4gb&Ma)lAOzW9GIs=v(8@wI{}Bh`asaI_-asGnW)49+t1Hx2^feaK6yoI53+za;d)GW}MTu~u4A#l1Ur+1Uvw!DwO#O()3gl=)Z<BV{$*AA%YolUE`dfLF{Rj4(YBq%71dyx9lQ6B%H_@5??*{Yo-oA@i^yQ;4s!M?(vXw3I4?vmu^uTDXg<18+O{-!COx+!}TihUyp`N%&d`)8NX~%O@+0gjv~|d9@$|_ig{=Q(;%8A$1nFhd26zSzg%;l>J-$BR;zDnS$8$bfiJcV^l4tx+xWOOZ&T}Vj3@O;(d$%`^m1f(}dd)Ao3K}g$TZEbYNq%qBm+T%zUiBV>4f7KXNYh!Z*Glmne}O0__6wK*k-s5g&|xW`KgSEIkqwH)J^uNuw}Ib)bsoI?Y9_Olb*S*X%5u)KsJX0!`ie2vMg8vdb7}?<jn%zc$i;tN|SMZ!DS)lUJN{zT);GM~EX(f)bq-pFKU51FQ8qXJEowKs>7D#A3H40GyM*l{#8for4?ck%e*VlBYqdH4Et#f1@Nsdr*JT9$uQXOQk>Cpp%IkrFheSI4<HJH2eqnl}FqO#$5RkP%SUKvW9?<OW-Ri-DU!RN0kB>v5u$v`@&5YLyY*bGGd-YpaUm|f=wW`@t#TW-JxZq;3_8Y#!^zOp`^ph39`}I?Au5%n^w|uMY@(Vzu8n+38H1tBB6jp1`5N8$6$xCB>G9RvnvN1yc?H}jH8DokH{p&p8*)R4ONlNh8I3hlGoDU3C$}J(p0rzp~kob336wF!uo|dmDMP2uERcjjNv~BVw(utF9rTR<P@M55q*-=LxKl*J;rB^^3f;j>uEUlpCNkKqusG5l<EeHirK-OUW)&0vM|d%fkoyP(i6~R7(Fi)xM(y)sF=)lYMP%1a*Twi3kiRmux@wW%G=X~Zl#FKMKg;$f5}#ta07wuoQZAr47KlT!$cEwV7^vbP>++FB*p*f(jf6{11D@wmq>p8+HJo9NZciD5#lZ-wsJG>@@I`PaTol_SLo)1*fBWP#}{mlf{ipvg35b4$2HBMl3BL1XIaA?MSm6-%uF)8%$G0~c@i}4xKF^Bp4K$NSXT>R?y``DAJXFuN1G=0Bl3?~HZt_;{;T`LC)$;b`pWW__qo5T%c7hG(*3F#%+v!$y3nkE1*2Lg)M{H9$5mU5H?uD?kH4at98`i}(~7Nva<H+cApF}yxj`YmFrG|7Sf;u`FU;JPWK}%E_~8E?g$_7#-wXDP{AdI`N0;1FDR(f<oUOfhG_JH{B}8(DzFq>=vG0Y`S{l3SX3m%`J!(K^oEvr`ff6C6A=V4@(F$I|*lh&-ZMvNtj0N-UEu+|qD_ni`WVK{)3~*uz6c#;To=W)je-8y(;L~7YJD#K@X0u2gxEdD^GjOko;*Ue0H-OOVhYQ{}y(m<w+_S~IT{`T)%0xKN{w8|d%Xi69OpTIElKY%p!ay5F5()6U^nfkij|KP29-ppX(Q;mPIx2S$QfdJ<79$*9*Ai81eW*t0EYMb?jDJDU{?;OddbVB))TK*idRYNi0vMiO(Ug1VlIYB`k`MTw*2NltX(!e_A9pgc%6lbu+>wm>VA3U*O<skRSqfL1B~!)?4hQP~W-I`tG<0a|dM;a30lDY}bga^W{p5w74iYVPvuy_Si_&Zn-O>b+<z;j@x+@7*m%TnEck#Ie)c;U(<9lX@F&nusz`yBXPzzXwvf%MQY;tAgJ^lGq{Jf86G*4h4pABVnYJ)l;;Y(Bv*xT(R)JC{zmN74Ju8H1>BOK?(dOncG?IhA<G9r7hQp#Z6N!07u_rn>IUbpN9OgE)*5NMMWH4>|m9YFFHA6^)SQZwlKV!{ka2ZGHxgVB-%u<@N6I$w3el9Zef#|g=zG_qKU!B=Cm`2Hgqo?m)a2=bWj%HnB8k${_E2;}&_9`~dWN}??unDcqxtXB@;_7`0_z&>N^B{ck|N-rtWp&L92fZU;2iwW41$f;i!T!ND;i|4#aVo)copV*X`V8u<u=Nx4?uGH)BFyO3%3XaTYK*<k$Ee@MKJSZPk{s}m$nR=cwtpi#}&mV2KMpB>A3umB0Rt1QvE3~!Jo9dNfbzlNyas*_SF_#dt0hn?>YqFKVFP;t?@}c>LrBq0OCudgGbkC5WFe@DFW9m^2cvC)7E?X`nyu~;_E!sL1;~FVd9QqK$RGnhYvZsY$LKIY$v8%`>xGDkE_W&7&1w5bk=iaFj^s+xq*v6muCO(OphZ`p)%<3v@eCP0!AYde?H&vQA)tEU|V>29CSu4xPEM8Q2>3Mz;dj&FCO4`-TFg=ZG=*Rtm?})Wa;Sn~=0#82+u@8h$XH3ea+KRyI2`n`wL*-WmLNh#b90b}$Efw?2soDxDF)myMV8`03!T2OQi*cV<1L;?+wgz{J2z;R5w*i(Fd9$>^F>_9CgRv3RK4o0!za^xF{kPXxQ_xB;mVnnlRVN9o?Hl?|uLf&*b_3^nTuU861a?l$JHK-o{>Cx@YQ;*}ERq&?fGfw$#S|4GeVRHRrS5}}V~uun`V<Jk7!+(Pxcy~|;OW6`jFV-&9RM0V*eY|$kT%#n4<ESroWrw$V~XsibaROujj;vTr};<#0)In*;tlff894}Ks%&_cZhzSyQ|+h{*3o<ls9~UecgyaP176WSVx&VSVVI~k{`7>X6Q%r-_TelUtpH2Qk+iyqqln*WHYTSb6A1^v7p2lX4Mjnzh==LMgJoMSOUMi)U4IoP9*P)&UDKMyXKZ?MQY|Wdr6fshE{<upy=Fa3^Ke>Nw5IPxg)Gp55U?Xt&Qg@XzZ5PT%6++ko^B%B#)5~tyx}|-kw2XSQI;|^20xB``)2I)+PT8v5L3kYZp(8>4>En0GHgU921jh8+YKHbwng!4y(yy6v7$n4h}bhzUBo-GBP(H%1Fyr)wlt3$kCDemoo+HF<)R8-yurc%|8u{Tc3k<Kj=kQ^QV!h@R~b2MD2HP+<?C)5mIvWbnLlopDs;_4TH?j$F_S{;NbNlscj18Yv8AD30$<JxA}q;+{hh+D6^p(hf5dGd!ft^#-)wTkTp<8<@}@=e5dV=LcEt2`rdEskZi6ueurr&#Sk`4lcl%ZOpHkVGg%RO^3x^J7Rw|SKv`skD5C?$zg2EFKh-#R{U&uwdhJvrWkPVtADU!87p^WbRAVzdnD<*0zuS^{lHI%XPp;4%5^n^S|O-t{NI9{|K;49+T6IH$Y;xdnKV8{h=I+)xlWu9Pt6oVq=8||4i^#VRDhJ*-}%Qv=P?{;H{)|jq7OL5Z6mt<0h@01IntqV=mtgv0_8r*Pu6d~CR?9hpO7#H(GmhQ4OL=#2Epy#%@a5wA=1GofW94%Z-#N8b7bP)nW)~KAsXbX2KHCiRmQ2*df_d{Se2>Vi!IGl(9=p6l*kreI+UcuZIij*kLEbB2EL02ym9=wb{qKMOF$(s(qm<?kKqP7mOq0L0pWTLJ^Zn-^D(c>HXHdiS|qpsaVGD3RB)`vfAB(uETFO+thIEU6uuvzQ-mgg<b0Bv2{4ageFyJ6djlFp5`$wTvK<vk*0^S{`aKp~noEZyR}NP<-{SJe{G<D3~6;PuC-g=8De3>z{`yoBnaU5rJno))_Vk29u2l7hZ*J^>2c9Jaz_Co#sO2rdK!T5(?xHDH5Cl7U<q1^M0C;A{Y`UA~Z;y+-?DD+6k|=E|twghKVR)077(Gbj<ra5Nxu-el66IJby&07gOp`?FpTLp$Vz9A3zXH^V9ItxfX5ypJ+XX3Bmw5M0aOR!*Q9El)I*oG*<V;-|Wk{<3h<8;_1GuB3gAT16ojx3$87U2j7(xhDXR7PH){Ww}T6Jm?G*@xs~7=MSaxPF6|Vc!T{U#85kqdr1iI$|~w>g9^;gar<7Bm${9@lIK66-!J<d!scaa)-$O*$>^|EnqDXX`E<M=mgAgmUR_OW*~aUIvf+unkQMgw+R1(K@zOqA9&t<(qYfS+iGi#tbRQ9H{S?kw8T(kck_G!mlN3jBxvh8PEq;jE;z5)Ze2Zc~Bur=w1L?2}<}ud+ksNm4?g$2UH1HA#bwf3F<s48W;!ip!7#}OtvB)o0S7DJ7CQwOX1U-a>QO_wHH8$EAotF5C6|^m{lBC%fhT^FwkZp?0O{$aLL4!B-DY=Mf9y&6hCOxjWvfV};2X8G&c|`3wT_+aU#B1LaqH@e?C760l!U9=3lYo8GzOo3yx*>eLwjOP^^AcM~Y?~9RL`#MW%W<l#al6=|gdG0z14`Q0VQ+cCFL!?}ba~<w+`lkE>~JMhlI0k^7fv#O*OL4*%sb=CQIZ+4K88qjb`=&L*fEd@1XXwsVXW2AVeBx4%HfBD6w}7A=TtGUnCU`LHqMN9Btye?Tv}-x6eaD-eUNiLfI%n2whi-R;p3DqW&oF(lzFtt@3=8v=Kw9&xW~D-sZHwgj_R~AI(KC?cX?>pw=i?K9w%u7UTJB1E<kuPk}4|!n90)U<dIFX=npNNg!MFT0cDJNfbazp<%6-Uq#c{tIE)ycUhm6ZC$q2^Lu3@=ZhhRjNB_W7_0<%7;}O;Y(1|xZf94EwX7j({;3N!Za)pt1OrDg(v*#DbMnX!`KO)#{R&zXo*o`M6?ZOgN?lAS<+SF;CfOvTv<%(<z5U5C|>N(`ZtL7?^12b%rFIkK!A??TsPfZ5*HWwm*Y$Gkh-XcV^MQ=^dtT+nf#St-HH#^F`@TWwLuL>M!)a~SqOoMHf>K$Beh$YjIMWRL|je+*rCy>vOl+XeGp`nV-zNt_&6YwVPyL41xC|j#N))Xwm4=zqw8mxR6y}LiDZAX!^r)R=8XIP=0zRY=P5y&ih(O?-4p^b`GupqbZWY<AWI*um<ntBPuYv+cZPv659K=PwdMYV6T$$QZuHqc>Jmp|?;0Zud^LeLIn?Jc&5k2?B~hB3=fP6(2t;MWdw+3czNBh?Rn<n5eJ1s(%-C@o$u3(<q{rf{Vr!S*o0==2OxVu%EflKofF8&fBtLr1+G0mD~!SXKTOT(JdG5@BY0ig{7;`D-)z-;<0l(ycR#5jvPnOhgmUNkUdCE?A8BD&RFXB%|^#jY(4?P}%F~uqe12JM1$PGxR1A{XK5u8hAP~9wDYe2#iO-6y`IhGjJjCLwT?d$fZ(dYJy6=BT|&YnnhcuHC{B`M!yvLo65RsEx-_F6c+WKbzmfq`q)2>($kf)9lvRWGKLDlWg@}F(*!XS<Npo_z%P)e3;IR^&cOg9#7YLOVB$m^hZ0h)MRQ6tAdqY@)frLW_`#rJn~qO)tRgT^>2T{`d@sq58p9Hvd7o}!FwXFy>~_`>`sn_Ry?F-l(I_4lJaCkgcv$Ww@T2Uvuaq*XI6zN;<&ij`-k4h&Y9o>+%?<&hb=dJJm=u1j5d*E8;jT-+bf%UCX|!WBbZ24(Wn1P66{<}AZ4i!`^T-REZ0&<|Q9t@PqX!5pvTxBc?&jMbe0TM5rxhN4*%Ul+V}SylQqIUiRr6vbmswR_{Dr1DIiEVVKEo?Q$?}i%G-u!2JV22L*o=Jbx;jFBP(K2IX|4kEH}odZ;t$&O?{r{}?uSGG;CPUhiHmWZM6{Gen6(QR=<Y;x&u9}QAIdfyf!0CImmt_fSl-<kkzIN|P>L%Q(`>@@7srS$o_UK!s55Hx_^QCyywPGMsv~*7nDt>fZTt$8?>ued1Vkl)E2$Hbn`G#8q+&2!4hD6-Yy8?EYw**UMr?^QY%jX+nt|H!fo7V&bHw~iIKes}oII4$9vy7l8B}sT{!R#27hs8yjAtddP#N%a<c0B!IhOtNS)d2h1m>vk-tSjw({SZk*&@&sHVW`&Y7Ip_9bO@^r;G|`TJWh3jtWs+(*9EJHed}`tb8oHA(OEOn8_`uRZvbn_E>Hv9dY}Aj^7VyXfxH-RN1r#Yo^8H%riwF^h!1p#$GuhR&g*9@f$Y~7q-wU*(hz7w{_6EGn9WDqCv2Nn+AsD#tx8E!z|m6`pihK$?v*E119O{9LP$@n5~j(<(mtR5tv2CGB`fnb!?R6mnkDE^9*A&7KbiomCr}lu~PX$X1C%jNI5aAvT@k48e(UP=rGbdg~!@f<Nvxpjwy<7UTIrb;Q@I}Xmnh}j~FO?an+z??ip@^;L>ASz*N}H;Ma%QOTChKyeQ})npx7F;=EqEfkWXYC3OW~h;M|Nb-8>dTBOGE!=qRYo?Ym5C%tAH%tBMH(Z?}goA#Y%-6g4H&GT73#p2(UFZTS&JF$WTh)zUsDz8wwaDVfy6a&F%1w`Q^PaH6J)~-ih7ks8a1mNF!4HVf#yB`EyaWSk6d9c<fqnE;3e6}8iiQ<ow02yfGxDllwwnC+ubII)PHw;tdHs^NK#sjwz^g>Kk>zFoEDv>2n!8)84Y=gl>U8mgdB`#u(m?_q6-MNVN92p2T<^0&h3=`1m(a|(5@{V^A3es+TiB)om)&h1IAl6U)NrYkuV4#qYpFv~_z29qB9<^T&4u1)=S55eAomCDIAsjm=>=POJ;LuQY&xkg_!p!zg5Do5`U;NS#Upu4T%c$)T6}@p-$Qy5Ez@i#;2q&b`b!2?J`vV%tbPG9Y<?RO}Q!Te|QKqgNe~z?`I~+s9c=~qAcLu^Wp!_E%Z6qP2WvwJp${j1rrGe0Ch-K8vm1iVi2eMR^trPUYQ4>`?eZ7!iX0Y|-W`rgNI16ui2-X^S=WTE=jSI0VM-sut4$^vVMsv@n5pfokGbL70l*9jjnd>;>OwQ6v>W{Gq98P|Q2|@B<2OZlFJa`o2kvkjOV(kYu(Am|um{}OL5c-MpRY*{9AoegE14G^vYb~4Ds6h-|DO=!oe^6vm4i|LvQtP?29}z04XVy=-!GchH60geD_zZVr7%6<{SGsArkG1Abvp0iIzkEw|CTQ)g2jlQK1suVoX*zDD!olQ}a@8H4GjnI|klfI3tYj0D`~VbN8-U+;1ShCcQD@l>lTH;cLUO>sp*&8c>w{^2t<*kvRcN6TyJ&EDXhlp6Pn`K_ii?YVJd^}4K_{AZ!-piQxA|eOFF!jz2gob-^+FK>TM?T(5pYh*{&F|}Hjg2?Fm9jk@gGgmIqGR$W3m2E0MEX&KboR@aXT>5MW%ySXb-e3K&m*C0aw?o26PsSMr(h!nujpN-_ZS{9oqQ&fr%OX4R&Vm7fgn~O`!u8kH|e3rHog?pV=)F6l#n9=M97QWRIrUo)W1`Y5#SICy^1uFHuJ;ZKK<wY1+%E&qh<@BeI*r2^f`$-#*{eH=&dab}b|&SVH8nj2a#aQ{8r+#O&KbZn*8QlcG4|Qeho{kctn}Q|-K9vYSLdjX~21Q2jQ@pVoU8zQb)6b@Y&tud&`i7+un7N1VWU$iqjD@rvk?^v*?9+;W=o2FLPOoFxRlUwzRU0(me_=5Efp{xB56a*)nhogAiiKx_4dD`OxbFw|Rzdo<TU_13xJCfkF<JTILqqFp>B1)6c0@u4yd%w2|uIH66FE=l@7T!A0_LJ}c#o>C4~64p?++5lVyqx(-x!=yP~Hvg&U0zj2Mx5UfbIwCaAtYbQq+z^C<IMCGlyk8bgo9=pc`}G;n&$!`Ter4a&fmV$%zU`<rH+5&K+ip@Af@z8^my4A;KBs9(F&JUiy;hKlG_n=h>RyYIrQXt4$EO%dE}Txhl3`!mTd8|KZ>1#Rt&ObCHf3;9>+Gbe=ec{dPu*}3cmSbQ5>`i3@p4;7+E{TUbxd!jw~;-{mt8@(&c0!fbtp+)&!(}bCyKsVrV7Bgal{$aZ#<;vz{djt!Gk@uAKu+@BgxpgB|lkSgC5zRpL=Oj7)-EbNEydb{FPKj1)NiK$y@f{vE*mj%L2`tXBOZbN8^IJwRW!84JCjlc=9NVQm6|Y@C+Mq%B}Syq*nJKp@PJ`Z~I9jv>U*kWG+rxtnWH|6r5p#LEROBF-D2P@Y^h<O9&$yptwxnu`hSVw0n3ip$z}Z74keuM4K`Qoq^r_r7)ET_CyUDNu)D2)E-D9&xSgkJ%>@!fPNdW5ePyO@-CAMBNbR~*}`}>5KC`?a>&t7EWo_l3Bzwv1|VqoxgKvd7o6s_`LgLdCQ_f(;M?>4S-;S$>L6vViB99CvodAN0}V*B5~AFjF1l!LYdDmOy^;!OHfc{%xp{)oet`5`wE&_7W%QKY6BRv~@f*O2p29UyP#Pkxa}oyZ(VjY<e@^YeH~ifEgF){)^0@bR!k8_`UZ*FaE{ZIiHx0Z??4ur#7Gnmbw)$dob_GVTC(Jlt(qDxmu6N2N<rp8bjc!2L{WVtD?P9^6GP?c9@PUBY%{3(u&)rT|fM`DlLk8fa#Zxn|o`<>~Y^AcT%?5_0BPN8V!(I#@l~}9X^g<e4{YC|~ei+sz75T%qMI)pJIC?DNG|ME90lKLq9zyVtMjgz+6NdUHt2r@w>13Nar&_@1?_-t}WSDjgAJcH2IEDZ7(!IzDHG?uN@KVZ@Qc5XN+7N5BZqFHbo_Oj7wgJci>;W&mRcf!X`(N8mId6O&{};!UHH-1aG|Z#4su<e{N|&cH!kag)-FvZ@wrdx5yw;&r$Kw6WMK-Qqwmzmsg2JI}tP@Bg#4UgG%<Wbc>&+0-p5LkS-HQuUUfs66SX0?@Z=E9b_|~m^o~CJ-7YN5*<*Q-Im%dQm-q-#78@h@vwacahQE9fGVW)~`VqlH1CbP_s@m-8-QcP8^>;AX6j(t^OCV0`NuGzBvlliin)?By0Y%z?RS)JkARfM2;LQqX|7Z<MaHLJli6#{W_9IoehUqjNatt)HF6&z7<I<ZZrZa3TYy;o{AT&kMQHfzRfUFXwdD?BR862&Yl#5cRiXd2};zu?UO#of~r$XSUb>7V;m=Wc_^#I4Sz=@r!w_d*_%RL-mV>Q?iwrH|h=Hm<o$<6JMp>8`UYIu&TGSB^gKr-`52ur2e=CiB!eQ91Md9BNWF!x~ZPOq-LxOw5qqBd8G<8BNA*y0@_{m)rMpx@3PMJpAm8CtFA5W(udW>6DGP+0wmjpLv*;tn~xUrPf5Eq!A<y0Uo3b2?I0v$JCd+B={MpVRcn07}9LvY4LnWEo<7)ttM=_qb#095;CGB602oR6c7*&q-1ST$|5pa{GKc!L`GD|XiXNBQ6*AB8evGs1Z!#`!rr8Ph+q{4lL;j*7dB*Uoj$7(R-BDdHB#@2hU$YOEl!D$sKeP#rBIv%f!0zKPjWaRDU=#QoRm}A8bP6#UdIq(6$o~8bfmzbL1IB6flWzB9~I7}<E5+Ob6bKi1gSt$tVw7sOipq*6A4Dp{xZ=92qZ}(jQuKt;9DRdB=3qX>rsr=qT_*2r|MWE6VIe_z=5fRuM<=+g<fg<Z$;8k`J28scjvzB*gE<)ee4_G>vYX=t)!P(E7jjgCXhh2mPkcJ%bT)eR$jlj%3A3RoeO4nOtTDc6uEWFVAA{U$;wz)u|1xCPc3_@voLQ`FYdgliKhNqY6rWzNIB->GwW~D9GmMis&86qUuZIpdw;1;<E9o0)~?k_Be0qI@iiOF=GkR_akXDn_Ik6=vpLr=%~#7AP&`HyD6OkdJY>!`f4jAGaG%t^uitjD%WlbeHo)Av4Hsl&!qoBG4EtkzqL&H&cZyZlR(Ug;A{T7jTL0advBP(on`@)}ter398d_|UHrPU$uvm0J5YLle`H4ajlZeQ(XlY3S-U4yLBL^m#`4Rcp@Fa*$cRGC_U^rD04blopl4D_KeWvE|G4W6p$*cEPvZ^>H3Hx;5r-K6|`E+pf(*Xg;2Xf$N;y{l4V1A?$i{3icsy-$}NJgMhHR@>eXGq?@IzyfGr0ueQ`*<v{JIVa&N2dh4MC5@&!~;=CQZ9Xu%X~+i<7TLtS^m?eUg~nE@~c?u(q^-JI?w*jr|r6e5>4!KpIgWEDxV4wuIJj)-@Wqb&+4z3y25sZbL!Z)>;GPi4m2Syc1K2erHCp{5mDQmF(%NeAPNgck&p;ws6teEGAbwwqLnA3LImRZh%hinK*9tnP~ZVS_q#Whf|L>pCwRK`Z<H^x{j@;B2^yD~HpSY#{q8RTPoN@rVFjs$5&!mYMQ7{kLN1_$0stYriH`{rof56@J*Mm*?sHbkWmDFeHMft>1r|sFl)yp-DCi?o>?z0R+Q*Z(U7H0HG?+lbVAJ21b;25eXK!;ySc*4k-?rK|b1C3}uP_wwj3`U-<e5640vP+?fwDl96Caj`Re7j@FkET`Qk_@;M77khTf^s^Tkdg5p;*O2A~kRM64xXmA~LEzl&CyQ$S%tg0d>%<96%9J%{gzY>~~u~L~w9CAfoz0pV3H-0|r9@=`SS462@i&hXXde-*(&>JLcLybIf0JtiS)fkGc1Lm$`GVFPqnR^G)A>+|2u|<uki8?u+Cy32gqp0v8$%nhqO06!35Ppa1T=cDL60Ub}sMPTe{Gt2(84mw7kW%g@)j9b-1y+_i?z+uCt_JU$-SXc3FRCIRU&oQA}*F){=&fCI)w<ATW`0E5Ay0);An)%0dw-{<R=CAYeL-kNL5+P`+I>^<*PZqC`g=Jwg{?zi)w>1!<;E2m=&^Q<_M4%xu|Tx6;vtGW-Ji`Wm=PJ)i5hOlvkPPgjd1U<t5$u$dHWN2teO@Q>NlUM1IK|p3web~TZfD1;(M#F$g1VXC{%MS^rYmuMT09F<q2_>v1YZ8)-R3;vfDv89T&q$@8l@mzXkW3^Utg5DVN@wLiaj60r5{C^E02(kjc#sy@Y>-Sqz`#HSL1RD>B9SZ(Nrz+)1gmFKf5wjG>qLV`8!i3xm(3VsoWJYREv|2hc_8EU-qf;!Bae}XvoQ5^i%N-479j{E5@Co62tg>3T-mP=lg8R~?d;-#qRYGU)e``^QY^OE`k@21#4{nsS|VzaYzC3ftYlT}lxT#Y0rOA*ARLm(Lt=?YAgAHt1NIaPq53Wr89jzNi$s@`yMMl9Aoqi9cPztyh}HhyjBnlLDn<X?9fjd@le?Fi1k@tElf0K7Mv;b!Or-q8j~6$yJ8Qzu;iGWg{ObuX6?y9yM&f_yKdv4pJh2Y1yYYr2F*J4WZT8{cs^*|AHbe_VT0?^IF6k3~O6%#)sWg~%4pW(<R`{46Q-rp+99++b0Nd1_^f~qJ5heESUrB-xSVtb_FbmCM8eM*F-ymZ_Zs@xSUcK3RK^FYKH*mjF>KdrpB+&yu)7bGt!_fRM=XN(uEauo4){E3)R_S9HvZ4(8(VOls2da|Hg*->mTTK}XLiaU2HRCPBx`ioSNaak*N0M!5dK~(G65NFJKzI!2rToFA-=vO3`K@}uMJ@L&5{-g@^jOc>;(Ev5W0nDV<_*BlW)pnn3LoPkp)@)TvD9@f#0<PW;&35rsbP?y#4Q`rXlP&_)48A*gCNcqcGNt~bDmB~mo-Kl-4fuDvOPzkHkY+U--NeO=#ndnd~ir4%~~eZnSbMycoe(xiIY{NFjt52l^i;(d$lYqGKT7v=bl`M<A|;L`HLbEoj4Rz{eTy$Yl}NMWT_mj!w2i;E4=%22w~iOi{VR*!=!;&;(WxOuf1t4cwt8DY72*~_%U${)Yr2uTupF$<{3MIsvqk69hyz?06%x6crSy)9y*k>Rw_i*AZf6AP@5?fqn#{P?*wJ*F9_vXfNzf2WIp+#s2gd$O@JMD2HP9}?O8)M@M$kFsqs|B6}(<E`jj7|Rh&`}!=3`Sg(gI?1OFXI=J(*?4`@k}pbKfE$)^s%+fMJjp}$(uL1PZoNg$>iyN*cgm$vQ<V+5K_E(Es^W>Bm4sm{y^3TljZgF;_o0v`f+ghyGWa$>Aa7V-~=SYfV@!$K_q%<viQ4^m+!PwRwZx~9*aQk*tx)GKLwM|h~fioZqu*wzc_#;O>851eJGUy%lLDam;^n;3_Zv(R6oVQ`DgBX}Jk20!`Hx|Ih^9*b#>*D=98Soy9*u=FCq()cIhXosl{3%AS1Vz5TZOQ&Hhk4#>`wbYSbmklmMAN4$W>Q6_=%w5oJ40rV6`~M7VuS9Eeq-9t4IJGvAhlm+Ds7Zg0TSSYg9HEF&JBp`QCD(ACwCXvDfBK+3_pWFlVGp8c=h8_~7Lk?A9%_K;DN~L0Ciw(KBMTrXwGtU*9IR>9SXvvg4C_@L2=;qlSl+2Jy(Cf>E*!JjXvXhI54qV;zT>4qSS7(XlBlQ4spSfk7sONFk4Lb6HQ@K6ZJ~-t(bB5qlT&v=UhA|iSL~8zY>2v7cS4P&N}A(CR6CWDm+AI7+5Uu3s%W}7zl0Df3pIy2JC%e5uLW85#~)m_N}7K8DCEbG0;WP@EM&^X!cLg$)(W`lwYcC*x%8#JN@f#wpe=TF`=;O$!62YHg!wQX(GrEI1hF!5xC8Z?y-)2nP`8je<J;MjytE4=W{&p~URf^(g*9X0M2SMTs<uuGJ>Rxdd^b;x%UbI{%r=0`d#^OH53~-yqftvt1ASnD*bfXsn)o9zK5`w5Y5*`P7MO-+l_-{VGTv%w=FvR(5m>1K>F%0*P+A^{rLe3NglI@=fp&2-Nmz3yI=G_im@p{AHw>=N-W&Ai#2z9eOM-6*IhG!cE>OWB)R7Cc$CUy$WOEd>D_RDoHp<%5Xj4JHTL!tVR&z;}uwNRtSL&+Ogd+QWCf}E{N_{5#nwO@YYcPIk3Y|qU{GSY1MP~3fd7qOPz=%L@oY*JKyApQ%BP8wpdHit8y%NNVOvvBKQ!J+TiDxlNJxM^?O-<OEwWa#UZGAOFpeQIgub}#oT>`-055+MylUhaZ5G!SYkASaE-zpQojL3K2qdN9dgxyI{%FoaPjpg~xqGnb5>lCpo{<Z0)3c+xm8xnj_AowD{fC^=s_5gd2EV?F_J>Gq7@cvDsoi}N%r6xO+bdsG7IqQ=odjjIndn%YK&81nAz&xv=l#4LiY{693BMcYi_Q>8PQ9K)vgo7AFwfXyj*NYSDnm~?Pts($sMK2w0Vxg(j|ClR0uLB=Jj{HqkIm{m%`rzYfg-}p))?b>_#~<(MR^RdbmqEt%O$S4NMCUJPnko~NJDT|tIU!aU6o4W*Hlw&v5dTGQQpS)Lp9<Axki)%I9qk5NxfVu+*l7Sc51B(b5X!bk*Z&y%AvkLFKq&|0CNH3bucth_UQLvmJQh@vre{`jmk`#_rVk2$SU@(tH@tQri>xcuy6zHyAPjip0A89BAdaprNoIgJArF<58o~3t3$}||m;-3lci3x~_Dc+a(f-*}xuLF2KaU>V?L7C7>NB4@`&}8uB5EgnCtBC5jSEjgmf!e~tLoZZ_y^F#(y_kVL{;^gNS~1p-%V!{w7uW5?lHly1L@{_sBY&zr?KBs0KKtFFmwuq13)OQh^o#m%7X$zFmyH26dxEdm0d>6MjaPo6>UP15e01Z?8m`f_LHCkBAed_g?Nw?{9>e?-;EHwxj(WVt5)`Zr_SoLP8bdAubO#<Zz=EQTU3b0J+}uX)ej)i@_^mg#+GgA6|e}-Qc=-IxHK#EZJt#W$Sy?a?TzT=kU{q=^0iXDb>r9DW&f}>S!=;}jVSS#&0D^0nj&8s8dpHRWgcHh>A5d>y<?{oA)Q<R^DYwtD39H++I)|M?c}?_W1)oXk~S+=Pp(__m$jmrqy)yhP(-L3?~a4fos2`^2oK>{SGgXY^?YXkZbGHrYmsuT+P_@3K_%J+iytK}_@g-3vlHPL;@8<Y<QqZ<nYDB}vVc%YWP#dKQB_Hgp`L6_lr-pHN}cla3(OuhC%ABPSUUEptKub^4#*)&YXf?l?zwAldlsQY<5_ILOLS4!3@9I>m4+It*Nzn_FpFLbJ^-(UGBt+;0R}SBf~RKH{pUfB7my6lD34*HChKmTS;eyc;4wn!2oVUvFv~ts2gExN!-N{Uph?H}?QY+fjZOo{vyV<G7pm@AB9_81c2c%A_!$nSd%CORlCY#gfNLztb04G?j4iArxsyO$8inuHq?#~*xEBtr39<6(VoSb{BUz={<KCl3Fli-r=_R5Uq{m0oPvaah&#yY=Dz#*}Q3cqtoj2gfu*`6P*F`>Kwy01DYs>QgLBv>IW>ivval`Z<7TsAr)4w_PUvohLY`0kKLE<$fAZFcI514&I0^v^;lh$N16f&K&lrzB!H$uZGmnk;D3^O;G8Lj96k(u2$ed{Tq?Kn0Bq3eXx+hLU9R6ney;4eyTERTs88hFnYlW?<tAP;JBuD+_k)FO$qvgZZ@8UY%k%(@(b<K|O0GL-z+z|hA-yUIG@9_Mqr;E8<bKQEf7^k6)(<x0Q^o&b*m5veYHNA_;4O}e&oqFXD3DH&BFoDx5+PG%i;Y<`jhu))~+mvUo<GdpPLfe_(}Z|i9(tU;_Z%eDN&zJVkK%5=YEZwc?`_W;ensecvr3jzF)3)nOl>RH7lnVm5zlued`a<oxBC(Mlkr(7`~V;LuQeho_W0qC})0*WoP&*!T)U0E=HwAg?>se{w>No$`6IBjE=N6)sVktK7EFAX;G`6wH!1!A1<hj27Rri<-kPvE@OBzeLX0OOpQTx$svosOm<OS3=&$V=Xc$F-71Nl+1x`fcq>k(=PDQ-G#XfCek!bbU>|5AKOf@W-*io$XO!k!o=paQ`t<e6K0+#Gbq_kPsV|Al!GtTgq|~icyqxh$OI!$L>LlB>-oH5#?kf9%q024B52S`yoKDlWrCCQ=NqLT*eJisszy8g@Bf1XH=*{vLW6Kozc9&w(&$|UzOZ6tzzEIEFw^e!#-WRtVFz7B+RBu6w~*wX!VGNJ`zUVgBP!2&5j%T)X<*p-G!u4aH=bnLya`m777|7V#P#=?C2{<ip4S(v@zA^FCb8%r#0!vg6#HRX6Y<s&qA0prO7`1V#%^$!PzQt?Lxu7t{pnZ5o8?^WEnf_c4#?^W918x#If>taX2PD1s#K90hINDV;R}8Gm?8u#2&+njN^GMq4n75m@g?apR5mGx~-PUPHK>x$#wc429M(qut?xpV`$l1TsxvCBH5!D5)U~MsBahkxWI)$;f$T%6QAf$MY#;0E?}DeA@Gz8(^Ep7-QbT@M~c1;qo8xrg6+mvYipIAEZ8nNH#M?OyWMh=9R*S5FNWL7tWq>uknXd&jpT|k`ZKqvg~ePvs}gBODPnzy(J<h@(I&{LME`>hcE!eGX0R%pg!WR8?KVQtB=IO+0X6&5RCB6~-D;V(r+4A{T`zw=G_X>6p`k5Bz-o-kJqE-3aTfjK8wv;<WuWq?uWI#ha*>3R#rb^ffOBlJS3vIlp0)yD#46?%X~sGJqpV*VHZX8lN_IGtD8x=P!Z;>il&@(H+U!TIBV#J`*I@A4@KvA!;}c!$Cuok|qD~`WQKv)vVv6r8?-U2@KFg;i6r?wRcdj1z(A^J5*k_Ula|S~ja@7LygUE7KJ9=oJ=pz<Nt_w)n;EAyeS;HcRM$DjrH}ct8Tgh@Ed8JAjW8|nlfxsG*QV4t*E&V%IL^BCRr<rnHQ8@8-NR%06g6_AWZfW?dh!8cYIZX&fWX%yRRqA*a(F|#d4Rn%lTb2gFzmonxk-WOH3QVeWw@=)e3w!)6C`!nJe(_e(Uq8?kh|C6?+#pW?Jz^DEflyF$GONL)xmR40AU+E`nTG)_mX+Z%U6H!5V8q{J2L)m$0s=@*cABKrSw(!9mhp5y12(^u5@}VT{@Km=Pr_28)EyYf3`5~7JR+F8C}c`$PFoJG>a}!NE@V!eczEY9W?ZPw_oIS~3lQ)u5)ruOB5|Q*Je3S24#&lDOjo@%95Px87^UzX@dG^wMhOzf%&0?lsuhH5>0(2^xA9fW0aM3Z4u3jzmh(MWCV3dmVh_X$)>}5aS+Xjqa4SWNI(GYGvfFLV!*0T{EdIDF;iAE^5<35eA`#S}-!N-SH-nWA@&#*GcAv8=@N}!rT`_LK-PN8WMld<te=xxdgIc^J%XOi*;#zhKFmOck#0eqYEGh7<CULNWu%W{&oa55jp2y<$^w#W$2d$-3$$ve{Uc6dn$j)zWKZ<cejVc3gVXnzBr@>j4xM*^LmCeA==YSJHzC4_d<L8ej0rlv?aD)h`SLMS3?L~P!u-Z__G?8dx0D?Uz2bTjH^ElyLJp1nBB^y5splY*q5s6WhFTNgvg$K#-IuPlPystCa-X#?pz{^`|9`xc}IZp=x1WO>-kCICZioF-Xhr|ivZdP|7B0%|<l6aSXVm)vVKiTy@=wBR6MVw4Ip{?BIM^tp~l$+ShAwX;7cFRxhAh+HDq;;`1HL=L)Z7w&YtU#G@Ho46f&VYF6j(V=k`cJ^ycL>ye9_=U2^;_*Zu(=|pFWUexhm&F37}}eePu;zMNW9cUD7kpiK%g@&`?rhp$echK#nI^vyO}hDyFf#qT>S@Ez13ix0i&JV2B_LgWgi+Dc!=BxOT1>J=V+@Lk3IiC>rXm-lpWQ4@?(w;!pZO)Alw%526gH$(Glh7V1<d)Al>BbO9wD;fMIJ`i;~DWnSjYG9o&LO-Uq!lTIc8;^RbI$jcf@CLc5|gT;{Eb57a=ZU=oHNuI^WR9<&6Hc_6=Zj<=*t0%|pFh?tk0!@9QrTKcYqZa|FXP3GPszN^>6^QS-61i1=OO19LKOhHx%y0Ps2eyonCRR>ca=g*h7_fw&4hjw3PAmzjWvLNpT5??dR9M1#yOsBW*l4JJr5CRqAXoYU9a%+mK;2Go@;hbom0is5f#3h7ryGRl%(Bgzb^s=L6DiLc)n+j1(6?87=g>WLQjc%x3%P}@s=+#mg@a-|7MqX#N>+x^FzjN4_?6xu{g?=HbVaTKqScB0(l<|0wSA_iGK9n5QutNn?rE6zu02|_x<7k(SBp!5SY@&8N;Uy>l!;lPEK|0{BOcmowTAE(gl*9cCCbN&jWYsJAR49Ya7+#euimIrm9E%UI7izWVXTM1SCC=HUjt-4CJ77){dzM5UWv4ml;`E*H&S8*zqC#(|#;|o<C@O>LjP!J3oz0Qgj*I|oXg8*|;@8?7Lz!G09&;cx`lLt#*RWq|*ZpPv<7y2>9hxpBY)Nx4l_AMA0w9IV`#(m6Y*a)jy7f^Qf>nEYY)c65ADybN2qKu3>e_#s{*+y!M#f*V!a3sMuTzZG=q0)mwTenzf;D)<)9cE<rF*uq2D<n9jG@yphH>?>L=amx0!7XQ;ffltnF-0na~Y4Egra*ppv0s(xv?9^7jO-lnurt~OIOj<))orNRjh-;Vz@l``f;5D)mvaod<sFxQeatV%gj1gB^L}IpyolW&h{j-!VcB>)0u!Sva7MB3GdH&#AsGPuR<t{7c#fnd=?+45~4I*tY*ziB55C&3Rj>^HH#NcDZ^V~H5$#?V!kAL*Oj70d9>F~5_;8%%tl>5n%95fG-wCVG2)7)QgF+P|N9V%<T0@EOx4z6-Fk7MIQzd?n=cXuJ&S;gq%D4@pu-A&Eqa|=RJwUa0V)$)l;qN&Ud=a}|BlS_<o#^kYmXayfXQSo0&D6o!&o4tQ)3pK1iU(_h0Rg37`aPyS)>hpX{LM%7a1iqQKcQNf(KW<FXbsP`Lok-@gba0Z9iR&I;GH=P9k5WOqkW4N5%X}r57)#q%pu6wNm}buzK5APaR+I_v6G6Ub@SS1{%WjB~j$ovs^Z#u@d(SAgg?JES~RS*1YTZiJ9f;p9&clCRWc2oQ+sOqiY+UqLO=8$brCLr>90d9&|P13nVD}HOkCNk^{`{))G~0axixuxxVqHL4eteUUZLennNJ$ePr<bm8XM&!84x`3J#iY>K1Ap?(?0m1=QL<iC9I4Y;pRbzWW!G0aYfCRD{Y6X2zvX#yoRTUO!<LTV6zDSyA>$9``kTyr${<N=5_`znKG4{_U6(S=g*#-rs!v8+TF!2hwv{D9rrJ;|A!FIx9p3rLt2Z^t_QFRB3}NOyd$``Kn=tmuA2X=3s|`i#Onlv+4gM70m^^j#ac+1Mh$pWTM58&ML9v1~~!$>v9A}zLCnqq0dWQs?Ll^c1Qv#s7s;tBp{8{&~9!ERL&8TJ|d&Zy9JC+d3U?kvzcPIa-3DmVK*b`7>Lvu(&cvCjf|!krBuV3q(pw~wO_iia`t1ZqCQ7|_1-Dc;u?55nPR~z*q7yhK?Dd;9v}v6!$lYC4?^MvNM4HYr(02XQVvMX0-8=1eCA&zA<Wl>AYRUq=gQdGWjJ(X+Gq(W+DeZQLMF&zsf$G*X{&SQIozb-=99`(h#l!=PHPNh{wO*~AgIW7V9+Q0-@blZ7&@RKFRCyCA{LTgamADYJ9Hh;1%q-letEsax??bEStG}#>pqNww~8rz@`b^oa;p>zI0PeW9QiHb_$DXv=I{b^oPA(WDkXU5>rtl;D-HtPeKUoV9I)NSTe`(cLtvWROn>T)T0rnb0Rpi=J2Ex!X#85o*pgstoaP3(RupuP_2&AqgGD(iWWH(bJ%7M=UMBo@ar}RSGhXyf{(wxWA~2d};_W0?e-QK!wY^Q5PYcM<1I{=|=7=ALFlsJu8;Hc^1|jg^R&|L5D^8Id%kZCrBo_K7K>W=%kX@jpm|zEslCu!wMAe+lzN6pcS^|o}DJkeZ{DM0BQeR*ND1FJ08Sz0(j`YYjzRR57jGD3hp#Vs<(n4H<Y9*8w`W?StSq|6{tvq!H2dsQ~uPk;aXuH{jG?iz<!!2VG`&v-5{K4ZMGqE2)LxIgG#@vP=aXN$>b%zf=Vry_+z85VFMe}dsDcJor%7;E~c|~`H&c^@wGPvUf0yQE0(R}6M<F#p87~pQd__wA(jxmntWX%PBY*d1Iz>dWP69FqwSubJNHO)1{KI^X_A9{bJ6-4R+r?@rjV?)mJpaIhH52j>=WiHkA+zGPAmk&CQ`d$YwmB@rT+B|3sr|>nA^Ce1lo_Rc~36>o&VTocUzC!G|gLKl%9Fl(;;I)CKgzZY4!v;-~XqsSi`@bUh<CiupaQb8;xw5}DI$+*^8cA?CJ=f2Y8AEY25_}2On%wyhbR9zXxXS;KORx7rC;+HGO*!(R^W}BaTf|-~ZDPJWiTcooM3@ZB*jgWS8Ui94vv<MS_ZPO6e#flaB`d2~z=S3Tend2`B{3OAi}Hft2x|R$qFBtjYh4eaNOXR{A*eA(pPcnmtS_jF)Muh(1Ht}Uc!eRZ)tA2Wvg456d$FDgzC+zlvO#2MsTso&kul{D#_D7+R|wiXQU)Md3=WE@RNTqQ+=+fvErf0yP^*>sz?n1}Z3=^}nrm%NirU`r-4{b}|9*hM&<VM}tg;UpV`>=ktSYHdUaHVT9xw(|`{Nv25E5w^gmGp5fk=XNAQ1u;>t>RNEe1}>FuKkt1rP+~HG*zVg!GWa)xL+p7^|a#EY<&@{+sB3>8I-K3Q6k0R=(R?XSs>Xl%?qxA>qVZ$k1Z48E?8m_6umKCZ*@y^seq{0Pg){2D;U2PQ(Ez6zJ63IHms)QGzDVUk{|-=cynLQcAjQL%+Sjn`KQsWE2|u#rMQ|1#p$r4a{K`kWwL%08rta1D}AZ6{-1q575gZ{kEh_n!M%aBIg#~bINM+$CGBV`(0EbNVm!1W27;7TsAXE8;Etn3hu*AHD{IJW`9jq)H>0CH3*k&`U{hXa?OlaDa8}9WsihT=%f>yp|{3!opGt<1OE52?UEaHd3pk!a67hofr*5*8S3zx!=PgOG(i&b%AT_)9|DEhcMAma$k5{AMK_n?D9Ivi6%B+>*0DlUN2-~pym0a%|MaPTHt-10m$yO3@8&Wjt#qrq#HZyQ9+p<ztqqkC_?JV{QPGaQ(>n78%^TdhL-}#WFZ*ylF#UKFSMpYcvOb{SZh-B76<-$_;ksDziSq`ZHE+7@ap!{x+38RZ9NNI1`B~K)hw|58vrqbTL+lQ<OFq)B%@*$(TNf^=r`M5OI2+6}4a}k4k6LL+olFCV66RW(Lr@asmTYgrWD13k9<ZLT2jC__7s#peQUB_o`@8bsG5nC+N>W0`O$ynr3B{TzPJzv$3$uR$nY%|NbRTzxTRvo^T-!S8ZR!u3x{}32Qh?pEoP0=x@77%&jN9(LmciJtV{O(a(~YD#KU0lQ?;gcLJBlAldC59PT6%tJg<-0`;UOHB2}9C=$pQ1`TnHew!JFgs(`!YWUnzqT7ht@rQj+y6;0|~P<dakzIF*{+i2<hVPV)X1hXQ__w#xn77$IGEovJO7G0kFj!=o^xn6TWj<gL%+Sbu@M?6F~=r6a=h7w1vt+(5LE_k4wJic291oOl-eQUAuViZE8&h?hcj6uK0$t=t^QjJX~;Mp@u?3-vBwr)i_NLN)5w1H<fbN|jGN{_@xVP`S;;N~cHjPW0onU!_+y*?|))+P6}s3;Zx2d-35|?28IVa&y62nvb0%MtkI=#gqCN15!;SuZ%wDwK{TWNM4H5Q<vT`JB8(OaBxfNGKg>tRkNU?t`sEdW^i$l6^RG<dZzy1y;qi39E(TYMk<0Etkxb5di?nZUaS3$0i?v(43xiV>>8Zv9<kjBJL$GT(t7usaDOIUV>7(G75+N;pItVXZEi68RK{$&@Oj!c&Wd%flVTtn3n5Z6OC&??2_ho2Rp`{nFeP~bYj&wa;v~}yx-1G`$yE1Sj19d1xG>s&R;pKoQ-oV170xGsTr6RFeDiv8JJUiISgJsz>*A=`&7uQFut7etrzo-m=m;6uC;6&B%V_*Bgih_RJ0i{O^=w^Dq(biohjC_lUQ^+rmr3Zpmvah#Ethia9WJ*y*M~(|aGB3U)%*Z^ve<?y+H@Kp^#K?Y`ie>UxG0q5q)#y}O@0Mt$pK7Wgn1ZBK*Z`WLsBsFLxj7d%?@RG#3Q)g(^S7y!z2<SyNDwjNm(&nl(b!u#7*9ysi-1Ky&+>RllNy)H6$i-tlh;dIWL=$3#<*wG?Ya)=-o`}yZw9L{#zqSd9AqP;<JFaj@YZbHEK<mdVLKBM@W0T&@cukD8?wY(A>BR{Hjqb`H~S~ftEPTSIB%<<if3@I8o^*Lj*IYP1#BN$w_$%wj1k7n-8j+nN~RZ6v+W{Fa{BtiRsKm$*@0{3cO9;LM@*#BZSJ^3=2R-@J1#ugm|JdC@p0^)H!3=<>mJ?rFszbOU7f3Ra8sdXQ|<io?h63E&kNZe5>)ui*mff$8?@NFot2;gJW$`Fc`{<tmcF@AhsADB;}oH8y1)DJ9W(uWWYsm`^8AvdxvMJcUu1||H?(iC6ZYXF^<lmR$%Na?oB%)&7%txTHSjO6~mv*a|PEB7zU9BG`hdPHNO58X-cKkyoA?Q91*m`iX_=%UeBAmG_uTAP~|E&%fr-OCi@VPOV$u`haT2aMot}*)$;vf_cK^;c{g8+`;4oul_rmBhWP?T-?hhUp!T)Q0zTfgt+f%NkUoCkxB$+F`CbUkNKMA4>L1<J|A<Rr9V`8)B6Nn=k1IQds~t3j*CSPlemi}_)}EaF$O`w^#3ejS{dz$K^ZEOmI3LhV$sAsevDZiO7Hy)C*pkV*X6qT%3hT>%1z?{j9R!FPZ3hX#xv88Ci4I?Q_^(M586cY+|G)&OB8aOwH=r-;;<bTxNTQd4Mvf2FH%mg>)Ty$?87%!+C;%omXO5Jd9^$b*hV%&&495LyUE#(OG#0e=J9b)LIj)U6eX-w!!709?CLl`Os6}~V3ELjMivkp=#V{f21rxerCdY0_zGc8|Iv#0>Oxa`zs}GTnl(28aHJjj}%HfL&=SrMx1eUnV3wYibn8w5#A_=G6=$v<CCz1(OX*m!deU!Ygq^gTT0s$P&YzO*ji<Un#y^po)gY!*+oka9&l{h0)lg}yT2_+x0;Zz25-Kd9JBgQ(PmPJ#LJbjPE2>!IT`DE#9Y+bn1kJopZH3gG8y$|!tz4|o_=SrKXL-nZRS8jJNG1B@(MeN#0>W)LOy<sz~%6MJ8aJi*oj24;d`T(`E3-oJ-6C^_9Xuw%LqDvViK%GN4ldi_i&1%V8eY_Pqg8^-M1vj&{a(W;W_si1aS|woe>mjsMmb-V<nmG=A!~uJ&V#~^(k86C~LbQ1I7YVZYorw0pfR&2vxy{wvGmI+^G{ljXN297}ZAp?9)-A`cEE+F*EH&1XP-k4$xQJA19RFF$PQ(t|;!ksXqGi`vxyL|UamYw0O!+TjbVs)YUdmh_0}S1LPuZg5tt2hlSj1b4?nHBVSDkM;@lw}~3#TlwPB&{<NABqolL4{SH4SEli@AdA_8?&dc@?!^e|G-{z>t-wmMZmwZ2(Q?tHoF@^kD4wqgg!NcwIW`2}K;phK!u{qayvovIuB9iyga5xxlcxI0ruv9hh`Av<?fe1TPdZ#Y)83v?EchVPe*vk)(;MAaqeRNdLhgVn+^{G${zIYbq4bzt>lIdS)=olwoj>a_I$eXhJR;uu1+?E5iR$KcylHXQy*YXx27bWQQwFXzrJvxIBt~Y|bnIlPk1PauNNHQ@~ucAXS&SF47}|G3PeNbJC&uXoT2L26CLDCIO(mk~F(&<xjgjbSg*9=<$dbl`ZiS|D(<bj!U0<<aD6ZS5+VtOIr`$N|xtLEuk7HVP!^iZs^=S-&~Nq>ap}(L>y6ndX?6D(sg;mB}R{m^tTXzQCu>EBGnyZCeu#uFJZq?eoTu015Q!3E-Z9q4sht*((sr;(&=|}$Ih>pH-a|lUUn*j;R6{TKDDkCO%g3?YP978rO345jKXwD!a(IlUdeIlQW)g?KPC~~yglv0EOR;g2#b*J&H6Mvp9YE)R*Rf}Wo0qnO^^r+&T_|744VOa(_azMC{r>BONy#y1{S{5OY`y^Y#7CNT|s=8n@;7fd~tVgkq#&?`2zK|CN|e=fY&KS2O|j=OlHU1%CfbP2kc&)6}ua|%Mx_~baiDstjfq4q{2%i#&aQtbpa=9p|yo1?w=9OBSI{|at#Q@mD@o7VvqeG6k+_F7B)jp<@n3Wo}6e|nIL3+I^jC3Z@oru(2KGF>A;v)H&<{UgqW&_Ok3*m7DXYQD6x;ID$$(YamB?~aMnVpCVq8sDje28KZO~Y&~mfoJ_!ItkN5vtJA9rDOm*od3@mJCr#!qzUCbsew<DL-2)GsvO3~%A(lzr1k!WDrAV%=3oHju|u10J13oB-3eiP&gPJr~5?0ko3IzfwA&h*d-Rq^CKVpw-L+}fUfZ%SVLdxQkE-bFjC`=6!nI7K1-5g^;DmI_Xb&LTTwN_M|G9&W?_rEUOg@dTy50(E$3_fbZ48&i)cKKPdwb<XpGy<T$JV5SSX#B5LLvrjH<7+DyHGnj-&DbDz3+z)}20`@9HRa1Bd(YJj|quMEqvDj<Tb%0N6ka^nWBDyQfMQsKxEC)NAJBhL-6Y?e{VH=gJGyzxFdlx|18Ee=ock6HF;hTN825`N#WvX@|4cWm^XYzrR5AC&&g#E9|8QmLyS*=KI8zkZ3d?>wDQHB0b5#F#M?7ryZo>qbbNCp*AG(W=?^k<Z(izyOoPDTK~nR-qex;%6^adS3uc#gA78(m5y$puL<dv{3wWa$}m1Zt4CK#n4r`RB=#ag!DAgO$~4cRe>2c60j8Kh{0sedtAD^SVfFKPnO5?vL!31}>Z~+ki!=0lMpyGYBxyG!czJ9l7Z%O~3^1F7~wGYH(d?%1HYBE-D&Pb)}q6gjrFTIKc^^+<9=}z!yps_R@al;*rw#tv6I^Q&hR5=_N}g!poRQ+lG3sNgY0yE^&fLK(*JTR_?3oB7wJB@Zxsf%2{7txs&+^=^+-|JN=m!qssnaZf|$TdNjrI?IS&o8>MQ|ewnB&a+3u@@}5PvLn5nvwzq_yBV66Gg&0<4MSnq_)Qe<_1qIU8jLb`So*#;H6I1$PFV64%s$!3HAbT=g7xf1{REio`(j)Q|KSOx&O_#`7v~UhJn>g+Q-)E0HaAm&Z3hzgP*dubAZ!v#ilE_iX4<2RE&?$gbq}DqC)0r*-%C|6N51_pO76Wu1;I4~=q=1gk&HoJ~u{f9~0I}h6+7eCee_IiF8Z)|?c1+%v5G(J1%(}+XfWUX<bgcq_Q_ntJuBtcnQLnhVNU6m>;Q74R=Ge|xt`_)%pel0u3VgNmBn_lNftn;S>Y6sF$tfg6e@X$xe=6E!wL<lYa8EE{x%E8f0<)T@RaQu=C*B|C=6DRg>2Av4;mZXI$8rWxDciBn8cDD@&kT`<jG^1?HF>F`OH(a9J*fxRQC^VnVYXzdM@K(4G8m4+^ZG0P5;UiLfXzIqh$DaX5A>w*yq73QbK&Lqb)5!@ihehoXKPpf;9?i#?Q}E00}??EZ5tnQkNU;5y06+uKxsl{MoFA|bh1f~zj3(qJ1%{KtQ^ogi98g5%9eM9j0-J%b_Nj1SQ9)J<oAijF&DYkCRH!?g5lQ+x)V<ViETw~E%eJ0!X)E@=CT55-R!yAYq3mAkt-?N%<DPe{}yHgIhj5#=uh>Y+chz2<D>)IJ7cg_fMfWjZevSU9d8?OJJ3+D;z!D;HYE;}t3M*oUv&Gzkk|)xA27X}BVb!x&+exFiOb+X2q*7Vm#P|F!Pks;StJKhC(sC<J#8sYZtRkd)9WEj>F8en73Js;RU*Lg2M5OgP{9LMWlMDjHqV+0?j1$~{1yh9YyIYXTtgF)?o5x0uq<JT!4~#tIO`;{YI(4ai2x-HN^r73A$IM*a2&m&_Yo!R8#Amz^-!mWBSW1IA;7haw!!KdN>M;Jc|COLUs>c-0D2TWi5(-Z1raMw7YJ-Aa1lAn^AC<5C-pWIq&ZtIy*A|&OY?|7%#P}xOeZKv_D5W(^-_I6f<)Cq9hl)J+5|@Q=6L`bfwMfkd@n3)DJZ)=n^EdV_GP0pP(<%#;L>6tT={`}&m&fZ+)oXU7uVoi75_`pIJO+=MAS(qnkF!1jsO2JuVHL%>ki0Ze$>$b`iI~cKoDz+IsiZs0KnZi^pwAP289!%sO(C%5h@r!#thsaJfLKR=#s9QwQBBeKD)WfBvVQ$rQEJU%JJU-0Ehrk0bc=P0eAuX+P-u5FXuxj!u==-4QGPFA`>so2whg}?{y!tGdoxQ_kJ27(Y~selAy`>`d;<_UYOaho{v>QA`pi~D;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow<%mfQI82tbD_F=N!6!&sSZgmI$gcap6ovWlM6!{pm|>`?BR`gWt5@H><0@Hg#(vsBXSwFipfJrc$)sHht=z>Ner)ce-{mIwSVz8bS~$kvBf?fBl~4^Yf>?mG3WT`9X(?VPeIl+>bRYJAcmyyWK79ub}>y;%F*jcG*y9F2ykTT)Ku3{x)~_cCAo%1M~@vo@Pain4mD1iOWJ$nM_==ECX@DGOR)~A(4z|rE>k{4Z_ve&dsfUw|;iqpx@`S@nBr17Qi5b6@XPRh_+3_sz@Om7a<a)1{!HF;?g&B-&s2~chlQG|Md5|?`6I!L;rqXy?^ZsRW<qu__ziIZ4ByB4|^!2!&oR07&gt1A>7t~*L{hq?D32!th?-VN^@PQmrM5b-hB7ue)j(;xoW9s5hbu}L!o<BD3FryxpsZd>Yw=>oq>R{bM=QX8IJrqb>D5x?O3?Ph<_hpg{z74Q|H*9bFHCKl;8oUGVJ44AlB97G34jRuGR6|$FBRINT;I$3Ijn^Fj0a<lz<afh3V<sooli?{c!2PC5sofi5;OORee==dEslmU+4j<(78NwvBV7f=ew`Y@4fL6LFZ&J2#k`HTuSP)dj4v<a=%z{9{(xB*X!)i-yck!pe86XjYPz>Ury*4w&ptcJXhZ(=|V>%psEQnsGLHKdJYDw$gs$lR@xu3!gY6c-evU=DU&l%fk9*%P9|1-h4L15ZP(AeUAwQ``+j|900Sx$vrCMs`;_MvK3{#_;HvVv+W=WOy{8R8Tp|icu2}wMx;8&&>eLmXvTLVn$H${EiA{{)ZSS2F+W2_H#uAe;#0y6Qfo0nDH7}Du7o=cu-K2tZ$-ILQR!$XksoSQ!W8$S1X1i}oTax>+zo$^d!iT8T!O$>IUxie}CZmwhbqcpfpb+Te!+ZkfqQP8VyVsvvHZG(%&NuZr)KONa|0s+mHgwNHe+|MErZyBC28sw74g3h#d#)+;{)}tgYCpvj*rKALaQZ0_x=!}LT%{aV1e*D&j0Pe~kl@cQ-IFdbG}V|`yQd-+kzJyNgGu)`*p*=zO~#3vZ}^=0UTV+4p}4RK*hL~jXxejz3qzvP$0K|cu9UK<a4Hy0!~_jR`E}JTy_2CUh>HL9^$vyMtE4iR1O<kn!VSK3rY=fHWwBZ?t>&Pnl@<qsC9&2DiI%OjM5sz)WUaQ==!$=_cEV+sJ)shju9^SIu=hos?#pI^qNt;E<tENuI#+!NyL+K~J(6J|^dXT(7fNlU0)+P!nfuNQ&54{q)`~QVo*F7xCds71VKp4sp(hU7nKU?%9J+dV;8ZOEKn)Khsu`08OY_0fXr4x`mO>`#P?`V$TFc@XX-FEW;}mi@g&s^H2UAERO-hnaNcC|jO-!H8Po6xQ$)mLcP7kI|ll+@VObs6ZE~<>fLO>!Sa<Wbu?SaWMX?z?`4<-lG=~QJ*OdF>M2Z{51U<$y(q-BUgql}mj{z(T67Luss251(VM%GXfeJ*r76le_}6xnE$3A4j7vZxC#pa6mi7%Z41U}X|(08Ex)sLWFN$n+6;SRWtp!|F8HY%ns+g{Bli6nfBbP;xMFL80V8f`Q2{Ffz+Ug9HOC&n2yg1{E?>Sq<Z&qoZS_BNKTviRA%_C@N0_NHpqnJ~|*E9UveTNCon%O<@a>ktKhFxA)s&^WJvq@7soeFd7w1oC(Z?PpN}(IMs&&dqO-UQer#|$M|*_u3<C=yJYTlyS~5KASsy5J*Smc`?S((R!g7(V?CY<4j=sP2VlSpkEda4ZqL^TFBr|H^N~D%LAWR=%)*7LZZG|qVVM61wPLtX%II(r7z&Dn=6Yrfi07;{(T>M4gaZHs0OO(nC>V>!;xegFRaz?_OdW4Ma_T}Vc0P?eCuNZ36+>4p(ScYvU<{iTGMUCG4_|(Zp>_=>>++Xbfp6&SQACe;Df@~Y@f!9t6S5maD4lfN%?&p7C=WE*cwk=wTaiNT144x2N6BRU!U9FVfJ&OcumUD$Lrhyk3?n3$tZ8_%o+=oeAViQI{EAY|kWPR#W!W@8@u(#@iHR$$cfu$OUJJi*Sfo<n-q2tQY9RDd!lN=nsf1;L8HjPkA1Ek4WYAbnoxQ`<s{+h`WDr~pQkEO>!d5h824#q(fhf$0Z-xX;j1j@KIAEy!L5k<-ndIgNpU1~^LXD6CK!dmYE*C`0k~Cb~rubB8$@SXeWi)%~?tvAH08CKRctFtT$tWt;(+Y-cQV(mexzICj&5GZwIEZ1Q!J)b2&<Vvn>2#eDQd|!z>Ytvcnl6wP0@j2Bj!6zt>H&c6cH%Q*;JD*?G7y^tw=9Yg`FS^V*<(yjmyjI|8Ajmasjtfx2=K3*=YZ|h=^az{qY{>AU3(b~U_E<(D*H(RAvkMdL>N7xY(SBU_kgQabR!gJb{^pvb@Ak$HS-cwvS$ZrDmI$>XRF8X=ml7zk`XbCmdM{~uM_4Z7k@?p9%0bv*6zh7El%$>+9*q0otP6>8)$Tm1_6Mx5Iv{8n%(HqvM%!ydfg&pM|EU#3*${CnxG=Zry$o&wRNs8tZN^D$=xEa&$MyIBnCYwr3l6F(v5QM7zUNCded-_qtz?2L^SOtH3T$T5;9*KoX*r+*wRUYMd~Mc+<VqF8muc6Kfo4JM7)xg(No!qK$D0deQ?NV=^DK(m6vj|HNBTLN(DZS8IyKj!7YpsJO;=blmfH8zqlnuJOxjO^q#09h0jTMh9(TUP6_6veP`_3_J(31_lRh<-j+#{L_`TPa1kZuadaTb6zUYznd(40QIlPfwSm<4SJmu%$+9kq2!yPn8+t5|F01Rc^%517RI%2^Bmka=zEmdaEdXs@5s@`D+~VE)E>mhw&hQu_<<Io~Q;sBwL&FN!p~_cGj2(}s9urcM5)P@M2^Sr4pV{CVq(?cqyYR%x0~Vm9YDGtnTx{b*Y+4EBzgF#>_tUskiI#C(Fv#s|H|g1m#f|(pTIovpC+=K^gDRCWffbbxl1tHcPF%5p!o|qUvpl!-*KLX&<4Wo3?ZttS={+^@pW9KkFt^43wxIGB&O<^|n!)5t*fKvIUZiK6i3W$N8Z7C2eud#}n_MYoy_xEnPPI(L**PD8SXSf~JO3wpqeYWB6Vfn<a0%?P*Rw`m&))C`B<9(1WUhe9+)&i@RY7j5<@H&i<=i6WpQa<15kgHpe&oaVdr0jD8;Ce$0f3#)=aXe)UO3ErFTzH>G!%dbbzR*ySJt;yXv=8G@D|sJtE>IKeAM6eS4AH3Ac^gj^||mu%)aEjFpLaAE2B*vxD#lEtm(P)akD!}tz`xtMc!ZZFGs_v>~#d+1nym#xg>DisY5bvmW2#eWv#UeW@vSqH8TC5Ij6r1Wx<5feK#l&vyk0X*%ySjRm(Iy%jrFoEk}zmFPzn<alBVyI~ylH-=jDRGhbzbZ%o$pzQ#cJVyD|5@O1qgp(j0sbT)^mgSqP3w!$Yd_Q#=ZSQ40mEt|>Ss-Aozg6<ewEPm?W4|sb^x{U{ig>Kj22|9Y{>Ivb+7a+S~VQy{5y37Q3%`5ZuhRgHHMLh?I9JaTImh>!`!>YSCO^EX_U&%{vFG!M=S0JDA2fmCMzc~e77-f>+)dSwNcs?vAbYJF#nQ`Gdt)M{#;*15`^3HD&#QW2`ydlTt3eHZfD%<je!LU}F5n-l5Tkk;pY;0~h5B5m3z10{gTv{tLK$<z#7&U}M1sBxgSul`XGIu8m#xm!PO{eFe1RD5IE;+ah!?jCC{3#!{C?1h@A(Fk)<fn>=0DS*R65OF#HLtLnO9z#)rN85Q;nz6o#n#oI(xS-Nl0(9{&Xmyp?dTBUs&V8|m`~LvEE??kmVB}v$ig&rls^{6P%OMG7Z!PvYdWxq?TBsi6WpgnAbi`;_{EQWnR~L}TvbBz$<+8@P{N1<gY^FANN}LDX@mpzI<xmmj8OU<Nd+fH;TC2}4m4rFNx{1HvDyu>IsMZaS0eV=3iqoXGV0{RJE(IPZiR0#DNs`k_tFf?A=cP!*5q?1N7|izuWRS91jsL%O@{Vm?(XS#3=1X+Jq;IvV3m@xTA|T|DR32`OD(shStc1!pvD+7^hWJ6$B#a9I0DLZVD6MgMTE%`IO{sP4BkG1d+S8z_KcC+?{HNMTZQIhp+s03&R93!5d&QMmI`RUF_ojYZYo&(0{2rVY2Ww<hZy_O>otH|!~Es*%y(U;>^NZDY7)}f;_}i25}Bzbd9i}4GoncD7}w^vmy3_79jLY9C^+|8O~4$=ay(!LwHKq>%<@z@-V}<L^{Ce{fZ=qYA4YK`B!~T7um5R*&?^d#^3J@q;3v1Ze~X5%17{2{H)~<tA=a01>CS7Z?SgmUrHL4+rx47u9+AZf;F=I(rC8LROx?*QUl8=>Ij8S<%zvn(#J5`w9EZwmeVnmjmt-KtKdenZkDcZq(~S-WeMAzo<~heR4p1%;&`&(d<u{aFPp$LolU7hJPAUWI@JPUtQ+%FOUd5T>b}Yx#ARCk0@Af^}kW8cMwQRSl(;_zo`SAU(DVs_e1#<iHP#&`y_@w+1!;3jW25R#{78a|c#|Py*=;RjXPch-txV{&;JK-8Jyb9^rRA_?+iVUMOa&bR24E|JS-}b*GPG#mPPzknHoa=Fg<+Cf*fyQn(XkMEXAPUJy70c4>ZNtX7F2{<PmfGuBgP8{f6`$#JBms+;m5(CP!k!Xq=N2t*`ZvKkfEl1@(ASRc8o4X3nt?_O9rxFEvd^!>!}9CkzC7lAbQ8Ccv<CWe2X;{g>4tL+_nULNG&*Wk<rF3Pq4d!{Kniemp{l>}r9@d5%V~g@OVNv@?j^3oUtSySM!Fjqb0i}oRaQzhUb%Twf}-gFptA53G9f*OUyLh$y_`rH$j?`gK}pUftj$B*6{69Y4oOxmrfC#Bt3M=vvGq9x{RHEay0S=Q@+o-?=S?PTfrJ?^+6)r8Zrb-9suX_AF~_lLzLYiuEe9PZEh$V`?p90KfQt`SX7E1A?oJk&k|~9zMv5u!))wg|_}(pxP4CEVpHn0=_8UGiCFe|STOLj^2RsISb^!J!wPNM*wg%WubS$@}#cnn1<F;x0-;VynNe(<$hFI3I!5=?snope;Q{D~!EoW3yY~Y_AQ${WrM&amhYtS|2W)yThD@R|}R3*fr;#pP+3CE@)unbhTNymI)<WFOmFPB(Ce?hm2lVVaJ@8$%^X)#edb2J8KdFz3DaAJ+*EViga(7X_f%U2X<pg~}d#*R79zu-s}n`sbHGr~HlsoViO9?-#g0C?AR0gzlK<!RopKm^wvW+EL_O^|io{7C|AnlLAPOFpZi*W7~YiTubo17Q(zXsidEMq35yW}Qbe3RXRZ)FLQ2X02c>?or4;`C`W$;1h^~{yk;Hq}#G#>wzHRuOO}0)SvnKF(?pUcVcfQjT{F|pn%H9ssL~NbwGn^`9y`ql1mo~Iqy<9x+mfON-p#P3PkmeTbmyL4#OocF9kBC#BJE13*lSeznMt7-DYM?!_GT1?*$osmZN=;{BT(BbmT{MG-iN<NlTsi7cn`+_m*Ufl(=<g6<`803$;j&b2a;u(Q*5Q{#3i9TV`RLNv@@l>Q{;YM4)zku4OeXoS+b5j&v474{X%_85QR>E*DbgBBh7q3x(X+`Gp3nHfd9-I4o~i>u{MLe9IM|r3YtBvM`AMv`HtN%#$BP-I1;Ly6~|}=mtVwxR5lHi&E)s6>1?^AlFf(`kiaKSXs0RWxpa-Q~5>RMNJB#09%G#D@%7#k)B?Co24|4GdYyaeo=|jtrQ<a-tJ7;LZJO!e{7krEJcfn9(iWTb#fW#Fiw&)ZcBRPpZl4Z4+r8u--19!U6c<M2sE{E7h!<y<K1EWLsq5ACV-JJ(bS_%U64_0IFj$5{sZ98g;MTg{FJu#{O?Hm?si(Q8}pnk^w5%2M8}~JwV!Dg^yOI;H2j-MCNq_@7l<}^8~2+y$Je1ue@IiN`bz#;1z5i35q5(`cA}Phc|+A@pa<;G%=a!f5c(zdkztHy&6Kp3`fhXyG*J7%w)U!}--=iriYq>W>1OyC)6G|yZh}eHz2e(s9Won<NB}h9CyM=PPx<q>mb4{C#88vg`p;7%$?nTvbC>sx!%-4G+;Aw{05Nph^%j#A$WozY{tJcW+0;V6Ix`443l)bYW$0A4C;r_4wi8p)zu}=fn#-xAu0bkBMdFC}-We`P{N<%d6O|T9)2D=R3N(VoF5UCh;7^>jOz=DO>kuJ^G&=cXsBoWgZ>N|iS&o!eX^c+&b(vc?AdAP-fuukkg5TNB)Q*ro;B9}uVCafBj#~BaRHlcUG%!3G>;OagGSCpT`Az)Ov=P)ZaN8<3ZXVYsq{R%_3Nvmu;%_icTm%Ujb_AA7q%s*f7{hDZx=&8gu|L%pAd}sLWZzLY>~|A>9Y0LsDZLoGJVA+}`z^q7`O9+JSc`JWYgW=>FJsv-hlXQ>om$0kvuD{w)g%oKje3z`hy}@7N*D?ZLEK)gBZg&Xx|a@Ov$|>E1hQWE#)M%4NCA;){G&f`6Z0{=I$m!S-gpj8>)Ws>Ls^6i3r%7JFFHL4D#B7}B<^W4q{DJklGL!Rp?Fjfi<pOY&clCWh0#mRs5Wd^f|E)96mB+YJ#lt{76ZQ74nXK*S?sdd7dMcJai^_=vxI5f^jlRbuH`1%+LAt<1~T_Y<7avu!z_rbvJMtaJ_7hQj<H+=c}HTb>1EETCa@yyY&-`3K~~}+>mN@y0jaGDN(c-3TviC9OE|PZIzyLZwKUK<J1LeH3a3sdPwo$3bmRM*V76V>*PTHBs2y-xM7IuV8+7rY)?ribR8<3{!w_P)B<_jMp8h|-p`G``<b@pQH*oB`Lm7<^%NXAC_p~@{hLp9f3a8peMS_l>v$5qqN{eWx@e`GH$D#O%Z0Z)bf|!@SB?>ABlDL~7!;muK)a}0vne``}c$A2Yy{D1qhs#_Q00~>-l1?GxD6)bVQ>=#n<)e>X!eZjG=W<^uw^{%WW!LE#bp4v;%+xw?MvH9qVRfw>R9>2XR){?-Z{Vs=o`taM@%mK*`^m||wBB99S_?0EpW?1!Mv#uBH_hF5E4?7UEE|1NbuCJmzfiz^|JsfKJq$El@MRiBpsZAfShZgItWJ5A=hj7)76#71^nd&6(Xy=ummF*|@mM%qio6Nea`@Y{a$wD3^i`V#`%(iCD^x22wkA=LR96<p_RwH`VtAlo5W7?g!{ARMa7BVAW79Vvr0Cj*Hkqb~tm|R~+I{&{&M`X+aj$yj>)Cv`Cl7B_Xs}LSt$3Q=l1B21B7gv2-E;X%;TQ+|oeREqy0o%yYu2kFROMuAtp1*)h!SGG?t`0&)r8!(Tu#=9V8}kNrJshdSoMmd6&(ghvd6EG%xVZEARvGf3laLbrMTZDbnNMh1w9x;z}H8J6E;T<qR`%Hg`JydPYqk{2bFy+c26NeG<(W})nA0ji$7qmtAsj0KPR0jFTfV6WB-*_Qz;z2t!B8_0!-4XZ-KL~%I{U0Ai=H<$8pt9lM^Rz3ll4fRaN)50G5@NpS|ftcWQMexGd#MaG4ic7+}_M$!;;WIA1xNxnUJi3m0hH5M?Wu`vM5}BJCwubT(z<J#kPW^8Q)z=ok3N^f<J5YLm1G&V{Oty#xC<mCl*OA)182g2Ugg3r)_)m^XMy(8kkyujB(?aN3Av{dYRf@%Fv2LPD>`jNWPPOFg0;Xb<mvGsFJOJhY?Q$rMp`Xek(yzZoiT5U^qM$i(6N8NPlg)dL0j`b6l#=q%Y44=D-?+`sgs#3GGh4uLtuJ^FaAhc3?VH|_ildQ&yj^Sq+DSWFxQE(pF-;u#(^MBftV0=$mAzeEyUB_P@Ax;><|yrVCMjk-Qqh!~JZv0zNpbwMjTm9uPk>48aeQ_zAehrvZI0rddb<*@LM?em&W$&(vKb1qM!h|@}$ekh3za(Z@P^m<IK!*8kCNc!|e`YhkbipZw{tkiz5)ugMc?|lh3F63@yb4Rp)p4^1F9Y#E%-)#oZhlkTp)-Dh2yoCi}zF7^HIp4aKV9Sh%#fS9oy(ICECXO_(me0<W$FyHpCql;3$o%AstzY}5msY7Nk;h_1N2)uFSt{7Sz@8|7c|K995th}E4O^@G$-?-~b3PE|r`NMkoFlE`A%Q%`;IMwhYmAJDzQBfOiI6wnW2X%X1a9KflTb$4*NG9#YsLsH>Wz4l)dV!h)qwbqe#u(7iVPYOL5%NcyE|QAX!ol%uoF(<>H|xklolP+&<j;YValFlsw*hY0Oz{a9wv<_M8G8?`U-aIqzQ!(1iROe`1&9e>>7HD*s_z|LA<GWm5v&90#F0^P^;1K?}*MFezyedC+14(Srmd9((=Uc=L@bp_?iOSUDYKUqIwF&ZHe7l4YkXD+y|Zozi>0&_4m8<1#c5LfS24c0Jd6ICNOmyAOk~L7*qh_3f~cW%B!lWePV>}$?oo*GBIc}2}EF^!4d*a07C#$0QX}0fNHI5O55FQS4!tf%89+)%8~0>tU&a5fsVyGak$ff^D<G+1d~7%>O>(zDCTVP<W5w=oY(Eu-*RR}6=?HvjGaw_6)R_zppXNf<6-d6-tG5uJ{oN~_330fWwey`MsAqYN6qII>E~Zdz3H^wcveX#erX-Ilyi1pjGy9uS}nl4FYd4Y?$Q5#cN>0X&6)B+8i@It<f}vwjRpNO2?XQtm^p)zg@SUm1^6}YMa$M_3dN-&ijz{a*so*?N@5{@l0hVgt6?mPEVH}=G|D9NNdXs)3T6^8(Va~KRle6c>2!;|ug_~Grt?xsIT=R<wm*+@A$&r($!iIoEmG@+ZoROh@?*$(yyyv|bXDvQ=8C;u*2!7t`lE*VEa3N$7($)T4T3uC!YG6zT9gDy*eRxv9&073P4(Fnm2!OYsNQ`J40lEZ;FcPoEtaHFS8QCZQ<j9kw;`eWBETpGeK9r>8=4jAJMiF~VUtYSH+Hi=>Mq($N-A`Y6DgS3ce#kICdR|9A+O2dElDo}hFyebs%Bsk;HTPcS!=ppph8!`8k`!v_bygo<7$Cg@{yAK&!2`4<)5qfg!5b#e!u~Gi!pm-oK;+gZkMEljp6x&(h$W(!=|CYwpbK!M%7b|is49W+4NOqq*Fi}*t8^nksd(V^QxGgICL6uIo|@j>q5W<Vz1vXvp<#zJsKNpO64fSKY%89xx(0L56r~ZDW=B@l>;O~K%u6PKmOE6^9g35W)*dW?V5=Z{^b0*y84Q{>q;QVj^tCOz*NT&b?Dj)DFKINGW+gXMcVF$7<S8b<HP(DkfefgeXwl;R<{xmo-DQ1ZY#EK-4Zubp$Tmeach%ZbVWN#vfjQ^S6{r}7L+Oz_&~=jzL5!oLO3N!k4Q2~a{mTTiYX+FZFd2RX-u?tK+G^z%UT0NPT2z0s(K}Hj;{mjcs6*gj+;#`Gp*IDMKCANm|^B`w^t&-+)8HmPmO9-<wm2K&RE2>pcup)Jx}DSdIW#lQe0Utn_8T9vA`GJdzzZyqq{AXy-RhfAYbL6T@0BPm6%vvgj>s)*Ct4I^F-|@tiJ$~LuA`UAh=yjOX#l#8LAQutl4fw{Niq14d(n2kJ4VJO_*f3hP%YN#frf}WxW9$`hee$x#a3R!6n7nO-=ALaYt1$hi{fx=}ML;zod?s-&2^3Mv)agMwd%cu!e#hH>@VRcW+s@waCJg?0Tx5R0+?@Qu-z+HvmqHR2U}0C2>9Nyn?LWq$kU2ep|@qmf(~yJS~iZt5;{#Nm=uA6V#ATfX_LW>QD!^Zh2;*XaIJHEVmV;=;PHLnF;~rK9F!9u51{Hk-&KO{1D)?Ze-jryh^XP1kT>Fx=tw4PMc47$H8vRJ2RXFi1GA6FS0ROU+%bP`=OMA<|5lsII7nuYzVX$q!_z5><h@j@a{IiTTj}$Rk2HQb95;YRpjUQB8LiRc`@=BKce884JE!SfOxzt)C&oURjwAfVJux81w-rYduITS0`Pkhd7hnzUgYZnj|v`qh)MDVkb5xYqK-)DA%azev@Ysleb%XD_9?*fW-@*$xl>SOQiJYsHVEo{85TI+$WQI{mQUs4bb=E8EH)n=Ji@H+|Bk}3^sk#uh(!24cw6=q#Y|j*NJt=mV}=qP)(Nz}vmeQhKO?O*OmONpNd;efG-IV?Wg4TrVjUJxQo|8V4*CV&KeI*Isu7}v2gFZ6O61UrY(}iBWs>R(!-b~WpCE-^qS|cJG*AX#-W){Zg$uKw!CK9_czzUE8y&#GKU2`>0(E9~@t<jkt6K|ZZJ<ga4K#lnh{N<HuUn-%7Ig-Zn>bDe6;DB*)jxE~CQsTV*cC#Hp+&Yx*U)RP76ftI(|wVC5Zuvu^JYxvf}yw2<tcX|FRgArIz6{^oD$}}Fj@md3$^YRtppkRJ(Xd{_8mpepxp)5#oh1|$2cQZv8l7n430wRG7Ubc+~i!RU@_!v?}v&oIw?eXL?N+~xjrBvd<vHYG$a7V5+n<-6?UOzWSh-N+zB86AOIf#mEc;8u**W+jNh#_;&h*vBBoO(OR&ovxW%Vhh{qk#a@Vr3Zlt{KB`=3I!n5~<3Z?>;2Gi3x1%pHQzmaSj{23T#(w4j}ZR4CiCg$YAa(hTCMcXdl+<nHW#uIlJ8;j29t1gE;sfsQHd2!9HeO7u5X_{xrSS!k?La>55sFJOYbJ8#Z22Y}~l(Mwxg6Kd+RVI^b3~fZ~J+Ri{Vz5*6!4w`?#%=%Ke8eRNb%oXRZQb2axK%SM0p~eM0h%?miN}76a!pl~)szc`U_qgOCH7vZ0<?NB4iMhgYVve+Dmcw~(12#Q8ie*l=0O#<SbuU31b*{`aO;M|grk1;Mcbg7AC!@~5DDh3O_6-EMv_&1?$1ZDM`IvBcD#hVmCsIZ^A~tdM|ouz<MoGCNvxzSBt$k)IB@uDCZ0mEKBv=lW4h;(aH!_sPS;t`^Ir{L<mg;+9-`-xz9CnL6FwOgl_n{}k(r}0f0Ne@1pnm}+1itA7JzuV*f{@)vs|K@<H8Hy!4HfPq!fi%HcD*XSybO}xulc&fLaCnN~sHdlc&Dteee2%(5S$;uF?M>gN@%iI%QZWG)(8-lguq)Ti5GShb=Rj!s~g_22vW?yw$Mf3e^Z^#XWz&q+EksDbLc|^{vdO_0hDzhQJa!Qiir_fqDv@zZKLsVjBWvnJBRI(#;3{A{mX8Vt^omV95G)4`eMNc?I(t()GUI>b$*cwG53I1*A7=1n})IoLN+~#A|;0c~iS^K^xr^TvjO~tazd(8JgY0cv}mi_$NSMHVycz&f3mQr@yH#hirL2tV6^X`-`=25Y6t7+rpdk4r{=q?m<95nBlnaBr)rNF)i+fZ$6{k`BYdLKU9#e&2p{3N&^CIZAKSefzJ|;7W;d+rK-5AhA1fyCO-qCVLvIh!kvqJnVF9WhOZZ@Hr%C!--Fpl^w<}N4jN=Y;nr<u(}2Gk^j%LNM}`RxT<OjnhXuI3^;O{|OROwP16^%ye_MsSp}m|=0Sc6R(v@km1_01ofd&Em8sm8C$xF8Fv_dHAV&VZU`u#P+O;1%|{o_j`fivKPtSaIe2;52F0o}2f*i1Op%1BnZx44{hb+V(;jw68T;lNnUjA8l|Lhh5T34#T+w{spgu0Vvs1OpUF;QtUD;;jd^8v;yr&FI3_kOdDEi{i@t4I~~=Ub?YRz@x1&if(Shdm_GosZfoiDq9jZzzxCZVD}r}vM;@NWwsg%Vmyl0JraQ4Bg4o)J(@O9yJTHk3X;i850xd3-};NbObVSfHpE1u3*;llnB-Z!y)=quH=!xB;o}*z0Ct`bk^ttnlb5?gAFOReTd8OIXgbjEEFQ&hMi|lTN_ENd&#g4G1SoK=kjDkk4GS;r7^K8Y+^Z1|0)hqCs?zF#0Q#OOzij)mx{Z(b;`q|)beZd{jRJcs?e8hXt~E<Gj0}kq=V7h>&+T|D<F(896~0+^F~A!X0W?Jb24p}Au(bo>N_v@2a$GzBJpeiYVpznZq$#uCz~L#*uW+(+9P&bhc$3<05p54qFKx`q$~VxgYm&T1JQ7csgJI&E@~Dr6iKfWwDNpztW=w%%t09xQmwP+IX>($xuR!v$@27;@gdtHvpMQ)W3<k77h4cxJ2T?o2aDJhDjagyjLrB5e3_t5lJv(RFj@c#B;*Sn<Ygu^V6*XyOey-UHb@ScyJY!ocx9rMNEGO(N?W#6c(I)Dt!jn?kmyM?Fv7iNe)O<Zt1kFnl!3E9YGtEwf=B|+~NWqt!Atc1I36#0zI2)ct!Qv49w{;(VOppJLTkba1%|#<p?rm}hgmkE5OWHn@!U$l%32mZgfmEJ!lR$G~02`0Uk&=-}G)Wo*d=xmu)1T@X7$5{x_=P#@rGg+l9exP7`+W#mME%tiF&vVJ{!TzdpILH;xX5>mv);b~l>eeT{nvkF|ASsM|5t=n6PT#<gvleSBe6z7K#j(DsKL`6=JN8$euF0jy=aPO!>Nc@(dQ|^0rb)ip(n!;y)Gy#?~E&qbVRQ%2J&8QYsY85<y*pU9=K%RQe&ZSwdc>bk_xE<eTMmekr)SUu=@>`V|Q#Y1iLJ)z{<MV3ujrcMBRGPTf1J^KfPYN|J4Y%PldC69Z;ctMXB@2_6j}3RuOs_L<HApoo~|2EgIh8w@%|7Kd>TG-9+D7M_n(iQyIOpChQhvo#(e!BUcjfzMYv_Q(J;DV8MR0Wi;-F*>cXD{|%V7%h`D8$fbj6EwMcSh*A#CtpnoNjTtRtSm#lgQtTvHCFVgC3F)l|E^?G7+<{mO?i8dl_yxX`lDN@4v*&InQE+il#)m^c^Gt^#y;yOPUQ9QB67cfzp<WgIfA31$R~Re^3}?2#)C!y!6~1K2?Yeu5wy5jao=}_u;_t`iUQNdu&FXOu_+s>p+fOQTjvf@J-FO=N{&QqQp|{?J6S5_rVvL<7x%vSjv#)Td=Lp8|hiQOO<jBssa|HBq+*#IuQZR3-vhy)tEIgfntTTdt)Y!J0fpQlfuT&PPz{Q3Wsnn5^GG&_wq*^4R1(EjaSOyk8H>*5kVp11XJViOd*8P--35OMPeh3!yg}@Y&U|&3myES+nPqT!g32SX$=W{gWTQ{~yfk@J+;`L6Hmg=IFlkuGv=4{G(;SNr1hAr5}Hq9$RxbTnT9$cV&(ur#mheO5!H0QJLFjFW_C$3HNIvCRzD>V~|2sz)@X`Q2y4r$#k^K7Zs`WQB_&r{MRVt5(->X-_b9hi(4Kcqfe_M>voB4XAQwf{*2^gbNLnx#6n4}}&gGjd-(t&4^tCsVj2d1^bmYfm@zA(@h!vFabaktwEU=gjcB4zJ!JVu^-w9^9^-B*40znFvZ>;L%r9l=JIcQ+c7HB_REz$6JDjWf%w-%i)_|dJ2zPSqdf)V5vM2xuXv@#2KHO5f(z&z!P-`5lJP)?aYJ45m!(ZAo|qC&(ep<1L@By7~TXM-yZs<+Rsj8ppz`jrBy@%g4TYWI_vBZtR4-bc0IKugZ~YyS9z69MC9aIihGKpa&kkR&-Kxu=eor@JM%F>IUos>+QoCk$U=8^r`O#=syPSFCWi(nlE4$!(%;pxmjg3xGNiKj8Ya%)B|&B#GsY;i+P>(cJGIN%g;cW+gbx8PN~ov$apTWGV5f`r(V^DRynDm^%ejz<P6wp8@|+0@*qmUsnrzSoS<2Na;Wq3I2telb1iMugA(A2Bien2KJq39MV{docTXH&vE`fKVb<3B$P3TIvI{N0DSpjJ_pIM8Uid%yjrrwP77>g=L;o~+c{Hh<8Irl}i8xz~OEO8-ESlg;^r{{Ot$OyM>B$jN=3ev{8f#t#VHb!)>p1d~Ybg)Uv&C=g-y<Xq{vU9<D+iXP{TOL<|?CFS{(|uC8T8Jn*#<cz6B^TQZbO2-J6z_E%``nHK$7Y8j3RkMKFNKm22KP5c6ki`#(@X$ek>mMVIr&M+SXzuuD6p4-OO3?58k5EbQ0^<;e@BKXBmOZhe^G`Zrj>aSPL}{pi=z`^Ml|qBQruaQc(q$(I^L@JO<Eg^c&i#0D+sgprT-*zPd3eyViO1(lXlFLc5WLykn(4Yeo24W*5+IX%$J^F;B70SDcs1wg%?~Y)*`(0SpPlrSrzlKKH)_Bj`<$CY<`LRv$B{zJ2wM=%^D+?S%HY2oMrcX&39^q*q={YQv$T;%T;wAEhcR}+-sNKTuT|R>o|LV_uMzUE5DlEbpZ{%HXu)@Ufr;?xES|xWtU6W0W)0a6e2(ZO46aVplgOIw5=t&Y6lC$8mazIFOXy7k6B;UF=S?*-xp@e4Oh847#Omd%|b+`xELqYk*3{3F>7LP?C{u(j^Sq35f90%)!o&T;8=;!b_wK)*MR1NBW+tR6;!1ES%)-sNKa$thnP!y;HPwPbiA_hBc*U8ZwPrahsLvl_cXCmc}yXkmM&Z$6(8UHyRdvSB}1!*3|KkNtGi1l$A2`_$Q2jJ<*GVAXaVo1I<y4VxTqt_0D|UUN@neveyG}<O(ecMCH7KEHH%Hx=(21#J)ylbR-;Iv{pm8MG>$g66;``2MeTDSPE5Q%)r5ZAxK3lGx?qhNB1;D$<@TFyTd@T{n@8U1K2joPW}_Caga<kG2$YRqWa+++j-2Ig@YVfZ2i2J1I1nX3TbwJ<6f4$P;^!APVlga(sY${i>`FKwxHM9bg*HnBp$S$=@+p-RzMQ&FUG%AeRaK*LRyr|<ZKm8kKS!0C*}(U@p=<j!L#ETSR~7^V)N5A*vi{n{YqR<Mg6z2^(p|M8U5WlvTF3_!Wr`#_DJb=2wkec4sY1PJaq{@)_<FW^l$Q+yvZc(90J>#>3k;y89VB678?^%f=LEL^vH-FGmwADz9!MIYh%(5&OojB)X6OPY;$9<xXp@nVgrN~LP2#Cik~VxSp5LFzQez0P9YUi}CRHxf=?95KG$X$VDYOxE5Fo)&k`6IJ<u}NyNI_~On_1FYctY%1`#6pDMiz36#GmDjf#Z=r?AQc;*Ec#w5!F}}%gs^I5fu7VCEWf4rBPFu)I_GF(gYy|08I#*`N0jvT2)soiiM6k{;HvEnCiv}BoF(;U*wS#>eI6WN_7cA6D4I-J!8&;ydB2&$>uIO5`s>?R4>zs{IShJ7?v0+A@_JWvQ;#!#)lD3%+ID;wesqO<e)OmW-IvD&(SK0$$?`wdBo&4W(If!(QrfexHd+oh(^X1u3_4199aS8Nl_wUa=}wm#UV*!|FhRo0j9{j)<2%-v#HoGlbN)0o;9IxGdkaCp3qUSSu=>E8J236)9|0$DH(g1j@snA$R^dBB(zcyq%R|>NAB29!^4oez48!Gz;4<8ubwaHpyX6V<7VfuFU~~y<Ql4>><-e1(EQSpdSt<By{KrE{hx*reVdY^<jx40<czK$GYI3-OQ2xqVi9N6n9!6Xq_Ie*n0s``>9T2fERxcbhNxkV8`W;&Fx(Dp3Mx$YQvJy5Fxp9JvkD@oBl?h|sT>tEmi#7$nA|2sUN+o>%1r1a<?*om)NGx|YZF%WiXyC1c@}vIYfg}lyK#NYlne<$x#fHnT^_s7_$GrA9;-u_4sm=N;D%NJEkL}&Xk20hl)Ck#OQ~Tp#d;y>J<A?ifs1(Ynnkdz>1i{{bi9_|4`(Jt#(?)A@GJ?l&R&mE5F)*}ZYrxwn3*l9*z*NAj+19`rTNcggytG4(IfMR-w6RLpp|cCAuLTx2-S;DGLxzEaH$b7$~<pK87+4S5vq_Tr%7l|bx9t6C83UrsPvd}J}hxXTu@khYs4GR2!~XtgQz2~>4Sn03@{5xg%jecnAHK(0P}*tj)-_nNdui3F-ekP4SW%ya0EeY-(AIVpzwK4z4fN9qJpgkFUn0grYXZ*@Eu`8Fji2FMv?YY5=kQGeO*-NB98{q4ciiNbR8lTiQK@)v<p3^&$KLor8Ox+%rOOlb80Vy#CXQ{Yub;2H+$SRDw^QlC?clHLB1hlj?Y?4`!sPft^8c#a#cSnKWg~!bob4`NJdF}!GekP-V_abrp1hxJPI+HYB~PsfZGoE>;(Wa+g?{jKS~E!SZZpX(u6n;a=WLA()E$WifE1fzx`K*9Pd%_6>Ff~n!Q9n(9^ns?=ql+ho)WY5DI!&+iBWS!4D3da?8L<P7a!D1z5U%w=xO?(VNxWYo4<}qtnm$Ias=x$0)f(AOkUA)c=p_wze+Ky5IH9dCV^<O#59z0~CEN>5Lk0!Z$x-VCnG&Ac}EHUd0?hf{1N$D8oNC#7)2$x^)Iq#1}G=LiV1vU3AUBt0}v3?x{g}bWeOePnGu?sf9H6mO&!+&|X)h*ovZpu3wi6sHn~Bv@WkDMDDQ1!DdWv4}ORPLCvrMw~uD*M;!#$KM;YcH}*^~BLoQ)Yw5wH7}f*au4`SfWed+}6xsck0v8KYrFC_NBd^VV{hk!e4@dgPUJnFva*Qv|pG{zF7vSN>x5j3m0%Fe#f(|oM%Zvso&=q9_R|Gf5UK!~rBKqf!!h&<J650$rgC~8*Tv8?el_p`yPY8c7Dkgc2;rS7Rl==tdZHqqEir@k~md_`?Ig0iSDu63S+kDWULP~pN<1dq5gTTN8m&JKxq*g>Ne(EKiJbfsJ*Ll1^38TFx<R$nl#X8ADFOt2V(a~R5>~4WTQZSbq=1hlpj$L~GX?shZ(MF2W-qodhvMND&m1eM#cQeM{B&&XldpjbO;N8X_v0zKx7?3e@kM2^-D<(bjY5z}sT)_3Qjsj(Uh|MU1iGo=WDIB@Bi%{)~??CC)uJ7tvH`qSdEiq3tZi*#%<k(s)lbC}r$GM=OcI-rW?B+ByW!_);sbhTWh|I%>0_H%EsKu@yk0&n3qy+k7V3WYY<EWOB1OT=nOXX&$Qki=SbMCGK9*n@XZ6RZT{rId4af}+@Vnr|eXQgmzZf!r@4xHN5148E;J8Z|rg8qzEFYDBx=nT_JeSd<@#)?`7<7v>%OmR#R85gYdd6!@sjU|%Np#aM9&t{`U9-w$HC37MFfL|IqUC@8hRD{=Oha{olJQ_8BFl#ECZ%j0H`ySt-efNfBx_st>eI+^dw9e)-W?8aA%eKY#H}AJvi@gHpoGhjAdaMiGPRru+DNJS&0+hAF%#59$g}*itj*%Xn7Tct5Rk~KjUKSsGsI-G!r^t=@kdC3(*=u5!;F!`d!0?Y!m8-sm4jT1(w>TZu?)o{rNDXS=fPnze`^z92jXMnAc&0;U^UR9x`DNRtnfen638m#3#Gu$z=0NiLMjx~d121zq8S}-YdbN8unv&Z<cn{Dd0?PPrc8eCpEY7L25qb9(lAKMEaCMbiA%VCc0V$*K^bLwe=WlNV;uX!f{&!bf<aw<kK>p7crk1hSVVH)KA-bK&1EshCd|J;F#V>MUTTEN!J?WWtg!Gv7&<}gb*9tcy(|0sgV0jwpfj~rkE6AQdrFL4l++?~$0K`pbF5o8M;u%=B)Cq^3L}XV4vH-XVt&3C$qom81Zz)DDLZaysWM4awBc>4pftub2tHvj{I#_sU+T_p%uz-3}CaLi)Ai^aRbcE*(CP;ehEZPyP0PkV`iA6OKxsclDKb#~G3-3mt<$f6ZZ%g$rv1MirUQZJ1=tS_wk|CAd&Ltah-6evpGjJVa3AV=|zBW9dL7yzUboyT3>>V;F6JfDDjCe4~(KjLK%4qd)ntkRb#)-w0YA6E-A}!F_;KLpR=6)N5n=zT1;fs9d3Io=1>6((%{&$W-vOiaR9dtz}S?BT?hce=A*q?YFPfK6`w6GGo{vJDEsAx|BP1T|Ff;oEI9J65{jJMkkxZQkydxwK7fot1KYz619C&)lq#Pgm)iI>3~n6+RA8$i3)@bgW`i>IZJhl5E?*)d!i167p^;Kwf*Tk#Z0&8qRRXF8S7N+6ZxE-=8n%*Wacpc`4`IgHiiSA24AyfP3{o=1Z&&@CPYYnu3lU{>1BaYk|m2Z%WY<1!;1#I>C;v`d5cUL}J(?P*;0-D-#)C(hMaVDKz(O<4QHyt74d?#QF~zFm}Gbjp;K3nSfML>&_-+Wk(-1f9%wZHq(z#1EkhKGbs)H`TU68qG-elKF5@Rpo~%&9XpZSC&=7mEfG~h9#>SDHTo3230HNE#=|=mY4YVDoH7Vb{uTf8v0@tZQvDl#{%A92DV69Rag@}8c@;{!LLfQdI0t*3E`b=XGRTETp$&QO?Oh5!6DW#Y@6C8I(btK-5XQ=l?_B@N7gcopi1n-pNT`ZW=kl95i14RB(P1n2Z+5#5#F5b{o|X}6$@2+pUr2C%TUY!4s`1n)Sc85SvmgVZ9(?=yCZ|%wBBh5aPv)`K~WHw$O+stk{#Q*80vnUw}uEi!O*?RB}o~5K$3M(WB`<jfbn!o5(4#Y)6NGW=-PBjp>z#w`g9NK8>NoEr2z4UBKoCtL9Yami__xwl!nc@3l^A;S^(mTUt-vz&5i}<-W>oE81c6FLCs@bsN-NEioRh8uqd2nPG(&cY@vY$ZtDx7<3UG^E)z=~;%Iiv+2Pdk8pAA`Gz^P+jhO|onhb!w6BfNZE;jO)2K)7gKMr63ik@cBHdKT!PNL(Mz@krI8b;q@1t8*E-|}HEPT&=}w`ZkpLBm_m$-Ey0OD>3^w!MYxgS2r5AoTe9dSJrIP6+Vhj=Rd?vgSGtO(eSd1-}-nm~|2=%!Jxs(V;<IurI8~;XCL<hhG8|eF^fnpqF_1O`P>|?VX<U(Eh0eF6Ss#8-XY8q}~6Thnw>>fXVusyP1#G(PF<Z?4s>^2OM=^$`lErYQYo0eb}I0^6J78W(aTz3dW5GhvQUnplR=)h)|0cvzp}OXHR|zN9Zynx35JfyY~Dw%B=p(BOLpjM*uxQWfNVwmbB<yAnrW0?P^Dh7eGh_<Fd9H{mP{Nvs^IF++{6s&wz?`F=R;biB%BQv@nU*?nkVXl@gP<^GK19krXAweSz6nDwkpjF2+j%1l<zxd;d{7)wR+|JEtybT#<l1HY#;Hl7RPtie@?%sO@yJrck$-JYxEe#?9aiYOn@vs~V0)t%6@j8S#o$w9mQUFr1PAF8?Lun|u{hbg$pD>+)Gsxh}=HEcElr9i7Q$@hWC;zD7a4ugA)o+AC*JoLI+Xi;LmWua&XXH{-DKcPpbH*!r$eh4(nad=Y`Il-{_jmbq%);6My&bc~w=8>#A>Zve<Pz@%W=!d+B}fOWv}JAmMRs!d9)XZ;81i5i(|jzOR9BP4xxnsPu)abzU*Mrqa}W7&aufowBd9pqRnjCia(s!aN7leGPawYd91Hwa1;O#m{<mJxC>+W?_)mE{JsA0Mxb^mo99=7%LnD3m%yEM$;K!7`eBpd6JImQwyxz~&lz*>c&cH9>R3ZTA7^okAK}74~XYg|(4xxoaSfDU+@th%J9JjE{84WH#DikS`rPO>;lTtpTL@594Rra3xQsu$)(`eNxCG^FSZ!HRLIRA&VmO`ty)$d|e&;miA~Y64iLq2F$djo>;T2B#Gv(2LXxR%4?a+yIaLX4%0t#=tIi*l%2szqA&ypEMM0@GNXj=)N0ADfVzJW(NX7WwUC6V^%)(GSm^itb2Pn;*A2x^mh`o{*sN|vms607&xLm1D8d)gUvEF&hJ;EI9M{u_l1EW<N8fm+#}n>Ix>{1O#6woViWDf_*v)$P#LIh^EL*X=oDYN`0HnNf1%G%!mDE>2;&<pxd!iBRjz2Bi-IwOZm#^|$^Pxetv<2!i#xRIwil6#Jl94w2BQ~3|;tK@8C^Mvi!_IM3bt`B8KZ&rR^<i*7!luTIZ)C%Td4@g_nrdS6VDg^+P~K+)Wvd}I>2AvmGGgf${0G=~82!1sN)@>?Cb?UJEuZL;R;viv{}vqJv6#SyWV!tyLLNw@hV8a^=Gs3fF!qcm^AEp<;#iT?-11>>N0Q~CsscXDWIWwj8~Bs4oZ5#3WB|0oE?~$61;+~bpV0Xpsu@l;1#{;Cg^Kh>1o>(fS!M}~Xq%HK+~9`w3fc-$o`QlU8yWgNT-;YHHu|mDZ<iU-C~;ai?w5h7l_Zq-j)TEC18Ecwy1z6cSx}*I_loOYCa4m#j&_?sw`{fs?Vd_TCI?J^v$K$)=ZDLEkon0I`V(_d#@Ur`&jsKpKZGr-&*`VO%bfu?Pzzv_y8p!UJIrqpWOy<}wUU{^k<0!IQ}GV-C@BIEFG)WE<(l0)q<*hm?x9Kw2CB^R{OKt%*Zc?mSjG%<;4>i9b1S>hZvsZK!a@R^t4h(83>8<B-#b%0FdeO{w#j9;ZZibF?GCHc75nalW1PVb@iu6lIQhs*`e9fODMe2Wa+TosF6k|3fgcc9`&af0UyYmfIYQ2!w3gtc{3b}TCrcovGs87R@6Y7etnbDzB`V26hN_go*Vyik;~e|c)nVD;58N9EQeh4Yp%*7VfNdKP=F_5FOqL{CI|QO6H*!EAsqoOUu;>85as%*T_r*|_r`9AIk8FFIb|g&w+j&u&GxMxG%<ABUWxM_W@>u;O{s@nd!i0>3O8M@GZOVJW9)#WPOoS=kANL>lg+c&?27(X2`4UQq64c_!n99b_=Kc-kA*nTg_7)4sVj{ePu0oEXogX$P?VFHiQkt2RI}g=T*|P(%4|I;GdBUCu7oMP*lw{QOHL3$O3z8eTatpD*+i;vRI4nBL`Av5~RkyDg+Oh(|AFkUKqPGy^M#B&5L^kNK#JGFI4p?JnQL>9I)R-@Nl>*co0&4agEkp23hNulhWoV9nUE${%7i>?b76u1-)_#drt6Jz6udRVc8Z>oO5i0!TwVN%1c0tD5LMwY`<oD*vL(b)A;Q7Geh0OxT0;B>EKh$l$>JJ!59GW|3B(tV1nh%CT^WJNU$I-EZ{zrM%-}5|cLV+LXf!3rc5AjeDSFBY0)%v<Rq<8kWONr@?xHhiRIy_9Y8M(ChYZU+K!@~mxHo8+er%am_|CEwi>3C?6;DLoQ|L4D~J|VJLegg>*=;WaheanZ00W>)L;c#qZe+ugEPtG~#EUoo?GW}@})$GF%eQVf`uB{N2y2QM1BL`XWZ5#gJFnLhF5tWhq+sF@*v|aAXr75}MRB+im{yI1iCET0AGfYXP5aH@T8B_*OVE_#d4-6clmP8UNftWz@AaQ_ctrx-}0s=^S-|xKjT98a=TV*$ROdBF#Afa%ldox%ZMZN$EBoKb5#f`s#P6!SXG;mmG|BKt&OMPbGK>`W<o>NwgC0rZHJ0l4F2ZRa|BDDQWmZ<+Y@VMZ}IcI+mxD9ha__#K$g_Win8AqE>27`PJJop6<aBw`h_K|>&q;hFspIX4-5aEXn$Z+tlfC&f(1*aaUJoMuNhXy17;mBwY7}W@p2h&E*S)(IGF$)pgqnOcO!@E4tA*p>^UxKy>2FDZsdaNH){8US)`%gfdVhfUoD}8?L_XrXwP_PrcMt-F-su-U48lZ?wh8nul>U}vk($eU3T<upmzuMd1<ZOy-?$RoLh_oJ?3~Oo5RwJV<wU>BGktu!2F;mRxfeShS0S7=}0vT|Ca8QUKfdCNX|9_wY7mz>z2L%ojB=4JtBT5MXhX5XcfeAD~0*T{tCVAgKsy^peET770Fa5ugT1xShw_3MRME~CC?TlR7=+=vU`n&Y{b6TetKc&-FDeraqc>b0DH=>U1-<Nn^kNz!&)UA8H7)M|It*qBEt@I;0y<++E=fD5OmfC3kWB=(duYIrcFU3*xxLRB3onEiSPcfZQtzV~mB<H0b;rp0Mm($;8Q^x!}zlLcl{@iHvPU``vrVG`w<0VgWZ1{XWLM=<u$g?+oYP8tJJR(ZeM_rBdq`^fKY8FV-Fo-(|Ivj;TFc9WA4l%Deb1za-gJ4+ZG}J^&J1p*L95Sc-7R{U)B*SHRrb<_dKeBdR#aXyk<aLNc6P30m*%2w`5#mvFm_3bahgg>3ARB3oQi)9&4|&+A1;l8K3V*FimzGmTHvX)(n??ij2SLWLchYW-KR$C+s_@$~UVWif(v{kdsC@rWrp*?O$z7o!lc?x8spt!)>d6GzSz3EEJXFYZdi&`pb0|S2=A`Sxepu;rjj`uwv)RaG(~ly(5z>go<<Gmj&WC~?A<WW)J`X<@Koz7pSMp<FuwBlsL2UF(LODYWPJ47WM`wK2MtAN`86TZ6p)#>UKeCE(jJ$3Q8&c18I3J;=JnOYQ@bXlXe0iR;JTF5H(jv&^?GVfA_VnR?+ZUIQ6<)8JxO)MSwR-+^rgnKemu2x>YZw@9yS+@Yz9w?Snt<0tTQ$=axdUT0VS8w>;Y?tJ73|_dkuJT{iLp~zdZL5LT$Xfo+|_aILwzVnOBh(AgrQIrMRmiT9*4nAHNmKudzkv6IKB^cdD`-Ht1J~q15u%ACXC2rXPzL501+!t)K%kqcSe{k<cRju@tO<N7Rh3pg=-L^C<bE&GF|Lh6pc|-q{TYn(1M)qT#pm4n1NPjm<0+XB>qB`VHs+oWiqYN5}6B7o^UEI?|QuvaZ$8}1G7Z|b?#2)bOhyE=S{BV2nyn~k)x5IA2<#pQnIcLv@#J63tF@95oyx={1{=b9wnA|LPy4h;t&+g8AYXsOYLKpa`t2k5nWZt*1Z*=i3ujbl|h3BENN)K0Em>f*iz<CqS=TxFrXb8L=ww@0=7LG*oqrCNE%#T&<8-k1{@$k=WBcv8A1@XPBYuv$k?kmPS@yTS`?+XhHXtiuQISwvAD<Hef_R0t`&1mQmF2^QIBFXccn)MwYL78OUJp$ZQ7piHTGie+*yNV4*kECjjPxDEB2^H<}~d-ggxvUjXS7K86)nZWZ2%dwvn?`+0mN%)n+%wacCJ#08JV|<|umgDADGCP;ZQQJTpq0neB~|h7+}Hebv~OcLa=dM#(y4T^}173v3lONL_jlww|CNZ#>$J6IveYQYMN~Gif2t@+RUVbj^YRAo#9qfz_IY1q!xyU9WX48fum=7{`rILEWmm;im7gt+V9#%>t_q#$^M;B7(|RzO06_q*{jR20NV#%5=Ub-pAkcm935jgHog+Lss>T5khm>v<pI&JgcPfBaC?Rv$z{^hRtFlwV3jxku4-o<$|+$T%~t96ilWfa?0d_1zMhkQ5yQwX}i>|p>RYrPjJvE`<1XgB%BVB?x>m8c%O7lOks{_kQoLNG-oiPe)eAI4uuWs6FUPQ?fy76y^jbudgC8;w)}t0)&5F%pTEqaJnCv}FkA0Fm%H8|!wuK?{>J=i&e@M|-dEk`a^F-R%gy^3O^wjri#dsjp;#QNt1@zVsD+_oL*&ujzJHJ6Ll;3eQup39IvJHuUw!w9KT8$YDCbE}B-*Nt&T?+|-?Q|5#&;{Qf;~=Dz~rwnOR#r=($Esq6~jh@y3&=LbM=q7`ir%CtheE4MogomF|l;fM+o;t(b3rwwl;|ixq`0J=vsFC@o15R)k3KPAMGbUzG~(BJK>y{#?HXFkFty0yJURM=t`-iABqWfp}NUehqUQZ1*+s3Gm&;-jW#6a;*pzbLt{f}nLDF1;W1xms0`GyFBuAIK3!99&Q2_4d>+M(ny5)nsNVFXy@um?f|R8%G|)qKYmXOMlP?;pKu~Kk1Q&A7Fo00eDEaf4E64)Pj5Gv64+lA8WF{HiuYwT~nvBU3nSvxJ2rf|BQSmI6)LpXUWmJGM^+?1*6p47z!3BaUC^<9j7hzdymr|1+CHxUafk1Ls8XKWFSe3H{lj7(KAPQhHRh4EsfGiB7ksUO&%d2f%8Kcdo4AEbsv90FPM2<eBxp%GkjZ8C<Ffb;tg0yPV$rRNXWFj+YWC_GNOP4S0iIr)ZrdH{U?jvCC;(|?=rWhUr0|V5ois!08s{(WPRe2SyD_rHMs)8I2hg0>$$rLAp+Bj<SF4M+M8wQBKiztCObL~0H71Wfef5^vYa|GjA7|^obbxo2-IZr1t<ck4D31nyqqk0q3n+AdK0D=LLQl|s`rFs7%FOre*7tClYqASom3NX4IQjR!uk|Igx6euZ>CMnP{r$DD<naSSibUK}>aeG#xKoO7v_|`SKYMOK|I<ESw-|C*GPN#e7PG^ZiX&2^M7^qPcMNMFZnO>_VcX8fia+dQ<O@UC9nv)53_0^O)ZE+~<n&1R2ikhgdsGdw+O;FUt^d_eEWQdxWD3+0_xXHV^(qOJkx^lcj8iWV$Dm-8;e*_e)ufjTtl!?+41?G(I%3e=Vj37Md3J+$iGfxnSJkE7-Jg$Px(nyd?6M<Z=IixgJ@Aht-%uSV@;N*dv=6F0)SE)^#e)s0Iyy<1gpI*rF6x}_Ju35_-)A!g%De;W{ru)mt`n@OJK^wW&7e^WRWq0si*I=X7T9%`Ry}2NpkTjdtNJ$|U77IvwwAA9cHr-t$F)O5_hT6gAn6u=_b6KBGpY%mDIyWPJk-uhVlhONQ%`tNkqcltS^JIfB^z3{}4og@?jCwUAhY^?jSqX{@RRuvLm@TN}6pU4=ng9yZKmaHpl1^nZsX$GWu-OOnLrYc4Q3bTvEXhJr8D$t4000mG000mG0F2mcIv8syv~YY2NJ_K%l^Bv+Be#SWT3tM3Hh76HLmOv>)+?V1x;SKIE`tFrXFaPi<}NICu!wIN5n>_SWk?&B&J5o<^1iW&f+U^e$M;Q#X2K>g9LZX^h;Xu3yFerY5b+G#-lc_AE?T5TLmPr!XyXmNO0>kvL#92=zDxoSivu%+f-jL~>L8iJ$$Xi_>J=USS@SHacZdc~6SJ=mqGwQ6J-o&FMX50(%6d*2pRBN0JX$Ck(ZbdDu5y>7h>f!&1Yso4Vd0fBdrElZ1Z~Di4RU-n$!LM=n@+`Aw^KGNLFj>k5^qbDd3-sLo8%ozbM2lQ6$;&55b@;X;kh4Af4~s?50l$SKB@)nqwMwU)ET+Go_!*tC_yxC4||YI2P23ov;jjH>9`F9zJP!hvCFY-zI1SDrxE)Ar7fVBh??nJ6-g%@(^-gc<<>?JX^6<GKsSkK3LJ6que0wwG;xRriUXm@2={AwpAj*$SCEynx|@)HjEbe$7NuVu>>A{R5aAg8fQe}Xq!3hxx*;x;*I`?vix%vzVYt`a9&uvDrHIlb90J0}L)W>|B*xZQ-nHPTvSHf6Rbo?yOvYj{9u1-8#+}%AgZbP}GG3U}cD<6bM%!{-UNRx(jz=*gMHZ4S7UT99CTgpKyigVGvquPVP{QzbDZ|@oX?VR$V7N2T&;kQ4M7i9g*@(ySDNJZ(xdQJc5^4$;6aL2TjPY5F6nEJf4o#jnw1~I1u|F`mQ;9W_6-`+cfoO5<M)w&~5b``;6e5+)@$`uONT||x$W}BOjya?8clPvLnzX&68UiYg1QoC<GWeTJd0W7qx0rmRp-jVt9(=_;09i-h<mo$f;1X0w=8|8Vln?UwjwY%4c1HsnvAJF!<h)N?MOg&<%Ar?K+!@lmKbO{VMqw@c1CMVM;~u2}Z(!47q^&>6NQ&YqDlAJFhXsJLxDlGbE0uNy?c)L$=U?k3n}hS$u?HR~^l|CrhFegYr`#4Cv0GL$(%U1_a12NJUEUNGUDO)ZH8w7s7QbUO^5(v<1w3$EvClxq@@r##jjsnZ=d4Ln#oV_5ME`S$y8{y@pbLSg-1H1{NgGpTjml(PDK)>O=8ngiL?>30Lxb&(4@~a)OS_cwh>!a?MR`p|xK1W>U4p&NmG)RagK}i&hz9aUrs0}xqh<Qy#5S@U(}9wTpKcaSr_(<U%mi%^hDF!UVmKW7u^>^zTWp!&(NpL0H9jz1x%V*4kjxx2?qlZsK%RGSp{Hh1AJhbsyG#$6NqrN+*?>-D5Xoitm4Q35WqmtPR>k>r3M@J+dAh9zh}1hGrpdtM2BTKlqyq5*R4R)|`ruwt-*Z&oOs{PVS{V^FO!tZ@EJ?YTi?!?|yfP{|P`G#-x;msoSWqYqLb?;}21xRTn~Ck~JCp(nOLo$Liz4>6MB_iL?9_9f`G3a76K*;23VmaU`S|(y1yhV28Qp8ewzjN@mwt-VAY`L?LfE3A$JK18hGCjgc|4ZRx6w|o(t^u39I284qXLQWZiO==j@W7mf^jV3i(?7IiSM_t9d_s<#t$LD<LmfNTs*E9CG8D?>s+qUzz7<+5d<;5cYCMEBIM8<LdLTR85x!d<L+Gw*Q5O{dO$V<bs`~gnnh6Yo^!#J1h5hlcd|(7al<pmIroj2eUP!wA{4_dF3Jm&1j-J>UG|B?wOuwuVlHPwIr=V2IMT8OexZqr0H&)8$CB?;`_D#Iaz}<BwLEwztI(vVz$vNnB&SeHkO?S~4`pdj=0-asccqvX*IaH()Cglj&^@V;yb1gtH*UeCT8hXbWF{xkK*xxLG$Z?auEaq*9NVoO6FSvs^)4aDfj++T6GJ&Tk=66EACYME!KnUCc|@e5Z;|fg9Bg{;;UiiQkdQ?HWU=PK81Ib4%YXup1J|tpvHBV*w2Sg=r7T96I!TN-)IUTGMuzS1jOI{IqI(@UBDTvA3ezir5;iZE(eZ;aF<(fg=>{i0x0m+9hiynK3grOY<~Y(ovxjm?v+{a|WM+!~ds*MHX+>384bn4i<9k!Oe*=Mth@J+u?o*2|Q<&cNcfaNwq=<P~Xmbb^>{S^?!|DR)g&wQzY)tRggT9M>I`RAgC8YMNw_tBf#OZhfJe$MI*eF)OW}eo*ndWEMU8#*8;;3@d-stINOdCf$r8^rvpW(%#iaz%4p<9bN0l`Cyw@edNX086nt<yTCmp|Nl`{%+AYp9TaKX=zs^rWE}0orQ98Sf{uB6k)<JRcW~wBpjBz?D%YNaR9cV^DEv76>52Hr74AwZUIqn}{+&#3r5fQfg{p1HsDy>sXW2CVAAY3{|OG3?NKDbAz1;%VnwU^jS?x{?CcG0Vc%`(m?3%^^=TtqE;dsvO_&1tUujJxrF>@5?`?kw%UwXt3AOxX`&@d*H5S9=7CS0#ixS;x0whqtGcm5-yGwDF%&tb)N8(d2BNt3))jPku;~)u96jz*(Q7P{^416O2j2}(!y%-XFO;PbdfLM^FwCT^(1?>I5lfd}6ptBRJP$kREg~rBbkODULt^)P&)uw2TcTcW08EJKAff|x>wjfAHTmJREsed7ls0bgZpqQtj~y@85lGPe)yIO7KdF6=@h_j#;AXw2dlRdR&Ey$Q>!&$B8AdYsAV@kpI(zQ?UaX%Gt1y8wpPzph-Xouj8$r}nEe8q&j3ha2Vn`nuR~jpHU!zdMcZb^aEbpGnka|Zopag9&ByGo5V8);;bHvzlOXJDsWLV(%RI{=9{l&GL00BcXr&#kk&U&Snt0FdTWbHapA++vEgkry956k+uicPFE4x8CeRe<A(-^ir+*q%VIM6ndY{TjVK==(J#Eo1uA<=onov5Fd7FnaT<y{u!Y^Nd^I^Nt&e?{_VB(PjT0^4t2?tC<>5t*?C+ZYoYH*}kq0@%h;S(8ELoV{r|h=I%ExBSTFs!!Ch~H`gcKH*yTWb=Ee=Y#vn1D5o6tf{3?mF-6`4?!?c6pB4gJF|&89>^7{}#->=!Tg-|W8}D^cG#C#ooTfbYdt+%P56l=(C6!L<ZAwiGmGshTQ}LOcp9yjYlJ-n;j`GQY)bo%pIoiX{mOz#{2{AoW$9iT?8<Cr_9G23MVpO5doQM}{4C8B2Vi9F`dgz@~<X`9LVGfP?okMS}gPnVkKUI%?iju9Mg*D!vz-A;tQ+cKkVpsY-z8m#}tOWGOn}iqQAOqS7{I8wZdWce_ZupeqAf(3aE$u!6=n-b}7(rZEoPROXNx<Ecc13ORDj~-D<MPW5rg>5G+Wh+Bxm&h4>MH_+)I@{e9*)4cEy&YNwE@Y)M!}0ubS~2)d*Pt(95?(WsiIjw$*958w5Ath41es_yKo#blY8eBh55y=VV&hvX7D_X31{Pv7ciDVv@jiQkJ3B`HJ2_s89SRZOtSfpfl5T^_o|wCc){q=??m?u6p;Cc5Z%AF&j%UUw5s;xi9AOP5jjw-v#x!^?s<_aoG<NJXy^`t<@V6m+zaa8PqqxcEJvL*fkLrZ$Sl7BEEle9MJ!trJ&^#)!my97c!H#1c+#-*K|^1G{)uDzQli4YUiXG;u!>RgYa>PXmxl0TJXA4B(<eSK#b-@z3kRoze|8oEqF-Z#YFBm1u9-<g<17szz25{}!t>-^Dxa4ghR+t{>~}P?c`;9DnW9B4?raYCbXKZ--ev=vv9lvr%~94mgLBJ-(#E8qMMN~!EVSo)cOR5MkZq55%L1$>@TB`cEJUbzkc`4+2@WPL5S*MybA9z-w;b5+Cff#6e^0N@#1;`l@2}Q(tg9y_MCPKi)`OnooK0~1<vf}%vNEXJnkF8YYw|d1648l(x*3NCeLh%DulfQR`4%TZZcsOmUPk=34{80zBun7BRDJ_4$8|mzsSr~|aA9?Y7g;|TXk087!P7RRxECNEh(}MV+k*EXy_RDjXh|WHDu5k&<#wtqRN+xNE&QW&R0j>2%m84Mg#@UbeU`pXdNa7YNL~X}HC+WP_yT^X5cV}_lPcr6pQlo@^#p5`;>g>unpfa3bQWvp446USS*QRCxHPzU(zQlK2A)>coew5q#l``t3Iwg4ifm%KA?jC<>6<iQ>3c5bwe}tiRs9{Z1`8h?42Q&6I!qx^gUg2eF$w<iCe}g(4n9vHNdzdUtWIeGpa5Q-^QUT^KqKY%Lot5<K7EddNueo@wJhstrw+U#c_Jq4Kt{%aYIL=e`Os)7W=}Ucd-_0SKM6!8X1J+>iauwye>9@UBL)Q3F+HOL8f%75LUxegm(0N&4H%BN<|IA}tZi20{rlmG*)6-Qigf-AIVcZnyPZ52!C=$X%nGiQmqie{XT^H!TJT6pm4{QZ(l;{{?x@vhIix|fiPhb57Y3i8zDZX$iL^H%8n}&<6><kFm_9}I8x<qF$hRcXqh_$8Q`+JUuI~OQU<oI0RuhtGWhpNg`f7WEBu+QAFFrej$)X)BgHC*ZV9eSY^*PN@$-_`qoL~l#)UCA@t%PDk55q;282ve#`eX0{|1EfeMi`+6ZmR5;@*sQN^Y}3ESf_bxD=Qgl&t&U6I8qUpz;MKh4MiKKea!r=lC$&0*mu+lgbTHv!VZR^!L!F)a?f0qa-BuS9F{<d%Op*ZswF3Ja>uPpsFyb+lY&Q06W#h?7Tld}VT90J;q~2RWMQV54F<JIAdBVl93q%*kkbf)xPIMIY&})UNQU;K<ph<=R0f<i(6q;t<ODD3W2&5Jm`U+IS|wJo!|ol&R{DcxL7UJ3crGr$+GzmT4^nU}OloWxuRvQ!;`j6*yJ}S6J+rKjU4#X@V6*z0J7aC}DHR`pToJ_!FzXIBY}F59;v*Y;LYG2<Z#qB@8B5^0ng$6gEhs^}6d@d42^bG$PvOQV>y$BrFaZo(1Fb-5W0a%$`VawTJNpLnVmf)4^e!JDtyeqzb0>cYL#;6rc^nUkj-hJ0lEK1B7R9oXWT%kSA;vr37U`f2=7ba-z``z!^EtU!UPOKCP&(!NLYcTb$NNMR2wA*3=LSK!->ORBa2~vAL7aAz?=1j;>qrZhAUm1kFFAIS*cMDwBN)kFF6grc%!cC^uneLS0TclKPCi>jFsuav1{FN2dZkTx-$R8FCt6@2HZs*O99ZB$N>q>FZ!Sf{p8>75l(~7R%hjGQyZ|p=ne(v>^1a~`3@3uLS818H>e{9z9>pU^$}vLaQq+dn9eTUSLIlKeVmvfsFHM6XrShrAQtu7JSNyFa6Mj9)^90(*p<5HBcr!z&a!J;>pc72K9yGKbp$Q9r!Hdas%d|Z3*U@7|9RAkoI5>EOsakRYaGW1)9GUY6xG(%n1n*CcpJbnV5tar5lu<K^x8=dxuME);bjZDI#j8U1+YrcRB|NqZv{K7lh{ut6P?$J)WsfBc>Q(#R@mH+*)g3A)@uAV!kVXCgOmwFS$WsaUHT;V1Jp=a2PEIox<T*eM)KN=#mrl$Rj*S0gZg8^tsgQ@Fr08ZB1MahMF(TsVo=guK20)TC1iq|%KaJP#BCul*ETBZs>C}qN7e9~8)07ATaGuRF2Zpp)Nu8-UC(2ZcrSJd<Ot>Ce^TR97@Rktj*j`hZ;1a4EdP3Ft@g@C>5<q=GR0|>ln;4HhSk=VIgn~bQycKQ6`kGfSBE{H3gXGRlkYB|-i#W%0otVb$Xr=-1D+zm{T4G_(7Gc1BkHq1^+_5AZR9XKkF_i-1kLjKIh(JhKQUN<29K14)rS+c@oLO6$kBDYKfdF5-a>2(?#X8Zv$9aXQ&H7Ad{MFMjgli#3s2@qKC)@;QM$&USVkY4Rtbux>;8EY^pn)ZHwV#a`*rR;g7m-gASXo|Y`Ar#l8%DmYOC1N@ILz8x=~iA?!||u9NPYq##qoNE8>EEe{i=r~NuoOwtt(^vWzTV83%GfJOxKkg#nW*<MF1Jq``I5g&x9%a1DCkkaw5G*uN1UGjY^JHmZKfhw@=l5OerC_kCDFjW&Lh(kwM6sMy9&L76Y$&W6S~yn@!v&tnsj6!ssAKUg;9h%#X*SC<+YCgzA29QmLjGOAzp9N6U7nPw6zbyOr$rP+%H^`>`KqpQU&&Y4?;ikBdcu1Z5|0PlHiQbv7#)SAm`AODf!pRAYpH1_eG3KrfA;2`^iJ2U%!<407jpZ;AmDjWJ}Akz0)TF2k_|YolVP?}iay3bNk%BrWsD$MSKP`2}TDg0iQz#W^1-o*Row(4q$c@xfqch!nB00_?)H21v%2yEM6dsV9yfISrTXDh5F9K~9|LF-!d^HI{%#gtWxqyRxZ<@=2K#>n`C0M5{29F@pxSn=k7Autgtdn<}D5TWfX<eWBspFA9NZGpl>aOst+uEl9=mVt%HN73EiL$nBPddy1s;K*P&f`PIy%9~<$roS-@Uszvp_n&!mG(DUaD-!*PGhea`XY_v?$g9pI};ON;%m`C#olELV%Sn2QvTpc|in3)-i?4gKh`UoxjX<7x*C(zZRLJ)rz4FZEjNYP72-3+AxN-=xg)5=?>u4BkI=7O(qr|V(rZsaZAt;CokHY0-`5RP^IuGWmc)NAPrj!xr_6ZT-2Blga1P#wYWR69Mk6==626jWUxqY>XvdDyU8W5&~AlYfk(x|0VyY5`e|IWkhC9{yroLRtc-TpF3o#ciugb^p)AL#HxeT~2`Pk!QK4VB(n@C5FXv*Awt7pb`hpq;|1nn;_K|MT9Q&>l$7HD%T?VGjQ8QM|+<f(p&!O*0bW$0;dmu<g~8pTEQX8nu3iC(BEtUmPS(;6^wCbgZOpxs?zP_T2$W>m+?d`396TXay4m232Xwq?aNkIlnKU0e;U)DWV`rO^=nW9F%FtGvdmf}t^Keq^oY9YHqhaU-5GuatK640>3o9@@-f>}i^a{D2`?r^Hk5hrxo0mBvUI$JkBX_24tr!6G(FS4^_?(KL?y*^=%njE<)wr!8kf2Fm>No^Jrhn}7D26A{Z+7jzBMjNiSn+sp(_h}6oo?I5v~GCNkpXz<u50~8CT?Wn@8V#5Mj1tO(DW5qCzz^*oxB)Bk)afLdmp}Oswv!&0cJW+!Vn(P}=g>$N4ZW;z<=(9MBbqY(`q?w_HRmywKo%<UhvR8hO@qw+fEv4=J_-b}%fDuKnD>R<ll!t`CPNpe>g1@cL%#R&FECRq2KhrQ#TdiC<OU+?UTF{;haz6*{!yPXQ8BXW?=p2Y_3nKoljNLOdoV!wg%G01NxPzA(G6^qIi-oPfgyT!}}Rsg&}RMZPk1)XEY-fqdyEQKl=c&Z4^^-=z29$km+|<VkEt97j+2QF~U-EAiRV6sjb!ENy7BR<pI1#P46OI5$i&I*65htNBDd?)JvjveM-2<#BE(Qd=|;9K0Fldyda4J93weK8P7>7`eFprro=JDHCR6Hfy$(8;{bRe8$!Z6w**s+Q>~$>GLN%VSott1T`s+4`LL%YC8SEmR9_n#%tXPgJL^9{JUjL*v7_;hS&jgg1iMh#c?voumu<Habj}@Q7@IhoCB`pzfn5!(N>%fGqQK$3`2QM&sCV=6G&!Us(y=QsNxHkE78cRNAAOE&5@@)vc=o)^4c2m(}~{3{7<98#8NDLV}lmM1}MJ1aSAcw^GX|7!k(1kb3$SrcLsOxambygcq)knk>k<P+|(R(_h{U|vAqV&vqCzo<eQt+!n7kS`0tGgT>wjjY9f04R#ilIvnh+nWZHovGCvQKbTZXCkqn}LJzt#vJtgl>wu6|56ABj^SekBk4|yscV3Ag4V-&CkvmoAbjQb$M1L-%V#@o_0sTJDj>Nm6uPG<HgWU)G*1`KHsW^Vtd{?_efdsa}s#d50dd?;ybDc$<{N?-2<?e2g42Lr{cT_Pz2&2TZGBNnS_xG%~dv#e}#sDW~}C}c!+C*P~}%nz<|4r1W+)Z*ndoMRnQWN6a93F8d8Vnk6CWN3g*`;abSR&+Zs`-l$b?!+oZ%}31Z=OCnlo7EovFoM03;|`K073GyM0H)!?tZY5!;$tE7AQrLultv1NL$+fFvjz`TJ|(|PveS3#0B&D-HXt04EOL_h6+UR{ak9%aR49Z!DWblYRTaVAD%3w$++miS@FrCSBmL0E;ru|e8lH6zUPMj@?0&`07uQX?7n5a3(a%S2;pjNJ`MZ~1Hn+mgm!w8%^%es)xB0%s4aUWmI`-Hv0q{~aGp)lm%<AZ4N6vj{Wj(I1Eli!FJ~-Qwvc(6PX5ll~oO1>#4|$0!2yB5<Tm}ci<W*@U1WEl!poO>%w4O@v_;H|bLCv%mUf(sXb?(-MdX;8Y+<~umEXY_H{*Q{Z*wQ%S>5C&2lbyR0WP@=ckF&#+F%5=_t@%)!Z<{ZJRw-TR=RZqLhh<N&!k51%To}g=ara#x!i1@RLMgtN*y<Ab)lp57S8r(-PaA38T>8V<3k2#onr+~OK=XN{OwrCxXP3RfYNuJ&5Ht}L3LYt$QLBxfxoKQsKrGp^0T)PosBOC6zV56t*rTdOxmu;wpTihqyAszrMEgNd)O39NFg3O8gL6@(5@~*Z+9M1*^$-q|n@VSlGlU)vI81wSmv|I@-tnj!dT=(oI<t6L6>-xSv3CJ~-8HazT>?h48o|jRsm5UQki&ZA#<j{B;V67PoCn{J8=R0hr)(GLUP+(<?f!^-MNGkNTcx@kbj?SBY4Cs4#DpY%1S(vAa1KMtn?XHY0Nx8>M_^TbyLk~m``#`O*$!c=7UJ{hP?DW;gaS}ZOgQ94zBj-Chgyfj5_jo<9yK>MXJ>C&eL#i?ZTd&YTPA|ccqAY3jCVzj#$fQWqRH9DKqQrN-Afa|J&aM1n1FM6Ix@9{iaIq|j!x{uKKG8c9a-Z+Ovz0e$$01hx2xQxXkh^~g>L4pNlOKhDqcmsIw-n3Ho6p_Ny?)%D%vaudm@^~T3OGn3=LH5S^1&3<;Jjji%1Qs3RlL0>d(;r890^Ig{w?PaHF<xmSjZjjVtS#S7?{i$9r~mEl}M;U4^#_S_{F|L`lap)W9lB1ni!kI~Fu_eG;+Y;w^0Ui<}o^-WW!Hz7-<1ANN*`*s&}(o;PBFes}34#5Gy1WiPv%4qb~=>R<>8^sSb`w=!+U0ln=WBiu1kzdu5{;1~e;;j!9V5wFQ&NAZ;d(DV$L!B6D_e*J0=RBZ-iTE%K)7H;QzHS9|clmzjE$~Mxj5K*}~y*$j6w0<`3IYKFCN~JOC=T`#khjC<k_JiF4cc*%pe}l|PbVI{)?eC>XBNtl)9+-~Wer{-Nt6e>Db<rT`KlPDXa2p^oxJHbNLh*Nb%OK=>#`*M1a7QZTXsRBa?WqnoF&en+3O>jPJdEWD#V55Ez<kdg!<a&#CRsC&#$v=P%(4w~TuLM)E90#Hbn7>}!18btmytW|JEuIj1wS^*D}R%D&FlX1Qbd~>^3pDIhz|zi>Sn9;75uWCpn)fh*Q$Q;)^el>q|s${;21hqHrEtW4Pq=#x^)_x+g;aR3SHw><mJ2WypE?I*pRwOF9H7>rcO{4Jiu6Z^gTwkags<#_;wGIu9z=LLkr>C^J~M+?QG)bDe_05My_!fbUOKtmtsAY^LmNBH3rLs%|_wKYRxnFiWq1_O-pZ-(OE&lWj7~78{LD*T@`m0E#Z8)c5=s>{(I`{a(i_~MZ_M6Kc4hZZ&oTEu@fclI!jV159@6kdw!dFn=3-)eL>LNC?hiDzoSA@mhTObh5m7dMJ=F3F_#63UzYBvil*tera=(5ozT>5+mnAu>I!!MJ<7<pI^CD|Se5a%%8izTz^DH|&p<#Vn5agH=i4MJlmJhSKfv(Q2)3%kS~pfWZ|wTKgHBzYb?bs;#Qw+z%n+i8E?i4!kWC;=wRIYlgu-dFS!5bK*!*PS8Rza`G<34Vb4y<s+8vKDiS+Q}gv&y`JCDj!X|&BA4ySRP3Y`-|*)bUlRA_}Z!cfvzru#4f(Ev83&Y%`OJVYvJ-@S<PHq-OT%3y_#q=3I+;xUASF9RvS%RK>*LEby!!lf0dJ3xO)Zu{pfX=qr?NHz~>AI(@>l9210f!rC`3cnrMV<EFvezj9-l7~8Fx*dSfMzzx#vEuZ8Gq`G5ZQr{Tuw_4O(f037pVy0&h)QZ9m{PnQz+AE~7wOGq+VRcRIZx=GX<4tsUB-Mz%9{#;$WKN141hD2Gnm@F9+5Av+Q~1+3LXf&A0g2#vZ7B8Qcq&RZ2&oH0d5s6hg%CCT742wNQ$*suw!=sB?174|LWpi=lgTWnB$`c8>wjOJljNcUYk9LeHRxhsVJhQ>P_b)Q0u~<RYGbId?}~gqq*$~7IVDEQ8-I-kq^RR4z)Q+HxQUE*4WTIV+Db*>cIg)I9E<mQ1ZUaB!K2{&O};~S3YRS&H~{S^*S5VqPAcc4*cPnu8pWc4}e5q2&xw-1@}1qYtxTUJG@}k2{m0(V}4Zz+Q5YXn@f|?$d?6KJ=Nx#Vx2MaEVCzAruJrJJ_beUg<lt;@Rhn7k1~c>5}7C->2nN}o=SV%{+r2TA*#3U!oLTZhn!+Y<0nHp2*duib!9Ly2s!WQorjzZ>r}a$qdV3`tFssnk4rzN8*3#D$7$A@`pE5_LXO~z8RhL7G2&HYN&qk*F~~XzbJ{`<LLpjc&&wuKD`Z3S+7^(2YD+X27&&KT4E$#h*3hoyd_vVr19V*2KnMo$1l!Sc+ppbl-21rWf(#I8+G5=IB3{X>MEQjsUMvDcHdSSY8yo{z#o0-Bak|sZ9)e!-`8z-zs`7Rq@n>k!qgI(E?ZpE2@Fjlc923atM{HoUmL|vgTXBY4w=3l0Ll_TY*VU7efUR3kMk{W`$GDUm@Ryb(R<!E$VU8SeyOXGhN2LMEz)&h%%6*V7gEm6~yg@CXoVM!XLAq-#^~H+yakIrfar%4c#kFn0`#|45(G-J8<g7LK0lFtlKE@^iS0Q=~Cp~XN+qAZ}EszY^oV&S|>cPIB3c{xOkjV=Bjd%$<b8vd)tO3I=3gAdvuZI`u<TBERtm!G0+s1)cQ;QaXLr^BH2Rvn3JiD)a&y41;J%HyS={+@lZv~7pbcXXd;1cMCp5VoHIWWI5>0o0a7f#r`UmwCGD;Nk&;X$yo#@#86It>0!ZJIv;Y3q;5-TGINivh%*akSn*m8K(<6w-j!c$NnZxV~p2Vyz)vQ|Ppq`vL8!tgLmOod%$Wps-IA`m>Y73>NKS1z}%Q_ySjiezv5`_Nt7j^g)}{`xGi$mlY8Z6xDGjtsEv>7}Z1Tu494Hno1{+<>BF!NY9~hB5>l=BFD_iLME2%?qj$}GjI}X2PgQpkr7NIky{uk2Df8<dHR0rQ>;V1ki#rE>Xr~x3Y}kATx6V5DGN+m-cZQih6uOeXk>E@i@z?@VLF7i_bIy(PH<2groH^2!?3AuDo1>Bn7S)a&l<*LlfN}6tdL!)fDDAm@ay4^J1lV$-sqVH3q2e<9q@)VVx3I;;kD&}@|v>7bP7wQG0vCMPM3%38A6d04K-|)SU85U>(_YM>RTP{k3NBgpwvqypiR$5<?=(SEP-0r)27>UPMnKfj_Pifie&(t)ZaXF;l@O2s~@l%rTxnE%Cq=|ly0DQ%~c1%A3yAALj>9WxK5FPbg!TY@a$N>3Ky>Nw1rE4`;wAluJjdZyDdt*ZQRu%hwUseiaQ*lcNFA151)R}?DI0q(1rXFx>e5&Cg|O>h3%Ck6N(9&tn)x(0@ZENk27o}1H)*WY%4$xyWq+|6bTf?AJ8wXcKm!*fnWvNHSp$B;N$NUOv{FCTpu2xfw>TCtrjA{B#tC4r5-!{RirJ?=b4Sd|4A+YD~_GSpuQXAn%=S$4+8UM_;7WfUj4$MHPi^+CvC0|_6ZLt*<1ae;&yMP9WK->9cLlr_{JmMEVz9LkUNm3=buu$1NC&F-@KID%^8V6mhfTGFqV><;kID3bliyh-`U<6l24&f$ts+kWi|k2H|zYv<a)UpyApgAoUT}o#pI_48Nx~fpjI@4+1t9)&TbBAU}*UPO(YFmrvo@5&K)TC{og>)cPgl$)^esl%6WbdLd0{ewVtpIyg?YlkP}67v4A7>@*<yPSQUeocqgbZE5|G-iWptO%$v7HK|pdUb#!ngi(gy`y18s+84FSgMtts=>@m3MjO>1J-GFg1m3|S-F>6|TPgW0o9PSe)4*h5j{87rgfy5fnt^5Xg($DG^oJ)UMEzJWH2~&;oM-(rhJE_rT%QOH5iGsEf=pP5p99<rJ>i4F@VECkQMhkr~Gx4=1BhMX(6bC(-m*DbqtUZv@oCJpg<{Gm#NGhc{OMu<{?Hz0KtP2Ij+@Qe~=N{5Ba>0xhs?tdl!ksFXR_Qo%=FAcHqHck@Rp(YnJs!HLfH{i6&n;;B;lFarfJyMBCfYwxCZKicLj*1%_*pIjfP3prFs@Q>Qb$4T$p8Zj2deZOVAyHItkQjj;$`?moY&u0{eXW&uj~`Q;>z?$0iuI@>9C{kG5U@1qGK!AqxXSqCOoB)rS=-VZ&NrUU?3*}+QMdw$wS}V>IN6ooDu@(Mo~12SOX^35F*eXhu#287L1@GmcAf@Qd&lZ?#Kg2wjh-i(pL)57Ay8qD?3U{pKMGlhjnb{6PDpfkmgXl5osQRPA!SvE1^WqpRk+1MxO_tOEWmdw>N|Ro5&8Z+sJ8bqr)&!YJcVM<zi#=n+>;#R)XXeqCC~=N<==gR54FtO1^|0{njYwK9HdqDwJgicF)W0`?)B=cNLkP(Fqs305663x9lk_c9xO9={fWqZYC-h^SK%~zJAhlJp-Uf<AdUU8y};PDfWQ8qOCZX)Woe47*2ntuRR2>*<2tV6SMXc2oiZEE?(Q(_O^Y{j{CKMgQ>v6x6r3cY?9lGQSYP#J=D-1u$ye}?Xk>QU0WKyraO1UXUf3c4(2+l7h71dD8*Bu<Y!INfGU9+*&61zUMuaV0q(1x#PzqdT#O%ejoKeIKUZq_fRQCtxw00aIPGf^S&6uIctM<djD8p21_AenZifWD$D8xq+=GnS43hO47XfqRfTPA_B_(=+LeMTd-FZQQn8;xBA%+_E%R>yTN6%XXX~0Jy1I4~^b{CZPp15NZ{&4fbi6kZsvto92IGG`GIM=JhR;R&OSpz)=+b+9vH;G+&d>64EaRty=91|#R!@)<>N-Hz>eKd$)z+_@MK2#O+E{$$bLYtb{*PKXj&l*s2UrKnO5K%hjlZRxQ%i$P;5YKvnHPs6xl+9q-j+ZpVP|SDugSYc~;8o4)s0Wgbb@=P#ZZK65!y_AvvQ|08JWZwwL@aYN`|#DulV4nCW&xDgU`v_|$@Ub4sR7%>22|K=#RV$yZHfoJih2SAVcyY+QRMMcxK+@`6AD$<RV(H3Rx?w$kJ+g(W&EVMQNWe&u8^qc869Yxe{pIcEd0bxNw;DRehG%m!A^jmc>6bIKo9Q4x1Mf@DFCjD!8ESEnq^wTC+@YJ7;Wyr4PU+~K*)slF|knzh+rGHp1@oq9VD(c0?D|Mi-U!m=nxE++Qr%F8^3-_wtuV+PdfrO2N>`XyLOv53uK=u2$m+V=O!!-I%BKF-Q6m|B#DmSrNk7KBfbDYNL%V!^0hAn1*ETJuc#7}$fae_XUS(LWpax2ZC^7Kr70+dULg02BA8yoZ5LUAzxd3&W|Xu@(cA!g=XnQn<SZJAtQ6m^{LO;Qpp)bC^dTtBOl#Y#e+dVi2+P$*e#;$3lpIxD$qBqZ+qub2KijGdxvJG>XhOm}0fdG(>Eg6Ij(PY7sn8Utzmmx<)-8^Nw@HJGmC=I9#RR62JchGxF{y}CWud#-2Xt6hvdqEM^sgsy6RaR{1_pr%xs;<O&zn>et?P`?E^RupE@7n+#<0vCB4ui=8ocAeK&jKe?5EZr)lT_aaIFa)|JI}gCtvNeAV)?)ir0w?)J$bl@3kbm>L%%kGL^CKi!KbmxgkzyBOxOqev6^KEdv&I*NvJm0;^-@mR?HE4mZ5>PosWc8CEQc6R1y=b-(;%M8ZGd@khpzBt3qyB0U(PMPtGg10PuU`?;nqA`MxS*leyf10=<86i`Cx-Iv)SN6Drrg8A#cU0tg)jB<TeFoIcQ*2-qlI&w3<ohIovOv-~X4ceYiB&x+S@r`0!cPH9;#W&5Bh%*zdM;4HIlrW*wG1`UFS_e>>MK|48>=JfDYox7fLy8{Ur-HRgjDtcq?mLsf#-podMV{u0^gpq6Pf%Mat%y5<Q+{G-{h*S;fY5H=6xnYK%{nYYlNM4ts59NblcD&!%V<B#G16ch;7se#?^-VC@3Du2IQL@Pb7W}p>l#N0nvg*|Laf8JW9-7LEG2HZqSU96_~D^q9}(kC@fJBl*GN@)Ua#&=dA`*$!ay86|2bjL59IQ2bC_+Mqp--n2Y`$RAz42LGwP)0pot|97hTSc5fMwT#gR-E1@FB$D!qvWkys=pZ%ncwm-4FX`HXA|0YP?#hr`f=vV%83X*8MS#{4;+;E0_pb)|(y<Y%#OBpo5NEl-07)A~OE@O=W&%^yD}e=lkT?~pQ<OM!b546kZ!0)CH~Dho$!ls>xuo~`n^qLPg}NkK$G!8j!fI)AbPu7%~xMK$xB;$`3S6C!K@%~S097%`zSv<@i{xBUfj0w5pEz<@WmngaeuNhgIrM{wP9R1kPBZf(iePyQ0v3W#KojJ>NQxoG-nWnnY2uq7<K2y+3}G~1zDpZ2GUCykfD$AEb)NO=#;rgCh|U7`)1petuDL$xSdWc&vA*&R&n6jNw7tKx9FT8=E(va)g*vbii&XBV{Qnqi@ALcs0IiITtDgR~%vfn1T=z!;U2F}~|8!w;XcJ$RM)2QJQ;^@$#@F=ZlF@(?uo;n5Of?NsJUlE&h!{$KDYX*yrIO@F|pSDsMcus9#wX`TS40D~)P1HLq0HyT<2sL*!%U$yt_5TaihM*x({Rv`_PR?R9Cqla1_CQ>hgWP(jsCM*0PC0^qfw;LP0rd#M%&hSId@VEuI7-!DXwQg18q6p50^OYuq0ln#B!=a&D78Lr_M%0o5CF$W_(r|5N8fGI1TeoZK<lN%OV+}Ja-`n6cFWE?{l`!?njyFMb`<d^|-rA(_9lEh)eSHGLNw8-(w;TLuT?_|o*H!u4s{8?PF!VI4YKBN)n}GTxC72vyLj$v6cXWvM`-QA8TSJB4*1~IOa)lLvuE_1V&3+Oxw$YMmPOr{Ij~J>{$J|Qm76XO%RJTq7^1$Sd1Z&;g;9;ujQ}0JW*BLA#I_j^_^!jch-R%YN(kYxtNDs*f^t)-ot<=EOPq@uM&~=t%59V(rwk@pB3Jc!>o<eA(GZ<cS?VsBFxbPS~g0-}mWm(~f#&_>}svNIqGfd;omjb=5sq`9sLc5LzswfgWb<Z%67DEaL2~%C>?8m4<m(nLriOaTALNKJ}+NvsiC4RD{z(Xj)-IafJ#S+eGOHX~H((HUff_?l?*b~-vmArj@fcwAFA>VGpQqnKIJi@?c6P%BIaX!;|N-=C(Z%lVbjG@1c5U%~2f$`;x$@2|CsoVTCTm&Q5vDv%NYxbq@c1BMr{fc(OnbA`J;Yod9PWGqWNCHefpgE%Qe9uQ0CGhK)mB&^e$CQd_bjp2TmhrD5?}iX4Xt58Q!nUA%Esw{J7KPPt=lVXc%M<B(tEqznrv&5i>p-dkuQ(ax+F+yjsO+Lm8>Aq~3T0g|_w6jLhV)hzv0Vl;J*rPSIWRJ+Qv@K(B&3e2N*-2~nA!Q$y<iWfB8cG96!`B4{9}P>k!;|XTkn0O7ic)wS)5Re#gk@ODXKS^)t(E&gF&l)c&#)V&IsC_(RxFwc-?p+^NWN|MWm9tvP8Lt5a*F3nceIlPwR^v$vpLuP!X>AAtVft>67|kQSssCk?WqUIy1JY%UXz%4E=((rt(gjwnpURh|U0+X{1!v1c6!broBiV6g%ZT!kn2IbRpXBkG5_6Z(DDVCrJF3`%+xJNfRGx(A8d`z_!Xxm3y|7z~n4shs1o8rkZ8C_mS5(>Y410pd9xz4+?I32jA($%@G&4{zgbe%>8ma`bNTjAOx7sCxb2Q&li1jM#VY@*@PEQ*<H7}n-E#I1F%4F=CP^~h{a)~sOC&C^q8i2ZAZ7xg^?khAg5FkbLx|b{}kY?K9HOMi5DMmnH-0J`h;|aKZ)PC3D9l^L<ofZ%&EQvHPTUJ!G(`)cRchsZXmS0`3XMmtLCxi__KjNV8WbLJFn0-mMNI?Y3oxfA=;1vp$iGYDky!=0REHGY0l@AkUM@sMjBAj3nO6=vP12vxd^dI!4l3+X3#68mD(#2T`WUl#(*o7m&y+0k{VQH(Fd~gcub4w4^Uj-6HBY(6X6=I09YTV=sKCD<q?+NaV`>MDS&91YxGlZDZhq(%M?J!v+8NHkr^4hwH07MI))KzrB81DH8&iypt5evj46J&ZAmPpfyigdxu)!iVLute2@^<?yTn!|;W4N!cC^RA5~*3Cgz=7N!=U_H8exN)H8EmHvP2-&&<Bgz&Eau2npO_dQGy|z9T^B`#(1VT@;M)XUZ0<dcc3jc*)h|kc<Jvyl8LRbo#6kf+1vj*RC}2PDqD0^=Gsa6bK@pA3Hf0+B_;CALpTCsu?*of-V6@OXYAB8*Xe~nf@dZmg-n5>R<EDcDTN5PWioy(p{U5-<JnGIe(t;nRiEF`Kf8_MaiBJ<%^s7>zPrMxAlQFy3A{H)DX7GL7AF+Zd^<uj>!@<L*Z4WzY|zy*pKYNqN6g6~2_IPPTCo@AZfP8e-Q{F!|K66tp&gF=3zF}=^zFWBn0XMH6_tejN2S6#2)WG|0=8Kt+k(jy_{N8n1k^c1>CdED2Ya(JMUBTpd(q@4!C)l!k}N!v;S}0?{^+`Uk!5C8V}oH`h^SdJf6A0TF0g`@e|a}0EKfK_eu%wY17RkVL{sm*n6x$WU(6~(Zq?^YEE0-E!n4*h>;RLD-H!(zQTFTLAwyIisWQ+*)|Z_`wBBUM3k=2$)>wbSh94nD;SUm3nsK05wmb|GQ(0h?Xlw&tZ9&PF+zVB53_%%G;6_4RsPTn|5Pz@I!z2s{Rqe<Qx?eOT(PPp&Slf|j8J}<o4dx`aXsr_8r0^CWI_s5%4!Pz_qrE|Bbqm|Zj6~qMu?b<A+X+6w2U*ig%t*CkD$4V2aBV(_*1^{P36(>7GU7v^tzAtoTiAa*fdAg9l<dQ=z<%&6cVP{D5%0YEs6ywXg}G1R89p?*R()wTis6!Wi|;&I;{-bo8E&Qgbgvn`BwQzhj0wdRKtOl<b6J+KetYR5Y_1XM8cAQ^#S?;4Wt3Qgfv3sG-zggY>e967QR-X_lxM)CTXq6QPHI_|^L01TtcnxLI5+4ZH=$uC$x!RP#gjv@Ij~?CC{udlahq<$X+3@lFmMoXrKI*EAz}t#6`igX1b43($>B&F8L#ik%kmKY8pAj$AJEe$SVEdBoBBM@==n{z!vFy{aG;jD{DzW14=@6n%8bh5(Sx2Me1oin>ekSO8<>S-0smefRSsQ2Qga_1mYYsk3P2D@!lBS%Ct!n#fyyAO^p9a*G?x=;J&3iUi83Yor9iV<IZ1RLnd~t0<<oflAvW(vFC7;9Xm-~wIkNRts@y<tw}vdx{6K|TEP{1X9$4-fFMcEgEm~8UvU>&o-R9ur9vHm-a6fJPX<1O^6oa?%LkU(A)h9wK_MgY1&lQ#4+Fbk+%SCzDH)(sb@agdvgsGsg$LGP1lHy=3aHonoFAhs2X}CJ-Q?2+2`a`*u2WCUcDe-Mws}}xAL7Ka28!fN<tz>kvgnBFcEC$Fk`{v|P2*dieH2k{+;G4@$(42QBU-4p>pi+H;O#r&V>U$5X>aRT(YU`a2Mt!NF<BX^_%8H<sy$P|}%&1|m=0v$|M?BHcE)+ye;f5|_bGkKqjO=`7Ea<h8&>;gcmgnP$2b>R}=$~Hvc&c~sm0dC^$~dbcHwuhro^>SO&(xGC!@6(rfouvT5f&WJLU3YC-rfRFVqgAXkNLsUD!-nQJZ7LdyDQ)w6UYVfQICvIV;FaiLvzr9FcEbON6Z=gnDgzrkVtVPfXiRu_iq-+4z-yLy^us4rJj|QfJqub3%>nyExf}-YPhzh-qW~g@C%7BcGE2Eh4wTiBht~^mkbrtZquI2QP{iLX40Tr%t|odGMe!Lf&h*j$oH6HGVcWxQ-~C`4MnFGAgiK2`~ZA!yF?r@$S_*X<^S)zO2wgW!x`_6GOy<6DLTJx8a*?f&Z1;fAL~h+#%hEg89gBIsa#f`u!~f~0BEdqrR~KF$-f^7{P5=OLG3fZb<by(oI=V!JtX#|epFQ6mQ7&-pP0?+M8sOagMV#RPLie5#09IzIOBEiZXo~>%VonF__r7bvg)2uIsWi6fCCyG=D&*nCT~p)a*ju*bZzDcY+RRlw*4N+sqIe^fjV*%#jybl>nq@0Rs;@FZst7^-<<iyP*q0Qd2t^i{t7v*>7yqPLF4|H0~1?!U?~HX9Rk|v+$bx+DoY#lZ#M%}L+Sr}YN*_@%WG50>E31-(UOp)B;3gCnJlZTD2h&^=s<A-ssgG4d6~E{0;P>r5`fB;RmzcwS?P2n96AmWgwl7C9P1<iwJ{n|CoAx^V{fmJy}brKK_MUi-nsqt{eE`u!RKH%_4RI!-NAQ-+t59Cr~41CJNVr`yV+a1X4ZD0FK_$%YybV#5C_|j^?G}I>hJsgaQ9cAe>>fC?HY9N?VOn|duxt8$m`$Wy62v~X0BU%Zu_w_Z3mN`I<r3QR^9jZ8{{oBm#c4`=5{mHBy{eqX_EQbyOehpQT8$2R)Xj}Ktw!j2BYwCAuf0<s+^$~UOrD}c2pEu`&M~#r7|fulNlW(9g>iV0tT{-D~rs&n1{*mxX|<|u)^w!$-#%hYAj<jqX1KErZlBdh-ze7LL!l<2L#Lwm7U);|L(VYfMNqdf(8T+8~pG2e!us2hK~8$!EFBa6tcT)?-{oJf9^3*P|1hMCsi=bv3!tWO^Eu0<pQjRfv{OK;>`MyR9zsCOtW=t<#Jx7<Poa!1rL}PL{{Xpxiw8&T|K5Xj$UIpqNjV6{x~qpGIQnsTA9nKlS-mS1_#Cg2S&p+ni(VV9MRVbZ2#Wc_4|8tVBk_EjMD%R0MwD$jF=md1o`$5J_m+Pp|gAqKDTj)_FM_HJAU}uw$*nKy1(D%?;AsR?=dt#hh2m2oinudx;cd14XwFjPQbl~-3|6@j??h{*+)sq5<fIHu8@z+2}R^FqNs|h=uAeKYr#p%1<HvAZzi53YeEM)Kn+VpgRx7+B?Gi2ONax}G_}6RNEscFG-Vje9^~NQK$IR3sM2UEUMp9gbd2oE2@^%xSV5_3eMYg0qY?-a!b0^~RjVz9Nl3p;R8?zqEa{5Mv=l2Z>rzp|!C9q@uoEXlOPn;47s<$|WF<M_VoF}jN|Q{4prTLXRaJ>DsWMHCZ6qaTd3b1gc*KRV8ckFvl}ecip##*E1Qat<9xgP@BPR<h<sy|(ER4pe3kMGKU>+;39PcFvtVC20D4-G@7&a<$U=|_4Bw-naa6qOK5f4R2goPDit-PpC-jJ<>5)a$35fb+LVWc9WLP0t@2U?GCaH_=%pNxY{<Bv}|NQejv7OS-^ij?5Fg65l@cot4W+S;y5v<HFoLoL+0zuDj8)t-RN+gzP<-U#>R&+B+O&V7GC9=L5ouW3K;R>A6<H@j}&H1DoAZX64XcL|MHecWxc0aX>O)<s+G=bQR#+gx{_)2t*FPrPmH3LY*5z1G(bUBWr!Y}~CAeRDYM?i=rZ!>3!X<86!0<y9nN*jStQMl|=zzis2dUJj?Rl5Fq`!S%2cxi>fH&Up_thVER#@i%OqayXp4fLhhO`&wUHSXeYzG^jGS1cjw_`}3$L1Ye(Z;<e+=X6kf05uFOpsz2z7T)Vezf8FkaT3J^&4n#;eFtB`EP*}DVv<^=!)K>@!i?;^lP((yj5Gc@@n2?CzOhiC%ItnHtI1&jg3Q@7Zz=O)fL`Oip@~4EuEd$X{NvFa)vlbpaIpQ!K;7}LRB@%!jDYIw^g)-u3g)}Nij}WP`!XhKm4@8biM9|PsfWo4oVj&1@P*7|n9zY8|Du@$^1S)l8k`i2?q<G@O$wkH#kEp8Hx6kprJJ`Aar-DNNbzRd}_}E>RwJH0z=A6IHMu&4*$O_wQu;I5dB#>Ze77%X_toBCtF?1Xp+7zL!5;^M)Z^2|~>|kJeyxD%J*kpS2C8Gj>i^V7u3>K@vELiptT1UaKPnxjL<+A`}SU@BkIu4z@NOT<X(vfgbp;$%dA|k>vFatIkgjiNs1xQAaic(w{p*q;Vy0(0f`D0JNd7Y`dn3Njh$ULUxvldZQqI+yPn_IS<-po3AA%iM0FTc?Z|9cG#)30vBb4~*TWKjN5$wS*-eg=>dhLz>1$plGQD^r7Uff3`yVLv=EMHt7#A;Ls5qDU!nl-5$sBqYToA|irW8VWNpP-tObTwJ6_azdO&0y;R>0RbW_tBz1Cg_s@0&&Xjk8b#8`gPEADsAMVOKW?Q7Az4#v)|f^``4}g&#yCdH&t_RwnZ-J}e7kg7(D<Q|@z_>XRXt0unxhspGMX!@7c>>~@M!K)wm=^Yvk{F7Kmf71N-0mXR!W&27Q%!kIygo?r06MK3UrW^O1dGiQpdV{lvqkDAR!fykb>yY%Qjk8PAmC|DxbBQ6qFMXYXAc&DVc(Tk|-zago4DQxvsV&9T{iQqKnm)WtOXZ+9ibIw-%?q<uVoiiclC0H(L-b3PLKdc(ZBc)0yegFfpuHsYcDr&>~SVfI>(>F1g9+Bp*UOe7vZDAW18hr(x*SDqNBoMzfxZB#ubZIAfFfDNu2tK^7ONDY964jM>7_M!V%C3vp$&5@Msth8d^Fv20$CL+)Sbmbo4FgZoC-NC^W*vz!^}Ma2whBuTjzLpdl8<`E+^(a3lhK_PjZpXuMa=#=4H$yLcJB!+}o-imbJnihjn$H@jITf>(M<pE_yNdKinw#>HIS#GMzXLtV8ruH~hr|B}0^ygY{SK~I5S@{_fkBAvhk9W1?)ny%Vb!I_xp+I>syO7x^OvWh`ssviitEy5BCulg;7Y3Xx7^O5F6mPXwV>CE(1so@#Tw!hRU32fjbx`?jYf#&LziPkZ_ibOtkKyC@T(9>weP)=hoolZ-H^{Knaclaz_31i$ZHKM@`#q?yDJyK~zVEUAw|?9WxplX{|MqVA*_-?O!PfonTld-NzruDJ_^sEyD!1;k$L;)f-T5nf*WCYW<!(>kYlCjNsngf03!C$N-cCfiuDYHm1t+BL___VLhT7l$ntppLbl$$u-}QMRx4*X!zg@R|=-Rh`uDg9--#t`s?^`$L+IwC19QH1+LI@$;e-JudhyAb5DOBg2-R?TJZ&}}4Ww`o~<;&N9$I!c<#{)egQ4_Jq-}8Y_9fjj%(I@nw=K4UP?#<u(wbrbyJ@}k?{S(6ff84ye{kb)F_Fms@=NvwFYkuF%-P_#Qz1#agZBGAjGvv2Vo1MG!e*flPyVqTIb%i3&>b_6s!#AX%x3MGH8Yehrl6J{SQY!IqoP?TFxUVC1+A6V9Y3`qUNaDJ^$IS4(|8}kpUk9>|i;}zhm_|iOR*jpIkbhHhos&>mS#jvh<+fJ#$?x34W!i6@+wX_U+W%wc+JldsZF37@qZgF&0OmqLF?K0sTuFVR|K!-OgREC-DL118X|gsQiIta&1!j>Z@8vcd2sIilDt<uB(oiuoC757FE?8uf1QXUw7LyTG(hiLlDr$_Tj}H&YSEeay0Qe}0R!7G8;fW(8j|s(cpot))B27R@8jMJcq6tJ)Dw(iYLLj-;gN_kWwkLGJvCUvGjF>K{gjLI|4iNwZ00IExVHhAB5r{-Gi8v3lJncS2V~Y{U&x4}~EfkRfCB#9PK?nf@2+RP%U;+dLrd<RKw-k_iZ%_0QIC06^q$B_tFM+BRfalEM83Bvimdy(ZJaG{`;%oq|x;H2Y0QR*1f#U?s7IAWVYEDWG^89lgp7S8lIm$H6|5uez_)KvhETS}c=NT}%?xdYjz6I<Rj%m{GZ8p$y#?Syxki{yboBx!_fT4C27St-f{Ja-CZNWQgO*C|;GGK!LQ~Pvh!_-FLi^M7#1jIm30&spiT+Y9A$We#%dZQYYXwCnsNdE@%g2Rp;INce7hW%d%{X^{!j0HS`ttdkPATkS%Jp)MWMo&<I-^Zod?DMK}t`B2pX%0vXMXGuj|9^N|YVS0RoN(GG{oVUwsh>gqp$!)rORunOQ=WEz?_ABKK5(WDcW1O*^(v+3#)&_|NzGmi4Q(Wsczx4p#*^^ma@xe9Xcch`C8E*Yk?{T=nfZ*@@AhQs5h$=YW<@hnqj?#=-3&h@OY2y^$Rrf!h@sTJUK6C7@fl{=6OVM6v=z;bzD*?Ne}YE~W7Dz2ty;0Q)s6;1(=#TNYg+3SUzE_h<?#{>;BmH(MAB^AMei8Gx@tB2;|->?Or}Y*{0<EUe+c}Xil!%dizj!PY8w73wJ7nzB{q+OZ1LKJrQT|r>XZOV046Yu^e-rKn*c(2rnjRcVWkMN5pAL4nl@Q8fa8)xWE_Or@O}1dko3r&k^pwx5H5t39q#jIL?WbcC3@eL<r_b@|F7}j0u1ZJTHd4Yvx7sZlurkHJsiyR2CGvw>?DAr;Gy?M85KF;^KYd$hr6ql$cyO?L|U5I(BfZ+XOG@vnXfeoeYNlzY9Jk{K1g({&L}cd#%Y1Zk-{;1dVX*%6n@E!N0-Tq;wb_bKQsJ1h5JfwVs&Pof!+gyHOJyc;TyW@h=TE!lDI@EA3!mxacv)ZcYq_>T}Os8<AH_D6m)mb13a|E2^L%;%_K?DKk#W5_Yuj)LrV1HmZHq%aqK{N^q2eIP=uilCRLHGb{;5ES&coyK!=T1z5taNzsR~Z3pa2Oy1Yl3DTy36k^|_ZiOvtTFU83H%#xYZ?FAzu?;V)Q40o$xr+kvP>B>=nVa1;OI6>k<o-}^dso`GiuNUMm>;wL-<q)fnw|UP**;s$mmboAoH>Nnk(O$dOlhRXCh{yPUO`#A*iqVGiM-bt|$YNjytz_k3qT~oyat-ALqot5Q*PN4J(h6b%;zJG5gadH5J|!6j1hDcp-<YVG08B88QinlEFB{^&fKHG*Wbr!$)du$-t5NFaMZij_R&yAL@XBGukdE0=BT1!G6`5`Bs!xhezW=DT&ih==b6R+4DWkGVdTTdWdmDa*l_*@9ESjJAjE!+b@j5qbW?WY9<ZRibqw-h}@z8V^ns?HTcMaPG*gyi7gHy^0W<lC7{S_qNlbcn7RBT-y(+AIUh$LPO+ec3RmHW~SQ;USqkcbXwN)-l1c7>!+OR4qw+mqCU2qmZbol+{Wj7MS~Y|WvJn6g03>D<K-n?WNToa+?)kC*z7opbvq#{VukV=&PBr)vyp4(-@gR8#&m8#-w8I7=4Ar!J;ad$@$Df<~IkL7k*Z8grmKCX+M`SHAoUK5({@5*4KrY@A#^t?qC{a6)LUW+)Q_jlMA}vk{T}8dE&n=xQsU$pw56Tvuwl>>#=xzAVZ#nZXVJSRF(&UT}QoG|`tdXVkmk+%>?m3EuDveX%6&gX+-KcAbNxP5P&!49mw!N9B(`sia=54~q{^^mbgE?7=Aek?g841>Fi{MxT3Lqy6FthHT?S2@6%C9<JERHIcF|TFyba0wy7(S#UA#9=wZ{vV1Skrp{>t9ayyHGp4G!B<Et&0AF)Y(LsFV@1!I^5tztHuZ1+ZlvV2ONyoDz!Z5WW4+WB1t{NQ#D0eKYAs;yaG{bUl1N4+0VP#(qAoYezU66%kb$SwBH9!~*UBD0@&_QZ0Z4k5u_Xa){!JwKp)_i4Q0+OS}{cxHxmKbDZuwYE&i@aqNunVAX1SZQW50QQK%gZ*BXXJ<H4V)h2Mbq<A*(9+HR9LZ1da~MRn@d0p<3BuTCE660?-8tLqj7q!a0H0*VZq)S9l|(|xaRTxC;01XQwynD;tdNo#uA#wzl!Nc=`1eLm@FLehpBml+%66O?eXw5=tqvt?MD-z&fVtgXh7W&e?oP|BUQ?=ftZ~)MV5i;uwCSQD%MfmYz>Jq>bQHgjT1dhBEYh+wmXP@W4#wPDN6&2A21{GwXsQRz669i0kA+V)JV?}e?^ob8=#7@H$cNp1q@%)T&FJq74kek$~bfqux3rZ#aBzab{BQps5kh(2r9s~EY!Fl$t`)K`xKi;k{FHQ;ps*oxGLbp5uh%l+-#}I{8oz!KOhx2;e;8Ld+D|$MA}!0XkkiV`53rC+Y<YHUui)b^|qzbLnb$iRi@@41xKK7BI@C}s!Cg*gfOzR2hsP$vTNiHp=XCW$-aIoLj!;E)A#6WzuKIS;mf65wl?bU5(>KEw4jD;)T+w)*o!d(i0+UoGQ@<j4*UvL#!$++h`j-;RjR_j5acxfY(nct^2}|4pf4aGj6X3b@TeHaf(d@=c9w9TX2KN4?(x0M-ldwmeo2mh3jlEh?Nk;0i$QjQJivW^r5;6(a<iROrd-7k8iT0fqC8UGv!z^AXP=RUaZz!v7e_<f+Cn<X`Qi|4*Kh`hrKCMWWc`bSZ{L=+GV&dta+QIrO_|(ZNIn_Cqsj=LV}xzmxuP$-c$2E#HLJ?0ErT`{nVM$;XKYc%b0MxI!9Z?81Pv(5Pn=>Pn_D!#j#ech=K@iAfu5h<8i_EX3W+E{NIu^q7_swZa9-i9Ww^_h`Dw2rpZTEz%swcREGccW&m;Zxfj(Xd?2^{_UXrA!gi&~>KlSFwJ_6zXP{1Xq({>endCKrBYm@-)h&>Qsa#%ltfva{bFK}=+*`<Q7xe=On4sq=qgW`nV&GkrIzEfulV_RZvsrBg<$<T<fSADQ%qDKvNP5C+*fFK*Dxlb$|oKDESRri#+Xx1Y-dBG<fSxa%_BUVL3bv95&%@0*kaG_vGCJqre9nFm0FNgDcia|O(c(!3itpP%oK`T|^B7`orJ|Z}TN(JjMah_XV9hehYqeB!{PaZPx1#*!|Te)*tkFHJ<^ZvM`AjS-`JsJReafe6YY^`2VCiBdt0U<~>vDil&CZ02+8p^NNXSXUQ0#{7R2$-f{`4<nZD@a_Y6q@4FU_OD(rPAQW8R2*++qw6Ab~^Nw=rO?~|AB*X!jZiYT#-gKy_8O5X=E@dceiItzqez_U+78(r9~Dv1szJ^9{BGO$h(sL{|zfL6|K7u1G8hr`vY3ho<aZd)|n|I#_IQY9rgjD)qfB*0As}m_FA<@>D7_bbVNF6R%OAdR^D8&mGcFE`WK|C3wnw?cEG8!-m08#cY*jTY(V$)A4v@&RaFZ8Eue8B8FZzXC*GFwETY=7pBT#=_e5+Yvy%KmFOy^FHWbY+Z7|i1@8)&)jGqWarCn+SyJAtX38Mbn5kjhX2Qn?O6R#5i%AoD=lC<Q(lH<CmE=tM>Ru_iVJ-8dFpo1z<XC_L+j!}s)BYkM5sx>)fcbT{$A;1B?q89B1q>JZ;U}<@1HnmJVqp}sh8$2in>K%@D7^DjnL9OBX*zB^pakkFr>4ZoWez#zv4maxin8)mXA-7B>!@{8Tr<B$z)Aw9i%li~@Ww3Z-n1OLw_N9z$%T0_rA{M15eD%rC@&E^zLv1QOkpOM7V#B4OqVzf$E@-E_j-ZqS9#(>wxoA9WDD2D|%cb!&8jcJl+q5^oP81z-sQY@VX_?O5yY#v%JbK0Z0KsV0N?d_3JwctD*t#uYbp(dj0NscBdbPt7D?PT0T%L2U22F&HN+oLR5>l435=C`deAjU_LwHsVVs<o+g2}0(Dmyd_)q?FofiY-pm&KJS#JV%ahKi-xj=)-LM|#Z<j(n^>S3}*6nkSM=B_ZPBfj!}mDlla9lY6Su?_9c5D7CcjIbJdO%tKATvk9dnDkorwN-MvE0{oOhD>oy8iz`0cj<}o=sPhb&R6(hE-%@~Tt@fvVY~#nN3j{^<y%l8zVn9+^JrvjsTUYg5ZCq#$X&2M_ubj4E(DY*Qis(QyXka&-@;9bKIZXSH8|U?W$g&6;w}Ixnr!M0l&>^ES4T?z?5HV!1>G{srt<Xj&WQeSvNn?h{YH~WRC-23j+5yQO%65IAdKZ!X69eJ@L*7zn0=B^?g@48J;0Lgd<qK-X2-7^5)k%Vi4S`sfS=Iw}Ki+?OK-C7<12e~b>T0IC6Kz2OPq?2LNrQ^cP!QL(TFhIxWm@1x@}jgwBNQEy_HzJOP#0y(356Q;#W&q?n{U1Rba<G)j>s2z5hKS4n@}fJrCZWnC2G5p6-y)z%-jQVi$wR+8gd5)(5HxmP<>2di|q29;XjB+G7nl>i*oPBR~uTp_mnTUz^$)N`oIgWXy)X>?#5}Q9iS{^Cf=j62i!w~W^<ybKoO<b{)))x_fYx`_Dq^lRAGF*2*FXsmCyTe;s?mBrBZ%<rDuvT<*HnuYhfM4{liL4LF{g?cotIS4<8HM(cne#vhe9<2M=@48x&Jk((kVDiXVRAjKS(Nz1S5{b13!el)-QOYL%Q+r}yB0<S@8zdj8n>o;V%o%Sg|t{`a^#(LM!FEiy8L6wbRYO}YxB$9<eF!e~I}6Tl_l^NSbO_;&Hlj2Yp^I)7fOv|g27N+6?RnIc($jV35;a-Zoz7v6fSEZ4fwr+Eq~dP|bC!6sas%6ZaNEVGg*7TTHHRQ`4_9Z?ijn6JOjij09U=nphmqMPK%U>^v9k@>X0c)oeCKUcXR$xAp|$1UisE=?(1&ip*^@;&i_uiGrUHSGC;xHg2vO(vUmep;nxWC7PHAocnz7O`pB2E0cMPsz?f^x~xzJIL;ZMp^yK89L|(H;h?LfB>kXQWBDuHw{~sxQ%ESkhvHa*`Ff%$x#0)Q%qB4$+XA<>4t;5BR<F>&B-eEW0JKlZaC~sj#AIC68}-*eEoJlNnwm4GRq=zUNWy^zPNw1-#BJHR#`FQZGocrqM~6I9g71`K#uyFH8UND&JY^PXKlXY_X}dNnW`mX_?+&pAK^&Zh?Xsov5}WbNmS9d!uE1BC@P;oq^5C2o@(W=7bZ_3q)W&1A_))ku?SxCQ)fMF6ZwmP@C=PFVxLhWI;<R%Ik~vwe2Pg4CSHrE6w*_R1ce=-sACcBQ9Hd%IgMV-fwy98=NDrw7!oNsdO0<YtaMRVAE3pTxL6P-Twj;|eetG6#!a1vF5nt4`*3`X%M^iPgB`^Vv4OT#vjpJ0#o|(<&fLC&F(Da!;j#MQ5_x8B;Q_;)o(k<}2Q9-OQH}z%p4QY{!Np^MILUEHg`VfhCh3KF`8L2Yd)Io94c3FaKe}f>rte9^F(_?LctR$oL32c_>stc73H61Okm(3ryeUp#$J~I5FT15VGFR(M9OVdTR+<eSgf1C17%GpyLO5UUUPU4KOMQ)Ls;3W?+f1_h?GBeUVfo<FfdDyD_zw0e)C7#G9-}^wVOM1vTyYSv8_|vM(O^X-VF<e*DYd0e&9sYg$ReLJm&013yj8o)Bl;%jO$7b7)1#14y|z^41467M5{YjzeqgVHCbQKwztN$ik89uXpensRO4g!L5q=gB7{$BF_!F&ul3+KIEU(~ty(oQYybPv71y|H^mT>jT_wf5QG2Ak}4+%{E)Mf3)?2tvJCx>|2Ey{o$));dtN;O;cyB@WD48NDueI`9KVo{HzvQ<$GCygN2Zt|w5U4m*^zFgBNVUUoQbry07bomU6l~YD{?(2e7Swj`+E%aQR%}qIJg#|?+Vmh)fJ(7$)LSI@%cTmUyA4CB#hG^bbmmo}42=HT6gf@TkCjsw?xM>n4-cUXlQ}cl5XZUhufa1pvM8mAa>7e30Y3at;4pkbl6-faAlQCxSmfR`*{@h@ScsMmR<9poe!6YW33&a>CKI_qv?DiN+qC11^pJl-xPKDe+R8fm3@)zl+8K=#AWbxFTAkbm3DWOHO4N-!*F)Ss-HOLYvz(A?=_^GH$`u$?==Bbj<MwcjumaK9<nsbXJn$;};zL6n`T*P+pqMptUe0M>XROLt`)PEwe1=r)=5KJh?X>cVO%HR<~RzT!}Yji?zkzJbpA$vOj<g<u(e#BMYEt}Dw4a1^&yOL1}GmEAqWi;55TUh(gY=_Do9iU{#IpCpB6TH&nW}(+4c8F_k`By3yOmyJ>TWVc+>7)$gf5ikqG#+IzCiMA#d)F*)LxSQL*ve8#H_7w3;hER_pNoeZV^ZoWrz<X6XXA~Q7R9w3bdyyhK#8$WeX#6{%Z|`mVt{w@buTUWvUu?BN__90Yf*x?aRtBNAcFU;c`cW7GhkM>B>-T>uzF4`IbZR563bD|pSXsfEZwgmM>I};DADQUMP>aNssOpad1XD2YQ#XU764Z30P2V^2|WjNA@QN^CQxrX+)^e=s9HdCW9+E{eIj#4K*ndYd4=QMSRoCP<M8)Pe2sd*yulGl=;+cEUVu3j9Cq~<0MN4opyXYFaNiCrz^t|zapfBMt^nJKN-Ig@*7rMwdZawz0ElylYpZL~?@U+OWl(g)rf_iJ4K65?+`SeAq{BAfU<Mi(dAy4z3Ob^hbFMXghHQV7`A7+9jwjOss6_mw83A0RUAKi1fYY|sGUUnOJf<~QCQ<I;%{H68V{;f#0O`R}l~bLDOUwHSH~Gip7Uko2y2P&lo<9U<Orrh*aV^rBi@SIk8+xX=?d|Skl<^<k;8h*&LNIqyhR>aap_7MvH4}`FNw*=L_$LZ3U`sp3O$^x8NcV57Q1MXMZw2Pq8I%<IJX=J?57C;W?eR6bp)N@J9X`G>BM+a{l_8AQJ*cTUUX$ZMS4H$Oh8L;>%h2S6$AX}bn?83RxJ~6~@i_T~kFG{ji@YiAF>t>2fI1Q`dX?pz52`LE#G$>$6$TpkVe>*=j7yVVh=Hvd`^B*c+*;QT_`f^EVC@uaMTL?^ToY;g3$LX~;~=xm;!3!it0jb<T{t-j^Ve|a7Zb9@5hxh_X~A$BW@V0E6Mw;i_D_`3%vKl;onF_LjgXtG4}hXjUGlR@W%T4UG!bwDN&56Ima-j~WkG=DD$1=+rm*@|+YGqK4^Sk2sYj(iT8pr3vlG4S-Kw9s0@!oJsnFyq({li-7B>&<VA*VN9&la*H*Sc4?ImdF{7u=*9`>A}QzeDCY4>F)KLkBZR<oX=WJ`EgZ%_s+Mg{R<c$1#6eEtr1E(n|sxG&4t7v56m<W1M^(i$;HYJdqvL7Sp=3)<)u*Ncv=QsT2dNe3%hlYDUxjOXjUi#Q6I;)2n#HWTelBZur)VC=L7n$M?QcwiZKXZ`xc{N{|c#$TbtjBJa)9#Z4fygUH~Y(6YdLfzaqWxNsrk7Js8Rg*oTC`{RHDaKFiNyn6w2K57-cfeoB*(ss3n{XY1EO?{z;<&~|42K6l)wO`ToaLl<q8|9AlEoS4hrp%94~LhA2qJE}fOBaz3HZ9Te~V|$DEVI0U7scJ{+BqK%1%bic=ntPjujn)&To8ZqQ3|u)kze7hWrz@skPqpc<%eWY}rs-`gP^9AZYitE;q6gxerT}5N_DoR1d-Uyx4Tpw;D6f-5*VXn+KqG!xMl+FO+#iX+g=thXdbmFfQu@50VdYu(R>CC471Gq(TY)BK{?dGMRI|c?0Q|XhSJtdmwv>2$Z;+g3moDKGNnx^mrUDD&Wr3JVw+5(@5+9R@8=q0l@@3V;8_%j(k@X!tGb?S1V>i#KZa8B6`fGLBRQOIu*>rMe8Ek$D_GrLHfoS4`kT-e;G2aE`AxiGjh*)i4*|8bcmN_98rBg>>3s-A^lN-*B2J3G9U#IZU3@}X}|$1b_Ptt!=X=2EDhRd&4D<H=OUROI#{inh2kgon$dJe?*RbO-;1rTX6{)25DB{lSvhyDn6ZhQs5EP(c(`<zpKYv&XElE&%8M=%4!;}f30C<Oaz!?SZv(+}O6?Ys$?k4=kHYW@H<pxFzLto{rO&U4PodD?=7&%CN{X4Lk1eOAlan80E#VvFbPga8D=k3Z>qBlgKzAzmPV5DdgyYZaIRuvuNM=P$MIf23jE_-O`Dl34c2es62AaYNL?+M6*kz8PN7BqOML5&9&LH1HIt@*427@jN8z*6xd{O92H+yj{*zE*_nS{VyB@q|^Dsqt=v%%Z)wF>c9c&iI3<;Qairh^Rg1;t9#gDZ-aDmaomQyDSh8j?a(rO4ihrPHt`b}1BpF)VRlG$6l&#8b-a$CFy!6HHALy}{kK2(g%7uZ8pkX?Ed2-Ck0f1F!3t|8nn>{C#<C%C><8NXv8cJb8}Ao+A4Wyllk?9)<THdLN=h4CB+3Rg)McA!%)vyv<vqof(j%`$iw1XFg%(!#wRBam)7$GYO?FQ>(-)605e6h<m0%Kq?p8=ZODLUndR7#JkMwNLXZP61E76AT2Q^l_6b@6lt1~WU8cxmB}M0Ld?akX5+Uz=pSd=HcFPU4?QnXTKH9F4dnGB>tB9((^Sm~$O3b<)zCaVaJ<PhCKI<v43We+<Vno^x+-<5T05*Frk;ta#4ow*^3SmeyiKK~sxfUqj6aCv+7xLdJ+m?7vwamzo(m4N|GAN93kROV;-CwNqm4GiEPsJ!yl)%I<gUFOQLaqv4}dUyprK2$@bYsQ1FU0Vh7cz;C_m7=EJ(P3vWp4VLt5voy}A;r-Zmxiu76+6eGj{}y}))-(AXu_-mauA)*klKMAt#d)-b<c1Qg3>d}OQO?(NU4d}L}Oc<~K%ItCK+KK7#6gI99)q2+R#>3F&6A|9_Y4m(Hl84@aAD^~&F7)b4)i{76mK%yal`=4+S`_T*>(@16ongH=P8flyCdwhc&e|IJC=Dow}JT>?-#cleCYI2AcVZ!vC<Pd7=5r~#JQZU+<131@KS1`b#r`Xw~Hbi|3#%vO|KFvs~#IXxUbRZ)%q{k?U<5yM(jRn$6QMzXSYEb^;X_&USgUlh;Ho}Y9NhNojR$oBks)F*=ubVQ_PvoungX8p&dv{flcbXs!ya4-uXfNDm*mG=h3zd$Figbnt3_cz_zR+?bqS)_GLxEy^#Y6O(?1tiU2}bnz$M9$crs7J4)=Rj5;w1xStXN8uIcDx>Jvn!iPgMh6l_xA-h^O@^v#WZ`qbo<R=qo%JTRm;mjaOri0z%&Sxz)bx-j$W^r(~sWp{)XnYkB)nI`*cV-_Mtejg;1342A*3HyP3FUv8({rUBYsAc1(F!P7Mb@gKxDoMccF^nn3fylyn!sRexX5;(8Vi7R?!jsq%-HUB+#Sz|7MAGA}AN}DAgq(ne-9lJskD3gj%#nVW@!BLM=a-<$UM5zZ%B=*-yJyLT^;yfht$9YJ)z05{xO(%9>wQ$_Nkr1AT+*sdv6k1GTMur;G<2l}XE0JNkdB6gah0_%|^dB?i%%oLf1i1>I5Ps#XS{dDti{myH+9(PuU>Sf0y}Y5{TUa#<U54#wl{t@gKRt00^C2?#e`~lM;qrdJhkeb9Ar5*7y_6Uq-K!Ccq&RS#Ws8Tch5VGXarZ@@ok{!}f1kVc-N;{~qR~0eMh5M{i4s+t25l8)5epStk_~&J&P8hn&nm_S8&xOk9QJlj0CMg$@to>y?7a~HQ$bQeutn1n&DH+61muAtU}6p29L8en^DIJhKs{E`b3oa+MhkllTSoP$beSYrk%z&OXLjFzAUB5h$f!m2*g*1)&C-%vXsLY?mA4HzAaHrTGq@<EJ=!(j@6+Ogl2-hsU*-fCpj4^=RH?H^g0AIXjHJajWAFON8Bg0SBvU6?gC0b{#`%krkHs^y%8z?6O{%8>4TX&vtv0tJ9q_25Z6FV?`>l%{|JJ^!sT%z^*QX>&a;5q0e^Dh*F2-#`KO<{CyzDeA(_uBog3@%OcZrnqxw>h!fCIhm%h6+Au%P32;$fJPrE2n^iRT3Jj>;&S(FeB7$8wb#whr!7#A3BXL%`?+v-dD_y$X_bslOk<k+a>ozUGFU5WntPv<_d#Mm>j`^+*OI0Y+mmDV4(EHW%e;^f~$hM2qx^@;ausBSJpq>kyLNcU*L?rubQ!=Cypg&nM{6N<Che9%<`2?%Aq-=FR#wF(tg!B^aR%)9*gul;{x}0~PTzYTrjsRr629=Z9!2t6!GP*$CWYR)#~_FM7%dI&wlRDUZ;JY`+7*?LuS(Y-_h2{Os&yvlqA3xOzuLXUub`if5ozrBx8zOCMzfiGR(oBrESSNe@E8IF?=sq1ii0ouTFx1oqGh<~=jvWD59CL6T;Lp(z4P9d!42VI$c|lsREMkL1k3);*AYLo$nO?(h0ZheP{3hXP7v^oY-`IND?z74}8SijhRlEKqBfSwZ<LGfyrybVk?qt~9tgEkSsWN7w5OS&mqR&w7hTtk5J0FlT-vQFWckKrtO&Q&&;f4&f2xo`hhX=f8l#bmShJHTyHRB~%A=^E2{0&P-5&^CQd&BxQn7-X-kRKhOiCEBj?l54@N#cxmpB7cGs@1_OkeRBDLmcnUVc*TQOVMNg8Rbr$yGutVeH-AJ~Xg%6~&0T^YqLjvM@*QsB)s2j!h##`_xR($|yq_1Wi&gg@=pRhcAVH<F!?-G@rW${A6I5>irsKk=>Ca%K+HpVeQS@@_*g9jM7P;VO(J?v|CtRXj!p;THa6b|sf3JL{nNhs)kV_CNY7p={rZ%8k8kadeDX~tBp1{=%u*vq}7ri$xI4RC|zM66wp@MztY8KGIp(w8ak<)J;Z46;<Jv#RQxPIo&2*-SDg$T)~6SRCWpIr<$(ptA_uh25kH0jm4gfjs;HOvP-O5sovtbduE^s_jaa_D4wV+NolQ1-uTrfAg#nZ8$a5j|_$)DGa+%q%V`yx-3W5CBhCaodvFM-kG$(JOOlGPR%!6JHcuN93yF9Di4-&I<;Bca9GXt3vdh8R3>$83!>rK%$B)M6o;k#uzaBK`Tekhk`qMuy77pL=#&6(-QFk7Pe-L}8i(MwSQw(@u;c>?$F0lnw-Sf|mapYvX;^DA0{mR}CsQmnim02|T!F|bPM7d}ue47s$P~TdYLoj~3slRKqdTt~EA1y1j^(<b!y!AS&3S8V-)WS>t~Dd`$A|2bkjb|+2(G92P6oJr6WSQF!P=mSula<)<ES(!H;zK;z?wY&E*-Ke$>AlRk_$$}!ES6eqWRR@ZRY#Jvx9liq$5RqSQF?`ZA44vM3FgzAiUC>uC(2dypWN&NSe%ob1KQEzDi6Y!%-lU6vV8iK(&IsHkCYqmp#>M0j;uInI6N>NY?gloH!Dx?#SBRflq=!p}DFU9h)}6RaujRAq)CZ+@db^gs&+~ck3aHAcPpGAs<a)nfgX+Q0Kq?0gEvTACmM&9nt#62kW>FON~Ge%0k7t3Exz9{GlsQp|pQT{7yCw(UhnoQBu)^nj1kxl~?GHM?0zcpmO2j!`)?uor$&Fk!&~3*$Jd29!pIdA)_<Ntdnk1bsV8{DLR`S27fVPx5~Dj?`)4emBCQgF<nX`ZazlkA%z_TQV;9UZAeygOw<Y+8YZ>7?n`J?F(^DA@|~MukTzeC+B<Yr{opH{{B+h)1Mswo<Rv0G8_J6Hg-se}RYV|BHoiimPV!>n7w5$+fY!fv&au{Be`&;VMuQnG=?TUT<cHX4;nKvFXPCBFKjA?o(duW2mW9;Pw}#rh#Mz77%x8Vco|!m8)(N~7trE7(U*b9$_JTB=u1=2=a7Gx*wt#EG=@(o7h?WRRg&M&fiNkJ!`piSCz}!m(69jm;mTG2HUU?$1v<O2qA1SzX?~icfBU_xna+Ww#X@xc2Y88`9_DjChW2h8f6*8w92PuBjNPpBF+O+jy(b73a@pjd$|MKFFY8>3@*?hyo^f28COS^+j3xvTc2}n1Or#a?WLL<_X98?Q;u`(;&C~yYy7mDhR;&COp2oNzrkKCPON@SE}ZG@~;q2gW7;h?DAUs9@C7pIq`OI_c4?(ayV>@-h8Svhfxg$%@?+WFHV`$Zy1{WqjBeVVf7b%xvAu7V5Mra?h*mD6ihyrMzGS0Qpy5Zk`$GSm&U!A2@`*qh5VV+>4MmCl}^XM*T#n3tUi8#*r$g1=Qa20}x?x`sFIxx(R{uHO|6miDP9a1-eIQqQ2=PBiHD%t4w;7ofSLy61Qso2XzQP@)Ea11>_7z;qsBjBBfRy&9u@<E{)9{dEVrBjW8{N9mjKzJBWi$G7#J88hPo+)M;Xee27*cZN#^xiv3TZ_f`Pc)UDpu8tkZuask@d1ne1oLH-i)YV~|S7|TuAh`_=;wihvB6(#{GVxVK`=sRW)Rh!2J;e7S7LDYP62<Xw6alv#86FHAv_R&d-0Qd*I7@_^cneb>qay8K7;FY-OW1>s!natq!OWau3XU}B%Icg^1iaVzNQBjk(%+XgLQOt%Zy!z%|A!bzEvcQ6c7^SBJ|ey!D5$)_^}Rr;p-Cr5%BHjd4~nzz(qOG5P|%Tg>9Lg&;00giL;o6rfOy)R%FG!f5;REQ#rnu5WG<dFsPtw*N=t*$n`7c%eN$zhbEtozRwXQ@G|6lFE)t#M%$pjN16=G$dHA#eW<hMGIm`ulHcW_9NO<O}@a7V%6gB>#6{IDgD>Tpo>@q7s%9R6bsLpccKxy}Ax<2#l{N6Us90;35f#yrZdVJb4(xYfMa4Y{2E4y3FM&Dm*G8|%~%1tq!%ROy+b-hyhsSW&1O2XR)jS(R{3LJjJRV#xcuxs-3+9Eh;+`Id>)Oz#nx@2IbOj_gnHaYVSB!CvpX7?Lv5cxK*$y3HujUPa9#l++|t(+aWTnOuB%!n>~Sn>gIhFD}OfGXfhuGWZ97ox0Y<tm;tXf$rOjU{-__JP@Ys<smY#fE~}0!?ST*!_?oGe_QcRZBFT%Craiml%SxHc+bD0$-wM6*Fjf&U8+qV|tr=CnOmRm{ahF5n3lcBMG@{Jad~$#H8XIqX4`Kr5}%-i7zr3iGG|hBk)`r<TLt(U@J{-P3nF6A_7?6RE?|9%?ELZ<g&u__g4Q#ILO2i@W|08picDZ8O#h_!aw0^fFqh>3+M9soDx1)T%f(j8z`L;Ck<HEwqZ>h`duG6HUVNoB@W_Ul-7$NBNok3mJr3-mMFz7X4npWm1dN}5FexI9_b43WUnEyDZbZ`DyiSfo~EoSBsoXFvt?*|2fmuGV&xRQyu>z#ufaU&QaVNo&C|Ki6&E|1QVL(Sg6Z&oe*-CZ$Es<?9#8H-x{__MZ?hUG(~l`bNZQ&rS=yJ-GWXOe3p-HK$%eX70AG^9tP62OP`yVHl?0UEbN9#nT>HXmO^^#+Af*gpK!K_CT;nT2@RWoRLLrJ)B|K&Q5ABP7Vh;NQW3YvjYU|As(hnNDAn?dzGK>%}B7IDdoN>v?*+8fj9?7Nx3ATLC`GHYCDx>t2DN9|D-~&@Yr0X3mr$2bvk|yG6gMqh-`(Y=AtnvhT^yfkN{^BFZPCBJXaB^)-@|SPxCNpU08|pI)ra80q>7H{%=DHL2H*b%vOaVdltUB_vJw)22^woSt>9UZ|xby#vF(2;z(MTI6rH8Nv?ip>F5wU?;4mVXdexE#+kji9*=Ch{fe1+4SoOm?o@GOPO{7buZlGmPCXZ>gJC6vVJ7-<mh(oE?k#d<_&&6W@5$s{Hua90zA7+?VEVPLNV4?JT)88E&F^F|nwVR|F|Bd*e{NJP~Ly#jm`v{fGr!&kOI*@!IZPjzW)>zt3}&bhEdpO92Sft@Ne9pZ@!*AMfiaWnlVd7;vNpYxGQVA}LkP1EBUqqQ}U<77G1Scj|leeEWxojmnOJT^iT9;l$l>MgyKuGAr?MJc>biDD;syMCA`z0Dl4;#!=>ySjaHI$Vd_lmKvjIVB=Km&vZB06h2iu#*h|7D7LReTEWu5LdPn?nn==2k+)M{2$cHc%#chJ6s_cxjk6<Hn{wX$!{?>XnHX(;LZufaAa#%0WudK=)f8U0(suoE7an^vRy@{UbIW$0)DyGTMJlz^`3Ore(<O1#7P|?Ak@4VmmpQeO;Yr#WqIw9gQI_^ikj^5$z?(yGOvqdN2XC|65JyHuFRn)h-0#l+?X(HC9yQTBH<7A<BO5b_|hT2n@gB?%DW*V^dy0%s^3FzDOTj(vT(01lXTZywTOu*q96n~Y#6tqtpn_GZSRpMpb;omLbTFn-ne-b&{TQciNIZ0i9}$VASAgEju2dSm5Msk$TSffuJ`*%OIr?$MA(<m%!g{?$gP(E7>Q9$sD^3ygB!vPLZXS9B%r6`C=!ii7^Va{H&L!r0Q$Iru5m5CMf6JX&1<dFYWp)ae(gTIzX}pYxQkhkG~=>eJ$ne+RuV~7AX%rMTrG7++{Q%7q}=~t-G?q9zq`m*IAry5<b;ipNQxz=ptcp#58d#HbQKMQ@Ri+Hh87K*F>JWi2NX6tp4%yrvc~~apX{gpBir>h4hRO>N0xyBmFs@m8920YLU}a?Yi>HrAm>6Ul&yyKH{vC#gEYq-p4S4GW{4nP>#?PQ{b-ZUAsW(V1msu-m^|lPty@PYQB!zL6L+6Z0*DI<6#@bxfPS4L5=)20p~;)z+}`3&wnonr9rUBO5eyZcwLMNA(hf~1Q?j4j_8z!I0o|O4O!RQ9?xl_y<Rm3Y(pYN%40Tr&*`=22UTX#syzpy7$={d%rYIk(k5N_>(PW4HqIcpsYH2kjYBw6wwXRnj2~bevzksD{HQHP3OCuy2Y2#kY<Mgy-X?tl}WNADq#_-*rx2W&!RX=P4N%uT4y-AE%`N~_}#n!__tyr4-Q^V&^TfTNU!!cv$Q!)T_>-g~!%(>6I%8L*m(*u#A=jj$Qme?8Gb<Q)8<}(|W9;rPz6u_c#t}X=@#ab6AtfvJ2657FGW%dCQ#$8M+XRZR}jdDk_Ye5*?2<Q$fr*dAgosg|Yp3f~D;{(OOc13&}>PY2rSjTI{E`Ea;0fHh5s}**=URkcYG?FwmmvsH-RRVH0O<;r2RH-S$0&pNmkn>ST2L#Pbrw#C2jmI$;iImkUJ$XtzLQYNPXj^5L(rQO*`{jq_8SvhM<3XSMkH*-N3F4Qv!4yKGlW%FI4tS#h79p&dKW@c|7mH1xIYR0;2Gr5HH9mm5G+urDufl0iQ2q?{2vmKpIGn=>y-12`^FP96f)h+o<>>Yj7_~!x?Yvizr<c@5_g_e)f}HF>$LBt^u*_q#Z3RzkR_GZM9QO(JPDaq8S;%#oUoyCCA_sNlHn|YYb<lz+vCSUfi5`la&c-R%?%cdDZ1n%f{FL3((qU}Hd-Eut<tnV%cvd{%8=UIh@%rGDo`rIzpJHq|HRU3)AB#{Gkk<QcIKf8=NI%9gpML4ys2>&fesM1>LONQZ;OZN(K^zoh_YFRU4{Q3#AqwM5H}j+PM?>|7Cga2iW6fVafr5%CHMt-)Dc|555x}IHl|UsP+1`~RlWXFD@uuuPSw+5ws72a$fNyaI-kr{$0OwIE>pu<PPY`|xXc63wh$IO-?EaAT?UebKp<yR8gK8{4ZpGz8U^uku4dTx_2L5B#F+AqF1t#nQARdo9o41ebVOsgP*d%&czDNa{UD+<n?J^5MYalk*O!R^6zMBE0q`(b~1tBnqjR~GU_T2bHXgSP(MxA=x>AR(k>fVS&lHzIuPPGJ))f-~voiRp%ot}*jzS-HGFmmLS$3cE2%MmjEjO!lUR6e&qNwo^Y)nRN>k3AAF2En{C*~1_QeAW{Hf7V!NZ7EuWI`WTXGWJE(4aDuPrrpQ@kNo|UQ;0!yQ-Y1IP^H)0rZDo96ZHs$#rdJ{c~y7cNxnY#o)}ISZCDPK_%L~fj#W3P2cQozM#u5MdH|Y}jMCulE~X%TYlA+qAxNZw$soAt6kNyiKy)aQTy7F8hhEAD_#RcCqGx=ZF%Zx|A2xY#AMBMPsK!fWx_s`EwGTI{6Na5$ECVPbF#*AiQq16WLo9#Zi5MqcA)gNC@ms%$eLhPUTJfoy1oLr$bqY{{%!ZPlhmnz#i)I_S#-Wr1_ySw+J(8jbVN#)>1xxcnDhy=$o|6y&VmdfLV-EbFT`a_ogSJEgCt~FU<&Gm#g+8kws7d>3M6tlf+5co%Ui`pv_l6v3?1V)eKK)%bg~|E4ams!eQr<FiE2j0W#ob%>oQjrBM2YlQU>A{_(XZ6}I_t;R+IA`oQxGLt2*Z@#r4AVo=0=BBnFH&%#VmxJfr`mtn$<0sb4Eoq`*%&Z=^e+f^%^(~4t}U@4tZwb`X;=fe<$L}4?zW&8*x+;d;)vjqeyw<^Uq3SmbBpmu4#bED@4p2VLdRcS>_un&3u_@PFa0EEY%ZAAZUC6!pc<ybvKuOLOJGXD+H<$uFNG-+iaA+`we_mwXoC(+csnI$@;3x$obJv0C6e*oc7ew81+-QVJeG06;)Zw%0+xeD^u@lQDnoA0f|AU{)ZZKf&|S#zCcM9s4O1H`=Ie~f8D-W`^<FvwbfZ}CxwO)thU+D!8wBt#`R2!=0Z5;0aA?xBeZ1|Fkwd~DTf69xPNCrh26gn6bjUbV)*!;gmF~l=zQhlTz&C&?9ryQqRuCN)l?j#?XvT~CNnylzWU+el&)+Eo4qynHQ2YNwM@Girm`+u7IgQyn`#=PGh6aSj)VZSs|(<PiXW>XhjH2J72=nElqn@(IHHa12e6}72-PzODJ|KZ20fcN{)qY$W$Y@{Nwy5*s*q1K*QXfU;*R+pVW#fP7cm)wZ>`lRW1@JCcg_eOKJ^y%uH8Ff$rTb0v#;*>1k-mGXY{bYD7haAvqof{*eu!uy^ti(A1t~9k{sboCpj<w*$Grod(`AJh?rPUSnEYB?Lcq9h>ZcBpbkEBNvpc7LF5~&ZW)CJ1d|27lyu!&S>WpWqS@pAn~^jBtS69r2$|SCaj>)J7vJJ^_igP<E~Dv@)Cw3M&7~D>GXlWx>4V1(BBCbl;N{oY!RzGPZej)Uc~mfhqT1hcY_ojZu}$ezJ#>27@TlnpisAz=b=dx2#077DwlDPZSN|@1gj(Fl{IsCae<H1KqmH7*f<(8Nx&oXdi5mrD7mZu>$Vj|suUuJ9<pZMLX8lV-m3PxFi*T(nVb-DQQ1k+>tb+<_k}+$z^~qB`p*DIfm!Mz$>hiPheggyC#IE~vny>M9J;`bs9#Cx8sZl{_0VaX9-NPrw5TG9ezeuJl2XnCvXYgDqgc<a|%0<(Cm-Az1<8a~-W8pKw<ANX*Ldg{pl!jmDQo;%q!O2gy|Lb;*bt2NP0*V8?RuS%agwozcJ~%ni@6b8!l3cSHtMjeza=3<I!DM!7z(pKtR)iz&xjwAtaisaXD+a8kL^8$qd*w^v3+a`Yp@ch&<o#105{Q1lok?Ag(q~FUun`(zu=we`rzoU16Ej~A7ImM`ymBfu#<{J#j$_IxKtj++(&A=li?fl-Ek!*EDJ?wV2ywyLG-R2YE1nbI2c?K2yW%T3l~)x^aL-bWH$33`Nl{D}1TR8lzpC}5D21=?qu{;qaClIto3{0Hv>K#(>w%G-N_45o0;5-H8FvV@>S{j)TZMM+8pAc_5M01$HUWuq<a&r95UAs3NXuesO$87IM?zQz1Q!I%4T&fZCP1W6(pig514GC!XHo6hR?zsbz97!zJeM8ZsRR*yb%mT*Njv*Bv25o7Cx3E~VvCNL>n1Qw74izJShFcp<Zj0x-I;rzRAyu>Q52Mn#Ek0~_}2+$o>2$wgS&4o>^QMN(F1m~bb6voKC^&A9gVY*8@uT$D$pzlZ;7L0<4;NMG94pstVoK~johK1j=*+??Zfj8&?4d&5U|e39sI$_H}HpMW4%rkk&LL&r5-Irazssb`YWUqD;Xu0)scZL)tiowJYNDT4V$tIr$KJ})M@RD(S)TAD^(fQfH+nm)@^jYn~fIG+*psa(;)MSVe0e}7!F)SG^al>MG*Pnv5_wNJDNr6RNnI9B`=eddpt?Io$*P(K$4EPZ}WKQ{QB?Z7%sP(fcR;cIX3M@XPfq}c)v%8x+FSgz9GoDThm-7w8`P!c7%0zH3YPt%Z!)p#hAH}Vv#bl8eteI?o$xHoN03%#NjmGYAgvO(7QJQxU8a9=FLe~`if`0c(bHmZZtzs@^pvvSH>dJ#^_m04#|I`9(*xx2!>fSCs{>xfSW!GXlUZ24=0{P7?l&p;6ky<;Q!#^rOYSL@mJPD)g)Tr-i+yf1j=vOR)J8w-BM*92|Pe14qxMT&fcyFRi``FB4WX&{E8`x>|SeujnG+QUE7|65N8j8e-WZnxe`MNoXjTLY`}DIN>=$K)uQA9T|1+A%c<N^u2rzadbHf*umm3WpKhxr{I>Hm+nxe&7_@mm^Ij1n__|1;Y8*#?ljbzk{Y7=?GjyWSXDIb<f~<0_1cov9`}%j^$wUwV_K*wb>%pZ{(TZyuUgmkS%a;m0SWs%FxYwv?xa1BP#LhuoRnIe2s}x0il~?Ex3evFEstQ_MyB4lObB%}Q5Q=WW`zg<}0}wms%z{y@dCG0d^s%#5FAJC%^;Jav)N$^&pPrmFZ^(S1;>#>ldF_k;XWux2d0Is?c$^*r$l~4kanO9ijMi0*DOkwLaJLN$DKI>CXldEfl$_2xz@&)euS9oSp*87waXb>A89xTXD3uPr#l2IRixGG&zfQnY3Y|3~7$N}k^R`5HEhqvt11ZMrIlCIZK4cM4M&WPPs$+#>{Y1!ZCF@}*7eCG7M@ZC`Yw)g`uouf=yO;(!89ZBJ8H#=wR3bJL#rLns2^Y1N4hu8vQ~~DRVU<sXrG47P$9p(K-XR_oOw8vgdm{=J=kc=@u?xM47?oC<(`R+@11R@}_Bw1u9NOq0G8<iHXph+gEU^Hpv_upafGbK4D26v100Rt*xU+XfL?ohOV5T%h0XhLW0i!r2ti|*XA<|0C&CI9V3O1{56A#YDewb&80*0fCNf@mS0-#lx^3^?lTj*jT7fSLlnxHG-;*)J%VxEyj*c~dSfvg5#11NxiYh*x3fM`^KB0x>T5J4<UXjFJTbVksp(5A1)cJyI3Aa4HzJN8b|@aA%hw@My785!--Xh?ht{aj>3p>G#ve8<HO{R{^J@CQ+l1QEiBmVB|tY+RvxPji1Nwwr6G*g<>|>CK}7fKh@9g`gfjwP1&J^&>2@Sj6`kZ*mEwU4*uw;2F*e3;v5ihL14Cq`gcd%n+l_!Oo*g3Bhe1<Jsj{kOR;V+>kpC*SkPRjk!OnYy%exp~?d>EW#YY8XH;xz=5K(h2dkpCiI-1lo>8Tv?7RnSu|Al=wcm*ekM9n%3Y9PGxz}mt(9&TBGz#-g1(DKQQgxhKiR=nL#R+h<aS3!B!qj7{Efg#Cxk3^IPId(oNwm1gTrhKP7`?ujdvuB4NX1L=KjLO#5bZcXXJV{yy0}S+pHgE+hBE>73$~^BrK~eXRCrVMvsNL1crJ<StAkU5RHv5f()}}gr=QBP#lJZabnjm{@TYzbB!bvCka7I2&GpLlmv=l{s)DHGZ%>+B*ASTcM!;#I*A$>rEQV*z5@(+-Vw?ic!kPrI03k<{cUNuL7Dn+LUS20EZ9Za5DC)<fY2gauYa1Ove3j#URF2?VJz<M;tdCea44`3F2W9_BFvS2<zmv}r3;;39yZQ9K+Xlq#lAW#Z0n&&8q{zG@tX*hF!E95=6Wa#)?zH7RNF;JIIp3EYeX^Vbi4L7kt_b-mk&LJUL`B*#$CeI9$_c}^f<wRH8F&p${{ZKj-br$bEPwi#D5?aa~~54mP$DjLR4sjL>v=jMq<*Wa%`d)+hfFp2&2VoUZhDvh=nyFBPWEFms1w%96iI!a4U>7E<*bysCH0e!EgAv=NdYwo1x`~GRP_XCdAFBS<Ep^c=1p@h|pw6dW9mmtV0peaIX(XSzSVDO_*{NlEs2De27zF3fnOl)L{9Gc<G8XZrZbHP#!e;+k}~g8{|e%q=`W0!tq^>A}DiS{2L3il}nh5j*BZV;vx|}DQ1X>hG`!4(%w{_f`aYf79;r*^qUI}PATeVKfJryR5_**6Kp+GRHkc-*6>W{8F?(s9HKP@#jFyo1cg&wC^-Fuav_~tLOuI6Yls9z%2tLB3C-uh0?9>tXfO#vB_oWq3GY7B5{@3FG?s}V;$lK**Q|yZ&ukQ?Va+=%1;a#WfukeBBJiGsyLfW}cn~J^8>Dg~HXdJbf#h?cd5R?bmhS|ja)t6d2fbX(1M={0!u*^@CpO!JX3|D6a=lqMJz>}deiw<xe8li2qEN#FA5=7uoPBs}uG|n6vm-MN4GF=Z$v1PySWSdzgPeW7|9m?Vi4bPuZXQNph_Du9pMUC4*hz<iDM4|{D7EG7w%HB~L0MeF=S+uKh<fI@i)iXUek=%WjfC|MQeh`JeE2BDgAKiJ$|me(M4vNL30Ex5oy6>KA8~Ll46+=#Z2w0yX8?pe7WVkzw-ApQhYV?Lg@_+S`mrreoCZ!3m7(&FrVl+bjKv%(!y!TOV0J3u*^>vM9;2+!<Z#%yQV4+&p@p*}`yV0<w-6jkJp`>!i6N-OtFG>D1OYRq2{1??h{ACqi)v&#R0B;?iHk+!h!hTuLIWj9Ndy2e1Rwx|p$ZHH1Oeub5{bjC0lU4iNzjFvcHiow=QQ7_Ywm=}1Yyl}p_h%oEtM_5EsBzLX?Cx2rWLPR0CQdAT37&!*?_C9AIGUzhnq{sr&wzcd4BjujOFNexz{Fne(|X1YyQbsYTN{b3$j5@21S3ECYn>V7vrT`gGiTE+bdh=9|5`8$;dNjK8LG^h7oh-s!hv}0TOQZvu7TIh7j|a=4ca1sXH{;x!F5W!9GBzgD3XNTNv2D#)TdbQD_1N(KB-1*;-BilAf^QmKt=J`2zi9((w<heXFuE0z~t=jpv?gb!`KFohpoqfqrAPC=kj8UeY9Bcbq!n2-oc+S010O7wr}M>p0f*SaI-dtnz5DDfnHaf_XsXa<-u?<yB%<hDdpccsC22yq#WFRm~$l)n(UY6hN`CmuD(k{ZXd;ewT&-NDNa5GN^6@qRf3Yj0M@kGK6u{O$l`A#Wue`vaX%f!&^C;=$pq_F65?w+U3@os>pWXLwITm9n~AW+YSq~|1DQws7q79<R^UYZn{UAUNb-hLPBuxX3IfH;h7p+EJ@ADFxb&*G^Ng(_+(y-olm3;$uW2V`gG*HhW!(&mE=t5&aAUG%jSqDe>h|f>trT6nYM{s{+^HPQHrQw5_WF+WHx_15>xN)+z0K_^Vr*zb<>5cJKAX(n{-$RV~GF1XEP+IgbY&fiXC`4VYvz`qnmyNpr&QDTg?Jn{5vN%^G;3<jwP*}F{l-#a3`!U@X|25rGX#|&?ubBuoQi#e$!L3?A#KwkT7sa4rW6lj0p5+aav<%c>-x`F3F}7TRwO>^cgE49$9l&C;l>Y*e~p!I=tI1oNEF2FX4Upu=9=V`qa_bcV`%HCSH>|cp3YcB#T{sKQo6d?KcAM=*5}2oHbZl*SX-f$`iHCmSxvu`I)~9(TXgBGuGeBe^q$RXwn^AfOTnY@8ft6kA-qCfIFksOPds}0pRi;dqnG6tpGs!gizjkET0Rf^Tqyz--#-Tk_m{JT>$N|=!`Ry6RO6rn)cd(rc7<Q=(vwgZtzk}l?LZPbUv8>=RI-X&*KqU610wqPCaWuPVU4e9_wHa>r*Nlj#VJn-kAn=0UFXl3gSD7yv|kbM#!0_mCjt593XJk%Cc9^$tCGBfSm?4p7cKlN%)xMJA82WgDP>`lM;j^p#ky$Q>c7aUQI_PU`lCr|Lj6s&-cphN&xJ$8}Nh2DDn83+Yguc3B03A>J4WX@d)roXpc?s;LO!^Z$_c?dv!g5q281Z@u7b2i|2|fxESN>?IcdFkLN1cX7j?ACS;S^0Pp!y_9?oLWK5UKuW|m|9&l(+sz;Db|1e-}n8f`QZO4Rt_ACB*l~Q4$w9T3N0IzQmg5sywT%u41hMHUsp2<O;Bc6T_UY|oO$3G&yJyjnZM56EZ<Z(Jgnz*Kjg8$wDMLPU*NI~A_04kYU68G4dDckNW%ewijd1oaRtB1QbX=#ynZ~+tV&S-Zb@=||?-2g~jEJX#|))Brivy6`+2QW3S1qGv-e&2fsx@jH1iDsvNd!_Mexwz%WVvuMV5lGi%sPplGO_i=C+Y0UrB{w~1g9&7aK5Fo;XoR#9e14ey-(aR8`y;gr_*<|S7yY?mP5!T9-N|}O*{_7K+!Fi{ad%uz=-=f3Z0p79o!_45P%BToDm??#kR+3ojsWw~sdH-0rSm)K%SJXw`L4dJ_4_v*Odw@bPSM@6_InVY8Vi$Ol6ii{@h{uDaoC$1RH#U;d*gA4ypGoCgl6-LUu&sij;ZgDDI6iO^^u2mp9x5;F4TjWq(sr4rFnW33+JxJ(n#7r(-oTC_FAhGuM%{>L?lM`I#@(teG)oZrmGqb6y@rVI`~(p!E@)V@dHQG;VX`rE))9<nB!w@1m^!<urg{|1^6J`(M!vxAMDtdW6to=#Y3of_70Ys3nTqstNUF0IX+8SWM#G|x4?gIBY65{Oy5`T6gSi;i;pH@R-#EWA??I{tc#{b{Wfdr#qfRAmCjQ%t%6z8zTb}|X0eEWNpYq>9-&?*QELE(k9SDEX&spCerF1(dlQ~5Fp>S+?G2(b{2-sFq|qXzWbh@J$n_cif8xTG6_`^%#^1`vuOk6dK~Hbo39Oei=j(c_uHQ9J`BVk}I+z4apgB9~YTp)x;6~i=NP<tKdA{UT^F#;m7bp_t-y_CX=Joq0!rv(Vbk>r114s9R$gu!GBY?HQwW##-Sv)IH#)tOGvf?^59eDknw5PT#7*4TrrfM(e%t>@`)^&h(HZ}pi0cO_6eGE}Md#TF)v3Rfza~}yX!vbja`qJ!!85UgP_vI27@c@w3sJ4N`{WT0~2ySSAW2XkZi1V;I=m3)8mKuSOcCBYI>KiDeCb&>Q>tFcmo)QZqM|B`aczUQ71bAn_`{z4aR4k<T$#0+bI7YGjLw{HS9`c8k2nZ1;vmoXvP+t?t%)<uG6Lx|D27n$Fh89R0HW|(}w~zrdsou<$pdBZLbJ`8tzVj}mYsW|kFvbdC!HEWvG-o^;FOoGLTm_cxNkxT_A-Y8he%b?JGP)2ZPs58&nhxPla28guPiyVH-j^lFtI=mQ0sePSbAT(}DjmOCb&}ByTJya<eFw9jUKU8mjJDs*C9rmv@cZdzb@@AlNLhdC)0ia1)&db=kUKe@_ud<Zqb7BbQ7!7&IZ~Yh!`2mQ6HS^G61&@A)B#F+E!4a`ujwm{QTGl_e8*(~JHQtz1l;4^sfAe{9?51~SOEX<mWNw0?uBz<dGYZ7nf?)hsx^emN>?=yGaFLfB5drMR<CAjXSVhi4Rcm)tz_)U7H(qQ`xpz51HA*lr6>L?&X}6I-B#%!f8(miET=o)6P@JE4yQod{~nieI+n?rXj#qwzdQ6{8Vc-*JOC_eg3&B(P=?lVy^hhsfAxUqO*oe{e`WcrlVwvS!j%p?jIva3{s+r8%LlGf{KMec0)E!XHQAGd$^XC06zVM~lsr<xJK;Lxi}8%wbR{8rl8OIGD+UaQWDWa-;cfj)$VQxQ3KXX|R_?|+{Pz*N*K0RSRiO$pyYX-WM95Fg6@CweiAjxa*pQ@VU)ULQG1&-@^I_r#m^lPm!OIXJF{U)dV-~`h++W*53IPaY;2@VzTV2B9O5@W9kwSI$^TvB?qZM``alSk8tQdo2dUH4`F=0R=Oy_;i(gd!$nME%!N#^~SE*+n~UUbl8cTzLA6z`z8S$;VMZ4{z5_O#501fAqORFSxd%l{WHPVbk!i@YD0m&*@`5dGV@Mjo?TAF@Oer>YhMiMO90ZX<7<Pq*?m${<^O1;VjIzcod%@S~2#q|aTd8Pu6$!u3Fh2hy<^vqfPKy5LSheI(Z5pYm%I1Ty^^u>b(Bc;;K%NEE@lrvLQ<{ouF6YE0++|MYllaIET?9f3-N<xJb*Y3}tw%+KhjCYF(-r+1KfFwIVLf3WQWyvKL%gqeJ8py$mH^4%R&f;&zFhB_33CWHHU5QbRnshJ@NQaajtW|m1t$<F5aLpr-tR=)+W8hQe-upPiEiWf9^Ffs3&Ri<i;k8(;N`cIfJA?i<9(aR5(3=NgaBkbJ&MwpvC1*n;5{Bq?8t3(xr_DkjS%XebV!XF=%K%i@6>9cK_<_qkHpz>|`LZWg#Dm2Hsv;t$cqC~sZ<s@*ggbC+*XoL&XB4@jzD8xm7b;lmRYHu^)xwMsCV6qK-nrttjxw&!lQKU9O@JudBS8;QAYvTNcrAYf133iP{-6Ze8xkW1|TsE^WR$bL3S8XGHt{+o{KnB!t;nEPR5_;(4ZJXCOKr*rQdE3D!*m%OnEt8tk_H<lw1{TN6aMQW8IO}70JT2Y9SC?m(=q9E#6Hdee2s(h(Fl;@`;_IeU>rv$H62MoTKgHu|DNzvE{2&qRJjr6ypSYKqOwlytr1OKUY@%E82S8Pj2`n#>q*z@5ipujey16W*W!=shYtab8YlYuT4cdnlAS~;@Sw#L=XA$W#s2LSLF_<0G5cPx@PM2%GbJ1xtG77YzFTjepEQb848>4@=H1pLbQ5H5NAmL9`Y1JS)6=K&y(@UA4;WoMOF1k`^=vx;Pf2!pzb7qoV+add%HJ7a%rt~jtfX_sFx%~KCwT!l3352T`jL7YyQiO%K%u-2vViU7la@B!`5WnHH&;D>Z_5=K7m*JT50I0N{A?MrM*)VE|h^771D^Zu{sa=31a&ZYYB_4OlXIyf(CnlDF9j7p-su75On2i{-n_853xShy-(tau}QJx4qy(bauiv~ioZXR`T@uL50r-exgGH?!E`h`*L#zYT2U&a7cghh3|NSp!U9%BGXubxx}cBmA!^mK&W5xK&|UZhyfLl4un*89c1Sj-OzX}#w?`<H&{jVWszLph|R^C^p?@`1bOPLvI}#HRjNo8A6S#rk(_Vy?5Z-~4<}w(=&;mH^n`#puo~h!a^cu)q3EBVoZz9_>n@GMid#&yz3q>r_obi3a?xF@*QBzRP!)sWasvtIW*MMQ~>NI2{xhy=jY_!DLmGdC-J!tR$UdvW^V5hGsM`$88m=sJ&XG_np~?3ScK75X=P7=CmWocnpxiYUgPQp$|g?%qYTkr;J=bvqVjxSq);~F;e_=O-lPT2y!!`Yi7{^i7zb%U{m?p6daUgfLJ1^FcDGUaX`JIR6u$lSW75D;qsFm^1>iATQXqQn~1JU>9?Vzo2|W559FX3!mZm`4wWxd?+{a9#Y(NgAf=VOTgeaL9I*FCztvZ}n@)xQs+y(0q5QS~@ty?v)Mfd)M<FoY3r^gp=C6fQ;q0soRl!?Nb2o2i72y2G=bd35k>RA0PTZbk<>KtEY5oD8lqjQZzn;miY$kM1`mT5YfQZH2YZjJoXl`QT`uOe-3|In#4m<Mf_44lTFDu?mN+ABmkU2OM9J50nvu5eustOOz2Ja7JBbLobo8rj{$548C`~F}1fCF~xW&BScx$jm|A~|9xyOdC_w4!q!Guk&k^VNw$9{x^KqU`&%WZrRIEdT1Yar8Q-m8)x^7^GtRI3%Fn;VS}8Yy$8j8o1TbKha=i5q1q;oPOk}6vfRMI{0yzHvR3dHT?Fj5go=DLS!S<RB6N~Bi=SoO7lzYkD&P3hoUgPevYN1=`MN%E3p{wT)NMWAGH|ISJdXLKFF&81ox;a&D;;-Uk(pZu5MDFW*O+0mxkWoXVM8LhVe&lWL^1_#Il*DqA3LO7eSE3aIjFU@KNHDKMsIC5g^kIaudOn4nI~aq@@Pp-mJKh{r_R(og#Eb){>|8cN0?qsbnp&ysK<3Szc9csf{eSkA8#0z*6dafNN<4z(%F#HION4j;Ptq#H|_Q5X+frCScfR^!s*!bi8B&<DUGKF<{8DzyvB0>bJOe9L&N$p#G)(FKlvm$YBV)tr}t+v6+R!M2`$4gRuODVHBaY05^bNJ?A)?`{od7_LNIbJoOd#QNLxNZl^N@1q$Y;KoeJfnioZCJu`g0@kRVbz%l{IRp1#xL@=Yv1r4fvO^D0Ke==xzxrGz9bnco{lT$;b1d{UB61g3~G=oiOx{0JufWssOZ%&xw($VD*YR{<_l=0e5!eAZX^mqeGK<zg+;AoE9@HE2=Ga^`l4t?_HzWRj~r@oQt>RwAQ<h1+kPi7AhxoM}AiSAA!+Q<lCj4^uT!vT>4Rs%l+YDEZqMAQ<bpuaJy;*Mc-c82<C$S##7CG(mL7^C0~#RLP23C(D+F*k}sSbME1&23`(Pz#!DbdqK4=G`c|8rUOfGLe};&`lY|l@}XpCwra7{e=qJyf9O4Q`L?uLgRpZFF+tjufQ+Vum~JdUG_xn>QB`K#-j}cN}xnj%7&SgeN+qRjcRW%GWXzPAO21<NDSAcK;}icjeJIU4hac)Zry9I>xvxnsN5HHU0h8VK(E1&kHl=rwAxRG_!c7QNH?=DW&yO+^8ww=kB{qW8J;MT7hN}mjpNWYOMaIQdv~(?uU|&EZ>0eV8kAy!Ip2oI%yHe@225XENuu!Y*o{4M<R+^-Tz!2UMc$zEuNxrpwg=C3EEgZfR_};0v#ta=AYh<qAq9lY$wXCip+UexS;&P&C1EtCS}41)fTCsZ1q-BkaZyc+dC{8JtV=ndI^Y0_(j2hhfK}$vSWron^K^J2p|c)}Mn+<CE+Zor5fMw0rmIyh6bGeZp*AQLOJY(Nbg@_-j&fLZMs#C}RJxVNLS{!aDxtF>(8xoCB`|TW1f&Ew91dqDFjavwF|RNyaWWdm(`gopgaiX7@c~b!lOf4i7^`?P6i-Jf9#5x3l8NT#;=*HL(b2i_=%%9^l1u`Hja({;#AQgVkH=%7n3d7%x}*UvE-WnO!leRX`Y5I@*99@<Q0=H?B{01XC|n0H6qDZSvY-Wu329b5c%T^>GQyu0%%nV2NDmqJoFb!ODJrT&6$cAY7ML^QP?Q5P1~Dl_WI_N?Ot49V0i;N!sTPzBMw^$@jrK_E2JPNT3EMH;%Cqmw7vW3x3Pn1%Pp<nH<Gc6&&OI6XJ)~4(bkI2$*>$s9O6B!BZ(N3uotM(EzyR%lKI%aMX#z#IW}u=41NCheE+|c8F(DBMkpdT0!i=z!QqV9RlO1vJJfsM%_+&65{0HK_VarBTD2QH0_#nrX&OrzP93W5-;b5X7KF61H5HV5lxkM|%wrsOo)Dn3!6BHCMwr;Z%;CW;Aa`2$ZFld;Na1imJ8VNMiwIu^u`2f}l<>4VUW@GVr(mn3W-TvK=FQb2K_y4@FWBkV)W7G(F<%7=8>yX*KLCMm0AO1TjW9-PxuzwxGh3*}{i`);&*eo@2jFG*W-7S=lm!0M7_P6ZH?L10;cPyd9w(s3<{C3d0U;cdKU;1|MvUKb3_4#rJs)PTm{J5nzzjcn=pY^kq5<a>AVng2tx%pi`_ucSSD?d6*lJ_F~9mb6k%I58b`@hP%5H6kLw%fE-8x!@BYWlLRJA+-Vw~Nw244E`9rb-qO1{iMtx6MA4mNZzHQwFi6HYAPnC!176xbOM5``OEOfM{rK(#*c!k=;MPhSHlKd#iD~$@sj#-O=NAl<w}|EsL<_^PUPY`D90s|ApQ3<3@fR6~fMot`h~$P1Je&>zxnVMrIvfj8UI-PMykz4Z4_}=bu<|WBeS)|L2^Y;d>1(Pa)Is>i2pb!q{{whf11emK?s*q7F8u7{5_6f?$|CM8lK3?$Y%;+xU82POhxOqa6h-_-OBl+_U4O>}A~U^tFYRBVm6U9$n`=T}Q*?J=a<F9w~|SdsP=bUyn-n6fzT&uj%eG``Bz^ZD#ScN`gKgQ$NZvLiunD9{tcc*@T5`q?RP9B~WIFZe{}0NOx(Q&}U8-(%7db)M07ofm$xD_;vf>JVLk8?WPUZj`Nr^QbXj-;=jmHLT>Bwm-nH;fi1K2=wN$qN68q<B!uy`j|n4cfM|$@hjws|4h<5|#g}j21AK4~81@u4Cf=TH6IWuDIde1k>@F9&j13_^zQ<R|A>9`??BC{oU>PIi(C5bwQVsmfOwx;CdGNXIxXVmBZk0MVv65USMr8MGGri$TL_k37Z?A+h`a^d=N38UPaMGd=I+u<{j7>l+1k+t(zilaQ%fb2oH3-NA(a_Kbia=6`Ih~Njpl<s&CBZQC4s7eHl_-xVF3AN|qK=MF!qkm=HCua1`rvW$wjm|TE-L~8hKB$uRWO(#90nB(B8&?|=9(uB(51RykLse32TM<zXp%mbc<AQ8K$+O&mTCwyVS|WmnUx`EHFE3d4YK#E^1+sJm#Vr=h6x2UB@Br~w*~zKBNB6NCxeK{6cL$3W{3iVkipqZcU8+s8>><X%to5i!l4PdsA)L@7_<z@RT32WH-*iZ8LFW!EG#~%L0vSe%Tx_r;7TTBi7pyf6s($P8V!m*CLakD)oD>6KtnLKL4`tDJfZ~dx~C=j=*KyTB0(omA}X}vViOJusBkQnW+qoDif|y32Dw<Tkjc!BKItS&iL|jcDy>9CUaj6%FofSW{21*4%AJ=d>UpBzZp*0ydl&ivKS06<SchWH*`PjKqAkODPU+#oP)HLBX>POvMR~jwrDY^!Oz5+j6bL9B5?Ii&AVMmd_tF}rHI+7(__SR$T@$xnP*pK%!wjD5+GuBz>(}+Tv0eQynXxDJ-6q9}lmj^&#{MtVDF>=p<8Yv*SbPTA7#KE6AC^nuOYx59ggWM_-kjjyv{0=Nm<@yo=k%D<W80ZZ9K77#<l7$jWWgTB*CvWhQIaN1#l&=?yfFr=JeP~hz$}TXEM^UcG?`{ZHJVT~IUq(wWgwMCguU%b0cv9II_BjNN>t<%Gg&THpjZafGNg=51C0ff#{$NBs-{RK3q!g$Z)CR=Q+AbB-mr-)X?m|EZ>}t*0ce<Jr-uPM7d#+LSRJ+d!1AD~CEA*GC1EfR92oL5JAbP@C=5kiKBlFi9v&Kzjt7@arQfIpi)b>9vWRK7#b$)2VP}`#uUg(`UdMXnb9|0+Cma52jNP%hdpqcwIr>Hjqx7gS!q&bFn<3-pr&6|Djei@Wp-g_e*qDZ{wBvq|9hP?^{-u0zzq`e6m2UUTjq$yQ&Mbf5JC^;C`#Jo`&+qRge6sCwJPHz(z3&I;)SW%Pe)kAtg#5ko!FC+EV{iP&p5w?i`uH*Qk06xppt6SBw%Vvx{EOxJi~G<e<nO4@2z@&nE2I35@;!8L2c<h+fA5&Ri*MZ}6r*g>+p=dN-OEt6Txz>b7D|4b7A`+#k*G&K*c6SXvXr{AGGr(r0r3yId&&LV&)fAs2fb#Hn<NrO=OkR$sOw^}7{|viJHr2O*&C&^bnj;fA>96#&RO>M``EH2l-$g6W9qjX_c`V-9r{X-kC~gFS^a~;kj{7l0qOUT@E<yMUVr>tAtO=kZu)k->#Okk>dJ6m<ZV6^c-d^RuWbShgsPbti+uOiaeK?KU#t4LNxp!{#Op*RsE~mQ<3=Rp`nSzpJNDk#j?B9;UX|Po^y_Y3y}rJ^${r$`wL)ZWzKy$4P}2ayjp0HHw!9Ca><$>{^1xJXRVm8pR85gfW}<kiDBVgcW*|+T%cM!FXl2qGWn*%*ZA5I6nA_+WtO>zlP0du?<e<r66{l$%bECqR?QWZ!Sz$h_6DWc{s)3w~I5VoOG7e`MLaYr3hvw4Z+%8xyYE5V9S}afp0UH4<YjM_Gi#nZask5Tb?&YGp8l8^fD03sH;1jtSp=n4Ple@GHXhZry6aDDq^MJ7+kgO^4QRy=^W@T<LrWAk$MVRdIdn-4-W$aQzrKhuIlSDSIh5#N{Y({9-oE1ugpwT>j4qN5eSJTch#LvEunJw715w_OtqrMP&h=6E2xRKvIp3f0Nj()chD++*7noNSGk%2TbBtip%T;w1o|G`gu{m{9u^2Y9uGWO%xvt5jR*8Mv3t7=J$kv%7UOE7o8cGn39AU2t7B8^7#A5o>%opbX0Co0kLHAHkbu*1Y9JM`$2h}Vbcpu~sAguSJh#2CLP3AAg>y@r0^49r9ah{tb`57q`I(hIXF7?^9awt#6sMjludBu(Q|F)KJ%b-+XN*kndF8l46WOvZ90*la%W9pp#&@b*18yodI62lwKG?GO*{<4^bV7rz@C8Xh#F{mB>~B0@yzkO6Hl3wkMtVK$IvXu?vEH7$0rG(aF?A4`c!n~Oy&Rwk2afWU~zh*W7Vl&NErXrh{-7!H_ap|fCt)<FjdgbbT75V56Hp@xybAk7Td6a+==07IydiJ};0rlr|b_AxMbeh=k#H;T!3jL2<)HA8TFLyR&)dgz99k(YW-Voj^y@#>wFDm|8(j3tIj0}+HFmCU_Ln8Zs}rZh1sPs6bE!kUPhtdb--t*T=2JWs@xXHw>_fvR4xuo#PAHT303)mC6+JP2Tt8%6RM3L8)E&nwQwJ%K1N#bHo-z^OP>Bol14DjB9amG(Zyt{&E~eUog}OER_h)Nz;1n*1m00p;=ucI$T)iDDAlibW3QOq_2kN&h4j$O8#OxgO`@#mUiRC<arePJv1R5gid3nU+hMBUg2yG?k^&{C-i+HM`u{Cb!sXJrC-j48>D5Ee}Oej$}O-9%wrj9mt}#qps3IC>R(R5<86TZR2kLk@Y?K9Kz@y7$O@68EntBepheYjhQ#z?tqj{IwaLJbRdD?A;3#W4+tI@1@t2_5ZbV=ztVkcbKG4LSGgvT`)CP+m`V-_1i;$<m_1yVVgaY8sFZd(Mw<Zu008qq0303@2}A;UKpuy2I{9>>%8^M<WYjP<8d5PO#Edn_7=p+E3=9ke2?78BwQvlRTO96jsMwXA))l-iSw)r9Y^+ehau+MpG$j^;Ved`h$Z+i_c(UvqLGVL1KjF`i->^8HtEXEGuz;}F^FZp7#1D!wad?+&<Ni&2wb6L8GzDT{vFQJ*T#<^#m8|7t6p>jZf#P>|blod~J><NAE2r1F^+)ahhohP{GMw&7(jnWVuY7Q-Kj1ciZHc!9A;0EO_L#6vXvpHkRb9&DxcFqHLy+Gy4%)-HDX{kP$^AZ`Hn~23U5~n06@xXm9e0;LGr?Va<1pNWVF1WJLg6nDY&4-`hZpOv^fPFD^588wUg}vn`no%TKs-lzDJEwEqPO;!)~=~x{>6ajr1Xz-N9&(s-37?&FcVL9GAt#8SZ*|p+ktzZxb>iI2r2xm#g4_*XyY_f#4-&xjQVAH4YjU6^vP{aH53Bmu0Jp^k~0Muet?rSdy>|}B<@+;YT8H-?|KXVt%QHFBnL|FQ&!2EsbZHP>CR;b!cl?wkaSH)>ClOH<S%&KL`w%ONQ|jZT9Qu#{KvpIf74kHAD_^c%3<)U>OTJBt>Gm|uE(K`>qKIMJ!S-+c@J&l*=&RFy5w#Yb<u&^^|+)vt8?_C&|2Q3{G#F#Cgsh+IAs<P-Lf2uB4jf#2#Dy6T|I->a{x9A>r0BRLQsib)?O_Nn%{ANvQG7i0=^+D0yZs}BDR--kEzb^N`QyO;s+F)WYA?Pc|gH-eYpfD1+L~`C@qTl&fP&J1|2gq^LriU7cS>$Efp=D3Eh%=p%rN^5P!g=Id79WW|yB7)Nm)+GN%RsrUZh5R?u1A6BU5z@MuMYM_ei`bU;g#h|fklmER&pHT(f?<zsF){0s0rn!o`StHfT6<l-)Uz4*5{2~pVnV}*9srPAUZ<SVsydH$F$OqRauL7|jKQvdG71B2qEVtt?aMRraR`p-5ybE%N-^KYZJPyEi}Qd2RC%|G_rY}69EP!(FeBmB!SPa;DjW{a(utjCgDUpwc^Hon>`C+YSeu4P-J?WKsKYI6+>@zfgEQ(8a}!!~+q$tq^MR|HaMG$u5O@(r)|wx&H0bQI3{bM7VB4d6F|8zcvKM~v^?W$QhK(i}!dv#2S~;yqwnL{_>FlKlM@uzsH*Tk0x7hj~#M^9rskvX=eGBwb|Ny#~Rz4)V&l<Wk3&8h<fNxfd8>pRrEZHT^w>afS-z-osQhxFjh4ZSl3j_5-WA6BNNT;VRs*dWNG)tw$o>V77X?OARnKhwTlk?GS5k&sA5!D?q7sKB|aorsr*OO(!N#tw+LlArf}#f(yi9CL2xB5LX+MMoGAx%@uRkatb*nl9mi~(0->7sjie079bpHzqh!bWhp{5j?i^8ccvuM^M9#41m|RHwDvKPGmyF(gq?%;j`e^+6G1^saofi@!N2Qfm0F{(6+fzF`D;@{WwKMhS-N)|C2KORTo4b)t2JPGF#|v3GP}}5uN?S>`Y#n)i;eLLJBe}=8{~C)V<b;&RgkA;mNJ+bPEj8vm*2w(De8<8{_s5GB_o}`Qm9Cgn|j)%%h<RgF6P)JKY5??G0Iq>t+|y#FyVsYxNT}lCv#rP-}W@O)Y7Vs0v?C3kkA{m1zu02n<VTbLg@IcRRS=b(AoEcn=AU}_Zi$r!R_~pc_ijCU8Phg=><+V;3nj8fIK!L6F?1`GLYc<TUN0<9;>17wzC^K<|*WGrDgKl4H9r^=bgf%&M~xzC)}g1K8rXo=fqQFUa#J<3c+h}UDrC+5-~nGFatMeJ`Dvy(O+fc(YY1`%qqcH#W@#kaF0Z)WQh=nfKW_;+zs!-f=YeshbMKats7mgw1s9h2^poua6u|<?$PXB(7C4vRD^V<AuEEO?3LjG^ntc=MIRlw*x8mHjAz?7(;Ar7XY^X0rcb6zoJG%FV-D8TEzD*w7HTwC$$-n<Qn*e(N)vEB;XP`Ezf)4|4xrU0#`SHE$(@yzG?KFNvI2r(sK$6PWLMaEuW3<XSfwtrR8O_Zdk@*i6u@~J7{SNg+L+#`TRCYDm6)HU7T`*Voep_pPOz|9CvyhB_C2Ir>YhZ`6Uf0nYTIh}rc-bxikygNeVl~DN2e)-r){=o^7+M~z6!OL;pyY9WL8rAZBWRd#)uA|iX~6NZoBw)MOZXFsO1=bb<#K(6{3UsW`NyCpckCGFg~fk)@AwTV^+*p@w3V4FFt#NkB)WgdArERmdiFlh+9x1Sh>L0Pl-ZoZTkvs4XYH(QzttfO64QNjL7*ZOJm&1vWm-HS(zsGo9>egkc*&5?S@QPI$Ey@ZDr=#ttJr$`Q_>*$!VJT6WW7Du%8lO2kP#@P8UPnWhaq}FU^uW=Cr#_zpWhFWb~Wa#a9CeMhD+Om+z=`Dnz?A=egZww^x^*$@HHXT<<4@*TuIIo+}d~-hLZd=29Osyd{R9gi`#iEq?bBm1SAN6WaysUF)@_4Xv!M_*MzSQvc96{I5I2f6AcUS7E!=jYm(?Ro;ptZ3i2G`m^_}L2B))Sw30Yihn<7=}*Zvg*tuPn09yGNiv}T{#LFvx(XuK&wa>QkfP?vm5e>Px4951>nvlbJyM%{<y6|VU1OxEU{nP|Yaw)z9fB^xJkSc&PN=|m#I26GWF3`N$e~g<{5qmg46f5fbRZu`>Q6tSLuX@!^X&Q>6?ZNiB1sXaDEF@<E15YYuV>1CG;_*GTzfk+*Y=zjh)9~~u4d_Y&<+>9DBv!UNO1|c(?rsOg*wSg#j~#nA_O%=&~#ZL0LPPYs!G|}uqLIsxNyL}6VlMFLe3vP9XGzx<3X|LKnf3zho{@gN-UWo9gWJIr12It<AHZZPV+cyL|XQEav{c;cfZOI;!zgExfP8{x|j&^<5reFxt(U(z-Y8P?80r{a~8{feMx?2=)2}+4}Awue*TnFn^TqtG0FD=cxp<0@i}Ppd_G^eOZg@ci+XPquNUT-0lMGUy(7b^O4wKOy7w*+^e|c82QeMErqrSBN`llKKUvkUdB?D>qe*5roG*jhy)YY^f+nVgYZ~8fNgPoYiq}e5Pn2}>jYR(fxH7?_mU)E4U+?+NOBJ=XxK`Y9hcA^~9{OcP*vkA*%wmbx;o6zYs=DQp1cUPDmH<L;^4c-?KS{xyulG*;C!1HJp1XLkokzoWn_&Iw2jjr4ko}YX^FVSco1oAxS%^+paq%bjbt1K*VNu;>7qKoA#p48J`MWodtaUbHj$F-qF19P^IN3{0ZUZ;|452sM)nm*8`v0lhG{QFa0J;xZNnQThDpUqtlYdYC+aw1u2k=Cj2ym|t@y?s@2vvf!k=l`$$AHxWezkQ%>TQ9YIT{(OC;=4gR$#WirJDT?B4Z8G@%Dm1XY#Tuafz$g_Mo3dnl9QS-3YLyEQy$9Ggy%VT70JH{`_dRooad@H&#>xkKdK9E(5cmTO)yp=^}M{b&j`<)qyuTKSo47PDg8XL%-DVt9%ccopqtu1RPt1>KO|ALzQS-gafPOQ|ic7Q*=@+TJ*1a6cFTT)Bt!#rWR>2C$Dxvko5)H1%C1u5{Ln-2C4HSg&)X$at5;arYFUlCTt$;*(eW?If`a@Qt+ql;b=q1iS$@Gxg^AjX|qTxKA<{U%g>J<%+EsNlAn;54wWIAy>YsHwfzRf)#DT1M%I&WYXYl=ph#MAP<cJ4n<tkTr4_|Zpp6Zy6sKRJlz5d;VGh6mC{6QF+#e#I;OzN1b?XU`+ig96^9d66r&5~N^2+!u2cA{n#95k`)m~lIm8b-uWqn!DO<YKOgMnHSC$s~!^%Kfp9TH~Q$&`<4<N2?qa^`@*`k_GEdn^~(#89ydBLf`uYZh`ZuYK<v)dLdqG9{Fd9LIILOuiS3?`2)d>ww21WN-NYC`FLSD}z(QfFz);l$?I`=rvqPa!Jzp^DHiQMw243I+Q5Mr5glRXfKMs>;v?^Z>4jAL|G(|6<q>?U#`7^jS-Y;>{Voo`Q$=N#4~KxZJJNMAk7?f4K(*}9shhILW|MmS5O)aP$f(35~Y^<XJA)DMJG-2$+PKHtW}$BryDvV#z9QdLJ4~*UCcFdnBgEeaIy*=;b`voWKG1a-Op*fcug<5#ho?b5J!Wf9M*ZfO^$b<CW5Soz^EzirBl`LN$7U#OipByTp!?RqMB9^F%h#Ex0)uMt`)}dq~K-kmRuWrj$5u-ELN_9K`W%H0IE^CqU3&Dq$fImirGtvz~(fiMee&`uJ$5JNRdy}MoAma6J?JF>w#utrPvFnR9tG%!Bd~PTEdHHvRQaU&Ia3zCMGuykx_D@CYM|?L5;01g2X*2dDF`5so;g5Rklm_yxV(!={bd9o25BQXrkEVgi6hfN+pHKmeb45;GvL8t&8ODU}QaQuxzj(KVA>Gx3tKB*<1sY)OkKJ=TmRs2<JIZ=Bpr_QHEww3kA?O)mi$VH3ZN51^e({O*?`yflZ&IW$LN-I9MI-y9tLYdDe)-f3tD#9Y&5AO4fNZ?Ql8!khWvRBwVuccIb(TNXldesIf~EvOfLzks^v*l`8uz6Cs?fXug2OZIIvpBD@K$2Y^2i)3W;~Z15G<V*^Bvi3A?HPy|TJ=>Jk87Z44q12+?ZD`BnPxQ6ffW(-0+DOyTt#4=6^x8t(uH^j6N!<LbYVdVm{jbRM^?bfhEX`Ny{{Yb%6YR4La)dkDcPK?=cThNpL_0;dRObYhdbFY8`x#(XKIJ;>pi4wE323@7VGaC6ZQDzs29ZC}sfzSd=h+8?6A`lo+ToVzK==EM5d~?PX*g*nP+Pr|E-eP*oM?iQ2=H~U10X!u=V!`Kt9OiC9<%I#u0ZbV4{}K<r=;)o~<OHE_;<~m@z+ic1Ix=l3hnazRZT5!j+V~O&+qy}v+_pMzypIqvj48S0@u=m5X^NF?YbrYnQj%55o>k(*Lqb7@^eadA=TCm^d94uA)a0RCm&m5S@JY?9t5)*^h+2Gc)IJk8bZl>JKu_CE-fVm$?nOCA(AcvIQBBmUc%ngXxD}+UxfPH7Z>wo$cE?CYiac7IJq2XTZ>n-5y#mCqWnHfX;j3^(Rq4Sj+*P9Aw(HK+mn{UW#+1SO4XH)4U#NX;WStUKz=Zd?{8z4}AZ+L7qh8*v5kr;{$Dq*HF;@FpR(sT!+BOC>r=0d^QC!h5C4!BG^{EoZB}w;n5*qvJ0kH%@!sJc47+<{@<A|(;sgM{&eMpx9KKatick*qk6WKDDXH!XNn1iyf3ezfsCJ}jankJR<6e5=Ojage_7n+(cq&yihm@gWBC9{`8;nQ9+VS0NFrZ;`Dj1UVMs1hbhm_++6fLJ7?IKTRA;Y|?i<9@u(s{>%sPg6RpIn?+5-qV*yjHxNCEHa37w<Qu_ALcwj@n_aS5(=UDZt;X-%fg?aaaWe%U`JC_S%jTpo3-cHim~J?^=u9T{xJ~vyEUZsv35AyAT^HpTZGF^vzr>4;on+hWrTWNjI|F8$i?cJsko0Bg=CDU3|{2JV6Q>ZODD4u7Y2>(AQ;vcMNMHhAW6kJ%1B~E^StE!L&03(wU*4p2!yMkVVj_06RM6HzfOE*?j}aIoWs7zqf1(iojAbUR+R*n4vmO6R23Y7`n3i>RCE>-@e~Bg?ev~y+FEqciOocn+ByVFt^`pGv~-?aA_Bk=bc&0vasITHX6Ucx5pzIZz6;uNUshZc0QH3NL@{Oi;s=&<wCuV>DUGci83D6NUJygIQ{nEP#%}=2_{6RFdP5=XSo&b82^|&~5oNQn;FuWtr#Qt#18;pn{EfL>IAn-9eYT44%I1muvneg7TC{%MDyK?>;?(gc?d6n|GAE@BS?KfB%NMG+iy_s@&|5WXXG$h9H1aT}t2-P>Utq+WgVJlnaP;$zs+s?-lu{tHOT#J7tDi!POZYAfY{A@O)ZR35-;y^H;Tzr|*^@nvZvWmM0Sn;9>&RkMH4sVD+}3G+Msx9?xVR;ZK`S?a?~8ZmjB1aF1MMwENAM;m@@BaE)CjCZfW}4mE+r<_FEwCA?J}KTBBAiigbp2W+M=XN8e04nDaZW38Y74xdq{d!HP*z<M*y`Ma&~fqhJL`vW$ctvU{6&(7jOQ<Y|)G4hP2Gw?}dAxaYC`28Wp&hRopS(NHjYV1X}^b-`6N#hxgO<25|W9$pE!CJ&zLqdBw#yiJjkUFPn3X333;KN?Pk#Q+c(oo>i)qe04o<px-%h_^MD##-u$Uac;GW!dvpFTyRv<=rRHSp|v|wNq&-|%2^P=um-;I012NtcP#rYEd10UZRi{NJNE5i2y-rByqk%(ic#05;!kGVOw1V$prPm^wqX(6*|rZ+-T+>WKrg>N`@BQ^wk&9UssZo|0Y1$}4|jQXMuGw5=Znu1^CO{M_J8@e98w4LzxXedrp=OXo_L5-?nuo1D|F+L)#8{%yrx<*Cb*y)ZJ)X8(bIz^m%+DLZ882WNlBGOC?6{Yci^T%=b=3Sx7`@eSVff*#<jLt75KB&!nHpdqquum`jK;bU;mz`eag@-`eiBahCA-nD}`g;YEzCL6ZS~X4N~)_e1<l8X_&`_YF^pG<(uS~`pSq_xQNrq1}HickKN8a6IKePk@Ex>ccIYjx9!2&R>M)qmX#sjIlyX23@T_8|19hRRoBxoyc#U`O5!#MuGZ-q{&3Exb#MFF#6H>%m}!&CeA&lQh+K>@$#bVGS-(!|7rKNOLaC$%sX#XaQd^iFxnZOI)PgJJ8>|e}uEk(-tiI>GN^L6DO8nPAH5=HHRGt_58@E^ixh3WVdHlOi&EqMxH$QX3E8LHiu6^40y4S@vAjZnWRQf_%1eZP%3l$=M_m54C0f9i+?_5DsjX}G3Ld6&uK^7~VFG{a7mc4CEdAIP|O*1i{)q@;Nl5@(ypLN5#R%OfD|5&IiCw=ilf!1m+)tbl2r%eU_@RCL0lf{aUL1>9bRJhqw@J$0sJ$g)?cs?k+NF-qLZ+<~zMzRA^1yjUeF9Q`Pr)fD|hLs9$Y%Z3P`o)l&Tc?%JFZV9OymDTbwXD!5l8I;xa1d>kOF+}$02B_C6hUEqZG@QM_efSCgJBq9?|X7FI?5-dU1~)i-J>L(%kgn(kYMQmmW(;HC|aJ6F{()L#%0&;Qne%>a2(g-Vy%=rym<W{fwHJOBhb%`fq4=st0tt0{L_v3pqoyQzzQ_A;2*41HZnL)GV|h*(GITU>7jmAwMNoinE~&&$hFXTO&T&YPo^)*iu#W_EnywYvP6B--O$V6rhX58!s+`G<3b!Z#*+OA;5m2~4fasL;x&Tb4iGyFEpesXONLc?mpAwX8Wd(qn_+*cWMFaa$EZ~gyg38Z)c(STEn*mrW-7llWl=@oVp$iXt|B!OOa_;#WFI1mibTi{yC;xzu`IWi$XES*)lG07s%sVzOW;KYcGHXk>l&qiU6)|BG=LRU7?>4wyk^_nbiYrYmjy%<>Bg@%>pj!_koH0|`2-h`d2_KP(RkVJB7lw!I_xl>zsNNeo_f^!Rw_KRYJ!O_&2&`vzKhG!EX$?X@AW8~X>ig57)lI2L=rXr3~S9nY|&{(!Che!EB``?y+=Oz+#W9FNt~1#0c&eP3;IN<HKZ=&vQP6>A116+PFW{r4h7LOgW?hFTrUML!!$=GrdD{SaQazKdXsTdTAlxk!xn%}26!IOdDu@E;SW1T;jd|O<%MdU1v2Lf25K+oZ8&6HpW{O<EG0{EKB~b;xQAyNf+UZ#LlVhAUI@x0{SBDj_aG2dFTBcvf{A10SHa^^9e|#D@En|C$O$_DY+#{S;gY1>PvapX>pl+TNLa)Fq7D1wUU4)g6J`j!hW8tRX;rX5<q`x>K+bOlf)eMuOD6W=(?LQhR&eAb8vQ}pcW6^0#_y9G)y<J;WCObEaU7@<nh=eL93MS~xfH{hsiWv$3mv}SPvxwJ23CtXE_`*d%uXy~w&Wt=_7x8vCE6RI&HO{tGlWf_V83F{B>jp>)Mv7AY1Y6@l3~+;{W$@4p4CadthycT6%acpTHZ6X2go+u#MAX^sTKe)PHO4tXyREH00HG55{2}XH#6nl`LqE~vOn-)!RPK0G{WmLk)Etv_D%fay95E+TYfEL(_FwOz|9qvziFIdEE2?2JiFDOlaZwwKCS@;N_o3890}DPoW#m4eLZ@a5!M$^$V7<V?gg?mj_%${HQyN&_*R@%PzW<s0A2v=Skz0CD%s53wk4p<BlX%Us)(=CUOYKhs^a07i^`RLSS4#yhfzld4D4I@cS%4l+Tu7V!Ec@ReANaiea(VZzY(}Jq%ufX*$vpOt6JYW{Kh^zS+h#@>}uew^nVJvlgo`vxNavh60(8Z4=`xKsFl_dJSx((eBf%GMk>LK6A~>ARgBJ6JoYQeZ!)}5GsE{>O9FiMN>LVRb^82O4SZioYPeoI_I?Bi_-Z5--j-qog>j!WH5av!COTi(U31O}GR-7%oaui`9eY)OM$rsyj2tE&E{o#m-hfdn_T|P!0S8Ps)T?-9!r?}hJ*^;kOWmzRs7pXWi^Uew=3wvi(4tfZ1WQ;P7ipa*<Yu}|9CNY?HC9Hqq`ZBL;6XEd-~+!ixamqIFQPZKLeDFhT5B?XT%GSM*7sYZS6VQ2nnYy_2Uz`fP+HpVHcOT+X?IkRWvsFVB_-=bMPvrQ1J`&311w4WuRCx*2Ut8J6WCk2#XT52i-o<~iJD@pRF}UvbCqrp7olznBf!NR2PK(wo$DFjXqV6N8%(FwQNeVU!h#u)nuca*yatTTG_WChOng>t0Dl~xHUq4rA<55Ev(5TlgJCfDFkj;d#91pfie8{gZ;L1%q26njU*EWU7<)z<Btd7biu2I#yC&Z|jzQ014uk$B=DLK<=2#`61J^Q8YR9{VtIO@=(HWW%SwAhDTa7278G;kvkdX*a)^=66RtXi(CQQ02=vOT`Tv4rr`&=zVtZW(vjsyQHv&H2Q9UpC)z5)$|bql_r8}xZ{94WuE$hq;51yz_^)d?2f)j;Ji)>%U=Ni<qlsrjic#c?$tJOrb*UUi*5d}#ZLEgdowHZ91vLW!~hP**kPGT^RxN4J&8|4-ETodL5XVB$qIMDf2;%N2s25kGC8_xit3@StHJCPXCnh&SqOEdYCSP86Ya?ug6XD?yLeJ&4{WJ)i&M#&EtUvA$x$4_Lw8VSQdSh!NJG9^55Z|6?D5DRiheKHz2?^=+tFs27*U^{$5M5%I3RL-b^$DQSnjWI_uoD|O-q)r~B$!W_CUFRX0Ov>?x_MY7NhojQ*p>3w_U{Ze2LbMMWSf~dembnVc@(--T5w!CKAC=<>-h*=dtwm6Z>7#p@2VJ@_W3;i{E_@6jX7V=S&$NTQ<SR#&E@a*#Eo-tXeVw|oC2hVG3tA?V9DVm6bx5`O(QDY$RW(^)!m3u=!zMiyTGoURPx;J9U7WU%z${^6R7V0l%eX6{H7HW8zS1(EW4t0P+UMQ^)-+@WC^g7?0aR392Z4@)h$mmkcx}}Mlg33d-r>H<98V@qs_>Lhv`}!^-aAmbQky2{a>k4hdRx*ylE7Wt;$+&&5bw^&{)m62I=>&x!+hQX*ayq-|_2^=!9^;onoOz@cxfJ5a=L})@!rt!+yW>P)E5f}tama2?;MT1qGkb&dyP>o4akbc;1M}kVM<f29-2d-sb0qRwD5BHK`vMSXwPyuWKcD*>SS`6u<nGg8s3LG^)8^n_#gd27Lr~LoQnc-p6ZPbf)%PRO0u-FIr#LWG^2{C0eSrkQFFI%D_s;8jBuZIRr$#m^2@5KA%Op4He~t?#^e9i!4tI0M*r2U2VZ9G}hI6AvKq%;xAM*5htIocV_0nqnSiml`_zK0wC@W>l5L(~0{Nbah-G%s26Q|N4zO)k~wvIHA+o%dM(6#*-ylZ>wI>AMYiJ^;7Lq{liR@~aredL2qaFg5(CJF-U#07(%PnEG+wgI%*(e2GgHAL?zU5SD@=Szvj94Jhi-`_TNWlY}H5}*t6gD!3;hX)p&!UPvtGrDp=x#_a(^#}QJj4B)+kCDpOxe)o|*8qT_=xuB9nv`Vq7<N^11=PUMkKc25rE$|EKa$XEtS&0FlCQPPtS>pAG^rxP=_(hUc}JtYAdh$gTLo}MT8t$XUw2ENMN~#32^b1n7B^M{R1{}{A<MM&3=Wv}HXX{ED+pf?43w+jKoRS6GP{z`-62h;_ri3*QL7+F<Umku6BSJFD{C?q3xL5+YOjUKnV(JlegDl4@oY?Fb!Oporw_XrZ8J4X^nm@8HaBw$kuF)59sIfj5kqe!byM%LWyS!}oM%9{z{_r!6b5vG1`!LvgMVtn5jY^S^c-Iw&Z!laHHnj^V1d6ubxf5uC2a;?VSh4&(D*#E$7k<w1nX8fy8&6o<)^$aqMc@mL1263kl|hx=FM+fc1U$c&#-i9LKlW-4PaVt5M+!<4_K*gERpk~hd4qz-c~+pclipLzGc*2hxix}x9~F35m#k7Rkd}A3b7PZGrVr)cySaq{#w>!F1e_`%fl^wai@;hOD&!L+INNsgIw3K>sa87kA<5V2qDH8T%YkO6R0Z{P<Hg|2;s3t`y)|S)11sDvu-z(-(3@F@cUt2pZK@v8p<SyIFqCh-c1371qYodoh(RX7Vhb~Q{uUi`SQtXLFYmF;YF<C!4qSQ{7xzYUUUmA7mm;`j}@WiP$DCp5>ddMP>3R4u>L&`>-;Pl;EGBmbn*2f7;cJMurG3(mj^#aW%lV@zD)#&>$*zCfpX~})=nc?Dn!_@!?Hwb=z{t;<E1`by4k9(QgC-b-Y`}vNLIeeXGzB=NH{>CH@JVy&c6D+0sE)~5A%T_UpY=ExBU!V#gs>AwO~b)-UGIpasYS8Ug*75JS5vC=|n;dp~ih45|s#11ln5R;vmKDdOF(M8*y(BA6#P3zJSs~e{74SA{=?RYUtwH4r`W+x?F}Bn7Pq>v*~iO_J~P?sTNVWAH+NWEV1_efz3wy3!n;l;&E4V3Pdpv`?O*hYc6ESv9W+2|G75=%5|s>POOEef3+(BjhGjyuW>ZeE^jP-wqEK=D><vF#^I?kHsikW?nN?Tw^8ZjzN@gG<By6gT#gtU98q`a#^J$^q3+F%9%H|hZy);0{F;Ga>4Oqztpd5USE!_ST%!%Jb4D-Q#LwTUqgzDA61|4#GkTd%0%)Jy?s&(aZt`cVE2I-38<MC_7^!i=T8gORQl)`2Y8ujR@s4oF;-$H8F(}brccA)~&TTlWL2$1h$6bZDXNd_hSmzj~)m6Y4=Rle<Z)=98jkgZ2Oe%T7&n@%`Km$tm5aW0@htqxPmPe=7ED5yN-O}i&DmH|LCf|)l_@=>`g<vC30*k*?W1Q4z4~nvfh-I1K6sBa%kBnji2!*N^P$rI6eQ93Nc_?Wu$CL&ePfA0oRtWk?8m+YK-n0eY`fFY11bi#nOX=ZEq*v5c(J}T|xQ0B8XUE7p{Bx`TzqUyY2<oQKWK5}Ti7U-9g9?%?go8TRdPI;m9x9h{KoD}yhezjU3R5<gxzkJV{CPPtaD%SL3R!?>dXyz$wUxJw@W@(hL|}ZJGeWXT8B`fy_npgY1dE^QFBPg4Nf#f)DIEI2P4WmPR6n-Rq&KoT88W0_O>;$PdeThl{hQ$@g#LizYr!)Ng!Y|#f6$WZa>o*#CgloWfw^&syI+J6QMTS}3xyNP3+33lZzWe*(U~<umcZ69z0WeagI2NI{oJ98vm-Be5Z^pN1p+4WYGMcY*c4vCsW@{c0SLg46=Y0{Ot$<$SI{2_Iw&98a(17PNN?<hWvMg9CT{_(IHh^!M}w@1#$Z3v<=c#}C*v9;irN_vx3{l4q*E<l;@a?ng&e=b16f09V*an4k8&A>VjUQtX$bpqJq^QEjf$!(HBj!=g@Pfsv22~Wj66A~nXPE9B}xjpZTRTa;5u?BJ?_%SFVdghbt-FQrt_K(J^bz*?GJe<-Cpt#mm!{qx`{s-JTBZ96A(-0C%OtsW~}w1f@?x*$sj`rLiW@4aVsVrJeEu6zK0rYD`{Q+xtyEL+5OX=Z_CcSGLFI!l=H{}y381}7=#D&R;|FNHE9%sjWXJ;EXk3~=(Zn{C4b!j7}r3js_%C!h`oHks+h+Y5|5%Qpd!HJrj#>4KW_`uf1zN1;P+f(jeVFd%k6Xp{9uy^=2c#{$I#K5xCnv(0pX703#w{~kIs?vNo=r8ek$QfS=JzZ>$qZJr!JAaIj|OfYbq52t98WzfCYs&2DZC_U{&8gGSeBck$@X;Gg@ecj{qW++|}==z}!gS#*)Qs7TzzPl{_tb3k6@VI?t1wsWq4;1GYLGBV#9w9r-Q$(kNy%GO;}VdJVkiD(c^Z`LqcHvQSyVE$*$I!K7pzQas-EFTb&sjjS!--$2b}2Tn)t(^0RO0nFznYN1AZF@}jY^3m%@xbEW>3R%Wj@v|iXC*i#BVA+<sm?qpnM8Hg%@pMZ^j&#%L$60QF>+MyaD|;xuwtPL`4#YP`Ws?y;h45f^>-zV^JL${@z)}wGs~WsVXybC)XLH8;EqPlbKrm^kw>IbI)oi*@7uXet4rTmik8aaL`;6>ZHO&%d!8HaKk1;=WIQl4D789uY25DbFYMOC1%R7KV_JNaox1tWrv7vK+);DjE5)4{@=`9=;7&Y|#Hm#hv2@RmA737T3=OACTZWd-n2o~MmMK*ECX%8xFI|!G+b<Se1_*v60cww28ams=zSY`JUPPR}4##5f(Uh2RHjvr4;_XiVL&Ii;7It|0i)qmP?X%<qilR8f=;j-vE=F}GGkMl)&(qGvH{+8-&ru!FdlE&P1;6zY5AW+tE$Sj%A#lWaV6wUBxZ!|~1iW2+u=#<YuYZ8Vv8$~q2BMgM?Gyn3pzI1l1Cb`g5r68rWK2Ey}nP))kNQ6x@cYo*RFxJCqLQV$cvnl9_5TW(3G9VsLEAy&mvHELNq>7EN{oBTAK(o<xt}}10Ta?pQ7gdTWjgic*loPuOtY2j=yjG7ThAauN<=K;{e<_xgS}`as{gMx+z80>p^z|>nDDFTF?fEK})KU)LmJ_x)8gC|OzIHlHHyvZWmP*(K*U#odjyoZZv#K<x6+iPIS^bP<J+&VOHN8@2tcog)7Km1<2I>X%TG6UtbM9=C+`13^n5r-mCrh88_Hl!=(@rpxDBd7TeW9*gsqBhY@UBDV8GW5=b7l<U6&r^?6ZL|ZgRspXYTsmC*%wG+n^lvS0^XmyDv~hDtxe!S?br={y(xTq;|QWr0c{TpmMj18EHT<kT1+@i9}i0~t~F$pY*3{JE`VFVp$6a!AijeEEKN9aP?hGWZAUa8KO^j8T<`lL{vTdP`(+QaZ%>6N9r0FgD>Y|)Up^sZ;(}ZWG_;_TfUwd1R*G>)&qD@RT-;}@hJF;TWpk=*wH@>_{d$76Z2+Kr3;+)j_^;=K>zKYEy|*2iWm;`a|J8$J8!GZZ;i=1SOWjFscDSaHZkx?)Df$75t&sS9MAC~l8e|?Eh5Eh_HJl`Pk*6{X_BnGrAM0TII-;dKst!3l$2_DRK6cbG()?O8n>2E`|NYLJ=sff4F8QE(CPdK(09#Du$5Cpk!Ix1nivCBbV&Y*iP485E)$&*VZPQY*U3w`gAXcwN(e89w0&)EFp)MoD<vz2|;ZdpbHX9YBWls>R_=GBzfKxTOUzw&w3|a=GsL48e%lhhTm<7mRK;d9=7S9^;pM11k)+r;EumuV;eO=TwdpO~g7X?~*V1lo}l%QZYA%-oENG-v7MCoAwtoN8Ek&tJ8yl+w(_$ABK2Mardr*|ysx<19xLQV`ZEd)wh-A*&R#5NNi%-R**dTa|2jB~V2IN)*N({u*KMrJCwfvTI}g%NZcy0M1_q4$+88hHP}Bo<I;4iz7<Gu<A|3G$K$OkY$$fkIp|9YcgU=AlR%<0@sn0;t5O?7ox@ReQHfFN}LE2{Sy&AbiLi@aoHvWjR#q3g)81oJbdXV0dPnlujwj1<<@)A2#y1pQ|bOYhb?)+wAxncB+HqAu2(>>#~3-Eb1_u7!1__DC>m}^ovq2;NDbG^i{OlLO|yrZk1isRXQrlvdGS8yX?2$45;?T16e1c3%xj=dLcbhVVWor$mqAqy)8wurfKh4qcTljBRgeWz_^D*KzG5BJQ=3fXlwXDlLw#dgUSu1+6yl$cQ$z6#?Aq;Jh=4;s{IZBwu1+tiRUNx-+t3Z6_l)m1EX)Q0raJ|B<!EZxZk$L2gEona7{Lo4pA5QKUlL(z9);mJzmhuKcmb9(6k5Gf{0TfolV!twkjiSQ;X$(-{xa#WyMQbMg%7wuIAe+Xov?49h?PV`$$I%C&S+;uiw$xo`OxKU@y5*hO=Pw{iq~V$jJO`3Ko7_4}@xtd*X>2L+%`qa55~Ri#b~+uC5A-EE-YUf6$bCk$|t+1xNS6PHtO!Oa@d(Q;Lm`^x17ngmTW72Mvom;H&gz5s%J1&~6eXDrW#>QY89zP}(}M2|Lg<ckgH`;Vn9qE!j-5Tv!A=UWj<VtTsQq$hjiL1e9ZtpcymrG!jl1(8;sFyDi{ScSlTVY&E1Yl1A)Xln}B2^HJB^0ls#h?GuSJcq>?Jz+*2Xg_p*Q@W%$TV4u2sTVojZ5zu?NT#_#Is_O~Pbp`bHU*rt3EzJs$wSzaDPs_PVk(Q!lN3xW_yX3bJO}9X{+pE|@=T!*XVUVz?we<dX4LlAdu0@$yZRE0x^D);2w(_g{@VQeC8136k)qT3Gp(=6e0Y3QG-X>oll7gD$lJr)X*f5kG5yFGKM1g%U%86(NBc9Wj*FBL7bug^{j`g{`*&aVi#V_bxR0~I73L_T{O+W2jO`_nU;cNb^PW@$sBunGzk3@6dXp~<{lMV3yt)0cPx68p%izD-MdO+~n91)g9yYM3+dlbNXQ1>86ukXPx1*G^~NE{is_%ebjS|v&%P(TE=BK+>y?lSR%-Q6ybE~{-pch-6Dac0K1XgDD<jm3+(l(!p<UI?1kK8BYe{dac1(bUe;d{~eTE~@x8RF1dxQ;f-1zspwgunXlc;5ybN`%3(S$F|3@<QglNE&wVkf!NAbxo~<`muoH)w}`NJ`G-e+;zGUJK&#ai1U#$ahFD4!kx`I2HsGl@4MLFFP#^F@yInU4Rn`)`71QlL_<n{50N07RI~!S^tOh4{E|Mv?KD(J=A%!<w3w3kEUh2s0<%rjk0iPKyW4^T=ozvgr`k`YtT=>Pb?J9pHx#V1EKTRCAngT@R!I|Pq5{jQcL_haC|7G1N_M(<s*0;vaiwheW>Q{5xf590CI=8U+W<Ve$o4z&aJP%wHLqQ87Q6k}x!O(H}3E~7M=b|w@<k6y{ZvhOG3j(UK)EDnhCUk}&fO7C2bCL^D&+l$fHtYfuEc!8@{roeF<Gf9Io@*#12VmfZ#E^^#`$9_DoP+!PgcO!SE0?<8t+k?ql?C%5D~h(n)wcCX3P*H4P<Igi(Cz5=c>%$qc~tU9rXngY<Ep@vi;B(Eno!eE6uc$pKa#ZRV5~B+BeKx1QC;9B^%O__>`G0td%zGwQQFL;ykdG!aQqfYryr_;kz6H7Oi@(i!2tfsUioSg{Su;J6e$plD!WAq__IdLIADGTmL#)&n)sm=o#HR^{-5>VRBn)eXlY9)=RU$(j{{{N+!^nhzt@0RUf0f;t@{K@wgN(aES&_w98xzIC#1kocPf4_pv(WOGR7D&s2+=g0z?u5#E?r6$mPH98NkC>Mhz;;DN#U3e*)lP`5QimaKDJ6LA!so5MY#<LTk>fG^(T3^}H};px_y%$9vcd1k5q)m}1!vE$wynQS_Y<x@aEQ^(QUj&b|s)YD1WkJu#qAl57sJZJ})z$L%=nrXk5+CeikNB&J(F%UAcSY7!c3YZC-uQ|slJs_3eNE+Xo;iUR03Pxse+6Vn>Jc=8G=#^j5|r8}T^mlzF8=o2Tls1*S{H6)(Y)Y@R@ZrA3Tk1rT6ba|)u%-oV{(=7$nMCGRv5}SnR;)a740+@<-2e#2fV}X%lH|675ML-?+`M#q{f<JC39EAUwfJI?5R?RM_dCOfqBfHjb%ZG3WDY2N_mOL=2m5U21{wuJXUBEyd6d}_OlSjQSxg^>NT6LwFx8n;{QqtPmq{@j>m&EG5cCtYy!vs05+QG?s)Pd0S9HorMnc93XHesZBU*viO3y)fmWRVN+jJaR>CVcu(XAMn-p8H*Xd>aDo>FB7Pcc!+fm+8yA!Ihe{EpLo@h#JRX`7I-H*pX1cfuIz=UQkHV@Qxi+Bke1*k@9h@ZT2Gs)hI4zS4dWoIf?h>b(D@`37W;vRudYz0&F@FPa6Pn8V|xr@$@>^DQa5$-L;MsAz|rg;3Vy?E+qif&3CM2yYB82cAY`}I_XB57Qmj!mvy5Ql~k+qkx8(P@b;+TB5}HlVput>spVW1ivSfhmcKq2cmsbM=JL)<bZuzCg?p2Vq>v_{TL~Js6!i>VwHbjbWXI-0*=Y!Ul!V;w{6PVfa0uXCGl25m2jvC=<iuIUlee$4B6oy-rpTz!8e`fkavdzn_D;CI(t1vkLLiL%pO3zZac@E=I0@ZWuW~#1en+O)JiI@={nKAf*Z1O?*(AQZCfZE;oABcJhqLX1XY@&B+gqPgTPsv>xPHs*Oq%9M#^>cXp<1$Ne+fur@1d|3bfD#Z%2$p`#Wf_XMz&tJ20n?pIr5vlU(rrRnKEW^rZ<q7y0-mP$shtq$!Xm&^gVuZoP|4e-N3(;2QLJKT7&tvFY|FPIFW22_(1Nmqb8u96|Kv>okZjjmuET|{l51F0d8Oh(<jBOSZjg!8FLy<pX4wp5C&eBA?vZaTR+r>cQh?<OJlD_Dp>-6gXld)5?vtd7B+h2-!c8Y#v%98-?gT8wsdtYD)N`r$;*qE->7~oyc3PQe8S@0yV!*;A}j>kig<KjY*eq&d5uNfH;T9h^3U+dPggqY(5--n5cP4&EZ<{sFfF8t2Ghq%2EtY@_-R?s|KcoCP|!q_{7$ym{#^EbX=Acf$O}uw)q)!Wiji?UDDkX36CERR-}iacMm=6$Z5RZD_9iR#?_((sm?+WGmnl#$5RpF5L{(ZK7n|)=rGvRk(oh~puL{w_U@<?E09M(Iql6Jzt6l`L+Enk7p0=mIDztUXt%wxq-(G*Q*k7=52yp}?7*w_p+=v)L_1>Z^)+mAK2A5~)IZtV^sH|kRn}fD;Ldc2Qn4wLLl15fgZZo^gnw%f6LId{`CaHF1c-OgH56x|S7LaWA+PUh4E8)>ar<cn<#5#7P*nnJ9&U*WZ*(D~M7kaDlyH<#$>YQU6B4pvfLZqpm?J|th3IJ1sJjg_Z60C{Ybm@HS#2(4BVZ|7FVQWk1pvr;lZp*dfxP;R<!`E=xLC=dGzxYw*R0vKB4#9j0k5t)~HVDms341{A(P_}~>OX2=Nd4?L$TYoYB(&OnSi>E8gfsaoNnjfZz5s2M$3OUCwX{`j5mI8asU|3D0feSnq{Ma9Gf_&DZB|XQs&}|Uo4Ycsz_43C%|sOFH(W18(Ykj!;He-?$sL?8aIg5uHiIT5A4=C`G*J`(e2zF|nK_7HR3R6FI*r`0inv{vt<nJ}Y6O&B1aWlSuVKGn?$N)6ruLf(lbB<4E`vsV080a%n)6-Krr^^K?atom#yn7GvjLaOye00a^rB<Wm2mERle<h<-ysl{3?Jg{3Ak3c|9o1M{b~S00?_{{8bkHFg5hWcT@dS%u*uyBRvgkJGDrGbLVtszN;Y^P<#4g?u5&n9=~HQ?IPc844>^2@HYR;)Gq<=O;J%%P`ZVn<iJ<U=Yj9fv0F*4OTaH3go*Q!mxUf1o_F9c7Gs5}(OWmO`sBe|!efKkkNc;d9>?IWdAna2XcZuHy><ogsYfmC)<p3}`>w<p2<NB(=eQwI+tBiaBWo_dK?h-Zi@r?72_bNR#8nAO07Z_2|%%VCf$}ecMx4AFQMZ*p?K9obOU)VOE0dqy{^FZ`agQ;4VC#6iZKTKue;=dFtRA(cUk8{=n&i`(y-WW^<VZFaAQ)R*7o>S1!<%E`J5Jz<vVlj^Qa7T)x{DGg%d0s?lG$TlPQ5DfgSeU>4B_Ho3o#?TIv9Vx#7#G<$3J{UY|8Uh`gC1#lTt|TxRfYes5`h})olzT0qj44?b%tkxfGSw+aVNWJ%@S2TeIPS&n!%-nCth)w(i#E_0FVqnNgi@S6x=CeV5O7;#KikMAXVJN|NR-H0-M$@8B3<;Zrj9rD=c3>>OhHS^m0_dC-nJIZCHiGwj8twYsRfzhy=x2IK>w@wU?ky*U&=sMs5_pftFBkD-Y|)r*Ea`cj00v>-r#{e1z2wLc*y%m(~IfBwyk@Mcb0gpPul}bqWDcDsPVm`<s$g1KuZmBfgr9oJz!T9X;BKYjPT!LvIhBA*bY5U?V;FSiV*)xl~t2Gm#aS+en(WqBBB#gia8irk*8~w?5AUo&2v;olj5WIf;$c7TXCH=5msWrK5e(KYbr&!Qe@~>=`Eq;{6aoG|ACzRXK&%fxA9W6E8!_DZNhiFu_5dL$H-IPu3$&B>-6k44-5^@{hZ{i;Af<bE{Fq2LhH>-=dW*TcT1j+YR`c%c}5U&z0!;3ppN?4dilZ3VDC-4F}-}*=fM5(brIp6b|v6S@k5b^`$!WygJIjj{*jn{ddwEES;?<a(qC`%MfU?A{V=Wa7(M6lr@gEH*k#pGVBO6Y%-WWh*5((k}T}uZ3J2xn|1VVpO|tnq4WhJPUQ#|F|ux3jTQ1drgHU$xGnfLg#{uHmC1-vVB(1R5UJT(6ylB{CXSHw7QFIR!lfciuRg|&&!J~YZn|p$top=p!=Z%M4nY`UBORD=;BI)S)J#+_xbn0TUo|GUi58kDQF|hK)KleLZK!vdQdkEA(Q?P-HFLhSOwdFtow=ecFd!0g5NPrrg=T4`8@0M>xHQePE21o;@9zVnp8N>c7cGkzJaV}M#nj_uRd&LBV0t5R?loSq75?_+B0+{-C;e>M1W?l20cA!1=U)*|LwUpW2L=2Dml6k#wE?%H2pA<)F6j8<12k&pN)gTZ^1W<#hweDC?cHBQGL}Ii8$oQ7SAG2xOelRkKEaC*TL?@}!SstH01d|z@BYkwwaBq}@H;R6ChiU;=XPwtLi2XvJhzCtv5+Lj!}WXI9R#{~JmK6t7fijQ>PvB@khP1ACxSeGm@^Zz%)(SFfJ@a$Qz#md`dd~U<IPJ0UV`CIUn9wgprOl$fouScPu>FL^6Yf^^32S0%4?aoMREbsmo!wSk$Unk>=ArAA&_PdQ?$j<Tb4+n@to;Z%e+yGNdz{SNZR}7oxZZOkz4+uEvM0|VLW*0_8yOL%u>xW43ykKS%ZTcg$puX{dHuAH{IL{0TD{>Q0)Yp`h6Xg<iwdR2D{Sl{N_mB4UYRhGBO32Ymc@PgxBqvz0qRl#K$C{HtEZ$;_PDymy6-`7rMB{cS=<3Uu7CIa_s~4L$e2&7p821=<6QP3KDp?_@r?$MI&Jf9jyB|r0435C8kU9KPFc(f0W$fl>wMoOJC5N)h;l<t9@XAM3KWL>7;rdKsxZw4?hH{QE560(?lsMZ7k%#r`dR05CW@ol&1f%*f+G)sdD0yFx7^Y5dhpP7mJc5Ujam*tCiUK+0sAj4W1ElrO;*Tv$)pCHxV=M9T&##y=eZ-%f&W77;18Omoo~*bFz<Ck1Q_&K-BmRhZf5e%E6FrCf;~kPc#Mz;R-sIv;NcIoB$d?2CiO@#1@2}tl$w6pMjo0_X5Q?TAaajEaPCWmmu>ZgODf%FBS3i_dD5J6u5L*jyN_<?|Zw#VafC`A=Rmsys3~ecjZi`>8_v98Q)3iZ^tVKN4_Lrz~(Gz2!M#SnjNs2P-NbMz@!j@`J%_^3SLyp#ksTO|C9+bSD>sM1ZM5cmb8S}(2NqP-uzEQFO9BY^pxIsl$Vj)oG9#Xy=r@~)O3!-*iv_R8%RTJx;PTJ{?5C&?T)@Y$>F!={VNNjasNAr2$Xo;?$_mr@QRFVvH+8;Gs3@x;f&zGIon16(9(^KWQObGdoYGuTOuau{x}#le)XC+&U6<Nk1tEhKZsTtBy<>_=HP+aJ>t?87^O|hD*+AL%K}s;IBf{klL=;fQV**@!6Fo?+MW=&&WSVnXP1MZdi1w^V3Z;^Hsg&@JH+5NE<F_H{OHNy*=^hTZUmZn8_Z@HjL2;AVU4_Cm8<gfmkcrk94L~`m?ZHLOBE&t`ABdGvhI=nINwp@1QeO*<0jl0Lh|d0*wK{pOW`XkCZ1TPU7p1YY0z|eX7KBa6KIxa1^hn2of|D^m1l2=gFBS#PXhG$>ko6J6m0NAo+L5zPE7*XTbYw^*I~N#IQQwHkqTy#_?+`1z=wi1DO~N<byP9n8?@`8kt07CVsh_#-^Z`)1OsR(YK=_dZ8z}6&_mg51d2<^oa`$)2y|NHOwKoHkpl=C?41z*h#_cuSR)ib7txd0dnHx{9tv0vYz!Lg5O|LZtTB=;4zev~Crh4dGVer^KgAxF;mKDii}!0lZOG4H#wLyIStbg+a*{y!4i~uiqu|ZbkW_=*Dyb1S)$+v+BPJ%mMyqjz^Iv*9>Mz4@nx@wfjwenh$OJk61-nt=Zw(Deiode}<XMNZ;}^O}faV4KT1ya+K27Z5yeGp<BY>{|{|Y_%FZy`kJS7^1&b$Hv;5IeX#po<K_`ifSvlbXuB-__hSg60uQQgOf%RvmHWpQU@5i*97Y?0CL3WRepE<I2&K>rx>$udo75FPpgaI1|JGQL>iXwNWWYkT2F`lIv07)~9tJPc%j89+&k<F<i+RLi}U(lAgzoPOvUOZgg=WJ*bK4Jbw%!)qA%Snv|s<i{ZMZk7rcmkI=8xRihxP6qg<qC$U^+2GoS`~}nOMjZQMlhnjJN`H`=k6$$3v76q_LKi~AER)R^JZoV2fkVUU!4hSH8LdDR`+zWHea#0qJ0{LZHfdbzB4Ivtok!`;#cO0K1()klDY`3AvkMVKfhuJM1lwl6o$K|ygxuU{x@7@NzXNr%=xVd-Zi+)WB-8{?`v0qe1G}FDy*p{!xxuzULJ4!{iV`anF7Fb$J4BO!FIHOd!zNG5DVc!NL95p_6)Gs~Fzu?+fX7I-=KGoIyEC0;A}%#ubDN*|i4Or+?<ediCc+i9l7pvbOXDM-V)uVgF~1nQKo?`!!o@g}F{oEQS>j%OlyBJsxymxkT1=FrkZj{TDwOjo!Ko*wRoqxh{L`gUsBAKw)3tO<8Blra6p<4Zrq?!;>X{R;eB;FXiytPIU3&J4Hr6edAc4{ye0cvvIG$#RQXMIrvF<VAWL*+6F{Vd?eIH67n)i9g2^B^qy<(UVmVFqe(mBT^9wPc8*6~H$NcFk2d>%lB6&Iv&rdIH%qHZGk9K}RfB}@bpD=q9g$(DPdna7OFWSW_EU<<bND)OAJ$T;>5ntVSbRmf1W>hnOL!+<lKy`+#V5;IgPQld7{&)5mpq-VGeokNi#xZv$yz@0Upr891lG%}s?b!;6&JF^Wd$8~I%M!F@T7NMN91b`FCN3)-TNLk&?GSNW}lp3M_h{g|+`Z%$ZVWIo;hmc}VdbBo;j+ZOHzqp4?Bm^a4B?@3Z%zhNICy`P~g}ltHwaqc(rd}5Lc&a{e?>3$V-kDqs3|va4dM|K)ro3CFRC=VIf+M_1L4Z=UuV<XO?C3DirS1Xl?Z&JrO?^B&ay89N-ro>-IRjH{9>^#FJPJPfW&uZvSiqt8bk!YcFKReVoJHU=M{U_eOjve4k|!l&j^s0V8=}0`Ik>uvEhb~2oP59;dclqB_rdg<0>eUQQg_dx_N1x#n>(=uP19xiA6JQdd9oJ%DYI}zqcv;cAUF-WL%o9Vstez?KsnG1cR9s4R0MA6^A5er)w~(Ns_y4_95p)GbQnp6?H*F(+A&hFv2z_l^vgSn*LXCQc5vN8+G6oo6Cv=UBSuI7O+K@ib+n;l=l+IRe-wr{SS9S<w8}F)x!07<XsdcK<eI>HuV{sJ2=y6(p7)vIzd0pk$mvmZ=pRamB;$9jN~XD#nHD##4WfSnE%s8Tr5j#04W*)m&EQH3XjIyU7wQnW-6aiEu}n>_A88(*qR?|z#GuJmKzxn&&blU^LW>FzfqGiFAtK&LuAPQ`E97NQ2-?eJGL=;vH%_pq<nK)gN=(`kb(lR#k+AKmZ&Ghc?rrNcz?h9dws=^c;z=u|!1k@=WQi_V8;*!crYjE0Xt`5FR%6^&TiM4TdGKsN6`bHu2}pd-cm4F@b(W2tjP2qqO01VlKPj<Pv-lwo_y}j$O=fE=zlXvPh<7$<k*V&fQ(yB~g`Yp;LY=bvSDS^W@o;Vp?j<k&k3w0b?ksg{rg2e`%H<A|Wsq;<l{OJ25&SqiVJ-LjfDE(rf|I;Ze}vYYJVs$1MmC7PS0L@HVz3YExHXLtU>wEy<OkAw>tGj79z3Cy*v%HERRQQ_rzKd$+_U`$j_2hzf=@lwTzx4pnrc+(Gui$`-yJGTDX8=l0MnNk2~)pGEai&2v0NR1;`F{cyooB0IA9n*VUP@gMkJ{`Zy-{WCY(lZk1=VIbW>h>gzf&XgN4c}B5}dS$hm_-R{(72S#nr=b&gzuwgYzNQvo->VHjyo9x<=L=G=k>$eV>B1l$W`IRO%D0ir&J0DjKq4BU&ufx(ILrb@>d--qM6rdi!5{DEJv6V!_Lg{OtImQcvRNDt8n*-i^vt*RY$i@P9doPR>0ib?!Sa9nlIiBF_IB4(Uuny`MmTAML|gPRer>r#gle+firS_y!NKH68%K{8YWJ{=N;DDsI-md=Vr=|+Ui&;0Uv1DIe`>O^@rj98RXo&oy~${~KE0I+)kMJR`4Z~A6z74U^yGMnDtA4X*|*iD3o87M;6`8EL3Bu<j<KUmymFRnjtV#1T=2so0*KYyK_Roa^~vCP?LhFMsAzC0I88Vr3Jzi22q@Gg5ThdDY+v81R*i7jS+5P41z^2m#RFYrT~HN1HP9O6-Zo+0c~8RIMaAPpl_Yp^Ru7sp#eRZyV6ouFR06=1veQ_h1m>YRg|70tK4#NT=lKs`-6(grf3xkx+VL*L;W$4us>Ne3;WS7a$LJPuM&N5DL_x~b3MMF*<AdxHMKf(*E?f^uVokk(+;pmFX7${k>{3xC{)N{b>{gk_Ii_|-oGYq!5mLx<Dz<JH};&6ZgJTfyh331eV<UoOmcZC+(e3cOdgYsv;sm6<UEYLu}q<&F#*qv}crX_YmmtE5N)X|CRja$n4;)jumoY%u+b@}z=3NvNrbR=}iKSXnM3m@=vAP#H9Td|*$61~2c}(7edh*NE|hm^^VACT3z{t`J+8O``4!T&nCw<qp2<!l5_?MJz+>@BVI<atz%h2l6W4{NNyP9?EguS0}&L+AjsUCI5K?wdC-n@uP;7cF$DoU8`TE2~1?x<|=i_Bv*rt9bAChP!C{-GP8>AA7$RdZnK4^W0Ad>keJGCw(~1l$V&w(*rsSj{E>frp(vP-lce->q5Ug7Bp{p?wL0WR=>F&IS-7En5yrH?7GGE0+1)46N4?+yr#*|@k?3i%>NXR7YxNID72`Erv>2dK4<;f3XqHRDwW~r(R)j(5<izV%Bu>ZEiJqVJDn$6Ld+nWg4euD?VH6}(aEP<D+6&ZFOcZbUO8Nk;3wYjvKM`gQ5akN?xrUK3g(cw_fDf+du+qF}p0)cVsxvD|&?oJhW`i*DL@dc*8XAu1RQ`++P}(mr?BVl*5dXc9ZK_}P!yL`}SE>PwcsrAHL4UcDn-uC~C;-KA`%x5FUxJ-mv`abGHIj@MN@sfOY@2R_g9rK*KzAQ$G_jEjV4ew5Y$Y!A(W=b^@hNFSG4P2L{!E$+Fu8*Cr=keENQqzA^kz62l1PPdBuNej0J1tzo9==>1VQKMX1PO5qA}xym2BDBbI!go51OPvz*AW@CF41B%17lqSB_ycqPfDXun}az1QARh;PsfDRDK<W7p3LqCwmW$kyzK*ei&k=kB-?JTsF{uM2_W-oIXZ|1U1P=@FR{!a8Ld2A-XaYW0vsMk86u0{j1q$7oVMH!}gb2$c2ehLb^uL2KX(Tt?*`6h5+G6BZwo5rL;6g+4$mnS=W7wZzEaqhs!C#5$+G8tB0k-bE8P7JF8jpbn=6auMS-}EDb!zvv4QCjk{mYhC#+-8nyVWJ_HC9K}BLeL@5d-3I@RhH=HOyXPrp$TEMSA73G;I0vI;w&A4m#)#Ad)Ehu#+w*b7%f7!29HZdmG5b!H=jz{^C;C2YpdxvZ_&SpsH!Tp;BdVRJUTeRf?^2F#nkUogIH(URvR-?6C8PDme3}K-Q4Inon4zX@y!=SL$r~@*>W->WEtRN%mJo3OcPlU-f0i6{k@dlBFIR?#}*k6NXS>?9Y>Vq*Nx9NSW@n20fuW8bDV()pR?pC7tK?lKCMYE!Qo;LdHDc}^iYsEIDzT$e#(OZJ}k(tST;f?PC8feM64WE8B&cMs*nbq-E(NYCq9BZ_XJ^Ut9Xx+exo%?4Hx{4U(*fK<MMnQ}EtZ_f%r4+TW<1FAUm-jVA9S%6N;S9!xQxmof0yf-D*taVCUCKI(ZRO_U-iN-<`U<{YIy@1B+Mg7=;?B6J^)c3XiE`(Cym-vjiO<<^CS$?^!k*#(muSYJ-;UrjbiL~c=(@|HXAGu5Y_@e@?;v1Vw%iY6e25QB#CZmld{+W){)ukilzst=Qwm=?nrk5Xb8*77FbF&AE7Fu%M}DK9Z9e%=kYqkcafPXY=9vZNV02#du^CL!QCFg8v=ntQ8>pDUjwlUIc5PxjeoQ#*9DKpbgKz@uk$u#Fwai+fM0O&JpQI2jdM9&D=YRNjs}UH0OC$9m36=L*%ozbI77JG?`mMFO+b9YOb%j|UWhj_2H&s2{9Ck_V&+6xGg=PNZ{GOj@+yL}c@^7*gsz^a0%`Rn=VpQ?>3U6o#+_`Zs)n|L5M$p6GD!|ooM!(`*&7ZtpJ2QyDDwLnBAEQ?x>#I9EAxVBRZ$wsQL1mb#pc%QNJ#&{+?p#9T{=HpQ+&$*9G(92GY7P$1(_}m7cSX6Wn~s)~Sc$Rur^&b|idbtPTGt0~(AcGRG3SC+koc?4DwZe{yvol(8K~Nd37XEXJqaz@z*Cv;-CxVc5=91Xc)8AD)AoTl;fRvo!z0m@EW(8+nSNwWGOpIexpickt>(J{Cy<QOfFwTnr*xH`fxK=n%wJ^oj|`I8k~(N-SrNF{?8JaG@0AN^PV81Xv$kFl`c%6GAK?=Ob8n#Kll9TwB;#Kk!Gfel(>nm)1&s+1xFh-tB!yqlAIOKnV?KY`I2e{Rv{?gzNLc77Q&nQb!zK_j-{O`e;USF{ci9Pys|QCx;V?1!T8I^5X+a_&r^p}-APRuG1iYa&thRAriKAb<?!T(q1>vQBC!H#U0NjvjW%D1NV}C%uXotEjTbe=;Fex1*Zy3-*P!LFuw_;Pp4!EU|`zarbmvU4!jc(r0CV_Yl3?W@g4s=1|sEW>t3{Z{0q&$XfbcYc|Tm;;!NNN_O$x!TrX9g*|O3)>;cL#X08Bea`Ap&tR;3``YBuhpZpnnDMMctP1r5+<G-*08Iab-k0q;~TFCrM5m2x$p7MgMZS5cIiLX;{Pb;Oz*lMArJ*<77G^(#5N^=-GH_y*iMzUOh|Tfc!SXAleek!5zauR7FDHTZV*URjEvYl5R_}U*GdR*T<GfSa0t~mqTZ{oNF{0W~x)kGHhd3+?2saziS*nI7(TTWWPaMDB3B(E47=g+(ybT(t<u~4<9p1^S;k~DRwNBHeZ0PR}y>8ZDn=a<IA0qe`A^7;rF({ifDIQ!5(w0YYkHHyLBtC&-Mb8S%N$uJM1rJIBR;;Pla-rSC5aKGuFM)aM@bSQrD`w^v&|BxhCdV1{6q<@V_QK0PasbVL5T(n*e8n_qFSu!+SsJi~H>-p=l40%~*>0H*8Ri49}7EU@ui8{AyUxbqC+LFL%cs_1W;xqVyvIrWt%fh+N~!$8f9mhtbRssxh>8%r>SJ5)j<YJqkNSh8jyZ9}31X7ef?gK7Cx9j}#Fk`fyvP3nEL47g@D{Q+MyD<sGXg0awkYKm@o^lf}d2tbQKAtCBIlonc8#JIDBBlImm<Pth}abdl@-A2C(fRz3g`HZJ7Kr0k>RMrJG@*f9Dhe`7t;%|4vX#aqyxEIJzZw>-G$odl9+c67YPw3m-0?NA6UsU)04&<m*D({oNIQWzhpNLGnNt^YL;4wM>l0(Xe+Avw__jB;Z8m=hy7>pFqgTb4+;oi{NYn0FHxG_2PBhPrju&q;<JVllL?C^n4b==y?h(P7f;Lq=dz0+SxS6zQWEyvpiW!O(83TVB(pY>{)}EqzEdB<Di{XKAH;IxDX0i3|%@X)De^u23m?SvO-rJi_e|@Pkua6%|z;L0C~bi7v2oCrY^t&K;fv2>4iyVre2qy`dJ5O&@_0U=a+rq6nUObntGvi1{RDkD$jNw|Cbv0<-Kvkw%Cf&*Ob?C`lxz1!Lq6z*O`1!7{L0OG{Je#A<Hzd@TWM(qMl*IN7XWdQeqBJ3~xrM2lPS5xmOsf+pfZL@tKPn?j8I11WOaA3gtIR6ihndA~Cwbvh|LUDruFqQ{AGNfDnZvG}$qn@J9`DZ-;vf@**Eg2=070&FdkvC@b`4es<Je)d&b73$LF;r>LQ&Hr$os<?&)2((FB<AF%E<E45k2MTV^B%%zrX*vhOGW<%S12L!gc1nGB9>3p&e;Hv9YidR;UM2Xh0C>Or9T0iYDVZsGJxRagQ13*F@4m7tg+q^at?_2j#KARFE#}SYV7yR7svhc~0{!6SARJjunx_T{kW-6XQsU9D)De}}$5OG}sFu+hZG9>juQ4qXPYIl^>Z0X6<6)rI9WCp;%{NPi#2fp*3Yi7%^E|PI485FKg_xI}c&x$#uHc%%{IP51x!1ylH=I3}i`Q~qm|L%Cx$R`iO=%*AuRqLdDnpY)dtNenOA-NfK*hl+s)Us61U(8qQES{$YdB6EZ1gx0$(7)|3`Ig?e-}|)s61h9I#T){V?3HnVY(U1xoDNvkWJ5-LzP?7kax|??hA93NU=#YlTnq6iRYB*zGP)f+~&+=(GaY1#HwRn_3uBa_G$dF*jfIhG}~Hdl>T}FF#$JE=ombxMvfXoiGj$35@O|L<iF?|l*fkay87G5JghftB^KIrI{|{upP-!%8yoy3+<cjPCdW#1Hq`)g;Z@?G<~j>7P=4Nj=!cNFp?90mPjqx*a3Idd@i9ps*1cp~vLU!{aYjKnldR`+qR4bn@A_-KF5B~a7uR+0D8FnzM5e4WT3VAczr!oFnRda(X}lrOwJSDEucW%F8DmeQOT=x2JS8o>Zofjyz1~+Hp95<@<v-7%48K?)w1YcGoQwi<CyAv!vws}32gjb_kgcICg#RD$7UQZ1yrc2r4r1;!vGTzj(=4jDJeGYDQ9zq^GETJxiHpv_+)AnC_Z;w-ao)YQOxxY3gNqw#cCsde-j&*ZAJXd?qyZhCho5J_B7ye+2HOPzpj8v7XfS{`VEghbl+<u<$!QtqqbmC-;B<YZMv+4uNB$b9^^&8a*lgIJQd`ON6gxMO^t3%TI1vfLUCzj(^56z!2i$*y0xmltj;DFfFWf~G2ZU5~T8t~QK;L*4(o7ZIah0$)-r{%Z8Xjof%|9cqM>DuanoP6PriMK<5)DPl3`AvSH86exhce8R>22Fd6o=Vi#I97n3_f@KG=&Snwq=g;1Q2WV?oanOgM>@_oG=MTD9HNgHTup>;d$IFR$}qGj0uVUD#^aB5R}#7?JmOSb!_`qH#026pV)E%qg8%S&paIxAd#?3Q$H&n4K#y_Tq7G9V+j!$ja^PPC~!`KIHm$oXC6Wu!lGf0`ZqNq_qrIA7mt5B96&4J3S*^2$fLU37D<#r9dj8MUTQB6z8wzrEITB=#lO`KZCFcbmD(j@2P#%3sGBs9Gki*4IiRut3#jAB5XyU`Nk|6e-91`r#fW@-jq8#-t#RT`7TlO~;@4!hj+JTmuEoc8ps>2BMQ|F^9^=cgnRuiE3+ZqE{A6Sbh{v^k{-dP}22c#0(ecO!$XQFk2L#)BieMpCL5T<Xp{)n@W^4>d+K>bOEPoZmTfVb1(wcB-F;`bJ>s!qLSaGlgpkE)d;BnwQ|5B=w_5c+So&smthViWW=~mYoVDs+2u=z+K17DA(eBf=&mtcdZzwZ_f522JraN4v1W&PnAZpozCkN|28K^+>mk<b^Og>%{Dyw2X}nZ2o5@T6n!S<jzSC>k||f$?DR09A=oZOtHaRqw)SGEqNbS|qi1jeZ!b<iv?}JDqB3$J|K(G2zShn>JTVyKfO+YAGO{7OB4Vq%6mDXOeWzrR2#U)5-6AT6cgYVrh2bs!B?vi4?u^Lt1vjMK~-8@;%!IgZ;}c1?g#8ta&{v^x?4v8#CY4@|$+YvqiH<G$2SGjsJievzlWKgV@Qqyy-cWjsXJmW%kz8=gF&qiT!F=|E{@)!~w-Tt4wKC%-4hW+TY;(fiuO#jwd^4bW^#GJo$wdF#0Q^k(T2=b!!<qpkMQ0CPz(n#hCWu8*!k+!d`74N-EcT+Z)OU+)~*4%-L6;l4qB{?T{zH7TowI9;i4@9E#r-saJP4$}rVEO~*RDggR<9zVUr6bvP8t#v;(SFu282%N*myFowpli+ALlli>yij+|v2{`x+S=T^P~7}AOQZ(G1sEnK_G7H>UNu`M(mzTIkIBWc<f0iFttBR|ns5Rj^~8NYvIW=4n*S~-%d@5OW9x4rp7MIevp0}JGw!wdvC7$phRHV4-V)e2sN{<#{#0QKduJGJot;2O>L*6xKzzcF%LFqz@lIY_nA$Tn^6(R<V*peqSKeLttP>>QJ26Ey%#y|o{<(Iq`X^uscC2^`2Ajm#6CsBq5ksZBnxpcL51F}6FmTqH->BU|>JOdUw42IIB}z-Xm0EIG_+iwn}fAN-sQpn%?-!Z3B1W&;U5TyRg30u-I=My-rOE~f;RtembF$8Al-833d)%l){rb)*ZqtF&^QzB8vQfMYETJsuYD106C->2F8`AjIgCpUAFoq9!E#!_M7h8ww!M!W)xNueAf{SRw<)8AfiFz;msvIoSo*ZVTVyI@CF|vVJP$gMgL?MbQ5Z_unctzp!28tSLz7-ToR4)nS8mx1#56eNas^wiVYlMo-?>`b-kYy0=coRA)enDpO-^+SpRRJFo|R#T*~>t?9U}>)Y#_`o1rH2ZTxIS@UiS(V(`tZ-2>x7*E?j_Ok}t_OW^UH&Ki0#gl9yf`I-O|8j~+sogeqe`7Tg%VGl`r@^iU3~5jIng(Lq<8}e*qnTGrmmM{(fCr8+3Q42XE^)0^XGZr<=j6&qZiOq2AuI>kvs`O8xNRXSM{)GNR5O-YV_-N8larTdibThrKzQ?(LC2#*UB4Z!`tndhQnvlJ6l#1(-uvE18)N;`py$J%GAaH?Am7L;ToA7%i?FDDfuH>d<Rw7#pyXwYFR!GX9M<+6B(0lTbOT`K&g(84ZqWXr=|EXF@ONwXH2vx7TdYUj_1mJ%B_)io7BSSJbFx~VTOEdsN(>UkGy~*5vr_t$iQMSGqSd&gvi8wancv&z!Wnp$6XvX_JXz$$RmtGycS48eXv=aiDqqNUcAZo!>^ipj6?_BfE#JKD#rtp8`d|nPW^CiCCF_QCTnW@)+3#-?$CY-3&X@`*#JU3#wbB<ODF6&^C7I&ilpLL;MUK!DnB@-B0(&KiB)=twLW5e4aTI`aINqrnWg|jD#ek_{3T=AD^TuNvF>WJyu4@_qVSv!FqoZv_hiMs=ZqPJ9^fpJJh@@b_@F)_^KJLgN375=XQxjRW4NWHU^lw1@vJe{tEVWbE2|O8|;en(u5Ve_B^e)#l`v!GR>U*qA&Pf@f%e(K<BQ#ctSFMsU%kPqJ)o%o<>y<zsP~t)cWK}P&68VOl!F~KE_jl=J9D4(ds1eY=-N7!#%1u%#-%_s}?cHfOZc*XkDaY1G;|bxwGcLdv*HN0WFsXrZAj(51@CFq1ggD<%6~!e~^^QrCz&0?#@r^VkZ}2=4lG+rhvm5lFjJftIT_aGzuy;yd!bY7Gu~k1mIDCLO`{B)|Cug6U#UF8ckT)L)UXsc9^a2^jT0tuN?odF$AzuADxV%;gcBD8RdZmb>kb>NqD=O56??>i-+*HnzypHFhG;p$QyTG2-e?4t&?CHA^qE8@)|8a%A;1bRG{99z6h;#^*8iVQMP}n5$-UOj0kXU>H<PWMpicS;k4-kpc>&Kh%O-W=RC*Y|9A++7eAgbA;Qp>AL2+7BU6~rW6gYz0+o>xU6_Q^P^shD;+bY)O#JYaifKcg>ASQJe+O~NP7VZnza4D)WAXddit(z>Q7rxYc7Wgznoz{IpBgW5#eHC!@gfs%>^d~YRjD6LyI)EU5WelW+Ba)1qjn*Oe|C$`u!{U=RZ^Ct4iL-?q;D};z>qZ<;A>r_tL187?GX&&}zBJ%H#?q`X+{VZ6JrO|q@aW<bS)^10rh9}F&{)~4XRy0zcj6jYKNQ}lRm<%eY838F)KM3Rg;k!RY-9-=9^r)Zw^J|bY>zk0_g2Z<u0~(aXa=Sh~2kPf_d(?df2*w%I)QzsO82=Fz5CKLfuw3^c^hahH6(Yjyw4j4!-4RfY6@NSWay#NpsFd%BHrc)*Pv$P-c-y!AdmtZBtb){=$30^lb_yRZAQp??-!FcOH#Gq^f~li%Qv}JVBuYhnyDq2<%g-z6_u7q*cM1SUI%k(Ol?4D4s-M_sjWD@XiG`k+nvY;)Fky{2YsM(U%gXy0(I<ISV^gsbTI;B2bM<hfOy-KM6$n7CSY`&Nc>tofdL{@>RRfaXxe`JVWBvydm|!+a;o`q7_Z?q`2!X((dN>UH8F5%y3tqg{08+VII<@qaSgugCSRe%YZT%1c$50XNZ*qn`M`Pgm-oFoe%VidjXC9EPQJ|>P4n6ZV7v9kX=B!|T8!8+#oO4_%KL;E6YNUOHA5zMrTB-&>1NF_2P3SzM_f07FF)FOz6xxdHQO~?|le;0$?1;&3hQ>JX4cV<uX>>kTE*n1K@{hRj=eC*{o=@8-oe@zut8}7N*{V9zt(D`?VeV4Y%yR>MB1&<mO^`4lC;;Sp<d<Y|6n*C8Tf@wP7#Enxp?@~|2n4@fd>`Eu^&_+AHbu<jP`F-OH9$Ozs@F*(E|7Dyrd|>&cACYmL^SsyXZi)SAH2&(h0G#>Rx1*=5idrxXwc{2_PiCKypXL)QAhiH)M(Jx?E1&FrWZz6Y%PjoBWI!k3X;Tn_T_soCs#R&q*K_JpQ7uW5==Ex!;sTd3Fk$)9|Uy-BxHcqNJZ1#nQl@1?f}Q@n<;Q5-tp?&lpE4j>bJ76-UIeu4nqI$qFQwbfiRfKsH7GpcaYarmc=NVEZx3?66D9z0a&Pxt^a8kZKuE|p=yI9hru{goz1-qo}A)8BBS;yhXI>dr)Ro9vqpPS7Kj3$`e&|ooltZ#BP2wd?3ZJJN5k%{EEpYe_4P_VmCJxu#|h*FaUu~|?2v(QjTgWW&0|ZIP_#*op$T2dV4|Lup20Y@Jl3+#a={D|q6qnNG6|r@VEB-c0i6K`5gK$et!a?K`MeQr8g{yDDz8Wfl-1icyvVp|^_Q7_EnF(Vdb9Y5{xBA12k4=^Uo^It;euP&_HkJ~3p6bV<m-;sE^IF303<y0+)H|?G#n%`<f-T!PC_x6d@SOKjR3Mcz`cZUP(j%x=BajKGA_d9xCc68QXgc2Z<1I0TU$h~YBxqlYeLO>G2b{ECkN1IcxDO@rcu+=((EEE$2QI5s(tRjdM<z@V@*7!d6-~9yElO!%hUE<@r)jir8GY*T*I;@7-F7B^N>TmW(t%F=2+0<|LYCA?@sHj3T9G4bTPtlXM8}&3slww8VyocMIcK==>QA>Hb596g#j)IIDw#1?9l(>Kf%z^X-i^5JYG)l1t*vW(1G@dF&ZJn;!PiuDW#NBiu`h?y|sc=qYwhn5hAt)Wd%J2s~HTSNsw73xy+{w=rMKTM1~{Ok*=eST)X6a(^kg8b!4n>=8;>#kQJwA=R|RhESkvFhMia{d?{6FFY|QBhr2);f-oyxsC>D0I_BE^h5*KA8xM!3E`78)P+cv(4X59eQ!$pAtPB(8Z|-p~r9z=(ciMC*0WF(6f5n$S%4iZjH*>|ADJTEjsGBB}$g&Dix00QR5t$EQKn8k66$l)N97rNk9X*ARvBTAGg>l%^x{4i>dqnXGD#>A--^In_kWj^7nunQ96w}u-#WXMP*_9$9Dt2sFi3)R7ULMv@RO*jE`MB&!G!mKZLt7?0)uv*}CKbx(ak8ZkJ*nEH`EWi*%rA|_wFW{L2bDp(G|f7rT1q8RUHY%ah3THmv+`0Z{L~F28udRnB|=}H>~h80)y*c9+<yq3RIuzxG|~4k!YWN+UzvEwq}2a;oNJv+)5_O5Zc#mpA~vb8?@Fuda<h!g1Q;gB+~q0AP$FR#ajWNzd9D8U*m~R@<7_Y*tJYn0%ydR!iq4FzcwMb$K5bQ8#eBarS@rc3;z!QRW2uWhom=lTkCl@m9#|kiAR*CXyU|y072EUkL`ChqwVXOiU+%s9#B8<L|3oc(mCy&SMEZR`Fjyhh2P1Q_UeZZH!pX&sDo9xpY-A=-qz?@>?J`yPl^S9UVyS7KOq-Ds0xlZ~t52VPOcVQr1_7njC>B;|Cj3HZ!$OK?Vi(#~49aM7FL`7_i41OKL2@l!GodAB;LXE~IKe1ZgA)_i91ATW)U<0K7DaR`ABYMPsc9IV=5ejk1FyNXC=`$yic=LJ2uTLld30#Fb_*;TMM@PG1W6>QIf-i?6Hxk~c!0q|hs9wmu;5(fcIBi3Hl*vI?I5MSDhM-9>LGhriHJ~3Y)>nRBq9QlI<(K`Gjw=7Z^5E%w1`L5XkZ*7bS1B+AzFSL;StRRh7kuuAV38qFaZD@03;F$P=Ej&E-(fqNi#u8(DOX0*-K=JhH=p-l}w5V!W~3UWHw3jWF(OaYEg_-0P#R+5D^BYUGvZ+F4wHYNl-_}Y7sIn?E?ghT<8#BAp~MQa1iM*J`Uq?(L69Ptzj;$T^<k-kjEeagK?OP%Yay5(J&V6au>D0qNS8i(=>-fLa15o(wi+KNu;$o!HS}z(evmI=v8iLy9%F)gn$NtG!vQ3=H`Qe0e$4Er?HTqs)@Ony>y!@)i8);Hs_>gqoMSZ8g1$1Wg<OmF$xjYKx$?IAJ^P}O_mQc-6n#c>ax%~C(H(d*gk;pTIH2&zkL&R6IX6(Ya&hiAi@wQMB358AVRLnkB85-)+C$`$Rh*vu<DQy5rM!qJ+?$!-K?6GHYFrdBDBfiVH6&c_WXp$lNJ*@9?;s`$dKtOI~9eKkSRwa87CZu(7A07l}OOiTgo7<b9pWsGMB9y=RpZG(74b+0fu8w)3~+XXRwi)kq=7Zu|dOyi-a*q0S5&SJUt-^Y%>mYXejZ3xWEn`66}ESfH({WgIQ_;`(#8#h6EDUC^8y6Fr?<<k`j)17y+q3L4klsIGP7Zx=1oyNb3@&OuGs&T7)N|U005TwRxZ?`C6^xVnQ>KS+&LRgC<t%K+Pk$q(+f0uBFVUp{T$jJ1!)cwo<C(RU2vJQo5*C=-_cp#$lBz*HuUh!RJ{NFdT-Ku5iMmNiq;4ysr}ZAT$-OONk1b#eo9}o#L8@i)Mj^B(v@kk6qvX0}n<F@S%P9aLq|gM8vv?3<uaAY*1RTk2_Ceqev~`MFT;>hE_2l+K^!v&BXu`#>4`PCXuk=7FbMhBOY#XLqwpV0c;l+G&D)NLja{^An1X3kZ(1Xy)LD6P_OoU==ryBaTg7Z2|OmaNYFGKbb#iuC``&YmvNGDHwwp6g>4lfVW#8nJOLUe`u)uyd|XAlI+L=`*|;1`<6el1xZX1tm-A)Ft?0jvd}5if#Yy9DV(gQ7dqg}D0=jhT43ZZPW2jD4unur>@R8gt&8+NW#9hCXly^0=KQX)qI;O3?jNjSdl(K0VEH)@xDk>=v)8Yh{nOv-`YF)WfRi3KWG5_QWRhHSBk!6yLuFAs3o`sCXNc%_X5VD7;=;7G9fN`-S%-*a&D;1Tb@NY#g4oE1NAX8e48P=0-MeoN|%#)3W$N=+TUP^Qb873{;+YQ!v*|G3JNRuf%*;3q(D3hh+gKU{>Wh=N=b7Q7kd)+une4K~)QiS|w9CJ5QExqC^AaydB$5mw#I{VzNnpefAh>RN<+nJ$TCW{yvlSOGtZfxXU!i|k(7M8J4vgm61GEYw)PTw7yHOF;*7EA9u`b(KktffeCadPFedRbyKzOyfMyI*-!%?SJ6xj-$$hVL@#b<<FJX3y4QpU)Aq+g3Nx)JDbh_4?rwb@xKInxS)nV3o<73frG1()V!+g`5US!nllV6K%vpGxx&ZhzU@{$|#kozyqRLSWu+HG>F0iLKw``FcTB~%0j!$MP3+@Y-X-k7zq`&wX8A`NESp&^*|I5F#^L{5}x2hwa~bWV2;b2>d4+8a3E@M5-N0|Vur&Sm!N-tGTlNuG!QUF-YJ!CMux|Rk!u)QhM6Tg?nHAj#l*}2^TF>gErXr{nJ;xKTnUl7*(XwBhTdgk^5DTm9XhlL$-~)ZfDRqn1c^rk`ucTE_TN_!X+fs*J9J<Nm96G?SnAPeR<kXKyNm>EdnGb;AQg@iU(#aL>X-PiOGM6$dwf=9TE4ZL0iEB6rc|q%eeKJ>=e+dmN~OYuiV9b;R3Q#$s*`wLA6C6CEiPOud^jjOn!BryuN#FQd&ilB94aV><j|~6P^geeIb3o$<Zu`m7#L|8#BxB&%j(&6oy5?UtF!T_rh0coo@ZEr!fn6_I5M<WVFAQ~2skM4(4?dx@!>4iD78~{fOL#Z7TtLkB{C!USV#{UnsF+)y9Zh!xlqQ3$^bPO0ws+HLz)$mkj6?#gJPeFkd_Ha9IbKS0HJ-jvoNBO9#~)jG2$V0(8%V+2@y1C8Y$$0!=oE3Dj?W!Q3q%s$z)PGw<JLXi~G#LFmb_XBkkkk(%SY+eO4kaWe`YnA|jUz5Djm3AmqbE<1(_kfvD7E92jXuXUyk(T>sz4MP;0cEBAjLYh0S^`I+K>=31D}&^gyKY+QY0eztu1zFD93|I$s>MBVpZ>zxcS*}ML)RF>SYxOhEV%^LqZ7xSfZy6$qb-%nSz*4c8+)%1nA&3bvN{wF%qf5xBc?T!ArtJglRrefx2E9P>xnz=LCb803-MO1B;sK5T*x=Z)<F*_6U-`QsO=3;Nf=EX~!y)O07%ayPB%&5zpvEEO0?bLQ$)LzE6U(>T+6A>{V_cJ@S^B1?X?&A2M!6SnLhzMfyS9>`k#H9%3^<7-<+1MaFAOtOFZ2^W#8!#?&>F5Oa|Kj{*T<e(#2o)V0844~LI8ZE?Ndpj#O&Db>xJ<t_h)W+8D1b1@G?ZP+c~t7qTx3XvtyOr{*eGyZ9%vAOg9i>O7GSAFl&C^ccmNSOqNT#ZyclCpaDl>uq>`k+R#Q+=Z2^rUrEci3`m}l{t@Q|K5KRM30GS8@90XECF8tMc>laFh0B?i^_8|$yY7-Tb@1P7BQsy)}C?G)1Y7Ga7v|8)P*rhnEgaMHvv~?0-s4zn4w}g?_vKSJ?NT`~<Is=g|9@idKrnJtJ7tQlHkt7726w0KP<%7?XX3hrmFL~a^)2E{sl(-5#+Fa7Z3!juo_Z?7&2E|S^9m^U?;(OymBelDN{Pp;Hua+GQGxh{pn;a$XmtwBg6?rmTNXO1@R%gr$avLmHCdRBQcp&guy16!+DXJ<$yql6YBm$zy_>QdC{z`;Wab>=CKdQJ~b@4S*sY_uQX|L+BJj_P6q4_+C5i$J}PvG%ex*3BW!XTmUvXI3GbL$iHF#a4vZRT8Tp0s%D_=C^qIu#s0yI0&;9{u@s^Rr7??jK_&&Q$724N47!AtxXTk&FwG`1s}_AuTIq)`<$fayiRie)Y)7{&1w7nh%|CyV~zxmd}~AJ>7peoSKux29nXJJ?Z6poQbvlos#fELLg>*LK=rwt?plJQ`zFiA?rk?zR?`s!^hMaPBK%k>`q*nu*zE0qh^zUJ7QkOWxli`)l;!t#g;vFRhJVgUCnngFkDexPL;ea24V|$(_?h%Wy{6J%$l9j6&POlY7u=glrWBCqq2M?$PNSp!rtwzT>Z06y1u{RAUp22>n>i=R-9db8Tz!cmwB80f3lT+yd*|n#>vc4HJm9P#?#YRv-|aC13fo0(>52@6=q&|yiLd~+Xto*dsL~2D8Vit^X|ee`YQM0Iwv!)>pscB5E=LEKcvP-XNR&|cP*zvrW>i7ac!fqIn-l!NR@^Ml?J6Dodpjz2%2Dm1?X%)Ik!jpi;F9Z*W7%~7k6=@WnAlM7>)==!;6;zAyUC%3nx+{twVem^BDVkWgxaH2FCL*tKw<eM@`Slu--!Yeg1S7SVTOK96$nrM8X3WNku}$S@7m&VHYhtG-+>D<L73kMrz55)K14#*6)mRw*t#o{93g2JfBZojKClgC1hqih3?ZtbwGF@ao9kQM$>X-+-k|~G$0Ty(1Ha62yH=YmZo$+N4sCq>)luXq=G`(XiYw1ZuyLm;bgT|sHG!k){CN(joz{rX12g$xlS;J$jS)`gg^6V-BOcDEGLyn9~oMrryQ@my=RZ|W_o@6GK-&>oH%90m`XJ>kN0>vQ)s-VlqevAsYFVK5*pHdojw^$w%l_m?u~0#qWSHopQ&p1c^6CTFwSZ#MTV25ui98??cC5z*)6E<ggJL}qRVqFOS!ySoH|ZQ%{uDjqfL`?+XAZG6h#tHkSXnL66i)zS~Oy|iZ>UZW{{LuN=!VLZA66>_O58<a9m<ntyGduB;xgsdMD2)TzLyetd$-aiJnC~v8?WA$tsvrd_`=c5v46rcf@ond{r>}oiO$uMUxGErI6z4qwzGymU4gUFFwtBOmj7uGhg2OO`gx3k47&(q^y%6^r`>b+0L(V8MhW0A;vJXU*Y57IvA=;>?_Qb!$brm<B~Lwp>5bQ6B!iDo%Fp<BPlhazpS#%mbaO|J7?}UpgeF;VTpj^zySvlL>5bg2qHwVNT4{75FtVX2n{F=z(4~MNo1MepaCU9Q~(Gdm^`pF5JiX@h;Yy#f&x5n5J3_-m>{7r!GVMb5d})r078TVSSSvnO7wulBH=7>fd>vAM1TN-$paLL0~Q4VMG}CBNa7#@NhGmISjK9Z|7Z7J#@?>;I+)eUj=3w^m$fo;E{K1q{)_jG{L9`ekydwdh8FQjNWz}oK(^&W%Mlq*6W#rll|`(Q*$`%EMVl8suei>ss-Ck$hj!~JjPW|0<AzLr`c>~f`CQI?U0)!?beP1Yfi_!+T3+w9Xu8t~-IAoV8kA=T+Y#<kl@d*Z!S=L?hT;4qG#t!DQcMxQ;yg!It6%Z*VrKr_2U^P1D+L6ndWA~^Vk)taxv^)$&@e2Jz&N_7I!V{YMD^svq%dP<-L=m$TGbM^4E5QGu1aKZG(JO8q+C6jV1=%NQYU|EYac8zT_}tPRXV&r5s(xU&qoIYBI1CET&T^a$W7D0xM&=ZM<nD4Q5%lK3Av}iSRco|Do=53SEwcAR*xS(=2{l>lVvY%MZb9=aH9U|B3|N3)(SHQnCCGOPb?p?6>XgVvPCF^lCA6aRXznhnVxDiX5`7t5flgvaEZ;!$Sfc8*s9H3c&rtg-l~5+k5{y-Q}LnX+CDrVi}~X)*P%Qc4vvJ4llZ(cM_tv95QQUFeq_pQIiKri6GtQAa2yBJFesHQ+_*alCRI?_Iv2*4Gl{-pH!h*l#D}GRgvg@B-UuYlk^@BWMQUzdXTn@<$^Qyfnwr%_EFd-)r1y7rsejL%?|QtFh2}PQL0VACenWiHCGD;J-_J&0T#G4Ok_ie#Zcl8om?qyZ)T?2opPhDR#Vw3AYn9lrWcmCMGG%`7RafCE;$1SXq|Z{W_iA_UZzhblT0Hj1o%iUO+N!RTTpW+;(48OSSas}3edTzVmzPon$I-GW1CBe5#Fk?{^TbEwxokHiVUFp{k7?0=G1d^pOHeT>a(L8nm4WhMr{qmSq+i5izxUqSu1ql@(v>OO*0jths9Ql2L1-Y6fPRT>L}84t7xL#}&&M)G21-PEU*}$z_A%-8CW4`ZkEPDU*YtHv%*C3x=X{SEoZp8RH9#6B6RlJbPnkRV_OktUWf=~3V}^1rtNR6`-#hmG(mi66q-5wMHyeBTxda)Og$?l>36Q{%01HO~CU7Lc0Y?HhT4pWkxXRhTr-_hC4g&txI|<cch{gpLn6x1Q2IP&al~lZ3l}1WiD$iI?7+ZF^71h_5*H*Gy0*s^iG$=ujLyEYfN#yE&RdxSo;$x#lI@dkq>`ULI9X4>WE$qF>bUDLen2{QvOUv1xn4Egq=&Dh`*&B}HgPW|KwJMTwn_smLEs?fSmjxN^)C(+{Q{oc&$&?)7oy^nowRtV5!`U|!3Kb7X9B4oyc>n<f5hyf(V5#6h0|^rYI6#p|3J`$-DiR`yB1j|=1=of1OqmlZDxTMmTiFK=9*|T#Da^tc!hG77Qlj@$&Ffz1mvbMpJC_UljPgA>KYM+`7u-!p_OScsKkJEeLdCn-kv2IWZB~n-$qA@?2q}8@!s}Fg4;~;`tB3Cyv9)h+_fs3aV9b*Wq(Fia<^9*FViIvfs}~N2<a^mBc8R%%RYaFAVI0l}*~P_mIGaz0lUjnIg1&L~!H$;LXrHjWY?=M7XCY(TRJJ6F*xD75Ql8SwxT8x%z3#_$P0H)<?WEK7m{+t;&#{>*<EQ_7w5Z<MNQ*JbPLP6~5hMnXSR%;-$l9UR5VGb4Vrie(#X<gkcFFlH>bT(dRE<AKcW&x0zuv`WR;*TYlB_pM{_Y4@F4f>vOoMrPDHXXib+INZ)4<_zpV8TzzTY7}AfAvG@)N8yUoy_oSgR4GQfX((M%&6-S;P+en;C>WO}et>5XSz$Lh;LH%PZ86IcZAjD@_TA)q@a+uB&Gz?yp|y3O%Y!9#u|42EqYh*0XU-*^06}h1?&dfFKP`i7RL-sNgV(afA%heluYoefP&+^i-xRH6itnxMGz9LL4vwwKJ&1HF{df2mk^C5G12O02msRiR2N1I35rLHSQbaAqo~tPvo;WEuM*x5ORhBgA5P|fB+Bx00C0gYnDNEy?8|(XGgLr0tNn$9l?~xn9fztC~p1{uZloYApL&V+?rCq2=RQ-{7u~Hdsvspkbg|l2U<9Pbv0byX{gyvyDIn=lD%im$0FQw+p%f4*8bc%5C%h$iaeUDU?TG)8~bll*X@dlS?rP_={P_ax1C#-P_qY%rKGZyoEff?+6(ezk_Q!106e(Jc7g~rDig9)Ql7_+62aX~JHToSBx2*@=QgVRqF@mSLQwuyuWXzYuuF8IN=wQMdOZSR{mfe#?eLeyR13?UBqq}@yguO|{3Wd<L3VQbP_q53RQge>C-XrYje&wOmLun~GS)b*J0r~~hZhOaFG{d=GfnfMOjypO8Vy^RaU{_~8j2l*b752vnxeBWvZ)8Md=GeD-I7e`ETm8yA3Bt_@NgWIAjNF0uzc{3t~r_!owT2drT@s+I7ZFL0bC&JE>ekBXNX;eEK1-#DYn~MS{e5VtPXgPh5n#eBlHStX3QzOK`Zy3XRSN0tw}-Yx4z?P{EMqzd3s?Vg9pnD(`8Q)^KpJT-YC3R7;u+W^Tf?0BAig#+Rz5AGwYC5V%y?<`exRL*yQY^bDMQl*U6aqa!0C#HNQH4>{@VIeo1yPLZx6Bood<bVpjlDe-3V`?J0ocxlQm}yItL3CNc9HdsL5}#<TL(aWvVM*%7nuMYRVUj1693u(mbFk?x`H6#P#JGSyNaZzYg0MbbOVDOQ%*M+4@xsw3~xiatWazt;r)iwmTiTIWZ&*{tb)`bCu&C*cpzq!eou(9hWl3OHW;p|MVf#$0X_ObpQCqi0Y-6Qamy^oz8H2a||O(1P@eC5{CsZQBZ|LiN&>qXVY9-mh?YMzx(McbyU^uk1z=SEARWnFL2@BS*}E4Tvcob)6FT;p<bJxs9B`olp73RiA4>0x<g{g7uOzY(S_Hp)yLhJ6wgOQHWr%I1pjK?j9q$AmGuMEN*QuV-PIaYX*Y5{9~~(ve-H=q8plsCuyvwWDcJzDn7q_Jm^-gxiclI$o#$FA3A6Kw#n$47_37d_+`sw43k(zFTJ+4S>D_YsuWMZ8AhU1-G2VDqI+pFCTU&SDC(3Tw0Se-X6gyS@*Y@%8z|VCW-9L}pk#q>K|CELCLq@AV`31|JkCmGFgJ3kKgr;T`gGLrfh`_-UR?c+cP<D|47&oYe=gTxIPuHahmRSGh`g+Yu&3+&KLpu(rIaT4)gI}JhyEr+L6&>{*d6i!vypnaX6PbWiBlvT^(7yz3#~+NKO$*1i6LBpexGQ@2kmQgv*QNHHkJ{(eUD1!RW9UD<psI%o#%YNZv$|P^#o;X>R6k%F}8eE-$&~@n-$UO4P%U{qPiy6>;7P(!8(-THAfY9NaSw#CJ)84Vb#DLZ%qdhjcL4xTCL&z>=f=XoSa#U&Kzhgao~0Q{{td>Wi&*v0HS%1-1p6!Z~1tC_x4q!?r!W>+SRkfaF{l|#-<b$UmVjV_Nte7?@gCsh#`u+m8Pg~Er;i(AIouV`bRCT)C~e}f9pbMp`S6S@aG#~zD`{F$s!Q+%iid7TA_G9Sm13=_1W)<>b*<k#JptMbuBPqg8(E;Y$+Et1PRoGJ_U@^J6yQr2as<juH&IAf(@#C!kmuzfMv5PPbgMhb-B63T)R`@9U1&6aC`1xnq=;t6<kxI^lKz4Tg&mFow=_@$3YVl98jeE^N#TTi*X{9;T1A0)CUt5^ou=qhbc(^p!B4s7!(3GLi?aeCx7Q;n>r6dc%Uu7*n&IVi{gCnsh9ug=Coooz3FOqxF1do1VB;k8$=8=m52ci41rv3bzVKtFDqqWuY$;PVG!va=Ss^i4%K9ua9_gKwmD4d$ZQv2p;`>AK9w(L51?l<Q#sbCA{u%$fqv^2Y<AGoX?_e<3ohk6a01d$%ZzoKD?VcO9qAt9JEFJ~3A4*xS<MC)SsG1&+d>6`cdepvQ6tO+LJG72sSNo?c=d1uz#5z~f4v4Re6G;ES0&>Q9XhCqk!h2|bn8wvu6ZKTEsC!#xW$+Fgt%$Xnw1W7$ub*oS$RKp`#4t`;QE3UYk>Ri7m~_}U|JZcsyx<}VI##q7GQ8rEwgi~cb#)|Iw!SeL?W|Z@xAP6u$=X;L`K3bh8Zo<dv%I;B(;UwY1pJW&;!#mWon%Rl4D=DUJIcUbM6gR1scnFg~mRE{Tk_vyrBxsBntFmZ83n!X(>Jd_}9Zq;4KbHktC8J-`WAyO)d+T2cTV*0NC)!+Ru>wZnrjxdrY-rwYcN+bKZ#o`vBth<pP(T{5tin7VIf}l?6Eopb>FuWc;{c+&h0#CRUJH8yhxRY8AVyXvefzIG3YMr;=@`kxUE<XI5SBs2_2Plg1Guf-FmZKykSITnBLt|NJ<de_%Py->QRlKR2k-(6b63g#zc&r8SpR7)JYC$ZY=;^2hO(+NX@rWO11C5%Oc4a_}2noQWTMw@f%%cuL2O>;D%7Gr3kYKCWQ@^b@BegN(E9xW+3z-v9}9QHBf>BN6-FJnZU#d?|oFq%fU+;G7gTqq38zC6$1J;KSpIwczT;fA(TZgLQ$iy=0O`Cmw>`v&^?}T#1C&8Lf1N?J+8AF(Fxb5c4Dj+;B2OhjFKT)%hpI)tj+$Xos;rUPqMU>#-0Vff0wT0!HjNs2<W4mie#i8a5Ag^i<#=?6+L!#yJ@YY%G77l%6YO1VmJ;=7wn1M|Gmm0K~V7f1wk`XyqDhy+oxVLOlSnkyHHIl3swS&}~}iRXY^cDz%Egwe;76C|Nnz%G0KQu2412SXo!;H`ElmKH$wLEVUVfVPbg6h7pX>d8nSB7oj=#FTe-25*0Y?Qkk?t@+tT2sBEg^d87w|{=E~g8~d|Qufh@^+#Vi?L`@2+k#I7sImil>Jiy>r%<+X@#&%$={#o`A0>)g-mY{KtUG70YfX2sJ*?nWlifQ)V20EQgk5AEm6h-CloFq^h27KvuK*m!N48`i{lUyfg(lW>autl*%c`eFeD4?5Gb~Z;t0bz&b{Mkly$Uc?HUL5sIbXTb(Bi$JvP5iOMaF02V${KV&yV0u%9foK7!l<RS&%TU+b^1&c^W4JuDWmsLH&zpsr5neAstjWHa>DtT52NdJxs*j=pcvitqi!D@3fI6ET$45w22)j$?m6cK68#4LXpAA^dKj44BVa=d^4HlB3(YXrUjW!+b!uHtae(U!@vte2RkyJ6dbzUSN>Ermd*L&Ta*&QyoeIHKwR}wB>zSsYnjcE~A=@FWIHvq@E_>T#pfH`+Iu})li7c^|RyO0M3MI6rH~QzC*!dsn1If>xLxps}e@E&Y-zQv0JmqDqBY;y7z`xHF(8vI>w}M2C6`92zEHFn&x93bQX$F`yL47B2Zs;|-6uV<qnvlCcCYY(sGhQ~OyXq@apI_*Y=<a+J-o>4^3{;uCf9bRciC_+76p_7MZuLO9CN20@AZM(HCTP3B2KdDjY)8S4ONa$Fv*Q&hkDiEjzQ?E<^0~kydYtB&cAAqtgTuJ@p~r_#ZX2g_`9P9{R?e$gSrZds*{$3q)9DcKTY7o^2glNvG2<jCL#$^Z!6h-HHnr5nlY>lEd<Uy~JGrw}UxC^0rrdRJ)`93*MskiE5To-{dU5~!3E2a@<|SxUJCG4b`=B{X)@eBi+)bo5u7ZS(z+NKV_2^OzRO38(-mia5e0UJaoBB0fD6kP!(kvQWAaS21Q9JUQYq}I`D2;8EON}^pNklIJSX7<lFVP<gE{$aBBTb9i`C@k!eyU&R;AS@+=o3P&>!uTPF_$nsSvz7+b(I;r2yl84YyTkm1Pu1h=<Ko+W!BCqeG&M;LzKJFotN`of$U@b3oGBcgu?jzApGcIDR%_;P&n9|CP+zunLH`?Hb^V8SN|Mt|N3b;6&y^I)+3tGAh<DNMF#H&;7xnF_G!YGARs&-yW3eQHS(KE(JRA7L~baXb3U;b?(8O%ta=I>BPH38=qj@5lfq0-sxgaUoP3sCHTA9XfgMngtplKO(q}xC9P-LXXxh{Q%`#+MqE-w8Z+Hz^#|ue$rxaa04XRe)=Q+6bYW>mCvxJG<c?G~DZsV#l5*c7&T{4G9XbIoh_1?wKFKKWj2420!f<gnV2DltIRmI!{7;cE6`L7KSiwN0q4Z^<$QCzgu_TD+55abaYX@OVZ_QDk*`eeT8*#xdC*Q8}U7-5bP3zWe^rMZ7)<j%$5-LX#*V4vAKg}|Wx(up6VS^yY?CzRhz06fe`D%u@}PHMSshpz{V$_d%~E^K_N_g~})#j@p;UdTG{i3)rJ?VI{=9Je2h;LB~BF5tV`dUX&)_7Z-|Ager8rI#Kg#m<B9cIX-eZP1NLCG%r3$(%t>Aont!R$~`kgiHYza{d`2X`~v^s^@S9?iNRob-8-PEc0}g5zPT<T_}mq7`P0l&q>=9c(-d|u?W7KJ8^!FG41js%7`zr$oO<Kya5#k=?d4t=oj6W|3a9zzhNC&v1KjdiBJMO=@uvYhFS@xUs;GZY}+6LhZh2Yg>xb?R~frCV=j&zzxa^s7zw0ij?ZZeGIpvSY;M<BgUColsTv{_AboL2^UqM4(H0!HD0p9^5pG!mL?utwz#K#Aq?ey6qzfpp;8M{ju|pfQy;&j93&POw`N59?B5cK#)WD9MMN2a5*Ul=L+F7<5Gho&td`EmIRW3rJgm<%IlIRl{<73!}3ItUd&5gB*3*?`zQ=Lm4sz^WZZV^C6c+&QFv3Ge52ms6WcJ2)3*wP)vi6&I*Es!0zz^sSvuf_cu^=!uIw5tPf00q?HfB^ewIOM?u@?N?nG(=W;2W!$3eP**(X=0HkWGX$zcr-Z8K?a5;)P3a>-+(=x1oADwArW&Ou!eqK^*s4wl1>*5;~g-0?e#}u`&?!QAeVIaikM=T3X53ZwPk2bAKc&17S{+Rl-}xvkj-ynw}UGG^e6M~+d03+f=~gx{hGW*y@8AeDkugbtBW2n;Gi0)q1D6<1uVEUs|v`Wn@AhFvBn9eGlf;FZsJ={(W=-xC(X2f1VdEyxK)iXBVI3u#Oxqs*SJrP)ubQA9kV6qPJ3dnq1sS0<a=2{(Py;z2lj*Qt*H@;?Er?K$8K-tdYLV^b&E;N#dAX$!+Ai#CUWGFU03TcZ1DN#!Z?=6DzeaW!Up<Cz!RZN>QbEJd*bMEDkUKeI4GAjON<Avg2}7*B^RT|B1_t%VU3C-b?OgN@@;sS;E!J~n?iO5*u2e>zBCmY=RLG%^On6FDx_@8X_oNkx_#!{a8)po?u1@!n_-H1U6)d|^3%CN$3x3@8a2oO;+lW!_ffdGX2os9iD1%B9Qq^wMN0(!#4v&_$g!`Xp1yye0w6=|6D)&VT6*)r)Y**uqH5Z3c4#EFi`h(P*m~fXwX84!S+(6mllD9Mn_7W|7r|76-5R+<)6A)(VklDJO1=vKq*)IsLKYaB?9^94j3b?3z6L++%2r6V6((t8k0l1x?Va?4%?PLF;71u&>c7~P`?@PPQTchzI6qB`u)*Ao-O|)$Jn<iMu_~e+h$q8tC?;_W`-PHiyR^c|>AbK<3Md5rB9&=2VPsWqH}sti{Ct#Vt@eE(8)w%K{=-6dGq!%6kC0VJx5C;yY0w2DT5FjXTTuo<pRv4148Ley-|9gNQyv^cfV3KWdy*j-S}fa3L?T;Hi^C@FlxB!l6HbpL!YknVD%1{WGs`QLMBYK9l!Ua}{pn~|4t2xl((gsu)IJ$tc&P}kDY3!wD(?39b{RMz%e(gD*u>HJ-)bGEmg+}~YwAFjg<43_g{&qMN&aClV)OIM(UK*ujCI#ECDQyABxXzZkCPF6g0ocm_&+4L5n$hfi||<y{{(rUmS$|wnu$I=te{$9(jHMIbL6E19n<zxGcUQ#jLsW%IdTU%eTF!I_E#J_0ShfT3)baiL!7uZc%ng2r4kqs`c)!J=<*<mgkoO!coF)LUuOjULNFrC^VdY5r;Er!S3x$G9}Q&=sxIF@6;Y_UbhXEtP5FF_8%5KVfPE;JL@u^wY6c)ELM2Ds?gA4B<l)1!0wzKIMM9BV$cd9ea_YD6Q+iCYOHEfpdMUQtSPgf=ptDvF&kZT8htYu~Xq>vID7QX9vVzxO-vYyC6>PNXL5BP>2C^2GS{##U>P`06EOd9CxG?M;(AeL4zm$TduR8=??*D7^`Fx`iVfSwxmo&}>Sh(sirMj+WxnzZQE9napwqm`AUqdi(2m}GpXBL2S*%)`CnEZ+K*LRQ$Gw_4vA901{RaP9-Sq>ULW@=V#5Z^8jKP-2wB^nN6#grP(ssPvsy&BU6StY0w0dBNdN3;bzscj^#7^l`%Ep^WhIFGLgq?CkotIzbp_O&ad=@!mj(Q8#PP~itQ-1)VGXLZd2O~tx}IdVAHs`LvYQHE**(vj^q{3A4@h?G%QD4IZ}Eqk&s8zplz8!W~-NKs^*GBW9L05c@(ZJ$s8hnNnt3%P7el+(q4oILmp#bjmj-W$Tyc-~8&3}XOB?~OjM!aaM5VIeBwj7)6E8L{^1=0S+DvW;1nWC3}?D_1t%5JEsX3OiDJKBIfE(ystd<y_t7OGfFvIr4W6m*;kO2iY4(C~W;ufso~m=njl4`h`pW=#wRZqjoXJm`f2BrS5P$^^h6i`O?1O4s5AX5`+hexl;b9=SPNHFHhGh9t#{eZ}dQQ5OgC%9)W}ScsBWg%x{yTfsqvSb6O|zS;nhiB+us$o4M}?(;y8NTBJU1WALs7eog&)O?j?qM{^TwRMtBq5z#(Dg%t-V^zIIa>T6ie_u_K^ov$CIFdq`V(FHN)9fc4bRI8pk;LG^e-65H7;AA>{*62bR7|j+NB&4+mtV|~w_}hZg*7vO@a2jqc3};j?`DRE#@XMe9`pfHvQb68Pylq(ya{V}6Z0tB~p+QwMty{h^Y&PE8Y(@%4ctY^CV8>{qLDe_mHBGNNX?i_Db{pb!ZN&ZrsCqgWoh}DL-wxBG0Yh<1C;x~)rvWV>TL<P)n!RU6ED&MzVk81AwY=DfD8gko?D==&!r%q@BV%m~bt<3m5V$&RB?3Xw-M<2Gg4@JHl^BmkUL$ON#c3Yd_|xlf_Qg1~VHn3rq`$7`SxDI%8d|-v27*cIiV;=i9b-SEDwk#+dJz14CoM-kdJJy3JD}trH|BAJvpE<H^TI$!1^4KQc)oIa?k?sDAp7s~6p`zO;?D{4=LMk9^Mx5C>_pSc0Ak!tBX26a;e*yRP7ju7O*yx%P=(DU*TTzPmQ({q@{rizdr+ei@nd;dd7J~;*T{7gAdNo2SDBR)4X}F82{uyP!n)0X)N}q$4G?3Y;fPBC&IrT*yMGhD;D&vheY7>wBAjq;GtUhKT{%_uJ8hBo2-PEcNnchpr4|x|VCJcyX(>9<C)F@@0IE}o%pAHla|f3A^BxYJRizrona7J1(@`3X1#3NC-_~FD{0iw$gNOjcXdCLSwjl1`=w_Ou$zm%BKhb((3A#|sKPPIGu`s@(Pob=L2}}?PqHfAVi8jxDoyzT(&`I`R;|aLWP{YWCfKpQscSxEuW+I!^b_Glv<miILWjC@h^tsIP<#VCe7%+xxs$>^f%-r0_Eb1Q10wJ=0$2|-g=usUhcD=cMMkd7Mfw#q8*FDR69!<-JPd!*{#_c%sy5Ec1Ha*Q&L*Zs(O!s?P`k1{mIb6e#5R<x|`52(Y#F3n&lfbQRyc!EVg*gymoulj`nbf7R-BW!>#7*-)9<(<xQ~)ARsgB%{M*{Ayjo(A+du1%zF@yqE>EJ58su?kpKOi_;GNz~GeFJoIgt4gE->pIO%;?ClmEO3Nk~HORGf?EbGq4{5R}k+(IaOu@<|u_O^s1NgouWqSS8guJ7_eKehAZFh-8MSuqx3@=(rSWCAn3CntJNV!YDmCVL2kcvvxjqOe41zu%I85w(^Nh0t%8v=Vu7^^*?^&G!q!`uZ~<f0ka!e^aQD*}!fT|*9yNgGZAn?brs8C1DXa5Z0z;;c73hSWe+C06m9(hMKZ^Vy^_W#Qe%@Jt9SmnFM3?u%WXkJ$yCfS=2i$W-uwRe@^q^XWZKQyz0Co=eTyUA|xr&tTME1gUN2}#}1~IVRvmk+#>%&KG!x>$0Nt2r0IQa!`ehgvsc5tXIg)|(9(aXAuBaN)*X1OsFz$-L_pI!FoduIp0BY4<2&VcTZ<FFCI2-okr-lW^c*kj2E>Je&S`^X%I%G<RTBe%|+tPmHF=7bZx5hY@Qs_TEJiRyz4Uah&Xk4)W26Z6wMw3$`t3ddCnEe2P{rZg`$KqvyQ+XSLgklC{9n0+RDd;$yG#laAkEv3wC8g_!PwU=6<Tx@BHLW{<9g$CbMAUZl99OkRH9Wt?4kS*s5DLQh^A0T;ghq!25%c*-n0!uls6yJ1=OnXH^k}=CPvtUd(0K!Wg()ERt{eHr~`;i0^tJ;tjE!M4}v0wzyn|`v4UPIAghv>Z;va6Fm99Yn&l5u=cgB$9r1y*(%emBnhTPK?pSzyi^fZp2bxYSo_kT0D}CYeZ3x~@9Ayh(-%a2rLt)BU`5?IZFV8HE08k9rK2$HCs0m+iWxP(ugla{ozuetj8BV@76lfphARU;z9}N-!*9cbyXzdnHu>04AZyR&5#I%wIgJI6Xta?Bh#l6ce)*rTk;zhDPx7p&sNie*2~B_v^F&3gnZ2LR#L8<5zMm8a)!X@420DmeLO+Vrwmlml&KM_ZC%ygGEEBJk8Bgi0&p9r4Se%$P5%w4Q4+p7bTZS?9?vH1-o$`FC-->O|*<~$ir4}h~1#C<fx$a)`_Z0Q3>6BfF3YSIr<is)`<DrKy42me+-EPfPZjz)L20N`{n*`@=p1p%{=7pk-)ctU1y1~8gMvW$rYxzm@5_>@oqntt#k?1D4*m{G5U!dcMx^)-;oP&)I)nggCA-FAdgLmvU(3pL+i>ck+MFlzJ++vkK>4g^R*v<P?hk4HD_5uCxkw-TtCR!JQCXj;xqlm{}HAz!jU{JdotM=xO{pn6q#nF0^3FKAMkEl3WmL^Ye@G10LkW@mCunxfZKB#)YUE2C~}<-fr>@98nc29hN%ymHB=^Iv6jkZ<dWfv4nw~QQ$`mfg%*e2v$xz(HT*$i4i*kY<^T1=($_{`E?R%Lvv!VUr??7!U+Ie%P?O%#$w>gj>uze|EF4;9o>2Q|o*`KNMHNso3Z;-Ix%zCWD|P;YmkX-hA3>3-j?s`dg+{NJi9?Wzin@s``+!m+l1Wf$vDzbF{x)pew8j1qBB^DV1{p{g9)*4^wX9u43Ir}s$Aol!14JSSernB#MeK3;2@86tMW=)5Fr_n2rD-rp<OG#hOJNn!KWj;|RLkqAeD!zE*W|8Hxdh4ojvk}-L`b+nFF?C3z4@-nzH09J`Ex9Di*0lFyxGV987PKb;T7JVEz<vorm#a2NLw;Q4~qJO!yIs^UHxC%Qk43_-kihmTmq@qYMcXiGJ-E^k0o(D5QbME@FOn=af)l8u!WloXsAzu?#l*u*x8z}negLEcyq^Z-N0aw;`0!lf5zHbz~BYcf>0loAW!fw!5U11GBJnB&5;=R7Hr?K1*++t#i(UEis6<nGI`K$;(O+?5ju!Xd4`6A=-(vTN!!4w7kaCtB2{RFTh;~G1)fwl_?a_oq&|ZsyLCQ)6m$o?OwbH%5yOEZv}Vn!9h1`97wMhzWz^2NH=mvv5uMH3keh*9z=sGrLZ|2nnrJ2sSdTLWa<ypuyV0XZF9Kvh9?WH8P-^vUo*%0*&zt^F6nQ(nBf{alE3Z@r>(%n*+=J}3oPNb~yvby>b^5i0aH|E`tSobgOUnE6d3h0R{{tw0qc+_e5$4OtJhcf&9TE8|`kH7Xn+Qv8kMDG{5q(RAT)9vL$4@`iaaEdn2VTf3fvjCAAU1#oVt3U%s?3R%NnMiFELWK_1QK_Ag;3~is>}|<Jv%$=nTY2+z)?G*0A>Vm$=X;-#Ks32f5&H@1@nj1=2o$-Ek*ZgjI4mPFZML4Sr8BUVs;jk2=Bc`GIQ2pM9d^E%|?^`@Udo-7{h96IWn6FnCnX~(qvlag~|5$jxwqX-x)GwKXlTQT~_=<0$unlK22gI9+gjT_4UaiAq@r=^xBu4{PKvyLFbPg%v)YM;Y({dT@l*D<MP`{1HniuQZOWH5_#dyrv_GX#ty9)x_&aPZ&2OX?TYTZWy#r!v7rO-;1x9_34I05VbXT8rsKw@axFR;7GaOJ)X%1>Kwy@kCXKv2fZef=2igp;Q1s#S=&62G>x1BAJfd<`({3%aMevTd^bI{Ba&E-wEHVoZ=C=c3)s80krm2s>2bx#38-V-UC0M5ParCduuuM=98J&zzl*?f<zlF3*^QI4<?f+hc1Obf@^;KdRBcGqVmQIEzY5wFKSa`{}-yI!GUh}EECm1UV(6>`fWI4PKGA}Z6c~NjDFcv#GK>)guPpaFf>!aR}vdf>f0xo!$$CIzO7WRG-<1Uq=(s7`@DiG4xWYK_dSZ-t9&92hNGpNuj2b~lxV6(q!@a1pUGZ+i4Wv%ihnKhRAZUd`Dt*-ETxW_Y_hFBqke8D$lXo0)ovLPt^M9yibGpM7BQ#xx~(6MKKR(_2e;ih=$+^jD7pIPf_Ba%^<L(mD*_8RUJD7PUPTU}Fn?M7CKcmfvV9)WBa2)^(-l^q_}6J-;Rz^4i?6>Q!urA`?W4IEvKrCAT)jeXN42`8euLJH_f^_7Vlwo`Wn#Z5Xd->WfnDJ@VKsH2BGCK?;^)!eOgsh4TvUZtp+XkTthgl1&i6x1wPaKTLjdM&<MBSiJG5IzuzLNy>P0Rb9@>4xazvgFXP|M|lWe79?e1d(>YFH_7~AR<|Fai!l6k_2LY8OSoWYHgt>cjZVb|ItPx(OgQj4u>l!dN6$|icj{aR8W`B6zNTZ)oV2zO56CMDwm7Xre#^o(o*ADl+iCl7_F97PEG&17Gp{_buXPxsA>^8c9wM@a#1ESoUK8aZr0vKprJ${aCR&Dm_G}Z^T>nH`UWlcf?o)F!QzBIo=~F&0d0?Q3Nf@nm7(Bzh=1b?^!e{H(RT{SKTCDJ>1EZ}JJ%zmsJr~43UCs~ROnYj*~29gjVSP!!BIO6TXE0RZhfC~^Lg^Ns4V|rLq?MLE(6IMP$8Ev?=G|eF<w$Q5(Kbu^75AR5JeokC_~_ybe0tZd`wo~euLAF8`FMHX$_y>gG~-SL$sxwUywy0!`Uu`oACH$@#uoMEHdu=e?pIlkHHUcmsOL_bv`Mb(NU6ls4qd5zg%W7e1-mNUV(M=yTi&*{OuuMpDOrH1asC|q_3iOd`ZzMP*7b<iDbYoU7v<gv@zyZOOn~{;)Hu2TXMrPDFd1tylI$0y8kh){D$5j7m6U%vQ4QR^Gee3YY#0pq{bR{g*>$5#<5HD9I>U}MLlo75YE(TvaTfB@ytUYq8}l^A2)FBmPmCMROP6d0zs}{@L;Kos=8GmTl28^NMD`nsH&HV!tO#jbUp7eG`S<nQ{Bu~8{eJ`5G2^lfK{+4;wxrsxj|c}Oix{h@(mBwqn~TXgK5o@*--RJc1X9{f4LVCGrBo(OjM+wLLMVwzEdx3^?sgQYf>OsTQ<w}0-i?H-4A2ta9;dDQ5yXlBFI1NxT8Yxb!YNrHqSbL`Fq_S2|S~&#>|y0r)ZMH7}9bC=-b*zm(qG{kkp{iLRbjO)YXq*Og@;?VPI`yUVmSOheJD86$xi~llVu<-WZ1hz@gmkK-0D>S;YbNObw6morb7!s=z2C!35rWyb9J?KyWPMu+^M`zmM^c;}SN{WAFDb04UsT-t}U56!nOz)qbSHOzeW>_w{esATdcB<(1WjZAHAOVxmyIucexJI&S0AV?m>AxQu&FxB63MMdo-Z+g^M(Z?Y}&B4{P@5*6K0d!Z3GV|dCdthN~P{TJ!b4b3$(Vf?|qCHB)qtx$)v5Y?OE5sznF2!~AoQOZ-uGi$QU!x1PCKaV1$I|j6t8AkY<mdZYOUTJG^YD%=7;@@2m&%lRa$On5mH4ELIv-^coq${~yC6eC`A{)MiZ1r~27jO2-2Yiz<-7PR9)Bd0i_+9UV8N31m?LPp+RsDlN5$Y5bKw!~O#LpgMw=2`OA!g;a!JVoCyp9c3YY?-fV9?ZkDi6|Cfy96E5d*@?XX5=tg)$+sh6O}Q7Or;t1T?!UG)F3+D9@<=5K0yQ7RZUC4&-d8=7uyo`H0e+s(OCy)}&t@&3yF~7zb|;s)6rFEa>t0$pYE|Wwl%sc!h0BvWs+NXB|@(*MuUTT&sxvi)AyI?od8~PgnX3WLVE0A7+6%BdkWPn!o;@WzWMb6l=4tQbP{cgOcutGHK^y6$e2z?Y}+F5`7ha%qL;1gndX{M}zhy_kZQq)4giQr9k&RVESsTV_0F#`&aERU};^uG%AwR2L|xhae+%8YZ;##d*%q^h9y|K%TI;;kKFlT%*FbFjxeeZ@cL-KcM3-u0gtEiB-m$H-4GxR))mup`*f5l-qZAk5y}g}{i<L2<H*%lL1LN--fnq2xoi=n`(z^&N-Puj+&gP2I?mR4KXXf?oK%E*F&1rT+a114@LRh*l^#Ug;Kgl%x16Ve`t}AMZNp*&^@h?wuo*j4{u%noj>0Es77r={sb51Q1YVk=*lFDR0<@&@WslT9+l6VD&EEmUY^&u!`aStxISve0Iv$*_Io{`JF)Gj(&ee{KzJa1rAE7LI^f%|#i|fz0O08%{KtPJo@T8<zrJ=7iVBoLhmZ}sNXQzn7MZ~{dLDTn1dqgsqVF2I(MB(h{m(v4~K$D<_H@<AmiaVq+$7@z=`CVpE95r!Bp4fqUsPXxN0d(AA*v%PR+9dg0CXyTk>BBp<EJ*v9^?&6mE)Cz;bUJ$(>0vB0`uCicpe9Kgeq}&__7{r+b8`_zd{WKL8Ea6vce#^&(D!nG9xLu|2&Jx)x3l%B)sk^1Wr^5UNyO$+Vg~LJDIqNZJr9)f%dlfoa7`8zG!h_^n}i}FYpCwUH=5s04mBarj1w;ek4RFnex0B^_=I@nE-Zo5Z*M}w{OdWKyhMPpsB?cNk$Z$uJOEFAGg8ZF*Z^52aMa+5lq8JCNxIo8c!ETLwHvA={{Lf5(Oh(NGxV#qS!C<Vh>bU5z^<al??R~AuQ~edAXIsUjcd{!i(Kc5;Zf+?I`^#H2^9Gwi;C6J(lREGb%@zn5Wj;rWn7YM)X$Sm{+RXKh+uvwY={1Es^84Je;41xBfY{!xd{8Qr6=@Rs{!0=hkI1k1AXr^`Sfc%y!xBk=4p+3IGa^}0o`TpCEfGBMp6P%6u%cF-{<+G{a)n8W7;Sw(-{Q#l2FrUg*+(B+3;N*i1(;1QR(yW-5d#p>%!JZq%$MB&=F+#lA?BBNad4god|?3%N;LzL0903JLmugEq;NJdw|Dp>>t{ERR-T54-!jD+X|`ushIh*C>U%GiLDCOC95p~7tM{yfIu*YW-#)6JGhv;WFZw}q#>#qXtotYn{8VrwZTAVKYu_Pg{p7tTrH^4kjwqM^B5?^SefwCW$T9N^Y_j=6#gjNTyXJrD`s@1xv?;bq@)7|0gVVnHs-4XKsa{nvB7J4_I}TYZ%h)cja0o^tzR?L{|O>n$vl{g0?Na#YzNU@EAT#uep|pS0hVm(DD1ba{4GIFsk=t*CpwUWSV8rX{P~Wz*-a0AtFkB=AENJJxmKounE4)q{5*~fH3mE5O+y1+Y_@D|`)VkJhp-C!`sX7<9r8L&v_Y7p^&&+4KL#jS(I11wk@=iOSp8&hg5#<2?0zh~N-kmpY_*EI43OtMW4JdQppS%T2uP%%!r&k<GW%1rFM}<!^4mq>?55kg9Sx}|03ZcrCH3zF(C7nZmP=Jpy<h|Zc@a_JQtM(ZnU{Ur^M2u9_RfYQM7M(#5uhPYeN#1d#hp8EQP2WeU)vhxre)Ge7@7M;2zCf$Feha@m-G|?wF1liK}sNc@bML)oPNVFVp^OKZz<H4e-&~9R2A$K!%56Ytl%?5K2q$kC!9GNJwfx;g2-B24p!K`bz$P6l7le253N+6tW?N|*NL<M;y5=&{ZBAtgbEr!=7=7@r|w=PO9y6EbOHrz{>?G-bmJ%U@1j^q`aEVoUpvzC+umNm-KJn;|A0;M>PBrJew6DG*&TOHpZOpHRQE7Vy>jK~(^>mg)3H2!s>ktVy%C(Cm(uO8IM#>A$rhPN*q<a5&fal@8gS8#(Y;m2^)w~ea48d_ipwEBI>B#)@y~*af(&j`A(v-T!-#kZ!r<aYxnQ`bZ{+ADiVh2Y=n3Y~ykTly#r}>*WZ<Ea=HE8FjPT<a5_j{WS&#`4m>BS-K0_}hpvzGjDpcE3%;8pzRO1kD5~k!_xQGGi2h!;4jyc)OUXzzwVt*Q(N35o7D0KR;8AYWZO9DDP+tQfO0}1)efV996R(syD`dlTrinBVano-MIJ}k?D3u!YER0v!(jHQ}hf%`z#Sl)EQ2O*+O#-kM>(%2=QcWGL9VX4^`3uFV2F9uouh9aohxBaD=cmQWNg!5UGs5)lu%6%najdlHWg@jTbJetjWJrN|_;=gl=OFKwgw>dXiN*%H2QCEJ86C0c(8$0=dO@b|SN==SIUY67RMU=oO;YevIu#0OWv4rF}(vpn-2%Xp%uG3kaARh<QG0hf`L|nDxkQ;=-roGja)%<8k{EY!8z55Xqk6p+H1chmlm>79G&1fuEfDn|1F2L<{WqX3}1q%ghayg*F3lXnJy2a%voA~jOI_pPI1i7@;>s;(aGE8Qw#vUX|HjP@!$A(x0VjY<0Z=AI}cLug+>tDuP0Nme!0Zxra8EWpTEr&O?$<T+gSe6-+*BVMOT&W5Mci9_95$2v%$;AnuB7HrrVH|uoUSoVGDTbIwmeFNJ)OShF8nUapia#C*L+&*cbivk-0Z163(DN*=MwaIQ<H;9#N)`r;HH>|f?5lcFHjPRa84{=xPgtfR3kIU`)xIxAA--Bc5rPc0m_7{jIMsGd(`Y&T_FEdRxU!A_Jnwg*Fo0=<3@U;lNkJR7`8ZP+R3vt2;zc-JE)9qBv`$%L_hsP-v44G!dI!W-==ko!9+DR|+Bdgs&{sP9AYVgNMY~XrVL-64t|)&1wWJ?u&d1jcjB;y>l0<|OkNm6tzfm>)4|f|0!j;9X`gk}RG2xA#>i+ORbJXu+rK419FE3~Bbiry~BR*b#=Sv9lUFFLKhb-`-3aui@f{O*+h8hkqNRjOS3Z#fJ5tyPz9-<l#3F4Ihx=)@*f-LZsGVJ+WbA?nV)M!?GPt03yP#%FKVSO4`w2l<9JL&AvtOmY_yUZ~ak)cRs#`zKd7kU`i|B4eD3JA$XHy>DG*LD!sIi7Hze+-&e)PsHcHs5~;-VR2$p_OqmCDT-*F#uP%j_@>szUea$mD?fNs<K@rM)D3UO$%KC^?<TiWiPc0uy7V(*Je9y1X5{=rbf1&uAoS_!2fDiz=3lRBr+CVPAenas3jLYJyHr<dm;6@#hqjxQ>v0DUM=cTGdjz6_baN4T4cm*@rH`)N1}yhw<D{Qns8~`6Pvc1Zzg)HJj1=2!oAZ%(0}TEJn-ZSxN$oSEvD1A5I$o}TU{0<N%nRDe5xC2-pv(Vp1QU(-I@GRh-b@pAjrx4;u2``vskrRqlEQ3w&}64S<+Y!7IM))NEB=mS=?>$DC~FoT=KMCvvp>^@AgSRFHK<$O9wQ&l%wKi;6FqlHAm`^$ut>IWZMWW8B%_XIoeJJkU*N7e)DOALU&N{c@q#{vhskwL}4GIb+&FAY66~CU~a6jSpDb77X~A!aAu%5IPsC3P~&GHr0c<S&!8<R?_<*y(9{<3KJxbw(L3qVG_+pB#WZVbylX9Hj9FjS;naeSI3vK>qT|U68`1lleR^3)^gLVw>f$5)C;HC=QMd#_qRa1VXK+vPQ4#Ep9#mZ!mPhyc+S4PKDsZjKpYIIX+Jw$dSqSAC$0lR<?BHx#nP?Z6zNci_xhj+NX$-?^tF-cn$S;crd@~~njJo~C6Xco0n8wY?K7qSN8kdQ8&!DQISOd&Jf~l!QgV+nqhDu9&u5))DrgV5*K(zrFZqpn?@E(;U3;aAF824)6QPJmW=4eKaF_*=R0Fxv$vY>YJU_qM}a{(OI$2X_A)XpsC=!Ti?ae|-H>=Ll9lG}U3vrPit@n1w7NB-CWT|A!FleGsevZ;s9Ge*&QSh_Xs_$Y3bw3|N@O&osLRLVhzOCjJcNv$Xo$-@S4O_1QTHjgN9G%G-Rj=^l7dJ?}<P5%!Bwj5On&_mYa;3KSWy-2e3Xph4Kl!VRKaJM#@%$1CO$-e~v0&19UjlKN<qXcaKOHXO`zF4>%0b{jN5S*|Z*t+c&mZpW{54$JR__W07%HP=e*W$^x)ohqtlK#u-U-MXn!yC5PCCSqM<MuHZk+3V7jJlSow<Gnyoao|$q|2$LnbcgU-#H1j3My%h))v>c#jj&MO|?!%bG;1Unmvz98suLcqEE120M^0_JPa;@{V)n;^59`op>y@bFfs^<1f(n>g-r8Quj6_UBj!p8x=-7pSt5uS4gCy&BBdA;K$f4g*PQuQYK=p{`T|l0c}>ph&r_0`Vt_O|RcRo6N;E<ilTvkz5H)@SS<K?uPoo}M=(y=-+r^D6*QVrqJVWI0yZIN&MmS_yv{GWnw!ukJT>g|CXHiqikh2<0w!83rCs^75`=JRxZ}LkSINZbLs7$yo&vLj!;}UgucEp(oXrt*U<mixJEg;n5<A=p`D1e`e`NZ!i{J$AzTPQys6ZjT1zUm)nP{1hsOJg5LIV{_E!8*;YJQZ9pi?+AX*}jh?1_v^f^MTgFx?DScH?|#RyLj-4q=hxgF-!BuE{C%mv{pMO4?F8RU|oT^q;B;M4I0{3n>3$czJv?WonKVHwkdi~XfFCF0jc{;Lirl(M`Aovs)so*qBr(%{#)d5Me!=@%9u#P(2^K~636qjYzQc#XxJLd3R`Z<ku7ooAvA9he(%6*{k0PodQL!C`vjP*%AFuJ`#80X#hEN06jPHLp8i4_xvK~td{`bM(wRnY0Gl@spf3*Kx)>y_=J>+_P*~v+m)V#G1`VM68ZgEFZm<aOcIJ2T93bOo)o-X8xAkX)bdS}k=Kpf{!UDxB%%$^lAxp4iss#H_j;8lQTL}t0Z9`GJK7uD4U`rktRJFug<m2h`|FLPmqC>(ue=!OT0yJY+!PSO`y)|!t4XUYih_kX%4Y4W9+_G)LR)xTYif?Mc$|>I%CZ(j#ypXNe7s9p@o%c{;i1vLzW(Q~v$cZ`W(diN$#1Ou<RBbpcSsRDT`h%UGOCKkLq$#=VG{T&8m?l_4p-cOMwNf6k;_K6C0=ta3(|xr;YqeIIhzjf;a_ZddIRmYw(<wHQzN>R=){%5ETN}vf7%agP6R-jUO3wlhAjHLaB%B;-6meG6T0hVdwZh}(IkQ?|>g!jsT7%|b5UZs$b2`fs+HzcBVE+2q$95h9`L_<p*AW(Ted|mlTYmH!3ryp??QUQQ<`OPrK(lzKF<S-&0blo3`Em*zGv*;cLIOSaXRB%X&5r5Fb2eyXD&z^lx};R&(hE0Sii47g0NNET8Zg4B%Cq*xI%ec7pMOxZwot5MwFM87A6rMwLL5<86rt^=ZnHEog5thrf-O!cUYt^L<W@3taDFCP0|RmG2<MsHmmi5}HDY<g<S9m@qHx`3{6J~3qPL?##C5Lt{q)dd@X%R3Bm5jS9d9UR`WqD=h<zK1o~jh(K*cOIJl1wJNS~sUUJ+<kHI=+JBDS?Vp-S$?XNBmDB_7oxfPP5Zt+Bs|su!0Ar68(*q=?kyUd#t>8`-pKG>C1pJi2@+<hV2j`5dDTkk=??IUIolJCW%(CM}^wV_0RB2u&1@$Gs})w0{PxDJp=;(h|D@jTjvab2GL$ra1_0c^J$=WZZ4iTR!@iL;qdty0Tu^rRvQK@ZNhVc;cuAt`}M`bR5Dm5aZI~33&~Pf5o?Mhic3?g+>LN&s8AAaJz967De!cqe}^Wm)17{dqY5f-q>#-!;LsvPO~m{1=estqw*7YB;iJEHk-K*B4i)|&4k_ufx{vtDtSO8lKrp#23=qAC*E@B=`O$vkMuL;I$_}vbUA252<f|W_HW1MC)y<rG)RpOBqO-xB^tR|@&=PUGh@||P<edd(JT|Mx5rii7pujN?x3ID9MfftyzJrs;C+8HUPH0338tyD(m5RsvIqkwpdkx!W=Vo2DcR^C1&=h)Fyw-(xf@Yd4l~Ab0{%YW9hP(K*B~ky_BeF$z_T<y%e%sw2{`5$L%+|k+2_z7LZX1h2i^zw8hwnFd(bejN+_8Gk$cCQ-(iVvFiep%=e#h@LRm`=34>CwP}ZjKKgE7|B^(e4gcDd1qPcYSw*iq3LB-fIKGO-fnx5U`&$*`lYHr|&)^(*S_Du|%8EJk2o=8ulCjZhIcQHJgk2?d&h9fYrvha|cf5uqnX>3a3D>Jf`$tI3>(+T>LfHep2yKS_ZcEu$Ie?z7hF8b)p_z^sp=G&GAfgqRwS^uW-6<Xh1w#LjPMaV3wv7$L0{47+3L4~C#JS++iCdej;Oe2+lLkn1!3S<Z_)D92zw7}A)<pQZVZ9<^bY?)Ytno=SC-qs?Iq@Aj%jaH0VktG_RR(Tm2j>8<Le-c~&7*BrEs>3+x@9D?AdZtg$R30SEmlquG$0Gvnu<=+86b-rVE?hy2kQ&^&-8WPSLMVf<9_BCwCAugH8>8}$ZHe_B2lf{O1G%J6bJC8JKt3&t*^N+q(~+v$Y><_D%bYC=&?AjBZdX3OqOX!|kKtqYr`dx5sP>7Rv`L_d3o@51;nas~@zjRk7sM*{3zSQ}T<6XFG+#ll;RM6^TQXVecpDD%fpv-8CVbZXy>dVe+reQ{P+Gv`>V7EF)-jTo@eD(Vhyc}2K#d&W<mqKXg_DRi#*`C<8!O+%;-)MtWx;xYQ<4{(vo*BzLv)!jXcdDugE#(!==l)TMhrnb4;90Fx)562&p&Op;7g!%0ms|^y}k)m^m-dP?s6gC1k^DEw-2FtA;`@I>F~d!z!Pe?zK^g->Wt~~zUgNM$*$nGfZv)*04MV98xt0mB6bvZ5R<3(A*ujzBQnKJEZfaFcWubeBlaqCl)6L;rz&wX^vG{CeRat?WKV-xMZvB%Fo5Ax?BwW-aGwtRDiDVpD@uHs{#{HI$z_h<_3Bb_nn{Zmv$ij1IH<<;l5gpwkCVgo?*9Qn16`Cr@a}@kT{0E_vGr#<Y%el2$jov{mJ6nXwqSI`WFT%HXp6>%+G38G3(f?yqSq~uZ8z>Yr_?pmAo#8Mn^K!*_e4fjbW(o#<U)ZPSzqiWcOQ}Y5!+_qtEQlmVsQ?1Rt`~&W9oyqPPlJMG$fSsm9a>*<&~o(PO`?)N|PFXFYco-H<5XU-a$mUf9SW;DVwX}--Q;O-auf#J~7NP7b1^eFPy6&*)#GXDq;3=rO#>n8z;oZWs8g5ifhNO*ZLzUs;B=fJT@xL;6f3Tk$+7u^zX{3l5G&>$=+2Wm!0iFgBWt95|$`wVzjV6xguP%b#^vni8!(+nyY=d>yYH1TNT+>AcwSkIi)A4!CceZlr!LAC6+EwJkphrE`~$DrftW(@L?KW^O0CG9ch9{6>CfbjV=nvA44rgHDehkZr>>Vq%PAT(`uE45%z<Mn;L#dQ1RQbDw}PD9*$so5l}^sioQS%1k+1RU_XAkm2S`<o<lU%U4}2GvN&~w^i!3gd!0i+?ntB$(R}%0C=%7_T^Tnen50<R4}lW4WHtFxUOnH_s4>How(5Z)K{G1&r>7Sk6dtcHrBk&Ddt73?qobrAjkJ#yT&O%5_8#u#oh6MV+_=8KbI8S6Pyl@EQM9bY<CvB#JgdyLPgrG(0_tGaR3;{A7Ms5{!1qL)oz0<3*a8xOy_3vf7=VGGf}O$IQ98;y!KvLkc}qoz+a*5Qhr-I;@8!$J2nxqT^j-(qy+vymAEncvC$SVz8VN!<b0BIt$kmgMh65ZBW(Fhx(@Ap-Cublvqtlwg9wRVjGc@~FIv6}sN}C}7kErikK#Qo=HpRIKNFNQn*NOC36c#2OWI9(6;>garQBMW_8ljGIA6E9Ho&tgR9>2$-e~)5Sc{+2_g^s>g_A{*oXG@;MBsOhQhz#G^wgAkoz;PpN`9qN4CrI85zr%VgCXOluZ?AjFF%!H|*VR=W%BrUa9PLu7qB+QiwAIYO3^T~L>>#e`4m7x{tlO(9XtxiC<BlOmo*XiBbP0c7V@x;$gv?JNU3_V<YHJFI?^@z52a5R5b5hw8&1mb*!F=IBY7}YiTUI=Yg#e@a5I=<b=>^DuStA9UHU1lX1S=2%^8KmQ$PPrgZMt5z#_n3r0Gd83T;-!TT$ji^6B>YMO7rEfbTl-E6#b)XSL2_fW&%CyhGSmW5i?<86JGZ;9pmuzTX~=EX~c@?i^hZ$Hjb|1SP?DLGIL}OMn%mx??Rr`^Fx1QD{%7-CUJuRtN{-RRP8fBQ|#F3!0r0j1?|+#0q9V-hT5a$ZYO97MHspUU17AfZ$s$B8Mz6J(S9f2?#bD^QYmo3ye=oMwKpvFnVuo;gzQw`8KhGoYB3}ocLpVaSZ&@t2_2y6c+&R7+n3WNHj}xOH#%E}iy$R^X}EalL*d!*NuR;#$JCK|#H)ieEn8^Igs+fvQ96O1(<23phO8*mGDBPhz<F%%AOnLOYlvVr!`BFXs?(X~1GBOOjT6}*g#aGy-8J1hBhzS7iw#_6ly>O8&emY?r=Mpvm(aIEBhou&Kg>2fWZEmUC-0T~R%Kz5g|`={w%`B>&7`OdpT)Gy)4yW8@Von!=!zhB{}5wTgPGa;Ushb4D{>f!Fe((b1MJKWmuN*?rJU<8%}8ahMVq7LFi)*d$Y>U@8jGtn_CwG*v?x+pJ8>QtP2ISf(vxAi&oeU#AgK9IHk~H}iSu{#sp^S^4i_Znmmz1*JF!-uv&T&DbEkSMKisZ0k&!tt1UtO(m1xVVB5k85sbUX1*eS#9W+1bv={Cp*%ntqCDSy6GPY3iV<xeRe!*MrMSi9pXP6i)$2V)Q>4CM%=_W<e`32l<a^84fqbHnRznzd;i8-RTaMLA^mZFYPb*pY&RBu(FO8dye&$bVT59_9Ye3UhhdIb@~5_)AO>Q5&j*4TtTjuhd$#dJn{gW;?fv7gvHo6OU^vPlF6ohO1OWipNAAq_%5=^@%S%CMiT=qBF_FVN^OL7HnKs;wHIj%S3v5R>0#jacMEi0=}$ZBekCMJbQP!y!7PXC%u})0x_ErC6O6MS4*#U5hF(()S2JsP2ZqBXCt1uNK&^7rBEqBR-9Q2msKZbx0jSKsW3W#JHK@6<RFuC$tH%Cy=@VMD+&1P){Q;``q1;z1gtu0wf&`tAM!-8igLWJ=oz-|V#8w9wWN1}pKN}5SnG+W7P>%N%leOQU>16CA<1E$?r>4>&E84|kRDfe_3;O<E!qAl(KuHr{OMUp<-O^>MkQHFwo2|k>)xiXIgOLC7Cq>&ewMQI)emx^lG5sz?N(sR!1$sy;eC&FVct{D`k)#wrlREP^DHZ5cVzkcFMB29+5U85B_91O*B}CUtU22c(@Z9IbN%A%8d<E*mxG1q+00Yr29~PW841E{zJdS{UGR`Bk2Csw;C+#r=4N6WXSf)QMF^%P7VQ4TXHqson-UFl?QLXHR5&R^$kLa6sV`Ld_rmAANz(;JPN@`l@-NAy1EiT=wrMKUonMPF?@@dCDwMkbK=W`6FPs>%QpxO&5XZDRkFP_uAB<nUym!6+^1S}Xns=BFji^!K1}@w-A+evdHcrMzJ6OkJZ;-t-UR6$MB;a+N*de?m#xDS0fjx2EuD)*zVcLda{Nyt?T>jMDK%uI{gDcn=79*+Sqw6NtfUn5w<vIYB85gTbq1!B9>G&D?3#3J!g+L688MXK;+yp>w!03qK4gm9f+0c`YxRnj0r5yBaCiEG>Cj61IP(+;){D=Z0f7BiBME1y1B`42R%v*e`4)K}bkQ8p)0P>Z24snw_tM*B@(p`$;mP}^>uai1l1;6e<Pe{A$u3BQUUxc#KFSqcttiDGa1|JhOAl63790K!xk<0e*EUG*f{}bVw4;2rNWnk#n{|39A=dq?l1E-!lu3!|OaO0kbww|x>B{bLl8v|j)A{sW1;>v>0KO3+Z1R12!MsJDD_t4X?Y0|n5#&q^+i<xF};|o>nCZk!FP3O#^G4rnffn<;^uVW7s(R~j4a=Cj^q_nbFYIe`V^9B9_rwj;DP;SRPLXiW%u9qz-iQJgv79sHQYRKRg3_25t08@>ay13SqrhxqQ61^N2PqNFNYj20cg#g&jN#-+Tbt5FKXF<a@0fL*xzF`&NjC6r~oF6c}MLkQT(sz+fs=hZ#b`9eI8>E!U`CdF+IcGy~=ZIq=pBMxAo}B+E3ZmR~Fw#a}-pU74H+9PHWH1Ep-b%s-<pbASX@%Nr%I{sod=?>fY5s{RSvK9sA*`iL1A&bYR%BpM<BAbx&@CoLcje&_!Zf<x&JQ1G<{je1)IV)V1N_S{TLjHV(!R$Y6P(YwN)a|ubCQ~mw#bp+UzI%h(Ph3H`k(ZgMDbSv&)E&v>(g`imF{7sueTChB>s&JOkPT>#zm(~*=(k6BY-appv?=Zx3>dl?cOucR?TBq_@axse#+k!@>38l*o7b~1noCjy!~n%2YyR{Uuah9zV}T8(Fm_Y)`n6tDY9=k64o_$J_hmHHcrbs<0oKq<;j{i{5+kNk@vz{{{m9-O(zw~nGl)^gAYZ9sfi{7qp?)X_n8sT4IwU@moY_c&x1?{V_}X9xQKNxnVswE5+vcBnIEJIyA(8P<FaLbS&?!KlK_`E8c4Nk_88uo8Q-0V?Ai_R8c*o4!vFZfAn|i~Qs3Hx%_S~u{=O-sj~SDj?*k9{cZnf1A~v8Q<R>1&FD|O?`jaypt`9A)X0`DYwed$d1zQ0CgXXm$ev&;I-i25c$3?%Xvx1&nxO%#d$jxy^%ra{Lj88Fs68yjVbt<e=R=WRcesEW)>}WDHRz&?#6840~#TpZS*dsk@RD=iN4?Z;iNmiH-zpq|QuI9;HFwiOj-3E>OC2ONw5g$w38>l*dDv%Ka3AKME-(NKng|mC<lBZdC#HiDisi;jQo=P`e;v-sty~+;Jd=K-bXk}+swb*{3-zrzN8z@s?J;Gfwag}@Q6{Cny2v^vYWzi+m=JTB&o{rT#y?eV!h<e4C1rwYszFx*SQ@#^knfK{as<{#CdgZHnbvcsX9tbLFQ$^DUk&0U`gPcd39T=h;8t4{1A)FX#2e@na)+%O)S!Z}%M<LUQ9q<C&szfqcxxMrTQ$lV3H{xb>8;jQK>8d1t40-#laV>B0k482Om*Z;ud%UTkp>h03|2zD0%v$^;f<QVG1TIrSfHs3dKsgRsdl?FUZVipl?%fVWXE2>FUk=tM?@(0|370E3<wix%k%W*ytKU2B(;!1P`G$TwOhj6_;vxi=8j~^L?XV6GT`br2&dryi;*sc)Ie;Xhv^PnH`lY84Nb_l`DS>;S&g9p4CNprXn<@UPEhT?M>2-lWrI2+#@is7wrbG96^n!8HRQF{b+x0RM8ai1${9S3r#emyG28)r;BvbnBXRX)v;hM{n{^hurTK-;GuZnb8N`#zdpLK$9C{iE@eM9TU;ohV;-CpR(fqVFmk}@6uKI-f}%CmH7>N8n<!H&Sk;`g<PB|a@IpKnUllkuC#=%NQ^I8G=`+|m;w0(IOcaD|zCI4V#d(dhwx?}Z`>e5woFV30jJC7DaMbdbgLdmX*hVG&p`l6B{xrEYjUdphLP62fU47xk5EESvq>Q}yM!<r!~uRBLZeGaxAHnKcu{&)D7RL_aAn?G8LW^(}W0_0+79Ug=y3(y?yF5-4}2+caCsn?!#lMrVe1Q{S?a4PH}~no6CaHKqMl0Dg>0ohelE9;<{V{0!e*a-L0kZvRR|B~id$L`rQ-7d7oOJj4xQ*sJsPhmb*z*cMpURm6&WRf6$^2<{DeSulu1eX?dm@ZQK)cc@Jmi~{9Gm@NKq0o|1a;Xg*)jjk`Dz=SI@=dCjv4zj1aw=Zi*hoEJ~4HqE|mejU{0+~50=R#5IYBFs7ACcvbUhj&YU=potMVy9!HaY@jazZ2apiRR8N$?w1Kkr>+srSDGMxPq40KCtHlqEH<PhISQMwpjTw8k#jz>jrC5e|%)D7#rU{+dDv$QBEjm#=p+k%?Sq6H!-sz+sQFQJglu#fFeYL|kk9j+e4fRe<Jkc&hah?+(2i1br#ewjQ?U$~hn}EwBwK;Jb9c;r!^=3M9AQtA(z)C0&$%T2@{h96OU;CC)&d2E-JkHA2OaXwVNp;a?PQ=4mZOfq+cX*yK*|3-6QULj}>B=882v51m7{wBdWLKnLMGH5?h}8uxYMLGep&PMvc;|9Yj@N(Y=W=Z>|RJL6FTnRso$58x)%z(!@`cY6HvWy7Td$?maPa82G^VS(F#hVVO#4bNx#T(MQ|_;S{vvyC8y<WXypV!m%yZ(GCf;OM(7A;S{06{vx{@Cb)vg~SZ>=V>S;blsjj$`gsUz7G~KRe6&cP;;0X1%A&Zb4ztvH4MK##s+K<pi>-TWI7k<V@)HKLyE7GypjlBkc3N_uq8C6=}oOp4N1pwRENZ2_*3+#t<OS3r|}OLkS@<6+v*4<8?a*{UQ}+YJUkT#iFS&N2^OmD&T*ctksmh7x6r5B+>==4<O61)M%hPgV^ZkU<Rzh_TZtNN7Nk<MfpVWrGWG7puIAxkGHS_cZfqIs(<i{C26#P>wDFK}Xv#}f#@!Vw0l9)yZpsEsJ{k%l!q+9B93$aU>nv6F`$A{vD}O1BX!LF*DW#tP7{IT{)XjtHKS*gF!XrMIs01*HaVtJb;UoE^(ep<GBYLUoiN~!8MuP@q>^?@Z8u(l^etyY$isq?iA>xyeO^KN+%??7M$*8Bx>iCgC%q=bGpTzGZ^qCuLB@vsVo-d*#38(UX=Z$-rWCFjHaPeWyJ9*667AFDNdidF9f%>ZJYy{NUDcnCMYPi9|mzSx6oM(&vl+DkiO1DvwXp*%TP;kPlH$%oOos3yy2M5U3>S(mKUW7O&klC%ScrgSAjI}LGVTw7VoUmKUu%?(GHE3=8q$UociQskqtpNab+Kqbx!f0;$cR)X`AA9OON^^)rz?4GguP@t%Y2X$#cPju4{Y(@hpjnZG7>IHMZOUI*i)e_Rit-wHAOGHD+ZDcIUCXmx=%pM%Fj%d;iIrm59Nga9k9M(Za|5Et+!9xa{LIX)2YXBe#LRs3!qA-Oy<T=J6Mn$%2pugZB*D?fxncUCr93}O1nFXJ<xo$2_=Cw6$Or&KS7#7cg>b*rWWrPkwmt}OPcfM2YH`5)cT#33Ac-nuy@4nqf-}JgjG3UA$2oNU))^C$R72Q?V1gzY7jSmkA%XEGBJ0wMaT!u>D7+z_3JK`Q4tF6fJ|$}Vp+5S6G*O2@_cImmGQxl-Z8#Yiih)H*V)%9%_sHACRP#~>w!NTHRX4uu|CT2shMU5I6)6BB{l{i}%KH7V{jNOlxE)-V`tg5*CypZ;<$PY;U3YQW5M0<VXY&NMCEbTfcG^~x?V`qrfFVaM3KW%JLSchO(5`^5nFEnn#&Ewd-tDNE{;7zPGXvqwP-VD}Ha+W7hXl*3%NT%VKu8jyeq-&EsRnOPEHucAaS%&lOlwNEAz4KMikmdljo_?PhtL7SA&8GG{vehl0Y%Yzc(e#bfn}MT8P<?Yey+qtEdSU?fRF;zi#E9gxGm<Gv#OZ8+qoPY?Z|D!A^3cF;?hIb(MCL$x=$|Nd|1KeO6!0)fgx{l+!HcR!ZjOqD(t?iS{VW0q7xAaf^IRWp=iLy+V?y9cuG$BtVzjY`2b$09CskU$&7B|23_G6m^y+6)X5OG({OH;O{AaFe?f$T@NDs3a6tqHQjnHmgz#rg4al+iY#3AlbH3xBfunLFR*P86WNgJP^rg-rg8~l>1MFXv9IN$`X?3@^!Mhkog`BQ%ps4t%r;#w1(9kYfO8l03->E!@7%Inz$Pfkx7Z~7;spjhvqpM^QB<NhC!yz_qUHEKIgtKy!&_x7l8eqOzkihy-pjz4!M(zDN^$Yt=?I~dTkRQ({7<eunzb}mmS_a?Id7Ld|;NqHw+j3vmn^1MWRZAtfKAT1sAGFP?=R};Wu$tidnqe=xM`h3x99+OS4B$|-qMgKi$bmwQPVS+{c_=7dg%7eI;xB#ODOK+SA-Z4$WBkyx{Z9z2#w{e=m3@Ue20Lq%Cct7IavGKM6J(Ff1ZAUxt2$_7n6*3v8a;TfZ)q4~Go)<96DG@0ca&y?sVxU;m<LE~JKHou&tK+P1^Jb!LBf*^j6v*V7bSD)2(SCBP=ls+@-o~DfwW?`KfyZc`+e%Bc8DMyzqogugUS5&Z75U37xm=;*C8+PK~2Z_L_OVh*}gXeeqE;kyu6bj+`AY<@W#1C1LflkE(-?3*m6{XRiIRv5UGCtMh&=MqTsVR?A_&&CzEl$Ur()S$Z^{QGZ@pyb#rQYBKW2b`dwzZ)`U-FOKTISQWp<ExHTW|&vk0d<(#K3&ILn87bnwLg=Q5xpE*2G-W1Vg7!h~69gP^n1aq$zX`wAe>XXq62jWa4(VKv$7D`pOj|LYXb4msbf^C1<(HZ7IPk-~sL#}t)BFVF7KeC)Qg`CmKKf(vp`q$J23q_powoWMQI;gHy87aJV5-8c2lBm0SSVxHE<z63Paacul6=FC(;H>%BS-=oL_TpcMyH#?6z@8YW_+CK2sE4m+=?!$&{o#YGhWjofF#bUH20yLP003*iOqXN{&#<t*ByaHzXQFQCC#*}r)l?na`H|wE-HFdshSqO|7`o)efE!DfEwOZUHh<@=ffWJ0kYP_4@Eg>TFV@Z*t*^Ug7o)N9$QWnQ>^pRclibqsg<^bc4Cv`!pcKZb{OS$Myf^3%nRImB!5`k%(+lwyt$QI1m$b9AAUM488yIN4+^KV7JrK{;7uIBYV`nSC>Cj9^qir+8?1rX%rSClTR<3ll5_Bqcz!sr~bkIp|E3C3%mjlz6n-uX&;mhKgH0<KLpx*=xt(N?I0I~XX=OeqfI%2!8$dom8GY;CSzT7lupCNT-y+jn&+#GjOB{w+tAF7SJncsy54y3IPs55^w5*mM*Czu_-k0&{hD%8Ge8f6+q+y}I^#qT-*H(;{RQey;<1_0-l1Og+iWW#&Z;SWL9>1{A78!7gFSKb-+C;5q%Z?(ovaPd2|KyrN46Rlx)+Y58Lng|CLO4_g!lwim`C^1{)K5&&qcI%<^+Te?+dKyNH1rQ^Wq%zKeq8jioA?QG8>xc-P*SGqJug`NL-$e^wZr37c^=wFm25KUh!3oLd8rAbU+QLNMY2e}gXk1iM3^!GRR%Cf0uBRtOmQJNqu71X=buW`O!B0xO(Ap@JJ8<Ab%IHa-IZy{74j!4<1U~fmxl6Jkf~-gQ#s&(M$w_l`6CQ#bI3+i9DKlPm9_(QdK4_oje9>?%7!-$aUpz5^z$$>EJ{1m<dk@YbBkd;JZ#<4aDY30kIN`V|DEP1u@<Jd<08WmAg!EdvGvG1-wk-szP-ERpS6kM)AsazK2EvJ5TP1EZ4bh<eI|^L>Dy0>GuN;dJ@bN^>nNWlSZ#1>Jq_W7|$)HQN(bUGIX(vEKTBh-WqNPu$AUIZrO2|M6L<{b9^WdY^rbP|>)4vhr=qG_!`24evZsk0nIA3HIi;ig$!ZdU{57*!X%M5@Nc?JfM!e;kp3TZ5|*h>1-pe~{bc~SujKx4n1bVM<mbzYmH3U`KD?dwDaKRgfwn6^(+c4yKP^BPG6`Z-<6${K+4TfY&6yev)xd_m^S2`_<n6Hna|%qj=!ePs<3^p&0GfR!u@3hxgc&LP8#V7<~73L+;<A@vX}7+gGD!Zcco0h8)6p;oZi-R!OsSAmz_R$JPyZZXE~ctn6v0mbjU`#tg1Eu~@|A)$E_pV_cdFAEGgsQf8V(Nu(YQ@W^PN#6I}g|#Q4T{wIeBytDP^nU$R*$u`)?d5HVlhiJQ9NyJ?A3Do?yra6UOf=eZHQ$dGt_pG>CbObK2{~0M7ALuQteAFzRsO9>d2d{5$M66w4~GD(BCUDz7UMe==Rr7c)kJXeY6bPisZiCXbZun{@P#I@v}pl(Z1Dgodi-F=fGj)<3~d*2w_<f1V|rAO|4r+foXBxG)6~{_CSb_#0X@TbqgMBq_dY53&whe_6GpCcim2QN88HxQNbN2UDxX1~&!?p#=$Zq4T}%>mt*o;<u<c9P`qS3Tl;glyXLai`qrtWxrC)4GEnV+d??I-ro?33Qr?Py7jj02?^1tl-0*uL6b_!dY93EQrETQlK2||(oO$Vu`cEzo@tHf4J4!e}TK+ivLXL8pFu5_*5l|YZ5A}{%RXngzqP(Kr7Q9*|IcQk5K)O{HtK++uK+j?%Ltqqf$Ir8be=vQ>eB$54?lL6HBecQJi#evZ8+ljTLT(ugk>H&DmMg&E<2kUo1cvA6AJUKae;K^-}c0UF$cDGzjM(_->QUxoi`BB=G=QT!RcZewZUa!mLOyT@o2plP9+$FurzE({X>BzTov8K<_w0ikq-4?MJfa3|(xJM5;lT^FKpr3q|8~Xdeso{YbyVGz`hKuQu!H`w6(M>tfpNQ=VGJnsd3@lAU^DlV=XqhB9x{s9do;c8ivbK9QRJ*A&|MJJ27!}CqiIUNCst(uIA1Ys{Qqc*1#Y2dmdW-e6B^RS1z|AM1?ztd_8y72HoK-4X0j5K3+Td8oOq1IiWCUN^u4)-Q^+4-w#djRGZGJ9hSzxF>Nex>d7^STiGy@}Ao7ftAK@i)#1w#2Xoz0L%^3}sOm^%FXmDZHK4YnS9`!-0SuCpj3c{NJtBskMAlSBo{0;R^*CzdaRq0Aks5Db+HTzmdB{US6nPW2uEJb%@4x&crl@0*#s*}}8D^2Ner#8#YsT92#U1B)zJAe(yXJ#aTs0KEomD&vQEU<K0hMyqApLI-j<(9J(H4(lu?$74?I3R`4DdtQ(*wBPYOKf27#)mbnZivZ|aRiMRA)dfg%%kI6Xro0@UgCRWE_lxTQ71CZS*;Knx<#Gxn_knkQy}ZO#y4eHdQ>t%n^Q^IeB5bknuu;Q4KmN|v!qxY_hjqW5xf9Ud+ayS~(YInyd`;k|%n_Ux2j7di8f2bKlLqb{2eX2t1mqIGZZ>-3mAIdjnMKFJZl|s{rP$EkA>}I&nSTVW0{exc$2@XycdKi_cYw{$&M*$4!a?72tTsZ;JXdC_<PJGKp=4q$IMIl??oGoEz?~7IiXy(>VS(pT$H-tiMSHs8O^^{cy>pWeM)ERZ%Kw3XEc7!`J7w9AdfTf*EtVHAds_XvkhG_6M{k#Q<zPQxopH4(qdh^!E!BZ@d3sSZyPG<U8^Eiu;pi!al%L^9zUleXWXXFZCe4uDaFl-DFaK;Pk6<I~I>a@j)LGa}aMBU^iRDM~NC9oxf<!_vK;GC&hBm6SIqA--8&5gFc`S)Ca%=_jT>ey03f7g34S;)hZCmZR?<lY*@*k(m!PiwP;z$(f2n2<{A^o6XH&9MXm%!2hJJaIl^0<vE#zcL!k{V;XCJ5+0HIT#7bU4R7>%MyG(}4e#m$Pk?4ku^37&};d{}@OTS$vHU(CFBu>P7H~?uZESyxB?yg*2NKEe;-1yf;uBXL4OOAY4>|;I_~vDs=z_#z3U%aqj1{dXtNj>*1H^?(5a1jmgswgbCMT>>jJ`YiYK*FNz$M<|#+Cg1LK=HnqI_M>G4^6_3BpzGV8Fi<XFKmp-hyJ|=iY?EK$1SL+Q}0Jf3>l$4-2Q$@liTqq$0ZuPLY`57sBDPc_Q(y$}rg3<r@(w6y$hJ!1wLvLb?9`v1Gzv8^LOhnAWzMxuyP+mhJsKIJEOGkW?Lz$WFdw2$NHmU9-tz36iWlB!8;R^WD);|%aKky$xX#7}QPOWjN`Q>^?@phWHpmw3Rgd-vCdGr<{Fu-7%K@9C?S}JQN^f<v-AA%GiNi*#XOc{Q_gU*HD01$|_EyQ;voSFpoUwrdZxCb}f+!PR?a7?B4@cB;JLof}rH$<O7W+CQ*(kZb1QYPkKo-YO}2Wg?8!>f@+H*HnRH}o_f(!I3}q2N94a~^#pVN^e=$%bAaBYhRiQxRs9Mefgw#rCfraf+;+4wn-y#m$p8Guf)QUT>&RvUr2wGZjV?V`DC-|D9k(;+Oz{kpPQTXhL73B)mIbgdo*~3H^GF`A^Gkz(d8fRB$)5G6y_82L#Qa#P(By73-c3S8kw(LP;X>0tBRK=!0-`8$~Ad`ZHmHcyLxocOGM6J82Ev+Jf(A==N8a0H8`Dme-7C>+T>MT!covDQmAFsh2bUY(Oo;aRxkdAT^J`@L2gh+-sKAnC{E)N8qifI^<AEnzun;<WePh`+4n+9|JuOc6@~Eoa%fc3}j(zLFlSEGT>qdAG?8tY@cl4lP-4dzsv}aZegm4aFwJj$(=$R+8KrQLp7a~+dT7Vg%^?rB+a#Wu3C;$T8#jaXT2O+M0J`L6cW@C7fc`se?zxN42Vko0=W%`u|2P#KcM3oBe!dg7|hzJFWryCD_GX%3FEfv**vHg1^JzXGMC4*tN-^+aiF`4O=JU?48z%pYeS)Lr)2cZ4PR9RLFK#*U6S2+M4jWr1h5=Sn?`NFFC`&x+T6x{U`Jzx1;&TX_o@K0pneh!=D;@vYGtWq@0$T}Tr9GE($W?R#NDw=YE|e4acu<Ff(E}BA=+l<pO5)(>DNNuI6)M+UTt@W<0g8_&H@sAL)(!4O*W;{b_91P4A()F4FD+j*NhiGsDPdaXCjVSSK8!Y>frD)7LqazR1zCmt2Ia^YJGWdWa1+JuIMyykwwH%F@S_)v_k@gk<_3TVAizYh!+%S%$VJT-Vj3pw9vWH20;P7yd;Z5uzvA(xQh-*l<lOcvdws8_Bn@Fp!z1yiDZ+U0%v-otRCJYy#KpfO)(?4wHMI}&9FA*9DZvMsc;QuMo%cS<kxWT09mV}AqkBl71gq-+S1TaTz^?HCItSB$Z%p4T?($BDCx!RtYOg82;OIBGdz2R`h2uikdFp|7pEf@7v=E(LkLZjw{COQ6`u+NN0RU`m>bZrQyk{)Un=L7=rV9CQMnHkoISW+O<C3VA~^it=S>&uyc}>@DBNTbiPayb{dV2|syFG3vtmGA@z0?~mP3sG2oB286JST=Om=%$)xLHV6>BKxIy3>y0#1Mp6VuUH|A_<HL($hogrBBTv|;ukgh_{^f_sK|DVv@D{_BsH@`qJ*+2~$D=w9lmKr@{si;tnP-o_;aycJO8Xk{P;l8Ju?EJ9ui@Ov$Q1VIVrY3CO@Oo-&TcL-U5H_+OdDbzi*po-uCtxVE9Yc`QPQeY=Q>K{dEK0!emL5B>Mx0uV>-`Pl<A?~jOq)2V*2fc<t+Wbs>y!Kn~$*r9tO72Kz%5q0DMT<E+AD@KQ8N9YuJdZY~=WFj<dFWcejCAzhoKm!Lzg)@O_&)4Sg4-TayC~-HxFK^q((rI`_n7~Qd1I5j94j6Y?gh?Y2t4SZYJ?w<eqwW>Y}5uxBNAVBslC_mc346x89EGfF$Ie++5=;|fS1EQ`;qQ+6I;!TRXEA3QhI}uPoYQVRh4#k3@TvtE~;~d2?78RIR2`&iqQ{Fqygi6X$C9-4(}4?DkddO?8tO^6Mah+w&}*qe(0+Jb5^lDY@!9(GRwTaG4sPuP?7v7Qokze-`5Kk$vJ?hvFyJhP}iLLck3lAHnR^iv4;CEciE$Uvf4crOgy#bBwh6w=xBddXG$iP_O586A+PUifXF^aME4(fx8c^gF2MB+X?5a+<Jc^0+`EgR4$M+1iv`ZD1GVijW*B!h@2|)-aHCaQ4t%{n5I+7*{Iu{O)$02+xp{YFAeb}NG=G;=L-*E!iNOyzAoW1=`2`^W(E}MHtmM0Us86gX#jdx+1ey+<QO=W#J3EXk$xblDAS!&ky-zR~{Td>n!?9$}))L0BG*yWui`|A$a5<#49$@b<xF}i>qp+Twkb%bjVi{(H>2YAj0}%*uny3wrr}X!^^-+sIk0IJE5EgF}pzza`z0Yd(f-bLF{dh3BJjy$0?>tLOaeKy9htRUxP!K%5d1!En7ddgM$TWzo9)Pqs)DOEQ=9Acl${%Jn8JKIW){-+tw&H$oqps3t`M8y6xPdp3W?!RX|GD~Mwr0#4ZWygJJJBnZh?r7%+3DLG?U<6Sn&qakvIASds!`0{oDSuHHUN9r1hjOato-p;#A%(t)*$E2PX%hrodQLZYqUM4!VSffA*}Zna+VDP?!3i;H@gZ|b9cycLNYp{bmB%CRJ+ws^EI<4v+bBF#NJX*%VeFKvMyJJk`Uk`UdtOB?fjO#e`}{(x*cKL%7}X=Lk-6hKs^Y}=}wSaf*Sm;IMq3m$`X(9LFJiy(&jwCdV;LABVyF9f>XquCrMBX=W!V74G%w@<186ZVaPH-gyN883~U`BksIew=?-BJ`-NQmh5=1Qv75Vr8mnNskXei5>uWT#HC;g`5(lLYg7J|-+5?saYy~<yYIJQ0RO!7farc@fOERmmel`yJ@{9b}e5&BrUNGI)DvFG60Bu*s=^`^+gj4cjz_NvlqnQO1PK&9IQ6O)0yhKo(hH}1I@E_}2iPSHu|K<cXq?Qaor5`}vS$=*ioy*8~rZ~@&b98am448!KhiP?7S0XhAE*E50C<jw_9xC1*@|Fr*{J*!)51N1X15+wU<r{q_>_O^~BD~+XtxqB|$sWNT1DlFruMKXSKr(JX*-`ams!sw|o2TGG;|*9+h_me5yTpHHWK*`gh7oxyNLb{YIoHCuAaBm5?@@xnFosUX#0|K&62bz?j1jjg<gz*oHgFKX$_g(?cDf5-WJ<5tP(>8?rL#Pkglwl1s(9Z;$WgG0Wf_bsC9upo=O$1RV;UYi%3%oeDZq-Yp>ouV$}fG3`Q(?gMUbq$Md}1U>%eyH{+4-xN4gC9BFBr1fsui#`%n^*25==sEFSwQafj)XZ3OU6X^gBj-dE*WGg{cWE9hh{P<W8Oal6y;JoRy<`*V=M(k&PlzpT(S6TiP*pUX*1SbRK{`XB>L>IK^YURrJhT>j#t2b@+qI+YIKOF`y}W#(1qe6e(HBphGs%J#MKz{F-pY73^m$C0tq78&FmPHHg97%sZy{D<G7>l}Xy*@ZUK_+@Um!w|bXwwFTp{YZRF9uAft?&m&CT^%H%;af!-4>ODFd)<Ftvf*kw5J8Dnz%U`Ri1d?6{Tgw2UlENl;_VDZJhi2URW)*KAz9;i$U!)dqd4Yk%F}=#t%O$UYeiz9*`JV(P=U*mWejQb<sMK8Czs+1S*c3`>M~e*=oOx6huR`o#Jfq26&<fxF%)DdgtA!{`;?g~EJ@Zz@Lqx(xO&1g?Z%c(H>Ja5Bzs749w5W5pbx1q6BwElfNZB3W&aSi*Z)v++K#S_WWt<bFQ$VX=z9EO@wP$_cM%?RNIJ)+wU-DJU!pQx3!YMPsyhXLkq5;ODtoq=o}tiLK&l`X-ra%a@gOHs<XByNM%|2!7@~AT!W@Fp&eu>2Ukc&agA{Gq278OfTyE_Z7GFlwZ`p3i0~HYhoMJm`ltAM*Lm)71mK2G66%8za`nKZJLB$>-pWRFaT;9;r1gHNrNj|u}!TL}$=9y`nt&cyW0vdiiKq-PtUSDAC;81);122%WRb*yO#bRha3d0G+H|42&J3JBp_hty{nM3h}8FwJ;eI+W$G_ZqtvX_Vul`m}JRBgnDcpG#8ZYeys!*BFmK@%k6Znm#$W=hb%qom5CEE!2E6f+Et=jM^wW;LuZylzScuq*dRV9rRSGM|rK9gpY6_jhM$ULc`-eAk-00|A2z#=}hnTLMxG?isUHD)I@LfAB#cWS@vsCS7ht{)ZlfH4#N4gGb{KX@2&rB8Q1iQiWll<UElX5*f)Zylc)$2Viz{YM;j^k!5UA;q)Qlex11DG+R-`@qQ1-AYJMw7;!gYeEXc-D}n=y<uhPV%~3D6R|~@~WC%ulb_qwP=o9AZ7JS5;VpJQlhA^pn{ImlR)J-ou3$}_1&W{@6LH^m#gy8*(9PF7mw%jP4Vl#;@Rz%MIp1lDB|3ify{M=M)P_)P=0n~ggmV8H|?QOa4?WZjhszr#s%80&#xmX&569rz%sSZMeV=UCdKvu%UukUF|lu{%i!m&epJ~9s|If~hF0<%lZ5|U4@*aHYq@Pa#Y29xhwiew3_uYyi@L0@V}!tV=Bd)oFnEh^MXKYGiV*nakLf1;PGkt^&Dz-|Y<M3C;~j^7M|_$km~W#kc;Vihn;nB>$Dd_D+`#NqxcxzVq1icri0x_;G$8dF*XKyKU2+ui-t98uSJWdvY<E!BMk3dGUr8ORND-evJC4T}qQVE9?PzHdrp_ltB^4ae-mW!Cu(ROr^#hvT-jD0Kn*qwF_0YLbq;DrR1ofS1$FIwxS5szV~(N|A??_ZDKub4tBap*aW+J<|TL9#Y&>p-=)qYnP5&@CEZOuy~0;1ipc*S&UJnn<0Y4**W=W)VrCZ8#%GlocOXPTL>AO!1Rqb^i0Z9?Tiv$2@!RceIto2%<X!-w7lX6#e`-EX67zpwa^^#4*00GEOwLwmtZdgnNWKBL`)J$5p6eU7eNJ4LUBze$sf3jbLuc!69LR?CD5#M<K#~>b!y{sSzesnC+XBuXF7)~Tk7)@t(jUDs9ZT(4ZN2*Y69Ii&O2--IS<lO>@ig#Q+v%2JU{YFPcg_&`b|HJq(udl$&QyWq$@EZk>W`NkVwn{f?uPd!b@hXwt%k)lyKbb#+}Vv9}HVlPhS*St2{Nu#-nU2)^NxYJ?cklYhPITC;?GEfDnJ84I+$5CQ0Y`tQzG8b!tI1UJyG#pnQ7mT2Fr$G{csrUUrh>bd)E?5uvZ@{&qW)L)V8or~H7yrb0cU&$PuX&hy~)^QZe0C&f;8R)UO4pEF48VNaNGadlQ>Ma?beZ@H)Mdg0R!Y*gRLgnG{k(NLJP2!*GnqYu~^3&O>QLFqvAo{_G$$5fE_jx!w3hBeZ+xi|a~blxWjAeM{QGJq7VOjTxrzDF@k3fZO|Pyc!8m?E54uv+oudT_xmNTjUmpP`pw$&%Sm152)L?8RP~H!No3_uwiD<Jb7WXkQ(9$8kUYv^Tc%TH`7=D0r=c=G~=W+m>xxW4A~qp{;YF#sc`bc;W6P_~Uij9Y~T$jIUa3Jt4WK>TKa`t>A3!HA(=GYwqe~yZJHeyfhy5tqfmOCCQzTE#5{+drDu76>^jYtS@mMdL@dH%RtLYsBxR`lPX$b!hYL`_(s&Be4${WN}O(lOSu{j?7wGdqyQCC&&%*&aY^5m+d5j5%nO(3#UhSZ?PFRmQ?{jsOe3c0hF@Kzsn~Efn2|CRY#=wR-~8g~LyRvlb%lCOi!kUs1q8|Z=Y4DjaWSB$R%EnG&wxuScYhxue_Ua+1x{!c=)xv)aFHSgZLVR{qJH%hbpI%=*Da4z{9mfo>r9<M<4dep@U%F15xnaS*X3SDpp`W(4vG^DhBP2qU#oYXH}SR-7xP}wWDK;kH;$+=Z;CN6JE9tRMj+m$D1~FOK&#biq91)p?9b?x7%{^z&JXxsfSfZ9#lk-lj$TNmTHW;VoZ0^So;ciZAzjfL1Vg35mBrlFPvSV7SPuYuB1fF{or&m-JQ0kd{Quim5k!Ro!5pFx$BIf~37`epr{S?e`+R1i$VwxLgCFxdw(aZTw6C7;LIdvKxi{bS=|60TP>2{zp<=(h2ddmf^{kD4MZG|MVMsOohU3Aog;7Tb+LY{PrUQGP7m(~{<e&n#X!I+RmR#mBQO+m5l9UesGXaBkXrL~Tbn*p`>U`LRF}s>Ds8pAaJY>M;L`WvZ!wJ;`8kzb;RO=g~t`9vC7p>w<#Z!cLkql$!IeFYU<oWF~$oimY5IJ9J%f2_Zlu#;mjqa*_e`y{-Pgo@AFjSi6UU;H9<4Ahp&6OV=JT&#><PW0x+_J?Pdi=5NP)s1Ds%?7496J}E)yMst#SzWsnOcJx{N+GHn?52b+{q=SwRUlyz^2;pw<`O%oMr8Uf^Rm^Z_K!Q0Eob@8^dfrVE#CN$b4#*&La;O0Hr(9kr@O9Ho7zD#&?xkZ>XUS?&R;}>n8ym#4&`C;vq0FMocFGU2>|B$@08xmMt!x(vI3jQx?-uD$kJou+c~+d<ImZzgz?(sD$kK@=7_pydke_dOQ?OatM?V#HGBor-06@@s!WeY+`yhFWs|l;QzoH&ml1D1~PvJs=q#thYXk}K-FAcCu)<?wmK0MR7W8~eMW_<tPvHoRD~a{JB-Ym1<*{3SVpVDrC)^@LsA!7MUL+-rhM%pRqE`7ukHxM8X0-=9r{6qyy|u<UCRqQ+svDC#NEQSE}3{aH03Pg**IY}72(;5O3#y%tXnKuCh%dZAbwxpnv<HJG=kVCK@<qR4;W18wtJUlrQ-V7wE0ESEl3u{gcHa1f|j4&6xzT2+vWPwN@$0x(PeP@frEE>YQQM<C&rTrYI_Sy*q#)#J&=`Q@~C}k2diK!2)m)sN-3E%w1I?(9zmUA*NL*RkD^Jp0gWa>@oOSii8b56-AV=#=JXCBVE0NBNG!tveEJuWr*L39Q0U=j|C}UEAqXyIJ&firc|l9S&4R=7Dt8+_FUS|_HJ&m(_AQd|iE(ggJfywU{Sw`mM4YcCF#OGY38gEhpJDz%Ze~Wz`dfqENS5tdftk2D+rYZnbhH;ExTik{|IllH$dgj2YLPjJOa1Urr6aO3eM@gW!^D~*v|?hx7;8|=Oc*JN8i$fcgxT*@Q-q|*Nm+g}3WSY&TwVb=PhpmNDHV1ceE^50FwS=J@8+;D$wrrfPVvasNbe?VU5P`e7ol*p!Ug-C*n1Zb)sN-Y<yE-$)%P>h_UN!WmG6kzAUC+A56f712?!>qw)R-=HslkkJ65Fn1A%-c!qAey7qkzR4_whm$fqj!>DDVe3ue4Uxuw33FwsvxX$_e5e8ofQ7SsfYt`r=H3l4n}4*h`?!AU9p$pEAJ;PM-smf<62oYjxg^qV(ty&jLHv>~wQZZ3S=sB{x@>k>JbH3%oaV(;v}T$D-s;|IgokK4uJwKxzx*?V_#<+KSgf<nhOn|-6aEvdZ#F<n513ZkwSO4}&}pf(4(FCvGE6XgzVLyrJnd-kB%T^;k2Q{K8u3t`f+RA@CGN2L|801;I=KGGvQH0XE{{u-y)ytJKTNu;Ms01?aiFrv}d1>WwmkW>wNyvW7_38$H+Ng`JPBR0ftu#79`U6(EntEz3be3`x!Q;bLomrW_*y=f`Uyi?Ot#dSjDDL~MDV>qfeRxUilB_s(U?xu(Bc{e)O>ac{*BvyjtIfQxE0b9W;Og6cTo3W4v76j+Sng(bbGRGfUNcf-Kd1S{C46M1y-nOy~*7?THl|h`+H31Aa!Proxion^1zRlLBbD_7AZ>b;C)5+$P7izrRj;lmD9W{nzuC-I}veJMz(&q7f6t)uxj4?_otW@1|lMGkp-b{*-?=m`$-;&3UcPB8YR7@u6(cN4d84N9I%=gRdNoQE!X(H9hSVFeIHfm(X4wQ8#m?{Tkwhv4q$TVi@JWRj}ZfbkPPFKFp!T9;nvCR$)#-p@qfTyarU=N9Uc<8*3&ho9Uil0UfL5$H?K$sp<%&TyTACq`P*S3w_Fhx`>GmatcPmz}bf0%&4Qt3>)1d^LfpN&qttvUOHDc(Qa8AytxDW`S#z@(glz1S-4&^XkX4Xs|i^iSE`GuMs1wE;&}rWYU3(n?QVjlc2-JZ>x?6zBPvReQLU)h7V9?<^Yp4OR>n=-_|I0q*~G)IugNP9(!#=0sRSKG31AZ8#4fx-o=sSVKCS1RT(>oK=@wW^hi+S;&TSXX&!h`akCVR>x}pMG%1$B2IT;*4jiW0+lSvf~7VuBvTni?-d(Q9;=5<VpZX)j;x^#>}jbZ>D3yN+%t3pxvg!IdZ=88arTJkS{K*4$#j_hrH?jSa0Zy@!K($Gj#SyhV!saL$v^O>h&RK)yn<r3(syF`Mzo5U^}<puI?Cfq?BP74{X7_A6$ypj_5&y0{=;BPy6L?qWS7dahL3x)AM1088E73g6AD$Z-+np~eC;0?(!Bo!dUL=;WfAunZ>gpzx{1wD_fFgOGTm}$4487nKBE$9jS3Fj1(m3nz&&s)(v3=?{yv<u9i~>nHVUj^`8q2Rwn3Ee3}gFVL_H6^5u{z8V+iN?sIQF#XP8WPUB?1Q(|F7P5|ENrpU6)HFcf!R&Zr$<oI|B;1YF%`ctN!^(*{)|v;_}P2Ecr{z$niz9VJh0w%^I2X$qnEKk|H6eP>_h7$m50+y(+7#DD0grXQ-PS$2@Y1o}fX$PHF=&TC9p^!G^`4N`rwB?zHPN_gR^YiM;gvmS=G5BvEZKMMQD@=}6ltR=j!KG%GwHJW$7)7bQG+`nbOl+k*QJG@RdNmxCQUYZcSDL`@wZD_a-T?z%sVO>Zw$)#tKj?beBJ*UV>uj{Qx-?v0AVVtOyOEe2EP4)2bK=5Wft<cccIc?<&Ih^`I&vHlT^|9>2@N$^}u_=c$A|K%bsG^{H-=TMf=Z(nYl>*{cEwcD%4~gm>Gb2rK=h9^lLmLKPvrH;QmbFEK^g*fEW<{BcC#3zK=oX}?*`@ev)uBonrdW)F&@&m}QxVK!*#LpG$jcWeMtCC$p`&o<!Eg!I>%{<3+&gZa?0a{iQcN?4NK_5De1`_rKqI|7QpqtdBo-Q{Sl*vgNFIJ?Ku>R8{k5ho36G){rlZTQ0#Z1kG)~cqnh|Dq)JLV`sBv2d9cNpEI1U=zA>HR*Z07+aDUYRK0{auKI^w%(KzODKNdl`Ok*{+_pMwl~<`^Z=p?m0|dprV)_5jMnmtsZY8NVIdX>-pb4^Aw#n=z2lKClw_MJ2H{C=0EhgsDmPwv5+>z$Q4&yt`(9zI`t}e{Gx!7fV)L-Af1zdZk$>a^7b<V3>ldt#{@q3WasHL*UhG-Dh=l9!QShSaoW#G%JV#&z9r}DhNV59)(!b@LI(1{QbrlZ7!S&g@7A6fV0J(lwO5GC%F(N03O%1IvUjJrdY^Q(b9{NVSK24VRtTXv2-7+BJXGhr3jY3S&@B}>*@RlXQCi)uSXtF4Go$Bk9nb7i#ogo;Q82UIjT%kG_T#n!mba3Rki4_JD&<>S8d)0kdVwJ|F#GEpX44rvz4_9?F{7jgOuV&Z;qGk)rAVm)%c1;_JvIl!(}CdqN#}#jkk0!l>F&|o^V%zF`iLNfLj*fXhXNO?__aGy_0Osizs4(IMyQ%BzWv;CpG*q3k5tjbE=iqW3JHK6uLJzZPT}zsmT|7a}3RD!C-U=KY-~y(vnc{YzKsnlfnUum(?T{OJicddd5+15m474d{GJiIvE7_n7x^fq~8TXt3x*tykJ6h)YeQwCJj$3ekHF=K3G7n^MSVTNpfts?0l~m-YF0AoW1YhHLc4Fqp&x!r0X$-_&lc8tay?$`Bh*d`v)Aw9uf@ONgo05fA?lNYB}|%*>r_TKAoUM_0}Cb6+1#aXQ}l-RZh0aDghJXT44{o_jKBl>+e%ddgZtusx@1(@$58obIlBHkJ)YYv2RD1H1$=@3-fo^7Wi~o)=X`7#&QMcgUS=SQQ}iRrY00pm`Vfg0_k1CYghpc_xdYe%T0O-PE;#`v2iNhc+h(+%w7nO{~IR%=EeiEDn{;WE*9JLp&m1}=GZKwsidwB#T4p*kCL2)f&t$_Q`%aXVNNhOGRs#iM5}FkGWo;7MT8UtKup?01T+mWTP>Y_`r8o|#UGw%OoRIjo>k_Hu8mWjMJ$cGh`1WY+gmpt$2F}6Gu-(*4AxBsQw<t}+x@vvbL~xh;vV*@z@yn&fiut|iS{8t2pT>`fPn=vN%yH=v$CUnlmfHf!^6^^dCE9u7Nyl<^bn}0JA-y*V^DpdB4V(ETOq>&cvh17+w5GkWLTg=74^N89j-7?n>kpr{JGRd|7g8!Bngmvmqsnq<r3fU)wY!!)ulrO)~*5Y;Kd|Vdg7$LFzjDAOB*sjn1?@(NOd(=k|y?@3yQFz#ZrW+mhr-9R=()eb;Y$1YPJ{Z#iBWt)M;}>W(Z-|yWErz9PUyF|3vq&;2RB{swabqf1{$U#PC82AN51HPo!&S^5s7z`Obcw5x#`aWnIvh>t@#p!Vs=!cbc%*2lrG#-Y%GvuY3NbJ7oDEoH`ATm>_C9f7dwSmP#_nbHwrSb6eBA@XO>o{GB<RuK$WX<=E<3#bE#@MNE+wc+OZ!(t4ikA_|-Aex_B~gkT5kf0Xh}{6<~uYbF_OE<-3R0=kvfhGixtmxs$F(&F#PuLnz>Re35&K#|&69wlbJPF5K@gZrUdNwEE_#p2Bdve)FJNLzfGLo0G4mT#Q1G~l#5Y?FPPTUy31C&Ax?u2PYahIn0~XkDRoL<x2ZpCRiJw3i7&FL7kk^U7j8|7tSO)P-5NE}Gjspknp%U-gqECwf8!$kzM$dm)@Q<H2{`T^U?csFlMC%eqsDHQ!!IaasN{TE8*#UQ!qG%DERp^(=j=V$rfNWW!QOz1>q<U`jn6^QXm$;AhLSV^_fa8_0|+mRdwgy^C(t!&D~BOz5;;j77rx#gZ7YW#@m%K>=UF&OL4iIZ&=bmF!24F<;oQoYA0^@h-QLtzkD~`$Z$xcFsdsb=K>PgOno*AB|>f+|G!W$WY9ir30{_%{oj+m#;&-yVKIYq}S1hF=FA%`%MBe7#M*>P1P%fVB}wjE^Vf1MksRRGzVgn7XPZB03vV|?GMsmwBBH}oiF#ovx}hs2G3(l@I@b7`l#sF4KfSz2mnaj39$L+Cj|`il?hXsnL-nRUYmXSQ)Hiz3K719+g4O0JX9L&dVq1@fFQQ#dyFL|JtD#GS|K2gd>4?k82ii!ZUf0TIdQk^ok@u0ilkBOd~B8?^3hgM&dTeVsZ*<9L>w1pFoT7N7jE#6VZ2=Co2q_h%tVbWl_Q4S98}ltKo}p8WRCu}8x=kp@si_#>&FWE)j1;q^|MThVS6hHeJCZAF<&om&+|Uk(W!9eLqW8hMn~0MMy5=G0<pkkcgYuf2z9!6yuGCVSTzL7M~}YZjKICKmBD`BvCwhVf)a^bh|sm2*7!KRQb50`uN7uG!=EMb0dR5#G3g(DaLFwyVG{fjH8viAh_LJyl1Ir!TfV|rJ>^JO`Ei~YN`??I7Q5aFx7|LROobZ~;zK5ZidK79r9+juJD6k)?O2`&H!T=!ZHNn_B4-Q*P&W%Sl?m0lW-d%pds>=v$%|g*0i!Ux4>#59;gBk+NV+*-P8P|GZg_xq7?p6M1E1B$C^^|%xR9n+ZCanf_*6Z)GzpnG1JCKyN>~8D6I{#_Bi-N(srxYC85cMECpf>mW81ytuvXz~3tDxCI8u||{{M@BaswcYf?59{?SP@xC|t3A^3mbLW~fX!CP7ePipW{eE)u$U8Ct<tsd5{0&v0i_d=<~{vE-Bs89iN@NsE*qb^vB?a}D3Hr~mg0Q94G#zD<Q|5Ww{bVI&LOEpv*3FfFeyiE+TE11sb6833&_C5Xih5^hwVavctT-@CQ6b444d_#5vdg?{+kx_;fc&rHMHz25R{f;q9ICiY1QZ&2Z%^$e~<U{(m{5)5Z^da}9w9xQw7gpJGKm<v9iHfi0x&bgIwAuvQZp>=M9*C^SXKFp@g3o2YA7qKqHgV20|8HPIImFh&2>w2>@qy`x0lz`O7#GdJhK6pa*08xT5IVL^|3L|kQ&1T9J1m&^|@4f(s+9Z?ep3QHoxer|QbnhVG-ndzIgHW4P8BL9buL^+0x6_LNX4{e_4b2I6;xWY`&F=Dtzc7~S8$}<=R~f<KllRT~bD94g`5V%Qkd1bIi2vrOYHjdH!J+sR->LB%{Vh0;dqJ%mxd0|paYdNrnmK177%imi9$IOw<rhUG32m#TLRu>Bs*wzm2)DC%*n^umP{BIE>ibdDJ}*1#YaCGu=v>vnizqeARlkG*{b?E(ZwdN>3T(YF>tM?9op%<<hvz!LU{j1H-31k<sKpZm0|rublJGnjnAK_Oq2$C*ONk*mSMg!g?Hu>||Kg0%(nQjb<C_SS7GP0$#bVFsc^z!869z(mnkx#{@`|?GS0%-!+DpLv^eqxOm0RJjfDj`}JiyMsmi;=VTZ&DxR0<oO&GaJ+W~UyICe7{(Xkq)sX^npuh>#B{H8D=a#>Zu<BZ*z85Sca8D=b~L65RRV3kgI(5#apVMCfW97;?*v4AV;QM<B%-W|4JuOxei=W-BHf9;A$+f`asdurJN}?@~Wy);Gr5R6LNtuj#?J{k_^*qp57U(ZFR<$|phoRVwmFFlr?NCpvt#Sqa9YzBo!<k9P9X^A)cCmW49rIaN=lon^ax)$v1Y+C*gj`Co^EHZdBBtD4YNK^qM~70iZZU3b5f7V1431YxcaDLzhQzq@eg`+TaSlfCw}bsTz3R>-|B5vxhVP&%K(PRRg_>p-X>nbei&Ze4{9+rpq74t|`uIz1=X$#%$^idyqs-)`g4D**54f#I#y`KQl==~ntWtfRcVjV1a@3aO%Eg5cT0h)@l~gtP<>;OHdI*|(immO1vCl*0v2;HZ*K{}w2o36;16$+p7ROm=_Q+s|3YY^=_&JCt^p64$`cm$9*4`&y6g>nhjzK6^E&ka81y{r_UZ!^efAN)BB&HdO}zKVspw(LYyXOW`X18%cg$79h9<%xc>uy(vyf0pg~8?z1_`)NL&sm)8Ob2#R!~usN==qQGez08WM>ib5F`@eq<QgmrN%?v+ib^CHZgse-2*5-;~-_<|iqclwP^2T~yk)sZ3Y{xe8YG|who!6B9oQ%0TDHo1uGt@Dn=qg*<OZAunz0?!G#f?yo2mCv<|pF>FzktmG?Qy7PMP@qIUj6Tgs4p-MHn-I~$3D(dD)(%V=(V6pkLK7dDBrm)6uU>$hj^(f6_+RFB{OeC~>S~f(8)BR8sk#S5aTFv|nh;Sf`$%DHuc~c>%andp5;5}Nw1WT<(lMWHQ>aZ|7BvTO6>-V8Uta$t%np&fNuT_pgZAoJNVZLdx=1`B@^iD#XFy0cHO!%qhiS5sRA^&LMMu+b8#bBS+3B3zy4k7rm?N2;C}BI8VDUX(RipzW?6oQ=imy(5=DSR+O^oY5w>jQo`&R1iK^i=JQZq<kd&E7^%^yU^oKY^zs|hHP=sb<x)UCM?R<x~o!4&7rnHzFFzf>MP^;iy+zfSJELqC8S+<y{4usF19ZBwfS<)`6TGiZtxqr0-`ez%_mZh7%T|I|+^ffRD5Y&mnO9{_}d4J+6BrSYvSXN5CS1m|G#cYC(M;%g1c_K~K}meBeQY9};cODMe&L2PHpLQahoTP}JWq;MDwuI%p^zMsf^Xbz~B59)=RjUVyC5ukKI0}M9659lk@{;r|dtT<sgJu2z_Pi*+FB$Wsq+ry+Ttl^dPo_gpuZ@57t?_F#~#`dDDK|psu#}JM8aluEyg`<c{G3$Hli*)}iQ)1JX-$OicRVg>Z&Q9B7pGG`a8L%1$w_0ijJ6N1j<E4CBeb!c~1e0La99|rh8gSszXh~&7jw`HD{>_x2D&%pHYxFAJS`pM+1e#X`JU>83;<N$7u*27J>)0V3!=5MfAFb#K{WsVj;#<<Q>+2Z`Pvv387&0B=4d(<Yi|p>+nbKR*rh+OxGK_J69JK?G1I`0}rPHu#^ux?W$FT*QLn|fb!=A)yurOzM7hybN%R?DlkGng$LbnVI3<#LVP|WO~5q89MbqvNJ;_<DG&`)p*!LH=%zkCXL=#}A=NFJd|=S@z8&0U}&Enz@`Ef&j)zCl1#t_J14drNno@_SO=)b30uC|>1#J+Vl@{`N_fcOz*?J>$#wk8*)<m&|4aq3YA+w+4dOy)@>aJ<<s{fq#P5tRv2|z*RgC7slgC2|9A6>(bry-Xo-wG?@zvLP;4sF=n-OF$}N%-gQ7CvbN3fi}?#x)NRLFnY7bN>O}bXPg>Vwx)uJxghXsYl{oYW{E2rzd><tS5eWvBhjtu?*EGR*C=Qzj2HrSm^mXW4pY!F?ERV!uRKyaH7P%7bL>T0Dq#+D#twU7=z`b0i;a4UT_!-BcxbIOkry505jL;HqG};2e?u0T~+61iyuHzgmFnBn`TM2-}n|l#h5l%S91u5czF=sNFsbZ>FEg{h!(bkQa)`P3{@YAFp&rgqqg~Mej(U5Xu3I|17e@VlYULh%9+%%b7ez7MD1M?=-(EMJ5FUI;hPUJ)o{ClBjQh}y3v`PMyl0J0~7MykySn%+x4&57FidW-AfR*<mBFMj(w%FQ)kCF&{c_AX+A-C+a^F4|VoJzX)o2RMS!OhoM_cEw@#1<4gU<Lu`%RSLf^R(%Mh08r%38x!FR;fTts-z9Zs>RGpk}*vSj)R3qLW-cuBgo-z!DFB`?Nz&GO;=MjKdN>r5)(tilz%twhQmZm3jve@3J!qbXyw0`5C6Tv)Ya{)k;u>Yp9nvpj1pKQb$<A4->Z*-Ab6G2&FAv1eJCMyDlL$Q@zMFz;gc28_%2qUJ46A(Df{P(4Gt26h!9c)`t|K|wp5|k#tM;0^=cuVPhp*vBXks_o<?V#$yV@a{->Sp&FGH$yAvHlOTPrZ2_vmNjm*iI0-ln)Hhgb6L<vm5dgN5_3i>i6pl^gRE2K(loDhhFAiT#2fyf$Vgr}RawznoLj22cAFl2DZD4Y;Fl?@40Iv>M?e8h5e3h>c8{ipr-b4u&Fa;)xO-FqZLC2l2j|KR17N-Ld>p*=v(L-a7CYfgn_tc;1Q5b6_JrxFS)ls>C`UupgLwYqfr(fuQpPkp-o^H)F-RHU4<!szT+r^Amix`a}?oV6=gV#E#|q<lvtKgNe#vPjv2Nj(CFhiNJxh4$4@HY((RmLavj9q(n0P)S4*5AA!~@t<NDql1>ZL-9a&jjh?W#nvyKoD)u4-Mh8%QSKAEH^&72<Tco#Ym&vfV>8C-=6m?>wsq6s=n#ICHO43(_{x1@;gpWj=W3>6GF0vp00RaJKoX$a4O}x`iDm2ExEFynqk*IV5QXVJPUi>|zyMX_N*cdE!lt%1K&k(>(rG8s7n~^T1Rn$AzF=T*CvPDkAx2yQD!i3Y2%M3^7$pc2Ap!DULK~}7_@b<DK6jj9$u&t5Ol5laF;<`UIcVXNU#s&e>2nX28WC^<1cRUMw$k|)&idToCWvs8ON;FJ?_tmSHA3k9u_2tc=cV9$Qo4fxulbDf9|8hMKyWB9fMfyIA)W5jKCRLLYlUBZHW{U*GP;x`M4p82e7cVG<$C;Uoz$^QS7Y@k<%DiAD=lSa3(>rxRyHI;B#cznW{8haKIq;2s+931r8R7gRa87{dsgs+(I1$5Spf-U+n;P@+m5v#N`?5StaJXum+@Iw8J(O~Cb)sa0gjGcn_@AR_PJ=jh@$OJx+D~BrGwHmVf$3k2?<Q$#d_v@!1#ccD)@YF5hPRs<zI+7T|y$Y<7Dh7KM4IUr`l8N!C>{>eSV5LHA(lWcIvr56r+QwpQfgD&bJXpZ&X&+(HYemEriX|*%&gl_Dz@4v~5ZXisvJ%@hkO~?lD2ZS{UWSPk{4D3YO4z^*}(d2y4VDD0thqvTcP8*2l7-!+x12>8a0|eQqC&jN^a9$=<y<<vH2P2(=J82oe2JpH`vPr+M)i#H;bCyj$<+{_ybO0TH1Pht*#?Zy;~2ghpV*A^hrN4{HyRR$5_{@?(5jVMF>JdUVt}HY0S3h`<^AO^r+{V@$Bo#=1d3a0LlxjX+)kM3PXcv{QQgX(xn4+Oa-LHwNzt7#JWTpTlK+(?*A~-%8rmQuheoBki9MR@f?(wN43HR@#z6$uEMilApgR9|)+xPb`f<;gn8ioK{X})F<_5bEpJS(f^vth2J~E2GQ|bSDpzY5fK)?i<Bj`63Y3_5Yb_E{{P?ep=cI*V;+Z%>5DiaZljwpE;L4M)0g2kf<?q%3`WW<NDDEJL*>gSu?kPYzMa)Z*l=<0bzAU}8(0f4%jw#ijb$=%@}w42p(5s}8#U$U|H9!~nbub;b?yfhenJ-CBG-)0E@ipsk+wfaC_EhJV(aJ=69renbkj{Tax~nHk5DFh1V)e;Bxh4E!!U+S2D+A!t!oU+Ng;;D(LJWK8XsLDw|j?lL{6%B)eRhTjn9Lu7bPRa)2--kxSkv=!a1S0>Y|2vrKuu>805q4sndKv%6sq0TUl6Spyv|Zt=Ke+vG=q+7#2N&&3I~;iJDq%7H*mvD97<`r?cx)7cq199fc~0h`~7=4;v20LcjPT)Dw2c*gj{{e_f{~g8+DA@#%(^<2cbp>g-}Z9hL89$H{_|fODNYu|eB`TnUjFnGkCeT)``a3f4OOHfMK1Gayl+-VbcF{D@I$E}Y*eKEr5O2w(%pk*Q29MY<ZH$@-crx@fSiAAQe4KjDLg8(SiHcbA*FpIe4*@iIJUJk$wyR-Yz6@`Hg_KzvD)fO%Ns;Z&Oo)koE?gQL-Cv_!*V^ZBqeTe?#9dw(jbiTFytxaenNZ8R(@8ra|};B=-lt=aQxWRX`!#zo2pzhZXgR+&qy*4PK`gdSs!G!#wIuc{u+Vw!%i!vexM%7MczESgfe7lB1aLNGa4s4xqA!XBj#t>5QTLJv<z0|bMzt<Q{0#^v!ll?aQ>axnXItG&oI%599&4V0F-kp-`do0uHHs;a7nng>qoHP27XHIGlvo1CxOR~0{F*R+2I+kwmj+X7DgQ}gN%%XOgo%U}>bXsQOEra`#w1I%PHFr#7B@Uqul2DBJAx68xwIP{$l)@<S?4mP(j6?3R$c=G(Lhv73Vluv|mIkbVVV{sd<-!`#mkdSyS;h1O$7zVQ@-<OGu)DlJ0JbX168;ouVX`MeN3-8=rhR(k=sJh6(8n)WSNVIz=E+!O6j>@#gQiTB14rco1CjK{Itaqh6CR)=b9?FEHV)!@-)~1cWK3KR{YG}B)ckg}c_AlM=X?trlbU5Q^`vHu>y$1^wHn3oLL=~#3mb6o8%`8nkNsGO+N&MDm97!vKa}&Qcvjszt7j#ZJ3kP?DYO1SyptT~0xV_69PhP;qQFIHkj&}^Hs_JtYmnXkWf^wdQo%KGlN`*wNN&-Et%fvKI?nr|MJb(f0R5VWa{c6F#Ywo>ORkc4})2^xT^XNf$qpA%aRhBRKb_U+95Fo*uF6jg!6$QAw=QOx${b2^;)+8BqFWsu=y;4#KwS$G0005j^WELDS=yew)BrphE2}4UjFb&-lL9LO3f}$kKqTjjgtS?6R4dbNFX@9qM=g1uJ5j@7~{t%)={Hu1(9!B|)1o#rlNS|9_8uI=S>rN$gg%1%E6_d&upRZNB@7?%yFAn6zETIT;oQF{YXT4VxtE!4(yuR9xzOJLf`*>^JEm3DzQ{D4C|JQ$-KaVzMc^~xH*4)&mlk0IsSG0CCeD7bEpP#kP*_!e59KJlW(Z83dMU_O;JZryUtrw?9R8y0pT<6{DB`{gI?cflSq+1T<MhYJ|*YOZqdSK)Hq@bXXF8E`=r_M&>QnYj_-m|xzi|L^E9FU|(`+`D|{*a<W7Y@5~rV&pUEysB(9Twwtn_;}&N$jpAsY0ozpQ3N7j*X{oNVD$X;K=9wtkwtp5#vK*YyDn%kFtsXNH{oDmnBg-9+;*dp34!&=RI2vQ51&44|^g_b?h|I+Gz_~J8aOK1&{V8ITJqmmXxk916Xhu+;)FJTK{hKu7)LMd|5`zn6sjyqCOQB&#0$8`m}XfBRKTswscRHJH39rv9#oPuDwh{_wGD%BcGUv8Xi1Rd59(=Aj<n)&-BYU)))~OO=Fril-7VGRjoB`u4&zOb($Y>n=x9TSrdk0iX#@|hd3i6!lGfZ+zrdd;;>jO&M)Y)p}H%Ixj{78pEs7=(3@_!QU@s<Og(It11wonO2agYa^4lx#a+*7jmAG7>xr~6V@L6V#$f5rIo#?x7=1C?;i__2S96(MESz_quT72jw&R$#&)LDoVsV~<L9b_BhoEz&v4pNQFW~f>eyInCza7lbqf<RThdy#%btu2*5VCVY?#@A1iq`8#|IxL`X%#v#Itua62ferM|LUGOOBv1UB&d=`*6|=O(71N!ki)tB=z|Y>xUGkJojxCw(aY&BdP-9+EKR?yXF4`3B%L;9mi^o@TP@bd)4F1q2y4S}*sgwJ^@sjomf7h<Cu5B4JL`6jr}{((XN~=kLM$u9jlu>!Fg31D`t#Ko?&H9`8`8#nD3t3==kF22b?aL0PPRp7lS0r}gbcbcPsuLVq2WX9s2moD*MnC@Yj7yPB9!i=>o<DjXmB*RLdK=vx>v>vNn-DjwBCh1D%xmpTtJDc9g<j*i0S7;#*rcqJkQeG#l>^KYsAr$&YUsJhvL2J5Qd|RxMvjI<anCcdTxeQQ*GU*iZWp)X13Ub4AT#V(i(GRQ=+%Ia1=`Frl?DCD2k$5R}314=^oxpnu@`~AlS8RiVog`h3H;NerM5M^)!4}<BPkus$dQn4mYzytE^`}JUs6*i`8t={5ljxQ4U7;I~1{}sPuRFIop69qc8v<9+HXV;dnS4%@aM+K9qrolS)v9=kZcNreZ<{W-Kwt03!k-FaiLA0LRug3iXm0wu9+??=!5bc1<ydl)Ei0lnC|b={m&nXxtvCQFFzUG4p<EH4;enN#qjKMz2*$(o@dDLEk5sR~bqqI5hP$Pflu7j~MIb4_Zi3|C|yXb$L9~dP&k+KB+=PM3dloUsPFzRDatnxGhlV+n{)j?P#KNz`)41umbL*rrU%~Up7=l+$zs*3Zqz%`+Ox%78@QZ9Ns{`+T$3gz??JB5}zJaB8Pc*pV&?ld7)6-gt8$z|BQe6pO}az8PG+CbI1EoV0DLQ3&>eEaKQEhAj+kx$MYkct{6<~LOTX#_kjXQLn3n~)~IG?fQSd7B;QW4Pl(T%9cYK9oJvY&p*HVGami2UJ8Pj$uy8}oN=41;`*Gs;G6E$C)S!<@=>n(m3Da4e&|{G_+Kc!1bTh~XMAO&hw;{>EnZ>rPUP`0k6nfnN%_sxE{_Hw?)WkD~rsQq5KQEJR4~v?hjnb|7A`>FRK~U{r>AMG-6yg^oR8oqb0^U7_Bliqm0g$nXG0*VY>suYc1wS4-3|8g~xEk6^=Mof5P6#$M5RSf9ei?^SGW1a-&r~_h6Rl&OO&{7Nwqd+}7R)+zIux`C(J^t)u~BN$?nk==q)X&kC4sug@AZP06MK3(`v|FG2_t(Kt<S<c#*56^D~T=)6vkx5H9<%{F%0a3aQy%YrG##ynZGeA4}pCB((sy+w9cs5y6biv!%*=QDO1Rr>Qy^vtc|cInh$WVpp7aaE)|ikb|&PgU~kyK4nrI^5n-}`H9|j6Z2SLJoYSVd!Pyl%e!)bBPIlwhfeHeY-v_p~W7qCvng@qgNj(Q!3sBFmTx)IIlnA>fqO~Ckh(d^-3GEN9OCj1tMZa|KpK)DjzRYXbL+h1HnJY!(q9Z_uVczW<Z+{V_rP~vWf=GAc)q>#aSF-4Z(_1He85xSFsJbMe$UTl@jfeD&75V0|DG&tM1|pTXBnK_{TUa%?S6l$YdqBL(nhcMZ_Uvj_p?d&v9_5%#7ZCXVnFhc#9-#Q6091haqXr8G3P(_9)+mN><O)RzuGF9wCX#RBEqJba{eCMTJza5OAu!MZmDjcGgKC^Nq_jgQL)A8AKxTwTh+slk1AZdBg2)<WR;E-wC4`gLWliR{fkA5(8h6FK#nM*C#Z2&8zcdSxju{MM7SL{1D++nspiH+@XLWQ}f)(P{B&*%j07yR0<cB(r)RTd$oE@UfodSU<r+!EIjlSTsDdtkd=wx*ygavD%mIs~yKyVFCdp0d7f_br+t4%2FroS(Dt1nTQrH1>|u^3IA8X`$#7W*O;qhchjFD=b}L6~fD+rRm8`UeT@PIm`dZp<Flf?P+I&mjyhDahcJsCG0lar-@q9UUs;s&z#I%cWoh98?G%0+=y*>Zlpqnu_&{yIj49VBn);<DGrww}*%}>!o}5<4KpI1ZzRV;C3LhX;FA{TL1l1uVMMSa&A%t2#t7RFD>XLpnVc`aF47u=a{s^MXKrbLK#DTG>n5XrJ&2kdvR*`F;4;PDkCqscbe8fVE$@{wy6^tR@aNuOd6m~iLV5_?Ab4GIrzBhUl5gIdotoqqT~K4cGK2g-8t;x>rGxQ!0_Vr$3?QYmc_+Q${~PDcFIfb7=_f2YR(;~R6fD-e%T;j%3&l`{^n}@>x>pSNCs8gk_Gxs0IZ*xP*ww31)-h|<PL2iRvPo;-)cq9MY|E3@72$2#1DXzC_3RfOy+P$Oo!kqS4*hMRb-Oc60+HSM=-kX(LiEEhN?_>*E<3itv@<%JVI&P9Sh!x@9Ne@r7oR*0ugCeu;d%rL&98i*;ghbDnsatCLry*{G%vB-H(8{n!9_-FRBO20cux|+8@jS8vW%8FB)RQ4unu=(q)0_`1B_rFSy&#$>5mOV2v2Cd(r`?|9X@W@gKq<Rqc(Tv~{?Gp$*Tf&^@kWs;yf}hKS1!Hpt8#Agk*+;@xA_NG#ygr_gtSP-O`7v+x!$!iy=YZ}iut#qV``Z#gz~f%M?Si!JJ)O`!uZU6qa9*u=b2EJ*B-fE6XKHj~YC&Iqg8uXMrD^-_#5w|?{n{4IVmCh4*gh^rH)V)O&Gjy7fEh%f!1^yE;Gv$(Q|R1ClM;k6voqC60d#Z?(BzeI;7i_~l+Z10_?>X4=9v0c&|UZ}%in%24qDa;j_LULAgdk2fW7E^LYq-rrocfZNmJ22E)t`imX;-&KhQ${^V!?XuL229Y^d-+>irsIrxzuC3V0u4{B_m|MhFN~ini=tOdfKj0Uo8WuJB8U<iV#vDocp&N~ond1V9q1>6uM7lipVH{BU6Lr!Px>4b8NNj@t&|MTW5@RaE2D#Ldvl1{{Ki+pj}Y#8sowAW*kUVNmiT!sB;XXtNiO@HR+fgup!<45IlV&zRObo1n!Clv=09}Rw4!_%3XzOujJ`A~x$QxZw`#*=3$UvF)bHK@*4v9syPS43?Iyw@(k>=cLb@mT)^=K@2*y4sx*M2(Q06R3!T`4~wd{&H^>L|EIO*cThL}aDE>x)jh{z4>L7n?)^0Lfrz3NFUS#2)M!o{r!?Hp!U0oV!3MyK-cr`eK2<ynjXykMnws_(D@K#Vd=2~st6vCgnpWv6wvAyw9#X9mBjX~L(njq{GXO3^;3qe_rgi4Je{3kj+ihH=QC9H0;~*|RH(4=T9yIH}Un#ZnpiePS}NdC7;{#6L^42<YROsAdF_*gRIlpokAl>BBzoK>mfdQ;CED-Zpa|AsQBEE_i#(j<qL&e}YCA7;`(Dj`+-9^8rOi^)_+Dh!lz03zB!F9TNNY58NcXMo0P#MLQ*ZprJ07DX<5yFcN)7s<hnUi)l332`pth9|;wMc21V4CQn9MEF>YM+e8SWNG=aC_gWu7tQ#(#o*}*Gr~-R8kepp&1@USuC<_7OsjrHQU5t!vxL0jFj43KtEAXq@!9C$66KwfdNe_R?K%Em7AlB@aRMJ&$Opm{x4(TA7*q#J6cLniPb3eEZ-8PiXC!9#tUf==_9V2o}6Bbu(Ngp54uNaD&PZ3AGufJueUv1emnVTabwv6jl0gKr&dOt%MHrwBR%}+V=KOykDn4A&0Rum)yV4DAv$ber8;-(WU3BGlQ7g8_4OIKedE2;RCc4$@r1SF+$N`at$KHx{%=vxFcIFC@Q8b13HmF!&AU_<z$)Dk)&M&wKuHqew}4}cm``2;{Yh<~K5^i26%b@LMkebVAFF<}AmPGSyG(S}(1-!?86{>+GJG=l2E3U`lF5X&$Vp+fd5jT`pyp=eHTJj!R&lZoRxKAS4SItlcIDt;e|_7uXliAIp-GNQ!bdE@_892$heM=^@%x{*B5hG0;yeR!|ip3C{v&eXq69r2xw^l*xS(YGm4vj#cQ@#|}RY3r5p-;?a+9B*-Ic-{b@R`g+lzhG&pXPN9~EdVLeQlS39GlnRb8`NLJs4hW8<m;`5!))15VS9_xF-&`li;7j;b7**`-IH#05VsALopOY=$=m-CBoS^+oaUnvv?<)uz%N|OHcw4eO*$xCVgaZ-;x5{C;DXyv3=Uft2M@ZyM{HFI`C-{bpOLM4x;;H<i77-UFt#r3d>01teprRNd+BZAH{UjTw8uh~vkDe%HGwH<gIkCQ4a~hJED6jTE)cbUZ0Mny#BN)h%!fl<Sl)u!9*hw%Ec6|&TX0JW%Eka8Z?mA%GwV@Al}Rbq|5i~PzqQ7FKnJ=z%9=O-fa_L}{k)}FfxC6!Axs<<@Ff;Bj&zu7oXg#dKzqoyU(U>$iv5H>jW8>E;ozq_lgHF-R>nn`V60W=WK3dW5o;5(Xa2s~juCSOAs<$&BOXXg^WzA7rQk5-6Aa0XVwXSOW^b6Ydfjq=sR`}~0-?;2p#39EgNpFCn(I>1tG#JV!U&PSGd<q!QS7?>9DXk5blTzuc}GLj1(%pU0X~cuem)nu$Sxs;Om-%0LUS@JF@#1>*pNL-A#EDtPW|`rYy_5I?pu=+nB6wQV|`^c3}KG^ysCAZ&;So6n!E4dXQ8&<!Gwq=>+5)yA^?QWjJjrUtmbTT#Evxxa_72kecJGAxqm#-ZI`rq!Pt?(KD{Dv5I)~l(eit<E-!&pKpSw3R>4l~9_Q%fE$W86hy|)@E0UTLiQ}^CH#Sr0Slwlk^#Hy$LVN<ta*XJkJF0#u-&`Kw;4S6&4h}${q1KfGx-ZUAgLUZE=>|i)99(urpN%J~ky{nrEuLyt-XgCHjt@!yNQ-dQaTge2vTW`!c%H$af8RJRqftc|XuWADk(#ar9Bx8cJ%qQ#4#^cSJ=)A@KVS+J=->2CKdpG=_z`5=7-ZEXoVl2oVXvA*K_=7{MP!$HD~Iy#D-5nD^zaqN?|{wfJ4U$QN~V8ayOHA|(tpCeDd7G*-6U5`HL!vxx@B8WNJsdE+$j1XzvZ1^S~O}3zJsc$T2fS*RB#H(T=aivz@8Z?ptSx%{K-&4A4E)|x<&YQl1>%E2Q{J4%{y?JwpD+CyS@iN1Z;zi_Vqs1G^XjN{)*nL`xTD-dL(<B8;2w_7^?UZiu)z=P1YIm=7wSaF}v<g%1#cIgv8dwHjlfa&Qr#XlzFK7<P5l$yW%(K)q9|fD4CuS5d|qQ3q`PR@QH2F@kSu&04St%V_Y9%L(N8E2BWehot<a2pW!j#4mp2nDRk|>smKvS<Rb(h5xtdJ04kRczDFHAHG?49W1=yabC#4nX>e*Vt|p5`X=LZSq-;md;J~Z#FN4?PAqD5w6c~BQ!pQ3~kli6@vjdHEH3t=9>(GOy9<9Rn{p$g7dw1yp+>v%*F)V>XVE-)KPOR4NHgC~t$h$#g`pT$)(f)IGB}T!RrU~d)kiW9We7F;+(gFh?f#~&AUf|;GwI!)S2fC|LDy>Xnn=r)|hb<oCs$xBx)cLB8{L{tqM+`zU!Y?e#|EeT6ZEOrQ5n$)3*UhJWv~20D+AZ5xG*nltxg0wwz%0iVA`bo8L_va}iVW<ig$Q~SJHcUW_Em<z>L7d@5<xV!0DGu~sM^t{0eALIK`$)COJWP?CUHyiHuVz;3ctl7gOoNRDO6amd%+L7@@HK%RkvJrr?vnaCJv!#dN-)EFJ2}V5drhOTWqa3WFt9%WttLk39^h6A3I>Qq=iu6Xk6$o+hH|@FC9Klumm?*fMc9gb1NLbUQq0UZoc^sUGB6V4rzWsy0FEa4%a9`%|-qq;5xI#w57>?Z6aIjLVGcy2RS{@@T?P*XQ^U$+lEjC9BQRwo?$^E8gz?1PXlg|hEY6HGH@00m0SF=mA{}Qe|Krr<wQ~xiHc@8y?;D+j>6EV58Kc*vFK~{3(5xqMSvxaQ2NmP=+Rn+m=_f|NL}_<-I#N#v?sU(X2St0EHd;>Ay25xriX<2fCEdue{uWXS0z4mr6v(oDTK`P4@5&VcH$(!n;{K(J35(qHB0K)_rcCgFHeMvqI$`~i#C;I4+|ITwsd7!fDCl1O5!w5?=kN$Q@aIjV``0k=hk?D45Zc~kg=0xZ)YR1+cyt9;y_c-M$g0gYGq>P#6g*QY5J(987;zgkf&ai+)3I22qLs}a->fPV}60AO)>Vgzv14@)CLa$kQ*BONJ<NU<c!uG{5m;DhW{;Lg4?e=>0BOaIrl|61UV=d&}YJyAi}TH-u3rfoL#J9p|BE^ik(?V$}JLuuc%^IO-)Rw^0}iGB|inUmPq{mvX-E^?Z8)LUBPh%9KSH9j7tWOD2sOI`GQvPL4$`qyQlHoHqN{S*0yj9)6S?riyM1UbydM0EH4DcPKZLm@d{^kd`TAgSe6b+d6w!~j`9HCpAh~|1SCtMCM`Q+%R5h+oKZ}kJsB~E77Y+9vX&DeN=KH&x(>+4F=kkh@={M@LTPcOfl##`?_rfr;QR7!#GGpWneaMl!_g3A95v8<aF&4Fl(q}$JyG^rN_hFkd5;;oaRk;eMtVqlD&X=4z}Lg^)QrsQ5$pl2WPC2<(eZJEx}|HP*z>dVL$_zQoKtZP3J2b(^F(9LC@CxRG8e!50jt<tcF+@m?eE^S^2reZJ-MTqF>#gST_X6{<pCF4AeP^<ot9lRO}Nfy0rmE$=x8S$7T7{Yz~`i6JM7?QJl9+@vZ54RzmqFM*s2buUQ$FaEDGR=LOnUUh;|ge_G3i0+I5&p_k0NOu7F6KLRshw?@?+<iAB**fJiAotxQ5P%1MIaizQyQiLbHwlC?#v><S6-<)h_61RwDp{@j88mV;qzU94PCjVz3n%?|nSNg(E4xd@u1Ci9G9P-Z#A!zKmR<K*D$K_jDv8`r17QIkT=K%!n-+$d6`1Z7P<V_<_!Dr-|CtwHxO_Y`*>WL5MBr{R&^IlP^%D{RK9O?^=R)ob=ik@Tat?Zb=vUlN)RmbM>W1cm;xxPR^Zrp*$?wC0=6swgSI3_*}q+t+UxUfRGHFuchJro(sjw(F-K(QGy`(Zu+2EL~%216_Dqz-rDv2j-_3)zr0dTU|Dff(|0-F|>VPjWc`q;MwV_g#EG$5EA*t;fH=r-(Ru7oMOl&NGN#9=gvYl)HT2cD-WurWsNZ=G)s%aM^&~)XSa&xr8UqZRI9D(SY~V@D}sI9iDsRX@y-ld3$qf<R&<K{Nb+wi3mw5mzwuC4Z7{Y`5Vp_CQQxbqNco7gxN{lW$sHw*Ipi<jQ+|A~JYu)s@3~IR$axk@2vt~vQU&{lwv*=+T98=Hv~!ySvx`f3HyzZvjKcXWEpF7oxL&q=u!nvqeGHkmbEDa%oU0>06X~PB{2MNQgLgru83O~c&`0)Ic>+T;QY-kEb%xHq`RT!iSg^b!v#ci$=*ew7DkvNOmNH&QTvl=@v~)R~)XkH4T=ZJb3y;J|_Ogy^e0kuIP>ms5#`9IovrSTOJ|+MJ&E_FIz7h&2@&e+Cq}O|}HF~)qG`_c-(eOKu6ts40xpkwsdqAD3Vu(z77`Vu_EmWv~v?Bl~^-FP^n4b-LBDZ2r%9t9}Ca=o{u(S}ZAAy(==3)-JHVhpNF1|`hJ=zQs=oYVWz6V_<RBlj6DOn>c9QNI)+@SnJ{U(tt%5|7KKWg%6HH{LS$fqz0(&9L3jz#^3KOOW8FeT`~dS0k>YgA<Uu2wiR;^bWySYLLD$ef0Pey7cFynwDM<YosUvP%k;QF_aPsQ$;XF>uK4$tdXRG>TBr4R}PmLdKu_QE9ZvRysId$`;h&K;~8kU<+uu&>-^a=)RywT+#A>)I;oZD@nUIC><nuIQdso(XgeCLTHE*TD#0sv=MNo2A#-4mCTK)^{ORB^1*)bfy@*b3=)mO7Au?$Wp{Tzq<Sdx&-c?K{v7>)$5J`#zq!(Md8U|rbF(OslV{bxS|o<H1@#v?+gFsmjg!<;mXuOv``hK)B2{5r*Ljp+FZ9jj{T`>btn>c;R@TkkCrp~(!pA=<=e%NxV9w}v;^|v(rFx~2#9au9x4>8VjZ_t4?bVr72yWSmO%$6jt%NlD#KU@H7nP=)^uy_l=l&Hg(-PL@pVY^K;WK<}#!W)?x<727%3N%8t=NzcU`W@BX{Ya8>#?hb*qt95YZfL(d6r+W%gJ)c;Vl5>Nh|g5dA$pqbFWVCQ(3~vV<hE#|3&ai>ew6QtN#1zt_UMIzzL|^qI5(0)mkB)zZzbc!G$+ez(MLjme}}dhjBgb(C5MO;^hhnBji%3FWwz<%Occj!A{1^fbSqOGUy83J4n7;9bkS134<<9s{LF)h|b05KAv7kT<6&;Gl0CzKfNOjEzEXo4XAr2O!#PrtL0njl!U}Yr@|KF42Gnd=|IEoVohFKkVTPsdf;@)LD{);M5G?Ubq(hNM*q0K!jt)gGaM2tr~Z6ATU#>;(;cc#@bOm9o7^d#0@>184rivVIdh%3>kKWcXal;3>>3b}_3m4yOqf;20uTd$k{o!S?F2hAKYTXTmQJL{(lA<oNFnDXFWTZ(993ts&T5L#>oc&21OoA!ClHUU7vx>0g>xUmt~^+qd~&9A?sb?$GzSYny*p|VR&bZc;S|YQF!8RcYU?i^L7$`+@mvP?5^lnmOakHB<&i4z=M-A`OH>Pxu0x$*L-A9hRSwx#_OgMC96x#8DpE#$X8Q)tANom4Q)be;pwI)NB<cX+q?%X@QX)DB6p*hA!zcTPl~*|PV_8JCWhBUWTIBR23|T7dytN+3@*;+ClAwr_H}@{)F&55Vy;4`3Y^0uR={gZ45E;gr*&V=un(!e|oX|kKA*U0P8(?GxT@HEeh2q>$a^<;mCISP4-Y`qMWN@BCo`6>?WCx^c*dEi3aG<sqmPWZv>e_ll(_DX|_tp)f1thBJm!Ee74bF;F^8fISvbi@d^`Li0wBxkq1mDa2nz)WFAk3vpV8y-GiHWG0qBTROB9Oz~fmMr+CpGf!<67Lt*0GiXGtrDVZP1SrTVL*KpVukztt_20a43xgwdbAK)sgv`RDlQoi4)h^%$At3eK4ujHTbv6`G{$<|ADAQHlbtZy<Op#L#KEm6;;SAOr{i{ShkSh)Fypamy1w!eZseH7WFU5PXyYJZ8Ni8g)p6tQ_7q8IO&&D6up&7<wv44!sMu=9@v5Qr+7I*@8i0WIQ!hCjEJAZr`8L_q&3@UW=f?e1Xnx?98>X4F{7j45F8-)K|3N`<-htNlL4CTV4EQV-_|2%4KHQy#4Y_s5W5npr7GE9Ypq^3FGlsG<xi!=VM7`qTam?b=VZW^qawB(#|Gb=Dfjw60%PM%4`H%MHQK9wpPN+7fBs2XC%65Fwug(Cz>E{D89IcF-}KqakZ0$VI2|k8q+@=%f){GHm-IHl$&tSLDEvMmsnPWZpBhI_mYu?6uk5P1Mc&NWYkj$X511AxDM5rTU64unGE@wSaXWd-AaX8YmS^0z{IIh5@UF;nA*QHS97C&Tyk+H%xEu=>^s2ziD;16-%TqcjLjv9~ROx!-zIFZlR4*jmA-BIxe~($nITM{2*P0271s~_mVU2$>3MwN#+|(Hy5dR~i*quV41Gp4@s2`~?V8-bh+`T=v8ZQyNs0WxAcPftR^F&RRi-i+t;J`@_sIi>5<CaY<0nti$t)856R8$R#gRHMH7oCC)bEBf4#6n1}b!Rj;YvxHo#*&?+Z`K(SoWd<>T6|dxSGW>Pr0Ak%nV4~Q0=c|?I(-=?wIA<6jeWl394><k=VS##s^GhedC{@<&JOp2d{Rb+Lvd*c71!&~6#8b#)C{_9n)M3AO>k<urzctlrQW2hP+^dnrPK(3=?}Q!jdK0FO}Jnt^-AswjNCGp<e^AD&^pE_vtlO2e&IM!NT=$yzP2{iqX=uE_#fv)6W`=(E$_cr^Ms(uU_P)iT4+89e#~-ntWo5qVIg^k+K_JE!?IPp5v?t0uS?pUB32N<930#Y5_SwfazxVkPs*$ct6*GL!qqW<@~g^Fv-&a*S|*pKP}2N<Ez+QhtV%5FQQXhC(j=R;aJ^|w6J{9KX@F|X#5y@;$1`ZhOq9_91nPvzW#+s`W8cmvy_r9g?*+CSxbDwX4{L1F7bs<#PB%*ql=}BTpJzW*-15*BQLAd&?DxtgtM5$6K%pnNp^UA)tCW#9aX5gVXAKapudJWuF1^sY6z63Upa|35$~dfbRa^>azOY5g)2o_2V62yf(XH_!Woym)Pf$)D;c<Bs-3D4_v<Yc#+blK5iB^~m!<&Fp3XcfVHwCOrAx-gHw|eQAF(}hmkZk*$e*?;uvBcV_+1oFYCXGOj_G=T=+ihaSWCs?44}A*RD($GnJUol*poQ+w$?|Z>rgGwAn>}z(lRHkctOvx7H&_l=49X`O@A;4~Vc?0iMzLUjVr|Pr?2hvqh4zm4oHQDxLNUa(1)OU|XdmV8vkowp#J?2pvWN{I6yU=0KWF}?R-))ex0ZpljzSCg9|jQqM>v|4`$i*3^iq7Sd%|0EC@gSgaTHa;&As0kqQ{p7(g$|+QKt(_{%|%(VMX4O-Piv200<qAG)!XaMBzJk&|YddYrv15RUD0PGz?sc=OR2d(~`jUAL#E7omPs;JwT6h<ADHA+E5k?Ya)qaU^oZ4OyQ0I350K$*2piy27Dk*>J+FWfRHHaPQqGjiSJ5JCI`Hq*T$V}Q`txFIqU2)IUc9R@1>gg5uSwymu~{0?%X0LeVMQ0*?RYKfl-r_v21>(zILem5rQ(l;LW66NKqBvR(tunl$~(7p)&)<2F>*1yQi*@0u<Ss=;#x1BbV2IG&jN-)?Z&IyGiIfR5A)~Ts$bZ``PV%s|v)a-0klMhLMi70)~Rv(nruv>|+5KI;vhd+LKamyDvCfkTk&r?BDYE=)E1H&vtmdD)VhM_n!_vck<ybD<H_5L$_mMn$pZM6gA_&3mu~V<3eu?;G(5F$Ga*e$>R;_;F1O17BNM2v~-|T$bJ<co08axfS63H)&T(n*F!<e{iuGKPsbC`hVmuaE(Qrv)VB*yqPzbrXt}{+wr3Q{W~ACI0{Am@6)be*6KGFuHRo`|DkwgTjhz<eL@9A$tH3|S5(d%p%FQ%n2bT?kLx;vXOwvAmzeaN2%Q4I3@?P)zTA-XPx9=|fHb@A-2jS1)pw;W<b7|mO00{YA@SG=9<wPL<2J%u5DTHOD_|k?-qX`7}L4qTG<^q#*Pa6=Bf{SxhF@XxT{%x_abG`O|rA~t4L8sr!;tWcD2=Z8W^d5g{<XkFQMX!O7%Ik$+um<5gI8W{#C_U}_Cw@O613^P4`(Lq~sc#9mMECDUcMR_b2a#q9u_1q%w1N%8!jXYADW~<99}1#uL9JGwm&~~f%|){jkub<78BRa|i6jy&Yrnbufm>H&A9!kzyIM)1nCblj<8b5RjS`c&A}A3{9!<<8QF<{Yb20bz?YT{?_gT5;dkDddL}S63U7`h%iAD?P2>$^Q<MU|op%B#kb?Xe+uoVc=SgQxbRmK|&X3CX+7o?oqz;Pp6K3u~5TBaXYj&6yQlFD+6p|VR9<FqFm$jO``kI*4r=FEQ5{!wmR2C-^AlzdO`h9`2T&R<zeO4TdJ8A-@fIC1+U$C5Mv{UJfd?!b$*KT8>>agj9jH_{eWytTR1?PA^R+yl0z%fX;9fo4&Y$&K>XUE4sP*C0Z<ODoAMc)ot0Hq3`J|8eRYFik3JSs31m_-p8}SW5D@q6)x2JA9DWQiNSKwNU-&R-Ckqm4&`ptX6+S!=_FjGeh+<7NNCqcKSdNL|Y+kK~SDj1~v#mCif56H{<0j|2cnF*oh1Y7Br-9vg@oms!9E^Jfoyl$}}kL%jlY&@^b$f!@$SH-F?RPq^zCHj#`82sf(73C6fHe@RS%wu_}A0Opt?xNF>GBjXQo#1CcsW)beppwXZk1ZW|UdRZB}MsY>jYiC;*bbz?Jc@EXx_GNg7Ni|ymPsmbIVC;%4Fb4i~Jq3((o{nx4?C81Juc#qtv5k@9I8zvbrHE4&SKZD;Zrzu1qIgmr>jJtI;v{|}WP|0M%y^A~dl8+N)z0>37Ee5myyzWUQ)`0B_UCOZ+H$FWfA&GnS6J4{qU#%H^juInZ(?j!{F0W#%#afcXt2-$-?AyEGa_QDO&q+LDnqjpO2dTY@$8=s+F3bMV%+-9MY=m{s!e+iZXAQ$=7?q33mjGiNq3V&kFz59HXLw%7+-9HslpCKGi)}D3wjz55Yb!XG0d>6m#$c8j?Hzczs#m}fP|(lX)tA(UJ5t*W>n-Md2<2|!FD9IZjbpsmfzz1is}5BEUGUY_mDg5PiM;oVKvP%Yn(EdBg8Tgyi~9hLXx9{Xi!X?0MH2CEVhZ`mXQDtkk&-54-pL3~_Lqp<)q7yy7>iQZlaKyW=R%w%k<srklw{jd6lFh+wp~&fpx8$kZy=z%bI9M#Jy2F<p$jcH34FPex!Rz~ovf0Ei4m$ko8NKt!(gVw)ueV^h+H^CS*`5~S~C-|izWINHwMYUxOsV6d|p__l4ij#%nK{1<itl|oO$qc%b=gjheM!~25(*tcklqLblNj)X@#|6a|@@Qm}5VN)^-;3Ku<va6#DgU31wQ<zc-+ao#r;$p&1VA9^f@un38}WV?Dv?Pkfdhcy2rs0DVV*2~O-R!GZDiCDm4flcG9t{ETZycPcpE>$IGO>D?Z3A76-(a>*EYI=1tkeC1`kr)71H^0BjTu>K62Y8-)~F=E<|q@mVZqkQgNujTN)K#R7B{flV65);isM?cIb@%#D@kv0Z%Z>nTgE+1ULG|xeee&Q2ChDsElkdt#n?j@k;1%sk{+Is&m2!NY5@5<gxCM2Wl@aS%gc$ov-UsjhdJJl%P473aGd2_iT-u3hDTS&B`OTaXV00%xI+@g}OOD1x3?IhTA0m+>nr=IMKpZR}Ty)4KO0zI@shYU8nCfp-<n$X|P(mOve6Kp8(W3mbkZGC-4aQ5uw1I6$;h<Z0Ts4`iG>&HdP*lV8H#J`>FBnl1cP>j!T1R6J4_Ao@J$iBv)3PP8vKKdbl(1vF+a9(~90;QGxUd5m@G#&LD29fF9k5y#uRHF-A;t_O!Uq}`~cg-crGsd%OhouVt3(9{}uqgaq1&v%qR%W<++XrhsD9Zl&>H+#t@iE|GEotP00t^z$cI1>=uCX%S{5g;~u|KT@dvB(QY)EvX_Ea{S6QLFfGhJ}O{~VN@h>w}!2?^j6Exm`z_{zM>=$nxKu8`fy1GYbfr03=Oyyar<b)&c1Q5?5@RL;T`)RSp*m?|c(SmDMpf><=jN6{qzD~=x(dk}!Y#MDHG<m^E?&6*%xVmU?7<RGO3(1E<FVJJuRx%uwQyaL0U(UaMPo`Gg$29D>#dA<TAHFZU<1t>X1OlKpuoOThUM%gHIV8R7Sc?Qs+wd|L(n0#v(hTnt){f+a19Od$p!w4wHVE<F%SIP&zf*(mox%Wm88*KZzW?H8a7dyY{4T=$g7aC8LuwB$j3T~!<L5C4!85LqbNDb)Qj1m(`lim5@L6$I}jf*JjSAT9kni$BS2^VswppIXHRZ|z%$~TW1_`x)S093lpd395f;Fbxg3u0k2Z_o+^mx?g|UUDJqC7)y19N~Kbs|K1E8&I>M-Mn>`>@E3Km++Ib8=m*tHWs7N(mq&uUa{$QDlZs=@w)FERCWTi&w`9;&OEd%Pd#VHCw}jmbzeNn0dAwY4Xym~1sr}lCo0!Z=2@b1`Rk{8d9L!0*vLnU_W4{F|D68}n+TM5G#Km*w2J7$<Y}gf1_PpitV;3CSf+Zy_bd3d%a9^~I2|~O?t<PGl%0=2>Wz;gK5jyGE%OaUT{I)xhacW7G{;P&PnPHtRGtAwuG#uDWsdJ5AfW+G*am>#g$>(7#qdY-)jCA&L1!i1v1)jL<aY$jNToa2#{sW(A4z~mRDe$|C+9`O0|32dfD1=Rd0Up`yMV)NcD00l^wGCAvtG&jp(L62sXatz;~z*ziotl4P2t6kQJ)BeEQbGZ_B?<%<fgj^zrTaV;BzJ-`Fd-ATAgMODfRabC%KZZaWJCpyZWHptQB}D`Nkp5%-ev8Sm4;dj|kM(2qHaFX-ObJoq>2@?m(oujc(tfh{lkr=y1@Qh-0aO-3&tQquL=jm)$42!@C&Tr|gZ?iJGmHDdE@cj%UcN?Tv-;nSp+IqOu%i99hUS%ZGno{GwO6PK!kV?9c0fOz07N>U*H$H|j1eTY|M+?)m?7;~qC!cS3%lnh~g(@;#`R{=0m*Qc)ig=3?;>Yx$FRUW!ZhLg75J`7M8rM3#&UJh%xp=zspFyR%GqVb*gg^Ahjr_1eZqa5k$J^-1MPfd*gNz&%-V3;S8mDlxVMyBtKx4G1)%&*OemsZM$4(U$fi7eURirx1x9akub2VI7u}2c#a)!U_ZCuD!|yV9{iV)byk}>dwZ;Nk|rgoG1tZ|3sXgnNhz$E(V1i_w?A>y*_OKpkedFRkvIZ*N^!Skvof2uM{H1g5hdeWx~-J)WUQ#M^1}3>7|hIKOjYg^<$u4_QpZXpj(Oh`ybMJxG}J!I+`>LL@H2T4R4*k_aMTcTXzHKQrYt3oU$tG5yH&821rIhTB0**<VaXm-das^s)NtxpbM?Cx%rHUQrc*ee3~dtO()SaK~yOktSXboG^Eph8J#)dk&dL|S79NhPp3pm7cA+KQ5af*XDwDhU2VQP>xPli2#n?eBmXs3q!}iSKDtPDQ1ai;8YYC+IJ#Jn%i8r1UV*mXPWc;5KjA<UWU;WZj7#krr`-|#wwJA`n#;@x=a=%&XwjtzF|{*xU?d^Gi;FuxUR#dixJp9YR<sg1nl7~ia?I8otvrfekXl`nTv~ouBp|YG|GEG!ccva44=Y~$@QeToY*};2U<(2fh9&KcQPahLq*n@h5=c(q?O|>kt8ruHIJ-u>yTlib!l18_#<!c-gefUG2I<FO6Wy14SYKL)yHYY)AxhJ|ASm!UF|DkZ=U21AUks07?G+EYwm^8jKyrrvl3ORYphB8eKb|kv*cu7K0u44f(Klc?@A8GE$FHi!QPDEr=0{aZD07PK#4Bs?z(9RD^Aj2Il)T$mBEI8`?wiMb7<L5_E9E@oSI+Erb)OhZ?{x)%9+Cj)qvQ>VyE?dgs{D^GGxTm(PbKN}yml}<+fwb_OdZ^RBH|!k{G5gEU7F4qX)6?$LZ|@8i%g@wB@j-EUZ4vW0S@7)(xRwNKOiy?Amm<YevBQMF(nfmZpDHhC9P!v?Hz|ds}R823HB$dDil2{xuiVBJ0=Lv)2hog1QP?^w&4&wldmb<#n+oevN1{6$3q^oU@XK5+B2aK5@&)I;-=ODUk_1HOr-}0%7$O|r0J<-mJ$fcAmQ2|gD4_u?$9wx%BfqZ09=9^=NB|aCER2YVK@$0pzhv@HvDPQz}quZGN_;k8W7U-{?yv3y5V>Uk&>R1<<d$)T+nkcxBPD)6L%pHYei1sbeaH6V}%+Sy#^yd8LK3Lw0tD%B@(auviA_LZekLg`(0Io%P>VKA1uuL{j=5wyojpk2_}}`=sWr=T=WIr86~^$!m~eSe&mv}vccgiL1t=kG?*o18wM$cb<CC1A&JOW`*7I1sOl^liTnI7Hb#n5MXVJI;zgd2XHuTG_(A+At)u$yR8CQN6nnxdsiDh`cy;f_q{by5Qks$-^wW}9v@Hx5c3Vsf;X2V@wg8@j4$EQ0ir(s6uM@6j5<TSpLo()*E0!FB>%0|SZq(@pLLmRHdj{z)3Ln@{g~+$J`BRqakn3^uf1j<@YIk4EpezgWN5U*#a{QUW78Li<zy!y-p>wuWGI5!(mqGKEs);Z-$^hb>_x{}dFt@I}V~)6iVaqmvQ&G57c_*OoDd3I68-MYTm9ru;gXI2V0psE}Mp5`*NCB}&i9`bC#dGo{m*-X3+Gj1ibkpN*nGI!&B+qk-UhxlGOWLdZO%kw?@(>@NVAvE1u({78e+(4gM0r{kGce^72c@3#$u8}gf~;*IxU89iY9HddCdyHtm(07kJ3(8l4y-4lQhtkmq#9tD9qI%Zpq3jRhs|_!#Vgjrxmlm4u;a*jR0xM8JquX6Sk$Aeo7$|29uLbczm>Jtw?8`9)@1B>Yu^MQtb3oioF(G<qD68GkN#?5=-=R9PA%CHo!U6qdFjUj=<!8J&S+{ulNpxjMglOV+hLMgwu5Y<VS=A&tOhWuFv|ul(b}RbJV+4eA@HcWOEo=ib+z9y;7MbPPR{G5;TAW<vx*{)kh(1L7vDKBonKl7<$pvH@api<;>binh5#K@AGEcB=ce5d<N#+*>zLjF%!<8<IcsFaJ+Fwwd`7Ph<(ZFg$N2=nuoFCHMhDD#e;o8ed5VI78_pyL8UITt8em<hyOx))k-lZ;qv^CgOSb@|_|#cdm%ccBJwuEJT2g7+clRHiN6jLS^XeQUQMNLBTz{l9)i6w#kAjQFZLu&BzXtf*HyUJ%1Ii0U{{g}|X9&q(2Nw4vr51{m_UU=Bsb}-tg*;t^u_3ht)pad1Bs6%l4e39%|0|;+5EQ!gzeiu-#xQ4C0{vcWkY?}laHK-+`(XL)VgcCOxZ@#XzX=6ii-)-jwXp=BYAEk#!(HB%9*)MCw?;6L!Y0ig->8<TWEpKMCgoX6*LYXs`KKecG}}gLLsT{ugfwu-lJXZa>hUZ+qK^y9W~FS~)$Lv0SpH~NZyZo%*$zJ<I4MUte8+@QUz?*IrKovaUpVC~I-~dQLv!QOoCnm8ZL}VAbPo6{i@e_yOOz)Rfd_0`h6Dli3r#25Og@MO_!2~4n!)W5?13pYD~lOxm@W_ql2`3)AUGjmHS=s1wZN@M${>135MhGJu1il~^IzF0uJbL&AI?tn#WqM3ojRnMpe*%?eY7(O-B6Hd$EV?Q&6b9aRCL4-?9bxWqk{?!BK}xg6|IKPRBy}p;cYy5cGu`9Q{FLQ(;I!RsBW~VepW`163VGP%XkS9jkHO@Rfr(3cW&A)#>Rk1X&QSsvPhjC`yKe`UKSMfr}I5$v|kw`z%~iSQV!8*Y>jE!kK*O_;o-wzl~z`oBs{vk|HXfIV>|bPNO-QgFIr(RH#K;^2~Leia^XoO8r1X^!?M(ld~pO!W;=$iZVP-At(vE34Q_#}3GDFoiI)F=e4q#2HuoWF9E)#RNbfY>hEUEz+M3L?PA?L(Z_;jM*(2X7VU)tkl7T9sS087EghulKuyb!ACnI*?PNxa}n31_)LMfY{s?g;7PuUHY)3uOY2`-Rm@M1ME#4E{k!i5h*V49LMHxcr6lUTHFg%)EWuvvRsla(VGiFu<c#xcZRD@ImCM^q1c4YiGoEp&O3lr6B@e&A@C7SQ%H#mrGDilYlip#>}N&U>eyQ>{H6hTg-E5t<RsPI=ONsVbOwr<j`-P~u7Ynkn!hYK`&2S}!q{WffpjEHRCR2J!AEA0A+8)a9u@b_^Fop&Nj1b4ypUgCpYBKfw!5MXDH~hmv|jrT<K~8uiBMLFMpoJA0Z0-HHjL3wa5GMz;CFF65V9B$3Okk62rVB#}lXE|a#y*I%3&B}e!sr?3$@p>$8UE#G{-!e1FC(t!yufd+iCFM(s$V=$b|p9*uuv^AKXDkfLJ@eA570*G}_QwX4hRIn9a_{%^(#7<ubtLG7=K)a$zX4mC|``IZtk~=UEHME80ZB;{VLO54lh=Q<Ril%t;WPhb1%bkE~k&bF_=@L_UO0ia>dcN!Uk^yQUVhO7wx8?(_EZiIzeMC3tpi&yLY>IJU`y~!#Yj4$jq~^;?*OH1rl4;onn{Kj;0{^8%;6ToRZ^))oj7mS3&;hfYtdljt%a2iEH84>T4TRG+`4m+Xq&t>ER2#;N{HDBYBY(`rt}DklJi!ykDY=;C`br?tfYoK4Ra59R*cA2n3}lQ)g(MxO!FI9=p`-4iF-HG$AX|~23&A=x{D&qO@@eBbe>1^Stq;=xl4GPN-!pMW5#CZDmRhH9iT_=Qi04YGfVwVJ@!868JG|h$c7m_{T9U1SsmsDJ@|51FhnbL6jJRF6fF6t&h5H0FFq|RoveDq)gdBx~Gr7a??NNeeqPD-rUlFTCOmSH9>6LO0cjDnYa%Wc&So;CX=tB!wxCVcw9(JBw#w%r~7F-(biq3yo0faZQHJumKNlBC(vp`sy73qX(q**E*23cqB9<JQM!Yo#810UYflv(+gpcijW4GN6o3EIQwaZHU0y~%-fghy3@|HB%{E{{2el3dv0$=D8ZBY|Szz}}D;--;n*#o*idcW-r!hlCBu+k*BZRC}xZl(Z6VvmdiT<cY;$qOZKfVD0>du!Sb;1Grf{R#GGBNDQyc_eYgEu&Ov(zLC^Ltq}EM-WhfIw}#+g3GWm0xj_f-?dxG1Y}yk9MpE}Ih6M|B)I{@R>5Mg~m6+ZtLG#H**=LoBC$g18E2q{dj9{KDx0Ql1Y=lRoa2SuUtuhj<R~p&P+l9m!8}0CE!Pro5Uy&>6(>@I=uSTxxiO<tSUnP#fSf|??vOlA*Qy9Q=@BmS1{gf@`#N<pM_zKjxku;Q+2zv5v)5ZK|nDH~<3<aB2FzBIk62HD~!0P|5O8N}Wb|<a{7MKoA9G|z33w@n5d3lf{PTIR28kSVJ^pMUmHZ63*(*h5eI&`zK%G%5^%g+>C*2jH9KmO6#C1#Rff(Ec>*zRuSD72O1u+5qo0tU^ng!a}eeN!S-l-@|iC%^>wPQcmv?G$Y>uNfl-+<pp*Qj%TNkv?2SRt6DG{i`vqwQ3|Cy*w&;pDCA8>z{5v2bWHd9u>*Z8D*E=9!ANt+Qmo-&ZXCV)9dR5Hi^<OgQ;VV{pg#l=s9r=-Ui6i3Y*}Q^296m$KmwsIVnA%NIhtLTow=?D8iv*2hfh}F9#>99!+rXmej3A6pW(Kk0;B}4H1tGwm5s_1z2$U&3KFy{xw_zfjiw*>P@rJFHxZLTAKywZ~&Zo{{-5GewJ2e<bAePe+$PKjQRuxf_%A{lu74EE$y|pCC)3Oy*2yU3HwG$_{P4@77L?WB72}qA!7Spi{&=@Na)El9^elEaStTdR%iD`HARvaz*C+tE{bZ}14$xP;AfuEdoQEcw&dJ#zZBT*(c%a~da&X>=heLc`i(l|cs%8AYC?V=I66E&*X~DBU86pVP+A;W#@Ui&v1Lg*#~&A6()*Mjq*os#vohAJK;&(11$Z;4fb6~tL0H`gK~rj<LC>``yW_QjHFLSy0TdwKZIY8T?0|LvVoEjF!&!ytxHR~egzPT~77D5pcMWt#dBNOIqnz2_+$4>Ace7fa)VLr*5^P(qZa)r7161Oz81WCduZXuIpj`!jPVAcn{+)aD8M7xZk@s{s@q}H*RP-s;g!JTAgCpD$jG!9s)!Txr^31d)nqZ&e?$#(nNtm%eW*@ot#o~E~>a19fm{`a!P-s_KA(9q-!H)mZ0<7yvgX&(Non~-qAn3{|LJhUzFi0vuq9SsqbC&S8idM$kF!^J%r}MmVO$7O`b0&xZ>bC#R`H8bi39Qn;0MUW&NbLk(jm&|9FeI1n_F@kWTNlyoXF*S7^1ex)wU1i<(9MV%HJ`&&DL=zgrriQFKUEpCd%U%_nk`QfTXzyHZAbBf=@}r+a!NPlpsRLKzb%`e8r6=Dc>ZX|$~?EiuD+8@>{brb;iB*aQ`SdxhSS!fm)=wO)m6efrh>!2-1{(vtKy2xsK`v?a?pM20&l2g5!w9c8}5#GAF$p=raihSNfMI3)&M7K0ZHp1oQbb><wtk<|CIafqVip#DtPVkwWr=ptneVWVQ70sfeteTi^pSp87hNOUjl*yI@a7D3(aiNEAwp;C;{R3J{qMAtBjx-QSyf!q2Fd)h`al<&Lh6hL$VYJh1{-bn_*zVF&3a-+o^6aRx%ZKU~uqe<x4K;*iJ=9Ls9^(Zor<fu5}}hd42GnW;gnorS@r=G|3HkBKs_w)TN{=>sAH*v5A@cd*H}Zm-Xi2v(t>qD9M>oJDWLhGAMh$B)V4rYQi;FVvVYXxX}7Da@DMngp}xNmjEA+@t75^WV~Cg=pviBMqi>|T>dLV+@-;N=Hoa&L2ZV8yHB6@6(eo$CJ0{GYFK5O7|Yr;w4A{X(&50ug~@?gd6J0?&L3-=(%yG=hLiP62-yHDd}bJRDPAR^w!bL};wrh??Knx0dXg<=qryQ;`b(~Lwqr?Jf-Riu0AXO1yTZhyYHgPN3igPC&h(z@5*4GI*b{Ii%z)gaOA6-}j5A1AKT<9UP~E%U=F|}u5B2^1&utn=Q3{b_ik#aJAvHcBdIN-ja*|cBun0MB8CWQOc4EKvE`Mn>0<FHE9Z7$l`$}b0rNMZP<b%zgC<R3ySqX!;`eHj0^md-j$wF{PzPE9d18l-HnkTDV(E;9EP>g!*2X5{R+!{z&LX&_8c;=IWtb_tNBJ@-A>{o>1qrA8-{~}%iCXMu?y~ZZf*CW46NG*lZX35Xn3lgHvpo4d`V!;f*Td|6yCYl*47*p22?CG|*+KOR<S#ewd05Nl|KjfQ)OmFRE6uPeyAfr3aPJnw)WRoUo?_D=rv)YIz72IF7wXo3?n$`N8_B>@VyZRUG&La+-`PiYxWhKL^|4PWS<DK|t<lRlyerZZH_AZNb7}b+L7g*E61-kJ^$uNM;rvbxV=+)}D2i%xoIUb;N`4Tb^<EKbLyZ!SJE8q-sFwy+xI6;J23N^DS2TIwgO|1A!XcPw`sPm70ZsWB*u8@9JlH{M27TQ*){D@C3n4Keaa41bW{9Yszd^vda!pzQ*c#_?DZyp44Cw6If*sKl0g5T@)-q41QSlys8pyz{g_Mqu%ays4|oXh3q)?$x|RMzRiv9B#n$@-h*qgFK7b2Cp&0cxBomMS=s6`A^;7sz!w0x=Nk_zIXaHb=m4Dx#XIog9p}jCsYiQ-XO=62aGDA`HZNX4C5pwh>MfP<k3ZEt_D}bObU~ov4r1C2b6APD5%YUcPOJO3JG$zd5-<n&=2oKqC#1twx{lb#5oIQj!|T)&-yPug7n`EbZ$hScv=YfB*fs1>AHS`5tj>rQ5I1cvH^HU}gZ|dP2E}?|Mw;<SbG2m<5C@Chn%MQzlK{ueKskc<l)fFW0w?g$RGRGXH81XH=RvlcR%g>7h1ZrpN!IIyHu<Nwj$x1I1I^3r;;-SXrxiPq}TV<wznmh$vv$@^(@7qyqiC<x@{c#={=X!8@J(n`9K7i1`N?0~GbgT-Ra8gQBkHCbe-_MyNrT2MsQsqg;|~R~Yl94?zP4XX<G4{kV#)ag3<i1v}^US<YL*h#V{?YyIu4^?uDd9nJbFvje=MSr#OyOf5Y>MQic)Y~_X29{R*<uNRW8@`z<xA6=pUfu4MAz=&s)PbTL+nIh)$6tSR0K{)Gv&Bit8-&fGj;iSO9QEi0E!tR(;o$`}&NI5g6{&X}w$XiU;A8a3o#w<XilI?3uX10o&g?oNJje8P2e32dS-94slNBzZ?@ZHdUsa4Yo#@a*Q%-l_D)+(`~Bsl2_Dm~8%x?vo00x4U8q%M0Y>fhVY>}X^`4@Mi(bQEEPjSbQ^xjG?M#pq+0%7e+ogrx2A0$i&7jHX(Ks_P7bM+fp4Me6>oWV#By;F)vqx3o&DWF-zVBqxK>9uP>12gb@z7@?jL0cOcP36riFcw6%ds;5sXQu<yf(Ff6<F(O>+SXUKjsZ&$Mf2E(i7MGD&3xzPU4>~01e!^C(&DdhNZbKS6pcvkDXNc$P?~|ZqDJJ9Q=s>T@$Lp#F)ZB1U9(%qfIoOm1gs=4L15?6?iQC2c7H^XjCjKGDa?R-&W^x0`LhHl%88K_PN^(YVi92%IIU9$O=wCD&9RKxWl0b?DGXBt5t_b}QHGQ#jE8j?hr|sIVM<mXOzm6elhy)_|QXxby2#f${ZKI(&o#Wz1t~c?-q9(Cf$JQ}KTHNN7a}y0+n3uy_KXYO~ujYT<{8L!H@Ctu;F*H79@d5{wUQjHyn=-g(8qL7WR(FF>caU?826OOkyF3Ibw*Xei?&_%AVC2t0kVpBo*26By%R%y9@tkW`EUA<C<y-o|@#j(gFTmUrcE^kM&=#N)!ZN%d0jIR!^$~R!Ndw6f%$$({n6Dtr?2VWLRf%^1n%Ep;JO*Rdb*+kk>QtsoOxi4=1}eoA`WJWX2^55(wo<6^Y%@Cl2Nb@hYE)Rxr}3Xh$S{E?6SHfWxJq*mDPk`P@36!nU6QNC{~DNkp~V?i4}cb3s>t1rE$JyY`v()O4CCOCi>*l#(wpW+TwrO`36ybx@E$CQxVD;*IKfu)xA7!Lo$|e04VkiSsp<Tu=<{MBinyn{PF|T4o<ACj9{2kzKH~;C+M%);wyax1xwp-F=UI2?@W2FE&whWFm{{`25)a{J_3SUQ>KZRl2hFIX+C5PQqAGAw_ubt-%e}xz?L@o&^LE7Z_{vSCM%ZE0uky+0k6h(G!}b<oZNNa`d`4A+jkox*?{c>-YqiENzf+z7=I_&UJn3JUKhi4PQT^~#`|Su>IgNIu`9C^gXrHG?$^GVfw`j=icNW_^S(<~4MCe@<9*U){CF0~(V70)QNMVKy@o()AYM6DUxq<ZRwH0%Hz|_|C_;{Xuz>P|Onofx2DgH4~(?E<!J-~?qn}%0({n;5q3bv*}GbBq<z&sY*b$~*yP@O}e2FL7EeBG*6XQ4%gD=v@UQW5*HQ4P%;eNye{GYpX2JbvJBwnj6to{{i(_8pj82;-Ou`xjSgpV)7Z1GVKquGB?YoS?zKr#dc|2>6~f%Na^wk$WG?ta`Y__>}%04WLiR@Q~H=tQ!O?_iXY3mfA#sRA&<Fo^(`5?L50_K^2las?j?E)qz&~+rRq>To^n%#|MZa&JD8SRB+_&17yK(0YtP{VjRgo&QMmpXae%R2P*v>Fv1+UEGGLP6hF6mXSBE5^C3JhSVk_((u9AS@NFm}9~)~n=Kr?(?Hf;w^JuAA*hf-52yxjn>pe^rXe7zK*Kbocz3!NKLi=}joasR%Hqit_^&J7B6Gn8+x}yhy?=W2F?!ugt`l>3&E88%PG$u!Z`f$jgN^1BqS!<54&_ecrx;aj_QF{SGAHf*NbRqyh>|8FxDnu?5bZ|5RDPlxY#GrRqmMcM_ZH=x(gUKoctx=Gi#?iJWEs52BsSN;9-gN$3%a|d&-)q-vB4qIj{bF#aKzXakY~`EH=ue%nGi=Luj9IUKmfEZQeje8jjW^63tBt?A^Lhu};rhmTo@#7H-&=dc8=_=w=U^NtkcgUTL#(hQQCY#DnZ!^iej9CeOWX2l>?xUR*A;+Mdf?c5vk82xZVqCfz;tAo;mweWSrkC`BKIwgt?7c<Yj@}1-2)s^!lR(>$365Pe~#%TadQ=NnK!>TJzbn*H7(iUG|{XouWb`FvhnQ%m_83<t?Y;b-6S>aM$t(CUek)ZM(~=0=9i|2<i&`Ii59Lz^Yttm4e>XUQVs=$Bc#7*6stU(kN`dfUTgr71mfWix2{8S`cPdcA{4-(V!LIE5doV0d|Za9uJmZgR*cd-cd&GGiAmynlY>j(C1x4Dy~Spor0VTDbtG!Tp7_iMACJ>5pUHW5ooqFDbsh*>o{$v7Smazn&4Z)QOGIxM%Bq_0bA!3AZT}O)l+eS1;QX-t_ZQ)ExFl^Ur<o)tW2acjanSllvM9wZlkL6q-d|=FEE(laUwONNf@T8j53%XNV-z<W7e57LDEWgIKf2##*c1pNP$3(zp{NVUl<#UpIdHagSnUKl`qT=4rOJ^YBPbF|QCPsLjoXT4X3Ls`aGqsS>JZ{K-|6&Q=zi>pbzQfKvDGwK1W;#>zk%{-BgcZ~@XqXHZcZ_c_`XRe6FWD+0*Zz6bD;xv7g&B(PxacrOoTxawsqlheZjI9Xcv`GVD0LuJ~tpb^;PwDb-{lQT{#r(K}5&{_Y#N2p7`jp)t@g58I?@F`StIm`&$IlqC4Kn3u@_LfP4Lg%w)8(ZzXY(<nQlFnk{iUFEOCp+@Zb1DT?<*^={v0DD8160=J}~Eae1V4z|{3^Uv##c2!;#5@LExz+}8|3bRMid|EUyEb7$0e6VboN&K}Gr6X+E!q#(95-s!3d}Tunpus3lWovAkVM+YK&y*65FriRctdBp;OSbG-1v0h?yeTq>3wt!$=3gK+C-S(JrQmbG6Ac<6`am+?m9aXmMTR~wJ*HS|>DRPP=#v3V0{fh=@yE8`PtGWwiGw|{@xmh?TQn3iGJd-cbzK>HC8(@)e+ldXS$`d<u;0dclUcU%c(E58^9X2d9^+={{!oZXf@q|QP~3WXS`j9u%JykbFK4@#$!!N(*O2c1v{|DZ(+N4<kzWFd8NbZb8`V@Azv+-bT!#QVeKRVxiJE|UM9M3@%r_QOz5;m8e(U1S-jiEMC|5WRXU3zA2~z%rE9;gIdHp|x9SXt8U)rOop0~u4Gd&Tww$GlmX8#AS$BMw;2dYpA3n~fH!+{SnMRLD?U*HYK=*)ZBfBxuhYA=`=DkVo$&|rIXR?{N^$w0qELbsPkc@z5|jEdF|t7|1-`$*`lE8_tANfXg98)br9t!C-9(jR33sD5DoRVn&25zX#UmrNzCCJ(GAdDZ|X{FoDpHHss??Hc-+syfQcisxpfp*DY5k>%IvA~fmH0HL&Q(kIquKO2!gh|ny@_E(m!CZlQqF3yNi#@I9M5}cEB1>XcRLAO>Kt3#95C^&33h6TvL*9Rgl(57J+#)i>@>wcrMM9%j2=dGXuTdXw}hWb%yHbyxlKVCH4xjgs8j|5gqQNz|bp!T2(-5liGv}J<gxzY?utG;YwHa7M1Zq&-{)chJqcn1Gf&Y0CJ>7Fr5PT~_yU%Cx&k3V9zT+W(k#QT4Z>MF5|k22d-tA^f7s3#N0Z2`qO@wR{iq|EF532l!gOCbPxq`gZCzb)fOg@iJM4R&?M+5b6*TvIY~19DD~C#G{m(j;*ZdJ!n%CI}#<oBr>Yx<1ww_uu)FwK1HD`Cfp!HW8>8fJAjZfN7=qH&ApFXF~SV19ANbD;?Fuh6z)KTG*^r+>%dS`C$?jBW-yf<oRr{0%qIJl6%(LL|BSWAQl`PGiotn-=TCJL6Sz#%yq8_caL~SY>ZI!qZhrs^cLueG4E)+jV25+C6VWuVliz(+sj%1+t@2v&>-68%Sbi*aTC0Cz}`Msif5ddY^ZZ!mhVr4EphL}FpC}$_Uja0&xh@Rz==5hpy_~ntv37<f0?nz+eeRS%QSyDNz}&5;u#U1oLZD}MgW1(Yx&)wZJ{AgG=nR1KP*meSZs%t7JqF!J|Y*2CQ!<?HJnxYoHvVw-S)IF;ZQ|Nw~8N?*v$Wn{qz+wB<y6@@1qD8be4cusMwjO-OqONz4#G}u;2axjRc4LHgRWBdg;j#@`0LqocCNEZQqhrBXvn3{YFJc5jLgeD3BJ^8H8oIcG0`-3JB)?vS{{r1P=E)W>b=ye0qDZna~BS9jBfp#e;zDOFd3Eih*=vER#;`3{|oUc$FX^H@~JIH6%+>!Ox9QRz59C4zDbQ&@WcA=S7kA(_zdAu1H>#Mb&z@q=cJ<HtWJ+LtE~m$13_Wn?Xn9geJE}PzLmM&8~;LvR#Ltu@v1RlW83}HZt13APHaIZXZmpPn8{Ci6P)2Z@L<VS%8Sr6ym6P7t&>4Zj#7y4fdMJ9si9o-z~VzD`I<HKwS;+<Zw813%-JYWN=oTaqO7!RH+t8{)`^VlR|46iL{hWu{9i<JSgpGBk9d%#CGGc@`+!O@S&C1B{`0CQih40&g`OjlGn;^+KwV~jV=*i_4T!YBH-18VQs(TW9}4ZL6O;7(8mgjYPNPl%}GlxMo_HE_F1!XI{&PF;++V@I0QN7a{KpH>of>E`iScj1P~JkWj48aAN@nNjWi$V+&)RN(d$!w0>eRhA2hn4vY>7+TvwV6mSsW_r8L1D{c1qsF;kLp7(&;e{xONxc#&aJ!A$?6U@jn!N)6+q5<p!n#p-2Ra$zTVqva$O$<G=ar*Bsel!piyRVru9VHrlDo{=7CAc|6l^<n`r2@+br9%pI1wq)<p#0mc87tcN1v+hYIJQt!6>)C>56F>*RQxI$#<hIrWvCaQ<Z*W)L&k{>UKq3vn)WFwbwPt)R*>vPWXJ_a<%xw-l+M1HbWjt+1ilb$5jw}oVxIG-;E+vEm>Dvz}#K)|L4|pacRal!Ow*Q%Spx*o2+0A(SnphM+?x;h;uFkuNnA39W0y{MrK5RgJv=zE~p)Yx}3_LVfHY_Ea8h06!tU`-3v`FP{+K3gg?Y!`zWMNA@%ddDt;Jt#->4Z9!R~>MM+YLZ7y|gWt^2ZiW%RFZ0))HR>8-GgvPW#VXbzK@=G8+!TGQ#P!*MF8zEkH|#6pdEj%ag$+C~Ag6reQyaD(rr=*Yn7?2@gN87a{N{<W1Q(GL)40Y6U5&qXX_{()W$fu-2_I3%;G@Esvroy;VqclB4@>_L@vx?y(;adhldVDoS%<ctunCC6|mef$j?2#vX|x`X^SYS;aDy#_5%ITu|w(39-8j{z5=hJ{Ty2EdJDUb@53u*@1x5N0p38dEIKIR8<EPQ6Uq8IGxw=zeC$iZJ9zBG(2wO4pObajm*){0osh|Sm|kaPsS%)+6=UVy1NGRocdpbzcR3q!$>|4>pX6#B~Dee;{ga2Vj@Icfpf+8=Ey^2MqlhaL`t`|1N+qvsJk314PcXav@`f4Ds~r9r%!aA9Qr8zq{jAGTTCVI(HtKFB1jRq$Htj5C<4xMf;4AltDc?%UsMSXjOQH$zQ8IjohL*`jrs6V1iH1;(o4x_zie`6$LTX798HNzCUpPU@djW(?1Qb5hs@ua=NYZLd??Ww7<x53+KR4aw0N6s$4Y=23kXXFNmN24^*-KMBO6%(b20wM7hTB*bH2|ksUdLQj5Q@&6!hPVM^^%|org;nJ4V|MW2%2S)f)+GJZbLAFTE3i0%;4O{n9|djOx`+494-@O8W!8Zi%Q@ERSL^Pyid-cg)+&LPPVNG6fb<oJ_!F`?S(bvos5q2`CaO;+%zi)`YpEqHCDhWR~w=wTqh3g(Ka-X=@~>uNn0?@25-(C_8*r5t$hl6ZcCb#hOc3W~<}j{e8Tt@#p1i7A_3&LM%kB6?0ZD*ATgBY66f%2wzpRFvR-svUcL(z+lsDlQsc3CPEYM>n(o)kC#OZqNht$NnEAZOGWY5g-PIwvgtS+blwqTWCJp0s50L8O3<D`Cb=oSZS}&p<)c<nx2{KxYt6<R5Q3ihOA&c0NHcoQK?b{D|9`juDkC{t(R95LwRJZ<d!pE0URgFMzqX}|P)*Ng<jMzSMK2kn)f6rm$u5lOepL-7eX7P9^`hp2>e(ck|5-BlLW=yf!rk0oSt7dt`XH7oPTc$9!jXO$A{b~3$`i@G8$qwtR%%^Nu0u{{WbZ*IfL-Rzuk-x0S{J2-4}0PUjT>ZIIi!2kH={2<H_+OO)v`t;L=18yQz?=&fBpV*BqFX*?mfSDLb3)BecYkZ<wsfy21X&%d~PEbtNZ1@{Bjxalbn<$#uQp4Gv@zdhJXLkm&YrSmZXZctx3;$u$(<C!q{En>LkK?ku{x~jbYD{13<J5fjMR_!UB<-*)=-!H}N3gFK{_^3^sHw;bCGPieyymK%O`YQ~n3W8SIAcbIw1APzT4C*~%boAj1ceS!FV_J|#{~E|Fgvxm7M_|M(EsI`q_XRuK@GP>Sj3F~{P4gRkflqZl}J^{6@}`m$1mYV{G2&<~7q(xRi-+YBL%RDT7yxGK7=>G3kNGzk*A^z^s58r|?mcK2sEa8YZ4;4Etr&UDQa+-UT(k*$lRcf5m+`iZBImCJKE>T<_j;ziGyq{22MzCog+=)>E+wViZ_M?-dzv%df$kUF4g0X=S^=Q?`V`vy~vB(tw{8sqfXxHyBT%y3da<`tH)V}Vev3IMFry^SBEuXA_w1lR2a35?TrQXU=kPA_wz3}};p<*q|BAS~guw*XEjdeRm=AZp1w>1_s}w<mnKJWS*6ntK7sWi@_xyK<~>1|hs=h<>=JIiU~SjG=kC`AhB~#k0qPrM7S4KuQ7`$Oyo}vvD8vJA$4@p8PDuKs>l7mE6fwbyHZR&+v(z)k05=xJvu*PDzVjJTDmfNb(jrPfjHg0vTWmvB5tf8_&k9>A2i(Dk+aWPxI;LTXphA*zMW~%>Uo+A~3s7gc*7qPBD(BEENc?(7#P25UN8_4BLf#y>i-tNcA!EiTw_&WMrh~#npF_7&d<gi5dSYxO8n$I-j_d<}37Gz&auJR;j=i`eX$DqI0wys?mxgDm1Av1>&~#EXv`H;~Rr);aK%$E3IVGe;WcXFRI`ozCwQm`jOse+U_v1yh8Fb81_(|-Ubu#SnLAoWzE}f?1IL4!<XJr;QNZ9O{JOgan6~G@CmWOOM4_VMSi+_c?O@M^TlTgbjETCgcp<^-$rIRUCAYHMIteBPvrc~i94-2brBVW&g<8}c_)$?t&Na0y6r6RZxNvvb|6gan2*DM6TgmR80kV&(2k&{qPKc#174w%C`<}Xf(1buNhu~y-?|)?QdaPwz{SDG`tc;Y=5PG#Q*N_$@pi^r>{KfI)S=vc76>hh?*me5XZ&+$J6&xq?N>6q%QdN1;yyP|7JOl3ZP7i7>lCi~BLNAj6KPN<uQ%JbK&k)Jzp<#Qz@^;5m<66ObV2dO1FviqnEx3Z4Z;G8@BaXof}(e?IpD~v|Dp7MsT^~C`3_={B3i*u9*`L$^+Q^~o@XNS7=#k3PbTq}!A&cw@|SfI`+N#Bnk|Sev65?(+qe*Cnye_ZX@u{a03R%zj+{VVMWm@s@j1|g!vXxVzh*iock{d@Ecq_nb?N)m4dJfwlg&+APMK4BwlLgvP7KouKdi<JoU?vyt(0M{wNeU#1Z9#Hz`eztT}+6Ww-NM3tOQ8gcvADm*K4#WORTl`ZJ2}MXC-j3yP%|%poVArCFBGisvFui>F>Bz@dX*S+Q`cM1vZXD3w^ue%3LhFb^w&8KLj5btGya2^~)x%kms~xx2<}Ry9xm>4Cz<Fa*di}dN72F9$dR3s1>d|>^ZSyxSDMIDw%%A0SCrq2y_f2EqYY;2VZo7Ti>vUN|Rj7NF7~d2SI-YkPZ7^W{N9GoCc68rmNfAmj^I`EtAsBEdqYk8?ScEXPnQs@g_89101`r|5i%Kp>V1#yh0ipl>sqc4d6e1+R%R(@f@K|b9O2Mekj|l8yH0`tpw=k@8rZC(c94@JbB!gZ25RD`h!~yqAc@<e2bj%P~b7nS7?7XO29Hh`|UbgC|T%YJ9@;{PKCw>Q?Zt0IbP-4@l8(!zt@UBdZrWB!qVNWIUlL!CO0f3_+;y38trQ>y+3)~BK9Q={kZ(&UeRqQlE?>JbtLAW+%O;qP+uo}e<cgLJw(3AEk6L7%Vq<0$wtUG%p@Ru=VXB}l9`fK5?@FZoQ(2Fa!d6t8{p#L4?8_4ACCq4gq<xs=%K>%oL>futD9@K(Ey-7zvP+&--Gd(oq%Mtz$1F)OTyfMa9OwA^=`L2(}wrUUDZSbtdPT`YyyG{vnvd<0Ac_v0aD^qgYaH@0<sVtWl^u49^Bv^ZO;Y?Upu=w7okTOgYMP>k!)}4>PjDhuY-$Id@U~4!5q`#wOyuP8_XF3!rX4V_Gx}JXd@?$QCiPpmT_&Jx8-Uml8f2@>t}bK!O-|~pocSJj_}<0_*GeZIneE}?}jzFBDS9FuZLiW77R0M-TWb(*5Nwi3Y0vi+)tn-d`%fBHKV~5*w3u8@hiYRhqYM(>SGVVks2DA=AiYJ1>AUC04!2Hf8C`5w!^L})zz*o%diR^i+E=ps^@TO3*+-8KI;8#G6pM*`6(-Vn)_Qypy&8>%wh`+Ir(OnX%|XjE694h^dd{JC)S+)Q~MBg^bFVvEe7P|A8P}_(v}dG_{kgh(2tmb*CSv{Q!Lk|W>PU61>+L)sBtK;k;o+xtV1QK_B{?~>23Uuo-0#6ZK?7b%4WNUAUnNv18;WU6O2tEk3yfSh$>&8SZ=iZ+_9QC{?CbE@sX*=Sxy(+nk@+%g<eoTL^-qJhsntKZ|WF@5aujlC@VPQ6g3Kh^L508x~xuE;8c+ypE8$|vZKxTbV4?P&Xrq^S9`MZw;RnKx&-WrHbw32WC;@9rW&GNFci3?#D&a>iMYOg8i|x*KxTLCkz9-DK5N-JrTZna(KFrMQ1VKJC_57V77qP3C~b#AhS&s2JjG1N+s|OkUTLC3IB8m4m=kb@wwj63ieAaGT~E;1*szR+TqWa_SI=oiG-FH#tQh_Bs4x`^qq}w!?X!PWw)~?ZW2Qawoc>0#C+mkuAr%1k0sGD682>gn3>;}7`|Xx>fe)!ZaBho`K)AH<(L>K9hO|9{xEI873Kuz=Hi|KbvH()SFwHI)z0b%^;ZX<SjFobg6ay3x-q0Skf$*ynx`Ln$_@RxN+w1@F%!xvG*x5SN*zh#1iUzO#wRkvUbl$Tkz<LBaR}C4wfcD4j$P%lgXSd`*EXEq^ZY}G;&x=4!wUv%4`FO<<jwZh4C)OybM&w>dz)d06<E|TNdB@O2m7H4{pS8w)wQd){noGKPbgpQL*Z?ZS+#ArNf$44)or4-WzX#`8TE^2s9-CMZVdLl46%RyktyNe+l=5htwbhcCvTK;=M%?>sCz<Vz!CPJ6SdM8%pNWD;*3*=oD&Sg)148^kGjr+NBza~yLEXVVMr(d^8H<@$IY}*;3WtNAc2Td!kycg&XK6fdHU$`FSKr*-tq08H*q5KmE(pqoRMfXKJJSPw<wTwPuME;_2QW_naI+=R>79ONZGa$$V4VhsIpL-zURnij5mZz{xWwA+%-ZW$p}4balncg?AMyoUWfi^S)Rj8?hY40;=-P%+rjE*`v0xVyh{U=eppltJBIR^~{gQd0gKRP&JZx<N!PPRgQxzaRq&y*jAE0t&^d!ye&#qr8&U!X#WgxG-dZ;+V&8}tO&tN4GuTEe)(bPYsm0FWoin*0BNLapdJ~>_!)85G3B01dobqPA0;A{YkZj7kn)sz^g)vn2k@(C}ze5B`7VAduc5u^iI&B7@e8@62H)HQ|ql&pz%uj#enfQtj|ww(c+u|wjSc_1;E!vL6V0PVY18?G41xcgH0$=Sz4tehc*J}f}I{jsk`iV5;Gig;6|gJ3*l>Un%F!-P|rl1rUrsUzjFF0Yw<@k3->x5>33fS0N{LN9>IG}{r!dHdRpQSPn>JX}eBYRY;B!s)NNFgPHeDBXL7UExU38=mZw2trY#i87Ch8xIDyBkeK!J+9yOSusBlp*A;r*en`ZI;4@!!o50VC5~@P@EBbDiQ6$3<ig1aK8>Z`vedlW+S1djKzRXiatKMqmg<K2QA~=CxvREtg+UqHs~;Ouv9rZoa@>Vxy_j``u=LICFBuj=>0j=_oK7Z3T?1NzjEew)Kxv65`jhdBB)69J7{_I3CsC-hZ|R&wYjJJ?R|jY7AY;c+Gx~WFFssg*gDYpzvQiy6Nnd?q%0QJzof!KoV}aWO`D=4=<g;)z@D_wO^O3P4i-&4`sLSXZ92qp-Dl_x2)XYw#RS&&dD+z;NZ>H~!3c3BDp)C_ZO-1qe0Hsm~r?Q<*4!Y>A&7+o3x%3K)z3Y(hv4>P=mp5v<irBqy+eF3hFs*IoKj9uSZ`W6ph=%^S6dPp_7Oq+ythS~`J7qG5Z~(Nsj2f-k7Jj%LbLDcvl_F19Zm+0Vn|eO1NlCYhizqWu5gjMe$PM14Wy?&-Q%Hw27EIRq729cCv(oJ9Z_D}@ct<O-kh>UR^?<3i28F?&2&(MqJD1PV)q4;Kg<Yc+93sW>D^sy;%=qc4_4cLFvo&|l2Cg6X@9g3O6sNqeLMWWWXZ8}CaD^Bu&*5ML(dX<L5pmE95K0Sit%n_oh{woKdn!Gm_5_!Jv>@}7zEb8_-PX<X=;@0M4+7OqZlXgJ%UohW?$)-Y*QDHmL~<xZS%O$~E)8b*=0c*X=Xz5C#*Vbw!tvEs#>$B*JS(>g+~^TO>NLy9sS*r9MhD`lLSj4u{lqdO?Keox<3%X{JA`}N3Lv9f8j{zXzjJp4cknGuMmIiay%VJ@u3+uZxd~L*>X!uBsTGGO3Gcz_0k}d;sIlOdMfg)0Wq(wd6yvzMVZOK<bRAvh3w;uCM*g~Bc#sFnf=~;gez1~Sm)Ciw1$rpRn)Fn=4JQQZ_U-v@+$7FY4PP@aw(K1IP%l(l8hyP`H)VT&GpV&+_?pF3TnlVL+(;*CN{m?F+vuFo!5P*M5#A1LNLe*hGfn2+nCMe{xJ*#+TqDT)J~3SOe=igQ?rbWdLcUZwC>A86`(8uBn!VqVTXXQJ>MZO)c=#~a$3!Cv0_1OC0xR(?1Wv(Wtak;NlNy#2?8wV0zjaVTF@P&1Imu)##JXhBSwbGU`j9?)(!8*>Dm`V~90%My{9wi97yHJDnvFH^r+Z>XN#=e+qWc*e;~#SEBfO+XQzdEm(PMBIYxBnBKG#Xmq|V*qg1GgKW7XT^m`|dA7<xjbb;<R8-}Q_IkK|}YGUXU5pZ+4t`+zl<u)r~j%>m1pbT*(`-$ZgG-xB(K>)%9LHGUY1k5MK#k=HKyMsOblqJLIRhCsf0;Lu8ki_yY#zcaWW#t7Fu^Es#%PakXTEvFn_Z8fqvb8RiLVNk79bm>-z)2lf6pKivZlo_A7QFXE)mnVm8|JGIX9-+?j+RhX$aH}1JF;a_aRrr=+50Hj7&kG}tnBz$>aIw<kg*nfd%f}i8M00)hV%<@Hz%)Typ0$t2$vZ5_Btt)?n|5Gf`?J?aZVGtp5J$mQ_7vemjg7QmrAQG1PS*}i!OM=b2U6Hm(9os2qgUe{<ZZY9hteOTY)qxQ1Kx`8V-~-L^lG?5&<N^Li+xjJC9l5@c*=6*V5;C7(T?fdT~#Te<_Tdj$YCpzLwPYKJjINn+v&3=5S-A9<F0i3YEDoEWjv~C`Vs4irH9vlIY+Af!3f11D-F&iJx<U0wBwC8vdeIYEhkS932Z-lU)<&@0}6kOQi6aJEcE(Md^u=Q?VB36n5J1Q>Eroyv?70TWlC_kvMXd6RK``$w215P2vXwX-MrOfcl(ecn*w*sGMDj#j8{rU>Y1!b&tb^i+$>1B9P?mBPh55$=~5SdkzA}8FZg>BHN~P;G?p^x9Sd8_m?3(>Unf}*^s{%d;~~FF)$o%ISf~hY!DxM!KS>qOi~l${@2eQ=iH8q5286^LQqJ=uH0&j?&k>~EieeAjlxV8{SRHy3TsJkrNehUTt#7nsu(!+LgV&S0ntx+%Va!!;k@>)JVY9}ID=!%#wb$-X22U!Yb0I(WU?T4Evxfh!%|UesUuN`m!_`^Ale_rlrskc;vvfl34WA^#`GR6t&~E==%(M^!srwOtSK+|dy0cem<2(XUG4xR4(7WhNFWlnq39k@Rht!~|?G^OvoRT|*E?p5Y;3eo;>o55m&^bHabX-l8XEw!(RH(;VX@L1>Epn_Y<N!|77L2-~-YL%L{$!bgVHcy6RIIA(d`xWu=u%iQ*Te{oWEXBssl{R&_ff;<_~=%VEquYtb`BI5#@Lsq>5<t*)FSSDZMC%*1(>X*XGW-vw#HaIpznFgS+Cd&BkBk(Tkoz;5CHl3W;2IF3?4*h_4{HyC`~h_Vc=nP9jmAmX3kJb*5(+u$qZ7h>2(TyZJor1jAJ$tE#Lp;ej#QbZRfQ*4-GQ+EH_;s5b=*9=}4XjP{}T7oAkccNkQHsl|A<+rG5IAxwz*^O&89Mh%*8g3e)BYZGRpNZ3+d|)E%c?XZXpUI0fp2p_gxw2NWrbLf1;~x$&A9+fyBQ120At_IfR&1DAr{!XiHpG(RF#-0Iu;(fs(#ndG81g@ad6LyUwJP)d}<Wa>*ZkYVx<+v8}a@UlWyOw3o(*0XT^_KRrVKuYyl5+%mH?M!qU6^x*TmICFvM!mQ&c>64kZn$lz0;K+9AKVp-qlIz8uXz1xDu|Zh5_W(|Dw|aY7*?n>b#s_78dBE|4AY<%0{|OUMG&#k3`(aXbd3^J(|VcZxPfq1bD|;i-mvF>4J;2QrequLL<jV8<4oOLjpF-f$|$jBk0_@p=8nOQQ4Pm=VZ-lcmYwoTwbs3kF2fCUwh~}^xZkuJRkq^Uk};doO`^`}XrixTk%-|c6*?Sd6S+@mK0(VBW-AjhKGUj?-JFABmQM8eqrEpp_B3EwAQG*=*fi;q=iOPFK^;rV8&d-+gd-^#xm|}U;YpO5l$O@dwk*Y{Cnhf~5N0D0)oF&(RkU@_i2Lm+VqyVi7g2dc{|J{SkY2<pov2%zMioXSdki*;x&kXZCw&E#!3R;`)uF-hs77SE=kzEM9M<lrvLBFAp`S7>5NKgJ9aTwi<g8#)!WP_X_>zK_rp(n%`7sWxF!_0{yh5CXo%zsFRK{FcG;nQ0wAMEkS^V)cSNkKMLc3f$UW<XIzw0Qfm4+1=QpO;M3{GJ4)CmhX4FxcNo_k+$9e!xChqqsv2`Dl$$5P+93AJgp9fGlfi;FWkVr|wiIf_sm4S9!R@{ogNT0#>zE#ZCE3xHZzwSPZs)HJ!Rjm6#`nBMa!ZxdQcU*aPOz(G-=2@dZXMMWnm3ieA;pg2XrQmB2Ca2RLQX5jF=f6{oeiOQn?=5A608|#k`$W1>|yRsDavjt8o=2s+z)qFU-%?^z^*kep|wXDyGb0^Exlay)U718tzp=cOABxc=|q5U|CyIRP9`5g?-XsJg0$`n=sOP|5Hou^ud)dhi3Q$_$t*-`>>#&Ed4l4<bevtjfM5~{Lh<y6`RLQw|?(4>=T6zhDBHdHvRtY8?!L2(TeiFc)gMX<8N<CKvovLw2D$lZd6E$Zlwkhzm7B%-&uqh?A+Iz({Z(Sk)mNL`LsTy~-u9Rdf(*jujX+7bUXOeB(Jcjbs>=_1rnWzdd^9Sk*OW}16SI;(tZdWuHp92pfHNnvG9(MPr_rA%&8Hp7=dWocxj(`0X|DIl4oGi2cb!7s%mRLQiN8i&6!HLuHyZ7u@76NYBINT%}IQX>@YP99A$&glV|8lZawZ5&%5<26))oZ)jsc8qN$dVUg9FZf^YRvZWMYcEaVS4k>`pKEE>{xVYUEpI@qCcqgXebTZ8zr#VQP6d+3bndq5t={<*Vy%BTlm6s((=5JySd%O~`>9C_76N?Y26*Bz9EeTCq0D9s{7e9g$V_m>>uXf-p}D17G_9Xi^TUs4nVd9V46sKxH6wdhX1kh!C)FwpgQ>L?bpNuP_?pS{NJ{dNbV^RLyS$)};`A;x2QTT@(3n@lqJ1T?JYXG;l2(<V#Hm7zQXF~>lEHlxw8VCkddX=H*95-<->en}C;+B!Mc{^fYc$ehhJ!BTk;>N^+?jX|bG^J&;EPJay7LK!I7YOF9eepSQqC-O6%+R*3`cp<v%Bvq{2ByBwzo_dtCGpIKc0Nqb6ZkhMyx>o$5LxoA^m@utfg{+TV>;%SbA4I(Z%yff52HriRZc!xEY7%DiL}=CFM29_c~SVSNlH_M)F1z1ms4Xn7zz_QaL=Ca;PVukxcoc=oU1Z!!Do~8t}<UZRvulGmp(m#3;?bjmHw+rMM|b`L7r~lps5u?GDgt$Y|BMJwH<F;;DFPuln=Qx%kPs_vs-b_4v`3X?B^*@ujPLp=N8c{xnF<47O#)!C1x8*WyG^86jKdn{5fHsVlq~&Z~<P1dy9k=V}T~s&%vuP6OFtUTm#O0jvl+^EP}j?{u&0O_9wQ0u^C$TEj#g8ost#yj!?7G<7A-nkJyxnh%z}I%V5NJvQX3;)dh}b3-G*gO4-l*AB?nNr%m=9}v?(z{Pxghw)BYVXX2ybF?CQ>q)#KA)4<^mXW-KXkwVsVeY3F@a$$D5%`Ifvz{3rlDvUqR_#Fj(2rjHWkLcyO7cdR$K=;oB1{R1j~{P-I98@WBvKjXY-)?;sjW3DMXSXu9KT)jQQ?n0KurwBTgl(1J2c6Y%8LiDC?bVOP=9nHnZRJ8;t29pmboLq@s5<xU3!~nSM!lnB7t^qo{DEzUgk`FX(LabXgvc_^mb4BgIXE*NHHVVG~m)3#3H3%SlLP?JdmX!OrrnAK5fsQ9V}@8DLc&3J`xb%&A_B~IeN2a$qj!Ut<%&wI$=Uk0%j-BB`;`~(((Ly^E{(j5xzXB0qC0knphN)1i-ziz%w!X1K?>fc~zpIO<L*b`g>t>BI9aQIQI=xaw6QG)wp~wO!Msy`ZN(NcMe?rX~h~kM4tOEu;js|yU9VoU0w|1g$SRJAmbLoAaL|BFkC00fT;?l26lM^4s+$d{Z*15T=Pdz<1!C8cy!sj3!XYXbJDEoS`nTJ(D8<Ryey8*BMbj(<q-kAacVj~uGmn)+zK4Y%dnKUJ$}5edb+RxV)lQLhGKh3hM;}5749&|t{PTr-;p|>cSfk$LAo{zZ!2073dIrQ%mLy{t=hgj;coT#^k3T<k8*{S1&Xt0=wwa7rp_12I0L7|o_3oL#;w7J-WYt4(DE24(ZZ9=UpfP=h=%QW_zClf+3F=*n6AJEQv3R9hlFT~)qWy`>Y&nDLsTgQQv>nPav+;yd_=6#<d}siMlI@ispesm;OYfk=jmns=>~F$J9|L)cp@Y+h^-(oCtMoa^z*uZy1HI8B3!P>92z9>#u<~4ymO`J2}$aydE!skf4!QCW)~D?S1fP8l0R4UP;_D8p0TQNh;Us0`}P}$?lw9~$C2-^3_AdZ2-IuTqf;-BBHa;JVFt!9oEI!ThcZZb;}9%j0bw;bTIjz!%dXG>)bk8d1&Me#Nj?UW@oQoarn8bCL-rd(T?J6-12&hRwgo;owMXA9s*C=T7TX!2RYOusqN_Y@J2H&Adp3|oLK|G!{-4zc_}Yd&?WOQaKXe0?SHVKhZle_|HH?_dBee^ldZ0Po071Q+I@Ggp$|^Vk#Pchq4dBXL=G4i6vQQOCng3TlzMNom`G#PEEJHxASa3rnt`uCxm}KH$l+awLl|i9msk8+<YHOj3p+t^M%#N;k<fJm3B5w=Hf@m4$VeH|iv;;l7TAE3uO20s-r9yWZRiSDQ=-_#N^#KoSTrF)Djtk1mESK#OPPut5Jz1<@g^oIOSOjZr3<=G-?Fym_@5|_g5Cc6140QEm^|kX%wE}_SSQZb>41DdDZ5VOdYMC#g$t5-Vp?;WnT>HvNS9E$#o1guXa$0tt|AkJE2UV+=P_!>de&>dC7i|(}-?cE$_8?%DpvO&tg0&u-fCGXXmkckTAtYQe((vXsYe7}1;3W=|(97Tw7ERJ2i9>LFMW;D3he7Cf+@wQdppCHASV?%Sf_JO~<CLD-P)4aL#9@JPIrNvaF9SP#MNVFdulnI9cb2hfLIMPx@E}o*k6hyLI2SZLZjR}_!iNPU!X~kLLEAk7DL^m@7ZsoI8m=pdB*j+$Zt%vzUYKO=MFh=|&o1O8;K;!9C=ca}TT?t<<Fs+{+fW$!x3JJHm+zZQ#0QdNB5+I<kCpkBh>th@X=T@Tu)EMuX$TrK{SSj|m&Hhpie>~T@tn$WN>%BB$j}>8W4&WoClrq_3W#V_Kz`P0uhu1DB{u+BkY)6;f^s8J$R`*=Ts?9e9k1TU%Fv2kmO_f$$^isce{9mV+|ZNyg$z&9UqvvZkRo%z3V%WxL|M0I)%1<1Z6B}aa1YQvtC(5d77PMID|V{pTsNh<K5>k!S9ZFuhiLko2BU7lH1~Att%qbo^!U%tJ%tbn`J`Y~Tu$_3fI{X-HeH0>gi8J<E|m+sUElmV#kh|P+b*W)L@}KY->SjKRe!>JK0df?lcRH-srrloh-$><!m!Q=Eg&iBa8zwxH1r<bT#u4)8K|bP+&p`NN&-|yW$FW9zheZ>yoB;!=4Edh08S=R-bp28GuIFbW6mh{OW~{*g&cr`#OQ>Z4rhzpa+-b@Y^Ll~c+KSpG)by{SVFNTs})k8#T!>*GFW-nvTwqwAJ;CkZn<j{iT9Kl*OW`zn;=0V+h~`(VlA>t0k2CjKoew-)HwRvNdFSco=M7PH^*Q#-nOt+p*$$?P+T-$5hCl}NKdu2B+`!O<EFdHP$rgBKIZ3jg%83V(DytJc+o{9aVqn{M(rfg2sB9(|806}<`c9X$p>T7@BlLLzV4}vLpUFB;A0-z;K*kfL$v{rBEOhFRWBarFa6;#p~9wgx!^p6T)}BO3bLvNa}^%p1SEI}uEOZocx}MyKiBUnbN9ERva7QQL>|RAUQtN5+%`$=M42YfiR-1s{<_GCa`8&!^;rK{CKs+b^ptDP{dk0e+xtI1cmW<U{vjkrnF5B2mLW9Ew>vQQ5HXG9yY|WXY5!Q3gu{|HOop?B2q<bojtdKWKNN?i1RvXZad*ntLJDg7sEToP=LcMPgED|lXM_wepag@`vA5ymDx->3Pwg!?Wf)k#$Veiil4G;c%GoEby!2Rg<gZKWGi$Qzb77PN{MK}<O<zl*POIn5jn3t#-_nN3Bm*>G?^L1T6hhvEQDu7p*|yF5rYB4;mopnP1u_m7gg)J0YFV_X<D(hL>!c+wT;h_WigTbwbBNmnQpXfPB!M&&t_5evm^ahO{1a3FTgfvAkt9vjV9n61)d$<DOZq^V40)<kU+YoJunQ6Atwc#&=t&ioPHU#5whL^^kk?d9OnBvv`66Jkc==Qsh?Mt3vyVP(4a$tCQqIfD(*UR<NqS>3x-&yPf&Z1LzVOnWfgO!#sz5Y?*df#eP(3}x=6gW)pVP4kx@v;(WR&CC8QfsVtL>*jWstnFAm{F@cbs1A3mxcgcMIP;nrG0fUQ!z=8uIu3lL%bC8pTm*2I<&8mmlj9E}qGD_`7!*7ovG|ES^wgl8H;BK2LeP03#YjuxOc+caUZrTz~E&R?Hld-7QL*4=G1I8~cw>=>w<~WNqe)0lW48VNU3`_29-gz5tI$lQ<yxSF(zyN(JCZjy@zHHT}r)kyPY+L;jZc>vMWf%rEB1q5VV4EaA>gDZ01a*`{5vL>?OWB@Bs2RAiwTrJAGdz>;CX4%&?lsazPjGO>zDIV6EY+C2wn0s&ScIP95cNqk)pvKXt*N#Hl_+7u^cG#f#!GChLYWTYhhOA9j)@Yjsm8r1xHorFr+2Zso5v@i?HZ1=H(Q~k!TVV2RgKpcD2egv1`?^3@Qwc4BQ9?*5>vv^<_l`!!X`eZ#88}i7F%(+~BNd_ywvb^)_Y&c|uVQ1_Y=i+93rv*0QmnC_gR|={_a&V4DM28&&aj$gO9@@6Gz$Kf2=TOW@S8)o;IFrxZ!=_l<Ps&}l_-KL8?0=M7EoH&~nvIIAg+*Bw+NO*($#+4G+@I?q9?o%B4I;DKe``09-yp;A=`5irN9Qu01VRGO|9=k;t$68s<p->33+ilg!g2WN!<wt(!ug%f0NiDTe~ireZ(spgg5TBkAz7Kg;KAdSn+@fIJ88t9EDX=y1t5ZnsU%^M2Fh{?h0nI){HAs78gp>P9>vp^7$egf3XLi&E&LLQ1;(@AS(QVk6pf~rU_LyR%TezeAT>g`i%=>9#dZSZ^lX;L=r|dgwPPxEvA>j-T+DSSd;7<Ry)&0(7x$uYHXoU~r)BSKT=jo32`5qq^*Lbs@Qi*9U1;=*c2G9F?cGE~ij4gi`Lg5t@BJ<O{wscbRJOahVOJ27z<0*Q=VGu6`p%yQ;7{y{-2_<eB=aI37nTwuwjRcy&VdBOhbOFks_OjKHOC9WKp<{Tr*p^&2r!`aqC|oe)nefAH^}i8S^C9Q>1tb)(OhPTDbGXi)v&=NNGK$U*ET)Jy$rN5Xl0$cuJ3#@$Ou>#PbKh4?qQz8@f5pnHj>*CXzexRst_8>$4_eqL5MwT3$?R;txu^5hF5Ovmw%cqH<G79Q_c+y=p&=_tWF&eR0WDqmH9B}{>)-kT|TDDv9yj@0Z0E-s`JF4q;?B2%nO)kFF+6@J|NgI-Z3WKnkYa4X(XEfYnD(eKvuGrpF<tBB8Vng8uC?70ey!5sdg?BBSRp^&;$JOQ~=WCe)?=tk0uaTW57>cUC9htS@Azm#SBvLVtV?EXJtgEGC0I@T~pWw4C<WC^XZJeWXXe_4J)+KQBaGlKWw-knvYzDAy<Adtux(qaNEx+a#T1j0oQIDoNVcvy6ka+{^J#H5CFv`Z5!~v-c`vpDr2E?wQb0qTMATTgaIdC!`}ev?t*^RD2gnlV)^U-;`r}pz_b!it~4+IT5Mno8y|Rw5^=@JsMrW6#zK_C+unlDxAJdPc-bZwPwBACIK*yn4x;apVf+cQwJ%K90gr{x*h1EKhU~w7T9@Y7RNTT}v3@S%;mZ>qidK?O(h8C#dF{p!YA2}IJRRs{nEg>P+OIR!8RsAm&aB0M+#5|#%M(N)Qpg>&(9J|IY!xu?_&Je-C9MRPcsX{OpzT;mVIQI@c#g3B3N!v)ENRMk*5z;q+_91;9ARo5ecTRTb)XtSsM$?6_+oU`ne%xalU&yvICh>r=0)2F{`rl26^X21FDR18fJi~a1<0=BJuLFxV|xFG!me236OQ8mh$v?dyP;lN6d8NvQ}g|du20O)36#!KGt52seUP%&sBK-}>ptbf^ig0n?ARXkEro%faeN>N=PR^=b=Tm<DL+1-Kfz=kzDzs?+|4RjCFO(u4`)QXqGYm5`XI2k-2962eqMbCxuiKXzjjNXKk31q(X8rF!-!+H*q-jS%fk)iy#20#`oEs(;Fu0;_nLi=ALDU7^}5{g7geWHhnT_N*}V2)FNxg2VkXS#hmtXbN?jA+`R+cZ$E#=@FN_>~Uzx$!TapKS?4b}LTlVc$x3CF_4<3#Sk{=T!!P=2Gv^VInGEFJu<0UDzoDPIbblZ2mDl9jy!!svq>b@%3Nul^MlLCLe$7)*ex{vSV;S&!M^>}`J=Z0mh?V0kfq{xoGF}rTP<dL9Q_4r@Bv3>Bc_Xx>%bO*0)^-AU~GwwPUqg~VE9KRFH?!^~TT<U;kWbJ1t&m!Z;{64wcb2{0bDcLwF>}-|;37D79`sQU6*>lYf?~vM3{6xisAG{F0;7zX}l~zm%20YR;5n=GJ8$Di$*}~RjnRzc*W-y`)@&h<#g<(sLb0Yx!fCT)4)v?+NGKe$zz6oVf%hN`<eol&orR%UvhSlLQj~4ugSXVh{U0E2Dx&K{~st&M5z;PNNLdRkWKg~KTwYrzL>wf@LwgTKj$U7R@j#O{RIs!{{!}B29+-}6L*SeHK!laO(5@AN_!85ao>t!;<xaAM<%r>La8Zmbt<rab;+Y&KVdSUm4Ta#}UO>ouhxhgcE+enFp=1Qb5+v2X6a>~Y&00<}_&sdgCBTNftPH%@$s+s4{5@2O)d&dtYg9!gPBgIG0uv`iimIowm!wI99`@Qdm2ZELoJd$9^>Y);4FHCAAG2*LU)S2MI9m9X5^{Jrl2AOl9x@pt+IAG>Kg)q|a2IsTRH6Zi%u2<!5(P(yb0uRSIYS47}OP3RzL}1QrS;q{~5=@U;2K~pu#o=eZrLWi0+2=Z}d|l=VN}U3fZv?7Q5j;oGP^hK@5K@R|CB21Y3;hRpj%1D_tTcv3qb4y4#Aq#hzqYjutvKcJk<zLx-GG5dk+qakrj$}-lsoP1h^yUSJiuRjfoF&V*#oizA!dchRa7MGw5XBJ3}G>0L<45bsqb8Mskl)QRavg;VdU#!y|BqbC(YZ%BBCLwV%xXvf?rXV#@kEd8CTY<*oI>okQo_T9S&Qp8krdNaCGp@jSBnG8XBkKU27c8#^u8CriIR!$JlhFYHyZhia=-_q{$I!Q^ti1taW2!Bg#}OecQ;qDTE*Y#(mzH%huS`LAc-J>g$&rJ!4*0-7NnABk9F<?!h#KaelsRRkv)CKkU>oB|Ot|iqcv{28fY~IWjTOkZLf+qB?%I)Dj9kZWy`MA#AcEd~R^%bF!OD=IysHTZG+s+r4ixy7uMw&^hE;wstZ#OeaZ9BSIIXsv#%2j>OH5*U9MppmWjPzq5SMp{_fOGVVrJ`4T#3j}~}eI_NGn!q@P<U0GpaLkK>*{O67OB;5Dhzk85f8~$_dykX^{g7aWwqg{aDHZJ57a-z}huZL|)pms53T9Y&~JbQikpuxc7H8t;PCBL}L4&`$)gJ0S%h`<49(9p@{Vor=G<KSSxWJV$~E<D)SP`$V`c!C0j&IAiZ+xSGGIVT8?IWd_E5=cNm;Bc5gAej<Of)i<GTA7KR5gAiC6nn>3bjmsCK5jVLiNM?v0D^4PS`iK+G+2bKli_i%_>m=){G{1Dwtwy37+bICcqJ}Yox305kgg*f*>~=qzs$aO)=+mO`F+U0FOUD<EgQG(skwyq#ir9Vc_x~0q5sAA+_7{0+)8bAV+eLWLYK`y_rJAAUiQWt+J9{r<AeLs-@@hQk5IQ+uKO<efJ6!PSw?qHzn^={{`j%8^!M>Sx!rHwi;#C@CAU-W=%Q{rckP~o@4=Um-QPQ}@5?a1GxXP$%>O*HM|W?dbC4lBC`&RO2$}c&xA%TdKK!@OIr!}EGCqGAWt89j*0s0x`g4%ovBLP!nLR$Z>|8E%lAS}!mD^&=j=$|Ow_9I_5Jp`H+nuOCjIewAJ>=N=oJ@}1?{V*jG3Z1ftf7Yih7dQuxZc~XUvg}#q3E+?ibxd-+59X!I=5^o!3Y0&H@l7tXGz8~r_KvRsl+5P`A|ABotRFIgpp8~4iIN<KD`!~z(_6esENo?KFp(3g^bxVMAaIbB25CxhzTgeJxEzh=A%wcFhCwEH-D9JI2&dGb%3Ob4pogvNI)PH6N_CX4mQ>#*?=rdZZTG*!38F$qgp{?96Xz`lO$v7sMtk2(K;fQfpLVWN*0Eh;4CgsxS+rwQh<(wk&g2V)?gtD8!Bw5AR(bs1`HAAt~D`KiN;guC`-x$Z6-h<t7KEMnG_Eo$|~vb=#T&@RiXTu{cpE}avghYX}_JFW5%>)E9450B_<{7*L}XI4br*n3gj|7_FT%x7>xTacU0BEL5BRITqiHb;KK^ob)*r~=rw%19`Q+#OiZ1a(}QGAl8hy4(Y}jX)TNazR*^);A~IC9H!kyF9TM(SS`ElTfl*LM2$KR9-~cv>6kyVj0!E<vAw%&16O=#_0CN&DY6&s1Kng@S92I;Z1so)=cRHK^92zMlfI3uQL4=QxkdH@+#$xGUL^K*e8W3;*sR3>Q`JlOUFclUs9+(FCNN6K5f^dA^1BCIwYq!#6Ml>525Xi^G@{z#@2#JSt0kLpCI4oE;pN$2>IT@n);B;U<Add_M4o@b72RWGz_wQi|;rP&qd@>#k5DOE{Mu_GT!Nk*+;Uzy7kI!Uq>2A(&kg&7h`0z{`NKH}`=mQeCiVBH&ppYsmD9JSskx(FwKmpN-hnM2zq0#xNdtkTMvGf4RTh&p{ulF**58BiRB&zPjmpSV8Q>XdBqDZ47=d6?a)7J|(_T&JCdIGr1{#8oO7q-?#q07kzblHd=6PLrmt^FEdgw4FZuou4a%D1i0m${#emvnDi-JkbF#*+H1*I8yaJ=Td8Mh&b_{NB^Z5v%k@=U`DHBb6b`c>$Hk|4GT{N~<%oiq6*jz=2^eg8R1n#nv*gmt?cbjm6`3Iv{ZX0^JOq<MQ_RM{j-j(W8IwK~;-|>*=s$b`T8wG{Lzj!RF?8I+7Q1#rnZP(s0*zqCiKv()oUTwj?P6%^R`l?LO>l196uDZkJWxyVPI<kQe$se|^pEA|48r^Z}Aa=Nd3*s=!5TV`}x*xvo;exmQv<A?3h4Zbx|CxZS<#ycZ|}!Drp?b!VtjLgh=}xz)YN!9p5<bRk`kJV=t%VbX2&$NCJC(PvrDV(`66jSju7i+W+iGzyokGwFzU*hU(Usz$RxX*8RNMJ|dg=!HsX6E-+-&jD+o65XI0EL?~{;Sc>GSX5Y0P(-Nchl+-=M=TRIl>A?eik#%$3Fjg&rPKO1Zlk#AW2{mQxYesDYXDKZy}LQ_6HHkY{XuRonb}{ftlppASOT`T!5Y6;Q<g->i%*hJ5d|f|t`17FG7}x!(KI45CZ*%4*)gMu%@83%%!{&SBpLLo8?`XD8Btv7H)0jV*k?Z0YF_Grn$hRF_+stzdHg2W1&YYHFib#N(p>y}M$|&JV!Dl;!*!0*BYzCS=B(dLql-4*9=CtZVRX7}TV%?v`x@P!T=rf&>Vs3rb~H3UwrdFEI`<H2^sl{rBBpHfkv_W9#~elGk9&d9JIApT66tghA1Dryw9{ey`q*XmMcEW(NF#G4HllDxM%eR6q*HZHszO^Tg!*s8nErRTA?yy951dKa1yvDAGrE{l^+Gc`%=2L%{mhU?)BH@H%rc{?&x}zN&vc6MSh&KSP^(7DwDc=RF=vco7e>ThT9JcgsbtPyx}B0P^YCvmD%b9H#VC);$jMaZMS19VizrtTohYA4>AWT?YhEB7<sbB5IF&l*IV}{YdJ~Msa@kl!e)pQ!ESZ!Nb@1uGW=~-lC9X9eYPyFM3daOhqMVIltf`SPDf-bl@gP-M7G;*}^ZA&RW_>=N#x{+rsEgurf^ynlSy(5I?poH0*Th(;&f{2-Ny1?vJ<-V}WknSSiHV_4aiDlOp(+(eJv{W<oaknRfi9Ef3TY(WUYp1xN^`T*(vWj3`lKk&RH-vN6H^ff6}@yHR7hhoa4O1*W{9UO&V<dPxLHvv@%t82J!e!SMqyMZ%S7zcJ~U#g;b=G)eP!&0?p*$JF-l(OPs)Gk96hd74B~^2f8{QJzZj)_>-g<9Q#|+Hy}}Mc*oxl3BYfqzE8ZS^pTeD2{QK7tyy6lxy>cjo!0_8`<LHIqs6}No=9$f-oEhRU%lyb_O@xy{i9`<HgOK6M$a^xQ1%%*%20vMP%lFt8#;BpvA%m0v1Gv7}5kCJ1L!j;QG31U8zQ%C3wI#pDk=wTn|25Y<J31qcv0Wv7uv6nH($Go7LcNaRvP<^n1`_G(%5MBFs%r=RB(#oqY6jc9&39{oKAxG6I@O;T(ZB*p0tZR5$WZA(AzdJ8s9eM%JJ-RDX#n#um;l9@F%uJy6nQc_(y!%jPB14c_OU{PXUagaZY@Az7m5nEkg;O1j)J|yZNbrDqm;Ops48HHn1!AA&<;d9kD&}>v(aE=jF?o8B+qOng>X=t)+Dr$%&$+qne1YUsKz5A14QWL!jkM>Uym*3LEXE%#9V|D<>J&dm;^jjBnVOmG7uR+;w4B9kT&4WurTm}i2)M;Sv1&zbNkVOKYop6=FDiKYU7TK#A?!i2?fChQvli{B*t8<*u~yONnAQL2M$~_1ZBnjpP9{zCL(jjZbK)kaB2*hj+tZ0Nr_EPs#;DY$5%8n8y8`77-N6={5fxj^9~b^6nZBb0QlYJYw`7ituz1qpjuGa=WfgY4`I7}gzCKMzh)Zc%Ez#`$U8CY`TA?#ZI5kqs$g)R1|V6GD%$Z^C08JX3t<Kp>#lp+pY`FG%J}|O{;ND`(N7!n=*v*9%6+^Y!G26q@=1@5U1W7$y|Yxg(cP}{Unb??KKBOI(H1W&@>_~nKpPvGN{7-DRSb6SvpnwGo&ClNG>fhkgwXJq46>E^VEZDL+gpa-)ve;tKxj;dVf+_6>$8l=h)p)gqVK*{{?-RQA{bhR50gf0QogZ-l#Nkv3<)q#i<skT+CY-P24bYw#AIo5s}|j;vKgWxNxCQt19L@w=DJL$&D2Xr%g_)GN@Do!Vvs#@n<I({>Q1J%Hf69*BzY<w4E6*@efTHQ^<#)noa>WL=mBO@BwoUDp_n4!@n9&cV^ZwU74o}IW`#p&HSQ%}VT3R4Zs!A6rM}(gJU5;hHdweoF+oEGLq&uZISreMPJ~7$BEo5ht#<e+*Mu=eA_-D1CXq}gA@LAI#6Zl+std+zX^73W?YS}z({kK?+a`)6$uY>Ia>+^Qs9qjb-Dudibyu>owqmh)y<;R2KVYQt>Qf&4f9DBq{4_>N#I)mLa+?*uQB|a(e~VlS<(prQnVY2(F*d(P^q;eYGTN8KarfbZo%E$pBn4y6PNWxfJk+Errt5^<v~0xwjZ7V}MlcwLqpFgQNl7O{jSjc<W+OR_1+E6GJIQi2G9(cw3MycN0|4N};zB_*2oTg|ftYx)@kJsr=4nwHhT$#@OvNsUylRz2ElX4<v~lf3@1KJ&+qH|(-FE!`j?E0E``x&`tL)loWz0{87J87SgIZ8InUchqiOHnMx7%J*Mqv?UYMAU|@9L=M)8SAYPDheD)ew*dWW!otyEVLC#hiLyfB|*msfg$%WRZ=cOc|vUo0wZl;x8IgOy*=G(*b#4co4a&COnudQ-SkKbh+&EMlZYh>+f~eP@_v`XYHzy+vy>N$oAf-(I?YH)8v*NcjjhND7G`i451o@l{cnJ-nO2YAa9SCnkEs2E6TD^80)dj%F=$%)mv*)?#BL2*jn*53W)7xQbM)MUwi8SM2DFfrQc>q#7twMM;r~KGUg0nPgj*{As-nc8t%(dzXGy4s3iF4wGsgU005If02m%76bZ!fXgHcBS)A$z<e^9u3=k#MP$eQy@fZa&&=_S%fdLR02!a3rL_n;80LbLWKD+^;E@rHWTVS7}QW|7@+)37#1~UDsN7oD|$FnyZkL^Ob(2o_p_OQ(ZKGG;Sxk8F8EYM!GgMI8mm67YWzU2B^i1;jn1$6p%(0Q6Ad!wP*wtHT%P~$L$we!zX9g}nXEH<@|zN<oV4T)3)hZ71Op@bNqpml-<gW<__Mk|9ds%tYW8`ZY`pp+6YYX}>^dkdMW;0Zb;gKbw3jw@4?mc&=WLWW%>r@t8B@S98JQW>GXl`5&n2fV6f)F0ZazAY~DHYsVIO+PS=%5g6sx$AfrLn_GAk;NKGgdN+idyi6lYF;h{zynvb)y!L0U8>y^u04F^%FG_jaXVrJaMw^>RwV0hoGW)FX3hylM9~1Z`8p&kxkI^#MXFl!3ZfXslkN-N2Y;^7apM~@L~mo`MqORq&>OeqZ(^JY;f4__4$f1dOnL3ua&|A>epfmttvARtWj|Gv%ceyjeviI}*v&Lw2VH!7Zh4lbAnVCLVDKFSpK6tylE||t4N2FHHQsp(H-sGxyx5S}eiA6G#Tcz(=<re1zl?%y@O|MEP{sX4Y?C;^gP@@I;IZ0j*ZtrNl3;~rk_&HjsBeMT(7DKwaxp#$SBc0ij~h=_RAo>72N!%A-0j@jdLz#kr}h{56+s=0J;&+%$WQsw;`KuVYsfK=OUA`8<d+bNLBLPRP6<<SDIqHAcrA4c>#+Q6&Eo%qe$ev<3o{hO^}sh1vJ!U8l+vkFs<`rq|5`nU4*mBcL1q&I^u*B6L8zkcQv;JSPsVH5GRsVU{Yokb*vTY$QV6m+?y-eYNe$VYmyZ}ETs9?vd5Q3*wpj2b&YVyK8vFE?P1kB4-jDrb4~AV#orrQ!0c}u$)K?iqym)8GiNvE*eH_SjHtl*I{)t8WblB^ci*IE<d01nS!Sz+)ScBgGJO>c*K)IbVwBs%Y^}JnwVF-;-7myR5^oxD27{I9{5}&ARxijEFn2YsBnGr)mI#ara(zr1mnG!loElGdu)c~K(vQ@5q5~zvDv+E&EBu)K`5&Puejd(^WbZa$=><Vx^HHvuN#ijy+C^Q9%&%tN8RLVCglA@a@9&u&e`YCl^RVW91py<B<9l)y9xT>S(H);gYE8JqTd{`_U_)D@mEfyx&$zTy!Ly@n!fTzR2Dda;8f-tR}zt}(f)neNem-IW9=7IrH8o5GVO;U(Dp+^H@NZ1ioSY?6-1FQ>n1e3InuT-IZGgJ2E>)|p^a&k8=xZ&M|;81@XKgSp%icwlqhi-+fmidCQZl<&064{96UWM;RF@twJjTqz$xu=m_g20+be^qpyP9c=iz6P4IK5i@1!Q$U(gM5^rUeO`oC1q&zmZ>bsr|ZV6MUF~mR4){8ovvxMK>mIPPJk%jVarDUkQz4)-W#U%Rw|j*K}6*{gQAK?q35wkDovq_NF?Q@{xPk#OYaFgWI;7b?~Of{lt7aAg{hA*&px@z1Z)Mc*;Q%B{l-8$opOba<Q-rUU~c!aWR69&hImf7$~*We^j_34$ESxtaUy-eApp;jW|bvRKxtYfR1ldW1@CDpo;ui>b`!8f6xW#`OsFd|r|O0+ISdGlcfE-JTtE>MwNeWzV-m9g0tAH)o3@66IuB+Kn^&oI7B)%@^;_-Uxpe}~n~Ytx#y7O9(`^MD_t^zdiz3a<cg=rJWKk!!<~P*9(dt%3QX&W1t<(JLAI^DLXqH(yTE_|@#0v#=bZnRkD57i#5ZL6{5LL3m=;qM_25k%pr2&@yJOAmvIzx~<wvd`GG>YxwmqSk^e2jF{w$Rx0i9(W$N)mw2xFxT4j?V9os8W}Yrow@UJ18Aj#{dPN|HG%lS^bLD-*<u;3j(F`38oDHId)j}2zDs-we{;IAQYcB8^rguqwKy|5xZ&)tP90`-3kvqh~|x9zwxHNC^O+f)W%tt&c7J5<DC}zt#{^~x$>EwIhqM9bf9{p*@0)u305k^LaZ~fr&uSDrN;d$+APrb;^sW@pUHl>FQdw(WNgf}vjf01ri6GR9z0rWlP{N2P9{hg)yqlLAd_UL19M0Ce@Uik{=;W#N<t-lCOH?|Ku#-|d|ug`9L}u3=p||Cq#Y`t{W_?!hwZOecB-Rx;=-BbAIPuKhy7lml)(9C2y15-Z`gds=R0lquDMl&HpN3Ve7@b`wOSfJIZ-}DkW3DUmJ#fCzju>9%_ix7#Mu*#Laqbv2aHhy2s=5Y>#!U168NK{-72DB`haR%Btdr>qHMx)W}v4Dlwx|e!lWV+$Qy6X*F_)hkJ`mVN9d}*e;o{LW_m-yD^J?`cA3oN3;?W%L|LSZO?ug=vJ?f4%7C(E6bu}+xKikm`%*m0@6*n^mML)#$0@9%<!@Qj=H*?_ViQ~6vfP=oPRR@<eqIetwbywXX{Ii=4EOvPrpgUv*k@NbfmE?Il_OgA<>$6ox`x`yB~br2b8vPWItQ+}X}5TZ584&GhuX9FNAkaN7PO|+%vVshS;|O2**KCR`pMR<MMZF5!yn5DwXb<le3UIV;u>jgx6kQ^x$QWt;Twx*537A5n0FY7s}&+tsZIMJ_Ak<qf6%s}s5q~&YI0b)(ft^3_~ZfC#+bf7ab5l6f$hV8V@SyZmkboPnRtq>DwHlAUhWy-WJkQY#ZOEGjhZ|TA`JqoY9zd^z>y$pzP;Y+QXU>5)`2b2D+UE<M))cszAVbv-7fyq`DLs{Bl}5H>P9Ll^)Uw5Ol0?S+V$$X8trd^_R995S$RxZErTE&;QUwzN!WUlqEdcniq4Iof1)CVTtZhp^&xdDpI8vR0<Fbvr*`T}br6(JjY1LM1NQq>-br#7If>sTI_tngvvKRG=OF8c6NF#c+M9(uRG>gmJ0a3Qu_+zm1{&6HNxDDmWGKE9i0%#N^$-ha=y<e@mZyBU7xhNkRpQcBMvS}zTA(-mu&0N_HFOz9Q~9NVNYp1YyE|oPXm->PSSHts{2h2tuYJ;Ow86hi47&se)6udbC}2Vaf5~TS5Kyj<CQYQbppX27n7vT>om57L^sFS5EPRv^F&on$DKQX{<72Tb3B1LgiY2k-q&%bjZnV4V(iGTrxUWCutw;g-=i{<$_GgN1-1oVfRq#Ae3KbDq=7nN<#uGt|1Zopl6k33={);Ptf5AC@=FlaIOBJ=`_cb$Pk}VQIfpZ8PEA->ObQRbT>}evX01Q(4bT2LIR|X@4UyyApmzz}ygusZkVcEI^nWuil6+)Btvf$$rOM+S<HZp7<Ics}CdDjR=nW`K?E|PPw;!nT?^QY%2r4w{fShZUrR|ii^qjnV^Atv0P#My${QoN$W12VBB>UuugRtq%3*Kq<!Op~>^3jF8HVPx17hZeJOgvgZgVv(G3FN2&e>1szqbhD22lgftf<AjhUC5!Mt_eJaD023Y$;&F4;ltCA<0_nylQQf2;=&?M2e?^eA8lNlQ$)k!0<E&v$y*b4dxmZK-&zS@Zh?SJY!6oLRgL7<PeL#M}iB1(4<ZF1F7fQC-x$xM#!5wh^l+R<s2yOOqGf9l=UpF-0i<J)*H*G?rQO2u$c6vZj;RbwtThZDsKhSOH-CTShLzXq`R6dI;_L<dxroiI-1i?VX<^GtJf&TP2Jdql?2cNe*rj~d@BJq6$D0z#TLR?klwJ6O#Zt|I8(~WOyfQujmeRPaJPN*N9;Cgks2^QEtnG3m;O@0y<gl`p0tNMY037xG$h(2aBR9Q-blr{eV6XB&B7^iS`1rxft_LKfpl`EiIb1ebME@=;e*EeA_oWK6~vl`-9$5?ue%M!3mxKgd4uf*MK(~q{4^_7o0JF~RD_thcb;PMgLl=2G;=@rcRvf5_Vb!E7*g-k?jfnDt<E5|}5vl{i}Ad)rF5o3R`raq~B&7_ZyvT%vO>ziV4I=hZ!nIV(P(sXR#%-7PFcRY!7%4N)a5T=5REk1XS@y9d+%$vVs8Z%#_ti6v+58SJzu(W~UbL*$05RR@KDGy+PGh1IrCA^>d*^)X%MnbT{qRL#?dt|eZgK1dQckAljbUXD=?DK<NsVeANLrVo<AzpiyOG(46suI>-Op%iVGlNZ$Jl;%W6lV5u6Vc^;P$gn;oO=*(rm-AkW8|Sk59XlwAOwsE)+W1n;$XdNwpYM|W_^a9%kUHl2?-XgV9Z>^1jo?teJ2X=373Hki(xiM5IO~)Rp*4qBLzk(SZfkXf>ujzaEjEHa5bqos=`32sQMAJ*&k+@tr3laK{MU<Iu3H_O7J@JEmnTRUG3$Yd5*;dS!j{e)!&?WhMS^JEPa(s77)fUtqWnwzN-%DvwI+BorznLV<Hb*557qp#9U}+bh))u)IJ&G_vG)Tj~KRi|KRUin3e;~%<Tk;HX3iBhq)A;Pnd3qB&}tjO%O8|CTV$|GN-pSGd_xTU?rTgTyFXRq=B2&N!N#@9ywTN-^0b<6f{|~3dQAD!BHvR;?NM<ahmU~ew%de<&=gGJi9kv`M;rTs*WVhv+4^licNcDZ!ca2Y(syQv^OnZGmfQkx)bBu>IZ~^oiVZC<x*B)gqJk0llS65SDnZs1g)}q)=!Y+LOT@3NjlV2cU-`W%SPiy6rZwf5Tlsq2x)3|jGTZ;5gU%*2FsDp-gba<YavH19$UM;>bix#g<uq$ls&vzoi*e_b(&2l710<<rOUO%2p-50WtX7SP-eRYQ7Ls7O0Q$>g4E`_Tt`iYqfw$0K7t)?(Dl&B36cyKRvkN!0MvoO(PxU$)$FDL83-(+4`4#nZlUV-=h>9CY#GFl;*?KtyLI$wW<m@SEv^Jz*1_WrRFZ+gutr`PL6|1j7#PI5B6x7c7NqUz^~%8(F?^~+OG*7+TVW3G&M3Fe9JOdY?OcZ^I=Dd~&KyM-UTW>oB&$x0WZ4l5qo{wvnq3U5i9ogpa=|(G7NsVEXGfqnj==)ozNUm&$V)Nnl~5$Byc7$0^S!tqP}r7A*_?hhRCm~GOn_kEHm9%;JF<YjIcE-z`E>!P6Ne_AzY^85W41=n)O!<}_}NKd#3>f@+)c4YOTabm1ocg*&c@*R+nO||4=rco+T(9#dGyhJFw3{76g(pbOT|AsJhWRx7||g%Y2$9Pjc$lqQEA()j#|;{4n)Na0kKV@st^F-=CmToWE~net*8g^7bi(gE5c0xC~ggb%_rG6Fi9yO0K2r-tDYG|ww6^$vUB|&p#O|Y(#eYoW!YmX<%3AMWRGgm+DSz57)1|8BE86tYCn)ZtHI%)ihckq<nP$y&^+r9R7<nsFkms{V$Taoky<6g-D1sVVo2gI#?BFx8sD%-0-TM$XjsQeaAgF7KWO8>Qtc2BZmOUR?l1O$wG9pJzL$U{Z%M&n9iBzTm<@>o!p<3#i~_*u(h#|)h|Q91(iAhzBA`=N3BosF?U+rS(dDY>osdEAJLcR3-<(R5h(wlnMzc(tKb*Rf9IRg#Ti$0Oc8fUrO2}eyZ$Q42J7asi5`a%NwpT)9&mC}XuCz<uY^n1f)qNw<Itfq#05T07nZS#+dsDl<tx}bMe=Z_FZTY!|U@cXu`Gfg{-=oMfG@I?}$F3F>kn~U2`C$v_3}XO%*fACcBaP^(Vh<@`9G#!6yJ(XKAh%vXUzIPfv3yU2L(8v6531}_?u-sL)xji1Zm-Od2Thk$Yw$5=tIBRoeB6!I5Du5hV{=l2!7kwe`*My|E*S}zQ1yf6DON!fUD=g)2RLUEYR05>{j&`9{{Kx_?f4Ao#I}(llhzxThP@fBL_-bXII^we6|y)TzXt<=u-d)vkxaEwNz(Ps&3I$%tsh**x-=}Y6O;G2!?BT9NJcMC(L?;nhJ;H(kd4UJI;6(pP&rs4(A-R#k;A`tK|wxaxGnu|RBOZw>mPN)i6JS1quL>mHrAk+M~=B!+#T^57F|@Nu(NWD60-WNX$9oJSK1|oM#JIbtTt(+IgKO0H~IGI8$S4X8aVl@<v4;%zZ5V&7?3E4u7fqr=0CD*(#{Ph>#7T?G3B!x_R{bQXKKj8=0)hgP@9=lC3#}|M+oW$as+SZE~A3U@YmK==4^o<;eojx6VM;nw30m7i!PP`REnu$DcSg(U)<@3{P0s&QHeiH;aciFcf>ABv^egq`Qb>1)vzhXZ1!2`9%{Rym!d2;2)$VjRCfw~$giVlD!!3`Ju>G=O+!yil6LTq!*zAP8Rw=$r6%eHN)YqM0!0=%5Xd+j&X6%_cd>Aj&Z-1#?fw4!w1k)qh*st$5LcEN16}g5W^7BjL(;6fuO|%=)o%)=<I%Ce+jODH3ol;mA$p)JT7Jhbmq-{+)vw2=qU=)Bg{a0WZt(E^BC}HDV>&+Mhcxmkqhrl0{G|XjD3+_R%BDFB2=l;nk_ojvr<CwAUE^J?ab$w*&GF_MfSFZQ>IHF(ZA^$o;!0Ka#fpQ*v2PEoaUeerco<Ds5(t@6m&NGT9p)e!(_E5R6~h&zdvqQG1-waOks79gYfcV$CvB1fHQs6ho8$=!pu%$2BwNWz3s&J}Us}<!db~V-c8Q@hx=hvNOHZq!06r&Km$UPFM7XO~nyHJ??4q_QhrBX?S`@la70uA|jP7Zt;K{IKt$H$E!MfY6I@E_nXpO~_)I?F#`F@&H<M^_CPzF_{0$E7^(xtS!KT*Ant2z3So9I0ozXQ9sg4_`#^8`gj1JO(>bIA}<10CORQ_47hSp%u_1rf}=DniJlya{8cq+!LVvpY+a?KL22YUf&7XqZXIXIGOKe*rT4!WtV(Xp06^ZGdpZX*vaIQgG*r_}?w5VPv2ck>Mr`eT6U22}9+JNuI5|ffsUVNkV+$zmu*~FRZ2P>$2fm1Fmp6t#H{r0S)}pXF%RZK)qQ@dogeD%xy2YK`hj4x$Mc%nDD;zXb|8D0U6Cu9_=@iL?gBl9%!ZJT}nP1n$W?H{sI8UEj)bi++0aJsDSHNO`KY07OW(C2rKE*-V<qZ`cMEFS~G+PMu@~WA4|!RFRE5zDW;VcBPvj8`faU1=@~)wp_*`ka;AV71`L#Q6RGe`gndBHoIbWF(W>*|x)5}WtD`o#B1w(%`JtMAU)KVKG0k?Dk{>m=$a6X6aFZomM;20WB)mDa1iyiJa*w=M)p^Kax=FKa2E{0f1h^8}e)ZXQ%(!b!p{td|YAWs^-J;>V`0u+dmre*+mw43=QE0jBeEg{W;@zl&XD4=N<tWtmd>p4cS_ny|6ro!SM`cirSEEj8`afsBmQL&llGMdgO2!2E-N&m2I;)k6HIjtze+#sPX>|%-Lc=KO2e|^ja8;{(^luW1Vz6zntEl$fq<_ln+iCO+*+<)^KAa9NhEG%^W)Q2Iwq)eQ)F-wEHHF<oEVkh^5u*mP4#x`w*}VOy`q}B`Tp=Lks@Kf&!XbOVP_e>4Uq%V}Bx=NwhMrLo^@qSfM{o~h2+X7*_9OfbJ)xzgAG^@VJ{$g#TaBCILaj=bC$0|NaG@iAqdJRRHnKj_+u!ReyzGz~N!}6&RIXq|I4#c43=o=-ylUp}%_~DI3)(@5X99x<9TCahgpiJfmS*8A>iR94{$;XgPtVTK-~o@yV@k4KQ|B~MLn?&!;!kGhwm$KmGr$WF))`6#ZpmrF!Nfp=)24(m96bEkl8K&suZQbd=lI!hPYAYK3M&&yw!al^JJ(aQv-Q#b)O{mt7o$H=y-r7CD3}nPQvCS@(fVE&$6Xb`$VGWLx9vNfA_DXn4b?lDV1tFEv&bz79Db(h7g7y#c@eKRl6`+I9+r=j035b;y!6eAxxC^UgP=TZgfBM)ASMA;9NHH+F<f^nY3;YOhKHI&v~}&O>2Eu|Ox|q5GnlmWL)Jg?k+P?B84y(N$aJF%z;HL8hEubI*Tdc2Qkl*mps%q{ebR1im<7O7O=^h8V(c70+k{dmj~X)xiHc$uS^c7HB4^%gm$azJ$?+9{Illq-6!}hr`(`t`8S?7^(X?KpI8lmR9Zi=D4kHR=uVDzM3A>dog1m3+Gx*g_9fj-@ynXS74^raAdA`@3uoPnXxP@N}U7Oyc5~=J{4u}uZ0gGz+0QgIsFzs}Atj?|l-y#@k)_W4qCw{E<Y9k&#m>qVP!Z=ll-4feJj=S_4#XCr1%2<k?w^IlwO7}zi+U`g<d5kiKXEKTLfQ~V#@o(B|elf?h0{@}N#&DO0sSi-7N;=?mC;!i9Uoyj!ye|*-4ug==Ts)<lnl9N3-3h6%>amu@k$ZNGj941<mHKKMJ>UAKT7y+slQLQeCMr7V0fCalEdgFbb~nLOmnZfr|AM8JYE*s_l`MGeiS{t}@8V^KX1=Z9K{1|1goLIOgVI<5b`_#5hlrvjqTn4u+diC%c2CB5aXt8dHGIfCukHF%0f+49#Zg7kg|Ua<UO;w0!-bm>1_-{H5<qU}X@OszBhr<8;V@n6P^hx1jg=T(@1T4DA+?ej5K=dkO|>&Bsu1sE40yMQawtfkSC0s8l!V;Ez<Im=U{D)8SUzlZM%jSLtXDFLF&~g;fz+;E1R_r3ko*%IYuvYx7a;GF!B&zxAd&rALRJ*KhbONAR#>A&4B{$*xI($W$>m=M?=#f$Q)p;l8+0u{ay>`~B5xb-OG6pV+#D@GGA0Eg`IMsqzN@NeAQ*k|ksJ{OFZ1t}h)FY@J5<eoj7g;SwqDd?Vo&lx5CP~yg+r79KpZZ=nI>A1W=n_E%)`zyFBUo7FlHpZwVyVv)l6(@YF6knu_BAKrL245!Un1dq7F9Gu+4e@Qey(qMpAm>PP*AaLfQ%I2Oz0%{q`~#6-f5I<M^yk;Y`n47(h~Qz4AhM2B|fT@QQ5Y=c+?VX`eGM*+}i$)TcMmL3Fe{a0n{&wUl1SOMF3nBDR5c#ygtM11uP}lDNKRsJx?pUOauX6dUg6;Hlu(?HD50+y~a+ckzh43V`I6Q!EE(%9Hr*x6=0ldB~qGj!}<B0VQ3tb6SEG64QW?0qL}?G}Ji%Gf^h@IA&97f<Ncu-b1<vFr}=b6*ky<4N=Z9?((YzX2zs;b#bLrRmg-`21ItNjC8|oi^O@}2n4l%Gjl%ZGJ@^&snw4LmWnBo;Xtxj2^|+>PpnK-sozNmZ~^!_ZkGp04!I!upg3eyO)yU<#Qp#niwvZ^j(NkBxzvDtOCHD=#OJ7Sz|IX4W~f^V-ZZ#LOea;RR)+%8Ie!y2(J;E$!WIf5mNuhQgBGR{Mz*Mhovbx8!s0}-hb<-#2BB%WP7V%!?>hHqwP|?zsh5LV-0m6mE`R2^MXuCbJI+U#i3x-ft{7G`!{vdXAc0b7hJSpj|2frXl*GWDr@ioHD*x3-E&q-nEr;1Ya*!aAK8fW57+FSM2MP@fi|+n@&eQP4<A9xhwbuC)Ax#ReU_150D3lB1c0xjmG02jgE8xG8>C(hQ%V!$x&4LQ#4rS7;SMA3gOz569!UrIz2SdwR7ku&(hlKkHO%PCK!&-m`#z2DMgAU52U{d`oESJgSuj3FT_*K9ww9lPOpIJro;IND!YZMM^82XrR_mb>OC5=J9fbW6XMj**B<mn6Jg!8#pQm&b0BIt3#?=z(f9-z-ZCAA#Nl@THXWHzj?I{~o9p<2Wuq|zn<HYOnKupbr6u<~D@7NLx`1mbUWpqegn3-1}Bh|Ccw#Tn;3e2(lWn)_*KB1gY@YeG7MN27bF^==`ae><c!iF6HJ`~tx(>A5Q>RY1_f*5d@=mZsHD3ZZ+5KVXUd9C6RTPjpA)WTNxQ)ddOLe?;{RBoAfp4doTz95FJ07?u#F|NQTup=u`R4Ioq87tP~W@0js!p|YCgx=CGQ3-hxWArrUiirHEV$h+IW0g%IL5UEacl)`S7&KASDqS2?k0dAks4>7^lMT6GoJ}dLN(+Xmgcagu}VYvDH=#ScpDXL7+wSt=3Va-im;o2+GPR+DcP%%*GSAHaAc?M5$q{DE99~oH52}32AYv<V)S<?Ol56r{|)JEH;XH%@wbs$?546LI8P~^B~MtaH}_*$@Skk73aj_p@I6?bInf{~WB!}!1jD=d^;7{b3BM+jN+w*ww9T8$wVV4iInh6oc4F!&bCECGrdc@;KGhP2#n*s~<k%Ptp;i3DE(rJ+%Id!#a^`mXTiM0*4z_x1GSutXcAcDid!sp5Xt3JIfMT;Ex@Pk(-cSf~}Z+b2k1rCXMmax~__4kf0|nobbi5=XUHZrG={Cjw3o2b4x`IEgZxPHb|=-UokDU+xOPl4@KHv%76`I6_*7a2J_9$fp6bo6Pkj>tZsr##hW}kzbOlTYF@)rH13^@vhcnet*dl_NcKlSraQ&0w*Mm!VaZhW+U{$a)f^Wf<?YWNQ=m-%}BjCky<V<Mloa1lgD&ZJm22Q!sGFMc|8J?RV;l#j30Ah=wQS`s`zKfopb&8MqzRNNsMRo|EW+w$N&}>O`jvf@$sq1!J27pZ~XVZ5JK?3BVT1CX*TDDYvl={Pp#;yrB3(>JgXdqmHslsRe8R(tExJnN!S=)0I@(;LM`7CbmkRIo+WUMp2<W2ev!CSo{KtUvk^t)Re>rjdd*c{(H)V?0Okyb1-kREkl+KBLQxEMtc3l8xw9*1_9>V>p^bGIxyNRgGW}f?+oC*(7IT%U4R5DWYw|*4CAHggpdA1J+6TpN57`?m;crNyH9;B+e2u$UaUZSx9h~ONICIq9t_=%u2O}?8=X0#|fMfCdUSEdiTZchch`H?hLo1JceBZ;qarW7W<6;XMaTEdpEEd_xLZB|A{Tp-5Q!!Q%R_*gfapbKO$El|=YC;GT2;@k%Lq$ngSdkl+s!h~+Qr6*6Hhn)O$4fUK@~wVjkQalzjm_OQA|U-<4#ID5MZ~G^)Owu-5Ta{#wUI%biNnM(Zi}Bj)(S;a2d-0L(<P4cUqxyK5H}AK^_W3ej|tdL;`hKao0))DNK7dKM;;W-beil~68(~fF@_Frw3cVoU#i7{zc7d&aWg!5mn?ZCoYjkrs*#MtY#c#w&Dh=9TUV-KsG|mG(C&$PJxjjZxxPa+bFPO=(7Fa&VJ@XpSkQSiPj#is<}OeZP95joynX}h4@n532vuY}a)2Na2W9ALwJEpdEKvm5`Gv71G;97m>@~Cr3@N6WNH@nA8zA8ef;p5BNQjYA0(QpT9CGK+&R@AhW)?II^}Ol~80UCsm$#d9@i7Sk^Ua11Wds2v<AX{d-2k~e$;K*I>zQvzR}rTgp;G8XHAF^?(U`(Th-x_D)36h|G5bhP|12Vkb3YWo`$N2g<ri#9>mWJv&v9!0)8|0hsRPE_;=12Es0ST;G9TGpvyRzA7w3C>1UWgn6y!8+kY$Yxe}rz$X&j0E3;`2Y@ly$W*@I8TG*ndzi(QJfwdqpxp#J|oC)pF<_KnqPj2b*ZJMpI3r&ydjrJ5%iQwALC7h9UOi97V)=`uvSCme0fSGM!?P4>hV7=F#{!k(%FjEF>mV;`vi-XW}DEhP1LLDY+@o*1;5Usrz+_v=UpHO}L%wTFpK1rgb#JZz$=e82R7i^X)c(GlrqW_7T+I;dt#tW)N*sobCrsO}rfQnspN6)!z8E;Kg+-R5$WSQ^tAuAGvSpf~6#uewVu_>~j1-Jx@d2A`&Z3c0a&h@juq^D$}=i*1bXfQelpkx;@_w=Co_iSdxfB6U=BFk4bKIh%gGEHUk4xWvkhn;LRt&EXo^rx%i*A#NdvOsQ3Q5W`|abgXHRxXpj72lSZEW>gkj)eU~4gQ7l=TH?!CIJwZY>HJvJ&U0-V_QSDe(xK#QC1FFwg!kN09<2e`E-q_4r?s%=ifc6zm%&AAx)=}lTlbwwZr)gnplB#UzSc{|OiieXplT8j&UC)Hg*X$mixS(;OhwWG3OSPszNa9{;!`x4*_<h!m6z(J9nKg*h0$*^fxpDOnZ~sa6>SSp-saBKckfKU*fcQGH3nE$?By-TAhU~t_UJtV|Hm96ROQ8v*eKbjrbDg(u^Bg_B7A-5S{zrQ1?0qt^G1DzB=&uG${;{n9Jgvux;MN-J9F0+gqu~WpTj0H!iKl50I|cFr3vUmLxV<l0w3Mlc3U-iAFmNpY~Kc?(pj81>$zj2)qcv1ph;snMX-hU&McMBc8?BzVLXRs;r~eMDtLvGk@897z-BJt32H2ZroieoA4O;=A>g5B8=zlQq5C$YJRSx}kLj!HvmUb+1AG=sJa%p=1R?_lm*o<4CTO6h99)cgBRf7At0mEOiL*&QUX**sF$+Se7GD!ZFDXyG5h|S-L-r`vn3!xx7>C|iGK1=|<hoYCvgW&lpgpF^xmFLIZTpbw2$}KKw)Omwa0^!(e}Q@5X5_3a80E3(MD8tuK${>7{qU%nog|)^g?K9dnLt|pRQdqs^ADIv!Vhy}3FCQGEj8RV(`;<G42Phu0qYJALG)@w{arX206HkkRQFrubu=*rQdu<UhmKr13x|Sc1C~|3LzI0Kb0)dYEyf%n^w_w=wpouR!UZ~0gP{>Q$<iVHE{To5h%$9WO;(aQ1g5vwchVLPV?)w^08rEi_Bgny&-tZ+^MtD?63JjIvlQ?ElH{x3eDP+v<FLcllC^+fgzlzDEJ_aZ-_7NHJRw(~wn}gliiuUSU%PdnMVoaDAIa$mtmQT;@KhjtldF=5fpOh)wIYj_0?vf!gb7ANihNmQ_5n=Qa90SxFToJxXRNx1*j90S^OoJiZNVeGg4vP1V%V}~1@IZ+sUjiWhB%h-<SWbuw+TFKZi>9AF{l<q5&f{JCwN(##SH`^<B;L=G#LKjw(OtZe(~vPYQs(m4-r!2NtLm<ROazvVD1k-*FP1oWbk)s9&X#}@3cwCsQJxFUpo(X+0rbfoiCw~?W0R}Nqf}M*5zpm$|6-=WRGe-+G>1}dN)@JJ=q_w?#;ls9a_jMWONske(9_n@XvpeRwfbs0TN;Vj0Tf+i-8P+#Nd4Nb8cIgZJ<OojtpK0-B>4J2dU+|j-68wW_EI->mngvP&CMWwJeTN6dwOCt`x<Jy(dY>)O@%yDu>P<(i#g1#NSKF7E269aIhuA<|Xn0oXDGX+(opp3UL=${w6>?xQhh(oyf)$)<-3@Bw0khPltsMU{{|A=(aQl<m9rCw0OSF(+C(TC=;<5^0#W;&#>q;X#C*y`sxBD@~O*QpjvP$wJBijGY|ws;o8M{U@CAg1i2*QW8O#c{62`MY=8~$wCocZACr^ulh$nHWoi}CjiqGG#BOG3*7Hr@f`F!d2hlG8uni5}!&Z!~O~tqu^O;{Jl7N12;e(gOITmyV;4r9K04SC2k_<{Aggf<$r)RL+s6<X=@Q#nll35(J*cT4KU7q724{Bw5XNr0tJaTx76kpd!HlBm`?0UXJ{AxhO*DeA2aGB*`x0ItlTqYqeV$wa^#N@XyJ=dG@L8~YVwcji`$s~z_Tpwxk7`eg;J*dUVZ@gf`DeRg_c)t;Y_+Vj#>aRpsYXNTG`Rp$UQ$i$|9gg==HC_S4mZ|&eF#Q3|J%76=x_gJrejx-knpNDdT>kn=cm}}H8J*%L=}*uU)R8}z0|6*}oLLg~dfE>lwk^MqCN6F7r(9CCQ?5(5SuxDX9V0a6>ooRYLZh4!P+c1rN_LL9fv}zB(W2Njspz+p$6x4Z{+{?xb#y3~0fy2>@I9O&N-`1=UiL`O&gaDD85sisLff{RW7jOwSCFh|cbWpJ=0Zf>b<`Z?k(?%md`VRDY{sz7A(g<X-b)V3ppsk2;|=7@1+p-cMd4UFLvzLH0;)lFKyan+M`RA&Pd4rieG<9VOcXuHW^a8>vqhE&dlhrf_+n&8d2@ho9y)0QM3}3?NF=l9^x&_CLca6~2%c0m1Hu;5aQooGAXPNFaa=N6Q%unR`Ugf<r8pL@hGk)$Sg?i^%ak$FFqXBj<e2l-epOuA9RB=Xr=moE+O1L-?yY3;o~v(!P?pu{AsE4~@Le+yBV`}g6T`5qJNsO;(@d3=x6BBDWlvhSWO65%V{IjVYubOMUl2ZrvlMfrU`p|4V`&SPzU5nX5dMi$PyGSW^N<u%>&lFjIwNY@(CZ6bI9Bk|WW{e%GsAK)9-9}`W5Mn!;@4kZjr##M8uM)TS?2-JB~_xSn{#SW-Vr*UbiTIW0k}yiEDV&VUVXUHJ7h&OX_Ux@xI^6a-1(tJ#h=95BO&h?JnQ0JJ^1g=yOe(6@+LNZWpbncj=oQOGoWn7nr})~bY*_wmPYe7)w~#?OUK`iD-k8S<P4pGkI+Md?c}-bI(rv)rC~^&+qQZsg|nD$)K*O(`^Hr{i@42}OTo6$ch)#w(LMoF0_KhJo;j5?s=I$V?EQ<_q|py}sGrzR(F9qg-D&)PDxRUl!c6-1#|p^(rP_i97+@14GU!|YVHXmP7SS}%A02;78Ghnlej5?C;iYk3<}BcM<jM1?6<&R6_($2HdyNGohIQIEnzZ$iuwy?ggcLRsN`0Ef0$KG2p2#j@9M!YL42Rm!SHOrF1D>ip_)!x-B3oi2LMbK8T_oNa5ZT0|_gB#L#aeVXga&hEvDT!eLKRdqBj!?3V==U9m!>AijGhiMOJ0uXk>1wdX}dxhSr!6w?y3=^%tL~4r5wmfnF^2tHpBL?zt1UqeJkU4MU+>m6z5>YO1%>ux<FVGXVCt>;!b@#eIkmUNjwn$d6Eu|u7W-19mtLZ`yh?7fvTgFms83GvCka*I28dJwK8s)xfoV<QC7U=|Hwd{11n3un2W*tcs1Bz`L~x(qxeF<woY6bFA#KVG+abbbDd6A*4!cc^;PJlW;G%K;mbn!(9|*+5Z@&>v<UG6MZq*>$W9~R1UebnU!^-#YzDyjsZOe3vn^XtznR96MrtJyJ7dc1Nxq&e5hv0@+f?h3^&J2^qb*Wp?8RFuPmBRAl;UzfOVhnKjxa@JWpdU*h23Fyu9(J2Rk`(*2BZEV$8<e)9qv>{f6%W~+X|7Y#QZu_JisT@kWrtgasPfyY+!=Co~>V(aIhwiew`&Gq$-Sul;x3ORW#c{K}2Bz5k%s|OaUu%{coy0;G+dx0`y5$5<`Xg^~B1~<nv<N9+;cmc+R44#jXry&7Paz0rdN2xr2+VLcR2=OHq4DP;h3R(!}R_M_j_APt#-0y9pgs8>!*mdRy8vW9sCMy!n0m0^ouaArMMVq921Z2ic~_QW=Rde2GjI7QR5ux5z&QCvm>!>;1#tZL$4Pc%^9>H2n$H5O^hoSDL8TGq~TjoDJG;4!qLO6ka)0aN#-J`l)IU1`%}E`uXmIR#iC(*+5rbBWh2QI9JM=vq<%AM3G}!?BOdGq~9ks1^r^G`&l!nYS>SV(Sr?bk<zBB(uC(M_)NpDjL?3L{V445irsZ(_)~u1r`c44x)#J2X6f+S4BA-W17$+_)c1T)^yBmdcJ6zo62B)zswhR`>Pj>keu%?RGmbr`^lN{!S?QT%a1`|WNR<fRmLIcf5=ZUtprQ}1Mz`Ozh^`D@94U+c@X|TFsf*LX6V`a)thm(OoZG>OAe;Wo5UtR3o+Xf-(|{SoJY1gbDweC4gd{bdlKozZaTV-K&Jgf}Z<H;j-W@Y+rDfYXlBART;IDE_XcFm8zPd%Rnwf<UN_3bl6w!#djn>R5S-S-G3&HX0toVa8M6}4ezcInmJ|6(o+f?R>xHaB<>~@2|lZ@cRl_07}hk+hae|D_9p<@rsl7<SGFmwWLwAzP~l3=Bp<hlCj+-Fz-zd!^eCG=`IpygEJI<#ZC`nR4gz4%$~1;FnXG^GM<UE3b~QD|DMoC7!dgM-o9VQO0$sXB->6yayZSR;6_$|3mK#Yc3OO>Ws%W)hp1lNF`9Pb@It#v#8`EG5s=*m~I#l1t$OR>=1PMLgg&NN`gh{>nbO(#qwS@uPs{*@U{+ztR|k4I&}$fkNfiemJ@u4Oa&=LE~T{JsU)vr^2!ji<sAO6ekF^DFUdfkb;c`Q>!RiHmSdq;?#CUP3{Uae+F~8Va`Z}Ct5$z^s!A3TjrolOGp^{_JYhN4F4p%#&E_7A{O{VC7#r`>5hQ`bzIEx(^Mmkuq^xNEm}vMsT}cgimUfm#Z%QM$y^C)G)P|2Q<~4Z)lVWl6p*WT-nx=V5F+@GRkXP~YMp#>2IO+U%Qf-3fmO?mhCVSTGS+}#L#|7DqneV&dk$jPJ1T5|nyGCkv$rIY1anQa&1XVGpwW>51q9~M!cEozPM6XRs1PW+MqFxOcP3t|s!bl9KL=_suouUd;AHTfrs)$h>J}om>A^m%$nn#PUQPpifJ+d{I1Wu!{nHGdjf|-fZ+3$vmqDI&6UBK3M#Wg&e17^7os|dH^m}}|guMe7Tp><Ew&LU~+I1>PQ1JCsSYVa?NS3GG<_}!+bDrN;_tEujDMRqau}%_EPcpbw+nEq>PEH2ccw)Up;N=<dZ!t-$oLptDZU56X(kzH$U}U4olah<ei22OFiD^V=%`hZ<Le(n7@h6<BgW5v6uGP^W57#1qzQ55tU~Z*%1W|L9K|Veg-Vv;FfLzkcCJn|XC<Ba|gbwRoe6MH7@Cjb@vq5{}a2S>ae{8Y2QY0q%L_;{cq5eZ1{WTRD_j@BzMizR#Vqs~S>BlUCC9QxXE>VuMqz8U^$p(m<<#Fz#qZ5<9f^RoHj>;Kvg1Eo;4!G?27*EfNb~yjEk4GTFf{r8BEgqcl879V)<}k}x|EoVCkvC87+>4tK#p%6)lK=9)2Vz?yK|U%TA!3Xo4id#W086qS7@dFW@A1}B-OSJ;wL4MBvX;O2z?jYih^)GL5B>yS>;n11P)@^jRg-V|4(Gb*7*HR%=b=V`?afqytJdZRdJ{HUsX%Gsw@qM@5Ckz#RD%XsoY^EM|2^$HE%~ZRahZ-5%30E&SXp#|0Jn;>ec2FiFewt{)GZs8Dqq`<J3+&rcn3m+L<CEZ^by=T>KWY}&)S5DzuPD@H-j2-`nWTKtM9>xS;}sD2NfundVpNH8hJ4!O3{?rML6vCl5d+lQ{G7c463IUmVOA}rqB)@q<KTHq^Lc>DDCUSH~7XT&>*axwt4^!>`0&AaH?fxte2B`yW3c+0B&6&t?~fPhPy&hXbT4k0w*YTcK}(*G#cKUS+;6xfZ1T1kI9u0$VQa1ao*Ep_B=Fs0Oo8=?|fFuZp9YU45ea~sIC5wALw8gheAW+1s5rwikLDVQEf-?b)bVB%t{Y}D-~91e?Glq6wrPWOqvl=0<K~uCE5DgG#*Dna=y=iXo<J`KDW_h7g7@01L+ZNit^Pmp%krZOA;RNZjbWPZePp7zp0ZaD--Y$KQ2t{Y8VQ*ADATu{IOJkq*J<6e>B{&Z~Ns1OfEu=4}HV9uBT4wc;}+Lp3NBWb4a(*{U<GYGfmf|^rOh&GU$!-7U+;^%BHSayHa@XB)h!e69Daap0svWW>3M|s31wX5T7J%oZCxLXZ7sR%T(JEsKik|YoI`QUN~1sMY=`0>yqgSc(#g@f~0#}LB}j8KGrX%^y_|X!I-RnD8U0QvQs))-xp<zd8ok;o9h$TPs?I^K(by(vL8S2Oua8}a^sZ2!YKnZObEXD5zS^j;U;s&ZSYZl^$M<M4Nv<=(xq8uu0px_(KYm_pm<lw=@Rih9=Szw2lT-c1+(9yqdb8d>24=YX)ZRn_TUv)93m?<5kZ2K1vHF#vVflazp=&5;6H5Z=f8kM=p4FxzQ}mD-h}I>0ae(i9P~yIn934kVc~7;p}z2r$FvFPX=Ria_EAH?-ova|3`|vmw-kUMlK7Yj?)!`Y$;Ba_q67(yKz259P&v*$q1cjntTDlm6HuDGd{1m^^A4AQoo3YEcj&O#mSN-<g_z5hEuIv13%=@G2j8@n00U@#Ig-XI-r=i&KW^mKYNy#>z-vwX>ud-Q@p^Izt;%I9wc=sS#>h~Gs=QTGg-x_lLx6|>iI3m@V*;VrEV>138h!niu$DWKi$_z^V>+~glPHEPN~1*8iiUyKE40IvSWk0CTIdqKH$6bIH_7}&ku$9{``RTa)qnz5=0h~{X%J0}vZQZ?c}?dk#*}8Fc0Q2iY1tuge5a*00+bH4FdkhsiI??t3~7b}i~if~UzEa!n6j=U=wZ;K_g>0qHA_eVN-tSBP6G`Z?buSuDk?d8i<yveTW7gGb|IU@0elKG6tjY>&@(3M@=+pz(cx@_Q&Qd42p2w@gJSfabGf4tqPmKi@(9m_fNup(Yky64PZCVl43w+rEc*G9<YFj@wY6Ee6x}VqWVh8*F(65+s~W40st-;m9zbIQn<-_Xrgs3pBubH=aK39UXSeGQkByE;@(_&jF)g?1M^UVkW_^CF3@IoDO7izi)nYTb+)+sx@wFn#eFeDNNG@(ILZQ=x6g)M|xEo2TI-bGa7$jkXT@wI+oLY5KGeWJ>nxnwhYssf#rXu7O;k7*snMTKR1V-Udu*JQb#XI9({te=~bs&RcX15sVqJsuV3XKT@B3<Gl;){an$XAr@A;%{jM;SJvI0@T)Q43fyPa<8WX`*ICDw#-AnCXh28=D9a22?Fm5c>MS4R>rPm}Ib0P>pOZhX}H$q{{NyL`*Oj9Zppl_$8sgyJ1l>lRUyMi8v*}3F`7?Lui#{cI0xrW=NCtrAhZm*$mFS0*^#S2j4gChaYwm=Rp8ZWf1r&DuU>@bspT^@$~;ZA?XqSJ-y)>zaAXvgxf38hP4TOWtbiV5p%?+2huwZW8b-WJb-#H>Xtl6VRTU-VZh%8f-9{CRj>2$h;c<v$dwYUsi(y;)P}>Zc6}$uZH4s@IX^IYXE80Y>>r1jW!se)mKyxvocO|5^|^ww`xp4ayk!>eWpDf`lnbX_-$e#xSjbk8j{wP4P{S8@6~I4G4eT@5@cw|U?<|M?aJpQ0tdS7=;7lzr8)#(~k5j*kImb_0?Q{d=c2bEux0RUul--qW2L4p*LTBvU`NT)H$|a*CsmLVEO?{w6j)}&`pvOt_bK4h(7k&_D=Y%cCMnQiDR`7c)xK^lbXHQ!XMC9a=AAN$r5F!3VP{9jFInZcc$c+iQ-n5Tqu7t;gEf6oZUIG{E_T^ThBFX<RM;Z{R0q!nkr-^C@ei3pr%Y)*hJYwA^Yjy)8Na1I7+_!UAmwvLg8OG=+)tfq0N@S$wjE7%h>?^VGh@$)mUtsTf8(D)ywzxFfwJUeRuAF73X~Amq7H2giR}vo6mXbp(M9l3HIzdXsjN1cLy|0@HK^v!FaVwk}vyVDo9CRhB%5;vM35clyaR_7-H*dk&?KfB*)2r?F=gP`RQUs7iY}^wH5Hh}XfsgvCYxrI1@iFATS%c{WG-8ph<xZ~2Ihn)O2iCP+`9LwF&v)(=d?W{=qHBU<hVaTc#Gc69^w-X%Rn7}gQ}bfe#YEJlh_dbzPf7WVR2I!DoHNP7dDly2AyP$m6M$6$j%7DRng<i<z4IKF$}xg_8q&fI(0|yq0ib#fvdgNs!UH(e`X?U%)#baV#lt6j+hx-pp~hi*;$ofc%WhLy<T`R+RxKO;rwuecq^4H*owuU9IL+-lvg(fWM<|IcEJ9qCQD+p0uV$PX`)OyZs4S;_wTAz-CWoRqg4iWTW&mVlJ$+=WX~&ctjc*B@#l~lF#`Ev-&&s3KV#foChdvpOg)m98G24LQ-5&pHP9=SRkUCg#IY2?KSJkMFg#u8owi)4}@h8Yo*BC%6d@&S|twUUYyy;WzS4;-jz`K1<M&23B3eIqOHklXw*>+}JL4Ff5tjRBB^Kb=*Ee%{t2)XxS5;T4coGuDogNN{#KU>{^NaT+5P46MKCj9H|d>lUP>#<up_GW}cJH1&yLRMv>B<S}9_<hCCVBS!;)Jy=S?SpZpW1MN8lqqEiG>VAU7C{25B{Stpag3KlY*~}O%&9tr5Oyj6^G@<t((Y~jI`Vxi&uo^hxrc%sK_!s4zIbeDybvN9cL20(tCCL{TYt5(-YGNTcS9KH@6&|M(}50Ca>%6^GHUAxr4T|K5syVOL13}KrNMu7CY=EYy+@ZS29=1>l6d-~)jIyuXM)LABQqhVo{tv9LA;u6j$zEzdDL<br%5MKB???AFm?>GB3`h=%!)pp2JB2~<&NlWuxO(mgz2Jmo#vBsM>`uH87??fQM;vF&|K-aE`yLnwU@Hx9ZLG|x!Hdt*nz`pggfauBr{CJ;s0^Sz(-*+^TFAQa;aT4<c<08olgk_7ge?bA`y6h9zvYtXe;b0Y}n$v?<;w<ha)3<FFYNQ5aE4%;bxk&7A;J#!?K1FSRDuZ`VV14^4!WZcUi>h`rA%fpUw#r0OTJsow+Z0`;n%Y-KNcK2Ddzf>7`)(`R_%_j%3!~dac9Lm?=IC@DFG`J_zE1?JCUp%*;Ij(6EuoibFqFsT?R^!-2rr<ry9na4Ar;D_?BIX%L76V{t^TDZry?BZ7u8AidECbL|!@$383?4Z%``PR(h?5S3jhoh1wr2+3C5<}7?xqVMr9$?-O9tHRgPv1G$k7JCOGyFU~WQ{`jw>A1b{0n|tOtRMCBGS0Y@@gLc$X`NR1G_|@1dgM{~^h3^O#xwpiz7NiGq3w9}`Djqlpgv!#zH}L<>tAx?d=Y%S`4y##aE<<}HxI!D=Ba>YE$^Gh2VPhQk0f_&-U0p%BTg@U%wDEAWa**j(b-K%61Q<gu{loW)lV`=2T3LJ8~6kVN>q@$bxfi~v%c8RSHF@9bEflfFeyz0`(Y)~Wk9&kyx!Ve7JFt><|53(t3gip4oEes_*He8P|lWO1dVJO`h7ylNGer)?#w6&%zLdV2Px;|4XKYZBCv=RGT8@Y*_HbM#;#K!S=1Ym{tlg;WTX!@%gVURj%c@lpC5f9mdenLEEDKS)A=7jJZK{f#Po04#=T=t%_Yg_UBcYUA_<P>XSc(QeRuw6NT_#(906c!BXUT%aZnJO%-~wTW!Bg_YV9Z=);e>Puw0kmLKDal6Q>7j|Ce{Ek+oYDG<D4^nLUNZ-rpxTR}%CiPb;?A8)S^0l4<vr87Y?9ITcJt-h88m7mb@?<C}gwDDD>{!}zt|MZ;$3C)mdBB-R~^kyldEJ7c%ah;=N5#T5&7P1M_1Sf}_e=$2Caec%RC278#2aRQJfqd^W>nG>cVk%bHMq$U0J%CPet!WZIjxrc0311w4apBb)b>`1%^k3V0ANY4O7YipSr<b_jZ@MF>(e@{~+F1Q}b<6rus$P9tQJwyaZ^9Nv)5zQ;{f_{|DjWt1bM)2KIHIH#RXs|h3COnKc<g%-1CWggDQ~?Ie@{bfsGUXJw{0iDa7EXoEL&;sMBKV_LrY|FIFsK(*rKnP=ffOrK+vfT`;?3*MyQw9CQaA9046meiRdhKng3QjlB#-oc1|S>jLyboy_XU`f{{Bpl^oqrVLj{JKD`=o)LJUaU7eZ>bTbh40o07yk_$E$k53januJe{;lhK=kUg>(J@0FmLM}><a)Q*i`QCtU1LBQ>id0EM7$n32bs^B6}9C-W2SF>aqhy!{4n29$jdQ^H3ClRGHeOw(P@mE!+{s*L*k|$x{N$he`kZiibQ)Nk#e5X<9)J1+}EHH7YSvR3R2ac_RP`B+Z2%*U2le9a%;BA$g_LgdCad}|++Dw6&?Ut>uL*^QE6$Rw7rAmVi?yl9nDnN6HX+mtbc9J*E!Q~9Q-VWJ}M`J}zDYbl%feT7OTdvSB9LeTR`mUiiTj(Q7c4^}PRw+8D&LqoR*89K^fu-s%``lfjly}ar(H#vkLskE<x#K&4u$a=*XGAUa<VU}Z03f;7e7ut#7LV2V{y(tXZy&Nt(+Z8TbOAUFU*C{*W&xT|_gT&XB|zbin>nJ(W36n+d}qg5ZqUaHE}!%e6wlXmV{gi_jw!6IYzZ*@D3+XcQ3JX!SEqH4ryj973O#3@1H!-fP8ad<`bS9ZQAE(1d+=(l<w#>ejv{T%lY-djcSMA`u{$S*C9n_^`NXaS)FprzhoW2M^@unqNpN;yK?9=L|ME$+ysC8;RX(D^Fn~9f<1Duct3YULaW<jJRFN*~T)kyoNFYz>az=p^#>U9id}Uri2Z=S~6vto_!@`I(4P#);b{-5_Y1Qi$TMHGbWwmNiOSVj}gxK}?ucxW%1}v~NwMY_)SYbhhY2F>ybvjY&juMe?kDft{B=lw|Zv@dN{0OA06`D@4tn3q_EPafWiuWjLFJO%pd2GUGS$c33juZi>U<sl4z?|4j+IbLF{L)|7Zy`BYTs)G0kl=4(b{~26K-xph0byB6)=Jfd>Kur71*Q#WCGc|<>$Vd*uTBq*zX$jf$2v);LH`eDA~1*}QwMTIA*B}w#L^psnP$k&_=v#AN|kZFTgODFhz`qsZ=S=4uaD3}u&4C-6ac0>hN209EJ^v*o`~WBI&p!m-W7_N015Ie6vyha8Mx?cgsq3Mu!<A}Z^XYwuRb1ozE7m2kS0puMg;pwfZS8pwf<B~kK)LKL8GOrgK{-VS4G~i489qxXz&DUlE_;JEZUF0OfCk1UuPvLh&1F&1w8pwr$b(ZwMAvt57`tZI<NoC6(hntHrhhrlnRcelFgAXFD*f|Ph-H{ns6u*WOLE{$aZ=-8qwJF*%g!Y{3o7Ac02aWS#et=@Sv`;!~@RSK?!<(IQqTO>Ln*afVRZu2!obdStv+rEWE*?qQjOytQD_F_^7aVPvGfhg{c5YZgWW0Yg|3AC^sP$XpXBOq*_ueI2ei<`E3(A3vNH&(o>0=H0D79Q9xxzckgL2531OUT+>>|7Yy{i^B#|YU^*(oS3Xe|>|K&ePb~~}YT;Ly<T`ajMnjC`ds+gJipt<*kBU7|-)^wrYLbZ<z^II;dP(fQ)2Zd&Her0VNkyLDz?kru-*3udR^7l?WNM14U=-A_<}sw=&2YiMQb8X{R`5d3ldOaYl1n~Q$ns0lwpnPW<bj&*Ca>F~-aI2s?}CEnVv{43!&b-)K~0|#di|1YMAkewmos-SE0U5yYKEhQ8amMCxEmdgKd13mNZGcOPFV>52t|qa9H`q#_r0kbO10P<k!HaU>d~YD0Oxn>2BKVPB%v-|?!u?5fCA)`Vsf2xJ4gM+jSigh(5*qFg<oSQz~($$fCB>PEiX7NQ(qWr4`^^xKghrJpRUC2&UuQF3#w|Xk&AVe_KRVI*KCy5-mP%&2ZA;_5F>NnV#Fs~yAjPo{{>u9`BnUl3jXVD6S_W;|AVBj5Gjv$bs{H>(sSg2Lrww}SlRez#=@W%Mk<WC-)tw*2h5!ZZdCSr;LMU;BrhKJEpe6Q$=%$9y;gl1rS~V>#ImHthx8tP5Iyt2jN1lI8qh{|2qDzYJZdeFL-}>f`6+yoC>x}@1Z79SQWE#^ipt}RZgJ20-W7WCV3$M$7&1tg8Y`_g-H3(MM=7H=+&_D{yWt}D&G-}Q3-3Ey)%2+ULR2^&092lsrRnKLd45PX<8U<PYnKc^$0$It^3!xTwR!u#qt{G7;QPui1J_of{#5tZaUt!~i=9t5IOr(G8~47cu2uI<J6$VeIcPX<-YsT%Sxp;H5=RIVT?XVm^jXBax@NKfI!wYD-imP~0h3k9ZpZ{GzUdQqqy2|h7zS(*=g)vbl)<GO=jbqK8{WVF-NgqluQ^CaK|`CHj{xy+lGLi$Tk1Jc_jzJ?qV>9{fl@<T%7S1@-YaJIR`8!<XGznd^!bc5u{m(bSGG7A<WhY5qahSm+50khfa{tUtT?m_U5nTDmcV946V=E#l6s3?Z@eBGJGVwFB(JoLUkte-AAoN7LE{Cae3lTltPAL@Tnp{xSAb^^W_$9IUJ);YPOSD_Sfm|FV#GJXxrd4mNN3Eh$hL4D1hB6!(Z?`xlNA_pX}-o2Sy<%H<i|BPsSqFO{hDS>dbgAm_kR-tGWc1Z*jY(g472-<rDAca3Rxn4$K)G+oz}UQ1Pvbv!qat|OVIzE=hDHNt~6nIDnf7wv`7Un!^*rA9KX3Kh%06#VY&kqU?vOG&cMC3G}Z5=DQ1Ps20ab{{~dp6%}T9og|j)Ob>x7WJ}7F~kimBFHc$NF;Pfys4%@c9xTc-$JgPWE{aP5>8KH($q-k4Qine6Lr3Yk-<5W{%GDcQXbq^+NC|M}}>LMaXWupZvazl}+qKzT{fDy6DAm%bC@jn=Y^dOoj3`_^fqIZ!^NaZkP^Yz6N&yQph9=EJNfBMdZ!~rBmkRt<$1QEB507D}GE|4U42iQRQ1DftS4_H_g6UCV;M78h3p88XE9I;Hqaci-NB^)$pMkwe)Z^>O*`0)@(2rE@Z*u#u1%M5mc`80MYO5Uyl1#U_ek`I+}tig{)TztR)73_-&>ahgl(l2Ltcee7F=q|R|MT>wOUi~LhrNqEi&9~`Vd924e7H6FVES{1}_V12~lP1VISj%l0roTTYMIdk;flC$}%8-2AM3KX@)^RMBq!;*81a{+2hgXj4cL87`Ti0o60yTX)tc3AfH(Rdk!kP7S1oM5Yt{ZEhihIgF`OiI}D}*$maynmtRi`_EP(6r$b5YI4d?nJt9!fA314qQb9vS_?be~06E^<}k7VyfeQnPU{FiYeHIPTD`DV+4^hcoQgJ?0o8fpfD2ok{$J<F(4u04>x!@G0Q(@Dmiv%PdylPAvC<iee_oP7~1Cx*fKUmHKRM^)UjLaR84(&%l9`MBec#5bm0ClY{{0a$ahq)?xxWPQmy%$oL+~mVwOC6#IaPwU@+o2M6q!J#a&&Bn|sg=-(pjCb4LFrtC;SlgTK(cZop+7D&)4U>Nk)F(GOD0*DD_8*9#Q5Z`QFE}raPLZk=_AO@v1K=taSqr4yg#-l3%q$rAXmvuNDkm%%bVi~~fmUguok0EtJhE@oKqRI|C04(mzyS3z+wRcotV<qGUsi10IhjN-vD<-B)r)#*tEDAXWZVni>)*3650tu@`?UpRk6kJZnM_V~|e7l}3)}g+rK7kNGz!<9sx`r;Lqs6y^Bd#^+bDGP`0gHv5qQ3Fu7_2L#{0rRzyzRJ&Dt?NNM5du#<2G=OQJ)h8|11UohwmGU%2AINr>7?1eU|Sbpf(YHgFxfaoMmb_-nQJJ9E=J){wmuN7)+0if50aH&gV16_rvMu#U}K&M@qt}WbPT%52F}@W@sMuy4dQ4<_9zA8;g6t&JGu2Zq2<i`QO`foEcYaP!Jh}hgRT$cS5d8LNj*nnef+`8%Su;QS4gE3$H^}58?AC7S9x<P2<q33LATyR<u6-P9fpO_|Oi+U@5X%H{ydp^d~oe(5$r-$;TT&MV~P{jl4u$xh{^v-+zvp1U>_JT#!IJOfpacW|SA!@SY7OORGGBGLJpqLI>N);1HGtp3wU=_Yj!>uprW`gKCrzdk&e>_b3Q%CGeiuxa33bSpWnJyg?@0^m|^oVd0v;TS}!XH&8icjArvJ3elwd7#Tg=QN?qz{{@C)(mgW05x<a4W5mNE7AVK<rQI)0T(Q#65L)-`Me~*l>Np_e?RPEHCxM-Tyw3MSjAd&%@;%th#X8dD7JG-CH@iNFby3_xO)|bI8H4K)rfTf&Th__K@skbtV^msKf=p8Cck(>x#qPRR>BD=Txjr+od^D|toRI;Pp2G-ch_+XYwrIkincu>%S8twKK7)^@5)0PX_ekUrkAh0jX9WWE4ab2l6?n!8Ot}h7r>rgX#2gMf)nxt4Bz2=lFg4?i{Yz%V;let4#d7|wtT!LQ;{l*6*~sIbR}=7p{th*Vue&p(Z!?=;4Nhe+?Q`|Qy531nK;)!hO?@P?zmyTZM+%ql&|vnIj+pkak56xN%!kRG@DOx;7LP9h<V5g;a|ZFG<-%<hCrPvLgD(~%OaWP(kc!59qJId#5KKo3lHb@O1i-$-9NwqO1tWl>hvGu%&%mjAG!pb|8Db@NCOm_ry+`LdiVfX1rZZwZil53aj%o0oPY4Md9>)Rk(O+!MdX~NT0=1L#BqpR1PtHOtTi#9wQ1${qp_p1Z1BRo=c04FU6_f`^|7XeR+&>_f@&iM232wo_I$h7Q-YEor&}sKm`aNn!-+F~*DyusG5M**7eSN6sAk?xTq@Y9`BTFh5L$%q7s4Q{fAT$=%{WS<Jb0$<mDyx{n&KTOlXxd^A{Z4|7gp-PgmX50xPlFd3*<s~Jm;*ZE13n9q?9Ag#C|C&epa`MW%#~Qs4bjZ0I2Dnnl^kna%pP1!6;omYWEb6(V(Vcuciu+uqPZb0_r8uSob94Wte`+d18y>#dugM1dZ!XP{ZLJ#%_9pF0H$dMxW;4};zAs{*=kAF`R4nw6N}m|#V(-6x`Osi&)kD7Ufm6nRT2~%K0o*d%Eea8*3k&W-N@W*;AuTB(mU?6d8)Autf#O88Sx@Wxv(%^9XH@~tnG+TyL%0y4GYfzU;k?tK@mHdITeWkLAUQ&WNoqIC++*oLCs5dDO?6@y1QtABq^R%i=pP$^YzkTM?i@)*zg$O@E+x>IvG~YXeUA?i2&*;E+*|8G*aFnHhu!yj^H#!U%U_X0DzDHLJj(|#fhix0}7lAajy;~fxm*kER5hA;$WNFaU@)cNtaxt6EQ$bwjvOHRyYRDfEXaZq#lD&I4bGZW&|az%m8@UHKl+J4q6K$%c1lbjgc`bUF-DBrl=|2>YQnbZZVzGgV?%jC#@osPik8s|AzQM`w=V|mayb>b@yZPU`6!Fv3Pba(KbtmTVL>=Xo+{?CJR<begoZTqpfrPY^|zXYy<?E*a?E5CSjzBlRbU(g_+e5qPhLPtR~GR2Yiqz%X}h&paOh;mXLYuar4Ua8Ql<nKwq&Y+IUvAtXOTx$QioB2rK)d@&FxYC*;>6R+W4(A5N-IDUa@nXgtf3m`p+;@2WY|iz_m178O@2*)`_BNG+QzX<rC3-W5Xjg8&_!S$V*x;hT?<i9`B;bYgTuM%ygdF>j;pJ3(7CpPen!i^{D&?yUU3|KMfyF;I5!q=8{I>X&6{NFFyfq}j^AsjLV?;2E>7hb!XFW-(nrPU%n_uVy#Jn92ABdN|Y5AfpQ#X~-|;RL>%g1?lEg9uGD<*p5fRK{nxDLdROIOlL@9|AVmTJ;0VD@uoqR&xY_eLHU8gKtU+gFkNR2i$1xGR=rbJc0(1(@Iy;DC;uhd#u*!C!AD}0S^GPIXvD?cj8?Lf9Q2|FoYgp6d9#9m99N5m{c>ItK-*;=J>8|4PI@Ea{_S-=wv&}>Aq*GXjq%H{aw)>8&g&w>FKT=sg8(xPZss|3avluJeu-(*%tHn+x-Q!mh$N~rtn3I5{IF>@xpv4bGDN-dZJ?ndM@5`Z6%Gk;gd09qyRKV1zf+R*hSWh39<tC+u_F*gxOw{9H?tCi8H9?vDpGRhp-@5#8bITtI{w)_bSs({QF9fR0Do_+1qoIE6oPuCaH9qI0pmm01qC`Jb3z+lz2yZf`SXD(P_md}1s}lwILRQN1fKvopnn2INI(e22%;WfNDcC10$Xn7aKvj=@Kp@kJIi*%w`2qCjmeu&g=npjy#zrg7m|PO7jaQ_oOan&76PA1!3ogn=c}rxA!SV}j`-8+4?|?0{ij}&1VNNi@HfM5E@dBZGQogq1_9kn!Lo>fqlE7x)id@2JRs*G-;@2D9MCdE!&l$JC^24M$WT9<e(yIHSeq1kBO>&o)La+KGR0Ikc{e^p4@3P(aSxJOi-|H=yuAIw?|XSwkY^WMdWQQ*>i^{c=(yjtqxxLJajN&jJ?VyvLtXdVEBF@*_F6wGU+}jtiFge!bg`!1Nl$%RoYbgqu=ojyBY^CQHL$r4<4x)Zt1)Sk)<(g@Y%cQk-H1^+lfS{qS<MSXcv`|Hfd<&q)~=q6mtbNlVc_MV;x8Hw&X?WGwkwF*_Noc9rg_S$P?5A=XdDof1I73d|A6m8%WKfY6nUg<9dz+YV9rIvKn5(?C>Etp4z=UVLeNqrm*`AU)6E%pDHz~@O8mOe9@ZZ9@{SjtNh3U4UPKYFbIfWH^ZS`{MI1>w8y^z6+=6Z53HNG?GATIO-7(P8Fulri#~>E8NOtXXeE8Nmwwpz<PkW>i)%H<8Bm82a03cVzqo0*$KQvp4c}h8WRWIB(hU4xt;A2l6AmTcai}v=V%36PIIZc31w}nGBH31|M^C1(MvRCDi(e3~e-)<R#0FT+tHTm=T0tdxpl85x_RO9we4Bi(EQan!p<aS%!CR35W!};P)9q|y^go5{VJ%DPG$oPFsp`fPi2XOb`a&l_^<NLp^?*HdB2!|ES_rXQ6NdRg3RVAHvfme*3s8;M1gd#`$!LfW7uK<2!%B66h4rWL=(=SPA#OOvvXIw{_(<ngzQ!v|wy?g=lv&NO;G`KhRT0w)Msaa_WF;(Qe?C*jpVaBIvjyP@{YAQ#?g-cEYnXJiUvF6L`fRBcuaq9m$E_{z!f@xCA=z%adLip6OECEzA3o#aCIuFDTZ+t3u+E(8LgjZV2_viXADvHpZiq16=-Y^i5m_!xq#v3pdw|}AZU$g<iNdnef&QfK~Lj{_Fk(2}y&&Gc{(;`XDA8bJWx$$6Rn3gC$zK@ip_W4a?iK=-P@AsQf_E5>Cm?-q}sVDupXt>09N#Zx;?#z6LL?uj`2#@&TQbIHn5{egOOf4PQP0Rt4II57NN1%l#$Q|3Jb$gJd7>o)F;tm1H5+qgVFhk&J8c>H7b4q-YB#z@vjh=OAi46A$*E?-6iLmO?ffARevA16oHE}Bn$7zA3da=k^Gwwbejs%L0T_5s+g9?!7L)$VRP=Q+I;tO`-*kn<II_XhTp8Pvv8$1YcOekcaZ4k%QP$kuWTc(ZGX;U?ZOqqcNq`!L2nPcwhE!6(QXsGq56`8HaiV1%F`6?W?fPRu9j5A(|L~CKn;k4Ms_KbI3P;hP<E-1{7X$7|p1-Tz8_!9~9VP(#vb_yGLcMyMv3!W_0$CM4uKqiw*hzcWO2h}mV3+O?~+}zW$hVz$6%J*Y|&SRdf<5&<?38yXj#?YAK5Q+Qo-4K}S(u>ClXbT$fs#vOrNSUYsGywD*GIRm>1WPlpGjD7(tqX_M#Bq2#1NMzV_d$<srdSrI47ndliVe{1QAj_AD#0EPpgoDfWvZ*OMcUSau%=3QfSzl<JQ#UwMMSd}gL<omL+Aue)QW}m97^9>O%}Tq+A3o}QgNGI^7&cqX)5Vz*QUg-o}!%wRZA_w3Bck0e%S7DMklx*=MovS4Md;BdmV##$G=cA)FK-2Zh7c2Dsw4ZbNm86fcDQ{0IETtnSFR*v$^b{NR;IaDUL2)5|8_4w+EgV^6^5eP=0NOLP}3-s9o<hlE+b5I44eO`mLW97Efh&OS}ozTDLz8h9?$gO`~XHvzb)^OE#;PvuqtAwBY*`tKH!NioZe^<X<)esjOGX4BaT3EOzPH$7WS1=l4~qHt7;#_6GvXM|SL3R#>+n6~y_G{Qf^uG_DHuvA8JL?}Ylx#u=U8$VGPiE8c+jNdQ~T7rtY9=53|FV&3$q<qFQFB+6GaOT4+fE|xP(ofW4{aIU#)g$k=UeLxf8Rs*O=^)b)+W$@F#AiH7UWb>efRvS~uF&X}R!}L9<H<=F2Vuc|7L1U?b76a=SOLwYhkb4(PPP@Y{M(iSFkOJWvg!Vs+ww;2s$;E-Ag?8ulU%@52co3)HB2dp7VQl5R7bFEzCV>WYQQ^~o#F-(_duRpiZRqZuc)Q=C2k&jGlAmj9*60k4$Q|GBjSU<`fzaz&CmPvCLHelSK8mcrd(IFIl-5O&Q1+`B0Hh=4IC8sB)d_<mNe7W@pJ4dMCs^~oPu_TmTwi!B{v@soqiH`A;?5KU@3XBUox$3`Sd3qrG4d+&o<(X`sCF?5#XOnUGARHf)&fvuBIy-j5XwZ$>Ly+A>+`|{Am~uLJ(#-V%bWh_F@X9(qVS0yebCN$H_nMdjuO}@n1{`HIR1AeNj%NErBO0VuTj)&k9BJWcqF_aKUhd9i&zyS;@{dFb?b_OxsqhC^lUmCDIk$S090a<EzboTg}z=hC*Di*>a`&XB9TW1jo)+Z0NF-znLP&~`#<l)Q{-^-_8BuA)Ek>>cSIXIBCj(|<=bl2O^{V3ll2CgK*0(pqAaZr>2>joVO<XNrA?aF9TZ1&Z);|K<n?#IrosO<6cn|jao;;=G}l|Gy4t?%RSVQ~e=5{3tE^XvjMTrYK33QSfmntQ(Fi3}<g!?P!H`Kfb<{+{!LH4<j>EFVh2CX8LWETjr!M6L(?XY|%e$&$dL+9W`<7&Fd=k&^bH5lG&X5eV57uC(@B$Fnd>zWeVKhx?1CswALcN$gsQ;0+md_E%WkgK2q3Pf+g<yJ+9v0;C{7o|2#-;0(j}iW36UE+8z~oDW)nXY))T#JbB6|V>JZOR$ov$V?hGcT5hDUC+rmZMhIf786aX*LeU;DEI?vcS4%<0WaVPbX5qNnhBozQqGSsCi{eD)+ccs&Ki0ojNWB!nbqy#N-G{4EM)m}2h7sr+b#ux}<ZOo3>+<Z8?=o<TlzFvf_|e>RZN2aWjVh$O7va1R@sdMF^ruqtM%aO4HK2IN7Igzu%YFzRkNtBi)5e95MLY^8Y<L<Su5*iAMX)ep%{!EEnM1tltnch|sbXGfm6ICA1~8=pv|<IN@X!q2;u)|_ouUB*FT??9QM6{bym%(-B|Vr$zoeU6^}e|VIV;z0HMj$%I#dtHIpAh0j?$*UilyJtv0i*Q&ysZ|B+$xVb0-ZzyGr8<Ecn|sjgsSKqXX9rb^&g-`xpL6Obk@Bg|wrv8#%Y%Tf#6A+bkm?TggC=LC5fV#PTVHwDTY<1d3$b&D@T?O*>}+&*10P`ItmgxoCIx$*dLe<reXUi<$nB}Tj`<x@YjA~qiOvQp1f6Je=2&e`qA%4BJA$22H1e7ZZDpRlwr6_K*QFDn(7tR#gpq1N1o~OH?C8~K&+&#?yhTi;j-!kiw=JudWk(EzXVH9dvM&u1mxEcqNrbgw9VJGBVt@Z@*a<ODk{v!2&<2E2Wyk%31bTVDd~@0XHGU*1KNj?D)h@lNJIN;$qTU1%1!)Rd%d>R;7U;-OAm_7*uG3#>y>Q=Zuw2%fsc4dtb%8I^60XL}GM#1W;7hDx5)L_%5l!TKLlzKyPIl;A1oioF)CJqI{<($AW+xFRrF3MM09PntBv)p^y7aua*-;i$;XFHTf}NuuO^0%JW{!Aj$Et521~U-QH2Y+yod<4pZO%obdRh{F$Rw882Ah>}5Rf7nYykFAm0Dss%J&A!K<md_)ZbkWboX3lrozxtcTx?>P+3EE$4g62V$7Bi76fS-X-K8)n4yoViDjBIj7EVE{CpEoIMc@|uTuYD1I$s194Fz23&8G3a<qZKY#YN92P3JTF)~>iUZR(jW6@kYWipSeB9$7>_$pcwfr{}e>Mgz9M~E@xlHHw`E<%s-QsFA|dBtIWATE0be_AGTks6HfMLF0UZm?s<?yBq{>MaR!77Z2xM<u>%B}gUfE|=34Hj6a(hw7+1Zhx5R{O4INfQZRMwM<R;d`vk07D(a0gRqnWIymF5Gbe!dN3;&&5X^-?O?-)pZw`xykao0)g)4Tf1&p^a?BLq1fJ`qGlGikt0;|uO^1Y<o(-S2?wnPr)=mR)|hyDZ^Ovx&~F0Q_%_U#WKAW9OrONNChHjE#&&f1YFbnvQDb4TM@V$r4K`_OPf--e#}2S|dXcV`vBCLzkZ)D|&P%28{S`H}afjmwa={i6KspZXTr*hHk~a~iey`^O73U$#^+nUXqYt~%ka+l7W~cu)O7&{Y?I@Sm8Sm`|XfU>rUWK`sz9*BS&ZsDZEtqtj*Lz*|jVyD+->YpIgNWR7?H#mn>yUC0~KA%grjMYp9{)WIZafWlzQm`S!I(RV**&}6QIA*##Cj+)RS_$ba06YC*)>!-kCxdo^sb27;*^k41LucZ8&?Fz>xw^nv_aci71=a6;M3E=&Xze3x;@y$isYnt64<QB74W2<~U+d9Kp`5}TR51ppG`lijw>h$Lwq(SA9OKY`;@`0U*#B)#0^!Oso>=u?1ee`NHv5O$z(vOEXkVP-mvO*Gug4}KQW^8fK8uCn!pm-L>5H3xc>|uhNGc>Pu3gbZShBV;^4}FvE-L&t7SN!I`NL5q|d5)3AVPEi9XSXVK?3Q#+SPzGkP+D;uVG%xI5Ce=wz>&Z#HoO!fN$`b1gxaORCm%b;SsS2*g<zX?9^9UbQV!pVb_B{eXN7I(DcnBZH&t6**Qnij7Wq!}sqb91PIpm$E01tt`-kh>ZLq!~!3xd|EBhnInO^MShU(}ucI^G5?mH1DP*@yjzmYrTh0=XTcQJbIJCCW|cLvIVgZ3`!ch)ZFeEg1TMF0SnNJm)|A``I3$~%(+8J2Kh;F7@5t<)tp8dyE>@H_VhBBhMpqV^fwH`4^9ln8OKo~y88nR4uV`doM+VKDw1ZZW=A=H2=brm{B=1o8HDAdj}RE{?kU@!fzXAZ}|TXt(tswynVu<dI?V5w<`#_Isjwkbn>$b;tB%SJD?BJ7eM!lr`>J=Igs{Zm;|@n%LBmrD{i%EX!W~Ih{+cD|DTk&FN@HUrcK72C|5LH5T5cOPVM}wY;SVTo34sbGx;<G1%zVb}@FXJT8G>v7>7#g;!ezNu8a+Q+^>V{t?=Wua7WGf$n&F{|)<CFS8ll%9G!dBl=JLmOnp|qWkyBmHMiNjPeR1VjGf<Fngd8C)eUQ#kBiAtSE!aJKDo5WA)<73Rb#-xW<(e3U4PrpIGByr~HAck#HVfHG5uox4@R_*6Lcx_vqagk2RNVTI35)MAS~C$n2O=(2-A^)PD&_Wzv@Vs<bX%=ZVO=oo(`(#rY0L#l)ojNDxOoiE&a3de4EHHfn`T$fWZ{4Cd-^vH8O~;9oe@hNASHwnv?#aDlYA1obj<ITJgSh9d!<Q7lzHjm;D!JybmWZtVDAz+j3&`A@Y|2ss)MX&RV1g?zlwLy8{Wx;Tn0EH)vDLuGX@k&ga`<ys+8A88l)B}ep%WIlJ&p!|cMh3ID0-{daDa1OitJ6-_gkqbf*u|TZkgWu90NsSn7SS`8+lYlH9JI4Ou4k{+XIIYlwc_p}M!d8>{RK4tCy@!!FUq$AQMlqF<#Cx|p#0fEOrEV75kYAh^0tQGR911o&FV=BJgWEe2p`B;Nmya_vO6wBtM8gsp7&8DOAstzx9ZC{HkGL{Vo)7vtkk$o2Z&EVtUwDKf?IKfZ=G&x$NDC2;S_==Lci%%U`V|Y#jpnL;ZN+~Xm2d~Np1GvCZ0V5};(fA~&-;mu#r$C&*R}o16`uqJf>R_Cg?f@-g<@T70Zmyf#DP4FOewGbn+KXMO5LKEPKqhsY=MWj^JgA_^{5jva!56a4eUegV6I>eh0ff$Q1NHHhgn<_z<tJsldT3ggdvy?AKn7$7QmmCD?-8iwU>hw<R@uIkQmh5=wuHqs9eAD5WImZ8~i-!nIZ!a9CkiLB`{*FH7!3tf4l*mTUajO>Hl2``)8KF*2pbhL4urocW1QgD&1S*I>HRvLQp%_&hBfob!7DY1OFO9-$mCytO-td($M}wNF%SD7PH{iM`yYLuC4EY3aVm>Y!G!NAdG1|D?OU#vToUD#!$d6u866N#d-rUXHh?i1>H6sJ}C@3-&Gi%{W|f%GQJ%QN_=aCAl+K5TlF@AdsynWVj*9FRCMD^GDh0F73oS7KAf)j!dq<0;epUBhif8$!D&+oBM~&7+|we#Vvo}w0wGg5;Xv)Z`WDcM6DYlz$hhlag^LUx^)o7sq4%H?T}%Wc;oc~;pc2Pyi>1bcMmWPy#jubgFnXk(fBSoUCTcIil-)2WtPh1)m!W;MKP%Y-rwnuE0kH??QAl7I&D-1=h;nMD4D5wnTApBueK1C`H^42Hs$I3_-8^|r@V*_|_5Pv9$E~?u+>cHe@G%-lK1F5u0)QRfn*JNXNvu7Rej^sajphHlS|Qb<vad|=i0Ketj(*e*mpz>Skd4{>IUou!;b$sv(5hE@$Z-~{<{Ygo!5x_}1E@GkH973dDa?}#o$RP*0lj%MTt}lX6U$rlh<U`0MI8Zj1s);A4g}xO4Z3e~P9HXK6Y)g`qBZJMNOTr9QB1b}G+bPLE9DJRh~;S(&!<VIxLdhoU;Nq7Tv8)5s*+igsX$gBM^koIUHvK0m#xwdqHd7AaDQN_@onAP^t?PEV0_81$4Xy~Z?Eg8!teW8fcNq5BK#~I9$fbobQ)JXPpjP!HVxXf@|Txq;04~C_47FQ(4gE-Yt$)B!i9FBS2Dj*5J7cyf%_3USyIl99D~$o=OH6vr)5F$Lei|&<6Jij7R~hRt&TwDjK@Xi?huJC*M(*(2}6bm&rJk$X1ge^@32y43EaTpm|8<TWwvlNb=4-L8S?Wi7<MD<9$ptEG--;~*||L7^veM+Y~>8e8alnS#+GRRBio#f)i&A=mmxNp{jH71XEag`_m-eJwo?-{<D3o<KF||bOgQb4e~vxNYpTP1I3gmHJYJz1SF&ymRT42*b;Go^bi7$SYdS}+Qs`g=1(=_Wg5>S}gT@Tx0PIuHc0IUF85wQaXdHi^Sw`wwArDG&a0K^6+s1Em_P1zb(`>1x@UnM@w1|jW)<7h;=Z&;h=(-x#6+5v8Eg`--uz)_e;s#jx3bYP9X-Ajk4EDN00BO@m19+@P1!_MSIMK;3D|{@}4^Q(OAk%6~HJ}HO^D=Z{qng`tch}4z;7qE&x1=UXEGS_>Ka(#ky7~dz2-W7$DxS~u=Z!AAGg%}BS{x-I{bD@acFP&c=%n9*@hIV<CpERGqhSd&xa*OEcHU`mlgvm7(DE;~>|)7j&KXT|qf;lPS39IO))rQ}w3%b%;)cJ7QIK{WSFCbAJdrubRiuoDj1;cG`pu4V&@dPyMsc8cblVMAC6hZ$Xc8oaS-d$xBk6j`2UxAyx~q$8TE49?mVIJ2w@DsjLcTg2#&enfR<qpt`V-`4VZJ}3gci!KQI^adJOWh#==~wFA7O!Zk$8YRZb(}5>)`VQQJKsyt|iE01J{yaPrM(Xu#%|aFTc~@9J_&%{p9;ALA#%t1Mh=QWe*Hi$*@MRAVvN@&fJMK1p%PpM*!l-ZpgqnZ81LZx0zNqXwp8AgMe|8P7BnKw%PIqZ!Oxo(Q;UIVcA;(vJ^ICa`c7Z*UWyo9@y<U!EKH$>(w2b#-iue*y_ZE(YN?85(9Vxwl7-qmHun|)$S+1D%!jir)=ZyLWNTsUpL=?L>RYk{Z2k`GpR-V;&XSXthF{naP--AaS_~R3VPQ*^|JHnlY+NLW&7SYc8((o=c^m~P|-CP64x2-vG|5G-IfW#!~)DJoiEWXFWs3XPZ1UI0OoD#_dg$F3zO0QAu|VRbrF48Lzi+GP)pz{lq_W_7ea})_&Pux%Z8q@u5}@ma?3f<f#IMFn(`FA<$y7{Re3@~jYQl@q@EQ?rUYsyfKkaw2=;g|Nx?--ZX=;Z&kegSE2xKsC{47Fg?uQKcpe&$f;#XL=e}g8nWm8k>%1b9Jmo;bIy?A$llOL~4iuMv7DBmna<Hs*XnH^qYMM=8d6Tr7R?u8wr3ibH@X9=SV?LGbv`S48FvNIsYggTpufy5UqR&HckUpPklq*f^6b!n&03A+Ew%|`wbcQ9R{!YBQb3)767s-`Vuj*ey58!b33lUUpKD(+R17}9aP(GS^--82j7%4sIRSu|nVa#!q<m=?$X*Ea%hyTC~Z%+JRVe&*aAa6#Vx=&;r;?bBH%eqX%6$U&6?<N<L8Goxii9FF5Y5rFSgDKK~r@(TUNp#4O4tAgi{0Cf^Gm2q9?RO({5V*d{vDjcH8=|d?NwPkx1_yt3D#RA_kem;-MB^Etskaia+Lmv9X1tIHMkPaioylb0rvUC1w8+JH+V1$Gi!N?(51C}^*ah--0ONz@=3K4>QzSP`R?i4d93+@>ZHKyhs!jbxbD}c~jzJ63`*TT44V!KY@6tvv3SrVsAUXL^vP9CMt?HuNp(!7A5Gp3TxhICV-IzM**$_8b?K{qZiCAZ<bUEpA1c_BLt4D|CIVQwKFea|3Y7+xll4wK?95TcRr2Pm57IIAxT}bv5r$L@@aUy9X)GLo?@jE%ku!op%tgBR%gI>e@yAt>7w2C@V6=*)%n7klL4un`^JDfNR0y=KL_{D~ZfKSS^^zD0x1<l(Eg@&TIU`@%-%_O2HzJ))nuOM-y_Utg4UiJ33qRhwLS@Ja7l}&9R!KMXoAFC)EQylLST%)A~!$sh+KsGKDPx)OTDho&b5b7>B_Ts%VS*J+z7{5+fh`N=LS|g%=54;ni<6&9N>BuUcBvM1_j%V=%7VSuK-3E~|O0|jVvdS16a$Qw+T%^u+-ZQ)ey4vM5c80@l0v4#QG&o3K*Cl`*HR5GtKfDH8&r@(%jC^TIE~$%lo3&S2nW7V1=v2C&hCTJ%{>hZW@xg3lGGUX>-``OnZ(6z7`?I%~*(O2MYc@Ai%U?H*z{FJotLsHuE6j&M)P)EZ2)ATg@#MpssXa|z)t*pO<+z##wuPHj<S^*at#)Pn5_sUMb$=1-{dA22Fe0~(<1l0bc9lVrt66T1iea7>bxhq*UT6i|Kep?Oq@I9hdqb;~f=VJUWYT(I)ID9XIpNLl_NcQ2=hA_xX<BHTSLae*7b%#cwcWfpq|POBsM07sG%Oa8a?ybiX5cg%mUn~A>?nMX0sN>Ty%Z`PCM5bfKCPx~%rL#euYR7^AYyvoJ7b9)W1C2{A(-w>=P>FI%we%JeR6o=it9K`!?h+3SDX`0ZLTFtSSoI042{dNlUf}Q|5ak)?7}Rnwvda?kZ;l9*@t8E1$*x!^#eo@ih3RLKh`0a>+<lP#q9L8I%n#|*i=pRH%{w6f0U&gBF*LD2LwQ{)g_1OC(F0G0;EZaSyX6^xedW2!j1Q3SmL*>@+p0<j&G8c^Q(X4)P}qk{sR}XsJQ%nxUEEp`Gw0H?OXx8*o-9_DK|nxK@J4?akmRG5{-v)3PT|W^Dp-pNNxgUBA(R|mgkdq4lmjr-D#gc>t8Z6`c4vK#+`xU7S^!Lki_|*$NsP&*w`J9gJ;#qZC5@S=HkduBSbO?J$E?*sf>wO`Z5$Z_8x@gA|~GYLX-oQMhKG^6+?%^2In!Xn|$c!1OFc*pi8C2${D1Cl=~psh+&tL!LTFmI_48tO9`QYxj{A&I>hcsUO)!K8x)~S7s?i>uFg9JBAPO<a{6p2^_}r_c>^rpuu+FK+e1G)H5i?JJ-F^EUYjP6fuDzogv#@T=la?2=PC&lRkn2ICnl995&8>B`{blFA(y8yslHl}bni=ZB?@{%(C^l7BkUKh+rDv^GE%`fr^q~rbszvT01r<)cxIFDs%WXSCkDc}cCxY=7yM?$N;_s+c=`l-G8Je0(}(cVWRi<jk~uOSmzWod7d=V_hJ;}BCQU3f7N*eV#8P<t2DL1_sk6ZMW;r?_b1|c*vC*ddjT7#*Zj11uq=6MzDh~7J8PSm1)uBHV$*yx3xmvt`o6UdrkVsS?A!Cem%bc1xN3Md)QOMoh84W>IMjE^N+?DG2dw!`K31#VVog_KQ-YhM?x#^Q??diB62GLnTqWw|vN=o)#XU$B7o!Xmm5eHt24YV85KGXCtR5l3p@j9a0U#3)|fz<qrB)%%-V4vV!1A^!QlkWIJ^fgw${9i#|f@Dv<!-h{qBN;_=A90oS4jH9);o&=&SmefakqiaYwMQc-{6i4|hTiw`<_WXKV|;Q$277l)=ikJ?$66h6xB9`qdtMp<D4bj!bQ_GxLBcJ@!IXN6_$rav*N~e%9y$V!NinygQCXL%b!u-YbJ}?B$;@|e`i|^MCG_RVTy!Q!reBhdv#RPyzCvR=T8xdtrcjeVOF?b^Axld9Z_Z<3PQ?*`)4XVlJX7TYgGkf@1Bsk~4Q#+v;a|XP#X>s!ZD<RM=q%YURcjve)i8E~ckg6u?GG_L5H}ElS^>?kYT8cUMcw|b=9)9UgTDtx#>Z!LU)vCO1a%;qTcv!yr)9v3+@KbgY5ed<EtAni+BHKBS%W-=<ccmD-)dr7=%R-F83uoCntNR!;#)HhfRFi&hZ<hg$z)85X2LQGvyndnfo5#)%>Fw**H{=&ieHe9whrDi6}lax!<0Z+i|AtP8Rk?9z`K%2jg7{1STBE~F8~?lO-NV=D!0bhFfNN~itCL)S-Ka|%H}V`;C|CQG+fbCXyS4i`$84sv@3noHmd2F!mx;<{qf}F53Du%5cS;;F?mCNY;4wD5!JbzSwL8Dm(+{U%bxciVPYXE1t-I1ZXFIa^J9CWKLsjVQdM0ub*~8h!80<+@&}N2cW(05CZX_516a+H3b3Y(HJC={{0PV}BJzsb^Lu8o@Z8IxJs^<gG39ZS3JX3F86BeunIKXwikTq6TTsnOG8}k!2)LHEA%txU;zIl-)8oHmeO|SC*4<U~p|49FPD1|!Qxsg#HAK`mT&M0@sFGsr(n;x+I$(CZTo<pZ;0qzz4c`mRML7z~n)?3M^fDTUnN;~+1ROj}<LZo%(M0ks;I7ZJ`lbEyM8pOvwBzBXO=4om76QjVLFI#&wZ<JoIxU?K;;m63npeMzDEkPLE3r0D9zFRpx1+x-Bi8ixKYZH2U9_fTD0`ZVp1KO${ln{uFS*UyEe%85Y}RpuMWb_JlK4+?&3ZNrBWD~B2OO1;xY%q&e^(*X;|Sb%&`2m?A^SLiCZF9jSRmK<Qv};PwoVt)kX3{fC|`F{s;tH|k=kw}A-%F_AV;)l9_zvgeI#gHn;Rn|)+IU5WI{DeW?$0{7q}BX>jy$PRDSXuN}fRZ#cWh&G&J<fr+8&lgEY^TBBdj#8{6t9zdgWQA2`&gmD!(oZipW+=SXgpJU_<~a@nIw%W;mIdc5l$X?no;8XbV!@Vj!J2Rd3gF26M?u20hV6h{pspesOn)WeO=08Wpt99an8x*M!SF#yl_`W3HJfvx34VoP3-R=(>P^MGgpQ|UOjZ<r8p@i54(&>F%JHo<MWVtG1-kdXc&51!g|>JO#P$voKBE$uiuH7p;@NGQJuLQ<{tOYI-__5n}!c2*#o$oPejnuhc1#s;SDqed{+1)vNoL*^!3mc%qituxBGkZ)0MK<RgHkmwdXb5`<4&DKY)H0WTctbvQ#l3^3`m6<GDq#iUHa8Tk}TKFIAZFGmuhtPR#%IeSK#TAm*jZL#P3ed-1Q6n=U3U1%=i(Sqdo*ES6=;2o9iR<RVv+g`f;3ZDT`}M}<IwrDMv|J6OkcB86lNbK3ZQIbl^@SyoHyvV3m6UYJXoxWOhKMVcrwJ?oQH<FHY?p*vV3_Y`9NeO)FrE>0NtY{cv)u#lqilzXXMu{7^-!xq%kE0mlLDXL`DUc5Eg3;u__qhACR7O@9S=1LT^XLI{d4H>;o(|qg*NPa`ssvP>%a~MVg{T>;(<7RPi!r{idLi5yi&6L)ewOdSsTIx!Jq;Ic>O1x%EbmXg!Jkj%c6|hDNw<$II(Fh$hDUNh$Pa19zG*Z9r|&`QirLg{z)sw%DYwT=GitwTvO2^hEQku&<;}6dvpNXZYgV90(?v9?LzSJw4jVaiDqkr%=zC!ScfxkZB5r;H+m>^n)zj=p2t`o&*k*#_5xeNyJhO+))HdSl!sA~;X+(<-jH>Znii6W9@#+-$;EhyqUz0qi)sQ8WLp!<kHHrAE^IzWe1H<lq6d5%+D3^5M`)l$zwBj~gQEdcg&~Adtrx5C1sYKJnJWxDIR#A`s#?f|e6+_k3XtE$^ZU;y2DDiRO{E|o1c0Eu4LNM8&;3OS5zj}PqftJB`8@KFOj(L?AP|C5{4;N(rdX#x>5(qB0I~l4Y6Lv6o}PN5{=>uD>7F;Wr>(*286JW21z?d2jLPjA3$2(DF&_^ww+(lnENmW3z_OJo0A682D_ag8sF?b%(xvfR+fcJ*BWx^i8HPGFTI`e{9n~|03x+m7Zg+cUN74(e6BV4dfmO*h#=cHZ*n}`ZE=aLY?p^?+i9^G4?)EZNg4c_*k}k(l3X0ud?un8DKv6j6mo@RjsrV{S5s-k8k98sRkUQTPRuFh;33Lzpe=(&{dEpO(K=QTc14fT$ZY=)qXtX=_?16j~NWTH1Kro3Dn=6jJ_bol^I_kyyo^X$n1FfS@PCrdLD&*uvMl%R*dpeaR;a<}ALfaQtZ6HV%Hp*V37;9WN9|zzTm=M9TPS;$Ehe}kNJamVax9~7H5lL47gbTu`jPB=to3*|CUct(JdhhAS@~j7?yeQf}eDAw-pW?r+joFohmWMVow-hK|76V1YBnY8cXuFe)AJK%E22GbSYA^`M3|2+OEa{<Af69RP^_D4^h2+V!{Qy-es5qlln$>cSUmEBUe9@@+rtr9cyT)R8EagVT7VGijq&0AoUljsbybo20VSE5Z-mN}XEH(>}ksS%ATJV8oG^+l(frl9dTPnV2ZifbUptRVmg&a(xl6<Zx_7xBK(2W;h-;&wJ!E*xopB*l~hltKf>KW>ov1r-)n(;iolb1Adj0kZ1VR9zh2AJY$PiK<S#iB60Bd8W;PGvpSEI|<IRnJJL;Oe&6BxS2yT@%>mR5->|3zpm}WyF{mB?}Ai5k9)JZ|t6(XiTfg0uTqX4-Z<N3xe?4DKGY{ATv%wbla%>^i##EO%Mpc?4#O4u4$&nY$4XUcWc^DYVV$T(==s|%?NA9CW_NFyfmm3nv<p`pe4|FI~TPP{jL6#I*YTVE!J1i%l0<~&3@|Kan8qxSbVom5)Fe`g^XFGU9*NV%gUp$|AUW2`D9`uJ@u@*c|%~6g~<DD;=N*K-cgdWu~czIg%ooOMw_t>1e&6$URFy#XgM!No-@~3);`?(LW-dueoQAN|59?~(=AW?Xm{0tWLG9<5Gqmg>20%`+gFJN9bK8`okNypG2#G)Q=;hvD^G0QS0U>urHm&pq6SpWAeuZIM1DF4c38HE(`}R|5U1s+%~CPR1((GIHO+lUv669ph2!K=K};9awjAwf-V1`<TyNnq|Fc=akQsvvwHwrF9#l8zo7wN}rNW0m8}5CkXwgUePAfPUfOvCOF@L_n@{#s1-5<`{;STg$`0g=-4yiAna6`S|iRod2he^lrGJ5MW6*x}Vdv}c7ERabWz(FZ08D@24V;)%zG%EhEIuxbiNPIXmi6;j&VsN9#h7pOwnS?Q8LoE7O0c$XM+f(^DX4L{>ugyh;6;%|*rLT3!u=gq0ytS6-l?OemdI_8v`Uo$7BB1k6X1jjQDy}sE*X`BC?TEIgYpH(Tk^w?v&2r-q!0pDxSWOS=-)vW=^%BI#V06CEDL6JA*52hGpBD|!+VXf&7G1(T(U4g8U87!GQzdv{h<z9tShHFfy<(5(uHqGi?gm(&01EZ&x%rj4uyzJxX=BV{WxU8+FbXBh9eS^I=rAFME&Y(H(J)9x!V+WN0+yyotEE1vmT336DiX4$1evLeWYWi3zzBZrFqg|z(6KsvU%0Zh3i<gOqrki<(}FIXPj`O9QGgtCk%5%_MdW7NaS52woYQ5ylRh>eCWSQrJd5XF-qVkuyfh^b-6Or?xZbCL3Q>>UKiUdPCwI;yamqJBWK^Orko{fyfQ&+VglbdTL&sME)ck0ED8%qty2zK+`O1L>$yBDYib0U7bZQxeX0`46*@}8#oc{L)!a>Uiab;ube)2g;oPkRnXok~%-uKj8HPx(DFA-G)JYko4is$Mzu1*R#A@?lOrI^pJ7fLPO_fmDkH7}6s^n+>+q-qgXAXXj>db=+_qcMt6g@#8R(d!q4D7q|$qSztp@i+(gSrMQ#s6yY<=J-44t02z#w)c#OV@NP?qL9i{j*Z}g8-s6(`AjngM7#oOu9P88(2$7Q0AHEl3NN?<t0`oENc0~ia-05vw@+&p#(8jf2I#LDVZVl=|7gnk)Mf<dVFguqZ}Di4n9W6&R`%vfZ<&ZlK1j-dFCGdno**9r@&W$=8+#Y9vY=&xg5b&L9AE?yak#fPiY001lwbu77lzuG%JUIH<ep!WDJazUsXWBGqWIZjjV(y`tsXPZw4!)Abmj8T4FcZ3zI9jXcAZvR=|_JqbFP2<+;wUGuk8Q!UZ)>;KW<r}(1{h=^j;Ys8?pMF0$c*PXyq%<8>RM%0YEUNXdo_AG!Nx2TIyfdTSKD@qBU(}Ib}?xG+?3a|8pGo^(6<`ZYYvbg}{XsE{aWRc+{~b?>r_!N^z|N_*SlJkG*cxwY?y{4|CRzb^OO134e@Q|H2i~W5{f=#rC-tR~&i#Ist(0x_;ORZ*^zloIQ~(^sC~HS{1a$FlKNPdPU&Z3otr2cC6~#_>cfc#-{7V3BkdE0pS12(ZB&3K0<`}Y4sPw;fybMkO9M176$0y1qv^HpqaL5hF0DIW4z!jTp`Qr*avOX_Pi5;;S7xosx#0oDzFcbV13|lh65Db4U7vu<c#ft4QPf&ezC&Ac0<SjMF|+FuwbLXo!G#G8uF%YG!w9(A+tzLj(8lgbcmi?-)eu({?xJPTB*$}F`iBxzLZEJSz@TuJPxB27~*{?CbSquXtj`-u&7Qdl9c5n6;mk^(`iJd`CByqNH~y)tG_1hBK~HNWhJR;9Y!RmbGTXCivQNHT321Gf8SPVe*cYsduXh7#%9yO!TaMQBcg+|5#f~HjcYeo!+Ojp!!j+IpZX-NS6jk5-Wj`T^2~qoRJ%Unu%=;CzOFSN?(5HWb(}4g&yBRiZf&)`;h6Pnyhc}C@4fi(M@t{&sg_pxDWfiGOoKPpX1GnWY3@f2yr231P(NO2wTl)jSKCjD!yoi-+ZM6+=1oQ;18e)7uAJ2#F`YGItJU9Ybj`iB!?+A{GnU@IXZ+ivTiKr3+KKV@B|=!*^()Qj=XVdp@|=$7I`P!%C(BdA@>jesMo!xsTXa{tY5in-@3k46(UpGGnCWzNB}8}^NywdXt8jXhQJEq-PqM!nttCXVEoJ6%&7zf_i3LC;2xg+BQ%%t}QGz3g-Yzs_jQNYPq;u|ZU8eZ(PyA2B@6>**is_V`^=g9SoAl;2^5(fq<R+ka;>ESXtm^p6y`wiTCOd<9<~!v?!~V4ic5T3VtJrDc9xp*R@w=YU_URL~GWpz1tmq)?tE4oG5!<&=t93jQ@I{-rVNMZ*F;ZA`V{lz1CeK+O1ZD)tGdH%X@6U?gA7kjDgRKM2Fk&k5WPzc>+2XF)7QTfFAe{BGZ#@(WWo<oT2;=p6X%ypX$5nQmplxm7bObu$<#CamwBe5JkMu}uc^wjI<S>I55zBB}M!uP=eHP$B6)%=XU58Tquno)IxBIr-9mF2t9y1i$*7r7aiTRdZtn4grtGM&!E*%ERB+_@Qzs10<^8L!U3h}j=PR7#4lr|=MHd>s&lyYC>j-?rb8^g$ZArU*(TFYgtY?Bbp4mmI(){7|Ck4|acE>xhPnEnNYg2Q_8qDLCtJ21K_Y8!K@RiA(>*d{sMzE%AAE&9%^qZq%%_DMgraurK}7`(tPBXFo&L+zIr(ylY_3$@j<wY>r_W|KxxvErf9_|awfTL0g!oswU>m_2r5FsEvpZ<0vP;b?q(SS1yz1PE{BQ(lpC>W(vZsps2$k5&|8OU4+;vY0LLcIdDS>Nt=XIhKLY`%n~iTq~$`KXE;8`s=N39qXLJcKt7R4r<Wfu;uh)rx&CF5|o$PaNpS7<-sdFc=N=N4u<ENvjc($<hk(Y&y)vcp**N*Kc4^i5SnllcL+<n1R)C#D^OU`LCA^-IWF&lBE-w%a&iB$lb<%pqXx>fQ?w}IN<rg9E;ejP!Ls%RxApHMBbLi3Jq8cDfZVPZ7($AEQR^1JCeS$U664e?7Q=1CuNZ~`OJKw<6)Tt&*v^ZH72zJ=OSgafG-FF?_DGbE2S2tr%ZWZ8MVVp=;@*4deNnbIdyZMZM2WXzEh+X@^Lszr*Y|VC;=cD**&PTUp)*-)u%5SW6MK!@W<6#ar@1}>x7z&M7p=r<hwI!nTlM8)=igQxL`5Ked82d2@xv?EeCDj@)u)+Mm^A%oW9{S)x+g52P9)k%GhIxQqMT?SxTVMPc!HssoNMOZY=2%VauSKxBBEWD2#JSF7L}Y@o_m{_jg_JlSE*E@_=zZpiev?eHfRBnQ;}ni@`yQ%Cb{tu&cSg`h9WuHiD*ub>EZK$)I1<ltl98a`r&FaHV+bl<A4l@XZR)r$Hv0|5ZALgr*j`AB_-v~N7)`@<wfM2EpokeB#`G8!NIYi!P%T?!Miyh4qoGHCR3+wZJSE6l9CdR>-w?+tBE~^+RN_;`I`E<&8@O&9hup2#w?U>+16P~pnL?@8hzttMt21H2lN?%K7WEfWu{q{WgW~wjGE3eO9De8?X4DUd$(Oi*>xVVRAIjEuk+LDUPQE>PNIx$_AxzO%0xd`jC&P+W@2e}&KNn2oL=^oGS>5vt)6Jzr%%lCqSuo0HOA6n``YQ|n|!}E=gaZn=-^zO%{6oP(#QC>jC&M-We2BcMH84!sq6A++F`eulUBC*FWP;G3wh7R-PiU%q0sxuX17oNpP`Tq32oQa)m-1!TCWSbpAcv7%=qW$|3USdx;t5R#uK#uWQABApF38<RN^aUs<sN!YQY(Afa&CulM`uK*~x|!8$w$Kp1G{lxSAymC=#PU02~~TNaWFYFcgf2fu86G?%J&^_;$$k^nR`c<*lOp4OCCrr0|5$^fIIm#pU7=6Wh<0-L1pLn%i$G+ELUV`>;9v*Gf!FP=eE4nYoNL-zi^9@KpCsKn1Kcq;x<lee^O&<7LM!h1-8P%3?Zp&)aU##ih3nsjh)kop*UZ%&g`m0G+hQ-YYcF?OSHtNWfGN5J8K9XqzQ1a2GjK58gk>T9@J!dCQ`$jU>KHQVcZtoYJ#4Po~(>T;C-La`A#w*^^XU!=AMnM9YJejbc`B#>&Y@!AbbVFJJL&GF(Xuy1b?SSt0-sWj2VLhnHO>W_dbFU?3uYL4x^of#x6A7E+Ro&6wM>B}Z5ZWDo)Vi?AZ8F!#H;ZgQL-FVch2pCOyIC626v!f@0#>_I!=n>*VcFRyg5Jad(Lr5s?*>n`xhWH82(A*e2$#dXLMtd)5;DIJSE4en0el4Bc>v+VR2xQ)K-X}8MX8MzOpsm5IW;9UGl6TZrw?51;@WK^b~0zz*6_kZtJNBEzyYf}*%fx1h*RQ9ju3r|r%=`utn93Ch<OTm-%S`_+_g~2#><@(GgEVR8;g6qZFX`*^^>q_j;Q@ghzPfJA%3*n9oh=hRstE&878z>dLq<gJx60W<Lnfb-dRq%V-aL=3zc_7WVmCQ;L15E7inq2c$kp>-Xf7#oVB31MUM-m*dFj>7ex(0w~u4Kc*ElP~P(mJ>yK~k^&EwDN4PLJw<zjM%e0-a;EL`w{vvpb6!YO>xQ9>&5f8nJ?37m!@{BHimreK@5o9hg@K#pf>KY?;OdQiCeOa_1s)6De64eZ$+){KcXK5>)72xfeyT=-#o*)N^J}4*_|$on16UXz(EBqzPa_0kMbsE^xn^BMbl8iiM`O((vWC)WEvcp1@OgoE`j?cYPl+p3Z7GKjSXD1`%nScIKOIMl-$B5ddfwu0i55vm+Mz@iQtV0))q4+>4O?(@>N(V%*BG@ePhRt~P;`;N9epa{gcX>fv16NHxSkB&$~%xapd|23s{{ccBN3nWL}eGmNQXHdVO>MmYZhm@fG8b^W}rLQ0=vx7NjYb{UoIH$i!~L5eed_YoZJq>#u%%aarJWbbznDjP6)k)~0mkPSvtQ;d92oYXzn_JjZCp28^it_|UhW<k7b<3&inK?48vd2}5^)x6fpzHxw8D{2NU><49iLo-Am7_kku>n}P{69}<IE9}?ZyJ!;2%BoZk2gki?hc^#vJJ3DKYMH#T?>EdKnG&I#c1aLnp%4~M-hqB7=rqo+pn&XIa5T}us;Cqs^+R706`{-G_6YJ9@zc3SSk&6-t{+4=o<{V3&&Km&BhK9KjxX%|fB|t!llqc0mm~YcGm|fAaGN`%Pl2%5)A9M3$PPY6N)p?|5Qk+J#Z!gH%BIbHKvX{f!G>;pw~rptRN8yrS!Bu|*lZ3Cgw2i&_(I2OJD6ccx93Bk;P!FTi3DC}^NJ^#kew)nkzbIk4fut3nXBiXjfWqD_H04TiSktm0sW!RnqBBrQzTN0(97e{!N`s|#4IJAxKNFD=4~~XA88qYKQ*s9_+CL{7=nvNh;Q#$36=gHZctohf_&v_v*Zt3-P1R`&T7nC#)7I)XZQMx?2ULK`m7k-{kzx&Ffl9%dmMo3r0S%Hz?vrF8tv&U5EN2wRs`$6+VH3%Fj7GVS6~<zq9FR(78Xk!v)|8GtU-{p_eA}~74~n%NOc|TwP-jnA`eKEAb00G<eGan6GTKcd!pyp2^~)ms+5H?4%l%N#XTuyZ7I=a+n9y`KUOQv^E136gS1Z_sH+BrO^@42K|k{Spw`%hYIJlgs8%Kj5*`U3&_A^2vur}m-;6-9LJYj5ro8^6I#_uZhOd-?A-p=65Y)o3Vcf+e#6*XM$g28m8#*n1#H2}9=`8rC)Nn{nOth)s>VGyQ<A`;$IJ-qUZ49hc7Sbp!Qh*z?%%>Bl9iWbr(IR&x+Qd~|g`pqqf6!rJ3zeb^HBk;4LP_oN1lf8MD+RlED$pk@4pl-lL}|LP-%geCROUIVro~*`g|%OdLcx>|B8WA}aLhGw&id4da>e6o)Ff)O6j#w7OE?l1RMM4M*I7t^*!MKoG;nj8OkIjld0&wKVySeM(@sXa?PHI5i^w|6^KYCu#>H?&MBUTQpf8+e$}(Cd>z?F>+PVm?rhv@4AYuU;AL*aNj-}@XvUeffGI1aE3Dd%<Bl8@oTjibq2T*N5t*QGT_&u6#4exVX1}0Mf0Ud4!w65u(lk<K0Ahr)Vo=<_{%{e`+f9V53QcVh>q1}ThnD29I#5b`dohhIwwR{xzIl?M!)j6e{qD-$phD`--hjgo3;WS3$zpL)tgrVi4^`UY?RA?I36^K@b9!KR}&~Rfqh+*25+5ujjQ|kcHJVZ6P*$hXVUO|xEd)k1y@C@Rvo9aH#*)|}9YM{FMKCw^AE?Syho_a1_tX)5t6ku}wnRD>Me~BP3R1&BB&Vq&=GpGsU9b{fUQsQR4RJlabI%wmasB?z4-7pk1MccE9pel5R#&E{3@H}W*)^vfAU2HMG>}Cca`kJcp0AhRY39>2XdVTgrn-?Ne1=!|8$A%Nw1_kmpbm&k58+PhX1Ypg6yUSEmDq2!KAk-0y1pxUbVjY$=o`&LDHm5_{3{ABKy5WAaWJXbI-mHAStF|>Vzd{VqJ=VsgKISpGt{2Bf8xpfEi%3lyun12;^%H6GxbNn8gPsD8NVJq#UOuI<i?~T0u%h<C7SsU}n2({L4Jg*fp^OIsJ{gXSK8|QOaGR8)!AJ=28ide(@oT`Nxnz8xSO_r0lw$XSJqC0#uqA2asAA%|oZvZsm9wCmo)Q5W8$>g{<k6}Ld19ssXE_y16K$!bs;m;oZe>DxVYcnKDFB`}dPNC`qrMIEY3Q2fB=buV!p<&(<Fqc;k^m6;^6PJ{wdcr$1w|Pg9c6~3YO$O@N<sD68d5jdGbQL>;(5`n3Dl}AeAW$Z3Y|}gmb^iwBI-|)I=WQ{PZ~$-7={pkwblQ$5GTJCVSj|qS=_A29*LrUXR;nyz_K%!FF>@k2sz~pHA7HkxU+vAdJT2sNrJ)A2hdJ}Em9H}%Z;sB#$P_b+Y*<p_C23<ueA2x3>_a?QHFK#6fh#rNcomm!!tM8Z}%UJHxK`;gUm;vVAPM9=rR2Hy<!E<N^yx!LB}&ado0bAM1O&exEK&9tYzS}&>tYV<qi5|lTwbh$2e{YvcN(Y%w=FX3%6qpgR>kDR4_8)-}oT6rYS7F2X9sIh1Y82p`Zq!3J=Xx9}Aw94~{t%H6Z;KJ;y*WgGS@BZrCoYAR@`@a!%d|tHg+Aurd?TtdKB1ww>5WZv9Q<I}`%`mel8MGn8u5Gq}uGgw`;@smbj6F@E|_C%rQQ?8-s|rS_t>@FaKz85Ao<MozU!+rk@qzOb1CHb1dk$|FdfYh%#AoLs5agUhL10?04}*^lGzwt=lVv|E`TE3r=j+(6to3G9mQX|8CL&m-83R#rE2FZ|J$1PW`&5K)1G#9VwM(o+?auR;HaU{Z)9G~WGBgeplQiqSv2>Y=kMkKUi;EhDuwNrs}YfAaVc@vn<dJnD)=j}qJ|WmiA?D^Ujckyn?&&sXlkPX!b($KnH+U@DKz4_c#2SnP;8)bFb@;9+pO2|YZM(|^`tKe>foqBkA&-~WfDXY2Vdy6TI_{fE6CnCa`6r-DB5uZd*0-c9HVHAMLSM7X)3k^tkv{7Uu#Pu-pE*W6NmRMJuYgzeXSaL<F)&t*i_A8StjVs8DbrhHGcMKZWeLSj}Qg+8~?yXv(V)pZYvtLB*h^OT=y!Lo`jCD=00GO?k;W&AFrCx$v47H=*6vo1pOy#-)~QeR?V{bos3^w9`(6)X=Z`gdry_K}imRHCx_dp0}_C`Q-HK+5r|ir@ToRaJnXL+7}{;Mbe(=Eje_j)tWZwr3fS!8j*SJ4Z4~s~-<vY9Y_7w?0pPPOVHqy<}p$Ctd|nzp+45M_3_kHLFLg+Odkon=UZ@59UXk@L+O#RGaagE1taZPgT?X*;H5bTU+<|6U(OETzu#ewm3lMs6ghc$x?qd<;}@g%b21kX;bPJC<ptXse!VmKG3s@vm{Q;sqd}Lu46WyCp((!R$@IS<OqZ|o|4UrkxA7%A7d~$l3ksV<VeK$r!Mslq8!tmDEqRIS2YotAUWYWK|m3)^80!sTK(n*&F=#z*`Y_dC1ej&eafJLUuJ!pUU>~Ou_31gCz3LPx|*jWnX*u@+1Jl`>K&506|3m(#_&?7w>~I%M{~8@n3OcHY%kc8rehw08T&M|x4T||Z|h#KaHxb_N$KqPbb+onrpQ?w(jWBHMpxuO0VTN0MbnlYJuM=8>>Tjr0_BTOKx6zyHxkh*cxxv7uScgUpx_$t&U-Un*Z#+}P<K$F>Z0V4X6rj`yT=-yFo8&Uta<_|^h9n`3e@}P6V-hTOR_qeDOwjuX~&Kils#T337psYi4Cv|ny=zabhJ;r@chXyj9vi@#*1Jb4ec0kT)@lYCoMYbysJ$eO4m6a@NS+16DyQ1EH1Ka={f1yZ<x9p`zRtV3KB-9q`>#JEfq$-*0hlIxY?pS^J@eOVw5!!`P<k_5L9N5ezlWiq3rKRanIZzSZFuEW=#$)L)K5ea}Zqx%&%cnKWG1CQKNp&Y3qI7?uynbZP(zEZ11{m3r!Pxf2#N?PF2vvjHO9ZsxI4?Nt<QZu%aV;W*3FHjYt~^7B>ESd%B%Ypb-kmIWkvN*%+gYib^LE;~*jDGg&ceY&d9P24J^9XzLbC;e3ZILia8S-+<mZf5y4@|KTgQrKjJIpg17Z+Jr&GIlH)CZcyz=i^@afjf*n@$0^|!27y}36s3cypxG&7fDe0I|M_}oagJL}nnQ>L*r9~w+7>0d%#Tm8(w&3H;m;y5*lCMDiuamvGaoH6q?%d^K2K675o4}^+wbZP6uZ@p)f+%GmTZelS{Y7?qT?P`NaIvmnKT6@bD+I|3Rq+?+UrnR1H1*KsWPXU#yF-UcYSpKRQD&t2ufU_Q!9m!`MwEp&lq-kmlvfZ{P)8w|KoqeqCXU+dt@L7A|4OZXt$b<NpW}cf^l%ip9+$~2+c7(pSLkeAF3%R$kp+WKg4$E2%j70n$|&j0dSi)+#YDRfR(ol!w68Tw#!I}9@C?;{Z&`@f+RFBK9tn>(&Ft#tXHpYT_|ovRimte#+~~tCSv)Pd40D02%ofcCZ$)W_na__jU3}0)Y*VsorSi9HLs}3;>OHV%?ACkkjh(rloRTs>2ANO-QjsAFyOj<?fTt2@KJ{5)uYYCn`%qN5eM}dKN~6Qs1cI`Z3uQwfA!nJR=!48wv$?SX>gFyYnMT;)FMP9w7)TKU?hNR-7be{pl8Rg@l8~@m8hSTKkd!0L(22Wr7C<JPPI#WG*{FIc?j*~LQ9>#{Ge&0S#)gVEz^cnrUwJb;&r5SF9t30=%iK$#0ZS~32_lPFDgqeOrh|fw|6j4<9r1PQL2gop~yYL@2+&0r#Fm2PtW8GW(0FU_sd@ur17K3W;w4k8I#hoyaNPdx$J}B7e8jXi{8vwRymZ?1sRJ0hRN=q<_=0Hb!Xz0Jm5o3xIr^n2Ur4*46hZKbvG<81S937SEM0jEoCDQx=c7`_jU%wXNxkb6izW+!j`l1uOKndt|rKL(SY1lA4feCTX&-<^V1RAI+2+%d&H=cCn9RM_{7BiU~!kT-Bv0N&4uu*9HrGoXL-Ld+dmv5Q5d`!3{Z}j<>t2~BEu+H^D?bDu9j{bi_*753YKVXjL2Cqc(BHUgx}ga$<nOJU$nvy;xsBcw!}X6ITsVCC=I@9#N3H!FKp_#xQ5GP9}&UH>8y!=dYO<5H9PT_F?%HEYUVCY-n^31yEQUY{MA1g5S?L3N0Cf6LCrZf>8woT{|!=CF9PW5l0LsJ<tHxt;Cam>M5xbaY=JMKl$O7y=6t9ye^q(eD{QfXTjczgKKW>7_5<0~$PefsxYz3z;s)Wa^LEH(9>Nj6-==82FNJlJnAI!FK>JDepb=DOn@}swH#{=YkoyP$x_8QH^XBa+(N>01QzWP+t*6XtJfrR*hzri~PVeLndq8WAq}3b+EF!gGsN)#l<N)=aZvG>ssI3RV_2;zaAh_9cn$ML%{PMZ_jVy?L>IU~bLMZxzRYF0?vS0Au8{)3<EHCol;3)8Bb!Rur3U;(xk=#Lhdx(dyQ2vX2!{N&cT`DGyWBF28q^8ihb$n{=A1YTTAs~-Sdjf0=OVU(CNr@+d12x0Kx+uKcuh%;ht;{P|J6vsA79C}7c2d56kI*V-azzgf6vz}>`xwJuXTC07_hO^mFhy!9g8jtcZ@(rkl-1720W*j#0s--^9AU&YrK<r3y{t(?mz|v&i(Yb4YXEFrPCdGxXGin3ryxYU8$>EpbIOgwS!^Za)QYVz=qOXkM2JzC(jWxjsF2V(!oU@ZAiW8Idn7b(zn#VX^qu_Ph=a?vb5v~G*p1~Tz$b41yi01Saa%O*Z=o7B?vIV3Hft6+_%J!Zh+??n9QWzMPrk*COb7r!GezxRZa?D>mPwxb?4)Coasog!>_!EES}61DLMD`{<F$YsIC6vXxY^u`xeKHz91$4v9Bg7pDt{^@aQMFy#qmQ**}}7_!<_9bDn5<pHbjGE^_p7yl!#uU2`yNXAMHA^fA#?la8Hb3P5s&(z-l3PjnhSm-p-lT8n7yUY<D-(c8wklYLwDcs-8N<{OSn>bDUY(_jm#6?0*J9L|F20aBijg9kL6K*TG$NZ%aOm^V&GOrq|`1Nrjjl4ZoxWA}&){M23`8H&j<^CET|{4cHEfQwjP>q*>I(B2uKfp5JL2Oov?xoL&L_V|P}ui?yg=TB{RrUKtC(a}@^d<C|@16MWKvP|$ai5lF!x5yJ_@ksHX!8>Viqng2ylESmWsI;EP;4{0tda!@$Vk5lU_SPnL}QN&$4$a?VXaFufv-5tqT)i+}+Xubp#!6dy8^Nb=&yTKS0zu2}*KDN)*@vRQqXsY}58KgImGR0095jveHU`X-YtzW99YLDY)jzX`1!I>YM@X^J&-l80KaU63>R(W+@VwP08hQ&%9I@U*Ja#Z~=s+34rZS=}-4jE_Fy*7WHhUT@+@akYTb>3-D;Rs)nbif4Tj(1{y8_TSSd(YmjxrI0~;|J9zWU-v@J7R63|KE>xiMhRsiwQwn?%xFtN-E`rqkLMOIt=MT*@47}rrri{7t%T<NABrKwoOfbKmCnFvH*DmGJH^8R`-z-Py$e7)qeR10r?&kbxPwUgSX72`2sR)2hoXiOo=6l;!!zBQelS;4k6^>@j74^SJJrP;DC)dmSE6lI4pRyX5MdcTV*5S<F0{|9~SRScsdf4J)i6j;o)Jr=>ZXd!E(3vI1P9mj;BdM*6JSRcD*r>9*RZ@>50V-h@r#}oK2JKThQl%X%G{zOSz}?p8CUag^B~-S0p%i8G*@jJR!mkyRZ6Q4dtytv}<1Q_E)5{?4@0lEY}-W>^?p6*AOCH?mcKi0e_#7*jEs_Mc7QE&BT}ngF(J)Kn$ksICW(r>vNJ-cN2&yeLloU(K|Ld@xDWXF=5klOkbiWc{;u(9})mOkG2~l4&0h~KQ65kTOi7_&H}~XQC~I`OjGk^Jt163@s|`7B{3nvj8eB58**7!G4xwC;@vF@N>mk`^OkR^L$+jMq|-qH?-h^iy5)IQ)H$^=5v3xJ7(fePlIw`<gpKOHB!{P8=+K_%Y4CsHkun92l|)d=cLA%d8y`%~DYF58N_l0}wM46=M8d|pR^JnyiWBGPbK1iuEnUYh8r~^s1FGo(7=|_-ui-!rA#VVqi~aF*v3S_qQmo8f$UO5*2N(>0aPSj~Q(?RC$D_<Bjd)@g3AS#s6C+ljkjXjOH}8rarujIvSClxcXee7Sz|+UG-+M&68_)Vz2|R5QIimw?)7Zc-*mgRY7FA?&PA;HYvkK|~Pc?#i!u(;~2E5t|L$l5aAKGF`&7)%gHlF!uf9TtJNit)vde-1V^(6e%O<cg%Z4?ff)5otew{C*Z-3Qlb#HN694bY>jHE?G82ZQ89RL%|AEL7DeK(!SY@Igu<Gu!P!#{~mbv*eeIFZAk4D3n9SNkI$Zwfs&Su$OH!D|>g4=T3R~y~-t0Oj%mg`NQaG;qO97KwHhn`Mpm&7;Sl`t(Z0KU1GKzBFl?~t@VHt4b#c0%G8S>dKMA6kWBAOl;Y6>W=b9HSEQ3Oro$Coy1ZjVycut3{rPB&a^A2-_JP__inIhgP_u<+sRth8e++tJnrdYaS+)#J*9a8;2J#mu&Du=Fk>G@ffMGxnP*)&Rij#pRw$oInJ8gc41q~W0I~Fa?8?0V7jB7^@aS3<o7hrb`8vnCut8UqdtEwc^kcArA+UL3wS6Ml{v=Pv+m@mbWyE*h#UtvwJjd~Ixj^<2heyTt?>Yn-|s$~Vii2jtYmQD*1Ba5hfJ;<8#__Oq2;~v($0wLk#>rpSsq2H}h%T)j(!^qoLKgOgJ;YRO(@jvmfR)B?r1M(?egRyW$n5sPp6i3%));hr6`S|QF|D5Ko3-ZPXo6FIxUA2<M{UX{TZ41QUAYra{t6w2ty*|CBHVlk=4Ju3iNK_Be(8cKJc9LUz_DZhLM+#W1c!*AZ<+b>sCe<X9B*?qzC3?(l+^nx|u1|r{E12!enD_T|5{7<57}t<#w9G9>rWmr!VInnm*ih)$9Ta~!ZOiG~;K|n&Obrn--W0ku^*Nds%9ng=HDT+BTe@1J_k9(pl)zT^kC9%SG@F@<0L^ntvCoNt+7N(NWoKUSYp``yXxa40f3R~Nv^FebA%MZn;D%xn9b`ZoCe&f&16(*a;5boB4V0q-y$Ld<BEusT494mlbd0ms88dZYJE!hN-c?3^p+OaFL&)H<fqjP_|C#J^Ul%qjwYGR9XIVl3T2&z^zf??^Z6s+QMJ=*erS&rvph-r{-r+=jp%!SBr#a-^kAQtcIA#R^=BX%*d^Y6%X-?IIg_RI?!d94K86KuFS-0e^cA2ys;dS&tbOuXk8zo<e)>eh#0+|C?$K~EA*Wwy>#;59nxC3~?*l6<-hHSO$%|C<%Ac^Vn0RpW(98bRP0^?x8<JXjmCJ7>{M!7XYN|zv)9v(PJ=I=BAU?m_%gH*Dm*;r<x46$k(Cdh60PvDTAhzxnOlUpKphWu$R{Uu*Zo3-U@U{+CPEjYO|KY_$ijMZUkluMG-cyb^XZYF*-++5Z2Jp<8-L0;=Vj_n>lRxp~4HP3$SWIZ!0vD$hk_!ydLx9>CNs4fKIX}YJ?0=vF9wmQbaM~Z^;23me98gm^@!Kj>D{ldH({nm^>Iv05mRs|X^xlJN8x1xg`TYLy-e(W6RWZm#7$w`7o`v{pv09a>g{;jvH0V99h{8bRF#$B-|P%Ru!+c<#n<afEfQ{84D)y--7-KGjYakM(5+7<^;p>P4}#~cb~3%@XrrU1J>Gasve<kIn8^R1b`;A@6@Lmy2Y<d3kA8|Suw9M}@EKMTqg$zhy}95OS4%?O8(o3v0?&lCq-{h4o9odoUMqBE_bc{QLWDQXy|D$qCvmx*JX$%8ZZznXswI&M-i*WHTsxcXQRebdB%6Ry~OSX#Gn&#jnuKWk<n1HlP&_GwjiYvZO`NOnT64ISd6H$Ao%N;2BHt4)1|B<1R2>?l$KLPqTjNs3WthcV1Qd|6sOQx@;%Y}`j*v#m2Bm23}qsfeJ;`IX%}a3lU=QVjJypTtYus42KZtr!OrCG$1<A8*oMddKA;uiQw0d=0KRQA38QN>nRY6^5vDP)Y`d?(6TTGO3{asy)#M5N_RJM8kMYz<@x{^C5VDGU(|stBY#Bp0n2FD%o!oO4K<5;a01@ZsAl!h>6i*FU>W$bJl`P!8;bj4)g6vBb}i`&|MQ{pFiFs<DN0gO{1dq+OCQ}?G3Nx%UhC)F;0GwFW|gM2uJN0m%&B;052R=#<xqe=R*|0Ky=jap_0QLy&aRkxJ%@%xEUW_vDE?qZuaz8>Xj*|;FnpO@5_B|a48#|D-|xsD9j>Jym_QfPkKsbIPB%C6szm&3;RUQZj^cyE4gTHo&m?!=ffNfcB$jA;3R-4c0i@7wv4|=^Uy<dUEnX6bi`E8&w@d4BVyA6Q_E!6yL^LWnYx$d7dxMdUau_9x_Wb(yN!$VXGpWB`mKlAN?FA<kgnXq6EyWe{YhNhI_>@^mDF&@48iV-xcArVUHNc!k_~=;hX4QCkgj~R$rGQ=Y+Vf7?VU#?)klT{MZG(amoXrA`nKagqHr%3xi;hI_3s2W1&uu4Y1IB0Qp4Xvi+`|jtYz<Q_td#E7pyL0kJC%L{`ewiq4$&TWgcWM<PsEJFqg^mYuPpJi2)2iIeH#sW0`{5B=Kf>J)%#hClP+MDYK)OeVb%jErXkJ5f|EM-fqVl@v&z#A(P`o0oM`<y|KI9n72Ik%$8e0b8%1MAeAp2zEiB}PiCfB8)HCkKfs}w2#sClc1xoy*yXj5QJw8c;7i7;lgqJAaoXzKgq>*f?ovZS;~p|?3#O52Ml2)cVG`z5gXl0lt1Y+0CdHV+kND)I%~oM~3<(-6B({i_X80t40cWeF=$f3<w8^$>S^9{>SMR1-Uy#N)@kkS7V6|$mupDuw*;H3lG$PK^gQY^l6hXa|k1)!3Ikpb6Mg`&vLa$rMYbZf-#j%+O>BV2V)iOA_VPx5WyPZg06F6n3sD04N5Dg^~Y#xfJ$rVGgP0KE5TjV2upE$3`?QvX2WHSZeZ$RfXp<}M&NuCQ$C`CyW_hM$LpyUy_AD4i#2N(IH!iR-^cCSI}On(}-NP(LBtmj5j3#CtfWqM^X7-)Zv4<ET-Z(tKzFYaAw_XbyH!ir!WlF|4ytPl>{)xwCL7|pQuz!QIl*&cY+tI+|q)TxV^InSJrHxA!Tlo3G@Qi4*TvgHH~ZpL7=0)KaG-;Uw@MUJ5s-cYOWi-yT^U6uopLX1bo0A>GGI2sUb3^T;Ot>KK3iDi-_<NhQ$AFm3U{4yB^MoALEffLGNx<Jos9BY_rT6@iSUokxfBlH}`$^6PhUEz>m?k{z(5*tO${(1hE=wW8@KduRcByPdYbqkF6i{j-JibyOe>U!Xamf+@|%!}x@2ze_ki>B-Fi_}I_?a8|tE~gb#Ih+W#o9d2iI^IzW7xmBtPgB)~InC~NGg*ikwQ67;0r;MSNj@y}<<79S5x=JH!^kwt@QgLh7I@D2p*DjtWh<u~|At=lZvi&}!S=l3m(AV{Jyijg9<>uV=R>PtNxnjk#dVDtqlYr)p?uF&p)?QjPpxXHhrhh=(92}X##rmE?zDZjtn*?>NjJ3&*=P-%ba=cmguQ};R6DeWKpDv%lc86*5S|S$OrpK_7#&#}bC}lVi^O5zElQ4S5_Nkpp7U+z+kms{$iw4Jks<`y+<~h4=LR9^rje>GZ2jW1Xv(J;NoxHFE)drgPHjXry(f2IoqCfD1fFlF^9eP}!S?bBj3{|rVLxKZq`T&brNz0ik8-X-$9b6YNqrpY=THW;ETl(D&bTM}@efKqLt{vuV!HPKT1=;!iPfr@mYm%<750`Fq*uX>IW24jjv*C}2-_aFD!A0&<<KvI6uMpQW6M9LAq$kLdBg?zqoVIP(^Zf2#&$`_V)u1pcQn{QO>!h$S6XhGG%ahKwofzOS*Z0wnK6oZ)D5fml(b_=q)1+!*^JojY;v?Uy$=~~;i7-`yMjR&knWW{@9FPn9c*q%+v2Bp@iAaK6)bz7Obfy|1)Oo)k(**X>JK#ZGD-bTA4ZLgk?w>z7z>nMl(0p}thAFor??zE*eI@5S4*^mR!l<cg{l8k?LG%+k)wEy0XDYL6w0ASDs@b2Ho;p+QU5|8>922UZqR7Gn`%0qh$p~apNk_3Eg(#Lrsfh0Wane@>(BP?LYF@jZ<lOpa^#2Rk6pV1OfT4HR#22^Slp_F7r4(NJH_%d-!is|<Dg(l6|o2Qw&g>?O&eZF*-cSxh9~)!2hG(6mx6Y(aK9H^>G*!sGe6ebXs_`MF1>sxNyYfSMJg!6M?=d?mH7wO>xMqi#&}SbV-i|tv82Ym!&ze0@>9Au#XM388iY$u-cn6yvDh*t<x><ivd^Gk=a0<qZ|O&;+=i^3d_(%pHzQtW7#g-dDRg{T8mD2g(>?HY4rqot;2XL5WNA4tDu$WX7hJ*Y&+Fs?n?7xFY?1&gr%+F&gU1P+qzOb9_GbD1F&&?S$pt4Gmx?vLZExa0QTM=fEdE+R{o#AZ>`Aea@YHQmKfD<j>9`!J(xdx=SjV6O#+B62-VM_2!nGhI%vFO}T?1=CSbT<YCbzhVlVk)3I3lpc#ws+SS>U$=-$o;FqL$1}z{q-EegrozUbrf`@Y8JXl~V9z#cxk3E7hfmRhbT$mAKp{sJvOom4MoF?HvxRQ!VZ>h8&#|VJ2=!aEL$Y$WUGG$g0&;`m~E}tgNRY3oS`sHpf+%hafKU@mA27J<ZNL?d)Wt2_T7cO+E5_XPk5DMbJ1xX9&o9jh&4jCFYYAyf#N<UX6fnn~d2yA3ZQ`TMsz&pTPw;n$tOO0thSR+~lbv@H>M8?#m_dHej8y(<<@S(3^_(zE`ENArywk)n8~5Y@IKBRhV*t=8IvD1Z6E`s$%xVKG};2Kc%1~YX3XC*g*ec;`zO1yaVIkP?j6I_&QSjkQ!STMeP>f2SZj0>>6cGCquBE;n4k)nV~Ugg=*Y@W#|~Vw_p~un%j|z>zjAJVu9U5cwWGStCDNEXwrErEa%qQ4K7+wi%mDKrsV`9m2RWB%_B8)OpY!}(_~|x%g777-8-ZHT(ndi+aMZjhjvp>4XnFa?9{!ZLbw=R(Wj(E!sBir2JUgA+w;jJxmJaA^)>}j(B>i7V|86>(e3#WWVlx7`Z?IIxbWx+u$RyJGu`d^D<1<y)pK7-`EdkTkq8xjOMWufYU(P;kI#W<*>pz&-yv8X8_v%kO<HOD8mmEEKWC3l;CBq->_Q>qgwq)>lim~(O4BlUpU$s7oR+8~AV3OG&Wt?eq$01$4h~8%tquPEmOStVjhq~K#^Jg2q23Ps7eE|Y6=AQ6U6k1JFsLZ1ymgGLoYDr+2Q^8gtT(8=q!y&biHoBIv#)#4e(ka-%4Mnxp3QsJ+4sX4$UZO886b(;Z)EQLs;ucmX4>xviaMOrrP55(PXJEq-GfK-IIhqB{QWb)O&JQW90T5gYVdqdZv>6R@@p`XSDy)@DAg=8@@<tt<zw*ennXI+@>cfZcHsVIqPXrc`7P3$N{>@<A<GOC@OW8$hiP0|m|u{cA#zaa{wcB+xasE?2npC5@O$652D%g}48tmw`K5JsBnB8yZ7J|QEdaVjM)4YpdbC>rI^BRut6uiXE1%_!sdYkw_~fFf0A)-%5ez35{Z(@SBOou!AX%Xouycy95!9&b;1NnFJO-&esX3U%%>N=u4*__vrcJ{OW;ZyStB5MTBn_*jJrp%%U?-vShZk<M0W?Gjqv+Y-?8b6VS?BB#rFm<bkb<;cDtwB_b79K;j1YogRrqq3gZ+`gva*=9_^e%u6V{^04Tz*|@x(t%X<Ea4mOt5f-iT?yA0@$}S<XKhHzcM**?xbdO#6DGB53#fYbjKOm!7PJ_LJV?Wc~-rc>txMpCDr7=d!VsN?(J+jsJ{Yn*xDAAs9WdGfFRb(yD4=uI*qW=CSU{j;nxQeh$9LVx*2-B$xKCi|JJTtS2-ybm<-6oMx?j_iP!Zj~`=SwsM4Iv$(7W(*sm&*{Z_#&pzU{kNmD9HXR2gu@g{86Hyg2gY6t&8~`iVQ)rdrsc$!UHMqdXPoN}0^>k+Op5!9;CSKSU6Frk|D+*lBl_GKc?B_G{4AfFaAfRmQzb8P@sU0Hy`Eld3!oJ{sFR5t>bZ`gpJ<x+-&t@VfPf3atlUsEATUytO1WR4+GIL68yVLn2tA;}S3Ed<IhYu$MK^&fhzGN~XTt@YPG^iG~QGagV?H$@Yaw=3tiiUdJ`2--2v07eIN`4>qwqt~<&prb$?P-}M(QdQ1Vx1gt+h?TS;KN;9ZC@jMJnqXgt;^Hz(!p2~Uw=5dMPBML5smT4Opm8mtEUnL<vf*B;ufePh9+(v5D_>x7-qDOmYiJwR1UifX2XcNS(WJ0zMe>HD9PU6$OakM<x2LsafwJ7%n?v=kAc(D;7Vk3##K9^hJVUs92<-ptPjP;e{DRL;eU}}6e91e*2kzl>UPRx)>)LsadX|hg#zE(Rq>Xme4nP#^P@P;hIjQ2Y6eJ<LPpXX)_}2E$DbmiY61&|fe3Q8f~~SJWXN#!&9HZcv2`s4=_T4<P#d6h%h7N=9(4TLzqox|4JEV>qATllubxQF%$;{S5jve`{c!fB=J5*|Z{d^0s};|l0FvE5!dj=z7%h0wOx6jCL_v>DI4oVm{L_h1>l6ubpaF@JNACI5%jNMUl9H%*Oi;yegE)Q1wz}21IK$|03Z-RTNk&$IRRR%wr=e__V`by+c^HxJfNY(eB{j8IMGz}mAUf{5<QY>vz^qX>&p4igX}0NllDZo)v;pAch8;t3g96nNDSqH9d`87wk(KqT(@ogr%=DBtx6I5O)vUnl8|u-@J4-&TqXxg+IbaKo{$3Qnhhgk*G`rP|13-0Vx@CSU&Nkt=or76=g0FVoZOM8w5jaQNRh{fmdAbP6t44hsT~6Elt^jNS!zm$Emy_0vQN>*q&7@|uf5wpzES#~flNuL^&}*Zut~Ko8x5Z3W=ohioS~QcvT-B#^<%5GQ!(fIi$qf%oMd4P(8Gcg|RP2`9?Z_-dRF3LE8<6V?6k*i~C=p^4N=djQd4ZrVg1SCs_a&OLh}h%`tTYN5$f~`GRzU6}E09vAm=a@eXhSQbZ(8TD#H^sKzEj`+Y_CmyyCQEH9g==83+hi?Osz=27egZeMp?fiwOv;*k|UwyNn&$!lX2J^>=0UO(CGde`x~TJpaX~uOdT!Zb_p!47hjB?<bX*YC)`JH+mD;8X`b%OM(6X{3xw5g{$sn1S!p_;1W`j!F*1haAqoN7b7ZeOO&~ywm&|{Po90lusN`3&7BJSv#0ZS7OsH(D+9+e{(=yxiII;x_bQVy)I!qLZ$?zn4S*DY|iWHGR#MSM{p!Z5`d?SMee3#6it#a1C^i@R|F{_~(O5V}f@`DH3qYu;=!2E3o#QETuP=MA%P{8pK<r<XVrY(A~^iVo07D%-nwAoh3ehXbTwM~nNPG`{8ApEoRM#3x@^I-b;@*|($Ac`5ax_sG5OE>5KXN`dM;Qv4=@f?*&C!g3Xaqqn%X4rqh7`C>7f?Hbk_LRKNCEQ|!8w#_5dWm&n$wyhhD4)AjKOJasu1ZjjrYA++Jt4a>x!+fT`<Mc{$zU7j&L`i(qck{mPQ!f>vqmUK2o>O9@VR_e32k}}1jSj~dxc{AQ92cuJ!vm_a?;m|l%dCGjAx=)8rv=BpVtxUq0fX$Xi*zxy=oQ<BQZAA(GfB!K*rKzwXwcwMj^9@i!sX-<EO;^Vix2Vw134mWK?@w$R08?=~TmoH%<565dnbUox=nk(j*g@GnPuc$p)EQD1u-}rF+&JI(6#z6;Dp3O%8^iF;K(AJZvQXqe=&_6v!rt(4_-W_@Q;N6&>l|=znmv-pWI6o0`F^g99+*(pcu=TevkFz%oMt#5yG~gZRddDySsqX2xj;!WFNFD$4_NuGipj20a|m16M!|MFtn>%rNKA6gPDn*$kIiZiF+B-{76%?l3sCvxIj<=?ARpXG+c_`6hT-R*C~=X)v|^032Ltv@7B(lM?x-H~1xjAvE8*XXG;4c{mq?G4B9-8nF<0U8on|7~Un(ggz}seL?H7w|KdeFTLBgmgnK$qi$9Ueyw?wAsq&ArnRY9QHFkaagY`=TRi#jG|5n#IMj9l)%qWv`ER^wv37|L@=Tk|L-a;j>32W0iD<ww)puvDwm1VedV>M-F|Jlw0faunT^}D=6JRQGn9otkUvA<mog=-B7$4wov?yR#PEzCA#8%}luY1mXp1|TG?Hx<z9UxV1z9sUm*%!64)0m7o3yiy&5@*%Vr_Swbn?PCOzx?Sq@Y%AJIy1CAvkm#p(?g~5%<Iz2nA^)O1}i<tLNiftUNv|AL|_Ls=o0Uk)wbDvGp9n;cMr=JPCaX#N=yWa#Fws*v?tuU#j{uz9U8~_A88P@9h}|)({=BWx*JeSzl;_ae4>+L36@H}Z47Lwl$OrXB=Bbv4!w!|gzaIjLX<W`|ES_W1TzvwTO_`n-uI9JPELZVwVa$h|3S;!($0Xn+*dYxZ!=ld3TlHH_e(It`PTUk@eRr!_7-rei-Ytq7IcHH@*B<M?anW-s61EhKa9dxv0Vc-&|pTWS!uct#@#E4_cj=GwC*Y`XnN#gudh}s(@F-)ZYhzhAA6t@CKpxHyhqp>Q@MhMLT$O?d(+aY$=q6mH9C88Q3&<ddLc3{(-y)&()er3=b6*9)b{}}T;R!J&+?h~z;NBXhc7^l6BBwCGNud=<;Rw{OEfVhvz~t$psFjG(Q}>ahwKRu(0*_M`Apowpj@d#+FHHYUgzkQ->|NENHb`rA=yjZ!RC9=@x}fw%7`Jg9Q4KZ1Y-)+O2riEnE{R+jXs6j<_?#f_3&&=cI9c8+~N!r2`fjIm0^!kfqAkb5e1GBK!m`a34SrVK*vQnFe`0bb+I_Tefp$S+BsLL&W>=Q0i1erL1Zup^+L--fvizNrtJF3LD=e>-b$Z4umq3(KO^7uMP0j6SnjSuL#YALt1Eot;6!0qgpWi)>I1K~_&TNlFNVSOz>qmh%e8iRry8(##vikN7|6+U*%lUmVIGSO;b=ThKAPZq05=+J)p-K^MXH5IRsJ+Y75&_9>4R$rKgbxbpRE!cB|qzd?F_#w@RVL}$peN1zQ#zIy2|T(V13^&*SO>Mh=eM2RjCvN<gLW`EAW%lJ<aXrc$n=<X8#Z7yk`o~r?+B9lMZG=naY{+o{@T7`hNpFQ4f#T*uk^;UUfc7*Ts~ho|HXi0;(g5jr>VD0}v*tl8{mIp0qz$nsg56C>y;bJX2kDmi|XDGNyIiM%1%mH3%~(n{B6s^<^I%=eO={ttSkWdi9D&cu>4h64~}%;W(5I&i2SOh&wMX;|eb^?w^7K%BHW`NV3R1T*C}HkGb3-iVxz61ku&X-%-t!#Ut&Mj1*Bg6tY-`s?}f&dC%?&;9MR^7y9RtJ%e>Za6>GZ!9jKhT{X&;1M}?*@yyP8gv1}*VLTy8Sw=-RPog;0Lqt^}1zcH+3a8INihrxE$ykca9kmQ3S<Ol>NtdBpq4_Mc%FCB{ZbdC;1<~P2tFyt1(wUpDn;H|_5vmlWu4h6eO-L)<1WC2f@-Z@{2rG^4V2VdyivWMuOr-M0Cv&qv8GQ~;Svl3@*r<X%xoUj_aCF>F<b##{SWGFbr-(7c)J7MZfEPh&e;Gt05ri{eahE9%OJK0kCRF2fo}S3&$FZjJ`w|q85>Pj*zjfX-Kl*6k9L07`)2USgsg_J#V;0VUO1*()B&%uw98r9)RtjSrk$#s1i@#~Fr`RBc#6l7PQ~cGE+dwbqd9=ji+mk_lXsQ=)`-JSdOfXAVs@uEVdgB2+Or&pMojqgaHXc{9(CJQCKB<_IJMw~CW!$9zSa_XS8eLPaf{Qt@z=a3wyGsj=>kY2ce~svHycr(^c_h-akjI9<c3_EWY;`yCSM78ZWWgK`2AHtU<A(GA$px$@jT5CncA5>Tn%q)M9VOQyk!Z4T9@DWD5ZRkIdDYGF(}^srcl2bl7f`#%mN|lFwDw?~a?=>EQiUZ*8`73zu5s;$ory;}22Sq>W^(G>m9!#A;y*KWhn6@jH%u>G@vElb7&Qap(l`~k#RU~wW4;K_r4M$M1u(zDwHWksFH`ETJ$=!Hn)I<rKtR|kJ^ku~tT>p36rsloj)~1z1($H*bMQ-fI>w(~xgD@gL7lAObB19IfO1YKppLbenEFil0OqPv?gpY*ie9oFG(~&Gn<>}769DEyBtCWddQ0w7wb@6Hn5Qv`m{V(cX)>XvnADu`ZGQgM%z=-t_h|266!#WnbZud($knP6X=(Ll20$NZ8`=mP4GB>s5_B3^AFpB9EcKe+)`Yru?5M^)JxWedQx<t;Cd>0x2u~0+qg~!}+}U^ur`j#-PaFSINYX$eG^z3jrTBGxaS`4pM$fl4JOo5D24)7I2$VwvZubl4k_JAbBfuBy(gIvD0w;L~^7}AMVo&Tm(sDd1PHw17WN0r~>dDJA7ywih8;hvhMtk{zr)_T_y4ZRGUYN~+%9*B#en(_b!sYr1<TBfqMoQ{mYI*(t3=!!wK=NVgC_Qss*T-Icbyo;Z^KEvvMt>^4f=}JJ!h9D%ezr(qM~Z-#4xv$E=RzJEgd+2Td%yCoMjI3oCX?~0Ko9yYU0jFzhpv<*5>LULAygP2ntl5ePlI@Cg0F`ui2{`K^mTZLy*pz^h+$s-KEhc-r{B42-#+<r&&}R<O>F&6uC%t)Td`4e!PXj^_IwgaHQ&4ctrnp*?;V%ZVX#B7oGvoGyvefkYuxM>-`7*}O4!c2s<Gyja^t&--nvBYH^yww@$Wn2z*L(AMyF-$3<4czjui;h1uJi6q8pWoCLI#Qr?kv%3)b$<d!VL#<W9@@W}hmP{Ke3mWQP{cBZ7TM*PRr9<mb$=%*}|$zIuN`C@ElIpD+S)i)8Yge8uZQ2)_$`&b_U`43jn0bisF5u+DN^fQn4^aH;*Uw>#neHQLDWtY<_&5KWWjHQ52~+N|11Bc4gi4s0LKYS2aobn#~L9e}FO{F+&;#jJA<PSw|=1UZ-+)s4o%+2Fnp-uiUK)rN1^G#p=FZe2p#fUWf`?jLsrOlhEuz|EXpJO6m3l5$}P4|qjQTulJ6T26mho_nib=-@|B&o}^}&wHD`NZ_a-<MUHRaPxaSjC8V7qZ~KBplzrgBIq3SCW`VY2BN1`Q1&%TcO;rUAc`x~B4j3OK^Ag)sxweE%a`#NU)oTecj+nI&)#QtM3sVJ2Mju`U@|j`0yfM$He~rEf^_rmUcD?3KfhvVV+k@>8cYKrxYXDe<{k-E!dn|V7OnMrsfs_XswSHbiHpY0Xw|hCZlY|=WbMQ0D!DS5yDM}GK6WVmp9~{;uSeTDDVd_5I%)^J3z1&R_I=P!XL1*H6^a)ozJM-=Df_HkV84O={oPya_hJ@hw+tC|ish~huc3WI|2$Yp9nmsuD+E|Xzv_cobO#7`k}H~V*qFvsv0JB&6W>0xl^j}d4KcOA_1eRkkST!`_*(6rbb&zIxqF)-=_)50{L!1u601w$s?;!e`aiKvXB@mc4>t6+ZRe5}?%{8@)x@^(CljX^%o4k_`tTu@PaoKW&9Lll1<h&$878hb{N<c3bqVH~;*bpjAeqI`$v*2ii2yDP&9cmTju`{Ex}gu5<6_#|1s}u<(ScNc-U6a$m6RhRh5Ws+T3>FKHx0TX+*SbC0PTxc#F!^)f9Bv!@vex%`{VP)rCTj8TIjL+CZ`7N%B*6CLz7Ur+Y!pa+ijgGo{NHuF4OQ9+=>azG979_F2PGm|LO<L%nd8~{0O(@%}+N!!B8wdh8I(<g6E22!-wqC!#f_a6bmnC<nPtC{OIA&tzDrjvLqZ8UCnb!=U5ud`0etMX)mI7`X!ADSc|k9h1iUcVs}wbt8ai@Tot$AdiWlNjS_~1cLG295GF_pL}6T7fFQKp9X9B6fUu=8CCbf+GfVTaGzPAm5fMZnLJsMyBAZ0{Q^3|X_H33)l~;VK(l#w;oHT8<KV+!~E3nv|gGE(x1x+T2>z<qu<nzon*g*g{dKuHtb*dYCpZ`X9Oc-u|vMV$$5N_m4pWxg0@|7aTm-K%2f5gPWJV}|!z_rD24+)|kyE!Z|Hd2JlqMj;~UENo9b!AAB3SDh}3Rrye)anUP+(6S1e&xBRENuG;oT>)`AgZnT?Sbr_suhuK?0Pa}36j+boJKa@;10hS(PTeC8?IO8g0x|_R%u#irKBHwcqtV2jzE}A=Lp;^A2x?!qHwGj;5NBcB^prFP%KxgWUE103OtM_jcTyq-h0~iG=pwG3+;6=M$2__i<sS-Wr%4DutnlE1cNzrom<nO6rHbiYjzrHDO|!(#5Wjj)9zZ6T%#izVJffSqXO*i+`yxqwQ|5KdI66z<)XE}?>X>f^4Z5Qj!Tf1>VG{Xm!?fwZaONJl^?5MnVa}n{^gzN(u6AH7k)k8D6pj;2t8nA`*T=D*1@+_i|4rJ{hRI-@3$*!FvCE}>i}WXkfTG-J{uEr0a|;1!0HAy>zrUuYtAwWx!h}vF(CeP8EqZD>6Jc(=%>)48<biYgQfiZ7<><^Glb_Cldq??<3SX6-g&gJ0U48;&~TX3v79~{JO5(wZ?Nx9zu5#G9Yht*j=Myfs?1?O(tO)Ex{g?ZX^|<<{6Q<4!$q|%yt(omno-S~p0M|xej=`-Eix2S-Aw4Tsjg>F+G7>{#pc}jmb7S>A1RP{!vlxctI8Q<C@;q09QB@gFsuaoAgZYd?Pc*g*AX`B+0o^$Ngk@Chjq0{VN<W{sBnV!i7(u@z_{6He$cLrGg8>lA}OT$#Ocr<fdOGHIo_8vQy}q%p9vl%kmGfTsZvJT8-G6)XqT1DnG1*XMS}Bg-WkE@WaWNV2ghSW5!&&n_%m>XKqJFQ&JtK7pqt=vmM`8g(e=WbgvZ$L3%XO9L=a>;WrNr(;T)QpUi#g*Nem1v&TZf0Et1W<-i(H1y?BwsCxM(`nB9FF&SNnWDB66QZT!#ZCzFo1P86VEH?@2a0nX$^BqrxyGBiKu>p>MI!h_ciRNWXGm%dVG%7n}NJFPh>Jjad)8;TyhiPP|M28mwXAQCpZD?s|r<tczx^p(Nn_Rz??^P^8jB9pJLj2oz7*@SAawk=bIeI?CI_W@LjVEa5GROLabAHzoeBNm;4(lb&O3V#&r)d=of4R}B|Vu3Ei-{=7&Fv)@L+<|A`<;@~`vv<ydBSy&ARtD&Nb~r%<xi$+Z6+sJhkC$()VqKA|R^W-WlGe@mYBDC4iPIp2i%^YKRz3OeS7r12msA&`KM6G}vNTK*N(N6O@}-7$X70JYKw&JGX{2kK$Pik)GgsfOA*sX@_wKU8n>dtpLM&qqVxtK>EX?^M5(vAzpn{ZkSNU@&rQsm!{xRne=v$>I&6P0kqXJ-EdJFeaGW9qf1*n}0@^8LEzFG_DTq7N&-fmWzRIgq#6Hg?ixtDb$!=?$TNp;U3T!v`oRE6TZls$vx72G5idEPR5N?UIhB-M;?qtVdu@10vFRhgT~lxr%0!~3JF@bg;C^UL$q!G{wRk7KSWY7Q40!&n80DjF9wI3NmKkcWg=HP#Dzh7<JkHrZv7eyPQ6QLChnq{!druYj$df{@d|GuCUN+@cs!j42YgXZE_^s#NhYl3%5AE3Ojg^+jIT-!gNw!P%oQB20C*8DoNTtTSmd$3Q|H?er}fyV0j({pfi;PTFMAK6o&n3k-dpBrruNyk7Feo$R0f6PDg;Xfs;))3GtKWkFi{(GXz~WF+M~*XK>S(mtNs{njumMk?GgJh%E7o-4L8^O2PBT(>zTh)05r;5m#yXpP5-vIP!=Bi~!^^a7s4q}ul%dR_hlmjO(y)~|N`edvGj&iy{gSjhZzEc8Bb%?F)|caHg{1%!Dor+o3|1B9tbL&_I)@9p0~H#LN-<|wnNywapg90o;P0*#7FFB`?Oi0}Who|pO`e7igtlY|a+N#NmkUcAXs_??u@^xbND)X~-XU6H$9M`$UV+}JoyIyp@(vbGoTL#cP3$b170<2aj_-bt8R0~wG@-M2L>5tU{zbuklN(9k-2Iv7HAb^!Kq23zvt&<v(Lh*wvdzGX1Os5$(ZyJHGq&I`KRPm{sOtLj4!#=i<Ox(aCj5lY(VgZ}DA9px|@{N87!doZ5}a!6vSo2UoDs5%~+DA7ir@y%5oRs_M6sY42H<e(;7Fcx=cf$Vj{DGOi??j=U8iXI9B^tvPk$izp{HnL%H8P$k65fO_{pQwor-Q}tcXHP=uI&n2bh~1pEk8yDVTlEs9#BjOo86ZV8e}mNE#iT6L)wW%Y)UdgcNHWu0DwR%5gkz-wJw$q?(b6KcA@pc7Y65o5MO}Q+YH<)c!&$xGC*QvC5M(m-!l3Yrq!@Lk_vnyX@U@>o!B*|lR`sH)xSa`7+kXpOh5L&rrje(@w=s2X0y1j?(&YdPF9&Cbg25_}x6H+QdDhVH0B!M0434~}E^!#+m!`d9_`TsO)JLI4vkxcTVHFBt#IVgG*bZc60n^>Q0Sd4d4hsi)=TuQ1iawqZwQo4?*keU{pZ!%L?i5=-Ra}V-O(@IF)0Q!^gF(ZP*|5}n;Utr*TrG-ZP|<Vag$5QcBXq<(RJzG%Im+Q$Kn_I)MA4ue-tz=)aA;H`#ttn|Rdy}NJLGd~OHJ#zi>P(}{$aGyV9y?RBC`0KvJ3Gw_=fEZEjS&4A95Vgr(HtmZ&X7V=sM?xx)jl)lo}>1GnVlYvv@m>vCC)+weuwOB*M^@QhkO}h;zd8P}Cuze6a{|2>9h7QCWEE3@ZW3t>NmFd5L6AATj?vo1T$;r47?=qK5vmag?NQspu|1;^B%)h@#g}XmD@v%jD_lD@S`eUI>`Pv9m2G1dbEpk*F?#Q9#?U$>R5TLW}9&z;dtC$f_dPKB&Xf9C+0P0f=4WJrs?F{3rpwVBU(*Lol*Q&@TSSX*!tbTB!<c6yPwDpC#jEE!q~gGVYfdoHGKIQCnKTm(k<?UNVPNcLwuWljy_~Ckg*fD~Yz$W9IAVmRpW>`ACWfkp{CSM8iayI=C01uB!i4BY~r=C~Gufh}%=>INf?u#fAKLU2H|yjZNJlG3<CDDd7_WI<j8F%K@34bC=o#^F?O}00i2YAOu=LVE{Da3CxnnQ8uxC&@wFqdNH>%R#~blLibSoW41y=b2I+m5|7G%mFrlPUvX6K0h=JH!<aZRND#!XAMi@Fu;G%cCm3q8cE|!!i2AEU<3Ud<R=a*d-3yDC_>iObH9Fym{Fnjh5@j}pbCZv}{NH=1IPwHx#M~=169!rUyRg)w1t4IxsNxZvr&K`gDsL&HvKBerx@mz)k-ey74c(OM98B4WB_9LP8{-|WK&iKh;t5r>Vnc4zvDH|Bev3{*`%~hW)nc|RHI<$muPT>G;)UJR8x(Q>2AABq)vM$Xc1-hw?&>Ru4x+vf9WlpX!GWgRvp+p%xu4dhIxwEt7P7{I$?XoSvE%dITbveR?J(G4%0Y<o=ydL^hj;kQyJ9iVSE5qCm56KMDpB!biXI5KjC^F@rgI@<_ge>gXV9lEVrLCIF2ygYf}lYgVgv5K0)m5dpS_nd<WVi*&^g;Uwbil{Eq2r2Hm4$gfylJdYYy<hW;k|pf?Y>Zc<aE)p%Gy?*LB(S4Ws^|4Wfra@3G)=jtE=*6O4v%`)La^cvA9x{Z!`;cX|=i+9*@gQHf(LNne^|+oe=bpF<K=M4Kz>=O8s}CU+`dK`rcVkmExGQylwN>3|8gan-s!Zkk~&+}gFd*n!T@xEQon5!3#ce1t&$skI2L&UUU_Jv{I}SQ1az;|y0~5bk^|z}l-^?XpZ|oz*i0+M{1Zhk?SewlrGYy&5i!TIc3!9YGjYogQnfwk0RdH{#?VKk-^@CN>CrtL}nxE__ELLk{JKd)579F;rX<apcaBcxLnuB(-56hCx7kE8=^@fvz-;jCN@reZ)bmke(OPbR^1cn(=>YKnqB8JNIak9;8W33?vBqpR!dbP$Mh(KX?uJ7krHACdRRA%qQ3Pi?c0p?LL(h?~s1^9{jkggqRe=skK`emrY<Wj+;2|Xe544&lD34vO*#E>WPyTa*-7MmD`EG{-ofPJ#Rx!F%LRY$8vSj8CI~e`<}B-HT*#|r=&YEE4v1su*SP6NbQ>Gx>p5@CD=p48(D#LIREIxEXu0B%MAwXnga+N8=bzZniBQdCXNaMa{H;b>}6N#;QM-WBR>DAYsu5ACBsf0tbcl4bLY^a)`n~`R);f6(6Sa<Ev3Uw$OWR1P*CGi(sfB`QOB$q9lR&HlsQoqxx3SH&CIN0x{)>Risr8rLdUfx-b2(Hg@VvoIq^JW;`O&2X7oxZ)K$(wrIOQ6f=&6kd$zq#VqEg}OlXNbZ7+>_SHlgxNM&H9xtUmPK;%K5knX;Efa-G4HetpML?zn?gr^mIV&`bty+L^~gGDzAQvhV5ffkj6bQPunpw`}TsE%t2qR@vB*Oo%l!rmF#q~BAxuQXe(s<SS2IOMCmLl(G-DLvrGxlGTFHUiwxE7fynX>NYb*bRqih)4}%=RC1jr)<a~F8eDZMfI9Q2<f=}p<PW~pibk6WWzyOSzkBczpEL3l0JMcU-3R43O6E4n@E=hM+oeTKwPM-Wz+uf*22}k1aqu1VZak#iJLqAd|oJ3(}!RlxnC(m>WcSIIwi1YF~OZr)JQWERiSIJqoAaLL5v-YF>SQTz{1SKR<sE)8~{gipjUDPkkPLE1Z_~K6v!=0?2=h2Ur4K>+{$1j=wdk7gzJb(6c%86&!MIQP%cwtApULTS@62-n+2qS{>^9oY79zV{z3Hy52kal(b<aVuG~j&8b@f1t_Bw7Fc3v{E0X`c_Gu6h?L<aO^w^(9{#5rWj1-C2G^;M?eMA@umb~S#>YU8nl+#$PjqEF3u-d5@EM%;7$6L#T;oK9~oTIMnBVxdn1szcj%QD=A`vwO0L6kMBTB``66Sh53nY%9{qpLI70H7D(>!HquV)QNIxY4~Pz+Fc1esSD&!IRcLrj=#`>;sY^yxyR(!_<S^t-N@Q$;cF$m66tXk>>4bulTsvmyJ?09d2C6Is%hgKYX5uca{Mqx6dZy0kBB3-XtD3k=Zlu=J+Gw{{rB*0kkT=?gF@fI8JL~P{t6-eBNITe7r`k6OoyFXP2dML8`Pj37koXAFKG)aq|&6J8BFV0O_5Uh`*)%xdldbv02E~Q;O)NFRTP^{v>^umNbLmSPd0V!u8<>YJwV_&SRZHbvu+8g1M35B>Kiz+KV48g;y!U@GLFKBNa3es#C!JU@}Bt_``YVjPmzN`cYE~1Aa{a$ewWktpG637wNDhzEe{md(M(-imk2bwHo{d1xEyGDL^h<a1bZ6u^$0>@f5hKjuM!2AKY22E&S7L#9B>;ox9=4$I!Rp<GHyfZ<;BU;hwOOhsU11%!h@L-Y&?6;);-ZY~efb{nlFrzgbFno~%3@OMH}={kEd;a=?nT$q_>vutmPz=Z!(DmiBCR7I00zOIOKx1=+VjA*O-qV6sF-j>l8NbQmX$bE0AwV<r8x(_M^3c+V96c<2t+pRgmS1!o}?5`)~rFcvOke0m1{SGGOZI>;h!<r>2u{8Oz8qmDZD3~Ve=B4<=x=4cQJ*K*5!QYVwr>DI+4#MoM*rLwQfu#m7n+p^C>=2*dHL9f*1j}zn&yJ|g!AVajN8d#f5`u6|AbwLq_86sC2VWnJ`TZny;In!D{)0#1`c}Y&czX7?8nP?eR;Gy2I6-!xJ5!l~kQxQ}_xBC$ax~I|W)Fz)D<~FTo%T&v(N#Lp|%fOsUZ-H8Y!4d$r3DrZT*^+b?fO#foz1K+OC(4#gG)9#uEQUcLUtfd;DeW_>1W*?!#h?h^)m#+bE@x|>VPkAA%2^Plr4Q95o)jYB4yo)!&dHw=jsZx5v@CoM^@9R{H54T9hW;FNf0XgzhRe+7^>ksXH(+BAcv*U_aF+E*9#T;iWUA9I-dT-;J9CpXCbwQ&FQ=v;i6%gz+I7Df0~q$B`E58g!dHlo5o}#rR<4~b%~e|!p1k|(HzSCcvvf0`*a9cfin*_~2!tIGyJ-Bz@4|Q_z#PDEy-$Bfo9Irlu|-8F^H3?|F@XWpWVK)CCVVMLjO>9`a25}nWE(q20NqS-(3h6p{Ssj%TTYL*;UqH>FMUFEG8S)AqR%aReO^Iw{pf;KuXxJ^X}=s)umM`Aa2zy1jne@$<0uWo@b(HqC=2uhog)5-X==pR<HN+i{piiD;lm}9Oev)l`Q^?{badCzjXM{;0lWdM0nIVVm>>hFfEO%uuwnj5PRpI-dJ#kb$2E#XutD<jnHB^XV@%4R9eJOg?n#J9hdMx#5c>0SR+no*n+v_HXI(ZMyj(2HMTeu#M!IZJAvPCL=K?Jk8Es%f83<H`sO)ZDTN!OMH_OZX*<7$h(gxC|OQRfG3j;F~gM)(|N$PAiy?8779)sdZ#Ba%*gaF$=h)4Ps4@FO+`xc5K$n{zNkGV$TB`?g<rE>q2*5_-Q*x~A2;KjoLlHJ)@HiH(TcTi(_-o5h~Dc9mm2a_5ELLzNCi0Q08C?HulXb!M3fUrg(QAmwqVfuGlU&!Ofe4?J>F0)`V3}E0~2XLJ|vvy@E;a-6qdzEp<%lDzE%5t~TN#DC&d_0U`gi$OCTwk@S!Y(<bQCvT(!hM{3a;G{=Y;&btFp9_J(JU#LDSr5_f6I1dNHEIA8*vz<V4~3^<H>|rg=nS_o9o%1MGy1x$0GgrkOb869l6YwTUlGnEInO&{$8?s+ik5b-_uQ|9h?hsGL+06>z|ah+of}^+)=rqr?Y4wSisrQL$bYuz}vm~`nAk%eGmP^J(o{kxAbP$>j4~#2ZS9Q=)#dWSUA$f11}u3c=meEN2{2U&UPc#Wx7Zm-HWv1x#?EgmJ}XC9SRsx&`aail6LT$)6C~o#G5MnxQ#{rklS4}G!4vOBXH{Go+IAn$!7XW0IdDy04(UACe)h&(FoI#I?!aTXe~@fBaa{)TI+G+FZ$2I!qvipU)xgdF6&#mK$N3#wDRvVR$g`!3c59XP$z%qHMi@80{3#|aze|I@@&*r9pR=*Ya~H(k-@4Enhi^vWfl$gqwMZ2TWod}H^u@+8Yd!2Ddh&F$Y2~p9HFmQq{QX`k}bj|0;}Xg+d&ajVgIIp4ON&7<j>T{+Uh!~Hj0YAp<Z8UN?rBtFcPSBCK3cl8obThQ4A&qBSetEYQe(F^^k(H7JkoskY8J2HGZw0GsEy-3~f8{M>NJ%ZtNJ4<;sg?<aPpi|DU)qQyaT(j5$S4Wqcbo^&&dLRa_h0WmuI21G}bgKW?TJm<f~$RdLNljY6StuBTxEAxD|^ogE8IP6i)<om9v`O`)c**=1wLzTZ^)`x$apo>cp%$u%u$rZ@GoR(EN`x7z6`_DRP25RlQ7cNwd>L1NWMXOj?nTzDUp5T#9G@4B_UtIeyI+RWS<_3ZtdE1ff!+nq8l>*_yShX)wvgD(A1{-KC}B0#$93dof)>!(>Jdi4xD`9Qbp&ycaufk|x6Wjqe&J4WeHcBnPn%6B<?m{I%T-^TJ;uKyz_{4AExWBw@h<xLHS2?)G3GtUCEr_wRMYUNs^D(%eBp>9@=@_KeY$*t`$o7MQbv1jJc=Gesu1n=dnu&Yrltll$@Z!Od9B{+M!G9j9cjnx_pbu2X&nUz+x$JA_3XL4n-_FzrTS719GS4Gp1;Yp@!CwtCT3-HZ7_Vypw^p>x&Re@U>fc|J_J399KrfY23yI#oByoO=cXgpIxz1xxj1GkwqWd?!4={8P51jr+bJRm7Kl>z@M)Gr1j=-na>^~62axlC6#jJ*}r_r}UD?J40OXIv+S;#~BqdQF!uC}U-iZhCDtbXqW?9hp@DGfc>6ED(nDHXEVFtoeB)bLbiL&+Mf;bHoyd+AQ_4<#)CW89VIqAr3=Qga!_fqlW1$#XQs1?a@rkv&~!U;$h)LmleGcAL(Pv(|R+Nyv(tUP~WD@%3kxd5OnTkZSGYk<w`YL-v~XRe9U{QT=A!O@7Vlbd(Gd<QAKjgbvaFMBa)C%nI5sOlLpx4QGo{oDSLiQ+cw$wWX7$Z(Pp&jn7uSXJs89DUT-(2G;G>kar{bY%DUN39ovSf5eb7QDlaCBHo<bIft5&pwEW-!HN5erRG}WV-P{|}<knTbQ+r0}yc|odEJ^1-KP@#~J)#@4qkL<+-Azg|_R9hSC<PKF6jBJ1SRW7;f-1lYg{W93NiYQv9w@M=?18DGCfrofrdmnY&$)7ymG>&btBE}~xmD>CRTXf`epMxFW?JEo)YYZvQz+fZ=~hZ9uk-YpjPZk8^~zM`D2{R;?>+YB8zd>Gj5;|?bCayjEFDuynQ}}LvNCk5@-qny`7}9(i_D^R%`_VrAU>N#$x`!}>mx~&0u#@KPf$!Ohpts4^EhT!!__n_B9TnT!~%l`YGhbOqL4aV0yIhDpdjn>d74TRs82a1asnkskH&%;4K*YU0hmYvVWI~oP$ud?E8<*Stfi6!lIO@NMXJ~UafyPEiVx?_$N`fOtTeSPeYQaX^H2a75E73h5|K!zs7a{255V~A6m~`f+(Ml42SEI9{CLE$$~|`Lc{!YVt$A$Lx!>d}h}CfC(#ddz4tY#A)J5GmbccVI)=l>n*N+^|Dpguqb_N?cl;F?kM0HUD=Ho`8zY$hk3l<n}{`L2LSRItm@2WHXWnWLkV2}1wJ*g)?Dt|9dNuX2Rfp>KqEPjDUQpW6rUZ(CB!wbH_=rya_@q%|p*ZC0uatm5suhGX}ZE<>=TEkI^n&sxeh^+Bw-g-Hqo~}&NG-v#{Z?$1PMaGLKAkH~p#Cs{w@iBL~;8VR!Q)SZZY75djRr5iamN~oD$yd=&W&qu+>$(Eja%|mXIiUBRRdX;>B`rA0-jo1m7<>+cfr0x3kbK>EhJt|geSZwtpyogP5x0<f6#Ul{@U;LDMa+HjKiy~Tu|!h9TUrlU5Rqy3<sFWgi17&l$rS0K);f^_1<fev4Qfsf2SDil{(p{?4IYV0Ac7SSYIk&PcZ3cSD1T^?Yf4G0a=RE{N;?FrO?am(nCVON$mBkiDA>!K%AWe)#|9Qqu;?vviu4rv1-!ZZ42g#JXUu35`os>(L9l!4IF~aPjjR68x`SY0?ZqyhA2JPznpohT{2q;+Kkv|<x0)Gr<4X-7ZpJO{*9Qz^c3uE^x&Fj7jfoC2Jl%|pQ2XrR#+<^sV`7x2g+$Ru89rV00U~tU0ltn(e1C*7rf9zU#B*{FvDrV~wH6rSIN)sN1767W=;Zqnc|f0bBM>T~_a3!xqY`>}`x2p-Vad9d$l<aG>@x;hJw7PTLv}T@0IGj-0}CiyrD_B{k#uwy2tTjb0rUa$z?45MP8%q^D&Vn%?Pw<zseL|Kk4itRs<dKRgD!c*k^5T16=rOOpD<PXURjqg-V02;lY;VS-P2rt3-h=h*w!9m_X^{g1U8WOJ?NI3n~>Ej2-^=3K}c=#WStU|$AwL*pW$GLBDjp#Z7S;TVWH?E$(tv2ajGT-GTq8&(I2v?u1d+St?>}S{2y~Q@tv!a-u7^2H$-D;4PC(_1QN(QuCL*MCio)iq=iCJV8>)ttYu45QD7ZS{aBWw?(Z}5w;>W4Nymdos>#FSxgSX_^79ODzgAgCUgD>5!XJ@<50U3JIC;)+YB*$r+?2VAU_=?6W2IoVk7KPY><GeoTL`>2yT@5}fSsbUAOlMX(;|xk4hP$_Cyc{ZrKXXrXEIn(0khUUCJPu^q>>|u(BkC8>hmP`Ah_sx9nIizLOaL49R_^QMiC(f^?F|Y2s25+osZL{1;@<T@K5!pE|=G9k@{sF3I(gqBy?q)8UTXocdfd&r_u|)E$WC+S3%%c*8~j<sC^xzlpovEL)i+>ziM`}S<e3vJFt_*IX-)k(R}yHV20K4&dSoM_Rg^6uvXOzD0uol5JSm-_WNi{VMRgkkSNc!Idmi=uiE9a8NWqpqqRSb`-wL$1HI5DBf!NSs*^DkQ}-MtfgrB@(m4I%RfaGF!fJQHQ|pqWO95b!M1QXYI0u(){2GBvGc(m4{3jYsPTym*OGWy#dwDgMwg=3<7Ec__^;^e7xwQEI2=g<<-;1lQ0*EopsCZID?kfBrP!w8V>laQGP~cNOfVG^qPFt=IPq1R`8f(rZ<|p<49*6gA0eU$Nl04}DD7BkWIaNY{vwD0lT_m)n$_M8qKJ9oL$DoVTU@QaKye3Lyv_Nim=Qac_$~O>Eva|}0=$gLMI^L?R44i@P6`%#>p;zO57C|nGoY(SB2_~#3neIXohWx8Pj?g6xf3QQ3_ngJEooOL0#t3?3z7Qz~Fvp0m5|kuc46p#of+r8?gF%l}v&vaw&n@#$M`P-h&Ci^29R^o&fv<@43%c8Sq>{hr`Q{4JS-mRq6)2tOYE=z03VJAluoY_u81v_{kPk*jO1E=Zd2)YI*EM+;!^{oJ$YHC}n!%y2j)bzy&SCL}l=N5?#(tTm6RfQZGH969Fjz}8gLo{jg5_)>@(kSiCuOqlC=5%`jG#LuSMT##MFKa)5+GbBHsX54)_KNaJc4^fBW;N$k^pgeO3`Vhhw7{@sNrKgF-lC+GuD0#KfNH&3(<H@>6)deGBTwIGl7jzgIu@7ol)E%=n!a8-^v@S2{lQsmEjER^&A^F+`z$gd{KFfX>RNik+Jpb4x)CA@eRN<z#Qv_C>c7(tU<<j(wlLNHp63dixZZvCG@*;;nJaUWiI5u$KJczs~um-;M8JK4B!XdU_T>qt6Qp(?i_9#f>3Ek0q7PLJ`|kk4lXxp(GNGR!^9@`d0ZG%s6?rGBiYKpDdqfWtvGSS6xJ5?xhFdrVc08q`^Rq0#0c^PAeb?FNWrF%;zDTw&!p_EX}xBoP*kcVYKq>}j2TPpd-D-SI6YJl+CF>*LawW~SBW~9Zbs8V3)XYwC}42&plb#uxUQ}@u+dIWCXYt<e=({4Ut9-c_<#i_k>1gO9deW5cxdpYXF<<JEeXKtE=1^n)3;RwxzE?3pIIWi$kNlM1snn0r%egm!)ngmu%&c=MFmDq?-V3ci(`eGu^8j(xDbHY_v@ut`v=}g2cyLVR`r>4!l1^h4-svS{gsMly+M<tJ`$}cy|GAS4~~*cr2C!9*M6|;Y*5pv{pXd>QI`duklR!6u}CWO+C(_e<&(Z7Wm8V7JZ1)6NfB+84lbrv-AA^ivAwY?){UU6NyrC?eN-`rA{Ih@#K12}B0AZV5+6w_qfrXwx}U-&4$|iWvg@LwnF1VAB*R~9#BM1VfcXv6DALg!)W^nI18!%l2oLnIkN{Un91<u-b|tVU2yi9jt9G8VAz0btyIYSbz1kW`1Sty!u2k~q8CRA7Gtvr4<HWeuju*@gI~*!3Muz+Tw8Q0C3D6la|L__4k!DMl-TSeJ0vPyY2CR8`sbYv*GYlhsVZ~AS>pJQDyn%7d;BYvzit;$7-?+<1atb|l_vbqB>P>SUGIk!aC}T{}^;)ilNlgTZsP0{eqjDI_ww(*z>K}i?>}ih7F0!3NNXz?w^2f4_HdVG5L$R}O>5(=~3Wu*lM^pm40)NzU0b_=r9?I}=^T=o<e=}1W6DgKUxt=%Dm@HS+E^+FJ`g;$z=yPO#@UM^@KFdjP>p20XyElhaloLcC^J)&!O1w=cOJZkj9RFFE_=YJ-R3y-5fe7gP{$*Sn^Ra5i8_zfB%i4+3+m&PC0klCy#k`dbK<5EgO^7+kA}(7R;iGQ|B$Ms(Aw0vyQSS9fHnC4hO~Bm?k#rr>>&h44P3s4Z#&-?Lv~tzeB6D=eZU$<a$yHm)XmZCP$CJN`fqU}U_T<5s0GE~LIRcm$08iSw<4Nms(KHc-9S!t-5)}cu_ONE2T?Bmoamw;xJpHMCLJXS8rS0rfsh7%6i@!F0Sw|;An<JH$THvuDZLVO|lkX|^J08n{N>XK?zUMgy`Tu3W<e)fka(eoIIHv;hCN~D+jTdKxzZ_G4<>JV!yq?zVR}cgV#*Ekn8I3j4tww!Sls#7*8VJ5@kN@2(<hZL#_<Vu+fp6pqP+ONv0{sd9yAvVj5Ha>l(6<8c_K7ve9Fm3^m+YFkXR1LI4Yo2k0bH9BbW(miYqb_YZKfG{lRoe<NAB1q-JZ}<!K8{Vi=!!Xm4xmL5h(t6lOZ!_6Xa_DYq>>L=8#%c`Ab9O1<PgBwPxCfP|RCvSF~7n=m~mO&pvyaB4fkYC!gXa4)B+-1gC@dnH>P8V_044_N<ndNp_)^^_cVH#S1ND{nXe;ljvdSA17Mu^*}Zve$v!*N46!fhK>2BI?SoG(HzD5(2ndkGh@yq^6^&Drj?oz$>K_P_=+EBqb%Re-+g?b4=sJ3zrqjF>ly628mpSpTH+YA`5upz`(INi*+_XHgh-TI`@a51SWTfd+tV!N0A(~Y+@Ie!K=C+<LpQhmr@>+_5ot{HxBeZ+tqx=oFzvmx%8T2W=)4B#qA@b>EMhztXO)b@>rJ;gAOBQB>NA~P@}<=~Gf!^&Luwz@AFkp#)qA}|sNn+18EJo^^%IItgPX}(z_P?ucmt9VAzF1i3A9dM|B7~hj)<gxcG=34JzoG;57k7eL~B);lnRu4m}Dh_7z@r|qlR4CLV6nl_(N!ah9N(}?2n_&<0b8#Or;}4uR%u(bHs{HSBR39PTKIxMH9poULZhMwER@ct72;jrD#D8xjD<_GrQ<-!g|JUnawrt`YSuKpUB-ZY>TYZh7&0-aqO8uozZV$E-nc8PE7<LANT<+o#pv6)MNhHUexDso}>9f!eq0wv<b@(45+|oQlX>hhbt(YZ6=7vBpak<1R)%jS>&j~fD-)TuWh2p+4>dUNV6O=qhuMva-cI)VOivg(@=C4<=b0pefy2Hu>AJ!RDXN*3BcV8HsF3n2JTiU!QD!y45<~+ph%E5Kk2-cgDw2wM<cT~pQjJ;{7oxmgy|AKr^F_GAD%AhTPqXs9G7Idy=E$!dJ{JP%BzuBtBRRa`frstS5mAZ4%`(KZ>Ah7ikx38Ib*HG24jz+UEd?Fx?Y`Owx>MH$D7n0ATvLnsXTB;=qDXFQE&2^b&QPBcH$i_Yy~3CjO%sCY8CvvnA^D)O25ygK}qE<_g+H5^i2>$s~`vwi)Wxas=y~t&N{-)P`vhaSXE?%8f?=!L<@*0D3lgx@{l(7QZp^2RQd3#>BY3acifS1Hv4w94TDkUmnMv5g5%Kc&SM>_;Y>VFw;=<dVIF@4hlYG!hkI)NG3fi=3Y|FJdI#R_b|;kso362y$I;bQk<UgX?RW7~DS)osDjxNq*UynNbjJuv;c?<o0z4UJ^o1@wsyW?3I7Ry>F*B;8-X?ntQ2Sb4@!w{kpx1rBz8Fw&lBW{(ohObSdPL~S6i{UM*L@)@pmr9$*(C6}OQt-5KHZ?bk7{y6sAxh-tKiimjw{Pyr^;WX+(R8p&1deCSzZkn3j;-&^K1ueHLP{khH!6b*u!R`OiMCXA5u9j_7)7#zL^t=w0rdlV9f}(Rj$7Um2|=2Q4F<K=g{~PAquru5#icvNd&Zdlha5P-8L*jX1d~~W8bU_k9*R*PrQBpR4;g}XTNTQBG1}@-Jn!gwn>)JTt%luc6rM?;+C*VN(r;-2D#1md7OIH-BZNTqI0JvQZ@%UJKpV_Nd_(#Bo$g}70lh-Gy3g~k1^xY?ujRG^^<Px{a^l94AQ}+Z(B2aOymK}=;HNr5dnCbh^WyE0CMwM;<CFOBJZfg^Wy;2`ETR`FL^`)6NvRA2}-mE2Hwv;y4cylQP=YGfR=w$=T9jW^%Dj^c}QPs>;Lb_^mkYQ=gGw#nrJO`Mk+~U#`1Xoj=>piBA)#0>fcj!Q=5TtjYs=W1!3FKXKWk}BRV0*2MG2~(hkNQ2!-y(R*hg_G<kjgLZIcd>TGUF7s$<GOo3P4B1Nh7F|@MrN0soW+FVm`rP%MJSU$uDjH^=6t6EnilZ%+bZT%rIuMX^81+-M;Zu5f&x>2%J*E@H~4@BTedf<4>@>Ts9LzD~lpmReRBp!W)6g)-&G8t&lErC0E&Nflz5?DR}wXk(JATY47G!F^!UTxAeD;fh)W-SAD#HNEV+LX#|AYZp|!O|x>wGfj=6o~LNE{FUH5VCmHM6^!r0jIfV10vY(rzY?PmO%pnc0z8pCixBapdYC0<<J^u-Bxb()}xx^xyUACYAXcZ-*XEY@$su<U#zoBf#R4Th0VFP@3O8F2otT7_aiFcTy^)J{=`^n8OY~YL|M|R5Zy$VdO}eNOYeX2r?C$29Afrke*Fc}b>cuiKQKQ&v<~s3h;=9Esf<P*4wNW3{$naPZ9#e7SqVAk!jiR0CC*EOXQd^%LS6KP#SS7Ko?$v9%+TI%+#|7_V5sHKccE*I4v}cEydM0%6tCYZ*5WpNj?SoKn*)~2UCF58GVPXha?}s#SxQuVr_p5*WmREzuPB0?APC15ZoEKlBZ))2$eFI>`tW3NlKkj1um5iWMoHQ)+ymsH!z&dL4Us$|GKQWiFZZ}a9%+B*Q>QYc0J%6oMz8B-Yj24L@e@9mB3gtIEk9yLbUb1Z;6o5oqpRT6Qvch?olF{|CUR=&6DR0Gqg6GUTlGt*f9G|<l0UAE2p?~3TY;8%+ji%u=0BBH`gLByj2E#+76Y*};DMxa=Di0(M2S(pQgN*GOjmfXP+Sp#5E|!<4j4qvX@B`SC+Ri+>3=~lKy3gi9l2|gm9D4-w>6o`W{tME(otn17ZxmHGLfSZDq*Y+7~w?BT?dnzeh^<83`019C=XY%5?U>kPf5n~M=sctbLxS9jLp>Bk$IcMN1He%qD|a~e#?q8E1EBZ8<A&k5+vo(7D{U(hfs|FQ6dBM2b`yY8C;*+tOYEHac7wKdAAf-5I<>%EPzFESnY~^{2-^hw?mAB;>C%F69*ON?)y^54S20>Hgd9KHBxUOYT-%WUu<$)kQIQE<4yUOaxzm0BU4KUuSL+~8c~8Mjv%lc^%YtaPAtAPd&gL6Tk_AyS%3rO1%94L^XRmAsQM9-T1BoFk_(xR@Sz2s9o|zUi5VV(CkpoZ`Ler~y-K~-Xp=XfS@106NJl3YmrkE0Fw}0Do3T<K|KbA;7Iki`cie-W;&(rp6dK#Whv$`txq~%rBFP!kl&=y66kAA|7iO<TkuBC7(CXNCQV@z$Akqu=<WxL#vT~;eD^Z<pz<RL}?eS81!cr^2p(7N=G>RxybCSnnAIK@GrBtf>!_B0^`nnFEoxM~;Z7%9D7!d3{nwDV#EoEzKPGz+r3`3#99?D|%C#8R#z>!1^nWAc|1!n)y2?NEY`K57l$ix(i%rL7~8m1-cOMSEX0}aSqmunZx5Q*qw`_W5JS9*vkEFrRvZ<)eos3PY_=~YrmDa1dH0x}&jh^)ndCbJJBx8Q5n%no$#cbxHv;SlR_(Wx>PKt&Ftgt@<E4|;C-+!$>ra^o%AMD34cfkzOs(Z7rg?KmG~Fsrh~r10=Me5gq~HL8b%L|1~|kmUW*4YtZ=cRo--7uwP!NAOEZjemf|9v5EbDnl{r%FsmA{0ZmWk^q<qU{|-N+>{pBCI}>@&cf0LGv)3a3ZRT`y4`U6pQdi7Z6l5F%+eUVfK}Ev=E4TH?|6St!~FP=xSO}6%1}v3Kyv18z>bH^WT*AL1W-n@a6WQwm07dMMySjG^<e1@n9^NUu9Kc|VEwcje}#*8u**TyI<wiRrWQ^x05+U`<p_wIUHnlb{{V^jLu4AcNfpyVKT}t(fQYvZmoK76v-0~_ppU6SJR#17M`;oyYK)w@htVdT@UeUv{;sn^2<>)^OGT*-m>>0rqltc;Ju>1GmITOSxNKPHrU9*cG8SsSt8lU%=^dsgGqGQp)Zh(M4IHZWn?Ay(VuA@E*1%T*nG0ilK8+Unqy)hW;t9Xz0OE1kOAQ>H3V-iAHOVQ`i#$3nFJ{?)zDF7}yO}hkbLe2@T1n5@v5Pzn4F>=!S1^lg_hnv{0muXxADz1C%QR4?4lnG6-8Lne;>EYH5&4vFlTD@n>-8(<CZ7*Q)&qr5fE59afab`D9ZjU7>vEdGSZKIL9T>a=d#~uoTQ{9L7TFlh_o*4WxS$xTq*fU{3leZb=yH%o8$>aa`p0T;h-^jmh#`{qw33h{A75Cgnh!xzPx><nUv8DRB|0pW{CFP;0f8wIJb(8Z_A~c{CW^%a*|sY!I2A;B?s2nIR8`>2xsM|y`PKh1tL7Ib|7!jMO-(eeX%5CbMHh>lX@EFEPzg$mdR;ZcddqzXg+^#fb2E3eWYX5jG2bxK>s-)n8@nTjX*6k=2O<G0^h=IfPvLHD<%|JFe32;VL`ho);aR`O6{JB%5CIgsx;M88Moj`VC%_L+(wWB>I5GrFnOsSvmWE6%Mi%cJ*{ITSIE=kbwL01|=7=3>_(9Zd1vb-Bxi}UcdByh3gjmIas<7D;qo5aSW{X~xV|f#|OF7oaySBufhHPMY>ppD2G82R4KT4J;&E`g*cXVur?7O;uOno#SQnIjExdcdj)BzpT3OAS{yeTB%pJNckkNn2ClArYeAy!}fnet!48&xTu%EF^~J>#u^WNBdjdx?H_qF31X_lP%u)Wr-?>-7Ok8H&X7%)0Yffj^}TijQi54-Q_h>|z`u)=z~_RUGf}x#g8a(IQ`-*Fl2>WadiYPKk2&!jw1hNSAIC#aFQpl%6tW5FK&HD}I<iqR}dR1(4{3K{7hu>hkK+$%8M25e(Q|w{ohA-V=@rsh{OAD0k)5PVt&h2<)rgVYUY}&xGg*tG!KOwCOHMpQa=R$Zhp^25v@vvGu`i;a{7Z3=$w4)tEFb(X#HT;v~%Bg&pVKjIW)crl=exHDE0??B~R~El<g?wJT_eZT^>V&ZdNUC+yz&vRXmvx*}24-Ij#sLh=c|fyE=?3YBYnn5>$^0(*?HYgUh-q=n5zLM_=Wp$VC6o2Z?2g=6NusfvL8<gX%Xiny{Zbv2H=fT2$jLO5TE;ns4*7YY`XiY+K-yIycmvBBBT;SmZ*w#FQz)WETY`rwy#EdlWcULi$_YR~7TeK{%i1YlTl5(I}Ckal|p#b5s6uwyG~n3FK@{xQ4&kiKfA<gG_vXb$X?%sw!C1_)Gm2EQg|sN6tx3}r3W-)5mKS;SK~_h1G}fkelJxyb!>kAJl<WckDwG+|IDAK@<2o1X>{f4t~-sfQap-xZbex3;F70bmK_^~cl@2SqBTG8kHPM44H>zE9*i62{=r41YCnonLfct}m-dyifc<Ya}LGeQDgO3409AL+lQubla6E$MqR*C4^y<y^f)or%v=pxTE*OUFd5Cfb3Ssyx}?^Qyug_GDz%qe_p8>N<r<AOFTaXA|kM8kJpO3!_aMRhipo;5)Af?0SWf3dM8|lnCv*Xx65*jL=bf!t?ukZzN$t2SCiexxVp@BHbbTg3E!}}WZ>YL%SKsqAY9)-I|L9n97_cjjj?Ll+3Y@8;R+<n3H<~OnzX|sfpmfYOwB7V?Rg%()V`>!lslhy-ALgY*}pNf-IX1{=mu+}9*4_xgov-(MYzTw-8K>3Un;}7p!G(bP0Frqt5~8_%Ptkd(UMT{^^wL|Eh8Ze=#ul>>5segtH&b{WWPT5!82sP&v<^I`>z{4=by5p_u0fA>!H*i3xyaw0+Da>Ncw!$d*Fw@sl$3(YNYl?E)Rsv%2sx1i?MQYY9nr|R1LHQH~i|(RGG;L<-WJv==y=EKsnTO!YRmp<Za;J54!E>KH1j}XVMHojNiYVvoh#Jf%=a~kczngP-HrCGdMX*AJ}jS4i9If!%a=bL_i%b>qH($!f6>%<>L=B`JDr(bOiF8J<KHbCv@&Ok^OdmJ1h_EWsOYee2DapejE$N``$J9I^1R{?~&%9TNsrs%9f#Xx-;R&I0$fCC~VS$JYM~H&u-z0i^5!EVTe5>l;vI6Ytg}SZSJFMe%}+AKo}B#Bs4R!Nq%D7u4gi9Ouh=gGpFszO&}drXvAWaCDd;oj<Oily2q~J**3ToK}9{I;5B+Y0@>*8ZC!gQ+KA}&4`TBhZ>&JK1oom3TmEsQWR|*l(&miA%MXo)@h0)Y>e(`IJ>4T)5pNH5qI?d|HF=}%H9Oi7*U)WHbA-DH{%$GxFY+j`;0h=P{ihvHK0kZbKL^9|pbjP&Qy5%#!4RBblH3fN>KLa648fU>Rf@>j$a%B9<v|WgoRMjT^WIgX8YU=Wd90*0^t)E{iJ!C+L&>nfP-QC99~5AGDF=`3b=mvNE1nE3*6CeHn)hP+D{zOJUgRxg*Fk{3+V5>9B*G}fyYKn|NW+<qww(c2M69HBI7-0*?9H<4fhzALo=@0?=WCvC)pA4A{>WF&yasdkHb5!&!Rs^na?@0JX(4W6HY0}ELDWCMl(RdAPL5bwmtxWWkAMmOUM$_!BC1AY7}ca@P)3$%>1))X=I4wypTLY*8}iLhzVoduz9RxS)D^6cw_FR7r;4|kd@eRS$x#BI2D8kf1dFpHD05mh<jx;-2+~*-F=UD<2MtI~(F0MtY@jQpH}N;>pdQ@|XuxjG1p|l9(7U2uts4jrHm4@M-JyVgbTKcduVv*b>5~prk<Vd*3OFY@O|r<niXADAoNJ;fnqy9hBw{I>w4;}-R5&2K88*ZNUMu)V3Pq@${MRrq04y{{0Jy^qzV~MpM;CA|D7iKK-ybCPGn@hCE0mH@vm1;J+Tu?R_O~-<lCxYGDM3T#%zd9h>Lu9QA0sw+C-$Jnf_h3DNNp=}o<~Sc8S%zOc3kr?ZB4vT-FY#>sU~F3`874BYT&hN^d1JOXkmvEPilmv3tbwjiV#Gw8){{6mCYc1gb&0s_whHlD-s=pQkksCQ~ZdliYs5lvKjR1Ahx!JVE`lWe~)z`OSsJN@|h;j*Yr#LmBT5~G?Fu#1_ktF!KZ2qkoS`l7z94Ev0>stl1!lc)YPLbrf-MsK96-bcW^E}_GWQX_R5R`!xDrj)Z*Cj)uM3apc^pTovsz=!~alpAGsiI`JfO`@P<GYf4xXBeWvPQP2Mzvn2W{z4T2q6Vt4(+Kys`RCc@HsZ{T}FF+#&4AGSVotHkz^J7cS?7N@_Bg2DB}%h`IBjnl}@N+IIToIr~gmi<)P93MLr3^QrXiSjLtMKfi`4dg3`+Vly;V`p6nY>|U6uM35fk<U-h^RPYDgwro+1V}r~(4%<U#k&9HJ0eS|xQAv)(M&@qY4`=nh&vRx?oL_{ZvjAloCkK0fCa_YBq`3i>fPA=O`RAg#NW!8@C4kMQSx^XO8q%~gu>3Np3(WOHxtm<4TeCVFh{%%YQBumh<-R>#O$clBetCFEJ)tbcKAse*0$nk_)I`<O*{dsCv$G86GfX(*TYn{il3$*>ZQY(Tf>=c2Foea;hno-?10|md+QLt?;6Ip!WWtVST2WNi}j$^0|u{A$rvP}Dy)2t!~{#y^Wjee5uhDs19B7=pY`BBsvGqyu$$?)C(aOIKh1&228hcq27*d*WvDe{t=yBxGN>_2C+zh~1Tp@~nn}@o3EL_pnhNuNBjy;<DvwTjfETWtA+|&#)EHF|cm*e}QJ!6$$LKJ4Gx$b%8a&<sgBcPUG7wjS;nt6wJfj_B8N*pWKMf~AiVXW?xmNBlk)_J)GogcKYx_Dt@P^-3-nuGmF_^uQq_3ED?T0HO=$A2Pbv6M${leAeYm$d(OiL~lS)?)<TLLH{zmG`_ld#OE3zfmhMAbOzL3>6|{ls+Q8?lyU@HOMAoSLp7a7wbq9{xhh!FQv$DTT>9>tZR<JJUs}yLrv2_I>I}#n2%4twfm%bSl+q>%H;W=D1kP^U0Taacu)k<gea;74<@k`mffpA7%rW$a=)Gq`3u?8{t-iSU?2_QVq|uxNVZJf%8CQDW)aLg*a@DBBlOb5S|%SGDz2xVV07lrO*G9S=lD-r#?{97=RIX6N~kX!`iW7Jigx%uX0Xn?VIet5(R14Z#t1Rqq5$cid1C9+ZrYjeKI7cDivN-@gRYN_&`{~^lI0NS@Y_;`IV_44C7c~ju%_uMj|h-12EEGpU~kRe45?F)4(?Re*PfvvB)@ho?$ut!@3=ahasYV|C3Xths3f`iv*h=SzVPu;WvIXlbWA$=n1Q$)xEI&UQA;n!J#z$yf4AE&S-JEr9*oB+ysm>@(K2tsm%7P(R<gykN|L(z*U&Q2e7-a3Uhi6ooYqq&pLr{f;3TK8_$18EIwE?Z%k)40GLY+j)}YeQ?P1h-$WLu3WxzvZOfxVwtS-wrh!+gQ%!Jj=&!Z_Rjw5Ldqa0~iCHg}o*;6JHKv&n(pNUlU+;&!&6|Y3MC`gMaJH5LVJgC4(_yuWb2U2OQF=0>CRYOgtJ0Do1dDsoQQ>|geju(`%G%=O8fH%TJ>uaxB7f#cU3370OC7f8m+B=d&Ey`+67g?2MDqyZ^NI)WJm71km|oyOHw0C{+9O8Kvt5TBc<S=EZKK!>yLJF{c<WtcK$13I(kN(OMwE!%u;X)3zVY|zynJI6ojCDCQJfm~2}ZY8)o*=}D^Lh`5p7w}tsWwJRAH}X3Ol=^%cF7w$C>0{AJ_5|H*(3Ln}ZbO?qzfJ!n~CDnCw<-?h-FQA>eE5B78<wqU3-e8>C>Y+cP}saYfa)Un_=7U~6L9$XBuK&-JEt^qz^r<EJdAnJ#ukeOa(1twQck<M{5#FX=I#Ku{bT{PcUD>3&+)@W9g$Y2@urq;fl4^yr|Oq{UJv1EWsmXY|5Hwl>CnWePbQ$g>*Io@y3BD`I1mZTg>Xv%gXh)dHKro<)`I)(c>a*2zL|=3P9Xvzt4M-!^)qO<G&-B4t>aIZ=C2@kRxOxOlkqQpkKga+36J7M<`+pWXo*n(&+ehkC5#JBLF-F%pd!f{ztfZ3f{(<I$J!<eoDg_ioaf8fUC*41jTJ!vscC1a5eWvazLLp96%av$GNVoWB^zM>b`LsXYE`Sbp!=3X&frNc@c+-NVtuXY%D|kcnU6_oFMYu7mewl#t|J?VN*Lgyf)?&x@p(j&!p$5ISFr&<3f%Nz7voN&Qq5gW5#t#AXUFT(dA(X93ip+K38%#@DLC_a{PPyOmF1^nBoue$|%nNi5~^`|%}zZ9yWzi_&>~|5>S&;4DazC1)eLL^S_vwYvL>5!+RvV-{W6wXf_oXQHVL{l4mIvB0f_;ejj<ld``i`Rhs(C=s=kUW_3$;Ux>eQ;Uj`^S<Vlzq38FCrUY4X<cZJ<Ti|Nfmqu>lWxyt)!G<B1@cTczDx!lc^_!LDZLLKc{B<GEE}6@v@s1rnMExEV^WQ@)dxUp5b?Pf()W<$EWHDnQ`-k8GQomP4;$IpxfCIgJ9O*puWx*m2_EmI$Goc81pRP{URn2B&zxqo*QUoQE5pHbvv~g8t?$=e{SZdEO;~7DG;Npm!pQ+U5fS!n5Q~7Qw}`GW{5Z87<{U;4KcHF>M7KXzC{<Z02@YKpk|&2{YHvR0pAXOi-hO)`AaN!~64(Ys(;>23r>c%K&+D_jL)1h+PPuX!>B@wWXhRli0<KEx+%;HcV&%)bPIxiy4J>nOvN*~3gp_L>2J90o^5L^E)|Tf4!orQ8#*MuciL+|n;4~qrKzmQ9JS_SswdvR2Zm}C1Flw6wlO3(Nue1?$JN<_;V9sv;^pu0XJe|o9<gUJZf+FF8EtJ4a9L8y70)dNeJWZ6{#S{+s)3E4kT)|$=RslN&)|LHfEQOLiO7tTT8pHq!TPZ4;DEvLNhs%M3yfUaIjNkKnP#z++9h{Q!6~Ic=5XKZeeDKsIy4od{Re&uX<p}idEAvWRLnwwE#2lxu;FN3ZegfVEM7>Q3*#?Y}M!=SwFDknI`#gDC^cy_|wPYbF?W6|@k1*j)q*H5xehX|Kvq?KzwucUDJP>~rpz5SxQ{1Uh&*^+>KT#||6w-Mqvf+qilAwf!{opaj@SDI9o^X{Ix}*j7z+vruV;!7fiK&gIhr1u-m?c^q40jksBP{|ci87MHL@pZvwtEVDtWOwOOHpu;nXvnV8jz?1`nJ%EdghWQcag31Cg6i5n6#jz7s6=Py4YF9Q1R_N%>jxslK`GS+hYVwuzHlhm1%$PH(+xl>gGKrG2Rpy7Y|poo<`U0%HLCi6X_*s9@xZdfq03if!1vN^+VPHzUd)7uq<aSeYVkZvtNeNv5Gg=5}xVBisY8871K$GOzYCsmVpfz-M(RRy-$rLdhc=9ziAs6eq4NJmlg?@p=Wk!@PPxl$2b^Bl&fiDg`f(OBM(+C5~|^+Jx69V+pBH8K^{Ne+P|c!jXii!4=H|W5ui6a>zs8W3NR?R>u;tOD2gSD`XrC#tDx9(DCFDEZ2P}~)=1<r?4+pi!wb3Ec-b{L%kouI-UPZ7b@STwCKIQ2@nM4aDfRskfRH;`(eCPex6h;UH*IMGAy=`P4Qrw}`ENcv{mU&rAUytyJq^RAy@m=xLYWCC5W)OLZbWT1DOR|@cjpAiW>ASqzxyb6sbCpICIrO-@h2J-E}phl-71K2t1#8dtv6jz%Z$cWzzI!oZ}`mZWHvr=@Z}~Z4ODMqyrzDP*tpZO;$Lyvk_auj|LX`-ea85P+JL*hFLCxF1~$zsosJS=Dym}TF^op*SCBXgs%@~S1w_ybJJ)!ZIO{G_j(T@Q`64W0dHI4dAWjxHvk@M!v8r`0OIn$7P%r?t02LzsBy7C`|5{BcoCyg=mkTRU6z^`GAkig0W?MAQAPzfNc%(o8gPoVU0U0P2>hI%T`)|3EUnZvZndz5`9p~v4f2ky8;T5?2Fl5S;0%%ah+%>f;>WtE@Vgrcxe62n+OlIvc?<nE~^3hZk31T3KKId>8$Pic22-8Axiq6_`wJm*ia!^7Rny8a?cjp?+o0x5?qV2}TgC`^xRd?bP%#tRsGqI7B`jxaEZsJj99YH1?XEqFo-Z__ht{X-WW=?^(z=JeD1iXbxJF5p^$&a|XAPsc^<OFe|4E!X@ir$Z8MB-|sBU;2qeFOc_iJBVw_*D-j`@b{(DF(ySDiGm~T*F3QvVJ@PqH)lj@^#v#9q;v?fK==?{n3P5&Uo3+xMr+WC+t<GfL~JMijOqPm<Em<qiR5l>RoWOCMp&*qciKL3XSLELsVG2CeMCHYQxW*1iL0)*Wf=|=fiAoU$jY7G%jZ%9+lvj7L!%7P*lUV?U~44pwBpG>4!jf<{1rP!M>+C?t&Q|X5$<421fcxB*IG2?QH`s|2p{5L`L2t8Bbk(B!bAT;N9C~t=ihuveqcWlSyq#Y_y)KCTwSIl}wffT;=TA3!ro&<%v0hfJqN2NFrrN2N0pBRIeS>u;G`O^Pc$UYJLdLY@BR#_H&~3pFuEMXhnHM2Q}a{zCj$Dqr!@>^MNHEYCtW%P&4KQXc5;2ToPNLwfRX(ryTwfNoFu$BxkpY(u0tOxwyu#6G_^{<;@U#PLT*~(?j_Q;fLJ1uV8?||8sJs?XlOIvd&F%2;^SeuzPW6T7e4Q;S|6GUj63NY}+S$8>qD2zF#UIF6Ys7r7l$h)A@JN|A+L-pl9S*4hslG=>72SVi%P*Bq2Z&tg(}=ATj4{g^2$#QM_`50Y=vi)5i0DPHtGRbCv0m^(m&4Mn3CQ;7OoiMuKtdY_op~7i8`3Y0-93NH0CeFFMCIbHy4$1^hSmik^&1HV=DM+8zd!3Z9rC6{If-)SmMkPW|lzK?Gg>n;e2F-y!y1tD(er3?==BxVx#<`R1xe^dFM!`;5@R^HG6R_*sj=1w<CIPXu7apj&gbtGR`KDR>lo{Bik*l<^*64058^-{vEOU<{wD%hqk=leywq@}v*OD}bmCWN8ws#dFW6m1g&LOv9!oLv>Nm_fX<~`)sG@mKG}HNqrEd*gxK3Zy$`NIZONS0|I3htEF(uROEN?YZdge^%p}T;m&ixt|l&T$;l^({>WOB;{99*QG;TGpg$dRg^;%fB1f6CSGU$3!#pNRIdILuBxsIp&gFszL{0&Ue7qDc0F#;n{C8DVpb7=<Rn>)imt>p=K<=grH0>s$+G3lMl9Jq#J<;O)l>UFd3p_LdPXRFj6R*?Qtub$%*2bp80<&5B2(hi!y=Y)?89;*ZMMFbEQV~fqIGcpZgd~$w^I@KIGQRePaJ_9pWS%On<N4}jgetXD{d%u7x!qDBlQVDO_~YRCLv5wFLbjL0YAUkiYUwjEB?{ub-iM#Q#`&O+E2Q6k(C`7G;u|3{i79$Y5N1o;jlZ3(&aP+aX{S3=r;nhXAn5sXbKhZgAU35duZrYs<(I=D37oYSv(lxEeu3HJxHd8<W>P&fvCx$npxIzJP5&qd*oMyf%=|!k$BEESEipV*nw!btxZ^CM$jKsqo<x+Q1~q)%wdyI-J=jE%M^>BPGE}y0=|0GZ!%h_KA1bfn`dH9mDO+|j;w{7!tEyUAzCPr?s?yDwN)0tE6P?Y#yO`L~HY~pMYG$MejBQ<Usig4`;Q|>-2vh8P4@Pq7C$qT}M~|aYqDewLH_B%>6v%hCLp$^S_Mg&4Zz5vh-y&A$bpiD&Z_$MW1*%?DGvAT)WC3NiLTaO)N+>_u)3r0XZ%3Xlf3>A3LBDp0x7h3QM|MV&Jt)2$uuN11mo6xhD8jhduI*;BLPU#Q2Br;W>h|xoXUB%Z&K2+5aNslqb>!@)i7|R(Rh=|3d3l)~gmxGAHPd+>2x{ncddBKcPEf>>BehRcoAh-Ra;LMK>7&vzr#jyt*3kd+&}+A&#JRM6Qv!M%Y9P9FQ4|#%IB?*gMu31Q9FImuhDHX11ehm{Z6H?0g=AS44UC3HMh3;w$OwV48UtdWKn#V_D2f0PidsSfSZqv`jf#f=wv>jVDkvV5MuA{(-~p<T06nsEwj;}J#pXiVU@CyaB#}rOJT3-J7a5UvovAN-`3!ab<ZPGJRlJnbntAM}n2cwK7`f0e8C`HFy~Xe$)+|dB%Z+riKOLz_P^3{$ky5P25fEmW29pfKU>07O#*)b}%#w&03&XIGIO4*!G^nwd#zKr`WMmsuYMDq#<X(Z+i7pt9K1`;G9JV&se|x*Hxh*a>I<D#OzwOMJ7hhyhc`$4tt&wGEr6tz1Tad-KxilMyBa6s|4K|WN!ik_rx0yRSQrbNCX4w`i6aTNdJ107JH+x>PWt#VOs)j74&)3T^n_Ed3I}-1^kFT{uCD0+lFDVvG#*h)YkpJ{Ey(7!TU8ZwsGQEq*-hL{P7%q2}%pdy9%y!?3G1aSP^L@h#6OhS=?NXIADm!F8_38B%MD(RNUsrnnMe3>7uI=duAUaf~nc#eU_)rs$rcoaj2pFhJGqKRz$A^XWVL^pD4v<QRY%m-J*esC1fC0pqHWv*ftWAUk2R1GqNDvI<>B@Dchn`WpMUwPH>$G1dS?aUN;L7ZEB>$Ect{1{9gzf!edzzWqiR-Pabz?2H<4}68gDlxQKb5un@YLDWmDslo_QTDpQ99|1$j6AAo7os%9B=cHN&eg2l_J)dL2zMARNINT$%#2dj7gNamoa28;-ww>n<>@-ORQCKk`o`8^|YJuuqqgU35uCd!OWv+AY{$V(pzT6`uziieXWpGtks@vt({9awQ8vg)1{#A&c$191OrL)Z8MX;)&BT7mw(3NSK6qL*_AK=mt4Ipvyg8cMPx*WNwg#!MhhjVwH!=X_cKWzF-y|qXfn*am7zU-YAG31*@-=<sLf>pI|GhwtVDKeJ}VM*1S4?(5Dtw>q``1J9F*@;h&h7IW{_~JiT%MHhfz!+ZkLusNu+WXpR0pZxI+hU#c5puOfRm=1q-l($*w8*SFmD#gaeDeeCd>plc{viDbl1REp)^gXkjQ44M!N$^|q|K&BEbQ1VrpOSu3n$1P{N+p(aw6k9+DbQu%ea_ZwDVZ(VGF{MrIg4EX<Vvj3|~`k%SHf!*#p&i@r=ZCL4eX}t*n2#}Lq*6Le~R*&e;8@eBug34g?ANzf*6=W6<P&mZng|b~kZ~$ebV{(HN46pBQifA~~v+F(qvW#j4oC{ESE@vIISVzug3}|xT7W7&LB}chJthJjVOIvhT{dVqx9GjMToDZs#=t*Sxqvuh5U=q#u!|mqBC@=CMDO#b9$DxFUx^zc5f1>nVe&Fd;ZrXE-vAf`40dgB#)VKKDRV&uJ{>L<-ocR^2S2aTzL5K}fb`WOq2>4z_IEPiXv!%LIT+*EqGxYCvRu(99st)_3&Zh(JeaTGLGJvRMvL}EK7ONqG!qZV3m?tNg$RE>2K(j?rJb^tan9*1SkfQ8i-19`n8OVq+c%=EjP{i=P7$@<Vu#=J(M#T4dlpLf;!Q3c9{a5uD`s1UPS?HNB)eh?pk%iiwbt5Eo2YGk3B7<<ysSl8)P~xe*tBD4CDvfR8mL>kmZU3z8=P+k`;O<KNPuO|^A4Z{$!^OhXcER>CXz*YPA*Qw54_<N!SR>}mAy1hYWEUS_Jf`Yqf!UvM?YD?nTt&anuj-iafV~5KG<YJA+a8sr{wqj&C)`!iNcdR*%ocem$~`CraMmz9Tae44dn6M9XUw*Z9D|20lt}p^!%)+KBQSa%LA<s^lXb7QQNV<}Jt`Vlvux@)hwZwuz6BllD!A42{2{d*xQFZdR6ZoY0$XI%EV_B>Ef(&6$U3gRUb6a)d<9bN^Qi>B6vHQ8gg&<m9np&|ucs`gm5gf$kx(NWP^IP?U}KoRtw<5uj%{S7k-Qzm8J_`E5NuN4y4BDXc!d5J0^Yc0fcrVcbDO?mtKLXeuG!9__x=H%<^B5`vEYoj`kBF!$$IPR<)%FMHbkLF8ddo?+}ABvHz<vt`FHcz&`6BKgxfmTk#+bu@U~kELwa$OFla<(V6k$>kHnWYE=yWg1S%B<xvCWBQ!AA6lw!Ah(;COS5q-Ul+nEg$7QZ;t?&&KY%jg<LJDF{*JuDDFz}!wZoBXZ4dY{2|1V1}8ICfoiQ^Ho~a%tQOZh8w9M9cQpf>R_!`Ha!;WB#Dh{9+?=9Gd<2^1mF3dfl)e=XR4HCv?0{Z;TH@g==9x>Hd{>8jW562^OhdoNaOW;<#p-JbZv$`ZlG}kmg~&jFkZhdqe%N_OK(~ujtett<CNk#L~)xXt1*Rhgj!CS@SZlPNQG41<rSxVtd#Kn~PVe(84=b-nOZr<wh?a+=lwuIGw>VXp48oLStdqnqop+&xU`Q9Aj8D#xgmG<%qh`T7`Sy3y6XS=A*q59&{4Y5So~kJBuVmJF!1Ie=#=ZI~aulR+`UO;}gPT?aTOmMzBRMv{2^PS+&_D^*zC#$`==)p6cnHqt>5~y#lzpF_5J!{5A@YuyaJwnid!Av_w5$e|L)>s=87HLKZdSq}+kcz*TD^>xx_~9PRu&)F+h|7uUWf>q+e_)<Hl@Sjf`uXfpB&85uH^L11jg`}P5jY%sLr0$;ciJEPwm8Tqf>3N1^eG-tmoAqqCsY^(H#Ip_XjalQSslzxWDftuq<BrCqjO#@&kCC78Cc%s9ij6mIe`k7kIx97`M!*vFVBd+9*jx9nN=hqY^A=8=IO@(13q15*TIy`ojL7G-M?C$w=P#NY1t~Tp<{VntkYa%0n0&JoBv;4|VVLac;FqhPlI<*R>1{MJU8?swse$=9F#P#$c7}nY7os)4&YndKR<lA|s$+@!@EE+l9^bVZLORU}9+6-M@rs5|1b3?dYNd>GlTptp_B1#gX7|nUi>qG4E>AzU_GH1q-|BATr25tPMva%qhWLAJYw;!nXg2)?%HJTYzGU#42l^%--#G1n&nwi;ESu=X}`ZJ=ZA$U_1s6Z-iw(hb1TqI&wjUQ_2N3GR8y3TK}cZz}x|9yp3chg0=U*Xk8V~ZeBdU`YbgJ=fS55BXh*Mw#KK3eLx?pg195M7^J0Gb8|Jq%XMj`+hGm~uXE9R&Rpi2R=jaFc@FIg<v_I|$Z)Qu7B&k4PyR_IY%7hDE%(Vfr}k3Fpli*L^F7y@*FY;&QsDBY=%A^y%Q2%_nzeP`{5Vz_Jb1Mfm%5h61n-S7q^W6s)F<mGEjLMa7hiXsnVe)KcoMjrwbAy#>AlU6OggnrCere1fcFtIqP7(#8obZMeN3dfoME_(@0aL(EBMfrU+k6&c}RYd~1w7_=^5KTj{cM6w`Oyqq0K{oJVVB2`wefB+JLxZwrJl?#BpyzdZ##829BbDzOR=p?3W!8h680X$P`rW2V%piIGIg^ZvkEFi{9h|`3zjzp~=-!gf~1{VlRYgH;hQO#cZCK$2C08LvF=s*ko2F)nZB+uOaX{J>C69&L_$!;Ec*T_B4_k;uhx>3qD;-2vg;Cfywj?{e4StKkKm}&C0z0~501~OQpfPU36sqG53BEsK>9G-s^LGMNrdIwr$^n&z$-=l)Txr5Sfk@?2Hb(ggLfT!B9X8=S+dS5_(%!uuIZYsnj8lbGhUitLfRH2Dre6QRJ)fE`6HUWhX0&D5mW896)&IEb;2=-cUAQN7{@kV<-i}*&5y>Ir26T;oYEd3cv1-N~yX4#8bC2s)SVYGkw7HHCD{L9>3k66g@f}PK?t$%~MV*gbLrsqd$!#%aYBbVMgMvmVh@KPZ(mA^`IVr{Yni-Pkn6|MDn`xgOv|IW<+BLgf3J}O+4v>Flr7gG!Mk8oc157HZ0n2$wqnnl`Tc=4m{xlGLPf;5zE{aA{(Fehz-1sz6Ul}oc6DmPzvUkZ8wB{8l!u_?)!5;F8{1o%3*sRx8CX<(0|r+_oCMQz*w8A8xY_)LC7^=r8{L5YFa>6Nj%MUDU_SPAg3=&JHwRa}`YfUE01`JW9tv+blK#N@bD5yW&(xV;uDa(#+W;sOmkg^k#dx{MN=?yJF--#J<id*~4kmq<V3Y^MMlvpl9CxkZ)y$`QG!n8eI0Di;m9(6W~eLtpe-h8c^uOnYIbwO(dxplQF1^rD4a&L2h<kXpB^ibepIt<$EeSNZxpzqTLDf~1p*h3c?LC*4PcMZzJIlJC(@v1ZxEvFpQ++3hXcvSo@I<k;JZ^6Fy(lAufOpnRuNS}_C!U0sty)y8uTr`qwSBag=wv6wN5S_)`}x>$zX#~@w>&o5yUZ;9HkT{Eg4V?MYDabBz*qH`W^kreC9mHa3`lB1Uqsdb>zHEyZF&uCf~vwgthyim&@ScJrnber3niQz<yIzu^7w#G&kak+<KXt@#D+s(pdEu&9|l7lYWF@n?yX1`6gP(sSzYUEdSqbJKIRIwiIW`q`6ii&hg7Mc66FaLkR|0elaEb#yN7au?==|}izTee*;OOde3w=D;yct;r3fHbrhF}@%gP&n5T#WjfEij0vOrun5E!QGpmGAox4cUz4kWsRiVup*t`-S{shq{`K;%?Rm)kO4tFU9(_^)e*yP6iqQx(MS3BvQd!;?698XHv~Z@{pJQ%1WuuA6Fg;2aI0|XusBrL_8=dm8}TBjI_DyHpByDA#`4Xo!}UR-;#h?5>tX0CKJ_xHfw3Kd3*y9Avxmds;${mMSyKtR_5F#sAmcF$+4Wg9e#L}nMApNLYEU|wL2TeCR<ReDpc5JE9bt^=DS7zNthJ2Td(C<2cs|}NOq;^)DQ5aPT~T0u)D2X+8)bYrk||UZsD5j_8AtLK#ntkOK3pzOWCR6#PEXmvDQvuc%nU5R1cV%kkvhT0B|+qGGM~_dELjJm*&r4@vK&$GGY@K#?8g%PV;amRfe!#fQxfj=hX0CnK}xd7&85{VeM^jo*@VPn3o_{{_Q8Up*0I;L5|MS@S~ne@i5W=RU-<)74@P^@5lgHe@^m6rxiA-pt@jpW3<IUI9U_k;heROg0cn7lXyFWX$*C<WL1x@|^IV0zpcGgYugc$=!4NeNo^7S1PoHM9e_{W3JY|K`(-!S=g|?cJY&$n%km{Lf&O1DpC3CZkcP5ST?Io1n61<L4_YGw6%6W;Y;_;@43&XWc(zB?0E#LSZvEL4#Bjab4YryJ_1JOFK4Y=r^UKjT8F-R~T9VxXep#fFKQKI!46?N6qAfxgqWm9%Qmc7w&8V=Om&u4Dmwe^8zC0`)ZiXtgOFXzQHBTN)^l}$un@QTe8{%3UxB?g;FqZ*+l(B+4--c6zVFao2Lw)IXvY#gUpoBOVHafh`8fZ5>4>!le6+FZ1a?FM(Fjk$V%9-<(K-syuRQUQ;K==2M`?x~Aom2#N~3o}b=SEJ82E<J~eqwAzObqvEI#pda83`3%c`0XPpAkl*pY7~bdHdK2WU<r_<gO#}?T^<=m_^UHD_=A<J#s}x<g7uSU)2|?<B@c!eX!GHw8X~Qo{2C5qbgf+nzuF8JL5lell25eVOsh8nl)$cRa_DFT{B9;OfnPtqP6KXl#wf&qQ2veN(I^0X%jFQ55dP0m{M{hRxnSf3H-gJ-#!<AU>&VE@WfvBiGZG(c!+g%ifueR7QtZ-ju}^Rd&&Rq|z*UQ#<KcsY7fS4xKprIPxz>IxYEbsxL2Uq-c@>*WHmzK3Z5}CHmMh<!!0zF8K7?7075U#?+}|9-?=$|CUT7W{?$qmBHmhw-6#<A=Yln+iqI+^^FQxq7DlxghyhZphFwa|%6(_$6Q(A&_r=^5aq#Y{=;2ut#^Er-3CaZSoQM?p=y(0ivhV56CNR-Tjwi;^Y2c#T;m+co@`t1Bg>AQcZ_O7<v??D5}W>X8(d0zKbVK*vwU84|<4-qimoJe<mChAz=tkWb#5C#}I;@x)6<(^Zx4%$Zl(23147s*X>Pb#i=gM#L8@=^}JSIK7WX*SCgf<ZQ=0h2<-HNa3pv=@Ru5to{ZtPZU0odnjw7`X*0oi}(@jGk1}>K5PHb4+K62o!qPFj4N*kKN8K5T;>G&Q(~Adh}KR+Y13CWfh;pf8q#SR}=9q&uI>I%u8-vTpC>nGW3H%GDi1}3WZbHev1f|x7>Ab;JwBWiUFwdjVE<-K22U1uTtv3g6M(OT!KQ>NO)yzX^Y`M4Dg4^?21*ylF9!}s}{|Rb`td*RKHMVHeDFoaLdD>_Crr;{h8cbX_Fg9k0<*+F^L=m$zp+70ujv$2|fb#+aR34=cbh)i*V}cWbzMjuo}C$v<tFZp`5$6lQj@kA#mpeR^y|afxyBRU(KW#p#Aux&Ct^9Svaw9|1rV*rU2z^B{b723GO3|OHWkx^&Zb&B$Dl01DEa8v>-~ZVQvga9FmdSeNg7x<ie?MG0@Fe!tkd5C-Qw+@|iy6#1t1%V4+1bnIXDi`6l3=z0l>ce>G<CV0!h8OYAW5SqJ5r4#i$7IUxL$IkTq48uPt?m(OW{)~BME8NCp7J5tLfwlFuR1n3=Z@+>7A(a0dik<HPY0r}LIRze&%AmMQza0i9~(%t=k6fZzB;8t*eL@R{Gn<35XF*@BQ57G=I5}~WnPYYMLp&>rnP;X23q9~rLot~~#{agQ+x7Z`IH#21WYD35b!%AlT1sCxQ)kJ9M-5Dd8^LVPw3ocgf^_IuQ+l3&s%3Yq3B9UF_{IKmyr$+qVY{mvF`jJ?*v<Pw~(^G4vCE}Byrz(aydA1eioy=5m9qAKZAt-};!_k+xILr#hQEVAaF<3Gxm+gy3aEvi38h4h{A!?mluZVH$8sflnwPfd&KdI(mT#W?4>9NpEQ<}Vu^q3vQ)~aBjf<8kz8g_aiYg8Ha1$Y#E@vvN-{J!dDF_!65N{aM3r-^ALoZ%O#7&;vew8i8Cz`T#;6Cem!TKFYlOcZOA8FHKrWB?tiObb1n82^It*}R(<cts&zSjOa$Z34(uv-{}BFc;~9j9M5nL(Yg?3Yt>8prm~>A{gwnz4BsLF1r_bzlv{5fgQfTk+dN;>~a1{2H{DnUoxKKE~yxoHwJ76`r)%P@~VcIs{`o}6dw#K6lrREF}sB>YWUapkB2oz{K>SSAD4qn5K{s2%sAWoJx>%hGd#l%f#l)>nRwgc75;d8*)gfG$w1y9+BadbbQY+HIJbH!yhSTrK|8NC!{NdmPbdn|Z+>)2j>EbfruyJV)c~MMz{1}r#3!<Jw*bhVRfTvfhoh{Idsf|cbj)NILdD|A@nwE<Sg4T7#Z)he3d%b04HW@mt^M}+Tw+EG4WduUBMBK^Z1X4iHoP1wQ1P0sD=+V3u|w(_WgTKlDN(|x1VQ3tQlcu6bnyd2fF}4Nv))Eo_{VDU1-7a-pl0=#5`xu08A{xNGf?u0t0H_>(hk*VPMxUmtF-x5ABb{azx-Q*;vuw}CT$UFK$RguxF!iR#e<;`u5_no7`dh?#zSubW#Wn33bhF3Jiom#A3!2$1}|~UFy~6=am9ul^{wxmxr`fw=NKP)AB{fGtpSQ;4`m}Je7>t9MoPFrm!uF89c$@1gjvso+Csq0o$vXm9m<dIz*YB)s8kfb-brPKME=ju+gYT$)kx$(x1>^1)d?X^GYTgyE5bMCDIa<}Y2l=B*Nh}<=pL~L24T+RYQ1B(G6UhP0-~FFabH0G2X~+8q?c3*5|x@_ZU`jfX>w#AP))Ds-=_^1H`ZSVD{Za>E><~mirROnfXIEWC2}5j2F$1CqN;=E6g8tQ>r8@SQ|k03MpPI}H5;(VCN`9Xwe&5Wlmd35E_v(v(!B?;f(+@e1b9^D)c5ilO<CSVbDd??2ZR|OPK+IIuSn8_)dE@eRIugq9yl$M@R-$!_Wt@niVEo5dfJFvaZV)KsZ7FU?cWbNtBOc0TlhwE<-gPyF6fzH?-6XDk@T~Lk*R+H)vOk>#Q?B|vP-o-dE^Q1vQ9hGDlcj%^qK8!kD#X8RJ=o3^IPGleR`RuGytImBDKKp?Q*S?K{-(o0<4f1OQ=SnyGpz%frmN-1`FmXZPDO;qYY#1z-I8Za{#uA^tPU@FnMITFnE_9CH9r9!Tq1aV5>P!0V}Abhhb-_q;-AVrBtVBW)&<L&HH!HA+PSk@Qhk5^=kV8d?F(X^p)zNtV8ad!r2lE!#EKgxFMf_*gJi_)fN%i(A1EdaM%k)%F3?=3L-gPtlxIO5h_TG@nU?+){DRTD963MLxr=K%SZRc4vM}R|F6}E=Ujx1TWA%5Z$jPy-%kVS+OragHx_8}s(@~V@%iQFJ!BFJ+^`OIPQhp$$FkH>ZSI{6QNNaYKcUE6^Xq~nPlBA1kwCJM_90>B=}HS#BOJ(|5*rHSF8U}7aMnE%t$CVqR9a`%8D`vLajC9`Z657(2_zU_!`1|*^<Ya#PDlkR5)&G7jY(3HU2VWysURKqN>WH^(%@w2+)c?5S8NuSFX4^;2OHPl9!UhKvrm>PpIpjyfgN&}{sMK;o8prFzc6O+IBWFwgKk!;>Mv?rNrZG&aXp>wgK>miypjf_kWbQb)>VJG7z-R%5hF8)w<@mYvBPO&uI@QrSJxv3!1KuN*-87KocyVByfYM#x5HHbKJyLe?0xF?%+-*(VqR5Q8&VaQ#n_t2D<Uix$a1xe#YA}(d8VvsT|2dg>pqeXqDCz_1`jYa$QA~le?j9SC35^+WJdk&5NFix+}9b@#E>74bHh8&<dHb@Bvkpn@=8^Fp@1`~hbYw~M#N?J2RN=8a%}+d+e_g9Di}b=v|vY0&=^DQ#WKv0msR4AVQr%*PC$zczwWE3WU9W%6B){ms>*lreIBI-7NV;l>DO%3dGoik(=DP299d0!aLPPp=&i0sg`A+AC(9W>sgMKCFkQichycth*9JfuOzva`xsVk=M~*4wY^JWL%smaVUU(_lJ%)BZ+H+?rsC4wi*64_9g?X4ORjk;enp<|T@Yl193eTjTZE*W&T#bkZ**4C!uOp)j1>~*LghKH<UZYWE5E<I6WdJ}>5bjCGy<->3f?Nm2Rfh*BsY}y}J&TM(Bn6uxF0Xv0h!@dGrx(gDPK+P{_7ndeR=d;HSq~w>@aP~`1Nk5{+Mn8t2=20sj$6p>zFK@QlD0@cjjZc*Z0bgOBSG^;)#lhtnlbj*&X!_Y(nIR^6N)SfhNk@!FtFhgfV;~1WwiG`a2tX}00LY4HkupY;RLo#6e&rjL)pfRz#AmyQkh-_WjtSvQLP+=hIYhCLXWdALUJJr-w}%E-IoiS#qii~pSJWa+%CVL$z@2aoAm0HRgKUCV`*rFYv49-<GReBozVjO3Q!j98XnV~*zOTn0bWKwF`7M1a;njl?}f4n)d-OKDN&$&g#(KZ+NF!mPR1rjiwrnFAf`&5$4wdwO>5ik3NGwc>Q=!fLWRy&;ck@g-(b;LEOX81n*oooPov)O?qh&MwaaxQBJ)#9NHYNFw3uRs5N3H?hK4Z+%P0v7((86iv3Dgx$zdJM=cYX!CPQk?oCB`x4hw}$m)^#t%h?s|AnsW)8}gkVp^0SR%hHDv4aCc{S;<FSB&t2$XPnAKvO1V+<w)#6xqjcABr`{tz7NFG=?S3WQsC->{L^}samgUCOVLBtR@8XL*9qYlG}gXoe>WwJb;updsB&pxJe}{~L6*yAlXv39b39<~aN~HeKo8JwJm}gs9*jMChEx4y#WEjCj{S}P+1GG$v-i)mqTqOll)cwsa-hOZKmv=k@X-P!paDrJYNWh5`=^j-T0!y(w(en@fdY{HdQVq!r2e&<Iw`e!c$D}9kJXyCXG*>CfouHz-2cWNQ^OUlEiKQ#1a@5<BKz9&2#N-_MljD26DRS@tdtScEM@#k#1n>HYdUnhituMs?BOTsH&XPI)+`6mfD$A=pP0sFmRst7BR~;70t5C4?^rIMR|BatBX%*CEMuI)Z%`WBW}g+%jY#b(6*i&;Yh*Vy;N4J9ya2#z<-4ZDyx>DL7_6@Bm3XwSxvAp^_6sI5j($#nl@^Rt->JXj2m9bo2m9JAUHkmp5!YM84oT&@Ykb@=@ia?r((&^h%P)Gy0wHOCSY{YTg~ZDy*G|(Z;VVz5Rp>$U-@S1+AyV>ZN<C}Ued(IZz!OdaAEcf5plweZ9HM5xQsW)JPDDuSX{g`-iW>7C_f=T7cO9J-JVlnN&oI;_P^}oEYRdqTm6wLrR;l$aOL2}z>M<s-8KKr*9#(r3X|V*X;Q=tLq1)K32pDeni@1LdQ;9;+7>+yOCq0_k?j74hsDIbOto~?!yvw9O2iStc4d4JslGV)6x}}&lzAIa(tql4BQdGGNyGxvqy?hswO%EVa@bC!5=AT^3ZWX0;qEKhoWVG!0%I(>0eiBpZ#3GdClW?xQJVrL}cykcd_AYy*3Yq!?579|sA<sNL;{3C>Q4F<5dSR+%!d75lX1`x5`Z5zcJ)3W~mgr!mU2c8o;|5h<7%>2?;;n5Z=pyQ8Dtcqs78)slwR>@CCfumi-#WJj{eTx0we5{`Bx;~xm95snOUWT>fmk=`y?CG&t=vv+fEvV}<e`Bs*_nQkN=J04v0~ct)*?4mN0<PkVHP43w1z-h>Cf?!A6^&{T$IVG$LtX`jB?c~&;!8u9K9?wN_~)4-vra0MsY|xaj{0C^@?eI($%aPU7!xgdIze)dmr$l=^WPN`R-iA^0YL`?=ytd!A|3>9VDVzribz!xMUjGYxceX1PmmRBe@dN^~JA;C3NT0MPfE>MIgvu4-mOAr^5Rfhpm~3!b=`J5SjCm1uz6{)zK)dE8GtuVf<qn5Y;BnSotBY1r??AbStKV{s3SDB)TefHlVWu8}Do<?Tqv->UZ(B9x-ErmZ~1Flv$Sd{F|I~jRy6EnfAMgW!Yas5o3CaS>OGOs3DYO63oZ?1dJ@>1FQc>^IA&Wka0#3RHaQzGpJs#&ih&7A=V1nGy6Ge9{@c=Z}A-c4kFvplE+9-@Vjb8KO5i6XFwDZ?CEQgeqE7arqc6o!ggwl8rVXpOG-^%bkxL-dLK}2#&MidPa0@8=@}%V3It4x^&FZ0_BQvVlQ`<!5lQ+1?N&4jdxb-p$$1eq8Pw~h;~!@!1C&$cibSOrt+=z5*8jvKAvfI;)I<%?O<!TrNPIsm0@TZf?4_|bibj|-8xBwVNJG-h7pU-0Yf$n=jZl=gN0UQaOnDY0`DHj`8y6;4xLPe1_XkvLiMhV&*(e2+S?T=VU4_-TB4d@+Hzg%km-Cy3p5UIyCo<ayWcZ?$DNd;&kk*R?wC_bYNW@j1G)`h5yo^+0_6?xhD-52XGMgVyirhaaHP90s!N#YKDcA0e@dGh9;t{(8=I)&GctuM~l&<n;LCpM}j*?GU-MCg<DGh*Vvy+O+p`WRv&HGN2Pb<Z0(7(qmlqfN6pCiwms9X}ie!!c+(~Q~zd`|XmQn6Cii!Cy`?J|_EYUnCUv&)1WGi@J8xIuRA_zfY$u4Ya32v??P@-33@#ALIz@6zg-<$7j`f@kE^A<4dzbyMj4t~<@Ly@Y8V1Yn}D%j>{ALxq<&lhGZ?jNmCn(VLYUV2PNS*1pSO58~W#DD{{8wh1!DvSj7;!urfc<~nOQQ2E;DkKn`Nv&>BZ&M)GD@AEw;;fmq+Lr7DO+H6^bOHV>Ruk6I?b$hfxOuX6Z1upcO_dH~CcynJ7_sOuem%&^SN=}ZqOoC2!au{*Yl0XYy@qGJ2+zC`p?KoZg-6V(gwJ7c+)Deq0P)?WDy6T9*CMdL@yF5O#x@lM>xjJJBDv^DmJjzB{e)gq|vSMDks-SPI!#xxbO$xD*SmHGPjZUlSTVhVCNNq!U&;+gBp<MCY>Gjxbll*H2b~kwpZ)djbSE%87HIW%Ks%>)Q9{SVB|Hg5)q#xsq+oXX*K%OZi4=`g)ts%?1vHKhAc0OfcTSEn4ER=J9)79D<ib^xfext$}FfsZ^aUrAFp4;SpPu!hFtzd&Ki6boID!XbZYQQK6@vLbo@kFp5qBnw`ObUSDPKXYd>BGE?_yvPsL-0l$@+(u3aj#hMgkha0NP{OZoq(4Kf>R$ljEDWXmrnZD@@r1o<2yahDgoWzJlyW@g)lfp`Cm-k&fp6$n7ZfUL35eQcDoFowMc-jnDPPNf=OiW;Jn+pOOU8!gfA=6`!}K+tI`ktAb$r6eE3w^(CfXk2+E1ASdpIFK9XYM&<Gro9yk)PX>qou*%tV(+7L>s!UcCI$)Njgq;I8YOv=0;%yre;lk+;#<hnUYXoZS;(tmbzfTA|zJ-<mG3VS?OaGJ!ArJw2*n)!1wcmxF>X@Iy)pe~3>(c%FDRcp3)!#G(J<b6U}OY^R+t)AyZi!?(=0ax7Ze&>UmHd*3LzEG$ni?@KpkZ*cA%AQ(5*Ql8CIRjKa+gEtbpc)1G=5@s#EvFcibuzn-Gy}j=JmjtUUv$Fy>litm#iv}0qd@jpf}5xd;EJ!WvcKAM1T<Q^TjS70pYk`MGX=S>=vFFXEES2cTxcs+wAFW!u<5)%1R9rcC~0D)a*0NO^lhSVvx|u#UAIwIu?L=lo7MC>Vv_6b2^LuDu)0o;*$}heQt*nEe)j0mlcra6%z>o6$D}528!B=*2?@iZII9#ls@tXr;r<j9x2>SGG~w_N_yTm6bz;6nEy;ks=N;HfU65!FsB32y0<V@q2^OD?aSH*O2V||Rwle&Awiq^aRt@s}&?1$<xIo-)Dd75~x)pZS?d{vc2M$2@`ccP>-)3Kz+gQ2%Iz$@zz2f%&$!C)DM|3LwZWR@R`!-W-uhtwAAtogj0^_K&6(c)_JCki-O+=Aqnl{t|PwS{nk<}{}s1`4KH<b*@imffnAiC{oe(?Zt-B%Hk;t0U;72$uAJqmO?$iQPwY;TbH_bI_Vi{pk8sr$bkJb6p$Nm9Oh$|+jhY%ky^LjWW<!W2DlV{lHXMB+o(2n)>_S&v(ba1s=|>_O1dYS~#`65F1_w`5&2akJ1uIER)V@97xww!E*lW=TgBTmcq%u{9u*a{x?%8;EK^$)ae&$_%L#<#Ad2!s5HtwMm#{Wo{G`Ut4M4R`wSA@;s`qk^%yU!U6%I0Hy$>02gz>Px;4kOiFJ=a)}rYqj0xfOMicV=?4oE2?-AS%<9TA$$9aEp1c38Y1i|b#(B=gA3tk5$6wTg?b<Wzj_jKC{Xo_%M@4Y@`@27^o64r>`ce8ILTc0svO5L;IcrJuE&{?6yi#lg7(J_n<zfQy0y<s3Kn&0g7X6QPd(GHIYr=o;TJo5Z7!{TIA=1DIN!S$>5OYlxn3U2dh+(CgF=C3kmR=MC@#_dE9`%L3X?98W_vfR-e)R8O9^ns4NxCmRj|6Z+qWZ9X)vLS!HsM-1Mt4A>G1?x6Tn>3UC6lu<9yGN`sCJMTIktvxs6AJ{1_*vF;74i3rIKgat*D<TFI4oM$Unmu2FjWZzw^DU6<9wQH*`T5qR2Uu2YOf8H~Hus{!xzFQ<mbz5o^UDvJ|S7ZMCLGe@(Tkaw-M_uUEfn!wLMp5(s*vRC54~#HtcOh^x$Yb~NeAc*<g*rcDTUs!f{Hk|xUu7{2~bQY+&$CN)22DCt9_PIEiDyF)v5bvLD5ZT_wZoz9lE5575tQvd0Bwk>a+PlxB7I&znt)4V%_k4B?34K3R?gPSk6VT|vb|1p;lt>x9I)(o*AdrE!G+#P&H>2De149m=seWvXI{9?bU)NhP1g|0INRL=eyLBcp=0glt3koeczAVG3ubD@uUhCR#Q-MIf)-H^GK{F-qCUX68s!kk~R&I}XYG+gZ{+E#nKwl<8$94hNrpvH}}_4OL9{XkEDTsXi;wg+m1obBkY2WoM4X9Z;+pCjx!a%)qRqih^{D80<fn|DNRSh_u$Dur?l<<Zby?bPhll&SZFFdW^bciT}+^f0Ukp@kUTzt)e*sN|YwZ2)sH030|x9uJBH0%<@?(sZs5WFZC*36g}!LgpZG7&62G2@a8zGL#^qfFu|wX;T>ghB#Ureq2Xw>(#rjsj<{YRE$3~X0I$H#$@?8t76u6nOx}_-Vn&u8Jx)-*Ija8#$@YZAN8T{{+hb79JdEQDRL|(FUk#c?X?@|>1gtnlJoMI+$*TS{~|Xy0LWPx7@NW1f~r2ZI)Z_<_=fIn!M%L6>e^Ze)qlr0lu^Ld#X<?4g<9I$1$cZTg;UfTR!Ws_ldl>9+8`ree0rw$SpTs3<q#HXgvBAjzxKN5k_q{lgd8eS^GUlNK&4M6DUQhJ)BsbME%9+MUX+lwbXSe_)#5c60FM*TV?lKY5OlB+M_38fT+6zL!H0JakmwaCn~vKNIzP*+1w1BYv#X61@+jV^rY@GO+F*hereu&E@Do871uaF1ghb;|N<yJ-MNJ?a230s~fLhRW)jjLn@7r0BlQR-4rkK#ux`@KGr6em;1|w(v;<i~@wSg#}JE#Cm6uF_`MB)QDo;~E3aTN!2DAIn^TyfTGDB2<zEF<sBu|J+N*8A7Qw}_8W(Hf({jNLv)n)4?LD60nw*-27gR7{(#*DQKL>w2@L-5KL+B6?)TjrX#dU_sa8>uX+eH!(@<U&je7Q<$R3R$k)#`MrK@mB@XA6-Uvg;VHy~7f9cW>dZM>&HGJ=6se{eMzy3dW;Jc08mfH+!=>8i*te27;c1Y+!^2|!cg8^0gWtn4??5ZN989|(<BPiO*7IS?@6T6rup#pVs$n2)Lv&iwz)d9+Rx_zq(>Opr+<_BL3l9XRc~?Aya;C@s4hHJds4{8ezsup|ax@I?BLqV5sC@tlUc1@c5zavnW{)%i{2tb-nR!#obbQ3y?1wo;($(#Q1jGJR9)WQ~ADC8OwA1wUy$aR;siSF9pbUv&!CWIbyb>b!SfpR#`ke!-;@*8u+Ie56Q&}z#JX(cBca@dfa8ZCQ1V0uzgGQk?>Wi86sz0;tcU%z8TG%#N_v+|#H0TH!wZs7Xqp0^^9Gv#7PM#3?Jh+KdVi(rq%!wa+q-D^?F}BbF#<KJIfETYmvUXAYp4;IryGsow$+v@KK~z-dwzjs-l9Ta(eFP!M2g&6he9OIch~&9jxIcja!QT$dWroF31qLKCR~~W9myPZ+KUhc9m5l+8iC8x@sFqKX<E9eXn%KMVVYM)g?;JjX^!nTms2#B$Mhn#ETem^2tw<k>!FI*b@kEJrPfHDcVw%%HhhYjLps^|~4e=Lpq?B2ml^vO)09t^ZAiz@w3UvWSdn9{ZbmsqVO#|vB5DYnO`aA(h2#PA7`;9rmj@Mm%p$JsDQQO!-f=T?0vm0oH?vOVr4U*q+8n3*!W3=Y-Ye(~~<}Beq{zTIu=VOO;U;4|X*Pe2%GuS6Ze-^NWdbB0`!Fg8Nf6y5j-$KmPWT$_KVuB%8$?9`qjoHEW0B#l*Z9Rvmnz!~35EBNT4la{#eGPoEF8K@hE<RxFMOUmB+%SM}_SYUrp*!iCL0PWBJ|4D@S>`_5oVNS(Cj2bHIiKRq*KrJfWWBch1O#3_iciPAI5r=9A9uzL6ge6=O!yzjR%{bBKj!o~z>Bb4LeB{h2_%)Xiv4y3yjR1!f#y~DNFBC&HF{Zqrh_6f$kAxc1JS1*N&{tRXqYO!Hcp*trXc~UhR_!cU%02G5pQ{z>RWAfa}WU+@N;d~9}w9|&vIZ?kurKl9GYuvfipOh>};J%gJm+iy)i7jcMb}RP4)l&Se)Rpq(20rQn8<~kaSc2@UVpvrV;&`wJvT(TUCmoW)t(`pNXFZ;J~FW5j#KrA*;rN$bClSS*4qud9O+#_G#xIgB7=E3d+<B9)0QJY<;QoV{ci+?E7xYN{*`<AtHVO!#q~@KgCo~b54kKKgHr>9SnJ~YLj3`zl*YWsKtV|uVHBMCx-oNr>c%2!;;8Lf{c8T;^4e!g<dCPSGv!(>ldx;X_bx?taeeJi6hP8oNHa`VY<)v=Z@aR&cg&(vW|$1d;}9^Ny@W_;ii|<!-b=eaeSDX2D$>Gi0vU%yYawz=6jl@@l_L9i4`Hp!2WS!KRn*=lGlQgx6U_~(zn+{ATed4MSz>o9zCm=y#=zHV^4KJ;zH;>G-xAlE6JdiKOC#Rhpo<V5TLV!a{>$|a+psmsWE>ZJ6U@?+<Ci_jB@XEJst{pX4XPrkSed7Mlld#@?WyZPa5*yM3f~*Z!|H#bs_!T5f{v`Q-00G_a<1hQ6-0&Y&7+@2>g;>^nlU|8QF4rQ$)ZSzk-kuGXE#5q%4}hnzWz@2`Zd(xz%i`ZX&L+eFCKz1SK2BVy+2&<2kg(&|1s__Gx*fRe=g~0G)HTNFYIARE^VFh;oN5T<A}rrjWM5+?O#Zce5B{&^<&YjcPjkvsv-K4|Y{`g5js6cTg(8s=l^kuZo(L<rLUR>dA<xPp>N!iiz)Y4RewOZ5_If69co!F;U&uAvWCsXwJm$m^7$cc>+m1ue*`eS3cmO#A<(9HX0&lGFGR%)^{v@>Ed_aTEy=Fw7wAZpm>X(P_Eepkw~;lv>5{waRdB2Kky@G6P<T`#0Ad82a4j{@Rp5!8o>B750fb}6LTI9$<_#h7bT-#OD-kjOj{Ju1!bfa+p(a}5;~8B^l?hDsg?XogyOH?R2}v@dNxEBNGSYL3&xip_B|+UhNdC_@($qUb2Zl@&E)#0gqGrT1E>i(fv--hqlP!_eo?BCQ~<5$Xz<|&7C^@nkwNK}bncZ_v{JRm0b2oD6Pa*1`pD4tF66o=sD-6*6L~aHJ-AC9Th3KWS)lU#GX+p@JHZ0(gbEXVc|g}YbR2yO=LpaPG|>@Y60MoD8P=7PLlhjU_^;gM#!_o02l~dEOh-utFMYFd?=<{GU7Zep?W36`$02-NTFOwU_*b2sOh*);{~OC8i5Dn@`9D(yUj8ptX?A{pKGrMGi>w@wRzvs^|ID9;s!Y3DoQSS$Dio1mV;v&NO(0zYaPq#1a159w7+<gK$%wS>#Lh7eBU6He(29&9fxLbh7*{e5E6_#xh(k0(0NE@kKp?fKw;g~a&(j3yI*o|Ilqxi--Jtv@>U)$Wf%xU)Yvr2FkZ4oWYE~d|Opz}hkpZt6bY;fExo8d(G#XpjY1XSk$kIyvp?O%^qB%~4Oor|R&4~7tAR1t<p<t@%vfU=(rYF#0&;!P4Cc>9=PLr1`W7Nx^Ou<XS4tb3a{`!$iF&I%OkFn4Umx!L%H&`C;06Dg<?+?+q!Dyo<VX@Q?NZ@He6%Pe#<~Ef`h_OyE!)M1o3zXQZq>ZT<fJYRs*5H@g1bweG0d=yzqXR9qUyq$76vuErU#lv2&M(C;oTDU-hH;^iM#EE(aE4;6n#<!1?5VH@^zDAkCL)v%G{IxMmP;d07I6N6Ks!ESFm#sAb{-toAY<!Iy9eutB0H|K=XPL`7O!^?ODDv+q=2Q~rzC{Ln(;bU%W|cIh13So{PBD?-h2KdMu!5op`)D<fU4As5=1!UAtPfSa(?a?Y7jB-Tiy;+>M%PN^O{UH_;-`79Z{fYV`QMmv(E4Qi{}kLew}wrgWl}ekiq@ZzVD2>v%+CaJ$9I5g=WdmY)4CuEWxmxXj=_3Vml@uv{DW4p37U}vnC5ekZ?4+s2Nmn{C<ErSCwbRk-L<SxbK7ly0o856T>(Y;W3RfQ<_4xDC~L*Z<44%PtqP*Hg|L(h_CTTQ6aK$H`T@1HEb%Sv#$9MluzOmW2&^r-oiLNJQ(^m!cmg5VJ37a#P4oWP8JL7^IBkk>Yq_EtM>#2Y%a#J8my-Y(mYt(&oOStYtocHi?yEAJdYNFl8t&55lz+f7y=>9;#!S^j@%8lptEe1TV;i~f*~g#vWR!yjnJg{#$&!ikKj)xN*s4eWXNGv(c_-zvs2f$)Mr8vJ(*~s3hKw=Dh655xc6u-5(hX-?lF-yaO0py?~aF*S-8>x3^_vH(BI|CLO|H<#zVudAjc>Klf4=^k3{~-uuSTZ;eZi}(b|iQNR&qbQQTD$(13A`=g|(O12`9Jqf>(r)iY#Dj-V=0ju*~ygJ@<jWXdj%lh%+)Mx`1<YRu57Af^KfG-V?jnnzqZS-&U5Si0Js8r-t{??HiCa4}HoyfZeL$RHd&yHp|j@scgqU8zc#S%mC<p#tU~9m!10mmJMAX#i<AbO2kQXKz`+7K6O)|0n3Ev%c4b=L&&T5GZWAE4zmU$s=@-&ClBVc=Lm?#?d?=Pfwr$=qM~g1oJtAEyr>Bx@<Y8sY0o9W|dP{Y~LZeIaqi%F9Ij`&_W?`*J}VgLfeDyHJZ7p+fC1kBj9O_*>>`h>AOa*g8a1q{V}C59vHoHlG8DOmf}TMxi;&hCZUWWaWqj_E{eWu@LtRY+OeZlrl&HP)+zr!slg2R68=A~5V{6vTA22%n`EQNE9lTXwpBf>2X};ihfL)ezubptCcsAmdZ}lGKjd)iwCV<szzI~b25`VD_FuYv+mUkb86z0kOF{M|8<HLGl3i_mUqp~GdxuO>=b$VjxUyHP55z3D|I}^{fqt!tqN{Vg&uc%Fm0}FN#$b{|i+~qKQI>A+N?iL%QQuX)A1^Uo>Qe6p*@BazE*3@6WS7q}z%+(C>;f=F5!EQN%Vnw@`zz2vqTb<UjWoDtTa7H7Bw;W>Q^%V6A=!EHvH*KL_6?`Ut_@gemdP2k!;peqyqd@&?E;R9!2<JeWIsaF2ouU_R?iA*2I`zJpx@HmW=_D;xc&q8d>I7GGhg%uWm=Yz$)})G<GsUU&5PM&IygIXOk;keCbo-Xo*EW)BtYJ2<p9$%q!}uTm*UO#dg8e1vlGv~TQsHMSJHH!kBb0Aiu_OkQVN(!7z^-nd3!JD$j+!c99zffO93b9$c^L5tA`8y1(wE@{c%9w$5g$rcurX=+TbFQ)|#5+$_Wa0-m`glI25~l9m^=eGO^gE2W^*PYa!fPQA-CJO^dE7RiXBRRt|}dd~;C;NG0q<9zgf;0J}f%^|$<DV8J@N_mFV2@`A=7gx)KO>^YQ7I}_g?P;!>*?aCaFe<Y%~jFq!OiT~qe-Hfotw|9?k>%;{xoTb7r8HPmUdYHwoka0RV^^`{An*CI2B`;x8OkTNdak2EoKiR;^rl1zfsu&X}3`-%Ybg*q+)c`!TSndFlHDd5|xZ%hnR2O@VPx62G8S=8L{)yb$+(9Gzf=CGinv92pLw(v$LoZmQH$2du8X2@bhSD1FhcY3z_K7)70V^=C1iHs2i%dT&nW{z<gyUws+?2L`k23jQ976~uUx6`|a2C)_A)6Wk0Eu~4cXmGdxCkqVaE@+oq+whOE11LJ?f_PBERE!XT!Bdf$$a^=RN~d+99a-T<D3L>kV3Qn!@AQ9<?R==7XC}_7xbm7%>*8md_&^BCSQzYL@Gv>WmFrV$%y0glsIw{?o<ta^~dviL4GZBOHFc=(QWDK1RLM0|1Bp4dm>n3A&zvq7_LY{0GB4fu4q6OrABsV>!hQK!~%poWtOYLOPnM@KByZU@<gNtGZbD|=ffuV{qoHoGoGxslHNhPDT5(HAoI(ii!f@`_4OaY&UU_}#-t*M<ZA*3k6N}iD5;kh!X``W7uR$|P&oWtl&<ZGR=^l|FrP$r1xnqH^8CApuyuTQy8HfRmr47;!8oG|Q33N~`X*^8K6i8%Tr3Otx%<gU3_qfUk6M6wn38$y=4M*e1ZRXk3X9NZ6>79Q?4TJfk*{Q2YDn*IeF4K;$NH<w|LQ=@|GO~)0GOe>V+UAw3l89>Jg4c*mrkL-B)+o2UJotO#tzDRNGZg7CcuRe0rzOot8DxzPSzKxrVB>zPN&?W*oEXUd67l?fINqpj|e=dFF$%@sio#*apuexm5U)V+-Lt~=Q6xg{H%jP3wNQqp&<oX-epdnQkBo#p(-h*^>37*^*nwTlwy1&9HfUSO0Bbj+MMbb6vHKxd~_(V%YjSV2Csqckm<vM>DQd+FG5(8e4$2j#TF)}GlFj+efs_K#-yldH6XJ$y91X%oBiNwyV+#w45AW4H$b=av^bWk3r(WetEBwvp-Tf(nZp@Q6plpnXfdYAz=^**DoLXdT+tdbwai1=qG=c}jE@Vl!rkqN;n>?9d-nbua^q68BK8e8lLLa7GVRLCbHG|zVtG3UxKe0WyCg;W$c4g6Q@BTeOnzZY>|LD#`X<OVf;50UOV(9zJiJI;@F$27Qg#LgJHZ7{y#n7U0k#n=WhJmaUH`TAC{``Ym|LY#r1xP&*uX?+d~<R8%tAMdgynQdMY2c)u&X_B#3>WUQrwCpa&E;XV^NMz8Qh0PARL|mEVRT02e<NqYYt`{E8I5{+t$8rf#TLZI-ZGrTw+K^P!;EI?Oye6ysNEod9sqzmXb)rZ!j5G|Lv7mPhc^`ngdOD>dqT+e*@I)p#4N-sGNVqm~#Ck!vd%3h#w61klvmk{b|7RV5=B5{wR}UsBQ3LuB(MWx2BlVO)~Sq=ZvXlVSBoLjM^u|qqb@rT!Dl(B-Fnb@drQ#+=c4|Xufy)_te-wE1bY87m-I6+^dsff?vV{5Mt$`L)6Kzf3BmlRlRu(rw2}c-2(a?QTKJn4`G3Cv=|1&@iV>Kn*S#TsLyhpw)@QYiZ%XgC_zkz09>I2K2)X80OW!h&VFrX0&OR?bZ_>8h38vZaoS<Awkx`Sf#26*m{#P!&#jlZI!{A&{IW3%ej*!}Ftu#@fuBeN{(n+={!tKe=_Cb&4}Vn$g+Mde=NTvryznQx5f6x?wer!Rl0RxQ=I*t@tL)86co`lCEm3zi>qw`U9RsgfVm<HvK5=-OL#S~AHGq;<tKYDw_Hb8-Y@jjYJUM0zT#M@460G4MfroO%e)Z5ZelDVbENMY;CfFR%as!7-!+{?iPqnP<1Q`f2=Ut%8pZXeO{r~YI3U)`cVNW%knaShtycY=k<Bcxb#_PBiqEI~x$!?I)T0?bB0NE5n{Vcmpf)C_d(o<Q(>f#H!JrOu0bVXUJiPf;$9U&sn=EWbRc6ekt`GVhD*SDxXk}nL}>p>>&^{+iA@@M?$(XLu<w591}UP-P~B6~rDMcim_Mbj=}@FGH$a?yoSA%SrJmB|@kYQ1uLS=PbSPtNr~b|9BIt07ENnq7XOWZ&jEWa(PL1b5p6e1Z~oXh;}+5BlhsynF3~oRMjxzX`3;dstK1`&mUTJ(9P$KW;V`pq$q=_gb6~Nr4frfHzBg;0z>1nOGQy>3l+@PTgoIQ2eGdJG(+}2-H0iZ1AOf-j0VgT99J$hNU~MNwp+C0>(usFk0}Z{MXWCp@Z+JP7duhvO@`?1%uTOC%U+fB2M!v`YT7hQ*u6P=~alM6hBvV%4DBU%r1EzDxeNeYuI<D9f~3iG|G)QT!bdd+yNtDYrb)}OSkj{#6=!MvR1x^0Y8=lg|W;(y(owiw51j~oNVK6wXMW(MoKG&X7YZ%G~p5-djcD^T<+Nj0SzZ`jo6tnK7mt>O1S=nR2`Gcx~oN&k_k=@#4J1FJb1j9m$<n$4lWO{s|a=dUtu_huV7sarN@cV=ow!X*;EBxB_4S+kS;2ytYI#7+tSM3fPs8BT@}LtsQhPF-}EqH|3#X`!|UdAI&02BB0HFTX<mq$#4B<RsZG~r5J$x@B1{Pv5(*{^Jm9hCc#;EqZ?v1RV3v`NSE~u<s|TyI5cl9I94?*>ipilLkXC68F3bf|ttcVY1^kpA7JM*__=;9p3I-Yu3?vXT4}qVTz~55*Gm?`@tOj=MvswbuGnm_&huT2gXZd-*Dm7%>^wB&kyT&zV(Cr2hMwg{~`AivZzwyE*y8E`vCVBCCePnkl1H`>Sv{>9}P-i;-Ljd1@;hc-8-BP)|ttR4c)vLfBI7^JN+76A<wrv7ZW>T&WV!AUP?AaVqCh#zPddKJ)Mnj7tR)qq*LM?$AzdF-fkK-2sc&)(kQL)hlg#m$Ia9SB=su?35nnemvXsmA$Q0Pv+{}34``1I<Rzd3p@r5Yj_e_EM)O3DS2PpgKpHcTjRX~X<jSfeB_vwRT{lldS2WT9hdYPa(G|6DH;r^{JdT2Knv$SxdwOb`GsnTaGn!CB*vR=*(+C_f=g&X)htAHRL47AKidj;P>>W(VZu4hIj^9bRfq_i~cp^=YesyZt=is|OQ6Py^b#XJ0u9%;vJM32bl9T#Sck_M1$Sp&yH(f+5R`lv$#j!zO;KdDL(QT+5wl^1&p+x^NHp;0f-BqRn(;5H}UrPV#!)BO!w(+?AVL57HNTrEpI+5NTh}o>J&$r^+}f1X&Cy+BUl_rSN5A3AywcZT_w?raVQ^jRfdRBjzCO!cd?}G7|!}wjneZ>;Q4F77mU*l1AH~G;Bj3wYhAJg4Y-&X)H5AC(y8jfmj%1^+(d&SnI9lndeKykwl`Cb%JMua`)<!GkT#<I?ZNmU;#WK9iYGa)nsi*!y^nb-jOgK{H1&tCl6$wB1fH=<{XPYDJk7Aij!G2><L4bxqQM!0oJb)gBySK??X0d#pF-DkxP<{=18CDhS&^_L}a(O7%oB)ua7k>p#Tf+cfouWMRA+8C3us<f+0G@m=3X}0v$-A7NMi37e?<$Df#I4ZD@>LKiHwg$OrC|?Wwt|^brfqDpMRqapU7JUbEtkn`H<F<u=S00*>!Sm|qN4xOrY}K<EJ*&aWXdtYR`@mB6O2!~(h2g4Gy^;AJgQM7!U0hi<_JQz_3cp!cDADVD8KZU1LUr6_3LT(xp8Cd=qH(FP3e3L8%t{c`m&0I?raTApM)n4ifhv5`P@FNVxjuEkqrPR_?{Bk<A*?ZpwBK313lv;jufHDEIMioPYdb3?&ixEOBiC3qNcR)Sa0K{(fz9resl)%Y3Fm|W0GR`MJ)m1X36B098Mn6H@T38zyXIM#*$Yeo6meT>uCsY(m?Jxg<<+<Ux1Ps=q^GJ9=i|MKU@`xH>Sq`%<!n;TniMuYB`UI>s`n=yEOS^*R<L}(Y4S&OuWzqe3tTzNs0Shf7*&ZZ~2efh6Z^-O+xo~iWk{wy^JujJ(X=z9rMB0`reuuh<C=0tGQ0s+W<bGCyA3X=FoU%KBpQXw%-d^S9aam5}1LiX?^dopgbD}`-abx9G$r<Dr0mwppb*`(_+u}l7p0N3${8dI76+`_$`1&GN8IelrDEN>jZk^)x7DVB$)D&lw4HuP^lf1x*|*YLIHQ|`R{f1aJK6&WD6tzGDXMcD4&l(J4etsx@efmEVLgRCCBvs_!+{q!9?Nau80-`7;{oheIks-6uQboPN_e{A6mHcYb;EXZFMG+~)*9YzP-EiS-Ggr_&}?@jZCmVn<B1`i~d-vCK;^y^`4$1d(}EbG!-pws`fpN$fwTG~7jg08h#+2N`7(DPQfW_|j+4%Io5f5}%s6OUuh1Vb<k7kBqqZLBsnMF&rxD7AW*CM#KRQ7`r{V1KS$IyLH9V-Ahr^WDf!IN8P-BCP~Dq#`|&AwaqYb1PW`nbj1Q0BB8By1VU~Pp8vC>9a*dm7RebrzTgEe<5rv9B4CF3?*O3Mo8?nGsQ$9^9Xe>7`h5Cg7SbDv${Z&1wa2(M9!-T<yf;WMaxQm3K9KYYoLpTnhFDBHi%bs6wqGO^g6Ev@bsuf%?fS&>_L9w?&M$siY(baHw-EgbqQ!L)%V_w<tl^495TAKNK-K(;yXh|HZ`ZcXpCSAr!qbuWA3xQt<@Qx%-aLa7jKOd5V!5aSm^;<Za>84M?_l$v+HXdT~N?$Bwmon!~=D)6Y=<e!?dV?a4w>P{k#~Ag_qccvDKHX0B*UloAyCn!e^GyPPmJ2swE&;k?Xu+m!bc~_yBGtc}QtM^f!VUxq&0@TdBa&SJ+uCnKIPyJMVA2VVH*(EC>qAzA-g$fCi^%ul@;6QmBZ)Y8P*YCL(9j5?_bitA*Ur&M%b47)w~H4%uVxQ*a-UW}Zp1aHD%pPuoBvR-ccYJk@>J%RcxZVgDV(4k~Mvjc-2pVG9|Erann^>=W%5uN_H3%_Fgv1|M+`KmZN!apWMIfM{=Xht(#ImMov+3sv6i=7F>>yzY;kSV)iEGf@DEg#Qv{^D_yVab{xj)r7+N%itUu@{v0Rja;P;+(bU=2MLIWuQ3*1@{*1;#dIHP6AJ6#CQj`3{+Y`%nRK{Yoj3t0Pj^c!HcW-7K8)UPRMqj6=!4Z>CfMld=lkkG6o0-aeX7>up<w>;4HFD1b!j6igE1G*43v>_PW5+a|CV%fG-ZX^7>7u;OPXC;FKZ0dGdIYd!=#2-(v;ISgU<e$l;;(5T=M5!#x+dQ9i8}f=NwIXr%)p$DW=9hvs=MRQBfC(^OK?{W^s(VWu+lT@&0+>byAR(%4>(GYlXyK+}u5rJt_c?BqPMsohN3o0b%Q;U70`He<Tr@*Fvwanob~%R2>3WGy4sST^ah|*i}Ib2nhD@ou$$!?8?6aG1gA2O;DFk39yR+=3ZbjYpE1!X}#ux^#E6pC$88`W$ZP#BnQDp$$}^DG2E6a_H|LhK@eH@^ZS{me7e(^`0WqdNaVBQBfZ#9&wV1NuTcK)C^PUTN<dUMvK5G3%j<k}-^fv}<BH5Y&3Ex*=0M!*(=5t)Q3+)SzdS%OWN8e2@rkg_&$)d>G@^<c;x_Jz<1z`)q&f4;<?W!MEIxzz2(=!0^H%rlrWFeWIK>x-PEzqecRa{P$yaR}E`m!{OZhf~%jH9c@ti)OoAC(#Aeg=Fjy5uzCv!rZCp7ejqQU7OID;SgXu+o|4qBgq@U)vV42{xECEbrk#!|w!D`rB(L`Y{bi{(4I^a`2Pw*Ib_bRJlkS^8?Z4F!l^BFUS6Pti5ggF|u;a>_>NANj`fmwI-=uI*kjwi8UC3F3Zu$C0H<A2l5+2+j9#4LbgMq^jnU9>BuCPt$>n@S!;2&xV$Hyot6p$VZy~4rj|;7GhW3f#tLB8%X4wQ9Js<l)g`tzbrbhz=ZW@81fMm{KTY9RtC!gWw4ig?x8I-ni<cKh9V35L)o}kq~tJNq`2VEmRs70HkJA(3af&;z&l@|0Y{pV`>=>WvK5dp8t}*&yG6*P>o_Y?-#Hb&fHPK6dk}QH6S%%;w1R!?bL)hn_}r%k5SHhm;cE@Ot3-0B?siyvMr5#@u`0e`-|zW`j5GG20VY3Ivb&>lCb`<7Oar_%z{sY~-V{u$3rCz}HJB#QpGNy)Suj3L8wsG-J_NVx%RF!R7{>bJDw$6}WSQ0_&8SWV3~6-JRLR--Ey+8H7c05AS*8!IHF8X5gDjT>^N130u_jWtfQa=;AOg(*&yD~M6>+H$W^t$!PA%I1M|&EcJ8{2U>)#bx-&}PVt}B5JlXUQMx{Rk0idvwTY8^=(X?t-p@T}-tRPh!XB=Q)GJ@SGx^u+U@y>8wB?`Xn8rpuh(Ax}B0yb(rTQco@j&l$P`AxCvPuT%pDPU3DQuPl?XtgDC0Yy}PSYtVXis35|5YLv!alvD}TXoKekcQ#3|c$8Ag_p9Qio(`NXrM!k`8bb9S!&d%WYcXz-;r;n<2<=#AeAZeCG0|brpJ1Z%S;T5a^ZaXIugx-TF4~nQoxvrOX5~)O@}eRQ<(4OW{<UKvNO8x62Gu4X9{pm@e{(;<YU(_T$WpBp#-D#s-*enQb<ZS0tWpsPye5fUi;yF&+IzUl`}4x5vPWGH$T$R#?>a4emBaw8t&Vh53W!5!ZLN-wI)21xJt%>P0xehS`CTK%)gE?L5csd9I+uQRw9W*<ag*0rpDO^(<pgN~Gz?cBod{*m<o-+3!G*yT4X$hmG$}j|Ysr2|4EAsrT2d}r3%V1OwN#!%=jMd#y6iw;oSP8*QY{-t$${f6P$ogT?7>`}5xL#k#SjO+Lmgh?jIt|TVudT5v3fkHns=;buRQo?5Ag=9aUNS)%1JF-uq+YDrG6Umn6jPHc($!S$xeX43mj?vn0M<~sT(Yw2?1r0uVeWUAv3#|77Du+yD-Xsg+kzIv?@i1jsT+bIDSvnGS!tFWkW|sJgC8f;%a%=OceA*)CsnreXD_gD>I8{nnWWCT$Vf~HVNV5M-ZPt$5%5f^eTq#XX{<>(9vh}Q-2mKoAMd2s&Mi|i%2}F(^HeHC&o^Rpd{JE7|e5ne(Z!TtrhyQALaU`gPzUvfv6jL{+#S*TSgg!G{1)A=o`}$7$JSfPhv}V>8u1Nqu9;O?d%<k54jz9DMilx_X*S?YcAjCsxP%nF$Md*O-D|Dj>%;2;?roWt4W!hzSyfY$LU@IzUnSAx-&qvWl>q&G3rGe^(d!a$@IXeO@E4dxwh^mUD*Rh<J-r}vSmZ5uZgy<G<E#^+39c2Uy@RrVWkK6*iLM+$5ZZ0BoHML&H=}rb%EaPS$M72yNWcDmnggqerfWWTHb+|A-$aPZi1(PC{r7qw^;L><)=WypDbHdi^3{<IAN-Sc{$Le5-e~#hHkaRFCt$ge7OOVr{fK|<NFq(99p{*wLQ$ITS{e8Q_|7fg^e){r*+22c)JIJnx%QjH{m4W7)4btzeennpH=)I++Z@p`1N;z4tzjE@@CP3V~k8oH;wAk%4Pr5fyfoxeYj&s#hflLy@2`7x5LD!-0@{az_GH~a*|HId0KaU%vcdk$}DD?)s!7+L0#Q$!=HH%x%(-h#gKTwua;7?AZ1t=-VG7iEZ9}f<Rjb81ghU;+9IpC`u(+_v&TZ_<dFf6xIpNG2bzVHdB1f!4(w4R{Y-wc73uUSxzL$e@gX|57muq)MN36M1LRDYjxybSJ!thW^f0Q<q`SNZSN#2WlF-ENe~N+AfMfs|0Wb%xBRG8xhAf{OyrBN9)Fn76x56*PQ=QNJ1z#JWsAVz4#_GXACsKRd;S}u#EKJ`gX%<bexxCsOt>C)^81N9yWdp>vhz_oKMcQJgoc8TNts@NTXMLOr;akwH<Ho?s=x4ZHe%cNo+0jO-@(((KzPkfjZuyn($5WmqtWr!M+_-quOF5^~yxO%bRa;Q??^&%{FZ&y<tBZaFgy%M(durXrT7!Azk)nj`58OZ31bjgcKl(8M7lh_j?wnIrT~nBQ{8cCii2u20^1zcAiP?`C5MJ@>Gd=fVbe-Y7a)NNNYyz8qOk<fln9Q^@-S~WbkRQO8ttBl}2|mm#Nsg06W#Q^~xSL+r)I#0Dsb|ytRsMB`GIw$|;Pgwj37SN`HF1ZJw5b&}c9w*TKV|evjiahRpQg6^SJUE2t!a5XI^A&n^JWhpfV{YL59A`ljyRcluiiyX5Cunav-sB0^&+YOv-{PHe~is`g!s(3)$=VH|27LED~GdS0ZeXOJ=F#oI|yiAgj+Xkg|JqdetcxG!UY)b;p~vrB(EmIvom(iaj)-po<z4h;mjHURG?Z<zCl=5Fwai-+>=>UpUHPEPoM9q!iP3@1!JUTJr>ZvY@tb((zX%<gl_@rh^!buuoMyHLI({{NhX{*Jk0kGJxIkgNxDU}s%-^D{Sfyv1Au`KX7Cw>>erCOk+~@;DQUzOfj}^s@Tc^r_LOc0OaYhyVgVv3p(|v0IzA-55V&-_w<2f%>i*#>AOErTxai0L1D66;Ryq$nrnC1o_2-to*{HnPUhllWmHYNLu`{k|5FM6H2o#9yde^dbd*5e>oBMd4>&S5f<Dq&d`?h|z?R1m#x7YdfTf1)FxT)88FTEL75h5;_Nr35N1c$>TB2nGk>xQj$`?o!RZ2foVZ`H?V{Oy?cwVgSYee*N@f=L%%G}HTAZDwt~IZvH=;x#^PysFq3CNFQ<0A%A~0RiE00xHSfU;NgM^9~nt`<hi-yW2<RYs_`s@%%h7Gxy(l`P%muPlMUbP!NL#flC4#PKbu%%bSUad#}F!--!O_u9&#1yNawi@vrr(XE&z%s{OCs`HC#L)0efeU-tAg42BFS78n*tb7fd2tal@uwM-N5rlJp4u8lpO3UgDc$$Nvh18;PzMgrdy`5JQWry{qG<8LBoK5lE9%Z*R>q<_DcIS(_Dce71|HX9=EXP$fePsB&uO<zl6ENwat0AYPx)`u#k#DTHvLIpM<FdNR~VoIT^_R%uHS}<5i2@0lCsijeQSTX^NN=9aGR8`3W)(6(|qw9*Xv9Viu2NERf3Vqtke4&K}4o+EOW^PpXSJkn%*p?L--j;d&3SsInF^p>YE<H?`q*yl8z|N|`gGb0_6QUUr0wZcb)POayW43RNJV&C<MO7RiGN#euXvB_!AVtUVG}EF|DOZ;n*R_*}M8a{Ps_P<+7|Hsmkd;^fpfMU<B-3;;(Y9ZA=&;HfW+F?~=(7Es*odzN2X-SUmU|Kq$@-vV_`n4TosN#==vYsuQeeb|O_bI!Rj?$6jagO9GnZYSi8Nx&UQ4M=sZ|A<@FrG)vP1$xsWL7qF+MO-GAI_;9a<8FVk$m-N)?HxGe8K$8cW~+osNpmrvtzSN&ua!gK?1%sW63fVatK{!}6rS7+tC*pjjK1%K;A~s-j4Y1Q4C^pJ7Er;^p9G6YcfP_o47G^D@eUOb4X_$ex_QRD_YQhY3hbPC%Z!8%8kk`F6)txUihf?Q9WBLHacTcVF<pM^K)j#RSDt<U|1qrB2<K+4~}e4<<|+gOZUFAsdYaC8xp*-&MBZd@u=hoDa@K3X#}5TbNvUa3Y1I+wo7V<m0aFg$ohwnsLPjM0M9M*cK?BlWzG~0tOks<!;>z#;6O55)2eY0~O+dizx(?(q(FUYs2>1iRs(A{^xv$sNdhHoZW5l8b2LdGwx&ZYG!h(U*p_v?mf|IpUH^-{<}@{oA#aFb>ib@w(L7jO{$;U`xX^j!^_51&&S;ChR&#O&V6TI{@y)w;Mv5);tHYR*nC`!rN-VA&imF@Omgv(5ApX8w2~t4J2~63rgQt|^WwfU-c)biSpVaqcK*)2v*By2Dki205c_M!Y%SY+J5O|&XLoWww#RQAA}FB}DWGZkOl?&eoNKZ`kX>44+VZM-R@a|wLQz%T?#gUdn$|bNAZMmB#l?n;nPfc*6Vmu}TPab&R8+8(3kqYtbVs}FWe#&)$-yv}bs}n!((zCfB?CoSKtdrBA`{DC7Kx3JQiMiERyrIDf)E}a6sLq@0CgRdD;*n6e04}zGBy!h73Kr0J{la24R6+mVMHtucC5pIm0`iybgXN_${JA@D~UR+#8vUev!$`2mWJrU*<3G9ULPSDjq5r&=`g%5OT?y(4a>V(T$%+mB9^=s0pb>>SxhaTE|ZFbf!Ea$0kIWbS&=J1AW!MFF}Bq!v9qN)fcwz0=;fV-R$6=)jOYqoC$4p?gT|$yLY=5ink|*dQo&#<mx%IU^4VOU3NtiLK(18_(LzLq&2meVz$hd_S&94dXDljKVk0<IGm5&fQOW0mDNz(fQB(+s4vJ!Njo>g6$V4KElro#TX(=IdGvg;24h**#A%Q%Om((;2*@|(|#T(;#;l}J3v1zf3f{<z@3hp9wXfaLawnU`CqZyCMsARYKu_6)x00IF)0>e-M7#a=<sPcF$jj|w!1^EG_f=bqk&m`0+9Zy0yV;qr25d;bV2*5xv01^OpWR-29mL=MDRrIK7xH3a`3cQzdoKc7TqNbL|g$v$7!qtZKaVhz~+UA;dCBk{$Q4uT=`X-G1?b=A8_^t6kghw%bCzJ1038MrfA@v0!rCs%z!{?(G#u;1Eu1#>I*){#g)l8%;M<FV_pctiS<RSmDzrR;SS-yLRh*2d5MlxPkT_y*hR_TyE$r9}7ZxR~WEf(Teg)aC-Q6Vdo3Pb@JYQluekQ7~pPsBM{PQo4Bc}MVhdC2%H-O*!cl2($_L~5U9-Y`DLLcz1UfZf500)+xF<PN_Ui);dn!y6bypkPQt7v5HHk*@q&RFy!f-(<2&*=L@qFA@kj1r&p51f$~(cm9H+MH@pE(zK|U;Eygc7wjzIsBmE&sJuIlEEwg)KZH~3+ue~S=tsEksu#&OUkSWwIEwlGW$_xY?dR96E@7k|KO8#M0iQUi-0gNSlSLO9at{;-zPtH|H~_`)#WH&kEB52X%uV<?97|X*27x1(upwPl*W^aMaCniFIBvk{2-`E0lvB&O;8Injj$q>1jJ8OFCv}n>Nqm?k>OL6}WDA(n4(JaEU^Nvz0QA`-Q_O}O4;<QaWthz(Md7ay*^FMSfJ2!D!j}lfZGmOI)Tj&5Z3i^!J26aH28~@79Pr}n8HXi;dpTs&2GWG71ZBulq&_3sV)ud_3f;&a&ZADhQWKeww!qFMQKsfQ6dYexObKY`xL4q!hERSTwq>>nkBoZ5t8!->NMMDj#@-xhiGT_e@kHvp0?M#e@58O1wQ1%0B~t>w4o=dUTrf2JuXVG$txdh@gBUkVtr(kzCRWGY48azg$_4Q+G;*+IGguMV5_zMF{89{MJ(k&tfbh(PI9K{KjLSK2AFPFFz3ldkD7GD@twFj^O&S;bMN0;y&wTfM`{X!MUjb;N$P(lEzHsIyXK~2kV6*cTrV!~HPKjSXd$m|K=0`YC`?Krgv;l|lH7qU1{4INBK`NjPRw$^OTPgdQsC_YCHrwB^*XBlNQVKP5ztpV3-3DR0a)Rz(QWK_EQui(zsuI4c5j%OdKLk7i#N`l&OZePyYAF_i`VgbSeGh~1%M20PWjwZr7_|qrhi;7KCZvE{G2!WDa^fdT0k|NrUOBvZv)3)CidhIRB;`P-Mrb5)Hk$3*v$4MaAjj+fGvC25D5ppc2SYky{7StFn~nP?wM+|WHTsHjY4pw_ag?e$D12_6<aqvN8{^+>2u<n!?(ZB!iQVKiZa2a8rtK{`t*`7-Px6QG-2VI5I9p(AS}y86Ncnj+?HYF%F#o2>BS=MuqNrZA5D!m)A?yI}Bhc)%r7^>UCcLiT8~`gOV_}}0vPQ~QZHUK~@$N}CDm_1?Z*%!O@;F4caJ|Mx+n&9U0*Zq~$ITzK%yg#npKKZsD02dr82h>6=*60Cwtk_uILvds4r$<Uz<F}dgWOSIaIb=@3I7u+vW0p!kw-!2^40bT2w-brXkp-Zs)gYJRE(-_;4>rH7<mj6NF^4~VB@0FLE&_p;}U};=NrU860{*eY@4I#KT#jpxaOik(6e2*KVpA>R&D$iX4U$s0RB-6=xz*S8?l00+3YEfC3$wX?C1z--1!+mIS46}LhpfNWr_&#xX%dr9@Abu<AEj_ygd=VMIC(AfL!f8D?1D<E`%Gd@6_SZy&YmT-Bs6(XCvoAfAvAY8{VP}B*njxT{I*~$*UsOOqx-?7htGFFVzU3lgca}pk^UN+1~c^_EwUg@ErvW;GLxe?>y|Vpaiiv&QYX{z_+?pkg4D#Re08$2yOjs3{#aD__c2)k-=pP-Ox26&B;A};uc*25XHy~q*dl2^uEzpA_e5qp(>U~HU^$H8J=0D2%Uc%)pC-droNHdT}N=-JXik5`1V;XJnB%&ujgRk%<pVqc^mTI&18pB)$c*vargDSiiX$4n6v<z$jmsNK`3H?kG!;F49pGg`^qZEUOWGH*Fz8i1AUh^mI+Ng*mdL1DD_-RdoYcx!8QNC$%CnDPt+8SK^sTn2y>Uf+qeWaVX&|3yFS%7|By2!)}$n*yk9JKi@s>tZTuMKqnRb-#WmFSHZsmDwTBp;*Z8}~B7sDqH9#wBkFr%m796Zkh)Usge>~Rzhvo%xoudV24REgUzOXsoOVOB6LpLcRsxYLF2c$YoHU+HDO~!5N?npC}Gp`s1oA?H2&oT<J+5X(0oU&9-OSRE-9inUIrgV>+WzU&OCmz$yq6&!umb^f$q~~OPD;Q|ExiQV3uDT^v=azzXvo&t2TjRE~Ggd!((O`{%L}c3Gn_HIxuMFYRwaCrH_Mx}x$Q96)khW(TPouhBJ<w-Gt@kvvvv<8zRF`fWt)mPbax)*2TwxKUJd-@$KYHf<727ASc$w<q(gtzG&WSljtJc3kL?}2f{cmDs5w>zcu(nBQz;A#T04znfj?jDFu7y@BG-jKhp@-HTP9U%?D65mHp_6m@@SjbqK!%4M$%_m43M^^@-IO#1T;k1x!MGQ`(6T}7c8v`O)3_JNla<oYL(}agXkX-2-8OzRG<6)3V9~Sq6wRx4Fp|326Qqp=E4^s4`oc+p;2hmLtUui;i{yFSs1CiTQKJj$Vd?z2x^uJ^PR-Dgvb?SzYHr1R(ySX1*2)X}Sz>)cPw-Gt!H2uqt&PtLX5<q$-(=&>DJ{9y_A7RMZ7S>rmM5>f(t@S02GE+E-5LGG<wN4I-dq%jY$4o2Uf)Sza5`-SAEBL#G+scJnidB{l$;7W|1p*aS{%hQ`2{00>H;4Xbr3h8k;u&;$Ly=Y<N%3lg73nmly(<eH(Z4aFm{B^JESF>h~@MjF3`lWF2zm3EEzvi&Ljw5n->k?63lDJh0h9+j3=Z9*@kby@XN7~SkR_hX3T=&x+v{9K7(l)JB{XT=*`OJkI$%=bQ#9f<!D;e5Q$RO<ypa{hY+11I>&yTmmB8HpHY1HDcTr<GLWx~QVx=bu<Q?lwZg*>yUp~<{9PSOD0+X<D1>ZAD05R?S_g&BV6$?|yrtU;ORQR&!IxsJOeRkiX#xYfM7V*GYqtPyjuN57H(Sb{F=nMS3h!lNU{gLv5q0sn=hjciS!hLn7eHJSG&O*qzW3yd6mcQuE%%XL`_>n2Z66VJ2G}v=^%6?b+YJPHH4_UcwaMc~GzsiVeHMMw?RgBlY=G4hC2tagBvCV)#B!CTfcnb`{daG5_8wqEo^naqu=`<J85s?3b|Z1|L4yS2iblW1nlnlnrA|tYzEC^72wYVEU*O{r^13mO=c&~9IwdJ*H_s^@x0siXRBUX<1^M+?{u{E9Zzh8j9D58V#RC|1_6qdzjxb<#mu*ipzG5sscwaL>F$RN&u$7o#p!C8_D2@x$<4jhZ>v|j90{QU^mj3lmgSWy##}5)80!5eh2XjdN?wUdOhD{pEwoOri!A471XGokV>V+h?0h<j$r2@WG0vQh;Uw54`QsO5jGQmDN$payq2oRrO7Gkf31H;^X3EDE;*TQ0EtBYyNJI{R9I=V<o=Lj6*FBKAV88uSmp4OcMsxde{?Sd$>*<%@WZ!eVvxowW~7OKj&cf;&}QRx&O-bvgA7nr!lpBT>C1XX1l-DIv#RHfmiZHM~hQZNvLYYt+y!{0Q(%cnQ4C*CKeJ^HFehMJ9K4V$4CyVJW(l%q=bJm&kK1){CwAokGJ4w<imD@|EAp|5%z46wKnz0hP$fHy!_OGG4{z;{(gLcA`*RQZX0HCR7C8QqS^`YE_VH%}wn7+4XlNr)bFwXhQsgkXL60un7C&T07^;H8j&N{i&@xaf>KS`$>F<i<<^P)Dd3*;nUP0;UQuqoG<Hj2mAcT(iu9D;g5yOFQQyevp{%LAN}urtB;KL7ur}e~!Uk<v@rtge0y$M8fSIEx4y^)&ksO_yOn$1A=>d3DUZShD-Q=Y1%q4Z%)5gZaeRv0H7$ZfleoX4QmsL6D5lqJoqBc#?;e>{3~RM8%YXxFreVq7=#DKVY;<KXgBdtpTkH^!s6Kmkmrnq#V**$HlF7%*ND1NK}46zTqv3&yKwu_p8qf;S|JBJ%s0;nX7;9W_DPOtHAEEf^Xpq%BNB(zV3JUi6b4pKPasapJ}oodV0f_|N}CMJu6mmkmgz%QVzg3-W}yvo^yml$u{&<-@KvMGXHI}Xc>P#K77Ww(Rri%bjFQ>Un5Zy;5^@R(c)Gwe0mo2b$E_J&Dg4`9PwmGCNXLNAAK)-8BkEhPfHoXjhF5bCb3nSLO}o6>G=`c-Gq9su5HnqgBS7Mf=0h}%?mxu2K7F&k%FW<j3~h3+^wq-}5&{50jIFC@A84jI1bb`(*=Y?ja^c!LShq~BS_4rDo?1)$)a?T|l4tI(OyGrlHlJMr4x9ovX+1&x&GYbQqmnT+ci|-qjCWU{?<R+LlVD;$Haw;7Acr0U`u(^UpxcjvGxCh<k-Xd^?1lpIB9v94yh}iMu;=)7-CH_SH9sR{`4Z`rlaN&?0##nGq$dKTqv4}5b^HapwZJ?;boJd+en1uRbV<St%CD*NRq=sl5<*_09u=9i<4~VhA(WgOgs5t?A5Apq4~YQu<p+Xwgf?ql(Ar^x9GnNc)>SBV3=jyXrlsWJy*(QQI2dp^z?fR7DEtaN8m!#3YH^T3@5LdyOe2B}tDTr(C4DvjRe{P&U5OWEGpmJk?E9j0wD~-*rx_n>H02l?M3b4Slg1CiW8Hchn5Dq-1IvPHpq}IW>zewSn)n2&vOxR>^A`iQ7ZAD_&+VQSW|q0PLooK3rlw~^U?8FPM9fUJkm&?2Qm{Lb(1bv3%T#k+-j-~8^93zW*Lkrddup11?MhZb<Pa78Z@OVB@%0tsz1tJ~j)Nin%yL-{cjy42iKlmsO2>b^Uc&uxK==UC=atS_J>L3b8hN8rci{@yZ!rP3V1{|Wwo`xZCDf#8+ESx?oKKZc$i9E#hhv+40U<RRZpZ2e@Er{4=1T+u(M#r0l$_<lM-AoQfd;y`)|siWZ$7iJA%#M_RN!X>hQSku9uUeWWpJw*KF+$*-)9WVYm#`f;D>?cQ`&u=*8h23%lAu;mvMR5x^NAYq$yWb)>pjn{(^sEM(hGG8p(o>371x^WS@>=%*H{1%gNBh@ga6Za5H7n>a&I!?fjR?lo`o7+iOsc27`w+uG}Sx@^EoxMH|d1FwU4h%UmV_32BJ&(|z8s@M+RQ9U4ShE95MFG4Uk&TLPa>A=ySQf-gt0!pT&Mrx_&1FY^?GmR1>U;l#1`wt>57`pKucV0Y077Dr#!B8@gG+>RXi3!}wpyM7B8d?Y!6=}z4<X|k~i>k&`sG;oyXnH_n586X1%>+It!por91;h<P5C|LFKUTeb|y=~h2^ivx2Af@p=vWRL2J-FD6l4jV9B~slijyb0plIAqIh*^nX?8sd_5qGxL|A+R;(2}yWf9&_eZz0Uu1G^#9$mD1>(p>Q%NMPPmPZ`P@uge_Jcz!SfkA&$5Xg#H(-weEKPM+9qml6W1+?PwexcWuV%p%FtOKGDkgbf+S5X>`2b17q<U#m+1i*U9@hVctSmF*OcpN(TEoDrbZ1*aWq4^Lg41y~-+982--kV!X!3u-B(*z3@sQ0gPuK|KTzeU|V8+xK7d^+~J5=5oBK|AU~PQ|}o~#J21)eaH9$P~<;C0u>+D!8Infq4alJa<@Ow*1;k_DVPrEIgH>dJ%ZB8+_|-LJ1mNX9>T^%kVr~im=2J+&@qGkaoS`FZkU!tNELxivc)LTvvKN?{ld&Y@!4BXDN-mt8YrOHzknyG!JJnikCq^eh#y~qZPY9`>^KdtG7;@K45jYCB&ls4Ej{@Y<`E`#z4-+|1xB6WPjK_2n1}8Ib$cD0?%}A+To8Rx=~ShhfRy+mxoPz7)dJk)A9-_ERrR8;)3IL>8%PPf?#k(2(-{$?gvLGZoHa^TYqXNjnZ46!=gG&obXK$!aG4xEJO>)Np=uB6&aP}51On%P)aN^s?|&He#P-z8urM(poP8~O;T(nkbD8D}SZ$;l8-G@2)&B-(kF89i0PzA|i0F4F?0iB2i^T!Bk6P7a42&%aoMYs`Q6XS3xoaX14Mb5sJPlT{=_rf-Wo;wLKSzv2G|agA7r<gAa*BC2hyx-Vujc;wlAX~;NkI-6%|KXDI#|!m1QVpG@QKldaxf?&Q8<xB`G>0al7~1g&w;?UYJxzu3aeHAqxGvGij+<BS2$NOkg8o-1zj<dLwL<JLlf<UlxQnF&;W)lqwz^EXqMAq;5413=3JVW;w}g0rV8OaGjtnkqM}B`XG^(!IDcs*K|U6OY3YY^c=Ipk1zqs?YgW;}Pl4dHGSbR_I-qA5M)u8LzSs=U@e`0IIo4v2RcS3AJ0?JnEL3abHA}#F`$an0uQV(PnS$PP?id8|;2w?2<DD>q&fap2djRcOrFcQ6EyEfuw|4An802bx@uK9tMaSd_0U&mGR;DP<ZM-TzMI+y<$m6}CdkYGrg=<9<C0YD{Hg+$o>5wxwk#L`kMTm4G0%KgWgq3v|OM74#)@jj^T9^n}N(Z6?2@Q`oxnbNkp4|V|ea^bK4PNFZeV7=k0LBp>)%>v7(&Sugl=r~@Q0mdVOHbKPY2LhLQ;}5~`(42|{~E$Zm-NT1KKoVn98SUZb!||_1?%BV4a%7N056c<y&0FKiS*vI$R@%7Hm+btr*dfmvdjm-N@HW~e~GGT69iRqcbEL%<tO?p|11rV{faZX+GW9zS3<BCrGEH-Kb$@BnG<6i&kLTsW3=b-+N2*U5N=Zhe0Z}o(G$#A5Qc%OkTdMS?6EvsbnE%@-^i(n;lYS8;qH*H{%`_86<(Msm;|A&vuNbVKvElO-0&MgaI&igVlZv2c5xJ;qYE+-uTFPm=oB0-f(B3#F*MAqvr9+}xbiEUu6Fgcr-t3nq05<Htb(2}+R}sTJTCofVT@4jvd>QOCW!ENk)aE_Ohy&GnNc4)2Evew(RKJ;wQ(|Bsn7Mzsu*e}-5OntdJ=I9Di2!e=$<4p_wNtjbUu^TO_&llbhiRoBMK}9v?}3hwzEz10O79-32la?DE0dC7FP=V9`+`sBBh8z5eV3cCv6uPx%r;vj+LLP7)Fto!M)$Z3otjI#4U)dJ`n;lDEQT)_`KnWa^zV5PnXW&WBnyu2oWg}jn$T|?Hw5wS-3fXM}pSTyJU241<-$ptUf3f?J;>+Dt<v?5MW!vTB(q8*I<@YYD02BGYhxztcfUi>cz|vFK1pYwN#|pn=>QuEO&b#*r?cMJ9ni+V-@1**V>T)ShCSS6#(G>u$hks8)O8x9d*M3AH?=^|4GVDl)ViqhMaA*d0m&Tm`>m8l9pN4KSuun1nJDd(z-0nhZxeCCnOe}X*IrVn@kHm`1ys9RP)2@60K2SMB+NvX-3HGa=M%jzPiK<)=msEY!`f2$>aTH7B+92_}Oe%$%85<vqpC0V=0y;zZJFQeeH$ii4Rp<ah0$5jmev)aZ$o)_}wmZrX_AM;M=%3q=Z|vxUwXzWY~-+d}@$S8p4Pg2cFNvvG2?0jut`J2Gn&A42sE>8OO~7NX;7JTT-DQXxRu1HB6RJ@_5Ln+)hs+V^h;#W{DQ&?%{1eQ!0@3R=ZB^Yf{*CzqbSBOhJf9hUDKtSR%xBUFR0NPr78w4@Je($V<0lbH86vEkTIPk?|`hLY{dv9^W|svr~qQ&fb4?Z6O5wrf2mnM*xPBgD2ZgtzDfnVnAfLU8`>1J7%1<4?8qnT@{J7H5;k#(gFm;Rs$iDdlfu^%ri_=QBb-RRLBwPj#omlS)`d=)V+>lSOVD}I`IrbBAPEKFm@bHEQpw{FD|#8A?K&84nsZg-Zs^9OR^~^+)&HrTE)ppUQ5v3C~0`M!{L@P`~#xxA0R(8G*upct)%}GCSH&!?M9f;&v<OX@|>_xv=@b7oI+&TRe{!_K<8J3iIDQtoeBqg+lD&&EB93Fc0qCU8dBq((rB^{rfqu?8~mXfvLjdX@43Z0u5dFDt{reC{W;r12k6`VP=L|8TAft7<o||^OBT4EYRr8-t_9pjfL3am109LHKK1KTlQ9~9{75&_fQ|(@5l3y=e1Foev={ljK02!T1>-nCpOh=I<=MW{K5n-lDs@Z%0Av*enoXoiWz%Url*%@Ky#OVqnxy~a9(qg<<DE#^;80(nLD#Vb-0m?_vO_dr_1p*|MkKPK0A0lgDFS;7@^i<0rV(azbW<BA!MSiy!sV5kJ<PE^!Tk1&?VF;2wKM8rg?33>2hsE0;|cLq>vNyO6`wQHirf`VU$Vz?@@=1;7)If#GAfX+oJg-?Z@}9VeJGtoPkcXUNtzRxjbG11;m=V5eML~hJx@@Gj-!M&lleR0`T_Z73WHe);Hv@Xjc)JqB0;(WrEz&q=NY=<or%O_g@B@`Nd~i@5Icy%fAlqy^ixy!Dpf3Lx`qfTyfAE3$ra>drl`@G|HenmUC4AEkV=MTDo_S4?|mnlhfD?XKLDSROmY`}M7E^6n_&v*AE~$q7vH7oAah~?Tm-D&MUCmTtJ)^%sY*%>*GNzXqM7pCg2F8bwB^<qT9U2IUZAojnrQJAhz{1YyCG$26$A((m@@mOJblFpYE34$7TU|bvE<EX-(~y-81J+5rz|&g*<{xOCpBAQNQ!r1Qwp?*_vThj<ltV<JPIwLkt7Rxj+iLZjEbwh$1E3rRAEKP%pGi)9JrzihB~c>C<3=}`p}T?m)$RTyJlW);4<c}Pz1=0v*HyPrA4I=ox_LjUgv}pv1ub#I1qf@WwOJod&lZaUD1hfo|zBO2yu*lr3Ino`?adpz1*i6_P^C<XQl->_)kCOIH1UL`ErZI4xI;|x6-Sbri<IzqoC=)boKLS#N%z;EJv>YCSd=RN_Nj8hAAj>kszDX|9Vd1`son7hd_5Qk*Kth!EY2!w*swj33|bflj^uoqe3Ttqs={Xl2ng)QcgDWL3YnwcFrJ?={9H=Zd(RU^JrgFp_G?<g%_puW3Es}!W*aLZllsF1u0}Ixk4l40XgZ!7flIC$kLyv1iimg2`GP={lvOwl7lS^SX6RX?)wCz1?La46Yu~B9U#eqFZU^Mm&I<+Cq6HtB44AH{S$pwAF$5TY~}SRJq9JtOtv*{;<$idkk`PZ<UIUZT$Zoy2(pw_0z7fpa&k`11L5~&cZW9A@D(BjP+I*d?g)09J%cb76f&X!*DkM`HT)lDG$6F?^wznki0)EJ>(xNbs&+S9A5y9(=;n!5z0l=Qo`@gSv=ad|;|@}7a1!PRlvY07PrFq>NXPwU@trrE&o|nHW@FNQFB|Y=M(OP@)3<ZBb8Rf<Kjb)mkPspN`es`o%yI|VyaUQAKm?LJMu6FwtECqsIB6(We8xTiq<<PFv$|{D{VwkZ&C`Lgp90E#;V^eLl?lko4*!HxCHT*VGBP<Td=e8qyF2^F^;<tgn*75EyQNO5&ann>i9Cw+^I<~~#*@3#9}m)H9H!YO{*8;Bw*(6{Mp$wUft`_pC3o&Qc~1GO?wwpvF*(5=%1Qdk)Hpd)>(CYvfB<Rj@DeQ0w{K|B-EjdmuuY=eDsku8tPDRkxh})UlvG^(k|jTsie?c*ricfy-RGfd;Ky%bQp_EXPyTFr4r#e4oYZeUrK%Z!1beOQ;qUc|Y1l<3SvrW(AEV!xwWlcxXXnlk6#-8vFweFS919JI50;Fa)8)+@(cvkwx_l-vj@`tuJ@qg6AFf<%uzbMf*<`eKp1E6CqS`BmmdoY^AXBl7jL9+G#k$`ZPRg8=H2gChJd2_#@QA7e??;d&cb|X0Tf<fh7Rw8$k3YKIR3GoOR|}s-;*z8&wLR3(x7B~bg9)*!SVFK9qMnw(@U5yL8$G7xX~-gk<qiIU@b`9Nwu%M32=XI9mx311$bv)#_w~<|cFKD8Ix^oWwYU$tJ@@<8kKxg^GYW%o$#%SMoTkvQ#2%5-0C$}+itg+CV|zUd&VVKzoQ<i1AGhms4V`WxRaZZt6{@*kp1A;i^J6Ry%p2no(HN?EnW-36!|<1X!F5|gm2}@u=aWp__y=g3l>KNV8D-Q6+ZF&mDa>)OS+c|$b1#pCff!|OpWSz6a0rqalC}&&`7HWNensNB26QhH4kWi)C#IX-CTVdWS%tNLQ4@4>MKK;~a-?SQs0f&r2Ktc6OIZVP@-X>yiTvUk8A7&vo~6cPx5|t_Ud>L8oqNS`v_CY|S~)$IEM_*AXxw?)wV)rpQpj@jbqt>z!C<>^qiOxkZz+h`u?Cz|ZqAfijBVc2{gHN<;N`DzE2A@(^SA{Y;s6VV$o!0rIq(UqRKb2qw%(k@Vd-(QhW!GuWAhNS=r~)C1ckW*%(-E1{hzX;N8%`LV{C;2E=pK)+TzHJaH7yL!jWyFwW64guj<pokAR`5r_T-4?8bMPtGsGGy3&|0KEJ<u2L03c?{mXl`rBbEl=Qyc(<9SxQ*pxJ+7)qA>n!drN8XBm!o^WoSq8b6u|VEv^}@}ovZ5yg5xL<H!pCv=nNbnV31iNnsao!73_g|3BD+xhRJPI*vggT-chKW^D!7TK>h-QewB+R~(&98rB2s5g_>B{H>XASBAK<B|_v)#-pFOn#;XO4`2?Y%Wg+o8qdn(YO#Jg0ysg%W+-f?QE3jD_5W}cuM?q{;6f}SD1EBS2h0!!Rtx|F^)#}-lC!FzmFMGGrg1JZyqw6gDdZ7kfAeYeOIibU)p|GngTD!`-Jc=wJJid5R~^S|moOYu7-{|!hBoerc|seKNKcWsgc=VTU3@K7i?s7j{qmlIv?_BPIFvWPs^PLFeFyk_X-+}mts!!@Z^RlH>JkP9Ho5KPIlF_{b#kUApnmHgv07iFpnCmVs>`~<58jj<&MyK;A^QH?0RsQ{jLt%U8`^D6Lwj588gG2kv|kYkXm@W+381X{LT;~@aMj=4iEkhLs>$fhn698tt814jkuRT~g^K3iQrhbtY(`bXJ<AMFW(wYDNXS<&Tll%m=8rGRKYOnCWE-5f?zJGo-qw0~w^I<(Y1&<6oqtQmT$T4Jb<`imJj?Grg-rIK2g7v7jd4y%-G<kdW6_>qH^m|IYMXwdk9sOJk&dyF$fZv2ky7NiXXb}}9)pGn35CT@x@LzD*R$X$8708yzlPIMrvvgRa%rJy+YQ%ZJ&WUwjfV7>>9rH~Oe7zKk{E{XY_?<R@!dQZ?VYl}YUbs@mxNR?&o!ef+s7nEYumn|v?BeihzzkbJOUa&oSD0y%@>-*bYdAFsFcxla#+4UdLiz5(<LHpX`XCt{6c^UWdY-+f44O36FH0j=wrr43LWRM@Yu)6Jx=x=R6Z9y#DITFLQvU^Y!$e2keL=EZ6jMC^sfTBOzZbB3JBikOa+`Pqt7N~zi#2^OV<o2oYCbK*2>XCV#?#>f_)eK3xts|<ITw-|>(kKuKQhNwcOj4pFg7ui&MG+n=?OdnQ>%|7u0$Kxvi;Tx!hXu5eXrE3tAh>&F1VHlTHb8E|(IC)R0rHu#njd7%4`=V90zp*I$si0=d<{)O@FI9K7F<_Np7`v=Ux5rXX8l*Oo_VdC`8`Ts>WfMlUxoQXz-Hlc)5X+c40DfoK;uoMwOUMBfaFfT)`rq)C=|Ca3=z)7&M7BD_Qf@nNTEox`11m3c7)+BFz3ElnXLRJb~w=wTJ`o0p8TG*nZX2k8Hm+#&)RtTY6O)k>E>$3pR?1Z4)uQ`SZX0+;{aDbfo{qDuT#ZP4>7kV(x&Cs3NK#GFIk(Af=b0f$UMU?*aYVH-jV*)4*};ag#?~k0UsD3TOx+JASweFHypTDQ8`HZIbg{ex)$+?zR}0}3s@Rp2HOy70R0QngCwG7wE>CE6?EYFQESN^{fF9{B7j9&mk@azZTArYX2fc$agC!Lr4*q(#3N_wd^=%WY~-b{S55U4Z?O4Mgy07vaY_N9M|QrtgskeOxHQ5iB)2bvdtwk|2kSy@PZ$$ajhFa_fuDU?7$es%ai7R(>Y4hqPl*A4U05wMOVuM9)WH`td-3vGifq(TtYU6FP*wb5E+s!n&yae;FAw^-_*~ggANZdg7VQ>O4kxtJbaP4g4dSoY*!MI36vQ`uK`Gk*;vQZ-%(L_v2};LAM)lH2Upe=G`$34lud|^4VsBf4moIA;rT7gOT7QHD$a4ZIU=Z*7q(qe#G7x!8;5mV(X_~Cn*wB@!#ksWnD(#U{#|&m)&4<NC)apvn)X}J_zI8c`Wz3u2#8AK2Pg?~$_N#6(tpRfwRK4eef8OeHPXr%2FpaahiAgYj2P?`0iydx-m;ef07fq?{z(5S-?ce{UdS1|Dw7;f;<^*cvhFhg`h;xxD8MU>Ro~v|2vAxRAl3fsn*;&`29>=RM<BOdA@Vho!nJ->v3HPOFifFmpcxR1*Dz^BGotU8g>cr_tr^>lfnee;`%=8kwHMG)X6J{E~@?pS^RnoCzn?ns1lNjHaK3g@)l>Gt;f6CN$RzI1#w-1I<P0Fku2yMfi7ohpJC>KANHgm4d7g_5w>33$4Re|gL9u0L;>9Pl1D1GiDt=$8=;g&Q5k636iQvB;A<%0?0x$ngy5tZFdg;mgWti{7NIl9Yt6Tpz%T1E$;*5Tg_aK&+U<FRP@C<dwOU3F4S!A;@PiKQ&FU>X9@{kls#>FmIn;u*eN(?y0NHLM-Yf0kneGII;o_}lQ9LN!;>q<cNVCi;)qsD~b|27<B>&p9kcTu+YkNgZ$%H|}ZiTRIJF4LChdykEJuTyN?(zB3zKm9cOu*$mdpMHZ+2#Sti%y^3z8&-_J<CnGeC&s1r?^PgvS*Jy-`=2k^{=;vm(IZCJZDSyDoS*qf3h`ee5!>}P{tYNUon<1$-yuxq>Sp>5b!wnZ^H3N(4H}F^mtns4bzL?8<m$&0;zz7(mnCMKi8qFuSp=OC`SSI}I7g&@)91X?llVf?;4AO%2q=5DM%ZLfp|B0*Ls*aWu<my?nr2MBA&xj4$_6vcLI6GY%Nmvy)klQa!VmM_$F{8p8yvC%dakSAZPoI*6(7}>b|5BuDaab~(f|CjqR0B%t;3`1yjELGS%H+G_t$1gQ3mQ2@E`3?6g-VpQ2ei=t)ovA_ft6gjJT|jCL(zc}2C}rWcSe41+LS5U6NkkY10e*M0+Ir!0ul9cu{VcC213ioV!??2VB$CqhgA%Q!4B9ldi6gMJum0O!IVE@Lc(?h!xRY$rK<c08Cw`d%GD!iw6ebKw~#NEPHWT3lA@^UDSUxKZ;DZtvH2_R2!u$FoH;kg37VJ>ZfsIIo6hHUG7GX84GRR=t_}vzhl-z?59{^g$f2ClD4G3%%NM2SHm1f#`!<;*gm{1cfSUgE<j1|lnk;L2pZ_@jNIshPnLOSTPXD>mKlhnN;`x~VdQ~6Os*3XZmAa*3t!DK~O?TV0dYsfoD=SG=|6Wn`{Vhf5+et00l#ErBl3MAbh;&-zS8v_cOQlm*kFxqn)##MkNHwQh>ypwSQ7FtR$2<=s$%{2c_g)TZ6v|IF7S9vkH8MyS(_*(b!%!I9a6={*{hn(QP3d%%TVuTz8eWRcT%&BW$%}coz0Gs3Nv7~l7djen!>2O(_+a-#`i|IPzhiYFg9N342#2+u)V8N=oU+OWxerv~NL{QK<QGJwJNKa7kO=_Tkbp+>g=mb)o6SAjc~4hOcRZbKPr@JFwXT+?p7m(#G#`lNavJmltT~kp;^`|ZeIO5r1L1HW27y3qf<Uw@h%ep$wrhWNwfPV9DEoOq)_nht)}ORcc+8KIsoQw8N?*0J&bzrD7&Oei9u0XjZ9^u5TLISwpAkjlE8UZeN9B4{Di|7IaIX*2hd%@n(C@E3y?$leHmAUEpPkjVM~XzID#@{;HXt4*8xIy1O+EMW@cp>J6iNggnIOV$CvwqT7g8`A3TSC0B@WOTzeOn3D2UPHOP)(&rKC$F&T)E#5eO6DNVz296OcxsUyu&icSC^`w+UH13yu&sw`db;j!=XW!Z@;_6=+P;0ldNC-)rwe=k9`3E_}9J=jvP+^L%sbNLG~><i?g9a5Frkw%m@Tf|KiNvod4Fnj|jMX<3Xr@6Tzjyb34OEN9W5tmYnjaA5IubM%N*!b^hTz5!T=siMMtR8%+-dlpT@t9YNXLVpNB<>p-u^B^FA%_M2mLo;{kUVKTY_eoo>FT6ZyAxtE?yuOGo9EO=HT<OZ|%Ez1T#XP_O*LlDUz~02oeYg*ctCzNrE*0hiGIUHfetdjDoQD^Bnx4)BEf!r|SXi`4!~J|dJlzLUc`R|F5VT1A;%eAT?U?7|0xfn@vZB+eiqdF3B0mqNaaNNRFNj5bc@s#BLhWJdTpYJMbw&|(sJxhPMHUk#4HF{d%;V`g?QuoHifR5G|6WXJiwUh^0{f~nS(;njOy1lkO{DL7bGsw8@f=bM6X<9(EdYk)RvuE=^sVh#*`z9c|5P$JWb$OmK*+qS77m4+3FLtAYKar-Zw`g*n27nnV3<ct27PpXm6sEGy%9$nA7oSawk*ax1iuY?9L+3w>}DWr2>o*8EoE2=W4eT?Sf8&n&abL_(<v|fmXY`QlbVxOG)4-_l@d!i-}$7bJFk<Q5_X4PISvjSChkl|VzNle7u_19>t2k|!YC;Dyb(2L|8-f4b&6$}xp0`@B%f7N_*LyG5#jSKq#x@56@-<(H^ratK7A#Bz?3VG;u(2<MmZ}w`zeJ|&`8yOC_PrCA6mueKh;Lptw;$eVX3RBJ8j7lKH(XrT5`tYVH@YwQNCv|02q*+qm&-2OK9DptZ+u@>{C5uMI(J#MF}lhN&N5~URA{&U$!X&gCpclbtYql&GlsuVxw$bol!iM)u)pZPnH4po#LloXLCGV{^O0O(kGRwtrTh~r{JZ3=7k!_Ff1`tSLsj#!__&pcR9ZUHPz!`Q=&wC51(FLVsiB_BV<)A&&pEONBqBpS2jkFukJoFWovy-s(!?rpj1WauawGK*_1~~A!F?+zuFjWWJ;@wVkvBN4gfG%2gSrsP!jX8)X-dUTECpcPY6^}R8L!}x3u3UVnn2xN(qXtlcOSC!oW_a12s@{HGKhEG!AHQ5h@WxqKNc#z?N7_mxe9P6^mKy9uF~r(dsD#$NDewu6QTaojj%!qO~-!o5YF&v?ToaaikDsrIvcP!XijtF$1H5DC2*X6jtbduQ@M#xSQ*-+1wA~_*{<8^+=4F^WiuHqg5*Z!m?oDMwsX&_Lu1-L*zV~ALN~kBtU4s5*k8Z4(V%SU|Imn0n_#RdY9Q9vlGqG-Ee!X4(oGA9S=*E%oNfYElqe{NED<$&G%X(PoyIg2XQ@`!$JddXln#J7KQ~vk)cAuhda7lm_Ov8W|kq*sBT0e%d-&*S)L9Z>hPYIVObuGi3{TN#D)`vI1R#F5ojXxZb)>wtV41q&Q!hspNYQwuum_<G1e;5I4Qpn$Ryo_!C-1r+8YD)Cq?o*unzC=lcqv}>2zHO!blotH3TG}R;TMinrU*O&7_$sPlS;uw1-aNX5Pe4L?OfPu31i;D?9XeXzx&O2;}4Z(1R>tgwXVl5z^dHr~_!i=V~^IrZEwQW{brF(o7%>T_NH25RkMfy5!@5nrNa!6AhZUk|?AB002ru5QX}RFqTR6=}7p^pO&Byhz<yJTSr!+Lw75cvNu=#CU))2uOfY{{76~p)D`$)qX{D&>5;tGLtwf@7bKdSE7?GpV0Jh)G8qPeKn#kMB;8X+zml@<lA>Z2rQ5F}jn&eRzQH%VPybqJ^)|Y!@6-N#%A?O3W2}_o_@~xZRK8P|vQ&1pm94aXq%0Nf#)gV+psa_b+^P5#rB+f~O<MU+ORI{;kJMJP+UQl)kqxqXwUx3NN<>$X7>+E!7RK-;(-}OKWF(?%75}x#$_gUZZq0QpA5VUbNB!_`2*gN?S!OiqU#5<+3Y|`eTe}bvlwO=L7G3lWwyifGSL&{i(HYzojt?ezJT{?Lxv)yB(4$MWYwf#*8^V@rcQnt+{~*)etPehPJZ^_Ooe|FtxfiDLxi6VKk9#c@U`3*tc6cJ4PKS-E53GYbF6>}%hn0_YA`z)8F089%S+_A7d|gP~Sr(5f%{5!od&D;G2WeIbJ;XR_4g+J&bOP^jM-z_|)6rc)gY)4G72OhV@UR-h+KGi@#W3j6IAAQ4eua73s#xG@%fg6q60%`oc&@}1IvHnTy=yV2<Kn`?g5B$(ApjwCS<Qk}hg2fvGIKQAnlOen-+~n`$i=cO%d$on9Fy_73G3X~dE7AUAs9EuAB^OFIBwx&yw}mi&@RVT6d-|u1%?7DP*^~qF;FTIC1I&~KF?;R=sz=KQHVB2$(DLi(PU8QqOzcxR@dk$t$ugiVVApl7EvL}4Dx9CmA{m;X4<QZCXSPOB7!1<gx4DzlY~tYN>W;HbqQTPLv%Dc^M}-4k}>wVd@#nSwbaRhF-B2QKT3HcNLWNrpqS|Qdl3O%+HDZheCGFRu=PN&NKLUh=^ok_=~ofn>Jb*fblXm$*;|50hkV5rKAFJ#b==&~#pWWKq~Z24fI`7;hy@D1G@M}$y&IYuL}&_GSn!K3*N}k;76Ccvpn?uCz<{E&Mj52ss3e%lDH;F>06+t?FaR7J5=i9nXgC;4vM3LQKXl@VlZsD8)JP#7OA!%-LXs$ih%*BNFd!HJ5&+<g=2t$ZZRdvgmlpG5NUTdT<bcHnWSvf4HwRZ{M&K-2i)RRx@YW3JSJdzVQ605yKl_rh;ioq?pgA^03g^YmbQ}D?8MwRk0_}P^BZo9CdH13%AbN{s7bzZvAZQXqz|d)`oME3{vb>i0<d{MJ_EOI>+Se5=rwtm+mWTNQ3u@?mpnXB$K>Bmj)Ckmk=H-fMVKz*kNC3Y-`sEwdE0BZiJ57(7$efSW2P1p^QQgJnU|sTKG*g0HM%wFH+YWc3c>}MnQ7*YsRt>Ra;?_Sh0h>1~l&<=tJr$>Z6|+BiLyk%$AvA#uaHf68=P(y5db^uiN`c|=qUW^S0$h@MD9)L)j2!(1vQThasDxh}zH#_iNDNdWdeWP5Kz8hk+6I3xr@&TJ(%guVJlhO6KN3wFS%Orj?W8hiaOY2>!ZKUg`uQ^s0NE@*TBZ&5SwMd~KW-sgzT;t9Q8IzN?NME}OF8S|h0wzc3KtcqI3P_6a2_`5dp%isz^xy$=9-zrBG}c!FLVG_d6lHlpRj__A*gdmq5yWT8ztKKc1d6SQ19g$^j=UFn_GTOLf=>cwnO0)B|h`22qfnmH;A5aNR`Vq`(~TegEGvtOJ0JQe$l-8>WDgqD>7os`U5=(qsm56vhbl8M-}Q*qC#zd*gMLA4VX-r`G<kx>e=aMOdVJ3z*&BwU~KS3fL~vPySSS}LlLUsxaocac4?)=M09Bb--x1+HOCPlarpsmQA!bl61xy!FAnBPbb9K_wVj=Wvzq^|&GJ;#-061Ojs^lK+UuGJ-E>c(1zA>}0G~FC#_OhC{$3RzGbnHZoq2*$$Bp6!P?<!hjF`TcjU-9^Mo7SKlrBBw41`|r`hW6SFy(_?RBoM7)WtKWtM+8R*91()565{VTBy{)2uR%GyQeWE*e~9O#wg_(nWA_rhRXuI&1yJ!Nl5`dEhAt~4fwrZLlbM1)KO>FZMJ_0QI-$nlM3@bp==i}v)!XphG#7)4quZi!e=-D30~Efb$HoIB9l*P<6Cn4)mOGbaD&Cz(Waw`r4C(DLazc|Cje_Do#<1350Q#|Ab}0^-lhmG_5XC3FU9asG%Ej5<6+pRgGN3fEUl1?a4#7>cg+WPb8=vH8dCE_H?mV4Ag$@0`$j?Sa9>~>0-?o)#|hAs)DK{ZtkDlvt0rFkk(YZhWz?e3LCM%4(>8i4cm@U|*VMjtN+N?e_IqD+M5KZ;Q^5cMg)9|^_Sk>QF{Qbtp!9cZNGtt;0f~OzrMrOg-VHno(r_<#;sx039YY!7vod*Hoilem1$V)lWYVOGW>#R4qh{VTOXm4UaNu!DFMO-Y<lQQ8%p;n=^`TtdkY9C;pCj@*eR-8Lh~*wl{K-C3EV}=t=q#c^NqtKuc^gGdZxE2#d**Tl8?G(+GNnrE<^Y8VssFd*`4wC%k6<916+v&<tTZlfHW~*(Nk<f%t4`2`T7p12l**27rj+lT`Ubf}GR-AHkdOT-a@5dVsinAyrlCn<X*rI*_Qxu};F@Q_=sQ((TXR^s5CvV>RVRI&6^1!0yu_riEX76++&83)ebs%+P?en87DKPzW6z1Nf+bjS(!h?PziYCKF`6dpONd2Y**8n<zLYnFIOuuan?8_cjMPTY1iv+nGC8fBb_C?`q0Z=7^9{>OM2vn)Nl!xZjre<}Ox>Ku&%Je`wcLalJ&lp@+{4e2Z+~@vE$}I%1ANU68rPvZhs~{w-_;lM4*2j4$m+<3x_rv#`kI1iz$2~~XQ;3k;31AI=%5TYJggadeGqaqq95hz>cg2=mCvsf+f>1tKNCVJp8M+5oFTVuPHPvYm16#1LPSw@CsUj?pA>0iP9oybcKdk0DVIA+sy|zB9rOw`a7Pfate2v$4n|#PxpL2sDCEw($0UEq%E@w%RF-rlF;Ew4qx$^NJB^59iUscB^2PNFicss(Ux3sWz}?=jsGhdcKY|<ds_U?#&`Js0*JuQsTqpod0}C))#1B~$AK{{C?~`cR>l|{tEq}^ZkLu}5)n=xHwIdmQrCWd4#?hmwt15s5x3>jrs)}Q08uu}k2hF1rB9R*ix^Y)+t4poH{Y|qC8yT1GqwC@`uXbo?|F^W7WLv!Lk0b`015_0g5N$$)hK<B{E`-Ak<dokRa}VDmIXx?8&L8f;L^T!Wl_aDTq(PrkY92&+VE;G@tYEC<X(oH9YudL?VU*~~I+)E$Pm@oK^~rnrE=Spp1k6`EqBLsl6e%D;iwtK<-VT;jRS_uSs@#Mi2y27!<1yw)L>VLcAV;G(in%>~9E;Yxw|3DvP`~^lYtsMWupuWnyPkF_GIV7((^&c(pTtQpf^aFIt|!zj4t)x(UMg~SkPDp6PqWAPp#vwlq97|F$(k`LoCt~qVp2HV9E;SC10}|DkE@J#doM0zL58aKAS^Oh0?SS~)n1eU7!-cyDu2-djt5T!L747-+G|~}%P%_TXCTnZu>m7p_iGi8T(n=4Z1P=A2|{bPW4JDj4$s<IahJc;WzTQ8C6TupO8<!phk;9967=9$;47-iO5Amjc(3~v(UFy4Q{-2?KcX{9GSW8C9({-~H)a9RLH1k++Zc;LK!pZb#Lc=14IWqqd4Ak>V!7}`_q<i^-M&_qt@lSc!kHWQqx4_pQ3#Qnw}Lk-e?o#r^57C#OrHqB1B{>&{mNl^5|$?haS`?q5^Omy_U!;L9$Apuf;dF`)#`kF6s3ckb`<*lOLcR8*Fd)g{NQ!8@A@tZeZ{qlR*G@xd_?jgMZ<ErePyB(-Z|k*H$QuyoQ@IYn_9HdMn{mO8j_$WwD&f^O8fUx7E`N!+VW6vvvpV)BQ<+>P?I8BbDu!TgY*+8Fr|9Mc9EJhM9d{#hI@nN({CF1NV+VP4XYQD;2S?($!)`*6LHr)xK8o|3Y51M<XQBJVS?|%RYWz-I8z;tN7V~oH4R=$Ltl~$s%J{+Lna1yaVvnj<uRNvrf_!+T+St?*KZsF#E)7nr%sPppICq|kBNX^UPLb{w0~8g%M`@oehq*cM08o=t+ord2Xm7XZ^E-DFXP{WvN=RAp1B1G{Qem&YT0_X5!078Z?W{HYM?N+9}c~$p)qfH01mVS)^!IH5^%nKga%0}wKeOljf|5!wqfT4m{I%c2*q27^P_P0^n{&ynU;TMN|D&Bfx$@8avET|s+V<+B>dLQ>1V@}4%F8H3Q7?5w@xp4{~$?^LRrZ{E2B3Wd?V;XB_R-tVQOCSf<z)Mz|4D#4@Qygv7ws7F3Aw3xw@4v(!;?W`pr4;!7PkoOY1iuatLTB?mh|K{+MhrgLYseQOLw)1dnH;w-oxYDtZg|r#!eVXF*>4X-2^GQK;J}-xbH<-o$z+7A2sWdn+EHrZN}1LK4aYqDI>e7!p0tM59!L>VKL<i>j6E9uA*3fC^GNk8r1_<pe|Mb(<w?#bR~q{Q>-jroSMYl}jBK0Zx?xeFEJ=tHcfFwcDy{7s>{sUr!yx8oD8q&vRJ;UIxm2U8uH7SX|0)*hzQ~*4&Pl-(#i%R7iR0MSU&#W3RIKAeQ%&ho~-)+;&SjbafdLvUtu^LJV{)0mb|(%jyE6%O*pZ0P?L?<8DB*#$$>#q7=&vd6IWK3KQp^KQ0`R2&&{JsZ0Kf5W6bT95m03ZH|eq;t@P{fL2G<cTi62ll%Y$c@)-)-O-MG_I0xOm#U8)uDbbkDFH&Ntyd~%e6p$c>i#fQQ&7HzMw6J1ae=?{)cHDKJRPdocU|&6vfS~`mGFZH1Ia~wEf`DqNxe=Zj*za_?4W&;WKA;gAc9y!&qPjXl=L%>WD2ciGg3t8S!BF>`|dEIF!VlP`lw`3dU|0kL7g$onbWTda?w1fB1M!>yl`^U4Z_F-hu{)Pg!aL-2!GmZdDEnj8tEW|Xc2}n29pLe2H<&R%B=l_8hvqq-S1I}AvEIu37cYkDBm^awVWa%2tC!ys%StV(>GoG3`^p4{?YaC+WiCPkbyHHed`KHaJc<i+I_40T6DApGUxi4XO7(NRqzT3I0>#idFq%de(qip{<Ikpd1daPKxhIhL*L*XB96&lQZ}{-D;1Y#Fg;GmdbaozRtgkK1n&D)ZYYC`+SqOddGUK@5x4yRlu~1znOf6?YBf$^M>np$ZmC|>e%_CQ8bZbEEI4`#K?3QQ@i<vqSx7Wn{a?g`*UuxQMaBNcxDNT)lW4F+66kC4^QJb?$*=C4=nycqDpJeCK6M`BmbAV_^E5}XS$!iySgS{-xRW8A){tGhyoHXgLYUP)y>rsgY%y)xH<G#XHi68RI*=J=j!Oyb_m$e4cjR~8A)xl*LMPMDqFPhaS(RoZM$Ld(Tu^noickrKT4ibWSN@F>i{v&QaX%<6mT<$EJNeQt)iSB#-ot=BA%tDy$>nu+Tw+^$g`Y3)gUrW2wQ$>nGwz{S*Mr`#R~RrIs4$hG03j(fa_b8adld7heBS2dj5Atzml_jF1HcFYx2FNXD8cHD5YX^s08y_*Qqw1Z{t+yk8zzPJ6FhR2HtHLa+xHY0k7h+&(rXVka0Ym#iQ?j$bQU8pTHGEAX8o4}tg|q{QBL7my-C>1e)tgHQms9HTn?<kwava4d*A^95>#uu>eye4w%tEgmG&bgH7p}I>I^Y`op-++OYt;ij-)X8O0+*Us(*ciGMnr;($fhUy71anrMgHnuZ5}$*C-T9sThQ+7XV1vbK<|>feXYCM5Xj){&l8`R|Z<^=)Ifr16|aU)wn-=rsg12nU@4B`slvjq5(xklU^8^lf1ilLq)Ym7+2SPl5gS~$#^Ic)_&?xm!X~9m;PfMsfD@|%(t}7FB><ZAs<J}*_4#A639JV&f3Jf3k2fKY`^RxBP#>t6Ku46CNsh++tYR|Sd$ajgJXh!xR$$aNRAVinNG@gUXpS^AR<_-lK?Qq_6@QsMd||K>cPPm$>Us+T)IcQ87uH;lMFZ`HO!kKu6`@fy|m9TPElUEjAshD0#P&a!yI4?LnSa|P)rAVytP{NR>@uVkcHVh(yf)kMaMHmpEXH!4>d#-k+bA593Txka^vX3T?WIMRyfzVA5L^xX8-w|w+cmQUW+`jZ8u?3MKHd1v1NE{Vf7;H!IbN2)uLQb`f0Kj71rT!(BwM=&h>Y465rQ*nv2BGhZ9L8DJYg9ohrR6uC$Zo64<SM6K>hC_8M`Uh@D}B;*rFey`8QBpjl#-eQG0>CDUvdV&l}&q0LPIB7A0(a;E<zDdcWwUX}4=SGI)NVHZH|bz_vqr7x(gpOn^X@t-<vGwXH1<Zi5lz-};Me=sG6k4P8y1l3M20e9c_$|lmZH-M3`7Z8P`m1KmP4Od8QkEFtzmcJefaUQrIp-Dgw0*JxQLU{+LBLisE%0h8_+I)U~C;$n1+pv(SZ|r*(;9@WE%qPGmaL0QE1dARUCmcs{D5j6;OO%X4BSHS~fV{l2<pXkwPY7;(+*>>t3M2HmBmWzK$KalI$=z9WHwJbX78z!YfdHlchlP<?Gql2qOuz6?(I^}=&Xa+$P+ry|7K6Coi<tsJeZwN!DiTSRKmDB;q6<83v|-~%U{6bU<o`nGRFBL~mPq!v?!~&p%?36DIWb53ID}H`D2qgtVQHfn92|zgYMB5DdDso;d^CccHe^i56ae~4h_|>?5>oF+ME}`18c}tnI=D9;Jt=SM6vG%nFWCszqgR8n$2Odi5c7&7yZ2aPgS1O>;)eGIv`0tKr)lFPg^k_jEc6V<to&`KZ!Wsw*S$5Av5Uj_)b7S>6br&V^dq<f$F3HlHeyIlt$~{hMH|B4){>8B52;o4E+9z<AU<@Yl)mXkw{Gs65*o3ORm8VVFjNW3ISzreoDv>rW6WTHXNu}pXIP|mM~y>c>1?5iYPg7IjT31tda;X%;o?p+TsT1ACHVuta$L(IF&@%O{95kZurUz5fsp};8u2?`Lsaij6<E3<bW>hjJE*}GAP>fwuhezO(=j2VQ#*=;8)LC={lYcfYlN-kC2#-|LV!h#1(JXnJMNroU{PSI+Wj!#$<N@GGNMaxz6<gjqQ-k3IciZq!+}ypIhZp$?z6_ExsP@zC}u04cq6o$HVn^P6PlJZ)Es2%XO7V25J!=px-ogksMVhs#MPxRW#6u@jl`bZ>Cb&lYIo|$ou396My!YDtXn|sKyll}vl!Qt0)zwwTBzRtgjc%TBXl^iv!R5s?eHhJO1e_XsayUK9A*Qq@U$&hGX<u2p3gWC?<7G)XM-1|YhE{?0;Eb$f4(X_jpb+ZO{sDA)bih0tICs=Ny<cH*agoF>*H`E{{JdSf#p!mjACB`D+pY!@&wE*q{tSbH#*zl9OwN5Os9!h#)36b3lTc&yG~h?fnQuayi{z9kIIjIpi9b)vfB{a5B}rQze+;Vpso7>6L?nvLP*;BAZe8)To9>jTsl-^Yv%h4M)55YgaX_wKaNO^iIO0#ZmJH<`k$;S69z<Pj{GfC_#$<m&}*F#{M0BbgWoN$wiXKEp*s;5Zsm84AA~^+fG#i?b{06<{fGJs6Zj_%x{3T+c7bO|&yK@P0X&s~fMSQPqfH35ecn6G+_bkqE_{e^jg^pxQK4lwZ^&*!&`;=@c|^qDZXlDlDg^ulRT*U_PaurS(q&=4&Qnfm=+diCX}flmYNtWU`ekt&&trNeaeXgXomNaL&c6=<xE)|pF(l{PhVscaq1ZG|Z)seB0S%4$jpdA}0&V=M+=O*jfmkZgA%5u(Ny7HKQ$`SQ&*^zt_g_dlXoARdXKwtz#8l}&yr@#afJdGR=)Jz)2g2u_S0v&_gT20$5ZD-F8S#!7^-YA}x`~h8c}(-sL>YFW=1A9`*&UhisW~ViKJaew-@v51I=H<j3k~qX_aqMqZn{}GA$Q5^3Nd#vw~8G|@4B#A#4I$3=CgN<SU^mWB@y?d2B}=<0;s73*hDxd=?=FP1cAF}iE_P;Y?C#f^jX=0d?5H^&P`K)P7naG%yC2DT8J`UGaI0wPX8W^3N*$-0^zTS1w#6Fz1dkfc$8FQzk$***nXG_qCtg89d91y;`5OvzDAk^607&3{P?*9i4gDZ;f7b%;z~#~D!j*fj)m$kr6Nd0Ss!z42~&R`eQ6^zn}P2uLvyadxa<ltZKiH#5}Z2{(YCQ<or8-Zt%-wdbu}v<*l*!^)zI(xeGw3Ce9hMN*z{s9c;j*l-p}pmgb%=@?Ju5<%s~G56$isg4M7%=ZTIBWDr5=g(itn#0%b00o1~?(378NhglCWnMj~=UIohF!(uh0I#r&?GT?N=rLeJxOFR2x{c<X`T&}Ivr`DjswCm<QxB+1Y)fI%C63~-i#47VF)aRWkY95Wcg&`|^@D0g;le^#yiJOuOd$<J1|COF?zGiW1H`1`X5wM9ZR*R+SpNJ+wB>?iW5@JQ}eQ+92KbKK&Va%F%Use%KK;pC4LRQh3X(39h%r=%S3K7N{MguHHWFJ<WxB?Li7kzjaHLCS?^5iv2H+*#iCqU+{0$1`rN?uwUz-pJ5IJr1zlD(H}0?G#@T9lOlQS{#zCN0TB98fgH6JRtVejz`B&1976{Ax>_bH;IDCA?!_b<969YYETl-|EafN<zr8>lO`hAaV%|NjmBxKeh&rn<xPXEF*%k^Uhy@M&eH3J=GF1vVeoAtVDjwU2nPz(hgnhtB>dmm5^bS}PcA%>WQ06zsRII#yp0HRy%A%l5ycp;ByxS-_q))E*|dtQl*IUuaq0XC2qKL%^$Qz{iDSm%#PY15z^*Ga{#)fZP?6tU@u&WRRmTC?h7C(C0wBEwFC9izuX3g$JhJI1NkVMo-K~`i^~Bs3GmQ4xCgPST=m<<R&#-+Z<W>Pp)>C1oE*Y(|6=2zHWqmfvft-ED3KjcwbXh0h)kglLo#Lm5)6H6(DKmG<kes?NG()n`h!|+6#t06t2t6mPn7D9JTt&L$I;1d|%+j{-REo~x|M^f#?{A!USk#LbkV?r#dHBLOrKft(+)gJX27WIq?MdoECyHkbT3FFE9-B~!$`*W4SjQgS#~S9~xy*}>IUx08=tm^`bHEQAr5^B9MWH34$T9_CVRJ)NhG3w>ene#Xr&P!Y+>~ZRyuA>62W88w0bnL(XE}8tAuGTV+a_u-jp~dhTqrg8zT1@i+@C}vb8;$0V}2me!ND0?J3HQq!;=IDGp*JjcXW)La6Sd^TERU@-yGP2Q>~uFDgGoq3B|&8`LKtx(+Gc$^qDeRV1A`EAnbq}oGU&d104`%@+`x!k%Q5>U@t*M0MAkJ{xMvk5;{s4V#S(VbUURdU}B{^&J3ujZyaVa+e?!7llSsK{EVFPMnaVgL<b^oLc1-bn1GUV&}<p){>DU8sCvx9j<O62&>A0*EsJ);9L+ZB;AjV`k9iCHrYoD|l5X}+#T|5P65kt1oyy*57|c~eOz{)t=+)kWt30eY%zFiwlJhl^0qX$KSv+|gT0x}foE6YHh6>3<OXmf*I7=q|sFl0M1{&LPv0>>6Gl{N&twS<T^`GoQn9r=O7(9(RvxP)vudJOKEb%{StT&%>jT%y0YCH97=Ovs+^=@Iy<!_o&xoTDC$cEF$V-AuH{&Mz!>0jLNK_Pzw{W*=nMw?>kQdwLx2sVfo`vc#lEHD7tirX{*Kmwv9<>jOZTQW*%^!%;T{5C6J7?xK21h+c_z!imy>V^~3c(^NM;h&6Q-USb%%qbvBT<ZLzloRSssB>}^>zx(evi<C86at(1-+s`YXEAAT8%XwZJSrVZ#r3rghtTm(=f!S)qmP-~VBS&~ebS(D#=Q!ze5VLtX(}A^85Hd*K)#w3!7{@!EITd5a^^m^f%>EXjn!%B4`!MNC3Tr+OgiST>#2);u|B(G&}7}y4`BqeaZi{}=o;H2gn5M?eKaEr|K$V<&gBZfL`<(yA&jW_lNI`n0bm<V83*ID2u2cD`E39iN<hSKwbvX|aRRX-RUrev2=F$*YHmiZ07r$H?L66zeAo_pt>Zt?YzO_66A}GdJD_1}2kSAQAXEs2bxzn0E=;0=bih4w2I<%<1XPHo9n39IBo`&Hp}&V%5c@SPMa^AMMgthpZ?&>m!2uZ04fa)H9=1d1X<i4K1kkI?3KFl)5y^Xp?!UR~WVF#hyfcOPLnoMsVGEW&`%E6Fi?+#6EZYW%h;5SKYbDhxzs{BRQnA-v2Bx$*4bdo<nwA?eqUyj4<f7nxYwhL|Zu>Q+<SmV?jEWn5KJA|^5>(lMJ_79*;iG#sX7)&%u@?SVf7`G+EZPgLs8tS*NEc>f2hS3&aXdR>Qp6BUL;LleOgyY86J(rNkQ&j-U~GLX@0tnOqDJr@3NG~KNLcIVv@CW)#dA+`i3<Z7&+^kE(?ehS9<${mAH{u<3=}Oz<&CG^e3_j<>&qzgBo?26s`8KUl`=;1Z11C)K0*458+9hh^70`yPuTb78cuJ^<UOZw8w5$W-W>WVzP1Op$B!l8Nys_M<)Cm5j?t<cw&Mg#8uKxJzzlgm>hD69uU4T_oj$*gixEhPeF1knp)b9w*h3TuQe(x<-mI#Z?-rls{D{mCUNhS$AWq$d8MJuBr45~U3T1TC*^2a4L;~f2@xbpa1^b*tM5)rztfSBe-Ro?vmWdyI08`)(fIBUhhsFClW)ZSV>9$m=bc~j#oGsUtG;YioQ_Y)jz)@wB0grbU!GLELNPg6mvm`)RUm8y4o+aV3@Pg52hrk1lu3~-IVanDQG-64o`f&^JbyJ83+l?9qC;KFi+ArN{MV#@D!ITp<ZHUmb{13lmjhmO`jBkGKAnMF#q$p+ETaQNwbR9U^1ru{)_IA<y_mt#%E)UCB84?XdF>97&acf`7hDGR1o;%JItKfqAp$0<r_jIQbet1XHu!4E}+0>qr6&ljrm9<;fV1783p=ehhP4t)IsJp3Ck1E}-hy}frogu~1!vBMs^*k|qJ~5u2zxv5_Ati`1>i}e>AGXnVFFA7(vHUmUHb_Slt7xLa5#F<BD2q`y+-UHYtqN$L-o9KBd?Hu(d(4sAP)z%pLhaMdHS7{U1jg6^Yy<`;oc3^tNQ2fr6W!~hoWV1b#BdCG95P460Q^*uxG)ZYZGI<l+LI)~)9VSI5``K^?-WNagK^ZX??%Ex6;0PtLy-s0eXQYX`0!Ypolqlmzc^#*K`*2U8I>Ls@@x28P?!TmXcpV99=|SXXT&(vgP1=vQ9AYVw&Ri1Qf8J=rWtYt+~37)Ff^DQ?8?82ZaUmdgBglvu%5Ezp?@a@r*!QCIW7`#9<ax9k20D+f7vCF#OSce73q8K#CPDqA-))vtx;^h-O!=Seq<3OcS#OV^lbd6P`noU`#_2fx=yy|-s~qor03A{oiBVfBpKWRT9EBr0qqqM%Q=1jVTw5Wkm}n_<W$H{_Mc#-GYjRR<q^V>49hBsUKl#hI;lTv7D{~sImalOFr@k(i`s+et(xaJ4uvK%4n?rh6NLj1jjk)<C&79j;D>?>`fFG^^7QJQIx<|63zl-D4_HG7@th&r?TC5*tA?W-pR-GxXwK;PQSLB0@9^0|Kl_;_z$JZaDevU}Fwmu^hu1V{|5Z`ba~-Z53GE-@%yqZ|5#~DBe!<6otM|PQzWn8{v%h}~u3B+azr}gx_*j@>ye!odzUo(re`ex0dR^V8><pF_bO2n4n&Yu0|GJF759PY_NDLD7Lm>kd`PDZ$3;}G~CJPrgSexwc3NHUpGh2cn4V?L*dvk?Si5SoxWqf1>XhpEFU11)z9|n{@Lf~QPp#l$@bbbFxxI*anjfZB?Jgy(vPl|2*$fcjt$!%-z@}TvOl}J7D_8JEfkdMUBeTUhK+zkPIb{Hf*)|30Mm~In(JN1JCP$UkGZ5Snxf1b%WeK-XIO`118Gc=fF3I2#^Yb|11;N=BZAN%iX1#O@w+x?E4b4`Iqnfb<BDvsT%{*pOZHSNea{#XJ^h>UX)9!m2%088UD`5FE*4=cS>$_q4&BdYB{;rbe(@QLyc!9dXjs(ED4TX=BLjZMAbj~ziC93y85EZs<JQhx`kA9UTe$0|yhnbc+dFW50o3mGCGG2BXX?ivHq4%2E)hJS?IS2gYK*}$6*OgD~7d*Uj%Ke^7UcW%AU7<~vBP7^1Zh)fn_D)d;p&3MTd1!Yu@oq1E6!M<XGg`g?PT;4`k>Ntc6u$y-`SU<aDy2!w9K60pd4>S@l<ed>PYKv4T)r!!Qym7Xk7xHieYLbONq#2m+Sn34h(eu?|I4f_S2!z$7KgD<sSCX6HZ%4OjV(S2!jB<}luvSK;eP$=D>TE9P1t64$W?p)t=i73H$9p)db<fs5Q<vGXgYpb1R-^#?K(Fs5CJ~^Bn}UPw&GH=b1>3qB=M}V$lB<%6KLKs{RWjee<Clnd=Bq-qxn1DEm}f<M64{yY4Uig$VpwK!iJ)LCO)^CNv|{-=B=rbxnYw9Ck*#&}KCYvw>67GhO7O$epEJa7y{ZRIh)xWCM@0q+ruG!`&H<G$!2^LF5~oSBcZCFLW_GaPiSUj2DCzPqk#O|$-WPm&x(xb$o}yoqC_N#lsRCHgHo8w(1k%5?+{h2ZH5vA|;Zy+DN&d$FKD`IM_&2oc%SMgQ_>;;pO8pRgQffrthfW>f#i?F6pT?2rRalq$eOv6_^$Rblm<8I#Kt9fsu_pSI>E^{edkaVaW+7s!wY#l~U~=IO8Ww)2%{a>sl|(Jn=q0FhtFr4;0p@8;zHJCtVmsq~$1MH`Jz0#3VPFbmaqA4AKY~<f8>C7_7K2azd@qV>KSQxiHDy-jy8+Kv7*=&7#Yn{A6B_II#HO-ZrO3~Ky}vVRy#sB|6cCzI5^-@CuTZUhbw_}SCl9d<PncTq>GOJ@+omLXLtDpIjI>QSZ`V%HA5I&gfmj>qP7EEt1@rj|OAwoS_w&7&p1`-j$K&=M2RjWeShfFlNMb?Z=IdA2SL?jzt>Ocfu$3R6l}90HyU=@a*taXa<6y(VOdmw8JNkn=1j*AIPRL|d>5Y!r!;VB72eW8O4%A4&EYFtB<}4gw>RE9++FsU<fkg;!93gX}w-RjF*hWA9LJZCKO`)ig5xtNq3H;qnf_Qzp+`VpeL<_|2?APN3=m>H~bYS6#{0rIv8@CcP9)wDDBkI{2j{xA*1>vM2E^*TQjcKta<pru>vmdlyoD?e$IVs|mlP1u2e|9-3bxUh&3qQHA_LI}szf%eY2xOAP!Z}|oL4XWMYy?EcU1V9kdo;dM@%WlRs%lZNtso>?UN|Rxr>e}`7a_TeT3ePwzDqxS4}S3Q!O%hhkt`>CFySarEqG~HeGn%>z%WoU50i<5_-3uL+}O_Mue5)rlAt{PNgtoii^OBb0`6EeFB3S-*{-ML_J$f#50!A5MQ6BMR+&mFgsK=vffiSjB`)n2E#Jfnr1W5(>o}n<sqAUCH$Z^~=;nkt+d9}Ph%@#Ahf*q6RokId)mkn1HCaX9s;~q8nB16bJ5<d;XNe6z8Q7+?y7}Q(Xi*!m1^2`WAjqr2sxH|5*cFRt5dnOQh=^_yrQ*u{2aXYYT!n6mPT1UJS4Jf%7|+QpW}g6pUiIR+;aARCnV`Z6p^%OS+PKv<-S)z!?^SGRbL=&~K}{-m@&-7DR2(F<B9chPkoH1HW?dma&D7EeJ-R_vW<%XT2Ij%98S*WCyo<|Lnt@mKLS;)UmR!XOBtFD1V1<B>b_RcjTU=;oF8K(Jw^>qg7oYr;f4D|)E}WwDh2!>qnDio<FS_>WxptG$JpQEYJMflBU8NoNvBeK*m(77P&t~_>NZm}7fJ6h;J7IYC4tf`v`C8M8Ar2jQNKC5C0%#BI81+zkL3)XHuqMeWG!_ylIhGV6r~p_C2l~q3dHBTE`sT0AY&$+N$$hi;c*_TTL7|Z)9@z_U>Q1GB6o%=OPQ$N%=*Z#gav;VlKpLD4;S1Pea`qtvDA>H;K;cvSLLR-rKtms+Z2_Q#A9}=tpYUc+<vx5qyDvQB+zOj~0^19hngKPb@HuYw`{s=K2G3Jfk0;9n0bKZkL3TEFw&l`!!qw1d9i0Ib2x1h`NTHV>MWZ7tMRS(fB{^Nq3qS>{uuJf<G4Kye=~;dCG2=%$38^RZ*)v4zt4{ZYrz5}DRuINUTmzP2H})J4|F7U~bSvxOK3q=q{L$CJzRmM~OQgar))LOyw#bNs2sxapL80O=)z13#IhZl<-R6GoK7rnSN`%jNac(Qxh0oOninF*y$apgx-4btNr66=}kRT^J&?p}EGGNQl!Rp|>{DyGxyc8kEtS~mk9S{^RhQAFk@A_E{?4O<qlsoYi(m-n{Vz%E(mq$pMYp_}YVRHl?<hoz{X(P{!aJa`guo(RjWV)_>_iPcIlEWYaS~Xi@{^M+cqHX7?J(yauvNJZ2qTbnpeX`_8OVKyQ>GA(|+82!SxB~Y~(PU{em~IHNkPt<h7rf0Z=??YbIp<~At!_KDbkmD9HaDR_y%82Y<*S_S04Aasi0Q$0u?c>50N`Vw{p)Cr6wsDXT4?-%%`Pgtt?;)^S)|=nw5$%{xoImI%Xi!f<4`$RVg+_M(CZVBx5m5h=`?CieCp!g#a^%cfvFVEduwMOk?_t#=6*02cTl&Mt;Wf-2;I+CAV_fpdIV{HheFFV&Oz@`z|9*ABQioJ7cINs0#Ru})>(|q6X<sd3C80d#p{=T@0FE+F+s>+SrOO4EdE$U+QzOkPk*@4Z#+N9Pda39LdxyEwcNWrTW_UiqxO1<@hi2^+)M6I66%8@?sRI<o=e8@tfZft6oyurXl|b5N73Us?~n9AcAc3oMR9UF<322Pw(+(s^fH_-<Oml@`&lmOZ?N$vV+1HF&W9T0LY1|XJi}kB0CltrM!EQ^?ayN$p&txhh$d7tbWh8ZM}SCx|K8AghL-1B<uDV%6(jtSSjR%_)01I8{ciXL1Or<|c@{&Ibjmtts8eZ8Nc}n8!*16;rf!=TSCg9*k#`ldF2`$TTY93eOXoYca}d^g8%*RGD%+NoiLYb0jN}>q>vJj7Q@F&Bs_m_-bRytqvHUJZfq29+0(KjGJPj?ulw|QzO@_=#|AsciwUTgTK{;lY7!7york+Z}s}0CPdX*2%Pa@Fu%pd>}<!eCMBj`SG>Q12Mc8OC}%|Rf}X^(;TnHBdFL&B1C-H9u9*qD*c%tBRvf=Hc|5D-@Uv?b-nPnTvE3JjwyX1}K%Kb31&D-1*1dCaCA0a&&%bQ!R-*D&c($S4gR0CZmBmRM#J^m;!ueIKRY(2ZO8aGct-F9QgmQavJz|J#|4nDumzmyoZA&rFCcm3ttg`Nb9jC|pK}Z$eR*4+r##B#5)b-^l+JJt{k_@pC4_wZbe<JsEFVsZ!GvFcbiza|g|)h#A&EZmUn%(Mxb#eKYZ`t07#rKtXbumIHovWfQ&|zvs|zn)hK~dg!rYGI>K|mMR$NFOE677sb+(gRd<Z+Bxt(_*HYz&h_ODu_2pwddhc!NcPQ?RWWeUA0Aslg+OgR%5G-d%)gM{DCKD{kA#+~>N@ntL^eld1?)?DaS86&Q;P4?7|los*sM{_vsx0tk)52|%w%zPE=(lx6qN7;0QUHyREQ_SDrFCl&B49Bq}mt}`j3b=2}9xQ9D#lum#FcNjMn;>e?%6$Jt0N@oty^vgerVtB=?IsgFHn$0hq)3mdz4OONxMJtHoN$;L>Y`t?wRgtx(Ge7nQAck&;I$ey;3_M!!!dSx`TZtmGTgt%F9cNEpLVVw^v=t7{)nDj3Z;W|Q_!?)gDS?Et-ef7XDqrf88Ofh_qphqEL8EH}d<Ag@KxNMnaoxQ>*HLatB0G1~;Q#^zm0FetOK?5>k;^rT=mF?u{2#eAQVc05REk{u}<ZzRQwZ<z}JaV~yTA65v5*uiAa=m_EVE#u=is8RpCLFE9=)?;ed`CjC<R%q7?!MU3`>>`WTXm^G*KTt@ENEw%E_PWpiI(roCHHyCxSKhH!vb_Ja12Fk!F*RLbcHuqC2LkpkWSIU)umdo=;aCo`X<ZqmICiiHP*S-2e};UegP3YJLo`3zS$jf54bZ<}Stpcyz=S<uMyTt^$z}mW_><hkbRr1Iu0O#Kzzt%5jc$-9-~84s$CQ!YQwIKckIhVyGmh)8P4eJ*)pxs%HuGT2j2`nJZ48twSeJVf@`HZE$H4?Vq$jUiTfwrkRIw3ok7(!Y1p~prO*?3Jx@&x3S=fyj4l+vSU?9Itfd|f<Xe5_)EQ9IKQ|Xw?GG4Vn_bFYY1dzjDVx|HaUoh*h<zdWshk8L^_^*;|ZT1YE>9KFp3rJF4GXnC4shuYMuLeR=phNIG{>&@>d6Q}a(nMP#H{SRjUu>^Gj-dYQJ>3j9?JQ}tlm@^!tq+I#z`j{VY#xoe`mDi1IWOGb+deMJp1_?D_W31WoKf(oypB%8V)O#?!pGq8pdAL!;0_e2W0;Bc!L)`L(q$W5a_SZ0xuaY!7J4S8F$0bn1-<Q%5o|;{iv+Mp4LURBZf7E^ie`*hALEYY!en?YKuMYnLxmLL0-MlI!5&j@%aRlZm_sE%r#Y;`+S<7nNZHWbq>!2q`=O33RX`YO%MNT<sltCgcLA&~d(wjJ2%ko;n@htchDY);^J-6H7_Or!9OfEyh)7IQ(`QN27YK-E;{0wK(C7y*5*VYI)9Gq~WWe#%)=$hsGzb@LO_);>r#3ch+rx{zGzBhtJs!Atvh$ih{r2aN>%re#8hor?BTRD`T`LycgSDl|0b3t$L(zXHJO5rYGEc%DLHN?!T6kBkeh%Bp3UoMITMq@L*|jsziXyB)-+UHF@)ii(%~b*^HkYLcTSqv8E6Bts9?LAuK-e=wt%S@y5uP%|o>I1cbBIydiN4V124qv#73EgdWMU@be%QlTS9~~4_C~Pp!9-H(e>JAfJEx<vSXh%(VCs4yr2lRvMqlWvgV2YvXph(y)rssTHJ$Y5UUo)72vROiU9yeiSl{sgsy1J5tB4uKUukzC;0prn=&>HgggbJ(38U~@Bq#@w?-ME{@osFYL75+%51!lKAjR2bT}JH2%2{l-sl(uV3iJ`z$8}3Oq;#}xfijoa_P7|f5K7>*mtD-<tc>VZ<0KDJmE;_t7A^(LjSngTKK1Xz05`V&GdG3`nZ0>ji>VP5RQ3;kIlx(eUXE6c-Y0~2BeK^Q22rB^Yb&ew(9SFLOokrL0BO=fLa}5XBpnEH^oIm}C*SCBAKJt6Z_z-)(?bRHiW5!HqTH<RHeT8utn`Bid1Tfw814vmMDY5ugd}$riHpMs+bldzGKYxt+u_6(8zL(B5z^sF{Ya(5-tW~TAd|dmw+R7;J)UxjJh?l*#U?`{HhJ1uut&><iV$X)LS0SpY_~JRDaDr<HA<xinsZ{sQmKB@iQp8YB~wupp`w;<nikPD8=RY@^DqN>(6uEs*qf}pV9&kog@2Gv2nLinrE6@qS{etSOQog_2!Wo$%S4wUdq{5gpu&m?YeE!6y<O%m^1`AEsx}4)MfCeqEwt)x0L`oNgnE#05ZUe-J5_YSb$4GeH_U=!&u_PQi|y{!d(e@$R=~fm-zkjm0gWDfR3X;%>Iacbp2?TNGUsn~dHehx)=!*4Y|q^?#Xzr6Gg<G&+YR38LciuL;CSqfH~WI)!Le-&4)e7L#W&V`(6Q6+cqTf~d+CCFUiT3N4UOgnAvU62o7P-UGiym7*X}_|@KdvEe>@RS!zDM$A_i4c_#j|q4ck)@8vw(QQfr5s7@GYB&A4W4!2;oK)UoF8jxnEFiX*^+VWI^M8d6Qf&NDL(y#`H@J0v`T62R@WTK`cW4bV?&))@4SkzMHn&`s-futUswmm!N;r1nuh_(>UGBh7(2_GMmSr|}w%5uk;A8O9kLtBL^^)YmK=-aij!8;qCv!LiDxV!)rRQTAwuYl<g{Dh8p9NHiP-!TPR@PXnVR=H^7<@x9qMpI{X3wMek2QksuQ5S;dxd#f#Pd6*XIbOU#FTm6zc8QYlZ5}O^TTJ<%uhgNKHPrq*^4_ZdQG3G&&!r-btsOP8p_T!CS$>qaV-3=Eo25_w$>SFIvAbqA`al<l%@&iKsby)BgOIRoG*Du@;ZYTb3Ux}qaRYKC1@V12gLm<jx?~gfF0Hek}u!0Ujv1SX6K$AM6VR(_Se-n)B^>ba*EUSdL3U$2?CbTE&#y{ze+chn#n0c}>`hMu83Q06io0@r*LIWsk)@=;8f0fH+nG6q;iM_&*($t)KDffmsFNV5o4BloJ2#Qlqo^7L7r6A<$I=J81G;Ky0xbRqW94Wp!t&RQU)){UHhb$!DR|ma#2Lot+RBLn;^kJTR$<K-~3~on?S4$9o8cbVs7BOc6h`Ae0mtEh;&#mMpFZLUTQ3zb*PrAmF-HmjzEo`kAEzLLru9;BL4tfdXZFQ^R>R8w?+q^{8iauqlfUT~F4X>F%RR?cgCsW0$&dOSm>G%Rb8+!D8m<3#Rr!5*^D!8>4q{bSvmJoV6q*C!rFM4k?Z;saT7Kvo=VM|t9FvoXxuC>?dbL|Os-hS3;J3`C*D0ZVa>1TD0K$S<s5|Z?lBZ8{{zQ*siP<Wx{7i@L{9OhZ|aRo2nbG5H2p&p=1qD+N<es--77NF2YM692))#i7Qu7o)&_qGbo5X7~_uR3Sq{Vst{-#~$mX1$|4YU(G@O~aN#2`+r+Y|LZMHbF7*Hk)2(-LD9ed-AlHKNrjM$?);J9S3lR1=lD+h`62M_MUqnGqm}4+pO9yuKVKam<@rU2LtiAe+LEw?|fD3MJsd)Jq6H1H`vAN%9m=w2@^!>b;D74h{h>4=I7BCKF(N+LOn^4^qdi+H%D(PTQd=UyD4L2k9D2;4!q{fgvI6(P9j|-v!mdMOz#^j2sp{r@aW*~hk?7M&&lh#B>0*gM|3~_nm2mr!?nNTk>2I!EYC=Ivxpu13fLI&V2xa$&29?Yd<O*USkeoi6BVEhh)8|(hUtk^9eH1A#QnjB<fz;*V2$AO%$ZbF$E4>&LdXMDAcdJg4nKyh%}wA(LYh)V=3V0iE@g*;!h{~dd?a6-Hgq_`C$9h{8df~d((q~KPnjat{XXp)*REaX-;{;CT$EOf&LIhyc6aM=yJj9hHnjNGl~~YvFi+;G^4|fjuM@5SVDpXsbD_aV|7cXZp0KV~mCPa$bOSX_IN3nR3QYkyTs#(z*(HS7hq)$<QDyM9P+Hmucn(kcUnlSUA$}fZ{JDHkEv1u!Xj200ZA&iAsqh&vfmmxj??(G5_&wpN&VB-`hcSMruy9-A{FJCFl%0{u{cTX{<9t$f;6Q2Gpvz06G{|;OBR-cE##K1@`hHn7;WBN@E!Cv?%uf?Z?+P63T?!e(ny*?$khZ(R;waP_Al$vJ!(HC6aM7Ew48d+)7f=qC@i~xWVXXGws>X)l#$5t3S)>Hyl9}|gcP9mXD5&rP0)kqr+%WJl1gut0{|%nNz9bALyP_B96g}7g@Dj1n$R3l<60DX3n9l~GAycwUQAix@J+T1?IWn<<lVlKU#kwrCE>(odD1m><MSZijTz*hM=B^d;mZ*a=d~^p~$3l8WQuXG7A2}y}-RvRxFV}|!FnJ$SUMvtmh@2PF!OMWBEBjvSkMQ<fXl1~|jVCj5S2~hNGR13PR)7GF?*(W=s-$M3U``!jG1li#>T<8{|9?Z~R*J?Bvfh{WJyhx{$n(XuVS;GK1x>B?2HBOoF9J+9zb)m*vHN)tJ@dt2-d_ix7<v$|N^BWII41)`N`Mj1vFCYyGn(Uhr6wUL6d=kQ;?5^Lrzp8O0IL}AW&f?RdbFtFA8VACn%E>@mSDFP9mZMrndi%D+H4JW**f`aAfaNQW7;d#PuB^_@{ts;<7(V^yXc~@ZD?bBJZlbq-VhPVv8cjB6Xv@U9z4RfE)5Q&08_}^(oJrQmY!=yuXp_<<=Pe^v_o>9K$498gjDUtw$ahwAe*1|GWvg5?1AWQj(sf#^!GMaUb}Tfk@JaWQJx}A2=Aj_ysxDY*(=ev^x#=tysPQVnOQ$2#1BCYTd11PQtm@_;+epv4b<0KSjclvsCXT_T-nQX9v2d-zD$6Qkv$F*V2<8Tn5sxgNSm2p>^CNzX@PO|3)*#?8cIU+qScE02Z`hk0fH%%yVg?qQE8hmh+!fnM%y~MZ7-2(6$ONsGxuKl(^YR9(fKa+*S6~z?)ub9miEn^aC6XW+iYo~7_w}uUwPGnq}_O_Ky5q~|IunP+*$x$Pnmm!M^7In8KbHRJ%V1%X-W;vT@F1gbhm05sKHCzAv&L$kEd!npzoRSR{0$HC9jJp{Qdi-=Roox)lhkf@0&4CQ={aOX?k6#2}O5ea};+$3Z<L8usba8>QQev6yXnIP4Mqf2pSQti)ZMmLcdLrNSb|;b@OI(H&?W)WqAsGnl7zi#EhtlXd7S8eKX)M<m~$<&YN$xdD)nmvs|pElOW0W*w}v0KFCfffN%ziv7A+gZ$kMiZ9yrvIqv{?@5vVRp5=d~DG=0h1|LDzCMG}NN{2RfAhIP$Of^xPq+&*DkQ@-TIR(hNv+8IKG!VTRUChpzSH6cNi4`-Cx8%^%fNM65H=osXxHwVmC*j_k0kNzq4v9k`)y5D5r5~(5ZV;13r1%lVl6w!OQKu3A0M}HtzOa}91t-2Xs5?S)EBopdaR_X0k7}on-B*jbYP>*1-noFbWUG#D+~9KEcDNixh9{sJZkpv9WQ!|Lds3iC;)z$)Z~+%8<x0$tAT0w{U%m&~pMc#80|(!JA*3}e$SGP*nBlmwN3R>yUdJm6#Rb&r^f(qrsd@2{t1bjXObYjPX4^|H$VRq-XT8<CR5KF~i^Czc>^U#m1Y}CG);t?@SUT3EGzf4KZG}VXzCFEB0B?zpF?)Q)h^xZetYL*3%dKF=0tj^T$rGN&ToQY<VkmD)EX^4c21rI6>#+LAT~k5k6=O;2!n<Sx%)F7{mxshyg{TRgc*lKT{=qSP^rOwR_1UTC8d&Bk{uvWL*ZIrTW^<S$p8l1AxFb1N0<w14MBiV3CQejAt|ldL-Mf7~Ah{&-_SU<FDC#ygE8&SAIssN9qFilv*pkKS2U>d=SpO)fN`&EuU7uD$h>ty<VSoq;)KD#jyzC%#Ghnj=LXoIo*goI9gXni;Uk8Nb=oW1nJgUey0SCJOis*<UfJz_3d<!iY8=PqGGYgv5O`dfd4D+TVMN)A(=%<hmgVA!^-893OcVU<Wpf?YFRhrt9c^Rczpwy{dW}>jAbhCksYJ!APid5UI$+?(tpJA0r?YTT?K5JHw`{lB|s5p-?q)CM|Ux)Bc7JW#Ff}3Zyjl_=)0bG_S<+C*g3j{SEAY9_S@#8s;NAH?6H5|)z5I6j@0Y!Mz2m*XOf@48fh72?VAuO#=Fb4?LUsh|7zn)0Y|4sE)ZG>9=QSi8qwPV1`gwRHk)joYwZ3O=SsZ0$W%lAPUsgcZCyo90r2M5;CU$S2l(9Zd|@~@R;pDB0NC^Wvt;dzbzshM<xV~wpEG$4N%Z2;HsM!yngaxge3xxLR}hlz|`;<q$5kNv){i@?`P_yl!W=cG_p<>1DcA=>0XTO3-N|E-Qy)(Eo9B{Ym;`CkLM_g_!3G+7j9V-nLX6-?iQGQ7ptOkwi7kaep{2uiQgv2kj6rPg5d^bT4X&@&*jwqK9}t5hf_eIi{)uvbNRCfIvv<KCuoQY1B`CYEL09NnJcETxSV#ntJwiQ|MbNMlXjBhA0y^C^h|HqY7c?yT_p)Qv#{Bg?c-8cOAYs7?q$;2PI&fk~mwqJv=0*fsKpqKp(Euk0r3nl(ZZY%*lvgd&@`DJ;r|4ARO{K}$|-c(l6JfmYek-hCm7FSR#bA#eSM?W`m<JHXG8A;Z|Cc75UPJ+YXA0rS1Ad1zn$3QPoI(K({M?u|t$s%vV)Ygu=7Y_?AnA_@(>hUdw6nS%(+564EY3E@8^AXx+>`I&0`uNJVfMWLqbLZ7N^M3%5}lobs#s4RBDR}w9Arz}0a-=Z|nmr}|;`X(ytY9QNP8RsPoiX^(%HX_{<w3?lgQsqyI!eYiZsP_%be)O*!*gkGmE~aQmYH_ufqAG<X7U(U06H4miKxce*5;81D*I*^3vSq{p90W##k$9h5R?Hp~oAv+lSG7RIJ~6Wv?I5ZebvqgKOYWUBn%ILzJ(l<O=U8l7Z>!^a`kAJ6-=9{Fj09~i;%_wGX5+<Dp|)AwUMS;q*272UeP;J;Zfh0Wa_rj0Uvnowbwg?u!=2InFflkfgi<P)+R+Qpu^A$MvY?CDh9jj?7{ZBJQR8(jmVst+&`DJ57_y9(FKMLsf;S;6wVzWiMT3azzHgTMu2bI(87Y?dyt-BDj^}ZOZ>#wEOcAPyd|6Ar-PyAw?13S-x`5yid;^V)Q5lvqb12mnTjZzfRo|jgES>BWPdwq@=RscQM)O<}oWe{sH=D0o#7`Cf`&7znR)r0Oo+MEp*^gms?>G_P_nL;Wv*l(ppa}c?pytZTgI6=L*DZ*<BF1Z&AR(q!ts+SQL(0O6o|OQDt(^gj5Otl}<eJitgaYIkmK9&>S?eN_KKsW7{a2{r=+!}IFf4LopQ9(3=2m57^2uIJVnuUnh{hoiH0NYxxjCvDk)Mkk7<#{=kTv0Qx`kt7Gm0H-YmDngl?YWk9?Q$S&oK5KAW6OGGx=@U8+$2fpT0P|jR%l0-nSTyiJs#r^SLf}C9w9bAJknM%kvESJ?sX2hd;AVFtI3KS%G>8>^LMPIsL!yK!ZtEE&v?S>O~##au%b2(pScYR46doza4@<Y~7C|gLoLc*uRAUmfRA`rn98nFA4vJ7Xq0L%2y7XeK0dxs%3m+98{+Jv|@}tj`9?-c(>F5ka`#mj}ic}*dDXcQkZ5-@fe892SJrjuWSLIC#7}7!m&IG3!zbzAXp5~ml<gd+e9-p8JOPHM`G+sV_x}%<O~KhfR*nOyOiS$?j+!2D{PNCh*fr=IQx}~N)rR*v2Nv@h>{k*G-Oe+p7YXC+Nu@>GIW9etc#I5s#8c2pd#cSLNcVd?2LelwsNJQ4_kQaelj1lF2VCfp_F9AfAoxeejvR9d-@&NuQDCf%Q<{xvrXmY)599kJE51{;aQ@<G9aXM_qTTX<>yLF0ZjitPBCaO9HSZN8!$R095q-$ssiJ%gR8-ag`x%mgy({O%Df6#3kk#C90uUXz<+_@*TRFB<_vaOk$~0LCxQ%um*sWKMB8p@<y+a&&*TsSY_6(u6#e4n0g}?$WRj?dD~s#iLh)I!PD^57&(N&rrbOZ5CTZ|UH$gab^oV9igvGmI*Rrj`*L|piy13-!&^~Vy-j|^ILoXM2fdZ!9jt>ttZBaZ6i}}A=XE+%z_{BCVHB-EfEI=!bw9``xwE3@C|BF2jo?gIQmj;|0L~>nvY1>opJrAK@E4kxi+)8e=Ts_k`4~n8m@<(^Z)HkM_{%@jfx}E1LdFIh_wL_TAG@|5ZI(}z{SHT%ihnKWcG6PsCb!NHx+oU&-$_`@B2(~%txK+i{mz)vodqs^)IEv;GPzVcFf61MSCR%KI+=({jW*?#G8%s9@+J{R}E_8AofD3NJMu)vNRHG0xNph{qTO|;a%9a+H3+(PyG@CENvL+0DywHcAhSdx#K9jNJk%F@d5C>q%J)W-d`obZI`tvKzSH!#(OYKIXVQL?9i#LjB6V4mOX+y9$`8Nu!=g#-5W}ayB(J*UzQ@+u&ZZ&`I&&qYDdydBoivBb6NgZ2=aDC#`ha2r3fTxU=W5CQNLS$F2%0rlt^Gm%5fVPTCPBx2@glRWsG=5PXCZDW|wj;IqrTAOOOokNXCr`QGi=71D^wZe(_ivp$PJ;NVomxcCXJ1&L(2~``+gkUM0_4NY*5us~UfC$nIQ7~#kZ+6Kmh`Q<B?~aNX%T#IkYg9(rTF}`su_S4Rd0J3rBXC8QQCZYv6C>Past!~V$$DdzBQW|5wEsERU&KwDUtk4Z-LYpUNuJW&OZ$JV5{(kQQuAVo_5OCJUB-vXl3s<9g9`=G<hdo`u1gKCa*zf*-0!N9`)<qFzIQeV9!4*k@+9~0{YX@mS`;6gP=;qIC+f7VeQ=d4(ql#=<{A%uAU~Kd3)f4vB@1~ITkdl>=MuXnxU;{&Fn;(X_Vq&Qjx#RdHV;SU<?@pg*HXT3j`#L<Vr@Z$&OTDx(`Q~*Ien{Af}^^W>%d?3YMjbbO5FVqfFP5%yx|d>gT<R#x_&hJR8h^!ft^Lz`7G&We<qO+>j}<AlWDt*st?~=+ExHav)zpK5X~_$r^iY8Z(*^<Jv?r8Coj{3@JX9*z~U$H{@cZs^mKdHdIT88;xQS+TciVtC@3RYUQgUUUHAAO8{^`RI{RlnF@y+q|oDVE$3!Giu4~richKiZAT!8<J;a1Q#aPV<elztdb}U=R%G0H8{oX|zb|uBAvIULOePoJxA`1Geq?Y((>MQ5X#_8jPG+}G<Arc!@1Z55ofxM6Mg?+T#B-Rh$Dg%9N1ieJ7E30D!o`*oG8n9d^fV&a%bLv&`l!{C_0NLh`86TsQ)K<po{Tg>={~}uxT8p9c#cb9xQIcB0d-v)#&`559b6tx<vS+Z%<Sn+iymE3sd+T{I_c4qsPxzU+yr$2rY5Usm}`>*kFnQe)i6PlaN+s)roq`9w{yq^Beegh8AEbu>|ZtB;3{s%%S%pGfy}H#k`anQDls6yqkn?17C4ADQ-sYcCea!G2R2fu!`hj3?b!e;(S{-VRIa!yO7?%%VoydxbG^(;xlCFRr6D70v_O*34)IwBX%*a>_p6$jdq@F}M8G{n6Hs*_#k-<LWl(6s$MaV$V21Y7x~pL1iboT(m`^be{$tl#wBb(q1H>}q0YmNwQ)v^EeRI7$bp29~<*E%lyg>h=gz|$J6r2qGS*Sp2Bi}?cT-K2&`3zQe$A(L7;6Y0IhklV*|Es`}edKRmfcWs&(HPQ(4<1b(<%jF$*_KaVMi&m$wLWUlSDV7-49v${`(03+z6oa~V1QBvlr1DM5%ukY7ztdji+y_1ABVP;B(EIxST&7zYUoWP-hf~e^z6m*F8*9K3w?=pmh=<ORp?r5?902ut0ypN><U<h4vU!qmooXPZVMWtmk>I0<~S0Y&ZVofIu|Su0z>ymSpQTB*-ea+gJKa&0M>rPkL`WZbPe6t0a1j-j=WFm#FRqDWLbY!i|I>E;-*%uU>KGES(2mJ%54COo`8?Vu<VyDj`uV^b%NckOeZC@hyE18NpsTWn0*Hdw#CSkGD=N!RG5v3lGY@NRP7#=5Lj1Uo6jmpbiHYSYv8m^zKP0U)uK?fFoL@$@5JYOQM?HDSFTCiuPkyhc8?dP?&mXHbmdYp{R;2M9KAi%uby4fDa^mhT*|3({-yI~h61!t>6qmy`U;cIkqQMQ!Eppbu7tzg4IHR=X%7F*Ers-o@icgzCztGwJ>gAcI7u9p4^qGWKSnJC$>z7t069t^5Y+5<CP+gI60+Cr*zt3#MWBO7{UzTqWN{g8>3@V+wpUvQ>gJtFm|g=QL{i?D<rX^jgr)F>`N;*o1P$)Kj4@V)F7pccRI$J(O8XCto*MDDb6gRKLYm|m+>iZobFkn#$rp=uX9SJUM};x-AK3Pu1oJN*Fgrs9RDa_Idrl&Cm{##R3L_T2L3Wv$o*GI`4)p3Z%PoW6Ic8RNx$GZEK*h@1sw|q_R1P8MMOJ1;5gmJ&Bm^ckK*=gt>_QP|o{r1&kmke7?9_2jzsS&p4sDp{aC?AdOpmHXN+T|Hg&Bm~8v7n%LumZASf8q(nGnoI4jU>%@eu(C0<kv^%3^%mq*z<e^r@kQ1bH&R_IWD=*6S3yXU!)EfgfE>6-){)X8pm)_B^buZhq>GU~C}OrbmPbEC||~e0y;JJ9dlWQAoXVGe9(RyjoOcKjAr?p6ezY9cqBOe3HQvYycaI2CoTRhqzNRRY7%>WrY}6&v}&+f`v=zaDfR^#cKIIV#1;ElF8!9L69B<8=pZlLtxw0+oM;A#(4y21Ig6LG_d=DA()1Bj;LJQ`Z(N1nyt~IkH|6mr-<Qn$p+a5Qs-OuYsqmtfLI(yaF$#P*n|f$`sh@QZ;kN^|3>&*n^J@|9H2zOgH7jz7kF=}D>#6?W;uz>bps_Q*vvXle266J{%dRv6VoBB_I0V$9NIMn1)Q}AmGz_!|7H>2u7i11Q5nas=WSI;z%uNO#}uZaD6>iN2e9D$Ll6A=T#;&Lc5*@C(DLLhq7DqHD6$?`;*o4u-y;N4Pn8fCiKu_wnj!1M$YH7TV^y|-iM|kl{H&8wQZ>CA98!@GNy?V{vS#&qD+ygKJ#u?HV%~SUc`UYLqRCZPm@0YhRBcz@m~0jkIo{GL()RNBxK4@ZIJmA;;pYe3l&5^<Yb&cuWIjh>R~$t)gEAF;52q;fzShG`>s+GujU}Li;K8%`I`>8<Dke#XB5Q#S07GjNBX;W}X2BNc{Fp6C0F4tU0oxd|+IU@ioVmq*AO7L3lpZ_i)GPa&{%=+|7FPsX%LGlq51fSq^V}kz@UTL|D>;9eLZSJ{Wccm$m-`k@Z{ej#?r}`jT<XIc%a2^xSnL_#dg+A|e^9aNdfSTHHr)5uLPU-9?>$6Mxg1Ql5hEdH!nfNC?L1V~T!Lha5DL6VF-5X;)V?BdBS)+eeVT>XlR!%E%rkM7tg<q6+MI8J+tj8-<)V6g`wAOd%7{)W8m!<W=x8$kFraiT+M#y)3Z1$E_0j9O<C8K{=I&FiF4|_|-h9KH_@Wmv`pkpn_3_$xX!|XurqF?uwk=?R?7lo_C(2at(k}M}f`0U*jL$;nSKnf|U~J0Jr(YAmVQ`?`0AkYKVEA7C?QAOsz*{sM#v7X0w?ueqNGy-;&50!M!i>44%L=m(jc|Qe6xZ6&w)0O$fnFy!RH9fs1gPQp4|Xb^{L=v{fOv_Fxi>TR(zF+P8}>D)o>VYg?L`Z$I<%NlTZ-+-gB4_tH4?h@?E2Q}ZcZbrDO*WdTTU|)I)1l6FRO(FtQiqiLV%3RVZmNRpm7&v7h7@C{*#T}k?&Oj|74&h=zFvX7#)cfq>JX2C8Rh(5dI-D*3fGGGSe_1F`n<RSRJ^dxv8KrOfiaK9iGk61bM|8Q^wb}!|%$>__-;rvhTjj8iCG6kmRZB?c{>q_&}+ao{OIVH^87ymi%@BA}<*yTdh~ds)euBC3GNU-t*pGhf2wodf$JaPF%<#O>wtxf5qsV?`x}pe1!I^a%y1z!@-)Kx-DOe5-Q6e={ha73Kz4}Wl_^Y|39A4kmYqMe5sZgDE4!%kp*7J;Y3GW)Dx@-wvL&S5l?hVdjgipU`nN8quL!I>Ky|i+5}8VRp0*#h`&}TXYl#BRMHInF=mNNb7nrKS4@P1YNCREtqHZ-TXmzL{2qdueg(W+D~uz?ZpOK3bHFVa8u~bIr6H#Em)Q}{;+Eopat|p%v3bE1!;*!WLf&u`x3<pTWd}9XTjxp)1n@?-u(Y%#@LOCem2UtIJ|BU+7Yu`jJa>%Y;NRezi@rQY{Od}*JdxK-bTUN+g2HjdoI3JA^NYA0)I5kP#rLtVk4=vlP!ZMPllAP5oy)H2%P$VCF-Gg*m#DCW1L(CR-Jvp76L}CzXrzthw<wg$i`m=v?OYk@Pc9)F)^;b!6fs_)(1@5KY9ki{Z0f(v$&dFI#qdl8SHMhvA5V8EWSz1`%H=Und^$qD!Vvf&fh8d?HWKnBdp08PHzMnEUQTntDIgwk5LDnsGPr)&myoZ%&%u<04Y1B%URE?_o)d0`JoR$jJ(^oFVJEY!yn5oK`Uh$2I+x5_&Wk(2jxyu{Wj|bg5>XivV>H)1$VYBU*M@wD2XT5_LbBTxLQ}?i2O}8@qXnY0YE+`{9_(LqkG+sk!RAdcJ=8E4e5)c^_xadJld9<|p=d>pHjs4M7!~=Hx&P1B5h5lYjUXqyf+Be0CdLcz(bFWB82k?|PUF4WTY{NmH(QC%LU5!azLvse_Z8LT*GACricD_{f+}irlWg&UPl>Uhx`%WW-R8NWT_U+8FeQ=-UF%$#dO4+Qg^WiI`9y=sDkvHaWr&v9y>*Yo>T<aT9OsS&=1PMgGUhYsk6_X?BZw`mLOT=alDtI-8kWcW%7%jkQGjSgf^Isv=+VV`K>N;7K;ehOSILZpV$dn#H|C!(K1WOAlY0mpI=YT4krP?rqj?Y^e65G@rS;6*Xd`L-=NcE)E5`BBU*GP$y&7NTxb&XG2m#?epugQ*E;tx$;i)kOpmjp`?BC5Sse}^nhy_m<9sjITXg<Uy24G&wVGI6A?>hLU;-?{YYAoB@lg8ME4J-J3?T)+u>kzi6I7_B{wX3Q?x_)f+ZW+XtqtM%HAWC^vHQvpLROVt`>d?<^Q^gbWS4YhQ?|>iLp@nbP51Drw>SYP@{z;in^?*lA5^VhJwL*d)?E!%JKAM~ygT>TOGE<n~&&eUoV$y6Y@PlB#l%!28tU$^BKX*2u!2obDLXlx(xOhTO<f{ARrYAD*O?8vej2EKuGO!gRyh4Q{qfw5BJ2swMs+fk(@KPU;>O1d$+R8>-pH$jP;=M-i0e?vCza4u}1^UqFIY1ogFfV=qzf3YRlF-cZ2FP@>XW4NL*mv&WA<LJ_85a|W&(pd+C$kNE+D7DK3h4&_cM9pI)`Fm7`w*+(^<v15LPk|_ULou1vyDj|NqSW5;uS$`4MPZFDYOHctMMLph&!OAIsa#prkM~=6rsMa)Kao&1tfq~Lf*m(A5X4}BwXJap5g=6!c0VE)xtlA6MZ25jW5~UAN%VucUe=N^0BCQ*w^NNhRG9ZPd0l^QKeQb6SM8;P2-MWAtMDmd=G~|!<t6RiqyE|1#-?#4`qxVnvy#*+YI+g5ArdS@*tQof@&l?4RdalpPTa|F6=`|rphT$g6f3z7!n0zS$n=+g@t65<A|n}r#x{QABlc9ikgx|d|7|Am@z&5-h@Dmw^iLJ2?)1j*BZflI@OiEq^B@d7j5LIs9u6RwUuo%05xIlsauDmur3HDAm}*JkOEs0QUtL1<G%H;LjOiklChdQ1qKunbQ_(~JFw)!Aq3G3x<Ru)4Ij$3(Aq9@0J3c6VSR=|SaTr8f~dYB0?K=nbftw<Hz+CfP}X7k0q~|PjNK?uaw3`1qU)(VSY}MVZXIM&NMyG>r_A-2csE$K$|<8^%f8UtU1~>}#<(gIRV0;1Dps9N_c|d-GDyh)jE?7{q3B$FunqT^fTtU+`?Y;>g-`!4nYD9`OO@JppO(c!6U6WwV}pBT36)0>1d-y<0}+XD*OCfgX=fPz2E?1<=@}OaQ*J2k1bz&fyr>TP(%_F3M$alvOPHH{DNyBrAy>RTd>1=0c}2V<Kx;iaV9r}41p7^l(zP~0HM$g9k~9}DBTa&;eg;toBUhpnX*;&+CpP>-3w_R!(fz{4Jp04rMj-{$*jqGsAg=}B*a$f6wnQtf8cdJd)E}f<$h)TwcPs#(`Ndu*`!ESLUw`$T+)!X{tgp8V_$nBtU@bHp<-G(K8C<Sm;Fu#vxzG!!N=jOt9fWv)WkMjVd%|+gob{ObU^DY&kd4^86drzDa-ym>^Q(3YPD1RP2LBKoPJ-GG_N5Y5%-I|6)uu1ZU8-xfVJo?USMk<{NsO=T+7NO>9cB2sHm<7te=LxTEwk$G8DK0~>rMp^a8iT%;d&(~_h($V01Mfgz)C!(41#k+#;(hid}z9bBD=s<E%IGMK8t`!wuwMpROA7N$RdFFikc8#m4)Cp!RH<(U~9dWGjVUEw3omZKD0t%{9_`zby;=1jws}BW}sEf14O)M5xB-A{T~p>BO!w8Yp2IXW$inL6dBYWnN*4msPp>#gcxpJBdPA$P#B-LQhbbRdhcT}rCTU1Fl);m=%tk^E*=K}Q}Dxt_>=(ooJ!Gi54b>cDEcHOHErg=#*+Gz25?ZT`MzjH>7_TVycDgvNtkIb5iZ@ZRaNQp4bj0dgLU1oHa?URGyXZDbY05-oK)E)Lj*B-MLFvl7@1m3X$|Z&zaWn}tp$p_WG((FM?9fbvCu0hrzP`VeT{Sg5=k1GgOOgD5=P{2(+nIE>f_I6;7?7EiZZNFtlUPEwiOwWD}wfNaQCiFMt~NT8X4ulJe9aPFkX2l_i6e_83co#b4IL@?5uZm(f>gk>>d~wTy9qTf#6WTNeJn*7kCC&r@hje!ucg=X{KZ!;MHEpmh@%jYYC1wk1iS+W%lnMm;%4-k8UxnOBQTa(0*OXsCqmtc@!=26Iw-F8C>dZVW#~XRCKV|SUQ;S1(8BF)JGh@gRxTe#fj~N=Yy@3gE)~2`g9^TT@;&>oT5B@S1o-vczh==MY7vChE}*lkYL74R<g$@T`G^M7%$=7i2Fn)KmcL7kxjp0=9?1Vwd9*pT*K8FRYE^{J{tnR3pN5=$VS|N_(2i)U}Tn*>p@RY$ok|ol;1oDbD$qOoWstUv*EzPBT{jSEQ0aX1p#Y}?41fa!=2Uz)z70P&tD`_h_$=Op!slu584uF-|$b1&kzK_+s@bt({6G+^x#cI*9V3*WRxw$^9Z=yYAxwBps@(<py3{YK#y@Wmt2;U40xM_>Tr3-T(1Um>SGOpYYf9#t~`^mTYDS)@tSlC%!+&sGv@Y9<!*vKWraxIbUc7&5@0ZHbN56F*IveG%}CA#Ae#ux>=NOn^3p>qRR(?@`+>tEPe*3frggm)3y*LoO1W(MQE6JA+^h`{9aCnKU#WSOfWZ3|{PeZ^-(~XzZpp*ee6#k)oGhg&Ml}0EEWF!n{qprO4@%G94|pI*OYI^(ST2t8><FqvJXAmz12qK*_fcvPx(1|bvf5Z$1zMGx#NwiZ6Q`!2&uJE!01XvhojaXTskySja>JWu%hxHfu>m|K5NEYe35Fu#dGjF77F?pQ@eALSrAJO46q6jv*?0_X?l(+NlBw(>IeI*0J6~-Ex8lks9U$4>JsSjj)-$n0^JXZOnVrkjB?pu>gyY_LYP;^PXmhhJkV7RJwm=kAuQlT?1@K_>2I-x6+_XXSO6^&=cDf$iT>oB?B~&PlWwE<4;<O2wEa>|_pjtVr=A6k(LlvNHJPG^fb~_@}cTuvtOu3b~tW5Bm0T|Q@#`uCx3j{L&iks>AwK}~yh-sP}TiC=m700Wk2Cm<s$BwFDf}NJ$r?89Np*J>#;zR0iZ~~>O3#d3y-6@QL_*Z-MOc`fyHr}t7zMIWuA_~8L(oKV0JcjnI4_^7Ryv8lP*pu%XcJ<T~#x7UIf@iRwIVuSFQVsudyNtqHLC_V`L_s8>3H=7Uc)!=5%6+~t0`_@u?}h>gQ&);kcP~qQmtD5^b}10rc9b*F#~Y4j@Y3xg8xb0|wvT85k%}Q29O!_PP5wcO?Wui$LTn%rQZ1o}X~#5LiRlk9vnoys5wq)^XH~^({1O8p8_Ydt4<S;B{4gYOz>U?gkmKtv>%H*gN_fW>z!p96anh7qf|yad7bTTPB&F#XRESjvQ*zdLe{CNtXtJrRhRSV{jZ}oHlG-Wx;6cUoF@9RFp&;cCnvREizs^<r6pS6|48X$k^C1GJp^9bpP$uqLcwbxwxTvI+CX^|IZ5OxsMRbW%;f<@5CM?2$!%$U(*S09?jA^Ao^myY5ffZmjjmS7_M|1&_d{XXe#upG{J$9|@BT#~ovyyNKX?kW>31+>_<$k-D@8|YXqB!b}(~mG`W)GCh?b6HsLvbT~OJy@Sl{ty+=JW!<^5=!A?O+g@Nw&RHWLP8#NuxRLcm2Imr6E1VhySnw)~YXhaMd9MN}}6~weQG&QFzFM?UU~<$+w~6kjK+gMqD0530Etjx6()ogvqAw*UG!^5VcY8Hz?y}!%>3>goSiBmHiMFgv|mzR(1p*nOmt}9Jy)8I=O)T$4Y}Yk2t=P$7`D8jRDn!l_1!V;l8)hOD14m(O{d#2tL>L@oBD6;R8JvC;bh=QWWLv@n`||vaw0i9*^%0l8=j0yd}WE5wu4Mh?A`!gZL8RDwH_>E07`Bi+l|XNn-<a&WBM3=ERuEpT&@=bm!xb=ZHT6Bg<!btTKU(iSWv8iskBNDECD6ny~A0W#j>{IQxc|?j~(;lS<jhflHG%JO+xM3jZ!W=^fwyUvRpM9epHCz;F_?L1RpQ7{nX)A0l;FO5Reer^XJx<Q@94?J7&#&1bdO#xo<hb59o*;4<STBNf4b_+`wpAw0!Y2Gs3zlah{<Y5&JY(XSi7u>%%1IkSv*hfkxhD-|MH3n6xk3h_y%r>femOlp(n8_dDNz^)TOtt7d~MgVqfIW>EiXyetgf8ziDH`fT%pz`zh(lXVR%INIqX2*TWu%?IUpMkU6yhh_s%QC4&zzPh$H2P_Mq!w1A7}KiUv3{ZW?v1C*a*qk)<yLe_?aDHnAknW)+EVkxPPboS9wChqQE6S|HJIb2*{^ePDrW-KzSIl^iYQSngxKXY5fg;BhuMN%?M+y%^mG{aJY0y(l(g5z0gx$fA@ABTQ-Oh@!EikmqyYhjb*wVr*th}U(T0kMLjy(ZNP%=x;CN8qAZkES%uE{9rZD@gK3t=f-F*|6k{ERuV+>CWIFbOP0HgpKmp+f%CJu8C6%%#KoypW;?{=iD$xGVX?cPjEw6u{l-Z;H!#*|jOwaw=G2@w#gjJMU9?#k8Ft(b1OR!!->_ip&45)qx;^4)u*)$Prk<#M%@L;T=&wwG!r@y&MIO-k@G#X9GzG1Z!Gf4PeBhVOpMZJDz)>)-0eJ7daGovpsNe%>sunCe}*$5`Ks10{X8T-un&W{me`@k{bHQ+H#Xv^7@^;Wz(Wj8nO*V})31U~;V_ysw;%d-1W3L0mWM7?;_p_WJx}f|gW=%a?5xD)QODcZEj48?K3l9C2|iIv3_&$90tAvfW07+_o`!+lg>?%xl7medU`HF-f43-7_O$@sM8*oO=+#71CWjj$sz|?wI4EELJnNj2!?}S-DA9{C(Ya?Pd3h?YmzoCwcRV3&Uc5Sxb`aGeB=1Oo8mLf9<b1r*@5>jTu8KM9=^=yrcvl6=q==h7Tg)aiA!OVhKFBCgySCQuR-o+NzT2X=B<vRaOHVo_g}fe+`AYX2w)t2F%Qw*>@WMGcZikz>gBG{45q6G7i-haCHQbkYENRB@0c<0Dr-O!Mo3*MDg8d|5EK{VTrq!{~mT&(*b*m?tk=G$B2&HBggjw?rqX0LCnlip*S*u`3y+8@Re%7EdkW8rX84BH?pZl|1*`8l}eWV9Dn?Vhlz=Y3~+qXMG^dRiZ(T^>&bGQ8lc99geYbQAEA}jxRIJ--U+1yi3Ex{r<Hv;IZn*du)IeZ)lO}7N4W>?Ht&6E*1Lzh<)o@C_;7@s=6`9g^%uNe*Mbix$9Ju~d_=+|^|_-QHCHN6P48mRFE|N{hpaSu{BVMx0b@WApa3D6a3qn&V^NYMf+Btf({R?%o@mHQ9SE?GNM>%&DmV*z39hunahWLX`_tN{eS=L{!ng3;z;}kkkMk*fV2LGObaAPZFTQ#g)6;l6uIO<GO)9d-(m44mQBzxC@^Q6;s@=i3lQF<QEllpXeYfU?uRzgGS(Vp}_cTZnH<Ce>pdxyl0M$2EYsqtkB?#A+h33I!6@fe7KnF3x9!~i8gb_k1O{@9+9GdLlSon%1AuiB3i9b3~L(7RyZ{9lF)XYkjwp^&Zc8jhj6$5j30)f9Hx9%zBdGUj<d(HP|%8@ceDNYJHT4|>Uq^!3e^IxrVTu;EnJTaO)*<5Nb1la0Bj43HT{+9C~+<;ptY=Al)3zQL|p;5aMu}U4>-?lTx?%z<V(T3YtLd`=BMf{ZACw}5nzL<L1OJ$7g1zy@Dlgm{l?nD7do#NbtDNdfhpQNgk=4&oy2u%Qwd%bHt;%m?=;$@*_{Z8Wpq`293cTZA=nNShC(fbSh0dVfQy5pc40330S!7hiD%uJXK)uX=pN!~OXC?z%VlJ$~@dtl*H8;5`#yAbG=8zZg(HR&>oP}w;pfh~4u&$))RS6B_Ng`T|VmJ58-^@JwU!*0=DI>QG3)nzxz33}t1ACn`1P#0O{Wm5gR8SeQ77I}SkF@iFOF5f;9#?HAq;(d8to*k^-t526cc+b^7a9aeZOHNqq>tI;w!jlXcI>NXN5DfKd+86Os63n+s&cLPkBnFRLE{IyO{_0!VBhJeb9J)Eg&cmZs852a5rpyGB%xp>39UE)}jw|vkNXB5%Lm!1*w-M702d6U*=%k`h9>U43N}E1#E1EzK37`C-Q~~mY)w#-{Gu{Zu_*;#dns63vWXc%NwxaS7C)q&7v@!Vwy==_zX1EUMF6S{7u0e?tY`re{k=Wr8?&WLXs67Qb=eHMa`k2@T!+r~#uK3#I<Hn*{fMmGicCY@9;&SvevDrprDq8aqV+&p>aE)F$Q=1{q^fI(&5&QmfaTjQ8iZyu)xdl_4x<3E;<jVfio`&*?0On`vTjnc0r~@}zcW0j3gl5@W1t|@k=I|-B$_>avefl216Q%6=y<A2}j84~^L<9z%exBmG`%HBXXA==Vx)>eA7w3tirE0VK_nb2O)^iUr-B44^nwTCia}B)sT<hrTx?<MX0S~mtr2v7w^w+SZd|fF<mkAP#*B;CR`9gR8)j2o?Cs(lS6)vKDJDphIhvFF4^%3zSY#@99`#zV&>@VOnX21?YjqW1`mMvu5_Q=|Fx4icT_v{xL?k|9=-0#qogERROu@87jml(LG@E#()85~22R6T8yDEml~<4;e1vVvbUq$4*MMTK_~Hosqx1eVFgEIkwE&CN5ygkTsIWC$@HR_3z;k5vA%TS(M@r6noi*(!)9RA5FgM`H>m%W6a-;f4V#<`o1r$E_8lIEgv-e*MadmUOJFPFlio=z07YkuPA7UXY8BpHWQH!zS=i6?G2h6X1_T`)iQVlvogkypkj}x^Xz1>%WT%HN?vRr0iT)98>U#)PQ$`&o+^F^XtIvG2^)CoFPK9&463@(ARp2vhgEAuLGl%YwxD$$I^zB-Y)5SFH?&MJUe7JCsw2RwF26?uzb_5G1Ad4@b+v9cH(>fo@aG0_19&BUth;Czz@HaW47CYPK1EfIX3BF8(TI6Cjt}=iJ7p1e|a5vME2#l_k4Vg|3H#S=O$p7>Hs;L&FDGK-43C3qQOn?C+&BBpJqHNA>}?0ql3tYOtlZi@$668LAj^i_`(dlcKCoMR+n(G-_t41hQ)U$dp8w<Hy41O-Hn1LXW6J{?A(g<rKW_Y4fQI$ODicOo|y9F!kmN#&DW5hU`$woBaV&hYp@o4y!@gX=U*{*A`GXifGi|(c*=*1TDjyA_ZL^eQZMw9$K7B^tz|5hG2>%&R7T1UWT>UVqD(HLn=O8dj$GX6WZR}Pd`gv1sb<!?$_{EOUh!v@imxM^pPPY~e;g#j10{kHFU*0PqEsPvb>Qd*9F{;HD#}Rkn|f)o8qgMYgTx+caYuoiY;NHyx;MehOh<(XqSr9{&u;5{*iyWWot|tZB4{U5_Tzk<F#V^s#a(5xh}LpZZnj`jpjg4Hxj%H{H(?PO*o8&ZGsw*|Z=T|Zoxu(VpBXdlpU*-Qc94`-opx3+*De;_zyf0AWZYz~VX$Pznmx9d<&^iO6qIy5?%ULVX2UW#E0_T|2-6U?c>5~?i|sfwafj4*={Vk?8_#yV*DxxHHrGLR@MWc*qRE`w(PQXF+wvMwx)7CkfcHtbx|=ckktbH>KO9Tj;i4HC%=jjp=4<UYfovCunC=e@{<C&G{riT${g-aegvgM|7NHQdTtugS%6%vX8;FyQcuDkZY22m^w{?3p{hJ@Dw#(dHS5~QkXx}?(L3R&@Z`<<UH-Ig#E&WE&Xv8={Sv$GB1Ii*XAuZtnzzyNbBS2tC+8$)_Tkp3R8+dTT=pT!lZYT+y0VuU{x&|$T<D)_ay$C&QG}TBxJlocv8|bQ&X4tMBL+n??{xbzDi_VV?pfrrB3p!iGz?pNem5!CX(B?T352T`+<8VNWEQ76yFxr<5h!T7vo^_1tiw$2-sr21Gim@swJZ7#39aW$}mM*;tx!A}@=-K24_4@JVND;$GGfVOqGp7jx?uxWQ44QF2_xPrAZW^_1$^V+Sv=jzLk3~+P#xX;TP|Rt8X(Y6IxMfXC5}D+OYe@HTY`8$A-+mNGQ>}1HC_IIRGtiP4<WOW`?=Qh8GRa5)?Oz`1bds%XSP4T?cbKctmQ1MC;rqcA!ej<T!{pH&356z%gs|}p>9ApEe<qlc1hx)s^<Y_=QoQMIxZ(mAalD{{D<chq8Y%3B=BiUNM1^RpDBm)x8Ma1j!EgXDA+wktSP+srFB3}GMpTJIZ)CVbZzR#<R`qEuO_SKc9%!3RH{RcHvk;Wa$W&Oz479HP8Lk1@`MN<`1BegkqQZkPpseyK9}F!ChgQ`ED+o2}@1N1cAAP{b_suMB0VX810$RD)|C0XPn+FSWk9*Val5c3H$ln95FQQ!xe^H9RP!CVtt8j$7{fwOVEe$IJriC-^^n~D=EULdh6?_t~D)h23lUHQd*>lk;c#sZ(QfSV>A!@O}+I$dd!9b#Ucery74M6=cn#JV>+Bk$OA?N)X0}AJjw2co=4Fg1X1emMw_+e_BQ-fPiQgTCW?r>9C4lSllR4jiM*#e!NUOB5^RLCm?<_s3;SBR=#8s#oe@5`a@)qZinKsUV<*W;i{`PN{EuyqBe`ps0V8d=JwbQl6Z_cJJcdEfp#N_!!$oRPkA@yQZtB?LJ#DNIm1YGwfuEO%gF4q18H&d_xH$p$pJ&KVf~$9+ym1xfsGFslBnA6gk4?i4?>ZugldTz(2KJNiKBh6aiEPSA)LJ^%hIMzE$=1k-D#t$oMByZYDAePAg%1PvF^Lt}0T7h@LSS&H*(s3yVwAeSL@3ezsqB1op2GsYeR7p;M}>YgSV4zE&uT@A|%A$xL8%o5Nigu^(F6=b&2sOf}b#l@yHprQg~;>|~*#&T>JwV3IWCG}hBd_#m>_oR!@=~XjlKHrMbCdf19&yy{N4b`Augb$Noj(W`_X+Q})H;5(xV&l>VD(r1){PT#ra;8S4?gu16**ryUrX*Z2DCXqMuLgzf48)sL-6{tYc(VT{{&&ur&yZ>SA?EB=ssEZM!|~s3C1dwHg7W>vAt2w#Vaxvt35L92Q_#y6gQ5`s?~L`|Wi#C&thmb}R&y<y{p=|zbe4hfYMCoWE*FM$5HA^ELD|nHcTe?PN-grqj!CQ7$Q?M@1=-Di2MJvH^6F3$k}tA&wz*<jwYVt7KpnG*v})XsDhR!Bi)AND%t?u6hDTYI;htH3j=9zJAJ}M;EEn3gboX0i@+^WaK*4ub>zraVL$%p<3Zc3s89ioORX0A|dL*?6LMKm%cQFINI+c0`(t9wxq#qY6%IkLoDO$lFZ?}!$bvDY=l!5PoDz~!erMq<*L$%b4tX`|4rUL>arH;Vv%Z+kkBbRR25Q5@bt<#zvDyMcOYQ@%9D3<EIVT#_dP8x`jGo?)HUR}`)`OEVa>KWpY;_^(Tpe?l4VCFsPAzjl8-}P*MirrBe9Igv=*y6RMpeoP=r~Ehde5%WHL8{V(x(O0hF&~UT`CLRjy3UEk<HdJmzQDyaL56mg{w1QsgE%YjW@BLlH2T-#j2z~uTjv!~aonrQv%`;W?fP838xe`;0dZG>KI0aqEQ7i#4-}O9&8gi#Jo~m-MeW}%q-G=YA!p~jH6Ao6n$ADlrIvZ5X~p>tQt{nq^q!KiXoK#||48IcGBJL3`su-l0@N%kwG#bb^x%?*@5B#9v3Z-B{x{HcuP$+B8Ke2Lz4DtW1>N9eWH1cE>oiEiPs>>lSw(o1IT}nLd&|_8YroXR{YBQ@-e?IK{`2ua0YIZtq>hOh0tKP0`+E*u@6orit2_8QWcdS*KvJAOPA-tbtz<D~HOOY0nkohpb|X;gA>K<66wWWu*cH$KHg!RPQaPhgl-iV&J6VvbfkbqHL{SI8b@q0;+(hJvkqBuNxbuLuG9mH*Z#fK4aQ~s9_t0q{O-@057d%CYb_8s|p6ZM@{G<c9&?logn;sg-wotM~j#a#1Mp}7X=bym+SiK!LvPZF)l{k-!gUYbt)8vr3)qUHDX*83gzUQU&W6}FribER|(!6vPSz&esW*6kqkopL;&8HA!uurPiIK_Q<!6y~1As-oRs+NL}X!baWrsDgf_PuiSx%o0SCz41$_#9E?2jYBmqL`ze33*QT{nPnzkGS5$vS6OiQ|MH~4Zk!JFKb`dGKjE6E4ANY@TTa(5&}>mxF26L2!Z_7%?C79^*SuF4N=wIiB@3u?^&~qyxFT8reiSK@r~%Tg2zKz0<CL3hT=;QoNx{&n4?69h7Es<%W^3Z+>LfWD+zwF^=hfRj<ZGU;-l%%?<9-a3pLyj9VO3I85rFmE-|8G=mu3J_)x00T2aHYFz0MSrlf?PCI+kQL_ijXQzEH=H5W+*kl>uq*iH2!u_6y-VGnMAC5tjcwyJ|Q<l;Fv^n%E`a!A$}K2AzcfT><79w<Tt_rKx9ssk4YU-DAL<J7}Y0|lEj9s$$K9+ZkZJRKme`3!Q6@C5wMh13>h)?)m=uOKNDuUwLuB^=GSuC=Pyo7hL1`laz+oKSNp{fLhMzMA^DtQUY@i}5bj;IHwai{xX;4r;BgUKVUm;uD&VDdV7h?;q{KSzkAQuh1+bzaKBLl&gqx0%^b%c)gJ~qFMETY~g{pE=&&DsNOfFAKkf%I`(oYci~;gf@ez+LB%0UjfPj3wriSASM-w7i?_Y{3-pQ+Xn2+z_LgI;l-y!;(Kg@nAePWBM4O(G3$R_$3<}^t8$~mZqbcaVgH0xo^@g0G3&OporvP>}=W4^W0r=wxOD$#__{sEb@JDkRwGujZK*F1C4F-l~I8djUj&X4ULE*h6)JoL#Vn?YTR%%aIPS`=J?ExIKK-@|y7y3z*p}u%`|EM=yZu;$})Rq%4a#oLO?*6F9`@jNSFr&f2*2^ezF7o#{`4%=rpg{c=CLu|zIWeyp!4pL%IvulY!*Y9;)sPU;Oi1O}Q+?wtOTGfb$7UNy`$y3^eN6~GDMrij(U`ZSgobRgw#$H`?d3Er`{rVUy0$AzlTn84pWO|Lm5-MM#c?xhn7N*=(UobJoiN>^%g^nq$HWnmnAJ`RdSs&k8NeLEBD`hnd1_KbxM~fN%kfyYW(T1=>)JLX?_pzp+y4H!7#8V8Gq3|LVd3L4Dov#Aw9n;aWG9~Xbm6t~{-&Zqfs-vGwP8Whffl%?3-<ss?C;k(^EKBro$OU<=Fg!4&X=%w;pghT;0{96Az3*Jdl{Wkg4)Wd8{gh4U#KK2UkRpD9_==595M7;_GFuZUJYnxW$3qFbspJeCz-R1rBU2y#uL+GYxf64nz+xNgB`+##>|G&Rs#pz)o+X~Y1kmIWn)x~(fb$91;8jX3)=zhZNe_mR7s!&<xt()&N4Gm%Rhk6<mQ@Z{|FNd9(}yL)0ve7Sq5P3sd`=m!E-SF-=+0h7iwt3n^gmYCsNBbOhEll2!sQ`@;lU9?_$KoDGzfdzq<$|wNBet&3%V91XpAQ^9?nZYt~H)vZPg!S2<;o?_D*%`N4FyAef^4=EA@}YXXAS$N5LmTW`*gX@L{JHRg3rd@N^*60i?j>FgLw2tI*3(6$z+uY-V*Z+Q{#Xx$1#R>0!0WP*<d5FvhPj5KTPA8H56zj>udWq&|a)j6=|&=whpO8WJd+t9KLrdA3s$)w;eq0;TE>(dw0pBgI3Mt9h1kbqsohpOT<yWx<y%b4FYKugGnjtj>Pc)^M!7JqinVD1VztlF&AEdnbs%QOSo`+N#%uxi?S@AKZawgR+a<uxmrWYh{U#RFDdzESpg$sHK!)gd<n#gIT_umv_HDpWT)e~#P4g(wO!PO#)E4)2muAO$>%k+5@8Tt;onPxXnvpD{tn^~X$PCK0!s)EK~4w+nY5e;7E2AUg(W`O>A}S4u2NGQ$A^l|q5BhFYFZ!UTmR1D}e;2V-*1EIf}o*P83{d)qpcK{TCy+@vp}N5TD_Xjqe7f7M7Jy&8_{q@hY(bZZYXDpsKaMB|q$?CKq{hnQI^oo}M51=xE*a9Zh&13!~yP{eeW(I);nfzvQ#+z}-3>Fzh;0A;Ak06#AV7rJh{I?$~HPB_#emM&cdhs`=q4_x%TDqmR9*web3fOV)g`6acV(;n@c2BQFu*8jir-~cc}BvYFIuMYI|Xpsx?0<18)cW|B?^rC^%OFgg)8s88zijQrtND?EURL^m!-SPxR4Cg%;&%72ENijY1zJk~!s%M^u<lLGI>+tq~jS(Qp*>A$$EdVOKsNTF*igMmy|MEGRl`c_I>3s*yFDup_#{ttbk^m8Yre_JtOO41weU4Q`c($?WC^`186@s+CF^ekB;uQYKY$k?;hDa#BaxdzI1%_g{b88xWo?NNpOxXz$lB9+EgA-F?EXA;GPp&nLry31DLv&2aSKnjSeLZEhH8nxU@$y;df(d>z4xgN-Dq+q{EY4s8c}~eCSKONI4SFiU`^6(5KJ?*vXztGaoAp*ZlV?121J8Y$Pmx|`3G*KQzuU1;p;)QZDc}C~Lk0{*RR~9huOH4&ox!))<d}y~GS=+dl`eK{b!{mu=4ZZl=bPnI`{y0gR#crVKA<z3uZ^{Sv^*^}A>3MPC!KE7F4NGQJX+$p5ms1WRWjJZ74MosK&@t!1`DWpK>&hTED$K8XPRo78^N;*{M}*I7!dwIW=9tmwq4EfhS}>|O-0)d58=2#{owmhqx>r+|6>L3Gdia(vukU|%_Sj0jP#XQaPLdliT7>i941T-1jwZPW86`{8SO}My=p(n@O+}&iVnHo$vG*GNzh{#WK<IqJskhC8J38f)VD8Nn<M>1Hu`w4BQJuEGgWHl9!3)?51^ky;z_W!3CA%u9!eV?vYWP*QQf=70743ay702j!L7?A&1IEpyeSk6$rn>^ii?Y5q6Ukll<w)+x=S%97G7TDr^sVx_4M0!CTvv)Juh_FgCc!~wEM;jIAn|9mm-zGOz=aDiK??gL+N}tCt5?eCrbx+P!gc-8Lr=yPv2T1I{$`NrnPM=qdiY~Zt!E!%!|3xw_}RbWcoP+TFNf7ghVrgIm*}OcDjP1bXUike=dW7X?eHuoIrQ$9!5MmM-L{X|I7Gs(x`8Zz-TcrLkq8ze+RFGmQB*OoVF<Fq9GYpbsY5H3nv=$)1)}c3@VA<Ik~q34Me#QCv@)|=y<f>1L*zSa+oIsWkT8eWB4G_Tm{rGsnb!K;{zb+(d?zg4-NItrJY~ty4b&CW>#%%IUD`3^nwakrC@Y3Li%Urq~bkZn9ixwJ4a!~j89vfue=O)d*t!)%j;oBHAi$bN4ep@w1Wy_AeKp#&h|?qVLTyzEIVJJ1*BitXLG7R?3dRe20ee+=?NyH)hBknhyhX^8tAHPT*A1kFb~=GMkAqw<iL+gD6{0uVDe!{;xfh6mb3hNPLd{wKYtnJGld#&qjb_8I3Z`vi(7AWiXM`FlLmK1`%_(E^Hk`<`{*Fk7_`dIrmB0>z8u6%kMjetMDDL)x5@dNNl0VH!kD7J39$sy0b!QMR(I7-5_&dKdS_6c%U&@uv_XFyGc}E+u>-1d`j3O3*UtgTV)G%~VJmorlLB?(_~T218>4nWF@O9eT$0KkWggoXdQ|dwASaA^rB_?-eCGI^Sv$mS33Zg55Q{Z1H2WqHPA32j@)~xFqf$2P39r2XkBiL+C3Davt~4->vt%L_>$ZmU)DwO`N1n7u7(*%;h)41cx*jc1K_j)6Lg8MKj?3Y=N3MVR*&39vP6z)XVEua--r4PC;G`D2;!v3D=!!eTAo-kXa<DkxKU8NTGYhd?73(!231Lna5a;h;<Bd`kb!K$1e68&^45AS$B@<3tR=<ZlwFc<^L(gFF?cfS2OGpJuUIQq_5!1G|CmqDtvuXJ%6FF$K2t!&+M{TGq*=2h3NPQR<S5kED>e81K2K&QY#~jH4#L|utAD8eJ*s`qATfGW+>(U<}>cs@l4|K^rT7n$}gGl{A5<jxg8Iot-$fH3!e0GMwlzJ|yPtl7mOzgjKD_<S;tpF@JfQ?%@BJ6F`RF51ZK?3V<W@*lIsuMiem`e}}4*Js7>@I|^(jYF{Qv}0+{KAo74JYTRUpjCGYDNO+a3VaJcT^Zv;P6eVN<mOKe*L@@iE*E`LBSm<YBCvb%Ub2>J9+AENHDSDR7@sDh-0?#yKjOKhuZ~XKp1hKXe@UPfh>(w3xfkK$gYfYc9i9^aAuG)F`H|4;8<?XgyqK*n#=CQa$#Z;y+PJSx9g@?g7pRMPUhVV&ZLDiiH)i9trTfo(=>cDKR~&=Te-NJ8(yX~)aQ$sjdV+!@B3lg<hP(b9L{}JaecbJ)X_*+nX>Vik13a=d=Al26UI{3D37_we2TZKRH2<17S6t>S9?`sB3!#1LC06TiO7B`xk(A#x>A-KV)wql7T~KQH$6XNYK;g9%&+NLXH#J*S?sbOMYkqUCN&xucp7%egw+B&RoyP4%n(ktmk*=grHH0$s1Us&iJU3s=iC-WzO!<yAhc^Eo+N%=r>(c`3$K|9>Y3r&!eqKsOIgO31zt~OW5pp4q}6dR<1GJQaCEppe@FpwaRHQTe@;%e`CswxW~BIiy3%4A6Z2p=fw!{Icxwi|pVO}Fo9tdi&PoUe0t}HC1*6*2O4LoptJ`J|!S@r94@EbkoFxm*qy0UH_){eLfz|?#yiI!w18gp!e4=CU;4>VDnRP8W)oR~z7=nV7nCL`+wXvlO{+Qh^6oq{Q#Ec>DfMw)Z8<iPEl^@kUC^v%y_|WY=GZ_NJr8w#ZgX00nS^dLnHvroY3p!;weJRQyLTD`Ly<yc|eZ&XkYI9u6oruzL_yZAMB;E6DAF=)*0W+|<p!ezZ@qikts}{LAFSCQvkOuzT$kv2-jyJhNbCohyosa<Qz-*A&6Idg2rGq{E?bW4`vC1?NywTu$FU2f{DGlLAL|nP1ev<E-!Yul?Pmy(KyVfM!P}!QEa?bxe_gXaHj+|>-2sjThr}v++!P@*MlLU|hQ$P_O4aq_Y|Nk))m{MEfe|W9eZ$<6%v}O>jG6c#KVKGDSN`|-%H2(L)JyD6`d)44Me?K3JP{krbf&W2oLwtdCZLxXbUdo5bbWmP^{+@UsBD=eHO1|tQl#@TH3_Qa;OjY~>2m=KJ3?^uofNg>Z0>rl+e0=a>Bb?vf``1QiRg-#uHEb($z0k0zC4_a3!U#S3WBr_p$UZxd9cfJdb4!*F`ocFO_#AXsb-|SO_|a$Ka3~bm{w{sOST7iZ(hnZ{(ZR<zoV8NEQhE8NJ4oO0gzJ>&Pxz>G?pK)|nDyUY%D&VB9ZI%Xs9WA+`8;ubroZI-i9Fq&42Sd8LO6lWTIedo`97r>%07REbBNDJ%a5}8qo~-+<#LfQ%DHFqbJXMUbXQhwaOXhKuq=BPR?CE1im58b)}rRhsho-wpP_6MB5E->(&Z8>&Y4u8)X`)zJ3C+f@Z<HnMW{Ov5+M$Y&4v^q8Xq9#-q%hP(TKcnZI1*JKF@&~`g}O_HUD#XfnlT-0%8FK3HD$J5Dpx;!2$>oI8cBw2u0VjL(jE*uHkz>BbDwFl94)eG0rC)olrt|I_1ZA$}`d^rE~~;La=~=0|@6+8K-QYPaVb?pU(d29E2`@g#9i~2dR76kGcnc(*HLlq#fV)r1D8B-@W*n`ioKeJBM=8=dy`3VT-!46EX`+P4X|<jKZpvWu4_z%>)UpQ!%a6qOO<?^TPrL3?Tx6h$0zT)<RKATg0bsNFexN4U%j=LLB75CwbP0t{sbOSTq^-kdZYC)n+nmC^To)=Tn=TauQq>=<Z`&>Mc&fyT!sG>HKBG2`Rse{`AdIZ0}flbnQZfvLGd`l@ztGI;gEx&1fjhJRb}eU=Sj>K?DyN0tie1F+zSd!_N-g|AL4M4<3LJ$|jk~G))sv(}miif3O7X9H<U+-TGMy8`WL9Y)IRo-XBdn-=i6rAYnrmFhJdiLX>M%YXvG(?2|LPhmFz*WyhJdwg8Z*24q<5CM!MX#MfK*B=?&bh*Cag?|x7?3h-`qi-|BC`X%vjE64N3btm@g0j_-X)D%AWF5;)m!@vb5%+BZVk~;W0<5f|N^P_Xm#V0jj0zW+<gwHQ|>V_Zc-RX3&?Q|pokHK0v+Xbg`sK&XFs?KB+T56)!h{|N9OJx8_U}PjJ$0Gqco;51V%V1^dbumb)+a!2`%^C)wVXaLjoC-H}b4j;UXum03DH{+IQLQAZ;>d$(`aCS)Xaf4W2j7DRqJ*~J;#6Fea|TiFL&w!G#?Po$zIBAGy{P<xcp%!i6gQL=yELKo6kbpl7m&isx7~~_H@XBwVad=OpT4-@*ZWiQ>njMS>uPrrMF}bF(R^8Z@u$6AFhbXyI#VXqgBVn07F9J^gRy+F`P}i9WTNW_gZ(KKMMKfl4~6&Q$m0X|fyq2UOy_>sYf0ZGoY6Ph9EF%akn2RmKZ}7mXy%9on$MiJ<L^#*-f)3EgLb#*pMA=gy;8;43I9yCX16$yKIOHGd9!^lvAB;dSZF|kh0q1&4^sz(9jV2zR?PmBFe=s!nrXe=_!RY4*DCRxlSA;`V(1>j_iNUKuw8I0yeiWp$!PzATk?P9f*nh3^K?~(8`SL5VND3MsaVdGrM8pdiNz+E!xiXiMpe%`Y2mY2Hp>EaDp<VEd8c=$!ms4<gneq8>4TerotYwb>Qvx}SF?UGH%KP-!pr;*HY(dGlh$Pt&En~(g;uR_gtMp9#?gkegtM_QPi>NK6EjAQF48m%V*&yJVNltUIG|0fOdc8#%-Sof4X^SVLxzDs5|yE4q1^~EX3`DL=~@}(kDKyhfBgJrv#?RlI5)}NPqtVlDD`tc=E_m8Y_=*oL&GI|=-B1w&44Y{1|&>GwMn9n)K*j2i?S9@2mPvDLZT^HQ3MH&U_k;Tap{$BQ`t<@MaIjH!av#car5($kWrxP9hXKUz-6&eYNb@*G)uIv%svNsuFI8isnq3nNzaO`j&5F}2Wy6WNEgKWeo?>TyPwuO^?pZ2^y$?@!4rCwb_+W9WM!#-2z9KW_cWe=+@H8huqU$;oXKo>YPFE57+Yzb1zDbox-RUgu8hjX^U}>28!o&W6DDDGTCb=UlKHBOg<Me~<+Q*A^YJ20<Hz^lY#QIsehMFSPAme64I6vRmJsYg9&AoF>F{vhFW<xF>_;Q+4?bl-W>ZW)3FFJ3EjGl#chCW&5$qAA{HHUv$8Hct9?wNc=SQa>A7sXM7jbwLd!Vsn%lG&i!ujvp-{G-IArI`~A+IA?!}nDFd>Vld5JFv>(M9)m-Q6C-HnB&<=A$E!MhJY_(me{1Q)2KTgdV>|2sW|#(BG}!w{$ed2XuH)in+^%uN|-nnf>%l_z&W``Ezi-*B*zk`kBvNyRR5yu00$!75D)i2D@G^WH9V;`AVQ3fJ0K9c7N*2rFUS%ykX{O6Je30mbgkAJ7G(ycbBT0y3fsydUDf?vi6b`6}_van&SnBCY^5aa*B81zijS$O;Suzc32DlQn^|roe0v)2WcF%xnnO)YtU5bfv@-)6WAhbFbrywfHIYCrK;r@bydve+DWH+twL23N)aSZ)N4_W%Rkh_r?v(QqUC-V7?ri}wSpv+{i@-ex8Fp?MR|3iVxuMD*EOTDm^A}?`ZP({LNQzLT39I4wA9oP(6GCim|J?>iE6P__-^Fd#h-=`!{@`h+}xR{RDiJ4X<ltC$6lKT%)7=Qn*((tq$mOFR{<Jcl{Nw|H7%gG{)Bz9FG{?C*xWSss~7cRC!XfD0Z@Pgqy{(|<ssl6iQxMDx}Z4ZrSLR`D7E7N?o^<xl{Ks*XA})Ql?&I-NlhFtPbSwV;;1FZl&74NGOUOdwKi!r8s_OQQ>Vhj6PzF0M?_FnHIfJ*)vHdp65xVUL#&|)5c=6%!P40vjrMWGBGMK;s;zi8Lsbo_dos$%P?`SCxP_`4S8&~3JEukQ#KIN4A2IB;8jRz4L`ju*!la<12uOXjDT9fZo8Z>6t{F`1tgF`Kk}#;2P$&m=c?Fu#<{jBO88yN~HDfO>iPect1exXxTV2|ZM-oinB!|ZZ;SSOS4<J5*ibI27sSia7{9s<?MBHaUfIxz^(nECr4e>8lVx^;+0Tkug*Dc}!yRmRMoJ>aIaNe6ty`uXo{JleGfSVZjn!jxETY6~U#S01G&;mO4n{UyuJm=mdahM_2Q59_sNN^Mmqe(K!WjQSrywzsa_x`K&7=DbgB4%M>QC+UVs)l;E0rrcbHaLbS6wkt2uoxO72W&>LrPQ@7YoUvJ(SQV>*)I0&?ZEr*T$W{7wv$A8TvY3-y0Mi8SG)h+&2sNb${3?9i>sooS#(+mHV?B?7Ljw+V#C#hvQbz3_OJreq4sLh*c{C-3cP6)-t;rd_tf@dxL8b`x~JN0w-)+EQAMiSr69$eELz?Q!-^^lYpIN@+RFmPjE1MG%PWm<&)SS-?VAm@clp{<l(edgC)%p|>zi}YDgAb#%2)%aC@X@O<zReAORhdu%j~t)x_oLbs&b7R_mUVY3%&MbWqmRlXE6wF6{EYW{kkk`He9dnx~pTQks7Xj*G7$|Vb_AS+cearQ8O6_!e=91-p>S&YPGFFQlkY?tiin@?Qd8X1>$fTgNTU)roscJ!o!3$Xz%YZzD7dXzMFe&?h^jJRS1X#97)H@9av8U8myPi`ziuAg`MtS`-=z0oswgeUPYI>q&VH_)D2XnpnBc-*rL0oAcfu}Y1yTXq)3voEV^vejVe_K1ssV)Cj98Lt$wyz@wRT#8?I~bw1V>bz2^Kx5=QXbf@|UIx>_lSs-#JnT@tC%dj~32Js6CVG;H4854tAxPLAIs-(G4b7b<u_>Zo1PqO))$KHY(9Su+lWL}eUgs3xJPQO77XiU<PgNs}~3c5|(D;<JG$XpX~SuzBc2&>mPIG7gbQjbx^{K)$AEAi?)pq(za%!Glc&i38-p%h6Pf3TfBcuN)q_Y?XpWW!S=%#S%5jvRjvi3q*yWvPt9(dc%d9utlNxRcEstwcNj?udZJ*mBwmNs4!ussfHYVuw#F0C!ce3b}I0<Yf4>o5khy5ypR1eGTR~a2On;_e$(L}-{^xr+K~DBeY&R~BQUS1tW@}^sQ~~4006T<030412?XL`G!~_49tq+HGPTepg&jQBzs3VM%%Vxo<caQyuaV!3Ca>da_=sSA0*E2jdU_qGb(DE<K)FuYx}Kq9-rVBEdpcg2Fg&8TNg<3nvVhi$N)PAB0Ym18dKmgWqQS>^HWzS`0h2H4jOT&L{r*eds66J#+zXEa6!#T(9i;2e<J3<E725bd#TMEI%W$<6)Tm*XIB%dl>A%4+!c9<o1NsOi?v@yCz&0;uVdB{YKjk#cq#RIG7o6||wEQF#D2;MQSv3-aMR|Ypeu*(XT)!Ycb75kZ7bmezKzmnF2Rop~1N~-+;Yu}TLmdzxTgk6a9Ud^xiE$12lRvE#v3}V)g4YMZtpvF%>F>+GtKzh1AB)mR<TYl~Y5h1b)kcH+#QMy+1gC8tb$|g@6t)~`<Gn00i{eTKF~8tDE1O3+vkhXXIO1k|V@<yrG{Uitd^Loqudga!y<_O?!x;n-)H6R$4Q%6i9O5p~SV$<a%VW!qEj?OBIJzd&b37VE7~p69+N!l=v!x}HK3|90m86QA{oaw0SaR5Ww<H+`Vfw2Fr1IX?3SPn1fFUC3m;;x<5!4;o45mgzh2MYAqd?TdP&4H?AP1+7^Y7>rhN-VU8b(E}O&m{3a*2`+qN`n*Q22%d_j;5E$E6udJ<0AQEoKe5-5Xg&S5WNDW$5O;$DpSbAm`TeRWg640vO_{f?pr?%9~+`0k!|xr!^w#$IKC!l&g=Hj~5wdOUa_vz*6h}#?u#URu!`=Rbc)x0}zu?9>>+-kj7mlGl%Hyc#yQUIuc=W+@50o9DIphQ3LLxF+kN@RutHfJLLy4RwGE*l-yv42ZK##jmfRX`-~Gnv4Y|Y&Qx5K$<-U+0^o^dQCa^-DU|!XBUALL=Ot~Fc&c{M%)v~06+YO%%-Wd(O2v;5?G#de(EH+kf8HL3LOMow_*J@S9V0d$sJcUxQ`#nUs_+}cOPm{y1NyTzRi=MK)eAKcgVt(GGTTrI_&WN#3%ntBKEjn)kE|TcNjyW<P*DxkL83uiU9DN^j_EPAhLc86=q^g4i38joSxO<{Ts)zme+{AYQX~qG^z4}c2xlAo8L*>EPZ!Rk{NFS1QJ>Y+b7xQBEDSDM;JP(mi7E0GHrSjB3>@8(*mMdEPP6)CtJ9m}`7GTojct^i{KGz$#6emGjl)u^VTG-5U%3bm|F0T<yJqSSn-bSZ@stkXF{;94-PUPLZ;*q=O(7vJ2$xI&yOw4kn}{wR$Tu)FdZW&cw{c2xtcS}f6@+h%hkmbu49HiS(3%2__SoFI)h17Px4&)YaccOPWCVURjY}4|lKgT1Hq`?CI<xzsai*aIx)80x6a}Z%pYiIF5~zt5$l`7&7E5Q&n$;bQr?H7f2iE3T1xbBTxfSt&2ZVvkgBa>^8dGFRQDh$jvS<yw09<K!rc02UZ;EmVGmg631RiDCIX8gFn@r%@d5LC#r~W-_-5<vi$W_@mW#X^t`Yb|$I_y*X5Y*0o&_D&nRz{IXB(;+uBCTM1Rk>VpUTKgbbYt@lFw1PN0J8KVaYuXe<1yd@NYUS?+%Z&E3Yc#5{?{6lw17jmZA>*iHXjXX7}Z5v)RQGLCLWF%)pG00uvKUfaHeAy!_iXk=*;B0LI{_Z1u0ayHN~u?!ed%=Ti9H$T)E=q1>B{FD%iQc0vaA$C*@`B<~6Todoc&>hAFR7@1iD=Eg;lNz$9aEa%m|vLTF}~%fH|e4?L1@o=p4KRFw5e)~NmE0Pi9Cv2gf$t@NewerQo#)&@~n>C}y2rifpzMzLJZE@HYpBsBv@*8nv&(5c~iKPNp#Ot7ydj<Bywlu_X!1<wR^cH{A2=qPqGCgE8E`<K)xaU&@wwG|k(nMxFET9C~L70QNXAwdr(e|ikBr*)=uBg#l^L;C(oP(5J_jjd*tO>Tx(u!;OVa@t8^(5jdf=Zq5oEpgo8f+2?X*Tf>77R3$Pta%SRR6A1VZp??aS??WkEIkBj9}2pgDR1o^L6a^_gt%w}JK;D`Wj$2;4w%#$o6Jde_}9=rlU06f^k^LWbBo0C#yJUIoM3=5%>e%-G0L(BX@{M$2!c4o$AX;YOz{R^!gil(=Khk~lrb0R8w`|I`javG4Czk?Im~To&CxE}dQHD*f0C;TQW0QgZo8AIyfn}WU!>i#ioe1Gn(-iUx<b*|p9{Y04o6F78k!!UNAtYorXdldCa0PwKwRVOu^!rKowmdGUp5=92RK#?w+y*Un8Ck|COp7j26(a^_A<el$yXx_D7_Y&G_6y*wsa72B=2X~YO+eya<iy35whOuVit9lbVYCF%3)L7&rG$RUP+5xfkC^0`FIriu-?qLTjY#YyU+pXMPFlPT7g{)LQ}J(yzMxH8cCBqQ~2$W47|XH9uA#|s+h8UxQCun{{M=F*lua%Ll6(B{-9#JQGk$wS7O1^@2YCNL`5E_vRYOd`HEl4qxwN$1D_=oXO{-y{P;qcgviFthiEV~9C2rfP<_R>VZkfR2ZFC>XtA_&e|jnx%c(SYTjLeJ*$4Bgg+Lw$05owk%-lCfj0XV39uhhZ+B$9~IBAr=k0w&ZVLSVJf?N|GKBjtTa`;0*+Ix8UvX)uV;>|CZ4CEWAS01lDM8k_WT?b&#MT055o`;JdNkz1;8p~LqS)V%yUX^QCX~kc&uAN7w<z*G;MX*;p88-f-B%EpL8%cn6=ehb|LLV?|jZ{37T!Z6?Vezuy;Jgt5U`Q{1K1_!FsX05He2aw+!;DZG>IDP~6gdkiIIMS2gU@8&w^UL)s7tQ=HN(;QAtL|8o3GeINVrf~vzb0R|B|vjTiv(FpUxjiFk*!8XT6f;fRA<2Vc*)hZq>v_ii-H}`q3vp6ssx|?MFA7;`y6vt$0FN5l7(20M<(h@vGeR2?T!isjK%cr_96W42Ecuc}!N)Jsq%jhD0_1e2ilPgpn=I3kLOOQ8P>r%Rtg#Y6V4eaS?bcs9{cSCW_Kpp%xbQnU1PdXEM=S5Zz>&SdIEw;Bh{?4-|uE!43C|_}Rr|T+SD5gFn)3jfDW2IANa9MEkLn|4jc#c;p#fic`}}a^V&FMvp1MI*eaH$1#LYh!)!R{_VNa4|J#&=;5lc{7}?_^APQfZr*v$*aKuC3m3C(x6@0*!dbZ6&LUaRxcSSDKFc5_3DdlhG1^m3=#0YAb!aTYwesCFM60Na3Cz<V*3e}{_X+*LpeybKsk)GgrgI@iwB$x3fz783NLqM3A)?6=y5XC{NYeaCig^4)=N-7BaiwSi3_Uk$eW0_BKT5S$4!rE|D|K9$t=?%e=7aNo=1;;|pQkpvqXph@;UF#ofJRfbA@-@)dgCH8YUx(Fh&Z7MSUD(=D8M#Kjx5Ctb~2H5v?g1<JM1Aj*cm@_!zT?}LBd0^YR=bDwqO{Nx^@O`$NhK)8PH3vaJl5_(YC-;J6;6AE_4<tQU#P3-x$tp|1nff2$xAYx^D%EMVc5f-0I|NZVdmmK^>!b;zQxP(;KXV;cecL*i4*&M;t5S!eI!DP{hlj*ybXY;69Mr_-jRjl=LtXm$|KYZUp|=`sT#m^PJo}SQKOw`9*u=LS{s@&vM0WDT9@;gNd`N<{<+gdQ;^+f~cYVHSViz3ZwA`VSR2fXR6!CBeh|EryZM*+{aO$8mudiaofqP@6PS8S=6kdnC6bUoD3&Ep8+I0snpy(3nU?q9@i1iI02N`DfN^Tcz4V9{4f-#Wc{3wb4u0V{IBUy-7jJX{N9$x5j|p=rWW*0DmjM>=Z|VIBFg)Fhtx%Fj<-ihkq}u_OuVUDQd%i0tv&@@sIiJ}=2+nd_N?NX*ES_E8BZ^k_d^Vo;M~O`$K2wwg+j@2$P-zHTN9BtOcPa0#NAVNC$zpm<JdB|a9xAbd(Y&>`y3IP`*`7YzEG!4kPQ}$&P^LS>Qe1()9qkY{d*RN+)<Mlf+3%}crM!*MY+O5zyV}^B*8`yR5*E8L5T?Ll!%R!>WhGQOl&w`j>k#nx-6u~2M--jx3{Ep`Juova|Wuoqhdh_g(HIPbbiPR$3I&+u(ANpk3nh(syr?XV8(y`gE3(byxHiLKx+i46}`O}JA&^J4z+xa@E!nxgfI(BdMEHRy9zelZtr&sQN4S|3}`~QS_ELqZdoEt3r6CRJnVTq(|U&#J{eCAw7tGjJ>`-W^18$c;%6DuCa5gh2v`FAm`eZmb<r$8`H*ey0wI7-beut3CZXgZsLS(KPt%5<>?0IW8`=8DIsCNoDEFslMh-Oo87p?pDT%Ty*EC9|?xPY%tOpV`SxHSzwXL~BWTv2!psM5K`W9ye<}kRbdydUBAM7dPd;m62xzRh{zDldD`$kAjQ2F7|ci+WFQH+}B>-KiU=yt*6scn@y;&^UWA=ZlB;dSmRNVcBaF>#Sg9pssbnXIz#rKo%vm|IfZ12n`FC1U%-OaZ2m(KwNaGw3o<FS-Xx`BqhjeCVFY&Xs^w3UEnwgRGH9r<+G|+A%32H|yK>&nFD&GLTgVVpbDps#@9sB5jU;cu?VSt#F}fveuPAviYcB2__Y8hpi&m(Dmhh7kVr|otK5iJz_Lp0gxp?4e<~I0f14#5mW`?Mv!33zsL-7Z7flXhp2=JFp?6c+@*!t?!Na?y`t+b-Rso(?ZK7%ke9Ss_}SAWB~4MJzXbT&C+g;nG8^5k%N92o`5^*2Wi?-27VE4r-^1Iyx?ZyW%BN{5o-k_oOv*wAs}9rNe>uHL;KEc4t_7FPmJ`$2DL!6L#WRYX%5#B>B%;K}&bC~Sq))-HqP(-*5QP+T(5TY8HWIiDzhRbCu=E3C;qmmTclN2pZ;19&WI8y44y%VimX+EzE!H-?72*kT8=ld-KeR)~Tc;vT+8Z_P92V{1oqLN2Ls=M!%`1Wj*W?L#Y#X6ccJjfOgOP?x7+Jx|NR8`lA(n@ys=WP&Dj;fv1teN_3ka%3OH$vOYl}}aHVVtkIJklD)<BAf9*D+`$K9$VyNzr^9iNL=p&;vE5g3k}3c^L5+iPuEQ&VgQJP2O3HBCo8Cl)HXilZ=uxw22|0f@Fhqc>Rg=&47!VGrw@$e-rxY?95c;Ke%*;bXNgP#lD(7bVI?L+P?gCbKj3cN2P%GIbg8Cay({1RgnYQdfFS@lmt`(1lEz7|sKzqeAjiP1W+}j7Fg%fvu-<bF1#`qK3JrYO_TyYBRn?XJUV_C&u)^XTqT1dPC)d*~b&q0&3$}U1%^k(BAGK_29^LuIsRK_HGb+t0fMMceZsDA*d?e>u&oxS|$)jBHSEo-5m&SrmdEMqQgZbj=ousxWD?)``m+xk{_GfvYxooJ&DXX23;b#Q^+XW5O3Bbxs$+KylcBqb_g_;e=oJj-YqdqYR4D8*{k~fyA6IO&5Ad|G!C8M(hpw}tyCEklGf6tR^g?A9#1b-r>1NHc{+WM%|y|~I2GDVK|<f)5HTPq@p2>L8;`y-5(WVs1z>7Bg6^bROF9Vj06usN`rV(wx3DoP3y;$^H$syS&tV-0bS`v4<%;}d>w*f4f5g0XwgrnINM}CCuc|EdM8wt(AIGeLci6<RU26GFU2ts9=Egu?N!EdxXgm!^({7DJdCmibM`Jy54=#8@LB7&PH;d3x>xD_0#Y^xU{}AElTZC9GgB9tVE)4jFtT0Hst((N~q>^JCcR?gGQ0C>@E27x;_o26L;-Y0{P0xt^IEMZc95<}0->i35EOHT301l3gKpA_OZYvRw!yL<L-v%Snk71j<I!Gn>(9qL31lVw+4;GV_o7A=W_|t0P0*-bA2q}CB{EGKq9`0<)n8i|26|1vSiy~(Pn-6L_R4s>^XQW!W;CMl-UiMJ=Dtv~_<xxYQ&GLt&LB;Pf5KhI_pHNX4hmGM#g)lk7h=y=9*`$HEJVtU!An0N`^w!Y1MkR2i*i(+;l$OxG=v}Jqxom@e(vk5%(+O;=L86-{C6>1FnWT7WyYw5OQ<at<Ptz5h`;3*V$kUOg7St+*!b(2lfu_>f$!i!LmDyGsAvzPL0Z!F6R#>!F*P&^+O9mlCY6s0-(x~De2m;(vAun{^JS~(YG5{p(xud0V*744XH$^@AxLz3_5>_&?iP)n1THJRUz&yH!jP{<UTsRhX=kNKg!Vw(}qcC`a>ETO5dIZ<1NK?_YyExn{`lPoYB7+ZCbn|N&4H;HBHMhqQ@74NBC_Fv<3Itse^;@@&%u$_HYBed%1c5{xE&)VYcs1tnigm=n0P?E;Ff`I!$j`w>xAH;k^i~OBXsHS<Pv!<jw@CGc852i3Qb@3y0eA!RuYw@MsnUz3Hr-8sEI93s!*@w9bxB}2uw@J@sv$5fw<=v^Vlp;Jnj<Em%yg`<eywp3SMu6O|7-7$z##k6MKrvk5-H0FOi6oKXc?n&itC|6(B&WbqiIrU;4ZeKHaAW6a~EU*j0?m1RKp|eF%G)CVyYXBL9R?zXc^om4<yhUFK{C}u;pmB8nUM&e2^I~ZQ*bq`&M6%utW}egoK|@zc;z=L#nQL@3igWKu*7ed-gCRez(|S$lww|x`<?T`g1pzad}G)7%h>q`mKL)ZZiL<XHH2>$T3Ix3vF-=T7Tau`tp7iSa`7l#562EyvR7vxa~*WO?>xVSCX?k1Hr@<G>p=9J&U!fKvltFecL$CXJG_;f$2MvZ*|B5=RF5JlNsKZb=64pde*63_6p^5IW>|>QcV^&6@%`+vy~$qH|##6M^x}}7TG1o6Dh6``(nMmCQ5!Z(~Iy!Www3%WIH<QX0LYQ{ldF^$Rna(1@XsAH#G0Pt#=DgVdH<iJLxL|1P&y;f;NZ_x(ajr!e&<RgJMJDW=sp3%w^gBculC^h!qvM!k?tLUEU;<sI$sG<z#kJK#DGj-#GeOAuA?-I7+}>OuhKy=g7-;7|1Vq)s$u|#{ot*@Eoq*oA_YS3-dkSPa6{{H3*{N^w4E75ZeL_aqJpUB*(BC|Gidl{<qq<TM*i%vfTNke}*o*TR1kZu?<lhhB3^vS|DcNtT#=Z^W;$qRLnkN^XXSA5OJq7BILmuEk-CIu9I(*EzTrCRUX8SBiI0=0U=#rja@r*Gyo(5NSlA2`X`yb$P;ATmtqZJ;R3HS?%fV>!V)jw`RZU%0{_{(q<$S&hMsV*g@x=Rq}aG}iem#sHdS#G;3JeeS1giz(l`6%hhnRx2}`{?2G1LI!+BSqYRu_+J~=1mvaloJ2YO1dp8`mfNq>(n`_a^3p5+65sj?0C*6DUjEKb3jq$^NDi@`}#X#?A`FXWZpK-FOBJb#%|sW>sTM0s8UAB63fsuTFuQbssGIX(y=wS?vt!OZ=l8i-nU`k?ZMx)RI>0G(#an(ct*iN@n<L=sAwr=b4C%!Ao}3ej0#hrS^4NeOR(j_@H)RO8F(Ykdr)bXwM^nL*s42<P5?tM{VVU2PR2i&E9rz5;iZ#6h_JE*qT{PK`2OH<=@yoZ4%EK(PJnFTh|TBzcG$0!f~h*F6NFMBQ$MqryMkbS10Yt5rnaVrS_?Tz99l@F>~15`!!P34~~@J^f!JwpcM68bcV>Ii7QYsR|Hmc>yxD0qs(wX18Q6t(xJ-Fj1>g(pFMIXn2DMJb7LUx}aMSy^+BQG$#jRygtGjz&y>a5X&Z8l+$G3CsMCe8$7a|s-%UCuB79t(njVUg)uGr#Ht-*iJPc@LyjIACF$J|Qygz{Jl52kLl&n9ljWU)J@6KQOgW0Kmd~O}b@BC)C!1{u<xg&tigNr@c#mf15$e6ht%ZBaCx=^)+BCcvFc^yf+zd+X0Po-ykZp<|!0apGY7Nfg?0+&Z3`~9wL7+zZXlhLq<<WHIhPg{yRRBPuk1CL85EggR0qNpe^_ITbXBq(cSm9SOmI+WoQR3C40-y=SAlZV050s%1tX2~Z+p1UN(~xijH@rC(FygcCjn`VB|FBS=T`fVOAnq1rjTndGH@rl{MA8c@g%hlSQ;|=4OWf;_!tmOxAoJn^#hoV#yU?(dld0w~MygfXO1|zIwirXH#(y6@PVjS#815=yHbgb~7@oiwR9bcvAUxyYDi%0#4IFk604U0#DA1kOY2+yN9F(o1=UuxscY&M4j|1+qyf&(B%(pHF0oYSc6h0;-T{#dfyFxdWJtfjyIqBDhmgSaBy?h!PZKQKmEr!#lQ<F4*@~@BKnmG_<?l^<rU~!w?z{`iHM;t=yy%gG<vFx2Z_ful$LCOJ4Ux!(L4oHixV0ZlMf;O0VfU}dQy=IK+Z&1z>Z+@_%YQbB)ftCOj%H6}ej-r5#9Uw_XWR=)dfdjCuBxd{!$?lP5*bv^@Bu#5-&4v1zYr}O)3-nXDVNl)*0Vx=Qot8TCPB4;F=A-HW!hPO{1PTk9>Y;SCbol;gszR-sww0`Wqyb%`z~cn->JO=!cibzTnZac710MuECyd50<Y^puV5K{BdLre@luGT0P%IXtBYr-xr0#tA;y9sq3ex@ql>zfF`xC~n_zh0uH|R*$0E+)iLfizlILm8UqXNK$5G3d&=VJfc4U%`TqTTL`1JH5QH26#nl!4BxwZXNA!*q@OAJnh_Gkird_#`nVI0@m6xJEedjegVTotThxtBtTb7l{CQ(7xxaHcRUHV1gO^10i+5j=}iH0Y}*u+FOn9ZvG^FFS)Wdj`bFp2bdbH5eG8k=IkFEJH^N&eW9p74cf})4`3OrAE-$DC}F<8zi$tE^0MAn3U2`4EuCnAugpuE4s*JoA7!o6l^4OY|DsZLD*U6p8<8;rgCnUx!It`iKups>pZ#8v5C6=G&11Ja8=S!oJYxf_$#ydS9T8ml@tC|ixQF_Zp}i9W2ugn+W`jx3vyp)wp=H3osol*-tmVImZL~qK1lQ>i^VrQ9BI6IH5<>Vt_zgD5kmoO_!esRL#eF6Q9&sc57PZ&=s94|gH%6CY=4y6TNte?J$ZL|W&4FkO=5SFlbODUMPA|znr26+m&H08a#NwkRLQFLt39ARAb<Z?GYEtM*OBtZrhDYwCH7;pP<imq|HXNtpyUWd2g#B`ZSv9GZ6Y|tF(Clawp>Wi$0Q=0ppckPFAmBO`U<R+GQW!A$vy~pK<-1pL((OAN_CaM?FPYXbp{sLrcs+sJdxWK9et2;Uz+F(0fiSl+iQ!4=y9O0`Fh|91p&wa!zI~>s>lml%*{ZGX=j{}jjLld`5NbCuGmiux(R0A`Wo{-`^1_M`j!Qvb^Ln17bP-s0+jRI!i}9Ia?Z0!2idW4Tyhq0cU|IJ%US=^K`&#!s>S|V?!tPjZOstPjfRI}AtTK=Q8JwNEpuyh{1v2eElC8na%QV6XI-Zo}^;b;dR#krc;M7v`vSaD(jX|=xRVUaFpXuc|iJ=|ifGUHb@L3E~7tLno2=H>@+E>eE3qr1{@0QWpLg9N#Y_0z`#MfjKtZGiA=d>vuJQg?g=Vq`$7P6z*aP#Le>AV^LoK;xKWZzDA+i<)oV6l6XWL8}bEW8BL6x%xh6?j|?Bh|_<5d+L04t`cMoI^kCXJ)V5zQ%j`j0*r`cN=<%UzCel$>uP)xl6!=86Q1w+a%p=PI=ya$;EM$(FZrJLvrAXJm)#s64#r}GaEr-YfY7%nk(CPD1r4?_jJEt7Y54YUf^ix6<9qpNrwHKxCFsBz<I1=LuP4Ct!cPC_2ID~9G?fG6ftRmn?FY{Z<Gva7kZyTB|!+U6A0!F2?MoBYV%lPRpc%z84fi$D8?jo2O>_^LxDLr54~w?ec_7|BGA&E5|8iIB{6Wg^!UG55kbDM&mhz$%oX&$qVx#ojTZ^o5Noa0WB7mMuSH!ET_@=yZl9%vaa6_ns$O@Wn=nKXUG4r~5er?GWs3EisXP*d=bFN_@B7F+7aq`-W$(=coAqPY_Es)*sJb)3uk%70v(ZIOGT>Nly^NVlDENT*aEe@*a?O2D;6j3w_R1a3R26_7PiwUQNo*alJ4*VF^o9%v@6R0;5~9LilCHq8yu@J=-LTV_QI}wW?VEX(KALZYxG{7iDA;iN`xdYVmE-t3^W4c+=S5#nrozIgG+0Sr?`L85X#v%o<`jphuJuhuVr*ax56=&_V}T646q!RI6DevRWlRAkl<N;Z&5s(2pwCNXbt>c{-Ogyva#WZ6xn?^c5h-xA<s-#40shG*kCHt9$)VIO$<4g>8N$OKeKxbf9-on<X}c}f9WV)&FLJdqAH$Jww)`G&v;%rZ9#^@cNpY4S%OYs0$jT%@BHbGqGv31bMylAO6au}&W<RTd$Un?_W9z#}q*kag+`{{8U&fo=TA&z&g|+&H85kf=727Ema#W%T{G51)-2z%7gFso)f0gv;SNlyZk{g-XJX!Qmi1-A_Z&AEdE<6;ZIREm?hjY-&%-OATpXw>3p99+a*OM+Hr~r~KYST?D8xKu#ltOrI^j~wCQko$FC+Bnc+#}FRfOM`oyXfc5(MP<03%Pu%10`@M*hSc|l+hT=;f0bT@a$ixZ<c<5sPn<Ej_h+xX#Ytmhoe^~L+i8b)COT`{~~W_QSY-+N63&}t=*Iqv=#-Vxmu~C@zJ}5%>jO{KFboeM%-SKFkzE);_u)Qb-zGUCkO;{i~<r2?{gzB|K$%zb)FDKs(`Vd{RJWoV=?i;b*GCNP~s(6o5?k8U$*Cr`1VSU4JhC+94)?cGa8JbR1CI$em6BL2Ra7Z`G=-k`{>(GkF-{U6Hx{Jy>*Jxc?ookX}|fNIY;e!Su@fx$EAQMl{Zp_nF@|w<7qcBsno^=r-&eIB3KoItsMN;^cMt_5PPJx@v!Tc+nc%^RE|SYMq*O-@GHC}_0S_4yZ_VWOEyvlwti??;CdMc32Z=3yAokH_sXt=6Ja3SNY5RjjUUaSt9BS{oiBpB2?$C(5`Aau%Ex)fH<9h97^qK+5}D&Gro!h?^LCs75ogGfY!MbU^ix2G=+Y`wQCMjzkX=^Zf(;4^pjHT_&-l8Q5(;%XU0x|TG%XRdfvtHSK7s?8j3?=vBjjYD9tRVl-VGeM_>Y{_m8;)Q_|oY9kr%H~Q;E~4vHpQqwi2wK+{@z{;n;Rm{EW;pPUI+hz?=p&6s}B0f;5CmHHN-aia>|MO0_0hMNu)VJ|4g~+Ru#yt0y8Y*iJU>KFLU5?Y?3P`y_bt6v=UXi;5ZH#8qB#@`OZfP%0X7#pTzbY&mf+PvT0<N`(vj^&=*|io?Vwh~0(8)BWRDtvo>amjw=B$%vA%AK#cQaNyYhVxWn)=Ouxci$-?<S%vJdazn`m7uOmjqKvdF(!9O^Ruq@mPf>^1>VG|#(c-gBir`?}9rAi27ji=7u>NH}lvICgv)5y>Ei(A+SWCxDM4--K{ex~xh=Zwyz}g_;#k^!f`kxAoKm}TomkhA`rs-Ia6G{2Lsa5E@cbgKvweVJhV2t6tZ1yjTmrgL1AepsT7pmk>`@n0-R=EoV1>au(KX|p%j7Tb~dk<BBqCmVRF<&(eK|FzKhfiEViYTE}o~b$B*Rgy*!<pS+(<?!h{KKuFC<r+buehCSJu0T<Pc9R6kaxwe=&%j}FB7SXcREG7A!g_CAGGuCQl-PrEcj1CEa@xr8XQOqi5cGx;wHD@meH$S9h4(Qu_Mr(C#OHS7CZcWAqG<>bVo*v(1@KC!OUP}v;zii3`5P2H$1v@-`PBHC}hYG?}Iz5;SQI27ZfJ}uoMB0zYUqnLMhD2wIZX@NMu263%%NSRE7qz&{j4c%G_8?8=2)xcC}<@ztYXjKiaQ9C=b-BtBQt@5g+k8>5AQ`hFy|!s(R~p$ZK*hVGv`Ejm=r7MKQHK4mi|=X%I!e4qy@w0UesZf^<xTP()0PdQs@}xRpx9v)^5~yu5K8BiQ*ornEWz$Z_^E>e5*m6ANvb3J`wdZdIL(vl{*$80hGujAlq179P<gtxH@Ws;H38Wmpinr7gmJJ7<5S{m|0&A42n{h?k*uF-Vun;xSG(8QMWk;ptPeKyl2`Q@4b+@;H~|6(t`TyAaR^>uDLi|22BLLwM{C&Ow>4mf3YQ5iO%NBDG4CovUb2&Mt}g$a(V1DrW#RMt;an*vTWYQ61GKNEbH^N`xEph<vMl0`x<;RML%8VlQ`18=V6t?i|Fs38ps(Mn8`i$y$m_*0G{DID|Q;qs1X;48Rj_XmF8<&#i|wZ$bY`bF$+(3pM~(QIrtm6s_;cvn(4-e4M7YP*kz5W8}yzY82`l=n1e|2SA^$c&@1EPQTCGO{4x%&P7HBR!*zWtuS@y&4J;UOO_5x&VsX76W*!)GvUU5x<753hX#o14`Sg76^MWZq)9l-5lSARY9OPYXoyVat&lU~u(`Mbj7tLYN8!2U2#4K)yOnMJz(!opa&QHG99KCG!E(MwBIc;9HD6*jwnSBBc+qv#I?R91@%)axr+|vj+9hIEu%)!iv3g$WieIeN5TvwY<-kRfPm}&D1CyK=(!vT58eo$b6BExp!pv)GH1$FHl`xhi?mo>x3qZTd05~iL<1v9nqyT>ak8aXPpy(z^6^X7h+>-D20=#o+U{D$Ff(2&n#-mvll>_1Ym(8?iDExM6EPsN{vTSacvCs@1fV_8mzKdvc^I)R5UgW5?Gm6YZ01+g|3dlZRvPAW0r}KH*VwhtnD?7)9p1{w1@y8KK8jBUgBhS9pMmQmC=Dp58w@fy|QdwL9rK`$1(R;S%)O^rv@s&79i1K3w&`;uWISSR*i`%oUj|7v%-^+DQ_6bY)1UmNWMBo;Fv~uxf3A8a9jc*4D^$&e(IQQW4#q;eQ{LcI?gO1$@;E`7p7Vc|d<3WeCP*^xrATeB-&^>J>Qc_+)Fos)=g-WGDb>mw_P96J%Y;x_#8P#%%`*k{!@j+CIh`j=@`2k8KGEW|Cym0ccnZj6egW8^f*xHsrTMbwz>c{wLz)>+|(SR+cUB-kFt)<5OQ4|ByJh}^^@_Pmi?c<5$P7Lyy9(LQzOAy<gGz0f1pqY(PlE?#IuvwGU${QY2dxmXv@89@E?jV{xq?6F5gAl)lc!8X-93Cf>Foko431r-M3e}!v1=Ki0FbGu|CzGT^l_S%1lVMa<G`|zCw+$(bb7>?7xQ1B@0^RjeV3?VhWrrG}+lVJ?hf)*$X|1G2-%tZ@-8t5UKBbX$Q$O{)Rf(4|BNFQFRtm?R*2_XC@VvlU54+o^x|xJ~fFo-~KO`X_GxG~2R7pra6jd5ArFp5?^nih-XgjD0#U(fhoNGqCNX5aj7v<?XEhd5EN2F^pG-1>&-a^Bf#6WDinRi@;+0=Q0o0q>uc1y_l&+jr)6O0!~F^nFGWr3;qd_f*r88p5jS!KzkUyq;tv}K_KVlY9td%3dU5kv5g4*_4n=?%%;E2x6Q9=%b9_<D86@~BfCcE0f=)NhphT|wfSynGSS?@tBC(?6luuq!XRAbr%3ZWQ=g+qaWE>sG3I1|oP11dDm4c4q_&ZV#I$$s%#H|5M-_0Q`+gdh7+0cX{^>*8Xm4&p+dP6fN5#!D{Q}Vv+>92ErQ?=~Tgw#aS=BdWLohx;29}S5woPJ{ulaceVJee~6wVc<a!ZF#r_~n8t4K7dFynA^G8nGar9BTk7BtGb_uM?WfC~x_<{6+s0HPjdPFOhQ8rFOJ2l0<Rx3UEGtctEn?D8NBZxlfn(56%q<caEMdcu<WEa54H>lDfxNq<w9{kcyAT;et>DsZm?yFv+l(=NL@VtWjcL!zo|5lXTFVEpcu6K@&Ei6az5XpM&SsLS-zT_f1G+WB(SD*wCaSIU|B0jK1OQ6STX8EowAv1IMrO{(&V^~|7!c|>2+y;1&8~J@6W40V3=i}!mrD?+kt|GKvaRv$;M_SsNh38%L03J9uhMMLSBwZ;4Q}B0;rbJIuaSJ*(Gmb87q3wsX}Ch=U0CR85#Uk`J|U8REA&_<CNoSv08$DTh?tCr_L}vmy0c89-vV6dzZzD4QOQepbX24^NxeLQ-y^IhUA9GOb8a5cn5Dq%S_DFy!ZsP@EKX2gy6*I0U0ADn_HIo(hZ+j*v^%gpx?-_NwJt|7klzQ{MVl1N&%S3eBl`yv4s$cs2pVBOyQ{X4h!lg0{uEpNd6w`*O#S3fRS_tn!5-9=lZ-XvA*6&RS0=y$rJ01LMNSk@r?;O6ihwPhIkO7BRrz7N*M?O&9(QIH2}5tYfTtwb1_*?{?l52Q0lASO*1VAk{2>qe$P=&+nfk!rs#4A?sb>u4z|fk<k-CVq*EF?=x14MIrT49tH43H#OhlVz?$>kYZkO`!uZRL*U6dMqRCI9q|5VS9iTq?L;+rCZwx845hazo1UgalhxB(bJYs!v4mU$tbl@`*`#psi1Pfo|bTyO6TuvWF!OiZ(6pDJQfwMK%4NIY`Rk$EOx<Ma{Ql~$XtNqq~jz2oH1y0_gC1>BcUaC>SG;tx%0ba{#NS6&V*A9F%!{KlQ#Ti!s|MZMRfEyoXQ=`*_oY)Cz;yJ7`O*8)*MNN{39f?DhySW^z3UIG5W6|ia+D;5+f^6Lz;BgWklxJikV<R1a~$`+HFkO*@G&*cggC;ctm*q8AIXF{(Rug_QtxQcz-R@$`(JkzKl4a`vIayQScNq`ajkSU%}0Ad=z5~9B-jED+pkztlx;ybvc0G<_+Lmhr~&(ENRTOj#}8)HdTx{L8GL`}d1Ep+4R6Hu<Hk9{YGIq?5zi@gYiiJhuxY+RNT|JG}84c0QFZHXa2JK(M(f@~~Uy{2@wI1@Ut++$5<yX27E7S{&67}ES9Lx5OUYW7JqvZgl4M%dKhz)SmX-@WF0ew`4vDo;ryHz)5}!w|M&An9DVd`yH*a5pxRkj3vV={6-OpW2b|GR}V>D=Z5ZKz>B**DCzkvaJGr+oL>>re;g(lTp)1?;QuDzR11t%FQ?|MB=EoV@_%E!Qk*0tA@<ZAyOEZBr!NAk#sLKkp@x#(`6p|u-fh5)e_fX-h-1GDuc%ZSz^NkC+o;?N?=)+HN8^qrxOevy%J;quXR2z-M+4jERksTVnfi1(&4j_P4wgE$O;&&#d+8)A3K0AWxR8R7mA4B1@3*^%oNHZxGE>N8$_4~rB@}I-%#LtbJlh3*lAyf5tq1ZgqAQ+JN+U!y<8{RTXD@?lo(IU+$Y%}^8_D3H3}+Rkk;ZSBgQZs0U_AbA2;#vBNgbtSm^fqgaIL24HHJ26X~KEC6M+a%)xlyz#`taSI#5gr}-eS5$J=&SoA$5Ep`YP>t};=Ez#w^At0KtBiqJ(tT-CrDgbqR;Cf_4psBXd&k|yctSZLdwZrA3GK{;&v2Ga6cJ+t$)r)nEdVxnLMd<SEuz(r<+&;=NN!7bX>pC1%z{yaKm)e*a_p;^JVnx(-AMzeknq_@U6wY@b#NNF`3CRefJI^Ht2_|)_s1wqj2a~6Pe|axmmCa=j3vgYsxx|12_NbO)*+??Q!r)rE+yW+_^bRw`>3BsxCO*+eFPoyVfe*g~c!(q5cnJW0&qs+#+S0f4W}@5Ogd5fuT!mx5L|)5B&clkVM>R%PHaf?a1aPO*ik5yrPJy~a+fwX@y@5)$__*oqHC_7?2)ebM;Fn%`J!~5e%DAHK&rEPwTM4mkE`&Wu|0S!<+8|c41FJ#mTG7{C@tOW6IJ2lAflbl5G84HlU7Qu9FfRVUY)K!O*1QkU43T6O!R<Z;+IoZWlTij_i9B}iIS>JS(y?1XtI92JQ=^}7|Kd!5wsDb<2rUKTHxTZ86U5stWh<&cJ+20+zS}0?3JF(A!FyaU7C9i{kl;cwVd%$-?ex{;8wo-4eF|bhN7wv<VrPKa^<cca6I?$};;&c3WrcWz=*S3^20<r2PIcW!ItXzPULh#Vss3O^Gd#hM8W#BA!@f!MJ1&(960C^MaM0s}01fvX9GFE1+8a4yd3Z`iO$q9)`&1Cv;%xPl?J7r;Mq&^Qx;HN?90d=7%EBsMmGeK&^Db^Gj<VXg3yKISgk31vL}S@b=EzzI8j(%@77H{e(SDAkaL<dJd*z8IKVE}~cxExndRlK%p^Wye$<}%za}wkt87uLuIYV)TgK)F4JSe*F0)n>e*~}q?0l~ff4z>sB9AN=}MJap0cL<vdz|P^xGAx6pAX7>^?)0U{K^a$Km8#ejNJYJ{xgPX4TBWPF;(3%DLfh4j<A;3ORNKIo>dt&5%3Mn`7PTZ{@pkuk?#T$o)?{6cfaE2Sr8B_PBLc76Yy~xq(Bg`SgCnR6i8bVJq$Y77kkj#uMg84t(z^c<)RUro%yHr5=uBxErTpv~%7)@GRaWhVh%g|n=vGi>w@k2$?@Zg>8^>qBX*?smY#AN5;fJr}rI3NHxOu^T|A>OP5Z_KG@H3$-J^DA%^Eem2P*NL!ka-px5Q_?)mWvA>3-!yP;>^&dlP(u&f9FN$3hf0~Ky!tb)Xlo3(ykGSudeHm&H`#qK#Q6<h4I^q3&18obHMz<E-rLq-6UMZAIB(Cuxy1>lEVxPW*^{nT9#Ex{=idg$vg$F=<L!$>oQ{m2CgS4K&*Zya%D^sWcc4lyfzi#Jsxj5PQL$k-Us|I1=%5R0Tz6z1(!6(6}q9=3jTr^XJcB96?b~EAESX8k@t1-v5yXIyFBj>N4s*FXC)8b$0g5k^MISMa0L(9L$>xy-5VIi{h0UP!AzQv&Kmv<?9Kc$xFqMM<HOWj#jVF(;hFY^(HAPB{37N;CBcLde*xt+IR-b1Vpaeg+94JY<H|l(D8iW1Gdnvri``Jhl}Net=q;@N2-y%Zz$i@zI-#L*W-ik_qHy*ahey*K8PI4hoQV^erOO`*(OaTvAY?|x1jVW?1-Qw)bnzU^-6`Wme{ZQyX{?RB2E(t?p!MLfAOP*<+M|A?#se|<)NdYHX~EtsiE;?v$yn>=T^R+)^+W2VI2(UH$+GR(L9@PwvPLJvo?6v}?1cu@o~l&ajc{v{itnyC5d6iZpciGC749p`HI4!-gKE*X&8#9vJ+})V^)i!EQ|#Y**-*mmcYD{onJ2qZ3z`m&fTtX+O!;?nbkXAp8Vtj!j!02>KP*Qc<jTgJAAciDo!UNQWJFCkg2;LV)vh_+q@i}ZMn@=py$h;p%A5mD5^Fai4N(|N>$k*YR@J>_ON9cskV@#WpF>qC6sC4kh1?-s!86pjzTA*2FT_E3+PRf_cda)GWvz{Jut3{YE+Cf)u+Zu23e)Yf5K6P2(`xjRM%3slQ<89bL@KeUE9#%}C_417@_^fg(gLJZLGj>*+fmq@gLOt5m-Ek(uT2Pz00)4#+BNQG*pJxR4G|RHlM)_^t)Or(DrSyeByswn?g@AF8&V_~+8*JYrFVflbP;Fm>$~>x4d)20f#Wd<;}yxE*v!>mRpA-GrPkKzvLP~D6=B&YlLLZgldJ3uIsCoW4hmi!)RW*%x8<`{Y%tyMvfKqK`|=}M$j<%#F2QF$@lw))w65&G3aDm2C;W0eOwv-FYEeoPOQWrsH6Um;)Mx((6qubs^b`$5t|sBQzflaCF5fn6o|-O*&NNLxiz8SR3Bx?DF>~(#+&%pVh(5tuW9n1RiilY<UlS`1a<}>9WtAH4TFQ#}K8P<`|CB;yfyo>}kh=ry6q%2Png)N62!j^sSK+pS#X1YBniJs>K0%n9mU?_^Xi(`24ZoP|Rl)GVVa0b19~_Q;?|BR8<K@g?0u+AJ=-yHp;4Qu>D(R+)Lj-Y#2)c#P0o9;&(S14P4~(*}MH@&R0M$mFg280Ag20<pMIVnIgpjaeeaF`$*U6EYzC%5dYWmQ^)X<)7t!vDuL=NP8Z02stc?@U8Y!6sVfOk+9IH45Www$$wXQ?Ni(ufgrd-(5oCNss2aKp{vPV^=|?|-9JdXsm@yt5tyGLj|47F>aX!DMA(^7P4Rr+G1K6CDi-6@U7z%N-Z|Y_e{@(<E3SD8?b@M-s>H29t}dAFn<vyH*t)P0)pu+nwzz9TNC>Szsnq(!z?=^NrH8rjf@hd;I6sDNhS@!yln69fl7?N1osGU0a1vl+OEY!^dZVkW)b*#bxh3?2XKI?H)j&oj@vn+4(ZBumg3k_~ZwQItjcWV*e?9qZ<_zxKT!V;y5=8p^i58OxbghOE_taJGq_mQ@@R%=SO!_VUy3MqL)+W!1LQgt-Jha6FNaiI;fl9h>RjH#DranV{j_-TB>OHs_}hF`ui%_#P9Q!!{aVFt3_05rL*Ctu>wuM{$N2%6eX+4zZ3+MxQ@mGI{dbnyE}d0BD+3oPHL~67dXC=Rpwk;greWXU@CGC$HTL^{kB^#Sv0Zx6QB%AX4ZPaMB7onSvAR&ix*o?3x9gbNbrR7*elZYnpr6Q8^acCO1ZLVglSAJjSk5!s$%Q<9j60m>Ksg(VaFzp{eEJ{6xhf(GA*$m>5SS-!N<BA;{uP?O{<NzzMP%)+QR0Rja_zJl&IE?buqZbv9hz6`Gs}oS}lfeHm7gEAs<*aox+Qop^M_C9%Kj+!{mlYy@1+t?Aak}HpXJiR<4Mu81*@sgRj_#nN}iZXjoY`m8`A9*7o*^p9){euH#bGL8u2dUArabBR>8u^`~c?nCO2Z;?QfTpc(+@uH#Ku<M?lc9KNQb@ZmRIi4C$A@T+A@|6@mMycrJzLed3l=GDJmD()>Ya1@u<{!c(JnD61pP);I&8c2A;z$=!r))@SMxB>M^k-hUHKP0O<Eb2_lcCVVp)4^}Z<lmAxALUz*YEq1(aiC^Rbh<2n2dqVg39#<i01e27^O2E;%j=V`UHw|VK`CqtOVD!Jy`PMG)FV-p=*d`af|_5w=lp{%`yAr8L(O7H!pKB>V?0CyP@vGPMEhb)t9tb)v}d@o+K26{ciJ{NO%?xhsdtKsTBm$LTR)Ea8`zGXD?6W^o%{@&`U(JOwha9N@CTo?m4c-~|5c^AgfGd$@ns}L{owmbO+a{3#A|mi5vLF|h7D<s=ZZ@*3Zu|-hXFT#9AF%uo4vc_3BpP#*L*<so6wb@q_R|%h@w1(RQdwwH_sFAh{hCV!E}u=5};B5UU()=)PqAYEIW-&$as>CICm^5WgrF?9R~!kddprpOlA8>w3~O$*|}>!k!s`dgN`TqbRbr{hKf${8e=fC2R7I>je4|7RUF!-;CUB02wX(vAXRSUcaEE;DRVGQHw}&77X+7V#ef5p+|4X*vjW=9*DcPh-mD2UIQN8BIP)W3L^tcJ&X@&G?@m^c*C)BiGFfu?loX8>KJ5{)D~J@P%}{}017l1$H5go^?sH~|xgx$1>*274-=Hcg1Bew^Eo22P-%wctc(U)whIbE1MDVyH@GHc^)KFZk8^Kd=kX}=%oCfwY9cglYS8SKhD_5?)RMIq|Wq^OyDorrnVkB`=na7!kPv+bYOvkN&O|X@q2d5garKVJU3+c{I$&z-RS2b<1j8%QW=6CZDqdl5RaR`?o`A}L8k^LSW)tTnkZ=06bSRW9WrgJ^?(S$5OEZD!Ftf|{_CN+Mu6;|Sb@tpUGw@oYNoxUYrp3PxBSH#{ve5wqP3iXpS5ZxzDTVkJvquz*VQB5Soe+4#lC%)f&a~2#B6jdTwmeEkUs@d^CjSAnX=6C&I!w#Pkl=lT7@`WKsh<T7=)RzB7bN^(9buxfq|D9>Ixqg)NrstuFLAX*4@aqKiAx@K0IkwPUJ}GFC9ke5=4UkJT#0D-j$S*KPP8}IUpt5vCg4;rcqOgjTh~(eTg1F*gFq|Tg7$rGnn;zV*Oq`z?B}~8mQqp?myDtzNcLe-w9pjo;fuJ=34y{ws4c}u_$dhz4e?KWtEK1z6vM}g62@QXm;!?laA0CTx1QE#uplfq2$aN?xXnAFHdccVC5HAEDd??pcA623j1Ssx$zt8L-mj;109M4pe6ae=F%{Pp)u*UBBo#q5TkOys&r?KlfGUM&wlDIp)00xXpjz@>GNR$ZI0hY%<Rlj(F{7Hs@3!ufGLidF#+i&ko<1TY-+>X73Q5P0qjocywzPQ^sr&JOhxdx8f1H*08;p?vU(o5uUkO=!PT{Qro$;s`SyMRg-I#_g@p_`p%Iv2OnY_34mv}=V5&^UX3_3lu<mFQe}vh+4GF=L-Q^~qx~M{u!C565dU!1(k|ieK!3xjJw~l7p4z=0GJ|(Df-$odii0)UzYlt;%ND-$wMCPg<##H^y@U2X<djHI*W|*%j)cYK)JIqOkGVScC9?%&{Rc&S_N`yNn!kr;3Ox7tLEXT}N#^LC%dIDtwi7Gxd5Ym5$rVOut~-(SE|&n&wybB4V#`D7TjLSJ7T7%K>z4jgXHy?e^()DFmby3)6rOJ@Vv^;PR76$m6mK_HhI{;@5*%nXAM1cE;nwsNaVKgYtQbhRj<hu_9R-Xhc`ql3pC*XP;=7uGsI&^0pqH05_?cLiYx><67J3JtJSy!%wyuNL}@Kl>b2rPvXZX%QJX)&54-_^A8;ftr?mNw5S}7d{k7>(UFu~OYr3WAs(p`1fgk6Pb7G0zdSRHofV6lM&M=sqepQa<Sb9~9fi}^9@K!`KK#~j5?UOw@qbNKacbN7s<r6MkMRVGa>mHR8y$3iG-~H4-4~5R@BurNIBfVG{p5m5Q$+V)#lQQhtLUhiT%UFwa;{#r=CPKa1pZg{cdU3b5H6m4^b;VD%KB%3-y%R!om%|4%wj615#FCCpy<Y!E6m<<#<0YKY)Bs6KS6TK#68!3-8F3{djVN94G|O9)MbVLKyS<TQF?xsV>91%t#_1_9?i~=iXz4tTR;9LqS;K#Z7};r0oWb36d^5z_y<sgm<R>ml9170eH;ay0=V@ZlXKBaSM8VZ0J#l1dllEYXOSzQ8n^+ln>+{~)ax;RohPnE@2LsYLuJtTI6{atDh)3wc==E<gcwueftI^n&qaFg?dcqo0gew{35T5?dVZ8P0%YfnOqME5q{1jp{&b|ey&_e#jIy_jCQ#1%B9NI(KnVB0$myg$_l)W^S##tU)H(?ptdsSpq<nZmX?lOGaxu=u(3qyc<Qjx@9R%&sY}nqb6BpkVdzKT?R7|BoDzm@3bO#l9S{6v$Uc~bI*_h$MHfMPz6J7)?Xv<S}1N{>-+ZTde4{79!IV9Txp;K`PBle5^cMTs-O=@(=<9<#Ai0ag0ngN?}yyFB(!nH1Id|`*T&u#??PtVTgT^qYBb#<e^CgK5_t3iP(u|+1DEP8vwbI}(=d{f%$87Z*!L)=ux=4qSH2zrhVb?Ss>x!F=q?@>;ZGOJF2iBqkVTsRaluxjZ+ol3|W1dI;J>=4VS_E$Ls2;irH%@pvjn9-!A{2fp^M(CI>a6%us9}4_YAsS-tL;e^muOH}&wnnCve1=J=hsz<YnhR;3nA2yx1$4?eMlokGr}bnJ!KXAex1HFNLhz|*ApgEqVZHzhe#1mhXsu$PrLwxNc(oDPkTA6YLg|~x-K8KlV!Slk)E45D6?y*L<UgED(6<)^(P=5-V{hq;ezK8;@0BQG=TK0kBQpPcs`}fsa;%p>sE{fBFOjEcYwzu_)W_?nmpEa!#tvfMTEkcd_Ng_N1r@TzcUV}KP7SU2zh3=Ux{J9WFLs2CgOt_q)SyK%mo+CCObCw!^_GiM#qxR#Qsg|TNT?{bsdmDrA!Gp}V7(5c#1;5M2ylVL0!O0lr8k|yrRR?Lo)b+wV2=5nO3nWgn91N%;^ncZeG-@p766rUZW0DZ<@<MKBeS;W`Z#@(sd^H(riMn47u`Qa5^UT+c}VqJ+wiCq{+~~12`Xxaxrx()X~|X_`D<<n!w&DCyhytt9t<!nuR?-}fZ|5I$~DkS!jf6cU(224xJH8R0@N9PS*~A4nBm|2$Vt(*!VIot9HbP<FYrk!xeoQeUWDd*uuNfYuz@M_SMUFlfTY}~Q(rr*wr+pVU4vhn7}n2qPpd|8;G<szI*Fb+V5N#qQ1f`fBvYA^tO>LW`)x)(9iMd_%XylZwE<X@y-!6KKiV&Okb1PBH^u}4*XM%*E*VAAei5#5xz?VGg_knLgde9I!}9gPF*%C(aT4wdrlc>(I{TLPNw~;4`traW!sg9^Z?Ah+=~+^sFrXo&jszi^El3kl@J5Uf#m|KZnl{AzfC@qwAB`X${UV}psjk7}(gGCIu-`K^le*2|EQbtVWejHQ+z&tLhF@lDT&(p)WBK8%tHx>jJ)lV_^HnL+ZCMda=>!3_URKr8Sf3Y2^1*xE8$>yK+2|RFfFF@4f&%&MowYa|!Kih~Ch5u`>B4(QnL}5*VLMdtv@p^IlF}kS+)~)<(9juHy_ke0s!h6{N(ZB4T>}>lpfiU_l8EFS2A0!<F-v87i&<c?{$z62U~ALP^Nph=Y|HIxa;ds3ckK26fOqx!iBu|XP=f;7Db_@w+p_V^B!!IZQG$y}D9EGq&?ade;1Khgll(00fed3@?`5vMJ|!a1W@j0Y50f(r_TMyy-gv3kh~z^;ARq7Qg7LjG0Rsf($)~=fe(Jzs#LK$sCxM%8CE^-7ueyb+X+5^pi~y=Mdmft6l1_exO*n;uHkr~tF$zw{Ljxp1e?@#GB>uV9MA;RO4zl=MG^QYc+PTxz=Fmb!$Oz4;OYYafAh7V?2nYOVp#CN|Niy{oQd8)Y$paA841el~K(v)p#P$wQlcSFt4dJYPO4L-3`l`LtyS<prM&<#&#ts&mXDDWJQE&0IDJD{kHVBpYWs46@vVTl=f^-F{ErMH3#`6<k<8{FN_KbiGUo_)4!;3A_LhO>eiToC(?(~oQDpVRw1R1v$iXHB#V1g)kmOL48SK!c2ZIX;#IU%<(1{3|2T8c$9u5u^{X(?RB%>){JD5_HE2>IF_f~&QteT$I??Wjpb7gxbhOf}CPX|%Vwd~+zs@f5Y&lf+_xY<CtcL1s<PN)tzRf5cJU@ow&R1sO-Suz6~BR{85MD+)akc*2POXt_^SQrf6vrV0o5#yJ)_pjFVwjdaj}9pD^}ef+50^DK!oIYxNWjJ?_dTDF@BtG9OTP@ua@%~t2ej58Q}n_$-1Pr?B{?(jSD4c{^&afTb;-;y8_F_C#&Xn6t#f5^f5ShR?~92MvziGzz})ki4AH-MVsiJOb1jLp}<4OZ>X)&IG5U+kz=2KAV##sdSN%*ID@YDZyA`qbUJKg7I4QND?I5CmCtW^Nu@dZzlzSEBi?6AG-Gg5{Gy2^o<}3&-}eS8-1<7~oD>j~yNh)*NQ6Ue^e7ffB%v4WM7TqaGr!*onGu>UPhA1E1d>);J4W-HR7;3d?lYoK5Ejg1!7ghyZS`TptPe<;PX|%GxJ9vqL1d5}8V#^wnkzcZE_vvmtB{1JozY6HAHjpIP5hXw4#K6m(trh?zmzi4_2w-S9$a%2#M2&qA68v_na!dw8}$5{Ea$urdhnvau>7SOS*!g!kG+8EPYwXgSF);5;vkaV7?#_(S7kdyOd&4WMK6>qUbiW>!2dWbh!s+9$qON%!)fgkC0rC2k4}HijDG)qdQ`r~gaqU{Rb;0_wzPlIeiUVrCOD!Be2oQ`8^)nR5P{#$R8=c@SE;R6i+AT<E)nhamAC`Oa7nj*u!@S`_E2UEef3gGuYKI?Bi~vY21>qk2C01c-p}=~NH=f2oZq4a`k%;%#O_?C$0r4z$}m7RtT?87<ajKO`631g|zWBcK8o^C9tie&y}-?pAI9SuQ8c{D<hr`RM1NTmZM5kdpnaO1xgttV3YkKKHYs!x)g^=cA0$Np!I$B+!CPK4wS-NO3OdLJj)~MrQ7f%C?rs4q!h^H2s$vs+h}JI0p#$|AtFYEr3}9pKo|_p=1#9B>2!YN;AhPWd~!O{*q`vQOC|gEb>zi=@r|_t`<v`DI3ZbYGkSALK`2ELT5PUl!qafPQb^+^^eF~OKdifD+QRYg>qt%@^a2e-J3A|PaSA2UpUo-=BN4spjNhLiWKu3y?%p8O<7qQ(mv%B#b<x4i4#QrO7Y|l&~X6DeKn_G{i?Q!A`UXjHDaH~;FlP6X5+2$SiqjDq2UyvhE8)3X}BfS^>RHCT%+<vbC%0JwDB|Uja%6n=O>c`&@A#S6z{r0y8bU-!YI6^iwo1Knf99}MpiilQf63cRm4UtB6A<g5N#n$1TnPMiWv8@GR2AN9m4x#$hR5)*%yJ#q|icfaG#B{=3Xj10Hfh-R&N}FSlz2GWG6Sx>iLYIww(E?lt5L%Z032{>eaZOPP1%M<-;$CIeX<$OtOkt&%z)inDI1mgG=;}83GEydK4bm_=RFo(46kbqRSHb1KPpWy$>eN#TR#}U^npOxf?oSS)#S=u)(A%`q%_`luUwuzbrGqEvk0078uu%1WPr-RE4qMasqzLJPHLrL34`S3>XMnIP_yo8<PK>G;sN^kcN;#?KqiA48e72dCL)Eaz`H^>~Qjht4fe}jba9TrA_@GM`c^V+T)fvvjg*xQs0H@P&lNG1~p?}dRs`7A@jZdwzxh>GU3GQ{aHGzmM6e!F$wkn?b6spNHUDLqi0)ctQ~1X!!<Mfyy!$t9+^;ZCAc6L<x~|<M*V!R>&;J?6*-JAFSP7sAIa{__n}`HZ63{Hnn4+Pa(pw)ujG8MVlXbmcW|che()Nc*rhb^@K%bI12MmG(}M8#ic*ofE@2l94_1ULHtNDnjT1O_i~7u_n3OOYpR0pRK^>lnh_NS!pD`2|XP-s$A(<QWhl&*$^`h?|pZQ|#_a`78fE`b@gAG{ebY=A)H0i=2P!HmXKRI#h6(|zxh9BIx8|h_+q)Jjkr=V{}Io7Mk6MNNE5etE1pkGOh+Vj?e(VimUVxLXecfQddwm_sNdVJp)cl->3(d;`$R(W0?z(?8qt#NdVRCt(YNX))r<XY@xthmryUwLk~BvsRg%Ph*`F^;<pjLoqOY;Qzzq}U+PM9aNIZ~(DgBBVC1oQYHRiV5p-s2tDYD_yL>^CE(G;eUM==M7m<5MAtnZ()p(rbP4QTogc;3_VhA(Qx!&y%t$erUk7>X+qWjqA(3>o#I*y+}v#?$Ago(=MqAz8+Z>&DEg@yl6V>|M4A>-##(la!Nvp?+0%hYP*yOW+!ar$7$RLjmxUs4)R^%6>?7$aF<A8M7?P&WbC|Z5R#e;o`HiMdMu@So9%?PC&%%RDnj<K=E8xGw(?V1~ZP;r*h%JJPpS#^3twYwVyD)NVquaGn<smM$e-Shne1j3XsOIf}0$C`#Glxp4O)ICvT|OiO!c?l33m8-ZtAw6KDfQvDS3ydLcUM-SO}%AoLin#SZL%VZ;K9d6D}ILeV~H@^L3a&wHz*27HNG#;#-jQeZ3Cr^%{*tdZ%<Yc_zVf~j_WY;uATxF+p`PjhTmBacZgcG$4&Vg;muG%7W*{*8Y&NylRKy|V(^3O>5R;qC%I5Ntsc}E=W=jq2puRL*>)>|eB^2Y*BZ~7J)9v$efC;{>kq8wvaxiei|U|nTEKRUx=f1yL|FkEhl&AvbVvfeoI`<12-(h%pNW@|3Vv&E88Z&%4ab_;Wfv#G4achy1Tw?0I;l>Xe5786l?U(;J4vB3#rOg?`c+CrXTBV%-pKZ}x{_;-t+Mcyi0FAW#;>rNF{te>+dAV8VOZgP?OoE_O6-BzMbhZ)xtT&RV7lb|N66ejR-1a?*KxKzCxD)L9xZR8{Y(DGV?vwx*$^sIzNATEgPbsln!$e(!&vxpcm59l((mvdb;72{jz@%mRcDUFiE<Llhi~0=vR~2`5|}zf*aF}z55>Sp*&kW?PSci*NG;j;uy##Ku+_cQnpxJ>*Xm4oW*?wd3$Q<tra`{<z4(*${!7D8Sz~`gG)=RsN=(XH`Pr($yI8ms8lhRv(x&d;@Tvs!^A2`C&^4Dtsyo+tca-K9;o^+vuBe383`Nz%DZN)NWS)&g^;f$QBJz2Gp%lbmnSDxW@NdvE`L|-7Mr8RvZd6IfjAY~dmmbStDL0ujr=h`BGM0hp;;%Qbi^ON<2vnQBF9G!wpSweb+p$PC4qvZ04r%!;fm(hq4PuP}m=x!s63Xg<wqvAZ7a=Y94psag#(=D5wG(Q99#>#(6vgR?Yn!=elm2eNe3v~3bPLN3K+rmb*l~7ghBvL1BDg^kom&)b8gg0)P8xU(5SOP{Cy8&QqUgArC3uj#KM#*+C1D*60nuZBvxia$E!iie<ZCjhI!5jwHSU=bwvi(D6X`0uQ9(sp09q&p#0=|i6e<=#5`Owx{ns;JttbMw@+LGPpYUnmn@_&))&$-BQ98K&gz!`o?b*}KOJQ}mOXH>gNI^!*S#ZGpH>WqoRW$Wly*YykBCqk`dn7*0d=j}N;Sz{-1t9{3P;9X~cq?=ZFnCj1Mxw)A=+Bf|U|lt9b4KROlkY6H`%_y`73lahVH$882=+hott~-R)h9?pf+?mI0Hz4Uc=h2ORR4!2_zdm$t1LZ~z1u9~*aOxA4KJmo2bCbKkp9ZZg$Ge2h{`_j3V`;is(*9Fn2Gq0X|*_q_7)02YRS#V9akDn-&YF+%ei%XmjmE%LZ`5NU<MEHMfjo$qA%RHFwmG7=P9BRZrrX95UaORQSBY8a>^mRe<?=af>#|Z$!%byD3gaMIvRl#Bwhvs2tsS)OQ1Pge56`K{&|X*Q))?`#1vWbKv`*^!3uT)0YZXe`ZeP3jsy#W{J6^|a-l}2MLWwFVvWB#&ox21cMwbTXZ+t}s6Bp9{?N>wa!@^P==I=ZceryVm_bG&DM3xphU!03CJ3#CAYAR6*hSP_9XlT6p;yh(tP#+HGnp8`iJ%diZ`{e^I_(948zo@RAJwNdQ}0NVSm8-?{;d|lYrMNRk@$U<+(B@JkbNo2i1VJ~HR`%GpX6lshR1?>TGj53xcHg8lyOOXZO4%9G-U^5T*IEb@3s5@V2JU$OvE-ua(9N+^K!;H8q#+lE+=u26)Sq}gH)sXE=*&GgU9^DoDl|53K$ExvTY&k=&Xw6Lj}m(6Lf1Bjm4y3E#9`4(0>w{sC^oQO%R<t<3-_&;J_qH*N@u_G-)}QaoNt*g1S5;ILp6SVAcl?V@`%kIq)59x8g!=F;xUkN~1w+uM;d?f(XAJBPyV4$c1_s@WiKt^mzCzGEWYCE+hb94(R~%LRi*e(M1-+1D1D}monCF=Z=^hV{f<fXq~*6Ekc&_GfiP5_DB`ZnAI7oiu>nu32DcR>h|NXcmGj(lhY-!xV*a{<m(fD6gSX20`If0cpBdcEn^XH$@6_Jos!FS1auA1N*P_VL$V}FvX@FRP>Lb55c-*n9)=f;9PyW_GzK8-QJH|g@5sofjJ|e84Cdw^di89=SB+p>l`2yAYftABr=y`+wL&R7UhJ`re}A@juoY-ZEvX?(3#m^x@k<2O_+3Kzg>c>A9woIoTSYP3=BoV}pcH@s42RS_Kl+)zW8m+6F0t<c2ABd8?6#R9J3F~=$)!EV8ZU(44NIN|FWVSys!L@1HWb}!g;D<K$l1VWtv;2I<0*I}Py=Uhip70=w`gQPk}Y38$gU|o%8v2A4YtAwk-&~LO*~TrX+$(N?jjP7sNUhaC6u}?d?Jb)^x53}b6?)LYZs1&6wy7~Z>x^-9~gRE>F?jk2}TRql6nmL18r=Zo)P~<+>Pb<jB?UBY5#?I$Xu;uBWE^B^LS8k`I8gTf?>jL0(%mxei}=02rj{W(?MTQ2+gk8MsP?&gb{5=XYxl{z4umTPWVR29ffWh<gRAL0_c!Zbc`54k0;~dFSDkRn<lFFZJH%x56(B3gvBJswVkYLx5;D!o@BebLF$;IUdnz|aiUV78&<Af9g(`1xeox2LSINrXN?W8+`#pK!1xS*B3_@b2A6G8+;SKmD4PUo;Mf5CTXHu0ho!c2gzKi%hC|pjDnI4-q6cwIJ{!hJFM1iHfs_*JgfAYRWPl=R6!44EEmdujlB@n+eNKkcn9<Q(EGLUFy{_ZI4yxP9P(EZ8XA$^(V$t1Wztkb6DG}p~F)%=gpN6j^;1EeP)Tt+79@42xKbwavB#P$&V8<mUG>`W6fH9|2bvQe+6#usxnIhEh(OX=Nfq`B+wkq=T1WO*gd&UeFABclb{3?)BCBk~8dUm9%(sroY01juAFd22sQ!Z$Dai4jokpOcr5S3;SGY1Ih@%AK`Ec^R@51<X1h-Funzgl)T-(avr*(pAz<(@Bs6kTH0dyRY_Wt4e9`+i9V;1n6zr>oltpC&6lGV7MJ(jvocJ!cE7>tvl{OoPMEreH?fY}V7ifnNnl0CMjKFGPo}QCEr_BLs{Ehnxt0UQQ_0%TeK<IXGZia#$!tC2jD|;n;bx7gKPvA#Le5nW|@%HdW8zM#zI~&TW%=<cIhKI6W~;EQU3Er@xgxiEKg1B%L41ZG@e+Ee9_4mQ6nP0dOVk?E!E?i(g;aJhxwDeUQQgJ<83BxW0BXR{aFZAQ0P;hMquQqN7rPd_yTKY*8crx{5&AbcPd;KW~<5orqH&#J^m5P9#PM6%{|u6pb_H1Vis5HnXNMpDI8WcrfRj9IofHD_<uEqf$-I$GrlSE{}gLfTClsM)07(+Ns>Jfqm21+tjL}fp94T)6IU&r=|=wrD8vtE4nGo1ZgfKNE&sR>pqHVOpIhg%X?^^69Q8`QZPN~JzQfTrRM?3*)RzAg_#am2nVU?YAOVdV@^Y(a?pe=9T~pLHRVAyE5)k+AYFGRH^6b{W!#SNOr^pxDP#p%l)H0)ic$4W`^M~3e8bE=tq;&9X+TW<sOw|VA};fBfHIycg}hoz06!l_a=r;y?-hCfvp}2{G4C0zgb2<~?UX!RWoYhLWvlLwUM#^r9{|)!=6Tv%5L1uYQdOiNoeI0Tc2NgbB0m#$%vhx+xW5D!9b~{TYBCSzH}=1P%se5dcQwNVAi-=EIE#NC#Pq`<6y>4+gmpd7jd(fGiUogF<#KKcu4M(p3kd6{8Y?3Xd;z9zI8Qy*9yEVA!JjE$r?a5o;UG`BsboZ%n<w7H)+6XNUl0>{YJg;~LPIdq=>aIfb;(&GnGE*QQ=KFoFz<qo>A9SM$Yr{271{_(4y_u+v=iFxXndAgL7bgt03-GSl~45hfaSnpNtH9!jI&FYb|9m*Ymd#n4Un$gb|*1sqYjklncL_?Z_f0QAtqYNm*+Y;u&N}R%+l>kMP1{_&@j0oAM7kE=^z$+j~J@i`~PISs@}pDQAAR9>gM;YLBN_8LeZC(FM?TcVs_M||AGnRi(iI4=8Fl^=bYe54_5>Wc2KUqSDD|``^2gIoq07;Pan!mN&3MfWiTbPJg~vX3zXmmXTX1DZVm`wiZG3FxpzuOmt3H-UtfbtpzpV31+bK$%{@X}2C_@rP#Rso@<G|tNAJl<z2;FQki6>v#>ao!1ilu}22zo`@L3vp*0k5H_wck|3Vrs3W6=3R8gVc+L%wIs2mSCp`{%M7{rt&C&53|42|1ICE|1Yz_j$!BI>(#(N%!01$8U18n4uL03Z1Xxa)@_KE#K4Dkue}csU4g#r3(9b>OFMDCwm|^zx05eqS8a`G3m2#5J9|lD>5MOMH}^a|Kw=9=1<L8^s{Ui;17@4{MnPQ&V9Q<O6dHy@0-DFZptXWqFk=zggP5CzOe`@gZSCD$E&&3xTH#lVt7J{Jogfy<0l!U5dSV_{A5k!Y&scc_bP#GoF<2&*vL3;P3UfLR9she`0QV|p>tUO&(amk^hM>x6^e(kNjA3MKB<jtQ|Qwor#^tfObI{8tC0+vm?!Rp^opg`j(+uQk+a;ox=kE?A3PsM{>=Tr@%1qCqr%1<#+!<2Zno-qQg`1$D_IG;&v@(uLA~;G?<D;e42-}rnm;!3dH@laNt+wDK7!7J0OF+t0FM|4<~R&Ua-QUx|NaAh#y4u&UYqguS%U)xd!|@>9ZWT92O(;+($N!=9P!Cvz$T_OtHvtb@y#&9xsThRC_(zT2*;}TBjU0DCja}ha?^)0K!0%FezZc{kb95qSj_>2-unZmu7l3b1so^x&%}#|*88A10JS=<zukp?ZO%UEum4S7NQrsl(F<-R8{m{9ctl`x=aK_!i08$H(I7q7v?MY%{R0Ms!?C6tSH{dCaPBUzy`m*5GX92%n#<e}$RWWm(lZmxJZ{UAu65ncv<j|ZdO>UBAIl;=^&c;3J~WRV#@7Or+<9d*C#1xtq){!u5Pr<fTjktIZTeKToL&A=u_@;vCM*1=<Ef?qR@e>krfzw7g#VZrPIU!K#C|E{dHxG&_oZ0?>yh&TS&uzU&U*A@N{iE0LZT5PbmZVUH4vHfyJg29Y)wdGl`}yR^U>H#zW}=?a<f2EV-H=5Nq~$~(en?Ln<XA@m<4gDlnhM`CBiBW)ArbS@XhnJvzRqg<m&SqmdF%w<aO$LZL5Yp5iMlrEkRou1+Bv5s=Rcb8JL;XKZtX42(N8XYcW(^K1mQs+~D5+Zt;5q_1y+rh4)h!MKIUvU_$yPUFht$umFni!hqoF#bvmA4CfBZqhGv2mayH4)G$D~r3rI6J%(s3hlVLC-?<U<!qx_dq{OJnYuxzHcW^UqREr}F;t*=gpw}O(li&TT+&fw9iF<j2wj=pLa#2P7<NO*C8Qi3^D0sw4L#PIMj?@jobkzg#b`-XO-eaN90*5JNZR8tYf8yGFX>oQL)mMPlW}*kS8I`8n@Cx{qG8VsNAAclsj;%P2%9wIqACq_j(=@NZqEPAZufb-sPM%Vr2V9F|s*`|&1A{s&I9u>3NI5m2lo{Et0SQn+xT}1mG%%ah9Dv=|PK7|~F1e`w5eO)9WDR5tRwK7@wnPJxtS}r_T`hf%f9uil%$LJN<}oZCUDm}E)SJMES8e1;P7)-d+5RqXU3Bw9Ur<xtwehc5S>l}>bSW<kEOyXm6gY^M>wm3y?U<+^T?c$Op*oVofkMg0aV0@3ka8mc>I9agjhvP{C(*jC(3gv{LnRi>7B>D+uYy^rZ!FLVP2rzF<>!D=YdH!5=L!R<&z_c!AF`s2V(ANzovDeCHXQeH_*;sQS@2!T3p!)djhzBzS-~a`*RdbBHHSHbOXX1*zXtK-0BL3yxy^X16zOimGvoqrk6C;GM@HU^Y70LXd8RDEV3M|e#Y6I<iG_`|sF2Ox-)9!e69YI&klKUiq9VR$<SEkM60t@F<rPGL&N+`sLxP9ql~-qUS46_2Fu^HSr!FXGaSJSq!*?DT{S?EcO?^yG@!j$P<ZGVBspVly)b|VS5U*sA0hbzwY%q5W+o%R0gf|DWJy7JJBu1eV^#A)Y9taqT)PbkSO1w&}6GWCI`^hhn@&Q8rI+D|6h}<C)OLLlTtgAupwaJ@GCYia|1Knbu)geMphkB#6?)9y4Fu&Gff4Yl>3%cyo4@;XX&AfrNi{yL6JkOder1z_#z<k%5!ReoF!M_{&-kW%+a=~fF!36xfL!?<O1OT1lOYI&5`lR1cf^fDQyZ5EsKoS<QmhC9x9bX&%5<7P}b4~9-*wwFudi>k|LZxL089DwU(+HNL^W95q<ID~RY9|hUZ$;=BnapV>q!xv5YD(3PIJN0k7C13?6Un}34jnj0))aaZfGV?d;s}y2#cHRE01kg5AAM)nNJ~U4<AG5kHmqzbp^}5=5XX0p#n#2T?GQM?V~qr<u4~@G=!o;V9-k;1%a=9Upl`a5_f*}Z2*mh5{GoKhTiiF4o<FH|-p*+i=|t1kA5wjZIlxYz>JE?tF}()HK)Y8H?;2N7slFiTZ5pNU`7Yw&Zr~v}HHgwXTsak|!FK_L+Yx!ic5ss1v~YI>8oqG0fJ`uMLvd;e1_jLyDaOn{vi$)DsNQGi@(h#(U6KMAI%3oEvM!Ug-4}}<4=DTNX(CW#WtC-tYO-Jk*i}b<wYoS4=4un8yk~{X%l-wsG6*hule7Sw4^X%y8Pm^svdlXGwnvT!sYp!18&bmO4+7~KMsn5wO2lUZJq+`>uEr|XvbmX%YN=X~)<k<t46P}{6b9}`8ioX@TB^_^WuuE8ujqe(^T$*+lVhfGHIJ0z^w8#QqXS1(QtEGQSTm)5=ZjE`w2HvUV&vrWWO$!Fgifb$2I;E*p$v;&km><%NlULRK^`r@*(Db)HjHVxZrQtO#0eTG<wiPo8+|qZEtV0g%}Zy1-!^_l)$C@pps$KKbtt_U*Udbs3AWRTg*M*UP$3~zSF(unzImZEL%DUYJ(bUZ-8H1!%s=+2$Mf*?eiI>~pptv<%|{EE7XgVHd0^S%{s<2z6*awCQWJIWi|44NT9R=<<LZV3%A1OK?BiDwZz0Cl(bA$a>t9hT-|fWv*lxH|Z$jLu9sxf5QgHi_qfsRhe8{8RQ>hs*_jCouiYHxBV%w6u7i%f0%51cbIFmOSYb~t|@8=+u%AD=DiHTc>4Yfa@)ZVz@nUM%{z`hzkQ3{84?QS~vb>6Pz{fA={&C3TvzPU)Fc_{#=Z%p&51_dX7-pgMJBOhaA*;l8_6w47dQdPcfk@xvL`5X&fA6*)~N9aV|G-a?AO%UZR62VTK>U1SqgSoL%E<a^+*^*kF8YyC|PFO0lOyki055TEl$`N!v;RaoVoni9HT*=A=#(FiW3e4ftB&(E}vz{e)K?@~QxvKb;!%x2i*|^d^HIDTG6PqC|FWXY!b*Y$Bprkgf^|z5Ow2DTTHErUug*7oRb_pX0buRueU^FTNy{+RUbYkz!+HKz=Jq&wHRCz_n)*#l-Ks^6(Y`Ea{qds_y{S-H;Cltku9ZZY@kK#!X8%aLPQ465|o!THoaCQq}JJiT67TT-Mo*^it^W4}X0Z1gnj?@19#UV1%u*|_AW9%b_Vx@~@ju=s*{MAsg)`^m5qwZq%%dpiSqb;!0)Q>m(hIIc~s3HGTQlIo5iW;QFs=ilKs|Gh{z8l@xZjsyJ%Ey_Mv*VD;d}8M_yM(LZYv3qj1>+4Hl4|9M4bPX7I2QD<MjixpaODPet-=7z=YH{GFl?8P;AlFe^2i6yB%-h@ugBuj*p7Z8YqshE-GDYkFunQ21IwAmg&p5Tc6mOMMwRUZrKzs+#z}ZpF{eTA5xaoF-UYX6m`xG8MzqYUU_hdwLz9E(wIa0TvMp#xeuyyGy{oti!x@crV!@QGH%BCc-Itg`X?XcZpD`WOfQXuKO&DsYf4w#@V+vdj?(-O=-vU=ieM<Q}W+PW%5|u<8QFGg=JS-X#cj;vA4-o1#(8BA&pmIVGAH7x`E*`>Zj!n~+VcHz7r+9*6t;0p<bcXOq>b>_1b9FLe_m&>iNKhz{VW#M3%kdMR4?HvrU{aU57%dQ4*MSfrOP@mJg&X_C1JM+T#UKbnkP-YBL}Zu7>Wf^32t0@SFp9u0I}%Gd)_LQqir@pmAp6#hBxN6r{66%Do~$I7%gJ2j<yTOg-xsY-v}ifu4%xg#ErYx6*Ewqg;zF-$XOTuHTy}+@OpwLT=tiuYq1kn(GO#-#2)2c|vTyYudvQy0%?|cG1Xk4tLSRN79+u$q$hrxFo870rYUS)ZyNisPhO~i+%gV<Z=KWcR$@~N#f~154ki}}FSVI=Cm1_@AFx$I8i+(2MaI5n*D5fCVIvx)Ewxy-WG(&5~iu#zK4pg0XOH~#}9lKpg45Hb@5#vghVr5(ggqC5@dteYSOKsspn>0S!TI;;j5REWY@!=*H4%fYF!`>3LtaZUcL-0HZkRg|`U3lou?DmfUX7<Wo-GBYhW<~t5V4B)?RW^I~hs{qWU7eVX7$Qa^=o~V^m&6&=O??y*PQ*_7&}fcNYuKOg`4|sEvnQ>6U#Hs1g3Z$!owS@h$EZ0#B*DJ{tZXVJmT<KEM)yt$s#V6gZXpbPFv%*(k5F}S??(J%j!X#vb=zOG3T{?)?$HAMq5RhuJXVQtCF(z(j3KFs(qRj)pH+8obc`1(*oDrP*t<0XWm~p8J?=VGe|sGBdy<<{d9oH=XXE3p%Ug`03Trc?P%eKm0<_ez>T~yrpv72P9n&E(Q*)Phz>}nZo}R7T-QjAMmQfC`cw#m;e5WAAyUlU5TXv9w@gF`7nfskh^^RwSYp&6(uv=S$HfJEz&b;lM^I~Op;IdW=Bf6SrnK#ikLDzQhh;^%<&zo3Nzp1&swTZ4ZSjz&xqVr)PwfWzY1OO($I;gjnGz)I}OXVbCB~NiK)oO`MTDbWF_qBR^LSAw8siEl>#vW(okUHw{BmRlt+I`+>hjn{~+7HFI;30W7X`3)QyUz?fqf%Lc!pV34M)ip|wRrSk_!)JL==Sxzuu@TBbxPk$WnulDnGEo#voYb%j=^(K5Jy-F&3&^iahRfJG)AGrE@~2>cP?#KJ?VOevp35p)<J0J$0+Z~(W)HIT8rht93kk8g?y~Mv9Ok)a+;Ul)k!9I<p{PbGnEi@|1bIH+izJ|hmX$xJU+x7**BHD;y&2I9K|Z*UatWDax}6~p+qL$R?r~bIdoIp*FqEJBJd3{%&T#}X&M&Tf{C^i2^)Pq^&^69NO0>4hs&`qnx`x9P07{pq5#c^A=jPLwf4=i+nPU_$`|)Z7kM6fQb!FFP%7P}8V%pYV;&%M{V{ULI^=}ROIK9N#gHxo4yLHW5ByywppbGLC>?Bna&XH@!2f@DFKv4vkN~kCOKq<i0eIq&tuqGP)Q&OW`mZtIsH?h-G9rjp&_F^GKo;ctYIA&)ocnS+7AK^pB15JhAuA*Y8uEYZkq`I-OAKBiaTMVFXM7v#>_9dJ?iWX;B)*kG=~4TCjtmZr70UBIrfLlL9&<B-C<~NJy#Jg4CL0Z6zH(Hf>!#~J#WgoX6>A1zySpWa;;YsUL{nCPiRRrXKcD{YUjz~ujNVMP*ytDUiAy`f&QS~%&{K-@0M5_D#7YJRtoG@c-|<@=z|YUKe--CM&?3VmLirfj&k)z|XxS;c*#3i5Xz3RuBQH5F5k*iWx@(Xzwi4ky8ViCQD4X?CGtRlC{URPksM0~!xzTdn?jp@TN`TDp`;-mWA06mOIleM0z*nz|0l6|%2+oc|YYSmfByxvvD;f61jDOIkg|tSS!Te~)(&b^uWtQJ30&KU~n5M#4E$tMP;Fkc<L&}%C(N3q9gdhtMAYp#DI`^;zWJ{5TG)2tQj$Icf)s%V}QZ%rVhz*j<*HU|`q8J}(BIPIun!b<r-YSW9Wg8Xjdpz8wj+hE)AP^CggN#D~MXIS2KcK@^K6WY9n5>SC03;M^OyYCEV|y~H?Bg7J*Dk1LAK;Fu`fsE+tZ-j5`d(}Lt}mhlO%o}!qoxVbxld?RcK|>o>dmAmKrvT6Ftyl8g(ka?D@dcd;Jk|a2u=ThB?Pfnl(yw9gC+lo%2){VJX?!k3E?b;7_0i^>aEX;=Av<4<#R^{qaoDwwRXYvXVNoQRzoZ_hS7^^FjDhxym^1{@#0@Q&AaUb?)d*p>K~ULd?>~mfnk_Kb>*!nH1-ns%Ek^c+>$wU>~SyjV8ZVZVYQVAT3a!ZSqd-sk@8QHh7ZqJVo=aZHO(H-i@nnaAEwFhajR{LgI9mR<6rNnfLKhsOR*&4SA(?EKqhGjj&j`%*v{0(#Vg2<NRifSLTgvP2+Ap)rFPHO@+R~J;QduB2!6Xlm0!#-vIq4AClLPDm^eOp0{T*QDXHM;w)4>O4tESf%J8W+PmYe8MhwH7F+?(pb<drIGe=+;?69Gs_O-zt`cptl+ssvz;TX+X``CICGxy-q;`It<!U<KQeA#5iLuWw-u2>e3(e=LlX5NH5Ud~%@X_PT%M^};J?oHKbXcTX;d3nexSJz-12cvpD39Jr}26@aKpAniq`R9oTD6cy(i!jy3<7&>J3K`n=)_Cw<#_u?39nAO*96HXv4IRgf=x{cKdMQNAoP!1$JpfEdRt_~GFbDCpen20XfvG%?g?@n>!7l0uv=IF|*C3MT>-w7^n9MpaGfm_DC5*%1Nj5JubNRvxZ~h>CmV+*Km&_LFmYh891g@^ng5_bANLiWE6+8f?Y3+8hw{_CF3OGnaI$6HhCL+yBM8i2QO<c*3Lhn#1<H2Mo5Vj=BI<S_$Y7mkx7id74@4zI!m2%7Xdtic?1gG5}P>}Zf$ABLGF~yKB|9??DPh_I_j`WX$C&g2sDw#vI0GqSj8^uqYK?v)-kHD+qY5@cG!wxiTe<Mxdb<AW_jp4(Vew+R{N8>%BOQ*j8VPwI`xy=KRu3v08MNvE~Nc}o1joOkxK!=@tQ&SYawr_P+*>m%iPcwH`|142Tri5zDxb*RzW)O!*i+~~DiYO*nLV%QD{Incc<D1wLz6L5NH-3m40>_>BF_+v`QuLFR6a&pM6t!<>{p;?nW>rWOwCc4OX=WH_&~}G?R<yq`57i3??I<!TN+pW<*-j3ZjQE0i6>+oPBj`>FqhSDxfY8X*Kt)igf;Og90VX{0y|@=Gj~Uv#x;KoYFEa$VNAqnkv5&iFAFwo-Ss?M(!^xv+D%zt~#omvQ+u(|uosO)_ezrpkvPuSP$HC=eI6E4)$YqSJ7hHZQeP90jG2ANC4f@>k5(aA9Ng|{mSs|Zjt`s3v($uw8tmN{@rE!y}rQd3$7DCEE#>>WlWbq;eQlwPXH9^OSsnZmYvO{2CDUqpj&1N^`0daNgtC-{*jr+Rk{EPB|H#Mw4qKZNHqds&ep8=<TrocTDF9rU(8VU@928j4Mq)C_AXfy*p<|9IP^@U_+PX>GXa?UWUtw{MAkhz%4nPZ!U7K$}vN;fODW0je+7j3|dR<ZlJjQ&mW_^EJA84MZ5f%-DE5SxR;LweeeI4%2~FD}@ICsB5sFYo#i!?ZL4iB#jJ4%YZeWn>I7-W6AU(axsXlrybzQ-N_d5POnlhIJMVQ@%T%RFpEBh8S_OvJikyZB*$kW|TN6+56Iz7Y&nv=bo!YLzmDsy!=+3>e<Q2;x3ZHx$nVKG8QEUB%~gp=@K~BOmwTR+T9d>_8z<7Xw|q+$g?tygz(o1Toj+Zc^2niC>z_brfnSE4~?b7zmCjTN-?GYm?sUx`Ip&`u*jE0`DfighyA#${^*ku-!gU}&D3xLat0bU&~t|N!2%v7;o0Y^g$dUbyi;~0Mb=`OH6hSJvdjYrp@i?7(p-XZ?SAO3`O4vGxPisUjRVmv$4Rpsh*c0&0+anK!MnDX`33bDiZ42`G2b;BGisK65VD0~_V~5F4w*6HK;=dT?f(Q;e5IbYFse66RiVdC2353o6!sw%u~h<AH25Y0qLL5?9j0<DE@9$K6u2C06kgm+7YQJUt0VtOq;;LQbuw=}+@K#`#}a%<x9IZyZw#PMXEI@DP~Yf<^Rc7NlpSR|9o1`YF3W*@ESEIeIa<`t9qCXCFws<3pYR_3xwyjJX_Heo>4f~;*wpTX5slJKqWn3r=iueZLp~D9IEu?S5@kQCz@E{U(TPXKPXs7M&N0A$3Od!~gDmMI1BUQD`%46=zvqn0X0Dwl_l+F*5tMtN);Q(}7@l${qu?8@nu9z2(7>&*!J8<$GiUyoCK9OoY*wbD<ZDJc>>l10i(iBxiws*V&mL!%nCS2y(insUFnIa47yPKE5YkpxMrDLSNs^71@h!mHzr+Zlvr71~4nO!~+3V*|JrE?6#m3{Di%%acy@EXUd@M+FIS;cDD3>9LPFc@R(q@2QntO9P5E74N>D41v>suj4+mz8YpwOe8@EkhV;r>c31J3R^2Xb~Tv-XHsZTNuHQ^pOgkMTkoGrlT|opv816Wl#P%M}b8&R0U<pBDB6{!}wR?|THGu<<{yRQcm2Ea*o6FI41TCKtgT@4`%ZU9dSRXn3Q3jXQ(t;MdtcY>@bkp}443YA&em8(+s>IX5E)fNI{NXyEcWYkt3Bd*a0+Fb7RKr)zAZ^oT=w>>+jCkq#iVF+pkV7O9&3r2GLoI0*5S-tkG}i4o6CW@NofGIam93R#8t4p;T45s_=nT18yH(hz$Huf$^&vjDmzu)2r)(0)RR$neG!2q5`SMZ%#r{c?o-x)-VUM$pGwvfc@SDox;x8Xw5Kknow@v6(dm7&yq~hU6psG6{f~qJdF6N67TW#Lsn^0u&N(_5j9C+%-G(ri)=ZZC{?C5Q~~)os)C-{7vR8oGOg1W@^bG7M_>u==8;R`$J3;rc8(;oJdhIQ$oifIzz}T0i}DVrL_6-0Y}s7iw!pOc-!0HYcW$vzhU7IjU9U?Z|3<(z1r*K&>LzUBD?$FMJ-Les(Lj0IGHC@v8AFY@xA`04=uDu3(wH8FSdJ(&fzLaqw#$4l8)&{Wu=v*p>#xWNKK@BThsj-(pmGzVypfP(r*bx;&rtSwQOY@&hW_KFJsW!_VqWW4oM4q_HsW}G>oqcjN_#-G)pFXQ^hBVFGJJ^vm^}2Ir@M%+e2Pr(q<KZB6|CvGT09>(X)awZO7*<qHL9!s(yrz(9%n1W)pZNiynT%jPIh>A%|Z!gcYjx_^>5*(U3(P|AjYlfB;9EG~v@Rd$*!LcdE3*lX|)?^|QJ#wD{e^9}BCoC&vZ9>i_=RzUp;2*-&X`xcO!xa9}S_2<594BCk#+1(R3ew*0{(vdx&0*2aPPcc@^S<ukxo_p0_x)fTy$^t@p1(kK%NjS=}6?O%+2npQOoNJo8uFUq1G{|#AML#qb35^ru2yF+9Aky~c;SI>oSp`5!Yr5)X9A}*<g%`ZtoUL@qFa!JUpPvRY%<(5scysa^2ZgPOPl`@Y`efw+X*}H-h>;+k*x)Y6U3jZU43+ntVtrdXh*>@pBR?yI>5xnIXibIqS)q%xjm2B(Nku5ARRF2r_BGHI`RK5QCl2{<1x4{|LLRwH8owBlx{ob!Ir8l(#L7eLR-3&A26st}Ih+RHgo+BRXLAV8UI0fC`j7_7WdlAyb=oi0oBk&FM=9_W9H|<y^$n2<YbRS?;K;$|I*do?;gog1R!V@x$fcS}5EmY+Dxf{ri;Z?h9Nx={A{INt*;R|G{YGNA&8Zl}nLILm)#^OU+5A39d=TjoipL1O6iO()UmHa1FCd`V^_fjDPV0-P^nrC?Vvvx5)ex77?xe7)Fp+$Mj)@Sd{J-=wqVB+p!$Lt&SQQ_Kr!+o~FV4bWj=S~~4kw}Wb!AMv**03HtUA)>nBBa3DH4p>9yvl8zOYKNx8PEZn2(ui@a8<3oxxu0P?2H`03+`)*6ubhwu8nRCU&TJV3wny1;mxCgQkw&+HSiaLn|)Aen6O>;^$LT%d1i#yqhgEWP)y9rN9%Oto-}64k`wbM%+`@l;c_ZZY(|sFS+1h#Kw4*@H_vK0#S0>^1dm_R(IW8;yLG43YZsH4+)8rMe3G4%HTH9JugVpP1`~2FqcDcO-JPjvPN8ew!5;4gMU!=BlQ1Quw>WnaZTRVi$PAcikbx2u@PGk((%seP?w91vSlfXznR3a{6(I<@`_TMNl~A|4(vXT6GBj4ncsTL0N}0QWC13%iIqD{XJ>pnzu;9cwOa&Zsz{ZqyE2O!?#@68wL{cAZ#@sVmH@<u>GjiYP*zpiBt4!|~Cqnt<3IAk2=sc4|KZwiqKV;#%680Iul^lo3*+34OL)6AT9-Soeigq;$IqIo#FNI*q`Iq^Bp~-^%rBjHE;0{c6$tlM$_Y$-27FgK*<i#oK*8l|B8nq4wVB-Btq$~LOB9-XH5ebE_O!49EwjCa$grTv|5aFI7x1T#kovQt~3jUjLer4=}iytaua2F(YkcK{59wpYtjn}tvCvS_^D1k$%vp+Q%TL8Bf;_<U_NFI$Opj7-I4TX$oE?t34gL@E@p3ZcyVNks^x#P<WRZc359tCacFM76=VnQ0)=G#`Mx)iGq0HWrOA9$S|vqP4PduoXrl-}5H9YC}0yHY`j(-?kbhMSrtX%V>@yq5|m>tX)<AHg3EJL%w2(iW3(pfQS}akw!i6@048&NF<03cpvzHwi|pii~P}dLa|P^0kp7NCNNNO+GuYJxp+M>}G`x<<9(7yCdyr-4$>DBaUALV9*JG|6m6@9^ikrel327VSZqoWiIZ}MO*1XwIz~@&laJV-Qz?%Q`*qfAU(_+t`|K6uZ>yoBF8|THF~mst&MJB?mRKpwT&$CD1}aX8O+B$Fap?Ivyn=M9*wV{s}^4W0g{$9N%u{4=e!?7zajeqQWP~_jp$}Lvh;M#Dq=gxs=WpI7}2g@w}wD7Q}+~QG_4!AD}cX-&;r0hzJ{ZvJFc&RQq)ySJ&v?u;?}~55poii7QXku(kQprEC~`JgWe1sh%~Oi?i_d^)*%#uq(uBgm+H5%>CWTV+haJ_2?h0hS2(OxY{5w82Z(|JI^eq|2v?M}@^{&1V+(_Zhymg;-W3u=(*e49L>4&!k*E#aRkhx;Rn+ESk+k?{h_`C2X%r;Q4>mAfL|~w}SJb#ZUZPpqy}2d(d($Qv3c~;YOaH3`S^-W0T>({ZAa(zSj&YiG*Mn+>E)y~AZ`njuB&u8+zDMgG9x=K`qw$T&i21e8=ac^YSebg46qAY-9{58fi<?^06H82>!*NOd%^xT#zyr(!imEIn5>q3XRTemydvdjWJ6RB8F+0IPu<qts+!)mq#}S6z3y_Cv7xx6iRmL<!l$iPiiSEng(rirCWkCCr+!}-6#GS>hN|M7=piT(Xxe^9qFb%^WOZvekB}w1LuDjfYG7ylP$(&Rkfdm7(G#bPaLPi+w?Tolf<3LJ#*qnw|<A#ql4mWIXz<|98tA4aP3th0y`q5{ka#}cNY%R@y^cnI-QtAIH=h^t7%|+;P+@&RtSltIeG-5;b3Q_gAiv@#BW09y5d75E{pQVkJp=X?iD+3e8vgmly@q3SsrGM=QJ@YfZ8Krm2uhIEI>Q1k1W5M^0^Oc_ifmL@=QJ{O2?FStK6dY364gNFmX=KU|rTu17SqBFbxuo??uKygMzPPfU8qK7D(Hs)3&g~eG&RPiFPaefuEeR95NrO${fu<T76+8oSIG}&-QhYTfg|wz1!dgR%LMY@WPi^LxdtB5^Q=(}hnl9;YX2!hr$Eu@1W72Pdu-Q755)%!Gri6hr5RIncQ~29;*=LPC<-W!3DHndh0glp9e>;7}dUNj<#-^d(KZ?^<@|m8z@VW4rt-=SXsWp4<uTJ+FK)mVGx^_VwotL|~di8hFIzGU%GheaF<et%1R==*^g$%;U`o*k>9(~X05iaQlS-f+}%1AZ-r|)R=H&c6F*EL;yv2sl~FMlXhIjLcp(+>F7upqcslGp|N1_VK~gyt%#>7x}95dragTf(!SQwkydhgCx9{@y*0ES%EaR!O6blFpAY%1WWzSK0bh6iq&0z6O)^PguE|$V4_1KCVf>3G9O+swS^e!nRbekH%W(d@sPp&!F(@fR7o-7zxKYEixm%IOEAQag>ZP)L?G`5ytv2QS8rz-$(P0<{j0nPDiia*sgyj2CU|YY-oXOU^l<swC2!Vhrw?N*^EqMb=pgwd{KOziFK@js9hpTYa$OTX}5$YlTOg^Qmy!NLfAq;_o5W8T1ronI-SOJI-U2inUogc;}n6btAtSa!&(mu2AAoYgPK=Hq!AGc7x~WRBj7HQKI*L2Iv{Q$5fS;#)X(2v5MI~ynLO;+Q-!RX?5Vef2m^___g43W<K-fAuV=RE@@W#1OERKNbZ82NhNd=f*ys+oF)Y-zcu?1)FCWjn>>_|C<8wVD_X#D<$ct^)T4&90&G5_V^R-hP^xla+IR$jnD`3Nt(eD^U@cWmQkD8HcY?Tp)h7DVV4k+AU#hP1GT1sbpYU!K)DwMR^_f%HvGJ187(IIu`RDQHkMr!MPPud6VL+aJq>fcX2fHu-er#BVyv)Y%_R_Oj3eT}m=rP2DEKdZG*<wm4-&bRc<H?5@J-o9wyMd>xtueF^*_qNc^cmMa?yPQy+B_ca#l<?J!=pzWLv>6Nk(7m@>#FAcNU{pLZ8VAS4XXCR`p>Rh=Gf?&Ak$XboT!(s9vF{fpv?7uqeJIqPk;&(R1Ui7U=Lzi(kOcz=+EfQDHecaD$iL-zgz=42NC?N;waQs5n#y8PyO+)gWhNB)+<};-D>V^kng!ChJts{PHnwnwI>a(nriHM_)8Rfk4)jMTojXFBAt`Sfr&GwX=U3X&>y!_U;yd{mFnBYaKS+A8HF`5e=oh0o`m<4MM|(Xox+9}D3$Q$EsaOGq_bOmPj&lBl@;?TYBCNF7xiteo0HZ(v92}Dgq~Ta75Q$}JAZvbm5&UY5z3*Wns+l=UgoyLRrSA7cKos{z{qvs#-&F?GlUf)gi_w?V3}%!xjc*OdDjk8E(f{gmf#>W&7MFPjEBJ$HXhYP0{NyE4ue&zG6l9|`NDTyq?JKcs-nG(-*(fY@u(60dOS+qE6j9(QXA5O#aB9n2)rl97WDYttu=x7Bu`?P7HIcywvrkF>#HL*+>@QMQK_L78tJLd5?5*;jAfZ<9oN)iI!JRYV@8pws>W2WM!?U7b3<7&F+nG{kq$brm93gS?`CljjLQIx7_q(LGw@|SFle7vW`c_NK>!hiAIYdH_ZNq0<Hye$O=M1klc&F@Af_^k>sOpIvvZuuYGdx9_zATbAXoawBj}5t;6SgX9WZ`Oxq1)Z^%9zNN#OF;EwS)BZL%c|DK+kBKb1*<0c7!=B0RW88LlkMvzl}q{FnK%72!|b0Nn*WPY9D|BIX~xu=@D0I(ImS?SScgXs3d~38n)G&8uEhuRz|Whzo8cG5GNc1Xs)ur10Q6AqZypeXEg)|^3^uT(_Mn@2wKOQ50>-sSYP%|UG}lYmQfXLJ)qIU<KAzf0{2a6<ixJZzCm!xF@=_hSLiseF1S9KxD+-xRW~MNKnTfF5nBD2hM6e>Nfc<+HierdiYwy^g-mIbB}s4Eh<wb|g;q$WWljA1mXU?HCRHyp(LJ;U$hW%JH7-f$ZEU5`|0_Hu{t!-G9b^^6s$qe$Kyn0nWU_%s4yoyIY>TIiuDt4yL+9L@{bm;vZ~Ydv^^#y83ew#2u1Po)Gp0yIMF<Jl@T5g>ONv5&kqLIC+65qr391-?PrMsqf0^C)<h&0`<rOLSNDL|X%J;)BAMNRc$P`oEUdy20!xH4EA4C#lX+zw_^Y*^{G~DqBKrB-&<)g1hKbgi}Q$qmNg5amv=En?`0k^OW((svdU|bs$I~37=Eg7~(90(23#D|a8-c?dI*iJc(7=00h=%i7CoYUrR<!o7=W)}4U-nh3q&f<(QTB9<RXLSj+YX}M4v1bM0?HI*bJBg^ma-hN(Ex&NHcRl5)TofF&m^(~UE5j(h#+rY^FlXbY$2g=V;4RbUnhrs}SSLAW#@(n1)AX#M8AFSvF)~wh=p-&9R4(pyVl21H^WJh|IfqUZ$<#0{-2Oz?jtI%6YoKl&Cg`5GsnP}V>K<T9MP39NwPa8pFo(Zpfw54a+gxu3h^rABA2qp^Ck}sJ{K-btfP(NbpdN7A#lI3c!+x6X_G*ZIMN_rU07;hVGg%R{Q!x%Q-tt|e3kGL9hm3mqdqN&7bUA2IKMI`Gi>L*~t&X=J)MBH=leY_Y=%FeS8GHdAz@`R>6+jQ%8H-i<<rzMo*D*hZw1ozL#>|CP55bu{7-}S1;9C~jIWk!EOH9KO7uyc#Q^XkMOnFQT0(fF9OPFsM{vFSSP6K58GU3j1d8+d}SR)yIQUK>bSn?FrTtT)JaGHj|%Ch@_CY4~=ssw_ls!Lzh@i$+v$sFn!=g6nEgKA;2SoMl224%XnD7$ZFzi2-(7h$aUhV~&x+l%UV5Vp)$0-qBv<r9i_y+ycSVhMZ{&Yxd$u(uFtH6zM9?_&YVXjU}8Gx;G1cEfJikz);Fzd5J|Mom-b+~38zlA@eo#R|K<0ZPR*t?tfa@i#RpU`A341tF3uC*tUn6=#BS9AxW6wV%+bUO*MXOIJf_pDAIMQ<%4t3snlj#WE*wG+$ndA=?NoCb!4$pBz5{(k!Xg1;~QOS9<tM5Jg<j%ywMQQ{%jrQJ}Pl4>Jn_u;OqNO6t72kUzz&xaGOeAaqto;3NMyU9u`S2!k#Z(1tJ~3K6(5C^C3G@{4&!%{4|<F5uGGpGiCjNL9Wv6~lj^A=(TuRf4@L>%09NC5E$`a^%qIMAJ<#AHW6EPw@pnWKg?mhNE>}Qvo?9-meX+ZVQx<%?6x?086F~iTN76hitC6$&h3f6@=}!Y^k9Ec)@nTx1~JOGtqK@8%brKd-`<wR8sjV2$Lz40>#d|#qfMcS<an4T4x2tlS&q&kb<J#ZobgnwHFz-rnNyIiun5x3u&=L9e0WPJYS}YcZ#UYM{qWrq`1A$y@9B~3E1zDwzRj^MGPZalH`#%z^8x;E`ZAV8xH@hxFB}RvVp^>sN|Q?VFEJoThI$saK#WSIFrf{SW?hN2w+W>du4Epr<4*2rH!dOr01~`wU93;U}R>WZ}vec9a;9{hzC?3_eGcH+%RQhOZn2{bVOm4KnK;o3Nx23NpW5v6vd~bz6*mSz~Eba2tiKq!~!{&%KJ%e{?tI;IQ<vUfCUBt<SAkwrGfzGk{Ye~w^ZpVw~|`aij;ZU@t7WsFNM)tKTJ^@0p{%DqSNeP>4vhvcwl>rL{%<wLuDOD{*ANN?c4?wfH-x?lAP`DjGp!ut8AwL=|b{gJoVJQ7+ry}rWC4n3SWmbLYmLroo%WZ9Fj_W+sFLEITv7Ig++UaHcKD5nZh-(cw;QFUoRa;SH$+|<`0e&*5oGn7_?7F`VPD?^ije!TajSul;}mFN7jQW){s5oV2nd?FBI%i6@>o$C2^9IP}|mrBZZQBgMiu$`h}C*r?PH?^XcEcpsKIB+Ul42k1!)GzhW+@W_#D|qvk;<SQj;^4J$t59QizJh+s}Ev%eWO%2PdgkIXie<Z*mP9y>lOmIQvS{F{+REKtQTKH<CX!;fvYB)>W7s#%0rQV>kVg5U{)mXrumdT=Zega$NzKw<&h9lq1~60>1;^^mig+mt#-$Pbh(X^C?!iQf((f(<c<bM8BeGcswDu{xrELF%$|qPqFOVFDmI>^rFwueIxQdkXIm$g3IF)n3}=(H+{({@|*D2E>OHGjZzSA$58>@kCNs<vbX>NF$gG6b_0ZQz4g$l<ZC_Tc*7BQh@*R<OG5q#GTh$VuUWsV;9~eDoYn^k39?IN%r=C{dA%T-pbok(*m+hY0XbC(O{?UxnhgV?N%DSY2>QPo6x>0pZ-kz%<@u6pV{pR>gsc!*Jn}quWOldP4qWwGZxWcR%Pk7!z9lDYv6(=@IC>He&(+X7u1wdT?o_pe~H}0j>-CjL{}{ym&Ra1O#@*3cpBae`);swJ$B=xQmQ+V`1$Ni<a+1A#KJJ8s0)bZiPPlNaLTtxh5Dh|4LTyNZ9*aw6_C+sl<B};nxQhnqow!t<rVb%E$0mA+6f}mG5KqbQaPwUZ=lbMrMw@Ns27H~f4``j<&R3=3!5)^P!B*Vgie4|T)O`ueWe};ng8}=p}o=D7Cuaz`WAFg)nj@|rANV6k$focM&<xtgv|%l!0S90RXtd@Vi_ldt_bMEs}xeZ!DZLJuftMFZlOi5;QxqIaCz-td{Vo5dGMtgm*h1j1U5rZ^JC;qP#SHyMl*!aa@nC(Z!gMMdAFH?sO&9|b*>*0>N6z*On5>jz0q8%QJ}XItUsynyaeZf&3&W1gD}lqp-+`^{1d!m>|C9+(|07EMkf7ly43I5wV6w5QX`g~V9fv&mt=|j)o8=?;J7Z=_HX9<w>0QVM=25?N?%vtUL%OXi#|obw|j<D8c5DG44HwVFBznhOKBLP6MgIJLWbY;QLf)A3Sb`&G<A2uL|CQ0OrdbJ#Q>gp5@3mX0u3w-Y|+n_lpWkrl}S|+=%Y!=TH)LK_3y%4YfXF%8{3@)p3zE{oYTCDdg?K3nsSQhnM{PClk{<Z=(0E%F?J8X9Z%TSN5ualQskZ~C(#+BNTLajyhm*}YS5C`%K>@)7Z0jwk#E6+oD8}AUV~41(ZT;XOOIT&;XtA`a*=Xjg3E;vQE$SVE2JC-=oEK)CL}cw2S_j}58fd2OOUl5r=NrzvD{lCy&=pO!HsbA0`6&gPm4{-O2>4$f`_UO@Z<rZS5$@Luu7wv%18OS4J?T|DvI2js~_ms5&pju5m@$&K;_ld=Z?5S`KfeZtAU+3+foG<OgK4&DwEz)1YJh1T6j99`j3a`j(2l;j^@G=4+t7p#rPu%K|py6xI&W@C5=~B9pfM#3t+g2a0J<1AjrjZVh-^DJ%PaFNl--FF}wGkkw^9!bpC0y337E601X4ze+mSXO9e;^%@>GLP>orY_$x4c)a>$gg-Cy?Y#QB4HQbO%Z6t2OReHcf7)MzB2LT#PQ)~IDshfG^|1Q$f3@~Mu#mUYk7UArViJ@Xa!A!$}h30Po^LqiJg+o)9us!Fy(U!cVp$~h}eImQ7H3jjBIW_wBeMDcDS9KY+`=O1fpMa7_LRe)(3_vbM1_|deXvakC)K|ccWdiXYp~sD80y9Te{>b?xADTUsktAD<V;m8c_A>PVImoWkU>Ql3Y)yxfXK;P{ih6HWLt6wyS0C8p4{0aFb0>-<L?J`y9tyLKj+-$>ng`1S4?%a$hCqWZklX=y$gd|rf}(Hs*p9-fzvobg8Jm4B8+L=wf8b^hE13pFz+cqOURgHZgCnL3Y)F|WmanAYZdO~!p_q&@qnti^AB%45C=cP2yj7ncNa6*{pvBSv*|={EXANb%th^k%m({q+D{}iD>N*ZxXa?Aro!82&oF{3GTB8dO)sesr_#X-U9Gk?hW|brWT-97R7t*HSx^%|kjm$_R3*ceHkfe+Yhb(d^EDZ8I@$K($PQXt)@FeyuR}ygWNH#1VKl9e{uUJ7y2DHaPK=&Lvl!~hHxT|@`%k!IFJXS$9o%Wde#v%(Y23KaRtT8+EGy9-vCV^39$<eY@th|SGSB10Lm6jGJo2A8I+=Lp$$<T>{Bn&yh%;!b5nt-v$x^=BYf5@xs*K>C99_FZ|J{gD<)id;lzvJoYFgl8Gt60Khl*}G4jhtqP1UZLsM70%(3lhc(j!>5HRS6M|%JxIAtke<6&Z(5Ox0kY;(J4ET?Hf!gOMbQxmPy4B*$OPLQ`t9&NWS3?U274<y}bzcxaBV{*?V+h@n0PMppdQTf^fR#HL#g6cqM}?k90r}t&o~{X-I)GM#*H-5iE<us$)5E?c{;ls@o7~)#jq`F=66s9I`n8KO?XXR^k*Xe+`C1obXm0kw(l#gK>2@JSM`p$cMz^pzWMaa}s5-r=UW<rfy%uIE~Y_P~vS(>$kS)gr(y}wL*i06#44tfXkl%Ln1l40$AB&UabQp{`IF(9$Q3aYC9sw;F=h}?g`1L|3K7*&1qJpVM@WAmvdS??-%u=+oa{aKR+Lng35RX6qfWk1(93U@ST?g>d9sG$OtH?jfvU$uy4qU!dc4+EfhS3LCo>TksTBx>OO}z!%LN7pXE2b<&fP8p^B;_gGYI@Nf_F1Pw|LFx!s(Q{kBF{F__%MR`RHIDEKgsM`mx^%H-q<Gd%NVq)IcGN2N*HS?AgVQXf@xPLjc%o|$t|?X~<3)5Ehb^#=$c{?~xo%ETuYZ(8^#5Xj@6!=v;~ypO_w{^;DMyVbQu1%YB;77~J>4fcB8GG2o)3nmG0OK>65l&~Y(JSd$yjW;gw$KB@HBNlz;MxY`Ua1qH9@EVR~{d+bF3Qa`)oOTLxP>r0D4)q{aehG3joJHwb4H*s|BCD2`csYyCq%>_<%ECX6m6vOg^v9!DaK5o?wj<}t|E!jmm&F|ufUF*Kf*PU_cp%nFTH;6dv(A9bcLo)2Ytw_$tTuNlWN@4NM}vbg6>XR{J4`L*Co(|nPF2u++>B)qeuC6~9z-@WkMW$A<nMkZAF!7vbnGs7@v{g#!;MGhLzaA;=;3Dnx~mRK&<DIaD<ALZ)aCa|zvAw!J9j-=VRvta+_^OGKOtXM$4O%dLe9Nc1FZmsl0k}qG}~D!4NGCXl@Nmcze?t<ABx+V?BeQhKb|Sh&4V|<SaljjnG!+(jvLWJb@@~lwzETF;afT})FsULh}eqWHodzkpzGQ-4i%w5bc{1tFwmRq67)#rL#>^c{R0-b&Q5(?tTlTP0=-=sy*Y%&hinaGxpC8EgIA=5sg@cot-X>7E6p`}4iC3b(G07j0f5d&#+0{Be<>M1I6_I5iV$mh`t=6yIPiRueqoyg2Tk|-Ehl-8@efse_eT@lPy_AMlt&FQTeVFMrK<YuQUDa4e$b)eSv(<B_LE(N{5di_Yy*(dlF?%#3s)l`K#yZ_Y{v(9Hsm<b5fzGcKmrXoH$#24TC14X+i|rWN!fUTZ8FUJ#Z6``ew+!yXcR_sx(67k9#^tZ!r+-j?a%@T9$W>^Z84+>8KwRYpr1!j;&a3lx6?bvE8fkEnn0RxJyn(cYH)EleLzuKlK<+qxB_gy$}G&q6BYdPgpwXC0Ne~sGD>-IN`vu8NF1P{w>e7?3)3{oju?-42^YqUtKrM5+qVFAE%8&;ThWWi@gHqOBf8=%4Nl<PKmm4YY9P}g+d`X=@nD8t;_U;iB`Ot+j89@U1dSqXi~+r<A4MLrK$JVr1ZPqUi|m>;?Xd?@gz0wsh08qNbb#$iu@tEL_bU4^Dd!Mrp7WZlEyhf&y-+t8&=Dt%sK&O$+#T94@i@#sX(cEvV1-J;;2@gRnRe+-jjOE=fWt*Vt23!klk6yL!*1r9aC@1$HoS{~JY1O*jV=8<sd@acg1~LrJvJq_cJKOO!w+${70$j@^=T`hWA!B;iX6G%FEkN*$=c%U&D%j!LRpyowpY(5;QgN*o?1Upc1bu879nEZ_|^3kz-4mOq!pzjkAXg0H(n60#Ssq*>rpwwLohl3l$jn!T>460Srv3<3{8`^hIvr2YJ>WKHFfD8^gAZ7^1xM|?r@<m1P8W_d0rP*l3I5Q_`)y@gwJwcdC(}Q3_@ANY+)9f&0f$a4MpnMlCFm<?EVf9`}ZhD$w2K&JWGYbK-E3DEcyiMCl6GB&3ZqqG0p{GOqcAo13|8z!(txqztl=~_gfs)+LcKfMxN~|(Y%B=tFp2D$9L=j_kIggKr}n)j_J00xhG8A47)@?E)%TB+B`{DMH-bUU5hVaaYV?_2h%a&oH9pWuaGUzjFp~EV`D5p?FcAx84Id`MB<j#Emu+pA6pJt(R;wb1iLv}zUtI^1YlbDiBQOf$*&{<Ncr+`TUrLN^roN!i=CA&_yww=1q4!%Uf0nc#~@VPfxZ%d)KnI-Ed}JNV#H!&36*Ai<U;3Ekh_spJg<X1UR;D09LJNML4(5@V~boKVV4&|a9RM&(7^7wd75>u{t)OSl)@PkhLrXF0Kg~rTL%CTBGi&R4FiUGkvSZNKNeY)3eV$!MQMj0V6LD&h`UP$7_n2G>98pt`)C+}lr(U3ruql@{Uza%9&f6_O4J7F?a~-n9%w1a9&l-dW2B`-mRu9ESwo*p-75Q{eeX)r6E%Mp1P}3E;vOO{R{aqq+>t9&WWxkM{k%{>)oN_^Wn06EDkiT5&EQx8;+{|NI~bfZlbO0MI=jTb&1aOhC;_hCSwz-p9WdDz@Uz(29=njj#w~S4n7%=mNM!0ORsKFjmDriH466s^hErEze}OhDP_0g|Q-wpkbhRT`T<RDU2G&R@voSkf7fDpep*C_fY0O`WQs)KD@;=3Vrx2_xW3d{u53efsTcqU%>kXCLh<p3Bih7M39)-h-1DP7!VPrK>mMSyS@aYkS_yuA3lI?eu`yA4v2e;mXZB|Y{04<n4dt#rXbTH8F{n9f58I$GoQEjo#k+CE9WAbviY1Iz^7vCEJ(KwhGYvsh4JRKb{?iD9dUvWbRRk^bw9#v;Bx8jLyMJ#O;(jf3Ond>mQx3QraV%ED=o#Qm*CCxm_2wzoRK`9&fp0-68_ZhUiHx7t#kN+YInmGAr>Wx@j(SI5DrwZ`R?}1q_<lP9*5*4r?|9AsY4h`Mf8@v6L!2I5w%KLxcF%5*y<l~prac+-_TnN;BP&fQsCu)K}??ZrY;SEM}{<6zfvvvm@_(;v5Q8(SPxgL7cEt;Ik`#mk7sqv%7|F6D}&Uf}|XYx&PSa|^335!s7hiO~uwG}Q|Ol%R0()8D+$GVZ>@iv4ZJnw8#2ZG=dQihnrqGt4GYAP0aSmTlBd=ONnJ2XjpPn<Gu5e<o*;EQ=$LP<;Xyz8w^tx3+;i!ZmH7WV(2alKAS41!47&2Fl)Ut`tb0dX>9KP`PW>A86Xij||deGAf!%$dcXmc?b?3QWMm0X3f%4@GEP52{r;CZc1sO;o@_cd>|e2DDzcu8O@5|1nLk6_YQkujL~DEG*!<I@zYIbA#+$5w(PX64pdutq9Ivg$f#y>l&=48@|Ma@R-6L8()dqG@I0WAUPw%3$B2Ncn~Q?&>9;(IGG+hOu^vE12`6`GYRwTzA13u5RcKc#tec&|N5F`{C|uE4<(C}=vV_^5ebjVLwi>`Q!uua!HGhJ;5Y`1HYAE*Pa!FIHW8Ark3Wwx3Wjr8S)HTYo{TxeQEac@vr<NKsWBl-T;OjM*={O_4I8z5EBDlsB+$86#vvX-x9+PD9DuyJnZF4}#krVZoH=R#(rkMP4nev84&gwvS}_p%D9H9FKzv3tgmKOD_j`TRmlFo36WbKtZO!RAi5dT9VHn54%);vKmX#=|r2?uH>Pou(AFwhg&Ef-#rkJ-}1tmE;e%`8WVSecxc+<5ezETQ)Lbt+42^${Z6>E{G=V;xK=Lb(hDU1kN;CIQxq+C3Aqs^ff{LU11j1(uY3KKGyC6&g7WsppT&ux3`Q^Y@pXBoA7pgDM9Xj@gOr*vLPfHp8v9ZSNiGvRNZX^2DnLfMtfZmd?EX$|ZMtL?2^zbMXaxGXqxtzrW6pE<3Dcl%5#ivx3W=BeR_O@CAtZVfnQsU`CTz8u{s-tVvzN$He07b7T?q{qUCPm;5^pW=-Rt^LKDADEH2BzJ4jOtZvDeEEFr1iR=FUahhKwLx=Fb`7o}4iK>=pYaa*ILMpbM@{)2hDfj|D!)h>sv+Exk2ZcE6^lM1uO4^3lDW{`Fm~}+d|Ru7o4p7j9iz3Jjr{_!5J>=}_`llAh)HIj6Z!i`Q@X(s@oEswWwcw!HnP$$8ai@gRiU7pod6IwLPIc<X8d605S%Iq=qTHr>JNDV^7IV5QNZnqN5Uif4xg)FYb}S#muY~U`!G)zDh!f`4p$4x*~6h2Kax6fyQP6d>S7<w{iYx~a2KEDL<$gq!NKlWI6PbgV5js?qE@oyJeonN^T>7u^eDH8zo)drlGHmE6D$z~A<~b)7_Pq&!3TMlsnYC4T|v^Dl{ChB#fmEFOXTUzb4pV|l9XZD-k%6<UO-=(xKM-20_orqHV791WumnNe6taTv3ye41#~(mv>7d+6GTf(>%)W<c_apEgOBp<busMDIyvdW_jB?j(-qxg*+*0_RHbvnsvElN1d=pSs5~c&WN$stacCq*5L>Y>EEtXO0!px<g<&R2Oyb=9A2y{4vz=7{;@UYN?tP9s{HisHw0Av8+k!Mhm}Rxaj^2kLyQEA}6IdhA=`eLBEg*N#pj~_ia{=&GuXeJK_(I`SYnAexBe<MHWSQ_WjY3+6Ntjub8JkaBa~CGbB;AbeuQYtwY{svC#wQD6yeU{R2)d(cy2qNdA)d7Q1j+msj(0Smuj9uFC??6?s3~S(6=cIGNz5qkqbVkb-g6q6-h$$nSfVaw0@7?+x1Djwj88TCwF)@ajGnI)_9-RgAuusp3(<$9o%&#JAa#+#;EX71$-8imY!sV7u|?ime+}OA2N_+)77a9n=RD6(Kz3{mO?G6!dklA0bJC<}4Ys19$YZe9RX}MpddF+7gJVTr@r%Oy79Spw2scvoaA3z;V66T1W%8X;d7?CQ+UVrWP;>~=FF#ttgE2pakKs9jBl{YoqNH*`W$o7Z=iO$JUm*E9NL*Z!h**I3**|{jS5T#S)A#M756UCXpqPavI$KK^lM0N3cj`lTi$89_D0I?Uk*J*|dEOh~6AZ=%$&PfLMDP~B4Y|N_&|PY}PR;raOSLG2>&h<OUtr6F$~KYcxuZUyrXbRpTIvqapE;r;UWqJrdFkq+-}=E9#JLQ4sz#JYwd`&YZ7M=nxEnQ@3Z*`>dkYy7gJywKcHpBf*8?qppkTYl@hoE#fiPEM|FB~W?;d6t0KhH|Shq7#d<abeV$gDd8czopZ8Kw{&IszC#ze*8Ah2*LNdCLjpp7<D5~_|~bY9!`wG(eF7egn^#c-uVON?}ek&db*I*nZ=*a%=A@Q-3$#)7Hq!AgoXcd+f3k1P8)tJu>pAenx*b@hf=&*A?3N{~+a3M=`f`o~%ew4r6ctHV3<C*n1`Gx+UEYUIgFB&ZhxwhOC@J+#TdblVjs&I;3&sGOn+#MSLPT_qFcG}`T5fE$TFx;9xqro%{2vDG6Pj3Ru<?OaW<*aB|g(Q>bn7iPF(YKtHm?xbguy;FhB2w#K%vcDx*2K`hlh=dP8Ib}S%iiR#O8ef9Z1b$$a2acM&0s0quqfPfdkMz$QGAa%XEflI|+vHdk7E{SLnkK)NytKocc6Eh8wcf_G_GJ^(KLuQJdF?YMICG!VYciDR$lQQ33&scRfj`8T^M6T$ua#v_Pn%g2CwDZP1TfiEC%HjDM%<hj4GHBc$H3H@lLyk|>9{pbYBf{TG?#aD$*)0aHXaZvP+3>&{@9V_-xrl<FXqTHi%-D&EPRa41PnU@KMCitknjy{?vP0vlm0p)mZgs|x05vHf`mGDt!4;$GHXM?x@c4bSw)E=>#C8-TCHF?b45rZfE*4m>JK&bDA?RTSf*a@p+k`f2N0vK1SEZa4*@!<$zNXy$~3Pqq~$QvJr121{L^K6HtyU~2X&eB9?Vu&tiqq^0?4g|)1sN-j)@0+W`C7()7uYvG;mZYyG+`H91W)Xt)VQ_#kBuEXi|@W2M%sj#>0iIQQG}s*Eywaj)v6HY?l?Kb3_^wfKr=hxC7MU6bS(zGt|nGD0f08mZVvzvG7VH0^UJhQ`E5Ci7Z(t(hjs~)SlUW55lFQ$3_QsH0d`A>eB|ej`0LgBrw2YX`W<05Jg)Ttrfb4{O+fT!^MqH4;ocfjE|ul=Ch|NNUV+_USl+MKe~+Ktojm4tA(L@E2RL4rRgmR12xqm4L)elhTheCh+BbMbJ`xj2G;Q$rbEg9^zKlJJk6~nJ@_U(v92+pUcrsEini3&S}#2-#z{}}jUer<h5*$sXh`2&IpTS)s?~Vg_c_lk4-+)<^5dRPOM#wh7O-tZRk3g+qw_v_Rss<Gjh%*TX;H=tp#ScrPkZ+amK3ABEUAG{Fs6dGVmTFCpPc%<aC*BXg8Pn#2kO_gT|<q|PQ&9kEA$B+ZfAWB{-)hI1TO><4_WrCP!RF`8Z$7aAmEx=izvPgzs=nUpF2-{??0EJ7)4BZ28OwhYih;;5ECgxK>mmfu34+0|B74Q<V2-y&8lE|xC~*X?Re2(3;fCGmu1azDB=1jN{D~q6V=$7Rk5*hwe+xbf`!|D7m~LtFx_A?)$Y?~b^IiLd&&{-7SpQ37ASO3$E6a-b2P(!M_z&&q~bzSX$FBKRYyB-NbFa)m%h|v!C?80Fcbf?iwB+R3r`A1<;&#0X~8xQUcmlkfLPU0p#1;DOe@izS5r)Pw(dGrP@Itn@<#Dbyz7F_#ybWswj>?ou8g{C``5mP`1SdpUqcQP|5^p=PhlvgSJTLakb9LDM~VM4N*jaHeNr-TT>kO_!6@>Ek<zy|e?h0No7sCfla?kVvu}eP!t$hijl)Xe?~+>9`zN(UuK@V@kBDP*f1oE?lB0bqM#3jS!UVj3iu?*^t_YAu!=r*#ReursS6;q0ODU_Zyqm=Mwn*UlL6!g=xCtCQ>I{3&j8;v8CGdyGQ`7u(k&@NN3iQ7`n*L3-SYnnERL(5jHmY%~I9W7||K|2K=lz(&#F;J$6<XHJqFugh!Po&#Z@dZj!5!+F>-`j+@f2_;+fWg{p|2c@-B~<}v;h~r>a9uT0OMeUcTeU8D|4AzKHbj;q`~@NO~ilYrd112#0UrpcjEC>Y~sr9#|Y*(1~}Mb9N3?6lNtmN;KFrwTw$fH55qB>&LhaVy|l8x0FA)l<Q|x(-wdWo1B&p+HOB8d+Em6P$vAJem9P?*2C!#&nRE-p@MEfrlRN;MPbAps{R{ykxZ3>tDgc30(0URrm;`d@ZDdW$$)AMIx75mt1{|@Z>Ah#wK>-!|RIN5Hf&$Vo7I#Yckkdz^1O^nE8>|C$f9;}w<0IrCBqfjuBMY(zY$xQs`2g|Ml_*OCbcY6s8nf;SNRB5Br{wjJAV|&4B?_+!`^bPFvZ91CCeJ=VXi3`KEI8=h<Umk^dWIg697iBqgG-L6HkU*r-nwlf{I<u$(PwOez1{JzNph!jJ8(uLde(G?bN)WsQ`E<ej}<=buLp{JfsTF2We4pN4&-_sg0teWgOc+v=K?2vjuk8ti1zg49g)?HHKVhBK-*a^QiIDlH^H2uEkF|7>i<&_dMnEW#SX1$sXrG)2}u-PrTzv&8s!#f6NRUge3=Vv%jv_=gzgWD5<-a-5=^bj8{#eoHg)yIT-x?J8!s{Jlp~=}BL3DJH7TB$?byJl(#v)K%yF{@9NOrsad*T#+iC>AQ^5t1E~}FD=mtl>+k_kDj!Ob`0fuTiYE~b~Tj!eAaBLlv91Rkg5dY|O(Qt|?=iH$leFruc1M3c4ib_2apk{JfIf(Pmq+~{)S_;OMm7JP#$jQ$|r4|a05Q9kdx2h1W7`79U3hJZI0ERrLAX|k9(>FAym>M8KEiu`IOFY7MZBLKzAJ~f{d$Aa{G0y<YFu!o5_0!W?^kJiRLGpUb`Zi3}(D)y2;Kc=Jge*ec_HMqW*TFrluIj?eTy(<_q&0vOqDeihyVi4=f)kkqwJ8}o6M0huE#AEDx#FBPGT3lp!HGyDK)$LU0VloaBf*`GFpA*HFAOE&(lCslW)|QBqTqu-*xs#1uF;mWaL*$<Nm?N#p8N+iT>bHA4^R-8z5fTW6S-@AiA!8tlexM(eIWz-g#xkWMuEj$Wd$wR4FJSSwrzz#1dO`oXJ;6pmXk14xG9{e-4OpF2r1N_{fuKJ;K2l1?6L;b*`u@PUvr>li`<cfu%bW3SP$ltvHxSSQa#mE|HxeC;wn+I^}Zrrfpcx6mrTm8M`uG$Y^;V*sjgn?Yd@i`iZ{l;vl6Fya;0op`ooK+BGtv>BiQhr#;bFtq1uq&^(efo1D{w!PnHq!A~132tcNoU8(47dCx4c3oMI^|FxM^^@Qs%{a|Whc_rNu9df%Jj^3CU;Wu0j*i=DbLwjUHdK)fS}LfJIoX49}$!=XV$41wz%crEx<M``)<4W*MK(C=+><WbPVsJ2+qAQ6LBH>00Mqb==|-#E8Vn85AS$-&oU%<=cSC5vMP*Q1U>sX5g&&lq*#A*nzsLC%dWYQwyRAkMNFP>0j)@Z7MRJy9lDx06B|;jQjRm1wMW(Odee$)o<)7|D#S3jize$#e?-AqzO1B_2X42-6WQ^)}b!;zs2VSQaV^6t|TZ+-$9CqGTHO-&V}}wS;V+Z9b->VTLVlgc3UvcRnIlCs-Yj`UjOCkE5~Ju5(%4)#2_B<~-=ibo(6R#_?74pG)FBF6XdUn|A;R90?aRH&N$LNh-LDA{aP!*W(BK_9tV8z1NzU!TWB$!fA9MVya3)P>oU^BPW`|7r8u0+_u#m?WIrZ`i6HQDA+x-@p0K>&`DI+7Fma=xL;y~+#f8F2g-*D5<%p5D+d5e+Jz{t2@}=Bb=q0<I+N)$AJACsZ*8_XJwgVLD_=-<Pp0`v#O#Q~l@?v#lA3KU>(Z7TgKM&$B4jHY*RS!c{V!)MN8@2ZjuKn)HRnOP?)g<3u?$4smZu0Z<1tP*mLRWgnU<Fz$`|#BuxAbyCw|kL0dg!rS$b>=F-!5VX=A(--9lH4c0+lrRz|Rsf+<FqGb90=EwBm{ZB<9rS{$rG2Ko>v{(20uZx$<g^?2<S7G2prCPpwfw1|yr28@&#iayoVOwy{fZk-gi72R*Y#gj2c)iBX&5&cxR$^GEyTKWvD|Mqi>w2;w6be${u_Bdq#O6t5jDZqjf%b!6WFV5$LYOK&CZf#|&_c2m{=L?pXXtSj|c$hf7GHkHvL@&=SwEK*rM@v565Ot2aH20*nX&EC=11D(rO7ySXpot8E-!73<lS{-6aRr>=q8U1T7x*IKjE;(>kvM@mlPx;Y?doJnZ*uW^>Vm#WQzF{s!m+(QCX*?FPm)XQMMCd_hEb1dxQBUGw0fn{NgzdY?V1fND;|iGBedOpRA1HtSv7z<K1z-rGm4{5$|oDjZ+7rDgPA?XNA4i5@IAC+>yqq;zQ}YSO7&!nb4M5B;xF4tvVg9|yB_s-m~d`~EZ<prVHij`cT<_50gK>nRET3}tldzoc#%WdJ-WFS8<W`B-yyp7o$x&TK66pH)oq4n)wU{l8L(J`rtI>?1Rv>wgnSwNqbR@8MFz%5nIW@`(_vHoqgsRh)2rwp`Wx&Pzt)tMFG$5}mN5Sw7~CtQsq~|T(z7g~BzD4Sh2Zs?=@fav?so3VFJ*ER?+PtirTDZ*X3j2o5ZpQbm80i22NYFH?`$9oQpM~{g}?Fg<L}`QO19W3K1>!w{|GFz(nxQKH1NkO{x)DP&X1%vk^MR#^n3H({HsSRKf7EXt7&y$%PP3wU-}3%yB@vnY)w@0{2ORl*}$9zl<6U11O;^*pjx&oUvz>_ufmw`dIrL&rY4z3e=e3tu}v3zGoqq`PANm;N#DXsX@>PawcUWtf~eXK4WjKknB1u24VhOAnDLgKc-aqygxuZMTe&qZ0Py^T+0NJ=FNyz?Z5&YMq9&Q7Dnv@Ui!CG-Tq7Fm?AX%6ca~nRC)7*#(o-BwC>?$#6;C=;mr%9KH-)RB#U1yg6#S4zHdI0crjZ-I+Ww~WxosOOt&SEtF1{SNo{|4XnrJaos_f<tDP9Sv<FWG9ujZSCo#InM{NXs+V=?}M0X8y|8E?t6%y$qeW{8Vz5CC>TsC<IlNthwQnBF?GI)r~+?W=A>@D6Fx-`4jbWLMO2<@W%?iit!N$j)PlNDcg>E6Y?sKPm&Cd%SHI=}*?<eYMrxu$g_w+w?Vv9h$&A`LO`Ph%_E=ktPbX|391n3yv@bTFylQPLpkEL+fx`s*d;<!@Zp_D=7o2&5}2va6l8&V!#Wv`U^gx{Fp^zAziLzbbu$C@v9r$43<+f(q6$@vKUV#(2^04#1X{HO<R_MJlO!^Wy2t2($vXxHxLNj_-d7*(r{hbq4Lk9B?$T<LCU0S6I{|tsJii`Z%meofxAj)bW7_>$>=EhD9H=5a0)o#|B*qlnb2m=dH5QIFCb6jeoMD(Y+0f99FIE_=2mVBFr=(x0m}B>8Iw^&kDOGXnVcJ87l}r7LSTLDK@h|7G0+Y?wnPJ=W-f3*M9QnP$^&Ty?-bx7`Eef5@}+eNqbi3}GgzJ_AZJ~kZ7!WHcyIt>t`eYKEc0t3a#=1|@FbXi9K1zk(X0iKSf@H(OA`eDqGCWnh1RH486HZ1Pe}Y*ui6P2w8h?LlE6-)GTR|^E<l-R%1Vzp3Byk&E*1@?T=%sSUJ?h~tcc*M#46ODwM26kqQ6i9cJMm-;FKU^qt;A>u}_trGIXTeXt0#njn#r@W+-C{K=n@~U2pRDRvj-DNWNbx&=|3$&n9{Rsg^+Jgv3!#9>w9;Vwk~BgegM^$RQy_ey7NTgh43oK~EDwPky;$lFnEPI|j5WB1;!5)5omiS9Vxa{mvz0rms=l%^|G;{;?r_V;%P?Re0I5EI^i6#v3U(OU@B`TN)pE&bV>QWdCDW(iB8G+$f+Nfp`UfeLL9Q)F!&27e<f_X?Am`;6$eI(F_DQEuQ72md<nA_Rn}(^yPLi;hI*4y#QQR7dNEHVRH)WYPe)IY{+Ue1~FULEN~5-!8qjprDHstL2J68r5J1Km{51$NT;I}zA;x!--T>1_QAyAQM$3g(djjUGBgv&1R^iUtjP56O~A$WNO=X0gaN8?IOWMX@Gcernu3yCq|XWEz<_eNyuikm6H3<Awbuba3O2X%@Do+tyP!mpcZB7TI(;BE<dM0vFiV!-Z0m@w#n&RzQ;XjzN*?yB5^~n=(1)-@Fnsyyd^o|?t5oS+WXu?$v7`h4tzzTA)zru9f*qufH>d$MEJtl7-C_z{DtcXwo9Yw?PS5g32K0BMfsKdq=?kk%WZr?_K2%n;B%JB<>Eox;_DCRPhQrp~7X6G68W|}ey9NaIFFyCQr6WC?_k0ki0Z>nRNdKPjp<N}nd7hRqlxVr%ETa{`y2WjRo9^6<Ajp(VOK?XSnLEa3Pk^M!k3Sv8`_N++$qj46xwb8a<OJDHro!j{uMX5&pOr;npWsX-bgbi*n70hz6a0c&DHqgv<Y=Nd6%d;sai!op@r;!s7@fnUFR0|u17=i-hqs1=OdR9Tx>ggau8a5=M}x?50uL81pwF##N;%@a-Q;#Ywm}as8Vy#!=~eM7(Fz>!XS1kG-kUCJ2QvegoiGJjhGC;;Wa0Li%e#&XeuBJ1kh5fGTRtM|s$9#K15QKgbXKxB9_G>O#7*>o6XP`x$zn{vEttP}glN@hE<uxuaIeOKn`ycl{i|dQ{psSZz6g3J;LYBvz6}-+yV0@(;aE}r{hB*q1BF0L@5}ln=g!+_D9-;T_%2s!Q;S%(?mo?voJzOLUSTp+sIP$W4Z`-KHb;v1n3Had2$UWgkn~0w09Lx7m;1<J4!qYm0vRPfTvI=AJ-W(2^8I@!cXp;K(r4DF<1(4FPq*jRGn?!$`S?htZB3x8(RAiM0{%dR$DvBLS~>+X*d#bMMY*nbPtw%fR5Qkp#8#<pq9lY;1Q%~F(~NO2d99SLR7mH$iZK;eqE}FmDJumTGY;NS4FfJ`gDADkum*YH+qbe>qHPiyUQuEJ>5@}n-A%|3WIdEljkAW$S_u<DJVp4cKum+Yvy4emveP(l2|<9+H_PFt1l3i%VJeRr)o@>XxgmgMJXN-<{1*U47L6Q>LaOB8E!7oMxV?zaelnpL*-yKTt{%*5FNGye5&`E(gapwd+YiEjkuUa@5Mv+)y1o!a@rh`+N>P9H?g9iU5PztCnn(Yt6J7U-02l&9>)gU+rtH<L8h&^2K%H;~EqYF99P0;LQosaNIwF)5vo!Xoq2ic|H3C=jA|61IsyG{yrPw_Jje|=Ff20nK&#1(?Y@Qc?N})jC_D@I~RM8pAYdw4t7*IBr{{tklQ5?*Tp;KS{VZ_=X3;tBM*(jHZ8(wl=a69e%nIZb`7IoU(iV@>geLFZQ?fn0!Ch=WdchZf{8aNXtLpLa*BE-3LR?b{gJ+6+QP|cMkzJ<IR<X>-Nn3DJ%_CU+b%VV&gedC=0k+PGrtYUEJe1lWaQLfR+U_<gwE{<*kAc`Y(R@aDziH|T*8S6I1>$l||>m*C~;<nLvAk!K8Ltn%M(F|I6@<Y?{h}0{_DZdt=`g9Ym3)uWG{{mF;0D9_p8XaIsl0ps>-RQ_=EHY@2Qi1v26%mn$u`jEFAOQoY0h|Gv0bx&8OJ%wA5{A*C%-{%XmTx)|C=FgcPB)`V6NV;xVeuNzparBJLs%_QghwuS15Ma48f&HtWX$O>)z%?`Z*dn05J0PJKa4A%{f%`8PH2o(FL*{2?Zd)IBqM2PUjbIc;WN^iQ`-g>!)C$<CJTVTqM?WgwhA6Z>_KEazQ~G7F;MkD(env2!4JEev=3RdK_-L}-8hUP6f|J9THSkxdW~+8sXkMPUHDj<xCC=Fl8O&95F8MIF~5rpa2DLj)C^u<^dHKk7LmG{gz!<l21|_jSxL^}MK3=QrUL*VP+SBJc(5A*xG}QhQGAE+DyhuU%+MDuj^SZj7kQ);QHTeQpg~;=4fg&BWx^4L|1Hg6EcC^jIn92i2vKtE-a~4w%o9e0F_~Y&!g-a-6YXUS)H#h<7R;$5J&+Bte2_)Og{CbbBzR{65O4t1r0dzC4}8elrF%|UqU+3@>(}Sf3LUi{zE4L%9!$^}mw*H;43Uc`YHvRSS$2uA&lSd3Z)NUm!bLh^#2p^Z3e;?z(Sj8y5JW#f!B9kc>-^2;GvC|avM(gI%S}<{e>X?^ndjbb4K4&l3S2WH>cEjV{B^`N8r@N~V7owHwuw33XMBlAgbIEv1iPzD7=qS{vzaW>M+8ZDUVq}_(2<L<L4j#Kfzvp=z{E{ZCsaPsZNUl^VT><CFkmpN6QTTWwvaddZt-X8L3x<`m+b>;DvnH$7Ewj^2F?*5-wAYx6gp2BXFwW@v@ncL7ZUi8I-Z~Jc+!f4HZ5Uu%;{l`5V-=J)?&=%=*-lxHK7pF9rVUbAP;<maUG#&X`Y?xg`|!c$0EWJx?!@3AdZ1XLWO<;=avCZfiv<io&?eK`YpbsoCoP#O(Gt0j#|5zjcZMuke=3`Cx}Cin7TtYG@|nHKm}9^yZxd^eEiW^I!Z%b%nKL*Kk{U+DvOFCvGyW21d5oRg}aa~D`l)&doS6GF_?#gLSht~IDttJH7t}kbbg4ZNUASeDHRj*kW1^=#xzYzk1Rbk{D=byZb1$E0y_{qte_)e)jT*8qrWZK?yfuW-};QiVfw@qB7|TNgM$|gV1LI4N1pZENb)0c`4HETBxn~*j2@a)(~_g8@d}5;CS)9}Im~$+5rUGjuRJ&$eyXCFfFUq6Cfza%a`rSi(W89jRM4}LGYec)YpCzV9N#k*$ufVc7+zHOR)VFjTq_{aRJfpCBrF`(AaXB8jZ3fApWRo*zGAG7B@CJHV2J2QwbFu9kUR(nSVz!4kNOGXFv>Wqg^0zDCB=V}`xz5lgqcRtHR~&fzzAK;!hi)H!>se13gOSqxP4DTlTMi3ml2VP)krxb6LO>)Pq0H}00abwyyp=k^N>W`&-TbjG@+CTai&o|(-a`?MDOK@xZDxhJXV-=5|I=!tL&gKVWm+R=nZ4W>PE1jzn#7l;k*uo$1&QmziPF9<`&zvaM0@nGaJH+B+!*sf`StNh~=!@6A4y#`9!4dbW9b@AR-C4_oFu+<9eKgaIYl<;o8s_i#}A%e+Hp^J`Nr+BNR^2Uxqc{GJIeQ;*I$g(%2*-Tw7)@P-bLU5uaM5p;Ivp>2P#CW|am*4>AbP0A~UbX(-2?n8PX#qlFg}!EaWE&kRr?in(@T;UbGldIj^$#h2DG3gK52!dSfXXv`?05r(Ou&s@f8sNym47}m3KFvQ+RuV8bb4)H?FFVjkh?-G%DC)@~&I3^S=bOx#s#LTv>fsTRnvt)Bjr=Rol3#ZniauNQ$NF;1a$O;wmj#?I~DF`m%wMFxgGGGxuvV?>u5<Vw{g6z&4BFkqaf?)|I#TW;BD)a8*2#Ya%m8V_Jfe#);_9C(zsu(dUceoP~C_YC56@u<-3DHjD+d!CU&#N*bl}#qmU|Hgg9lKhP8H;g?!I`m5P@FU#($SS+blNI}rX)l|a2<k(btI^-@lZ}hm5^HD!j33EaXx5|pdG72JcvXw8}A1-qMA60y)cXBmG7D})UN09g5FD06OpOt2+r7&$`cY4dkCs^jyV6hjKuh2J2=xe56K^z!Y;W8^&3g{8k6wpnyMmy5#~YQ@I?r6VIrSbvHF%Ub>OHOj;g|xvtXtX9jWAUcQXIBWuQif8plAjJg{LLhNAURb4@S{Q+0OPgLJfuRH%eZt?cUo)5HM)6a|W5Y#c~>3IH+>1OZ5tAQ=b`N5vp%6fA~e6x47aXdFNQ06+i$fZ5Ou6d&jtEvFY|2o5Bnak)jGo=_u1g3(%SF(BXrUBUGen(cADz#yN^5I#`Q$w*+ARwVg6Mt1<~!TgFwrF+v46KcJO(ra|8wCk{&*?x$pi1Fx+PHaQrA}9~WP-HJ<e6)k)L^PAtpA2pW>nZ~^;$`$k-#>mrca+{}`l+vcvc)CwH4a?^2~nMAWTc~C+pVBwmJtyDDWjJwD@<NfSEloSm#RQ|53h_%Sb>%pf~zE1$4c$PP=nrg;HzYW`_K=$oOXtNA5tXgns@#gFc?M{gd%V6kRSXN8k*u{5-p8a--H(WDnaODJvI0VRG}rHszGYjSTl){SK<l4&{#bu3@xy7+ZY)ASqk_~N5MskJd@uO-_yXxUwH~7$3^T;w*~kw@(^L@_)sO0w_}Z09$&()e=VhHHuHh})VUf&5q=2IWHrg38F)yc>F0hi5z)jM(ehA-*xCR^52^s0%SYeJqg(4}?J%77Qlf%1{q80pbWm`XSdr>6xx)u*!1SqF3;SpZpqH`mv-WSD4O0vtg%*rUNx+)bY9oX>o1kKKra>zS<q*~eS-qAURC)UlRh-evq~irR{ac5R5ie^Rel~o0P0zjq!J~E<^3;L8v&m;~xmtj8{!s2y=7jz!lO&k)(FkF?8^8d{#LGn+#Hl2uODU`-p%fWziv+g5T8L~`9RsNFnjxBE4eLy_u)@w7t40n%XR#zy1~0irk~4|b(7!AAvKFWm`mBdFl5?&+`6#PMVeliYOhg&7sn_7zJqn;K7_8N@ho7M;1IOZq^(`fEwI)k^NkaTfbRt^+c>QFTm5y$Vyc|ex(=9IYA*;QS!sNs&p6CwIt-{=T22UAFALQ$SDS%0C(r5zg6JPu*8~mQ0is#YTa7`#XtQ>eqm|c9r>S9&hIx1K^mo!m_MNb$o8GySn)QK>1mf(VLZ}lh#S0yZw??(U3o2m$`bQPEt@BiAS$K#g3B$x-_il{Rp+$Ly)29+{Qrh0r<`(<*X_mYP235^o<I}3<ORq^N$J=Bs}JYT@}1BW7BG&QP+$z+#vamR1K=AxZ0mfZBWi?k0KL#tq_H$0)}-qr^Ogc~f(XxSCM9tMW7!`jHL7YH;Nhh*57K)fNiOaHKj`YCHN7eaDQk&qRL%%+5i##Z#x_co3gWy^0OK^ndAb7b=y3J-mcc!eNMZCir28URv$IB@wuD)ewby-Tyo^v52jNRja{7-d^Rpk7t>J8(epgC05>Y4Vj0Lq{m*@@m^KRYnsCulv2N<|rs~KOwFrY!I5<kJv&m(dHm<%MD8WlLrCU4;Cmh_C#|ZCKQeifXM)*hUx#M(WvlO4ciKw?phL1tCJI_nrHgYwH}gir!Me1d4-gkpt6XAK<Idfxk~M;(a1k3&)8<v2E<F3>gFMmNo<fwx+w82u)lrygALti>8g*CQG2Qo!WTff5Kevb6Y7(`eiOn)lciL?2#!EwtBr#GPrGJ$qF+UR=km|tzC+HIm|fJI&%E(-ch6h-JRpjL))-|@(+izq!Kj_f2|p~>7ixiG*jJ^odXPmXrJge0!;U;2ckaTsL^QV$YpGdZVQvn4NlCT#vgtQMs;=3J8$@YOGvWN8uOU6}yi-Dm9@2_jeEmGzIHCKSnuMrV0oXdhJ=Egm@Qbj9N{9H|16dFcX1#J#lFiM3YNwjW^xkSwWv}nynwP5wzXxxiI3OdSp~^SadItW<10^c^Q&oj`^jKG@Tm?}X0J?<S_N?06u|Zfi$`Plk2Kf;&C=Hfyy?LpB^!<4stq!f15ZMM$I+Lv-{#tJtr8dqG4+^W-w$=|&^P?rxaNqE_<$96bzN=p?q}Pb7l6c5_=;~bq+bTU0u9HyiNB^TyN6vc8_CPGn4J2*T`URtcxSmRy>xMOZJFRu@`0Ui=gMx7eH}xRpZg5GxTw}6eRbztbHiG3Z*EFH>zL_7`rc72Ma$~%to+e%0;mW+|Dst|hs3ffW3b?>riv|y^mU8Ryk(>mg9bqG^S44IoD4Ztx#~p9<^}C}1_4O@co>JMYe_?0#bsxu^EO?W~ArbTKpNjy*b{nn*VF1dgF~ok=Gshh>8vgZ-g<u;43%CvV2#n)c^}X>ikm4f|%{wmRnpB1JZEpMmgc8Wl<pRma55Hd_!MS0RjwdQ%gs7znmpPSOWkiQ@DU?fL_|j@YHSL~a_%xFc6OLX*yL!~i9ccQcAIVpRZ296V&>lQVPlWRZ(4zu1FrB5N8iGVb&=RWM%wjBRfI3agvjUrlawKcps1|ZznD0`!bn>F2!xLxNta$7WQ<n};y;_IOsu5%x3G;j(O+lpCb2LOh{b{wir}eG}2m$ZBB0j**$flOjFM^^Jc6kr&-2itv2$;FeHAl~M`Un)t+l&xjg-S4q)~UvZYQB9j=R6~@J(Bl7<$r!=nmTGZ!nffu?*!TW#moVfrwsF4i&8dlAdt%K;zlfftxx@$BWio3gkGO%N0FL;wIqKU*yNJu_?4no-OHphyQC2IoPl;Z!fBC;K8avovI$93Y-vBXn-8l1K9|fk2rI9V<b!If-@w(^NN@07T0Kjy@0d@1hip%xs4+Ou|JKH{3`H8OWG>K%7O*4PAie0T6UA)=t!ftGXsm)wO+qc6z#-{_4v}t8_gu0+(?wR?ivXji&`o$NHG=muTNOF&-9M97{%Ow2W%F06ybfIcxR8}elYXXc->A4P-aneswEQFcPl=pGb5(D(YpS5f{&eVwTt1HGrMwsCboV=q@MM*_!{JTQY;D#MFPIhys%s388@~-^#h+@d84Vp<oJ$~OU)#iK{$O~lt}YEp2W$W&iAx)^Nye+K9VoOC+$Gj?@%Eb^g#8v*w1oWN)XC&(dSdXZoFb0{nEZoLa?i?P-*&jLr+Kmu>0E+BJ27;_7}Is|w%pMc>1#Lyl;Uo}DjFk**JsgRb&_Zh9#ooEa5t@-L|HdT76$c!xmZ3t#M#Hh^?$TB1qsP<yCs33X@3+~&`b$Bgbpw{5$m8J;vFOb43gvT@xfZCJI{=)mGFkFnllxVz7xeP;SizLX%U6T)$VTeHr^UN91aK~VWD7wbrJkHv3kC*6P&<6Y{H%8uPVn1OS1kMs}<IXH<(d&1uC#(?TO$9#0M}4K_tyKQV?V2g1f`c0O8DV3J}?7JZ%tUrZ%`R^J4^}qJbd?2hm4s*z#(Lp$dyw0LUq}VwOG#WNhe=K4>+?%@o){zMA;!Dj})ijE-b>70l=#(sO6R8@*tws#~l;G8+gUzP!rwZ67j#b>Q0e6c+9Tj9gJf6re5N*d8dT_NYU0BL*Ndpp0<A4(Y1OWY6}uRE=oz8Im#Vic;K*6!@-k;4Q-2j+OQu21hlY=!@h?2Bzi+_lXZmX$I@;6>n=ah`WGNZ`z}aXs?K#Z?)J{3ISag8vu#BrshtoPX&64rpa|C>(dDPZnf-Z8>1Sw!p4E5dhz)?$$ru1AVOE(*zb!kVr~;}nNrsU#TG_PMqIs07X*Pqg0<VX2*(I04!mL6v|04@$J$MJVGOQ$8C_5Ab^%ca`JP>Bf|C<8L_d^dmM82qU}1Be*iMWTev8qF-@$YH1iA~eJz5w;hjJawIMg;rIw^h+MG--6n~vE5!dAobfxDZ!#ZVJA(lZu8mbeYNF5D@*mTS1(`12y#tfsD4ydJun0o+<w39`l@)W%x4${@(5PWs*av0@FB92Z!OPFfZAhyDs=;6@>T09Xs%N?hDNxm23oho(s_$u1hR=PQ%@u)yw|fCf;nu$;NjKRB&6XQAFVtp8_zB&CSsYw;G!Kx&SXgRqF(WCFYFN^5z*Mj6+`;V}+kyYYB^7=B&a(Dw&*<}w3ZS7j+eFmaRNqzJ^%`Y&T1i{3^3|K<i=LK+f{W5kS0Sjdqw{GF%__fKZ??OU)Z?IKg+VhqvDpAO?yiy&dHQT;0@!XHp_P!v(8_kj?*F>hDpl&X=-xVnqCfREHHLXW-WIY9#%q?PY8F!Q)YRs*h3=pO)inCEf|UfkQ_8JS4Yo%3mr`k{TKfRiCK0Y$k)UieGD0hwDLdx0jE%vl$J*&xGFC@f6~`G6rMhh3i;rZpNC0082jSu4cwa-DfhX|IrYWGcCq)|`ch6yLodKvoi+7?=BwkXf-X?F~0|mX<_T(%iWGpI6}99;J(&+tD;`qYjH91wLS!e`TBiT#>udgy0L<{@(8ico+kU&10xU?Dxdlne<3gG7cyTJGS7#cv@gAmz;=N4c!?9Q}fL>UAYMtb|tNu*nv+&OeXi~N@6nMVgZiB$-k!Lyj>tIz<p_xfLNP<BbKa+Q@C6ZR*RhcNN#5Q5lZp_D_%(^rQ#qWheOqq2v5>4;;{eXM|DFa)Ut_|`2AOYux}HB0BP|`oO`^M=2|<L9avK|C7{oT1^+h%U-q$(oE&H{g`msS9BY*=vEC4l@Id~$*+>LK01M$Xtt3<IQAWw>DOKar%`#6PfB;bUa5FEn8-xS%bn6Ny87>sh9B6j$zixf79vaJ<tO{IQWN`SKoy&H|+>Qx=!rqqkvI&W8Y_$H|2(+j(hAkRJ-u&=;kN@5VF`3f<wN10vi2aXCuN!YuHU_;@aGiX>!hzSst`bND6a{|RE&j;#ledYGr^DP~uy5K~iB-D~0{T}c5DJsxO*?*?Ir9finD}k`Qpx1^d83eQGTP&Md`k}oHK4V7&op{cg>m<qsPk?_WZ(~`TWJ}36r#Cyq0<)HZd8hSvuuqwJMG+ns;|ufS1ruCx&)G+pa`emftqJ05Ta<`t-?*Qq-fM4-uL#nJ~WQ0=u<TxoA}6F8D+)uFA4*0ieNHI24;^ea?*GDrS-esq4LZ?S?>h8s6!LUJ0OwmWGVnF{yWt0cs48H<5f!jRZ=!B`vq{f3BVKwV5!cF-6^<KeMZ)4$0yTLCsWx&CW_pkPi9WGAHwU0GKw=FiHQxu+BwQ7=}Iq-eal5eZ(8R9y8y2F64QQo5NYu1u{nBh9Eh6HD>F0rbLmgCi|t_Uv8n9M5bl&9ep#JWJEq{8F{MdXif8P@_ZARNnw6(VS8hGjUOh?XP$$7sZP)Mgyyz(m@#Md|>6e#z)XZir8JZ)%y#L6-04z2Bo#;1wu`T-n`IOtY4}k)?qFKr5R{PfpJURw=!@=Kzb-a7VpW#4ihcI9b)oCLJU=1XkW5@iPj{;(`J@WKj9K@_%Ep?8lT+ebKGht#AoA}=@TGF8fG4rSoCy@WN`#BjhO$lPRLi{-0D0=>=pP@`LN%n>pDapyEt()m?d1{DA?%1u7tvuqda;d>9i+e5vJ_hr@w107`em-^(pdAt__2`+GM=6n&t2BYf3xmv0CpAc|mL@fnZ!RSjQUb!<uZ#1x0INtwl;dFcX{#a6j>PA05CJ?E$)y9<5$4dxPzC@w9C<#B3KiWmV^NcOe>E-Pm>c_2Q@F+>Ck(mb<<?SnU1hHvKvWjy6@?m_-eVy+iCB8_MMN?pdSAEjD<3$A5d-9vp6!_IU?}!A#&`fhK3FFWDI>x?MeQP}hP7Yf`)-NP(gtH3vv~e1$D!ogH%*kU!K(&y1Y_uaGMLC<yO0i+8vPq^`7gJIxCWP*`P7S>!`$-kKmmKjzx_zC*E9wL?P~u~Q{aZk0K9p^0bdjyiP`;*z7P)XF4k^un(;Z2P=1dO@eg;@!ACGAO!LX)u*X<eBD;Aw*|~tj*db&B-j|YCyv<+e|AAm+W0@OR>KKt3Gtjppo;?+k6BNC2k?)A6#BXc!v5(1~DUX&rP|hq)Cq(oP(0cZLN6yBGYl6%A?C(8av5$Dl;Ea$?fyvqf6N2iKtxKIuE>#rA*De`DVE=e5FLJYCt&?ElL@$2?fX^D4BS--Zg#m3yE}+So6M<v6b(6(9Dz^yAdB8!fd6h0U^IFZ>kd<lY5?JKkwzjk^WFo+1b)Qy97k$k^4t-OS=;I`}`hC)*m&oK+w;8UiG>@5)YL5Df08|#C4n+?x_=i`M7zMuipK>ptDj7SFVmD&2eibPjm-;oZR^g)d3kzZXFO^0DZlu!DQJ1M&ri}xWnkyS5m$-06hlyU}P{LyEK}haX9=-vGYC6Hv1{YDN#1M{w4HQmO%}H@lnvUQ6o(3iLG-e|YhHrhvKep@mr9J^Zm`J_%zfKTHMg||a9=2w=Jr#MJH2FP~{HqVt-X^aWmUooYXyN;;^>9}ftTD<X98Oj+1LI{;l9n{unw_fjPY#Kcq1gpx%Nd&9HrQ$J-oB`-6?5CHvXn^v$xg9dGjy>k{HbBl3ui<f0?=h&y&gP}>rsZQEOx+9*7lZ=Z_$vSJw|TPEU91NCX5eKB>B@<5|qPjE%oD)_23O~x!_Rz{Xk84c|+oHy(YQF=tO>{Stugk)}h5%xmNt5su0bvo(X5H3(=LjY9#de+}s~r{$WGn2UFo33F$tv+ZiPbL@Uh3X<ps*h_vbP7L}uF2)=2eYN!ai0ma2^y*28m%PKK_!c|)`b3LM6pxkX`6@&8XKb}!Q93JCPHT~GokTA3Y5w>&a@0rWA-#Jwjzw{`94d4<peeL7PUi+oSs0@vh;NSb$e4<0WZRSA38c9~FOT>3NIF;nN_O^;-1WYG7!S{f4^j@?BRcT~N)#^$`KH|dQcZ~sdgRR66yeS|tpp+&f>_H9@(E@e~q43~MEWVd+<_`NUpXYBIe2w0h@DOLh#}c50A^+G1uI+}l329Qvsv+?Gb$28IGa;3NC+iXU(X&P%lTv^%&>o4^X=Jvfw;O|MsiX6s_J#ekA80WjKEdEwZk+-G<9h@@Vda2!sD7deKAT|&qDZ#U?(Ni9lSFa=t$XCvvdA>!RI;=VM9x$G3`vO5tpsz|6ARdCIhQ^T7iVoN-Ua*`Hv*co-)Rw)jajW}vFy6V?L%+3`11e~(HAB*8;yT?7j#2h&hEc5Tsu{(6s?~A1Q>h8)y4)<K6$r8`1Uo44sbga47UdI-MPu$ki+gisEGqh)^Wjty093v23(dB?4~BSVhBZ7!A&-wqY9-FXh4|wt3{#aSGe>YA$5K}X~$pTS+)n)($O-TS*7eSD2NxEKYl9<@_VBx4d?`&l6{v6YwEYGv;T6yljCE_NgeT22`P9Tem>%Bjb$-P@4KU#$_Q3Nn5MGk|Js0cUka9x`jC}m?y@Llsaw>7CuJ5d-zzpm3mB4EiW}7Uu?LY!t<8z>QHq(xO(mf9EULB4FsQ7hT(AwgntfJv(o|`uR|Huc%WIW(g`_BSlxpoEnhgyXUwyD4Q=M`lv*vYrxQjwt`F+@;k1)y>>otqsGsFm3`@e^@Q>z2yZjfEQeE?e4yeDd<Nl+YZdCCo1;GiUJs=FbgMc%8G6Q~X#AmbD=TBH+uLMqNXv81&<aoJDq&tF1YMVNSp6_u78;z?Wb0Ng^!+L-UR1<Gw3N?L8))vWF5X5zvHEvvfALzrHwYqxFZtNPfY@GYSoUSLZ06W~|~dy3CSz_LC%yH(aIn5>7-PW5*p@HU1#wx;0^p*0Mt?hpgPS$1nX)y?-178RD9Mh^vW9JnXb_S0QVK6f-ZH*lUJnQC;VuG2zP<aqALg9&l+4X`tx{jZw|#YYZ(ppx{u_!OL?yAzl|y>KRC+gS}P%dogeYbclHLx6xTU5+DL;kUU|pCE?iZ5e@s9O^_f_o=)>CD=f#{VLyic9Yir5tRc$?VJ_^S`_b7%22E_B~Cto(8OhAY(92cL{INbYmNuZ1pzvKz!NFJl2O{DY6uU$rli1bZ7YVTn<}k{xCRi}-Mu*(4gAL793TjSU>StF{Qy=0JpmHdEhm%FkWi>di`jXtSzoQbuKZDVkG)rXqxKnM@#T$+^H_Vvo!V`;OtZx1>s;-^WAYl_rlLtu&5#>aH<R_&_|nF<Yg=ZvvLzbwwV%7WhOC;FPhM1JJ-hM!x24DZFVW;ayR*_m#bU)>?8Rc#GG2aJSEXt>hDp+gch=f(s=aexXJu==>!Ma(mu{k>EvB6dk?}6K&VFea?p$q5En{vrQ|;_V#=AUa&X;N0sr`kUe0eMT8ouy-*t=JVX1~sF@0DJy_1UY6xp-N4r)J!mx<}qhL_@=T-VJvxQG&L7ikPk2cZaIh%BOnWc*>{NwKuH0X2TAZyp`HiD=lWMXTY<<k)^>6=1eHeY)C;JG7)NrZHlW$Nrwz$tuFp`W=VP#8D;mfjHHTqRH18^_|)!kEH;p15uk!a1j4%6EvcoO#;BFi;7J%rMl2yItAZKfr+S`8(LT{3Ng$38yz`jh$3|izK~UzB@q~CTs2}HYc`g(aDJ69(6Igffj+QNrt=2Zr4zcUX4DZ*gkN}YA<=N6zhkj?mrg6+nN+w}}GNeof4vUmQ8zvj9f;=c_12UR;sEnr^^j35zh#%;8HVWm1pz|tA`bL&_&anz6VMsH_C@4}%>9RN`D6bMC#aJ|$2<HPsvB`zS>Oye<=0n4TQk{%pDSzR7beJ&Ly)$Vh)T?1SkP?Lf2OSk19UUDSmMmcqr3Pq{L@7QKBzdb`i~I)>D4d894Gb9<FdP)X)>y{S8GAu7@`3}?PO^|=B<V6D82@spTqN6H@6N-4L)zF#8cK%+nI_dyIMxta$0!q&h!CQLnEmyq>65QXt*NQh#!^r5Q;8^gODshk6t28Ivk-rpR+i$*H_nH8*Lwv;hs@FQV6uLVYla<xp{X+=KC5bPp9~n>wIXTt=NN*h#IqhQV(Olgo~rdvDLtg-JiEPm_*hWZnF0n76fod`0)_;i$$;m%ilQT+dV<$^P+=;Cq(MF&8FVB;C{Yqd-=9vQpCy`_HNfrMs%%yL6)PrFa3W&J0D=LbLP~{K*$I)3WmAz0&)3%xs_HtY99f8hY?fQ{&_cAW!u|PpTw6QBwz=OjYg5xqTAHb_o(k#x2rrE!Oy9?Xz~yqeOfm^Mdt>2&c$V_OBvlUP_&`wL6bzD>!~#cN1<fmHEE5_~9!!#OGCr(Z9S+}o5ZOE*E`l75N`@@l^Bj1d1kQmt85JI&2XoPwQ5)W(kK2tAQ8QC>V$80Te`2jYy)(Sj)gQ7MbH1O=_O9zSJ->4=^|ZE*oUDpkW_jwOGykM`uOnRiB4hnhHE5P+jbLJd0<%<l&HwoNhLWFUIeEV&FWSrmdE_2T@6>C{QleekYxm}0Lg)D}JFfRyYFpiP74NF0a%(3tqCKeF$jyGK>$K`#p0PEJfEe!G^&Nr)i6ryORmGL9O!43%SzOZP$ZO6B#vMHF8cNNe%?4#M8jdAoz=pDMJT}N2%Wym<(pief<8eXpXncq^DVBZ%-YkMAG!Yu6m?dK54wG)uPW9_5{t&X1Z8A0>5*rW))t&>Q$FPV{E&(bagqPbmUK+K?h6Qa*@BxcethBR?cQpY4bCLiU7LCdSVu3u%Vi?R~?Ey!qG7Ear2|l5{B){Vo?2(9{dJ-xVef(y2w8dMj6Fj!ok^cMzppTI;tq>e8i!T_fWyYiMUMDph$dO%`9~WUqU<YAj6Wf->qM(b@i_UtUp)sf8(%IzVsazqQ)~rt6aaFtsu=ePyyz_9p94XfrJ8GIU5weA-u*&A~>@J9CarEO424V5b*|rbW^b<eUsj?<QQ(#u1D%@_`4{GA$)*v5H{D>=?*o1_}fBAyqY(l7(ouTB)8A2@>6x^dwQ4HlKM}-9SIOUvA_8`#iQ8)|=dOB+a8k>yfN#k&DIc?-5AYgUDk_>@#ZKRk91M0rS7#oO34?2}Wfi5MkbK+|Rv>o%EYDJWZT7pu;PnnV7ts$*~#*9aJKEOnA48@-Vcq5E?>QYroq^H?6Z>u~Z@O9&d{I+eSb8Nys?<`302F`yGa~0j1%_HX3j`Panao12=`95`_kTVB6F`?mZaR-FQAjN?*#522?hCRs`v7!qF7*YqQt1Dn$lv-cBp`*-@Yh#P{&peKs120|gDzL~c)BP*QJ|?OPXBi&eYm>#4L%I(2Oy&vPMbqz6@lh9cA&vnomL^jolnhT78jtj34Ian^+#Mt>8_1B5Bzq984WwA>YB62<*YddCN%|MmO!s$9egz%Nb~|9s>@uUUX4`qh^WXlm)Pu9?1Z#dUBVb%g%gK;tO7$UQ=~lLwwTBM~GI=?Al%79W9lIWS*b9~?U&?c;LyAPba1|^8M4b`w-SWJ2TYn`I{C(ndUMN%^WZvVfm=uBdibL<d6^jUL6x$JOeDEZC*1!J*1OqSVoJXjth0d%8C2*V(ig|Itkfa50X)q9)<pK%){@4NokfPhtDP#OyRH3e7!RYYL#-cE;V+Ba-U?}kN#(ia^-5hk-$ZXcJ66EG>ZW_Qhycof+3QuF#g&@2(18jT&L8x3i9*Ekr#cpC6v*Kss8qM6+3>W;GGB3K;o@K$|N@;EF<$>n2XUQhtB%ez#Vd+oJjB%L_m(0&Z?CnoTvq=z0+1JU{QggrMb2*8JSXoSisre*(mbZst;=ky4mu2m0SNDqXj!>yaf}=d&a@CnKmlQ)hBMn6&9n#HFgeW~2z}8`aYhyZ{z53h}lF<R4Y?6zKA`BK-PN0unz#|@<8t<A%32Lnv?l)ef(D^)bJ^<kzp`no@Zp-x-1Vj<ZCl2MOh@Vbak|I%tz$XSxV9O{3*d_3(eJ)%^0wY%1`Mb2@1D@aQlrVQF8@|;9HFkZ+7utn%lJi2dz}Y@xW%}z3pv;|(-<f7cLEaqs69^P-&2~=w?j3KH;8tz-D!d0d9Cn@?pQ>_Tli5Lansm<gkN>C%?4?oKeP#bqIYa43lT%KwYr<Fj&jMRA6wAQEj%@&fU_k*f6WZ*u7)0Fn((4bukuYHwxN7pfF1(rHHFU0DN>6pnJ#b*ZnXJ}eLX_h1p1(pZ$6e~l{yVdGo6zG;mfnyQ-+W3=#l)x;Gn>VQx_P}dI(I<#@|a{vhD$ZRvp^a{iLYGv!HRjAnk-+#^q4|TpqHQ?xI%dJjYdnGwAKAjioA|R<x{AXrVwTy8xI2!I@zIIE`G96_8mvn<Z~t`qd1jdXC;l0+3({Ik!r0-Z~=3wlO&J#v<=X(PhU{tJ;$!H)~kYWvaSdYg!u)9M?oo>KDlr<z0n&u^@48#JM;E$w2%Bjoe`3lZz|Tq@|7Nj^@q^r;r9{Uj&`BPw8Nftnr>^7r7#l$85A>Bi_Xg_NoI}8(Uqi=;tQk<j1qhn`JB*VDPw+mO5u|@UBtC+1Z>C5N^(#T^G7zHS_GmDj~&on{8RyzyJ|Ky1P)ovhiIHc=zyAWcfj?PURm_A;$^AJ-1jIL2FI_<AHxou4poEbA{+z-a6D9jf;I}hoXx2NQ>Hs8@9U%xgp$mBPC@WEq_)tPkRirHjiR3}n+tg4Gs*<ylUz_8cNtUy@c0D9^Y7sS18kMpbwM0{SW)4Uec3Vo-5jXsKf3?E6qsMo?X`UhkScl)$LL3nJQBtLA;r0(iOnOs`yI!(D-b~fLe-(lPO(G<0r8ypB|{)ug~=#;uzzA`3kK%ot*a4sf?<Oi?i><T9n?*(HNvJ?!iD!B&ir=S=gvI}LzfRMW|<0L#lHA!f{6wUv6vAcl(!<5GprpWULwwUYhz8*K-NC_GcI~Zg^*Y0XogWQkJIb79yUZLA>M2$IYV~9)=H{)d8~F*22NIntS(jE?pPV)ddWpi3$r2wMl6=7zFGiJmKukN0-oN24%fc%K^y_XMY9l%fZ-hj*@z8-F#IWvq_Uz8f5o&Ud6UO*aW=BWvfP}PfP#R{$k)v2KhFVBi@sd0Fb3&GG8pCxt8lcPiX1CozS47&t(|IM;2#10oY_a-*KDwx2;Pn9YXatlFC~dp+|43%*=oF9vga?w#RW6Dj_k=n|G8`<!&g7ZVi1Sk3M)g+9P2P<=#9u|=7hovtRzphr~rzLaUo*}$G>6I@zPr~vm0bt6}H3=Vj+D<@6g@96lAxIS(-fP!v=WZS>Hc_W@WF;xfh&?YP0?%kt}b0%-$07zTIktGY+Z-X6bew>R%^*;nG#Yv<5I6cHE)ss+1gEo?`;VO&BR<UxXO1g>j0Jt!<3KU299WPKR|&C1srTVeRpHW%5f8a9C`E9-^qb%Ujw~^MW~vr8x~akKhiR=_2{mL=rDynEt=2zJ+H1ghmE|_6Q>lX9iUr@!r~ihb{JP_`_i_oS;91KFH^JV_?B87OB$i%`&RntN{!YWi}>70RasPStD7O1_guFB=0T~J-@g?7xc5{G{Y?bt$#Wm{y2wtjr3A~AD>3Pqx+nKa-6#f<LuBSk%5mpawkTK4K5G}!Xi{1i6R?r7(t?5mc@1(F+V1;^nARMu`8^=3{uKAqEXbw$~O-BdoPgE({X@VIM3S$=U3{HvWQ#xM6mG$9)=*;d`zfpcB`1f1s%b&XO$L_jld+N;W>M~txJdp?R}!{>8Y=0;x0)5Fh&o-GMgN--|&+qA%Pv76EBN!|IH4XMwuPP7|0vK3W>8o>-a8m{q-C<?tz{t5!aOkd{-8pxK!9#E33I6OKK$km@pa&%aA$9@dGM=^ukaSr?%c@+s+~d!b7fTW}Gr8+(O}B?cKjk6G!9es`YB!#Q$Xc>U|6Q;8WpaAE9SR1jrK?7V|EJxIg{{vnc2oiE9?HOrWyjUeB?&;I!E#qG16v!MZvFyqVWQdwI;polkOU*tf9hYRR(PBEI)7qoZH`!m>$2t^RXT>Fh!<L5L{pu}-aZsH}k8>(t7hP2DTxrnqdgZm3l$lNHB()VMgl^OF6mB2x<Jf%n`(L(L)qX{t=#+Z|tH4EL3KEhvjtXD~K-|3F!IYkBd2Gtw*mOs?}0JQwByu)#l{zGcnG+rHK9)rNj=4n3nE2oGAoX)e%&7DGa3KvC&A(wP1L5x%BMo6izn6l)eHacVIFQSK^<CmN|PXQH~J1=`Iqsj8go&VjlL-3@wd5C!3{M_||?0B;#<F&QN>8_=^x>obmA%bN0T*T{1%>Hp#kWxF`z$Ho8TpZoO$8Y9nc!U0myHVQ!^|0haIw8^6aeM~Wp;a>~wgv5v?X%5Q3Ik%Zl=+b7{*&!M9s!X63VM3I)?GNRhY4*1h9P4@r=U<2W(G(h!$>5${WiCW4-v$ik5A(_tU3l<Ca_y6^vMN|#ImNaLBefdy0>CNICD7gVvEd%R;M||w(3A5n?08UGyb-(^S4NncW$cF>kX{W7yaww=Eb=(&shNeU)Rg$iR!@v<&%l&0s~s5^=RFc3v&&@1h~p0t^6R{s;C?n!@vXeoCENLuVG-@P@zzcT5W1R*@oN%?LWJoUh%hcS$#^^slZ399?rkW=d*BiXB^SO*FNHP4%r&6bq+3W*FGGca+?<saqt{pa2{~dhsA1-4@O6obVA0zuMQ;QatgqfaetMOl4D~0ISJr^9E?`_l<4e3CR41p*a7lgM!QTk3OXpNE63ns`Fic%*w}L!L(6Ru({~lFV_MNbF25bY>wjcyzT;BUXaMYHJ$~fid1^yab4@Ut7`}%zleKM0>j<C>a4;736r7zL+^0IzQuHE#hwH>3KOD)SlN&p-U(J5$dXgWVBj&b1Q!UUrjMy2h(Lx@6#sElzL8J-8`9kQYja_%>Yt`GXch8ZKJ!?((qUb*<^b8CRTf#c2ia9MKD;1vgh?WP6j0H8v81nF}&{R~`!j!XT4smjEnN_IzJMoIkYBD74(z)quuBk<LdsfF=b@w#6HH;^#|-VD&BqE1V|->Xdlcb-5$OXjo=D8v~%0>Lxsy`z}70;vtsCa&1|MHTlLD8rWH9)rLVt8>LFfPp>@M+uu|Z4jd>3Q#-4)(pCikSKTt@kBSL1dL32r=5GHNJIUFIx4$#^uR;Sy=de)LSyOpJ{}=rqSD;zbE;wh7{$2A9X)|-!{=VL?93ctdI+^rF&K=Mcj3%aXqj}uon)t<j#7b<eXcB&7uzcha3otpKH@~_2AbVTUx@!;2cc;*eCyw6Z64P(tg}iC>+xT^`%qN=q2?p0^x|li4B+%uX%PqH`6d^ycRU3K>cP*8Ngrs5DLxpI2lO>3-;kPoUmN0osf^qRf`@Aw9Nt<POf2VebQx`7$M>rnm;dPowI-<BIN@SBWH{q)55X8#CYbkNsKi6b!aBmM(pv@-e8G#bT%(pvVXb7mO)#~{HYx^MvThb3h4dep8Yec}b42i7&o)v-A`zjzJljA!4#bEO_byv=hU@on_^M&P|DbI?2=LB7ZvkS6ffs_T?*q~lVM$KUn_H*+lG^0$pCK?@I74JYoED%=B-Jm(ZUufL%l&;Iv~;g$N~U6D7ly^sja%yG39(P-)nf;o)~8^=OAz08kb}|jrmQ`1<USGX&nOL7pVoH+)vLCU4LLnbpq{rbsj(njPa5ld3nzFuA&xKNI|;#rFrj{G;)ln<WJ!^3$nej2H=+w_Fita&(9J`nwJ-6(w$qkK1gw7(p<loi=!9I%V(PyFq_}HaP*j40g4Tu%BtqVaAYtZCYBG&_LF-Eh1vG&Vdxe8Se1jje*s@Ds4($AFA@d$6uKj<}CutKpr2h5v@MV$G54?}yAM|rAPlu9E8E7n{!k3XNR%VKN$e>$pS>IK5YYpx`4c=<G<ZuJKAr&;AOaG%LS}irixzMQy7j`_OuKOihEF&$S5zkp=<6?cbW12;~j_$n7W=HDkX@{+5uJ}WF;`Lv-l@e%Zn71plrW3U9^NATm*B`gyxr%=yQ-$*;0QHdLLf{g!X8Bg^OHN&W%8%!6x+Vu2HDX8jy$>}|!NmBL7|}*t8i%e-QM`LvR_41|+)j(sNMmZpsATj0G!fG!#{?PWGL=hV95>Y9jYeaaoqA?e2PP2sL4g!ox<&yiW`u0w*mDTp<uvFgo}Z`m<-!epD-7TpM`0pw@6;3oAF=633|nLxz-<Z4aXryLrh3g$O$UA4JRoa|d=0A;>7E0=HViX&T}yO8=S;P=x<sz$01w1cV3UclWy&KI5o!+|eCRyL>MPp4T0(H?=L}RX`nQj*%S>54H`a@LHIR4`Ax{X~gr&RP|Kd*J38_}m^+2lbuB>@Ln5)O+uHQ7VilqpsPMoT1Na6$B6?MI3MOnULwcTw4ULqLV;>Vf>n8ie{IYr-9HqBuJBM6Q&A_mabZue6bjB5Ho#oFd4^FvzOLrS>Q)7;9#99R1rKUP`8SjTgy#?Tw$aTCkHvUN8Lfl3}7@5wvRafC5MY=LEdrCajw%>-;ejtkD16&G9xV@q`tXfEj$Ig*o?uT5WdRd9szByI{YxSZHsUpw2vtePvx8+9tOL5H)se#4gB7Ur!`+rl8uE@(w<7vQ+i1{{He4V#4s9FGb_U};uJ6(54X$o`K>BrJ<~?ySV+U{UB{Wuo5!P268~=Nl-Qz5OVGI2<ms^X?`iDi><V&=*`*lFNs{`dHiwP_1wX4AyINIYdO>uLV9y@sSy)h-w}{0hGH)?t0mKfH?TsOKNgiWeeI#kYiXfYz8CBb>?|%JXq%KMTdPzHW@SPw(wkGpUN03X&NXC!|EfgDW|sy!HD>hz=z<@q?N%uO-oATdo%{KM9#o$GWk&GFyWh19d;WbA^;crqX4R?!-io2t_O&pE9Tz>y3(Z7{4{ZrgS$*_V=Jg(kitUhgV|Lj1V)THXg9GGTNbWAbVg-^noMUhY=-V|J06Chv!oVGVU4qO()T{8f9)do&lOcR%)r*EjkBU!jqrl5_y7qeABGb<7QV7WMx;VF%q{n^z@Gm`3znHLDBXm)Ge_|O4rBjZ@39g}XbQIHBn;WlXX07!yc;40{U+s3lTa@XL$FA^!0PwSRqf@p99w|S(Bp?XLR{Y*w)lIfj2Rsek$Ln~n8@$R$kX_K=<WFvw@Azwa!8+JiaLXr#8c!LM_T7iFwjI2M%NyB98)zutkpZZWK26(gyeAoi|BFX4Y)AKRvfr}aT9%fi-|k)rjqCjTS6#HnMEyL9;MDLz;OJYt+*Td1ky-KV~?BkMpp|Rr)#YeXqOFPP3%*}n|jzc#~wV9Mr-6U()_$b)o{l-1RFsaT!7e{7SQ_v5r~jtf`boABI(zKioXwnU&T`sPA@}oh~V^@Gjk8<DAfU|Q)Ab*os>a~yhNxd|Cp85%FvD3O|hIqI*1FUGZ&2^kzny*Ff}n1lT;dYB3$&A>cdt3v1v^}Q}$Tpp<3v1N&Hm!U)3owOOZ()*>z$EbXOJ_FkBw$&gGLv(0w5{64>A2`pzV?=AmUnVAs?KHM@x<-M}X9>5~*siwHmYM1_~j)>-LLDCHqjW1hr_4AMNDNUw7ZUN8co7JgbJiN<Aw*zw>R<A_S4#d|G13RE%)*I5Lum(ph;m~Kt>eCHg=&10A6sFC>UWtJF1EAhkzB8Na(Y*I%PC{P|xi{Y9F;wMToLD-)CYCNa_kQ^43JP)=&6M~f%qi=OyPQ}7G3Bdct_;dIIxiQa&+G!qv>5*jdf0<j3(JKapg?^t9NhJni)s7*}#&6URPCJk!V_eN#5j33n%$#oV$3KR6uY|L^`PV-^fhQVx1gjA7^Bl{Qkog`i;NZk@)ig{5I9qUt+I)P>e5#1{?U5WcP0^C@7e4S61xCQAXw8PcWd@Is?VuB{>>m{v-x^Dv{;|4DiVM)6AWy-d%ntO&I#p)%0+@r}w`3?z&v9Z>RKC|HEpUv8Lzwcy#$4&3O3vCH8AqCVEeGil^SU@_6}u$Ne8fgqB#k-bM8l)Z>irYACJ{N46*<%_>}5vG5Re-F+$;s{;@R3`_pD{kq&}Al$<QPClTxh!Oq|MXlzFz!7+Jj6$XLj?5`8l87iHj9Pz|iv6qL4-FX)p8!4~HgHRVir@u6#QuTe8T9KxS~C6HC)%wi`E>Hi79-y$xM9Y)QA3~S*xVs*(JuaT6<Uv1r4q-sXusHDpOo60~8OjUDw{QKuw<O_q)3tU!V`vHgybEZ8xOFlD^l3)&{kCMIGqwwUBtZ(&~U@G`dVLw(%EZ`tTqPZ%TVVP{mO~ug_j1(>C7Z+;CsXRmbleecCm1B#ZJ{F@fPA@}4G6>B+j7h^l6Q^b#mWy$6z=2MtCRqIeMXy`{-U8i79ZS;|sPjz=e-x$VUayYb&=bX=QqXqgt>Qj5URb8|2KcZhX?*;7`A<K7nV?Bm)(DhBL*++cGvV2;ij37@dgr&%E3=$Lw1i9<rei;+N9W!wEZ--9KfG2J<$15iBBgZf5ihflkoj?a5G`W4`)k7Slf9eOq-{iCA{hdKEM)t?a6nuc9M>J4A;d}o`DduH(-7}?m~6V!b7R@`qp6VzD#WQVRrSKg%vxKB*hZc?GQcOxA;&|_qX~<5Xbt0N9F)VHW^n?9wWi#%({@mmH3Gzb;9gw;0aci#C1?*J3Ay2erSsLlWl2bR4vIe&GX4(oZ!(|-%T&Y$^Lk#Uk~BTtd1IA|)Kp}xmrnxK>u22uK8(!DT{;^#ZtmZ#Ry8&A|7mpoi`Mj|b%0*>A`Ppz*=8fGcp<kj;E=pQm2l$Q;g_T}g_<4^`IaLxxa=n{$4Vy2NDr2VZ>t-~-<B+UW>9N(0zhNgQx@;I8zUqC*&+D(nC`jmdY6BMgOK0q!{d0vvLSnxRp4eo{xji9iu&(V{a+qMx8UB!%}s$09D`c=zzHUu#Dr%&T7;m@CQ_KQ+0rFYuV$X5Nvh_qzrYr^V-T$wQ}=cd+~b8T!w*libn>{OF~<zaHZy&aaiuzd6^$-UPmL@~HR%f17~(aqnd1)tQaF&$;c}W0r&s^GQkdd6iacsC(uh=%e|M2biH!_ZrqB<Rqa624eidy(Gy3hx5pXRxHurZ}9QM)ycEjCnTIG=Uzyty}oZDFnrT-cjDkND6kVv|--ue(1`SnUEr_}&YV7v-1mX&mv%OW7rWtWLUm*&Xd0x!3CU^C4q)VYx!d{PK3Ct~5RT9o*w3iq{uHv<dzu<G%gWsImspP+@f%IPy~Tn2Im!68D6@4u6N!mS38S#Td;iIMBgh|)_N2tGmdF}{W2h(lQL3ESyV5ydb2=Aj0Nv97mK6mg4Pi}LoM0kQY+{9ld&TJ2K`bsOX8UAgNxMFa0es5O6D_51;ZA3oAq)2UW7b8X=Y#lpkSJR{806&`NB41&Tt)+9y)-+#b<U8E}KZWjNxl{J=$wO9(FH&f664(5i!1dV^PRUOo(AvM-c;Jp#?6`sn=S|8-=Bho0|xl5_fBr7L|l08)leaTHJW@;NViU$E$#0v$mr_Uxl7ebhDPscp$<)C9)kX1Xu_kB1-37{ln&Xqz}+lq~a{+Jm$gu)y!c+gH*g$y7`hB42Oj%zc7!eTDGDoP#P1P0Ecs8L#n36epHh-eiX*%K{qj_yoK>jk#w4%$%i!2Y8V4_H!)Dud89T@R>GJcVp+Jli|dAUunVgF{fFX;9Wke#eCeWjrrn!nA{3h5uawXg_P{WMrIivTE)!Su#B$dL4dMWTKm^JQl7ADms@B6zzhUabiuHbS)_q56EtB*#nrHV?j8^od2t%OlNxz1D@0b47*W<BWRiTq+bxub|s4Wr3d~Ie@7p_;-H6#PdUh~OhvXXtbqNbkdZ-SJj<Tb+mhLq-1qJC9>8+J{QR1(vNH!njsiNk93nvgPqc0Puj_c<=>sr;t2<7E`i%gZfYk8%{Zvx~sp0kemB;Jxg=akQ=j$JVN9V7-n?!c^=F81(TSD0X|L=d59|8sf_5mE%U7cy#b#2bNug<clCw7<Tip0*Nr*1^Q@C~zq9L#0ge9N1rL6>z^7oE9lV!2$pON^Al=bT3F(oS744)$_e0ABu>D2zbN<8tBQ;Tez0!!dqEmc-;dU8MIF{$oHK^YP|X?GZg(%bLe?VD7r^!QQ6HaTk*lIn4$KmmN-MVX>(!9zuLRo>*8|WD)nAU!E=Z3F)k4#@Sp0xvq0g+u+9W-l{E5I9jDe4S$@u%{fhTNqe|Qiw`+ZXiXxGOLMDgj$^}l<ujqJa`Soj&xgQ|Un<ZC^ZZcpmo`&SxdNhMx_QC?2n!VFlmE$s$;$-mxahz#(nSxZ6-Mkb?v$T5$Xg|@GX9O2A}D@{m#|N>&Z6WeSO*6~SRr!IU^W^|mYWwq_q(6n!GRl~HzG>S{3g?__l?L{rAs65Wqf1g-uIYF+rc7DX}RUx`3-sD)aH%n4o6ezKs5D7<|^EsCIni6x4^^z2XGLcKuC7r0pnKh$v;Opgk`k`2c+jcp2*|jJ}l(MJ~2#gOk$M>VWNx-@9w@_CNpWdv@ZUE<%>@Pt$9XkF0r}tQ6wrB3ZS51IOYRn&ixMz6A+d{L1F(9#^2NcScdZ~O*;xgJv~(s`~aW<O66rOdO7okp4A=Nz2pDE$X?0Xq)zLU*Gh*7k4-;(Z<T&hmCgpH-#aBs>wK7pQNc_qJ(VKQ6KR!$FpSR+0g<y{_?5D@srk5is^X%x5eofNv3B(jX^)O+Z+ZQ6{siLUh88(Za~)5Q)8{l{#3$^ray_|YROXF7xXtT&*Z&iS4t+ZRmm(Vy_~Ah#*@N>*q{^5%9Bs^y`@epvT!sD;=WgaaJTjJLd4q<=*X+5-zMizQr&Yv?itg~~ImbEuy~6pNZy*~xX;ygBWtp9u&5N;myv@BqpRZM#<fmr#$051XvE&ZOv-C<6(|?LT*#l9L(_|p9b-m@n#WHs?mYh3!^<Z5+HM`m{;b1t<X-@Y)^{$JYr|>8Bja!)5IR`zt%iKe)W4VcJdV^iC+z|~FPjZJx#yeAafIdG(Wefy39hXbgW&g?EFFlQwbR%r2LXNFg*2+q##IdpJYpj!MiyWzelGl-%sL`;J)>y%|HEt0}25ykLOwF3pIye0_AQ#7=&!27EGKOJWKfO@|vof5Vge*%v=g)`B6X&n`D~<hd%$&%<9!6>~j>!<h=tVAK^nAzQ9KOykG8H-F4|+R|-QJR{FYEFNYB&ew$Q`rmCI`MpUY@H0%3DjctYUV#%lSQ?LohT34DJmliXmFK2rU;gZWT)9LcbWh>w=vr84VgTWVlfE^<e9^eYl6U6{0*;C?45!gW~=eyg-14j!K4izu*LX{1ZYaCw3Q3^jzMy{q#P;_a*_7q9m3kwQp^;T?TRM@aUXeih55upT%Ongm+pBdzx07VDiG*R-RAJ(ey3<r7H95*q^QQR@u2e=>D7-&K`$8P&~7{PYoHghc@KrpJn~}U*$%bV>PyHfM&k=QUIi-<3V6+ygvR{vNB3TLz48g;9Hl&{8!fb5xu`!i?^pXYO-Ou;VUQZm%hGfLb3a@EZcImaT9r_va!r7XWW=pwP8*F3TyQE)wA_=2LkzZU6$ra?0+d=oh+k${N=U|eYy<d-GO8|Z$2kkmRXo6K8r}4G$!fSWl%@QVlWfWm3(vgTJz?0QWMpWuIofibS_67hlc}ZN~??`(s4vQS)v;v_n+tlPr8ehrz5v(T(o5<5}^}P`|^e%MJ8&>NQN>ppo|=nGkTJ=m9)mv-9`Psy<SI<4yM=DSI!kRHSbl@>io5|d%qOBx||vIwY7S0VyQ{LIAcWJN)qvWnkkOa&WTUbBTc!N;c(i$Qcg{Xtw!_+>AQ}-=%4cbN;xta{tk5pCZ$G`@uabfC*&qv#pR5~F==8}Pgh3I^b{xcZnu_0v?<jeNmZp7Pu|8Cfsn1*+Q{afyh;7F5!2$WI!<!Ba?b0RRyE=il{J4R*D6elCbg1^HQGqc2<%H=)trCLcluPTpKwNO!Z<#)GbXG+0tzznzm$Z?OUNDvD$yxogXsk5PB!9F6BC6s!2|09!t_!U35+$>2_X@ItECi6aU&!UK&}i9V}eTdMmz<UpcsO}GL%{+jHd~R%E1Pn(*&h>gbt5u!cGdMsFWmuCkjPDH?TMuf@4t>MVX`s4YYAMF;hWjeu(-L_-(}32%ci1(^LK}z!Ss`;UK$QJ|xgUlY$Bke?fG8TB(X4f`e1kVNwyI4?>V^2NQ$IZv_rMBY!FUzZlm%QG?})R?QhZUgS#f@4WoY87>e-Kjm(@#;wc|?xQ2OXxli<xpv93pq?^PX*JC$>HkWnMl)HSrM5I9iISE{M0y!Bly{OhTA-ED5+(ioN*W0#t)9~IqFYX7<Rpc2l7hQdX8Y3{$_mIO=c4<;DQZPCZ<Wzfa!Rfp973S1sCZ6O$@GB^j4fdaQ?~+3r%5fPjw=NmRA4~{63U<Jy5z-q2P4be9pt0S7bMu%ZN#w;mi5aUo@-jpAPcf4Wx=DlXFY*~h1co;Vo_(n;!9on*G|Z%ch8Pp!h!|lv66kaRD;neBYZCRJ0>yCLKUQgMo_<%8al2tKMN8L*-jG&I5Ke9`LFAnmZH<0v?;v+P$Cx^B1A<11O!k(fapc@;!nu^mMF!Rx(NQk5`%=04aiwL9V_dMIcpSK`m_6O#isvc4bm)i$h;||mE2n$TU!6=g&39aA9PW<B=oU#3Y?CpM3~vR5>N!gFaRJT5Qziwcr+S~LL7|*f5d^u(@o6<OXQTWI7LJhhb%A#83hCeU?2z(07RkHkTsf9C5P4HO?}9ol)*2Q4misiRJ^3M{+Qt}I<b4evA{<3nZAXSUqH;&zlLp0Nl-rxsNGK4Jvnar*dXAFM{HBc!k>YmN`drNKKss5h>37La}VP6i1flN(A(|)L2eW&Q)IG5XNq<m{~WrcYHBXW*Jf*AJJz-SM=WV);Gwm0MCGt`oJY<E2}tD7n|k&2zitS#gPnVw*UjKgwm>-}Y%+7}5)@)A31(Sqh2Vj=v}FChtXeVJ8=`sDfw^dTdD~Y;lu<!(xe&M`o6C$5VIpAwOC!4cbSM5}7^l8=y?OG>tXF(H@(CdPdY|c6k{ByaUoT46*0f7(nR@qL!IDb;dS*h-GR*FB8G+#w>qX)JnLn?Xe0ht^5?K~EbhE^&sOJQBRrGeolCb91g=LV<CDVWV4Q#P&!^HZOxniFc5H6(<p_OGyeo{jT{gykqNQS`@n#C8iq>h%G;Q0c`%@wMU0x0%Hs)>jZu6gHrZp^l*1lzRZoO6z~ndeVA@$bMg)nG3gw~#6k$S6Jg@ii8k{C>4!(;dusf8qu;T5#_b$r0xJ;FKsNN}UPRi{u~NcP+7d2Ka!@x@0aG=h=7T3JNfBOT19%h!%-Jy9ZTE9+!Al*P#GAd)UQ~c5Dj;X(N6sM;=+93y0Z*ViV}baK|q(`Q2u%y@KT{0Cr$4d7*@C5<{+6GKh<JUdBl5gmc_|<T%l^N*O+IL;zfCo`xT==LKtfF|iZEX+fG*zFHK|a))6yDf+&7v#Q@Y+APrc6&`%NPMis5mg|-Dy3QGi(ef~%5{bTC&YeS!&$GClcx;^^`+)fZ<$E|4fGB+Bq52cxL>(=bNyW#I{RGRo2pw%^Z(-n{2$kj#qOeN+a=m%oT79==<z8%kSdiUliLfA?f}f&BmcbZ|f*EOkLs{5U5e{BeV1|?~=W4S9<>tWjd~CwqCbu%mqZ_3kR=tsY$p>=mM4m0&ljWlpn6hlC3+#WZ{s456EHs7-Q#h%TOTkO5VbC}M?VS$#z;uy_Fj?M5HbL`mm7uH}GY2o#8SHUGnd|6Ca=65b)*8~Wq!#<bIu~D>@=9I~8#LMrNpWyvoPnR0+sCldIWYeU3i21f;VYH!81)|{ht_d-8K)XMl>!FU>DgDMZ%hv16mm@%z$ivtF4xC7O)NK$ItF}{tlJwAqg0=PtyR9S$EY?BxB|&TUs3}gVI|ER(KpKDMHCW?k_yHVMhMTSa0E|1dV-mj3CsxkUdueS#0=gR=Ca6^UquIx$_VXZ*lA)8+3tp{JU+!%>oKsQgxZlhQ3HD*N_}5S0i`FO**_7A@D(~rseHWZ-UV6+zRuS-bY?2)do<xTH}6g;S{hA6kUVGLyR-4SOA%0EVG@t)E%LgcnPbR{&Yg8`fcl$&h)oPveYndG1?>^|a;kg20X-yEq}&?q)sfJ6A%}N<paKOgXp#!^B+}xWi<2iR15`g6qf81w9+idRl&2_QSjP4$#DF?I*r7O!$!;XtyiiS{E$Td88L2tkT?uXHj7|7erVKDjQ-k1cBNlPP&MHD~I4ruRud$%{rw~Zb&7T5ng%4@ZyysA+V4Suik-QedDq3pgy}snu5FHKJbZMswk*VI^xae^B^}EHOqm{DVD7eO?zi|!0MR8m@JR`u1v)tsa-x3Uc=^yUm5d27$r*yD7F48di295LcHoZ-Bi^(*X`a0BOTU}7fssUAOxK+_Dw5jDrfFPA%Ncq}OQ{exDfi2_yCq9+Qsy>xXTK%X)?|i~pO=Y{9$iW$fySjOo6S|18EX>>{Xw5mJYZYogKOZ|<3(Kln_QFn=<8`=FumEiBP%w*%xL4@LW<X5G1Q=JfL=hx3e_6l;P%#D6Bz9B`E?B4I%^LABEdc^g_YF4zGReq&+7|#a&9Sd&a53|BxvJGol4Zj`X}W1QPtQP&RaY7bR-_=J9R*f3`h=nN8-Hul7-;h8<kY5^w%K%B*47b6C?*ey7a$2XQ!gf);RgZ)IifET18gOuz@jrWz^x8aWjH9%N05_zbP<*x2Mtko$3nL=*xJMfa2mZEDg+0QVSE*0a_9h+d|c+|fGvnhdfwh$4Nzrc2_<=Rp7U<5%S-Q9DwpQPsDs0HGSengv2v%Kwjk0;Xc*@?SUcEBElcYduOC%<wZGM{0T&KR*_OZr{(1IqX-CV6JBscHmRpy~;y)*Lx3bH?3U%V<$GYWm-!Wpf!AWK0&=nhuX}EzRQU*6X)p*SH76dEd-t5hsl=VM|(A-?alwescxx5$hNq<+VqOA|sAXIoNDC8UIVN5lG3yC^zr!0o2?3VN_@>fgII_siLdRtMCO(oZgvO;zTY1;zamwt#|Eyr*|y%X2l6yMx77uhfy4qI-pv8#p9z7|x6sJqD<&{F9+7gFW3N{3T?$+@X0Ms&p}aV%mE5cQGOLzr#dwhNO@KQ7?jz{L7!AE<EY(w?X}=N}qukQQ^XpMbGio@-$kxVTY<r&@VhJ7!90vpUN7NL3GIgc|l4h6$76d|m~^@qz3~wd7B~F(QTH8m;uj04i_~-Y7p@1a*|o)Iz(|T1`mv47CGv=05CvWeH6+pXh`F&^Z5D+2J2$V{;X5$ZthbSZ|x4Ft;IrRI-R&S+(xXNO)~!&Oe<L+3ybzW8qZ(<sBpU6BgApA%EnA5$PZ{5(HYzr*rqOR)r~k3i`m|xfUho2121TFnRWweraW=BcDtBR59J*vcNuY%+M|mmLj&*>?57P$t{D9khpl+r-LrB*?9SZcKKth%Gd*|xdWERN`EP>*!Pkx>|a%FXoRV#W|ASGt%{_Qq0>64-kQ%U@8)ZVld(Yksr#xrW4sB5NVOIacogiIGoGrBE!7Jh&4#0E0n9;?h8Qf?2#Ot=-{ZV4FA2p<Cu!UQ)jUZpLbqHB`Y!l5Nk#5S?-E1S%4rRg+ShmNj!5mb!WdbOi!bL6K|=n4U=|Pyrrfd*HHMEE#0$kzjR~SnX(@@~c_yGly`v>k{7BMZPrP=v382i4Kq559>Q|Z5HjjE%v7gNgRT4%I&>bF6Weu2w06G)j2n&$@y$%jTk+{~#!jZ&dRG`dShf&l`OjOFc>0VFDmWb_su5?bdEd2yp`dZo5t;Y0#wW3$ApE~jX+<n?Gb#@4GlwHQRO;8f8{N-9>PZ&E~mBKV}x3GCv;Egkz+-~?Sz+WR8n3&t=f}0Uhx=losz4)O_%x!<nOCdDE+{0VSl4Vt8sacto->>?G%^?D;c~h>gyt=qDQaXE4k=#P19`UM=x}&Bcw6$^xjocJht|7=uIUTg@r}R&VK1DW%u&k5|SPGoGI1JRT*oerc1%3<)CY?X)s+-bEDifQP9`F~RwN_z%G?fr?rVR;6SiL20DEAdgavM?0)%+Vny3A5UgWWD{)nI(B7+jymj8R)Pa-5U;JDqW2j5a-8U!BNvjA5dB=5IV?yM8rmY$*H`ScBX{Nb)2Y%u~Z%gzW4_lk~L#vqgF@ZR&pne`%`wfBTRC_e;xf#sS_-G5pw;gSpHXX1xbDno9s@E~B|iC7_6w`aNy$t~>Uw#^T^RPeV)*H1K1{Kwz>iZ<v|oD%iSF9_Q^RD&I>csD$akDX|4FwC4-u!gY9tZ69eapyuR>M^)XZs?T=3QSeDu7((ZcM)`1s74MA%AwNM=0+%NOzJCWjiIX#RYeB!VN_?(L!EPN!{_2xK=vzz8`cDa^psD0wUPp$6%eGQ{AW&Zqxhzv{7~KV!BAi&YqcX3stZH%Ef~c#7_XPnt2;HMtiV)`HMf?I#kPBps(p!RoZ%C=A@n2@43?(TtYhldAXXl~CJ+l%gne~_f$#;_TMlnT=Yh_Nwb|J@%c?vA2Gs;`6K@58q*EW325I*`K)ZAs7z-c$Nngo>UG#f?c+287ZPOZLtn3WGz9fce7$M23d?vkxwd~^Bhg9T2_Ko#Z1>=n2KlkIcOYPGu#4^s$zy!r|SD-l`GhB6_1B*$li2u1E;(M+G6r+6Y*ouO>LZlZ(x=jRdb@wmncD_(b8wqEB~_#6a;TM(8DGiheK9VY4xsntK=w{>5RDBMlaS?@W0LLLl*o~ft*_=2lE{jE;filGQbYo0P2(F;~-m)`{ekl@L(h42%8cqPM3OM*gHdIwJU;htbnsb|j8g^BzDc?vf0d<t=#EQ=RycQbLL;fWvq4XX(5nzrNLlp()L{dCht#E}GJQJ+4-yZXVtQV7||lhnWT=WBrz+*DyyR(qG~^>f3^JIugPMHr}>Ug9pkcyq2XNH_Q?80!T(ah779;l;@vqt1>VX20H<+JoJVi-KC!->JaY66=58NxD+k2xA71JQV;vAg!7?R>Uo{O!m1KJlpz2xn13{lZuH&GQAi1VlDpjEX{%4)X}~=t=#IK9CJ=mz_Nz_-Lf~6!SkJ7QHcsTX4)OZBoP|+OwESuDxm$Cm_!2Yn?Sqru+7G<<eje7<TJQg!sl?MeMqb}$%{w-D&YS(JsVfC%coJSIxM421wUzo{(uo|ePe$aP4*Gd8*CfJ!4REi7r)NXyJin>0Q_C_as~&p3&H{G+eGWhx5CF!RAvkN50m@L3dIIUVh?p~otpN|bV@N6d-g`f@q&cdEo}XeJw@FeXy0f;b}rZ?yu5-n@idrvpn<*2H?`|V`<U`HO0*6FjQ_dk#gxz3ndt{vTIqWuCMe3}W%2^uYO!~-cmIxWcP@G_GTlNTuXvVVdM;+42Ao6SG>(gQN1T?S;9DLW=R|m*kv(|;<nAHkf{{5NeP3QRHj-T{;+hW@K}nXBMOXAPZkjyo<5}VYhU!i<4)k~%9f5M4gQGy!Arwc0aB=c*$6|xd4xhcKW&u1ByYHSK!%{8;KnAq`$+g4*>iAs0+Icks{D-Qve)njYNyaft)69&FXRI!G_^}?N5OW*1CM|}L+c0R=#)5ez7N@u<Y90%>Ax|;DE&t;vWdzgz{72&e^wdE^r71rppl26U=6P`<e--vw#nltfCmT=bIl{<GQA#L&K5e!O!;Dju>ty~X6W;at=4g=XG|bNXg>|`f8!rwD<M#YQ$zK+MuSLSJ@a0A^ta30U`ZK`hcla?Uj5Pw@QJytc-Sj*H0^crd$B5QZf0BfWjqf#@r*P%S1vts-goiD$HHQfx*(3sVE6rxRdmzy?@>)hdcE#@y;busLZiJFl$N)3FBVvUF$$xebz5!b2RCpaIL-dsFHB7|NS8csT9H;q<ayPnda(1KuA}br?iL3*x@P)1%<q@>G4F=n;$g6a6{Sq{Q932QLHLI7%*P~$H{1w-T7JbyPB|*y$0;k!eAdTK0wDB<3JZ3jXQRj8>Gk4Z*Kk*szv2+3An4Y^Ilca#9;Fw->CDI_%g#imFlD|A$Eb4~T8nLXg5u9X2C_%YN;P|jv$JDlY7~-*-pbrqJvKEpf!6*~#+LY{qhi^_HX49ZNX?(xqgrNZA<ZE2YMlkteZ(6@nz=H%fXG-&8phT(i(t$j}>Hv)ZU5v^~tz|No%nsfGkulfKQszTV{iE@V0bXqN%0zFT*Kcknx2AKbYl(i8sglN|IQ4MszC42>`xvrh#9uagOh65Drsa;Ti5uN82req!=-)+L4^V_A4`U;naRYZn5Rs^+%16*h(LIRpg-I@yM@gU{W!d>uGHfPj+lvSU2I>pMi0m<vpEO63_cMQ$#q5xh{UhM~%ZcDXQfz$GFjs%qD4~<Zs}K-i(Bte3?-u{ilNk~p7aEg^wvof^!!WD}pkb<uw*}PX-zHckJp032=VMA#ItqL}REv6`sjO%Loi^sxv}haK+c77SEft8|L#8dDw(3a)NIeA<-MaZ<l-ltgQSg!kV$~Z!FX;?}ju3br`zIxtEKGx8X_Yf*2jk1;Qf&XO+tlr-hFgnuQaBMSEIlE+`8JVv`>Ph*AObw5Dy(=UQZ=DFqvc<7b+?su6N|2gi{l!m+*qvY>13gQI26h_Tm|E_Y|MYoa`KZ$Kq<EqVo!XUj9}nda{|&BMWVvC`(Xq-%J!s-lS(o!aKxzZ{l$-z`#r|Xq)(!tmnM;2qVhA^ZYW9PqrXmDf>f<uC^(3X+m#894MUlJ0^fPSCyX`FOnO+-0!5qBbt<B*;qY_$RfJ^gn<rWJdj%p<4Ys$^?Pe&Z^Y0+Q7>KSzB}!|Pn0l|HS(gt!`nvn@lkR}_6;t8ozmqH9miBM}CDJMrB&-<#F-n^*cja$2e(;;QH}3Y0C?PjA6PERYSl;OA>kcEZLIt>ZvUr(ch=A!~EoJbFL8I{|XEqLon6#mz=-^U!d*g_avL&blBl^%BP%p^KTzlvMYEGt97hhORz3?t#waG>6lG}_|)$~BqOf2e|LA4%O8XCT*W@r%B0;G5V!VdG`U=dQvRnhIf*Vsl9xm_t_Qzm$-tFL;^A&+)#=$x_64@b>cNH(TpufGA$*9E^cEwh6=HcwzPC}~cHk^aw65^cX|6`_lNAJSRpE8SUAwtOXVzFxMt<z@v<+_W3>-B%CzSzu-5<aZ#yfSnGf&sQ%Pg(|C8Ii*6+9H}S~-;taN!cM17Hjn`(`lM42ka~*dravwCrtGoV|97M7-Tqp}0UIJr%+wF;N2CJQnEIvVjv;7-b4YYWTo+oh7i@x0^=OkI9Us24BMqosA3(&TY$MiZIF~n{b0A=C8>bZng)>BFxT|r{9v8z7PYv8}_80vS;Q!Iw?n^7w4>243c>h|_2t-)Y3>eZ@SuDDS1efPY+O(Issa2<@DpACVhI7X+(9@jBq^!3usUUD*Ua}4;L+~6}|EEy(MFd$yVwKn;6QXaT;M3tV@e0>KV9!zvVch8(^6HR&ng5>R=vRShNeu%*-9LU~6lD%{b)%y*tgirVylqZ+=3cEk$_M1}HmeW&VQRRC{y9yz;@AX0K5KCR(=o3&qN#Y`jNH>?468!tlQ#9!;jyMRfdVTnXTO%KfNl+@thn0<=;Fshxd<X8S5%3N?MVH*pdzyULg!msfeJrWv(Tv$?|>3l?5lDc%sO^F)39&6T9MtEzUF(~1?K6hT?OKKaG|hl59T)~sjhk4oZ4I)ziuXvG04tVbf!|EXS;xcCV5D@n8-LRQ&`lld$zE?%m>_XkR*s2ft=I%2nA;9HxC(|<KWA>;NcZDQiP9=l>q=&Q*qccrhY!R6zi<**AeL%`fMS3+y?bi#-^6_%)?gp73X92j=&V#!v$7*Xt@Fhg0~r^mN}EUMbOBV?o_T{??z2IhD$3dx1%(Cu+zHkaVrNjLXc<uSpeJA7*eJ;E67et@c8H&jvQ~$lI)D>`;vs+hLTa5K;s;gh;z4w&@jC0{C2h=@b=)4LIp03xD%2co-VD>dkF;g7y)Y8g-V6t+HIP3wHiNGuLR{-<d(UP_-LVlMHR9!&4g>~vx^6E1UQ3Y37)>!j7m(plJ@|kSh~>FC2nk!?$J$*;@E_8ag2>jWEp#(W%tAv<}yqT#pkht!^$|l{Zm#<452OSca{Xh0|*yJ^CAW#83^PR#&I6*fANzhcxCCFdP+T~Hq=lPfiNxh2zVYZ{|(pq+Vimps7no*RbOY<mn<=ie^F^0gO@<5rorB@^O?+XY~7O4aKrF4A&^z?H5JBrFnZ*{p}pxNUgoYqxcSMxqh`$;e+IW5Ewg@9ZXCvJgdmL|A74Y2MhT$&wFFcvYb^NMm+us=mG}XRm<rO6TgHJ3D;9!K`4;lx^lsawtp1Me?B@`A8Y*A5L-ugZ;^U?4tO*5LMPdL$ZhAF;zU28b!DnS+TRH;aO&UeA_@sInS%eP*qr3w_T1}?S2MORvOC<Ep#)`fMp~2Uz4{GP*Xn)@vS@}@NT!R=%8YyxOLI=q~Z1)z|AS#ROs&3jK(-;q?4H7y364IWcgW)F>5{SOuXGTTfApRRxT(LH2>!h12v24eo@`ofIg&*Ov0-b)_Zc--ZTU0Ilsk!+!zLQrD>i?>vVhC}g83o}(1Mov;6>Z?mMtK`R)I~}+G-N<UE5ZIT`h=jpjQGacIdP~Z4IDlk=RHEM)>t8Zex{?5GI}glyrsH&Z7(<ynR!X`1%cd}eB9u0QEwosdOO8){(KA4wtd4^JpcdHU7JqKo?<b4V|C}c;yh@41jj!*HkzJ(o>gk2eBDtm#H0pWW&0@Yzk0CJY`e{zz;+7b-S5MhwnN?FvkNmbjn_RvGVK~jp56J6$RTC}9jvVcr{R`$vyNUt(_yU7*d>+Gnd3?G)<1rJl)2#9=Aj;qt}NHw!1;5qfX;*GA9)m+Y0eW$QkFL&GoZ_WVKJyxS@R3i-tI<M_3?iZqY)EnQ!xi_-qzwcKYk~Caei!Gy(@ATw`%^@7q>Dr4pAW0`-O9n9!J+?InGLZQcpasTi0Y-_j?QXuvr-pw^j04#+f3yOVcQLdUr2=t%JU<5fQBD8nzg209*%i!lg-m=3W-CNEG;bJL*@|CJ8<GuA|WjBQul$KQ8LW;y!16*lE7ZfJVi2$rVqU7=SD`7lwk-l!;DmtEn&n?lk$h>#Zs;9h|6)RA~DReP6Ka(#JFTM}KdLWz{%C&o^~^vH~c4lQN0PP8y)9u=pF-(>|$0T@g(<KF#FW#)`D4=fkY7u(=aJb)zZ1<c&voMSnbP(_0-x3l2rzC!aqAfP^$4aN7;%WTXjLuHOGfs2pGkjCMu&M{vB!KJ-&jojsy+HoVJhgeoN(XWejP8)&;SO*D~?L?~yTcB?wZ4<mm`f7ZIem>?F;hqK6<Tg(p}BbDj3b|E*FK(aI+N)itQWa`J}o)8SwfF!N&ETX?N7X_GQGEP+8+CL-m2unj(zq8B@+8&e^Q{dl(-n*5&vYc}dpz6j~>ktcR7+0Y%54aqUg|a-&dpg)j3G(yP*?@UKXe@dI$Q7s9We%{WSlvtUH2rdilHnc5{Q`&waz7Lmx&h3`KG!Bpjbyeg{KdQo-AF7Uyg|VU@GYhGU}a1yiYC9y;z6fg(pJ>#kEDgBbQ<@;lH#j%{-{NU?6|fOyQm4tpOw7^52CaOwTQw<@z9n5rbZ$y`r@p)k99Jc4Z`e%0DLQs-vH6EIutk``pnA&kc?R~I!qPl@eNOn45rWUbepv1aS1kUbueIRI44}gshh+1sK*zDH>snKCez@CW*~>a5kO(^+)v2xZgku3Hgir00hc-F!iG)EIi++&#md(>1H{d?qyvEnRD(PSIj2|x=$vyUqB!TI7t0eH;+%<sQjSJ&-<fkd<D9c>O=hAu+BwSY9Dn!hIdLUXd;qSOto}Ub)~B75Ci9$xH3dLd72xy6nZ2GrG<5OUYurWet9MHI#K5+`17VZ$vvUB$Pu(cV9h5+3SEeM+(|ew4l3cVTZ?4Ah_Lv7rt^~Bg*~J?l*Y+jr>S0s@^dYKf2#~iRt0>c+Q4Ug>GUvbN&n||J7nweojJ(VXIn#O6vQ)!`hDyR6pW3C9$1xL~0Q#JxVJZA|xKJtv5azW;Z`$QRB#bV@|9XpnO$6Jhg%wMj74Q^#DwdeI@Ft=jLKR7T?ZDK1EI0adQjb)u>V^e|e{&B)CMomd-mwReZ-%M>elzBszEZB|Q9oFyiT}IUwK_M&^7eD14V;jLx45k~JOOerpA)#Z@$Csc`0^U;ic0_u0jP~7z=a)G7M~SUU>dbVZVT1!CfG@Mv;*jAf0&w|XSG4P36fs1pnB5JpVy^u!qj@o@5B_eUZtAi^HJ)1%CRJ)Kncv=V&;bJ#X;;+zE1w9^1IT_r6PU*GVeCXLhzhcwa@)cDU8b}2!v}vp@ri!FdxtV=<)35KV=U@{Z#)(s+g2@aCQC{th4pGng2<M*GIr*wE-&?zF$CC`@hUP)dqgK_s>D6TXC#2I=x<@rZ8syWfXTM&2W|9Z)50K!VKD5(vSxRJ#m&K)ou`Iz=Dg@X;Zc@*0YuY;B?b-$ApHMgdOwunQYxY{vk%f^C5Icl^77{o+{{E&ZbWulJFlaY1)#H0>|P=-#jJE3RA<@Rm0742@^G>9Sb+S2CY8MN*$v>uiKc>S*{Ti&)kS)a<>&?jm^zY!(D7EF3wu8X~jl)YH%E6CGT*l#gKWThenKnR~Tatu<bYU%e%tR4R;TecOtnXn_0-(Ab=;U>Q21$Pcd$F+dEt+0e1h5YJGysx8)Z8p;4^CU}|yGg2eFIg){rRsjjDqQ2jl1%rEoW3r@e7fn!!~A8B0h0#3HsuTI=?&@ttHf$BlS{NT#s-Z#?$K`J?gaveu+zU@wyZm^0HDT?QI#pyYdmA-ty!+*49*$Qj-T8dPZ(sPCsVH1n+5xkZn5XIwP<M)!R;qK$HIEKELc|NBNaapTir#rJA@eWw5p~(}->WC)Qg%(Zv?8)&AEB1Q!bi#2tke5IyG?_r;-{n@zJqr&@<O%#D5xFluN{9O&yzU_W6{)MdSJ!se)ic)NVr)$7rn1@y^~L!ZII|FCPZ1<&24kgiiALLd%(?*bDU;#WuTK~TkHQKc+)#)6h^_MG6$7IBv1oZ+-=o~ScMJq8RefVx(~d1ot_<imdcsOW2Z-1`yC=E++bf{LJ-lDh=hc?}Cqpu<*wzEouxqKw`E0l4k<tzT*S2otL=*PwVGPmXT^qU-rR|AQu=CX20N{s?6#vK(;mhZu7I9VF9!^R@M$kd}h$RX;6dw+2V^)`cv08$dKx_f1#C!x@{c)8*>gCSg(mt%hevs~!vE;pR=IBWH$03H(_@-a5AZHf(mUl~RO%)3$Jm$rdf7p0eONbkd_r-}CP0Y^pvxQNWNhMA__K3i<xREi-GT3w}70pakFi%rR(GD0$?+ql1fr#dliE!I%3;C9KqSK0wH<x^N)QQr3I3=EGE?98AR*AGx!f>1=!cCq6Quo(U5erS9Zmd#q7MD^NW|q)q-Hd_4(uDk)k;3kcen>1tET!y2;VmUJQJK1fHz7+K{Xw@;+D$zlH&!~~L_-_iG>E%CREX|;B`PrJMoTX?VS0RB^|L|mz7beCO|*U68-K%11TrVbl_*e>Wroc~Lh#|X{{;6m?(t-mI2Q|gNX(MuMg@2#-!)*D`8aprE68%<PjkRU2Yy$#67hgJ?GN`-64IE7iJ;5F3r3F(3g1J_CfhZ--ye0qa<dRDdxwKH{1WVNVy4_aHL?Vx@5IX5y(c(e7B@<wFmQN;*L}A~=N(6$+rHntM?AqK7nL?@;#p~YjZZ_!F%2-llNZcDEnS5OlJZArW?u866Ha&u_XaAK{FklBlVK5zTX8<6R#Gut8-u6t+~>-NQDGdy9w^@%3kZnJv>eBhpxrE~ZU8R>s4&!<gziKjx3<HfHDkIWK+7IHEjrkwcuU{K2|Un01EU0g(28@8P-d5!a^Qo!asmy|IX{<lxn0)cC{R%ofh)K}Xp%IWM+BXTYc6t2b3%l5dy;D*T>7DIvo(eapEajL?Ru=xp*4K|^D_BMhGxGJx`WP;?&daCD|;?9XQA&vV~IN56{=&68ld2NKfGD3xu1-oDlCK{F<UZ74*Sb&-k|k#uc1JnJg^BK{Z4}KYh?j~Efd;51<fMc7!v}U#r#a`g%URE82>ZUzF;^4ywvRBqOCU9&VswlV~ZuQ0Wq$Id+dvwK1%&v@Bn#+{#uD@2pn_S%PdjA^RyH|c%>5_$e7hSz=&n;#Susy-)zhimn~%-ZX}8X9s>HHB_m?tZWqPCJIWW}rFa&tiIvo2eQJ@zSM?W90<3Pn?;(NRU@?ck%`9W6?$X!%wAduxR5K8;q|YQe;+&j%u8Hva;nYJ6TP^+|^OUTha!FagaJWJ&fnPJ;$%xJQNo}O%lt&W9XqROJ(&K>9br00TLiB_o&YDv*hrm7j=7sXvc$D_mW2#$JumQ4mWk>sW16?S!ZFlAD%Wqd|*gGEI+-JdMJ$SV$?3M^{9H3$WH3<7em*`u{5b$->3OxCWoAUP{37y}T2R6KodAd+_88>(olW=zp!Oe*0^>d+9=Sf*cS;^_p^X@T$DS$#uxDy|@a6xtKeiIHy&Yo|qpDMlOjqc6Bh9u5pd|VT^6f0$kiH<Q|REe=z1LNZh{b=AI-c)mLTW+lX;lW6C5OkXaV&4j49#A!doT(i@%BX14iJZC-%BKc1jXwTXZb(7NrrRTHTHJy4)ZQNrdAnBjA!*C^s_XUQPt*1;tl<%DoNh&OhhbHwjQn0|W4@!&8tGp4YkairkL*nji=0?v1V({imCU3g>>@$<jDRzBA?5echx#kD_T}M4V%Pu+qgaTiVkWH>8RR@W(nJPmHjFgm#5d80gqi*7R4!`()eS3!;^16@SRG|#kw4`<R@05RWpkU3JvZ<{HR#?PiW39qjaGeOxlg3cEjZhWW9`#xmH7HRnN?x}7gE?WZ#E_`(Ui&Ojf#_Ox0Y_LR#_g{jX4a-V#w8sjdU}@3yLKcEs8DrTtPpBdd5!|$nFvb7ILH>Kr?-mMQx`$k$a@!=hVZ_w0Lsu{UZ_-<=zZ0ol8@F$9`tVV0J|0!myuUvl8!@1&?FbEE(OK*Tj2TGr{48hk#-}911Cj2q*1H-@P|cU~J*F-V)hgX<knEe#{E`F0TiCff~n4;YpbDw0a}toGZ%gHjurd%i8tjgoODX8M;>^6K=DeEp2a;;F=;YH}5mWN$-=;{0>(ScQE&{-jtCscNE~>%4Q-6v9g?eQ9j1sWpin#T?eU^AIQt|()en-braM=&jPRVrO(em{+aPYPsZ$dylWzf+XV)u$rO0pL9%U(ducRKI#m&)BU~86iyY1}A`K^(knHsfN97$j{-Co2?BrA4m`+G?Pwu}i@c90Js_@`{!Ba9ByC3N;H3+sg;jg#D&A3OvDJYx=GeTOaw3h^kLrn;HNdH^ov~>{fkzO(WF)OQNXhoVY)bG!9MAR6S!;>KSR&z9@(Ohua#f?5{_cwN*oF#==yi$#GWC-3x=ZTeE;3Tu+OprDc+?N2(+@uAQFcRz*w6F(~up%BFc^2=h#g)a@z~(Ug(SA@avCfhx;2_Yc0PuT0kwVc&1gSO7FasP@0;Nl1^zY=~(QnT3PXTK$k@zaOMNpz=?=j`MT-<sX{dZk|01M_72Mgh#ANvLLifl!3692c`$O*z+tzmto+|(a_+kQETF50-~6k=wJ;ZXZ%qfx1F+eBh$8o(}4GWNx_*p?ZTyG7g1(yYW6v@xDL-q%(`j?n4eGB{GN>ns<e(zZ7Bbd@pWJowz}1Yb=K8utwkR;du&C>?bM7;TrDA{kK_>?mZ>Rz$qy-Lr9>YcqX*Ro`<2w!RG)N<Wf{ObVwBul;;;b}p!iC)p?1y49#3=6=_EfuE3RZYD#{L85N?zt36}dFUO#K>b=k+sBj}QOzUuTig@0+Q*le+>oQu@dUjG{7Jxrrsnv5pdN|84Y{mabQ}02ZzrhAB{&lDGGjHTWAf7}G|s~ofU=BE79jjjm1%^fW(<+`lULBAJDb1!IaHNChF6rDCLN>X>mQau&d{|d)(0OGbibW5*Fs-_vcK-v%oeTA{YYI=$@i9Ei0`N(KMzDhsfn2efTn{4SD*NYQUT%Y*-#*;)RZ+vP}7YzWfce=hs5xfQj|HAXDwh~KXaS<Jwp9^M8G322@(KaIg_>h=E0yVM9tmm6i1!|o$J@k7Ejr;Y@yD9xdm1vd?g`dC7s;tP=5e)n$rk~Ydl<{HX%PcpBnnf7dL{2Z5o&xxXtO*y+pc!u!1k9#q9<~Ox>|UlX=jA7+g*XT(+t!1dm(k_{!2=MIYk<%GYw`Re@+`tjRRpg49V@B^p0Y({hdaR%a7tM6lq~2MK0()A6OIWJOxpnRmL10<tZ9D=&-vjiQ}_5y2qajPtcTHC+Cw4@apYmq*RGYNIO|V?WXFO;<mj@IbphoXO-+rih$Po`O|{SESjNXz3Mb>Ap{HaC%99kz8OHM(FcH;$McxatdG2r1D&0X9NDw@tgL!h$^UW&`V<d|E3Euh<d|ROEnAddbi#Zrq^~6b>*UEPqpjVgL%v0x@Y_QjtX$=e0S%J7|ePc;%4o3)ImFx7Z+g@GmLnKI((B@sFgE(n7yi<b7mhNO+%i0Fs<+>p&#Cmf1eL*hE94Zc+|)D`y1b-VFrKIDvaQ^g(8G-=+67C&Ub+kOZ;qP#WlK1wlhZyh$?lYhCV40f&f78JrZAvMrKt!adZcsx@<a8fiH<zVDEt!+G&{b8O-~|s=JF#Mj1j3zA^#gS2t~5^I=w|k`>oJA#hs4?q_cp?lK^(Q?iz$43%Em043zzri7S1;9N5^gtTQ@S4I+DFY(4TUi?0gddiRPKJdTjWfzfqaS0Lt3%N|%q!FO0pQ?2jZkV%PNSx9<Pv?Us@#V^oSBmMIIbL_*iR>#q*swUcD-EVM&=Xk(S7U*j$d*f%Mn~o;A74}y4?Q_#{o%#9x#n-GJV|9N9zj7X0G<tvRIN#!uz<UI-o6tR@8#)9O5W&pe}^85(?Mp8!e1jwR=gUL?s6b@aR^5EtR)^WsFlSPI}Ow2yB7PBhwaNjchT@Y?k52Oj4lIl0RL&*XPDZC-T|I>pB5o`^N_EA^4ve>N@7PdJsBi^f><;`%1`b(O62B>&X;gCE?D>Zy}Rmd%Q_0dwbFn8pdhFguPi+mT{_7D9g{|m)thh)s+R#B$eIG;I<K9~7gKPYEqN>e;X=R#@^FopQ#xRY(T3E%$JRGUqal_p2vq2Hhm{6<twz=69$$OMaMxI92+;SK`v7aytj(*(`wJSyH=$81mC~Z~!pxmxs*1rWDwssN6^LR|iG!>wS@AZSlTvavUt-#bj<-i}8a++<;FoV~;Wr0sgZR07Sljbfoa-_Jm*W-X7K{V(0#v~WF{iV*0UaJm4+EZbb9_3dU5$tYGSAO5X)gU7nm7rhv9u*Hg7DZH|8TnA@^fhmJ^40nmbP1hb3HTkAgnlbE~bO1^%P?#-u+4w0H){m;*~^&(ZKUBYh1Da*;U%~F!_f?4X3`}pkIdjF!)zbbiJf0(y(;`j6IJK;y0kzf06}EJNo|!%^!CCxZAg9PE}Qu6muCO6c?l1G>)pWBBPuIQkAP^5CnuWD9xW%C4{*OHnvNDx`Bq7Z6jl^VfZD~3#3kJmTOW;n=+U7{zoB_OFU#OC?9nOn@-Enaa?0R(xt+*PWimRno3uxu>&J-@818c+X5`++Xv8u+b+-N;c+3Mwy$9Qvmlwm4_%#V*hXSEfBbJhJowV0ax0-!g(CVI6loX<#o!tglI>~ymB&5U@_DLpW+^QZl?m^0ZuaY?YD%b_#18LHm1D*B+eU(8aE83WKj{6lfRe>JeHR7;#znN(Pe)XDd!f47FM4**rof$@A~ohmtC!MxC&_xF`^jP^+&CgN3#Paw$cbSpL9z!QZ)G^sA1cjEcnzD=&(Lzjh&C$xfHNX5HNtHnLe}6%*YVoHY)?Hu+**haf8}yOq0f7X*fa6u6g3E7J!kNS=vK5hGt?=ETb?^1VWJ}#mCCd%z~rz^+B3;aTMev%S$%Zbf5{iG_8%HyU;@E-_KgXt1;2(X;(@#`1++}=P=BgOos85F1{{uG*Z`@taFyukDc{G_M?h|>i6*T)lQ*Hyss+1uNxZ8YGMGF0188s8ZnXJX>zPnp1Td&4l4hKgLYMvttfGh1?Askpl{Cyb5}G(Q%b?*787V$o`kXS!`q9buXMd?oE=;~GRZpGy9g=Pq<TzkX;=nA=7bxNYXRu&&dBYVh%NFZL2X{lZ89@rke~5Cepi-nYu~r_}Dg9Lc?3GwDeVD9_ZVppxed*(glA8{Z+zMZBMD@6@P)&6_{|80v9}=pL)IZ`S?D7Egs}{szG##Z8{Qz?AtxU49={~Fsycv=cPpFmNpeo4em5~GpuVT$D692WggH4z9*Qk?TKb#z+W34$d7s0x<-9`zE1|u9I^d@Xsq~u`Pa@43x|Hm#inOA<m8l*+8y|*wYyjax`x2cq=iU_r`-~EwCf=WyrxJ+t)2S@d5){QS%={iWuiH?tYM`|8_kq^#|-W?ad60z}%+97#SxkCYn;R+j6(tUFCpF5=F{@wxoS2+ic{|rBM9iO=KV<`mxBS$n^+-Y3%44U&=-Sm{%XjTF<(H1Ev5Vct3Y3${c;cMHkAhzw5o0AN51k725!f78My2#=$=wH{sTKEP%keFv{;Yw%w(}l3=N_LLyXi{Oo$1^xZU-8qEEOcv<1-`B9Q-b)_{{(>rWa7AX6QRuF_K?gAPDu-(L`5WtG+-$~AAsPOmZf+9`xC7o>>Ao<9Y^einHHSu7ylq51}{Eq61?sH->+Ql#Y@uZ2rKw(QQsIpT7f-(-oP&U<T2u)TIC<xWF&6wAl<JCzM>H5ZHAf>G`(^9%h?zZ)2jWZRT=bb;rGB*{RLMW|BP5j$Ic*1hpHATuXw4dM>z^%6_|neMpJCcA+~*4y$}`r!*hj25*d0?@Ex&Ut<|012f-5<(Q&DS12Y+gnjv2UdcOJ06oL=+brmM$vErd0Om)6i3W&c~;yBCJ#d(F$L~VZ6p^|pEZndRohZOgW^sr{EI?J74Oik?}1121B)rLe5rn7_Rs;cjB-V0Q935yJ{XU=bB9EPCOBk>sgOVZV}EwFFn6dVNhYa>uwp``E`U@yU6g=;VDAV5ZpWtid$CleA!62nI=abXYOywM#wuBY$oB_-moIMj0P3e)Y0Ee04l=3?dRhz2$R1`TLv!WEFo)Vm*jbMY2gx8cpMJmPRd%7Jn_&5oct4{0L!7Zg`QsQ`1fow-2!wgV4MB`&#fkU%&kHSF8__V11BjU%}Dp!{R*eowL;B%M+iSbMB4HKda`W)ZbgyHz&4_d`%1;)<_TO1G3XmX9KQgCTT9)uEuLU{7f@N(d;Iqam}ByT-#8#*$aoJJ_4&QWO^2igd-&2}EkxdB<fdRa5MNh(uCRL&=))B;|Y3<kHsGg_l~*;#~)ET<^TNdF0(zU4Gii1zJu+SE`1~DDJmO;@sc*0uAC9Xku1whay-<V5mz%Al<K$PQ;szztGs-vNhMHLT&_4^z798Pb8wkNL;Ltk77H7(wq8+!n28v>xqIQLx9~xAwB14rqDs14gt79#Ww#d0W5BHu76ye(I`D;1=|+slS5%q6kBM4nCQxKD2E4ynFv<UrC~2@U8Jvo@Qn1aPa#ig`*>wO)NP+mswO}+_vubHK?lr6?LjPvz|s;3NrC`)3@fEkqO5U@L);CYD9?`{ra>{i$ZIOPVaLjy?IEHDf0+bTgHY;3X3^c{Sr2L)F&*YiAU~>t0Ua9^_QYODhH=b$O|T|oh$neI#^8BVt&Bn}-o%L#zj^b&1_Uzl7x_z=+Vr5NH>E97NqL!%3itpsX+Ugj*o;=P@3F{9iK$@!W_B3N<kC4F^StKu+dnX762VZ+>~pVeFt$B3YbQ@@0M6ix9`BP@W@4>A22WO%LP&eOC|G`rCfWqj@F168+ct!na?NVXF`*u}f>ptcd$&b8#<jo73_z1FtR`bGk_B8xz9<5D@D4APqw~h4jJ16VX4sD0v9D43lVHvN@#|ja_z=pk9P&SpNN}WodqfA2g8T9X_Q*2e!`VdW>zXv07Z@gGf-KlyqwxRg_#+=KEWWiGEjMY2C|Sj2P*mhig~A3}nCj<Sev%B#Vv~*eAc?GdQm<pP;3TL$7-s>ca)+7pL;Jr2>3WV84g-ESp;Opt7F)BbUPLAN#HuOKVBiAjKsMNuKZzNBL(QX5s8{5ip<|+U4?RW|_ndj_C?(dS=-M2|Wq67-hcU>M?<if8fj^8gCRB6eCDK5^#-7*FN`><a!(m)_Q^zS;s=q!zZz4AiWuYNo;)O;2M(+U>3)tb;C~44GNJLbhU;|E+Au}<YtoyK_T7?c@3XpY_q^{i{yTqFPI*x5X)?$?qjTi484}gvSCIcJ~#NippE<zP!4<wAp6_vwHgFcC}iD-#IUgGTN8XN?Fi2&Y<{~pZ8t$<)dYpzfrTS}LLt3S_Z%Se5WqR(29GmUk@yr5-gm82nNDG~({j{Z7a*N$TgW~QNQFUq)tI_jke*FzT;oOh9LbJqB6MPJ_I2emlUnde9do&pTCzr|f91Ns2o@LRt^rt3R#)l(w-qo_$80KGbwh?{9sj*Ve9>J3!5!5X#@bHV8NN|-a|%yODoh<DjyXF;8aEvI*VyFtdzSLvm{dImQ=di)N;M~u7x{AC^4-e7+Z;gnk*ZSy2bG1tPxV@MFpgc-Qf(b!~uEh%b<3OOi-zp`OD#d#4J-2OF}k{c}Ke7Fv8ch?s!;3?K%sOm!ql!kozBn->9`R{0@U;qQ*O|>YhfrmuRqE+vB?A~I!?(`*e6MBRcl#v|Zw{if3r!vynwVHb)cx9wpl*4kidpVP@yFT(O0EB{{eD+=F1nrio7|7OQeU#yH;x%hibpt>eOzInc^9LtB6<AJbM22tqo=Fiu26On<v_9zxkxPe7hv3sDLE?+mOu-SDmncSd(68(!u>%|b4t_viD(Rf@;F7ixzdDA=w24RpGDab+(^kHU900wgq9v$Ro3~q!H2M`7S}n%cg%T2{7My5no~|-ScDN5$MMo&%7tMv6;637Qe}^mL0}u1_b9`<>yp9)Y{IQ-O^%G#{PO{-mH~qdRA4!r2k|Z@XX?T2NEFiB(%WqUmdNUsg@dhO_^%u*$qZf&dB`oP9<6DiwHLgmcM@Mc1<3=8g^th=lNP{;?LjzpOLlUS*d>3wofwio^m=m$l`$OY2p<lgs%v5h2ur6H~WL`wdyWHfMBPJ{&D-?;BvjMHYHPQ8tZQ>VOO@GJyOgXPJNJ2$&bW|YeV>H|I>CY!en$R63c<Rq^?5!`ziH!8Nl`zpv{NB=8#EG3vga(vUXm|WH!|oxVLh`2E0RZ-tbbm!9()xhx;~oRBRW!OkCVtBvSc2YwV*vMR9-<(bhN+*c*P8=X5uU2ZY|;n_^#$q#Q}%0%V=gR$1*Mn~9ZOn%W5<cPDhX+X(URovBdiDWlbCzAt#3vEKRHN+)ly~b?cL5tN3E(cDqQ+NYHN(>7(Yf`qju9ZO@nJDj8xQ!A?{W6$V1XrGZnbi#t9T*MKZbgVDb!{%BnMDr?`V%bAf<>$j&Eha>+vh6L64nMB1|iGieNgU{%8;LzFLzG?M$wG=H@GwFg4VK!;~eOBY9t*(PC$92`08b0BKl^+v7ZG)L|5Y2JLoQ62wH;@e>)62nPN77V3*&viT|i`7pDZvl_(U>vUk@5t?R^A(G0`Ny(;r#hTyK87xAvYWMmdyw=2hbGA&fEbPeLBo{I6#+D}`&cM+Tp>p(O*ktQ@xQ=bIQsIz%7?i-!Uo=GcmMDUkWB#O3+X(s<}aL1;VAi>Uci<TE3q%%R&se^lVyoYKM&xg@e0P&9pL7gc=V5ZMewqv$EWpW-WPWhc>&9J;vviu(iEj<GWi;4wYRIHWIBtMhR$?^$s!j8^;(BwBP?|uI^2%SlVdsuj%o3ThlK0Kd)L`p40bkQe=K!qpwi(S+ubwByIwZA+mG5Rqimt{%(iX?18D3rUtr@Z%ak;tMQaS8Lc7b)nY53hay@ypgluI~O_%MzyM4S9F{5l_U?mi0AjZa?vXynY`-yboVvNzAO~tA9YzNPLB}7@56J??ILL4nut*>uG9;F6yybYa<9W-h!(pUZtmY!-%a@1oke_7YXWKD%+DXSF;A`)5kX2W?}pj?!>@j3vfA(R)%s=`MUnP9{I4A)XjQQ+j85Aia>qJ+fve8tJD6WBwfz&xKzfm#aQH@lD15TBmsa9Fqk)+He;V7f6>o0rtN7k|be0V!B3(k2Z?E5?OI>s*ZrlNmj3br`u}4k~kXYI!7Ty%hgf1aOumdmT(d@*=*(s&C#D%u0eoydK*s3HW+DDPjJonXCn#^`=AqP|B8ya?u<uA?|?%DjB{6PN(q-k@Qaka_cxKUEHH(d0N}DjI$VVN@>}(fT^Dfjo3W?NZPoX1u59L+#9P>LL+>8vN8tXN!F1aW@b{om%<`5oDDZD6Zr^cfru-E41STLa#b6QTp7i9Ud`jIdS;0b#{gIV(^CvAV9da8*|NHtD$C~*`TzQOv=`p*A}7`MsM#I3h6N(fnM;^*M#L``__dlh>DM9%ECJAmw_9x$sqp0`K3ei39j#K$?VIil{+PHuIHJQbLCqYA{WynoQ;f<D@gW!q!ClUiFD#(JNyu#{lnkq13?O!mHCrDPM5Pjp!*f;T^=5!AtjAcgVF4Z6kV$nJWi5E3T_R0PouK7|E^On4J5Zu`VQ<88dF7b8!$ay$FMLh~_3}(%0YXVZJGq?8Z?h8EtOA7|&mKtbpat^Ki`)U>l8e3Wr@ym|M~`?~TX*`cer}45D%*VsQ1_yyW3pPyAe?6MVS0>%$8L(9f1i*H_};1!16#)wTq*a=#5dt^NFWJDyBPmCKf~0<LVQ<nypq^a64)Ia6jK@z|MOp#?f|41aQ=>V;>RFaHtv<L=veA`?eQ6$kG@Bz$v14MdZm>qxV2)m)0>C)lOi&1I7n%a%~o1Gjf26_fOK$67#~6J!V;nanw}Tj;b@&1)+Q?eE^&G-(>15<q!>UKWETw|tQi^$si#6%+H4wAHJ(H2gnibLhrQh(Q6Yp<9CSSTQv@J!qruJc60Uju{91D@hsFd>m7Rg^;HknGih`i!<a=;=7TMCTZA7dsJSYNO2UBJlG4MIzRfvz~)^Qw9W~_B_t*E}PY?;N~K?PHajSm^b(0T-zb1)hrZ4O<*NU)e4w@gvoWaOr4XIEMeYdowLVU#s%TT2$MX^x262tZN<t02Ds9gSrxT@FLuFOX1+c^JG#jldfZL)KfGBzPDK3eHH<%JJNu$M?4NVKq;J>el2Kh}im|Ys-^lu0@g3(|@Q!1*bBGfn=1(<()oe5Feo_ACBew9k$MzgTP=RnxKbr*<mQ0!&J3Fx8EZV+BUNw==utU7T+8@Hlo0x74v>{RX=5hm_Mo(m<Sv<SVh$xs=E!~o>UE4Fw*|80So$GO$BmR*^j;<C?m|pd+CO1L}7|&irP<w&QsO98y@Hx0T6ojg`yqOgJ%D+x|df~eL2b=pxi%p+WS00+*Fc^feX(<$=|<ZgDX5flD8x>fC16*4DKc;U+B>f^gGzkmlg^=YHx5fKTSWFL?P^yBd-XE`Q-J4{3M(0eHaliWMMuQ60j31tfTP1iKsNi;1R*o>a+(u2nx`a|2oi4r2~(M-k=Vbx^(Bm&ma$;!ciM)=Anl@;bs`SLP|j645U9PPfbsy2)tR^ZA<1ydxBoXB5a${Q+vwibMB%i6uXJ|?rmYz_a|Is7DY)`4y{pS7+OtWSB~1yFoUrcpT(T1f$m-OK%2{{_Tvto8?ndavsi*=P40DR6P*c`OWcj8;gQ8064FtQLvAr<W~j;FDP=vVaT{O{@MM0T2b)9s+b_EAV$lWa+9b@!#@URbg?*OB(KEXg>;z)7vG@dGhnQ=CxrmCxX;hF(G!^)6ER3ID>L-BOXSrE4ibkUDSQ~&w?Co_QWh6&Ny5_z{!xgREW*A(%CaMP+_|$?>AdX<@1eFrADSt@*JWB}g<q}(OUYL<>UicQXaEAeuMdI%=zv!*UN=t$De#qglsM$kL0r?q&ye+j{aOn&Z9~Mjn&&q?SU}3XRlz|ogP4dnuZ$K1adg3#ursWk!?3gy8zBzG+#?Tq~4S*AdOR4w(#6LyX>FpEV7TED|8l&a9d>Y*6r&JSY0YIl7*{cYf<l-8}iH+Fc?tpls_IR5u=Rd3Oi6{iaR{`)s#AK)^4<p~wTa_ppg~ke>k#N|BJxlx7#TO6co&po7R1w>URP*d*b4;tiAZ*xOd}D87RSn!GR5y^Ze&zbJmIA6{?$oWc;g&|PCI(3<)4W>a2%az5XXtAn0N56H6oTTXW`M4yp>V6(Oy9CLqw`1n%YhwcV8U0-GGOg<zFPIa>U&kL`)%Ntti}k781~f^^rwr(f#m;A)>WAcIL-OG>ah91GuNA>=;=qjbPW(-=OF!_=zTNyj&DOjLX5+?r9F?8`Q~J#?FXe%n*XxY#Iov72>^mC9ifgI_am%ujof0d2HAm!*tw($U7}0m@bPAm+Ao;tnDn>AXmJ1f^Rt|$3$ei}*o9K?rxh`rof1e(pkPLL3-Rl#LKhM0wGJG*`e7Ru<Lx4$w8-VMM>jZIfF7mu7!<MOQ3?nW-C6-;cJ<Aot|O%o3?}!qxlk+{Q+uV`%l3M}`6WdtQOW@p-6Fg_<DP8Ng#j+-zx-{-t3k4(G4t#+%q9l}XrQ2NOVYqxyavr3!s0Q60W!i?^|{-1Pb=P%=O{R|k*zD8ihn8e71pEFdmdAPceh+sr1pK+^INM5Z?HRdtT0Gwu{>uah-^2lYIt5qSJ1uiL;~^cHh!0aLAbA0X<)P(*y@l3xo%+^BnpxXaks_56-5cf!jG(>UiergKD?9kL5X$IYFoH)0x4=+q~S{mdPBmifmGP>QV!Gb7ST?C4<VWmF99k2=E_*|7-2_&%JwJ!GHB;Pt$X-l%sR{qPNo5UKwa}&QrggXy;wX#NAlhXPnwat1>8;CD}oa2Uso;_+P8Qxr^sg{5j{)fZ?_wZ*m$i|JFDzvZj<C3c{pbIYDSH@Y*wudDpvnSbTz*W)_@62pDGcXU<f}*j>Xu~AsDFR0F9_miiKFkjr1=M4;Ek}QBXU{zqg)aBnG!;32_#_u|#&!gHSGPM>{t=!fklI8LxIB8)<^*co&6$mRKmP1iVNN9>nc+;tw<m&P~hs{#3OhkY})`2?_D0Y=2h=MfJ#{t@#HAQnL#ldERg%7FHLNLtI^~r!}$>jalnY4-p{PjhNX0r{vB6#7=XYFV<bLV7bUv=%_Hz(&&GTSHuX^5>gy1Yo%;grcJ~$6Hr-0?95y;DTK;iLEgHt`ZK~)rIRGoY<wdYxIlV$Nidv~vlL5#$mXh9=w9vXgQ0}TpnK5Q*;)_vrt-*>hQ#QRJ1$6=XJ|C+B7XhP8tv?!;mqPfyO_Q)Aj2%Mv*$kI&&;J4uo2h~T0>0GDiUblj7bo^3zO0jD`H;yx3wemrrjhbP%D)YO<A#oLpj#AWHpbyvCNaIC@gI^ewv8lzco{~NJh-Q$x(3aa#ql*HQp?4#bPWZ3-e6ve!gO#@^o8Ps)qKZte0zrBt!BIk)X7h_6G3N^{P_h`gouVCce9|I~bW)8*wnK21#pi4bBFf|0jkLO^fRe0tDA8i}LqMN`|!|2@1nL1dFpL98qF1$U@(^y*l^cDOy>fx*;aXa387^<Q%sJibZ`U7D*^)rD37Opcwunj}v4w7_)aLK+I-UW^!z{0B?s9H#`}>(z!-Tul+7_G+eICRgdxwD}+u3%J5qroZL4fHcM*6Cg|m&=K0o>(er;t8PoAw*;nxbxJALapbr2f_=)C#WTV9hHirF`fz|By6GyRt!p*IchQ41CsChvImvlm^bgerWg!pTv6SFfapG4y6_@uG&uE_+xLmj1bPVqwMa?f}cq4+R&w6C)_>v=4&+;RzEe`vTBSSg7&+0(C+7|3NbXG2=-I&V^DT+Q;J6M`2XiZpoNPSaV}gPwIHb>_`EXq!ujO~4ovf>UuZ1T(dy+Vn7OX+8)v8B}`OLsA~K#{k~Yy(IIbAO+xRo08Rk7FO{aH2u)d9L!P8-GTlpbhR`|k9CqFV)*f&)_YCl9TKdf(C*d(&w)o+BEZ6DeMy6_F-h}~<#0)4UOfAY28EH5a6H3iF8PurMPvi6;P$?5aO{&xn*ix*^siywH#&pp($gza=N!`ZRqzBW8%_?LQlttmoMXP=3#Qvr#32+Z8~5!e_*iwSvQBr^`IG$I@(uhHHb)WW+CD2ve0)jl{yzXg1ZI{L;$2lbAq?p_Q@V$Mx^kQcl&sJX-%}e$!9)(tFdp8_QRfCmxM4R!U97-w&Wk<NZp<f#31{;*^^9Thkd|EKBuiQIbSoBX)XXg)>FTN42>PPVthfQ>3xM&{oo)@C-amDoCTpSsa$Kot$kAG3B*VTK898%{cz=0TAs|!iMcXcjJ0zNA0QIq94X`?{>7t^;$YLM9M^-N@+N{Mb2Ssh+Z4or8uTfp9Zoo_0BCO6_mR%1$_NS2<H7U*M2x8u})j1Ujf-0vQ=8kyhC)XT$xk#uUt6jC1jf6Qc#x<zWAsjUM0ET0DHXxJI0RWu+2$F3woiK}S=J$ucEr~#cMCBy_qYXRrC|3Z01kB+ko9w-byl<BjP~tBDBsd6Y0BQhe0Jf51ST7`Z&W@2#U4BLRkttTPStGRhqUYqgV)&SXbrGd_lj$H)40V35<Ha~`K1+`=!dz2=%g9e=WKyQNscAnud8;RIjv{N~$H>nr-FWdCPdc~wM+v)ji@4H+>|x;;b=ufZ0pW`)zrGPc4#A&A(X*{7Ef40a=y|N(N~>yCg9x=q&dGll7=oHz@AtJ595Os12*-ocVBfxzcA^A9)qLY}<>`>WBN5DnmhwU>LM|!TGb<bco5hu7Xm2!PJEDzmPpwtH=a|Wyn#T>zwYMUjmVj<8r4&=HzA-Lku-mQPPRCYziiY?&x65T0uIIEa*2&RZ?mZG1FgTb1_ymaJrwu@#4gvIOgbzW^u3AM;%abq?%o3E<LTmcHP98tegb|~?4%AXji((r!sf1aMs`Uz&$8~BZki}LmLL!XaZTqBJC?ZC$mT})OCWdvp9f#0E#jKq%BQiIX$V#?X+u8+^RjotCSvzs14Gb*Y(tV8^RRU`FzH)sjDDd6@>Uiv}!ZK-gweu&wt<{@&u<1?VYFvua%s~ck0gL^pw3}Wvf&yaz01ONWg~SrlY&Mqx#F*X(<Y0?dOVWgfz!8x`*cb#100aa803@IQfN9UUT*V@)oU)Fi%GAJ{WDsarq7Lbd@|$58ZR83kKww?tloWx%l#WJRkXvM3n3#mV9#UGt(9oh<%`8DTi2)ShGpRH~N&~~W{Xy*}@ivCf+nvj@B?0+oU0aT9bNCC*Et*Qd*<z+TxGofqRMdM23V7KOq;QC@Mg!tTO~PKjLF}G?gF`!9vQvi$c>bN)n!|iy{+eIQysn_VlHB*X@pG&JWGtL0u(oQP&^%>sKI#<4KJ_7pLK9N(mn{C7UGreF7J<W}?`w%$XIb7qY>C>jrJLFBt0aNq?)j8dQ6-taYFW%yTTbw#UZPTe74UPz%+1(X+Rx-Vy%mIr^gns~l@;SyGaQfDepmuZP7xmp?$U2s7POAQewLGyQzxT&K~^S|ly+T53fcF!6Lu53+RV_8@2Mb6W?l`n$2VdW*1y*kZ@gll;z;cds2}Nks}S4nBCU-OrPaXvcTw%F_sl^a;B;AF&Ah0XifWtiGANLH)j($_l~Y-{^g&4dMQE;U0=~a2WQ-qKQ!?vNYj1Kn5~w%kjWp?bGWGuZt8ZW!1|;qd5vGxqW`ut~!aNeKCAohi#~1v`EgtGwo!s?ksvH%vLQ>yDj?+d0erB;CP}ppqA>kZF<E|tL(uH>x3|l@7W*vp?h%kiIfCP3xaUYkK{UU3djXD+c(<<oEe}2`_Crqng1}i8o8WsQt8~md$11uMqX!GH63Cy(<SM;=%<K}Oe5F547CWu`m)zZ~rfw_BZ>P+j2%8gL)q%IM|7DnYG6oZ+w_M4GU9|A8KPW|W3dv{<3sTzX!?+F|4c}_JxT)EldPb0E7YQci#rOYkSPO8mwqBX7?u;NQsFRRv3o##2L`Ou!hc44g$n{U4?5nDsiHSdKXd#1J02e-smFsfOjO>I}|_xh+XKq}rG+0+Lo?e+<r=ZDH@)qY>|U+UOt2yI%+?FOpJ8lkkw5njHl={HS42O@pZ_4jEz^9B6@H_CY1+!lG<rV7Fbl=4{B?583ZG;V?Dq_zBGS5<K@{rW`8u#GZ(&5Ab<CHqAEL?TY;-YdStkKVWpU^4IvL(_;IuyfCkBH{)RYNTjFYj)~_I}VlXk6&p3+Y|ZrfuGMXyZ*oPIC3jxwM8?1sxw3jt0M$Q<E?2v1Jy9oBPr=p&^`m0Y>jU@*S~ZIb0oFM&&U(3>#UNE$iz?~u!w9S1IsN_;>g3vNliq%?s0JsQWv|TVDt0|rgJ-cV_CLPNJ$Mo=GYF$5c=iWaWX-TFUdFbq3Q9mH?+j%ZZ^OYw}6g5kuvpdWE=STeWxk2>R(%KzAQyeS+iuNGFbtHfvwIW65q*4qQJZT4UaEunCiebT@$A%E74zL9l575pTytp&au>;fV`V40H73-jl0HxsS^FfVrC2c^%Yl^w1X7}xu6L6iH^mF^;}xx{xmBZ5S<(M7xpkdw*Tt1BWxgBd7=dXbJ|OYl3X}U7IL^EkKb0X@6fyGB~!~GEc21L7?uGnU?Nnc8f)mRh!2W^`DMJ0p|&aYB8ruk?-L#=)EmbSVa~!1c@8-vF$WUJyhaJ6MfZ@h)}>BlI86qln<M1P-T3ZT@~fE^*>?=r7L{}-fuLrRT6!r&DjPLbD~ons`PE+po}0$>2SFK7PZY*&;9@R&R#RU9PpJ$3Oeba#=0q@@T~zdt#h&@V)G?<9VW`10Z1Rc-_oA%!t4LHc$I^C{u$`*OCgz`xD(!!~tCumR>=F{cw(VAi26aumYAuHk{En7$6c1tG;K9_e<IQXPEs*qi6hPSh=(p<tKT&^bnd^{2_1+MM(7SOhw-Ez(^E{x`AG9}f=ASk5BaILE7OTIzwEj_tEVoMgJFHo3sF5vF&n8TvVk+Yj{S#IA3i%#ffW<mlYub7u#h5r(!`??osRdFU>`L25AEtBE#W-=J-IeI9*3b-l;Uu-KvY142<|*Z<rukw|?nP}qz>JVD)Xrk>#`2%Cr(f1GlvB#kKgy<zuS?Rl5GCE-T-G&}Ht6ZMiF%tS)_evVVV6=?@ds_-Xo7*3lcRYX=fWOokpO3mH`@L`uEowI>gc|~val9Zw}V2raQ5}7mRrK8AqGP!0dI}MBp1nqjl=gd7wN0jeUovV@YG|OP4Q|_1q2BNg{L-?HF?a<;oG9MPu7<#q@6F>LC^BmIiNYLMFoF0F80f%cS1whQN>6sn_wufCm!TJxzo{tjImWcwy(@;N5zQJi&)aQk0%CiS(|^V%#OaL|H|ub%!0GSDkZL5S_K@)b+L<4wUb|5h*7<H;2&GSR7wi7OdS)WCYyyI-95vo%_X4iq+@oG>e-nUc<zF}vEn8%YH7CQ`V~~66fUx^-aNE5=9JMeuZD=Ba`Q5N%kxN>76k$@%@m$wG;F)Sf45x7g4NDZKsGWrMs`&JhU>4lK|{KcA#Dov4gC}_j!2QcH-xCWk_Y8p)1M{D4iI~%jHA+&N|Re8^k^QNBjeNzxsG)k4k_1IGwql(gaY57PtN{AB75=e<>qqNf?OcV=Dhsh&<{JZOl`|0tk;OzKR-A6t(veqwGu~&V0x;w&?~)v16MAt*mbZ56!T8|o1Jm{>xfVk?(GiWdkpu?wY(UjlS$yZj#a(e%nb<H{CpCmqF$$Fw;ZN&6bdKSp(Lvcq6etxn@x~%Sfj-a(5tHW%XuETC*2p|@`;tdHPmMCmc(HBA^vwmdf{ynG3)=rgxwMDX%tZZ=NDL22#3R)zuoRlMnRr3oxz^sDpST#Y_g;sm-z%NUlUqvf!Ih~OE_et159e%*j8Aj0P8b2Ta8JsC=;GcGeF8m7!Q@kH@7@}a^==WPIw>&U{0K>{z75zq!42Q*au!<z(b!cd7<2m!Oh;Za%^v?BI9+>XK>0Gm&V~`dNjY|WX_XeT$%1)d8p*)aDZv~-k4yG#V_)?M7{jAl2Lr4IC-Y#0Y$AKOKMrPj>mejDA+ECzrmh(l8T&+r$vEnlMn*Zvp77a)5{Ao*U=k(+XLlQk%^5|#sy`r&&j)--E{qCwVe@<Mks2bCC*)TyO@mXrMv%L=|-7uZT8Ru7sESQI^AIK3AL`;E$_O*IyyS8shf8T_+j<jf5OX&S%d;n3Hl9EBq`2|diGc{k@qF2$791Af9}GmCa-`MZ+(Lc0>&(=cj*ntDaPo<lx>L!ou@m@+pTB_lBkLExqV8|`Dfm7M9T#hC-(Fv$$I%vBWCB9H5x@ttA~i(*MvG_J5j0PJw4{2^|^%RAVR>z=oJZ~2V`~-hk{oQ(kzQaN1G$E1h7fvk^#_LalM;N<_J_@aY~0BCE_RcEhEH1&9w*sw)fxA4erAnGZfsvFCd(PBR}O+@P#!%%qCz!ZgT@^clWZ_*X~6?&ZAQ*Cgg@0OPIq5dTcAFtl<=?ld4VEmQs;3Q{q|fsC~x-hZjV7pb_TS%_KG*yYSJWm=nq>JyyUCiQV&_VzqqL`*AbGu2Y>g5uZs6?ec|YpR%{gNexP|3wI{tAEL_fW+0hV5Y&0~@oR?at%V!Z#ytl%|Kts#=k${=ry2f9_4!JW?M?%9GIy{F?#w@Q>jet(O9UQu<*QmpXL*!&V$kLrf^OPX+4^#40`XkPDgv^R_XF6+Gfnts&QFntBLTD$<vi`@`@~PvAW0}ELVT1SBwgMn6@8&4q3FW*VTBn&KxUlUKlkfUI=Wp9aAilmyV+^MZYoNXKF+NQ3LqjivhXq)dM-sx7S7@TV-h^sy(N9*mCVcZ4gfht%yY~;7hcXazQlhq%1|F>>I!8l@;B4gq8?qP`$T6qw%M6Rc?6TCf}lW$Yw8VKIKS|t8caz>7D0o8D;B`hZEam5LZ^*AB@@z{G!ZXXtO_|pnJFbG1)h}zI8TPzEcr3IR%1O0wDxLdhE&zBlY^)Yb4t!C$!oC~dU<HJz7QucHX9I<92KAyLG(&QGZFZr=Z!G7zh~bfH=r@-kov|4+NCnjj8~ZtqBVRZR;n9Z-_fg%%&~BUcgvS`@x+|27i@dXr)K$Qpu!iAz6^6+yjl)>4cmc2r<8=Z#QDl*&YhZS_NV<Nq~~+=6MoT;XF&EZI2H#3D6|fYq*H{=WDs4hr}t)R1C}2&d~HOI9}NC#yBd=O0?5X)EzpW|RC}}?f&)W*<Kbf<5rg~N{cGK<fj(@IA*4Y0y5DQQlz|jpEodY+pB-a%f~thwJSHG4#+jBSJd1Skc%f3>m_Vzpu|&>dBBE1ed2WR@>{72%f0=;CfjN*H+aL}x3#k?dK21l1UnBFqW?5U#fpg&oLZf|u^Q$k;m4q-ZlXc!rY*hJOg2i#cgaTdUrxY}s-MIduosx0Wp5E#>hx;yJKzs+9Q-fgxGTui{iMX=k4S4dwl+hp&PW!Os=6GcBG0K2P)~~elP)%%(;xFCq|54lvGxd#659!BL<+w>mfi{6Qt^z>4@G&=UoSA+NO<$IT0)mrx(^cf58hKmCz51V8fIemC@}5tOK3UJuO25FfUKhvV+hz)B43&DIFmSv#-TGBGx{{hZeyhn*L(9C^F*71@T{~bbW<_1NkZ-FMdla!DEFnJ+VsOrh?|_akrlYbWA3*%Yw)WhrP9PK#LmHLauX~YNApOrt@G#+QYUWjf?cw&vOU{QC&Rw0v4tXTdc($pbV6V5wMY0d#&ZWJc&aKPFi@g$^z<tRe#+Ea@buQ%=ND?*yTL3{JY85)2fY5VuOP2Bts!;nmw=b=oGyZWW1*<HNjhKDAt}{5)*n+;qAuM+Vf$VZl_e2%pWWd7!<?dGSSf1ZQ4b!}|vx}eQJ#V)Iuddm$)KS*HP)3iWcyho`P((y;tVqbiWtmo@h=`yOS4@pzfQe!Ny9|n#-Oh@7T$dJv{I?hya=9@L%TI+ibC|}%7#j<yt`HbRps^LlChX5K{H(Pq#+z~NOZ_XLnRq9d#xhUl9W*z$<&a=5n>ZK&^Xp{p5)la_vMeYF?XE{-!{0oGpyW77%9>t)W?{s;z{4M2OALbwhEt!I>TJFrY`yre-wT3eK^msqupD~&#z>Y|QkL_mzUduZk(iI__+mQ!7QD>q`&ADbL=2H0yf`0rXtl;EG5b<vb?JUmBn}gl;A798l(8EOjI!Tl9U<oACsk4+gz>d$a~QH9l0jX!!CP+jA%jqW-zh_Z!la2wrP3Z|y#^;?tib-bPGie-A&yswG|%0@Zs+!{Ir>IX+sYj!gd-fE(R&2gDQ2dV&@RU_U<m~<AceJ(@B9eZmaT?)=jmm|Ck;GIJf8P~AjL&bt^~nBA<O$EU{l3OUcJk*-lxV_#<19)8^mIqiyunMs(h$z!?y~^C0(;B?Z@ON4M9DZQiceWY*va(WSPum_Kc}Z*1IT0o6$xI`@ol-F~PQ)Lni<l#%}eeJ+(6Y3I-UxSdbqei;lP{VT=Tl+fuq6YshJb@#xne5i68{?-FHtFaUaH0WSx)JnbVkNXcSLZ~~qOHc&>9T!GVwju$W=$)dIUZBygA1p!=kC|7xanfsndMGa+_jfG_U=}wT!aB!n%96>;J)hEqEvQy#VMYwVF$V)pE{S-X=)2+JUtQIY~gsnf&U@7$HpUTztJyoEhZ#Y6PsXAK&>9+BWI4dKpe#^nKhe+OUa8_6vF9i6N9z!m?|A}|A$t#|tu(tT)o)!khWN~rRBRLfbPuxRgkBCuKIJ}I$S}bT8?6g-n@)W=x#jj%Mhe=<MB%M;N29{%ptm;lmKG)9a;@DAEU)Oc+zK4Gz=aKP%md92jl>hha<Eo*@0!)p*6{t{py_}0?+C0g1g}&@+A@4d;%2Yt=Fr4A++zDzVozc2d@wGoQk8rar8?_^su)C9psNy}iiF5C%C4eOva16DainUcH)#BaBv|E_h+5_`|;+q8myegNv(Dbcdu70<Tzlzl6>?sj^!b#h>krE{a1_**9*O`2K^O7;XROJcVQn5-zerTs>4>y@>bM=1@<sShy%4bTSHJ=kg0DIly&~(3*x_Sbcre|2K`*9?AX3^P>P<(E&MJ3ysK3RKU;3ti}ZQId&-FFQjPfXg<VZ$sPjDb5x$r6rme?lD3hTDN+=wSf?96WqX^H*nFz{W#bVU*q9kV(s=aZ_)qu;$&Xze+#HEjdMYf%#N=*}q*Hlxt#5>2(~0U2$#nB3DbY-|a1^&`3FbVMGRNeLaY-@SPaIFAUaq%}<GQ6m8^i+>+WFJhoYc7Mwl+c-@TnGz!z>PEO87r(<{P{bEC$UM)V8Qr$MABptR+$VlJ6#LILdnB->EhYG3}$NK*3_pxM4Q|evrgiU_{`iT#`E9v(jhhy^hK+?2hd&LsuN}y4Lob)0U^V5_XsDURilyDHJIo3lB3?y%V>n#RA74|S1S~a5RnG?OB11RiT^y8gSmiHTR<Qpy+u>nZpLto<5F0Oz>tX<Xx<UvfptD|l65o!UeDdq)AwTp~f6@{C_nRZeIt?>D~30<Uep0bwi5)aSH3@G9iLTC+SWoqtj#P`%gN%F#7@FwF=-FG|c0;7`!{f4We=pt<JSKuF@hJ*aj7M`%46^TbXmefym0b?3`HKa&_kR9FUiz3IY=fy!<*TkOF<{@-?EV8<Lq8|CklcC12=Ph)FJ4)Zx)9Aq?6B^!I++4*x$>R>pn7i^{a1D<5!(HMJcD4nk+OAT1)p73bF0OM03U>YxtJIjI`V(#+6Q6L$J>>gpx7WYK&^N6kJ5w_(0#u9fnDB4Q=F$G?J(J|Jp^OxrOch~!H7yBadSsrY#^D3e(&iXO{`y&y4_j}`ltgGO<xK6|*dz($p2>p~e!m|&2ovLN0{>7G*Wp9C64(~}YkeO!nED1MrYq8;zU9_&{cujj2!BQ80n9o&mbcWEkdHw(3!9#k<+|?-0W8Jv^v6)k2H_j?6s0#Nb}-j&D<2+rTaT2JSgUnPP8FmpXp4ulG3YRebL=1>?d^wjq-2Y2hJ=`HDd6PP2CS}!+I|mV#dNKvlTeC!TrE!K@&-rjUBtkG`g@OK{RiZVI(g}a^wXUfXf6bG@EN;e<lkUSQBrCnY4YM@dYlJxY*irm-AiPPE87dAgq=7iR8zY+oq&apnoVmDnpicTH%0eOs;q5LN*kE8?SkjJASE@{N`{E>j*^n+-7?Ju>eu@aSZmaxDH)1GJbALg+tDB?hdYeQb_408eeOrQEf%~6G@6T;$~vP?8#*wI10D(RjdM2X_2)e8VJsy@wm8qUZ5zqR(d#c&0};|J%_W)#;@DUO%gKBS)K<USND+Zksc&oM?0q%B_OiHq#OUu>=GxytXN7CS4l*^D9*=bk6dQol;gtvyQm;3qQMI-(l(o+=Q%jfxvx5=$bvaYxPzvuY#IF7bR&4nLLg&SZw`I^jVuyz#7SlrUCdwSIep3e*h(uvS_L{pCh{Ut2kZ9~4lmFixdP!8##lMoApC>IMFbJ_GqHiq%>;xU6{eCIcRXF1$wDV&safRav_<-YG-Yj^B-sdxr6yV%BLDf>dsYPn`FXgmQ#@Is3aGd8s-9MEPg~E**({j^3_iI2o9q`$!fzg})a#4}GR;S+rB6*B33&6e<fjeE`qoV3Et_ZomkawIXXHV26Y>rS6mSw|n?%uEj9C7BqC6XF{1Zpp-txS3Cmou@*y++hfm?y5T1`pXPemd^R#X+#`l-h-zJPe=Wrke^9S`Yyk3hZ=+!Xa!T8&lud*g~A+htt`XlEU@E_?T==faazpH-T?bn%Yxe<1S9K`49QD*XY8uLu?%^9YHEbz<?0_Iw$K`IA$kN*ddN00Z!UWm8duba8wlnho#KX^ROeTsj+-^rh$zzw|p;iz)S%rDe>IH7bX!&%#oxqO^*0_Z8e+!mn#*pWDfXe9{}pqnN*0_IaeB{Eb<T!jMoap){6gmGxJK$Z{YYKd1Hd1DUd;c9}6QH)_1TIGB0Ri@~-rGcxOR(t-&rxJ2qozwfQ{85<Q&J6uXoITce(^<x=C-%N$9!b$*or0>9J+R!06+g}Cej*d4YU5VwSdQ-nJK5c??#r9kjHy-=L6FV8fH9%}$%RESLxt0_a*YrSjQLzYi4cFg@|ERi7+v`rPCFj`si$Z@WZj6xs*>6pn1-R5e3ESji<-k*)aG-H`7+0dA>oio9uKbciZVe%@cf|cGWU>@*;_dohgx@FtQ#5Lb>kUHm<+{?~@)I*zboFsCJ$Vr{BuQerxXFYdfh!_v;u`F?ZRqOxUQ2*)NLj(z})C?stxI3^|IHJaCjxZ;bPt#{KZ{jPqX%mE3CsVetaUV>Dn^`0=%+RQhm|A+dar&&=l<k_mHBh)dOtDD|@nMTI)t9i*zoTz>9KOq3Lv1(7o!?V(?kn#v+tqW%Y!I7nlvySNXTwQ8$^?Ayt*5-ht%gKBrZu;8YXK_it5=y5h`30Kin#e(rMg_jFqz=vt%#6Ur>98aPdq}2cnxGRz4M4HE4;Qm)W;p+9|?)+up|bIxI$ja=hq|TYbGjiR>RH1M&x$<KLYBkzc^V#iU#|>A+zt4wm4SW!oyE2<Lk{g0~<lS*W_NWd5W^S^zA+Q;UCKTXY!`gj=_i;-!W~>T2khrll^&B&2;4N&-s_MAP8OP9OX$JN|4w12#`W2koY$teku%Q!%rGbs%>X&7Q+68#@tb(MKpT5ylNrr*D_{@zXn=mzXiK;H6qbT7tE+F=SU-?(OZZwHneU0G*?TU8Yvs0)YlLAi%W6RKiDw76JQmgXh{w2P-+Xb+kq9qsZ9EV>k7F|t6$P!mKm`8JXo`@!Hgq@Sj@Kt3|aCQ47gUxkir(4dyU&tCsUy%#HzSvx?2eus`eNKE8YKVVU@JLX5<nNGY<nIn};pU_<;LCtcnIgf%vZ>PnXaP&k#=wO-A{PDFM^#*>u<>NEG6%&c8_1=F*jpK^tGgk&M5A;M>MU*SW@3N?_?Sv_r+;7x{pMXdRo$e9WBK$n9Y(pL$iqW-<0UtMJ8CImLa~uUuCta!5G=Y>d#4%zxI}Sof`!oOEHuM~Vn-d4IKun=Nu~!K#4YZTM~@hS%s79Jt`_W2(V2JY&ajfpr}S#?-AKY9?<BM)NRUS2jsrS@}drzQwTLZDcJC12ZDf-6O5=fgCjGC?*0+uM95JE|4V}q&5YzbZjVkZjV4crrz>Xg&JET9a35_EIsC_sbJDRlN^k>)*da9Y56^-fH+&_-w$~wgBrs~rUVwF5bu7jo1C-D@LG>_B!GVONGM$jokaY>jrON%4k_iS(?T|0kmPXp?foV~ielBK)W09|W4;JqO43`(Vu_dqfUJj>eGmm?JUXk8lKE_?VR9e@sj@A>k%`&`ay{{}uC<#28S5qOrn|u8<(<Ka?=^i_1K}{JDVLQdwXJOeZw_q#<2-~$B=5ltOa_uc{ckM-FpZ)FV@Q-@YiMV4N=UL6&=>;9#E!E-C3@HyCd@~Zrx9-mV_~euYPV#j=oL~h)<A7KVwi-OoHMNI88B9w^^se$e~+2%q}srPXq#6P@v%O_l}YLk!UBB=CW1T|FIyP_8I5cpQ3A{HG0D1ge8#w#t-%f?tKJ~y5GVO0^{k*8eGfJm-)j52F<f~IHWXfS@Whil9<a|Cv6o5FUiq4aoMA&^rU3?@AGFr%0}P#7(;i;^LGT$Y2LZ+|lra!>brHe<9XmG_2_G$nfliCj286(DhS-OU0Z!-gytl^Iq?A(f`y=<rW>-}M0ssMr0Ez&G0GQ5LO_NonAug3_fC>{D;J~Gvtk!z5x}9imw%)MIxkV3qXmr3cYr5ZT>sTBSHNpknV~(JtOUD)zkzn0s8+R?+Ol-X|G+3o9+UD3R#%lIsgEDQSy=gSAWg7w3?0s>|@^a})MmJiihBMB{t@YB%Il)$hq{_^@-Wr=ZrMBj#v+A}bU6!ZL7Y9C$qOo+{Y5m3(g2Mf7c&oMjQqORupwE$3$m@;r3QXc^i7yA9^xs{2_s9o9c{y8TjEstesi-;j2L=Lt4eIF$SzO<7Tx>VZ;zH^PNt1`jAx#f5%HM;9sDyB^;9-zE;=0(qwb_Sms3XulK)|OHS^1;$FmQ^m&3%%UzTj;uNeNZc=PpW=AZl{XeONyI!SslzH<It+GCHe2AH*cGK3Em1x|U%$&N+fidV${~*wtToV%P`_AM7mU_j^8hexJup+yTF__x0DbG=7&?8cQRAsiI$DWDQwWO(Ky*%mpiLyaY!aKl(W>Yoq(0!-Vt6*3LdmCBN-0C&hYxUMN#7f6f6Uhv`l!(Ws%n@2!8TLkaQ6afZ!MbtrSF@9vK9PVN=7*EuVUH$ZUUvYaNMRr<3<5P(Fgx})o!?Udv0)@y)&kwheWpEK!mR_Gbk5j_@qNIM&rz^zY>+WHMjyYl{jTKIN<0`sfHDGT~P>vPX(8)Fa@mG)fA>tpNnq2e5M6^s3-)LK_>1amL|7#tuFN+j}#M54wx4C#CHpa)UPkOWOaX3#*2ia3tp3?j-vATR<0K-ho)fYJcB_M{N(s>f_^AX(?8?$uT&7AL;45=ZBYj@?le&QOBF(51_9P;R2w)_BbYdW*V9Q$_kX*Nd=Ux%92Dq$_SAV%sH8#JP2kUMhI9Cn&Kg&~tJ_ukNIg0#}w(k-E6K@RQ0eELaoiV!8Q*qRBbXK*I}%iGKz=B2czGc)k+$z=^6=PbV9>>DxlE1FpVQ+lqw2hN`Cni;Mo4eW0M55~pvgaCrA1ShZ+p+I@e9Y!FjZbkWeP0(rc2ov@o>l(a<?P1MO?(q)tcO%gd;*eu|1qc~V(<^Qy+Wk6*1!S)WrW#TJPy*%CvMsVIdDBBo^1&fnX)!kh;Q`|?ptkA*t#hpU;0b!g1docs5Ai}QYI^kDPn;<LmFPvqfGO`d1y##F_8ZW~Cqn|W^8}u}OUNt`))he9yKcK<FH__KpeX>kl^v_yk3FsLgp&~)~#>(he1&Y-<QnYvR)xx_2g#{XoE)dHuA+OS-bkQc$F5@)2M8j{z=8=o5TXSn*K>pFn_>>Ch(Pq?|G%(qC-oO6Snu%s6e{ae%kvVn<gVS>KTf{xUN_(=|926o?KQhK~3B_-HmsBp3;E(ak2!kM2%O<5ciCBsuzcMLEUGa>ys72$UFsl>`&vX94j$(=!qu_JsJWt6m09@41v&tp7+2nj3gG00JKYO4`e@qd;|I20C!_1m@#>CL)IbNnV*NP1KE5nRn`~$jD6)UWc0fN5Bk`DNQmH9+cA_`%J;l%c2-*DZGhm>@tR}RUog5>LtG;4)WSE1bwrLk#W7{A9vPEIECfLo<mf?NLgw$zThb0-86xIxS9z2a`0xf}cx%!f{{GB{Du*ffd>07EBiZD)aii}DJImmQ#K?%_CDX!%zexcnu<QI#0W5o#eJp+waNf_WAS4N1$hI+?dtS60Ss;VMkKZ|xScxYb7E;7EdB+Qo&{HoQsxWmzHGH;W!wAd8s#j8Vz06J~0p`pIKTuj!YINk4|?xU_-MCeY9ek~fQ|1_AD_N+9hAdhX+Aq6+lwHX5c|VkCIk-}bgdJRJjD=fP)*#;wyUsD$pG;3k?l`|{6)T3%n0k=ic>aj9#v$YF^-Wjk*x<+y@a*QT6GKa|u!Ft&5>w(RMD1<<y5Y!vwKjt<HOV|&<+=6y$mEjMaN6!ysaocEzItEz$x=NGQftp<SXR&jtq>oKO)(+5e~Q%9h}ddH327|X0549U68izhmPF?eo%@i_T_qt!61guI9VCs5+GsA<E0$b)Ss%l^ML9Y~vk%iOm#C~bl+q4<6iO%V|QoTMxe0uXLWLa6CX2)(Yfe>vDn>;<;&^T52N8YYt|t_TU4Z3?`ksINFziGY19J9U^C4SJ#_{k3UX6obi*UZohx*G{6-F8~euB;<@&<wv_PM>QrgDv$P5>y)*a^X+m4eAYWNFtAEl7*g}LPB@wvXmj9kJuS&H9Z3vW>y0^{pFfsaHhs37O?I9Uu?xnrWFk1Wc1?{i-i<1uPm6Z<3SkUqCi6#dq%^;D!G;)*6jvBgM8%BL(fpj`PV!E2C*_a;9z(-t=>M~zSl>7+HG`yaS&|iNT!Ppx6vTANGQjm$mphWeW-^T&Vpg;lN7`<*>g-zBSY(U@EaML9W|W>9t26n$5cYNCT)QtDBFw^amgA<dJ4iuVeiF$K5M5MOf_X1MnWb})NXZl?jahlezBn_>ra3_DrJzZRcu|c|H0XSGlv<#Pr->*WqQNcj_~LK&*VPtANsAmD(|`ra9}QRpdH-P@<tj3(b4WxrKw6Nt%KcFQkwH`2NQ11_O2k6b!1M&S1kC48KL$HA$S$JK<8Tb_%c#&z8VAiu4;1Usht44-gnHDOBm;z}(fBxDzc~jtbeTXxgD14vR{GEFoqgr!#%gl^oX^$@mSa_`u+3}`h5Wfvw=Ui238h^iv4Rp=r))1EWzzPPWWad4w_p9xn{rG@mp0aYAZ+Z*#(qGigPQ-I+ygXcAvd=urm5{~e~YUiEux%=Gr@wPswFdnGpb3m#DE=ve0oxheF_S|_i20Eb16I5U?Lk3R5of8OriCEg$9V3u?^x2RbluQ4`k}waz0s3fOQa1uIc<+B^-}FO1m+ym`ep`BgfuJBiuwdUJ;$|3!$U|9kmFRYyQNDF=Y=dYNW}t4(R=%zZ3wO0`c|r><DsmL%jW1=>gq?DC}&b_2x;)>bU^w!^tU)l1RgN3Rz?k^?PIl11fwT*=)wl<?~=*&fdigRq9<n+dIgAJ@wwUzLO^xne;zeM6YpMhR5UK{}j0Ye4wYu+82WXFQBHttI^tmmS9ic33rbGyc*P$YFx}&_WS$Jh$%kXftNKVu>?n5t}!;jix2I>c!?#j_0^-H1vU(~z-B_KG*}odQW?NwRl?QeN*bWeo$Jx>F$Rx_+*DRErN#TBP05^%H`6w*e;I1nvy_cSuodQ?)%De(-!R&7$K?JAWFx`KHF9CXj6^PDX+kx%RL=!lo#;ayRLW}L<oI}3kETi!iuhV9h^-Y039jg6e~k^mv=PuMV(9sLt%1Et1LldYB5;+7M5T>o7S{#hb361?bd_{?#X7IDjt;5W9B&J&+%&F|XRBh)Na_fs=prAcQuA!IPThn*DcIfhFH?<tuw)0(QgMujGWbT3Vp|?ebYpJJ!2snU$4C)Q5u2xMkBqPwx$5y4z^XfYs~tX*(gZtHNZ>gh0p7^$P$UPPvk4TC`=B1HjU1FAyg;Ted-6vwH4H~uu=c5}aEo`j-M|;jN)Il%db1C-z3Rwch2CqDM2&9lLsYnWv&MO-;U0^gtEt0e)Sntewh~=oKAN9Tv5)TFR_ZR$W=PJhTxomrA@HF@aKkHF{4OB9fZ3ADRYDQhEijFwLjoN={<>)rL4_I_yX41NXvbWfDuFZ*;Pn&7Bc&6Dw5<x6tyPjdze6GBp1mNu@7+K=yS;arDQx3Q2m&h^6CZ7FwKtl;6L;ZffDDLh7kSTyZJNP3D(idKJP+w5C<DY0arnyx<s|pVa6^=goSpuHX)OyC+*A-zM~{`Gn}iQS7GJ6+uA<h{bvUe1$<(j8+9CLm&L-%>x1XA=cc2zp)&Q&RwuaM3f3QzF9%1|{aCerkb$>I%A;R|;urToG*No76tV|G;B5)_1#Cj#zhF?V9*G?XkKAl^Fpb~Ik4Dhx|R9hsPd6Fl{ZGXfMrdzGj(l|)Fld>O5ADtSIBg!38pna~qz~zT!r6HuKP`<T%WTy<E<1xr2t|rowtQct;c93<5xv4+)Q=W6zBy{LHU}A90<w&^6wwz9ej1n)#27Po2cfIpIp(3$$4a}dPtW}|Y0XpkQI7P<i3a|205mJ9rQ^-oRW8B(-_-B{Di_eYsYwq!gm9Gtk?+4Dk0g1yG^ftxH5kQ{HlF2>dAk!?gLlwX9@PQNv0$C|qF)Iu%0jt!K)1wP&(-c?I)zh>v;b7j-PZDm_ybsqk6oSSfEQ~Tf!C2*LJTZQP5qQsaL016$#`6dL9-q*L-ULjMU+^kXaGZ<o1c>Uq-DnQNNl)Y7wO${{Kw!%mUg2j|nAzP+Vb`E1gQX#hcylWWRQr_ME%?-vcAfIXiFxt*oz`O~H|IaU#aZif;1&KM-;=F$w2mH3^CPByMy)}w)`Uv3q1j01)-&qAVRd>ogZ)6f&$N5hs@)U3=<qvLoKa+LDezW12g(vC3E^FLT{o?;n{t_V(_%|V>{swLX!LEXfP_6G95R}eP;jGqk9idLv?QLdxz+N1Jpg!WTq=F(GzI{b;7pdVO{)c#h^Gcg#++25zkUM{IH><#;^noh<sLZ&pRm0sB>700FrV~VSkER&bV?4CtUZE5LVig<)oLwwjn#0`wc5;k{BGA}e$;qM0`kjKK{zUIMK|K0R#F;RR5IW5t6v1yUJGzw6b_wl&OGYMysPLWj=5)#yHdAyeTS3D9U=}Saf6-f1?+RUaC}NwV)6tkJ^U52{%k5{E=7fJj6PJm3Ios3!IC_Iq%kB%4CA#8sWD8n7-LnROk9~`txURD+aN<4jfu(-vSK*~4*)2mu?wH>tbvLs>HqM0AU1DW#c(5Txs6}rD5dyp<*HyLWa(KR>h{qGGILjkJV8e0G@y83oOSJ8t&N>h{e}J{k^YWu_I)dFm>9al$22q6Fy$M)Kx&!utvn{Kp6xXxxvHL^gBtZIE9J?2;${9Hm=O<ESaE0aCCC}t6{>K3s`)QiNZ_)e6f+X>UppIs?f6K~zJExZPSQoqp5pT7zf;<5C0Fep2wmFq?GZ3H;u!$-h;m{DCPIml%W*s*p(+CEFZro(9Klx2EE{M5K2yA{FDAoRv{)zlC0Jj60te4k_)@Saa3P8H6<tLM+5hllu^bGR^p))7W>iYxF-ufq94tEL>x^Ikxu~3M4rt?&b<i|6&@zCgEhg4CXnTU~G_f@I1c$X+M2@_g-+0QIV<04SO{l`O7r0OfPs|t`wl%dAl_CZZ{sb3}%q6T7a%VgS^^%tC`*@qM2VkPN;n^X)D#@+tjA~kj!;)32ePp>~SqKQ`ZPqnY8iGBSA|!uHPQs8x>#zEZNSBWem&B@lqWe%RT-N2BxQ2R~ujxnK)@p^E)?fCY2beM6GHyN;VvfB*x@gZvggM>rp1~SnoILVxB7CaZU4cpxBtp&oge?#ebOqib$UP(TvtEu%20r<$RXO|KMz`KG?P&@CEks#w%6tf&5(lgOWhc~85z)cfAnHVKi_pVG#`bK@EG{LvT02M~1PX_Y=jFUBoagXmO=$_ZrxOKLCObOe%IsIy9OjGVV;XaVuMp>|Hj#WKjOske0|G&MI7+~Wg@Q|ta0B&tljdr(g+t^bW-ODa=wAgnr^;NBshFkc*4whc@l`1=hO)NjAG08dZIg!7jA>|8Q%N5;$)?QC@+?`jYO6nPHTQ(cg$cHp3vo=@3h{E_F11x;orCezj^lfkenRWA1ypT8<aob3Q2CKG3qw7t8)KO15S`^=4k4yP;HA*Yq0ys2^u=-XA+!z&iQ~&ftwXLq&51apWLdI*)pz7C8yT5J2&&=1mVPF|qw$=Gz}iQ+2j5d2{Ph6vH%F$AxR3BE^Uf8nvdf=2!>^(&fiOndm(Xpnqtdi#30PE;f%FQS=>s;0kp8ipeOx|_WP#T8QP<_J-?smTLk_%K)O*$@gTK^MS2(e!mPSjLCvS6ST%UkO)9Y4Fk`>Z(f%WG`7U?RJyeY)=H|{R0fiwI3BFLOI*uZzx*{RB9coKdpjRIGyJ9~)GFO*%vi8T<}QXJT|py9Hz1(53U!i%;-Sy9gLPUBpIsF_j|B%5X9n(RiCX5FHjdM(w0Wsy3t(K8_aV;T}>)UdF-5n#B}P?}Q4(^_<iVfw-N+w=?dRNAAKaLVn(bIOyMNj?gmp-Ny27xKO#TK%}^A<<nuyt5b(O(-HjENvV%9+4X+@1Zd;Q7@1~S`xJ3cGLnCW^3n?-v#;EnY}#TLpe78c~Q7jOU6J2HGSI(jOs)d7_kGtx?aU#Z1gZD^xG;R_J1urV-EFI6HzAV7IYC53edD?oKc}>#uI!&gS^J%>QFp$dK;;?10g+bZ?#%A9s9zv2?UQ|#pTPH$D5SEa36YjQKX@p$pHS}Bjz*P!_CEAH9@{07e?#18IecX8DgRwfMFhn2oi+)4xx+3chLG$>dJZz28XA1<vy{99%BMeu+5!<{TtN2*Ncgk!4`s;<b;)0QuN#A$Tk|EbF$=|P!v+|XNq)+#f6Q`D!_-tLiAvE1+pk{p&;^e&FKD-bUTnKma0ksD&yO$@XK~$U3Fe*YThk|w)L+@YTS7#+A>`Qb<J6_To)3Y#&qhsDEFshfolU}{NCHBWs?vwPUt4*kT{;A3w4#<&n9rZx{b6PHv(6x(g)VC_)$E{B3=4vF$h;mq=OztMUI6tkg2!G<LP_ywer_ULX(lluBVAmj{TOl&a`V4sulhKH#DzBZ6s@5UwD_b(>`A$NST=Lr=%)_6@z2I9=R!E%7sYCuTWOA=M9edniQ9eSxS<soo!&F1%2pfJ$R)RQ25%B5!C)e$umQ}s8?4||7Ar1`VW@kQf)!nd#nq%w92!x2T5dqJT3h^$9sV38NI|6l46Sx1+U}_C--M&Q5X+f93dTz3w8c_(Y2|fpghHo(y5jRvI=WJjvyHV;Ae>T#IFwE#MmJ~(N6Ae#yS>cHVUX8kql=2f^m$8yJ36LHa0A%e1pZ}tT|=DqvA0v961qoR-qBe43dKgTZ;6(cWpEOODbx{4Wakp?rAk}<$%MULc^Log!2s@TX5*FU=ndh1^ZRG4BEnCsxL4Xy~k?C5(}#8S@<GkhG_RW{E;-#v%t>yvsQ=$-7i^xLzhNasFqjO`QiBhq19b?1&1>t?5564NA;yrs{Z|9S~wdxTm*;hcr~}T9dqRc>EY~C8t!^^-3xg#qO%a3*nq(I=<#(=zd4e6*;I&3U@OEd0-OsioUW;CzTnC_!qM&tjjmF6E!c(o*1US`qOVk!-PqZ&!<8WEqlwuFZUJ?&VgIUEIB77BvP<LEo=8h8Y{Ear_f6uMtRK5$eGsELPR0maGgJpRg}g5E%<z;3k_GzI)tyH^xs>LVVEt&K1m0g$q0w(nmTX-`tGd`9EVa`~6(5B6jWBrd^N&ZQ0$1t)NDX!lJX4VnxR}n9r_t+Y!D?16)L?vUZmeSKv2ZYUr-fthKFFbAy;e~pppQ2b6D?|8i0(>s3pEikhl}tjl>t#Mn0K2S`a%^oGz?t?JK0&!ZE|o6S#qS<v$FHb$(6=g+zM#*PV?9hD(Xoq)iB?}%?b?+5#~w-?Ylyu729t2LVXrpJ6`I7s-zX*y3i@b^iM`yhVc@9{3T%0JgO2`3>!z_2#w;}XcP)?n%o_2lls_}CAe%O&#`{o$PBCK?#-Fq_ELKU@0Wk~@Kmd6dW7GH5@*pEzume3Qziklu0$sw=Lsa*<T9+8=qzdaZ9w-_FrtF(cs3Q9?il2UpkarL2qMukNGmOtR&W&(C<0y4_&vg0gpMJli<y#Ctj&}TN1Fy37C-~*o#5u)IG?Imb0F&-Y=sqVzIzxoZ}sr=G`oKyVC4*K8g4ctfbH<v(%PmpP&_Q=*ynI-fWwSKu2fmDZu>NQZ<c99138<H{FpD^_I{5b#ee2<WeGpL4UdjUFnX!%YE!q6xe1~{QxImJ=TEVX__;G%JKt6XVsz00CxRTyg9a2iJ5VC_pf4i?Cx>(?)R@qqzl^WuC}rh@TnDaJwD#sQ`cBKcZQeqtq$vDT%{4{R4tC%EtMbYsmIBhV#j>Ddhbs7`y7Ma5*^0CNbrfgO#GnWe9K>zqKSzP5ltfKeClv3z5+xvK$u(NJuyPN_hpoB%=KUPO)GIw(+PK%3v!{h0Y}{H(Pzf^x_y(?+0++spCnhTTgMdatI1juS*6c~gUUz*+R=6!+5V{Id4{yQkf)Pe1<?5roP8_(|Xmpr|Gqh(ht190Rfj8N39T1_Q6y)PGHIjj1huo<-Dd3(X#H%GWIk+^|+tgUU#sjVilq?Yd*2|*Mz?T{otJTq=u5sR+b&bzMx04>`<vR?`S#~(U6FXdX0r+~Gsx`RKU?<)$xAMER;JKR~oTpZx`Z`O=?~JbYVaxzVosTG)`JUacfh7gx=nc;$mD@dJEdEN{t7W`wqTBQLIYyrGKvYHOw<&&jN|}~dq<D|*Kx}S9<zRwVTEwCLA_Rm%qeuz3@WwI=P#y%F(5TX^&08!UlZC}XFFa<=Sa1a-#j^9w!3C%4#Jq)BZIFsprF5(07Wm~cuD>>l3ZpR1DU0ElJuKSw1_q;GLn$pr<ryY*d)W%aP51zN8K1q(L0NuEgDUVy*g<C_T_>fGN5n=|hy4IyE*|8WSKDSafNNJ;`B%^MNw(AmAG)c$d&O=Fr(lI;Sq(Z5dAYFHW~kf|bgy)8-K^I=Hz{<F@HgF?AyoJFpq9zB#6g0Q*!*avD{g>?UpHEJDLO(Iw~P-w*HdHP>OLpnLfXp%@p`&!$0jWaDpAiz!8;|0EuDQ1ZbNwqEo=Us&qTCR4wV0#2}@Cz5)XRSmDgD{SV6SdT`4)%DW0stWgpE(VEofMQ)Q%5&nN4-Uqy)pI8~~0*Et-m8}&00q!suZiczx9d#zF~KhBczz<<xIm~=|`@4g$9+3`uLl_Clq3eNpL`ze1iWN>3OM#0+>saKRVd@QASI!#kq=-DLiY3}x3tepkC0m*yEyqpF(V6?wKlffMkDjlH(U?Uk5i)1+z(`)|=9#L3wU_B$v&QKlGk@AQVK7nPg?YP@N2yP9i&YC_M(U~S}olUY3Zn>7MTb)DaX7{JekM7!Twh&d66)_ul?M#F2$$0k*%$GhPkULDRhgwIHJt$%$VAmi@MsJ1+HeGgiXz4hyZW~+ybZje{oO3;19(oW0v<IuucDlRHD9ln9sU|%k3p!Yi=s`S0!4G+P#cFSeq2|%PY*q?-^_hOVTp?^hVMENV(-gHtXL5=4Ez@=r@ayOX2UN$fJ(MHMQ1KPS7<F~TUEIwx*KzGXQ?$-4A>GYlY>av$2&fz<0V)Aoi2u<sr{8um0Es=KBl@|Ve^c!v&HEY`|I`MdW_FrEw^_qv=xH7NmirJ;MgDAH*H72Tt^rW_%4^b{il`i9Tv1N%Ecl-wE`)h?OlUm5`v?7VUzuvEZOY)MF52Hm8@oOn7YU2wMRFA3>V;F?vX~t`^ApnxlDTQWTFk%~7&U(5?|Z?{kW^cd(t8;bv;VwR4$xm{(=^BLdD*2GXE3|0Kv85NbTDj!KqhE6<a+WFqV;6^u_d&KZ^bG6niABx>bQ>e($X5r=;VsiUdZg!0uz7l=H=q^^@gkAS5xj@U`$MhQq6N4I4l@o8;jpO$f24GgK7?TrA%4fJ_fv3@*u>*OAH%}0IazsXO3s?x@>vPa6#PzU^j#wJlo@QtDAWCsv8mdkV<6N=osy<xnY9?p5^!wDWfbKNvX9Ah!hg$9TYeaoEEBlKn@O@A~v#i@GM1gb+2h=JAlcaU=pDYcCZd@H?_*eOUD49iI(ZSljYtuE$dt&Iu0IDEDSXBh72z?A!P9(Tg{Ia2Hrw^XlrS((OZ^3%9-8c<cR|?!<F}JQakT%F`fQHhK|W5^*Xg>WZXgkT9shbR3;s;evFEvDu7~ow)kq{jqxJF-*Q>f+VA<Kw)!g9R%owm!tO7jas&7uYw53a`L#Z%{)KbbNCWwL+v>Hh@#zu%e8oSAyk7>|R5|by^DNNto#pKe9FAYGE~D=}eo@tpj_d$Z#~rTkU)cl1F*RSRxTmsOvlE-VvTowR*l9)bmVYz#I2pV|Gt!Fe|0vTj-C*|=qNTjULBal%S~Oa91eM%dNou+iL{hv4NQ;}V4qJY+FN%fb_zBb_cpvnZ!1Ks<opuN%X@K0BBiwL{*PD^e7+Cc3`qTmJytU~FSP^~;U$iJ14~$xy5TSo%*d*Gu(tq&}B&0dkyZrmtJ@1M`6y3hgOvckFOexa9geU#}>=&rr(#>9&mey(i7U`5)ehbwEjdz!SYu11Kz4)*plVCl(4Xp?;<<2DLS|@=wl&+Uxm+h0HvgXclMHE=pe=r&6yj+KTr6m10mv?Z{fK?4U^)Z^%P0B7X6ouHT(gvn%ZLd)$G)CbF*4dB0S6oWSSUri(!`-5yUUkyD+9h|UfyRJEZ8t-Z&CdADTRFL_C@5^c@y9}dv=i?J)GZ^b!;?>u+OIgN(iF3b4ZQ3Xpyv1kat>WOODm@RYM0Kf2(~Jbp`dSZkU@j~BxPrOn*2Y#$-R5gvMT(YQ<np<XhM%Mx5H98Ze3j_+6|(8yP_{WG6g%<Cqw41{DY9RpK70R7ySlM0kIItb*l~u?Of<&RrElVAZ1=t&!mp0EJdJ}X*MAJ;+|O&CBItUZj5-yOgk@L#unBRI!v*bw{dU*a;uLgKxep*Fh7dHhWoL3Tt6n3yl_1Njkg`+R~KXp-)1ZE&efJZg&(J7M~H7^q28%@(J76=37iYVl#<VI{OdCavws~8$e2j-%4y_relj+k`vWS*U?fN2aB6cf%rL{8;vc}3I4iZi+~`4i4<?(zWIzALOw>l0(OUX9zNH>ww9qaI&M=)qm#tE)+({;xGMiA6Mhm?kV~nu~GcP6r7y?HEFI!5cH&L&@HOy4Y4_U|FIiQ%lS)*g@-SJ6o{X}iuI$qW{?R3g-+W8)3T^Y|SeoO!lF;6O2l5|np*20G!fHkYeXq3$DgRF8pl<^DWF3^Kn>su=;{Jf*5+ZyVZrVos_V(rAB)eeeQNOURm^1=zzb#Va#U3m%8X!&sGR%mQ`W;iXoH}-V1_oouJ2Payhi<wePbj<z|*^f73q`rjS>roTJusl{P5~vI|*l^8_s|ge8uKH4~s5VzmV%nU+2w%39sb7F3NQC1ug}X!U4Wxx!NUK7c2lJ#QiEQ5QEfS(Q8Iy<2)HEL>wvI$~+tg{A(_~T2gsKOR_|(Q}o=zDfRMJS)eD6e6g_D%yI4<h6gPb;}%uN-^51}_VD?FLlo`wGUmK$3s8~98ggp@A^+c8g9N-`KE)468Vt5^M#%&d@z%VXc13MchzmLw#WtlFe{p%&@4O;r-cs}eDtA$Ocrdqq8J<(cJUF7IU)=Zc8SMic~~u6k%=@uhOgNQ@SDR2K2kUEOMyQ6ndP$AnfwqZsEcm*d;t^5ttjQ4l7*`$ZJ$6FIUlgz?3N9P-C~g)qt_M5579mTecv3+V%G9Kvi%p$Kvb*D_kntWs1*F<p=6p}dFkSWrHmFVE=duPnA+A~TQow@o`Qnv>$p4W~l#6qSsn%N5Z#8*}4V&lZso21rOQoh%jaO)USKoXMHeUlyCE!V^joMGxtx#O#7HrledUu+yR)r@1f||IAdZQ}KD%FFH{h;|WtVr4XtKpEBkmJro%d4hNG;qlnLs5F#CSr08`QE8hz}NfQFH@mXg2G7-+u{p0edKQI3K_1N<Kd|t<X4rQ-P$P2Y&>+)+!S&Fr4QolC40>LqYqhSVuT3_eT5gbzoi;soR+#ztEUuuvu#!mMAy>~;cqMMmb<_%j)*y$v)v50u4cb{E{;<W`@sn46OiCP%9<7SW3BqY3;`j2C2aF`nX7Yz=~Pr9}-|NfpeGu|2;Vg;g6(s6AR>q#@I?}PQrSof_D2vqq|kNYftarmZ5CynBmrnLPe%Wel<jYSbm&_a7J3al}F)Yl89Zf%xU0+K(3lH`5K;YW6BM;YP1j2GF^C8<?NpU+3(V=1BtKK#^}OSeNMW~kw|s|U-loul6WpS0uuU%0zLZ!32hTBU9n@3mJRFTeg#F6?SMi`p|dARSZY6Ci9AO_RL2nLT`*mP!1L8N6>~KS7buoulIZ{ykk*+&Gjrc;JSH4|*>RDI^H_7`I<z{JXF0Xl}84VdP2UbZ9v@+iR0eweS5h<jsW%LAs)}BqrPAoTlmW7-}~(VDny0HZeN8cHL)E&8NTn^O2wDs*^^~B#^<ec8fQuD3$Ks5%Oyey(`((7MhP)(d7D3U|PYn>rryArGQ<zE@d=ArY{IwY(hluQq_%mV1!VQ4~`A^F~SI0x{eKvjf+mCBLNS0g%fsnD>KPn6g-Wls5%x+iG*=u@%>7ufN&rj98v<p@wuE}*KXF63rA<;G?fx%Rnf`OiN4%&HDhtC*)iD4ER&;y3c`gN{!xS=_aiVN`YyBpiy@Q}V8no7h>gWn61Gf)_)%i}Sp^ya2qN(R)$D+z7Q6~C6?zBKiZL<@ioplo*u^JY(7qCW_pW5gFDr$~Ka(#%!}=j~8R5!(IpSkl$XVQ9OiB#H!-tLy13Jybu1GSIi2&O^LjrsR;5HK-xDbuV3PJNedW9axq0-q!4917dO-=9BpU<cL^Z9%(TuScP%OaOn;qiDfnnx#Rf>ttqYIKb5{E*@L1(}k1zgnR#rVf{`S)1{ytpAHG3bSp^%@h+F91V#?yjCMRgfhM^c1;nT(PPZNL2J9TB;Q(5__;i+!akqNXMQjzpGj(U7B;`PT^v^J)>qlKZAhf9n=Bx_A>lNVku76xs;bg9Gp5MPm=QFBaY~A26q|FYK9iMarjo2Jck9zM78O-gdQz!WaDjJXQJHxX?Pt-WI29l?nr-XJ2P+vR##YLEz4BEk@^m>uM5HZqnwVJ7P#Q^t2oh;RG~GtiOb#G#RblirZAw&%iiZP;M`|HJ+LjPa)4E8CBu%=M%g_n3PE#aJb1{Ansk^u_h|(6T?;C(w$S5zkF*-bHD#7Uv0eMiD(yrpgqi-(ORK+IR`2JrQ?5G34G&`Nn!X0#_DJ65IMDOzOMl7UBSCHlgI_Xq`G)>KbgH0n#njRAxJ?9jO<^UO*6FO}|pmfxVp0uJF8z#ER>4h|nWIQS#Z=!%wLZ;6$5?4$c&a5sAYwB!i(Q5msPMZc-DkoGzPJo;s!3c3#T%b+IHnQ`w2;f;2mqkwx4-u6U0|5^o30QQ9z|e(rmnVnCMZ^ffGIazM-lOF8G)<>7QjSU_oGp4JB=hO)I+ev~woR!GZLT;G^``5(DxUj&J}@-mJrD{CNF@;-g~6&pp(*Mq$IU33F!Dyo{2lorYlg94%rGjHs<F47JBJ?^T}X5o(j7PK9C}A}e++h=2g7EMEinyY%-=3`b!*OGcWW8<Vv=LPAoM_v`da@8>*PwbH)Z?n8B-I@=TK+$_MO|PNdywT)(E91u{F07buXo-lN0G9T_ijlH#;H8dL5PClRy^;L{Tj#W_J<7W8(ruGH0Z((`=E>Ip-W{y?kh_<F;RPpuFXEIiXLg$?L{{5c-qbFyrI>c7SXxTvTFm2V`jcxVSnUI(+zW>9|NdZgLvx8X5Tzfip&yjSdeMzU<nY#l?F4l>@?Yk<~vu91#2AyHr=H(f%s2XN+G;#9-(Wx?sClUlE(z^!WQ_y-V-)@WNOr6ei`udB-kJ<HhRHO^??n7sf1XDFMPVClL`3A08STAUH&bC~#rXIj^SShQvn8w1p&E<MLgqvoj>|8$0%<HOD+k61e$|bL5RCYP9TqH$O=wG&mX-mKm)^s04b4-2e~}0Fy8P6c!Rl1mbW!7>$Nu5=ed|p~n$PP=t%3cCa)G%P5xN8AXtBU|>K9282lf#hhz230l8^&0|rBzQ>wag-M>EiPX@gk64u6@(x0GWx8#f1oPKL=PV}w-pGO{o)r!N(Nbl45<_T|A@}j9Ft#fr;es+YTRJk$|C{Vq=ePB{8Nx(4!#AeXTAE^BV*=idR!q3$$AShI*-<8)yL_{N8;^bv6lmMgBA5mMiqd2AvF_ly&V0EkboH7RJe}RSdlkD%y~8L`7-yI9WzpP+ZZboz;j)63rwHhlXDGg`rMKAcd?9WRT}znnMc}o6{a0{EhLs-jm>9KRp^1fF#TB)Jv5H7FC0t#kpavSo)Mq!i@1)5)#7xn7{ovLxK`dY#3R#B7*+nhdo1?j4`{vx{jTeOd915Z3Ee^?716>g%V20WX9Co6a2ae{!QF^7niM64yy#t$W)qb>T5fm*py~L5w*8{0C3lR4)frX8N>mUYH#?x%?+Ev+d1}%lB15b4SLJx$hE<L(NYt+qaNupJmD-nxZh29}X%T!u$OyPt||29&Z>Qo?<$O^rI84qpWrB6n)0+=C<P24$)qoL&oloyLJcf)|?(n}_KI&)E!{X2Ck`TFVHH3*AT#y_lqr%$X?ojYzW#mB@q1Rw8kyQz^jgPXDepBM#$((zL%78k>29Ct^r=pL&2&Be?>ZPIr$dpBBXy4Bg6i*i~K-RWnC*kD*Wj6OLIFJ~jll82sZWq1E&=7`x@E!I03ig4EDgYWpSeo$V2aKTTtfw3nRidrcqOkT)Xu8vGejC#dfd8+lVU&FCE&;w=dA<J1s+ZEUJtKoYF+p#>MeM50qaZp*;eGaPiqev$CBQL*!<9xri=DvC2T3u&P4#_2rGg=@ltmUKB%H#B;znG_8{VVV?iHWA}3<jV2LMR%~c$VufI<5U8)z;bEN*9egqnXGOFz&gu``2KELXfHt!RI`1XvcaLJWG--#?eGurWOgj!@s4&JW<a~alU3FM`ic*AO==NJX3ug8>%KOtAHhIBYA~u)HCpXUN_1@_nSRfj5khmIOp{B<LfQTXCSaqL-5^AR)%8WBah7#_}&Mb*lbTl>C*%eXgL^WT=*M^@OHs7nex*5w!p^JA0Vr1)k{FaQstkCC96caSCm0CP7}33vZUdFFiqJl5rQ$F@*tX`{78&JM)nBDUs9|_5~6LqO#*+6U<RU_q-ZcRF-a?62B)klnYgY<^K!MZ<@>MgelQX{jqqy5FdP)2@r<7-qVR6BG*FfFh5t;Bf<L^5+cP;qG1IYUhqHe8c7cincNP?6w?&vsEvQbBk$QM<E+tZ@i17##kykcTB*-v@=KNFMNEI+O$haXn%N<x<yM~Z-K(Xp8gK~`N#avll*6+#c(8cy3_|r5^_IiFc>`1s74Ak+CjFJND)PZxi*)e&RZ@6Cl5i0YaN}K5awY98y1Zn*Nui=ZNKW0mh<QeIp(=A-n$J0n5U!Zem{`m!!smqe(t2{(k?iU2xy*_&Kj?06GO6x)Md!MOl=fe`T9P%&i-sF&);v?WQ0u07(@&SgMlRHH-x}K8(WHL*2kRJ0_5NDAKw{E&^!)ekeH&eA%KM{XyN0t-*q3#PvC7+++-2}|!U`%a~oy!N$6L*Nyn<H5t(r7m0HI;dn`S9*?*N_I&YvsGxo*weu2>&6q80h`!$(!9_FouqL1wb>kx^*n8tn}3?iz#lUB+8Z!MuB#GwVidE!r}=nbPI2aYb)SDl@hGvbBas<DF90kZ#&e6FzpoA;Ua?pifl!9*NRRH5|3%uqay|Axw(NWi!vAsB)q%JK@;|4fto=Vua*%+E8`3B*#3Icg4fi4u<hpI$Bbm;Wh=MUMN&nXq+h;*%m}7@fO%FuH>0*pWme|G79q(QH&8w+&VyiPOygN67^oeN52AZ&b>!&5xVxL;rYOU?!P?{2E)P4OI-`jOvdxFhtFB|fwfkHKr@+i!Vzoudb+UPw^lL@NGo9-*#5<s^<FF^UQ@I6og|Yh7m8io|i$M$4Gw!i8*H?-TFJ(<{i)ed`C<WG{&4|sR(=$a|1V_Yt=~(f-PF|s%>=Ka?*M_bKkiRWuGX4DTcR78M?Q0k}s(na73YvNKhW?E}<TWA)=19JDhakus4gIx8KRXcxqAt&bdRSJ41v2{RtpGDq(g%~Fap=M^Jm1GcPJxEnrNNh!d)shGtx<_FXMFYU1xs!>MY(rN^%&4JK`HOIASlGJFfcNCP_jId2mil+?QaFh#7L?N4p>mZl-FPcf8B-G_+QQbY=;Rj43Z~hZ?+CVqRk4A*s`??q16Um6sBhYgdT7sSm~{`%AL9f2v-<45}f9_b8`rO;)_JK8Ze;5tLBHX+c?-1dSf`4mk>x(b<8unBaC1?;VcwPKJn$5l%5tNL4vwO2O+?laUvBrsu(4TM~kq)iK_qM%)_~UkQfNWL`_*wPDLLYHl@@;b8p*<3FoI=K!L~CA@0iz(0t6zdUSOHq3lMvfywPCQo_Gkh4>CPbulA5;#y$83IP=4bZiUn5t*VIJ68$a59jnz28x^FPC<NKPU*Ey2h>hpqVQHxX+1PNeiB)%8f<$bw^vDef$j)NdcgV$SyE?T<q46*>M^T*qRs6t!j)q81f(h=cz4Hz7>_{c9_U(mHV(tS+3wX^7sgHeH2Ev`4J#aOYT*ydsA2QpHT692^>xUIr0A68B%V8c5PysD$vLiWLHwm%iFi8j;<yV=KRnpkhH;e^478rttNv_AOVjQ!I|tdmr`gUkBqC*HltitF01bJ$VS73;bgHrmWlEO&QmGpLXk(YQ(hV}3GjJ6D*^Q+HZL^%#C)<f{1Hde^Kqp~!!+|wNqsl@SOD+_Mvzu5UZVm>M?n3+i6bL43kq(S-+i(?s#-CzqVUDF*BT)9vcxOcASxA*$Rhof~c@*Hh7#RUi$=sTlaMp*OI1MUQK2m&GV;~DHV>RtCcFceOi+yhrgIxx=Ij0&GRNRuE=%Lo^^q95!PaXDTL}m^)^qYYys-_y#()vpbHj=@aJIXVDmQS(fnN#ssQDfkp(~k;GL(`-!J4nsdWStY9`ILj`Qwya^8(+IKb~4RWkuGWG3>GeO!E5ZLsdrHAtn<<FTmiezGC*gR*!@M61jpOcRl`s^*$dt!wo5@rc|$`cNE+@DaZK5ZJz5AjyytEDs@c|5TJT|dxs3ih?J)OAhG_$9ay_5=OCC%XW0NSPJ6!2E2soW5$xM#UP(={#l(a0YMqIwOKZTHGy&d{yh}&0k4aC{WMA`CEgIpn-$GFxqlQkwS>3&or#xkfA<SLt?kV3WxZQz>4L=-Wgn1l*sY`88!QUcZ3uomq#;Il^;^Jzd87(nCh%0fPelZ4-u^x5@1!kq+QF2|DH^Sz+N)H?_`F+#;3<wUcWqU~*PJv#z&r!G(_6n$vDHf)DTA|Qx)xlnzgRt~`*o4gd=iU0P``8n-gH;`88v#vPkV6q4hq{1#hmk<p{*<(MdQhlxrlOM-D7<kRvg3O+XL3d_{X#M(rSybKJ*vm@S{1tMz10dJ|L@Nah+fo?kD@dpOuYBVxBgOn18f-TLfs_ckidU+&wQ?~{*7ntr_L|wdM@r8B!(gjnC0ZsLokpg!X?l{C@t@c$AqNQe0V*`m>v#y@GW_3kptO$GP$JrbP%p1zJM|Q8qlHo}Tc)|LTO<O<fI#>Bs}t$x|27y&!8y#vzxgVi2k|hQh#h9lAKOrxbjpD!K)3n4RDJlrZyOX9zVab7(b<dd0OushkD2RNMeqqnR~EcwQ#<Q*)-F$A9=X~J)NgV<H?_}sdGna20h_W)l1l5R<BAe299u(c&XPYU8}oUdED_s`E%hfrRvD7so9O~v^rS~68(nkAxg^48-S7Um-3$V0ES}0jY~0_ZAPJ<Do_%p9c{1$B$JVF<45gQxN`d{-qhecQco*YOG^3C#a7#nn(3Jg^Xin+;-YQELu~1ts)e4R1_{~=_FJ!Hm8qgwC0GQz1$-C^S;KM!BV`t=xaxt`#U|&&e0ziNJJg-yq4EwYQt^h2GHRVJ8H4625ONhdN5bICAvKSQG@Lf~KBL^a5ETH^7Ar#hfG&sfdO7zf$#iT|k7D_oYba+0w7WRl@T%Qs%`4>4_b@+fq!O8+A15^5fQmMUH3wGl3?Hot_nBD*u3}v|dcijHTFhUDZcaO7nTpK{})nKm~(1vifNBEm{JJ$z??Kh#v(^bsrJXzMtezt;1?Rd6!?tD!#4BMiZ!taIp#%KV(V`v!m<AD-i)$p&IZf`XP^Rgmirq48JM*~YDH@E4`mSak*R*7?e{r{wR@4Aua2oD4~VCR-{=!{xB+~=t(hD}fpftK(k;Jy=iu-HMNnL{Rc1V|KJJaiaLNtmZ3C%kE)o4qMWARaCH*60OP*Q9Tpn%R4-<HFdC2V8Ir1bYZrD7*D%PJS_H16)8kiGBz!MveFfk9upcm(8FU%`>=O>e+%sCLB6L33;4ghWNa7`|WDG78*FgvxeS~TA#Hjf=~mlm(I>>%sVq4@;11wnyIxI9P?8YqY=X8!I6u`6%S%Q`~d4UG$w0+flbybp6DB^w+Ig*Q1U9@0K%nQ=gSdLB#GW2c)silYTzN%Y9TV!SI}#vlL8pg99?T8;X%S!;=(}CYQ>B{atof3a@;INuI66`-QB^#`A=Y^@x$WPZH<muJooe`^dtw#jvXd?VTDv&XS8hos%cpEpH_ZPVUw`atyx`H8?!Gfkz1=6j*}iI)yYe#^o@Ajfguf!0PBsXyRy!<sMc|ZEC`Q5i8ct_I^6pw&|E>vb39EW0j?CB-3QJ*S!x-aO{Jia#>83IgDm0vn2R6rSi_8ZsSvIr$Avk1LToh^f*HG%1By8scz*IZ>e(dq+<;Lg<gB)8R8auWuR{eEcbsp0hvyiq*uI|u8<D1vN_Cl~(osc5iC@&AS9Oe|2o;ozTgN`FhT)TwH_KLvhQEeY=js(;nAu8M!(#iO;U+Q@$zB<|QTX(*XgViWL?MN=e%C1A&<d2bQxT=gBr1~P^q3B6vei~&Bt^z{OYNf-mP%9U?8rk(<ZhVOG}jgAbV@%xIXPw3Dj^8*YF!C0gYEXyzi^fs?<uq=TqyzfK{2?s_^l3d0qai4Lxb?GU!wUD2;SFSHPE8XGvROZO0WaIvWj4fY8_{Rt_wcfcub&TD7N;rbMs^Ioc@Ubhc3<z%Ft7)$M!C*KRgequIvvgvoo~8mQx+=gKYVDCvTx=6Z4Cqa0R!JUy)S}VvGMLyjbk4o#Kp?CeYS}?{}MJc_M6B1F_>;#z<VMdH{MgKmy5FFbDz+{GrGN4X0CZ(`T{DL?GdYK9^Cp>?`a~FTu+w8??S1`5`mH#!$v=EaK-9?r(NBpb*EBx|8QdWC?h$MWM&dw*8$-g4%zaa#7ZmD~6wl?^aXQk<B!7lTWqr`%70;v+h)8+D40;j1eQKZ4paF(iY*s(Wp{WiTYWhd%=}U>fkS-*S6-8F{{KaD5>WbKX4V0E_NY?n*sXC|47GljjsfV^wS#A&h$AmVM%%?VN;-Ww>@IXV2Im1vSA6(NicLh<sf}78HW#U3EItn&KIMnP#++wC*Yg5pK?D0r!eC~P^X1zME<(D=iCjFTiW*tken-|b0W!#S&|E+gK)(<hy9G)+kTpbF+S54MHHAGr<FjO@)USXPF7iu^{^@@82z8T*ljG#R?(~|5is924CVO}WR6~iLKzLN4fidJ*${=qPYg+J)y+94?}B*+^3IGeyZl_!9&uutd&}3*mM^yK)H3H<?6YW7F(<r;@uq*aaVECo2`#Anf!r!et!dBBDict9>_Dp43YQBc?3-dPXk0n&Sy^61vXMx`D9Q^g)|-s{#ght-g_;khu*eLvMK!<zY@;Aab{srO<hx#yci@Z$LbTgR3Y|Sx`*U)+By(t?BCvpP0KavP@a*p!Y1Q5WB=^MkOU-`(jpOU^`G#!-f&7HFuj+(s8}oO`ZX}BXE+^07SuQ$%I5?Qqe}>atQ~-K`?+-nr(pU()Pm{DZ(Dit*i5HOMs@r+-I{vQO)GmI?WU{)Y4alM0<OSnypqz68{mY-!P;4zyx2!Op<@qqeUXMPaQ>!W-*+nu5Z7?PSdY;Y^JG@gxd&9h1N@^+&3L5|r;y#&V@a<WbYq#jBM10AcBKS1wHfaX;h*oz60|~HwXhEqSZBwV7z!dEDG#8dq*a#0yjJSm+)%RwcAZ+bovA0f^hW3x4HmT%HDgJbF+GZJu)1haVI(xts)$Y)Q>1u*SR+rPTgdo0`;Jw}#s&No0c-@&xUrh#G9Jb7HV<9gy6Re6oI+}Kx!4U@#rg;1qtEAjWu=x3f)wR>hvZ*2y!chpXM0z;-O%@T!D~xeM@LZ)gDLg&KoNOg%8{#Q;Q-zh+EUefxlG&$ve^o(Go0fJ}kVB(CZ^WQDXZd+jva{*c^+STh%%m_t{L8X}O#Utza}DhB8Dv+<V^BM7VQv7t`=q2w1%;+DQ7~r;DkT#7t@N-Cl-YOL3KdnzE>O1Bl~{AMc;wtu<yFZdtwCmom5^rL+71m+Z*9>^Vt{K47efk*QV!h*nkE5r0>|WQkn41#ppT5+-#aBJZ&tE^HZ*KSPAK!4_)eoHm18k7fKnr=L-#VU=-lK$a{B+NU{X}P0QlU3negal^-j)Szi`j2W>11@C`PjM`m|gZnk<4vBXdfQ55Jp$&3@mc2X2uxy5=vRj!Fb^r+t*Ews|wv$*@>{xmbZA+p#)R^T#+IG?&|`w%{@;lIqfIorEZ-pyk~#z(D9MGCdD4Wx$Y9SE(v1JDw*Gk2bd?&!&ASm@NKHI+UI<Jb4zJ98}%Gs_S4r@m2?<f%Wynk{DaRvLcn42o*?H1iM~`g}&Z9!B~Tfne069e+1c9x(}WWYy*^=77!7ubitaJ(F%7;vzelD#<nHg_Hw~a{oZ=MAP<a(FpK5L<@TQV2(P0&p}*8A=rg!^D<Tw|rh~e>r|wSnBX)UID4a_`_lWkeku<rY$8T82*kox_%@*u2+{#P>f&7<$2<n%()=>#@%@)A&iY25heYsH_bR*DdX-;sdHNG6fKM{4h@7@D{bGC3P3aJ)F4Q_EW`}Nt+IOo4PRW;R39^_5V5j+^zc;{yn#z!0?!VEafo4QRSM~T#!=Q60O%J8p@xmUgo>q1c%Otitb`Ra;zpo%6vT9uBmRMkCu8$nf{%;?oWM*jJtemW%-)3ODRiJs$OY7QHe2y#UZFk0#0Y1@<{RX|}=jj1H<_X>M^o1A1paD>;DMc|WUQsY?E^B@#)tqXLVV#^(nN;Y|{nTAHnt>DALVhdY^)1DR7xgD!97b!xoBOS3K_{&2_9nng3iqOBp(l$=@+`c8m<w=4XtNo0O8ig(It4M~^ag9=d98L)V5p(D^PQ*Gh1q7si9b-*mCN<}@!Wlb7Ph#wa?Qpfvc%@;QtF7%VIspvi7-Q)tN@K4;(48JYd~Qkgo?5lB!_~NZohh4Js{K>iUJ@0rP-71(jA)ID%*x|njy<~=ZVbH4VqT<Jr;iiJJ61$iijR1+4?UbEkY#Ch@)#(QkR1-|HgtotfqZEDJs>xB2RXxYZK{7^Sx=nMAC9bofb2#nyxMpIZcmyr>_^R^{mvYnPAG3&*J(8Gb(`vj$VMq2gOk(1m~>Cm6jqTxg7a^3g-GFWyA)gqxIm53jYwknC70&OhTY44<xpn12xz<?7RzRS2dRXeDF0EIhsbMI7{{Oi?*MeyZ&SFR4jZV%#|2CNZ?AdsP6!g8chW6;Wf~F{pcU#CA?qka=qP!?Lx?Va0g(>(n8VOh-j@$|)pE|TsHQ(>gXf>L^Di537yzoDTVJ0LY7qX7#XX-fl?ZswX>eqt&9MpB30=axsSUPYSDzjR6}1tE>i}Dr#$9zjimisQayk<whYj`bE;qOhtT(6UP9Mk;g|eRhSTlP%=1<#NKo<u!$5G2XJl<e{OQf!6Q_;^1{f<Y$bFOQq1~L{;I+=>RMG%rH&VVCug``W1+g2awu=;Q2XOx~FpH;sExhCF%Zs`yfLnRYr@sO*rTp})zK>2F!sxOz5aYen6pA?z5)!x!M4Iw-PZ<6yEFv<{wfJ<o(aEg!4;o?loTH0zkhyC)3e$i+{^dQLW$D?SdrfHHhcSDJZ4B{I0jG5?3JgYyC$3R2gh@d)04P#0wQvFCNPHDemleU?7E+p}fMNxX=LkoN;8ut1QTSZ?^Vedq&jTh}1H8nsl+N2!j(8cb>h~Oujk2T!1grl|Q^YYG8MhNRrz1`G_Vug6pV9D%7-qoo`{?heT=x{t}-JYd_?<C4}2MY)A8Bf;FZ8!(wsGQ)?U#gZvt?6!}bYC}~qdsdhIzsJ}L{c(|SrY%4JohGdXyFl+`0Dwz&uJnF?}L%D_$8f6`UqnQ#LfXI0H0;VBjMFp^$LgzS;6~g{)>La5)%{Rv1f)w*Ca*@K^-a#*AqY{xg(UJQ~fJx9sm3Z10d#;)f308)70*osWN$}jJ?+Sz05ZRe;Ps$Q=CvSYhq5TQ`YH%S%w*DWbM#}y@I%NbvSexrKhq$7VR^r4|iF!PM1U{J@e>m|4a4qh9?rO#csvZ%8L30v#6VnN-zkjgdDHjfTIi@24%?vi?d@~$F}-OUpj}(qHBid2VkG1Zmngtl1Mv4;_19osaGfh%v4qP1F~nx?rPSR-bg1dS0N!eYQ<c3j~#myvQLN-6Z_;lKLOjkQ70cNJX6_Nnv!YTG(b*rWv$zdp-N@8FN7wClPriD@VrR0%U<tf{36NxM?+C$`)+Uj6R{UN^I(nbIzp`7_4~+{T<gKX-CZ4u-9T+MQjSZ?;y6XJigM<3uUmE(o4&!WfIBC&jqTVBLm&)gJfNEBcuD8{i%o5t>et>dmh-CNq;u`#aBSyPByi~QjbPFMg>MK%1$&-71X3W6GMONOCw(1?cH7QHSofqkD6xC0mW-P??9auYZ+1Mw7)$NI(MZnrmmXP}+pg65Rk71gIK8F|(u}xb!HT<^JHggyd<lvQM)9ct)d*e0d9_ipgx@pB47YG;v$BrVVc0s?z8m}uX&R%N<%GU~DhA#n;SmNObO(MLbMd+M4BI?C=B%C!q{BHUTm>0^2M_RT9(6A^VuOjWYJx%HXiKu&m3NA9$YdalpZL{KC8ec`!G&3}zRm`1SHsZ$>Cq-+z5f~j$#3U_T)ZDR43ffo4F!P*H0}2{!-AJeS9z1l%T8wXBFwF-#A44i)gjS&spZ+Z#?X=Zs|8Qr*K!FstRz|`(QG-x{yjA?wTqdb<`nfv_igsYQ)1i~>t-WcwnehoDkQCNFOsdnvG9fGNW9APbRo(|8{WD!Z7XjxcIExV#WlikFe&mVvDMcok2VUFoCZhAFz;fJu;WZa0SDRO(NvA`1p1|x*?=wV<ktm1G5i3W4VuETjw{+iydk&T-rwc*U{&prMrG%<ng+01K6TLctDWyrlxBOH%Ufcjm&eBjS)}^75i5It5lsyO8!u4Mhl6;2c)k*|+o*Qjj0VkUuYvh2s{K}{oUg$!bqas2<<KC&A4Z;g*($Ep%NME8E#zEo?@%N7^W>8(C~W(eMYSqv9;!x(#x2=EiQzCsBpN!emCZ71S>TH($v1~JnJh;Dx_BbCK1qmHRYSwM;WUH)5Tg-S9gHiC=~THVsKacpca(E<$MiDu_e@CmPaRinYigRqJq|hT=qaKQ4o*(Q=J<*O?EM2cKGRC}QocdS%hq@e2DHU!$bW?xtLq-)zGk7ZH#bzB*+pb-A#BXodh2?BDJcfCioD7yMxnrcJ^&62cPs>dZswX2_U+Gqn(E5!B{s?L0+D7t(6DAHrK6l$`E|+M2=GrB8cgJ3%ii0#9c3a8UT#308Y%YWa_V@cqSiLWo{nDnLlgTPJPDC0i(Cm~nV_=0VF)d0L+(J^%lGQ;dd=femh<>}N}8S5Yd_7ry73Sb_?7Jz1kiEDM(~Pu8AXu9O5?8?tcYsX_+%u|P^yz?0y9QNxUqa;k;j==zJj44{T5dpstU&AXqlvXvP3dl*6O0#)N!aa&@HbZu=DELj<%Z3FQ9yKxZVDKfTh#o27TC>yediIAlb(`2$NygH&{{e69+&0m3kO^C3c4ooa`b=DuB#YpMGq`(#AHhMUCj7d3&5*LzJL*b`#Nk$D)$l)vpZ2kgid>!McTHEY}2SY7?31b)6_;oV2`{2yYa70G}Z9Y8<#6zyXY_h`TyW{v6Xc;@LwKHiLAJN%P*aoo6gSiaB4CDTSeO80Kp?BD3lnNSm<s?e1<gPhgs{mQbCqM2*YM@nn(o0SefF+$6S9yd;$h>SG}1B|X35qDZ+FdjDh#^K`8`KaN&yxDm%oPLfdKXdFB0lE|sXY#~gAIjTKS;2lNm%hYJ6X4NBTv)FQ&6qV)+PXbHme$>L_f2F5E;$RNI1vb%8IXZKoi>AqWwGNAz-RaYDv^qNT(~0ykr2iH?12Zzf6v#k1sdCUf)M%svT#}o&Re8ZVNeFud!*yb~u&SFhd0VSeCA<qwJjjBESPW=KnTcNgI8r7v<wG&FoFm1&a!6qc=9@<d+btGe%ExnQ%}&FWS`_-5EbTf><YrB8R?<?9iV1R-{25}ERsXD_`8K~FzBQVIUjHbkcBZ90R$Z!K`THT&plR~f(Htw$SEXavj<a9hpFFIg+)K;z37n?e`x*TMD_CE-4W(qwKvU4XK_DiB%mD$jG2u~DhhkfE_&=p+@v<HR($GYJPYbLC(vvZqTV>8Ml#4?cAZ{!8guZTazT34DHwzTpI}~!XwD41kSVje&J^*n_xjdm<Az5^%DmT?^3ZQoPm4ggtLwb#sv<R<8I&}->C7cUF_*A|TCf1Q~!dEuvN@xRx*#KvSLx2p&K}P{4y3h7&ML+a-z?%P-F?y3hU^1{yipH4huMzZKOFl09&1PX4IwV~%12+V`7)p}xTHmhL7i*$@KFB6zb#DoqV~NBJP+pHpCXbRno{AzdS?Qaq+=5S_j)!{b25}Dp4j&ryU7@qVd77v<QIwj9?6kG&>Bh1OTXg$J2Q=yF^mY>oyc2DcM0(r*SQ!tTk;Dtzwt&wr4E3NCQgEhcFVzjT3`6cPt01>TbR6G`ybjZe$FkSE2sljHPH#xY&g_`{x^EDMJmBdr^lJj1_CvzNAX#?mJ(5TouVfze1IvW<6mdvLv16t$`1)PRKY#c#ejx|F3KnD`jm7u4j%b7(kd1n-Oc@QFdc$uz5D{}1Jj7Rx0qCY;m6Nk*NM)m9x#i#1g-f%jJi!pwl$OEaiSM>XMhrra6l`>d6<;7wc|@rJIwUg_KHA<1eL@~+o@3?r89392m4jqsn<N%Of_PLkYFJH7Bl`@=DyssZeW#j%5W50Eu)otcqI)W)a{OhfpWp>ybt}if#7^{4@)9d=G%)n4B?i3>7EfJ73WQ7zM$C^Kx54Tnwh)|bz)JrcBQr9@x_3kaVAUWK5=Z=6S{{orA3X&kq!5uqUnW0eLf%>9cpn9K1tyqfcF%=I^y~&Ee1L{yVJgxu4@XNSrPoS6yqP|x_5~Pbsc4@qj$U$;L>2nsp(g^5k7|x~285tccx^!y*2S7?m9I8lO=_V0rB}kr6rX}nTzW?))1^{TH5!#O^+-{X4o$R#Da!c{aJj_@yoMIYp41`fLHD{{pC&<l87!WcGFT2dFN1%`TENqN72oAim-NVAXjpvD(s*N(t<X^*G&?w;6?js#Bbzu1k?h=SG-v}sKd?&T&Z+gpg~Uuv0aN<);>p(Xly&YyN~#g^w%Q5Q7uh$c%mbg6;Un=AXgv}@#iS4OgRx_%;U|`qF!&dY`}{e^f~2}1MGVETVgViri-@7ia}(N|LtD$r*$EPPq4qpkOr8Wa2Y%<qg9GvqN6>uf!LU#1t>XpR+!MnVv^<_{mROLb02vft%We=eILibiwbYZtwmjl|CUa3YRdRnUuF+KzJdy9DKYlKghJ(?j1;y)L#N5!+*^%`TGS(N(T0H|t|Iwu}R??%uSHFEUR+;g4k7}k*W^do4ZVmV-yeNktW09he^@$57@NHYT@${4ndfC!J=Lwx3^%Q{gFh|FNzUQlG+eLu>srjz_2^-KPY~gZy3cp_Rg7fu2`iXNQ)acQm5!nZ$p>E-+5x}4Uf^Gs!Bw}Uyg3g2UuVYqbmqt?T0rOa82B1Dvdmz9VID4L*;w3IUr?{o^e++_lP&`=!z+*pFk<F!;Tg7u0g>%`Fb`ChH4f@848ijMENo5O3V8G|1D!?5c-S5gDtBEq?IEt*{_uUg(S~nj=(9{OoSg`Q9?hE-_X1~BX1F`y7uj3xZ`_!$W-?dFCK`$9k^p-Q14N39lFXP9(5JnXPtt9`XCXKn|)N4M?k0<&FrDx8!AD+zJr}~Ii{(Ycf6-~1jAe;H`oHapGe+^V+PJ(_UyhWkHbFIPW-`5Gj7Oo_p+|2iAD=K8pkucYQnX)KQT)U)nl7~Yv8Ghc7LN<#hU-5^$g_xuDr}<B&ZRC}!`qdshzj{3YbN0r^)1ZtkIJ!b~Zr7kDVvAcn9)#Ng!Wp449Kwd8Q|OdgetkU-5hVR8OJ#0c_W+ELQ4W~=$C>J=7`=skSQNJb9>)*%F;gT4(S7R9gx1Jd8J(<(5(muT(7NT3ee@kVVT@zXh36T+dY}k-iJ_vX{D$2B9k|a{es6jFsm=SS1N&t&lZ0TOKOB&ed|X{O7Z2W`PsIQG<MO?Gq7rUN2OQVUQ6ZsWrgGUceS=}3%tCzw*lG?+;ba2BL~@zcBDV*g{SyuM#VLeCHo%cHu$=r<*~8Dscw9XR;@MsLfAvP%__~;y9l)D?3f|BE1d7#*<7#x^FytwUGGpsJHo$qF?uHyAm;4OZDP8Qg#;NLwb<LZRq$-=dbOOZ>wPgNT_b0->V^}(#N7jfy%+NzCF*B;ov)Ai8Lt?QJeX&Yck}N&GufwKO>6aE8<|Q%3KUso;4Ook*Phg7X^R?3*!xwhwL>h?=)@A8t;|VEHOL`JP5XeKZ^_0d0F~f)<4zif9K+LBKQ`p&X{%id`Jv4LYqyV43u@0}S1~ft4ATdro9}$0{Bh7n-?5*6I0madi(&2daK3!^Jyu)63Co6*2C(WrtMeU);!2KoO+=q-iJ`d~7DY4Re5z9<#=7U>jE`y-emYgd!(iB86p>^obHjCQ(EbUj({4A$&n>l(c*<jCr$S9Pkmp&Q`z~%@Y4I%gWll`g<`XC_3GE+4$lXw7Oi$Nhe7)+gNSX-e%Pi0~WRBlNdeMP*~@h9JbXgYZ#a8^o#4UzLLFfzQ)ZM_-6;&i0pCJYn}CVVaH0AJt6^3^~^z(i~#`u`|bq>-L#-yNPezGC=Unhgno(%PNqw9RVw$3TBblvT<5vIm6?U%I>j)W{?0qt!+OJQ1O5uY7&gaB);4qy?X<^i^FN#X!aj2trJ0!{XC0&>}0oTY^nb9C3@69#EU|9DW!y6T!n@y%{}I!h)EYk!B@?gG!zGa!BW9x57$kl=C0o`Gvl=yd<_+F>a^?tgB9S^G5WuWLXqxU|K?VCiuz4nGyl%1P|~ES>G0}bkRPSE>Qp)g%irtuZQi1vXK1dd&wv~|0!6P_k<f;ojwX2F!OR|Ukmz8`|8%gN=E-eZYf0iG@(Tn6C&F^VmGo@tMMONGu(`uevj8+42Or330Yrrp5d<Rkoc1f-n|p;Ei=w)h`!;Ba||r%<#&UjntB*IhbhsY1Ng^7&@%?T7xe|a2E7<G8@4|-YC$4Q!uri0mNsMMi_zgm8syjIC}sC2ZLFKyct7XkNArH>;3C;aD!SL#$f*-cI`cU%wMgKDZqdXrlyi|GyP?Xw^oxL$s#yWs^C7}mJoIP2r^J*#{1vU9tw#;#Bt1;=!=ZnWlR5(G3jhMsr)}lWu0;24cMy&}&g9?kcYc+;!U&npfdRTQv{dcQ;QScLXxU+3G}DrJM5!U5As0!Y={;c$)lK(<i$L@mrwlK^+a?k7lZ0>!MVOaiXr5$1&26Y94yOV8eX$BW`ukmm;qjT%1Js<`V-HKlQG=+=u-d&;2gs|G#<no*ye{~~H*`nkvars;)pg4rDFwxeiM^@cgv4HGd|xqti#DL8rBM7pCh_S#!Az9pTE=Yt)BwRDDLK7~VV{Rx(X~67DvM{gLLmq$X+^^LF4Ze9ij+Lp9w+sw3WEBDLOA{6VSS9Z7_$Wu6EGh3(TI_VQ(DweXj(=+GMHCC49n;4@tYt>p?8guDj4gBC&1%k8!hJ#5|2yMER*>i(TM^Yfri_}lw#0Y&?Ew=IvzECec~HHh_3_zoj^Va3l)$Z&1ebE8yW1I{D?iwlPY!T*xn>1K1l_A+16%oS5aQASyFP=9W<u32vF>%14~$k_`8k40%DuU&z1lbwJVa5xJ8!T?J2I#!dC-teYMW`a1sV`0|VkA4${`L)&X|Qk?F^eW{^Pn`SyzAO>lc&qlV=%La1^Dq60GG1bqF+>8nyv+rU$Rb|8V^G@8RUqOuwpKD}&xEh=D)6+V)n$*pDi({GCe&a|VsU%pv?{ZgnjYCvL*_f3-4v0zvv0XN0`xJUgOVSfBM2=POs48PjyvF%f&zFRK@2UTGdEZHDWO{;d)G-!eHnQk-;=0j$zI&|Z-3iIj#vh%NsSgF~7)^u4}X_d76{orb^B!_pR9o*AC2my=IaP&@u!-pF}Q!^0j(A`COFmk=Ml${!FRr)p9Yj4ZtchHeSr@3Kh#6>0NJ-H5z?~C3hQc7Jb@VcIY>+og})E0NrwJx`BFW*cK0(s3_8xk1V)78P+Q6JDGpa6X-l@ZM4Bu5=G90?J`(n~XVV~QDIpoU-CFnx=J3}_)(%;uQ(0brv}0#p~PZej+A)s5BJaIAPUR}UK0im3%87bB*n@|x~(5Sla!68^fQ>(A#2SxQGTB|Y(|Os-%=r@r<Jd#2oKr>#I&l%VB$(Z3?T?@HZ)>KVF*mU@R@GmYD=(veuyp;*Z@;XML9)FDDmYV&$I|AbV&DeF6j_@|jl;KDEQB;%zn%n_9le?)93?0SN=f@);VT*PMzH+<wxtyYE02UG~}(viDtge8*(R0fw(1WU{oCnRedXHV6mI65Xaa0FeSm+|~yp{J8{aYcimtIWvo#^X(dGJWW&K(!F!VQwxtM+G`0cH^>4d~>yD(@k?0Zfn1ItiNe<e{`A>t>%cuaRC!0m1fqu<EpEZQ<$T*+)V~ugD64TFumO%4-D)?u7sGr_psYK)0osD1ziSJD4apH9fBaJe=Ddq@%)p8fGc%AS{AQh)Mxk%sjXeK7{78!X{IAU06)0$pc}<JisyM1duP8s{Ckw>xJe-+yE2+J?A89yYUy*!NV|%&Ey(>zeqQgP$LQENrLlBMoB7RH))IhKuxDg)NA9n#q5)UBKeth?&XTStGg&`nyD1J?;&BygojL_Y%v>d9a{-yzZfE1@eGdI~M8__`jS$uyjN^=o;m`U7_WPZP^4UVYEPv7c$8$|hx{)+RK$s%RBfgU`C=)p>45@P+gbTtSFqtv@z%I*3kuODdUsk%`XRaHRsddy9$Lu#)+R*(|FL($a+Il7PPOqhf9UTNWv`GNFn#uWUzuy7dpC~>8jo2TH%XiJg9Y|&d=`^U3{H;>d;I1?*!cfD4*Fs*y7lh~JksuK`UikY0O2_c^NI2KcgXJN}eGw$z_umw{GKM{@iJ47hJFwpbkvYU2Hg?H_<}Y+1Q{?nyfT>Wh8WkE8nueLYVj2E2WS5%O4p5Y!4?oG~&Od6LR5<z|>k&iAZhu@A6!Jst=xy<=3)RG5@RbWc0V-%A4*tl9nO8H6w31#BS^`VewcNH|Pw5N`zvd?dSoEV$sGi^a>O&JxU%P!<5J^&z<n0(4vTb%V%glcoH7^(M83+%vZwFma3#(QV4DS}I%7*0<3aY?g);w)oZ=-8Kan_?tFmX?sl&tHHp=9I>m|{Dhoyi2DxwBfv5EC|2qYWe;FgMmH`NbfFY}4vpEYXgSMNxRd!eoAX=hjjPIeT)Gg9SW49vRPP^SpL%g|9S3({+bgQ(xMzMGFN`b?WOCv_ld^vUm-oXBV&7iaEDvalJr28%wePJ8`%Jb#3>J+1C@KnSJ7P^k<i3dzH*SA{JR^pVsS~XP@00w0)%C3`tXzs2TB8{+~9T|9qc>*q}ooCO-wUjDzq=Bbb949uY9EdXhRuAt15X*?)@xSikq{ze82OWnTaBipBmDZu?~ThL5Eb0{j51W{*Tbpd4l1_TLe*X9!$N7P$x<&6j!fsxMsr{~@3F|K~gLfL=!mauuEHs?zZPuU;F9n9cM5XSw|Uam(=ePc)*1{<Dnu5h{!r48TWwG_oYwOKJruCFhLVqyFnVMC1$e#6_OwMD&v1H#H>ohPe5C6Oz47DSV>*I`BbW|DkTANi7lKbZ%HP5JUgV-B#3C3ipiHXO1i3?obfYz1sVpRqXLU7Hv~GVEgeg4q&+#KX>)N&YA1YIzWJ>6m(ZTd~j!IH5_g1$~pG}Io7O#Iyg^14^k=;dy8DOk?!YMlYa&(<0`=I1VtEHCK@6yP}5hNxYy1ALOVhh=l690NujeD83oUvZ+a3M+S(Nk6m8!WmH*AO!xLv-W-`(nR23n22T3gjjlkgEe~!^;yRm;M{?g59GhzZ6=?fATujclUsKg>sroe}|q!WINt{rV!8wt+?`3f9y7L+{5`R|Elxdyfu0ifyVCWz7smw-~D#H{WgF8??Ca6^G+!4G3qSLy&k(>Q0ccN{%H3ZP-)v!t_VMP~e5V0JHMW|l=6fqG)oMV)<wE|^J8iF=xBNZo2=1z$}IJ;9Ag=y)ucuQ^cx=`(cFL1wJstvDH{v}nnM5Jbf{<oEet)Ba$A>d&F@1|E}2sY6I_0v?tOMXz9ZF}*L-ly07yT06HMb}S!rU@=Yc@)OLvEs^Y37-U>SGfcX`yg#R6T*liWdi5Av5Uv4Gyym&Y2TuZeDUL)5*z^0K3wH|u#_$K~fLUfy6N@!BjqK1JmmpvXptg<4265BdC(BN!V7mnD+##YmEBh_>Mts{$R+^7@F`y@q9o&SIlU##-TnUbK(23arub{YfNs$YYL6<S)zc}H7qBBWQ!HuO45SIv2VIlC0LRWtok=?A}4IaBPiD;>3`X{_0euhLVcD%WfGqU2lDwwqo#+}o2;qH-ns}x9ru;IB6aD<dFKG6oy(p4m;o4_QoO=Wm#$>?$PakT#m1a7yN?XrDM+bjcq2XN<N+Ev4KN1s3<?YIXsF0MZ(1T|zE>kf^>aEOqE+!y_}CJwisEyM>agA@Y2=~$EP1rm%5@Qo`Ysy0rp8CO-D@FUFL)?yqhZm`Wd%5Mu>QTwjZrkZEx7|W0_Q5jlQ`MLFMt36ZFPz}Z)E|p$stIJfKDa2B9E<y)Sx2cCdAc=~K3#(jqqLjN{7+vRY>SN?c{ec}~n*b5G@8ghZ&i*z9T&t9D-a*<BC2j0fY{_#AbzXtp7X_>yRA7l@Ce)9$DZUGat_b8Ai`4HUu+XEHHuZ5?7`J>8*~4+UqG!lFVgw-On6&$d8eKk>m(xgtNp7q|QI7t`jpWs<x#a5bCxwK13uhubu=u_p5mQh!Y-n(db^;O|`_st;nO-8jOR&CT%+KLfmV}}JciO22-wU=kMr_{zbA#=fXUd%u1!$=X{kZOwPhH_(_<jQ9S<z43seYP?yz<Az#S{RBR!<J2@(lOTf<)j3NUu=1p|&2}zX^F43>@<uoTBIs-v4VjNmj}B!OFoXt`7|Tq~cMoEbn<NU|qo?)NZ<6#k24Yp?-s{O+w!?l!)l+GVJW56GxD_U-6)3Fz@QgC9VGt?=sQWBiE)=<*4O(p-lI#O%woRXsgt)Qh4poJ1ul!f;>F*PSKISw&bgOK^=mf&5TS$#7h%+#>)>x%F@e=0sZG~YU{YQDDSF&t-KUv$H63L8zQ<e0gT$*%pL0JeObLkv_u=~DOnZ+PK(Jb#YrAw0A&}zPOq8~UUxW{-N920@cp_dl2GJslnm+!4~K3O9%ad^1^!`v%)TvvXF?-=x{)g2Agb=x0OO{yg+qZP$&&odq@X|r9Mb9VST_bw`2~LTVMYd_y6BGD=an>PN0t*7y~#Elp>E?bEkZD?4%PZ^GsIK?PA-N#Tr7m|M|Y;{45g%*70_}lMz!1{9ar>Tg^9tcdmkY3+}U@+k=LNhY{c1jkzzyY?8rnCks5UM=#Q<k*;k=*y!9SgQl`39xQBTyu<Ny1k56acf6#$>w^mHvj~MxWg*Z+yYl{KoC@k=k7TE$swuI5!B%+<v*y^ic+X_TnbuQXtm%v<(4n$yR=yse@TZ)YvZ+(E@^HCCfAEP%mxP_NAas-CtDDkhY=*G*VX=IbwjDtAv(LSgwdbEByEsOF)wWCcJl;!g$8D|k?T2!Hbi6N4yNG`uRc}gg;7Bvh)eq1)l5nal3sO7~}xW6li{?kwxkmC=<YPFrnhoNTYs%r2eA>U2UhCzyxq>k!9xweepXAm@Y8>r3=9;bfFXX9Lx*otz*x6!Ffns57Ul`AYAoNfXp(0tu^4J~vsVOPBHX~vs1BNKv|MbGxNC<haXg`Vjhu+?3Ct}$B%&{gMgl{becRzL`w)rH3Y;d7ISMyoA>8xrwNnDInxDLhYu&liYFM-VpSrpVvcYnGQWH(Aj4__+J3;qF66bi%A*sO*ue#&EKbokpR&i8M<o`BZs)Hdjn5{Ev8Th8`8D197OY57skxH>x8wrHzuy844Td*tC*y4;gsqD(X_9Zc(CrWV82I^CvTn@X@Df1tto62HHI-K!NuU^_j{SqB7?GSty5;{AkCFyP@!JeeH@*#-AB%CjyU-_Xt?_#A)JUc|)v93vSaog=ugqtZs~!W>o)CZ*q&OS%WB<VEHFB6&teQwD=ZPAK)smB9tEdgJX0`DrVQrZ5)6KF1-j6RBQW34*t{zeA*7$+YatMGghZj)<7E#x=U@Kx9H=J3CxMsbhEpIsP_b-?-&x3hjr-zW8nZ(7BayU4p^H$Vrho;8jCsT@Pbuf{ReUrt2vKC>afBoyt4l{%i6>diqbC4sjUho_Ig=rfl)WQVVw`KmbSKgc9iQ9YD$#(Jxn)NEN-#+QV@26N>KM+55r@C2<vkDP=WAQitb0+F)|V>>&Jc4c4HZs^}8P@NlbI0aq+{m07rdVo=4Q16;@4SRzg2#{J_W#`)8-lX~WizN?L5RQu*!-jdG0bCesZ>uzlqBt(|`z8C1FpR4?+Kc(Ui&h0?Mt64>?!Q2CBon#f5}1hZe7r-+X)j8mfuSO4^gA(8Lvi;Ki|B$yg|KVxOZ1AbM;7K58DOh41OT=!2CrwT3UIr5Ly_7{$<5p1<8Ri;rY`6X&|>sEsif%Xy2(=zvx88Yq&$BO$#n~xz{O2Tz#<)NxGq19P<=oW2<d7+i>j0NTU+v*rJoKMt3G1}}Qd3d0l>>j+1L=ljpNAj#-)(0A{D16v{<X^m1RVHRaHZr!Hy*<!Hslo`t5<mvjTFzIK49QUc^o=x)nAMlX&KJN?Y5Zz48kNF0t^2$#k_4Pw*Z3hhj$t<~By~g%$L`LhE~!NzYu*}5lW}*Xnopf<s}~v=9U`uPm`V>@-0(QVZ6qn>;mxaH1&}}TP>nGrqPQz6CHzT32<2^@2g*#uc-$S})nVhp4X=CWI1rfCf)Q~J(J!rSO=^x8`W)O{qu=G6ivHRhe5K%Mam;>`ZCfB0B#YG?EC)HYGWCtv;L|V@wow7R%T1M;9)w;!wSJ*cGuv&&ayT(n#*<mBGqWp^T!@M=!dMr{4|9ll6o%IGY-Q%@9(BI1zfH`u`>7q4?%t_dj44XYzpxSFA+{Z!L<YDKMOBOC7BImUk=;T5dFUV6HK?cN;yNqx`p+xhu=bp)&TnC#LV<vQ@f%tVjcY@3VVD~vv5S|rf|+5B=BT+KYK?m+aB_|hXq>2xL8}hqQ&8TAHMbKP3SPuwNZPd3c^uVKh|wbZ-Stv@NRYFu9YdxNRsdhiY{wKDOtWY$1GkeHhr21|C&MS)!B5)5eo+btBpDG*eU;5{3567JIu#hOCQ+v&oP6VHF+*oDz#=Z7qdq?r|1%2pV)p?$pcoDcF~dkR;3JpAYOEZp*7<69Xx!`rkM(($PtCwI#OHe$m2&GB%rI$jdGwPQ*)<2RaPe9j%l>gqqbnqqG^YV}b2o)csJG7JJ$kthy-my|<q@u>pv9w4<Mak|6+;gdpCft2ey<ILL_B;uDIuICCw)!7RvJA>f}LSN7F+dv6=6<O0v1j4D=|qWUDVGGz|IWilBMihr}h<p+0{ReO6_?Yv6+8DLV4rq55P19G}vkawas1Yz69i@6!(i$42Xfu08qJ`BQX7U+=B<`c~#hP(66Xo5ySUGCI4+qO8aEH%xoe{JNOt$FT{2Q<%|s4v6Irt<WOBY7DV}i4dtmWNnYG5%J<<O><aYZ?1*q&iH~O%^ibDJ8`me?;5#up_9&xKroNdWQ1b=!q`5VpvU+rhBOfoa!W@<PCdlwrD5P@J1gBg1>^IMTbB2tkrw;v@Tu853{4+iiC=%&K>>oqS_vQS9Pe_dq>U<pwO2WnY)D1jGm}=oYMOvG45DktoMO%p<``B1MDiQwXBm9uiQ#8B7b)VCnKD4L=c9-JZDd?idW6dJ#{hrGcEr6jJJ9I2qRU2%^4Wd5_M>`b>W*}x|_JW_YvcA<#0vdOF?ida!x_z(zPDX)xM1v%y<hohNh^LMFMQ8p)`p!>RohZ0C)+%s!l&9DMDf}B50=9s%f3pP{^gf7SNp8)bldZu}VNilM4H6)=E3fb%K2Ag=t-y<(Uy*&7ZEs1l46Ab>Uqdv^bnZd|{Y^jEM@?wd>h1G2Cv0O5b+l4Z2xzCdT~FDND=DD`ZH(2>cZ{`vK&V)U5u~ZXW3;cKC9rWn)}qHDDkL-ntF4t9pZ03|jLVC)YW^GFeRy)t18d6Y;}#wo=sBt(P-$K!NCVPSSt>-<z3Thm8px$dIhFzvirAtG>XEvInn^f#X<63lZQe0_L%N1jTG1vIZi&D+s3DDEzUgqyR6~pSdeIf!_!=(6xbi;#pr^@Pqy-9yrLeVNJPW%A(7t~>R;dKgerWZQ)^z_t>ExsE_E9>jVJrOlD4aEskj(9+MKRFm!L%slC#<Qj4;Ml}Ym2yvXi8O@m=Ge%Eysad&T-}dAuU;p*%}SG$cV_5;=jyhv)(v-5Fj4l%o0ffq&+;>8-H&KrI#6E+DxjT(r~HbY%*e3n_q%md38LBqIUE>Qlxh;6Yj`luG;8xn@6s!f6cQ%hIgL?sAw9&__L5jS@LKIH2*W94*WN6Jf1WXR)Zyk$O#OZ2vTf3PPgB_=~A`j(jH4gAeAcIOQ5>0ZFIT!2@Y;P>`}%Uy1AV=87yb<B_<oPZXt`Sx4)ni-_I?_Ml;yh8e<wFOz{#^&j)mq19pga36*=mYKAqzI!f=p#<j_yeo{OF%U&@GY;``^khcB15!4!kL=elrPAU*_c#)j=-0tEsz|lzu;sxu(Y*vI@<_;!6vA9FxtPY1ApFCRL$yyr%>ld-;V(@z=l#&{Pv|9o_7@CQ>903-uqjED1+s6^Q6k6kt$AKPyjT-_3#wCYI;q+(^mTgQ9TnV_~aMyED*lsV<Ck(dTFR*vuZS!8<nuSU=lnU)%GalTUtH>XZ3{4~-B_Vqdd1p5|bht-Oy$(P#9#|mte2{zJf}FWzrJ(^Jf(UNV91020MRFN(?<4YB1QbQNVF2wy1Qq#HBhqNOYuYx`CghvvQl$y^MGQJ^x&Z|6OYpb)$IgEJ1ydt1M7+3(7EM>OtDGt`XPb<AvVu3wuktIbOdG_TWC-C8=npe`5-lm7IgURkXt?9=QWT`nE=YoTDBtF1*rX;AsZff))y=tJgl?COWvj)1h;{xy<9X!Ga>VZO3=I&v@a+szpIIN(`2Z#}k&xy?yB#cHd-O)7?PpObhxMglOeN@$nR0N+_W&IEvx&4=p9eLn8B5yFyB8K2n4Kupvi%phPntJ{pBF)BtMBp+O7e<F|G$P!2#e&`5CS#>Niwa$$9f~uwN__*L_Ut1xa#H>-(!Vvn6uBf#s1SYCUsl<prclOslMd>>bP=RsuSAHe3kM9mV;W4^Nfj)5p-Miw*xxf>>0l7l;N3B#1*#O9n<NxStN^Q$18B572-qG|Nmy+cxhzsCoKxz5-zWo0T>I5vjY@WTokVbuixe-t~oaYS&jc-f?QZ+<T7yaiDMzZb0Voj*$WfVi<Z-*2c@hajkrnf&Ab`Xh=bp(Xq`pPo4`snrmH$k!<-E2m~8sUGBXJKW!jW%0Tr-k$<WdaEp3nR92TX#@PsluH#i;_wwBa<Fy(1trEzsbgB`^o+~q9bo;OIZcnpmag3qGH7?0)%bs*1zlp1xCV~|=A4029qYIlc>2hGsckKT|yL5VlP^N|m56$cF`bna(9u3Jbq^`w2(ztatEI;CN!7Te+vUTq8s5vJ*A89z(BYI{oC1X7%ZPgJ%dzJJRf>|8kE6aCY9tPH|{c{NDOZTJl(S*6eW3U^$FiO{dj?_-F-V$);;gwm88I>}!3g`$%~w~N_pJS)>3tbw8-TRI6r1Oo9yO`-cl?TE8jzXV@!n$=Wcpa2ti2haY9DI2)PKSFp`4dA!uE}?(<YxGmqSw>zK6c0Aj?rYpnG4rCwgqLD+0k83s92D`3^tHOqrd{e=|HiR~zS>&o2c-7B7ayLSCY;=zMM*7^nn&KDO7!323SFfP<*`^laW~K5|FJN9f|}ALD}2nz1*k%yC@5~u&q^aLy<;Kp2!x;;0_-Iveytch@$khtU%K4=cI5^UxhnX;9Ff8`5uES+Z9&{#m|EoRfbb=_Xf*0U^*)RNBEa<bW*;aZJKn3=;r4(NAkw1no)C20GY~yxP~85Yl_blBU->e_0NgGmPkO7HmQs%Q*e`=w;93%BB6gIC0v=vv8UdSm>rBuJ5=}VP!sz3A$K-b8UN_%YcXs!JeX9SFl$$X%FF?Eq0mW^-@;Hwf+LPy-CUUxd?Wp`a>+R!p;iU_N956P>Tw%lI%T0M6WUR{eV9@&?Yc2x76#o-`sm=Txse9&u1Oyt~urRDH>9R;s*E^#1{UTo$T9j}EO^^*RX_YvgUJ}8Q#J#t_wFfR7I%Y|0<fBzxiK7UO1VvZ`A{KI3Q<6_SWr-HRQL7w6nz{?O*&@9Yv6D?!eF)Y4rtoRZJeC<MKjxYMjWp?kfO^BUL1fO&-@Lw`h}PcBI|~9}^gFK7(xvo*Lcf=Qjx|0>p|1j0VVbmT1nO^}Zx#>!cKrIiwk=%KF+&c^No1!yc%Lrq+_uIK=EmA~$y%}}sdUfI?l-h@5mU2Fj}tJtoCB4nh$B=NuInXz=njar5y#7kL~l?V+oD&r5}m@6M9}_U(ZSNejWDvyAOO^--&7Tx2;CEn;2Z{B;S(87c>s@o$eq0knh*mjY%ngIZt)$?p2wH0gCu^9-TCy5>E7O0RK=^=QwlnQ3%ns-(^=%EQ1OTPLR$IJUd=YLwPO{d2(<OE_OaUpJV=)gvT2IjJld)y_t#>A*zIcf0zIH8@+3&lr2CHFD$YtWpg;0Kdz=yCBP%$@oV!umg(7>tSJk46`27+pxxpSv#y7(Gdm7RN7JDD}y~?2-L##z=Y|zs4PRbu33aBIVsu+1@M7TUF8XL6|<w&~7fOth<``)g(WP@mNuQH8Ns^ky$U2g~KY&UeMF(XUc(R$MAQHR;R$IkP#OFAhhn1s85B<mj5x}b)=yF*m%&|+DFT!hs?b-$Z%Y{O7PH02hAtxK?YX}1TUsD!@&DoVZ0n4#7bWVBMV7Gab1ZadIu=nnH99Xp9y$39c$w3s}~&ouEj*0Hy8V5>{iLnD{K8)FmWM()WV@LIFsElA0!%K;XeF4TD_ObrlDEk-s@sr|w6Ba9+J9FUC@xi?~BOSY_U2?9Xuo_Y$9=RLlV4le{5?)ftC^9=<nf>HaYc7oXgIfkSzCoz~r`vdBC`ylggjEIM_7pmOEviz4%dgfrMRHDQWLuK4>-JDs^m?}h10Ap*6tc3BN`-_hTmBnS%KG~<q5K{6a$<13aNdcN)Rn5GdiYk5{>$y(pa>>ktm+)J0sk>@n^%t#oq+}4EI@2>HQocRG#6hqM2py5G=jOqSC{!@n>g=A7XkWl7Gl`&iJ?BYdvg^7>{teLgp)q7~16q<5@>y*K*SU#EyITzD{$>qh`IJb;3o=ipg>VE!_T@lQ01b9Id>z{wOi@hIU>*>IB|L<IzZG&Z)wgVog#Kh94E1^$MdC`kyyuCem5wABG$?}Fh^Xq7g(K{Z>SUXo?+tm1okDW_JXv~^Fa^R-K;vSuF~7r;&hs|6Ponoo+I3SXs6AwD=?F~%_Hlq!KSyxhV!w$TqoX=P7-HW>jY!b0&>OL|?jEExnY2}!;1qhMt~PF&4Z~!W&z)BE+<+b4#rW(7EiT$v{y2Acg31>;Ubb-YtnuhKmnMMMcahQ=f(ThG8@P6S&STA@S5{zz1k5rmgO4fj-38bdg<P(4U?2}vUVKFR<HqQBPR%O1ETqS+EAV*SGtRcJ^EzspRMCvaf{RRrWT2_eCR66AbE$c(e-#BYB&D=;G%G?B=93-IgYaR`!OK+yl?xeGx~}I#??u1~)orc94Bsy|La)brS{ok0D39Qlp+PQe%qF6;`LFmT$0LrvDui8?*}<-31Hkv&QUPH$DWp;11Q+z3p#*fX5>N}RM4eJ-K;%q9YEjff4Qns7Hkxbzu$&R{p!E>26IuatY|B)w#kqXkN32!VJ*%i<WPTw3G%yBv3&I8`8_pa1aeLR2Q}7U%Js5Bh=aRdcGl1xCd_4EJAybo?q!7wlb-}fy%49AfsqhCJSYvMab$zM!8q+>DGtWY^z4SC;<57;_a^colFyw+G;(7WVJ1aB^i)>lc41`X6Uz5NNLNDxPbGK2%kkK8)9VTeM(1>iUHvs9Bgt2WQMS0hg?qg<>lN5i;Vgs5QX8hzTU!q%AB{_D*EQ+<vTCRYj3PWF<u<^T-xW-!znUxpVl3BfSzeH>AV}nut{$-w~4MsK2wjLf!9_f3X)I~-ECYK<Y8jHPJJ$X+gT42WNyqwxdB(F@pgM>L50dApybW=}Q$^c!onJt2+0?=k1!!_a65~6tb2pq-<JjIqgBYnPHiNcyU@gQ$pd8gupGFS(bK}h*k(WZoZ3L31gs04tK_>VHM2te3Y2Jk%820OScWY3Wlz}$X*tjuoBRroi#1XOS^i8Z0B44acap>f;vvJ=fa6zqo7t1FhRqeY2)5?7!|fDvc?tI@P^$giwz7~}s9p$n4=*e>A4EfH&}Fm_u8B81k+WnB9++iPM_k7*f+In{-x8?ZIxqkKyPAoMOs^3MHUyk%8!{3gP!ONy7Mf+=2hb90)@?Hz5s4T;=gvxrQ?2x@KnwQT*E$fn|bb0P*EXu2yM>g-o*^rbBEr+V!nhYc9-@4oi$-mChJ1%ZcxvJ)lZc)<6uTkVU(4V}`cy~<p>Ze5ZH5r;e5pi-mwk1ZA;@b(;%Wx;imtcF4@NX|W>(TJl^v+XNRDbeZRT`ItyOU~b;W?V6=*FT1Y(X#N>Xh)}I=NIr`Yx^W){-`tBmTjTp5b(j(!;fW@teJ*8{;feR#}W+kI|y%Si0c$zxwZicKP<(n$Pak?1gPPp_|fubfEUZtbI@s@FX=APwlaH=er&D1v4*`fEmp<lijpM&e|=x^rliP1Y|t$B*b-JyLX|=zpnE|1Q0QsjiU%|n@$BdTC;eVDZ)V~Ym1doeeig+4z0o+SR7s<xE&lMf^k^U6f(z<BwDzt8g@`{W+;Cd2Ef^zA-<nVSj0dqfZ;R)}y-HoEzM?75W)ej8WyCw5h_y4?@#J*JZHVFAMK^$g8+W6O9#i30+RLY;jtf={kKa%De}PJL*w-Mu3-gTcLgqF&`e6U36v9;iMi1uY#bN_;Aa{9-dhN<_nGtpQ@g^{Ki>d1NHcry(C^tZin2mAQuU7KtGzln1(tA2~%<8QQMv2rr%x4o3*$$1Xo{_Ug2)z0Iwu?Og-0j^sFkggWxaRUAjrz+HNkM|ux|(06*qeScWV*ut6~?PCDrp=oUMqe!XTFQe979pDSi-T&9MYM^m2g6CF&#R5IE??$ZvCIB7hc$n=vOgdTSn=^R$2wTZlkHe=O~p({)t)l7o7KxBkB!&F>|M@(pzv)j$IcP;m<Pk{51^h%gktM577(D)F+uf-h2*{gKZQ|naYY}4Q1{S^pfZ-BL~r#4JZL{j|T)*QsvOKy>;4W<AF`4T~yz;(sLwH_>n&(Y0V9$Fi?{>YUk^a*_#{ri$|BOAwkT={WapYTu2s<2izPag6??YZ;2^sLZ#M_+I(QTdW@(?&Heb4OvJ%Bcu3#6?1aQi>%F*z*oke<rkyX+n*0xE8R$dvFj*~1m{Nl5X1N(T+g?Py!>vprRW-}WW*@(#7=ovi0wUcai(cueF0XgrcQlv_N?$~-m>m$r?u|2#;YfW2o;%w2qgz{9Fka=D(nTsTmm1_J#q>m<OaFNKXo6Eg6xN4q*GFmP*uBJ?agO)2^KQ5SjUFcBUTqb5xkK*Nyx3%UA>JJ;z-E;$FZ9$VzMk+MD?}(caTXXFUZ4jX*pp;USJuPjedsNF#BE+yhKSF*l4ZdELW!8#e1=uG5(dgE+{NGoGS4nFmYP;R<b>A#?fosT6|Qkec#6JB=R^7lf4G-r%{#F7-Y6i^huWF07k!Kdlw92|nVBKyM<*e3wp@?x4$4<MaHaO`topHBl&9GHP#es1TM;v3*m7`fI7kS!un6J^3_6Nao{S?x(M)_!jgf>K@g@u{A*d6pinDU~W>E;?iCa52ACUnEtOMykYe&0dOKH~dx7-_8&yLVMr}Vnoj5sE)jtWWh>Dmd<f>vk)m)7$}@_y!>9pk7tU5E|HJjtt!(Ch@oyo;CMkoKhCT*^YH+`n^vQmYF=zc8&P`WNl<yph9iSuzvhFqMJ8$rI#-BnC=z8bWVd+<x&ljn5>5qW>Gi*+wk7*=~JuSe~(n1P2Da6;|4e1(JZ)n0SwfM&9|VUBPxwprcTwRriEU4*^)1?bK$?FTd{;`UN+T;DbddaSz!3x=m=m1WOcBgnU*DA8S;EgnXZZq}a(+7(grbckutKc2?SycykezaFFgAd+{4ti;??-r>!q%;Toe!lp=_yI=EqKe|5N5to{UR%%-Y+rb%!_ymH>4vgt=-J(xtnbTHtz4%_qMks8MB+|6-K=oyxR6sdubLQn)i)<1e+N8J5*e=i9R4&xFclr2ww+5BlJL90DRoxm)rWljTclFe|bOBH}!ca}w&qW9mXo{f(w>I~~jMI^BhPhvCkU&Hv=!Wwa_D61fU4?%1)SP1^?NqlHl)Q0$FIRjrrbxJe^;zDV&AYWYrx!c#d)9T3!V!dYRnrJ@52F^e<-z$d+=R1Xj*d(}SbxIj<0ZYgaXpMEr2uZUst2?hsUXPAxj)el)mmE%=iNUC+_mSlhP<`$k9?#Ah8<+L#5a=?G$S=U}@oWewl|^gapmo7jq}{$T8`QEN2ON(QvKX<cIAt3=L8Nw#TWHRYl!h7uu%Z5B;$C)8>?ZO89i6#3zYE8Y)k^>n&B+Y<MLgg&ke0rKz9YN8ihS7T!AbxC);8*o88a?P3^JbUd$qu4nI}K*0J1lO4OOzAuo;|ve51dI8lrIK+vt@X+7KEpkx>7ih8hJFlSZr7Pwy1w>M0;A<MT4IYqS;DsnsBiIsWH1tX}bpO|Vht_1!CwM49ADM*)%-AA=-_E0F*6x_%a`(<h|5c~p>_coj7JW$^GY)F>7q^)n<$?j%yZN$RZ0A_m=!wg%p7VA~^@5)@m#Tu)J%b6?4Vq;5KukQfc~S5HQzpct?|Izgoj%7M|Jd*Q)9A#mrI)G!a2qd^jU&$xY2BtxdW<;*wZJ>{)En2<HZh(I_Nt<)s%VaJP?YP&4FNw`&sV-XPv=I&Ad`8gjDzqTVxF(!?~ndbCs{K^v`ZHDpq7X%caVy4L{3zAq2iXc_2iBdLgl!k^}^{7)PYC<(w#WI4Jhbgbq-C#wm&6<c=f-**SY$5(whyojGQ?D1eKV`EdvoyKb+Qmv2a_6j2-*Vr*P<BQ3g=BM$)sO{+Iml6*0zW>aNe=W)IwcL>ivnP1W<-({mw>u19y+W@;8k|#o9l1)&RBzxpy(RlPF56ybzO5zo>BBkpvVIW(H@D|*!CN_(n1VM0g_x%7BJG4UJt%y=5>Um#{Hx(nOKp4AL)e#snZA0#2w)ZTH|05Ov%0C9>Y&;D|-L{6}Y;f{BpOh?n~!6x;Zcd;R=L5iZbLMq~LO_{$!by1iQotR!qZSh{vi%<Zk6&^#a_$IF{Y}pxO+hBk%>6%kA`oiV}GS!0Mod!zc`!_m>uXXV}Y`Ch%+dfdK=#K}myzA`c=AiysSU%OMNT1BaaGvH0crm=WA#aPk8N9s*J^mNlYAb(Ipmerj<N3<9WN%E%KE>LWQ|?g;Ym!BsYkJ-1qiO=H~+(o#htS!)HnpQAs&Xj10@jpZIYVaw#Nbl^Ui#5*~7gt4}cp$%Mh$TSH+t+h5E5Y2IskVfew+E8c*Piz-H!L#W_<oc`1cH<z`Qv&%RH3z6o%<$++5HR8k1Jp7Efr5XC0_%eHb37=Fd~xs<Z`6fo^@Mp&b{WrORY@D<d5eBpObGvL0s$|+ECX{I{PyONnZ(><VQ)^f%Z4!M*JL&aue<>r^!h@D-F%yhKfmj*gAIKHuHG~X<75@W^6#W<k775UnJX>E(BT8bf)9DQ27)xC`i^NHXRO&v9`+5A?vNAd9$(5HQ#rHs!7xBDCvM{5J&ZQs940t!bb;2Vz2iB>7X$;~A@&sgdx+wM1D=*K@em-p8&XR`Qcv|E1D%#(S+sZ89$sXKqOyByKDi2E<4F2_9J%p$L#BGgA4g&t&&@vYHhAx-eYEh0@L!5TDO3FxqjRrd*mGXd$qaC-Ct{QjS|XbU11%fTNf@|GCP|Hghg~}F>4aCFpDM<-)W(CLsrLYfyA0-T0bGN#K`Pvz7wf99yJp1tb`+Mh*2AU7ri$Fi0lw5Wuoki{<TX^XiaP~Tm8M~&kt~S?nT4DDvJ2E`gq^oZIRiekfvT<t)sg5n3vLT=NUq2RQ7><RH!D7*X|c^d-!?>t7!d$V62EmhaQc0Q_1OHmrn*9H+n-L_#X=4hi&zn;3P^XUsQlZXq@{eJoo{P=6?x41vrSs}%ebof9##H>YKdhB<(?%^R(Khz;d{h!&~C{yf?!jY1_@#my}G%hh)NNJ1(++hQW{e+z+_Ri4Ii630<D=Sv}UxtSXCtBtrC-ZxF)!S<o}^)b3A(!DW{r4>1>XXhJx~t7!y0Q%C&(fmOB?GT87hXa}AtcRQPRxdFX>Femnz8$1ySd^8ki2bk#nH7KLuh=vUVmR9maZ0vb4*!a|(FZ*M+C#Lh&Ccr)5KySn&mgs1|$mk!U<L8b?JJlR|mpG026a1_dd3|a_&$dbf+6Qy3bb?0<V?W%Y(fS8klI7NLb8o4OLXpg+8XLmy7FNIQ0?qL))sFVo#Ik<~*a&JXaYfx%WZMtv}qIVj;1^ui{5g~$PW6&%$du`Q3ld?P=%q)0-O4yJ#E&GGXF`>V5=D*Z0e3=;SzsD+RZ5#E%S9$P%BRI@ZZgzqkWY_uN*kg)ZaZgb3l21@!(v{ul>fIM0<+&V#t5f5V+p>vy)qQ0C{Za^czaHAeFVFS21L>xRpQ_iv#<RrU`u9LFUS*ww@`$hbpZ9AU(SGNljbvt)az0>uvR^7^yr++SL&7RU4TGf!;&}_lWq*o{*&XFY%ff&)pwtYJK)_a>IBx5H{Z^^To)?n~+n_fBGZVH$aL*{i1Zj*pjOy|1q^uyu*}uvwRKT-VUvl*T#US!6nLN^eV>TQtCV3<i@11>U+Yn_ZpD_198aUkvyn2iY1`~I<_T)xiHjTb5-y?{~%FhdM7_5T3h)Tl4<@>o}X&J*Bob2ytup#<$LM9o3Em)bG>xGDVhhtH1BtYYhOxcgIzKakN68l_d&sXjzPm=CCqdz30`boC+5dM{hD7(oSxGlrklm<qLe`ZJALxotLmlWE_8R>kXCLR;l=G_ApZl$SuGueC^c#ywRvEVkfN&789@G+8<nMa5dj{MzRdVb0$4h6!ZKjGqCcjiGnM$~i+$(11p{)fa2Z;-Yl$z|~v@ZcktGZvXfmDa&)^X3^mfy*IIHN_@E5VgIyHJWg1`${rV0WvWJIQSlj$H2E2h?>I)YL48R`B{a+mRM$pHsN98tuzlb#S}z$(U}q$hdV_0${&M&8}FF+@afF7;)rtc&}cf{UQg(QkO1ZM44xsYJ$&uM{6;^of$aw4K56!Y)@Qefxid1i0QPPP1hSDt2r%s;2Z!88{W(PWt17aK{_QSzb%3I}hFqrxq?)|#^ZpoVN$IUK8Utbf{+(`*Y2ggB@TVJzz{*BN1FuorpnYXD(JaGTP7`RxV|5utU8JQf@Qz9sWw`||uZ#&SbtStig#7F56uZo&32q5XWdkHy{%EGEF8+2b@=znUv^><a{PEcOto@M&$N|+^xvPm+Dv=A$JVzze=W+6D09L5|d5KAdbFp0mqrN1dM)avm(RBfEmSUsr0xb@FLdRoY<Nwn^9;G^XMSGj^C%NpR7(9lH+#uDwh8!za-X5-oLvGq2KMDWc%hVJmEH4`J=k7mTh!9HRL{BI{YQ+%HR!!gd1n|4~KL+3^pIK=Hm|si1&@#gtG%)Um68SFiht~si@cV)KNNY<{Q^RLSLnTOQF~=%CCMf0nN(l1_-Lj%!`E%V$cCX5dljMR&*1yB`%$YWQ4~h>DO%5|i7sZ_+#Di(Hp=duE7(nN|&Q|w4$pa7pk;S#-BQ3(kT?w0xTQ~%PYGePbGiiv-O<OEufV2j9mavKp#xldQ{|M_-SsDP<9GoVvm&$V<MFK^iZPD!i@bK`lmhZaaBNK+`HBLtoyWe^gmgex7!Wd+{a()qmMF7jIYs?`H)uj^DL||!3l$Qot(T6cevL@M%;+_b-dSq?)icreWC#W2OK+%~-Dk=^Blk)O*>b~To>?Gy|UAp1(#5zOZwzUjIcmoFNcR`QfRWWtaJVrM@TSpal6LXgzo~2^TBCLT`L0ch`G3n`FRgeHwgXcLYtRp!B$=CT*gW5F;0-LP{Ni;(2!LPs;s#=^4IUX!@q;-KR!oc9K+u^n|a&2e$n}OvL#yI5`YK&(g{6TbXmAt$}B&gKA3$Axo$tJ1%y~IL2arF(zt}Yq*HUI?`fiR2MF0uy=1?8FB+DavUOMNcuRpU%l@((Lco2gdJHt%o6EK7C4yb`d|H5t%f>p*?_Gz3$U5rHoKouq8&IO*jPWUr0!)13YM_curwEz+1tGD;<3oOy#s@*J#|euRZCvtH*+T|UePY?up1%QdaRzJD2por;!>F%1IcFQhlwkdCS6?CM&Lj4}g|F`eAal8A}GpZ^-#fKa0u(LL^^j>F4U{f~j0)(K~7#0*Y{TD+-gCgd8&R3m&D_!fW%-6l`R_dqbSWvh+Kg^L(VRh6Wd9kA&veVxZ8Mu&{3QB+uZrVZlQa_kQab|~STUZ-ZKo5)1hRD!hbxHnY_3K$|9yqA-_C-4L2kkb{5+i(t1lx&N(8@{@wQplJPha2#3zhenjEesA1BSg$Yr$h@hiqJ=j(-1KK1-PmS=X#k40q^3^cu*z5-vvO03_{(su}!-g<fTZ34;}>s!;6`0Gg5?qIe3k^HCRF!1b-_eq@QOo8=YDMl?MdBEnHDzXt+_Vs3S_M6?r<~dcf6JcfYNm(F{fs%DKHVeLXbU_QATrKEqMw;NYCY5a%|XCQz!8dCyoG#3`re(Mm<KN4Y@_d$o9pg1E?F7)9xl`oj!n9s*#gV=K)Gpz@W-2@Rssjjeg!IYZ}{&^U$rW2;K*b~@A6->4wSmPl?%d1YmGu@^TmN+y-LYxG;7i{L4gW#Cqv)Nc$Nz(Gy#@#Y(Y$5-kjaTh%LN!CuM>%^!e<XiG*;E*By093w<s^HfjJZR&2ze$AO0K&CG-SbgI38K2+rxoboQCG&9@1&Gbly+j}i13b+e*t^3pv#3k<clBYizWT-;1pCKo0`ff^EN7vVOebxESQK&Q<99Bi^%xRlfQW<q&@yO8jt*{5sI11gsbBu62!T)C?m1;ajhX0h9qyYi92XZi9<#ZN=Z1<ZLX_;EKvheU<EXHqZ*LKG4Fm*I|kZf5_h;x3;Wg3Z3Fv`(?Y=0xMJ)@;IcHbjwej}#^%m>H8bQcN8Sek03yxk0w|Oi2zO1h@LDiuZQFq}q7f~@f4-Wa#n{PZ-ADe5Rk~&WMM_`x`qPoNkF-E+0epl4JCUC8Q-Xr#d%@%nG8Me`gW)0p$s)v%|CR%<vvqDsFt)VJA$H0wf4*RUvO!S*rkJJkg9ADA%+m}r&O{VlCYOr}d7|;^TTw1&Y6%7?shIiJewmvt`a%)pGQXGUz^Pw0cd>uE=;ja1VcusTaDz7$KAplR<^fwxZ%9lM=YdLAhx|L-uqjZ5nM4lzRM*NGLH|4z8g|?dg6+A`Nz%ktcHV|xedt9vkI%5P{o>lwB>FJwXY2~M0gh82b%YM0MqFKr*go140KVxy+@8^VOaWQMKYIw0!x!9dv!gXmDaMimot_dm@Ks#&4TTU^Zf&gAb}jVlfHBd8w9}|Ds5bWOf-11vy{o4<J)j6e3i%*v6}slb03ZC-Y>?Z()=V6*9K3~{JfK3kADSFRP&g8Sl=Hxn?xPG^_y&{)^xd|Vocb=H`5{z5m4bwm7JzL(@ZS#Wl=E-7;r;y81rR!n7*@oX9M~?TZPxOwphHsfq7hNUtjI8)V()aS0%N{SH24^>zWn+MKHdyk7VKf*O;GJCdo|e#Tv;$^E*KuG&Vs^Oy<m?=2tCU4YGBZN<YDs2v}e@lE&zQafu1n%2N?*7-;NGLsY1zG_sHNkqmi+8AQ`0YF^rhtWFQ3cSyEtzf%qOiamZ!dvH(u4x2FDMVH?)_W!N$5!vb4|{L1^TFZh|cW+Sw4gF-N(UVJMF-UY%Rt|f>U<w(@C=Z6LiD)tHiFg_Pv8Xg+in+_OQE3txxfmR^Q@tR4&_sYilsdf7ZHyfnj$Hb?4NE3*p<-oAifrRPw@d>VBG1E$cT+~JHP6Gu~*3{H@-`_^L1Zh@hrp8myLLo#^zvbd0z#`M87mM&W6qxkz4+!P*w&>@XDUu+#4fFyokS!sMOdAdKFYfWl;$lOQh>afdpIa|~OmG}g1;mLOQiSHlCDL71)Qi1VPy_22r3b4j|GYyA9`hSjOO&W;p6Z1M;fGglFUpDzcBDo<d`>1h+)i_g?1urZt&GcFDmLk$Uk|MM&`YT^K?$QT$&nb$VLrjIFsFPBGQD}$@81t7*(ym3=1}BzNyUm07GeBx<_bjT01wV?8Ou+Q`YD0dK~^gp!Q8J>L{mWQ%LDDHEHME9sl*f}jpRfiZkiNXK4yUyCXk0^)t=MPe+uCFav#u1fdz>E99TeM&V3PFe)R$gfKB28cBo-}2hlFmsqY7h3r;*&&m$9UBvI7y(UD|m0HPFgy+=1|x&a-cg-F7cR{kToEr0A3?bwJUL|NBFl9Cc#bRSDm;sCNYB&j<(uhM;R!i5R9<e9XAj;vz*-R0HL{v$a?;C*Q=xH7=Ad$=%JG8YyurqZ>tH$!YgcTP8C{-wGzO8jxF3(*oxWu@5tWvD+9Ydz_my$6FSi?3r~>8u?nzS7u=a_mWLN~}o?m{yd>Z{k1$()=mT5nBPk`qhV_FfYsGaJy(ML?b3>q_?4q{&4Mw%)&xn`b@%q-kaznLr!HjH`O*nzuO!7|7KJWptYJHh4cJw>qR0;Ud4r#O{LMR0o2K6O7eDE6A@5#gX7?+^w+%8?=yaPLBnAawCuG3ra~PP&)Jhv(ij9ZTV8E=dDw)gg~q+bA{ApxxF!1QDe3Il0*DK=-#LGygXNCdMLAjD&8x-o*e3?PmcLkiCxM)fapF7ZGFrgu-;>6%51JWXq2^Em`!iyyfl2FK5XLe+TB5LB`enRHvS*%v)NQPmvZ%m(nhF;jp=u|q)4*KG8k!bFOpt~Pp1_udn$ipVQK^Kj(Ev%}8kt&bmT+QbjC7;~r14o4ozu7o9#W)E09He|W`~;|j-9J`-ml20m~ir?Ma%fOpSvSQvlVLP>|;Ad2%eJYv7s63=$&Z7+_`(2ina;Wl(6~9Ng2QYN3nx`TUe+)pOZHmS9W0*GS})cArxTy0%6pf2b5L)pHKRREi47od_1g`GdasFY{HaOraN-R9FsVh{`XB=h+VS4*e+p~)Fn+ogkV9Yg_;o=O*@Az&4JmHE||ktF2+F%RMygo)N=}>#7Oa4<>W?4NNL#DI2DJYlScu})xL<$R)#m^kmzj^zZb9PcRNMeP#QF#Egwgl=f=2cV}Z9Ow3YTQfF@~qG_gin@<x^yS4TTD^~4ppTSr`-3_c64f~mmObphA45J5n(tf8B&IE;vW&FhF*Hyjv1*{pVxrwnpXwLR+lhc3eb)q2^!jur1``n~slp0(g4F966}J9GbolPiLvH!=>42B&c+hHr?pMD{BSM;?A}TF7Eo0XYmxq#QCM-Y`^{o(lP3FAB2!m|10YI!t8q)FDW(Ya{3RrgIL2-~sF<w;ZT=6(xMUES`tU{mJi?uLeAMB0)`<z!jZ<Pw#|l;<L$0ml`{P-Og+kV8Vs?OiQ@4n9^l7+@kp*h`837oC-1RC!5KDw|T@O$&(K7JU;)hf~>W+A;8{EbF|ZWhAtR*(zkEsBpQG~-dEbKi<3}*Kwwz?f8@>g>alg#w?etaLYh*`WWxq+R@QhzmL|m@&knS$G-1B4tF59NHsHULjX=s1+9jkBIO6iHB0x^r`C|>4F$mEt#GS3<K4llcclY%#!2iorkoI0+5N>KBcZ4=sZD&Z7LbHC_G0#FR(X{EN2#x!1@;x^%Z_5yo3{(i{dz#4l74h#in8GYN<HC%VyJ?1y^K$3eT-G(60n#bbKVOlz)C*_aG&`0p?hso+m)%HW4JccK0M}sJ)JK~OuHd?pM!A(5q&qV~;cU}nx!f9PV}BDbap|ube-e;Az<`U}1uIW7J-*{DB%*SFVWfh$fec+ZEc_Dg_8ChMisYZ$@kpA&w-*fEd+;{msT@5M^1zRVxy0c7&^qFN(~3~3nc_n*fZWOnK)s4X*r8`gGO)TTias^8kfTYI4)NFn$19*vWLl$dv@N9Z>J|qx=X6^!!z<wSR~#`LgyxEbIpEUtw@P5yI89_pM%<e}eKNbH0&~DDY4|8!?rvj$h_34IJpnhcrg|md=_sktnZ)1!6g&&C8u<$P2p}tyQmD$k>Imb$|FTUg-B&G;YOm=ncy>B&%fBl*?x}6cUm3SGqaMEi#hX+UI=U6RsbJWBT^W|e!}hMq0hiN&JAAl3j@Xg=Tk#me_5VFN6b9>P<j|-4{Hx!08-Oh!Qd{oCd;ty*%|qsjg;Lhmu`1{H)q}ZKX(Lee+a#3a)moQ_mt^+vTiXAn-k=?{5n{+>qDvE}2)0i3F~H~=+yu={XeODmwTK|)4NeQc&%C*H2ulhKR{HPTHL{Bnb93*Dldg8)!0j{PO+)6i^NEvwMHj-aV1-Cq9V_70WDKF-%84jdJYWYG8|hMCC359Q2})$z8N#qPTH2++tft>$5G!kWjp=-lc~o|0htNYTKhy8$1u}wGHdo6@@P_dKa`NB4(g=^%U)LHquYLkd+6YfE&O}M`TGLl^h+f#dkYq<HP{{f6NcxJpkR~D-s}bX$2$fqArHjYc!Uf8>{MR?+aq~%0ml^(guN0ELkTdeN2T4eKRr+P+ot&LJMQs})Iu)p~HaZ6FtCJwJ#<zmzQUMLs0SsLS?jvlCFXtb}-&B=j%=eAq-5cx9Q**)ucD@p0>%9nF7Y{<VH-G_SEYtn)k|0`o`Tk%6j%f@*xZ8z3sQ|g@-uidpLnp-k#@TO+^qAg-#8G=;pz#4mXkUV(zY&GRGTIT-v`A(Qc%~0(1EQLw+JrX;f*X4z`Ith^XZGj3>coUAPp==x4!)gP467TM%zK*4RXs?XXxZsKqJKAdEj}Gxauf}+uiAXI30aYC2xp&KpjSBNcJ(bz#&1=shL>2yI4?*V*~lls&blkTMyZ6jn%61ysa*etopql_wfaY|!26BPF*QR_DO1Ll3nl0qfRy~Np&wtZe(eDv+d@4tU@sa6I_s54qRRFWrbIm(@Y++TOLxn%*L+7%Qb^n6CZ7amqhBtQ=s0r`zxa~7zM2GPj<x6~PRI|4>rI0ED^weRFVKlyuq1?z@*jjs+Ft1b>-9G*A(2_Y18S^TZ^0P@ZR9RNn_%Axl}5~me1ToLJHz4bcSq>iffo=}<M%7W*@E8A{$R4hlLw3w-xoo`9iO%&%t7I<1jT=~fNuY6XPb5p5<KC<y$wFKqx7G3HywvuveS&}?+suKcr*Z!&n%L+jXA-#l?m{dv*67)OZ$kH6MM2mwAKM)9ZTFsfRg@LYoW#R3=Ew?@?il86ehVo`WUh}!5Kc?JsJ46DS(Pzgw1~l?TFJ2c#-yrNQ>J!@YQx|G1G{WPkxz)JXvh7{m;IC?WxPPXBGPik9ebU&A2W@(HNxYv+uKlNG6W&&&LplPxM`iiIKnKtv$16_{YIdYff^j1fJm*^X7rr0{P7MTf>vk$+^*Zt1vcUn!69oc5LD|nji0_=06GSW4j4J&4fgl+Sf}N=e6#xD@c41H15OozUy?EC&_)`-z@h@_j2EU=cy(LYnf{N_VYBz;?IL#O_lp<9}#Mzfa$-R!<{{+<JI`dW2eFi(NUgni}Y-}HXFSYtgvB23T?>IRtJV)s7liOexO0l0^wmlEye&DR~aO&(G#zNFJ~6kx$WZC5&UHT?ajl!6lGpvRRCO?fFv5M?fY6DUQH;KzW~LNM6}?*e8tzKWB6%dS)$hz1{PWS+4uoHxN7?)YY_;HUMB#lrOA0i(Pilj0t{@i@frd~ts(cFd&H9Ej@Pf14`WflcCZ+YN04*i#(8c+NMDeBxG4l*7dKbQG!ZG9HUNWbBYi1*POE{yojNP~^kP5|;S+br_Td~D0BVMe_C0ADtidqn5yHm|v9CAZ2K*!aJQ3`c5b2F;h_$K74Y@$_qhe=(`-{2P&=s46QbY1_2z3dP;;IGRruh#BbHd!)Fb6msTNrIR{*pV><R_)n59*jTv$>a0PtSXuBMHwb%?6^tZ$sb^&}jzH*vc1hN1+%R;ctVF!uLh>O;dcXdNT9;=V2q;euv@grUlM?_0t&#KT#HvRiV%F)U_P?ku8vU?OCp?u(2lCy0Sn^;=sB5Sx!X$3+B8XZqOE|B!JNfVa}s(wK!mT<WM7GteXOKNbhdG6X~zXO98JO27~;&0(SG8@GAn3*x|UMeg$?TA|{U@6r=D>Y81YS7xRe0AA&3QYJKDX$qAa~Wy2ZCqdgvQXe5PH3d$PJxhZC!dbFhX3JHSRK<=KHjkfd9P_of_CTwd19k55C1JQ9z3XY#^&-oBtLIK5OL~TSTLQI|@P?$1V7ybUogo+>zI9JXb?7+r?*P6o>dSQm5_l4QI8-8JAtNd}*g9ImKLi&+DLCe7k-ke+j6WmlQtNfqfS2#L#Yi|$t8dW=me7z7Mya{2#38EXxN(Xbi1`r0qWCBeqJ)>awxvKXRwz6k5i&Z5n%C!$<_)Zs$4`rHHO<CVR(Ljk|+2#mwb_6M;$*%yDQuCbS7g?<~H?mxev|5EE9xw`q5x-vP#M{_Nj3w&AYpwo;TSYe5=)W~txn)&w4-C}QmsNJ|h6Ers>AceTByU|M8nkin5h*PRx+ESNaAL$$zblG4#**2WCSxkQtbogi!|D?pbz+xxw9|rj2_KH>+$k6MxqOS6Yh%V^`1JbGd%rCn#`D$VE*h}|KX9ZK3DC74NtG_E+0W@aX>rd^#(~l~)>f>OvczNkfOyJp0U|rz0Aq3uf{TFyVXJaL%3b+Cxgdz>r`*A|A=D0a4H?<QCBkL2QluINq#KZq6>qphq%=3e-1xj~Al?0fjx|RNks<V7NaI}$G7u6NQqONekO@7qubs8BsPqUoW3dQoFF8-RxV{%DG*`0&gfc(Dgowk6`-n}vNlEpdbOKC~eG5LYUr{=uG))+{@#eF68?i1#KbiP2EXu90;)ZN1K|dcMgBITu4N`c{;~wBS7#xaP=P?%im<qhF@m~tLU(b+_B3u<KsYPPm4h@Q!l#P_20dIX-3!?K<NsW;jaCUivL8KQ2RaGfHSMaPOKwkVmcGCvH$9p@{wKSuGR?6|y(*lLvzG;QQvsM^DtX;Br&rztlBr+q)ZVP&0U~z&L&ZHCZipMMMZ*@AHC%!NUXa&-uRJGv1LVZX>i=&=_U&;X*Jlgfg&R()u=7SioNqKShViCU@OGRm<C;%7`<q`AwF$TckTwUUeg|T{@d})B_MS)m+=Nx8}oxux>BSJ@z?c9~7s(IFTVOUQ5%podW`CE80wz1{smgIuDa^p#yP#<&ZBBGm`CIC!gHi^fgZ?|<Z$@hVD>d#H*ZbIyFv23YM1CnYisa77CdH8%Ru1vG8({H<R@b4B}DB8s71uvkyjurECXZei@M-|AdM-wp(sA#d3;QN4@di{bhog~(GDW#};0}FWJ+gZ^JhjSlfYfzW4tRc}c=zIjAk=f;6z^3&M!UAaIj5*&?n`6ATriApOTL!$Xi}#m;6MO)I^+Ing(@O*i+hDw8mqqaBnnO-Qa8h2;oP?3wKE4uRfWjQCmKMJKaYQ#_Jl3iTk}3eUuIn4ynf+|9;U!`(q&W3Q7lg|1hj^o$V+g9g^i42w>eoLraiKmwYjASfzj4bmRz0x4P{%#dxVhacW0O@X_B|gLj-3cJpQe?17|v7z1QbvJvJ5F5fZGA<VpTKq&Tqw<656S8W)ftSQn|T<<RzJr!PM6J8p${3tZi*NY5V_=pSYP1+zY^iEd#F81*0rNtuzIaaeZ&K*y>Altv6eH9Q6-fsm2&57SYMIuCK;^*r&i@?P5`@v307C1OL4=6J6(CWGiSAhM=VA-rwUwp#5px;M342(b+ox$kw@WY#6Ty{~Y++g$Mk>@4$byECP10w_^c=ro7T_oDP>HXa*jV<z~k#zUoh_Fys6m_^{zXcsM5uTct(&Lt#^yn%)W7p~)&y`}Iu-S39&TKa?eX4uiu&Ca7X~(y4yW$q>cH{B-HgYV$Uex~Cx67^we_FI1wk^g{hCPt8p{kl(!WWvwlYg6sxpu!JcSuM)ya3qNuRY>*L^Z?kim5+LilIUI)A@?~u8L$-N`{{3ob6)qZ63q!25#6d;a6jW|V7S+c={bQiH^@P+$vB<=qjEn0a;0vd4kj6gzwB+^&a;ZcdWe24pL$7j%%^W*RG2S758B<OFNaztg!(#mKt7xs$VZ0|R1qh?44Jp_5HoY_l1n5QK``;h`ui`<nrlQ4Que=eL_(m_RNuXV(+js1QXhZ*nn1{`&t6u|tfq?pkZXLCtJ)TEN=?hANF4??!3-6$bl0nBnaYrhjT;No6^aCZJ%s?21c~Qu2GA0-R2F?3)-{s;ayvCjO@<Ph_=z#D|v$5{U$FsChqXc(|T{V-BrksFhddhqCX5XN@Q2_Wrifd!C?F7axD6kR|CVr$enWef_{&P4^A0^eNrXhO^qpaLB#$9Y#ydO<2-$AkG19~Euv29b3PqLsLm&I4`cJWW3-7Qy(>iHDGm30Hx0!Q5c5F$ydhEpW5v;p)%ci{J@^V|t^E-MaKrNp?m_yeD~bHmiPj9gk%Mk`@nxEN=Z-kVA{7|{;;BQ3ABWp9Fj3}^Fc=2O8BDU>)@HMas_BIyP%--~qv4x8)D(bH@-PuGi$JQ^13OhCc@|3Ttn0_(W8Xm8NSs?}1$c7b<acM`R^SD}c+rTQZCKc$=J0Eu2sY5bE2qaG}5sjDow^h#ic&N6LjEQ5OI&vRyp{1A_~gKjmoEawQ*jM+e&{%}-eRJPO0b2lW>q;+L<nV}$wK^5*aI^faEQx?jVN20erdELa=t}8Wv-#o@TC@H1q%64d6oz({>)F4aj|4YHD$C8V%y`&CeI+(KF6UG)r3%X#gPHv}`b#cvNjc~Kz=v6`Z={q{pt1Y#YvBqC%?3{h2d>l6<fjv4e{94n0Yp^+$e5bhfQEM1Yq8H7+*q2y}DDDLma5{8lqd4GFA8560@d!J0vn9mgD3Gus7_)W>vCr&%w!3WAj*{b<@@b9a*_tHnJwO+*b-TzXlPb(2)H3cb3!N%d)`Z!7IkY5AL>f#5IWnez(=5whwwYA8C7gmdKpQGs=4AHUp`w1!lwfP(W7Du<)gz9vuX;sz69!fOT<g*N;QjZ%s}w+Qienq^PVni|pq1T<BAWGuH=?>)M64{`o2D4sczIR%@i8&$r$@yBpCPs;1My2{?f9xl7;PM4S_%S!)uJFPG<!N0ssXuMZqjX~_Wy^Sto>rXl&1`qQqr$1kr6`>dnc+&E5obpSAmoro}hOle8WPJ!70Yi>71cBl)%Smz+U|48zbV2xB(A}g+llQEyOT+aE|3?{wksiuGLUv-0(2rQne03wY^`pCD}?K9e;Kt)QHVZVJ-+MWk0|V_0%%nFEz5UQj5`M&kNA!Pc(iHWmxcC>N;BaxRsuL>eY*^%J=R*Ai?=|cm{u$xEp}fH;b1I!-)dVAq5QOP}!(#b<^Rx<;fi<xp1^zk2cCuiuhGNt`UAINJ%?Y?Mo<@dQBE)+9VxU0wwiouOW5A?@~X4Xu_2UHW*-SK2<SqfX47a+Ar%;$qisf<(vt+UT@ckd3JI+ozrs>elr|QM$c@|5NtNpLZDwMX}A>;yW4}E7CBt|Cxj5gnr!pP%Zk6&QOM2-JT)k^|EvK%fe-@kb57yH9A_{@>||;XrE-v1v`B)mq7)a9&R+3&2CByAQdHpP$K=zgn1I9=-0O?OfzSkZt<F#UMw6!4W7KJ#5Kc@Y3_{mEW+cP3J*FTDb+n>S5~%9~H#RZA6l~j5{hAnRJHp?R4rRzw6MKWqR6Qi$@3c)O{WgeH)k8HW=`03m<Wm}==r1z(0HRpYanuFjChr;4mK2AXvJ1l0z?e79=biXdh0nrRA(%C7P0Od`%`)2)%w+*1D)PozC&z-}#YG0Iy_!w#Rrum@DSt`1wRq<LNdsY;wP->K*0ZNG&nWp35su=_gn#GvJyC5db^qbqPUS%7Hq{}J-e_n%s#SWLSZ)a<FVzWXQf=?AJ?kpg{(k)T!EUtOhW;K~dBN451l#uGTqu)+sczLX-~d9Pn*f*lg}vNocF>+%ADt+i(RT0k8pj^&8FpjT5(g}H&H+8)xJ~(&1EMbEbLWjUEWv7cd(9mt1fqze*kDA<UFB|;m%q*I$t!}!PdDb)&fd!(;i|n`T+z<tq%!l$1Nhvh+}TTzLwOfwGlZmJEmaEhmQpII{nEc+^*~OdpsilEDA0$JJ}fkLKWX%ZU6xDQt8wvB9~pp}_oqK(@_V?NndxS=FrxF;tTzd@+nzEq7Ev~D*%CgEZ9$SX_Oj>v0vB>1%u-3siltjz+Dlh45{K5+1RU2K{Q@5~aIM4sl#+2>bheGdwy4~V1F&b&TsP!(reQ$_d$8cwiPRD49kX<M7?x<V!5&VaZXu)JTQrVs+I?*k7E_eJo{8?cY^H7qM(eV%=za5qUg`)$Ryw+QY8=cGv-P{mSV-8%mefT;=i-`tZc3a`U+qH2Pn1(XlMfR`s!KHEHX%3J3vlAK5DRQE)7qKgF;jne0R|UW$0n)<V!A4O2uR?oZ=`^6E!k}gz=g09a-~dp`aqYDCh9Z}T%6WT-xL_2JK%$7^2)$?Sn0zwl*~i4N=5O<B!kR$w)W`ICMB=;oLh!~evAnpQB1`k8VPFQlz+R>Z^-xM=b^hJp~oM(CX6*;IS!&QfkV*t@iwn*-_2|F@nN8OHsj&cJh$1`MPh_%IgT#5qlz_7(B-a54NF#|rd~ZRq{LPkkm}=xRWc<J*XxNhW^!K@MARFJLGeWg0BSVamKgM9Weg~=knI?jMV)NuDKxZ4l;Xf&Go+#e&9EToX~bv(js^cOE>Nv??=cA!63%&?fG;_SHM}|4DG{ISPqe-e`TE{z&PgjO&O842d-py*ny<qO6tr=0aj?IAvMZA*eEZ9>f<ye1x?3A+65&@Xt>OhYL@QOVg9f!w0QOr(8emV_FeGp881)bMLWdt@Z?5d#jQl?fK@iYB06YLW0C`TS`_k-9YfSD3^Hbd0gqoO~cQ@QCrZSm3j-QT4bIoDCnO@`m(zs2}LV<>cE-P7q8GW+h=FBhsf`tKlRzJHbC8FraI!05gG9NQdHcZ1B_wLZl-yy_>t+%Ybe2T|jTQfUr&trtj4*l2>SuQ6x_qB1g>gx_K!#hXS(Br~1WyUMpkG1g~I^Wb)m^SO0EAwfVRhD?S)_V$X+0<i|vAeQ3b<y!hRC;^N_C4NVgNmeKVK6BmP~^Eu(@+4Elb9@;_nPMj4hUdj0!33WAPk38c<GQ0A%qa(-^#YNip*(0YKCJSk2cK0WWDFtmMf2s|AVKflI3iY(lQ3pI06JhS`dSAk`ZDIr9EPZILbm8!y<|hMF=5^5JHF|BO@{*GE$TdbJ>!5r2zs?ySU+or9|N=b+Ih*y$OU5W{}7rj)i*14hcHXX)ixERzbHzu{%kou_PfRZ8XbUOU)~2MCvl`t%g<JWNix$>Q}%!ZP~)5E)v65&}@s?W6idWni?tGkuXDgNp7A~Y1-_pDyvs^-AmU{YIN%qJ3mZrT?xuU$hS_C!}mrbU0uEm9!VI$m$Aakucv2F$~;5@b8d1lTRGLqX07iTUjMLSEPwuH&1T$pARY`e(p4~-JAJXFD^MeWWEXT1NnF|KH04J8RVh=KEo&I;b`T2?Xu`z1u|(oyq-dpX8`Cn)gK>}CC$fgmV1xt?%3B`FX(1}1Nak)g1^EHa=|CA0o1|j}H%ST6R)Ppuv<Qn&K1jeUcS0K3L&>dZbsT%rR3H^5n)l)H6#HPYQ}SmB2U-!&llPoJ3p#lxK!W+=$fE=q$Ff7Wnz2=@SM8?N5~2}tX)l)-a=H|~a71A^G9_Vf+0^@n(hHu4p<<2?)3T;LFkW(ws`xfLV(pt^(s_TXhu;95e95T3hnd3xFaCDISA+7BD-{6z9!YBJY3X^@Qr=BVj!q}hQ^8N8r|eY<B9AtI>VI|kw-Cz)OFT5&AsGUcD*$Eo)h^Ck9+LbJvx}Su*zR2wlWMWweFg^?3?R>h^$I%xEB41S+v~(_%5z4^;ZPca*<}w{?ZBK=h0$J5x^?hILj6=;ys+0na_9G+(riT?(#jK3=?iPrn(+n0S2rT*sDFvic3(S7DkzyRttLgd;=AE^o{23LuzO)qY+_8GIFnELcMduG>x+Rd(%r(~g`=sxqRcv3{kd_Yo<Si@r-qFh7@|R3KcHbndB}?`?j*3y$aNS{<F@*rMJJTKaS#fmpu}QmZ$-PfY-8kzCs2gob9Li^Gi8vqvkqp3%$dJi2gfEczIxp3(J(2Nx;rzgfx^93eY{RS&l9(D4Oxda))0+#=2`^n6*kxNSL4e4=}#jt7!w=-q?#@xxYERtXRP}YxF|8Ec<XSM_Hg){DWXUCTEP1sgLWJs!5qPd&kGnIdKYNcr;fvR30o4_q#!Zr%M2Tn;(RKf2f9WLQj?I?F*<uku2EK<<Ux)Fhg&l|+Aob>$AGAt26>|9Hw#l#zDn)JGwPM^WNsx6m_pJ%h;94p8Sqc-wrif_P0dmowoS=}r(0>2vryUqHL0vX0jV(100S{|o_!&{o0bu1%1+8q^hnsssv>tYs9&ftdiqHoi(|hTGGVg76jjK7U|KzFi4<KuUZy~9!xJ+Q&l&sqia!M6C*$A+A^ok(|G+T}^N5@#0|HgnZ4MVMZu_5QAQx!U<{ypBWw^*1&fPtRz;Wd7>@q2SV7iruCiWIE#1K%{lO4rkvJmVNy=rwo@xd0Ht=3SsV$eWI1a8uB-d=<_8wrQb{U{nkpjdFT_Fi`^kA4)n-W%NLg!M@p3VOm}z+?qfoM<;elfk_PFj)wZf!1YsB&U~qSE{vg$?6uJf^MY&w=?mX_~o}U<@7Sb&zAfU2QuC#Bnrt`=1pJrYw|5PYLA~vT)MG_)5aNAcky;uKKpIA5Yuh9$DR~VU3_Q9`Y=nPeJ-6LO0UkGDpKhP-@xuCg)|HlmWm2x+;>YUoWu#WI^HqPlSB163BV!cF3230b8+Km+h48x++;xn)U&K`{+A8x<E|_wF8WNo0#?oH)Sg5s%|!s$aey{Jor#U|9^IY~pYh&@UfuSRGwABpe1`dq{0by@Xgf-QmU)%p#|EZHV9y!qAL$F@y*WWh%n$D*)AAdYu5ofj`51GnD(Q$GlN)0E%!jY>d{B#m5c3a1zD6x@)RuRLH_>Y^3z8#R37&53*k7CJ54qY{)-M7V3~m)m$HNBB8EJ$ltHU;g)Gy#x&;R!;5Jd7L()<l;Pf~3t&zPnCkUdX1P36s~ms3A7tAq?w@g+PpbUf;80ym*8c}s0HzU6gIv_YiV5=XKG8J!V^ZSgft2)HA-@=U$o?5y|yKQwpFh*Qj|hHRM1;I8`sR@enffUM;dp}L6|NU})XJGPZJ1n_S!ljrdB1?#>sQZ=RF^4FC^O>SGDj=ZhviAJ#}wmagB?=vwgBPItZ6WbV>RV*rC$Vu(eB_*U3H-x!?l_n>E-0%YJNxW-UY84)_d@9e*hS|#|`{M0FML})C=;v6a&on#pv%VvE$LCamGw*P84R#7g_Vaab*<*DQ!pDPX%57wbu<A=A6@uwlC>D97{^BIZSuhuhlbm3dM(=nCfiL#baVKo_yw5&S%wHlZ1RYc#?wy@PG8tv{|NmMdH3H;GOsa!u*x4cEAvx;Qp9kuhCiB&4Vr7~{rn8CKAgKy=;Y1fU`uw=%`|5JOQmvil{zNIH%_sdAZyo)jiFDaPB0zMK62m}U_j<if2L%B4F3qaNC!6p4fY<2ojSKNBl38woc#&cy1}&al&HD==N%mK6)W+82m|ZEAPJ@A5P6fad&f@|28gya$?MHxQvWnoN(3Rz&V>vc$gxn4xmRl6E5@&zUZL1ex*bjY4mNTo_MAi&XODjf=#!;|F>UVyQ&?)2o6bNAh<Gu6X8y~7H-egEL&M1+>)q>S}xGZ{w8J<;V?jBp35Otu(%gmkkd7u7+oRV033M4<WO!(#Er6i}-$@B8CBu{38zY?Yd7eRhG&V;qNDTClIw6t4Br0TAhRT9P2X<Gt~%GxJzY^37~GFJ7OAsITzbg_aNXKHMpfH@1_mcUh0$+RoqB(%3Za=UzU4$3*m;S9oow_RXz;Y-Ss7WTO+E2JTw#$-l6L;Iu-0Ou0`E*BR1jO%_zxo8g%fk8_=$2}>i!_yvJ_1H)(Ih<L|mZkO~nQg|oCleGn-KjhpLQ&!&wGcNiuq6hU_p7dkCI$kH5wR)9>+G=35c%WN`OyWAof9(uO%KOYzkUM%",512259),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55701},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108891},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",43660},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("boutiqueconfirm64",function()
local B=module("Boutique")local gp=assert(G.boutique)local pr=assert(H.profile[me])
local site=R.boutiques[1]local ch=onFoot((site.room*CFrame.new(0,3.2,-5)).Position)player:SetAttribute("Room",site.boutique)player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)
local f=assert(invokes.BoutiqueNet)local folder=assert(workspace:FindFirstChild("NYDBoutiques"))local prompt=assert(folder:FindFirstChild("Boutique_relic"):FindFirstChild("BoutiqueCounter",true))
local A,BID="relic_knit","relic_jacket"local w=B.state(pr)w.owned[A]=nil w.owned[BID]=nil w.equipped.shirt=nil
pr.cash=100000 local cash=pr.cash local oldDaily=pr.daily pr.daily=math.floor(os.time()/86400)
local career=pr.life and pr.life.career local oldFinds,oldBeen
if career then oldFinds,oldBeen=career.finds,career.been local finds,been={},{}for _,q in ipairs(module("Career").places)do finds[q[1]]=1 been[q[1]]=1 end career.finds,career.been=finds,been end
local t=os.clock()repeat local cat=f(me,"catalog","relic")if type(cat)=="table"and#cat.items==11 then break end task.wait(.35)until os.clock()-t>20
prompts[prompt](me)task.wait(.5)frames(4)assert(pg:FindFirstChild("NYDBoutique"),"real boutique UI not opened")
assert(gp.select(A),"actual garment A unavailable")
local first,old=f(me,"buy","relic",A)assert(first=="confirm","first actual confirmation missing")task.wait(.25)
assert(gp.select(BID)and gp.select(A),"actual catalogue A/B/A selection failed")
local res,fresh=f(me,"buy","relic",A)
assert(res=="confirm"and pr.cash==cash and not B.state(pr).owned[A],"A→B→A ordinary Buy used unseen old confirmation and charged")
assert(type(old)=="string"and type(fresh)=="string"and old~=fresh,"fresh explicit server challenge missing")task.wait(.25)
local forged,nextToken=f(me,"buy","relic",A,old)assert(forged=="confirm"and nextToken~=fresh and pr.cash==cash,"stale explicit challenge charged")task.wait(.25)
task.wait(9.15)local expired,renew=f(me,"buy","relic",A,nextToken)
assert(expired=="confirm"and renew~=nextToken and pr.cash==cash,"expired challenge charged")task.wait(.25)
assert(gp.select(A)and gp.act,"actual purchase button callback unavailable")
local function action()local ui=assert(pg:FindFirstChild("NYDBoutique"))return assert(ui:FindFirstChild("Boutique"):FindFirstChild("Action"))end
local function ordinary()return action().Text:find("Купить",1,true)~=nil end
assert(ordinary(),"ordinary action should start unconfirmed")
local original=invokes.BoutiqueNet local late=false
invokes.BoutiqueNet=function(p,op,shop,id,token)
local a,b=original(p,op,shop,id,token)
if p==me and op=="buy"and id==A and not late then late=true task.wait(.6)end
return a,b
end
task.spawn(gp.act)task.wait(.1)assert(late,"actual delayed response fixture did not execute")
assert(gp.select(BID)and gp.select(A),"selection while awaiting confirmation failed")task.wait(.65)frames(3)
invokes.BoutiqueNet=original
assert(ordinary()and pr.cash==cash and not B.state(pr).owned[A],"late confirmation armed a different selection epoch")
gp.act()task.wait(.3)frames(3)
assert(action().Text:find("Подтвердить",1,true)and pr.cash==cash,"first visible Buy charged or failed explicit confirm label")
gp.act()task.wait(.35)frames(3)
local paid=cash-B.byID[A].price
assert(pr.cash==paid and B.state(pr).owned[A]and B.state(pr).equipped.shirt==A,"fresh explicit second tap failed actual purchase")
local repeatBuy=f(me,"buy","relic",A,renew)assert(type(repeatBuy)=="table"and pr.cash==paid,"duplicate/replayed buy debited wallet")task.wait(.25)
assert(gp.select(BID),"actual second garment unavailable")gp.act()task.wait(.3)frames(3)
assert(action().Text:find("Подтвердить",1,true),"read-only transition confirmation setup failed")
pr.readOnly=true gp.act()task.wait(.3)frames(3)pr.readOnly=nil
assert(pr.cash==paid and not B.state(pr).owned[BID]and ordinary(),"read-only explicit confirmation debited or retained stale challenge")
local askRO,tokenRO=f(me,"buy","relic",BID)assert(askRO=="confirm"and tokenRO,"read-only replay setup")task.wait(.25)
pr.readOnly=true assert(f(me,"buy","relic",BID,tokenRO)=="temporary","read-only replay accepted")pr.readOnly=nil task.wait(.25)
local retry,tokenRetry=f(me,"buy","relic",BID,tokenRO)
assert(retry=="confirm"and tokenRetry~=tokenRO and pr.cash==paid,"read-only transition failed to invalidate server challenge")
task.wait(.25)local low=B.byID[BID].price-1 pr.cash=low
assert(f(me,"buy","relic",BID,tokenRetry)=="cash"and pr.cash==low and not B.state(pr).owned[BID],"insufficient funds explicit challenge charged")
pr.cash=paid task.wait(.25)
local income,tokenIncome=f(me,"buy","relic",BID,tokenRetry)
assert(income=="confirm"and tokenIncome~=tokenRetry and pr.cash==paid,"income recovered into stale confirmation charge")
local serverB=assert(H.boutique,"actual server Boutique unavailable")local prior=serverB.loadedTextures[BID]
task.wait(.25)serverB.loadedTextures[BID]=false local withheld=f(me,"buy","relic",BID,tokenIncome)serverB.loadedTextures[BID]=prior
assert(withheld=="unavailable"and pr.cash==paid,"unavailable source explicit challenge charged")task.wait(.25)
local recovered,tokenRecovered=f(me,"buy","relic",BID,tokenIncome)
assert(recovered=="confirm"and tokenRecovered~=tokenIncome and pr.cash==paid and not B.state(pr).owned[BID],"source recovered into stale confirmation charge")
pr.daily=oldDaily if career then career.finds,career.been=oldFinds,oldBeen end
gp.close()assert(not street.menu,"boutique input not restored")player:SetAttribute("OnFoot",false)frames(3)
report("BOUTIQUECONFIRM64 PASS actual A/B/A, old/expired/replayed challenge, delayed genuine server result, explicit second visible button, exact single purchase, read-only, insufficient funds/source recovery replay")
end)
guard("boutiqueclothes",function()
local B=module("Boutique")
local pr=H.profile[me]assert(pr and not pr.readOnly,"profile unavailable")
assert(#R.boutiques==2 and#R.stores==11,"boutique accidentally registered as robbery target")
local folder=workspace:FindFirstChild("NYDBoutiques")assert(folder,"missing boutiques")
local relic=R.boutiques[1]
local function pos(s)return(s.room*CFrame.new(0,3.2,-5)).Position end
local ch=onFoot(pos(relic))player:SetAttribute("Room","relic")player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)
local f=invokes.BoutiqueNet assert(f,"remote not bridged")
assert(f(me,"catalog","bad")==nil and f(me,"equip","relic","cavalier")==nil,"unvalidated catalogue")
local cp=REAL:GetService("ContentProvider")
for _,i in ipairs(B.ITEMS)do if i.slot=="shirt"or i.slot=="pants"then
local cls=i.slot=="shirt"and "Shirt"or "Pants"local obj=Instance.new(cls)
obj[cls.."Template"]="rbxassetid://"..B.TEXTURES[i.id]
local loaded=false local ok,e=pcall(function()
cp:PreloadAsync({obj},function(_,status)if status==Enum.AssetFetchStatus.Success then loaded=true end end)
loaded=loaded or cp:GetAssetFetchStatus(obj[cls.."Template"])==Enum.AssetFetchStatus.Success
end)obj:Destroy()
assert(ok and loaded,"failed actual clothing texture load "..i.id.." "..tostring(e))
report("texture",i.id,"loaded")
end end
local before=pr.cash local cat
for _=1,40 do
cat=f(me,"catalog","relic")
local ready=type(cat)=="table"and#cat.items==11
if ready then for _,i in ipairs(cat.items)do if not i.available then ready=false end end end
if ready then break end task.wait(.3)
end
assert(type(cat)=="table"and#cat.items==11,"the catalogue of the gothic house is incomplete")
local known={}for _,i in ipairs(cat.items)do known[i.id]=true end
for _,id in ipairs({"relic_knit","relic_jacket","relic_ivory","relic_jeans","relic_trouser"})do assert(known[id],"clothing SKU missing "..id)end
local legacy={life={boutique={owned={relic_knit=true,relic_jacket=true,relic_jeans=true,relic_trouser=true},equipped={shirt="relic_knit",pants="relic_trouser"}}}}
local old=B.state(legacy)
assert(old.owned.relic_jeans and old.equipped.shirt=="relic_knit"and old.equipped.pants=="relic_trouser"and not old.owned.relic_ivory,"legacy wardrobe compatibility")
for _,i in ipairs(cat.items)do assert(i.available,"missing verified clothing texture "..i.id)end
local state=B.state(pr)
for id in pairs(known)do state.owned[id]=nil end
state.equipped.shirt=nil state.equipped.pants=nil
pr.cash=100000
player:SetAttribute("Wanted",2)assert(f(me,"catalog","relic")==nil,"wanted access")
player:SetAttribute("Wanted",0)
local root_=ch.HumanoidRootPart root_.CFrame=CFrame.new(R.origin,4,0)
assert(f(me,"buy","relic","relic_jacket")==nil,"remote purchase out of range")root_.CFrame=CFrame.new(pos(relic))
local amount=pr.cash
pr.readOnly=true assert(f(me,"buy","relic","relic_jacket")=="temporary"and pr.cash==amount,"read-only wallet purchase")pr.readOnly=nil task.wait(.25)
assert(f(me,"equip","relic","relic_jacket",{owned=true,price=0})=="not_owned","client-supplied ownership accepted")
task.wait(.25)
local ask1,token1=f(me,"buy","relic","relic_jacket")assert(ask1=="confirm"and type(token1)=="string","missing confirmation")task.wait(.35)
assert(type(f(me,"catalog","relic"))=="table","reopen catalog")assert(f(me,"catalog","relic")==nil,"catalogue rate limit")
local ask2,token2=f(me,"buy","relic","relic_jacket",token1)assert(ask2=="confirm"and token2~=token1 and pr.cash==amount,"stale confirmation after reopen")task.wait(.25)
assert(f(me,"close","relic")==true,"close confirmation reset")
local ask3,token3=f(me,"buy","relic","relic_jacket",token2)assert(ask3=="confirm"and token3~=token2 and pr.cash==amount,"stale confirmation after close")task.wait(.25)
local bought=f(me,"buy","relic","relic_jacket",token3)assert(type(bought)=="table"and pr.cash==amount-B.byID.relic_jacket.price,"wrong charge")task.wait(.25)
local shirt=ch:FindFirstChildOfClass("Shirt")assert(shirt and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_jacket,"real shirt not applied")
assert(type(f(me,"buy","relic","relic_jacket"))=="table"and pr.cash==amount-B.byID.relic_jacket.price,"duplicate charge")task.wait(.25)
assert(type(f(me,"remove","relic","relic_jacket"))=="table"and B.state(pr).equipped.shirt==nil,"remove failed")task.wait(.25)
assert(type(f(me,"equip","relic","relic_jacket"))=="table"and B.state(pr).equipped.shirt=="relic_jacket","re-equip failed")
task.wait(.25)
local pantsPrice=pr.cash
local askP,tokenP=f(me,"buy","relic","relic_jeans")assert(askP=="confirm"and type(tokenP)=="string","pants confirmation")task.wait(.25)
assert(type(f(me,"buy","relic","relic_jeans",tokenP))=="table"and pr.cash==pantsPrice-B.byID.relic_jeans.price,"pants charge")
local pants=ch:FindFirstChildOfClass("Pants")
assert(pants and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES.relic_jeans,"real pants not applied")
for _,id in ipairs({"relic_knit","relic_ivory","relic_trouser"})do
task.wait(.25)
local item=B.byID[id]local balance=pr.cash
B.state(pr).owned[id]=nil
local ask,token=f(me,"buy","relic",id)assert(ask=="confirm"and type(token)=="string","missing confirmation "..id)task.wait(.25)
assert(type(f(me,"buy","relic",id,token))=="table"and pr.cash==balance-item.price,"wrong charge "..id)
local cls=item.slot=="shirt"and "Shirt"or "Pants"
local worn=ch:FindFirstChildOfClass(cls)
assert(worn and worn[cls.."Template"]=="rbxassetid://"..B.TEXTURES[id],"actual garment not applied "..id)
assert(B.state(pr).owned[id]and B.state(pr).equipped[item.slot]==id,"wardrobe ownership missing "..id)
end
task.wait(.25)
local balance=pr.cash assert(type(f(me,"equip","relic","relic_jacket"))=="table"and pr.cash==balance,"previously purchased shirt charged again")
task.wait(.25)
assert(type(f(me,"equip","relic","relic_jeans"))=="table"and pr.cash==balance,"previously purchased pants charged again")
local oldArch=ch.Archivable ch.Archivable=true local dead=ch:Clone()ch.Archivable=oldArch
for _,obj in ipairs(dead:GetDescendants())do if obj:IsA("Tool")or obj:IsA("LuaSourceContainer")then obj:Destroy()end end
dead.Parent=workspace dead:PivotTo(CFrame.new(pos(relic)))dead.Humanoid.Health=0
local living=over.Character over.Character=dead
assert(f(me,"catalog","relic")==nil and f(me,"buy","relic","relic_ivory")==nil,"dead avatar purchase")
over.Character=living dead:Destroy()
H.dirty[me]=true H.saveWallet(me)
local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
for id in pairs(known)do assert(saved.life.boutique.owned[id],"wardrobe item not persisted "..id)end
assert(saved.life.boutique.equipped.shirt=="relic_jacket"and saved.life.boutique.equipped.pants=="relic_jeans","worn outfit not persisted")
local showroom=folder:FindFirstChild("Boutique_relic")
local wait=0
repeat
local count=0 for _,w in ipairs(B.LOOKS.relic)do if showroom:FindFirstChild("Lookbook_"..w[1])then count+=1 end end
if count==3 then break end task.wait(.35)wait+=.35
until wait>12
local positions={}
for _,w in ipairs(B.LOOKS.relic)do local id=w[1]
local rig=showroom:FindFirstChild("Lookbook_"..id)
local shirt=rig and rig:FindFirstChildOfClass("Shirt")local pants=rig and rig:FindFirstChildOfClass("Pants")
assert(shirt and shirt.ShirtTemplate=="rbxassetid://"..B.TEXTURES[id]and pants and pants.PantsTemplate=="rbxassetid://"..B.TEXTURES[w[2]],"display outfit missing "..id)
local at=rig:GetPivot().Position
for _,prior in ipairs(positions)do assert((at-prior).Magnitude>4,"mannequins overlap")end positions[#positions+1]=at
end
assert(#positions==3,"wrong mannequin count")
for _,s in ipairs({Vector2.new(844,390),Vector2.new(390,844),Vector2.new(1280,720)})do
VIEW=s task.wait(.35)local model=folder:FindFirstChild("Boutique_relic")local prompt=model and model:FindFirstChild("BoutiqueCounter",true)
assert(prompt and prompts[prompt],"counter interaction missing")prompts[prompt](me)task.wait(.4)frames(2)
local ui_=pg:FindFirstChild("NYDBoutique")assert(ui_ and ui_:FindFirstChildWhichIsA("ViewportFrame",true),"boutique UI missing")
local shell=ui_:FindFirstChild("Boutique")local preview=shell:FindFirstChild("Preview")local list=shell:FindFirstChild("Catalogue")local action=shell:FindFirstChild("Action")
assert(shell and preview and list and action and action.Text~="","missing layout controls")
local world=preview:FindFirstChildWhichIsA("WorldModel")
local avatar=world and world:FindFirstChildWhichIsA("Model")
local shown=avatar and avatar:FindFirstChildOfClass("Shirt")
assert(shown and shown.ShirtTemplate=="rbxassetid://"..B.TEXTURES.relic_knit,"preview does not use actual Nocturne shirt texture")
if shell.AbsoluteSize.X>4 and shell.AbsoluteSize.Y>4 then
local lo=action.AbsolutePosition.Y
local pb=preview.AbsolutePosition.Y+preview.AbsoluteSize.Y local lb=list.AbsolutePosition.Y+list.AbsoluteSize.Y
assert(pb<=lo+1 and lb<=lo+1,"preview/list overlap buy action: "..tostring(s).." preview="..pb.." list="..lb.." action="..lo)
local description=shell:FindFirstChild("Description")local status=shell:FindFirstChild("Status")local close=shell:FindFirstChild("Close")
assert(description and status and close,"missing footer controls")
assert(pb<=description.AbsolutePosition.Y+1 and description.AbsolutePosition.Y+description.AbsoluteSize.Y<=lo+1,"preview/description/action overlap")
assert(lo+action.AbsoluteSize.Y<=status.AbsolutePosition.Y+1,"action/status overlap")
assert(action.AbsoluteSize.Y>=42 and close.AbsoluteSize.Y>=40,"touch controls too small")
report("boutiqueclothes layout",tostring(s),tostring(shell.AbsoluteSize),tostring(action.AbsoluteSize),"preview",pb,"list",lb,"action",lo)
else report("boutiqueclothes layout",tostring(s),"headless AbsoluteSize unavailable; logical layout checked")end
G.boutique.close()assert(not street.menu,"menu input not restored")
end
player:SetAttribute("OnFoot",false)frames(3)
report("boutiqueclothes","5 actual textures, ownership/payments, save, 3 real display outfits and 3 measured layouts")
end)
guard("boutiquewatches",function()
local B=module("Boutique")
assert(#B.ASSETS==5 and B.WATCH.vertige,"two bodies of watches and the things to wear")
assert(B.byID.cavalier.price==18500 and B.byID.cavalier.title:find("^CORONEX / Marine"),"Marine price/name wrong")
assert(B.byID.vertige.price==34500 and B.byID.vertige.title:find("^CORONEX / GMT"),"Meridian price/name wrong")
local ids={"cavalier","vertige"}
local pr=H.profile[me]assert(pr and not pr.readOnly,"profile unavailable")
local folder=workspace:FindFirstChild("NYDBoutiques")assert(folder,"missing boutiques")
local time=R.boutiques[2]
local function pos(s)return(s.room*CFrame.new(0,3.2,-5)).Position end
local f=invokes.BoutiqueNet assert(f,"remote not bridged")pr.cash=100000
local state=B.state(pr)state.owned.cavalier=nil state.owned.vertige=nil state.equipped.watch=nil
local legacy=B.state({life={boutique={owned={vertige=true},equipped={watch="vertige"}}}})
assert(legacy.owned.vertige and legacy.equipped.watch=="vertige","old wardrobe key lost")
local ch=onFoot(pos(time))player:SetAttribute("Room","time")player:SetAttribute("InStore",true)player:SetAttribute("Wanted",0)task.wait(.25)
local assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
local watchT=os.clock()
repeat
local ready=true for _,id in ipairs(ids)do if not B.watchData(id)or not B.watchData(id,true)then ready=false end end
if ready then break end
if assets and assets:GetAttribute("FashionReady")then break end
task.wait(.35)assets=REAL:GetService("ReplicatedStorage"):FindFirstChild("NYDAssets")
until os.clock()-watchT>35
for _,a in ipairs(B.ASSETS)do if a[2]>0 then
local m=assets and assets:FindFirstChild(a[1])local n=0 local ref=false
if m then for _,d in ipairs(m:GetDescendants())do
if d:IsA("MeshPart")then n+=1 end
if d:IsA("BasePart")and d.Name:find("REF",1,true)then ref=true end
end end
report("fashion loaded",a[1],a[2],"meshes",n,"REF",ref)
assert(m and ref and n>0 and n==m:GetAttribute("MeshParts"),"actual InsertService source incomplete: "..a[1])
end end
local cat=f(me,"catalog","time")
assert(type(cat)=="table"and#cat.items==8 and cat.moreSoon==false,"wrong reviewed watch catalogue")
for i,id in ipairs(ids)do assert(cat.items[i].id==id and cat.items[i].available,"missing approved watch "..id)end
if not true then
local amount=pr.cash
assert(f(me,"buy","time","vertige")=="unavailable"and pr.cash==amount,"pending watch sold")task.wait(.25)
end
local allHigh={}
for _,id in ipairs(ids)do
local source,world=B.watchData(id),B.watchData(id,true)assert(source and world,"actual watch meshes not usable "..id)
local worldIDs={}for _,q in ipairs(world)do worldIDs[q.src.MeshId]=true end
local highIDs={}for _,q in ipairs(source)do highIDs[q.src.MeshId]=true end allHigh[id]=highIDs
local initialCash=pr.cash
assert(f(me,"equip","time",id,{owned=true})=="not_owned","client-supplied watch ownership accepted")task.wait(.25)
pr.readOnly=true assert(f(me,"buy","time",id)=="temporary"and pr.cash==initialCash,"temporary wallet purchased watch")pr.readOnly=nil task.wait(.25)
local ask,token=f(me,"buy","time",id)assert(ask=="confirm"and type(token)=="string","watch confirmation failed "..id)task.wait(.25)
local r=f(me,"buy","time",id,token)
assert(type(r)=="table"and pr.cash==initialCash-B.byID[id].price and player:GetAttribute("BoutiqueWatch")==id,"watch purchase failed "..id)
local wrist=ch:FindFirstChild("NYDWristwatch")assert(wrist and wrist:FindFirstChildWhichIsA("MeshPart",true),"watch not worn")
local meshN=0 for _,p in ipairs(wrist:GetDescendants())do if p:IsA("MeshPart")then
meshN+=1 assert(worldIDs[p.MeshId]and not p.Anchored and not p.CanCollide and p:FindFirstChildWhichIsA("WeldConstraint"),"unsafe/non-world jewelry part")
end end
assert(meshN==#world and meshN<=64,"world watch budget failed")
task.wait(.25)local balance=pr.cash local firstWeld=wrist:FindFirstChildWhichIsA("WeldConstraint",true)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"idempotent watch re-equip charged")
assert(ch:FindFirstChild("NYDWristwatch")==wrist and firstWeld:IsDescendantOf(wrist),"unchanged watch recloned")
wrist:FindFirstChildWhichIsA("MeshPart",true):Destroy()task.wait(.25)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"repair equipped watch charged")
local repaired=ch:FindFirstChild("NYDWristwatch")assert(repaired and repaired~=wrist and repaired:FindFirstChildWhichIsA("MeshPart",true),"invalid wrist mesh not repaired")
task.wait(.25)
assert(type(f(me,"remove","time",id))=="table"and player:GetAttribute("BoutiqueWatch")==""and not ch:FindFirstChild("NYDWristwatch"),"unequipped watch still advertised")task.wait(.25)
assert(type(f(me,"equip","time",id))=="table"and pr.cash==balance,"free watch re-equip failed")
report("watch purchase/world/reuse",id,meshN,"meshes")
task.wait(.25)
end
task.wait(.35)local store=folder:FindFirstChild("Boutique_time")
local prompt=store and store:FindFirstChild("BoutiqueCounter",true)
assert(prompt and prompts[prompt],"time counter missing")prompts[prompt](me)task.wait(.4)frames(2)
for _,id in ipairs(ids)do
assert(G.boutique.select(id),"actual catalogue selection failed "..id)frames(2)
local gui=pg:FindFirstChild("NYDBoutique")local frame=gui and gui:FindFirstChild("Boutique")
local view=frame and frame:FindFirstChild("Preview")local world=view and view:FindFirstChildWhichIsA("WorldModel")
local detail=world and world:FindFirstChild("NYDWristwatch")assert(detail,"actual macro preview missing "..id)
local previewN=0 for _,q in ipairs(detail:GetDescendants())do if q:IsA("MeshPart")then
assert(allHigh[id][q.MeshId],"preview must use actual macro source "..id)previewN+=1
end end
assert(previewN>0 and previewN==#B.watchData(id),"macro preview incomplete")
assert((frame:FindFirstChild("MoreSoon",true)~=nil)==(not true),"pending hint wrong")
report("watch macro preview",id,previewN)
end
G.boutique.close()assert(not street.menu,"time store menu did not close")
local oldArch=ch.Archivable ch.Archivable=true local dead=ch:Clone()ch.Archivable=oldArch
for _,obj in ipairs(dead:GetDescendants())do if obj:IsA("Tool")or obj:IsA("LuaSourceContainer")then obj:Destroy()end end
dead.Parent=workspace dead:PivotTo(CFrame.new(pos(time)))dead.Humanoid.Health=0
local living=over.Character over.Character=dead
assert(f(me,"catalog","time")==nil and f(me,"buy","time","cavalier")==nil,"dead avatar purchase")
over.Character=living dead:Destroy()
local initial=AR.set.fp local poseT=os.clock()
while assets and(not assets:FindFirstChild("g59_kit")or not assets:FindFirstChild("g59_rifle"))and os.clock()-poseT<45 do task.wait(.5)end
assert(assets and assets:FindFirstChild("g59_kit")and assets:FindFirstChild("g59_rifle"),"existing first-person cosmetic pose source not loaded")
hold_("rifle")if AR.set.fp==0 then AR.view_()end
local previous
for _,id in ipairs(ids)do
task.wait(.25)assert(type(f(me,"equip","time",id))=="table","FPS watch equip failed")
live_(.6)
local fp=AR.vm and AR.vm.watchModel assert(fp and fp.Parent and fp:FindFirstChildWhichIsA("MeshPart",true),"first-person watch missing "..id)
if previous then assert(previous~=fp and not previous.Parent,"previous watch leaked during cosmetic swap")end previous=fp
for _,q in ipairs(fp:GetDescendants())do if q:IsA("MeshPart")then assert(allHigh[id][q.MeshId],"first-person watch must use actual macro source "..id)end end
local viewPoint=camera.CFrame:PointToObjectSpace(fp:GetPivot().Position)
assert(viewPoint.Z<0 and viewPoint.Magnitude<5,"first-person watch is behind/away from view")
report("cosmetic first-person wrist",id,tostring(viewPoint))
end
H.dirty[me]=true H.saveWallet(me)
local saved=dataStore("NYD_Wallet_1"):GetAsync("u"..me.UserId)
for _,id in ipairs(ids)do assert(saved.life.boutique.owned[id],"watch collection not persisted "..id)end
assert(saved.life.boutique.equipped.watch==ids[#ids],"worn watch not persisted")
if AR.set.fp~=initial then AR.view_()end
player:SetAttribute("OnFoot",false)frames(3)
assert(previous and not previous.Parent,"first-person jewelry leaked after exit")
report("boutiquewatches","reviewed models, actual world/preview/FPS source, purchase/repair/save; cosmetic-only",#ids)
end)
local function marcher(ch)
local group=workspace:FindFirstChild("MidtownPatrol")local rp=RaycastParams.new()rp.RespectCanCollide=true rp.FilterDescendantsInstances={group,ch}rp.FilterType=Enum.RaycastFilterType.Exclude
return function(dt)for _,m in ipairs(group:GetChildren())do local h,r=m:FindFirstChildOfClass("Humanoid"),m:FindFirstChild("HumanoidRootPart")if h and r and h.Health>0 then
local at,to=r.Position,h.WalkToPoint local d=Vector3.new(to.X-at.X,0,to.Z-at.Z)local way=math.min(d.Magnitude,h.WalkSpeed*dt)
if way>.02 then local dir=d.Unit local hit=workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir*(way+.3),rp)if hit then local n=Vector3.new(hit.Normal.X,0,hit.Normal.Z)if n.Magnitude>.1 then n=n.Unit dir=dir-n*dir:Dot(n)if dir.Magnitude>.05 and not workspace:Blockcast(CFrame.new(at),Vector3.new(1.8,3.4,1.8),dir.Unit*(way+.3),rp)then dir=dir.Unit else way=0 end else way=0 end end at+=dir*way end
local f=r:FindFirstChildOfClass("AlignOrientation")local look=f and f.Enabled and f.CFrame.LookVector or d.Magnitude>.2 and d.Unit or r.CFrame.LookVector
m:PivotTo(CFrame.lookAt(at,at+Vector3.new(look.X,0,look.Z)))end end end
end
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
