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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpd)7-0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8se6|6)pe!Ft;I24rFwEc>;~JnZ$nqeqIZ}TqZw{t!%@MsZzshh{BWp&)O&cxH+Blqi@Pr@AzHb!p&m-_1iO|a4Txn@1BGmgSk}$)DVBQPk0ptPe0rEYWI(2SYFGej5XV+HxAW%M>7*N1S2M!_|2nfjl^5N0J5i)`zlHr<0aO4drt)K03F$c|nP#D`r9!}FyC+$!OVvIn61}eOUpw><{?TnvA?c-;U!L;g5`oFhPmppCqjNrvUeA$R^$%J8_Upyx2!WWKZ!;yd>0_3{RlyDvQHuzd2fC0nbiP}{Ib(v}f6m3-W&pBhuY%<XbKDSXKDJsQq$+cp%=okGm-g6Y!#>RC<Q`|&+dV#8|s_HC*>Ah1U`_}m#I3sFG@yDB5PRoN*(7=<n{>zYf-uaDf?9Z}&_*Z_0t4&1rZ@4<6rJIPW#STIFFR-firK>jS><Wbz+yx2{T9}x=dZDb{hEoZ9ajiKdt+qO(w-S|+)bs429Lga~A*HIz0@JEfL4ny6q4wXB)itXrJkTq&)Mifr<9=5hOP^udn8J$xKM1&JfU`?ft)*NesYzF}_1=b?jRxBJmvTJ*eyujn$a!zew;|5Qg&TE+zzPco(~b0o4h<q5wYzztX5?Afyk2R~rZYKvx)za0Boc{UK%fl5$XhX>PJ`;V8F3#K4s3k`boY=Di4=e-Q!}=k0|`=Z(TLP8n(k;g5mJx15!KByX}#s+!qWM)KnQ=v+U@WmiMY(*Byp9h>va48PzckJK0cXS+b>vP!NEJJ5Xq25JfG@=uC~103RE<-0)UVaLcX!9hd~Heqch4IPMwZP^EB0)z=fw`lLC8R4b)grb4mftiOV4FaaTetWj2MKrcS!>MXE^6Ws=9#Mi#WTj&2>?y3ZW<GBW3*(Torgi5?5bjcgpt6dH~2eB3&nL`V_3URQ`g-Fl-ICw2^brPxDh{l7%Ejw=A(X87KxO?z7Tm=-nvKA~7aPq1Pin@0QY*9wJpg6@W(>#dF1Y|w>uXFQO-*V5YltXA7u2BTXv;KGZ)*w&|gz4qyZLJ22QXyFXRkidG0613sp*jm?`tA4)^PL_rcf_n2TJy|Tz97HsL<ZC_XwKh|;jHbegjTbMYMcsI<qRQ0NkWHa&h&wud1^zdj8NAWT81*kxLgGFd%H{0B-M<s#+M9dmY^hZIN`ED@JXd<kP5)!FO{RA7ngkX~s8ZPMB(L27rG1AW79{)N&@#<ArOTN_1U6%i8<|9TG_$%M=$;5SAjUwSGZw%>(Lq+_$w1nW%`)l3!Ovyo<?$VqiLgo>Y<r4Ylv6~65Q%`9h7K9IL`FF($YYhln7vFR9OaA4RpMj`FUON*l@+4}UCte~sMahLmsbijVW|UP2!H<;<t`MhPS@_)Mh0y}o29bB?McXjv965G&KfKoxq%^fEQm!VD|Q5d#ZYT9jok$`NrI=*3A}8jTrxI`Zz(%z2S{mkEGu0t-Ez^<rpvrWd$h4MRtCC^Hr*}#aigKFa>2-Xto+i2@b2Z#(&#d_a$pbI@gB27rMtLE^ur5cr8m~xwtNiAW8w)z2>3RVNvHtM<0>S*mG+KuQKzFBS^1TfI#)h8XWm+GZJE8N>#kpjl5=ywBoqpHk2JZZZ=amEQ$>=Yn#}xX>7Ca3(`{y{^cnkW3F=j&lFozMM#2dj_*QiQQ$7x{<7<OEIT{NvtuR+7fVWsJok~mgon7~n9h7g)9zC;s(y-Gc-ocH*JKZ_Q`fw7C`y3hV0DzGK121x~c#a~5X%zBD#c*+f1TLU}QFR>`Sb;)<6E9<g2dDvF3ci4g${zqON@NlbCmU+BL2*qRV0~k5G#aHBL0FNbk@B({6mKs1;NT&|`sa@h8IhM=zcYuJjC^?X$cIUZmt+$m3T9Dtk|tF0Di@6bEiL^X1PO~mmyc{hlr4^mM+Xlj1Z3oFqNM46f0x(&^~}4<{<TzU+DnTmofPAiS#3Gz{eQ1fWdzc7*8X=N>+jgU|KAV#;n7sP^QjgwY4{E|lE&mFCfL2#2fJUN{W~W{sd;N>6!*P9E1gwRTRnsGZ^RzYt@fpZ(SGSl6E{}HUOpd9&Pn^Pb#)laSuMTMVid!y8JmQA+S2%#l6&Hdd$5;R(wj|hEvt<w^$BZVOh+n7shqgq*2dNCd(D`XV0rDd)W(+8Vy>T9^-Etm*2?KLt4nNgpJu$S&D)jB$Abrs)7M;TsnO3QTFSRiw#;f3p*kMZ2_o_yAWlBW4BJ94bT{6N+-pvERau@vg~UD7jgyg5l|qo-(-?6bEQ4Ujg4Tm@%O*S?Pmeft4a%UGx2-`FbJ05$HTAgMaUHjLo?YQ+9uhm7eqk4s*JmcFct)DHZY>7k^}kRWUKi$Fr`QMVvaWv^f|1`415Ylgd7oIFt~F~K0TdL@QW;^uCwx|o%virG6B2mA_O;l@l$q7IvWOle@WP4_`V*QqqP#(2JL1#6;haC#NhB{dh8b2OVXiDzDH$w0*l;XJ+h&vWU+0`xbStjzKgIagtg75OOr0ZVztv(5WgP3q5c&13g;kAi?=uQ=?ww@r04U}A5>jOwrd%ooZUK{0sN{A!x+8+1AOM3v02mx75lQ3$c}OPk;s=!D%aO;A1hfb#2}CdmK?)*ckU?NT1PA~GAOHY|sICWfJ~h|4k_GVG8k?FLu5@xClWEOaotONVK-gsV92Yw`p+5<vV4K*+YSp#Qces!#SN6054(~f&7+?$ho}QYAD^@T*uWs@wriz{I+7MR;dego8=ErLoEKonG`+OobWjea&!er5c{}%L^H(aWJ=ewop@IX^Tcb!-)Yf9ib0Zmg^&_bev|MV9pRA^mO+#W-#GgL`hprUBe@*qXV5EWTSx}=WHi)Ax24kYRDR7UGruzS>p^0bq_QyO=vO*usW*;=uLdUU$;A5s=r$@|;d`o@Tk@P`wPKR;^cxLlyAhAHM9LFnx$r7!HF6Yixnxsi!Sc|bns(Lqt$Up^{#2@Pgt5QLCj*=K|;TnJKf8^Pakuyl+zqy`}7@H@!tg=&8de8zFh#yVfi9%6F(e0gqj5Gm=B7vt~WjKHTNJ@W!L1%SzY`DEvier;xv2v&Tc;TJ*HzDneGT|J<lW_ikwtB|=R?U>2MN`pI518xJv^go3Bw+dR32(~3Z8@k1`M7lQbDWwc6xGk-4R!H<vb9L3~c}5eV|8>=%^$W$sRV^{SOG?k<g5^s9@DSYUkVmAk02E#M*>Sae#QzZ+77%}qY+;r<vxHW0+bO)E46cLU|D7D6pTne)g;f%m8*9CEV30PArAfu*?I%Z*oR_d^mV<aHl`QQr3VHdpgf?i+o0~Va>uMm~tWP~F;Ubcbo0EU5uVnpNxsqPD`Q~!!2J(dcO8XT4VRgQ!Rtk$8hF(}%3RH*7F9A4Kw>wE4wJu*HP^FfR=&?>M?0o;qctO~87uo28%!T%IxsWwJjod}Y-La*D{STQKoEK7pE8xXm|3*d<Mw2I37AAa=N9`pg9-77hrux390zOS9z%Qi|lUWccMDx>C{ZHngf_LD~Y^Vw9Km*%TS4z8Mxcn7<4xy0Q(Rzz+5C5_F_;R#FPi8qx+9=4S`j7*?xsd~0GLes*wy7SVJos`HFa!<7y&8<XmcTk-%h_Xj6pA&G{D_F^8e-GAt8MawQ*todh<VRukUzx)3y2+J-X3lkbs_ZU3xXYf^FF*;JWeuY=ciWnwumqD!J`Pq9D}$&s*lXoFJ`Vna!hP1Ef3jAI=8aS(-gaXeEp5u;i}iv%UXioRBQ~%rwLo#D4EwP2#oZdBXiam0b6Myz(t^@dvq_^p%gnKoRwYNnt#x>;{fE~ai4eHx<sv9TdlqFO3i*_?qqBG!I8JBy7QQ}7eHUBf-&`8Am8#h?B~h8pf&Q8Uz8n0H-&}7F(rU>-K_=xo_naxxa@ny{UNgO>b!M3caqmQ3)V%(e7utBw@Gt#eE=x*W6LW@LyiND@aK5ulo0~q%xTpC<mM||xkS;0E5t!JN9$})u!$nKztcq1<mOY|DMt<Tires|Y<Gc<WL3Y>ljp5u^-y6UGmHcEX<;qF27EN5`1|pe-vk~-N&aRP&3PPtWf=Fjg8VnB*W>IH`>xs{v36p}bVnex#1s1*Xswi6+GDm{zX0o4G${wPHNCRiOfk_%3xT#K2ZPHhiEr~*oGM0qAi$^1dVGmHN0ESc(2w_j`mrt66MKR~!7`KwSHxD^Xc7s*IRJm=p95jL&tm&f$dq9jVhaTN?f+V|9Pj2tdmr1iiMBsBc*IbhFu&xVXsdd%Rdbk*=H@9Bp+G@5kOE-(w8gWY^MHJTE}jr3Mi0^DsNWZgey-k8+h6I3CwgE?xtIBk8+zf{B-+)t8ANlAvL+u62@V{~fh~2>3O@LAVS@i*Q;%LGmd+I9(kirTYGTB__h;~7C+)40vM7y|Ru=fT@J)Jiv)tnXPj<JZWzo9UrObE=Vit)ph;DWw7f3VgxC20)f3;!^p>y8}k6!PVKPpo#v>^%Ci5d?_EU$q?A+Vq@(AJdNd!WMXTkktcD0x$i)A9L{`~~h=PN{z$Y`&F3Y{t}5g$!B{vwq7T)^qR<lw`Hbmw_!F&|?n9DAC`jTN^AUgBXfyVh-A-B6im(-1SE6d}>yI?Rksoa*J~5f03V3RD2KlJVMBv<6WEbzrR+N24*(6A!`jMHBRUCP-~&y2tn0(=MPEu&E~mW**g|34tHQ0$U%=s=f4mWg)T^9>_Bh_I>Y<z`Jx^E!bYuYMWaO-0A>OVp!(R8@*R_;hjr_bX!nl9$hVGhowi3R0t@V%fS<{X7y`6c_UlEAJlafR3&9X#XmFv7T6ci|@z`uO@?Ij{U{y{<2cib)b`%LZ>;B|P${BwSdekRm+y)nYVd%jy!0t@|dXj`<7}iF`B;d+~hzcerBxD{eV*8ezWe27nho)owN&lP`Eg0;>bLWd0kThDYZhLSN*3-$Jw>P5`-~_WoJmdbTboFqa$39MkCS8XPxA&ELeUrNY%XZZ&Zqd_6#}2N;O~t)S2BN#L{*>cjPRt{u4rXjy+uL<35{Qj)kR5HOfmsr)ik@N=ddj{0c+`ob7^E>yc-&_HUz?IN578F+!@B*kz{&xZLgZ&pi%*JBGij7?-rE<%245{bztkR!ZL^a|5i5Zs=GWb5`Ia2dB7ePq#D#lyLhVTKxJpc;s^HSjEEk130IZ)9w^s?;@7PPz&Mo8q2zSE@Q~3&Hu9GUb;0CVKc`F04KS#$KmcP#fix?2l>_KrJq<y$``2)LHjex-c&MO3^ImT-;7fJA}4;1g4gR*y&BdW=Q7x|sSw2R<5iR~kFNEDrxN$^D3gH_Py-}sQO#87lD)&w6&%)xqdZKwUiTrrvrRlV@@t@~CZg;CWojO?HNtlf;Wmpx{gsgyWRET>PpC_nHdKx5l<)0Y}axO;hD`9gi-xEvm>&e6jseT!ohcaWWCRX3SrtjW%_ww429*2jQDNKvjO{pm54>njFP|2v~ZtnX%aK^JpWJXmqg>{wFB71V?x$13yK%5|S(A?6cA4MNlunkE~J0Qr5qW}p%gC-4Ux2+NYe*!qlV*4eT&wBHCP+Cb~_txAWu%R6Bvri1LW4_T5BX{s}W?oZ?OHHGB(WmrRwIg$P}qI*J}=!cxqXDUa=2mrf^IF|s|NyEMB6uAGyW=^VhbmH*`MFSjDKBCb!<8^3&Yn6WwJXMj_;W>ON`Urv*CB<Ev+F3bf=8T6CJ7oY!2%cvmGeE&CXc+*E;tOw&dj7m0BaL|Apu7Mi1Q=0-XKe6*KS%|Cjk?i<TIDNRnb*LFSa6hnWuK5PxK~L59Vn2Bnj|o<#EUMAm=}PFxQyaU#$o6n$T0vjH7I;v1(pV7^_e-_h>+>4-nrC@RnI-tOls8c%s52;E`S9gSzzf=+BT`JsPm&Zj0RLe`z$FI_MX=3G>oq*ouyGZHOuKZWdD%kwpT)ArCU7?t-r@f%qJcb@?JAd-28{m6N^8`p>FV~Q$Ts9h~sSg*4h+?fGMa$`14`$Utz?<F|`0{lWAzIPQU4251OWV*i7SO`gB!0QZsZS_lfAIZH9@E@25JzRw>ZdX}c~YsW7=nQ|ATpSl0FUjFuNqx+=gbr~e{B`}4S1VWn1X41m0JP|{P3me0u%GQ_P9@MPd=%<w+&3J;NJ#S%2;VFc)wNet_Rok#-bbl}IZ&g*9Mtv-_axao0{lm2}jDQK2xu}dbuI%Xug+e;iMwm{A<e=#A;yk#C36kRldQY#!6K(0Cy5;=J>SnLcD;PeCo=+yb`;WG(hqz4<lOl+Q!s!aG^*ST(q1OwX6Q<_(^Tzcg9b+QvvUY=JAiDlPtfa4LU7L|xugm~$XGw2_P*fx(?D#?3zjOZ`98DRk7fbE`Daw(vxsHf%t`;}`@1gSVb4~`1+o@{}uQ{}@4!~4-Rmt+N3cC~c2I-irkfbR4h!&DVWC_%@!h?}La3R~@!xub4@!?I}r0|lxHg-(NST=~2Rrie?r#9xVZu-y7+ssP^Q%|VB(BT6LEv8}^h%ZA!6>ZS}3r`8Fs2P9yG!1H|eXv_8+s7<RWhtBvLWwsg*F6E5DXql#WowDyf8YL&s)pGy5*1=#|DbY%1IBPw7FEqzl!dgs=L37e$1*%~jnB4_(WRIvqm~&q?1`e8{iKo*j6XBz&bfFSJJAC}8`P)UYo?QnQti^83P)uD>K;RlG1^kJ=!}`;Xc+*V+k;=~ib{5zp{0$m8JnSREDpj*;O7-HUbzB#1Vqi>Bw9n2#r7DSkz^UCgz5oKq=E2~&L)%Byh{$yN!DB+faYmdP8_kmR<WQ-LtJcQ5A#G^!ji>%qO43ve)6tyA<;Vyk`(1AQ%ozu4EhqsILovrwd+s6It!qg<L(L!sjdV4=mTlVbdk+adsM~il>Dc3dBOwN)mUMkjN#5^bNi-XpLyo4-6}hmn^5E&HaYZ+8Ap<Qf10r*OjH;HcSfu)B(mdT1XqKClm_<C(gg`-9ol}8qTySS2x!0Rsb=iDaBUIe%UQ2`5<Xf=RH+*NInn^m=s$9a?wez(~H+@&+P<_@cqVqEY%2OhG(4`UG;siAdCX|d3=20v_z&_N{47k))#zO<<4$UXi^9?!T;eUXb#7;2FsvMEo`iUiNW_-SelvC3NmPj<gXWpMaHuSpj4f=TMyf9ti0q}i`BgT}{Sh2Pbz+wQ?3Nw-HzdFEIQDuwLQEBEf3h-Ozh6v9tC0%-Zb^$(3={^(fZEEYDBO<z$THcnzCcoA55=uw>CI@Q*g3D6G7yya6<$9yKj|9@1lWjETr4xcVWTj5RIv0$KCZA>|ZlAh$z2x0ML*7VN67q+wLm5xz%C2q;>q3Up6oMfZj8#Zfa@W{kpvODLt~lL98_WGw=k3QsIow$-XVBU56HYEPybBluYPZ@Lv>4zwX0MSHk9PzoDbnV)wSDrHT}h)y=(sd+c9E(9jG^LEUZZ^jk}ltwf@o01l^9c(3Ug}S#|vspVi*9Vb+w_sVgK5~ky58Bj~)l`v<W_N=t}TfR?D5hiDboGZ3ijoCnFajMCWbYM&`%@;qw|R$T(Raav9T+bJhc7Opq8pdP!#(lsXNdu)G9VHV;w#x^uBPL!vW87NzHgYc}S)_b19pc~gSy?JW9ji-L$;hPmjVL%$g~r_J4%ZZy|j4NN_!pKc}d$(e!7R9I4ry1*N^IHd#2^;s6h@-c{Pvx&=35S#AW!v16pZ2!=74aYD3^e`j$+v9ZJ-Nl4a%mEBo|DTuT3l$f!_vpa2U;L_Yb`7wWz~J47w+@!FN&x>~8V~k$4ENM=5NAqKX|oD%g;2gFzYS>AUU228L~{;*8{Dy6COpVfN`v~lyLG4;4Q~P;X#Y$!@O&RT8KvC8=BIFJIzsp=>j?Mh))`+-3D!FW^vS7Wu&2UX5hSZd&I)Ci0%u<tk%4WcnjZqafa;e*HN^-9WGM!2+C$wJuS4vW*1=yMHU0in*7wsncQHW{WBfq1&mjMU4O9jDWvFs0Fz9KVN|<J2NwGiyP^4r;CpTowl2@_4Ae?)sYC&{{3pUNxNTU8t5KI&~q!ansb_m-9%0!L-HZ^pSg*YL)wul95U*5trDMy5y`ejg!33nwAhzM0xh*|i&M-6!P_glkeykbMclgbf*95;>}k(@0vPtA4N&=)|{{eV}POyU@IVe5Em<5mz`sWOWgr83)IKoEqT97QiE1i;7HH>49OORmIb`xfW?HVOPbFHM~Xe|4Rm-<k!?<lliQx%Sw??FynA-r74=3y*I*)b_ABE+;ESILVPXrA3hMs3$1>zGDtu*9+6p+1nYyiIlD13`u1e2_b6fzeS#}j7Y?`c?o8={Gz^Z5@#f4wFo|Ej=NF;H)}x2ga?9Au}qL&r&*=cr~@+B5NY@?P`ijeORhMZ3`=@@E@n-;Yxz}%{?k0-2$7H}rfok=N|Qk!DiS9r5iBncZHW^&tl}Qn-17-?VDiHcB4rML!{V|(b04%WI33&tb5I$nOaB@QV!`sWVf@ARX7*YxNNAWPYKn1|@dW3AAN%*~w}{^2hsQ6DIfZ$cAQ?urv|bMYqVN@5_biy6?R03$zo_HnxhjuK_+AdC!VqFDXny1OPFj#g&G4Dq1z9Wy*|VX?Wit9xxKk0r{s6(j;7C}hHHNWI5)=V=5(Vu9TqpH303lBz4yGHfmT=fXSd<dh9zjJCOCoQ7AcSnGQ<IiGf3s{(t!gZX0~I#+c6c$Gw^-)3l-YKVn~o4Ny;nw40)!oRZlRCJqLmhjkmu<Z@HwAuKK$vnK-KLDDr9|HIlSOOr65jH_1%_4<yQ#fqe#bK<$;;s`JgaYNC&uRQ$K?-@kC&TZocU?;Y<bMYKO`UHzwFAPhHdM@!*|%)2r~NXX3rN!S4=#3w<(fvBMWMg{ofV2F7ZlbB+ETgni9h(${K`2EuI(gp{yZ(Wun56M*ivJd756Fg$7l;8KKYJ7_5fm>shL*ze(_sY(-XHN*0IfXGM;ygKW&$PU~M7MSIb=%8=FfdYC3Vhr<FOU>aTfU#8*C-~PrR@vva6_$5rz*>Rm1X*mF{p{)fQ@4EGtt8(#O11EJH!+ms@>v5`h@s{FV-5&H(RCYr-`20AksQ-!Wef7qNA6Wz8wQanC?Jg%Jx>*=Jklkz3vx9|B0R+l$}HWrCXt@BmWLaQSmT0<*+BTw$!mDmaaAgdj<aNG&L7NR3TNqP<_ea!De6F$6h=jRC1L2K>%?Cbi|HKRI2QwU2Yr@w5CuBSGh%GQ*blj_eSI<7A~w1bZm(DPCQqqyh4nbWij4K9T6*eY>>Vr>76l!i{ZB|DRRo51KB@>8gF04@qQ0>}ZnUw&OR$D#kR+ato3>v8-%Kq>32%$=ma&m2vwC;J-TAs>cLQB|lFPGvm>*D!%d_`<z;#)C=lXI&)W=3sp`o_oDl%R13}!oB=L1UKqsYtsz(s4scWzsXkw0YU#0Y1-pZa5JCjC#g2<12{G4Y3X0}w}B?<CPd8Mz@K>GR~@QoCOA?@s;wc5w={i$d4&Mi>?w6TF4bBQ1j9^Q@yzB4F9dfD=V;#(kQmFk?nv!5G$+#kR4ME{uo^EFsuWyAw@AkI7hM9|1#gq(SpGMx_9>9XJvu1<(k9Z<q8+%~n+)zmhC-3Q?@^4gb&Ma)lAOzW9GIs=v(8@wI{}Bh`asaI_-asGnW)49+t1Hx2^feaK6yoI53+za;d)GW}MTu~u4A#l1Ur+1Uvw!DwO#O()3gl=)Z<BV{$*AA%YolUE`dfLF{Rj4(YBq%71dyx9lQ6B%H_@5??*{Yo-oA@i^yQ;4s!M?(vXw3I4?vmu^uTDXg<18+O{-!COx+!}TihUyp`N%&d`)8NX~%O@+0gjv~|d9@$|_ig{=Q(;%8A$1nFhd26zSzg%;l>J-$BR;zDnS$8$bfiJcV^l4tx+xWOOZ&T}Vj3@O;(d$%`^m1f(}dd)Ao3K}g$TZEbYNq%qBm+T%zUiBV>4f7KXNYh!Z*Glmne}O0__6wK*k-s5g&|xW`KgSEIkqwH)J^uNuw}Ib)bsoI?Y9_Olb*S*X%5u)KsJX0!`ie2vMg8vdb7}?<jn%zc$i;tN|SMZ!DS)lUJN{zT);GM~EX(f)bq-pFKU51FQ8qXJEowKs>7D#A3H40GyM*l{#8for4?ck%e*VlBYqdH4Et#f1@Nsdr*JT9$uQXOQk>Cpp%IkrFheSI4<HJH2eqnl}FqO#$5RkP%SUKvW9?<OW-Ri-DU!RN0kB>v5u$v`@&5YLyY*bGGd-YpaUm|f=wW`@t#TW-JxZq;3_8Y#!^zOp`^ph39`}I?Au5%n^w|uMY@(Vzu8n+38H1tBB6jp1`5N8$6$xCB>G9RvnvN1yc?H}jH8DokH{p&p8*)R4ONlNh8I3hlGoDU3C$}J(p0rzp~kob336wF!uo|dmDMP2uERcjjNv~BVw(utF9rTR<P@M55q*-=LxKl*J;rB^^3f;j>uEUlpCNkKqusG5l<EeHirK-OUW)&0vM|d%fkoyP(i6~R7(Fi)xM(y)sF=)lYMP%1a*Twi3kiRmux@wW%G=X~Zl#FKMKg;$f5}#ta07wuoQZAr47KlT!$cEwV7^vbP>++FB*p*f(jf6{11D@wmq>p8+HJo9NZciD5#lZ-wsJG>@@I`PaTol_SLo)1*fBWP#}{mlf{ipvg35b4$2HBMl3BL1XIaA?MSm6-%uF)8%$G0~c@i}4xKF^Bp4K$NSXT>R?y``DAJXFuN1G=0Bl3?~HZt_;{;T`LC)$;b`pWW__qo5T%c7hG(*3F#%+v!$y3nkE1*2Lg)M{H9$5mU5H?uD?kH4at98`i}(~7Nva<H+cApF}yxj`YmFrG|7Sf;u`FU;JPWK}%E_~8E?g$_7#-wXDP{AdI`N0;1FDR(f<oUOfhG_JH{B}8(DzFq>=vG0Y`S{l3SX3m%`J!(K^oEvr`ff6C6A=V4@(F$I|*lh&-ZMvNtj0N-UEu+|qD_ni`WVK{)3~*uz6c#;To=W)je-8y(;L~7YJD#K@X0u2gxEdD^GjOko;*Ue0H-OOVhYQ{}y(m<w+_S~IT{`T)%0xKN{w8|d%Xi69OpTIElKY%p!ay5F5()6U^nfkij|KP29-ppX(Q;mPIx2S$QfdJ<79$*9*Ai81eW*t0EYMb?jDJDU{?;OddbVB))TK*idRYNi0vMiO(Ug1VlIYB`k`MTw*2NltX(!e_A9pgc%6lbu+>wm>VA3U*O<skRSqfL1B~!)?4hQP~W-I`tG<0a|dM;a30lDY}bga^W{p5w74iYVPvuy_Si_&Zn-O>b+<z;j@x+@7*m%TnEck#Ie)c;U(<9lX@F&nusz`yBXPzzXwvf%MQY;tAgJ^lGq{Jf86G*4h4pABVnYJ)l;;Y(Bv*xT(R)JC{zmN74Ju8H1>BOK?(dOncG?IhA<G9r7hQp#Z6N!07u_rn>IUbpN9OgE)*5NMMWH4>|m9YFFHA6^)SQZwlKV!{ka2ZGHxgVB-%u<@N6I$w3el9Zef#|g=zG_qKU!B=Cm`2Hgqo?m)a2=bWj%HnB8k${_E2;}&_9`~dWN}??unDcqxtXB@;_7`0_z&>N^B{ck|N-rtWp&L92fZU;2iwW41$f;i!T!ND;i|4#aVo)copV*X`V8u<u=Nx4?uGH)BFyO3%3XaTYK*<k$Ee@MKJSZPk{s}m$nR=cwtpi#}&mV2KMpB>A3umB0Rt1QvE3~!Jo9dNfbzlNyas*_SF_#dt0hn?>YqFKVFP;t?@}c>LrBq0OCudgGbkC5WFe@DFW9m^2cvC)7E?X`nyu~;_E!sL1;~FVd9QqK$RGnhYvZsY$LKIY$v8%`>xGDkE_W&7&1w5bk=iaFj^s+xq*v6muCO(OphZ`p)%<3v@eCP0!AYde?H&vQA)tEU|V>29CSu4xPEM8Q2>3Mz;dj&FCO4`-TFg=ZG=*Rtm?})Wa;Sn~=0#82+u@8h$XH3ea+KRyI2`n`wL*-WmLNh#b90b}$Efw?2soDxDF)myMV8`03!T2OQi*cV<1L;?+wgz{J2z;R5w*i(Fd9$>^F>_9CgRv3RK4o0!za^xF{kPXxQ_xB;mVnnlRVN9o?Hl?|uLf&*b_3^nTuU861a?l$JHK-o{>Cx@YQ;*}ERq&?fGfw$#S|4GeVRHRrS5}}V~uun`V<Jk7!+(Pxcy~|;OW6`jFV-&9RM0V*eY|$kT%#n4<ESroWrw$V~XsibaROujj;vTr};<#0)In*;tlff894}Ks%&_cZhzSyQ|+h{*3o<ls9~UecgyaP176WSVx&VSVVI~k{`7>X6Q%r-_TelUtpH2Qk+iyqqln*WHYTSb6A1^v7p2lX4Mjnzh==LMgJoMSOUMi)U4IoP9*P)&UDKMyXKZ?MQY|Wdr6fshE{<upy=Fa3^Ke>Nw5IPxg)Gp55U?Xt&Qg@XzZ5PT%6++ko^B%B#)5~tyx}|-kw2XSQI;|^20xB``)2I)+PT8v5L3kYZp(8>4>En0GHgU921jh8+YKHbwng!4y(yy6v7$n4h}bhzUBo-GBP(H%1Fyr)wlt3$kCDemoo+HF<)R8-yurc%|8u{Tc3k<Kj=kQ^QV!h@R~b2MD2HP+<?C)5mIvWbnLlopDs;_4TH?j$F_S{;NbNlscj18Yv8AD30$<JxA}q;+{hh+D6^p(hf5dGd!ft^#-)wTkTp<8<@}@=e5dV=LcEt2`rdEskZi6ueurr&#Sk`4lcl%ZOpHkVGg%RO^3x^J7Rw|SKv`skD5C?$zg2EFKh-#R{U&uwdhJvrWkPVtADU!87p^WbRAVzdnD<*0zuS^{lHI%XPp;4%5^n^S|O-t{NI9{|K;49+T6IH$Y;xdnKV8{h=I+)xlWu9Pt6oVq=8||4i^#VRDhJ*-}%Qv=P?{;H{)|jq7OL5Z6mt<0h@01IntqV=mtgv0_8r*Pu6d~CR?9hpO7#H(GmhQ4OL=#2Epy#%@a5wA=1GofW94%Z-#N8b7bP)nW)~KAsXbX2KHCiRmQ2*df_d{Se2>Vi!IGl(9=p6l*kreI+UcuZIij*kLEbB2EL02ym9=wb{qKMOF$(s(qm<?kKqP7mOq0L0pWTLJ^Zn-^D(c>HXHdiS|qpsaVGD3RB)`vfAB(uETFO+thIEU6uuvzQ-mgg<b0Bv2{4ageFyJ6djlFp5`$wTvK<vk*0^S{`aKp~noEZyR}NP<-{SJe{G<D3~6;PuC-g=8De3>z{`yoBnaU5rJno))_Vk29u2l7hZ*J^>2c9Jaz_Co#sO2rdK!T5(?xHDH5Cl7U<q1^M0C;A{Y`UA~Z;y+-?DD+6k|=E|twghKVR)077(Gbj<ra5Nxu-el66IJby&07gOp`?FpTLp$Vz9A3zXH^V9ItxfX5ypJ+XX3Bmw5M0aOR!*Q9El)I*oG*<V;-|Wk{<3h<8;_1GuB3gAT16ojx3$87U2j7(xhDXR7PH){Ww}T6Jm?G*@xs~7=MSaxPF6|Vc!T{U#85kqdr1iI$|~w>g9^;gar<7Bm${9@lIK66-!J<d!scaa)-$O*$>^|EnqDXX`E<M=mgAgmUR_OW*~aUIvf+unkQMgw+R1(K@zOqA9&t<(qYfS+iGi#tbRQ9H{S?kw8T(kck_G!mlN3jBxvh8PEq;jE;z5)Ze2Zc~Bur=w1L?2}<}ud+ksNm4?g$2UH1HA#bwf3F<s48W;!ip!7#}OtvB)o0S7DJ7CQwOX1U-a>QO_wHH8$EAotF5C6|^m{lBC%fhT^FwkZp?0O{$aLL4!B-DY=Mf9y&6hCOxjWvfV};2X8G&c|`3wT_+aU#B1LaqH@e?C760l!U9=3lYo8GzOo3yx*>eLwjOP^^AcM~Y?~9RL`#MW%W<l#al6=|gdG0z14`Q0VQ+cCFL!?}ba~<w+`lkE>~JMhlI0k^7fv#O*OL4*%sb=CQIZ+4K88qjb`=&L*fEd@1XXwsVXW2AVeBx4%HfBD6w}7A=TtGUnCU`LHqMN9Btye?Tv}-x6eaD-eUNiLfI%n2whi-R;p3DqW&oF(lzFtt@3=8v=Kw9&xW~D-sZHwgj_R~AI(KC?cX?>pw=i?K9w%u7UTJB1E<kuPk}4|!n90)U<dIFX=npNNg!MFT0cDJNfbazp<%6-Uq#c{tIE)ycUhm6ZC$q2^Lu3@=ZhhRjNB_W7_0<%7;}O;Y(1|xZf94EwX7j({;3N!Za)pt1OrDg(v*#DbMnX!`KO)#{R&zXo*o`M6?ZOgN?lAS<+SF;CfOvTv<%(<z5U5C|>N(`ZtL7?^12b%rFIkK!A??TsPfZ5*HWwm*Y$Gkh-XcV^MQ=^dtT+nf#St-HH#^F`@TWwLuL>M!)a~SqOoMHf>K$Beh$YjIMWRL|je+*rCy>vOl+XeGp`nV-zNt_&6YwVPyL41xC|j#N))Xwm4=zqw8mxR6y}LiDZAX!^r)R=8XIP=0zRY=P5y&ih(O?-4p^b`GupqbZWY<AWI*um<ntBPuYv+cZPv659K=PwdMYV6T$$QZuHqc>Jmp|?;0Zud^LeLIn?Jc&5k2?B~hB3=fP6(2t;MWdw+3czNBh?Rn<n5eJ1s(%-C@o$u3(<q{rf{Vr!S*o0==2OxVu%EflKofF8&fBtLr1+G0mD~!SXKTOT(JdG5@BY0ig{7;`D-)z-;<0l(ycR#5jvPnOhgmUNkUdCE?A8BD&RFXB%|^#jY(4?P}%F~uqe12JM1$PGxR1A{XK5u8hAP~9wDYe2#iO-6y`IhGjJjCLwT?d$fZ(dYJy6=BT|&YnnhcuHC{B`M!yvLo65RsEx-_F6c+WKbzmfq`q)2>($kf)9lvRWGKLDlWg@}F(*!XS<Npo_z%P)e3;IR^&cOg9#7YLOVB$m^hZ0h)MRQ6tAdqY@)frLW_`#rJn~qO)tRgT^>2T{`d@sq58p9Hvd7o}!FwXFy>~_`>`sn_Ry?F-l(I_4lJaCkgcv$Ww@T2Uvuaq*XI6zN;<&ij`-k4h&Y9o>+%?<&hb=dJJm=u1j5d*E8;jT-+bf%UCX|!WBbZ24(Wn1P66{<}AZ4i!`^T-REZ0&<|Q9t@PqX!5pvTxBc?&jMbe0TM5rxhN4*%Ul+V}SylQqIUiRr6vbmswR_{Dr1DIiEVVKEo?Q$?}i%G-u!2JV22L*o=Jbx;jFBP(K2IX|4kEH}odZ;t$&O?{r{}?uSGG;CPUhiHmWZM6{Gen6(QR=<Y;x&u9}QAIdfyf!0CImmt_fSl-<kkzIN|P>L%Q(`>@@7srS$o_UK!s55Hx_^QCyywPGMsv~*7nDt>fZTt$8?>ued1Vkl)E2$Hbn`G#8q+&2!4hD6-Yy8?EYw**UMr?^QY%jX+nt|H!fo7V&bHw~iIKes}oII4$9vy7l8B}sT{!R#27hs8yjAtddP#N%a<c0B!IhOtNS)d2h1m>vk-tSjw({SZk*&@&sHVW`&Y7Ip_9bO@^r;G|`TJWh3jtWs+(*9EJHed}`tb8oHA(OEOn8_`uRZvbn_E>Hv9dY}Aj^7VyXfxH-RN1r#Yo^8H%riwF^h!1p#$GuhR&g*9@f$Y~7q-wU*(hz7w{_6EGn9WDqCv2Nn+AsD#tx8E!z|m6`pihK$?v*E119O{9LP$@n5~j(<(mtR5tv2CGB`fnb!?R6mnkDE^9*A&7KbiomCr}lu~PX$X1C%jNI5aAvT@k48e(UP=rGbdg~!@f<Nvxpjwy<7UTIrb;Q@I}Xmnh}j~FO?an+z??ip@^;L>ASz*N}H;Ma%QOTChKyeQ})npx7F;=EqEfkWXYC3OW~h;M|Nb-8>dTBOGE!=qRYo?Ym5C%tAH%tBMH(Z?}goA#Y%-6g4H&GT73#p2(UFZTS&JF$WTh)zUsDz8wwaDVfy6a&F%1w`Q^PaH6J)~-ih7ks8a1mNF!4HVf#yB`EyaWSk6d9c<fqnE;3e6}8iiQ<ow02yfGxDllwwnC+ubII)PHw;tdHs^NK#sjwz^g>Kk>zFoEDv>2n!8)84Y=gl>U8mgdB`#u(m?_q6-MNVN92p2T<^0&h3=`1m(a|(5@{V^A3es+TiB)om)&h1IAl6U)NrYkuV4#qYpFv~_z29qB9<^T&4u1)=S55eAomCDIAsjm=>=POJ;LuQY&xkg_!p!zg5Do5`U;NS#Upu4T%c$)T6}@p-$Qy5Ez@i#;2q&b`b!2?J`vV%tbPG9Y<?RO}Q!Te|QKqgNe~z?`I~+s9c=~qAcLu^Wp!_E%Z6qP2WvwJp${j1rrGe0Ch-K8vm1iVi2eMR^trPUYQ4>`?eZ7!iX0Y|-W`rgNI16ui2-X^S=WTE=jSI0VM-sut4$^vVMsv@n5pfokGbL70l*9jjnd>;>OwQ6v>W{Gq98P|Q2|@B<2OZlFJa`o2kvkjOV(kYu(Am|um{}OL5c-MpRY*{9AoegE14G^vYb~4Ds6h-|DO=!oe^6vm4i|LvQtP?29}z04XVy=-!GchH60geD_zZVr7%6<{SGsArkG1Abvp0iIzkEw|CTQ)g2jlQK1suVoX*zDD!olQ}a@8H4GjnI|klfI3tYj0D`~VbN8-U+;1ShCcQD@l>lTH;cLUO>sp*&8c>w{^2t<*kvRcN6TyJ&EDXhlp6Pn`K_ii?YVJd^}4K_{AZ!-piQxA|eOFF!jz2gob-^+FK>TM?T(5pYh*{&F|}Hjg2?Fm9jk@gGgmIqGR$W3m2E0MEX&KboR@aXT>5MW%ySXb-e3K&m*C0aw?o26PsSMr(h!nujpN-_ZS{9oqQ&fr%OX4R&Vm7fgn~O`!u8kH|e3rHog?pV=)F6l#n9=M97QWRIrUo)W1`Y5#SICy^1uFHuJ;ZKK<wY1+%E&qh<@BeI*r2^f`$-#*{eH=&dab}b|&SVH8nj2a#aQ{8r+#O&KbZn*8QlcG4|Qeho{kctn}Q|-K9vYSLdjX~21Q2jQ@pVoU8zQb)6b@Y&tud&`i7+un7N1VWU$iqjD@rvk?^v*?9+;W=o2FLPOoFxRlUwzRU0(me_=5Efp{xB56a*)nhogAiiKx_4dD`OxbFw|Rzdo<TU_13xJCfkF<JTILqqFp>B1)6c0@u4yd%w2|uIH66FE=l@7T!A0_LJ}c#o>C4~64p?++5lVyqx(-x!=yP~Hvg&U0zj2Mx5UfbIwCaAtYbQq+z^C<IMCGlyk8bgo9=pc`}G;n&$!`Ter4a&fmV$%zU`<rH+5&K+ip@Af@z8^my4A;KBs9(F&JUiy;hKlG_n=h>RyYIrQXt4$EO%dE}Txhl3`!mTd8|KZ>1#Rt&ObCHf3;9>+Gbe=ec{dPu*}3cmSbQ5>`i3@p4;7+E{TUbxd!jw~;-{mt8@(&c0!fbtp+)&!(}bCyKsVrV7Bgal{$aZ#<;vz{djt!Gk@uAKu+@BgxpgB|lkSgC5zRpL=Oj7)-EbNEydb{FPKj1)NiK$y@f{vE*mj%L2`tXBOZbN8^IJwRW!84JCjlc=9NVQm6|Y@C+Mq%B}Syq*nJKp@PJ`Z~I9jv>U*kWG+rxtnWH|6r5p#LEROBF-D2P@Y^h<O9&$yptwxnu`hSVw0n3ip$z}Z74keuM4K`Qoq^r_r7)ET_CyUDNu)D2)E-D9&xSgkJ%>@!fPNdW5ePyO@-CAMBNbR~*}`}>5KC`?a>&t7EWo_l3Bzwv1|VqoxgKvd7o6s_`LgLdCQ_f(;M?>4S-;S$>L6vViB99CvodAN0}V*B5~AFjF1l!LYdDmOy^;!OHfc{%xp{)oet`5`wE&_7W%QKY6BRv~@f*O2p29UyP#Pkxa}oyZ(VjY<e@^YeH~ifEgF){)^0@bR!k8_`UZ*FaE{ZIiHx0Z??4ur#7Gnmbw)$dob_GVTC(Jlt(qDxmu6N2N<rp8bjc!2L{WVtD?P9^6GP?c9@PUBY%{3(u&)rT|fM`DlLk8fa#Zxn|o`<>~Y^AcT%?5_0BPN8V!(I#@l~}9X^g<e4{YC|~ei+sz75T%qMI)pJIC?DNG|ME90lKLq9zyVtMjgz+6NdUHt2r@w>13Nar&_@1?_-t}WSDjgAJcH2IEDZ7(!IzDHG?uN@KVZ@Qc5XN+7N5BZqFHbo_Oj7wgJci>;W&mRcf!X`(N8mId6O&{};!UHH-1aG|Z#4su<e{N|&cH!kag)-FvZ@wrdx5yw;&r$Kw6WMK-Qqwmzmsg2JI}tP@Bg#4UgG%<Wbc>&+0-p5LkS-HQuUUfs66SX0?@Z=E9b_|~m^o~CJ-7YN5*<*Q-Im%dQm-q-#78@h@vwacahQE9fGVW)~`VqlH1CbP_s@m-8-QcP8^>;AX6j(t^OCV0`NuGzBvlliin)?By0Y%z?RS)JkARfM2;LQqX|7Z<MaHLJli6#{W_9IoehUqjNatt)HF6&z7<I<ZZrZa3TYy;o{AT&kMQHfzRfUFXwdD?BR862&Yl#5cRiXd2};zu?UO#of~r$XSUb>7V;m=Wc_^#I4Sz=@r!w_d*_%RL-mV>Q?iwrH|h=Hm<o$<6JMp>8`UYIu&TGSB^gKr-`52ur2e=CiB!eQ91Md9BNWF!x~ZPOq-LxOw5qqBd8G<8BNA*y0@_{m)rMpx@3PMJpAm8CtFA5W(udW>6DGP+0wmjpLv*;tn~xUrPf5Eq!A<y0Uo3b2?I0v$JCd+B={MpVRcn07}9LvY4LnWEo<7)ttM=_qb#095;CGB602oR6c7*&q-1ST$|5pa{GKc!L`GD|XiXNBQ6*AB8evGs1Z!#`!rr8Ph+q{4lL;j*7dB*Uoj$7(R-BDdHB#@2hU$YOEl!D$sKeP#rBIv%f!0zKPjWaRDU=#QoRm}A8bP6#UdIq(6$o~8bfmzbL1IB6flWzB9~I7}<E5+Ob6bKi1gSt$tVw7sOipq*6A4Dp{xZ=92qZ}(jQuKt;9DRdB=3qX>rsr=qT_*2r|MWE6VIe_z=5fRuM<=+g<fg<Z$;8k`J28scjvzB*gE<)ee4_G>vYX=t)!P(E7jjgCXhh2mPkcJ%bT)eR$jlj%3A3RoeO4nOtTDc6uEWFVAA{U$;wz)u|1xCPc3_@voLQ`FYdgliKhNqY6rWzNIB->GwW~D9GmMis&86qUuZIpdw;1;<E9o0)~?k_Be0qI@iiOF=GkR_akXDn_Ik6=vpLr=%~#7AP&`HyD6OkdJY>!`f4jAGaG%t^uitjD%WlbeHo)Av4Hsl&!qoBG4EtkzqL&H&cZyZlR(Ug;A{T7jTL0advBP(on`@)}ter398d_|UHrPU$uvm0J5YLle`H4ajlZeQ(XlY3S-U4yLBL^m#`4Rcp@Fa*$cRGC_U^rD04blopl4D_KeWvE|G4W6p$*cEPvZ^>H3Hx;5r-K6|`E+pf(*Xg;2Xf$N;y{l4V1A?$i{3icsy-$}NJgMhHR@>eXGq?@IzyfGr0ueQ`*<v{JIVa&N2dh4MC5@&!~;=CQZ9Xu%X~+i<7TLtS^m?eUg~nE@~c?u(q^-JI?w*jr|r6e5>4!KpIgWEDxV4wuIJj)-@Wqb&+4z3y25sZbL!Z)>;GPi4m2Syc1K2erHCp{5mDQmF(%NeAPNgck&p;ws6teEGAbwwqLnA3LImRZh%hinK*9tnP~ZVS_q#Whf|L>pCwRK`Z<H^x{j@;B2^yD~HpSY#{q8RTPoN@rVFjs$5&!mYMQ7{kLN1_$0stYriH`{rof56@J*Mm*?sHbkWmDFeHMft>1r|sFl)yp-DCi?o>?z0R+Q*Z(U7H0HG?+lbVAJ21b;25eXK!;ySc*4k-?rK|b1C3}uP_wwj3`U-<e5640vP+?fwDl96Caj`Re7j@FkET`Qk_@;M77khTf^s^Tkdg5p;*O2A~kRM64xXmA~LEzl&CyQ$S%tg0d>%<96%9J%{gzY>~~u~L~w9CAfoz0pV3H-0|r9@=`SS462@i&hXXde-*(&>JLcLybIf0JtiS)fkGc1Lm$`GVFPqnR^G)A>+|2u|<uki8?u+Cy32gqp0v8$%nhqO06!35Ppa1T=cDL60Ub}sMPTe{Gt2(84mw7kW%g@)j9b-1y+_i?z+uCt_JU$-SXc3FRCIRU&oQA}*F){=&fCI)w<ATW`0E5Ay0);An)%0dw-{<R=CAYeL-kNL5+P`+I>^<*PZqC`g=Jwg{?zi)w>1!<;E2m=&^Q<_M4%xu|Tx6;vtGW-Ji`Wm=PJ)i5hOlvkPPgjd1U<t5$u$dHWN2teO@Q>NlUM1IK|p3web~TZfD1;(M#F$g1VXC{%MS^rYmuMT09F<q2_>v1YZ8)-R3;vfDv89T&q$@8l@mzXkW3^Utg5DVN@wLiaj60r5{C^E02(kjc#sy@Y>-Sqz`#HSL1RD>B9SZ(Nrz+)1gmFKf5wjG>qLV`8!i3xm(3VsoWJYREv|2hc_8EU-qf;!Bae}XvoQ5^i%N-479j{E5@Co62tg>3T-mP=lg8R~?d;-#qRYGU)e``^QY^OE`k@21#4{nsS|VzaYzC3ftYlT}lxT#Y0rOA*ARLm(Lt=?YAgAHt1NIaPq53Wr89jzNi$s@`yMMl9Aoqi9cPztyh}HhyjBnlLDn<X?9fjd@le?Fi1k@tElf0K7Mv;b!Or-q8j~6$yJ8Qzu;iGWg{ObuX6?y9yM&f_yKdv4pJh2Y1yYYr2F*J4WZT8{cs^*|AHbe_VT0?^IF6k3~O6%#)sWg~%4pW(<R`{46Q-rp+99++b0Nd1_^f~qJ5heESUrB-xSVtb_FbmCM8eM*F-ymZ_Zs@xSUcK3RK^FYKH*mjF>KdrpB+&yu)7bGt!_fRM=XN(uEauo4){E3)R_S9HvZ4(8(VOls2da|Hg*->mTTK}XLiaU2HRCPBx`ioSNaak*N0M!5dK~(G65NFJKzI!2rToFA-=vO3`K@}uMJ@L&5{-g@^jOc>;(Ev5W0nDV<_*BlW)pnn3LoPkp)@)TvD9@f#0<PW;&35rsbP?y#4Q`rXlP&_)48A*gCNcqcGNt~bDmB~mo-Kl-4fuDvOPzkHkY+U--NeO=#ndnd~ir4%~~eZnSbMycoe(xiIY{NFjt52l^i;(d$lYqGKT7v=bl`M<A|;L`HLbEoj4Rz{eTy$Yl}NMWT_mj!w2i;E4=%22w~iOi{VR*!=!;&;(WxOuf1t4cwt8DY72*~_%U${)Yr2uTupF$<{3MIsvqk69hyz?06%x6crSy)9y*k>Rw_i*AZf6AP@5?fqn#{P?*wJ*F9_vXfNzf2WIp+#s2gd$O@JMD2HP9}?O8)M@M$kFsqs|B6}(<E`jj7|Rh&`}!=3`Sg(gI?1OFXI=J(*?4`@k}pbKfE$)^s%+fMJjp}$(uL1PZoNg$>iyN*cgm$vQ<V+5K_E(Es^W>Bm4sm{y^3TljZgF;_o0v`f+ghyGWa$>Aa7V-~=SYfV@!$K_q%<viQ4^m+!PwRwZx~9*aQk*tx)GKLwM|h~fioZqu*wzc_#;O>851eJGUy%lLDam;^n;3_Zv(R6oVQ`DgBX}Jk20!`Hx|Ih^9*b#>*D=98Soy9*u=FCq()cIhXosl{3%AS1Vz5TZOQ&Hhk4#>`wbYSbmklmMAN4$W>Q6_=%w5oJ40rV6`~M7VuS9Eeq-9t4IJGvAhlm+Ds7Zg0TSSYg9HEF&JBp`QCD(ACwCXvDfBK+3_pWFlVGp8c=h8_~7Lk?A9%_K;DN~L0Ciw(KBMTrXwGtU*9IR>9SXvvg4C_@L2=;qlSl+2Jy(Cf>E*!JjXvXhI54qV;zT>4qSS7(XlBlQ4spSfk7sONFk4Lb6HQ@K6ZJ~-t(bB5qlT&v=UhA|iSL~8zY>2v7cS4P&N}A(CR6CWDm+AI7+5Uu3s%W}7zl0Df3pIy2JC%e5uLW85#~)m_N}7K8DCEbG0;WP@EM&^X!cLg$)(W`lwYcC*x%8#JN@f#wpe=TF`=;O$!62YHg!wQX(GrEI1hF!5xC8Z?y-)2nP`8je<J;MjytE4=W{&p~URf^(g*9X0M2SMTs<uuGJ>Rxdd^b;x%UbI{%r=0`d#^OH53~-yqftvt1ASnD*bfXsn)o9zK5`w5Y5*`P7MO-+l_-{VGTv%w=FvR(5m>1K>F%0*P+A^{rLe3NglI@=fp&2-Nmz3yI=G_im@p{AHw>=N-W&Ai#2z9eOM-6*IhG!cE>OWB)R7Cc$CUy$WOEd>D_RDoHp<%5Xj4JHTL!tVR&z;}uwNRtSL&+Ogd+QWCf}E{N_{5#nwO@YYcPIk3Y|qU{GSY1MP~3fd7qOPz=%L@oY*JKyApQ%BP8wpdHit8y%NNVOvvBKQ!J+TiDxlNJxM^?O-<OEwWa#UZGAOFpeQIgub}#oT>`-055+MylUhaZ5G!SYkASaE-zpQojL3K2qdN9dgxyI{%FoaPjpg~xqGnb5>lCpo{<Z0)3c+xm8xnj_AowD{fC^=s_5gd2EV?F_J>Gq7@cvDsoi}N%r6xO+bdsG7IqQ=odjjIndn%YK&81nAz&xv=l#4LiY{693BMcYi_Q>8PQ9K)vgo7AFwfXyj*NYSDnm~?Pts($sMK2w0Vxg(j|ClR0uLB=Jj{HqkIm{m%`rzYfg-}p))?b>_#~<(MR^RdbmqEt%O$S4NMCUJPnko~NJDT|tIU!aU6o4W*Hlw&v5dTGQQpS)Lp9<Axki)%I9qk5NxfVu+*l7Sc51B(b5X!bk*Z&y%AvkLFKq&|0CNH3bucth_UQLvmJQh@vre{`jmk`#_rVk2$SU@(tH@tQri>xcuy6zHyAPjip0A89BAdaprNoIgJArF<58o~3t3$}||m;-3lci3x~_Dc+a(f-*}xuLF2KaU>V?L7C7>NB4@`&}8uB5EgnCtBC5jSEjgmf!e~tLoZZ_y^F#(y_kVL{;^gNS~1p-%V!{w7uW5?lHly1L@{_sBY&zr?KBs0KKtFFmwuq13)OQh^o#m%7X$zFmyH26dxEdm0d>6MjaPo6>UP15e01Z?8m`f_LHCkBAed_g?Nw?{9>e?-;EHwxj(WVt5)`Zr_SoLP8bdAubO#<Zz=EQTU3b0J+}uX)ej)i@_^mg#+GgA6|e}-Qc=-IxHK#EZJt#W$Sy?a?TzT=kU{q=^0iXDb>r9DW&f}>S!=;}jVSS#&0D^0nj&8s8dpHRWgcHh>A5d>y<?{oA)Q<R^DYwtD39H++I)|M?c}?_W1)oXk~S+=Pp(__m$jmrqy)yhP(-L3?~a4fos2`^2oK>{SGgXY^?YXkZbGHrYmsuT+P_@3K_%J+iytK}_@g-3vlHPL;@8<Y<QqZ<nYDB}vVc%YWP#dKQB_Hgp`L6_lr-pHN}cla3(OuhC%ABPSUUEptKub^4#*)&YXf?l?zwAldlsQY<5_ILOLS4!3@9I>m4+It*Nzn_FpFLbJ^-(UGBt+;0R}SBf~RKH{pUfB7my6lD34*HChKmTS;eyc;4wn!2oVUvFv~ts2gExN!-N{Uph?H}?QY+fjZOo{vyV<G7pm@AB9_81c2c%A_!$nSd%CORlCY#gfNLztb04G?j4iArxsyO$8inuHq?#~*xEBtr39<6(VoSb{BUz={<KCl3Fli-r=_R5Uq{m0oPvaah&#yY=Dz#*}Q3cqtoj2gfu*`6P*F`>Kwy01DYs>QgLBv>IW>ivval`Z<7TsAr)4w_PUvohLY`0kKLE<$fAZFcI514&I0^v^;lh$N16f&K&lrzB!H$uZGmnk;D3^O;G8Lj96k(u2$ed{Tq?Kn0Bq3eXx+hLU9R6ney;4eyTERTs88hFnYlW?<tAP;JBuD+_k)FO$qvgZZ@8UY%k%(@(b<K|O0GL-z+z|hA-yUIG@9_Mqr;E8<bKQEf7^k6)(<x0Q^o&b*m5veYHNA_;4O}e&oqFXD3DH&BFoDx5+PG%i;Y<`jhu))~+mvUo<GdpPLfe_(}Z|i9(tU;_Z%eDN&zJVkK%5=YEZwc?`_W;ensecvr3jzF)3)nOl>RH7lnVm5zlued`a<oxBC(Mlkr(7`~V;LuQeho_W0qC})0*WoP&*!T)U0E=HwAg?>se{w>No$`6IBjE=N6)sVktK7EFAX;G`6wH!1!A1<hj27Rri<-kPvE@OBzeLX0OOpQTx$svosOm<OS3=&$V=Xc$F-71Nl+1x`fcq>k(=PDQ-G#XfCek!bbU>|5AKOf@W-*io$XO!k!o=paQ`t<e6K0+#Gbq_kPsV|Al!GtTgq|~icyqxh$OI!$L>LlB>-oH5#?kf9%q024B52S`yoKDlWrCCQ=NqLT*eJisszy8g@Bf1XH=*{vLW6Kozc9&w(&$|UzOZ6tzzEIEFw^e!#-WRtVFz7B+RBu6w~*wX!VGNJ`zUVgBP!2&5j%T)X<*p-G!u4aH=bnLya`m777|7V#P#=?C2{<ip4S(v@zA^FCb8%r#0!vg6#HRX6Y<s&qA0prO7`1V#%^$!PzQt?Lxu7t{pnZ5o8?^WEnf_c4#?^W918x#If>taX2PD1s#K90hINDV;R}8Gm?8u#2&+njN^GMq4n75m@g?apR5mGx~-PUPHK>x$#wc429M(qut?xpV`$l1TsxvCBH5!D5)U~MsBahkxWI)$;f$T%6QAf$MY#;0E?}DeA@Gz8(^Ep7-QbT@M~c1;qo8xrg6+mvYipIAEZ8nNH#M?OyWMh=9R*S5FNWL7tWq>uknXd&jpT|k`ZKqvg~ePvs}gBODPnzy(J<h@(I&{LME`>hcE!eGX0R%pg!WR8?KVQtB=IO+0X6&5RCB6~-D;V(r+4A{T`zw=G_X>6p`k5Bz-o-kJqE-3aTfjK8wv;<WuWq?uWI#ha*>3R#rb^ffOBlJS3vIlp0)yD#46?%X~sGJqpV*VHZX8lN_IGtD8x=P!Z;>il&@(H+U!TIBV#J`*I@A4@KvA!;}c!$Cuok|qD~`WQKv)vVv6r8?-U2@KFg;i6r?wRcdj1z(A^J5*k_Ula|S~ja@7LygUE7KJ9=oJ=pz<Nt_w)n;EAyeS;HcRM$DjrH}ct8Tgh@Ed8JAjW8|nlfxsG*QV4t*E&V%IL^BCRr<rnHQ8@8-NR%06g6_AWZfW?dh!8cYIZX&fWX%yRRqA*a(F|#d4Rn%lTb2gFzmonxk-WOH3QVeWw@=)e3w!)6C`!nJe(_e(Uq8?kh|C6?+#pW?Jz^DEflyF$GONL)xmR40AU+E`nTG)_mX+Z%U6H!5V8q{J2L)m$0s=@*cABKrSw(!9mhp5y12(^u5@}VT{@Km=Pr_28)EyYf3`5~7JR+F8C}c`$PFoJG>a}!NE@V!eczEY9W?ZPw_oIS~3lQ)u5)ruOB5|Q*Je3S24#&lDOjo@%95Px87^UzX@dG^wMhOzf%&0?lsuhH5>0(2^xA9fW0aM3Z4u3jzmh(MWCV3dmVh_X$)>}5aS+Xjqa4SWNI(GYGvfFLV!*0T{EdIDF;iAE^5<35eA`#S}-!N-SH-nWA@&#*GcAv8=@N}!rT`_LK-PN8WMld<te=xxdgIc^J%XOi*;#zhKFmOck#0eqYEGh7<CULNWu%W{&oa55jp2y<$^w#W$2d$-3$$ve{Uc6dn$j)zWKZ<cejVc3gVXnzBr@>j4xM*^LmCeA==YSJHzC4_d<L8ej0rlv?aD)h`SLMS3?L~P!u-Z__G?8dx0D?Uz2bTjH^ElyLJp1nBB^y5splY*q5s6WhFTNgvg$K#-IuPlPystCa-X#?pz{^`|9`xc}IZp=x1WO>-kCICZioF-Xhr|ivZdP|7B0%|<l6aSXVm)vVKiTy@=wBR6MVw4Ip{?BIM^tp~l$+ShAwX;7cFRxhAh+HDq;;`1HL=L)Z7w&YtU#G@Ho46f&VYF6j(V=k`cJ^ycL>ye9_=U2^;_*Zu(=|pFWUexhm&F37}}eePu;zMNW9cUD7kpiK%g@&`?rhp$echK#nI^vyO}hDyFf#qT>S@Ez13ix0i&JV2B_LgWgi+Dc!=BxOT1>J=V+@Lk3IiC>rXm-lpWQ4@?(w;!pZO)Alw%526gH$(Glh7V1<d)Al>BbO9wD;fMIJ`i;~DWnSjYG9o&LO-Uq!lTIc8;^RbI$jcf@CLc5|gT;{Eb57a=ZU=oHNuI^WR9<&6Hc_6=Zj<=*t0%|pFh?tk0!@9QrTKcYqZa|FXP3GPszN^>6^QS-61i1=OO19LKOhHx%y0Ps2eyonCRR>ca=g*h7_fw&4hjw3PAmzjWvLNpT5??dR9M1#yOsBW*l4JJr5CRqAXoYU9a%+mK;2Go@;hbom0is5f#3h7ryGRl%(Bgzb^s=L6DiLc)n+j1(6?87=g>WLQjc%x3%P}@s=+#mg@a-|7MqX#N>+x^FzjN4_?6xu{g?=HbVaTKqScB0(l<|0wSA_iGK9n5QutNn?rE6zu02|_x<7k(SBp!5SY@&8N;Uy>l!;lPEK|0{BOcmowTAE(gl*9cCCbN&jWYsJAR49Ya7+#euimIrm9E%UI7izWVXTM1SCC=HUjt-4CJ77){dzM5UWv4ml;`E*H&S8*zqC#(|#;|o<C@O>LjP!J3oz0Qgj*I|oXg8*|;@8?7Lz!G09&;cx`lLt#*RWq|*ZpPv<7y2>9hxpBY)Nx4l_AMA0w9IV`#(m6Y*a)jy7f^Qf>nEYY)c65ADybN2qKu3>e_#s{*+y!M#f*V!a3sMuTzZG=q0)mwTenzf;D)<)9cE<rF*uq2D<n9jG@yphH>?>L=amx0!7XQ;ffltnF-0na~Y4Egra*ppv0s(xv?9^7jO-lnurt~OIOj<))orNRjh-;Vz@l``f;5D)mvaod<sFxQeatV%gj1gB^L}IpyolW&h{j-!VcB>)0u!Sva7MB3GdH&#AsGPuR<t{7c#fnd=?+45~4I*tY*ziB55C&3Rj>^HH#NcDZ^V~H5$#?V!kAL*Oj70d9>F~5_;8%%tl>5n%95fG-wCVG2)7)QgF+P|N9V%<T0@EOx4z6-Fk7MIQzd?n=cXuJ&S;gq%D4@pu-A&Eqa|=RJwUa0V)$)l;qN&Ud=a}|BlS_<o#^kYmXayfXQSo0&D6o!&o4tQ)3pK1iU(_h0Rg37`aPyS)>hpX{LM%7a1iqQKcQNf(KW<FXbsP`Lok-@gba0Z9iR&I;GH=P9k5WOqkW4N5%X}r57)#q%pu6wNm}buzK5APaR+I_v6G6Ub@SS1{%WjB~j$ovs^Z#u@d(SAgg?JES~RS*1YTZiJ9f;p9&clCRWc2oQ+sOqiY+UqLO=8$brCLr>90d9&|P13nVD}HOkCNk^{`{))G~0axixuxxVqHL4eteUUZLennNJ$ePr<bm8XM&!84x`3J#iY>K1Ap?(?0m1=QL<iC9I4Y;pRbzWW!G0aYfCRD{Y6X2zvX#yoRTUO!<LTV6zDSyA>$9``kTyr${<N=5_`znKG4{_U6(S=g*#-rs!v8+TF!2hwv{D9rrJ;|A!FIx9p3rLt2Z^t_QFRB3}NOyd$``Kn=tmuA2X=3s|`i#Onlv+4gM70m^^j#ac+1Mh$pWTM58&ML9v1~~!$>v9A}zLCnqq0dWQs?Ll^c1Qv#s7s;tBp{8{&~9!ERL&8TJ|d&Zy9JC+d3U?kvzcPIa-3DmVK*b`7>Lvu(&cvCjf|!krBuV3q(pw~wO_iia`t1ZqCQ7|_1-Dc;u?55nPR~z*q7yhK?Dd;9v}v6!$lYC4?^MvNM4HYr(02XQVvMX0-8=1eCA&zA<Wl>AYRUq=gQdGWjJ(X+Gq(W+DeZQLMF&zsf$G*X{&SQIozb-=99`(h#l!=PHPNh{wO*~AgIW7V9+Q0-@blZ7&@RKFRCyCA{LTgamADYJ9Hh;1%q-letEsax??bEStG}#>pqNww~8rz@`b^oa;p>zI0PeW9QiHb_$DXv=I{b^oPA(WDkXU5>rtl;D-HtPeKUoV9I)NSTe`(cLtvWROn>T)T0rnb0Rpi=J2Ex!X#85o*pgstoaP3(RupuP_2&AqgGD(iWWH(bJ%7M=UMBo@ar}RSGhXyf{(wxWA~2d};_W0?e-QK!wY^Q5PYcM<1I{=|=7=ALFlsJu8;Hc^1|jg^R&|L5D^8Id%kZCrBo_K7K>W=%kX@jpm|zEslCu!wMAe+lzN6pcS^|o}DJkeZ{DM0BQeR*ND1FJ08Sz0(j`YYjzRR57jGD3hp#Vs<(n4H<Y9*8w`W?StSq|6{tvq!H2dsQ~uPk;aXuH{jG?iz<!!2VG`&v-5{K4ZMGqE2)LxIgG#@vP=aXN$>b%zf=Vry_+z85VFMe}dsDcJor%7;E~c|~`H&c^@wGPvUf0yQE0(R}6M<F#p87~pQd__wA(jxmntWX%PBY*d1Iz>dWP69FqwSubJNHO)1{KI^X_A9{bJ6-4R+r?@rjV?)mJpaIhH52j>=WiHkA+zGPAmk&CQ`d$YwmB@rT+B|3sr|>nA^Ce1lo_Rc~36>o&VTocUzC!G|gLKl%9Fl(;;I)CKgzZY4!v;-~XqsSi`@bUh<CiupaQb8;xw5}DI$+*^8cA?CJ=f2Y8AEY25_}2On%wyhbR9zXxXS;KORx7rC;+HGO*!(R^W}BaTf|-~ZDPJWiTcooM3@ZB*jgWS8Ui94vv<MS_ZPO6e#flaB`d2~z=S3Tend2`B{3OAi}Hft2x|R$qFBtjYh4eaNOXR{A*eA(pPcnmtS_jF)Muh(1Ht}Uc!eRZ)tA2Wvg456d$FDgzC+zlvO#2MsTso&kul{D#_D7+R|wiXQU)Md3=WE@RNTqQ+=+fvErf0yP^*>sz?n1}Z3=^}nrm%NirU`r-4{b}|9*hM&<VM}tg;UpV`>=ktSYHdUaHVT9xw(|`{Nv25E5w^gmGp5fk=XNAQ1u;>t>RNEe1}>FuKkt1rP+~HG*zVg!GWa)xL+p7^|a#EY<&@{+sB3>8I-K3Q6k0R=(R?XSs>Xl%?qxA>qVZ$k1Z48E?8m_6umKCZ*@y^seq{0Pg){2D;U2PQ(Ez6zJ63IHms)QGzDVUk{|-=cynLQcAjQL%+Sjn`KQsWE2|u#rMQ|1#p$r4a{K`kWwL%08rta1D}AZ6{-1q575gZ{kEh_n!M%aBIg#~bINM+$CGBV`(0EbNVm!1W27;7TsAXE8;Etn3hu*AHD{IJW`9jq)H>0CH3*k&`U{hXa?OlaDa8}9WsihT=%f>yp|{3!opGt<1OE52?UEaHd3pk!a67hofr*5*8S3zx!=PgOG(i&b%AT_)9|DEhcMAma$k5{AMK_n?D9Ivi6%B+>*0DlUN2-~pym0a%|MaPTHt-10m$yO3@8&Wjt#qrq#HZyQ9+p<ztqqkC_?JV{QPGaQ(>n78%^TdhL-}#WFZ*ylF#UKFSMpYcvOb{SZh-B76<-$_;ksDziSq`ZHE+7@ap!{x+38RZ9NNI1`B~K)hw|58vrqbTL+lQ<OFq)B%@*$(TNf^=r`M5OI2+6}4a}k4k6LL+olFCV66RW(Lr@asmTYgrWD13k9<ZLT2jC__7s#peQUB_o`@8bsG5nC+N>W0`O$ynr3B{TzPJzv$3$uR$nY%|NbRTzxTRvo^T-!S8ZR!u3x{}32Qh?pEoP0=x@77%&jN9(LmciJtV{O(a(~YD#KU0lQ?;gcLJBlAldC59PT6%tJg<-0`;UOHB2}9C=$pQ1`TnHew!JFgs(`!YWUnzqT7ht@rQj+y6;0|~P<dakzIF*{+i2<hVPV)X1hXQ__w#xn77$IGEovJO7G0kFj!=o^xn6TWj<gL%+Sbu@M?6F~=r6a=h7w1vt+(5LE_k4wJic291oOl-eQUAuViZE8&h?hcj6uK0$t=t^QjJX~;Mp@u?3-vBwr)i_NLN)5w1H<fbN|jGN{_@xVP`S;;N~cHjPW0onU!_+y*?|))+P6}s3;Zx2d-35|?28IVa&y62nvb0%MtkI=#gqCN15!;SuZ%wDwK{TWNM4H5Q<vT`JB8(OaBxfNGKg>tRkNU?t`sEdW^i$l6^RG<dZzy1y;qi39E(TYMk<0Etkxb5di?nZUaS3$0i?v(43xiV>>8Zv9<kjBJL$GT(t7usaDOIUV>7(G75+N;pItVXZEi68RK{$&@Oj!c&Wd%flVTtn3n5Z6OC&??2_ho2Rp`{nFeP~bYj&wa;v~}yx-1G`$yE1Sj19d1xG>s&R;pKoQ-oV170xGsTr6RFeDiv8JJUiISgJsz>*A=`&7uQFut7etrzo-m=m;6uC;6&B%V_*Bgih_RJ0i{O^=w^Dq(biohjC_lUQ^+rmr3Zpmvah#Ethia9WJ*y*M~(|aGB3U)%*Z^ve<?y+H@Kp^#K?Y`ie>UxG0q5q)#y}O@0Mt$pK7Wgn1ZBK*Z`WLsBsFLxj7d%?@RG#3Q)g(^S7y!z2<SyNDwjNm(&nl(b!u#7*9ysi-1Ky&+>RllNy)H6$i-tlh;dIWL=$3#<*wG?Ya)=-o`}yZw9L{#zqSd9AqP;<JFaj@YZbHEK<mdVLKBM@W0T&@cukD8?wY(A>BR{Hjqb`H~S~ftEPTSIB%<<if3@I8o^*Lj*IYP1#BN$w_$%wj1k7n-8j+nN~RZ6v+W{Fa{BtiRsKm$*@0{3cO9;LM@*#BZSJ^3=2R-@J1#ugm|JdC@p0^)H!3=<>mJ?rFszbOU7f3Ra8sdXQ|<io?h63E&kNZe5>)ui*mff$8?@NFot2;gJW$`Fc`{<tmcF@AhsADB;}oH8y1)DJ9W(uWWYsm`^8AvdxvMJcUu1||H?(iC6ZYXF^<lmR$%Na?oB%)&7%txTHSjO6~mv*a|PEB7zU9BG`hdPHNO58X-cKkyoA?Q91*m`iX_=%UeBAmG_uTAP~|E&%fr-OCi@VPOV$u`haT2aMot}*)$;vf_cK^;c{g8+`;4oul_rmBhWP?T-?hhUp!T)Q0zTfgt+f%NkUoCkxB$+F`CbUkNKMA4>L1<J|A<Rr9V`8)B6Nn=k1IQds~t3j*CSPlemi}_)}EaF$O`w^#3ejS{dz$K^ZEOmI3LhV$sAsevDZiO7Hy)C*pkV*X6qT%3hT>%1z?{j9R!FPZ3hX#xv88Ci4I?Q_^(M586cY+|G)&OB8aOwH=r-;;<bTxNTQd4Mvf2FH%mg>)Ty$?87%!+C;%omXO5Jd9^$b*hV%&&495LyUE#(OG#0e=J9b)LIj)U6eX-w!!709?CLl`Os6}~V3ELjMivkp=#V{f21rxerCdY0_zGc8|Iv#0>Oxa`zs}GTnl(28aHJjj}%HfL&=SrMx1eUnV3wYibn8w5#A_=G6=$v<CCz1(OX*m!deU!Ygq^gTT0s$P&YzO*ji<Un#y^po)gY!*+oka9&l{h0)lg}yT2_+x0;Zz25-Kd9JBgQ(PmPJ#LJbjPE2>!IT`DE#9Y+bn1kJopZH3gG8y$|!tz4|o_=SrKXL-nZRS8jJNG1B@(MeN#0>W)LOy<sz~%6MJ8aJi*oj24;d`T(`E3-oJ-6C^_9Xuw%LqDvViK%GN4ldi_i&1%V8eY_Pqg8^-M1vj&{a(W;W_si1aS|woe>mjsMmb-V<nmG=A!~uJ&V#~^(k86C~LbQ1I7YVZYorw0pfR&2vxy{wvGmI+^G{ljXN297}ZAp?9)-A`cEE+F*EH&1XP-k4$xQJA19RFF$PQ(t|;!ksXqGi`vxyL|UamYw0O!+TjbVs)YUdmh_0}S1LPuZg5tt2hlSj1b4?nHBVSDkM;@lw}~3#TlwPB&{<NABqolL4{SH4SEli@AdA_8?&dc@?!^e|G-{z>t-wmMZmwZ2(Q?tHoF@^kD4wqgg!NcwIW`2}K;phK!u{qayvovIuB9iyga5xxlcxI0ruv9hh`Av<?fe1TPdZ#Y)83v?EchVPe*vk)(;MAaqeRNdLhgVn+^{G${zIYbq4bzt>lIdS)=olwoj>a_I$eXhJR;uu1+?E5iR$KcylHXQy*YXx27bWQQwFXzrJvxIBt~Y|bnIlPk1PauNNHQ@~ucAXS&SF47}|G3PeNbJC&uXoT2L26CLDCIO(mk~F(&<xjgjbSg*9=<$dbl`ZiS|D(<bj!U0<<aD6ZS5+VtOIr`$N|xtLEuk7HVP!^iZs^=S-&~Nq>ap}(L>y6ndX?6D(sg;mB}R{m^tTXzQCu>EBGnyZCeu#uFJZq?eoTu015Q!3E-Z9q4sht*((sr;(&=|}$Ih>pH-a|lUUn*j;R6{TKDDkCO%g3?YP978rO345jKXwD!a(IlUdeIlQW)g?KPC~~yglv0EOR;g2#b*J&H6Mvp9YE)R*Rf}Wo0qnO^^r+&T_|744VOa(_azMC{r>BONy#y1{S{5OY`y^Y#7CNT|s=8n@;7fd~tVgkq#&?`2zK|CN|e=fY&KS2O|j=OlHU1%CfbP2kc&)6}ua|%Mx_~baiDstjfq4q{2%i#&aQtbpa=9p|yo1?w=9OBSI{|at#Q@mD@o7VvqeG6k+_F7B)jp<@n3Wo}6e|nIL3+I^jC3Z@oru(2KGF>A;v)H&<{UgqW&_Ok3*m7DXYQD6x;ID$$(YamB?~aMnVpCVq8sDje28KZO~Y&~mfoJ_!ItkN5vtJA9rDOm*od3@mJCr#!qzUCbsew<DL-2)GsvO3~%A(lzr1k!WDrAV%=3oHju|u10J13oB-3eiP&gPJr~5?0ko3IzfwA&h*d-Rq^CKVpw-L+}fUfZ%SVLdxQkE-bFjC`=6!nI7K1-5g^;DmI_Xb&LTTwN_M|G9&W?_rEUOg@dTy50(E$3_fbZ48&i)cKKPdwb<XpGy<T$JV5SSX#B5LLvrjH<7+DyHGnj-&DbDz3+z)}20`@9HRa1Bd(YJj|quMEqvDj<Tb%0N6ka^nWBDyQfMQsKxEC)NAJBhL-6Y?e{VH=gJGyzxFdlx|18Ee=ock6HF;hTN825`N#WvX@|4cWm^XYzrR5AC&&g#E9|8QmLyS*=KI8zkZ3d?>wDQHB0b5#F#M?7ryZo>qbbNCp*AG(W=?^k<Z(izyOoPDTK~nR-qex;%6^adS3uc#gA78(m5y$puL<dv{3wWa$}m1Zt4CK#n4r`RB=#ag!DAgO$~4cRe>2c60j8Kh{0sedtAD^SVfFKPnO5?vL!31}>Z~+ki!=0lMpyGYBxyG!czJ9l7Z%O~3^1F7~wGYH(d?%1HYBE-D&Pb)}q6gjrFTIKc^^+<9=}z!yps_R@al;*rw#tv6I^Q&hR5=_N}g!poRQ+lG3sNgY0yE^&fLK(*JTR_?3oB7wJB@Zxsf%2{7txs&+^=^+-|JN=m!qssnaZf|$TdNjrI?IS&o8>MQ|ewnB&a+3u@@}5PvLn5nvwzq_yBV66Gg&0<4MSnq_)Qe<_1qIU8jLb`So*#;H6I1$PFV64%s$!3HAbT=g7xf1{REio`(j)Q|KSOx&O_#`7v~UhJn>g+Q-)E0HaAm&Z3hzgP*dubAZ!v#ilE_iX4<2RE&?$gbq}DqC)0r*-%C|6N51_pO76Wu1;I4~=q=1gk&HoJ~u{f9~0I}h6+7eCee_IiF8Z)|?c1+%v5G(J1%(}+XfWUX<bgcq_Q_ntJuBtcnQLnhVNU6m>;Q74R=Ge|xt`_)%pel0u3VgNmBn_lNftn;S>Y6sF$tfg6e@X$xe=6E!wL<lYa8EE{x%E8f0<)T@RaQu=C*B|C=6DRg>2Av4;mZXI$8rWxDciBn8cDD@&kT`<jG^1?HF>F`OH(a9J*fxRQC^VnVYXzdM@K(4G8m4+^ZG0P5;UiLfXzIqh$DaX5A>w*yq73QbK&Lqb)5!@ihehoXKPpf;9?i#?Q}E00}??EZ5tnQkNU;5y06+uKxsl{MoFA|bh1f~zj3(qJ1%{KtQ^ogi98g5%9eM9j0-J%b_Nj1SQ9)J<oAijF&DYkCRH!?g5lQ+x)V<ViETw~E%eJ0!X)E@=CT55-R!yAYq3mAkt-?N%<DPe{}yHgIhj5#=uh>Y+chz2<D>)IJ7cg_fMfWjZevSU9d8?OJJ3+D;z!D;HYE;}t3M*oUv&Gzkk|)xA27X}BVb!x&+exFiOb+X2q*7Vm#P|F!Pks;StJKhC(sC<J#8sYZtRkd)9WEj>F8en73Js;RU*Lg2M5OgP{9LMWlMDjHqV+0?j1$~{1yh9YyIYXTtgF)?o5x0uq<JT!4~#tIO`;{YI(4ai2x-HN^r73A$IM*a2&m&_Yo!R8#Amz^-!mWBSW1IA;7haw!!KdN>M;Jc|COLUs>c-0D2TWi5(-Z1raMw7YJ-Aa1lAn^AC<5C-pWIq&ZtIy*A|&OY?|7%#P}xOeZKv_D5W(^-_I6f<)Cq9hl)J+5|@Q=6L`bfwMfkd@n3)DJZ)=n^EdV_GP0pP(<%#;L>6tT={`}&m&fZ+)oXU7uVoi75_`pIJO+=MAS(qnkF!1jsO2JuVHL%>ki0Ze$>$b`iI~cKoDz+IsiZs0KnZi^pwAP289!%sO(C%5h@r!#thsaJfLKR=#s9QwQBBeKD)WfBvVQ$rQEJU%JJU-0Ehrk0bc=P0eAuX+P-u5FXuxj!u==-4QGPFA`>so2whg}?{y!tGdoxQ_kJ27(Y~selAy`>`d;<_UYOaho{v>QA`pi~D;kL`yFhRi#i0A+-R^$J-<*5ZeOBhs=@cTlLn>k%Ow<%mfQI82tbD_F=N!6!&sSZgmI$gcap6ovWlM6!{pm|>`?BR`gWt5@H><0@Hg#(vsBXSwFipfJrc$)sHht=z>Ner)ce-{mIwSVz8bS~$kvBf?fBl~4^Yf>?mG3WT`9X(?VPeIl+>bRYJAcmyyWK79ub}>y;%F*jcG*y9F2ykTT)Ku3{x)~_cCAo%1M~@vo@Pain4mD1iOWJ$nM_==ECX@DGOR)~A(4z|rE>k{4Z_ve&dsfUw|;iqpx@`S@nBr17Qi5b6@XPRh_+3_sz@Om7a<a)1{!HF;?g&B-&s2~chlQG|Md5|?`6I!L;rqXy?^ZsRW<qu__ziIZ4ByB4|^!2!&oR07&gt1A>7t~*L{hq?D32!th?-VN^@PQmrM5b-hB7ue)j(;xoW9s5hbu}L!o<BD3FryxpsZd>Yw=>oq>R{bM=QX8IJrqb>D5x?O3?Ph<_hpg{z74Q|H*9bFHCKl;8oUGVJ44AlB97G34jRuGR6|$FBRINT;I$3Ijn^Fj0a<lz<afh3V<sooli?{c!2PC5sofi5;OORee==dEslmU+4j<(78NwvBV7f=ew`Y@4fL6LFZ&J2#k`HTuSP)dj4v<a=%z{9{(xB*X!)i-yck!pe86XjYPz>Ury*4w&ptcJXhZ(=|V>%psEQnsGLHKdJYDw$gs$lR@xu3!gY6c-evU=DU&l%fk9*%P9|1-h4L15ZP(AeUAwQ``+j|900Sx$vrCMs`;_MvK3{#_;HvVv+W=WOy{8R8Tp|icu2}wMx;8&&>eLmXvTLVn$H${EiA{{)ZSS2F+W2_H#uAe;#0y6Qfo0nDH7}Du7o=cu-K2tZ$-ILQR!$XksoSQ!W8$S1X1i}oTax>+zo$^d!iT8T!O$>IUxie}CZmwhbqcpfpb+Te!+ZkfqQP8VyVsvvHZG(%&NuZr)KONa|0s+mHgwNHe+|MErZyBC28sw74g3h#d#)+;{)}tgYCpvj*rKALaQZ0_x=!}LT%{aV1e*D&j0Pe~kl@cQ-IFdbG}V|`yQd-+kzJyNgGu)`*p*=zO~#3vZ}^=0UTV+4p}4RK*hL~jXxejz3qzvP$0K|cu9UK<a4Hy0!~_jR`E}JTy_2CUh>HL9^$vyMtE4iR1O<kn!VSK3rY=fHWwBZ?t>&Pnl@<qsC9&2DiI%OjM5sz)WUaQ==!$=_cEV+sJ)shju9^SIu=hos?#pI^qNt;E<tENuI#+!NyL+K~J(6J|^dXT(7fNlU0)+P!nfuNQ&54{q)`~QVo*F7xCds71VKp4sp(hU7nKU?%9J+dV;8ZOEKn)Khsu`08OY_0fXr4x`mO>`#P?`V$TFc@XX-FEW;}mi@g&s^H2UAERO-hnaNcC|jO-!H8Po6xQ$)mLcP7kI|ll+@VObs6ZE~<>fLO>!Sa<Wbu?SaWMX?z?`4<-lG=~QJ*OdF>M2Z{51U<$y(q-BUgql}mj{z(T67Luss251(VM%GXfeJ*r76le_}6xnE$3A4j7vZxC#pa6mi7%Z41U}X|(08Ex)sLWFN$n+6;SRWtp!|F8HY%ns+g{Bli6nfBbP;xMFL80V8f`Q2{Ffz+Ug9HOC&n2yg1{E?>Sq<Z&qoZS_BNKTviRA%_C@N0_NHpqnJ~|*E9UveTNCon%O<@a>ktKhFxA)s&^WJvq@7soeFd7w1oC(Z?PpN}(IMs&&dqO-UQer#|$M|*_u3<C=yJYTlyS~5KASsy5J*Smc`?S((R!g7(V?CY<4j=sP2VlSpkEda4ZqL^TFBr|H^N~D%LAWR=%)*7LZZG|qVVM61wPLtX%II(r7z&Dn=6Yrfi07;{(T>M4gaZHs0OO(nC>V>!;xegFRaz?_OdW4Ma_T}Vc0P?eCuNZ36+>4p(ScYvU<{iTGMUCG4_|(Zp>_=>>++Xbfp6&SQACe;Df@~Y@f!9t6S5maD4lfN%?&p7C=WE*cwk=wTaiNT144x2N6BRU!U9FVfJ&OcumUD$Lrhyk3?n3$tZ8_%o+=oeAViQI{EAY|kWPR#W!W@8@u(#@iHR$$cfu$OUJJi*Sfo<n-q2tQY9RDd!lN=nsf1;L8HjPkA1Ek4WYAbnoxQ`<s{+h`WDr~pQkEO>!d5h824#q(fhf$0Z-xX;j1j@KIAEy!L5k<-ndIgNpU1~^LXD6CK!dmYE*C`0k~Cb~rubB8$@SXeWi)%~?tvAH08CKRctFtT$tWt;(+Y-cQV(mexzICj&5GZwIEZ1Q!J)b2&<Vvn>2#eDQd|!z>Ytvcnl6wP0@j2Bj!6zt>H&c6cH%Q*;JD*?G7y^tw=9Yg`FS^V*<(yjmyjI|8Ajmasjtfx2=K3*=YZ|h=^az{qY{>AU3(b~U_E<(D*H(RAvkMdL>N7xY(SBU_kgQabR!gJb{^pvb@Ak$HS-cwvS$ZrDmI$>XRF8X=ml7zk`XbCmdM{~uM_4Z7k@?p9%0bv*6zh7El%$>+9*q0otP6>8)$Tm1_6Mx5Iv{8n%(HqvM%!ydfg&pM|EU#3*${CnxG=Zry$o&wRNs8tZN^D$=xEa&$MyIBnCYwr3l6F(v5QM7zUNCded-_qtz?2L^SOtH3T$T5;9*KoX*r+*wRUYMd~Mc+<VqF8muc6Kfo4JM7)xg(No!qK$D0deQ?NV=^DK(m6vj|HNBTLN(DZS8IyKj!7YpsJO;=blmfH8zqlnuJOxjO^q#09h0jTMh9(TUP6_6veP`_3_J(31_lRh<-j+#{L_`TPa1kZuadaTb6zUYznd(40QIlPfwSm<4SJmu%$+9kq2!yPn8+t5|F01Rc^%517RI%2^Bmka=zEmdaEdXs@5s@`D+~VE)E>mhw&hQu_<<Io~Q;sBwL&FN!p~_cGj2(}s9urcM5)P@M2^Sr4pV{CVq(?cqyYR%x0~Vm9YDGtnTx{b*Y+4EBzgF#>_tUskiI#C(Fv#s|H|g1m#f|(pTIovpC+=K^gDRCWffbbxl1tHcPF%5p!o|qUvpl!-*KLX&<4Wo3?ZttS={+^@pW9KkFt^43wxIGB&O<^|n!)5t*fKvIUZiK6i3W$N8Z7C2eud#}n_MYoy_xEnPPI(L**PD8SXSf~JO3wpqeYWB6Vfn<a0%?P*Rw`m&))C`B<9(1WUhe9+)&i@RY7j5<@H&i<=i6WpQa<15kgHpe&oaVdr0jD8;Ce$0f3#)=aXe)UO3ErFTzH>G!%dbbzR*ySJt;yXv=8G@D|sJtE>IKeAM6eS4AH3Ac^gj^||mu%)aEjFpLaAE2B*vxD#lEtm(P)akD!}tz`xtMc!ZZFGs_v>~#d+1nym#xg>DisY5bvmW2#eWv#UeW@vSqH8TC5Ij6r1Wx<5feK#l&vyk0X*%ySjRm(Iy%jrFoEk}zmFPzn<alBVyI~ylH-=jDRGhbzbZ%o$pzQ#cJVyD|5@O1qgp(j0sbT)^mgSqP3w!$Yd_Q#=ZSQ40mEt|>Ss-Aozg6<ewEPm?W4|sb^x{U{ig>Kj22|9Y{>Ivb+7a+S~VQy{5y37Q3%`5ZuhRgHHMLh?I9JaTImh>!`!>YSCO^EX_U&%{vFG!M=S0JDA2fmCMzc~e77-f>+)dSwNcs?vAbYJF#nQ`Gdt)M{#;*15`^3HD&#QW2`ydlTt3eHZfD%<je!LU}F5n-l5Tkk;pY;0~h5B5m3z10{gTv{tLK$<z#7&U}M1sBxgSul`XGIu8m#xm!PO{eFe1RD5IE;+ah!?jCC{3#!{C?1h@A(Fk)<fn>=0DS*R65OF#HLtLnO9z#)rN85Q;nz6o#n#oI(xS-Nl0(9{&Xmyp?dTBUs&V8|m`~LvEE??kmVB}v$ig&rls^{6P%OMG7Z!PvYdWxq?TBsi6WpgnAbi`;_{EQWnR~L}TvbBz$<+8@P{N1<gY^FANN}LDX@mpzI<xmmj8OU<Nd+fH;TC2}4m4rFNx{1HvDyu>IsMZaS0eV=3iqoXGV0{RJE(IPZiR0#DNs`k_tFf?A=cP!*5q?1N7|izuWRS91jsL%O@{Vm?(XS#3=1X+Jq;IvV3m@xTA|T|DR32`OD(shStc1!pvD+7^hWJ6$B#a9I0DLZVD6MgMTE%`IO{sP4BkG1d+S8z_KcC+?{HNMTZQIhp+s03&R93!5d&QMmI`RUF_ojYZYo&(0{2rVY2Ww<hZy_O>otH|!~Es*%y(U;>^NZDY7)}f;_}i25}Bzbd9i}4GoncD7}w^vmy3_79jLY9C^+|8O~4$=ay(!LwHKq>%<@z@-V}<L^{Ce{fZ=qYA4YK`B!~T7um5R*&?^d#^3J@q;3v1Ze~X5%17{2{H)~<tA=a01>CS7Z?SgmUrHL4+rx47u9+AZf;F=I(rC8LROx?*QUl8=>Ij8S<%zvn(#J5`w9EZwmeVnmjmt-KtKdenZkDcZq(~S-WeMAzo<~heR4p1%;&`&(d<u{aFPp$LolU7hJPAUWI@JPUtQ+%FOUd5T>b}Yx#ARCk0@Af^}kW8cMwQRSl(;_zo`SAU(DVs_e1#<iHP#&`y_@w+1!;3jW25R#{78a|c#|Py*=;RjXPch-txV{&;JK-8Jyb9^rRA_?+iVUMOa&bR24E|JS-}b*GPG#mPPzknHoa=Fg<+Cf*fyQn(XkMEXAPUJy70c4>ZNtX7F2{<PmfGuBgP8{f6`$#JBms+;m5(CP!k!Xq=N2t*`ZvKkfEl1@(ASRc8o4X3nt?_O9rxFEvd^!>!}9CkzC7lAbQ8Ccv<CWe2X;{g>4tL+_nULNG&*Wk<rF3Pq4d!{Kniemp{l>}r9@d5%V~g@OVNv@?j^3oUtSySM!Fjqb0i}oRaQzhUb%Twf}-gFptA53G9f*OUyLh$y_`rH$j?`gK}pUftj$B*6{69Y4oOxmrfC#Bt3M=vvGq9x{RHEay0S=Q@+o-?=S?PTfrJ?^+6)r8Zrb-9suX_AF~_lLzLYiuEe9PZEh$V`?p90KfQt`SX7E1A?oJk&k|~9zMv5u!))wg|_}(pxP4CEVpHn0=_8UGiCFe|STOLj^2RsISb^!J!wPNM*wg%WubS$@}#cnn1<F;x0-;VynNe(<$hFI3I!5=?snope;Q{D~!EoW3yY~Y_AQ${WrM&amhYtS|2W)yThD@R|}R3*fr;#pP+3CE@)unbhTNymI)<WFOmFPB(Ce?hm2lVVaJ@8$%^X)#edb2J8KdFz3DaAJ+*EViga(7X_f%U2X<pg~}d#*R79zu-s}n`sbHGr~HlsoViO9?-#g0C?AR0gzlK<!RopKm^wvW+EL_O^|io{7C|AnlLAPOFpZi*W7~YiTubo17Q(zXsidEMq35yW}Qbe3RXRZ)FLQ2X02c>?or4;`C`W$;1h^~{yk;Hq}#G#>wzHRuOO}0)SvnKF(?pUcVcfQjT{F|pn%H9ssL~NbwGn^`9y`ql1mo~Iqy<9x+mfON-p#P3PkmeTbmyL4#OocF9kBC#BJE13*lSeznMt7-DYM?!_GT1?*$osmZN=;{BT(BbmT{MG-iN<NlTsi7cn`+_m*Ufl(=<g6<`803$;j&b2a;u(Q*5Q{#3i9TV`RLNv@@l>Q{;YM4)zku4OeXoS+b5j&v474{X%_85QR>E*DbgBBh7q3x(X+`Gp3nHfd9-I4o~i>u{MLe9IM|r3YtBvM`AMv`HtN%#$BP-I1;Ly6~|}=mtVwxR5lHi&E)s6>1?^AlFf(`kiaKSXs0RWxpa-Q~5>RMNJB#09%G#D@%7#k)B?Co24|4GdYyaeo=|jtrQ<a-tJ7;LZJO!e{7krEJcfn9(iWTb#fW#Fiw&)ZcBRPpZl4Z4+r8u--19!U6c<M2sE{E7h!<y<K1EWLsq5ACV-JJ(bS_%U64_0IFj$5{sZ98g;MTg{FJu#{O?Hm?si(Q8}pnk^w5%2M8}~JwV!Dg^yOI;H2j-MCNq_@7l<}^8~2+y$Je1ue@IiN`bz#;1z5i35q5(`cA}Phc|+A@pa<;G%=a!f5c(zdkztHy&6Kp3`fhXyG*J7%w)U!}--=iriYq>W>1OyC)6G|yZh}eHz2e(s9Won<NB}h9CyM=PPx<q>mb4{C#88vg`p;7%$?nTvbC>sx!%-4G+;Aw{05Nph^%j#A$WozY{tJcW+0;V6Ix`443l)bYW$0A4C;r_4wi8p)zu}=fn#-xAu0bkBMdFC}-We`P{N<%d6O|T9)2D=R3N(VoF5UCh;7^>jOz=DO>kuJ^G&=cXsBoWgZ>N|iS&o!eX^c+&b(vc?AdAP-fuukkg5TNB)Q*ro;B9}uVCafBj#~BaRHlcUG%!3G>;OagGSCpT`Az)Ov=P)ZaN8<3ZXVYsq{R%_3Nvmu;%_icTm%Ujb_AA7q%s*f7{hDZx=&8gu|L%pAd}sLWZzLY>~|A>9Y0LsDZLoGJVA+}`z^q7`O9+JSc`JWYgW=>FJsv-hlXQ>om$0kvuD{w)g%oKje3z`hy}@7N*D?ZLEK)gBZg&Xx|a@Ov$|>E1hQWE#)M%4NCA;){G&f`6Z0{=I$m!S-gpj8>)Ws>Ls^6i3r%7JFFHL4D#B7}B<^W4q{DJklGL!Rp?Fjfi<pOY&clCWh0#mRs5Wd^f|E)96mB+YJ#lt{76ZQ74nXK*S?sdd7dMcJai^_=vxI5f^jlRbuH`1%+LAt<1~T_Y<7avu!z_rbvJMtaJ_7hQj<H+=c}HTb>1EETCa@yyY&-`3K~~}+>mN@y0jaGDN(c-3TviC9OE|PZIzyLZwKUK<J1LeH3a3sdPwo$3bmRM*V76V>*PTHBs2y-xM7IuV8+7rY)?ribR8<3{!w_P)B<_jMp8h|-p`G``<b@pQH*oB`Lm7<^%NXAC_p~@{hLp9f3a8peMS_l>v$5qqN{eWx@e`GH$D#O%Z0Z)bf|!@SB?>ABlDL~7!;muK)a}0vne``}c$A2Yy{D1qhs#_Q00~>-l1?GxD6)bVQ>=#n<)e>X!eZjG=W<^uw^{%WW!LE#bp4v;%+xw?MvH9qVRfw>R9>2XR){?-Z{Vs=o`taM@%mK*`^m||wBB99S_?0EpW?1!Mv#uBH_hF5E4?7UEE|1NbuCJmzfiz^|JsfKJq$El@MRiBpsZAfShZgItWJ5A=hj7)76#71^nd&6(Xy=ummF*|@mM%qio6Nea`@Y{a$wD3^i`V#`%(iCD^x22wkA=LR96<p_RwH`VtAlo5W7?g!{ARMa7BVAW79Vvr0Cj*Hkqb~tm|R~+I{&{&M`X+aj$yj>)Cv`Cl7B_Xs}LSt$3Q=l1B21B7gv2-E;X%;TQ+|oeREqy0o%yYu2kFROMuAtp1*)h!SGG?t`0&)r8!(Tu#=9V8}kNrJshdSoMmd6&(ghvd6EG%xVZEARvGf3laLbrMTZDbnNMh1w9x;z}H8J6E;T<qR`%Hg`JydPYqk{2bFy+c26NeG<(W})nA0ji$7qmtAsj0KPR0jFTfV6WB-*_Qz;z2t!B8_0!-4XZ-KL~%I{U0Ai=H<$8pt9lM^Rz3ll4fRaN)50G5@NpS|ftcWQMexGd#MaG4ic7+}_M$!;;WIA1xNxnUJi3m0hH5M?Wu`vM5}BJCwubT(z<J#kPW^8Q)z=ok3N^f<J5YLm1G&V{Oty#xC<mCl*OA)182g2Ugg3r)_)m^XMy(8kkyujB(?aN3Av{dYRf@%Fv2LPD>`jNWPPOFg0;Xb<mvGsFJOJhY?Q$rMp`Xek(yzZoiT5U^qM$i(6N8NPlg)dL0j`b6l#=q%Y44=D-?+`sgs#3GGh4uLtuJ^FaAhc3?VH|_ildQ&yj^Sq+DSWFxQE(pF-;u#(^MBftV0=$mAzeEyUB_P@Ax;><|yrVCMjk-Qqh!~JZv0zNpbwMjTm9uPk>48aeQ_zAehrvZI0rddb<*@LM?em&W$&(vKb1qM!h|@}$ekh3za(Z@P^m<IK!*8kCNc!|e`YhkbipZw{tkiz5)ugMc?|lh3F63@yb4Rp)p4^1F9Y#E%-)#oZhlkTp)-Dh2yoCi}zF7^HIp4aKV9Sh%#fS9oy(ICECXO_(me0<W$FyHpCql;3$o%AstzY}5msY7Nk;h_1N2)uFSt{7Sz@8|7c|K995th}E4O^@G$-?-~b3PE|r`NMkoFlE`A%Q%`;IMwhYmAJDzQBfOiI6wnW2X%X1a9KflTb$4*NG9#YsLsH>Wz4l)dV!h)qwbqe#u(7iVPYOL5%NcyE|QAX!ol%uoF(<>H|xklolP+&<j;YValFlsw*hY0Oz{a9wv<_M8G8?`U-aIqzQ!(1iROe`1&9e>>7HD*s_z|LA<GWm5v&90#F0^P^;1K?}*MFezyedC+14(Srmd9((=Uc=L@bp_?iOSUDYKUqIwF&ZHe7l4YkXD+y|Zozi>0&_4m8<1#c5LfS24c0Jd6ICNOmyAOk~L7*qh_3f~cW%B!lWePV>}$?oo*GBIc}2}EF^!4d*a07C#$0QX}0fNHI5O55FQS4!tf%89+)%8~0>tU&a5fsVyGak$ff^D<G+1d~7%>O>(zDCTVP<W5w=oY(Eu-*RR}6=?HvjGaw_6)R_zppXNf<6-d6-tG5uJ{oN~_330fWwey`MsAqYN6qII>E~Zdz3H^wcveX#erX-Ilyi1pjGy9uS}nl4FYd4Y?$Q5#cN>0X&6)B+8i@It<f}vwjRpNO2?XQtm^p)zg@SUm1^6}YMa$M_3dN-&ijz{a*so*?N@5{@l0hVgt6?mPEVH}=G|D9NNdXs)3T6^8(Va~KRle6c>2!;|ug_~Grt?xsIT=R<wm*+@A$&r($!iIoEmG@+ZoROh@?*$(yyyv|bXDvQ=8C;u*2!7t`lE*VEa3N$7($)T4T3uC!YG6zT9gDy*eRxv9&073P4(Fnm2!OYsNQ`J40lEZ;FcPoEtaHFS8QCZQ<j9kw;`eWBETpGeK9r>8=4jAJMiF~VUtYSH+Hi=>Mq($N-A`Y6DgS3ce#kICdR|9A+O2dElDo}hFyebs%Bsk;HTPcS!=ppph8!`8k`!v_bygo<7$Cg@{yAK&!2`4<)5qfg!5b#e!u~Gi!pm-oK;+gZkMEljp6x&(h$W(!=|CYwpbK!M%7b|is49W+4NOqq*Fi}*t8^nksd(V^QxGgICL6uIo|@j>q5W<Vz1vXvp<#zJsKNpO64fSKY%89xx(0L56r~ZDW=B@l>;O~K%u6PKmOE6^9g35W)*dW?V5=Z{^b0*y84Q{>q;QVj^tCOz*NT&b?Dj)DFKINGW+gXMcVF$7<S8b<HP(DkfefgeXwl;R<{xmo-DQ1ZY#EK-4Zubp$Tmeach%ZbVWN#vfjQ^S6{r}7L+Oz_&~=jzL5!oLO3N!k4Q2~a{mTTiYX+FZFd2RX-u?tK+G^z%UT0NPT2z0s(K}Hj;{mjcs6*gj+;#`Gp*IDMKCANm|^B`w^t&-+)8HmPmO9-<wm2K&RE2>pcup)Jx}DSdIW#lQe0Utn_8T9vA`GJdzzZyqq{AXy-RhfAYbL6T@0BPm6%vvgj>s)*Ct4I^F-|@tiJ$~LuA`UAh=yjOX#l#8LAQutl4fw{Niq14d(n2kJ4VJO_*f3hP%YN#frf}WxW9$`hee$x#a3R!6n7nO-=ALaYt1$hi{fx=}ML;zod?s-&2^3Mv)agMwd%cu!e#hH>@VRcW+s@waCJg?0Tx5R0+?@Qu-z+HvmqHR2U}0C2>9Nyn?LWq$kU2ep|@qmf(~yJS~iZt5;{#Nm=uA6V#ATfX_LW>QD!^Zh2;*XaIJHEVmV;=;PHLnF;~rK9F!9u51{Hk-&KO{1D)?Ze-jryh^XP1kT>Fx=tw4PMc47$H8vRJ2RXFi1GA6FS0ROU+%bP`=OMA<|5lsII7nuYzVX$q!_z5><h@j@a{IiTTj}$Rk2HQb95;YRpjUQB8LiRc`@=BKce884JE!SfOxzt)C&oURjwAfVJux81w-rYduITS0`Pkhd7hnzUgYZnj|v`qh)MDVkb5xYqK-)DA%azev@Ysleb%XD_9?*fW-@*$xl>SOQiJYsHVEo{85TI+$WQI{mQUs4bb=E8EH)n=Ji@H+|Bk}3^sk#uh(!24cw6=q#Y|j*NJt=mV}=qP)(Nz}vmeQhKO?O*OmONpNd;efG-IV?Wg4TrVjUJxQo|8V4*CV&KeI*Isu7}v2gFZ6O61UrY(}iBWs>R(!-b~WpCE-^qS|cJG*AX#-W){Zg$uKw!CK9_czzUE8y&#GKU2`>0(E9~@t<jkt6K|ZZJ<ga4K#lnh{N<HuUn-%7Ig-Zn>bDe6;DB*)jxE~CQsTV*cC#Hp+&Yx*U)RP76ftI(|wVC5Zuvu^JYxvf}yw2<tcX|FRgArIz6{^oD$}}Fj@md3$^YRtppkRJ(Xd{_8mpepxp)5#oh1|$2cQZv8l7n430wRG7Ubc+~i!RU@_!v?}v&oIw?eXL?N+~xjrBvd<vHYG$a7V5+n<-6?UOzWSh-N+zB86AOIf#mEc;8u**W+jNh#_;&h*vBBoO(OR&ovxW%Vhh{qk#a@Vr3Zlt{KB`=3I!n5~<3Z?>;2Gi3x1%pHQzmaSj{23T#(w4j}ZR4CiCg$YAa(hTCMcXdl+<nHW#uIlJ8;j29t1gE;sfsQHd2!9HeO7u5X_{xrSS!k?La>55sFJOYbJ8#Z22Y}~l(Mwxg6Kd+RVI^b3~fZ~J+Ri{Vz5*6!4w`?#%=%Ke8eRNb%oXRZQb2axK%SM0p~eM0h%?miN}76a!pl~)szc`U_qgOCH7vZ0<?NB4iMhgYVve+Dmcw~(12#Q8ie*l=0O#<SbuU31b*{`aO;M|grk1;Mcbg7AC!@~5DDh3O_6-EMv_&1?$1ZDM`IvBcD#hVmCsIZ^A~tdM|ouz<MoGCNvxzSBt$k)IB@uDCZ0mEKBv=lW4h;(aH!_sPS;t`^Ir{L<mg;+9-`-xz9CnL6FwOgl_n{}k(r}0f0Ne@1pnm}+1itA7JzuV*f{@)vs|K@<H8Hy!4HfPq!fi%HcD*XSybO}xulc&fLaCnN~sHdlc&Dteee2%(5S$;uF?M>gN@%iI%QZWG)(8-lguq)Ti5GShb=Rj!s~g_22vW?yw$Mf3e^Z^#XWz&q+EksDbLc|^{vdO_0hDzhQJa!Qiir_fqDv@zZKLsVjBWvnJBRI(#;3{A{mX8Vt^omV95G)4`eMNc?I(t()GUI>b$*cwG53I1*A7=1n})IoLN+~#A|;0c~iS^K^xr^TvjO~tazd(8JgY0cv}mi_$NSMHVycz&f3mQr@yH#hirL2tV6^X`-`=25Y6t7+rpdk4r{=q?m<95nBlnaBr)rNF)i+fZ$6{k`BYdLKU9#e&2p{3N&^CIZAKSefzJ|;7W;d+rK-5AhA1fyCO-qCVLvIh!kvqJnVF9WhOZZ@Hr%C!--Fpl^w<}N4jN=Y;nr<u(}2Gk^j%LNM}`RxT<OjnhXuI3^;O{|OROwP16^%ye_MsSp}m|=0Sc6R(v@km1_01ofd&Em8sm8C$xF8Fv_dHAV&VZU`u#P+O;1%|{o_j`fivKPtSaIe2;52F0o}2f*i1Op%1BnZx44{hb+V(;jw68T;lNnUjA8l|Lhh5T34#T+w{spgu0Vvs1OpUF;QtUD;;jd^8v;yr&FI3_kOdDEi{i@t4I~~=Ub?YRz@x1&if(Shdm_GosZfoiDq9jZzzxCZVD}r}vM;@NWwsg%Vmyl0JraQ4Bg4o)J(@O9yJTHk3X;i850xd3-};NbObVSfHpE1u3*;llnB-Z!y)=quH=!xB;o}*z0Ct`bk^ttnlb5?gAFOReTd8OIXgbjEEFQ&hMi|lTN_ENd&#g4G1SoK=kjDkk4GS;r7^K8Y+^Z1|0)hqCs?zF#0Q#OOzij)mx{Z(b;`q|)beZd{jRJcs?e8hXt~E<Gj0}kq=V7h>&+T|D<F(896~0+^F~A!X0W?Jb24p}Au(bo>N_v@2a$GzBJpeiYVpznZq$#uCz~L#*uW+(+9P&bhc$3<05p54qFKx`q$~VxgYm&T1JQ7csgJI&E@~Dr6iKfWwDNpztW=w%%t09xQmwP+IX>($xuR!v$@27;@gdtHvpMQ)W3<k77h4cxJ2T?o2aDJhDjagyjLrB5e3_t5lJv(RFj@c#B;*Sn<Ygu^V6*XyOey-UHb@ScyJY!ocx9rMNEGO(N?W#6c(I)Dt!jn?kmyM?Fv7iNe)O<Zt1kFnl!3E9YGtEwf=B|+~NWqt!Atc1I36#0zI2)ct!Qv49w{;(VOppJLTkba1%|#<p?rm}hgmkE5OWHn@!U$l%32mZgfmEJ!lR$G~02`0Uk&=-}G)Wo*d=xmu)1T@X7$5{x_=P#@rGg+l9exP7`+W#mME%tiF&vVJ{!TzdpILH;xX5>mv);b~l>eeT{nvkF|ASsM|5t=n6PT#<gvleSBe6z7K#j(DsKL`6=JN8$euF0jy=aPO!>Nc@(dQ|^0rb)ip(n!;y)Gy#?~E&qbVRQ%2J&8QYsY85<y*pU9=K%RQe&ZSwdc>bk_xE<eTMmekr)SUu=@>`V|Q#Y1iLJ)z{<MV3ujrcMBRGPTf1J^KfPYN|J4Y%PldC69Z;ctMXB@2_6j}3RuOs_L<HApoo~|2EgIh8w@%|7Kd>TG-9+D7M_n(iQyIOpChQhvo#(e!BUcjfzMYv_Q(J;DV8MR0Wi;-F*>cXD{|%V7%h`D8$fbj6EwMcSh*A#CtpnoNjTtRtSm#lgQtTvHCFVgC3F)l|E^?G7+<{mO?i8dl_yxX`lDN@4v*&InQE+il#)m^c^Gt^#y;yOPUQ9QB67cfzp<WgIfA31$R~Re^3}?2#)C!y!6~1K2?Yeu5wy5jao=}_u;_t`iUQNdu&FXOu_+s>p+fOQTjvf@J-FO=N{&QqQp|{?J6S5_rVvL<7x%vSjv#)Td=Lp8|hiQOO<jBssa|HBq+*#IuQZR3-vhy)tEIgfntTTdt)Y!J0fpQlfuT&PPz{Q3Wsnn5^GG&_wq*^4R1(EjaSOyk8H>*5kVp11XJViOd*8P--35OMPeh3!yg}@Y&U|&3myES+nPqT!g32SX$=W{gWTQ{~yfk@J+;`L6Hmg=IFlkuGv=4{G(;SNr1hAr5}Hq9$RxbTnT9$cV&(ur#mheO5!H0QJLFjFW_C$3HNIvCRzD>V~|2sz)@X`Q2y4r$#k^K7Zs`WQB_&r{MRVt5(->X-_b9hi(4Kcqfe_M>voB4XAQwf{*2^gbNLnx#6n4}}&gGjd-(t&4^tCsVj2d1^bmYfm@zA(@h!vFabaktwEU=gjcB4zJ!JVu^-w9^9^-B*40znFvZ>;L%r9l=JIcQ+c7HB_REz$6JDjWf%w-%i)_|dJ2zPSqdf)V5vM2xuXv@#2KHO5f(z&z!P-`5lJP)?aYJ45m!(ZAo|qC&(ep<1L@By7~TXM-yZs<+Rsj8ppz`jrBy@%g4TYWI_vBZtR4-bc0IKugZ~YyS9z69MC9aIihGKpa&kkR&-Kxu=eor@JM%F>IUos>+QoCk$U=8^r`O#=syPSFCWi(nlE4$!(%;pxmjg3xGNiKj8Ya%)B|&B#GsY;i+P>(cJGIN%g;cW+gbx8PN~ov$apTWGV5f`r(V^DRynDm^%ejz<P6wp8@|+0@*qmUsnrzSoS<2Na;Wq3I2telb1iMugA(A2Bien2KJq39MV{docTXH&vE`fKVb<3B$P3TIvI{N0DSpjJ_pIM8Uid%yjrrwP77>g=L;o~+c{Hh<8Irl}i8xz~OEO8-ESlg;^r{{Ot$OyM>B$jN=3ev{8f#t#VHb!)>p1d~Ybg)Uv&C=g-y<Xq{vU9<D+iXP{TOL<|?CFS{(|uC8T8Jn*#<cz6B^TQZbO2-J6z_E%``nHK$7Y8j3RkMKFNKm22KP5c6ki`#(@X$ek>mMVIr&M+SXzuuD6p4-OO3?58k5EbQ0^<;e@BKXBmOZhe^G`Zrj>aSPL}{pi=z`^Ml|qBQruaQc(q$(I^L@JO<Eg^c&i#0D+sgprT-*zPd3eyViO1(lXlFLc5WLykn(4Yeo24W*5+IX%$J^F;B70SDcs1wg%?~Y)*`(0SpPlrSrzlKKH)_Bj`<$CY<`LRv$B{zJ2wM=%^D+?S%HY2oMrcX&39^q*q={YQv$T;%T;wAEhcR}+-sNKTuT|R>o|LV_uMzUE5DlEbpZ{%HXu)@Ufr;?xES|xWtU6W0W)0a6e2(ZO46aVplgOIw5=t&Y6lC$8mazIFOXy7k6B;UF=S?*-xp@e4Oh847#Omd%|b+`xELqYk*3{3F>7LP?C{u(j^Sq35f90%)!o&T;8=;!b_wK)*MR1NBW+tR6;!1ES%)-sNKa$thnP!y;HPwPbiA_hBc*U8ZwPrahsLvl_cXCmc}yXkmM&Z$6(8UHyRdvSB}1!*3|KkNtGi1l$A2`_$Q2jJ<*GVAXaVo1I<y4VxTqt_0D|UUN@neveyG}<O(ecMCH7KEHH%Hx=(21#J)ylbR-;Iv{pm8MG>$g66;``2MeTDSPE5Q%)r5ZAxK3lGx?qhNB1;D$<@TFyTd@T{n@8U1K2joPW}_Caga<kG2$YRqWa+++j-2Ig@YVfZ2i2J1I1nX3TbwJ<6f4$P;^!APVlga(sY${i>`FKwxHM9bg*HnBp$S$=@+p-RzMQ&FUG%AeRaK*LRyr|<ZKm8kKS!0C*}(U@p=<j!L#ETSR~7^V)N5A*vi{n{YqR<Mg6z2^(p|M8U5WlvTF3_!Wr`#_DJb=2wkec4sY1PJaq{@)_<FW^l$Q+yvZc(90J>#>3k;y89VB678?^%f=LEL^vH-FGmwADz9!MIYh%(5&OojB)X6OPY;$9<xXp@nVgrN~LP2#Cik~VxSp5LFzQez0P9YUi}CRHxf=?95KG$X$VDYOxE5Fo)&k`6IJ<u}NyNI_~On_1FYctY%1`#6pDMiz36#GmDjf#Z=r?AQc;*Ec#w5!F}}%gs^I5fu7VCEWf4rBPFu)I_GF(gYy|08I#*`N0jvT2)soiiM6k{;HvEnCiv}BoF(;U*wS#>eI6WN_7cA6D4I-J!8&;ydB2&$>uIO5`s>?R4>zs{IShJ7?v0+A@_JWvQ;#!#)lD3%+ID;wesqO<e)OmW-IvD&(SK0$$?`wdBo&4W(If!(QrfexHd+oh(^X1u3_4199aS8Nl_wUa=}wm#UV*!|FhRo0j9{j)<2%-v#HoGlbN)0o;9IxGdkaCp3qUSSu=>E8J236)9|0$DH(g1j@snA$R^dBB(zcyq%R|>NAB29!^4oez48!Gz;4<8ubwaHpyX6V<7VfuFU~~y<Ql4>><-e1(EQSpdSt<By{KrE{hx*reVdY^<jx40<czK$GYI3-OQ2xqVi9N6n9!6Xq_Ie*n0s``>9T2fERxcbhNxkV8`W;&Fx(Dp3Mx$YQvJy5Fxp9JvkD@oBl?h|sT>tEmi#7$nA|2sUN+o>%1r1a<?*om)NGx|YZF%WiXyC1c@}vIYfg}lyK#NYlne<$x#fHnT^_s7_$GrA9;-u_4sm=N;D%NJEkL}&Xk20hl)Ck#OQ~Tp#d;y>J<A?ifs1(Ynnkdz>1i{{bi9_|4`(Jt#(?)A@GJ?l&R&mE5F)*}ZYrxwn3*l9*z*NAj+19`rTNcggytG4(IfMR-w6RLpp|cCAuLTx2-S;DGLxzEaH$b7$~<pK87+4S5vq_Tr%7l|bx9t6C83UrsPvd}J}hxXTu@khYs4GR2!~XtgQz2~>4Sn03@{5xg%jecnAHK(0P}*tj)-_nNdui3F-ekP4SW%ya0EeY-(AIVpzwK4z4fN9qJpgkFUn0grYXZ*@Eu`8Fji2FMv?YY5=kQGeO*-NB98{q4ciiNbR8lTiQK@)v<p3^&$KLor8Ox+%rOOlb80Vy#CXQ{Yub;2H+$SRDw^QlC?clHLB1hlj?Y?4`!sPft^8c#a#cSnKWg~!bob4`NJdF}!GekP-V_abrp1hxJPI+HYB~PsfZGoE>;(Wa+g?{jKS~E!SZZpX(u6n;a=WLA()E$WifE1fzx`K*9Pd%_6>Ff~n!Q9n(9^ns?=ql+ho)WY5DI!&+iBWS!4D3da?8L<P7a!D1z5U%w=xO?(VNxWYo4<}qtnm$Ias=x$0)f(AOkUA)c=p_wze+Ky5IH9dCV^<O#59z0~CEN>5Lk0!Z$x-VCnG&Ac}EHUd0?hf{1N$D8oNC#7)2$x^)Iq#1}G=LiV1vU3AUBt0}v3?x{g}bWeOePnGu?sf9H6mO&!+&|X)h*ovZpu3wi6sHn~Bv@WkDMDDQ1!DdWv4}ORPLCvrMw~uD*M;!#$KM;YcH}*^~BLoQ)Yw5wH7}f*au4`SfWed+}6xsck0v8KYrFC_NBd^VV{hk!e4@dgPUJnFva*Qv|pG{zF7vSN>x5j3m0%Fe#f(|oM%Zvso&=q9_R|Gf5UK!~rBKqf!!h&<J650$rgC~8*Tv8?el_p`yPY8c7Dkgc2;rS7Rl==tdZHqqEir@k~md_`?Ig0iSDu63S+kDWULP~pN<1dq5gTTN8m&JKxq*g>Ne(EKiJbfsJ*Ll1^38TFx<R$nl#X8ADFOt2V(a~R5>~4WTQZSbq=1hlpj$L~GX?shZ(MF2W-qodhvMND&m1eM#cQeM{B&&XldpjbO;N8X_v0zKx7?3e@kM2^-D<(bjY5z}sT)_3Qjsj(Uh|MU1iGo=WDIB@Bi%{)~??CC)uJ7tvH`qSdEiq3tZi*#%<k(s)lbC}r$GM=OcI-rW?B+ByW!_);sbhTWh|I%>0_H%EsKu@yk0&n3qy+k7V3WYY<EWOB1OT=nOXX&$Qki=SbMCGK9*n@XZ6RZT{rId4af}+@Vnr|eXQgmzZf!r@4xHN5148E;J8Z|rg8qzEFYDBx=nT_JeSd<@#)?`7<7v>%OmR#R85gYdd6!@sjU|%Np#aM9&t{`U9-w$HC37MFfL|IqUC@8hRD{=Oha{olJQ_8BFl#ECZ%j0H`ySt-efNfBx_st>eI+^dw9e)-W?8aA%eKY#H}AJvi@gHpoGhjAdaMiGPRru+DNJS&0+hAF%#59$g}*itj*%Xn7Tct5Rk~KjUKSsGsI-G!r^t=@kdC3(*=u5!;F!`d!0?Y!m8-sm4jT1(w>TZu?)o{rNDXS=fPnze`^z92jXMnAc&0;U^UR9x`DNRtnfen638m#3#Gu$z=0NiLMjx~d121zq8S}-YdbN8unv&Z<cn{Dd0?PPrc8eCpEY7L25qb9(lAKMEaCMbiA%VCc0V$*K^bLwe=WlNV;uX!f{&!bf<aw<kK>p7crk1hSVVH)KA-bK&1EshCd|J;F#V>MUTTEN!J?WWtg!Gv7&<}gb*9tcy(|0sgV0jwpfj~rkE6AQdrFL4l++?~$0K`pbF5o8M;u%=B)Cq^3L}XV4vH-XVt&3C$qom81Zz)DDLZaysWM4awBc>4pftub2tHvj{I#_sU+T_p%uz-3}CaLi)Ai^aRbcE*(CP;ehEZPyP0PkV`iA6OKxsclDKb#~G3-3mt<$f6ZZ%g$rv1MirUQZJ1=tS_wk|CAd&Ltah-6evpGjJVa3AV=|zBW9dL7yzUboyT3>>V;F6JfDDjCe4~(KjLK%4qd)ntkRb#)-w0YA6E-A}!F_;KLpR=6)N5n=zT1;fs9d3Io=1>6((%{&$W-vOiaR9dtz}S?BT?hce=A*q?YFPfK6`w6GGo{vJDEsAx|BP1T|Ff;oEI9J65{jJMkkxZQkydxwK7fot1KYz619C&)lq#Pgm)iI>3~n6+RA8$i3)@bgW`i>IZJhl5E?*)d!i167p^;Kwf*Tk#Z0&8qRRXF8S7N+6ZxE-=8n%*Wacpc`4`IgHiiSA24AyfP3{o=1Z&&@CPYYnu3lU{>1BaYk|m2Z%WY<1!;1#I>C;v`d5cUL}J(?P*;0-D-#)C(hMaVDKz(O<4QHyt74d?#QF~zFm}Gbjp;K3nSfML>&_-+Wk(-1f9%wZHq(z#1EkhKGbs)H`TU68qG-elKF5@Rpo~%&9XpZSC&=7mEfG~h9#>SDHTo3230HNE#=|=mY4YVDoH7Vb{uTf8v0@tZQvDl#{%A92DV69Rag@}8c@;{!LLfQdI0t*3E`b=XGRTETp$&QO?Oh5!6DW#Y@6C8I(btK-5XQ=l?_B@N7gcopi1n-pNT`ZW=kl95i14RB(P1n2Z+5#5#F5b{o|X}6$@2+pUr2C%TUY!4s`1n)Sc85SvmgVZ9(?=yCZ|%wBBh5aPv)`K~WHw$O+stk{#Q*80vnUw}uEi!O*?RB}o~5K$3M(WB`<jfbn!o5(4#Y)6NGW=-PBjp>z#w`g9NK8>NoEr2z4UBKoCtL9Yami__xwl!nc@3l^A;S^(mTUt-vz&5i}<-W>oE81c6FLCs@bsN-NEioRh8uqd2nPG(&cY@vY$ZtDx7<3UG^E)z=~;%Iiv+2Pdk8pAA`Gz^P+jhO|onhb!w6BfNZE;jO)2K)7gKMr63ik@cBHdKT!PNL(Mz@krI8b;q@1t8*E-|}HEPT&=}w`ZkpLBm_m$-Ey0OD>3^w!MYxgS2r5AoTe9dSJrIP6+Vhj=Rd?vgSGtO(eSd1-}-nm~|2=%!Jxs(V;<IurI8~;XCL<hhG8|eF^fnpqF_1O`P>|?VX<U(Eh0eF6Ss#8-XY8q}~6Thnw>>fXVusyP1#G(PF<Z?4s>^2OM=^$`lErYQYo0eb}I0^6J78W(aTz3dW5GhvQUnplR=)h)|0cvzp}OXHR|zN9Zynx35JfyY~Dw%B=p(BOLpjM*uxQWfNVwmbB<yAnrW0?P^Dh7eGh_<Fd9H{mP{Nvs^IF++{6s&wz?`F=R;biB%BQv@nU*?nkVXl@gP<^GK19krXAweSz6nDwkpjF2+j%1l<zxd;d{7)wR+|JEtybT#<l1HY#;Hl7RPtie@?%sO@yJrck$-JYxEe#?9aiYOn@vs~V0)t%6@j8S#o$w9mQUFr1PAF8?Lun|u{hbg$pD>+)Gsxh}=HEcElr9i7Q$@hWC;zD7a4ugA)o+AC*JoLI+Xi;LmWua&XXH{-DKcPpbH*!r$eh4(nad=Y`Il-{_jmbq%);6My&bc~w=8>#A>Zve<Pz@%W=!d+B}fOWv}JAmMRs!d9)XZ;81i5i(|jzOR9BP4xxnsPu)abzU*Mrqa}W7&aufowBd9pqRnjCia(s!aN7leGPawYd91Hwa1;O#m{<mJxC>+W?_)mE{JsA0Mxb^mo99=7%LnD3m%yEM$;K!7`eBpd6JImQwyxz~&lz*>c&cH9>R3ZTA7^okAK}74~XYg|(4xxoaSfDU+@th%J9JjE{84WH#DikS`rPO>;lTtpTL@594Rra3xQsu$)(`eNxCG^FSZ!HRLIRA&VmO`ty)$d|e&;miA~Y64iLq2F$djo>;T2B#Gv(2LXxR%4?a+yIaLX4%0t#=tIi*l%2szqA&ypEMM0@GNXj=)N0ADfVzJW(NX7WwUC6V^%)(GSm^itb2Pn;*A2x^mh`o{*sN|vms607&xLm1D8d)gUvEF&hJ;EI9M{u_l1EW<N8fm+#}n>Ix>{1O#6woViWDf_*v)$P#LIh^EL*X=oDYN`0HnNf1%G%!mDE>2;&<pxd!iBRjz2Bi-IwOZm#^|$^Pxetv<2!i#xRIwil6#Jl94w2BQ~3|;tK@8C^Mvi!_IM3bt`B8KZ&rR^<i*7!luTIZ)C%Td4@g_nrdS6VDg^+P~K+)Wvd}I>2AvmGGgf${0G=~82!1sN)@>?Cb?UJEuZL;R;viv{}vqJv6#SyWV!tyLLNw@hV8a^=Gs3fF!qcm^AEp<;#iT?-11>>N0Q~CsscXDWIWwj8~Bs4oZ5#3WB|0oE?~$61;+~bpV0Xpsu@l;1#{;Cg^Kh>1o>(fS!M}~Xq%HK+~9`w3fc-$o`QlU8yWgNT-;YHHu|mDZ<iU-C~;ai?w5h7l_Zq-j)TEC18Ecwy1z6cSx}*I_loOYCa4m#j&_?sw`{fs?Vd_TCI?J^v$K$)=ZDLEkon0I`V(_d#@Ur`&jsKpKZGr-&*`VO%bfu?Pzzv_y8p!UJIrqpWOy<}wUU{^k<0!IQ}GV-C@BIEFG)WE<(l0)q<*hm?x9Kw2CB^R{OKt%*Zc?mSjG%<;4>i9b1S>hZvsZK!a@R^t4h(83>8<B-#b%0FdeO{w#j9;ZZibF?GCHc75nalW1PVb@iu6lIQhs*`e9fODMe2Wa+TosF6k|3fgcc9`&af0UyYmfIYQ2!w3gtc{3b}TCrcovGs87R@6Y7etnbDzB`V26hN_go*Vyik;~e|c)nVD;58N9EQeh4Yp%*7VfNdKP=F_5FOqL{CI|QO6H*!EAsqoOUu;>85as%*T_r*|_r`9AIk8FFIb|g&w+j&u&GxMxG%<ABUWxM_W@>u;O{s@nd!i0>3O8M@GZOVJW9)#WPOoS=kANL>lg+c&?27(X2`4UQq64c_!n99b_=Kc-kA*nTg_7)4sVj{ePu0oEXogX$P?VFHiQkt2RI}g=T*|P(%4|I;GdBUCu7oMP*lw{QOHL3$O3z8eTatpD*+i;vRI4nBL`Av5~RkyDg+Oh(|AFkUKqPGy^M#B&5L^kNK#JGFI4p?JnQL>9I)R-@Nl>*co0&4agEkp23hNulhWoV9nUE${%7i>?b76u1-)_#drt6Jz6udRVc8Z>oO5i0!TwVN%1c0tD5LMwY`<oD*vL(b)A;Q7Geh0OxT0;B>EKh$l$>JJ!59GW|3B(tV1nh%CT^WJNU$I-EZ{zrM%-}5|cLV+LXf!3rc5AjeDSFBY0)%v<Rq<8kWONr@?xHhiRIy_9Y8M(ChYZU+K!@~mxHo8+er%am_|CEwi>3C?6;DLoQ|L4D~J|VJLegg>*=;WaheanZ00W>)L;c#qZe+ugEPtG~#EUoo?GW}@})$GF%eQVf`uB{N2y2QM1BL`XWZ5#gJFnLhF5tWhq+sF@*v|aAXr75}MRB+im{yI1iCET0AGfYXP5aH@T8B_*OVE_#d4-6clmP8UNftWz@AaQ_ctrx-}0s=^S-|xKjT98a=TV*$ROdBF#Afa%ldox%ZMZN$EBoKb5#f`s#P6!SXG;mmG|BKt&OMPbGK>`W<o>NwgC0rZHJ0l4F2ZRa|BDDQWmZ<+Y@VMZ}IcI+mxD9ha__#K$g_Win8AqE>27`PJJop6<aBw`h_K|>&q;hFspIX4-5aEXn$Z+tlfC&f(1*aaUJoMuNhXy17;mBwY7}W@p2h&E*S)(IGF$)pgqnOcO!@E4tA*p>^UxKy>2FDZsdaNH){8US)`%gfdVhfUoD}8?L_XrXwP_PrcMt-F-su-U48lZ?wh8nul>U}vk($eU3T<upmzuMd1<ZOy-?$RoLh_oJ?3~Oo5RwJV<wU>BGktu!2F;mRxfeShS0S7=}0vT|Ca8QUKfdCNX|9_wY7mz>z2L%ojB=4JtBT5MXhX5XcfeAD~0*T{tCVAgKsy^peET770Fa5ugT1xShw_3MRME~CC?TlR7=+=vU`n&Y{b6TetKc&-FDeraqc>b0DH=>U1-<Nn^kNz!&)UA8H7)M|It*qBEt@I;0y<++E=fD5OmfC3kWB=(duYIrcFU3*xxLRB3onEiSPcfZQtzV~mB<H0b;rp0Mm($;8Q^x!}zlLcl{@iHvPU``vrVG`w<0VgWZ1{XWLM=<u$g?+oYP8tJJR(ZeM_rBdq`^fKY8FV-Fo-(|Ivj;TFc9WA4l%Deb1za-gJ4+ZG}J^&J1p*L95Sc-7R{U)B*SHRrb<_dKeBdR#aXyk<aLNc6P30m*%2w`5#mvFm_3bahgg>3ARB3oQi)9&4|&+A1;l8K3V*FimzGmTHvX)(n??ij2SLWLchYW-KR$C+s_@$~UVWif(v{kdsC@rWrp*?O$z7o!lc?x8spt!)>d6GzSz3EEJXFYZdi&`pb0|S2=A`Sxepu;rjj`uwv)RaG(~ly(5z>go<<Gmj&WC~?A<WW)J`X<@Koz7pSMp<FuwBlsL2UF(LODYWPJ47WM`wK2MtAN`86TZ6p)#>UKeCE(jJ$3Q8&c18I3J;=JnOYQ@bXlXe0iR;JTF5H(jv&^?GVfA_VnR?+ZUIQ6<)8JxO)MSwR-+^rgnKemu2x>YZw@9yS+@Yz9w?Snt<0tTQ$=axdUT0VS8w>;Y?tJ73|_dkuJT{iLp~zdZL5LT$Xfo+|_aILwzVnOBh(AgrQIrMRmiT9*4nAHNmKudzkv6IKB^cdD`-Ht1J~q15u%ACXC2rXPzL501+!t)K%kqcSe{k<cRju@tO<N7Rh3pg=-L^C<bE&GF|Lh6pc|-q{TYn(1M)qT#pm4n1NPjm<0+XB>qB`VHs+oWiqYN5}6B7o^UEI?|QuvaZ$8}1G7Z|b?#2)bOhyE=S{BV2nyn~k)x5IA2<#pQnIcLv@#J63tF@95oyx={1{=b9wnA|LPy4h;t&+g8AYXsOYLKpa`t2k5nWZt*1Z*=i3ujbl|h3BENN)K0Em>f*iz<CqS=TxFrXb8L=ww@0=7LG*oqrCNE%#T&<8-k1{@$k=WBcv8A1@XPBYuv$k?kmPS@yTS`?+XhHXtiuQISwvAD<Hef_R0t`&1mQmF2^QIBFXccn)MwYL78OUJp$ZQ7piHTGie+*yNV4*kECjjPxDEB2^H<}~d-ggxvUjXS7K86)nZWZ2%dwvn?`+0mN%)n+%wacCJ#08JV|<|umgDADGCP;ZQQJTpq0neB~|h7+}Hebv~OcLa=dM#(y4T^}173v3lONL_jlww|CNZ#>$J6IveYQYMN~Gif2t@+RUVbj^YRAo#9qfz_IY1q!xyU9WX48fum=7{`rILEWmm;im7gt+V9#%>t_q#$^M;B7(|RzO06_q*{jR20NV#%5=Ub-pAkcm935jgHog+Lss>T5khm>v<pI&JgcPfBaC?Rv$z{^hRtFlwV3jxku4-o<$|+$T%~t96ilWfa?0d_1zMhkQ5yQwX}i>|p>RYrPjJvE`<1XgB%BVB?x>m8c%O7lOks{_kQoLNG-oiPe)eAI4uuWs6FUPQ?fy76y^jbudgC8;w)}t0)&5F%pTEqaJnCv}FkA0Fm%H8|!wuK?{>J=i&e@M|-dEk`a^F-R%gy^3O^wjri#dsjp;#QNt1@zVsD+_oL*&ujzJHJ6Ll;3eQup39IvJHuUw!w9KT8$YDCbE}B-*Nt&T?+|-?Q|5#&;{Qf;~=Dz~rwnOR#r=($Esq6~jh@y3&=LbM=q7`ir%CtheE4MogomF|l;fM+o;t(b3rwwl;|ixq`0J=vsFC@o15R)k3KPAMGbUzG~(BJK>y{#?HXFkFty0yJURM=t`-iABqWfp}NUehqUQZ1*+s3Gm&;-jW#6a;*pzbLt{f}nLDF1;W1xms0`GyFBuAIK3!99&Q2_4d>+M(ny5)nsNVFXy@um?f|R8%G|)qKYmXOMlP?;pKu~Kk1Q&A7Fo00eDEaf4E64)Pj5Gv64+lA8WF{HiuYwT~nvBU3nSvxJ2rf|BQSmI6)LpXUWmJGM^+?1*6p47z!3BaUC^<9j7hzdymr|1+CHxUafk1Ls8XKWFSe3H{lj7(KAPQhHRh4EsfGiB7ksUO&%d2f%8Kcdo4AEbsv90FPM2<eBxp%GkjZ8C<Ffb;tg0yPV$rRNXWFj+YWC_GNOP4S0iIr)ZrdH{U?jvCC;(|?=rWhUr0|V5ois!08s{(WPRe2SyD_rHMs)8I2hg0>$$rLAp+Bj<SF4M+M8wQBKiztCObL~0H71Wfef5^vYa|GjA7|^obbxo2-IZr1t<ck4D31nyqqk0q3n+AdK0D=LLQl|s`rFs7%FOre*7tClYqASom3NX4IQjR!uk|Igx6euZ>CMnP{r$DD<naSSibUK}>aeG#xKoO7v_|`SKYMOK|I<ESw-|C*GPN#e7PG^ZiX&2^M7^qPcMNMFZnO>_VcX8fia+dQ<O@UC9nv)53_0^O)ZE+~<n&1R2ikhgdsGdw+O;FUt^d_eEWQdxWD3+0_xXHV^(qOJkx^lcj8iWV$Dm-8;e*_e)ufjTtl!?+41?G(I%3e=Vj37Md3J+$iGfxnSJkE7-Jg$Px(nyd?6M<Z=IixgJ@Aht-%uSV@;N*dv=6F0)SE)^#e)s0Iyy<1gpI*rF6x}_Ju35_-)A!g%De;W{ru)mt`n@OJK^wW&7e^WRWq0si*I=X7T9%`Ry}2NpkTjdtNJ$|U77IvwwAA9cHr-t$F)O5_hT6gAn6u=_b6KBGpY%mDIyWPJk-uhVlhONQ%`tNkqcltS^JIfB^z3{}4og@?jCwUAhY^?jSqX{@RRuvLm@TN}6pU4=ng9yZKmaHpl1^nZsX$GWu-OOnLrYc4Q3bTvEXhJr8D$t4000mG000mG0F2mcIv8syv~YY2NJ_K%l^Bv+Be#SWT3tM3Hh76HLmOv>)+?V1x;SKIE`tFrXFaPi<}NICu!wIN5n>_SWk?&B&J5o<^1iW&f+U^e$M;Q#X2K>g9LZX^h;Xu3yFerY5b+G#-lc_AE?T5TLmPr!XyXmNO0>kvL#92=zDxoSivu%+f-jL~>L8iJ$$Xi_>J=USS@SHacZdc~6SJ=mqGwQ6J-o&FMX50(%6d*2pRBN0JX$Ck(ZbdDu5y>7h>f!&1Yso4Vd0fBdrElZ1Z~Di4RU-n$!LM=n@+`Aw^KGNLFj>k5^qbDd3-sLo8%ozbM2lQ6$;&55b@;X;kh4Af4~s?50l$SKB@)nqwMwU)ET+Go_!*tC_yxC4||YI2P23ov;jjH>9`F9zJP!hvCFY-zI1SDrxE)Ar7fVBh??nJ6-g%@(^-gc<<>?JX^6<GKsSkK3LJ6que0wwG;xRriUXm@2={AwpAj*$SCEynx|@)HjEbe$7NuVu>>A{R5aAg8fQe}Xq!3hxx*;x;*I`?vix%vzVYt`a9&uvDrHIlb90J0}L)W>|B*xZQ-nHPTvSHf6Rbo?yOvYj{9u1-8#+}%AgZbP}GG3U}cD<6bM%!{-UNRx(jz=*gMHZ4S7UT99CTgpKyigVGvquPVP{QzbDZ|@oX?VR$V7N2T&;kQ4M7i9g*@(ySDNJZ(xdQJc5^4$;6aL2TjPY5F6nEJf4o#jnw1~I1u|F`mQ;9W_6-`+cfoO5<M)w&~5b``;6e5+)@$`uONT||x$W}BOjya?8clPvLnzX&68UiYg1QoC<GWeTJd0W7qx0rmRp-jVt9(=_;09i-h<mo$f;1X0w=8|8Vln?UwjwY%4c1HsnvAJF!<h)N?MOg&<%Ar?K+!@lmKbO{VMqw@c1CMVM;~u2}Z(!47q^&>6NQ&YqDlAJFhXsJLxDlGbE0uNy?c)L$=U?k3n}hS$u?HR~^l|CrhFegYr`#4Cv0GL$(%U1_a12NJUEUNGUDO)ZH8w7s7QbUO^5(v<1w3$EvClxq@@r##jjsnZ=d4Ln#oV_5ME`S$y8{y@pbLSg-1H1{NgGpTjml(PDK)>O=8ngiL?>30Lxb&(4@~a)OS_cwh>!a?MR`p|xK1W>U4p&NmG)RagK}i&hz9aUrs0}xqh<Qy#5S@U(}9wTpKcaSr_(<U%mi%^hDF!UVmKW7u^>^zTWp!&(NpL0H9jz1x%V*4kjxx2?qlZsK%RGSp{Hh1AJhbsyG#$6NqrN+*?>-D5Xoitm4Q35WqmtPR>k>r3M@J+dAh9zh}1hGrpdtM2BTKlqyq5*R4R)|`ruwt-*Z&oOs{PVS{V^FO!tZ@EJ?YTi?!?|yfP{|P`G#-x;msoSWqYqLb?;}21xRTn~Ck~JCp(nOLo$Liz4>6MB_iL?9_9f`G3a76K*;23VmaU`S|(y1yhV28Qp8ewzjN@mwt-VAY`L?LfE3A$JK18hGCjgc|4ZRx6w|o(t^u39I284qXLQWZiO==j@W7mf^jV3i(?7IiSM_t9d_s<#t$LD<LmfNTs*E9CG8D?>s+qUzz7<+5d<;5cYCMEBIM8<LdLTR85x!d<L+Gw*Q5O{dO$V<bs`~gnnh6Yo^!#J1h5hlcd|(7al<pmIroj2eUP!wA{4_dF3Jm&1j-J>UG|B?wOuwuVlHPwIr=V2IMT8OexZqr0H&)8$CB?;`_D#Iaz}<BwLEwztI(vVz$vNnB&SeHkO?S~4`pdj=0-asccqvX*IaH()Cglj&^@V;yb1gtH*UeCT8hXbWF{xkK*xxLG$Z?auEaq*9NVoO6FSvs^)4aDfj++T6GJ&Tk=66EACYME!KnUCc|@e5Z;|fg9Bg{;;UiiQkdQ?HWU=PK81Ib4%YXup1J|tpvHBV*w2Sg=r7T96I!TN-)IUTGMuzS1jOI{IqI(@UBDTvA3ezir5;iZE(eZ;aF<(fg=>{i0x0m+9hiynK3grOY<~Y(ovxjm?v+{a|WM+!~ds*MHX+>384bn4i<9k!Oe*=Mth@J+u?o*2|Q<&cNcfaNwq=<P~Xmbb^>{S^?!|DR)g&wQzY)tRggT9M>I`RAgC8YMNw_tBf#OZhfJe$MI*eF)OW}eo*ndWEMU8#*8;;3@d-stINOdCf$r8^rvpW(%#iaz%4p<9bN0l`Cyw@edNX086nt<yTCmp|Nl`{%+AYp9TaKX=zs^rWE}0orQ98Sf{uB6k)<JRcW~wBpjBz?D%YNaR9cV^DEv76>52Hr74AwZUIqn}{+&#3r5fQfg{p1HsDy>sXW2CVAAY3{|OG3?NKDbAz1;%VnwU^jS?x{?CcG0Vc%`(m?3%^^=TtqE;dsvO_&1tUujJxrF>@5?`?kw%UwXt3AOxX`&@d*H5S9=7CS0#ixS;x0whqtGcm5-yGwDF%&tb)N8(d2BNt3))jPku;~)u96jz*(Q7P{^416O2j2}(!y%-XFO;PbdfLM^FwCT^(1?>I5lfd}6ptBRJP$kREg~rBbkODULt^)P&)uw2TcTcW08EJKAff|x>wjfAHTmJREsed7ls0bgZpqQtj~y@85lGPe)yIO7KdF6=@h_j#;AXw2dlRdR&Ey$Q>!&$B8AdYsAV@kpI(zQ?UaX%Gt1y8wpPzph-Xouj8$r}nEe8q&j3ha2Vn`nuR~jpHU!zdMcZb^aEbpGnka|Zopag9&ByGo5V8);;bHvzlOXJDsWLV(%RI{=9{l&GL00BcXr&#kk&U&Snt0FdTWbHapA++vEgkry956k+uicPFE4x8CeRe<A(-^ir+*q%VIM6ndY{TjVK==(J#Eo1uA<=onov5Fd7FnaT<y{u!Y^Nd^I^Nt&e?{_VB(PjT0^4t2?tC<>5t*?C+ZYoYH*}kq0@%h;S(8ELoV{r|h=I%ExBSTFs!!Ch~H`gcKH*yTWb=Ee=Y#vn1D5o6tf{3?mF-6`4?!?c6pB4gJF|&89>^7{}#->=!Tg-|W8}D^cG#C#ooTfbYdt+%P56l=(C6!L<ZAwiGmGshTQ}LOcp9yjYlJ-n;j`GQY)bo%pIoiX{mOz#{2{AoW$9iT?8<Cr_9G23MVpO5doQM}{4C8B2Vi9F`dgz@~<X`9LVGfP?okMS}gPnVkKUI%?iju9Mg*D!vz-A;tQ+cKkVpsY-z8m#}tOWGOn}iqQAOqS7{I8wZdWce_ZupeqAf(3aE$u!6=n-b}7(rZEoPROXNx<Ecc13ORDj~-D<MPW5rg>5G+Wh+Bxm&h4>MH_+)I@{e9*)4cEy&YNwE@Y)M!}0ubS~2)d*Pt(95?(WsiIjw$*958w5Ath41es_yKo#blY8eBh55y=VV&hvX7D_X31{Pv7ciDVv@jiQkJ3B`HJ2_s89SRZOtSfpfl5T^_o|wCc){q=??m?u6p;Cc5Z%AF&j%UUw5s;xi9AOP5jjw-v#x!^?s<_aoG<NJXy^`t<@V6m+zaa8PqqxcEJvL*fkLrZ$Sl7BEEle9MJ!trJ&^#)!my97c!H#1c+#-*K|^1G{)uDzQli4YUiXG;u!>RgYa>PXmxl0TJXA4B(<eSK#b-@z3kRoze|8oEqF-Z#YFBm1u9-<g<17szz25{}!t>-^Dxa4ghR+t{>~}P?c`;9DnW9B4?raYCbXKZ--ev=vv9lvr%~94mgLBJ-(#E8qMMN~!EVSo)cOR5MkZq55%L1$>@TB`cEJUbzkc`4+2@WPL5S*MybA9z-w;b5+Cff#6e^0N@#1;`l@2}Q(tg9y_MCPKi)`OnooK0~1<vf}%vNEXJnkF8YYw|d1648l(x*3NCeLh%DulfQR`4%TZZcsOmUPk=34{80zBun7BRDJ_4$8|mzsSr~|aA9?Y7g;|TXk087!P7RRxECNEh(}MV+k*EXy_RDjXh|WHDu5k&<#wtqRN+xNE&QW&R0j>2%m84Mg#@UbeU`pXdNa7YNL~X}HC+WP_yT^X5cV}_lPcr6pQlo@^#p5`;>g>unpfa3bQWvp446USS*QRCxHPzU(zQlK2A)>coew5q#l``t3Iwg4ifm%KA?jC<>6<iQ>3c5bwe}tiRs9{Z1`8h?42Q&6I!qx^gUg2eF$w<iCe}g(4n9vHNdzdUtWIeGpa5Q-^QUT^KqKY%Lot5<K7EddNueo@wJhstrw+U#c_Jq4Kt{%aYIL=e`Os)7W=}Ucd-_0SKM6!8X1J+>iauwye>9@UBL)Q3F+HOL8f%75LUxegm(0N&4H%BN<|IA}tZi20{rlmG*)6-Qigf-AIVcZnyPZ52!C=$X%nGiQmqie{XT^H!TJT6pm4{QZ(l;{{?x@vhIix|fiPhb57Y3i8zDZX$iL^H%8n}&<6><kFm_9}I8x<qF$hRcXqh_$8Q`+JUuI~OQU<oI0RuhtGWhpNg`f7WEBu+QAFFrej$)X)BgHC*ZV9eSY^*PN@$-_`qoL~l#)UCA@t%PDk55q;282ve#`eX0{|1EfeMi`+6ZmR5;@*sQN^Y}3ESf_bxD=Qgl&t&U6I8qUpz;MKh4MiKKea!r=lC$&0*mu+lgbTHv!VZR^!L!F)a?f0qa-BuS9F{<d%Op*ZswF3Ja>uPpsFyb+lY&Q06W#h?7Tld}VT90J;q~2RWMQV54F<JIAdBVl93q%*kkbf)xPIMIY&})UNQU;K<ph<=R0f<i(6q;t<ODD3W2&5Jm`U+IS|wJo!|ol&R{DcxL7UJ3crGr$+GzmT4^nU}OloWxuRvQ!;`j6*yJ}S6J+rKjU4#X@V6*z0J7aC}DHR`pToJ_!FzXIBY}F59;v*Y;LYG2<Z#qB@8B5^0ng$6gEhs^}6d@d42^bG$PvOQV>y$BrFaZo(1Fb-5W0a%$`VawTJNpLnVmf)4^e!JDtyeqzb0>cYL#;6rc^nUkj-hJ0lEK1B7R9oXWT%kSA;vr37U`f2=7ba-z``z!^EtU!UPOKCP&(!NLYcTb$NNMR2wA*3=LSK!->ORBa2~vAL7aAz?=1j;>qrZhAUm1kFFAIS*cMDwBN)kFF6grc%!cC^uneLS0TclKPCi>jFsuav1{FN2dZkTx-$R8FCt6@2HZs*O99ZB$N>q>FZ!Sf{p8>75l(~7R%hjGQyZ|p=ne(v>^1a~`3@3uLS818H>e{9z9>pU^$}vLaQq+dn9eTUSLIlKeVmvfsFHM6XrShrAQtu7JSNyFa6Mj9)^90(*p<5HBcr!z&a!J;>pc72K9yGKbp$Q9r!Hdas%d|Z3*U@7|9RAkoI5>EOsakRYaGW1)9GUY6xG(%n1n*CcpJbnV5tar5lu<K^x8=dxuME);bjZDI#j8U1+YrcRB|NqZv{K7lh{ut6P?$J)WsfBc>Q(#R@mH+*)g3A)@uAV!kVXCgOmwFS$WsaUHT;V1Jp=a2PEIox<T*eM)KN=#mrl$Rj*S0gZg8^tsgQ@Fr08ZB1MahMF(TsVo=guK20)TC1iq|%KaJP#BCul*ETBZs>C}qN7e9~8)07ATaGuRF2Zpp)Nu8-UC(2ZcrSJd<Ot>Ce^TR97@Rktj*j`hZ;1a4EdP3Ft@g@C>5<q=GR0|>ln;4HhSk=VIgn~bQycKQ6`kGfSBE{H3gXGRlkYB|-i#W%0otVb$Xr=-1D+zm{T4G_(7Gc1BkHq1^+_5AZR9XKkF_i-1kLjKIh(JhKQUN<29K14)rS+c@oLO6$kBDYKfdF5-a>2(?#X8Zv$9aXQ&H7Ad{MFMjgli#3s2@qKC)@;QM$&USVkY4Rtbux>;8EY^pn)ZHwV#a`*rR;g7m-gASXo|Y`Ar#l8%DmYOC1N@ILz8x=~iA?!||u9NPYq##qoNE8>EEe{i=r~NuoOwtt(^vWzTV83%GfJOxKkg#nW*<MF1Jq``I5g&x9%a1DCkkaw5G*uN1UGjY^JHmZKfhw@=l5OerC_kCDFjW&Lh(kwM6sMy9&L76Y$&W6S~yn@!v&tnsj6!ssAKUg;9h%#X*SC<+YCgzA29QmLjGOAzp9N6U7nPw6zbyOr$rP+%H^`>`KqpQU&&Y4?;ikBdcu1Z5|0PlHiQbv7#)SAm`AODf!pRAYpH1_eG3KrfA;2`^iJ2U%!<407jpZ;AmDjWJ}Akz0)TF2k_|YolVP?}iay3bNk%BrWsD$MSKP`2}TDg0iQz#W^1-o*Row(4q$c@xfqch!nB00_?)H21v%2yEM6dsV9yfISrTXDh5F9K~9|LF-!d^HI{%#gtWxqyRxZ<@=2K#>n`C0M5{29F@pxSn=k7Autgtdn<}D5TWfX<eWBspFA9NZGpl>aOst+uEl9=mVt%HN73EiL$nBPddy1s;K*P&f`PIy%9~<$roS-@Uszvp_n&!mG(DUaD-!*PGhea`XY_v?$g9pI};ON;%m`C#olELV%Sn2QvTpc|in3)-i?4gKh`UoxjX<7x*C(zZRLJ)rz4FZEjNYP72-3+AxN-=xg)5=?>u4BkI=7O(qr|V(rZsaZAt;CokHY0-`5RP^IuGWmc)NAPrj!xr_6ZT-2Blga1P#wYWR69Mk6==626jWUxqY>XvdDyU8W5&~AlYfk(x|0VyY5`e|IWkhC9{yroLRtc-TpF3o#ciugb^p)AL#HxeT~2`Pk!QK4VB(n@C5FXv*Awt7pb`hpq;|1nn;_K|MT9Q&>l$7HD%T?VGjQ8QM|+<f(p&!O*0bW$0;dmu<g~8pTEQX8nu3iC(BEtUmPS(;6^wCbgZOpxs?zP_T2$W>m+?d`396TXay4m232Xwq?aNkIlnKU0e;U)DWV`rO^=nW9F%FtGvdmf}t^Keq^oY9YHqhaU-5GuatK640>3o9@@-f>}i^a{D2`?r^Hk5hrxo0mBvUI$JkBX_24tr!6G(FS4^_?(KL?y*^=%njE<)wr!8kf2Fm>No^Jrhn}7D26A{Z+7jzBMjNiSn+sp(_h}6oo?I5v~GCNkpXz<u50~8CT?Wn@8V#5Mj1tO(DW5qCzz^*oxB)Bk)afLdmp}Oswv!&0cJW+!Vn(P}=g>$N4ZW;z<=(9MBbqY(`q?w_HRmywKo%<UhvR8hO@qw+fEv4=J_-b}%fDuKnD>R<ll!t`CPNpe>g1@cL%#R&FECRq2KhrQ#TdiC<OU+?UTF{;haz6*{!yPXQ8BXW?=p2Y_3nKoljNLOdoV!wg%G01NxPzA(G6^qIi-oPfgyT!}}Rsg&}RMZPk1)XEY-fqdyEQKl=c&Z4^^-=z29$km+|<VkEt97j+2QF~U-EAiRV6sjb!ENy7BR<pI1#P46OI5$i&I*65htNBDd?)JvjveM-2<#BE(Qd=|;9K0Fldyda4J93weK8P7>7`eFprro=JDHCR6Hfy$(8;{bRe8$!Z6w**s+Q>~$>GLN%VSott1T`s+4`LL%YC8SEmR9_n#%tXPgJL^9{JUjL*v7_;hS&jgg1iMh#c?voumu<Habj}@Q7@IhoCB`pzfn5!(N>%fGqQK$3`2QM&sCV=6G&!Us(y=QsNxHkE78cRNAAOE&5@@)vc=o)^4c2m(}~{3{7<98#8NDLV}lmM1}MJ1aSAcw^GX|7!k(1kb3$SrcLsOxambygcq)knk>k<P+|(R(_h{U|vAqV&vqCzo<eQt+!n7kS`0tGgT>wjjY9f04R#ilIvnh+nWZHovGCvQKbTZXCkqn}LJzt#vJtgl>wu6|56ABj^SekBk4|yscV3Ag4V-&CkvmoAbjQb$M1L-%V#@o_0sTJDj>Nm6uPG<HgWU)G*1`KHsW^Vtd{?_efdsa}s#d50dd?;ybDc$<{N?-2<?e2g42Lr{cT_Pz2&2TZGBNnS_xG%~dv#e}#sDW~}C}c!+C*P~}%nz<|4r1W+)Z*ndoMRnQWN6a93F8d8Vnk6CWN3g*`;abSR&+Zs`-l$b?!+oZ%}31Z=OCnlo7EovFoM03;|`K073GyM0H)!?tZY5!;$tE7AQrLultv1NL$+fFvjz`TJ|(|PveS3#0B&D-HXt04EOL_h6+UR{ak9%aR49Z!DWblYRTaVAD%3w$++miS@FrCSBmL0E;ru|e8lH6zUPMj@?0&`07uQX?7n5a3(a%S2;pjNJ`MZ~1Hn+mgm!w8%^%es)xB0%s4aUWmI`-Hv0q{~aGp)lm%<AZ4N6vj{Wj(I1Eli!FJ~-Qwvc(6PX5ll~oO1>#4|$0!2yB5<Tm}ci<W*@U1WEl!poO>%w4O@v_;H|bLCv%mUf(sXb?(-MdX;8Y+<~umEXY_H{*Q{Z*wQ%S>5C&2lbyR0WP@=ckF&#+F%5=_t@%)!Z<{ZJRw-TR=RZqLhh<N&!k51%To}g=ara#x!i1@RLMgtN*y<Ab)lp57S8r(-PaA38T>8V<3k2#onr+~OK=XN{OwrCxXP3RfYNuJ&5Ht}L3LYt$QLBxfxoKQsKrGp^0T)PosBOC6zV56t*rTdOxmu;wpTihqyAszrMEgNd)O39NFg3O8gL6@(5@~*Z+9M1*^$-q|n@VSlGlU)vI81wSmv|I@-tnj!dT=(oI<t6L6>-xSv3CJ~-8HazT>?h48o|jRsm5UQki&ZA#<j{B;V67PoCn{J8=R0hr)(GLUP+(<?f!^-MNGkNTcx@kbj?SBY4Cs4#DpY%1S(vAa1KMtn?XHY0Nx8>M_^TbyLk~m``#`O*$!c=7UJ{hP?DW;gaS}ZOgQ94zBj-Chgyfj5_jo<9yK>MXJ>C&eL#i?ZTd&YTPA|ccqAY3jCVzj#$fQWqRH9DKqQrN-Afa|J&aM1n1FM6Ix@9{iaIq|j!x{uKKG8c9a-Z+Ovz0e$$01hx2xQxXkh^~g>L4pNlOKhDqcmsIw-n3Ho6p_Ny?)%D%vaudm@^~T3OGn3=LH5S^1&3<;Jjji%1Qs3RlL0>d(;r890^Ig{w?PaHF<xmSjZjjVtS#S7?{i$9r~mEl}M;U4^#_S_{F|L`lap)W9lB1ni!kI~Fu_eG;+Y;w^0Ui<}o^-WW!Hz7-<1ANN*`*s&}(o;PBFes}34#5Gy1WiPv%4qb~=>R<>8^sSb`w=!+U0ln=WBiu1kzdu5{;1~e;;j!9V5wFQ&NAZ;d(DV$L!B6D_e*J0=RBZ-iTE%K)7H;QzHS9|clmzjE$~Mxj5K*}~y*$j6w0<`3IYKFCN~JOC=T`#khjC<k_JiF4cc*%pe}l|PbVI{)?eC>XBNtl)9+-~Wer{-Nt6e>Db<rT`KlPDXa2p^oxJHbNLh*Nb%OK=>#`*M1a7QZTXsRBa?WqnoF&en+3O>jPJdEWD#V55Ez<kdg!<a&#CRsC&#$v=P%(4w~TuLM)E90#Hbn7>}!18btmytW|JEuIj1wS^*D}R%D&FlX1Qbd~>^3pDIhz|zi>Sn9;75uWCpn)fh*Q$Q;)^el>q|s${;21hqHrEtW4Pq=#x^)_x+g;aR3SHw><mJ2WypE?I*pRwOF9H7>rcO{4Jiu6Z^gTwkags<#_;wGIu9z=LLkr>C^J~M+?QG)bDe_05My_!fbUOKtmtsAY^LmNBH3rLs%|_wKYRxnFiWq1_O-pZ-(OE&lWj7~78{LD*T@`m0E#Z8)c5=s>{(I`{a(i_~MZ_M6Kc4hZZ&oTEu@fclI!jV159@6kdw!dFn=3-)eL>LNC?hiDzoSA@mhTObh5m7dMJ=F3F_#63UzYBvil*tera=(5ozT>5+mnAu>I!!MJ<7<pI^CD|Se5a%%8izTz^DH|&p<#Vn5agH=i4MJlmJhSKfv(Q2)3%kS~pfWZ|wTKgHBzYb?bs;#Qw+z%n+i8E?i4!kWC;=wRIYlgu-dFS!5bK*!*PS8Rza`G<34Vb4y<s+8vKDiS+Q}gv&y`JCDj!X|&BA4ySRP3Y`-|*)bUlRA_}Z!cfvzru#4f(Ev83&Y%`OJVYvJ-@S<PHq-OT%3y_#q=3I+;xUASF9RvS%RK>*LEby!!lf0dJ3xO)Zu{pfX=qr?NHz~>AI(@>l9210f!rC`3cnrMV<EFvezj9-l7~8Fx*dSfMzzx#vEuZ8Gq`G5ZQr{Tuw_4O(f037pVy0&h)QZ9m{PnQz+AE~7wOGq+VRcRIZx=GX<4tsUB-Mz%9{#;$WKN141hD2Gnm@F9+5Av+Q~1+3LXf&A0g2#vZ7B8Qcq&RZ2&oH0d5s6hg%CCT742wNQ$*suw!=sB?174|LWpi=lgTWnB$`c8>wjOJljNcUYk9LeHRxhsVJhQ>P_b)Q0u~<RYGbId?}~gqq*$~7IVDEQ8-I-kq^RR4z)Q+HxQUE*4WTIV+Db*>cIg)I9E<mQ1ZUaB!K2{&O};~S3YRS&H~{S^*S5VqPAcc4*cPnu8pWc4}e5q2&xw-1@}1qYtxTUJG@}k2{m0(V}4Zz+Q5YXn@f|?$d?6KJ=Nx#Vx2MaEVCzAruJrJJ_beUg<lt;@Rhn7k1~c>5}7C->2nN}o=SV%{+r2TA*#3U!oLTZhn!+Y<0nHp2*duib!9Ly2s!WQorjzZ>r}a$qdV3`tFssnk4rzN8*3#D$7$A@`pE5_LXO~z8RhL7G2&HYN&qk*F~~XzbJ{`<LLpjc&&wuKD`Z3S+7^(2YD+X27&&KT4E$#h*3hoyd_vVr19V*2KnMo$1l!Sc+ppbl-21rWf(#I8+G5=IB3{X>MEQjsUMvDcHdSSY8yo{z#o0-Bak|sZ9)e!-`8z-zs`7Rq@n>k!qgI(E?ZpE2@Fjlc923atM{HoUmL|vgTXBY4w=3l0Ll_TY*VU7efUR3kMk{W`$GDUm@Ryb(R<!E$VU8SeyOXGhN2LMEz)&h%%6*V7gEm6~yg@CXoVM!XLAq-#^~H+yakIrfar%4c#kFn0`#|45(G-J8<g7LK0lFtlKE@^iS0Q=~Cp~XN+qAZ}EszY^oV&S|>cPIB3c{xOkjV=Bjd%$<b8vd)tO3I=3gAdvuZI`u<TBERtm!G0+s1)cQ;QaXLr^BH2Rvn3JiD)a&y41;J%HyS={+@lZv~7pbcXXd;1cMCp5VoHIWWI5>0o0a7f#r`UmwCGD;Nk&;X$yo#@#86It>0!ZJIv;Y3q;5-TGINivh%*akSn*m8K(<6w-j!c$NnZxV~p2Vyz)vQ|Ppq`vL8!tgLmOod%$Wps-IA`m>Y73>NKS1z}%Q_ySjiezv5`_Nt7j^g)}{`xGi$mlY8Z6xDGjtsEv>7}Z1Tu494Hno1{+<>BF!NY9~hB5>l=BFD_iLME2%?qj$}GjI}X2PgQpkr7NIky{uk2Df8<dHR0rQ>;V1ki#rE>Xr~x3Y}kATx6V5DGN+m-cZQih6uOeXk>E@i@z?@VLF7i_bIy(PH<2groH^2!?3AuDo1>Bn7S)a&l<*LlfN}6tdL!)fDDAm@ay4^J1lV$-sqVH3q2e<9q@)VVx3I;;kD&}@|v>7bP7wQG0vCMPM3%38A6d04K-|)SU85U>(_YM>RTP{k3NBgpwvqypiR$5<?=(SEP-0r)27>UPMnKfj_Pifie&(t)ZaXF;l@O2s~@l%rTxnE%Cq=|ly0DQ%~c1%A3yAALj>9WxK5FPbg!TY@a$N>3Ky>Nw1rE4`;wAluJjdZyDdt*ZQRu%hwUseiaQ*lcNFA151)R}?DI0q(1rXFx>e5&Cg|O>h3%Ck6N(9&tn)x(0@ZENk27o}1H)*WY%4$xyWq+|6bTf?AJ8wXcKm!*fnWvNHSp$B;N$NUOv{FCTpu2xfw>TCtrjA{B#tC4r5-!{RirJ?=b4Sd|4A+YD~_GSpuQXAn%=S$4+8UM_;7WfUj4$MHPi^+CvC0|_6ZLt*<1ae;&yMP9WK->9cLlr_{JmMEVz9LkUNm3=buu$1NC&F-@KID%^8V6mhfTGFqV><;kID3bliyh-`U<6l24&f$ts+kWi|k2H|zYv<a)UpyApgAoUT}o#pI_48Nx~fpjI@4+1t9)&TbBAU}*UPO(YFmrvo@5&K)TC{og>)cPgl$)^esl%6WbdLd0{ewVtpIyg?YlkP}67v4A7>@*<yPSQUeocqgbZE5|G-iWptO%$v7HK|pdUb#!ngi(gy`y18s+84FSgMtts=>@m3MjO>1J-GFg1m3|S-F>6|TPgW0o9PSe)4*h5j{87rgfy5fnt^5Xg($DG^oJ)UMEzJWH2~&;oM-(rhJE_rT%QOH5iGsEf=pP5p99<rJ>i4F@VECkQMhkr~Gx4=1BhMX(6bC(-m*DbqtUZv@oCJpg<{Gm#NGhc{OMu<{?Hz0KtP2Ij+@Qe~=N{5Ba>0xhs?tdl!ksFXR_Qo%=FAcHqHck@Rp(YnJs!HLfH{i6&n;;B;lFarfJyMBCfYwxCZKicLj*1%_*pIjfP3prFs@Q>Qb$4T$p8Zj2deZOVAyHItkQjj;$`?moY&u0{eXW&uj~`Q;>z?$0iuI@>9C{kG5U@1qGK!AqxXSqCOoB)rS=-VZ&NrUU?3*}+QMdw$wS}V>IN6ooDu@(Mo~12SOX^35F*eXhu#287L1@GmcAf@Qd&lZ?#Kg2wjh-i(pL)57Ay8qD?3U{pKMGlhjnb{6PDpfkmgXl5osQRPA!SvE1^WqpRk+1MxO_tOEWmdw>N|Ro5&8Z+sJ8bqr)&!YJcVM<zi#=n+>;#R)XXeqCC~=N<==gR54FtO1^|0{njYwK9HdqDwJgicF)W0`?)B=cNLkP(Fqs305663x9lk_c9xO9={fWqZYC-h^SK%~zJAhlJp-Uf<AdUU8y};PDfWQ8qOCZX)Woe47*2ntuRR2>*<2tV6SMXc2oiZEE?(Q(_O^Y{j{CKMgQ>v6x6r3cY?9lGQSYP#J=D-1u$ye}?Xk>QU0WKyraO1UXUf3c4(2+l7h71dD8*Bu<Y!INfGU9+*&61zUMuaV0q(1x#PzqdT#O%ejoKeIKUZq_fRQCtxw00aIPGf^S&6uIctM<djD8p21_AenZifWD$D8xq+=GnS43hO47XfqRfTPA_B_(=+LeMTd-FZQQn8;xBA%+_E%R>yTN6%XXX~0Jy1I4~^b{CZPp15NZ{&4fbi6kZsvto92IGG`GIM=JhR;R&OSpz)=+b+9vH;G+&d>64EaRty=91|#R!@)<>N-Hz>eKd$)z+_@MK2#O+E{$$bLYtb{*PKXj&l*s2UrKnO5K%hjlZRxQ%i$P;5YKvnHPs6xl+9q-j+ZpVP|SDugSYc~;8o4)s0Wgbb@=P#ZZK65!y_AvvQ|08JWZwwL@aYN`|#DulV4nCW&xDgU`v_|$@Ub4sR7%>22|K=#RV$yZHfoJih2SAVcyY+QRMMcxK+@`6AD$<RV(H3Rx?w$kJ+g(W&EVMQNWe&u8^qc869Yxe{pIcEd0bxNw;DRehG%m!A^jmc>6bIKo9Q4x1Mf@DFCjD!8ESEnq^wTC+@YJ7;Wyr4PU+~K*)slF|knzh+rGHp1@oq9VD(c0?D|Mi-U!m=nxE++Qr%F8^3-_wtuV+PdfrO2N>`XyLOv53uK=u2$m+V=O!!-I%BKF-Q6m|B#DmSrNk7KBfbDYNL%V!^0hAn1*ETJuc#7}$fae_XUS(LWpax2ZC^7Kr70+dULg02BA8yoZ5LUAzxd3&W|Xu@(cA!g=XnQn<SZJAtQ6m^{LO;Qpp)bC^dTtBOl#Y#e+dVi2+P$*e#;$3lpIxD$qBqZ+qub2KijGdxvJG>XhOm}0fdG(>Eg6Ij(PY7sn8Utzmmx<)-8^Nw@HJGmC=I9#RR62JchGxF{y}CWud#-2Xt6hvdqEM^sgsy6RaR{1_pr%xs;<O&zn>et?P`?E^RupE@7n+#<0vCB4ui=8ocAeK&jKe?5EZr)lT_aaIFa)|JI}gCtvNeAV)?)ir0w?)J$bl@3kbm>L%%kGL^CKi!KbmxgkzyBOxOqev6^KEdv&I*NvJm0;^-@mR?HE4mZ5>PosWc8CEQc6R1y=b-(;%M8ZGd@khpzBt3qyB0U(PMPtGg10PuU`?;nqA`MxS*leyf10=<86i`Cx-Iv)SN6Drrg8A#cU0tg)jB<TeFoIcQ*2-qlI&w3<ohIovOv-~X4ceYiB&x+S@r`0!cPH9;#W&5Bh%*zdM;4HIlrW*wG1`UFS_e>>MK|48>=JfDYox7fLy8{Ur-HRgjDtcq?mLsf#-podMV{u0^gpq6Pf%Mat%y5<Q+{G-{h*S;fY5H=6xnYK%{nYYlNM4ts59NblcD&!%V<B#G16ch;7se#?^-VC@3Du2IQL@Pb7W}p>l#N0nvg*|Laf8JW9-7LEG2HZqSU96_~D^q9}(kC@fJBl*GN@)Ua#&=dA`*$!ay86|2bjL59IQ2bC_+Mqp--n2Y`$RAz42LGwP)0pot|97hTSc5fMwT#gR-E1@FB$D!qvWkys=pZ%ncwm-4FX`HXA|0YP?#hr`f=vV%83X*8MS#{4;+;E0_pb)|(y<Y%#OBpo5NEl-07)A~OE@O=W&%^yD}e=lkT?~pQ<OM!b546kZ!0)CH~Dho$!ls>xuo~`n^qLPg}NkK$G!8j!fI)AbPu7%~xMK$xB;$`3S6C!K@%~S097%`zSv<@i{xBUfj0w5pEz<@WmngaeuNhgIrM{wP9R1kPBZf(iePyQ0v3W#KojJ>NQxoG-nWnnY2uq7<K2y+3}G~1zDpZ2GUCykfD$AEb)NO=#;rgCh|U7`)1petuDL$xSdWc&vA*&R&n6jNw7tKx9FT8=E(va)g*vbii&XBV{Qnqi@ALcs0IiITtDgR~%vfn1T=z!;U2F}~|8!w;XcJ$RM)2QJQ;^@$#@F=ZlF@(?uo;n5Of?NsJUlE&h!{$KDYX*yrIO@F|pSDsMcus9#wX`TS40D~)P1HLq0HyT<2sL*!%U$yt_5TaihM*x({Rv`_PR?R9Cqla1_CQ>hgWP(jsCM*0PC0^qfw;LP0rd#M%&hSId@VEuI7-!DXwQg18q6p50^OYuq0ln#B!=a&D78Lr_M%0o5CF$W_(r|5N8fGI1TeoZK<lN%OV+}Ja-`n6cFWE?{l`!?njyFMb`<d^|-rA(_9lEh)eSHGLNw8-(w;TLuT?_|o*H!u4s{8?PF!VI4YKBN)n}GTxC72vyLj$v6cXWvM`-QA8TSJB4*1~IOa)lLvuE_1V&3+Oxw$YMmPOr{Ij~J>{$J|Qm76XO%RJTq7^1$Sd1Z&;g;9;ujQ}0JW*BLA#I_j^_^!jch-R%YN(kYxtNDs*f^t)-ot<=EOPq@uM&~=t%59V(rwk@pB3Jc!>o<eA(GZ<cS?VsBFxbPS~g0-}mWm(~f#&_>}svNIqGfd;omjb=5sq`9sLc5LzswfgWb<Z%67DEaL2~%C>?8m4<m(nLriOaTALNKJ}+NvsiC4RD{z(Xj)-IafJ#S+eGOHX~H((HUff_?l?*b~-vmArj@fcwAFA>VGpQqnKIJi@?c6P%BIaX!;|N-=C(Z%lVbjG@1c5U%~2f$`;x$@2|CsoVTCTm&Q5vDv%NYxbq@c1BMr{fc(OnbA`J;Yod9PWGqWNCHefpgE%Qe9uQ0CGhK)mB&^e$CQd_bjp2TmhrD5?}iX4Xt58Q!nUA%Esw{J7KPPt=lVXc%M<B(tEqznrv&5i>p-dkuQ(ax+F+yjsO+Lm8>Aq~3T0g|_w6jLhV)hzv0Vl;J*rPSIWRJ+Qv@K(B&3e2N*-2~nA!Q$y<iWfB8cG96!`B4{9}P>k!;|XTkn0O7ic)wS)5Re#gk@ODXKS^)t(E&gF&l)c&#)V&IsC_(RxFwc-?p+^NWN|MWm9tvP8Lt5a*F3nceIlPwR^v$vpLuP!X>AAtVft>67|kQSssCk?WqUIy1JY%UXz%4E=((rt(gjwnpURh|U0+X{1!v1c6!broBiV6g%ZT!kn2IbRpXBkG5_6Z(DDVCrJF3`%+xJNfRGx(A8d`z_!Xxm3y|7z~n4shs1o8rkZ8C_mS5(>Y410pd9xz4+?I32jA($%@G&4{zgbe%>8ma`bNTjAOx7sCxb2Q&li1jM#VY@*@PEQ*<H7}n-E#I1F%4F=CP^~h{a)~sOC&C^q8i2ZAZ7xg^?khAg5FkbLx|b{}kY?K9HOMi5DMmnH-0J`h;|aKZ)PC3D9l^L<ofZ%&EQvHPTUJ!G(`)cRchsZXmS0`3XMmtLCxi__KjNV8WbLJFn0-mMNI?Y3oxfA=;1vp$iGYDky!=0REHGY0l@AkUM@sMjBAj3nO6=vP12vxd^dI!4l3+X3#68mD(#2T`WUl#(*o7m&y+0k{VQH(Fd~gcub4w4^Uj-6HBY(6X6=I09YTV=sKCD<q?+NaV`>MDS&91YxGlZDZhq(%M?J!v+8NHkr^4hwH07MI))KzrB81DH8&iypt5evj46J&ZAmPpfyigdxu)!iVLute2@^<?yTn!|;W4N!cC^RA5~*3Cgz=7N!=U_H8exN)H8EmHvP2-&&<Bgz&Eau2npO_dQGy|z9T^B`#(1VT@;M)XUZ0<dcc3jc*)h|kc<Jvyl8LRbo#6kf+1vj*RC}2PDqD0^=Gsa6bK@pA3Hf0+B_;CALpTCsu?*of-V6@OXYAB8*Xe~nf@dZmg-n5>R<EDcDTN5PWioy(p{U5-<JnGIe(t;nRiEF`Kf8_MaiBJ<%^s7>zPrMxAlQFy3A{H)DX7GL7AF+Zd^<uj>!@<L*Z4WzY|zy*pKYNqN6g6~2_IPPTCo@AZfP8e-Q{F!|K66tp&gF=3zF}=^zFWBn0XMH6_tejN2S6#2)WG|0=8Kt+k(jy_{N8n1k^c1>CdED2Ya(JMUBTpd(q@4!C)l!k}N!v;S}0?{^+`Uk!5C8V}oH`h^SdJf6A0TF0g`@e|a}0EKfK_eu%wY17RkVL{sm*n6x$WU(6~(Zq?^YEE0-E!n4*h>;RLD-H!(zQTFTLAwyIisWQ+*)|Z_`wBBUM3k=2$)>wbSh94nD;SUm3nsK05wmb|GQ(0h?Xlw&tZ9&PF+zVB53_%%G;6_4RsPTn|5Pz@I!z2s{Rqe<Qx?eOT(PPp&Slf|j8J}<o4dx`aXsr_8r0^CWI_s5%4!Pz_qrE|Bbqm|Zj6~qMu?b<A+X+6w2U*ig%t*CkD$4V2aBV(_*1^{P36(>7GU7v^tzAtoTiAa*fdAg9l<dQ=z<%&6cVP{D5%0YEs6ywXg}G1R89p?*R()wTis6!Wi|;&I;{-bo8E&Qgbgvn`BwQzhj0wdRKtOl<b6J+KetYR5Y_1XM8cAQ^#S?;4Wt3Qgfv3sG-zggY>e967QR-X_lxM)CTXq6QPHI_|^L01TtcnxLI5+4ZH=$uC$x!RP#gjv@Ij~?CC{udlahq<$X+3@lFmMoXrKI*EAz}t#6`igX1b43($>B&F8L#ik%kmKY8pAj$AJEe$SVEdBoBBM@==n{z!vFy{aG;jD{DzW14=@6n%8bh5(Sx2Me1oin>ekSO8<>S-0smefRSsQ2Qga_1mYYsk3P2D@!lBS%Ct!n#fyyAO^p9a*G?x=;J&3iUi83Yor9iV<IZ1RLnd~t0<<oflAvW(vFC7;9Xm-~wIkNRts@y<tw}vdx{6K|TEP{1X9$4-fFMcEgEm~8UvU>&o-R9ur9vHm-a6fJPX<1O^6oa?%LkU(A)h9wK_MgY1&lQ#4+Fbk+%SCzDH)(sb@agdvgsGsg$LGP1lHy=3aHonoFAhs2X}CJ-Q?2+2`a`*u2WCUcDe-Mws}}xAL7Ka28!fN<tz>kvgnBFcEC$Fk`{v|P2*dieH2k{+;G4@$(42QBU-4p>pi+H;O#r&V>U$5X>aRT(YU`a2Mt!NF<BX^_%8H<sy$P|}%&1|m=0v$|M?BHcE)+ye;f5|_bGkKqjO=`7Ea<h8&>;gcmgnP$2b>R}=$~Hvc&c~sm0dC^$~dbcHwuhro^>SO&(xGC!@6(rfouvT5f&WJLU3YC-rfRFVqgAXkNLsUD!-nQJZ7LdyDQ)w6UYVfQICvIV;FaiLvzr9FcEbON6Z=gnDgzrkVtVPfXiRu_iq-+4z-yLy^us4rJj|QfJqub3%>nyExf}-YPhzh-qW~g@C%7BcGE2Eh4wTiBht~^mkbrtZquI2QP{iLX40Tr%t|odGMe!Lf&h*j$oH6HGVcWxQ-~C`4MnFGAgiK2`~ZA!yF?r@$S_*X<^S)zO2wgW!x`_6GOy<6DLTJx8a*?f&Z1;fAL~h+#%hEg89gBIsa#f`u!~f~0BEdqrR~KF$-f^7{P5=OLG3fZb<by(oI=V!JtX#|epFQ6mQ7&-pP0?+M8sOagMV#RPLie5#09IzIOBEiZXo~>%VonF__r7bvg)2uIsWi6fCCyG=D&*nCT~p)a*ju*bZzDcY+RRlw*4N+sqIe^fjV*%#jybl>nq@0Rs;@FZst7^-<<iyP*q0Qd2t^i{t7v*>7yqPLF4|H0~1?!U?~HX9Rk|v+$bx+DoY#lZ#M%}L+Sr}YN*_@%WG50>E31-(UOp)B;3gCnJlZTD2h&^=s<A-ssgG4d6~E{0;P>r5`fB;RmzcwS?P2n96AmWgwl7C9P1<iwJ{n|CoAx^V{fmJy}brKK_MUi-nsqt{eE`u!RKH%_4RI!-NAQ-+t59Cr~41CJNVr`yV+a1X4ZD0FK_$%YybV#5C_|j^?G}I>hJsgaQ9cAe>>fC?HY9N?VOn|duxt8$m`$Wy62v~X0BU%Zu_w_Z3mN`I<r3QR^9jZ8{{oBm#c4`=5{mHBy{eqX_EQbyOehpQT8$2R)Xj}Ktw!j2BYwCAuf0<s+^$~UOrD}c2pEu`&M~#r7|fulNlW(9g>iV0tT{-D~rs&n1{*mxX|<|u)^w!$-#%hYAj<jqX1KErZlBdh-ze7LL!l<2L#Lwm7U);|L(VYfMNqdf(8T+8~pG2e!us2hK~8$!EFBa6tcT)?-{oJf9^3*P|1hMCsi=bv3!tWO^Eu0<pQjRfv{OK;>`MyR9zsCOtW=t<#Jx7<Poa!1rL}PL{{Xpxiw8&T|K5Xj$UIpqNjV6{x~qpGIQnsTA9nKlS-mS1_#Cg2S&p+ni(VV9MRVbZ2#Wc_4|8tVBk_EjMD%R0MwD$jF=md1o`$5J_m+Pp|gAqKDTj)_FM_HJAU}uw$*nKy1(D%?;AsR?=dt#hh2m2oinudx;cd14XwFjPQbl~-3|6@j??h{*+)sq5<fIHu8@z+2}R^FqNs|h=uAeKYr#p%1<HvAZzi53YeEM)Kn+VpgRx7+B?Gi2ONax}G_}6RNEscFG-Vje9^~NQK$IR3sM2UEUMp9gbd2oE2@^%xSV5_3eMYg0qY?-a!b0^~RjVz9Nl3p;R8?zqEa{5Mv=l2Z>rzp|!C9q@uoEXlOPn;47s<$|WF<M_VoF}jN|Q{4prTLXRaJ>DsWMHCZ6qaTd3b1gc*KRV8ckFvl}ecip##*E1Qat<9xgP@BPR<h<sy|(ER4pe3kMGKU>+;39PcFvtVC20D4-G@7&a<$U=|_4Bw-naa6qOK5f4R2goPDit-PpC-jJ<>5)a$35fb+LVWc9WLP0t@2U?GCaH_=%pNxY{<Bv}|NQejv7OS-^ij?5Fg65l@cot4W+S;y5v<HFoLoL+0zuDj8)t-RN+gzP<-U#>R&+B+O&V7GC9=L5ouW3K;R>A6<H@j}&H1DoAZX64XcL|MHecWxc0aX>O)<s+G=bQR#+gx{_)2t*FPrPmH3LY*5z1G(bUBWr!Y}~CAeRDYM?i=rZ!>3!X<86!0<y9nN*jStQMl|=zzis2dUJj?Rl5Fq`!S%2cxi>fH&Up_thVER#@i%OqayXp4fLhhO`&wUHSXeYzG^jGS1cjw_`}3$L1Ye(Z;<e+=X6kf05uFOpsz2z7T)Vezf8FkaT3J^&4n#;eFtB`EP*}DVv<^=!)K>@!i?;^lP((yj5Gc@@n2?CzOhiC%ItnHtI1&jg3Q@7Zz=O)fL`Oip@~4EuEd$X{NvFa)vlbpaIpQ!K;7}LRB@%!jDYIw^g)-u3g)}Nij}WP`!XhKm4@8biM9|PsfWo4oVj&1@P*7|n9zY8|Du@$^1S)l8k`i2?q<G@O$wkH#kEp8Hx6kprJJ`Aar-DNNbzRd}_}E>RwJH0z=A6IHMu&4*$O_wQu;I5dB#>Ze77%X_toBCtF?1Xp+7zL!5;^M)Z^2|~>|kJeyxD%J*kpS2C8Gj>i^V7u3>K@vELiptT1UaKPnxjL<+A`}SU@BkIu4z@NOT<X(vfgbp;$%dA|k>vFatIkgjiNs1xQAaic(w{p*q;Vy0(0f`D0JNd7Y`dn3Njh$ULUxvldZQqI+yPn_IS<-po3AA%iM0FTc?Z|9cG#)30vBb4~*TWKjN5$wS*-eg=>dhLz>1$plGQD^r7Uff3`yVLv=EMHt7#A;Ls5qDU!nl-5$sBqYToA|irW8VWNpP-tObTwJ6_azdO&0y;R>0RbW_tBz1Cg_s@0&&Xjk8b#8`gPEADsAMVOKW?Q7Az4#v)|f^``4}g&#yCdH&t_RwnZ-J}e7kg7(D<Q|@z_>XRXt0unxhspGMX!@7c>>~@M!K)wm=^Yvk{F7Kmf71N-0mXR!W&27Q%!kIygo?r06MK3UrW^O1dGiQpdV{lvqkDAR!fykb>yY%Qjk8PAmC|DxbBQ6qFMXYXAc&DVc(Tk|-zago4DQxvsV&9T{iQqKnm)WtOXZ+9ibIw-%?q<uVoiiclC0H(L-b3PLKdc(ZBc)0yegFfpuHsYcDr&>~SVfI>(>F1g9+Bp*UOe7vZDAW18hr(x*SDqNBoMzfxZB#ubZIAfFfDNu2tK^7ONDY964jM>7_M!V%C3vp$&5@Msth8d^Fv20$CL+)Sbmbo4FgZoC-NC^W*vz!^}Ma2whBuTjzLpdl8<`E+^(a3lhK_PjZpXuMa=#=4H$yLcJB!+}o-imbJnihjn$H@jITf>(M<pE_yNdKinw#>HIS#GMzXLtV8ruH~hr|B}0^ygY{SK~I5S@{_fkBAvhk9W1?)ny%Vb!I_xp+I>syO7x^OvWh`ssviitEy5BCulg;7Y3Xx7^O5F6mPXwV>CE(1so@#Tw!hRU32fjbx`?jYf#&LziPkZ_ibOtkKyC@T(9>weP)=hoolZ-H^{Knaclaz_31i$ZHKM@`#q?yDJyK~zVEUAw|?9WxplX{|MqVA*_-?O!PfonTld-NzruDJ_^sEyD!1;k$L;)f-T5nf*WCYW<!(>kYlCjNsngf03!C$N-cCfiuDYHm1t+BL___VLhT7l$ntppLbl$$u-}QMRx4*X!zg@R|=-Rh`uDg9--#t`s?^`$L+IwC19QH1+LI@$;e-JudhyAb5DOBg2-R?TJZ&}}4Ww`o~<;&N9$I!c<#{)egQ4_Jq-}8Y_9fjj%(I@nw=K4UP?#<u(wbrbyJ@}k?{S(6ff84ye{kb)F_Fms@=NvwFYkuF%-P_#Qz1#agZBGAjGvv2Vo1MG!e*flPyVqTIb%i3&>b_6s!#AX%x3MGH8Yehrl6J{SQY!IqoP?TFxUVC1+A6V9Y3`qUNaDJ^$IS4(|8}kpUk9>|i;}zhm_|iOR*jpIkbhHhos&>mS#jvh<+fJ#$?x34W!i6@+wX_U+W%wc+JldsZF37@qZgF&0OmqLF?K0sTuFVR|K!-OgREC-DL118X|gsQiIta&1!j>Z@8vcd2sIilDt<uB(oiuoC757FE?8uf1QXUw7LyTG(hiLlDr$_Tj}H&YSEeay0Qe}0R!7G8;fW(8j|s(cpot))B27R@8jMJcq6tJ)Dw(iYLLj-;gN_kWwkLGJvCUvGjF>K{gjLI|4iNwZ00IExVHhAB5r{-Gi8v3lJncS2V~Y{U&x4}~EfkRfCB#9PK?nf@2+RP%U;+dLrd<RKw-k_iZ%_0QIC06^q$B_tFM+BRfalEM83Bvimdy(ZJaG{`;%oq|x;H2Y0QR*1f#U?s7IAWVYEDWG^89lgp7S8lIm$H6|5uez_)KvhETS}c=NT}%?xdYjz6I<Rj%m{GZ8p$y#?Syxki{yboBx!_fT4C27St-f{Ja-CZNWQgO*C|;GGK!LQ~Pvh!_-FLi^M7#1jIm30&spiT+Y9A$We#%dZQYYXwCnsNdE@%g2Rp;INce7hW%d%{X^{!j0HS`ttdkPATkS%Jp)MWMo&<I-^Zod?DMK}t`B2pX%0vXMXGuj|9^N|YVS0RoN(GG{oVUwsh>gqp$!)rORunOQ=WEz?_ABKK5(WDcW1O*^(v+3#)&_|NzGmi4Q(Wsczx4p#*^^ma@xe9Xcch`C8E*Yk?{T=nfZ*@@AhQs5h$=YW<@hnqj?#=-3&h@OY2y^$Rrf!h@sTJUK6C7@fl{=6OVM6v=z;bzD*?Ne}YE~W7Dz2ty;0Q)s6;1(=#TNYg+3SUzE_h<?#{>;BmH(MAB^AMei8Gx@tB2;|->?Or}Y*{0<EUe+c}Xil!%dizj!PY8w73wJ7nzB{q+OZ1LKJrQT|r>XZOV046Yu^e-rKn*c(2rnjRcVWkMN5pAL4nl@Q8fa8)xWE_Or@O}1dko3r&k^pwx5H5t39q#jIL?WbcC3@eL<r_b@|F7}j0u1ZJTHd4Yvx7sZlurkHJsiyR2CGvw>?DAr;Gy?M85KF;^KYd$hr6ql$cyO?L|U5I(BfZ+XOG@vnXfeoeYNlzY9Jk{K1g({&L}cd#%Y1Zk-{;1dVX*%6n@E!N0-Tq;wb_bKQsJ1h5JfwVs&Pof!+gyHOJyc;TyW@h=TE!lDI@EA3!mxacv)ZcYq_>T}Os8<AH_D6m)mb13a|E2^L%;%_K?DKk#W5_Yuj)LrV1HmZHq%aqK{N^q2eIP=uilCRLHGb{;5ES&coyK!=T1z5taNzsR~Z3pa2Oy1Yl3DTy36k^|_ZiOvtTFU83H%#xYZ?FAzu?;V)Q40o$xr+kvP>B>=nVa1;OI6>k<o-}^dso`GiuNUMm>;wL-<q)fnw|UP**;s$mmboAoH>Nnk(O$dOlhRXCh{yPUO`#A*iqVGiM-bt|$YNjytz_k3qT~oyat-ALqot5Q*PN4J(h6b%;zJG5gadH5J|!6j1hDcp-<YVG08B88QinlEFB{^&fKHG*Wbr!$)du$-t5NFaMZij_R&yAL@XBGukdE0=BT1!G6`5`Bs!xhezW=DT&ih==b6R+4DWkGVdTTdWdmDa*l_*@9ESjJAjE!+b@j5qbW?WY9<ZRibqw-h}@z8V^ns?HTcMaPG*gyi7gHy^0W<lC7{S_qNlbcn7RBT-y(+AIUh$LPO+ec3RmHW~SQ;USqkcbXwN)-l1c7>!+OR4qw+mqCU2qmZbol+{Wj7MS~Y|WvJn6g03>D<K-n?WNToa+?)kC*z7opbvq#{VukV=&PBr)vyp4(-@gR8#&m8#-w8I7=4Ar!J;ad$@$Df<~IkL7k*Z8grmKCX+M`SHAoUK5({@5*4KrY@A#^t?qC{a6)LUW+)Q_jlMA}vk{T}8dE&n=xQsU$pw56Tvuwl>>#=xzAVZ#nZXVJSRF(&UT}QoG|`tdXVkmk+%>?m3EuDveX%6&gX+-KcAbNxP5P&!49mw!N9B(`sia=54~q{^^mbgE?7=Aek?g841>Fi{MxT3Lqy6FthHT?S2@6%C9<JERHIcF|TFyba0wy7(S#UA#9=wZ{vV1Skrp{>t9ayyHGp4G!B<Et&0AF)Y(LsFV@1!I^5tztHuZ1+ZlvV2ONyoDz!Z5WW4+WB1t{NQ#D0eKYAs;yaG{bUl1N4+0VP#(qAoYezU66%kb$SwBH9!~*UBD0@&_QZ0Z4k5u_Xa){!JwKp)_i4Q0+OS}{cxHxmKbDZuwYE&i@aqNunVAX1SZQW50QQK%gZ*BXXJ<H4V)h2Mbq<A*(9+HR9LZ1da~MRn@d0p<3BuTCE660?-8tLqj7q!a0H0*VZq)S9l|(|xaRTxC;01XQwynD;tdNo#uA#wzl!Nc=`1eLm@FLehpBml+%66O?eXw5=tqvt?MD-z&fVtgXh7W&e?oP|BUQ?=ftZ~)MV5i;uwCSQD%MfmYz>Jq>bQHgjT1dhBEYh+wmXP@W4#wPDN6&2A21{GwXsQRz669i0kA+V)JV?}e?^ob8=#7@H$cNp1q@%)T&FJq74kek$~bfqux3rZ#aBzab{BQps5kh(2r9s~EY!Fl$t`)K`xKi;k{FHQ;ps*oxGLbp5uh%l+-#}I{8oz!KOhx2;e;8Ld+D|$MA}!0XkkiV`53rC+Y<YHUui)b^|qzbLnb$iRi@@41xKK7BI@C}s!Cg*gfOzR2hsP$vTNiHp=XCW$-aIoLj!;E)A#6WzuKIS;mf65wl?bU5(>KEw4jD;)T+w)*o!d(i0+UoGQ@<j4*UvL#!$++h`j-;RjR_j5acxfY(nct^2}|4pf4aGj6X3b@TeHaf(d@=c9w9TX2KN4?(x0M-ldwmeo2mh3jlEh?Nk;0i$QjQJivW^r5;6(a<iROrd-7k8iT0fqC8UGv!z^AXP=RUaZz!v7e_<f+Cn<X`Qi|4*Kh`hrKCMWWc`bSZ{L=+GV&dta+QIrO_|(ZNIn_Cqsj=LV}xzmxuP$-c$2E#HLJ?0ErT`{nVM$;XKYc%b0MxI!9Z?81Pv(5Pn=>Pn_D!#j#ech=K@iAfu5h<8i_EX3W+E{NIu^q7_swZa9-i9Ww^_h`Dw2rpZTEz%swcREGccW&m;Zxfj(Xd?2^{_UXrA!gi&~>KlSFwJ_6zXP{1Xq({>endCKrBYm@-)h&>Qsa#%ltfva{bFK}=+*`<Q7xe=On4sq=qgW`nV&GkrIzEfulV_RZvsrBg<$<T<fSADQ%qDKvNP5C+*fFK*Dxlb$|oKDESRri#+Xx1Y-dBG<fSxa%_BUVL3bv95&%@0*kaG_vGCJqre9nFm0FNgDcia|O(c(!3itpP%oK`T|^B7`orJ|Z}TN(JjMah_XV9hehYqeB!{PaZPx1#*!|Te)*tkFHJ<^ZvM`AjS-`JsJReafe6YY^`2VCiBdt0U<~>vDil&CZ02+8p^NNXSXUQ0#{7R2$-f{`4<nZD@a_Y6q@4FU_OD(rPAQW8R2*++qw6Ab~^Nw=rO?~|AB*X!jZiYT#-gKy_8O5X=E@dceiItzqez_U+78(r9~Dv1szJ^9{BGO$h(sL{|zfL6|K7u1G8hr`vY3ho<aZd)|n|I#_IQY9rgjD)qfB*0As}m_FA<@>D7_bbVNF6R%OAdR^D8&mGcFE`WK|C3wnw?cEG8!-m08#cY*jTY(V$)A4v@&RaFZ8Eue8B8FZzXC*GFwETY=7pBT#=_e5+Yvy%KmFOy^FHWbY+Z7|i1@8)&)jGqWarCn+SyJAtX38Mbn5kjhX2Qn?O6R#5i%AoD=lC<Q(lH<CmE=tM>Ru_iVJ-8dFpo1z<XC_L+j!}s)BYkM5sx>)fcbT{$A;1B?q89B1q>JZ;U}<@1HnmJVqp}sh8$2in>K%@D7^DjnL9OBX*zB^pakkFr>4ZoWez#zv4maxin8)mXA-7B>!@{8Tr<B$z)Aw9i%li~@Ww3Z-n1OLw_N9z$%T0_rA{M15eD%rC@&E^zLv1QOkpOM7V#B4OqVzf$E@-E_j-ZqS9#(>wxoA9WDD2D|%cb!&8jcJl+q5^oP81z-sQY@VX_?O5yY#v%JbK0Z0KsV0N?d_3JwctD*t#uYbp(dj0NscBdbPt7D?PT0T%L2U22F&HN+oLR5>l435=C`deAjU_LwHsVVs<o+g2}0(Dmyd_)q?FofiY-pm&KJS#JV%ahKi-xj=)-LM|#Z<j(n^>S3}*6nkSM=B_ZPBfj!}mDlla9lY6Su?_9c5D7CcjIbJdO%tKATvk9dnDkorwN-MvE0{oOhD>oy8iz`0cj<}o=sPhb&R6(hE-%@~Tt@fvVY~#nN3j{^<y%l8zVn9+^JrvjsTUYg5ZCq#$X&2M_ubj4E(DY*Qis(QyXka&-@;9bKIZXSH8|U?W$g&6;w}Ixnr!M0l&>^ES4T?z?5HV!1>G{srt<Xj&WQeSvNn?h{YH~WRC-23j+5yQO%65IAdKZ!X69eJ@L*7zn0=B^?g@48J;0Lgd<qK-X2-7^5)k%Vi4S`sfS=Iw}Ki+?OK-C7<12e~b>T0IC6Kz2OPq?2LNrQ^cP!QL(TFhIxWm@1x@}jgwBNQEy_HzJOP#0y(356Q;#W&q?n{U1Rba<G)j>s2z5hKS4n@}fJrCZWnC2G5p6-y)z%-jQVi$wR+8gd5)(5HxmP<>2di|q29;XjB+G7nl>i*oPBR~uTp_mnTUz^$)N`oIgWXy)X>?#5}Q9iS{^Cf=j62i!w~W^<ybKoO<b{)))x_fYx`_Dq^lRAGF*2*FXsmCyTe;s?mBrBZ%<rDuvT<*HnuYhfM4{liL4LF{g?cotIS4<8HM(cne#vhe9<2M=@48x&Jk((kVDiXVRAjKS(Nz1S5{b13!el)-QOYL%Q+r}yB0<S@8zdj8n>o;V%o%Sg|t{`a^#(LM!FEiy8L6wbRYO}YxB$9<eF!e~I}6Tl_l^NSbO_;&Hlj2Yp^I)7fOv|g27N+6?RnIc($jV35;a-Zoz7v6fSEZ4fwr+Eq~dP|bC!6sas%6ZaNEVGg*7TTHHRQ`4_9Z?ijn6JOjij09U=nphmqMPK%U>^v9k@>X0c)oeCKUcXR$xAp|$1UisE=?(1&ip*^@;&i_uiGrUHSGC;xHg2vO(vUmep;nxWC7PHAocnz7O`pB2E0cMPsz?f^x~xzJIL;ZMp^yK89L|(H;h?LfB>kXQWBDuHw{~sxQ%ESkhvHa*`Ff%$x#0)Q%qB4$+XA<>4t;5BR<F>&B-eEW0JKlZaC~sj#AIC68}-*eEoJlNnwm4GRq=zUNWy^zPNw1-#BJHR#`FQZGocrqM~6I9g71`K#uyFH8UND&JY^PXKlXY_X}dNnW`mX_?+&pAK^&Zh?Xsov5}WbNmS9d!uE1BC@P;oq^5C2o@(W=7bZ_3q)W&1A_))ku?SxCQ)fMF6ZwmP@C=PFVxLhWI;<R%Ik~vwe2Pg4CSHrE6w*_R1ce=-sACcBQ9Hd%IgMV-fwy98=NDrw7!oNsdO0<YtaMRVAE3pTxL6P-Twj;|eetG6#!a1vF5nt4`*3`X%M^iPgB`^Vv4OT#vjpJ0#o|(<&fLC&F(Da!;j#MQ5_x8B;Q_;)o(k<}2Q9-OQH}z%p4QY{!Np^MILUEHg`VfhCh3KF`8L2Yd)Io94c3FaKe}f>rte9^F(_?LctR$oL32c_>stc73H61Okm(3ryeUp#$J~I5FT15VGFR(M9OVdTR+<eSgf1C17%GpyLO5UUUPU4KOMQ)Ls;3W?+f1_h?GBeUVfo<FfdDyD_zw0e)C7#G9-}^wVOM1vTyYSv8_|vM(O^X-VF<e*DYd0e&9sYg$ReLJm&013yj8o)Bl;%jO$7b7)1#14y|z^41467M5{YjzeqgVHCbQKwztN$ik89uXpensRO4g!L5q=gB7{$BF_!F&ul3+KIEU(~ty(oQYybPv71y|H^mT>jT_wf5QG2Ak}4+%{E)Mf3)?2tvJCx>|2Ey{o$));dtN;O;cyB@WD48NDueI`9KVo{HzvQ<$GCygN2Zt|w5U4m*^zFgBNVUUoQbry07bomU6l~YD{?(2e7Swj`+E%aQR%}qIJg#|?+Vmh)fJ(7$)LSI@%cTmUyA4CB#hG^bbmmo}42=HT6gf@TkCjsw?xM>n4-cUXlQ}cl5XZUhufa1pvM8mAa>7e30Y3at;4pkbl6-faAlQCxSmfR`*{@h@ScsMmR<9poe!6YW33&a>CKI_qv?DiN+qC11^pJl-xPKDe+R8fm3@)zl+8K=#AWbxFTAkbm3DWOHO4N-!*F)Ss-HOLYvz(A?=_^GH$`u$?==Bbj<MwcjumaK9<nsbXJn$;};zL6n`T*P+pqMptUe0M>XROLt`)PEwe1=r)=5KJh?X>cVO%HR<~RzT!}Yji?zkzJbpA$vOj<g<u(e#BMYEt}Dw4a1^&yOL1}GmEAqWi;55TUh(gY=_Do9iU{#IpCpB6TH&nW}(+4c8F_k`By3yOmyJ>TWVc+>7)$gf5ikqG#+IzCiMA#d)F*)LxSQL*ve8#H_7w3;hER_pNoeZV^ZoWrz<X6XXA~Q7R9w3bdyyhK#8$WeX#6{%Z|`mVt{w@buTUWvUu?BN__90Yf*x?aRtBNAcFU;c`cW7GhkM>B>-T>uzF4`IbZR563bD|pSXsfEZwgmM>I};DADQUMP>aNssOpad1XD2YQ#XU764Z30P2V^2|WjNA@QN^CQxrX+)^e=s9HdCW9+E{eIj#4K*ndYd4=QMSRoCP<M8)Pe2sd*yulGl=;+cEUVu3j9Cq~<0MN4opyXYFaNiCrz^t|zapfBMt^nJKN-Ig@*7rMwdZawz0ElylYpZL~?@U+OWl(g)rf_iJ4K65?+`SeAq{BAfU<Mi(dAy4z3Ob^hbFMXghHQV7`A7+9jwjOss6_mw83A0RUAKi1fYY|sGUUnOJf<~QCQ<I;%{H68V{;f#0O`R}l~bLDOUwHSH~Gip7Uko2y2P&lo<9U<Orrh*aV^rBi@SIk8+xX=?d|Skl<^<k;8h*&LNIqyhR>aap_7MvH4}`FNw*=L_$LZ3U`sp3O$^x8NcV57Q1MXMZw2Pq8I%<IJX=J?57C;W?eR6bp)N@J9X`G>BM+a{l_8AQJ*cTUUX$ZMS4H$Oh8L;>%h2S6$AX}bn?83RxJ~6~@i_T~kFG{ji@YiAF>t>2fI1Q`dX?pz52`LE#G$>$6$TpkVe>*=j7yVVh=Hvd`^B*c+*;QT_`f^EVC@uaMTL?^ToY;g3$LX~;~=xm;!3!it0jb<T{t-j^Ve|a7Zb9@5hxh_X~A$BW@V0E6Mw;i_D_`3%vKl;onF_LjgXtG4}hXjUGlR@W%T4UG!bwDN&56Ima-j~WkG=DD$1=+rm*@|+YGqK4^Sk2sYj(iT8pr3vlG4S-Kw9s0@!oJsnFyq({li-7B>&<VA*VN9&la*H*Sc4?ImdF{7u=*9`>A}QzeDCY4>F)KLkBZR<oX=WJ`EgZ%_s+Mg{R<c$1#6eEtr1E(n|sxG&4t7v56m<W1M^(i$;HYJdqvL7Sp=3)<)u*Ncv=QsT2dNe3%hlYDUxjOXjUi#Q6I;)2n#HWTelBZur)VC=L7n$M?QcwiZKXZ`xc{N{|c#$TbtjBJa)9#Z4fygUH~Y(6YdLfzaqWxNsrk7Js8Rg*oTC`{RHDaKFiNyn6w2K57-cfeoB*(ss3n{XY1EO?{z;<&~|42K6l)wO`ToaLl<q8|9AlEoS4hrp%94~LhA2qJE}fOBaz3HZ9Te~V|$DEVI0U7scJ{+BqK%1%bic=ntPjujn)&To8ZqQ3|u)kze7hWrz@skPqpc<%eWY}rs-`gP^9AZYitE;q6gxerT}5N_DoR1d-Uyx4Tpw;D6f-5*VXn+KqG!xMl+FO+#iX+g=thXdbmFfQu@50VdYu(R>CC471Gq(TY)BK{?dGMRI|c?0Q|XhSJtdmwv>2$Z;+g3moDKGNnx^mrUDD&Wr3JVw+5(@5+9R@8=q0l@@3V;8_%j(k@X!tGb?S1V>i#KZa8B6`fGLBRQOIu*>rMe8Ek$D_GrLHfoS4`kT-e;G2aE`AxiGjh*)i4*|8bcmN_98rBg>>3s-A^lN-*B2J3G9U#IZU3@}X}|$1b_Ptt!=X=2EDhRd&4D<H=OUROI#{inh2kgon$dJe?*RbO-;1rTX6{)25DB{lSvhyDn6ZhQs5EP(c(`<zpKYv&XElE&%8M=%4!;}f30C<Oaz!?SZv(+}O6?Ys$?k4=kHYW@H<pxFzLto{rO&U4PodD?=7&%CN{X4Lk1eOAlan80E#VvFbPga8D=k3Z>qBlgKzAzmPV5DdgyYZaIRuvuNM=P$MIf23jE_-O`Dl34c2es62AaYNL?+M6*kz8PN7BqOML5&9&LH1HIt@*427@jN8z*6xd{O92H+yj{*zE*_nS{VyB@q|^Dsqt=v%%Z)wF>c9c&iI3<;Qairh^Rg1;t9#gDZ-aDmaomQyDSh8j?a(rO4ihrPHt`b}1BpF)VRlG$6l&#8b-a$CFy!6HHALy}{kK2(g%7uZ8pkX?Ed2-Ck0f1F!3t|8nn>{C#<C%C><8NXv8cJb8}Ao+A4Wyllk?9)<THdLN=h4CB+3Rg)McA!%)vyv<vqof(j%`$iw1XFg%(!#wRBam)7$GYO?FQ>(-)605e6h<m0%Kq?p8=ZODLUndR7#JkMwNLXZP61E76AT2Q^l_6b@6lt1~WU8cxmB}M0Ld?akX5+Uz=pSd=HcFPU4?QnXTKH9F4dnGB>tB9((^Sm~$O3b<)zCaVaJ<PhCKI<v43We+<Vno^x+-<5T05*Frk;ta#4ow*^3SmeyiKK~sxfUqj6aCv+7xLdJ+m?7vwamzo(m4N|GAN93kROV;-CwNqm4GiEPsJ!yl)%I<gUFOQLaqv4}dUyprK2$@bYsQ1FU0Vh7cz;C_m7=EJ(P3vWp4VLt5voy}A;r-Zmxiu76+6eGj{}y}))-(AXu_-mauA)*klKMAt#d)-b<c1Qg3>d}OQO?(NU4d}L}Oc<~K%ItCK+KK7#6gI99)q2+R#>3F&6A|9_Y4m(Hl84@aAD^~&F7)b4)i{76mK%yal`=4+S`_T*>(@16ongH=P8flyCdwhc&e|IJC=Dow}JT>?-#cleCYI2AcVZ!vC<Pd7=5r~#JQZU+<131@KS1`b#r`Xw~Hbi|3#%vO|KFvs~#IXxUbRZ)%q{k?U<5yM(jRn$6QMzXSYEb^;X_&USgUlh;Ho}Y9NhNojR$oBks)F*=ubVQ_PvoungX8p&dv{flcbXs!ya4-uXfNDm*mG=h3zd$Figbnt3_cz_zR+?bqS)_GLxEy^#Y6O(?1tiU2}bnz$M9$crs7J4)=Rj5;w1xStXN8uIcDx>Jvn!iPgMh6l_xA-h^O@^v#WZ`qbo<R=qo%JTRm;mjaOri0z%&Sxz)bx-j$W^r(~sWp{)XnYkB)nI`*cV-_Mtejg;1342A*3HyP3FUv8({rUBYsAc1(F!P7Mb@gKxDoMccF^nn3fylyn!sRexX5;(8Vi7R?!jsq%-HUB+#Sz|7MAGA}AN}DAgq(ne-9lJskD3gj%#nVW@!BLM=a-<$UM5zZ%B=*-yJyLT^;yfht$9YJ)z05{xO(%9>wQ$_Nkr1AT+*sdv6k1GTMur;G<2l}XE0JNkdB6gah0_%|^dB?i%%oLf1i1>I5Ps#XS{dDti{myH+9(PuU>Sf0y}Y5{TUa#<U54#wl{t@gKRt00^C2?#e`~lM;qrdJhkeb9Ar5*7y_6Uq-K!Ccq&RS#Ws8Tch5VGXarZ@@ok{!}f1kVc-N;{~qR~0eMh5M{i4s+t25l8)5epStk_~&J&P8hn&nm_S8&xOk9QJlj0CMg$@to>y?7a~HQ$bQeutn1n&DH+61muAtU}6p29L8en^DIJhKs{E`b3oa+MhkllTSoP$beSYrk%z&OXLjFzAUB5h$f!m2*g*1)&C-%vXsLY?mA4HzAaHrTGq@<EJ=!(j@6+Ogl2-hsU*-fCpj4^=RH?H^g0AIXjHJajWAFON8Bg0SBvU6?gC0b{#`%krkHs^y%8z?6O{%8>4TX&vtv0tJ9q_25Z6FV?`>l%{|JJ^!sT%z^*QX>&a;5q0e^Dh*F2-#`KO<{CyzDeA(_uBog3@%OcZrnqxw>h!fCIhm%h6+Au%P32;$fJPrE2n^iRT3Jj>;&S(FeB7$8wb#whr!7#A3BXL%`?+v-dD_y$X_bslOk<k+a>ozUGFU5WntPv<_d#Mm>j`^+*OI0Y+mmDV4(EHW%e;^f~$hM2qx^@;ausBSJpq>kyLNcU*L?rubQ!=Cypg&nM{6N<Che9%<`2?%Aq-=FR#wF(tg!B^aR%)9*gul;{x}0~PTzYTrjsRr629=Z9!2t6!GP*$CWYR)#~_FM7%dI&wlRDUZ;JY`+7*?LuS(Y-_h2{Os&yvlqA3xOzuLXUub`if5ozrBx8zOCMzfiGR(oBrESSNe@E8IF?=sq1ii0ouTFx1oqGh<~=jvWD59CL6T;Lp(z4P9d!42VI$c|lsREMkL1k3);*AYLo$nO?(h0ZheP{3hXP7v^oY-`IND?z74}8SijhRlEKqBfSwZ<LGfyrybVk?qt~9tgEkSsWN7w5OS&mqR&w7hTtk5J0FlT-vQFWckKrtO&Q&&;f4&f2xo`hhX=f8l#bmShJHTyHRB~%A=^E2{0&P-5&^CQd&BxQn7-X-kRKhOiCEBj?l54@N#cxmpB7cGs@1_OkeRBDLmcnUVc*TQOVMNg8Rbr$yGutVeH-AJ~Xg%6~&0T^YqLjvM@*QsB)s2j!h##`_xR($|yq_1Wi&gg@=pRhcAVH<F!?-G@rW${A6I5>irsKk=>Ca%K+HpVeQS@@_*g9jM7P;VO(J?v|CtRXj!p;THa6b|sf3JL{nNhs)kV_CNY7p={rZ%8k8kadeDX~tBp1{=%u*vq}7ri$xI4RC|zM66wp@MztY8KGIp(w8ak<)J;Z46;<Jv#RQxPIo&2*-SDg$T)~6SRCWpIr<$(ptA_uh25kH0jm4gfjs;HOvP-O5sovtbduE^s_jaa_D4wV+NolQ1-uTrfAg#nZ8$a5j|_$)DGa+%q%V`yx-3W5CBhCaodvFM-kG$(JOOlGPR%!6JHcuN93yF9Di4-&I<;Bca9GXt3vdh8R3>$83!>rK%$B)M6o;k#uzaBK`Tekhk`qMuy77pL=#&6(-QFk7Pe-L}8i(MwSQw(@u;c>?$F0lnw-Sf|mapYvX;^DA0{mR}CsQmnim02|T!F|bPM7d}ue47s$P~TdYLoj~3slRKqdTt~EA1y1j^(<b!y!AS&3S8V-)WS>t~Dd`$A|2bkjb|+2(G92P6oJr6WSQF!P=mSula<)<ES(!H;zK;z?wY&E*-Ke$>AlRk_$$}!ES6eqWRR@ZRY#Jvx9liq$5RqSQF?`ZA44vM3FgzAiUC>uC(2dypWN&NSe%ob1KQEzDi6Y!%-lU6vV8iK(&IsHkCYqmp#>M0j;uInI6N>NY?gloH!Dx?#SBRflq=!p}DFU9h)}6RaujRAq)CZ+@db^gs&+~ck3aHAcPpGAs<a)nfgX+Q0Kq?0gEvTACmM&9nt#62kW>FON~Ge%0k7t3Exz9{GlsQp|pQT{7yCw(UhnoQBu)^nj1kxl~?GHM?0zcpmO2j!`)?uor$&Fk!&~3*$Jd29!pIdA)_<Ntdnk1bsV8{DLR`S27fVPx5~Dj?`)4emBCQgF<nX`ZazlkA%z_TQV;9UZAeygOw<Y+8YZ>7?n`J?F(^DA@|~MukTzeC+B<Yr{opH{{B+h)1Mswo<Rv0G8_J6Hg-se}RYV|BHoiimPV!>n7w5$+fY!fv&au{Be`&;VMuQnG=?TUT<cHX4;nKvFXPCBFKjA?o(duW2mW9;Pw}#rh#Mz77%x8Vco|!m8)(N~7trE7(U*b9$_JTB=u1=2=a7Gx*wt#EG=@(o7h?WRRg&M&fiNkJ!`piSCz}!m(69jm;mTG2HUU?$1v<O2qA1SzX?~icfBU_xna+Ww#X@xc2Y88`9_DjChW2h8f6*8w92PuBjNPpBF+O+jy(b73a@pjd$|MKFFY8>3@*?hyo^f28COS^+j3xvTc2}n1Or#a?WLL<_X98?Q;u`(;&C~yYy7mDhR;&COp2oNzrkKCPON@SE}ZG@~;q2gW7;h?DAUs9@C7pIq`OI_c4?(ayV>@-h8Svhfxg$%@?+WFHV`$Zy1{WqjBeVVf7b%xvAu7V5Mra?h*mD6ihyrMzGS0Qpy5Zk`$GSm&U!A2@`*qh5VV+>4MmCl}^XM*T#n3tUi8#*r$g1=Qa20}x?x`sFIxx(R{uHO|6miDP9a1-eIQqQ2=PBiHD%t4w;7ofSLy61Qso2XzQP@)Ea11>_7z;qsBjBBfRy&9u@<E{)9{dEVrBjW8{N9mjKzJBWi$G7#J88hPo+)M;Xee27*cZN#^xiv3TZ_f`Pc)UDpu8tkZuask@d1ne1oLH-i)YV~|S7|TuAh`_=;wihvB6(#{GVxVK`=sRW)Rh!2J;e7S7LDYP62<Xw6alv#86FHAv_R&d-0Qd*I7@_^cneb>qay8K7;FY-OW1>s!natq!OWau3XU}B%Icg^1iaVzNQBjk(%+XgLQOt%Zy!z%|A!bzEvcQ6c7^SBJ|ey!D5$)_^}Rr;p-Cr5%BHjd4~nzz(qOG5P|%Tg>9Lg&;00giL;o6rfOy)R%FG!f5;REQ#rnu5WG<dFsPtw*N=t*$n`7c%eN$zhbEtozRwXQ@G|6lFE)t#M%$pjN16=G$dHA#eW<hMGIm`ulHcW_9NO<O}@a7V%6gB>#6{IDgD>Tpo>@q7s%9R6bsLpccKxy}Ax<2#l{N6Us90;35f#yrZdVJb4(xYfMa4Y{2E4y3FM&Dm*G8|%~%1tq!%ROy+b-hyhsSW&1O2XR)jS(R{3LJjJRV#xcuxs-3+9Eh;+`Id>)Oz#nx@2IbOj_gnHaYVSB!CvpX7?Lv5cxK*$y3HujUPa9#l++|t(+aWTnOuB%!n>~Sn>gIhFD}OfGXfhuGWZ97ox0Y<tm;tXf$rOjU{-__JP@Ys<smY#fE~}0!?ST*!_?oGe_QcRZBFT%Craiml%SxHc+bD0$-wM6*Fjf&U8+qV|tr=CnOmRm{ahF5n3lcBMG@{Jad~$#H8XIqX4`Kr5}%-i7zr3iGG|hBk)`r<TLt(U@J{-P3nF6A_7?6RE?|9%?ELZ<g&u__g4Q#ILO2i@W|08picDZ8O#h_!aw0^fFqh>3+M9soDx1)T%f(j8z`L;Ck<HEwqZ>h`duG6HUVNoB@W_Ul-7$NBNok3mJr3-mMFz7X4npWm1dN}5FexI9_b43WUnEyDZbZ`DyiSfo~EoSBsoXFvt?*|2fmuGV&xRQyu>z#ufaU&QaVNo&C|Ki6&E|1QVL(Sg6Z&oe*-CZ$Es<?9#8H-x{__MZ?hUG(~l`bNZQ&rS=yJ-GWXOe3p-HK$%eX70AG^9tP62OP`yVHl?0UEbN9#nT>HXmO^^#+Af*gpK!K_CT;nT2@RWoRLLrJ)B|K&Q5ABP7Vh;NQW3YvjYU|As(hnNDAn?dzGK>%}B7IDdoN>v?*+8fj9?7Nx3ATLC`GHYCDx>t2DN9|D-~&@Yr0X3mr$2bvk|yG6gMqh-`(Y=AtnvhT^yfkN{^BFZPCBJXaB^)-@|SPxCNpU08|pI)ra80q>7H{%=DHL2H*b%vOaVdltUB_vJw)22^woSt>9UZ|xby#vF(2;z(MTI6rH8Nv?ip>F5wU?;4mVXdexE#+kji9*=Ch{fe1+4SoOm?o@GOPO{7buZlGmPCXZ>gJC6vVJ7-<mh(oE?k#d<_&&6W@5$s{Hua90zA7+?VEVPLNV4?JT)88E&F^F|nwVR|F|Bd*e{NJP~Ly#jm`v{fGr!&kOI*@!IZPjzW)>zt3}&bhEdpO92Sft@Ne9pZ@!*AMfiaWnlVd7;vNpYxGQVA}LkP1EBUqqQ}U<77G1Scj|leeEWxojmnOJT^iT9;l$l>MgyKuGAr?MJc>biDD;syMCA`z0Dl4;#!=>ySjaHI$Vd_lmKvjIVB=Km&vZB06h2iu#*h|7D7LReTEWu5LdPn?nn==2k+)M{2$cHc%#chJ6s_cxjk6<Hn{wX$!{?>XnHX(;LZufaAa#%0WudK=)f8U0(suoE7an^vRy@{UbIW$0)DyGTMJlz^`3Ore(<O1#7P|?Ak@4VmmpQeO;Yr#WqIw9gQI_^ikj^5$z?(yGOvqdN2XC|65JyHuFRn)h-0#l+?X(HC9yQTBH<7A<BO5b_|hT2n@gB?%DW*V^dy0%s^3FzDOTj(vT(01lXTZywTOu*q96n~Y#6tqtpn_GZSRpMpb;omLbTFn-ne-b&{TQciNIZ0i9}$VASAgEju2dSm5Msk$TSffuJ`*%OIr?$MA(<m%!g{?$gP(E7>Q9$sD^3ygB!vPLZXS9B%r6`C=!ii7^Va{H&L!r0Q$Iru5m5CMf6JX&1<dFYWp)ae(gTIzX}pYxQkhkG~=>eJ$ne+RuV~7AX%rMTrG7++{Q%7q}=~t-G?q9zq`m*IAry5<b;ipNQxz=ptcp#58d#HbQKMQ@Ri+Hh87K*F>JWi2NX6tp4%yrvc~~apX{gpBir>h4hRO>N0xyBmFs@m8920YLU}a?Yi>HrAm>6Ul&yyKH{vC#gEYq-p4S4GW{4nP>#?PQ{b-ZUAsW(V1msu-m^|lPty@PYQB!zL6L+6Z0*DI<6#@bxfPS4L5=)20p~;)z+}`3&wnonr9rUBO5eyZcwLMNA(hf~1Q?j4j_8z!I0o|O4O!RQ9?xl_y<Rm3Y(pYN%40Tr&*`=22UTX#syzpy7$={d%rYIk(k5N_>(PW4HqIcpsYH2kjYBw6wwXRnj2~bevzksD{HQHP3OCuy2Y2#kY<Mgy-X?tl}WNADq#_-*rx2W&!RX=P4N%uT4y-AE%`N~_}#n!__tyr4-Q^V&^TfTNU!!cv$Q!)T_>-g~!%(>6I%8L*m(*u#A=jj$Qme?8Gb<Q)8<}(|W9;rPz6u_c#t}X=@#ab6AtfvJ2657FGW%dCQ#$8M+XRZR}jdDk_Ye5*?2<Q$fr*dAgosg|Yp3f~D;{(OOc13&}>PY2rSjTI{E`Ea;0fHh5s}**=URkcYG?FwmmvsH-RRVH0O<;r2RH-S$0&pNmkn>ST2L#Pbrw#C2jmI$;iImkUJ$XtzLQYNPXj^5L(rQO*`{jq_8SvhM<3XSMkH*-N3F4Qv!4yKGlW%FI4tS#h79p&dKW@c|7mH1xIYR0;2Gr5HH9mm5G+urDufl0iQ2q?{2vmKpIGn=>y-12`^FP96f)h+o<>>Yj7_~!x?Yvizr<c@5_g_e)f}HF>$LBt^u*_q#Z3RzkR_GZM9QO(JPDaq8S;%#oUoyCCA_sNlHn|YYb<lz+vCSUfi5`la&c-R%?%cdDZ1n%f{FL3((qU}Hd-Eut<tnV%cvd{%8=UIh@%rGDo`rIzpJHq|HRU3)AB#{Gkk<QcIKf8=NI%9gpML4ys2>&fesM1>LONQZ;OZN(K^zoh_YFRU4{Q3#AqwM5H}j+PM?>|7Cga2iW6fVafr5%CHMt-)Dc|555x}IHl|UsP+1`~RlWXFD@uuuPSw+5ws72a$fNyaI-kr{$0OwIE>pu<PPY`|xXc63wh$IO-?EaAT?UebKp<yR8gK8{4ZpGz8U^uku4dTx_2L5B#F+AqF1t#nQARdo9o41ebVOsgP*d%&czDNa{UD+<n?J^5MYalk*O!R^6zMBE0q`(b~1tBnqjR~GU_T2bHXgSP(MxA=x>AR(k>fVS&lHzIuPPGJ))f-~voiRp%ot}*jzS-HGFmmLS$3cE2%MmjEjO!lUR6e&qNwo^Y)nRN>k3AAF2En{C*~1_QeAW{Hf7V!NZ7EuWI`WTXGWJE(4aDuPrrpQ@kNo|UQ;0!yQ-Y1IP^H)0rZDo96ZHs$#rdJ{c~y7cNxnY#o)}ISZCDPK_%L~fj#W3P2cQozM#u5MdH|Y}jMCulE~X%TYlA+qAxNZw$soAt6kNyiKy)aQTy7F8hhEAD_#RcCqGx=ZF%Zx|A2xY#AMBMPsK!fWx_s`EwGTI{6Na5$ECVPbF#*AiQq16WLo9#Zi5MqcA)gNC@ms%$eLhPUTJfoy1oLr$bqY{{%!ZPlhmnz#i)I_S#-Wr1_ySw+J(8jbVN#)>1xxcnDhy=$o|6y&VmdfLV-EbFT`a_ogSJEgCt~FU<&Gm#g+8kws7d>3M6tlf+5co%Ui`pv_l6v3?1V)eKK)%bg~|E4ams!eQr<FiE2j0W#ob%>oQjrBM2YlQU>A{_(XZ6}I_t;R+IA`oQxGLt2*Z@#r4AVo=0=BBnFH&%#VmxJfr`mtn$<0sb4Eoq`*%&Z=^e+f^%^(~4t}U@4tZwb`X;=fe<$L}4?zW&8*x+;d;)vjqeyw<^Uq3SmbBpmu4#bED@4p2VLdRcS>_un&3u_@PFa0EEY%ZAAZUC6!pc<ybvKuOLOJGXD+H<$uFNG-+iaA+`we_mwXoC(+csnI$@;3x$obJv0C6e*oc7ew81+-QVJeG06;)Zw%0+xeD^u@lQDnoA0f|AU{)ZZKf&|S#zCcM9s4O1H`=Ie~f8D-W`^<FvwbfZ}CxwO)thU+D!8wBt#`R2!=0Z5;0aA?xBeZ1|Fkwd~DTf69xPNCrh26gn6bjUbV)*!;gmF~l=zQhlTz&C&?9ryQqRuCN)l?j#?XvT~CNnylzWU+el&)+Eo4qynHQ2YNwM@Girm`+u7IgQyn`#=PGh6aSj)VZSs|(<PiXW>XhjH2J72=nElqn@(IHHa12e6}72-PzODJ|KZ20fcN{)qY$W$Y@{Nwy5*s*q1K*QXfU;*R+pVW#fP7cm)wZ>`lRW1@JCcg_eOKJ^y%uH8Ff$rTb0v#;*>1k-mGXY{bYD7haAvqof{*eu!uy^ti(A1t~9k{sboCpj<w*$Grod(`AJh?rPUSnEYB?Lcq9h>ZcBpbkEBNvpc7LF5~&ZW)CJ1d|27lyu!&S>WpWqS@pAn~^jBtS69r2$|SCaj>)J7vJJ^_igP<E~Dv@)Cw3M&7~D>GXlWx>4V1(BBCbl;N{oY!RzGPZej)Uc~mfhqT1hcY_ojZu}$ezJ#>27@TlnpisAz=b=dx2#077DwlDPZSN|@1gj(Fl{IsCae<H1KqmH7*f<(8Nx&oXdi5mrD7mZu>$Vj|suUuJ9<pZMLX8lV-m3PxFi*T(nVb-DQQ1k+>tb+<_k}+$z^~qB`p*DIfm!Mz$>hiPheggyC#IE~vny>M9J;`bs9#Cx8sZl{_0VaX9-NPrw5TG9ezeuJl2XnCvXYgDqgc<a|%0<(Cm-Az1<8a~-W8pKw<ANX*Ldg{pl!jmDQo;%q!O2gy|Lb;*bt2NP0*V8?RuS%agwozcJ~%ni@6b8!l3cSHtMjeza=3<I!DM!7z(pKtR)iz&xjwAtaisaXD+a8kL^8$qd*w^v3+a`Yp@ch&<o#105{Q1lok?Ag(q~FUun`(zu=we`rzoU16Ej~A7ImM`ymBfu#<{J#j$_IxKtj++(&A=li?fl-Ek!*EDJ?wV2ywyLG-R2YE1nbI2c?K2yW%T3l~)x^aL-bWH$33`Nl{D}1TR8lzpC}5D21=?qu{;qaClIto3{0Hv>K#(>w%G-N_45o0;5-H8FvV@>S{j)TZMM+8pAc_5M01$HUWuq<a&r95UAs3NXuesO$87IM?zQz1Q!I%4T&fZCP1W6(pig514GC!XHo6hR?zsbz97!zJeM8ZsRR*yb%mT*Njv*Bv25o7Cx3E~VvCNL>n1Qw74izJShFcp<Zj0x-I;rzRAyu>Q52Mn#Ek0~_}2+$o>2$wgS&4o>^QMN(F1m~bb6voKC^&A9gVY*8@uT$D$pzlZ;7L0<4;NMG94pstVoK~johK1j=*+??Zfj8&?4d&5U|e39sI$_H}HpMW4%rkk&LL&r5-Irazssb`YWUqD;Xu0)scZL)tiowJYNDT4V$tIr$KJ})M@RD(S)TAD^(fQfH+nm)@^jYn~fIG+*psa(;)MSVe0e}7!F)SG^al>MG*Pnv5_wNJDNr6RNnI9B`=eddpt?Io$*P(K$4EPZ}WKQ{QB?Z7%sP(fcR;cIX3M@XPfq}c)v%8x+FSgz9GoDThm-7w8`P!c7%0zH3YPt%Z!)p#hAH}Vv#bl8eteI?o$xHoN03%#NjmGYAgvO(7QJQxU8a9=FLe~`if`0c(bHmZZtzs@^pvvSH>dJ#^_m04#|I`9(*xx2!>fSCs{>xfSW!GXlUZ24=0{P7?l&p;6ky<;Q!#^rOYSL@mJPD)g)Tr-i+yf1j=vOR)J8w-BM*92|Pe14qxMT&fcyFRi``FB4WX&{E8`x>|SeujnG+QUE7|65N8j8e-WZnxe`MNoXjTLY`}DIN>=$K)uQA9T|1+A%c<N^u2rzadbHf*umm3WpKhxr{I>Hm+nxe&7_@mm^Ij1n__|1;Y8*#?ljbzk{Y7=?GjyWSXDIb<f~<0_1cov9`}%j^$wUwV_K*wb>%pZ{(TZyuUgmkS%a;m0SWs%FxYwv?xa1BP#LhuoRnIe2s}x0il~?Ex3evFEstQ_MyB4lObB%}Q5Q=WW`zg<}0}wms%z{y@dCG0d^s%#5FAJC%^;Jav)N$^&pPrmFZ^(S1;>#>ldF_k;XWux2d0Is?c$^*r$l~4kanO9ijMi0*DOkwLaJLN$DKI>CXldEfl$_2xz@&)euS9oSp*87waXb>A89xTXD3uPr#l2IRixGG&zfQnY3Y|3~7$N}k^R`5HEhqvt11ZMrIlCIZK4cM4M&WPPs$+#>{Y1!ZCF@}*7eCG7M@ZC`Yw)g`uouf=yO;(!89ZBJ8H#=wR3bJL#rLns2^Y1N4hu8vQ~~DRVU<sXrG47P$9p(K-XR_oOw8vgdm{=J=kc=@u?xM47?oC<(`R+@11R@}_Bw1u9NOq0G8<iHXph+gEU^Hpv_upafGbK4D26v100Rt*xU+XfL?ohOV5T%h0XhLW0i!r2ti|*XA<|0C&CI9V3O1{56A#YDewb&80*0fCNf@mS0-#lx^3^?lTj*jT7fSLlnxHG-;*)J%VxEyj*c~dSfvg5#11NxiYh*x3fM`^KB0x>T5J4<UXjFJTbVksp(5A1)cJyI3Aa4HzJN8b|@aA%hw@My785!--Xh?ht{aj>3p>G#ve8<HO{R{^J@CQ+l1QEiBmVB|tY+RvxPji1Nwwr6G*g<>|>CK}7fKh@9g`gfjwP1&J^&>2@Sj6`kZ*mEwU4*uw;2F*e3;v5ihL14Cq`gcd%n+l_!Oo*g3Bhe1<Jsj{kOR;V+>kpC*SkPRjk!OnYy%exp~?d>EW#YY8XH;xz=5K(h2dkpCiI-1lo>8Tv?7RnSu|Al=wcm*ekM9n%3Y9PGxz}mt(9&TBGz#-g1(DKQQgxhKiR=nL#R+h<aS3!B!qj7{Efg#Cxk3^IPId(oNwm1gTrhKP7`?ujdvuB4NX1L=KjLO#5bZcXXJV{yy0}S+pHgE+hBE>73$~^BrK~eXRCrVMvsNL1crJ<StAkU5RHv5f()}}gr=QBP#lJZabnjm{@TYzbB!bvCka7I2&GpLlmv=l{s)DHGZ%>+B*ASTcM!;#I*A$>rEQV*z5@(+-Vw?ic!kPrI03k<{cUNuL7Dn+LUS20EZ9Za5DC)<fY2gauYa1Ove3j#URF2?VJz<M;tdCea44`3F2W9_BFvS2<zmv}r3;;39yZQ9K+Xlq#lAW#Z0n&&8q{zG@tX*hF!E95=6Wa#)?zH7RNF;JIIp3EYeX^Vbi4L7kt_b-mk&LJUL`B*#$CeI9$_c}^f<wRH8F&p${{ZKj-br$bEPwi#D5?aa~~54mP$DjLR4sjL>v=jMq<*Wa%`d)+hfFp2&2VoUZhDvh=nyFBPWEFms1w%96iI!a4U>7E<*bysCH0e!EgAv=NdYwo1x`~GRP_XCdAFBS<Ep^c=1p@h|pw6dW9mmtV0peaIX(XSzSVDO_*{NlEs2De27zF3fnOl)L{9Gc<G8XZrZbHP#!e;+k}~g8{|e%q=`W0!tq^>A}DiS{2L3il}nh5j*BZV;vx|}DQ1X>hG`!4(%w{_f`aYf79;r*^qUI}PATeVKfJryR5_**6Kp+GRHkc-*6>W{8F?(s9HKP@#jFyo1cg&wC^-Fuav_~tLOuI6Yls9z%2tLB3C-uh0?9>tXfO#vB_oWq3GY7B5{@3FG?s}V;$lK**Q|yZ&ukQ?Va+=%1;a#WfukeBBJiGsyLfW}cn~J^8>Dg~HXdJbf#h?cd5R?bmhS|ja)t6d2fbX(1M={0!u*^@CpO!JX3|D6a=lqMJz>}deiw<xe8li2qEN#FA5=7uoPBs}uG|n6vm-MN4GF=Z$v1PySWSdzgPeW7|9m?Vi4bPuZXQNph_Du9pMUC4*hz<iDM4|{D7EG7w%HB~L0MeF=S+uKh<fI@i)iXUek=%WjfC|MQeh`JeE2BDgAKiJ$|me(M4vNL30Ex5oy6>KA8~Ll46+=#Z2w0yX8?pe7WVkzw-ApQhYV?Lg@_+S`mrreoCZ!3m7(&FrVl+bjKv%(!y!TOV0J3u*^>vM9;2+!<Z#%yQV4+&p@p*}`yV0<w-6jkJp`>!i6N-OtFG>D1OYRq2{1??h{ACqi)v&#R0B;?iHk+!h!hTuLIWj9Ndy2e1Rwx|p$ZHH1Oeub5{bjC0lU4iNzjFvcHiow=QQ7_Ywm=}1Yyl}p_h%oEtM_5EsBzLX?Cx2rWLPR0CQdAT37&!*?_C9AIGUzhnq{sr&wzcd4BjujOFNexz{Fne(|X1YyQbsYTN{b3$j5@21S3ECYn>V7vrT`gGiTE+bdh=9|5`8$;dNjK8LG^h7oh-s!hv}0TOQZvu7TIh7j|a=4ca1sXH{;x!F5W!9GBzgD3XNTNv2D#)TdbQD_1N(KB-1*;-BilAf^QmKt=J`2zi9((w<heXFuE0z~t=jpv?gb!`KFohpoqfqrAPC=kj8UeY9Bcbq!n2-oc+S010O7wr}M>p0f*SaI-dtnz5DDfnHaf_XsXa<-u?<yB%<hDdpccsC22yq#WFRm~$l)n(UY6hN`CmuD(k{ZXd;ewT&-NDNa5GN^6@qRf3Yj0M@kGK6u{O$l`A#Wue`vaX%f!&^C;=$pq_F65?w+U3@os>pWXLwITm9n~AW+YSq~|1DQws7q79<R^UYZn{UAUNb-hLPBuxX3IfH;h7p+EJ@ADFxb&*G^Ng(_+(y-olm3;$uW2V`gG*HhW!(&mE=t5&aAUG%jSqDe>h|f>trT6nYM{s{+^HPQHrQw5_WF+WHx_15>xN)+z0K_^Vr*zb<>5cJKAX(n{-$RV~GF1XEP+IgbY&fiXC`4VYvz`qnmyNpr&QDTg?Jn{5vN%^G;3<jwP*}F{l-#a3`!U@X|25rGX#|&?ubBuoQi#e$!L3?A#KwkT7sa4rW6lj0p5+aav<%c>-x`F3F}7TRwO>^cgE49$9l&C;l>Y*e~p!I=tI1oNEF2FX4Upu=9=V`qa_bcV`%HCSH>|cp3YcB#T{sKQo6d?KcAM=*5}2oHbZl*SX-f$`iHCmSxvu`I)~9(TXgBGuGeBe^q$RXwn^AfOTnY@8ft6kA-qCfIFksOPds}0pRi;dqnG6tpGs!gizjkET0Rf^Tqyz--#-Tk_m{JT>$N|=!`Ry6RO6rn)cd(rc7<Q=(vwgZtzk}l?LZPbUv8>=RI-X&*KqU610wqPCaWuPVU4e9_wHa>r*Nlj#VJn-kAn=0UFXl3gSD7yv|kbM#!0_mCjt593XJk%Cc9^$tCGBfSm?4p7cKlN%)xMJA82WgDP>`lM;j^p#ky$Q>c7aUQI_PU`lCr|Lj6s&-cphN&xJ$8}Nh2DDn83+Yguc3B03A>J4WX@d)roXpc?s;LO!^Z$_c?dv!g5q281Z@u7b2i|2|fxESN>?IcdFkLN1cX7j?ACS;S^0Pp!y_9?oLWK5UKuW|m|9&l(+sz;Db|1e-}n8f`QZO4Rt_ACB*l~Q4$w9T3N0IzQmg5sywT%u41hMHUsp2<O;Bc6T_UY|oO$3G&yJyjnZM56EZ<Z(Jgnz*Kjg8$wDMLPU*NI~A_04kYU68G4dDckNW%ewijd1oaRtB1QbX=#ynZ~+tV&S-Zb@=||?-2g~jEJX#|))Brivy6`+2QW3S1qGv-e&2fsx@jH1iDsvNd!_Mexwz%WVvuMV5lGi%sPplGO_i=C+Y0UrB{w~1g9&7aK5Fo;XoR#9e14ey-(aR8`y;gr_*<|S7yY?mP5!T9-N|}O*{_7K+!Fi{ad%uz=-=f3Z0p79o!_45P%BToDm??#kR+3ojsWw~sdH-0rSm)K%SJXw`L4dJ_4_v*Odw@bPSM@6_InVY8Vi$Ol6ii{@h{uDaoC$1RH#U;d*gA4ypGoCgl6-LUu&sij;ZgDDI6iO^^u2mp9x5;F4TjWq(sr4rFnW33+JxJ(n#7r(-oTC_FAhGuM%{>L?lM`I#@(teG)oZrmGqb6y@rVI`~(p!E@)V@dHQG;VX`rE))9<nB!w@1m^!<urg{|1^6J`(M!vxAMDtdW6to=#Y3of_70Ys3nTqstNUF0IX+8SWM#G|x4?gIBY65{Oy5`T6gSi;i;pH@R-#EWA??I{tc#{b{Wfdr#qfRAmCjQ%t%6z8zTb}|X0eEWNpYq>9-&?*QELE(k9SDEX&spCerF1(dlQ~5Fp>S+?G2(b{2-sFq|qXzWbh@J$n_cif8xTG6_`^%#^1`vuOk6dK~Hbo39Oei=j(c_uHQ9J`BVk}I+z4apgB9~YTp)x;6~i=NP<tKdA{UT^F#;m7bp_t-y_CX=Joq0!rv(Vbk>r114s9R$gu!GBY?HQwW##-Sv)IH#)tOGvf?^59eDknw5PT#7*4TrrfM(e%t>@`)^&h(HZ}pi0cO_6eGE}Md#TF)v3Rfza~}yX!vbja`qJ!!85UgP_vI27@c@w3sJ4N`{WT0~2ySSAW2XkZi1V;I=m3)8mKuSOcCBYI>KiDeCb&>Q>tFcmo)QZqM|B`aczUQ71bAn_`{z4aR4k<T$#0+bI7YGjLw{HS9`c8k2nZ1;vmoXvP+t?t%)<uG6Lx|D27n$Fh89R0HW|(}w~zrdsou<$pdBZLbJ`8tzVj}mYsW|kFvbdC!HEWvG-o^;FOoGLTm_cxNkxT_A-Y8he%b?JGP)2ZPs58&nhxPla28guPiyVH-j^lFtI=mQ0sePSbAT(}DjmOCb&}ByTJya<eFw9jUKU8mjJDs*C9rmv@cZdzb@@AlNLhdC)0ia1)&db=kUKe@_ud<Zqb7BbQ7!7&IZ~Yh!`2mQ6HS^G61&@A)B#F+E!4a`ujwm{QTGl_e8*(~JHQtz1l;4^sfAe{9?51~SOEX<mWNw0?uBz<dGYZ7nf?)hsx^emN>?=yGaFLfB5drMR<CAjXSVhi4Rcm)tz_)U7H(qQ`xpz51HA*lr6>L?&X}6I-B#%!f8(miET=o)6P@JE4yQod{~nieI+n?rXj#qwzdQ6{8Vc-*JOC_eg3&B(P=?lVy^hhsfAxUqO*oe{e`WcrlVwvS!j%p?jIva3{s+r8%LlGf{KMec0)E!XHQAGd$^XC06zVM~lsr<xJK;Lxi}8%wbR{8rl8OIGD+UaQWDWa-;cfj)$VQxQ3KXX|R_?|+{Pz*N*K0RSRiO$pyYX-WM95Fg6@CweiAjxa*pQ@VU)ULQG1&-@^I_r#m^lPm!OIXJF{U)dV-~`h++W*53IPaY;2@VzTV2B9O5@W9kwSI$^TvB?qZM``alSk8tQdo2dUH4`F=0R=Oy_;i(gd!$nME%!N#^~SE*+n~UUbl8cTzLA6z`z8S$;VMZ4{z5_O#501fAqORFSxd%l{WHPVbk!i@YD0m&*@`5dGV@Mjo?TAF@Oer>YhMiMO90ZX<7<Pq*?m${<^O1;VjIzcod%@S~2#q|aTd8Pu6$!u3Fh2hy<^vqfPKy5LSheI(Z5pYm%I1Ty^^u>b(Bc;;K%NEE@lrvLQ<{ouF6YE0++|MYllaIET?9f3-N<xJb*Y3}tw%+KhjCYF(-r+1KfFwIVLf3WQWyvKL%gqeJ8py$mH^4%R&f;&zFhB_33CWHHU5QbRnshJ@NQaajtW|m1t$<F5aLpr-tR=)+W8hQe-upPiEiWf9^Ffs3&Ri<i;k8(;N`cIfJA?i<9(aR5(3=NgaBkbJ&MwpvC1*n;5{Bq?8t3(xr_DkjS%XebV!XF=%K%i@6>9cK_<_qkHpz>|`LZWg#Dm2Hsv;t$cqC~sZ<s@*ggbC+*XoL&XB4@jzD8xm7b;lmRYHu^)xwMsCV6qK-nrttjxw&!lQKU9O@JudBS8;QAYvTNcrAYf133iP{-6Ze8xkW1|TsE^WR$bL3S8XGHt{+o{KnB!t;nEPR5_;(4ZJXCOKr*rQdE3D!*m%OnEt8tk_H<lw1{TN6aMQW8IO}70JT2Y9SC?m(=q9E#6Hdee2s(h(Fl;@`;_IeU>rv$H62MoTKgHu|DNzvE{2&qRJjr6ypSYKqOwlytr1OKUY@%E82S8Pj2`n#>q*z@5ipujey16W*W!=shYtab8YlYuT4cdnlAS~;@Sw#L=XA$W#s2LSLF_<0G5cPx@PM2%GbJ1xtG77YzFTjepEQb848>4@=H1pLbQ5H5NAmL9`Y1JS)6=K&y(@UA4;WoMOF1k`^=vx;Pf2!pzb7qoV+add%HJ7a%rt~jtfX_sFx%~KCwT!l3352T`jL7YyQiO%K%u-2vViU7la@B!`5WnHH&;D>Z_5=K7m*JT50I0N{A?MrM*)VE|h^771D^Zu{sa=31a&ZYYB_4OlXIyf(CnlDF9j7p-su75On2i{-n_853xShy-(tau}QJx4qy(bauiv~ioZXR`T@uL50r-exgGH?!E`h`*L#zYT2U&a7cghh3|NSp!U9%BGXubxx}cBmA!^mK&W5xK&|UZhyfLl4un*89c1Sj-OzX}#w?`<H&{jVWszLph|R^C^p?@`1bOPLvI}#HRjNo8A6S#rk(_Vy?5Z-~4<}w(=&;mH^n`#puo~h!a^cu)q3EBVoZz9_>n@GMid#&yz3q>r_obi3a?xF@*QBzRP!)sWasvtIW*MMQ~>NI2{xhy=jY_!DLmGdC-J!tR$UdvW^V5hGsM`$88m=sJ&XG_np~?3ScK75X=P7=CmWocnpxiYUgPQp$|g?%qYTkr;J=bvqVjxSq);~F;e_=O-lPT2y!!`Yi7{^i7zb%U{m?p6daUgfLJ1^FcDGUaX`JIR6u$lSW75D;qsFm^1>iATQXqQn~1JU>9?Vzo2|W559FX3!mZm`4wWxd?+{a9#Y(NgAf=VOTgeaL9I*FCztvZ}n@)xQs+y(0q5QS~@ty?v)Mfd)M<FoY3r^gp=C6fQ;q0soRl!?Nb2o2i72y2G=bd35k>RA0PTZbk<>KtEY5oD8lqjQZzn;miY$kM1`mT5YfQZH2YZjJoXl`QT`uOe-3|In#4m<Mf_44lTFDu?mN+ABmkU2OM9J50nvu5eustOOz2Ja7JBbLobo8rj{$548C`~F}1fCF~xW&BScx$jm|A~|9xyOdC_w4!q!Guk&k^VNw$9{x^KqU`&%WZrRIEdT1Yar8Q-m8)x^7^GtRI3%Fn;VS}8Yy$8j8o1TbKha=i5q1q;oPOk}6vfRMI{0yzHvR3dHT?Fj5go=DLS!S<RB6N~Bi=SoO7lzYkD&P3hoUgPevYN1=`MN%E3p{wT)NMWAGH|ISJdXLKFF&81ox;a&D;;-Uk(pZu5MDFW*O+0mxkWoXVM8LhVe&lWL^1_#Il*DqA3LO7eSE3aIjFU@KNHDKMsIC5g^kIaudOn4nI~aq@@Pp-mJKh{r_R(og#Eb){>|8cN0?qsbnp&ysK<3Szc9csf{eSkA8#0z*6dafNN<4z(%F#HION4j;Ptq#H|_Q5X+frCScfR^!s*!bi8B&<DUGKF<{8DzyvB0>bJOe9L&N$p#G)(FKlvm$YBV)tr}t+v6+R!M2`$4gRuODVHBaY05^bNJ?A)?`{od7_LNIbJoOd#QNLxNZl^N@1q$Y;KoeJfnioZCJu`g0@kRVbz%l{IRp1#xL@=Yv1r4fvO^D0Ke==xzxrGz9bnco{lT$;b1d{UB61g3~G=oiOx{0JufWssOZ%&xw($VD*YR{<_l=0e5!eAZX^mqeGK<zg+;AoE9@HE2=Ga^`l4t?_HzWRj~r@oQt>RwAQ<h1+kPi7AhxoM}AiSAA!+Q<lCj4^uT!vT>4Rs%l+YDEZqMAQ<bpuaJy;*Mc-c82<C$S##7CG(mL7^C0~#RLP23C(D+F*k}sSbME1&23`(Pz#!DbdqK4=G`c|8rUOfGLe};&`lY|l@}XpCwra7{e=qJyf9O4Q`L?uLgRpZFF+tjufQ+Vum~JdUG_xn>QB`K#-j}cN}xnj%7&SgeN+qRjcRW%GWXzPAO21<NDSAcK;}icjeJIU4hac)Zry9I>xvxnsN5HHU0h8VK(E1&kHl=rwAxRG_!c7QNH?=DW&yO+^8ww=kB{qW8J;MT7hN}mjpNWYOMaIQdv~(?uU|&EZ>0eV8kAy!Ip2oI%yHe@225XENuu!Y*o{4M<R+^-Tz!2UMc$zEuNxrpwg=C3EEgZfR_};0v#ta=AYh<qAq9lY$wXCip+UexS;&P&C1EtCS}41)fTCsZ1q-BkaZyc+dC{8JtV=ndI^Y0_(j2hhfK}$vSWron^K^J2p|c)}Mn+<CE+Zor5fMw0rmIyh6bGeZp*AQLOJY(Nbg@_-j&fLZMs#C}RJxVNLS{!aDxtF>(8xoCB`|TW1f&Ew91dqDFjavwF|RNyaWWdm(`gopgaiX7@c~b!lOf4i7^`?P6i-Jf9#5x3l8NT#;=*HL(b2i_=%%9^l1u`Hja({;#AQgVkH=%7n3d7%x}*UvE-WnO!leRX`Y5I@*99@<Q0=H?B{01XC|n0H6qDZSvY-Wu329b5c%T^>GQyu0%%nV2NDmqJoFb!ODJrT&6$cAY7ML^QP?Q5P1~Dl_WI_N?Ot49V0i;N!sTPzBMw^$@jrK_E2JPNT3EMH;%Cqmw7vW3x3Pn1%Pp<nH<Gc6&&OI6XJ)~4(bkI2$*>$s9O6B!BZ(N3uotM(EzyR%lKI%aMX#z#IW}u=41NCheE+|c8F(DBMkpdT0!i=z!QqV9RlO1vJJfsM%_+&65{0HK_VarBTD2QH0_#nrX&OrzP93W5-;b5X7KF61H5HV5lxkM|%wrsOo)Dn3!6BHCMwr;Z%;CW;Aa`2$ZFld;Na1imJ8VNMiwIu^u`2f}l<>4VUW@GVr(mn3W-TvK=FQb2K_y4@FWBkV)W7G(F<%7=8>yX*KLCMm0AO1TjW9-PxuzwxGh3*}{i`);&*eo@2jFG*W-7S=lm!0M7_P6ZH?L10;cPyd9w(s3<{C3d0U;cdKU;1|MvUKb3_4#rJs)PTm{J5nzzjcn=pY^kq5<a>AVng2tx%pi`_ucSSD?d6*lJ_F~9mb6k%I58b`@hP%5H6kLw%fE-8x!@BYWlLRJA+-Vw~Nw244E`9rb-qO1{iMtx6MA4mNZzHQwFi6HYAPnC!176xbOM5``OEOfM{rK(#*c!k=;MPhSHlKd#iD~$@sj#-O=NAl<w}|EsL<_^PUPY`D90s|ApQ3<3@fR6~fMot`h~$P1Je&>zxnVMrIvfj8UI-PMykz4Z4_}=bu<|WBeS)|L2^Y;d>1(Pa)Is>i2pb!q{{whf11emK?s*q7F8u7{5_6f?$|CM8lK3?$Y%;+xU82POhxOqa6h-_-OBl+_U4O>}A~U^tFYRBVm6U9$n`=T}Q*?J=a<F9w~|SdsP=bUyn-n6fzT&uj%eG``Bz^ZD#ScN`gKgQ$NZvLiunD9{tcc*@T5`q?RP9B~WIFZe{}0NOx(Q&}U8-(%7db)M07ofm$xD_;vf>JVLk8?WPUZj`Nr^QbXj-;=jmHLT>Bwm-nH;fi1K2=wN$qN68q<B!uy`j|n4cfM|$@hjws|4h<5|#g}j21AK4~81@u4Cf=TH6IWuDIde1k>@F9&j13_^zQ<R|A>9`??BC{oU>PIi(C5bwQVsmfOwx;CdGNXIxXVmBZk0MVv65USMr8MGGri$TL_k37Z?A+h`a^d=N38UPaMGd=I+u<{j7>l+1k+t(zilaQ%fb2oH3-NA(a_Kbia=6`Ih~Njpl<s&CBZQC4s7eHl_-xVF3AN|qK=MF!qkm=HCua1`rvW$wjm|TE-L~8hKB$uRWO(#90nB(B8&?|=9(uB(51RykLse32TM<zXp%mbc<AQ8K$+O&mTCwyVS|WmnUx`EHFE3d4YK#E^1+sJm#Vr=h6x2UB@Br~w*~zKBNB6NCxeK{6cL$3W{3iVkipqZcU8+s8>><X%to5i!l4PdsA)L@7_<z@RT32WH-*iZ8LFW!EG#~%L0vSe%Tx_r;7TTBi7pyf6s($P8V!m*CLakD)oD>6KtnLKL4`tDJfZ~dx~C=j=*KyTB0(omA}X}vViOJusBkQnW+qoDif|y32Dw<Tkjc!BKItS&iL|jcDy>9CUaj6%FofSW{21*4%AJ=d>UpBzZp*0ydl&ivKS06<SchWH*`PjKqAkODPU+#oP)HLBX>POvMR~jwrDY^!Oz5+j6bL9B5?Ii&AVMmd_tF}rHI+7(__SR$T@$xnP*pK%!wjD5+GuBz>(}+Tv0eQynXxDJ-6q9}lmj^&#{MtVDF>=p<8Yv*SbPTA7#KE6AC^nuOYx59ggWM_-kjjyv{0=Nm<@yo=k%D<W80ZZ9K77#<l7$jWWgTB*CvWhQIaN1#l&=?yfFr=JeP~hz$}TXEM^UcG?`{ZHJVT~IUq(wWgwMCguU%b0cv9II_BjNN>t<%Gg&THpjZafGNg=51C0ff#{$NBs-{RK3q!g$Z)CR=Q+AbB-mr-)X?m|EZ>}t*0ce<Jr-uPM7d#+LSRJ+d!1AD~CEA*GC1EfR92oL5JAbP@C=5kiKBlFi9v&Kzjt7@arQfIpi)b>9vWRK7#b$)2VP}`#uUg(`UdMXnb9|0+Cma52jNP%hdpqcwIr>Hjqx7gS!q&bFn<3-pr&6|Djei@Wp-g_e*qDZ{wBvq|9hP?^{-u0zzq`e6m2UUTjq$yQ&Mbf5JC^;C`#Jo`&+qRge6sCwJPHz(z3&I;)SW%Pe)kAtg#5ko!FC+EV{iP&p5w?i`uH*Qk06xppt6SBw%Vvx{EOxJi~G<e<nO4@2z@&nE2I35@;!8L2c<h+fA5&Ri*MZ}6r*g>+p=dN-OEt6Txz>b7D|4b7A`+#k*G&K*c6SXvXr{AGGr(r0r3yId&&LV&)fAs2fb#Hn<NrO=OkR$sOw^}7{|viJHr2O*&C&^bnj;fA>96#&RO>M``EH2l-$g6W9qjX_c`V-9r{X-kC~gFS^a~;kj{7l0qOUT@E<yMUVr>tAtO=kZu)k->#Okk>dJ6m<ZV6^c-d^RuWbShgsPbti+uOiaeK?KU#t4LNxp!{#Op*RsE~mQ<3=Rp`nSzpJNDk#j?B9;UX|Po^y_Y3y}rJ^${r$`wL)ZWzKy$4P}2ayjp0HHw!9Ca><$>{^1xJXRVm8pR85gfW}<kiDBVgcW*|+T%cM!FXl2qGWn*%*ZA5I6nA_+WtO>zlP0du?<e<r66{l$%bECqR?QWZ!Sz$h_6DWc{s)3w~I5VoOG7e`MLaYr3hvw4Z+%8xyYE5V9S}afp0UH4<YjM_Gi#nZask5Tb?&YGp8l8^fD03sH;1jtSp=n4Ple@GHXhZry6aDDq^MJ7+kgO^4QRy=^W@T<LrWAk$MVRdIdn-4-W$aQzrKhuIlSDSIh5#N{Y({9-oE1ugpwT>j4qN5eSJTch#LvEunJw715w_OtqrMP&h=6E2xRKvIp3f0Nj()chD++*7noNSGk%2TbBtip%T;w1o|G`gu{m{9u^2Y9uGWO%xvt5jR*8Mv3t7=J$kv%7UOE7o8cGn39AU2t7B8^7#A5o>%opbX0Co0kLHAHkbu*1Y9JM`$2h}Vbcpu~sAguSJh#2CLP3AAg>y@r0^49r9ah{tb`57q`I(hIXF7?^9awt#6sMjludBu(Q|F)KJ%b-+XN*kndF8l46WOvZ90*la%W9pp#&@b*18yodI62lwKG?GO*{<4^bV7rz@C8Xh#F{mB>~B0@yzkO6Hl3wkMtVK$IvXu?vEH7$0rG(aF?A4`c!n~Oy&Rwk2afWU~zh*W7Vl&NErXrh{-7!H_ap|fCt)<FjdgbbT75V56Hp@xybAk7Td6a+==07IydiJ};0rlr|b_AxMbeh=k#H;T!3jL2<)HA8TFLyR&)dgz99k(YW-Voj^y@#>wFDm|8(j3tIj0}+HFmCU_Ln8Zs}rZh1sPs6bE!kUPhtdb--t*T=2JWs@xXHw>_fvR4xuo#PAHT303)mC6+JP2Tt8%6RM3L8)E&nwQwJ%K1N#bHo-z^OP>Bol14DjB9amG(Zyt{&E~eUog}OER_h)Nz;1n*1m00p;=ucI$T)iDDAlibW3QOq_2kN&h4j$O8#OxgO`@#mUiRC<arePJv1R5gid3nU+hMBUg2yG?k^&{C-i+HM`u{Cb!sXJrC-j48>D5Ee}Oej$}O-9%wrj9mt}#qps3IC>R(R5<86TZR2kLk@Y?K9Kz@y7$O@68EntBepheYjhQ#z?tqj{IwaLJbRdD?A;3#W4+tI@1@t2_5ZbV=ztVkcbKG4LSGgvT`)CP+m`V-_1i;$<m_1yVVgaY8sFZd(Mw<Zu008qq0303@2}A;UKpuy2I{9>>%8^M<WYjP<8d5PO#Edn_7=p+E3=9ke2?78BwQvlRTO96jsMwXA))l-iSw)r9Y^+ehau+MpG$j^;Ved`h$Z+i_c(UvqLGVL1KjF`i->^8HtEXEGuz;}F^FZp7#1D!wad?+&<Ni&2wb6L8GzDT{vFQJ*T#<^#m8|7t6p>jZf#P>|blod~J><NAE2r1F^+)ahhohP{GMw&7(jnWVuY7Q-Kj1ciZHc!9A;0EO_L#6vXvpHkRb9&DxcFqHLy+Gy4%)-HDX{kP$^AZ`Hn~23U5~n06@xXm9e0;LGr?Va<1pNWVF1WJLg6nDY&4-`hZpOv^fPFD^588wUg}vn`no%TKs-lzDJEwEqPO;!)~=~x{>6ajr1Xz-N9&(s-37?&FcVL9GAt#8SZ*|p+ktzZxb>iI2r2xm#g4_*XyY_f#4-&xjQVAH4YjU6^vP{aH53Bmu0Jp^k~0Muet?rSdy>|}B<@+;YT8H-?|KXVt%QHFBnL|FQ&!2EsbZHP>CR;b!cl?wkaSH)>ClOH<S%&KL`w%ONQ|jZT9Qu#{KvpIf74kHAD_^c%3<)U>OTJBt>Gm|uE(K`>qKIMJ!S-+c@J&l*=&RFy5w#Yb<u&^^|+)vt8?_C&|2Q3{G#F#Cgsh+IAs<P-Lf2uB4jf#2#Dy6T|I->a{x9A>r0BRLQsib)?O_Nn%{ANvQG7i0=^+D0yZs}BDR--kEzb^N`QyO;s+F)WYA?Pc|gH-eYpfD1+L~`C@qTl&fP&J1|2gq^LriU7cS>$Efp=D3Eh%=p%rN^5P!g=Id79WW|yB7)Nm)+GN%RsrUZh5R?u1A6BU5z@MuMYM_ei`bU;g#h|fklmER&pHT(f?<zsF){0s0rn!o`StHfT6<l-)Uz4*5{2~pVnV}*9srPAUZ<SVsydH$F$OqRauL7|jKQvdG71B2qEVtt?aMRraR`p-5ybE%N-^KYZJPyEi}Qd2RC%|G_rY}69EP!(FeBmB!SPa;DjW{a(utjCgDUpwc^Hon>`C+YSeu4P-J?WKsKYI6+>@zfgEQ(8a}!!~+q$tq^MR|HaMG$u5O@(r)|wx&H0bQI3{bM7VB4d6F|8zcvKM~v^?W$QhK(i}!dv#2S~;yqwnL{_>FlKlM@uzsH*Tk0x7hj~#M^9rskvX=eGBwb|Ny#~Rz4)V&l<Wk3&8h<fNxfd8>pRrEZHT^w>afS-z-osQhxFjh4ZSl3j_5-WA6BNNT;VRs*dWNG)tw$o>V77X?OARnKhwTlk?GS5k&sA5!D?q7sKB|aorsr*OO(!N#tw+LlArf}#f(yi9CL2xB5LX+MMoGAx%@uRkatb*nl9mi~(0->7sjie079bpHzqh!bWhp{5j?i^8ccvuM^M9#41m|RHwDvKPGmyF(gq?%;j`e^+6G1^saofi@!N2Qfm0F{(6+fzF`D;@{WwKMhS-N)|C2KORTo4b)t2JPGF#|v3GP}}5uN?S>`Y#n)i;eLLJBe}=8{~C)V<b;&RgkA;mNJ+bPEj8vm*2w(De8<8{_s5GB_o}`Qm9Cgn|j)%%h<RgF6P)JKY5??G0Iq>t+|y#FyVsYxNT}lCv#rP-}W@O)Y7Vs0v?C3kkA{m1zu02n<VTbLg@IcRRS=b(AoEcn=AU}_Zi$r!R_~pc_ijCU8Phg=><+V;3nj8fIK!L6F?1`GLYc<TUN0<9;>17wzC^K<|*WGrDgKl4H9r^=bgf%&M~xzC)}g1K8rXo=fqQFUa#J<3c+h}UDrC+5-~nGFatMeJ`Dvy(O+fc(YY1`%qqcH#W@#kaF0Z)WQh=nfKW_;+zs!-f=YeshbMKats7mgw1s9h2^poua6u|<?$PXB(7C4vRD^V<AuEEO?3LjG^ntc=MIRlw*x8mHjAz?7(;Ar7XY^X0rcb6zoJG%FV-D8TEzD*w7HTwC$$-n<Qn*e(N)vEB;XP`Ezf)4|4xrU0#`SHE$(@yzG?KFNvI2r(sK$6PWLMaEuW3<XSfwtrR8O_Zdk@*i6u@~J7{SNg+L+#`TRCYDm6)HU7T`*Voep_pPOz|9CvyhB_C2Ir>YhZ`6Uf0nYTIh}rc-bxikygNeVl~DN2e)-r){=o^7+M~z6!OL;pyY9WL8rAZBWRd#)uA|iX~6NZoBw)MOZXFsO1=bb<#K(6{3UsW`NyCpckCGFg~fk)@AwTV^+*p@w3V4FFt#NkB)WgdArERmdiFlh+9x1Sh>L0Pl-ZoZTkvs4XYH(QzttfO64QNjL7*ZOJm&1vWm-HS(zsGo9>egkc*&5?S@QPI$Ey@ZDr=#ttJr$`Q_>*$!VJT6WW7Du%8lO2kP#@P8UPnWhaq}FU^uW=Cr#_zpWhFWb~Wa#a9CeMhD+Om+z=`Dnz?A=egZww^x^*$@HHXT<<4@*TuIIo+}d~-hLZd=29Osyd{R9gi`#iEq?bBm1SAN6WaysUF)@_4Xv!M_*MzSQvc96{I5I2f6AcUS7E!=jYm(?Ro;ptZ3i2G`m^_}L2B))Sw30Yihn<7=}*Zvg*tuPn09yGNiv}T{#LFvx(XuK&wa>QkfP?vm5e>Px4951>nvlbJyM%{<y6|VU1OxEU{nP|Yaw)z9fB^xJkSc&PN=|m#I26GWF3`N$e~g<{5qmg46f5fbRZu`>Q6tSLuX@!^X&Q>6?ZNiB1sXaDEF@<E15YYuV>1CG;_*GTzfk+*Y=zjh)9~~u4d_Y&<+>9DBv!UNO1|c(?rsOg*wSg#j~#nA_O%=&~#ZL0LPPYs!G|}uqLIsxNyL}6VlMFLe3vP9XGzx<3X|LKnf3zho{@gN-UWo9gWJIr12It<AHZZPV+cyL|XQEav{c;cfZOI;!zgExfP8{x|j&^<5reFxt(U(z-Y8P?80r{a~8{feMx?2=)2}+4}Awue*TnFn^TqtG0FD=cxp<0@i}Ppd_G^eOZg@ci+XPquNUT-0lMGUy(7b^O4wKOy7w*+^e|c82QeMErqrSBN`llKKUvkUdB?D>qe*5roG*jhy)YY^f+nVgYZ~8fNgPoYiq}e5Pn2}>jYR(fxH7?_mU)E4U+?+NOBJ=XxK`Y9hcA^~9{OcP*vkA*%wmbx;o6zYs=DQp1cUPDmH<L;^4c-?KS{xyulG*;C!1HJp1XLkokzoWn_&Iw2jjr4ko}YX^FVSco1oAxS%^+paq%bjbt1K*VNu;>7qKoA#p48J`MWodtaUbHj$F-qF19P^IN3{0ZUZ;|452sM)nm*8`v0lhG{QFa0J;xZNnQThDpUqtlYdYC+aw1u2k=Cj2ym|t@y?s@2vvf!k=l`$$AHxWezkQ%>TQ9YIT{(OC;=4gR$#WirJDT?B4Z8G@%Dm1XY#Tuafz$g_Mo3dnl9QS-3YLyEQy$9Ggy%VT70JH{`_dRooad@H&#>xkKdK9E(5cmTO)yp=^}M{b&j`<)qyuTKSo47PDg8XL%-DVt9%ccopqtu1RPt1>KO|ALzQS-gafPOQ|ic7Q*=@+TJ*1a6cFTT)Bt!#rWR>2C$Dxvko5)H1%C1u5{Ln-2C4HSg&)X$at5;arYFUlCTt$;*(eW?If`a@Qt+ql;b=q1iS$@Gxg^AjX|qTxKA<{U%g>J<%+EsNlAn;54wWIAy>YsHwfzRf)#DT1M%I&WYXYl=ph#MAP<cJ4n<tkTr4_|Zpp6Zy6sKRJlz5d;VGh6mC{6QF+#e#I;OzN1b?XU`+ig96^9d66r&5~N^2+!u2cA{n#95k`)m~lIm8b-uWqn!DO<YKOgMnHSC$s~!^%Kfp9TH~Q$&`<4<N2?qa^`@*`k_GEdn^~(#89ydBLf`uYZh`ZuYK<v)dLdqG9{Fd9LIILOuiS3?`2)d>ww21WN-NYC`FLSD}z(QfFz);l$?I`=rvqPa!Jzp^DHiQMw243I+Q5Mr5glRXfKMs>;v?^Z>4jAL|G(|6<q>?U#`7^jS-Y;>{Voo`Q$=N#4~KxZJJNMAk7?f4K(*}9shhILW|MmS5O)aP$f(35~Y^<XJA)DMJG-2$+PKHtW}$BryDvV#z9QdLJ4~*UCcFdnBgEeaIy*=;b`voWKG1a-Op*fcug<5#ho?b5J!Wf9M*ZfO^$b<CW5Soz^EzirBl`LN$7U#OipByTp!?RqMB9^F%h#Ex0)uMt`)}dq~K-kmRuWrj$5u-ELN_9K`W%H0IE^CqU3&Dq$fImirGtvz~(fiMee&`uJ$5JNRdy}MoAma6J?JF>w#utrPvFnR9tG%!Bd~PTEdHHvRQaU&Ia3zCMGuykx_D@CYM|?L5;01g2X*2dDF`5so;g5Rklm_yxV(!={bd9o25BQXrkEVgi6hfN+pHKmeb45;GvL8t&8ODU}QaQuxzj(KVA>Gx3tKB*<1sY)OkKJ=TmRs2<JIZ=Bpr_QHEww3kA?O)mi$VH3ZN51^e({O*?`yflZ&IW$LN-I9MI-y9tLYdDe)-f3tD#9Y&5AO4fNZ?Ql8!khWvRBwVuccIb(TNXldesIf~EvOfLzks^v*l`8uz6Cs?fXug2OZIIvpBD@K$2Y^2i)3W;~Z15G<V*^Bvi3A?HPy|TJ=>Jk87Z44q12+?ZD`BnPxQ6ffW(-0+DOyTt#4=6^x8t(uH^j6N!<LbYVdVm{jbRM^?bfhEX`Ny{{Yb%6YR4La)dkDcPK?=cThNpL_0;dRObYhdbFY8`x#(XKIJ;>pi4wE323@7VGaC6ZQDzs29ZC}sfzSd=h+8?6A`lo+ToVzK==EM5d~?PX*g*nP+Pr|E-eP*oM?iQ2=H~U10X!u=V!`Kt9OiC9<%I#u0ZbV4{}K<r=;)o~<OHE_;<~m@z+ic1Ix=l3hnazRZT5!j+V~O&+qy}v+_pMzypIqvj48S0@u=m5X^NF?YbrYnQj%55o>k(*Lqb7@^eadA=TCm^d94uA)a0RCm&m5S@JY?9t5)*^h+2Gc)IJk8bZl>JKu_CE-fVm$?nOCA(AcvIQBBmUc%ngXxD}+UxfPH7Z>wo$cE?CYiac7IJq2XTZ>n-5y#mCqWnHfX;j3^(Rq4Sj+*P9Aw(HK+mn{UW#+1SO4XH)4U#NX;WStUKz=Zd?{8z4}AZ+L7qh8*v5kr;{$Dq*HF;@FpR(sT!+BOC>r=0d^QC!h5C4!BG^{EoZB}w;n5*qvJ0kH%@!sJc47+<{@<A|(;sgM{&eMpx9KKatick*qk6WKDDXH!XNn1iyf3ezfsCJ}jankJR<6e5=Ojage_7n+(cq&yihm@gWBC9{`8;nQ9+VS0NFrZ;`Dj1UVMs1hbhm_++6fLJ7?IKTRA;Y|?i<9@u(s{>%sPg6RpIn?+5-qV*yjHxNCEHa37w<Qu_ALcwj@n_aS5(=UDZt;X-%fg?aaaWe%U`JC_S%jTpo3-cHim~J?^=u9T{xJ~vyEUZsv35AyAT^HpTZGF^vzr>4;on+hWrTWNjI|F8$i?cJsko0Bg=CDU3|{2JV6Q>ZODD4u7Y2>(AQ;vcMNMHhAW6kJ%1B~E^StE!L&03(wU*4p2!yMkVVj_06RM6HzfOE*?j}aIoWs7zqf1(iojAbUR+R*n4vmO6R23Y7`n3i>RCE>-@e~Bg?ev~y+FEqciOocn+ByVFt^`pGv~-?aA_Bk=bc&0vasITHX6Ucx5pzIZz6;uNUshZc0QH3NL@{Oi;s=&<wCuV>DUGci83D6NUJygIQ{nEP#%}=2_{6RFdP5=XSo&b82^|&~5oNQn;FuWtr#Qt#18;pn{EfL>IAn-9eYT44%I1muvneg7TC{%MDyK?>;?(gc?d6n|GAE@BS?KfB%NMG+iy_s@&|5WXXG$h9H1aT}t2-P>Utq+WgVJlnaP;$zs+s?-lu{tHOT#J7tDi!POZYAfY{A@O)ZR35-;y^H;Tzr|*^@nvZvWmM0Sn;9>&RkMH4sVD+}3G+Msx9?xVR;ZK`S?a?~8ZmjB1aF1MMwENAM;m@@BaE)CjCZfW}4mE+r<_FEwCA?J}KTBBAiigbp2W+M=XN8e04nDaZW38Y74xdq{d!HP*z<M*y`Ma&~fqhJL`vW$ctvU{6&(7jOQ<Y|)G4hP2Gw?}dAxaYC`28Wp&hRopS(NHjYV1X}^b-`6N#hxgO<25|W9$pE!CJ&zLqdBw#yiJjkUFPn3X333;KN?Pk#Q+c(oo>i)qe04o<px-%h_^MD##-u$Uac;GW!dvpFTyRv<=rRHSp|v|wNq&-|%2^P=um-;I012NtcP#rYEd10UZRi{NJNE5i2y-rByqk%(ic#05;!kGVOw1V$prPm^wqX(6*|rZ+-T+>WKrg>N`@BQ^wk&9UssZo|0Y1$}4|jQXMuGw5=Znu1^CO{M_J8@e98w4LzxXedrp=OXo_L5-?nuo1D|F+L)#8{%yrx<*Cb*y)ZJ)X8(bIz^m%+DLZ882WNlBGOC?6{Yci^T%=b=3Sx7`@eSVff*#<jLt75KB&!nHpdqquum`jK;bU;mz`eag@-`eiBahCA-nD}`g;YEzCL6ZS~X4N~)_e1<l8X_&`_YF^pG<(uS~`pSq_xQNrq1}HickKN8a6IKePk@Ex>ccIYjx9!2&R>M)qmX#sjIlyX23@T_8|19hRRoBxoyc#U`O5!#MuGZ-q{&3Exb#MFF#6H>%m}!&CeA&lQh+K>@$#bVGS-(!|7rKNOLaC$%sX#XaQd^iFxnZOI)PgJJ8>|e}uEk(-tiI>GN^L6DO8nPAH5=HHRGt_58@E^ixh3WVdHlOi&EqMxH$QX3E8LHiu6^40y4S@vAjZnWRQf_%1eZP%3l$=M_m54C0f9i+?_5DsjX}G3Ld6&uK^7~VFG{a7mc4CEdAIP|O*1i{)q@;Nl5@(ypLN5#R%OfD|5&IiCw=ilf!1m+)tbl2r%eU_@RCL0lf{aUL1>9bRJhqw@J$0sJ$g)?cs?k+NF-qLZ+<~zMzRA^1yjUeF9Q`Pr)fD|hLs9$Y%Z3P`o)l&Tc?%JFZV9OymDTbwXD!5l8I;xa1d>kOF+}$02B_C6hUEqZG@QM_efSCgJBq9?|X7FI?5-dU1~)i-J>L(%kgn(kYMQmmW(;HC|aJ6F{()L#%0&;Qne%>a2(g-Vy%=rym<W{fwHJOBhb%`fq4=st0tt0{L_v3pqoyQzzQ_A;2*41HZnL)GV|h*(GITU>7jmAwMNoinE~&&$hFXTO&T&YPo^)*iu#W_EnywYvP6B--O$V6rhX58!s+`G<3b!Z#*+OA;5m2~4fasL;x&Tb4iGyFEpesXONLc?mpAwX8Wd(qn_+*cWMFaa$EZ~gyg38Z)c(STEn*mrW-7llWl=@oVp$iXt|B!OOa_;#WFI1mibTi{yC;xzu`IWi$XES*)lG07s%sVzOW;KYcGHXk>l&qiU6)|BG=LRU7?>4wyk^_nbiYrYmjy%<>Bg@%>pj!_koH0|`2-h`d2_KP(RkVJB7lw!I_xl>zsNNeo_f^!Rw_KRYJ!O_&2&`vzKhG!EX$?X@AW8~X>ig57)lI2L=rXr3~S9nY|&{(!Che!EB``?y+=Oz+#W9FNt~1#0c&eP3;IN<HKZ=&vQP6>A116+PFW{r4h7LOgW?hFTrUML!!$=GrdD{SaQazKdXsTdTAlxk!xn%}26!IOdDu@E;SW1T;jd|O<%MdU1v2Lf25K+oZ8&6HpW{O<EG0{EKB~b;xQAyNf+UZ#LlVhAUI@x0{SBDj_aG2dFTBcvf{A10SHa^^9e|#D@En|C$O$_DY+#{S;gY1>PvapX>pl+TNLa)Fq7D1wUU4)g6J`j!hW8tRX;rX5<q`x>K+bOlf)eMuOD6W=(?LQhR&eAb8vQ}pcW6^0#_y9G)y<J;WCObEaU7@<nh=eL93MS~xfH{hsiWv$3mv}SPvxwJ23CtXE_`*d%uXy~w&Wt=_7x8vCE6RI&HO{tGlWf_V83F{B>jp>)Mv7AY1Y6@l3~+;{W$@4p4CadthycT6%acpTHZ6X2go+u#MAX^sTKe)PHO4tXyREH00HG55{2}XH#6nl`LqE~vOn-)!RPK0G{WmLk)Etv_D%fay95E+TYfEL(_FwOz|9qvziFIdEE2?2JiFDOlaZwwKCS@;N_o3890}DPoW#m4eLZ@a5!M$^$V7<V?gg?mj_%${HQyN&_*R@%PzW<s0A2v=Skz0CD%s53wk4p<BlX%Us)(=CUOYKhs^a07i^`RLSS4#yhfzld4D4I@cS%4l+Tu7V!Ec@ReANaiea(VZzY(}Jq%ufX*$vpOt6JYW{Kh^zS+h#@>}uew^nVJvlgo`vxNavh60(8Z4=`xKsFl_dJSx((eBf%GMk>LK6A~>ARgBJ6JoYQeZ!)}5GsE{>O9FiMN>LVRb^82O4SZioYPeoI_I?Bi_-Z5--j-qog>j!WH5av!COTi(U31O}GR-7%oaui`9eY)OM$rsyj2tE&E{o#m-hfdn_T|P!0S8Ps)T?-9!r?}hJ*^;kOWmzRs7pXWi^Uew=3wvi(4tfZ1WQ;P7ipa*<Yu}|9CNY?HC9Hqq`ZBL;6XEd-~+!ixamqIFQPZKLeDFhT5B?XT%GSM*7sYZS6VQ2nnYy_2Uz`fP+HpVHcOT+X?IkRWvsFVB_-=bMPvrQ1J`&311w4WuRCx*2Ut8J6WCk2#XT52i-o<~iJD@pRF}UvbCqrp7olznBf!NR2PK(wo$DFjXqV6N8%(FwQNeVU!h#u)nuca*yatTTG_WChOng>t0Dl~xHUq4rA<55Ev(5TlgJCfDFkj;d#91pfie8{gZ;L1%q26njU*EWU7<)z<Btd7biu2I#yC&Z|jzQ014uk$B=DLK<=2#`61J^Q8YR9{VtIO@=(HWW%SwAhDTa7278G;kvkdX*a)^=66RtXi(CQQ02=vOT`Tv4rr`&=zVtZW(vjsyQHv&H2Q9UpC)z5)$|bql_r8}xZ{94WuE$hq;51yz_^)d?2f)j;Ji)>%U=Ni<qlsrjic#c?$tJOrb*UUi*5d}#ZLEgdowHZ91vLW!~hP**kPGT^RxN4J&8|4-ETodL5XVB$qIMDf2;%N2s25kGC8_xit3@StHJCPXCnh&SqOEdYCSP86Ya?ug6XD?yLeJ&4{WJ)i&M#&EtUvA$x$4_Lw8VSQdSh!NJG9^55Z|6?D5DRiheKHz2?^=+tFs27*U^{$5M5%I3RL-b^$DQSnjWI_uoD|O-q)r~B$!W_CUFRX0Ov>?x_MY7NhojQ*p>3w_U{Ze2LbMMWSf~dembnVc@(--T5w!CKAC=<>-h*=dtwm6Z>7#p@2VJ@_W3;i{E_@6jX7V=S&$NTQ<SR#&E@a*#Eo-tXeVw|oC2hVG3tA?V9DVm6bx5`O(QDY$RW(^)!m3u=!zMiyTGoURPx;J9U7WU%z${^6R7V0l%eX6{H7HW8zS1(EW4t0P+UMQ^)-+@WC^g7?0aR392Z4@)h$mmkcx}}Mlg33d-r>H<98V@qs_>Lhv`}!^-aAmbQky2{a>k4hdRx*ylE7Wt;$+&&5bw^&{)m62I=>&x!+hQX*ayq-|_2^=!9^;onoOz@cxfJ5a=L})@!rt!+yW>P)E5f}tama2?;MT1qGkb&dyP>o4akbc;1M}kVM<f29-2d-sb0qRwD5BHK`vMSXwPyuWKcD*>SS`6u<nGg8s3LG^)8^n_#gd27Lr~LoQnc-p6ZPbf)%PRO0u-FIr#LWG^2{C0eSrkQFFI%D_s;8jBuZIRr$#m^2@5KA%Op4He~t?#^e9i!4tI0M*r2U2VZ9G}hI6AvKq%;xAM*5htIocV_0nqnSiml`_zK0wC@W>l5L(~0{Nbah-G%s26Q|N4zO)k~wvIHA+o%dM(6#*-ylZ>wI>AMYiJ^;7Lq{liR@~aredL2qaFg5(CJF-U#07(%PnEG+wgI%*(e2GgHAL?zU5SD@=Szvj94Jhi-`_TNWlY}H5}*t6gD!3;hX)p&!UPvtGrDp=x#_a(^#}QJj4B)+kCDpOxe)o|*8qT_=xuB9nv`Vq7<N^11=PUMkKc25rE$|EKa$XEtS&0FlCQPPtS>pAG^rxP=_(hUc}JtYAdh$gTLo}MT8t$XUw2ENMN~#32^b1n7B^M{R1{}{A<MM&3=Wv}HXX{ED+pf?43w+jKoRS6GP{z`-62h;_ri3*QL7+F<Umku6BSJFD{C?q3xL5+YOjUKnV(JlegDl4@oY?Fb!Oporw_XrZ8J4X^nm@8HaBw$kuF)59sIfj5kqe!byM%LWyS!}oM%9{z{_r!6b5vG1`!LvgMVtn5jY^S^c-Iw&Z!laHHnj^V1d6ubxf5uC2a;?VSh4&(D*#E$7k<w1nX8fy8&6o<)^$aqMc@mL1263kl|hx=FM+fc1U$c&#-i9LKlW-4PaVt5M+!<4_K*gERpk~hd4qz-c~+pclipLzGc*2hxix}x9~F35m#k7Rkd}A3b7PZGrVr)cySaq{#w>!F1e_`%fl^wai@;hOD&!L+INNsgIw3K>sa87kA<5V2qDH8T%YkO6R0Z{P<Hg|2;s3t`y)|S)11sDvu-z(-(3@F@cUt2pZK@v8p<SyIFqCh-c1371qYodoh(RX7Vhb~Q{uUi`SQtXLFYmF;YF<C!4qSQ{7xzYUUUmA7mm;`j}@WiP$DCp5>ddMP>3R4u>L&`>-;Pl;EGBmbn*2f7;cJMurG3(mj^#aW%lV@zD)#&>$*zCfpX~})=nc?Dn!_@!?Hwb=z{t;<E1`by4k9(QgC-b-Y`}vNLIeeXGzB=NH{>CH@JVy&c6D+0sE)~5A%T_UpY=ExBU!V#gs>AwO~b)-UGIpasYS8Ug*75JS5vC=|n;dp~ih45|s#11ln5R;vmKDdOF(M8*y(BA6#P3zJSs~e{74SA{=?RYUtwH4r`W+x?F}Bn7Pq>v*~iO_J~P?sTNVWAH+NWEV1_efz3wy3!n;l;&E4V3Pdpv`?O*hYc6ESv9W+2|G75=%5|s>POOEef3+(BjhGjyuW>ZeE^jP-wqEK=D><vF#^I?kHsikW?nN?Tw^8ZjzN@gG<By6gT#gtU98q`a#^J$^q3+F%9%H|hZy);0{F;Ga>4Oqztpd5USE!_ST%!%Jb4D-Q#LwTUqgzDA61|4#GkTd%0%)Jy?s&(aZt`cVE2I-38<MC_7^!i=T8gORQl)`2Y8ujR@s4oF;-$H8F(}brccA)~&TTlWL2$1h$6bZDXNd_hSmzj~)m6Y4=Rle<Z)=98jkgZ2Oe%T7&n@%`Km$tm5aW0@htqxPmPe=7ED5yN-O}i&DmH|LCf|)l_@=>`g<vC30*k*?W1Q4z4~nvfh-I1K6sBa%kBnji2!*N^P$rI6eQ93Nc_?Wu$CL&ePfA0oRtWk?8m+YK-n0eY`fFY11bi#nOX=ZEq*v5c(J}T|xQ0B8XUE7p{Bx`TzqUyY2<oQKWK5}Ti7U-9g9?%?go8TRdPI;m9x9h{KoD}yhezjU3R5<gxzkJV{CPPtaD%SL3R!?>dXyz$wUxJw@W@(hL|}ZJGeWXT8B`fy_npgY1dE^QFBPg4Nf#f)DIEI2P4WmPR6n-Rq&KoT88W0_O>;$PdeThl{hQ$@g#LizYr!)Ng!Y|#f6$WZa>o*#CgloWfw^&syI+J6QMTS}3xyNP3+33lZzWe*(U~<umcZ69z0WeagI2NI{oJ98vm-Be5Z^pN1p+4WYGMcY*c4vCsW@{c0SLg46=Y0{Ot$<$SI{2_Iw&98a(17PNN?<hWvMg9CT{_(IHh^!M}w@1#$Z3v<=c#}C*v9;irN_vx3{l4q*E<l;@a?ng&e=b16f09V*an4k8&A>VjUQtX$bpqJq^QEjf$!(HBj!=g@Pfsv22~Wj66A~nXPE9B}xjpZTRTa;5u?BJ?_%SFVdghbt-FQrt_K(J^bz*?GJe<-Cpt#mm!{qx`{s-JTBZ96A(-0C%OtsW~}w1f@?x*$sj`rLiW@4aVsVrJeEu6zK0rYD`{Q+xtyEL+5OX=Z_CcSGLFI!l=H{}y381}7=#D&R;|FNHE9%sjWXJ;EXk3~=(Zn{C4b!j7}r3js_%C!h`oHks+h+Y5|5%Qpd!HJrj#>4KW_`uf1zN1;P+f(jeVFd%k6Xp{9uy^=2c#{$I#K5xCnv(0pX703#w{~kIs?vNo=r8ek$QfS=JzZ>$qZJr!JAaIj|OfYbq52t98WzfCYs&2DZC_U{&8gGSeBck$@X;Gg@ecj{qW++|}==z}!gS#*)Qs7TzzPl{_tb3k6@VI?t1wsWq4;1GYLGBV#9w9r-Q$(kNy%GO;}VdJVkiD(c^Z`LqcHvQSyVE$*$I!K7pzQas-EFTb&sjjS!--$2b}2Tn)t(^0RO0nFznYN1AZF@}jY^3m%@xbEW>3R%Wj@v|iXC*i#BVA+<sm?qpnM8Hg%@pMZ^j&#%L$60QF>+MyaD|;xuwtPL`4#YP`Ws?y;h45f^>-zV^JL${@z)}wGs~WsVXybC)XLH8;EqPlbKrm^kw>IbI)oi*@7uXet4rTmik8aaL`;6>ZHO&%d!8HaKk1;=WIQl4D789uY25DbFYMOC1%R7KV_JNaox1tWrv7vK+);DjE5)4{@=`9=;7&Y|#Hm#hv2@RmA737T3=OACTZWd-n2o~MmMK*ECX%8xFI|!G+b<Se1_*v60cww28ams=zSY`JUPPR}4##5f(Uh2RHjvr4;_XiVL&Ii;7It|0i)qmP?X%<qilR8f=;j-vE=F}GGkMl)&(qGvH{+8-&ru!FdlE&P1;6zY5AW+tE$Sj%A#lWaV6wUBxZ!|~1iW2+u=#<YuYZ8Vv8$~q2BMgM?Gyn3pzI1l1Cb`g5r68rWK2Ey}nP))kNQ6x@cYo*RFxJCqLQV$cvnl9_5TW(3G9VsLEAy&mvHELNq>7EN{oBTAK(o<xt}}10Ta?pQ7gdTWjgic*loPuOtY2j=yjG7ThAauN<=K;{e<_xgS}`as{gMx+z80>p^z|>nDDFTF?fEK})KU)LmJ_x)8gC|OzIHlHHyvZWmP*(K*U#odjyoZZv#K<x6+iPIS^bP<J+&VOHN8@2tcog)7Km1<2I>X%TG6UtbM9=C+`13^n5r-mCrh88_Hl!=(@rpxDBd7TeW9*gsqBhY@UBDV8GW5=b7l<U6&r^?6ZL|ZgRspXYTsmC*%wG+n^lvS0^XmyDv~hDtxe!S?br={y(xTq;|QWr0c{TpmMj18EHT<kT1+@i9}i0~t~F$pY*3{JE`VFVp$6a!AijeEEKN9aP?hGWZAUa8KO^j8T<`lL{vTdP`(+QaZ%>6N9r0FgD>Y|)Up^sZ;(}ZWG_;_TfUwd1R*G>)&qD@RT-;}@hJF;TWpk=*wH@>_{d$76Z2+Kr3;+)j_^;=K>zKYEy|*2iWm;`a|J8$J8!GZZ;i=1SOWjFscDSaHZkx?)Df$75t&sS9MAC~l8e|?Eh5Eh_HJl`Pk*6{X_BnGrAM0TII-;dKst!3l$2_DRK6cbG()?O8n>2E`|NYLJ=sff4F8QE(CPdK(09#Du$5Cpk!Ix1nivCBbV&Y*iP485E)$&*VZPQY*U3w`gAXcwN(e89w0&)EFp)MoD<vz2|;ZdpbHX9YBWls>R_=GBzfKxTOUzw&w3|a=GsL48e%lhhTm<7mRK;d9=7S9^;pM11k)+r;EumuV;eO=TwdpO~g7X?~*V1lo}l%QZYA%-oENG-v7MCoAwtoN8Ek&tJ8yl+w(_$ABK2Mardr*|ysx<19xLQV`ZEd)wh-A*&R#5NNi%-R**dTa|2jB~V2IN)*N({u*KMrJCwfvTI}g%NZcy0M1_q4$+88hHP}Bo<I;4iz7<Gu<A|3G$K$OkY$$fkIp|9YcgU=AlR%<0@sn0;t5O?7ox@ReQHfFN}LE2{Sy&AbiLi@aoHvWjR#q3g)81oJbdXV0dPnlujwj1<<@)A2#y1pQ|bOYhb?)+wAxncB+HqAu2(>>#~3-Eb1_u7!1__DC>m}^ovq2;NDbG^i{OlLO|yrZk1isRXQrlvdGS8yX?2$45;?T16e1c3%xj=dLcbhVVWor$mqAqy)8wurfKh4qcTljBRgeWz_^D*KzG5BJQ=3fXlwXDlLw#dgUSu1+6yl$cQ$z6#?Aq;Jh=4;s{IZBwu1+tiRUNx-+t3Z6_l)m1EX)Q0raJ|B<!EZxZk$L2gEona7{Lo4pA5QKUlL(z9);mJzmhuKcmb9(6k5Gf{0TfolV!twkjiSQ;X$(-{xa#WyMQbMg%7wuIAe+Xov?49h?PV`$$I%C&S+;uiw$xo`OxKU@y5*hO=Pw{iq~V$jJO`3Ko7_4}@xtd*X>2L+%`qa55~Ri#b~+uC5A-EE-YUf6$bCk$|t+1xNS6PHtO!Oa@d(Q;Lm`^x17ngmTW72Mvom;H&gz5s%J1&~6eXDrW#>QY89zP}(}M2|Lg<ckgH`;Vn9qE!j-5Tv!A=UWj<VtTsQq$hjiL1e9ZtpcymrG!jl1(8;sFyDi{ScSlTVY&E1Yl1A)Xln}B2^HJB^0ls#h?GuSJcq>?Jz+*2Xg_p*Q@W%$TV4u2sTVojZ5zu?NT#_#Is_O~Pbp`bHU*rt3EzJs$wSzaDPs_PVk(Q!lN3xW_yX3bJO}9X{+pE|@=T!*XVUVz?we<dX4LlAdu0@$yZRE0x^D);2w(_g{@VQeC8136k)qT3Gp(=6e0Y3QG-X>oll7gD$lJr)X*f5kG5yFGKM1g%U%86(NBc9Wj*FBL7bug^{j`g{`*&aVi#V_bxR0~I73L_T{O+W2jO`_nU;cNb^PW@$sBunGzk3@6dXp~<{lMV3yt)0cPx68p%izD-MdO+~n91)g9yYM3+dlbNXQ1>86ukXPx1*G^~NE{is_%ebjS|v&%P(TE=BK+>y?lSR%-Q6ybE~{-pch-6Dac0K1XgDD<jm3+(l(!p<UI?1kK8BYe{dac1(bUe;d{~eTE~@x8RF1dxQ;f-1zspwgunXlc;5ybN`%3(S$F|3@<QglNE&wVkf!NAbxo~<`muoH)w}`NJ`G-e+;zGUJK&#ai1U#$ahFD4!kx`I2HsGl@4MLFFP#^F@yInU4Rn`)`71QlL_<n{50N07RI~!S^tOh4{E|Mv?KD(J=A%!<w3w3kEUh2s0<%rjk0iPKyW4^T=ozvgr`k`YtT=>Pb?J9pHx#V1EKTRCAngT@R!I|Pq5{jQcL_haC|7G1N_M(<s*0;vaiwheW>Q{5xf590CI=8U+W<Ve$o4z&aJP%wHLqQ87Q6k}x!O(H}3E~7M=b|w@<k6y{ZvhOG3j(UK)EDnhCUk}&fO7C2bCL^D&+l$fHtYfuEc!8@{roeF<Gf9Io@*#12VmfZ#E^^#`$9_DoP+!PgcO!SE0?<8t+k?ql?C%5D~h(n)wcCX3P*H4P<Igi(Cz5=c>%$qc~tU9rXngY<Ep@vi;B(Eno!eE6uc$pKa#ZRV5~B+BeKx1QC;9B^%O__>`G0td%zGwQQFL;ykdG!aQqfYryr_;kz6H7Oi@(i!2tfsUioSg{Su;J6e$plD!WAq__IdLIADGTmL#)&n)sm=o#HR^{-5>VRBn)eXlY9)=RU$(j{{{N+!^nhzt@0RUf0f;t@{K@wgN(aES&_w98xzIC#1kocPf4_pv(WOGR7D&s2+=g0z?u5#E?r6$mPH98NkC>Mhz;;DN#U3e*)lP`5QimaKDJ6LA!so5MY#<LTk>fG^(T3^}H};px_y%$9vcd1k5q)m}1!vE$wynQS_Y<x@aEQ^(QUj&b|s)YD1WkJu#qAl57sJZJ})z$L%=nrXk5+CeikNB&J(F%UAcSY7!c3YZC-uQ|slJs_3eNE+Xo;iUR03Pxse+6Vn>Jc=8G=#^j5|r8}T^mlzF8=o2Tls1*S{H6)(Y)Y@R@ZrA3Tk1rT6ba|)u%-oV{(=7$nMCGRv5}SnR;)a740+@<-2e#2fV}X%lH|675ML-?+`M#q{f<JC39EAUwfJI?5R?RM_dCOfqBfHjb%ZG3WDY2N_mOL=2m5U21{wuJXUBEyd6d}_OlSjQSxg^>NT6LwFx8n;{QqtPmq{@j>m&EG5cCtYy!vs05+QG?s)Pd0S9HorMnc93XHesZBU*viO3y)fmWRVN+jJaR>CVcu(XAMn-p8H*Xd>aDo>FB7Pcc!+fm+8yA!Ihe{EpLo@h#JRX`7I-H*pX1cfuIz=UQkHV@Qxi+Bke1*k@9h@ZT2Gs)hI4zS4dWoIf?h>b(D@`37W;vRudYz0&F@FPa6Pn8V|xr@$@>^DQa5$-L;MsAz|rg;3Vy?E+qif&3CM2yYB82cAY`}I_XB57Qmj!mvy5Ql~k+qkx8(P@b;+TB5}HlVput>spVW1ivSfhmcKq2cmsbM=JL)<bZuzCg?p2Vq>v_{TL~Js6!i>VwHbjbWXI-0*=Y!Ul!V;w{6PVfa0uXCGl25m2jvC=<iuIUlee$4B6oy-rpTz!8e`fkavdzn_D;CI(t1vkLLiL%pO3zZac@E=I0@ZWuW~#1en+O)JiI@={nKAf*Z1O?*(AQZCfZE;oABcJhqLX1XY@&B+gqPgTPsv>xPHs*Oq%9M#^>cXp<1$Ne+fur@1d|3bfD#Z%2$p`#Wf_XMz&tJ20n?pIr5vlU(rrRnKEW^rZ<q7y0-mP$shtq$!Xm&^gVuZoP|4e-N3(;2QLJKT7&tvFY|FPIFW22_(1Nmqb8u96|Kv>okZjjmuET|{l51F0d8Oh(<jBOSZjg!8FLy<pX4wp5C&eBA?vZaTR+r>cQh?<OJlD_Dp>-6gXld)5?vtd7B+h2-!c8Y#v%98-?gT8wsdtYD)N`r$;*qE->7~oyc3PQe8S@0yV!*;A}j>kig<KjY*eq&d5uNfH;T9h^3U+dPggqY(5--n5cP4&EZ<{sFfF8t2Ghq%2EtY@_-R?s|KcoCP|!q_{7$ym{#^EbX=Acf$O}uw)q)!Wiji?UDDkX36CERR-}iacMm=6$Z5RZD_9iR#?_((sm?+WGmnl#$5RpF5L{(ZK7n|)=rGvRk(oh~puL{w_U@<?E09M(Iql6Jzt6l`L+Enk7p0=mIDztUXt%wxq-(G*Q*k7=52yp}?7*w_p+=v)L_1>Z^)+mAK2A5~)IZtV^sH|kRn}fD;Ldc2Qn4wLLl15fgZZo^gnw%f6LId{`CaHF1c-OgH56x|S7LaWA+PUh4E8)>ar<cn<#5#7P*nnJ9&U*WZ*(D~M7kaDlyH<#$>YQU6B4pvfLZqpm?J|th3IJ1sJjg_Z60C{Ybm@HS#2(4BVZ|7FVQWk1pvr;lZp*dfxP;R<!`E=xLC=dGzxYw*R0vKB4#9j0k5t)~HVDms341{A(P_}~>OX2=Nd4?L$TYoYB(&OnSi>E8gfsaoNnjfZz5s2M$3OUCwX{`j5mI8asU|3D0feSnq{Ma9Gf_&DZB|XQs&}|Uo4Ycsz_43C%|sOFH(W18(Ykj!;He-?$sL?8aIg5uHiIT5A4=C`G*J`(e2zF|nK_7HR3R6FI*r`0inv{vt<nJ}Y6O&B1aWlSuVKGn?$N)6ruLf(lbB<4E`vsV080a%n)6-Krr^^K?atom#yn7GvjLaOye00a^rB<Wm2mERle<h<-ysl{3?Jg{3Ak3c|9o1M{b~S00?_{{8bkHFg5hWcT@dS%u*uyBRvgkJGDrGbLVtszN;Y^P<#4g?u5&n9=~HQ?IPc844>^2@HYR;)Gq<=O;J%%P`ZVn<iJ<U=Yj9fv0F*4OTaH3go*Q!mxUf1o_F9c7Gs5}(OWmO`sBe|!efKkkNc;d9>?IWdAna2XcZuHy><ogsYfmC)<p3}`>w<p2<NB(=eQwI+tBiaBWo_dK?h-Zi@r?72_bNR#8nAO07Z_2|%%VCf$}ecMx4AFQMZ*p?K9obOU)VOE0dqy{^FZ`agQ;4VC#6iZKTKue;=dFtRA(cUk8{=n&i`(y-WW^<VZFaAQ)R*7o>S1!<%E`J5Jz<vVlj^Qa7T)x{DGg%d0s?lG$TlPQ5DfgSeU>4B_Ho3o#?TIv9Vx#7#G<$3J{UY|8Uh`gC1#lTt|TxRfYes5`h})olzT0qj44?b%tkxfGSw+aVNWJ%@S2TeIPS&n!%-nCth)w(i#E_0FVqnNgi@S6x=CeV5O7;#KikMAXVJN|NR-H0-M$@8B3<;Zrj9rD=c3>>OhHS^m0_dC-nJIZCHiGwj8twYsRfzhy=x2IK>w@wU?ky*U&=sMs5_pftFBkD-Y|)r*Ea`cj00v>-r#{e1z2wLc*y%m(~IfBwyk@Mcb0gpPul}bqWDcDsPVm`<s$g1KuZmBfgr9oJz!T9X;BKYjPT!LvIhBA*bY5U?V;FSiV*)xl~t2Gm#aS+en(WqBBB#gia8irk*8~w?5AUo&2v;olj5WIf;$c7TXCH=5msWrK5e(KYbr&!Qe@~>=`Eq;{6aoG|ACzRXK&%fxA9W6E8!_DZNhiFu_5dL$H-IPu3$&B>-6k44-5^@{hZ{i;Af<bE{Fq2LhH>-=dW*TcT1j+YR`c%c}5U&z0!;3ppN?4dilZ3VDC-4F}-}*=fM5(brIp6b|v6S@k5b^`$!WygJIjj{*jn{ddwEES;?<a(qC`%MfU?A{V=Wa7(M6lr@gEH*k#pGVBO6Y%-WWh*5((k}T}uZ3J2xn|1VVpO|tnq4WhJPUQ#|F|ux3jTQ1drgHU$xGnfLg#{uHmC1-vVB(1R5UJT(6ylB{CXSHw7QFIR!lfciuRg|&&!J~YZn|p$top=p!=Z%M4nY`UBORD=;BI)S)J#+_xbn0TUo|GUi58kDQF|hK)KleLZK!vdQdkEA(Q?P-HFLhSOwdFtow=ecFd!0g5NPrrg=T4`8@0M>xHQePE21o;@9zVnp8N>c7cGkzJaV}M#nj_uRd&LBV0t5R?loSq75?_+B0+{-C;e>M1W?l20cA!1=U)*|LwUpW2L=2Dml6k#wE?%H2pA<)F6j8<12k&pN)gTZ^1W<#hweDC?cHBQGL}Ii8$oQ7SAG2xOelRkKEaC*TL?@}!SstH01d|z@BYkwwaBq}@H;R6ChiU;=XPwtLi2XvJhzCtv5+Lj!}WXI9R#{~JmK6t7fijQ>PvB@khP1ACxSeGm@^Zz%)(SFfJ@a$Qz#md`dd~U<IPJ0UV`CIUn9wgprOl$fouScPu>FL^6Yf^^32S0%4?aoMREbsmo!wSk$Unk>=ArAA&_PdQ?$j<Tb4+n@to;Z%e+yGNdz{SNZR}7oxZZOkz4+uEvM0|VLW*0_8yOL%u>xW43ykKS%ZTcg$puX{dHuAH{IL{0TD{>Q0)Yp`h6Xg<iwdR2D{Sl{N_mB4UYRhGBO32Ymc@PgxBqvz0qRl#K$C{HtEZ$;_PDymy6-`7rMB{cS=<3Uu7CIa_s~4L$e2&7p821=<6QP3KDp?_@r?$MI&Jf9jyB|r0435C8kU9KPFc(f0W$fl>wMoOJC5N)h;l<t9@XAM3KWL>7;rdKsxZw4?hH{QE560(?lsMZ7k%#r`dR05CW@ol&1f%*f+G)sdD0yFx7^Y5dhpP7mJc5Ujam*tCiUK+0sAj4W1ElrO;*Tv$)pCHxV=M9T&##y=eZ-%f&W77;18Omoo~*bFz<Ck1Q_&K-BmRhZf5e%E6FrCf;~kPc#Mz;R-sIv;NcIoB$d?2CiO@#1@2}tl$w6pMjo0_X5Q?TAaajEaPCWmmu>ZgODf%FBS3i_dD5J6u5L*jyN_<?|Zw#VafC`A=Rmsys3~ecjZi`>8_v98Q)3iZ^tVKN4_Lrz~(Gz2!M#SnjNs2P-NbMz@!j@`J%_^3SLyp#ksTO|C9+bSD>sM1ZM5cmb8S}(2NqP-uzEQFO9BY^pxIsl$Vj)oG9#Xy=r@~)O3!-*iv_R8%RTJx;PTJ{?5C&?T)@Y$>F!={VNNjasNAr2$Xo;?$_mr@QRFVvH+8;Gs3@x;f&zGIon16(9(^KWQObGdoYGuTOuau{x}#le)XC+&U6<Nk1tEhKZsTtBy<>_=HP+aJ>t?87^O|hD*+AL%K}s;IBf{klL=;fQV**@!6Fo?+MW=&&WSVnXP1MZdi1w^V3Z;^Hsg&@JH+5NE<F_H{OHNy*=^hTZUmZn8_Z@HjL2;AVU4_Cm8<gfmkcrk94L~`m?ZHLOBE&t`ABdGvhI=nINwp@1QeO*<0jl0Lh|d0*wK{pOW`XkCZ1TPU7p1YY0z|eX7KBa6KIxa1^hn2of|D^m1l2=gFBS#PXhG$>ko6J6m0NAo+L5zPE7*XTbYw^*I~N#IQQwHkqTy#_?+`1z=wi1DO~N<byP9n8?@`8kt07CVsh_#-^Z`)1OsR(YK=_dZ8z}6&_mg51d2<^oa`$)2y|NHOwKoHkpl=C?41z*h#_cuSR)ib7txd0dnHx{9tv0vYz!Lg5O|LZtTB=;4zev~Crh4dGVer^KgAxF;mKDii}!0lZOG4H#wLyIStbg+a*{y!4i~uiqu|ZbkW_=*Dyb1S)$+v+BPJ%mMyqjz^Iv*9>Mz4@nx@wfjwenh$OJk61-nt=Zw(Deiode}<XMNZ;}^O}faV4KT1ya+K27Z5yeGp<BY>{|{|Y_%FZy`kJS7^1&b$Hv;5IeX#po<K_`ifSvlbXuB-__hSg60uQQgOf%RvmHWpQU@5i*97Y?0CL3WRepE<I2&K>rx>$udo75FPpgaI1|JGQL>iXwNWWYkT2F`lIv07)~9tJPc%j89+&k<F<i+RLi}U(lAgzoPOvUOZgg=WJ*bK4Jbw%!)qA%Snv|s<i{ZMZk7rcmkI=8xRihxP6qg<qC$U^+2GoS`~}nOMjZQMlhnjJN`H`=k6$$3v76q_LKi~AER)R^JZoV2fkVUU!4hSH8LdDR`+zWHea#0qJ0{LZHfdbzB4Ivtok!`;#cO0K1()klDY`3AvkMVKfhuJM1lwl6o$K|ygxuU{x@7@NzXNr%=xVd-Zi+)WB-8{?`v0qe1G}FDy*p{!xxuzULJ4!{iV`anF7Fb$J4BO!FIHOd!zNG5DVc!NL95p_6)Gs~Fzu?+fX7I-=KGoIyEC0;A}%#ubDN*|i4Or+?<ediCc+i9l7pvbOXDM-V)uVgF~1nQKo?`!!o@g}F{oEQS>j%OlyBJsxymxkT1=FrkZj{TDwOjo!Ko*wRoqxh{L`gUsBAKw)3tO<8Blra6p<4Zrq?!;>X{R;eB;FXiytPIU3&J4Hr6edAc4{ye0cvvIG$#RQXMIrvF<VAWL*+6F{Vd?eIH67n)i9g2^B^qy<(UVmVFqe(mBT^9wPc8*6~H$NcFk2d>%lB6&Iv&rdIH%qHZGk9K}RfB}@bpD=q9g$(DPdna7OFWSW_EU<<bND)OAJ$T;>5ntVSbRmf1W>hnOL!+<lKy`+#V5;IgPQld7{&)5mpq-VGeokNi#xZv$yz@0Upr891lG%}s?b!;6&JF^Wd$8~I%M!F@T7NMN91b`FCN3)-TNLk&?GSNW}lp3M_h{g|+`Z%$ZVWIo;hmc}VdbBo;j+ZOHzqp4?Bm^a4B?@3Z%zhNICy`P~g}ltHwaqc(rd}5Lc&a{e?>3$V-kDqs3|va4dM|K)ro3CFRC=VIf+M_1L4Z=UuV<XO?C3DirS1Xl?Z&JrO?^B&ay89N-ro>-IRjH{9>^#FJPJPfW&uZvSiqt8bk!YcFKReVoJHU=M{U_eOjve4k|!l&j^s0V8=}0`Ik>uvEhb~2oP59;dclqB_rdg<0>eUQQg_dx_N1x#n>(=uP19xiA6JQdd9oJ%DYI}zqcv;cAUF-WL%o9Vstez?KsnG1cR9s4R0MA6^A5er)w~(Ns_y4_95p)GbQnp6?H*F(+A&hFv2z_l^vgSn*LXCQc5vN8+G6oo6Cv=UBSuI7O+K@ib+n;l=l+IRe-wr{SS9S<w8}F)x!07<XsdcK<eI>HuV{sJ2=y6(p7)vIzd0pk$mvmZ=pRamB;$9jN~XD#nHD##4WfSnE%s8Tr5j#04W*)m&EQH3XjIyU7wQnW-6aiEu}n>_A88(*qR?|z#GuJmKzxn&&blU^LW>FzfqGiFAtK&LuAPQ`E97NQ2-?eJGL=;vH%_pq<nK)gN=(`kb(lR#k+AKmZ&Ghc?rrNcz?h9dws=^c;z=u|!1k@=WQi_V8;*!crYjE0Xt`5FR%6^&TiM4TdGKsN6`bHu2}pd-cm4F@b(W2tjP2qqO01VlKPj<Pv-lwo_y}j$O=fE=zlXvPh<7$<k*V&fQ(yB~g`Yp;LY=bvSDS^W@o;Vp?j<k&k3w0b?ksg{rg2e`%H<A|Wsq;<l{OJ25&SqiVJ-LjfDE(rf|I;Ze}vYYJVs$1MmC7PS0L@HVz3YExHXLtU>wEy<OkAw>tGj79z3Cy*v%HERRQQ_rzKd$+_U`$j_2hzf=@lwTzx4pnrc+(Gui$`-yJGTDX8=l0MnNk2~)pGEai&2v0NR1;`F{cyooB0IA9n*VUP@gMkJ{`Zy-{WCY(lZk1=VIbW>h>gzf&XgN4c}B5}dS$hm_-R{(72S#nr=b&gzuwgYzNQvo->VHjyo9x<=L=G=k>$eV>B1l$W`IRO%D0ir&J0DjKq4BU&ufx(ILrb@>d--qM6rdi!5{DEJv6V!_Lg{OtImQcvRNDt8n*-i^vt*RY$i@P9doPR>0ib?!Sa9nlIiBF_IB4(Uuny`MmTAML|gPRer>r#gle+firS_y!NKH68%K{8YWJ{=N;DDsI-md=Vr=|+Ui&;0Uv1DIe`>O^@rj98RXo&oy~${~KE0I+)kMJR`4Z~A6z74U^yGMnDtA4X*|*iD3o87M;6`8EL3Bu<j<KUmymFRnjtV#1T=2so0*KYyK_Roa^~vCP?LhFMsAzC0I88Vr3Jzi22q@Gg5ThdDY+v81R*i7jS+5P41z^2m#RFYrT~HN1HP9O6-Zo+0c~8RIMaAPpl_Yp^Ru7sp#eRZyV6ouFR06=1veQ_h1m>YRg|70tK4#NT=lKs`-6(grf3xkx+VL*L;W$4us>Ne3;WS7a$LJPuM&N5DL_x~b3MMF*<AdxHMKf(*E?f^uVokk(+;pmFX7${k>{3xC{)N{b>{gk_Ii_|-oGYq!5mLx<Dz<JH};&6ZgJTfyh331eV<UoOmcZC+(e3cOdgYsv;sm6<UEYLu}q<&F#*qv}crX_YmmtE5N)X|CRja$n4;)jumoY%u+b@}z=3NvNrbR=}iKSXnM3m@=vAP#H9Td|*$61~2c}(7edh*NE|hm^^VACT3z{t`J+8O``4!T&nCw<qp2<!l5_?MJz+>@BVI<atz%h2l6W4{NNyP9?EguS0}&L+AjsUCI5K?wdC-n@uP;7cF$DoU8`TE2~1?x<|=i_Bv*rt9bAChP!C{-GP8>AA7$RdZnK4^W0Ad>keJGCw(~1l$V&w(*rsSj{E>frp(vP-lce->q5Ug7Bp{p?wL0WR=>F&IS-7En5yrH?7GGE0+1)46N4?+yr#*|@k?3i%>NXR7YxNID72`Erv>2dK4<;f3XqHRDwW~r(R)j(5<izV%Bu>ZEiJqVJDn$6Ld+nWg4euD?VH6}(aEP<D+6&ZFOcZbUO8Nk;3wYjvKM`gQ5akN?xrUK3g(cw_fDf+du+qF}p0)cVsxvD|&?oJhW`i*DL@dc*8XAu1RQ`++P}(mr?BVl*5dXc9ZK_}P!yL`}SE>PwcsrAHL4UcDn-uC~C;-KA`%x5FUxJ-mv`abGHIj@MN@sfOY@2R_g9rK*KzAQ$G_jEjV4ew5Y$Y!A(W=b^@hNFSG4P2L{!E$+Fu8*Cr=keENQqzA^kz62l1PPdBuNej0J1tzo9==>1VQKMX1PO5qA}xym2BDBbI!go51OPvz*AW@CF41B%17lqSB_ycqPfDXun}az1QARh;PsfDRDK<W7p3LqCwmW$kyzK*ei&k=kB-?JTsF{uM2_W-oIXZ|1U1P=@FR{!a8Ld2A-XaYW0vsMk86u0{j1q$7oVMH!}gb2$c2ehLb^uL2KX(Tt?*`6h5+G6BZwo5rL;6g+4$mnS=W7wZzEaqhs!C#5$+G8tB0k-bE8P7JF8jpbn=6auMS-}EDb!zvv4QCjk{mYhC#+-8nyVWJ_HC9K}BLeL@5d-3I@RhH=HOyXPrp$TEMSA73G;I0vI;w&A4m#)#Ad)Ehu#+w*b7%f7!29HZdmG5b!H=jz{^C;C2YpdxvZ_&SpsH!Tp;BdVRJUTeRf?^2F#nkUogIH(URvR-?6C8PDme3}K-Q4Inon4zX@y!=SL$r~@*>W->WEtRN%mJo3OcPlU-f0i6{k@dlBFIR?#}*k6NXS>?9Y>Vq*Nx9NSW@n20fuW8bDV()pR?pC7tK?lKCMYE!Qo;LdHDc}^iYsEIDzT$e#(OZJ}k(tST;f?PC8feM64WE8B&cMs*nbq-E(NYCq9BZ_XJ^Ut9Xx+exo%?4Hx{4U(*fK<MMnQ}EtZ_f%r4+TW<1FAUm-jVA9S%6N;S9!xQxmof0yf-D*taVCUCKI(ZRO_U-iN-<`U<{YIy@1B+Mg7=;?B6J^)c3XiE`(Cym-vjiO<<^CS$?^!k*#(muSYJ-;UrjbiL~c=(@|HXAGu5Y_@e@?;v1Vw%iY6e25QB#CZmld{+W){)ukilzst=Qwm=?nrk5Xb8*77FbF&AE7Fu%M}DK9Z9e%=kYqkcafPXY=9vZNV02#du^CL!QCFg8v=ntQ8>pDUjwlUIc5PxjeoQ#*9DKpbgKz@uk$u#Fwai+fM0O&JpQI2jdM9&D=YRNjs}UH0OC$9m36=L*%ozbI77JG?`mMFO+b9YOb%j|UWhj_2H&s2{9Ck_V&+6xGg=PNZ{GOj@+yL}c@^7*gsz^a0%`Rn=VpQ?>3U6o#+_`Zs)n|L5M$p6GD!|ooM!(`*&7ZtpJ2QyDDwLnBAEQ?x>#I9EAxVBRZ$wsQL1mb#pc%QNJ#&{+?p#9T{=HpQ+&$*9G(92GY7P$1(_}m7cSX6Wn~s)~Sc$Rur^&b|idbtPTGt0~(AcGRG3SC+koc?4DwZe{yvol(8K~Nd37XEXJqaz@z*Cv;-CxVc5=91Xc)8AD)AoTl;fRvo!z0m@EW(8+nSNwWGOpIexpickt>(J{Cy<QOfFwTnr*xH`fxK=n%wJ^oj|`I8k~(N-SrNF{?8JaG@0AN^PV81Xv$kFl`c%6GAK?=Ob8n#Kll9TwB;#Kk!Gfel(>nm)1&s+1xFh-tB!yqlAIOKnV?KY`I2e{Rv{?gzNLc77Q&nQb!zK_j-{O`e;USF{ci9Pys|QCx;V?1!T8I^5X+a_&r^p}-APRuG1iYa&thRAriKAb<?!T(q1>vQBC!H#U0NjvjW%D1NV}C%uXotEjTbe=;Fex1*Zy3-*P!LFuw_;Pp4!EU|`zarbmvU4!jc(r0CV_Yl3?W@g4s=1|sEW>t3{Z{0q&$XfbcYc|Tm;;!NNN_O$x!TrX9g*|O3)>;cL#X08Bea`Ap&tR;3``YBuhpZpnnDMMctP1r5+<G-*08Iab-k0q;~TFCrM5m2x$p7MgMZS5cIiLX;{Pb;Oz*lMArJ*<77G^(#5N^=-GH_y*iMzUOh|Tfc!SXAleek!5zauR7FDHTZV*URjEvYl5R_}U*GdR*T<GfSa0t~mqTZ{oNF{0W~x)kGHhd3+?2saziS*nI7(TTWWPaMDB3B(E47=g+(ybT(t<u~4<9p1^S;k~DRwNBHeZ0PR}y>8ZDn=a<IA0qe`A^7;rF({ifDIQ!5(w0YYkHHyLBtC&-Mb8S%N$uJM1rJIBR;;Pla-rSC5aKGuFM)aM@bSQrD`w^v&|BxhCdV1{6q<@V_QK0PasbVL5T(n*e8n_qFSu!+SsJi~H>-p=l40%~*>0H*8Ri49}7EU@ui8{AyUxbqC+LFL%cs_1W;xqVyvIrWt%fh+N~!$8f9mhtbRssxh>8%r>SJ5)j<YJqkNSh8jyZ9}31X7ef?gK7Cx9j}#Fk`fyvP3nEL47g@D{Q+MyD<sGXg0awkYKm@o^lf}d2tbQKAtCBIlonc8#JIDBBlImm<Pth}abdl@-A2C(fRz3g`HZJ7Kr0k>RMrJG@*f9Dhe`7t;%|4vX#aqyxEIJzZw>-G$odl9+c67YPw3m-0?NA6UsU)04&<m*D({oNIQWzhpNLGnNt^YL;4wM>l0(Xe+Avw__jB;Z8m=hy7>pFqgTb4+;oi{NYn0FHxG_2PBhPrju&q;<JVllL?C^n4b==y?h(P7f;Lq=dz0+SxS6zQWEyvpiW!O(83TVB(pY>{)}EqzEdB<Di{XKAH;IxDX0i3|%@X)De^u23m?SvO-rJi_e|@Pkua6%|z;L0C~bi7v2oCrY^t&K;fv2>4iyVre2qy`dJ5O&@_0U=a+rq6nUObntGvi1{RDkD$jNw|Cbv0<-Kvkw%Cf&*Ob?C`lxz1!Lq6z*O`1!7{L0OG{Je#A<Hzd@TWM(qMl*IN7XWdQeqBJ3~xrM2lPS5xmOsf+pfZL@tKPn?j8I11WOaA3gtIR6ihndA~Cwbvh|LUDruFqQ{AGNfDnZvG}$qn@J9`DZ-;vf@**Eg2=070&FdkvC@b`4es<Je)d&b73$LF;r>LQ&Hr$os<?&)2((FB<AF%E<E45k2MTV^B%%zrX*vhOGW<%S12L!gc1nGB9>3p&e;Hv9YidR;UM2Xh0C>Or9T0iYDVZsGJxRagQ13*F@4m7tg+q^at?_2j#KARFE#}SYV7yR7svhc~0{!6SARJjunx_T{kW-6XQsU9D)De}}$5OG}sFu+hZG9>juQ4qXPYIl^>Z0X6<6)rI9WCp;%{NPi#2fp*3Yi7%^E|PI485FKg_xI}c&x$#uHc%%{IP51x!1ylH=I3}i`Q~qm|L%Cx$R`iO=%*AuRqLdDnpY)dtNenOA-NfK*hl+s)Us61U(8qQES{$YdB6EZ1gx0$(7)|3`Ig?e-}|)s61h9I#T){V?3HnVY(U1xoDNvkWJ5-LzP?7kax|??hA93NU=#YlTnq6iRYB*zGP)f+~&+=(GaY1#HwRn_3uBa_G$dF*jfIhG}~Hdl>T}FF#$JE=ombxMvfXoiGj$35@O|L<iF?|l*fkay87G5JghftB^KIrI{|{upP-!%8yoy3+<cjPCdW#1Hq`)g;Z@?G<~j>7P=4Nj=!cNFp?90mPjqx*a3Idd@i9ps*1cp~vLU!{aYjKnldR`+qR4bn@A_-KF5B~a7uR+0D8FnzM5e4WT3VAczr!oFnRda(X}lrOwJSDEucW%F8DmeQOT=x2JS8o>Zofjyz1~+Hp95<@<v-7%48K?)w1YcGoQwi<CyAv!vws}32gjb_kgcICg#RD$7UQZ1yrc2r4r1;!vGTzj(=4jDJeGYDQ9zq^GETJxiHpv_+)AnC_Z;w-ao)YQOxxY3gNqw#cCsde-j&*ZAJXd?qyZhCho5J_B7ye+2HOPzpj8v7XfS{`VEghbl+<u<$!QtqqbmC-;B<YZMv+4uNB$b9^^&8a*lgIJQd`ON6gxMO^t3%TI1vfLUCzj(^56z!2i$*y0xmltj;DFfFWf~G2ZU5~T8t~QK;L*4(o7ZIah0$)-r{%Z8Xjof%|9cqM>DuanoP6PriMK<5)DPl3`AvSH86exhce8R>22Fd6o=Vi#I97n3_f@KG=&Snwq=g;1Q2WV?oanOgM>@_oG=MTD9HNgHTup>;d$IFR$}qGj0uVUD#^aB5R}#7?JmOSb!_`qH#026pV)E%qg8%S&paIxAd#?3Q$H&n4K#y_Tq7G9V+j!$ja^PPC~!`KIHm$oXC6Wu!lGf0`ZqNq_qrIA7mt5B96&4J3S*^2$fLU37D<#r9dj8MUTQB6z8wzrEITB=#lO`KZCFcbmD(j@2P#%3sGBs9Gki*4IiRut3#jAB5XyU`Nk|6e-91`r#fW@-jq8#-t#RT`7TlO~;@4!hj+JTmuEoc8ps>2BMQ|F^9^=cgnRuiE3+ZqE{A6Sbh{v^k{-dP}22c#0(ecO!$XQFk2L#)BieMpCL5T<Xp{)n@W^4>d+K>bOEPoZmTfVb1(wcB-F;`bJ>s!qLSaGlgpkE)d;BnwQ|5B=w_5c+So&smthViWW=~mYoVDs+2u=z+K17DA(eBf=&mtcdZzwZ_f522JraN4v1W&PnAZpozCkN|28K^+>mk<b^Og>%{Dyw2X}nZ2o5@T6n!S<jzSC>k||f$?DR09A=oZOtHaRqw)SGEqNbS|qi1jeZ!b<iv?}JDqB3$J|K(G2zShn>JTVyKfO+YAGO{7OB4Vq%6mDXOeWzrR2#U)5-6AT6cgYVrh2bs!B?vi4?u^Lt1vjMK~-8@;%!IgZ;}c1?g#8ta&{v^x?4v8#CY4@|$+YvqiH<G$2SGjsJievzlWKgV@Qqyy-cWjsXJmW%kz8=gF&qiT!F=|E{@)!~w-Tt4wKC%-4hW+TY;(fiuO#jwd^4bW^#GJo$wdF#0Q^k(T2=b!!<qpkMQ0CPz(n#hCWu8*!k+!d`74N-EcT+Z)OU+)~*4%-L6;l4qB{?T{zH7TowI9;i4@9E#r-saJP4$}rVEO~*RDggR<9zVUr6bvP8t#v;(SFu282%N*myFowpli+ALlli>yij+|v2{`x+S=T^P~7}AOQZ(G1sEnK_G7H>UNu`M(mzTIkIBWc<f0iFttBR|ns5Rj^~8NYvIW=4n*S~-%d@5OW9x4rp7MIevp0}JGw!wdvC7$phRHV4-V)e2sN{<#{#0QKduJGJot;2O>L*6xKzzcF%LFqz@lIY_nA$Tn^6(R<V*peqSKeLttP>>QJ26Ey%#y|o{<(Iq`X^uscC2^`2Ajm#6CsBq5ksZBnxpcL51F}6FmTqH->BU|>JOdUw42IIB}z-Xm0EIG_+iwn}fAN-sQpn%?-!Z3B1W&;U5TyRg30u-I=My-rOE~f;RtembF$8Al-833d)%l){rb)*ZqtF&^QzB8vQfMYETJsuYD106C->2F8`AjIgCpUAFoq9!E#!_M7h8ww!M!W)xNueAf{SRw<)8AfiFz;msvIoSo*ZVTVyI@CF|vVJP$gMgL?MbQ5Z_unctzp!28tSLz7-ToR4)nS8mx1#56eNas^wiVYlMo-?>`b-kYy0=coRA)enDpO-^+SpRRJFo|R#T*~>t?9U}>)Y#_`o1rH2ZTxIS@UiS(V(`tZ-2>x7*E?j_Ok}t_OW^UH&Ki0#gl9yf`I-O|8j~+sogeqe`7Tg%VGl`r@^iU3~5jIng(Lq<8}e*qnTGrmmM{(fCr8+3Q42XE^)0^XGZr<=j6&qZiOq2AuI>kvs`O8xNRXSM{)GNR5O-YV_-N8larTdibThrKzQ?(LC2#*UB4Z!`tndhQnvlJ6l#1(-uvE18)N;`py$J%GAaH?Am7L;ToA7%i?FDDfuH>d<Rw7#pyXwYFR!GX9M<+6B(0lTbOT`K&g(84ZqWXr=|EXF@ONwXH2vx7TdYUj_1mJ%B_)io7BSSJbFx~VTOEdsN(>UkGy~*5vr_t$iQMSGqSd&gvi8wancv&z!Wnp$6XvX_JXz$$RmtGycS48eXv=aiDqqNUcAZo!>^ipj6?_BfE#JKD#rtp8`d|nPW^CiCCF_QCTnW@)+3#-?$CY-3&X@`*#JU3#wbB<ODF6&^C7I&ilpLL;MUK!DnB@-B0(&KiB)=twLW5e4aTI`aINqrnWg|jD#ek_{3T=AD^TuNvF>WJyu4@_qVSv!FqoZv_hiMs=ZqPJ9^fpJJh@@b_@F)_^KJLgN375=XQxjRW4NWHU^lw1@vJe{tEVWbE2|O8|;en(u5Ve_B^e)#l`v!GR>U*qA&Pf@f%e(K<BQ#ctSFMsU%kPqJ)o%o<>y<zsP~t)cWK}P&68VOl!F~KE_jl=J9D4(ds1eY=-N7!#%1u%#-%_s}?cHfOZc*XkDaY1G;|bxwGcLdv*HN0WFsXrZAj(51@CFq1ggD<%6~!e~^^QrCz&0?#@r^VkZ}2=4lG+rhvm5lFjJftIT_aGzuy;yd!bY7Gu~k1mIDCLO`{B)|Cug6U#UF8ckT)L)UXsc9^a2^jT0tuN?odF$AzuADxV%;gcBD8RdZmb>kb>NqD=O56??>i-+*HnzypHFhG;p$QyTG2-e?4t&?CHA^qE8@)|8a%A;1bRG{99z6h;#^*8iVQMP}n5$-UOj0kXU>H<PWMpicS;k4-kpc>&Kh%O-W=RC*Y|9A++7eAgbA;Qp>AL2+7BU6~rW6gYz0+o>xU6_Q^P^shD;+bY)O#JYaifKcg>ASQJe+O~NP7VZnza4D)WAXddit(z>Q7rxYc7Wgznoz{IpBgW5#eHC!@gfs%>^d~YRjD6LyI)EU5WelW+Ba)1qjn*Oe|C$`u!{U=RZ^Ct4iL-?q;D};z>qZ<;A>r_tL187?GX&&}zBJ%H#?q`X+{VZ6JrO|q@aW<bS)^10rh9}F&{)~4XRy0zcj6jYKNQ}lRm<%eY838F)KM3Rg;k!RY-9-=9^r)Zw^J|bY>zk0_g2Z<u0~(aXa=Sh~2kPf_d(?df2*w%I)QzsO82=Fz5CKLfuw3^c^hahH6(Yjyw4j4!-4RfY6@NSWay#NpsFd%BHrc)*Pv$P-c-y!AdmtZBtb){=$30^lb_yRZAQp??-!FcOH#Gq^f~li%Qv}JVBuYhnyDq2<%g-z6_u7q*cM1SUI%k(Ol?4D4s-M_sjWD@XiG`k+nvY;)Fky{2YsM(U%gXy0(I<ISV^gsbTI;B2bM<hfOy-KM6$n7CSY`&Nc>tofdL{@>RRfaXxe`JVWBvydm|!+a;o`q7_Z?q`2!X((dN>UH8F5%y3tqg{08+VII<@qaSgugCSRe%YZT%1c$50XNZ*qn`M`Pgm-oFoe%VidjXC9EPQJ|>P4n6ZV7v9kX=B!|T8!8+#oO4_%KL;E6YNUOHA5zMrTB-&>1NF_2P3SzM_f07FF)FOz6xxdHQO~?|le;0$?1;&3hQ>JX4cV<uX>>kTE*n1K@{hRj=eC*{o=@8-oe@zut8}7N*{V9zt(D`?VeV4Y%yR>MB1&<mO^`4lC;;Sp<d<Y|6n*C8Tf@wP7#Enxp?@~|2n4@fd>`Eu^&_+AHbu<jP`F-OH9$Ozs@F*(E|7Dyrd|>&cACYmL^SsyXZi)SAH2&(h0G#>Rx1*=5idrxXwc{2_PiCKypXL)QAhiH)M(Jx?E1&FrWZz6Y%PjoBWI!k3X;Tn_T_soCs#R&q*K_JpQ7uW5==Ex!;sTd3Fk$)9|Uy-BxHcqNJZ1#nQl@1?f}Q@n<;Q5-tp?&lpE4j>bJ76-UIeu4nqI$qFQwbfiRfKsH7GpcaYarmc=NVEZx3?66D9z0a&Pxt^a8kZKuE|p=yI9hru{goz1-qo}A)8BBS;yhXI>dr)Ro9vqpPS7Kj3$`e&|ooltZ#BP2wd?3ZJJN5k%{EEpYe_4P_VmCJxu#|h*FaUu~|?2v(QjTgWW&0|ZIP_#*op$T2dV4|Lup20Y@Jl3+#a={D|q6qnNG6|r@VEB-c0i6K`5gK$et!a?K`MeQr8g{yDDz8Wfl-1icyvVp|^_Q7_EnF(Vdb9Y5{xBA12k4=^Uo^It;euP&_HkJ~3p6bV<m-;sE^IF303<y0+)H|?G#n%`<f-T!PC_x6d@SOKjR3Mcz`cZUP(j%x=BajKGA_d9xCc68QXgc2Z<1I0TU$h~YBxqlYeLO>G2b{ECkN1IcxDO@rcu+=((EEE$2QI5s(tRjdM<z@V@*7!d6-~9yElO!%hUE<@r)jir8GY*T*I;@7-F7B^N>TmW(t%F=2+0<|LYCA?@sHj3T9G4bTPtlXM8}&3pCaQ8VyocMIcK==>QA>Hb596g#j)IIDw#1?9l(>Kf%z^X-i^5JYG)l1t*vW(1G@dF&ZJn;!PiuDW#NBiu`h?y|sc=qYwhn5hAt)Wd%J2s~HTSNsw73xy+{w=rMKTM1~{Ok*=eST)X6a(^kg8b!4n>=8;>#kQJwA=R|RhESkvFhMia{d?{6FFY|QBhr2);f-oyxsC>D0I_BE^h5*KA8xM!3E`78)P+cv(4X59eQ!$pAtPB(8Z|-p~r9z=(ciMC*0WF(6f5n$S%4iZjH*>|ADJTEjsGBB}$g&Dix00QR5t$EQKn8k66$l)N97rNk9X*ARvBTAGg>l%^x{4i>dqnXGD#>A--^In_kWj^7nunQ96w}u-#WXMP*_9$9Dt2sFi3)R7ULMv@RO*jE`MB&!G!mKZLt7?0)uv*}CKbx(ak8ZkJ*nEH`EWi*%rA|_wFW{L2bDp(G|f7rT1q8RUHY%ah3THmv+`0Z{L~F28udRnB|=}H>~h80)y*c9+<yq3RIuzxG|~4k!YWN+UzvEwq}2a;oNJv+)5_O5Zc#mpA~vb8?@Fuda<h!g1Q;gB+~q0AP$FR#ajWNzd9D8U*m~R@<7_Y*tJYn0%ydR!iq4FzcwMb$K5bQ8#eBarS@rc3;z!QRW2uWhom=lTkCl@m9#|kiAR*CXyU|y072EUkL`ChqwVXOiU+%s9#B8<L|3oc(mCy&SMEZR`Fjyhh2P1Q_UeZZH!pX&sDo9xpY-A=-qz?@>?J`yPl^S9UVyS7KOq-Ds0xlZ~t52VPOcVQr1_7njC>B;|Cj3HZ!$OK?Vi(#~49aM7FL`7_i41OKL2@l!GodAB;LXE~IKe1ZgA)_i91ATW)U<0K7DaR`ABYMPsc9IV=5ejk1FyNXC=`$yic=LJ2uTLld30#Fb_*;TMM@PG1W6>QIf-i?6Hxk~c!0q|hs9wmu;5(fcIBi3Hl*vI?I5MSDhM-9>LGhriHJ~3Y)>nRBq9QlI<(K`Gjw=7Z^5E%w1`L5XkZ*7bS1B+AzFSL;StRRh7kuuAV38qFaZD@03;F$P=Ej&E-(fqNi#u8(DOX0*-K=JhH=p-l}w5V!W~3UWHw3jWF(OaYEg_-0P#R+5D^BYUGvZ+F4wHYNl-_}Y7sIn?E?ghT<8#BAp~MQa1iM*J`Uq?(L69Ptzj;$T^<k-kjEeagK?OP%Yay5(J&V6au>D0qNS8i(=>-fLa15o(wi+KNu;$o!HS}z(evmI=v8iLy9%F)gn$NtG!vQ3=H`Qe0e$4Er?HTqs)@Ony>y!@)i8);Hs_>gqoMSZ8g1$1Wg<OmF$xjYKx$?IAJ^P}O_mQc-6n#c>ax%~C(H(d*gk;pTIH2&zkL&R6IX6(Ya&hiAi@wQMB358AVRLnkB85-)+C$`$Rh*vu<DQy5rM!qJ+?$!-K?6GHYFrdBDBfiVH6&c_WXp$lNJ*@9?;s`$dKtOI~9eKkSRwa87CZu(7A07l}OOiTgo7<b9pWsGMB9y=RpZG(74b+0fu8w)3~+XXRwi)kq=7Zu|dOyi-a*q0S5&SJUt-^Y%>mYXejZ3xWEn`66}ESfH({WgIQ_;`(#8#h6EDUC^8y6Fr?<<k`j)17y+q3L4klsIGP7Zx=1oyNb3@&OuGs&T7)N|U005TwRxZ?`C6^xVnQ>KS+&LRgC<t%K+Pk$q(+f0uBFVUp{T$jJ1!)cwo<C(RU2vJQo5*C=-_cp#$lBz*HuUh!RJ{NFdT-Ku5iMmNiq;4ysr}ZAT$-OONk1b#eo9}o#L8@i)Mj^B(v@kk6qvX0}n<F@S%P9aLq|gM8vv?3<uaAY*1RTk2_Ceqev~`MFT;>hE_2l+K^!v&BXu`#>4`PCXuk=7FbMhBOY#XLqwpV0c;l+G&D)NLja{^An1X3kZ(1Xy)LD6P_OoU==ryBaTg7Z2|OmaNYFGKbb#iuC``&YmvNGDHwwp6g>4lfVW#8nJOLUe`u)uyd|XAlI+L=`*|;1`<6el1xZX1tm-A)Ft?0jvd}5if#Yy9DV(gQ7dqg}D0=jhT43ZZPW2jD4unur>@R8gt&8+NW#9hCXly^0=KQX)qI;O3?jNjSdl(K0VEH)@xDk>=v)8Yh{nOv-`YF)WfRi3KWG5_QWRhHSBk!6yLuFAs3o`sCXNc%_X5VD7;=;7G9fN`-S%-*a&D;1Tb@NY#g4oE1NAX8e48P=0-MeoN|%#)3W$N=+TUP^Qb873{;+YQ!v*|G3JNRuf%*;3q(D3hh+gKU{>Wh=N=b7Q7kd)+une4K~)QiS|w9CJ5QExqC^AaydB$5mw#I{VzNnpefAh>RN<+nJ$TCW{yvlSOGtZfxXU!i|k(7M8J4vgm61GEYw)PTw7yHOF;*7EA9u`b(KktffeCadPFedRbyKzOyfMyI*-!%?SJ6xj-$$hVL@#b<<FJX3y4QpU)Aq+g3Nx)JDbh_4?rwb@xKInxS)nV3o<73frG1()V!+g`5US!nllV6K%vpGxx&ZhzU@{$|#kozyqRLSWu+HG>F0iLKw``FcTB~%0j!$MP3+@Y-X-k7zq`&wX8A`NESp&^*|I5F#^L{5}x2hwa~bWV2;b2>d4+8a3E@M5-N0|Vur&Sm!N-tGTlNuG!QUF-YJ!CMux|Rk!u)QhM6Tg?nHAj#l*}2^TF>gErXr{nJ;xKTnUl7*(XwBhTdgk^5DTm9XhlL$-~)ZfDRqn1c^rk`ucTE_TN_!X+fs*J9J<Nm96G?SnAPeR<kXKyNm>EdnGb;AQg@iU(#aL>X-PiOGM6$dwf=9TE4ZL0iEB6rc|q%eeKJ>=e+dmN~OYuiV9b;R3Q#$s*`wLA6C6CEiPOud^jjOn!BryuN#FQd&ilB94aV><j|~6P^geeIb3o$<Zu`m7#L|8#BxB&%j(&6oy5?UtF!T_rh0coo@ZEr!fn6_I5M<WVFAQ~2skM4(4?dx@!>4iD78~{fOL#Z7TtLkB{C!USV#{UnsF+)y9Zh!xlqQ3$^bPO0ws+HLz)$mkj6?#gJPeFkd_Ha9IbKS0HJ-jvoNBO9#~)jG2$V0(8%V+2@y1C8Y$$0!=oE3Dj?W!Q3q%s$z)PGw<JLXi~G#LFmb_XBkkkk(%SY+eO4kaWe`YnA|jUz5Djm3AmqbE<1(_kfvD7E92jXuXUyk(T>sz4MP;0cEBAjLYh0S^`I+K>=31D}&^gyKY+QY0eztu1zFD93|I$s>MBVpZ>zxcS*}ML)RF>SYxOhEV%^LqZ7xSfZy6$qb-%nSz*4c8+)%1nA&3bvN{wF%qf5xBc?T!ArtJglRrefx2E9P>xnz=LCb803-MO1B;sK5T*x=Z)<F*_6U-`QsO=3;Nf=EX~!y)O07%ayPB%&5zpvEEO0?bLQ$)LzE6U(>T+6A>{V_cJ@S^B1?X?&A2M!6SnLhzMfyS9>`k#H9%3^<7-<+1MaFAOtOFZ2^W#8!#?&>F5Oa|Kj{*T<e(#2o)V0844~LI8ZE?Ndpj#O&Db>xJ<t_h)W+8D1b1@G?ZP+c~t7qTx3XvtyOr{*eGyZ9%vAOg9i>O7GSAFl&C^ccmNSOqNT#ZyclCpaDl>uq>`k+R#Q+=3uqK6bwh{Mr`0=aJp$T>2GKOo1dxdkz(F8I<icOAw|=372=GQ&U>}lDtTs_0`3}mEA!Sapg8~B7tk!UVNUODuj9rSuN*E9+LR%*Rh6*EueoGi>EsG&RjD)J$t1}Sk;&JU!WlHNjdC@$N6G=jy6w0KP<%7?XX3hrmFL~a^)2E{sl(-5#+Fa7Z3!juo_Z?7&2E|S^9m^U?;(OymBelDN{Pp;Hua+GQGxh{pn;a$XmtwBg6?rmTNXO1@R%gr$avLmHCdRBQcp&guy16!+DXJ<$yql6YBm$zy_>QdC{z`;Wab>=CKdQJ~b@4S*sY_uQX|L+BJj_P6q4_+C5i$J}PvG%ex*3BW!XTmUvXI3GbL$iHF#a4vZRT8Tp0s%D_=C^qIu#s0yI0&;9{u@s^Rr7??jK_&&Q$724N47!AtxXTk&FwG`1s}_AuTIq)`<$fayiRie)Y)7{&1w7nh%|CyV~zxmd}~AJ>7peoSKux29nXJJ?Z6poQbvlos#fELLg>*LK=rwt?plJQ`zFiA?rk?zR?`s!^hMaPBK%k>`q*nu*zE0qh^zUJ7QkOWxli`)l;!t#g;vFRhJVgUCnngFkDexPL;ea24V|$(_?h%Wy{6J%$l9j6&POlY7u=glrWBCqq2M?$PNSp!rtwzT>Z06y1u{RAUp22>n>i=R-9db8Tz!cmwB80f3lT+yd*|n#>vc4HJm9P#?#YRv-|aC13fo0(>52@6=q&|yiLd~+Xto*dsL~2D8Vit^X|ee`YQM0Iwv!)>pscB5E=LEKcvP-XNR&|cP*zvrW>i7ac!fqIn-l!NR@^Ml?J6Dodpjz2%2Dm1?X%)Ik!jpi;F9Z*W7%~7k6=@WnAlM7>)==!;6;zAyUC%3nx+{twVem^BDVkWgxaH2FCL*tKw<eM@`Slu--!Yeg1S7SVTOK96$nrM8X3WNku}$S@7m&VHYhtG-+>D<L73kMrz55)K14#*6)mRw*t#o{93g2JfBZojKClgC1hqih3?ZtbwGF@ao9kQM$>X-+-k|~G$0Ty(1Ha62yH=YmZo$+N4sCq>)luXq=G`(XiYw1ZuyLm;bgT|sHG!k){CN(joz{rX12g$xlS;J$jS)`gg^6V-BOcDEGLyn9~oMrryQ@my=RZ|W_o@6GK-&>oH%90m`XJ>kN0>vQ)s-VlqevAsYFVK5*pHdojw^$w%l_m?u~0#qWSHopQ&p1c^6CTFwSZ#MTV25ui98??cC5z*)6E<ggJL}qRVqFOS!ySoH|ZQ%{uDjqfL`?+XAZG6h#tHkSXnL66i)zS~Oy|iZ>UZW{{LuN=!VLZA66>_O58<a9m<ntyGduB;xgsdMD2)TzLyetd$-aiJnC~v8?WA$tsvrd_`=c5v46rcf@ond{r>}oiO$uMUxGErI6z4qwzGymU4gUFFwtBOmj7uGhg2OO`gx3k47&(q^y%6^r`>b+0L(V8MhW0A;vJXU*Y57IvA=;>?_Qb!$brm<B~Lwp>5bQ6B!iDo%Fp<BPlhazpS#%mbaO|J7?}UpgeF;VTpj^zySvlL>5bg2qHwVNT4{75FtVX2n{F=z(4~MNo1MepaCU9Q~(Gdm^`pF5JiX@h;Yy#f&x5n5J3_-m>{7r!GVMb5d})r078TVSSSvnO7wulBH=7>fd>vAM1TN-$paLL0~Q4VMG}CBNa7#@NhGmISjK9Z|7Z7J#@?>;I+)eUj=3w^m$fo;E{K1q{)_jG{L9`ekydwdh8FQjNWz}oK(^&W%Mlq*6W#rll|`(Q*$`%EMVl8suei>ss-Ck$hj!~JjPW|0<AzLr`c>~f`CQI?U0)!?beP1Yfi_!+T3+w9Xu8t~-IAoV8kA=T+Y#<kl@d*Z!S=L?hT;4qG#t!DQcMxQ;yg!It6%Z*VrKr_2U^P1D+L6ndWA~^Vk)taxv^)$&@e2Jz&N_7I!V{YMD^svq%dP<-L=m$TGbM^4E5QGu1aKZG(JO8q+C6jV1=%NQYU|EYac8zT_}tPRXV&r5s(xU&qoIYBI1CET&T^a$W7D0xM&=ZM<nD4Q5%lK3Av}iSRco|Do=53SEwcAR*xS(=2{l>lVvY%MZb9=aH9U|B3|N3)(SHQnCCGOPb?p?6>XgVvPCF^lCA6aRXznhnVxDiX5`7t5flgvaEZ;!$Sfc8*s9H3c&rtg-l~5+k5{y-Q}LnX+CDrVi}~X)*P%Qc4vvJ4llZ(cM_tv95QQUFeq_pQIiKri6GtQAa2yBJFesHQ+_*alCRI?_Iv2*4Gl{-pH!h*l#D}GRgvg@B-UuYlk^@BWMQUzdXTn@<$^Qyfnwr%_EFd-)r1y7rsejL%?|QtFh2}PQL0VACenWiHCGD;J-_J&0T#G4Ok_ie#Zcl8om?qyZ)T?2opPhDR#Vw3AYn9lrWcmCMGG%`7RafCE;$1SXq|Z{W_iA_UZzhblT0Hj1o%iUO+N!RTTpW+;(48OSSas}3edTzVmzPon$I-GW1CBe5#Fk?{^TbEwxokHiVUFp{k7?0=G1d^pOHeT>a(L8nm4WhMr{qmSq+i5izxUqSu1ql@(v>OO*0jths9Ql2L1-Y6fPRT>L}84t7xL#}&&M)G21-PEU*}$z_A%-8CW4`ZkEPDU*YtHv%*C3x=X{SEoZp8RH9#6B6RlJbPnkRV_OktUWf=~3V}^1rtNR6`-#hmG(mi66q-5wMHyeBTxda)Og$?l>36Q{%01HO~CU7Lc0Y?HhT4pWkxXRhTr-_hC4g&txI|<cch{gpLn6x1Q2IP&al~lZ3l}1WiD$iI?7+ZF^71h_5*H*Gy0*s^iG$=ujLyEYfN#yE&RdxSo;$x#lI@dkq>`ULI9X4>WE$qF>bUDLen2{QvOUv1xn4Egq=&Dh`*&B}HgPW|KwJMTwn_smLEs?fSmjxN^)C(+{Q{oc&$&?)7oy^nowRtV5!`U|!3Kb7X9B4oyc>n<f5hyf(V5#6h0|^rYI6#p|3J`$-DiR`yB1j|=1=of1OqmlZDxTMmTiFK=9*|T#Da^tc!hG77Qlj@$&Ffz1mvbMpJC_UljPgA>KYM+`7u-!p_OScsKkJEeLdCn-kv2IWZB~n-$qA@?2q}8@!s}Fg4;~;`tB3Cyv9)h+_fs3aV9b*Wq(Fia<^9*FViIvfs}~N2<a^mBc8R%%RYaFAVI0l}*~P_mIGaz0lUjnIg1&L~!H$;LXrHjWY?=M7XCY(TRJJ6F*xD75Ql8SwxT8x%z3#_$P0H)<?WEK7m{+t;&#{>*<EQ_7w5Z<MNQ*JbPLP6~5hMnXSR%;-$l9UR5VGb4Vrie(#X<gkcFFlH>bT(dRE<AKcW&x0zuv`WR;*TYlB_pM{_Y4@F4f>vOoMrPDHXXib+INZ)4<_zpV8TzzTY7}AfAvG@)N8yUoy_oSgR4GQfX((M%&6-S;P+en;C>WO}et>5XSz$Lh;LH%PZ86IcZAjD@_TA)q@a+uB&Gz?yp|y3O%Y!9#u|42EqYh*0XU-*^06}h1?&dfFKP`i7RL-sNgV(afA%heluYoefP&+^i-xRH6itnxMGz9LL4vwwKJ&1HF{df2mk^C5G12O02msRi3AdXI35rLHO>#@Aqo~tPvo;WEuM*x5ORhBgA5P|fB+Bx00G;I5J(vpW0@E0+*ec^o6M$2pY?yN5>nh|4%fZnZSxa&wg`}O^zXOMtuecl5Y7Xq*hI+e;XFBp{sThaXhZm^tH%wTM!MV-6+tSE>@L?l7ENW_9%sJw{?BcJ7Oa(2G@`r;J~BU^k^km3Zr6{{V3&)C<2(j&n>ezB+a@e0C6%e<gm4|kUXYhbFepgD)!|0Adm_-N?2u7Oc|0yk1lKd|5LPRYh#eQ78&2h%!bLz3!u40aw6R%=EYXb$Eot}X`3ivRXKrP*gMSxOBs_NlIGC~U&V+;5U($Y(vQy}H$<9xu-%IJ8%vaTD4-1H~mz+!DFvoG#jWj`VcrRXk5yQY4Y0U>R0eL1>D{KLmBZv!0DC`&^3xkl{3Q4|roqEvmJ^Y307OkP{DTQf#=2hCFMaSuc6uZR&*Msx)jGP(S<<6>?{v#aR7=0cbAcCm4ky>0G#O&JSU4nI_*V<OqWY{INBH%$1`h&ua&?~5!F{ji9&D~#~t?s<NCJd9`dXJ~^FV1;&>D7G<94s?T*FO!+$GPQrgYaHqh+US?6DO01a6)N$LmQCJtVC9cZLjw!n3)c-%GpTgan@m7CuZg=9cdTVT=o9(YVB$H#o56iU4l(?s%^K6eE`h-IoPDKrvRL%G{Il(T6Le9#Msa5Q6+i;&uUjk(_C9t$H=-{)gEv#Hh6)-+SVLSx@WpmP(L9EsFvEi1%benNbe}87+dBV4WOH<#)M1b`Unm9UK6}8E|5}ck00SUv!?s$7gb)I1U@{|P%KbDKQAjN;CO+D<~uEoYq?D#F-m=pnLz+eD58<IFVY$wOd={l3(_l=I2NF^H7f)PMN3zX4w&wGzrw*7)#jeua}u0PvKt9piCT|l5FDkA{Fx&*AZB>fwMg8DuTOF2HgpEJo}!H_d8Yvjz~_$$*-Og&0IEiWV8q?-pcU3cAwovvKm_<2dW^V&*hfdQ#M;HoKM-ZN;Rizb$7=Iq@jYJTZ(1URq%ls(Onknm$ozWnpj){n&6KDj^Y?;(c$~f4CZGFZunv6ymra*3Okx$i^xE=fc{4XCRy_S;7=TjM`x(cI?xo3?q?Kf2t~Y|v=CPEUsV4->dteD}pkQm7sl20rk_Emc@br;}Kw7hlQ9(o#IBS%N+?cEWB!eRg(~(02Hh6e>G4(gvb3u48><YI2r$B?<8DB={J?1DP&a#HWo^JjB5M=+AQkvjbW27ry_?s04S?u*=V8{c^M(X97q5EW2PEmH$Cw$Z{v@*T@h@{yhlyDRJU7{Huq_5G1jvgS(SVs2t{VSQ*ybw5*_vQw6p1b|N4Z!W!6PmH9V{P8XSoTqTAFbtVRz#~ej4`H)>zZ7r`-6!F>nPLL9#z~Uk-PIvE{ezoRs;9knodZ3rZFFCy$19%RJh7;a&9d;Q=qZJf!Fc>4~XoJ(G<Y~h~_<V-#2f*<>URG*;kdiyRlm-RnG#0!L8{Wmr{uM;!l^@s$AkdKV4=Zh6wUjnrgm99G<&=EXTF!U$wMSHwaw)tqY-re#WH2pKpK}I(cazi@@lY-O*>VLQ#IO%iEl4W=|)=_8@~3?~-ZPwZMcs0+1}RC0W!EBv1_c6fjQjaN!~!K)%_wj)$%YHmLFmb2{b&p3N#fg;;sjXLE^j?N5dGWbotQ_8fp|in)7Ta7~BOZy~4*Eyp)4%l$GsZkm|tfH>vHJHqQP#)trhSJbf37))N!FAms!rXW3o(i=6!paQrNS_Dlx`8y}u@OhBI1MLLG7TsxIl;?wAz5LHtrZuDKO<6m`{cuVkP>O2Lpkbh?L=0$P2<~z#^XkETS!siR6-0sygGhHZS6g;*s3y~d`x5T9&0<nVX1f3j)nZ`vDS0_~06mkL%CSZj(a^I=@>{oHvxA;a^JA!fa4C0z50IwXVyxRh@e#A{5ce405yhQIm|gBlYBspY(s&Bo7Ag?EYZZ-)nqw{yM4&B6g~-3ctCu5y*5H(h>orW_bA{$TF8O~b(Lqg&Oq(30e|M@m%@>ibQM_%z5ntpJBBy<8mOK0<^VyhX<;~db_grZe*B78z1KxN4ODg9Eabe)9(pfi$jROBzyiqwNOv@?WoleeaoYb-riL`pf$MsG_<*b|}G81k+%xLM}q|><-sSsSJYt!XG51*b5Q)3QDE_~g7AB3Wqb7Qb7;8;!-;`%uDSEO464W(!%QPPXG#{g!hrI-ZZPY))6qBt%^lF-C`WCx&biY#6pu<fD*fWu1GeuVUYyTK&xE!Bpd;=a$t`6h<z1Nht53mkOvYtVaIu%)<F=E#ZujEhrK<Hw0{?fgiY*o(~C!m!3ttI)2N9p7T1T#hE4O17a!GBGHgS#`dne$*-M8bBBb@+|q0#Uk<Z7{pco`MEg$q2)Dys}G|6{2-+vVHN%m3XnaQ*<4OxkM^mM+2kiA7{{AxpE5_2^#RI9%a3u^!3Vl=?tR>DDdC9WNj)|`|6dZ!<n3mByL)}?3r<@G8DZajjahoW6%xlqB{E2oMC_q?(NzQTr@;CU#B{pA0V(_pWGDL;)cy&BpN=QjlARmt*^{{p<^@i5k4YMx2ncr1GT*{+B@$3)xY8Mx#;BvEghT~F3?eDu!^wOd=AH6Y=a~3bbH>&&9Y*^Q9Z}A%$AUNl91dU2i|F5IdU#h@CQq)b*gVwXDZxR+-*TTDr)4A%u>8e>dalffgs88Y4AHI6)lazrhHn-7LLbb}3OD+BNlHcJdLCjUuDG|Az2H>=+mz6&U?^-<Y8!uB=`ROCvT~l4r%eAmp=uIwWQ|hSP!s5SLzq!o8Z!mM#Q&0wCI+M9P-Q<Q!se`BoNsC)Dp1&^DrtlKQ~KM{+Em9wNDoB)VJBX9^=BVg<t08iJZun&+7?t}!pVShlob$ifPY_{<I8#&+hJJQv-}|v7;~R3UE?IX+=G4qjgPak`^J(L)9l?01Ui|%pKAXMMa|#2NT4(t_)_h8jJG5hfz{JzxlYlfWsn14i(-lLT9m_3KsT-Ie2#_!!Vb&%*^cOteJYH-I_eqdc2XxsmNR=akz*ahHs&g2YjAxQqgNZc8D8%T6KiT;eK7&+z%x<6b4%u@%<Z9mtad7^HZB5HnZoYmgd;H@M$zeasf_YKG2-h--DYq|P6JzhP1?{IKvhMz=bUpS`tAME6hp+-Fc7gvz=l@huiH@zEn=*{AlT<>(Ylu6AlDaa;a3)`U}3HGa%I1jps;%O&}SIsARVhZ6@sg3!I;w5GfhD^KUca!wpUnjMuFp8+P29+VLH!rF1ipSSz>#wY}QK^N^5;@^vOA~`yc5I$<H1`g>=O~MCzN_KU_yF<zlQO08$VDzt6PL$N(|6;zbP<nS~y#X^!%4&yQTvI525mVJCfV<~6$1x?@(Ikb6BQw5iRLUN&WP)mKrUSLlrBPJAT1%bvE3RgJt)=`;$7P!1#%k-S}QRe@_wT~JowW-NrJYrDV<_{9@$M}dtShy^~g<JBpTo{n~I_EaB|Twr4QnC470O~{_Xb=>=^tA~Cz8|QQRBuOGG=M}810W)BUt=uKw=??fUyF6cmE9vW)VG<xi(X)`mnV4Cdw{*prgQb4_f?54L)A^|n!0d0+?7H9ffVeE9lZ~7aqw_?)c>nr@^zokY@-(U*$OxpJ&)g;Jv>XKPCK4GpLEc7TFPDCLbSe0$MV@@_*E1$Q6xhgn`ZZ-JuoqN<7V#~-xKEO(9em9-w-jqWjcu(<jXZZr)RzD*s!rYS(H{^l4P{CqO{3b8Vs}M96;=NrWj7gU5JIl&rZ;mnCop}i0kL;=)s1}wIAIZM{~-AU4EE0W?6MPO*3Kz?5%|eNl&w&jmor_d?DPE#vmd*J(s=nGJomDcI~4d(=-8V+q$I#ip5(h3q>$OG<PL84`e`~9yxfy^5KXus$T8wU25$ziO?$ldY08%+pgttK>scuw@*7Xl>%&G=Zm64cF0q&H<))FWQqmdICE1hcs@RnC!bVT}F^e@aK7THlnpgRt3|3Ir1W<F*$DT+BdEp~4ZAyS<2Qn^EBZi1K{D!Q<#G*V?iVmIzQ!DV|4%~Rv{n+SP!miwT^<WXVe^nic479MGnZqTtr0?u{@ABuDI5-jozg`1Dp$AqET#oxHWNu;%9OBXZ*B*#pgsiy+`LBT}3T?H#cN{1LcZ5<};FY-jaD}KnnQnSGfosWiwagAixMRcubwE%#4qrLBb2WH(?o$NFXNFE8FsQ$D;>V~K00!X+<u?-m5A%_Vc8B4UTCUrn>A|X!LiWB38=va^7dbnzY&oSDvd=@JCf{KAHa;B3?Z+nga@nSf|E|1V9YmA8gq||QDo<7Eq6dky^B}k#x)?zmbYrr}_E=0BXD}1UuneWuI7F8t(}IPxf1XHMRRgk0IQ+nE;%H<~t`;%N?9MUbIiRWw<>fPmFT?3e(l7<y=UQYef^~CC9G+uLyG)5P@{24KpKg{nu!SjI;Tj$NL&xR68z${@=tc%?S&Vop5`Ztd#f!e-D~9P~7UH+9GKhfSRY0JyOymqyW;SQc&#U7X91<KAf!fR=bJ|9RPu0Vk+XdDj3UW|tg$Mz}Umj`l8KQ=>MaC@(+t;XtTay4)$=BkSt57}(<foc+0WmDNQ8X*2YPYsGE_8Z9SQtJ(_%T3)t+<jJ*pahnLWcd?StY|e%U0t8%vglq5ZFnS3zI0JZB{%I@dRaj7d9dQK~<7jVQoTz_GfT<=Th$~(r?}^I>?Al+Wju}Ca(YiVA<ZvoxvPby1%%j`_#Clv)dLJ{oehxreC9;n=!g@bwCaffI2u3U>(hjJeWY<OSgoE$SUt(4S1sOY{n{0E}Dc)rN=an2&Xy7z@mh@uY6}1aHf-Bz9l#?Dz3BE(84R7Cr?b$<DzH$0Vb`X{!lcZ>&yTIlCEA6Q|wY<5$n6Q42|i7?fco{8li;JTfGpn`Frf<Q01Fm$h_lr&eE6;>HuNCBX3Y|D&v73MLlH1q6d~6bOW_&E^#kF2`<e#0&?gkX+u}9al+|LY1PV@_|{XjD)!DvGwmP25LG==RU_Pp7sx>|JBZnp_Q_GT<p*-dqy+V8|LirKHdGJ!Ha#f*jE4T;exSWIKPIsa!0_|P+lyQ;yXCfS`G`q)=1^rg4=lVyjy$sKDxHE2KL1=8$1+((23k(oKpzQsB9uubif?>R96e5@B;@}F<+2`$@qkn?_Uir5#pp?7341iuQE`}#{6WgT4UZE15f;h@k(~!NyIBI4rk%!lH?`T+@|B~7lp1WBEBtwHA2>H`6%?dP!4{k3l;T>KrBto_bZ*e`(9)bX4Kld6=HL2u6fUk=0UMDbn6wjX{>XpP5`jN4j9@u(>?^9L?;of*$Pn@byC9d2-gq!|H6uT$nmrsH8WfwvY$h}8A7INGD}(@6&G*+d{SN+?R`B3OG1Wk~2CmRMv+9}{iWIn#?*ag6)<cTW0|qBM<rNU&EGOWvfe*W|6;f@5N!r+Bi9vOHC;ebE!l^m<QHGWJZ**lp>&i}4ex5N-o~9yfP<K_gICU9Myv1Csif9MxNwJ%XNmsw#plH7?<#1X8FZhv?1-;)+MVd_*y~^!`zFUQZkJ7BwzAx0{?E1lRSm<uX)|2xQvI^;TSDPmdx?n_WE&F0C${^@7mKTZP7cK8wJ&0gRgkuPh7Gr2nObCWnWONBgT-MWyu!)|c7@`$~(_@P8a=5YzwGnz;@`@#qx66{!lU92^9qo`q$?&;=y-l0iAsZQ4YJh7_Y*4(4`#iqw0|#n(*H+}3=r#VgP*17l`qA=YI>54_`cW()tI0%?ei)3{{QPpXWQi+d-8D^#G=Bw&+0y;vWCWeyY?VI#5BqHd*tg&!eAdJxK_;lBH5;@ZqE81_Nv*tPk6y{#c<ErrwDr`?OKvlx^G02c+(8bVkq)3e7KcvBLQBtrWjSkzQ*8}TG?-OW0((N&N@O0o{79mrm=`2ogeK${8o|F1kO&j}HPh$mCbH0Vke%gcL)jCmOY~Po7HT?;?Xd<@K2zd9(R3wXAIc?>%deT5B?yR6%h|R|z{G)h`0(w1Nl<u^PUIGH;-rwA`YrsF9+T`q)79W!>a8<Y%AGgbtjWU@LJEt)us{YHr|c;Tt&fwepfuR$z_4WsB3kt$K>iW~DGN*O56Cp>?s`iL-IymN40{4J_UGO&C1UC64n&tb|Jqc(+o+DPo3@S%9Y+H!M0J>cU0JgnTcq7e{DsL|u|&kLBA9prA_26R1wdTZ=bWe{b0YQb9nizn`=I$pQ(=Aa6$f<|hX#+5npNY&m&>CamKh^542Q59HHM=r1U5;p#(QyA3F<_E8!grmZ2?be8;L8%sdZIL-LnJE<0S$jwIC(xGrh2VjnZgZg|k5PTGa;#_<;y_-tAypUB5tIvF>7k9E5B2{d-87p?ZLHWScGisLgmHNtA_@NuX_8o(z;mnH<dpizyCO_!tA>nCLjL44v+_B$UGOrbFKqT(&04?OQ-N4=O`xvNEY@3Snv>@6At!Apn*4TA%*{JUa!i5EO9+CN|`OSn)JwKFF}LnOR4&fNH{#D;sV4AVez)7^xwjo13o^uR!1A9Np$mKk3yR`M!qZb346*Oc=){%>7V}kVTB>PRA8}!6m=wlb(p9elf?KOELPS(r`2NkQrh5qQ2oLZK>iC#0QGGQ~tgON9L`U$7=<i3>-Ue`apFSbmJqBz+Zekn*2cRH%igqNeb>cu@m8J@irLA+w+IP+$V!+FoQ*HQX03hc~_QSQ<q-TpKDRhTm&11_0Fh7v_;Tj#es>ryN^T78kYH;_#8mR*N)<sZ$*!D;f#4lz=RIgTBi=;GQRBY5C?Z|G95l^SfLDzW{V9H(%J)7rV|acZNY4-`4$s63%3@=GisH5G;AQ;Wz_)TC3J%;1aB$+wh#xsewZ#OcATHkz^R$mEzp=U6mMcEBZVV8DEL^gbF|T@>YMOlrf1zUJ)a<(4RN|QVt4{pJ)K0S>z>fC!}MstUfj}2KjO|YK#R!EfiaY3r<oBsL>Rpoi2zG2EH*L<aoGWT{>8X3m_h#NSld$($0sv{s*YNTKty!+r~sSbHt|p;#-kC_2s@+VtVcHf{5qU{F&=FgHgOW6ck6K$GQNg}R&A_-z>+$`h???-v7b?oOEZHW1U}zJ%Tb9Q^Be9RAo4F8^RmHN8*B!4VXR|;d+bC!U!R`4fpUVz&UQ(P!L>l~Cj{&B7Esjr!U{5WqUkGu9e3Nv%N1()05px;gT=Mh&TT8J!gR^C_41P?t^wmbE;gWjrjbPaSR7U!<OueKavcDWULQcJjLC@xIK3wXI~BUH*<V29Il9vW#8}Mmz@-Ie1knH8zX@M(qrc5QY8r_VM>w~c?*@XdoH+ZXw!wRZ>L0zND=V5%3kiT=-l?Fa6n*HE8kjmD)p?1W4qZcYr%Sx^9*w3|B^t+h<3)n$2n|Mp^&YQn>o5C$h2p0{M0kFf4XsvN5VPOtUYeshv6X|LXfv@2T`2CK6E(_M7+=w+(AK*ICVB)>H|3~Ao9Dhx<@ZZiNcLUh6HI5QX=FlIsVRs%M9di_ku7Sw0wxY}bV1^>8`&8CTxMzVxlnHm7)mx(xeKgiU~bs->275K5ZRMs8-@$?sEia_yt(Zo_hIs++e)vao@G6cre(vY9uPL`c8o#Y??r8!o@TG1C^NC4^gS$nj9!`^u4!n8DO}Gq3@~EgNKViJ;a0a^jfI}V9Eh;M;k!sr`qEhMse&WohItz=*_#+DAd#n3NAIj76L<H=?`ieDRyORYLII<6aFs&U+?dG+5S%R<(<OQT00McySk&zA)}S$GbS&7K-Y81RnsT!lC~{sI*bm7o*n3d^mD!LvLZJ(Z>ZN|C_>uY{Hy5)^)~!mzm2dTqs+{yu`l$?QH9;*9^x2Qq>M$cUv|y_wHz?iJ!`U%DO*9A9Gan;vy1w={z{nY`z*@6xxzIFWt1T3`fU$Z=JpRGm{d9+LGD2gIdY~~|Qq-@hI2m5*>%11l(Dcy-zOa+eU_fgmO=yFUA~8rk=9P_+mlfc{-)tW-<h>Y~d)?PAp~mw;^;{P0*Q5ZwRjW`N>7uHIof|$4u5&#HBBeWlJ#F3I>bssPjJ5k0e2{W`_<-ARrWaf?rC&EHzroF?A&kTh8wyJyB?Myhvaa$-BMZ6dZp;*Tg%)9Cmp0noy#bU69w?48p!@$gY(y}^^*gIK=e9BESTd4&SPjfSm;<8LcF|(Q)|smnA_G!5;S5tmp;(}L{ckjp_#lE;>lb#BsT*l<etMNQvkG0|xJseL;L4!1<;BhiC2(~+Kve28Tb3O2&SZ~HC}F!en8Q+}l$}4rq7rQRQWun!Efu2B;+U>5<x2`gM<;~CeD%LWrWOm5<y;{{N3MAQBq8n)&y8!jcMp(Yk@HIXP3Mw{u1H8yW}0RejtK`y_=Q8fzHl<!Px5zPi5@Xu8`g%!vc)qtjR61Wr;xR4C|c`~zjs3Rbkc_d3;I+tjt^>ZLw&Wx%1*=Y#(971WV0#@%y|RQTU#BM`brJ*rE|$H6S+zkRcFszWXJ(wqnJD0o7bxSM1Gb*?7#ht$5eS7ynT7mt}7L4D3B_bJ&DY3mT@&_L`E0brVc#@z`SG#MnvqQb8<mfg2e-10-9{!ma)w|$D@YRGYrgLzJx|GF<ZgPPZn-y1V10@K`!IBU#@<?KKrOZe)%V;<;@s=C0C)*qj39>+eu+5{V*c7x{`Q_!TE6)aWptsG?dEI+%1LZZemdifzyG|K!NpNHfPtOQ}M(G?ebr+8RwxDq#UJ*RuT?5*cuL%8+?=;6|~+uQB^4_p}P;zgQ6*3-@^JDF?Sm{?ZM-ZA&~&^57Ler3&?-J+~ZCDDG#)ZhtORT_*S^9mk28dhl48_!}K0=#fBqZ^>e{Wm#P{?N&eKLpTKd)Q5XMBxd7jKXzw+6p(Zf$*i0x3_qjB?t~?Sc>%+=gh!f#BHj!_>`T7S?i7vS2nzeHR=p(E3W1ZC_(L4k`(`fu3T?!)}yVJHOlU0G!Z^x36X-=BZTm=6Cm-eGz*sG$3bPoWKG|pN1tVl$-J*Pok-9n9W*ZCVrEUeWS7W80>`npm>XreZ1DPKk|0j_8^^cyn8bTKltILMy;C50-)AF$$J<4{!LpFJ#njq~NA^|v`|=U9G<tHAb^sCa=l%^j7T0)Tkwrnb%UA;8ZQx_|Zyg56&<0VT6gO85j<A1AtU=WltrrP}@q6h*l)5Yn>H^h%is2ux9`o4REgP)bOGL@KRU+vL%og>6Uc>nB1afecfVfeOPT(~rHDwTVbU<MLEYNVBhg2nE4gt^Kgl9@m_(pp05vI+YGhI^!go1CvBaP+7FpRuS>DkTgrFypF^>fAM@-?jn`T7x}O1F=|hQj2qMf^xbls4^`+@<gQOY#|pRDF?Y(Fjr^aAg4mU=fbH3W{C}9rACiN#5FR?Ap+79l0SDX1|5YtTqwns`IfQo-Xqi^?9I%rK_+s~X5k~`UKm{^Ca&!<UT?6GU+^B#?`y~GUYH+~LRe{ZhA6CLUcEr|w3<e>ehnV~`%Fc2IFQyi>!l(p!!hZ?oV49T4IaIEW#Nb=7|BgLSRquR8E$Jv$Te`{Q)po-#n1@E_AR6T#8YZHD!)O<61EXH-tpbWvqY+A36W|tj`nuIi&b*PT43^;5`HZ8$9rrSkGqeQ_2Z~UdC98JKRWo0tcg~klJLBGbdS66zHg7|225tc#WY1BZq9<vhn>5aPTos7dqG8{So*2CdlmU4lmx)2H)wg{9s>VFy`ae<R=Jc2dXY#JNQq`<i%a>0Ny4Q046|eE8Dyyy2-;%zq9ptkj%;7Id@6YGuOtAeAp!|*6bZ<mhEtB)qG#pJR<U`TdMw@IR2)R8z*U3iW?G|$LLJ=H4{Zz*tY3dz#A*%$kcBO#W2pWjpRr9DaCsrSIN>;N|Wy%pq;PDkl;oF!pLk#!s?5uAQPx1gn?T`Yf5#o{+VJ0CMA87m?pLrI{A6A=N#kRII+$%D&0@A+N)1;<9Jm`zrSxF+i_ZG>_$%pYVmH09nP4@f8lg(`mtEuJ4Y$BknFTF^UX`L4)+sDhv@J@TL$ccT`X-;-a@ec`f;gk6^Ns)LIKE2b|Cx-)RFhtNRUvjdPQydOGc%(3Id1-+!rO9*wXa$c;Z6^%{BUvGW!Kg{%g*%)Yv%*<Av|Z@o-?W|qbw{^abl;aHXDh~{4&Z`U)Q}|o6)+b`+v%B(8=I1~>SWl2J==0Wn|cC)VTPJE@{#~($1V@_FucOi=hCC6?ollWg0u06>QPPITFMq-JKoYa^n}Q}p{BFQY<`w+4urWKP5C>fGy>l?uc)>G?y^fznbP-}ztY2UK!s#<5<YP+hui!J(k{)LHvF>xco8xMG)fex#8ixYe)3wn6&|Jeb8=vTMB--d;n;Y_r{F!|*i8W47B#sA@MeJ7M3bvV!8HzJ-_D5&D31KvZcAMsXg`Ww?yNCzLA*7de%)HI_(hC&sT7sof#_7xNNgpG2*PP`8?bH`MW0`wQobAnRkeW4;#GqWe>0t3T4<d$l`m=5n9O&ZR4r<Cg;&5mo^2Xpt_<V}zM()9mcpfj0Pu+jSHl%0uPqKptZmW8p8sC&HR2Uv;-&Miy6Jsr)zyYbM_mq`lW$uxTp%Icg<w=YP2r^<@e=U}c&(c?Sshb;%yqB!dalQc4Zne(5+*fl_CHERH6{Rh_Ii^hK7wcZCQW1>M75$6P}}s?P-^%t-xVC2v|qkE#*igip=_Xz81jZRcEnd<TiKFcqQ<?LnpPtD+;l7&sc{piSR$aTnttfo{3t_+$Cd@~fMpXZLs)VIU@X#2$%n;~ukru0ha2*5&ms~c%^+UcFpGhRwdmqXwiqM`#PoI`3G7hXLJw_~!|?b=FGfOV4AD^>iZt|Z^hqh6>sy&ZTbzALm2{R~sdpH@VS_3dS5Mp4vd~3KmA5G4Ux;k9NUMC>e|0)c$!zMMIDPP_#ZA3ga?|6&t>`dY17X&zJ&3@Dia_AmE%Y({6e`D&2TAJ<TCNMe5cCAa3Hf-!Mi;`H%f&HZXbV+_!Syiz#s|>%CuM@~6d>`J<_goxoUwbRM*y+zVk;H?NZg`OjfNr)mwYs$?CS-C8k}sUox-}6U5F3n39V4A#DfDFP3m_s6zzEmU7@|Z`~sBtNvDx$!1u`ubew?|Veqnifos}XRvPdz*?jvAkapfo>vKvoe14B;<gf@)Hf4MPZo~=f_8{KG<i~|a$B2QEt(RXD+JtzHJiyVAng|v6Bs4~IMdnd066pUW!JzODykBVr2GJi}RK{X!PZ{+o!*?ZLV4X{SA#KwO3zh<bbzRyc8+PgaT#MpHBe#A@&c-f&Y(Lq;HTJ1Y>)gOw!#t4vAJdXIv<=cw1gVy7mdYttqCUR<Xz|k;d)TGSnjLf;JeqHME#YqHdH;oERHu!3N+QM2JOUs66bbx+lXH_qs=MGi$IYlvaQ)5&OX6{=TLIac$HkBI>Ri97n#>f|F0hkpdWoS)8Bw0<rfjw8_GE#uf$<Ei0zw|1V#dY|$U9*|>PnPpc-R{K(sp!U)?A5|Vt0auvsR;Ddy#fO_XP)(n)pG?V=62=^?IoH({NhTr2s2xvrJ#&G_Se#a3_bO+Z>9LP)s4Rd<u*^EDXM2CQ)J2OlPaVm)#@5GwNl`UXtaACUF=;Eq{Q%tsTiDEw>GVH53{MW@$`S;RwXYM=%`#cA8k~*HtVyv~g8&@GNeUf8g93<R~CGlv@ZiWV=##Ik3)@@G-qfC=90x8pQ-efOpOdfjY;Dk1}qzGN=FXG4?nfu_g=lZl3}G1%AwX9|nhFj-<5ON>!A}&Pe<|y@st+A8A0@q|>l05wGP)l#lvuRuh{?HbHt6YP@%s0siTyeyFTv-j`Oh7sK^UwrXAEZ$<v1A~)14G~#9q@A8h-7}veu;vBl8b<IqSf3Uwqdtj&s(Z%|qV>JB4|BVa7Arl~K2?}{;O_qH)17^o(pxC%~WY#@l1bx%$T*2fOY)YK^k>f|fcbDWDaWahkaer@SA=7iPgHRfAW}B-7@*`1XLvN9-zTK4K%_I4eZ&Kg&0Yik5AG8C!D}7)VUtppAPs)I*e}F=SIH3YaSQLtQv&Y+Wb-JyHt?YKV(@PW!umObzVNMeUMZHhaAx$Yz`6n`BKveQg+P_di(+AdIj)2m_g>G*+&3=M@NFNm89EBf3-^>4kcw^L{oQ*baLGu$IalXl<M`zbg`rqiy;!c@xa(i4GbVqoC9?lOep*>Jm>rIKTu<s%}icW3THOc5rsN=|i7_stLmc!PM<`ejcq7O#2<@Na>pVN6kXO!FgY^Sr79A>Rpn{AaEHMlh>VLt#9G@rT91S0GIwQ-iftGHr530ozsN#bWTXg|5`DO-`=tB)>Cxc||nFT@$c1#A9am4CrQ3Yvw@jifU$0IQ1&Q~D?i^}Ly9hcI*)!IG`~P~`v0ojX-7)bn$ksroFakN&;WJMtKKJU!2fKB@P<02#1uI5?+IM|sLSN-r2fc^B?O^~yI#uBZqVroW)wZLX917Ezv09sx~aFd;YH8R}x^dY$)?T^hknN>FcOXrtTQLDq!5vfEA3gZKsq-gboLEDdmPch{(vC`MJ@P!EFY_=56|L7(X;bb`iMP^l<58JeQ!m=uAX=DsgT35_rJNc5vFXsi7H-67`KDTfu_bM88Gh;XIj;RKmudEyp>W4@?d?O*iGMU(m{%F?5@b3R>McT}s8Z)P+Aq>U?1>dWd3Z><HE{i@ETN_IJRS_Ce_|I<q{Js1{7v^kp#z}|!?mX2z1ia-f88Jc?I@7k<5z#MYKzG|%pGNWfh6Nt%EJE+H4uSXP;;~omUoiRf@gb!vy$-xdQ2&dMB6z*fkE0>er0Q;IYu$Pe<#uQw?_h|`wvZIk#%>y|5P9R`zE>YGmbzGXT29`sYODG0;OYUE@>K=yB=q9NiTb@5HS+~-Xh;1s#Xr7?V!WR*fpe4rVK`5^bJ7NJBrGknk5#nwWRD@)G^j>pDbKk_FMr40+>UHqwB^B4No5}N^kh<=|BAh<<W*W`UonXdG%NT_@ck+phMi|XQ@Z|PF>e+-1l&S=X4W39W!f>3Vo23FQ5DYkbJe9=%ztxn_Mawirf3<fgwxEwV_=X7o4tn7JgqnSqqtVVorB~RvCf$+9b*>m5g|4l0&&r)Zkw3DiSRJjeUvgcCn4Tr^J2>OT?PQ~VH`(NmS-*`K=7;8XXb-3UX8!y4@l7OY5-!h0SR7mWM}xHz;GQ_nqqrW>+divK@5aOFy{T!QR;35B+3^>lUCLh4JuhseAuvU`dr@+F9z6Q)1>8VPTP0;0L4Yd>HT_n|gO;4d|I~qakJ=KIJ`dl`kx;l!YmG!YGom>iL543YYWIayc8QjWK<Ogf@uCNGWjtdC9U#%*2?)){d-SUQ$<0!=;CtXfW@&3%mD-;Mvpo|9gXfTdRl&bxxkcYXxiJ`U3I-_7BDHS^_ql%-k}yU(L=^)KTajq9Zp)PZ7eI#d6QpTy`WDVLgfSXd=|^{-1I61bNItW?j+bs9-kFACA7vW}Cthg9oUUXW3lm97E?^VTi11`%X0`qo#|}KUc}-95xBG~VNvO4wsyD9nYfSy0SY#oY2We46d6>#}aJqv6?}O7X2$&+kGA%tz{g{<MBbX_L*UJ6G2V@W{I6qoHr|~ws+re{H7A5OL^gS%eN-z+!-($$1r;wqh;A5O=XsC;YmW?%E3kC2HRViQVd~V1>zE6WT2&1%KgoyvgfFUdTW3YHIAGV0ApA1fLJT;!wkD*t|h3tH-R#B6Y@tlVX|Hc7iA{v?jf;3Q=8w5pWS8C#AFlAeQzbH8y>4t7+Luv>BqnYfbewpAk=73r8rRu2{k02mRC{(P}x~lc&HE$c<FX+qO!Ek}-cC|tQgyactDn+Zfc;_tuw7~0oTcaFkkysKQbGz)oHf0R(q<G+x-yon>V7Z*w2t*G)up*S@ZyH97i!<UahQ9KrGERVwf{kK0iCKvbe2BV7immm8Ge<Kgh~8OHT8qma3hTGdO{`RI5N7jPE0vR#dKvLNSr%kG=H{pm1T{u_K?F!0(c|{h-3wvqz^sZ+prFk6IcT14{ABK36e~%e$LyzRN9umt+bg*HRcd@6kV#(MaP9jKa6LYD$Ia<8A7p<jAEqfxt{i<jYu{=*nrlx*IKGg#eiQUky8RW$`T{xGA_YnLvt`2BBW_RwzWOiPx9X7Iq(mDoXF^o79P*<RJZ~@#Sx|K#!F9Uh@=0nK5idc!Tzr&UhI;~y0Ix*Np}!A3r5u_!OwFs<-|>hHJXF&B+s2m>S{x(eHeL`GWC8*cL%!5U=%oa8IZ8!^YI}+~+^Ugk9O6yFl$;M2K_HDlVtm~(CwskX@^VY;PlNM_)szjzPajsJ$n;f7Y=?&}4GBG{kkbrc3k+tpryi@$IfBDD181%Mw9Mthx*RAWEhplI!BxpTs>3UA0m!P$n{4qQM6JnWv?4$nyA<YKLJMy%_1gk~Wnl5eG|L}S1TXEjy(SYo;OmC)eV!y*j+tC}uO!5=o}bQGP#Oo1X8m5T1c|gL?_B!Q4%OBL=O&hOMyx#QN^fy)6LUnzPG+#5*ab?dsWHgMau~db9vF2TDJF$-@oXKIkQ_i-lJgkh5gWjDTB-%)<8oT2djZLavz8oG6EMj1wOX*67ypR8QQsVwK0;!y%h`awFf9`d<7}td#>Sct!qR{R_`I!jPw~9~p<p=|0BU&?;`i9LfE;xbe>_rV{RoLbm$rI=i=9Y@$xPMQgCxnOQ44w15QIRi!}9!%qt@k4gXUTI7o7xv`a3Ydsi`Q_%vrVNpr$qf`h+Z&b;kU)hEWWcse-`Wd*d#<9J7kKf5KCwubH)sgAd1R4D6)D5M#(PO04+%E(utJc2!mJ+XE5Ew}ws^Z{Zj$?II8b&(dmYT@ENNd_m@7VS%xB*n7!dsuyR|ykrq10W0x=WhAm^AOv6N`=S)$m)#R5$k2=FV}Ty0+iq&wuY=#XrLl@z>xh8|{caToGmVfyB`~BaXuLKje`SY?VTU4K<R{3b<rtpwl$CaO7LGuB)OT0!XlxQ4-y`fUd0uOMd&^dRNoNZZHH4z*5XvzI2u|yw@(1*5`H|*)1l_>!wnivPR4CDrfARlYRb&4+w~-KBS#H&c2cR($-sq|B4-Yg){T?elO11X#a`sLatl%}`<MnrJDPTTTw_I|_!c>G1DZ($fwcy#1z|jUNV*OtM6R{@dQqsslRNo;%OL?pN)On=I!fv_3w!yWkFm*zVW<~WxxY-8X5y&8{PydRRk)m{`&)&^OV2yuQ9a9Y%3S1tXAL)OgfN}S)IANfGgnV;jlPbJz2W`FL>38<0pm{;P-<NOa`|qgj&~!Um3nyACO(hCLZUxs7UL)w6Hq(%|oe-)j*VSMo;{ei_&_ysFAd6MzQnMfmr%>(MX{VJy%BE-vWb26vitHBnAI$DI1P4I^W9j9;G6IiUav|I6q@XnvQm<RwE#^6;N_gV+G9DSDGkKT3s;sC%M$9&DXuAGIS!i?vvX-d{iMDZKQ@gojqPI#v+`A~;J1qqLr{2c{PtJdvwELkoT6`1XGsd*lWnUs>Zx;ABx`E2wtm4TNYb(>8*dK*>wpa&(5P1)-fgeAC6`D1Qv0loyIW{(nj`ggfE}93af=xP$zAd)GWT!7APl0Q(PUd^to&`juCakq|xMoK=PuvXjL&Q^Kq#Bt>li@`+iO_%{$&Z+#?Q{SNq`B!gpEf9T2Nj<;0r4d(59mu2_90ql>!zV5;AsW##u|*(V~&1dFqjH!CW(U*pT-Kcdj^7D52|~X+JeG9Hdg^hZPE9^ejf?FOV_5Mg*9AAd#2z)Yd&MN`dXb#t=NbW$<4mKPF{==HQ(K*$wI=f;Rc{CAku&8e?1VD$_!+<^*($5b`|FoQSRtQ)s$gt^sDbb&GMxJ&^r0~mY}UI=nRyF;H`0NGWW|4&8C%Yc5!KVI+mTQGD)7s5UjRJYmJEeE%D&DI<mhQ+fO|qpE;;8+>Fo@@M|P;nQ(^;@)`;<xr`u~oJuVSyRvMmw3y2}eJ5aw2H=uZ|9|6F&G`fKQAxAF-vOn#sfHRAKG$ZBZ{!$5S<DD9Nwgmew2cQFw1Jol!eM=2^M(uD>|u^>nAsO6{~OI(0`e-k-8MYgB)}a1VZ?EqA04ob<3)W}JJ2E;ci22*6d#18T2qUU;Z{L=`7=qz;df1*9AKCg0{oKn$}o{UYyj5;2{>!}hyp{i1g7T%W{asW@g&vq|3L7{Rh0letR6=mq5H;*<V%}&H9V}uY_Nu>wUcRG$>?YN+W`<>Lvd^C4F_1JTzg(RNV9jr!oZ;~wkw_Beci;~ZK<$gEgXN?J()(NB~DlV#?HSM-?hzV!{n0mUo!uq2PqucqQwdc*7TpTSGgz&v{Fc=YaVwyRrAY{t13vkoLVYLZHW5ak<hE4lJ;k9v1=Rpb;#33>##J}%kr(=gUA$t{8d5p`TGTKO}l_o-~#X+22mytA0|UOS5M3!gOEr-%A!%oG*9(9t_Lw<u9Tp=wym9|g^1Dc&j2RUj4^R6`Kf!&b>GU=F@!@8K*}aB$XTs<N=DO3j;2#BO@hw~LnvcJDgct6#%N%RSv>q{yu%3rH_m>$v61D|lzfk8h#Xos|03DQge;3zO8yu%I3mi)pR!{qYD^g-R)fTL8=mhb6C0>sn+WI4ekl`&yVx9^35VsG4sht0pzh9&xECR8EgepdPV(yqlv;NDfSB?G^fxi1cp8O|H^XcT<;P<J-x9{>{YwoB1O<GF?sc@oa=aBRq`4KOf(vMw_8vO(hmk~(9|JfaXmMDdi^gxqw(HCb4>ystKt?@gX@1q^u#`j8YUku(_gu$VS3H;0t-hf_L)&VT<}=Kf@CtNSi=x*i4euGveIFG-aG1#{Uqk$;jAuyhF!x3D#TU+e>m9BbUL{L1#*%=VM8!bF(L8M$0!Jhbzs9oSmYZ~BTU<c6<}JnVO?a(!?SxBT2}o<0fR<IK6QG737Z$ZR(Bp$*GE$?{Lr4p579oHL%VR`3(+CY<^Qr;#sR3RIgP_%%|1>}dD?H*d8=Jte0hC_@rr4(q7RlY*;7*nUWc;l94OQc|4vmoRxJuRhP3~Se;C2PNW`0UY4=hHN5Fg3;*j`vG!GW3WEov8s?o=ad;R6rlEQuERdph~wHtkpE(5^0?isFNS&Ae4mwau_M#M|FNH?<DxtgKu^Wy&<SESjWML2!lQqgp`8<RgYjB#kp5Wb4(1psmE`J(voazAwn|0K)-cR8CfOvP1_tXm1@=8xBj|hUc=zU<c<y$H^elTwG?2Fef{v6^2mAQoCR)k%vKn_0cAQRYv@DUu)1_rj<0J0z=n06*oIxKnr<v>exn~=o~xsAYGWP&E#}6mf-OTK*9fXv%u3Ra6vrwO|}||IIF9xpK5zr)p66DSs9o*_?3Lrx&avEol?S_Ze<B%d9NujdHrl+I~Re>t;6L@2urw*btd{PAN|Av*7)wZ8#n}P37avc>AOn|l>tJYuV*E`{9=xkc?htOAkN|0TFQPSV<_@m4H}sbd0wzCiDkHqg`1c9pkpF{7KQ>X7ZFrtTbr@&GjbO1K4|YN1gluhQG?jW)>E@44k;`|Xltq4L`{sQoUbF{6-QJp4wM{!^B7vVJCm+~!MJvWQ%vj2fkdqux4dK$s?bO%gzm6<pu0-Z-O(iCGFQY7dd#u-<gA!cc#fKmHxx7djf&U9tPNF9UW$5XVuBhb`#L&Oq$o+Dh%l>}N?se0-nyI!CH3EPK;*_5f$9`8KcKBv)&E4!i%LsU;H!VUh?H<IMh9l&*iOY6?6%oEx@;(<NHm7{9HI```xE2jjo_0y@$_pZE%~BxSz(k36%;-LUKQxfe+Ju>5rC&>SzUpw7@ZAlGqN0}Nd&W;oaHbw(yh=NAN|Fl$L;F+vR?P43SA5E-g_%}=BOCg3*Rhs6~e+W;^Og~goYHq5?cd@YRx!BMfV!WRS@EEjd2qeMeu}&O9_3K$Tv}YOh9}7*>5Dn4H_*=vl6rdWdNX;^3!-Ekw$EmOxXt(GB^Ppg6)IDVUh;=JfIQj{&#<auMhYWYPs`(3+TdA{eW_vvG5pO4gwLvI<1`eTjcY@?GgozQJe$M0d9YLM*2*6L$uCJSSO@b20qX<3&h>+tyKWUYGy|?+Gjt<^cACC_WXayzJD37mDt<;Qq)W7l#YrlBEXqv+zOmIT40%#Y&y7tM+Rt^xZoP@29=ew%&!~+e}C}u%4r)lfEtFi4_!R?tcj1gRaj#J&K$eY?<Z{WdGhCwh_La%?!mUk7^CH`Gi(nNN-04U-myluRzeMiDeJ{KEKCzo)|Eq&pd>8xw5j~hvtLpPrvw7*#3(d0ov!+A7^Fj{;9B-)A^}&chxW*2uK6d;9USqxt|^Co5W+4-lHb9T)zh?*zf@LTyesp`&KTL;2=J>cJS60UG0=I6jY<5?tZidLiQnCHg1#hR&B6O_8||cBaf#*Mpy^GEF8TtV1MepGHqugH1{OfpziC8;)*F|t`7&7%GMQ?vOim6@i&0@vVJQj^i^78mvI#2FNCn@}0@kGh8G;M7!$Un0u(au2CDl*+5HvLdQ)%#|O~}2QweTYer&?9fq7^G{3C5=>k3|M?fWzP)!PXtC$)7Z3xKGNP`AM%H>bEnO015Xc1V{VvNPs&~%vA#oL%gjEqmV^Njj>h^8w$)I<UvsnP}qPHU512>k$1<oz50t&JI1M@UDAg+v&STKpGM{Db||pvLsji|#!9|P&Q1hqjz$`{D>0wZJISo8@U{EX>^cBQ`$j<83{ckh7|W7y>$SCbYQyXcX@`0S%B5beWA=TDuOQ!WV&wcSnXHw&orm_|yGS+@E^Gc?IiQ9O;3+96Ensr>I}~Z_7|F|ch9OKufNm$iMvidu_cE!%U&I;%%ZWgWmE=ZoUKWg`U>k6h(2Kws8oK*6x=ajO1>()>tv;dmZU|%}R`kw&wJ_gbSQhuIPnRwDN)TMY@v?uPZ{iiUzSfPCTp&{d<`{zWLrmTu@^3*p_3tw9gb}XaBP_7`z;tnM^p8QJYqovhx1$oyiMspV#DkrP9fS|W=xKV0S7f*`DdNUUbMwzn8{)f&xe6Z5E|I~hJlrgP@Ec7--L?+d(qMS;c&h<MF5DIeIX)xYM*^=31S6*!5>KYT7Zb&~v_p3ty40Fx)SJbvZR89G)T&<MEj{#c^=W<lGazVo7bS4KyYRA=eBwW}{z`{Uj?4}6v%C`G;whgk8hx1z!Oit-!B|aOm-FSqGGSKnvxTw^jUUb_b<H#gert{<(WaqYkQo)-7F@nPO#nvL7kkOwM`eCA))=6wA#kLqoTE82he+d^dgiS#?%NOz3FW+UEK+g#=P1T$)o5C2Q-kkC4HQNvGH;=GJW+0+_WcCPhO2mX0fWUGKD@6dYFXe4<ooM|brmjjMm+>1%#K{?eH!P+5z%mY;$l%_ZT{I>@d%=N>7Of(jYu=DP|RfAztR)^+j6MH45C1?w@U<OS$o(Zm|VStC5oG9O{-fDglk-Zoe^0IN5(`~wKsQMko<9^BEt&gBOhP3^a{0}YkeznHaw)n+7*gNf)c>RaCq0W?U+|QT*GTV5^ts~-4B6c?fIWkMS=WL)B-4EEW5<L8{1D;Vme`3t+F)2U{HEYgAWNRemhoWvwzUT5lk-vs>o2OFR%lFc&P_G$4_*L8wkba5KVQL;jgJ&P8~1rRLjY|?$A#=5~)HoFTU7|40Z0V%$gE3Qta%9fC$@J?Y%HBz3%DI&`6~%c+4=+<f{DBsDnv`hkHv&scM8BE-_NkaZ!&(zQ+n6RQe423)l0~lExBX+~40ZB;hP6`Mu9Iw4ubKnHH9sRqPrj?6E}w=tR~uGm-?0&3_xPdxFo-$e~Ny^bxeZGt594;DKO*Jz?gk9OV_^s6Cy$Ohw1-G9PV2;pFc7@?~QL1>hliFTm<vqP5G3wrS9lSV|_H1fiTc5Y-!W>Jdl76P^bb0|J2Qq&avKH;|YSXiZ^{5g4<nnQ`kJ{v9c$%@BD<)b}l*MAV8H-`oVGj|R})MD{BRE0Ufvot1z%XLDVtrvq1wSUEWjyL!^!fS`Pj+d~k($GxyTsX2e4oNu)JOwdBIB~9`XOQ#eL!zcDDFtZzQq!G^iIY{K&BRh-lbG=s)M-hUD*S+MJ3*Nj7>W&Uw)zbs6b}3cE9N;zDp3K1f8RS|95RY^R7~ECVZB+-f*@wY#*GS_`4w*UHgTJpa3Y-(d=Eq2vT^h8$nu}9+JrR~eK|JzgsVs<iwB_cYPH<o}$~N~cB%annkWrn8AGAI7f?(jSkpk8l{|P>V2Pgpf{#0sY2cq0IT`yE)ccy0yO-&V&^3fZvOGuu<O+GZG8S+;;8X7}x{?WCojh~$6fu3!{F{SIEnJ}q|t9vFL!};i~<WE&KTSfFmV?vr5M^}-nh?X&#IWh;MYUY)95zDjrA-;hQc+c@AbwF6GF%N@K%@`0bw!L&F-t0IB?R(}Wu~0{a+MjZ_QMdG{3|m89QM9FRljy`8xdisnK9eW+gza6S6gpkrl7p<FHz4&n&IWfPcC6tH%BcjI7(yLz29iLo8t*U(j?A<@Dfr$!%kSEnDY+CH?JWaEfD*ejd4%+#aB29d58?Fl>Ifg>YE7cHEM%p^SJ*l!onTMzkwQdERup;}CN3smxw5yCfl3ZCL@=A-BTPQE=}7ZISy{ryrHqfV0Du<nnl_!GX*8+61}-y78+A`-XAt?b&NDWb?!Tb{=@xSzW|JN{&6L@b_ey@Nr0~eX+ly0MaDasNQj~<xqFCnRUlkts-Tgy!N07UJh%v5F%=~>UJ8#TYITQ>SB?{XOJLAI_+9j@5?(`RBq_W$h&DnCOr}npFbP8CF#q}EWA!Hp|6sfG8IFE~_Zd^_2$*|n#8M6f-)!Ziw&Xx^H`@8v6^F&6+2~uU0A-3m~II6)}V{Z51Q$4FYoYIuYf}9>g9M||xgr!qaX#;1cA`d&r@xo1JHl-==w&fXS2mH^ec%oBD2llKIr(8e65jRvyyX2`$>K<|jX3!>-au_xD1nQV6Z2sc%OL7KhgKBKLwP}ehzrG1Kxuo@NcXb-dk%EIHPtkD(yrSsHV_7iY<>t>ycL8lX1fjwBOH2?^|EYrwhwZAb)KfLT4OBz3Hn)m9SAtg)kFcFj!;DV`tP~+tW74mq#%r7UiZ3=MBt&JRQ^@3D)Sea#F`%pA4!MfTgnD{dz^gKOX;I4rhOA^GhMw~Tdw03K^yJ?sy(+{?F_aM}(OE>VrPsNLlA{jX!QV$GY!E!>60=-O(zXMoMkz&Bj6s{0brN~E$CNO+P&oj-UV847u#$6RW5ep+Hjf1;$@uH+3_An*(DSwgtU7A7_NAX6@<jOxalBIW7q;kP#p2b)V!MJrY`%JU>usk3L7;^T`Oj{k3t#XZ31Xg3a7yp--Vz3&UR9U%@dvFY+4m_?I9DnB30a6`x+%OiMOaF<O49!7*QU8SZIX>vJIJ$smb$#vKl7uqw(93CRp4Yqe6$TAe2;Nq-mPOjp&EatV&&>{mK8!fa(w-l9Yo@p{d8hE7yU2SBqDgMIGYZ|%qDgtez9#AS*6dGqlD<8%u@vhmde)w`@vMcf`AN7@Q_>rXRQ3({g8g<Vq!aox6q75(4{pN<^ILzPBy}qk_dFoY~)l_I3mN$5|;g`Z>s$9!eP0o(#1qhixl|!UkRimq$w|*Y4XycpNa8pPJ8+)m4g6KGjGf-l^C>=$?VS#$FVt2sAIH0j94Aqc76Two{m?V2bd2Hs2SlHE~GXEd7s!ePS{63c*X)ZSiLk?C8xA65Ve|kA%vvDFQl))H*p;=yMGHgZIfc+<QF$6e==@3p{~TU6;KSfk<RK->9*Cduhh@wJNeX^6RS+29V<ua>KX70B0^3=5{B8#+xQh=0z_^=3y47v81oF-@RLAX#|EdD9QJK0ycyA^_>u8W#GC~Dhyo*j)E4eW_Q+BtCtp;>dwr`e@Y&#k6lT8w@|8gjag#hd_DM$4QBvZbOm~s4m3mwSm+nAMSWE17EmuNcl(Ne&tMIkVz2_Z9kBK)K7Nev+fq7?<V0*YOs_ZuYAK}Y~3=ha8u<9580K2W{p{B$GryMvwVDz4F<DQ51p0DslGt>4PF)73%8a7tq(n`-i8?YDz88p#GZ;3tk$kVT7(z6cUbmD0%Q_N(?->KjxWAT?w<CLMXgRaj5$+%6fLk|?ubB_8txjUmkP35!3?DE5N1pX=~4gpb9Hpe+Tkv)H0FIiHi9G9dPA@G@MRACbgIunQhSB;puzn+w)fW-A$y&V=`vdiXcZ>s~u{%hwX6B+8dEfUtdfT5WH#YThQu!>?vx<D|_4~*NQq9xMxU3imf*oP#0g>j1w8uf8rE*O%WgCV#$)L5KPf&qF#&UK^&eYQG`v~ezBb%VbfIemA+7?KBXWnhHziR+QHBJDNh@Gee1i;(&@|5TJLn>OTt)>49juto?jVlb#x#SSyr`V#m1@DPYy8d-1RhmUIJopXNbpERTc{y~@#g49P~-*S%u&Szbv2%ES$iOCOJ-N^5+N@o1(a@`GmO!~;4_@aR4<c8$+=mGqi_mI-pO9>7b|HcL;Poz=fqSK{rHdnV1NR|b{=7kj6`+&1Z?-^*T@3Ad>(Z^h0@^=dPaVQp?LQsl5drubceN~M^zOBFzniYG)`z}goj>+L`LnoOO?i+qgb^V=hVY`-%%koa~0oW9Ia^{UXPiKYWy|C7ifRucbNkwudgvP;OM3G@?!jZtJmWs)Je&V?~#HA)=%u-wRApek9kmEKkqTb81bG$l$q`x!uXH;pIf<|rJvP>W=S&m{7AQ8s{sdkkf=Q~s4+lk0d+W<nx31Msd7+)C{ewN2ItPSwD1cja7=Y^CpT=M6A;35AYF@#3MMlyu_#0&VvWz;=>a*2!ep~Y1!Gajclq6nv8D*#~7ycPsb`X}UF9E<X}2r_k6(31;SPuG#TE6#!0x~9PIsl?BUkE?H|B6gBW<L}HbZwJL4t)|5~s3S_mo@q|3ej<k<(kqQdc#!+S2NIt|g~{RTD#^!HeV22~tUA!aprN^4ZFDQ*V;Q>v6-P`3GGefx>Y?QMb4H?YRxf4p^aVr=d4}>8fvE(N=SE8mL`&G0>=3c<0p1gB?@Z|wn-26`b*ij^GwIbN98M;#bB~Qi6d{V;3X<|Jx@`J;-tni?qhhC9Z`TP!uNX63f|R${%NS=0b^=h?eP~KGC1PE!d|$5)$L`w;F(vs_LHZmvampo-yJ({4LU2Qa-P$LFlOOFGcMacK#pN*V@UF)UWHxyN7Jyrhh{q>4DZTNOP}v`ic&}1p&w4pslf+M9ZNE35<@tWo#zw_qe2ia@Hw`pYji1y12fu<@3!e-Sa83b%Wey17W;6(Ju0n<{C*j}ipAoZr=b`RQHuEKygW<>>(v>3N(&Wb62-3@v;1a0l_X7JE$k2_vq2KZnkyfs_2zsT)Rt$JFEPypv%Wl1K<)x^2Bzj$rB#EfuO_HH($!Ubsd`e}Mu%4t7@@u}xOgPS#imx(DnO~ulT+&Y?WPQ)LjSh1u&%GYKxHvJLeSt@Fy%32BouwCks5E0S;OgmumFQ*?lyLjO7HT^<<FciHJ+`Gezby<`MH-e8p`h89JHa`W76?P%v~}-PZ)#3zFZAY6J*?MAIiLSNTY6{Z*|;>Nxhwu*$8xUt`b@-{uL{e-Fs1Iv>=-h85d-@hHwqK5^aU}1BDNFg!ZaU?12m7}^aB6&LeT=g&;?>J$R3@t%cWR4$71unjb5s>2rL-My7SOdGd!L>9qU;M)3mXRdWJ(R8~hrn{qotejyE}~v@n+$6cp{gnhDfr<Zf|-Jt8mbPCX&Dku`|<W~NB5(frKlC^uslkh`*tnPslqM{y-VXVjmmYoW;jP*X$Qq#mKI(t5l9wya5=C{zkQs)Q!s4BuRGo=tlG{!Az(p}|5#if>Dcn(s3N#Q$K?tNrJPf<aDiTX@xl#JWROvUr9F=oNW+FbG1OLS|&}?g&+vC{L)1BIizgEJpYOZIlJ!I7Y@*t|p-{gex-VOiMNqWH-CCFV&EXFlF}f7BL#2#<qY`GF!XmGEvKFqHO&fgJmAQ+m)YS5?E-(pJs!0I09u>LQB4&N#g*C@oUU|p1QD7Z~q01l;W)zOwYt9+i5PJ`q;sbFh87Vhh1>M&$UExAE+=PyIC;CnvyV&0ZTQ%UcaOu^PFXKqF%beT90j`mNvfRg@8pUToe3Om%30b0Lk3&R^6rF7OESBd8yJKJ)F;nb6{OE;1|+BbSb~VIZ~`eB%9v*g>-X6Ix7FaEVvi|cE-EvoPitzL>8SjN4}BFARGX}zbfAJn_5T_fPA*t#83B&>Qf~`h0xpQsx%!A)x&Jr;bU464kCOr+%m#7=mp~u@ypfRopU_@b|utG3xKlbPHT%h!%=!+c-V3u*k-D8joOay{`mA~wM7EYZlSS|y1TjKecOQsGdhfj%g6MAVtb_V4c1rp8o>&}qkOSp{*P5Jwuacj)ORHzwGzJhrvwS%K@JCmy$txvX>i!*#$G*26AAacj}Y*6c%yTkMlmi5c+WkvN!`?G9&mlM4cG=CP@KysbuQ?~npTx#3apZH?GRE>4aYE3OK42fn_3+gl8)S{Jc+~b=jKscpLYgY;~!2RU7kMH^bpz`cw<I{sNg#Jcq1OEb>fTy)=(SW;XEvkA7CVJq0X^65LM;Q`Rl=na*o=Tq|~X(OGZF95H-Rqp<=Vaa-X7P;~foJ&CbIycFAhnyfWE0Pr#+7cq3P|$04I>3YV&kz9iNFtAb?y$pK7xGz~<G?@2&BUg5m9EJ^n8g=y$(|1S*h@XjO|ZJ!VrvTqWmn}^OnL@^!`Bd*w{)NqGUYkl;>0h!33XGT{>ajDV?idz9z69!@BK3uWF;9Mx4eTn*p#yMs+a+A<ZDKJ;6t%IbKaZVQs_));fEl0FJ!Ea3{Qa0vGBsQhZUW6nuC+`K$6!%idlzuDa;^UZU@{y%2Kmzc4II?|#lB(-z1gEi+x&KY%aN~tvzfxs6Pl*00n?FgNHlxDPB(*P~;K-|ehKyYL8#Bii2e7Tx)aYrw5OGd0vwL0fN(jCft6TPC@;M})OgBuj_L$%_WNrMU?hS&8V0Zqd0T6cDje7#ZXm0y=Kx4Ka`|3SMyo5m@OiSmiFJ;42;TAS`D*&8+SrlTRSxZ6yM4^FZ<<BffG)JF`QjNTue{Ztw3SY6N<>@!|QqB-KR;zC!r6g<$xA*L$Q|wya;8AC8=__b{rskG_JuU)bJ72vpH)r&oFT3T0pJOM4{uUET;I#2>m_BGJ&j=I2x|mxz)f1n8a(o3c2guOXA;k3|#4kCS@D;MwrvdJH1`u6s51Y?U%B%%GQMs%)6Ge1zCK!P+6BP3}hpyi`V?vT@NZAlg&?Msm&Q3cdFy2IDU0N|NL&^<@H$+fj0bT3>7m~%G#B4tlM<0*|>k#SXOod%WSnw1LCqF}tuqa6l-%jHmd7GGOUdq6>7c{Es#+Uur@?ykrQ&_Mf1wf?#*o;qEzaO^Wl?NWTgX>a1{x9;xIYh&q&(r(sE<QVhi}+<~o?!N+J21(o?KasmY77cMa<rrPqVh^8B<KU}DDX84;E5$H_6y;c9YxbG6)|$=BAiK-50`0^v##%uYI$`W0I&fBJQ3<Q)*zV}*zJsk1$iZ&VMdI%rd|({6&EmZk%r0<{FUj@IDk8(fsthkc1h|`E?R^qix3r4mXNc=nv?m@M_I(^k8uPDByhbblS_lUVvankB6ANrmtZ3Xxs5nPpAS!b17tQDiN})n!o{BtOKiTh4$zY^L{8eBA>%Y$qhZH|J@i*AB_Le%Bl|$cEebUi4P>lvze^tv%0HhusoE$X!|U{O4rDf&>n5+x6={K}BX}~M=)wYZ&PUn2bSix&h)_V!_U{EJL|`BVX&FWcf7aB19GmZjNfj{XJN_9sDkoyKh_y`qR$NC>>MVLF@X#1w=S57jiZ5}izrD@g#V{)5*cJ!M#3wzKggJ(Wa>=5Dw}|&b-Z_r}aBp~qD9E?i02labN{bkcC5IqH=Mo(bv2p9dr+Ffom6(JwB2iNT`SyYa)~5r#lAo}&m)Eaf>^HN&5a}a-{GMRwxpe%#G$v>nd`IVTwvd5~YZ`9LeI;*_)wxtHjo|uR8b^GHHmRQ5aFW7mkjrWYy=WGVK@V{Lg5fA+L%F5w#PTNj341y@gdXIRpmYvC#Ab+B&FeO)x()>Bx{-)+L(?{YLa;Swq2R9RE9}VlSW=n{7BY`huAEJ<dq^gdaSoR1aE-xM@33j@V7Wd^wHU#4vMwIjD#P93nbD>|c}^o-Kl1JT(jc1svPCB-uSJa$W@JnZa__pxnH$G+U1i-GRJFgCkzP2Y4!iLTE2r=4W45t_2I4pbyz87u#=h@Exg-9lkAql^yv&z07vm%AiMGVHyczP(S_R}~nuK%cVvW6<=N1hnALqF&xERKdqX0UAf=Yo%@`E=5;9`k3zs!N}Mjt$-jEg;a>QqZs+boztP0y|y=;IL~c5`s|Ij^-YeBv$5OdOGdcm%?(`K$-mZG$a`JZ`ZsXtK6w%wLroQW$&|V1DN2i2k8MxKr+EXN(U_zZ#@|b`{A^W-p|Q!;D04=ABybRNcN7Tz$nU1^9<G`sGeppd&o_4I+Qp-Py|`KYsk^a?_N3Ml10M0Z`&YQ+F&BV?N(Xp|Ip2zg8{8?;dHNZdFROF6p5iVU~&eJ-Kp$6y8pV>hX}%<)i2Qf&y8KV;%B#$%z8HU?6e2K>L&)QNPk2;jGPTPqG^6w2X)tgVh^*u|fmns{u1Xl1)5=;`x%kzB`<Wx}lM<E&)(eb#Mnqihl+tJX0AyPo-h_A{PU19$lye(G{Wm9kTyb1cXA3Jz>~yP(Z#|EpNEK?wVax#>OLa9Hv?BFr`XzTgwoN{i-pxi~j;o7+dQ#nvxlB@UJoH(0vC3gstx{L@Zk9elSkb%+iA3@XBxSpY?L5&WZIvJXc>>lj)zmtRSW{GaZe#%>^?Un){Wy6VzI=($`Axs1!q41RB#br@XE3>V-QQ7+Q`|%prv@i%XKSOI-r}5G?dqa_IrK>d@Vd?A&^Y;i4iWsi~f7(7fz&r$K#&R+jZAhVXN2+)RgjAlpAzW?bZYR~s=<Y?VJ<{Fz87{AG|}hWNcYNdZw!-%4m)X((d2oT_bp-vO$zvxJ!%3p^e2Td)?87-A(DURYNTXjyM>d}+O2vF$Yp=jur2ElP&fx}V9n@75AchEb12!`lr{>uIN=82G4V^G-sdAuW*=7svf^#l&zIhQ18r&<5K@k2J|yFtpb4mn`}UZOw}S^M+O*QSS~;WRhsLmD||~TCrVIkQFuDW>7`)bfcEMuBu_kJ1sm;9t~2J6!WH<*NSW}#PxMjWaX%on(1c@w$3$K6TLx+7aF)kat9W4h#BAOXAbO8$AL$twZQK-a^{lkSdjIC-nj6ADmm2@!NgM_4W{ItUe?6JM}@r&f=BJ+%tsZjMSyZh?}H{55G;Ms)Su+QIPZpeGol@8%N;M^C#AO)8V4NKf+(MCG+quQiNJ|tkcPd6Rt8i?0M|m`3Ta%M@oL{*ccnQh$N)ImwQPx7OhdG`e+Q#WuTq)<^pUe@33Q&wHzf?=${S6&msA#wIT`fAHkz9;Y2FEKtXVdWP;~k^34+Ozq4Ed_foMU!?mVz;mAR-vfBG{)AN@nHgq?r4k*}Br6wgOy0ik1BMVN-S=iwJlFv<a%AkRPmDQfL`r|?aSEGp9e9JGsQ15YZz0?_EUGaaIsWu4c~Fw)crQ~O9zp&uTE0Mpi!l-il}fqBg|0{xCFQ?drg8rI(kNJWg}U_B#abHX*?-TbR}0<+D5a-*EVg1)ik6<{UFf<pBtk8{A_C8$@Lf`Z7{5=1uy2L>IFk(fq1>1Jwqe5iFScK7^;#8vO5w`yDat18BLI~55GRDj|;rv6XtWoK2agH$MQ;%7FXXtIJu05pFJRGNx#-<0mE*pmBxcLDVzR3i?91qs~&MEqVqN4wQ<kh#1KaU!+PAjkB2&w|csk7cNCI}?reeogeDf~z7N1k9``Q6Vo?)pAJ|&kJ)su*!aGBJYir>R3Dg%)%jptw`(K-hzBi#cvqLTeT6KJX?XiaV%7}D{ZSxfqtPGt!-jJo(=ZFi>?o^F(3_RAz|A<F4tfg&zP<b^50Wk6H;<MGi}>ij|dF;5u|5mZ`96ydBsnP{yDCoAH>LYNTLe&K_Ui1kP`gzps+J2=lc{?2)gz_UoVr2U4wPI1H*PH+dbJeF?AeR%0=D0%;=r=qxZ#=s8vgR)mzAXqNmnO@>EvdP%w3nSO4=Jzkp#G%L+kglfzD{8zmG9AVKKzyXm0s->%3K>o@(%<goLSF97=o9-Q1&!AjR|x)Si?rwB`050%$`|5nWeEGo!QuN{q4ih3?)Y*?Cue7>GrXtgrZt-yRbHTsI~j3iQT1~kChec#q~k8&XDeLJ-*DOarqD|-Omu^j<3H(~W%5Kbz56HGo%9?0}Aq}|T|i`^|%lN~$*t5n@eUVM~u<>980)*m9CzSrM!Cn*~}6#_?!8COUjvai(=MH=~5UaaVIG_BY^Slc2l1>iWMnwF!7$|Tk95!54J<puseWC}bGW9>A2)NnCBWH3~1Hd;syR5w!Fg3MoYDF;bWX#P5{3%U^rj=@JtX-^!;Ls{)!4Rvnn%s>1wCw2;C{6xv<I#q{l>kpMLRE6k>U-1wkPQAr^+LDXe5a6y8Q1@IA!;Om#FV1QdtpMktHqCG>B&Nyj0uq9+ZBw<3ZuLOxVZ|36wl_Z)qbxAAJW0(fkc`rP3mS|;tqpCBJtv4~-X5XUn&xK6DEa7N8+;vp{Yq=f-Ue5XynP!Wp{|1{qrMs?d=ji_Et7Nw$%3ZF1{3p_A)(A2st^p73S682H26Xq4X65y0GPkTa=HUhHT%uUUD<+IUU_9<I$~p-zFUv0>VZWWEZ|K&@*WsBQSe?1HWloLc#r~Vd7;(XZJ`%Ayz1s39EWugll?Jwc7-Rhbw4ji7~1c6o*#YYX6r1NjRgR7kt)z4r|JTvxpntmSQB3k&&Lp+=ljuhi3(${rEIE6R7p7nlGngHzg}MAD&6b>vM&`jw`<l|KoOQ%c-p98p8$VnYT@c@-^#k*j@$`n?@bZ}+vwXgB)%?SrpytP)<W*ZtQur~Oq14kkNa6c0CI9kT`wCg@haU<=FHS_Ft$@yOlfRraY*wOkjy_*R)PIO(PLh6aCg(S#&>}2XD2c4P~oueIYt{HVxFryRdSV_o<K4&7My6uT=$}32Vl+!(F7CU^RU2ksd{9vouWP6@FvKJo8Gxe2P1hIG4=nzEf)HisGWxFM{(P$tyas6XM0-dx=7knH>0;pvvRP{VVx1$lrf(mJFM0rb9pLJHoKcWEE~Y3u;GX)1<KEGbiT>_X;R65Bqq&*-EgFSyD$H2D34%E>q^8mqtsd0OmNZ>`HAI6@<;(~*@8quKtSHuN`^M7v^nX{DjQEZ#d$4>GIDGM^IZN^Q3}?Tj17Q$cWqnkx$h{jC-NUB$idfDD(XlS=?DacPa*xFVK-1tNtZxtfSsx5=k~abCB{a5SV;}HT?+(opE}54={PjU3F}fl^=-iT6_tx^>kh}WU4-3OtA7miiEO<_s5o@&SH&V&MR!7kc>HYT1U-^XN)!hVDIOXqjw87)8wf6HKxkWN1C=O%;$<LG^*A^3*}Tcc$@TC{boYg8(?;d#C&GmD7`v-g$6B6kvX>@Dy?MeB4Z*@a>6=>8{bQK@`-{L|M_)4k&88({qDvo^TpwG!YIc6?o7{Q>BLLf>P)f>GoL7-$69`I3jvG8IZ+>1%c1k!?yE^R1xZw9cKCmVJq2ct(=g^xNqX&Iw>{q<DmJ$)PurI3CAf(q&NNSu~PSKH^<WOs-`<|acolStdN$b~Lg_)8gZRi4~wEa)S>kr&V5I#Sqmvc2PMSi&+D&9^FF1lUlEX7D@c^<u~2n-^aW)MTWnU>1h2?b6-)`uWPNYYF+17m|9@SuC)Hvj~pZ42>T38yB3{TJWn6z;(cH#Y@@E*w*-b)3Fa_7F@1tq;*>kXeX%AaM%pzody7mnX)FjzL-~Xz;3J(M?3v@(n$Whjec(L8yC=dz@DvWf=L7YPz8V$VgSi5><r3WR?5#W3k<<N8BQ7uEWKI3w86v%}loHt=AjslPumK_)MYEgxZ*k>3=6*kw_*GV5Goe6`Ii3ND1$P7okWsV?w)LL;lmT8}LvuO%%+{tjqyl&jCR*D6xSlLB_hL#g!X~piq*CWB~zb8u}pI+(wa+z3@y}As)OH^3G#LY)e`Lx3=*68M^k>B?73DNaZ!7*t$D_4KAV)>y&jWNSfsYe;%Ng;h6!)97y3Kusv3i9`3ckFsANh(2?*~lpZovI?da#FA`Or{QQviCdE*X<2xS0b)Gt(2m)Eyr66>L9072#kdM&7C)+0<I7ojx_gQ9yLbotzB2gu2OZZOV4(%+%nxUG0$?eZPTJ43D0SR+$p6is)DODqA<XJ0+E>WE}1qB3k1O?MJ!r##C5d)%9zd~;NVI0rP=nv+2M#$}!BL=ZH>O=P<u?Uv2c|yCbdZrJmxk7#?q0Hs+?Bf4@PaG)iDihg2Cc^-B;%d<7+o>Hr^TSsaE2!L;p(C<8kEnB)m=>1LQl(L!Z%9c9oHoaCAK2wsp#$T?*1al#T&SN!gE{a`fm&H=+53h-92bjhpR}}v0&#cjl3E42L0p@KwS>VhK!~>e{G&bpE&W=^8z+(i*P?CeaNI@D+{r<LZ)h7*yva6K&W>R31anP9Sppd4bd7oOi3&*Y;QYif%Sy`}OsyPVVmVT#fl6W{uv&vvqTVkLj$B;C(G?vBE`o>}DhQBrj5}md7}*-sLd>cb9QlF*&Wzbr=q+O?L<^leZEz^emp8IF3F{YU4iC{mh}+JdD(4xG%|2)H3Si%4n@DPs6X8sC6xTz2gtvZot2t&ww{{>}p&4saoCCH75fQGz$fyZrpZu!s9V=@UG$i>^q^MdvRoe><#p*9BmV_YANEtzFB2B@;6FI%$&Kd?fjobTdZ=Pqbc%R?4iuchb@FI4^<Dwk@KZL+UdCN8jy5g!Z@FfWjgE<2lc89~%<V)qE5-kRDB`P<7rZWWBn<=aMUId5#`@G3xEtUf=3x%63BC-0zwBN4#U-c&4aaN4Qd;T-j$#RI*9|1wRIsx{GoXIxtn%dX?qGA>0T!$urS-=U<U}8EN>_0&udno$4i(u1Kfi}!KgfJ=QsGu4kUT3qz-+#BGQ2t|89Rj*n5W1HtD$q=4%i?1!)|+vO1#b<iKw1H$;ADcI0jtPM1^i+QAWKk!f7<yq4pSmI=p8~>01UMDS_*X!EvP;?z$=q9&zeo-juhA}kitjdnvYPJM(`oa<!$70_IEZGXNc?T4+&D6`a!Q@kTy6IU#<PteR6B2h>|;!nX=r`Oi^ME&&MaBH3aXi715*3;Q8MBHa%=DU}g&aH&-cU+%IpkX?!1gQ^Rc!)-HuPJah;g4>c@YG<(cn1-!jUUe1cAgnL2rLj)OgP&LL6NILyoC_A-5+=!7cyV2fjzwMTgN@g7f`c1)-i}sqaUCqm3Uw%n<x|yxkVh>J|sx;o9<fG|}d9O;N9fNXMxQp6c!GZuZ1g^hQt#0&#OKG4vSDFD%fP=b3xJpP#Lpw4_-ca8{g>5QhX211S(41BL50hwtX_;kP--!9;Cs-sOiqx;q`uDYiLvrrnX)JrJ2+}pD{@r>Bi_PrgOsoO^%T4yEm~3`W1rv|2xk-0D7CP+DvYE1pue}$VbjbUC4Pe>l=;%&{*loUb)(a3lM_T<k;UqRY8@G4y)WKRRW>LWTbfB|6gBixR=KXb<hHtcL!htW=2O`YBiJul8q}q6&CO7Yn3<Ptkn&$74YVh8=FtPXn2c({Ce!n0A5FwC3!XkbT5B-VtB-qWCm_VC>GunA_algY*CEp2(s6>T~$M=bH`LCf8I$TKRZ!KdCOHtLc)Yxsv1dl^bivac*1{XpLY830q4;g;!PnJPOI3A~FJO+U{r(w0>(Uktaw?1m}=P?Ys1=8Ya0up|{viI4nUf$(3tsf62o5y)4?VV?9DPYfl>R4I^8xFzqo5u#1cr7O|6`2On>7kGo2m3L%+<X$-M)||dCKGc#)qZm3WGm0_ZNydlOdr=04L|TE676eL*q^HzW-G?5Aq)eRYA3x?i5*i4mI-}(s~uB<s#)$b8g^h)*fol|8`Gg2(3W5ipMaKbk(EFGia5;^*c#;A`Kdr|xl^EMa*bAxsc@@!G6eVDLe8>b!1=d0@Mf$+YpxDi?nqiknoip&h6=VCO1@^UWVRhvh1Of@X_>4OQr6*Bq2vKv#A$hB3p>B1@7LPtm~Kbhwld<+WT@qM0<0&YIb90!Nl=5@6{k+lq@u)QU{HPLp0ZI7uuqV+U_^x4Rj`Y=^Ij5k;Uo@2y@BC}<2VcBCk#=>5urG;jDf8KB(mTfs@-AT!+szazo9`>QSIh#NMjXj7czU1e90Qk%uH8Mh{Qpui(q^xkoJJ(1>1qn&Kg}?gF1U}PuzuONs`QJte=I0zWgHpHJ`fp^%hLSwaO#s8$i~Tv0YGxi}aMR7_dCy<7j3<h1+7XV-(CAbuR^q(;%JS3r=HqE0MZr_1~NTfz*-#sPqFUJIl)_rE?Ma%oO8!agHwjngNec-7>9q=}M%=z~zF>>g8an&O?E>hr6Z1iof;t`9bsVHegB>seHfBggHn%Qe^h?w$(}GCfOs{^I%iK?6uQvQ%dFyD0`}^O!Z2@it`i<XuKgy3UT&)Lzno!j4aA#*Dxk;2MLXwGw)hF7v!DU^gT*Y7{<`an79G=Rzg@n*)if)g=AJ|0R;}?S6Sr+$wqepyiDl>8=8pVzML!%1|i$Yh3ejSIXMazu{eWqpkyqwj@%eZVoJke2RqDSJ_TQqG*pb{qVlV5HlO?owg{HBxk%06Cmo_)xxZx&@JLreU%YrpF))6h>b{jk1OQxd5#wV&B<^kcWElaxQyC+BjPR9t)=djL=qfmw3tS$gZ`|y3JWqXG>HZ!huyhN?#V;!~&BX6-*XME)6BZv&r9Q|2BYDAgf|r&X0hGV$=s~5Pj!vZm{gRToqM3P>oG%_78o9^Uzp{M=JTSJ|;o2h9_gFISv?7Bvhm$HsA%=@$IrZVUNIK1*a(1)L8Nd7+bQmI(#|EU(eLoT(lZS)lhyS?`Q&$IxX!ur<#^=mp`eyf^*Jild4n$C@6);T5EF%4+Qr|`#-d99pjChT~il>gLVHJ)X+eua(4<iWY!4$`wn({OuNGsQJeXU6hwD=Q}B1GV_R2f71zTAT<f#gzMAv1O9KwS_^4@ZSZZC6`3i+D1rnMG%7RtW_Ig*Z0LB0nXj3d@nT3A|SzSFWC*rrnre!%f{V8F>#W#RG1*6?7pL!31uT0#Mr-qwF2R_wpZV9@|lsk<6Jh+{JXD13iyVEZziY!wtfQ4hiO1wDuCw#FuCc*U(c+M0H2tFT$YgK{d}7lV<347C05e!@D@xJRa;sIvfj&Pg*x`BjzdH=rD&h+Bq6(>q{Xr_8?hXHo@K^o6E1gqT|cJ^jq8wdY~eNa8pcXjY?>=X2=AljglgruM&X+pxRb=y06$n?6b?Mg3B9vn&9-GCdmi4H&`EPMm;l)vGwt1R6xUzCn-gE$?J=x9h}B@Y3Kz~c8bibsaQ<SM`1XD_@+E{Z%0qW|H}-)J##1?nQ<$Gv9Cl1@dkE+CwpNLqV|QYoXU)-5Nd;t<(5KnI|PlsJ!qyx+?DnP%}h!9ca%K2$`&Ibg=2=vv2PynZDPY>hU%uo088aA1m>(ns`2^k)sc9<e1BJ#^aUOY$9J8%YY;Ga!#Lc8U`sf)_nt9Zr6Ql$`3Dg6LG*!0WzywV<bUWvSQAk+Iy^QGq2_D99yy-qBv}}SNX}E3fyl_`!no#~a{y)~r}lY#5?RI;6;2-#j@F4QPTQ(Q9`E-#2I*q{hM{*8*thS=y$~F#SSJGp)g1M5d$lm^LWW?(XP18TjXrU%?!-qdDMl4T>JV0SkDK-qL0##+vp}k-;{1dm{^Xy%NO<0_&%vIFW6O=wDK?YnVnyWK@7WtL@FP^{!_Q2021Sc}5=qV1a>;iF+TPyl-bUIoomzz0tBmLinTsVgxKzNToZ3Mo_{T!63uK*4wE7;FL?uNoA{@KF=OgoglCc;WCmy@fEFt;iiao#p1uwWWXE6D`rAU^b`zok(7xSg&B>Y~{Voz?L!=gg1_oKIxiQ{J<(NFZc8h3@=HQ4Q@mkZK0?r6;*NS^|otBgEaDOMdOh3TCdg64z3NF4k>mK*H~ryONGpyRLFgfXQR0Oa=0ye+$*nltJeua5xi(NZlpphFy<o}t_@&bu^zWnyu`8iuR2<NKypc5;!9tKnFEILtb|fg;_Y`k-!G%cT~uzsr7yqh{%dsiMq_3TQdqeC7lUt8ygL9Ta#td0!!Re5TYp6dHoy&_LQ7)<cGSD-=ouXzi+TbG|k29E<k|MC==|vc>2{IvwJZxSErXirSmGxsg*ljf-b%B88BV2~59uJI|mjMb0Rpm(WsY**B8d!rZQhN$V?qSWI|^U}{byR=drSb-+ulz+y)`cnO9w&<mxvOvH472+@{<b{SL|B?Q-WlKk<zIHL}u)e!u=Mgq+;_fP&bgHBCcE~~}KeV7g{b=GsXvZYpjqSdHn0mzl(s)6?|N6prK!TE)aCFdzE#TipYGOgDP{qrZk_!NWeq`T>7OIlMfnap_!U%C?`87ZDa0Ex#OJoq&lDePp%X$$y-zzE0v-MHHf>4UKq_25O3O;x0(*gBfFVlkgAQ9_MKZS4;;A0;-*2MzHh+Tg;NWH0F)$Ev2>;7%>*#tU)>2+gP0PU{Kpf@WlC>h&i%PJ!~!IAZiw)o-`6JM{ce=ZqgPa>~`i`%GKO_B;=sKYwC>;$+zAj!Kp>>3Ig3J?y=?7guLttf*P#{B3yp?k-^3K}Pk3OepZIC0Yq{7@_d2bW{NqV<KEc9+VC=?-}W8drSp+?>NKpY*-_Gn|s3zK_~gd0Ad+<Ej`H4%2a(OXnhpJqEKzx@%NvXg(<*!g;^`OTn`HD8i|y3`Wbo&mMnq&G`8f_uD#fVdBc(|{2p9!Vf+9`jP})qcO3NN&v?T+uk~8x1}!fyXx^O{Z1b{h%XW+8B*;3KY%GB9ix=d*1bh6a-RUF=$M`D6){`LDRMF<n)>_Wi_C^T+isqtDrkfvA&Wqwv-_-C!Rgl~!dE#x9XHU6{v1*Re0Qwl`p?9Kqa~Wt@2|aG}O;SxuOc-w)Ip5ei<QIw;s*h7fU?~^Ff&C|j#tl#{^}HzW7MJ#2xvis1$t-Y*NGu|F)jOtjX3DnHkZF{fZg|v1Iu#qvfEg)G!A5gK`OPneKA-UkQ?5|2$q)wdQ#g>UFW$sv5G@AuZl#TO=@xKl4foe4^2Zf6U*Lq+fG%tb2Nx+~(B>L8<?2^YLHCc+dfoCk#s8&Ry~xxFG`_@o1y75E7s0!Z@LcX?1X@{B=3qJjU`PX!^|g8@ye)4la^dcYX2(D{d*i5$NmGoWvm?{sGXn80MQtC81zN3EC;jM5Vt+=j#E2P<abCdx0>n9EC>H*SaO^@VrRt_H&zbF~?}6c33+amXAQ);DuAFmQKNkmZ0(t=W5;5Yek4;2o<cV$+<p1BkiC9!9V9X)PaaPnMmOxvOeGa!3+LtpEbyglp7W|mnv2EWOPDAzmE;L~NnS1kbpZ~+`5UPl=6j|KMdtl04l+3#5SJV_}7lzcNKR6x?r!aDKU`@$RW;%f9dBKtWj2=|r9F2ZU(v-_QF3S0&SCjGqV<utL4h_r&l1{#ZqdK3vFs4@%29@gaiH8i*oCpa?@vuVmfJdgj64m<3sOt;Q;KHgpQ}GhvT_nTUc}^a84tajNEV4c*8br>Q+Op`4EkP)iUZY#pu3wrL&=VF3It-Pjxfh<O&Nz}@cyskf2M<L(Is1cXKDTUnh8}-xI}{U0scM^^F~`mYX7%y@W-&ycc_z?cCVn}_(6*0A4tID->DDgJBFL#A{ME{iFS6YGpzzIh`VAO24*(q4#l|qhr<y<R50_7krSts31E9c;bTNZXfsJ#9yYXGC)&bSEft);_c0DA37cmTB47>pb(h-9sphxZ%B3W*ijkCqg)80|jXv$(5O63`nA2u4vgs+1t^p}fZ1eMr5UqC5`7dOn6O^=5nN)CY%khqk$_At<TH6H#snhj3x=B0a94tyBc#A5_z-9+X;K=l`o<Cy{T45&C4>qJR1+Eyomit4CGXwE28bv2@nmMZe2HHSfSWdU?*5z7cwxZGDErjXP@tH^QO#T=izNToU(@KqdvSob4az5_p~fLBf3N>_SOXPa549PwM&#3fTNhZdYAJ{w1@rXoB$QR#Vdl68x<%LD>UImGYut$9-O6JrwlHi%lGw}Qcx&byacmMd<I4VYg{x(LYvnPlP!Uc~a_n{xS|f5TiKTZ!p#Ho6V2A2@xN2L_C4|7SdzqqefJitTAI8v|J(CK0ttZD|#34PiSJT4AM=1|L`u(Fdqq3_9U9`cX8+Hnh<+C~{2%E74{gxNFHM;hz2x0(!4#0*U1w$ftY}bqWt`2U<Ox?4J{&DFo3{py$whCNFpiv7vBLUUGk<=Y{z~xW-df$G(LUJ~a+5kB69-y8oiflIZzr0K*TMFX410^)vP#<X~n*s=sT{jAYr?6__43Hycwon?-vuoO}A};2%o%hcYRD6)YkLamf!4RXidq<8SGsXPDSihE`0>7^8-6nIR)3vE$J4U?lsU0*Vk6IZ4Y;wm{f;kJT$6+tkcbH>JXk(g$!`ipEJN|K1!fCfTF{=+uss8i{Yd)`d8LdSMDeD~KSz6S#MASN&LO-C2d}Tzx-4?TrqLr}CHh8Q=y-`l^ftEx}><)YdA?U4VSrx?_=4|00mAL>^ia`vUZ#qQI4ngj}kE-`#qhXTgUzE4S3&2ouLile&Slp5J&Z-Ga&hnU&(>(BM!fq0t{!5geA{pBrFQ|6G34X&E(Q#<1#9s(yL1*Zc9zlr}ULh0P7m8=-DOVqGE~vj%_iEA`IqOGTNizkD!^y>YwvUW-G})4X@bS5B1>gHY($p4m6R+a<LM5Yr2EfFNpVp|p{52WoSm`yz6vI8pA<HuMPKwPz2C-PJNbInAxRlp#zyN`+SEaY9-F3lLb9<Rd+@LxYGH;jeLu%}d)kmPC5G1Q4;D4<j0VUEu953rW@B$BS${kZ_u5+9r||Fk(aO2J5*p-u3C?5USV4<(uf+F~x{bxU`%SUQA2c%sX{GRYWI5Rsj;-IkuyE!*k>rE@_ew?rtt@&->ANsSZo~Otw-a&smsfEwB}!!eooPxDg9!s315u)--^@A+!9Uh6McaoNzpj!SI?ZENm0&VZCqWTo1&pt{Y%*BaH{ustTNK>}@uEIv0B*`H1@QJe_P#d7;M3?YK&m(@|qc=2|-iFDngrBW)hvM`1gGpc|v4!b;UWH_3Tr=1r$q`!=KV_$7Jgc-Mj9rQ$P5kABX(kz#1k#<JgEPa?zkP7@WKprvLDx*;Q@>_AyMsj2cpX8ZJHL8dKB=ivfZa8TPbcDnjH2j}N!$Cf)V7#gKj1w2*01)E6Jxx?jsbQZR{YW)OqSYn*M0-E%eVqP^Req6*qx;Ae7hAEO_nNbXDe~PG-`@;kjmP%*ZC6H`n`fPpL4b9mfO!5BV&OlNmPC1RjM<(S=?8O#o2g0G&Y!=<>C4Y+M4szYtQ5$tsWp43}mR9r>)%fc_;3;DPr1;Lqz*@m&tv+F}9cIy>Z!pPl;RpXq4v_z^qZTrGaUvb|QYOM8`2Y?TZN+)`)s3Nq!`kU=CU8J!<*ZuWGE;Lv&L<nfou$ii>->oKQyr`Q3qb@^2zI)|S!+X5A*f`L7A)Jmkc!G2y;nRud2HEe9t#Rrbz}@}a8FAeVXxMZ<es4;&~0to)I$YAjI%&I_q({(ZKuQdZ+W!Y)S1FWFJ3k1bcD+uCL4PqZ~mb-WxN>ywiOh!m4*|;7ot_ftQVF>(NPw@#178W+Rp<Mt4JsGwsUas_8&f5(pB$0A-hzTHGJHa{n(#N%s}h-nNR@1e*4Rb;4}XKlji*|(5nL`4vV<QcuQ?XQJL7Rb+6bilj)X2VZfLp_Gy(+Y<zHlE~r7(1n!wzQ8y}u`sIO~4KdXU)=^+R%h%b6unnMuXBgY}D(ZRYjU&za90NH2M|Ew4IKyPR?K&1bn#N-WzJQdhdPROBAfdQ>c6IIe;v6PzBgpD5!waIN32o3Ap(S`gGjQg^1x9&(=}38Uv-A!OO<M@X`;q7O>N~qI$09)m=XMYfA?!mtHT_>j>9Ru(X3!t1L2j^`b8ch0qrX?uY>?}djX?+}DR~P?T?44Ill3rceagtU_(|9wmxU5M<1XQS^|_uqt=GK!oyI12<9;p!ri|8e+~IYyNy74h^uUDRO~H~&SVO~gn57U&4y!`iNiIE-bbJgA>Ukq0y<KlTe%~f?5#vOr9HCiqX{wjU2HH2{y+Vn$$Z0E|$l+8BdYAh`$H#aVhPTTM2uQifh<uO>Ac}(Y`wsmoyl+IFtpE_WiplPyJw&RP%#6%}JC`YY7~U{s&GM-zvep&}+y|vHHY>nfJT>kAq*{=oWf$P@RtG6*SYsg$LZ4({PDLz>WkUo)MP4qP7}1R+1c}0-1;ZskuNMP{;>NgjVBfpzlwz7QM4}4d^4S_x1C8|R5M{-TkXUG(VtIc~A$j<n0X@BW_1BuVBs`2-m<}(y3P|CE(ilZ6Y9^SyQ9G4Rp~meWbX;}~;y7q<hkc)Wv7J|tq&${_sq9Zgb;R4M0U?+wBnhmBM84J)eU32bnIn`y$K68@>+uKx+5srDzK)fNXZ*%&qs=|vKWMSk-Aq7?_JK{{H7beFpdhq<7N$h9-ZEYX0+rx2bM2b_@9lf-`3vGKTo_rg>Rtjf=#_Gvfb%<B1H%Na2HqK=cof#@4l%D@>oTjT^T2W>$Eu;7($pY|JzG*E7$6Ayctm2&!s`;lllL3SXcOU7s0ZBW08T7kQhJpLoz8_lfqq<9=;%|Y%VOb5MMp1MhS5Xn3)MM%i{<)QiM*Q`gd$w}W<~Zvu9fp2)QN(#eI9u<6*XuEJm!V+F6!VG0#9SB<)}Js(Y!_z3tK)2R%N5p?tB86WwrSqKu5Bd{KFpTC&|6{#8%d7v@`tiGwH>T-WqS%OBWuLtNs-k*#w&$hRZ|-MOzao8gJoVDEY$!CE+dsV>Y9f0M}WBzYV=;-^b#Vb|*=i7E#0jaYBzgo#5Zo&TIH#4^4P%=u~^FN3H<dRCI4{+S9i-Ym*{a<`|yUgTe3;egM#Wq$Q=`*&Ya;C#eG#E~`#TOJib#^^8YuBcS#{{GuBEwK7QVG5a$eN&f{x%ZCOcc)^zJs7;xKOd6h6{7PP#ZZLsf=PPaE6Xw`(<$SMa-a(J^oW1GbHCLAxW?^pxN!M!%@%c=x8Sy3W@~coq{13Q_y(U<<6C45TFZUKXc6s)v+jNdeKb@eAdh2dG6+1#aXQlN(RZd38DghJcTHy?Y_jLM_YwS}<dga^?)tXxp@bEOcxn^!|j|pw{acoCeH6^Oj3-cG(E_`=c)<A7`+|q;d@yZRlQsP5CQ2Rtum?{Bxx%4j4HLMthd;FEJ)lGT<C#sdf*f^1HH0V7f%pQbC_ze?(b7KNI6%+S0KZ|+FP>(0I=FBWZsib}m)f6g#Pf3nN^?>haQ`$<HVNNx8Gs{OTRI6<@nf#H#N`xN-z)A{31RTvWTP=fr`rQ!~ogbcXY=Zj~o>iucE{;>3Czb}dh}awE+nYBY$2>g-GtT)t4AxBsQw<t}+x@vvbL~xh;vV*_z+>BCfis{*vi2dM5EMQ|h=B!ilIp2nld~gzlmN5d!^6^^dCE9u7Nyl<^bn|~TY|P{V-S3xqGGU#TOnovP?nMEZMI!!GAyRTipso{9jUOc%@izI`b=x1f1=(toW#pLOQV+aa))pDZQDAJ>QW^FYu5mH@M01wJ#o@d82>MvrVYst=F1;P1YOOQR}=fxg+bVGVjW^s%y?lSD_?Z{x*}Q#)mjMkV$qyR>a;l`Gla0~L2gP44s)ref0nx}_-2Pr7077BzfsUuVtgTmr}`o6C-yZk`SPEVd}+VV2wuYHvM%V$b(886VF=i>J5AW@gL|r=V;9WH*FFD29kTon4xI)^Oc1r5ziW_iO(hNTIpX;6xvgnl_+|1P{>~gu*MG&{b8O|z<1hdd6I0|4JY=k-Zaq)Dh{8O(A8Az<A=m=;KUR4r-lJ~&nn_NZ%RCfz0Nqk+^D^_uWx-_<YVmjO*8?Qas*p+&rATp>2Z@=lo&|=^;ONk;B-wrjVsT{y`D^%5qz#|u&;oggu{Vw^L2&F2yXL*kEt>JmOz`)<8`Ni{p;?zGQdej>QG%ty=gfKy?d5{d%N*JDyz&yyznTm_ePJ%Hi$<FVSS()tgMPB4M^B;v*m^(wUI@3%c=Y{uF9y;SYWJ|h@^=d1=37@%yvkWd|2JkHkkrLqf$oKnKg*x0*tDz+>97=%{r5%-o>Gs;{AqC__}Q}T*cEV(1~May<ra}r@17g=FqH{2(>tvdW0BB)u@pvZDfwSoP{)^0a*sQM94M+#CGpV%%nvp!Ycwd%c-O6DE3ucc{mzILo%4`ZorU$qf#rzyN2BQ)w>Y9DF+}rb$p9>9v<}lz<)aYq&b0Ke>vi<k7%}+rV3UB10k$Af6Zc9XQ27^HS2ol15bE4G*@3uAi~r~+U<lkt`=2xzOK&h}$CrD-*~Jh5<MXy9_@V_Dd{oqR^O<FN1OO7}0&Lp(DFM5DW&TujrqHyYH_X256xk=GLVz#$wiOi#50wVH9()`)V2I`U9%IQ#k098cT^fiZ&xI&W#(p<~+fedNUfk_kW*TC-Vl*y01DmC2eDoERv+{ao>ewn65yyoYOkg46gd5t&Fiw{VrmBA!4^ab4<%l6SN7c152*wBGnPb1LM4^wiyi|DL`mut3b<T)D1uT<7+1^1yA3_Obk*^of^SqC6bn2b?kRuAG(P?#^ktso-;9Fp_kL1LjN1Z61-VV|{rW%6hqc2})M&RDb%Cp~heCSBEc!@|Z^ymssYe1Y{X`o-!&<Zn!;m?xz0B|{jSoV)KxMUZVFfD$G4jT_e1Y4F1)uZsDfv>PsPdS{c{8&#kB?Cl^#jJP2P3#PRros&iaU;J#oz>pe>Cj@H985UoJC-M!n-&bZHpGWf(KChu+RXw<WdgR2nF}kafkw@_WJKTdfL55@=S?;Ba7dR_By|pzlSR@+Hw@q%=0F6|fz|44l$^vCE+nW`qt@qO6je`BnuMgB0pWD&7Pi3e1{ZUNk#2g1(ft_kjE$Rp5ZvC~F?TOH>{nRZf)+c29I1)6fBhn0+yDq8Vb%{wJ7Cyq2v=;Md}R2rc`DP4NpPqzE%Fw(i<~Zs471>?r`$%}Gu#m=z7l8jSaQlmjGnH{q(w>)I{>%0xkhf-v;X(YC>`Tr-=^X<2;lmJFp>rCo;gL~v6lCj#2oOcz-sw?UO>~C5~Sh=Nf_0yT!*9IchHJ$zM>5z{Eg3%LIeD5UB2#IW2S-ZUT=0b&z#t&CiX=MFR1X(dIr}ZFsqAm36!%tUD@2e4VJyV!^35;%mw$SO^WYc^V}-AJQxB_Xp-9?HA=QgALi5Mg%z$5h*%fn!E8Rk48tDrN;=`mb-naVs1?R?N<jCquxHXlpFMedfIPvNjY*F}gpoPZW;10Bf^w;a_g{domdGTzXLGj|-3P9EI&=`QH*S{SAe3#WOjBb+R0Y7|+v!CBvu(+ghUSDj@tER}O85Q4pBPK^4cBjFs*K?5$@@nBe9hyI{LSb?$X&ZW#DBw7wKjO9;7ELm`_xz){Vh1hy`a{JTn>|IxT2C3nxC@@j64K(4{f#9@QY%Vgu2yIAuSbm)lbGsgxgs>?7>Y8s9@z_&HX59pBI|-HI66+bgpX5MHHLms$bH8{xpq?*984V3AX;2IaqUi>77OLL2?~nz$sXhj)Dp!)Z&@Jpn(ycY<Ln3eCjmuP*UQjRpN-wvG^c$RgSy<4{^qBX(H+7_$Cge1yB@Tv9)LPQU}}Pgn@uR%~b_!d7<t0)skXU@ugvY#uf>m>aFk>pv8!C53usD%u1c|Ed?a`mBI_pHu{mJvr|u`NrU?WSlCYSS>yi&FXY3R${43)W8yN&k;E7(L`KcD3(HZh1mt|ML&6bIG&nzLB6JuVhQ@N^!?e-+@kp@-wa8f=Tb6RcZN&_S2P&he;E-N8>`O!cTIy4o^)0bB6%QozYkKi*ey?`cXewJSG;mpz@=1_?m5Tlmo?21hL=c~CC;{-OFNadolbyWuK!sz!bD@CwO4YMyXZbE)UHlN6oQO<*^4FmNCay-}t|q@~XrsYa1p{GO7w(tR<vNZACkz)NgO9V>?|u$_A5V33lGnbqE<=wA3c0r>A~iu63g&a<DS3dAIuI&JCUteXGgq|Xvmj^(!H@G-r|;xSvH@9BA=Z5Nx7$1l3&1;iV0deF{^|2z`j@^=>9{X%gNeSnLaM5mAbz%B5vpORkd|Nr1UiX-_HF0NGUvS}&2Yg7II0HIzXghCLM1Li`mOl2k=^I@`Z@El8SC=v7Nwn1;@TKGWo)c>U(+M>y5u^=XSD_q@@|S=zrU#Pz;W@YmP6;lCgmt##VOoQ`tfQkC=A7aqmy6v1s-l;SZ#--Hw92qfUIes`)pn^bz2L^<+XSMf+U?NY>sQJC~(>afRkZ}q6kJsEC@;1U|q}=e9b1*c?&aVqTnfqp_lP7eA$knyZ=VdfmBpNrO1$Re+>E*&0&+O;E<=oB%{D;jhsaG)_X^SC>IpOHkAc50qhi9K>&`{%I8|%&;6u`NR-BcDU3rrDBvO=PM<fjhO6t8O^9US1Z(I6YX_!`=*;<q(8LFJlDA#^moH2w#q!s6{3&x={`H`^aW#>xt+CDZRQ&@2IZBd0O@pZRK3v$_t7+THB}x-235z^(8bN>z>C|W25^9^5Q_TTfMO^ajm)AcDv_m9Q(kH*@puIX4l5JC=E)qzH{H*Nr8W56WEpia#;hL<Z7aB~Y=urA~!=~(Zb`mGLZgz@2c_gzFNT>%B7<`Wx73p|{{j3s-;-eG)eE*3RiBbEfH%D7+-%8x!q>JZGY6dB7K->-b_^;>~GRkRrRe%zi&NJ9eoiz}`YPK~K7<bM-b7QXOOy%*W9`k|n*2#Tu=m+q@{igy57D9X0Hf6P-_%s|#gQf^Ex*v;f?)C$~nHT@`k>*J?kn-*XEoZLw14KBiVdbv>8{htNR&yqbSPmv%w`bcezS5v<3+d}@2?f7FErbTlgwhZZ_;!Y@<ka|L%SDTW5)PxlmHipR_XC*~O@r$G0KGu7K@l(914<V<0AK_BgT6tn?izZS6(=UAPbIzohz<Xhq!OWHdzjRPHN297QxDzp7B^_<y^E~K;9itf2x#|n3DGDYKYVOlI22JqW_@CPk^0XyCAR(YGsF{Xm6}H6*-d*aX~eTD1J>i<)=SM`0E=U4y!58kr`syEVA9T-z>9-^0}eJ?Evc}`F@-h5ziA1o<~$y9jb5cKD+0t@1Zr3PJ3l~2;<N$7u*27J>)0V3!=5MfAFb#K{WsVj;#<<Q>+2Z`Pvv387&0B=4d(<Yi|p>+nbKR*rh+OxGK_J69JK?F1I+_hIt{BvKg?Wo99ytCv{GU|>`AN!3v-5d5ym67Je0xpxVw`pbj!fNfPi@n#mxR0VMk0?$6yR19^cvs{RF2F>`K1=%cqcsUKvh_<PoZL-sD8s+yxra5(X65VzI2~8w5n<YEbUGw{+(zzbEBQ?aqXP;#J<)6N?1wZ=XbYH<E_bGroNPC>IEK$!tatsy<zQYan>tOJfe&Bb|T~_$O%1I^sMFT*dQnVLYyspd(khF5OM<JwiH3lew@Ul$5~}V^&)i!|>|wT?Zs0Yug;Zn7>d(-FB>%Njt5iPK1yDq;)-}Tj3u}NW>;oi9?UTpLqAf_fcXHkzi1HXvcAQO%r^F;;?C8;EjVuUx&W+IbSZ#@<=R3MJxenkt@+ogh6gc8p6=lI#fjf+{<Meeq}O&pK%<D`yNGes!=q>2rcnOqb(5ZPAHS5P0(84I?llYgNH-Bl>j)rxfg*I;e=yckRl!!b0(9SDyE9n5)$nZZQY1zJ-AvAKTZ1a{Pb8@I9!$z4JkLKa8R`Mmo!}I6_NtRO_Ryx7kjcWFmFN)&F?k%Vyv&@L{0?3zZZ%o6=*s`o8(U^=~L%m!D%;v1rNXK(7n;6cr{K0Sa~lZg8YkVi>*!gD2c$A7b4;va?3tD-=pZjsib?qd77FX+<cvNFN3N_Y(cRDW)OhB+!O6IPn$kixZKl~aJn&Ml?ue9O4?woTFks88Pl}jI9PZjqzI}!f*k%9JO*0RUbSo1bTw7;qiUxjF)=hu`FG=PI84N}5I`xQ-~bqoR{neW@ZTFuUERJKiTr&3iSQH3D1kLn=ZDYsz4{mkf>$}+d@kSGhZ0h!(gJxHADvGfK3O4+?_veILlhvKvVXqV;2<%G2q8tFU*A4wOBHHutPqJ*uNKnz6xLZeLPs&`X>`_^Yz2?zf7<EZjP9tvJJB(;^h@BIFw)x7$efHR;3>Il!}pd$l)wb6M@|K=pf5uL`bHSDLaL<334urm!h4Jmh^$dYc)A&Dduy`7XkirrLk5S8!U>^M*^oe`^D#`wM=VFD03W^6f7*{fr?jps$Ljvoy+<Nc;#NZU4_;oWw9?ra+5_Y~L=Q8%=2Te5%9zLsp+2E?Dxt7K>9flBmDZ16t4pUJ-9J+K)TjGDe+3jlManrVjLwdAI{X-;ODLtwS-Wy2M(of*%6CNaV|>UZi<B*x)FWVcn5F_!XkQIwqe2d78B+V(@m|&ll|&=~5AA!~@t<NDql1>ZL-9a&jjh?W#nvyKoD)u4-Mh8%QSKAEH^&72<Tco#Ym&vfV>8C-=6m?>wsq6s=n#ICHO43(_{x1@;gpWj=W3>6GF0vp00RaJKoX$a4O}x`iDm2ExEFynqk*IV5QXVJPUi>|zyMX_N*cdE!lt%1K&k(>(rG8s7n~^T1Rn$AzF=T*CvPDkAx2yQD!i3Y2%M3^7$pc2Ap!DULK~}7_@b<DK6jj9$u&t5Ol5laF;<`UIcVXNU#s&e>2nX28WC^<1cRUMw$k|)&idToCWvs8ON;FJ?_tmSHA3k9u_2tc=cV9$Qo4fxulbDf9|8hMKyWB9fMfyIA)W5jKCRLLYlUBZHW{U*GP;x`M4p82e7cVG<$C;Uoz$^QS7Y@k<%DiAD=lSa3(>rxRyHI;B#cznW{8haKIq;2s+9311-8a2DxS4HEBL|a56r!+fP}K`Pqwmc$J!62LVQ%#Isf6y_^hjpPEIQm+`!=gN5`&Bu^3DHTr^)q(e@`@5{kCcL1~(>eX8h$1g7v}J@Y+ad_YSTe7?5`5-Nf6FT|WKA(7f~GWL@ngnpM(?Wy%(u=?&kKgFDyr2AAm_1qtd(ZSSDQ`0)<+X$mKDl6;gjB1S*!e;4g44GQ{rb}tsHYEkc^O4o~m3m9}n4n-SjPl_p!1*KvOK7`#ARt(THDVPMyzN`rw!#MMV_DE)zf6<#)aT4Tw+}|f@xS3@?_QkpoNQ%;S_mD4i2kTgt5ECHy!Z^_)%aB2t#@>Pc=+&uh){^b>Mxx)khfMsBQW9+e)X}3wTDP6tuRXYF+Q!ZA$<=$I%*x85jsUg;0*qzMkbXpCfI0W-5?;if`qe1ATI$TNvKrXDLwwQ6G9^GSRbVugLefC3=ome;j+GIqeIzmCGBdddxY<i_D={aY!%8{r-UpkZAqcz7eQFb&)<{}1XSQBmPVj(N~beUE2lH+lX|o{RD!7Je@*4W?;T--==iNG&xDbP2n*ju%92_M<@{!d=&(Bf|L^%wGz+~kkHg0FMVt_~(M=c^8l$%9%WxaPBH}LwBV`t(g&4=7^5v6Qg{NTO&T1oUxVZPaE%?X{tOc0mbnVT?GMPAeQVXh35p&dyn)361;c%@?>#LPI_k#*QA&YO3Yer|6vRw2?+n*y89*%Rdb@cHHrkie(k)z>me1tO5BQS!*AUT_Q8HO=rGSIb*Y+YkmP6{zJj_xs?)%fTNx!pUYBXUy3t8U<!YkVGLy(k$Wo^C~V!}a7~5zYy{RTnkXD@_$4#2_DTPo3ubQQmt`-paxv13j0xth*JPW-<1jwg<zaC$Je$?J`kQtIfhqQv>BV-tBaDUFsrc?!Kc?1raeghvQ+x;aKPwUxa$X?ikzWO!}|uv}6zfZ!A9D&~h9nx=5W}%%`LB-RwA7a1wB?b0;=vJCG|O5+f60ZGtO!rBK0Ihu`MxE@%cMD%AUdjg}uVD$RxS8^vcB4GRHm;5agsiKR$aBQ#lGb43>ow)La$S?DKxuyA8b1n=&0Gxu}L&@Enu2aSh1;m+#Q<VSum@Ct}8X%a9GYdoB4bD{dE+I4U=8jY4{SZqEYmS#&=s($ZJMKuv$=@%FMY^;rjMMVP}Tm_uYbfz_XUX3jB%E-7#`QTT~&fF?<Y1JD0z@5-ztdWMIDf(5_qghPT4|Z5U7)Lp9xP?ViD)%C=$Vdn#2MZNuVNckj)S>nJTuSKS>1cppP`34%amlzmey0*)ky#FAe{QuGxkkB-QM!TBGB>i|b#W7u16Wm6)ll=miM{6eiMi(S>3Ng$Rr{*qXY88x&tN-{d0<<>sefu-{b9KdRDT%^!Us*&;L|h+*L{GQOa^8&tQubS+RK0z<K}jGSRRMI^TC=;+{D4=Hl|_@l?+dwpY<?&riJo}P%eiy@O3P1!}Z%H77Y>-uO%E44FSVo*5vy#k&#-WXqtzw24jQKEg`M*$7JE1yUWn|w+2-gIatG1yBLXf@5IG~0?ARC)>x_#VA{b<-`vFi28{Ktl*dGC+QdVda8wK*C&AjZ@z)0n_eu>77x(VHZ{7Z-8$NAsjfM_q9Bn^<F}U|&p~40h43DTnHPw=KDy^BNi6?2XcQ%RN8jT}qWpHldw`R6r2=ao?DQDr}Zct5ibq};w<Pf)and8X|xHyV#LDun(Ayrj<F5~j#mq}30)3CGNM^>qjs8vazr*)Z_rpX;?(0~UpfSroQ>Aqhr_;<~{x2mf4$7|X(6@DH)=x$WC!K2FZ1>erVyA=W?c+(}FK%}Aom-n0ocdb9nK-`)nqwb|!^}JU~>Y#S8&=LTElZ(uP0|veBf`kMHfh%EX2?(a4n<A(+QczHoL|ODZx1IIH2)|*R)H&_%w(cC613rSsSlu5&bclb|&e_8#ACdrHLK*3ED@;S)A7b69q^|G*cT!p7^R;UCy&J#o#euw-B@{u9^Ds)_toMpyRaH@p*H`<|*L75QA8)O@CF<;Is(YU2|N2k!=h4P2?}HxOnw$D`ay_o-iq?*X@BQoY^Rw1DTQh#1!<T0^`u7sGsFG-!XYDtv_2Tr1YHCuH>%3dN1SSi&9UMZEbjzXKNZ|wLIvzqx4{V&D6ciNF1%K@K)Y)iUik2?Ld-k?-F&*@t1CsP;Ur;F0A5wJa!eMvLG~(%^<v35J!(zN{GmN)8iQTm%RVelJQ}j*MvGLRmY1SPa9QnMT)%u`6Vthz!t=}u}Q8w`(2?vMjvLq_U1Jm@wb2-BJyl2ZHio#I%VNaxCr-9Z^ThQ8JgWfE7v_Hw2@X@!VbbT4Xg1g|h`vcPYcdK_bEHUHDGFrx*6%`frsi=5HJ?+t_t;-t0p)a>(>dA7a*RMC0mK@KumucwUoo8<36BALxgC{Bv(L@A9dB5wKei_FaBLbsoOw)$a8jz%_wWiHAt^2M{^CNCEMhi4+!ca_c#A5sqXJkZJG%S|8VcA$57K_FC1zk2&cSTXm4WhyRys_kl-gLv2I!NJQ>S41SV9A<N8m3W{^RA#S?s`sZH2(2ePo#|*JBk-H21|F&;a1nd=!?+~SCzxMn#<&3;k@&FZEC!?9mlkN&JH#fi}MT&dOhnp1f4UDC3LNM0jJ;eOFcOJ?O=u;o$B#9^pW$bL-{?2kev&1cMiHzv|c~@kFG^dtI&zjQHXy&=)HCSSNF_W%4l9EL6tPJjt6;x#<fF-9M0uOAAHcmZ9UZM^!cESUQTz>Q<`#NY5HwF)3I40>9jGk?B|ZzYOy|^))m7<SR0PRcJ&jhKlBH)%uXjd8DnJMS+{#U)h9YQYwU*<Vp$<>6gKFAsd07EpRdMn9|z{$kT&K+p<HJ=e~%chTi0@TvMoBB6oS4YWYC3qN_M#p4Ig4h<*+!s9=s}AgG2chp>!u*ztJN{gQLL}GA{kry)s@%5_^xN^)BpD(ME&g0!mcvki?QiOg|qojud&|d6wQTE}r{cBaWVQ=8RcB6z^4sFdSXPJ)`I*$J4~tb2F@(YU?&tlnFC2v&AN4n0_df)|e}s61~lZqfk;eMO}(RQ54m>V$d*5_wZ)YR16jd!LDUfbnqT5ME6qiJB#+Jr{TLAU);S_1#`e~xS1VVWj*uZ;dz%?tY(Ym*P$qiaxl8zp^1VUv8Sl?clkNnfF7eT03aTciR9sUI2_FrJ(E6^fryhzP=)95Qb49+LI!3mF~|TT0wOR10D=Hu(kOA<k#d(Lpp~26^~Ye<RL4n?OSxjEP>NW8MC%-tNA30i%#s71j5hB>t8qZGqbM%vHhOJxksfjr4*GPWc-5dJQK3mMdD5gf^^8GozMzGa`sdW?sFeqq7L~--!bue(Dw+UK_eIGnq|&!(!EKvD-+BdVY)uo9%LOL3pA~R9PP%Pa@#R5P#87#5O&E&>rEe=^vdHjA)$j(&)gGq-2h2TlFEQys9deL&_tkcqz)ObOCX7wc`KSL&{xn2v$*?XGoICc1Vyin8Tj0;KK@7GZ08uVgJ)S?{l;UJM7uqo}yAKpd8WNc^u|_pB{6i*)B>8raeZu*iIY2ux<y1m43%z+mib#G!xw95!g2fnWx>VG!upcjeFFR1eKn)T^$|-PKPgtGR2|X4{mAznpA(%mDKsNndemjy3h*@mU>RB3%pwR0QXhs>}YtHVncTGIgXiDB?+w(GQdsv_e+IZcHuQRbRJOtH(N8fOuNhE$jp;D#jDe!G$cymwV6|9U!hiitx-r4F%FZi+H!Qe7qVAarWI+sAf<Ycg#fy5|kWzRU2n4u>H`9w8oo=_e0W?G?L;vB}~XTjX5(}6*oif$A4u#GzQc0Y<cFkSM`A_>$%ez_MUIkC~x(>X{1OBl)fX8jf3F;XPVUa{!Hqa;iwt_c$A$zotQ2-OduP$hI5!u*X~dC268mj<aRVe5>Fpu29(u?-c^N|^%JR8_S@V+DjgQTqTl3#zCR=u#2yYG)#j0DA)l#xMk86EP+WP9yg7%(nkQ#aV2s8<d^1;~z|H=twvI8K@9I`F&YyJqGPQ(>%y&mC<v?TEO=F$`#he?TK(T5mp<ffGCXUnGpTJx)g@pSlml($BZk=n1j29L8!lysdS|+F4-J(80Ou+@%9%%TDm>4D2Q}7UM&c&ekF@uIK6ekmyw}(iaJX|irnKk)_6$YSdniYn*u?AZ6H#KOLEYHzlBwUd&LDXya&XqtjX|rY0s`^6}kry=TVN?bOC|ypJ@P0;{l343P1&zKWeaGpl}3rW{qM9N3Kwm;7Sc@VIuh^-h$_<*YCFi($f_e76JpUPdT`jE$GB~L1sJjGL&so24qHfga{^tHQ*=0D~PO7W@Sp{Q$jd-UDjlNs~6N(p>bEtR4j3IT+9To^-Hr5>A1k)V*#bjTB4BGjm>ncb~;CQC0HSDO|sfe4S?k1On#{2Mm-t0%Gn{x+$j)<a_V=K-{=cIn_@0Sj80ZZLRhdCYI)!Z00h_Iv}e<TBA6G8x!Q!%Zu<LjxB8NS*=e{>9gES_sUea!W}`2ws49lg!qUR*7lg?cxBZ(hr+<*Z?sRt`;>PV!Ey#6b`5eMvkAe+eiE2j^6Sv=!{LvvBXIobhXf6fkKtP3nA?(b@Q%cR~EmW+ZyUUeC90n{pHte)3=X>~QPcPlOuTFXtAy^A2ENw@bJ&WF(Gy3n>dX3886?T*2fY1mc_R@SWf$5X9gL`nbIme_GF0h(j@5>nZqd^^%Nkv<>-iuSik9i7UR~dQ9z0<S?0y9=Sv`wAJu)1EHX3_v{N_-{YWzT+j%fZK0|AMF#+mjJ@5*_zXv75H`>ds*gUvKhi0eBaOKQ0oz^(-!qQVs!JvQu7a$0($JRCDe?rSb`u_sa(PQVt`j@;6swT<5UBK_n>GmMqYB0$}~jgwq*FI0!A;xa`mkGSZl{kFC~4C)#}4e2{)-5uRL*MA6aK!NP_+Z+ZlmO<H1At|F7nmXOWvJA%=5j|LJWGE`;4yWSDFX#LT7;}J^R?pW|nd{?(NDs}1f6NpH&f+gR$9#ZF`lRh&USs6lSGy!qn<@chH>mGvMYV>X>zvvt+3{Y!&)cBwW(1<TAyciGxJK%&mmM#iZ@24jLcEQu;Pd3LS1VhAtHAzo6{okX^i2oFWlxlA<rKZDO3^jOG74EqXR&CYdF+^N;ut8?_09jqn5$_(WMq&Y{K83yugepUrpM|%85nfDDeWSlFEq<@ld&{w@3#11pUTjeZZ3-QT>8fn(#wO;KVnJeu1gt1(wS{b^az>P@vP>72mM_8xx%ERgpxo3a6G`_f5nLU4DnUO`i)d4JNBq(c8cz-#I8!UDNyTtPA70BbEy@GYSX`CC@=J7RvPjKF!uH;Ist#Ft9@{0o;e|RJrfIE<kiuM%DI{k_w|B6}YcVBfM5-2ZboZN_y#qs?<vLM8FJ3xNFlE$(G)#K{WWWSny_dhWWjfB7_nTe&EYR@8dVdM6{KELTvM74R1Q-<xunE3bEP^PZA%?7Lj|ZY|(it`;(Sd$4_{u=Q7AcMX+9ins{iM%9k>Ohe(@M$UJa&8^urfN>wl{~E&2M}q{0QNmm+Jk_k1e*cWr?5HNCHkTndGkDX)S4pin^~bl-E0SKy^;AA-P+8Z2m)6O)JWWp%Cd;M(Rr=p4%SuxT&^I)&Qj1O8wsVZ#}%qwEt;G<8C56BJE;UrKWp=H*KdSg=6fqps#^>24&7&5=L?RBFnDWQ@2Y!g_F)MYzSC{vO<*(fQa0|9@K%6CN<04&a0NhnAPUKEL>)h(Eeez7jm7rY-TF+ewrOQIM3V&!V6Y@M}0Rd7KBt<%8^Pbjdh5<Ko(jD8+v7pdZzHJauYX|ah&nE>x=I}X{rQio2c+ctB|3JVR(lODv*RQ%c@;h9H4@r(}^k_HSCqK?~}XjY)3n+O!--&OTZr6iB3jv#O47S*2Q>WO&{oi1@bSuoysE&`cX6Y2+_4TbBB9ZUaUQFd=NCKz?ibL>CQKQi5L_eq_>GXMT942xs<$s)sVPv_`pQ6YY_5gsMu-X=L|)$OwoOQ1tiheq$<lTzL-!GoWPQ`vq+2>ly_vwY4T&##V!d!nkE7gMJjoZx!(G4VwG_71PtjJNA=jd@#M%7D*#txL0bqIKz+qrq++DlhU;nrU`$atT7kW)9qs@xnP$t!N_zN92I`!!0I_DTq>`?3V|x7kbVvuu#P%epxhsgTn)|_R=(eG3KH)^F_5v4h=opb(ny|QPOZxbTe#KDK{DwH|ef=#%{c6jm$=n<fv1MGZ3RujJ(fb+7u-X3hYkta^|0#gq&g6{RwW1*zz-j(ZOa?3|h(n!VPH?L`q>y?6DqS5aSxLg5xI;SuDZrG<Z3;y7^MfC0L~jwy!g+?`)lk`&=w;_lgALUmrHs%WG2&-3+CZ(8IRMOv$~yqcal|7%rDrPKs+*rU=#v(Yi3tmccM@}miZ;a3|F&_t@MlI$qY+dOR=9hdf>?%`2o<tdY22`n4@Gl&<551Fo=hCq@!3=n)=8izRPp;zw5JfZO*Dcumk}if&l~@*;?N)zK8jI9*Nx<fHUxuu?ZbQB_FT@VcBcMq>WJ@bq=!=sjJ{2Ynl;FYj$dEnOIxp$|DI$o=Xi@#!}A6JwW1Fb`~^!(J<DV_YXL}!mICz;7dFIE+@SgzMs*1)B3N%X9A?XgO4-|&ZbPxRwy3A#-b2GX?Vfb2gSc&|?35#{P2T>GAcAn0;Iuk*q(9;M0RCWCws<P0YED6&5)0#O5qHt9`!2Zsd{DA=@q5s9K4POf$Oo$~`iyGT)63ISOH7eEfw*;P?z=Fo_rv1U-Aiu^zxlS&qc0Y&oK>)Bs|id=8{9%fXkhL&VM$=#aDk}(V?z(sWOUo*<US7Kp7Iv@_F#;FVZrXO-GW<6P&Nk8c&i1Ko>`9~s!U2T`?rhY_^mbW13J*%QP#XU2HdfN4Ck#330zZ$9Kyq?fUmM(@u0&}<5TWfgs_L4{j$wWRqXflX?U|@3des+GA*WlmogTD3I;A|9%B+Q7I7OOdvf$mcZ`@TDERPN9q~X~njc5tD+PxspI}IC6ubQKHhaUI)$5k~OHFV`5C~<C1nnPT8q|Ql+gultLhVJyBn*hWo#FB3k7C>9=kRker_&ZU$U7REF1W<>3GiXO@bkIIg>(riZTd5D6WYtHhM_Wg!h-BMie*z6cj~`~XCtr#bN`u~z;xS)@R5Ar-u2WPqcxpcPZC}3V6}06JD4#LvmGo$p^3d7l~UyK<II>>2LE-A5=Z1%b0BwE=hody-j++l6WhDA+sh2Q8x-laqYA?GYZW2CH*fM1Lj{Tm-)NOs)^77WoxCkI$m`fZ72F|dN+NMUcKXd`0*%!tLs?hg*K+6wSfa;>R=J~TEd3)(sT(|1j_d&f=$>j_B*=Y{RB14ca(&xiHORr{$92|tvKnQpq@%?n&B}Xlbpi1q`A?<@dmZV>BJ9TFEe20H44Up6$z?X22n)@l1~t;pwZhXT7-K_t+Snbr;-^QOjI;+_L4p5U@6@LiPmUkKY#V{BlY}*ki5cuwlPJhSU8#udR&V7{Zo9%_^@N_f!p}{vS#-zfb*g0O&+6NFEJXV6xMT%xksmk66`=+uP@)TV>j~>fK9d_&A41!^vssIVWWj4d4ppIuA{Z4E(lOT^2{o{1NYE#}zYt*xl#mAzld7%=zn!F0)$Tz}AawH%T&8W+4{*2d0f>O@V55D#Pc@A>{cyjcC+dEMKffMhZ|1-$Ne%KUzl36a$-I%Zgq&$%*niBbyW7~wp&%ivHL>P#uc-5saUx|Nsy>|o*X6GG4SGQj+$|EOU_@vq1!Y1J>>GSyTXfzCq&fhKjc%CNo@8jVDa>HFEXic&8SQ6yOxz)-pIT0?#dj)_#gP3;!AGoLnE;1mZf!nTmaw1$iY8_^(ZXI1S28`h0%`!5AB%Np#D;h2`y-&)z^n2fgICQXMYq-fFm`3Z$m^1n?IE-Y5e;fJ0WHMJ0R~Mst;Hw&{sH0+@8JQYBXwXgtb=lD|18{2tk&-+Z_#SVyFp~i%BX<R{#SM_M!}e-3Fuakzp}@CxD%+-g8v?f=;PE`pvBv3LNY=Jx{p#CtxRs4Fx?i1Egs{lVm+JG`Rb0$)5Y>f3_>%)FD%Rdsw6jUYz#CJVCSjVO{9IaZ0W4pE!$T#R9CFI96Kq%EXNfh4*l6gL4u%)4A7{R2znGd!C`FnRffOnAbcAVK^V3;d#JOh+R-)vH+D)vE-aoG!4~W$@k#SG<?j*Hev5@gCv8U(39w%9f(yFx7hN>rZn^AI4FNh#0AkWqu1@Dr+)Jz`0{Fb+*jkb3Me@L78WV9zW*J95cEO0Hg;3<Ex{zNsz-pRbT78yaEjO6~z&Md+RWW{DaM^|3d@~;U+-W!*lK+5ok&BxTSF1kFXT~Ccc3+EKOV7Pz>ROD1mN2geIeLoW*${YVS;g+=4S@(aYNdCc*MdYh=oVw10Nf%7(|DvXa3%7UThwFwr=TSB;L?!GaZ;2Q6^(IvM?AM5g`!Un+YmOf(4Xp8N(2H)fF+Mm%FvVu(Yg&WEmAmmCH5!XjB~0KC$$94h64ypGW1PO4yewiM+EkO0grrrRr~U9BtCbgCJ|LBgiP=cMME=o;v~SEAq{yuI+=PkOX}G7!Ol!CPlSu2Y{{N$Y#hrP(-zA{bR}7U%y+6v#VJnVG4J<Mn}uy$YKML2)_Q=9r`AG{v6E$QXCtxOHxE4GKvU30&%^p^Wn$*ULD_hz_^9R^EyDJUr%09DN!kGjBD8dJq)!NAe!-+oG4`~-;oi*D1`h#{8yfsbN(+GGj8+`{Iypy%|1DvH+pj$7TpnsU_eIJB87mjiXTp{s!mrcb756;cqs5xUc0ww0W+5q?NW{LPirq0aGST64URIR+6wq2C@%zhKg66gZUy;=T#}IIQL!B}%89kyb+MVVLTHy!(9s2B^#sk|J<}I+q%I!@%r~fQPd_`4v9Sg9mh)X*miUG$doz(FqUEpI`Itk?os>cSDr}+K^`a718IEf~0*&b7Oj%HFvzcqUz#2;ELK%}f%QiP}gSrW@S03XMgVL`%6J&g&a#gzs!&U&VU#mj+v%S#cnsL5yI>Yz<ULy>W)CG+W60%G&OE~HsO+0k^ti>vY;Q|Q7YFvb|^CFZH{%Lf2oF2)lwnb+5^=V=x5bCK7^hYiXtxru&{&%O`M*WFG)#WX7X@kY!OtuZ5@9L~gC{NM+$VsqI+PXM-)d(+A%M*#HXj%LTiRgQMa-lG)+Tx@|}{%1Q|bP+QlozDW^+mWK9p1mlr9vdMaR0nsn1e)<ca@oj=61aXRr~zTA9ZY&j5xuY|KqCb8*61S8C^p>>Rak4+VJhGAVZgfrB5?|3p)b&**gzx}MLz)|r2zGrM9C;8QWD=PS#=}6#b!&^mhW<_v%^;mB@Z9`gM0UL4E0+pYO&S1ayd1sG*(o0=*$Pf$h~_ac3PV3Gm1f(<rEK_6sX5ZgRe)8jJDXgl?6vE3N-<VIxV$PV03wsEqTVnT{2Wwp$0PrwPW@vY;~}u=pUR0Kz4I@J6l(=8C9FwLH)Pa%O_XqM{V2374BmeGy_@OJG>7{on>+Q_3|Y<uZ(LOE&X~>(t!zu0H>_i*;;sOgI`&Ai{+PIZ|s||K|d<lUSjGQ;}cPz#?(f1;k|&>oM#TqpJLRh%f>BrSsn#F2-3$;`@kA!*6zTwqpK74$}S*G<SU0C{W^Vr!;)!=kxNja;F-^zgKVgs0E<jcR7=7%Mwn(65`&N0j1!&R-poteK+~sI`>5lb%0yDk`kE`6#afy>vuZ8OdUUn|DfbcMpR*Ko4;wwihq||5tV02}7AuGSUIn7^5zAuFGGZjB6me+CufC`B@WC>$yFI*NotGo$Ius^y!s?V1>|51Nesi)Qur|}eEeFP~FJahpQ2S;K4rb|dQwLXf*Z5!=^rQIUWTwvTW|MNpp8PD*M|^;97%>dq!P9NrF35on+GF)B25IEa;AgJ$HhZ9>fg5^Zc|p#yGB}7PSL0EjZ1}gxc%k63lB>|twc+G5PvhaD*Elac5+hlcb*%B_1&0)S3fTg(SIK7^O?mS+0VuSWQxN<@sGZ;&2NNk@@2%CS#TtP4-aw$j?0h7l+AZM58%5gz_H31ba+<@yS*~sIqW-y#$T#Ue^)_biY}yuih0&PNwN(2&R|{Y%f@u8AVII7SnVoF7b!hPSDrI=I1xO%T-lo%@woGDuLla6#n0z?wxiN2p_z(3;C)g<5Fmz_rw4;qRO0h)#M<qz+aFlx_`F%$^$e6$sL<Yt=P3h7!k=@@}VHk%KyCSf9DG@=#ItltJHiIz)^ooL;IYeYnlqRF%mjg+?7{^E8klm9?(B0B1lb{jc5&fkcfA*t-w8=txa7<k-NW%l(O<aH~P*XpH!qrhcfgW+8<^QOM*ypSyZEpZQkTf~uU$3H%rZ^6vFLG#InxkkNz?l|sq6uBH8q?5^mUQHU?cxJ9%fDcW7K1FMa5B{Hj{1=5Rm?xtr-$^-=mTD*a?T%fb)!qNLOJIqQA$p{w126PxLT{!Ux-#;MS5?Zq@G$*r<ujK%d|x*h2pU0QHOeoH^{p^PF=D7d-{#6`*%NKs{9h}zo@+9idBqx@NL7Rx8#;Oibe?TP9$D|ubu~_uz<C#Gtn^IswpNR4#E@@&}<W%>yOQ$R5#^K)0vR<QE-`>SjT-Tj~&BjxS$z28LDl6z@RFVqQ$l1fIc8Wx=^H@x^pdro*H6zzR*}%m@&#ze!(s$l|zQNATUp?)V~MyPT-t-JMB+p2~HlPl=J-;!Cz8GZ<Jg0@2_`7jNo7=pl*xM4e6`aif#UOeQ5?4-lPH!r~}!=#-|y^|G0xb4VD*|E98ujaG}0<cg!t|pjHbzSu+E^2Fb{vEA;Om`EGT9`4uD#baAToll>q%7oYridLeP0XX}{(<of=+jxw|`vtw&O?3pm(qaBVZ-%{u8BPN;(TZ}Upl4?u`8oG<M^4dZcMds;&Qz8dz=Z0fM_z2e#oC^s2<NO$%!WUiPo~#V|^U-Z<&E%Tg5j8=_S~+iSXXq4Z%c4@58Mo%lb>glwXj!8T=pV9cAVk)?f0;62Ryh`c3;>$sz<st8?3nrSS*f=4kRHpzX!Rk5oR>V&7GH6wI>|bnDITwnfV~q0#O<CyIA*PoccB)}eE_@iVD03So6@<b!yM5ZECA~5s6|x4T^`3%Bx}L6yQ-?Czjy?FDz(IO9o$Q}3BELm2-ogMs^FhfXyq?aTYz*Ob%G7WPl>j2NMG5@1}<`p$?KL#8MQOp8#sSxCoN4`liq?t4~UYe1B8>+#41P;(YahezAg+O**{EP;mnU^5!IF>A>(P0(;i{Ss<89cejLk-7=)7qBTnAzyO@iyID7R<U3s!0dd{Wmh#)~^SZQW;00U;ihd?Pp1MP;KN=R;ikr{M3<Yg}ucSA{)=gyf392kDXENzm(c@B93UagQFkgj2SOgF-Tn!T_b<r=AT^AVe7{fQo0H;5LH_@v){-VH1`E1r`7!*0yx-ni6*-W}17rZq2oFY9aKI<|nYmoA+Z^I9h+tA>i!j!YdO4R;2p`W!oJwcFDwyP3AcEFGqxS@PNdAC1&{b)gw=r?giYIydML8VM>-JE^OpurpCbKmDgAt+SmiIAiHxk*eeHZ<g~B(`5exqPA>G$IkV3g)fJk;t49NkU21!QZTV_A;GDc^jR(!Ve0yXZ`~}^zhs>Vw2j+lX1xkwIvuB!H}P@OFQ-U(Yn956L}`S{QAs_p1MN@oa)RE+b+d4Wxo;T}&%>v<--(H8w#&>EOHU}Scr+YL@u6bIN5LU3KrVxJ#JUQ9@<V0;THC=iLju07N6s2v%HD}v`i&rVB~(jQvcJ|^y=-2L>PgF=N{PdUG(ff@i{;MAfGtNwY&mibqB(Q#^>_pZ#k(KE<dJHaSN&o)yI}u>N!d$o`!j715Ga8gCuqZS=o!E1lT{(l&M9#^R=7#W{B#8`)NU{7ZGw{{ef3fJeMC~D>kmFPj-0GFh00#pRdb8HnX}jWa{V4KEl^T|2wl1$h4N{r7!u=l@|Hp5T*55RxNrGkW%J=(k>^5eQ0+K|R?m3L${lez7A)vhftOb*97mR?bW(-{ykT(Cy~cej{rRO{NV-FAf1CauvygKpIx(&_6BY|T&Yi;=|728BMtZoZGdLjrM@F$bg+K>zDf&=9QenW1Q#81Hdu%mcB6v{`FfZ;@9M$KEnkp9yC(yuwlO9lGIdR7=n^*#(mGJ638RVL%I)VprUw<yT02`)8MFWYwkV@;yXl{nglZcEZMG@bOvL`r`Thz4pvKFpzC74JNK+Q7w;;aO4dHr<yGE8be-h&$Ze8)Ll1{coB3Wij{cNg=bV{Mup?gjazj0}h3(hw?k*P$u&&624ZblWuR6^NVQ)O2r7v<*t#NLew$urWlb5kS$Oa>FBa`WH<&!anM?+!r{xZ4${Z@qEBKhEZmPO^OZSd7zX|6>fiRMXE~?)<>~l<-{kxjn^*kzu4djQ<K4YU}Z#TZV>#P<>^>e<R-vE^bXY_*UX1ytGyAe1?#O#8l56k5WpH7gbh;Z7*29T#`#Z|S=H-a+)={SYyKpw%1~|fWp=a-E=i%J_+l-hpo(afIO<W+Z@JPuo3wD{Y0VU76xT_BYKn<<Qp$caD922M(SZi)gvnjzyjB~(&L_P-f9CE5Y&X7c$4n1vXwnrZby~zTOB$5=@qnI3eWJMKr)yEG8rtmi$|XzRnan_>C%b`+t=+4Xkv4I-8lPu<kg2b(U*s;mqIK!#Wf`Ck)8WcEtaVjf3TVEtMat8wnmu5wmxR%+@gikw&H7JJP9NcMnG^j3Q)aXYX>HpqHOGlom<_|5fKv*O2+}tNtV|(|@7u9@X_zfgra=&FyPSV>%9Wsu+KAZO?~$gDkdAiJCaAY>V#P!b8iJ303fT?4sKwkoi`zk4-I$Z)G01{)<zri1Z|{>kuCu5I#EuJCCRdEhCkC(bA-|Epfwe}VV1Hh1%Sr5x<^2hr4)~lD8l^`u#IglkYei@?<?nM3FjmFC6w{%I4G$FHvhrtV{;5ua>PC~6owSZp3%H#DAiPI7dYb!2BS`d8e672{TXZNaaO&Y`Rl==$xG~)4mIc)ZHuh163rl`*HYi~=-csGy_4gbI7LPkjV(KL1J9p4tYB+1akDgT=jc+szT#4rfJeuj1!1ib8?=Mbki^)A;k7?rp0#DjprV1+}i8e6&1i5@+ivSCRZ$xYS7hxlOAPws@s3S;7RCOnzD!0VqO3x<;e4N+Ao$OKBN7p&)JeeF6r^FAXzWFttg@>1K2BGd`A}4m4t>f8x_i}+zlasM*ex|;5sQeLvGO*y$q+Li+72j5S`MQ*yaJiu~1I7l;^y0gxu8;zh3{8~l69FTa-+y#7!Wq>kUmv?k=sQ$03N~DvD7XLl?7gcB#Hrlv?*@jEj<o_7f_Tz7&_?Xz02sQgUOC;9(r;H^Fk4VI!G!NW^7zQT9RkjFbiFF_Z8iKK39jz&;jS$>2%1B^BV(GznPU|-V||w$qWI%N*%<IeLkEsGD&>*68@k}~1>I&*L{+qHpj*iP5DlA>+=+mOOo!G19Rt%tLCXEAez{M_6VQh8CE6|q2~pIy3s0iE|14;^!D6;&6v<|!+AIRxGjtU!bmS9gPi-~laKtJoK8%f>7Uo1Labc^#KgALT(euj9G^7O=4uV66#yU*WK7GGNa^A}^%jEK2@B3PyoGiERF8wwT2+$|sPr^Z~m*;co<5~a@`Ag!QDOBY|ApQpOQV%JFWu*AhhDxIe1ouILBYx%rlXFiS5Rih)aa1vZ3f2AXwy<-(_J5^Lg5qJO|7EcZN`4yhSa8%He`(}gDp^IZfso4Ug-5Uk*m>|t?%pUp)te-Ke?$X8Lnr%Rv7D)I3AjY}??-nG?*|8wW(u((f0?v`4Fh4tKt3t2^_Lh5;`~9eR-bR?+yKo*y^)eo$R{yQK!AuO5-w}sx&7f<SEC+yQjq&ziBP2J9f7ep<FbvC$)F-A70Vh;lqGR{c_nkf`}*j)Cf1YL+VgD)x{Q#q;O?EE1+)o63oZ!%0TJW#Xz`&C)ckep4A`(02+>%p2gFsz8%t!$kbf4GoZ7%KMz%Rz0{o>+|5lFH5+Egu<qkt-L=@|3Pv*$Uh#`;DAztRle$xFJZcGNTXg!qhg5Ir1aVO1hSxa)&tHv1#$kRV@_amnyAprd$PsVP<OST(J8Kses6!bUB7Dc_aInnLQy4mpqwuZ{VplE{0qLs;w;?_O40iM?&N;yv}fxCAuez!Ku2Q&X~>KZWZDic{4*vk96(2-b5akQccz<+l55Z6!?UA44V@90*Jw1kI+x>>4LZ$#gwOdm6a>T@hYhjDcJz>`4REN#I|o>>MqHbEx$57;;3<t+a>e^%Iu3<(xAq;In8tU9Vm{jofwq*cl^DDBJWnw|1;{~5!;$Hd)z#`Ywsox+ZKgQ8Q1mW(r!e97>X7)P;6dgx4$!-L2tzSx^PY)u1@%20IjagA!LH@|Kh)-u(Qmh>q{?3;;SOI~y%vEATx(Q=ZcMjy-Az;{cN897@3Ea3A+p9?14)ld0Psv#w#Qgr05xU(aSEPgpmvSDh*07GeJzE?>%h!O#i<Iowa1vPY8x~QO%#6)`+H1`r7C-i!!!Oi;yv-`Z(lS*6x+Znplu@`qfJuKmfd&Lu9vpTw3Q+<vKM!vj<=8-OcVynk`lEI`qUvAi%yv)tQpLNPfoWwL~wUGg--4ntzyQ~}+{GmCk`GWWd3(mqee0S0smd`M*i%Bg3$~Z{XBfc<a^)t@!xsX}SJNq41pOz8ZVP0&-^9)v1u$KYJc=pWzEj`*h@N-p{02EN*pPlQM)P{egv>BdT^!ZTA-NH~z$PF9Mcn^Wo*wR<cqyD?#tE(%ot*R1v@0We1qr$Y&EeZtp`zsdr0UFV+Dee|u5Xj0B@qffL^ApcVb8;RfO~|~H5uEHV5xJ}Pz`ijSrLHGG{O8VvI7=dj-$f`1v85>LeHv}Mq%c6Sk1*aqKzHYmzngoYtja<cT5b{;a;I>WL5w?9B@1ICR4q2Yv(XRFOg-n4y1EdfaEO1k)CIIACSn{*%v;<TnS*xh^11koV3{V(fKiw)R#4ATkFxmU!PAsFKa&rDKwaXyNjb#91EA7D&)V_{tHS2?PdzcmVho+_D6oP4fb}WR>)jQSw5oq^Kp8vDQM5xd9M(O+YqBsU0YAoif>WOOEIshtcqRb)jsO!J*ja+31MN%ltptZeb@GTAcaQE=aL{|S+=Pj{J@h_wY>}eLH847U=RM&n%J!yZd5-dPXVYNu43ugFfx}<KwjD`Ct$U)}-MduFA$zSBg%bW3**p>}nwO4#j?d%w`41s&OmlB4VumhXyMQ*ragBZ=CTI+uC_d3A&xl+kpeP9jMSoiR{%H`fH|_7r-byA(M%RHcZj5M|BiOzyEuVKPP`(*_7u@^ivO~N}=k2$Ua7CBOG>K3Sd_>$LkWiOQbab^zu!%yDJ3dZ5?~5-p{<3~qkTC>$aD|!-V0c})N1!ypzuVJ8el?SADDY>p3J9(G`V8rW*^2<hkaAFZLy%7;u@u+uiq6<;9<z~uL)lpr8uqY_&wz<EZnENGfliBs#!?l8K2@FcQ~sa^ldK@Q^&$k4mHn`aL11V){5K3@Q?ehY$fT)87r4YD=m5WvEQ0QuOO$7<X7vw~75*Ev{^nv)z`cr&oQ<rI@b$J2(=I4#{N>dn_2J@!;9)&!1PcWWHk@|kD3x3XWxV-wAaP=US_$^vOcB|T=tS+QY&0iAEfQwBAb~$PXq<?znBmb9z^7Vz50vq>`H|7bknmk0gOdk-2MS5w%k_QB)!ffUw>6kJZu_X5g)68h)8;T$OkT0Vjb#L}XpoPhN&Z(HKPvVh0D+0Ai4MuxgL0ZRLAthbj-bgwN(Z0=c~!$uj_7mj-I95ghBxCUvn@RX(TEKk(S`Gz1&TFwr(6?IdWsm&MvOV_CrAz4DD=dL3li|~pBZb^FDJ0|)-_DO2}%8}^MMAf@`F<dh{wSHYvNbRO?m|$Nn1(xmJl0k__AiO79(zUe(w!FBZ3qfPsFfw)JO^{-2TFa5u~yv#C(tp=sOxEGLk0O`7uG3us|CZaqE|THa@Z#2%u?h;?71L9|gCjF3igRjw*nIX#^ptRGqu(rn12;lhPAJU^DNal?W~sVE#?yV%bYS2eE0w7XwxeD6cc1=0T%*>#FT7xvMVmw`O-e>9si)uhG&DSb4Hy)96$(7~}P>Z#k&+1X!Pii)l`KI4n;wXJ=15-!*n$V6*}5NOLDz`SA}N-a8*k)(_`#qI3M$FM9c?!XL5A2aERqT=)JtpBOfIly@{6><qVx=*8q|rj-T*pn&K~@zq$SdcyZB__fQBB7iC#42tfa-j$o3|3Kl56+V2_gu`;?8$(?xBef4dzFFvtnOvVN=_ial0}NZG^*PF1-lIVR0P3&}EWc|Sw&#nXNAuA-1n$9SCEa^9@c{1^2$-Qtci;~JyX!a-fL~OYPb4SgMZp6Ac+CJA4wCYAEct_g>umC>g#PKH&+TG8lHZ{KGH+9R$Y;+#PeY11aV4A1iw&bbafB?c|9$p6usCF;yN7juH^$?0#v=JrGk*e|W?xb&?=2^}m9KF;qVAjeptxBT7%0icA(t7o0TZhLu^*2JRM!YNJ)>+%@Ies+k>KjUqB$JhK130X(W+>3(E7+>DT2KWLdB!nBsllG54*#g7}`bI+trDZ?UJeB7w?Ye%B}Yeh4G1jesH2rS;=@?h%-xvf3o;RtyZ0m4FJr~Yk)=QAA8EXo})EdE-hOUwSDQ`|I>3GCt7!Yeu0`%sCngkz?TlY?6?wBpB3gBxe#mllXqT<OZGzHJhJ&Me}F`qj0^<Kc79dd|4(<vOn8Aj=d$M|&eP-C#*Wf#w)*t(%9D!tUao;X*>b!4Ii5~pvFN(YEXfV1bfM29ji!>FA`YT0=MlLJ_!>Q86S`YYPnbH(Sq73mvueXA+_eU}019a;L#R2a3c1Pi5$q$o5KcGY(2qJZ&$N(Vz{hpM$cZ_&{B%zfATw;AaE&R~&-G&-B67|m)s;d>v0%7fR+(@(gIY1&%!AY5O?oM0%m<`cVf`5Bx4m%?A9Pou;{HFB-e1huV2&0Vb|MXsT*0eO>pQSe=+?acTv1G{Jj=eif)FrMuKJN!kXGuHsyOmgmG5?voa*57Ip{*GP;Me4qLMb6B%dZqQ_~UjOf*%BhOcVmGXLnP-$Q2}_@pDL<SHzN>C-Wh+67DcW(|f};8}+iP?ybDx4L1tCIYFsV|2gf3Nb^V(MJ=>7?k|I<Aw>j8V3{$f?2!j!84flvng?d|0f)m1X&iAEa6fk<FpY(IqGFKRSTIJ0sT_0sVv$k5+-xT6pSRv=;C<5$79R!8COXg*Ay*9j^3qqLXOg!ua(E57o<QJBp1sMyNQIX_3svd&Sj~m$HPjCpFbm*0#()=CfJQYhv7;)HEP=MKj{^Ko*c;nyiu6P#&X<PI>4^e?zZ?Mqp<92r1G`q#bHW{#$f#zY(zJ557SrH;gXb8R)NxVF9-^}PE0H7<@wcY@E5~lSbN2Tt}PH=FOZz!zvR}*EvS%Y)sN?kHMT}dut0-NPV@~J&bxeJDe<eSYE-t&xA{?(63U!nJMqdIJTOpS&iq6wJT132-iYt{qC4Yp7=~Se#!5Ml`IR&LVcqxk(tBwMpywnE`Y35bb=M2-lpO!>Wk$c-wNo{nH?JMi&bF$(mZ>B6pMp4u6hB*`dzB_LM%qfl<q|3Yfg&^2w?x8{q7dkUM1W^F>NF)P)B%V91PECx%@|`BW=v~>16g_Che%~vKzYXj&nkqlcB1{6sy0Q>BiAWUdIt%@Q?=@Hy`aN@H*Yuq&x~tgm+*BbQ8s=Oaqf`9EQE#Ff^+8dLBW}<g~*g!jMsxzlvL^BKxyF@p0s)@o26ufGGMqm$e_!HS{^!3Njd5k6c9_0#`y`2v4k5gIt)h#7MR_;(Dr{z8uRu@N*WbRfdN91(4TtCR5u(iAyU$1vM#L@whMYr=9cKyW8%I8g009YoK6#fX{=Bqqt{>rC}Wi*kd}{Ry+q=5U-quyRZL8RbHA%<a2ciu<%5Npzkk;Hz!gaqJ;B8C8-0g;1&^Y@H=|@1UU>G$%#U1BRyH_%CCE&@jpj3fY`|c|unxX*IyMpcYafny7nRPkBXQq<%f^^ERYb9-AYTL%5{#6m7PpC?(mJl=oq}WnOJi5iAvN^<5U&o@iqyE|LrPP!gPvJ3ibjR?LTgKDAzUXq$`-*>&|x`@Sn*oj=+(m0jG%|N|B#RQWW)-Gd}X&%3yk{SzzE3Sb<ZH(W#EJOsgU&TC4Zu&7V<fc^6w*SwOZUiGl*qD`A9egOU^%A*m}i%beZ5nH*}s9M<yr}_GQovQcckWQyFl)^QJ#XKg_T5?l>cENLa8H;8YfuD%uGZJ|(<rc;_!3ZP%=5W{_N3EFfRp#wqUpA1NU8C=toLyne2}<jUL$`};hF7jAmgt+t_fk-&LQs8{S^YdL#$pGkr>Qd;8w6AV*h|26k{WQ>90n<!7qVg{ys;)K+5KG~%`Qy{fX1eY~aQ0+rp*F-t$^U`-0cPD6z3BbBXRO)Zh532fw{Dn?H0cwfiarjI}r+7tOI5*2_9?Okvj|zK8@Uw@dt3@`-xv9;X=<%@J@>^MJefy(xZB53GxAsi{!n*gF%UL3xFIptG@aV4=hW-uy<<ycL(W#AtotJ(rWFBXP<cy{kG?`(UZX^I>x*aB|Wjn|wswIe-#yS9_3bSm`60I$|!h-~X9s-Z5yHwNTR#*ES1D+<f=;XX^8g6kzJgX?;2&u~=fAO6I)A^-UQ2s|G0j~}pEsjhSWC+kf^+8)3cy8JaK@M={w2tW=z^vGtn6nO6<UvK`%xC!eP@aKEb(K$m06W2BX7or|U&laimDfbAzz2+SVDvvz!vLfF-L<OSAL-r{KYE`wuyh*S!KZc~b?J=HFJoxb04kM^ei!YdDF|C|WmiWtR=ie@kLy%A+a89R>nMn7AQlZK``3zl`)FruVQYAy_&-1~=M5n_aA3Kfq})Q0(tb4$HuY?tyO5`gFgB!?SY6jLoP-8wHX!|{?|)4k1cE}h{`cq$+!*Ez>&e|m|D%N+y^dCs`zkKKUt0ipi90Z?*k3ZhEAUh9K)EVGCmYK8(r_(nqQh7ptIiNCCs;|dCmIzIC0SPEi%DVb(lyj-eE#X^m4>=a+7Okdf{*|lvQ+*;j(R*tkLcCHq*)@+c5%JS8_OTsRT~FX_1ZCq1Ww98@87Y<(ARFvMyXIauHH|XOK0T1``_-rwCv{T@76yL4$T36${y<<#q#8YqVf9LfRRIjnuXQ_ZH6E8fm?#~FO6|KsP=63WMwzR8fFLtLh{Nt8;_^qs%(B+gj#I%$1+IY2rN%9zv$8r-2PBDhIPEJ@xN<{ey9n`qf>V@+LIML!#>x|LZc?gI^$`?lG&o6WfW~$0DH1<^kz_rfr1}pt8!Drvgz%Z9zYr`oZVsb$(Vk~;0&YBG{PG#5}%b;$c7xXf3mKGAd|LNI2D3ObDA67i!mYyQko~a8zZUXhy4;hye|t(9dtg<675HfQDRSmi7dw{8hhfF_N?%ddwTJ4sJ$v{O$k4@_fz6Oy0MkLkQ1J(-WSan3``9<mno)(5xL-0c?LCo#G)+YBVRlMrkNeXj@vq4iPlUeT7jEDtpxUcMWVI;A8+VEw}bZ~G;ZHp9Jf1(Hz`bJp{OQuQn!n|w41zZS@wf(nHZ(8uw<Z$=+%g`P@xfh0NAp(%5f4qaMdw_Kj+U5F`<IyCoVJ@7E?A8<ut8GP6Aa%wEkEn%<+}Pny|nDLohYuEKGzP-6SovmTJW~2yD*&txuI9j3mA~iZLBZXNvJC;wvhIk47Cu#-qDFQO+h1+CEskj080PnK1lRit?e0h)|)2cm1Bq&r_Kt4?|<)D}-jm<EJE%d{NOQuJPr*MJDmjUd;}8h&hHjQ>~SJ#i9y~fR<Q~LSqc~bFT(i8fEcRGpoXt5MBeIS-B+|x!_Ua=bz>ULE;of_(4f!1H^yM$3=ax`ce3NZ~J>qz}-$v(IsAjWJR`mS{LS)UZufh&^fG?fsn{d6qBTF;ksX(c_pX$lXtv`bn@Ke-1g6W9n-IeY;+I;Ouzva?UleW_c7p2Hdlpx#kVz1XSX6(<L-jSF#v?Q&rAc*g(}b%2mI1t9b)DvgwpefOsicvve|LjVEXJAhU6UB$qY?n^498*TOk~eF07#Imm(?9Jk7sSjdCVIwML`bTeHMaJf&8(SRMW;KHz*Bh}gl^5w{kBR!e6Nn19g?dZ~<tCbvfn*!+?Vc(rHRIgI(zrfHTUykuHy29Y)yA%T4&5l$dy%y%&9APl8{u+M=*p2EVKtmI?FN)0$13JnNhHo1zb$u2FH_&N=PjAK*I@~j`r!j>auJWi^KLyKJ0$od+9XpriXoYfL^8tfGHcm}eH$3>D3)52b|iqKJaX))&inUJlJ&xK$e8vKVP1o>p+x_>iLsmRZA0Lf&emyek^LlJ%{5QthsaX~*VM9St$wqIR0Qte*lx-DLCUOU0pel5w?h{<KaF!EGy)Wb|jDn_bZxIhn#7s9OslnTz`*O}3>VM3k?;OyR!@HR<;B)#ol<DrPvMou{d`FCpU!!_~19&K;e5v=|IcKVnF6kP*(UZ0&ON8**VrxINnY(*!&>;i<hcr`5t>c}KZPFdI<&5HDdqM}(UR|HvRa1T?SVD&84Yy=B$Z=6~6OVx|_hlU0i<7xE5CtFNi746AD!^DPy!2VAqNHz($1SQ!J@z~e`=1PDfVROAX8Q+kBf&y@S{0nCt#G^tDNi`GpgIIpGiIlV$qF+C1MFd!j1EW{w#6syr7O;h;=mWStJa*zD2}mAym=C7PF5r|nT85F#MXeC^VuUj)`nM**!3pmZ^SOc!(Azg)o37ZCB*yX=EQTeObo2@AW6_K?s+F10DoN#+#@S#Li6^oxhgPT7P#D3UEVq<`F>FLfq;MFYu&pu@%w8VZUE2jx7z^d_X<?vH&tH)TiPLrp4p)uS>xs+pL|Y{WfpMmrJF&l@Pp2@zaxes<QvInc<pks$Lg^LUfRSXBmI=D@Zd1a1V~X)J;0y(uRWRtGa}vM4ZoumQuFCcd&UPoR1s0eNO&p)Mj|-igba{D@XPb1n9oiRBxZ;r3F*Yr9!qWl|m^yT`vC7)aF~rXkT-L{ZLO=e|*(GL@V1fp)XV~s;<tVh3<FHMa83P8*u!Q#3D}7TURFvLG#V5c7_)fst`t1~LF|QdT25f$+id%MFbdf$_1yu$?&Hkh@&{{o296dcOd7mPeQvIKfKL?U-j~<m~XclF+-X5OhDcZ$I4bG+CeN*Vm1U8A%FoUUMhyCcAtmrv$4BpPi%L<#|lk!w6hsNRb>^Uhtp-4Swd_WcuA1K11V+YWV>@No=s~$~o@0Qf9Mih*q@Q!E8v<(rD4YoLY<ONu8`ptNZ6#g|_0)ac-Rq9Q%$}do$^IDq)>2Ls?djAC4hQ5?mVdQ<bReuY|7mWG@1%iCJn3PH9NG<KPw<XRiqrElz*$MkbO8CaU&K8@Z+akLnNFlU+)63&F^hn?d84vUiAaPG57gcHZO*Kc77wV~>FBa-*+JhyLT|j1D()%x**Ro{Wal1534AG(sJ9@L?A<NZ?0Q!bA<Z?VEH#IT;4O}}sDp&8vudZ<)MN};mSti($w%D>fo#QeWQPOzI58tbglUXsVR!`tIw+g)3RX}&&g&?e8grF%k%pl}?o7M45!J4_;>;MY%?pj$%3U)v{05PSS>*1xsbX*$sODp!51PcY#iMs~6pFCjhr%{&dk8ZNX{kT~zMrzy;A$hm0SGOOBr2#7OR*d)u+#kfFk<6}?F(>lP0{_lE`i$9=m&kiMoOr@6V=DTTYC?K)tHBX&2}V#2_v&rIRe5IG5>2pAad&H!p(M=MAG43#`(p9DLv>axM@%f_7bvu=tPn|yzF@~kX;Ieo)u3{(k4`hVF%Wd+6rqM%aTp{OAW;#y(<@8dTZJj3ZJ7MA+0%L6xF&-9*D@2*z<S$%=ln!gr2^*Y-vH%6ccONBuSTXoLHLu)Q+tsPO<5Ng?PozxWb(dAp0$r!{?N^c8Z|G&bSXdMQpVl_!#`CUvn$?OwVIYEO<R9SDs4{@f~grQ#&SzH=Aip_8NbENXN_v_j(Fr~$KE`z;;lZjOH5V{|8UXq1S#YrWrozo;*}mz_{l2aT~q1dAKv>g!&TdgOjUlSaTd6J>w-7bA`x|dbO?8^yN}V`hNrz)lw=9fU(11y^@F5)5R{3kUFDy<{PooQc30i5WEH&7^0lGf1Xg&G+i<Zrqd*KZ1&_x!{u?TTuP@=iQ60<NUxp^O{FPa@Ae4afJ3JayhG9m~h$#7|j=*m-E_{6ZGv^z=k0JSs#DQ#=woNjy_!t1tscotbFjfZDbYMX6X7Y9J>R3+oqjf1DRytr$<gRrgj(HvNnPxZp%!2k}nL4cvNFw_zlhn7QD{re7{fWfPt$N_tsl<Ba0<+VAS}4hxQ9GMCI6_>#?-Hd}<7(0>EAfn~hP)8_GqTmJf`nXjHAr%goAH<>u5{i(k?3lht43djUrzqJL)@jo|Kj63gCK9lf4fhew-qC8FC|D^plVo2ni0$XG^QNE^3lZr!G+0+S#q+7EDs**pOW5pa)y)jO9<HjD|}`cbsJtcp}vPH4FbBjy6regkb06$WaGjmOS0Rob+%(kT7oT{>i}V3l)J*jhiXxl{T%iPg3j`u>Jk;BoY)g^C5Ata(;kKGCX6#lA3q{4303t=-UjLjj#u^l{miWzNFfU0VzOM=upuWtfqEl_fPS)6P+5dMZgDIWIy<q`dY5@=GzP7=pNEz|=Y63vMx~)V2lByWPppEWkFJD(cYLuO3T!*)=F~yAqu<*&$^kZE8cmQ@uIK=7E+|I5_LDZ325t>DETTz(0$lS+ZPr4e8<F@TdipC`kx*Wpm4Av?fk`9%W3OS8=<B)P6{LVdX<zbl@s5NDGu*)*tynU{FRdQcQB%)M7mPWpUcz+l&Hco1z;HY*5I}&r)*pgRVyD-)FbdaK2$0#2XBR-eCvr#=H}oz|)2w+!V+ig)+B(@N3(-z}R(qbZm_hw7+wzD2z<jvS;lh$(*>NT8?D$Xo7xLhyX}`1~8k>|wI*jT`p9`#M;R3<<t7I6!=F@=TF7j%1+{<kgu>1~CN_?pq2>RJm)sFsoiU)9xIhd%vxt;{VbcK%D<Rhd^)izfAC^Y(kNP7I^UbgYro++e%l_Ys(r3q%MU4BHe3MR^tIyn?49sV4d35Fb?USVG6NIc2zyf+U5IS@OsGyK)2VZjgedSCcLH>_^Z7|`=@oZZoJE;$`x4)W#lw6(g&L<;Nl>iE`{qh$Ae`KU1(?7EpJR)88z`ATIR$zG<u<^`gijsOgVntTP!9GfFhI6YCVYUc*ySH?`S>r??dsEOd~Hqiv4pZWG~gK31N3D}+tACpZ!YB~g2l_hFpb!8j7n$M6V$(FA&L_g)#%WuxzAWd|H7|=*_WLu*re3{!=tdv95V;jMz>MP;5EDQVf5-7y|)bD>kYyoS!EqshPo)YfYJ>HbbWe76>cs-%O!+$*{J~_`Qy37L7RS|dW>y(?O|94uE6kdJ8!;=f!#z2I>TbX~gPcv%Wo2k*dxARb&Fw^7zQJoq?)Fj%xjDg}Q?ghu44Xmuyyr<kY)N&+|8blPZY<asVds2aZ-tws@B;#R^=HQ*q{!KE9PQ?5Ji~)-JW3KD4<3UkZbCcS*D<f2$%Y+6O&rvQ(wkwSJ(ucqRgEMus`F>o*);LB~?Sh^2`Yh+IU_=fUlePYK)_T8YosMSxl-U7Z(JTuRRHl}mpQ5#Rd$#gIY7c$lwbu(mS8_x*t%0u8_&{^MHZTIy$S09ApG+}wxr$g&n;@KZzh>habnGkW=QvW};HWl2W#Mzos!sXIIi#E!Q-3;|9^@^i>kqb%HDfM>QOWi-CNoq;(ZW4HpT<229=^y9`0gIlwxj-H%k*w&zx1i81xM|nZ!YepRcck*EE1gj1O=R61@&-GHvyNeilicYN%e1RXtry7L64&iNjeHM!pw%yHdmbhi()i0OqIdpV5+1odI2V7ekM~bGu34V!A%Epj{<i8b}~zaR`3iv_-9(9MUxZ99+H#6Xb1=<#RFsICyY=}i2$?Yo`gx)47{y*1=Z6T6)k-)l<0$K&lnNcI##MG_0lP?+rQIKK#R*ztffGhErL!FgrBgf)k<u!Shpq(9a4;Mx3dNE_538ltQ3>Edvqk!WaO1qLuz2LD4#u1lK}k60+Lty^?@m2#Ki4leT%md3S0jWw@!0n)G|4NWX1ZB{BW2xoFO^uxYUlGXwJ?7B>LCQo{r1<F;5`HfQ&ydRw}4|xJ+2==*nq|;E{H<>mw3}#ox#DG<*UTe5shCmjp(Fv&PX>ozAiG2iJpmVwFkk*0Hr1BCT%h$+U@<zRL^Yg)cd=o>%3+Hvg1TFTB(rUQ8RG61=1VaWAMA+l?LcnFeH#hN@fRyZh!G%fSYC+5!(l%I$y^u#3tmrx<xLKm<`<t>v)$@?em(*F5u@0ZR+yefgF?aQu0c{|hkpgx&FCdWZz*0^=DX(E=zfVFi(bi{waV35H8#4CRXs^R$tvz(Ar5Kqd@~sTrG^#Ja+Q0ua(n5)%a?)Sp8!tA5BGXo0r))AmL+3crjt{sG``A{51e`A_{1IWl<QePVVICT`K(!$j;m;T4EDtV?jU_=g6LUbr~J?g7xM6BUWuVM{V4WcXl!6~#CZtYRBUI(k#w2o5ZhI)OGWAl`!|5!Y5T5vSN{{x+WEs8ha|t07aiEj67#6Mda3L=)$9)2Wu^1p9*)qQ`#siqD@Q4?E;G(UyEmsPeW|`#h^36rM2w?AhhddJ{_yS>i%?X+8TuI$etes-Oi0R0}7{fK&yp>$_Vw%yJ_DDW8a~Kf4|D1U_+7u@QzC_p3KK{E=9>%CMzHs13+axSLVdQsXgx=dIjzy;`O5%UjB`K>2<990~dt=8v=rcT_(-)qXoBR#u~3Y5tE+7~1FQQF6bz-Ypt(`<(@~&X%qq8xeXJg@<BkYl%3y6<GBzCQ^JMLp)l$h8no8Wd0wWdTqsA7%;UpJwBdiA8@16pO_P3U5Ymi%`^}rOAlJ2h^FBcU4M4Qkb<9S&<x2^6flnk_j*2|QdoCTsK6@w6Q8xJ)LCsI;cA!1FI2#OYE(lqN1s_c`WS{KH;&)=n~l&cEo3D8oqY%97Q#4Y!v4jT+9&oK<UnmXkSldj7AI)%@2QT<B?7)D&2okkSmfS^GOHdgF+QcgM+4{+GCX9pJnII*$~~KWfTcDOAk~?~x+fhKQajIXTHu6qk81KxKy{$i{`T*F0v86)&hY`Fh;wzUI29au`v6(+TL2O5wHIgek1-TdFPdO{?}17`2aGUBE{n;|2j$GI-Wl!f_IwD>3zm_~vNYkCCT5$7$fw47jk&*#{`UP7!#rBitncHf9z?i28GR?y0GdjY?)BP~4Xro!opAoo9as7j3EeZ%P<=;0=!6knv+n3YAUcfUxw|muq`s=k@ya#~BaO*XpgtV>r`kGwY}SS&6qt}DpfktRHPqgK&@T!DA)O4sFFTtnu*%7Og3cCyKq5?;4KeiH+j3>9ur1J)C}GM9K{xJ^6LGYtNkCh*Q)&R%l%38$Xc;q5@AutRZG)^|tN&OUDqG$V`7L=f8U1OKa)xZ(jwuV(Pf$y0y&vb=3F8f(!)oL0?xbFzG+f;{uTzbM(U;dAe?wk5EgOsj1rka#Wrz-IC5GJ#>XRG_g>NIu?rmFNjZGzU{kj5lN*|8>Zytfq)y-236PSw(v%Z<uEeiy6FL+<o*jg=E`swZt-ZwxHC437?f82xo=jV}L9rxEAmw!|C#-=Os4N#9ARI|-;^15w;N;af{0CVR#td<>tpu429-6)Vm-ZfDnYWA+t&>V?*sGf@0anC}Q=<m)Vq8k1zBIUdwctCoKCS$dRlMBF8(!~}KNjx5IaqBuHZx7`aA~FFLD!5xF6%nG@&&Oq$>PnA>Y{d-C8%Ig^mS7~Fw>3Bb?qR0U+gohbNvi&>lSiU9?1{mA^5Zz!<eAR9@99<Js`KEW<w;30jK#|()G*lkyo7r@Qx@v?ei+Q%8udREri3I`h2w|ozrPEYgDzW3A<ZNSSvkc^jxDW!fHx_4ncv<^>pf)FpvNe7`pVl56mYh`o{2>d7o((sxauh^L(?Bj_)-5Ri>4rueG1%i4M81Xr94+d$w9L<!zw1U(W7?v3sjEe9y*aw8p5JhZJ<^xF(cL-6!R>b;)am*_fDtZLib}&%<4K$jIE}@B7i!3{0)>x8#xv<hj(Ttb90Jm#P>})nb^4j7Emmlp9>wZyTJ0RdaBp{Wg-lcu&oQ1>kF2>K)a}f0&7=K^|=AjsjsTHs|)^f=*pom4<bSyIFvXo_QXe*t^Ryj$mn7+%&(s;-QOaZ7TxhqUQkN_1KjH`WG17PeJhERB!7Qb#B7Pvd5MAH<^t^{PEouks%iT;HEFX;72J{p^^}wFa=EoWD}P>NwDa<=kTBC@QYOp7NtiuK=Eb6iVNs{{<%4CzOyaMlC>>$L7O0+^l4y&61}ht)0u4@GDnnyi3Tpxnex-PDtO=!M@qOeeUQ%TTEAX&w;0=&*_UjSxHNO$m%*e~FEE%7JPsC^B=mW`iSH{}7R^j=;^q69;rC-xFp-%=d3G8#e#vj{$KRKg#CJr{k1`5x9G|^bhDERGu>JnwBl~7q}`4Z>@ivBtnXTJ^bCbVqjF=4Md-x1Q<KF0ab&7m5T9MK>(pg4PZV%a5z%KlTEUSPW`)7U-~*DO8#=~;U@MiO$mFTVm3gMQhmGODUPe%YacxF#WWIx{L2h?)`eiJVt@k8doXU<JsW&DP@1w5M3;P^oZ|&kRW(6L9`HSLBwDe|<g#JqW?aU%I2cp0LD{GdU5swa<RFX8p&ntBUZy528>63u+3|LxcY^MR13I7hn%&>CCIL|M}5f)Lt+$lqV}xprCp5chVyO$)0{eLbs<!c@z5|jEdF|t7|1-``G84E8_tANfXg98)br9t!C-9(jR33sD5DoRVn&25zX#UmrNzCCJ(GAdDZ|X{FoD}G-@Nh?Hc-+syfQcisxpfp*9a#A?4S}qA+RD0HL&w(FfLNKjV;2$j&Us_E(m!CZlQqF3yNG#^5vU5}cEB1>Xb~L7P??t3#95C|GOugAB;R*9Rgl(57J+#)i>@YkQ-%D9-Np=XIbWTdXw}hWb%yHbyxlKTtI8d_9N7k9=0jRlL?bpy;5pZVu{gS}_UnY%vCfRcp2?8#aaWj@8h$)Z7}VJOKYFV9e#^bitTECyf(L8{I~^$47#-T+5KC!uxuSsx6@_4lvsks}6r9lx7h}Zu-QN>9&9qB+cvm4Q-E*#UT=TM7_U+50>$>hkY`T4F+|<+4<Q+t|>NhV{=ZHr=oL0(!@EayoeNWlL1)LJ;(QZT_3B9`)~M?wI$AwiC(~6dq`4@LCQMcz_il%8&HgiGa(x3VYz<vm5yjs!@wy6SxDBZX~~CNc`yl#k+Qtc@pv{?0WxZ5k9%Zo0xm^0@C%NP8MPR(?@+pqAW5TV=DJseyGOhuHbyA=(Tm<*dJFW#n0GYZMiYjZl34R>v6wcY?d7chZR`~(Xa{ZcbEKO2unEq(XYU>?-80TiHluSq#P_A4mZ<Mym_d&S_jSsow?j4HeWDco0Ce#BGBNxENz6F!?Vr>XWqLkbC4OT=kr)w4ZhDilM*xQqYWeQacF_2@nL(Gi8kQtC%x!>`ichx9AH54n6Hw*C8qE%U>YI#3+}^Y>d8mS=JH>xWY-ayOe!2<?_H}aC>rsFNI#)1jSL_U<<!4~>P5dB>gpdA!K!SsOjks@7dKBcS@Bx{6oc~+_ZPSv4k-EGg_C}qf2#~sR)X4{G48pRob}`*{1pwE6Ni=gV0);~zlPN$=IjsfQENF$O9YgP0;^BkoL_JD3$H2Qgh)Mfwgep;m|40y%C%C4q3X-MxV9JJ2Yz`K6$5oa`>JY2FCuNYe?2ybzu0dXwMOAyZRzj9coAu)`M_YNKM<@C;n}J1Sg(kNuP(Czt&8cU*l3kadAr#vilVu$#HZs`1;0RydV;@hhPm$$b`62Kjce)ydS%8Sr6ym6P7h+|9Zg$9W4fdMJ9si9o*e&GDD`IV3NL>x^<Zw813%-JKWJp$&akQA>RAnuR{EQmPlFnxuxwMo`sx=0iEa-h`BkRjnsO*NZrc=Hm`9qhoJ#q{wQU(`0ox{NIB&8K^=8i72;#@Mm@HMrDLg1>2!`glaM%gLNf+Cl-ppW?z)oksAnp>7^jNn!k?t5nCbpBcU#5)m)aR_qE<?rveo@o%a@)7S7{SQ12%5-w`KK_Snb7?-%y?v6TqnD=qgup@JUT1V8ub`sdw62H^me+(L3TWav^VN#PW~QnE7(%Q%ePI%v@xo!RB2CYt04^YpOAX;uC4ib(immIjL}15xqeUbo$@dx?Cu$cSC=C%XqEybpVHrUopOGGJAReWO^~mO7Y9yr&J<h^-ZOPu{hg1B$FPeL}XWf%bcrHXC*0TlACV&orryv+J2xzVOVKe{Xp5$h_mL-ymjwBkosez}BYEAf9tLfzRoQ=?VkeeP<v@s=zTX=d75l6w>97y~H(0e$5TuMj^r1l+>i;uYtAFP>-zOXiF{QfiTK)v_3mz(jvHNhx;+);;wT`hO<VNT153+zNNeAuY^XegBQ0$%>+7<lNd+IW<}YUmawIfd3_XpPF<xnV0}r}M%?$-<R*mR|9OV0r~1rxWy4ULoN0H!=Y2^wNf0{*Mhjt#}N~{fl}HHvR<pBkezZ)w(pgY&I+e3kbi{NdH-eTF{ofDcW0on<ojEQ`8KdOvrxDec1hIuji3(6CQqGFGAo$$TOjDz)({5)h1F>RR`SNr0*NyU+t|jD}1}(KOWUldOHy7B**)1?lqaY++#l;^x(<fQdH)`aEGS!OD-8{0^Jq3jXe@Y^iQl(vx;RZjngabxS-Nm6JmE6{DpvUe0Wd}S*)q&=OU0~!UF-Kk1H7y^Sai`sj9vvqCy}9(K@g1e?Z&)S}z3@G`w%)4N|Scjf|$BgSA=HvGQpkPlimmv>bQ`XLkkWHg&%SwKA~r!z?}r>pWtpDNa+g<Ixc+cp?N{L373D%#npiM_=eJL}Ev_^ZE4-sJ<MF4WN)nv@<v(dh9N$PM>0)8#*Zcq{nt%TRbIi!Z<zwB1kj02gd1TP!ycyq-aiNtDc$zf2fil7#|%3yTB?dmnTG<8uQ7c2=r@brAxbKdzs|Ej)OBITug~dPv}0e<E;RK*a34RkD0$1<QYeIc~+t`JbE>4v{hZ}Xz{k#j=caW77*44Nz{Ny`hC1XMjo;P<}&`r3%ZgM27RAtQlkLg>}X21Dd@i+kE(=bI}ejAa*Vbe##H}usy7nWc+y;wUwS731=1Em`=x<^8P%(u7>wh)mHvRw($)T`9YKx)6Hp~LUUZz*461nM^P2+9DX!OmXb@?IaI;+WmI>g63do$4IcuT{QL%WKVGyhS@3c#vkq}2tK<Lp(p|45xIIpKn9w<6|R1pa?EF`W=JjI%;?#dS9;oW__vGM2SY!)sI@j@&_trc@tF4qvbX=(zHL<nD1voOT^@UnK|;lN<iZId<uI3_|9@9Qmp0gsnO45Ft?RY_c>*Gon5*M&*oin8fA9CY3hV`Kv|W~egW_)5^8K_<B=y>0cvx8<W&QMax~jcd)u8xVq?`AZRbDo8VW&OrvdU;m%C04gInThVmA5w&$UJbR+pUS3%?D8II)i%?C^XXMHUWkoL;qtz5H7|AY-=zdiVCVi^L8ug;)g6i2Mn*Uic_(F>Ow8GuoUs)o%0Qw-74^F`Q|3Z;|7$O*G3(6D8y&FNV)mCa<POd{vW@PU{XMSDbg|GAZiL|bzh3}i;hKL)S^l->{)Gwnh|2ELNiX~)?s6-5KBvUUUGk^X5!z3)OP{u=kJ%m^d!1}nL(WMTybOwe(hJ0>A7jygFPyCV@@ROXBCdL$6Bs1p!VupYJ(wE08k(Q*2wXI3dd9a*4EW+4b;_4*AdXY7qnvG%4k^?}r4S_jkF2Vwlo7puw)KlUq;4g47bqqFhE+NAtJOpGk>_DA32~*w&#yRYU{Buq_h*Ss1h1trGZ6N!Hm04vV_I%1sO|FuYG)k)kUj8u=&^qYU0#@-rFJY_bh%v|38wM}YCx#f<=+03kCHk^Xg=)nSldunrcG5zl*xRfijimkxba7R`tda4uWN8$Hy4dM&aZS49kIe4dV&ImR0l`_-B%JXYA-Hw)vq7y9*Ee|wZS@nQkSB@fI(l+PTq3HSb4!J9MtFnN*U+c8yK6i74v$B6nKQhAMj(Yi(?(rwA<dQap!W@2j^wkiahk^|v2it%QJx`EzsD;qZO1ZDt^j~si+i&_qt9~p>Is(H3l|ut=A=9>>X$C&8X2Ib{mNB`W<eO@X#WA6NA&D1ctF*{JJ#DwL2pmsa6e4rx-~Z;$fY!X>~G~<;f!k7&Cq_ht1Tf6+>fDnx#>%;Lc+7m0!&fg^uS3%7|7VbA+ymR^f#KGU7q|b#Xvl`CzagEQ*~2Vq|fkzo!3H7jkrqt@J=m@XFM+$`e^YsI8T-(k_H)o3bDXHAsBDQtoeZ44k{auEl=?2<y&>~M%eAz2+aTA?jkU|PJ|hH98NKgrz{l+t;xSpBoL}YQ4HIKe7$nofk^c+^NIZqtYl=Q=Ec=_kr+0A2Z<T~D!6oAophDBgyt*sU7$J{_Ef3-7U*OI|AHrHIqS~~Cn~h8F~#Gy1uTl=jZ+(gq{6ZPWh<>_Qh%!fPcEvMMSP6@3gQvoXVUJlvAkOHHyHL%o!$l$@mTBv>SfK_Z|s7`c*B?8P~iKDp-rWk@^Q|Yi|`4t!ApB2G(~>8dwB+*q4ULO33SGC34|9E8{a}^xm?L5Z$%<8a!=&^&51j$I&~2hgwA`{V0b5v8KR9~G`iI+>fchK*LEOG>wJ%U{|3K~a;WG+Q_zl}rkl5UY6D)OlkiJ=O^^ja28k!;PoKC{6;@W%puok!$NKRkyXJ5F<Wpy}weNPu+vwEQdn%{g4Hf`Ri|+$dYWMteU_0GyuIX3uzsohER$@LkPY--yWNpzsit7}v`Xd1esuO8YC$Bf#w?L`?6TUGlr@*XS!k7h~F?2!k#RGS2U6}tN91U`T#q03^w}Pa1u{l8G)qkfne>ohpeEADvksWp556{Sq5&1`2W6v`$?HGg%sV0-;R>Mt;Rq4w*v3))T8;ur3mRQKO3EMb|GfdW#c{bj6jeZXm4%bbPuPM@$r}&I$!r=gZ*<UlAle>A|5|(@y?z;4S>V|OF_{pxOZKuo)y;>OVIwyu{g&$Vq1<qN&wpPlp)><hAL4q>L3gF)2&MqcI%-ab1B31&VZ9J)Y<LfnAv?TWJeJ#xW@UsLs%3V;-N>IbI{StBl57iBAoAh_ws`!EoTWw@z{sJ4vp@qKP0c8%CJvzY4(~p8rjMZL^l=}4&H_LO{vD;QX$X$hi7l!n!V7W%kF+CVUMGvlB5!4D-8upT3GI%XF?v-S}qlN?HG6XsXk`_HG`-3mKz^zl*d!>mkW~7cTvV)+%0?3B_FEhoJBu)d!5!2i4`O5>Fz?@0x<`x0J>Wx=B<}=Rc+jtY2vjL9X*MBP|<WM-(7G5C@jmn@GuLkfRKW*qgjChXFra3zm0Y8*&)(woJmR16E^mlUNj_B>^5uQBmOSXJG7yZGl22qxIL%v0pcxdn#%PX|88>MHNq5WW;EtD*Du^l~PPp4{QgSl8+vK*@N>iDLQg4k=XkDk?pwYqdSea<<mp~(#^2|n$0hAR8^RxVE7vU+_7H9sbgxYz5pQzG)mPaT8#r)d$88K|!xzQ2M6-5%3za?DSGrnA|QN@RoN8^#C--Z@+#9Fa_ED(M#-1t&yuB)y(`nGLXU@CTmWlMlc`Khw?@5cEQ!dCo6`#nsI<+h_pLkzdNqf$zb1%uYZuTHq1A@+DzzK)9^i?h3bioN0sk<tA061gykUQVIdVIrAwDUjQ}$mILwdi9k3VJmFbD9VMyvPDgCu-L_}DgiHInjSHYF7;AScfJm^nbltL#0N2sQ8NQY;)_HPinc6O=SR3e!{a|6YU7IvN8nuy=W+|=LVpedCoOg0H8p(s%`m<*z&tP=mIpo7M5{`Thc=oC+dlBe%wr|23up+A7>hFeNh#rQSwr<`KPV0S-aRUk-MeaYKC6J~Jk($x)3hc|Q+T0bCJ%_T{{^?;q!I4spM6=QQ${yS}TmT%Yp1bZ60oPGimFh^>R%O_Sj#0d`2C7eZvqk6g5E%9SHkpFm#kAFvJ<a`1B#^Osx?!;ef@FN}%d`tKv6XK<o_LWU)RSsH|Ecv*bMy+>3N8lW<c?_r!O)fvg81ffd(cPDkn54NMN_QpQZK0(j(|}TZ`5umuw~>@2-cyKLi-kn1N0((M9)=GK5K#U8v?UkcaXK-x`sD9EeHmrkcXfLRn(Lp7%XSh``oaaIRDQnVDXWr$6QWlZVfJp8HFAwA0nICki#V8{5O3JK?w7dIFuEfe2OXs!AUw>LQz&EEO5F=AiptJld^No*mO=df$9})#jAUk^2Lqj4o?E|M2n)zc8UZ7Z&?jdDhL!zQsPL4#9r)PXX1!d6(GyIwh*p$=pt*GI;EQu*+?<Z-5~NJg)CbUt`-*k_AX(ELV?%>T|7l5$nA$<%>FdWA!upZUYL_|ur|y@QAJP6vfWP*tZLZFz9c1^l#d5ABc1srdsd8gSydR0h4J0D3H$6H-CO?Al(EwueNKO?*?0BRq_hfvi-7%Ra*Tgt90rOsu>7_Oxj;aw58S=QASql@>gcLxl1JK}3ET~0IfjcIPa9PjL`eXtZ<r=mir#1BrtqkPaK=ixN{Rsr2ybYQ+Ccc#30*<Z2K>;*%<bp@c;-Z*JM3&7YHWC#Rz-tX|5|(+F*@(r6W}?5oU4WmUO@Zfc4UdwwX=WnAO@q)b2pZ5;PXYHrrJtJm3+M72uBm&@)K*6R3maPB;ckH>v7kOw7g^JqDsznj4$fqu3EDTevKtf1Ui#wc~AiLVeSp+(ZB?^iq1L>IlqOIEg$3Iu#U~Fh^WC8pzR9q>!((sKr%#s9OLbg0JXO=%8hvU*|5^>j>cPoxv>eUL?43!iL6(gwZf#eLIXm`!(?XGpK0-IIFq`Ad5oTX<`x!XuX0M;EENt1KeeJJjmMT$1kutEZ!-m046VMoyPFSu$-yr%m0u8)4x6ZBFLvgGd1a1@i?7_$WCuM@25@sqqUx4@W?g_7$6j3wPdVYHCSF<vZxK{fLb$}*=FHjaSE0DGYm^JdkRS2|TxAu#<J6Tp{D%ovVd&b1QKpW{rLkZa6NtpRAfS<%#~x*Ig8Yklj)P1ySUhY=0m0NOwObXSyr4WFz#SlWUUVew>Q7#=RPcH>X=Sjkocg3V$xW-}=g(+m4zEsNJJHl5rL|g<TW-05u|!z5ayJ29Bh%ja{2{q+`8o?a9N}yLggy+Z)YXXC(_Giwit-F7ye86fDJg3hj|kI&q*&pa%nKV>;^dlY9F(j?t=G!6;h2lF?S|d|8rc)^*t{YYnDYS5#((DhstuNkB;H*peC6!pAy&?iLLU|&-u}E-$3+2o4#m78(@QWOVtO7vw_)s5rv6g*veZj?Y|CpStN0;Gt}}A&37|_=JfPP?Et-{3<J^XJla$-*S@Tw+pW0_VvoQLrE(;FGB@*`*;ZwL3=7uNxB!W=XXrj!c;>Lr4?MQpfevj+7eOAm56x8_59#&IEwhpOaGr3TQRc+%N5<CVMapE}U3%PQ_fp24}x0jmBwzL!!D$ra&EDlBDu!Xu|Miir>W9O<CuHj6^_T$HzRP3xT7a8}ZSubTBAtilt`%8vJLi(3&FheJkU%P;oAmbuHAW&LjhJInSBFn91FUEBX+C?-e4Ot#1(dwH!!_~prEXeRN)ck&z1k9te=y1w8x2#l0PV!b?nlcc}!%a;8T3EohApFr>+&C*747COC&G^Vz$>JeeAEGk)215o7x7f@)Ej5=DWz|Ek)=I+Q*PH44pTcd=XNb#0sF<P@K0v6{L8)wIg@Zu6*5;_~Q)WHC;_k{L4D8|5+2xIzt|E3X+%{41J4|bv`A@iq#oPT=B_gLdE@-1Hg@vnE2c500(T+{#SdJ0VE>kl#JHrFF%Y3*Tx;Er7mD_77)~;p`iyG3+;v(ux6h_C1w0(m&Y1uMU^7zpyjRhmMe#Jf-&#W}N`rFd|Mc>g<EbJ~uXgy+%t$Bg*XM!Vp_|D~QboCwtLSffv1&4@l{K`~pt1=FHW4(P_^l;6+vVrTz{X4t(^28_as}Kt3@R_~DCL|%&3U<iXfcANL)<dlHLWc4|eCeTs53w8lX+xzC)JEVWpf1S%q_2eeRX4jq9*up$;Xy<_lZSW^B{P@&kAt<b=9)ZrAfX%sQJ5fC<x7JZqDhdrYPQ}{fH7dJwm7%iys>h!3h$EbA{#v-P@VP|c~yeZu+V`%RlVSj;GdXeBtHdd^LWwaTZeEbTj6AIFGKd4^LOr!;10g!$0)@I^>@M)!WE?*I5&X`Tm6zCJGJ8QB;h?cJpfmT2{j1ZvWR;ssq7C9lVTGeH#`@2V=ku4e1X109Lrx<4G*GVS&(ZXq%Tzx>hc=Tq(BJ;S>tAE2g3<r{k{F%4Vm~^w&8c?MUb6CAL@l~tD~<M+NNymZy2@0?_R4YiYtLFun*}(Nr{ox={ATHbTGq$p}yOJ4JoUJYNpBDTM>PV50?oFo@)eo-zSF4{_llCz@1GcbjR09`NV)^bl+=8ShM@BxYY+&RlUMC2n^qFeQaq&On@v5OyDKHjlfAa4EA;ad*Z?pg1tOC<+u(&C}wcAB#=yYgjk0xGK<C|S0B<xPbwEiR^_FPE8~E_hX__|{PJ%c(XX)vu5>5N9BJH-C3QbsWB7sBPQuH0{HltEpMMMvu~u%Z+~+zBngF<4ToAY3aIAYn9D_;b55vo(G${GJ;k$w{;ZYy0Np2h?<<lxMdVg4R57Qfi*bJ}?o6ZJT@03VF@@=N4Z@o=ctKJ7o@fR(EE4tb>{|9b^z#3=O%MhTK4cshoI6hjK`a6&N!HjT|XD$b1@$m82-qOk;)s`Zg8`sVf8x&PaMVxMh5WVVy_32tXM%nP0o2woRa(HsU_HJF9-Voe8i|wqUC2f^J7$dZ#_Jwa8_895fX1r*`5i*Vh4HqCi-k$S@`F|`?;5EBf1J()I2V@hJ<x=~E+`F^Qm|W<mzG)v8wmy5!$W5uoHgOkgWo_|3)Za*ZSBexN;B@WK6uj&>dmx291r1%QJ9;(VLEd)je<=Mi%EnZ>JK(JdKW6c3NUw$~1dX5`wb(ZmR`UAmfTt`+4yFpe5$%}H-BpzmYMuaZL3XwxJ+v2d;d#ucxRE|)LcvMBIBrXSuLcAsDC?uBrXRYVTzY){mu1A-pNvopuwro%=@ImV7du{f2fK#TYw7X?p}_B>`E@o|G@$yhC@2U7!D@H^+!uoumA#3$#cP@+lRnm`LlpVrD^qfZt6c$?K{BU$wk2GDZ%`9Q-VLobyMvD<vM6G=k-3c@yqKgEr5?_jR1d@F=6=DITQSd8G~lxHIG4KjedKJZc>Uj#7%2`ds<CuH?^ak^h78fm|2oHlqMy8(9UqBRnuecjz(PfE3r6dg{B0_^TwKS&Nngd7O+0<jF(jng5I9dAp|_U+K1Y!1b`v{oQ(RNM$5QA`aJxAPu3AixY;~ihK-(?|AEKT-)chNF3p-b>MP?0-%bPV;Tv^G5^t|?XGDK1f?FIY6g9*7OpY{HCZ4|0Ih%&dK8&qcnp6%kFo0VH0<I-7Z4@8o5=L?o$M!WNaG}D0)sBS|XUWWr;>&{-Ojq?aZ#n3~EL+_$9y>N@aC%i&P9a4j;wpY-vb4u<Mx^zXrfP0`zt>5KuK;h7M({VLXp4k*DQZXL;r6J~@rMj`cko7l1TQG9Qe5VMb`;%n~hFy$OQn9MC^D(t4pUYy^ToWTSl3my^r51~=*p6D;;Uil&w$R0|*Ev>P7-?9Zt%qh8QH$8}wbc4v4B)Pon&F@}+8Sf=fWGG`XT4%CjHn~DUcHaHK%nG9n@t-BF@0d2-*1TZt~BMCh5>}tbETqMn7KnKS({_rCNoI2rq?O-wRI93GLG3qw0!>;_yw4Kw4K-LJT%DMv)punK*Z09lp}c%KsURjY|8suCk1(nRQBAPB=&h*;Ns>dHC8w&BESgjD9oEfv|YI_v?^3qQ<qP>?q(!=XbRL7PF~JMo=~JM3Z1LD=h$m<Y|nMzO}H50Sm?Edj$R6W3ySqT+5D<daj$PDMl&KZC&|TW3P-N+jWR+~SSeAS3DlR`;05F#HjN{hLdptN@iS3LMbAR}?U$puWt5V$Bua{VTblU%DR@B(D+Nk*jr7~X{O?&3!Ep1T3YPkhe>hi6t`$Z|z2f@SG!QLgOW1)XsccZKUns%RbmuTJG_FoL1eifPh6-%dk03(B7*tM2<XR(Wq;+DJ;{;-?{)9p3d9|MN8aN(6OvN_9i7wE?s+qch8r2uiba7z~A5l(I%pHRpqZ$r(g{{7u8FtDqeUW=zU4}EvYz4s3aG&Y7rYy&MCDSaVt3;jC(L|ra;t<1CDs(u^COV(W41y+W%GM@Ee9kJ2T|NiZEKl_C(|d2StTb6!Ez++qu_@AJ%*(U%K}}Z48>R+P2t?8v$+`|%LXapjDIu*Nv@EGnPjp_2Aao-U(P>hp3u*425%29OB4fd37m+iE{+24wA-#xEI(@hPj8aBrdn`37I{zwWPJV@x%?F|&suP3UQIYs`-}HDQI;_@Fd5<Abp_-yC5Nknl4pj+pM66j-!4{lqz>)$joy^Wn_c1oCNcionwn7YrUHH&m9L5A$B;eYCvQ{w@`TfB&SK})_CA(caxfU}`-xg3*mIf=bP{zOy8IZt+sXG>M01ANp+<RZ<y7<s+4{xJ1Gf-`0mZhq56KB(MJ0xSp6&HJQB-_NWat5Ig4G|8-=7ED=T27NRE#UppbAT$Y>V8|;NW{2pt;C*xE<N%ne-koEuf#_Tz&cT->5lFGL|sQH>i0xZp&Ui&Qrf<ga1m$tX5cWqf6{oeiOQn?W@}Oe8|#k`$W1>|yRsDav;Ivj=2s+z)qGgH%?^z^*kjCaHK}iibEnJnk`!oh6~pupg=hdhbf()B({P;FPc8bt`W*$%yi~J&#VV=*rO*CM&eN>J`GPR0DIy4DYN-r4V>m!x?KJB0*>F53iBwCoN-AUnA*f>qn54^;iWPrFn<<=9R&N-?t+)n>(z{Z{8(7(?ags<BO%l&N>{7v#R&$g_=-bH@+R)qFQL~{V9wIpJXu6^fWUj-jE;~_-4oQP^d@To*?1;Y$6BomJyFyg51Q9Z*5`1Hl4~7jHtG1qit}9=d{-VWmj${Q#P*_=C^jWPEDbt$NP3<L5SsEGXG})VK3P>jD3|V+U;!8D2Q}S%4#^J9_&Fk`F8;Ahx6rtH}kSV>k)CfhNlSfmGb9(uu2<V<Y8{QVkcnwt`XZReE9b;RGo}a|j3;x%;6~{sR+DlXTIg(Q0=RTU5zkn3}&m*9!xo}o&PjYMlcWl7aQ*-1wkGrKptLHz3SbHDtq$@evG>vcH)`SX|e#&W$g^N$S8Q(ibBCrX0k{OJVp9y32m_4pwos7zUGIw>0)`hd$e(~`-g_Gus`t|6hW@PWmY*#bzq*{exFtwIu?q8M@Uo&|ZNlP%2X34pCmlyO=oZhA8;3fSU8rN!kw686Q2cp9(X;lQ2I3P^Xh*keVGM$WcmeTG}6FJpkO{Dkm4Qs)H62bJN2po`URYoezaL~m%()m7vGZW8Yu9vq7oKQJfcRs-o$EeltVkn<N%9%smVB$W7;V3V9cK2O{UxT2?hL(A;D%qa)2a+#yZfok3h_&Q@T~6(Cr2j9Rh14o=qWqg9i|wi;o_Ibf4!CA`cyb>CN8`9$71Hjfq&x%pQ>V)PYW7FMWZr0yfZd1_vzIwgDu*Xi4)p{yk|}=_-FrrL*ah@L13o#aEhSLp=doFd7^V5Q@mRvU6gLGa{}rQ$5@e^d-2qw+S*tp?=SNCi%oH!}Rev5j7e6`oK0QRF9zXgr%`S5}zI2r@)ND=Gp9ZO!!M4me80%JgTb$@ABV@~bvn?Stb%hthd3AAu05Y72SgC|bosLe%X)rs?t*uolfE6ic-i9yckM4E7DY6+updw68YnZ4*!`D_DcdOTi<}RUG&;&H4`Cz+OCvDp(M1$Pb*pRv4Y-kX8`EdsJ+J=0!bl5EQ17u1FxLAzuFwxm6yj6ZOM=P$k4hc~tr1>6Z8MQZvriDEn=5+c34{Z9`fbUp!$TRyVk}(j^(4Nyz{1J*@Oh~}jNJeyd%zcd|VyPXm@Z)0vU}XzLHWkABL2Y?F{aUkPXw{g7|2JzsD*UkrsENUNEBV`WhbDPadGX*CMWhf3>W@w&6R1m696`RyGIs<x-jNczOH&ik>b;IiCD888Q}OJ|%bclCYy`;@jb|W=-nL0c5Gw;8DQ4uF23&fBSfum|D_g0A2eLGTN%X(ii|yI7gCz|hWrsQ1M*;%88JN^AM{o8lxy7%eb(%UyCrs=~=<E$$_62nf9s83v!!w#i!j~#F08rDP5sOWdu-uyuJX2tQP`(w@)*%YGX)2vBycawtGNeWY=AvP0PK3i*jr+gCgx>3tPaman$H3KJu2=&@<eC2hOBP&OG&vN&<<&4u_}~EvvS~342}d0R$#ohEn5s}}V3#-GFjxNDUnTj$HGc#(F7tpBN0+_3;HlFyC(W9!72%lx9dF3T%i`EPvhc4~9udGBr>5iMiVYRatw4^v3`=?2<H!4|rwa=pX8#vyD7Kem2-;U$;SPiBs$sSE9jSwPXM~y^q-(SAwxT7WLL3QB7$CaTP-}M=?pB9S_qDz8I9Etnpg4PmPSzA`>U^PaGdN1@O}D{d+!}1?jll;AEsuc`Ej-EKr8CfqXxNU2pD>S@tzNQ)=?ZKhwXd&sNQkCbeJ4Vw4l12BM3q7?H4qOi2eLWFN5mRUj#-%E&?1XhY92NTu3pe}o?hmkZXk!avj=pKCqfj1*zOT?!lkiIKhOH-sIx^I!rh9Dp)msMIAaOQJ6HOe5TTyFC;XKD>t&f}bTd(C#k%$@@;gN{MHd$8nW`Fx2*>rmZ@+P9Ya^hv9{F&ku>*c+K)r@LI(6@;(H(J>VqgrzdBM_iD1(GI2f-o_5U;^uh5kCQ><bM*J<lLjkcfwq<Xj*UzvlH|IxG1xWWN>ERREPfV3YWXTHq7YceG8PI_NKHv7HfGH6*npy2{hGv%<)`XG2${XM-!!|6l!spWCq0o(iw@LpM-)6)g1ZHd?V#!-&Z|lDPn?2bvQMP!!53!#Rsn-hvE3H@{Na0k_X(w%!F)D^$^x8GmKv&Y4EHZxklT@&Y1_f(t4^rQp)XB;$vsXy$&c4+<4ar61T)TMJzbC30jccD#0x+m+#zd3#8fM0+p~i-()GCFtJA(l3!R{Q`v+4Bcf&g|IoG0MGN`2OzAWYiV<lThLzixGaxpO5?J0#$x>kbkrfhB3)~PNJ!3RR~dD9SVk(8SmyC!D61f=kDX_#6$li^vUq4_;A^*R!-&&X%X|q<E~(KE^~1#D+E-4xYSVMt{Op&M)0Xq#uW))gI9lC=qJ7cvJ2#}eXp=bmu6KE;7s;xmJ#GsWuJvt#9uVHRWV-i^B;ks&hB3EU3+hP4E^(NIUIv%2Xp#;|9D?I3I?a(e3_`!-CLIz3ZG^3kN+M$wyIdV0PT|zTGDFoQ@(PU0p}(Ac8Q9?@a`IBV(~mp3Gl@+F5+HblM~iAca;b+$x}foKb58GdKQAB|HiE|sV)qNApo4dCh1Ch8aNRc&U9A7tnKyRZ!jyB*>Ss1NI}%>jM<D)B87X<V9pXV5M~^$a=E6+gPnK@UeAQ&4Jm9Pnv12ND%*>laET;4)D!bch-Gz$EMbLohJq${_8Y2Z%q!FOrb128DsY;I`o8Fj&^)79lP`tV*BBD_N`B|&oS(k*B+yF>Hp3%z+%8fuFpI``ab#yq|Ud<mXLn?Ne3_EhG0}xXEu}9Z(Lr>}#!aGTS6~T-`ip&Ko{0V6gW!;`t^ERS4dc2)eJ+KW{!DsnfFbPaO*twc>{nY6C#W|K<!E~P=tlM({jI`;}#8axb3CV`lt3ONk6ekkold4s5Gtrj;HkrfOW)b!gD#<Zi0>1Coee(+yV?RD@w3w>f#1uYWJBAZi{R!{+_~5clj=*uI>N5r)su7zDi#j8;fTX0uQMGx|(0g=qJrcr&pc;X=x$h||iB%cl)F*)WauMix9m+n*%cp4oIhjO3CytbJu0bhGc%c|C#aJzhaR3g9qZ95voYB(DY0F)(nX*&iHJ2aIB<c8J3&k2$yGZ?tdnAcDVC7lMz6q;-T)WJ=<*rR6-cx2=MJ{b`f&_`&4!cx}HOML%TwSUGnutB}0_ZOy_RHGxOk6g*KL)G$wuS9V<3Ykh<HGn#5n1qdnyE#TTsxkxo94Pg`LUexk)O}`Js5XDwC54Pi!LNdQj!lFwG%@l*d$GmZzEeXf6#V7zKu!AW00A*bpJBm!uf~;2lLwoFP~u)Wd;zc`$GRz)p#?1_>;o~6_wKUg7Y3y1fcCJ!KwhvpzwtEkJurw3aww_eF4A!T)L}Fy1x~P{mfdR?kL!JkwT*7f=TKUWrBG^TrVR#>LN;wi&-MEM|;F_y<*MjCRuat$0HQn-v8af3-E~X4<Rwi6fjh@454AZ-GQ-(h-oC>wNK7Z`^T~*9G0|UGMptuKv5HNTv*uqp*S=p_}I>iyHiFJQc{~oWsIXcKj6X}h5>RqBV>R9B^Z>By$wfJIaH-WY7@CB!@%-IM)nw$JerN>%|3DErN^oxe_c|aS(9C#o1zThx29Wd`dSioT0L*BaxOpimLg0h2cY?QXATX=5b_?3D%%UlHfr8JAz>o9j@gC{kkPoH<+=VqtD~hI9?eL)GFoB*5{DdBoO3mr!`xo5ITipS38R_%T5v?Typb;EpYX!7c{~q@AX}mcYldc35o~)U(kG^5%p0BNOpiu}Ply<AC0yb{L8|a~ax<mbE?840ysBd2!w+|y7Xd5cWu(SH#JiuKef(kTC^Mega$ZrM3P1r#QW}fV9S?O@{#T;<!b^7sb~K`?0`UiehEN5-^z;;)?*Z9=PRAzbstLlAQI4l&aDySQwx0%-LGs3eoV%~yaeA>YbfCN4Eqw22o<XmANo}NP$lv!*B5?U?6i1~Qq+|bFeym5hcqZH7@7`rxi009;csr3xCbmVrKjrfRjEECKqGe8QLAr5p{ke-uF-u4;w=`*vNs0Ax>_0Z8&!N(jwV5jhl%D^GIhnt$=NsSf0z3dM;ecdZ=_;No6@Vi-`jCLs^drkhQjzZs`5*7Q&+CPlUtA-HhA%8LhdVc?Xy0*Xn|8($c|7oAFeF}4kqu&|YL1!%Oa28rXfQfta$)4k#40A`koFC2_Z*xF1XzjSuxFkn@pVDSVyrqRdf&EdQyh`eZ3MN-^ayH`k&^T;EzCf`Uo&cJQ1k0`5-MdM93r^U!YnMa-Ny<}_5Z%U=|y(~aq3a~5nO`5%lTr|YHzlCK-Zbi;(=jQ!o*YPll53^NFcW{=W_KW8La%u^3Jcb;gAuAov~k>%bD?=7TAPemgIR}DX0#~!8sZc9d;1Jz0zHKXxr8Tmuv!_Lop*=#VIJ`Fg|minu2XVDR<rCqXj;*|50wWlm-85HY&0fR%01xn=;lU-vz~S53c`sc)=w#h|F&Pt=&X^gABu`vxK4?oy&Ok2MIj?|2;gk;-&AEAF!q^sI$ol$Kj_BYp#w9=XW{-aF-SSF*4`Bfdym<eplCrWMu+_2ai{7Hk1$Uq!E9zFg$w~fCwh0l7vMXD9a@jKHG}(o7S~!%)u3V6i-`Xj7)1NG^(t$@Jk>T7|(uZRSua_G@4$5`S4UON4;-=)Cl1&La7WC+nJBkmsw7u<8r9hj;Yke{!&_UG1sB&?Oz#o&s>&W+>655d}QjLmc6ra)&IpLoJbwi=YZ|QGx{}jq0uYaLD}%OcM}mQGWK8O%Z}5(_qXu-ulVs%+3x0sT|rC&-x(L5i@`4FJAWF0Kd~nU6Yxcotc!SDSW1l8dKgPOcM?QCykzZDHRiXD9M1>?jkrx7og*jkz<^eZ_6S1MiGjl(K#ogf+ZRuztL>tUCNM(`xE%Ua!<HsOLM2JO#_37-GT4nlE8*02jpxH4!(eedl>kq25AYn+Q?z}vmE4j*>#HGG{m_^^ep)#QLhM;vsGap|eM(I*ymDi|{L^f?kvtWea&Blq9~q@*b?ShiDo})~%!fhuOBSo@@-bD8rFFy#IQpkjy(T6kwM~dRFX%*j0D=_p0l|jxjxp)hL;(s&BiRI4vxHg!vXZs@9O|eQK{UzIkgs|Q=rjCJwF8m(F$D659+;1(0FVav`_C4&Xaey!2K<ET%4Eo@6#ttlW-0|6)B7hp8zVb4f(tz7{e&T4N#|>xNN4V)N<QmMUZIVSf?8z#VZ;5<eB?3=x$=W)o#`%s+kRG&qr!0sxON-gWK7@GWsei|AFptO04OeL+kpS>u1u~`84H!GZA0$dQlJ_m3^@53{svHYr}L{uQDi9<%U|~w$A3Qqrj>YdrFr?+Vgp;)_`o}qh$}}%#YQ+W7NQ*9_7;4;m4Bnc%Qm@qN{3~}A$Egv5Pg?S;ZKmQePOH)d@Lwq3whreGJW#Xv^2+daSQi~__;`jFI9L@T1gh!D)^S<wVFRDn4li!>9BWU-q*y)f2FBToP#hbvm!p?K52S#o*)pB!tbC3Xl8n0%fP(j=0t9mge9Ov<=9C=Z^v>9;SklrbJXZ7-1v9Nq$#7eF6TSo&WfL~gsCO;aXTc{foue!4sNm`i_z6#&S&bF%sO*`SbO%EA=*Cj&u`$XNIV65fk+|)!U_}+Aij?3Vd3{4-}^rlykenGm>&l~L=k(~0`=PB$=K^pmG^_XJ|TN0&^ybRQ||TeUCM$+y9Iqu`jFSsr-5~0!1i3vlmdRqae_(!UqMx>y8<sy>+vc52_N(1W%Rk<&R4-oDBtscI2GD0C6^`AcY*b-=Es!hGwHjROURS?ty}htN$>U`U8>GBj2pAv_T-+qJlnu$>URay{k=?gj&mTpC+u^K81L(mXXWmEQS>HtgBkw7<~<+Avd7&nhC-QsB6&iZ)D;1r)9x#JJdehGVa>Dmxf#qoB6-5cK7|Ooh2EZbi<^1)<l(sz`ITfctKE1*n}VJw!_+`NU2;;y>5gzie|;ybf@H&WeP*+Y?vs)&NfV!C@^I99s^$c!`|eIWZsK{O5?^nx*kI<_UMeq?2HDj&XP>QCJR%xZ@BEv`wND-v9vb<c?&x|}@5sc3#hvAHG-!I2V|R4fnfQWKl{(YBuKoVxv1I&U-<Nj_97}c;N*qUoUC#1C^yTe)z8M)l_FQ|z%cQm(KT$p5CoTjoc;l5!*^24Mut$1+L>T$uM$afQ!$38;W*!O_3r1=|ehrRUZP=o5ZUmMekbqivbx~Wv1L91iZ$fd@^0*N`pPOP~Q5_bNp*lQ9q6Pmcx>X)pS0=|~u78&_ssp8wY#ac3(78&&bF<E_R`){f`ab}by#Ticd1ptCk?M`Hj>Hn(aUSe8x0~@Rwzg6rFewt)M3|X+_{^;0e3?vfYB>TtGs>vFhRokb8HM1>wnU7R-q(HM*5q476I?ZWt_lt4Hd11txf1Eiwy`U(oU-*K@&Vv;86#y=4!6SJ>FsbzHPifATC9w{Z}lNy5aAD}qIl~WR*Rp)@p8oZa8fAFM(>;9fu?N)t0Y)nJp`img?WvnN9d{-4HJyIgZEFiJ{8;DAaxE@H*Fdp2h9AZ5Jno_;C$A(24w!;_3GMf7|jk#;Ch^E4Z04G>2d;)2<(|HYnee<g3VFgpz%1kIH1h8^z~Xg`&@_B7q+wX0i<sP3Q`?BN6=8HrUMXCh-W3eg=7o;2Y8NTjw7rzhDM_%F$u(IEqlMVwG6E|<?)fysw~}rfk%<Glv1XYQe>1n?d^!G-CsPwUweUPhy&XLvI7fan;~X}$W>G%?6jzn&J1BOVMGIF%&G5Ob*Z>f5mi~P>S5&TVZE@)LMP4J#Ui31sbbr=?SfxXmd4vl;~7`htk{NQ8ju+oS{)8stQwgZ^>B3X%#8~B(Ha`3;$3ST&Bo=z@ur2&n8(<3q-t-LWr{#(9Hhw+X;a3946JoyV<XB`D}CF@yeWhq|HggZn9J7K)Iqr4<Lc{|96e)RR^2TB03+$ecJ9G6gmHepY*n{xl0WR!F(o|Ha*EPgL<WeFi8(Sc(2!~{#iBZXw$u^|J#HAe)gf%MBYbXf<#V!|OXlsjFI$A&c-y^iGP?HV_s}`yS+;gEHB2WljR;+ks)n58IubWKUMHjXgU&^F|IYG3hq~@C%D5X@<xA+CJzC&>>7cvR2w%hZc4dWy4I%jK@}D>AlW^a2|L#F{ZTQc*^M;j+3e3hvy8yv$T*xQnM5Enb58ISL?PAKbCTV1N_WJNagMr6uYTnaIesP%{%I9PT*Di>_0cp_C$>m~Bj40#aV8CQXA~G&K*w|3LxHNcz0)@^53q{-bM4>q+2#z^1nF<m}KtSMdm_Q(z5=?><X=YlPiJcJ{Q#llS$5wR8Ip{uaINFK8+!6qSY}8s24k9#Igsqd|aj*E1C6xT6**vy??cNw$ujqIsE>@kpAK{R$BOKXx?w-HQzIWD8cO?0J$iFX-|KBYex9zF9g!aXz(=>S|nsA~2#rNE?bN$>(ZFOS^c0NLv%|G|QwMSm|#v9syZ5ZQ&`_kXS<>rr2w^^?HF8P2&3H4b<cTc~cd&~a#v9t8|@jbcSZ{3TKcVs2EQ}5`aZaa7Fo`dhfmyzAyJFoA{FuybO*OkowJhDf3Z=-XNAv-8bG93t+_x-o`eoj98x6e8F?Cvr?e;Q?!-~HCLxAyvTklnGu_|Ta>KDg{$E_9NeL&}xgV#|)d?J>7oUxyGzT?pHqs6ULbd;2})*!i4Hj^6Ka?}jnxL?Eo8hXIBVH@~>v+pS-6Y^$N@vtx=#6$;t>EIT^4Y$?G9|9LmNjtgf=#xkeQ3q+~JBr*9=Ix(G?PK|_-P?!!7XKp^d7MH+CE%B&{$WcDbqg2N18KP>9O_3&nWW)rN;U1(cCi79JCKw<Om7BlHIGhc$fI2`@MTe?JBqSh^iHXIo5(gV=l59Yh1rwJ}&4B~w7Gp&kTwsDasud*0!Lu1VNiw#Mie0o5ts`O?7)OYzWMP;I&f)@v3knP(1?V^!={Ub&4HlxXp~8j=5)wLPzz|{XS`$N+Xeu3LNm-!H1PEl6Y)Uqh;sHciB^@3e5+J22ls~io?RHSEV~;KEx3hE1n6_+%TmiDgq-6cN&lj~pI+tC6TxQ3fOZgasao^>RsyaBxkYAMR<mDKASOL3^G-4XPhHuv+J_(YEsS|U0kjzPvu|zG}cTtPFw6eu2lE_#@hN||)Wge_U!hK4s0a++83JM8fQosTnz$TFbOd3+a2vk30C>~&f5=a7IPC`a4Atn|`fe44Af)AvCgXHy2hZBH9Bc%jThYBo+@DUR7@hH()EFFx9MgvF#0uCTGz%3vjG?xyh!UDzv(;y!SZ6rnzj?a65FdlgAR=UiHX5#_^`IuNfGWY-?@o+967S0EU1<U5Mv0ykSLo^?p4$KGSk)goh$z<>#C)45nJuD#{9~zNQ#)AQ3VWQax(Oe>!c-k_&<j3OinG7!7%^407b`~5To=F3#NooRpKmu1$Au$gWQbh$Nx#l4f3ZxMzAUg5zQoKAgIzM#}?DjgA9w2$EI?DO=UIzF<oBDu6)t&e<N8NtvG#^+LX>{bAb#j0Ddf~>N9H3B70C(BHO3C@c*19NkIoW_N8_{FpayYoPUn7jLnb#Ng!dG7Tw)Ock_mlCG?rp34^Pb39QlIrY%j~AdI<dm2f%S>sdm1@nmEPzaEJ|dgGGsX~pc45%DH&a9b!Jx4*_t0XFziKe-*&&)S_bx#Y*x9kc-&40Bo08Jo1t@D-v0jRtq(tX^zS{WYO!!V9hS@vf`OkVI2R?@+#F9w@<OgyKR8Gl?)pv?=qOh@-;d9hBt@WkBR0L=hkb1z?lQpbvg&)68f*aaLf_}Fuen{sL!pvBK+@=30|reMxQJ~`t=>A<RZ2MbN@^#h9GJ)L2(KHryH}m}0!1MBtoyz03{^^~eCa#4x;HskNCS{AqzjS<Ns>BDx~=|LpFuMEEbCbezE`Qyp|^EWFN~N*;j(om9T5-PNaIn}Xf`N~W)rc<MUe%)Pzi0q1_$mrU=38F8&rdZ3lS*%p+5wR3JVH~2o?QM(J=OiWx|G%|BF$PliWMuT;!#6TK~pv6gPd0RjL8EdKG02AZoXFHz$6ADT|^%$n7OF`)ife`_mgsz}7Zc<M(RHlIVExNfIiepd{GUK}l9-qGLOnMnuM>bUZaXW;C%GB1DLJQPzwkgI;x`0+*$JMRBR$h*cD0pZQp;d8r3#MxX2Ai?z?^@ta^5C?ey+Fac>vbMf;TQ47_I={9x_*Evd${4ofdvwky;F4}y1-2OF((do8rktw_GYjl5d*?aA%4^AQ5(a`+Zt|5%;+(W3*zxMWtn6k}B`shv{a}=3B?gd8g9LG*bq|-rspg2U*PKWX9W0%<%WmA+Pjm(wUh{7EiVb3FxPSrW73T>$n>c0(R`rqM(usd8na3*CJR7E7s=weRQ3(e>-&xd{VGea6p^D}ue%Z#QzGe%K7(<#Pd;R<&`tr{uQ(ytiBoH2@B7!iAEMGlswk~x3rc1pU;!@tF-T)Wp5qdY1jCsUah<)Pm#qFhOIqI@Q$^O~rvd4Y74f6#;BRO+1Pv{0PtO)whEWn&Tf-D_U6WKv4h!KeS4J%wSExYm5A=^j!j91~QDayE*wrbfo3=tt+ogH&Z%lv%F!`Fu=Dvp%0sW1B`*)J5?*K{@TOEUXhpcP(qhYho-^=W(paB;l}-p6KL~vZ9KE#Kh32I8Z#CP?d_K9v*saPINQEK$ppKg*1BU_S!@qQJR~bmWG^T(I-WDrb?aJnV5<=sOY8pph6mxfm2adG($XPaVBgQ#m$OZiQl)F>N%qtF$$wPSteqi_Ms6|4M)Sd=qqC{bm#J)i&64Ie^UNS=jd^zVh|sE{400)`^6~bTgPv=nc}(k?iF?r!dCPK9^os$UGetV`xNfH;@`iH;1!pk>6Jqv1cu*k8%Hk;M=dI&G0$us<;)O=S>{JZYa*NsN+fdl9)t{6M&6SdEg%FBH2BHVTfWD(Fh&iP4jH5b7{K+#j_^hQ2ScFk@-gI&4!*{4x3wj|$C2B&4F5IPJUcogjj>%NeXvvGDbmnM#6rD};j&Bi<^~e!>&kBYE~;w>{Uo%GcWMUPyv=uOfj*v@k2=+#7}3B2NdgB+vdB>BKp|ZqX{cPpB0JZ?jcEY$Fqi<vnK2U+j}&<_I?}J@Z%!~LEB3KMgJ;S>v2HCuVHb)Dw~(=7v5tbh!fnCPVWX6|m#8XWh?s?)_|OhSJCC6ZW3$m<WQ>?pjwH`)CWUZNo7N<>kj$@7y_xJ{im1jTA_GL|<ie8dUSE$b=0V-NyTn|C66NC5G?)ZDR3r#e2Qm;DK;k7x4v;qB&9E@=fr$YV09iEHfph!Ofj@qYW#-IiqH5!gjKpfve+dP_22%jqBP7OLtk}igMM(shXojGyxc@V=dC^2<&e(0}L={erA=5E)EIBE$$w^hqiRAc-W@h6eYz|}WFP}f>?Qq^<!jVGnL<0c7+k7p)ez0}szaLZ!3j5q``Trqomyb}LH~rU4qg?qI_7-_3hCN?@&AaWfjZPH|?$ZDy3sOZp{;K2(gm59uz+&BXPy4ez98($Jzsi4=CoTGEgC2bu%2m0Kw<Fk(NlHHH(XorH&Z~EpDmS{@RsPGQ9Ng#LpgP*(Wkr5V5esNzBU9;6dZLQK&V820eY>;YSb=8IwSo{D9+N?~G9PST#BzJf(7U=-92y9X=`f7{VrPAp5gD<`23hpox60r8phpBl%kW{+h)v2jmXNYB3XUNG=4lagTumED64*eD^qQC~O>Whq8&x(#R3u3kWno~h$j@At>9m=8>1Y`m!a+$4zg-NnM{aXO5kcL_)Yhg9)`=ufrGvqqz^D)ZB)WbK@riSN(g{7lOp3%ySS}P(Bs?ArWpzx79lAn(*U7AK2(8Aw<SUHu#og_E;HuQO`<&;-Gs6Z87bqrZs9>mw&?2W{Gtr6A=tM*~?XcAjKjoS*rbr|~%Ecs-$s{Bmf`}N1IazhVcr6WaZF{ba!?YZ?-?oV&NpcMGs9bVVI;xjPRW};;ZQYfutgTpVUhf!*#19y$y!w;}|KE9n8$XSa5;5(#nA~Q?Z&Vej=-(ojLiy&GW9DY*M2yYv5&h>Zp^Ww=aol~lU?+Vk6iLCDvlHnB9S=3Bis?EbH!T~ne<M>ztPu=`;i#&lV^Y$IP@}_bz1c_(V}Yx|>Q1s;jSNWyih>H5-~a$PvA9qW4FUvpSs*4}Y<!VOjCop=hGDo115>dJBClFyQOgq532j_E(fjA%%XaM|bhjP9zhg5)>3%nE@9OF=yLMU`^OK>49%SjD7F15ABr#@UGAZ)yw%0t$C@i8(4U=8$T^;p&Ivk3_=}1zi8UoUQY*_1Sw}#iNm{acyFraQc6%pNpEV5CQDWh~^6LU*R{6%Am$((FtIv@`W4<c99ga?ylDscXPi7uC2-sojFfBn7A8ftXO?5tfiayvbw5ZT@vHTq<lXqw!z<Idbn3dMGYm?2c7u=2)K$=lWw6XfmjQqv@&a79@b3S&K%Sy|fexq53&%H7z%30o_^Mgg(COiHMB`D<?-faowYqx9PhiI{0D^oXNjRK}bk?CGjfE#xCZM8h4jI;bT0=(Q370001!KmZsXCKL(8@n|@jC0U&62jrnh6wJ>g)L11VPw^N9GtekxNPz(m7zly@04#FF#8+16X3%3F41rKxU#zv3KTJ`m52Bg*BkL&xcYf7+HTuc%%$coX`<5>BZ$<YWw(@|FGzv~v2rCN<9Ex_ZA3GUk<UG}vT)!3~e#u|~PX7pPo@PmJG;Fqg&lfCI9E@Q!`?J(z!W{p;rq-e_uaI1`kc#Btgu){%5d<h`p1@#;JekgD6(OTqeuf26+qN8(5&~vHW8=HGkf{eeLH}gXb_K$5WoBtf-AY(Un5krj7Xuu$xzr?;5$ao1No{<<TP>sBp{>eo@gk?mndZ^-L(|Bc_X3iWj<*;xh&<h~03(PX*LF>Oe7>h9b1A?*aK&29ecRkpt)6i0<5zAM>%r{45u*fm&BA3xvNFZFB3EK_POv}}EpWtMhp>`uXoFZRRclf~6k$B+Zo&KH&ow%3e0zrIX>7cn)zv9_<1+nCj58s;4zc1Wdn(8fuRL4M_tNU*N@vn~ahay<r;2jfLj=<A(bo~Xl;-Qu#kbEL&$1O~{r&?6zGK-_ZLCv*To$Dv>AbPVIB#(yucHAK8+z@*f`Vx==%*MuA6oTZQLuHs4}1cExWB?Si4IT^RO$UFR$I+=KX^eBSi!gB!dnn(S|A%bCvv1N#wW#9B68bt#Z#TCET#Qpg3m;CJ6BuJ$TP*M{Y802kb?2EaXLS;Q~p@I4$;6Ga>V13aTtc2B}8oS`%^+2!c<I37>V;<OI=|dE<Z!F_<zX{dcMIz*F<q8;?0DtgdHrUbZ1Hx*F56CR{x<x_g*A`*@OT+F*tMxs;GVH!=%iUsT;Oi@RVPl-0lH(GD_Vf1=*}Uwy3V8uEFNzAA^s}W<oD70p8SZ3$(<w37kq}pU$%BTJ6L8*gv+xu&byO2@Wc-4JuyVDuaj@?*us!lys_(1FO!aUC+Zmv521zd;N0Jt;`{bH5M7TzG56}(EDHG03r{Rvs0pW)MB8Xx9cw?p$&C`Z~~Tov(FU+IE_T&6Ll?j20Tb?vEC>%Vn}3WN=HzM8{s3fLWlP&>84%{aK2f#@!BVWorpZUKBS4HqJOb?PY&Ko%_wceK8+&30vt1qBCdBasDL0UP4VKJ@L8Bj=}qz(bn^;CTp3%xbJka7%7G6u`WB!AaM$YQ=%|_X8rkR-t~gmfilqbblF^(Noe9Y<SY)jMT-RJe<}mOI`H%)-n6>j&_Rqd`u`$I}`*pgx{XCTBtPrb^6uJn_qk$L_wul<6GP%kC(}ErGBq?(%Rc_zRlzi!WC>fWW+>OKB@NPmp)L+K0F@^-im8Pjf7h$DkK76H{DQvh9Y(%|R;rda);GIq*2B|{sX(v}RV9ldHDZ0*5Fs1Zg17%qkw~1}A`0lj99wi7?bO>n478<=;RF?SDbYs*aLZuU`7b-Y)(6m}C|DS;qOce02X}fVqO`Hbr1=D&nm2`EGqVk<VTRx*O@Ys_IQ0OIUig&4V->U7>d%_l(nno#lV~QmUNHTqC>SJs}Pp*3NT0u7ZDw(+7DA10lTp=KN2OtEPZQU!GV*{-ro>Q*!4tR>ZH|m)1sUc9@Lf>=fz;mKmWyuRrnN$fCOh!q;3z~|h)^(=T1gH_kbtVWC>Wa*%x?xKW10v&9FXA~n(8NTQxPr=@#BP8DL7~H@t)ZaKgW1F8RcM`sjS|`UR>Ns-9YAyMVpps24Ke9-TS3KrZUNMyNOSOA^Pl%vREfRv4K;VvxmD4W$boj}H2=DXQ63hWWmb;5vBC@SLO~rJ8>Rw^C?5g@8aXyZmE0-1ne;$G8$)JdfaUSdf4HyC5ZsO}q^1iEV0-%I&l7ncBh!>E^aFOHFbJcP2f$<;$tyZf=l`Ri)Y+V=&>-R#YR1)ZfPw>$;nQ;<{fgV)H-Z)m0v|F6rVRf%c3AZYc4+gp_0J_B6rVR61opL~?7kTFx@rxq3&nli3J*Dm=8a*$(KNm&GvPthR#}(MzZkRQotE~kcjleB@|m6;%@7khP`%L%z%%6}DivY{)|uEFtP{vm<BTiXD$w`hCZ3PaWWTmAv&yAp|K(cP<zE_GLOdVO1X^n?FPBnGCden%%SqJel4Pd?6G#8Qq|-L>;WIxa;ekGr+=*>KrWH)SzvWGiV|HNli;Q&A4+Us{9h}(123Jfw)loZfVa@Uv<k#v$zpYSO;QXnCweyQNcst|s-86jH+$v(5d%+n#-|p~ey$qk6C?6t7CI?o_i1xeRxJjR8lXO4g?1@GpXMp#E#V7%U9XX|P*o}7ybl}i#aiU<_fNCp}kh=^)J7GC9(9;A;Aw64xQqd6Pjko6OGV=CE?qZ@Nbk!fa4hGhl-kAWDCyjl(OlEQd0G>vo%+tjny?j)Cih@>Ub6GJ89uCG?DfGI1sUhX}X=j|tln953DXbmIZ&}vn<z~-fRwCcB+?lgZy9_0MPz_DB*LfQ0pf0uycl;QZ$_-?=XID5O;H@>4BU<+5=QdokhT6&{Q2#e`a9SHW3S52D9zcl?s*7k3wPf*%<Z&e}Xbq@+?4E41l#zL|aU?^$ldW5ek>I}0Kb8QsuYHh2lr1dO8tJy%=l65mcAT!^n~TQ)t9>FE0~m>m6(Us6P5U4gFVc{I(6%9^DzC9>GFY+E{aCa1<fYTb*u0Q!T|MH#+u^_BrR0H277BY#JjJUMN;ij>hYWDK5kLO$69>UoO&(W~29Y>5lHb<gNT4-eTyHg$hgXPoz)SRsi()h*e^rSu0cGrO7mIWr8Ed|geWmHWkxEE??Bg{P+5Mb$y}GVO`+J|gvVCY$p0=!(TM$lveyo=yEH67z=>wXgc_X-(sK_Cg)>Xgykg}Ce7DTT`Ycbk&J9VKtMy2zkP^A8O{eC5PlH5K{;&+M8Ixx_TZhGoDy87V+;a9fyW+4w1C=k?6h%``aN{6_CYV})^?hiXTiSGpJdBgcT!~z;R9!;X<DIe}dy^;2jxa3_CBkzC~=uN-u?;3Fp6^6=GzHJ~f^vTTbPT3in9W?}c$+aPW4qoqFpLDBi@b41CZok2Fv~=tVm=M8V^7)Yf<;ucH6ZtI&Ek7aVGE{yimC+$RD+weE8)XE}#xO`a3`FGk7)q7|Y_X?iL2Nk*&v>yLZLYdB1$G_o^G|srQmg*?ZdoAhGX)xV`>bXSJdcJ#MMdW2Lb0CVMGzy8+5`lJ79gJg;!faRa83+1bZO#JRW14Xn3<tu0|8J_90JG6`}r+h^)>)|nFuNXW0XG4OUw9`*+}3QWYfy!N>zd&Fk)+1wthhBt>1Ko(xkmE82I3lpjL>D4BJP}+FnrJHG)x=Dpi7u<Q%McB|uR8>GzcD1U<Z~+C2=i;Avyju0kWkWcR0bw&1c9FY54sKrFerp0}FS0*~-@+yGM31TD1t{`qql8GiE6PA`rSFs!_|Nv7O;5YZ(a+tEPXOtE-U+t72IDr9NN0v^J?XdN72R^UOrZ~mGx&<0i@OZg<Kn`8hz1rOj=5#(0eW#v0)R6${kHO^@@r?^dSYbbtlCczA1B`I-riIwP}j}6=p$Sas?Q^f!|{@vz_l6`hw&Gl})gTt8ed2AS=#$N6yiE;gVhUR;!@}YC9O=(oaK$Xu<4<IVsfUj>WTHECZDo(qbtL<aRvvz>WXRG2ov+lAKSe&0AHdNg1k6F3vPk+M`sgWJxd5cGCi6bNl-~RvsZc$c<RaIU~(wyTaIa4Iv_>=}%2tt6*j`7(ErK9gzuTD3?0{c(qHkb0qPc{W1KLyiOKUy$h{xb-1-)x2|O9_yw=D#pOUb=;G7OIPw(9P+e^qZ<&3Eir*1U$P$I0Rnbgwb&R!sE|sdSe}9=`}7(z%t=VHGjTRc(YAE+EUh64(ja8()!+4hl2yjM|9K5FGxroBInC*o8s4%;l>s+5wQh!wV$j&3!TjB)Dv7t)<j2)eZ(5{sljU|eSDOKO9bBA6noRzb|kNc%$3FI7>k*&&oAS6vd}4amHA*#1@T)P-MPRYGYxQV{*9?-zD8NgJ~CalSIc2(2~N+gla4|Zta4-xc>zvseHxYK{+DM<>J$+P!3v8ib6xL|%|7m?VNu_$$9vQ4)W4<Ak8!1nplb~+5rAR2>shWL4Y!<1SVA#HO%BA&HAPZ+Gfh!A*=J28Pws;f5yNrDL13Q7evpkp52Z{nXW|2<A|hCuEa8cR^{&}I0S~I#8G0_mqev)7uvmhzb`g^pL!bAZFTfvM1|lp*ctL{d6nxg06P}I~GEzCMsSpX;FZskN5?I2?q|Q;51-hatjhJG;nPIR-atH?fbi?a7jHN4)*TFYic^J-W58uRdJQHMLMIuRmbKnVXiaN3Pp=4OVFpjn^g(;&wI;6wxfq-=)Zl4?zN!WVmP2vFNLp!6()}^BI$s4~X^Orti+JgHBbN95g9A;l`r%1Gscmr+BrFA|rf+3Q69|LVb?C+PPC3(o4KGw|sDB6LQY|22n=>vcUzE>yR9g=Vau+DxDgMU!TWJxO|m*0Y;QaqYNMQHbFzPJ5t>fEbS8ou%L-u&gShO)0ZvNX@CKVTF)_Q)Q+cplh?{?^Xk^uF#GOOtdb#%-&A6AFUHL<GvEOvnf?X<jE|!h>!&jRy!CV08|hAPEbN$P_2(P*dG;0Wa<yjT=!!%C;1RVxA+U>DMuG0wzUlIDQ)}M?QPo0fwK2oIrSNEA^^l6Z+PPQLIw-c++*(Bn#CUHckQ}GnC5EwZsA*$P3CYL7Px!H3Cujbr%A!V{K;C=1{qIC=5rhL?>hfb=shtp_vmr8E&3Bb`Jr_14yIK8l$V&O#=cD>O~)rgecrv^6byE8*AAzh%d#dp5TJr=+n$h7$jO;3A(U@#~r971B1aD`9}R<nj~Xj5bKKI!4+GOny1$*2V2DOsSYh3^?Rto9N(RBZk@Sm(Nfx>4o~1YgFuiui!OxJTA@i+Ef~qVBNm2H{{%PN87qcBb`fNQb1y7PO#)wzKyMs_b-w*g5wVb$g4Qd9NLFzv9P;LSaX+B2EtAqY{cEW1u-h0F!N6=TVIOW}DSb1}9Q^s~0#GLojXHlNs%6J)RiLT&CN%M~lX$68EathCVvUx7YupLyn^2vlrSrEmY0n#4j>fgy!wlu<qx4{wZ&4|DMh=#Pe|BnUw}>#JV{6jJ-SisWptPdWwp*>VqH`LEsu=<+n?y+=Aj0ivMUJgHG&WjM25>J<l8jb_xBpLE9*AR4vTtCLQa}K9Y0XwWBZzD}t5{@b!#zOb8I^>SFZs!`$5P4%g>sP|)u6Q#P~tJFAB;qLksZ~3AiY$B!~Yij0OrTvvB#nL*5Rp^X2oH^V#vjw*OVf)3WmGIYR%w~&|i$3Bd9kvVUGmV8$Hoj9V`CISOS0W#((A7Euh_0aTyF>>_MD1G}(Rs0ejw_f`N54iwrXx@&|-nGbkAcfU%{abT1+{Nw!H*EHsONO-&_$Z$i>Bm^!1$)x$d>0X=eTxrw_ul_Qa%EAg0SnLK|u{YrAPen)J1k%izQ;)pAk#mGGdStobK>+vNPpW4`-3XMHq!0B9bmz3F4hkrB{jYz8`n1TUr8Y(iW7pt^Q?Q&bCssaDpi~O{Ka}C*A>Qyrj<`W2yBID5h+SP+yEeHtGKdtk_5YQQnf%bvMSXhlZGN+0Suz+#&ezV}BO&-9&dI57)z7)pt{Sgi=evTfb-lyCdU23X>JBr*!nIjLHE*aP0W6oBU-J1Bg8>;~wE``TtNNolq!UJyN9Ba5_BvV552hCrsf=+a0LEc?d&LrH7N#FI)80vlbHwm@y84`_cBTZIX4=fG)GT@1Z8p3g8TgfYJaXNkv1pr~c3*RHzXrqFZ>z&K-#@JgwxQs1p)Lth>-s2WvBX7})UYw$b_>&C@mxLf2k*#$|vBjx!vP7V{nKUDZfA4~xe8zZN`rW7&h!@sB@rDyaQUpiUAy^x0U`#2;^jY#9@eE5ZDw5T*a<h`Q`lx9I2)|d_C51-A;p42<#L=8)9N?RL`}9R0{2&dUyw-B;!PPHC7%w456hzm-nr81GSvG0shJ$t0rPP@6*$rc9_=Ph!WMT6n{8K2+Ow5ry@%|Blx&b(X*Kn6nQ!@NL>neM;z_;+gC65W<4{q8_9_%F-O9Co`RI!w7e9kZK^h0j=DXXZ&AEj_DcbhvRmn9k=_tyMyq{C|16k|5~9CRPGRnbdXmYam$B?qeW20!H2Q8X3bSiv5dbEKvrNK8_9@QK4+b-%ghrl(TV>J3T}^CtpD5IGjeJ3Pm9F==;^ag)xf0Br63{{6Lt*bj)_<~0ykmKg_K^0j7cO1ab0?5(dS4H4CELZ#!;vH06`p~=fH4&EWUp&VL%&o7fm7)iCR$EITFQW}P+qbv6D@c%NiQsrY1KIMl5@@gYs%`50qfHf%As|2!Xu2npvl`59WBz%`sgm`1F@Tb-?GF^0YjPIJ!X2srhQ5@q1ljtJ3lIVc)#DQXr)&Z;~$j^H|jOLx>LX@b3DY|73vymnhmLxon;ri|t$A>^BX_9bF4OYP=k;9MMnj}OMZ#1PQ>5FozXt6X&YRRO6Rk5ot?P@szULGI2#84XDr&{r)r>bbX$Vt}4*?Arj?y3c5>LO}((QV2>UJ0Nwh3=$^X7xO~E3;FOMA)%by^o7y-EgZi>K7uk(!P@vqbTfrpUtVOcw9a>gH(A^7SfmKQd;Xz)ZWI`j()@@de6pR?Cq@(cLa%ef>zOhWhRliv_#B6)d$?HWt?BudFp(D2xhGMkTEIKgt60aSTX9X%n4-)4G5ZAb}bzmV$#sr)nvh60Fr$nkBtY~qEJ*NKul_yPBWSmytyKCbW55rpwNoMaC3yd{{zpHp;FW&Yb$-=C0SZ?i0}V*)g|gBw=}S>v#K@V1TLoum)#PO!Y{oBjC}-xH*2wn<_*@|_LdvOI<39So(zo%+n1aM0i6&K(G25J|7JooWE=88D>d(&$7k~i1?;3>K<~JPR}Y@gl{|q8IQFVZsm0}Vl|;|3lCJ4JQB0N(1t3GKLU>?=*mLu}^f}_9W+kR#T4=Ft1WLW%&We$qK~zt!i4!Pi3W!0ZKsh&&3cU&32jI-<LyHovIv-pYLbtd&Xp<z8)KI=3rs?<9El?EGY~oVtQ5_d~l~ay3S&-|9AO)v{H$zM48;FTq$op4y{v76>G|SAOkfKO%Dv@QRKHKJwyLKCNwUdCHiVsL#G@Kt_^lsPE2{G0cuM!~&RhE^HKI%!`jcOEjVt1^ZKz+`~ak|Aqn53l$<+a$T9Mw2n)G4O_T;^-)gdIUbT|lMum_YG-ylSA+wbFY=k`n*FKyR4Vqu_0F7$yCnD{!W*YSCx^U_wze+XlN9)&5QThv>eYrf0}Lv@Pqy?ck>PL@6=5S=GTMBNtPj+8WdWb`z1?FsF$bH5fWvTnJ?2?Z4w^rzK~GfYhp9F)T04?ERXQ6@K_K%F8ENBMv3>tctiF0*@zx+aN<=DH>uOL3QXET6+EP{fsP>;*Z>FtSK&JRmyha>geYE9Jv`4xX1<5^O4^EUZ3D)m(=L;-ZoIJ0yDyCWthbP!Gxq$(|&K>H?#tv9mG8y82k%}NY*BVax7<Q247L*Z`n><CX4s<Oomnuc&<FAA#0jqPE#6Ep=mGXWOl0ciPt#;umESBAy#0soaP)%5;Qnz>KMb}L$MK==)d>+TF*Mo&xZFvFx*nuGLgjBThX?2JvBR97wu2gH{y0P`U}<XbTo#73E?QkpHC32?{#t9MDvSW*N1c4zSAipK##Ffg_8|7UPwEO-GacOXa0Vn(KweE@oKBt_t*Jh`8W!oVN1uy+pLJotFA2w$<s#iaYF!M5@5|CeSsgt^$L;JemiUUs98r_->yP`+tSPAXA`c2$=N<+#Umdpds>$PS>=vFSGxcVck^jDHA{Fs+}$me=?nt;8u!#E?bZgd0C=HE4R|cT&g8RAFop84v6GM}XLOO}E($Yp=E`<ieTv+#UID=K8(^CvpD}RXW=6LmKdcW;(Q7PWNRg|fsdB;LLxJu!65%vqH?KvI_l<o9zpAKXo_&J1FTU_WO1wA+_PW!TUMwHC@av&#)ALXwbzsVY@Ii)PQ7s>Ueu>keo$ij#*(D@e1S8FQPvU)4kJVmn#M1{m;q6lB;wZ6OV*AKymtLcI2T4rfO40Fl3gSfRa%f-E9g!xFP{!~}CUGCoGA1?oO}oxl=Xh4`Hx#k4Zlz)JG1F8@6Bylz|MU4vM(!l<%Y(hcGNd#cPaBw~OYK$fggTyjtSE70o*h3UmSTOSzS@S(x4x^^U=-G*#1?>wib^^_kR)+RD6gB{P4m>`y}gP*U}>WYm7heVO<a3&J<Q#^IGMSbZY%hph|eOro#~{7G}eO^g(#~bqi888ScHIW3#YnWktJT7nE1a+A3D!#zur{9IW&6FRGoBTjNvyHkQvZ$=4OO}fN!QJAUASa;A`NBG$qG4OjmX&l&n-@B^J}WC?9}2tz-l&sT;^9))^Hgh$k@y+$|!}3KHnmBZB`VA(t?5zN|kO)P5RVA6}hM)?jDWkxXLj2IR3pqN_>)5r=VD{soQ|?o~(u$hu_UE6D*!XTKJb6&>Emlh=SLtZhMqxK<!uP$Y2n@_~c*5_;<?G$gPMta=~02c!d;w~hCup)h7{f_ons)&lW-N*e*+UsW^_jFxyvj);PnV)shKq?yhgs^&k(BvN}@PiisICix(U08}WyA!-019+%%q6Rj|_y+bOmVP^?Xi=4NJ8A*@qr(J9{6I+^^O}b31$Rcei>t1-afog&%1<EvRbKbwyn1Hg8l%BYgZg!B6cEbAQM=D&uz3L4Gl6~(uKI>OFQ}7lBkko6h;0~T)YE2_NBOB>+)mc)K=gb>2QtNK&t3PxQFIoaPOb+^*OaJ8MzF<EQ-$0)6j<WLrABK%2s;?dD-qAcSp1)Cw4c9ryD){1djFM}P0&8&HcSPy|K+?;p%E2||Y5eA`^uGii@~58z*Q0sBOV?~WEntPjEKp}KI-MO2HJ$%Ulo33Rxs<Zt&#`guk=Pd)Hmhg_4TfJsj`NKp8ES!nF|1u(Ea_COE+G~pk=-gI-Ei9?f1Wo2LFM1f4h*`CU^{(k^`n7>Vv1r&kSuOO$KhBLE0aX(cMbxaP`r*y$pI2iE{MJ<4jEN5%hN%zI{<zo1Ieyq!cb(cHK5%E2QminIcglRbAuEa>Xw2x4Q>+CN!6*<lYn&2-vmlDj4o!dg(AepX7p<iaxucl7PYXGwf03=oJjVt#pJ;tG%eT3!NKcY=isb14NouiYEYrtJ(J$~&%7qZl{#yE>j-l&0aDr(!^TW(c_1p-=@ObP9-q2@Q1lrkF>rTjFMN@@e%)8gKOjiUVYZK)AV{Q7VYvWBc9GY)LPNo#yT4!aynOLEV5eWLMgBxdlfrM<PJJ_q<-)*DlvrX6v}9)`z;9%*H1kpKnTC7AP=OwxO!DrkeK-dbyr+%y0SNXu(1O+ln9Q~z0S-bFvXI%(5}<%tiD0;)gR(?0=|9iCW%Bat$^!{{74Qu0b0yJdcC|b>CL_q0fx|iseaydmNhYO|#-d+<4`8+(NHQDZ^o0T898N1KYG#`Vx}5OkOzAQYkmjG5A`a!snvel98`jC409fNxEn-<x>5~9I6A)+0kIFNw_Rml2P&!%y@i#h9O&7TVFN}CZ^@x<djC0;SM>ZAB{j@ZZqu;zWA)Uda(KpmOwveBH8>Eaxx*A=406{5fyDOb4O3=!da6)lQ)9O#^p?e5BV2NptzUSplbO+;P()r}V1rJ+1qIzDEg|hO7au<Jx7#UIwODLuP_;=8%J`?mVkSgwr#__9n#CV5sSj}qIq;9cw^RpNs54Y;_*;+fuyY1hA%V9OZ9H%)!VK*ygi$Our=q+!+u+Qj+nBeQ8MeB2)mHXUj39+ojPZn_$XFgBvk3Ce1Dw%Yxw5DKKbDP(2_c~i-Oxv?21~Pu-AEzvg;Sq>*7-Z^4Muj?IC<ddpoPCoQ?Zfb>l;nWgvTb`dB`xg^WQBr(6*K^fj=IcPPWd-p3$G2j<kjM_{m$p&j#OPK(zJ#cAEe+#6hX;BafEaw_W<Alew9cB=F788!;COd0E5rL%<@T5BUa(QT!@$34LAcLz07pMm{0H(R~j12+oP3H)pzCFCE6e$xvpm(XC>MMwbNZ=N)@NGR!A8A;`Yw^efseWh?!c=-9EtrE8nuzl(R7hb|^7T)^vd=mpH4Pa>G8gJrQt-7@#C_!zq;EbYhb`_CB~F`f^b)h*V=~nDK4f!tv8Ogj>k$A$=M!Tj*O)QWrBrXne(j7W|TY-P$FaEqyVLe(!2W=C@0gsYflHp<-C6FK|lI=#1g{Wh(LkmZRzS6pRriLi$CPY)0P23DfeEFp7zTo;>!O;_2)?7T%Bd%i|F=sbX0KME5ZY;{%2*WW+y1Ldn*T{1X<>pTuNF|3~ElLI$=F(e(K;9N$kxPSy<S?E|7NdB{{ca`ZTo{&WT{t=t#-un>K{>V(O|x{6Zh_vby_yyx59sssZ^OpTE*4~vD8Y3EzM&I&=5bM5us<DLNJXB#_Z<57nb8wW>T#j0|n*TUfyDX^#vFe^Cd)}5~iwY?QD6ot)BOkO`2dv*otzkyj9f+2@7lt6ze3BQYY^~qCQF}Irn=aL#VEhsd~QnWpF+Q9@MUr_w!%HB{M_lAJmaio3aYxKmr?$JukIsLtCFGmg5wZRZ~2;?PyJ_i~II0}B>^ko<v>oD_$SeCIrv~t=<alhyrW1ogNBDTN~M<fuy0wOyZB<XV5zcJO!6yr8vm5`4U$K5<}lzJ1RR)i4BK8|}kONNA<RJUQv+C<GIWgQ4*)AvPkyae+h-|8j?c`?Y_*xYR+0?_Z}B>eU^NSyjkk=I!PA-ZNA8yT#NI7}Slw)p8|txz;|&^i@1UEVSORisvkZS#0Fj~U4Gn2_xxKJz=Xoe3y~#H13;<3Z8frpb;a(JyHj1L*KVYdJ>!C3Y3~3upKdx4)C;$&v@KvwEA6{gH8!je`iTdAkdH>oymLde;a|*gcWgv(R@t=Xc3v&iU{PTHjzR$i;OEYn_wksjGDQ+Xc$LsRQoKD>uOSAqi|0L5iM74ha(Dpj=&Dn{u1ZIz@nCy)YtyX06Y|jzcGb;m0}?IqDc=Hxj-km|F=639(U1*v{CPL+(7-`73wG%z}oYo?D$A;~Wp|@^*7BJ|=BozxfPMMjSaZK2`#W21wmWJyy9?&wK-M6=kXsB!wBOA!9_3nhh?(*S`thhn?Du+4tlmTq2^r^Fv|ZAK=|ve!;G^4u&QF95?fydk%=5I&8cx7W=b<`oys(#gW}L^VmFed%m~VkCUT|KThNSSZ2KN$7Iu-#*ygH5CCcwAC#b%o%vM6Lsg;h+oe!jnlAMW%KpD|l6m4w*jQbvsKL%>CvQp(ip8~4sCm3GWe%`@>80PBxI_QdE<?0?!pYYBWjjx8WKU#);m6D_l&L!Sh)9$w_K^wT0m2H_LTaxTM7^r&Nj;nSb!7zMzW(Vz<2>bBd)8P{5RpyF!zP-__e&4BJWN*`9g%)!RtF2~fodj+b%uQQ%B|{vCcUw&%C<UIQMMB!x8_Em+gxq3M`NnO?Ne|{*ap4e6?dt{xN?HDGw4*J!P96?A@}wUIrO`9J|+!fv4;^%F0l(Fl1sSihK18eVw~i$NCg$0Y+jU2#3od~N=*A$EU|LqrllKMFMvk&>35{(#4V(QDfMM9VOVSkjx`Muw)t(9fgbbNjLL$my1`F$P}B!fOMDp%ClH!8Wglz$c&;tOJ{)Q$y_7tyG;ENV@SZ!8qcs5A!DY=QvldcWah(j}G9+b9cj(i8>)tZS%^PbG6b5C-*Lqo)sR=a^Oig;bna(%U^kxFTsc)G{CoOcrnSA+sia<$xim5~6Oyy2PD&E;45)o907A8~qJ6xMdtJa}{UO?v6)tPj^&QwdKfq_mVfOUCZq2&*YUChjnUg__D#vzhNUaS*}lHJxcNH8BZ!$xd{e@$MCN)<YQoCt9mPG8}~CTXY4LS~B->-401gLi0We!7Biw@USM*yti`VAB;Kb~w8<0exs_NOY&)qubdIgGTS;H6lgo+lN~^`qO+pc5Jk0r|bxt7R&L0EzowRt9-T$bnti9bLbDhjI<JiR|*+XpEOQw22Urb+$(4btzO$vPeW+~K6<tWx|<3eZ8J*YMSwh}uK+&tG3znFU#!Ms2TCCjJ792`l%O*+12yfzefKr8<1?;W5<!<Zn+4-Vxn&%)Ae2J*ngI5af~q${IWS`g4yhUw%Z7yG(A!8x89kP)Ybsdge3yjQV~RP~>Q!gk28m4{GcMS+9uM)-bG5;fl=lrr&dQ559*a)o-XaKe5wg$^kDA#@;)#%mr{doUq~%XhpI|=!fQcmh3^$eVoCnqN!(CI%#*V~rDAYCJ#M&W<UX7@~3#S4=hx3@~eyhBWCW=6+2Lt`kktAn9P^=+<rIqgybsx#xNuYC!`9=smHtw)(>(Rt^0mD>fXhc`Cbx6NUV(TxWj9pQWom~!r>g{!$w1q?1kc8*|6XStx4sNn@eq!Lf-71PiGT6#22K<2}`RX@cyjkuz>@cxpEg%e`tqBu*C5L(M-ts=0kgKn)lH7!-V3o|5Zf#i6HXXx7a@qoGv5g9R6bKjOstjUaO!r({krhh;IwAUC0nm^VUlYlFXr^i?71G6*U_$p96YC*1syMx&W%oc^V33YrcGO<6w(PJ1_>J^bK}fe%91A@8DrS>g509Fg0&mb5PzzFeeptu}wyd4w1Bv)CWOzIchJLs?_T#W${PpzOpi`PdgtTx{Wvncfd3_jI_6HZ}p9(D*JYAZHo3{F!+Z0-y{O0JPoyXd;G?T>6ms7}=>ylb>Jo0EOdE$by=v9~7BQ*cE8ds#Qn~R0M><_7XGicmSETjq<*~O$;Vpb;b^PQxPNyL4CK`0-i!DQBAV1OWEJRiNB+wNt%Q6h~aJ=8%L*6G+mF!`=w=M=;<GhFCqk$^8K4&<aF7RM{@j(>@3MX`eKN%Ao@KU^6VKxYprjfI2|_fo=#CB`E-n3v%QiF~q3<Rt*^BHnnVw+mGMCg5GSi=_IU$j5WmM{PtTSxml9Uxg2`Ri7y6xReUyWS5V$Y`)FXh#F}c_pli9w`$$9u;?^s{NVNa+yW)?sS8`6T5uY)>0qrg@B~BQ!o_)FBXG|Ji6o+99*?3qJ&5PoKpXb7>=XGqCYSM(#%yF~Y7o(lq~yv(-OSLe@0;#|tfnak(OW>a4F_GqrW#vo#JCpQnWs#o0R5oH2d{}c7W4$zFsSJNCqmpMS(HLJJM{!lWw6*NLr#R?0Uwnq(>N-yFCD<RJO@CY)yjEiiv2)faCmAIx2KWJJV)+Xd;W#^+km34Q37D$GRrZKC`W&|OhR77q+hm)$#3C(t~cWYQjr&G4_I<ClOzatePquA@`qD<kQTe&c!dqC=ual$`8EcT!2+7pUlCpH1(?3`(O(Gm?T}z19B-n^yb=&vCho6e`T;ao_TQf9?j17wg%H%}S8=g&dDu_FGXQ|j=oB|ef5N7qj{G?s2q593m6EW>({cb|QTc^7acO5i<reCja$UMjhha|c7@;v<2e1bd8YPQ>`f9jP)pE?Oh3!m_7VWM{O~0L>`a*~Kd&GZ=p+mXWFO>MfcRA&h<W5BR?3rFWzZ2IpKL&DyvTYy7x>=;=5?K-MG!atWh3LBLr~t|%DNT&?g{kD3jA55Us)RGW7p#*(L2e=I8_1Un>Rl#_#j13Mu8LDBQ-h44-%8&f$Q-(#Y~3Gy5__vl6d}lF*!qKJi!Bj`D(2?7#q5ys-vECec+!@HFlUELBw^9P!EpwKy!2lVJb5)+%NEmc!{EXoRW$l<TryizgwX%`3r1F@_!d5fWnmp$Af^+`%rVL^oTsqloAcFnRb1T^e*b=_qC|JvtWp>1t!(i=ci+fRkkzRm*ubXnUBC|`X&=`mwXm!^`&_is6qS^>%m{#GPa2zK@*<dHZ6$u|X@8|(5I%>q6mz6tN^xgntO=IB<y&?T_lXiu{Tb1OkQ8+4%8Xn(BWk+PDGFU!SMd^M#a~j>VSO+j3m5cb!FLtv&|jX7y8$+udA9qk^8oO@D!0_la%xfjF&*D@ZdCAK++-^t43tu@Vz|mXWT2VlN@PRaA?|waerO{0Ct>X|$UDYoU9zi(|IK+qo?p1%#O|-A-0Hv3_leL9sG70zo4$OmOfI~o(PT_6FUEH1INNb2qQsS)VQ1hGdedMVc}BbT-o;7z7g8;?t#(Rj7SrvuRTI;`aam65Z8PH<ux<98J&sqlPr#JH9Ams+PL)RG=U)y({~|PL^b;QIC-ze`K~`yZ8vmbsXDG2Slehh`LU4cSsGtD_*pv|&CI>*@g@l_$G|BTv$6r#0pZJ&GON4EBY0j593+Nrk<oQ5_Q=c04QFg#yV_k`1&4!I8ZG9x<m=Oyhg~fzYU#77@9le1EvI{ca>RB?w0rnvjF!BrmzbX%2)WrG7mWEJJ${0HriFXD>HgW8I6*O(J7T*n_!Ax1Kqh+Zu1=Ebjw^a044DH$_*5sJ(X(RIm<%mMk+xp9CrBFtfg>YrNYGM?5NMOp715r|B$>V^{us!VWbIN|+%BZ`d%B#R{bFd|s-U%EUL0GyoXqW!rPAxlq9z|Rw9*93XNry&P!JhLDWVdvEkT}^u)=|pKDP@A#hY)w1iU5sT88^&a45+s#E8g-BWT0k(l_g)y#l(HQ8YD6K+snsLe4&3@C$4Z82ud{?4r1oFPN!;V?vVZZD)bWc6Tg5uWFe$!YMBg(?*tnf#&&^1V1hEFxe=5CoebMo=?@h)1K|8rC)L>emMzHN+%cqKwUUUP5oY!zUr&~Z6KSDssP(A$4vd{0->5S7+bxwR#();Oak+b?>C78N80xVyHOrvF?gltld~>9#VmnELQU7#fx*oR<cPgVl=vS(3g-DfPew`^E;FBrJghAA}eJ>{VJwaX%)vrr9SaV0;oFybu70N>%@yM_$ob8|>pfH07BQauTfYrJFx78l-^8qda!lWvRp~C!n@?~f8SFvpm%*}2*H_^9ZR|d0Y&&}^R`u(y8z{OQzF1_laI6WmSXckXt<8!?u@Tk$J=`rWugiflB#&B=FE$x{xb=pSWJig5VFh>ff2PF^DkEwG7*}7G!jEabOiHr&hb0EpL+&=|xW4<QqrCRS+*{JZl((x5EO@s;%c%i;4Eyn8^*>79RHrg)hUFkObuAEqK0WiS&sp<;`fp@$5`R;>ORXK^(K$l!2YEP0lSISm<NcC+*kz-oy;Zqi*+b1;z{aKFtSu?1L*H4U@gAHww(xj@=gy$^yOvA2>$$pMKC+z8p-L@_GQ-0v5*HnYH7K9mQ^6=UY+TbAqWkUJJ_k0i<ae4x~^F32h-xEMolp5H%5{-r*1o_j9W6vr5+QV#CdKeiT1^qr!CBnDm$E=#fQSCdZD1xim?eA=$E5jE@%Hlt~bPg}z;<WH~HC{L?E`K-Yb`&DWra!Ait2AY2iDY{kFyomAduO}z<mx5qNR6jtzt3Xa1zm(Q1pVL}qD9ubW00*ho2?^5I*BO#D$N2-BHqbYS`>dWvml@Z4zqwF1`&_Z@;N2JmB4=KH-6m{f6#`A7rXl#<19_)1As=E$~@V&#+i@ZZjf}65uCUZL<Q+EnA7RcF7-2X>;rSeP$8p*P81u>_Mw;-Sg9sCu6{Z<7#6@S5P?Mry*dqOIhD8$?O3k<k*7;9ewH@@a4ZX&YJs*cwg*=fns!#sK^*-Tz-a9-rKXHjA4D38)wANX5j<Gs5d7@oB|7USxoj^ppUul%hf@6$3mI^8k?RzjlNU{Fy+s1a<)@D{fiOQ!67m`(7%9|#Wf5Iz<#Np2HNbLhLeJe_sfx1(k&tIVq4H}#9bJz`s{@jtbg&7V4I;-=VP1$u%<DLc6NJ+g0aR5;!Nz;3RR%4a@?J_YYqX*!X@wa(ySdyjN2J0pt)FQ4*y4FDvr_J(APjwbfus?Jf0A8eIO7Bn3;dxHOX}NTH;8~bDa!b1sS!pvkA2h@t*^>dj%qo@)%&Y)sp`{Wu81)jB(LbX%xA&sCX*ftSe-j>TuCGd@f^o08l)YyPQEw;ayfA2nt0v7qUCNwub2}RYd|g@*X6uXO-JJ$Be3g1D{KIhsc%QwTO^VQb4j$-C)Glrxsibf)N^RzA!|*UOX&ti2ozl-CN;1%46jwyCXdda12q`f%c)Cnr1VbH^bPrS3y~}IU>{cD>}g~#rvW~|B?x64ho-7%W(JQ&22=?Dx<Mk#APc$)>O2E~Myzf<KkbOl4FuLyWMI04O#>HP8ct$F;^cGeI+Z6V_&=2wm@hw)JE^z11g`a*3Afb+bZ=Wq5!`oJC()=Uq1dYJObECoCj$&1vECx^@{IVmn50!st}@uxkLen57Q{iYGV$X{;o>r4aOT*yG@@HG91?z?Y9-?M51Hy9ZLL|?is+A3wFt1`Z!|fWrP4!!sG-UrAD;_*1y)HpE=gyT2G<jm0WQrN$8#^f*E3}J1TXs8pgnOo49kK)Hq~4yQjvV3A)MV%{~L?`nhK5ky^$It3%y>du(ZtdW0t{^R=^RrCr4S*1HYVPQ^d{oxc3p%iAh1hx1BCW<%~E%%-@UaTlRd+r)On5oORmgBM>17#}VlkpUU_Q6XS_<m}RX0)wht$n@4x<MN5d{^xkmIe|g^n!7Y*?9~F-hF-8#wiDDgqC0Q?w&Oi0{cw?z&W+;)`y(wf{3tU`aOwR;FR$aXXZv+>1VSQn)qv5)$+c$iNbKP_VsE^$9S|h*~W~#?QYw!cP2^+msz%=pQCNRkef|w^tK?5w#TM|?Kp7x!FeAT14Oh=34OleR+S#&{wS!LP2Ylt_P6v1%nmW@i4ug%AuAmN<&04KWWfu&IT2yz{@8{HhwnS_YH+bA?QgBo)BxHF=v@4<*!%5HiG6)2ZTfJ}0wdFdo7(Uh4tIBfQ^Z=0-g-AP~!s;3o}eh8qZ&<-8MdBd-ymo~r%(d$Gsc#aLA!LOa>dH~|rk(%FjszYV0$CG%w+i;`+?q4D8@&L`WyFyWD3kT5wCn$C|09nbj9v+%muxe|F*<zay%7qcwMwGH~9?)d=I<$BI;%scvd{&j++AV__N<S!3+xZ_q(7`Sag@(opE>f-)F=akNwTs~AKqqpVl^O)MRM^!1eCCc3pvxr4Gy|jr!^KKUvh}rTJdU8`e0@Mf#M}Q~v5{mKUJ~g82^VgS@>PpaimWO|5}xobMtO;D3+lnY5s)Wq6Y$|a7MR$jFm$+oFiQ@&VkrShQhHK<G{muQ`{4yl?m~?ZeM4}aPMvi2&Z4}w&3N#0B)8G}Pa5>*tggxLNBO}q=uL4E=rGZgH6^olPw?JJc6q@d0NU~VYTvBPo&vH_L6UMIJxK~Vw*^J*>e*c{>wYCrg`;M+K#%Y|Fi=QEx<$I{lIaO}vWky_lzUr2$1W&0)(@w|>vn9pn4Eu7f(tFGQ#zR47afFosKDKuTNB4mi(*?qvRX&7Up??ly)Q31<CMkXDFZZs2EMrw#AbQIA@kd2@KJyD3a()dPkWBkrCDWeLb-X+b@Z5{cvr~jA>w--c~NqQ_Q4ZnXTPDNGy*r$+&)d|E;gw4z!+B?91k@SOQMDav>9n(0sY6nvBS;mKX~guzJN36T)TU`$Z)sbfa|6K)!U~SbV3lA_!3)T;ce`%zHpAmyh-S3WrP;?Uqis&!)#a#ELDQF6o*&R_LvFo`-A|A$04qp1c``1c532a<2Yx(nv!|!n5d8wC@o&TB(~-9o|k}~X4GGINU#`}apXIM*vghyJPCHIzbab?-<&G}0MPt7lEyaPp;-YhZp79~r`cWjYfbp;JP2<`p3`-$>|rZfaWE!hWRODDyj4@(Ci+rCiihV3j^Fa*fl%A5+(I>tvi?gL%AJ)<MpIHU-CDr`C5A*iqeRn+f`QX3bi#nRPXi-ObO}ovJwVx;Wbs6uC9QPg%q1w*U;@|fLp1Vf5KV}Oq$h=WT~}2sDNTfSK1jo~*kN$|-$EM+6bxFx9^IP6$ohQ@sfGfP{@X2Iw8Dp)vZy5PVbG`d?#k#jOQ-=#DOotKfi{iy*o0&usx^AWOi0D8R=J*bp_#-1{30_HvwN%1GbZcuQ6hoS;c<j>P~8;?S3a7IV&I;++z}9>`ihzL2*rc|Fa=I)e@%8z;0((Ql&i=p`uLJ8WGINWwOP0n-3_p0v(-}{Ajz_;8e<(*51cGKfOZ3WDO{l@cL2X6Ns*qgy=x9<ch(<|jXsYU6BuPN4Q$nnqF5x&UVk_VDQE?1`3t6Pv6;WzL5UdgwHBqmV%%-y7rhqondw0Uo;aMOjU-zguV8N^vai9W3E)6Zr#h)KBCV2|TVUZ;<U=u&5aNok+8l;jqyISqn{a5m#km{eo#bBp263x3AcH=$TL*MWK?9_OW(EO~DlrrBML>1ttLpWT+mnv#3>z_=gl+z)1?*N%B2CjYP&0ZenFuMYbmf$dO(F=xtClGi`U>ENcQzDDG6*TC#!;6;1X)y4v-fNwCYXc{2UQUG0nOjNun3t+?y<`wPRRv=x_sFXT4k9Xxg4(<(j@(8(0x%@f-^6`BM75|=S}<J2e^rI7{IeK27a%KAbM?`S9f<h{Xb7gam02{?|H_r7sqqL{0g#RWkO#Wro});0rBa9^p3;WclI3*px%qR9uHCqT@*+d@V9~BN~=ND>wG+7K+zL&r9^A0X>lsG@vy6%-^p@cVfjPe0ZiWSOG_^Mt6}E-btRUiMk6>UzVNL)S5SQZ1-vjP86<7l8-EJd!fDsnks%uvvK8bkfN~X-^3`1hh)+@j`^+`GIbiEM%V9s9B^O+4M8iG+Qwz)pt(nE+%<p2(agtIy%>cQbRN~F;B_<<fcV(MpKh?a@nL0N<@lmaO>F7u*G6{22A83(dqOmb(Zj$`m^u^(augBRrVau^m(4T=7{2m9c6Dr%`)3yT<a(d*opCB+qj6V^S?!rwD5Sj;aV}h<XwWAp*;W23o1dFZL++tmQxs9PnvKJx<K-2|{vfoY<Qw#h$<Y0&gMS^Tc-REm|qb5jU)Pf3Z=eaHYe5)~x?NDkibz4eg%FWpiKf&0Sxfldp{^(ekxaaMsKK9rmeze)HS_!)fm>s-e5aw-#3MN=3j5A9~Of2LKbqTf~C7n6Z0ZP4>4TO-5)29*}PLq8deM}r~5UFZp4waz`Q`0!SW7O)C`0VydtZwMlHj%k95hM{FWQ8{F{QyEqZfTiEap@YwetLY|8E;l%bTW=aG}m&cZE}jtr4_+*ZPGr7$mlgYH=d6Yl~9qNz>T4o<w~)aRBnN_W3Y;+z?d^$EOc=ybt%cLYvL&-Gb5CgS^ZZg$vW@yuPl5;v3wr3Sh=wrrcm=>BE5H-!%{g;a7jbja09dtxi$a{uR(E{&sMkqhgy&115R~m_q1^M3C?yYwa3*gY)}4HXM3>Q2+MID(-&3ChQzdi<{px+6=vqGXjq)){En=Q<NOLGy$cI<E?er%a^kBR=VL#;+G;7wX<y~ve=U<kaS1`}l5rRSUFl9AIcnO$BuC?00%oysF*x&lB>a=|*y`BvuH&IihC>rfl5EU!XLzs2ze=K#nmkBNba8p1AnA!}RA8Y1R<CA8IBUF4GE_7Spp{*WV`M8F*OP1d6#Gpk11#`v6q1qO3;+qv*mw@+6@OMc6IYP;2^l8Hm$GEInp#VvfdoP>y_f_#e$1FI*4ki0c*LI-Za^q9#`&lBxmpvB_4*%&-`;xcIURdnL86rns~;h$DoPTx_XLo>;%BsLC|qkMfTHdDxY8-kS5C^<vIH85NNbB=fz^^>a-}cEO9Hj5Nnh1e9U2HH6@d9h@+)ZfBzqkRB9>=1k=ERezmAXx<PBdud>Y$?h}s=MFWXkhr{va|t*jT68Ts9i4fLlpVDrSC4r@7NQw%w^I`R!dNJPZLK_&<)7C1L}uFj-ufK>0%;)p>FVzg9Ee-yHg|M^U?R2edpz}52(K^DYsvppN8xOzve_Hc=GLRF$bmjZdmAS?D8eCt_U(`m5WM5m+?q7Cl1&x0_{WjAG>IPRFbVZ-GDMHI1H(gk%Y{k}42l1T7X*diB8|9xQgzXtX|SPgNHK@OQM*>K1Q4q1g!SR8y9+t(~(PFi<k9I*3Qf#ZS{s(?oH?yrG{lQY#6_7wZJ>hAMO7wz%Lrq>HSAcyI@4<Ovk`C2Q}^6IeDP#zPj!CpTg><T%z!VNCVnOlELDTVM<W&q%i0G$XZdAlU07)7^cmVs}dtjYUX{gLlQ$}IHNAMaX+?{HCkMA;t(FFsVl0`Ahyz|2fN`p*E`$BGy`huEwqpu&Lwughc1C*Uc-sw-Wr#c9A037Vo2x!&ZC=0RkEfkd>24>qDLHXMD}C=J27ge032k0GK~DD7tqQ3<J5TqY}gQ=9K)D#`Wsdym4060l^LsjPVFBD)<?MEuQ1Uk~cq!si(uiK`yA&&wc#PR5^SE9G@e;p^1n9_So7;p+f7voXl{TlqeSPOR3~$LBL331fUdzv5D0EGqcq#_B%s73UYED#BFxujV`ipP1(ajJ3RIE*N-W9y}7<(fRB5H;!1_^D%pw;*h0>o)2d?C`r}E(TwIenU8*wNgO0Gk>5ZQ9OzL&?#MBz5iJ{HKTrKiF3h;i!?|QU_3MX~J(mH+K67{ba#`$|O{t48i>n4X-8&%FsN&bur9wGVsuMJ_X-Mw^B_fGU@mVvQBrxZ-rWT}{6K|*n%82L^I>=-kkY%;E0~ozdf@D>1#QVFHb&{Dr)GRCaE_=}q0Y7KhiCCVY8@x=wCru}RfbyV?Fi`0KX&bkWF*TngpJ@qmghd`4{ikS$S^Dmb&yY&*3Yh}H-bUsSa1$XNHmSkAe(UJ3bwt`h{#D(~(N%I?<b)<rVkbxs*8H#Dr6%jQHfU-!voU*$j=j52ZmT5djXbRrVQ;W7dL`3_BW9#tisxJ~6M6GN4JR6ByvDcvI8od$x(rL#ev4|&(3@b8-ASxD7A3DFpf|W~8xZTD6c*QJ?1HYhv9M0@U(hY3`1`;O015UmCF2AjOF)AhvnoeSQz8o&=gC9*>5XCIH-u*h;UW*%ss>V20RA&v-Pld>HXi@I3Xz%th*r=tHNp$0va^qgIX;|5NL++^DC2+0iy|)sI`<HfBF$fbO-7uD@q2zW%#A5wbw=PFLN1RH9%!&5TPA!MZx3WwaU_PtJ*of?2Kq+=N-}i{RDK0*Aq)3~&U4A@sv`8!DpQ{kH5jxORZyrB)j&QgQ*3kH9?|7>*ZtFy@KTrDLIyshc1^nc`#|QdU6MiiIs>?W^&!S1lKKM7DgS<}N4koA5~1RFnk#8Q(jfpM?h7F|%Pp<Hnhi-x92^s;^@g`wGpX|yWE0k#O0TqfCFzy6NuolEA=i#TtSHX>r69xYk)2q{GUSKW3+rHDP8=BY#)nce4UU04cle1TDH>Edhm%O;F@1~=De-Srrw|9EI+G`%;7N8lQjll5!l|+(l1!&j_|!#yWvpOtsaZGTJO|dT!Wp;i6@*Y{@=0x-Ui@vvO>RqSX>mD_?AnZh8FtH-+@WyIauo^WvIV6<N9V2;x+(*6h-pIXwsxL#nuFvFxz-NZ%#FrC{ZcA@45JrL!CU^xFg%h?p0utZe74X*l<ZQ(0aPg(sJbM}+}5jsAtFmPUiP`mLMbntccZTsWab_JuuaDU`CySXr_bn9>dB0L83`b{tocYM11w&e@%?{hx$8G%mo^m|W9b5L7{0tA=gc}ZVZdi02WkMt7Z-C*myflwEA!oqvxEVR6?}YaLr^?l(^b7G$2z94wz3|;@S|8{)<q5IzN}75I-Z)v>Ok|HX$}bg;wxRm!|M|vzlRV(Ywp3TwY4LS1-Xc{HBSm+qu&t`>W1vN7?!|7Y~vHV5(t;_VH}EXmDeNUpd`WBg#`_W8vn~D(ekL)Srj~L$c29Zwy|9MH7wSwEy1%XC5uHdv*wJJQIbG4xXVN(L>ODltJ%D~f)Zq1#%T<`CWeJkZ+eZ<7_D@0qLOPrE3(#WT$9z*l9o)FUP+?sfnQHg)d5&wL?S=sld!^p3R8G@80+Cgg`FoNzdZVY7^&#ZK;8(TBkdy)u9h&JAYRQNM49z5(ih!P{9bV3Eb_#J4`$`TWH>?@oYoRT@qwvinzXM&RPmy}j^2`Rkho|hXF!67g4zAZ*#kp|nAgDavy>F6i`O|2)<r`b(MqG9tMJ)Q;I%qEGyYbDDUP9#PP>jD&hje|M}iJyA3{ox8W77jhBM79n(+|>AL}FITDE?QPSGAR^u76wPb43qrC(3s=TiVqcSu7M;#iVuu00}319YMXTfLnWF#(e2SwD`|WixQm+Xz_?Yhe``2;K;Djb3~l_I#gANf8y4!m0=Mj{vc!E^EEXl^(T_0|rfNR0q}76kZj1BN=>idC=e;)+EvH8L$Wj`Z8Y}0Ke|aP!K7|m&$nZso4y9QPn<`SwHh9OjKU~nLkE^_1I{$fKw{Cl1es5zPz*q(LRj<b}Pf7M3Buz^CH{f;b=l*Q)gFj((|5puGsDHGiSwZk-!7D$`TDYM+YUS`{C^OMynG}gdl8*r6UYlYHgt)t#R-shnx;u=CD@1B0;#q-aUb%n>CmMAc4&x9j|fqe4^ZxR3JL8!jNpqv*18zW+b*vzAU(XcS~0(YD|>}X`+DQjQVcVVs=!q9l54z9gi^h`{F&G0mO8)3ST**th9H@iJn?L)G5LbG0AD_h75)T$>V7$AQ_dx&K@duqP|^YiPfYvFn~cB&*&wweW!!QJ#0eoRgj8&zekwxBER3lVnp4*hsf0As$dsXwnk$}$D4P-z)V4ZO(yUH&y%Qx2$4$;Q^+D-q-|Sh-`0Ve>?W++ay@w#n*M@v%>|Pq)WfWh`GQQJ0ebn8X#`fAZ!U*(FDsLh!E1)0B{e|F=J*<&i$6ExuOQ2|G(cI1@d#Ln?m1Alv+mn?Hk4}7HX_Y}AK0Tw3jogH)(u2i(nv;KyxfIPR{;dbx5VT+=W>qvgc}_=<)K@HNXx#)Qh?ogcmf9m&?8=OS?0blz@F3Krhbs0>OWnH-JbIlBNtSaRwLi)D(x4;2G49HpS_!@-VY>gG$2OhzQv4BwsaGkz4r^amh!9l8#Vsx*(OwdlK+E1Unx=_PwGT)7^N@B1&2HYO0Tl<&#Z+(FN{<ebN|^+q6wH=585d0_rQ`RyGUL=?0e#t<;l9)344Y58%6df8>zA+ix1^J{1E!;ff>II{4}8H><~hzow?LnFo#mlmUHlXl2Ry0^$D(yfS@GK@rsVeIo;yf`hG1m@L-qZ1sGyTmoiq`Z^{u1iH}mCHr{jga`eANPMPr%>SOOaOV#wW|3a^DH~=U-aY{4OjnaOQY{MaH%G53;-lI@}V#%lJZfY>~eJ8J(E4lY|eg&=#iTaD~f5%<gXBRsk+~5GDSRUN_Cbw4oHtlV#kabXU-n=Y^3Rz799uh}*CS3;P_4HZ9d%I?_Kskhj7`}*cB*Bx_l5WT$DZXhFc%l7=Hy8%25$8{ULX^j)9IEI5Xd9+@|9grLZeDZHk;a5JzZ(H!-z=$B*<0!(QTGXFcmnGLQ3HvFw#b4YmAqff#I4{x#m<(db?NiDXkr8KTCZ$nGRUp?_J>0dSG)H&I3?CKSE@M76S`KY?d`y3ND~#wxFq!-z3zJ<Hg>uOD<t2v7{3_4A|IG;(8=Egq<oeTv!x5@tXvD^<wt<0No0FcB>^8^rcM^~T^QIpl;ntSm~(=P553Kp9g%Hu9T{LRC!&vM;*%9~lW4xi6UkWJ&*aB7H>nUG=#82tOgg)G6!#Ak0;>2~p4eGISq!uNjm2V7s*Wr*en%r3ex262b_ER|3BuELn@iCDoafSkHN9cN@F`+&2vm^@LWY%LDL8O*R1i?aO2YI9D!@$kr=5X&XQ?{hOEZ`ioDDi0T>LxU(wc=@*$wA%O6|x2^?Y8`urGt*;BB7x!@=ocU=_A)d2z`*+j*2#h&q@sv~xfWaY)m)wiHpxh-(hW#^F?>z+{Z1r0gC{+HkT|{MAiFj?TslR^)~v)5IP_@Bt%Wi$TmSP~v|uHsV1vQ5e1llEv#Ho095h%4X<`C7w44BtC9g*N*g^Ny*DcjId(^iNp|F8v#Q~{$3zS;ttY4`Ky|~IvcRKDnW@eH$=5>!=C!2>^ON$#HrR|K}%R@(hO11rQVWTOZagWNC<qYiok~%Q`Wic4D;!@P?Wq~3<}(piX|U1<6MISjlB2(0xH-L6%>34#-^Xn@J6=6G1Ofwva1#W0lfNeq|(H|{>irqwDMTbbs)|x30Tb}m*(FcD<@8nbun9Q8NR<iCqf`_2?0wE8+t)LE~&_2TdO;EmZU-YDI#{`riWMN^t%k;vs%~9WdgN+I<kbZtUFt-=)#$Ga|As-R(Bg_pp1LPJ~_|*qZ2|tq4GOlfVHnXFsL5nKk`k@u5KmLWe-)Dis47Zz^{w`&~%>#S1uw|;tELRRjb*Z7nn`tMmYY^*(sd#@P{+(+CAn1A%PRK1eHnrMB}x_(*P^f9Plal^6(P`%R?+y;7%;}fsA4%$xaj3S+^awkCpmtZuNBpm2u#Y!p~QMlSJO}DiHRXVv~de=W<?ZqgG}D+C{<aJ4pYY?UjMt(M0=z=$V(qe+P$l%usMcsw53pQs~|q-X^hN`MPXKK$FQRyLXvE1U?ARC}0>6)-e%j`x1yzSQ~4B-yppyT`u<QUrD403lI!QYk>ahouj-T|HhFk9b8ZpS(j5d9h~Umabgv~><)9a`i#ACLiSb&gyPE%GXNa!%!jVzI%?0Tz+=Va20_7Nx(<Dse=BAuPbboF#H<Pt1`Zr>ZOs~MQUeLwiCXtqq%XLij@Ptu{Cs&md8~(fQ5^yyMnD>?4m1rdr8C99f>T^;(&s*x7XTg$n?+^g)iGF9NctDL=DY2B6IlEfowkgjSmRdG8Y4I-BK|BM07t_&7MG)HElx>I!0{~SA)qjkeuF~e*__JMaJ;eApqvpEVEirn5-OM;JO6-{;+@Z9jO~Zj&x=jyZU2;nQ_0*js2@f#1kKPq>UFWz3(XH^@HQ6bew|$|&fJ`P<?_FW=NvPx*q|UX2oEj517C$)m4s&O-ZQDMF(;7TqLbORlpkKJRVU&5Czj0=j7{gzw@My+n^b(CE~b$1V0`FPEm(@I){WdC5dF!`A2e$%Me;EZsQ72hPO}pcR}hP%@b{miCV|fY9v39g2$KwyfcNskzPx7?#?oq!aOTnHo72H*G8)~oz!rM<%N_#nKO~3<>!1!2V(TDNW{*OvRs!dVjh=i6APazGfj4-vP1omz8!lXPbxWyy<p!10i@j_f#vPh;8V95AI;wh3-oHp<OgcukHsTkuX^ePS1Ow%`y|nwKl`B^G8G`G+v1o2mK^+HVy#20a`XsP3kk@=aK3KMvBX5JvT&yEaUa_~>d9&+7tPiG5(<I}Rk}<d*VXDS1y=9#&96#BRKSs56HNhn1euwXpUg)lihd#XPnd>tU>nqc`$Qc=c=Q)&Mf~a~$Xp16@nQ<!oO7!N@Wi$9_>hWHEZI46`fhg7m`m8yCe&M)dr2=o9P$)ORbYI#+P0Zn-(@*eEOj2+3IHsm-*uSSn1TL)GRxDxM%6jq<`~v{Gko`Q4^J)Mu=xI`O_?|mM`Zlxq)!<YH(>_-(tm~cRgg{OTp43Ms`%72PdlYa9e+_0$>5^#=`}hPlw+xuf0S{5vXL0xv089iw&t?!STF%?na+0(he(+&2q7{&#Q&SNPCwhmF4Z(D)An}cjLICVL%;9~iTrdJCx+yM{e+rzkM<YcKmmyYSXTZZm(|dG2qu9(%G@TLqD1I`(NT$JWKA|CS7&HgOM}Ltg>sj^UhtN)bkeC36c=8I7Y(Z<SKiLcUgkosP45*DB+wq{CDkx8m{_B#{xqm<|<p+l565N7;19T<JdM5~6po8wG{P)m|lIj({sch@~<Cn>4=Jlb=LFkZzkWPs(MwY}~4Ao{QqO!!PgHTvl*ViDl#F=0T39VELJ7Z`IqiGlW#&?o-5KihFS_-;Wya`?;X2X*oK@RAM5A-Z7vNMY_GGHOlgD!+tGgn$VH^efh!l{Tft>mC_G4bGH7?`pGklkie%IFT8iSstcyXNM!)cYD`;n<2Ip`rpw4Y0{<&ZLc^>79_!X@_bWWF8q!0C=a7;u@1phzs%LW~(IW=9_QJ7A$JJ__}~P>I&L7J#!B-b#=EoR!LAy`0l|rP!?M)Svw<;b|ZLmfu|9;NMp6nhD?pEVLb%}tcVvo<-*2ztJ;A3@wekX?d>&sHZ1=Eb^R}04n>j4jH*Zs9HM>CqP5kIpK2dp4(d?43ve=EeeR-dm!x=BEk>Gm&(}+X9RV#4VFO}-(R(DX>OfdEqceoc69Lp)Tqo_DXr#Q!X#B)B+ZREa;xc&OrT#zulAxy0)t2R{t9%8Uh3r=ck~pux)gVUN8zK;m?YLB~@F9_0Xyr7YB~ekweU=keGUr~%>8KrH6gE^!wOMjWEAty3R^zncmxI=V2yrNdL{nrLm7;Zex*KYWL^@|eqF4;3)F86%%t_M-#V56`oUtLkX}khU1`w7oUETdcJXmpc@+^K{CECu?;YJINl9ZpFyvfcAy>Fl^+GsADKZ}nl7aaOPhIWFWrb(D;qGa!n{$*z6ggCdeFRn>*^MEg8VwsPLpjm*Cp9QjwJ=hHLY(}@lAJAD$L|e|P7ARH~@^Xgw7y`+@SRN4L?1_9?M6HqvhQmVjY3dO@5v6BY6*Ea71YI@%c5!7)o2}x)C9B3<6{%#CCG8es$GdvSY!IWP6DxiAG<@?hGVx0vkVXth$V8h3d&=9i`$o_f^=IeHRHAZ?k2@v*?>`7xeF#(>Jn3Wjjrz}`G$f512x7K!e<~};5N5_4m*I-Evsp|Ra8tV9#;el}F=jG<ffmm6H`M6DMmq9~In}d>^FX>;l*gaV4z}Y_aF9*7m(a0RD^nVh`2HX)dJeGVNJ!I=<-Z}kO<sN=JTM7L^-Nb;!=W!OqcQK4lP#b^^8c_B&d7hsw$aD-S@4k<WsV+BAkuJgE~8cKBnQ2y0oO6k7T%m7Ajj3ZVb7e*1kh%EM^EZDOsCk0VE^_S0^7;tt`M3FuExw|*uNBUs`IqSu!|7C$YOt)_M3T5oSa97v0vibG?O6{jK0e@1tNp$Rx3MV13zqoO^zHgi40MXc@=2r$&nGaQw2goeBtJgRdnmt>u)Scxgk|hgoiBTQ)~!;qHaF_*3F`1W+tKXR;^Tpc_@_7f(Fv4sE&X34rPnxb5vY~ZNT3NYe9jkK84s`DBNfbe!%$9bwPm+$y{KDS8sX2O8$IO3KY4eSkDKrH%<!37lAFX3FwDF6p|7mE`lfrnA3m!fWSPrLKN{b6?`X#E}Uf>?=1-cD`WEBM<JTj$bN#LoeRlV_g`F8y-vIAC=01)QosZV`uQs9X$VV`iYNXw`a?4^&(5i*Nk9-a5&SK%n~Sgyc$i>7nL$7@Q?NqBz-hbpQR_K-0%yoc$X8~+CkNCSqV211VWb!@7c$hRrr*<z1^y<*+<^!k^EB64uT0U^P2L#~(L+Q(64is`)!IZEY`t#3^!vTMLdfF<EIq?~B=7%n0dzd?+Evvm;i&5UaZmc;qMz0M>Xp&`1beL?l`rY-+eFxf7lPPQ@1mzZA15`sH(30{;s_-6#2Faehw&!$gVljF5o@FHR4*6#Z#SY;&fRaY<*auFA~3C@NuUFaX`xk5)=S`++7x){Q1O=yN9RlLW!+UoZF{wZnbZ7bRj9~XFLn$F3V>o<h=0KUpk?ASF-IQFvJT4eByi;-W*`T8Y!r-AB!`-CX0d3gl1p?psOcsPyc7&@KqY=%Xb)?TLV3q3&ZHThEibwV*f?gri240Qxf+fn5gVTox!i#5tqJ#Pi!v!V+1)Wv(lE8kbHX4NY)E$ObbN5uIi{OMy-#hVlGo-#KO_Fdpx{8R%AB87SwA#eicKy#cu7y*w}cPeXMo2ZJwU{N8i@9mrOJx_VmbW)pKb`BGd0mkA{Ik_FeR+YJEN@uB>vnoL;)VVo4fMw^93G?$s`Zy(W%Dmofy0?U!r)P0LbmOxJ{-be~0(QnL7F*u?c1G!+LPeB$3tom_k8K*$?3F0p#S={Kx-)o!S3SX%Ox!2=9Z7VUrHhw5dum?F6qBJ5i(9D;7nH_@86&E>i*g)|4yZJ~_;gd?sI#u!zxxiq4phGMABq$faPl%X|3(<!22m#bs%4%(adNLx*OiF~n4md)eO)Qvw>FCOG1=aVV%96$zI-4P-`>_r#hntQ#K<>&B`0b6ox2W(fvKErSQb-3Xzn<+22D%`DDXl<8~`KkV_TtZ7><lUQ77E!m&5zo;t0cWOBQHh9BD$X*gvusd(a)TRD~VSmve11C9HcR5cLv<nqz2F6YjNIVnx?M#a#H4m@>`R7)Hk-@D*vH8AEmdfBajU=kZS)9>t!u~=fFJGdN%O^c9&PB5&QcDsakGm`E9nzIBX|Oxu!AS|ROqeEK5HWRjU@tKTn8a3v+&ls;Bth=mHqGrp7E~~*ZiYJ$7E2K7K!;rbPs4ILY>HFjERr~gH#H8{p*<wrgMr>@P$a_YMF)CZp6=Iv(bdGQC>W;&7V1SJXU(SjbSM%l7Ce2(9}X%wn-6Wu>JSRlwu>uR7sn<G8qZ0;cJk!a5&Pmns4>xyfo3EeQ-&(3{cV_LtU{ZrGvsFmRv`VeHD`vorz1`Kx1XW*N3Ha1Jti3VapkL+umF0%5@Ag6O0iiBe-7Vb8`U$uZb5-^|FocRcg!KUVJPN)sO3*2%?F-2kD621%)5i+9j+K;p&q8JI2kgT1mP-75mBd(=`N#(+vVm~%X-egCQ;uH1!f*IwvKB-R#iA{!8fMHgghj!j^l>F;+9@BPAyx|j7!C`FGR`_nnu&X=8(}9fM>9D0z0!+M$?jTSXrEFx3gg1D7p_Cyk?4TdCIW+XHsmiZjXofF(e809st^(7`&#s4qMQ+7KUY2o(JHu=3Il3b1PCbYhkFjipYab;DoJMe!-#iuGQqSTd}P&93&On>{6JY6_BP9SG!~*b_Epe1W>iq5S%0x?vID<rp{=B8*wh}F<U_NM_ku2j(7YF1w$>M0ndns-l8T~!u6{!;Gt;$d;*|~_L<q32R56_9!{dHvXJ8G;wAF9Z-%zsc_E)Nv<l^C<|L%_w1(RCTqE@yl@)X1rl#MTVqx((cDKfhS*>;Z!vH+7VAjNnCdZmt8L(urYB|f+Awdhyr&!hH9iaOwd_f*$Ly*e4J7#D@*<=Bi-eWAQhH}nd6>O7|5O;sLtbD`=jb-h*1wlbv9?AE=kpFL0=pSQ>LitXpzigb*IgDIn$G_qYc%KBY)x6(3rf1$(`XuH}k6P~DTuLH<8MDNj%WGyGv(#U)?e^xH+f}HrQqu=OBHU&G8z~+0j9+Fy{kysw2HrIfR%o?Rg&dXP?>EfPb$XNT&@5Mo;tLv?dT6n*G?jFx5DjuZvE;Hl)5U~cUIqyet^sQQt7zMhNSj<7IGSj8UY`Rl*@K653cv%k*VtogUVA}eAU{bppoa>dASG@YQr??ZP(MRQ-h;P3EPAls1}gdKwq}RU&?N5odv7e^GztW^o^_$QZ3xng7(Sy&{oQAV(?Dsd7I|eqi5Va`LXIQ0`&3dGIbu2}yEX-@e|!R%_jyu{muJbsT=6rqy<{=_(PW!Unc`h&{pbv{hJ?i!wHYq253aE|b_JRjqbAHNc^ymvw6GQqH4{Lu3WHt>T3$Elf?xX=W&}Zp+U>#A9bev*M~?xx4-$n>oalpE#=CJ!G;*}SPUSpoM!@mEBZ=Z^>Xs&wS$d74W<#u7tHh(>CHldFNLfTx3=x0VCYxJV49t}T27_nO*^vU03<0hZldN|xm`L;Wb~*7}nv<;!F%StjGAR6>V+Y7LlD+I%3i<zeU!Ed~o43W7p&{GY#Jyu*><D@tYbyU%t8Ri&DVeM^&;$?GIT1Z+bxyC__l0$Gpf45D3~5jt)V*0V<0G%Vo0<mvOQ0aBB@GbXL8rOqLRHrGWvE(F)BUJWhpe)$%4DPtUG=)cCJ0nAe2h3KAtRU7@(YGc)TyI4_6>ISs&yomB`$RL@)07eik!L>Czu+#kWt=MA5$XB-59iFYm<{)exG~B(Qt-jq<yd!JB1g4z~=4H91f#lN*j>w|B&m&<iYfhw6}boC6|$6vW-m#|0)D`fb@tNm#1iw@ixv}&vK0PAKNNMg97$n!k!k(P2x_)$1>T|31C2z&G>vZaq$R~yBQvGqn@@x$=nfTB8~ewe8<|K9dL6DK4ea3PYUy?n-;x=-|K}YJ;}-$pXb?=q`~VXFbK$YN{}W*9qR?Ki1WiJ^x+$G3r^J|E7ZOTkzor&^Cf3vc6A2%wu3Q2l<u>Ef<9=}HwPr)dE<K+*;qgUIl@vgGlfGa$aNr(fuvwBm5FJ0<5Fcb+~i9(?PDv=n;<gan8$9eQK)`F-U?QGFDf9Sv37TTR=Yal$;FWqkK6dPA{}ooxfd?p)wJepyXqtk5_<>A46QJ2;^WN)1s3Vrp6P7#?2p5vloSW5=XVtQdD!I&%m#sPu}@I_(A+&ldRm0Ts!6T$Ur%Zxbnw0@eJ0g;)Y#pFVozl#%{V)vQaoP2_4u4qKZ%r2b+&C27*`&|dnNXf(1lcYs2?;rD~*s?s@lTJ!`=#n<y(lIJA`Ms`0-|=y&LQRBWFDyU^FS%^VACk6zB`BLPl;g<#o*OkXeIA>`QbuP$9@gn=^;d<{0`=ZK5L>;Y1^~Nt;&Y>9rNp)4VR-00s7CGep={3lhoCf?-D^LwhPT%z`aKA~iSy#H4LmO<6KxY<ND+7bkvcn7BNc^-m&Lo7PccBslxaSi_DGd6LB8L*X_;7*#mr7bLh#+RHc54yy4ZNcmww-(Ky~fx44uLLurW2vLwx$l5(a=e0nA3>9*cO`JLnl~#oNtVqdaEtZN#DOnfzA}z6MJS?*#rVgUSN+#i$BLUHLeGgp$k>x~(%tatC4@Xh373-h3aBFr7aaYO?b_srk0!30+7HmuZdyySwIu*{c!p+$^`qDHgXTPtAr*^FR24XM+0Zo@rcG`L1R@c^CFsi33(U(kOy=<^~7zas7lEErq5mnR@(@}12fDH6{Jfi-#a-e(9MJ_4~F=c1fu!gQRBwD;Q1ti84Szke*mXU{4%Z};$?wDAPImuxZ_}0&ufTS~bobpQN54OM@wMcFfu3SLvj^sxh0?fEEyf_$%^%NYF<<liPEjbqP^(m8iKow!B;jFKshY_f#uA<&j+if(AAuZY6`Dh>X2rm_`FrQRB_J`y0XYjWck;~Sg3tuLK&Ep0)X6&fSPNLtEAZKA<vTsz{yH=o6vJP@NO;fW-IDe=fy5sJL8q0qk$O4F%JXF2ZB$1Da)o%e_{5yz8DWG*T?mBY<Xn$bjAP&J?xYMYRsJP~+h!|-_i(9y2*;>GO3!$V`+zJ@ug=+G81`}ZQtP$T!j(d3m1jvzyaE(5wGx+F#kipbhE!V}>L)5;90Te`u0(X(HF#CV;1J>CiGNqhdRc!8PL`y8XmV6%`F6i6PiGN^8p!Du+BIqPkd579QMoKw~jWR#dzVta6vbtY}zdcjmCL0@w^jxQLix2pCf#=JXD<)H3$IKNc<hr5I5DafAJP6w8;t2i|yA$&T6cj|Y2O>xUf>wTlpanG$_F#1SN*s8r35*v;Ie)EIl9<RbX}`FYexVC?LwZDz_@?N#G>cl7Bn40(Y#1}ijwJf*XB@Q5bu&bDIoVK?nF1fBGsMI?Bv1VYSgdIQAW2Ln_6qr(U3#^Xf1_RD?A_K%t}bqsQ|6qtE<1s|-?5iw`=z?MNJ34sItV#qwrWh2uPs~WJ1akg5LKdMlvm%hSy`R_yn{5FTyklx)=)gK6H$1or)YY7F*CQ7r9>aSs7&leP!G+=!yCxpm1>P23G+Sfc6&3nxJL|m#70mY3!w<tBu&;cMamiaS2Kk%pf*Dq@V|$=$@XsAb;28d^Jk<es)fAT$ilEM_^Gp7jXFh3`cGIXhLkX^I8L+(BVj-Qj5ols!3-Nl3e_c;!eH^~Qn0^{9pkJG(BeU`%{mWG%(X0l??gKSWt_9ZGK2<hAMT5)EURn8?qpMZCvnkt9(ty`Sbi&qxJdh>>f39uUqQMG&V-e{h2u;k_7FpL)H7D>ed6ppK_^6594OL|JMD#<eMh$_xa>QR>f3h;%E5z%F6!6PF6RvVj!r%RAd*N&Srj4?=m*I=lL8q|;K1~fz)+FYr8F8?^APYm_XiuLjNYPlSlTybl2J;K8m#L%Sh0x6^*wzjywETh{|&boXY=xIVF*+1)dPjPeL0XPTUr+<-TkO;&=XX(wQbefdJxpsPzmxlu=vPWpd0)BUVTPDh;zDQdXg;ZiyEsjaj8lYcb)U@-4?f3d>NVe(~?!SBMO#fFaDg)B-a(W&dtVlY(`%kHGgASD8HHxZ_^cwC`C}*vJkEZbjG>e+T0jybZa{myH*~Tz^~ZRwUolEs{*02&fqP$5ElK=Y}MCGm^DCmyrut!cPz_nMrrkg=*iLfC;n`oA4$>u`{YV}<wJ&f1u?1(Nk^DH(8$TPb(|~OeHoUN!Q~y{;f=9MafN~v*Fb#v%GtZy3C}0~IH)OqtZF1U4_Ey>FWc?2rMR_3t)w}6w#8e`MK-PZLKP9U!znUy%oTLgCywbqM53~{rSvMTbFTwLWZlj-dClT{hofSC(rzS(v!29w&IG;R2~8WcLM7zW=^_Smb-3RAAsv)hIFy8<^qY30&QTzNv`B(T8M&5;RZ7E|0G?5lDj&pV3M4%gKKw51_+!9ejzQ&5rc;O>4G1<3e4WA^UWh}AuHJea1ug70A&N(3tCyaRM#FloR8fz#6#0(>^lD_jJ897TgU(8H^VMH-m&R}eyB#}T7Uh)-ViK`HtjY(io<DMp7;jiD{sxnP5FR_m{?!f!Cc-zZ(1STGxM{*xllfG=>|(u#aX4Q^=9NY<HIc+uw^Im0FK)$d7QP`rJ}*=TNLV-mY<4cznT$sIIuf~^CykbeGc-!05)O%mB{(p10E9w9vRXT&B!oh6Wd?b^#^*p<7XZCU$+Z9A5t6i{OsSdgj}8J1L^$jzJb>PPpSb8(EI2osYx>m|_+>Q09ngB_lIAk5M@ooy$yPV-CpM<?hleEB_A5|)(i8|rkwg^ANq!W{>S7BvWwBlb@*pyUy!daPYPzU(i&Dxcrcl-d9v;n~bpYI>Y{$qc)f6_c(XfNLf;SXO1Ls2LpYa|>vLwKL=8%&O4KNEsm=1rx1;iGBJ}U!(g86GN2Pw!G(vDy+sJYR_9$Hno4&otr164NodD1gQ1|T@>e2Pk-#pr5Uet`aX16sE*TENr)yAt-#EPt($TfBk<H~B8khu2lQx58}%7qo?-cC4M<*JkU;==%r$HG;m2u76k)obaTp{e_rDo;xjPL9UO_bd+0Lp8*wI#Uj@r>PkS^(|Fc;G|*+4vQHQzfL&S<PZzuO2Ev@J{SphZ?Kph67~y<ZFnsiD#|Ojsb~2FoRtmv)vk159b)@cLDQ(Tty#k5oh%?D(w0Cv3l_s+|-Qf$rSUQJCX;}`<L;!2krY4L;fOxW|MWRtXPI?H6q;lGe+I#gapc5xhdNYx+*TV`2864<mR2oC?K_j}92u8uSQRo6Ce%Y2v#RvUxf}d_-;YMimNIn1N@c7)+UVtf^VNh6~3NbE2`)Ds#vJ*}j=Bxu^GtQ%!;5?e!+#g7F)J_rD3$^5)U?KaUDzP`FS}f&VZ_WF7`<Q5YJ5=@lQjafMbG^84oiO2JHINL7YMC8?9p0M$8^KAeJ(7MS7GH|x|6MII)uO_$Oz_0Ii!Vn%YKP0-&wt0p-u|2z1(@(N6*x%NEB(Yx78`T^)}7#vo0tJq9Hp8Z_Wcyv$>p6a)W3lCy!o%A$(MoUje5j9V#lJ60J;K?kYWddYv?B3H#w&V8@P!$BO}o|^(k!13Y#b<TYnlZuD+G>1~<g=G>gMiv{Kx$Trw~6Y-cWMlL=MHtjTmBE0?2bIjd&<AyAj?(hu_ZkG*z(WU29D9oqD~ydYo<$*+G)UoCI1-=M;8_&LD)^6w&zEF1z{cNKISn>kM_*$_4a+O>d}muKJw&>Z@CIQP(?+)kU+DNMqZZ=qK=KT;4)b@hOI5IWgV&h{LWRDI_OBcjtXQq@Azrq$!An+LOIO7^aYKxK``Lr3lqQ7-p|;ws5QhN9;te4V*2I@kBClyCx<U^u4M5KoycT#a3|NoaQbGz*3m^>q*0H3`j`B6Y4TPZ;dw01JCRL$ZcWFRh>@*8j*hXJfUEw!>wJO=f><<MB6*RMVj)XpZg71j#tZ1B4x@2`nvqd-k6jm-3qEFdGhw2q%v>sK%A7SwoFPgjE|aZOt7gEuIxlk*gH?7(v19vr+iGy?fA_fee5h1KJJ*w<{r|EsbUY?=#CtT`S~6Ne+hKo@m?nZO;A{ZEPxAsx`dq-H@gcQBxX-*wK08qZPcaFm=UFtU*hNuO2L*4~DqGRo)`30~gxSWjTwzt`I<4G}0LmtI>hl4hBGU^2rJx3$@SF90tgk+ENeb6Xd)NUD&ARwA|gBSq?ap?Dv+`Y!XvL7%<M{7mKcWz&1v;J+z7!GW~g=%jirjNr47HNeE9E553)rhB7+ur{F#6Na#sjE$U=g1QXmfmY`jCy0}Saqy)A6%Pl*xgqw4=lid7NOzG9`sf`tfl`d`O7<styFJcs=UB}g^91l;V3UZYwqah=OD?om;qa5@N#)wfIARgWBhO4F^ci7V;h=Eyr96=-9LdXYLt=YP(i)&iGtq_)dA~v^W9wUT&WjKsKncr5k+xqkq<l3}+ze9;EuwA<>&mH^%RWa!OA(<axVeKOM026NLwC4BV{{+#P=q|1SkYfYY5^a-lKLB8bRAm#tQ{Eg!BPG-1dnv(on3@BJ2aw917_5|GJzqhJJ$#&j6X^;9NW+f+;>RAyz&mX*c;I(4u5QrPK9HMvaneo;)sRfH@kahB+KSO~Ky_iTw}fXYEXd^Rd*Ii`{c<1J-E&gg{99Jl9WTYA0j#n8!~vtWc!LrHcmuXCTJx2@Yy7qCCwf)1g%ziC<L;iCrZ#qN+5AKlw?92iJ`gpjMfucocTic&HbZ3eS?eMqc+OPy!oBEax9OAOw@0P)y=?59Mie5d8`@COWfu~!87^e;4Kv-BiOR$R&M%#>qFXK9IZEy#71;oWZOZR|HDimB5&S<h6VxgYO<A*!au~0c056nAWGOd75H0vRg*v|RJfmLgLN<lTIT2;ypbwt%biKi`F?m*bLQ{><*hxg58%a_LY9~OW5|I!%cQB!Xi^QZxLX932c70b+0}HX5XcY@9P$(!oG&l-s#Y-&sl6hyEMjov5icIp910~(;U>Hr_+g&<PU5;4@<<iN)veu#L`a~#aHi6|$Qqc5+mI^B&>`1~}^JI_tw6@b0YKou*#+y{T`WAc^&gP3gU%^2te5$2f2}Gx0(B%c_aB4CFf108*EGhMO;?<oKTF$;ms+@XN{}OrtN7-J8*lP3H6%H9VGeU;(aSeSBrodrjd(f*iQuV@M<0#43$-mQTkO~g}fvMe`_+Vl3L_HvHMxMHF^&8?<m>FBTOy3nIJOr;M7t5Z%70ZY`ag1I5t4o6^5`Q<q@|a1q$dL|qSO@e6<didtVK?osBXba{zR9-OFp?gky^HCxJ}c`6|3WIn6Eq<SAHs=-88A~15)ia4|N8KFnTS9ohWZ+lNw0SS{42i5)tIzh^F<V0XmD?s*wzsX#0>#s2FvGMrUa`<c$k!)5l);Wn0{@CzZ<Fz`U~ttHxe9o6{Pp)5|R=&+ZNqXjbI^!!#9EM<e^ZBxI<Od#kE7Gyz3xrOn7h48Wp>rI{(?Ow^$82KEsDtSE_U&>2L&zkp!rR08KR}$3-wKr>M#!2D&6sM0XAuVgy3`SO*reCWtPi`ia{FPdH~HT_n_NiD&Vh{9{-_OxV`_R1|~W!@QmncXV1sB}o-1H`<tlAWAQTSbIC1JPQ&!Kwtc7LrJ73WnWt8y#o^FZH+=hL0k}{<VVd6qA9+Go7Pg$Wu-RkFq%O1=(nQH$K6nJG#ivnWi-J?3Wgr*Q8p$J9wqok;|YfA!DDweyb@2(-6ARjM?E2Aer@dCdu6gtk?b*kov;*jJ0ndaVtx;d6T-*C(v#DXP&`S*h16Zo@|Y{yl?1E}A}y3^AJt`(F;?Wbs^Yk4o$aJ&S_yQut7+^H2i!y~P+w_rkiX7M06psNWt4t?4TfH(=&*SCqL5rt7wtByv$8TpAGpk^d_N6)>bd=sAcf<F*;r)4CY`^(qd?xY^0D`4Z!fb=f~eQ*ZKk-tZW@J&y8>3%i?&vn4}+)+DJ&33$+qXIhgYWlH1$z?!lv(WH6?5ZH+jin(4kxH%Gf3FKvnC;BG&uq8U<iPZXL&A$OP;v10{#E+&U4%EG^oYwxOud0k&Uk)7MBnfzI}ZR!RPp#J!|K>v5?2xl(h&`{C_fX9>=w0yERZ$u_Uf<#}BsFa<KZc^ycdd&p2FP<m_FEh6Qj3M0&*X*LY+0^8bA)E>jZQA2+z6gr$p^h))#%Ca-VbcJ7~U0MT*xpwbNG&sgSk=ce|+*_T)2!Ak#h0WCD@S+vnahQ(lPaLi~b2za%Y?ZL+ZpaueE@3Bc^*?-7QH8UGJydNMi%ybg(c#&LWAg=j?_>1?)enkd{rErDA(!j&@TR`(bhbKY=*8Alt@Jle;XiyOOLr8_WyB8{fFP<%h0afqZ*>EtO*uoT&<3*`0!f4zPs^Z0wynY`8(tm%Bqirv|K!w$94+MM7BZ@6iTiM?M2NwKw>R3Q0{F3oB^nhsQbRxv1pMRf7m^N*$8rk8ArG@r?(q=W1PVm_t0R}^lZOshraL;*{y*#A<XH3_BlcXHfua^RVVU8@`CyOzV?i+8ov#MZ*2rz=d>Q7VA)!V<G8KAma0F@@6WjJOw8!-xjO8UJ9{NHQ0>wsHlW!HnfWv<0@vocwy}$@p_#Y!1DWwJL7@C8WOAyeQVV4ufFeA4*W)isP3b8=hAUqLzWA{Z~NCpHOl&4D<trn<w&hI24nl90E>TLQo8hN@M1FYLHMu%D4Lx(-JOr5TJ@KaMfLQEh7KL`^om1hRQ_4}vK)etDk*>vujn3Uc`D!(HwmQ`XxRNl&@=dmD@jWo?z6m*`T52)XkwO_ar?Z%1TNZoNJmYIunpmj3x4*zz>nSHaX{!%G2JTe38q}gV+FsK!i?U-pr=o7#(mCaUHAHsgwZ9V}JC7B1p<Jx?4JgHHA7#ak98fo%a#bPRDpFIkDc2-O46F3W;H7uYbr4}<jjTU7J^vJE?(ruw!lr-65AfUoLKO-N~T^(9dBD8hrB3B5hZ!`7}G|+qMvjR3F9g<VC%;F{Hay?{s-(nDyE|EqL!Cetw{vJTJk)m`QxXva|UYa%IJEwndt^I`)!~~xfOtjZm%;#cn$B>x`X9;@qD$<76V$iyw{AcbTM#2WaK3-FI`w+^$G?19j_r*fx8XO~dCLnm5XX$n?q=m-H$u||yBuKK`J6ibEH-u4;^%2is@2pW;5FU1eNndUX7r~%_nD%Hunf?$vz))m=sCmMKcnnQkV6dk}>6w4{=Pj2J_sk#sR?l+>V1kni3f-1^a*%>0KB%Og6M;k~-et1P&9jFRkh_R5w`Nr5m&rQSKOA)GJ@@qI8#jH&#-<X2T{0iK$PrGIq-9u@e<YvBu$`S>qXJWS$)8Oi6n}F`{X#0vW51)~DskFq+HPioa<P*7wU|d0C#(o;w5;%te|E4Ci7^Si1r<N*_$4am<JD^9J6__Q)^hZtBOc>62w5vJ^RpW5bh@zAzxBC3<J<9rfsvW`%-oj`aZ^<XqIs(n;rqA@u*eP6o-^$qE~wFDG+A{`{2y!Zj3GJDMdL<IjQ1dF$e&@<FQU0O3naev^A2z@PkE@Oi#ig<qzX$|a$yJgBN)((?au5c<2M>F@uY|Z8!+wQC{vN!HTrG@!tjPJR<kfCu>jsJiL{I}rsMVM6Z(RaVQoU9b)dU>Mh)Y!C{tX|2;9<m5v6SY+6?Y<%|nBWrUE7omyruqG)`FQN^Ogpo)j93DE`L-?)AXB(IZOV9f-*^@?m3Z-4%$=!A~B91$RkXgkA=D{}Cn@lF~W(cIMV$sF^>uSNaF0vc;;{HB)0n&L2E;lPqh1c6SGQZEd=RWSRr37^wh11z7WKG{}#D5+j14s6Et6i>2aTKa>H1L>^O%8>5imH<2API*^$x<)au75IiEOIkDl!yYm5esWt@Ju^<$^U$S}NJ68A=t6SY&1t0pl)ZrxbpJ0l^1zkf#eW!KmT?<t!_AWV*UZDfZ#>;K-u$sLPqTK*{p?Q>Ru&k)>+@+V@ahM6^dr{!ve;QZc$d6`(Z-I9`pVbrXmsbNDs6;!yDQyygAzJ`A{y&vtTc$Q{3h8S3e1^B$3elYUU45BE*rw98&3PJ<KXV+yq>PwHxA{S^2F|KAMTX+jSoEAx;9MT2u6W9A#%^hL;?8Eh8!Q@`i<0Diiu0`3i!gGmaX7%Me8jEHM*O=9$vuwX#)C$J0v6iG$zl0Sr{M>=#y>^y-o16Yu!XEZqd<Xj=Tc>rOcT&{DH4f}MWb&-Li1Q-MkusE<9N973$gB;^9*85!zBBfoN(!#@X7A<$)U-U&mo5d$}J`gWkzR1Pkf3;q8cdTTq*oJYTVe~Kl$ka=I;ZSMghzIJadWokmVfbM!EBIkMJ%ts<iaLaihnzK441^c(2g~pbeiZXYk~k%5nO)m(uzq!A)^w7}0bE_(r|V=pKA}F6EFy?yYNOBkBO)fv<z_It6U)PGoJ#yR`C`jxjGpA23(P`S^y7fFnExW98lu9%1v`W)#b*TZ92A67t}*rb~Y^RTSpIVBKqH(8Y-I!9YS8k06x5O1IShp)()QWFyTAM1qXX`lx9?zi$6u>Ue74VjTxqKxc?<a?6t2*r;`BI2Y<H>Io?L?j2BW!7XPc|ESsGsFe^MFqLwusI34t5xp|czBlTDxB)*(jKzf(!QMi5*7-=C$0qIkJWgC8^4+*=wm`x4u`g;|Cj{kYIexH1Jj2t4V!J)us+<_zT-dL>cnPq?gIr%PxLgN`{D@}NKmpm>q+`Uw?AkUT`ZuYzB=V+1k8w%)E~6GAY;VvwX!)410+5R_N5DWyxB!Ombq2vL0~K%?Q7?41@+KQS@V=DIlz3*T_*EThtx(t<DUBQO`Is*lDQe3iC@b*o!PKNx#G~t>CZV6<QEA}{9ey@k_peY4yH6(_qSiXu!BR|u<4DXvj{k|RrC0Seel=f8=KmN%uzh4hm^}<S5P-M;qEq?UBn=^4-NjirQ5yv+s1-{#t%Y3GG6IoA2H4?gsHsC3&RA+Q)s#PJMOt}pwck8lun^ZOh{6!cSs#*vjCvIvW6Leo+EReeDcf8KKAyIpF&NQmjm)_cTL>F*2BdAwb?m?#3e5(7SwY~@h{yAD`rTeBOL)7?pTMVtm?|anQ)I0X!<;o_U6j#6TA_D4$VhTA{!moCcELrd@&nmIY56hULf^%k4-pPfg0eV(Z+qLVt>7pcXwjLy?0O(H5US7!VN}D#7rNjB3U%g9fhVD$frhFsGBqFfkVXb}xOhJC`NW0R>!4lv<Z}QMq-{g4P4#)dC;{U6sc|%FM=&~vJS0&TGL8#`@Dl&*ZLulV=ucuKi7i0nzpokrFRZ7ho~ZoremI@vP4sj&m_0)yaCiY&<N~AeyIQRkvmoZd159nettSi1M-#B@Wh%gXOxwzogBL2MUZ`|g{N^^)v}}kCUM|B>r$&pN5~QPghH$~q=Ev=B@9ao=p>?9V^ER+5xyH!X=?R$-hRF*=?339GP&9FGc&^=8h6?aHktWjR*h+;)_m?~IQvfsy_xv#JeK--9<0(oc0P?9W#2s><8<Ps+FD;qwVf`<L6bdi=VGwY>c6`9n<JFDz{~e3g=bb%}j{@O0Knw^LRbq3*v3Gn+KYd2MaNm>f8FHZMsE5-}Nw-QjdC_Q;z-^OGWl6Y~t-Ub&)T&Jd$-+e$)*SPV>gHns%z_X|@O0BP*5acQ{pJqcA><uA3?>`tO6A~!F)E|^)o(MkO}<z3aGy3j{RlkkK@VR=+ehE~F7MOe*R^uFa=3M&P3eyU#gqj@(V2uH6l>bzB$G#&5YtA}Z;T890hxf+P&G?tsMr59Ailk2N?##4`)t2plnNeMv`VpBe&Lq}dZsQKd2bXRZF10943DMUh}dF1Vw|)FPBN=P5R2!XD#42nr^sikuN7-&0Wz{8p;QY#u#APO7i{3cMuC@#ESj6pU<}k3+qIB|Nm!DeD~$ccgCD-}0^PSf+c;2`fb@5Vi-#f7vod;y3T7-?wyI`akMBezjXWa)+`mrFWT%0rcpB4rQo3Fg=I;m!gPBu7PsJq)V!i4gX>(lN7MrAOm8)w4+nfr=m}<e2Tgi-=6QhJ@0S3Y+2KJ5JvlESJHCX`SKo;Ra<hei)p1R@1p7~?OXlQOJDxY4eSh0x(0knOf_K<3t=!vbwI(Kf(_(6@kXC5?-*t0XjTG&K!@PwCEmO`VXsUc_yG{nwD*+g@zpT*7M;AM-I6>zWpZ9ub=I(H!RF(MY<t&>E<pj9DL7HQWkvCOjaDD3~>BvBffh)PdAoo?O`*kmE{cAIv;n2mRoqHHWh9N8Vk+=8`cYy*K+bgGxu(hoXZi;?Hd^_G<n_q?8B=!YNENddl;ocVO?(?;6e1t8g_=^2Dd%x-!ct>*W2Vo66Era|YBrCE(QLgAEXJi*ErTlZTidP-^I$qTKCQ8P#<&qk5I&Ve14E#h<=<q6Db8Edmt%;|z;F-J`^A406;C12sRbyQf><+UxNS~Ty3AUE4vK+OM6Rxo15AVcj8>NF494f<~O`*?-$UC@SGo|jtm(Z16P&IKUeoK?&pVzAgqdkFWxtag|K{TIG_%%Dr<pG%*Rsa}Am^diBvITZ0S`gNHK7$mH?J052i2qdlGU>%JNkU9eO9a$waDyFbHAEn~_HyoQpm4g~*U^QgJi^OzH!oHOu7Wb`yHJH5Zsr($XY5}nq@1nwr8Vcmn*E(d_`!s9bT1)iGgYK2R2+o{7BFHmw(D^6RTt8<O*Bap6_Ufy4M1|9lR6lOXWQDONxp5ERrpCp{rU!j*w(DTMg#R&E&hK*y-bRPDbh+dAMFv@0;xEdIOPD_z66wAR*V}8V0uNlV4>JR6RSTm}+!5UsyrPiZ4(kIzp^iN#zg!p9&R{JKjjfoBA9)Ifg=D!!@AVEHM8mN4A5sZ449P-RXw0*Kr6JN(sZSIU?PgF#0@suv6ZMcRIyVdWz^{GgaxV%xybi|~RJK+fe!jpcFh$9<*oE`y%WrrIpkpp(j*|a`+&pz$3Uixts%%%%rwxciVO&4Y?Rjl@`f<uj3-r)E(khNGZwe?Z_1OKRJ)v~8b4C-Vb|XYdwfh3g-=z=uD5OVlHl;swyc0mpkLHI$44tK$yj$I`99WP{<xQ#>gj7qX+9+w3*uI>tssP4Gac`g=w0#g+HmL3(AA!ahxzvhg0JZ0RPfb)&O<M6vQ8mC5ewn9Xu1@3XqF@s8)*@Ys@%(z3l;V9q6*pA#a=A|5spdec2w??A<-xMI`_eNStQcizxYQAaenAw6%i=7G9kU*fbAX5y0ZW5w@jY#dzXQGs!klk=uRa{ZrU51jiJx*j1Q#@Y6i7J%OuPcRuB0JO(2$7Q0AHEl3NN?<t0`oENc0~ia-05vw@+&p#(8jf2I#LDVZVl=|7gnk)Mf<dVFguqZ}Di4n9W6&R`%vfZ<&ZlK1j-dFCGdno**Cs^Z@|^BiuLkE?{Lr%LE0%lg~N82qNNeZ*LS!(#|Qt3K}j9wJ(+DBZA01za&#osP9vGh;>Erv&9-)knUSOW}In7@pS0Q<)0e_ynlV`uGH;1t+vvS{#@o<nScD;b!q;u?Em&&ryqDfZdswwi51%PUKt-7vHF|>Tmrag<txt{rS^#dKrp3fATCoh59Kae>R;DeL!%3#HEm-#WlW_sV4>~*a~${eB?s7UD3Vcyz=ahqicM;G)UhV-JSIU(ajgURR<3G~y>8UCy&%00bJmV^{Kp&#e~eoH!WGeD$ZWC2_PG{U9C`dY0f6qhe%J|bb!Xz7J&`T+tKyAX6|}}MW^fXEMc~&9FgiDOtm@nNkN`)<rt8HC!NGw6;Qz|ezyTUQLWKBf^%uk8j4ybQ0mD`n2I%1h3Xf6xKr?OA46VEa#(2S5xI&iKu@Bm&?Rh5x!x<VGRA-=FRA3(<!TP}A3<oH<8yFXS$Qj!O8@yQIV7nn?fT9EpR9LXl;7)AdK@E9RH<}4p(2!ZACPzGuSUN<{t#7qIXMgHgbgk58mKaZ`4qr+nkt{LPX&#4B3JmeS6cbvEBD7jaOjuMW6-ml+l8UJmiRm<=()=x&e<U18#MNIDcM*TH$Fh>tv<@Q@)H&R&ZN-1<SFNkA)xU46G{67GzdbZoJ7cry;Nbo7krC0s*@$pT@5Z&8t6@E6lwp|`G1EBB^~wCyCuzOf64vp~*iDmX{*$NL^$~|P4V&_Ht@&_Yf3B<JY^i*1q$PH1tMv`XtY70by5f58#g9K)`Y2Dew8~Ezbx~s)ys<XJZJJGUKWgCp%>Re_@k*;*v{<>?eo`F%pnu!8h`l#&G8!3J+vjxUtoDfMtQlLa{$8VN?yVihWtf|>^!7dD-yYq{_RQ8!jJGcl!qTo^X+}T4dmxtQbVS#Qr&dRwEKd!~U-7;eIc;xj(Ov1L^>b|oXLO|>HD)?pT?rB1MG|sn+$x+NWmKk!&Xeq~Mr#R?Y)hHBT(fAUXJP>m34)m@=~Pp+O_bmWqPGjp7-RloEa{wkT$d?6{1g8Z@jJC2t71AOXT6%>_$Ix1jl6m861fQ|o_KMsFsnMga_{KPi^<Mlp7~BW(XfAQf?XT1-YRyQxW`M-P5iEBw0-(StxP_56DvB%`YI{SV#M|>)M_1%1bopZZkSU9VT=?O-56X~iOF-82Z0#@^308`>ie_e_s1A|=wRzWGmMyuJXv7qaJINBwuNt@0tjcl>{}0oLRnjn7{YjcUK+)?+HsW~Cumz6I30nGczIkTCvCW6`y)NlT3&}l8ad41MZ_}PmXUAfYM%voP{oU-QP-gqKWxKt_wBwdcL%WpCmT|12yHn-p>2I{LzkFu>BY*<^0taQU+&UjkW3<dxB6QQ+$!I%e5(*&i|J%6ZA@unqGzMU`AaGHMebOdA-FM&ycZI&Q?0dJw#qgM(d>`|6JouHV*Tip=IufS3X17pP$)R87cY9G(Y*tso1(Tcms<4+xPonx)9qWukKdy2%sPtkTWp{7Q!7`o1c<>4>@os}x;4~(c_HmO^S)49EnC|w@M1P;1QjbDZl&>~%kZ`Szg;^ezjiTu?8abD)i&QGk(|TP`1r6&DpUy&-pHrCBInc{XY5kXxBDKgD8`nIF_2|3TjK4|VHwnMATe?*1HBJLVaK(CTK5yz^QOPv>ejK&DQwsOa_681{S8}AKX!US8X!S=sSWpy-CZ8M!h<(Y4C!Eat~om(ctD;j0{r<i<w02}4{F+v=RZD#CLF~b!qP55$il-46jpQ)vLZr`%e$Zm@$$G_+<)xkr%m#xfimqBElRjj&^VEc4I5IhtbM_4{rkv><uXc-!GkU!x9bIlkfLAIy2Y;vG>*H(I5msKa2xR}hM~X`7_m#m3MK`%^CDtJxX1U>?cYAl*ixE366NE;k1ft}qR&TBrdWcw_g;Eml<m!)W7aQG;;mRqihb4m-p}^+{T#Bm@4Z!a2f|0_Ox7B#=dIhsUgNe|5A&V6&9~b8+ZV0GYKQCGHe2=OV&~sh9YjSSetDyF#__`|*L>!z=hdf~RG2jVXJhT;4!S2So=zm%Ni$tclA@ewAGoE*@_2%wnVf6p-fVwfDsmEu*CL`_l?aK4OBR)!TAq8GnT?gA6j!NKqWFm@h>Bzdi8g2fkyDXlj`D~(j3&A95zfJJPKF{m*@<XQkLls_fYdx7Q>@wWSNh><GBytqg5!V;hiCXE1jok101(%+Ij3_UB_$>0&PUlEW93EUoGo&_btI7I7Qw->p~2alX~DZW9}ZsQYbH~tZf%=NvXYV#j_dle0;`EVhT6;T2l<-%xy`MzX&sr_amFl^ZrRpZN}zlM)*5}|W=3}e`3LkFfj)nNK4X-bW?7bXFat4aI?F5x42iV2TCnZib{S>YdBjqM`MST(Ppf+o(Rw<GGPc>r^mHi`{ai8bRrr~SrP(=S<S=r2*;mR~&qua;qII7>G0TfyOUl<6ON;Gmr<-r`{o0%_$AhDTb8$A;%-u^L<KHswQ2>@5oSqd;U^b<$%cE(B-DXZ&+2+4!_aQFiJsWpl+y8_@?<bqxKKXx!LN+9{T~}9geOqh2F6e$joV_#SpP&B+)obeRWZ4-{(E5`VVs(7(SP4^!ub8RYDoCpZXS@NXlTS`gq-A9Rp0~WzxSAymC=xlgt$-VLGZ$=MRXt}vM?pMCl(W=RuNcxh;bnRmOhdQ4cx5*GW3n4WTyS$+>q<R}+T|WTPN#Dyg8@mVb;6ltR3m!IdQ?6Yo&bD+l?Gf6C`}*P2hezE{H2io2SJ%g$N!nz=D85}_Aiw<(4y0Zcf`yN??uqHd+d2aIy$MzjF#w2Z4NA2T#dFhqk?wPGdbaXft0@&=gLPG#cc4^U7}#1iS8&pt?^_SJDLT%B#SN-kSr@mnKi6ed#<!Zk-{qq?pRova}=ERFMhEV&&I<QNI{nm_0N*-KqB^ncrbkUMPesNM>PWx;1>wYCo;tTI87lXS-gxnAzQM+iWRdEAfpJf)(TTz`L%}Q{NR!hj0zg^(UzDM9UXI9|E~w%{Jj;iK{D}5u9jzaQpaBb)>_?#?=lBQOR|c}+0lI+0)YiEkDF|9&ZWVeDNjOS8*px#Vg$$4*PPbh>ZZ!oVR|=~=+WomR2tP)rzD>2XtHojZwkwj<G(+&8;npl6RS<z{0Cf@PpNF3oi998!Q9K}OgJ=CcqWP`zgqMrLKf9=wB`DcN|>a1sXpk%Mbngo<d!edpQk{NM$0ZmrVDXa4Cq_|^jDSmoi<z?csb;S+5lWpFy-@$v#U_`6n^h=E@ZGYUj)G_jTjVTe;0GjSMeHjLj7g&rxeqLeQ<1W#HwmFe013Z)Uc9GsZ5Cn{KC{hLV~14t+l|&pq<{K1EO;<{zOrZ+!DDlbocJ3ag)i`ZFsl@vjD^j`?`R9-HUCnr|iQiw{&2=I*6ach_j^{qeuy=$jY6I&L&dxGO&h^Ktn$kB|wNu@5(zUk3RR(QC68VAWN9Y!|lRFMT7tkZZevn49bE%+;^Az#GEkruU0IaaVrf=_?8+FTkYXFF=yK`dXX-!hYVI$4gF^3vTLleY*Uo^rqsx$cRF$g&EgeE+{#hJ?0)=j%DMpI8CdlqtNv-8%M&pc%CL<MjyOsONR)tl%trb2FW&0mNZp(o;^30i3q;!V`CnVznzB3Sfd$La2J+9xR1w5fIUnP(f4P?~_|jbu=c|ywtZ1!uG9F#FO7?3}o@G$sm_Duuk9JN-yrtz?fdaDky8tSiHF=RHPMDBo&D50gA87xz&9$pwp1G&6Q@U$uywQpncP*j_DL+W0f1Pi*jzA}`ef8cruB#QHffjavvKB`(HbyXFPx#hffh3SX2okNZzwh3~7*$phrFuBL?wvSFdFao9^cYs_*p08u#SF5M$mg_6v<nMGvWUJbghPR+3H$^F0aIq9i3O{}Qe3D8-jYZuT$YWGAOR7-lz4<?t)1@mgQ(+ao}Tw?JS#Th%z^Is!p4sj5Qj9WFQd5}jZZvF@g;`aTt)g6i2t6Bi^sH8FfEYmu&sk2l*~eXQ+Tp$+86~y)c_zw(5im>=wT{J+wWt`N_nW#&B1}NnU2AK=h&u$31-m!e25d=J~f?4*LOCr2+4%(mr|HK)nsk(Uw9XF_1r#!@FUTlEtok`x@sbzKV-9JySm#Hp=vAi@_afND`O5}FNv4>sR5U~4bA08PzGSe$*UrKuQ*~D{YyoGZ&O)`t^Ni#s8?lzdgW@f=qKCR(>Hvc)s&lzWvftE@Op^sNWAd-D9kJVT`mKREK0%^2a2_&I+a6U%@Xm9Hfa_#3d5Vlg!`{HTvQR5t003PA`GM~NWHd&*AmC<_w!9_5GCz>M2~cZJzBA5T?aoc>H{$129i|C-T98V<{pOx(Nq=H==pVG#uHVQf-#JPa2#b~PYPID3fpWO(-82-Y9)Byh)HB1@>v36wW%=nG2;~U_umR0#avvCjs^u4-vA&Xitqtdr}liwCe-T72o$qnjFi+A^LL<w3-3z!N@*NIj=@BDCJcAuu93*29Cis-)oI(&Y4L^KtYo<khCiN$%W{H;O$CPjufZ5ctcu0KEz(0_oY|X@#?~T*Z7|COIdR%a>NqzoawnoVzRNWX`q9Rh9Co$<09}AdIcUg|h07yh>&-p+>n1orzgQKj#A}FBy7+XbRpe>Mb983-xws4Ky9R_taz0iPtCX#pYg{>ks8RIJ;A^Z%)L1XBU|%ECNU*o0o3n1Skp8&ushFI1qfKT_MCiXSh)=PibcJ#!rQG)MtGp%dIvnzEm^wzqP$Q!1t7XtK&NyY6^pbUbbwj<q2o7369xqs>0F6X?$*`@|GdbC#CT^KjqyAwAI~6<smzq!Ryttrg15r)gGr-5ubO-P*+A=T^77u8|c7*Es4xM)H(^1?$gm^v|hBtJ2x&EaE1VuH$MT5Hzn_%M3tq~o=lGH3fiHxnIaO9|qlw0T2Fh$k8_z^Z)(jBK%-6o<jeE(gIttLFoMO%i-fva$2D_)S43_VoJEYR>9br6HLySBG}pQ~sCqIsd}zd0KYj9x+d-FjMtE-cP5%?6m~r2ij-jGy{`k+4r%`z-BVryiRwmc<^-2w-x~nR9CKKO)GNCW&vjvmk&SQ>(e^4OA{4s_eR6su(tD5NTUF>f1vgYA}@Dq}}WiNDG|+Fq}bMXa~K{n$EsRH!9xFZblA7ZKjJnl5EeVB{n5RwmyH;<|WiB0k$bOV}lHAqr!R(6jW$`4Jhjp1YiOAc9#rPD%z>8X{h6&0|3HCXEjG?JpST*8;K!pLQ!pDs-ecOWbUcqbB=sQsx1y9zv2Pt%6~CwiSH|`t}hG&c*1Lq6QX15E`}hWhB2pI+&4Jhz(fHjIW495TvDa;g5I14u;Q1%78oW8j5kA}o=mKyp}<i8J?)M*7)J~dxXs?tU=)wk8j!YM-!;I{Tw({57$$6TN;zUMv;k2WNR%|vq?ijXXO5M>A}ydvBQmUEjhGT&99wl3!*#~stgW)aL|fQam6-3dTOD#Q%=S8p3V`3PUa{J6)VqiI1awU^j`=0+rM1i8!L=?Jlg$WyTj(pTwMWqh3q%<lD>NabYHggLQd!?@{m>1zLPeGS-g)8H%(g0PzG6emqVpL_i*#VG?DQu}1#Q;Blg`m1i6O+>ulk`F;^YWE*eiHq7B_477*Nz^ChH&z*n4Vx0Wwd7kRNYG76fGq8T9MvwxO<+?!bWg0MJOlLQ06Yw6_v%yysMSTk<mXz2{=nE4{z+BXV!;=5r8FRXpO1zHfOIPIJ@!yOU46dF0PJs&*U)qrTJxUWGsR6f2xoisf_)LXhbJjivcarxe&=ivdZvwd_jk`T^E0#*$A~K$Ih{ag8iVEO5~U(G9G|!p&Ag#aZr4Di|FZH{4iT(-cedgY+Nvf@n1|O~4+*1<hotjSHUV0giEr93gj$ipzlbf`)Tpr`9gKCL*Z=IcJy=*2%1Cuo9%DSz#FWSc(B77Wtcm<stH&Evfn2W+JNTXHdvj39X^SQIm4=W6~)Nob;#3=pt1Ol-rA1FC@Y1%TTP2n0u;C+7x5(@&ztAV1dSRNj`#9w&wA^$;ky~F>pD7Gr@)#*!^)Vwe2G`D;w>(W4L{nAuLqm+F`eF4^^?JTm-?Uu1C0;8|07nAyA4D3{eLZpzVuqQ8rbL*EP5q(IRE>G~<oNMCfhOL`?J#TG?)Pm6`V^XUhXu(2}9B@{b-Lk_qbO6OU8<`lAGeWpoj*zY^sEKSw<~_&NDX;pavHF({Y;6NJyk=BLf55;0mtJ@xx9j_?_rY-k={*y+EG(ND5}Dp4Rr{U`t7FKIphX{~&L+<&gu2WI#6%gCSy{%hjsCTSB|p|(P>{zQ;&Ailu-Vg48U=u_{W=GTx~esmR7@0g0HKbEI<QL-{n;$y?fU*M*H3n6(M8)TH*qzE&B5#909yzA9cqwZ{oU&RjO?=p1a3i7JTEVH7IjDIs>g!o;MnixXdW5X%^pq{6V#t(p5p1!c*C}&9!7@!fzHmp7<tUZ}6<w&b*R0_rVdv+d1ts#VDp!Ho<C2m!$s=`9hZg5;-Fx8vxCdQ9EI0m8<WY03b!8lh?J4Z4=s~V43Y9Y$2*FI0gEVN9Cdga8hCvF8%rSU^k20bAiY*udUzhf1vS6*O}AIx=|@L1*c6p``vRy;E0k*bdSv#BoWN4BoxPb^2fIeh4mZ*hQ(qXHSMCd+)*lp!Er`EV&(A~q$pTyh`=Ee_N>b-Es;I6-m3r@os}cHP;?JlSDYuO-&~Bs(B9my}3fY)q=o;8+8LBe~VdL5D=}e{53!V8}6Qj<Qc4S)?W+XeB4E5(p?FQXYR!#30|oK=Tg6i*@LskrJ}+m_B9Ez%H{slV?qanRt-Nf)+^-L3!i}wo^_DHcPHJPvs%0nPBJk=r&&JJnHQQhH2}T8=;fvy!L8(a&mzo*JGbH+jiFn@XbrtD>o|PLsFtHK5aGE`&r~H4$4n{YNOL_T0jXlb1}4iVm&P)Av-vnxIh@hNAwpz{SB{Z2fQT^{x73b)mdo`=+@o@*RKEfEyOvf2)QUzm}Zj-ZF^A-PvFrkdCdCS79qyflmha<_C#?XwUUI6Uy7ceqja!iL?#+9WC<MA4Gs*j3z)BROf<7kym0uFUpT!27>+V@b#&T&h;e~0AD{H<%=7LxStu<hcfcTc4it7!T7Gen2203E(|)zoO|g$6+(kkD$dnZBUfUwV$XAdSvL?TtD9`vBzrxvNjfDO$_G$>4*`uHAB<qv?`5D|(_h%H^&COYp*JYUE=eHH2Jqxq)*p%Y<To$$L=e)!1VCt^&TBYL}R)p;x*Xcvk#P3hVzXhoZF)>rRN=j90He}Lt88(gS2%FhOAa0|!10jTsd~Z)vrxQLxRdtU3ijp-(_~la?k{|~OISs2;r3UGtCCmV+6#8ss0wtXN5TbDJB;lLfJBQEMo&Q&S<^Htx`w;-ogBqGJrZ}_9*30#C9m%=!@VhxW8*m&EPGAs_TBbN2Oa;tN8RdL9;`-OuLmRW&YAg<+Ai(+(1~FSyTC%h{#fs|^kHZU##D&wAuqeS##_f2tLXawdDZqJ>+C&ui0g&ejZ{Wh0Z<IGQ(O5iM<kZUOQmq~rQell#>Agu)cutb-1(FybL#SSd6B<AnM5o4_>J-GWj@;p+`(53;2qUPKz)7tXg7ST5y*=mK>1tj;N%;2<6C;fOk*fZ1l<o-wIS75cn?@^Zy6)HA9h!iHoBxpnDcoz0Dfqk#qx5}EfnctY|12Sva7VD*1kki9R2G1#yb+<JT>@sUWvfB}S+!k8A#qHRTK=yJvjda-z<5y-<4d;p9kEEf`jnt}78#9lB^vkJSxju?TQ>S^VMO>6qBG0BIxjQ$C^mu#R8SWUa<MA3B`|qKNESCAp2`Kl9{{Pe;zw&~KDzhz!R;pIIKTiN?Ypbr3<4h)X&#a`A=Ff>6^}kR&NvvPn4m`J07!?xzWOx3XV``{`p}%z{FesP7`-+!$Td{tX;`bb#|@m!Z;jez4=v)r`71s_kUNX|N%_;m{A5U3mRyFy$0$_0rjO>{_&g8iPB6FBY0M9rKAQQfM!py?q$qtKkf^U?Cw(!}BJU=(s35*%)KBD#<+Pxzg^){mf8Kpz`o>uWk)u?&0tCoC_U{bo&OmS2XLrcV;mb&OKzo*-6$JCk#m<qdG$AIXm3>DE#&YR{<FDstc`ChW5MH@M>4JnM0*1-*PX@Q=k-8S+l|0O0B0S1W-~)C8R>5l;W?fU3XT(VP_WCtW*$~-?@GcXx*}aZI;j=|IRzBlS*Ef%CpjXg`u&aIYU4*iBb%3KD%NC1KjQt#WsZJzqOeQf`G>M3s^FFbTe>}L$+qX&=faV&0#UVg7_gUU8M)Id<B#Mp~LnG!GU2ZP4L{u~0Yr4~#tIpDOdnnzIGyw^%l@PgsgY9b&$%CznluXsg`HRXJLQdnL<68V=pW`xtq&edoLCi-)Z^NeQ)ivBN`-lL%PiH6iVlR_QP&XKVQF4!@zh;7`p@3Ja{YE2z#98`-iRs|$QPjz7C#b<O7iZ-pciJFXbn1U@3F&RxuKvW8Oq|yyLPYNQ<R|b6N=IqjRK5?D6R#?#{f3r!_*j_#CMF-g&5n{?Ao;;c0(XAhV$)#!J$nbT%!3{8`(KJS_oYy760>?i6X>z%9wvfnwh2q6`P4^h8gf&t(TYyFf8V^_CMuPIb%F#{z<SDke`iEK1j#ycyzZS`%^uLYk+hVffMKL~4t1RDoBX5x;LU%lH28X{Tz?*C4z!y+_k3L$#Fo$1k7dE=QysX&5q8lR3<<3v%YM0krG~pPWO=~?2S3VgwhQcL31G*a6-hNHB@KxYF5{VKx;V`5(WPSI7?v+V)oDs8x4tv2RY>LPwt(PqMNfcfVOc1O=mzmbL|QX~tcwD`emUQvXlY(!+F>?J33Qa8*opD_Lo};g<_cdFFp$AodpX98o#8JX;bJ52VV%^v2v>{2pTkL9e5ai;7G}6xlmv3G9GQA+Qlv=$y_^?~WH5GWV0tN6Yn)kr5qmD2XT9c;9sr0~8Hk9C=FAy~bNNZeaEf}w=O~ON6U|1i(qIK(uRB6tgkex9x_gt@5lHA=dpp7KlRNn&633QphpX6{v75`SfzOlvR7oyXbuRkxw=jkp*VD$(n>A}3e3%?rMKNJ&jtO*Uk#DDw2?F3JCe;4T_LKNvX5_igt~(~7gW;p88x^o~q0p}zMrezUmjbeH1PJBv7~K202c)T85Qy^}tT8w$&nomgwBL!M;6p8;!t<!Z+;$cPEygo4M3ZIpnhyJvOfNx$7R<@>R-Ms5>+=kNCxT&39l;$8XnyWmp)0T5&dv@Pu+llU#y66FjUF9>l+tWhm7F4}dV*MUoC5887y*e_DGXW(faKv=-FljPW*Z#O!u@F{N?XP$(>On**M$a?TACdozf=jtgiK+}9U|l15Qx@_s&6$NOb#lb^7|yIEP^ExDMIhguYeg$++7+^Uja2@cPe5REYYc0t6A~5jPJl|Dh#y4hHY&j_*{U9(Rbr7kh%&Y!kNRdSI7t-hHkD&?L{b1%X|_YrkcwSZ!RlVC|%BvbMzG<2O8VR;cE_Z9N;~q?QTVP1~Mk~E!QfV?;VA=qy)p<qd-bG9;4zD+jazFJGpwk)whlIx?hDs*#}Zi>^u=+ABn1k7|+eUOO-P2a@^)9loT+q`LTK5U3}dwN@5qvF{i}JtJ)=I;iYRBuhfBKeRL;O)ep;+5(_YmUa`#~=B&EZX0X#>T~!%Q4Q3nvo%$3G`jQL*Ogrv=B<4d`W|O$r=<ZM}#Eltes2(T_;hftMF9H4IRJ1$CElS*c2--4mTyV%-sV6v!-Rclwhy}_X!bY_BHj=v#{U$lG$|sRF-1hyHH<D(7*b#`r8}hQnM;d_Af+AD<`6C3^_Gso*jF&`@GE?Xa#92EKPGrcGqEa~?RYp=2b^zcI0tydLX}&mi<0Qf*Y(!KEh9|={z<iYX`HNeW>xw%+1g>sa_A^22$V1wE0yTtL!+p~OH(-l%_u<$d@H!l(NrA7&J<@;uWD-5}juKiCYaJA6#BYR66X;tw=7uzA1F);w`SPCr;e1fH0mBvX5xflT<oTV1VW;Z9e6QAcYXEo66WD5(brwm}Mf>y2h85t`Tj84KgUdbbf+k?{8D)J%k6VDvmTgds$r!BhT{^^IX6M7#65-0piMm4}M&<JX(}~{J<k<Qhl5-I@;W6kF-Ne)AniNg|;A-#I7;WHY%lo^uMr;8ck2Dsj|BgC>g<wh{U)BlXw2D7#P~?Vc4Kqr<E%=YizM7&xt10hfQ6Gs>Fsx0!C5$A=lsTPt3`wt8GUY9=^PtYf#{Zd$yd8iR1W8iIg%dWk_LVri{6YYKq9^D7ibnVpcqt*Jlw|s<Nf{rprct;7b4q!Y?=_BAsZ@ldvm1ND4T-#-^W&t3+YH)}jX1nBq4lYX1z<F6xLm`IxB|Q}f-a_5(|N<AEMl|J=OU5MGwNhu{@_4g=s^Vl;O(PYM;bB9F4|t*^zTJ%7NM4d+qZcKJ6!YecZO&vQM93qVt`9lE3-FR)7^OMUqA7*mdKe9Fim4uSs>Yo-!#q0<g#P|-I`T!1d!ASs(f<{>weX$E*PS9e(=zVCC(ik4YKhFpZ3>p=iH7NPqW(w7uIRPPc+B{?ul2#8RN&Vh&Kjm|L!wOZHQ*1Ty?wZYB_jj`vKG8L`268*;S~jK}l*$FW}=z4l|6}gPcxRQq9>fbYAFOD51PNG0q|_NLcwW{l{KWE2He4O`cQbX>FCer7%}%3FMEVC!fEI$@#XL1<voS*TEKBGwn;MX#v`@#UHY~lG|GEYtS%#PgR)^2vTMdfeIPezH~r@TENh%qe?{@I%9gEqS;F!BXEuJD%M|o!!YL+Tc8ir4nm|Q$OAQLJOgXsG5(K1Kc-cyzt6&D5O58^)8D{#d&XItk|0ya@DMVL^Z=0sGI?<_c49j>b!-FA?+~IvCubv}rM|(p%LWeZs6t#qoEin#0)xhw%=oF>T*6;fl5-rPB(~OnUCFDgoC<BE{=4s`Q_-_-zG@<@8Em7tMTiT|)U!{`3Mar*#zduGL2#Q-f!C71fHLw$<zuU?YLCxE5BA!_n#mv}TzoI;MLFPcYxHw1F~~3i?W-R!VLiCn`+xjTXdo*9!NCJ^3aP;uxW-S_J_!`>Ycn4m04RHW_IDqgX3+&{BZAH6Vb-FwlK1_>$s*<!$mt+qo_D+TK)~T}`n1|G0P8idEBOnq9_eA5Vb{VP$2y@axqd#jVjb~Fkhqth2Zx%INQQhS?<Pr=F@JE|tZwci1&L26TRvlX-_vO_^!xL;hS!y4b~Z8{f@NM2sX19g31m-E`od{FPGy68U;ChFh>CGjsD-JX(Y#Qu<TD$rt<&7n)iS;Bs6Z72o=SfV=HjF(%+vsg-&u;moET2e1<)$|<^{iIx2~!zn;!WGNaqQO!m?)lFGvyG&@_n-B+v%&b=dL%7j`z_xv8ZMm4h0g338<(vm;a)jJ-K%PGzlp%*=r8I=Z)b+f9vjKou`TD5&EV`yD;LHhKQO{bvr;+VYW{TL}SZs|rE;rNUsg(N6nlMWMwiSwDjannbks4rl5MwU1VLenZ~H6xbOE$3y@?_7#QY&xZUzjj5WTu#&@0)PgDY;aVC~_msTVh6@8?UcU%LXD~x;Blnrm`&D7kAddmofxb7MYH<}mV_bDX*a4XM8`}H;XS7=O(;vbwM`CC20Uj2EiYHmHz}QnP@0TQ-LV`R{qtF;prWaxe54Vma3$&SuU?o5}gJid*9gEDwgH+X$A_#u?lHlNjh@3;T^ZP>XxO`If_#?c#HMt!=U!5ou6@%QVn?Otyo9-}W;gY#(JW>(_HxEAyZU)uzJOgXRAWrK(E_aXrD;~zig3f-!WIa3+L)uy=_&Az5u<t46sMgcLv)|Kd7dy#s6i|%ARf>Yh_*sT!E#~?d1tWdN`m}jvhFf#x(J%6K(<#uJWSiu^GKh%I0=tq2XEzv%%*jA-Q}QGU-W3tDA^~bXQ}eanQVGaL{ghwDbTic-_Jmcz-?R<R34eZ<8#L7oCZxKx*5e#1PA87%6`-~SD8vgFX!<b+%xnQO%%}@s*Zi4}s6R61q1VjYw7=48ZhAu>%^mU&xtkjYR6yQs5;1xf6i|}G78g0ZW&|ANC1N+J985i995(wiP@O&!lxT}?R}GD=0cAg54MWrd4TQlZJjOeDu<4zr`=vieBo(LItsxzE5Nlj>stlfX_1q3ob*J|nhS}<MGXoePxQEV9+s(ERw>S&w5qeiB&SZM)VQWblrahl%oo7hSoDh1B0+0=6X3mhLBs)9w!~Fl#QtC^xyPjjXeato6rHN<BAmGhJoFSL5?AHLqLl-k|gzkwEaA%`lh#e|xTtSr3T%!y4sDJ6XpQl`2BLQL>OvgkGHB6<hTCt8Ww3dU{3m7`5zaJ7y1v$hXlUR>%;_6umX4B*a1Wq76gtI{g?K@`Gu$nK5(Yky@dx}CM<$?geHO|)wIu)@pIm+v0dksLZweUT>n*y<eb$e2_v*eKd>!R5w&KvaG^T`rxRG4a2Q^hZS!%KnXtx!dXXJ2I3au(ac5&jtO;IBW>6+kurcG-J=o`OvfU1ksIX}H_$dGi+noO#!FhF-6je*eGN_LMF402ILTW7lT%a$g9z=*8?xMe`V~$sz~WJc^+wO;45#>_v=~F{tZ{Z;2o_N&qNNa!Kg=0vy4XhZz&F3)5kNNU(7+)e2P2I>J7hCkpwx-hRPMC8lY9svp7WaV7<dmKm&fSqAhna9-AX>>L{Od9^r8YMW5!HfGWv2&TH~M=s2m@;9ylfpQB=r>Pe8C*lI@G`N3KPKG>R2&!|&efxTCBM)cAvf=Na^Z)-eq<eEV>GvHoqYJ*>9_JBBaMp0+rt~fuKz#gr+<$iAv7^W>jYG+PC+Zt$Ouf@b`=h58zX!KQun|tv-&^^_aa$LvU&bm=ImG$#GiM>WPwuWfc)CymDB5K%L&#@mx7nc=Ft|8+SjdKHs>UP*%)33JbJG(W`0W+510(Nk7HIv4HPuBNTAQE0GcNHF5?K?>accV3HW%KQ)VDDidC$x?QQzSrL*bA#p9$YntZBEIndg4T!GQ&!3dP+2b(!s48)cg=uf0fh;zI&o2CO=F8S8Aztj?~m^Yy$NZD?m)My4$wG%U<wWuj}C3<=fXAO6pX&@G`!0R`tr2z;_hQP@30LJf|HZQargc_cQ?Y&8#B5+FBiYTm>wRdV>;UGdNtfEcHGX}lWPtKv%IX_Cn%yrQ6@+{-+83mPvf(4~CBs7#jQXl82^5WOJur2Tm17Q}WN8-GEHilqa(3|=;{Owe4r7-VPy&&escA2eA<lWhc>j3R21i=nip;0oHj`3TNV<kj7KBC;noBLMu>$2pB`%q>5O-9m>FD`}OK!FLsEcr?<-y)=91LjH>R7@?o}Y0xm!-==NVK<z*4OCwN$H<I6#9#9OD+AreMN3OCPz(p60D=Yclz$;A5p<dTCS|1Io3t+n?GivQcGfq3x6aOchFT8$gbgYx=?qg;*bnd#w;ngb!MaU5;!GBQx)dUUK#Bf>y{_gNgG#U7d9Df#CRja>_8z#eDR`Ns&86KH^$}YFUARy5gd=PtE*_lTsmW+!`6DLVGUhTBxw=v8nB}oIW%qWZM1-I7-{9%OS3)D<D6w_S~!PhWQzNk$24T}epzfyOt*iaPFPd2xV1kCJb;F?H+#2vr6jsPPPHM|^?BAP=*&#E^fX>ijh=k46qA@4S1(Ucl~aolLSp1f;-2its=Lv4cXuG|qw$9v_2i%XhIla|^rmf3B8AS*B<I~Q0X1HN};(uXyDIr&&e=2y@~EHX_Np0TLbf@c~z)FwVs66KVmk)ad%w~*xlFojV3nhSTMXHtOWLv07=EY#+=q%YNCA$BpN`cR>f%y&ugndbX{YB5QD^2>`PE5iadX|~=9u<f&Foj*YGhN(r+#x3Ba#N(4997`Ic?Lwav%Siv348(z_cs88OwA<TjBplk9ZCZO@<P9-1UgRR|Q1^n_ldnAA2Gp;a9-jL}oFw>W2YOe48-%5sQo5b6wRJp;M4voJr0zv<VR=9}g-=uoJQ)S7V^tC^a4~oKK<LH{meI$+A|&rCYzC&xH|-qJwKz2XQO+53L=M9!sZ%fg+^2w6Cg~BA8E+-O#h|ofXmD7kSRng<2hu5IF{_%=inB{c<t5|=$?><bRm-cu0lvaXLEA&FN?Gd933N*$h3>1Ztoh_KWd6$3p}1JYQIUqqbkps;;T=#&u6=!xJKDWaBbXznD=iu$P32`q*{9|AS;)Om&M%7D=!Tr<K+?`4QnZ&kvmdd$-{iV#di64J!jJtxc8><-FI`tV-qK%&9Nb<x+Txn*;x_PQ5iFNa77W6+0_(VK^{o<C>JMn(nNWWxk5Pp2a(7Y*jAgoAl#Y#(tkjr2r<x3O(I{r6tF6j|HY}mtg(<#NiJk*kb)zUBTfAzcA(T^v)N`!0n?OuRa{j^-(%+`3`RmVmWmVI|B3?T7x_>*Or~|^V@M$iIK~hvDzZSO77hc4nIQV2!%Z&WUT<jVerzx_1W^F!+YQe24_X2wMB2zqc=8I^Xgay!3sj7MG-nIY~Tp_#*m1t9(GCTv{QrGY|C@k103&-?=3u(WdJ)>i68>KbALC?#JCaK&msz}A<@6o<_sW<<m`nur<+7=v0W4uG{u~<&Hcl23ey$rG1rkICRi2vZ0yIYbov~aX|Qhtbn!RTu!Cghjq<}JO}DfbT6-rSJZ>L*j|3=0ige*ijOM~%}Z+KIjSI%#Nz72w--Q+a8bMiq%**7sY0?a#4K4mMrP@^6wARu1}}N}wMnzDg5NEbP4VeK2&qHzt>RXna`D^sagnE=8q*$yWS%9rY9Uwb_%D@!V%kE&brJC8XmeR1ie>Hdx2!x*scPntc@#?UD~5#6eYqu&zN{Kn;YzIO`HzWD_!iPaKi{1-uTKPzO}(!EPfHoai8P6Te{HYkmYiqAy%+u94}`yBZ>R9-*?~BP(^+#0sztm~FYWiF3IP^8r8&-tJ)o=&2TkF@_A667BXj%yHJ9^zyhycBE*TE`0>DJS*$ge}tCwm(7t{m=}zTf_W<l-JYhmE$!@SqCJ|#2~Q2-eA}M$c_U~H#{>kFq>9<bk0kTSm#EF*Gp~LeZyV0+Iv@R*ZX0>v5TS#M(m3axJ^?UGIh%QQ74YleJoxk8;ccx>nUM4FHqx7ll6_uPVZ#)Lfm?s=0&K3npp`HMC(jqxIx5SqC@F(BlUc-Gj1x*Rkf{B~*~QxX7Z;M>%W3Gq_#0&fK^H%d6l<o&7L=lPkMCojm4Zt~8Rp4k+0J;&>v3j~n6#pbYp@I$Ox!I3_*&<*NkwUrcm8m}?Lv59VDc)2tDN+7!WN#h)%6C?)HC7M$=MkxN06n_Qp9Enq#u&eMP`aZ<IiOk1>UA<)FMe)s+wAm>sF%O)a`{`Dd$cLWkF;%|E3{r_#_nH17Yx<G~HO=D~Wbpk89n~Higa}!Txo(P%Vm>Em|IE`&?zfe#r_Mn*bH@xj$3=oj*my05Ngy7g4r~04)LmlDA|irpqR+f^>Zj?3SDEMey+~RY&sqV|A0Fwoi^U-kZ!(?pZHn43{p{D5sr<xiaZv459SO2Jde1t4G@sMbZZl1D=bK$2O^mdU<sa1XDJFzhjUGUZ4+04*X@TN*_|Z1MkQpm#vC8W!({3o1z&ypD1s;<0i-4$b1l?+>}&J7FV0#V-8dtrR@7UYYeLgi-IME9Ld={u+F}($v~=kDazcC(thyO`Tdus%fh1l5>eD2oi2jTH1#m3MDHFXG*9PR?9bob0UpLs|Ku2OzYS*RlX$~15{tdTNZ@_eO;HY7=Bc+;8kLB^xAPO}pvznJirYE<y5+X+k^B}Fn##RXp(D%AA>eu~yo1oVbfqtVGDBuiYB{NUo846J7cdB%HsHT+EJ0g}`V0fZRK`QgcjPZHp7&8;UrGnM*M;H{6m`^Yq5X6NH?2DCmG_(FMN;d2fB578P$85t0U{U+ShT$6w8cDLE<qAjFW}D<B_bG63t&1*h&ls?JgK>u#SCf@BA0+KSW`^nl(O4&nX4%(mRg4ORNE*Xt->y$@`p@r^A0q`zEKpqZg$Z;r)+cYh%&r&O;|yym&#ir^tr%sKPH5R83+E(<>-HehHN8d-6LzK;H2^<a&UxZTRf}(USiddn5B5vc{Ri|D~~c_{Vz|RjEf%Ay|F=mq@embR!!O7{@@KN9;GM4h5ZD&IGNUga;U)5^s&VEwp<1*e9|Ovxbe^6>O~-gDWszZjiV$EPi&~BdCe0W|F>Y9?CcBp5YFtk(*W2f5Xtqg>!Ns5KjVb{5AA)&r_)?3^95Um?&F8sm#qRI@f(+Cz)U3+TaT&%{mhTa_L-sUXt2Z6c6MqNG?Axbr<$E3kps|j{a~%4PtA6NUaJQ_wnvi0$EGvmw@I#rH}L|sm<TYb+ghdNj1wvA=V_Aj;y_5ss2j?D|0w~XSM4CO&o32`6*dR(=q05efyUZFe9L-}>}(Ic<b_L7cmk1bpUS#ch+8V(F0*i{O){PTvDHx6e^77bpc`<qP{i{s==-(^VZBrj_cLlyA$1V<qTW5`i&LSZSG?2X%OC)E26(wXQu0&yw!IO0dG_IZDM+i&4(;d*D|W^K2RkF925abnwEZ2@<HcR5(Ry9{t`9SonEt2Gt#YZyi0GY16M8)TTRmSWC^o5_dNfECEi^InfQT;J;MQRuA%AimjceHLGFwKB&rU~|X6Z!Qm=b<}B6c#cGfUKG-4Y%*5UsM}9*cfk?=|73oKx+(4gWZMag4!furn0N{KFxq4F6058+yERTOaf9QPK&>tN@W7z|DnX1QbATS0CH9@|}_P=ihNO8}I5JdNWW1(M!@m)_{I`#$OImHIxNVJp`S$ing*aiB`C_Y}mWX*t(WF^b+lWF<+i^*3oeK9&`lXU(7IEhMKnzq8IB|K|Rr%nR@MXrZ%13;c$+n=CRNiZ~POZa~02=020I>30bEx8SOvcMb?>(L?e$kFIaBF-szk*>vR?ZqalZqM+V8Jm$$2z*dbx<;6v@g4RZ7y>vXG>z8MyVQ!p%CC7D(Q3pa=0jEAyXj+KRU&&%F?2f)_ZLu{s&!3W}bYod{VsGghZ0p<!R5yG)PJiATDl+>4qp{)QoHvrVc-3KVqNX3P3#WPxSMOFn%Prq%Kh0|Ny95dT<Bzgi*alA)*-Wg+BTebA%5&>Em`}4bfZ_C*K)$CSyoJXiL_2&GcpKZc@J4ai30(RfLE0FaD>u*kApF3IM@N`?0R}JCFx!j8KJDIQx42Nf`?k%ku(Q3Xbilk=Pf76+#E8JYJlbSV%&`HC1U2DKFQ`SsY7+15^-7u5GJ<#X6<Ab4=VYEXCa>K)RP`GG=55LJhRP4DsJ2LA7mFsq(?fFRM2(9W?l?Y7~QWDS+nLscU;SQg&@dQngkJv;itF#3zkS(E!CPRLa6-b#<OaZV*lA#sDx63&!6;e<*ZmBPIwhc;sNh0?3l19G;1ohV?rWT~%i!CDnej~ramR45`WRCRqBuQ>`)8()?<`A0Kpqc$O_BT4OKnEi^OdT!bXbF@|D83v$!U2aoPB@Q9dk79!Q)A7(ynIMuE?8c_vDbEvZPaw&3Ze!fF)}viA<AOfbM#kt#zlZif7*Y>6muB4Xzo`s7BIKQ1X)b3OenSW+o)vfQ>x+VF|!4#=`0|B2~3oW$)F^9S<}h83W0bC;^KDMp!aHRw2}P+rc2_{R+Vd9`YQH}-fEPGop(%MF7aAz^g$5kmtS`{o)5bj2h^r9MG`?H*TBE^SoG`7N$IQ-FvE5*PqRWQD|AKHwhFly&Y-42_@dIAe6ynG3+Ur3%3yvg6(Q7O^Ti@94afbNCjv%;{{vfz$EZw7dckHj_g*GqhJFhsVr%Oh+)`O@@9FB?!!1UhnlJ;@OIfo|KFY*K0r8}|>|n*bDnUJ(9aB*Ege;B1{h$im#}d$4g<U*%7Wh^urNMnQ4fom28m$2#gnTD~&jqi_v*|@3C>GknDiqs~(rIkj6I98Q>v}h&oI!j>n@ki7W4km;&pI+)^BG485vUClt(ryfNSu~&ba6}yh_Uoy+E_z0_K?{J`(oxG#!p?q#f<ceq@{~(NU0K9$S|_o=`GI%tx5Mz5CMSJuDpdrNfyspijjE5|1ql`LD1`^#qRqW>eMT@lVh@f99)kW(Awk~wpjR42?a+Au#!Z8tpkbp(4<~PYwY02&bJ!t%11VvO5)YS^)HLISZ4BDao21=#0>e5bs_-b!WFwrP+!2!467Z5>tBbe2`kKvt`YbQ_BikdP9wFd28Z&PVdg*6kLk9H8SXT)5eBQ?U=tK~&ES)r-P{o+9>A(kOmbExZ-TUC<p;oQ1yie`e1p~g?2371QiA@+2BAf8g9KZLL@uK_Z+qc<rfJwq5~~2A3*}nbFfPMQ=vl?6E_5gM*bQO;(nHmze4hRz)XfUQfj194(P4?s32iE#$})$C1Jd%X#Y3?(lgw%pe@sAioC=odhiCX`yh)sRNe6kfP39dsN!jjOKLm|vz!IHzM?AK812+1j`teaot4ynfKKflB-&hl1Q!C8(apW)0-YShFy)8H%;NGZDz*|mI{k4fA%3WUjocTP$0!P|gmdq$14{g3B_O93$QrT%%CcjAq+)Nv1wdPZ2``Z4ZERkRLbPVv>VnLl){GC~a{Kn~3Zt|=};bn%~OOOUj9b^HBfS*@wpFaWELH4>wOS5{#y6@*yunX^D*~+PBjbVw&I+0*f@{!quTU+tWEsM(IkpGd$h_<!UJ21WAJ<4xuwe&~P;`S$UC<bSn<ZJzIN&{%=Y(Ua9lSrpGkxqEoe-)z2Fd&O69!V)9=h~v-t6tx84=6cGt2TeK@%-mo-tKm8=8RwG?X}GyRqLcpGp?6l2J-Rq9hx^NdDvFKskR)XXR)9=Y?Xh|OdjlffJNoGLjPe<d==a^8_NvFRL#n2_bU8RiM_YMqQjzBO+n)!7vuf2T7^zFP;yG;V&T}^kT40a8Rk8r&e)tQXe(4o65no?R!zYdA*`W$C)a>5W26_Np%Sw~SYH}jM0{RyJ4?Vm1LF_Q342t|<O~d#^u1z{sxdK}GlVg>fFVB;-Y&?8>B4>fXMn1<<VU~jT;D}c0R8ua1Ijnz4u+0v0;DZ?ob82<p7jmPn!#@d^$L=`syo<x9_aWIB2Xe?XGk3TvYUaii*E&z?L9&OP)8$>!fk&CMb0{n7dg9fZI_gBCI$&BUzU}6k5WtXWc?8ZaU-BCdOfMcVwPzf7cVGQN^BL%;*|2~W4_W(luAK6;#I4^slf$6fkDIzEwvTMv=Z`(>kq%eR-ds}`X7O%Y3P3y@?9U)wX0!rch#7jHK@J1vYGWy6iSQxktkq1@T&Z;l?~vzF*ps%`47=@QXFXH1Z>5}#~b$ma<V1c!b0WDV*wz}4dltAl86_;Q)AJdC#=6nr7)+;n1-mL$?cXZ*>y0UjPVk)Re}?B(tkmnA$s?n0_r0<U^wb)j6PFWd7Tfe@B7{wZ`>Xc(V?yum2+Ubl_;0ZeKNWiWV<;ZX4jGJf5n`4oC5SITCt;02eU<{a%Q$?q%XStzww#h!eee=;0(TGJ0B@@F{NZr$|Gh13L=XC{7E|l5S37+F;Vi)xzkxl`VZ(R9~}ao!CiGu#YeDY4D5o9sH0&87c<f_+v*n9p*>iD-%7q!jxgZi<tnc4L3~0<l*Mjgap)Z!-6PX2EWCh>``%(qJq6b*8%q0=WRqjKwi$F@aEU`aAH0hi&=tj>QGa?Vkaiv$8=@!_qL@NGYcP(tX9uM|mxqH3_<3OGpo|b)iv<gGQ0W9#jgsTQ1p0!1W*2*egofH-8IhzoMnxq-qFAYi_*lgSSXhn`P7Q&S^H$pvV=1RT)Y48I>jb?dWJ9+u^J(fS?<eux?nln}#L|<dXM^RXvkG6CE{TtYDg{N?vy$=}%9d`DrwVSF7?vkOzQ!m_Vf8aZzaIt@sl@Wheko8U%|Ry}r&2pMst7@@+HYV5XLJ)Zu(DtlQ^MO6Ay3R$bWI6tX-NC4K{TSEn)!<POnE4QaSWRlH(rD8c{U@CHIrYI;EpUo-B*3+=RKq7;klC)+c!<8ObK);naIWrjq{X-gJpMI)kr#W_%^K+_Any-Aqf`tqrJ9b!x9opDuAh&uf>x=Ui9bDfCsQAll;&;6>s1P*@Ky&xUN+1aP{@Z>v^PyzJY!AjOnxS7?efdc0$8csf_HA7aWzuU3<Xd^@h_>i*gnDmIG@pJUYI+5@}o^ah>cth%VsGa7U1zDK-lMHr%7rN$g^)vnGGlM8}h?>TuA?#L+oxfDI5mV7)Q^QVMiIp#aq6aK#!?a+MIF6c&!%WXwDUdqa`;r8!nOkr{i(LpFOWYS(9(!*Ire4%WkO8UvUzSf4qCRC3H!);=9G@nji;==~7PX`Q=3R!|b%&rDsRbq3{zAxl@B)f5T_X+T_ZxstD{pweNOFUWK80j#nBJ{P<!27m5lO7(RIUo_W|J~nv}5bBqnuKFPREoC9S>#+jM#PC%?BAkRP_$@dc*FmqOE!e1_PFCY{Mi>l0IWtr&$69+zeVRT1fvS|rILnu!oU8^-(YNAF^mXt=g>oUf&s)CM33pj-z@tY@W=x^R*IGiF2GnGnS`$9SkGGmR{iEX>Eiy)l--58N$(t&ETa{of@!o6-bcnX0v}2<M6N+>PoeJ;cTNpO=y#}|vHSXO2s(DWj)>EXEWvKjR`Hl)94bCRDD}HV~8(+fdcWZuiBU}o}0BE)DRK8MPUdPuc!ncZ1$JRzpK!v!#ydx5UtPp{~euCT>;4^&$7{<C>1;QAC^t_YdzThSCF?MKaqdY23TsTZ5YagcZ<hBh4E>#q^i|Fe{d!d1;ZEwuF*b@Z21C#@Cn5Nj~kjS84;`(~YWd@eUtX90#==%Sz2GZAr*27%VYv#^eAA9)fE}}TiFWQ+R{3-pqKGoy=@=XN!zeI$N2LrE3K%-^Pg=lP;iwp$r{ouM9#7IgQTk**UJ!n02amVlv4J=DUGX?V#P+=)F`}i}@3}U{Sv>y5~Do;+QufqrS9-2Ku)bbMd6`Xwo{VuBZt%q-$yV?6*$o%ihN^6mNTQ-XB^I8Mnx=$jf=1b!ba7D<|d#{n{u;Q>HSAa~f{$w%zIyTj}_suAI*NkS}xX3xB*!UMjZ(Wb`8#lJ^_){GmFxBEP&~+AeHiwRP$BJ$0qR=%n$_?0LO^x>O@n7b)9BcdLopDmWZpR#avlx}xZ^uwg_J&qR7(rE}Yc<6x@^j~}OouqYzKTUch&1qD-$(@H6#>XONsrg@kWm+E&b?fLIV3Kn?7?@{tj=Uyfl5pEc&UBb+a2W<Hf}`ctQVr+UQ3fJHQ9acTCLjYBw$HPEo)!KYVd#z$nxg$JxHq0e+^u$b*)n%WU8;D1UWG`syU6r7QTIXYU>k=t1G_UdU(7(G3(On1}yYtVgI-%QcCMG0#WAd`uyWV4k-sk2*f06!l?j=j+FUB<hhsqg^qLdG?D`b`n<GhF$sJN1|vVc1XJH*TVy6%LQi?)3)+V2QG(84Z=%3YF|Z}Af_k5^bV5Sx0dasbEh6c%7DQQ2&nbf|X2~(&@P!N&d)GCEbLf3kPE-jPF#y781*@4sC}0D>V<VbRxTU9`&Fa9W`1uuc8%wZSi(?uHilxdvnR_Iw5*BUjFwxq*pH=R(|C%T|3N9K0qlc>rJb>b`Q`d*ORARuS>aNi7;Mghp9~nmSR*%wkvNA<KmB*fV_mP&&^L~(0S7jG%ClqZazK3q3BKx#l{J&QI-tjH+_F}xVTL2jok8($c*AP0Of8L{{5NQHd0|6HHU-j`%Gy^0$>w#z7T}<n#kJqWvi3=YvBuy=VLQKtLJwb50Wrko<zP4bGK_EoC<h{+#eKm`=Kb+0B4LB)WwKoo)G@mG_vk)GG2NOM#Z9Lh+y&pYCn%H9qh0JLZvxG+4JbXx(>BG!mGkl+0(QY*s2@{Vt%;B6acd2uV;t<8tKr+jtlYQ24mH=FsM6b-H9I)naBtuRzN1N$A*ENV2yCVttysD#Tb<Sraz508GK40$Hn-X2ox~;IX!QhKmPLLo>eCFU{@UD`=f%tqQq*yHvURLYFCbt0Ey<Wu@i6$Yu+p*6fo7?yi&qX2TG@s$^*{=x9l^trlU4mNz`RZq~n45g~d=_{4o1Z(cb|?`dhDWAWHRozwLzyh?y&R8?h=pZoH0{-feDu)VNv>WMS&)v3spbu(Un~tUjM;l6?<=Az9e_p!j77eU>SjiW)bq=xRbL>%R}~jb5<VBEM#*ELtw3fygqM<tC_F+32proj&IT<Z4>ku;qQGoFLo}bdF?`7!5upQD<k0LYW=NFB1Gdn>WwTU>cf~`MKA7cH6VoO-LYC{S0_AW+vZw%e&twx3+mk~i_&mN1b^!=gUZ(yXoeEUF?-C<C7!R92$qKm(2*>edBv4U&=}NKUOLRZ`e8kkHJn2ywcwMP*N6t_$-87Q$8fl@gs63X!uGS8_${3PaPOf%8l`CG_X7wZJ6XY+119|RWi&Q_s!8#$B!_%6&J&?asH7&ADzMf3jeq?=Oq>+szV258s`mx`j|JECsKw4p%R+(a1r363rkSP>)j9QpYHwN5nAF2(*qM%YS$Xel6D>Nce!&sD0$@&&$Dey2q8a1Q8y{GB#X+Bze7Ead17$4UuSV_ID>Cj6Xqb-u-Q60=-RJJvRNzqy9w&uB^0wocK^}}E&PkZ$mBs4m>44Cp#J}`#ejSc+SSziu#NH1VPO}PN=@1GA$nSAImjH?o)pdzpL<I-mlmaD^133bP6edZ=UMt(_Xx+<rNAB0~IaR_Ya2SO|`+Wk39ku~5OD#Eh}C;Xes6h_Y~PuLltOzQxVYRK`V$F@!0+-j}8XYlH>lXbSSrwL{m<6N#(#TXI)S&NzhzS)v`Lzr!7!|_Rt{a{vbehj{s)Y-%Hi^SJc`!yembl!O|tpNvjnlL(;Q`4Ki#O?gb;^Tzg9UbO_aCCN8IKRviX<6kA`;q?J#*uZz3Z@pBQp^v}k=9*Q!%~|o51<)?SJM-IuhLIMSFJ@-VA{6`9c|V1#xr^>qSx@8o7j?%cH|=!<ZpPw&}LQI@vhcll*-wrGtb0Ilm}6p6ro`uUZ*;=W<_&!9cz_CCGcV0WBz%mM>z_Tz<lD{^IaS_o5$y~OXG|jR<lSyQyy`;g|C?bVFhx$Ac&<v{>GP`9wpG>X{a2fj6@pWkqTtViusm)Lz;_(-ERIcf(dAp`?(H|n+-)!$D`EFKu-dJj2}6Pz#5Hi0?1jOXG1~P9cdCQ#(s}5J0&ZEpwB7SgUzbWN#oLseTth+z0gwp^*tLR0od#GXbkIRemVRUSPu-7!MCx0EVl#-d!1&R|9O35tmExC1So-@mYa~ynTR4`<;+Ni``5c3bW`dXyhfm5W3IcDm(tTDT;AE~&Pi)HdOg^5{@`t!PM5P*^y-F4j@4ZO^7de!0whIW5%0Fw)7@P>y?GKi`SNYtK!e97>IG|qF@afB(hO<`uv`RN*%4754@wbC8Tr;oKN+P*Qq}7}(&$wMcTPWeKv&)Z-T%Mh;Vn3`10CfVlfKJ?MYM?STo|9rj<56?`1&k9!47iw3n)c{7U%*m!&>>dBDbWZm$V42s}X8~CNvXgAcT()j#XAW8SmF&^W`t8VxT_>H7j!Ymt-pjuMxSYhIWVTIj1-<kIOW|K9OVyOdGnYuhWn;@x-&M?br#8vPo!n%tY)yL92wh;ZOu3z`my-q}@gS913Yj&$_4PMgmb)iqNtWB0ee?-a>ETUP&f8jz<T?QeXU=Z^2jV0Rq<uU8cXAVI<Y7*UH4Kj?&W0I##C9giWNf>(4DmJ#(r;5iVuV^1@1N5{*1>8NbpNiY-YvBf@BJ=*aG!8<L95ZIXDc3SRrH%kDYy%o0jeby>oh$8*=KUqzUU?JkZ$qH@QQ@eLRb5aj(JbQ|kb&wPTSd9%7AtY2DjBd9C!o>aQg;T4*&hYP4TXo>Ywl}i%iDaICi+q>3Nv?{f3j7-5%IRH~>T=ya?=HJ@Vu&V5O7?HviV}@S9Ilwg7%r;OTBD?1nXgBcbv}x_U>XSCFS|98;pBqu1r*g0x6h<#W;?DMo_Y)%hYG`4!P>;hnWFK_2BoGf_LT9kZJ2y#9yV5Y8)4ir)g7{UaEqD&~6+HLI%1lO*z;nBQQ?eXsZ2itn2<*>XPn7krXE*}9aY>)Pa}Y{>6`|MZKX5gGNn_w@ciubwpSp8?Un>?izZna;4_s4tr_`Opd|Cg&yq8SAeoOwr#G)bP3%ZvL-$7A^2iKQTX0G*01CX|17_J%AsHo)GD3go$-dxsmDG;dJrEcs$IaHnt0l(YwCI`Ro(&(b^9=4+nFw5_fxa;x=4QIE;&VSODHZ`l-URoZ?&Fn;q*@<DCfO6?EsHwGglvb&mUJA@ny_%)2ZqfZnSmz^hXQ$2u0BOu%J-)P-!Tjs+%7AX03}zoSw~EYNoB~)i47zK=kHM&_y4McI-GKPII@SLOCEL)4YSoW%$YJdK24@uapiktpMq(hD>VtUa9M6#mFrzQf&9xp@<fW9U1AA}eVMexgi!)k*>~})21(XaHvPG?n9*6_<Um^lD;iKS2Xk28AYKl!9#DLf*`iDd3apjEJlgPVrR2>YlofGV1^q7IIY(*)JT+a3k7_sLjAT=Pdl+;MiT9+d=*gX<St{@hyQZnNJR%*Y8NCGihSo#)Vcs|3WXk&iD;)|gX4l+_WtM0`6y%!#Wd!{}R>86nsu{+Z@AKw>zl@K80XPmV+Ug9z2zyvY#{{*fQ#1}Br7+Vi)W0Ele!PNx7({asO4$vNj@071d%|&kStg7xIZBbqfGI&h^K_255JA1_hcf*y*jRH}#TQj;-C=@#4hl!Cf7G>cR>8|So6d(kLZR>a^siNWreXJmQ{Wos&VnyaK`x`>sF<QQKS)&Y^&>}bLE%;<dmWF1rVX*l^f0OreRV$KM(ewS<$``L+bf`Znbd!ZE%HiEW4z~@67D723!4ov_m{lV(99j_Ob#1{r<lUw%5ze^Vu66$7VOyd>{x<FuvP5pm-r{St3{xtMaU?(p<RM>R!V+e`ft4@-u$+gUbcX&pHEe>#Sb`yJ@bfvwUZXzDZjliAgaI^3H5yD|&I#8;(TA;Jh*cOM;M@m^k%4eC3=2@^@mA-YmndWctofsDS{TWA*)V4l5&9dA(;z(uMLz1)8CTRmRJWu-Q+k6~rp2GWUTD=XRZmYGF0d6qz%?PBnVtkL(6tQ%D1OgOEk6H%mV0GmE)KzZ#T1_I6RXzI(A*mDp=eaXM-gxfW=jMHf@x6#a#2%&rbA#?r7F5JO2K4eDH)+kF>FDVsU9u{he9}RXiL0!8TZ`ZkkpY7JA(-0iT-}V8R3V_N;>L#1bp4l@{O@B8A<UB0CidGUp0J_4YoxnQT6|jLEvC2${L6kkoFYXEH{NzeIbXtj_t~IbyFpnhduWswS2;0Mpkcl0U%Ryt^zZ`uF)AT0fCeRrU7kN7=$tOIin;pl&w1-#7wz~O3d9|R2EM~(L5CRnO|sVEywd);#v8x^1O=jJ<7^GVG~j6Fcu~TX$`UI15On!L|iWC1oP2YyI#N+^8QL_Y|=AR)$UO6dtuKdKDX$7jZS#zKOTW}MVU<(x#wd?{<=ME4tY{w#C$6>(+65JpRiP-<u9aO)XWipQ~GzhN>Hk)tWHm@ZdyoEh8K0mcy6jJ2UGlEDb+yh#u$fdZ`^HqJgkbAY`SeKY&BMZy+w@BMpzEB3eA>fx3-f@=p|}Nys%fj!H4^IeaY>t@JJ4oM|D5ws4@a2A&P^cW6v>I7({h@&Zoyv?x&q{4y+)kg<P_raXVgT>@Gz2hE5By2Mq8rWoJTp7dofiz&kSYqFBsoE79z4B~e<qBr5Dw(c^&2lm|F&+81(mzqO=yGJWczWY(m`rT3C16f}s!H^6?ZfO?Sb2k)hUJgQ+hbig)F-L>pSgx%z~C5Y-@Ix;`>IwCtT9!F0=unX}C55stJlSI<aZe6;4!-W5$l|~PJ?y)rTC<u@J`+<fS-)S2|o@V%>Jq3M-CA~wXwF!%+!^bhnTD}zQwM)OAKA#rhQ8u^Hor2VqO(<3NL4~o~L;h<9Rz2^nipUZS(jDv4cgzge;o#5AMIZD-#$7PAYT5eVb`Am;r&<kYl}B@(-r~SZN+l7@9?v+m1);*Z0t9upq+PD4%vqh$pFKrVbOdM`Yn(<K+E&9VPV4ket;-7ks&r!&)ZVA=_(m@|WG9{$o7e_KXw_ZjJP^LiS|NuP!@bdd4owr6s+^}Dka&jlcO<nLP=Z0Qy~_CBz@{tBJEL8iY#$^@7ZUP9J`ahio@V?PHE#jEZs#7&$%8cViGc)z<5R{I0=1+{{vfvm|H3R)x>-fu8e7X{fAO&;;oaIL#dD)yKJ-6!RfUgY2(?xO<0=uLj&l-oPXcY9<2}XHkXYdec=f<!shlQ0e_cM}4}2#$UY<uFr$h>xG>&CsB1u%RnVZZhL?Rw7Dqh4LMDn^OpRmrmD`@N*<GLsQiqYBQ;LR}q=nD7I@mY=(y~{mF)-?@|8yg)wF8`A9l_rS;0#5spZ`pIM)S>rX=0bc5Gp?nj_qB#qJ+%Jmy|JCs)~t=T1?e1)Pe9ArYqiuE`ztL(^;3Q0Qi^p=(R{hA86CVPN|-BA9and^;+pySjJXwStfkD~NC;g#GVv&z)(lj9XPv}jT#47b;S{513Zafwt~P8x2}Bp@^K9gwh`EvDV9*jj<-IgY=faJYB9$BE#%7}afFTd^R~^h6Y|iBb+k`o7I3jG{5S~`nN-d+M{|51kO&;Aa<`9tJdKQg?j4Di{K&_G61Qypg7C#><Ut1EVg?#6vk$%;?eeJfls>`|E;gHyUhgh;zEN26b04wF}D6_u}tD|~zCS&90TDsu`8Y0<7j^?}`>QqUxNS^&w+fBWuDF_MD-ekI(W!$F`MKTOPStwkQ>)6#Cej$AbN{z!jpNek8R69?X36Btb9)Y-AF=sRH?~aaEzdCcQ3c-M1UWqI7ko&v@RihVzS>>@(iry8kvvf*1EHObW3$KwTr?`asUq^AIiASH^He)r~BvWfH!-Csx7!J7cs>~~)0hG4u=I51Ie+u09D{i~2^cRv<5o!fMDY=*pHsLr{RSFBVeLd9V@Rw7n40mH&sVR6}{tf8GK!C#sy4s2oFCYB|zqPsIc{1em(OFP!S8ANOX+HFduAjSvumXkJiZc<P`83w(cp^i(phG{6dzgC_g50vJX;v=hePodiEOW`QYIZW)D%G)?X3|$GsoFh|4#8LfKcFoSmeCKVc`IEBAZvXqA9O@LFU#mA+?N{MmujpL#kGneI&s^BmAmvJj(2sA4LEv*d_4|qFGdMO9KO$MD&1u~4;shdAb4WG$CReoT=+Pfwih2Xc-SGl-0&?Yoy@DqY>PCRmpE_Ndj;scMm9>#b+}C-YY8H&c-Sdn?<_gWZl8_DMzDs{-J~y<$_g;<M*X9;{{+BqoAeF8Dg;n;I4*9&Ql>KQe5$WxK88oGD3KYy!_U$<t*X3DH7>__#svJefVK$ljv7sjT63ob$ln8w-U9zFR!egAls0;)FjfLst|fg(CNu+QtcC?h!mV;db+?8j&SPaD{tYDvYffc2iL~mKhT?UQ!aIsEG)t#*or9)BH5S+(<Pa<jKOD}i5gomf2I5Ll;kSh;S(yXSIsq<xmH<ooBQ*uGuPiA^@v=3&3p>By?}$My1@gkhhix(;RwCdBPXV`j6t6k=i93th!av4Fc&SOfxg(E!40+o=p6Plcnr6`Tu}Ewx=CR|KLGU1C;R|w6o<v9?w(xy3eQT<MA1oz2U458cApTVbdpn}=3h+lvrIO(deoNi%ugBnomX^gj%R0@nBUE9&g6!!fA(qbQU?!v?j+dE)nW&mDay9}To6YlgC&v+s_%IFq@wQt-aJ!C}7Muk_YzfkPWh@zC`jkHWuZ<ShI&e=UmA@wX{3p>W%mwSzv)-TvOU}@knL{C@T+97gxlXvH<MC5bI4*06Xyu;EFop7dwxynx+F=D92=bEuKhCZ}>?-OF1i8<qykPxX(c2#j$^}KNW{5m#a+h+Y+$QY%<t*0vv&f8nze^JSXb;Gp!$gaq0v_rOd)e#Cig<o5HWiT`bo&{h;Kww2HElvCFSi>avz%)An2xTB1_q`a^dQt5WLbin&9@gSd6bl60oa9cmU4|hexj(!L|v*xS1>s;?e9bu_-UW262Mi2l$=5MV9iA?T)=Ei5o?C!Qkw-)Tl&z^1g4k@zL1J-<dVdeIIDl8-<E|hqkd2ySVL_OZ|H!d?sWkv9DD&d)txSM^#(vJ052(CD~~QcvcOVQ3zF)nm*cEP!!2`@1SYq>TR*3tAOTH)q-u4)83P#hQ~A|9H3C(LkE!^%w60Y<Da?h{Dm)qY*KZ~fF%#=%0<i^8;+1b-#}NoN1YgmU<Gzc*NB}v8=X0O*jy92<aPW%iDDzS&B$*&M)Fijx=O!X8$!e~Nl5mL^P13fV81O+RDe<M_X}|2XlI_bzTM?2{qLx939><C|Df#xtUKdx;S^pFx?b1>NG_V2cr(hg3K#kJ@Gvg=?!|?VBLMRLL1DzuNi0LQw75g*(v|jhJY4~u-BvVQ$MSdxB6EW0vbmPtiy8*fZtpSyH*&dUP2{M2Rc)>yk8|I(nwA@Lmw;}>Ku1g}p7Rk$JVh~`Au_%MK<b8U&CqW_|>Hvs@(4UpFx>O3<Wavdb>ayA3B|}|gba-_((Pe`gvB_AS47|w5)qx3RB2X>6o7YsXjpk-~nLnEg7c1ICnsjLthm_L5%+&DUU?++?n@uZTi@w*WcoOkjG8ZAh_AlZ~ALF6*AavhCYeBA$@_)=Z5-)jSjxLk?ue3f_lEiMI>SSQX!yuB~*;qD%6ry)fbMd@;=QB|%#hDKlwMYa+wCNzGv-+SwgyEn$z{ViLT18Y5wF-sl-)(&(j~{c1@)UR31!ltl22OPV*V#uHn6)d*3HJ)@*sF{;UcL}TRhGMxO8VX{Bjlk3C9FbKp!$hD@=B|?e$<5fIQQgEb)MMfTFGD)j|!w&Rxncx@m2qpt=fRVm5q0C7^GmLYqIfVMyy6O(}+#=?9bN2to*U1{~nrvKK>(@*>WpuYMG^{YtP?Hc5l0_)#ZD-$@GJBAx?&pxnup3vUa<4&XYSTw{*4?f(4wtK9cPv1m5n=*RN%E>wD-S?zw#Wx}`U}4iJ8DpbIDBaKVW#Ab8>6g=eehgtUn(>1<bGU8Y;==-yI`=ce0eTT*xobtvGXpqIw2BkkZfr<u<w5>K-1<2JVZA-B6|Xd0NmN}$xuJulwn$!7XO08snQ0Z`CCO{jMxq6^cBI?zO^r4**4%U6U$N<DV`MgL(a3=CHc41R4(ad%PQ(IuiD&7+lnm$CA)qfpST;e$H)JFmH2DHOPuDwh*djug*E*{LO*WNBRzATl;sHA1sC9Br0eXs{n;cW>EZvzxdv7EsbSk|@e3H(*5u;~3(FzHW&Un}bNU2$u+~5E<GIT9AePn*ug8VK$IIQy*)qtEAc}l=Tg@dP`H(P45l^0kzIVf`EvFw|P5?!Ng#M2ohK=SWu}RR#f(a-!ot2)mBiAU#I8HH2haX+e-WrjWLxQyGBI0vSPX1P9pFB5;taQ%VgJ$F{j9>jBi&{o<vJHi)*913~GYFz^>`rkDF-)W<te6vAE_|t5hnS>TzH|$Sc#nvx9-j$>0O9lL{HADb(~eyKL;(_nT^eKSR#Sl4`#sxuzqH^rU{)>K=9YPAffyeX^lK1Z;G<A!1WVXOj?vTzDUh5Ti|E?>e=;tIemE+RWS<<=Oi;RXS%bw>xEA*42Nu4i7NS2VMHB{6mYMB0#!p3&@o*>!(>J`t%Gt`9Qbp&ycb3fk|x6Z9ER=J68EncBnPn$yYghm{I%T-^TJ$uKy(}{3w>tWBw@W%bOYu6A*Z7W}XFRPf5r8s*`JtVrgfF4t29~l-INKNp5Y2*{H_XjXkr6w#P0?Ab2llg;lLW;q;z)d~2C*FTvSUl^M}=bg0%~sAH+Y$h5SnJ*H-RI+H4sH3(~Jz5?6ns4SX>3{P@pJK1xlT7YkE|8Y%k`5IFexRwFvk9M}BW6y88#+JS7jVR4)7-o&eGda||FEVK0HnXP8A~ZPN#wmyZfvg1rMai)Y_-CQ~Vo-wKP0~<L++&@~balhnYf*h~tnAXB68>?<bz&%-i#|=S>CpvctPIjktIdYa3zX<bMpeKJ6Ed0$NF#cijZkCO{6La9^bGoE_R^hsF@!^HmipN8J6nc~9d`K;hoLA!0|&^fVLD1N&s24LG!ye|^OU-PTyWM!aV|gt)2_rXeT-RJZ>Hoj$5ujpn=UJR&C*8DxtF!MSCy0})wRA0L7;rhTbf+)rFZYx{9k*`-^$A(x#hZ)q}Q<~ASjtGv96K^*ygLigMpMiKc;P)bbK=7*3Y%MRvojCCMXDFc;4&n=9Pv`yDg4iD@|E9+o@yQFjW#^@I>XsWNQ;BcN}PuWJt>o9+1NuZ$=i%qii>KM<ls*ldsgC3!Rl?sTKv%`Oi;FO;?xb#_THJnr?Tql8pVbfPhMY#0iBIf+kc5goU6A&_W|D)<qLc0fYw%Ff4mOnkW=bvS?Gar0eHgc}mOsB;k|9o}1jJbcr$*@XG!)C2M9OsjFMjuTXR)r#mS{d7Y)#WQ-x)rdOs+uHq;z<h{q<d_xqal&h1&G&jlW%+fKXC{vF~MpTAwRemO+A(te_aFN+s*G$uaA>y;yN|u_(T%Rba6rgx0oT7q4IdrWYna44s8mh*DA(3Q0CKwnvkR!t~QAO0@5}-wq2PL9DpQmXwf%=qlA}3JtdNdcv(U2qJ5P(?_5N16%fikNDsm002P)Z>ZKs+y}mB?a4#G?vEEJB<&Bd-RN6s$D0Eq%5@0rOA*7!VSVBodKGrl?7%yboFx!Mf+$Y1jmdqw=wgUy~mRD=a``w+}C~zPmlf2Awl8xffzJb-8RAuG1lp!G^u44nuc%h|?PBrXu>0i&>=#N=uu;Hii=BGp4AHHDErL6!JI1fNE)ham{!6zJINQ8Tw6hW)u5*66JA`=94~15=7(pyQL-Vrf$BttN%mx3uo+kb`pAAb%P=<c)Za!tOdt?-aWJPlLJWephc97KD+AU^h(tlLCSy@1Y6K$jYQVgdr0$iHc1l;;>U4w!u2!+F915?oNQ0L7m<$ly2~{^{bGYEtFo)pwIiv3ACzO6i({SlgMNMjC~#d@){u~+?<NofdR$pGxv@vm0$uig2~<Mxc?S#)xKB*7uN${l5G3zAdw>nf?8BGbLIFpk-wpF#GYz7$+@k!ai*ApXS^^%Fb<55oc=~GZpd1s4p3z7qQV-4h5GiO-i;mvl=Mp#t;@<C{>_}NgNSr^4CF7yDqf>uJBb3Zg*<hecN)IYm?*CGyLzryoJY89#FHNOI?(5lS4{a*hwm%36Hz0rLEpim;X@~{9mHZ5e2JH`?XcPLx4$48Wd+S)6GkT3-{m;6UVBy<OEZ!e7HOZe?V4X}n8l67xkUh7W8FaIk8Xzu=TjZ|~6n1vv0J?MiaW{>*3^Kmm3>zi-#>0&z1-oP7$s^H-qFWh0K=lDSx~&JkbR+&h!c3-UK78T<*@xJ>e|%~!6yi{Dw&nvCFL`w0`w|&HpLPofmHT@$YTxd9dU(sW(95u7eM`jQS_Bjs18qHg6vso>nn?h!e_8{Rn5|MZ0zHvDx(ketSL{Iefcap`Cl)6S6kHYXIEC$Kmx{zbpInbh4^~yGVxU2nJmQFbt^Nu#w!%)Bs(i2POBlBWrou@<@o3#JF29vEv>s|}kG-1%<2eE&kaq%f%dwk~)fEK&15^-FD|v055}V@!CDrd-FhpmzjCUv%HR54Gx^VI4Gq*SuB?U~ka-Zm*q^7IVxoaptL@<BHT#fkV>Y~>@oY4)@l(dFka0`J{^3LjOxPvCxh|*i3P!rf~U=>S|lQb=i%?W8NrJDQqtoz##!bVH*pn7TYSb9#sq$b5Y!`_corim~6^MdeKAt3(9dp1a5H=LRrvUO~}-Z3zuY3Id~iS`y)E6YzQQvVq;`^_LY%lcKd0uTAX1p#!VL_sc?ZTJ&*=hdpz=*lw@=F_&kWskWMM)sxTh=iIsDPSo)F<A-z^tg_4;PJoxW1mk09_QvV9tL<le|`iCL~z%1bm`hLvorjnoTRJm@mj2Y8H4(PSt<!#@umh~L6u#r?(M1cqHBvfMyP8LaK|-4KLKjrqABIOdwM9{1?PXBoy?Z=f5r~%OmU8cJrFeiygL|DbzEoZbjrOmJ~_OI>IEB~z7E7t@}K>EG*b9c5Q-#1e&;+G3CLCLLd%RFy4h%z7{-0l8<&+{dXp94;+F3uDUZ}W0U1aTRDNk;zIeSM%n+^Go$#c(<fu{rs7a!KRs!6DYa6dd;L_hrEd~E6IFr-;*zCfPhP}PKPD|SpW@n3Mj<))(XP#V|@qdK*8RGB7)%F3z7-m#FDI#|jKJzCEEwJ_r=L#tDDIdUE4p*lw*TXX$tX<2RbBTGR{y*aoK3kw(&VwWY{U4=vvsF%;5aFz_@1^U6wp4#}yu_iMxN#YDcUs0|pv`NliHsKD?e0@U(5!q35m}a2!HAB{JFV@l;!5WkDDD7STpki9-scnK^2m7=@07#Tx)bRxWW<_pMMn|pgy9Ce_IS%#{M(rp#$$}2N9GHVatCva_$on3vc=#Fpe%UufIb-XNHwdRCHCAh|7;kh-r4-jDc50eB^UULh`pe@tw$>Pi=J<;Af45#B42^hd9GH~u%@7gBFI^>_DC^*E(`gna-@Vhhvg^x7j<}(cQMS|ppYDvDy<0|YUfBOSauG}H{=AziZJ%gG~HlrU6?_`q=pk&qFKXZd6g_@3zuhn!#_Ebea~Q6f@UP$DY;&sPe&2BnU?^;I<XPgE40os7UK=vqZ?vtG!X`f%TtO+YdutAwL#4uV~SB=n!d31TllE~Ic$i=Yf9HFMU{~$MVJX}1RCTzBJPah21fTli`o{xu^OmJa;*#pVXxQNxZy1hu7elZV@&79&WManTzB}oYm9FIrUB+yGephNIc5zq#*^NRW3(9_qg$M?bS<IZm5Y)Nl`FF$|2y{H(O&KNSq7)}iDEE6=mz^4iCf)SjdbT!+Yq2SI|@j(i14AjOm|GVL5l9VX%;4Sb)WBr@q|j07#hh&MouY5pJK(ybEfd6sDpdh$rggWl23muYbFLDBM?E3(N79ChZH505HL>4LQN|*a|1=?Um{cVrsm98V%?h$GuEj=rO@8tE2wfUy}eY_j_GDH9kggY=SKn4n+I3(XM*x^y+Ipo6By?k@|5ZQixlT8;G%Uv6<Cmmnwk#mM>m9y2iTXM*gbT$DwwIeg2Ge|&{h%2e6kz*nYFfyusdz~;}B2|Z5qWrta9LnEvNe{a$w~6PC*y7I8nG6i$7M!WdNjoH(QGJec*v~a4aS;R-b7n40^o!@Mv@3uT*W;8#YP$BhrdC8;gYOfkkqOT)$IM?FVC>Ej2CL&s#Y;>W}UTxjq3tmQ!U|lnBR4KI}`<HgQswFhA(Z3(;2b*<$MHKJr}})f;=`-3SVrgk_M}N0oC7`4UPT1HUAR=wweyZY1fLMk$o*ehQa3NS_Ocu8WRe3Q$Oi41KW?n^R%{<~K#7NMCbM85?B{IGb%SJkY~J0$e3yNT3+mmB5}Lz?G1%+Ih}~U}cZ*4n3yyYHJ`7Bp?{LQVF7GTv-BGkyc1r6XO~?UNAT6a7?ur8SeYj4VPn5fR2dKhtK6ldM#P@?#CVqW8j|}u;%5ZO6hIQIE*-i6-VH&@}%?g2F5Xi!{N*-%HxoJ<K`YYDfAHBpPPYKZ+ha8wDXWi8Do~t*R~dJHxUSwx_3vsmBUE3>0GE*&*T$kPjh5;k?j;hTEhR6JC<cMrLxNy3d#DGmb7U~IQ$nnqVm}l_^*}=7!&;TP=<w@M@A!gpPAAWMX?-`^}OK5WVxcIiBm_^&wIE<pCj|ZzalyQOeeuz=LD?oUL7J)&WMO?IXOfx@z$L%iJi4^{4+N3Ev6(<p+K7zBGC8!H(U$zJJl*Qo^Q~XwG*YcE62hEXoHH1c`FNm&I?z4h&jPxhb`@J&NqaT$+qGUp5fv!_j;h4*r%i>;O>REx-RH-?F;ax^@9fEyM-)1x$0_>IXYxFlQdoAs;y)+x#NiA$v?)xJ$Y<<@?cDW%gXZ{0n7`4CvDyFq%FB<ibY{Z1AU)FMS!k7tdeIJft!DvGJqIQe`=o)gJyDRJNs1XrSj9_sEuFM(TULJ0HmcB_%A`5D_`~Gdy4&z$Df~)RH3Kua?W7=e+e)-C=Q&Qp8g-qsldF+hJiTYg&E<e$<$xDI5Hit=QH~i1VKVIBX&Vlv1Yo}=&Y)}bH%NJFqduCzk7uocXbJ$FEBqajywT!YimiM|M1@}5%L})r=AJ=Rsi0%u+}k$F=5grmuBvnYA}ihM;V+L*Nz1FlpoJ}tp!k<VMg902z;z3J9e?u6FOBesfx?u2+Bw$Avi+>3P0YYz|7eMf!hCCZc&*zq~28i%20U0@)qh^nbu?y^TyisEw&xFW}elx&n{DNZ5aFEQ@qE4{L(DJ>GVF61A^%g7MIkX)#5T=F7#>y=KLmgp+&48JoIQ1Jq-QhM2k%x$VRqLnwsv&wgfiWnE%&d&NPkYeAkDzW51a;=1i84cZ)WyjEo2@-n&Cq{6H3E`KbKvqXs&L(&zar{2;u(1FfsEswu4{jzJsm^H{n6HHDImln26zM7g!^>wkpK6k4-A%~B3fMl-|Z`F#TvtCKi%bK8HQSj;6RjfwQuzX9CpS|$b4%1cYUIE;zjYk+<<M)1xe&2#azl5xnV={DyBpGqh+)7d3aT0J=P<o+L0^-=zCC7#nw*E=K{FOb%c_BUETq3JZ3nXCpZOI(FFBpDH^Rks5{>-7GwX#eMkOZu<NvTWJ!1!4tIjg+cetCC5vK%s|Q))K^+<P0{7&ZRBXw+X->TKhH(`3h!poaP!Y$?xPT9U<B^I$D_PRdl*Llyr1*hF>lsAg=HN0luQ;$5CDpTPrDL3bG2!SuUN~MR*<7Gk!~LuIblb*^>Q4E|p;$WW6@LL3xQ?&jjkUehYhXLcn)yA^`coFSU#w&mW*RgU|N5K8Hhx=4+!Ro3W)`czz^69X^wa9z_$bAmVH=Q4o`Ck`@xA;IK>}M+pPU^2>j16GhI}m+(fq<&c>r%Mg|WT__665?7p>qQeZ|-pc3OuhN3vw|61;+pCZM?M~1D_bViDH-ZQ57CL1}p@0Upf|U71=U91xQXhUaGHdf|`jB7Wv=T;`E~#@$WYYKj>9M}GG7-;lNtWAdHlnGQVe^x`8V9rrn@OerR(W$J#VXXmU3l?k%Aumj`Naw|)>>>Z`Y77<J))}V#TjOJ>a%>jPu&qR^Xr+?19yae@^KT!AFtWQ#29TKzQw{;I8w~G-VB*Y!B3}hJB6V1n@$>(FS}g$BMPQ$f*4u_Lx`|=2D+mPeDdh5L)=WoYrlt8g-58vHoZd>Kty+;G=U}#$#bta(@#p32``yGOuKvGj$AX?x2ml$7&SjOVSE!DgLZc@)*%dM<~g_xnUf6j_$xSU<nvnGQ}cg8-}P4Lgz45f@N~B}sT|*Qj;*|n9<GXWHWF#Si<bfcbmda<QqR2pot>dOK@bX$6OR$##W15UaN$wRX$it8s&|Q*UmfK(nPa5dSL%w}HUmh#*89!H00$@eE4S|~aqQ5eMNgK1QoFzIJ7EE}v+d2s0nA-7<p=cW2AzF0lLJC!6G~nMryg-USq?W<z9Quo>R4(rb1s>|)pBt#ke4}YJF$ktqO(SXXG=p7HWSLUJahda!D%6H!4U1ooXAMKL7xC>MmSsL;#-hO7Y!apP-}G#O)n6le0v2DuDzB-K&vM?4Mfq=hGoZ0FWx%#t*Y>tC(R4R+v895h{t;D*9Iu^EDzX~N_AD6WEss>v`A!^x4a{63aiAFFsp8m+kBtLsaM@S4IC{xcWNSKbC8qtZvRYjaQPrXXsJ<n?uMSxwl^Mz8E3oap77O2x*hi)`CmOq1eaEA4cue02T(?b*N;a8;ASGCk6r+<%}a^P{^gLpqXy551BmB;kqd0e7YRrp<d0w}(Ha<dKl|@uXM>}z%gh6s|53d^B`MNRSbp*$eX*?{zvI(iU?H3*5cg;zwcHuWC7BuP<NY@(XOxL}a<i*{Pt{E+gY7lm_MZ~aw)xN4GJHlpA%+YPY@DPS3^))9-;Jz_!N6$a_4$Rs%X8Jc>5>+Zn~pI>U3rTYrR-zq%Epc=;ZC*LrtnI!|4FfMhyxf`nTS`Znn-3AF@@OrLx8+Gw{R8EQ<1xn4<6`7$x>bK+$BE{fhXx5;4zC;^<xB4F5QF92W1d+^zl;g7zM~+pn+}y?%s2ti82wu@+qiA?cK1#z=owgC&YWQNz<h07>FWkEwH0DeZuHdDzt%oxrGZ$pX|Ja_!?0-!qap)<Rd`9;zbkDJGFmKbMFRZ*e|9+;5)3427>H_`fE+n8`Pi^sBG)dpl97yZuPpOn&Y|1CSz(V1mEAY3pw%et5{#GvrB>Em>`8sxVDF~t`P_yu9Np8D&Smo_g;>~SZ*1}r&vVM(W(&LM3;I(Q3*@$fAOKQ4(}CW_G5ni1<`flKt4Y(KR&b$@uP@!C+Mk+Mjj4~C^$Z2DmQOIS>8DbIp)HWHA^MV+k$7MCAmR8^n`&OL>!(mIV8-`o_E|Mv7KP3<!^VPQ;iM*(O`W&xO^#=->THYZ8#mtsH2txmdRbusF-D%mUJ?xAJmJKX!%Zy%OYo0+3a3P1OY)GmMdhuK-@+WlX#IZU77VE%Hk+_+-H9Op973X+CSU_?4ivo6*di#Fd{O9o(eDbdWk$~fA~}PoKe7E93ZdP_0_buScCZq&85f|!Hkxln9&rE7y-Bu#L?&~eYL^=Hhw3&#&e0Bc=^N$y3lD|jpkMT^6KAhU9gnKwFSZljZG`il5X4XD5~L41(lx8t1#n5t&ve6_6v9*ubjL0KpIhE#8)a#Dm{}G{uNqRBoKn*oS*{+$T%%8Kh8-i&42t~=mn@PKvG9;n`GS;M&PzAGv2HbEv{5lS>)n^#Z4yU=t6}U%K;-?5x?tTq^1YN*9OCoLLkz^m%fBh3;QYAF+GqA{^XoH&@WXp^*S;SmiXvV#YFUo`%rFKabpGM%aBIo-<t&3c(kq3n#d{?V<D8t0Q~{yX<+!)=QeB63SxXS%zfS}#pT3L6e1PCLO86hVxB$7-5rD>#zFDo#KVb$f^&C$so@5k);0?{*^wHlHxRXOr2j8AsVxW_K*_GA{7W5~DV&jMq=WM!XmN=sK^I3Nuz>msEixw#-x_<zShXqnSIF6d17!n0*+%o&w0Nxg2uY>Ft`?#TnTYVE1(F?}QY4BQ8G=U&9Qyg%xR$+Yyw*sPH=uj)EaYTICl;4Zza@~=^32UlsULrVfdGqsZtHivfSp3`esU=^wu2APDi8ApYuYWzH|8l{APN{;&~z`%Ig27&tT~{yW8cX_arw?sp<z4h$*MT)WCbS;R&qKWfHh+??Qx^>l<8E0gQqKuX%sQ4#w5dIZ<JF~OQ~4*hnq>2<+>dHKl`bMVw}=rFd&$DG%UjaSnAexoXToL7=|K*J(S(*N~-@lfg_0;GDX!^3%vfJ5k`tDa!=#J5Q&)-^<fsRbWBIo7y4%M#~P5cF4wM>AxhE1_M<O7UC9tv*o4R$-!g&COhwL*(yP>xQV4q-#b-KV!B~p}O=cfNZowC=nH}ifUpeCu!y(q=qElrofQlSODRW259@N^}b7QomNUyhSR;NFb1s*}jM*lK0wBvk`!K}&_lfuJwcu|v<-KZucB%l)XOp^bPR<M;dJMn=ky3k9LB!d4&YWxEv_PB5}R~w31SB55{=1(x^UIf5Q0K2+9<tDUXHbDR=Wf+z=m??MXNC0IN)9r@i|1=dlX&Y)}XPU<T1+28bF&7TFeaHJh4fo?y{chfpDnlhD0n3@Y0Xv>E)121#5<nTr!uiO#Rc6g18=)@$*Mp@uU`hv7xlVe<f%VgB{1q<VF)jv8>(FMS8e2G_0N8l;l_MZ-cJW7%`~xK72$5;zCRI!e{Y+iC0wUfvT)v1N&C2Xwflj6x@q{@09i>i?rZMQuy^l6Y!iUCb__)qGA+*CWwiP9H!2H<Xh$hN?_DG3WSdt}=fwE!wjRrLD$#|&wufoZ8BzKsSu*804Qld6YHE^hiZ`uf(iU~!4SOZ@LWG;;L`E*+3BN7BFhzEYr0mR4UBQ<bvD*V0g)Fh`!FY?;FyqIOr`5s}+Y-7@p&Y^>sYbD)g$1d_TG#mh^T)`}2!Iybe1~3y~oOJ5FFVm$=5xlSgyKR?b#EThYBl5Z4CYwtC*Rxm5O+FurtOp8#09yhY0nL#QJDNyE*X1;WvCwdhIxu(#_FmDEw{ALZEV4P8?^APh(Lga)Nv$$m7Gz{ccI7}C(;&K;>mQ4PgJ3JJM;MVj(#oSG+4zz|m3~OIdeWas_;RbfEzx1G<j4Cc2nY-Z!IO8NVLv@2G*MeT5N%s&K~+Hj<sLUXMMVX!o%=Xal3)EFv#Ne!^1bF~(9}%hnsqSdEV^vuOa+J&2bG}I=+#vVEVSGYC_F;bC^xg$N+xxk9`g+&y~qXKwy`;axW-Atd>|6AM!y88ffN$fR?Zk;#50M4PL#A|5T5mW+&~&+2ob=vt9x^sVALeQ;{N+!B%SAcfm1_(l*yLlYian@V#;EjBL`JFhNIZql&Yg8V~)^~h8aXXt@vg#Dv4tukyi|!8H!b0nhF~}F$!w2X0Yg}azyXscB#Y~nP^MQH{^iJTi;;^ma!Nt>Z6QA>1=NJyaQu9q~G8DV0I(%kg5fYHAz(BqX^)juy6w?44Fa_{y7Fw{K#*NEBRRu5MuSkk178Jyj_*zsq8(9*Yn@{N0uh%znAFeCwheqctiX-q%LNFTCWe-%}^v}XV#s^3j8TmQ0%AzeDLskXBXoTv3@Faa^iT8&+V=xh?e^DyN(egATn2qcS@AI7pA<4N4j*ID87n)p!Ad}gXoAmUh%{H5sg;iD}Y2NERoUaR<>7{4jfu3#9+Y2x|Ks!^ezFYkmA`41Gy`gc8aeFg;3x0UbA#SXPSuKu;^_HOPj8e^fo1l;BV``b6^zY7h5097H+h;fe-_-QH@E{5-sbVDo(;2Uf6N&&HCDzYKqEHQUumQ<9=GKTl18RUOR)9*yjHQ=WI%tcf#(Sm(>bi*F}k{?zh}L7nV=(4Xg+WSEyUt!erDO7T9BqU9)=jBrR+%+G)vT2~Ego+f3~&D*!X^OjRcACw~>;Qp9;}skCui1q=-oA%OE$3~!htzEH5BRBS;x+x3E>idD>hj*U>j^lHotN=<Vu)J%M7R~q;?unP%NM0-A$?aM*2_mG7pKS3<aXlbiw(EsWWhZ|ebcA12s_mA-ffb>->C3`*kL33iCW%h;nDL|mYGx(aAv2p{~F_c}bzq^I9Y7tM#+~W-d1rh)kE+O~VJ^t0ckmVC!(1t-Fe1yA5Z+;p;{PBw4r5i@@d{I=Izm+uQCjUwhuRo-Q7!(PZqQTIhBFfD2^?ahvu`&jSX4tENqx_=#YkgTo;(g)=TBAJC>PjI`P1s{_4q`VTz1vPjIj+xWD<KS;>~##yJawW+!X3RIE<s-_4rJFl<_**Vnd+ebkpW__`*TjsPzq{?T<ZBL91(#<d%jlu9EL!1TVzv$U0|?f3`nSF)g<9E#AL_8y<L`L1QMwGWOZ{V`c*B`zgq1+Hq~VwM;S6fNH`ChdjnU<Ty~T-2f_6r+98Fw;j}ccXcns`oc;H~09PP3nb2?0piDcw5J;ES&vd-<(mv1Qm)eiYO1Sg+R*V!`Bl~wD+g;uPj5pXC^*vlqM~Fb(F6uR2>9%R;{!$sv1*<pdY*Kh_+leKbT6U{=j#i|JueUVCY8eS(K=+*6PJf)GUpXFu5c~DH3O?!jeYWQZs(;<*IscR#y|1?QSO=v(SSZ5b5r}+~N6_c1+#5giI~`Wr5+k)Ia#<i^R&rjKc8rsgXH>*(ftKK+zkg>~OhzEM@2%e2eIRO}98Wso46+}48~E=>-F91_?7PER#6l3`|8Hkm)jLt3-yqUSbuIunG97yiPM@U@He3RPhZkw%rW|81P>1_EQH3_)bVn5Z_@lCZ=l)ba0(oZ_W)l7B9e12)Ke@jT%NO*r1}4N}i1bE34hu&6-Wp6DZhM*cNamnojLI8jx1saYnQ+25sBsS|Y>bCHUcGjVUEzw047tYK5Hlpn@}98Q=wRvF+_!6z@5wTO7!r6C*k)uTuVLKOXEG}$-?ZPEW9rFGl>Q=gVlkJc)Ndb0H5s+K$4bN5R)G{jrhdENHM$;w0Q7ci{k;^`2<Q4|u(=y=ETCHmR#7M||M;VruiQLoc0|K#AMQu-Cgg?nYzb^V0wT|eH##*@KA)anyiv+)cHae;=r(8p!d(e}b1C`Mamrc%3MdBcPkTdpUV2tP2g33|112!0Zno}HBRDgXoEi4+7^e)F$C-|?6iKlWvR`|PK@KNzM#c)~x~+g}RINoO!CS)uw4#!JlD`;$#{%6}COG|(IR*eZ5!i0b-b1-!&ve5&w?OiEFLS>FSB&Y!!9oQ(2<EGO+NMvUjnWDGuAhr!I5TJ48E^x=N?L`Z1`gofEO9+toloL9!Y(YmCgxUc8=5}TeAUcnFn4bQl(Of$KGD}VO@o&Z;wEOZVW=HMKLShvyJ6^Lh^2KY7HzzfxZv}}+FdQOYD9+7Nm?dlbeWd^M;&T@&S>!o%!sWa-~HrE-`avZB!B~5A@X?3g&>(!@isWm#cU@z!`#y#OI{?fxCaDf{#8Rx`GdMa8ha5#ql|J;fz%p3klFPHT2Oj({-6%3k)wbE?3TG;VA2`7M%1fy1L48u)P#pSl=Gi1=HT>wtXw6%(19xQIZRLi;uNPz7P(!qBlVH<Lo`Kmj2n?exMY)l^pcedXM{JwhE%|71^-B)1hw=3+UEthg~kW~ceug#{;cBY0?vgYx0e3<f~0zev!VQhLJ~%H^RXdR{7J$7X68&<mI@;UXowuS<1>hQ32yVphz;Ilyy>-op4J9Z--?{)5uzz0ys@Djw>)fG6Bkr>-iUCj37K(z&xxrTcx@WJhQTTt*ssKs8e!`+mxih$L=g;zS{PhqF-V`$1MvoY`~_STiQb@8CO7hwe#BM8l?P%u45~Vap>1IuzzAHv$GSiuT;_QBFq7v~`X%tnVU_qA$r(<A1A4aL6SW1<JIDzP0>9h3Fx44JX6QbB>gg8KN5giX*Sec6IGG-MvluCxWJZBu2|^TVG3@wiQ@C=_4VZpT*E;m!edygsOc0=aPzXqT!=Q@aUL>17wREs1Z<;~O#nQD6`W;AO_xfQFIo8M%;cUGp;CrDMm0^)bTOV^!V)MwIW2>yz)4xZ-FZ<!;Y`x0HHF9ITP;uu<pv?<QeJX8^j~xnznUv;4`Ig3_nX=;s@+Z`6`Uv8&nXUx3$T2RjtHO!M=NHej*q&O1(;qYft{rCfQ9SKp)&FuIk)(t;j%KLQtS2aG{z7B~9SS^mC#r{U0AS3`1M5h@0&Z)76hlw-?(hDVPK*=c3uVlB!tTr{)t3)S?KvGnVdpj6+Wgj=325vFLm*I?L*9lsU&d!dI^19c-l&u!hMY|hr0;0k_(`bMw*F}N$a&n_>U`4^No5sCJNxM0RNBQ)wIAx<;mm8pnG1tuD3kHdT{u>x-tv3X(ArlG=Ud@R49Hh5b*{x(Q0@T}*9gfN08<rK&OpM%Bk5`4Pl^bjJ+=Y)G+>|g{6D@Mwd&YSqqrwxh_Hj^0L}(T<QKz0b#i5BW5!zflE*4gV@xO9>tzJ-`O2Hgr1=8dLL>?s^L|UrF=8r@&h!8e9hf1uM<b0fsvvj;Cyt>!yDG=%Fz{wTLwOoK-T{MI9W>-3=YiqY&zd}=JH{r1vmU=1a6gI+_(`}{=8%v@kXbRI(<HWS%Rlh0-&S6(Dr{Xad&Q)$sCDv#77^7ivdrq703ZCqRZ!F<FKAB7qA0SoG8sDo6hFVukQnB$OrZ;vDY`^eI_g7vrsqFk+G3%x$<pX+#z9UE)L=MIvc|UlLVLj1P|TEq&s(C!QqZfUixRte&8T)q>Pf4bL2g?qG86n%)|%G)<KsqDv6l0>FSBCVHkimqy?r6hg%<d)7O@Ma2PpCN#(Fz*3nVu}ss>p=r4FQ2oM&;{Bp(Ckfz47(OO%Un*cnBN{Jju7GpJ;ct|!9~B}q!3&nL6$&D(E$sH8CfquwSK%Nd8QV#9cBzdv53oYtB*-+CqL(6G&P;%G);uQ!#bh!k&mN+RlANKRBLe5k^MRF?38poHnQt`W0_tLx?~Q$YB}vBDcK?!b+7UYZ49^uKOGhx_<3yE~_WVf6jn!Qo?(F7P~q<CK7PI~8w3M3w$0-IN|2WurP0Y`$bQR7Qng8qrKTe#+Mq)*4p#X8V0Hh>gV4X!=>c1UEVZMdp@Hg!sA97-!5G>@!oD?N_7su7e=~+Ae{sFo6$XccB&L@SHi-3e2A%0^tE^BEmKv{*V}a@N2%9PHzBME;See?)p!`s-0aEd7&yG20*nfj|$oHjXIbHUa3Ge!Tq7X(85)@67cUuZOtWSy?A;8$T4<IGc%;G+&KTdAA&ZI3xDa*b@gzzmja<}z+m%JY8CBjYQ7`(T|~{V1pZ^CC_@MscbA94eI*<~TtO*oh?7s4Ipz0=7vzZinIm=3fe$Vf%Ay~um-I4|+b9dfzvB==Ac$`$zP$5>uR3BH1?JokQvs`17(K~$E$kRkm%nWr#b(&G1E9lOFChbhwegfjv3)(F#O#J2pOf&7zfb4o8>8sN87GS3)TvJ}y0xl)>w{c|LfS=Y%Y<&(5YeM5LN!y^SruI#-5YpdlH)$k<)_@BB?mVLsoLGc=I4d;azbO$t=73qJpF`*uK|nji>gHF`am|2f}w8DFstVk)&IU$94?`tiD@HW#j>~7o7T~ICJKn3vYckP*iH52!IIPpxj&8LyCb=z$6#VJacuL`?|qf~X+gsS|At7>Zg-Z-%xTe+gJ!Q53!4mxI+d5A7dCQ$G43l<$QeMM)qwU?vj|!d8)InG|8$#um4c)ePz?4hN^G}Y0AsXj7J4i1?g5?L)EWGC(Ho7@+Hw~u!^X^y+KVc0R2Ybh$K{qnX6}(w_;s`BglEF^4%pCy=L9&^V=dqL9SVw(XvBVethj132w&sT<2oVmq>yI3d0NtnAkHsrs0QPdtO<-J1^0mzWpB&Fz5|3OVW&^_IlmZ@4{X8@Qz`#%xc%PQ$|O%n(D#jAvxlRB&*a0;Ac5cF?ng&pJqE93lu+1R?OYMLz}=u%ZXZkO4(WPnKy_}5&<|2pN&Llzq>5D(i)*43tj!d*bj`wQorSGI<s&K>jIR~OcbZ&cyFosW(NB#-e$_7<Ni3<W_q!$GwT(n>ElU4!_h;pl$XSr&L(U_*L`446YW4RMqi@$j$D+8hWnZ7y&qPxh8nEhW*t)+G28Jw;5oMDmxp9?7p=4?)BQb{12AOPwr-F)g=Y8E*PS5sCG)g(6(qd<h<X{+Wfqre%C*3-i)!Ueait$XByPOF;LI==%DLo%N(rEMqSYm7{Xk#XXG6yY>#-!?LtD1k-BI1iNr0kG(D7^<VQ`-+pGQk9!{xq_%Gblok8#~q6t#AA&6Fk04&%CO#nf-7Ky;9{jlR189FH4V8REEO@X7PNwd*3fx{VWXUO{mbSHEn11!p#9&hzJ&K5c7ekOGHO8{3Ep-3JxRaKcI>cq1)H2P^zeu+7Dd}l9$6mYHvR0pAXOgZ(n;7kdP%u64(Ys(;*U3r>X`p&-=5DLv%zxPPuX!>B@wWXhIfhBCks7pwCur#1K1$!V7o*XPa9S+DXbG2w3A#eBXYNuPzH?DtS)86VCtK-}p*-I4jEyPO}vUw7`VQNg|X|RNwLKz;2&_*|*UQ%h8VeN*gn`TXu?&<i5g>PZ`?FlbP&5Zr*oK5E5S50tvjuQJhxhATXJYr&sd2Si=D{4IhohW$e{qm9SI5y0YJmrBJp<iDU#qh8RErD@A3A;@?9XR5@_LR|YkK@tgbtlm|&|htn~hB3Fr8!kD6mf1bLeSG&Zu3b4ha9D&|>WkT6&2<4E2*yHpSta82GN5GpvytgSK+kg?$2-uMGMNGGzpQlZW{zlJ0EnY}SJMkd75jwny>C~Ele*>GZUeZpNjiJLDAH*L9q&f}QlsGl&b~?}6PmBd9g>+nsY&;^F7nCHlA3Ww%a1%Jf6Rr|Nm$cv>9IU;5tcNo$F}2b3a2IAAvt){c;SQr{q(vYlp+-`e$YmqI_Fvdz_C&~9suF|D9J@cb0iime*9W}_GMALOi(sWUfgUW&GzBHO5XNA&{=Y^2b^bYntqe)<=VE(20TWz%B_L(m-&+jWIudmy9+T)Y1;%}cD|V;RId$b{)YwFN2{eyt;$I-1bktBa8+-kbbpYHHNDnNKv&uZ%sJq$kPkBAX8zu|Sbg=?+C+mqx5=5r0bhT;Vl8bJ4n4I{g#)7@~sOw+Y#)VrBpV=Xc1Pkez9W<DLEx5-h3?#3sd6^-g1!>4FD~AY`_<frr)60F;w*DZ;Lf+c{q^XQOc(8}md1(>8H`{a0Iw1-e6l~pZCKD)%6GfdRkM&tl>~bjR+mD0&$3@o2;xTekvhgE?+}wDPHP~hOL{riP3K4a4>3Wl)r*<)Cg7~)j{-(+xcPzv1>c89Pl){@xX##2Hu$k4?L~;E;K0F=EEhZp55sN+Drl!3r6@*F|3nvhv{6@#2HdiTja^H991juFrFzMG@S`=lJ2`RRWa8oIY0`Z?T5C&{Enr;=xaidYG<hB)E5Nf7mD`1GG#v5+w?PSF~@s;HylZNl!h76~EOUk&zT=9>6n)C?m|NlA?RVQP-MU8=5pDJ;Cu?Ko)ww+#y7!^*@@;H7*YbZz{1)Ysp)Bps<g*DfpOPuO1DMxxYqC626xx5*{5D-olZ}apWuv*o6uI{W%bx<e(tbmFTe|WcE0e`I)DV%`>qmBzJkQC>)PH^WEHQT6YoT3gppzugQYzDuVIszFe8x-o}=I`HfmtQ8P_EFL=6&vU24Sz8uWyC9({7}hMlY(r}R@^mdSComex9W!5^?Z$UHcSTV5bh`v3*_HaDH0Tr5PiI`D+&;6(H`bTaui*(<JY!-ws9aqmOH4ERd?eWU^g+1siO79#VJpS7S(p*6y6d@U`VmCl>U|U5bnLB%pO4x9j|Rzh~7Ncd#*N&9%c>#x4<7XLj-gS6*_MLz>+_4XF*bP0dxsc78&^N$%?uksY2rVtRq^4kNN`r&`C8lmhr0&CE9;y{3!;8r&S=}jeLfU+_Qc>0z{*rTl0mttsMvTAOVNiYw?eOTh#I9&xmqZsk7`=QUSk&#ucA5%9!yRIkD<No9Vsas4!G4FQenjP7nd-??Z$jz2fnHN7aVOYzcNFUaY}4TIa*rUSHIcs4*@>A|5K;nEob9@>5jhw(T`>QlQ6p&C-XI?&KL7!h*i%Io<^`8fL>c^L9oGNF>6W(QRr2E&e_Dv56esV;WDodIXcmwBlX2Wi_>x*E-Xv;m!n_66Lh6O%ryb#tKoE2C#Bg?E_#sJLUNtNx-lUDH%nwV*rRCPpelPPTKI6xOxxZb2WPiW;Q}3I`e9x{m(#fEHqJhM1mUbG`=8>&9PyLXZgU=4Hck<U#KwiLTIUL11^bW*joEZr&FMRM5+=D*pah^q4e-X!`!Vg-3eK3;(SwL&m$7iZF)t1LSUv_;VTF*`2Sq4v_1B=rqnq`4uR~&CAJoapp{Xv9nJwvRIA@S&9?j2+XEHr-S=zri*p{0uGpn2FrCpZ`hQ5TjCvM~WzRuE#NKc3j&@OzA(0m(AvLz63KEOowh(b16Upl%$~HyaIBmR^&&dr0>#j0AS)F2fY2;^}1(F1zW;~2j&$j$8TztDrkBav4E=ua9@AyR<_<ZiKfun#=!Cujmaf#+puS?s*o)W_n3sQh|C4$;>h6B{6eITfyD}0k<P~|(q-i<VrP>7*q-_X08MmpbI^@#pMlD*FeRB=8kOpPD480bG_Np?bzEDXNoS34%R=r1Kyf{!sS4@i035XRh2bko~Bd=SLpa5dVfjSOW@JaC@z!F2@ywb3mN&}#Sm^Fh+SsU6d>*vU*?1oSwRsNeeAskvoGg?>_JL@D-$SKHg`qG`_3UIc(}na*lp-I5jg1-w>^uAXji2#VdvE?CvZWi2`RSkWI@X;P$r2q9`v%oy~yV=fT#)Ij4Xob~D^y7ZUF1SvNz5gixfevD25>U_`?E&#DK2mE(cRiKR}DE-e}yiNr54<h+}*saq<M1|#6L_|coDSKqq8v&@QfNEAX0Z;)l0qZn&Ys_1xwXx}_z--n&LTsybFB%wJ28dvM(a?yPP(+gq&L*KUBgy2{e3<8)jIX^QuD1<H=BeU3p07?us8T!CulGum+btC`IrA2dKMsyR)K-dXWP3%drX)+QmOc}6q9ESuefa5XoDcfALi+88hL8^x-w2UOOwm(<Fk9Mg{OxRYc0Ef^JKdQ&eFXIcLC>F?`wpuEu_;}7RU~ICzZ@P(;H<Tnl`duU3(OwJwUI$Flj<3Z3SF52nhl2UO#dhc*oMyfJaGr}1LYkjLO->{@KkATCWqsWGl?Q6i~M;KQHmPW@Ojs&pGfy$7K&W5QS)1d%C;@t7YT9L$tc=CR9?juvY^9Kw(MlYTZkuCRkgBweaL@RrJFOA8fsW3I-7xaF|ng<SbXW#%owN7*wz)7P8tspE|8&&FvY(2pd^=mGMh_r^f)Rb+63geQ9iq&K)$;j+L`ya|CBCz79<t^4Ptd(7f`?QCKg>pOrYvTHS--wPZm&SE2K8+sf6;gJzYDK`?loy@^ONG?GSIV*X57wj3#?fd^upTP!(LdAW0$#<6^tE8;b=JEp{20Hkhf~zt^4}8wxvDyl=yS(-72=v!5o$=#5o%(!}KDWp)tSUEJ49=XoHgq1Wjdt3NqG5lfELK22@X*Hy@!&TgiUO3R$;e1lj+|Ib6O-HsCH()P^==y9lt=+Z?^P;lVDfrAS10itj`8W|ZH8BAgUB)~jrZ2Pb>E+)&eXkaunGBPHXMg|DRY7B^h0x=XyqbLGMC~6rAP_Z#lHYy$h*issbqM&$C8YP0kfd_~}0`$nv*^Vr?6`KobgH4mkq`~9j!~wZTU}w`sM&w;*>dRg})cKRMT~b%^Qci2;v7cfxo()oRp<yz*;81#t;X|xhmL!%N>1KaAQj?%aqn;w2Xe<$7hG{U#Fbrnlg=s9A48tsmh_Nt?iismGTuXx*i)k#xSV~H^L8X?Fj707gXr1VS;poF;n#f^mbN#os`<mP0Vx!}l{{Gv}jCt`z29*cH71AnMmR4F~O}iCYe49(NfmpJTT-abG86unrigcT~qa&rwb8nViu`==hn!9tNV|TOXC0nL>U#IHGV)}f&470h_gs~&>zWexEJ5&N4ApCM-!DI{>k_-7yKhrz1T-;?kmnPG@nC$JR6N%w+SIPXL&)m#*--<ESt7h|k!wM6S$%pMyoir*tWIpxj^%g|*r8r+#djCc0sn@P;6UqmMNyvu|RcR(TAs->if}?3vNCg50s?u0YSZFRJ#KQVmK%tI9q|zZ93`YSr3nVaL05PV`MS}@z6Jf!Djf)2o1Os`xa-Hd+XVh+yBt6kO?bk_``fM_|GJ74#zh#B%jqn;_d%xJ8W@dKcdh2T4SWE3Vl%DG#OZLuBW$ivZb#`?n_AP_`aI<QZPWmG9G2-TCHij3++k9k_|8{q!h&5&rTo@D8b|Nk(<`gkDQRZI8kim$TcIa=WSO*-j7R60Ud@$>2H{)SZFaQ%2Gk=1aN7F#anwh1y%#8K>2Zep5m{6?Mo^7q2OE|S^sSDGkpzqGbTP_5HN%L(p7JaMz@pCT!jK{CEQ6IA_VE`_<dRb;6-#Q9Ohz=Ifl5iL;l%UpfV8ObdN%DwUk|sx!Vdkw2?delX$)L(k>_J6sj&7_(mTNjI5_AM3aR3kwjY_1!a6lZB?^1|4CRrFkU|DCNuvJI@$&bSnrgFBeAki=)goThpOOm)lA6cPiU4iWjSu4O|bb&2*7yOf7v2(z=iL+fg1%>m(xYsCZ=@D%@aR#PfEkwiRC&#>3ma4LtaCs0!R4~z3Q8IrIKYpl5aLdQ_<`=2#b<6t`#;}hrHr&5P5AdP=k(-GB=Mw!#E^nyab=`pf6=pH4cKo#7gaQQU$w1ciEk;*IbmyJApM!!_VzZ9@K7$o8%MXwSaK#1NEsF3FdO>IS2Im;t4O`ksLjN7y0nr&~2~JL)@>Y~`)p8v<mGRi2h$+cy*(*m`a--IE)|GZ|-s+~>yBeD=3vs^0lIY`gg{kLJ&zVHC`Qf4YF=`jNkrb`?$K%jYLS3SxoOe(9E<f;$b#B_Drn4h)(A}F=GwNH#ODY%ZUH@g8Nay(#(O1n+I1nO;$PQXqJQO~v2;wl5?W9z<yh|3P#0~iCot4)GojPKFWbo;ndoeN>LIzM;a`XiHhrnKlpzwdxwDklT6ZvV{WSDF*o+q&9mSQwy0mPI;826vZcmf$`3=!$#1r#y7F2+kd0_>~gg+cLbJxZ=<P%vz?y#A}^2+i@4Wfs2YOSR*CP$aN+*Ubn(-9O%4B@=>hz}5#>DHPYKt<gk)HkEpxxY_c*avNyY=5eI6JuP-6{ts-ufDgk_$Kk}nB6DVY84!3703jB$&<ozJ1gwF18=WU629Jw`FIQ95vOvw9aMfGZ7k8`Q0YC%O0_7R7VoeYe$YUAH*#G(!y<z?!X-MWQAUhWM-Q<)`v!6AB&K5LvL63xrmW=eaq05M&3j*Y*k)bXiz!4JqhZsv+qN}o(-bjocZxJdQSiEd{I)~0W8v%h1ydK=fcrKM%4&1|aeJT$VAcHM3YBJp{)ej4IJ!BPEU+-M~;?qKj_W4vAUy5lFFSO3?LPzGs7TA*%Gf4(Qge<s`t*cU7534a0-L`?mw%j)Q0==&w;|xwPItbp2x5glK1sI`!hlw}38Nhy3@ou(PjHowTmFvp0=-xlTdwExXqa!LKem|qAB(t8odbvN(eTFEMgQCjshMV@w)d{8Xuivr!8rj4+k8@jR6SCHQ4ZiK-V6YuGi-vY&3@l>L_+>9?>t{*0ia@E&;Chte1!=`mf>LajZ<6D9N20H`ZAi0W!s8bQ+2L@-Qkf|ew3D{2waEez9GIi2&7a@ega5PGj^JU1CdVhMZpvk~N|(Wn;CgRi18CXCT98#j)Slt?eN=+}%vE4SPIPByUM`gLT$c*y$B8WS<B0Cp>y7czK<ZkdPughZy{-8RErQXj7w1j`eQ^|`9}f#4m$^-8xNLbilEunkoV}s^k3AfT_bX&aht@XVY*cBDQZ%^JTrbw4WPZGi-^}PIY(WlpplB;>-<k_lsi^ag{kJj|gktH%0NJ2^H%>pKT-@T&SfE<i(NauA>*?|@(;y9#)LW(jB6_+uMlSTyU(3a-%!K;ypzw%bAzjtP7~UnU6onG|bNnS<W4OT_d$7`9zIrpkjn-bqu!jTN)j|u~;X2!!^-|xP`BWx<0V*+1dmLr^`RMQ8ioOF`V&XTe@Ce63J*{b#!A{#k=IhhGD3H{ZvY5<KGf0&?v<x(LO-Qfk!9pA7U!?lvySTphWwM??XtCxKq=XABEf-Fvd?9-hSs8@zoAHA@ppp$@?YNyQieu;W%_&FzF|5$MJVSG$XGw_8HO+1#{;*{3A0*P-e@l7k5IHh)q)f8>c4-<wno_bDw+a9qrUD1lC8s~B-F$nrTy<4vpfjRN?kG?Z%9VXhISU!XiA^dDR}!MWC!oW!s|<;0m1B3?r-PMYJeRcD-s?ZQcUVhY0TezK5}pN+Y#7GRY{|EzeyLL%KGks%IM|TAOU%z!>VB@L|H05*h6b5TAWqBt+#(;3XDZB{RnejmZPSy$sSIsx?XAr;@-p{RvJaiY?}|_Wr2+6E2o}*KA!79Npwtj4kKZxYN@UJiiu}3a7K+(eT4XT<DcP(D{<-t0kOvVa6jn6DP_6&GX8w9C8<0uoIW!A?S7iar*=vP}o+>Y<D0JW*xY;5a{kh7B9t=NRte->cuegfe-t!c@nbh<OQ|zW2zP-XMhlb5YqXgY%{0GrVv>$HHrX~~12;6Dg-|bn&{cKzXw-E6St}SfMkRPEBD=_8wyfFw02oU+-5a1#OyWvbtM9&b6l|s$S6FqlB(VEYrt~e~(>SlN1xSL_#47>NaFzO;v^^lwJdxro^z0i+?vuu*wSxx-{ssO?^R1jhA*Dwmeak`o`#!*Z*)l$N%EmCE(WF)XkE>PR9yLSAq(djJ!Y<g+NLv-E~+QbQ@j#qW)&Xj%=x~l~C{_1r1SwqU^ygxBcngkwp6Dw{A$2kF^fMd{*tj2j7`4a7d2=a2aAnPZk!jGu(T>=6Th@K7aAeUbt<nn@s5a)l|j=%a0@QstmwS}t7ZUY!;DvM5l2r)7RJ}WeUnw^-BUP4wAhB^}Eeth-G(;Zyk1lB52fTA_K|E*xe00RbXh0u)_`wg0+M3cX{`=)8B+$Idr?UG$RG}p+qq3@Rj+`3UFw`cvr48VV0>*2Ha&P8M(6+C6~HR9Ad6%7io1Oxr5FnQWxY(-SI4LP6uD1vB46B<0U$moIee%+%&fz?BvZV@@GO{ESY`+@9ee`f%DN9MnPe3!Ae9^cTzg{YtG;a;)r_e3Ezl-93|2^B6dS|`F<zYEsuSYphLYt6*=_KD}(;?NVkeuI_vd@kY}=6c`kBTj@n7gPGfARKTDR?W2+luF(Juuj(g^6kUiX8g%H|BtGWV}d(hVq5=BipBn?5|AE>6oq?iL1!=htP~l)qrpq%!&Lqw$+fZZ5-b+ZzZA9v<24xe=e^G}|Aq`OsPj=7H(1s<`M=gW)NiVH-H*`Rz*j#O70@Ybi-C(8ZO<iRhL_L~ZR;0Dyp=gj6WnYV$5k$;<&aBZ;r%YC&LEj_&4SQlhI`OZsSyy-AgCVboDzUNL!Sa(fla+}M92`5m*FS*7HY0_X@~>^FU)tsev2FfhG6$%JkbeXd)2iuZ?IThtK^?6-<gf39w25%M@3N6vT1vfS<%@=gaSWk;96zGhSX)a*z~AxuKd^0a@j)<b+|<O8J{}^+?eGf1&J1|<VRcNlENfrcBr^$*Fno5Y#92MYZ-Rfyk)_KS=#lou>pkoWu%W5a{2sW^nTQOqN->_u{t<yA-u}dXY#cjz$_S=)bOYd6gvrDA}sq2nVfkKV@iHz8OOLce9dle&I&KnE)ZzFoj_K92S@^0xm)oaxVIuZ5H!3d=YTfeH11-jn5K9<X<=i=obM{28FBH9a-TuG3Ov6oCf*WczeZ+MdyG|Z4~z4!`0MAq*CMd5Gn4Y8kK~|UCROVIW!Lzif}hZ7U8LY&rWZn$zl#p}Kay`8*93qkF<Jtx5LR1@0~~QV*D&<Hh{XG5b+MMa(?N%s%c2;;$b^J%`&q28%D=Gcm$|{o@(Y|;M>j4ag(gQu3N=M${nyX`SMa}SepVLvfBuROP?j`hKC&%al&hx*EH7=#$x^(>Mm0ce+Z)oa{LB;XwMKCr;I}klqz-rd?T*ZLz)#8H@=Cicz@@C`yf!TFoPrxa%|ze1y1|T4nGk{z1gq;HCQKc%{EdnfV+MUJZ10OI63ZVPn|?!hWp+6?P+p`hbUeTV)Px}w?hb2_>bhz1K{^pXf{Jr4a_PxYlcF!*tU6p@5-QfMY`dO=J{zRodKg%{BXl8F_^NiC7)IQ%Y9eb6qFcj15nnPM79hI@EB{v_KqJ2%UdZsGqw!~B7R3^~z$`nRnVu12<lZC?V~Mr4OFi;AFZuJgoIu)?=sl>WcT*pMlJOg35Z1j1<D-d8fr3EQTI1_E5<e-PmQQrG-tt%@C>VZP<c<~EhVx`b{y5AB^oX<6=XNg(B7c+p#3p3PCm78JvFMrQg?gV^P?J>smEa%6U^WSS4H(9faHlueE4B+#qC;-3tX}CiWjxchBmTS~6LzuB42qJ*p5Q|h8TuA_Q;Q}5#jVY&f3Esv^pB4CMC4&lCxXfqdvW@`x8PeJsFCdudL(%y13_O%1<b??XShpGZRZFwKjZ7ph4clWz^Z>$tk4W1#DUN)D<y0CY?}R3_`mNdo1dPxXqP**wTn{Nxe=38&s@#v<GD~W$9lXEWsKD(qWl)<Z5_HVA&V!Qmux5oZHf>xT*tJYS>9{S1-}{lz2S3IOjb1ptPRW$t+)%wbh(ajZ4dW)0OQsX5zG2@_+;EAS`Vy}_Y1^KDwG<YWv%%<;5r`5m9qPMoAmv*4zNt{(J{rC4>0s{UDO$cOHo^VO!S^t%p5^?R#PZp*hH$KC0+t`Mt|$w38If9z(r~M^5g@_aRLL$cl8&S)e;1l4L6=&n(?o(LmS_2bT<;rb@vlC3IhG!BkV{8B{h{(bmn!><+xsyOTdttSsHRR8oqHUaHu%kPO8(zuofvykBx&34VcKcj}(VR4-TM4F$}RGkEa1zfFvO}%_Vu{(J{g&I#b6Vtlw#TutOKjKDo{R3bI~#Fld0jk2kF$sodH7;UYyh`a1XnWw>~ym=BPAGU;YzdQm_L<H{zLj!VGrND>qI_2c0*;Pyt1W()`=-Dp3Jq~cAN9D+RIe{+hz`J$XZMh<Z!mds{EMQf^#)YxBkfsn}~_23T`|9o92inbvID-Cz~_O`fuu3P1kwb(fxJ{Y`EqJAylfgqo2?#CkIW$z8t7BJmas<>#=%DvY1Si*(1^7YK`G`fCpnDsf7e_X}=K{4Du$1~{_=WzkAp1);7TxzNcfM~aNxPm3_^@#TJ;-762lkv{m1#jSaeluCOnXA~=5}KU`EG$JzuONJS26oODXdW58g3CvI8uYbp0JRou@2c}ravt0Y)R~`AIa{D???n0u_b;kP{lj<f)^e{VG$8g6wZ4Jpb#4@PqIB17h}38h;la(xb|+?{E*Z}HAvv`$z>*Q~#N}M(9K-0K1@;e*A)k0yR+Ct#;z}1rXpSW;<#M{NY}RICvsfY0Wm5{6I#ygDhH|OBvGy~*)SP8?qT3!%U=YS=15)aL1EOLSr<xwOsMel)E=!o8&>J?Bcws%?c76k41nO9>f(z6pZwuJ2Fd$Sb{yD4@-{QK?j(2%Z<Edlra_eH;=t9)c&mPGb0dM3CoD}#iVo0y$(t~aG8e@+EX~2yeb^6{UuMDp8JcxqmgvwTeYU)IIWh#k`u?YsefXNigSj7Dao~6~qrfNG1^}NULU}e_4B(&kSp8)M&p91um*nVlNTaF$=_Ii4eoQ0CbPIm*M#|IXDjQVXPIKg+*o-h!>)Kg?~-gIy^mbtVaWVJ#$E4MR85P@xS=O9*tE}ww_Mkc<DN!fz-<wr-+weDGW!oue<!7irg$60D<<|2vjAdGvhsKosqPq;`V?OSU*9p5x-m0Z#}bVwX}mD^QU=G#PtQx9UOf3ei?rhhu}{onHWUS(7imr7tAqM0g3?3wu{mOVS<@`m*4QZPvJ>a~0BWbT)ShG#CsN+KD+{wcF&{UtT#`vG6hX}H!B9a<Uv=jfJF%WG`;?g$Bx1dj47aWtYku8U=JwD}*O!=;r3_zg(-+<)$fVSof!{~yf>kQ_KN7$ETqA+csi;(P2)chQ411BpUtV)WBW7H+7Ek2cgB-61K;>1xNOD^;7;@A3!s$nZvvY`U5dvX!u!7JSJ?Jg5GIhC(|mK@E>bWw7`K(Ow_(n44WFkCu_kS5hR9g`RnBUli4F_vXvkaM5QH>u`%8uVm`AW?E@{_Ic{wFeh1CVXc#?Di9-`3<e}%RBJd&N)?Af#yA2fqdbEpH)pQCcwojjG(~e}njI8Y&c}=xPgX<lK37xjko)tlyvNl{1Gs$)wMfc?ZHylCgV<OU3|!D>C}TsS7jo1pqke!#{}&aOtI6+M-E6@+eM-s9Kc|?OZkT)eBAY|!$^&_^2>>PTllepm!j_h~5|b$fEGR>Uvw_H=iHg)h$3EkqXF{9h<~3buiVKT1xfGjN>vHTO_hWD({cA=!L+08uqRcs_RLBEq-z)%wH*bGhjFxdXx_7a7V5{)zd*n&mthR*JKgn~voBfji9GH^IQh9gAcBmXa-_fpWC@H!whCyP(pjnZof)`UObUDMnyFY-eF=)?C3wgOJ$OH)#muJS=#2rs@xMp4)018AcE)dJpE?(uw+Ls+tg~b^7&CsqG7I$ZXgo<<53qdU!(-ov?Ei?Q#?r=g;fY|0oLo*!K<!PD)KPmzMbpizZeHL7hCDsK%Y+O~qw{qC4eOx5fu%n|G2V2x^JOf{Wl%tGlwOl;ilIT!bSKLrHA=Wx*yU8V9D3O8nK~5<U!%Hqd33tPbp{y0JY+8A7KZzYApi#adrdNsMM<sIYO~$NMi5H8%u>qQzi!4zaMe)D;$rq4SwYZwqp+Vk22W9AR2WVT##~q6BNl3F}qcCL=iLdhJ7j_^@ef{8X30jA++B7LisKIuI424T0tP>s#<*?G79>d5rr5F#r0hCuIZaUN=l=J-d!h8Vvr`f&4QNo-noyQdza@4oJbLMhd44z|r=zTQ$JhuiYDL)ihFyZs8i!f6D27Qu(MRcsCFA!!u3u+Gmb9cYzGq+qH-;As75>cr<d~GM85)!$epW|W?5UY`>1Kn^`X;mkKI0q@5wyYTEn8kcp&7_BuqA)X(h|haO-WY^<lB??-JCNChv&sP79NT?i<^Q!irqk<CDU@Go0-|YHjED1)ooh9{LVX`fTufenVpwUoI$fFP$PsH_R0OQ{ttgR0?#u+A`iZJ8l~ZI7TZY;R22QC{E-}W!SfSa-i;dWjEUYKBbW#+s7G14dSCMW%fE76;93=qww5Qn1o6~snCTj02qBa1`@Ni@tdozP1&06iivcH0?i1#3A!Gy=GO?3Cy2ZB|w<u=B~w-xjvNmEr2&UZ8T!OEgRdlpJ)n)od4gmro*)O!TG$4J_3ZfEviIIh+rHn9iRP()HhQyw{qyR6gPwwf1{EBysKJ1bbzJ$3Iu<ow`0DxH3&FAYp+fk-X5d;93>WGAIngd8j5#geEI=&mAXO5jq5xxtEgN?J5{Yqa4QJJ1?@?Et{SA-%PJD@;Dw5$xVIM`=DK*>txk@!cw}Q^37u>9E*Ycw$|<cPR}s%?wr&Msxl?S>si77!FaZxn9M707_(>Dm@|%^yu(=rvTcE!thS0Lu}-e9AKxv-`XNx8)6>v2yT3#@Lu_aM?ov6hV^G}JVG3SF<gvKBYLS<|8?Bod|(;&a*$|hfto_6-~Y3Wc;1DuftQN*00|y8#o7VGPXp81{3kL%76`*t@j-<F=;!A>)D#N5VIAvC!Pp&+W3|)U{vC)_ep<?20+P8_($P+ygPf%}0`X<-L%b=-j|;tq5cZ!E0TtYBp=e6bZGRlL+BG?>Le8oXY}-TN0<n79x}g&(kRX0ds|mQQ5iOHBAwvq8$Zud~<e?qA?gH1Qnrz%9fdbO$@yRlCZcs;vuvr|vgp>4zY@GP^*gBxjezH_~aw-1>cE(+L1Jp%tic9wYLYTcrt&z76x~ZwE$EYtQ5z<w~Rq5;xj}dn9N*c7nrb&-jSN-E+T%fp$l#EHdRpFZl9Zvh4y5~1^b)6Uhj}LawCheE(^QX%3&QL(!4paU6%r~I3_rmR&uQ%!vd{t#^NDf>U185?zps;Qt1J!a29`zU`rb2}|_t>h%3pJ(^thMBHWq{BiV;eKfc<>jL$N_V48vCn;7&N<cUuRGlLw+N!4S(B{M>NipaK_52OIh-T@`WTmL`48GBECBk!gU>y>xYPRUh)K}M!@2e1#7XZ>>6qh%czFD32`aBW;?3!6O9OXU$3IB?s_OoWGOpUm8(ea^H>`yL<d1aH84=;h5DUwMTGu163hwU)Z(c@`Mnx-94};^6oJI0!X3DZ>8cMzj3>1m9za$wxwX~hnB_Fgt76O9W&ofvcZ$vP!fUYyCd~Obh21MbrL^d@MnAX`n5U0YRf#QHv}HF7e;3QB@=WU5=JrP8!iZ?VMB@bTbs5SaoV;~UC{lk%1&ykykwKBQ#3lsQ=bqH8Pwql|mg^9@>QFjKNinT?v&i%!sf7~aUYsupAskCOkwzI-!3d~eKQoHM;C34I^=8`(&n(2s5*mbt`foO4fnA94wiTO2Qd|FN()i@3kv*LrOx;Lt>}S4EwHceqWQ_gVnWdOZ>X3SSLJ^CC`?G(F1(uxz;8!_+8Oh!=+=k!?K#<lxMe}|={D`(`wIRu(DpH>jzk-D9RAQ@KJ_oC@TqlRp)Q((P=;8LoNH4_YcZl-P-g2SaxHtCO(QbEPg|j@jPzJlZNweNn)e6Zk)&jSJ7z?{ScFFvI88Jt%KpjzXd3@hd?H-{v;HCCAp=)WPl^Vavd$CgLM&L7YYpxJb@j-#P=)}s*akSh3hXdjZ%kwOj#-e@Nwlc;AU?uI#Z6X)Y*`juX<o%oazhZH0CdG_Ngne=7UDG}W1E?-AHzE!{rDQY$fW{kFW5^&VkIQu#gA9n0Skyq>u1R@U0=hV?)qL*0r^7U)R+)3a%I>gG$aLvVOnR7I%?|pW6;DImsZTSJ48AN~a56)@ENnV}Y>UKgkNDMzw@A7Mb4?W~hA8*%n~-GYifMXECp(z~G!%q+F35M&t1|5D80^Y<$eNrQetZ?m#)8J{i|yZO!n6rHvn*9E7RJ+g_z>j2X(Cl8xX8u><_=el2Mg)}h{l7iHRHipkY_m3PgX4Rz$4hd=+E4~bpLt(rWFeAA(Ft|3{wXxT>BANT?-$j9{~lBgd!v1&AB6mL<;<o*I~;Nwi##x;xF}dB`55Es;QHw)x(n#k94e7wt13siVvK|>*w-sjF@6y(dzqnzMo*%!6EXdJ<r%Mu(bvA9O){F-w{a}5iBX=uSC3L&|1?$w^f8Un_`DQQNNL*Wwd5_fd-U9;`50$>Snnm|633g(IXfzMR>>Z^}HHjoEahAV#(?SDg5}Pv1#^Mf!&DIlTu*|TChTPTLRt<^~4JRtX95jO3VvB)Plk4yk3cC>YATAwp_nAA~Dg=!60eDBKMv8JASYa?sP=2&7y0cpXG49HSCx&bi2mehRLT{auXd3-!=TA@hlLM`tvZuFil9ZY<}%TovK24LZw1SGXKR?brWJFpVri~R-G?hbMZUjRNw>Ji4WTLw80^21}rt+@$1Bew4UYq{g0?IZ^^z2WBb<8S-?|3nfeGrZ35LeAXRM*C$iFMXi1gY?y|(r@kBkw?==I}+QY-@ZX*4bfGs=#i#2q!&59hu?Pd}84`3>h>l#D31Agd5GyA<`c?dP{dR^3??T>e93IqmQz`Dr~fPAu=;k#u`YphQb<;qrVD`W5gDaI~C<`M_6mrjdGsmISL_=5<=OieCLXp2(Xpi~EFobYFT<<8gzeKJvr#!{N)lX9;7UDKOGyqOv0dq+;BN|5>k55bcHHo-h~=Jd0-M~s&THesM;aT&<4b-!H-crp|IZnkc={?x(Bg1L3q$E{Oez#<r}b$4$k=mhoiD|#c&78=QcHCeedi*D5R>NK~e!r%)PweU^Y5;fDX$~4>Ir2-JO?>w7yUOZ3>t=t$FK&{1|L8iHvcul|f?ICceAu#iMYoVIz*opu%;!t)9`br?h?$1xjjW2Ws7qQ5y({ML6fV)Z;=s;k?4h$?HrE*FutAP=}U^%3Ocw8fqY{jw$>1x&tD^Ld@-2zq7y>IwYdk%8)e77oMSz4N8a~MM6V3%>$ZVk~a)06rRTrv%O&EB!uCJY>uBc&43^}{c$C3KI}g<v)zMPS5V1)$V0r}EwyhohMrYD*sOkj?Xwe={Uv-_f|KE8HI-VgIA-5mh745ZEEE9TlbGcPqk!eDfa$h<DZMY#>$vH_C12?O60J(C>n_9<iYW<BuK>Dzkux{2MyS6%Oi!FzrW-aoM_rBJkQ2v;O^yC`K*G7R<-_2{2M>561sT!!;=}B7+Q}qH+~2z|r1Pp6asJ1M>>mbJizhUjy_EpyJ8o-RQQ{f_IUWF#Xz$xlz5B+^{<&;_Pdl{TdF#N4N9WiS7J~8rX%XPD(9YbZo}XS050=j5FU-ABWK_?HM3NH3;k%Yh0Ml_O|XxBXLyQ5XsyDU9@Txdl5rf(sLndIMeIa#&5>bI4Gy;j$BDiQMqbXTJVWRhTQd~WfL{PpSR+f5%+#rd8i{5vRvanyGJnfHGGfnI|d;$OQP7H)X?<pjf5&>k5-4~faQ$o@nvF)Cl`aPuvRVV!XK#E5+nOyr&tQTv-J1X?JO$}6&bf(cSi~%obwN9V-6;f&(Ulj`{#8mQ`}dE%vdi{Y2PdBAi7sM$|&kpc^Pqu*}I(Eg&7(*C2xM5B#DNo@}L(~f{mLsQzqZb;fJL(;s|y}gxjg|xQVu`fUn<j{<HYIEK1%}x+z9+B{AS>LklV<#eJp@HqWvjpB4(M0SzH;-|)pG>>OD%qH<+?{+4e-s%F%SgSm8Dlj=)VXVoGjtp}mHYBH}aP29|f&4Bwr76IA8#&50#yLuSaaj(qO<hx$JLxl;Feb-jcxYx6m6uhBMy>a$kr?W!yJ6O}q>(z|r(Et-|xjaA1(?h;I!jCp0aSxu-D!EyzGRSh?Y5m(nf0)gNK&z0%?@l07EV3%E8?0|O8`l<w1BmqIh6_Fnjc5>b!})z1uvCWUB%2s*atMcV)U1{gNa!#?H^ZH+y>797#Pq6?FmT~o^D@coQRcbl$vl}IF*BIyFpJysmPt@FKn~voTJpEBl!Lb`#Mqy5){b++y_;mSeg?&zB#&4O$>enPT31Ce*aZqJb5~6;tLb<}(n)9JrxN88loyF8%Pf8=vnu9!TDbZK->~EYGT1_GBwRR+HK5aWeGBbS6`8Gx9z;SLCr_?@VPid;Z9cy>1KlQr!E2c<_Ak`DTn%LSj7pUpr3e2s@V^0^t<sNimNseb2!v+}_ycT8Q>&Ltx9sXh-NsM(X-g3QFAP`i*PXPsn4(|I5@~E01N5PPlo)al+bb*FuLnDKs})SW<tBY)T+41GMaho>&CTkvQepblqwt2-lPLjU=>XGdnf}?!h~F^yHR$X{8<M#I<6d0F(~iy)K7nyyT7#GSf`mJCu!ohim-_UrW(Fkfk2`(SDk))a_T8=;g|N+{e3>w?0G>PSnM$BJ$g<5~29M4pM6M9>T-1VxQ(<u2?My6yC^^KJk?6fU(bZK=4snN1Bn3WvstELo2(kzg#P(W|;%T2m&30%c3`sp22@qc#xk0=J{);w*;-^f_ofl-#!5ZmODT<S_>eqAKW$np%9Z7P%sw7@Hqq6ju9R;qa$2f*>(hr3#D%+hV=EuBG>k7@zIngnKGI|>5nF%%vqAXfVfPj@s_t!91(*$gvP-4qmu{GQ$zbF*V<WL}kJ8jr`q(`|dk>_6*8i`^pAPwc4r3_^cGmq{Lxi@3aW}gKsyf%%B0=)CK&Hai~?29@lyAJRQa4H_ky8>TyLj3Dgayn~oT#G@03|gX$sQuE4zg%U5+LLff{RErF!KKgcH=!K`sif#C6)^@C39?*pD^~d9xgfD=;UBs;{yG#|!liOpK(6XrIJa@n!~lM_(WPP!?1>w%^fG&r8>I;rhTE{>2As4ZVpOF7u~N!<J$j<;iVkxiX?iiK)!T-O87?7V@D^v42aR^y6h-(u1%;j}NFZGu9;RP_-m;dzZqd^j(BZrT_EH%n!hz1(nJvI8U{K22v+>+gfaVHWvly)mf1WLdL7i0(Jb$!EWiT!Yw_6LiE-AADSwj1V_PW49l)QeFLF0*8*X1@=cE2u=MsBaT)qnh%?EDdpioaV$g~0I56x*vchh!v8h^fFhj%>xqh~kc@8#qHxq=~0RwFufeYENYKiiN|(%MML>L-Mh;C3z5?J-J^z64&lk1oJrbbNns%-zb3s<tsA4&JWvtWIlN?ZJtFk&^z4zZx2s4j(C#w-aUni7T@ax7<h^Rl9OkO8gM5#Ckl~x2R6cAb4JSJb~>CK#SVIaw2)f{MR$vBukbC|&rRejw2;D~x5pa+<7LtJ_q@wE0rXn|wl}afAd_<dOo1DSYCy@NXu`@2sTAe0-~Qob%d*b3GS!{Uzj+pY-MW#GE%xPkR9__p1P+A-0-pe+0HOdFbHYdY$8t={Z{)c|42My;+peX*zrXZ@1&M?NhkagkU6tg#_(9Lz|JJnYc}?Ry=i-l_wVmVd>A`mGnRQ2Yy#jwAYnG#8IQ{+IAJ$D}Q*;F>{SW~)Y6aPyg8!V=l0@$!AUxqC#Q;XXYFW9IK)irXmoE?lbYn&TW8GdecF~&Fzjq~hOo@uh{E#;=LelCA3W&L;3QP*=6T~G_%@{F7T}dyBf%tU<6p#8szcia9`y2GpVLv+fFOTpKrS$I0@ACjoNKzoSpZb&+z$RQO$LJ0`8l&y47MDYw4yoj;j1NmJ@6-+wBgfY84YlXW*9b$fB?KwWm_+h=`g!s~Mc;}1Gkjs7tl8FgzIUYx>j&e8E(k*uIam5X?<xBwADzQL%27MYQoJ}?sTf3-BBin{*3{^)sCHFO#XzrDziNXi1VK_5ejchh07ha>i6BH(W;;8YbY(PUu}#w^gfrFl=Cs~iIROLM4@zofoW`W)=M42e<aL_c(cK-|sjIsw?P~LPMd)<4tbOp!DU|xp&$DfL>wG%C&(x8-?40J^8GJPQq-ki`wi(=fxea4{=lqYkjA$*ZMzv;$1=&;TnY)9lDE%#CoMD+cvd^>~fM4tvh5C&VrqFc(RL=ey;bEMy0LST1Nc`(<kRUm-xzNWv!=7dEZrp>bZpa)<e$BXnug1DJVa~5uXGRHc8m@K}Evr3VSsO-UF6&sF#*MS}^%|`OLr;HPIKW8u2Wo?yZD@4Y1GPB2vx2gZ&k^<<xwR?EQ8sRQOMcmxH}8ntuylL06zb&K$)lma+Njy6DN*kSt=8x+z1xmrqPJT0pk*OO_pddN%c%5vXKes;FaR7lJRT2<1OjP5OVV_%4`d+*&&ZO5$U^2IaTqeh@d(bK3^S4-qJShAC}C8RQ3ON2VTX$Yzv}?MHGE$*Wi9nl5*DZp%w>VFFfBe#QJ8h$n0!T@Z3y&!jy!V5u9k=~=a%)ckNOa|{u()1&f9~h968p39C8Dlm+S@_$+<+syYpf~?hUEHj)6QlU~pC`#%2a{K_xT~909DgkU%#k<jE1O3Scb+P24e(%KP9d%YyzoYbMRE&Ud^Yh0`nzt2vHtU#my~Z5W_`e0sO`P{-Z;az++1f{KuUzV^EB;)MK+gB&PZvl6==_?J&67e}AZse<XumiT%wUVI@yI;)QLRpK?61&>qCW1~6*1?ZrNBP^zBu3g;&!G}EuND>t&56A5zbY{z|0^XCdfvZ^xc^U7NQWyVNwQGV^(_xSu7KxxM1=XTNM51w1N_9friZT!w205Jdf?81Ns*`oD_U#}@n=`T$Q_N<WT@+!?Qi_$CgOL+|{kB<HwLulUJE#Wciri7i#QOs{P9F06yowt-6d9jtqd2-X6f+SFoRN3S;Xj_9*85+?x6zGI@fxMUjKMxen)5Gey{ZRt*?Ci6^i9FmYX-fAmh5Irn`flgM7YRuWA9}r!Gg{Q*4I4hZepw0U&85FrUONjy}ZQnb9w#PERnkfE6$>2!y|}E6_CF7s_SrQHLo|JQKVXQ7}b)-m~YxbZK(EP7B1C3$KOgO(N2Rd93B?)zZrwF=KLO)xkKC8$6#9M7+=$Ex0es=et$lhgSD0?<QoEM>!Q<`21Y80u%bw{%0>b6-42{{c6cB>%{%!al*J(acQ8<wMwLk$|L!MOlcQm9pCS+fM=b(q5ZlfFjzA8AF?*y@;PtRj&CHuxrsKojUOz-BlAb{yq#1Un@-~bc+Q72<qMfFj?^US&PaRE@0#!&1tL7TX;gzGf$Ey4iXYL$O75Dy`(asCHl*;0HVCAcjXeUy+4Tl0OA$YUY88k>LQD5w=7Z;gzujAZl)<U+yGOvy<M1$^-QC19a7)3qg#lfv-b^i&GSb&>&BzEyX-kkWeM`{K(jzJ48SuA^>5qR->BWxGd@2MR2vb*#|l6*W!76gSlw>50rEjgJF_(za|43J#-!LQs~4w1aNh5r*c5d7`HTxM3>slZJl^T;EP=W29!^MG}vyJ&pGF%fn{f@<L;bHpZ*ZL&T4{#FZ9`p)5-NUz%MfZEa6qqT7T>E||R+lsWY7-&@-7(dch_q5dDC#ES4bQqx^!Wt{`(GYhbM=F+ASy_`QiZcaR1p=&Pphy;Av`4bnMQ8r+(lnq@0-?)ko6iq`grumFx&N3W1bNogr-?w747ITx7EHt6Is1l2=pXq>Y4H3yr;&1aJ7#1qzfv^c+MFf-)F+yuIUgged&a(88nr3cHG_R#^nZaR)Nfj{Kb&o)`UioLaVo@oMt1s#D0Ud~OT=FacbLt!hh4L?Xq$70Dtl|30Wo3mG~j}K|4YHQf60Hi3-JL1E?Q;1;A#V0W`FsC)Za;U4N8Fx^YMUv%slRct+d^nH{rJg=SUW5F6)Ll;B*#@LL?x#_)(mA=f#m(%KNZ0?tsYAz+ocsKsI8VsA?{!PXS&;^AP$^07xLGoJH)nSKwJo+zqs>$_J{0+$*6s0yG^^M2zf4J06HW!c7`NhAzWYsnu}m)L$CXS2cuv(e}c5S{iN3*;L<Xt3SsGc!Hm6yZ(U4mh`X#uZoo0GvYwF#tJxtgJgf|lxlFMwVN8l0$bpqaH*pHU&rD!mj(SHQxrb?3A?0Q@`t4?lxP}J)~t0_Gum1u8fvDP7w<v*EFK3gH4(9^@()>79Ynq}BF`(`{>*z>3eitHe;ce=KvPhrX7K1s7iU{bo!?H&B6i<*V^4CNqY)zd3mE3Hvi~Wjg6?xd<n=8UA2VObo8X!REBalAy+bV)wEYf4i+y6)S36aa3>o&sza(VjTlfa&Yb&&MGP;sswq4z4WvfW($Y8abGE&@R7RTJ~QV!F6zBhO9FMb{txRT{WQsm>CJWEpkJq$O!+#U`cWr*X$)HKkQ5JhYcq1w>}&NJ8ZER8Rk&`PW*K^FFpYx?1FLzlevQS#O-V?-ku0-;P2Egzl*=;*P=?3Ez9y*)<(2{2;xp}`M%|4Al$`EacBy~*k<L6V%Mgfib?#=?BwM3wpT*vb5P_($w=E|h!u<nf%MGs6c7f>aseG>U<^N&b>Wf6|2GCZax$-k5e`>q5GBH(W5oPWhS(-<vpPqiP&x@@ncWAaGSW^cjm4GQP<4rXYcP{0c%s$P}LJ;IgQEHEEj<5(GHE?N)Q9x+x@M`yP}6RZ2E2D7GfFjYrTLqqUd_*rny2RumP@fp^Z=B0qw_7??;`A<F%>aG{?-eIadhyDwt^-OXZ*(e@Bg8r5v<&xyqUX4F-M2}Vyzk3pFM)_86AUKJHlmJ?<psgn^=u3l#i6cfKsH_Rjp+RErGP7G|5W1?z4h1hfh(3}~bW73&!<;f@UOm-urFI9ktHl6)xX*5L6WUNl^TK}^2rMvIGwTRz2()vQsgW@eZAzbShL?YNO?`8~8*bVr1+Q3UPn`i^jM_gJMKF|{9hGf}j(g0?`Jj|$CnV4g&c(+Cq1SlEJTDd71H`<~@7t|wN*p3x^mT)~1(yuRzO?mP!8;bwJrt0wC(cKW)AfXVFS}?x+koKTJ9-4|n$UE50XKJoRN|S5;5?XR^8$cIw0$FuJ9W|^p@<p97p#lg^M}wbRuK+sULk1<Vq;sjXqLr#ed}Re_mB@t4VMm7kbs<-rpd2iXo5-U9N5NgHndMxykOe9YWhsD|Z6_GvPN-~Blm~QuL&xz`IG5x+KocDSCefOm&9Fu}IW)*n)qdsfHgc_Ia=2}*$zVV#IJP$%-A=<HuIhC7OMksta(sl3zoZO-YW&*Sxo|`e`oGy6l6--}nEx|X;N|~vlwR5QXJdJJ9(tt)(rOkz0?PbpD1xo4#fj+3rVbH-8`dEr+yqi503+{`2*ZF`;_~6jo<pS3PTM&KFft`hfL0_L63EamgRvx|VFkZvlsH5i0?3sG0R(!Bn(P21^*l|7uF8n0Q|h8g^$pDbP~V^|YKUKMz82SP28OmWt!6ukV}g9$5m~yLK_@c?=SFh~C8M#oon~GzLYBBB9-5aDi{_z3$Yklx$&64>Ine;-3?-?WwCxTHZhC<Z;~p?nQzCpx?=<<&GOAvx$r!vS?67Nm(A|$zip_{}d7Fh^xJ2%}z`^%;m&w6(U4Mwy4M-cEgvIiHPy$bbs(33{HUHEgA&Yf`9R3;gl%d3{lFm~xKs;i<T7z9`%kV>`52(X>9o<aoc|HCtp+1Hq|EKERxxN(da85gEG{l9<8VyH5;uy-WYJQLNu&0n3(7*dJn}}97&;*b1Sni2HS-|H50{z&C!BAQ{+j@XmgN&^=?KG<+3U=Jep67wZU%ZYVmd}TCNdZf(Pw5eh_2hM~mZeAsg47nG`6K*n{d@jGj84yOL#Le)fGVjMWrc7kLsG^9a(?F*3L~Q6ySyDX<1jB4b6uHiFz+TKGEks^$H+j5=Q+P~5)T@G#An_y1>w@Mp~wA7`@UoKvch4Kdh8;{io=qhAxBHraDrhu($*Ga{Ov?OXr+q0J@>c7V~rP_5aDQMQ9l^0`20X~t|APJBX=bqao?Q^=(2V$O&H@$m}fN3%rJ#$p@sDp-t16=9!Yy>S?=gU5MRfUDt^eqZK?~gYuHOlXI=9jQNG0~##G6Vy(c4icsPV+grg*9!%XQ}h~H(Wm@F2w&$Yn*R0N}BQSS+^u(_CPH9Suf9ColaF~_)#*Q9-Y7JEGl@Wd?yMH@XTLUgO?F$D^m#kC&?9eFoiL1*bIx5^db3PVl~WD)PY8=)ofO^IoTo`E-+C}-ShkRgp#Mcp>hCr{nhQlF0?>N3%}DkvR`RgAKrdvB9mln!8)h{r@^;6hT5-klp#c;RXTcvpnHOaH``g|M*ejfW;(!LLyW-d+uiM<U-zW5MQ-VZlg<QM5NkAj+e5L)_IMpv$;}=g|R52YeT^(WzF53Nd6Fj=(BWP7%&><Iv1tW=b#ANh`o4Bc>WdIA&O>9Hs-xowAV|&EqfKS-%!yZdbdz3vRLeucg2wxEL66UNyEw<Ts9<<y8Uu@s(}su9POsqzKu(pe*u__Q_1FFFDdPDS)(DI)JFp%eX9H8H0@N{|9u`v3~2qqZNl#U=%jpc-_OW<Pkc+=4b5<y!pYg#?cs%r>V>UlnRS5wE3K2%W)jOF4xYNR3Ye8S>@Cf+jofG9IV>SOM!zu=t4nE^%~$FN!x>m8^YXF^rpw-=;vw7ZaZPf^j$hvL3P@m{V`J*3(UH5$mw)Ii}M0kxt?`$lu*V<+?gnhhN65LyaQ$_?N}(4L8-K+MJa!T)M^GK3I7CFoL>W!`=veCO)^mAUpkZ<+fWb707pB&Lw$M1kM<!#3GgNXUFsRpA95IWQgs99aKcrrK^5=<`$ycqtzEfyiu*)%N<nrF8xq00+OAOFQ6fmp9wGCnv!N^wuB-~xhbxxbFSVPUfU(v@t*dkS;I*G(r5GQmF*uMzi-8x$a+Pl9?5+KN(|47@kC&t`b@_LL%*07i0gIw=vdhgf;2Ohey8swP5fv!9%PUom%`4EHM7{TAjhu#OJ4Tj)DPb^BQ^%V6A?>_)vjBTM_C2D<t|eHR7UK*$V(5ZhJe$Ze>;ewO;Fa=lbU#A(2p8ovE6NIL2I`hDpl@lOF}J|dIQ;|1xC{czGtYYkWm@{kG^e0bW4gm*1;uPKIykR6Ok-406GOr=&l=`;BqqnS^1)Ozgc*W{mm*;spE&OS*^A%aEgDhqi)xBb%mn}<U4Hlgo&{tQ#vOPEyiqTAWM}#gQLW?frG^vla^pD8)x(RP0!u?<cpT8TW2#=bKBr8IJ~)v`Z%s|KaukJ2?^!849L6rYj%5tNGO^g|L7PgkwGe)-XwZR1rA1ejs$hFTCkL#fh`HDS_!4%)1BiS?0N-DHEhj%Au&Ir%e#qRclAtkAq4!oI@f>Q@&dRq3oE+qOM`ZfrAAu-YV`Z*T{$F`nw_aFd>fQToJ8@|T2dglWgdyR%9wxFYVVurMHDb}YRzH<m$4i*Zc2{m%T&zCfPc~t)DX7JgD#io~k)@Et5Nw-QH6Tw-k~@TCjWT#TOf*3;sf&H%lldQIhP-U5{~)(+?hMDiuu{^6rpLqLkc-;W&`cI-8y>QPiwrs!LuncOp-sr6cGx*h$qLL{L)~MODW;#7tfmnKVY(SFUE*!u!<Br`kAakuub`Mpm<420*-Z@wfW(=VJ1YowT!a^vbB^a4(lFn`3N}8tJAf4&%N4mGD=;aum@h*uhuHBrM-=4MI446KqyYBiFhH8Ymih(F!Y^O_g1%I>oxoK|ZpaQb`I1^jC}iYbM)l}3xo^Cj5@%1slWO2szjk)7^w%<<)Ig3mx-F_svC+NC|8rWmCxRpz;z)~&0g5C9kZ1zziU(w2YGijdCmmHlj6}#&X1Qv-#0ewhgSx>XZ$)k}YvFbEI&5;?uiNZV<H>?6=^cifG8h^JGXETc2<%1`u>K?1+0J*=lvD%}d(Fe(QOnjYB=zz_SY>Jb<C-oAJcplz(!M<r3OEA~^O?!6z^Pkmo=5i(whrb_ci+G4LTO((7-y6rN?-;|rzADS=Z<c{#WEs3cb{<*!_R1eqZT9{rlcOrxk0NU!3?33!eaDUwHkGYHt14I<P8~@9Mb!HFX`}Bv%cw4zXpin|8C3y0B&e^>=@SFf&+x9{AoH<rBf)H#8)QR=b=T?)<J&{R0?`e1h_CF;2sTWm5m?8$=V9lY{BT&>4sYryC57UFS2MKkjF6d5rGBu$w!YaHJX#fLkcOjs0Z}yfPHo?JD2NDQL+wp(NGAg8&WCAqAqh#m#TEn9mq>5!n~pcGn|eF<#%x(^1#V4Q)(5UOq<P|kYb2`k`JC5T8@psHdyo(MVZA(%pvrwcu0f?xvy`;RxEU43LCgAWJhOR-dGmP#ReF6OFMA2?35o|vYXpVoh~Xdegi@4Sc~IEwOk>3qe~6{dj4q;%{I<(<Uw&nPnltl3>?>|O(lV*--_(O%F8^rE;+FE!l0%hD_mBN7%tw%F{bU$TQ^=uTd{ArdI>m)4%4pWE(bK4CD^x<#zjH9A}3m=kHi!VD}}p__eK}iWbX>(pm391LwkeFv*cR^2g-{GgFj&!A$5D;xDs4Y<Q2%9qG;P=DJv`M(<!gDl)0+4jLTF?Cwdn~q^?Y)**6!--?h3iBy1mtQzXmuWnF!oL!4A9mZIxMA_i7mLKNlr%HTe1B*N+mz(OM~IJhk@xaMHSalm~OvCZ{$FA&bUN8*|0!zG4v1XXdy&+gUkhRNDWE(a@K+B%3d<P0V==)cMH>d7pISa;5J$L_=+?r%X&6WW1@44(537*p;Dm!rTbG2%zVz0uoUq`v|zPp*Kt9Uf(N3^fJ*6m+!^=++cdx=&^v?wlb7A#8uO->B1MglenyuntIQV?q6U5q|(|z+C_*K=WRwe@~6;v%*y@yNH-$!F@U@CitZnfGAckI!Gae{r@^Eo7I~K+;`yNmo1<#L|wT%e#i=Zqcsdjj>GBQTKqqeKtYIZ+OB54_tyBYuLMCl1gHvy@S$#fhAJ0aaQ1666Ja~h(tUFa7AD`Kic=2@y<Len3jDqf!@DBreQvFw)p;4J@0X27@U!Z;gsElI5By{r(EpRlvp|8!rP~z{4*aWXD8!mco@bje@WP+$CLWNFmdHmFO8!h^%-z=pp|W=?;k|Yov_N^*tRtOXISf2yiT%7;_{1S-(oo|i(*WvNEq}xA+QX<2+Cbxtb8`$ZaCNC~8?c6x0uRm=o7Gd#k+}#1^3sChm0)v3%MGk6l?Q%yJk>kd2}%XXoN<9lKlL!i>i^?F6!;xYh&@&F%zPeu=e<M?A8!QEHeScI9EIvxNOpsS){3g@0m!CE>Sx()5_}-<lAaO`tJ`0Y>WSbQp)0RaP5y+{#t0FiHV=Qo+Tn>M$rt=nU0*=;kzd%XUOzH%FMsVgk)H9R^LA^wku9wu^ICGP64?kEJmN-oE4p?G+ZPeqkc(233JQe#hfFR2Q%#jq&aw^xesZoCvIDv7Sq({=((7_fBm0)jAxqZ^Cdh5e))Vx&Lqqbk_n@PV$-`tHWQt6i{+rzzy`nXhU7uAH>5&|Y`(tHuA<L<+xrfCG5eC@d3S_g$2W6mDlnIA%i0%_20P0480_|@)$JxO2hM@1cV1q5)^A0?$>4Fr(H!OAWnpA6IB4FGnfzdMl^S_oh3mqK(>g2d?BQHugEg0;6xU!4uC~?<U$zM6%yOQ(qORq>3rFe5iry{HQ#AM0yhyv<-TEk6e+5sWbK%?A<152om%pEWiw&v?@yR=JBKv?84Gi#@781Q2`P#8=9lZ%2lKwD~%!^t-8R@-_EXQZ@ZXeRIHOA{`suqUul%jBMo5zue~*NB}N;}bYVtc2@NxYc>Nth$<HDcN#zAnbV~&c)+>*od2Jc5wNCT}6=VXA7e_ECuUr7(Fh5M$h=F$fhdjs&LPvfkdK$DrR#j`j$$216JgV;;NV(Ajv<w_NIp^`!AtcoV0Fkt~2f&B(+1xujYk#PN^cNb=q{d#y^4&BjT2DVWZN%zylu(jv_g*-$soI53`K)xV2hyz5=j%3UL8X;ppO7m6#kl0BPRT;NmQhYK#(EUBFQ3p<ool7_Vq0q+rl+U_=5z<{<<A68Kw+KO=cE9M!;%eO66CJp*#v`v4foeU@YITg8XWO+T7vWz)Fk47zSm!l<@%51%Q+?U!BHgi+tN-6YviuaE3*%>Z%Th;oZNCF)G_KZNJ|Eu51PwL_KL+e$Y4t$LNW$FqYmRokHvt+!1;3Qo$^K}^5n!Frn`#snS)r;jl@!)9nf;;2xFMX4n)<)<^f>lyrF1g{ks9~ED_puix23qUKwu9`FAty!ewoyPjY1FGH0$B(;lg85!a^D)QmrH~<lK~gJo-$}U$`7~)5WWxj-E>Yyi0&A4~rOOuqniT(YC@gfGrgbYx|DWweBD<uesU=9!8rcQlV}t_WIg^nT6TE8-VCpwy0Ob?H$l3Bg!sEApYVjl!`Vkd0q8UJ5q{GbvHH4SU>AsvKfWF!)WOpJD`0Bw#5!8eB?&()ff!RFM*Tid^GX>)zR(q2vQ|QKGelTQJA7yqg=dg+2YMvU-0M~NaG|4c@Sr_ivd@z9fp?EW0j)a?v_mjNj_ejXA33v4-hl6xaUQyhWK{fravnLa}iBuU!H-ao?7;XEdmQqC7SX?f>jy5INm{*>HbR(hu(#ttWyHFjdlFWpFt!+rl1v`Maox;IkkEGG|Ck<@qV{9(_qL6DSBt^?h&<QjQpduCp8U2woGS=$WL*Myw&#GW!0tX2)4PMhOC#UO$>N-v3*vuYvLUc+0^sCCokcMd3B;JuXJorOy7|#&`IYmN`n9d1IpGZ-<$BL_2HCPNy*5Cj+$+NSO#7OL~zC)3%^I}q>UR;(W1N`a}_@N9#5mCgAk_s37i7UsNZz#a-J&Yht1yc-QZDG7g(}6z@F)C2CR3-+J$TxWCX)gH3OiG^C91j~~D-X6SG4ieZ*GktMf69=B1D&Z@Q5=Z)+iKv>ahngp@T42&UjYYeBX|+xAGkSL8xVhituNO^9c!7Iuw}62EJZ`E2*K)mLGWd*E235CDoeNE*Mzj$7oho}8qJsGQ8fSIrSb_HIIg;LuFo<$#<c-^yF!E~&0ivQ3<KTApq4)w59(raJz*q3>&5tR#R&0+btWe-+X#Q@WP5S+w2%9wFjauH>l&EMeMOHIoQk0!R#gmVdI=5$T%6!VcMy(#%Nl#;=xdB`G_DBf4QqD}y2~>1y&4@lEj(Au@Pxam4kXql0M$kLx<1Bf>=dQ2|DNSrQ0@iZprG}dX_>t;v$x#y<8%txyYydh`{|9XHy4BMZ!ZMEtR)#7KCM897oxXoWyVEH!`~pNH@v){Fjjni@<sqNj?nhyTN%|R@`L9Y;=_9eS*6e-Cucw3JD?H~x@2K+0^K?XlA8vu06B+X3m!Bli6Zi)JMxhV3Tfh3;!%`U>=D{zPnfVLBy&h9^tDwtJ5YSvbc1{O)<tFYU2i|T=Fc>^nm?49n)JsP&gv|<nCz0%XLrdG;{ZkqpfX0W6nK(|&#AVdKltMdWkY(!*Rnq4p6CDZ?4x$b0QGI{Q1=(1c7LLjZR+WS@Cy%Bi7*<rdO4is`qFl%Z}ng~r(1ttbG>)Q@QQQyY$(u)2g={7g}2y7nq}}He~zFD%Us(9JmBuS01MGhZ$7^_l`q5ua8nq4Ai<yn;G^BI6R;h7qr0()tGSS-=aYXnDwJ?(b4EbA)*`dRBjTawxp2Mf)2%vGhbRBi#D6A^95WM!XBe*8ony5*-q^Dao<33P>Ro!XWWl{&>_@=<?7MVoKClWK8gS>kzh0b0ml`6G1i7ttx=jW^xdzDgvSyk86P7q=ok!_z?TSwi=z%h&MZ`)wvl~;5SCf6g*|=?>&8P%QzKD&Go7c`P6HBHL$_f~t6kastF<#8Fz$F*_{HVyxYZA(_W!)5ol|%{=twF7U4vX3gBaGQJUeyxNzNqP4S_{C_gGK#{Z2YW({KV7bU<Zl}nS3q{DvogpC@xj!y&LN)gT)+Tv$cq&B1FV+hMsIXoYv78;S^3SmOsX%&s<yUGdvlzmo#6z8z(5Y-iNU^1Ge0Mh|S>$w=~SI@3_36ph0AKK_U|m>SAZa<9`mXpx&xnL<jqQK^qHmVhZ!9f2{y+jJuomC%c5t_n@5)FTN>C9IqnUX~PCX|DW*zoa*o>o&gcx7&USqj<{x}f~~JGXEiKk=-{8;-|dEB7+$a-C@j0i)WHE7oTBym2RKQgBEqWOycx8JoJmW39d@r4&MP}V@fu^Su#_6IafMI8IwQ?IpJcLz?m3#afrD6m2swGmd#jiI@*%?h`=A|=)+(speBfaVSrE;>mFn0BZ6#hy5`>yb5-km$;U0hj8sK}-K}Lm`(B=-kO&oYvJ|`GeUhZauw64D1j-6ddkJ4jN3JHcEMA<YjiJWm}MEPo(!t~4d4sG(08wQPpQU`8Dp5_Nhhlj7F7GE-wjx@z|A8L~g>*6L3?e^lC+cMd7_^eJG0Vz*=OLR0$%~aJ!?_X3!`VQ=a)m|pp=;`PC>OmBLz9)UE*5jdQ{;>@ch$?kyBPxS&F3Nn3k+Mt`c4)?ybZ<0e!q*tLOqolXU0P3S3{@~U$j-r}hFQ{-)3!hd;!Mim6?0tj=THVTOwk>k_;tqtP5SmpBLyy|#y_*0ze-_I7lreankQ!AO#Wk~;h`}4ao}~$5-XLug{S+2#NHg+J)=GH2am+ch^gx*=3oOU(@DFmf3#mF5t7$J@2;AhAPrO<f>x9N4YFNn^g)?bK?4W~@bLAe(irT@zquG|q}A5cr4R+!#Q?KiV8&W%3AMCdbHRFmE941RY{oJ6n(L8+piw%(6a5%&OBMTEl;9wUto!qGra3U(X*~Suhb<;@rQ?%a?5F2Gk<(Ww|8bNRcoRy1s(G^Q#;zrGKG`?sQSNa?X1?fM`!I7jZu4ojaNboy$<Z#49YZROC~9CLvDtEN-w}<bVnW;=cjdS&gtuwV>*aVm5Gaw)Kyf_QqxQVqJUi{f0s(gM#i5Z@RMIUE@(J=)n}&<vQq@xW%isd?kl{Y3m*|EDf<FjmZ@;6B%;t7Ep~MsV_@N|l`hU*AM*dpxDHI2Z&%iwG!x<){1XBt0qiLg*@au|EA>tR(wHU<md0l!vX049Di$9$UmS*0&T5gL2BAiGH>G$+V&GaCWv4flf{l_EUIzOmqciXkaOXhZB3^Wn%haWStgz2NKLj{5PF0LWTUyD?8UETm#`1ff#kP$u?C;a)(GA}gIkPUK3tKZ?;GQmQ`Rb5~O?E3?WtRiYhVz8laW#unR&nqyc{uzcO0tY`axt5N>GS?XFEgyVn+>B=SGo%5?ihd{u7k8B0P8TU6__H^bKB5RN{S$>%L0#aFuTX>|&CGpRKp@(RL>Luu<jikTX3}+$6{#<uDqrLotEjySO5O?FBN{!;KKAuFp;(_*(EtMUJOub!H{Vqv9jds!x}Fg$l$^1RFNpVkzA1?_cF_!z9|PI2qjC;h?NFux${Ju~Q)e~>Q{ROnPEr|66X;K)eK9N;pQh~uP-`24>GfrPH+&Rh{qZW9BjBM->#k-rr-Fqvx?!qx?EISKZ^Vl%xwtIPht`@nCNo`@Sb~W}o48me61U*M`Xmq<%@AbAfCh`WR1UN4sS|mK_5YEXhUY-sFW~xjCF@%*4a4tBU~@@Qz05D;X%L?l=%!jnUq^~B-V8h_`W9Zil?Ks0#^Q^-;I4M!IcBdL0Kj9Iu+Zt^Pw%i(E-G(?k(aI~2?BElS0Lq4-HsI0fYp(>o0C`eWGqYdP&j*_LFXEDUmYBTah{r|u@fadp+eeVlfa#&1s3n6T={gUsHvxev#FGa;2DNc{lzfJpKDj_Eb_QN{~E#^%NU=vC@02s81|=3bbThV8f%_^8t}Clrp-mV(oScjB-5<K$y-!Z>_E9?3*UcjS_o3WG4VmQiNZs^m@~S$pIS|wc@bH*wZcf}AJ+GdyQc0L4v1Bxk-!*0A_x(>qE&kjSM&b7@Km{|kNOzL#N&IQW$#K<rnOa*j{5y@h}72VKB?nZF<K8k;!vP_rJfixVyxOjbOnJwU#gMlSO3<TATe$+xcXcbpxsW89-wS(<q;C0^-S)u#11a3oTBr}282oB(y5j#lEkte?n6sThqa(zK|)Jq0O;I+a9!ID1lD;Ff?u-bINBUIj)7eg#F!6e*EvD9TT2Xa=pBmTCC*m1{UlbX!x<~b166ZJY1Wnp|H4DO&l)3RD+`mfumzeWaB|_NAMaDNQyNIy_LJ-g2zY@ftrvOcj<w^#;vpcQjOBHj9}qHn_tM#6w_*|&jaMjqm_{p7bg0@tbeiM$w2!Gy<S1M3NaH~lEGW8`XO=`kJK|3;0&TS#glCyq{H94X0=;F)QesI6AN~OGDLO8i<&mvo=zg}|dWVia#!vm-jjJgi^QsCjPjp4%$$_2%xq3EsT?Bo?CdR;dapuP!tflpiGwfCd6EU+U?_J%1o<H}TEPNCga?7v7Jo?t{i6PSW;z{g(yPQ>m`xJG!x#xSwY?lWOHB2B~pf@52QRDlJeW_3sQ@!7t4disEOeW<QpOQpf;gregK|M-4PVW-wRacSGn*&tEmX6+tQK!ODhtBlMX%~#zoKw`<MRj*!!5*+dzkR%y?HdYxjdknFRmacqPS4H3t0}V?Ha)n9Z(<WL+U34PMHEB01`O`}2}Ews=M}ZyRWgyh1n}1Dqmx(DG6r6N^sY{M5Z`bCB$L|MWsX2zqdX=wk;rB&Y7tnab`y>iw6XzoRDyVJ-EgkKMT^MC316-}dCJ`IuzKHxUPH?%sBNx%x(HHx*0>#MEc}w7F_TUQiMIhj5?PvI`6lRzXeg>p?`x`kBDx9`ga{@C2fzL+;K4^6Bta}%_==G->29PxHo0uHT03%{+=uISosje1rNGS3d<~iyl^S1GjJa0!Yfkdyn=5tKhZ!p(Nx8)=SryrFEvT&9ZPuChkn2Asw~@pTezkOJ08+v_|8Cro&4C@{3?J>=PoP>RQ@C2i)$gwfI(rl{=N=i5hzo>1c%a#dGB38y?!X>J(w^y0wxUeWgbSTHE6#|{jq$h+RWz;$*!eh<(NU(^*Mp?~1rkQpOuFl9aK+z`LsCr8{#P+DH6RyYBLLi>BLw%P!La0Wxfdj^mAXVH`BYei$b9EhxZrF9SZY~Jv9UbZbRym!Cpfp=fJxi?B$T2M>@QH8p%wfu0R}uoD{KJR_M+o!UddPNl-0f+CF_W%^I2apA!Q5N>akH;ng0x^%kQ@bDm&^(<@|$>pbv0B3p&37`!Sbigmr@ngf%W6;S!OlH1A#8R<(ty{yitF){Da{>*~{wfb`sG=%3ouSgSBkJW|w@{TlaAo`6&6;g5L?;)>Aj%ANhn>faQ$$Bgde05v}mO%`w^#y0yg1B6$+{7lb1jGi;R51b$(Ec?Qyn8v~pHyi{rX)~R8KEC4z@GRT{VN!z5%)&_~{o-4A+&daEuj_Q7E^E=VtNtqb`c0WX*&CqxW!VJXqTZUh^GBN1iV8a);o{FT+NH*-`kzljJ^j^$TvBUR-j04ZH2)mD!-pa-!`%gv$grbM)Y_}}p*}>xk=rc3bo9T7swaGY_4*%U<K`ef%h>8!`;33bf{vBLQm_FgH+enP2FDJ9$1cM03|lQ&D@{K>LRjHKjQ2Qp$P$ZJ)8WAx>*u(~_nk|k^PF%d3_usCt0!q4tjo-!3_dr=jH=Hhy4KU@TUX(R#$CZ4Y59BsT-jxP!2*150V;@e7(cKS)#O444NyrYoH;!F`>>9-FY6^%)H>2X<1<uMut)@IR!g1h^Zqu2%Q@wyq@<)FUA&2CGT~3@Po*E63rPW#0bv0uCe5V!aDYVG5WsM}w<2f%>i*#>AO9`(xai0L1DFC@T09UurnC1k^=Fp7*{Hn9UhllWmHYNLu{FMF5F8gyh!cqHddHGAd*5G(oBMd4>$q_P<Dq&d`?CJE>~xd!x7Ydf8M|iQxT(i@F})gA5h5@dNdU=XL}%l3GNQV<*9;l!_Gf$k*!u6z->Q$l_}MY<Yddo)`{rjlCX+6-=%x3!+Pv6$bDsM0#AAHQcvX?DOk)1B!3U?~@&TeFrGzARfALu}&O2Pp?Q2$L>~0^Kk1f}A$Mf^V%-nzH<!j$tyiI0TLqQB11TYD3Iv|^lFK;Fy?!Ef@e<S*zyJF(5?kcY4#6Q-rp3Ro-tM<Qk=PRz{PG45Wj@i@OEEqDFR$Npin}$)LtX_@m#WGR6nVx`<a%KGaP?)<yN!}XF8qFw?&lLF>a_*-hGmqnMB4<7>W1Gv2PdBB1zn3`=Gm&?*OPFjjMBdLlclMu%kGPw@7sfc^a2x=l@@UluYGuS>t=3QhPKXSrBe9TDps0Pk46v7rMM837u~1rNP#u>{;KG8DnHm&DvOx7=u>|S5UTA3SQpvhPpY}30ys*H*=}OE@4eGv89D9p>QE}mHnb%tgQU_^WP|J7OQ37S9vZ01`RRtb8KsX$b&4>`0lLk&2sHAng_N$O*=!DZIY6Ap@6j}_0)=d$h@Hn1kURWq)>Jp>1l|CX8j>AN?CJHT4<w4;ZtpFe+6lx=q)Yi$iUw7!Rx)^5SO5NzL{gjr7Zw7~TA}W`AQROko@Bs@FJRBUk!Lc6?rN9Wxk|wP|s$fM68<V1zXYOhrNfhGDHr$CtN~Ne02~S#7NsdNJR49x#<%P$^3dXde-Qguwrj_CYXhe;CJOh}Nti}g$0FNhy2jl@jLnQ!D^IS9%Ar!8NFl#yRdQ=}27a<I_1h7iu(j4#*ny86{NB|)LKSRrjh<AgVQMA`J-*@7}%)2HFG#rx#ADeQ*QV~MF9wrz;Nh$f<-7rE4(6hUh!iDW@Zf6H3C`7*|;O+|^xQNOxyr8I5ikv4(Oj4!p%j|8D!iN$ljRA?s10bA@1th0J3*Xhn>3HzSbRCb5Br*}PceWt0@W8~%NVDUY7755*R|^&**fpaH&WGx*U$7mhd{Ua_V+k2t{FQrkE!LVaCq^(#6AcrH2P~uzP)3)j?X3*iYbT~}>-wMb9io1JqjGk$#cTX@WX-sb$*Y;kseX)eySdkdhkYg^{`>DT&1c$ode@1Mo5`~8I5nq!Ztq)EWDGAGS3Mtdvl;rDzB%`udHH+y(1GU?(ux*hv%&FbjHAZh70!FcT2ONFk`M9sucQS<-gk1cWliVy&F95^U%aW#oUQ)HMfLohdnd!!R#i;Q5+&=e8I!SW@9i|<S)Sd=`N$rhagqd*x}q>TO{zX{VOVOqa*BCU*Plx|K~c`GX*Ma%>U(97GgFu1BEv;Zvfh+2$pAHLAxW`VQmhq>%3{Ve2gB@XF4J0WtW2v?PC8iee5PrVVVW)<CMG08q=m66(Gn4%FcA@H@pP&PLUeRYoso(G(|J^GbSorr^N_e;a3p9{=EI^u8J!FbXBB8=LaLB;%fmp0ak=1lswN>-g{HPfC!X~{qgdm)%Fxg%;{?OWTw5ob2Z$!4wUiXk!q%#jC1Ge(-o2u27TAPb@>;})R~c3<tz2p-RObR)^MsVF7Hv_HDoRQ|qgTerR&T`4)#d>1!|I}!cNJDy@nJG2&7_%V>s5!0mccTapi-JE7O7&nSS;;i@_+*3G!TUt87UuawL+{AaUrX`+9VJ%5ut0u-Tc=IYK_*2&eUs~Fe^j?!emC%G)>b40)k_jR<seFCHjy=qL7hhQ#UUqWNvCaMYECN4n#yHA4g1X8is7m_zA{4<BH+N<QTD8EsTPYS|tk3!sM`8o6cp4NW(|7H6D-5sARYKu_6)x00IF)0>e-M7#a>qsPcF$jj|v}1^EG_g31+(&m`0+9Zy0yV;qr&0R##F2*8M703-lZ;5W1++SE5-!b-12EZfnxE9p5Wc4Y=DN3dQBXu}P8MV(q67Zyx~gsU0S=TheXYRxr%N`&tmnRBT`=uKF^w`;FL5x2&L6pv#1OeWu}5{43tKyHqxlXlfJhtH2%jAQ#qyOIDiXQ%le7io~P+(uM*;c9T3$V2`^|9-s`Wx4bmBDPEojD(_HcT5g|ZBb_Sq`#JxzsXqFEoZ{7nqCkDMa7OOP!I(*^am3zD=C^Cp9sgYV2nGsn~wkU(vb02aFxfPB(3yVqo}=?$zu=!779>zcRUA+vrs68AvYXrv04*gRBw<SfdX!Xx$t(?i*#-432_=vzi+KBwVFjued&;h6i|4g5uT1WMfoEY-PRbYTGyfpf@)cjX`N;XA;*O!N0s(C5`1(O{}6;sZ+8<|(2s$AS1%;rh$Ys$;izNUm(}ZlYoA}6x`dH>JaFhj1av~6GN9YRdthGlCHDXwGT+VTMG6pwFBTGlScE=8$K0gEVXMNAkzO3Zk-6_Wy1yGW2EdD`k0}FAZ8+WR)p&Z%1@}`$3YQ+==LAL?T$7VzcjCh_(YwirLPLPLeLxBzfcYxS0pOe^l44e*c;HyimBnlpDG>jG$cj>d1RQd<G#d{%v6q!K5u+|dw;j-^@5BJ*GiYR4a2krQ=SP$Xj+d)V8^|Y2&MQO841ES=i%p8?P?|AmI3INSl}}{iXbUWt#78yXIN*3!F(m>!$J4`$8dCNgY=uWnc<`Sap5LAA(18`U7JD<RN(2X>h)=2WT3v>1h4Z$)+NL##myE;eb#P5*a&^`4m)4!-C5Y+GHpEynwc>^}Ok#C_odLKp>wcP7(#ZKOAHj-fkjNn_as`T^5U}jd$ew2|)^nw2W8A9)_p%nEmuI)-jCw;rwZ_f6Z|d;v7pamNJM+czEfL2-`AR|0A`3X2%Y~aaa<(dw2b%+~QbD9);grJlwO38yVt&*E?VQU!PD42QyoN1sY~PY7E+_<a+h_%Ke=B92i8^1*`zHGz_9AU`W=f$*?va{yyQ?8gpG<E1%Owf3PU?I|Lp9D^Ys75Nw*LW-Z@3(4suDgK&QgkYQ6FNVaDT%fV3{FuyNtUn5u>uB_K>mBlr$+IR!n!jOv?JHXaFu^JXa2ryxHpmRoN4wZb={T(g@G)%|`Ebdp4%;U*wqlXUQk{4&@ZZ;b167RA0OKsoBu}q`q%~kwzb3u1@bP7)uFNXOmCTNimMTYNPU-Swd4}-h(|c{3o2ex@Z%`9kji%rS%oCRY^`Ee76Vu0cX?bnpPCOA5ng`3Vh;j<jh4i>j*~iP?Xl!I>hr8<`Fx<_Q)11wnobEFof47cJPB0qh}a>PFX9_s?GQD+<@u^V&I%f;<vfvJ$RfNY>7f+qsg9aNCQ~cp(FPn)NwjRIWXBY0w`Vq;ja4m&gg~1ZMI`^xj5XpUgR|Va9DVf<3Vl?aKvjbsR_?k6`6~kP4P%U?0hv(2uP>3FcBDdp=x131l6^wyW7l2<iJ#c0#czbE!gO&D3JePb6ki4SoQ`z2?yE`CSP+5{;v)OHtt*u67>2t+#j;vpJN)oMbm1vsC<9W0=oOmv5lDEXEs|eRY|6rEghZi8+Se&kPJf5B&~NkSqUOwd4wB`dXH%@fOw!aR?2P&Z(ZjHH6vGhnU~E27PkftcRDrm=-$j&ecDw=#q-Fy(7g5_^ag*ZDu(oLI4+=(q{MBJY77ROKMDX-(E)WQ=!dd~hi6y_!G+iHd3)WE!+l3v1AAvFjOQFXEXadc&T<qPXxMRJ73APzk}98<6QQlAjbZB21w7l$BqkX8pc@*E5IfoEPu#03KyWe2f_9ZDblwXZBU%D-CDg|9%f^`}rZR69Dxq@-qgqC0s1Y<$c+(NgkLQN}(bFzs1dr}Z`BfOqJ@bnTY{QM$cYExRX-W48JJTJ#*H6=R4*n7Mo5(E7yR}6Ori=wK8i9lc_jN|)n3bKs&Gitp^@WH?8*2xqUgxuM`^z<#sg0CQ*Wh~e|Mr99T0<xbk7C}DPz=`X!t*KNaTx4f^nEq|8?neO#@e@J%e-H*twpc1>{btI`IwgtX^3mI_BK)#c-nIgoi~Wx<9UQlp*6_ew8y~8Cksx{ue?&SxIYf||6%X`aaDT(fP@;Z8UDRFer7aal)^raNcymcj|X@>M419s^UiUbBIo(cB#>A8r6x|_iL8u5%4|KaA*bw9Lj~F<x-HQ)oe9O`W)8?11&GHuw5YP9L0MiPO6jpx-wFnz{ca5K4^`co>s&;^@obGO)hz+qSx~AU2sBvlfW$IQ^DJAJ#q)~rcj<BiseMSQI-&=3bfk+~#ww_;t)7orQP6vXcJ|gSmGL&WjrO4-lvhl&Bp?_pQl3*D@7E3U{vzEUV7*Mx;nIt^L33g*DysF_KtxrXmvVPvW)fQ&c(D5Ad*mAcCjcuqw~o}?->#*G3npf(kKsq_j+8<07PRh3Y$(OKd^*oqt3XK|hw|cTd<rbmf-;3|{#$aJ(qP;WA+$VC?3UMt6KC9;lBT0H`l9I;6WT8gPPg^H8A_2g5<K)$d<xyG9bgia_de4zBIXrMfc^t1kUCAbj^IysibL`|QB(&YM2)&?&nlEZcSMeEKC|mvUY6IjpypbUPujba!&-T@pB2_8APJ6&3W9YvtNeRbf<``h=9_HNoFv4xTC!r-ji16UVEM#HS4yx<l?a-uvCGweQ=bwt)=h_kfg%KL<Q0qrKetWu|EsT-=+z4>rKT}K#G6x;`F~@1K<y|PCBHH<VJ?teqYml@=o94%EzE=+j16eK=6KhCLoj!-c;Pj2fqF++euNZdN3+a-xG=07KP~Pn0%HTC=}fTQ+8n|OonSsgE(EF&ay&s|kg@p|g})pJi3M%CWyUNh*Wpsn@io}YJmzQyPj6Og?s(6=R+nLQE{C_JA7QewE}ZyVx&VOzB0_r;JIYXCzO~~<Ptjlz{DL9^moh_Ggk>CHrxh}N;AN)#$lrBZzU%$nOCcm~{LTbQr)i0EPMI}9Qp?fyEU{!i#}yP~p)z+W0Mk2=3SkNiQ~}ZyYmR~tzPD2Lj}dPr@bLZ-(=>v)<x>~io@qZ}o>~|EONs@{P%tF|y1yr1u80e9-m;kVnnmAwYWw)9GmpoR^R2cd2X7!Sq?vgDttJl{qA|j*lrYgtZ&hPG%LcMPvG*o%kwjqGBz~+c8`@va4Zf>pWIvcO)SpYR|IQW5&$j5hbK}GzS${-|EA;naSk_fa4w6xFvWXPLOKwr!{*sMHz|xIztmmY@*GZt9J3J>~++tihuwtW`3*^U7IY7w9e6tKv__0SnDL%uf4^^PXyS0JVyR7y^Ba0*W;LM2O10yP|;#Fc^fYKOdLP=c89A^UHT-V=(70ALb=J2m7jlm0taC}=ZBp|rJfAD$ocU&`~ZrG6UuI&fP1Z)ZdDWfEZ=plQ5GLzZ3s3a^o5-2<fG!^67K|X%Ai7`!!@B)OcW3hWHln@UsvOml>%Azd~zv;G^pKwdtYkkQw|F|xhI*X8+a8XK#%YsIVPvW-I=ekA<v<nKzW`oV3d&W{FQgCy^wovtOdwa-^ID$^$D-+u;(2I#i{M`Rp%u^MmQ5fb5Mpar;+Eu9k35C#**|CbOz57i=zWjFcJ@I}i4Wpl0MyP>Wc-Tx-G3bTc#HXvM%{Sk4FX+mu_sI%f1xk4xXw#v>Y3$0FgMq56(2FkjNV)+owQNe#$$md@BxJOryOp1VuLkGpCj;Rete-`jq46{bjR7yw_(JqoNegRIf^g1<C#a$Ysg;)J0bV`=AbpXn9R+6G?$tmIl-w8zz!`*!DSOPQ2;isCAKf~OgEYAHLEmMLj$%rXC$*1{xRIpo9^PbuHRXc!2UXpr!gCBGD+l74Ap`*Gq$J#4(Sm!DFD<|o!w+Cb4iH@5Q$p)rXdz+LmeJOSd1LY(Z%1dp3&54Y4bV1K(V&|^IhL^KkjE0=`=%a9$XP;AJDo(o3jn2u#`-kK69!x>vi9zW`ie$65JB#3Oh1ZBSYW}PW#@VRN{pz#6hv35%w4KEN`;${_AHNqs^PP)!*=sLaAyCEvng^#J43VqKZAy~HHSFt4I>H0NI_x2`UK+3?9+B84^l3&<7u<8*s8ZVK`=frq;;!zu@+B2N{^06-?`Sd6iX2bbfyFdab6P>$|5sSUbS*5_)+5f8M^Wi$e5fqP)L_w6KoqfcC<DBsi1%P^#uR8eCcR(_5)ngvZ8+VGHAmg$nYEotqzoHn$rA8o7PZsYz8*;3}R+a;`qz2Q9X!W;kLjy+Na&|YtRjh3(-&Bm0o&SyK?{+#Ms(;=0QbTU$DpCpB>hqRxXIWW_2Uvq%{C4)(K&0yt>`gM{?#~%A{V1%;w`uz;{w;l0FiYw0ZJ*)5{pc3zx7Ihe>on_Z4tBVioN6<H^(U4HD90z~7JW0$lr1aYp`Fy|tGUWLFSi5TQo>a%}<pftrKT#c1geRro9;D@bGvoTltUaa4)C3Ozj}os=7WtN9k}vjuDdX4Utg{6VRRx623?Rp4lq_sS2nkRb9B7pX|C9jE!c@=$W|AVj^QT`ieG|1ks5CqEplQ`@XxK~n(}au6QuW>-n9BeOJ|YP9T!Z}wRb;C{g2G-+yAMcFI#=(2LtujfDp$`{wyWl9JlU2S596*krSSK%rzY$aZd&8(u*v5Skq(c<%%-hX_oQTStMteRt}3D!OcKI_)qz+3`LpDRnCf%?t!B53M0>eMGZc?H56G+fBpa)OM+IHG$}SYMg*4#C^gF*U8xgn@+06Jaye!lq-i)P>zeL_PsEab}Qad6{H;#`0QGU7?F5QK{Jiw%<=Jk@u)*vFU~;5MN)!@7+r1mmG}gCzZ=WxI+hsO+3ACO#1)h`x5St1HuN7Dz9|j>QUBzC_ojRdLd-MIu{dQ3I>?NYX|k`L4r)0k}XBLPb5?McI{IaKNh^(7qC;4iH59nfcgNRI=+M}2wl>ZqO?>ld{HRuuCmdQwSG+HeRGwK4OJA{r2;==_zRvm^ng&#D1$>y;p42U{=UbsRFigh1-}S{J}liQwEp1Nwfs{Dcp3k@*2Zg~NScJIvR>4M_b>PpGh#P@(FiX1P`<QMCHsC9dN3voTuz24jt{X8f}7}*Mm`(NXym_624O|k(;kI#P#9CsxP~nOmAi{eDyYGnV$qE0xy(ull30e=Gts(+1x^zcbe%!8S{u&bi&-OtzxCtO43cdsBdGF%l}-ktc-nDdo-&Ucw6w%%3{D8WD;qe%)4M+X2D>GHU<vtUZQf|zg7C;vy)#;vHuPJx!Ecg7OsCg9nI)T;Fe&krPaC0(&UxGWpaB$US_di4qKt^d3M0l+3%aUP?{gd0{4J-wte;Au=TzGAkvvp8<B^TcXduHtEHOxFv7ZxxAuUh6i<n`ATL$KuiKw%!`ai5sC`-zG{bPC`YzraR9@Y(+My5xrndFKGL4Na|dd*PQcy;D@#uI}PcqB-lf)Z3JV`JdkbMnX5x@aSy%D!L1#c?g7%OpvlT}t=6LRgSthG5<~nmIG(*;#!yP(-I~_ZPnqs!*pnP;4AS{m1~Ut~l*bdyneMDlqd^=46URhbMHyzf_b0#9rqHT~Z%G#Vrqj;J1W&ASC}h-=4IQ*v!R?+C0pQIrW;+#H-5=(|3zY0Dk@zBv|CH9m6m&l=8n*p4<8Z9Yrege!=nJm;(Y|X%Z-nm^+s^x5JW1DIjbN1OcaPgwcSg3#VqJzot!g^M++fL|4JyByWt8JR281vL%=)6Mv-RoC1ZSwZRoi|LaWx8_aqYvgrA8M2+}zu~F7?!=^NwFv+WfWyqZaU8T19!0NG|(2gXrOYANHJum{Ceu9f1wRv<O7}x8dejh_+=0fNr+or1K1SG&0iOodstrqYi?^v5Vtm+pXfR3FNumMLPb4gBTp3W#RO2plB;ha*UBBND%p5Hqybe=4ZYq4!hS(mQSW3M2Z>r~sP?$^o$LEt+F1U{cC<oz$G8@6X@23Kqe;qF`5U}t>zKkhWw!fGScsQ33W(*8GGxK^b-3g8yBLPQHQVGAczvm6d=e4wgeV_@f!nw*5I1hA;#$x)LhG(B$eK`U5Y#6wx!mnR!Zh9?3fGGWH7zr2=<s4eEXLHvwxpp5%pOISu5CFwhUGz4Kq>0op>lO}glxhF<5<ziDrq5?z~?T=&cC9C5MNCtJ=iU|>{QH&w(A8}s=QL1d3&r`WdgVg=QD(Hqe8s3Ye8LG4sl6)=UfhIF-84XB!LFb$f<EN=EHRnKUDW-C87E}_4m0{XggDGk{K3o6ggYrwG7xFP^_$-}1zng!oyrBQb4_yxZFBAx7l@Yz*r!#qaFf!5%<Y-#@JX8RAi{lh~+(v7$W5*79<WjW?ubTvn-LIPyeWk%gh+NP{PKLpi^X=hPdF%@#PV6mnxyQ22Dgo~?tu?F>aBJ;-4f$NnGxte8C7KpT2tIL+XXS%p*22NXr|@K^iae_~uD2jE0k~Eq(T>Gw(8lCtk`B3hlLJSQv7AXa3K-)}md4pFV`)(~!)tvXsWlG)3w|JKk<h4klYhqD@o@j&hR#_k+aNV}*T0F;6<`*DsG1)s8&6IjEqf1ShJYWn9(u~=lt!8ZH|1WXJ>JKB8?PZax;B5z0<&M-p5YYozpfQZUVsnhZqSsu4=e>DxNqa4G?Chy)@mYTh{n}*G%y+_u$6fN$Z4Fb@h@XFZQ`K%?p~4)Ts}m9;2)#`s$X$HSGy{h@=6r;^3;$0_rts=W;#iPFT8;Jn^=1vul@DM0!cCjgAcz<6Nti)1u->Hl@*2^FyGDdL$?KA{u?GWF|3UkP283E>VGE?wqgm>f=SBNbuLVfC>LM@$4w#;#2C9KLktv-cNeE6^t&K4>D7r>hR%Y6B8UMM5JRKQLUaj(0k^(-(6L=#*U%vQF}vL3i#5$bLIOQn-Atl?eKrGyUFOdz8iWx1g&9&{zsacbGLz#&Z9uquG5BsFS84nVSK_&<SqMYTnp=SjR8J~yIplpP?N)+3%;jJKxg5^YVhEG>4Q<wHR<r`4fK~xqg?4ah&P@B|M99sM7ph%Xwl$Z6xrccmQl!jO2s42@>ZI)hbGO^m%&-=z+QO*uGQ2-}cmeumBe{i@)h9!M2F1Oi5+5z(P|i>5U(#hX+^B~MCm@1KL`2vsXg7utNmjy3aA9aY^iC`ttw8r5g4GzsK!YR?LB&ImFap@3u*xfRb+JJD6n{vUP)p%PD9brYj(Rbj-sLi@MIn_MV<E&8KTCEG)G-!Aa_5e?@m}X7{fHf0fF*1AzXE{q51Wenz@8bQTcZwJfEF<`M>>Dmzp~1pVurIso2B*mQR(!3-E0{-I5NXgKorhwnWXQ)Bg93Ic~ZwX7p+E?-N>|H8bALjNHq`MaH1sz{zzP}I?bDyT^5%c!S9E7%G$+1&OX6+wP(b<V8SYG(=ePhl^sy!NNa7!#+Jgpq@XBI-o&0=w(?<f%ct_1cO630G&!Ym3%}MeXNL491S}G#k3Mia$R<lV*30zx7^gtwNn3%a`T*IvRQbMm?r5|~U_edl$Ay@0q;cG`#n~(rE=wvzOO`FqP(yE_C6DKfl$-YyGB!2+<t)*{us!tKGlc><Z?$W;o>+xl7kN3sn<-mF5-tD!v=Y&^>l*SIe9|mieneCpMqZXZFZcV3Y9GR84v*h*64uNE<MA2vFFOgzDCfmT7Zv8nZ@N_9dIVsR<U84RYUI_!5u<m8>s@sd-1)~@wd^n<>8kWw``Sphb`ZcIwm1-wlvm*?$%Mf)UIe9|LD7s*op^=EEJFg`McptssU#48(@C5lB%&>X0=>uK@6p4w<KlAuSvo)cX)V;Z?`@2pTQ-|A>xQOnuG>sbg|&q3jlz!yHXLq714JPD=mGjbL#O3oL$&dzH>p6%%x=g+Ki6W*g3k#HOMB5Yc5y_OS`}yo3M73em~|<)<5UE*w~eGLzYkA^M|TiM%8&x?28|->V8Yhhd%=I5Lw1->{_V7QnhW58S=s@2(&w?g$N_x~A1WP@tkso@y!=tIK*@&l)W_V%<66Ld1Zbu59_UEob=ABs6_(-k<3YN-1{5sV6MfWH<NM=w`XSQA>%dVJS}=|PG#<GkRi0gi_Hl<2M5R~-08myzz}U{KR5m)$-%nZc>jmIv)=AoW%>T#q#Jm$74GsVcG^jbY0PcoPLv}a^Og$JubcIAV7Z9xYAbcPg##i?}pFP67DmMkfX_E^F$#I#YMh|luNCUq;iG5R$V(ol$IG|n9ZCUhu>En3=s`a_g;fdFoX+`dercdaxoWQovP6(rvR2j5LS5VTc*fuiuM4ui_A|}2cv?SY!%;K+SQnZOYfxZJM;hrZ1MaN%4_sRSj<ir7a5QQPvNF1R1Y~lnUt7(_=<xx2W5@W%cq8ZvDIwQsI3K>F_SRt05kb4sa@#yO(>Bm!3D*o*IvhX@Cye(|BN@dh%NYvPp_{RIp{T+0+-blu6Do~QIfqW-sgiP(ke*mA5d~zp!M3#@cD`X1rzp1zg5Z|TlAal9_JOkGIH;vh{%h4ujm8upOu8k-IEt&Gmg36`>v~AZIYm&IkUa+zzdT8;*h#v2>yJBT(6$A<5#3cLPJ$>#3wZ=QQ4DtEi*v8+pQ)m1oALz3ep)BvXd~V4CCz~xW9mTu#Ck6V%*X9;YG~#|>9)%9CktW+b2dc#CjQY~v)L)A~qOc;y%sp%v9JqQ1Lw&8!5`p`F`ozTd-M$O{sAeWNQyFqsC?4dNS@EKc(h}N7lp{kilXIes*l-Z54G6ycGC<zdr^cMz?$C)b$4o9j3M)oCrL50#<aMh}uiWnp-!=6apLqc|($h~md?WJke7PU7Fz3P1t$5Ys?c%oLIH>8Py84L*^>`|0mhZ3s4%k0!lHKzxhP5yALcq%D-g+5v{Rjo`NvAvPk*Ly<!2=2hTY>&K3EK9?$zfcmq2YqRDdk=wNh(Y{o-I3WkOgw5mNSfixeYyqn>Pc>F4}jm5aOjB;pNtTF-IvQiN-r}H{%K0Kne<wTr?x(i<~I&MfHS<>*7yTg5>X10^p|1K4aZ8=U^)l`ji|j-F*U><@tlNggqcf-$}Cm%YDAzWwqOr5MK;Yd8|QY|0F)E4^?M1TUI<u3_*!=nr4j;9P6RK$?IlPa>~C(msP4ehb(QC<VGB}jGI&UK<0f}+o1`Sdj-?M_f~(tbObAA&!F-P_KYZcw96~J8ZL(!VgYThdFzZSLa0=e^{PK-)x4Xnf|TkKbn`@{Ug&NpPsEQt8i)XzaVI%8I1Td(O6xz}Pu{9WNH>XPG0hte(Hl)-voYa)gABN_M(M%d-}hFwbJO(Y-~O2BAp1i8R0C8X{JR4z*#T;meUy<rVSw3!sin73nlvX?2*w}*RD72tv)-`|b(aST%`<@>o@UB@DKU52NeQUiPW+^+62xN5!!fxM&J&X^+MPq=`aK_RniN-r{hUtf;@Gga1fhoYXJDh8-^t_j#|{Yrhw11hgp7;tTZV+*w<|dpft@p5$&<dEe60L;_fF^IF!{O-<qiB~YMPv>v1W?^zzS)>c$qxtdp9%)=(tD?Y$Q=mY;WggKEjW)9GBsPN-D^|>?c2dMYG$JDY}EH?R!WX=;Mu;7;?wQC;yu^hqOEjl?u0>HPuWgg1v2K@b_BNG;B7L=pDoeR?%;sYtt0DvlC>9M8Fyfj<+EM;}ZkKsY*u933>BIbmoez{#-4LWAtNezkCS(m#Ye!CRcNL7BYyPXWRCbMDBG&OWSz?lNGS!W0IKMQtUVWEF~xfPW%}r&Z4LkXrU^(`eDq1+~<GlmIf=5rTPUz$shG@s*iWtkA=^oXi3s|+8(3k+v+)CK0>TAY#-S1QBTWb_*R`FfgZi{G-MG*5(a-lc(|=Kt*8P{Wa|;2OG^=GWP74A?)qm=17$sYy<+c_QgnyhqV;y`6Y%IdheA0^WIJ6qL{p4hVvI;>gxk(IMECK<v7Md;XF!uK&c<ZH&$Vl#hEq4uuB)Hi3Ty6{NnAj>`7stJr;PEO7_CKJPX9NRjcNe=Y)5dlh)~VL+llw|s2YEB8YpFdi6rAUHv&KlAQcL;FYJRXVUCfCkuac$GKZ-0lNp?^WLTwCMw9%G-kx71@#&}SMG^wZi|A(L<{3)b-X~XKS|DnIuDhbeLt#0A8B0`DsipEhWaKJqM4bgpKCKqNIJ<?A7CgsN<ELB65GQoAn`Kpd#R=yR!)vX7k6EqV#-O*YOS|N=K(BDWO!_+NGea=ACEVD^d-F{c#H{y!^L3juMHXYl_jGNf9bS;?YdU3gq{uu@%-rJu2q7}dVq>EF1YcETo)X74XV+VLtE^$acG<BZ2^tii*5jZwt^hNLms{tjtlmiEq-`QwA@xNmlN>J`nZuh1B$#)+O;oK!Y&WO+^y?AuDb%!a12xxpJg|mW4-Hp3u*awFhn_*-G<N&k5-07JZ-pXy;%=U93*1!w6kIb_+|+ND@K}+z@t?3`6fTz;?#pl=Z-stg&#3a!lYu(0VKm_bJ^XAgL=&1SXVA2keHsRzN@kI%Q2f+EZwYzkTa9<o^E*|m#8Ykm8ZNWur59;2k|oho_f0r~9(QWs=JgNoROx;7RJ+ff`g`L&RilK0vx34QBG#KX=#Z*bDh4l+#W`L-Yp5!G-1#w2Xc|CYvZtb68sg-pe4CfJ@!h4|ojJCc!MA+N^>?%Y_%(R&H-j;c*6Rrm`|Z0$mMGa$7rF0}!=_poTIsuYqA1RiywB~$?I~r_A?a^GR_Jt)^33?DqiEM&0M;h6IE=jE)j?IhqF+wy(r)i@UQ<M5wRWDJtKc=e7wn#<nFX#1wW?xOi&ZWF$%kNK&xYCLUO?-JU$6Whr)!kWOK50>a5F4ed5G8EyUdll%SL^p_@=hud3z>oAJjL62V_)9V7&piOF^z4T?H7A-y=}1b`6mE>t5y#Apos~=|ncUCO9%HUO6Q+$X0F5!1D=qK`lV(K-Pb26a08j8RTemx?qJCY@-wn7A*zd`7mM^e(JU`l3I`};HLRA&;6mL-XT8-c*D)*>E{wdTG?L!z$BkQDOP@TVo~6YsdLDsWTCIuLx$HJtem;U;)8)g4@Cb_h+1Hr8GGYbWR)P<VBC`NAo%oI1GueRbn8}{fJg1h^D&4@rBR@RSrw{tEGz}(;7_LP;v<7eQPcSzVl0Je(O@h%xaC-Eetb6-&ii|Uh^;O4L8(W@8AodC;~X9%FndNRMkSWOOc*JRoBwln1bM;n(L=o(^O@9cyG%h#d#EA2_h@pyJ})%kJFVK6TznRiNUY1~CC{dE-_~%Vp{42dEorhHJSAh@f%~l6=BWObCu;k`!p$QXE*HBW)rf+bJVjJUu1q9NAA&3W+wCS#kw4jX5zEb6ENFp2G(_xb;Dv6V8h<j3!>$UO=jroA@vEjf(ycS1YTGi;H?c-}At<#6)nbyOJ0d7TCG-&C#c1csDU~jI;3=RPLD<N643naOu2J^sG5~@@Rz?6kUlMtwk{I2B#tO>BjI~!n*4%KLE-D^Gb)3wHfnsY&hprdF`LW=373Yc1U;PRUpi$m`mAlN*x*6J0fTg}jg7H;}7XoY+rZ!znbBkeKhzBx09<8<0)Bz;_;%jY%PE$Z}-C@WIR}H?G4EZr#dn~+)G|Nvdkn$r2aDjRHVnNBu@#MjY1<|StdGL@!)+R0%m6yR;A3@fJgIA4ssFF2v?D#f2?RBWXxZpr7ct5U1MH6((zP~)FkRsS}8(o{qX!@||Rj7ou@eowV4nm$^*afecuVs%kSIIj#=POe3L<IbX1_?>9#4WBe@XwLwS}Tg))2~^}xzx49$-71$=TE>=fce*kvjOx*kp7a0s>JOoHaC|8&l9O7zsnzLClvuuX<at+I5J(22oPFUQ+BpVnhB){D+4}q7W3@{;fj$bM89gPr+5R#kK#Ok7>QE~gdUCa^(th!JH@2~KB3#*Gq|TLNLbhd{GM>@#A!UjHw>J%VIhrNmArj|_o*kjLT^eO`0L7QL0QTT9Z<)oprM+x)>6Pm9fcZm<DskK6>~TFK|_YrqkVbU$HnH#dVXYoCbK|V%yxLIou(&C@@WuXy~eiR@24=nX$Ok#{?7L9)hnK*he%N7ATkP<Mz{gJ|2q#t)P0);{eFAf8oZ2Hvmym#c=~!5B*GpONP+%%-vjNbluiN>#{|y_d`W|0twx8g3@Wyz1+P*@qB>^W`|2DPDWcY+6sL|xZS}3zG?p-L3KK(Rd&RVs-Lay&$+9NOVbbe88vOHCh<kE>=rlCQ1}7%r^LH>@7g$tq7h(cnbmC~LZ07+HlXrXn*V1!9k3IgHcQmJ?jhkdDg+dt@8RV8NXvwJ}3H97lewJVa@61lp4R!at`UhX+nul|=NoKxJoh5Idh^GGIZuvS|DFm^ZUdX}(!>eLWCm<D)E0qb`P4Lr6*fF4$CQq1YfR_&=cC2H^4y_z&xflrd#<ba-QKsw{Nc<^N+v)nr*xh_Eq-s*Wg+Qnq54-@~zoOju!L+1vb-KuE*hjxZi>v`i&aY9Zle(5ew1uJue5AE9fE<=hGmsGrEhKfkNK)3Ac%1u4EVZN3rBs*+x`DO6*d{r+eEkAAgj>s~1!^6@n*mN8YBnCImJe)3Q@zF~6)CtmFFjmRW%{Ng3anp`3JaaBI8zM6mutGnP$Yx3qxsKrj6o)Bp(1}96;r6Di8ARvA=o1S%pB!Q!POj5*6Cb3WyJM3D4*0ZTg44IE&fSo+n)hf=E3qS$Jf-GI>mPekLxfN4n3Q}d3nm>+{?KB<g!=M&G(tVsBvIqrtw);+U@+kGsbdH;i4(3D3AX1n{8~_GkuB)_&7@yst%FQnP(U}#Ej<*7I`xy)n={?&LC@6)@Zm<%&aE4j{U+OtKb^XIPQC1DL&SAtPB+agRBymXjXG`h&EIfu^P)n;ra!l6NteUVzt?6@0vX%SP!#;c6*!lLQH`1PyGC?O1GR?i_emQ>_4^CKx|M(N9I@iF*H2&qEWzsRCj68;8cA=9u@qcek4sCMjM28`k50l7OXhkXvI$!b^NpjOjH93>jW!6@QjGsEXw4&<E?m?SsPZ?lAj9Iz782F-wM^izI&UCm?~Cs<?`6f?hHi-N*Kt}%HA3Iy=jxI{@t)RyfW|*n*x*qr~=iJv3JJ?2ExjyQo)E1f!esurq#=(K@aFLdi6gMJ@4kz!IVE@Lc;cSVTuHWR#kq4jW3KM<?0bMMm&X;^=-d}oUwFTn^u-pRasAA3>11-jk1i*Z*fN=M0(`Sxj9bIynOJ~CZ)6Kd~Rp6AbZ)UM1WJq$<X;w@iX&*y?z`wl~WoevqNzCq7)s++~Amgnotr#yg!FfQU7`J<6eSM7)HI%f1H0LpUnGE9q$RL|6J*x`z<5sd{BSgs(+a*tMdAlx~*chX7yT4ciXgjoYY1uEm>LrZdLXDZAIzZNiD6Fj8>GATIr*RbXw(GZ{1c)rBhaq()wA|=#<)sHK$wavf3a~DBLX9I`1OMj5kL2UJjWkl%HrUUMIe9Xprt@irwDrLTOOrhD<E_JvT`-rPE!v#(FI_ycC<cMmfzX%B*#GdYb3lB$>iXVc={)jn6gu_-OY-dXMN~zoUggg9L?v$fmWO)J|X7IAxU$av$j8NL{QK<QGJwI|pI9Arm~%KwzW!LNvzY&E}r%yr;9KJD$!?Pr@JFO<gNpJ=@7xYCe!k<}_#r+T>I=NT;u?^np4c4y40@7z6^f2?EisAhvY>+phgqHqC#aN88T}!sh#TwEkp;!ZSZgrcUFTDt*<?I<Mw>Fqkg)b~fb2Od6OBo(RY`_>3qUe|1kRp6hz93qu18ZuUX?@P7aT`u(-1*SBoj$t&>NXJ@tDks^^ROLDX-4Ty({#)E}L)6UI0d_OQSg#tlGCWy4liC8k(g_Mg10WFQBqyakPPZ3&86vXK9CC??XR?;OB=QusW2!sf5tXvZD3CKjDUl0%2S3`jmrwLg+i;fUCw@4G}j!=XW(m0~g2}~{10n%j-4*%ZtE_CiL$aUc}<~SKA%Ub7~Cys<wc|mS$i2*mGGwRCaR4h2jvT0s3UKk~DnNAFA%z6J!^YyMxXu=#upTZ{h*u$a4*Uixrsf3v%!+ip@4pc>j`>3dJqV_DN4X@&T$_o7<1eKb1H_bBu02)d%Q4ihRtDA8qsop1zxxVo7WD02_k>#~TWZAR}b@A2L>+9oDH)9q+fa^S51Za=q$$hwwimR5kkSrH70UA6g8$UiiAkM=Jy-ZKnff$P}E-Wl2YQz0}K1|&Qay^zfQ3zHfesMQwsCKRMVSyDpD{0Z`l|^Z^p2*L`G){}c;svp&Esp|eQK&so9E;=WQk+qw@`Az@Sx}%hP>7H*kEi2IkF5&U%jDnj?*)anpwJsAw6{1^rFp6v%9|%D6Y0Cw-0oO$Jcram1UQ*Y2Y^wz*Fy@MzO_ATn^mRnp9^zCCQ}tm1kAfy*-*HdzzztrmNudO-cZPXiI<PdrFpz$&`0N2c{icg9C5_)K{j=74CBi~@YA%{(ae(9E(XGm&@V^c9Vx?B7}KT8g?+x#INz%7O{cu@TSngJ&uUI;(HJQxS4u49eCM;8?z~cNO4uE`<vKWUptvy@392F~UvzJfu6r@UN~@sc^G4O2{aI!y)+v@D#=>F#B>A+O!nbNqi3p!>A^lhdupq4TJu3cu_vtG+1g3mFN@vvh8RfL-?57k;L1R_>q3mFleweIA|Ep<~-AhVH30q}N-Dyjf@CnCo)siut4%;}hj`BT&A7DUsj#7H8E}?aYvcegqvtRX;7LD|!6(z)|CGo>|m{}Hkd^u4W7#tyUs%Q0Mg_G;s9>hjDb@fK^R92r(N<3Lc1k%1&{PgRb98Z`3nB%GRNu_EzPODOwshonB{+SnMV7suqR9&UR4GdQ&HNDIE9GIz|hfRqR@jX7hy2NDbUq(o)TAr4ztdIDA3Ab#FAYa{mWXjh1oK^jZIYBFn(qAc-wX!RZl0wGXQ+~BE+Q^hz7R6H7=p7F*ng_+iPgD}~vE0aHaazxu#Loy+R#i`1tGBe@Ct^gbno0?ZuCwEkE?ppp!+{x?xtYcQD;oy1PZBN(B2h$kJYY*Kr7Xjh<_l}?c?b%PT2CQ3)_;+g#XGU?<T0HPQ%e-PNwg|JOu~;J#|lwaYO8mz7C}0T85k8r8UL%KutN8n&57Z|)m)E8b3d))b2~V<BQ@sDhvN*4sZ#kD*o6x>(nK${zf30?BInWkAn#-}Awu(=&=LA}NM9S{(g9Qqpt9H5yUgyGooI%xhP#7#V4pkUbXcljsF2QRX~OeDq9FZgz84#HA|07Hi0kPNiw(@7u@U587#IkJhKdOv?x@*fVg8VVnpuWKqpA^!untEkgmpS}sKa+&28MMoCN5~x6C6$y+BE2LMWBh$yCIR~HV?_2I9K)le<=F$!%n>r$5^dM<D~pTAe3~}<#MS_Y3~fwpA^aO&^)}uQ<<v*Q!2X-bdfR+n+}kGrb=BG%21RGX{Zc!J<&y~Fg^4N7xO57q6!#(cg>R8T-l+&LwkpMLm(gLhaO}JC4{Jdj8Nu=LLER8K3j8=WTqy{&|IlhKp6^@p(`Xjy#pi@6<zZ2K$B>qLlX^}xRNN8dGLVJ5k#TBqDy6BeK-<+^QR>!1cCzs-H9Ww=+ND(Qub!6AH}Yn`CZb-%8!(lQhmWs8%-GLNRQ;r-T_o5x**ZiT!|*a1hd1rfx$2c1Y%IEq@0ePRmwS~tgO4Ns%S;&_N_=`we+KFxW@bRua#PFqs#g}?a!|~`m8a=N~?~4YOO`(du1z2Wmjw2O6$kUR?%{3SX8639$UFr@hwWNq}H0$@}HJk7L6aNwPv-^Evq9MvU;_(vKUH4TaXuyD8Q8n_`()UXYf>#k%+EV{5MfnS`e{zXRc%Uc=DTg)DQoLz>CzFC1#`kW$Ie9z~OLsnl6L{r57iyMHiie?bMo&D|K7w4DPGrqe&f)CNy1^c1;#~bgSuF`+nhuu;tnw&9m}Dz)Wve2p>3}%V7>@#Ir+gcDX+HC6nj5w_*Wa63x`36X9?;ZDf6D9_(=;2ZKGVe2o){NL^uR7>3=xY;blVafe|%x+d3*P47|TxF4ihCG-&EXmS@AE2a^6&mB!X&WlI4g^kUJHB@v<tl_~L#M()PW4$!!nK)c3l>XH^ja?RW8pAN6oP=;-7@aHeMQ7Vguy--ucwAgqShRaRc(jM<fC!-sn=n{)$Q3D<d9%^jgfX!B7_@LfEEtAi*a(AbGF~@noclPBr%QW?#*^dEMRGqIuWT~j>*!{f?#5OSFrk7)1_CTlTsWXJP%Kd;VX1jO&t|UZKXYSIh&D&bm6}n}WKihBvZ$I?-{>i^es|4jm)m+4RUyg@^0a)*U&>iA?bSup#z{R9K_OwnYYq-d(kMwKDXq8qgs!e3IvTzCLuxbGTKiZ&T5Hr+>g3Q`qo}AKrMwa(EFvmUO!WJ`kN_>yogk$7&F|e{3(;al#mPzc(7s6DittvCGzg~K_6p735=1)WEw=DU1m3UX=6)_tE@F~0JbenFP_!Fzfr7IPW0*tlhNuZ5M1?FY_(hp(xWGh<fE;vCK?fLMP|;aqq}`|_n8_&`00;m;1G6vy92^oz<nd@Y7)!D!4~0K;;s}$<Pes&7As$N+5ye7~Frx@F0s}xG7yu9eRRMh78qN_IjZuFUF>Tvkh~>1H_d;T2Bt8c$H87<E;nlBhWgPa+GO~CKQ1Q2BwSJWjZzig9&@I@Pr5mn(WB;0CQw}dL&ZOI*{@HW8yDreO%NgOMX#sT!v<28~S#OcbPzXYaAi_TVqRJV9(c|Go&`%B(<nQ3;EJI9P5pvp~&Tc{M7FaGp=M&l&G!A5*o2HIH&2e6?j231K@QDO)`=eOC(R&4Qa73r+u@af%WA*8XU;nDR-5l&n{>x@ckjq4Sbe18&U1;9G>uZ!tu94M&SQ2sT8kv9)mOwbszE@Ahd83NSowSf621)WjxB{Hq9?(3@gB5w$O=VNy4|&ldS_9!E$p#dc#aV+#zff7IW)M_j5e~tT`DiKdQ-TWO&Daea>x!}pcX(A`D=2Bzh>=(A@tfa@rVTwosMB^*oin)ezfn<{t!VxH8;5~xmL4tBdiyNY-@=az$d>PVm`c=`K;QPLD%+Ku;qbz|FoX6*0Z?&x+2&yzz1PVr4@CGOQxYtbxIDXBErSjal2=J%^e3_L7{ok>cojgMo>4*}-!2fqLiJt<qW9vg*eLMVBwh_LfbGOQQKC1m3Q}_ZwFZqw0IAY{v+tEjJ@;Uyapfg6?iVf4H`l6T>n0{1sXyojT2zS@CF@9tYE;oaRVvKv5AjABkQ|eVCVm(IUOn5ljFks3<u{92C>R622wv-p01J2Xqa{N1IXB&Dz${uRF^ev3M>nFVvgQOUBnA&~3$GL=DA5SvU&6b&u9>H1SfF!KqEgf1wHb?wN|{TZR<D8RL94bj&^hYawSXw932;Hp!C1$%%WFqIGAs(ZKxZ!?e!Xwi00NNc;-mTZa-AWwuMyJlrKU&<IfJPdysS?;i)s1blFDsI6jdF}>1I5cmaD<X_~tl|N)44V0Rqxme0Tmt&i8g{!}%iFn<)w>g#@`l9$3w6bUrD-i)A~^sQ|yX320(jNqp3qPtEq1LG<MV`6j|#Oq1<SVzzs9%J!@!mGL$03h<!?CW5CLXB{Tn+Q?*E+GtAyfAs@42;N{(b+n;qVyV+sl#r_c*9m5=q#XJb_L#0BViT}|nzyN;rS3mX<`*?Q2t?)Y)F_7fbWraT!m1T~67D5)ch@}SZXgF%cim>5=th>p0n#<y<-SqS4)+0Uqf%&cp>P6tlKMejqHpwLwMxdTfAT_JOc}K(bSPOjfwYaD04RRJ*fzDVHA$2~9QnN&3DNwZd@9&NKp|Vep`HGxSWIc&6qK}X4Jpze*dtNniMWeY-n+3!K?(QhPQ0Sc-Z3acJl-OY!vS;G!QU>ZNhXYG!kQI$IjYi|f+h1@3>>&Pr4iq%Wb$qfIOY-MZ~ahGH>9tc#?Of?ojzaP4a9PfCjQjU6sryXQnVJ)psv0pmAqX<ts4Z|?45Htz=mu4zf7x&YvTarLh9n}{PPrC8$d8P%!*wYHp?65H-p9jz@sB-=4wjN?OFmS9e!m;cPKS?&V51d5SZo?rsHGpA2~WS7tm7NylH4iT4_0^FZpB2FHp_1;Pagd-BvuTT$F+??W)$j&I*P(3tnQbux!P~19xwvi>d0KWk@8a*A~N8?;+2LFPkN}IBC<4k=QlajZsY@>$?++oa`G*{C_E5PaORD-a9^!7LU|`o-Mz%sI@h%obCvy;-SuHtht-zg^AdG+N3AV<Qwrkxk}x9<9~hYrnS2XF*1#j@SKOAW7hua3bnw$kPhZGI|yEfsvI^KHU3jy%nLxmvmmQS8{qYnPa|pyzLOepeVw5~M1Z$!WI^pR+&r+R_xhlMqY=HzsjCkMUR92MC2Ug}YyN8prAY3rQ*##HHaTItFxIv2|5A#geoLmft@&1@d7MO)N85(S`%SUl;j!Xu!FA9p(1JSx#p1mbwI7Uroh64oKf)t-<`a|RAS)-!d!$m*mAF7%Orrkt_wF<@#SaVI<H;A-FZiI=>F+#!bGws#K)(t+ZIgclm*`bjV@06>rTSi@F>ub405m)-z|4ss%1r!%i=xTgp=Gagi1F3@X+0j*|Cg#QOh?s@<n>Co{?Co0M^RT*015tY`_xnwXL}my<0%iyqY^Ta4-2|+S8c0Ht-<|Gv&|bBm+sT+;xn&yXlVbrw3=iKy!DS52Acy^2NMuIgjfxm#jsom#|-2Y-WPKX-+OX;7RQ`Fyn%^+D$G}ska~~?F{ji_i1Gmb<0wGES?SYE)=<~9ZyknFlB?-pl9e7IpBU38@5Q?u#T^Nlu6DH2sNX3PL4ei<&Xl|zEUBt;pvE=02>~Lk1;)=}%*`noBN8J=qd1DWJ$4+!*1WfN(K&Fx#3Fyv|KTtpCn)=#b}2G(Wp~k7x)`6tNic$NDWI*V(=U#F3awrya=4BQyv<L$#~7dkCpd;6D{9GFGAfWri3MbGINZENI*+3y#(9sP47t4*7pfpeReKN?nLUAJC!AR?O#loEKa-Wb=oH6~CxWm`cR%g5uGjB3obxjfXzdt<(W?8kYDX^7uSxd#T}=rhYqv9@E{&RJ?JRJYvy`$6Zn$O0TLESN=?X`JOJDc%;4bhjs?ti{b&vqB{fg+!O0Xz$Dc&E!Ga(sS8)%0<#4#7MVCbNEuJdjTN1&lXn=ImH-Gl}YEQdUQZaXnf_@O&*mAh^4E6Y&$qnzT*fb*mD!tp57$W2<oo0LCA0w8(t5?Mr_h~EK5AQAmau{;UL6Vte8dk6)#IxqHZ02qy|liGqb#Qkb@G(MP8$3{B}egCDpNxn;<<@<ebGTM*%u7#fB+EpaQxO+aL_>iJux!k%k(aG+du&0}!$xlwlit-ID+Hj*Ih&qNOKor{6{$Hj2dnt?gRd;QFD0tb#`o&1czB`;r(XFvhQ1T${#0e~^UU|ES<_r-6iI@4_p!lSlHa?av56Y6&9!VgLpRVHO@ZkjU=^lJ1=>bK`+Y0h5p2aZ1Q{gINnqnNR4*#6$g{>MEl+tjQ<c;c?Qu>fMzFqtZpl*2#M~o@lT}zd7iRtwlM*#7oR?Df=Bi1bz_{(D=^2>|NQwr@%6^Js4SYNCGkOomQOS~0v;WlA*bK*@p`}Hz{TU0iO>BX^HfIP!Lqem@UMry=VN*lIVs#7&kn%WOcuWD$XgFFBSasqGN!GuRGZy%vSFj8CD_tr+%$sOO|bArvNdv%K9EzEpTxO;rEPQBU6KRYEQ<{rObglM^*FI}ORJ4X_xYUc8@{Yi)K>wp9$DEb?xm%M+Fq*<Y?<e-(&8!^5S^dXQCh|Mtdt@sKekuJd8d#ewk$d=ep&taE5h{jdj3KwbZ;12o?HSlc~M!BW+D<5(oXei@8Io)<lZZWfVV3rzW;xf9&SI}FEeP0K?h5J(;+?KE)ul{L9g83+<ZIq{q<8c3BJrs))pjjglkC3J^5W7Np-T_gdZ3l7^J<mj=RD<fDnM9+il?)vY9~nReS%F8m-_vp)qD&Y~-jelqRJZBIfZqW1Eyy-*sRJZ%xeVy0L$?5xxFLjf+otV?x6$Z#(}P%DZ&3I=XIp?bfpSL+)s~Els~qQcS}K@z!SOQm*r)&*DK8O7UrYY%6)ir9_5R%<s_rAVZHWk7T|+`Do->tDfgVdhnqNh-x?t$C!4W0^fYoZ;O<1h)*kFw)W0@hH<lRPL;+*G?D-{w!q1Ytll0PC~S0yx;^PIEIGtpHHg7+Gr)tdAjlv#a}A5f52!rIs!@sVG?&We92?y<wIo8K-aUP!gIQdy2qcJWZ%A6GR6ZF6WeiQF+R^LL(*uQQCN^NU^0CGP{4`|msue(-Q0eNkVZU<p4@uMfl#a+;bQv_q1tDFYAc5Nqg7<dm3_e%_Io(AsK7B0|rYjDK(MhY96X-Um!?C3Baj7kdfn6hl*T`mJm(nzt&rM5)UQk(=%kMkYoGl1L(8A9#x@)4$4_CK;)bUN9(uFpO!ie=Gw4Kde*cx1SKu7ss@IkAN6LWB#82Q;ZMfdt+V;kqtrUTfMCH0}7db)8l8@BF^I<U18VPKX8@|d=t|5u7Hd~*stC0Te`1>M_V8r*UvoV$n9Q(SI~f4;K~!Hj;Zrw?<L`%n-P&$<^}}|O<*<j-O(Z9H2F(vV~cF1V(|=?;*_la7JoveQ9+5oy<g=_!{Fi?+f_jhe$R}=E%=|~)L1!FYZ|CpjU((Rk87{fsTVcR`=OwQQ1P5(hu%U+ApNpBP8Q`A63ssUi>ToBGljHRdcQIDARl`Y4OUBTeht68-v&C-t8Wt>qNY~WRC#DionxFO&9~q@%>g#6_lOW)^~fvkgoD!>Qr9lG(4zAYM(xw+oD`ZZCY!*{WUk(}AiGcpa)z06DuKOyq4wsv{Lae|5J0%liT7zytxY+r(u9anD<FysJ5E<QO+uk@S(?>Kv!TQSx{Yt#52wX$+AvliUwTBf9CNt$;Mo&$u$!J-o~9j_Sg=?4)8&1LdB3L?5=uDZ9wX~|*!_By0;Yiq<2w`}R6--Se?hRP`1+L3Urx?=MhkzbG0`+m6+*yy8UQg$aMch3nokCh|CNY0eS*_Jg21_*Q^<Z|C0A*wzLVs>SAlVBR&FF6doTlM2qiI5T)xT9VgjSZ?V(^+e=oqw7KR-~6du-}guU5+4B;)++T+d3fj+p-Y<jT=Vi0D63fr}Y`fF^P>c^TXKT@uSC4!?PA*R=P_m*SkpQh?a3iGc-+oUG=S4IeDlN<*!oeiK1$F3^5i?s1t_;ul0p-?UrgYbF<fRv3-{OKLoLJUz<N~g?QXJ+uqK(&tE-_$(NTb^Iz>+qR62jOF060GQ>+x^xI@D)uu!N^?bF4`Lg)ox)FUGqua#C0UwP*$wHqC;IqJGn2t$GAod^-r{KX+6LE#e{}@luffKDJ)AMx4B5##M1i*#1Gj@*+oVv4CGJzX!)$p2r6AqYg@2JU|$c81pnb$?!}NCCtfC-l<!DM$_IgnP^`l!zZBaW*s7Gy1;Y6TCoZ;+bA@v0&vrAm!M{o}?2K$!ZRV%?TOjq)wxMu}cqtms)aD9AY2@*0ych;dV3|Q>I#_utYLTrXcfmsr|Bh}#Rtk5IGeu|Cq}4stf+*L`k_$LMTIk3Pp-;FB4`-TiQR03$KxLWj^KsrP6rnl$cw)iUgh`8F_1?mk@z~nx<*)}+*40#trl2IX$y!uc>2L>=?+cs@?4FZ1zCQac63;)}IuuDk^n!Gt^q%!GC(C7ExAtB5WyAY5!e$~m!v=*%64&;2LW9q1iB;mMjii=Ld$JH4r;ZL~ZUPYTnWls=<{7CWH$?NQj3>LYB}}HnF5q~^g(g(;B<$<8fTGUE%)q%AayQmMxEoAZ9!!eiBTO)efVI;BT(GtMv57RNjb~)+1w_ZuN(`Z9=Lo6PBWZZ$^2kF$&U@}xXcEYU0Ag0NQ1-#;*Z|5{8BzS4w$9HFFd#wi8Wu9{jgMymFZP0knFH7ad>mJrV9|Ty1IPJo#QHIPgOXurN60@9$k!{oJ|LI)grL&LsuhF1FhYyF^Pd2E4DMN%+?~aAV_=41kzocH2v+JpSQv?XK`UIs^a~5|8HIz!dBQIi%9C2eVi4?m4O1Y9H&{eBh%~A4rN0w~=njt?y=?r*&(jj#{a=Wi>XFyU5*Z(t{aN?A^T1}{B<6n~hfr!AWs!&`ENv8ni^Bj|EfXLi54!=Kk4CW5hD-~Y0zh90ffjd4LhAj9=sz4sBYLh>2lvL)6Z1_8U>GCxBpX3|^k7i-+U7HoVy@!+?hTgMAm>F+-1FW5@6iqPX?n1uuo1tUg)Re-m2}(bsEcm+cyA45?Be)6wY%{e#j<b@{Rr;Bv8#oyjTn+sYvATWQ-d(LwdCyCL+Yz~7nY<0&>1>XOy8w(byr?3m>5G(*H<^eU^c3bRD7-=Eo-I&Z4xuM<C%&`)fo<n*-_(&+BREg<rpp^S>r@mpI+?Jws3Lr3l~n(&yx87*$&q-N{ojLiC^QLMmGkcdQmYT@gjc5Yl!F_iULbDWN+$<YkxJg0_4Fs@143%aXKbobZSSDaAPd?tzWoS_ZYCXv;+=7LL9J-u~^bDbH^QX4J->xal8KpJoy;B5=M0C&v!9?L;85nBS$UjXE;#KC<k*!$9>kAH22Yz1$DN?6K}*+)28s6YvO6iN6ndR{rHHw9HJ@mts9fyj9SeTgS^5Nrflx&29emwo&M-IruI%9ne)()VZ?g#ob?L894Ou$J&SRBQh?Z?SPSKSPI#qtdyI|~I~%nywjE?Ls-!NJl)Ckg!(kuU3QyaDHCSMZ=lOmH;@u{Q=xy+%bj{2LRDe|J=+9S!r?LD@zNs*>o?7r5YXy0|GD!(&47<=X!(trn!*5?9DZCu2l~LqNU<8WGRr-RNg;>`jbVuhqoa3N>!09v*yHT(vY@tGD-RqQRGWd&qhnI|J@liRjPjyK-Qg#JG`@w%)>z7E#G-%L%Vgkb|R0v61KP2sA2|0*#7#9yk*qeR-!%uvh1R(|o%a0>cFuf#r)lJobS^tn#WyFBX%#rV8N?xQc6MEH&f{7Y!W$?b`xz<u4Jh&5C;Z{EAQLHe80nq&h!_LAkyZ=ys@c#b9IyaHu$1V^I=~-QvDS)Rj5Gd@>b@T}VyU%;4wVU=9$b|us-&hv<Fe-%X=1tj6Q2GhIE5Ahi?FKS=sY1YrpjxBM<q3pQS+*?v*LljR1~2{hDQ(w|QtUKHS+}fj6M0ObB(Cp8E6{35#rgRVfWHH9Du&d2TTnh(CzL9U+gln(FyKhzewmy#tDrW1S3Y6QRp6F-bckR2LK3q5Zj=cD;Zb{D>;6kg2W=qo%$Ym?53yHz9xtX;E|`%g$-LLy`=Iyf@rsn($g?-s5dyn1mJlDQP~W5ot{d>tn~$kKnmEJmXpYp{vydYbu9}0=&8OZiJ`GH|D+ags1fc<*eNX;S=8oGAC#09Wx)2NBa;v}@@vh6yI%c6kX+E*z!~)_2`H6TxQjkhImxOvHK#qcQs?u;vBnY{C)+pDjVVkV?q|e6|qy}ou<=h<g=LZ3bWsf_`)<QhvHKzdzs`QUwR5LLaDhPjTEP&3x>tdaSqesaadkvHtgN;Wx5DhYz)XC;y&Yh3+@%7TAA+dTF1&^Ogumth$u5P$zEs}&p<HCE)=UAxzQYwN}l;<&5k}&mm*_Splvl;llGBxKKjLWVdV`l1pCcz1ih&CEa);YKs)S5WRR#&6qz5N!hRt@c*pBDkK;A^(J$ENSgf;X01@OExTcYFYz%X{&RWCjw(uSgqKstB^wwcX=atMKldOLMG92QG7gY!a5rB49#*kUXPQ2)W3O&e0B^l1AJ>FY~+p>FSDp61<DwJxHy<^{od6LYpnr=A&&Hj(}unAW4Rn0SspNF(6q6GThxLjvEkK=9s}ShK_=qtlU|+{aJzb^EOV%C%;<V8smBs&!CM9;qMO~)Dj8JT+<#VBP9Zdah>R+!Xvp?O<C9-&hd&{3X}ov)e#(chm$-~Q1ws2L3fUiww!Xj`}k?55%RiWy)>nhl@J6SMS|f)0jU>WLBzy#a%Xwmi>{m79M3qkx+`7=dL%;=^EkkEtEfYQwNrdWbnGc7(c;i;J&K4h=%fJ$)&a4jb_g9g4g86cXU@rfZ7<O+YGbrl`QfmJ)PM(`|Jm(D<?yj*#)-Hk*fC+caB<wUDSY=I^R<wIs4+QCPIB?plg>)Zh2GWi-&k->BKGt0ZU_gB)Mr^z93_0-*&=N-hffAPk$ez&+Cm2$kYF28bA9W@P8W(%u0(Qu-Scaq6SHe|s+9EjkP*}Q6L3UoV(OO|ifP6P!inXqrNCAfXslZ0I7kuRT=7r+1gDMx*oF&B%>+QY23|Ujs#Zm&B0RGxDoI*w<Skn(3-!do7F!rK*d~G`QS=d@W}fjIO2~x)OsuEkrd}jkr7FO(#mf3rlmmf%#u6&_3Fxv;I;)NRNjt?)51^Y>aNf+^DXTd}UuceGDGo7EPK^;*yCRfMSY_hErMQYz$8|_@Fqx%o;i(ke#Q*i7l-^%C?=YwrFCZZ$h4L_kaY{|~pt-$HNDBNuR@!sagHBM*7?iN0={+`~5S1;+MY)bWwvYA9fpb|E9dl0H$Iy>R_UC{fxJo@>sft32h@NE%qQdrus4P)HhdGDH(od<75wIyufOvaGY#X#KvnGI1%#`KUg@jUog>0MFU|Oh4nxIf>=zDNe{_}Ve4dvui7LECzKnI61v}Sg^7l$Vi++<oogWTIOe8Tw^ysH#@l1?7p1@9s~iI4o-c@oNm?ebwuXQv_l9_ce>xWMd6X+&85HuzM0g)BNCOyyaIVIv2l^T3`g6@fiR-TB9MMN8-?xrh~0a?x>0Pu0Xqcgzgv+uJy-R<@UH?<XJRvFw>T<&B^!1&9t@+=O=1NU;GW<e;%-w)-0sO`+*AS3A-&C~<3KKvoy+hC6!OsL9b1=pV}#_#GZL$pzi)hl+y&Hi^42QgteN1J;?VCR4wTs5MXA3u@(I^<lhJT1vdvzXo~$v}W;CZRiX!$8uJ{<QSwRlMWqquKX;i_vx{hj13VzTg8TZPs=1;1AB+Go_!zmg)n||Suui|{mjM-8FO1Z-CD@M&<JThH5JuHTPi;(rsXAKj!NFnOQ&!8wsI-McgTjl$4ylt8<xl!EvA2B0|PJqqv?<SD1vN*r4O>WvMJagAlM%eE@kOgW-Iijfr$<f7a}iLB5cWgrO_j{N=w<Sd`nmg<tMmyQm7UmE~-OLOv!MUAq(?l3{xN&t<uVQDA}pADk&G;JE1O+RZK6dmzHgINu%JP%-`xYcDq#4uwaPT&poMh0CCrI9SEW0k<N=P`$iv4a)Z%Hx!<J0X~sRBu6(oetY<37hKCv2)q#99K@epIdsue(i{-;Uwy*l6(2dn;=MUz&1|=PtXUufW-`7tUnPNRVWTc6^rwZW>vvg0G&*&P9M-B4|C;Dhc68_5t6r0NxZi$!%BR?3?<3lU-7*oY|nlf%iV-cJaTlxI}N|b<%-x@DJc5y;tMXHMUeG%YofOVXVM1hS8GdJ^OJ7BFHw6rdNH2!M`z2m7JP(!tY)tV;=MTElornQ56CJ};kevjsZbnFWO)z4@Liv@}#K?%&!k|9E3zs^fva|bA+u|{;pRTisq0J?&~zJQp?_9wJ|*MTm9>(!^W#KCw(^3Fr_-`r(s+H)Z4Od-ahHzQ){f`y)aKl0N>WbzZMwgW`uG%5Jgl4q6Q=aRit-P<n#^EOUH3}s18%a5?3I`9RWD0rW>c2fzr$r@8qOFJtAz>PAW=KqTX)ij`wLjQ~M@m`IYG16v73$H-jHf#>N_JS*FF9$EuHQLyjX9?L*o&&LqcnKz>{d!C$9xIaxGDxgSjc64ywjRrSXF{SVBX|#k3srMe)_R+ki=7bS`Gs8K(16D8{It;7(3b<p@bcl0zOPIMib+wa$J6e<%p_3oWt2TBZ_hwo`A3LK86!L^`)sC9>%QVfoC%w?d`Mjr_Px4>6K<Jw&nesnVbHC&LXV55<-qpwV+VK=N^W!cD4dI1w1kH3DnaJM{EQztL)?%0aUsj86{ytM=hwLyft1*{aJLxR(z{B{LxB)AP@Kk_R`v27tFxRRk@@8{W*ddfDZKE27LT~Jp%YJ`j7~aRk-myZpd2t3_?_iopOc6<RXVD46vCiyouSnV@e3co75D&9r^V%A`~Hp@gvwF66_zc1qvi2t%c+w_j~OGcc@jQwG}~n0_nj>maLodpUp3{HtO#RB!>PF^C6pFkF!}5da<E}ltebL}a>0T|1Zh-1W&yr#3h`pQQN!6}pX5>dr8}*NIo>r)IZ-PNk$9Hzk(SK3Ig_mM&F5}Joq0x5qin0{aSCDA2PeB=VqnbPE}H+Il3dT_;rl8>qJb!8&62Qg?MvCP27StN$C+XUTu>j9fl#eI-D$)<{3B^uiM;(XwWrBy4(SqQh1NBgzmH8Q+Odx&`k*-KYpU0yV(wSOM-OFTNO83E=b+$w-kLq1I8WDq^W?ga5=5bO6tdD6Tj;xmoH>bb{u^-{q_c@tEK&Uk@7V*C1*<=9G<M5Y1hh|IU#<<lBv<!3)<|tOCT&Zh?&%F0cKIKIVr&310s$u#dpLxq@8_OL?)6d5;F*=gaIAS8nWJJReyT`H7zdEHzLN;;$(7*g(+M6DLye<niX%_MIO^7SBVi$nrfX@S$O9)n)^IiKb*#;Dr~|rR%~*P>7t)lBe2<8HH2f_n_yH<3i*2gMud~`2F&x%GjGmdOE_!+AcqEl6H%lzj47mg3?=hPkHJBZ2<o}5^9j>Jd4#hM0UfJ@{Kaqkvx^|fy6G?Dhut%jw8O@)E>=KAAI{dyv`kp)S9eQ|(FNTRUitRlZI&`^zAOy)N$ypRVJO4=suZ7+|AYy~AlkK@T`^k^xIrMzz3tyc`26KQG96MJ)dxgYu-QIuKAkMy|`fn3?l<t%LC0O~)LU~Migg7L_vPz;kf6g;b>i3#urRG4+F-lgdQGM@4?Gf}=oniooLM#1-BG~AOy8(z!$(8UBu-+%!q2OZt9hRm(y*H<d42R^(rQF~H%FsbP&+v9TV%vYI;V6&i>=I8jr#gNVJ50_yd^XU}erC~cNp~&fmHZ#ty7ct$ng;E^>Uu)1!}TAb{VKe;4tE(+TnE=L-1u+rqu0Tmzx<{0zmLIDtB>lpIL}-i8!?QRrFz0w{VMUVO#F7Qt2dUO!M%bAfD=)(IJV?pm+|+Z43-dyL85*rWT2vl-X@16fHg_s;)aqwSo!jg3N9n4nJqz(2hP0Gy}3~7LJVlnk@(08G$L47yIK|19tLziOu)ms#{myob$y$YVujG{8wkyyd8Z#)CFM8$$c3NN(c9LFc+m2W6{ekNc#VS?a7S?HzJu9H;)WpnJ`9o`>&fz0akrWLpE`gtC?bbw8b(Qze;#C<KAZvqO`01YGBiN41+R$cwKifT@alpikIm(^5be>EEq}+GbEYsynQ`M>Dvf<rKax3Em{Mdi{wM*F5Selb9$K?J0H^UT{0xUPw-wqc)eAI@EvoIHbbZaE@Q5IXU;t_Is!?Q6KXGtS37gK)jvWCp7$dR-gl-(yWPdlR2)b^&k3Ez!z0+k)EtvRC3pqp<F^rWa?;7K3XVbDOLwbbVRCUnZv%;G{CTg6jJ#klX9df~|cVE5F7`g@+P9{!tdQ6tgROnf|&1lIl3d*{Ooe`%t$3DUY3wcw4xxAgO)H#HSTsQx2U_ZO0w2^^BK5|*{9xx<c2%ZrzdZAS)Rf*7(yK%Ul7lJee)U<_Pq!}2jvDAt2Xy&WKpp`e*2!z#3KgD<-t|WipZ&0_1#MS|t8s&~lu&9hmduA`}25c^H1YnYeioEn>=i73{$9p-ebpzKoQx~#hNAYbbP`m*9K&kH~O5&i18;7+0)TB8i1>5?j$}4D%k}H#nuL#=k>@wfL=a-1M=BvWAxqZQbF=YjK5?NT#Ob{E0Vp!(6MBrd7aU?|jwqiM2kb2a8Ox@0$BH?wbeO#xh>64`Il;EfAUovFhn$v@35G@RTM>qxvLhUK)&ODVc;DNsniMvR$<wAm5<~vw_LHNe}h;;LpNO<(~3kyDNx(xAtMse+uD3uU|sRCQjZn{q>0{OqSZY0NWCmE*OKq&w_B7fulmEMEa_cwHON)C<B_)FzDN`DAGX*I&|gU$(H;$$zJ&v)eWRaiy+09)+rIvFoH%>rd(ARlMOSd-qAN%vx&Zwt%=vk>&u+O)08Fu8LF<qE&lW}Lkb6|oj-=q2cFtFrD>0gKaU-<AkiYCGY+V`khDl2we#!;~qICD9o`e+5#ZC`c8HYy>{}S6dWSey(DBHBC*-Hv~Lv7*_Q(MUZH<Cp41dGfnks-H@L!cKK#Rdxz1SEL=2~NyOwXUaeaD=#BsrPu_}UKVfFY!{==m+%^UDhVYE7_|i7vzFoUhKAgxj1F>XeKnxvf3x@g1$Rjp&74yAl1c7gZPwVVG-f<cnVSxYQkidcxny+=PFP(YMD}fJG!+L&z{K^oVaj8^?*cq+7anR%;ynHaAJHFR;n3*pMJ0U33(BBWUmvImf2W8@@9IQ*h%slU#QnP@h=vi6G+1{cZK12u~t|#V%h7z!^@frQ5LeQ4)J6%yFEPAQYGf?~{{CG{i+^souP=UnZ-q$O)c?3nK=uzQ5FNM|tUAD62I0&nC-Rk@sPpRSDg}zCpl;ET-8fA@|l(e(t8-0?Ia8kuSaZ=GcPP(JeP8Q^(tCe;>D*QM^?MLKqjZP^X5G<2C3v*7f1OYA}v7rzd?IMBUozr-q%H?YYQq@Iaeu9wH@(?^p9#v(vz6eQQ)LK~%;a%F<J$RIW4~G2&1g?4Cg9)QRb-_!!>O-6aABN$@JWNd-#Fw=?a$`Fsf2~pv27~gZlOXuaK%@p{EU5Q|`I*3hxM)2s*c*!bdg$!aEUVVt^46!MA5;Ys3Z}T4vguNvI1?sTouLQ!T)hi*wz31Vz2PY{KqM!$*%t0q!H=;QF_cocYAG5@b*|L{l#x{gt%?EQkK2t|yF-nP=PZpulL2iGtD6sZh1UQ7TJR@MFaciGSK*}Y$6B!nSM<NPq6o1jQBJPhk5!D=<yEMs_=L?Uc_mfCf)Sg{Vx|ee=v4~H4Zr1_l?XacNQCq^u*R)WQ?(cNe6N0snPV^U4S!Olr?(F<q_QBP6-o;Fg|s6UnRTW6G?|_edUeBJnGHn)5%7aYCFEQ9_z{<_U<P0P3zaCXShk8ip!mSQfC&K~#f<*UZE>NPx$Kct-DX+EU3c<R&Or_4Tx^Qc8;)D}VN#4_zVO<|=i22)bNZ7T-hpC?)KJ=ik4^lLw%Q!1c~ZJRR@`Qy14y)0y=hKo@050t&)1e#M3m>iqr{|MUP$)P3#W(5{n1OagEf(yX|a$%$+4u6Kn1{BIM7us&clOht#5yA=G$?IN$s1x$5TEa3JO6i@!$@|xjU6+Qy8vKIt{V@p)-fC%YhiFAjdZwrY~Tt3D}1~po?<90mP@K#5#K84h_8-Z41WzJ~XQaKk?0;uYLFoc3&orxfPzg12YRpn*lRf;UjK#`=*Tf#?MpdjwibWSz7qgL2x!~wk<aEgu9{9`W^!)2x0`$L7|s7ibe;o6z43nN^;7X7l0yGVVBWkV+0?V(zE*NW5%Cr5;7O&vtg*$SDo$)PY1u()^x^3=mspqYwUR+23*12=+@Okez=g_`6H==e;e|Cd!*7Wh9#UcZIKaz2soTtg952vs+0BUa4=)+yUm@|ePXZs6pGJy0o?ZcgwNH6i8Hvx$#^^*Zi#oXQUp8qAkP5<Fp7tb9<XI-GZLIVe@iT$Mxw!(mDQ#=1q8*b;ko+d-F#L9^V4&Na(BK*8kX=x%=UxJ<q;@z4OR;vZ0^8|PWKBxZRD9zp7uBg7XLkhyxO(T-YbGra+pX!t7J=rahxqswCy~#2UAPW?Cb`LxI0_5O_s=}6#Y=#HGbYsd%-9bSKx{%niOqT^9(^k2T@e>!nc_!-JwK0|2&4>!fmIPZg3IR<{k>v7gN#GnaXhoFfqk|O$xRb8{lV$7Cu((-$k290c8o%LgP<t_ED+ZdOzFbB8{$I%IXlBOIyiazT<Wnhx&shMqpBbUX^*g)wm0vLzU(P(-Z$L_j=_ItTk}nqjvUT3GZwq_k+2(gG#k*IgXx1$bQxVK{6H4BSrH|6k29*26~5rZQhs|nGrIz=-CAqhAJzu&T?eFKffzTFfQ&<oc{Ent*qpY3Hs~GidqNj@ne<IHmaL>8sSF&;`vcO>ClQ3GPlpB<=*GnVk@<;wAZ7IU#Wz1N4P_I_z#L;M^l5gT{4EOlKzZQ7>dfIxqA}Gi5~xXf9V6+mCaNsiZk08=V7UHjz3AEmvfqsBU~r#y|<)y!N#Bb5TKYiA8MQnRn|uG3V*Ew)zK~(<>KppKaYKco?uX+wHVRRoZDxCo-n?9W9u1u&9^$k%!pU8@JHf~g^*8A7S8m$;Tez&@RxbEJXhit>!GcV(wZUl_jHflzWbQEGcQt2HYuX-K+O6a(ag5#iLx%kcXsD+SnD>J$Y!W)Lsllgj^UzOXZW+<rA!Cm1mCK@x2)0$fRn}YyBH6`5yObsP4RIw#ROLJ;-#8wGH3nUY>S&p;?V`=&qOLT+?AUG91SlUkcH+|elRhK@YXYf1Vog#0b!1y`@pp`A~d%vPE{=jfi{^vM!L_eI59C~EFssOxNL`w8`;b(RQ1P*)JX{eVaZQiQed34Yi6UsFxq1Fd+PC1xpsYpHME(>Z0Zq*WgA162|IfUg&qZk($F11=Ot2!WyL_RKSR^kQR)rdxCIHvrH%SB@BpgRBfj{zo#lvGp6<~S^78P_glJQ_4f2~`93im61%>#g7j^k_K%Yp0IB)z7>|gMrvhy__XJEJ{%rexI`z;?;YD^(RDbP6gpxGKRLk;Az`gB)p369h^6JNdB!leonLoU;1z|Ssh!gu5M9Qua*z6?yK9xEf0S7=O9g@AtOn2URXnEN?+*@Cs51HXf{YR=kuU)~T~vuQ`C)Gm%>ZA@7O0~h<lV<}h=*4Cr%X2zB47t(=Jo|f{U&?Z$~2mYAI;;5`3MM*Ct@s2&E=zW@N83`$yHR?R8r4=06#ktKy7JKKyo+KVZ2~Qqik2^|*crL6`jsQ6w-0mgSW)Y$PMZ8G_3ct=B=*Mk|%70;W*T4TGV3F+|QtIEyX_HS#p$KDgzc};A)7iPe6xO$FD8aX+0z6v<)=CR5?K4n)_t;j1Q?7%kY@LggIa1;0-mYluJ9Ltn`pL+0z9AhQbah3-8GsVv{II{e{Q**OXvQ&^v}|(EYjm^@Q04ow2K;M^wkZ;5$)h=(9rtIr>81dAMFcI{ZKT3=q*Mwyd-@I7CYUuA?^1$6nU!U0opggI1+xjz!_g?(_m!06aYFO)s9AUuDaUxr)cKDy@uT>#PB_c}CVNFk2DfcLK6-;1#m@*T2Pn24PrJ_JMVz$)cU=f>-pp+mS*%8@Go<l>LYP9zcvQ2E`~2ToqhPF2_#1KZjy00y-KQOg$u*0q=?c3G?^QmKvv-kV`Xj*+z`YH}b&x~r%CN<;Lq33#LhrvA@+=+1;kp@`^x4kZ6B=ru{XJVcp=1Ci%pfvCT}Mt93n0Xw<R+#QLBLG?A$|aE68md(gFHFkw{Dqc&GMdN|KmN#Gf56PmcNGN%JVAN?KawsgE2Gu;y>~jG}&R@6ei?n7!4mc6A+L|zHe_u%g)jTMZle+o%0J41O_+gpx|`FxPhf(F=AMdD4B+H{IUTaSaYIDF3+(H>^@JWV=l{hRRi6ibd3@~2!Dy03S@lYtiOhbG2a>L?dHONm1JwPXXs3ieUn~5lJc4nbT>@xH06Ia5P|~zfZri!Uh&VLR1=UU+9J8_#`oA_yZmtng<tRKo^aDnNPDI91IB25IFtu=&oV;wXw<`J8y3QO;ojc%F;n&g?1Zq-FY)4xf=A^oW*U~F2aty_29F2rH+TkSphy|RM63^%HpCQ{ZScvtSBR&M@_M1rGnB@xaBL{}wnK+tBa&DyKq56LnW=ZXiL8n=dsO-uYaSOS!n=ScY4!{SQicm`x^D_LOuem1QW#1Ol@BfEum)>y=UyOXLvnLMYCh~|Yvip0!k{fXSi^c1@bkJGFnHOs7Gy{GG<*F{8a5gp*_UBdZ5qRH9Zg{^*Pug0Vv?FZOOn1oK+F@jyKO*4KV*@>63s=Y3k8ysji=CkVlHYyxNB>|Jd!xyn6Pb+EK-{kxWMc2#Kn`rYyNb!KfhcLj^@%JuzHPB%wZI*zF-`@EhTe}e7p@s|DA04d(Fr^=?DbjOK)r8t`grlY&T2K;cPWM6qIJS&TK1+umXMaRXoT`ATT#p38aj<ES1<g!Vy?OCRXv-XJH0mPZ?^ZW$uZ{%OL)gvfYh96on@G5}zAT`Bhi+!%>q-nfUu*CsAE-sWjOa!M+A2QlkGgm^N?euE}CiO;UlO>xG~GyU_}Lp{ou;AIhRlVp~)vvWwJo#GiZFAqBxmxj1#nHkx34#{;Nsz7AFqbB#{Y?sC8vJlc_CEtn7PsOTo7!fO#y4#G}PsDQ+WvB3sqbZ`<px3xh^uuHkjv70MrvB{=_!FLqs^RCa<&FYZlXj=gFTw>dGF)TtTfqpM{$+=nC(XGaoyhT-#JHT2P6|5VdI0AhB$MXVQqWaI=7%Dt_`Bg2ZUQp24|NKgTyZ+)F4I3Tb2k%y7Z(lG(srs+2SMv)yuiP^k5{?1VObao^l3{>!Ajs!G3HsK21H^r36U)Cx0{~AC4$!MhG~tVKbGqZWsd=!14?^XUnZaP#BiRw*>dS^CcM119{0iGF2Tn4Vi1h!c#1<VQHuxLT;mQ3-Tf*M&)gw^ax@wn%0Fyl~_(GnHJHEv#LmHa|+Ss~B*F}L4CYeIXOz=#%6T>M*m6tI}r4BUn#EPX<{iKV46r(Msq9TGtea|$lqiZ&vn*`=z2KL}-OKPz<*?K{kU)>8lADu7^s5vEQY+|)E3_y@TO&b(~J%yQxE-O1H-0m%f6%*QoDzJLH3|!=er3+TA3@D1I_NOAW&d&gvP{j%Lkgy;^+%tBn=mfU`e8s#l%dI@W-6AZu`>Xe6M_zRR|7yQe8s7tYdazN2m}09RB$*tO?*_|>zSZUV`8}kc*n`-ngJp^)yh7t-y%!HRc&iHiO6b4w@HgIk2#!a`b{IV8Ympn@Sj$1jq~GyLbf5>O3-Wn=M-((bn-_%Ch<0yU!vxK&A$_rS4<^A&&7S@KM06T1F)E7~<fiaKKs7RK&ms;0hFMC99d0FP_7}9_8e<C(2zOD(+TJ?GoYX=b0WJ&^s$|d*H4(AP%xDxEG>zOL;R_T2ZnxF?kL+lGesZ(M(l-j}O5cEPT&IH_V$Qn^X|N)-gYv;+$@m&+9>%e+%L+S<*Jz9Y1#Gu4&S0u42DBi*X5kQjcraUFyv!GlRX7y`;%p7FN4u;k9zCiU1Z6}ba1ey$yF5Nkm6n*BB?^!C&A$5tqr3M+f^}Wed~br_w7=XVZF#H1v^cNhx2xCcyVS|pz%-YL?3k@pU$cAY-4^k5`&RPNGJ2k09`q9iWA#Cu2i3PXuk=b<K5W+AaFJpF!^)vP_8u{bXBrMSEKevufK*(EWp6QNH+g@5q5Xb4@n`r-G6kwqB(=o1B|IGhqbxT57_tJmHAVyzbO?%Qw(S6#R1gi$i`4xK!MGkjSDFS{CA6y$=zTD;JyAFQwQroCw5-6)f{n5FLoZcGg7mbhU#k=nKv~1?V;KA^xm=cKcz8bS6^WEq%GAqtZ<yy|sCi>Bn_VDGoRacvHM}bMf~%_l{Kob)sbJtP$C~3v@zrT<Y%jOYY=b&vA^8S3=*2r2RP&>v(b1qU*W62gR-|EYJt$tSgZR>b+M-^>yon&@-Dp~NT|+*%vYWif-ms2B;GI8-H6HD5B+0h5wPK{S;s^+2LPb01C6Gqdt(2={Va8?i(p76k%2pM&`kolxaRODHU%pPV%2b`DwZf+34*-Se(Yj$4yzCxZG`VzeYmG>ab!RQ1^>oNd1v9;vz0IUipXDtelEICwtiE6%-`ly?X1mX|uhe;)tkYIcmiK?`M%Sd*)jeWW&W2A&(pPB&2Lb#Xzt1$`h0kZO`3XRnr`5+9-hjx}{+NV%y)KE83jf3yv_5!1rHeSR-p<y|?@+o@=B(e_DmW*gYaPG(oX_>U6gnLP1xk$d4(zDOpJ1DwErl$&Ad<5*j}hB6sKi@tdZ9tTB4F;x-(vo3EZ-u-kMDLGfEpHDqr@QMc81$~4uQ<j=HG3zYP-1Zi?3rg1cnd{#OD583Jg5)RjmuH+$nSlpo4Bu7q3fysR>t15V_ZFN9`dRx7e7UXIuC<DlH1VBtg`328-StovnGzMELEdjFA)8b?P+m+A|{-t4lbEbdkJ{f+I4$Y^)&Q6j#HCgWV4Y?wdX*@8^=>Yjzyb{rIcg=%EkS{%#L?m!GpNBjL>=cK0iAW5km+l7Tk2DQq(w0<2?6FMv)|fEplz^=Zx1b5d=@z0!!ggB8hHiDAIb#OIkatf<<g;+J-ihp9k{m;enwHd(WqfQ*E+rb6aZ;}Bd5jDo^!9>Lj2o;YpjAOa_^C`uYuJj>Gh>C5jj71qan+BdFAyX4<g3;DS;Offnv2_SQK3vs*V9zZs<_})q^cs-a`^HlBM0hX^5E<s`Q4gXuA0Z4yoR6CTguBJ-HBOP=jG)*|!KuCtBfFxWzc8=*Kl-P$kBaD$XINVQKddxeA6Mdoc@0=iFo@C^?K2R;C*MewM0_<%|F3qXw8L(woYd7yk`zZK5@l<Dj0;7j9aHz0wU*i1KsVb125y|~)P`cw>QFh>5Y1%HxOB4Oac26TdmleiUIQSZVS+wCY?Z+*Zq&dw`6G`t19PC{R8N!;cT1JqzyTalq)EXe<z3sw{ydiN>m$3{%Xu2*`4wk_=5J+LH?7vlAox+XN0y42kDas`a>1U5ls`*e*0R>2ewO09Iz+=!?t(^WFJb`^l7)*9WFVJ%HU@IUeVxu{GoGm3-AqOxY8`ytLNm4{1DL8s!0|_!@Vgn<|Aks>Cvd~_l2%ph{{;3uHW^LX4pn%d{D`YRZj%B#a4!DYi^n6L`;RQ2tM*O;&)A3)T5Bp&9KBYXfKmegUFO-8X0~A;Gy_O&0={eNO0EZhd_2aH|B$Z@}^}wtG0UC1)(1dhI%|yYRy2fIxm#@_2Ud12&hQzHDjU8mYC+!QG)KyI9i)+IT@r?@_t^5YOEBRjpcs8>wMOI_?{~(g{#bCa_4*(c?5wAk58Uk<*2F8?zQJ!<pc|H>~$IHr1!YD03jF$wRDV$GHb~6C1nBmKWt-gC?QNwT6C{H!931F6BXzM!Md+swN%4*6q4R+N!_!mGzrk-OOSDK%$37PUBDOkszobh(iMPbd*#`t*F9R7?UB9dcK1rJTlcQ-wFgt;ya6r%(NkU69q-4-o4*F0YDx+F!~7DgzB<Z^)|nfM(E?a{W;slQ=1Kj~%UA6V1_(eoU8Te0x>R;;`R3y2~oiDuwBMH&!Z$+>tRN+EJqBChAb1Gjj$>CBmZJ|zSmg4(oDmCsTxLUketN}|+ZV|Z(A4|#4QDjt|@lD(u2$7R^{UJ0<Pw2)H*H0b^0s47w{XftxYXk*eqG;o`K4Y+R8v?PQ^v|9ZCkC8ZGM2tmv*IJ)~CT%+fVlGbPXImby?fH>bQ2?TH=8j8$mJe+sci-JbZM%AeyZu`EB6xE=ZVFy)>np+ELN;pk>liLb=eug&sg399KLQHFog;uZKIR^Q-Oz_gps0djjv$UX{hwiR%UNoLPFXE`HF)_jv{XX#@j^`p&wD1{ioQdB>2(oB>wmwr4<sd0J(ZVubu8woiIY46O|OTV5OgPLj^eIKp=6U6PKW1RIqD3jBK$$DoBbUMK|{NBF%3OS2&oAYqp44~u5WDaN<O<<^-h6b)8!S6%!smxwej_&Z-)GZ0D9lVYxB*UmyI)Xme196QY9IWjq~^Hi|mvF5YC_(%Nd6ECd9ka7AD0u{~ZvAo@{~MC-+wx1cG|bup`Lb#Oeps<<RB<h-?iKb4}EaRJ)KG)PvP*PA#(TpgP(DQ9^HK7qhqIl@B0!V&~%VwjO#{aLoo?{qvL#7iX$HNcea&>6V4X!Q&80H88|P=?AF~7{scPCVosIa__}7>a<`S;F_w|7Zy99(!|#Wbw_A!WnH}@4ngzw=<M8q`)biqjTeZ>oeSu1w(98S2A6kxhu<hNc?_bFrWvI{wn%xrM*>9>op@DA6>z~*uEG2a(h~6S<@=ib8Q5(YIN0qMLt4|goT8P48HgL3^ui$Rb-uDtTo64@j}!waH7`DL)rDY)N#VZEjC;uiYRES5thah9Rb=8|aX4(2J^MwQfGj)KnuUT6OUIg#1_5qGTj5Qy*QPfTz*|LN%$}?mWmWbzby#s@38$-AFazCm@`R`HNMag64CGDerMY0jK+29|9ajFhYd*+W#Tb&he3wLkSvC}W^N<-=h&7=V?|k<~J`KZHKaQEF{+)KN(Pf_Eo-wiKy1(q&Y>qm@=wAtlJCc7T7;A^k_5HPH;zKRuXHp)!y_;nNl7}<zx87}tqHANb6`ttO38WIQa<x5SODk5t(3(_9ea(rgLK;78bg?pp_}n853y6@w4Aqk4WrtNa1J)hT28oJ<-}6m42zy7?b?}gkZV{%zzl!-LprHG%D2^yT$n!D$H`Rh?gA?t2W<k<=<k_{sFmF0gBo$)^y$VUe7cDQlo92Fb7c-N<^yZ;arKxu^FC!tFlR9A+n<#WC9X61GnjpcHywNtxaw#U=XIM80doB-}XVsnKe!F}x7V~2aX;bCq>kz+_#UBo$;P%Y6$?;=DK(-`G*=#jnfuQaK<V%>he+-T-(7VQ_g5$al`i57wKoM?QKtPX2a8%HhAqQkML`eS=$N{?gbJQB-r6&?Jy{X>n8=*FT6eO;@b_}>MA@q@KwNKAfo8TWHDpNzp@+l}wYD{w$FJU|XL1cCGnC#aSbOk=H%xh)uGv%%|T8^)AY~RtpJCkm4thH5xM#vu)8o)J((XZSv4h9V+t@mlz0VZRY*p|lQai{ln8~Cu2AER#Tob<}79LN|m?3)~Di9^fQztyqI>Oz*egoaTZ|7#%j{_82$CX3>3Ok%O6g5`Tq2DSK_DNKGBvaD4Jq4ZPAHckz!)IN-!!a*wodKTo=_6t~Gl^ourPo?V)dsPt69D6SX?rnNbiVTL-M6;~BBkCf~QntH7TqB)kahym73D4v`(8L#fHYG7Y<T)Ge&I++l-9$8yZJE}qp{QIO)k+@-T;qBzFgdhYbdby`yGA}&l#vGHlif7FW{t3dO@<DJP-GkT3ybmtgS4_#(2~#_9<6S5pi*|UcV9^2QSI$l$lLzI7M75jUEr6<kQDZ)x4!W3p4d&nfaP9(9@=kz1qK4Ks2tJWdy}UjWV7;GmRC78E4HH{iW6AFNMw>;K?L`QuSu^pay0C4R|J>-O!e&7AXr%;sHQBUPgV9POBHgI#V{FE_PU@a2@bhacAVZ%Q<~RHDP<jf6P4|2AS<YhXBGx+NOVsnM7n{Jnnf!4%AZg|p^Yz3V=pi}OTTVv`?#-M%-@g%<Lcgvssv1IBeeL}F6yI6C;7l6WGIBLk;l^&WVi=#fQ$ws;Xk)5nmy({>j~yBc@Yu&q+~4`2~-u??PMU9+y`JZDFzI+T0Za35pkH__U(GAn5L!pp4J?R1c6<|{|UX#b}g3rwaq$=LK&y)9v}JlnGI(1*r(VCWM?kEl_P<x8&bCl?rinL#AfLbkW^sOl3ueP%~0|2!z^MR?ktr~2<K*Tao2U|1=`a=PNIZk$`)FlNCU<dZ-S4hO}cWaDIy;EzS&xIouYcksImIz#Zsx;ouv<aE5%PZEvUQmW&L`62h)<s0*2_-MV~|P&17UOe1M#pgR-vJqMfcke1GpdakOoCiiGc)`+1#pG=GNRJha-m0X4ZrF;)D$^VQI-rWgoqmqgv*6$VVb;~c+lqYY!9+Kr_?5!CrcnwujJUfGDfX%JIBjO#J+l9*OoMUpj!l&x{}b^?)CJB=;A?K)JDHH91rh26bauD>kvvr9P6UCS#sUZJbe`v^^8K*+}aioV0l?ZL>*_`RAuQ08_Hjk_REPT%Ts^HnthKNmSL^L|AjE5hYe%Z|k+6uWBH7|V@D;;L3WmX&v(S?oKWgnH3u^V_he?4<;K`rhm|4Ip8*k1-mPJ;xK~b7SsGVCh?bsJk?l=NZ&{*bVp&zh|FdVo@%#0`(5q;YdpA^nTxgJ(H|l@;9P07j<sJQ(Xb2DHvN)p+Lp{qJ?o7){iud;xKrlzlCU59VL|L%o26~8U9W$WJFFWUs*8wQ)X8+mI3P!pt#*9-+71~Wh!DlZm9t!^)TRGPXNSrdsd+ZZY-AK$2Trnv?!mRlmx&ZP0$e_hi4Sls-4+EutjbvGpxE?L^Eg=$iJ&UV(f~+B=yV58O&+`tM(GRwCN1aEa2%EVUJt5uIx>5_7#juzbi#x-F8o;4lNlpWNWc9<<hBkRSN?dWPxAF#TfD>r#=MS59AX=GCsJxttbs!8Aw4-Sq;^Fb{>S`!RMk-L^2{jdOANpkhp<81q9enGu`WD9G<e-eC3<dqgv7XH!3;SS(;y5A0$`y0e5;Z=1K+um^6P>F-xQF<{0Q(F*;K?YRIZo&&FZ5M1w09N(}_ap9SSCCk(Jq5)^xLKEM&2X9a@kkq5t<GYqvNfm>fi1R1bhme7`tHpS9Pmx4(@GemH(xoYHy+uhB>h%~i;5u#oUOI&Y;;(u|S4wPj*<5<tV5`~Le(%>IALCpB*5hF<;h<78?GV}^x)uDX4=+Da`dEWB=mLR2v2`-?H0;UE59}fF8ykHd8{{P2gIA<<6pKX+HMrIuifo6|fpr90p;J<>z7yA-CJ(IaEh&VT@<hp3MZSU^=2WMX^k>q3C5N^CodS*Efik6ZjmC}q^Z$L8rOGH(1JIi(P%%aI^XPC`&L&-08?#}Ex!D(*83%XLGGFT}qRuuZ%qyzVr1*OjbwK?9nZHbjFIT7rudfAx214&1qmJzJXk~0-eOq#WECzONR5DP`<Sj!X$H7;p$K?mpnbS9*6I=t5*SqqU*l51G&Mu7-Wwlc|F#dj~D*?d7&T4Cs4gg$(HtY$#!Gx=y8snYhUHvrM}c+tdb^@cj?52Q5T5%N}y{Wc2SQ~PLd+$bV4SZ);e4Z&I^-YE2)JC`Rl^K_Gsj#;al@?Fn*tN9~-RzEx4dpsUV^q-nY>KG=3>$jsmTxn7LJ7ujLgJd=lCA)G}PQrwQU+O{tv@le1xLGVDjNQA?_|<io_+)k1j@0It!rx+NGQ=i7Vaok2cB1&EN@H8Hf9u?F62w>S)JOEZ!G%SIHdtNt)w;hF2p=YFo#=+}l1716sn@nXd|TXYNnfm6T7a=mi-?0m7`rH5il?AeO$4l{#<qv?Dn)-Vq|KKXI|&ymCp1kUCjAZOTlvI@_-PwdDZ+M;5=qPS7)Xub2V(^9#KV9OwhC_;_03fOX{T(>f^)>tDtkZEv1nyamv_3QZ(nw1@)~rKokY@sQNQjDlb%Kj_WawDnE&A~pg$FDg~p;S3aV6$lgEf0*3QlEux@{YK7Y04>S+R#w<jVPo7_Rddq%U;E|JTx8QOZ*+)jj<MyU>C75NLCw}0>n#*8sga8oQ^z(C?jt}N7=aHImq`f!wa&7R&3V>(i3X4QG5Qdycv2VhJP$aF2qY}Xi|etvUkY%!(HtHHb{>=D=$tZgY&_V8QG4VfYflATh4-a0>s{`~HX1@aZ<W5X9oR@iIZn1LHAu5Bfgp~aHGp5jZ1P5+8<!!8D@O1yJ!L$!3c(I^(B4UPo2`Q@Crwz?|f9XFY}l7IU_H7i7z&2YFuGCd7f<(%wCasLsd_!QdT<OqZ~zUAFa>cUz}-suge$I&s*iouq*LC^pF_hfF8pyq1J(B#7FHlL&9M<TAM!RG&gM(}FlWcKOQxDbwPJ+y4J6Hn@IS0HmjJSX`M__KC&BpI`BW64k`T)=WCgTYQn9V3FhklE~@k6JBRM=fZaUsEZ6DAq6S$w;G+?jtP9I*LSwuecO;Zy1CYsO$PGd`D~2!TBK^-!al=X8&(mw9pl~Vn>sulU|-gq`&Lueoz-+YqE-idAP~-I~yE*Gy!6`F!lFhaQ24VIph-~v~XlKLUO75uR7l3DsJZGXQxJi%&bI`6xbM+7*NHd7Xh#qIEdP(#O5Q$(HV{hOc~U{+L=rCY$R4@!w~H$*J%|c_rL1KUPMD5y)3g_CdCl7AtTvnK$1`k@mVuz6}&a?mzp;Bi%@e!zyqQlP<28ox=fAAKq!ZgXK5`kL;G2`t6=4dM-l@ur<e`?W3^SaVQl#WWEu7WL+%HQv_X@7bFw^bzfgkts*N08(9cmq*&qgmNQU|hn2g%Ub0QMAbtFoD1}nQ`%ca(HoRZAYFG?i;D)7i2*_s!CIBak<hSUZJkI9d6z;*Mng+gBd7Y<ZdA3f;krLcJh=Hu0V7b;F+(sBe0q$C4k3kl4KcDp2u1g_V`gP!z<Lw_a7Q;s^Un&4J6^!|vq(ys}6_F{b(f3BK^UZR~<`g!Im^dvTR@9r?w6PvWU0=m#)ae=?3RA5!NLb&LqmCl?IM&e}W(&((;2^MI;kUdh?KXpRBiBSTen8z}J_22Ht@jf42BkuP=6yaw71Cu&=A0cB^)}Q6Y^rt4t)M{2RjK+^8$&t1)3_#IcfX9*{`(=ycJ&mVMaO8gG+z9R2pF)_VIcYd%Hv$FSBLCK_Q4>uSrV;0)H7Oz`y9X5rtd(oyv)b;t-XI_v_-vEwL<J+YC{itqK<mjH_<XM@Uew?#*Cgy$EOK(Y#|v`za}CXK<q|dh3dhJAy#wl3r&iMG%)g5F<kWKb(s^)(0&3dmm=!DfkR_cX6$(g#aRiek35UBII1G7d4*#2D3MmldaCn|4C)pi)!kfr&k{lKBlfC{wMlA$u^IOLNIZB`sYW904NJ85ZvRCcckGa)ipo6OZl5ZMhae1}$UvDgHtu2Ep^Ue{b7Xc7rC+~0BfsXgEEWY4%vWKq$2LD_}8VjMzTtWUVW(yOg6#}DYjPy-At^}eWO?d|MV}H3>Sa2cXiv`^ohYjbW!jL#wY#a7ab9UGZiU{5d_M}7lFx}xrEF&arL+rBnJC#XI4z%hu>n(%dJ!V#RxzHa-K*h@1sw|q_R1P7>MOJ1;p&WbgB?KkaK*=g}>_G8np0>;XkS5|~bm~A)zsPPvhb~NVxI2I_29KIWvJp4C!WhEa8Y3QJ!!#aRtWQ^<nGg&hhYcY^@-YC2WY`-AWnp~Vq}W@}bfTeU1lclh`@DGs)@v8)S<R;dfr+lB&L#yHlm4J)dmh$S2S4>zFqVgE(<4Fz76ffgzCF7C9j`@EDWqPx86cbaCoQV7pYR+<&-Ec3eQSVP)Fgu^C<bgB|6P;Q4soYss)FjMRrz6HDd$y}5G+_qhj&a^D^|+ykrU3xt4tQJ9D+9>*!T>Z0RkJX-X2LI8uueWA4sMSrh#3N2*DKAEoyRYH{x)+O}55qeJGCEB1IQYmwb?I;5yaXUnd;5GkV2w2WLsLfK4!{(MNB^_}3V(`8UGM+LThP!2l&PJlG&7yrg%Wy2WAGYnGnK95he@bj_^r#D{Ez?!QLUFp(XCYG0H}&7)nDLb6#4QrReV`1c9s?K;4#isCwUJyn>F1Ir-n<rkJ1itt8?=K|u+cJw$~&J}@nX2%y4jxJB$BHh4Hiy~{=CLYPv>dRUnbvXCoVj23E?>MqPU??p0b*%a-n3xT5;m*1QC3DlO5k@K!3Z<HIUyfTnRoOvT8zYyzOZ$B%*2iLaB$_`pOsUf3N7ah0jVT>5k><m;idruZ2G=P^j2qU)7k=)6=knlIz7DgxM7re=cE#~yqg1A%LO6<o=4(A#Nk5mU-&n#kq(0P}uQT4LqGFP-D0CLs05D8#e#CBlWEPxp&X3WO3ebK66|jV%!Hm~kk2AN}@5cY$Lg}$9OTALR+5h8#W5HyfwQSH9{P0;gY@So(Q|47@sFJfLDHLiSn+(5B=W@@&=`Fw1$vwW*noE5cWAc#;7>j)aOfS7K^G7Q7UGI^oZNq(kEkx8v|K3CNl*_?%J24U>B>cO*&|X7T%_T^d2%)fx6jNYHN2MzgH}c0A(WhC6J&C0B&NCBN*D5PRr_K2ufK6?DQ!b*%x9_mArOW1&f`S!2f{rHg4+Bcon;q)5uh3C9pnkocn?5NcdG0>d>Z0jP+|4(vi7zq{Q=fT2UQe%$$F|>YY6u-jUEBH=xbDkyR-#N*Z|ibDA>_wP%D7qReC}He55}g9`t<7n90LcMGax4U4Tj}KjAmOI0N(PkVf>(pttEnO(_wjZZ%!n67iP*W?N^w6XoTysqPToR+pB*v1bUy`P(5Pt;G>4;KiH{w@^49|0OBPw=Gx5I+0S0+ZP?eGds0D=v==R~>d<0KT`4vr4_5v?&q(OigX>hMt2vD_P1z=8!#l=E==g4dc2<iPuw+D32?4T}qXqjBf#fdAKDOFP`&%}4Ki?|=_>+m6py|;fbaW&JNLS5kmyq@ZLHmc;SOcr|(@ew4#5li0v^wx;Wm7?E$YL79Fg!b;3G#?Fn2fJ!hhNv1@pDsLW#4_5^@7}u8OamZ+sOsJ@{{r}Jr_UWZh%3ZEbZ+AL|?K+wpumDstd2xb?89IxaS?c+LF>M^|t@coVd6{np$q(UKgWpriZNt+6wJg<<!7FhJ!UdbvwT1Bvh6`qU%~}F)rq)%c!P>_&=VcA<OGj_*5-1Q0(ViBMaOi!-<wU))TA{Y#uWuC!T0wdjcYp!CWQ9M)f{I<U0l`v<aA#s{Z>G5WH3`XK?$tgrpf-W6b(XbLM|cS1^QwXQBgr6%%T;x9Ubg`8@zN`3iftRv1T&-Hdb7j)7Y+H1u)aN-~V;FS8?@r7pz-%KcG-V*P?C8YKv`9C-sFZf!k(m;Gxfiq4f72-F+d^3qaE;Jmm@D&GMdoIC<$uU94vdF~j)fxpo;7kzn*_}7)VT_Ue3=wzk}L<+}sbNa}J=9h9isP!PK7~jWq9-Cfbz(th9u;<y`b}qUmD8G1GV;QZ7P{P9!9?*M|bO+1yN#ubnp-~&3U!ia=FKqv}+qq+;Ki`9FVB0StQ$)RhLUUq@=#4-Ku+x7sCr>Xdih(l`Tp=@weLTUTuyx8BDVNJU@d60>3Pa$B1SW*M>LBF%`!qyeZHTPjc?r!Gr-XRKVW@x%YJB~i6Cq#o4u>fTk6fLfcv;bqc~0;X@}zz=f#xm|D#<LJcX2qWn<4gGZY1m0d2uJ$QHngk*$>xG0#sLG%vd!Kgpr$~(~$4rL7bJ#OV+sxA<J0nU`&SSXo={o8kP3E2m6brV<@CmuvrP_4HxDZzEyG7eI^@eN!9d2DB6;vjU}CSOT`gouI|}7a)^nck=+TeKoLB-iShE!=roB7LHZ9aB;&o>EuooXH(N<$AvmfczDD74@D-)4uZ<?~imbma*hkdn2-)HnKP3jBS`Qg1>gEbVT_R~oG^L&jUH`c<Njar!3Q0r`;Y7n^6*?LXy+F&Xzk83zmgT=DIL<xha;1deQROpnkJO|sBZw7Pg+?aOS&l^rVm6Qb3c`^D5P)bAL0>w!{!xJSfWppEK*A4)rjnT^#h@+XH`YGkG5(Lnr+o<AbadTTA{$wequDwjd=-T7W%bOE(S~XK>oqQ{SEQ?>zq0Oddj((RP<l_p2<OE;pn1Ew7aV%F@S-v1LF=e{o>$E*m4q_zh(%73j(^bbGauF_8elHvu*WXiX&q$m;-_Nk-OTp4md5R;&FgP`O~P9J^$zhXo(vg$wf9t$t}nH~t_;emqww=JaIaJyHGX^qyUguf8uZf%Q!T^!3!~<-G@z(<XnUAU44LT-#ngv+uQtr5Nx?g!6E@!bS|O81`-MDwc}z~8z+#?|%oK0-b9e}|2>!Lz?trD2@^p6#+nQv9=l%kOH2|F9Q0Up5HaXA}rs{sg^li(V**flF##7NcS<=J^C{3Z>=#=9TfQ`~Gy-e3LJiup8p&Y<Jaj@~cPb$IXz+Pi}zz0(MZ@?Z@hCVcM4$zHs!i#^vFH?++Db%w(1Y{c7bHlg>>{oa2kmWn%jEjfE;rZQ;lhcNA+D7m(opgi$I)(I7YlGmceaKbw`Z6R(C8M@DzL0hO*+x=Nl0K?-nTi0mnjwU+6vF|{#dr@plpXBEoPRS((@cmiics5EYAIT@0v^CBA#Y*zk0)0~60YwIPx%3FVJ5V)Y9X4#QD2FF^Or;JkNq{7yNsz$iCEM->}fMS!=wo{Bb&dbXjH3~iP?7arg2A*kdZ<jzK2JjVTneYL~0!J0y(#)hiVKS&dB{U3k*l4k@%Q-IUtxZf+CWihFNaCUz+oy7j~f}P$eo5L3M(9OcDhnST|o-g<G=95kzy!Qw~)cAA<fEMT(L|L|K2dm@z&6-HbAfH(LEE2?)7l*BHTjI@OiEq^7W27k}hc<X(b&x0P)(0X4HWaa)H=SQiW?Ah0;mk^);2Is$0<abNYX0{_M<$=I6v0|O!nqV1f~d$`uZp@L`--JtQGejmyPYi-Xta9KU`usuT|t~t<SL0sPu0p-0(y3#_b8<Z4#kn1r0@^@1e#*PyxIT1{0(H&GC<TD0dw+=Edq_JC_Q|7}<yc;ZA<&;sBWnbuRF14pjV_KC7RU(z65vxw8c%6_U5u{`|Mv3RsP<E~!*amt`+S85n{Mz2Q-lzYM%*eT>rONEPPm;wVnPGT_v7x=Pg!&^8f=GYpfr!GlOGpJUurmyM1L9Hfw2ljfB{vjzQa{E{UQ`EtY4FDiqh}R`CCp8}6R1wWkte1ezO0;>WJT-|u(h5IFlQqYf-NRS+4VJn8ePg+PFfc)V@!f7dIouekt<t@gdPj^6QTS<OF!p~(S5_l5cI<%K_LZG-di;IBd-PE*a$f6wl*uR8cdJR)E}f<z`N%UcPs&)Imccn`Y-}DUw`$T+)&VNtgpAr_%0Zx;4L&9WxX618BVTYsF))sxzG!zN?2N*9j14GT|ywNd%}0lnDv<1U^8=Nkd55Cv>wj5<b<j&^JDE8L_+MF2KNv=PJ-GG)=MR>nBN=b)uu1ZzZ7e=WGlIvSMj0^lZ~&$+K_NVCCczMH?Hb&d@PWQEwk$G8DJ_|i%ta(aZ-ce;d&z)_h(%A0Snlgz>#>23_^ZH##)yve`v0SKD)rLT6nsKd=>%2sEI&X6yyPis6_zrFPacvm4)DLf=?VKFl)UMXJXt)Y45-mGPFW(^kY=Iby;=1jws-7WS~{h15CUp61c`B{T~p>9}$A<Yd6G3@a#Lb6dA-GnpBDnDD(Q<gcx#NBdPA&P&k9PQhS7Idg*g8r6VX^U~bD2=%tb>E*=L6Q}E-2Xq4djTuRYJ54b3EDEXw>Y1+hr!jjID26s@a^}c9B=_Na@oD@@ayD-x(5iUKvg{zX}8)AZEhU@xaZ9J7CGyV;sf4Y=uHmPz*hB#yLigngCF*3B6(!%UCzaWpC_6v%<v)2BUqo2_FSZFOM(UMuHz6Lp9iKH4Df{{d-0wXfE83qms=;Os_piWJYin6RwY~99_wnZ3_Yk~GkaQD(CV}KU58X2X*e3iI4P+oaw^=TSS83BWmb4I+8Y^is2=Kr7vb`OjZTyCkoKydiqxP&yc7dQtO(_Se|;rt?KX*sJ8aBDB5O8T<)wFJYPM+1$FGW+*0Oo3ST$F>mGB}+6bXuYoFZ#|xtJc@?+iB=J)3@$acFs1!VMs%>ufUQgT_DCTW>Oma8fU%<b;==Ze^TA5WL5xTRXDkt$O%z;7PGO#TS1nyPcr*}~qS$Q=LknCY@L+Bx8(HGhE@j7*A1~o`#8Dd)Ab=p<NT%N~^G%7>wWLjnuHov0Dxv2*pFM%!1q%T#r0Z=!+(D6jC^AdR^`I9iBz^K3%5R8+Ij|2MqG9LE-|)b~BSdkE62Zvof`Bnb%1(ux;ZEa%{^xNB&tH<LjoMvc(EM?N?==auY51kZ%@E|^9cPS$X?r&wdhjMiR|mryG0GO=c{E&YwTNaK&{PBuXt)PJpp7`1K@!VJM&2etb-1`=u2_S)^f7|qEW>b?E5~H$*4_qx+$G&gW<@@OjJYjSxtm~5Suv6~4G*N5#2Jj+A3c%6wU;qkGm3Np$R+|ax<vS?9P|)Lm4Uy;e%P?U(~+5xX-jX#f+5^#QX-r3sGHU%XVymkL9pBWIJIA;7)gIcg?;Uocln9HEg{&N57z!RC#5t6h-P1n1?`rtKYV@6gXy{Z0Sg3a=~(m!vx|#7J42O7hYIM#Kn(%Hog*5A#sR6FtTr60K(TUDSX^*$4%8HMbD9|-2t$Qa=Wb?HYOZWB-0-H@0(44jWe86R%vn8Df~AOf+&qY~g-i4We&M@h&5@G;#UzjAZ2X2c_YKptWGcMK5<Nb$!LK%hTydq69*}Gwo)v;U>zi1jdoz?u%?@Ph5&+5?#&K>uwO)5uthqTC$e|JqTL22G*P7{*0=O`GX7o-wZrz}HrS>eGcDnxBP<{^q5h~P;MX|fV;=}}+Ea>e%pjtVo=A7-zXB7x)Jc%3Uc1t4Edr`8ZOvzoitWNNo2n=ea$M}L?3k2f;ikj)cwK};R#59>4TW(@96~|~K1FqkN$BwFDf}NILq_B(Kp|>)H;zK%cZvv#M1gJPsT`T;7<yU*}5gBJs?BA~|d^erTbd(DHq@xD8cns=WXS};hd5v3hu_xa(?6avSj9spZ1&_fN%u&JQOEvkg+hqja8iKA&69p3qO`JUctuf+r3iEv7f8O)Z*$w3yrfveAioGo5EV~rj+a(&bZ6aBq7d9M?Zlc>GHX>}<+UC^)B2gxFk)H!}Hu*Fu#gq8}#nXaBFn)x7ydBem5>pqp#$B9Lr()Nko>kSoQQ#N|b1?TTc*v6*0?{CegKVsZfgGy4T=(jeEAhKO0Jdnyhm@w=24a@-g(#^cASq49phB!Vn3A)``%C#)L6c2gHB@eyY$PC5ozz#!M-D2+kMWap4FxCvp(&WR_e-wYq+slo&HyYtKhF>_4YgQi4`X7j#rxv2!bQcdbfHX{al5#U7jY#%{BB&NbYT$&6o#r6-rb_BGp3RT(Zh{H$X9@QG%91S9T5qT@Jacq`M!XX_1Lhk7J&)|&PvB2kI^%eC7AUxmwVeite<R4iFU>tCpf~KnLSi4_e(E>55)!emda_cRK_H>o9Tsu<;4qM+rc<8F4^|Zh_DzWq>Sdk@7niDmxlHfANj*dtYt&=;9Q3gAPKh@`@SRlb>Sfo7$)Bfl5gX|A&)mf8F9Z3CA_VK-b*7a5SmTjKP#`lL)1jkZ&1q1hVu<75Ec^MT=v6Q5cUOptbYhTO1Dz0II^Y_>*ND_jFpaS9`Sr7kM}gm0RyTDD?zX!LwaxJmvF$GqQN$e5qxg!<5OLu!cTZEZu%RPr6|nV<Iw`_Wn+_uJTKoHBp(;0c}swiBj_0t5a(Mz25}_9RVZ=%Zy-b5i+pViPsj%RoWD^<=0q`*f5(tn>Hf!`XNlhfF3V?itRjH{6W~?bjAiX+DtAOiHG%8%WaI&QarPxIjV5idld`hUfkl%xF$Rk63Ljm15*@GqUw5i2uY4p$!0-}7Lu0Id7{l9#A0k|>lsr<brpAuHWE=XiO)5*-&F8e&!ZYJ@=MF9`=Q86a*A>Bl_+?DDAw0iS2Gs3z6OWFRY5&JY>8%?dV+UMda%LIr4xdFuS0Y4UErjeA5#p0RPt~MbnS>_K_b>-v13OJXSxJ78^#JVTa$xo;(Z;uB|HSLxZ?18uLF13{rDdoqm7z1En-KRUz?weOKZDI~Q;o)}mNldn1S>HAQs}33kUC<GV(jEil=X{{cQ2o7$h|BWX@;ZA+OBM_32Oc_*Ou-R>`3fag=1tWkvy#nYlGx`X+rB9k;<81w=cT`Uvajah0rfKtv5mJ?_s<!Vk;7>!8ioQJ(3HN6eVrC$pJFv8$rAFrk<7oYykmAHLNo5n79G3CR8;pi0`VB9gx8-d<;FIJgV28cp+P&B7P&Ev4;?e?Cy&g6gVq~#o=I4A(8;10Hpxm{Yn~_K9Acb4s#F|6m`p;$<$%*cBHJ!OWND*-cCxiw2?I4IK64clvca7&F1<F5)rA4x7C^M%2m{@m~OaMP3gV&ZupcM5xv~<-Fu_e?aiF!a<#NW1mSkJmufHZ&34;OQt&dxI_Ih})tYX9xr*_I?|#c|nX@$O-|EIYW6DvTt-iN@-Yl+|>Rq|V0s3yav~iEk81LKSm*j1x4##?FYpy!NZw|URr*e1461CXG<XTC1UpgBH^J5*0xNg=mKEqS({RzqhE+~(eFWX9V^uvKKOO1d#Toevj;^JI(F3i7<>uAMgyFG^72D&kM+l_E`%xyx8edVhnF-swn?L#wRagkpSocj>LCDL6!j$sz|?zrQQ7ONUt#ts0ksNAIMXG!?`y6xJ_?iO1HC@6Vzi!0+|{;IA@vey8;i7*ASzy7tq=A7C^enw^us4!sz+;Ec>_+yxbVHkeMgx8U>Ac`dr;hNaTi9^*tX=>|ArYDYR^ITDJIO@wMwQ;;=##CSi%*>kEcOw5aFig`x5EE_nT`)Xk9jPne@(3s?!467F7n-I4KEp$Uci%;+;ycp*rP|Fx6L(+zhaT2^z`mmUFZj!&fEKt{lJAuQ+UVXUZBoR{d<;br3e0DK3Wlpv18xb7ubNp$vZ+S@vlSK9%4gY6^2v9AprC-z0Ld?16v1Cj(W0hx{g*3pZh#vg6QY<Qyo9#0NDkB#^HwM+Oej>$Ijs!DOLAhChUHz5QSH=L_t8Iaw|VbVv)(`4EiY3mgAWU^)BIoAYyAbU*VO>TOY&V?T~0D_g8JM?AEzqisOjAd`T>iDtTcN3aDt!#b3hQF03nfZB$38rQIaHrB7XSNaL&-4$jC|^_~A!nc5Y8yoCSIb?x4hR*)i?=>)7(X!6+=#w;;~I_kzTalPr9ojwMTUwbsd(jJ?ahX^a<8^azM%80upRy#1xEJ6n4axFUk0-odyKV}OfVnEdMY-G&#w&_z2fRbC_B(;!RSNQx>!jp%U#RNpwQC65)BAW&NtoClXxAntq<9E=G4I9c2qLkOj7t>#%1HwVQb=qr|YT#)7@Ce=wdS<c#e^L8<&nSUVK5?y(XGP)ik1{U-L0^*LAx(89GuMfVFH6PO`NB<Dzw>)5HeViimux&razgnNTet@}o;4q=Mxs+1~Fee8yrd0U&Tgk9g172Lf07<$jDBE{KqvJ|hrOsr3tIk%re<P`uHrz%DH4k;PnX(HJM&bR$5BY+mWG^0bg)VSwl7%Z*jj$61H{=xOqD*lz|9+A~r8GZtF~c+go>|=A=MnKrUQtR5)+o7&4@8gB?Cuch5vE8*%t7z(i({2@uaO;J^#b6<IUdm)R+3d<HY5}E)qm@z(FT#!#DT0=sqKN~cVG&29J?s&m1l6S0ikklEm|3qGTasmO3#rG4OG|-Uei1o*S4GlE0-u_I_?&&gl7Wam0xzlJDD2~^|5;*pv<OHUSNf+=isWNz&Z<=T_-4WU|GwGFpAIBd)yb+@{GvpG4<(k!rP^bg4@E4y3FrkQDT9CYe?!6+!2;y7|dv-#ZWUOlAwlYIUSecU)dD<x~8;Z)l@@E1wreTV7Z3;2}h3LFHDeJI7udGZXinPdu${UIIhB3kQsxop7tmlxsAAbI3Av%_~}HU<cAx#BW+^u){r>l5q{+dqyqB<s6)m97H@>y{x6Oym{b|<W6BuEwxaS7C)q&7v@!Vwy==_zX1EUME-xb$uC>GoYdtLZ;l<$*?&WLXs67Q*<+qDA`IyWG!=eRFUl%p<@pm^CAPUZLo2>r6qEGbmwOK%8Fd_4iM+?3faE)|1!%b?;^flFG5k_LU_!=~}#x-{fNe2U*x<2~(kV^8>o}BWD0wy==S3V>?TuB=Zc4v0pgl7C!gq5C01Nf9%<pJcP4*Fj0iE^y`fLz8jM!?oPB`gN1aGv5Oi%eAxXPFT`x)?3Rr~AYar|Pr%2emSH>xo2cys6D<RP@D8ap929wY0B;46}S^dm1|K0ywtP-%*wZbiE&iCxwxwPcQ>=WZhX;=f<frx$3gBak1vxVPcCvuVYl#2gI*%E5Qi-``iq(zkt&i0xJj=yN?`Lwl2eKJFC&nviuF)qhDk=zkpx4pKwzS%;Zb1KIJ8yV&IO#`-}7@F^1Ao^@5T_ks~ROKRNkH2`==Lj{Ip<3|=ts|DN;NUS^cDTtJxl1J|Dk!9ZG&VK8}E0m%yRQu*@T!Z`a^tdgQet%Ay-2s0Wv8m3@sJVqoQZUeAxUO|{SZmkrRk(j;r>nS#7scB_FX)}l|o^Qmcx>%C*f&~bf9%V6Y-ToeFN9RaBq5G<|k5;na1Pfxxk5y7b0jJNK{<}(O2)qobN`qy^sRtKGP4I4@vn}#3e;pV-1{@!qIU+RQjMc&neZ7|`8b2a*I<Q(f`?iXH9lcWNZIG__2Dg>N6A*|wg+0Kpm6gtg=$m%KCLL{#H?g^`<JI#wZddm*#j{M<>FWUu%G#Gg)aG{hi4d@ZvmssMzm}E3nSm3+UMBSMuTzH~k$pVwJvE-=PmpBl+?W`qdLU<03q8lX+aYJ2z--eSr2Wpv(~O%+2;9$MbQJmUsP=hrFbz`15cho>e?8OJa^%lM`w}i%dpZuY1$_T#@9I$CO&*|<I$rR6C$sd71DlhQ*Hpo2^IR3>wDK~tfvG@7o)d16e<k?@@!k>`;_p~rv$x=5<QLUA|BAU2VK`j{WTeR9Z$4a?S|yLLzqksP_u-X1&IUtjKVs2=83W^~GBR`^LjjE$m2(lf)8hYi<YGv_*f!haQ}%pHJFwPmc2HL06@sW#wjbFxZw9-3ibEn~P|X<eWe$uKy%4dh0Y@gFe*5EbQPzRqxlfZNfL>uYJcdw<J__(ua|>6`y$O0|I4?vHb=2&?9j<fHkK#>xdUA_sNIO}UAIEOOWNp?KceTkPV#-Ci*@8(UUj>iizK|II7~{vlF5JhRK_`%T^BO<p3?e!B%$&FWsTZ0sm!!w)v>l7Nrm`3x+seVopv%PC;1i5fbZpVeDQ~JVC`otj+b;ObRyR1cl>w0;^dUOoJtG7b(Q$U-4&8SdV{V|E$acNgI4X%b)<JpjC9a-gjybm}jnIvw<uz<{;lOzy?gIjKH$(f8hbGM5oJq~$LK!lcL7B9gul?TyVibrV4IUVt&)RW^@0<KKA{90hB3hTEheA+%ky7?kPQ`z)fdknH<V0i3jcv+vTQ^bDzr_)ByVAdPt&Ezfefg*bA^-5cZR5he0k3Oq88?DPV@wc~D5ouMKp9j_G(&g*b3?K6Xb^B=8-gsz*5&QSwjDHw_p#XMhAP7uFs_wT2xy@uJ}PqvjnH>TQ+4r?*fssRQMaxMidF6yJbrELKfAE9(EZpbrFb+>ptH0XI8*f+-Ac);f}JByPAaMqhXY(>8RMGBXkWGt7#F2`)-kOwHtanmf{*$r$J(Uu__+Rqr~(U^T(MP%(?>pY!zMqd*N=~0k@!ZMS(1mDIaPpoS7Zw@w#GlS#}AeNrcwH{{LiwbHM=Z&&~ti<GdINu#mW{yhh(eALsn;z$mCyKgMZTp&Bayv{YQb6YK2pb!cAy6<1I-*4j~IGe+h1pNd^LF`|?mj=iAC=k{A+ohkg~>#e`bfJV{(3CTw7|@;r1P;njrE3mXpw9X2=W&xBZ#Z)@Ao63j|di}$}9tGNBOg%?)vWQ1iPD}~Kw4suWkQN-LTO1b1}hPP2$P#sIm*R1kGGD2VH<3c^%M3dma8@cZ2jU-^)syMBsISxBL^=zZO*<A>_IYBvlnYnd_fTj^Y_iZ4QuP<bE07=0K?b9Fk&Q(%MA+9Bd(4FgoRiQ@Ieh1`O5FYS}eNc*@GAU9AKvS-AesOy4O>@EXac_oK@{MSUJaEwRMSwrT-^Fqv^>|PL6pmQb&zSa(OT&u6wD{$Y9ui!cVdl@G;%oud$lTbNxz?~cdy1)?JScIY6t40c5Vdf!78Hb94n`6_4&0f81|R@Gvxs#2ZA|7$Nb3v6Cc=69*p4Sz!?>b50_$pdKWx6uY2huYsaK%3INVfuLyI{JCE%W=dXE04SE`aXB=Sm#ZH0OIm5{rhMmbWa_v6s_N?wdG&^2$x#bBs9{Ay4K*?NUjt!665JXy+Y9A?VT*&1|TcwZJ9rF}N8b|HOI@u?jt7zC9vg`QA5;%5Po6L%b94#iyBF4HXhWW#8(&aM26$BmGVCZz}5U=01Ue&8k??ofVao$Y6yQ28mmWb{DkPz>Dc{bz`nT>t2!7{Nxb5$3*`HuW3}gZkI_{lGGn5Hwbx$6;8=su*(v&l1lYikbvOgIwZu3fwQtU64#?ZOj;*DOxjU)m2C|h<^1*ay2*^!ow6MX6ffAgiov*D=x4NtV1%56&g=zrV!Nthn<h7;mQ$hULu4`*5A@f;T>-|x03=tXRQQ3^R8CRk02j4e@<9z_oN18BYd<3-s&~~N&}kVxj8jqA~uc~7-8=`??sDMkTW}RT|Xe_mgGE-l9Hf<j#N%=x*D&%e;~t*?p6sX)OY=NVtnTuJ42-LhnTmQF8zo3T{uo}D_nOUX;AL13IQu-7C!!$NHg?;&7!|-$qf`ze`j#{T{f9I1fSC=V!^aUb7+H-f+o`PU1?k~s(UOohq`0{?#X^!xqJT1rPN&~I})v8BbU--7i4by@?bV?Y_IT=kPeZ>Gv|tFuf<C#2Bym<(u(1J<Ux4DEtZ`qV@_%_GdyKg#_Y`UbIh%#|5(^0S!rwA()iILtA`M514-}fICG-k<k^<(6!Psh&S;3uJH1V~q><D>kW`+e?_!2di)!k*rAuOBNk5G2)$0oh$)$oneCBgQ<W4A0V+G$6Q%Ggeo4TPiCfU*f*-wt5Rty+kqP~glTaOE&>Xy!cp$+01v}119$y3`9=5AIMHkZ((nj&qmW*CT_Go{~swO-L|`77)SodO|9vGdHP(3X=`V&*;XVO-KL-}O@ehpAEJ57$M^Z1I4Scok^IS^YPvpE`rNKx5Mc$HW6wS|7~w++3u|TYtskoy&LFPj4}OF1Z}hzbPp3D9s9t?hRpN5JR^({fAMn9_5u~j(Y*lvqOZgh8j|s8?lOq3UOCqpYa5<SO%Ty4~x|5+r}IdeCZ9aGikqFRgHnn2lgDG%4m?8m>p=_Ev?{+rj-&NG~xrF(VNJwXj|Qx$0124-NdNe`B}k;TBul-wE+4QP+2Fh+FhSl#lJ8i{by&=JswfO4n*^H=oMEeh1?Ly$WR#c3)zt7M+>?jQi|}eIU1F)?iRHzZok!u`)gKeZ_a`%{`c|61)$?Zq>haFfr8MlyYgz?$I+LwYYF%g<k@2{f~NQ~P8^dmsAS)^G+56z4JigTSRk;VLEEbs%+K%evCE}d|LTH{P^3q35H-UUZ3-jx2ok~tLeb!W&+V;s83g4R6cHvUK#YLzMnd#2rW}?hxCNsjIncEsnq0TO%U%^Fi4m}Qdm0(K&`Afl5ZsgIvMDscy-=)#94ovaJ+0hc=bysOarIhm!kQRlR=OYOP-W0@q{*APHOAVAoivjdu_yCeUch_;!J$|Roi9)YZv+>L(Z$wiNM;0n^C^}woF`RkjB(6*!Br&IkPJ82hNi?vs6GxtMdO>F0(<4uxcTCmlmC%i2S*gr1ML&KgXSn{F!FHY`<Enf&%fTYvS9A->CCyQ1Al2)y=vdGMdh%?q_E#X=dII)1zk{)oS$|KLf>xO<^xLVk{uS=;z;VPL@UgR^(>`~yY1CMQ#hDx=f-YZ=(Qm(f!2W>Kru<cOsBvJUQQxJ98bT+W!aMm?nb+xl?1=gdN`@Oj<ZGQ;%U?2-bogf*Y)ubt0~V_Ph8s}?lGbd=pI!h&`_$rT2W<L7;^TIS5jI}B?hz1C-e)$#gbfvHD$?qkYMg$?B>&AG?ND`S`QXs37xu;FRI63<Z?4O1kz*O0g`o711IJ3#Z<o(AKDJV{%<&SmB0cKlRTv2aZa$?fl4NgCt&)s2PMZv&ruM|0K;x0P{L8?LK;PxvKT+{D<}xXp)SdM4M+2B*IL#47VQI3z0&B76RLw%dl*F^+DU!5)C+#z#PNP^C~HvdqP%)!hpIlPm%7?m{zS>*%Q!UBQwPQHz}HQVS3kCz-=IpY^(n#|fiwaO{Mf-8(XD!1w(ugZQz3_JKJS~-kM3N79D7+Qbm1Mc;Ju}Y(7Fnix&f*?(Z$=QtM^aoP5WMb2YN*$Ej-H&dixkNCATrUzRmZ9QYEw(Voj`($Foytb`tRBi=r8UqbYYIXH6!AG=-d@3&OpoM*zE;M$pD&18}ww)>$lz@ww^S?{DVWUCRF9K@{HX5i>O`!)ZF19pi!oI)wK|pgOVFs~e?MtiF4?TEY&hVh;fHg03uEU8pco29e^O>|u#;iJ^>CQbebGWH3FJxGPYP_w@>N)JEe2izlN<wTQZJ<XeCdf!6d}b&DkN@dU^-f=`R?_z$yGhK1G4>mMQ9Y)9qy)9L^%%eVr=oy}%c`zO&keOCz46r&9IX!2V{LPLC6+x>wT>gAFwx1uqRy0%+OlhK3ipDhQ#%9bT5Dct^aX_$4ME_f?bW>ArCiJu$oxnn{jB#u_Qt3C3o0rkNg0x!IN)$<BRL~v^j`P%VV3eOJLon6~DwCo{a`q-xY2@H#jrq8g;x>v&uD^yy$**#20eZ+m7*6Biu7W`(|ph?l)5>gu$WV);1%`ADfoqvD7J{zRD<a9EiS}}hP4s5@Nl~+qw@7>-(=shIszkn(68R8&Kq3XsryB`mg81ofxEajosrVX-$e#lI=>Gjos(DwUx>uu=au<TfHmVpFCSTmk=En#cn8q$yV>GH9V9<+MKCT+FB0I#dY*iycY+FCZbU_{?><9+}}AtP*0rMC&}nx+Z@B`5~ft*uyQR;)N9e8x!EJcuGdVDOx*<{h=HB<5uF)Si0zwFZu(@P95_uhmE6&%Z?*#4z2pK!zezaTSEw09cR*1L|EAzBmOiXXLw!$);Au->OM;Xk$u6-(bEmaM{edNkNwE9P%nBF7myu#y2ZWe*=PiMc-V=n0$Fa&`LZ1s0s4sYBS|H4!6ea&WVZThfe}lu)Lg|HtFCKx%F&oh2%O2DSFGxq@%D^AoC(GhoyhLo&gbROJlvvuzx~3VBF0s=_(5dq63{&JqfnRP%G&-)!l}Q?JxCecu6V*dq$ORL0#w7WPj99K{m|6R$~C{8a`ANr`c;m;#J1{1_QK&eCW7vWO5g*gv9t~Kkw&}ki$yM!v7(#nzKwG7`D$RRfBb_y%#$VOlvDXhSf7z$t*Ul0+T#p<>oX9kC*O&(R>|pF?tIL6iYH-Q=p=C)AQ%J4cvp25EBJU-v0D1DHc-TLX3p(l41vHTj#1zy!#mwkz7B<A~Tb?&7{T$Y;|gC1LB22QwXv{ke08HVV<tUvaz2Mh*Bw>7%O3UI-!$0JQ~1MEDqkwIX|F&G`m)zOTpXr#08@9^yDTxA$ryh>O|w0j`%CTee`_sbter!Rrakt7^>)n7!bK%#&TCxiB(``urz~-Dh6Qh1VQgg`mgs{F^{2TM+_~o-l?8Ye#RY1VxD=w5ke?KsRI0*2)GbO+v(wN9WWu(BCX9T0vv?%I!}{*^SrTJSb6%=I;uc*xNagO#h>jq+BX5B0E^a-d^<G&d?1oFnE$>GI!$Gf!+7mT81*-Eo;c{Sh0>co)Cy+b5KFf|vIkX(5ooDVI5c5-Vq*#CRTs}x3yaj5o~eO?I0NdLx;1h}z_ssiD8NRR=*W3`!^&~~DWbIBpjJBhydnAuiu}qGl=SbfgXhbNCD5UREjN<9Xcg15?6g)R5~)51DzZCU%|rqj`)ws9+JBg374MP>e<7QR9z{cBm#;*NdU;YrF<id^4q(obo8z48gve2nHTTzzDV{9FP_ri_4I==JHa^94Opb2fW1hX9vNKFgl<-^m>~_J3-)x5;&eKYm4-<Q5@Iszb5|V3f%?5*>M)1Dk5sxo?cpfx&=l)f_RmbExh`WJzpW;)bpIO384_EAV>{Z}cDRj!0ar=-VJVO;iB;+fHBU@)Ktv|U5!VDQ}@$E__F`G(R>VWx~?cL>OIn@67$Fda_O%@x_&*o`kts5;*OAQDYt+fHCJ2Uke8kI-OJ~tu>3%Ab#Tj=gx#_XqsBLUfhnrXpM%xZzaG8)rV``rkhCE)MgR*ls#Co=Q83Sq0)ykMA}wxiUU9PrSN3*QgnhceB-RPw=A(3{b@b(vdRH*PKo3ED_s`GRua{XX!d?LtMuq!mDh<6rWQnu$?eTJBYulMEatK377>{q~=ef|LXeXh9acm@<dWQ8uHAxRJg#*@7SG=dfmtw<2H>A~+MZCiO5<T=|PaBxEGX+hzdA*jk}9x*^omKpFYIYm-1oMNrpV{yDg%nFQXaQh-;3+9kVjYf5oNaZL1Jv6j*e9b4NecEo<mmb?~$?3^7p`_A;O>Y(R^4tr2UXHHw(cr}F#5$s<C5>Nnrh%ixgc4;V`4%vik2<Kzz;0{U@s6N9roATu?OpMf@(n7a3ZDn%i$)6kg88pXY?zH7NBy~*hWk5Tz%Pf#+<|jv&+B|+IP(EGLvF4E55cDkbtz0KeyLAMui_VdQ3E}@TUYs=ITO;sU3=E-#SIW<_TS6<7^em@s1G;EShE*|Y`%%D&`uwyg-sL%!r0ATqZEu58ZUHBnJ9~7h?e|7(Kc5}K3Bg05-u@VI5E-cg0xt=2l*9OdSb8*urG;2ShsdSAU+rD=-7#}tZOk;A>#+2dB424NLKs5RXJuqDIInx>#Oa;6uxiGqA<kDy2D=yXkoe_2*oe*5Kbo)H&{*xM!XXgk5~UIS(pVTz2tS{luiygGH|(?7Rp9!ibO?@~A9nhKiRki)UC+b-fzBj!ll7Yr*%dPnnWSMwC=EIIOC_vXay*#%utQau;$X{Jyq*)M3C5qlxYn6MfwwB1bRSO0U-ROsH##K`iQc4vyW0QMD{O8Ry6{FFWLhw-6tk)7;<RrEebWQ|z%7aE``B%A|7HuZn6V%y^lw2d0q=oe=CR;iH8ly-O^)6fgzLspj1TR~AO1{Dmrd*-yquonU<T)N5VP212uE-Quh;2g-8%kES;37lI8f9dRtXo3k%2Nt^@SQr9!JXgR<HD0h&xwuJZBUSX|QC9At%Jr4>Zlb;e^vku|Zym-NLPljb=g`F8<>pTZEE>a4E4G2!kD&T*bO#AwBN#-uZzpEf9cl4hE%>8wTxrFwiX1Qn(x`q~jRQMCVRF4T%lBtkdB<OtO|57H}3U83<{MU3{p(I=a}-0+k$2E;;DE?jNLS2AG8y!y@%kNz$A93zGTA+51tbpw9HpCa)!1+e0)-jYG$Y%SSyF552MNNA_2OZ}VU6WmQyo<W-WVY&LDH_SC5;f|{eRG64XM?l7bUeGrDqZ(P}L9+4n7J0*qct}Zu{YPCGf<<1c}04wd-?&B8T0$G+d=2ou&ZykLl;=h$(;(;#OM@!LwWD&U@NRrVNdU<!|pFE<y18nCOK%t&X_36Cm!ixRZ+{zcCzLm-n3}Aszj)+v-p6b^z(n7EPHZIM4PIQ8S8*_=F;Gi#Ejm$03RSe>yZABIskcC_g)^N0f`o$B@Kn_HJ4#&+Cc}Im&4IIA8sT2f-<By-0LN@J_7Zl17LQR&_ZCN}%DwC(u012kWjxtg)Ld;?t58x(vK)GEe1Hyy(L{D<p#>moRwLnnNGU#G(q*k(=^3L!{0kgTLB*yYrFj$T;LUVb6Sgr<4;xWj6>UO1jC0rn|a5Ap}Km=MixBwoUd@GQ~wK3t_{|6{oX)7P9BF)QG2Fdw`*+@yS`QH3@O@7gL{NY?pHPfdnlhTNE^;{m0`D*2o7Pvw*IUz4)U6^nc-B9sX_bRjm!@_xcdVN<lCQ441LvwsZHxZd%B{wOd0Z__vrRUz)puiV$TG8XqORW)9f!sA+pz~E&N-(YLFVdk2C5Y5}*3G!p+jFpZ8|BInc5E^qgugElO&w4nh9(sGQ`R`SH;8<v#{q*#sI4X8++H)Pzv|mtV-D0m%eT8^lpjmkFPdd6o^oTwfhHiU<6ddTA1^pWx@3Gv5xQVWleJ$gPU!cq+VAES{VH8)KN>^xAelg2S?IR~gWk{f_w`NQuOep!gagrr$cwU9?Nue!O~$L|%pU0biCl-G=Nryaq~%e$o&)+R^8CR30({>3KMe*T3x2*mW6<E|uZEenEjiU|-vSuIKuS$?qQu&@r4RlX-YyiE;072m4zUB*$g%7yGpH{=x@%Bw_7alI*n1!ug4w0`^aa_*1IA|^wQElS+cz&Lo(bj}l!3m`Akn{vdAfdxJCk$IA}yB}MZ@7wW_aOrAsJ`%{1XHAUo%MWr|TmUHQ25i{N}vP4obre)T@!L3i~-;!HVHkO0_y66c!M(0R~TCkIcD_M;NwOms+?g<3;d>f$zPTSu)cf!jI6na@qZG-ZzDO^zT(g5NOL<UTC5+IXxw$|4H{+oV+?Y4Yme24}$&Hf-%+FEKep0Mg*o$5&E2(g`)QVVJ5ewmev1E+01&@oH7Io5(zOw@Jfcb4K)7u!#z=n;(OKLIe$MNicrPTVz9?vvp{`;b#1YE;a<vz$#hU&fc_qPAR@cFcS^qOB$SgssSG^BJWN&h0s;g70z5Gx<*cA!5CPi+5rl|uJNWpZ!$vs2z4xz;&Z;K${%Y7(=6a!FQA-Hx9EA~j^vC)+6Ow&)9$V6w{O6V|AM}N9M)0|Z?y4-fEA8>4kHe`{VEeoD31hY3i%LI$>_-P7-*DDid5h)cbCAB{3D+slpYT!X+^;gP|MpV$r5ET>^5sJP@*c})iR&}{CEriv>GotGhx64!NP*5;=xW6IKBW|uef|mO5ucEjA7%4bVPY{D3`W8z=bp*WQIE&dU0L<v&VitDS@tZf7Yel$Q&o$aE2nZSQhbK8O^B$y;7Axuv^a-ifflJF3T1Y7zWQOv>-UOKcVHw&8Wx)kD}-otfRuY*JCQ^~^1ih_5=i(w2Wsf^;n3Io&*24zk=BQY1rR0}gdsdQXy675AVlCm0mdK{UCRzV*YdfB@BNHaI!s7L>d?hFpLBFW3Ek<GAKxj@NTZa}A?yjk0tOBsoKIz(vVA^v7-xJs`=@gdy7&?HyEq-B?qxsf9{frF-;|JceBYDGC#ih*;%n+JM(OVy%1NKgC=!J$>c&pUGAy;p|70@?t5TMAmQytoB(zSYXq^^yrPwe#EMUM8B$0<GlF?-^6s5F5eCoyof)Cc9$>w9kMIL;TXNBn6xwytflVJ`SS))*GCc}n8b5?ymwYe!L!DWH&KE|c~;v~FZE*z51UpAbO^1J9y-)!$#dUWlAgt8zdt(6qDusW!%Rn2HB%se3s7GMw{xIqLD7=i~(05L*-HN(#i-TwlJ3lAQE5XvYS$}~+APt%3kqKB{q>>8*JbKUw`3LDj3!fZ&}A5A;oqZybWVM7)$K;4K!lxtLL1u9qACuejI8>JD-jx%d*0U%Kg$gtQ=T6)fjuea_=?l&<IrF_iZ4XNNLz`NBgMReiNuZV|RIi5GJJF#C5a3!Rtrtrac5I<!e1}-pB?0gL`se`XGUKPbSKRWkZd{P4@@Dl_=`23QmZup_zolXba5i1?ld<@pY*(^AfLp6?tRCOqu&{7h$MpPy<VJZVC;vy3fQ8^w7(DAHcSzZP!Q?H9bQr#B86KvKn2n}nELg7@nshdl>r9%5%;ab^vkces}Q58!bOw-3<0Y?(h*FE?iG*Bh9{T659qMS2`avwUbeldPVweqbaWUWQz*TVzR#-+HStk|Uqt*6j}vao;@UcT*SY`M`VpbATd=J>RQ1;5^(l3!mzI9*q}lqgC_VUXs_+KWH!?Sc`y=G3`DsUF0jDzm7n!J3UvHlI7bnn-m0T(EzIs%R>j`l;|<EP;IBJ}{Z5hw0o8doAhPgfsd^o1+l(2Xd8=_-8LL2h9wzK=YZ?cKqE5&mR}qGiY~<{@JH|*(=qHmGIAGvs)ZUzw+9}yxG2&Slq`JEHog&Lg)hXhp7X?j?`jUE5-hkE-I#(*4vFwQEzpv63;m~1m7)&?lFA7W=#m&1;@h6GCh)v_AR(2|645BvD7wCS6R40%`hF-gg_gM<y={6I~kT(OoBOVfv#p$^{kT?K8u}fmIdlySiH`8r*{YAck+0`KDEvC!Og(VOb|PDFgW7XtY6HJiNs=fng78?Wjkfkx-6nuJRP;rsuqrL_H^1f+Hjt5HWucoZSrkmzNpbfnuc9SL>?jxDq9i<w5b*fL?eP(du8?UEDRY20!37YmW6gB#1xc%IHzl6lt1pui~aHQo6W*TIpf?UcR%@ZnV{6q{g^99y|US==nM}`_Rz7*&zk{Tstrhxh-#ZeAE~XTuoq=5oDTX`dqhN2u%ZYN9Kk{aC<4<fpJg*m78x(Q3jWEakDH&5gp2}R@3=G?0j|rXQfmc+(=5@xGW#6lxiD7-#!{ExB|R&$I=YF89;_MiAzcvf`$heV?|xeE)cYM7(Wh4r1yAT%+AZkZla{60A=I&g-qU#gai8KI!Jf=Ua3-_isntTJUaX~c7G!xU>cX(6x-u*n&r3IBd|-GrCQQQWv_4TQCi7Jm3j-7KBu(ST_uy<A-_L#uA#_em5{V5PgUpr@>_r}IPBz&9ao;cB!{+QqCGHMBWkY6DOg;(Y%bzWF#KCv40izNO5~cj7Gq%TW5K17=MM&pIrypNr#&#!ZcocJ>v17~k_!`3b@7urOu}LEk%;6)iC0N7vRQ`M_fetW2U7OKG_jcXg9>O*;NW><jC6LAleA&`H8j(|C@F9dAzr_ePvFXs?t>3qFG)4$)fKZCL%Z9HTuo;>C^hqpE_%GtR`Ezi-*B*zk`kBvNyRR5yu0a|$7z}|9gIzHfG8hKAd?ip1z#*wlyFc~i(mSwW-Y|2tfw)LgOI)Rmov@|UyGzwg-REXUJ-O*cS$j!}ir&>y&C!BGluoyJImNs1Up9BWCMl*UJFJC|sa!9UP6X*e8V8M+rad%Oa^Nez1_ibV8wv)sO+cASw^G&ei@GWW=2}Xpdd)&r6G{;zPSk5rj>|uk#HY3f3!>$I7Z;Va@3n#^mHq1R&f8C7;;OtVF|pB_@avk<RLq)zJ$;%ce4&^tcq=ZIX<BM(2zcynCgzqNSE61n6TTa{cJb%&VfcJ_mz!6@f&pQt)4bYPj=eSyig%4cHV5iLNKpdTuL3+?l{Nw|H7%gGK82mKFG{?C*xWSss}|K_C!XfD0Z@Pgqy{)z<sslMf#CZ5vZy%Zt?)F3Dz)PP?qF2b${N;@vkDD7mJ8R;Nl_dxQz+Lb;;1FZl&74NGMtDLwKi!r8s_OSQwL+>3C@r0AtI=%8c76@>QyOR31GpgA=Xd?2>ooXVCig-M*CP&5owDc)mFTlp{j<|JsD+Ws7(K6+(OljE4c2ioztS2a^VTyj~Mn^4Ta-*L`ju-Crk=Df{0W|n=%yfauVEH)-^*BJL{@NxugrKCl$&;U0#7Gw0TFiPDX|BP|aA2OJY@`6G5gq!&aB}<B<dtIH>`0J$QpO!Gnj7z|znlSn5M@0zVY5awP6EAV46&TFD{0|3`d_4HV_s*A3zUySZ>UoJ>aIaNe6teWLp({JleGfSVNXHGkRSxAf4yix(2Wp#^m8H~*q>dCt8_;xIp~qbk}Okl-pfjHbyXm*u=r@K&2u-}|r9Q}AO7D`FKD71iY$tZJxt8(_Z}>cc6RQsG&63l_seYQUxhTS{HavKF$a77a-7neAfV-VMC}&ShDaWjjd~h()!osvBEraJBp2-7NR6q>L}xs<<lJT1BUYVDm6LRS`K?D>htBC>wRfZx1IZI@DfG8k?i}MS(Ys!kd0Z`JUQ-3>b^4Q}<N6?bbrSDpZlGb}2|PCySQ1y0D_^!dfchs`j!#G2`)6b$O-n?OB_#tZnb|wWTO&RTxjSRrS|5=b}^k?Lw8Y22fE}1TV|M_>PubeX5q(YpZqn)Lc~M8aM7GF;o|N?aRvgWHioV5Zo$8cUSv$S=M}9ukO0;SZSokweQ-f(L8o7Si4O_T^co$aUgs);^qBJ@TgYX9+Mg^h++-y4QYSFvM3OT(-=TdA}BB%C@>r*tU-H!hw(KM%J$vdV{@1A@2x&WB;ZUsR_?%hBG6#PY~EK9xGC&(|Jq|bFz%Ebqx34e)Fs8~PN#lQm4fPZ<712NmVy*|lcZ&rHj*Mq%CZQvQ8%ho8x*iaBAM``&$jy6YQ@{SNpHBWz0(TH>-U=T6G<4sZwu~)v+HW5AgYr#VfKlnO79)0RP|6`)TCka?taiUsdsYxHu?5aJGoH715!urlNQ~DGx6yTT+5nqDo9kuL58YP$0)T5Q3TYKHffIR=31-7XA@D-9EZbT<IstqJ-9q%8YGe`$xLy9d|jb|1m9<p7DX2a4>lN+h6se0qp24Y(yp~%H9U0LDg}+o@P(_(C2Eyrw=fUPLw%q!O5_dt14B{Rs#N@{vssQ>?qAYZ*D;w&V>KvXOcc{pLykV!u|Kwx&$&4}82s&;QWsr>(A_2PWB-)Qb_o4Jh?}n8Y<S2w3Zaj7WWIi%?&(Jf46m-JRQRc>0RRL50JA^<92^`81mb8k7Nuz(3E~F?VhB>oPDM$Bm5?+ARS?TaMj2)pATS^WgV6v0^l70>3b%MHe~rg)m?aZD#1q|9Un9R2O<us&@CBiI8W2M;^Yl7p)=`4N0o6-h>(YiiMRSW^@9EeTQ+T9&b8{GVjDgmJs)tLH2t)9IdKj5Kq7lbOHWx^e*(YBVJ<kKv{rwlxsNCl0wZ|U?0N53G9hvJx<J2R;2yHZ-VoR0{+7NkitINawYHpys-rrzba1*@Wgg%1(x+Mleg_W1Hu=H$#6LJ~`i|2`o(i48lmY@Fem{IOvUnB8Nls9qjml*rQ`33nw3KO$xaT41Bw0G4y*f}*Gcx#pzemF53ngIbak^K7XP$K0yw`-uE{JBWA-Iqlmc-0czM34z3{nGq<)0h@rvAi3xT%GHA>x>ttdhJ-Bn5Q|rVCm+%0}Q}lv2{qBh~E`6epoV~`hstZY^LDMw!u&_Rg3n<4}O(ugkxj*>I#usUtPUS$CzJqXD%YBCw^QSSlaU(0;WWxD`~(cUzDv(JX)b}Wld~va}*F^7|;9KDu8ll3rxI!z8m!~$r+XLd!0sN@nPC-J+TEu>5m(bLiVmKcm>A;h8YpZe7u|^s0+nwFexHBwf=ji1fqTnW2nOcHF4V3c}I_7CVTbKs4Z$u;4o!)k|^1Hy4oTLg>L}xSC8_MxU@W}Tg#oK$*`ef_wKAHNs8M}hHkL88z!_W<Rp8dBopB)03#b!@av>Lc{7M+KrJErwCkdN{1*W=xw6FaVGG8&lOt*kjM2L8c)En<sbVsu>eN3T17Z?*<+u_Y(m0itSBTyh50Y9|M<P#-8!4t|!j~u&HDFy>2RMmkMI0J(loTq)ngTmaNqBa6NZ97nm>f4=a-0C<)hfQ=Aa+rXsR{w-0M8POn)(Z<P>$&UnV*kJFKJVn8?_4|2gB@Dgk}G-v@=DAH9kToQ%I$1_l3s&IZpnBq>FAYR_SCrMx-CR=MHzIw5{0G<MRnG5i$f0bZ5EMPydE8tiV8snpY#qY#SOdfBFO$cwX+ztSfPhtZXqSL4m5b0zlvfiPJ!kwC24#<6~+_M}wfy(<#Xs2YfxU6jkBCnowYV3BZ0S5(|&i?CAgmvKjsiFwv!F8Rt>{e;N2>pVf4|vnSAu3NBhU-I}ksihM;FG;ah3ZnZQqEdqnfte)QL^p1Ew1Gh_Cn_-iG_{bt1G%uj>Txv5s)D-Sq7vW|7f$_JqqJH%$k=PVZxFI}2m0H&An8q~ea?n5`ti=Tz$(&#p^SAdsbcr;+fjOi%n%MCUQzCL9Tn?%re0MzblNC&bd?izB)?l>T=QhJOd5+!w7C2w7;e3*N;1|${vwTYO>iydUl+>>?a}QlA{~Vx_R)sTYJB5Ebs+UQi4ZV@YE9NVfWpLKOItWXbBx(+<?X!|6rG^$OWCp$k22T&z*A*L6Bq)iI{S-W+HNXLYqM?~CHEsqesyT!>>h2PF6k+Gw5a8Y<g3rKvGy}b`r?b{2aoixKLdGfk{<f~qoDitpKef+M?QHqlxuCDgD8h>ra6v?17HqF7mq%7B4SIy`ZJxq?nLU@QmR^MFXm3w=oW20k`uhwyhB8k9({1j5QDPz$aCozg8<@u~rXfwLx{6FaSsP<wqA?>{Wqld43he^Ugz#cmS_%~{mRvW5aMqe2xhl7+m}M$FOp|U4OV<(yQfz<0v-FSxJEl0GS+aF9x~#Qc-zudS+JKc0-c_OwWfB<yLaig1<U^d?HHAhhzzlQYzxZzhkK~&p)BY7r$@-*b)P7Ehdx-9s4ZdCrJwde}T0)hzArw}6>P9em!!H-3SgwQ?G5sErS^%SKfSMZUcDUZ#N&Ddv>}!P)_H`*`R2U`bvq_!Zcrq4Iirs`sco|^-&dN~SNXjAG3P{>aoyD4k%fLaov(;EgkinVP9K(32bm~iqGE&<p-(PN2*<hiuVXd-#%+O*skyl4fwMq<%)3jXrIRrqfNn+Aqh@qV|U8>Wf%t4#gYI28?N9wEx`Ox;lze8@+L%{T*K)adpqP-*d?ZQONi#9OZjRPg?q1bo8vDVmRO|qlEhW0gy@?+yd<5&~7NT|*@=itS;0#GIk@DCEBEVqz^*!7B#hx>gjgf2PL>EH{*&ZA~3UdFZ-=3xDl;T24OG6J99{iz`bwXH~4*+m+!30(P~aB6^595x%bUD#C8G`55<PN}T2tB?m4doVj)UTN%a3%ctLH=oS3P7l!I2wpP9An~q_KsY2o^kSG}vDs;R?Tzohgo0KN1hSSKGUP5>r248g;gR|pz?1D7mkCZXU+p2FbhOw+);cA-|AUCbKnKH?_6|{-hDD`$DfL!Wv#6`X6)p5DhfR1tGu4@SC5?9EfVS)M@#t1z4JvUrL&j?S<N(~G_mY{`{-*^wsM*t}cHEan()67<eLD~XFNmQBp;wVArr|!qQ%4Q|kHutcw}g4!#6!b-Q03hyK%n6DT}bo0OgUGg>c<;aTceCT(QoJ3{UET>XGukDqCvPHk_eL!YTUdK4R*p2_t^-=srWW=kb-#^;nPe2mM}d48p*|SbsD^Vz2a@^!MqkBJL7vGLHq{0@1HQS0U)=Bq?>~?jhjkN4z1{;SzU2haIT&pd&0w6QV$M?NjOP+lO!L|GApdy>;ej*y@Bp2?zM+nIEr@fXxMY1Hl^!Rv<UiBMC-a>8B0v{`4&Nza_~A>1J$hS>5=KZu+Mo>?p08RUAc*bGtkx|Bhc)5?lb7*11_wQie-{(BV24)dKR32-pB$N=Ecv&m0_)FiYFi6qQakH5ejj=fIxr&&O*u$>n7CTi|qTRmeeM7$(6mvRCIox$UkB86<Y`ihYf2s`=j&EJ=?R@y+!`CUL?VA6T+Y2OO^u~)<p;V*1mNEp&BU)qQ7H@8u^j0W=^!<(8Cl*Ex6VS3d-VP0!PMl9bkuFfUi&B=&MJ)dhdJ6{AJESdz1WQQj+e_0ecTf<OASh92d|XhoHJ(5CIQ0<Ma^}$PK1et7tBMf^NkRv-t+=Cau0{VZlF>SCQ)6QgW-RoBS06qOUtLPU#&piUGCYhT|fB`C>AJ&bzO{tMs-mMt~G)mnVIqea*`MrXM6cvf*5cL(@od^A)<I$CPL_#xEeou_z~G5gLX5Eo9;cx>5^da8($7NYv7Kh-yYR*}2Xb18gB17qe}*)k}tVv#Z-qgD|6!{$<cU6E7DD(|aRhYEVw-j=~XjXibD`MW1JgUlA4)h|?gJq08v=3H`xHSKL`r6(owL6Cp;l$t@#+O(yIlQFwJBqR^6d!-NM&*u0joe>|149oV9grRabIdL?SDt8;94l%kXjyxQ-_b!(W3*hwMgvGab(PXfEodo{cJ1c`85;84VhMtGGK`_%gS>;g7wHP*g}wL=pK91tiOV9QF5%)_vCQlWLUCR@Eb>>)VVS$^_{Pg)yQ!hmAcmaoxlMIt11=?v74O?W0U*_U<Ua^va-x4>*1F9O0YbdFMt0Lt6mn1|VLW2kfq&69E*-^!VV0b*FX%}QiXc5{dEUt8lC7@{7E<(-?uI+*?69dT`+_B%qN-3y^7SmbU_910H?sSw|R3Xi|Kv`#$2NCeII*o!BiV(W9)_MY+O#=)WtoXA78M?PeFs}q(x#Y!PrGdh^eSv3zq>_cxVA_s`tz+cF|`k~N+HzjP&E!a$T@p)8syWi=+o<R2T;zff+=b3Fg+34M=vS=3RXeb)oQ3OxMp3h-nW#<_+N6%g*#0BGZ#4}j{;dMwoB?jKT^F4kT$|+etCghx_YJUF1bXNBf5fgrIJL!lX=}1#criDt*<HGry8j3{aiM?thp*Ba^L7~WI7SZN`k+h8M5tW8(16;0Sq1;T1LON|$q0cLx5}0JqG`8=A7>dPF$BOFPVhEds(*BUwSY9C$kv2>dA4?p&l<ZDZjfKW#v~uB+himW6lsE5lbZOG^0?7QUPFpJ*A{d=4ZIG!;bwW+I16HtmHUmaSO>@MRb?PG7Yvb&46@~x?81|8-8ktvt<Q*0z!q+L06DO6O0r7BeIDasKlis=%WsnbFI*V>^{ps>!1;9)g3gRV-1=$qd3i4ESAsZiaXu|=;;xj)6sUgVn_%MJS|H}@>3ajvDqrU>J5u{f1@?wLcdxtk<{JE<=3<MWqSJ=pX;m_=}0BPh7+||v^t`oCO6UC)0pNX`!f{a@*c2Cc+hv^j7JB0Z``619S`oMeVfzfiX8-Sp6mLaWx%AVPIB)|`))G<((M9W?upv_%igkp$}gR*7vmplZ?c;3dz+vKK7BoP5)TCY9_ylp(ze$qK52W>xv^}aqRFS0BLGbB^fsLJWp!=W`<*|P>!Ywly2DXo&AN_28p7MF!l8(h`skIh3AfGHzC0Gp@2(GB0eiq+QtMo36d`R&km>*6C(1j(1Vy)H5AcBSPxa+SK~c-K|o*MQy4b;y+pJe=F2k&sKb$TL$rS!E$gQIazGi%4;3(Dd#}MDK^0*i0kF$&d&o=(7HQa}NiDt!e}L(ABS<E5X&TU;yj}IU{hCT<PO{V^Rw@YuEPA%^4D8AS*P)tN~}LCfWg3Y>t2Mpu$sH;Udvw8C?Pi|3kq-dWy>qTOimFi_6U-dZ0HQ4$H?qVkw^ikUl^S{1F2$5LdwwW`J;GO1R`-WXE}Jw5er9RJ?>1NeRH*rA@Ql<@Zss)~UGeby)n6wsfDoN}I(Edz$zO6N*EZPhVG}PSGg4)7=Ex;^x<Vh*+nrKB`L?$9Uy?c(erTCF@>cm{$6!E5m1^B4jYQFv|YR9Zdp<SVi_)TDfmIp_-k3;<*%hMrl<L7q3VqN_-mZ&Uz>w6b$Q1k>&QR^D&2<>bwg`0{7w`Y)O$}-!Lc~K0e9rKCS8v(SB-}1`eRZsv?kOyS9yswT*B6c!J%AXZ-FD&Cv4JsgWl2{YN{GMLT}qy+s6|EbL<QiuA!X8A5KhjnJQ+e30j0q`eYG7IHFD!+Klj<>9INZu?OMM1in?gu2}Vf^OMJ+*@<kP%?rIiREM*+%Wq#Q1Iab;^44GW6jBUklFynr;CxH1&ePH@E<p|`gsZ13u9T}Q|XUzIK8T9@{D{QEo9~@4&xB!N~6{Tz-WPXZA0wQbB}TZ8rC<7{)k*>-fVW+7Vj0p$Cti9afCd*ASxG+(gj$VOgUBDO*lo$yolaSP>UD|3~_q8uJoGhqZkIL0+}@NkPj6{g^W(WW%6gwk3xk5i-pR~dEMFP4fAi+2oa1DV0`!Iwf)y)Sil1b34=2Cl9WHRk0(b9@Qh<+&|v&udwVMN_{u?F*TG@-Zjg7oK^*w#Yc(n%sP@=P8}vHzEYLwB+)TFa4z+HkK}$eK0ZAn8Eeek~Kpo?K?wN_|8Dm(lp7`lbN7fyKE)ly^!zkSl=hq~;l0Z+qYoibz2sD-cUTT89TWXjks~5iBOV$0mjXoaEiZ{|UEuG-958nZ;RC(Kx)}p0W!KQ&8Pp|3@NIL;}`u@d|Fq!7!#M%fVp-=MASRg35awAw9kA^c61`QnrP-;7ZPF1ZXxdnP~6};vBc1%b++ZYvzujrbKp*V%-ppHX37n)P0O8(foV1-4KVm^;;!Nke!%m>huBugEH7_h^~kp}P%kyx)QJ-;arP)x;#DnOKE6)_V{u94JqGjS-z`Il&GtOwGA3rHwPYC7m<@mV^3LB3{j9Xy9PM3j7s_*cuuBAuv3CBL0fj*Q*b1M!d4?YQBt@|gk3ye9UFe75C%=xtKmQknD9@I(<6ntuZABH{F#*gYxG9HkV1t6&|;VGmPqr3Irm$1?2Oz(>*;wl%B{@(=GBbsC2ZpKWLZs43%2>c%|ev|3;RM{B`^1U>|QmHn3ocQ)nDVlkSE)vRQRkTZe}26YBi^h0j|QgJ76+!8CTJvx8Yk|8dARN7~k`NI#WQe4*UsTTD6DysIdNFAy3OllZWe2(^;G#|IcNGA!_E+%|$9i3||LsybNwJJ`D9a<XSC9Iw^XwY+x>}oWvjI9PM-I9@53LM}9<E8A<rVE|uT7F0?U75M(rChO|j!(6qk|>lf`HX9t3e!$ZLxk1UJ6MGEOs|H!2-{m>>)I2CrW-981WZy2nrZk^1#uww*wRE^`nh>JEQw<PNZhkVOC#11fD>;;Jvz8nH9n-RWOfs=qWePB_b~%|Bn=uZK23RjE^Nae<To^3Nxeh8;{mFNsTk=7oMlDgj#}>c;6~`5+(NmGFPwq1A0`@VSk0=rZH9QS=__IJ^zaW5bP3&W!uqSZ>Z}U6NogiKB+k$P0AwN3v4dCg5QjaGSv{R`k>;4M3L9CKk7@T^od`oqfpi5kH?Yzoq4vudKGKm*O5fJNqcEo{2(n<5-W|0WXo|$r(0&_%OVp{0Ip&s)HEefHmT9>L>7oO(yFpS#stBztc!gPO#RIGo`^Na6<Ngo~azC9U#w(bLWr4xeKTjedVpMDKA2b+DeampXR!xq$tIr6}P1E`ygH#~nLbJZj@D}!%=2u|()Q!eKP$nz14Ca$J5^aqam`QOMVli7~vQ~#_h%;OY!QsB+JAZx161mBA5<WHk0R^@X>1@SY)3%EPZTk{#v4?s1-NK3?H;@R@L?mnI&)wX{Wm&Rd<RrpM*&dCvpLwC4IYlv`#2mF>7=tHh_<g7Pm;39&!uu62reWpqBHQ5OHlBMo@uhf0NX|Aj2&UKHs1w)qTI^H>iV8OC+kW05ZzI?nOb-rxtG5=&^xWc^jPU2ywVX)wtW)>dqg2)v)YwIm>bu-@8+7fRtz3EB-F*guQ30=QuuHm5bbLYVrS<PM(U{RBF4hi3*yiV_7|~I8__b?H7oPS)UT(GW{l~LXG;i=NqlE``<KL1y;T1tbvJzfX8)OF5g*moiqb&F#zM&~F76^KwWm(YifrQ@h60LWDKexCkyeSD$hLwFnW=5lcl;b4LI3Tq`#!>!ojextDdhy4Pk(cdb!7sU}dCgdkgO6;@6S#U|;)F#nYWF-NO%|lCu}}-AR)<wU>>e<*x@&kM0*BS;?zMtqfAxL4WdmJ$=FTnsA9l&D!ZC4;Z9u*-eCnnZ2=NSO9mYg4#*G-Gw(JWv-~A*N@Se`NDCAfhGD4kj{dSw&;Y^ZK<v}nTK}#^=7Se@k?Eau5GC(4twfT#wKh>zEj3CUu)NcsOF?eYs(uaWKm3RT#*De<E{?CRd^~-o=bccHjEF>5qMZi^D92>wkVQ4B*9XQPGc`fHaBoE_n_In>4v!?@*di4s=x8mODt`4R#2j%Q_PW-m8X5oh+N^mW<AU1>l9&L6<Qv*MN1o~2N8xB|}Z!NJf0dMMcK*{z5CoQxMq^rG<xAjI=1H$wCBS{tFM9~+^^9Ou<Za-7K)wc*3;cn#k5Vq73dbbFA?(b?XDv;9$<0tD%&=&x7vQzeK2a;zTp6(IrsQo+z#V2N%V*BYuXZ<?#1+mWxcneH@5AmWJUrt~DaYCw4sYXo~;*JD3*1l;=j~uuquMoT_>RQ>SafitqggfkpMi<2OQhw{;g-ItTd8JYvR+#-57=oxY50PLX$qDj64aq0bp<6-S_@_|1lvVEc5|O{(+3^rpI_WF`pN(tYU_pF=5RaAL|7*q;D}F<x2BTU>^UPzag1#*;z^)`fn>H%imds_RX1G5LVpYn*N-8)Fn;;WUzDz-<LHnjRmNw6Gl4kI)NI(Ygrr8c+$7G9ooecbm)GyTriEQ!eX(6Lnnrl^QT-=OdOpEncHCQb1ull#Jpoi8Zu^VD5SCAZ!H1%-EG8dt;yis_Fw~$YlqbQwxmU+suuYp|Flt3VFavMx^!Y_jNSacpC>1*6Nc2D^exYh1U!@2>3g$TfHT&W$>9o#~%O|c@FeMLmA!3mD|Crga^$pZrfYHS`&EnrX{0atD<yHuD8OO@y&0TK<n#m#g;I;|FROW!Ov4Zu<?;Z?^n0e;X0v0zfc+T=GBwrs!$nxnC=Rugqm)l1~lkh*~zSR4zw@mV0oi#6~?Sm<Y0Tcp&8yM;%Mjv?)<Un1u5;Dr_6xy*pmjn5KG_H`&>_8Pk&7vn0$9WM&o(6E$}sU|T-!d2=eUw0Yy7(=PXe;z$f{&|fUZYy9mL^XLo?1M3=cXrehJm<qzTyg>txbGqWFv>$wpgOJ7#8K)xC|g0#ySCQcB{vBg2i#;?ZB*Ny?^{k8*i()dJ|>v19Gv!8q0^K-rO#YBN!Nvx<(AD}J`I63(uJxP<L}d{37S7C*T;}%4n)}v$UrS$ysJ0x#Y4;^gsb&H3fjbh?44Zqb7J)Ypg9CYrdjs9CFi@S&-gDB+F%f|&q(GBJ@ZwVgL02}^RyK`NYNsDLWxG9Tr|AvLl>}72a<n8R$7}XPyn`-w2Pm;*gZ*#HiWu2DWjTNbEkgh+H9TDy0oj@%qZVLzzBv^r#1b&i-9c4yuMDFgwEk1fhv%;`UtM}pzoEYDmb+cb0z3dF+kV8v58>5=tE7Ti~C2}cC)M_;G2~EG^YVdUK$4+pmYbFo?oHDrqt3CibcoHikS~4sk>voDvs#gf)W0BWvHRc9)<xZenDyE#vCa$P;oz#5G#Q#Zh4mbtN=g`Nf*83gz>+fG4jGF+TDC{mKu9u!QY5Y4T$qO?Z-{x#<~Fg{Ti03hM$XSCW(gWs3iJPT#LnfgRE%t4nn}YV;fpvPQp`!wAVVTjZS;sm|zC~C{G=*b1?Fe;BdAv_7>xl&R4%i7q}d_n;9Mk!$<*i@Xd!}LG~NMono{fU!2mP7HwtY2fj?!Yg8tFl#=he-?s!k`Cm^g3(p7Nxk{+OSJI_h$2e-}wXx=O1j}IFqtcB!#{PjkR*@OO!jY|1!ID}*Hm2#I&-#9ozxvE6n+I)o#>#S5ekj|qlNiK!8)CTfodFo(5E%lK$#7jTAsqhR&yqTW&qgWTrxt+!QM>EMYRhvbhTv@tiNDi3(;$zsxj+@eBsB3q?2l*zAfCTUD--GCv-i~)6?MbEfe#nM`})RpOw3lz?kMSAnihFEo3+^*S%NuSOblIYqpwp*@=vYz{b+N(0RTaLv>1`3#v_65!D#6-O(d8U`k^r#KxxCHanc$~N+;mMvpXC6^Cr5>hgXCna)SyrsY?^`NNJ#%$S6WhQoDljnSX09LYGp&b=2S+ypjrKz{t;5dSETzt%{Rw>}=Qvon^gD8dHR>-qhjs1a9vEmX7)1xGt`CK?M|HUu9C^oAq5sm%Io^1s|awp#n~QCVh1rQZ;zh7#H?-ig3ne9!L;6Hn9hfM4R;-Vtv_zsXO^|MXunISg9F2&zmmV*Xa%&45iuJpsd^IZh`eGi?Q|Scm$SJqvPdh=iy^Z?@d?D9U`I~OOJ_lv<U`M8=6&yFW|)42@EuN(y73I=Mc;e7I{%5V7cQ-?X16Ci94$D+XqKWU6vh7wl@ad=B7Hq9{5bJ$8v{u3}{sb)6ZvlZd^2dnInYDnQJdCA1(;psNxKVwWZznSle1dwEWj(buBoK(sSAluRE5j`nzSYqYBw0-f*1fF&n%YFitZ>&14&=yKgw&B4Dw5lVqx{1}0va(iEH82McqF8b-{@co75axETD<H=JiZ?7+<MxuM2G^9+!HvELthJ6|-3T2tgO+PM{AA~YX8MQxJXd6x1Gx|8DLm@WxOv<{sES2W3U$WL4^o@efsbkc&USvOa9I%LWm=k|175ibnd$$jO}&?{>^gGz4yHMs;SGQi#1F(k9JNG&-W?)nc=5T56OY>Ke7z%ibq*JG3n-!AkugGyQmnGy(QYzc$061DOnv2uKuvy4kU9eiS4b!QSE*FzWPk%x|MYd;VX4<dBwPQS-_>pBfgHa*Jsif52R>@)D%gq(uoE6|N_MtqT=Be52*Jq8Fz;6l{3(Di!Y;s#$r7+clUS0#1#-3db!{AwWnO|kIeS+=_0kmgab{V$YEo7zXZzw3jx&wMW_Z8k(*+fTVrw(3suzs?V7kcw_>64u9ZJ8aBcqhNvM!|S*(mH_uX(h&#}+4q|$tJg4gFs%{8CsQ5y>nQAZ&>J!i)IE29B=Us6`(1$<d9jlxx`j_)elEcho7&8oeYENk9*u<?;bz0>Tm8H9DTnkQ%+rmn&bhvx42y-oVX%^Z{?EeX(*nwz=C6mSu5V37Vm82vhe-~$qt%Aqz|5hri4=wo0;UiU+V%(E=tu1*@aLskol0_%&SzMloV805uW>LX;xCT2Zb=bHKmcSD&`8#Qf-M=AMrWS)Q1Eo4PieN;$0B-cD!WB|0hfd2i(IO#!*EF_D!(H*+POT+$7MHYQiLVYy(n68(qo#ANLh`Hp0}_jkyiI84SwjbA%>wN@(#1?*vc;PsZ}_J#=Ot==6JWa7B~)J;kEuV1A~pz`F6^W9JOwCKL<}Bw}2;+VY;knN+r$t9eq>l=0>J8Plg@}KmI|4S`;sp3l9cq&cFN^a1QD+es*i-Q$5A&XO8y%RnkQXDw?Ew*mRQ}#^XtbQV5^T#%m^1O7kM%<ob*x_XzX}kZv?*_wyX_eME=15G$N=q9lZZ-2@w!Du$?GJe*+!p8X5;P16tXbUqlhj{O|_(SNYZ;V9F>(DsvcY)h8*o$`hb^{kuq2pPAlx8D*<Yf%WA6DxJJJPJ|R9K6nbqCo=Ih}RPmCRLJ7+MRqvSufC32r$6_qktO2`;5rLfB6Sey%VBH88G&lzd*QQrXoH#?z}ex3%mr>W^(2B3H+R$)Lx0ofP$ZEqeXodLxYhiiNV&;ulv}>0niFN%V>JiHr@BrkIQQ0MyS9aw%}5pFTvQD_C4P-f7GrAYehQNxD=3u@<z>{|A1o~(7vzS#{oiIaG)?PT@0YYYb!}?O$md50!3q5TlwtzVc4c$gUazxl);#k7k-6qNxjc#>?(UjjOFF5B+9|otxgusFXM0sE>qJyiD;X9)%53J7>GKgXA&}vpWAgsdiGT}Air+v1mQgrecif{;>`G_jsA5G)Tdow==h4k@Hy0ZJ2ZTW^Xic;(nSru6wpa@XB8?7D_sg?_sUzav4S$F?V$7-d0oqhLM@%HRjM&G?FoB<tq2bv(GocsCFz?Nax$+T2MWEOVjQUYH-ps8)o({88ybJe)@$n}n>M!A{|(Nq5LQpF^1MPiE*cZvAhRr-NjN=ViXb%9)TxoUID{q}L;aNk-Qi56T8nf<QHQIK0^l!myOCg%AR<9FtC!|aGFY#6E3oiB$+3BcWE>wrF$17xm8V{&L!xH-iY8ET@$OJgnm8Hvd1Xx!U;zjGTgd?2hRG!;?n3+1`SGiMIKcYD&>o=uSV`iKZ+a7Z;4lCYU}M`eC4rBGMpps6ckHmOF~A0wV@(jE)U+$&uCoFw%1ipE=z&i4zn07R^T{Sfa9}(RNj;IHoKQBbe`p)Z)t$Hb^;qB*!G1f2(lHY`P-m)toZAw7FwqbS8>Fb1F-%A)Gt&r4KueO6!FJzt4HtR)Q>bie^>jVHUB{=2ycHoB<27Ew`xlL+6U<#Dv)1TBmHt!I@DkZ7lbE0ox>w!?PwX^%OGU-u;Vr}zh(pNfs|G?4WvF(z+Z7}`B^2hfx#NA8l_M~mS$%DK6;Lrh+(Hz;5D|d{w{z-8MOOYK0HPLkS4@^{)`8$<dR1{mr%3d~>^%O1cAj0GI_w04|6r*lU1nZ80$HJz<72@^<ThCuz2d0jAeN*z0%borg^p{{<j<D~Fr_FtGGv5?@2m(lgOQ^h8MxsX1;4TIxY2!;<bfKIAxFFs?yQPCP-<RKoCLrU0wR7GqAm+dVa}-)S&UYZU1(d#XyY*%8qh*pX*?vjv6wfq%a`nJx}5z=HZu>jU+<v2s8g2}4PQq5;z!aI>rq{HNs=7(*8h;#{$9c~#~gQ?vqy_U()KuZXbICiihMc1BrF0tyuX5cOoVs@x*D~tkny<jOU2K<r0~Szd>zkNRxYM&I9bPW_9&v!S=ZAZZJ7xW{=(fVjT2{e`#p@+5n~BWLL1`#ph-$kTyTM+>d$3T?zko4!d(Mre=fb$a@>DNpqnCghQh`?SDhtcoP8JC-nkCYr-DG(7$?t638mq2G?H?Zd{cHIPalk`GCIZA===_0wHrGJWG-9Q63|4VMoWaKDN(SlqHQ@dB;r5e(l2Z104V-{NJZG8AhGQm)dfi>KMisO2lKRit9}FeAvCJYmQw;GcTF9g1IF$g#JLHSHwPvkj~9tric8k9>bE<DIbWm2L1v7>6K{5Kk@?T9XEtvE{Yo=3-#H6202e=$5ablCZ)7-|?FK%sr?>E^Sl2LeI2JX^^bNEISgiw)PfR>l)NiM`dn%@d{?VDWOa}6kR{N|l_36!o;g`Rb4ok&?Yp<@^sYPX?js0`~-!=~iuBtyk!%r1W16Eg)FGdg6c{Es0raaLQ@mgCUO@zb7wgN$wWb2OtftFJbyF+u~wD|*bw}Rz>Bz+u{4;+Gpv=bt-a$Re_%53afs>-j>byQ%Ocg6AS9&4w7X3aJu8c?t$pzE=^7IeiY)@lt}+OaZl5y__s`IP}l&YQHbf)EU_NfHwi`yL_YHPy8Gpj#!3XK8GoCXNDt9Wa0gi?%6GVB1oFDu72TH4rFTB&iCaWeT^n;(MXox#Ty1#k&}Xt#A)&mP_Q&nLqeUJ70z0vBr`ZEdR^qp&4E?TmfX0+w)zRn=u6wQFxIrSPOkV3`a=A99BSazWj+wjy=rhsgPlggjxO^7j%K2rNtj5lBpXjh%BCOt&KJZHv3N}IJb;6!m>mBGqtS>%+TA|^TbTiY>G-m6EylUYxIY@!Yqe6=;!Sz*2kDh0`BE9Cwqk@d<+qLHxc;7k5(wYEU`95qxS6}A^ss~4dWg>e9gba2EXy&57DU}0T%I!V#IyTU@-i!3x(}KZPwwa3Ekk<l1Ui=g3+xT`<BLq;f-%BxqH|N8P>I5CaRSbXVd8%<0DWhc=njR=95Y!hffGCmvEw@nN+NacWqB3Z0+KpRSnRJPGfu`;HZ7FXiOFpE@OgpYf0lxD+(CXB;Cb_`aOF>`}Rk22Lwc>cHMgO62x>T&BXl)QnE3+5@Eo~Hjic5c>@mAo<R-M{2O1)9mJ4_lx%IfB{6r18jutJ;q8P%MEIRBc@{dSQ!Q84X^k_4!_W<J5=&83EhbHe2;+r{t2?o3o0CR3m&PSP4Va~V5JE2nfEkKewx$ufjd(J1OnK2~*L*kn>Kb_08h9-9&5W#=VyWM)N~Me$l|XQ}QaWz6UQVA-cdpiYc-@jJX6o(%?yMEvkc9BetSyvKCphUSsuZ*l@KXEfw}X~q@1Uk`m*5aN*Az7Y6^CapD$sRuL4o5B=xH%%fbSMZ!rPgYM{HV|Z(oJjWOsray1yuPOTzgd-$<k;v=dD+jD3k^@n!scO&(bZG`<0{NXex?j~|<BOJ66EU`Du+Txr=6<M7W98Aic9yWrewTLE#8W+_8_Q+0>MQP&;T-n<MIXq0@cfa03`eL2yuL}l;kf1-}C6J}IR`Z(y>Q28<2x0`#`Exme%Fn9|ci+SvRXZ{!54(>>j1?Xn~9>F)@{EgD}*b5%-@-7Y5{%dMaG1Yq%Rkl?k-qsUkk}Pyqgf}GesY(%xLpurejBN?LHOpd>rsgz#Ha)H`r}0@}K+iFS=`NT?>!h0_YE%s#U?X`JvL0?cHREt+OFmp}VP&Die#$>n_s~G=vN6?sIQMzT=o{O!Bt?)#UQ(CKHffSnEhfD<(%&*&wL!xYw_tV1!-msQ{uID8WW#a?PjE@mPLDC83S>-d!PO8jPn0{h>CW`2th8gtrmT=X1O8LVusnd#OYo2nEvjVLj~~Y3TnkP8HiMfb&@DTx>>oWcms<A!Mf^A?fJ;`rAaq41*ycd@GV?cfu69c#A5q7ZeV)|yl(f_6xVj}sAkYhVE<yB+WZ8eoNsaFU=ll6df@viM(dfa#E6qkjG2+QJxEt?>Ypx)>M)DN<mq3SHe6BoRdxgr*un5vNh)bb<LI8ae=pjr@IGKC^q+BbYFd+^_JnPY7=f_6B_qgD@8cTkKl8Iw<KBRCZUGrpq&y<>UVHUle+&s8olEo(1QV`mdr3sod4?&D=-O<%r7_GYN9g=nqA}KiTzQxwzibXA|)jh<(eII0mZz4MDZ_h*+nI25F&CSjc+zBiFt~yhqE(W3a({lA^Na5)<_0vOD5w1jw`f1l^3u|6L$bu#pCm<tA)3s@?k7Cqe?2j2mAd-fkS;cHsS=f!WVST~l=vne&=x`VC1P*o>(*3VHwgn&X8X1D=8=1gwd9Y5Np!>j73Z9E9uCGBmV=(Ov-#-Q^h=^HDuZzmdP~&e;->O-wVCup|gfw%%sCBY-DF^<Fs0G$m)#%rhgX0pXdQwc}OCiI*`A*n=Hfr+<vHfT(*H9xjfDxoD+xU6R%eAa$NZlaD2~5r8Xa2SLmSKQ()wNq=YLmUJ7?-ML3KoLzsX0f?VSJ7HBQ))_q<>AyS}^zSkUtwY>W*CDzFdOaQ%=wa)QGj^#bvC#G+M}Kfzs@cJFBz2@vUp`*P~j7AFt9Wc425pJwKVu3al;$qL4{&Y9hg;_a3W}2Jfi=)!?=skR2KeG$>@2LEed*Ujm67<3ue-h`ye`G$th09KmpPLd8jA%RBakeZjfu>jn53OLJEdZrjR5I~T|_I!Xg`-T5x&8Q&A2g6|?lA_X8I0W6#7kA;yZAs8~uEK7VploYsFaek;HR;v6=nQ-G}oVeL4sS0apeGB;tn5`aeTwMj_?E2W7W0(WPjJB|gP*~fky2i$0Iq`12247$;D%zGA60-yDIw{4*-qb@%eT#FY6U#T&WRVw#<Xc<^7h*{3hYTTNU8%|^(b!trE?ZzzhaWHPE4zD5_WZgdwo=}{NN(2Og~pIm#Wbz+oA_*oO~jnoc|w*ve@V9~V|>w$ES4kxfy^)(EWpkYF{xI0&D<>*&TOaVd9j);lMjAPExnZ;jOL>F#w*N&Y$1}G*N(BIp!tHcx)m5AbN-gXcn5;PIY-jH)I=Ic05+Go=)-E~gG<X?CwcEAHB<~9C$hw@DO=Xr;56j1E>wCB!B1xudQK(l%)a6I2)mlBGSVfH&Bca*EsD-(BZIKV5B(J|DvR@wT|V|JzAW(0g)fwY90=T-*W@Ua%7B8L+_i`o54|^^mfx)6d+V(0GPBdZ2>&Oc*$AC)CG8|eaALY!vQ@=3V9~-nF(;nBhTjVK*l9rYv>+$NPk<i75DY?~s6Wo>+DCfVfuK<HxAXXe+#BXdUruz3zL!9{T%>~WzI&^9-!wUoXqMQ6q(HO>xvS`VFoE_8Fwsv>J1x<Yed9nh5hC02bF7Rsz`cOF;NyCPK%nWC&<_VO2CIt9#I?hYqe{m0;8@okEqC=7_bN4V%z2SRJ4Hb7>@Xe}{!BmZn52Donc+GdY~bW7N2b~g7}2uj7imRQd!KiYDfP0x4G1@TAVhjE(HJtqP|b4*MuJHP)%k?9ZNi~z;J@~lq`c<h&H{XU*Ia0%0jpHY0c<23V~glYmpx!sfDV8e!f|Y!k4aecQLV6OQX_?50<^@TD7*yZzUOqRC2ft}Su@e;UcwD)6j+60k3?QeAm?F2)}u8>7B)KPmIN@T(^5-6V90&CgxgZ=g}s5!viP_S?KPeK3B<d#o#vljc|~j+4$8QqP2Ws#L|6&`Hlo71iTsjt*DzR?Km}=#P_5|0u5q9KCh|X}Aejb}uFM1_Ocz=e3^9s-V1}a)Oo`kFyoac17Ua86x!bz5>XUH;EJYqW<Q#}tGU?dZpta-nqbV~=xEHy2fVu&asR%6<7=DOtJ_*FzF7q9#usW^=#ouj%d4;?yrC>R(7mE;(@R8s`rC_LHlw100@lAxF`91})u2X7$II+`&+4V7o-3hM6C-L{yaM^e~I65-IrGcRnzmr_o(H(>UKvoC}v9>>0qlq5ikD3sCuyAQf<U1=$KLjgGXE^)g(?Y{_=NL@g1MN#3u~<B%@}~qh>pm5vS)8pNmtEz8q>&gHgYMmBg@@oF(0Z_nr*i(qdEUiMMN-y1?t&vis&E&2Hql15lQpsyf`(+1xrqh3l(3W|DfoG@eD65%<c8k@5zjnfSx?JN8kEt#HLY4tq)&oWBpW3=>&{R_;UG{pmWPP$yM&-EOEz<;Fd(cqx`XX+I!A2auLx!T_zq#u0oZvwS=K9P3T4sKj<de>d+_4Qu~HSM6{)BiHrJs4#%$V&E9CFzh~2JcIf=TbZ50L#v}F!P#OFepQB$?j9A^cOr;dzZ5lq%qCnPUsvvek>9;<oX2CgyF2x3?K5gY-?dRRl&kJMxh1o}Egeo+@+)6aKBLOpYoPkCGjHn-D^Mk+tMQ$bX4rpn5CAtH>V6|fZ)aLanT_%2X8!p2z^IE~2&id%4s+wd|gzr->eFK%89Z$BcBF2t+p1o%v-b&vk*UmnN7_n>_N$d)I!0kM$aX$iRCxlq4MIL-`hI_Gkc_P0L>r1)N_0-F51EN<34K)XivKDbK<m<2jH0rfKCwD#LCFMzQC%|ZR{UNZz@v*fmj91fsJ!CV#ENe=rN?0p3<Y&of}{C1w=nt2LG(b>xj?a&$HUR=*d0pjnO*px9zD#QQ7xZ1Rh_jr`(&~u;LzYoY;+{kXqKp5joEj<a7_s|VWRtO1XfsJ`$tcao)+ZZ;?$ZB6FNc-rH+vWM-aI`I#(XHfpaa>>>Hzv3VSy%8E9<ukoRD^+1%#V4i4rbEywCeC@Sa0SJ18s6Hv^q?iR@{21Go9%*jJ|ad<>A8?Dh4LZmkTI=*)h2P6tiOM&<@YQGCTIMG9Sit7}nW)S?opuS0bO%qXtp@X25`msFgGo<Ai3!*<G6bz=E^4MUAGAXFwBH(&I@gOF4fi#MwhrXRM6s9~7%d3h>H#=?XfQdm@7sE8fDH(li-)?Sx;2Tv@?mO#sTvwK9IB<^wS}sc#;6+H#0l^5wMkNfqmcU7-cYS3_#56fyC9lG*OqE3&?}g+@k)9i4IsnTCeqp3<tvM!2<KieGIUK>Woe$qVw#3i&I`GL8a_0sBI7i*6#PJGa_=lw}52^X$KLS+;~rb?e@IohQ3d3z`m&fV8Zy%=l;J=%dFcXpn~c9TB0#epm+izbh4Uc>Iknb!v-@jS)5INF(cURJ-hSlNPnx3o}A#>P@7oDR2Zd>8#zzFhpS&rr%PMSykhfEh-_v71TbD5gn>ZsW7#Z5^{%k1;0__dbvSY9vy@5Oy^d*U9sMrmvth#h6S3casfje%R+%(Cr`H^LTJ2t&ZH4TnnZJ3nUw^WBl1w9t`8rSN0-q5mFwH?Eqx%R0E-`Ph>lKX0@fMIxcYxqX>CHN2*4=31*mbOhJE{;-H=jnPNsxVtSY7PqE6W8rHX9_>z>I+ydgzuq3sdaOL}L3LziLJzJY7MZa5d;?l>-oFnS<)h0O%*RppuS&(^9*mrIesLXow7s?8tZnkwaDsQmAhbk0!ipvFWrT_>Nd>c*7fF63^g?91uELiV!vcOkp|#9Kv+(z-JLl}ef!Ot{MfXp)xt+>JI(9E~<)*14b^(9ixCP~db15m8zRA}Jg9LCLVy<@?9xebTt-41@_HI$}mK6y{frncfHBmFZo8=v|LB)I8;+$ZC=KV_9*4yM<2@tJK(QDJ$IgAU<jRQv{R+NakRI+#Re_Og=W$GVlXL7_3N>3fB$3tb?F}IT4=l$%Hv;yT`bOrkAGF@QcY_l?Wf)6?WG?gTp=VJ)eOHyqpP)n*!T3hIbcnUAsa>CH=7F5apa9fi58|fF{tI?HEq^<3-tTn+DSEfKj7!K|->$!v77vqE8dvT}W7xzT+z*ljX=vT@@Qi(R~zQgb<)@m8#08VV#8UF~i*yc0k&SS#hwI)pu+QIYTCBqa5UhXG{=J5rVODd-!JzqnTnsxZx0AY1j%rpS#iOqsdcfF07LR880NnMz}yHAg!`So|bfamXak-qN6~9+&^;bwoVB@v#nd*G<{nT#5m;rNb2~pA$NoI<I{&?*Qyev2^x}eo3sC;fh!-c3e1E?T3C=0e;f9ksO0g9J>GeBV5bG*@Ix>`hv9kAk*9F9cCCUhO6P30;X@!$xvAhBaoLlH^(j+auOARpP7uH^0bk~Y??4kPnD~KmLV`d<?0HImSEGVrXgnx;9Ot$Ws@cY#BzrFW3Mc(=CwHg(gl{Y8`RP(BZ2H+$@N()r@O(5;>jpmB<PI2;4ua+wuu<fNQDv868Jx<fmMU_-YJ8QF{&oeMIPHAp^0-SXwFq6UbY{2*Rv^)@|1D^VqGUDscY|OO)zMhMV%he+yVC>n*+aADB=n}dz!HtDH|NqMw*4k9Q<3{{ygZv5wOuFarit=Dp&_V=X01{tiiWAphDoLryx4MH_|pqSf+u{BT_Ro4nT68c7^+}X3Y0~+Ok;9jbV#(Qial3woDQI?^)P9s9h=zp`^h|}z$4>An8bd7GHTBRAM0X|1Uy<dtrk&zIcwG{9GhE4cG(e8qFQw8Vkn7YrDien4eQReS`6Pbr?0^wUqLpV#HX2|dDo^KWC$3;<XNO%f>Js5?3y(jXnPC^S47o{dUEFAI~g&PShfreE6Zle+B#ruZ_oMX_)2!AOjQTj9@zBYmUvt7;cTftMQvgt^N9$>*N7R_pqZnBn=r!h-w^WpnytcDZu%uQ(pbRd%Xa*Siq`mK90w$^3*yWW|Jo_;cVjR*F0Xl+f*zM|3}Yw{l0Xe-{N2F&l<;Z{Zacg)^~smL^P8WO-53^hZe>$c&GPL04VwJxIL9p?rPWBbeJ{OXHIcru6dSP23?pFs*dQ~=3+GsuM#*b-zP8L-yFn>53PsU!wRr!B%Rfh=&g#Ut!31Sr(aj=*nz{?(=T9vzg!)6GJrNHX0QaC!E786$ezJN+2lN)ETJ6*CD}oYC4z<N&xReA%b-Yu=(blh`gc!CM&lQKX&Q1g7QGNLUB(^;I0C@3F+Mg`Ypf6pExlESCC-9{MqP|yr<vSp@DO|K8lPFIJ`fB5p<9S{NhlN$c+|1+V&jLE*!LgH&JRwsl?3xeQeiPaXN~RX45>b`MkV@YGz0E_!JEA?M**IN8e~D8m5LN|@COW~P*sPt#5cE13BhJmHlyU&0i_QazS-pi!4y4h2Y~9#h6aCy5pWMWFe2POP`t<lZyT(c9s>Y6IEA8sKCaNA`sTYHDsdC;$4TOMb6EMmB`W?llrDcu<lcE9n_wB<aPcVRbCU-N{ZN7^3fw;vP|ILbshGtD@1*;e8BJx?|bjB<qdY7^aU7zGF%hr;_DY2na_}oX%P7x`TS_WlO4U7?U_h2wgP0g84CWI*+SdZftBAF_cP6Dg=TG)3jS*SQOc$D{qz)Nou^LacpeoJB(ZK!PIhV#@L1m9F@LIcaC8jPF|5!<6rxhr>CDyf^$GK{}smEsw1AtZ4^%Hw~ChkWk8ChJweq}WQV!>NYWQp2jgBk6{xXGweiYi3j|A5R~!)fGI%2#?-X9Kzd4{=Jq%)VW7Th4%dVc+*lCa|6QBw67UHn&733_Y?0Y{^PdCq(-s4%}Nw#NPa)&wxNpovu`cR!)q+?6}j1mfh$8=;pikEME9L(+}NjE(;I;=s(eDc$iS=aMDE*Qj$>xR`5}^Du^37}^%{@zQQ-rH^lk<lycAFZ`(_6six_eworgq>viWbE?|)@hCO;Tf-BD1R<42h`dj5bIvMSX;zfMpiahjA_v4yVWNkJFcK|i8efn1^{Ht#~`d07rQwPz3k`qB}Rw}r}z!YWd-l7CMHag}2*oF<SMB{^l29tEyMoR=9TOndl3V!iUZD+rEh1AZ=oaWSeukdy$2{i(f%%477ylK_~%?3O2nOWZPuFeomB1}>ViN^b0r<%)8z=-o&lsks)B3Ksurd99ruI7E5g3&9*dlx5D2D&7ki3b*e!>j{aJK>#Jk)1M@Ty88hE4P(RB*yVJmalo$f0DSgo?CwM+L_4_5@17)J0mcQ_qk}RMBg1td(Bp5_FOot2Pb%QjHa=76qmaM`OE}Y9m4O((6CZ8Vg&|iXr$_{o?l#~Im1HhgRjc$$;kGH|bypqeA96T6!v1T%8USQ+0=VX?p^1eK?(obTW=eW1p)@n5hniJd+1MNB+OFP>%D0n{6q=UaM2<`B+y6f8v6vXK*pkEX?-k%Cy_3B!_R5|fG%?Akrnx0WCGm89Zd5a5QUwR{5bVsdU|4!1@XRNns+M=>Y3+C17ZjFCF}lr!c9f~&<GBdQNMo!)+W*0^B^FL?Rcc!q$*EJ#;VVg+SvFcewP``lO&%&#DC;Id-KE4hiIah>V5V#R1Z``YvhC%^UZXF!7Q3%iaDgrdL||)#20QI!qSt*U5Dp5{U^PARw4xfzPhjJ5@eK9}BOTHGATFI-?R%Tc@!`t%;o_ltPSJo`)=BeDmIkKiN~7L`^F;QEg3uNFzp`A`!zaL-sww8ZL1kQPn|Ke&7kc;!ZU!RDJsxE^Na2+D@oRaCch}q-Tf+Q<Myr}J@<D@grsX3CxQ>o}$i;v-_c0+9ULZ(kgB+14MEA%uBW>hc965oPORYSL^T=7Aa61ZDBzsWf<o4lR!(nJ~|BZi|LdB`=&KK5VGY{i66y+R49B*`-`}?SgqjbM$9Ki?WP~zIm^5`c+l_sI?zi$5BhpwVq%;aj?b;!DU-_7G%ep3AJ<nP$#Ju)uV{^;i=9>?qPrT9yL&!w`stjv;voOZrH4>{3|{MGK>^4GAKfNY+P?&Uyoi(?)hd~-H!=0?FrU<?sYW9llrzkYAacvL)Bkz+I9z7p8&?Wet+A43r%86F}(g3)Z6=Qa-cMr7@d4|GPC!rcRCIh6=4ZoSNC8a|F9z5>Jgj@r47q@C|qX`r#y9U>KDxMzDP&<xx#(2b|U2ixmoex0q-(#xrp@+}=SM;;;Mk4jr51&6&}S>_lj@u=bI@8=?YaO<0UXZS}7S7Oz3Um}kcMqpM+ea2EH7)fNs$v=;2vRBL)EhDmbQG=ZGz7k?26X;?8OP@~an4XeOi}gu<!A=j=1`}-kg?SH8A??qPg$u^Hd>hk5J{dAXIe_5i(S}>n>cp(Ce9y8$R47vkF-m){Ztu7RK9)5gd=@{yk0xd~(B?>9L4qd%0xjnXa3%Hx{NQWE{DBwp#V4t_K&UtsqSEz?`8>kUe}*(2o?-u52GTOMcFaCz{OXg1WWv;z6|x}IThngEjEA*mv#y(6<aH7FuSv!O#v?#^mq>z|o+~n+@KnGTLoou)%{8Kh`vGaH*Jc!(=jeW<4)REW$#Q#2R`0G!lX416fWuO4@)Y<LF|gpJ2LzP^HMDGW46{S|qYAUi@pyipCY!<HUjf`E75dkJiZEg|Wq}j_l71)>kKQrF;2ZKxki0IT4Q-7Oz9a%R5<h;&W(6;=qlr1JaX?ruCoZaSW;hijQ>Z>wQ;gY(T{Yo-W$5$#r4vR8uzVPT#uKF~qFO4eOT|+gk%<Z8h5#mA5gD<-L}=6{jW&crGQ5hUAh&mfleP370zq^qMSK+6`=V^w$e8sq3YUTvu<9u5e=n1SZFG*)<qujVn*U2+DcTwKatzMnbugO5w>!tF7H`3@`AK|=8@r}L0{c7Sm!+-434X12|5rK>7ld&8EP#W2YnT&gQKP|{lM7A&IRrRW;AxBUx&`v${HKUOH1bxx2ibv;WmLd=^+<_i@F8`+1^P3;1nf(1<c3Y2JC;4ak_Li_#~Lb?<zrwbJ)^`fj%`7czzH-3NSIqmu>dM#cIO{)wmm!J^o>*1cU|XeXw1Io^C^<TaTeC%9zC24o20P#S%r~6MX>Of_*O8j&T1ni&E06&0shH%(r#Es5*D*vCb6TmxO!J%2Y#H;As6$9)=(0!@ulkob(*^T>fI%b@i)IwC|Yr_ohuo8%53=s%OLNe4vSUq#U>L(r!be;z^trSZ@sPnp6*k)uSKD@9)*{?Hdvb&!OwMSs~S4+!EykdG0#?J>IyTcslN~;Q<;%0AgT+?cXqT6nH?X?2{Q4v0pugQl!`8l?C}*yJ>sCv_W^-LgFykEEG2Qj2zPOt>`mmtiZX@wzoLR-y?68ja};;QNxUGK5`Q46?c3HT;RbN@De-a?n|B7DURPM9GfDA;%?yb;5?s-2flNf?jTl5p>nEi?qdkxLffIztWHfeS^oyGUQMv|SOAA1xA*9cAgLRvcT@D$XhTt<6vaf#9K`yhE-BH;^!}aj+RpT1_J;+NaQ%5OBZrK(*wSa)MT2>XtS)Ug|^5yqhFo<%oY<?Mt0D_2k1g)FKFSUN2&T;IbCg}<x=@RyiWDZ?@Lma4(X=bDgN=k`;xTmn!QJ^ze^?DMP=r-wUDt(xc!y1lg?9Lo}N!KUm1X4~1joIbt4Qz45`jgFBgS|~Z&p=1B@GQ5B$)E~$rnB3c0N2&)CsL`nVF?Osmsk_8Zp*~Ck`ywbM+qV(p@2u}Q=6oDfI|#5C;F3B2QqAIwwF2g)|ALsdzxiHmQB7W0Dp%t?!}9sMtm3&YJBXf3nuVk6EFr){(0&<9Hvqn(Y)uYFp_f9ty$nh{Z+SQHQ$4>nlVzjW^+R``YH3z&>pT(&?*^vg+|fu0BLCwIIou<35#d0HPN`@(Lfeoiz+H*&^iZ@s5#^l5mKhPl*s+M7!($c8{xnn4a9Bok|a~dA~l8nm^^?{&GDy>5JX!$MQqstYIF4Q(U6_BPfbnrsIS^Pz1ut4G-MuVaqOUp`G#U<bM>Z;nPT*8(J0Z!k9~ZNB>Tb1PUfya1tPdTu6UjZHg03gZwCm-R9iECdtGc1+p<fC9{Ej0-EkV<Rj4GI2r_6b6ff_nP=Z+SBzZE)uE61)qLYl>QbM#b78CsyT8c$3u2LvC5-D6p&O8o26i_Mjb-wn7plU7Z?o{MKIcieq;wm_TNzJn*jrKEs-yF(0o}zVIlGqK9?VSb7mRZxE(!`P7k2tD1-c8-BAmiv3c%C|+RS^2iinJ#JPZ7~^Ej7DJY8$=GQ~}}MO2i_Ew+dRgkq#Q*11{UKa~@86?$*zfqlI^3?ARA#WP5s8z4%p&1iBMzc6DNAw8CV(36l185=QcIN0f<gV3UkQcsIV^j_@dAy2YDDW9$v)k^|7g)B?EWR-q9|944043Bn>i0D6umelL~<HYxx&P_#d%`{!2mTBla1)Y~^T-U0YhHm)S6rofnb*WE(@5Nm{@hZ6C$h;-=t-1@fkMD>?vi{}0l3i_J@(I<!@WL%XN7*)oefrDf)n4A(6J2VzWW*FlNUE|aR3b7xX{=RgMT0!126Ls;b?aBlPF5V*DxLjM^*Bx?TVA?fjlahgKF2ATNd7HP_N8*0@(W-ns_pu|h^AHPgrV<i;we`SV@%hhe#Nxw1>`C*UQj-2>re6x0vj_(Xx~>Yx%zk#$ie|GL<};e28JfUqAx&{`sP5^WoGsA7feeAx4BWhIAm#{`An=~>OPeSi+Q@`ZPI3{P$Al+16QIx(&|t8=E}%f8cZ{063L-{kC9Z`GLKN6c@m-x1LY_(7WI_wUA+dlv6pB~411BF1Uvz`9b3Tcs^Sdb%1_U*D6A{DHf25}vjsCoy_@?R57x91yV=nbYN)zw<UGYPZ@T+|H7KHQTwJR;B^S!NaUeAD1>zE&9G=Qw!R{fAIVr~KyM)-8!1HV&hBgWFV={vl{Y>3g_yqCLsn>SL~WkANtdg+Jc#GAmQjm=D`z{Okyq1>NhJ3Y0PGeVZTKr{d0@Z&W4F;P~=ZPJiZsaF+WuUN|=Ffh#hXcMCW4K}3Z#;{7F%O|-5T6o^aOsHfOhe{U;u%EzaW>8eN5ml<?>*q$(bEtc5P&uJ<dIJATcnL~nnDs||vy=;AgOCToG)`lgIZlL~LYsVRiJs95J14QoTRfzfcusa@uvEO<P<G)TOWT)@K@&NBh8+${3=wt$h7;EtL}FWFvY~b<z;SJZ6Va8I6HM%C!US#VGEDD<Wld=Ot1ke4Wp$=VX?~->H;5FNmGK|#gQhAw`(sYwE%H~+-8(=BF(~)dtbp~a+$M@S$ne*Qy&uajV_GPimdddKduT)BQ-m6q<|=IA)^yg(J|ehQ%YRLBC-+$5XWSibbY~n=CI`4L@+=eyx<R`8TfB-<_)ZrW)=Am)n@2{L_#aYcM=Ec`Ml2#@AIgwyAuRMUtkg;|?q$V_lh!+gm&cIrF8(tv0-2X03&}xyHqKJL=y(7|#o4T`aR_pCuSUp5Zknm*0|N4LMxrtYRr9l%X9ufS<M}$xa!HjBzj(~qGlyc*3eI{K4k5vqr<EHb(Z6g6NCeYSVPew^1-+nI{*lG272*ThL8^Nm+~UL+(N@7!@TQX~I&xj2wT`kuqbm9!K)RDmN`JorGrzc~cDV}t)<g-G!@wAjvENeyepDk0X})c9iX`zDm~c1rG^P!G^E+um`LE!S;GnjeOeNF6jc{wrL1c1A5)ghg35BbYk@saW1Ax-T@ef>OgJA6emN~lv^B`2;g-j?Mf{iA+v2TA{s>z~UuRqRQA0$mmoV-5-Z`K5fOf4n@T}!)EI1!S-5qFf?<{E2F+R$-5sJdKq?#Y7^6d?&l<)Z3Tg~+H=>~*bic(dFLu**M0^YptIA$2RhU*y8LdxYz0`Z}`m{U)xxlHEQoz;KCg;!NYZ;57(<meSx=TPY3(Vt&m{C*kcCr7CshgPk5cSW{PQ!3#G}XMc7J$(T(UkTCn5tCMO`9j9q1t|y1k7z$9f&!Tr|<}CX|$*N(!tox7WJXd@62$&?WEvW$b2v?kVRsHmnF0q6*H?8>T#NBJ4NCbK~xQT6~`WXF+s)VOP-wc$jS9($Gm2gF@$@{c^C1JX!Aq(_41$xIm8?ozrldoz)B~0|V&B5mm4g#b3@1Qz)ULC+kb^I;kDx*}m%=0E@_b`$H_SRN>0@}TDwjn%KnZ(6ULwJm}ZUgt`SWZ4YBBrE12(+Kd?cgbZG%d-be=F}Wjy;-)x*Q(Iv-q-$73RE%gf2W%pT*md1<9j}ao}4tBcv%azMOjjv@X`8?<^W_57y(6BseXoJc<ihn~2BstQDYZT5zx%NiqyhO1Dect!^kOC|dMWjU@3HT*w|Rq#UU1YQW~26`|6B;3B4AJg6()UtoxIj;<92Y0{X`UiPOc1sE*A96mc!H#tm$ODmo?;A4!YVoZopvL1RTG*A6OCe|Y<Ne<v&z|%rhbK0;pAH+B?i=V&Mzpg{3Sa)H}*4EatQSDJYVE-asE^&jAUsQuFw*mnuyE{Uq<V`Eb<1RiVi()Dn$OSB`02)uvqKtdEQCA?)0pFENXoR+mEdc+KOgmO2B9QR0F~rZFf7&CgB?zs7gbkVkl7a6l*=SXNq79|AvB7i5?Uj>P1TaGaOyjzQ9IK~5MZ4@ixWV^A!yPiCHnk}yDsP5jykw`h*HB|%3Z{cbA_i|}eV;MCd0rO^q3S^$IX9?FL*zi|2&$U|<Rdl<xS)8}pm2ut@iA^`LVw_-#Ky9aF0O+feE|Y7YMK=PX}JP4Y8B&t(P0_Eat;x-7NP=Ucg8OxG5%v86f+Lco1QhLdsduQH=JGL3uMY(iB=sp6-ZHrm1*$MJxQTqibn!$^r(<U&iopY-|+UZv=R%Bt+)Xz5m#w9#;R~JlThYXvGvQj&s1sndQ&I2RksJeh@_?3O_}^MV4_3753f0ARe5{gPjR+PC(x969_`&kTi^PR#Duo<gCSI=x=fIA1UVat8UX$zCUy98Uv`J*=<4ul`*YJHs7Em1sWY_UL<Wha-?#1|P1#Tj(@gD0*z)9jhyFlM*_W_ROw)Enq_&_wtX+{3Y;{jYW|jr@wSoxG>|fe#0hU-K0pxqS3*K4pk2d^7qUvvsO=i5RgjLqio(WZ+i<M8on3m<x+Enx#o=SLr!ol7Hh31k-Y3H7IN8Q{aoSgIA6&1u9uS8IsQgh`(MA=9)f3*v&J)gxJN<9pI?Nfq+e`Ax$zs2e_B7FaGBT71EUK{7X^jM;$+~k*>h6aj|v6`cczuv$ulAoEQa&7kh0_rY4cZUooVv%ewU#}d8wBD?ST2(HMWsL#Z6sIr}s_XHzb5yd65G?o(9sD0^KtQ9st29WjE$}vq0yW;+M)lcie>a%2%U%hjhb0n_XdSjrGrP2*n^r*)oRvhUCsH<zW-13K3%wMC=V>XD#0&aLbXXc`c#vz)gCbfvWZkZSSk>R`h!sMa+7hz=nlr18kqJx<>l{IYEB7DLh2lmfpe?AkBnCurtp8uocsNP;p=I^E&vFe!5$Gutp$S=Ms{-GoyL>k{Jm!zW==P@r&)m`8A>CXGNr#&=UiXg_1f$%8L*9RrsWBU`QxD0TNig?$p&Gsy#Kg=$+kF6+z)DsS!YgE=mE6GxQ9yvfF3@seI^5Mh(+>mdy0XP*Wb~hWmuNesu?0;)2iH^>o8y$V|B-KPAFHZ$O+x}R4++e0@f^m>4=)M(A9|x1+OuvPdLZ>~^Tn~p_Y1VoB`uAq1X%)HC?f|SM3W#Y^FY7=+LKfN1{q@};zP_Y;vD{2Xctne$HyhS(yo7BjRMOF)DbQm;BeeeA@nu|JpK}JQKk3`=T{h*QOtG}$rf&T*MWuA8xB#KJC;4==q&$YN8f6z4(kxNL5wJXhbTud0$+-F8C(hiW`l!3b3DCBo`!aLitD1ZdY*(8@5}=aX&`+DJ0XM!30VG`?{`Oz77l(~^=7M3+S3wc%9yssUuDfT!I;kwJNnc7-$c|NpHKdf<(_h<9yfYDc%?MlxogZILy=cdlW#-ywUqgz)<Ot3_T73Br&l?;I{DnbIjm|Vrr<{<hESqvRE>?RSfr-CBH<v3?UJH;?94kIN#Iua<2k=F5iF_pwn8Mf&XV~UI0B|GotfLc=i*CUw;PsR_}uVRr>CXa?nJjNlQ#`6i7M~7v9U~g;OBDiB=}xI9ssb$>jI+iUnDL2tG;<>oH<F~QN5gwL?W!1*2<xNt7tO~Ib5GP9_HK}qJGEN3SrwqneFU9%P#>i+$VQy7#A?TSVp&Pmh_*TCiOmPjuJ!{&v;une>iZGnfh^K15H})WwmSrS}?&G5<CVK3!K;k2cQ%9r5q3p_^nvQTc8y|H%-(4u*VLT&QUz9#}F-`?Bs$x3^?IaHhMgKAIy_$o(lm0fqOK-st}fKSaguZ@PK9ArJszo!?`0ZN7#$sd15CoYKf2?1*Q<#Xfdclsm$sO?Bd>rU7qH65tDwD?ahDb-mcIi7M*vOiSq5lk5KJ;N1$W5i>IqQq3Pv(izMIBVv}6%ML^e5SIT%~)fP*#TD?}Px~>lyiLm};(1czv5b0m0J_-QVqcQ}2pM#OVjJ}3LWaj35`qXUk*9e0x9~EikYfp0(C)?1fT3OK@Blg(E@2;?S#1&{#EvXet64Ym*s7hnj*eM~jLd@OZZb)`ITY)eW;+H)a;3W_V7%r)KX((&@4#?jrqXfJM7(xmxkyFhK(b>tmCDryE8@v#PH>^b(+-hUEOP5aVHWblo#i9Jgkxhc2tUlEg>sIgppzhD$a>Ko8w-CmDa4knZXsIcNk$wBd3AP#qkztNBIXvh<nl4X`dyce4R3CPwByP_Z4iv==w%VD00_Kg|v5Vj##f8pRq^hHYb;cZ5{QDPh&d@>@xgNtmLmSxBGuk{6mtr{(gDB}t+WsL9nLD~P=FCoLrVJ`Jd~*6M*edKMFgLO4+;Njbz(p>Xru0`r9C5|wfl3S_EGQT{Q+?9vWm=if;Tv6P6e8E4P0iX6Pzw~`7*_y^PYy<@=Gt=IG>N%y1Cos8ICo<bzDbT>IMvl*vylz>H+T1)^e{z=lzT|UDVd;&HlIwoHFdA7?SL4Ceu<==3>08-f$KSd@fiLqJU3q;F59HK<uH6uHVM=K43YPD$ZYmcOKoN>mq4lQNZ2)E-p%i|G~$@38pfzCdKsud%G!0pGY`*MfMPld_?FV8IW>|pbpBm^o%D(^qaC?e&JJO}4#$ffT(>hdK4e+vDX{y*>e+)_)KjKugz@bdpg@S{g0G|C5J@@I$*Cz1@zxLD%R|T#1@-}n+!C9tM`-kbnJQBqv|8pAXLTc)!qbP)d!@$yf!;Y={aHW3VhP@PG5ZRq-r#Zlx>gZcwZeJ<dUn#QxZV-o;09+DVHtHird;6b#eLQdrhxBIjWQEH%((Eq$J<OW8TjvmJkBi$tdm`pem%0ge1pN&vQv{n%UMMPQM#NE=k3t@QJLpK@B4KffTUz(LS1)&e43DcWJz0LrOWkgJz5qn)=`|}o(6}!7r_j<*{qzutU?8Od~$C|SBUmlBUlQ?MrfP`@7xG}vTdl!m3trfIXo;Qa(LPb2$a;$LBI13Dwg5?%QSo6sHmQWBskAOlaOcHoZG?m@yGZCeR|?XEXH>BbN@U&i5LWhlXNMR^8t3+wH&bQEt|sj0h$TR&jUa~>q%eP^tE4v&5Xj3Jyy+%?OwYDR$Yd?K?pM-4ZX0wL`$WB@rF`Z*rG-JbytD1X@(PqKW~C6H;Gdo*I%wYxFtpi7F|BhMjH8Zf@%H{o8qQYA47m_e{lXeIks-FvsWi4yHcN>uYLs)UEcV$0Gf`yj^IJr+o@b&16!uC$JDAe0Bk7&$G?8erKSrtCBlA`D>^C71Zf~6NGf%hi#`f$tf^x{i}uhA5(1=ph#-5?>%SI3O0NKt=ffcOOf%7d6^@TWuc=TV&N;nC^Pm@ubk+GQ*Y$_>>=)wxI_bI(OT&#jpXhdUXX+;$Q$o~`tSp^1s3=wMG;GX1#W&2nX?+md1Os9!kD4BFEj}|J2QtH0Ddg3t1n_HMB##?3^*%rE_Y1_~A!Z3<iVz{`)K1{1RVMb1iPEZL@5Qp*=L57_i9L_n0Ak8DTiPBecu--r*Dm6~O37!kh8b&z3HUD|+#Uu3MosgeV&k|KkY6R_B&+6<0Q}BY=`zl*K}>W=gt~acKe1eAxDoFIt-|21e7Tl8=2}pI7zrZSRCmgV19$+)4fLX?PJ_b_C!N~>b~I`Xo;TzvtC5Vzx_RQwgL(l@^QC;rQ-f82*A{}w(;R@VxGrfWf^D#udC{rrfN2wah@`{`xV@=`I-zY~`D4`xq>s?vk6DGt%`^`lU<m6SP%Se42k;0Swp2L-m~l3mMF<FDyLOj|!zSt4N!)DAS%L$_FLS$lVCC#F8Dg$b`SQ<`gAp&XnWrT1QZCduG8`uNvFkdERR^)>n?PZu3k&~9w!i8jY;i&)Wvy<0UkL)%L?M*^^712?IZn(jP5Ne=KpyU8*x7tBL1eNCuJYlEAix9~p-Y1Dzk2;}D!($Xrs(FO%nM0BI8qj-<jVsac)UOzyx<E`RpyEV0gOnjV_ecs=}06O=<L_m0vG7}iL3x7CFpaH(8)l2X&VYg+f+VC_8eny#qKqaV}ImChi9yPrA@vrd)A*+<UF6HEk>92i1Z%*`W2A(PgDz?FU^Pp6=led^|(TRce5X!-5BLh%S}#HXtj}<yyf!nwC=+Jr#Sd;>es#BbN`G^ZhrDO5!s>h$&{l`z|?x53Oh1fWGGPp!F5UcexBTiNb$)g#9A*s5T~dF5qnI37S8F1*A_Ph<hf|$MBYC+S+4oBK`(ihtq}YNb(_E3B#U!NW6()$e$U`$FxfX{POhkRQnFJWCRvc#6GcUQ-}gwSxe_jmr9)jQp=9J<g46p+1Xl?5eHkx}heL);oa~NhWCGf!^w`YEBD5wHd0G|Mh17g0iM62?to@SGorLL&^5O~?4`Ww0Hg2B{jdXwLmm<d=fTSuCKJRLWP7~9?osfHEBkh2$BsucruB&Sv-mdENd6r+req?(+-0-OIg<-rOp_;Q($weyOb}$2~Wal$U^qHm(|6qTTP;C{4=W$(ryudXGO~<6WjdFd`=T{-{Qmg>#j3?$e>?XOM<Qn_l>p%RO85yUJaX;~a(35l~nZ0_a;<V2oYE9|H07(-G&taxbj8N9Q<+tMrVTQv7e?s*FztJp2s_4h?qlSWDu4dJyKNIkE1cv=+?PAE2jO`f00R`=QUQR7iofifif%#|3H=g<1q&NrR>hy-)W&SyUeZWosZEm3*^GMO_*h;qhDMy8kK<>VX9Lz2LiXldWv59Lje9W*Om?V6`nB6EfM%TbOcf2+&0a5t)TTj$<W+Qd(8*EO`ye-waEzkX0fIHJ#xPn;=?23P0Hk{Xg_(1ca8Fm=K>!ajOK%+UB5)FgKN%p$k$6Vej=YQ(YH%Gbe@+$~NIWY1^;Wr1*WJ+L#YUnq0iw<}A@4?_yx5GqiSMWK{e>m+LHOr+Qxo$u{v8%~hgPUv`;k1+`a>WQ86#f_QkV!vT_QQm&!3an>6N{LSM*DON$7>>P5Ryvv(A}5>7&#TC<B*h=k~nA*l&+NAmKsDm4u{dgqayg=<h6s>n(6H7^N~koieTii<a%w24SnJ@Kn*QH3NzALv&)(K5;8OBWcL4v<K_@u+oD2?p}TxyC))0YoBLbV?=9PR8xRWb%VQMbNzcKA#7$G7`)pwWox+O)!mStQaQ8&aA(lsP#tK<Nawl?TfL4@d%yxPVby;^B0E~R+NX!d18|M-@#!stp<2&E^X54TYM;M+V6dKlEPj*h;>f^(QkJN*~%NqkFNotZ5$><;Z*NAxGCjCvpqo*8$Y7n4E-9V+QJ`qo$unp**1br4VOd->DKHhZ_*XCb~^OjM4@n~(vJ+RG$G~I?M;OCUFcq04wBRA*R#c5&2v@QCW#1oi?c!eEB4TgVpEt`Gvlmau-S|nDTL>QzS)LR4q2tH?&3<FAGko_Vm3aSWqB^Pl7u;I*+5`68xP+R>bAJkug6wztcl8gZd<i^RCXhM<|o<mhvD~fLI0y-Z5^5Mul#z#kvbutC@19<MLO*bh^f<&m=-^Er}-2BiN)s&xNToo&!awn5r%GU6*9fTUKfoMDZuhO9%<MN|>g5xF;qk9e%68kvYq@IG$yA%6PV4rP6y1cn)2?~{0LWGqVYihWNZ83Sr84|!Bi9;!xX6pC}Bs!BUypp3e+$<PQZ}!|ch$3q-eoo&8i3Bx~kinyjyMG3Rv_rp9X3$|uH+Bw`wF*|bx{m$iQW@sZMH-BPjy3-i9i*AGzyaeVg~hv#z^5;OIwbG`+8B8wLR<K5n2@rX29whN6%Vgh9S3Wy<wG`AUqR+ko|ul4g47l~7Zry+BZngWtW0iH6iz7u^!W{#G*2%$ul$|SJrxO$GJ`{8I&}fgjxBH$4%9qzbQHs-N%irS;=7LrBx{C^Ps+m(QQsQeCz6suPAy#ynPTq9wpj&W3vZ6eGEnEBBm#x1^#5%X9+(}8^bJqZB|M&3r>rcAV3A)Ur~-uecO=hch<t=hEMh&~Fpop-H7lo+OcLf|&#Q%&bzUSchdTaN(xv;ZGk>i`X?0u)S7q5LCe}6OntA1E7w5J6yqWbPq|(;`f%zcoo73;TMfPrJmJagp_ys@gU~Txl!*E&<17qFk&+R~iR?<+T?eLm5c7LYaOGy^72IsEe9UlmO-Qg-_%yH;J2-TNB>hY=a0>*M9ay6DgMlR?@-^)wN<(M5iYD@<aZ$<cS=IN|zsFnPiTAo@~oLUG_0H^dlTe3vV2?FN`oI<lixiUy3yD_<Hs@l=l=;A-JM4#C8%@Pp@o;gaynWeBYsbuk-WF*IBP3vM&1e^mrMj?>az*-hON5skQ<rC%B^4SK+?%UMJE5Cc51LFP<|M5C+i~EYx^N-d#2{^5a4}^zrVyQ3Q1BCUdI{<l`>9wBiwi7q;nIQ-9cncEErZE!M@1hG_Tn~|`V<;(xD`zwfZ5L2d8<B_GgOk<GcH$Y}))!6(2p-36G)^supn%cAgNj}w$_-$EzI%2q(m-_R!bV<*eulh^F7wpx2Ns>qP5R@&1E>+(E6dV8xwI8-R~^qYO?#Mw=ON}jsrk#23f8p_T<%PQ1NfAph(>aee$JBR$AMW*IUcZ(SP)M=`20yA9ixC8*{ejnO_;zC8P~<D3M^NY300P=9nli@VTtkak`!Q$BM~(M04b(8diXc0U-4@EQ*iv4%HrghK|cJEa*!U{MQmf>s0x+(+XmLMl!JT`ve5=*uo8@%d=&}rbB54qDV$+l^<R`>$qQ0F$6HGIt51--1vqrcJ;jDG#dS3HGmTt?9mS=Q(r=@L=D)^M2VC>wU7~*iuBh5^Ra%vwikUc+UK!WTI>`jvqzMGA-q_F~Kvq}6r1QRMg)~FAb+0*<!+_ltr2CmYcCN>Cd79aTBB800d+*Xm8<`hDAB{Y;w)jhg7mkWr70YI>=Y2UHwRAEWKpIWoa7kuV5d(drl87qg_c}{cR0ilPYUP`q2o~D`SL}9yJNZbuT$Q1a;P!z=OeGNrkVgTfk~vWhdkTz|PK}~O@-%rbJy5<%NVE=ACU0nKEwKsjXF>WZ)9ts(Iqo?RwNF8?UdiW~(X@!byqdFcAD;PIUY>m&Jg%et4s8?7$@hhP^LeAG6cBiCOwm<?g0o-NrM?o99;0*E#|31HLlLgNaO<`$@cCpL91HP$L>s-Y&`jNkWu{h?Ew;9(4hUk~k(E9g{Mu12>s0Nsr7q`!Q`MV@@$F<>`G4B8M*ILg1XE7<?2lW;kPL<+--&{;Odx)$NmR}bpOVa^%)InPxl6p1OogD@Rt`V?5>(?#<J>yd2S{v&lrGy6f!C#CPJxozwC%4`y6|2!`jC8y3lXBmyy)PJXw$iTVlx!!O!UlGlhBGiHfx`J%SjkYFi|~-U}A$Zas#2>v)*ulo*gvu82c4BsdFf9qYiw%0uQ()kmM!DA9eZhzfzkBSD@X3*bc|F#RyH&vS-8#DL*&1NB{!K;MKH0eo=^oG-T#rkR8j2NwLypGIxw9VSoLoc;Q6Nw^4^<{gQ9>yJ@3}H1#QsjUvEp7HZOeO6t4(Ls5&hT<ia8>i1v`&G+=i_Z5kb=YFJt(O8%7-l`pZZjab%_?jF&S1``7HK~%0Y<Rv6#<9Q?YotIBAeVlCYnBFb49OE52JUV0kq@PVRQ6vvYmd^V`zfN9#-{%vEa$63=mumD!Q9O!kyK|Me|j7#Jj}b07*#qDwMc!-8%GaN#Q+3~fY=2K_Ab$?%M3^C8lq)N1w#yt9%>kbtqq|umrp@c@<W5cwyKs@81LAu3l5fRT{+<yv3-fN6!*(Nx`C-f9Ym`M*N7o;I<4pCC5pi1`aX|w`Ym9EzE3HK$82N?L=u*WBPzFq%9FK+U@k`Hehi^r(mTAa59%Dm{84k&LE|B8{@Ao@8Jo>9#)c<o)jB3DrwdV!B)Ru~4ysOe?A}te0EiL=(#;e-XgMyxcLNXl1+c-Tt}cr*Yb_8Wr1Ph|g3gV7)POKWLSS&h5abB{%Ob){VD&{(A)@;sKCB_I%8tYe$2xqjst6zu3}*k^NK$5H^zxBEX1bDGS0{7l4{WGlJ|tS3=-hI`U9x!#m?A&juYJ}Y#EpK|&T`F9xa=5yH9>km>y23VL8a@K?!RuNAlw~sWeMDaEZJ?wH7l~Uac*@V2**}ncmM!f4%Urp&g|wohLyVE>=rX>M!W<jekmUdGXpjRhxrM92}=DBz%L6L#m$<!R$4vmz~txxBwCs*3VEHc`<Q|l>3AUbyOfq9yUa~1_|V6=bPd(khpEyUb+GM9J`krS>TE4d7Ypz57Fzm1?;k;USRxM}QF{4kUt8zd4WYnkiq9Uqa5!+T4Yii2f7W>l4S^LPz?3ZUc5$LRnA=U1I$Ko!LX+!bHZ9_hDPz>Ox2xIvJ{&)pH0nfc#85ICL3hXm{}N}=Yfe!_AP_rg=%YCtY#o2Xhu(M)L7udteWuzhzajI?a3VTsoQ%ln&H@?>pbcONQjb_-*D?>fcjb_E83TR`WA20ben@_SRabXM{o`_E8UnDk*`oRBVyFakEl@YK>Kd-bDp9Ve#mBQSBz+(q-{JLx>W)GW^g#-Cq1l3T_i><XtL>%7T}Ab`qep&EhEpofuFrLLeB70Ii*c%OyD|#pe<veAK%G~a?LI}c;G-1=9bz{%_T(KuLi$(ePRjirk;&46V)}|F`s&8@6x4c08Ap3-2QKUS!@rT!-`P0P*;Ke{jh;;1I#aYc-=TI88Gg>~R;K}%HA5bm(y-~OiRpqa#?da;?H-?O;zRtVnD==MU30dUC0wEf%|hyHZ<_=_HNZMDSkny)ZbUuh>|!O4H(%9^p-Wo1e1Y9iO*=u`xO%DKa|-~D!%j;bwfKmCv$z78All)fT^RF2#oiqWZX|6}L1*_c1JAOORtMnZKfO_D;@vGCU6?^XU4w#s{Y<QkSy&zR_fp|WztK#l5_LAl_xd+@4$l!5<pAF-R~)9;iKZuXNRLYbV!)+6N>7QFaMslM#5zswe8=(zrLD?I!nD{-*a#6N5ai?RjV&#L$_ZS4cc?PC<43U7mZF4+?*GU?uYSLy8$Md^^Y{=~WZ!h`iu+Uxa~SKx{eCI<%hAnZo)SGIs-SVZbNE)|=|U5|L*N|5u$*yN)#NI?T_)PLT{ik-_2Y`2!))sgKg&rc8g~`=X69-*bbyHqtaWEy(I-E4`+Ae9eBqi@k>_CmbI33`rK~R1E%+`JXFx*NPcC_^BPwM6@kOPOhV)xFn2ag>aP=|)VHZ}QboKqo={hF?+Wy^TT1rA70c}5)8vHW?8pI*T&KNLqJH~+Fw#I<DtGbJ2B#Bm#HK8j&7L<Oqx$H{#eF+nbv!r&A@zIZp3W))U@&BTc4-kMQDzA{(H1PhZxeYaOAh!kXCqccQqLrfQQTq>#432^o3dqGy)u{5O;bsKW8z>j<`Z)n68_oK@a!jD>Cgo=0+83LuY6c-px+N2VRcjJLGHWdp%}YT32mRfn2m~=0y_tN$=@+jPmjH&HLktzrP>S;doS%=0l}rb$_KBI_@V7dEho9&Dn$P*CeXo!R=WAd;L%M!L%S6#t@gJnpO}{{myyUz@6ikuYU4x7<l?dn2SO9FWvRN-R<D5U*FYZyqR2sl~QCcq8U8K542~Zh+pQ>TZM+e9ViLb>9py^dHP*4FW1ZO3owY6bUB&<Uqmkh<nOft}B4rvXZfB999rDM#H>#e>|1SD>;NlO)}S|$`U<CjEA4=Ho*Mmrc<6hRi|0|_(v)49SejxCuqJ}G*d_V@Zbsqoa(kYZ&kV{DKX{7bc`5{mKBB~s2saL)IU*IVVxu1uk7e2+&^$^}#P27)(YatLr7P^5w_@dY|urNwonO2q2eYd}JAj!A3^cx(lu!ZOaW2JM0>`vLCws{aD?hBNPL#_YA7>{cd9tTvHCJ6xI&oBM>uDFgs>QLnh8fXQ6-h}1$R6`Jf6T)_?M!g>{A6;kd%`wX#GjJDw|yJew*%2*Ebe0M~_8L}+~bXL{Qe+D{%rh%q>ee2E(ZepnGzgZsFpGE&)S*>YdUW|b3!r-)-fTh5L&&hx7ChRtJxZ{s4segQP@S&Z>4O3~3rRA+KZR|Dl72FOT_H*XEy>Pz}MrhwbtJP?JwEjAg+3r8^qv4B58s0HumY@I<RfRoZ0(+DWzRg*~$F0aH0CM^P4`d;tfnW{cF8z_`UkxCgl`%;_73EeLuwA*0`y$A;kxtfYDQgdU5ld4j6?D&b;wFqZ@czOLf?xVjWu7vOoKgSd1cKIOhT~dK%DGf+HAt9ldj}m)b-5taK{wU%<>)J85HUcN8j|U&`<4^V00zT?!^CUaX9t?np9&iIX09@Zg96W5YA=$QNeGt~*DKfvC)AefWs@5Z%>_Ai#Uq4_w(Itrxh3E6c;0%OqMSK%B8t@F-c*e=M)3yDLq<BesvP4u0;*S1VD%9-$OGx|8Ts@df1Y^!)w%<37E^6JzUB;Kk`bid8V|+K_{qpqfknT8Lr2@Up~I3%63&JYs}!P$!$AW#4}b|B`k^Ld)}fqM>h1$G(3IyT;4g3k*_4i;DMX*dHOS@pxBg}rDYG_grnz>11hW`)!m|s_FJE}Knm?7#LZQpnrOo21CFg}ZK|rTh%kn5DQueBJWegOhL+y5A8k}?%2b3gIn=GYl6W2CLL_1uSCOYKjs&}Zd83fc&U}#BvbzpVEY7p{LE+z(8z5@$+D`h0#@2!hx5*&m-AS3Pfk8?fz;}Am{eEXvKhk}XX^U^<Vo)iy+s>B7=!eGuSZWMoW2JzE*A6&1Bs|XC(4=$i#`2T21-!YSS0uCS6``dKsQ5f%`zMMW%2qTswlk7ME_5EVclZ@hFTk4lst)?xBFm%{Wn3`<xwWY{aWkc*FpXx5F{$X26rb0Eq2=&5FQxu1Xi-;lKISEb>L`La@=~Hy~ac@FT_}XJZxo|+-`W<&7Mo4j2$-E^ii4Phv6t!<>{qgRtW>pXrw8CpDX=Ye`(Dn<vt!VdZ5ULj$@=#<{MkNX*X-<wl8L<)b>H)LPF6cfLcEjKt;jxh`O+`>e2dzk{0!eu0dvOOij~U|k9d8(io^A;2j^-OhVjpeKKHzCLGsxbrXN5;qSB6)uijN;<x4{|IPRCZ4{cI-`WHk-e@@LCOJ3E?1$YqS9SGoL9`o8@4W4J@6o6}L}C9LOWCpkz$vckK~TnECbq@rspsFIQ+mtrT4igH_(T7W3?j?E33#o{3sD3nqW)C3JBralHBafiQQrbHf{nw#A$4+z)oUwe|X1n%oL{zrrdlBr<@r&J8;j`xV2{1}}683OlAMJe!C)zB~u8YsQbp(kDDwb2OhH6IbKt1ra)J*n*JOKXO(wqp5fkW9&3PDi!_G!s}eCcIg`9IG5Jy=VYtw2$3^i}P>rj-Lu*Dq+ar4Ad74qq8~KHM~z75DQDW^F;uC@Fa?j^Tn~g#6AU$fK*a5f=nHp{z^rN;$eJ!tG?g^rP-`AEpbzU;fxV`vdql&FGY@guR5vN%4ixf;>5^808edH!&}UNI7>3!rQt1$A_H-dt3{A5-J|T%@jBJQ6D{jT(UsG_2aiTAN<aus*`Voi5Y}YXU0k&jDOQ6X`-y&S)K17&nMT6)>vUceAKo>Kb6qGKYjmbFa_*OarNoaT^YImyMFG}}hQIvF@c&qqB~h-kZh*pm6p?-OCB?TWJCH^lINfjtDjDcGANydz7$xB~a@9fzUzf$M>{><Es+~1KUq@du55N<ukzc>Lq#W7J-mB*;9i`!h2qQOyM6-w_%_2waS`(@`dt0*29RbQGsPj<yViWQ54WqH4X2}U!*09VTV{NZfV2n7h-1I@Ozlh0SsXOh0>Wx#S=yBsfDR>=)U`WW=Dw*pMNE2{Tsf)85rg9=&e&S3Fxa>4BFRr(X1kA<Nf&L@Xx-GYL5F9+*AQE0j5gbjo=*0bRT%b?qGGXUl-)IQ)vE$8@9c(+D;}6hWmKgb1q-nGxzNj4`q(iCFL{sB^@&^7neZt+z%1k$j0Qq^e)b2E!X6PneKTYg82zu*~cZ)La@-jBt>_^qKGkPRF@g4EguTkXS0REHLsrEa_`ehja%J;;%q)Yu(^I0|{?4B5I?Z7KX?m?hKI2r&)%29-Z&xC3Y;WVojWb^;sRM4IL`NK7l7Hrj7r5uZ|8B<}m@RL~UBJ8&~*kWOOoJld!X?$A7AXJFKtKLrFN5O=^wAwpb5e6l1HYCBf02}@ib82UmlgW_%`D2;%7lQf-NbZk~FFhA0BP_j&KK7ha&|D&s*@%qGB8mQ6FB4-kwwUJHbNUJrr>5rWK~yXrh!G<tQI8?<aZEfP&d1QSQelkqDCZE_u4V8&f>s+oOnQo6LqTJ_6l2D1vYw`oV`LlM6U1_b*uuF_2=cbDfx!z&=I2Kr0Vq8F=O!wjnS}-2-Ht;=qCGk7{CHPj%Iks6Noj)+^=rB_i0--0a9)GNZw!4$DXZB*71{VYd3D*0SOC?8f}%xA*sP&F0}qK86u_ixGKQ{652Z)n%EJTdx>FxOE@6V)?&h4D{h0m$(I$j=M<1Uwz_vBw6<)Qb>bybn>i=Xyb`U6n@OsoV&X_HN+B035h`p^>;(ZhomM$l(s^h+;pNLdMxzRcV5G+#(cZidEIeK>YqWInjf;e3cc|xF+2|RV<v&;)ApUDDj=7@fQ1KhhtKB6iU0f;F&aIA9#R9{8>YM04FA>n7wV63)XGgEK65$1*O<xvK)=!@r^sNl1RGiSr70)Kr&iwUu?b<U>KU%aabF-e><RTSw(isB48T@_J2A+xlW?j3k(l*<R!VOF0n*tB!o!GO{+hmn2*c0Vb0>P+6==l%6+SC+fkQ0s7Z_q>Z*AoWu9)9h0+PgKSJilWK|`g`28tQ;+hqhqdY_gI+2RWd~5`RpZ~rW=)ID@jAuoS1}~NaJlycQT~2=8w@<{Q*e7a3~TT)H>9%m2D`)BLhDCL2KDp-<Ud*mX7S@R*GU6cP^mEOJnSqO!lUUPr|+o(GQkMAW(ml0e9kuO6fwys{cgD?aOB{#$zRC^~uN{zO#sW2s6E##4czlZD*teUOA$NpFX3ZsIi&D4?Tp{(f63U!(KG_A)Eh#9_c_p-KIl?>6m>@WtgK@ipL{4UFY)2b7q+H-C{8osaTc9)p6B}^0)o%<8s2G(#~@8%|PJ5Ql1bdS1W{GWleJ?_r&et6A#&Tn|f>K!Th_7uzhnvpsIUTduE6Azb0Kzu#hw=wUoi^dW;|uWB=`|niC{S_u-2Iguj0XCKjQkfuBT%Hp%GFm}GKGZ~FeZ!doau6|uK3Y?L0C)I9S`B9Pb3I8-hP)%8ibgQMKCC`PvN#x=JHOp;R8)~RoH#XVb~U_ibAOKLD`vCY^2NJ>Gy!KFC>cq;bY4&<CoNrmO9V<--#d`SnEE7!2yla7SmT&U>2QAQRK!A14^dq`pdb)E)?dkSf#Z*-QGS?q7U!jPQQ3gqH+=y$`0K>^G>fe{?}Y;ldaw(H<F>G1k=e-kzaihx5b7o+p|^&5d_u$ynl{M}&3D?w&Y+-P~lsEW(g3~)!RArKnIgN0YmGy-TRo(8CR_H&QQPSLA&3zCu?-tw`yP2mURan-~NbsN;zOc(>;mc;Kva}F#(jr>z0NImBO>j{Q0K|%SCKX#oJ3wqrUleE1|*o`tAiEK_W!g!u86<r1Mg)>o}W$WYhxo02E8AQ8#48i(_dO!@6Z_o`sfKexF)49_wZ5og^aWGAm%`_|n78S3;g}^DW^3Br$Fkf+7r>lL5ECW068i72AQe9Q6CpQt4R68SPbiq9>xPmT$*QwFzaG=<eTk@Xb61#cyx@yx;6%KzP4zmwe!|dB-U8peY&67`fJt{z41;rFwK9aSc|D-WpB{}V5!d!-I5H6>&#3d$)6y`*96wZ_ddiAXKSG>@I)A0C69a|(mqr1<f9tJast*zuI%qQ92Sz}^uu2il_M=<gDGTLIM+ueCiV+h&inZ|t=K{Q#%H3_nW6d30YONRg45a|Jn1{sKg0zNQcQ@S^O?noq4GS;q^BvTw1x+nzUb|0F%sS?sQQW}~pLsw&!ZVXFbR%yBmyag;oH)q)-vLnvV4OT@w!c<@d2kewGdxZv9`q+A1K_>OlCL#CCCZChZaz*ar9y`tedXRbfTOz2tOu|gq4~l0J`G;S*K5HzLFJaFE*lTW>tORn<DK>2k`jI}7L$|AW$Wad&?Ij*8lfBHJ6~tKxTzZE~5uCximz-)GMlFHu8-azLl<Z0IwWc~qrBOR@U^Cu7OP+#H6sc5M937)@w<*5jQrm$BAr6hh4G~_QxP4MC>eA@PRnOdnvm#^1T(eMFfV+^TgF)zmoldYmO};kG+EiUMKne6qo&8DY*aCpH^dCRxLGtA!0fp^@G-0wBxO5@1|Mt*JdK%kphCwey%@$v_RMt=!-2<BYU-aKnN(+y%{T(EonbO8S6GV+beyw$OSq_ut<H{&*27BXb9YBV=j|mu!&M1${3@vKbOpA!#;Qe@9wFe&~el~x&R?@)>)fN)~;ADzv<AyONLI05pf-`)3{JsapH>rU*h``&p=!HxOifO|^kQ&~$i+zs4_K@V_keSsU%H83s+(!zjJypETj9`8dh(aeI_rn=XJHVrFyITCt$o#+{%e%Nkqco)l*)}5;*I(Q$y9bE|PANh>gGMkFIKSu_xkhBc&mLn0oajmSwd|AtGwzA8hEZgxU@3IoOEn*Nnh{iU&E`cibTT{+UA6Z64-ih$>h5#W-QYd`enU12Q&AvlHPXq`$kJPtL=oF9OVI`S57D|_xBjALrtTBYXj&6*1xNfEE(=DYdkszlRg$k^xv2T29#>e%aBD%q2ss3{4!%dgXq4M%mIR5AL2rgmBaQ2^I|mNLI;sMiw5@~bQtfMOx_Hcb^$6$sqoA5^3Wv3dEtqS51W{-}2YiUk;EINpNN@!5HnYXGhygO+o(4SA0qS{77Cr!Nh}zug-$|1~EiPFQ%oCE?GuT_Fd_(oj!Pu)s&+#I}A;KR#N)4uum#B7kZ`v98y=jy5CCR1#OaGw+S^-P}T>;ahGO@*F_p`TkVYF2kCdH|%v(C?ub!MkCcd~y!+7%V=b)`~i3&&^IaYxrte*8CAa*_`s5JI3}9|MZCh$|c|v;tr#D(HDDkfZ=GOfX2&6!AbSWw2{%;4-Nl6~m_y<r8XG$0Px&S}L_{Ni6OAOjdo^R5bQbJ0?3tMDc<RBJMx~W{IS#Ohl7J0=I+9ctSu&H)`30pf;H{7|sS$p@~l>Y_k76?3_Wk!IiDrswR=^;-XS09aCr6m~1Ku-fRYp&xTqt8co73{$THXVW-%#yTvZc&Rs89ST6d+PR?GO%2}NMIz9;_^%x&xD87@wz7{B9znd3F-*YSvoO)>zhAQ4v9RQsSEE0#%nVBYWus~tk=}esruT%CH(l^(e(keSmh$fUn1qa)@@7EUgPj=pvkI%&in;HImz0Rc?dol~<?%Cz%{w0Am+r#wm<|tzb)8b_s+NJY_e~Q0+EB75f<Cv=g#p*Pa)5V?t6dSH~E{>H-)BwSY@hD8iOn{A2_x5o=Z%#^qXq$sMOQ*n6LV|&g@XKZMu2pF(mLLqq8Zs7Rr!;UlEy_$@U3I2Ayeggw!>F)_pLf@4#{VXa0Tm8@>S9HPfp|D77Zs0%UKf=L`#<(sRncE;{i8m$>>m#N0TlMZCi`jh5ZbJLQ-7=?xp$A2%%h1MbU@>PCbH?yrHJuz-EPMA4_M%0N7~qfY%*4@+S#+eJ=&JSLZ<w*AaOZ9I#KL+a@Ci6MEfB^I!?O3u*Q0rHxAz#qA1XOui^Une5Fi|RaM3I+=EonW8LR)rUoS<F;WT75)lGwg`oAYZMh(TR{`D$rRX2c$jI2Nd+OQ9uBCLB|30C^Zujl?Lp{Q7I-z{<K^gzO2dDI=ZZ4$>(c%AV3DI4Mi$6M~THeZ7z@l=nTVPo{I#bjWLg&cr>ExR;M)wiu`v~bjCH$lKS{wUfjKGNJUVI%<v=6SeF0suKp1=7IN!yNNods(P))l5WTYlWEkJZ*h2%n+`WT!4H&b*E-jJ0>eEPsZ+;#(C8!yazjO4`~uXj>OLtm-@%>tvRPRnJBoTmZXdQtxAQXBeAW$;VC%AqPPi3{Nl^jI*%B2g~p;%CNIRFdl0`X@!FYNo=e)tRWhZMur9n{MOJ3&?Hbg*(k;^7cJVz$aqV{uH9GeRaI%C%(l%;9NOY~+3b*E0g`I1Q|;I%d7yl1%|tdyG`z7<H$D;v6R_j~1S~}$!30lG86qOpNQG1@Sfa_)x*h_^L}+T}(;Xd33apm$oHI_!PRc%v9UZqsA#07KgE0cLtPv(65&XRYgLVH9VlgSud<^p0z|PL5Bk)+}0TqWopN~&MDrI~xsdTa3bSNivFX5yOU(fFM+GV$v@E?8fNjjr*kUFRDvL~gppI^e@^vNh=vxM<+(ua{wZ(n_WzBpORN881ZlhT)P;z=5#bkRi$WwWR5O>htPeDdeymfp?OY5eYYuDN>Q%;@RR7$0;uCtiQtC!~}H{=K=UID>*cK|nw%A{Yh5gJwcA0eNhN2sUBjx*D}(qcx1|2|~XgJQC7T0D2CGGanAk!-gZ^l4FNti;aVYwy{hU94yZO1&sg5ug2Q?A`FauljnqSLMjur9abe64Y@cT&~@AFLKR}2r7-G(EprWuptFrEbC|Oz6NO=HCR3qVRG`5B9QN{a83Cnc`C?07$nmFS*fT=spZ5*^28gx9*1v(AvjkhB=UpL~f;AI!@}spPf-6K!-Uty#BhwmSy;cKIz7NI^lqamj__;9yKmema02~~X38djzC=iKdX&`HU$PS!EQkr?F@@-T|%}Rt-8ZJ_+`Vs5cp+`;KZxKHln<A+lW2hE?L~09pC}~1yjg3^M6Xn<c>VTA>^MM;|ZkWL5U8rz#)cX45GNfKHXol%@BQtz8cp;%FZaGxfN8_|gSkNG-{nnG@mM0pbu&aDayv|S@mse^)yl`S}Txwut;Wul`Xn55`h62oP>e&-ZyHJ>4<fei^=Krr!tq;+*ihqLCT47;^i+>L8oHl-EJ_%btgclu)6@~Dq(*w-TmSu<(qgt>L5+%#<g%WVbWcaXtm-h6wixV&ntb%=mn7~WIb!G{|I3Tf)ErHp#JR2Lko~v4IFzwm31TD0zq1+&HNUz0_$ncbCuChoz&;-J=tv0lBNEjI@nuS+Wly3EwN5Vv3DtyL7Rl7`2KhzfX2JxJ>IY-Qg!<v`F5-7mwGLIta^0)B|cuanW8I8ANRgzf$md*!YK%T+5;6cQd8fre>qC3h+92|+@l!f2wPYrp&UMnNn$kWh@cJvXA0Xe?1Qve_2+MyY|&S!N5MFy*F$kSbd-4V0~nGZJS<FQ}%&R+I$jV+^KW<4O&!{awKp#q1SVn&8tm3)KXyJ8A`5w95Iyt?H2WGqnF!2!B4p#wrlTtx`$$24T7Xe3dhE!!00EYVyUStvkCE0#QS(?+y!t`b@snU>Z2?^{L>;+j;w%mn|QEI@9ndxzo@gWis<ME&c)i$fm5si}iRjaZ#5P!>*(K%Gn;5RpS_9`4)XxzQC?9g@)bvu5<`V&biTqqg1?>?3qEH&QnVXJf_`skjK$0UO@62#QHD=r8i&tyJp(yheg565tbWhuZ9A_dPl9!$Wz6<W3Sp>Amv)@Jl*-biy*lpl+mPQ0QR^a?Z~qBP7s<<l@2hzREPL@d&^oQ!V_XZ%03gjlHfRxYdH-lGx@487c!skQdVMT{<wvMjAU5;eIVK+anHyrfA~xM{5I@lr^@~o<5Ae=t1<+C_#p_xfLl|mKQS%s%1Cs^%-aJj4@h^p1QLdLG2o<0`8cZg0Odt;H>^csIVTWRE(D2aI>+Va#b#hiaO>bOjCnl6kpStmoUu3aFfIiX$eS{S985XkbkXn&M)I`)ZR2bbI^<d(gcmn4l{HTv?D6_kUBAz+w^&FIV&hbC$=tXm<l(~$=VT0a_KEV_l5~{&z+=nfqZrkFi|2V0*xv4lLyS1U$Y=A6y`S9TY}?i#Ga3;Zsm!>pEqu@5j90Y_&TTusOjQ=G-ufV#@t?wu&-!T?Q<u$Wep}Pn(Vw72cNez*XX)~vynqaJN=vx^VJ7DXz>OGPQp*r;zzBHHwJ1Uqr{W#f+6%!^%EI<01sdk1BexhH+RP3Qu*Z(KEKm3Kbf?Jray$tty2$!GkY*}BwBE{EOaw6SU5^d!--4S4tP_<5zDE0Oe_0$;*ljx-mt_S&snD(Wc(80?sIvf!#g-589h}1r$bowDXO`Jv<%=p3}?zx_W?~RS!-2t^o~MFZ}!MD)Y)V!BQee$L2Iuz%C1=D5&PC<x}}pHVP?NFKc_=qtOS$xAsW<+(jA0q%ol~v2^I1y5Dl|MxXQ#X_$ac>D{HW$A=1J+%0{(H0UE*#cYYD_y%8+ZZh~XJoWzegsL*ynQ$XL}1+kK%o}h+=-7y1x1w^gx5@R)+8tai_Qfr5Xq#_t`T*>52P+|nKb$sooPO29qh{w{^e%Uuvm=!O~`v41F)p}o<K{1-+E|rLFBr=nmqW90tPk`<$-PZ+(*5fMz{4qsQ3pBIh*O+u9Dwh$h7A2jT#a5~~L`2DcUR|J_5?tIenlw_KEhF&JB`RG~oEyYeok(UwE)j)L$rzu#bdOwxdFJtnQ3(cI@6pesjQ&yOtW3!8PfC<FC{BW4uaUa}KgWmRoRf?k7IdNkrI!#)G5tjR0x%iXu9{0_op*bh920+QQ>fd#O~`Ch(}=(VYa?!)M(>$U#ciq>tBSfXr7c_V(E#{jd(~|T$-+!DAbbYIl8}4RA`w(lJ_>Rt=af>#j;zIY{#sp1k|wRQ7ORs=OR3NyML}2K)7_&N8JcNrG=!b;Pb6HlSjsro2}Pc-Fbe{TsP?CA8%`=`lV4clDL4)Ix^vhl-IkJ26fGHp=XJmq0u>`Fb^Y~*f7Vs#+oE4%fKycH1<5dJkoYa^0-Bg$X!OnmuL5XO04xNuj4J0JFt;Zk5aig#z%9Ja+?_^9`l*q}m!EH9N6C&v^yA2i)z|k$iy{5MnYDlU(&lfzbCf_~&R+$HOP7#2e-VWF(*@pz`z2cNEjWeTr1<@woV(?{NNs59M?ReX0ce0D!wm8ivA<FgfOA8Q*8454^p;yGENUgnoa%T?zo##SQLSI5=#2nrbaB!7b+AN3S)e^|nm(c`1-T)%jw7GOSuu8Q0}eo(x?@R>_IE~4KZ{ki6M%Ffd2miWbzh9G!5AtERdI!X<TM)1=MI!MRRA2KO5E*ZUg4a3v9Q9TJ=B|}Pj1d|O>EuREB5Qq%;-wkK3(*K<HVZWBpO@o6SBVpZ_+<XxW{%R5IH6KR_L4c=oHsvkN9H5p*RZ#TTuleJb$U2EFjcc_2FnxlHMTZDF*$5<@Two+u(c>cQ1(Q1NFB0h5r#|r2ki#uPNHzb*-p*5CZRFO=^O~XDlF}=NlrD6La=&hK>13Pqs(SrV??C&tOF3vl2<*zm+?)2N4TY3S%aGcRc*q+Lq*&ldg)3ZY9N?ibWbvkWW%#DLpuq2tpqo#*lmgst4bxeTmtIT|Hn{%`I4+Ba4BOy;+L6mc(m^FvW(m-kiH1#d%EHY*-!9Qjl`lIgxHYfMo(82~(Zai2-Rfxt)dEP>8>och$W#=FuJ6&i>G<bO*$T6f<$e!>@IB`r~O`Eaki;c9}+SG87JqNoJ3n6DfI5DqFrh?4<yg%H$D(-o$!dZ_Nl@lgBQ+l&CD_+#Y)p$jkEOU*73N2_BGZPfaVbO=+F~;YN!<-E+j&p4;tW^ljp*%3t5UDj#l2{7mdpNuSy63D(Z<KB>>D@Lz{z$`$DEYcm$A!Cd9iZRd!b0oK_4nZSOc79HlV3=~u;JKqqe^Z%l`iCxwDgv72|Ixdfagn9;``!O3H8Pwfi<NEu?M@n&bBJ$_66_M-Rg^2~nlu|Ar+9jvST*FVLA{F97wJ>x<n%WGBOdufD=~Sk}c4?~0j7N{&*B4gM@3({*(3umAP|xJ=6{T`df8Ix**AfXoDiMAHQGa_;b&?;ImX}yw@E|>ZR48MAR9r&;3;Iso4$}DT$*%TBep~o3&FWh)d#VnyC6%6qUPbandAAn%_aZVM^bNcY&Z+9b`4r1IDs)AFKFXz#`U96;`(A*h61{~M&B6Z>py2YtbMZ;_>fphzYDALTm<*5%LCpt7-t1|#<r=Lagid9LR=vH*T&26se4?_q9P3=aCe&wo1kmsfGWkZ5sm27oO|$+{g(opM2PF4}<sE`4icUUN4&x(ui?Q=|(oWxzc=|Hwf74Qb*2-osNs?N!?1Uu-qsWqD@@$PJW{!?uxmn+AewRsuuI^Yq;zRE13hZkHlXTI?2>6z=a7ydRnYJM_p!Fp~d!m(w5vtI)K3>R{H+_`OtzrPSEI?Ct7Yv3~pvx3OM_UB|m?r?1y&2HJv%uQ;Y)Rk2iE2-(B_TbUOV$eH-mhh^ytUTGxv;U$SqB)coXI)SRjr2|!-^@V03OUl7*dlyo*uf1gAqq}@!N44w)Kj*eMFYpGv$1AMk|u&lOyv{+n5@(=JoO+uixasX&Uk^_#l@<E}~c9lX!IS|IeC7uEKMOsEq`qT<GC)A-1Tu`OOs~4h1^JpPmV+7>KhZ*p&xwkogqOT93OYAr~n3mI!VLGih@pocw@$I=0hdQ?lupK1%S=ssjvYK<E`!;j~C;R8je;T(^NGQI|)Nd2>Yv{rbZ3cOp>Bupy}YyV~55RwzHa4wN;p6K7Ydz<~)sj-kplTgsp&%T)_Y$5bZp5Z&=^F3&-^u<HRqbE+7(K_LhrZvppclA_i4jjCfD#A5*r7ZGkJy9<Q4nC{3S7N7?Zn8*l<5I=_Z{uy~BWHaZVN1LElR{^kL&~>Lk@V!)k)Na0jm4Z~vs`{_Oa8WbM*A+Vb<v!D}m1_7Q7uiT0l&jQ$hp>ULx(8x37zNhy=TkS+$p2iVMHwK<ENhbuOf16RpA%2Tf`T#)F$+!FQq0E!L~DnpF6;K3d!sF3NkcdGqKAoWu0j;V(sOF`<okp^bFb<$X7@u0(LI4=4?<Y=2n;}`=z@eJ5}<=1cIqqO$1;m}j}UUBSyjxD)pg|D$cJVrRUye%zZgffq$L$SKxWxh3aluplI3(LVXUmrU(xqw#nBc45zq(r_(ST%^4N)T31LVcx`+5|qt|9uk%q%Eflts~(h&EcwIoNB9rEjhn4nmj1|Kh+H~bt-G-I>RZNmk8{u701c$a07OR1&-=(5EytzAqPY_T^_S-v8|oJ5UKKw%lzjdFVLeJtA6NghH<@>VrJkj4u(K|4zWlyTp<%o<9(tUNq&FRNjdpXK&F)^!A$(G0Meo!3NJIZxFZ&BhlVsw;sR;6D;LI5vr|W|ioISk)Xh7r>_A{%ywMNoJ&!1<<fzNK(dSlq_-+76yqtG3@VfPH;~@@FW(OR}ygWcMZ#mpLx^qFNI)87PRL<K=&jwl!{Q}NvV0q&-qOu9;=}ByV#~OV+92l{VSWTtN|Tbn0>@*CIM7O?P%GxNZzBYKgQYIqh&Hv&e9qPH<<>_WXOhs<ZDh4R!mWicVH|Ivb<Kx4e~1M@i{wuhB-!29}_D@^{2Oy>O@mIfQ}t*m7p*g0l3FY5}+B%U(R8ZquRB;Kf(m`2xS$oszgSkvV3}Fcs$N&b1G%`#TM5UowC!rj%`v|YG)l$nN+Njt-v`tm3;(=<eR4CS`R@i?M1jLTmIsbO%J!8|KivS8recO4=2~`1~wB0R}#4LLI+6A3aJ$@4VzHLsGM9K@v=~?3d)I#ArDk%ZbRUxP8Vg539E07A)C4I6TvxHiTg<UYdc7B!dv2iG&2_s!`0!?Q4wZ0J|xdU+qpW;sgw;pf(pGZb$botJWki*5^w8WzqO_l78@_>7Y!2l$=9m`Dt`ikMDp?q;9rlKd=8M<7N=3ZvQW&_;)@)E+ZewdDrBVoGf^NmryWScSOs%#=d?JT7xl`qNz2oJe!h}|%2fswmQh(7kz3aEla~a>lgsMM2xzH|iP`xuq>vSbvz8MYkUWLK>iFZD9TY3-KJP8^rAj%U<y*bQkfnowimJoGL*A@Q7z(zhsKlb8ZcZA%EkaglnA|ikDX85f`0(o^V{gjJ#LM*=9`a`4N;4R{(v-9_=UN3)IaYKg$zZRZ8FTS?OMZsgdG@8{1B8hGHCVSY<%z{e%l`=+@~CsJD19sMQK--#eQw8Y_19=apx6fsNuX|nz0O<mYY+v4NdmkgT!?fNc0@D}N>-;;j7$85`#*cciqG80R-_#6B6$L>fw8iG&zeGkiKsWzPGb%#l4GPpI|#-vL2iL_YI;^<hEp|U)zlK0v*@Cfgbj-@{KK>I@>%42JUZLJH+I4HB(D6F^}M`{+*Jb5>Zwf7M-&PVgjy*j>gc|#qma3tLB(lpdbl*p=1zrrw>f__NEp-3#<Y>c)Ovp+1KjQu1<i-eSVre3PwnSHm63UD%4tdY?pMYEJN$)$bGeHf3&4}vcsW00$?XIWH{<HAI<5r$Qgv4Tq*Md{LHewAXYIJ_(Fi+eGc28pdFKiFf;w^<Q3yF-uR&M=3PJ|?0ZFzqS?Mi>fk#3J?*A&8$9^b&XUdDKqy6YiaRd);fU#;eih@W80Tef)VRiY0E$p*H#p7E#E^Y~PFe0`_@7wNf3TU5bjYDu0h>qwC7K{%jyM$Y(e5kVXGCyE}(*x;R9oL$D4uM{tjNarD#)s@1vfOrQ#NZY4g{c;emR3p01g`QLJ!gkcsA#|n&HzB?Bf6B|roV!WAM8g+lZuJ~J^h*n??~`%l769^1cyxb`Xwi0kJ%4WeD{SWxVHw{%9N)X;<0L*GB&FEBvJrWoF1d2;8C6!D*BUHg#G+77;OWPMUv4YBHLf1Lx6^3acD;cxP{<25fv4QbwG$loSUHrTdh6J>)Uy?9l310!8V!V{l-mZBz~MZ!%!4P@45#Vg&y~^P|Dz)i`oGq1|A#~&h2YR5hhRlA3!&cpo-^+Chkwq9Iv=FFKR7mBKA~O_^Wf`aAN*MX(j*lZE;20ew9%hM<gnp=LuzOSOADMG|2$v#S0C_A|WGyhQ8%2L9a~HBs*a|;_kRG{<si6xjK9cVBQj!D&Oi}*d4FYL^PrWzRKV;oEt76rKW~udS+YG2^r63`z4OPs<pUM`G~?KR%1{m(#8l-srgZ)ArgpkGnn91YvIqX8PghjAVdhW->+Pz)=e|mPl}~O-G5ct21q%EsOPEHWbFwv5%dz>0M!vEQBkdJ2e~`AU*dL{KhsJ_TEI@l&ETN1)Ni}=O^2(k9)Q+GKnF6ZP?M~x`@(MiU*Y!Nx;A`70`mN2PPD80cmB@fhY18;?eo|ackSN)u;C?ew-thYYx1-PpkwPxG88%Tz+Y$wd&wHY*Za2uQ$i_W_Mu!opMduXahQPoK$%J^fw0(!dDBzZ^8+rE9g|kH9ti`pY+aNfUW-^fD3nKKhlgN50Ejp}j`;MId|DNBDu$+NTf;TT?r4Mh05WxH2K_fC5P9G#^Eq6Y7J>t@$2_mICrPck1-xMh2EtF7uRN$MrwmG2#BgC2s?8ASlcq#`*pi-yE5dvS3j1djqhv(w%AHM)!axCda@qI^)Jq<y;Ni!9SZkaMz@ILedk2DCJBPtM-f^iFb$4DI)X<f=G|VpBRi=6QZ&oE^`5*7tJKp{lrUKFI)E(1v_i~@vR5R=z0f|glkGXl0u8I^?F?22FgvF7Pp%JEINI7MWVtqmuKQmT#wvLTy0JS5a$Ym+a1`>%|S~t8B0DNpOBuVct2Mg@xSly~qYan@P;UdB>8z!$HNh77p1KQHEilsL#3M_VhUGN7~P74^MAU&>^J&swZxTwAoKh{(huq_45s$!(U#uEDc_{fFkRFLeksd!Td8MU~GOmK`RJ&*<iHO3aXa)hZXgrH~vFr$IgbFVz>Tn`}BNhpQ$Ck)xv_XEeJZnh2pP@qst@<a?6CPk)r6#fXysw6z!0T`uyer$4)_D0-Ya%A*Q^-Pyd>DY9^$fTq(qXX5y#_un&SM+$g8my!?$i*(f!04e%Nj6iJMtDYAQY6bQx0*FH&(v(NFWC1kUV5UY16uGj?j=6r0ddCpBTKmCtV}tV34S$uAw5+Kz3l6?hW-jWd95ge<Iak>dV(Ly;E=6s#&zM+2lWR&>9<95(e%#Zv`*`=bsLYL#gFXCfz&E)X$I5u4U<G-Cf!5%`{>i#XU+<izR3+;i30utEq_q08bNYZ7WAcCiePaZ8x+>Mk#Nq&tV0*QJmgTZIGQxi-$*&;1&Z>%iu<l(t1M$yjoB4dm8&4qatY{$%0<QP`L(c~@(nYD(~M`CLarEPHFK6K^J`%Bm_q!rK77eG?JD;X(&7zD?}KgDN<RQmn7Zs>e@A67{_XwBpMX>*E8wFlu`VOCNA3s6<;<p4zZVy$8Umt6FfkUzi7^iy9RTkYCxyP^rU#XRSuq}+GqzXp#J15WZIo>gvNaj<Vcgr;3K^pB`;I!t89GXudBg}`k-UNu8kjt77GYd5XjyM45aXWwVih!T^3hZovA9zI<?fd%=bPULvtDR(BR)$YU}O8^4a6K8bZbvG_CtcnvpYHOBz(tI5IQLzPf{mxdsyT`Q1d~};kRg_X87|K0>Bn_W;Ew2UA7w90pP(W6$VA!!EMY{@15MD$tCai=mJ8GA7T9W>ibx{vwxeAZ;GnQ3)oKNfV#Vowpp*O@RG%0i$avpUz<7Bjm+b>A&&68b3`=+!R3%L#0`rUqj#oG@yWv)*F499AeDkckR*5lDKkYNBw2wk%F_~hSR&`G-r7_Ja{f1b&GmF-|NjHmVM=1)#igBq>Xz6vwuc9tk|F!h%CkvN%_Go5Imqo>P~Di$EFMf2m%(jd<{l2H@M(L<Lc{x0?Ugl=9CJ2#1Iye+B+?nG_0)7#tU5f8xp}Ray^O4uiyUTQf$0j!Ic1%j9p{RuB^;D^O$HWk;QU0WtRa70Be`_L`?wOmDeSTF6;YgKo_Y@~XN1_ndEyWcno<OPW21)?)<cIW7&-X?kwtwbVZPlr(cE{$qfTqgK~U(IzGj)?A7fpi<Z)s&)__(-LQ&ytZyC-Mj3Wg&rH}w~!~sSl5=F45krX^Y1i<g(&s|2rm@X>{`6#m>qn+Ur@AdFmD63q`n2-{O_!~vHM&+=PjbPu;z3SN#*x4)NY92v1{3-;PJl>qoz6r+TT>LQ3glYd0hrI*`p<I6m;XpG@43a(yviAun9~2EC-0}SLjXjFxkbl$3Zz}IL_jI2`i+{5yk7I!bT6MQ{B?^pGKr01zMQ;CxSs8?8@j;D7%v&BoDI6U;Z`D+oQi^Nd>RKtz8wEe}t$?P44F~X_wMYcvXx+~9gTp{6MC>dOcF@D5SUh)6&7qcfrwYc5A|$U0H!^o6twzE|kW3|?iuTx-kADonGHUZcImE)ywpyj9bly7vZD3G!`GZ$y(%(F{5J~$&nU~CNtyY}U8rT9>+e5j2(VUlXO_0pBiVF;X=5!hF_7kZj4t&FzpoSlc{-`M28h^}Eqvi{IDY{XdpJ6wW|0&U8jG%Cm9^)K7Nf5>Tlr%22_804XV?wefxm%lNVkE}k%jY8`*hLTXYAXv!%$0kxXmAZ<fEX+JjMvb|!ESaRXv$p}BK4xETp}e<4Piq*I{Q8fEqa7JJnniWW1+i!?382ihE@mHf})vpjP~Tv_6vkUBmp7g|FM?=ll*;7Wbe<K(#0d<&44hMQMHg&YNem(>8R<dNI}1G0*q*cmS7%WWT1&5_#6o6DA8TjAMzW>qZ#TZfZGcmIgf@NPFKY?NDdPs(@=5_V15_s9VCwqcM3}0!$Iqn&%5E<(m=zyLcHhlDTw0R#j_@u!sA<UWOq$24xa#2DgBckt5Z3TCKz=d8D0S`<sPB;l(w)#>K$_iCxRfX^do@K^*18=An#_XvAw9vh4khG2pE-EQ6rn{oZd>ONEJ#;3BT>#N$BJS)Tkv3O*w$0Ixb<4<s#5TwDx_Q4OF74Cz?%pry`+K(Xx92+P1U=OxV{WF;E)#2wksBr8}q8HC*^^Xq{xYn>`lki0Xo>bgZm;%v~pjcP6UNvwZQ<yYM<iW;t5fil0)!2%Hz(&xa-{GEt5a_vimiDNStatkQ>Tn}MGm@apiZ=ATHr{z%%!9Sq^q)fO?m4|#S;+4C=djX<Zv(U~-a+&hDI`5nwTz*l|kWG&(s<*3#Y$_qzu35Vc5;ZqoeR2i;eW>H>jK6TAq_>xJY8C|~80%fxqzxo-UvcPx~V95d0hpOorYf?iz9rX#4{acvV5r@ByA1I)zq++8MFaxU~%SMSZgL&VkSR8uKXk>Z|iW6dq`h<yqX4Bnv_9`<z<LK9_fs<zRtfVlelq3&{i2*G{AChj>2m6E2Wdnl~qI^o;RXws1WfH{}Y1R5`c+Wn_=oqVHpdmaFJU=1nVQXmFi2?7Sa9qtvpQ59&6%`|o$67Z5rE$@#t~nhXE4ktq5wEoPa6}^BNJI{T(W?bU+RraH-znwkN`t2jkTZiprz1W8(Hawsc^E#1*9d;t*BFVCiVrGVx7MF`yGMTE^7VW;0Y_qeYOP2Ac<HU6Dj68xci`{t4_t%d(7w^xTI#=3U<>XPxz8=Gyfm#4N@wMhc1p_g9weV&2pc39ZdcF(w)lnQmMjNb+H@VA>1PYof*4#^G3h>XHhZW%5s4mejDVVTkj?~z?f?Vlh;r9TI@%$n!i#<v0IVa<CG24^A{eS=4vf*J;<5sxQIn7;^=sWXBSYFW3lJI4K2mT!5N8b(tbQElHg+};Mkh=h8e@dExs(qq@8TfvqANNGp=nTDSS~W)=^$e^vufy!Xl`i~JPrraeoM(Mzsoyrw914~72^UUY};2!s7722LKGJRr4DVir!%>9l$7W+pX^a1fW(DAis?)Vrq(Z2QkT1fZF=FaRN<_%pC-MN<8|q<p3lO;CHcXG9O(|M<XioZwHIhZ!Tqkz?aZWz*VttOFOq;EC$EBnDhSxFQwjIb27&3$^)Ye2o34cW6is?px0~uJuOX+YYVQJlfcT@+mce{5M*5Ad9-w!F@IhG5)wD8Oz<3`mr;)tyoKsBQ3Zl6tJ)f{QBiQ8QA_VsRO$(Mmkz&F6@F9St3`weJJm;c`0vHW}$4+^=jLDmIW1%+%>E7|Mf8Kzhr$Kk2&|camC!y#M6>p<yig?Kj4BqrXR~Xv#OVirfH(mZ&ddbskpNp%^9gupHh7zN51EO!i(5oK!r@v(WC5?KmEag6J#zfHAQT1%G$v!)61tB!zW??iHc2_y(PSH#r>^e`^*fc3NOi^RayfaKU2Bl$eK&Tewy;^tNjx66ysC<<fAj^;rqAYIV<71OD?C9o6v&KRqH?+A^CM`_*>p?6VA7kR3q)P$`_1m?2E97NXIRW$2ga)#TBZ|ybLz6XH0p!frkVFJI9I)LV>e8cNtDj(*8hH;9MIt~zj4~3CH1~S|=uS-}eI=;ta)lvS4w>$8-ifOsU8afSJT1JW%VdHvTUo0MKTQ`vx)M%{V}?66pTf-kg33*A4fJThEXeCJX-AF*F~)nMEc=UT!uFtzfC3)c-Kb24Ph{0=_m5rY6k>5QQb)4gwDg&y*vLVf+CM`Kkc!hMOz=^lW|kDVlQgkOnnLXhuS6198RP^-?c3eS5)NhCL7R=*v+jEkwpH}lb6|6mexrr@w1n#z&j`hM252jFrkBrGwKYMzLZTtr{WK16al<nJjqVC#V<?Al*k}nPq+=9sWAwTookWpWSrT6BhN1LUhyaM0^p+w6rPp2>e2~z_y;tuc_5ioWv^{_tnBzH2XLv<4cLxFMG%HP@*_#kjy2b{21qAF`+fvS!hSKvkC;c051pa892t2$1M0DiJaV;-RwVJcdGCQ|qO2i;9KR$I@>X1%Zz-|{+C8dKwoA)1bKnuZNt~ap7OU3L7T634%Y40<^dSR58(&6_+auu}2#a;=0($v|7lccTR+;?z&K)<eyIb?BmdIQJVrzdpiIO}UiZ(5&WcOj72mL<~)1$gh5l7TUl3-?(qqWB{GHdiBj?mr>DzgmW3D?-sTFw6a{shI;nOj;oV^>Z+|POXOiD{grzCu$9vRl)S;GK6nS{i4CL_{r$MUd?g`A?+wiG=Aa3M`g__H(0q^dRV&7!f&_>$<h^=D$to_H*T}K8WN5@<%oA{Y2jf56gt?;r4qtAG{gBSUV;{+;%(w+2B9Ofqn&F=l2<n>eW~xkVEK+P6Z(sm2c6mrPpXFUWwPJ2ppAo<>R$#j`~QK}>rc!mle=;?CFsspuQLwxGZKkzRBDZPUEJAN7D%B<(rb2gsnaU|+5r*2R{r^Qr|_#!tGIm%5HY<L7rEfEMAG6M@jauoD|ER}-VCPYRVv^siV3|ZJ)F7FKJ~jPzbigz>0dHc8psiXBIQsVJ{kUw!JNN;L@V4CK%D<bg@Eo4k3@EIv<J%Qa?(psfmctdKKKmLfdFb4Q}9WpS%h+xm-x$4bZxKWW*(nL3!EPq3C@9=5Rs$Kinp23sS!^?bC}^ZU7<V3tWYdoPrSr5(N(x5p(>klX1#5r!rltiqAiry^lt_4haH^Vu9EQB;LR)w>C3iO4zPdRO<)Iis0O(n)7;UfXg&#oipz%4<<K!^WvS=}MCeuTgH$YngH60MlNXGb`}^X$*E%2wZr>WxoGEL%TC_w!n?>bLypc+f3>p0ZqWs>3L(Uin@-oh@1^@xBV`oP%ti1U!T!qs)4mr1xRuCA72n-I`EA#XV@~Jc!5&o9O`1{eOLOhbtd6QfTD{*PSp7mGKEuF)UMHkcZ0I)xiYNy`}!A5Ye`NvdfhE!}liI$jzap>h{O-jk11fFl{$|?*vVx#G;XVrlL6_cq}>o0-=?=Y5j${bjy&nV{sg~kZhMBQJ1(Y^8Ua1eqM$im2iTn@Gqw%vSy!gWiOr8V85A)>~tv;sEA(u7m8dPq>Eesfs^uL}CefCX7mgEA(?J|VOuZiX&6Xx-$%MT2@~RV2q5kZtFZBbLpj(uhlEn|Qx<G4b{pgJ6?8{&kStX>J#11V*o#&QP-7NArgIIP-ah4ZG?gk&o7CU%2d`zJvq1UP17wIP9Q9{;9jbNuOf{iv*fIA$dn>b!^S(*pHwMEEg%m70yklQ)CMe2e-=qsd#T?8Bmc!D=pLKg7iTWMLkmA0wJ^90=-1xX(hkrlD2I6z-U6r2Q7qHA_<9d>+%nA7bB6n(nT+Ax6Y=M7<S5$@RNvjYl)iFCZ=<2K&Z^J+dnvN_5z10`f8>RG0(Fa!Ru6dL8QW}q<C}#x!-NW4byQ+3tfOwnvVMPqx#mlTq`(R2Wv-fA``lQbUJJ}&B{5qsfWLXjm1E96PKc9j|8BZ+^iS^_-9Tsqy3hG=ZZ>BML6W==c-Z<g-6IBZtPoCNh^l^L<|G<kuw-Wo&m^KLWF69<`kd?$Whx(Hen|outD3?1N|ZF<&nKChV3yAfo04u9Le?5;w<W6qg^n0<CgU;rfOh(Loo0n`WYcBWw(1bU*mP+POGE3@KP?iaSKw7#R=V{9;&<Oxh%nn#09mG3|)!5DG)8%y#G1HITsmhKCxhwNF;E+sv7}kz35AV+l??1!41DKC*cCaFdWS+$_GTjM*@kx;~KfvEl0vV-|Qq|Oq6)+4`_7t$AkT#RA6%dZ(t`9uJIq2ptk<!>ge>9*7fTO#L|sF6?YZe*);<IKq{rs3M3E^jhdf@H&}!d3!;)IXHdJLMI0j7LcPc{=0O5pDYRG08n&}9vFAVf&l-pFdi!7{^66#`%_Gac*CMVurcJ%CxvUybh`QESB=N#daYwHZ2~jW8hGQwL2H>R_m5aAM0cd4a=DtrS>op;nZ5i2zN>Gs+P;rZHb*J%zoGesr=&~LqJL`}l)?}<QVqL@%hfXKMf%^uw-F~u*CEQ2sNmbAt2eR9EwPw!fy1X8P22RD^j6L6cLN8EEb2-zgo22ds1r8UR%_x-N6K<9ZTOo63(5ph=eFLvCTpguAmv5*TIRaC?O~^VbEDTRAb}15>D6Gwh(TKM7rt6K9`9vCTr}h!PV$~e~c`8}-MsV#qexhDhE#1Z_0nZo;R302|Y|WqY7Swr&#lRP&ZHILub@oJvux>L5X@pSS4=mAGmOgK}S54mPvuY$$wDt$A<&$Zan2%icaF!Qn0tTidJ!(0w$&F2Yg}@4N6)1U5L~yeu)kVE8?7uuQtMU@EqPFTpxP}=vzY(eqNZd<_T&>0GZ0H|EdOVKJ0=3SuaaWzYKPdR1TesVC6mDFsYH}{|bX;17-`hN8B?%T>MDzlkzoV#Nz>;9#-Cd6hU9CS2J?y|1tb!NO`AW&rfgE%l2|;E`d0yVO{9be!kVxo1cC@>kRML$eLr@s@%+beX-Jp|L-BDy6pyG6i4M}FOL`IYkV<blD?p7`UcDM^gTp=Q=hv&4p=oOafQx9l}^|#h9PLH77<D3_gos(%K5^+Z)erwSbj!DfomvgDgj=?oqO<}T)jq9Uftm&6ChNJ0RkfXSke2qTH$33`8Ml6fS)ACG$%oxw<#uDPyEYs#CNcf^XBJ7)k#fj1sXYdaTGE0x`Ld?=1HVuq-Vp!;kr`<0et2GGrQZU8V<qT;6Ckt$zL0eU++7^epkO6TRiU&Og>?_YoLOou-1dIN5kMs!kL5rAB&0t=MuIN)`2_voQb!(=usp@|Fi)Y6e)lo#N74%c>O?wBoYUv|Z|Fq{86(Qq}=sFej?eWW~OX?tZFu;OCmOpbmUXafT_gJCf+}he!KV+o9^96^OYGbWCI5C`FF>J6YL@z%sH1~|67fU{8s5wV{oO?32X&oa^BPVG0K=h$pqlpY>-!76=lS{-5aRnUVdNXv`UEm|(jJk>?6mf!gCObOOed=T>Z!++DYJjEFiA3DX$YXnZO(qippX8U=i-g_<4FeF>aH@D#RP##JNg#S`?V6q|E3ObHxv<?mSKq7!vLaA*d?bz@Llmi;luu~NZ`R;#1~Ge@9l3-4!uL?5)+Nam`l7Qyl;%k>zH=_d*&l4LWC8IPZ$0a8!$i3qvZS;0(qX{h+)Z@~0~P_eQK81rSc^k3`x}R{&AGWPwkNT%wL^5vcY^akf99fftJ|Pw)oNAnQm{}1OWEN|3I3!f62fILkD@$A7a21~GKb7EXn;-G88uV-&#t1w>CdrS{IRC2g&-CGD`74NFt|}j$IM3yg=bkpsqBQ47{TW?(<$x+yQ|!lSIXod-W8HtRrAvxKXZJ^gAfV$SDuO69Z*%5ud{*dNtM}|x_{#_kN?6SG`2ja_%K+9{t@_@m6F~P8RCyuWNN_t&yS>RBKhkk^n1#^`KL!Kp}SmPchl<7Wu<Z9NBRiVc0HQ!Y+Y1E{5Q~Yvw=AtDAT*a2r_lNx>~llE;<pXSCPzjJ;Q`kg^|pIKRK45cxM-6Q=y`Qlv0M6N#DXpX@>QFYP*rmMyc8k6-3*IeB7va4VnA{X1z@(Hv6Ht$sM$HDtC_y26%p9wqm^FG4bPM8+Tb2s6i%0g-BU<@r9&<BShmmds|v~W9j8ULcQp{IK|O{f``wf5=w^(7RtK3LE(yMaYvryf*;n%hH?>X+D*e(>u*XEx3RI<>S#;H$Cm@tGxCs;Cc-sEm7UWe#dQI7ELOhWYWC#ZDVi$8XO0tl_>I5d!A541-z|BT`4vQp7TaQ*8Ne=Jlur;i2{#Lj>Avn(hj6;9ee5;_?~o?_ZGE3DyP{rGeh)URPsE}SdOVg0)WAD*Wnl%}M`iAFkEeE#o?|`Uy|$XCZLaTl%fAM_pb5+`KNi4@9^>)$X`(>;{{suK;FcrMaz6@iGFeP3T6eakBI4&5Zgv7#Nf}XXle`JV0~(MPgP2LHzw-(1$1KtX>1*wv13b}8zPg}fFbFk3S{l}p=XfT0EgA7AZXh1HDY6V?$p#QF8wMYPNS#dkfk0-AuT~i<UDt&jDt9KiPv8%YQogxX!I^fAsvKYX##pHsxT|zSH(6Kej1I7mk{lolFNYJp6qypusx(u~lh?d_0ZAI~w?trLpVdFl@wm2SF6E{`L&{hdpm3j^5gCQ)!AS+0$$1fWkziCO0M^GY2x0^u1I-0q7AaQE6!ZbSlvj*22Ba10DZrDVh4aAum%62@3caUVW;sJZ8(my#E|sM7&j+!q5}-?+X=frXEEi;#5;}Vg-a=(F)B;4Tp?a_72!fBIqH?A}pQuOx4|Ss_q?TKs?Su@r#TvuQKxS%BeF$b3z$BWo;$zjq@S2I+MW<4(+gu5k!~s)QBDe`+C2BV<(KwUnFQ@<&yd*ksmX5K(F%ud4bfu?+j+7M|UL|(pu%Mac$_xTfT@(4yn|$4>qe=xP@0SWRMiSEJ8eT%GB~+Y{2&f}Oaky)-&0t-GsSpAZkr3j$Bjo{L5DN34vx%-Jzs8sZXLboYhFvuxOShHjW3KZn*H}~k&XY0I$57nOp{N1=*e<)Vj-x5Yc-gXi@FDLkX8;hD?$P(Qw7l|22jiBB|Bqoya}eoZqkz%|;uWOp;ox^OnZONw808yMb#v?BL`LAl83=GdJm+03o#(dg-~Y0#ayuBuHC7UP0r;&xZb*~E<|NkDa>?r0klil^F<I9vcnzI`ap?U^XFQzU)^$NiF_zUaq3*hoPIW7MW2~6pMbKWXfr-PSbg@B@(?5bToC##&L|%}r{Pyro*v0lJc?C`#=2PQ9$`f<oUMv6v{v<h*KIfGK1uo(8VvH@vlq^@*S_c5R-yEq!OjLF6f)aEdBP@kf^#RzB_Y9qdd0Aq!t($T!euPMmSo{tsdDE{)$XS1fX3rAA^9xqz^8{Bvt%~O&V`C_dB|ZGNN*M>PW`NfPe~>xepa|5k3bmQM#T0;>=yg9f)j1qEAIl#h(BF#&HXh2SPga*mdk4P%Fj+B4IDs#xi9c3bDu9rgovpkL_>2%DGD0Cu4XD!p`E0b6k)F-t`EpJJu*vq2_<QR^Tb11Ad0OHr(e{2*M!Ntj7O8@pZrvCq$aGCh)Q&PjcZ?5DfW(p?e;w|9=y@!X8`p*dY@-axiP%o2jn9d%4s=?d^+f?cL7qzJsN*V;Z*|}k{HI!dE~q#XXri|Zh`|JLrKl@-c9kM+I)}*@l;F?<&Zx!1TMY?097CaX5hql=i}-&W4I=ae9u%%Mnp-WKQs;EL$#y=rRu3;a8f<~n>)=;H1rGS!CY(&(+ZpvBGXn=Z@(T2Zu}06(0`i&5BOMohf~Z4~v#~Q?J}hfdF4&d>E+cggt6AI}R_%4mP4t5kBbtZwWlXp%7=?I*SaCGXu}MXmSA&AP99_-LRWio>bm`VZ1lbAaX5U%g20MwJXxV{3R@8bv;U2SrLO9d^W#N)@2m1_*^S_yW;0n{!B9yH=i{>Fx>895!JcbJODPa6s*j`l15fY!`q>B-Ot`-I)jU@xXGB4=m8ad2?>;;ZM#>My5)DONMndjep|MtwCoef3$iZ$xIOeU@A_P+JZ9{VC6A9J*=$tm+UUB{1rKS1G=sM1z#rvQWf4~|PwE(-S~J(`<h#^A`_s_q_?giuC+@%C1nF%BlL(`}_f>U>ufQ}Idk0|l9$r66POKwZ@^ayc8BQmYJW%mcT5<JBPAhC{={k`a(1IThA!!XH4>L+MhSH7u;rO$6-}A-_s7J+hExB#n|?#*rmNYC_+956=nuSMfSiWi_fHebCD-fTDP+ELZ&(0FR7~94kTsa`2YAkSW}}yk<YSp;Y$M&_=Hw47As1iK|4w2|Gf9=#=dT@!yayRwcw36$4Q(L{WR1w2M;IU!8XW5)|lFQ$I}(f7OYuYeawu0qQ!pu=y!h^=d}n{XS6PoI!YA7>(Uxuq6jfxYDJdq<lSNj|dgQv{}P&rC-FK6rqX}6<LbWBVKWE4Ka_@;qn<(oRiP<a8D^z^sW90xj_}}Azqt<CkjE?nE5|=BAex4E*LuXj2}ky4YJ@*)67PxnAnh#^M<z5PRWd;{|c$oX5APuUi9sNNonWCM>WZJQF}>ebk<Bv+!-o`h>8s7(y!EWO|@|ienJ&j_VE_7rk8)ck<WC%cF2L2nM59|{TvtX2}H_%US$=#p~L^Cpj5erlfef4Q`t-k-3DO5A#_%IhK9*Sm{Er3HtE=J%hYF*wKQ|vIy#_qh90eRJV7)S6%hELfjA-+m0y%!E2=(Cn9jMEAH)CptnmPf>0BBeU`dif4inulbO8ogF-)nzeD8{gNW|EeRY8z|0jB|)0ha*}j<6@IrLtUl3B%}6W^jZx%Qqbflm@RJr<>8G2}6^;uy~DU&;nAAA*_}t!XuZvfhKGijWyE+GUjxcYU>cex44S~2B1~8AI6o>{>HikCp5;Y7d#`1_F-Wpl94pDuK+9J@EPgMsci#`VKd<alLR<m(NIJLTLljy_8>AIUt~q47^r%n==p@1;D_B!+K@#XWI`Aux^WmoC}_ZHwYv8X^%~tGQ+=ioyYR6zaS0xcq~e1N1O^0P%<m!toCS9>HG|g|{f9ECMWk*fA$(M?!4hMBRuT>`dijYk82|u*;v!hUgWU+gjgcLX;yZ*_NoAI1hQ4rd3=iA7$RnMILOgH;4eDBGu=htO6OJ(aZ)pZ&p)cOdY4$Tkh>~OX9#U&%9>!#T2@B^{Do?bREl}q)Vp%Y!j`Tn_#PUHF6&ISegplB!2QWYZRFke}hd%HjYnSdhWr?mcbFN>XODlBLe)v8e1$i(*W847{urNd}o~XV33}o3Q!ai3RU%i#Nvk4dJgb{amG%HZEaYhSPpg<7)00l!4>8<lOn*;4{*%uPq<)$d}zndfd%yaLz1{Z=N1+Ezpb>PSw{yO3sjqa#guw9@p+r%92Grq(lLIpn-g56an3_)x4nR&BIE#VPC5}wze_&9XrB5Y7#T2J6K4lgiq6VwTnPjp+bLPZ$k3lRz!%<4oaznd-OO}|_GnR-wjCjVvofSQUU6Qo5{k-dR)#K(669U_I!6UG^k#v&~Yqtk^1KBSK4=R2OX;-F1S*c@|uSR+KP0H?JWb2&OQHEc~NgmeeJF%!rGA7NZa=vkU)r+Oi&BgV0aaD;A{Y$Awbppj6apTN0gfK%X%{EH_+G`)U{FDd6iI#-iLJmeg;b}<{*nm8dn?Pqbw5mR@_hDKCA9;kpy;r5Fj@$pAv=_n0#F()7ae&ltsSCvJ@kXU<>8v;d4&%#~EmX$JAt-Y7*#Td-PK_M}UO^m=Kh#D4396CS5QzX@wt(1z1dB~;pYh#)wrAL;Y8h*rq1h=4ueSsYa9#+s1v1%TiiP7H{Y<Jh4_-}ni;xK*U2@ygth{3@N64>7{=SGqrk;{j;h9p6|U}E&pq?(o-MU7WDBsL-AV9jC9<A@NHjD6+7;qX%x#RLq2p_4ANv!}_49_1^if}V|>S>U2tLwzsi_@1#ymibe~@S?g`f~BrpD<IKSxS(DnEF9J#axX@WORv_S-B-oFVyuoO44Lp?i0DYQ(t=ZvJO~F^N6<cx`U&DN$~dcqh{cX2#eb9g853NDnMTqz>nn%A2wlv=fCV1Itn-`-;m^&ueNRG@PMF=75s``2NI4@Da-<qhutNpGA@6y_$UGzw_p?1R5=|&2LY!%o&ol&xJJEYNA})7CHjfo1okS!>%qlx5Ojvmug@N8MW~^=m3;NsXI}y(7P<R}p9s8?R>t}AUT?+@jPB60}tVjY~X(cEq@sC)}$~}=_b(c>>>Q2X0!3;8y1l;@48;@~4PC~fX5`u7T=!-=ks^&j~P(B|AkC+h(r|2)k8gLmtum$nP{0eDo5)rN~vll2cGOUPCEz;1bn1*yXx*oGigP{i*glB*=fk>sH9Cu<4tM36L>Nt!RUQ7hPSs6YvK!GUc+KGkBqLN<0Jah4-b&Nvz6@@U~QbZ#RQ$wG*jMY%ZW8yKaXX9Xqy^mhO=0Y9fg_vKal@Q-0BJ)nT5f*VwC|c+YR3nI)ZCe8!1L<eU=9o@D=jRtrtwrS`{Ckl|*p`qLD&!rtEL2kvT*7OM<{@RkB7S5E2~Q+^P6!3roi{|5&qxHr5=x3O4)#>$-Ng|WWB4jhyP5+ZJc#T?WI0qZVpQ&MCn8XMjsz+M-PaPLoyNDBO3$k@B9%=h(O_BPjUBsMkQs|{i@}+(O;DUP9@5d3VRYImgr+1!LvS5}h;<~Wuklb$MU{|R;lhq6KXE>2kDwi^Lp+E?F&pm(HKLk0ioGz4=9TZ7Gt{o<@`Bz=QxlP?=m^f(lFAbj6nhA&b&fdyxs1g4Vmmm~Hkc%43cKVM(QhQ#YfQqYYpRO;MVJSH!xtgQg^7G##p+wa)PbXBII0R$&Vrdnbfl8Y-O2phmVp`_Y8(UA^1z017}ENvxh9x}sVdJddytOiSp$nxsDx~-4BP>;)Byk#1d74fIFa<00AwEYAjp%T83+ys#t>l?E{1U!&tM$RFrWYcfB*mhv!NScej}#wYZM<q-j;L!8UD9RLX)J8MtYK`(SN_S_%Ba@518fj6DaoZT43eRrc!mFpvg#im!50?c?`ROb##9HZl#;_2MWdCAK5iJW3&s1o9Pka%?)_;hUIMtQwqwDIuV^z5DnF6k&{)^-2dbeGsJlY)Is8-H|&h~3G_vJ!|f9l_~eQy@ik_<23VrH&&o)*zXrB~qPrJD`H3Ery{sVlrmo%VLz!Npa}RGSmskPK?;goCtNubEEpL!`K870ezXM*Xz}-ii2;5tX+3$lQNu#Or&uvIy1T(sMqr3e4tkA#_XSQjWc$F!X`VSNe9_!*-j7NpU@2Un#TVqXIA+P64;Bn9D!F6cUl@na&^3PMiHyxEeQ{?)!H_28t1MPp9Kr%35YY)c2ykam0LqSLO<hqg<qcW$Rb-lfmR3?ue!bRt5OojF#%8}IzV`ji5g{+_GjYPx}r$vj$Iz&N-cScZ4+gvOAvW@P<2oi_kX!h|dDE}MS0Ej{Hfy4^z@oL{RJwVK75MS&A0s~*e!O!Hs?J_JK0NgDIHk??Xs}*5{HPoq9cNv4`L&zaonp1x(H()>YAt*Q#JpRHLp!k;*Bq3gnX!zOi%Eij>eg;{96S-3_I<1DEA+u-!>O9zm&pes#-hGy%Dfk#c2pIqaY%?wwz6ci1$|0+i*NST~G~pOzk+cv8D&QEP{A7l}Ay(hBAHr(Qtlr}|MBK%45;b_i4M_+VEb;!X=ZY-Qu4DL~m`hQB=dMvMrtI&Zy_g8m&Y8!-eb;nA+4I<>${s31oe7Qw#nqEbezYcxb4gn1moP+Z{P;b|yKp5vN&*1V&gten`B2E-Y<y<obxCc90JTzX`I})G%MbFEz$BSTu5A-W?gee^8${q<^A#_m+KRy}y9pn7(C{2Saddc9MKcmC-nT)r!@>vW!wWb_v8Wl0$U79J!dun(#MM%a(|5z1d9gZymD1R%;`Mhk_jtMhn7sb5S|Mc(A<qPb_5d%3NgTRo6?Y~l#(&WeI?`w%{lX$KNh$*!!V49xkJlHJzf!F7_){bAD47c8Twwfx+gu<?;$eoE<|A#aW9WxBN78w#*lnHWcGLq>Vph6Bg8GCocA+1+Re)f~WL_QFB;Y{h?h=uuA%bew;zA^J`(m<QkJ*&e-&h9o^u3)CqagaaOHj89GY?t6I_!aujg}BpZQ4u_y>Wm9$-b8y==7+pP;cE?O~hkc2PtY9hSC9m5U58Lwg(P`20;&&E={h6VH`*0_Cako8DY@`Hi+LFS&o7ywkJfW1H(ZRMnSa@_h^X~E>yue|MW}qcfdjfW9R7Q@k2w=fjA7LhcF#<8f7^j{g}SV*V7XCT8$iWIwbbb+tov=p^vx$SP~9@*k}DYR$x(O4ieYRI}9uB-{)HdXd=ugMmjyiZx=#L07H#L^hJ4ZVfpP9F2GodldkGO8U5ZPg!lj`J>mE^zY{)R5}Od=G)vpcms|;G1r1Qp4cZMxvF@uNQYSxa^gA?ZdDcbY{>+p8!t|@v`2lINTO=h-6Q|I{2}Z5Bob<3jk)RekWM4Py>RFCMD_!S!4}asK@VS%55K)antmS4s&D@UklK%LL#-^t{sk(?wZ4eec<pbwfeGQ|$gM<emYDi1vC+f##;|RflYFdu40`U19?op1Hlf0;JDqY#Shrh>sYI@~yPc|#~BOL{+<$FsjNppJ-SR}6=!##Mzx@?SqjG~%qFTAMbB{d^J_${Jp7}cxMXzo-H4hB#nWbei5G36S>ZKKq6s=SczbU`Vl3)havoSGT=XpL$OO=l>8Qjl(q_ctox9=vh>m{M3xcDsI%*B=#(CVzwZmb>U~`>y)9++E{rCGnQ(p%U}1wABI9+2VfIk2V_p1kU;)%>$8o21uf%)dx5Q@jaC#SD4rAZ9wZ>@Yy-$hYc1esv1G&zExxTDpT-4RfAR1l@Q@knw@y%{cfu*=(!GH09TtyUAnlsMwD{V4IcWT4a=Fh3bxwZbC$c(zjB}ZgMb7==D#nje<|rebezV%k82Tw@Y_d?^GLD%1=V)W!<^Co<<4y0b%SvhT-(tj5w96PumFL{HW+d1O!06Hi++_d#|>x1{PkTEf$rD|xF7P7q&n`!v$1KB?=|Y#I{pokbUx`@KF0z?LC7(cE6-zOzh5CzoMAr4Gf%<@&eBwtIVr9(zN5DkYTGaQ5^uqY?Vg7C-ZtaZfL?_TJ&Fv|nrhfT;)|V9`eI(7I`!!yMEI>~9My1#=`3(~D-uydrdaJrj<KQ{)O9hK?rTEDk(}E`bP=;-zNKF9gy)P7R5=~9K0&O1y>z%%(mIe-qYO4;`uRR21(8nrQJMd#o7L~$4q#UuOT2Si2M=0Sp6c%3F+`~qvO%?XYiEV%N9Km-IZC;9@2AgpGg{CDsucuUSMAzkz}Sy+{U5pQIi~*Uy7^iA)bpJqlG=}Xf25NxW|~xv9_G1bm$H>1mRbV#ZNzQ!Hq{OsLH;8pB+yJ3K|05)yZ)4bMCOuea~?ILkC4g)Y$(|C2<&pohb*<>qQ8FHAtaozWfYT76s)%b^<uVhZ|oX{4{9)eE~@V%FG0v@71d_{PbFd6usjLI#sG}*TRYe?#9**m^*$rqZAXKH6suPoYiuLBs(Hjww*?!w3Ehvtfyvj16HQcF%EtthE*9GwPFg}n_gbWEL+nS}6nU{SpF6GJr*4$X$FB$TI&hhBF)$Ny`gPg9dF6tzf20<ZSdZ+96WbR}K0vrIV?`2IOO`&6OENVtEb=?2;!VSdPF8~)?$3%QC3Gp5)EQCCG`-qxSU{?b9~DRQN*hN|FcmKL`Rv`lAhCs?k?SQi>99syYNt=3hQU8Z*)Dl`0-F2})4ik&jsqa<zgV{=euF_pCjS9kah*6mtr)<m4+e65R!I9mVUMST$=|649~AH_3O8)f-vV#f$O5GAYE3AKXfudmjA&V(;^U@^qCv*F*tAObw9*j@-yl@@>9eR}DH=6yA4B8+w%YiG$-wOj1cDO%QBguO1ke%nLL$=1Fe0l&k%9!3dmJq^-R~@k4GFwK4P;40G@YfG%^o7;9xbBcaYwkzE6nc-<*5TASYV-=!3sSd`M!q!D^kBb5XBd#`C)XdRz_B_Pn^OwLA|QrIiLb-#gPcouJ{0m5k$ny4h2ybE;u<QR0wYgrxp=8DsTpI`n16j%N-+}k$D^7;Pw}24Gvxz$*97b7r<c0*6|rX0ws>F{Jp9jw3$lm@?p>{U8MjG2Roc_S7{~vom6Wk*wKf=VfM)d%D;i44&^AG6XhWT+|+8>R}-q;1}8>g!GgBc%YL9zOhX+n;22<@WHO?A(kxX;&a+9lsSzsqG|L#fUMa&x0<x<VaLGZ*u}XV~@;uF$s9JIan(06HzJ-tOmtZw1D{YPDI|lGIn>Nu!u#W>69h$gjA+VxLl0c$mQ*)Qqr-TYiL&7+d^EtbHuUhX}mf;9&Wxs%AjpE3j$@UVIg9y%eV~c-#5g(e}5>{O*#3G<088QE=r5XfU5G=#TKjZ{wi(tb_!mi}^-$!+r3cOzPhPvJpAOV7Hp!|0!bx@_CwfiAJ*h!4ngZ0^UVkrb(_$5SjY}X{(CooqyWVAjH6__hXV4$)~WLf$B6FvkvX*vc~BU%j$25vKCErv?in3h-sp~YR%b>UNXEnCCw?8u9#vYM^EqK43{2;kJYT5KAF7#eF6d32PJkmi;C7o<Dy!39_`kp6!BgMR`I945VuIn3s`5|ddCjIZr`Unr?1uR(w7d?i30*1>kp$6%FJYSb=tZ-|M_K}7G`A^chRSyDu+Tb#cV#+oBu1uVijnF(EXC3hY`t&E2h`S?SVUJyGv3_mW7hx&hSOnoa{GaM8_#&L6m0ubUE{BJQ2DE6Wmm#ZCJ41ykw<I0T7F65vw{1X4h0cUUn_bu3G+QlxhtsIi0r{h%B&X91L&A%vc!4HUSLKJbp_Y@F2-nZ+9O4TTeT;0|1;3p!A++&@2PAq>0jKZG}3{bC#+JM&+)(9YP1n<uSL~FgBwd2zaid#Sw^&2rOh2|0w+<5Z_)ROq&1sYB=2Uq}j1tCPip$S2b1BPq)UI+j1j%d#TxZM8C(q9Lc3j{Ew&4<M7RB{%(IZF}|;g)Jrtt4`}TrPMZvovAKyqbQNmfWqRId=JvWx;PQl-@QI#3^QsI){i9sLi1G9Z^a41=*!p(JnCJ?y>t_Oua2O$!7Ym&&b-J_Q*`~2P45ATk0cESjJd(PQMDk-31D?^NosFR}(hpN*)P8flra!CAb4*3JGYB1t1P512wbrMoe13q0^=XVn6=%B5AEy;fq0>SY+2DA<gmUTrvSzXG}6FfP=g&1*&fc+|W<2!2U}j<A#yE7Vj<b`mcOquMn#kXi<<mdr;x#LK2#-8VuBg*3C2f^<5u6_hW$#IgtJoR^fbe5{t6LgrhaWQ~JfRJ6nbT7Q&53X<>e%%u?G^Y7L~VoTNTH0if>Sc2%>Ih2!h#&VggLUj9yutl{48-`Z=vZAJziB@D1m0sbbEFkditx#f_smu0=|4eU2I21IVe73#Eoi=u;XK6u{Kf2}c5ike87Xf~Wk{96n38l99a!+Ux(eE<*?@fzG$LXLo{Na}WL5zLpV>Dcluiu>%g7E_e?TK9%e|LFv3pOE-&$Imc_E1-2O9`$~>nf&kHD4jDIZGJt1qwk{D5pMmNcu9mH&0c#Eu#Gqjyq$ClB!nL28rF`PYAd-Lr()iaE#`8ky@`AEq95SAiL7f`A@Elin~@!8v&-pG<a(5coA7bbDEGWi?eS%397IL6to(YSr7O`!Cf47MR6}W)J1dz1UaeJrxby)1mi3$R&@jf(y?2DUfI~Oo9h{IYO)UU#{T)9%u9}th@rsH5m0Xr!{slw<6M*vt;8kbDOKQMv|9i4d-JDEwolMz-G$mrKpUiM&TFR`4vO&&?6Z3sMYig8H!j)d2JC=!vM*f`(9p+Q>F{Z6;0esc33*{(2aWKh@qWsKYK$&sTjz#C)hU}%Z$_w9*Hh;0sSg<MhhM&^J60L;t1OImFlIGQ+2X@tE)DAJpYOIrVP~@)*dJlLC#`uK48_Soe1=Ij9msHA8Qy&LYZVWaxx=vI-x;I-kD8fXy*FAxvwqlTyfLA;43CwXEZ^IjHLCv9i>dg=iwI;5whDTZok*@~7&M|HOrc5ETSbRTymzK1xmM}6$sIO-MX_#>EjLq#2G$aGuc0drX>vos#+Wi>8FM(j>TY){vGeC8Jo=4CJDns_>vcD0CLaN*JZi&LQuiBAL;iEi4ZMlTND<-vg8$LeL)buXm6cU;MB8v(zm6!C)tJc}Z%2isx^Ws5f_DBtCu+2yf)iak@g|zT|_v<3RE%H<(tL3cOy?90M*|od-yCahJ8*$lz6%BKT98{=GXC@CL%}%2Gi^gdp-S0*q8+NATG?~MA*z-p&p>hxDyRI@<4mv8G^@@cCjp4DNQ;9eOy@*JKsQv3Q{IeduF(Utbr3*^Kaxg4?wOtJ$1g}^~(Zz@dTv5BERQruD<-SYRv$W7J#Vn|O`5?T*(56Z5Ym{AsBe_tFluS%4oCvprpQQZ_h5t;ge^i61$A0F;wa1-k*jWL`vEF`o?<twVdb<ke@k^QpYRXJlV#ychL*ywmuP?>`yNgxZ30e4@Ba~n375E2Fs`M5NiPC&BQ&=0;EyzMJcyTU(XWT%UfcdW^w$|W;X@7c<NKKm?k8?~ij5*Nv7w@A|_KCJ%<;<U2Q{}gX@R%7P{wTi@gssf%@Ah$&me=}X-AAs>SZkJz^<QgyKF8<Pl;ISx-O`l#U5gr@P5#_FExBhX4rF)9(SQx{_?yUGhGM*Wi3GR|8-P<5#~k7XI2cc5CUQX?XQ$B{L(n5C)=~M3pojww;>@=+d6`F$&W5byi6i0v+<H@`WhWCs@=W_gM%w8&i)zA~Vub$if1TGS%X<g5p1X}Gvq~Gz3|1q=Km`!M5lXo9ck*9Ct8&kk7I(|A1ytp>!)Q30AL|2==AzUSOKBC<YyW7N%&oFvB!VN1B9D4^)!y6qf~m3U?`;XkSAl`(L7ntiOiT34eImp6RH%juC2b%Vg(@b3I@pl^wB4Q*mrT>m&EqpDw?n7zX=L!lQ#{9Z1$L=KfQL9zZ~3ni*<!}v!#A>_Hn&7t?!1Hi5(NL=1F&3Dw}t{81!?5*`5XHJD2sv<Rgr&ZN-+Jhvgl+R4Q(YmDeUJG5~<YNRodhXI<_rwvv*@(164J53tGuR@2^W%z;?(`+*L6(1WUNQ73vV{m%ZKC;DLaTs!ZkZlZCQoxP^R+sCM?pl3Ty&H`#<Eg7irC^mWBXuvjaXxD3vCLqaaWaDOLI+!1cvWLzUit`FmYUuT8u`ZCWEazt(&zSwF5r*vz)6N-oE{$>gqT1wsA#~}X@Dg1)z7h%fjhNLK?9)Xyl*f=axHv{r%dV*^vry9_RWm64Qv77mEzmT^k-gG4;rY5;+OKfft+Of-pn^!#vsGbOnGGWVm2Uk}A3w>69R@mLPCH|X@)Lh7-3f|P|9rXn)#0(66JpQ#)VQ=iYmZL+nhPa;O57@Rp7(5zDlJ+IyTsqJv=1}{qQp|p4p1jzGfkbZDI1dyBBWs~fN`(zfEey14EI+ewN_?X&%MpXGG?QT?Z}=g^j6{sW-$_WSAgzWw$!z&NHyh+@u6+qSc_svn0Ij&Zzc1R=-fYY2Ch}QTh3k9sj%b|;si=pP9+9-3_Zk{U4=}wzJTWFsh2o5);R{kaYVoHeB7Bw*t^32%7M>;1DYrg8jKI%VZ=-Fn|IEf`8Q<X#(hjs=hxL7t^l6|Kk36W<Da|;go;KFWdCIq;8Zo*R^4EEZg(J0;e|sF<Yi%3e1^gmz;%u?sX)%|LiPyAPc2;qN+}q6lVW86W^{2j#MAf?s8Yb=@=wBXgBYQK5)}Af4xu3=@#fAqzx7#|F-4V$Sxbq0Z4G0YLTp_2BLt{QrF$PP@y10TOt48hIDod)Y_Q|WjO&UkwYFeM8iqQxHAV~JBMS<T}IG!D$Id?Z{#Yf>;R(P(;>=50{Je*mM*kMpJEE`rADC_gpV_OjG-07w2ECU3|sVqbPE1)LFH=w7^Vppl@OfX0J{ooz@7bs11r+;E<1gMi~W#Rsd1bKH&SVMA2R+#Lv(UdiePz#rYSu1~PXOTRgCf25)pvHTu^_gVI6l5Qz)LB`=1cPT$b;=AI%i61ZZBU$9=jx9uNLy+VWYNxEnV%=5z5DR2wZoS-P_+G_g9|0q)|7~z*T>+zJ=(takx)9w_4u#X1oW~162K<^Y0^$!-KM)Ke22seMX~0!s+B>4`D@El4orcAo@sOQeFb%uUL_fU>K_E;rby8uQu0Vv<@2T}ueMh%>&gB3+tPLhrj(+hV(>w?XzL|;TliT^$=_|kJ=?Y^O(yQWwVmBXTwp?*yYBN4#$ROH?L_;ky_%n1HgLKzxa6z?s0G5FEVH%Ix6hewe>7#JcHs@14uMEk(w|nZ4f$-)No{_ys~Ma;yTwke;Xfvd3Po?xgE2bh+~>9ZFc!1$RB+B9JkLWWxH?1KX|ojpo(Xrsgp&L;?wo;5uiIebJAgjWPjda5*seq~B@0k5!$g#Jo}<SyP<qfB%EeLx2sor`uEAEgm`mRb#IUC=gK!{+l4;&q9Iwz0HYBwU%J)=I*jo98A0Vim$D&A!B%hKZk5xzn?{A6X`i=oSzns#4T4Qi$j0FMOeY6uPz>-ngqiP5bzNVzWZfz@usGBOSh`0t2+1<T484di#;2a<bf?yehyZr!F0X+dCC}G`lG8qjCg^IM8o!6T6)#~fYA9eTGd&M_upCJ}s-nclAwP)O^-FC|~OKiT*)h;|Hui<SfngrDhxlwg9S#OOmZEU-?Wo9c|q9I@VxtnXqs%iP;MP=5r8{dChdffjKP42ThD?L;!R@}v2EJiKk<(G9;s+MDzBz<^it^KCjJNI=~w#K_IYUOq5CMw!u+PM%J?{e$xmxkfa)yC8^=4Lb1&TeG9%TwljnWmlEU%1Jax3aI{3*U#mdxdEB>-_d!>D5}Fy{edtmxXs~#;vJ)<gG+BG|aBN8}3@71a0{gF<ZCq4pps{Pf@QMPx;ik_J(yAAJ(l7SMpYBQ?0a^v7Q0X3P+X(H<&Y_FtZ^Ab;v}h9kwZ!9wi+zjJ3M>*O?{hRb-Ui%QBKG;!%aJo!UK)#RhUL0#vYwKv*}sCAD<Z7_~AQJP8BIh$SRtRWKv`RL}D$+9x_B3B(bCcOEnR*howy2+CYCo)FIk_2XPF&xK+lrBs=~x`TJLY-wz@wt04lT~}s!zg~p|fJ86PmaaPVI}^5JW>PW<3zQ*cGH_U=4B9Z+U=`#+K^u_K#6x8~<)F8sLqYsNzq3&&F9e-eTGBVNymO9KFbPANIYvQ|N=lc-F+q8i5Glr@!9+M87>Z3UELIna127*NCY0)A3`_Y7=cB`fx$d1wGofA$(}9#I3^?fMsOaeE=+Lla34<s#K$9d&@tGjWTjg5hKZro#M2u))$hd&vpa8bUGKS9B3yP5!9GG^Jg<O&@6KG?C|CdAMBH8|WcODKL(#A&8P&zEgG^vilv4+q(Mwy^Qgb*df?5{sfpL|VfO--dXmU@bxN<`6HVkzRFaOLfph4|C7vJ_XoaX!?$-YY0NWR9K(ll5y{GwcWqO`QqxSyg-cWWeCA6-lc<#}Gs%p7n4MQ}>+oRIPtX=^-^=p50zOd@LyIOaTK33K(!e0Yie%WWe)WMbQyZJ;Ccds4$g6(jXs?3_6k^lqd<K?@y=D&k{||8sK(rRko`BiWQS7I1w>q0KtGzA*I5r?1V_ivZ=_0=j-bTRdt<Hjx0n$Hp?w}Xd&8G;r@I)uB{zm+uU!NwW(<)EzML|Plfb;gqKDVrtf1x;BvWKCYgksy|M5>JWF|Ck}3ytd>|-r3I<6`Vu2&Cg60)8mI)0g4<<=C837(XzWE@sc|KeOIU1D=SvV)-c@8{J0_Q-Sj0z9XgSlwTs10w?$L+?5sF|rbF=kiF`x9&J>7C)FuKtkCnDhN?ws&2x>G_>|si(Dd<YZOUGRspJo%tuldmVl8i;VS4)u36PHG+u+3d~aJHUH!58%lnb<>dXAyl68M<dJ(Ut=E>NM7y@v?#;o3&huY(T<^8iwz}&o-c?KG)=p$Zdr-HLoBdMPY1O?vV`~}#G2FZBI|K<5N#>WUiYr^0;=x6-IP#h^f^i3ryM|ITXtP0?jD}+g8L**j9FGk$$1)s`iFB6Y@pxQNJQ^ROO^T)8fH#Za2~C8CDQ1Znxx=KJv{U`Mia&%b3C%Vc8xV;Nh=Xd+0nuYvL@1X46%fM9Z5%I+T4ci#i&U(nv#f`)fB=J%02mgH$^&A7Jj+rT%wp{UBvR;GZTAHwU}+=)B*|~r2YbZer!t*YB^|)BAll;dz6j8_*5!Bi0&u}RnO0!KWq~aiYdGT(f!E!c4Lp(^{l`Tx7uZ4P*u*yEV)5?c1Vyr*C(vsXDseV7d@2`|FsQ1!YPE>6uJ5a?d7#c5(9|F(YMMilZ|kq#mZ@VkydYxp?8cu3G4=`hwGS2Qw;$K3a!q8nv@AGOxJ7sKvWpK!BDFF2kqH@v5)$`g`2xjdLeMtz9?2C#Bwo-F+~%Qj8~T+T6^!*bm1ubGL2#R~SV#;u39J#$n~V;Y#^FIZZA@1guxi43GM-v(ygd^(+<l2uY&eYG)bfIYw-Q&I>DCCebNQ}FijERhU@6=W?2&|955t1S*hhFb0Htw^*dO+IBXD_os%lSEquCW~P23O|y~Phn+qUa)w8K6>S&(1@&VSK!wQ05FktJ*C_=<20${1Vyp1Sah+ku_KXhhSv!ve;D*|8ZGF^8CTYsq+^009B!kq6k(mABV0slNDRlFV*t<7W98caE!pcX95j0lZpv{*^m(OjHA4nStJ$rIxar>(E1Bo^Y&ai(M*6=|VijV}K=GG9_$b_`9PabI`3#rCiKigE-mujD#q%2O(>Lw6$&z>A3$|2{&5O^n~(uKO)IqWvpzo2VxqCvhD#2D$+cE?ORqmI8`TDcJ4<Y<JU1;hD`dsb`+K+Ws7Zl_#ka2kE5gT`~m8)Yo$-X0#vk7KHNDZqP0n1+1ntZ+z~(xsYruf!XN?PFHU5I`15d`Jp#ex_t<_tglFIpk-(u?6vD>*QEO+N`%f4!;DA07VNoq~Y&w*n;u+!fiwnjhEwE05&Y@W%M(7F}TQCn&bev2Xm#0P5QWXm<L(G({6~?%c00{wv0xPfhsEo8x1}zwA{yJVkUTT{gh<vGx5xk(Vfppyy1YEbqiH#_sI_o|FKC3O)81tnUzk#5OH?ZbC_`%Lrt!o`$q7U^->(m}sH2t1<Yy?mKp_q%M1=eQI%l~n;f7WJi>_Q9VTf0}fPL)a#^PSwwNiSkGWwK4#FWFyr4jL2xJHxwlY1a#~SFC@8{53QZ$~Picp)GSdG2}GT&_?HwuKah1(sMu{ktA4K>*?$w=UxdI9f-?jSWLiRupn0gan}Vr{O#1FwB;nI<703)UOZIJ=Lu`T8tMo!jTE`P6<-juipW^vU_AGJI^kncMA=e4F$KZ{PzdIgwD9k_AU3ivcg%aK^y8Vn7IV60Bn%>D?6(6!jfw1<0lSbIawyYwXU8LkOpDHa${u3lmuQ$M7&@zKvL!`Z$$=BUv-EByxP{%lN)SPG=+5RswCX?DWQwRn9)Gro{YMR#y);ViuIvStgEJ)~a+>UQO%TZcEJP*CRtDZm)dr}m3k4uE;in*rQNz8yy!`Mh854Jbt0ws?xSc&)J5TjX>8UQChg9r0OXeDZhEmqM=P#$VnoB)Q{mvG~BLw~?OHiblZazP!-(qxy$tL1RrMzBo-8-n$y!`DX!#j^_Re<s#`R5jXa1?nCNN%YKJf=_x&@Q50gQ4p8jew3%LU{kvjI2VU%n>Uo+?=wHn+`Zzo$QD?F8**){f?u=@;Td+;i{Bicjg-5*ze;nb!x3haDi_sD@h)Ytqsr#OkdE>d(K#8t)zl*UsnXvPx%E^pr913H@WcljowC-Thv`Iy>q<d4opT^$PY>@k(8OHvL2QXgTt`#gy<1|A0BYD;{v7~)U$N;bd%5V1i@wiQwCG0h5FJw3qg*k<Pi!jBIQYyV45ovM7Bc4urzXnC*pKG*QN;AxGXDXfP$n(-g7$zNPiDIpiulsBy75BmKg+oQxy@>IOpy_qcV5Eb?3dZsB^{3u9>-SQ!osz-(R2&J4_iWo#-MA2nygdV4uP_4I6m_QwJ8I>p$;ngAjyLka;#iPzNfu&?G}3iicWAZ!Jq5I<+%OkH{z0t`)Wx)PuSBgsSs$;lU-?p4xSRn@3pDQl<E^!~Wfz*~sm>|HKHGxghbi6x<(`R}V+0Q4Xs;#sDP6xe}W3!>sl@rf*kLp|ph_plaM;iEbS6-0LOtEy{t(h%{t-Vz>mW#>rbLBUTE-W<z%lJ5)u-np}=>F0q6|dLZ%C?ZbEH-Z2As4=ijD6~KVj(Au&F1ihG%S(Udymm{$qqgf*8aam$}*F@Gbc@`&rM};t|b2QCS2anS$x*j%ACqZnsl(a#1z~V|OOdcyKDRX=)Lk=}n-L_a6y3Wa>rb%0o1tS&#Dw{8WqouyXgbQyjfdSXPxdn~@nWC9TBjC5rfZD_cAnf^+Mqyb|*MG$@N#0~N^f()LN_gCyK|n!3VPtFOo&R%y;fw5EZl?xwk#-m6e^oeorIHIPFstb~QNf+oGVrhiKC{`!#%s3hP0YO;Y0-4(g?%76EiTF;RK{w&e6$i?R^WnpLXPY=g#P2)ChJ!}KjNW6Z{;gP%^iysCG^%0YbHXqOGdJun&=!7i*d1N2rGh7g5#xG=nAp?(m~hJ4`M_vgKiYNe-mW4F19pz$cK&hz)FXI!iq{=nHlYGCJoK{Az7Kc?KIy=jP30fG0beJ8c>OTnEnOl=`LMoCu9LL#tt63K$4OJ<l#V|I4+S+>x&TPl@CslnYF_)$h7*9E#hGvH*Xkc{ziK|TqOBL0}hM6phscU4b+w^t$8sK!jerLIL~4yXWNnW)TqXjHcXFRRfEDafQ!aK_&s3Zg{z&(2)!@t+d~ZZ5dJ~57<|y*LLVgYEH^N`&WJS1?lVrA7D@#M=$eY@YCj=-gNR_()d|7CMUv946rKuh7Yq86dz$nLK*PBm2WLD3=3_u9`Hvkh-|IR5qx8tGeX()sZerkLj$8v#Vxb6}8DYV>BT@H-7nUGVMfRfpM$AV?s@%S*WE>AGJPizH@ra&uWaWEX{L>4x^zRs8HrMIxhx04INFit|xD#xItB2J(;-3;V&2HUFaKYUa^mNl`<RI|c7(S}k^1A%uD7-I+J-zYuOx&dj0QKl$ROXZ+vkO0va`Dk284+ZS{NLlFX_VQa@IZBAn_Fj=ypQk3(qA_t#}?>u5s_XQ<adMjL}3w~weHOYQ4%5l$An>{u&kMboL=Sw*a$=MY-;-^x9vPdAbj$Qyu^ux@&|=w*c<08gCD&xH7n3{lN@*P%Q-FVi>E>WeS|P3QHq|pS-HNn$71-C&l0p_B)%EIvVek?!aS$lg1|zSkb?y<1#9XI;AT?C%Bvz9S3$|8ao+l)iy+I+7Lj|WjE)}n7nWrWMfyvUiVYWn#X>}Lj&;J<p|Tj{NT*i5Hu+WPn~-mEy2-4lxUx8`R?>wTG%x2(DzfW<_;3#u8%jxJoTl{Zy_KaKBLZG2)q?UVoPq60-v&y=8|TH+9J#V$`*NMF^Xg&Vz|H@Bx|B8J!1k?li5oJ#Ig<;2Y%OTt$~hnk4U80)K@lZmq<p%!MdmhDXrC1gQLJ%1iLkc_gi=>YxM!q#S44GTiEo!-OtpQ5Ee;eQxH9O`fW|o50s>QmB*n{E8;Fz^?6l6Ttk1}z5o_v3T_b;8($9+-K<(meWcPWKe_YWsT+BVY?NVNN`XCX(CyF+0awmd5W?5DEhXw7&W5mvO4$AzUYv$8EO|#5@mk)Z4BEC16fYfbkM0qDB``i1Jx*me_C&PU;g~s$|aL=al6cNkL0fX?syz(m7BWRHH-sG!g6s#{8cw2=nt(_S#VhVH#wC(zsy7y^t?oYP&$$j_icu>0Cz}Ac_>!;>&8bc09jfP=f+jT9AJbzzmrtg)SHa&x@onjq=DJ_{*cgDp@k|1Q-WkPLy_~nF*bzaTfk<C;DcGK$6cD~}VNXc!y<t1AP-BPjrnsek1Vfvm!7@utq0Um~_h3lmkHk4vNz%ii&06OW#YYj2nhRkTvjXTlHcwjg)XO-&o`hrKIvQZ3L@I5VrE)fb?Zd;}Pn_7bPCCp=yUJ{D4{y1b08}OwA1`*Nt>Mv;Q<isy<uFp*C8^I~)+|Palb7k|wgnsQ-j3z!_7GUA;(Ylp=tz4D?z0lAW6pt7ozJF|{^}1LY2UWckUW0|>Xa~r?eII)cY1#1+JWTDOkrANl<)vL-?Qg=hnLahP(N7v~XBp4}pr9c$<!B8K;wQx!E{%?GuQYeG{m{R$o{(uPV|;ps^O<`G#VDi&?zcVHX#J5eBl4xdYG>?~m!P@Sdb&4oI5R#ph#bJZLXlvry1q$#F66!-vz|>?WS!8VqI&qQ{FJD=)RCpw6+hX8=1y54FnBmJKU!j?Fa)%(o4VizR!HEb07^Qlxdaxx+MuCs$Mmy@r%hTxBxA>FJgapeMgF#|wn5Hv#YDWQg0y5Ztc&(BpweP>v{*Se&?nUqJSEiz&QwKFZ>RIkK$l&x%HI*byD1AGebU+FoD48p>Mz1k*_G7;A1diZ8<?XOv&IYJH5Zd9&q5=oyV8iWh1WsT`=vHk?^SEQfEh-D(0LUJ?N@oloEd<Ar0aVm$oy%T3XFKomAH9PX%XB<oPEf9H6`74***7!cpmN`C=$bqfhoA=aTmopSi~^M{~a_ul+QoZuq2f}FGju$98#9QQizh<%2w45XR1Ki`19%=2WrAWE{0?peSOI{29fW}h9+1lqZ*;_QJMyYw^kJsFI*B`h5*>{P<7)%K3${OOe<6gmn?^55%=N{7@=N*F%MoR9vlSN(*PCI%V0t-NT4NXZA%KRO9r+HCL_P1WH85M!y=@R9-67K#Af@c2+Z|t14RT$L}<ygjn9sd7*Qhc<_*qpYA+1Fa>+X%0L-WYc=_ioK>UO3LUi{RIcbXdlJkV=)(fySPj38|59T|L4H+eC0ZPuK=J4z~zz@$jzn_K{*!6tRRD#)sF|u^?kGgp@o2Pkw*8%5U>Y!Exf$$CzF51&P*aJ%H6CtY%G^^@UiEb8~&lYYIrx#z;^Ts4KR{pviV;yf@fd|y$C`P;qA(${G2&ZP?R2n`dDKpvO^}EJK)K?3@&43igdWbaeCBA$+HTpzg)-@4&eyO-km{BaIzAHc;yS8`EE<q?I1!m|JBw+}0Vjj_x39=V_U&x_DWA&k|_7Gw<{h0WwjrApXM`t^S@IcY*|9Cw~q3iJayVFBc9+ZA3eVMkl&|#cT#C*!M)r{x8j11WKDe9pN9=v5*R#_2ia5HYrS4$DV%?Crsx9L~<-$v1Dg|y8DDkj_u_Kf-N({BMwD)|gw&ea;1BG!%>7GXUqbD0R_$pz95+fE$thwO<5eruHM*-(Jq0`WDS%)ZYjA+QgB)^F#k@Vlo&&SwDpL5?N@m&`Q<w=(&hM0#`nV02TC9B9GF$wc)m)j$W+<CnuEX?f|cU0p@<=#^2KW3xCuE#lmb=>ZFc%|Meo=1Pv<WW;W&mckv}c;t;7jkR;W&M2Tx!1BR8DJg4+0$*l?6v?sYChu}W_fI@EPfT-RBKlUNr8my$;KkmlQ3oG!_DEQ6@eRQ3I+(*j{$%~?L!ugF^z`K6aZ#i+td0{`2V~l&%<FpOv6v2-YHRY6HZK4kY?=bzNsPuRCsu?ZI<#T8_CnV`Xm14y75bGY09O|rCTv}HQ;(lj?XQ1M68L~Tt!XB#?l&0WXNB>k&PAVtJWRVX&yZPH1Cwuosa6%!MSzCxs?sV%XyD{^y#;w?ZOm(1as$$c5!|L7D+e%(Pf_p`np`%C!$6H7*m^|tr!BMhQ+5W`bh#C4*GT5~y0-rX;m&&BQi9oQ|66&ju!gaM>5z+|A&kcdixbOzHo8Cs@w(Uv;o#tSzz}i#mNyC&<l$?WqJA7++qxE108qCuwo#j?;1X<+Ky~u(TIyA|F_S23>oUuNORe22(as*7e|Z<#OPRzE=x|hPFKpG=qLB$|JN?`Vhi#GN2F~DZz%fbKP}2L}FzkU?m8_BCX0W`GEWf0Qgi#WYmesc$A*j{w<oi{K3BRib(*q^rb$nllBZW(LzPrip%*DPk^s~!K&N3>nK8ssE#0$>mvGv+qj-QbCYt>CsoHFASL(M}ZK+rDRn?m+S5C@O;k}5B&Y=d?Zatuqfjm?NsmifIkjV#kfk<~vum`r3H4m?+6Ol4d)ng(Zv`T0nzS>~BcV1%0_P)u-V|H`0&W-jIYJz#`cg2KRTWql-cm{5`yDs}?^#S0fZd(eicO*C9U(E*Qt!%S}i5n&={erhF2sa?d|*n-0_X0`zCy6oy~C4%}6!X{GN0{vP<H;LKROnmazX6}dQ)iDS<%V@#aG%8!S>yAkMtHg4_fFhHUIbWUHiB?q0Mla}603a#y@pp2|;#zjd+UVql9ppZyCi6FXhcojfryHsFYIQp}Fb2-`I#xnSa>4eTU}XRKj4a!RcLQRrAD!G06zWAX1mfZag!}e`;<HqkzXm`ZuK)5EP?2#ohar0p6%PYCh{z~E6=uj|YV<W|A0}b`#7`14T1}<T>roHmB{8&|XlLJf<0+a*fzdU|AID%g7;8mBbGp%#3b27hz~>YbJ*f(VNaDZ=7dJt{w^-Dfx7>-o3`ht>DKXT#$!CZ(3)tST%e6m4pP&w2+2TPUap_v3;|zH$wB{NBTq!v^@l_9mhDp^S-nf!2gFK%&s2lyAcf>vdg9|Ta*a~_7J4z$zNRW9VBND?nQjzxpJX{f&aQbB^pcU+rW?}ILI*M9lnw7h@%}E)wzDv}R3WDW<UxwI<-9&pi<UzE88gtPFi3E`h18y^`xTVtA%WzKppgxT8j}6QVG?hat4=F-LPvQsF|2L#`Sru{hNHuf+(5XydO}KYb*O^b+>-V|bkioJ87j7mqJr6Bt1G`2TWwyIbMg=w{pBSfjDkA)Zhbry6@It8bpfrNS86zi#Jg9I`JH1qSg2A9hEi%v|iA(N}*s-x|*wQtO7Qa&TDAQyT23rvnNlKrtV4yW6@STf*%fc?t)<)uMyjc<yt?Vfv5IOy2v0WWaK&d<)+1i>jydP#~g8V&e&^UVvket(0@=(~uBm`R!qaSp>oTAcU2B7iAct!XEu`u$W*=ZWt(6Z$EpZnG-^D2go9e-XUjV7^UN#hWV^4GrMrBn}4py?9KBY-yxCNv!s;6H|XU!F^A^DotUqE|E-f>lucXOQJdpuQCgB;(YvDmiinXkM^R9d9DfcU9dc@2LhgO=)~L7Cz_^HBKO@XuyUjWwwTp?S>XV_J5{mv4zYF{PT60d<8g15OTqwPzLC9UsPt5B@G6@c*szlp5p|nsC>^RE%_J`A25|d(YeyemGHRVFpgAAEi}X<=4NrwCU!}{`TC-RNE&Yla)(Em|NRr7CXqjr6%iCI>}4*K0gxL03M>U};t_-Q@*H%WNo}nP$v!#w6Mk5|GIxdF2=62bF0xdlk+EEEwd`czA?|c5sJ=Ma6kWHH2>N7>!4}hs8po0p@gZgKv{5s@9m3xMCy+Vdl*iVX=)V}ykVRaUEuPv2A=c7wXjO+fUbB?QFKy*nq^8UUQAuZyNiM=RnW`o){Ck{P<ogmrFHu<u{z;1rLj`eqIDBUEI>OSFK6>D_N0rSZ*&y_nf>H1#!+v~#SimYp;=!s|7MW}apNhkLA1PWe6)xS96&@CQe=<L63JP@k*t^Dmy$qzRK`3O{yc-6JjhcCsQ_PVE4s<nuzWW0d{Q@w23v?rOEKOUWK5tV0Q8dL>vpRN(UKT;6eAsbbn)}#zVVTkoK;GI+vhm~cpMLyOO_Q$UCr}Cvl^=<Xo)ev07#8&Dop0m9W;v;CnRaEEAAL@jMc*tmejmktc#ju{$6k+(#p>7#moY6NQ?UA=AY!>eHQ^YGy&KxZN<?7BEo6W!to@%hAW#_`109_qqDcZ{8xIS(9?9GS8PJAvkZgKubCC%}QmL^5Ph9ipLQh0b)s;duvMk%c$8^o3%_TD+t&wO3l!MQ+YXr)*rmSuLm(zvHeF9?3aIX$V01D(97qkye2e|?FVtDm$qE1Slbz__gwZCUQHW~EAGF6WQ7(FjHD2<05(O9MG=yI~w73QD-{#oBthmpB=@0E=k5N;t)l~c`p<QOggMKgU;b;4ZsqQmO#&}JiSU&w6|IKtncO1SuT_$6sgp-vBoe9I95F8fKxv68tm(gQWax77{vw<UYe3~HNg0MIOZ$^>`ZeUT}cbqM|+)4f!6z03dNAmq35?J?Xi=a5ax>b(%pe13Z+Mg4cG{#QjLGG8QDcSn5(4nr;N#smqj8uqaRA+*r2i9HwoO1d;A-AU8pRMpghYx2<T$U<w?(Y-Z|_IUX)HrygwI=#7~yfD84%v^Ayh*L+X)l{_oIoYUHO<I?(s8TH>^DW39ML%RJT)rb3PaH`EXawh@NC6FkiU>(qo*$ocCzBC@@-Klh6UP;^k1o9j5M+A-b}Kz8X8h-fFJT~QQMeQ2Rd(dPT;eL(BcMw~(Yr@@3Q4x=o5;hyx87ortF07N^{S)9MzQ6wj2?9IEyCTMwwEYkW{!L-@Pdj5K3hhi!A+FJCxuLZBIy2nMXh??_+CrAnSgM}MCK7*hKUCHgBDdUC#G(rNrSUN6cJjuyH_d<ZeWX8n0<sN@}O_V{a)Hu@TsD*$<hSiImCHR*iNJoQ5@xO7-|q5t-V!B5jV~?cGV0TsCEzA|Ed5@qNUn2;VNKHwL3jYG_Y4oo99p9NfH1%?w2Pwoy2Hnv~rdMTll;2;9wrq=3&l~K@dDzC@~s1yRCu;9;+l*aLMtlZ?jCiiIfSwVFeA~plm4QQ{G9o5<+deQsvkw7d2wOa4Qa}^;x`lkgVbtcBzkK-Y9-3%}LGT7TT}kQEg+^mJ$GnTqq3uw&X2^;D$+{hoxd)4*jOuSuF{EJ|GU!{L1xiuGD3<4bfOwDS0c{QWg^9n&LqD-6ni$t_uk1DC&Yx)PcReM5%+Dz<@0jCraxigXHUhG=bV9tD?nhwVlb<dSUg;AwHB0nRzA$0qa%H-T>7b2+?X3Xw<CDb$kB8h36$`aEP^NO1dA(=5RNle4${3TBwq$a9frD;TH{^imDPPdi<BkKhf#5PsSE9y6Ghk(`(Y36RZP8urTLMyh{@)359|X^5|Xm!0zB!c$zV9{+*Cj%zBjpXOselXDk39=!7E^9+I;yfQtEh^hH)P$q&6aaB+rK4)Ua{oqLhl6Py$>>CqVP*>eb6XExgMr~Tdo`LX&1T#f=dxEvxv@KCgE%)sI&8s}n%n|`M_N9GbX<{&kE`+lk^BAUhH)60U_z3hyCQp#s2pg>Gm-6XQRH(zdUyQ)H=8F-OM2>~4f1_Jj1-PM_<UDxKU`|2!<dSZ8Zu1M@Wdg?}W3=f$V+*~Z%=3Cx04Z5tW!syIhlZwUCSz@FVKIb%YmUha5ZLpWy0`RiOL}3JC918}A;}}lG@rz%PB`-No7U_M3|CbNHe7rYRb0WvJtZ{w=bJukb_BKt9!<d`MWi~jt>~O-13r%(L0OIrU<l^EYi@4|f@@%<JNM|Lp&E^@%LCtlYbJ_;CjrUe<ak9}WEpG6~ncJMxG?z5TJz9Loc|vOvZMdweISviyl+T2=O3mlpKMw*wZlORQ%<}`qU)o$jWeW(4>1GN8ATCgxPyQzlCM^@J1ET}WNEbbrRvEF=xKn-(k+(`*W&9g4MNs?@KVhF{okht{unrE2&_d*pxo9$%EHy8H?sq@Cg9A4}Z$y-u`Aw!<?;DY^N|#39%lO8~z3(xVwu41FLoK(QJHH_@oZ77M+~H^{ABd**$Q*^c(}X}P@D`vL-~bN769CB%JY?MJJ^AMdhp?>H@PPEZ#}j!xoX3US*e7<$jY*91pi88o;oaSr%VZ`kmzKpnu#E9(pf%TM%_lThK8Xp+g#s!hG92>(^5(ur1_}r(Q9)t<5ys!t02pTTDos23K|MWH5%d6{0SU^>TJ&<}ke<~Y+P&ld$;eL0+N4hFl-Ej!2#%&7zPCz0sY+)9)9;;<rFFi`%b;8)m7YqG=ZUn+L0HD;hmosb_?5D@srk5is^X%x5eofNv3B(bX^)O+UwQp>{siLUh88(3a~)5Q)8{l{#3$^ray_|YROXF7xXtT&*Z&iS4t+ZRmm(Vy=)s|p%;9_zsWN5`M;kNb{;yjqSE0Yextlo-Cu3QbLpE&qnmrcT*OONEG>d3q(H%ZL=QyXoS2&+@4P;{{%?eMtEVEOic`;Vb+uR%U`C6q(erjfa43ayYO746-ORqFB{ipboJrEVS3<d&Q*H<uHEOQ4_$+@Ff57yOFv#XHF=CbikZ@T}fcU{~(g+Hll+`7chIq1n<<{oMtOHD-68q9*_j%c8Gk~=sUZw%$(^HWsLKw#5hu|!?=pX~k8(^yG2!iFl`*lK01tb|G&8>_y?I;pm}kr^m?9hr%l4OY?`E7-QiEh53d4N{h=S#w(Frhn$c;u!S#vu#_(Fl_6mH;Q0ZhLe+!WvS=<`EYsS{8fLYu^*0k6F1nqWG;Tm5W?t1E@t$6&)^)s&M`0+8RHLnJB{7mlB_T5@(FHm4$6@`X4lOPe2=_5mj#r!mS~y9>~fd$dpv_==nNU$8%{JstZ)%lFlO8+5)=&mV(hL9c9y_s(BOar7^=P=Y~3~w=U7`Ii3f^=NA}#1aDNP9AV5P0#esLn-~@d9148E}c9u=_Sl+h%^ghA&CL9+OC9yQAeQT@j@`qc8N9W{H)O*VLDi`x5ywg(H)3nkAlNZjm@_cfRrf>N#RheJM{%oDM%Fgvc_vgfL_BQl^;+frjYH&b%C?r4sEbG_*C^yO*t8pa+n)&8S0g#oB7lEzu`uJbT%BT$+BuP&TzI8dwe`TE>(fg~lczbH2CL5L;zH;Jz>Fb*&6uU3WvMpB|HIZXNFceK?UOD5&w5knj`d3(^$FH8Pue%S(uj{fjPh$T|`RZgC?c*=Eb?DRO5AW_H%X#xT$+FD4MDblj;-oQ2zb=D1I`(pzc&_9c%h#GUualXmdURbUW}<UB>Nq?cFjHD(9FdMA;>i*XiQIpp6FliIR-TUBu5r<pp-6;INbSp8h7_5oDI*!u(10{DNY>~{(pJ)$N_Q9a|Mq$vKRTFRS6?|-)XcnBNvrd>((e6I?CNr6*w@zTy@{nJ{o;%fbt_54^J%6yMmr}yNsmzOVK$p~uar|0V!I)Fg!Em<Ui43Sf2AB44S$DP1Cuh7$#~M(#S?N9uHrH#<CruttEVfYV|t2{dbeB4A=;GckEE(nj3;m7i$KU$ZEa+8Pu`^d+K6fKRvjlfT{-7<Osg94iOQNklWP^GMUz@d#Tsp-W(4-7uWHV}<~x0=)lWDhHeno}+8Ha9kb;c-FD)T*6SBvFN_2|gU_t@9la06(#Z+NW_`vdjFujz-#KoHGgqVoH)lvytaU-M<J}wO|gMv!-MtlXHpcsO}FcP&&7*7-swSx^jCkje22_2k^!cGZVQ7LHxPZCrG<-poth>b;2l*A-OWT0)ci5Lqy^F!39z;7eIO7ImEonGSq0z5%nkPb47#bbgEGAgj(@EAnbr<LjmBRDuk9VQ(i0zm}HdN4DX{954PGxC?h|9f%G6Ej$zXw{st<3+9n|4z%_?0^NT=%?H*&$yL2!g+M$7Hu1cIoB?E7SvNlDy^nDCH-IN%w(p@tJIceBvG<5iAXPFhVoAG#tO7DR-&YzUnwKuq}5YaUUbW;jGU}+PF8T&%4~mnLumoI++cJ+ctxdT=B+YXN>0hOg98YZ78cKCD49agfw3hlVd`37=`^XO)N!q#0}C$DKtlO*U6;H#?_^||yMK6e8G{7-x{WyY!Loii<hiEh46-0=QWrd$d)5><TzIVx9~N~6EWXsGf9-^PdiU(uCoWt-9xK^*OEVaqGQ#I_zhe^PEL1-_Xax0JsiEUa^SdzNknJ>ifWrX}JO6ck(^7Q0lQyLn0Eq~Oh6q6s0099M5FmQdy!Zohza>hsr9Ogxu*@JKWCL>6PRGhRW6m1Imj3L1Te0asS%Wl79WZaoXeIYn$ClQAdLc$7{0CuBE(v`son)Mis6?3Axe`zW!!Q6KA`poK@^~~HjY1qv1b?)lhtrMC#Y*Iqurx(P6bMmZ3^ND@0AMf>AONjtOJF7nK@C~6IW9RsJzmWZ+4bZ5Lh-<|tU-rFT5F^k{zfNe2OJA)gv04elJN`Zb0uBa#@7j&(}3LCDQhODIM(0;Tu;TClq}p_V3;Y$Yvq&oaTH7l2gn>xyiT=V6au}`yMJm1A~iLbY$c``twV`}E-{<>CimKwJ+)(foc|%1^dCGlBOKv6Y&{gwvq1tDIe@3HzQ(T`+U$_$UTbs{yb~8FX9t_i{JI3(8%sj?$XX#Fa9CQhFxyirg!aT~)=I!XT3!|GE6XxSQyetpzQN|YZA4gh8F<r(PLl41|JakOA4qSWVwv?}p8|O@5Pr>PW-Cby7FVg)(Y1D3fi2UmbgwXBCVvi?sAm~(aJh_t@d@^#@Waf$R!mO3MP`XCi#xhmVpVH%I=d=5`GQDT1M9*#$mWv4zxf7sR<>cvddXa|mkM|;#g5>}GG%e%wS=C)om?Q>U<ps+3R+S{%1!We0*K}caY#KBYZTQ)iV>c9=P|d>wx|r-oN>-G$7+}7k8L(Ou=H#EKgKPj01AAUw)ps3h+TWXTDHj;%&<Rkgj!l~?-k`p@_k53EClt=gz9DTXWVzKuzLadyk;FSmyYwaf^o$xAZkmzd2~dJBviWxRVj~4cvcq}fSo&|#TPq7=LO*qmX-4DS)a?OjDsQt^xCjImYAsBveq8J@&EukotC^hglrNI*DJZfd0Q@H(Cmai-F>8Y&$NgPA2_-Ju7yp*&#mW}wY|)<6TGw_DOJ8gk7wyaEt}AMzj71R>zvybXxs}Y9_K1n2xg|`l~9UK9Es7OFrkXpUasCnAx9-=Enqyh6yb0{O9JIyIE4YJedQ<p3C2Yojmw1UV}idamUE#U4WL&k@DCf6=0RfNk@^w6dFid@+WP8V>>?~l>T8Lx)STiu1xA*^D2<M>YJOW=Sgs-*i>km7C}HO;vjeuwfhl|piMvfoGQvm6N<T2Yk^HRz<XA<%T-YMZM+qRZ?5hjR`qsz+AS7961sA41F(gaDvsmxYI0fxp4tl_Jk$^Cn-X}Ie^KF%AtQ!*tFBKT<aZ{OV<Va|^#EI4#z_X-=i^IASUz+k2UJesC+N()%aK@MdKX0;+VVZMbniT`&FK)wE(nvRI803c5(X>iUH5MubjGs>5%E@`v9KuQCny{9Ug4$HB*X1;t+^GBtGc~e~i9?JNeFhp=`96(NeRAFkr1N}90f3B^v?HQ#6pj~BBNinU82^fpKBK~EF7@aN2CXA7BZ$40^VAbFdQ_OpBR{{2PCRNWw2YyriCJW`6tZ%`6kD;!z>X7YL+Zo`?15PHbSZt5seER|L@55Q&{0I?$EtgmX(9L`U*C|LsU+digmZ1Wc0#e*Xd;H>IRo!Q#_KMCz@3H3J+8l~_=0AG;d^v$lubeHZvqZBRB%<rojLBbN8pfC@$wBQC*dPdYqb21gmwxg-uamm=&Ya#In0y37T<K5JTVzy^E8YyDL~9<WelgEL~LOh&dbdMdV8?L{j8MLBQd3g_6cpV^XSMF<#6{&w4KRO!p}ZRiBTF0g1gPOP@7{b1$Dz=5jK5|Db0U_KuT`L6nrauNb2T2hOz|XtQ`qmwGdL#QfuCeB_j>d;l-vvJ5_K__4fKjM~AQ9Eyg<<l&waQHOBiJ7Z99^<ND#50k$~HC0G5H;OU?K{VsywL#iyLm(}GW_0c!zou6sbZKAkLrm@u4p)$4&1!YQosbZh4iY}r}EiVE9s{})muZ@}j{~rMiGTwjVQ<<*$Q`xxH50>W6mx1Lf+tr*Lgi*LVn|BGJix|to%x!|!oH@Eyq4x9BvSYQdtfFPD-s!450fzu<$371QQ>|co_-<_0#3W3>Z1sgGf&}fCMFRk8eF4>UN5w!8bvj9yAwF~yQ1f)(LlYo!8O^MHapug_@fB?tGhd%8T8$)G_WYBkn)c-BL8-BFC6HjN6GZe;aHuh#5XgSxv^I_LCOn;7+7#1{O*drCI<kaf;34r262WHlViGd^ENGA;;6+J*jcrs`bm#-W)j_I&yMliNsmVv*hxl<h6R~wHRCeaAL2N*$xpzZRaPXLMk4Ghky-~?F%lzEhf~dOZ&)szZHEpb?B=6)o@AkSprTt2BX+C3hAZ#Zytz|04>vU!LBAtY)F`R?75xY?=X&q_wqe`##w;IOZ!a*t95}3d(&;Kp%XgP65(S7`K)=^n}=cLY3c9~sWPssdOb-A1~Mr<fJshS+KVv8~DH&9TN!Hp+29&??7VBOlAv>1!B{x>2t2Toy1POIgUS3*9S?<&=`^})IaEwc#<{3G2JQ|;suK^=p2)aDedC21Dv)*`pgZc!%vDk@b|$-hwsEW6{tw!rJ9A6~DP<CTzc;ySLzH|O#q19C}11ve?w#S&{T4z?ibtnvm_Sb8pjB!5=viw$3zG8Ls2U2#(|Kup=9`eyYIZd>=w!erKuGq@O-*c|P%6)s)MlWOGrhsGJ&;#}+_Ag%UuZPx-92bAO~R6c9Rol;uOW*Hx8)kBG*hF!}r^HMCytLQksg*~Z$|LNODq;RxGYq4B|3T(z3E=OWPZKpHkzU!)${x#3AJ3wcrwa%A?&{WqFouC7EXCuoB{s}fPmfwcvRwO0iZ4)5aHsnYpi@YnV#=V+^*SyTp(@7Hhlf_|-oXWUBqsBmDxtb>Aj*KvB8B|9C-ram+?*476F!i2h91<?qLgcuCOM7Z2k6U9eEp9sUUWqFzvb$6k*kFzsM&-s*#EP0d-<B%5wd)8ekC*)cToRj)m!A_3e~eWXJ7G0@z+<BHmogRmJ~)ZttI7<mF!$9=GR(78x~XJXStr%E_gUq&d|d=G7Jol_zN&7FH>fbZ#svc&0Xyb^r>A2}mA*Q%yV1=84oEVJ2aEeaaYFNZwAbaOMLpAbnkbBcC#e_cmdjdvcW|7fE_&W}Tp??fTf;o=>wDNcsl7U54DE4|gmb5tkm!Ks2}txtu53X8<f8`p!iQHg1<_`+l!WX&2`N$3YKdw;{x{f@e0rMz>V9)c1nSsJe`b=+ql#7RXVAq2D53|MhNn$gL$we<G1NDj1KxgDf_*3xuQl>&;V2IXRJWiZh`Q+?Us*S$i$cv3XStLsMUy5=KTB4fR?2XjII*!-B-qiXB>tagP8%{iI|`1n>bbK?lte3Kxz>ae#s*q#FwN)|_VEfJaZ0zg8&s#?FDng9Eb(!AGa^p6iHM{ZKO_xm+8^_A`i#Kk;4QP{SpBlptY^jdtM0mUh=6NeiK{CpE{BYGz+QAgZj-5JxoRwTWorm+xLiUbE4eFa2xp~FhgkMg^b=5@A{!$NbIJv11gu^h=6=^lMPv&DKPCl}ex7v&N@-D+iH%7k@E28GtLQ#{m9TU2hlDH~#*#0TBMT+D&`--1{Egu_X8D7`rWUpuD8A+lHls0PX000C&x!v5Xn-E$Pl4B0XYw3lfT*6;8xPs4UxgYu1d#?<bNwNJe-hXz1Hhd^b|yj7{N)34CB30*>SP3eQL4gt`|tqwPs?u>0EDF&q1oyO{>&o=qgOVX+Y1w((Oh>4C^nXgv$l5!I`%Hl;waqxA;xhVNH=86V6y%kj;DDQ?5a`j@^(Iz$0Xw_JM`d`YcUG#k&bKO8kRA=kGvL8BWuu6!#8TyCmV0n@T4nXp>s#c{K0~f_Z|b-Ptfp!%M+ORzJo=HlY@FwK?d0*K3A2)-VP&Q@yX!&+W^hwr?B<Y)I%_TFGIq1w*q}2aJmXPAX9CQ?gFM1oCsM*9k0z-wV0QJsBsDe1p##s4Nxql3v)6ke({#z0?{JymLA|65=LtL(OK3*$&ENIj4Ar;{Pg1PvcyS4JrW`LfaJWXd{Kk1%s;VRylTe0Im_vU5*BN{VgH?E4Dw<rPje8!M_*;d6ilr=9ZmJ<l7jo*Z*>BvR$qR~%7>ng!ZGXPcSkFb$X3v`x%~Zu1sW-%ic$va6(&N1?K5Mwx>k)2Q*b(7p@xE$wN#zinGnR2DQAQ5A@?9?rbC^l*dYiq18_boqB;KO=OEnUL5;;#yzc9@w9c;x97G6*5SEKjG{d(Y>gf&N^ef=EslFVcxSPVa{&xBV2}}q*uBU%d1($iltxh2hLlKSEJmos75UkR0zl#d6!INbZ;U@)LCBvAO1VvYx2b}Ojhd@as;GCrkFIfZfRBYh+RN^=h2QTC9dg8{@6DRx|R1xGgjjX>ZOTJ3|?WRV=(Ful7ee#Lt!GnF15VDO;3VrFXWMNI<M1V!v5|`>#;D$Fg?!Xm+Fwr%=+%3L@=H#NxZV*v0-WYV^ki|R<;-q+^&Mr1)zuuWzgWZjbf>zbfsleJ2>3`ojx>AP-Q3kg>Apo!#tZE*uh%2&8rnnz?_F_c2usUZamG(t4)ff2!CI0gv&9%FEt9^AOxYf-#29rd{WeuTp3yDky-<@6=C2AjLnmWj!MD+GdNe@}FAmigGi9ZTAQGB)XHjiD&6J6`bPhYcykA<i8ORO&Dg>U~xaM!Rt4OgMe7E!D(^`Z^?pZY?706tsapkGGIK1z9mZNtMwM~}AMnp!AE+4CC!e>c6H!BNYCaFqKt(a`!<7@;n@VPXGib{AQpIIyhlp{}`8(?)?#DIUSVy-_h$P%m~1H9p0+R(FTO8^IUS2~BSLt>A&)SEk;0V6VV#cAb+x?tFw&)@h{hKa0K4@=>iBeUPOad2d7mMVVY=)efx|d$;ZL?@V^7N$*AWEu`{_XGNyx;`h16xe=WCxM*s`X)P3}%L{WT!UHJECmRmgJ#btwG8Cxq-&JTM*>6Q`^T8r2$sM%lke=X!CQtf!a9q&C-KoZbo_(VuGOl}c6vzyW;^-4DP9E-FY|vTZvlq1)fLLPi-E(8u%7rw@fc8JRaydX9o$J>+uSTf<_mrOR-YzA{C}wGzfRXW>l@AU-R$~+zZsW40#qjbLzNy++Gq=Rz6c<I!W9Sz1DF(LXHyEXiJok;iX!1V~A#SL&@pA!sXF(;O7bo#|V4qc7J@I_0yM$gXMqV~jqVMx5v7I_*oRC!~>oS?}7M3YYgPgQ5JHjvQ<<hOU04NOU`2}Ua4g_8(3B#(E8^x9VVv+^U01w;Lk2yZj2vCQ2)<o{6eFzBnc42x)1ViOW60>aluJJpCm-7}(C947+wy#=q_yuv72+*WVHQRN8M9>Hq8Tr_XT!#q#k_ZVq38_#V%ruI66;d+z*=c;^vrb(>I#7o0Y3Qquh+(TLYKtHi^H*eT?rf8DU;sotHk@2n2NuB>8Vi(1kmfcRSV_e#!2`J>C;&N17(!rHFCni-(VX2YE+|@bhha-{mK|iCmVpj8dONw{VMOql^?;%-HsNQGRJ;AYO2{W61&H(5?tV<z1T6c<^g=U{28Av(JV4R=<>A;+H;~<kWr&U7Br`$}$`EDaBgZ->pv}Ybjj4q7K!GD`X&8xe{b6UREFlPw;1uFYu?v#eix`C&Ixr^R<5E6`$rt0M^_>D9B>6d0)At1mG?bT4$Ri92Xb?;Suf%FC`?O@h;T^b!xppGT!07BBn7<h7Vzyt&;E<XA%}v{DItMkD=!cRjsge{Y1jp_lGblpEAxn-qc!!KhxFNxK-;tHH(cgk#tJ010-M)KlAvD<}HsZfE)mMxn64m+nh-@iT2P<D<<kEJ;2{cE`4xpmIrV@>zh~^+sy<nNh9$5K_z9e}*b643N6H>K*1J2(#5u8bijbDwq_je5unp(VvfHnpt%+B@x^bbavA^Erfm~3)hILtnkVMVG9)7QGKt|rSc!7JhE9^OkIW1?D9aB9I?)B{Fk)ddZ;QL5&vZS`+MJCTm4K-3;OU}4(In<9YfDR}7Cwb!S_&ihyaG6_^!Z;)Tha8@%y@ILn76bZ6O4ThytWY7+ZEW1l_pt~zm$IBY-=d4rl6R{H05NGMzgk-mRYr&ET#W7Vu*W+o`gqj;Is-LUdRtA$;x*jgEC;{bGZ&gpPP5xmyPzI(d+NWhJ{yEDnpS%T1IZ}w>;bS`j=4Z`~lEx@-2;0{WBiL!SCsdqNnQ@pSMp@q9dZgU{F}_SFItsEjtyvibHldAONx(kh>l`I|)kGG8gW4Evp>WI`%=9M|od-74tO38Yiq#?%#pUa?i?*v{tMW?-k}c*>vf=Lz)T3_OUWM+1p?&8M5E^43fDauiu}Y%2y{^K#e97qReutmM0h!j)!jIgYy!pc0=mF$QwI@g<$pEcUvUIsChid#lN6EdJ+qXbMFVjrYs25DpMo%Ahc#f|t@Z-r6=nOyvU=Hgi2)`tZCYt22T@=LRh#dtCH{R`4O^no%;2(^@LUS0sKs<Bpn*mfTv1o&M+#<n+cS*NREn1iV&3L`i0|d?NsOMzB^*hqtNZpi)K>`an#X~n}n0Eq;z$sTWxBD){21n#{sE|#Quv8I!)e{Rzv}><ti{XAa+Lj@Kn07tt20Y&s{L-449n-P-gUw)~IT=R!Kl>zF`=V8pF8;k>XPwXbv7~@mmc;ok+2T6P3fiJ;H!s{*$@>*xW#!~|AirRq4yVhPFNTFGt5^9XLctiRm<``iqzS_8rcO49F*XuOr+SeweC8HB+xaHsp?v>WMibrs0F47F#JQN63oN||8EiXMqva+cXkbG*(b^a)^lLBJcznc_O~PL=d^bc|O}i_Ah=<ZfEb<tYw{31aVC_BTG6>o;L}#w6H<=!nzz#f2o8Mdn`c}Zd$eh@hE>kJuIN0j(w4%|Auv{5nCmFLixrW5T&XcrRUFIfQodv465NC1R7WYH9dh%wuw|`%OD_~xD4=M8S9ESR*!0AN<qzG7*HzdnI-vqac!-wb<(!guaiWp|x?i=#Lkfxb`o%-lk!PBw~13{g6jAA%U2RftEk(%}Cf+~N{iQSwg*3RT(e$>lKjQxrl?umX5-uZ8AGLpwy{As0_S4ZSd5Sx*cX)-2Op>vv@|8!Vd(|kZ&M@!bv<l0cTrYkGvGI6@Lxlrzc2+5ICA}1Wl<}R#@Y*8@(*4CotN7PI@6~q%z;sg82-xIUW9?vwz+mTij2&S*)UUz|XdPA!~B9C7vERM%~bCQn!jvG3gYje@D<FpHL*xIwG6kWCzLC`b@Cl?d<h%&`o?J&=l+{^rS8jebW=zbwLHXots8O-vKk(4<2MlN_rM2(d1Bh)egdT1(6v8&0SkCtMauKh|PJ#&yPi5~2c{k*Zsay{;_lD;CXLAXO&#Rm2QJ0DW5AcEi#M%!i1G~Obp4oG*5*YCbjBOk*hEF0~VJvH!aU1Hoa0vfI4*+>?^VmF5L>&*)LCnex~oDH2$Jm`9NMkc<b@{UKzSV5rC0!qhuz#%lCFFTYwn;Cd}Ye=CNmtNfo)tE#>D<r)Hnmnc`$aW!|!T_~4O~G2tPLEfjmMe1oT}KwQ&`_fa>6vE2HN4BkvpNF&qSy#e-)}}G&#okSBv3q6=<2qb$VvC;CPq0{LBTl2MiyDX9?!BT@e6Y~Q$z9c*oa|eir(HMD<)BBEBe?a0V)B)g*mw<dzB1ia)r@254X7ZKPI@YbWRneo>S*5g^7SakUauq$IEkuySMgyRs<BGhD^n;v$so@*v7vovT?!7U#ep;BJ6yta@-cTlw)wi@azj@g7=!faGni4z;H+ueZ)g~WfV8Ry6>oz^Tw#bZLyJAzkHh)FdIRbMyZb~P^G5m(ArvNYh}$Bzn0~BgKOn|z#=A^{Nt7tpwfzk5LUkRT$~>4b}1{qV>|mfgoTFYm+g==xaRqIa(8n=f%-2oB9JV-5Gug)oCEL~BC#zsKzP$$lWabzUgl&3h=EaF0XeNESLTzmK1LrBfX?=jU4zyGYtT=*^BHP0-y&>&z=f?ri1AoHYYpm%*dey-pw=LRMJ8?kY>?>ghtCF8&cC!|lhMMU0w{z86|Ea868}v*(v>!-0TOnVSlZW71B6zN0&~T(A~(NnKPl_x+p5;I)Tuci-^n`=3Vzi##gN9Mdj{b{GVnuYiYDO9##oy`)J3Y3Fl4Yq=Yahq+l1a;2EE3)m)PK<cg#F|<n4^aUb|2xs#VJo8ge$Q%olnI-CiIi8ugOqD0<w2dE8*iqTUKrmAaSbe0>X&f%=}-aQ*+LU7MEG9*iQ>7P`|CnEdmQCLCotf|{O}&MNiF`BI}E$K;c$vaM0tH9@etTkW>JfXM}ScmI?#WreyE<0&&|h(CLWjp=qEx#!M*Z|9$#aj-TJoVItY{&iFwO-D|B#*S15WX>ba+snvmqs&FlHXrbabp>6s6%ML_1#}=a{}34~`jpC!D}V`)LxXDu%vT0+m4gl81LQ9EYBB$pGL(==2PNjf%I!&q^Ske53Fmj++qY78aqC4;eQ`^oh5-cvyzgi(5@K{!a&ug1k51yrp>^%M^$@?i$C#DbQML+~eVi$nx2DB|SAF*ysdW%mG&(5=U2~?w4I0<MR9rmg=R3**@J4~k+fm`7HgO7q@9Z_PFftpH*`u$1MC?TC1D)o}t!~sUms}K46B}fad#@IaCS`PTJ6?rpaHq+~yB<ZE^Z-U>h(bG0wf7}=mOifLQUASVB&){RJm2u}v@3uznzQ9!cKW=kvgY5V9u7;h=8C|>afK&6TUVsDo)3*`l;2K3po>lMB|0AA3jOgEKE2f;tvM7iV)OaCfXSu-A(L)6ib*A4S?awi?stHtdfF9_;)3H)1VZmc^}rDkNyGa$BeW#Z;5B%FZCCBe?AI(il98Nweyr-?u8jR9{aNY;V_+@ZO`Jt*qG5h|j1;EV5)8SC0D_SDFd;k;{;3}eJ~S}U2BbiJXITB6@e0Z)lTl1{*ZvulM_77k^gBauP>q7p%CP)Rh`w8b$_zXArK>J~wGI)IhH)tlRmLR%SSa4vyeELQNf5?9ju|kYX2t?Cp)DP^E`tQtmEDFEkMHljC{5mh{E%dLfZU<DshdT7Z*k4G)C{uK>32-U$aZ`Q8w?80v2Q6$9TH=b(rQX9T0HpbCC#E<F9a<#OZRafFDbsJpN^DeNSEsvu|G&iuDP<OuxUtp_Ch?XC>~cCU{WS(qA%Q9s9Q&q;WbQ55WrS}@eK_ft4qC8-)H7d02>&IqT^Me|Df*D$Wr<)Pq)!%9*AJmRtLYOhI7I-oH{vtk9ss=bQ?Z;Y!VvjWCk(_`~lqs&*6j&??$)nY%}M?8)unw#%(Z&Ij8y@!LD2&&iJ*NG-(k?iZSPnkaK1&zs@-W1B`Rdb+I}rA<hXUsIX8TmOFFKHk@;^NI9NJL;FVAUE*(@JtsmXiU;s|@#CN8oPF9ksb`*(R!ji&sseD{IJ4062NW(Iv&I$f1GS0LwHRRQJ0)yV;&cum`l<UTxq}MG?8>mj`E1W~MN*5F<jd8o-5&EG=}I7KAGvDdQ`#<sTs@S6fIhSk#RUQxycH$dGm?W;ROZs~{Mp6OVIq?UgMqhrA?G@lT6Sx=&|gWY@2B?Qq;M9+6F{Ff+#`iQ0xm2{00e>7&`mpgi-gfi{9hLluqkA_jIc6-LjoQ#Ph|imD7=Y`hu9+NU+ZDI&%zS=oaG~xSKVR2@PFKckV_Igw|DFT<eMQ7z>#rzhg!<DqGS&iZ(>vTzNXKMSl-jzXlq@t@FKKTq9>pfyyOImY<zV=57=IV<p>f$#z5G{5&+B&ip3|W+?R$Oy!WIEvI%S?Fkb%i+;~#I&%<hvUj)&*Snz66>7U<IIDXVd$M1OxgWi@Z5CbZeH09VmQNRV}Tx`gnEyV#RHolH+C*`|R{H0U+J~=Q|g~fz1t#Y6Hn@|{+Pf!Zqf<g=RXCOX)@zLWD&VPy)f%+-@jZ_;c%i!ufTd>ZybMyX_Xs(a)Wz`mRG?Bl6y7pg)cgh;Lx7t7ToSetG&gk@dg&M+``Ik}1l{CXue!GpKV~HAQFHbuhDd@2lk_6laffE+#IGz5{qF9e?2I}c1?VVDpH2vb3OKh^G`w#>l?al{+yQ{r`@Oz@7b2+y@`A@=ovV@6BJ_tC5Li*;CFe^BWS6Ah2mLfdUkVX>K@Pgm@I7sP$20dP5MpL;)3~kaQVjy>w5Fa-OQW`k1jcei3g2mNply`&UkSICBrH)0Ai31uj)>~m*Sb(M9aQnO~^flZupuF2iifm3nRs{mCtfXS%*?RJGtC8P9VF?iY`&G*lth`}c_=*fK4Q4`%&c53VpGw%-uV-{U7bNd*_r-piKfaXuB?q)-)qZ4k!B;n-nEhp<gMz0i`4^~4^fb@1EW~|R9;jBy(I~5Ngy-{dyL5{6AURQdzVl5Fy+G+L15*4){+3Tbb}y$$MLauaE)hJj)PoRsDe5Smcr|`8$(oWk9?Np*`^ocLS_qdlJ~k~d>n-o_h>@DiiL4G_Qe9|GG|!&A&af)Fv!@!4%W-*$OQGonV&yK&Tkd&gxCu5|7m4$}_(Tz}kK;fFHLgg$%CEY%y|12o9WI7rS~exC!A@UXj)6Z5QRIpMNU`A3ya6Id<??V}0HJAxVZ;KEu)rS06Fx{tJ@^qD^XB6Yh^lR@<#n5fxc5&k5UjuYkZBbhdze5R(EqvRs~H_Iv)ct%{ra=7fSSd4zrspa$B0jcxmm*PPf#9c*_<QTZtK3%4ur2oztN-#cHaXOqQiS^NZCBwL!@9wvs>Gi3LW+RBPPO^!cHv`#<x9|XqJrlu=K?w%HvS{YtY81Ui@OUoX!Ni1JDZd0rdJqO`v>~JC3A%*4=&(=tX0RdgaW0lSsfL8IJFpqGQ3rS?J%~Eg>P*Yo73$i)a3^@usa47d5^w6*Y07oaxsrjH<{;oI2R!ho|F4#_VLU$)!}RnaBa2CYqwJ8%VDmNE8E$=C>1J+iRVcE%D|Pe;sf3e|GIN+k99kK+;^WvR=C%Y2)Hk&o3&>A1OlJ!jZ5nG=bgVsW|;EH51G%$<4Ys06PPQ`~s1}9{BxWEJl`6+C|}w7MiGK>u@n4OJ{#&w^2HoW<H8mXfUENDx?}6cLh{X?Z6%Z;M7J$FE$$b`0D*bV($hTSOHBmscIX4X-$<eC&!hj9g<~+**-#WM!)|w_b~4993l}e7PJV>l4XGk@G-qlz|M1S?$j#?=ENCwz&rVUN4FB^fH_YM_d<cvm?w!~!Ji67M(qUuOw1<RYHYhdcfWVD`Yd~ggEjLKta4(e*fuq=gs1Pt%DPZbuzMEAoJ3(jc!XDdy+_YKjy(Oo-=fEO;!3V0ZTIF`hWHvchro3WFkq0Exq({x2oWSDylAdj^9v+Ocxm^BD(3kwPLVT%BN#VyeoL)QW4gu$PXV*fl^LTxImA6Uyf+$<5E*DW{vkmrSaQV>UWTZ!&o@ckNg!u!-=TZPL`8^}A-r1**wlDScZe_YoPP!;6QrRP#{(fSm(p{<c6p@*8h~>wE;DkGT5D0DY%IbexFe!T!ZeQnG@W`bPDpd@(>1}!wFj4(P`7N2cZJNF)1j6>R$OQepa0EF{*s~DZ-nlkGo-h<O_j=?L(LhIJJ49OzH-IxSR*SGsOuPSRt%0fi>NXS?Ihky2GqkyG7B0%@3PAj%#%(w!DEC|@_lVpjIcBH^iP3YWSeV3VB5@lZ@o~kjXK6GBkki5M?i?0C%b4{&9&Qhmv=U>r16QwExO0JxS^vYxR;KcXRxi6K117?%QnV=f-E0R0VJ<<0)dR#)C2ff=4l-I)gj8p4GG)2pW#M75vrjLp8(`lEQoh84c@VS0bAU&L@ljw9nq%-J3Os_{`|%2oqc~2=mx_%{A*?zLUpHf&7<W__NG5WfF*q=(GZ8$)N_Hz*AGWMc-Si94>GG{9jcKO^b3azbQ1Xa@0~2zo}ctaTHbjtQH;JU8}J+ljH36zK5RtKER(A;HS-AE!)#tCfsIEQQ$42eMMVt|X;C|X|4`3`V%xS?eqVln<%GRQ@y&e}7VBZ!s<3||z?J8UwbdZ3d|jf$lzzbD(kJk+6wgrp!zXlps~__5HoNIvb&PKC%BIcTHH7mK59H?nr<y0QjIb}K!|L5!^iqJD_`S<W+|myfu=|ZTtekD%SU(o^mNyzV10E8b$vC_wk|?Ol5=<R6c#$tAwvvay7y5pz0ivllxjo#-{ll1%;vRIH5`?u@wmhIVqnxRJew43hIu<$QFO;tu%%uJJTd9!(iA}c$)pWlD>sh70GxF@M?DM-V&rH`R;!o=>(~!a=urbk!(gmZhOc`Cj<i>n!qgB#{>{t9~+aIZ$9CDnPeb$cx<tmv@N7zM#@EHe}bs-4$(M|tLX#M5jMNrxR3%@*whc(kM5*a9bM))BEC>ur^aN>jLLqhR>g;g#yW$NZGC4X>YK&&EVWRaQjI99WSm}Fy2#||6#qZ+hF4#&v@^u|?RnC>Ie<_ON_!?9BGS}}a>NM_BOzy&b&Ow*02BQ)j9^Twb_mZmvSt5K9kK4T7JvN*e1u>#$UxPoGdJB#iXeN)g6pq}QZ3!%GA1PjfnsnAS}vUu6)?t72K_$7Flz7<dEy|RmBvGOx(sB^cp@6sRdVz7&4x$xu@BrI|FvfrZZnk7N@M4LE8YbM~{yb(|&k6s}Kf&HXC)psY%KSV6NM72EkL3+aJULUhyxvSv8Vou}eQ>M~&4y@k5JLl4v{WsbBx-8{iPSKR_QJ{M@Y{E6$JEe6q39dNg<>ytVi0S<b&Ew%};0~rb*4q~{=0pKruFOsZ!7I!57o}tTYc|(A?K(>>{XnQZ)9zQ>mYbl)c$V!dUrPFns-I~rjAYEt<6S0MvR!+iO?JiOZko+we3nL*(xr-T9bs^1`2KKMBWgHdgk-8;IP84j1c8nRV28H6-8CV-UEu#Z`eXbCtHQ&1f+x&m>?Kn7)ZpOS*tp(U>~6OMC$DK9JcKk!-7cvThjx(rkPNrRVbzhpN4nDZ$4FKQW{NaQP|Tm{lc<4EJ|aPGTCHtJFS+0wiaYwK9d>*>fl3OoL8Th7$Pio>ohPofz=>zUnL2ImyRSW**-Q&KXC%BVXgdZHydoan<}BVqi}S_SfY4!h-2I?#vE~f7z(HeO050`>2ZSPP1d%n!FvVONfzsW>?cdzLOKE%gy9U-qJno6O<+ZG289b$mTm<$o@mpIz3yat*ViYow9{Z*95z~sk5&y5)$5g_4tq6UE&D17-OMf}}D51FLbYga_;fVhzwMkRmws~)8B*DIf<nqN8*p?TRyG^u3(yX`@gksEf{Ee-KVnWBgrD#NI*I90@(l!*%>1redKN#(h1huW5YuIx=NToJ#t8}y&V6<O46v<?mvl<|)QqjgG@7jy&JZ1CzD!pf9x4!N64Se(ynIG;yyyI6EuyeU4p46R~ba$iv#r-ba<~{+Yx!Hy|mxwy?e}5cP<e}AlfqJ(f)sHC$U(KWYZt)~&wH#k!Mj^+9<NbQC?Ng!#O=|H?L5(0A6Vh2X>NfUC%1(?bZ*nBk#oy|A#@wfKO`L}lfFcl`Y(UtaYSRc!&6*(n8n2)abS8QEgQ#*w47VtiVaB86OBR+suGgn0rVl<Qb-!INvqBbtxPH^G2`l<L^dk?CN|d*RDtt$M`FU0}1euu05oq`%a5%<4uoe-H)M5fbjU_{-sFQ9iP}ZQdaR?fg6hfK9sI&t1(Kfef-lLqqM;snGNsub|RWfPYZ$J&`Ld@K)F8rrCo)mwLZSiy?=N9T5rdwb}!e0_XBIzW}4#fxX(_D>!NaNWhsvY_D@^Pl0v7{p^Yy-l=!Ofxr*c_xBEGQ~5Ox-X*#MC@0G`R;I#o%^I;A2Z&Atc<2pRa7!RXh<7P)5tO-wM<#V?U<it%OIqI;HXB1(j>mvpSnFBZ38+KFBP)^QbR17AwQb4!QML6!W&^xx6g?507?0M)ZTKCC;aFt5o?%KOE%^xqMmU!jJB2jIl*uG|laJ!h7#}4^7(RHbvxrc?vW_{2>Qh0;LyGOB(&O!D%J^MQnj#I>C=068w@pu+#p6nUr>gwFMwTst?#_7^=nj29YPe|2Hj&(bXGfxl}W**VA~LnC`ZVSd*LEJJpb4)8|$kt`FO@r&EAiz};OeXu_=bkN|79X;<6?y+jBbf|1BGm~e~4LPsvXPw7>;xJb6r(PZeugQsnpgl6?_{_uQY4s?D?0iy$ayQFf40cP;9md0^@UOa-BV{u+&rF<70u*Abg7F^@IWLq0rh^SFHYUq#xAs7JW-ZSx_@Ml)#kOOznr^}`rh4_jH1hyXNp*ancFvF_v+;Mj~$z!47!B-nIU-zcfXkN_fJ6UmlCIo&=7~=MZCtb$4bxK-M$xtc14e$r)ZAyaK1JYnKLrPm7d}VCW^{h9pGwv5avQd6?@8|xDEW4ask4p#xSm=DxCVv2G{8TLzxTTy`fFzgZIh7AE5MKs<yi!Wv%=EfuPc~H1L>t&smX3#c1O8Ak*c98}E?X}7Ao>VTsp~~vd(kN@>yH2?+G+kug&xka*bfD*!SF0HQu|2i<N;!+nfCT5GcV5pC^=uZI~RIbTs@hwBY%w^S@HgWcfN7FdnOpcbuCee4OVckJ~Wyx-<9G^j$&V&-9^Jg>we-BU<5>l17M!Ey4@5f^tSlC_jd%z`+!shisx2ijv{uf?8zXh5yYbCr1)~jSQ5(|-}w>+#s#AZzjsHyZ5c%sIZWdB4{C+j!Yj-6qf6&8pxe;MF>n*E=z1B@fUKD#u5;F@eL-8r*^;XQ5WWChAP-l0Ii&*@8*NDK>ufzeAsXV;@<9h^cUWhz*O+T&?y;?>7})*_&Cz_1IS;T#{p5M|7=J;d&?PhqjZ!K!FU*rNrV=nXg@8$#RDqxk6*|Zokri*>I4PZH@k-2%HkWz?9?{bj3%dEnc6xJQHi(vV533xcNp-Ph5OJiT+`@KXU3!&kRO58kF`zyo>CwP8Q5>KCZ&xF*KydT({8W~Hn1-1Ix=pqOZsW0a##5Lcm%K9x$kcpq<1T2sWqWpIj^~5bug=A&P?5r7F2uVdHL1Y#94Wq%tS}mOK4pt5Hb1*cm<A^QQZ(VzMK)-+;Xb1N>cOs;<c}mNod6Th*FpRS_w}DDfN4K>9HG&|uAg%IcFd`&1e9U~L*(&WltYW7s(W3O8$hbkU>SsKQg$WC^GXRTSN6tsnU)S-GiD29Y%Lfjg@D4|q`tVal8h;HZ|`4}L~_H!#Pae{XQ=6{3?hyr_T!>VOuLk?6IfHXnlkb*^7YpH`?@WlO}Bl>NVx5Cdu|>V5*qs!);z0}DcsA|R}E4~?8e3acKbsuEh=Lqlqxr(uk|AhBU>0;YhkfHng7eU2gSa5b(LAgl0uo|ewCZ?yS&;dDkn?f-FG=wWWH^_I0iSs8?pv5d=^l~*oW`J<bW~OHu>r9)O{4HU;Wb5?%7A2l2g=zDQgX&wE84j!RQKEK7<>WlM2BUoiigbOa~+*!R)OJC;LMsoC&XC>hv=N5;3Ad1!izY#!CfoTj-EAl+kv)cJSL%&!4sy+QVPB98~D<ULy9~J~^h|4A{<D(Gby!j?FxE3UJHaLP#Xh5nrZqibdTyZ1e32GdnHSHGo%NF8dYoQL5R)0({<4Up&<@!C<wnL7jLk?+byJ$t=|ORZPq+HADsn@1-^%Gp#2zdwR;Z@wgEXxH8c#D;F~_^jXQk?nVjTl^Zh7o%jRWw<|E({8#Ils4lV<s3)Rkkd#6f|D>$eL)2{Sj!%^|+&LneJT=Xr;SU*^9WMKvGG@KeiQuyzuPh&?HkW2koq2U6&2PqW{++}DWu7W1VwyA98#H6XCoant??(uCL$?`0p5#B|a&<waNN!@SMAr%aDGu2yi87lkyo~OAQ)+$r`$U(U?m_NIAH|3!xbOX@vi`z@+V&qCs`Ba|5g)eqDD>|N;?Ol6DG~jUckb;Z8ENT0@CI-U$;~I!%Hg1D7xelpziQwWGrL7XQhR&J>C*VxlcZOP)Aewyu_ALzaJSoSlz5SP#2`ZHgspSBIViS6jd$t)*u*CDJ_ig3QREu;)^lQvRXyU?lp<9TeN?XUJaRfv;lyv21vBp8a=x;l@#-sGX4%5(3~2AQS>vyu!Kmn+{)KFUF#MwGCogIWD12x2u*fBJA4C3`kK)`5`=#eY;K12Ehf_h0Pan3U6w+VK5sk(=$J9JS=e$`oy~8$|55au5Fa-r4T-*US;$?pLj%cnB+wfGM69%0(=BylX)(;SkWZ53{f7LMdd&6l+z)H1nowALl3$5x(5{`=aQ6xb0!#_pe+*4H+y5YwH52BP(BKg%C34#YYz;S)OFw8>m(3&R)NF$&|MRW;iK$Kt}Ac0HEy*K}LB3cvH>e^=uh|UYMY&ans&zg}*Dt*?x@Yw#pSA?pFN~GDTD?Zt1Un<YI0sua~fziPval}Eo>VMiqV7{$Edp{<8&=7VVgJdRYdQ)i*-d7#ds{5u@$MgDx<-k?F#M1Wnj2OBq?;lETc`Q`Laj9yK;u#?em;tPcCMC-|Y@@ZlkQE&KX9$awF_6%!k2qA>)t#FI!SjshxSNE#WJ2beA+G>Es-0R2!9(?Rp%a;^;>kM5bUrfbg1A@ep5fN*xI$<UOMca%k~Uno;-qLtiua84l4OjZ^_?K5%JvWdDh{~pLZT<ssom$Q?sw?!1uBz-MV7G7^QSW|LQ?8w?-(2>=}y|V*w1kaGy;0I8K|gGQ+U*`m%Ojuwcq~~U?FB1rr6`jgtjG#aihq%um^75=#Dto%kT4&68~2uYB`sM>Gs5j$wf}MnDTFw0h<7Y1~drajmcz+-EX?Nc$ci(kY-mNK0KIm;M`JXM|PdaC=vY+iYuX1f&p93T%dj1!G)@l*V;Jf5l%@1`!;?1_rT}I5nO!G@ki#nC!GwEJW^P!J+3YV!y|DFCu-GptLE_fho?Z)72mUzZYgUl8Aa#@L+HAyLm^HfpVEAkbWnbyVYZUH)WbgGs#n$qyqhOiv=%xI>Cn<2!j{1EhRaq`Q|wDb+VPZzVx6%oWi^R&!Dv&5f~;myNe78t?>yGoJ#DK*aoP$EGLcYM9t{g9a<z%Z{Jr%By5$$>JS(?%B3Rc(Q5Sh2-LK=^!yD(n@ZR0B86TrUHUdw~_N4tM8lu9*U91pBu^k%IyZD3AJBf~aK!GAhfE}VdJ?9vv;Gmxl1-PkVEB_lT4nB3RKU^2%RvKqzwk_?`LSb73w%P)T=t|Bhhk=Hf$W_p#VJ~Z5{I9_9%=EEO8&7J(c=bJ0Y#&3KBtSI><_<7|?wd^*f>@4$6%mL~f_QoiOQ1obtZ<Av+zsC-&wbzPVX>Cwtra4$1F)UNA|i>$Oyash$m~R>@b2=~gBk~`4s-q;II3cYj{FMaZ2y;G(&oK}S`*9TN!kvSc-}Nw_DC#?Vm^r<Q0OlP0vTb8vHgx~dPeC@sTbZ%yS_(Ne}I`(BQ}QGEF+2cScIVTRIs0AGzK&2>l_z9uc7q6Q5Z8Jj45Wqx@R^Rhl5VHljk=8XYoay_es=uK34{VC#g!=vpvPt5kIwwHi0y}$>rC!1fj0nwpu0sK^O@WSyi^(t1Z&eSo<YsIGSW&X&rl!E#PtFwIY!7-{D}XI}cmR*!feS<XPloex=fD4L1EB&+c`OfKdL*A-~XwI7idR#CZVuyGLK}jx598oIONeS4)%p#bFW?IQjmX#P46n{rN26^sUuoxk&>=$qEpAz9N@Zs2@<~R3EP8CxKxW*Kf=R!D$&2#X2^3CY;)!au!hfaTvXRkN;^p*Tc2KS-N-AH7hvfv9+SgLsZgAtTdu!0~g4RvcaDENqn#wY8!>Zw&DUADooTa`Nya>9|prZ%9^z(qMIW?hEx%ASPD7w9i@LV_lGgXges1;L=qHC(6iQBsTaSVIIe{^bv-3Zh1BQs9puKLJT&A>yRgCE=smz<K{?<Wg&u;1L{PP=*np=pUJ~EQpKlAQz0kEw0kT?2>hcY)ON`sEqr?Ve2^I^ncyYw)0Ep53HNeqE{GS2uiCiQ0u*A$-QMo5KXrQQxP?s1?l7l(da7^$Q3h-2X_Fz6G3Zymwa)lnUB~U1_`mv2!=G5mX!WkuUCTSOp3PyIOB#k>uu{(%x&aJ~eavWPYGg-QLQKr~XM~Jj?J@j<Jc|rM5XN_N7^yR%|P>UxW^Be)eQ$UXPx6I4rp$}kRz4cbeG``cldSYK+hnm!-(VO^7#GSV1*aBv`w1M&)tk4!>Mn=bnhR24=ET{d2Xjeh(Y}ARc<@6l48-&z+mEQZKXK>R<kH?^Y#JCH<->f6q8*IezMY*-0ZJzXWb8SsFhHQeFeSs?pjm^*3lBb54kb`>otNWBwoECx6-M{82xxwP%!*xizJDZ3&9$zPo3^zniDdp3rPsl!;|FJd$12%+>RI8&Jh)L8eTXmAh?y#nXr!Tdc(8H{fj1&Nm(@98klaaJttD$s=P)0gMDJ(a;ms9z^>m#2AKq&ahXWyMp&@P>dv1}!_L>Wp>T(dR}!T+NrO1<l0{$RSN0_QG`i0}>JnUv$lV2<BJ>ye%jIq2|d3%=X*NqksMCm@3H64}TWI)~jPa$v*n;AixuvXwI?E@_+MTE{%un+Qp8#x8_STGUtB0nqJML;&%(d2-#6CR|}xtEJSlP`b+p!9i}#(>-%!hxg$s=?En}qPgKFSV~;>cbLpR@bFN649uOJ*U>nQUS|`eMJ&whYwoh?rmJ@kBT1?<k_165kH<HT0$%i>`3>HZ-mD5X-k|hmf3a*Wt|BpD!k#`kzSUIR1ga!vdgSIlZn}gKop0VR(eNg8G-tnrJ#rcWRS}@d;>E5JgWew+NYnexy`!1x!860@4uf|^qzsoU$Ap5)!hMBFfH@mu{ecr*H~&E9^wjhR!Vh<|S&ZzWNPtcr(mzJCwLZOkawHAiQJkm#49DL3f(nt5+Lj5k%w+E^okW~y{zMv}Y=w5mY%}a0aw;Hi${hf(Pf7Pz6e6up$R_SF09#d@`y=DVWs7FK$8hyyqc?c*VB#c;AlA8hcQe1r?sY}sjz&N=U!eZLWWT&P<_f}+HWf1xG9&UEYg5c6l#oU}TZeuht$Xlc0kPKFCcg+knS+$8TB>N>Bis4B2&x*RbxI$Iv&IPh@nhu0sNHE*Y;d8%Naf=g!pT&RoKmW08ljrnxPKQeI41E9;+UzetRjSQire0u3%mhCcOqeviws4TppCR6WIgMfNn{8Fs2Y~~!hDIMksODZ`J?669;{M!VLWqsx;SdWn-5dua^$SF15ta_8@1ch9JPi|^WqZ@X#DrQZ-*^942LsWuoLY`ob<7H=sg|u3V1Aq!FPdKD{d!CtHxZ*58g#_s>9Rfqv*mWlUW-O3rQb%$gT_mDB-dYElgot5kM@v&%8p%dmYu%gwsQ_^9$T1&zBEYL70`JHSk8K`-e?{&;;1MFz0zed(`Nprjif$0v41LiG4M0h2sm;2s#%qd2m9CP_Ws$1#YglM<2dd1R-1cd96?KeQ~=BgIK<k3=^J^)*?MC=c}nZc`pYgb5XR!(@A)47P$_n*ZP2s5Yell+jJb1=B9H1PJl-|kX<)Oy3T%L@TmzqcBw;CDjklo>z;$&^)jBr{3wAk3g*(&(7F|pps}_20$o;_y`&LMUIhRZYAHYW)xL{b_vF#G^NCGH%G`fC_3`Y*0%aSAl`x|b7#mB<R%YVdPYV+lV|05qg{IoG5qRbq0^+(HL<_ywLmjzlHkv!+Q3L?tZRq6LK~QTdz2xs>>AlA!dq1}QWj)v@D=EZSSy?2GD6-;BzVoyUxhQ^PR{+^USTC4Wg?A|`f(;vHxP$0|fyg%>{AC325t7~c@k>o7up1E-^L)GlsXx~@qmR?0o?feif42hOrHLxgbW>EDm(;lzd&VLGC|IkN=L$wEQjJB6B#jDtGkTnKNSt8~QRa$kc_h)H6km`CK-Wt4rkkAeBKpPe-@K!lb?Sq8JsOlu^}co_!u;Whlm$QQO?u4Gxh)mV+#KmZ=mHDWW4{EH?$j%k=%3!@)^P(}{7uUuYjb20XJKH5(%7zmp*&Rsp<_IwwDBl994WZ)J=V5_#tZjmWem)dtRp+LnMq|2gjHuc8*W%8@@<R-qE!ZY{3S>ERc#cxG7#f=1;<(SktK2%16=)2Q!%gzIs?BYiPhCqSU#8X|B2<%N_e>n6jU3VW}m<{7KpXSE2b%DL|C!FmASmBy%xbK2cU0nu-Xbz^_M?5VBw2&G(a`CY;<Q(VB+?$j%H&b7<1(H`ySG*KB^4j!*&v?yPT(9M}UNrP_~^&8P>npfjBwVSbZLfN--FRx1)mV#sG`39^2x?1vIrel4>%_`twA0L^`lKL9-9KicJf5Kt%8I-iYOD>M(VT2iBcl^qC0irI=zCXp$o8<Z^z$%}U@_1t&djIgs4P0rET-xufCYioG^T$z~a^9`UrW?uA?ZoCRA~w&M^${IaHF($JOxxZ$?{^jP@^Ws032pYRy){c;flcSjfaQVxfSH{h^9paBZIsE%>|^7NpMLRV0_(!Qg#(jCA>tTd|r2ed5x4M@e{95&I!k0x1m+^bU2u|)9F;~zL5?LsHzkJnJF3N^!BYX!U08&rRhA~GI02-9ARR$5e!gF(4L*5Kkc)`GGH6TAkRRw!`6(W*484H^Js+w{t(>(SdeGJr1KDVlY#X27j>?}(|i!8D#Ho&(w0^g%5Td!<3WZfs2t7d-mk1-`iWfyv4fczFFRT64!kW89|w&I9h?bzmTgPSJ9*Ik-H<*kZ43xUH>v6y2_a(PbI&_?$c{#5!~95ILUAqy^$yb6>C1GV9za1XBuz4;kpA^@xshFoq_r4qd?*v6y9^jHkGn;-<+)R~kIl3|TFL&zcmi#X8q)9}xu!+EWBek`sdtSY;(k90rRokapoa3{#^%>~V)7<}FP+I}8;DU?gdsqs^X2({0PoPM+lG*1#T!aD5QPk0&u-MG=uQ$!snQ!=P)g1jxYb^kE0FolWrJ5$D-q+&I+%g9y(|Gs>kEhQbfHR2vTV%l~lN1`q^Y<u9~Qn3J#(g-~?&?}w=8Q+mYYTOl430m{HSO5LH9Tet5?P00L=_6Lh_(D$lAP-Qhfn#MpGz+9}Cma7qZ%Q#bH{q%euHNCrSqz4}Wq4^YwADte0^54|G?yKs{Q4)c2`;pW7^9V?nlGF=aAtjWY@|PH{bo)raIFXS6%!K!TH)+j6j|e0$v7ZRqs?a0R1_k-a^p!~z(oQ*v%7Dx#4@Y!>WV37Bh(Os4^AX9w9e9<FqW>l$p(y}H1Y6Z<)!*PLfSLa~07@mK9GHBe&a%3!Ps4wy9{j*l8_MRPc0c207>7biLE8+#J}J*lPbCbzIn6bn%#ZX0y|O868~YP}R^(ISQYtBS!+79rQ4aPedMp;jOcsHuQ6Q<XniyA&-LN9Rv-XDt!PJUgPt;GFONrX=38{ON$JDbnfMzN0b=d};>GE2$%AtSl@;TIw&OHvH$9ynDnTe<Tbqj_Y(>B1*|9LiT4vAvVm^vJbuI*%#NFQfmGmTzwdo)f@>{2r)5CP}m6J9&=Tm!EmDqu(CGb(XeV5+b%hWt{<0IHbftj{Q#hq^-u{%6?PiThZQ9Ds-__i7vdYUMWE6r!4_h61;f{y9Pd!JvRpN<^>x;s57Z5WF{IfY-ceS=79kV$CWH11M|~f3e&}Pd{Q?a;^6h_+in79!h&uWsE_WOmo5I79>8#V0wNA*P#OI%|a0glB8jh$Gq~UqWRLxpSdh1uQ(saw59vzgm@c6XZ|;EP8hCIaq@`&hOWEWC%ieZ(?>Nx%X9hAxzA6jCQt%^4j8ga(a)0W6vnrZ*x=ET@kZ?-Gh42HR=*O_2Zp->AcTmSP){D_y`?uQg=hqgMLwgcunVIr?cc>0534-|=B)q|S07UHvz!AlPLW>PNWD^HZ*Epibeqs(5MZqop?574e1;*^{isnZ0UbmPl3enCMUErfLb8w4*OdU+-R|fU#ZQeaU5!lP*4s>jE^S8KA4!x0e#{t$uh3Dz+U9(@>VGwQRj%GML6&Tf5f<n7&lGg=i>HC)(yFX$FULa7`HJeW_Q12$n<Ve)MZI)t2(WJ<J)G!$2loQqh5}8DDb>>2#{zwGHPZGwp;3Z=*(qXK!ru@8jFpaxVvU9hR_Ko0no)Dx0e|dVu>=v(q2xv5%>wSr&2&uNTc~XC{rdBRyrm1h!79)~DG;v-X*g?KMoZ>1BccWJ^;Izx5lX2J9I1L*8x|utMAvAM>$0D2BpU!dO4Aq<vE@-J29nrXxn*^AnMJN61r`ib_h)lGTBJ97h1Scu>qzrUN+wal!L8joyglQd&eDYeKIi}bZTYJ~G9Wqg>^0182LxfDplnOhz*4*vnghbhF{I@&!l3GMS9M1#-f5>^a177Zel_5}6o(bUQR)@UR1mRSu7pzyc#HY1`2la>AG>E5c(qtQXyguTH>PSZokmxvUQ;6U`KBRamjYF|)mIT<EDdaWhy+=;C=Kid$@OwKV>lH=34P%snWz^ot1%zVBz*|Q1gNtu=s0nz*%p!E=LmX3(P{uMY)~na>3D%?Ccw`T3woCTlyY-dEqQFPqd;Z*8@>!W^Pq%0iZOoW<wY+OfIgwF^DQZTXdV(4kI<2<|G|?U)@}iJ6Zejo1be%cOSQf&9`qFX<0N3bCGwRI#v(Od->IE*x4PSaI!A_{VZNFyV=gmRt46i+z7dP%4|O$Q14E}u#1<F=4w7Rtc60;-bz?pw3X>uoPjRE$%frJ3*huu!PTKG7<rs~@wOK-(g+C~fRrDZ~3)`{J&5m#zUd_fEUC2gg=s8|RA)pm3G%EoMBnLlnC%7Nyj6(dTHGe;~S`jeQLT?EPZd11OtAo<@exgPE17k-sAUtw@;D$F<7w6DeUAU+9vMG&OYYmSA5NybpDFvtGcK~7!yUmx~U5c=m$X2+hFkI4zUMwkM1WgH194pgqY}dq%V3~<ZZ3uQ|K9c-^%Jx8d-H81e;Y_8IJZUyQ9SdB5yu0MFoRd(BrC4NhH7#_X@%6z2G-Mz<)aq<aguqid;F(=wP?8fDB+xT>IDHepezK|B4a#tUqN!c<-<}|25ZKuaAMq1M*9({d?8m(!CPEd79c;$%5d8_0lAww>pY7Y)uzJ(xEhkzlNrk59B-v7azbz2WW9ydqBw`B-!NyMqQDCcPN+;Zb*>`Z1eY^YxdNu8>`>jyN;<_-E(C#Ob?Ni>_mX&HZ{_nsa$M_rU=~$k1v3xr=etN7buU{WSxPpnF{Iw27*)7o<jNNc(Ee`V8fW3UbVF77zyo16J1`dnz(S(vQXh?#luy;$}>|u^5kria23U04RcJdUhDX1jbM>5EVDg_p2q6Lb@CliYgN>*u*SNSK#KFRw9*;|a6pA+B_tIC{@&DP`XP_x!fM(uU35!`E=_N)w-B1_ey{ISoikbg49mIueunh|>+HDXWZav_s^<jGL^PooUj@vH0WV*_~7y}8r}+!LJY<^b^AV(#0beapaU_Unv;SwQjTR!Mu`F9~d3EQ3peol4$TA`8OswbFao8`W>3IXiICSo@x2!o8s`P&y}jp<=mbNETXrn0;CSvo{+hmQCF93V{8|)d~j5fj2YMBaj$yVDu9r-R>$j6lPrDGU<1NeP1k%|5xdB)|o)hy5>5K$XRJCMTkwr7!!h2aWRxLHBoJPW^HMwC^H$u^t7d<9JR*))X*&@^OPV3;JTZV)qWOg@e4Hl(9X)tEY02MzEbFFrAd!zl0RY-125~ndgRd=rJ}g*Rszp~0$C!!*;CS_LC!G=^uThs<Z)i4@+l+2NVMTHqdb>9F-z970i}@XzP|F(Clx6H*J^a_VV)E^qwX56SLDtd0`ZUI30VeQWm;CGDkr4k8^M=Qx1~Z56)D^M?Far?B}-?W?&tZF`ne?+stHR+vEte|DoPx%;9Nu&0`bIUmJXs>RZ^h^>1L+PfdHs-ob#F_Hy?hFHfq9u4x6wJ-prt814cM!HyT~6z;Diq-PCT(Cx;1r^CtC-h4GNKS><F+S@R|-6Km8QARy_|6Xp-}MV(nG1;`hm#SfF+8k(LD^_?bbZU^A_P}8oXwT9%cFD_o_+agt8o^1&<6j5p01&0n{%`yO4tW^W7t!cVQ-C^F?hi4+IqdGS$VoQS-x45=Qi|Tt-mpV28C2bMbV6MvUhb8;d$c&nlu5<(`Z`SI9iUvU;rx$ZaW2Y?F+-tH(VARvDhLT3YGO)JyRRP@i0CppIHXxJI0RWu+2trnLSKysz=Dxw-mP8;zqVf`eJSRBPF{J<i37Er8Hraa<dEYK6pu}GQNN^Bn0BQhf02;@&^%RrxB68>K@3bOiSd=%VK9tQEp^X<kCifM?M^=pVfQnD04l2b_=kGe*r*Y$1dJ7Zgni5<_dh#NlGR;#>`<be1J%RHRSra=#e$-7DpYfz~dz7(jw}>lE$V3absMCH|1uw4*dqxB~1b-Gw&$gntI+(Yj=dpGxuButhVbmfyCjVdH$7*)Hp65zvxbTD?9M4IEefv(@iPB>w3PIF7<Fe)1kiVu9OohhkJ|;#ktk`o(7y>rSE6dQ{XvEe;8{eK<tK573NahU9b=Nwbj(~10r4&=HzA;8+vD>ZQPRCYziBNo;+vV~L*K-;v*2&RZ?rjnnFgS<+_ym;Vrwu?K5(4Pc2p@u+y`&XAu1><pEJ0Z*w5A?R#c>r)7%jRZfm|iip4eVZDr1&Y;(~<%m&bK#DUiih?g1kF?zVkWZS?Tbt7Y6bjEQ00Zl_@+nwYgOW<ch)0$IuSYFocNvZ`&AaMn&-X^0^Ow|I?vH3Dk)!g75nDCiynZ9Mi?WBD{mweu&wt+k5~+4QDxHI7AT)*yqoi~Ojxn_e}70%HIG3=9Z`#1hhMHkSd!nBE7}U<+1D(?o{25feh#7zB<03;+NCB%lDCt60G*2dm?Xm?ZJmlL$ylWa&HC@@5L72)SYv5aiT2bt5QanxK&Z$ZPo*ri}pCgGkFBgtYjo`BTvCFepX%@G8w{X@YWYAFdrFp2k4(7UQ3`R6ug9Se7Ghj`4!3iKg0bw)a#ABnwq36(tL$0v>W~6t4KHY5>`&N#e^_#LDvtIN6RpJB1;F&c6w^3d|!q_4&b@*TJ;+lKVF|F^+|Tj0MmO&Q=*GC@0m;eVwJ)CwZtBG*Juwl65~bjRZ`XqI6guoh)&_EFktjTWCA9bT|8;CP|~XHlHn3Qpu;UEsMo!;|gTd+kdG)1T5e1x*1z2`kCC*<AxAn|C43ES@9ibhGP-k4{JclBjQ8BUH(?fg47XM%yK(9^<*(GXl2rp(%N+-Bl~zeAvUqApBcLGJk_*hX4gP_EF)%N{r9@#jh75m9IV}uIw75J4Y4g<q}vFgw;HJbF1o$7o;mmdPCpB*Sw0j~QML(Z1_ilS4b*nhPL-8QJV=|r2<OUf!2g%6j4>i>N@ksE?MW_20yV}wh$elWOuc`9=^G5gpo#lKgf+6&jAZXeGmnI|B=^$D!Gb@zv4=ma40k;$Cr1UVkc9Ve;*^nqlvykY6l^w6NI1vQxNAv*X5pO$1D6litb1W2A`FunIDvgAp2wx-Uu1c+QD?{hv<hnUogW&y2vaDSVFitg!Gg%aMt<}a0?P{~em;y`0=ag|6)kNg+<X`&)JAQz3Gx$3wYoZNF1yDT>z8Yy;$R4#q$dJ&$z49qFxzvMyct>bA;6Lm=l|}!cLr9Fsv&sqo-p!W=QQKPg_}A2F(Uh-7A#mU!`u?*NHshsTBEuFR{V7BvT797NuGn6U+o!Y7giNw^YP1KVrvjx^SH38XPQ>}cuSxJhc-3t4vcD|h{h9o(+KPxoS9oP&^A9Rqg7k{s(*EHwjqvalUpaN$=a#3$$7lYtLZIGfDR;kx$Cb-JL3h_0f&q6qd5_Iv`pol!<2HfD&Oxp7xQlE>5#QBv71z(Fa7$U%CIGHd(EPlhp+YtxkO?K-TNbqVHIua-2_Z9{8rG)SQGp2^PfbF0V*4b5?XUqUFb)&lHKvE55Rq*?LNTsxv}e*>%7O;3Z&N4?58^L(Ly*vglLSP=991*W;XI5T>{$L!0c*FT~71+nn91`zViP(zjeJ;N)wqFC`5_K9b~z<B}E*0Gdb7<xT_r(r$MqPS5$4Dos>KGvkNJ~7S>Y&#78-^;23IuIdrs40QF6M0~q=oFKuQ@T<B&4khs9<XcFnGZ{4>6q~CX&GD|eH<><?6)RZ+#t}3e)=osMYERgtah$NJ}+aGuY#fEtg)YB<(tg>?aHTlRr?XgGvJ?|V#i3!M)TmhL%A#U7m45*bTOKdn>rmz3GtVuig7*q!hz%zCin_G|28h3HCs(`?{A-wQ6<77*yPJ71qu|*F)0C1+gBq+^=!=#bJK=Sxe1-lNt%iadG9KtXk2^Mo1&H^STMXIre%8K^E7?>Z3=NM{>mo1`LX?dUUNJG7H{1E1h?~vz`GZu4{K(1?)KrOlfDQhluaE8+)G1@XhuH237el5S6X_0-GaA8qNcVY-i7^$VyK%}BkQ?;^ax0UDpMd-Qdray?4p?YF8ZUZRhf@d`a0r2Fy1kZHh>tIfR;oAkghb;D#4@{0ZWe|oErhz7}M7Sf$3O|QLwQ(%BI|&=9oNQwM>Zp?b$G3W!G084H@lo1tH8iMef>o<IeByVsoFjNh0|x-61|2Wv>$gDi=1~A)`=jTsWBf$*sdcX)gVuXf7((yBwcJJw+)eU;QvaZ7=7@h*=SLbo;G0(G?o$1uzF2OR_GMTTu>m6+OFaWHRmD)orT8b3@Cow$xBv(1wAQriiM%mZu6lSMAytc}I>?oFAALB^aTj&sUb`E$S*@oT_KuU(wq!A><jfP4OHKR5p1K!3S%X0#-yh40J$DFx$~u0T&XA*&x_{KLGroSKZ2*+?y?Ni$R36aNZ4-5Eo}~E<Y~(IAS;fEFkkJ$dA}3q(HjxV(q}2k1G2UqV|GE}SlPIG*2g|}*T-^=^-9p*dr&_WHqxKjKqXc|03KLZ%6aNk0V=lt4Ru@gual%%QB{s!tK@}h*6f~OJOy>MCHiu!0Rz6uDvXEwc01kSVx6Xm*usSNZvRScTF1=S8!VdFAV%r2mc{uSP^GP9%7G#92YUO=p);lUjPA@}`#yy_cddu4UQ$=?4F8x<te`6M$omVMv<<ct9K(2{hgsPqV;ya9L4Fdl-1x%$=7-lMp7&X~!1nEW=Mr~aJW+xr93#y*ZtUz-2_Kg=enNeG_C%0En38j>fb^Yd{tTC6226;6E43(Rgsau{$!nBwOz%(m7$!ODd<^J8GkcC#0qhQ&f&KTLNq8P5ZUIz_nBg3>8>KpnAzyOg}7H<etcjX=wy{7+{Bs(<rPDw|lY2GBaNa)c#HV4P43346lHU(0?v1ZyaX*dPG37?$#g?#oR+sn`Gu7$Zkl+AJZKd&EtWSQI6OIWWEwSOLN@>^BMZfYft5FzwbY0@iA{|2C(T(Rq64Jc+W_BTJ{_SX@iDO}r4zE=$AnQMU<q9l{db;YZC-OLdX^89=fRz<x|XZJWvg(wtGo<m7l6+{oI=p&mT<*-JJ4A4ha@tyNL;GVQDjLRP@kJb>I!7hot<tO~_X6c34q{OWJg$KJMT+=9^{?9L{st}f^Hh;^(n~Z`ybvpY!#ZjiJq1cp?CQRlNuzXEuu?1oyaV_DH@eVMlaDQ82l>$u8;A|R`e4tF2nT7y~k1(E9+HY=o-pQ388ad&S7^gXL!t@J;&67e*3$Q+TfdC%*we$<+WQ;d^<CU_#p$Zu<IG@33V|SW{mub<)j+3dL4C6|=f8}XqpQ8aL<$EK76&Ak;&m}6=*Gi`9Msf2@@dJul5tc4r!_Pg|i!foksQd;S@gx;K8Bfaro+57SM~@45Ob3@2WUZq&{I&<et0EI4sf+{4aG#%dIkV~dO=~+M9*tJiLP=b^tadRlsyBD{zS6BS%i3(AZ!U&)vLvv<z!GX*)mz?mg?)6iT$4BN7I47oN&keC6VnR?LJ9U8fJjoTANB6>Wa94&QIE$aH~x@@Q%_z3E7<ym3nC0yRBzN2kkgIPk0~38$T?3(n6%qzh$7L6({uYu(D@6#<6O%HFCg|lCCR$-p&(}CS2Y?%?N*<Ntk+a^Mk`UN;ypd)AoaPu<{(1A%IFmd@{=(;=!b$s4icP2qT`#RumrJ*<&pr<thl_JOmhm<U$IDsjuPW1{FZUVr{<Re0IT<3=mz)T7~gM$>H}O9YQf4+c{Ml)86a937}y`D5!(%Y+3T?SB7pGdEfsC#hQuPwxdgp$D^XTDMb^pHCfb%*<m{E$lq=M}GQj}~qCDOxbBbnCn~oiPbePNuz$zUn;D*HQdFQcO{_6R-8)EUP&NLCnB#w6ZLZcShTg^!oq_~AEweSzY%JDRiOzH^gzxwEFhT<*D&1>T_2ey8K|IqXJ$(NHE9+S#^<;eCj0Xm60coih(-@f%81^G+FkGl3%ts}EM$~!Y?lZIe7?NnWT$uWU&E}~Qf)cE@W-^Yh0T+W=O$ia~i+KO@>?C0~upJ|XKl#_w@XbO@}UXqHw)8e5x==-q349g)ip6#E+I+UJnE(6@Kqwa2cT2Pyc(4-INt%5>`h>c9VXojApaEyiXIM^`BCcAG*6M2n!S-k@wr^tCO^Uj5ryM~u|B}RGc!<f1vnF{`9*;>R$7iOPm-;Fdopiwr0$ySga=<u4l!xqUe{8j@iiOwP@TyWI_VY<Do%S5QOL8oL^dXr4V=L%OLa40dQK1#{65&%bKnE8tzqf|96lR%}t%*>#w`XzEuv|&!wtR(p^7C<i-n%xT-1jeQVvK4><6h)9;8PO~Px@dbH#_spux8MeN3_4Wb$boiurke4Z_Cd6jk9?4-fa^PW)e&<Lj^^F@vJOTu=k*F|kJ;2L{Oncu`q7u6t&6vo+pl4HPUuvG@Rm4V)6BVhs%D|J|C024PJY5I`cf8<y#>d1Fa?FCfidY6v6&jtW%RV)aBV>Hi;b_2$k_)2ueRGU2|xfzETaYbNQZ8Z+o^D1z&9>@3`E7ZztR3$&l=K)1$jaWTt4}|l9#fO!m9<1^yZLb%+63j*!{%>g~cS(wuEE(E*3A;0F4P`)io!P0ZbHht}K&Vv4%w|RO&Aia62#ua$_5`Am(|~;sBv(H27#_zS}Hd%Q|qn+(c+}-QNU)#krag;xgTycT<ciKPFhrAed02i~N)#vsoP1FWTucZsIAdj`O*15(WhCKshx$Y$)UP$TbmHcjSOUKAAEKlEP^Zwk(ckSsbIx@MQgzRy<UR%~9jh?P46o9bu-}`1B$Dn4%mvkrdP>5aTKW=nGfO&3l_^*O2QANr*vkQZ`+RysHtkb-a%MsRZby>>Tg@#P*Z+3@!BwDb4F+9KLNPk;YJ24;BW_d(#cE>P9T7Nyl%U9EG*a_&R1i60U0l#$Z;!g*)=4T2YT87=k6#=RpVeo%j^!cwjm>JJJipUp$?jTkQl$Lt>_pbNjWI8w;e(If)+ToGr}&B-k?Ce!Rr_P{O$jlb9lp1RBp)HI&)w?Yl_)LEN>pSkSpO*?3{EvJ<!{8N}FZhPS3m(E>S#P0SWDC`64yrxOr*?rzCbzM%?UKWFVri*TAh#-wtUg|!j0XxDX6fEruGm^h^6t`o>m&ec6}BAm>;FhIHU10GBCd#Yicmo9ek#k}Y2*6`{)Tb2@K*%wODkyK9(ut`9O=+zSmIk>ddN)#ax8*!Pb@h)JZ7-8QK@v`BpsORg_L}>rEp+PQJreXY4@Ma#&c$j2k!Ri<STm2cE?AYAzIfl(Tt0KJFtUarL5}NsUifL@}blw4T^H~lH%q59~A24^F;4VHQ10u_EK`8GE8e84X69i?AlLXd`1wa-yxeGk};kC?RP-QsviK))$^@G)mXZpP$SQcZ$lm^71(>F$%ypkgDDD+M5bVcHRRKOS2>9F8nPT#NWpg}T3!v5mU?9jM1ZesRz$m$aBq?|a6QG&;wjg;ALAQ(-*%j$%f!%y9kvJl2-Bh6u;1yKQYZ-aBW8AAs3Lnw8m4+;~UCT*1t%zBY7gs~d?<I0UK#tLzS5a~R3L){MByYJ{5@n0)<1q2-7$VTrGV5gWFodoQ1ynrVZut-Wt5bS(o*p`ik8O_t{k53$U<R9$&K%(HHFs_gwyO0I>C4l^mQ?1@jL*A$UD}PvQ&oN@L=Hd&bWko*pE%2=Z@<G?Eiup77Nki(Hrj+OTBuk~3M3%{2W)GOU&w3xFs2QD?u<PuyGZJj4IdlS`W9&x$w5OF}tssC=h(+^*uxN<i5XR^rxm!xxvBsQs7?1iIWUfL5ye^@q2NytK7MN>r%hP^h<CG+>1V7;Uqz1~1<jN3@XzK#@ku+NS-!?Wbupkg+hjNt%n7QtWw5Tb&tXxROpYjB$It^}A#t{TyS1)OvRf-C)FT!o2M_$>Xv`@j?pLW%aXtij`Nof6@21_Aq{#3Hs1E~TPeZ~<EN!4|7NjDphh@&!=>URv5J4AB*24Dr!m?glM^jLV|#h-YXO+xW33hRqM?rC8tri#mKdYn^{@Z?S-dqfe{gu}}g)neh6kxuXmBaZ;=0e2O{{V?fBlI$tfYG6SO5ma51l5=f4T}(U4>gl@9?tA?w!g+K&K=K$hLim3>``9P+Sl`shTR{~Hua|RgX3Yb+j?mYxR`RYxq)ZD)4TdwEotmIp(kEKC6kq!@@d#{|ZKHOCiMu<g5mvk#H*xBoS^`*-0gWNCQ*m2eQf0hbnRbLZtzj@TC_b`4<5jxU9hy|?<vw=X$g9Y!%$`z%UpR4(8>vxZU=Tn!a#GT_w=WIjOI5wSEj6n|G>LZV_HYw&&8vU#Q2mI>M%hg9S+kr70{GP}4o_FC)UPLy-Sn)Ux*t!1JBx03ghFtOEw5xx)2G@44}Q`tY};O%ulcSicw*v~8aB+5!8~v}N-N<8_f3d%Hmn^KL-#B`fb-!=n*ZyJ4A?lNbw=5ph74+%v^O=U3N!Dv`m?m>NXaRB7laQ?mi^(S;d0HbiC#xX7!=n@FXn2I{r2Aa6dEb#FNAKezSjfN6+RY&{lf71uIVW;!J>_Kj!RNQgGV}xP{HXV0bVyFuFqh4{K(0&(Oui!dOJ2m(<|-sP^#HxR8rX1xr~(euX%YV!oS>%y11bBIo9`IzmIiWno{q2Cv5r$te<#bT}i(eIb0`ybCReXqbrt^E8|5Ca?*<_=BHDt;sl-mQNk_I;8+tiFe`cet+zM;Rola8h}4LpXHN8j4p?E=f{$lHSz>x)9Em4L%R^7$lnpe1J=WgS0p&T&f~q5D!z>g4tE2Lg_G%{?R}X5)?abW-2QBejtO;Fp@*-s^-Gzsz&kT{lFN9DGWXhDeJBaV7he<LD_ux&&p1OC}sEdrw5Bdq$MbSmG!L7h^fPjPip*=j&dNvZjb!@Aj?gHL4_%$R+f<`;I&lhFKtmnl+TGON<r_EF7e63)0hoXY`$mgL3Vb5FW$~x-4tD(`me<?J4|F*fxJjuA)2V-vKzu+1i;}27bf7sa;OtnF!^fJe}a(8hY6e#%dN7_<jh3ZeJeGER~@O#Mj)$S4a62scGes(5iScG0Jf@4CzEyH8^m-h@L7eg6SbTU=++p7sTjJ3$*CpCtTMN7%?jJ)b+PCgvHEhvdiV+m(!XJeBj@Ovf)obU^O=p;;%w`u(2nn(u@<sh(~;H+hRm=*O6GBMprkNz!P$0gvLDn__0Dl3t7bbD`Ut%TemV;43(CzI>GGX$`TA?S}mEfa)q#6n4LOzh5FJEB}X&b3xjP9l-kDLGYOSCAGD)kdMiBhJ`?R@&PG(vh+)B$x;>mr~G^Q`=>ACAFPBf)%T4nodk9^l`O#N|(qSu{VT)G1QNHj`a=5G3wN!8)~FGQ9V-#3g$CL#mIAmF+)iURMMn`kLjoZ<k(h$0HT%1F0O1JL@DgVPN>CoaryuSzBQZH8Z@zLK4B@keNx4?L8&${Y0nWnSA&#ltVs(ZMlechJa@}*F0fzkTVNqK)KAhm1lA=RwCuP^8g_?D*=!&w(mvN|_lSk90i&@+j2ve?(n<$%<4_9r_h!U4d3_I$rwo_mkuAU(0M;Pcb@ZC0U_jJ0OT$v;0X24r;5QZln6)MEc0okQR_a@{Ie%Xz<en#7!eKPg%xI`=08(*nc!o?3rN?8a1&RltZnz`j3`y(#H!8HP4CT@1NzoFLV7_6L#kw2?I+WY1frzwM5EUbTK<Ik`;uSIg?-=35h@EX^-i<QY&Tn$X9->{?kOl274kA(Al}t3i$K*e9hma+zym*-;=jTZa5g3NZjObg406DP^(f(gbc9qUJ2ip1=OMKy&0A9d(mp2RE;rDqBqzQ2DAgH2EZ)z%>ewXsHCu3Y_*^cu(QTI=>iNbQD##_#{&wmZ{nhqH6YGC%}qg-^PPSxqRfJPo8Tozzoioi@4*s5rC8CQf{_v0P&<m@qZ$u~zL2!q*hl-(OB0f{*2x9(CS8-eOeYP+Yr8s$tpaz73=6wh<2Yrs$T-aZ|9<YEw9J0*AVPCi$sxXC7hgcd|l425($q;RN>$i~BNY@86M_~LZ7N=fT_F+OG+Q$TZ5ldHg;l%`hHmvI*-YW_DqZ8W;5?GTFxOGlSVAz(nbzsAWr3&-@6i0p`?NP&~~QcqM={~J}PzhOCU^vu{1)zmDvmT4fPJX`*+957P=NJ=pG@CB1v5_5oQOpzmVy|$>}|M^NKEcplgr4IlFbzBu9_A*JsG%b0E2Qx0uCP%CK|1ASo%KQeV50`oghGqsCo{6zAp8>PuoqTvfvy-bz$L8+~M#CET^476ULmQh<*;pcecG&K}9N1FR!j|hB|167<WY(EQ1rTOR9mdLNugb>-E*Nmbmh*Q@7>^>-i9)bHp}Yi_s8c$=3EO$*DD_khKrD#Z6h=*Lxn8Scb1&rA)ZTIKH)H0SN78Tl`DE)#EgnVZr(;wB*^rLeSz$F7^V89?O1S+s9;R8!+}DQ2%-cCLUAoE)P)b-{!A`L5JOAZ9KX|WEY|_Qhj7%`|k%-4Fx8y$VtWysy+i{ZEQ-q%Eg#9gOVpPf8Cw#<o(28YY`H3y+=k)h~e~%X=Y6>%y@L*Vk#lju6k#l5}x_mmS(Y(aJ0-$|ecy$F{3p@EXD%Q+0Il>Hv`iPNlms``v)@E|oY>$D$*kOv*v=DE%I2(u(wi7$L;X(3Ub~GGzS9cqplK)<Lhp=5dXDr58)kc|V8919f$*4?`4Zg*Ycev9K$75Qfmu@XUr@qFKIYEevO;HgSf2-8VRSW?NzMd5k@(OyI6yC;pl(5%0CZ>2E!Lq{9mWM*z5&n~qm<~(K(1?5Tq<m66;&6?l0<kjPd~QT;%l|8&&U(y}H85zf^9=#^<w(VGrL7(wvy5MFt{KpXxn7fFdeu{`)fKk)<b!`I@1>77-FFPeU3@omW7guDhfa3QYc<os{yyg~(SjgELd{X$)S*G%#YY0EbOOzP3CUCGBpd#u5puSjg;EH6F7)P(E-k|7?fO-hrhY9QJG?c}s=zJSovRTNZMk5Mwj4(q8HwKF_=2Hr1E9IQ1gMeANTq&%(7#BClm5Ym_gw*25Q>&Iw2MMmpxqL<2u@|vA6%m_)U>>d2J_4SLd=6T`#NSEG2CKsTgH&MzF_dRLJTQv_uFf%mZnTymJq9OGSeNE5KwhS6s+0(02bz?G1`p80GW9f5ZOHJXhsj1A2d!hPzwZp4N7zg&3uMvRA@4aznBs*m7dMRCN>Er&g%O`t~Zxf$r$ALI*w%A8wkE^oOK;Ku2KR^DN{St{~pN)N(j=inbc$F#6I61xAN4hA~uVy*RzTWiYlk?JN(K?l_F;;2Vi5oeysdw&53nwZRDg2FFr*Pq2>2i2i$By$`-5$_!WikRwKMd7vaDK?LMYD?BE%@g$u0d0l`>XK~!%A3|X)rAhxb-0rJXJIrn_qVQe?>>@o~mdO*hxS|JCdsnvm)2<*v%xESw1n`qE!s%`05KIOTw0%|w$W=|1nQ-yR$ufvS=1|Fk=;rgu4!5CGqZ;8wXCua(Xja9~ez<hGf7|u}2Y%vPc_r+RYIlK9u;Gr96Zgn0#QnM4Gl!(A^mHipb5+zxxxR4(&NE+_IzTZT)V6bX)^=~=+m@mSY0O>`_VhLs;K-QCFUp)n6)XpkM$sjU*&>XODscfq_vQb|kNKbsMYk$)rW4)w3J{Oo|y)!uTy?*R!AbJKZ<+2iz+SZ!z%?8{5xF4?($$K!v$v|?A|E&T6SfeDt7(S)gTC?LhC8X8@G=czTVsjSUL=QW+m-*%LG}ar!7#P`D?S{-QdIc1THBeJWG$x^5&Izk}28`{qx5$<3zQ@d()HhfX+UB8&_|`|bY?AsxSj;yB6C+Q?%N8SCMkO0CC4uE{OtNkOpD~ik*5C({RZtLfh)E`Ky@^nbz6TpDx3N9l7_LeSHdI~{c;X4>4%i!v*b7O~uY64-C$J|mG64o}1g-Uf0ft6kcsun0ga-lUE|f74b#)QK03ACw6$u|LhJj9t(HoKi?hUbTainjr^kHv}tw|}R<o8GJk<G5E1_S^ChyaQJg#ag*##l|0Riz&+U1<iWAdvwMT)N3>trx4?iS}me4Lv!x*kKNh4tQow_nU1TYa^mQT;M%s2uiwiY(WqS)@`P7*RqYo*83uZRa&WvwmJ5Sv6}tZpiJ9nZ<>s2*+zghdt2P9v|O5!(T!HB;cOFfYrV8?O0WeHsWS7fcgAK;shz3mY$aKqI$Iq0IEu#7b*J?k*M|xByWy=?cieudXShz#-$*Oe^+q`bCULdImjh4w?=HP}<a?OBoGbDL21UA5)Ev751A)8-_3VTyuJ>qMY&Xr~LfQ#Q6NjiFP4Dq#&!Iw8LO599FvtyYUG%)Q*@te3Bj9;}fR9IH<qi*rfm3{K?vt#v1#jC(O`p3cQG%$+Ip<;d^aryeqTMII!(nt*f4+xFWPPwIRC!v4;W+2$G3f<<k6>4S<%wY*7(Uop%J1)d^7Oopo0tQB<IZcZX=(JXt~8cL0#ij_tS)kftg0rFNFv69l}0bYPvgIz)3Qe0{~9KoPquc}VJi7;Z#gN})9XT+YWZ{a1f%IrDbd%^p7+*2)nSDA<2b`+s5+E4)OUA7bSLi$+UuMZ#v>4<KX6%26VNLC*&+x)B2~TN>7MO$<L=gHfPaxhBzu1|>2p@-8O0Gj7J5iIBTHc3uRis)^&?8V>i&OP_;z~&)2qZ;(C=BF8)FX>mG)fA>tpNnq2m0yssfAssKi=VZv=BN02mw~k4Yr*h(w~sIE;vX<iLlJN{~cNVrJ+xMO7TfU<Ltc6c~_!0U&HZ02JS=9)=7yZ3xH&fa)F#q_^s^z8dhfxruc#V~C-dudIa5`MzCuw1qQNNf^4da2&L(DArN0xq@DzuF6!=InMRs>sKy)=q>3ATZmXL<cTP@?m_<9miB@YkYX*9n`rDTjg&ewI<2jX+w4Ab+2sP?lP)TqD^oN+XB}wJI>7PIv?Bt|?1TO-VcnUi$~ttS9XEMfcz57xl(ns@FxXP{bR=^T0Qm$IT~gv$ZFw9XGKg0#aaOy@&yX1e+k{>;V!K?9U3x3*LK-D;(L{u*F_^-Pa(k0R_y?O^Ib3!Ii~IbWZoUMIL~yVSVfarV0IC;@_kuMXw})bz!(lPz6i_v7w~z_?X$LFJ@Li%)&_7@vv%p@MLAi(kZ28Cd6^#17#PZTxrn*En2t%*!x2%+}<xAvA6DL8B@$)(`;HX-{N$CI$7KceaOVY4q>Y{VjB11sa_=pYB+&7*?$9gCZ(D)K~7ws0F2oNpMNOnLhVhCy29HshEGR<2~&k$<-R)iV3MctY!#!>UnvW!o?fc7+_*hvHPjpxnkKfhOKrty1ImW#~$g6J_VfAl2}0anpXrvE|AP0+y($0geS*8fTQGTAl8&qx^TV6bfJ&0)||IQzwt0&2xusYNOp58qjQE<A^V2zCshh{*^(Z{#UgHZSN){oEfe!69j6ucParv;D1yvC{9*gzf)wnZlSE;hkwQ`gyj<n(SJUd4J_$5sY7;D-U8t(lJ}n7ulf$3$ikmNJ`>PSRt&~o+vk5CzOyP&-AWCuu>4zx~tt&A=FWLw?naE+84s_DUsXBWZ>>rNltJ(^1Us!<MP}InZS)w+y+$Ktv7drs7QP;<tif)r5~ozi~w+S!gh8C1kIOMk-ZE9O>=|eWSIQ#30(ds!$EnBB?z?;f4<!6G0B>hikGG3T%8Tp!YniBwqgaM`Ig~A%63sTPK#Ln)~C3y+SVh5{|Z5f&Bk|{KS=qg&vG_OB7s`MerSyMH9h89Y{#%IE-7K85i}H4@^<yqZ~$Hi1)}&sPYixwsuJCHNiB8n8;Ll5E^iIPn=`Q8bqq_u-#V9uO6=|lt^kO$&*HgI;q|34Qfr~$8)X-Z3|Gce((;Q^mM@58Z%Qq9Oi4`~V>=WB3y;3X3vG+X*1?hOD5uahcG99@-gHH=l35LD!k(><dmkFLsz}*TdEv^~Y5>RYiUTmT-eg)mL68ETIs#W%&$SVVv5e=zP@LOfc%tJYhJ(zH4JSAMsv3qEkN|0MA|PHSn(+LOJl}4yw98x58hJfP0Deo$rS0mXxKr(>DMA3knUn>h+DoUrhxXNk*z0QiFUPE<QeeD3&&<uKVZxB&-XVeUCWj@Vgo<*F2#AHUQ*-&L?<ZQ|Uia+9aF*<-RjQHH?j*wa4^+EXN6vN?KH9Z0)iIF)c>k#mvaIDkN0lq$XC{K-1*>$xkebCh;R<4C&e0v$(@2(SOk!ZEH|EZM{=m*MtkZJV-qDMQPB4y7zre9ImTH8N=~2nJE!rt6gpr>knIEH(!1twBo85Y(=7I=r6@iHl^Q8FMPI9}oMgWCDlSJq<XAxR|d-gN~KD&yL6@w~)br%)HbY%^2wYbY22Vo;08aW(L&=y77Zusi#+Ra#Gr39?NJ*wM1{Xf=p@_7l^*IZq@DI4<4?5r#Yuc~tmLC&qxXAh7_R95kOFK?NVb3q9YDJqQ-dFQ@3GnPC#K*~!YlNO<(8euTleD;)Cpa}$t>^tbdZ5#OF&~Vn(#2h8%5{%OT0fHtPkPoo_VIAix@)@%s@hU(nh?dE{w)CTfR`*APE3E}ZP196<klqX!*Pl)uEi@=4qQlkU7&|Xj;TlmLl!IF!zULe|?<*mcKxb$S5T=Och1mTzAKWlOf&vYC(MGK4K3Bf%g`Yas<jZqD3l-0fRSm^9Gf=cMFU$+*I-}<e?THQqIWy=xvCJcBs;T4j=V=lcL&GtrV}e%NWcC%mu`iYUfSd<4<9xCYxX40`Y*Fk|+t-6z_=2={dm@~I<%41;%#2pll4gmtbp$f#Y4#~d?+y2TnrVA3rcNLxvfP5oGT8)<F#Vr)fKFrt!Q!Pa3^Da_nZmYQ%F9Wungq&$p8qj{<JFDCj>)S=>A=#+%6IbOD;AEIRgwBi<!zy(W@NbrGl%0sA%WSA34Rv0y+05Uc_Dcam%kod?(fik^bqf%R(gf|nS-5;uiiW+vU<pYdP1-zsU)&Bo+68EMg4b;Xu5?D0vpztxk9HfFd^=OgnoFJ)XqxaU-><tJ#%1@CkBD%glNrJBU_pA7(4}PzXWt2vi9>qk{3{EU}*GH&~ju9<P6Fqh_6OjN<9=Kw|@U!eigf#HNx8(b$ByJf!sVdE#O0)V8CMud`|UR(V`hnMqsJ{7Y&w+){X@5_>^RI5t9!9%^iBB^#FrMP;Ppvm{Rfn%4NNn=bL65*DnZ7-_y!25o}T9W7PGf?A<WD@nUlCa$+Mf;ToAZAw(kAA!$OKdaCESRwKGqhw!o*aP#;Es|P`)iTHS}EXdZC!jvn1v%e-cVA8~!ju@!EUSnWS)c_QtiwHhXBx*-v--T?c_}l~iT3uz!y5fdc@jZuZHpi}q)qWc9YG>PG%kao3nCYSgrpEJZTvZ*!KPk-J^&At~ez0N(aTIZYiF)`(v0+^vOn5LiX2}>M$g#W#!3e-ZVULuMi+Skn7$B-U_^WOCEDZ{F!%)HVFoONawMUVIv{M9%>VHr#vmpmj5%WN%w><e{o*L{cEuHkKOmquQ`d0l5W|rWR%fGnKY=#~C8zj6Yb<~*WzNrdV`|X?yH5e1pbA^AKd;3#Eo~@)H%>VS~S4^UT4P5;XAv4TzE0?f6{1EtSA`HEvxuy$X7ch&bj!P(|x)Dz!K_Ng#>8}Y*A|g<;X%}~#MXfQ+<4UXx1kM_vG5r-`(6^QM`)k$4&g@W(yL&H4&HHTppWP~_j5pTxC4>c(jG>I?W9_JK--!h<kP-uOQBvO9VH=n@XUh8CGtNU$A7vmIZVZ2|{+uNK7@~}lk*Mh}=(x&4B{vmB+|dKg(M_BJA;Z3@iIS=H1fU9QlxJ#(T<Q>ONFNh(;LA_k)+<p9Ick91c3Z>gcR%<bo{umdFRc5_*Ltf};t+xJ7jSXn=;x%ce6X4zC`FJan#6o%+=gF7p4U#+)Bc(pTtNW9p&8&^lc>JPBl9Cqm)n*gG+1kmN~_30@|?syfo3@MJ4eKVi8S^z@q%y$>rYdjqC7LDWg0sd;D;wE874L3mbBGE6J>*}LCno~?594CtS0`Ui^quVnA?B=m5n)_Y~7Sv7#oOE3Y-wn+zgDu*ERlb|J0|R<`)oKT0$u@a#KhuzX+k{CwwPXf*a$O1ogkR{7w96{91F5LabcQFkCQb@6C7|J`BF80dAk}T-KXx5a%#sq1~%!iMI1rzz+UO%8DswaEaigcFr$dP^6}~lA)eviwT$I@o17#qG)+I>p~%@0byZD@d=h#O548TCm5f1Xcu&mz_i&i81nc%jn3l&a`PM8Dg`rSbZwxrP9+;%KAc*%OI_={fqVqEEbf&DSrsm=_VUIW^kr})WEt;pC4owxlDq{&J^8Lvo>(!#yxg$$M$63y=eId)1q{6Kf5>lTOCMXjNz3$zsZXml=-hf)9dFodgemom_HJZRJev-GAkN0^Ue$$e3N-b}o$k$Ou(k@kg_fgc3A8rhT_dfV7Sc_*(7S0>BqW|v5OoUswm!f|nBxQ)7sV3XbG^s44_0#$$yaW*X!8pIiW*v)zO*_L0JU(wkXlWvWlhqlK{a4bYSLeN0SLU)N9W?@dAj8Qp@UDrUKBR@h)kFyxfa%a1FVrq2P5lm!5|*Lq|bh}mR-YY80cE{<~{!ZTA3eJpCm!St7ah_6=x!+V4YTWlPoIH@BC^Uxk;}H$S(>{=bH(Sy6VtXgd67)>~T8Ptz*LBWTu9Q+hyEfD_+1(1{01aO(iD!N)X#!Dc4V;V(O)+_=njBv#UtK89G>!ConXMa>V#v+u$4L`4(g3t4~%_X6ltmQSJ>g@kV1DR0vt&j=|do%INvNKzAmlBFg2zydD61PpjB_1P1rx)g1>SK3lnBFcL033))|v@c<+DMhuh;lhc6XfpOBcTh-dIicc{4lSCW?I^WmUSunA3heOj|TYbtm3<WpKoHzESs(Pl;aIPDEf(&Z3rYtB(=0mUf|1JeC)U1O$)0W`;VXG*G>kDMNz-OYDjYOEa1q<78fzHN9vittw_Q@q(B;)ugzqg&jVLmy2&jaDro@tMu#*x5L(LMxD1YjbmC<Nb$C*bN@Kt-Yo6%IC@t9fA#2jClWxAi4t_(Bw~3zvd5_$NsaQx(2QF$&x$vF@T9D3~TLd?!YLeI38XR%@n&NTvU*`kzzLJ6{(^Oq@%}N&SG{SyBegp#&-hsNiB^m9X0r3{Mjqa!)Y9)naKR2`l5>O|$8B(ea^_=TzX{B?2b>Lb+|u&h6ztz^^Cxk0kd{n2;EdHQ1CS%f9Gawg&)HaTqW=#H-S7b!XJBWvG`-aqZj5%fv!Nn8;aYO=2+pEk&sO9Wlv-EG?JnGbp-TwY4Nxj}g^}%ff{&r^q$b68xI})D5fEPqpxc_<2C6Aq-34LqU1$QPM>_H6qNR+kqLp2*ZKldJ`e9Ztm1jNi|T#+>hHX5dkLfmfr3eDF^a$bi=?WfEA}u-`m2eu}pie;L&0(>#ZiGkUDXEr@w3|H!7}A#U^;2IByZ|y2ywrR*)sOM3;63jod(y%@|G2utM-Td|R}$fCF=1!H&X?PN16oYO2Fb&qB;?*J~-l+iI&XSHh?|BJzOnjqal)_^_zpk|*3izc*O}HCvb$xwZ?-q!sk5kn~NN<Kru43A^=L7C63@@~SOsd;BqrVr-Q(l#!_ojiQw8af{wmrR(&P#aUbZRjYNQkGe2{iE|-t!mALE2kv&7KkG<|rym{PE8!<wUH0467R0*tyB(G9aI-Mfqi&3#Oo!x_hY2jELy}8uBZo%gfn1B@XewHV>=eh>QmsSgpQe{MqY9~HU)6UcDjQkU5)*NQX-UJA;FdBV5rOuP@H*d<0Gzh~|A&~SkEo24;q%@JS1rr0VhdVD5r;HJ`Jd)CI8P<mw1jn3l1F`oO+(88n}+vhpTl=aEzpNP>bf!Z+xC1o<ao42H@s^yl+yUR29`awASzuVyiz;6`7}B-y+G?ES;LnLj6OH={i?ZGrBg<ac*wFEXt587AhXV3#P6_XCx4gWo#9hU3S1p+*~8|4p+qH4WP(U8#VuWp7{-(>K&mb({B|pv)Hp+`rp)CNHJ;5b*(?c@$?h^~RtdWK)>17(EVu*jJVXCKoFTNLhT^-M>cgF0(ZK$DbBiv`Oh=D1V82+HN_)l<qTEi9Qf{BI<KyZKivnAO3i1sxNhk9i5}oqHJ7a-jLJ{r6qK?DHI&fpW2eg98d4U`=lC+PQ(+@Cbws!TtgY{>nt(@`L<=AwNx5PzTGDb?M2e!e$h)!gY3J%I@w<`?Bh5$2FzX}4+|Cgg@=1^bdi85Kcpv!bxfMz}8jKXTRoj?*A&TCXw@8T~fvk}~mfztkV#;U(@>^n4?i1W&=klT-WNJt3`x1fiMf*m?Y20s2CQG?mSHWy^og!<xL9L)b85w*t7^b-^Xf;j*QFc9WD*e{~rk?BjR9_uyU1=h-g3EV^B8MFKF*xcRhU-$GKRm^x9q7ejNPGmDBg|l5ow&8V-v?Z|*MIj%5ruimqyRZ?i#C*Ui#5QJEY>N^X+C<#0*#|z7j+tYMT~*0JMfiRdeA!N<tBom51&hT#w>zsX8s}V!wydilUvom1`$B`$I^94Nt%2+sffNH{4BnfdiDZWucj)wUNIXo@3-zGxXN_pQI*Jr3&J|aZ*$4WtXQOz`kuDu&0fj3i-4TQF?2d(ll<8j)^z{Au%Idm-g#X-S`p87xvENEqB-)Y+Q-wcr;mvD}Hj;(e7h7ee<zovSq)goRcU5I_hA|o5iQKR@<ryLBDwO5naVAE5Z3-1*mdd%(W;(FZQV$)i)UUK6DFbz6l<q&YCUXR$%DDm^H)RZ<3-Gm(YTK#3YFxnCRMOUJutfI90OIG_yFE<LK=@p(6I;Yx@Ja|dxxbzjof@{Zg;d%MUsvlzXND?@{pn4Vs9GX7C}e>=0!T>l)&bcQzYhRr<AMMMe%#&I`Y6a0D{%BsvSjoCMlf#fhDk`<c#QZJ4Hl^Qa?0>;#bXdRa-wCeq9cYK3<eRl7VTTguEr)WV`>cbP7A~Hv(_w>0~31$4ejtS%?&4PZ6K-ORdGkz`)LC(Xe$n^zU2~nPt%O0EmYO*pg|}C4&Ub>K{83tgU<M6?jR0sf62lbx-^CcHO;xs5Az#D&)RkW9L|t&H+8`}s&9Z&^_U;*gtO7WB`pk%w^e)FTPtcw(#g=$aBJ$imy~3L!NOHy6~VqoT(9d*%8^8}snDBLOF=jSZ5C6<HI&Nc5LbB;j;2y*AS!jE%`O}^&8WvN&Wdm8jI9DYTnds7nwW&(7F;JA`l)&if(8Q_lQ3>g`?a;oSNvl{(<G9y^<!m9MKOX`z!;S%Lv?hfkXI;23_oZf8Kh5L8JpviOX<x8%M?wz!0&4+S-RQDlHOIc3dQ~?BY&=j_`qe;?1E>Xf4oc=xbh7kHLyAG92tZ_S9FZzX-Gc{COhRq4Y|kWz{-h^g(I<bS~$|~gWLh^N)<JR@OU#lYEerdV=K`$v?<S=GE%Hm20d~y@7vsvPgB$)Gkh0zvUAUEa&Wko<fyT;veU|uD-D&|DKzVy2DK0>qLQrCFq44;p&1w!)Rs=ucMJtPwm<HL(pz*bxYR{rq!qC3f*{J`KSzFs@dAHSC2(jSEj4Eh8~2b1jks?F5DIWNxhexqee3}@xTzM?vCCK{Gc4;3(KEX#(Ds1%lz-Flu(xV@kl%-M&!UaL-Kqwri~+PTh*h|k6G)6nWdE7yh|p4QKv%n9BnsPK*|ap>o#lss8Vwh(iNrEU6I-NKa8(%y0$m~bJwo<`mur-+w2@R%U@09(n+8=ZzXt0a;ppBtkg9ljAom??l@)F5YFIVz^fco%JD(w7<qzy0HvbX8w&hv$+EO+En~FKK^Kff`vyPKnsZ6j|`n0Dv5gO5&PPijS=ZojQUyLJ-J+p|i1dhB7PaTnfeJLnmQ>{>u38E)vD)kS~C$Y`!5kp&h>sD?0chQoRg3ii=rY%x&&|(}%QAP+zg&@R=OlW{*)>iX0W#!Ibdr3vKws#p7r3$)@^6^v882%}_HAP=8>^AjP>1H7d1I5x}$<eU`H?&fndld(Ni?g;finC*5Pz4AMa5M9tn}A13s-~+Gmv>2tvX-+pjdnF$=ED)OHTf>`{*GYsNKX%q*XxwoQ||{0{8vhmgdqVwI<HQFXy1~$6IJRU2$7I%1zrhj_J**RR9~qm-1kohUCq|Rk-;s(1gn#B@$p9|IA}H+{pMlw7F^6K-EE-3n?SAuj8N1BIsHsgv#hc8?-);t5OI|CWRe<RT-x+BHKbU57p}RFT$JqUVo?admmtOJ|LEwh@z$K1iO+4_vk!anH-_fG=WxI}mRfcJ<=m!X5nK{rS)gCe)w{IxUB3*@Q_WI=_>bdv$gUQ8%+QTviXceyo;}Z#B{k&e4L>E3+y65buS#R9Wh>c4EBO1|M}_e)0*bw8({}Mx5@os~-+LMZvB3?M#$-FRh->}T2MC8wkyho>50eVeZ3{Tz85RYj7E8%w(YDYF8LUSNu8>Grb{c#z&!DotMfnyPq+-RW-72^<|00-@UJ~W+aG1unmAA?s4(NJ=0i$49%HyN*wWcEb%?jiq1ctrLzP+SSmNsROiit>w*L4x06W@?WSfGN!en1T_EXdQMZSyVQZ-<`p@4fgWk(~x#zo|TWirujiafRifhBF5+F6<4M%iIwFZXa#~*Xy1hD0DCCP4|Kb)xE?}%el0~Rl-O-AEiY3ScQk39;3UIAEB#0#y~yS%WGfigb{F|*vo_DFI^^KbCm>@A^oG5ot?y1&OUXt8NP&;RsP<~M6@!O<UizOqiC1HgI-R>JFAAdAX<f5N{)VtCndt<K57BD_h}ti4IoL~Gh)?kQQ`=k3axTiRgTt2|4i)BANU)>rDT8qRw=JO&PpM{f3LeS>9Fw4eYc~^<MmW4)tVg&*8INnDX?hBfUeaTUv5i$Us3WbTS~F<fD~n+4vFv+1=@SLcNP#AWUr2SO*uJA<nIrJE^iol-=qbgW|Aou$!-nP>+;K9ybLdX1boZR>W?J|1c(wb5#yeAoPIwD!2|dFB$13LnkF1NU9u1jxmMjP7enW!_ovL%?%J}pKvk6e%?2_-O_=V<Q04{Z(*_}7cNpD6GDeaPP=ryyRzNgLZ&G9%FS|RUbW9dE3eFNbYKoZHxn38KN`wHt0#<0P!QHdavQ)fO(}C~<9jwLm=nv8Uhta%j+Ph?^*=S%kYlDb=HrPI)5dNUBFLOj;>R$rLUSj>RiN6V2I#9%bN}s!@3dk~bKARdNW1VRiJ06}o&i7~R)@c-0!CA}{<4ex~ReTGeVn7R_Ea{xS$R*K_YK<uOviO@akCxtFyZ9$G2!z>L3f5;0!y(~yV4XZ_fC~9%14w?lMs{h2ij{bP?({}Q3ghzc)XW0Tv($xnFUf?%<3)JT|EZU$klL{DeM->&BHCE?L1Cd;93hgU@K-O~mokgN(KEk7y`Y~>yJ<%cU%<cdZ+x8l>#V%mii5p3mKc%GljZ=bRcD$y{eCN#ytrkvUk3^eECd|Gz6qpJi%Zs%+;FL{xF2J}koeA=La(Xq+*h6L_$Vz<q8z_laqWeCORY6A@owHRK5O4|HT<5+-B@D+ekhea_f3Tr1-6CwF@k=iIo_!u+4bd=efD9@9wZM!aCeE(F+9K}O>$Q8jHk<n*NhU>JqMUor-#;hd}dh_-$nKAK_4KAVK@4w{V+Fd5CG9~tcx^}Wt|k7mJOdmI=!O>wgjh9l^@6@V4I4Kpa;pN$gYev%`_A+*+WbshKBj9v)avoa$o6~Q_!?joOkNHdrbp%E?^yFkC+#Bn|YFmmvIO!BV<eb(E?U)A&lD2*h6}Q#~(`d_PAr>(8zF$dc3HepIQ#5Q6LLq+RHpn?JP2GFn?Bs3N@8U2kbGUQ&63SiancVwSdGpBEnC<q_y@dJOi!X%e6Gx`!}I1m(YC!n;)e&ukQTXO-TR3?lmq1s`a*|vF_~YH!;8BKSbVt0&PrW;OF(M&G2!@2M!$ZFR?CoGkHv)s(VXzP^gnRMumUn9paywFsis#WrOAl({W|gM9&ynMRJsXHTC!%ya5){it_&vzWLl>H<h9#Ob0;0`#H5}w(7`{+#`~lbthC(P=jk0H>nQW=Vq^p73TQK|087M39G==*}eqr5HivLA(?~RpcW@GBf%KddO6LM21MA}Aqa>g%n`n@C>p<o3Y<Wp-*;GarfbEr#aC)abLVzRvE81hh{>8(y7)Zf;V1-Fr16F)=NZ_aP*>8eQke9wlZGweDz&`W&;%3RN#fQ_^Z2OvT!l=E^^h7`DPexkB=a+!L}@5>F1=s2zee57U0WhbRn{kFG6cRfggi<~k~n|;u=~HN;CAYFEvfUhTwweaw5#wN$Tvf;9VX;Np##=Mk7r(7E|39u64KILyQ1DI=UvB3Vy2bGpml9G&>*9p0hzayxhq+a-hBIyMSyEZ??$LwD5{DlUo4egC|AAv*D4!$nJ;;o>jCN-x_y>rOdBYdPF*ivRRT!?RJ|a32N_5@O8B(We^HZrD-n>$I69{o2M}q3CSwkVMd(OgT|l&hg!VOwzIJ32>>Qsgoxd~(+|xeOJ`*YWpim)pp_c2`qZ3A60LWVEF*-rzUMrYMI8X75z&tZ-K+uV+XUPtDa}=*9%tL<K+43?rdJoHC*IvNJ@&(vfeOw-N2)*|HC=MI$$mVhFm|*h4^#~aLYs_O^FfIH8ttdEG=6n9X_R>+hREpT>!d{|yS(C=X1rCh=l%j}X?bpc=rt>-zgf4;NmGj7R9Wd=JDU<_@`va=Spd?4oa%yt`UpxX|`cN{WX(#ONZtTd+Z3YQ6rg)$YlfXbL0jA=O?>b9jFZ6YO<3|GuXpN}Jon(?Jvk4_>q0DQm8RVV|E+8xd90ExKZ=zm*bC{`?FS3rkd+1>DW{r-qcgH8WRpX+zZXGY{n|?awH|>0nvM!D16+b3`hnOdoD@nR2ZENAf4#1jKV>C+U_CZ#;9n$!PaaYQNnbx;fR`_{GPq#JHFHImBZ^hb)L90C_S}D=ZpqCg@n63*95$MXxl#Lb;cdmuTre}uJvU_7sH}n2f!Un-aOLQ?43JQ<eUn2YQMvT;#(0e^{LK&9FYGnegA%`5Uxp6gNLfutgsuk7d>PbwSGcdxJZDrIkQe?`;<8p=&HwV%}E|gWF41{^ok~W+7dv8LNM`QZXnHdL!#P*S>ZkswybDAugp-}zs5ue&P&eJJGLM4vmfDY7r&qP&KI7vB<<DyPG$Z2!R+*FbL5PEa70;GuzTIjEDxv`b9fzRlJklHSb!FJ5kl@bjO(R8kv>eZ`$eUr>sp%ItIzBv_6>ennuNGw^kiRy)V({G!qBpflFA$Ocrdqq8J<(cJUF7IU~&Xp0DjVA~|UH#C;;!9<ekr*v@?dP&tqw<K4?&?;vj2b!VKPa*j9K|?qxgOvCmM>qkiKbxEyI(w^w8)W#A&f6B<d8q^D}+%dLL?jwWis0p@<RGjHV$FlwiJpWpYTkRMa?QjeH7CLfll5#c`PR&&zEQP^m$hnTQ8BC$NSr+pBK$Zd1l8`AvubQ#?s}A=pByP@vCRch5-=<NJuW7EEVrfEdQFG>6y}B78|G{GNPbdBJiUf$GI>T|I}2hQ}KD%FFH{%rZ7b_g)~An;Zw$3q}PFl#N(mTxbX=hV$<<Qie87Y^1aZLI0}e_Y<!j(eVGx?(Ea1G*4m5zem%B4HSKlm=TP>#guGBYwl2Sxl%-f}CiQ2ts}LO|IvQp|Q0wa*N}^-BumD;3%q;@<`DF$<!`QyR_imU~bW_vGc*B+wb~<e~mJMin_c^<+gV$EdN`2mJP1M4;9XIn#PAE^8kPu_)KaaKHVQ%zaHasvt>DtEp`+L^ZcyD-!Rmet($JJ4+C(THG8rCnvx^HPAP^G3G_gVhp@J*9W88thmDQ!Q=vfERx#v%zQc%l7auL`U*eAL&-iow*a&C*Ih@`q58ye~P_WVd#d5$?-)kqupvS%su&n!?9sh$H~<Q)4dO4xN~xhTE<nEW>t=djEgYj{kq*?oN4Ix!2Gtb<23Kz4CbZ^^bC4SKFDWZNmd|l8z~J3J^}Ml4X)NH}i*&(=ri%qXzFA*(G%MsJwqqmlf9?N*qA2L&FEX_l6lJ5cwFlUuXQguk2`UigD~-7<tM(7cFOJdu^gq?R&orxpQGgkgg~#iOKdjr)j!8hT07c=)6}Gofw^6yH1;wqxE-dn$(`FPAZk~qGu+k!LfFWH&Ib4-Mu5^&m4MJva2mLAG4y#^>=`&1=Fra$-R~WcICR1Q3)A+FI!5c86xxpq=N%~j4(o$&Vyrv1EY&@<B`CJyTS>(yOo(_uL>SVXQ(<BPKjI?I~L#Xgh~h((!nAnAsyN!1-o{$np`?Q8<(k+D65Ljj!*REma7>S$C@33t;{kzx)3nn;NkptFoN9IKmrt^@4^eP7&<ut#tc}7*jQXOVat#ZKT2#r6QfEX0tx(oH9sKf1<%4uh5muGVvMYUW)Olmc5w<Aw6BEUy(?Mr%UWT2`5CMqLYEP)+?OOkriGk|`-@45WqbhP!C^qBn%EVIW-=kbw$G3NngHB};(`;|h^!GfPtz;(I1iQ1E@Ch~WNvbLuhulJUDGrT!=>boy}Y@y3J?gS$v`?iGi62NXK172i|+i8;ra!cl6t>dp)jV4OV^yucvaT_#TJFxnwuynHar`WR3cux!QrAqDC6s5*WBog9%I(uptW6El5edj)GiOJFipE?Q^S~iMpEmuu=&01;;?GBzRGNyiIPZNH(5fsL&9YwBb&zDR8^&IrkHc{G-kv&B}Fre?YUIiWaX);BxlRr`ZA71MHQ8rR4Nr*;F(yIW|~C%ndniTiVz&mw)NzLm5dT&3+26D`6?87x+F0o(v~?<OfGOJj<i7xi8vyhu9I=5hmg0bFnU=wB??6a<RJtkwGbd}i%6DbT_i<PCSA&D=mc4(DUznS7=MS<UECNvX^YkO4Ztj9lo;F@7f+f_c)CSG9@M3@t9SwFn~OD7(TO_l`+s4uqYnVn{CpNFNfbS#j}kK%3?mo1(uAV9P@;Ezcq10lq%BC31D$j_L7Jv&;K8PmB~1{DjZ5q~=O&s1XmC>K)Ddy=Q7d}VifVA6=q9Ha(lnw0serthf+8|~Mk8^>)bY&fvaqJkmKLoxO?BEfxKc@>B9bB`1xbd8%i>Ducx)p(FN*-4RdHGL{P@_YoEZpw07<~YV?>57oVz?bEHGk*2$rcOu<#xwujpl*PG_VZl}J2W^hikN)7gD0i{osYQXJY`c_Qjf*L77uUGAr8Fht_Ll#`Pbl}LD01}g`JrY7ns$IU33F!Dyo{2lor)C|UgF~g`(s>a@S?i_+(bRyBANO#<@bLbt_{V~{e9}Js4wuUg~Z<o5dHN)=CGTe(vrU8Qx1Uc$w{UfX;*_$%^?UNJD=TPU{cdnx*qLApdM))MQ=6<5?q4Z>8B5Bf90>p9i6Oyd=(f6d3D<y@ZT2jmoL&OIM#x^5;9cPPl&N=5u>jgw(9k(6hg7TKvC51kzCSEuGgV3Mch8iI6*CS+W;i40hJ3u1{#`U?l00H9Sag})7<fv<81Y`qej4T`;A1r*?wKo$N>-ASp2**WM2l;S7?1%4CUFAmmtHho$ekc)xp-bq3?P7gJY;F_e@0ay1z1PDFW1&zOl#AybyEu&(>qj>~UYlGPv#{kv2+N!{n-3r#8yq1zMr;(ou;`qZ)38&blV!4nC7R>%U8=J)Eb$vVcBeDPJW3MS`Hpks4kvQ5%=>nJl1^-RI4mp^0gR4_=v}JX(T}Y_s04b4-2e~}0Fy8P6c!SQ1mbW!7>$Nu5=eeDp~sJjQG|=4X2>LlWfaTMi~<rUFknUq27^rqCP!n;ItH2~#4ljQunwc&uqKvsl3!+$e(3TdQ%XPCK}fD(-j*go=DPlJ7N5B{65+&0#&<&;DR)m|C^gDJe{vMYMl}*%CCTR6k(ly-WM_50TmQ`vED{;M5nMei6l)a2;coQ7giAs8G@_6tGU@!}KTF(r{_&v5ZB5g)I&x@Gk734I#mztSwOM6cuaWVzW}DpW)G8GXkP>p7QRR%)@qFmUEx3mL3X7hyjIN(0^@m%;V#wwTaq!S3VSF!wti9@ggJ&|V;E~6KQF}q{EP55nQES;M!Pzk6N(Y4|NEFe0h6VQw9qpW$dCBVs<%bE;1;(9lay(92)Y7~;q7Ak&<~9%Ug6P&M2rX-ISbQ~LiYSFSYK!M^iAJ8(=nPjWF#b&(hkEu7Y~HFJ9n&K4Rc!M9siChArOHe*?qdTBBrMlK1gMOs8N6#(0hTl1qn-}h*!_!C0JpkyKs~Kd_k>CkZL{qovA9XV4l$%t1mKubD^#o77#yloK`W7!;TkL+V(6t$c4q<1<i#d-g2mBx{H6BAVyL@O&-C<?ah}exD9Xf2Wn8{~H+~6JAtU1-$feUq?fm7ATcF~V@lCqNyVPxSr0t)kjLIi!pJa4sREkaO`x3|P&=+<ORr_XJGcg;L+mpQ;3X^U%#bzhg712HY83Yd%=7r%-j^i5Ghy?P`1Fgi}_hsgY=vIsIZgNIAb$P&d{I7mcUVm)CtJ=V}7c2~r6cf@HG8V8S(?wQmFjr2s-bS8qY*h5XaC^uJt)gX$YkF$$o`G!*Ph#IttE)KZuj?v@)mo#7n*5O;Ki0AIuB{Z+JbAv(VNVXy8sdc(2yoU?F15mQdTP9w=cb|*)g+0zSa({%r)DM;NoPC@yh~?mzuao;6t`<d;{?!5*b6WYQ2P0oV1zbX)ko=bo^%LbuTssDw2a?q%EQzR0`Hh)>9AwznK_!TVV0x%e?5tTrV$TQeLabc3CjY&k_D5z`ZVgv`2K_&<&68S4;D&qd`-+b3;pQx7FB;Bu+I>z;wE{aknu^!<_~=D1e+MuQ>yf76BD2v49_n7Eg-y%;V~w!v`SdR@bS?FE4^wN$bG5CJ~IX8p<F7;8yW->?Vw)LbAs<umW5u<m``H}LQ!tyj4=^42+JueR!fP{ZQf>wzlC51yiGYYj2SWo5im=qtSU`V7o_=XRnYRr*7|<1h}}k9wdOE5gq%3MA0?tdx3t8lPWl%8WQ<}R=J0kaastS7EKA~yJUn(n?W{fX4tjF_)N0i!GF1=nl~F3{bTNh?IlfYCZz96TjLko(Mu~vb!EoE)*|=j<wF`%&UyISNM9VQ&L@7@D8rswRLlzrHkf#}+Z1c=u7^&c95Kw0nGC~$wrw(FuvyI7g`Gyfy*ihNW6}740&reIB$CLICBps%lG_SZ!Lco&}bUH+9`T!b9_XS$TseCZO4Fy^9cBND}@g9$0%h#bNlej!6$dY)_eAF9J?JQe@)<^!OfSahjsACE~qqtz~k3GOZb8;syGfOrGkXioJ(QM401%X9Q+`4HS3@MXFz2a!C&_nz&99d4>4t1v>g?xTosTMH9!C0p~cEKN<C+_f^-rQszNTV6**%Xjjg2MMI7egAbUVOfbZFG{CQ}_>Ci-7@7pWOTigCXdsC=!~{tK`SfWR<V3W-)&&Orl`yU<9<|$Ly>VNm%?_=nf52Tw4K$RM}u9SEjhMKNVPNc-x>hggKhxdMh#*gvnO)>{`*Y5P3|?Y#b?oeVhAS;SYm>bA)$N4w~9O7T5>6_;4aYRE?j2r|{RC2ECxZ0aG?#kIdVQyc%`3x_ebbBK?xBkkfR^2QIVfc{EDGOu)(%xrq3bctOe+aUS$+M$J8K)~VR<_@I<iTR!&=ru?%hZi=Fw8w_d;>+&$-s?C`gK(=|R)%zw~Jzl)PWw0#FEfU)#O0KS&hmt-;I9{*NK0v$!1Ue2|d^_<?P)CZDQ@YAB>|G2Rw4QSuOLKjtaNJVTbS{LI*NbAZ77au+A1-+&{sr9#g-?#vuh;o2bdv`~?vyqqJuLifUz2Gaa6hxnlkBeEaj*C<5(toMSI6QN83<UzykbuCOBM)d-srX;d-M~C1R%ih<f~(1RakwIl=g{d^DBKYh!%$`j_BEcEaXUOXI&~-$-MVwgVYL@7=<CLbT61<J1Dk$w_J|_ul=OFnFYZk>cE5$!ZV!Z(HUIWEwsM@AQLT9ZE&zd9Y3$ZEd75MUV+~ii?bbDfME>YnEkPp0^&C-gkoFKl8G@Jbmg!iBNEF0=6fYwT~v3T3-Jm}dDn3IJL2Yq|HL*D*|mWZiC1wBV`q7=DQ}J8S}!$8F6!6kw_Sv=V2&jynB3*dGc-Lqqd^I(iH-xnoBjlgZd83r6pxg!z=KrZhcj<<ElM%)0TXeso{WY*v^|}Ii@Cfh6BDeHqyvQ!Uq4)<8G!QXng!L>!2@L{$_>!iQQ-;yW^BR++_V~t?8Mgs8ZiV5D8FM{@<&8PHMUeGbdl%uF%P1dBE2f&JN&GdgwDjCxkTZgBBFXYKYo(JVi>UPGu^%}kqLQ63W*{5Rdq=!zTSxtiB;*W_Lj`2pI=VKOQ?;iMZi0<3+o;Yp?i#A<=G2{Jyh7$+92-%e){qa<r`LP+*ILL%cy6kz%}&>Pw)DWh&go1dK}N4D-d5|{M>|wjzWyru9-Zn;Kjj;|3mzm6R#nb7HnJzs#jGwOG^`-!yE{*y@uHYqe(=fekhM!9RVWqa+mbzk=m3ECX13RcT=Tmq=Cj3a&-e<T4vzL{b$!q3EE3Jty#7c-|on=jEPS2)%63`e9R~d#UOH_MV#G%3RQEED|8py?WUkKSxYTrw6+a*@n`(0wH6jwDmwyY_>Ff~g*=P@(yOX5uyK+CBr8@UV04*VBTCM?#}Yz8r3$qaU)OkKq03mU9mc-$-`OJG`(v>GD4gR~qiz+qSld0+1Ufw?QU9sdo-vV`Lxp}bk)k#EHL-u?gN=kfQ@?p$&+;j6o;hd#pVL^lzxy4dYu2c1OE?L-nhgKMXny1jebS+H^TuaB#tv<nD*7PJZ(!l_6eNwk<ltTCBkL66crIzzd6nl(Gj@M1CBagAx}a<*os<P{iEUPxgQ}sm>5}d}DURKC0FRajhs|i4zReu>lt%WL23}h19cbHCk}0$Snp{sO{_+Nsh_OkI(;c?-8yHRnkYomruA^BBci~#}tVW8bwjU26Cw)8gVu%tZx#Y%I%S731iGW;LnwGnk43n)Ut@M7x8)L9k<>o4zPe{qzgGylg1-FZ+Q%rmYGG?d?P!xe`?ytqXuj5&W)BiL=1sFip1!W<N!)gC_W!vm}W^$(;l+LmA>iHQ$VrsSnPKBZ3jB=t`q-Zl9T#r5i@=BLE15F>=tX19)k$m=-FBfWnsIp;yV>6JPooG$}+<#8H@(ln=pJgl#+L$at*;LpiehGnb$UXKOREo=$=jF%JuNSXbSn$&mk?NG+Ax2)$mBs$8js;rT&0o<8b^tmZ7-$6>!`FqWegz4~e~ce>5GiIAAfs(G5J=TPPxF1Xw!$x_dD>!j)OgJk_jv03fAjCTP0sePqg7Wr{h<t5ss8kRCHw;6ltH1SbRDAr8smR|+@%%rkJ51qnAXedF%hDYx-H1n64aaPT9kfw_X5cIY@A4M@!KFJ1!NBx_?xiOdCdpIiMC)GfBfgtIHeo{1>%|uLe(eq_qZu4D04n!7n-ol4;q{#VKEcDJ_tT`bj|8p_Pnz$rP@U$=C?90P}0dIx~aXemp7$s8Zf?85{$HdS68&LFy|WX<^1)*Z_GRTNs`!dY^k>fvTCCA-ar?)|6~F@Hj3hq(;&jZc8~mV^%?|jSUjTjXVl-M5F5w}J@X>}@`R-y0oF(<43sZ9l>!^mqw>6#@F(6cv{7*{xJYZbp@I38FqzW9U?)quS!^v?(h3bzeE(m>3t1<O9sp`o5S8fX$=!P@O2R$!d}jznOF6WWKwnWTfxJIrkF8TT#$sA<P}y1(i}oS^s!Bb3OR!*oKh_@_T3JjBC8G&wE|D=iVCQ>M3~R|Y_>OUC(Mt<sr)DV@+Bq}C;5p}8*vFr-BT38zUx=vc@C3^QE6bV;&ig5)ul7?d*qG1v<~a3ZIsz=*&v5b|<OP#M2`yR;jL!0Li2(SQ0KBAt0K&14aP~~v`5&k?=?OhucY3GCktL>l#srgkhS}Pt^GV7M+dZ+KpEPO3kO`=eK`>mzgTDBx#<kmYFV&cx%gPJ$-OHdW4O|h)#-=l+Iij?RPC)zXqf2vp*S4A?U?8OvcWz0jJZL}draV>M)C4sUXmwu#kaxO*MJv)bbDD!kWuh~RCxXG0?tGh^AdyDf1kHL0ywjrZjvkNd8eWZ)o?*v2PCL6{z=il=v4?;vWw&AG>WkwP;DTmJ^b5Ec&4|A~>QR8b-YcrgJfnE2cMv2p?a&#z<bOhBh%;NaZ|An_CCd(;*Y$>Y>$7$Nj10Jd?+m)e)S2<-wm|~b?$+Yi$v>hPosjK=BR7pJ&Isn<Yv7AqO!`g%o3yH+kvBeW5uUT4{j0nK;R3JoMLVEKjozRIzSssDFCml@pvZq+Yu8H01~76yx|W}WZ-=qUz*x{~<KvIG1<&9)ZjB?yjF-XU-@&<rCom%Gd3ZQsfNm?EJNk)^B_m|VE+~>|<)g3|Es1eeKv?!hE5BE;{jt+MXkAyevo90gT0_^tDVR=b{iT%iDRtc4!8(or>yMjvWu<RX*>OK!5dKkRHwZHw?wKc$upr%XBbx#S><K;Z4$cmiS`J@Pc~D3_(OF7dV$?BbAMrTzOk0(rts>Tii7+9qKT*Mqq?7~t6E&uPKtF16a&d0JDHFoKwrU`+^XJzG1B*DEFNN=O?4ej(ngK^TQy8hbf>x=KBBTB<8qup-z@u;q%4u7NAFYOUkdt4Rt^S6;%37U86*On&m9mC4{?m3QGH#RjH?pljMnlka7Yq@VfV6%=D4wAs)CE!z<&q?7nd0=J4r=u(a${5g*>y|dqb9&<ooz+!MBK~W!ywgMr=UY7&Gh6hD4(x%GsLJFB&7}3+gJa~S#!Ln^qp{y2zZB#!BN3ab&yM~yA=;shi~N*%@5G;zU5WJ7TG&H|JJ4S8StOA4qHN-a29G^@af58(A7+_m7-Za66TZBNd!0yaF#U;J%>_jZ?u5G?x9-O{-82HBO7YD*U^T}h>vIXw)AW(p%@CF#1HcGxAH=4+n<LQq5F$dY$&A(s&(PlJ*<K!Vg-vPcHYYviE#A@K)(w}j2aLIK{bN~+_<3b^bc<OQudJuq}k9%F(k@9^8Kk2yiBt}YuS;Xt|RPkWz5EYFPCtZW+xMrcPwc+=>Z~3ZuVL|dR&FsU$!JL{>P11SzWp6_=!?(b*YZ*giNh`sx9B&F2oBTr_Zj<cyVKcN(8?xXsJk0A{;mxRXUZapAcOZT={hHm*_1pvdwEq$A*AV+#B4@2d;+c!g~;MljJ}ASUaY(|CK;UKTV2u=3$x%OGI}Pm?U#||09+jhq#}Y4NEE30z><M3)OOx6F#^xXs!9jNEkhG1qYEQ1q)gv<$fqRg_!_?dU2`|V|pW(^SqD(lppkQP|g)x=*0JmS@<rHPA`jfzQ7p^_xEX99mK)4lwE;opj#u-lrzp_@}bIlFpjkd!6=LdeCt+AR*oi6B7k$FHk9WCkU4rq17);wE$my9*${=sPfSv74VrVF-UTYs<K3YyyS!Y}jCW#Mcgt7!=1FX4sb$_@>`R!Yq9HJd@ecgi7KGT2$5~Lh0J&9>TGNlcuqmN^_&_TE3YT*v>|10m=x;gxp)4;$ve8IG7v%-k-AqQ>@uY%ap~8YGTrz{QsAyY&ZGI)m58z2ExYbK?4&2fph;|z}&0g9q+5fs{xukfsdlFcXS^2*0M%3r~MpD{aVBJ0Ol3Md0FV*-80)4|aP@qNA+E-tNY>W0?Qathm2XfWt@HiKp%Vr$RzW0^EFZO`G)c0|pMQLox?q49St!YC%*ue`(V_J4z?391EH?<2wW%7}35eITBZ}P(WZ=gKN3G{|PJ@KR1hE0vL!gxL8!!UfqenfYys`$u7Ws-zBCIjU>O&U8~6pNn1XiiF<TAXDYfDCb;VP^1M)#a~S^nW7pvo{4>YSaa_j30!yyMp02VEgc*^oC}rQ$2kY>}@-jJ*7}c2Chbchj`XsXPiLSa<y=|ex#uh3ZlGLx`Y+}4>?V_%$MoVYfGKI{R&wprHM9bennOz=Uj3S->dnm=?k?#rVzZYwdu#^uIy04*_>ciD36&53hXY>iL}!r1_FRy#Ph1ElCmMe&(BkyuH_)hrk@xPiUNOi((|LgvK*1T>KG;vPd0i<;mJH+$X4E46)%XJfvs$2VSy%zj6SvN)eU+Y=d_%H9Hjod2nNM{%Fh$X&ZeTS9}YzIY<K`{UzYtdtnZRNYGD7fj$Nx6gWAG{dC0-Lm;O5Oy+RY3C>R?Bl~M`)etKAUs`Oo=5fw|QC{VVrL#$yRjCAf1<UMK8e~|B5CDfB{ZDZD0Z*2wjV!*Z4$cGdb`A*;iP0xTiRb!HhBG*Zf+Kh}VzIQsMyd4+;+RC*e_dw1q@txGjXvbbOh|*_LhlXWfA*acKZ{zn<0hXwE4fxzZWx`|3>YbXlercOo&7TC<V2~vA`mkIVl`KL=BZH3|A9f$X%HrMz4%{MEwCO*P)=DIQr+t)3k9ae+#xPi3T<oraT(>$?Lq{A3G?&w;HtaG9i;9cc$_r76!GYa0Asgs0XL`OfF-RdLKUDSJ9nag(k2V*PoJ}uKFx>o`dX}EuJQ<~%9AVqRO7UPmF{lnK6zl8RCNWxkWknP-Q5=%2=ygp8g1(wM!8o0Z6Yf0legye8-3OixY=e}W7LbT_x?t^}Q4DuV4lqG=MsCZT3|@e}=P&hqArly(Fw^A7Dg0ji2rpMWg?_0e->15HtG0^h(w^Ogr#wu`0Lyt)m_?TW@DUK$cq(!&Cg1#rvHzt_{R3>zaH{|U$B~qOxWS+0)=_cCHM?oct1qN1pXUa;iH%s$l}&im8q0|xJQ4N1kKOpi=B)Di8&ds1-HXKyB(Y%Ean3CBq-t7Q9^^>Q6!1V~yt5iva8C{qsR=ktf!a=6M|stlS39Vx<?yfexmT_Y>snNbPpsgV`RZbMG(~$mT2)Z7RJAwr7C}{P%;?n&BcJD@9z7*d4N?YoRnM_KlZF{e1huj{7_E@-W@t(gYCvIAy;PER?}fcdO)jz^D1_I_V)IE#*Em+~JUGQ%s|6jv_<IMml1(0~rNNbQD~;%|*n(JTwPyu(ZpT`Zixj9=A&!(I_|lL;M^q2GEcDO3l#P#iXwMR&c~wwj37(N5gtp~97CrHwuYnOD-#XzdVh-Kr#8@}eB>}0>F%~7v#PXb0j$@~mCC2924%h397p<kaVr_4+5X?Z1;YvSI5PL;~?yL;rGr^|!w788OuEt$-#@O7_;U7(VNl3jyttG5@L~B%Jcpe8c?6(VWW8ljyo(09S`#6QXYenXu_=q=q)x(*>ET`rRk3S{SE<tqL5CR+uC)4rpCnRqyV&ptYYgb>vI$m3#Kiqv4wEt2<IX0{L)}G^3GmnZx`yIP<DnY)uX42Cv)NLxO{)Lhmh81UUG3nMzh^V4<5y8*o3c-aFd+D$s;KCioZb*Xpdl!<I3CEZH>TH>v5OA><DVB|4x2l94&-|x74^fY-FuqO$-q_MzZ#3a%4Qx1#J<6f{U9QgL6(mSIypyJORT{i2K;;xop~Xo-+>&)0hWI3Zm67qcmBY|EZu$s!y?@TI0uXO!ga7-0(H|Ok;{WM6x8hESc?th&#0sA=p$8PiY48%G%`1wP|6Et{rglVM*N7elIJFVe<N))T#*KYGjiH9ya-9>!3>#qAE;q!6#-l_}`X9(DfD#n?W6`)D=5K96K*tc&9HW-`@OXm&mq=Zo4db2zdO03}=UCU68hEVj`kyQndBkAd6v}}a2;0u35n7Nw+#&uVCufwNv8S(o0Kz3x3Ekun@PoVwu5dh0QZ7|4073a`?J6smb8s`fk<CKlw;XTzoK|@VaFY8bf$vVE<Rt`LJ~K5=q39fbq_hO2u$R;DFR#nRl5L1q&oayy$|Rd65$A4*VIo6W!yZEu-Ep4P)8jE%&j?ws4x3=Km`WA>NVA@DTDnR6nS2Y9d}F&Py&9thABvW|d>5zUol|_B7~krPhER<isf%bX2M*{4`CvqZljV+4&a?!twHAGOVJTw>F;suuw25LzV8>wX?1lc7sFi>1_0=>SkNR%UV#8l|J&l-!18jLJ>m+M9Byp${a^GKD%Vn(bG{^7870)TmP#6)RDRM|Di9RfOeN1wAbInk@Bbw`m@`#vI6q4`dma>>jhRWm-#u8}FK~n%<lMzS4yIA!)AS#i9*U`Kg`gJ8<ObBDo<i(gtj4Z-rDvZN8fSz+_QJ_;rCu!aO{0WN@^N~dp$86hFG&EC{s00_6skMxmWek=ygibpas92wv(~K$G=)#Dhu{3TwbQ>QKcTO6PA|vHVAW%s8V9|#oYt}9a(aGPuA?Ux9O>am@YqeOfo;E4sFPQDHX&%!3L1~dzYB@NdL7PF@sIaegEW+3^K8ac<&=w6jcp3nt33Uq_Rx81T&IFz|b42PDpe3NH>Zn2X;0#>NP?VD7$a5eQk}p*;$J9s19%b~&MPdj)Il#wqo66LApxR0*OPMN}pY0rIM6TI);|PggW=}zA(w~k%)F8SaDYfjil#J(+%;&0SNZS|Crhkh0;vEM+$S#^b+EKrcAd+kC*oc~|L*WrySPPWn5{fuZeS)H4H4O)r4aIhEurlDzA#V0|Y*rQc!yFID#*CLxjr?LG3#R%tDxk6&XE^z}_A!X<+#d-Xw!aa~3`1;n2%>KPR~*7GMo0N2Nd1!zhoZM;=Q6l^nB|k0s7Fg?LA3kl+Rrz;R`H9aa^Pr*x=T&3uFP#awPIBa<tLn8{)K5SrC7w^E}or|HZ>%&rQ}iPRG>F96~VUJlwH#8@nvEb?${vKxjJW?bRb-YJVP3Ibh6ym7m#IO-Xw(J>%;2MY=bC1_nRr6Cl8y|lY!XtvI$o^!!PgvKl7;TY9l6@K&&Q+)qu8?y`S_(JBCaaPVp0~8mgzX>@c=5Ro36xAl|AL`fGZ<2_g0W25kA?ypPN12M$fr1ztlx5DBgK{sz2oQt8T5M`FI0j!zy0Q>?205psTA7`nr%g?H$vIWjY}0K<VSdw_&W7*|rszA-$OR{-YwO8;qFVR$;!CXOy8c6iz1*T{;fNVZyqq?WuQ84QjE1UyH3gFN^rMEQYXx{GUD2@vC3p372PBRt2>5JZXXy+%<qi(u-sKXMNP9D{aUVH&A8$f8G6rH;o+zl_<2agihc&CAWe4Zzu^6qb41q%9B_@;LDRrM!M#)ddk;cHZrz0;{E{gBGOP`8%LAd(d3l3mZiqAFFi~)#pI5vcQV?Heg`9T?je~#3KpM7@}-H$`b+%uz+lgJ)e<SOm)hAngp}v@$WB(<^@;D^Bl#tG*`R5Na$|b=X86Az=r=fpV7cR+jA<aRTc99Ta?Abk_~}a4pT>>@$*{YEHjrWwuozYb69O<Ipm_NJX)Wniy2x{3&R`YGz<D6Mlzo`a4W3htkyu7h#{~h63+GQ=hw_%uz=k^@mf`<skNE*IHfewQ^ck@I5Q%y;VX{5_m3>Tq?N=?83ajQD$iwvK-A3agpnT;zwR;bivpV6=7uWACn7u4crhQ-Q`ft(q!{8V^6^#thXS{A0ZbL{c&PY=CD&J=+dhA36QR48!cRX19?dVnyERL>eC6+xuM6Ky0PzAyu;(eZ9KG3g6eMwQv}69%$ljNG-pea>T{~CzbZpcg+Mv&IONgvm%#<)j2P)eb!^)C2FbCQgu!rdeIeEM@IgdL?GR!mL+S5!|H!6`SxU%(&;1bSM2CoPY!h$6BVEmmyBvUGl_eCv+QuPr{AOK_pE_(!voCbf01h5_&V{ujeK4844HZG;8C6Yd6txmY6E-tNsmb6xLou^-VXe(EK0jDX4JM{O%D;;0epwA<as}ffnBtw~lFfVp}dnxLG;3{XoM$Fi2u)BY7vcV)NCUTq&`Z2VcHdYH87(~Z#+T*l|q6Cp*H<7#lC@Pt|uF8N5>3U1IcAFcF<&JqvZJcL%1^9~?{}wJLA|1uvC{5g74H||7tYSe0=dKRw2lDh8efAK`%9!6{l1Xpbl}HIoG3T&SN@1>Y7+~K<#FF$orG>4;bnmRgYcS1NeCX^c!_~sDg|cb-C1pB*xdI;)FUhA0`>4u!iOjFK^rYN`y(ivWYr1C5k7Ga^a>VhHkR+548pl3X5?!h>YtT|5Nwo*AzN4t=GBy0E`C<;V`E5B&hL`!mfj~{TAJg&pX6b2=IhX)`floLpNpB8xrFS>41Yr@AM*4IqTGh(@bRd09#eWOdzz}IL0y02O8aXH&YHd<8mo&@U++VbpB!n-54V_q6Sk-_gcb%%#0q;WNK4bw(EH>IvK10|0I8xFx<ueN{=UOqZVJS>Od~=_)-eT%YnPx8W+i6|YvZ=qxo36vO+^p%nH9#tuVoGnAmv&b3`Zt1>E%yD~TJsk4V53BKXN%fnC84gpe!q1M+B44&%?T6fS17|yoE3Qk^RRB=wzcM&;541%-|Jt!X#Ex3;7cqFGz;}cI)X6h7?{h(REyfy6upDMJS0WmOZH$P4JanPXn-b=o{Zt#O7k37xq!uhjhcdwzzdP{e_U%tW&!s<n4+O2o1aq7aa0KDFc7CsB|+tC#iILBxhWA-1KK@P4w9A)>9?MwWmz@ShqBle*L;iJQ^g%Hv5SNgj@3X{oc|Lh49*JEm18&)$_Xe|pVh8a#L)YIwRg0P9h*1<UxM{P8Dr|dQlj?^`2^W7p9Nd!z~zD&1_-!HmSprbs2!*ee?nP(gw4~s$&#$chQ&OZypl^!P62WJ8j51F>NFLR1-&5~4|Ng^LIoBMAL{74p_91tqNs+FotlX9#Iow@#<B{#>-LZ3H0kg3b`uEPiM2^0VcTD<hzFwG-i2+lAhIqDd(aChEYoW*wuZ>%=yuqlAb&)59RJ$24%3SFvez2`PE)p1n3A!dU4UQrt%Ly&c<Mqwb>pcyGAybjn@-&_QKzFy=3_y4Oju1(hIAAZ%m#z6-<13_hA;37J<yb3lMCM~zQt83BkYW<)bn4;AazC>AJZj7%(LJWUo}oRFcqs#PAS6<6cyW-leRAW&7xrm)~=?s4Gty_+Zq`+2t8?l!yQ)S1C7c9r3C1Z%ux7X!xr=pL8AeW`fsSjJ|E@{`i;Mm;KY*NQMr8aG_lSsIFVHu9ew*wHT58NBY<G<6E;MEMoe`(08>AS3c?Cm3Vw+l>oe;TE8M7x=T$5GUK=csx`-4Anc|C>zZ|y%xJ7I?xT1iS&Ksj}FvPlKWCH-4K_)1U__wq?7GplT1|p;ow}!s_KVw3&v&OL>HFswtILi#03r*+QjR1TA4e+~Eq$_2MmfA>|m3(+%{+QYmpv+Q%{j@l`z|Dgyw6KSskUl;FIocV-gHr6(3Ef%EXIi5CV)JFP0~cTZ6P#xCDG2k+JCZY9Dn&#?rgGLtit@~%k(bn>rk4#zT}*Q;%mV31(UKk<u1obT2|CMQQM`fySeP;p_=oHPUg{I*7LQ`2J^e+6Y4`k&H)hx>9R)&z!%13!x1t@~#8E?T=iZJ%8)W=}q9pE&TBo>>sMiuOg;Fm%Zf#9r;69|KqL6Akm?V6W{g<tp<a`VtpPxwUk+Lg@KY$;MErAn$@=D>5U!}OupJOdZs`*jmP%<lqV3Dwh7@VJ-p<NxEv@C_4;$_rQ^OWU@pki*KVIKU+)c8E}Nrru&eYajE$R<n-RnVgIWaFtICjm0Rd|i?tX0|UAI?<?J3l_^$rh@!J-Bi5y#}6%9iT{aYjsCc}O$J9qn^0g}_dGU*p1L{Kr`K3tO4krsjxI<f8KbH_e!lu`n6b)dy?fL!eX@}H9+ef~qtc}uLLQ6#gsk5foO!oxsf?#*Ca}n=2kzTEKk6tHBHJ9X3PwH0L|Y+3`Ipbf@O^WDcwq~xw@2!0VHS|N9!7r#Cqi*O0x{xoFdA`Mc$x)Z&>7Gouv{Y0nZBxdaNHGxl*yoxR7OC1R?Ps^p|pn!GX`!KvQu)wrDYVi?EA;Cr5%*q+L$~hXBF9&lv`9h_f|NH9WBZMCnBN~s_>w20-<c7afF61sn1sx;AaBe&+#}`0~~UEiPA%%PtuY!@O%)fsQKAg5ZbwJz2|Rczc4&k13Ajp<__bH)~x~FwN1x_mkc#}i&mF2DUg0zE{c-~qo4%8OAd)94Q<IODf}QmUZMF+LW9p~=i=^jY!j_<dY}oE1G67LHuIyLHN~ZF7*Ms6=swcIh(g8ntWe>Dv9rNWTuC0enMZ3Y>STr^Vbg$zl2D+yx}@}#hr?qMe%>PCB8w+q%a0KYF=y0I^NqCWs)}7%*Q`9Qo(F(A>qe|GD@Q5^ZInv4j38LC#c(gM;&v!Ai_oqe;Wu;&L&?3NuV*0yNfTwM%#9ik!0^$Ag#CYPN*xv1won4`;x-K6`0+1hiuVxkr|xjS2E)#2la+-aQe`+)v^?^XzQe6;^5(cA0lfeoDMEf|IVdXEA)|Z;&e_V5E03pMNJ2vDz;@ZpTtcwBFdU#IA5z!Njt6gtC*s5Xas6HmQ3<z62b}BXERignQMt>QzRNIBXEC(_Yzzli;dJE&A4Q95&qn(vE-q`V3Rh~tY|eeTH<{QI-$-R~b?4&2UdsLIjdkOdF*O1J&+Ak03Hf6at0#@?G608FRkUu#QRV>y^z$4WXc@T&{<=<Ru{#4!RRY@eCq}|JvPt1*mHsS#_uQXW_LfuWxN5S-2{A)Ftz^q6a-O(e-;s&MS?`Msy-2b&-F;Oy#idyxY}i_29oC=+P&SBtOMRylP5!H<dklNt;fC}rHCQX9o2w<HxGd>m2SLybJ=Rm2fkccE1ToHHeu0=P6c%UK?D((zdph>!&bI=4`eq$onL5w}6^6tZ^fV)O7CMsT6=3gjYlf@iC#5Xnb^7Gk#1su1<%Fz&u1|Vh4`pQ!y)fMS<1O5{OXKs<HK#<s>qT^89x>}~ok0wuqy})Vm`Ynu6acMbIc-^ZT>i3Oxl?R8jnK@|a~7Lz1CbG|P=n~v*!DI@oEt8`&;Ru68FY_;@RZrNfett~L?D`jdoab_so>gY0Wp;=%B=EV;Pk!Y3&fx219$2akCdvE<}yT%zraY&K5FoGg1ys`<}W*PZ=1kuSrhvD;^eERiVzY#4T1kr;$-f23Vm=0-pIx9+hA-+4V2a@qSL5WyN3e(1sGPP^NTGMwt6Xh11O)zq#Unq2YAvyUEyBW*Ve^>;6|F{4rSj}rJ;d=z66wNANtykBWTKH#V1Ly>9j}OnA0=grVMn4K~5wn`jR)JH6`{GGc%v8gxH}b0=OI!-=J!M*i3=`?mfSt#m7t9Y*x$yl>nG(nm2FsM3yXq(hN*n)8_;~%_ma|5%S>epu*^FxjbF8HR&<}AcjM2E&AcG-P{(U-F#0n3OAk7_~qTXv8DA#fi=avZ0&2|^k-k?4xz&6AL%WaNS~VTr-e~uyL$F~)@lR)0X^-FThs63H5ilPaWPR}2a{(Q>N=!ElEJ_2SbNKivo)h{0C0}Qio*JBU<jHXhC9NPxOM<P%Mf&fL9>YZLO_Fl4~+}kABWl^<tJew@ZZwTNd028aU&1$QE;@e`?I%obG*Et=j@~Tk4Y(#Wsznd+wbf&*^=)6q?GEekkT!hvJUCoGh#Osr?<Zd*r*ySV7nkhSd@nz5_w9@(Zf;U>)9IE08G+DaX!5MLGnXKKv@Am3Vp*?{%}f`<=+MtvB!=4`|-YB$twyWp>sAsSA&+Szek-PGZiiS-51S!CmzUZ2v)@+3G2TnSVINV{o)abpvEZ^3xwM&f(H`*o-M-cG7O!-2-J+A)c-?c*lz`E#P0rnV;UaMI6a`ibG!JkBs*&Gg;`U(mk@wgl~Vhby`5L^UwlD#%DfZn463@U?2)>lIN4&B^+ibR1C2iu^UrEY7RzeK4<tO8-n$N#Tx%IK<EI9$Bqa6Gn;6A;*k8MLu~b={?N;apL8aj$jPHbc6*fr8nD)4JpQ;e(Q7DAdFCNy%c#|<(U@-xUU>}_riMXUi4MEfL)gzPn5842WX9@Y-dwmn+j^<r0HsZsU!V_Rov2CvWLE=$tn&rv-j-WsRL1w~jRy;Atzd;i50UeK;eSMM*AS6s&0PP|l1flZPj^>q|&Kuu~CO@qY0;5V?I<^(bgLk8XL7reUuvPrm&Wx0t^#hGSF9HO*Nym8Bx&Cg`T2pV+;WGq)(s@O`CvI`MSv|$wS!iltsixL99!|0^@32cAVoKVg)H=|sH!{!nqgke0e!%_ycw|HlW0bx;MmyD?Ky>^>oUpH-IDJ)0Nt+l2Xiu~c91nBON>o;(<I|kh*H#ydQQ1clbiIX^KP7FE<V-u_^UXKw=Y9#58X8c&@m^qO9b*rRq|T;|@ARmY5r&~Z#|u9M@9(Q|J+>`~ig$}ba7HSOYDhK+7t*R7>IN;yp6N!&U_Q8vzlLs5S7DTTfJFbQA}+N)&`(z(l~zHOzam`iOXV#l+UY)g2f=1hG>+bhTHxh|DpUtzDBWF%B_mggmMW?Fqe^QEd&6z%`!gLqb((u^BQ6GT-o$li%-+Lo;yMaif#sC%CN4IJurYDBKXkc8f$~j>AarQJd}u4l=Dj$qrTKx;A_?%8vlihlE9NM4!;#`aEPWzlGp5iC25P*&4U?rv$hQ`P#e9xwBLEV062kuCaVNGfR{yJhHso8pp{#F>NX68$K4HY#P%!D9IGQ54hlIbg2>$cA?3U8WNfDm#QqC)4!VFydg*j7hwbNE1D@q{j80GH}-*;u6VD1cEBTKf!uUW?CRw+R&>ZGj@kMJI^Jk$XtmfE}{CI5uT-;^txHU3#cC2)rpY?bj+tL_k$mw!ZrJ?wgQwSrn@9W3JW4L5wAhy+UB!qYE4cYjet_I*8)2DE|8C}AvS#}JZHjk5{Wqh>lLuHeY8FUR;lxWV&)bOA-@psP^F@Rojm!@Iui<XioQ2s1Y;oL~bTdb(Fw4t|rdXDhUMQunuiJl2+Jnm;<dh*mYk;JASCk|r!`-E!5n-6_mLTkhU~ZgrF(&6vP$&;$l?5>UdJzSkd3XNn9`dmZu0GErqvd50hf8ow1@n|PLFA%G8cj>6&%6ZKh-1+^6=T9~igWX*JB7r?Jq9>_+;iQ@T4MfFKtAAUwCZQQJo`KpYd3ieiiGFp0e#k4uV*)jynBtM7ukP@R4wHTq1wn5EUN)>?nuqTh)5&BnGIW~8=KX+QLeqPs;&CyTUODsN*F|InQt{j{cGgqr@ZfG-;=4{-0pJVNg=zte+BQ&dF7|C`Ee-^p|r5_zp(R29=p?^GA!lV%Kt_a8<5hKJ%69zVs!=fp5?i2WQ@RyPqBN%vP8L8e&ks+3qPVLNfMVT6fcEvGgtfh^Bo_c{3)S*oxn|E3uwXk!gIYXOau&Y&(mihg<un<M@;W6a>SSfth4BmkxULBpXYb4)PikjS&2Dck(@P}H+O!z`IoIKJ}1de%JzTnt{_!Lp(x*7WG5WHFh;ne*XsazSu46|ltGs_L^??R+^amR^Waw+-K=|U!K_+<N3DEe~`eGW}Suq3gJ5wOu!OKt%us^$;kWOnBtd!4BqeF*gs2Fwn8ToDcO>+BHQ;`s;(;=lefgzp3@6hg)F$Y&~7GcK{>UJ!Z)lc8(5S5IAwhE=G~6hcWD2**l{^BWGacH8L-wnG$zvFAwg0`87%hCj2+jysJqj*ItL!)xA$M;Cd<>Rf{H+(Ip~VOxZPmh_j!OdHt?twwy#x?>4U_oQi=b@gB<x&1Pw^Wt+RNf6RLtM3iiYcs9bL1OI2oHZ@K7>SYXfqK^=7JTd%g_kZ&=Bsz+EQO@ACoehF&G|2Y@w7G1iT75w(sncvoG@hSJNva1Q1o$ApIAXV0U(lXt09Z*N{Fqf-0V-JJI=E2-dDQ9gg{;Iy}#^3(8id3jyn3sB-!Xln0*!qA!i@cJK5PM?w#2_2frE4@0F-oyHx(;H=PgSK7!bwLr0W51v6iQutFo4B`^GVFyY^^|7?GN|JZ*8118pR{fA2Ra=+Gpb)&EU){1{JAk~|t2>~(yD>_3WAk>Z~Q~U4s+%p6=Bx_%UF29#~@~Uri{r`|J_5bsoct8h73i67Mb;Z=w|F2FPiVe)=|7SS)|M5$8{uA#}KmQpfewGRuz5)3t$VQfIyrlMRrR1C;meYTJhlmNne632*oU~qveN!n>eit`??nh*=6LWt=`_J;P^&k62I@1!3r}NaBF5>y$X|w{u(i+crWpG>x90v{|-MilR%;FdSi<#||QNHe>-vElg_@S)-MU*M9**yd|Wlnd^!XtM=RuQ1ZT={%1AQqp+Rkh7(2EnpM(sz-I4$}R&wfxU;Wda4bPEe#m+dV^M1!`(^6L+C&Z)m@m#af3BASINUnRWD>^-WKLwyk}wNb&Hktoh%JA}(=eXC@>3psF~zJIHG(XalDA{-cdXYZSv*@t62do6Qi&h**&5_v)pG1U;4_GeLidD>LD@{#t0$8b!!Ikgov|XF<$^9O#}}mTS1q8vwi*-2hP{<N{Di)F^BI!{tAJA8u&KEcktq>M9)|Xb8@kI*y}<V}OQ%P*Dcyi6m-rfjQXABU%=P4C<{-7rny~x<pNC3h0T~ke=TWBKSt4_YK^Lyo&S4e9egpNdKUd0NG^?@rsjUN{c!=gdn<p3;ySW|NOyZs_=}$8yF^)#zV+k13YYpSXVIoQ=X{Pl)f@GH6^zm@G2jBl9)#B<tGZ?mPkx2nNVCqc{aDeT|XyPF1PIv{q-2VwbuYtuX%1|#U%l)l%h=na{NE&!kw^z-0%mAiDecyWwFNA$PQU?$w`EOYTI}xkTt!XW!Xs-Y!|@JB_T?Bvfnaq#8`E*(u}wg10DwA!A&|@lOO1Zl^|OOrI;Pm6%@ag6uA%?R2f6S6(@XB<R*YMOJn$ej3rts5dzOV=;{YX<eGJk!Q<0RMnFR|ihDx|49QXKxa`I>vdZeJdbgsCI|5UW?lJ79E0DxdBUB$S2q{7NL|au$Bp%bvQYC~<Wtb+(=!yPvz<)(G?);Y?+gKd{qOGd}zhiCJ9!}M8bkI%Uf_8nvjO)>#6T+H|#`=xnFdTRyA(vTyu8Bj?&(@W}I!$7M-aJ}!@&XV(0{Gslgs6=ZQ^pkrcm9Bpx0NxD^*t=Sj;`B6RviH~XR3zU*&7)W8&pPXm8fVvC$yI-xq}CTimR`?lGHb<9vs59<rYDRryJ2jA2*~Z`Gu7nJK>dFFOYuo*CJx%SUd)HJT?K^>Ar<ZraSr{7qqT~!g)u3LzF_XQ?aP$RO!5;tS<`qeo#UolHKAy)?R!U3c4bOX&R~DllMZ8TI%(!EDTS5G0?+-vg%;S6Ji7*Zk@DaiCSDL6`r%_;z@46Lk*37K1H(I>v+kW;U|UcdL?JvI<VMFFzYEOZdze*baFBh9Xso!Sxh;W-lf&PV)0wzDoa00fV=BFtM1*`8zZ(o0Lox{yJgCqAO&bq31z%4%%|@0|9n3IlN|4VE?z&)_Z;%a1w91|L#snayz&ezYB3>o1GuhG8lkqb+`nFV_XdvH22Rn@4&J3@a1y?f?RMq#R9h!I`AOECTp{myoMK(!OrhPpjEYd<+e7{SpG`u!Wt@n}<1*~h2PcT2zP;kXnZbPY$uF%SA6{vqWkl|or%tQod4U<zu8jsj0?$?pU<vc8o<CfSlLUD-^lrr>e{acG&x1NtzVD2ph=?f@c<{>u#LCi37E}7q+tSvzwW!*v8>YOJWS7k(c}*j_FdIhw-TfRY%Y9j0MYO~a>M1!815UwYmgAr<F@U-kz@k@85ngxjoZW$04KU`qD9TV|HYZvZ0p3`@36Fr}jsg!dKW4xd<TIhsKHZxtU=UR|!T{q=V@t0Bk<OCTn@PAp1(?$5@K`qrPx%FY^hrhr!Mf;{+UK1#=SG&36}`z99HHLgF*OhjW0`8bw;5t404EDUo^KYy^rJh&t8`MX{0q=>-1S=SiH;gtzrw&^)kEi2o;#48aP)1^Wi#UJi%79ibviPUY@`}pJ=$Zd#P(I_9dA94EXk>E70$*yw|0&i(Bo5%_aEeI-mP7VcOynRU!gz|%-YKQI0_W_UW;r2B3r`f*CZlO8rbS9W7`TvTy>V&W0SyK{s<&tXdri-(Oim+i?=@h@A)WLypPeoH@F208acj)<aqC26LjO1(1c)fs1aFq_-HFgG<vio%yNmqEq1h(K-nXUlC^bTo~A1FuRMfgpYzVIj)+oCtOXhdAt59i<d`RAqAKFWoVgzheE-vY49Jm6v7p;djzdDTbGS7{k&qv;C77U=Nz!nYjND5`kd6S2Aq`aT29I++<+BQ|Nd!b$;oE4@B@J%>w#yZ^4o)`<<uzX$TSJ>SnZP1m05szjnVAd0z`SSsTeO3TETd=s8~fN@_caO2fNXUUSGnl$#BT^;tzGEsKfE>GX|(tya1TX%!-jaG4~2)s;0qs!su6^<a8tC~;>_{}bGH`s4j(6|Ze4ZghzywZ4wXH%YCKC8s%XoUHxb|z$tSkQC$eH8;Sa>@GxWGX9f(7HfsCKIdw(5iDGf@Tb1iIO>(5H&1!SNZtH`B7u0@&l;mzLP&(CI>^3kCQ511(28TfnB9|~bV)Q{UQRQ<&KXVC;wHb6TD;f6w`b*n2P8Gq)+PE?*A-h<3?6sJkTatMi#7S!D86qCWJ_H|<*%&4S|dOH@?oJOK#BJ%9e)G}nl$>=SrvYV^G>Q{Q82B)QzRA{{xwsGJXD0%=TsKxe=6Z~ln_^btVryW@Lyo64JszGlw;2yOh*`g0g%!Lze;b#7hIo=3F-FYNTkn2(!jD-`XEIoor8?ZM09cc#UH5R?-_=H;k{SV}*tY$OHX~POyc>VgHk@d+DJxaURQX3ag*z0|&1;($@jXEFwn6&lOvv05C)zmBV`xf2UhPXxGr63Q}=T0%b9`42f0mkKSA$8%eAKmMGV<a+GB*)#QWq<`S>(iS|k`U(t$Hfn80gf2-Juj;_tL^&F1clbk$XO#hu%GQXC)~Dna5=JpM_H`x6v;8LtENkcX1mC@w|0IzGAQ;gP`o&H;>n(8f2CzvCb0GonDQN~G?9~{IL!V<o+3xQKn`&#T=vr=g|xk|uO(7blwj)Z{nE;cAbu6Z79h=zkbX9ENadd<Y86V-bHpF3`Byr!M#k!Ss@$Y>_o>w8I9B%&fvXW=ZkdzIP&4iv$31zYE!-g*!^CxG?@-n8^XiN-bc-*+ya4p?jHU7YZRr@a$|q{UH_GOF^N1$1Tn3zhM7byhmgJdiSsy+eRrpYQY`)m3%}mT1+Q>dLdm~~+sb~;{Wl9DVEaz*MBxa}y_cf13%)QHW=L^-SG`wmvil;F9))8J^B=a0qr})qdE@wC6By|K3$L<179gxL^*E5X;1>-TKngc&sEh;oXI!#;wZj~P9_}MsPZX{{R!~Iu%3Lr@25F68qh~lj%O4yTx7}(1=4;(NNW4SwkNr%mX8^`?3<3M6oi$WA4M8CLJTB%LlG;#oUjc%87O8RT_@s)?8g)sX~m)in)OBSmyStjJvGt@WYgHOZsvyIN<UH&OEr4xFlsWpQ_4R5zE%HibH6;D#J&URNKy&+0)Cb6y>Uq~M2)kNzF)5^@H!L>YHze&uq{iz*J?%r9V7!!<`KNA<?;lEjrD|@$rLRAY378cSz@zp`@?=U<PV1$^4;(8kLdI?uv!&)V(Cf~v;B?{yP#t(Z5H?B#<g|+;TL=-P84KuH4G+WIDv0~iAHIpVjprN8RX4N{}rMQ0|q*)Rf{*6aboZ7?cJe=(*#AEUO?(#%@nE2Vni6JK=Yyn>hZO6$Crt!3v@!v^0hr6HTC)y|6!Cl$|Sy2j5BpFdPg_Z4b3B?gGn+gmpp*Yi#h<x*OF+-;-z#<w=M`u6OL1&cpVow8fFdq)IF@vuepd*(9aI73&MCX_B&^Uw-JeGo4{xAcRB|cwjQ_7XEVAP}~_vq+jWY<tnf!4G(b~)pk7FSy=X@(Nn&2<F#&^MjOoAl*AG)&AT<q^K6pvB8i<McLj6(dE(=PtaOy$<{!i5JXDI!c@sO<xPHl?DhTqMc!=iE(<qiqK}w92QNJQ!z=sThz}jAlwY4Tk-l<p!SuJ+3jDC%I^t;*i1Gdq5bjn7iXGcnr}6M8uza9TLN-YiZjI54T$f|2B;kL5tueR?m-6hJRz(&=vNRg%<%nNl7B@erM<IVraO_P1AL6v7qMJHxjP5#NTGBF>`+|_1yR0vYx0znB(DoA%14SG>`vq1>_~N7$qQx{xT@>r!MO=HfG{yTVko1br6QgoTJwd#<m;MmtvcBfM}8r)0wt>XO%UCyP>AKGsqnM%#TGpK@(j7GmpU|Naxt-H@u?U}ph(~vs(%bJ-@@|)d{SzBP<?bPC>a;zQ_1i}p`6WiDQO)}UNoGIDLy5B)pKHzszf-NkMLzePoZ|lwS9nhp3$Ng*jRymC#j2`*cy+l;!~9u=>I|zJDgd-S8Z^H8^jP6jv-Y<o}t^7*%L?33g@Sr$Tfs??ikQ1y4U>tJFm+02!TmTNhD<<McoCDi_ZLy^!1&*I-$AP*Ftvll&55Y+y5KY0$aG)zu9tC^gf8jlH8a-CzoO3fkFLg8swB}hokV|HcrGntiZcFzs_wm+m?}eF|5{3@Q7&Ebgq^J`hk8vM@{JW>h1oc6Si#%b)>Bb4rr$-T~9gA6~9p7ZH#rqc8pbhK&S`|BX}pXUB1_FA+YgYy?d`2eKaYs8bYbD)>qqGgS=RUXwDHI9!=<Y*r_tH*}|Ox2KVqZV;x7=HPB0C@B(U`kKG4VflQf{(@Ty}vM#Eij;ULy6H>uT!(=vJ*d0?AVrw`h6g{bM8wd}88j=|1n}=(Jp+#K00Y<k>z&HDZ<f`=fhsI>q#ef8o&=^|_{{z<U0jPAE$1o&B)1#g)X>H>^0JMA*;6F-7Hf)~XJqo8EsgVJ#v?wGR`Ir`6`~*4b>#gD*XdDqY{hHEP6Q6~0V#{&7l5-sBfsj@OfZ6JUTqG}Y9sAFau~~f$AEXfvaJoeH6=^TSmB`;4v4nPp7zG%Q`?zmxIGeujYBQB!S8hEXMU)+VA1%`RnF)6p)}c0Dy3Ipa*2snzAj3OPlvVtXNc>q?pe)@t1S<c%&<}*eBz{jC8LPowh=`tepc}f?8;^7Cw`{sp*m7yb(hx|63jPwP{%et4?sWwRcLMe(^9<GAP8<izx$#tF!{#kuk*)SS=-PX_<@jj&jjgp$<Af<XG2{3+GO}Rzc$bWF4^SPkCU~aw?rUJ54C<5O5m=wqI)N1DQ5(|sfA4}CJji5Y`E^p=i0X^`#IW5(V1bcNI?yiIA7-->xMhAZrR3*M+xvHXZ2d73@lL9=HBcXcrHJY3nUG6r;-q~(C?n8JB;nDTxEhsPXYhO+A&Sr%M?W_4>}cGO0PL|FCd*UD9xM|v>2al;E;x$yTui;&i`x?h3#p3i>3Q26mFJU%3I?SZ_OI9vZZlPcY)6Izk!woGo;kb{MCXp)ky8Ny5F-u?yghNBH(bamPxd!-2egaemYLKe0oo{+A?yD|UW<@Xf*S_$U5MbwpBp(%mpjw8If7!x1}FKGE~3|Ia}^-KCc)pQA2RG~ZZS2YLp0|mn%s27qH?P7GTV%*rzN~mMwMSCW!j9mNm~eiTz{DLlV}lo=0xf_7vhdrO_BQOyo(9WpnjU4u9KRYmO_d8R#VXhBbU22EE$V;mezUS#`8d#<se+Wxe?%M;prKaJ+nS3`2e10;vmfjb36ElmEHSFlV_1w2kT40m=LI8G35XU-4i%+OA!}heLAWUgWu5S1tVy(2mn_EP|Kwcbst2f<v*{05U$R39(BnphX4Bjix3u*s3BnA41r{}20_h@NLN{%VUhN6w4$n;*LaWd!(on5zAeHtO#`ai;s6~rwM)++zrS(i+~=H7bb+r@Bw)E!@vzL8LN|h>s=wqw$HtzKVXge1X;Gvw*Y23~xHf6BXi~od7g!-aq<#6{>@zBj>?5R+@GaqjdJVuRntM9H8sZ{;W#M&tH`|)iGq!4c4ihBEg~M(Q7t$XKk#$aVc67Y(1HEYf3_Enn1*FkQm~MWbAq}>S&^o3pYDA_h)hMm%kPqX>sbli3M;1gu*r%pVNkJ7b4#4VGF|@jSw8`PP@**iLzH{T_ap9+={)36nCT=F)4Vk#s4&izyUJUpKc@x$f*X=#)gz+HF5mbvjPxLkFF2^9NBCg~d@zidt(hM|Ht}5;gSw~7-ES~QyOjB_@I6=F5=6nBzyi9fNE5tk9fP0h%&n-3|KA5vHP$|MRi-q|t3Dhl+v`w0D79^swYT_$+{^)Yy#4FKX%VT952FwUSl<n|0l*Vj;leObAssFq-9~e0X3-6PS8=@~c*~l}{7uF<)qmXHzd)DhaST|oo3T?6`5w_y#nv&>5tpseb&I#JV(Na@|O@d~y2p*JyQ#Mu{iG)s8ZRDm7TtbfWE%fuAu!MVAOdlGi<M;~f#LUPa6AB8A3yOAx<f<lq32$6jHZ3jP&}|&+>1&I8Kj66Uy`=G4G*RZLEy|!sWM06nYtjF{OKz2dUB_a~iMzfW{x^x?lOal%*7s2^7htyvMX7hrqsJrFd&g4Y5yn6_k3(@w{9Q2w^6<fXzRb9Llw}wcd{t17IRb}k!i>K6&0^NPFccy$Kj900uW0Op>Wvu#lJMy7O&U-Dcf8l#!OH>XU8F^!eG+uEGtgo>L^%9GCrK73NBuI-NZu|b-!`k;D5V^M`CSIrz_sLTB6b`|Jv_YIG(tD?!k9Q4q@HlBsBy&A8j~x_2yVWDUE)pz`*i&yDZgN9UWI%S8j8<)<zF7VzbDT%P2{xy+EHqD%G(+0!Y?HVIizk7j>3jZoK1N*$aa<O;i30G?_31ZIQ~cWzNGm%a`D_95)eXg!!ohDWX0-DU2m1v7nOWiXi>ru5J5D+BvkZwdg%|Aq;kCLtv#sV&{35TBmb@H$^(kf$ScC45V4TLnvw+ZlqFs?N3F(?Y3e@NmWcG8#!fa{^(j<$o5Hy<b6e)z46$nhJ<`Mk4B!oGfXLLF&+_^_5e;-R?@UgBfq}S+PnRMEh4Wq_Im1~_D!Y<h1!E%E1k|4!zbqcQ?jY*-dQIV)a2Y083MSa{;9Yg~b5k2Xh&b!=C06mAB)NNbNx$voqC{q^9+bf(?;I^nk!2_(oT_)|p*u8di>NLq6g^;Vgbc5!9Q1%Eo6&wQ9UzUYCyX$XYBmPc-#%*<fC$~=MlgH^z2Xy@k~}w#Af(P-1q}|*C`uUDo=o+f_0QuP*6<{L8Qu9T@pLb1sAk2h>nTN(9`J(@ujvGGQ%LZKSvNWSNTSvS`Q5P!Y6RLEum;_2JkQf5Kv`*uL;!8|jr$E4Aa#4Fy+BVSlsGAKGtqs=lPu0k0I-8>pgj&H@R=1Hl!Cj(?Lx6V;#bx3g{J)yJjP&8*TpyDHarb`3X81|-d=V0rV(q=WHV^#*+~!&d;_Y-c~ukzGlE&36`PGRh*BqAe1~yGkmueGPqIPwaj)j0lsf!0<gNe*O58GZINQ@{+tIdV^{!*ty|EK=+9g8DiAuuV@?`yEZ(WJ7_sJp3D@Y)gAP=F?K)u~fT-7if7frbhV(U^$ytUf{FDl_LfSRP<c4U|}1tDIkS%t7<y(<k|Z;XU_U&n?-t>4a+*)1k-=4YDpjT!E(9M<X*`Js_-@W$NPxDj|Vh<L5pz!qdR>T-^SUJ&X$6sBf`Qx_*2<D`FZ_6SoVdIqG=iL@}X=Qhxd2?C(sJwpY=&bwt{4KMsR+>^?{P7H+}!3g-L?ta*5k(#7712HI}{n~0!``PN>AdH8?E(F_%Wqr!$dCkG4R06>hL}e@~xjB2!82q9qkklp_`L1{`#(xl+<u5KZd&fRaYDj7LB)V^1860TpteU@Y>Pq~6)-Rph<r1C;FUBk4QXSQD^_N>GmXax-x@a&ZM!h|m$U%S%V0R?Bo|}>vfQ?{M*x4W<k)?pmW)cnaZq759$;fpM`5vIZLKD^GM$;tg@8_Hf-f{<#Hntej`^|dB`YEv;FX)*}Y~iS%?8}3s04MBnl!_A%lT60Li@_>SW#Bi3TyXV`t&!BfTnJ-aZ)1_TQYr6MB57$y5`B%7qP7xMR%Ou$d*?h^PiJN$PqCAe9CA;V1{3BZ{4v6~croS|`lNII=JrXtoReKQh#j?o?3d_k0y6@`WBX~8e>L`-3-Lax3kcKOw~>#8+X@ZZm)59*lqQOfOB26B&#czQt;}JV7WBCTfS%jZ;bsie?(HH>8lxWPXeYwF5XZ|xEzIhSers(4J8c&!p&{}B?y-S+#pg=WWP0TgMo73UiyHV?9^aM0wwS=>s0a3cpuXb6+aEVVzjM*7=5h}`uKU32&YlsrMV8l9)8s`nuPwmJR22jL<!oXzuO*l2#`?EhFocwzr=wg^Oiz>Scu@$W_M9eHeeqm~DbjUfKJUE<K&WoJDa`XNzeeblxKFgk2u6blE&vR2C&p}5m2G~7#Bx0P{#D7^#mmBW9e@D%#w`^Py-9(A@+Z`!XBkRByH)}cp+eMYg$6{9HAt;MJ&af@O>3ik27sL%A!k>wb-Q;JFt0Xym5ex-oBfCtt?omPYEkBA@K1wekhDhFi)5pG6F+XxS~4U&ptAr24(u$sT5~iK{l>=={x)<qnNJF#PpeKv53o$86OwNDfCC`SEkD<ns$XN8Vl%T@Xf{bt6HGkH5lmdDIttdh;0Qjizhk(BCe9*T2K64H6WG@zU<aWx_Oid*sKJoi9YjkeXm@Btw$>YfbV|;cwZu`!shYn#<{q{ICNCkN^O^BOF|BQG{Z4X*6|*?lvK4Y2gF*^@Q!=ctwBkZ;G2E=Q;7nQd%IqbYg&rG>?EiPvnl>0GoNdWGmYSxocT$%S2AI?=nbuyq+v<26YP9|t(0Tb-9Fe><85R`gqz<^vaMF!O(v=musNHN)Ma4*)b){><d!7)n_Cd@z`gzLC@{Cw~K@sJUU*MtZxFn|nIc4AlS@Mx0{&}avCJH*Cu&V?JA%Uziut9+ORtAwg6fZmO7Gj)39>BnU{;o`X&D9icatxGeFv*)xl>(a+J3<><S!D~&J7VsJ)KymuTSuD`H;H>-Xn=8R{j2@7k@ojS+b}ST8^Qw<Kd^nn%{39LQ(^4JPC^Kck;{1YXOh>%NRMf}#GKd#(@nHBWT|}11|a-*M)J=6Uc6~lk^Cm&;Y$jZ$cHJOhPk^pzuR)%xs9aU7_&$c!`XOj`*YcRm`Eey2J@B%T@c-+8w%x@e@0*GIldHQ!{#OEZ@B$ie^o!=fWUpDY@>`g8R6Tuo94x#913p~#xfUZx8!n!$m|AcP$^dY$7ux!wmc`dEFQW^Dx;wVNu(!eHR7~tcJ+#bO>~5Lmr#Xv$>Hr$n<*yndb=TEsW|)#+WBgYJWBd+-9K@fKWdn^#apNd@)V%y@RJ!KYxeIQ?5(SoO9R&Vj_S8m#)XNmFtlmHPhPQz$WN1H1Zp%?{N(n}@QG#3SunNFlLVG%`<Xq!zV<<L32eMr73WoyEDpXLql))GEqmP1_OXYTumTXt7lw20f#Ttzr#Vv{N6NxMqXY1}t)lgriE}BRb=du?9K-HLTLpjzEt8h=;c4qJncRYj#d|mH@zfLIWz6RGvtC;_Mws0;U*N<YMB%)9!i!rfd}vEW3zN+xcInFuus#t_XQbnanH{%dg|p|~l0r1@a<eFoz_0GhrxZK)LNUyKKk5GhmFZ!hf$(;iyWbU++l2MOFi)wdFdi7c4AhIq17d(~#TJv>bjmU#=JVs-z}PCL`r8Rc(&}JtfXHPwezbmk%A@K;NEo^5>Dcb8w-zj?sdqNPCL*GZu2ww*&zc2=^ZRWt^#E{F&&Gkd&v|mq)si%7M@l4p2-fcE9x?^pe9e%{)&8$gUVT~e;%G5l@v}JdU0mjXi;Bfu94pvx-7JoS6Y>w!)#0ba{X=x?!%V%D;%g|r8pE~>Ul+C_A>jTSO-3H+QibFfW?jGFJbN5b-Li)nE?gDUg2O!Mx_A`+Ou6UJY_2Z_OH)gTUb?1U>h!862s8l$Q*>*E70G@mM1Y_d7H3;I-eWdQ34jv}2--AN4nUi*qd&U|Y+~p|E!zt4BT3VbC?N^B+=vPT4c@2;Rfjaaxlz1$bi0ORl#Aup*m}8;U5*yYbC9UA<6FKZD$}G0twq{=sB`t;P><~n%_u3y+N$6oPYlGZ6MC%o5*G(z4+ZF*U#~T}kj*~uVfx@zdr$Z(K~~Q^QI>5l$i0J_DMt8P%4CC6HYt{XsWgU6w`h<L`&5_ByYEvO%tc&ZM32tI3o_{&e~;m~PQ?0-B6jYrAs5W0T1@E@3Cu+f@{?JDfj$=%o<7pUX{{)zLw4RHz2qQUVn%TeA+z&xM;WJw-Ept2(!uUfbxnzl;errX3ozI~qRWer%E8y;p<@L&N=_tYq2cA!Aq4gWqo(KT;nEGgXupo;J<HJXdA+er`kyEfQ=5<2omRpq`3k#WIHBj+qlu+%kmsCWU%z4OHCwGZ7l}*JH*7vOKe?s!vMqWi_THNYB>zx5T7i|A5mjgH_R;zo^LdmNvj64&*zOPk?ch>s*v{OKb+$a^w@=q#9)OA%zG7>EYeRWL*o7t#M?la~ym>Ov5sHT8b81i*ZVWWhO$9-nU{#!L{cp`8L!G!mBlHnYzyULf{%bZ0F}Bo44SywigJJgZ%`*qDn=|61##B{T^pI{m0dllL6>+P2-ni{a-l;Q=9~Xxhkj#s)WQt}do6MW22M$vw<dRES*w6h~&QEw<IPDjJXfA$HMxH$~_bm%>A{<jQz9Z>II!cW>ZcbY0eT>_$3)6{9GN|%@qafQ5(aqGYPaey2h)Bs`Vzt5p%~*LPARG|4lkmv<zA8yj+Y<~F6KT~3ljR`*>$9E6thsgfog%;DY9#nz;YeIT23^+|+Akr8Ldwd=YvIEU72A+6QIK?>%+|Rr#n>I3_XnNDo3`JyMI}5+u4#)$l7$*Ne=wl+2Q2(IT8GmB@mvQtJQY`m42lb$fRE`{HEo)N$%t9bTazqrG?tD@6z@6%e(|yB7a>!_%$vK(q6vLWPmoF&JShavK*{>24-$yjkLUNo!NHkaf`_tY=@*-S8Zfjf*r;>Bq6E!pW0Mri26ZW9*tN{wC{uv`3-)YeHAS7`U8(RA3;rZF*8eKO$Clz1QHn-==7QLaw7{TePio;)Q5)Hp9tOT}>XgA0h_lkBKu%8sxn-Yor|pwVi1qRXHF5Y16gUe}@l_7VoScD#=tw}H)mhVk29^^&NQ*s}%u1TmtnLUX*#R9foG284h2*=ODP=?CON@`A>T@~rcw}d6U)JV~NJI08Z~^|0mxd6pEGp{;4-K3??M}vQ_=s^Fa5pC*D}qhtlx-Yxk&+v?hdMt#jWh=OhWdrXy+ER1HIbL#bT~Qxg^eE#E&(c9z!LiTdcey@T2=-9JiCtx`C6X`7XW~bo!)XYCR~!3^+4i#4TjG~CqFM6WUm983$j13b2|G1Q~~v5L72|Bd6FEO5sWSoW&fX}H7YGWnvm9}#u;-sBPA=Jbv3eUx)sN%(;$dB?wG>r+e_d{O2%?S^LpqFBqufriSntH#?REK<spuf|D)@=S`1A8xxRT(kcshX=l07$$*HA&xCkjiq*?By41TlFS??eQAscN?zZYQJ3YroWw0glyQJHpM!-9lvI#r5UqTz}ktSqhppGGIhn85_r<+&FIE(ncxj^P~ho;e!-;k&}^3*Fg1MJ#7tEZDPA?ZKU_A=qT#Sac$jytJ(mFBk2y&?k{prNr1pr0Lx|_-BE9K;+ww(_(yZ5@#~)*T^hSShpF*gHWhYyoH%2Gj=2q3@Eaz*w0WlS5w*m!t+tpCn`_%NX4##7#Aro+r7bxv`(gok%clwcx)lEScpC+6iGcY@N}lDl5;9@A+uSPE~_52LVeGD_d?i}omb4}K32mPDsyO{8YTVsARRekx1f|WcpnOYp_v^?5?li0x_In!MFM--o!u-2yT8R6{RAb`f_Jh)39RdO<JOESPaKLoo0#}WM7wP1k+>F4LMjDdE}VHK<kO4HmX4sExS!NZ`l>PDaC!wGWvu|1xMM^?Yq(qlQW3AXGyI$_c@Jb!g<2O}Ywj8qeCaMnH$=HWI0wRCt<3pvDYzM{KUp?Pg8ngrkD(b1@!+o!;#j#?rvR5QjtcL6Ae3QrM|{Dh=632*HAEf~I2UN@WE80F{L7EMtnQ^tdw%V4VZdO)pzt7}sDcQ?$k_ts<d7wI<&ax>gq-VqY(V!5IMIQD69lO;$_`PZik=d~EQLD>gO*~F<H-Em>0>Q0{}1v2$C;PKPFt-*eq&_{(kdm9y;`B!&wV4m$htXj;Bk-F!dA>zIwUqQ2|zh`XuP(>rVTB0$chQtt+l{CAg^&W$cNq(?Otdhp6n3bbXd^Sa{bk`-N=mU$%|+qHK%4<rQrdZASPmH3>+Cog#~}N1M3>r&!tirZ{#pvyipjV%N6DwyNu`gSCJLud0uK-OcMXg1!P$qmq9o+>+P3ONMf2+!d{9PV?%!ESE4irg}Z@H=K6Alb$9I^f4;V_r49YIu8tnn4rB&x`L}zv^TTf3%rz;-48rfVbPvhwKuyM}A8(qM18ZKB*ZV+EI^_PlH<z*(LndrpVZss26-_)a4Wn&y4sVGYosF+g+VPYa4nh_{HuiZvEktqsAXcN8c<`0o^AaOjo2T87;YrK5FWRfMhgUL0P}zMopQB=Q<47!*e>NVZk!iEy6C)zyv1bBM1O#^494#V&#+GRTt0@4-=)P94;yE+nWN>cP5iv@KmPo+CK#7Lv>;`VhB)h2Kc`sdJb}Gm7m;8?|wId+tzB$0#T?XeZpei`5q{8iKu~vn}WJW9$j`9+^9-Q0Q*vuO_0-4&z&qBU|yax7Gvy%eprD=jRl3`*&R^cXJc0o2Yu=B=U&M;>Jpd8oSJ#wr!OKS@-MOOp{>S-~+>xqxWv?$omw?jmSC>ltTL}*=(^bI@5dURHd?YU})_NVuS#YzsvA+}Fc8A+FIRKD69rKMJ(aZYP+iafslSy5Z}ZNI9j9w_z))r!l`+I?@36)G625yE^NG$zSQ^<q<g1PM}#wAnQ`tKFchWlNEtior#Ts!bv`k_)sZpwNP%MQSTZ#zSW&!o%Ic#TWl~MVov5CZdySj*Dk=9}UsV!>=(Z#VS_-p62b!`E1#Lv&B|#dN}agfPhRNZ2R#PC>`ly_@DzAG(%S%CaoxBlu@0!#6UV+0}Cfu))aEiDSUwNAzX}^(1$lb$IY%de<#RHfkn~bpc!O}f{%v)Yl<bZH4F!`EYLv<AwiZ?ysD*CYPas}>uy)Y*mj&bk%%4CEg~mInT$O0A{Tb2p6dyvR;h>ieS%6?WbWXHloN(4QnkUGI63IjKu9WR6eaYtT4E)HUSsIG)R|jBispgxbYQul1eK(gHUad5NxzEzTAcsVUifOrXeSu4q}6#Oq`k_8_>DlAA@SJ>ijZBu#IZ*ex#A~7g$SPj4Wx_p=*stf&BM(+)>WrKk#c2O=M|gDdi!Pk<^5>TorFBj*bZEq9$vX#w;`(`w(!3V#fFr149Y}&<=(tca3uC!AvR8pS?1{jVq(9{nekRVcA*efX|^!fPY};b95-yz9cFjGmz);{{0j>65LpLW<%xsham8yD=^#8;xv@cS@W~9{4nY^w4&$UTW*AkXvlGzb8-Ey^Mo@3fEj+wS4k$KKM3PBM|Fb!Muoy;1l6~mxqmqY+S@?t%AN=|0X5iJ6rU{t1ceLvdeMM;G(DI@X@zngHfWzh=@*)!Ehl@;T#VBS>Jaw|dA>@wg&k3B#2x(^TY_uyx{Eo3jojI`vZ-ntbX8tZhe@HxP9p2v9Pae*7-^u>CkEAF0+(Y~;4PI`OL%?mB%~}?Wy#8Sw@evhbA>2b+Be&f7T1-5IT$@=BCTFF|fMzoDYT#k0QenkyeN37HSMYryDJhSrahUw~W*HPyKJ*m`U-E>DWOqigcnqr3k(w)y6a3fN41bWe`;yDTFyQA$)MqS8i7Mj3Yb(j$JmGMMgldX>LZsE+ur<IiocYR7qB4@01W2^L!D+>JG(efdh}0Y?Df6ETg_s04M7PhuzhP(wngS}KyCjqnjKhUu__V&_|A~K^_q;kYnK~k_rzM(Bk=GLxAyiH|ZSJ#0Xb;b_V}1kBc@3^cV+$1jk!LRlb7hCK0E)jQ@ZCldn_=2g4i0}u{gadOi>iE7{oDQJVq)E84ZlkbzBB{2&#%Qu0F>T(bX>Og{i8b^(`<5EFa9^hWtB}68d#*MM*FH_Mzce_U4_t073YX3>Y*)VnRiqw$#Toi_sWD}siW`io8-T;Pv|0(CSyzZnhlU@`J?7lVaeMktV6xOC7+>|@JIdDCF+mIfE=~eRkL2OQVA{MEOb;tT|M5t25QCHpQl19P7*C^gz8Iz^`y_c#;z-vv)ndn7HIMJ34u8_7`;9n=uv8bS2Wp--;zr#in+&d`3=IX=8&+Wob934Y|2er%#$#`dzp$N!jj7&XYNjk3lUIBl;{ZsNUazG-m2*fp8&#y|KkIW(v)$=gZVYoD=jm;Ky${lQzE}F{&4;m4tzfl9_emLs%!ZSX|Mz-E9ThE#|x!+PziB9;agT0EN-q_$>3G_arU}Fr2m^<PkYnm;^Fdnp-CTuw4S)*K|ByfkBT0mfl>OLcWZSIy*?@kh*@?e9|A<UkT19CI0%Oz5N&`xOCcH}i_zZ57~9sE&(cy6?AYc2?LYbYe3byDYJsri^-lAgZ<Ih}N?X+LKRoMwtmWXY_+F7Ade7-dNAz1$!r~I7QyA}!x5@{`U=BdZ>Y6#ELAv}FH4&If!^)-ME&6{3-Pa_`QrssYu^yE=+#-~c^m;1CB2c%cF+-)niztt#rS2{HiaNS^!G9z9JR!ItaM!K>5O#rS;h&(#d{xX6DIp_^&xJA4-L%`qN6%8YWzp2Ys(`H2$)NP~zbZ%os^R|}7}k*udgSYUs*&&-O~SWULsm49??JD?7TQ^ybTS_7bfoozDgw>mudC;_Go;$i5Sme$OH4WC0c(t0Lipfl(<)tgrbrOPdlzu;thXke`+J{4JyC-V$hciHtTy%q6_qfHcvoa=8Uf0P+u9x{o=T}JlSmDUsFVPfisoOfwA&n|6|+dW1yfuDrE7{ne?0;r(Wg<Bl8g$v^nQ}KL&w#Zw;_A2*iW1PS@PeY7Ftf?3(0gTY3Ix&9w~IN+QShRqnVX3XZrN<JYYjcFoxH(xSROP(Bo8>$rytTl*>Sh>xFc6J!b{i>cA*7_>Jl0VwN132(0|q@KJ&qF9`E>uT&h4Ue$LzyJ_8YrdG`0j;O_3nr1@I;utQ%mmJ^1c~A@F>G&K7W=^`=vRt@Gv|v@~eAxjyou#w#xD<WJ_%w>dN?Y1A99t{wD`3|jHu!Zu*3%|hFPcg))g4Embb~?y5sk&=RP==OfH_=f%;J7HhYls%yzM4I-4XyYu;OsD@wd%bf~*#X$ioP?d2m*u#T`X3km7#`tn>oOYCO4~?S?>x`WbsvNyxg`sgUuhn*cV3R)c6L0^uW|fRO)UrhP_UF%t)@F^>jISOVhG3JJ{Tv1f@>U_d3i;E{zZIs^@Or*%1^M6*gyTfU~g`kXJZ>1eEABw;Iuzf7u!CY(NKHOyr=UpZKJiWnZ;l+!d%HL9#JRt9>?>B(8C==mu3w_&eEUebt5a)!|-J(~@fLA4<O<~z3Xnn+f@+Mm!$RJutr&m&-PehI8oh(ER%w{BlHZEcH^f@~#oOFAzrD=r0b!&0!OGSdcw1-c7QM_ImY#Yz3f2mu__6drHB5j;MpFcJsBqyJ>>6n34MkOX~8ZUzpW#VDZLci|O$^Mi*$Jnv8`$Txset)hB93M+9`<@af&dUDitIrE&9GKkVntQ?`xaf>gYCE9n&kcV#Y!}#JEza5N&3Updi8)e>p<uOaDZ9)YTacN3~^l~vC-#q!7M?%`?f8+7YuNsXpb4R!~pG5UIcVaS9pg!&pq=E#=+kI~byDD)Y5`_H-2Xvdq3Ir#rNeW1T=FU;Wv~hsl5B8G*XqW+q>$E7jx-x7)-Ems@_%xmsdl8fjgsda8^mk)p=DeCbdbgAJK{0?xH@k@nB|pGjQ$u)7k^|dz@P%kZ-Tj}xCursD<U0Gvq{S-svj51^*I)iAP3u5fz*`VqL4mGF&+;Qdsrg=X@ds%Uy#9jW$OXwFM2i2Gp0Bf;THcMVYqO4>a*!im@Hp9ZaS3x_ob~~M96;vjhM6ZKijLFCMSGq!`0s6r%bZ$*;gnR&fNI6e&A7hN2r`uKeY(-q(9K=+JPqCanc*<I83?Gsn>L?LAyM*xechW7lf-AZ`~iC`!5cPTRWLvd*r)nT&InNFY0ohEeh|3NC4nRtwz@nu{B#VxJo5NSJKF-+o@}BIP5gkaa9ePk?omgeA!?MeOA#fb1_6Lg3&PDZa>ew_0)(^MEIG5G&TRrUp6TuwJ<usCM+09WioQ<>pXJsz(%P=VzbY7$Pe{XBGX|B$p4}({d)#9+XQne0Sx6xtsIS7<d>D!$w3-cXdm)>-B$b2uLnjYNMeavWqX=J)L{Q*Fu+&AALEhhhet^DP!CF(FLYg09AXF*3aMDV$bqoI6W1VuRTW++UA9ewx2qVV57?Y#53u&FTd=+#^g1mSWHOv?p#(&l?nX16dw+ReBhRK)Dcm@BDK})PX3@Yt0*aFj@q5rk2ZLd~y-|)!x3wna|f^;7t<fZ56z#y|F4|XFjo-yxtfpazzgu;LpWT2Y_TOOjw3MI#Xj|>c%ZW)mTl0p4EhT$um3?7Dj9298GKyZf7DCDAVS)k46eXpOlFeKKqGVG}Dp8`8AzvF$A&+_<RLm+fyp!$ieUfxP;?E-O3&=L%a0*UeL9iahJHhX>(j8A}<1~rXLqyvWBO0c4Fp%n;3MC?QGjZ8!R)G9v0P0J<tF@LHDQ3N81HmsNWgD^pLeCstV`mW+Wk^92knXq7rA5A{?{xI^EAewb&YP=dP6rx(xJ1(vqSj2PmVo~%>RFfWRfFruRZTKWK5s^v`K`$T=@*}L0xuyYlaTR>Bux&nxC{l$y^ybDN6OALIk;qU({?XWQiS)~gda;`oYk)ap>A_XipZ5?-F2B*GhZ2?MxjOJz{P5xy$g;x5vePJx50Qz4+f{CnePO9;hq%y6Bu)DB>tVM(6d`qHh{Fga9g>4tm`^|z2C0uh=x)9nhI{uBPsz~ta!93JTE&V{jxg%aYz3lo1P%@tW4#ch{*H2Vka^2yZtg#d=uXVO=Au3JB_`eAshGmFmYm4UO_Q4~e=kaaiRNM1is!V|N&#P9?t@!W5EjvIb{E{fg)V}gys$t514~@+E^1hbk2JMns{NpG?Y$@7JZ#!X!dYjDjwBpY39{i#I=XSv_@d)fh$N^Is{crMXN}#fu^EvhfPb1ul6Rqt;<55e95mn!NzxAW;JFVqxG+hbJQE?%kz+=la$y?wJ(5Go_oYo5Tyd;F4ws9R$#u`glDgu-4TEjS=X4|HUn+fu?QfyF>;;0E?2X-@g8Gvgt=V4AgT<t>_$mx6og@Rr*X**Q+)4|Z3SANd;uYobgK(e$8-9v2pjPT){fenVn0F>zY!`Wj=xGTl*`zu&QLOzeW?>OYpGnJ)9VW;mx~a@!PPJud<M!tDzx5!Kd+=Mp731b^>#z`IaK-J>rfTZdaCxFCk~|r$iNvG2K?6`C{ouS=Pl*qapyaT3SGIeAsa%hVq3FqCH3q3if2|EeC^jKp(cfDvg2lMIYfnF%Q1k3rS8de|N2imJXBUNU@iY(G<=IT?E3JN^FiiqC`;Cd`pvx!$>b)mh$0aoLeubK%WbV%hEe%ZZyAF(0*1c3QwDik(lhn^V#i<q8K?<e7%$o|Aa-`6p?}edesUMp9M6IB@8?3;V_?oLP?EklfE!F_-;kugodzNrCV~lhp0DAc}i_Xd71P_g*P9UiHU$Y}>lVj&zJn#2rRLrV;xm?Tmgy-&fNwf80<!rqjBVtcUJh36$*Kd<(!mPi0DitjW)wI6($tlTErA@V<p8;mH=ab_$<;tGT%yTVWCWN?PPbNsTc|ato|L&%5Sn8#anU6=la;C7%!iA?;#dJq>%rQy_*M8sBAF)e}8@5YsNnLVdL<j;i(o!?tXqsTyQgeXubHT#%axq>=@Dp1)b$ZSys*H@Uj85)<Ldu1G<xz1OI(hBDeC&%@VPzOY|BBuQ_ItT~ej8UT$fQ9t(ee?yL2itrZY}WE7_8sk1yF^T2NUl|ZVn%Ean(X+)}Odiv>e2h%21r(3LFVsTNmJ}8zSg%mZfO36@C=4?^h`i>j(n_D4W%8^3*{NVz(!H->S>5Kuy0)S;vaP8z7RepT{mZ;R^sF*UqeeaB6Z;<WH4Ao!~Xj#PCs&cFcZvVJ5`?O&nS5Dj)}UiHroC5z~Yw(NjSa>_tNM9}}yrPL+vlt~vzi^=#xk-*nD_5IlfAU6TV9qoVwepv5zDxj+4#{c6LLUnHoG6S%So$W8#eF#K%tF2zEdz^++Y1(>)rqR|pAX-w(IhEr(P5G$^A-gqG<_{nyQfVb7fqUS3N@YT=1xF8SfwIKjbZkhw~S1jz1^aJ#B1`R-n_tkgn;tUs{U103we;&>EUa@t*vU0S=giWdC<HLp{ciDJCD(5B0+XUKfoJd?Ts;$xt+vL9qi{S7Hy$xvux^nr(6(A?%)Kx>q4nnjm;)3hAui6Emx4X#;Fx2vtaC`7E2$u%2Jkpx1Mlz(x*_k7av}d80XzDsNo%&XN&rJz8G|OSe!USrV7O(@w2E7(hs6~Ccz|ws*Io09}?mUOfx|TIXI!XHDRurCx!7(@8f@O=oh^^4I+eNGaHEX2c8gZNVXa-pn2<@bSZlz}G#!OJi+cdc@i;r6@*^nhJ71b!81jnBnaB-;Mr#q$>;rI=SQw}zaRKzxrK?#S2(S#GZUkP@R{L4O`%BJv51OxmYycs{pqR&Ec@T2jWSYRJ)U)=9|5GpaV{}A>fpD+QERB=dl^Z-dV%dLuTPYo@w(F)3-81ldo11Od<j%YD$3#4A%YJ!=atgT1{1_tjPA?}WtW!YR&v<HYZ&ASqWHda=$B-`JccVmiOMZg?@N?NvvEO&QKe!i~i4^IMaprT?;cy$yGE(YlDKMFhxmPWdQKEiS&ld`NbSKUe7_Zw)F3eZ&xDmqts3%fWCB@ypR-F<4CRO!dyX4C@^epZueMntz-ZYscysw>0I;-R>!awz6B016XskE3+ti&i{lxc+8N4n^&H8ad>2pMTl+Z3bWqh~Jj|G+%(rC-acGS}~NheeA@c`*LBK)no*dew)xLe_FTW5hXD`{MIgZskiNp;|MX7lISAD$(5~bJU&QWgF8Xflb%T)ZP6nUd4o4V<TGzh9s1H7Ct3dc_7z#WiT$_-#A#K-aLM-XINmTk?RDaes$vV_b1)!~R>yL@^&2zjx6-0o6%Qbfiyv_5U5#A%DTI>2_P#L0jh4160ITW88Pv{NRAV}0<eaqUEF6lC<!9%ed4Y`DPUuBDiG}eXgZ>M2g9$PY>Ohs701h~BoQZQ>YfVp0C3;~CHc1b3F9pMwGc8|HFEo)ubVmjMM66sylwKcN3n@r!*<0_+U6fA>tY-K_f2DB9LSp2-JxBxTh3S_awcYGo7qwmH=v071tsEOnADvOUHMQNEONCCh0h0Vmo{xC$d^!JYuMVjkM7wVcA-=JGJat*j$<DViT<_lj<l<pu{RTK-`(@J4lJ-MOCtn}P;FvB+(06m`12K>lT~oiVJ|u-0y%F+rQI8I30rA5w=xk)b54EN`Tri^OUD7)wnkLCC0M8UdVS=bekv8GYg5YW#QGTX?^O+qvpgOVH%0uYKhzA#C7Q?^|Ow~Q%WmNC&Ca$+z5BR?}Uh8BVU2KZRy-(D9qX}8GZF~k#EreD${C3Y4_u{w3R1L#N#nvx48#(GH!P<2}y~gx{xDw`+`Url1!_IVt16tiiuK@9T<ja~ND1a$s8y8A=AAt7!OQEw~t<K}YG}{6c(b(RN2Reh0NOH>dk)%XDJMh}m)unr8*=yE7YEwYl<fbSI#L+L8;p8!MaiaLj`jwglczm(A?LI^t`Sl>>{VUiS2raUST|i3+J@X%g=Cz&D1;+I@EJ1;=#sg}kSZ~1<17+kcL%YD=3WbKwr}zRp*PY>j^1DOpTLMrZs#w}9<I=*w&i;7P#*+uNqu!Ub;)+kLCCowXt^{p=wSa8*Y-js+pA$SG&Ap8|wW9K$btoOjU9!{Y>gx?)47f4?k<UCNSB*KEwiO8Qm)+paH%t47mlNBuM6}icV%19AMu3X`SZkrh@(hfbLGocCjgy3$E&&XUIKjz3-3=M|_9=jhRrJh%2;Gj;)9@GByC5x2ci`^YsfDTWB>Vib3i4D~X8WHFaZTD?u5~pl@Q8PmYsTR+6emK8zAHW}NMz!GVLk}r{X`$Kh#L9EY}zyHhQA(sKXa112cR?Df?)M+Es$$oxK%uNjT8-y_bJ9ER&)1_zm84JP4nZe)chwgdJM2Y`Al@1DfxOSZ*bb~8i6$QK;u5G-m!mRg_7L&{bsrEw3qw-J5MzMT|1ta+s_*Xi$72FG*#}K{Y0pVDaP_vOj*{}j#oz}kFDerA`Cp=Huc$dLiJ=Ph-Jh67uuYmtqu;sP?e<l{QyJG^4CKKEw&*tt}rZGLug(FRJU1J;ofbcBlv~>+nd+=Q<Ndjs?d39zKCeBcJFI>cmzYKbOk6r6VXyD`HCs!j^We^tERoCM7+q_&BhP&!BumYter#w@Hzp-&`i$L4wq%?x4%G9j@OEeiig}s`iPB_JA_~RER3yz?GQB@k9y95L4>&pky}Cb&8-l8@3;vnHDsgd`Tz_9OeI!K7^nuq^ExYA(PE$z;S<!5?UNje12seDeBYP`D+<hcZTm4pfY+b40k>yAPlUSV*PwCDQk$B3$O$hmDn10bPnNp?-PK7*Kg7onf^tdpbH)^crnw9T!v=Hj`Z%y#WH`^Q#Y=srX(y#ze(ES|X7!e&r-wb7BZ=meW(G=uKSKZp&?yDzV9FN+pm2uv;BOm9;T5ITH=RL~da`?v^H7$kafhLA;{s>y{b?4*ohVIYLG5QP)%E=StQHWy_DmkAuz3>f8(BC@;-p>vF()FWG3LA;H)xM45WuKPDbAy@S{%JRazPQwo|_USwYj_5em%)f-Xe$NAph$9x_KvTj=&@6IIdU=|GJeAlSgF7D13W03SZ;JJc4=>;L6on-&CXzNlWw0a7J=UiO(Av$rFk`%NkC`6tf3CS^{~61eEQY?w(j4E$j&k$%gNlutPoPfINi`qT>K5I1IS9a3*x=C~H_9wUIOtF|~m>m=aY#MSolXO+uUrS4v;kfr1IITMrC@M`+*Q7q-6%zc7?lXuD#9ggs@VZX=$ca$p5xO)kK7ZmJbk{!eg7ID++WZx1$&^E(y0UZ`c>#0=qN_J*bsI(I<>dWryWQqD@xJurW+q<hMz?0wB5s8Y;wU0^a?62bWJrjgg0>H7l@v@j0R9P!MKP)53P4#30$B<FanRxixGEcYYVR(}Zt*3WS3*AF<A7#owZM_u4rYrbqzkqrv{e+^M?Ar7uF12v3f6@j}UCWuX>uVbD>Sx*EFk{*2HN@GIsiK7HuBI4n@>j#c;WL<^Y2*55P;Hut1*aJshp_LwKw?Myy8&lk!QtUq|-(p1N(Rl3XULW=Ezrw?~zxv*V|2vR@BUh0Cq5VLr>awK$oR-rh$CHeMu+Fgtw>qID9_R<%X>tn?oZ$_|lWSC83>66bAP20Ij{j>1LRmjqA9z?oXXt(i^d?5oD5Dj*YJff6P(M?6g9(vA-3aaJ^D-p5TL+q<IX6Vq(SL!CS5!D4Btl4y-vmLX^vHg@XUgKxBiM{ZC&<0%JmKK_UZ>DR%?^;u>;x133oHI3HZdm@)qBn<H3hOQ`M`cgX^ql&X8^~|&*rVgx{z(M%>x7|H`l5WvS9_k{2DC1_*QGMz;hmRFuuVcR&>l`-1uWEoSwt~C1h|t13!vz-S0>(5A$|LP(L+nB)$!`^<`ZUolS-LrftC4m5eVUy$h(SPzkMqXF48I@&6@E8!+7O?TE>uh$6Q?4gwV`ao8=LR#;|hg^i1~ONVy_g{m|n5uz;7pqB?0r_&NhItgC!=+gdHC&+o?G=hLykd|rHpANkKiyERi^BF*<WclE@u0PiAWyK;NME!rq*%T-6t6wULNn~Dtfjy6ykc}}y2DJRfUM$G!?fxSTxV$-th7ZIr1a?L*EUt2L1R0#WI+`)h94~_P#5*;RN>{vvr_wg0{NSoYFjug75~tUfO<hEcQ(FZ<kXVy=zUbSxE-3k)NP7Bn6Q_%K`?#oe$<d&=8l0+?FOK;bK1`;Z5w6YOZsPri8(fgvEce2CKY1mPe<ib|j0uMTh?qxqVwy@!kd<Kc0fq4T^<Z+etnV%*QuoFegy7qm(Yg)iKFF+~Zs)S5HOIgU1t0*~<?kD%^-zQb5G4<Dz8-CkmA9tU?1f1h@b)_1Un?gB2L$U#y|ru|5fPRu<A+@qan3OZyA8nrc|~&xBRTo_PDBTVIXtJdaP8xW`pD+7)>e>I;jk?qZ>(9tXR~HW#2%zL9}MAaD$fV=rgIJ^sQO|V!N_G_A1>nbeEfSLfb;+Qmfx)M!2UrUcc_u^cCU?17OB`@K8`qcuV!?xzs0DmPXMwEDII{@0qbH_GxI0k7oHN@sc~i!WRz05xr5{-nUTS^*4IeBIcIHa!%5r!fAqx7eBfRH9%vY_fY<4QQ5IoVngYq_d#lA(U#e@p+1lf%f9Ogz#yGKvPOf!*HTJ_k1rBQ$i&~AXQ+*ux@1>dGIPW4`L6a~9B}Mo49v1>k`_sC=r=d@xvvvNFt#jkpFkTV<x9_(L5BPu2eg9}!1ngjM4}+h);%<}<eFha~g8YGR6%It;JGHQtuxS4$Y${CCJ6}6AAuT9K--PgJhjukhS+2}sa8k$w@iR|4mG5&hB->cuF5}sBgw3SY6wew1z`x)Nm8dV?AwJ8~7Rv+K2SfR?Zwq4-y8+C0!c_mO1fJ8vPdbbZDMaloW-e12$hNK@2Lu=Rg4kmCY+?8>gc_U{g9fw3A1i3_Rk3zT%ng%9^(&ExG0;-+#6?gnK;aJ*i0icJ3l9V=YajkA!uAJzDi%lC5z~-XuX0RG+Rm~b@6fUvQ)Pc7^N2QLF+AW^q)Eyfo|TmXgeB0<l)HPITACvW1TW#SuLu60;z3E1>4JN&01=4zM$_-FV3m~Z1$KgB>wm|e>1Kr&u0gn90`-Y*MOx5enup=i*-C+y=sbCgV_>6X7{Xw3hb&Dl)K@zCEhV6BY=pw7D0DYj6$}8K=4QHoO2Hgn{7$cVq1`OxfOw?ovHGOq16ruNq;!aNjLAn|x_@VS<+*xe-=LW&0GuI3zcIIV0^<=Bm>>z05P3JxQkg2h9ym^|CDnhEdFzL;ty~)8u18tCmVI8n1MxG_^h8DggDHrVvLK{U7Wp8J`^UxZJgyc2`vl-9bW^JxjW|*W$CS2)({=H?0aT*9y!YtyTn=<@GY)s9P`DHKBip!hx~aE}Tv}7lCt)62jIRpeJp(p((a!1PEe~r8Z-T@OXY*;~bHWc9l{i<WZv}WF=?^cj;fq!Gw(~f(sCf!nZ1EtoNMvFU_Ww4d113<v%a`_WMk=jj3EQo|`=XYpeR(lOBv|T8IIB}SL<dM<Ic4lmA}{n{Eta}g#|c*gMRk^Gd3gQOh=U+!Hoy<DwK|BLOl9PpW}5d6G3k%CiVWp;X`Tl|z>~CYh+Z(%q%f$`m`2AOJ%42ZKRpty_(0Z)jID-JkNW0pt%HKm30Iaz<EpGaFlb{VG1y<arg}*(^7hg`h$(%_d`=igipJ2oxk}xRFR8>ev>K_Tg<G#u^`{R2&jv9hoa_{T1;TR{-evvV41sOydNgfK%GdVt#QDZ?S)(R1!i!$OeX-jjgeaa8Q1f)?{YG)xr9KO4=oKdH)R-muf}<wM>WNw71KrLPcy70p&<-DtXXR(0$g>|*Snn;|nbzhaAFisrA{1ooFC#o#p|X6Y=*5;&BM|{;`u)iE1zc`fZeR<fdMe@+<Nz%;*)n&t-%=Hkf)s$Q9iQ%o4PP%c2EL*Y<(R}$9d)fo`3LXo|E_8P-B4uMQFl_%r{Q9DE7xdNaJ&(Q3K+4n2ybFyY*g|!^6^PzexH6QAMjZpoj~=M`Yz1!?nxNoZdO`;0!6Dup;(wbH55Vs+HGkf-pa4}wNI|rC2A>uJ(d~NuTLX{A!PH~D=Hv{G1`L!63&nZ=R8)s3{HTMI(`o4wBvxPpS79dGTuHJ7gVAj&~mY`j8Cvej4TdhwN&=nqL<)O4MD~k2lI?w>mZD8qpO}LSQOHc6JJn0vAIF%;>c2V&a#2tO_ul)IBZyIF)H?Xq4g7q#*CSa2z-}nj#hp!>E~~PmHn|ky>oI&a6U4g!IdD~4b#*&>)nPyaRARD4;acBumPxa(;@4~lUtqS!kz0m+VqrGVHw=Gru3!YDeVT@TBTU({aBb|lXOsNl+-JFdFqBwvwj4C30G3spn$b`s$!}E2*L-WzS@+Gn=>7iN)mKg+-@<e?Bp^Ar&l!mMmTJWp1EPjvSVh3A0IzywUrXPBb+)dJjV7+h@irn+>=LaLMLr^C;=ySG_SDx(g*nJOlZ9KPTh;VobeT4i769u;UMv>D2=c|DK4Lhz2g21w2jZTsKCw7<P%acfru|S*B6(97zik>?w<IKN=f;{sN<gy&QY=%gf7K|p#jtWSwRTY(V{*{V5$$?*u;=iwAr5O)x@dov47k<lwp&ZSQeRqYj}FU6YetUc97^e50yZ2oOq^@57ZH?KXUK^7HviMV=oAUp=bPmNpYDeyC6&r%=t5)sHv+e-83I7gs*uV-*`%%&(@w~To%|x+QwNl;-k4S5v=w)Ho4d16OW5Dk;<*PH2I&X3DZze6CR;6_H@Webmo#zQEZGKcYdEGplhYxkHzh22RgN>4lDFV8&;!Qi%%091t59t{h>*<6!7%$OB46^BdA~8XuDqenYQxsrkzE$?UuPva-LPU-ZbEVE}+{WmpfW7_vv=fepMfx70!dZ!1)>nIqVvCv+)uKbY;!~L&9<6@Gl3f-eh#=jio=kYIu9iJrV+Oc%#^0ftI^A)GV*nu<WU2293`v=hn_luRp>;dZ#p^ol~STuayTBxli}YUOI<eFU(E|yoI$y6z0XHR8pp;f0^omlZk?@c-f*KA36uJ(AfH9%g=OKPH7K~kB|BYqtqn7;6cRiAw6avH*|#&X0<lGGAPpbl)-L@vUAI}_&CEBWYI-0P0}xLD2J9Tm0s3GI>&{&#KfR6j9AV2x#lx2aIJwBZSf<T%<zJ<ZQSvq3T<44R|{3Df!&$piw)R=2);=mN2G_CrPy;=B1aAOK!AD*S--asa+=gGYH^5CQT}iz3D0Gl-H?*4%Z82Kw@K(FNU*ZzsLQ9uBuh-B-#KIT@O`9E29m<NP{}8ngafrf7a;uPkorZ%FgfLMiJq;dLm_(sJ-?Qi02wnrJCl7R^_LI8Am-{=#j1x$S3!r+M156<DPW?)yKU*HkXJ&kN0-;U?NYsox5j~A)Vi-V1=?^2RPl@{8KfN68K$9EK7^}Olz&Rv$!s@iUm0z-f8FT7vSjpQX!@u#6@&LlViBi2wnF~{zQ07CzB?N_4#aB$2LP<wfe$8F2?`h4<~8fPdF?*_oHNg4Je=^(EqRT#7okOtqm$H;M2!;;w<|>>nAIppS1%*v*4EmC>bHVbvN|Hh)e{e=qA!35^NqwN`Kkd#8(p;}Mxlig1JbViwhZf1C!KgQ4f7C<IPlx7sW1&^Sb%hk7^A>i!9N@q+Oh7XPXb1QbITM+2M4h{+=R!Ji0%6m?GSoueec0%!;}LTiYF_&8yz2s=|BX^>^MR{MC=P$g2@!$qH?_85O+)6&77MA?zIK23Z)ZLWvmzNP5`DCJ{oXMI{X7j$FxQ|oG$>X>BuI#*-S`}2>=i<HUKjKG63(-tMHyZ{wq7uZS`*!#?8h?Xp5;X%%HO}O~Q2C`EJqnEEIWpg=**u&iJFr6EBR2CuwN`jmNi;#wMeN%c9?PM_-brMY+#LW>%FEtK9Mz+xOdXlk@xf?oJ;odX*g(pX034c6AO+^Ox#~tekkbOhLEQTleJkV?OtXb+8UMdb32WnuvYh$C6KzHNBqyrsld^oXlCa7=%H@p&W^Xv7mrJp$8u+K>&6jC-GRkH?JNfFo4Ag6scf97!Jr15vE^NRaI40CiAafTW`ASG1oJg4uhYlvh8d-(l`PHVp0&JagY&05K4P;a7dJeFa|{wA&L+}5FrE+Lq<k~L`0-09U|GX|B>&bir0g3<=25P(y%P)xCw&~8j!l3i-mhfS%Nf@pqE8?Rh-)a@7`lUtY3Ja4S;QH38Z~SBnIOSHJ15bjV(IKyh5B+%NAUX+%GI^E4F|NTiF6ov!z@+LY_D($;~e*P1`1`sy525JGx2fORFn#K4-ML59LZjTb(4sr+OMw#LzO({}SA>_`)YH|H*dxeQ+-BunPTjva#0JYpx8lqK`jIwhrjd9c=NgjKJ<e=1xOb(lNqAAhGdWJQG)Tx-fFWxvBhQWRx{LyL}!20y~6w*Oo|RhZJ3@KSx>yqF@|P`b31+Gblg6L73a2oGe5oiVd3VHk=<o5DY9{#3Yj*T$7hTuRsvKql#eqv1s;X)lPVvo0D|JtWH!)no0t~4CkFZj$I#QcH>+O;j04TdBBttC?g&3`aLl3dw7)8B(ZGEsAf%<s#lZ6WeL&DZ)sJx3z_#YFC5)l`Yb;f$>!%V=9(AD{+<H#cE||<ZEu|KI%u0aN-R@Mit?u__~PB<D~zg|%Y1w9;=V-4gn>xVN|6|tB7GK4mxfX;VKV*mlCG=;f~=N0HEXSl1j_x?@(O?+A(p(A_~f%gG6bkY?2}n9yBJuZkmOo~T>$w;+1`Z~N)~(5ao)7G0m_rG_c#aOlK8o-*qpfU+MLm7IN*i8><m`5tK9?<sa6~tp46J)4Way0v%bErgVufTI;F-x7;@l6>7H>l99jH|(f)wTxUn%2P3^UF1=xD|l1ripBWO3=na2!E2A+Q`xUVi|B;W5Tcbh{Re9~f|4biilb5aq+LsNm77JSU4NWCAvQ4It|Z3eo50zXo2t?*Eet<4Y3IwrY0j{pVTonYi~FSM0G9t+UkP<B<Ff(e}fB7$n?qyxCf4ysTm#GLF;F*sWU66*@mI~S9|Qax;bTXdY1gYs%#J*A%EDECKcH-}M(^0Gx72H3RdODaf8e<o=lM!+I90I!Z@G_hn`+L?%2LPkpF6YoFF(hsh_Sw70u=c~e1v5ssSKVH04JWasHwKMyef*J&~D>S(hKSA?R$IK!p5gX-+F^L&G?Yc`nA%kml?R4d)RzJ!qBoRz+c6c3K3cpmrw@(;yT<=b+9V$P0qT;dw1K*9<WyX-)C;Hl;_8v%Bf09z0%9r;6fogJSPAAmzsXl`(0UdXO$uEH9f;V&CS2sRbBPQ|_tPO)fke2@Kr4qjgN|(kS_d`u6j_xn26bao_U#@t>)H!O2M6*&IrbgCg*Q$q@st&Yp7o&(%QyhBuf}dOB0b)d>I4Gw{OrSB(*7z6BkB%(~_5f&?{2L<E5|^{a+y7M|{5<|{G?V=ZEQ>NT#Hf}D6@n0+?DYGBHCUIg9IKTR?|$I;CyjfhrG<?Ka1VXpHl2^^3ozj-I~we>3NY2)(T;^We<I5h2AA)_dLU0&LFhHmRRNWY><=JJ-hnM)<nXl)K&mi%-R<Q?)*vi8)iq;QigcHff`W<tCh2G{1@MF2c}s>xex*(QN0|QXMOTw0tDJmzuf)ZjJDhf$VRwVKgJpm3zK1xyvb`O|JhKJgez*Yv2+1JRiknW2bPCYm;$CGj1Q0fhLNmHT9ymCd0;d|pM`Z4%-)D<_)OZu+n-}1!P;Z1^Ur&L|b^^g!R&b7yu;>*ZHY|vD3oZk<_HiWHLUqnZNa!HT>=z0m2CZN8B;EerzrKem6p@@_s$24U<P#;8F4_I<cL%N{s+6NL(0X`!aVTw8paf|SrH#@p{AkhHckiIV$Z9-yX~W*mM!YAF@bjAiFIJ1?6c&B{20RNb=-{lDbEn_S)=bJ_D{ReP8b17<4bKm`zaYN)fqNq7+y4Q2i`26ttKI`4LoL99zhd_b2Sw5mCH$72C*>H*Go~~?WNl5!Pzk%r%k_^NRmQ@mcInYF9ao2(QyYj1A*mUSFCwmqib%h8w3Veg?aXUfz&O)4fIE+C2^;_B!IF)AymH?iaqNzF=p|F-cWuwE!ZMwbXDy+~)$P5&4N+1X)K-)r{=I!mo}N(e+vytxgDGv}kCWq&+#N={91E&KGqEkUIpTm(18_>NfgF~K6%2AKI9Y((lUb!XNhlWAdGWS|Mohvxa5cijN8T&fik&Sr74fr__e{xz;51Mjg^@5Y5>}lnZJK<NpNvZ50)oP`Ka9amy#!*v0t%ZSF`X=$^Ctfhos7~#ebJ_Xa*ah*AdlX^IC&=v3ZiWJiO+Q7?FWJMdWA6V>J^9+-7Cb_{X^~9PwMj?@JWyyqx|yyZAK&uKv^Ww(13?cFxYu=q;~l(Knc=ROg6^-7*i2zHpzDjptmkTQQx3{Uu5~V2lG3f*~#RZs19ct(CY=u{ru4UaAik6xJjkd=t9?Nqfytv&u0rr`!4RB%>#TOYIJNP1>i;KpUc&`$hyULk261@J4}T>#K{fD-THLll@ie*{!{e@h=<rY)L|iyKCe33fvNY(p|uZ@Z2)b*x>e`oUdMjF#~IYiAS}bG2#GVx*SkQaQ)yf+iP_iH=#-jV3p$wzf4Wf%Tln^q-?APRg}^*`c#LwRRV+$c@0U1dfWZt0!$}j1Cn4m-xP3pdSe4^I>9I|L$6FMDf?Prvk-J9HTm{$n0Ab0C&m0*b2!Dqf>U@U22+5<lKw}MD8;LxaV|>qbWwwC4wr67l!=+U&CQOD*hoGsrZeCgD6z<y+jGFJv%E=(1y$~@4mj{JGIS)CUq46_p7nm)4Nnz67K38p}6w4D_KKdCxL9P`Xn=!at-ccFcl8pDF6iWmKlX#A!0-)MWdsOS^kyx5JfSNo@?dh3qQo1KY9ZvD82sVU5$w6wtJ1^!%4@1LM*9|ub!DEit6pi)3il-rx4WaWR5Da@xNdNsCj;AY;1U17!W{AA9J8roE",512187),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20035},{"Liberty",24394},{"Story",19570},{"Motors",20421},{"Region",55701},{"Dynamics",27011},{"Geometry",137908},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15795},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88441},{"Mix",23637},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",108891},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",43660},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",48117},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67365},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11765},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
assert(#B.ASSETS==4 and B.WATCH.vertige,"expected two reviewed replacement pairs")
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
