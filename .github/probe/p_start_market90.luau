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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpgW%(0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s46_6JQ{6yRun-M#4*Z~hJwNCc7o|nfKOEIWz4C5KRkxn1J1#preKd59M<mj0+kf^S{jaIGTNLjB!zPA-p|pK7Rj~$<Qc5Y4NKBN3RFsf3{VDw^WoK6c00i;_2?V5kWj2+K4jcl=kaLOBrT_g!mG{=Kdscm0XWX`r70)Rr#vL#1D5d>>r`o2&@Vr|8d$Sv!Ps8Jd@`G<IPor^=&xpeNES~GNb_*{^fdkdaga!v$gX6J2&{ijRYy?a+tQ&+Ng9x(K+Nv@j0$ZW!@`jT}W4crqt9pP8DifFzu(!Ry%LO;53~)Jd`NLJ5jWGL=J)x$je;CF->uWB56}fd6ygJ_Oc(CJr=C~?D&Uh{t5e*Wl0&$#&PUbR=IuVY?uhXdnC5)_77o4Chwc4gh>=|}Cvxl+ze@U*6Ee*b2Z0*mUEo=O2(>DJ;k#NF1L7KhRQ>*Weg-lo<(B1HZeXZJ+{lT*C3?kgB>R4<4rL^|FF7yfrkU<M?aiu@oI_=Ym1t|dGg%$h&Cq}4VQZgI9)p~16v(@jmf)dma!cSu!)Dm=g=AfYgBimY;w$=%~ldT0HShP@OSb<tpZNkcwtcX2fZHOt94}t#;<%L$eaz=eM;rKYuWO6x+IQv#&OuOTpDMOZt59zn!%`&8A#PokA+hl4Msz$*JQec%(?<v~40mk|cF)GHjTx@yf{Nd&NVMHditXbrb;#{O<InX&8w17DKe9m|S|7iZXERF_Z9o3sZ4+lM1jhJiipF83zWpHgtYEu3fA%ZjlUJV-=a><<+6yq~W;jCh&4r`G_gq1QmLYv{_NF$}#;&U=}>fDjqY+f6_w$k|_JU#&7K?fc-IB0ATKn4dGmI~z}!-Izg2i7EVku6}nUbe{Mi#frdaMtNK+=W8r)Jz7PFo6jhXhGEspj2~ZmD*ozd+qO2;Awdv`oB9}mpE<WbkI^jj8zTWk}1nRlW<Iwg(MsZ!+i)r2_Wb7goE?A3WcY%0WP@U6$rHH_VFgx36O*_(J!UcI%bn;TJX6JrBMQ%8RoFpi50qqt};}WlVGdXm`cs0bw+qP1gkB}>N~;HT6u|WseB5aka|vRc~eJuRi+6DsA8pGWr$c>`HidAe{+5KHvYv{XGHg7I4ZR|J0t9-^$5l%fflVKO*c7ZTP%Qqvp_-!U?B0VsD+Vw8%`zFVoLKUUVU{&cS_VGQk7>P<xw8t2`6RQ6!5gXjR(B41hn6luBMm1AVRyK<0kt7F4%91wbEZa8&62_zh^|G0m?2>l$J8pzW(f1skIF;m<z1(?YwyW{TppOiPGARUq=~_i0j%K2?1p&JP*BrqCtZ~+mjYvI!*|t>X7DOdXh883z0}95{X3e`Q#5pw3OoGRZv}FI?l7Xz|}WEch4Ao9{@}fI;q_pJ~+Ke-PfW^Yc8C|*BvKf*?VL4kVgd4ctQ}ums*v1@8&jE$(dlE^xDVxi+P)5lhd!XTCEuLf>!z0UM^OyM$rJgtAyp|^Xc2k%lexpy=L$!*iugF@j9N<@>0Icb&J$uu}C>-CV#}qJH|Wiv>L?~szOzQ2@q&_{Wk2NHvj7ND;0`m`x-S}he6}Z=~K$<n11a0jUBu4<($;}_L%22+|;zzLL4R48uTX9Y>Y$}NnlBW<bv?8oJ2^k=aP6qnb-+Pex_U8etJu%A_`A@ifl>>ki2M^t9qx@|56g>X<oKjZ)h=vFQsBD-L&3j#pEwGiDhrqVkAi`b28`4hVvA{m3-de9SyJC0V|cJz3%>S(UXbsom|R)WwXrB8#Xj(SUkF;IZ(P{!T6%&4;ISCgtD}y&6PMKbt>~$LV)-n-mEjKM%JQ|8dr6u+p;d_VDrH{&`u`9hgA~sRaHgDX|nu*nhRbPgq>W1!{M~Z$?H%4RJqgXkIbC(K1oegT=qDR>u{<XlG!{%>nk10Fc_`N{B1bh<*V14L1_IkkA@gVQCXka2N`x@|1g6henScf0*jkBh)dIy=1Y%wcyQOI!+=-t*YY4W`faJ805hm<Yi5!0UX5uAng<FngA+W=m(YYEWeW;d5l?#u=j^HeeO_t|Z&vy!u&Y@g8B*{7CUe2r^~&#`N+~VLQf%4(iLs^EvfMd5JriYr-84G7nagS!@#)tqqucCMf9J=!3Pk2WV2sssd{%AvVW|(;@pAU&MfG-hc*H(niAsS$5&r&7%HBx3G+w)3i~PZmI@hKHJ5_`riVMq`>|6oTL<<aAb3sfhU0Q1)GHukCJT(u4Tm0au0|Bv0Dbb`}?JHH~+<<dZ&u$3|bqJds#+&>$yTe?UYXU_braRQHVJ@>b7}Pk<l}S7i?p4{lD!fUh7q~JhUy+oJXK|D0hZdtoZ@hW!_!J&bp`9>@fK}(~7<G`TI10Ziq}`*Oq|sbFgnUQ{l_4K^Mp{ZO?RcN#wb#{%in5b{j?rl3-Cc6@jwk2N$@(yvTfF|V^ggM4>GjqbU26TbgsQBLLsP*{2L&rY!8=w5;D^T{b`-44Tqc00MS*!6c<2gwo6!BfSoQ(q@?`&HOLL{=1>xZt5Dhi`!8N!sxTZbNTo(UuVgKSzPXiZTI6w=zPpF)P6Q*wD6?K9I3ydHG5?rvn)<QUegb_ffGMGRFDgf0B9s&!NR~oQTl0S3+fuS%M55Ker)h#6EQc<e35Sz<O`z|pyys)c9{n2dZuyE**QT?-JW1>-A>sIEB4iA<}d$4qHI7coqqF^Rb|1Kkr$`V~X2!*=(5G1Y%MV4G5qK2Ob({cS>p-Thl%L;jsB(bC1KqR_Amrmp{jabXHP;R}zmZw~LF>KqHUy&4BsZ>N<u9lcbUHMyLX)4veNn?mvB!W1LI(P_1LvJ*44rsyz2(F5RqD+_!LJVxFbp()?CNU(YE0c02K|(so0s#qS4V<GQHOJ|?j)EEnD!PsV3TO}wbW+xMniByyA|WxE`bnT=S$*n~3U0bQ;yNME$+Aki%|?3ueBGx@<diei2lK`WUa+Y^Plp4U-~<b>7=a5RAi#uYtXyJ~D-R>m@r?8qaU~W<LUj39AQGv{qntOP{=Q76zmG&BVGvP`jAZ}(gQE}EFoSp+)LjO3N$yCQMDp75vPi}$6zYtqTU5!9cOu}|WsbgLwDV=oXdf^-mc8{0^R$&Y4E@rA!@xCnvOX7)ONV6R>1gQ#g9uwuk+tqXmrs{F=fH4*kTxeSU;zhk;DicHPyq!jh=BuSFxepK@NB$%GGQ?79mG&(a;D?=H3jI4vZzHwdej{Y4paeihw>(u5E*&A<GKoVm&TJnM0|*VA)b*NR4~+{3`H<pCvpjeHWw&^ysk0_=;9nLIT~8h)NufTE|FS{We*=%PNAxbS(6!w8e%N`vZ0}<K}M=P(w8VCgS055JJ@&!IXLB!d>PR=2jnQJPFv2UwjC$kV(yq&CqhU-)h|R5C<{1NDUhBmvaPgkk$SG^u1*F*h+Q64M;+?XH{u#ZdspYfY^M6XM$Z-tMx2?$W9AR2Oy_*~(K{j8_t{UMp6pKG^|AFwlp&aW`52K+@2b$tMr1V8Hisjy_e{FHLawaBBWh`4r0fIBoW1vYlq)>SV8pJ>?DWqW&E7AyQH(smG#{qHJ2ANVsABs#FAMFe`U~OVpy(hOL{s`U7<g(3Z}pPQN^9C`{N5_jg~J9T(m_E;ZBq#vg^;r8lrgmBNeU%ULEr)?NS732N-v%FV@{2_l_q)db>hj-e@dz6Ry)7vMsL+JPgdmyo=XEULCS%#68&qXj{mjzc$-xl(G5U8A}~FwfN+#i@S^~^PzsR$pp@F4Ut5;M406JgX{{~E+tjR_o>>a5Pw};aINE6~t+g0+QoCp|#vmfwf3FRxo0`U}-TE;Cz={SCf*m7~Lwd^iQ+D(q<5v<?AfyDlr6Uq5G-vC-Rmu$`Ws_N{7{8Hd60b}=v`4`!8h}TK28ws!pn2AXyjIeG`BABT7whz1(k*nD_(YAJR{C~+g`djC1jg^US!z}nTQzA@a#R%yhxBh-rv|@GA{=}gmWu7bp|WUDHaf5_ueG*0-rlKk*tQR8{GZ!fj=HVVVo7~U%%j;#-=$^0VV(GEoD_Qr2NZ~b24VmK%feSm61<UYu}&%brL=NFIxU29o3?sj!535RbhuF_MLMQp3Za!0okwn!ZjxI6+xKI&SSY^9I_0ETx?zZo$UN8kRo&7N+6W9vg@W;R`Ro7J(w~m&27;}vQwo-}di>gQP7IS>w)g9J`)euN#q~&~^w*$OX%z{oiUyDB!m{=^pY%4oP;Du=GHI2vs{W4a`+ue92JN--scwyqhOl!nc}Iu*%-W|_eH%ZM*`zXhCvIzB(kW@2)GyR9hcjvY{%kf$TQnnybCa{*UYLh*l(bH()of<jr8NoXP?VgbkvJ!_aoX+D#uL&RCGM}ZvDbHsqpk9v0F?rJnNhcsM015`Na_(++$YU?I&`==J<X-+QmR2w9#4s(k?n`8Y+IZ?Jgy@H2C3NaYFEy#+$DOXFIAs9n~^qM;PjkD8W;J_)J82{7zQ&);)AKEP5=;g!C2{61<a5ypihNezUxt8h^j}T#l_)JA4l+M%i5T7a935q4+QrHj&JBha@UoLo<&xt9IHVdZqp)1))}t5G*-$KyfUwN%p%tcxM`Z`o8%H9&j~h!ScbLKbkr^|w7JHujh)6X!3m}lq}1{bpEw9Fc^@VnE;Q;}wrGS1(E$g#(Luw;Mh71{az_UbG<b+#a|Y#<rR+#;&UBZK@>3|u8y#@q6p2y=)F5mU4?eaE=#F*WVGz$tD>@XV&0iSLjra2>PAlW;Hl7DRTpn%x!I)`~1-<S=M8@}V)CFEDz-*CWX|pWjpvCW6<F!(ERU};|mu4pEMkMLVBO|9<DF&u<n_FyZ*XXKdg&9(%cCV-s^ksvzR>BBCLRH0uWzQ=gjyRqRhxA`&FS|2p+_))-HLTr{r4_9ZepAcB2qRQ&!8%e^_I(SMC^YGo2?fl+8o>b8l+jA9)bJl}RzLx4YUf5pMMNmJF~4bBMOJ6L+)*{-WxP1G5-7^71j<N2R^AE18oacOPA1EkjWe0M1L_i}bC=<j{e+hFvN0+aOAKk*pv_7oAGF$}xax+jEPZ_ng(zTQT!29(!q72?M2(S8(Vv!v)%4DcD&v%GsTF|}u0@J4g}N)D;6mC4)Ln}4AFT$WtEHJ_P$yEQY){2%iYfRlPr0!4tr#U8`18W*3@!U$AhbH6l$F>V78SRK@oRrFq;*n2?P^N#q!^8S9uBWO8tK^JQKVd=J34;HhTr#DbL7-DUrM>uC7FWm89%hN>X<^o6iUH_toDwsKQf-qq07fH6(0-+5w6LayumeG*Jap%5n(V@MP=n}LPETQL=>swsN|L^HlzW800NUh02msQNF?%*Od^mK-UoEUOOgi<WV8q+2}CdmQJ6#qA%nnx2oL}aFaQ8hP*orc?Cbz(;=C>sj^|W(Ok+*c9t1-a#P}H!dHv6-27g<RhJv4)_og=RjW8!%LHg(>_E_8oQ0%y`nVw5duv^S$9khHC0Erls4}kGlLV)-SA#)BO^#N53Ao~Hd*gKyJU?CIt-ZyZ^lhQnaS!*BJl_;(LvsB{KJgM>0&T>cZGo=G4>*iboIC&wiyXrNVeyWdL!L?pLVTO*DYzOAkFk{;g`h&Z;q5QZ73g2any`3{?91jX`c*pF-f0Ae@3OaF*QaqSVwKPMmtbJPb3HVsjo*!~~RP)MtDZJ2Q+JkcSUNS&Ex_?#P@{W&#3ttc317cCN^K4^j#5a7*q6jGp4;N*SZVJl{3rsBWo8X(Gh!(<VgJq+b6AQ&u57Vbj?!8G_nX6IuboZviOgp3D!&_U^55VYf$W!KUcgRT)#Aw~=ad{$%uNk^_;v63yY8dCl*5I?uGx(tO2H*9J9Lzn*Jfy>y9kC6K;sQKPB@ZBke!YiAzMfG2OA`~D3`V&$Z}Em`{yIU=nLEy6!QCEGUs{rGSib|u$TfqfOtVd{ae`xZqJnX>O`yQ;!WOuJluU6htU+blXX@!F^GhGNPap$#29N>_*d$UC+vB+cpapt0u|b|^A(@Dsl;<$(pC9h_5oY#zB!qkD;~)WrI6|K@jj4I(V<K5dbkT$N*9slN5f&7@EvdH?e13~5F!498&|q{%=YP$nmX456mIW+*5F}0%o%o0*tN5<dKTk!$FH6zFQQ&Wl^|!0lZ9ahDmW<w<{}*wVEoW+J3rlYp=!53`g>2tDpvP$a4K8WGAN3t1PLtu;J<kf8V+LO61?qsr(NiZmM2F&j%7oi-Q%|?BFr(JaV0U?faOxsPnf;|YNj_hQ7gUStIzJ(&S`qHl6k#E%#cHZ5r~I1+;4?{~S|LN2dgbi41HIe1Zgd=Bi!W)VN&L7jE;D%1E=MawD|i4hf{(m{Q$V;Nr6f;3ZQ<Zbh=CNnKKr0eFil`qxmQ@vJLJkikbn9*?}68B`r}oTNZT6iAjOM*NGi<W{BiEtPP=PWMZ28q*0C!KWw=K0-Cl!4Z74lF6!_9oHD%N=d7e?k4kr^)0wavf3B$)err;H<g&w=Pva_bjt>4iO*4<|Ks$5aVHU}f&lL%pRcJ*Tf4ZKOe-%C3#496Nn;?OyYsSgPN^{eV8;@@eGb1?{!fR!KvycE}Mv~~Ckh{KMl*e%L$IpTwD+R*kPVl34rj))OTRjbBTN?UqVJ9>y`p61LtKeK~Z&$h$K%tpT!MjY!Kg(9F$k-W2w6E{e9M<XR0w|~;>lEqbhD@{_D;JmF^jC57uSDCQ+#8DqdHhTdx&-yHb?Wm5f-6c(dU;$&pYeW2=9$OSy216`oDcA%(CXoU{Jlg#|>8$2LzmoGk-^bC?zuFKQK+oaBSlUCWH9$x%jg1ZHr-{*wi)_hmdVLUSLRP=%2!$^4&7M}JAP<{D4fyH=t^7CwynE6H5=9lJwg_ZGku$9r;i6c*eurL0dY%T2rHSX^A7qkgB<g_MhnSO`jGxYg7Rh^~B?o!vMA;d9uX4Da#pknd%NZ7QLrkegldOCJOO*dR+R+#?^nXTZ`ZLc4b)eBhv*+F+m`9wWI&`@4dCo0;%F@>vD`@*U7wzyZyzFAE{y~|+k8gu5^sdih4{TcMIEgI{kBD?6YSb=#*v%1f1GYF-17dA~CZQ2w-7WyQRM#v#qpU&->xpLL?8kaiHg5Mwkt0~8Im4HrEv^x%S!am5{ts)6sgmle>#9I`SDDu$6b-k*-%N9oT!lNHYv3-6(L+ST8^;&Fgz7pBqa9c4CBC@-`7m*Rk>TEpNlt=zwD5r0>B+b1(1m5!Mi<$_Qws<o(3~!=g{r15vzLE6Sv!C1&b)T>^o}RWZr{Mu61V0e8AEZX*9mo=fR~g4OdME&O5{p6)BJz)fgdN>nLsY3utkiC?Ri8P^GMlBi0;G?S8XpS&P%UeoI>9gw*ohf_-V6(UYUjpd`9dWZ!3cO)ADJn&xNK=xspGhhT{?P=FS=Kun8}6Tt&+xhoOL7wvxjdl&t;EB?!U5%aqQ*mU>k%x_OvS;*{Efm`}<tCz9t^F9rOc{n{^<z{}z|nWwj~>4DlFH31iAhF*FQT>mH0_rE@>is@)mZwkTX`*!P~TM(y@@!fCGR)P6AK%4vZ#C&l+j9CsxlPtIZM*p<nzwkU{R3LJ!;>9*2`pA-OH}Y%6CI*t`J~S^dJzK}aL+)&=VVG9jwKZA6se`*`;15BFCE;Kt0zR))PXPc%y%5wpM|%8;6$x^O?SbuTmhAvH=5@0ZJipyq*%4KF+}aQ!_KPKxjVbLFPN=hhn?q5_I0<EbAN{{jDpmxh1Nh}JK7tLSQJ1~-1K1CIDmlSwA|MdeKZoo~WW1gt2e}%MWKSF?*(u{$lksyx_W4A_AOzb9kC3YnKthKWrwFn$j(k3#TJT4@KS~WZHQ^9Y0>d--2&O{5LuSYL<XGnzqF@wzT>F}^ERL4)U~)`<k!3JC*fJihlN4aqDM-NEE+j$Cf9}=s6lg-;jUhE>IE6pYvfpavX8r2q@fskXT9aJScQUR~=^9wG9HB6KtsVLJ*S#qM(-!4Ai=D_O{6t&O^3YrrE{mHX>)iQi=hh}wI)FE3ML@GHmTR^(JXmhya4DV32@u2eroeaVGZXCv$gp_c#Ce+_u-Q9pMC4R(B~#X}K$1<8@j)D+X}o22Lw{i@pIy648Ltbp@V8_hsW=jDinQ8FCX63UI2WUaH-wCU@jlPV-{pLi>*F8N_1XZ_l&MOrPYtJ>B^T0JjPi_n!6VEvi&({8;h+jWp1sYg8-gNnH}E%yQ<Uf)ZG7@vG95&du$D%PU~+c~JEQ~I_W+<0bQ57%*P=}!sU;(WSoNZ`1I2HaNC=-oN>(eDb5sb&oZ$yPj#`P+B)_Gngc|JC6c_Zqz(Mx;pG24nh{gR_kel)=ZCr#F$>NcAQc-btHHsBaKco@8v(wMhu;^MNeVqq`t|yb_t8$Lz-MU}AOP>HC)PIdZB8gXFM3awf<)0-Fd6$!i3c~)lL3XMPSmt|?tgI-BL{4`z_BWEJ--GSu5jZr6g(@G{Q=Sjjhtae0EPzfJ$t7{1JwKC{egyK+mFHz)E9q(s(saHyz{fg>GA!xGsms^Uo$FAk)y1cc_uLr?J~sM+Mw>-K#*u{ItSCLj{+Qd5fnwTg=##HIbwG16_H0cXya?x{jAsCY(H|CYd8o=`fhZRV`Qmy*CpK()QOz;K?)E&L9@Dr#Nj=~uh#F%qIJmR&^8#hVvyiT{8DV`9YnZfJ2=mRHkhwpLRs90n9`C*z3=Ei>Umzd)y_%RW0SUUX-<OFq%2_7R@QOQLqAe`WKBLUQU&JvODV(sQ96^GWM6QN!jdxW)+d{1B^oM|U<oNU09@e3T_O&m9Q#bsyR}4+Bsk1_PT%SAPmCUxsz(yKrq-rWe-A9iI3XNDmg{@XEjjp=JjoAkWRIl>@C#(FHvu0;4x@mwf$FR2MYU#6b-(Q?(rDM%Xxk^N+i5w0}-lBQQFPW2S6+pbb|I*BToXL0|E6n0Q|L1unV{ubqpf{0uW(B=ZPcCWJjsD9<SP3#zc-k>|wsjiR5x_II!xfMs<(=lobW*uakdm+BojP+1^>JY8XUUi{oobWN$Q`oObH#bZVKv%&`UlasAVX5pjk|~Ev!wPz{Lfx_J>}KY<1|5&(NF?S$4r#m<hz=pq~u*dC@Ea2_Zf-k!fyQjc=@M$mjES;Q8nOSk_33z%Hck<ets=s_`~{DOJYlx<TohBiP(X#$^)-|<goUrGla|Zk;bYRrEpDMO&Kpg8kGZ61{BriPMrjM@1Elo`6k`PFQ4?TEP~>$GByz71@Ap-QL^kcZUSPt^+Mp?9$Y<Fy!E9AH2H8$-yE23e@ypx`^&(XQI|-DNVvgGm}Xt%#FGQYYrePl#Cdirh7#V+gLrhvf5U!4TZ`Mc!I@m1uA~o}vjbs#`=0WkI=S&v=+qIS9<jA{`Cnvp@59sA#fb3%vpgsql!Fu0y=JLE`cyeB)WHU3r}#sjlq)zy7z55~0Ye(>_EE_lyr>`z;gO_(g*UPGY@1m4^^(nndC~-)2TvtU3hAcoCHW*c2=vXP7#WR<I=(<7*DEm*X~u1uZK#+tUG{&lLOm$J`2wSbZXp&7kc>?j@H)|fj2>aIG>tFSO}~{nb#o13`V!mXNn2@o*c7e+vgQ_Wv2!4r#>Y)?Cy1;?en)pT4dHzl9)pWNlpGqwU8FPZp_1!1V-9uKaR*S`__NUl*>*E>H2vi{U@3<U%^_;!yoKo_dtJ1KuhG<vLCz=UyY3t9g}<x^ClKKpXoH-8yxW_&!1r;0T_P=`se6oEvRTo3^B6Xd;>CkJ&a?y-pX75fvc{t6EF|sljy-UA5+We7Bt}~NqOniq|4jO*2qgw&eDzQgGtr;03Tn^Oj8P%W=f#zVs4RosH>Lk^nK%BX7OXnL>^r;zY+8+c4+oL#YLP*AQ7;OZ;Qa_k8nNgGG5ceYVEii#3AFnxnxYd!z7@AG2cIO`Lt453rKFQa($d)aC^)XgO8U)GY3G$Hw^UOF6a{g4uVyNJ^0%28(-M*y6B|;@=xOC)`=7@r#UOGSo3!G+vj>e#NvW+?zd1bK7FfL4l0SpYd&oq~CtNung5h~kR>7t3e|~8DN6}f(Q)8y?|6w^YiHh$-%!ZCRceJX-c{u%BmJx4x6f)|Y=H!`o1^iA`2}kChLFJz+(^na-@0O!d5NQ^^Z0yhg$V2swJ_tE$S6dxY;w1aA9TaJfV?*y8wA`R`@ten0j0tR_0RgteGFqY#g-_pmh+LWjuR$!AOW^RS<~y|QV0@l^q2a5p@k@`=n|_>}`6_F5R2kcel`@-VxaCzFl;kt!Tw~8*TBU<|r2}DQ*=_{Ej27D<Z~@l*_nPINmZNu?3^q6zcz)c8m5=|a>?w&{#<@nM`@|iK>1I-kR8Y$dc5F}41y-HhA_jn8EO*S{+MhdA+v+9wS5uAN_Y~Rxa@f|b=9O6pHo=*2E8CkqrM}2dBFymhb9=)po$3$<wQX+Cu80F*5XRen?LKQA#`uF_Vo92W*N$ZflVI2%9Pv4Cnt<W-5gFtLInE?1k2bc=$JIYJXs9J<5HH9+2h@S>5Hciq{RT>YAfyaHQ7V)RIYAP<vTO;scf4H5mL}@KhF3$ZQkB!!(_YSRBCyrLjPV$o?GI<LUeU)3Dy~p;G!JaWKxA;r_^37&fxT1t;JGLXt(5U6!zSHD=tPjawF=&$;d`C{8A8t`^kDPvfF(9eB<|~<CK0{DIQchxnxs*dObf(xA#Z)5<+f|I^5C?`kT$)>5YBPb89h13uVP$z0z?1;)RecSb8hmzrARqdr~3l-$}W(_NP6X~iuHAIkb-ely%WGaDM!J1!wwTmt&r<BSBs#OZWYG)M~-W?i&!o*XslH|rqhU)&RVz|Sr;2qc|5le76LBd-RZ^&usDdes1KsjX^VG;mQn`^+v&(15Qz`u!?T0i-t3iJK9BWrs5zhG_JI1p5q0db$P~qJdV$-d?vLHhN58An<Up*yo<az>QV#;tGN&5Op|*`9ierQF+f7JygXMx0rs7YElfvUZsen6iFJ{UQ8ta;6%q@+g*pA;#lHGDPB&P8qGv=1n*y!1CzJCJ+d7Cku08~~E>A-+Yc_2@1g7EPK`i>`Nfv6f{agQbq_idzD`+3X4GA$!~|7G;evB=oqUHxB0IWSApW-uisnuVZ{TpR<)6ldOUKQaZ=HW7)3ngd6NTvoYTG>G)cqTlxA_KGTg)eO*3yw^njX`mDkV|4lfG_UVc;7{YW(PMSwp13w9!)={^G;IukuA5@PMR#<21tb2=-P3;33vPb(Wnoodk9$=GufL@D;pXA?xdVug&oroyOLdn(25dm!Nyk9rtRTK6n0;67icBdS!rq~#MnlxpO&IqZq5<%pIG=wM7`dvUOh|-UDAq9|kP{h}b4^fsHZ_|>fToxzlm|8X*oSO|o>u*vptr5s%4)|`eLCj28D`2XhpAhQIjQ1QR~F%3CrTc8<>c23*>7kWVek-~(uadC3#P9C7&l!7c9|}GYKZqtsGxX|l6Q79ec~yMuU`AQ2@`CF;u+RS?Ake(E})#v4ssW;1^IUUo93R354f5dEm&-0j8Qs||9?_2G@25D(P8_ZG+Nj<XgbTsoM+lC-S85SPy8WCF=S+-s^79BW<p8bh&wLWd{#NkTwE!_l7RhNmz}L8ZVJ0~<X>oLbDR#isQyb=0;?gx54<bVGIzl@w&3>7@kM{>;w$!KIP8j&t}o}S)s)K+^Q+YySof*EWEJqQMuj|ppL8C(ryIH`_v)9z*2OYGsli%8Y^NoB$TxPVON?h(k6E_WkI)Y&c9HIIwr-0s+%eVAO=kys&DWUH@5v;pZK+@<AgbaV@d6!mt=xx*#ITk6#k7(ntU6?%!)G4%417pbC6wfc5jSCq7$yl`EJ+2%)^HnmF$HyD+l|~NyD`P2Q9(P*u{Eg5GBfH(zTTf&ys1BJ3I(ct#oO2Y7ZBv~H9fQlP;8jeuyO6#K*uOwX8j5sEQ=ZK6~Ng6I!sj6RvdS|F+Gg*SJBjJ;WqBZNxNlbOjFjpz^PJ#HEQCY9JD1FuL2vkpoevHW%oVW2PFRk@NwW5=qmV|jr*lKydn6Vo3`$7Vhf&Ae=3&UKeO}FQ5TuKxo)L&jvJtg_0;1*g*U;Y!s!w(@2<k8-&iE*pHi#bPqPdET_5;+XDd$aBpL5yzM0LQN57@e`zC*Np<64%lah2w@e(XWpJzu>WM!gM*isLxecT9eN;la3)=s0Dw9t@q8Fx6&AZN@glfk!<kyRJ6D2=@GEeV(Nh7Q|3HW|%@+1Z)lJ_s;-xPelhWx3GW-)Ha4#lRy5^&?LJLNdL|4D3nE_kuA@eDfr9tK3tYYW+>0_1CK+S8k!}dp$%;tDj)?;cgsQ?>WQSOz-(ya9c4dtw1ZG6JM5z!f#&TS`?ePUN#M$5%n>u5^IL78kM5|>lv(0p>{Zz2g92+{sLG+iYh8!m?iF)=D`dsKn50(0j;t0qg^`npdMM<YH6*|Avs?m9T-QcE}`7!q)F4@Y|BT}XO&yhytD;(FE(jMc31k(Cjx1v<qe)5s=^B}Eh0nLvvNJUjc|N0uCRT^wlXzE#Xz5`CYrrYyYDqg3Tjs3VOzH8v@m+*s5bnN?+>hxw@KoF>6F{hy=Qu7HvYX76qCbwW705U8xVCJZkMKSAJxY4p}FMUrKbX!;hBP(SeD&lx^Gyq_iqpu94<oKJblRmjaI^{bjaIPB;0HM7Wr=z7&Qd|PEjOZF`fa5Nz0<ZsnX^&(#VrD`;CdL)ShSg6yhLQe4ui3ei8vaLA6RaACD6V)H(naZ8u;qG}wLsZ<R0(NPZ(Baa{}!o7ht!UGL#kg-=q6t#LEgHfCZgZ9|)qeF5vb#ashI4+6)IwA?jm);fW&n?mK%^%YZ~tmJ?;*Jy6S{JuC2Vq~RK0Yx?$AXYuJZm<V%*J5KVXB^P+<r+UccUh@0W8gt9l}Vsu2e!FFO7?8F0JxfG3pX53#=j-YgGX6jw}4(l2eNxhRv#$Gum$>2ge51-49HV@Zs`yfxxJ~b;Z^m5LUvU@MgmTIn4oGNWs-ON`J3da*)Sp*Jyn%g^hM&X2KgFo#Crw@kzP~2U^P6`c@}&zld`7B69s4wU?4<9-#L$iA85E{7*^&{^sP&6wv|M4<wi+$oo(ncue#!VU0Cym#I@agqCNF1ow2O@U5)?XP(Q92GE;b6sKS?j0g_LC{4<Hm;DI-R6{XDC35cX?J?|?9kD%&?_KZJ1>@f5Qk9c9e=3j{Y`I3CGPVB$cjw$TIki1v&jnUGQ!lpXmkrf~o;6+PAJ#b9ms`@JZ94It)g}0~2)s1{G@K$I$5aN75A*E2}_DUM&A-QJ_$#vFBZqf-?^*A!CANjE=-FDV3967WQxrigS!b(!Iks*duz8!$#tAvdonAjUJ>uR9mnmK#6q)`B%i{e4ir9Z=$gocaQVY}6l`z9;Q(!5fuij8GGZLXez0Bp+*Ew~XnHym9^%hJ=59uaul8TQ;RQ0#*La$5Pd@WEPJXmb*BRHB?$&;kj%HK+9#Kd;nvPgO|{CFp2SMileP2!VwNMw9d`Bin+{U=3f9ZcgFVtQ#*cgK0Hioq9A?_69771Z--WcrAjS2PwTHv63mtYt!U%FxZmPn|u~kvat>!!ng4Q0)oeogIEfT2`5Q8mL9L2SsU>yB`O{ITJ?$mx$`stRq*ok0rU)RV%c14MTlHq)@wH`!m=y~d2rfX7+ch)%~~VKjj&sL3&$Vdl-w#4HRVPeq<zLBQwU~)1ctD38N`{@6*|<4f{o1|{I>7VXOW57f<or^Sloregfs%4@RwQX26)n|oedZV)T2F1(^I(`z_&%kA`rfXcnNU~Ve9I#Bl9W9<npnkv|?ATgO6g`yvGZGGTGwl8giNyn--F$CkX_7{xP#)EO3cHGh>jJbINP{5gxId0^x@pGC^VwvC0T`c<F=4f4Hp<DSRTYnDQ1H_HXYx-=RVaw*ir(jS8jjCoM?Hsmp03!I+`OZ3!)WjvlUq3P92IgVdOENot{alCEcs7@SS)&jFAb98S!Of4=7+zT^1N^4jxHHxd%8KlDJV&F*dchj+d_*Ouk~aL0c{V^97re@sTWHf)HDe4Nz+auK((ojdo*L_!>I5yMi06Eo@QZe7r_AHGKl51&G`u9;gXrp%k@{+E6tD|h(NGjzc%`1Z~sH?PZB#P4H;F<@LHwv{jO!>&P35hphBCHONxY;?v0Uy-B=5<)VMip_Ah1dG5Z?`>u(R*GQbTdpy>uc_DXlU2k6icRpOiLT#n6VV^p*Y?jv|8`iEY{P%Dba^D~5aIZ6iwnI8TPYX^;q*lfagva*SP>?R84^nRSvki|^sFWz8s}+&vHoOxJ=_i0{A<Br{Z$Zz+)(o34i3*QyJzwf3QU0qjUEu4fULZ}*dDyq_RJtC@<adl*bsl<F9Rknr?#;;jp$P%`JE?0`t4_nlzQuDL(8rCou3`)CoH!2MXgT&oyXlnV<t+^{YL5XKCWE_;eib8?pmY+eOI{DMsZYpPm(zm=sfH!m?L`&^f@Z7A8>(r#0hf|&wn?KVSiNnY|KJ_y8bG;c$ipft>wMd$O~yAI5X};LXzNf&92pz4p`?G2EH*WY#Qg5ZN=Q{(^3oHR(+<B(s<n`p|Wd-9B;QY>jk_EUmS4@^Fzf$5584OwOOK3Z>1(*r!L;Fvt`kP8sNcJF2wAhDv6(B(#$4`scg7314Wp8!hxzM<1T0>oNv}xtnPY$Ad+cGKaAf(Ce02y%XME$-EgKj>+Zd~p<knZ`{`~qV5=XKsuyp{nlH{@Qtw#@YSz&W3tia{`rBrln!^t^{1$SZ2#p0b^<ke{zN`x0M&=xWw%S7+1dkivRD<cxcq?oW57N69BSP|WT|AEEb(=ij#H+(r^P^r=Me6FBPxery7-epz8fAM5^*JbhU<bF5#YFNlOB{}nSO{juX5HCNtb@FkkC}0caRj#l+ys<!@429%DSEzMbeWd7*obNwaxY$xrKXEPkU!I%u##R+(?~hMz13(fiX|bGn;3)NA&MX?`frPhd}hO=Rz-&HB%{U0)>}1b0Dl@cY2E`M#-advyheWtilcz|4zLx*Z#r1cQs`|9-)kcJRi?jyl>+$tRaC?7q6|RzqUXsQ-?u6rbcc{RHsN|CoioUvT3%<a8S9QJP28*C)e_scU=2^Fhl9mZCdvz)$URq)e6_;H+<ySpcpScLY;X=nm`0xM8qh-aVgW;0>i0q=`!%lh-U~N!HgrhY^6&HxwbrS44D>_KXMn?Y|M$vg_-o^(u7Dxc_p2W^{vajfCQSE8ni*j?N-vv%_&74u#g@3wsoT7%-ihZ)hUv|HnzcOQ$3%zKRdwVzrU(8xFY?y;u+@09!5#d<LgavoAB4^jYAw(MAFXhz42;PwTJld}@|*9tR?LDuI=W3Eb4=LXuUA*z@!104=`d4W+lautG-aA=g@+;@^Idf<@iN@5@Ya&JIqj^jsxqN0dRNJmOB|#ZKl3e%hZ|2v0xTg{u4=7F(S4$4(@;UyT@x@P(ziU^S+BIgcCUYx1G<GBGn$F5O~=L^aoZiZ6Fp3%g^KJQH^~eQO--v}a(|6*@f1_=w-#|0RDOk5ScK$yoTx~(8F{ou&zAzW(6kRdA)7{APi}4_@HHf%J<=pIXyG&~7>1B?lEgi&qTA_r;4q*q@V=S_S_wJyJ_u(+PjS)hW$RAc&WNjqhTOM5XO@zI9SRFdoru$_+r4R6&A1rkZGKQNuvk0C^NrI7-neE{A1Xk%7*6%55f5&nx*;1^Y6}Z)<cyH9*}>H{DqM@F+_Tmo$%>E%IIPJ-cf#EjcjEPAi7dCvG?xFgV+*9_UjZ!K&R|bwl~aVj*7TWMrBPpDCH3E|!k>yebFgM3OG$%dMxF(P?$VT~DB<=3n7w#2AwAikjev#F8T~R0^U-HobJCmAxl`BQ)V-^F{~)&t86l&R<FGwm4YWje&|M@gs$M=i$2V2*Oi>5WuIH^C`SGq%%N(U|?Ki8D(Qwy!YTC{Exb*BQLOHp8X44z%n|b^D{pqY3&m=Nc$^E&lDy$8it=e)UV={Ft;{~fe*KoOqu^V*o(IaX8Znf+RpPlM~!^J7SFp&uD2drdt3nhaU)i#s~Z)iNmoR0}7SS0E^M@of5YP`UsVc(5K0EGJd=f0>)q`Hi7H~P><k{6qCEe-?4zY^yt8V<VJ)J$&M*;W<w780QDCn5;np~Fx2D0I`X0W@`;0C)Q)UOds9^9MjiR?_;vs=@dL37kR{FYD&L4n%&I=YGYNZwY(_89UJ|HIVi}+U9@K{!p^vitat__l9c;1JkQuvGWaj($(XcihNv`upUsDp+WJu6qzx%J{S6&Z>!um?VMVfhJvgA9i21`-jkp?3C=?EsU*92T~IL#G%Pdc*~fc7vyBT{sI^RZ0swNB@1UANY51OrH5JwKlyVS&O#*`)W=+KM+H~nD22$vuxTwAYC#==ShJ;dMN0dx_M=xDl@YXu)KznW{0xs9Z^~Xk{CADkjUc4!gb?4|Us5h3p)gGz>|D(Z3E5NuRM7h^cK>b%^(p9x0$dc*vw4k!UMsz>CG1JY3Zq{c$UoKwR7GiSt(Go<Gsw=uX=h#WP3@qJ(WOf3(cI2Py`9VX1)sgGG<kWIwT0-gCqHqYfNC?7pC}IvlnOb7-luiiN(?S%eW|{44*aXc^AMGt04;DFt#&-L$Ma+uDoA5o`1oDP>sT=#MHho9TBJqDxVc2l#N)^qk$9aw`5WSNcQW50{ictze>1^ti63MJ`UyZ+2)j9jwf+L!3UcC#WnL%Wf?grYtE!&=vgllpLE`r{A6mg?8)PYn3f0MKq$vau=!D-=5>mxprjEfoyRAWN2^j1SxZ$gVTpb1bhg+dHwL982JwZ<yIiA=Qlb^ycn#mo@Gtzu>vE(B(0s#e3;Y+mhAR`pM?Am)VSuBSe;KPq)Hnyk->_zK@%&cXugABqW(@#Kq)v)b|xg<hp~qT12aA#}s#9BiVlHkdv*dEmVvv;-VQ_mi$7qrZhI)awAQLhsy_1dtz82Nn3B^DA^}FbU>sY#{R9Og|{SLmkR)(r>z-ooJYxSp5Q{J+uVU|C_N26)y%(U~B*neAJ!UP_<-Kn&SBE%de?Tx+3I|ecs&2L#fc{56zNrTD6C)PBoOHX#Y1<JyoCD;EJ4Oz0Qs?5{5@a(Gwl7=5)bCYd@7ud&Q|U_wdibzGbv(fN&)nXe!*v2?1oMSfQ$ZU?)k5qR-tX5I19pX39xOr@JNQvyZCO4X6Ye5RR{N)lqDt>-S@BA=XI@mt1Y4f^zq3YjmyK@td<*gPwk9jztgD{OQ}GRE2tQza;rTA|?hpnkQm((#KTiX9BP^OexlJ(LHP+dw5&Mjm+ezlo_CaKg1AKrjzlwbapgbTs_`~H+lDkIKaX^f7vw`NIPPhP_qm!Nb~O>6qy?9+<JOwMRPbQmHly($LddkqB#C>$Y>x=+l&?Vc>64y*e?Y$3(sqB2kU)PFB$dIFl+&_6~mW5@2-$GRmKV({o^w8m~vnnptApU-rXFteVp$5K<_N?gOuW^%-G(>faSW&K?-@*l5kQpp-BmCi-~F3KkQ9y4@zsON+5F&8#mNbY>G6+uyaFj0V(_Iv-%KANMaArvYYd_7c@8~&tlD3ENO{{yo7gL|BMugFuYJB&qDO};N~ol^Z-g{Bx@(3TRX^R>j6c#2guv0NxNpO-KCM$2<C|Xs!PTj?hBh~Zr|h@AVbTS-Y%~45v4iU=PRyoVhcCaCPhQebaXfd{0$>p*AN9wR!3ja{&af*h?AD6*3m2&s=d4-Y7TbEtC^ucQAca#6;NR~RXx0DJ+XMeO(^;zPm2+r;w>M@vP~S%Kbk`U@bWxAaQn>o42IVe14+cr#Q#=9B>IXsD_AWS0lZ>&fuJoD+Qo4Q4&`w$5F|0i0vCR%e&H<G#?zt`ko-5yho$5Ho9m;h6g)0D0ah?gqo*<)J-g0n5KG{FX*X11vYCC^(5yIBdrfTDv&x3flZ(=5<<rM&2Lv>H@>tTBjDLCl?yi|6g<a_dYq};BcVACEaQi^F@&dR^Sf05^&*mKsGAhO3CPUhB68*zIFHs-LN)p_bX%%fuU!iS5vNr<@zh|LzFye0~O0EqZL7YUpxPm4$_3xFsYUc)gloA90K9=jOr(?ksXqUCxTA56M_pwCCb#s#g1V|{!);JJp@^L?=?RfYcl|2MQXalItSGx}IL^8Y2$Q1D?rOSn8Fcn`NzIb2oCyHjEp^YO?iG3DaeZ9{mev^j9x?K`?v~Skzfn$IeNMx_;mA@1UpkL9suz$;T@U`7BX68@$-gj2&`$N0}ucl%yD&UQAYMJx9bqVnR0(hwPLu1j9ikiy~tI!ZUzi~xkf3kgR^L_X3I^mwtL8!Vo{82jPNhMosmmgyV_s8(6<m&~%Ki*?b(tGcG*&RR{jU^c>4v4+ASqXsT*<<z+<>5kpvK%p41Ue*k{bBlWin<%o5gQ5Ha}4$RV2uGs*~d)HUP9c3I1L#O^aSeB2CYKksr-fkEq1Veb0h|j{0TJy$<TCU9;PRW)>B<~0AdgZ(rh56qRM82Gy<A%5QLq%HPv*bf0)zD!pv)+&N5=V@lfw)wYAg?jFC}QL9z(=(()1zt~9!x>Aw)oeD+hXT~vPz$z*@n=z9=EN2}zI`3Xi0H)VLz*a;5&;t&|+rf5GfZ#g(0w!7?nDwPSZhbV%q>SIDx0KXDC-)zPzniG6m!?#u3O?rp~2^Gl37E$gMhNX<$kJ+)#+$n+zRq;bP)1vheecW7SD2#Km$Emm&gq=Sq&Ipe)SP!=R36c)_F;qYuMRWr3d=VAJM@gbtJc!ufYX-HDj5FFWVh(^BVT`j~;3pdc<|4$tF@c}IF^jS%^XaSAQ0Ys;jbk8;vKnojB=kd(!A-6n=Zgq?NPY1zUg9|;1tL&2Qb5OYf=;2@GQBTz;We`iGH77dJ!A%)_L|RiXrLNQWs5ypI|G_jzI|{jxI7fdIe&}_6doE%9lz%j;&JIj&cK*yh5>c}4=A02{sCTg+9B8P2&-QL4s_j7t7PDU>4T_g2|`kVFak$LpFHl}iixN*Mvyvzyd9RYOd1`I-zT})C#F79tR{aYh^=LLu2xL@1|yecjz?H)(;0#SD6~ricJzM1wJYRyWGKDqMedAWW+X6(6p-&CTIyaD;47gY=Q~<GR$bpjVKast+KexgU~TmNNSG?pr+IV6UKW^(1?54NB6*4jJ_3a$ygHbs0^dL(nR{AI1`#MB?iznRj<_Kf#%=|h4v4~nyn{Y4#7Y+zbh!!ij)AkBQ08a9+nPn~6S5v#A93cHZ!v_14uJY5fr$YpR%ltT?9bT42}SW^`ibCSfk5J){>CuEVI4JIlC#N=^W^cdt~iinYXSsghISPkK@%4%8WS}XD;8kxtiz1GrSlJvsS)J%KH8ymlXUu*@caR&!*Es2M=8|r3pCkT(6c5G<J?h(nVN`yFR;N>P_)7KH$Zti<%O)8LmeSK8)XI;v<_P8vqH+aR>Z>ZWR7>}-ojz;mE9<dn;1{peNgd!!XCI9(pf?4EqUBO*;%umhx}SdN$d$ALjm*M&M#i@*RM`>8QFrG%O1^Pa#0Y1#DmKiGO1hT9Cd4XHj3T7V2;pzR5(a$U=R^)sQhOQ$7~<ATnS~PXkA-U*wz9-cBZTBJxX9ZRyAqi)bYmYNFCZlPN9jl@;=%^G|eKk)`|>zLTsU}km?VimJF#C0;b^as%2sP+EtfO_fOx%XJ87<(IGlhCd@JaFHuX4F^v(q(AsdMgRL%XU7OT{x%2OZB58zf^jx@{Y)R~-UQFJ(A*qHo@xhRC3UIg8<_*n)$m`!fGK>ZATB+U?_;+}0Oovp<x}O|=^>M5yj8h-I@)naFS2S*#3m7<<`DvVy*>XCMCLbqN7P234zclO5&>hA0$F4QMDH1lRe<2AWBQbd-=1nh8h;h{E$~q@Ak^{WcLBA@5>+^`9%@d&tBket+?llD%bzEUlW0%!5gwb{$MYx<IlPxY&i>i$r`n`3pA}CHY`rqn^<M6w;)<Y4mr(U2ah3!#{r6^_7?hU5dJXw998kstGFa4>f19npaq4MTZYxZJ^JZYPH0a=tv+AYM>Dxk}*t|>aYY^v$bO&`f-PM!BQrQ_AsvW+<g^5aP|3t2=Ssw!z1e*cH<Vt-F}fD3!5n9zSaOxL+8=BE)tECsG$DuRf)M_WoKTKDxTPHPX%Ql}~Wf;uKkSUWka76in+>de8B<6GiGOiQw566O#$+CcUwhM=YtDj;nCA+)5KfE7_-Q<j43PFiG#5il4Vn2&w4O5pus-$VW1>={zQY$1HK$7ANZ;Ldoo2H-&PF4n2Td2*cVC_p1H{ncqE623?(v^TZCO8YblDfIhN@FHwTdY$2oR?=!Ku{H-BCB*5Jg9C6Ekw700Jpu%F`|?IxN1g?>U^6J~9E#WKA=vKk77a&~_ykDxp($V(%<5r&9qJR&Zxqt(;}wE4_X66wt1UyghtON^f+^>KQR6>SXI$m$+E1-^kj;L}-E{sKJEd#FnS^+XZ?Kw@lwjYnOMdK|%v)EV>!T~c$#+cH<FI~(Gf#_j-4tUa-aTMjhvV;-&w6tlT$~G4ZmroQ@q|cxKKTgYm^NW%U#>`9p=F(EN;g1DU-9T^s<i)>#+`4BLk%#x4bGWbj7zxWHV1F?47D0j0-Bjq6Cg*k)*w0qBfWYV{U8!FfFjU$Sy~g>D!KPC5R@y+(@?dUHYkG=27~m6(nUyL^hjB?2X;5-JA?KSg1!1jyu_Odc5htZe-%|b9nr^j(*^Z6Q%LhlHRhsuLpQ!BDb-GaiNRBDnX10wkZd?U;a$M5!JJCk-sxuyAWqqSF*bC*fufOZ)<592Gm32q2Axm<79q>&2x6<tn;Oc@io)qG_4*wcIec>$*DcTfO`(;ii3*S=(?Y}QTfrk|@$4$ByBqVnDXCw}P{9icFz_M75Z!&(uphPokA2VeaIfOzbB06+1?>`6e~8ad!gIP#yx9So27d{}hR{@rbs6jJ+)C)4B@4o4g^atB((lNVUA<n6jk=>>Z?ZIK#XvehDNSo;mt+qLvrgBsDa<zd)!AsmW$Kc(;>5xWHsVuJX!j(@JG2rcRJ;4<d22mbl<hKSC|!1KA`Xr<Br$OJ+ZC9nI*HYTml4sR%XL9PAZTbcFsgD;$U@g>LP!<*v6)Ce7K|^q7F8Os;>vhAM9P@!pq$&%{N+j5lf{MW|2<8X>-b=eeI*EE4nS}(XC;HoFVtSc$#Look~at-BSGsj^>u3?mW}wVeuKKFA6el*J%3e0{4veXPkOX_PE>wX<oae-_me6|6bggP0EJWzM*;t|8r=NqqaApHxrNz;x{j=I;>{Sf0jy=(yOl^t^*5BbWv1zNV?8C+b5F8B82JL{Es{s5_MI)I(<pVt1Dc~y7QR?D`){7y8Bup8xKQ%*CbD!=s5{{H44Ec|Jgl@42wUoS_b9{KbdBW!i`*9iyymml3gg$YCq~4d1p;8LB08s?DfsS&bua8ecy)0f2$JE^qU7x>aD)*+_@-R^@@%p)(^)=DfS3;kz`^r`e~z<hR4>^ODur-K7KL8q2j=v4dL=;eL=#z*v}-=!Ab`@$OmGC}8(lTC4bq3<S;HM6;)P4}*qKTbpSP)0dUqqkypgK8WF0dRk5mOqI<-_TdcAwY036JYQVF-W+ZwG^4>=jiAF7^2yMx+97<5Jw<cpY>{r(dmMkQXUC#6mC<;IkIr?H}smEw+&9|qklg+V?loT@XXtvj}`NQ}68yc|?L=5p!ohYG%Ol0Rj4jEu?vdboAAAVrY(OFwWfzy6O819(qh(EfuMcOwBK(O{%OqG!T-Hf7_QOvO!!aFm4t3@YJJk$VZk{mL*btP1^T=cr~jvP!~r7A^#iY+iG%a>@o=FX6m-q#U~QVDAZZtGY4)-C+euFcwJhhAH(uGW`!9f~ES^HYflTNu;o65;>=^zHh4z+z&@CkSuEk|K)BG-ufiO9mP1mVbrG_1@S~(q=ATellT}F)+0~-N~aD6u)6EqRJ6IKqMtX*`!|#OW^`Lob%J@!KSD{;cwP+%#N<<ZSa2}EgBpEu!DrA$GuD6dEnSUs&N-|ga1CeUn~a*3J1HZRg})v3@Ejx7zaaiR3!e2DlcF5_Zv~_@WsVwy%&rM99#f#`ZX9Eqas2blI1T_DOv;yKPtQ`RG(oig!r8x<K66VeK<$?HO8Bl%4GFO^lA>5GToO_9%HR1!zcfjQGje<J{p;a9k5r$y3p1(yJ7TH&w4EG2>I+r@E^49C53&RK%K%!s>;Rk1i$;Fe<;|h5`_w43Ny1!*32nt%WR|w<WOZ3Y%cvq|K4Q4d0ysx_;W-K&R#y(b)MCOB;ms;)&>(&#6z!l`U;E_jS7kNxi@vtp+x(v+alBhcx`ck(x_%64(^k;!fjlN-Ukz<fBRAsu@cQy$<6MoTe#U`;b@#WDRdLA0ddG5#RLET&1@5a=cg|RLuMMz*lc9D_>WiW2UJdTHJFNnPgH5x_^hu-jNhUKH5RjelRm&gm_3|VFA_yxBSZ0aEE8&wC<>O%a0{SWH))+j+xCx(F-un)Rki63RYeOc{DbF>wZ^XG=S5{8_tz$vr)2PB{4Irb{j-7i@Pc`n>vEuq?t8JYgg_{4Uw^V527t=75?~OJSBwGI_zov}b1`#x4o~Eyz7AfJJ>cOd04a-}O@)WXo(n8p^q2P0+4(6Zf^{cH?!;##$3+a@v0$CnkMvM9H57T5UE+3yzPMKkXZR+~2%6ACB#k2aQKSkK<ma%%1eQ=n2NXKP^r0N>iRmBGS^e*|%XEG&JM@2W(bJ@Sv9rU*BqL6}I2r)`pWZf4-Y5hVJdyuq@AUnidn03bikDy9-NDfg9^r)&;CFLd2?<oouK`xB1v`Qeh51M&#7~i$}+n6(Uw9by+NaHLB8+-*Bj<ItQkcC!Ix^PDkUDsg70E{ra{9R6DD;?9+av)mK!P)!t?@I`uby?SVp32POm-oD&MPKFsiL!F(KX~nY_uLaCOL%Kn#eZzcB{;$#ihv?%;)skCY40-rRCTIb62E)&(Cm|69Y7|8hKBn_iK^saD`i<2*858&i+9rd5ozAtV09*tU)UaZ3p>EddFx9Q8t}V!jDG`2q^3^V^~6<zdiV5bv1TYUb+%u5kDB^U;u&rT4EF1U>JQ2c_cJBj0QYEI@{J6}2%2Cig>i#quiGYHIPZ;hiCLo%H>zva0%$!`4q{>HLj`{0l-%Ou({Tmp?eoNHl2PG<Kzt{^mwiC)3g}}>h>KPU@#XXcH^n*jemA&o?Qsrb4RwUGhxMYD#r#j=2vMp9{h=C4pIMbV#UftC?z5vN#9o}C^wh!0M^gq(GIh)z9s^UJ39-B}RZHC52yn?xs)aeOkn<pQ)hxnMRdg_BH@wg3qrBXnh)6G9U}enk<WY3zX*#OhBw?<%{Qlb5z5vAX>@xXqeANw#1?7aS`PNf)7~vaj&*l8R{kb23O6^)hhVd6bil{}bu$03;B>9ni*#=5!$j;oqAU3T>qF!dcMkI3_uX#y_%2?w55#KSjOj>U*ozhT{Kag>H5vSM7QfHjc>4$*XmDJkA6ag==^bEK&k;k9IM(}0d|8H{TPiN+G$n|opXB<f9Awn-VU?=*wgr<9da=JC-M5MUYDdn|sWM8Q5c~t!)9JzNMnrnY<Q8aR0YxXWGr&Xnc(cY9tl0(SVhQ7C?7@SfkATmSN@NJ8FTE!rS_BLG?CKS2P!#!YVa3fCIhWqNkyMMmR*CDYe-iA5X6W!=3%ge8Ez{gR?&Gnkt?a`~3lJZ7`B|En<{ez<iED*{I514XzQ|0MyqCT+$u3~bU3BV;PhIVk4lL3N8A;{*WQmt)-o4wIauns6`>xHu1LEPEe_e^?u(tTa&x@Bt*M@{C{TYaoJfixN;5BY+b$p55DssKPj^MF~iaW=orQ}}8_wsoW0sfpJ%`o>5~)K)%}&1+?jO$eVFz{P8R$5mBJtaWQvtklPdnu2&tjHc@&zBDGN-8mWlwN`W&CHjwqWJ0Yoy3qboP^CJh&qo&9cIH+qd+N;Q#fU&x#4<VILSu+%5OK9ujvTnCNl;%YToihADGzMXes%!gB{9uyHnarP7-W6Yb*U=svN_6DV7A*aElujGD#(YQOE3QXa?Nf%aZ)mB*gufO!&FqxqnbT2#{5D=-hQu9P@5p(L=jm^T&Du1t?|qN_84aD;xx0x<wQX?NpzY$Y3XP4=TIbn$9K#BMhlxUA(nC%CAWJiA3b&p-Q^gTWe0{?e<*+)_x4xRK-fzso|7wr?&lwHZOTDIpMgvttf#=J$%ICS3@=&HE{(7F_}REq9b(kjF`C+e<KQ5-;z%jMx4EzLykz)(9ko++c9-zvQ#51()xG*%t}_8MU@N~3^Jo^+MDY<6)qRrU^BFg74`<6Y-9~SFvqA3ZDJ%hTh*|Y;YvbjyKUnB&Svd9%r^btDRw6$|mERKSbl!9ne&j<gHwAJ@*xzLOg2@D)TePh3PEu$(i<hPp{o~IwYUbzOs=3n=#iqhz2slm5WTTw2!=Z7+e~uV+oRQJ$8vz!+#2eJsGJqI+kc^g3-b(1NtH`Oi!Q(RT`fN#ad4o;z>^0GK$JPm#`dJciTzCa??F%Trl9Mr2cm=!zGVQ;VVKMCXaUK&T<eW6pkTDe_VY>wT{t<boJK<~ZwZBKKrc>}1{9NNn69lYF4uf%(qu=1?>KYF?@~!Q=AVnCb|KShg(pg5@!Z(MhVaV5S_PQp2pGT&HXpV;424K^T-2O^)O%u<jW2TxK;7P9FT6qKyu!+^}A}6P}^80^<FeZ`>^uq$n1nhKlq2l-f?pA^T=uPH)tFIARaGlBCaKZUcpm&C|vHBis2ZKr-BklCTaY>Ds`_QE#wiJe0W?e5>XUe2%q0Rm3LNj)fJX(6%cASI0RWjK|Cvkd?cyz%@G^cVcz79po-w7OV<zr*z8$NbB4j0R!JSq`0E>ijl(I0>*;U73OK>`c!BbbScg?KJ9=v%wFASpf?8_j(<?HWDbSdEJD@%a1|x6vc@B39k7D$I>jD4If0N00(-+`{5mAA3MwpYCK76Kl`ZouuE>jW(^#QM*<V6>W6?q;W3;1sr@~n`gA8>>*g{96OTy>U;;h=fE<(EC~nhU4Y;R6jh~sB&9+HXlZ9+qB0K3?^-tam_vE19S%&NNDKbtT|Jl1-(356%abpCC|#tlb#p$R3Yo<X7DFa0vLATHkbW!)>|d>vnPA-&|1qgk^&jn|l!mimp7i%{<MW#IC`20y@htXT+n-c8b?b9l2|3S;@oS%7!Cv6z@Ra%|&(Lfb#crmSs&mkinDtBku$~EbpeyTGzBtI=0d-|CMu{AUyxHLLG{9ec6LIb~7qKe`<)p7-(mHJq=hmB;47u2q{t<a2D~f}WKdFmsa6D)m{@2gX(wwdc_pbCXknwzO2(>U2&}52O@BTjtxwMHhVS5KfExK6{jYCnL(F|U4MwW{V8T%iGuwwYLdA`w3pRzIe+SJyJ3}{U61|U1i(@+;6e^K7|w(fODBEziMz}uZbvWx|iIYF4oSQY}Dp6zpoSg^PGMD>#a&>)?Qay7{%_~V(P6U>8Bc@JGVp$35^_}Upl=nVG929ECBrlkKmcIfa6N)N;C3{$f2ykRS$?TNwboF{ci$$6>MaE|=UDSK#Nva|T1)?YRHvme*bQC;7l0G`vlST2%IT6VhyPOP4s?)mqb903lphs+rlx(XwRLDSj~M#Y8K5#UC$_9yTSQ(&>GTI?mwh3JUfbuLrs^3b4T7aUL75bWk95o$2}F1Av;fk1)0@dxVER=qcOjCcp32vwupnaU(Fh{#1aJO;1ZfdALdDQyC{<?Uj3eGIUH@TCN^x1&Vzn$)oy6+ZsO3PIjx%Qcq{j;-Z32~ut)(1?lccToK{9FdV{HGuiDIC?mJYe9CT*sRDhqO8eDRDJ+Be-h<BNKn4*7j6G7p8YX)!)B$x4iq2R)ZT*g9IIpO2KRsNZ8?nh&Hy%Jz#yeVg<_Dwa3?Yy3e$-Q!UF(H7Fp96E<i2@{G%QPCD0to#FCv_qE%Gni(b;^!RxBML)Ot2beekG6R05Of;#dlpLJy}1ncTg_=7|m>>%Si5-!b|F(Ops&d*o(jYa$dS^aUc!uGRq>c3yYpU+R3qd*C8ec@&K`6mGE8)|yM2%dyDT}T^XN=>Yr<J2;qTE4WgXvcV0UvUEJ#+@t~@Y%^qHe?)&F%S)T)V2JNHf9rj{vhN}VU*1Ef5R?#N<AViHk`97HWBg$>fFfh2ECASDMzv*FN%@|dE$!6g0q_;fQKg<XAn*!(83Br2a}OddyY55C?}fMM?hyB81`#8m)1hqWMQVdxpw1+q)CVkuF&APZrtQTK@VWLXeC*nQ1l_uolySuLrGC@f=41^fPzECl`hu_sa_pkLK(9qC#UXo(+fbxhB{MNVndc~Hf&gQhMWl$BFT#28F5_vfP$m2!hYM<cX`Fkr4G@%Pyj?G)-y*GsK8GQ1wKZ>M!N%_--^qzZ+`Z#JTNeVByYqZHegqO9D_@%iqH^!wTd)lnuAPSIh0O=PZu`ePDnw>7w~ADh#*W!iOPyp>;vmj8)J$5#!wNE6BT6C(Bh0Wu^Xe6&+PSNM1<T5n8j8ES>B><QUk0rNxNhK7A&QtvBgU1*QDs)?%#0F3_u6`Q+6y!Av^0+>c6r&y*DN?pp$jj{<{v}uSCk5iEACUeyk2SyABjJuI8cO`G>v~ihs&O^m?=_f;>Izu-kBz-W*A=70}!J`KIAuT;ee|y+Od%>4R9~exvpxZbVILGXnmUaMj+YHt6K}6G5i!lZYtZqB;s&SFl{CW5Rk&l~v8AWRJ*>tg+@96mJm{A>OJ<4UHt~|KVaM!#FzzK={(CtCCW*TvCoekySr5QH3|)zqcfBFGRDIb5Mqd9=JOwK(LKANC~h>2QB_}i*CL*#<%O`P1Q-b{m(d3><pg84oUXJGVP>nPi{ER0x`S%Qo@oB&pn_Oy8e14sQX~3T!Bo8bE3eg>opkLSt)Md;!ci-oJqKo>Sk1t*l<Q>5%JZl53i*LjDkAH^Rh(hX)l)7Nk~oEG;ajb9A#q&v3FA^S)#}gLVJv0L*YOSw=;?*S4X5WjNa3WBpYB7X3)Z_L*a)?aiKZat7%0QH;lLQgHgucuTuDcPM-2$*B=c>BulBY;OO)#a!!~5w6S$IFV`>OadcrXSAd=k#i~Z@N6rRHjj9!t8XmM7ECaqAs_A_ocpvEr?zD`B@vLe83*H`Z?>ksCVjPKS+lIl!lwE#t-n{|r6a~SUfJ&S&c*uJnldQ9l+I>X*h@&6d2fo2!S{@l(7X*42Do4YDg624wT$7)7N+n3ChlY(14_g7B4-I|Ru6EpFzuZkof;N~PY`J<l%U^2d=6IJamt(G^Ley!}M96EPKRF5LKU_A!{KcZ{&+Kyy0s5=?xe%5oTwG%a;D8=?O#ji*$~2WaO8zjDPJx1KQ>bC7rM*zFn5x;usb(0<SWZ%}*sh_GHh=3-MKp;WEVPwbCIAq!2{<~=h38TeC9;h_Jem-8s{u+~1h>d)b12kF?`zM@u6B~y0#yDh#hJ2%eemibvt-D)f5kWNbz^|)exL9l6$R(Go!yYB>l&@ql`{N59=+Fi`%QcIX5bR<csm*%n=`0$Khtd2Gi;wP$?|*bgLOj|<Pau%Rg{`o-<)QZyc)(YfJ5t}a7mz?wN=<Jx3zA1HVa1rJ)|nl<tNM>AP_Gs54}Ln!^O#3Zrfg~Zlw>>$csC>SvI(toH%P)Qg`-s6EjDuN}u>DcJ@NjrF3REuutWIMEF1s#HblMid2odC_+hnQ?7)G=4={7fC_5m23XQnVnKW6J5Az$Ck^R=$DaTZh;<-L(b+H2HA$3`&aS@sVdtt1e30!$-h=JxtKE0_;AF=;<`U^DEC9VMw=p-B&eiUZfENolJ(*c$|8)R83S_R7h)q}Qriy+bZu#I!8R~E_Z#Up-0cJGLovN1g6f{MRsrcJ+Z}z8q5?or&zvhqTYcMU-+W;tu+{-z2Jrx!$Bcl#+Uh*J#n^EejQ2(HTx&SRsnir_;q9~aLYT7Ef4TL|(+63*`Jg?GyaPf|GS_Cv(f&pd5eeaE3390u--j!+-={ohlTs!}Ppodt+&3>JidyG?u3Ur||K(AU?q=hYhf%m2q#F&r%WaDr}+v+DoQC6ZX1Na3`;V&p6So<s0%8OznFxc~M6jTSTuE@2jRm7skeA!^S9R?E+uHuE2@rRo`GBT!*%7!lj`9r`_+`Ue`CSy5&x|--%zq&(rtt2Ro3;xTEjFIgsfqI?DWbkK>5lG~;3OU1oAOo7pM=u8rkuo@gW71~__V<9PoA(!sZzM6}Vo~~7IBqj~e`l^PrItV$K(iRyCJec9X|IvCnr?L6x^}6-G1<<|8B8d%oVt|T$5+Rk<*>v~zDO$IVvgX<)c0dDE9n>E$~8_j<rLr96EAZ&%<V)?t^a}1XN!CF-#(`g*lf&(b_!g;vi?Q16sS13D^Mlw`x5^~=P&(}<Ok!G<yvky0|b=aO$6v>M{^}%O5(Acl_sottLo+z`-=cX1_Eb9trY3v`QS3bAjWGxiTTyrWX7)A=;p=Xkra?*iKRcIiXIeMV4E0SAz7hTgPrp12-m7NKp0vo6dYGq<u!{1GAhVv%0i7=BqMGol!))_tjZ4p`9SKEQPsut1F{GRa_xccJ!~48?YZ+9PbqbsY6Td16ugpL39tUA3e_M{u>DjM=FE;#Vt!CLoQ4=|a}w=<B~XbVNEd6!$jMy1JzR8Gh;08!8b!PuwHczdS|rFyAljoNLZ{#86X-<FjwLAUVw`=-#3ga)GBbpBd)+YelpW)=&t*sRIz;xv9sU69y&8n0-J%*gfb|P2&r)G7d(=5HMRMxKygJ6^tzNXv<0H8+Dv4vvm&>Ekez88bucr@WPTdr-vmkJG{2a|t6&`<X?@PzwEYXQg@qM55JqPkI$0BW7tIyX~x@#50kkpo>^Li$a>3m3JwChQWTyMDB*y4i=Mq|+O!)Y8xGh7>S&;5y7?{nb{_UuZw8GUyEJa=^Zw`RkrI+;YG`p?K|gcA9(M>K^h#~_2&Pu`J<b^Ql+m|Kiil<yQgK2gLs>UIl?_@O&E46KA82i4vmsasvNwc~G8v7wVzpVa7S|C&UzVacQdI0azDa%nQROf}B9kAaC53kkQRE~$wvU|E2fc+K<#AVHl2Xn;xtyTeu>JettBu|daUHmCs65tl?7v@mGS9m)5wNn<H*n=B^a70#G5J$iiM1xawA{44lQ6OF@(%Px>!HTY~n8jw|J+pef6!Di6<(V#{y)K4V;_5gyXG@!|a#pg0+j5Mb~QVRgDDGe5~C|*g~Ag>pUWA=U;#^TqC$(&GzFOhj*E@b!>D1e25J1b-X5|IXNbmZORb_PnFv5+ef|E+-XrX~at`ekz8cq5EG6fpAx;_qpQ&;mG6Bi&l;;KW|1P>sf`%RVg`ay!2e4pdM{tnHz=Wf@*s4RyA!0++e)hD{UwbZ(duihafDQJ7uR%&5LcIQK>_#|>I^#fxlMdcKwW6i{bA3#u=Ln(Y|s%<4e{@!}pT5;2yVH(#YFqeDSW%5}^quW_!$$Afdvaqx?>_v<hP&*Eo@;5&ON{Fs0p?IN4m#|+!g=?Y#gD|uIJ!Y?{>oY-i#FFcd~XF#=Axf>K5z-lGuCcSI~!M6I9|Gq#nNlmpS1+hU29_VCK#;LZHIAG4(E>$f|H&mSuD2EX*o90qs(G_U(V^26r;_97V`HbP0peaik(CJ;<!qUP`SmrEYOc(ryNEBsPEY&bWVk+gA77Ux3WbfbZKWq=P{b61x2b~%GCsG2z?Vp^SACA(OdeK@OCMpj9I!|JDtPnO358+-``BewvtBBZ*3SaD}aFV=fBW)o+49QX|WD)ba72Hpw=dC9UsRr<+!UZ682t{hCmrq?PA~q9^q!ACwERo0+N6i%CCCstLLC94iTg>dzMuJ}2h6s2DM3Is36IFo<T(e+UXmt{nov2R=mS7c=P6g<~x$wY8lPW|YiAl;B5IA;6X3`qn*smmtnhA+cEF?vZR`GlH6z(FjCCV-4<HhX{oH?xa9thr{fJazqgY7M_qT^MRNjesAl?9&BL?j+X5Am?Zcyhc+`iyw8<~a^LZbT3Mgd~L4o98J*-v#9@53MJ;^p-af1PRu>g+X5#Hk&_RJ6(t$Ac2{#W}MR%o<-HuQ&Us|J_d-nyz4?vL?fNFC<T|9nvueF?mA9kNcAGBxfLN;qzVCVISx-){!p_4;K-$SqB!;zxnZ32Z9s1+M!f>!PVN2ecKX~!!5Lm17)E7+w-D2jwomvx%Sg98ESqKEwCJs@9j4^Zc<~kN<aK4*Z>#_pM(r|7$k)^2qj#%g5<|`>Fp?Z;cpleLaRgEfoZLy#YXsWcb6$<JRcoVAl3Z|d6su4R`7`x$6%)C>@xwQ&KbYan*Y==BLW5*a(Tb>}EO1S;o@K&sOpM5D$V=uqcPE~I0O^6l`Yo(X+murkao1RNCo`b_-$W9bP93sS^WGULW$l;05H(Onf<$eQV3^|)ah`}9GN@T>yyNAGw8}*CFY7GzCdr7E%)#`h5C@4p0#z-fr6!ryra65#;cj4MvF$+NO6u}(3+O0usvC18m1`vkgDZ(MPe~YQw6dk|Y5@?q-=oQ=rCryCG(p^+Bq|BB)-ZaY>|<LVas3`-O31E<BaLQuqMJHZPU*K>;qT@glZCKJ8ZG1>ExS@p6Vif=Sf!{gdf`j+fvw|;-lqjH^O=2YoB6_iWXsfxV0;LdF_9bw?Sdm&ZUk?d4r*^9T%j!A9?9?iWx4l3V~9%CT}A1WPDZR!X^F3{fhs&lsYagy4axcl=cm^-9gGR@D4z9^8tFIdu8sX17A=IqFA6nZ9e7Nm+>y^mB?q35u%1dt)w;%DV5%Pw52fYwvD?Q2j#l4FEzDG%jGK3np>pfm^AIck3)U-+#}A0sSOw7_xtz4uN`J0WXGq+{(5C<JH^x8H@E;2hJ>sx8=7t;r+4}A!C27cB0-vFxG!wW{RN%N@>&SJMFWggGh$T2yKJg@C6L7LDvk50LNSFkkJ5ojkT;&H=Qc5;!C_21!sBH8k`}QZy4!AUM@r{Ni-)|~Pf{1I-LaG65LW1F_Z1@bLl9Q9<%~uX!c<n2VHI8Z&CPgNZ^#F`^rd3^=4cmlNQd&K0b7A*>NQ1K=NsVs>38c&d)%A-3m54~(e7~IG7z2M0M4OnjcTaqO$dRl-L_Fe84_6M*^(dbCmyfdSxt?Y-t20DPP20`A9;xoWsE8im#Y=I4O&(>r$6(y-M|u`mqR~@YsmjP9R*7`BQ`!nS%rR0$T|oYEa8<qYzO_AFb}Qj!Hesgb^C-6Z4YxP8bN19`Z&UmFHk>iR1m>GY6W1|un<V+qC=nFT7UpDex^~L)m#OwUK;j_MhKRc;u*LJZ%VE~|#a&-Nazb~b5F3nR?Onn43g&oGl3U)NCoVi2N@gEt&$SJAbNUfofH28EWuBF(=oRz0*FGUAP5LwfhOQRH{Bt4gAEw5GiKtE8BkYb@yYcAN`mgSzU$kT!wdL}v-{*#_OOJB4y!%KqK&%G{(rsD+)QoBkXss4jz+81=ys~|vbNoG$Y2--|RM%K!lmnhMoj<?5AvbvLmw+cTDwa7=&}%$*99i{|KwR;k%b^3~>U%SrQAEVc&&`s%x|DnMX4_U?JsLQ-FcKg+yOfu}B-r<;v{s_s1vO_*Z8>US&^SNsL`{jrrhDoIDAEd`!(`A1^lce-@(&9(W-qkGR$bxJqYo=H1C@spgP~~Y0j^dFN5wCuK<j-9MQmqDN-Uej>HyZb=$(D}=PLdfbi4tsyndvh{-&BjMW1`Nyt^=m9ZH#;=DE{EFVXTHs}%dZB%|v-p)+BC2O|k6*j^go7Vo?TDfAwHT)*<gdFph<?OuY^0^Ki0aD83AS8Q$&0b!It_x2s{LlEW7Cxkz?>M6jmE)nsvnqCR6_(VmMZ=XwgW|o+Iu;yt!QkIyuWnHFmM|D<N3TBnNDx)5IY{^SQt&olucB;+E`0)m3Pj$a>768~Ax?Ssf1zW@>?ezlXtkM_zF$+BjiAFH9*aJF3pxF}N(pqxL%L?b{E)%SF_Kzt!*Uzo<{GrBzkH`*nv61fq-VQzVTEJCMb`k%=OfJW~<DXCB<GtUErUwi}t4H}pZBP(M5Q*A2_BMQTvM~($V$3DIY0jPZXo=idI}d2Nj)*jTMwC2Q`5ajDA&B+bD{#h?uUkX~FdHB^2&lA64T)8i2?cq}6ix(#ZZqf&%Mlw&S09O&o78XuHgKC&buo3FBY8g|Fc6Z7G;(bvCbWvp;{S(M1U>m#3-Xx26~bd3MUFGU$mIOEZ}(&%grVbj;Pqp8vyMvuH;8p<;PzQ!gQ1~uV!h;~!)1^vDddh~eN2Fu1Rq})xR;X*7azV!IG~iT|JW3PWQiu?Kt~x=mingnM0wLexz70vQ25YayI^zDkLE{}GcJ$23eSsf9ngYA{6TYThMQ!1VV0E2s*vJ!g`P?2P3Ri2I+zcK)Cifi^CeF<ai-j7tv)5tz*GGVRqY$YQYs{<B_V;(IA+MEFl#&ZG3inbcq<<%En9LVyq58SLzFZWlQpDN3G^$DsY=C~0iTvm8it_ibXSqvKuQUq+XHMcEHn9eL(n@_PL};a<8AzzFY$?%3C0Lj!kn)1hGh;vi61bcds77?PIa48bwa|C_txr&%z+n`7AnsV?p{GVNlBSEGt|+jGyKpW){c0;6dZt(EU@|$82juIs%}#H#H<KDdZJL1+Nk`hLE4N+#*v+7)QxWLd#WZzO3V#cW$c)`YE++Q%3|et^(tM@YFpr%h%6rHi*A5TMfP4=I4+qJ#9(X^(x(a+GH$uu!s_ldMd*B`mmvX9Lv=s`1tb$XTCb+pc~*$$vfZI|Fr9Y3_h7ek8862&B-H6D)hwR&c5pb3_r+AgLROl({gavt;Sh{Acly*3f{zfk|G6w>E5Vaucm0!P7e5+0vDvAVL$Y?(JdO|i<Q!PAkpPQ8pLA1+%o<}WuunrwK#G4yfaML)@g+IHWeRPol@5QKG}gzl4C`or1gK%rzE5Rj<N%^*KQ`*pX{XGJj(<#q$bwS4k!s=;7?shbf=DX3$XLYxCMi==k#T^7zZd23Jj0?ORRr^NquH{nEsJNyhOVUwtsZh1!R)`9_h+nEa#CGX1{+)&DgcfQY<oR>>K@-|>9y9~(+yeJr$YXY9P2<@0=H2(=rBaeHT3invI{Kef>%2(_af4#WgrSJ<MZH;lUv>lb-Q*JaJbkNvAEj0H|Zguk5GmYWa4+j%6nzNW&k!KEUly>s_$ZBsE0<3R;qLH4wiV$E#|=UaI>AtqQujbM^9&FGOTjp1z*fyQ3UU!Pfx3^6ojs$0hd>n`74`^99SraqA~^5`HhAL!BEwIye3t3&BEGZ%x5-}BKb(|br^R@1I=QqL%&2$&ig@xk_Xp2O<Ai2ee3xV#K1|rh0=V>$`*4E0np2vinN1xL3nfd$gMLKYmqY+xTgTv%zUrTy7cXCTRs0rD!T$05k7Ds$-xX-WzwcT4-O3{0T#ckdo}}6`DSq-x+q&*-zqOW0?iMDWc5=hi*P?uB$}!fX=<!FQ-jOX$yk`s=&EV-h`4;3mUNFue)Jvy6!GARxVHOhiN}{yaKoIG1#W#aRk1`=jgc5c`+<Py1p!!W1}@dh<0`+|c6}O6BV7e9#VOr4$&{yWCRdZKD^3*m-mXX)thjv`F*XAsXvRIf5c5Km?#j>*AxDOi?zgx}H=Kp>MFOyi7Rs1N&=T^>A_Pur08Apq!u1r1CNChUf07#TLj*VI5-7=OB@uJ?b95|6QqpIpf@v}QDN%<Rv}2Tjjy5Lj;C<UcOPs;{Hyu}NHmnzf3?0}+_bDH?3AhdzYx_uLjBnG}T+tg%wajONZS=6Umi;j-nbqIgrKnGd^U0dolJ$Du7jIE0*w!`Lk?lkB4sMH>q_JpYJapn#{w7jp;Ke=!3W4!qF_s<+R8V%NJuSfqu7`1HyA&AdlH8#gb3*>{OInY1p%-y}v;_@3E^r-^b@Yvc3DD)&VJqZz`ejs$S|T54MP}Ky0aGEx2BI=Q*6)sun+BM!e397p8s}nbbExIIC8Kr^#bnM-I|nI@P=Y4I0afOzK^rxD4q(zjg2XjU;?_G1&E`3LcvVI`2&a^>s__9yKiZ8jl}&9Vxt5{LonRX++iG~5=`<O{uX&lcm-W(KvpUYW($E}e71tcuJi^CDK?2Prk^pYBSZj-tEcZaqdzhg&FR}e3{HZ)|Se0ZQZ`9vN9|^}{LkP8GnPPoyyo&uC10R_30<|%9vi#Td=bO(VLS9~GeU8dAyAD&N^9!YmPXSgaa=d$+2dXAcwxRq&#Xn*%Y=y;4iOGH2_#ZwT_c%a^$+bsJVj%4b9WW96dy2-h>h7`HlGXa;%nL`6-Bv>6JsraIctB-E)(YDX$O#Rv0v&+DJa~1`B!_pTj$q)91}!nV8w$p*GQ}w(%GEiM_*k)y#bmL10E>|@!C4Ax-ytmhdjHv|QN5AsDqbU2?Ah{apES#0BtBh%I48>lOfjhrnp{(9Nk>rgv{!~W>G8NLOKpT|@D>9pe{1iS1BhiM@!m3pU0w5D2|gGn5kNkvNyCn4A6^7e*$`vC%8ts~dEJ*cuFctVqNN^&<+)W+yG7igloNO7H>E;fcdg|XzpQaByz})Gyi{Rk*<nqlWSZl1$2iFvuUYwLZg-Z?qa<O3{TMRQ*?BBnV#lK(3aVHhLSFfy?y*CSD2HE0P--`Z+EE#RMcp<+*&1f7CK;k^%%wfI!LFq*xe4U_0x*zgD6p~fSlD{X$1`5ZLCgGZ@+(Q0D>*<GYutJLTYt`X`K~f-%)7g?dAdBk>}!xYti$GM6RcQhDl0%}GQ5@P0=#Rfq2yUBY2QO_k_bPI3xWa$9?JOw`}bjBm(<&4Hk%Q{AkTZZ=gF)Z#t;UInOmQ=T%vqHCHU3~MezvL0Bho{&E+`lH8bvSxX#GLVYtG`J2p=W;aCxhV^c#)!;2so9-BFy6zvw0ksHDi-|TSIRc-2;PItUKYI0>_3&2z)QF;!*#H;rzu@o~LAz$iaj)M~6>6*N}f4vtXHMTLn!QL%IBaUO4o-J|I%Zq1c{4G06d*zlyZOLU0=-KVu7=4C~hU#Uj+z?BqY>PyUND30#S5KCo;U-}r_(vrwit_fNXa;~cCwCc8g&?*jcj%@v3_qecWmm8=!RQ74$zD5K${w2u)ts?~y8g1zztjhFqN0XHdI)W7d<qK!_>N~C)UD&BL!f|2px}6J;^_o>*zS@15I9p!nrzd(s1F;^VpS1{npOiRvJ4^a3T5j7wn)S^^uKV#EX6pXNRFys^SWWPr|OSXllPIQ=5!wL7}}w<E_vBPPyd^hEA4aJgE^xCD@2B&b397yzg}#NOG1B*+KmE?ukNUo^l-Q$3Pfgv`ROUTO%>+<YVt1(8GR&AXYMw1P?;D4nh+)llu}W48Fg<4$zwwal{c+1)k_43c>Nk<N<m_WyJi}atVw)*57xMbosQBYv?c`Oc-BmXKeLd*R}vG;gNqGaDrsI5y!0255_PPBkVUt~X{p=5mx6OsF}T(V7y?D{p&qRRvwhUg{%OBGVk8^z|3Sz^sE|hd3O+hbXgaa_clQH4f;>&2Z-ihDnVJZ$WMvg>G~(zxAtiMbRSF#fnCeu=fxfY_K*gAJ{O6Okz?4+yk-u1aSu<)p&OLK7-J%$02$k%zp$mN$|HexugNRxbk2@Yn$w^2n0}1RI_E{@kOiK>X9GLP*%u|m<ABL(xpP9Quq-Px(9|ilw|7oNVb+fa4>C-w>ctIN5F)O<BaRpT^?S%?8Q~$UKXU#lP1e*f;(lqhE%{YSxx+}sraWn4N-yU4)>dB=QG5p#yDB8x7Go4b5kp*D$GLc+$LwU&-n)!0B?`$hZSyV}uO-N4;_I=6%MTo-&@`djDAHq2ODFMv33ar2FG=ceW&^o`H0dr`5NLT=FQ_`}x7{8K;epp1eU3i7=wxBzRHp%)_v;hHHhbkci!J~x5@7xu&M$c=K0tDqEKT!0-edXc_++uM_MlJa#73kU9nygql+UytWJ}iZ9zQE*<PAE<wq$Ki^aw54>g?fZG29@QEudAxY7!6Yf7>y5NJUCMg$9-25*N*c^V*V~5=8wW%?R-*%q?FEoup=k7{`L4fA*L?IS3=rlC0w-9<{6MzV;FNB+udh%@Bb67q-JR6v%aCB;<GA@ps9S6;LRv96v1_9K_W&O3Y@X<!4Gx`QRHd=MDE6BZC~t0ET@sl2m_cIEhurJoZINJ#UUM8`hWh~SJLpzRQtYU(<?TZ7TK9c7B$i9WimAu{t-FFVROW9LqKHM!Y*V(YP(FdgM^*o_1laZ#4)&O^d>if0!TE^vV2Ts#?zX7Uq=~Xk_tLUWkTrIsHy&(Nil2$W^m-aPU*6UjcR+*Wn@`rm?2}y)N<B;7I!}@Wmm}PSDZmrPR43}9R5~A=$fL245g>Afwl$sKlw*VMc?KXZR<@mK>mS7J_}JVu7q{J>Mr+N&P^z~gin5%YPE^|+QYjfZW0el6v2q5E9s76UcYUYppd0Oox>RMO_+w>Tt3_*QqS|l8MGQwUFgD{RB2mlk)B+;4;;S6>^s#u7gD*A=lf=gE5EC1*u9gt5(h^iI+EaUUNO#s>&<sl44yzMLJK2$B9FN<SC65(;4{B4sYv%Ki?WH%cMv|$#aLv>i&vw89?4o!EU*gIf<Hb7GQbR+CCdD5g<jc~l9}NLu;R=ebGt$v9k(y&B~Rhj@m&uqk!7ob<)0R~1f!*{JKOJdMJy0&ie;NSC`Ef{10kq#2Ae+v0hn}*nkIm}<0(RjZW~|LDY^V+6+1r`>zQffgwhpYBu$X+5SXIaZxmMuwqF{7zXaN^Ch%VEDg%oU66b{aML;+>oK)Q=(T4Az8L$&huzRA0-#5f-zfo`JYI~-L-ZK`8j%Q%NRERp{25AsHMt=fP3>jw*0y%lhTX;quTW)}hvb}C};7;4X?ARuZ`)8+Z11Vsm<xhmP(MCw`cauc9i&){72E@}wk5RR2?2v#xmZgMtapi-XLsXUVdfCI=!PWyaqfz9;S@7f`Z><qJ_XhVIy--PcJ`sR-AgJfA>SsQS$2q&4I$4RMKL6uoqT|SCLQ5|Ne9R(HbZZUM1j*k4on#((Fc{+jcQ`7ywX4aR534WJW<k^f`DgG|h@`-xtT7x)!+|N*U^eYhLkYO6w}|h)s>revcI()$&-0A^7^tM)SurI63lZ^gysoRk%-szR3gtmSx*WNW<tmP6Z=KHZd3CK#K<)(<;DO;32!+n4=`d*(4wO^eO6*yk-PN~;<jcR2A_bT%!z65t1Nc26xW<<%JImfO>7Mp#NDeF<$~8s$KbRHVN$nCZR4f#*ONtJqR^pezPv%Qj{9VinIVDJhBci!ue;~EG_7BxM{@K|%AWgBy7W&g|MZo-t06bE5&dTOr^47%`V>0K`{iASn0yt-DjEDbw=(BIcM+3^e01wRKk?GAVYyd2akb2Byz&vZ#R65JhMhp6G`^jO9-!SCzG}@TPz(f`NQg>#T3)X?Z4bbd}$7Wt+shtPFo-vfEA-Y8Wn^1#x1&;=2&4Z*!+Oc;?GLfO`v#2>$v(fRQ8QjaD&pK1O5!ut>4vi@FU!HHo8`O3LK_(<stTOW5MiUS9R^39B)b(xAGS>UZNdXT7P=)0}A{B4bd+xk|WQ|8ZS*L*yaE5L0J*_t^6o;c)6x!QEzF53OsipR`!Z?9GkU<`<@p{W6Y0gEpx*fEdgR4FNxo4bmWA{aW31r1ZGWX=1L*X<b3`8lH>EsY(>RKz8v)%?0gIT<FSS4{Cl5d@OZXG@N>BrEy<Lu(QQWW`>6CVo6KuuwI^OM(P<FcFk!;SyJ|349e!zrn#mk|rqu8r9$nANvpG)S7WZSOx7T+n0bb0G0@Q16V!ne<G@l3Rli76;mUpW~NBXwyB-?!7+M^D}CAPixutx1iOmjIVWSO)Kv_;I`)#hG;b>!sP;`j?X)_q}nj-6D}2`#+ZyRQ?$pc$x>eFJJ3^XPU1;tTuG)C_lo+Sp0`p<cxw}@vkfpfc@sM+v3U+k?NeqrNJ;?T3In4?Q-gBbLE5(BNNR|#Ot&O^RBXF~ZJnLGkMXM{C44p=zMd!%v(!}pn9L4mFx@ymMJF9`MBpCmsrupd9XAjE9V+>0FlNx-^7AuIn?k_G2-HO!C&5=zJ}cn$q)X0%{v0x7mOQq{{CTzn&H*<rd|7KZd)<ftV1R3$U+zO)0L)vX5qGp&zaq7o6T%~qnDuR+G)8m-Fq6*3iJJ9Y&Yp)e%s<HA6tFf*L>yn3CI3QTkcJ$U3D|D0&6p<5#7iiue<e1WC&}SWxkBfxZq6y}oq;_=4Z55k8XF1@B>84TEj@b<(1aI_HH9G<g+jzJlZ-7DSk1B}dWK~{%?IVc;fJ8ZdbI?@k5mS((C|Z#w+arc&p@taM>;l}pVdg+^GjG~*Q){}<#!V;U9Gb+)mAtSNJJ8%ggm{qXs$zWC|Rkb3NoAACn>sl(vyAw*%aCzM6t%`=~M?OddkLcd?9)|E`S0%BCgg-ILy(WaXjCf+N;g*v+<9y-qrbWuXMryHjKU7C*cN)v^#GO?$x@Fa!3o)3|?*GoIkr3E7+rC+$`zuB#G-0$p$&bnSuftAdG&kB<v9u?Cql;MuyEu;M-iw3F2AWy&j0;b1*Z&NiE*Sz!qbea7!+gecnQ1EQ**wIvs-S_=m)rT(c5P>+0{aYyDKLOD=hkZ5LmpZV${e!(WI3gz5l`U%(Iq0r~(L0TUeMto%i#7x!Y*WX`ki2u;FIHlosLsglyi`0L@r=KRKynFFV#V9bvlFA#>oF0j-fuQRV(i;eg{=SY78l53~M64!qW4Epos-=}a!h_}bGHQU=`%cNgFTjf?JtZ>}wOP>>pA?MTID7EuKUv_mT?~gMXjbAr_Fj{z5_PJ(-@^jjY`WJYDQ7e)@rgZy$9BrL7=SjUztMxe_+mC-S`zera@M#M%g$Da*w2Lt?@N8T8%0<+4hv0@Ao^L&%C_wT38n2uqGAyt768}4$Rc@P=8f++K#qu=LIN@WD_0CgtvY%C~sFuIjb}PoDSX=QXOFf+;ey%FJVfzwS9A9DAzjBL~_O{8bQpdM8+#;UxDf)BDETw%bL->)%AHaGio>NX}zh6!d#+<cY&`6mU+4Iusny~2GT7Akm<;zijFuGa%v%194<)q>|yEx_jx?PtO_?O>Wy}+=Pubbu8zEyt3POW9NT$dE1Lcx=MHRYXDgQiF^mAD$wbk1qpURdnJ6#EUY{b{9)8@2pa{o-1Q6`Ox<VA^Jzx_X>VTTjf>Y3WyZ`tL^TTYDc)?37lx`lRw@lz+0K#B-BRnblrYOHQn|_9ebA=ToGUnDm{ON^5JKkEOpui=;MET;bfNd!@3v+tvCfwiZ6E8m_cAj<o?cf9PNYdu?8y%QMo55r*&>VWkkz17?qm6#KOiQZ9kWKv|pKd3(bcTfmAP(_&^pRkvQ>yx|4yMS=v0ksKnFZ51SN^nvsY(j-PrLTB}gkM(2)ye{&y6=B7i#a2O)jA&FfWd*!25-9?eM=G@n5+jyg6&eyF8p#N}x*HqGBtq3llVmDhX+a`x@MfY-%q3V?Q?YN)rt-=oJu)II%`lD$dGM)AOvCsHzJ`4qgYhcQH+WjbE<DKz{p!U`Y7U1}g24g<$x1|lvEvCPgr4;$;iTB4Oe%qv2Vpw~gPA>g`|-WM%c!bOQ6t)yP3o<JR8^X1oYF#s^KdeUswIuS)-}6tw<qDX<+NAY8gH$*)}J^A*8QK=UakY;-=f%;B2S1!r8*`Ol|#AN{#gHnYrlJRPD|q^skXWNNnOs30)DOD>8#apb!w?^l444seb>bP8{RUG;*-~_tu^DEa*$f>qFMYA7*kBGrSRg0vsTPX?8_qdX@BR3YXsXwMQk(rxJS`JfjudIIw(HUhx<NY2%!WBIAMWlC$+UwO$C*!pgQ3~b^O)d+VQQAP&EQ*|BRAqk>c$wrFMmW!3E6#GI*hK!KqqWEtOs4SBbqBbaf&_2W;mFQMqj~QYxd}`nNizR$;#~-Wln<BF_j_09v4c6Y^wxYSC)7H+;G3^J$fo1O$}uUTys;tw=N2xb-RaW}RT9_3z93l!=Ci>a7QgUaZs=42@R@(?9?q7Lmz=B9TlYrje!(AS_hj&k+fs>#o2w0+9G(KCwXA2$CdW1B8WJAL{U+%|QulFr*JU2Y?X3OTJ?SHKd)r(tPmWn5FTj3{S+y5T{u6y;-OXCG!n~dz=@N4@+5fBQKezjbTa)gCv??(o26+wTsj!{1;^zdjC15sxTV?wkyUGePRPzfwm~BN{f4Qq^#;MigCo+vM8-}SJ2rqpgTd@%KI@f1!stl<AL~}JP>p>h75^;Ch1I3;#H9#nn>vM2NWE3k<PVfMh<dXIS3b`{~$HasnHx_z0r;D>Cg-JdCyspO<|wUI0dUlkWtJXT|fjsp!X=>;3JVV1fuGL39^hcgrj~w?N<JUB1^93ENRx>O=(ShMTq-1jqW$bPESwPgVPK@2m6f5KOJ$`*$-Otf=7$ZvJh9>`c{_#SCc}W|K)o~hkm8ili`fB8f+^t`yZNV_s>efH!Ur@-3t}Yw~3uLp1LI}2gnxNTz;J3goG;n-vWWjF<`%0)Nv79o)tvVFrl#H_$C*Ivn|<k?fs~k><G$dULgq!go!%wz`v<3Q$vTk-bvAjeVH6)FpLwT{xR|1Q}WuwaI7|$6!nKg`OA*rTbK-)sk}+^+uN2qwKJ_-1F*hREredM)^jvZY9I;V{xNlFuTx($VA8-x?FQBX#i^Hn;#qI#wd1~2V!*;rsC&=u%Wf(f@j%zy7KF7UEyzbj0i;|3%@ztmyp3W6jXTvl$hF6}CQY<cd5_D@DQmJBIo*nF_>)o;T}N?d1k#_tGLOA@deUv%rueNX4BzxFBlmqkngdLG%@_?ggh&TwlRLD?<`j0Jxp+Q+)-%#rm7d9ih_9S@(djho#?pxH!XBUO6;~~Bt2Y|H5ob<B%gi$DyMzz{o*TKC*OEt^aLsVpJO3a5M8!umsOEG5XN}Hjua)`0C_xk^aXXn9#slK`eEuag>xmNYR^|wSq0kBy$&nL;fLU_@xL!t_<G|02YH?HmTD6LXKof)$o$q;{sy33$$MuF%>q4p?PMUKzo$5c1Rbm&t2r2Ui@{Ht}TKOSz4(#Fwh|-H%`f<EANZtct9t%XiH1zf;K27kB0`y(FrcNlR8-gD7eX?e(y1A;ZVmSBDm-?Uu=xhhGp$>BT#n4PiYg>Ta+*X(3gW2!BN_Pn#_PRo&Pv8Lj-;r`_2t(i*O&O6T(VPH?8kFHBPU0^6ju}S_AP5oI5i^88Rgz5t9>ACz>pP+I%AKHSGuq#|!$CLjYP_m5K-=Smj`kn+T}~X@4_DYd9xsIbXB8a60SLyu2nNe-KS&lq<r8kEd8+wC1szJlW;9+?-pMhym#q_bMKT6azh!0KGkY;11;ZY0VBc|$u`=OtNY-wD#o~YRaVI=OSfy$WAV!Mk2oje{xB!Xyfvvb}*^}zmP|&^=S5!kM1#iM*&Q2^q33HT<IV6ZvFyU2(kv~~lLCy6ai#^~Mmd(JPF=dq5o;lk}oms)EL+0C^&#<p<6-_}7cWehVlc$L7C54p+vUe|xf4A>ZOrVi30TtQ;9~dI1k<n6EynhEoh>b-&BKaR0POz4j2M7rf{V`E}#3I7=YmAR?ELmI8F`Y#hoIN>QF+4A65sAh{9SDzoOp5H=mmz~DZ8sa9sRYhxYyPk?GW6s{i{;6!ixP=?2-m@Y33dUzB`Ct|M0${~426%xL7VBgRe{sczBz}=*sDUPb{yZ_T-H3|nFD#+Qn-+UrT(7-1E=S^UOGcgKv`USL(fH+F{o-q4!a?+wN?@ibOLq!iNG!u*|A&F2a7}*X?3A|^g0C!yAVTSNX=ituG5!fXw6-dgt6uoUwKVM6>WKsg2tt_-yNbAatE_q<)vvK3AJH7bXH^ueCeOTX&?gNHG0uwR3NN@dvl@uHLq)$2R1b7cU9)aR%L*=yJr~DO4g*X^mJ&>ogjn;d^U$%8tLI4@^7C~`6rix#BBQ26{Fd^4r&A5kFk&FV;ul`!h`FbO}b_nwMpw#7urpNeO-K^Od5KdQ;n`@s&{p&F=RLLKLh`RJe~NXe9*&VIJz`fK9NGjXBp-f`<7|cECd8*ba}TRU}hj38JI}G>E<r!qz6h3@lwEPS_vw!7IM-~jZ;(;UW^fX+jROmFDU`;s8>NFmBUQn86OYkQ47NNATuxCqW8$eQ3gk{#z*F}ywFf?khbBVAXocBj%k1W<&2KtK*q}WXfhLW;LPkGzWX$kiVX_sd#;hIEZ$lI^`Qg*PeoHC0ws(c9Ozeq1_tt+`A~3aX+GB^?jkjxFDKgVqK_YQvh3}FoIdj1{$s+>EXbpXfq<HhqqH{D<^0}(^u^31O)Oa@OA5fokAo6$b0sJReo!7cDQdRRb6nW!AnC71d&p*{(-9Pd%OcbA%qcGGeyd>GTC7MBUW6VuvJ5IYi-!$!NtnC|)9^9}*nx=;U?86jbm66Q7pXsN;k?$;L9A7DPz3qE+^w4Q`c$QEWa;Zo`2rPE0mHM?kd^5TW3-S+1=_Rjc&{5Ve3&oK1*&W!re?Hu!dpkzk1ekzY6kkPs=ke<<%!*A>A0=os0#@hy^QnZ@L-q<YC&e>q5A!Hv#lj@8VvPI^ihN9`4lTuJE;6t;=#^7KgQr?U1@+o5C~njI6v60uI2$lOZIMs?KC%hCgm9WHu#?X<prQwiT<c1uG-FMl-&nR8??-A;1TbTJsie0aS<=|bTop2owox6QlSgsMJAeaA_mPr1Yxojg<fF_PX!UTQrQ$H7*OuTkA5my9NJNeo7(PDcgD_A7jWTej`$=ipdi%XuO2o+D&5-`-Zw@JOUv%Y#AH&mA<sXAENi1+cwbNDQ2Pe<0sx(M80uEoc)<10TDJt|t8jnw_>#9uUPK0U5d#_`(WDCJOtx+zg%{~~vv}{gC5fTVD=V?*W{Q-+k=<goqi7zUx%Mh=#e-T>z5(`9A>i3S3Kx`r?C<YPF8)T)K(^H@7}TbCyY($622n$8*rwwXzeJ1nHRyEO96B+6qrh^Bl;y_zY9c;$F^6({y~jWJZ?Y-C)d{d0l|?jNx=MsS2w8B~sM`l`PNBZz?M0Tz%P4`?yP)M()v+t;0--?RLnao2)MS#BbU=3IqUIg19~k=S_4o(NgE&;+*%wqK`d=X73#LJeD4OUUy~x^qtoYp%T2=UDk^GE}1olucYE!>E3uEmu<s@#}gls0mn0BZU2Zo5MD<u|HR+*P|1)w~yh&kVq%D@6r4Cu&E0Gd{$Z`-B1c03?iCi;G^reye#Cfyvy{_gvF1c*jsm?%0u=2{=mDS?7XEvYe-GNl#j3%g9yubDRHXt+Y^Sw=D?J{fPe7A|a%sEkhO#=N5qq5pNAJ7F^M|Dm&~evtL(&5w1P`W55e<0LE3k~R7^ed^^Xf*E>FU7|pj@v>)U2=gfMn17lyW8o(9Yu_y2$o)x4Ys8)LNr-^-9$#RxHXYZzzx)Rc=|4-!!I7PoM~Tzx5*rDUYYqHoPSqR&5SPH!wH`+G+7N7|F8A)f9(YnYn{Q=E?~MF$x6$$PFzQJk3gOwWN<o?Sv@3zZsU+7VXesAdAKpaHb}vD!8Ut{g$H20Pgx|6`87W<5CMZH$UtQqbBXW#IJ2S4s-gP^3me!U3a~(-(lPefb`=XC`;~eo~#N4ocq11yTa=Pg*ev&qNsSiQ&8yWlVxNS#rbzG^8XCqgaNS-tR5dPqjl=1JIh2Dn`bqiSy{AdLwDenivLZrg7WsiKscDhT%5Uv@U{jWV=1;yH|QAt(e*)g6PhQcbnZ4|<)fHz3xjfrepD(Wl|LJr0Z^Y;^3T_2S`sEls9Jn&#(b&HYR3`PJcqNYYd=2VK#jIVb17>toRiW8M2T2PMhp?t;za&}tC;lZwR>o*BwLL`v0(mz?kA%HYS<Cma7n`FP`mWrwMM>4&XJ)Qhsky9S|dSs6iUF{YoT|*jYr61i&VCm?z2W0o5V-RXeB)2W=Z^z(ub+A0yXx43;Hc^HGbzR^p)orc=1~^?I2mn@<h>Jdesv+|bv7pm)Rg6ea*Bj`fM78$=Dlw}GMX_dL)?<`$2RO7+5KarD;IU;Z&6G4&sRJlJm(GP&IT-XK-<U3rre~1RHYuqb58YtSUi_;eVz2C2UC_xX+vEI&0vl*N;D4I7jrB&hQwu~VO1z~(z)nIFq$PC$=p=juyd**QsGjM`i#<D(&H{<>85&nSDJI}1x1-DMWxbW{F7Jst9Cw1~nyMcMtgyfRZIDd*vU5A4E(nlGr{Vu4Y!-fqx`%gL6nnM+x}6mCiVzApY^SH=c{AkOS<r+k=P-?L7%ahI#maV0^uOE4l%MqM{_%V5Q#t%<$>DI|V}Hfft?9$BANQaTh0D$Egbo;$`WbCi-f}i!M-*drC3y$sz)fmkE@MbZ4X=SwyLkDRjGzk{Fbu5OujHDdH9|M~Y@i1C01VRa8-!ZZsq356S<zhGZLBm)E2NJU!I@Iu3Qv2$*#EU)Fqj;&{x?1+$H!$c@wq&I6$f%MC7@2n-o{Rly<7=U24>GH^sE_kV!7pFMhtLiw`2S^noMaLi&C^d!9e29FtyrR{h=iIkYT}mw0*El(V4M7WaLA*j+1d!YSu^L0yEq^WzpqWbLwOWsb93i1lQ-9MW7rP4`@8xH*3&(`;d1eH;!XyA|p6MV%iNc7PQm~4^P(($q|eHt$E4j%OViSXBV-n?iVAhPg~CMAaZWypmEII$fG_O$7W%8R`M?@b<B6^nYPJ35MX8p+~h^sufq2(b@v5^LS?el=A*3;XYqXqazlRYhw3kV!Df6^>X%Xj`YTJ-GPnYM@vIOWFYwTO450%<F<3_A3BUz11YBvhCz1d(b$tu&U+D*~)wCPhA)##hjygz!^)9bDhV|}<MUxYy`s&Ud`GvV75-uLLBHIBzz})u-`gP3}FJgBT%T<yR>vSYag>Iu;@;7-?Gc%kJ=TBErW*Y<7gy2zu?cN6+iPZmoERkVl$s;~)mzOY;=k8(xrer}Gs|?1{!f9yRWJ}Mu{Xh(4V?h_7YzZ^So_I&IHU@34889{n*e0eA!cLu;!S<p+kSytbrJ*4ApPbRopOxN<z~@9Jr^3Dl2*qHT9(^8;2#}6Ui-t?7QcTAaXPo6mM}C4${zR=pWCtO0u=nIHLudT`4TR7I`Rm#MH>p@w$rY*EyXr8ZnVhc8_0Yo>y29n0L0?NrIgA}y+8pbK?ND&3o0$*2iN&(`gKV_{4W9J@iU|+Jgt#X313=gE?x^u+pzDK>ylV}#-=k2FVW;Cj3j~>f6D=LA<f)C|^_Ek?QVnNII9#+%ZKR=MX;D+V`SLM&=hjZ*oZYbM8glKYwIv9Z#?_)kjvhnwM($f1GCNL-_Tc2+7*lGFPgVvXb7`Gfif<GnCUHKVRxxWXsdqDWC8OTew8_VKVVRe$7CIeQjjy^9>tAvphfVt$G#?srX;)ExMf&)VKpB72P7!o{C{ObQT)_0rtm;74ZW3WUIY1nWA!27S?PgKh_a9Qu-o{&4&9=M^;c%O~0{#h}mkAFL@2qs(diF<qyUVAS|JaoLA<S1Y8a1|b+$A|nozaUNKGt}}Kh<{kYGmbQ8AtFj<CD~scG>u-tnCB#Lix@{^acZ7is4C8=$oSGg35hVr_Q(rl1;=LaW;+~puTF|TDd1T6`R5N@*RMnfsimMOq5sL&m+(ybw@c6GJo>q&>UG{XhbN`e3bXr0R7)XQ_d*mi`i|Kh_E=U%wuov&ENbF1N_{6CsepT-k;H)jeT&Gi?<<`v|xrRwWZOMH5W^BaPcYN@UmpVc*aoIYRg?iL%w!Sh<*$*(A>MsKfax2ajOUsua8&o2PEf{JTGMG8hGB8`Z;$a{fMqu|I>+%3e|TfGHkszg`k(bo>ZmW+i7MSIwGGj`B4hDv27xpllnKP6=?G}H}TRTN<|Nbadmz7Y*7;AiS2zXceTo>Mq;~6sdjgm>Bxh|X#bRYoO|NrKhO<)Ec|*kfq-t_2n<51DmuP$@PgE`Xk8mUTY9-6ZPfIU{bn6BDmxjV*n{PlixOa87F~JC**s8Xk3oHcw?S-w?DYC*WvmlH@xsch&2?I*kF__!-xLLDrBPyF12%U^E7Lqmt*RDz^qPB$A0{Nl@WqZ2zKIOR{P7Tp{I!D+rVEj)zOZWob8zBAMaUP=bCrCV1(w^(`piHEJALvS3&Ty^UrqzEN0#MU=?TOej<Kp<fmAIK$Px>Vkj;t<mg<yPy-;jI!?|HTM*!qm&0XzBKvNm#CMo;ksSHhSbV@fYX^aC(EVM$Nq316Em#t9!U-Z>Q4a(^XZ-CavfmC<zbE8<VaEf8+)5h$`t|TEuhVQ*brk>Mkv>tczalo)w_;=<igLU!j<zOmSY}KjW3AOZT&lM=n3_3~t%F!yb+E|d=kwQL)c$0p_O_s1WxITgiJ<EVwdW8kAP2wK3i5r=dGD?WS^k2=<#w>SrQCs|{Y~z{x{ExPW9rby+3vuyo61`xPdLp(lfR*LjbM>ncVxUz6K!PKUj>f2>Z%YEKu=y2!h0uu4W7Dx7MJl1Wtn-^4)k|@Z17_#^?P}jsn03qMF%aW?PEdg<|7CIR?<|3pGAs14e39=BuyDV9QHTUfT{h&lr8~TF=ZQ}H)f3}VBnvyKo3^YV*SoaZ`xI|a1NPy<FfF?t>}{?TxT2WwDfh>LGFfS}6!|t`698>|4LZxIo<4iGcyxHLhokz?tU%;tWKX#$V=ylPjlyEzhno<>W@~=VW#Fwb$;5`TzQ;TYOtAqml-!ZTZI~8oo26-DEU+%FqCa|}ju}Ye$jk70Su)l&Tqhuga;KU|kF^bF@}ug9-6hvkp2Yyz-2GQzDfW;$yNW>aI-RA2rnQ0txcc4Z{x?EF<KvG5F)N=cI2uZ7WXtfBAy?Hv6*s6me55$$PUdz_dh$Mk+|{Uoilyjr0N7EoeA>V`VhdXQt^uM<Knj^_V!`pB%>oqE32*%c#4$ZdrEIbB^<cA7fSd_RHug3<k2CsRnB50+@#$C|>vIt+L?!Cgo%graZM#&cY~&ckvfMg=;<#iDda8q|HkbRR%K?^Hm;F<$0~|orI<)7?1z{oQB^r<E3??8kCq=x`ZAqHrehfwhRD9^+qf)#{)YH_j<?m8JPEo7e7&B<?0Sd{JM!sWX`B0CaZA`jx%@?%8EO6}+>q17G?g2d?1d1eIi}bAQquA%$*^yY_!X51}C?VLdaola2GF=FHJ@<oxUx7otv|PzUQ?EFtD`<^0PRe8Qb?IJI8PGfV@X>R-${j&rDFcHI47Vk->8<*>tA7G^56;SljU@pab;cuHVL!+QvR#FX<+|r2??M=y?S)Df^|;@N_=u@uP0p1!6rZ*s)gO7`AmqT;99~%K)3s5$vnu_YcoT%Fyb~nD8nL7&_`T@Qu1ge`^jw`@x)6s9Sn4aGy&n@jGb2tHR+YC(7-jKc*37FS7`uqy8deg&Wxqj0=EUzrJ|a!mwTZjxh~Zpea-HLZ--2p(C!Z$8C*3{y1&*YW2u)oHPkTWHy<C-Y6J1D=52i!}gP*|DnYh8#5EgwwhEdMBg0zy@8NXHhbo6u34?3|D6tTDt>(FRD+o~7a^17!%1jX6cu&nrNZ;;gL8nT<Q|LJ!Sr;tN`H8P|@s{d(kb|brVSyTYExb0tJ8*8y(B{|&y75He!m$`iB_e6UY{?`JM=kaeZRw`@?xR5Q`R**h4_g&+%7F?==N&l+|{-3u#1dSBZSE;QGL$zqA1o#(+3rrBgPVj;ZKw1t0eP#Y@qiB2)*wwg`UAFYIr86r3w>NO8Ufu#tU25Y^<tTn^9<H+QG}2c$TlRqr^w?OALVQ_}dZD(hMOaW)S*3cvZ?5&fvIBT|I2XKIu_^{)xJ7@%l-TjmmmaAs2Vlge<H_*p!QVCyOfzZC$MwzGZSHJllf#325js%a^pA?Ey7KdW^0T&uH3h^v1~FbhDg%Bs!?p-Q5u^6=NE0_xF<}f^Xsm|IZ{%{N)o(v%_h`ra6@~eiCAIA@iTHMZ<kB>-173ZZPQkf!Z<I5>GEj~YTTV@Wfbe5>P)-*azR)*bu0&<1eEx@uy{bAXC**`hlwq7W0vPB#xRXgvPOm!JSw!DxwC}brtewZ5L%(}0)3H`BVF3m}+dn<Xgynt4OMFJ+1b48vZlNO@jiI-|R^p~b?a>$L9M9cBmWbunx#iC$Jj|@4*;77JEK3Rch`UiJD{!F$m8H96G2`B|y{&a+_OmU$Hhd(}tjrK=wv^9bER(9RWU+)n+BTE({yxtzZr3iI*+~r4LjXsTHa7q_05kx%Bl>6=Rq1D*bI3)-<~SiEisN8pi4akTG<SuxbM0Ies+R*HH8L8>BOVW^?Vz@|vc{Gc2MrK@+C{y~cvYWSp>-7&A6!B*o6YQ{^+kfjW^uiO18dQqd9PSrT#49Mro0Mz6y+hXJ&?QLBpqB4t5=IGG<!7qzSd-;rl3|;NMA+^LtGxfcT8)Xbo!gTt++yZWstB0#&0S=u+-=3kR}p}f+5rg9&KjI&n2sk6Gykw+R(WpP+G5>(->o%ZvV04Z)m9&I~^z7w(EM<Bb||h9lR2@Mjci}5hEEQdX%CG<?K}WEQ3TMnmWmDa9J+ts8Cn0ZNAZHDBfmnd-V7Vd_Po)TD=J6P`Bg-%cb{}$7x<8DK(RZM@bV%0&Y+OVM8lEC?jIAZF*JlDuOIl*Et-s%Mb#-^2TQ*A|Vh*aue?#faQMUX$dvN^K4gZSHZA&v_b`@*X-|CWB|YY|5NQy=bsmjj=IWwzQFo32Oq3n9eS?<VeNgCMpgPD58#$Y_|NR3PG|A&y%*OpT(^lC^_urY!N+%V|6$vLaoHu_XzPUZ@Jj&HjwR1(h}?l*rwX3wWKR#SL91d#ICBxjaUg-LR?nuG_b8x1a>ViK4tiJpWM?wskG)pthwP5sSWs!5ZEFUtuaIN-#fba93r_fWUvnO#R#1Kh4DV}<XvdK?n(Tx*8{g5lG*J!9+#b|eR7M^xJ+_V7WM%B8KZ{tiR6zRpfo4*E>PQ0w*?rxd(*T{tlR=mE6>_h_K_axT6=j=mOJ1wgt_DzIW|g@)JRba5UW(ATqH#}8QhGir>fRBQ$dHaZU^DI|K$l@RY;HK_`|z5IdHCS9UbR?}-dJ^Z77fLn5^Q3%V$4!3TMCSh7l*)kJw&shj$lqWvN1+JnT^i%XE~nE#ROEMx3Kt5;=&%)C&BGwe$noi@5%V^mz<}hvmy&9Nn#0uEQQR&Ub}!lG*{SbBsYD;^6~{nN9`9}*fNu}i93smRSSZVLx@;vyq#UoVG9agpm<(179U8@yVo_>RC3<kQB&{1w4g32Fd?i}I%0-HRVOecSPW$3bn-t9dql>>3oeXc;h2(9(Ys_ENrmTs;9{aq6U9gyZ;4CPru-e0VM>Ty(4=EWcL((4w9){)>|<{)7e@~w<G|_!yH)l)_}c-XTy&G;`nIGfflHRuaJ6rdx);Th9FN>Cje+mBQf(h#xR-~?2%)?za)Zf^g5F@<OYh;1U>kzU=~WpnNC+QYd`rp9^MD#YzHDvxpUgpZnls6Ul3}y~T^+NX-g;i>z}njTzdB+l_9Y_PfMy1M;}$y@mWrUNmOWI^?cRy~BBkt0I%XI+!Ww-heZ${9AdVK!rm56j#1KhflNsgV*iS1qJTt6oGD`}*_aQT1S;Ur5mU6Hc4_`^_JDP{_lkaP~l!B)Yis-3LALzBnE}Mk?@p0m^k2QKu;fDQcI;%1_VD7_s2xOM^$R2aIo0Q?|hX#gT9x|EM@wav7Fy-wuu!a0WI`Lp2Qd~hECC>e$bOJBszEdR(psj%|2ysQ^EJd425OfZAg6%(@+p%Xt2cQWfaEC)1d_sq9%s@8b>cJf`FXTaBJWE_2=6!=HCGC<BM_fzfX$l}zPMs>an?ZYF#2`Gzrp?teF0Na4LR6@NFFu7lnw%)+e1X##O#X3cIuuL|xO681ir1EkH7fsZZf#JB;CK`pm~v}@Q}9W21jqY#voA&SmB(G{{5f7&cPq|E!5;b)V_H|^=$JFFFdX}bBV2e~RtgFD7#1OG60jt@8nsr$Nc1ja+8c+sA<{(Zht?p&?d>Tf(9@YflShC6DkTT|nlwIir!B-k;`fZ^qe7KTc&xYoj?ag!X^>(#MiXenv>~YeMeUqKMF<^=qS+w@{NxbWY+f2d9`tzf#u1##I4^{^aqmDlt%JZu#hX=)N1;?iCDV6T0G^T}f0jbdA>ayqs)2xQ$P?AMDuGhv5c1wDBJNz@l<$3~M3lbRWUE)^7`<Cp?Gan@TsXT2p?7lHWO73VH7WL^YBw|qyvCJ0sF|C(g@Qham{nn5IP?+{@K}&?a7=v~52SNEq~c!4U>^xLo)r(nsen36td*?ji6B|P&kh+T-%epVsfG^dI4U@x!tTdT{*FLQ)xxk9e5r-0p$Tf?_J|3X7Peu#Tv~XPZ{Y*eh4I%cM;ETeYQ<dW!O(@U_6_2n!e967-pZ|H_^po18NfL(R9mT`tkl?p$BQiFW<RG%-{_PS8!Lu`K}M>B?YfVP9y!}hJClO(dm+a82#J3xdJ&;c|ALqx_jZHfSm<y{Qm+*AiYv26GcwC?!-ox4Qc^C~7Rkh@K{fL@+rm?KZ8^wgC9^uzMgt$xJsG7)ZUu@oa|tS>n5%|ScO9NGT$T3?gXT3_h(iojj%%;$;vwQGwN&6-*&=*w{ie|oCnitOEgGw0pHn@@F6&ZXbL`gqr5*bDV4zIdhK7sYsOUCC=C{5#|6KPE&fxvp;C9NRGW?cV*|;>6EX?m?$GO|dx)Hf|VJk>`S!}fJnQrd7n5)R@KZcrAE)V>qZ>cHw)Ys+GZ`&Pv?sc1cyG-CMw@#+swk{aKFI0Ptis)M7weg2+gTDgK5lqdfSKXEO4ykj$%-<X+h*6_uK;UNY`=}5VOy)L)V+f7M#RiDKz|gg7Q4f1K6hs|)egQ07Im6e#Fn5{P7&O+uc7lzIR-gY)h^kvA9!|p0c@N_ID4caY2keS+neuCm%5^)!=+HASNR*lA5<ORS!%P>3`g&Bhc?~y5UsRe7XrV*T2e3&v66Q+>L1OVKoFo8qOCxg1>3Ckm>KQ{(l1o$T-%*}k%HJB-&5I(%l=S+}+*ro09UQ7!0fEusfd>`UP+6CjmDQv}1I5ZAHacWXK6F?-_+-wabD${S0)BM1@KjxOwxH!vrz%rbthiH_8TvJ<E|f)aV$Pq7R*ZUPty4hBVbSQ|L)BrU%CO->2agJbWrMO%z#t-*pcn#yj;sOaB+0TJAqW9PQAQ!Am_k(N17yIb&cta_dbdEMw$_E9!@>N6s(pf)`4@*8ksM9vOH2^u0K;c`R<CmM@#OwbevwWtHl$WNu)fwi?a!t(lV1@eK7S>Bhbal0HLB3BgCuG4SvKB{9uEsACO%WrK^kI()okt_B7h2rbVpR&2;i6HRM<ePO1jHYB9BtIZUxAH!lN6FEb6gjoX&<MTpIb}7!r=!KcE-?T#`OO&S(U84J?*xay^&~V>wd1g=;I3rmawyRZly!>HF!zGFM`;6vrKXY*60;0~!z+A=7d#+>CDkYwA8m4#7!J$09{pQrajA(+-tqR;AZCQS_ReGJbluoEu~`h}c&s8j^G$sDQ|})I$wp^^_h9Ta$zZeJcyBDNPy~cm-}va~%>R10QRq&U^Q}TC}<R%oj<%7g1=PUuuUlk>0gg&V1#^S(XZ9o>WoqDX3Kt<`ooqH5CC{x)R+0@7gL_R|p*Kcrb%ustL$*i<Tn{JDdhYiK44M>6~GY<3m?FQ8CEG@&jG+QbE$sy7^Q}6Pgq%hR&U;M|DAgvTQsjV>C&czU<73)R+T$A>|S>4q}0^ny`X8lJ#0#FlV{=vLoc64IAw)c4hlja7Sj)Ash^bH;A?$62o4(;c(*BBRroda3FF*BHauwBn-+GM&dT!JKYGzZM$ikG^@m3s8DoALT5QC;EtJ$?|(&E?-hCP2G9}jWgPpAgbQ~Xe?ARlti3&0;30q|gbCy?P4E%ZU_=9e^|3&JVAlVZfSu_26OFxNM)jS>b^VTS_fSV#9vz&L_|Uh2D*|uk4~vzF@~tSjEnuFK43kr|_jvN>u=}@qhlJY@AuPo;DwG57=&&nF#{Ggv0Prq%p+^Fy#FdlOl%n|7ek};9pSeB<v@CV!t113H3y&A$j-L$-8H{yLdQNz3_tbuilKVe6V1nF(Ho-IH$vX@d_48zbUAH^+ETqa>PBj6`{j}}>P5_|EechPsg&@+0$fzBmZaU!?!>&fWYY6sv(F&Q2E8j$R`2asRl$=p|o&7Hz(3K^eFG=XZ(9tso5h>%_R*wOS@bd|38)*?d9nWv9GDF%QcW74p<K9b*h2hLPq+ZV|G&sAqFlX!XfP$pz|KJ*Tu1(t*=T+Q24hBk0O&+vx&M3xl8y{p(EiAYv?s267n&knu8?w%P5geMWse>mT!>+o0H=K6_p4|Z?fxr;8^4|fh7bo5|K#oYQb`6+|URt)DpL0Ji%oUwCWYelUzU!<Uj#-adp#XBe{bj*@jO(6%&^ylmHb~p^B%SAvt9*`{&WjC|zYa_Kaze&2Xb*}=Id1G80EQMk9AH<m0TBA~*S0t0hZjTQUAcR6W%mZv8j>Wy0W|<J05Jd)OP+#qf*=;sG>{AkkOX0p1e%RNZw6^1o?h$m6@+Pgt-HKd`%XTqZd_hO?!-Nm`b+4q42t4?_}1TDEps=mJNb^yrmXmz@!0}+SDMRt*m{b|NHEwc?*bHWlP#G`R?cB~JP#71vo0C8kc;;(F70Ks-;dYD-M=ek?i?5%>FT{P5nl@(QMK?nc)0L5==aDWlA=l1&;imA?Eu`fefe<LjPJ6~x(qF^9{cW=S=Z`!m4@MT%zE=e^sGdfBF_&`;WHT+QX`rIfsd&1QKb&Sl)y0M5aLRbrURi&&K#8_tpUIorPTyk#Sl~)aMAU4(fdt`XCV*`XzZlZM?FH2rYB^hA4s!<Zb>XGvCB9nQmQ!hkN_2c##)%3duKWr{JSN=Tjqw*vomx+CQky#`=Y}dswuMFolEus%v1EXy?1Mds>J?vROf<!(G<L6?{^#xJbFTVwpO+xTmoeP8_%M&q36zQ2KIcUfq8Y@q{w?Xg^^}V4a!y2^sh(G@!9|Pw!eVfq%7o(-Da;A4HbQ8I6)`HYnr`t*C>3&{T0Hi3OyKzCPN)@c?u6y`+5f6IMV*9|Is2#5}FHLtSFkn*HFWE(<VGjYwylby<wdTC^S{i!|{MecD<#*ls+qzhC-RzJ3$ov8?S&to=AC;FnS7&c?&#uNE3TM_8mCyVKz!v&`fXFe~wV7DxU<w!1PQ%)g^*jIIWXA%h1fFF*=7+V=l7kF?X{fqovW?P?S61U@mu#=o*RG1s>>3c#G+})tl~d$RAMhzqT!L+!D>;%ukd2*5Tg3Uz>ibbiT*d1((?ETPR*pNxyogE7Lo8kGFv2^9KHBuLKa~3eK9JG}2I3omE;!raeKzooexsGvXv$kV0LOsKOQ_7Wa;7s9-;cLNcP}#7#^Bp2-Nt9A<01>DsVe&Y~1XV2?~=A#}~S#wNvvKQ)k%64nVCIn03C0~T1@{i}49oXBw+^=HacXkJ@f$@FQ!p_MkstKwDiQL)$EOuHnrnm@Uj`c<7*JS0rhq%kh>H3Pa9YmEk(4NBXCkd@z(+g`ET*0H9sr;(9Kpdt)0_d7hI?5Jx88joub)U%+(1ypnu2?AIE-AqBlL$#`*nJs&X3TvxPE8F^gFD`T=DQy$Ju@bpa0K!8<B>>ct%<CB~5`d~UU*(;c;#z;OTmUvrLW@WAohMDG>EuEAHkp<ra3i#F=K09!j5{eP3+}8$SiheHB2ca{w+AdR0V=~(B0vypiaG#55dgql^U_oP`YTvC2%s8dgu?UU1MyZ^`rvPH1FS7+C9l=UE%7p6J~GLaQc9V&tB`t5HUIz=06g{q3j#L+`TjNC@8c+05M8{Z$y^!sRloD~-&be-_N?!HfdukA)WIY$OImU*smtp5znZSx?!us7@06eGb@u1)?xlh#5Jl$UT$}dG`H)|0E<WeE`j{aZMCw2V!37oS!>A8!u!;=3_@bEhf2?oaot@crm(@E$GDDyWOd|7yI#<PGET3W5#&+(Ftq#9J_x<{efCW_N$~4!dx^Ho~&-tqJ_EweGUpihWVK_Ob5}Jt#$(YQ$OxNb;+;{F?|K-&8NVpxv@q|DW7M<&&c|FXE-M#KVc4p;&Z?~@Mr6PDTzI?B`|M$Mke)V*$S^_C)WEA7!WSQmxVibGsj(5BJ(Z3<S>OL!T$LZ7&;{K@3<(V+S6Y|T$e7|=@fB4S%Dps1ApfDg!2y`iDk}>X1n@er$vgKxb-?ZH~tE;*m>Gn)e-K^<go{7(uYSG4R>eM|IH{a`bqN@l)WMaRtUjvqlFMB!fckP_#vva4smG5t9**$-WZLW%oazECrjQ;Nb-0ODS*Iz;XFBS4sT$$!W;khV=J%@??-urFt?v1Ta_d<!(VRD)k*93^#Xh0VW52garWLZZ-gJoES2SlNi=wH0Ox9Zxt;ii7Kenxg^M<QKt?^>r0u%LrYz&4mf+s3J^iWAaGB@QK+zM1>Z+8M4PyXWPQ(&bsOYq3%h(sUlZ`FpQI)zU?A+w#7-G_5ZizcZalZpZGNJ`xNbAR-%+hI#txqb5EX1xFY4ZJSCRrN12J5;hvoM)TUe?!0{neN&%1M9PZ#j@o#xe(3PI>kqat^`ZDoC?Iq^?;%{A!=}&sF)oX%{S-@J3yjAS>bJayo$P<XN<*w0nxE=;B(4Y%K>m!0ACh6xRIkJupSrM#Omk&I8|Fm!!7drL@noUv^ZlMv-$mL_LKGKF0;b_y5}sG*{PuN#h>-kx&SHTHVK$x#2_B2G>#AFN=cFr%ivP{`b&+NARZ<;{L$R4)Tsl)1%LeCJt%m&4YWOs*v<%RgSgld4wK_nSt+Ys}ic_*yTg!C0{=(W$^OrH(Q37TnT{HiaU+;s6x-}mVWl^l4W1_46d)>VcU6){B=pcoJm@<g85(^L9S7i7ir)~g}XH?KO(UFdLR3UMbu|Sx7njOElt^e4qxm0;HGF4c|>~zX=xujk&+1GpX-MN$d+22D1tEDcBi-Tn!3f&7PpTl-_&g!4}8r^w-F}nJ{m;6fFzh6}M-PT+Y2F*3`?yrYoe`oicBC<QgR@3zW15RbwUyFHIR~5&PpB-Z>vRlX4{f<PmF#)xapfH;&g2lyo6;^%eiSDS$j_QHAfF`>x*yrl&Wm45wb+<h#ZzCM76>y3e5jD!l0|@{MRi<HWppcN9tW!o~Fk+2lkRVPGBM>8}Q-xu=aEd_mWH2H?rI|1;3nU|)lmSdc&_Tn{vg`o^LdqcGXb&C~*@h|er3MWXRY3(2Gynkwl}U&JRz|TLY_e=aWtqy^a$o}Cusl324@>0m`CMch3LX&%ARQtBfGAWD34n63$tYZ8843>(2(U&JG-*XRSZFCgyP!bXFgcWLWFQ=k0>G#QLQ#Q64<!&2MdTr(eC)%%;;OGwo$*zk?yBeVy9C|U0Ef4)!c}#e7}n=&`u61|yapshElkH_akx<DqW-ve{NcPmC?c5pzFYU#ijUbf^=H(kDlps*4J5X>bG~PH@6N0CrXFA#B<GKPE<b<gDp_00WZq1NBJ=&vzpTz1H(z~cDwDyQUi|WSb#wh~?A+WJb*W9pv*lfo+x4Hjsj@GwQXI~;adlTEuisc3>+-%%-bxvCwbj7Vb@TCdRpS0-CZ7izPkK;3K0Y=+KB|xE1OHds!WO1X{srFNZ^!<c_cp4#Z>yoS$*?dI0&OIauu#a;slX!*A(;)VSLKDf@QZJ}z|jR`GWX&xs{8(?LsBmrKBv{tU0UtaN~>ATfD66Y(Z~XX2fup(qfx)s+@7!QVHeHD^Jy0{`pbh0MQ!%&Q^mdLUm3RfZ|~kDg9ye3cCLvHg@vQJo_VQL*Hd=wblvc9j>0&fYl64AcM`|dSZ=b(r3rZ?uui)M+o`JV->>Sd?{wXBI(LlkjkxdZtxs8Xmy=&vpLajKdDWq7s_WI(Uw;4ItTdUQy02^MYT`bl^Lx+l{?%oxWA5kdx%l*3AO5N@{yVd$%hi1U{Y*s1nyksryV7s<x0+4you)o~#&<;a)yBnDcWzeq)bo|!;cNcJ#-P^HupBh_c))iJG9FsH%7?nGd_**E`=Df0TE<619cdXMfdUCou)v}-#VIAXO)Rbmn9Gw{FpNmA?ex(tD|CH07;kn_Kmcj_nvlUBTs+(?ON7ZZ6Cr+74d&wHOPDlF%PDUVp=@X(6vRmcw-nSwD5JpzQJ?JcY7t?AqCy}n!m7h01frBf7!AiUREEi9QlP8jv7B_(Z7xMMG#;!CBdZyk>rN4NSop<SBpl28E?cwNWj=Onev3|DA~I*Y=D)Z7a@(DQX8y}{U9I$PuB!Wg>)_5|cBiU(dN*@cNH|`_DzO@+jYOPI5G|tu5pg<&U{FFBP%2c(vKpAG5{8Hph6Wg#Wtp0Z!vHIy<Uy%qR(u~U>(oXpRIFy1Dw30BjZ_Y-jEjaOrwpZ%wIq$Arw0qx2&M7>u^A8y(G>_4RYngGArM_fFere6s#b&20|SaGM&-fMjA)dsSQ%~9sFGC?4HbnDsQ^$~%hE7qP+G{wsRQEF5i!yMF`}V`R75Bw4HXGOq%uOn)=A0}M+=Qxs3ehY*ezrN00;o{q5vo)4T*yii6%)QwR*H9%g{%W<~7lh0vQL5LJGjh2n+xO1Oy-m>1?2$MV2S+S!JQPi?n5JR}h%Jk`Z9R-Q&A}0U#MY2%|C{V^AQ^+`b!AOYmafks3vostHcqArAl`VBN9RO3edswO&~ov<$jf0$ma6efyT7dfV~Pp%egP6}!FIQ~CqJ{KawJ48BNGT*X(7b9;8LnpJ?U)=jL?kW5e$yPa+VK;oiAztsCMkk*+qwfn}PC4F%fSS7_|3^Tt6Ag0rHJ62dV-1{nK`UFP6Nvpbc69OQ!KQtJCOdHcg>-PCM8|xmKD(6QBXh1?Zv1B8CYmV1x0EeS8)g>+gao$US6Tn+H8KPCQ$AATQkMY9JCvy)lap$N3;72=bY<4iicv``3_t_4D&;|-KXI0sd8Zco(qMs3&T*xU~3xEjWk>$_3>45EmObnR<1Mf+>Gc2Y99Jt;lmo)(8hZSXPcQzc`Tf$i*t1y6Ey#RE?RHXayNNDk_@Y`$V()6I(86&?Sro~_aL_6DrfPh71Bi>p7D>JjJvv`h{*58)D!71Q*#%D`+!~~}YgfkezlJJFs(P3jLr3l&2)&jWmD5ttECbNM#S8e6^%>Oit%^irp$Kogto(S7>hk;IG2|bijSqqwg>X<y(z}6<TU17(({&}WXt)kFUVB)nOs;MFW{;={F=$_z)1_mB0WhSU4?x8UO)CJmRaNZ)*b?VvbW%G!7$WyT%@OT2lk&+U3lwB^CYXYP^xJJ&SR~D+CF8~mW3z>IID=a3Kd!(#4o8#wc_><ev;3>L66^4tt6#*2m`0wK{Wvxt@f%K27bhf+PCvB<d97hq=(Obwx)8wP}Q+MMklNaQ0NYdNFa581Q`xPeFLn_>jXR<m*D6TUUNll?W>sSkQRXHxls99}%QWyQ3he=fT)q1JXKjwl{wJ|kXdNOBKv7lSLQNiDn&wO85N1~C_P#K>$Pw`7LJD7%Dr15DItfF@cVplf9@=vITR(3lb<6rCeAzJ>>-n)DdVQR9!)Ro7|o0YO^B<FkNdT7lJ(wPTJm+?W{2&>&-C-J<{G<Z+DnX@=uS$MYs1EH0e(9iW8vpTt?A_qLqeq?h#9anamOk75ky=*01EpzG{A)M3(8sbYf|0w|Ah)Ndd!TH9d`l(Wi1d(jG1B|s@|H&IzynuFEw=k=V$qT)p&ie6A4?~OzHjto7V8g}R5AL8V^@GwpNIQ}&XBFbY%BSguNlkpQ#=?1_feMHJbc!U#w`|;Y%`evbH+W9r6u4p?ncy$Kid77YP#*aRiUIaQr`mp=-TiAui9!wNW~LyP;Ix(u3PeJ>?V3jFZ-dg64$Z-&>MQpSej@Lwb|q5G?P2W+HA0i2t7^29#ZEqPXFNroQkEcyqNke^(M!U(DoCTqWEYX?Hf>sXe+oznm6Q&L%wD7{?w+85{lLQudw*N9c2gXZ`b6U(d=Sf3hL!xFTi7%jb_bhAX$m)a#~+$H|9=Uz+v7^hpXb-nn+H|+7Y@$RbI5;YK$o>`r%n^#o$+PZZFdGsb)JhfRglZFlyI^(21wBY!+?SUN!EW^7<lK77_!u|o-+k$ZV7eDCr=MI?`pgl1;nhS1GB*B6zf_G;eOeXgQ-`(5()>PIh0CU`?mc_cf=D;?WV^G^mwu{OibiDD;y`*F7GMl=*~nAr4pTHGuzj7&@DJ)e(}AnxtSZ{i!<U@CAnkB7QKFO2acU1H}%;5i3q?M;yx9G1WrP=yU#D--RKP-Aa|u9`IU;h%pFdpx)E@9Fm^XA1~?z}B|y#j!%Ye0KPoR*MUKgMAr-v>iF9>T2%{WvTlG#(O#1ij(|Eyv(`ecH8J4_iz6Nwt`cQCM3^T_+`{&5i>+USj!o5_okVtHQvi+sl<`jd@=)edis1a5IBIXY3(YEFk&1Nv%%<iYu@NM~)CFpH^EY;MFKU5$bJoq3TB!^u4??M_-HJ0dknwc=`yA&&*vpR#XOqUj1H(7v_@1U_OWlhH5u3Qz?R?<BX_XnJU<nL+ZXU~Oj;6ZZ|kN^bw=aSLUrDdXNU9>b!i=Rckf{42H?02pRG4ww%AwOX+JOTpND(IB?O|q6b0KcD-f}x5!XJ?bWf1EaJPOWs)K&-bX2{v8l>l(XE@tVQEx2%^zp(%i@-tLd~fL52#%+Jw6x|(nR&7?=Xx{lof>@J-2MRAOZZf1(fP=tHKx~}EM<#l%(*M=>Mlm<cqx@3<(0D@8tbxSD8BHB9Ju+cV@q8K2}1%BYtet5`y`=}DFPMv1RJ$*ZCVB0p>58<mv$hpn=M05_Pq6v~sJkVSQbt24|70(F|fjCa%9mj_tHOT#Rx#h!;@XVMC1M+=cRi3^%59|M4FCKr&pKq^KeToGP-FwANH{k9%5;7lC0BEx9$&#fV<dPPP2HsD&FCq9lCRU$j4A(Enw1hO(ElCa*(=nR<L$me%C#=s+-_aIXPOy7sgyC77p|=-VS=T9HG2tYVAO%xsO+@{O7Hmo2OSp1)dtSW=--PqDnJAV37gz=&nK2BS^)(Jr%du*m*99!F&I)7VdC*jD;8Ebp$+&r}z*1u8n=K1(fQa!qOhpn*wDbR0o#a_~`L9A|g9f}2iZS}GofWw+4lKQua|et60_dfFp@B_glpP~5up%JlP&xq#M;ArZ3HE3Rv=^i}R!385XBKxNoRv^kh%CccNohoD*Ko<@7zt8~lSp)6MqXj_0vy8U#ReD~%*JT)ZMD{;_{LDVf!i5ac(7;8i0WXM-RyC2xcs$uWqE->fvNPS6mHQwBKo3dG)+6U?jR|g%<A$oX&SX!9MmFt0wP9+6E9;FOG?9v;65n|?x0u7x@Q&d&~iPNKIx-RnuV(h0eU#ln5Y=(fmf`aT+)-smaYZ!ZX}e8&iur9;}tIq5bxokb3Tv~+E)hsZ{Jo-IYoMM(#lsckc6B-D8!63su`Io%9}Yr%+j%pTdMu^4<`J<=u64}IdIoZfRoj-8n;gF^=c3h-9h+;kT&d%^dMBFFyTmXb(?mF>!%z5Z4N!nj&E6OxHLsbdI7(E?5ZW=PvKC}nt2kicXgC5$%OLg{>VhSfizK+Lwb_B(zwxd9$X880MVhhY7&_fjH-iBH4~MU{k<xQjqyeQuXdr=bkZRhQisIR7MiQ3_T|yS5b!^s=cnq+A(9*%zSA}`EF3HEI%84Wr6@=!7FeF{LluLUsytH>gzK`({D{CvPC}VjFJ37CmPa3`BSDPh|9h1>9~MG(sKG29$%w_KhJUe6JgH0hwQ8ibfN6t^rBsA3*R;yQ79vp{tSZ^Si#<a*RgxHiT!^KA=Cq%ZWc@HTfj&*rVtT^iNL7J-rJHb8*&~!D4B&|qIEsYJOP-X}5U#RBE@;3}OyX4XNJU7pjfK|G5p4oC^~_;P4(V8J5UhD~Dox9sium-@56gg|BBYG+io|oh3+e<;5LYOih_rR<;?{db1zHnuNhobp?IC5#pPKof)5yi<z3AJvMEMcK0<b|I!S?b4?j<B!oNFMeN>X)1L--t*{!O;8l_(-Q1#F!uTX=};-ymwCdcs;bJpbtZ8x7`mEF0kUJ%DG&{RHGGR@);%Y?B?HIjkz*$L*05udN5i8M+Z6NekyMPRBnx>}b8y;~VY&_by<`2Bt$Z0Qa0U7nH^VF{o6y+t`mY=q=Nn&9|PuifoIl_13G!*JrpM+EQ#Q-Rp>lzXa2v!7s69=aGwcm8b{Fxv-cqe6g$y8tZy;&wJam7@nRBz+SMdZwJLm!Tie!PKGX>b3QzwqpWd5VRK`^K=N?-?sJ`ZHX9kQ$-HQ=crEG_3Ie;(<%<`0pl*5QY&wj&jai1a=aqa0Rw41?;*}eASPMv^tF;@0Y>6>3oCZsT3jCO5XTYR>J5pb^fgp<k>G>#w13(`lBV1NXLsxA{i7O701GNMg7Y8ax?0?YnnTpbQ_m*&FGw!=?k?K%RAJ=K5pZf^Bn+^?M-PpXY52d_lMW5wu-ZcwSU9>4cd-ne*!JqQ|Q<^o%$@t<mYN<4ElsLXPugg`zQ){m+oM!}1S@W>-+U%`Ei@xy8M4H_{x*2C7D&&Mr%c9Y3O2@j;g_;5vsjh4{k}e_JNtECiqUxwfM@|+9y~jEbc-I(x$BBGfYZddtb<`<(BQ(v#vYM09#36zM7?C7s9-q^MtuDxrp;+7A<1l8Eoq~H%)_>)UHk5#Nh}-^FE5DlN%$~8d+XZ{6Q5qdvwZ^&XW6=QF)Y!G4^x)6|uyoX6%pVk|$Z1Ht0!6IJkY1w_d_`(&t+*yjt_&vfpOc~L2ZJ3+^GPo!Bl2hz`k|zeIBc+8ED|EK6#`Tw5TKHvGGbiC95Ewrg`4jBJG*!iK(l%Fyb?4<=w=)h-lrVZA&{=-sTO3ROA)ey(p(C{U;#d!2>2OI!=x(chRX*p$;lcB+@-M?jMt%ojH3cH&rsEwCFRjl%krd$yWN{Bf$yf5G2-~LH}ok4-R;KmVzozZj60f(w4onpbKGkBZw;ejR1FN)o%a!emUE0S<^H|?`(rk>7*9Bhc6+HmVg_St`W;!3TjO%RQt|<40kcCrQxf6Z?#+B=qnigF(8?nbfeA4!1b$iq3ZW0hU1czdXF>3U%F4bunZOAX%_$s08sCL<8}g^Zh#v*QKTbu@E;(F>-_!m}KV?i25oIqn9#Ju~U%(4LUY!(lW`wSJ@NoLcM?P&y(wdCo3YXWh{V0@I!yCWo=Y+2E2ym4GDD^s&COfbzsp;LsfI}`a32&wkErX-cXTTA3;bbU_)Ss6<MMDm>D>Y-|7h=#nfS;jv?6VNiD3=?m+6-{}o$|>D=Pl1};SWM0co`p?GaLqvhYwk5Gq3S~pgqN%SQI@E!q3K|$kNhZy6w;~r?1q|s~M|5GDJg!{mGu)eWVhlC+-6G<q{7aku}5pscDlOniHm-0!p(<30>;N0h@9aPm5p#*poBS!{J=}=-Y~_!@vt?EBEm<#=|$`{g}ePoY!81n6dOlnf=Dq$&7h|_wa?sQk!Hb$Ti_0FkXwVdBnP9;TB-fX>lNUYb5I`Nau+Ohs@p`O?wx$2*I+4&Bx~|nije2iP(9(%MDs?_|y3^Qqfyt=T{sLEF6n2Z;99`{?NyB>}7DMVkxtgNc5=I$!A2v*r4A(5M<rW%|FT>u+iQeu!UclmDfl!k{ZDVJFei@Ydn_<B%^S3qHyN_oE<(pzFYk1Vln7*c&A<PSD|!ci=+^F7$R9#nsKUG2!KC7DdOcetHC7fwxmO64%7GYef2_!Zn4GqbF@;de3Fy#xZZvLsk3s`uW%?#$SMpS4c<&q5%@qhm`&otSfqEcfMMdW&`5yUfkh@pY9K!&ASIfBZ<C~72*@|plNZg^0EC;&nh!W547kDI*Z&{~>2S81;Q(D{g29RLW|XS`<T+bl34Yn<08545`dqZzX(MGI2IH9u_wQ?8iRA-1e03LOPqayaFcE7j&1e(yU)g*)BO2+hf#3IHcNHxGr5EL9qvzh_TloBj4zYiCBNW2dA_dB`s)1+Vy7CS@(2gi#k#?x@25z)_<_6^7oFg?Brah(D1KVe^^FD~ETVOr=KuWnod<)ZsrWHcjGE1dc>WDRH7)y0-vNAQovzvM`%>j24gIV7^g4<Vq`+9@mM&B%5#5M_+S<uxq4&w|Hc~TJvrKzPbKe2qFhkF~@liRIJ`&(CvxzxHJ0nWaD6H10VoFvTGc4bt3ypSs7n}YJ{j(R27U5gR)17N+wIcy%f+CL67r6@rRu6dILPqD>?!xn-Jz#&7x`d@6rpt{4glybqj_X>(gsAo8s6+g1Yk-+sZF%nWciLaAN4-wRa;fx@PoPRhZiJw`LM4cz%&tlhyUEEO}&rdh~4Ei(&;Ql(8qTqyhs28&~&as`C<ZJ~5r60wp8#>>oUS;~*5|pj{r0kGbP5cF%6rwe{O#>W@Fx}3E&Gz%YI7aItsvb+ag^>_))3WQqA86S?!Dxt$01qWGXeUHUo%*j+ggQ}q7P9bM@yo*O$MH;6(w}11gj*yiTIi6C3nAT;$~d#RkwJAvlJ4i&-5(n46Zn^Ms?6Op(8IxL#S7A3utY%PJW%HC0?ccg0;za6$B=4PrWC_D+m03bh}xxCu`+b1v>5s1{5nrcfa+!FM1gVm;}D-wlklB?O&ws)pubDqDY%|q^+Tm@`tR4)w`ly(?UVrWSjW+QxsBj8@C7~6#YK`boa?&3EJitY6hiC?Lc)Qv?R!F0b{9kIzfq8zFBi~BK&!y@i;wR0s00x4b?yA!jU?tOMMN_)+-jy&NgA%GGJw~!atis3p5tlTs;D<7QpWeuD}B)R5>;~Js?4z-;zw_~Wg&HzCj3<9WN7)t;?r8RTnq?xB@}0}%6LTYN+vBp5`!1b4D7j)+9pj?3_RwB#tn<4A7w6Df*nIG0i4C$NiBf@2_M=6PoJ*4ljxc0zVe_cif6?wByA!1CQOS(MmKL4t4Pj$QH1+_oojA$$0<LOW8i0Z+}=cRtcaA}VBLtv<SmKpMTYI$n?8S=(0^TznNF*+i6_~NepZri%Nj%9jq+e2RI}K?r7PPM{=MZtXoI$WK3M4SjF0wZ0$Gd46JDi{`P6tg3dmfuMFI2ue1F<vUwE;l{snrI#$viBvpgodv7rof9x-OYWBF8b<VY$uK+d9k<_YT0CN2jIoKzzl8-ZSen}0bSDYnfZ0%vkCs;Tx^<U~I*o<Rb4;iqF(0w+2J;&*p~iI}EpV^tKJIC%40Vb+BB^9=`a!lGVW68eG_8MONV9tq9rfYWH}m@X{gA#-Hy763$K+9(jS>rD#TbR5X|F?#r9N6?w3jNSAshSpQqiL-*VSyM1W_x+fdEB2Pt$aTQv7*K7Sc)Z+z1_`tjbsQNG0Pku(q%?YTfjoJb#J~>B-RR%#My<cNMk|gge1h_b_WS<si5#!n#K+XDyfdF(u-4~<bQ{SDg7qRszNbecFF06~)ET}Ao<n>XB->uVU3Av1)|^vBH2u$IEJ1c*s`*-exJkFH!Z?%M9wOBjE(k={ww`OnjR+@*M2yVNBH_?d?cY-`ZVi6pqw(h=n7$of_@?gp#GzD0+LX1F(}vbLToU(u-@ObtLo&DjUFS>^-^s1dL3lT^wqEsewkNcL5Zo_BALpXO%dNCd2tAU76*>RTVK3HmEToRY*|8c!PMBX<7iAhm#sB#2=}Z4!k-=5H=MIQFO@)_DZAXc_SbdiZx;(?SU}JwGP9pSM$%1^*qo!GMf*kxh3`pdBJgO58%>C8y(O&t~|3!*^Q1h_%=&5-_20Yk4_6_r&X;lhH1bBoAB~OzeK~823r~Lk@JmB+8lyVMZf<&k1O|PT}s?)&Sn5Emo!7XVtx<19S{xib`T@iwU5?3?Td#2XB0wjkw4LTS%_$8EWJ18r2HO#7;sJln#TPNAR@-xig%jJ*@*a?`g6bzJl2K&Yi*Q|-<m7+fO=kv`AH#*U>SkYdl6HL8Tra0bDSi70E#&n7hR$#Dlx;I}onK#V_C=vqp_(_X@S}6bAp(U*;hE4#}tX<2~2B~`h1;XW}``j-H(7CBl5}r2P$BhDE1++}ZE(AT>jL<JG9wldt<H&e2^kUod{I)sUpR4r<Z~aXQn!i3fKg_t>*t<0ZQM|lfo2S(crFqAWQ|Mdp-O?Lh%Q?0q^_{|hr}u{>c?_VBKTQfXB<|q|p|xdLioZmgZglwpsDPsm=`ePqLrr3~``HoI6nI<3zhJ1+8pp8ugjB{H_&bmejUr&BJlbgp@&D#!N&{Qe4&XLQdx1P|bD-Ug5?P#au~dHqD~l{2oZ<WBk3h<FwuG#%ZHB%`io#QAz5tKLxcC4hz;4}lmwdegmhskJ>~|i+#Lzv>(V*pCbJVs#l-a8n#U6WUwBd7I95b8RRg}CtDMPec#?V}=UZ{n*G-{0wL)b-Cc81?G@|G^l29fCThf!mXF=2B7VKQ>yA1a7@4D%VUaZosF4-Ld`gXnfFVn3lN8V|gD5mXW0%^YHf*daHPq?Bz<j7N>abG|>mJQx;w2^ZB&8dh{N2~S{S<5c-)mryZf*>*gkJnUi@>3xw0vIsXHj5t%d#)$G#g%829F<;VS<v{)lhapT4bJ%_&GhT-;R~>P_jRjn;TDhZYBlj||uBK^4!))j`<PS1G9^l`Pty4e&PB=bc;f2c@g6$IOSYWWAi(ETS?q>i<)58AL)y>HP!Jr$I-wd-|occO$<d3=or~m0zZ*8L<FKAsna2H=SV22zhhN-5?fCTyb`z?m8I!s;V8h)3@-Vn;5@i53(+WfrcybV3I0T;2_rpE-`rP=hzee5ctfv@sP#JiouPpYX~=2f1J(Uxc@`mwlK(V~2m8PTt|@R<!+IM2mJHrZ1^5W^WN4xpqZ8dHLyK?Z5c1a?+~(MM7Pn>6m6hezU8qYIvxx>W)?B4$6#)M0Q2$ZXBR!e%*w)?+VMD5q5(aGlt(P~366KC=c?_OF+9SI~nKFKBf5UD3IKq5)`4BNpoaM=+NeEy@G^j;%>{qkydbnni$$jAE{2nYK^p&&yDLX}Kn|!qltCw}!2>U?c`|0r6KRli5n3it4h>ip$$)yOw?TomLwdB@cZCBtgJ6TVk?(_pLOwMx{H`r7Q@>(!d&R#Xv^g-}|#McGssTu4H@Wh)Ufdjk*)o=w0@rk(rc>z@o>Qibu@yCV^aCcc{#KKrIY)RIqIRwpLP0Z%aUzqQJTUeqt!2OMx2)S69gd!f0HrKC^Xa!O$vmjIok>=w<~;iZom-1AP#X@S8QNi)+BO+(q`3DLo%#v7`?)G#T-g!oPYo3$!;jaRQXL5E)IOyzD?i3ZW~(@>YWYcw;$Eobx#d`+;_=_HLpn9gqMzr%o*V22i+@F|~?y6g7EldXHU6?*KHwgT7q=lGnobYFShL++{1L;Cg{pXmPhVVAY@Q<5GA52Z8R=ERKuYR+vB97X4NfhpPVB;!oC({OnyX#;F?z!o@$#{9;}JZh&#)3b;j}cD}sZ%+$Jw6nlY8hiH;=At*qZ7x^oAR(;RC+=GYer!8jv(=SYsX<un&G>E#LHmo&h9r$Lct}yVEfBu0L1GcVXO*S86{M5_q!V@_!Lh~GOI;{&mI`Q%_`&}$*!YiDv=tO%7L$sSPr#@IS?BUE6JVPojMKxF4FMz}lcaLh2u%qG*^V?GW_v!&;^6?Ns05Oz-VGkkV6zF;BDDDx*HIBfLa3A?6*OLs+S?B-q24$?`@i(uX6ib%_{sqC%4lToj%<ox(PY7P^gI}~aT@>Kmy2ZhWO0jN={RsqxrR!cBBZFi9A@*gbM5K8sfSH!%!2y;h7cFmCx-5kBWBj}rh=-s*jI=Bwi1uHsNT@+MuOOk%jH@P5s&#-32U~(#FFLdAW&BURSe#ugcp(XGRXz8y-?*-HE0Y|eeHe1P?0MICRBzk7>;NAB;9K)5=mX;45#}GR!NceKzmm$B=PdCZ`S-pF_-M?545mjq^8B+8`51zz)s4isD_IA;IDuM!y(CRFBgn9eqJMtaK}If&$DY3DHJ=`w3`;g&!{+K<Nnzv?IUw?dpDW*^SeCO&M<nAg%VCb>^!_wVYxWwp6hTnzTF!PzAkx**tjJzN0(fW6IsCLKq&H{YKL6gLz&R$lpkWoo5mgjfriBUO@&E0_x^dR7qHCn)o5D&T;2Kt3ZQ5w|2R;OE0QyNZ2o0d6umho`a3x>|0L}@00DAy>0Cy|$ju82U<PyiV1f`cySNw*!ZLbNB!ezXlD+0X+hVM$IM-IxzKvlG?Zpf5Zp72X+PNsa(i>NczncY7_be}cz!mU#o!c0m2%{>C#eb_KV8%NU<M!ir&jCCPk{EraPF!d;HBW}xpN?SdqanTW!n*dWHqCs988v#P8RF#gxD|Ky=*rkLx6H^j>8w^s?CLbJ8<i{Yoqe8=$EEse*e%$06-rAkf^%dGac=qqBczcrJby5|t-+$wC0R}9FYMS&3e*AmzD!zW0PUm}+j#EY}uzi?<#hHF6cXc&z`=oV)_9b-swJLpyGD^PV$qfCb1_Q){OI~E;C+@{VZFS{dimeP9?sQ#YL|tAZJsG6nE5@6gUEZ*EvG5k0u71od@0B@BbSO9+c=;zO{OIF)-2O5aDQ{Q8d0B-<Z8UC@ar32Rd&5g=9X{(oix|l9Ed^(Wiz-SZ_q4boTvYDe3rF7d9TlWS7Wo@9Vv8_BVs(IsL6B^q(L)`9I0QbBu*)_TuqlH?m}+t)?JUCbM+QSmw^v?`r_Iof0jDEjH`HpJtWKbgg+nna{9z1~ipvG7igHf~3EcjRI-rE2pM;4_@bL+Rk8c8fRtJqBFf4>vSfF?<h&^g`>V*g*BA75vaB(m@upi!$4??IXA_9i3sAD=>UmfG(5Ey2ejr2TEx|I&outG`zmC`_EkO+y$DNHh~0c<Rpr`1=prXJ{lF_YfAFBKi`2zbB`>2vWxGLIR-s4qw#NV;S3@9t_{k=~Jk+Y#&w5dKO3tGx86B1iMMO+Wx?vr#6{@WIOupYA^ym>?sOpAS$w6nzk33ilrwSg!h2&bV0_Pya>gKxH)$hQNaz>H=<pQ24Qsmkphx9-4<Sur(?%D5N6AA_5n&9P@1Og2pz7!>#a&yDdf+c%7vC)y-4Q;V8VN_U$|qP1O)Jc>daO3a2Dae%BDgfydfX689h)UKBOZvm4{SS3Bzv@6rY!8vzZZ(iUzBL$>4(+dnw>azy@j(C6ayvn38J<Lzp<Iw3}chw+Cf4fdIF!OlQ#AQ~V@YWO)(5RY<vxBkS?g;@$h7RD^*{(MXoZAMwr0ssM(It30>=%MJ1$eJX6yd;Z3nwiG=GgxCgaDNy*pMlH}dQ9?&AWh64NcbLrRCFk!<kaH#>)w=*?4`G|QcJ!G>xO19IUDW$#6C|s0uwMe&f8#lMQX{`Z_y!TG)4{3`$(l*K{iUsLj7et0UBk0Sg+1%*1Qe58$g%9M&Tw(ayv_QY~FB(D%3MUv{_%p&j_hx8<?X~7M>ot&%<$e>MbzKE|OVf0$Zo`Y53N(c#z@w6DBtdVzN!r#GpGhiS2|GP{)XM_DY=v>9B;-*qoZAjB<6(A&i9Q#r#EY%=3&y5)K||u<HrbvicoB$RohvJ|H1Y`h&xE`Ch=H7`~IR@y1#Ve`!3tKTL*vpZicO9aiWvn;M(>_jzc2JwMx#VHQVi6?6s)p}hv^r9BMZK}zG&mwKqnl?6I1{{szzNX!Z27gV>9bqogwtV=&N6OfDj$}bTM4_7!$4c<p*iSVWXDAet{4UJF%@NsO{`%#D`Z-1B=B!7olIOv8cU1Nhk?DD^cx6x8K3_Gq17KY`3*dMD>x>wSMj>9ho<oLc17x8`zikQ%xh>;RT#ArwZ4sqk#D3f6SieUarl<2?mwEEv|fbxI%NHl?^v}r9tbVL<}P%tTo8SgoG7rRO}Em%1JmfZ+Zynn3>@i=~7-<g13q}I?&3`Gw~^h$ijiHro%doBiYBVlWOgMO1xgWuo?jr)e%%lcM*lzdaCLSAGz6X++b!9nMvZm>^UW`jWh#nL{mtYfc8X4VU$wO;aouJ`!JzFv{LtHW~N`*8abvbFX_rj{mKZRz3YijW{CB4sP%s7te;P2r6`LydQ&g4#~?OUqhgW|7t`Y3Z!Po1&~+E_Z$grvbBX>zP{-OE;r`7@(~u*|KH}*PNmK5UEQ}d34OB7x|eP%ia)8KqI8$Oc8Z+RUnUmNn7V)H7lp-BV?h{a1s9;^eA$n{VqYuqwkQNR0%ia8MhzU4GOztl<Dx$vPqXC*j}tELK@TeIju?jdpul)EaiQnXKy4Y-n$(ne!-{F<4YgUleZ%N-TiM2InGTovukwwH#P?PQH6%HAIxdbPW75TzicCVuRCx;rubtFEbxSfq2`}_VKXJ`eQDO0=?~L8rHwZ!OUxAcP3`SW>=pxW`zY2)ftHBbZS?`d4!|C{>;_Dswh8n+WW=5jNT}G@(SG}MAzZv#<@t`O9N_FM3M@ePJ1G;6C~E&*Q2UM`D9@y!BA#b+qB)9YA4LISj<2_yWpBMUN2Ss3rQQi>O}G6dSscd!o#s-fhy#&@*ur}J&nG8{CH~QeApLK@zD;a}56)*J!b~~nKGCp&8T7?cm82{J6@?}>03t6ksnBjwGWeYx3zj?x>z5}=a^+7D6E3C$%kkC&<71cXC=FS@?D2}%<+i^MbTK4X*7i|DLt`e{i$tSDgJoByMM?VHCwpjK0l1db+69FBD|Q)e$rWt%All@5G$@XD+zF)GN#zTP9_gW|G$HdFRo(Kyg*^i3OGmIHG8lG3csfaV?b<2)(8?>p1Hd69MAp4^lp&;OPP4*b;0<vC-;pP2Mx>YdPC4eqQjNMv3ayrVn~zz=&?RK!cSBs!!Sfr>jF1I?PZTJDpf$dZ%o!_hyEJxfSB*aBTotzGvW>~?wrRI~eBsI!y)K%sVW=V^^8)|_#>dnSQjmC38p+QwI)>EUGJ#%)^)|Iw6{eHdT6hPA>P3tL8uV;^Ei?-KWcXyAX$-Z8=6?jDEnzpX3sRGv2nqsNDB;Ph;?mzA0+`OZX+y0?Lr1>h566u}h;mCh#E?}%;hNxDZOR;q=b^x?CfpAt0J@rq+SuJbi7=lzaH(L!4gDlMNRd01gOnGB>V?@YR)Epl_*Q01Kn+*!tR(ug=VDF;B!kUU2h#Hx<|yux@1hlMcZWqzeIeTYh-oNuEb`uMR~qc}6Q?zGT;GV>^)O4Rjk?pzV{4tZ7_ExD64ey?j?-OgkN#twv+;R1o3ZSmj>ADP+91ZUO{QFvVAh0nx{T&x-vpA1v25A>rDH|f>2ny<Y7vDcS20>=;e_e#Z7gQ*aMa|?V$|<YF3AE?Cji$%aGF;IuAME;*MK=4H^6BPBMmsFKMSo&RD=N};r-(^!RjT4Y@_Q}WQwyJK;K_Br%SB*c4q5fal2K@l`w>(zUsSx=^2W79LNlo2JRj7f{vgnB+ou;OfTs{jnU6u$LB-dV!+(iL?X#x`Bnf-2A5`W`&f@S=yxsR<6o|G61PdCGAP0FRN0g3o%?gD=E=Q9K#?Ex643l9NrzGHct@IIM~f1!j52P?@hWgb&${QdqVDkK@{*l$)p=Q&%Gup2>ro>(TlcW%xE97emsnTaDU8sIK&vc}q|1&(hnTK)Lzm3fW($V-QVBl=L9P_PY<<MX5N((TJ=r3qSas{nV0iy(EQ~n=FbF3URs+RCFEhJO?BmIgwgfjP%87LH>i?+2aV$at_SIkC8xYNL4!0Fm5QP-KB^3D~jVP=swxtt5Q<`>~x82v#C?|?GfV?e+Mq0rfik&n#P$5;zj2_LaY}UKtxie*f;E()VIqp=gi%*ZM-b@_P$k|h10?>x%kEUq(Gkg(>B8C^xe=#)cs^f>Unj?t>-J_llCP;shgF^VWb`xwbQPI@ZzgAs7iI3ZOH_nZl%vEg)1PfI2r}R*Ko9GedhHKQEN?+6oNrq)s*@i)3R`ZQLt|WUQ(RU(q34~gsI15;W)pit3j-1<dS5Krify2R>f87smvRo{(kJYLQE~cgZ+|;GFLy*np0IjB!D%pfx-;Q*82Ei7co7`00(hgKTSwgnrv<#Qyl7k52O<*g!0eESv(Yq(?lOJTYlOu}fSZN*T?~|VuBhKYfb(KB`AZ}?X&qxv351Uj{Ke54x$>}MdJ^4I<Qs0tuv?-zAX?R4!Ll5aIX~gf*YBF!FZcw096qV4_=L}x&6D;D6kgsV~%Qi;{6{vjadoC}^teeAG+s@MsnoUlNg$7)BID-sOWEsfMb`m%GM(34jEtOzrVtRL?_ooI9PlLG#f`xAr81usZCwI@ekssa?8gxOQV@HBqnPBGtmgqn)Fbj|Txhl4-Bz`%OY*gV`<{``+CsZn`Q{nY$jb~~!)MMgqFIY^^F*Twp=Xl1rNqBL(I4}yjbU#T3l~=j+Nv0mn``zSl*Qq?Pg16^bvwVoai)}bL$jvSE)x3bV?2ilt8DcoJMm>#zMcEJ1vzr72RJXIQ33X*);>`D64Vu^t%F<y8*BpakE!#k#DT$?vL;g*3hcE$MnWsi*gVB_K{Wkh(l>SUt9$N+tk-#u?(sOsYbOMlmjyHNf-A-s~z=nFV{zwq*FBX`k0&_-M1?ufLP+6`DcY3KC9)MSqO`|17ULuTG0!4Kq1TT0|3OaW{dj9rNkt1iupo^Z!1cX=p9SCjQIF*R7JnJT|<QCj(bYgl`rSP!vOi3oRdk?o-OD29TK*(z{aN8~uiApRe2P}mE>S-Vh7_gNj9ptpIu!;+=h+HO_WRgkFt;nHp0l5IV0J#7XL=-sUCz_+X)Y=$c{iUH+%Hbs5&o$Dlg3{lkW}+*(P%5e-kvz5b+R0u)IkQg6rmjS$QN`@pyha-lGR@jNxC|lBmz78<2-#A~ICrWN<+YAaLwgk=A!Cm66Vj+{JWthZQ{sMt$W#Pb&puMR1mni+6Fuv~s~pJFJVMHN>meE5@)5BT^yggkZ$lHD@xyRS#LDvY=rZ!YBN9xVl3lM1W^xI7(6TWfhqEa$8T6Q}gXcdFa}v_<WAS~EySw3gMiL#1q$%d<mng^WHTNV&MTqSK6{UDeymvwjk&S$`PMjp!Zz9LO8Wl9w*ggN4lG~<8&xoTSL!0|kr4ogvqD?mA8ikc~#Tk~oy3V+UQc@UGH?9%G2;m?SGA2$@BaD!jl&B<e7>f{t?#HXn$Q6?Av#Y1XL-H9rwlxf+6ZDz~J{g?DLYl2Y!fG^axGBB%wGtVZZ1~2jUrVWgJ@Fb+@`=8(wl7Uz2{nNxG&}Y%=UtqPWLBO)D<!Z9Ulh|4kQye<;)JD59-6O3BQFivQOoARDi9fuXfYI)otT&F{;cnX92L_gBF0(C5*}fQaGsdC48JkO)X&M63STlwPd=Buez}8$WTKp_bHQP4v=mJ@nn8>yx2w|W2Xkk$Jt=v?25S7OkE7Wnii<>ys^6j)apne3GbekbMoP0_Nx5DhXSPYget#q3LtY`8mn4lX$ICT5;t3DR7=7@QR?-C=V1NJt0B`~Zh;yWw2&aM#@r5NHbz2f2&qU=<bW5}_eWu36h9X{HY{e7tuPot%JauLM5sZ?Le9{%@yv?hKGdkw0PDzzbH7FEvyr&kjMskds8{sG|BG%Z`%jPb&Ock2p$VMUWsLpCEWSm^Y9n)28b(EQ?E*YHYSVH#*m87~2IQlAJCkV?hBs`5hkjp0KJ#vY@kBNu8#jKV-2|Uw<ixxp)k@%x=NT`#l#Y9?Z3TLQ6=RlwthOVeXH)OSq0h59VK%gilln#lr9@cd80Ari163nDh(A;U74h7D2g+D}hLR4acuI2e6jx(q0Nv+FW2c@T}zGxh%=;i|nT_pabYqUBS_!)ltz2%y+I;`K8LD(ESkpw<wQH_Y4mquH~hW_}(1YkJ;zm?CiYG>*8-UC70q%tD|daM?mV~hb!ABp&4factI48q!#z>p(q7k|n(pasIfQ$sjNf_q93S5_NHq(I|s`{^vyV&XL{$$ZxaPM{NlU*TbfXc&9h4l}V?=gK6tD~{Y|%_SP_{o6t&us|f(4yhTl5oGVk-$a&DmoJ2_w3U+`c%iFbJ104?lkGa=h;5pem2_dhO8p*cEE@9e%EN1Zxo8Wwsi-sFW|}n_TT0@uRUcmqJ#_HV$;v703pH?t$d-<@A3r8TKN9j_@9`l1)m^(lePlx-y?i8KG4!LTJW@8v<iKZ-tY1VKu>F5+%L$HJ)Ywhy9;d}F_l^{AHTK%D2mi=8zN)Jq3cOQb01dQrnEq=26I{(YK%fFT(D7+&qGlddzgrT2VlJiJRSxG<N0DC70=p`k@^;5opAU*qRXW?Gc=H$c#@v+aV<mFC6&`}BGXuqnJo`ZiT+*%{9Sx43JHS#be^jp3ZlT<JJWUU9v^Sc~z*yM0n<C<KGZG?ac)h+e(l>$-gKcq~vf}{dc|L}bEDb&Fp9`CWHFj?zCKExGI<?CPu@K`w|NU4uX3wgP$|DRI6&ky8fZgDp!(Y1;cu^j^C6E&5h5A<cQLzsPE6EICiBVe4IVR%eu4vGnm(N`Ce8l8F<OmmZSsiex2LM;QzwRs_r85_nB{jk*myHAd-&5h~dUCM>eUK^K{a4~I<llMS#$TI$-$lP=bv-cT(tk>7T1}oCpaXE7D&(dtcj~l?{@n%5>**o-5?fiN1F3tK-0Pwfrt#NnD>xXqqs+8?=nU!o21e4qt=u`+tR&uDHveuOiZIT*2(Xx1m#$PM4Chw|CNSP!MBkMqS6#u7@YYK-ltsxJa&utR-8q6e<B~}vWX*K9LiHKylCq`9Th*vPdJ#|hi1JP(rIAY44v{!Lv}K7DSy8AU>z9EA6oKPbTgPZ6A?MWN2u6$kz44F<1Uws%bf0bpj%GbKDG<SvHyofVBMt?^6m>9z02Tp!>9r)=(g9Brg|ug^ip74>eqGJr5HNDT@Ou#R*dytctcN0bJ_?G0&&C2avH%%*hs_`XWzS~=9Xe1u8Vy30JIYutg>4RD86_Vf02OGmI@&7dX25FjBof(Is;JD;07@VTc^3S|+N<%M#$%8`=Ep{pDvjVXJob{b-rR1_4Rzp`(aSy<Pf^jntns};5rg2mC6~qXI&obQT=_Ul(J2x$vs1o6jG3xNs7ol8;yCJ4DB|)nb?_e-%XK)VRuol*ATt%7QzOqlnmkiuX_Lrgv}Wmk+f5MI8bq+F_ht|imaNh(ZVaDLLhU~j*nG!#<022{UhWX69gzOiy#7y7Tu}8ji30h0q8m{3j>P4Xa&Td`>x@hx2gxDi&t2!Rv?R@Tz&4|dFJnn80j*e@2zL?{5Y~1sil{|)ViCKeu}m55D;q$PZv}*TIw&9w=wI)({_;HcA=7Oj0f9#XkUW^dQcM8F8z9uFLuE=mRx%a?N)NUi*U~})1N-;20dWXxmy5l-><d(`shRF2on-0_56IbXjJQ1-E2}rFY1z?1t23M}^+ge^Ppl4@dPtkwe#C+3$XK+V=k<a$JeK@Kp9-i+hy{z11H$nhZsv08K~)+T@tOaSTp?k7nkO$zfo|6Pa)GI=dfh}zeBaMQwDE5U%7M>Zb+3fYrrg<fV=W~MaoH8wrbUX@a?~mK%;``H-Z9qYZ0FhnlquY75jqXD;%c@Dp7C}n0XJ#p*>7Wh%Yf@J_Tqu$YNdSUouVh+R+6!<VKIwYcOOb;#PCapD%a67*L2(4ajOx*QR@dRBl&A!0X)G-FNz_hjFXw~3fDpZsbJ-Bej;oe9I}9;hKd;kK2}mD2l-jULdT7s$?OA@krI<+tF=2%l&}WRd+aCap^Ox!9%wzyBK|4s&g*s|@z(qa@vBz~-HIy+KoEstXy6##WqX^qydu}@T$H~dp0iOz+yAXF;fg&QBP%!!N4Gk8oWq=i?|8n6Uy)Av;k#F!Iz5MuQX2MwPcoJm;O12NS<`pQBTCNz#5A{<tlm=UOiSENze~a<u36*~Zu(&O?XqD*I6Nn!npYr?;wE!l*hH8p-5`8hV&r8+d)XGBHfaiBk~ISD-_fgPN^Z2f@XPmGo|7L79wlYdFyGe{+}#8Tc%?xQ$+VaI2&|HOhxe-#Rqpmea((_lr$DqkI7mN?z?efU<>wMBW!A+SSz?i$s7bU$NM(G&auC;<W{orJH)Tuk97FEP$^m`YvXG)P;gm%0oP{#8EapD52uoJ`rck@WPz~pdf7xVUnV7;FV924k1>Fr}*~5g_Z!c1wps4}AXxh0+V%M%)De=EgFJ$t0=5^VNjvAeRWIm*;(ePs80t_h88mNhC-CFlp^PxgN8EGP9%*&Re%ad0y><MG)1_q9n%=g;iN=4wh_M%!f^&%6by%*8lo?0=GF$Y8~alq!B-BCPwonCl0;CL)E`D6Rx8ZlNKa#0V<3T`M~GgC~(Z&*a9m+a`IQqcxxQyb<<n_-wIQ+-aZx}X*B&h=DY3u)D8MB^CZi7(S2znEv;aUMUCyK@MbV;+~L)RJH92}7GSu<cb6%#D4i9efrFLB?5fy%QKYD`fJ+tZ1I7y+r32QN$kpqr{iQIP$k*=L#gd`{FY}T;@6Gh!X%KN3aI3|NJ9NrB~!ecZpo`Rt`ogoMH-H_nPd>sYK!2SJ=L4&Qviun^rw5&rm-9ZzcSCl=Kk6QkZEJPxXiunD9#Cj&a_o6AYv5J1lw9>?!|z)f=S|gszDJ;q#s|1`SidY+|)`B0qzaYIx~Q0j^JsR6!55$-xRrq(=lBWfMKTcj7k1A#Jl}C<0>uY3B)SbMx>zF)_~<XAIrq+sgH@s$r(;8MreDX3qz<qJru|@`<dBM)3k8HvTfn04rSa2!?<yaN+7r0843h$j(KT`h;)Q2w#B1ds$DC&pMUl>7bwk=u<%l>6R>fs>zd`o6gX^ut=f68a8?-POXPZ4fujT1ZIlzm$HB!0gyS)@E56u)uju}o6brgMdnH|jK578hjH(705TX2wwR#;vo2NR5P&k@@CR8GMl;K^dP2B}LL=1b+TiinMl7KcyA2}_cIMl4sD-Ct21lAD2))LI0uwC(XcP|XCyxy_yyIGU%{lZHSUej6C|eb+4W-ZGq%<1?7BKxdVI*1<0a4iSH8uQ?6WEx$?lw{v<e2n&-uEaexheSE7CD?*(#9MR_#^o1@zzn1+BPo4RT3;z==gS`qUv{kwS;0%Nhl8U%U|?EW4elqnRFaPT^~cN9p99IVQYV>p`V4z+J4_2IxQ9KG0I~bz?0KyM`TU(<_!!$vcBFoxMQiZn6axi+7$mG>hNPIGMZ{s8UQ|Qn<Gi?>$`=?1ljOIQ^9dK9Q)}fO=N%Z!mYHN1U%VD_`4k=E%X=Y)bt)+qlDG}I<jNW<PlSEQR$(pXUWQ59I>!NC$3gpoCpXC7?%$=V_tdbM=vkNF<s&l(~MFqoB=?JzfeIyQ$UH8-TxRTt10~sibPL#m?$OpE9VGPksM3#XS_o9bWMra{Tb<4*OHR7cxu<il@vH{1Eqqb%qP7HFk;<ygydf+UUWI)`a@G<&<85^Qr?Q6<Eee{n^r~=whHq(_hW{CoH4}Xgtn7AVv@D^5j`Ux33c)k#;v16R{%O6H#@2#O8D|Ts1ZNkUL<GXxN1_t1=#qoZ*O<lbYwl-c}HQI_3fkz<Kn>b#is3Gnuit)c-7UwK%?$xYmkzfcKHH<<c3lTpDnDTn~1h<6yE?C)lXGYYW05pxTAvTnwspOICo}90NL-k^&y-DNn7*HThJ{3G0@4@y3+xU)pm}Dnn&YI)B|yDb{9g&2`ccg*AP+^F`3;qZpgX1a2>Ud-dkCeC9ULJ@IZKVR<WdjPEj?UKCq48h&_~#DR5q=xY)RSwq{8;e8fLMdS^{Zt6lrc^6fXzEe`@>^Csy+Xo<wJj}XYqALU{ELqjm8qaQ$PHgcGw|4byt<i`{PvyxhuLc++L?8CEmi{e?yB3JIpJcI^cJ9N+bbLOJ8#y>)gQ#<C-jcm%2p+%M4Btk1g<hyroDHFN5f0o_Xo9QoWgY!nAz60MyFF$`qNy2$v$)~_!e-PLa&2_dA=FIgW4Odp0*1mBapLQFy`a-VexW$v{`zfTw=O9ft<oIFVAsX4K5?qc=^pOokq)dg;AlApEE0^|jJgFsh1Pcp|d-8icv}l5t0Mc=AeX>FT7?aW)a<wGbhD35Gsy*3gxU^`qi&IUy&wb@`)p-vp)>f#?`osCl0B!R}C4-GHv<N}h+WcRQjlp06r%cRMhRA<nX2YS$VK*Xnr&MY&9xPV^8VRv5M9^$zY8%K351;^okrl&O5^`7ec7`1q7A-!mFa7oU-#iF2e9XrWU9q<V7d5IC6d)qKvUf&eZ?3#}=oR?lp?L8G0Vf090^|amN&~6v%o9W)Ktu|bmDTuOyEDREAxE^IlY@!+LS1aLa1BP5CBY{^dsLb9Fp4H!EDO?Nop6XjPk*xKiCNr0tT$4H3MP}62wfY=ve|5`4TVi#=*dPR%GpzadD-iXh>W5=FzQeCbcE&F=T)xdhzjDg(L-sELrG;1!?F#;HW7^rTC?vEs^a|o7-6QWN07u4PuRe~R2+h$xnxnQayZpKW-4b;t`O0eg+d`?_fnXch~Ubgfdoe+5)6P?X^SnD{7ssjsH7VjOcBdK0=79C*oqr8L?kXJ-2upe0w#3+g@^c~p6q<pn>XepGp8?{P=<o@-s=je(a}O@{Hr|c?|~jhslX6M>53JRMT^B>t*@&?dS`#Tl$hR#YvU?y!^1?IlS_-gPVt{UJUn1vqdS$e+O%2mPbsOD_Ztrq3Lac4^MC%!>Jv;B%Wn|Dfl?e7rf=zpAOK0j8;y+YZ$;f5$~otprL`bXXw#vtSS^JZrtb^W_H=E9sMII({?s5VzAeM4bccrqii7%{sGQtiM*fGS?V8JN!E_~G9t)U`<8K24apK+#o?%8R#Dr@DWl$Ns1OZ4I9vC!C9ho9D0x==-5OIKMtrwypf(S!H0*40pe&?-M0~I0@w5_rmJf@Ne7`Qis#na>ms2~F2cUs)|C3G@4G*Hl>QK9`WZfh^~X@Lg{BJg`oSurj^gli{x=k%cOaG($YLfgmWN&SZbheRXioc%rEIvuIu5RzP*)<R3u3mI4231KkEzrcetprP^LT1Npqk;bKgeM*5w!-O9u0K>um1VlrEQw~@jG|;#J1Rxq18-P=V5P5J-<lND+qzVw+qnOd3<Yf_TNNV5KpU?);crqw{){bfdB8#DF>9n(&&_J8w3Xz8^eSYnC2oWSmuoIpmzf!4z8T6hcifB|2H#w5@r`7vXUK*W_tNkkHS9|-LoLzCvVOqui=!`i!7}nC9Ek{n7YCm~Okt>bK@uDE3Da8RWz+~s-Km!(#fCyNi0iq!RLIepO8YB+#{~H~cKm{sjm>}}raWtZo0SKYYU6*jfe`5|c=j^<%X6~H}bMt<NQzNuDliXxxDi+7;s)S@9ie;=QncTjApW;I|MK@CS-ZeTUDxbdk?h}8eD(-t@opPo$ghJ6)ZFDK;cK<z7&u4ts0xj6%1cglg8uLVY5*10yOkWHcE$ZBsoOAV$xcZB=daSqMX+}&Vbzx%ZrjHKyP0?K(9i2U~wM``Q1zn}lwfuN|hoemrRtqT$e6*kZ_^Orf?}T$+8XF_ye#&lg4}<X;<DE(xqL`4X`+W6Bn@(9GOP+B9X&2ThLuN1_*|{<<XgZaaxjz#g^99G+L@gV$v7+YFHT7mEmNGt{;*>Ez&#z_Lia#?Nz0=lr2(Aiawd{z=lpH0Y&_gJONeX%P#>qLaMk$j#B2Ma~u0on3anp?2<<U6O!ztKs73q<ASV+#}F!P#A?zKlo%ASUtSn0;&_+w7@ZTgwB^uTZ!pvux!;*V0h&Jw++!*I38>krS-grzY`ZbVCp*2Aahu=F^t{b3~x7g<Palu{8=t}y=buu%)BX-$Q{Rw+!&DJL6$R@;qp;eo8NchYW-KfdHDhN|$}@?xlsbftEp@;y|UHd}P2Emk$D=t!w(Oy+6|WkPnB)*O-t3Yq@&_R~?x;e<{mrR&3fSm|_4l3t_DW*_fSl1+b#^hQV_7neit?mi*Q#;2f12yuN;sPQm#K}5MA&H0itbdg}YoLzg^=$VXih8j<EbT>z>jqco?GCnFNxWL-P5B(@rj3cDM*R5eg>$#8TAy$=Vy_^ePl#7xx&~q5*<)}T{^vJyZfnnXAKHP8n0`sxL>|GRhFCKD6*D??&!z`X_O`~bs?PaU8i44IeU^dZM-E>9%!1mCf<DtL^E2N5a>7P%GpX<^SpUfu1sO;mik82_8(NqT3NM$Mxvn<Q%hFv|61UnZ+b4l)HGD~rMAu9tl2I_WE`f_<V5ENRT?4Qr)^QjuQXQ@gQ0V{xyWfkRf@p0E@{aANZeLme)e>zi@O3N}2%S6qxEQ<oKO!eATxy<t@mBSpUD-VlWlTyLIs_bdZQ<1U?RuHqS%4$m0*MwzFRBxhcP>!sL%91cP7DstmTN=z3N?(olM{{`aj=}>;${&FR>$6Bb#Y$D_ssb}cca>h%6^%1HJZK6JW~?($fIyxn%RC@=K}kI_4&;%!=8)1Gr{t>3RuBX|?b(2;u2ic!{qD_qdDY92KfO@ORdn|_x@N8Pn7&tCk{_kSGy0pTobE59)bBkB?c`ctJYnGH4&Lh;Y_wV{<q38tgVF@Wk&-?vE*6jWXsN|>ZMwT@GV7zKjvQ=Ga+myE)~C}aeQrklCV$P&Ca3o&HOG>hBuX=dKT|sRLeI`8<*<a;BvtCyoE$=&@@FR$64&(rgd)QzqSkR{dmAO`)kZ(lrYOBNYz+FfffmcfJ?Y)o@4Di8IVqvK=SCe$?n;j?YHdAw&ZYBQ<Th>3_nP!#?%de}`&v4#Uhl8iry3;}+x>_1uyZ)>qBdoOxU7<4d)L}d?sDZu^Q_HolBZ!Kp-Bs5o}yE<H5}@V5D;iasxz~_k>dE&vUOHtW8M*P#z<$RtV5}*BZJc_Y>+zj9&9~9k~17_#tAWyb!s!ksU>M2F6B<dN9bAw3!)6ZEMI`NW>LX{t!3G3&FW8-Saj4<#$*~dK81C!?uMJb$F}a<1?JB6X<#xm77<p)a)x!3rPVf8H~9Hv(dP3#@jia1vy6Q%NRWa^GQ1IjgXy#kTJo%t#*YvJ%I|_RY!@4;MU^WH3S_zPbRJjfpGxabC9|oRyh4$<z{|Tx7Ki?H+D>(IC>j&Z6Ex_Q{Yuyz(!uEu>5ZCcjrUR6#1!TTiQF)l(7e%1{p^+KkAw{B6FUMNx4HxTIv&vIjCV{-`Tv=${gv)Qe<iH)sH?HTjJ*r)^1WNj|LDy*?RApzb(X+@AP&bzWz0|AT_-^^Rpo^|q)iDCMFujF@TY+w%Cj{u!ArA|vgRl~91cfv0O5aP`Sk5nsh#t>O8{X3ga{1~99Z!7Ug~yUODBCi{o6U=o^R`w`03R3+Q-$cz0;*2E1nFfPO&TA!wJbg+5|zX&SH$`L(RWtF<Q!2v3N836k9j?^6Hl;bV9{HWx*}jo?k0$lVaVJS#xK*OQuaJrRlvmkKNtc+Sa;Fl6u@FPb4mm;^HQBGXI?gd&#tA;A$<cbDEY~3yi}qU2bxd2Oy|mo=fD8Sm+B|EylOO<0>(YeJj3Ggf^&`O39?tTYRfmmv+LK(rdlaYwJ(<GR(IO-se>DWGBi{>z$QiJZD3#bc$3mU5n?ec-}fOnAlPqd-|C1TsbrG+%}o+C}gqFNE8V(UuWEH0+v+>VUzclv3@8)rJ+@m7#$KE5`Hx{6qYEO^4{1KM^0yo2P8UG#t65S1`&m&s!$-Ld~4krt0eH&k?Z;|B}%h2*(q7$`Q%1vRt0K{(iE#ZO=-{Zc)m0zazv2b+T%s$<clU*qNq9f0g0S93@#cee;#vmK{O#9MGgl!Yc>>&?svh62u{xANw%Vil`RX2M#ZyOQisVF8V|z)#?&E@3KJyaMF*HDs<7nDv>!yuRJ){_^hn`{NR`JU_r<Z0N<+GGzF<}wZ2@8c7S(leri180b|7h&S<A?>rp>1e(O;vnEhpnlj{c)Dxc3_+4u#TaDDZl;i}J~q)ucyexR4`}M0J*u%b32%(Na}a)heCQeFT!bxR5GLTMUnZfgx&`1(aDJW`Vgov%HGd74CA@bwQ8E<GH%JFfgo+vpNq`bzIe9c=)@Bk%vpJ<qE6H*8k(<vl*g!m<D3l%d#r+EC>2ThMY0L7=a8Ok*tpBPJ1{!cxWDya`=3r&p7WN<UuenK7$w?(H1zb0!?>=$`FT6Rw(HeC@YU9E6_<^fnLcnnzpDURV<xY6Cfc0!$1HiB9l%<BAGxAlPnTHROAZP36X@v$Ses%(ivqK7y$qf0000G006VJoWY7+#xy<WKcH=t3uZs~+?;cq-?xuQ(ya0gZPU^-f7ctu1(oZXp2$$j!g#Vqb-^bw*Lgz<CO*fVb+iWwxWE|8Y340$67=RY*{hYN&S|N@A6Kr|QbX`X>MPeE)QMjGEbt4b0V6;di7u($!i`cP&Iz@yYGqZvtG@$xVtrd=D8Bet>$$`q%C@QUUHudhuy!z3t6kQ2%Ei%xo2k>aFurlYfb60Ff82C&ri4VWDr>R<?6QOWSi=Q0?d|d~;Tu%@tkT_P^Iwoos`Lni+nkQzAcHX&CzXgg5!KEcQl*7HmYF^n;h)7(q7u5n+0TUvVdorZ1gNma@bR9-a@0)F3B?Cs`a*>GIrs8KEhs*`s5q!cGu6MQ(zo2G3TO{U(rhU%l(rpec-<n^dT}!<rf39QP%wyeax_L~{?LmE5)@5#L3b8`>Y5d^pdwX0!n(Z1wgdwE1*IZ!%Sne&7JqUB`ccr22AU3WloNqAGLbByKr2m9OA7fiC%>RX;trQi^>~3?AM1$N<Lh=Ym_&NewnjH+m<u1tlIm$3%q&So;yo1bg+R-&XE~3C+&`D&5t#o$*1!b*t8oPS9~O-UNfYeMRP3$9PNfAktxfjT6@uo|!Fn;7mhOu)B0<2D*1@(eDco5;jNmxEg?w9HCTqIYy2@@@IOrzm>80-xkSAU|;p9|ynRHssnehv?cp5KQ>rlkNV<hPULW45bMN~w95-WWmFvD6v^c|e|HKOq7uBzUgeO>Rh{^P;Nb-be8wI1AC$HlyRG+!GuJLJ2`_<&F&KmW<akD6d||1p~ewlgP+syAdhXOXNIk@eeXPj2ZaoXKHbQR1-Dq(pV`ZmJ%C0+yh4Vg{@HDssE+{sKMNo1zjQFg#r-yP!HcDUXl9Pg#d5sGVapadXRSJ+3yI+wGvAdv(ECcez0+T-0{6Pl#%K?94vAA}_Bl(hA}RU<g<XG+lut!kHPs7m}<Tn9CdQpr}E}Ul9vJFB<#woS(oBb8;3-G?}DvK?T%iCdP+OTUpR#wn8Mh7*F=->oC@zptI|TB2F@^B0HW(s)wc<<xluMv<oN{5i%roK@PTb)sVViNKWB_dB_}taQrT=SN6Pt^l<mK1I%bjhJ0UscxkEntTLmNk;6kUfBm`<)p}!G-H)pLN}NJ-7-6XGQ%299f!o6+^J#ac&*%1WDtyJcC%Ww&i;z;@Eb@|!8}l*FkC(eX>gl0q(Krr7O5oGZa<EpE*@EHzz9MUe$7lu@1?Xg{m_$iNF;&nRgFrxtxT;W(Q-`40`B8bBKscy=$k=}VbfX4Ay)ZC{z5$`{%**I~tN~sYnCDf90#)HU+h=wYImADZG$sXN9J#tMgapnQ%u+H&TcUui;HU_q!iJTI6H*wZC}HvOT#kTC4MjgzbcJffwnMA=>R+D;V=h;4Cu1V&YyGvjFm`AyNtT`fcYs7V*rFNty9wz}74m#Vvq?lGn^RbC2<ju58DSDB3a3G0{QnCQ;j}YP<3Q`D;<q*d-D8UD(JMCVYGulFHdzSa?*@!GercCG0Cq_kQ^Y@(gQilACWMW5Je%p%psO(Z3B?HEg_~y%R76CKD;RJ<FFYk_J&%>Xapj}wR_20}PI98Fz4TwP^kHQaUV{s*%;JBQ!zP{=0BFP3mFhGKZC6iFU3`;P3|py!s|H@hDs;Myh;6g+k<E>4%631%KIwh)bpSS>i-_!WtC2%4A07zoqTixfBMOyoa}voHXI39iwSzD|@r@;M;&Pr_Z0fXEEs?m=njqnaIgtqnAmb4An&4OPKn`>eut$*goIuk6Dzstbd?04Zwz9$MTn%!$cX(!dB3w#;mBn(YrYJWYoVDv`V1?)Jir>J$;rr-2#qxep&AiEyYF}ubv~ZL|3j#=?Q}U4xX)03#sf$dLl0#a3M2|0eIf7xn=7ca&OQ!s~4wWdjmn%X%IkVYwGi`Y|NQ*UqnirSWPD^}X(Zld$2*5oXRC`j9ue~JRDt72q=0wE<fD~r&xy~7-EBNYk4{K2>a+AR1rHWkiAxs+kiizITteE!{2h4#pUcfShWwSt>8|jf8(#+ODsSc6{*4r7*ha)3LIVggqp(DAcX8Ak@MmGn{!Vhe(#h$|5ecH$O8ok!mG8P{fs?tDOolJc!;D27by#~GJrFVVEzU@2IfbH$aXCif0a~#)5SL9hD6Em%lgfV2E2f1UZ4w40;i36HDWCJenU<dmHb?w`(t=bqAV&~k#c7V`{!wd$|zU)%n4o`x?b328?UneM!oqe7`AvP^XlELOSJy1q0_W~@KB*=5+`LFH6IIw?C6K|4Xj@85Be<7qGTpT2O&j`jwhCak`iw+>Ece~?==U?br)nlsO!V`vgH`JN~qiu(p773LXwM0C?Nj&qHYEHYOHAx6vUo8^dW<-pDIc&FOaSK%7Mjy<T2UNhq%VywAWG0!y4!y1IZn@&2rj;tp;+ba%@*#&TIFkE@o*<9$`sst)D#JreE-7iW2KNIQ5>n?>!cg?j)(?#|GRSO+WmxyrE0>+```)<|?&#mW8$;}D;PZa6%8BASd|H@~qj%o9gE<%!E6owMkraZQG|;W+jT|g7dUkE6k7V)N%6OskjAQi;*kf5V_;9C%B4Zn8ilrEm98cMRq+~_^j@j7OIFV4ktBe0;gX=$O)NxX$r15Fai><5-Cm2m-w@0_*(F^NnR!B5`;v}Tpi#LdU$xue{)arg<L>7;U?^Bg;U2{Lhk+s$G;UqNf0;LOjB3V1@p+yo;u`NOX({~1hy)_<6?r+f|FFY}^+?S<=35)2BkKzZIOQf0R-OTQGAf}8<us>Rx?4Co98Z?3V_u*=M>B0jko&zS&ZFH{Z5Z&cG4944rVp;slD+D!5BMKrqds{%qDIRbxtbQ-lqf*e~9qZ5-pArGuF%9ojaM#{%rE00By9p%<km_fgK%gh-JS0E`z8I>CZMPG}&gt;uK3@Gr@^rjt#u?=zlMd5jtY>tc@zjIVgPKQTc--StirRs?h+5_}A|ILDW@p8u(gs*~qRf)}OF-e1MxHNi!vW&L??2zHBXMq;XUIn9mKUnkC=r|gd_F30ER1cMM2BBZI^vPzAYf!9<1wCKtegSrG`%e$N<J@7`z>q{sr1#6&Th`CscB7zHBd;XA!rZ91zje$!x<!=!&`J?aCl^qh|@z{>Xzifzb4jw6^o--(rwL%cP%B)OAWc=;FeaC$pUTB^uLp9eeb1iFgxueIW%HQ$gc8oBe;bsRs07-h)0nTAd@3q`Z=Z_5NoR{0;efZw#lR%9C63ln>&^|>W;%FaA$R%0-J_~oh6RUM&1N;VWioU`d<$6g-Db3rqcBDbn&?xDZdgCz9u@eGV)zb*&h;DGdPHOP3-{p`FbxrazcSr)kK5VQN@!1YSx%gX?VzH(Kqc(n-{w;mOJE@>Jo_DGQon1S!Ea;%LcqHAepyN1j0?NH=)O1agSzM=x@JeUl^2*AUYZ3mkWIadCW)Cn|;ppw1O+3F9@=jr>&UenNnn}LrudY;)2=cy#qjwLiPubXYXtDEIOzf_F_kBsd#AbExxPrwzP3rdObf(s7a}kU{^WkU4(OjwO%qfaDN?T;DJ&<DBTHbXbsP0oBF{{Ye~4yTL|U)9GrK2v6cF`FwFee_&Y5sj?2!-Q(%jB5bKJKz~c35K9d^$57=%CBYNHLRsbOIYa@OEpqY?eNbWM;+n^}fq*g(a^oC&x+T~Z@J!tY=D9sWoZ2<gWBIU2u6*`Z8+*xWgYjWIm4wCDf!JAegkK!4@MAVLOn^N)x*QjlDremikMpDd0DpN>ju+NZAwRm8Br3tB1xjF3f!BvQ(#No3C$*zE^_e5ji1EVDOE~i?yX18%~nR7C>+1*JennkrB76dMz9snjamI!(Yp=!Pdp!eUy4&bSw2H@=N9dsLnjy}3`gZx^KrHDdiWp%^K;@k{X&<aH3K-h~ookV&~s^?Xz%j~x8rNq?KFs&@6K$7}yFaEIf+Qha!fG38j!XXoK4}HNw)SWamfT=ewF|jU2h2yYz$;k|yC_>LmG~MOOR6qG5|3fwQ&xcQh&wQJh)5*_pGv(@7<z6qaK4wFB=cgM6VKurvgvB*<T+Qwr2HPn?;`ye-97k!xw5xo>O_eGbV@No4D_}G3xz#ohCC8-C3l<6|2-?E)VTWQGkr%Ztw2lu?<Z&@k(%1-G^m4@phHK!4LcsB9+uL~>A-`h~@@q}VFYJpLw-qD%`1@OoBF{|J8A6uRsD_HKrdDQPz{<7mWQ20UEAN1ZID6l0*r)aM8HZrF!37#&nxJg5SW&<{TsZ!YC%}Lvw4(0<$to?x>mmA~gYT{miguw-!=JIL5{fcp)^e<eN=cKx1#u6`TQr5bBNOtFjGU!7AvanXgEoQbhQ_i9sYVj)t!@~FfK7-$!ev~lUnx6=kk?Os0KI~A$czl{(V_;e?QG*5b2j~=j~)&ZSABhLQ$&e&FT1>ae@m3i!I<dB5Tc>JHNcabvcP-Um}s>}qBdfiAL}i~{%7=L20RYDr4Q|7<m)=*E5f}_(OQ^-Bv`rXorrosFr>GqUI2-1vE~x7>5MN-0R>9fN-2u6caHsh$V1cpP~yN=y!G{Z!%amf9vG<+LW-QxjTW(R*AoD!(WlP~`aVR<Q)Lophh}rp&old@45W@gRbCVR!tphQ?KQrO+0Ts@%*2CEv!SBimBVPN003m_5wD#AG=`4oT%gj4aYBj-YQI5YR>NFQM_^bY%^oQlqGVl<xVJv$WO5elicj<qo7}N`vraEOZ2+WR8@}z~#QHCMx~S-t>}<Lx$_Y?C{%Xs>?3o-~dGsv6_Cr9BUpMFTuz)zE!oR<<xbTk>P5{+|ll=bk^{1YRjY9kvZKI;F1^b}Os1H&iV_djSaghtelHtOPJ)hnCv>Y@M&jgJv1?$n&j==VsmqV3t#k<YHLo~?9Pqh5L{A3d?6TfwW*Qx9<se_+Fa03V04j6*mf8r-IZLe0!HDr5xM&A0TskwxH&qDmO18jG;A67>KIcZ`*7IX-m^1TODbpl97j5;-NcFt=h+tqJUg-dX#@22donfJ))bWqwto5KUGHwG5%aT|?ZdXaGNb3~)~ZnipEB0+r1tV!^vW?hwGALWErMY@RCyl&87{NulQ`}K4opxV{~jm!@py5BE#6X4}C?eGH@e_ZE9ajl4BRdBA83)7E0hI92Y;fA}SeV+zfR7qj*Rfx%}uTdk<TKkyB>pe@shQDIvCK;FKd~0ab&uqR$laV@8ARk*l>UikAz^_@XCIno4nE$2l9zDH)_GRCn+9;GTa^ke0kR|d?yR?OOL!l?Lm2K3M-uH$fonNZ6Ho6x>&K-sJj8j$)5f8KCEiGTMXpFO3Cr|bJo!OhB2!@iJ;_!7?>y?;B7SgsMwF{}znpu>1y#4w(EH;!Y+~m7gEq^~J3hoE}IFMpDUIJzvx}ah$MXbq{UaOD&zK>s;SDngDLmA74v4#6xTRdp%hA~f|2mGL8?&3?-V&}{3uRtEG{(_x!ud4OFn<Yyn;S)pGwQz%HcHw^50l^4%kjJ*)BFq}B3|HtS^cG{&Y4D9K<roS)Vpv^3)u<z<h)d}_A3%b@qZ77@2SX3OCxO71%?t^aVdW|oYt}^bmP-+rMk)hE9pfSWG$jju?_HY7#Pn`iq0~u*N~zuZ65QA#E0UaZcR}h$jV)dMVEI56nMNu;6dL)3e~#P|z_Uhxr)P!OVb38U@-{5Ls4yV~d9M@c<Anf&`dZL0qDW3pz~>+Nh38b7gE9ZP#P<n0O>rlGN(uX<%l2Ns>)fBNgfB@`)k>jnSM5Dc8TEr$2^fzzffphpBa%z}y`5NQiP8h#&?v=0DDPU4b{Z{ofZ#6>LFlkP_ph#$P+JRO9NJ<?LNxTJ=GXL1=fx;xZ0d{bC(S-?uJ{jp7es=~UIh6q6kcwR2Bt(6)3{lSa0v#XDjc7=i-2`?nP?6u@EU)ymSZI~OWGJlW~2Ve*UEGOx370QO&WNfM%2miV^EA{yf3@MhV^6Ufs&=Yo5Q}DVfq|KO5t8`L;?7{*=63^a1DBxgg)^L!u}!Q_b;UQktvEaPl@|so;yZ^gjKAzZW6<uZO98YFYOWp$uGHOMmGzrPX~NnQ15=SP4H!Zb&`m8#a>%S%zHm?9#>Wtn@xhAHZo-)ZlfzsB59bPH2l32(V6I<qS#a=5c})b-ZUSq<XQci<+wGJhKx5q3_4lU2b3~{&U$|frA$|5;@}^-xiN|<hT0dGwB)NXRt9MA4h%Jfsqzk%&wGIYXa1eN#5D1^tR!$v0U<4ukcUNdR-$}TvPW!l*}SmLQPnyS=av!U9FsytM3aeA7MP=frIWz(XnT+(P+IqMYg}QWsWU<{M>Z>X$Zb{XEG<P?2X_0q?QYw&QFs?mQDX}@`%4L-F;pnYm&|n5XwWr`^E<Y!oQGjG>!?&wQ`>`3)90=`HI8gXV3Qfg4T&fK?yY_S2|2k_9sf|dpDiPM*vIddW|BA1yZSym^d|1-SxSW>)s9TIrh5@22SfN`I+11C2E#vzco-Snq{w2|8*9CUW7L<D0!bCv4ejjKuq|A}t029WUP59VG)!&=&Q2CcU~Klei;0B12TU#!ZZ`EJFce|FhFKQqzP_?Zp}C)umR9vrv#^OBDaFMNYY~zkL}X^*C<9&^e?wvb5g!bW9_gj2CmYXNb^NnJMv?BYSHXbRFvzC)oj~f(NT8eax5M|C=QS=L{Cxd)X3YURUjuGP>=|!@r1Q*%pD{`PMJB*P6cqe!Kw7sHJ+Dsf005=5H0WMc3*(IxCK`(22PEn9S10nO=)M?Mj5`(oigk(L#*T=PI7qtG<(N-|mfH5x$w}*jR(5`nEMbM)lU4MESwOq2o=CwE$5RY~973enx=5`KGPEVr%+Y4TA#hG~QzU-bNaOvzz^RETyGK>neiJzj1+3jhoSVvU(A6jbSC^NS7P(7Bq(Ln}Ncxorx1`;XOTgbzPR~Kx4A~MywV>Fo-+J&--8boP>bQNAUBjxmvqD@kw*9AIe^8-hmvl=yYdVRN=qp<k%GIfl>nx?Dh^lmFl-1;?iC&Q=5t4cL?aiK@PO{XVN8BU6>KL=MBz(l?wq(I5A}2~gL~5k*ielo}L4m=nON=}mz56jh34afMtdX}+yE>~Zt+dy@!g&PDeJpDp*O!%+S~HRG-o8>?OQjyMezc+tQw}o*R|$3gVj%C31qQ%fnJyp91dWpnR@^Co#w%RPu$c$g=STDe?Ade5lZt#mUv+pRnCm!KH1pgR4l!AiY{<`#sqkvJ+);%PbGHC+j+`tttanseTc?o=VgL1^$m>ZzBMzF5o=HPorjR(>Rnu%zmWy2!f>k-eFmn`pwC-3j4%6WpTdSOAqHvBdy2%tW<Kh)olmP&Hu=d7kq?KV@BH9fme$<|>RRKVdhhhb?##&?u3fYxqXRz&Ml!_;a1EQx+xHcn*&FvQ`wYteBUh|hCh<_Y_M<ztLW>15emA;f9G$kQ)ACQg5Zcjqv)8Ul!gfszm8x2;_W}}d!dFBuU&G!0g&&y%*(EeS(Ag!tPWA4N5mlcPrA<Zn0V=kft(P}X*SdiS>)uWg^AmY8+ipjTFI{E~I5C{jLz!b)Kobak%QRF$4c5jl?bMi8Ni`!4bi57W*+zrC(zE_oGz;KWSAz_zerx*c}>0kJod<}2@0<=@a27Hn5S7YIqpALRdvmy4Yroo&<k}d!mE6iyyFVuqaL6wiH7JCyK`(K5~lNd0*G3V6}9QXqu<;+K*f|jP}&#<a1P075@mzd`~Z;|-D+YdpUZ!q#F%+YR21PQJ3zqY#VS~t|VKedz_Nab9r4PQGXcaa&<o#iC6WX6e`26tIybbTVdw+L|YH;)t3YbehwAcYfb6U8oP2G-RV_%M>=74@~GjrWK|Sg#5m0P2>>%L8+ID;A3vo}7+bkdJWKjd%?{^{Ey|PX4&{g#|=V&(y?|*!MHS10WC^*ok-peR#i>AR44DA(^gtl`J+JLey9ZH#CS=)tL)+9I*%r=?ty*IN)NvYLVI9y=#86Lmf!0Y_!X=h}?hyZ<^eCG7!IZUvwuKa8WKcgmH{#34Ea@wY*^I0KDZ0{*$)xfYsxL<`&JO8>!fU&vrsU5l4um9b^wyNRB)3<@qx*UXzl*(i~U-63tI%FgDw*dVZMZry$Jm+{j#ic)S|yOt}+Krnb3%2SAO43!gPlzT)It0)R=b3c^*FN^MVqZ?P6UZlxc~_y+_LE;9Cdr1oOf${Ozy%%dG|a^NTnxO(+CZdqY-Fx<f=@>{iMQT>?5C*B0Gs;c)6{})ggOe`FtMRrh$&Uwzm!kna}GrY0(t9B|f$T$=_#R%k~pQPG%yal;%-^*hvt&wo5oKH(L#X^9wUCH8<(%bCla?G(sl*am`v;S(-3BqieeMBotEj^hq!HvXK^SNjG4eW&)qi*tK&_P!T2}z+YrD5|>N0>fRCjm>#Wf=BamFIc(B}S{`fpVYUyp>zX3txk<s)!_m08off&zM9?sI*OyLjr=0gQ&~~#hnk0EiC2~GLKwwDxP8`4g$#O{;E%?^{j}p6GSr9mZ;L(K6pV}t6xo6of<8M_`h}C<0pbueO%^y37dA$J^0p-=`7VHY%z%!FM36DGc0VrxR<L2W5bL=WAS>PC0R4UhxMYFFf{ko{jfo0TLf4r`Sc(v-(8YEOmphXU^k-z_zk|#9-sYN#hZfmzO?5!JQC7V_P>22_$sOr?Q4S>?5kT!yBEH-5AHJ%%s<c>V-SrA*-DM;(7+v#o8L$(2JdJru0<wLwLJU-M-AF7yq%CXrdWCSHk~Jlm_GoP&%N9h@G>QsJ$)@M`M?6Wg){|?>L8FA3?#Qo5gKO2F3e(HGImmfliQ*?&*{j=bJ@tn_-pUy$V9KO@SjSl#6t;8d5j7TO;y96uBB7(l94c7Mcb`J=h!-Y(G0C<*f_(g=_bcz^Vlv{=a@&ih%#oecfthxQ&QW#F`>+NHW>SVb;iwzR2X`UwkR~s9NWI)^#3Cw{@DqjhcEkCAwhHKI0-L**x{?(?cUXrI37qXU*q8M4h#)C4+&$~e9mUDR97qnYV=S5Oem)}>m6t}Y%!)O3^bjftd??${Apzns1^ZSFZtAo{s%^l+;wjjZ}(d9V?<*va)k`8>#Do^Y-#KVix*LXIm7Vu?e>CAO7xjtE9h{P#!+&r^(Y0gTem@Il<iaPJ*s+Ctr(G!W_YR3?n(J>7}lun>A>cnlT*Ft0ZmxIguxs{dZV7-w613@!MbaWnYpOg>bIJmGbxi_hApTw2$SS<hAHXsR6>d2VrgpvMFcbe>mK^Pg@P0abcPNRI*3;d7ZAm{X9>Rr+!m^DyC$Nz?M?#G>zPVvInakRG2TLWt>B<$P5(wJ^jCX<g*TEqhP?UZ*J7(m3uwDymL{;^k#uWN%^FZmf?l5k1G?D0Hg|O$kVy2t8`E3jU2IxclU2eP*U14g5}02v|9K;XLEWbOp}C5k9M%A<q-rW~;-*yari?1JR&KU(c=0OfL(v1<Jy()MCJl}~a!jLi%!nNB{k6LraEjn$f|;Zv$VmU2KczD?-gR**H5#lwCII+00X2Q8*bxSL?%R}7+&g8_F)r*b6jtC>xo)=lsoO7<z8o26N|6^;PI>wRjMa#RQUa%lhRpDW6*spL;M0TfTAWIb+bFM6v=9}!NVIoYYe%k+1&8sJC;ME{)K@&c8EFsUFcA&ltts!ffEb%#?CEUvZ*bBcFEp&9ADw2fd|X|)!{y9sBgq{OMj$Vy$9?Nt--+zNv_f?~gal9=F_>uSdeQwq2BEa%9^MM(SuvP^WWwcgNty!)*Ip>4#6%s9$?;)A)(gUdaIa;Y{gL)`=J(OoDZ`Rv@Mo&GKV>g8iKwbr6*nZ1CvGK_>5EIbQMbxx>V?;26sM*8C}l{_qCfqp=L5Wwb^>AqC}~ahH<T)4q#8fS<;vw@O1mJI4_GZja&xz7ELm3m4md7=K*)y5i3;h;A?D<S=6mM)=PLwb2eB&+LoaLK(%$ypHZc|Od92<z26bDkIf4p(bC3ospIf>0RL-8@KMbCTYST&1b5Pc?{(gxs2$Q?tx_<zQ#q>AcojlPMn`$J)ei<?13=H~BLW#!_T!6=k)$rqjsoe9-&-MSNMYl!<c;DT=J(V*YW94$L{EVAG;;>S6{ISjzJ*He;NLDG#!&fJ#=9XsmF@6`Y)7d{AQ8&u=Gz#V$#ljyOv``W{zuVj7&@O}5%fK1-^bwyn#8+|Wcn1fx5}V2*v0>qO9W}RnMcXNg?0(F!F6XSDhCuS2OG=n_wk~SUmI)<*ndqyc=oq`I7?`ptRlbROfrF4=C{0odCGP$*h^F6_D0;x7=(A|L?0NV>c9nspJ>mGjr=m{)X+@iU0T~b;#5#^}S3W#`pGoAty;`GDaR{vlH_HbSeg8`qiTPrZAprr)w|HuEW#PxrNv&EW`+6S_g}|0sSEa*XYOw~<cMAVug7U6hB3}d_oG2&-h}^crr|{RZY&8L{uC8_{nuB8}?3NC0dXUaR=@|72q`v3BE{PUQg6CylzcytQZbFl5U^Q@&dXMVAri%hre8k~g&PmON^e+3Oq|82346<~b=&AYw#BLuzHt*PQCIDnEj(bhTr|r^%Z$Ed~>J&;?ZZLy+9)~7N$=zi$m17dXgfEZ{UyimGSV;ql5OVP-*kw8uIK@6VQDxi0h+uT(m>=bvZH7Wg^hx`I)sSvE5#T5f_w1|Br#mPP46;X`NnYVy1=YU!Z{k^IPqblaGxLsPJNMMmi@0Xmc^-)cYRxBfRDJAli(Jg7-2e%(Zy4aI)nr;V-7w?$5?zNodx!N3zqV<1M*rZbB~c3#WfFzYcqzgX6+D!k$RJ>=$>NfB43Lnf6?aXFdx8ALVEx)G!N}Kw-U_w9y-;~OwC_WM%<3^T)9Rk_-a$~tO7%b5(L++>s!CrlP#ksc&XdPwZNtRL(PxVE3|3KVHc}I|ZJ<GAkqqsJ=28(t{!bX^%gOV%FsKeA=C04@1jT;+`aw0;R1*2d;hAJxZyl%y$!OGEXDr$m1jsn*+t3_B?hB`R^~^hJT`q*%)>h$Rtwe@Ua;2ge5V9#m!T?aJg&ZybK&@VP8+u)#%F4})tkUa0s|4e_OU;tHmV<`W*myx<OuytmaZ#iq`RX$sZwRT!bHJ&ogrg=yv~tj5>OvWbK;egu9qG`+x0&ip#Y=q__hLk}+mhGqz;gU01(nq_oD5KEKpT|1!gbt~R*fmJC)=-oFw1e{Up{iE(?#5sG($nVup`)rnXucIR7Vrt`Y8MwS|2G};`*Ni1&uHLFxv8DSx>Knqa`fkK2@h{o~X}1wl6fZ+Q6!X?!1^vB3h0|2bA9_p*+p^J{XvzmV8*Fzr1D(KpY#@**jMMk|Fw<e%*0a6R&v*$=@d9xgsAiNVlvf<XdBymv^lwMy#qm)hKMASXVaPoH}16K6P7eMowWrdycM-=kZ_?C2|@edYl0_xR5r#bm5$Z9>ZG&N<|piz5aSpAQ5EQXlsTWNmR9wbBi6WWp1Q3TjLizG?HVN=Lb=i8^g-wB7LYAzWM~X)jYxSz!?y$M)#wxf}TDkeN9u=dM$K_%qV#d>~7JNglf*GP@Cm&HJ#@B%winQ9fEux+wldR@V<5|Yv`bxzd}}unl_G)yzk2J+QoZ|MA){j8|615=+)bBeMHafwwsqNCxINE`zUak!pC;+!56tU69ker5WhAz)u#7??72tKOGmKkBEG{%6XPpRq4x}{!Ow$4iFzvqROO>LiN$y1A1(~{>gX95kaOru3U;Jb5Q#?fxMs}&Ykf`b{e=5ZsirdVA5n9$FvqcbXbBepi2d%eM0^(?!wrUVwGWmQjr`Uk(gNAp;<7hoCDr>{-bJn8(ho=50@v8az?o<K8pX-TLjfWA)0U4L!7<`d7KP~b|2!&Y;!OzZ`e!yLT(l^YQC{}ET3$GJ=yeK#_IPH#jJ*?2oW&8y!MyI<{Q2XqPt)3uT<$!UNx+Dbrh|_3)gpn7-u9Pb-Zgdpd$Q2!ggm9o)Z&A^d3Ccjr3j^=XBb<{^BV6LZY|P^0I0QO!Wl!{Xyp~f+S@#QkR?8E{q4@^O9j()x%u+Yr&t~6#~4yh)0@P;hCT=i0#C)5X<Vm~ENV#v)L+t*rfdHK9%%zh>tbyHb320dIlO#y*H~&a2`!VbWW4Irs@y<{w<D=)QL_<PGbM=f=!#U>LZ+oi)W@ud!sQQ>!O~mDsR}BK+QU@DoE^tX0&4-Vv3#ONMbcu#Ul~fmaA2tzjmpe_1c;L8p+wzQV^6U;fxJ(Y?tkaFI(1n={niwcce+tPN0v-zQHW81%te@pPtrYXhBSS!TwF&94lOV3eG_;MVRY;6CY2v&wHE1!$P|~#C!Q*&xKdtUJ};x-CBU~v>}c{hE40*6%|FD+p&y1+iK}ifI?rolzFZyY`1f{lVcYT}E!Z_t_T$`-(NLUVY%0}hf|Vcz6tGC`eXu&!$^;rgQ{3}kh@67~ZcxP8B+A17+EUw3ZvrX@AEvWO931?ELaXy!2{8}L!BCD1WcZN2=<WlUL{q$*3WwilR6|EltM0|Vh6%2htOE1sm=Z-ibO{57=BSEoWT`_&_eqJ1B=;$KfVL;;6w-&y&;~v`V_w5dq>Z*sA!nHpFVr>77Sk`~w-&0FHg?hc_0iUJBarh($)h!SjQSEyw<??IwKp9+ZvL|VWOj@n=R-abtkFVVLPsSDv1Bk;q&Ggb!_V}gm$weKw$xp(C|Qq`Ar&Cvj~DfT1e}Ll)a3SsKpuCQP;j{{oFWi^#Ep&sC1l=1_#uY0$s~sgz$F6iaACoMOCG3|Z0SEBs_n=f%!pRuz-*f@fpEWoG6u+~{YKibss-9Km3NpWjMIe`6<V~#X7q07Fe>xM&+@B)FJ39vV{WPfnLFq>_n*;l#cpy~0QIuuB)sBEk1=GMp~68}`%r-3va)e@V~v8yI}9iF&BOCi(P4c>xkC^Z$ZU9;vvVK))1CkETh6$6r6>X_lr9jwVoC9X5bC(ssVU1RFUB#^2~=BNpXQb~(`WJkjG;-*=r<hMVXEO81PkV)S)@z=y7-QqwVmJA;dkvS1lO#ustiv=qAiN3V$O%sTXyM-a&GGIMDy%3_$P7t)hGMdsA>F`y&YBt&7dF$Dup}4x__kekam1g!CA!Nfl5db6l*BM{TrR$WO9d1A-4Kr((iVm*p7+G8d_XMBw{T#=M<46&O)eIGKu(+AlYd<XvG>oZ{a)mM4C9zWBikbV`+DD9;%{E4|F0NC?r76f<4yQ-tQTX6MQ7N_=uk3HbCB=idTqVV)MfCU+hGPDH0UDI~)Tb;Yv$uegNL1{p-ZL&n}_2RewC%M&HERtn3$JfR`R`W_b)>ccPO3kCkt71+Wbk^xdcib8fXMn6Xk%&P8`G-Hws6HVMYjJUt=wBn{FIr%yX_@Y=>jMKGuu;1(kb8U~m9@@y8djxz{~FNtch#eNcBEz>(zERbrQK0eeB>ojH{2!O`=`tyu(qoHSD(=|B%3-81-$*RaB#E+9swI!jh+{=BFVVW!toZGG4WSjn+YE4TW`zEiaHq;Ol_}~tedj!l2QGfTf-it+Cw_ToCQ`}eP|6?T_oqUQZNt!Ste(}B?JW#u$mkgs;9{NG!#ppjr=(YC9iQF9F;0uWc$+Abmyj2g(*Ihc|Ex=U<3(SSl$^ETeP)UaeuZD~}36E-a{Ea}(ii$8i@XN5j`xqD!i#wd+$hhH`p(Cs7Vh&Yl_-O+)v#npVhMp9sy59Fi6Rxy(y;=j1>_kYX58doal?El-Rr$9sQA}|p5Jjj8mqmVz@%wJ~%B$p`2aJk93svBUlg~j2ma@P_)FUt&U|X<G6y{-LM=R(F(}{56jUaE*5@CG@rkCTfC5b`BNhQwIb$ewWd+;&(i|X1oN+A!(k7r{Vtzu63Jx4_*BuE+jWeW?{SxUMBW6K&6CalxKZE%m=>Cp0tV>(2~*w#PGCslc9Yg19A*|8cDY<rnaK2Y}AL)<Lr;|XAGg>^@mHChZpN%%1&_=@99+Z*)E@~q)otMj7SL~IU*GrShb*CdGF*q;JYNsU9YXw$8Qnuu`h5P}=FZ;Onf0AqJ38-*8;1fyHOYV`E_N4cTr&|ETE0gufw<&1Tk;W+Uw&cxFH46wgS%rm#d7%Cn2A%w*@nv0uhHMRB&PPOse(R{G{@rItBNnGy_)F~jC^)C^;DeDcywSA9zM8DsIlY-AS9SWJ<Rzkd;uiL?fO_~f9rys&}ln8O2)`p_l|79j4A{R#n7oDf%S)Z)!>JsFH1H(4<JY-`JgItGZfNjijo288Ea*<wL@M0hyLE#B#N3gWzqMg82fyNuy;PJm0z9#IKt#MrC9)Xd$$dualGe9SLehl)E%?5=^&;P}fgu-i>Ffc2tuHT>@8U%=*0VziVgV{9a>fYcJ4>4#j1|2NVst^B!*U+K2<R8LIhf@Sn7jHJ|M9B2UX}(!^XH(&;Bz^K{sB;I}bpf}zk=r1sFI=|ak)m>rk_y*tVVvn$(YtwPi!l?bA(zrwXg^EUFia}e!79&Db4j-_FH`8RPHvyjoz5}?lzu6vHr(U`=^mTMI*@?r=U25R8g8CeV+4fHy6^!&-xnD>^MwQ|SZen&iieoHu_q5o*1Z)k;eR(~cD|rgS_yc(-d<!h8IR_dvgboEy_6#a)SyNJ!c3$ehzG#pRFJws!DSZ<iOxN?CdA66<RhLq0(j(6%}1N#vE<dnG`<Mi0s3@3o=iA2amrLs7+GRNxRfH??SVDG2*lRqd4)e-dGCq1swG`8N=~VLdsB^|dv6|X`-(=a3qr(BRG%-Pl-6?D&fTRRK9ZO98TA;4;S%2y;XOI6mfkcCV3;U52xz8DnUx?@&^W2sAdi*<76>9azX5LrC2LMbA@pcOkLQm@Fygd1g|c)m50RRxe!q2Wode}4!{V?AS9(4=kSRR0YHfYLrbM}+NjZP(!~ZwRWn^q5n|Yr`Vjpt7qdn7D5m&iG?@4fjf0L#Z5Fi5vDE1Jfgn(jaAZ9}&T(n=-Q}I#$y7le&uzF=0%OAJ2i=?hCM@@GJ1qAw5uer{SQ$%nDk1dey>04+l4A-Re6PPnb1KuZk#7!<S;fJrEGD}dTpIBi(i71GS*oQIJI3b1+$6Y}C$B^I^7lIpsEhn17*H8n8SQv|4=`$rZ6%H32=`gCxiZ}Vlv^+I}peovJ+p?aBV<Vf*kWRI*f3GMhHRr;9`l9<hF*Ewy*WUUJiffWR0Jl=p3>QkfqtrUnJM@BMKbu8!Kw(0JcZs5?O&6au-lsEfTMgY_*G*6JUxplmC^-14^kQLnz32MfUbq;KuNkU6wB&p5!8RI974r@B1)CkC2s!9ce@?Q*m79LVALqw#IASSTAn5pDxgW|$X(Nhxkd|nn36`F?Q3d8^<L4`V<t1(A_eEmXh6e%~y=sb!w%$EheAeN%E&yU$WbwTa+2uBgZAr;(Kv#R1KrlfyVxc#!QrYdyD#ZY_J2~R@3Sdkp%YT(DT+Ud5a-&?q=Qjy(DhHay8pyC-GqexztrKe=3gud*vZ;{V_8sEXP!BU!1iP{p5#0Ot68jVFcG#Jod#q@e@&+Nx9N{Wt1JgS#LZBoFwiko2=Fep}OFrP=V3HKAftJJQEXrAKp#YC(fcg`ID*Bf=_64UDB0^Mv@h`Z=X;>4N$u;)q6tLC@*7WEO+djGy;grL|pj=Ih*>`{85KwTk?u^FWA11NTHSV3(V?O|X^<)YoLTl6YLD?1;zHbKE2#}92Wpt^s>eB9p$`P`hd|DFO?|BAvC`w8XAdq?5dlGN)pNnzdLI`Z>6s!WEAJCf^zVh;wXkzdky?}PM-X2w?I_^MRVugLC+~?LFF$9rypgj4UW~V0e3PAwhbf3s=<m8J)sia^qC6=wC4k`NF5#|dU8U{RRa~?ITJjGNBuNxL4Fsa)eJ(R^^PEAlhTHYzyFeGfy!wWlC@Td1O!;fE;n-LK84Tani?bohKPiO$P0M9@V+f##VLpt_ySrTAKJpCp5<ZhkUH-Uv!*Z`O*W{j=0JC?Z%xBO**Lr^Ob-;k}h0=x9os%)$(dYNI?sHYTbUkA%=j$p^b0BUq5A;6#wEX#c>PY7o0Uw35LE1!A<H?TGM1GPxELsm!BhsKK5eR<fi#K>jUOtC;8C@e`Ng;oODD{|LexOPs|F0?w3sx&?(IuLYS70s{DBE<-J6C}0ZBr0RzHfN6_u)V&~WqaUX!p$V!d+btDT=ISYJYbK`eH)vsBtCQb%7Ov$o;xG{p{pPm^}I`f%99*G00K6mTT?fvZUMkZ&{4%LW`C+rBH42%VnHg~uKyo29UzzDpho1U*b!g~P3?FiQt20=!$|dr%tYiay=ht^BT&9Mk-?)%;VltJWNCqm&XY;!->NjdHHOvMm;w{fPHWnR4r|bawn-!?&#A2@k@r!LR2_Vn&R##f#fD=mH#FOVy(}9AIJ?XE+x=m8%DmaxfRPfNZ6GXSY)4BpWUyq*X?H=YUFA(`d#fiP9vx7IUHR8JhRmllF!^cgnnn2cNu*lZfWl6^As130!X};Fo7L>+jdaL8rfxLc6QY;+{CC+@<xNQB2T;IdgPT7ZDgxAKQdCTQ91sD#PlR_m&Xhsj62_ZrvwCS8t0QVD#oiygR{*zZ@M0XA^mWB-St~xpi<!0EI+eDv-WW`Ilw|G=qvPF}HkltQ+p1=_eV6FcMH4-W>QtbuE(Kr8e+R&W?ntYHEZ~JQxP$C6=QkDK_hJL9-@@5KuY8Q%llV(our&%@e69)Z(V3|Nu{_8h<lSCEKh1yrz5AEpko)B{VMY`7`z#f}I?QRx@tj6hFukC*aRXETV3*rD7ZzC{;09CJz>tUjQpCZJirjubTX?ZV2xQZw95vPm+T1|Cljy}&WIS7te<E&O-_&2Z{3uniiy^X`;$?$NZ=zRuDz2uaJhy8(F`#`se|OmTzPtS3lTA~}6qlQfWhmBk8X<dfs3Y>(w)xtUErTytEE&-^uhln(boXql>;fHUhC{ldlDskIogQXX*Y?@u3;{yt?EM5~sOo}esZtD?lg3GN#Mlwlkgo}yo}c(`<TpaJSRN_gdjMSk$mRxnp8vmDHO)z39+2;-B#84>fhNF$fHf&xX_L%0sG$Q>Nj{(lWmOT9(?F37!b*R(57z`7rf7k8&f;a;^Wzq_PMwx^GZ@k1%({id5%+@`2~E8pa}&VB&|gu*e4yR%&rw}NNB;?2B)3BH>-_cG1T*DiSZFDQX(#D`MZziK!Vk#iYcdCrL=pT$u#uKNft;#LNOk+<p~J6^O8q{YYS<92L`OXle9!)g>T<Tgc+c)bA2z|2gwPINw<3U#Td1(vYsoO$)funzbvf?3qtI0%X^WG(nWE)ExSk+PS7^1n+QwOgZ)Gh*>)vc8_zwIS7uPEyhK?Fmrm&(x;@FQT)!kTm69|gb9FjufJJMn}qMukc0sd^!q&toawOuBWdNDo{o9DkIX@L-i0l9{6xq#s(DkShzF6TW;LIelV+=7~BgtP=HuBOT4)x+(FO<S^o2E;&}c_L<zng#IBXQW+U^D2t}X$<#iteXc|(O`%7{BHI^6pqA({3j&@OT6u7!oJ-a3LbQ{_o?@Vmx*W3(zu1v{K#)=w*E+U1KHD!kc#G)ze_=Xj?DSBdtv)}Zk!@D*Jns=q?Q6GvckHp$H{c8AR7>Rl1;FL%^PC+M#91o!omz7!?M#bvVuFIN{4tQKu(5)mBP!Ucf`Ma_CKeGFI+KU?P8G|i$aZ4WH1WnfBI&!VuEu{g`97XSW$Wv=;C*8p|B60Yl;%mDpHIDsc)7N%1ip8Z=%y->Q)O~9l>)`lrD~>>n6sVZ=6$-{|uc)!OivHwPE`}5*cX7HnihReY}*XI0FG^V`-r9??l|HWklE4=9Iy&E2({r;FjKrW!>k9@G*m-)C(`{ye))EWMSspW`}OKQtL_s=ynCt)jh@FQ{KrT5t;DJ>>rKB+e)uLQYza<61kC9D___5aQx+#5`Lu!>#p$ZTIu|&&4;=bbznw9Uo7Hv(T|yjeFEZMSKyDY+Z1-~-3Bu&EsmxpXJXv@_DwV&JtHePH>u@f#F+StueHst*%{yOn1b2Wl=|agL#y8I{mwq5iz7>VbgoyC9FMkD)F_lJN<4LBo&XU4Rkq9zHJ^z}XPx62B}l;ErH_Yy?6Obhk;=~Uft+P3D0Jd#whxC~>Bl7&`2x{dDqrtnCx{1`!!wp^Mvu{(1Y^7H2B|P!%w(KbgU#iw@(XRwlfnRS3h~Jt+|AV_sJDcUtuc)B+%c({m?423I)T*_nZXimD$ntg_0!$w-JuIBxbhXi@DTY}!D)pZ@QZxsDwuQ0@aT-eo~PL!Fief$JeU}sb@RfY5hJu>G-5a?q^pTmXQ|qE!$+oO*u)mGF@lGGw2FP5k4thkBZpqC;+w+K3x?<%FKR88P)_cJ7YG3eeK${#B;{D{vXnYd;oKwP0NzI=9j9s4D|SvK%oW&@%$*&x$q<h3rS9PRj`UPFe=`dg=Qf}qDos!fqH~GKe^@f1#Dki7wUHDA;#K*orOAQNBAH0J?QZTYI2U(x<mQtJ@rY_!H}63ah5-<ITqB&vmjUR|UpC7X;`?dQR~u3LuaT>Z+uYcy|6a74TUS0WU0FnzJLzs4<_Y*^7KEZdaupjgI``Gq+&%-IwhkS2Ac;J0GU^Dv6xV0YeNrmTlH{<dqkCWI@gp%u<XS+<jyR^HN6x+(sn!sNN(;>u;wapKcBg9W-k7c-8Un$@&9QQbN7Nr_j*EA-2NMKXv*OhQ<67<9Ke|4v66z8BKZhhVI*^9w3(%AFnr2!~^;K}QP%yhvz4ZlRhhv#q+}xZI1!drn>4WB3l&Iel>~%dP0}RVx>XNB}{;m<NR6n5Pr^iMB+T5G^zxYK{qGz&4tQt&OC)_&b+}iRnaZZd#noW|82wKhcgG`h!Qx-9uFp*&;Jei}xB!keT8^*5t|8uj(Awxe8va{1FB|%y$BS?dDolWk)BOmQvI(Ph!d#5XU1M(b;8Z)|FT{qRGZ~6(ZR8UB!6XfgNzYWwz45u=@+-sj(e?v6o4<%@kpWV<q{!ayio|81q&QXXUy(J*TM8OfkEr{R-ARf<z6~y7FO_^f1Inpf10`XMSO~#Yb<-Rw*J7iV4Myy)M20Mp5gnOCv5+-815Sb7r!C!15A5g+NY9W}w&%UJM_`keOYC}}ZL<p~ZhHXs}(x-C|rIp$Jj2G{GqYPF0>>6q1P{?$PYfOUU?}6>ee3M4h)6iJ^Z-Qphhms3pC9)raLru53-T6^y&Tez^?19v<Nsnkp<eiyivr0$ZwN(F$k0a}dcgJuJh|K}&vaIDbh}DzbnvWH*$)6D>Z{!mqwnscCB80pBj+*|GCRX1hOUCHL(+~!xm9uUqCQs*Zi_f1Y!mh&%A9@yv(jh=sKagk9Yqj}^_iw=z#yD2O`aLbGP%vI5gTV4OCVrM674H@}*sRgYnP!PrbCN-_nB;SPk#60h$#pWh-Iktb;x$ukP4kLgi-J+r61<NyL{u`c0X>NIjYy2}jxEAGAfTZX>n!Z}J<6#2$D_6?<Gs9j!?aE1IHyDn628>pFB_6Cv$KevGAjWIa+_*8eF!?pO%o^rfhgCEkfuCQG^rm<NRz}KcV_i9EHTTZ%R@<2LY7i*-~($dqw{!aF~MbKdn*Fj26ZHy2l*yk<R=<q22`~9F6DO%&6{T^5})&~R5sXp)y_l>oCvHTI$cwikM0E^?N8zZmHIs?cYf%vbJ>y3J?8@$wj6p`25qm|y>r48pyJhaRxV?uJS!lFS(pmn?0BY7BnQoxnqzxoukiCNBEyd`lBOU5Y#37P?HW{3SJ3}3%LaB*k9h%Q(W$A9!-b8tP@4D%w@f2p;AA9Wi!eQ!=GQ@=xS$)8vTPHH*CtXYV{B8;)<;xq<W@m!plNSWz<?=*=W##IN_z(a@v%y>EE5qp1HSd%iGoi_hIX6{RbvA}y3`zPGEhhbhZoy(!4yIW3BE}P+3jtb78_B3Sd8*RXST5ii28>T(PD2ISMYMw<Jo!`l^E;lboWO2P(%QHGKjen$D(C1@E#O#vH;7+DSQvatx@s&u2CF+gl253S(k~D&C)blVTq^gO<y%vI*z$?wdi4A{&OOxe__oLuuxK4Kpdk>mDsQSk05naXjqxA<^TYBb~r(*1{?&ICmOduZy(4-ZsR(2`)`xqW9pexvyd|jmYceO0#)Q<^PE3h(p%`9p!t*)JG8kf9Zre|YV>?tvaHWC;*t_~&4Y{erH=E^o5UaJSg>(%Uh|Ol4VweCQnxhu-{KS3Hj%*HqZpqp(1w|E(SEU9WU1i5qy?}R_(ANwfDfS~^z}o~XrzbZT;9VB>2_oHBeO)4Y8GwX%NPZl=9HVNfz7+39A26dsIwz>L?xWSbDpf>#jA6c6SCp!2TheEJ$^}*N+K{+Z<Uq=NiNepVBlNrbWEA{QXOVQ&4Ylf(nm-w<^o4&a?`mXD6=uqYiATxzP-YzUW;@5T~@MaKzvXD25^fd;MC?=P}r&AzeNn`eVYawc5KzW3!5@GC1s=u=bpeY!+OML0&@U*0E+-WZSt~v<mT+{m)VJ}o!k6<-92x9cGd|~**Ty7X>z-l{@&B?<m=pf?ki8Y{+c?nDn9Na=708@eCp&a@zb&8?t}#GIrG$0J4rLq=7}0<o{#O<(}7r6hXRGHtCIr)1x;nB%&3B>1DDLJ`i1hqlmf4s+ztg}EsX-OWE;)$u}lXbB1}lYrI}zrJ_JlK%)`MrRHkuq!53*37?FUBXv5_Fwrlgd#;5GwJx)jB$mnnP?Bwii_5b(&)*&aab7g<c_;TMm=d&wr_P=EJ*Xz2iuCi;sI=M{b)YN{8%gw*s*@=r2b5!I87V5z2K%J;csT5H{s-f}5YDk5$b~RR@suF5pvq1o5n^0oVIuL<C8c&Dh&{P9OA$5>IE?VngfEXbeQ5g}4Mv;stCPMl7uFdSvEkYFnVK=5bY<#b7Nkxas?VLNmMub(Ce2UM#d;5CPfWc$nGV4<zaW$B4fN?mEqZ|+A!Y!ey<jp%MCxH@=RaG?$$xW<g{^D<zWt(h+nCW^z6}QVj!cplpw&Lg4Rim*e7=~R~Xq3oJdJ13vblK^dNm^7)6e(OD&O@a)166Vx9HyUqc!4U77O28*gB9qyLI()g=i|Am&t+9u!{@3z3>CCO4hfx-&t8?)s1hL-o)k)iU?JWCOr|qxB@RWQx>z~_gL|m5)K-op1%-5CK?DOil4e1LltN6>0|Jpu2t*QM1|foojEDpxB7p=Vk|ar?1I2~pZDI=&=A<W{3~<OM(#$gfu=Jb-vIny;FfxEA59&8U#WIv_FyV-c<*-R)FrjNe5uUb6A-+n0tx^Wpk^PumT8M&(2SVqJvzs8$9tEDS0%j=Qb+zWh{%D-V>5}xUxcWW`BAPJ8`)FyZk3rUR9KcQ?;vbHT`f#1m%6J7xoZovBo)rIia4QXQm1vLyFe&~dn%IKe1{q$9G&QerT{cbY=e?V7)vyvN234Y5-U>N1u_otbW}Qc!xZU~aKZh#kgeN<oIj@YOA?QivV2<1O`NXH!{)cndn*&`Aa6?o)_T!Q;q!<D#P<FP~S<3~s+Md%`Qw3;1EpIo7K{8~9#&Im*k=*Lu0=7MYI-M2Ca`rwJj;;hiX?TwXgoG7W=|n>}Lq{IDZFJqQO5bG@7mHR3UAlJUE`%b;mUWO&ot)GMNTwO1J?)_JVE7CIcr5qglEQHLBmbJqc^J@sV~x<A1S$`ImrQReg5O0cql^p%Tc?V1n~13`HE9wI16{G^0JE5y>yaVRhyg2U$c9KzJCF#asZwSq;$gEXBqC>m__ddC5Xt4HwAe@W&D*i!i*sOSxu1iD=;xcZHM_Iabn6=fAeP@*(i-Z^(>KH$gapDDQ9uJHj*=)d3d6uiXRniV`fgviP;;CLw}`J&Y$*7Owbzlnth#o}yj5-rBY4lelZ-VLTfOXwfxr_P6{sR#A-I|~nmEMRkcI7P!&+EF0r}fnW!EPwZ%2y4W)RP`q#wAm6~td%X`;rTL*1BA<tf8<Vc(zP5)VB-@a(oV`ePd?(rxh<<3w{*k!|V?8i>K#kYyu4%ikTg8H6qyC&rDGJLJ_|A(rygY6NVJIE4bzfg6><&{eWD4+Z&@9^bUcZ)kow<%Mh*kl*FbOe$do>u%fA&iCz~Ajj#vInPj1s4I{L7}moP<aD?R<>e6F=2LRd19{_#CZ7Lo6bv<Lnu8^k(=?j!QgZeB_*7Gakk*{kjD+LW?f<RFAdiqDOWPawJI7s79=e1;x);zvJW&C(Ii<gE@l6}Uk9HN{C=zFfc@#%fvSoO+AZmN9TNgGrDE4`N#nP>h_8e@wko6*M(-N|3IcjTZ=drF9Me%rChR>Q$wUWSAD7)}@JwNQ)6k286TM^#P!$fWQ&;6CQm$Tn}t$=+i^!yy=B?5pCQz}4uW+v$&G%VjhP^2?)K*s($1ai4~hnNbgt#9gtSSMG!a8Pyio}zTvbtUoL1uH!wHwG+Q_JmslJ6{ms&q@(MJDAl-&+Nm_mmS^820*)~z-M_F;FFUz9*6jQsACgvZ5^$NH?3YDTBa`w^Y;Xla~e18ik&o-mc^ZIcm!m*G=UrekmU_B{3dpVD^wo_sHdB=4Vo!9*UZjLk$hPtYI~kh-xZv4yUxv>cT=^n9{>7;Z6}i#3E~U-=p>CN#u&niWb+Qr%C4P-!_UAo4jR8$nS8LuNtDGpfu^V=-g{`S6QJ>7=OXj!yMKu>4cZ0XV9M~~o5lllC?ir5n!g!H#&R9zDnl(RY!hHE;r|WhDI<BZKE#rMkdnH8N5F2+S!xqx9`OhLb4ODfc}&5>UnlHj09Q0Ou2#8?N*!_+26g54tSsV{T54c)W3A8q02OJ@Mw$Og{WKPp&;ly^sbf#e)K-VKY#v=%L<MndJo6vmD@xS6y%?e(u(0(5jSYvUY|i_Gqge%P`Xiexf?svfU!;fXFSN1#BCP(!p;Wa#qCh&ofJg>Fz*?(sV5~;D%<VFW%s-<HEAqG68$MZO<o7rIRc}yiEm4sR`a`vC%Z=4J1COCJ;?Lk4-s`eYXh=IB<4qVeIbHs*LisuHb0N25bz-UumDGn15Hg`XM8IN;jwX@>348rOzP6Ps9t}XwB%vn9v9MgY0{g6WqlB9~Him>|AP;nM=7i=1BF3p@6E`d#dTY&=4We)2i^NA04Bs;UE(k90T+(Q`NKRPbe&(YTQe7G|g}{`tf$Xb|2EPe%)POKS<`L3mOIz%2iXJ2#<GS3<m)O}GkMeW=j!f8U?Cg|A&e>L=CT>)h4;P=?xUfTkST&J^c6h9K&mZY<xM9}2s|b48LC*}pt;3|kDCR?3(mI0Oo;$GX@r`p|n?RMJr?)~N^>O&l7v)vW?>y|qjq(N2MVmnybBqLF66v9m`;UVcfUTxt%Y=djQQ@tJrq4axb6f`>K;b;T++Z;no1DoenhBQ<*65=Jnd=Z-fABRKs50Vk$zR#kj{`hW)mMsVJg<77VW@L=!o&7xaL7+4>{=!(aO3&6B83!`(k@UD4I73{F`L&7<?MDY*xi}Yz6}ctZ=c5;ig2P+H~D7dg60%_2Er){%RCL__-qIp4;p6@2_gmZbMK9cf(R=G6>_k|EkuNcjDZ7R0dDT@(_rxUuI$1$cAP`ObW$+-mU`=0O{(b0E}Jslg(XqIV#Rg6t>fft%L_JSD8}0HK&_;|A)~O9uY=Cn@6PhzncLj|b~HKq39_641Y5MIOyoPr5JtY4<f$d$g>xV8<OZ0+F()dq5O)#8GhRamgSqiDty2E7K>~&hp98AdrARQK%x=;K10^XoKtFE6_k&IfwgooDmmZvXD6?92cXw~LG~-8ieQV<>ybkj$c%=er1+fF60~;C}-6WO+ib70OJkC6;Om4QLrfyYbOFTPN%S1H1<1y>Ei>-Ef#(F<XL%dW}uG~_#vo=20*&;5UqUQ3g)^Au?y^--cYfMOh-_(XFJVVMf1#1>^=_$ARS{}7^modpzUhR;*WHz&AR=vf-=80QX^pe!3FG=5(FgZEF#=P2n*70|*r(IC0vhC(`uYtlf0Fn}Ls8CoSr~;CrCs{NiRA(XmK2Iu;1TpeJOh`PbQkmfJd^mV%!Q$cZSRx79;fXGef{_ZyMih*gLmBa~SU`%SB8nx#@Ngvfz!S%bFn$3*0+5Y|BSp~%#bco$T#%3~d|(_fMA3$0VFN@Y0%c<%Jx>H289pv!lYj+eLGeHm92z(z!RAQf06`iW&j|n*6p02C4JJ}WVxmE+Oh_~^u|N_gDiW1c!GOVmE*uD;@W6!=NP-0mDY76TMGuby4oJ1IGI2x55T6~P+6uG`-BRw!$)E5Hx@2#tO`=rM2?$eW1`8a0odKtl!w3codO?|bh&agKO&3@YS#a`T!lY#3NeN?7VG%`@2A3csN*JIDP6Z4R29T%%$n#WP6eJ1<0|pEZ560r)K$^{CVNp?$CO{p@6hw}P02~#b1O&kFq)h{x2xMahL8Rf)z{4Z@@aTX>Mov-!QJ@-SFc(4|Cl5*pQyYmPGw2-9B9o?rQYKT*CVn{&6-j_`!O%0AOh%!EnOw^Q#>H92au1jc1a)*IW)$>jG#m`dfT_q(0zi21^gtVs62?3yASq2i8;4B<=cG6)XnaH&6$3y-?leFgPelR|3do6tjfsT~15txJ^vFR<8j*>{F(o7$G*$r|P*RdgNJtXN255suMA4DRaX~1`P>&TBbV&~uRz_AXl*K9I=do1$Y)aL7j2-l_@mMq@3k45yPBfef1BWDIL6oVADy6h}J}4GwE`(U9q$f-1APmt976%e=G(ZF)eVkCzVyw~f0V<VbkOSt?3Q^j{(__Y#=ph@59xP4-MIa0r^xjaoeX#NnJt_0#S#^5wXavF_OBow|4zg!p+v$66cG$;#&hTUqS>S-VT{7Hbi7p=*(nor3Q57r|ppGaS>A<*fu%Q53(r}a${wc@ONxDhOT!=1Qpzt^9TuB*^^Ed#)u>pc49R@xomMBA$By5xu-k{$RN>62?=`N|0PV%NI$Ei4*)AT(2WA>NJlhhz{*lx8?CVL&?h@QJVU@8X4_(Nf`glTcOpoOFY$dkyKOr|iV0As1}v1o_lP!<e_C6mcep67BQOX+#?76%0hD-kl8!?*~fPE4FrJgM?jB!E<ictD(!G{GHH5K$rrBUyweB!h>@Niqe_lSVF)29sh8W-^(LN-}Xg9zae)k3Jlpj*dzl9nmou5D<_{q=7?|6{3k!DsfPOfjW{yfk4vpAwuz3BxI>*5CL^S9Vb{CEUXd*oFE{f00T^-1`8m{*=S(UCs4qVpm<z}u;64+a3Dajdhk4{Qsv+^l*}6lL^2=<C_@Ou=OBXw1SFINj)?^FHWeZ=na3V9E)ZPO5(Je82uy&Y%qfp0fe!^38Ayb91fDQqYg3s&N~CHurJLO3ot`1Hz3$FHgf@F(?V@EJ0mMYLuRUT{PeYT@&u=&@>liOHozbF@c(%tN;_N@BWkke;35tjkg}{sL5&~jElgV`Exbe(2Gz&SOSieS`RY=AnRPoc00qwVjulTT0VzDD6aK9UR5fO%a3~1V~3^Xq9i}srUQPJAiuuiMQI|7NALCt4G-y<T@Dulwsgz=`IVY`8Nmeq(65sI6%#zl#>(t}`t0mOs1E=5zz%k%Yh@faHyPwknN`9ePCOl;=bM18X=Zk;i9?em9yW;f-l<+WN{u4ZMmneEw)S*vgro68ROjoH7ordsvdPjMHY*LG*9$1Uq?v^LE=Ox-+0+`}tdevfup#hcIL;k6k)7321Gty-@z`}cgGf6ukURogqv+kGS2Ywy=rR(8FnSLIYg)U|%=`{(=Fx%QHmk5QlY&UL?PRjqIGbt|7U>y?P8tC{Mq?P%v?-Qr~?v!SMrfMhE+A6wSx3!jIj2Pqq(Y9`|*?mh3?*ZWrPU)dho;^8uvT@B((W;4{Q+ASB^wv81J`TA9zKhs28#m&0f+}EM**=}axeK*hWP?44ME`Q2sg{{h3W@l*=SkLNMf2epp<U_>l<1^N=^y*i=g<Q>QcRaJi?6b<-c5>kz5p9=CPv6I-@82&EEiqGX%=%TWR6MOhJ>H?A*_rYt-gK*v`>V&Bw{29dWkzJovu;a0)_i3i9?g1HJ5$Tj^89q0i(jt3A=V+pSK}#O(@xE-(AJif?`N%k*Y)Y_nR(^4>}K1|#J+E1-Qgt;%fW;K`hElZ12BUW?smS~;(T)9BA;IOdRkZe-m)7Nvomv1w=*x~XQtYfxu$4e+_YA1)=lO#!ym+IR>^JL`dnNtJ0@!@b2IY2P!WGt-Kn|CnS0gStb<gGU+*uct?FN%)z);|I*~6?)83le_(QbTn;vHtr}FR8S{Dnl<Gt@|@4BgXtIRUwGECh~W?S1;)9y55H08vIwuOzjuk1d{mnBvG75C|ueT@;78+Y?+E%(sUF7deb%v!gzO`lt=5LPAb6T6DD^okqo<F=;S9S^b2_O(aW^efx4+{)WwAu^Qdi)~hYx`z5L)N9nc=aq8(@>~4WC%^A#x@c?IS*YEM&3NxkwBpLVN==t;xX5U2%RkK3yREA!ryU;?D_J*}xxZb;&+NL@)2h=o#UFl+t=X9Oj`u7z>$JC<oM_qBS8JKYcg1ytwCb?)RFAofv#k0W@yu45$9C72_d`}q-J2SoogR1IDeKkMwp6QcF|B!Dt+J~hVmmbcaZwA>%~j=2YM05yTG@Nc+TyEv^D7sV+9wc5STC#%MG>(nJLJ8t(?ibE!>e9Ae4}Eiz3q_s+Io9=?M+SPy*s>?u6ALv=H+g()|avGw^w&}U%7kh*r!^&)wPSZ{}(#HtY6wt;-saz)_BJm8J)4QksG#wnxWBLOR;tfX_kFAyISO{>YXO<p_*|SAN6?WG(OEt!@AT)KD6dF<X1B%wNt#iW?lQZY<uOxY}C5FW$oXw=H*>!ZY82^E?(K{51B8ucr!8W7;n+E&sT^2K21)v>dm_|>!EFLA{u}Dux~pJ(quejW>v*RKDBe=|0=cAx)&{zyZF%BnpKt24zpIP)1JrHs;I}Sh1?!rVQt@Y_wwGzipp0l+_TI2mCsP(*)c0t9(nhP$NZLBHX>jD(_dMeQTggr)t<+!X~xWn*WS5kYR5Ihw#HvqwYr&)&1_GPyWi3>Ew;;TKI_EB%!X%%_3gA9TIbba-Y{7qW7(SC)Kbsdb(hJ##XsAwz3DBFwVmD8FMA*6X>R^|)w{Pk%e^hzTFX;ApDCxArZT=%tRJs;t<z5NXX&i1e0h3&F4fFfd?Me|(z332wr#>%iq^HM+Sk3-X1#Cwt-t-mG|OvVcJ-mvsVVc~w)SsR&-^`>*6H3C>+agLPxF@e#Og)PTkgcd<=U$ot95Ix9lo~~aqrr+)l~HqvCq6!ZJcP9eOp(%d1KR7ZA|Sly~};&aeejJjxm!J(abC}%W99!B$YSyEH7)V7Sr<VOqp*-)lOY2zRWk5p=L4iVQ-iAYjqC`H8qdT_zIQ#dS%^>yosE@B^s|~s+l(DUMt_;;WaCpscPR6TGqAAw9`H{tJPh*zFS7jT;|kbM(xb}*{`wAem-6ytM={MmuqXe$J=CGt?N|e%{12HyRO}{?YUXjiGNky?%qldn@v?~tIw<|3-4N&*S@st%9OX?^5N>An!EQrG_^#=w&QcE*4@_<b&a`_k@31~e=o#3b8Z)R^KXpLHREq*rrmDWR^L`JPx-fV)!OEJ+3vc^@RW~jkCuyirFf<JO3nV&&USyQT*u5euI;IH)*ks13$Kjz_|$rT)@rxpJiF>mTP?g6^X1*1QNQ0xJk0&>Vrd%c=HlU%3oqZ*``aG(X|3Kjj}Osqua1>Zwbf<D)x2!nW3Ahznss&CCe{;okN@7pt$dxDc>UdDJ^ksK;vuqfwf=IIJJEKPc^6d=Ij?pX%Wi3R#mltDr@da8xo5Whr*d62&kFY%?|0Qh?bAeSv*U9ccY6;p+rId`#7w^7W;a@Pv#wQJF5j@~+lIV|Tra(&?e`kB3(uCZHMua`RNsbcymxoZc!=D2xxDXdCrfALn-(VHw8y)xeo+ERh>7kZONvNj2ZU}RCh5^+Fu1Vc@gP|!Bt#(;5-1y)t+NV*lfhV+2PTsok7Ny9N+1cylG30C5eK0TP#YHxk3;=(3l+f7&5}9J6B~4l(54>qd)>caEDx0lC$eldG)RvcpuzGyT>0ohL?m(^5fKNGC`7??VFbj9urLsZ1tbHL3UH!GqvIn)bBQtv0SOQU7L3KAph5}`K?FhixL8zFoTLhuOa)9PN)=LsGKm}wiUnkti3cMARe&4{h6;w1G$1^H97L%BjEjqg2gQH|Sa%WSB%M?_6VWlCNEDh!f<gimPs*S$pbXC9K$vg}Jr@it=fsxL&^DdiKAO}fCXpthNO+zJ1DTMJFd-qrkQsEbkO$I)!8n5?956U1DZ{CptL^N~clJ{#8VEy*Q<311aDWG;=VBPi&~w%IN__o7fFjK%>O(0d3z`X_4hL_M;etgc==bB9praG^UH+sF7>P|uf-*P&Tu?fqZfN6>9_3WA2we`L<fn4;!GK!*V0p;Q5NYZZj3$88LPA2+E?sktMnkCwIoW9(jm9t)2~I*Aa?+cdL>Z7q51a!`kTl%Knc+7PoL|%eND&4M8i>P^T{a}w-7YkOTW4*GjeCFP*F0_B=UV{-Aku`yQ+S9pGk)b8cvA8$mI+ioh>cQ_gSbzc(kK*!7ENCVupN>hizK61moMQ_9y3d~I13y+Oh6$Cgj6cY;)8+5q5@;tRESbVsz?_?9Lf#PE+SkaBnt~nR1sO+$65Nt0+<CBuv`|1u)xz(QXvAya;Xv$8vp>3mtb5};AjwyWHe~d5E03+SR6DEM&{CSfuV7U-~uC~fs@h5C>co|6(kx`1d#|P9divIsX>Y$2Z`b#@;KlyqH)0DfHN{OG7>ouB?Ti64`MdAj6fqLB#_2Mg9Z|k1yI64!m)uv<9RSjI4(*^(nU!L3CRWyN(5qIQBqMsk|L0j1VWNPHgEuN@o30kEE|dg#Bx$nqH%dLIFcsPXe<Y4q7n;>ii&7}3?{>q@?w{aM&mrGBc)9uNg0?703J)y1fW0@z-B^0<&M#0I0H;bSSS(%5Hznw8k^`Mg2EE9sl*8m2+uDU3I+v(!UGo%L=k1=B8_aE=W!lOh)Cp2NIaDW4zN&?MMA2$;MmAOk)~2Q4N!CqT;;p>%Jvv)c<toXHpIB-s%O76nYB_?tFrl0_X2~twyN0b&gvH!c}F|nb`9+p5D^qe7MzphG2x_!?%~1}4;O_#fW_sbB6377P$pPl0Ei}l0BtN(u7N^UEDRFG3C9MnW(GVE(>MbP2o!DJT;q4u)}sO*P;dZ&0R;&P&N5AzL=+fEP@H5qgZDIkh8jtO?Hm#l6U&!=Ru2*{Rc)@J5b?nw0Yahy1qKln3`m&HqQGTRvIQ(vDi;qA%WXg^PPF$H_i`JP{p{S<hb%W<mlvxOxs5juLVGtd=PKf}6#DV*KMcXG+ih#v^7t-M7jdmKRd=_dCYP;lUvB4`_2E}F%kU}piD}%1_qOYA9ww`*GU~7LR%jv2Y}aXZyY;4RQ%z;uKBwAozgz9{=j5t9<gClz-t~o7yOn0imx@@2hIt{kY20_Twr?Mr7V06dDz@4im9La7&#->I$;j1wts9X0(=!jR5fhKkt3uX4o3Z=5hN<_|K4eC`z1n2PX6&nEKC*4+-kHnrd-^In#=FXWNN(3L@4Q?0%H`s7cV5;HGoP4@b@^Il{?-PnG^kWl?AF={KtKQhL!%HF8V?2|0)aSBldSk2^x{eo$j$?__$U?-!)gkIV8$pz6fj_hWM)Qy1^_Ex-{0q7B1hA>x3?!bDK**VepF8CRamL;q*d6m@Z#Pt6}?e8ZP8=OVUYoqk4_<8q7t#&W}Z9;3k+*Id;bhg)HM;G-)KXJWy+U$>oZA!I1%)fW@J<S2b}4eV-${cc``AB9|`b%h>B=g$U~6xeV*oqVrny&U^OS{=Y;#{V$sHRMH?q1EM8g?Yp4c`6H=5@YbZ-h92X1VI)7}+-N&Z7STHp!<jxO8Aq$p7VIeHhU`b+@kJh)OB15om*x1K|`otC$i+tX{eU-@!=R2^rZ2g0lH0Dtox((Wlno)kWpH7*}Al%XRH=&;p!_xlTSZD+aIOA9IAK{{>l}!no3fx-FP`|kJ&nmIE7%(3`1xpzqD$5Llx>hO<18vWm+T7J0TCp#c>CI7XstutYU`~h^B-e<$6EX&yS*(-10ciYNAp*LW2!k1&xOuVG9#o90^s>P31^7f;m!Uv>U#C(Y;?I>P#1MZ6rW`f)ruoS28NZJ`8J8lNd~|nhWoObrI(HBJ^{iNpO%s&ulD4R3CQMYrSEYdoHsTSZ;7f~te5mjb!c+L|+~4w8&|z(yCLRdb-&H1+W2ePdY2~G;$515C{mh6Vtq##ovz!)Jm^s&&{lFjLd0koK-Ui~Kq$p~l?2e|u8}lJo5H~J^)WWyJbDAts^eKV;jFBtRqMYtPUO^Dig=7f2!r2|~HTbb!;PyLH)~i%)YzEZtg@>i0^%xtKpLvLu+3C7sNE-MV0`6=u67#}%QJz43522M=7&9U;n!d;jiMYvkdD(k*aO~JEL%hGIYX+Q7H&CwfRG$2*J!{EpO9fi;#(O>f3YPk3=oONLC9cyT;G1zu>BZNH2(dm%41D~SIzb%^s%woM2YZOnCDVfmw1BJvJ8q+~6S=#x@Ab=(i{fY#*m)d(=ZYn{reAlcq&)&(_BDJ+0(i*Rr%uobQz$9K8XW>He1(WdhHI1P10WvyV+q=Fa2i*wC{AH=w#ue}$#i0X+8T;w%u6J;xw0Xk;*{#%);)l*HyYC7F$yW3$eaTE`y8(bq7$gCBx+PXGaT<M+OImO#{44#jMA3y++qVtAvt4{fH~(Jpr4|=B|&Ecs|r>3h$KqdmRZ&)@m4cOL#fVeEO5DLZNUON5dmc3_Mgab^wi+;hNi&agN6$up}P~>46ta#RNh>l(r|ZQiRYaKOuSVWjaE5wWobFwzP|D%dL*Sk&MEXCDE_;~a0;a#0R?n1wF}w4cgY6K5><%8{B(oe_eh%NA6w5oy~XiKo&(qplM!JZ9V$O|E`{qA4|-|SB2@9C4&(~QpJiqQD`9>R>f?Knj4BZ#Z$72F7ndajl^p~&{}L|YQPim`oVIVQjJKw^3IF!KEVmxv$ErVJsu@CN@<ruYJECWj$<u&jr&V=HA}cT3gmL(H%Ywpo5&}Wpk$K}F<v}oH2@X~}%nZb1wgXtV))zkdTY!-s{1HwvY-C@s;N@mP6La?h>zuffWB?*#r~s-=(AiI~oCCTi%0S4x-{!uZvo%fNH%8#%l88mM+WVTD;i$3K9kQPB6`?RbO|%9gK{uUogbJTdN?+n|)eN~pwffCthQCbHMSXla%{Z{!jkt9k@UT*&%TtI?tP&D^I9{2}Ge!$OacfLAxk?yh-?QQobfb5g=PoG@$Q++$>Mm#Rc7{dg05YWS7!g5#k&;+1yO_!<qE;Fq7DS--gS$V)LyTDm$>28;c*#UXjLz2uY7}#msrwg7Y&t4O?{Q-C#XAJ<U-8dd&E{0RB*mzVvwP}x)%jdvF7nY}o9Azfh|l9cwR+1jiO%96SY8bx%``dIcUB7;kBrg}20Y7VU%Z>W<FL@tnE~N)>Hst<>bCh7uGZ*mtabL9M3uBce*$2`{h$Wy8f|kf)~M6frdoA<>qGV(cYsL)brW6#G22Z!bX@Z0q_%NXH@{+1A;s*9m{pLVg%ocOS=px0alQ#fRWsxETg(9(45+&K@X9c&Z)Cf1ssn(zv_~gMRcS>))v)ZfyjSjsz~}p`+Yr(;AVK8a-Db-d10uR(Vh1LWeFH5suxmR8v;@$5@4V*jU}G2EH9$@E@6@tR#Ft6<HHQYu+A@2(4?e!r*P>#DIl=JHxe+@}U-)@aK%OMj)Z|#eR4M}sBN-ve<TJvNXnOGqiANIf7#)b4mz@Ye>J*F=p7Rb9V8jGQ;iNF%2;YW?xUw6SGgm0+G>TtV#1^$)*&kp#*O(Rs8~`Y(e5E}F893{G_2n0b{aW(21hCpIH&;bRzN+C-c27*~`O|Npv7g8wrhi(%g<Jq_jU!>08|nphQ`LUTu9eJx*xk}5_wJOvRLGwSt`hyWF7htHi*Az#%t(wk{uWVsT9}x*5{2J?`5{AtIfcxq`_oBwk*5d5tJ?(Z4CzL%V6TA|Zni1Z4<7lzfiSz~Z(~A@-eTr{Blhoe#j{vET{IL%uAaI?65K3#hwEiAoR$#UK{4IDUPq$M|IB``W{sJR0DXS_x4Z_$@Zr%-BS?cglhM{%T_=KxlBcf;6Qu0|v^(=(y}Ug{lfvIz)Mw@iOBjx*7*n)d=`LvY_;sdGXP&+DX2RYy=VId7!}3z5!P^m$i`$XklTr_s_wr+_Vf}m4jaBbx2j+V#j3OI=4<%fp136M4@=L`g!y8bE-g6YiT?Uw2N?PjQnp_WDi}Dqs=-J?43q~EouK<v{m`9U%xv1uupvG31$9^2E&Cc;D@quEz5h>oFkq2P17}B0%IT0^XCkq=JAg6ALbvTP@l7j^Xt0rFP6Opf=<FA*xL&Q{KmitYK59JcWMRq1lG8f=`Rt<^zBh0+94Nk2bBW?tP3iH|y!3C3`!`q?y9@C!+wiES5{^Qor-c!S9xx5G#|FW<FjoCPQBv-|dRH4IZ^Szy12PPnoM4C{_Vj|YtfG}1DFt!QRci7sJim%m7&&7v*JV|>lwS)?Usy9wFhirheWit=FnWqd(5-EI3B$-jUl_zCqg%K-toySTa66BibB9|l*>K(|K99Isa+5t&`SnMTeBni#|9*3X?4+akU5Az2U*k8+TcD6r}a$$v&&+Ybwlt3XFksJt7ltPITGnk+V=c^L~bx86VkOCo(s?S7SfYC^A;mecU#+iWxA_6u?yX(soiT#4hCeT$w6Z3kSXQO;DHQlJ(vK!TAoGD1iuuc6Q02kS6O73~$F>8;0AkDC-fWdivkB+vMqz1DD84h+pH!<MR@X$oQja_OJsZtF~OeBzPP0a!?QPCg|d9r_)R1V}CvkB#C;Vdj7AlkI`6ObxAKNiXQV3g)I%iAAwtBH57qw!X0Px$cH2TAkg4H7lx0<?I&<E35i0Vt0mWRdG&R=gjunuLBJw?LU0lx1@;^b&5#nEKVexhs%@pi91re#l^pq5`>hjwwj>r4KP0LeT}2ac#w>EDt72u>+S|4K4GV!H$<6DC6>?4#BU4z2}ujn^z*w{K_9}2u-Lm_nN~u5E!>(=fEF0G-{SOFr;OIrD8x?Z<%ViGs9K`KQw+Gb&p31L9ex(rryxYUTC!=e@Xfp>t-SKhsrVp-(4Xzhn`_fL5cJrSbNtR%kpqP>{N$^JCW^YxCJ?$(dOTYw4)!kG-jE(I_PABpTCX>{;mVPX9ScD-K?Vk9J8AzJOlFOmn((o&EWXVa&s^oU4t)vC~3#5HX#B2*hbkXh*?#_#AmLZ+Ee8*{b7aRHms$Ed(0k@M(qsfFY+UTkW<M|VIc~7gLO?Y|L6p0*^$U{&hvOu&BNtnz+xDyj~;^z9oKDsp->Kh1VFtOGVYCBkDYJLEw1c)w%D|1G6(T21wbj}@a@XTv$R}mWzFyB{5%_k0JQ}EYR_~C&?=+H7p;js4hsF^TQv`v{F`rM5v_h&qji7c(&65Tg^9x;;%Zq&=L9P1QWYvc!3@Ma$)aH4iJVR=P@*#tZL+&hdEQ;XeE0NxKGSnov`yUvY|9&ULcM^~W>}QP2;f?<u0z1_NOC@lbFt?_AZULYU0xNpvQXsJp1rII1ZSgCf*!EJB~4a5h2>*oZ_ToouRSaeeE=wT2;J{7BZJXl3Hz?A%V#jWWk0ra^APQmwDudyoUYghX86H>N*1rXjNR>1)pM1Hk)dP;q|Upl&;r5Jk1Iw8*`fAeVX;_rwkA20OHF;dk|C6JN~0i9;Mw88+r-5;9@EF4#>g_t8W;0JiZDcUrcQSZA}A*bGdBEu_vT;&q)|y;2AT_)M=})<Ln!l<m2<$eT9S;YRIu77Jkg!Yq5ujrT;*dEMvK`$BSI}j*uo6Ulc!w*7Ss%@Bo2S<Zz?9|vAR(K!rFdo;!}8f{@qngw$fHTQWS03Eh)^TRf`kiQ*S;}Xu-rd*{>ngmWt=$a|){&RvS98Tf0V4?uU^;t_R9p&}kENGh!hXnF52-LW{VL5w+F-=%YoKnB2r?9(>OwVeDg`8Di)XbcI`GcV=%pliW!jf)*Ddt_~GTSqUm5Mx%<`ix-RUD{qW+cxNg=)1lTu5?<e|xh}Ng2m`-KA?65(YAwuj_^q-5ey~@0zdfLlc~gyZ2mv6<Z<=|j;Z*NRo0`{ni8{xSNJ1U7J*23hN+1QFbr8m^Pn*4FAeF9yfV~SK9osRQBOosQ6dg?U(4n3WxIVf5_<6471ExA9Fe9q_Y+01h7v*os-^21yBuJ@L19P*Z+wf69;;YXZ2p`9#=FV$u5bXFpZAqWvfuJ@JfOrs~kjUxKy*9w_=9GS7Xy1Hlum^JtE_qRjyY+O5;Kd7&W(iUO*`av2Rjj6myj1wcLyc&#qm29kL>io9Q{}rc4NQyR5F9T_FkA7(d$hr8_XDtHw8X;@9&-!KLe%nHPq<XUc>hSVh=X?jPEfhASu)H(po%s;j--O^6c<HvD2h6)grtvbf%J|K+{<T6?Y9Y<W@?6N)iE75xc;ygx)x@JW;AApz%nWkoI~V^3q-iM*>?o?+$EcsmN1QJ`>+RRek7s#3a2X~8x)h){ezks*=erwT(w{U04Sq414+=~!s7g_f)8MnoOgg7Vv->K6T_0b{V@|eioUC-2RZEjF4~u80Gu#4(Ukq>?o+komRsj+Uqf77BLeq`R~Ne+1uw<?YE5)#IJa$Z$b~m<eSWLkX^<sT0@r~=NQ>PtaPj4-J+;_Y$=rrS5pB)f!1y-+1cYJm#Bmd%AOpoIUWwuqI#Zm|yptDa;<KE&xj4kZ@6J<*LrQ~cJ<HHWM}XG&07Who1FkNbzEg*4_LoXg0;aqmtt*<wQ=ihKN^<-inYmVui#UNbP^Wg<Iqj?p938)Sp-=8nSZNNj74e8ivfwIb!RDm?0d|3{$9IFbNqemN`7Vx#e3-X+T75WcE9qxh&kb*Nbn0Hz05^`d745`mJQ4r*dq!Xdl@TOvB?bKA(Ujee9fNtB%`M>3``z$pYq4=P2E*im;p{4@Y(boWEK9w#hhP?vx=fb_)uh+lNabr~8ECLx{k-g7>-NAX;(kozDhsQ$V4dU{NO{;lcx=otp)z0mKS{=)nhzKyAjB^bGaUX6cxt;ju9wy8HfbkmwTrb&{&;2EH)pBihT{}j4d(K?ZOsNEFiBmK%hLupBJDH=JS%>KM%jJg5It<~UEp8-XiwwMUepLRQd(b!M%Ck$uJ$4*)^uhRWpXBG=}b7`gz>fjIoaBJan4#@BM$*B?Pln*D-{?phQf4}2%ZF>lPHw&#wa(Q)`L@+Y&mVGIW5et725b8*D7un3Sn_e07!QwV@WI&bzXV#d8-$mn{JMvL?;_1iT>2S;*ACWoAVx(@y0oC)SDMQ>3njRN}=U)LtL9;<Wxd#+D>S2cZ}pl1^f7BJtGZ7cu}V+<G&Oo>!OFw7o1MqpTxvC9jt-@c@w>7*(fW>F||&F*?%!S>*~KvW@WU=bP1cxm<UC5fLdN`HC$`nCB(lZ5va3NygJ29K}qBONQ|M<$xv6}a6aHcKSd-O!2uXj^Cq_}qVA#gfwgH#mkD4z0-6E4fh)Hf2CaWK4MC2=-GU-}b1#uz=*6VSRW$6V&lM8^Darp5gHDvwE)Tj$iE|wihL!$D-=4<=IsWudiP*POsdheqppS-|`A}FP@=;B^N9ciAeF;{VZLQN{YJf8vWYSd?Mh3+egxSM_)%v`opw3TjoK6lKR%o~>n>!avny^hoY7Sr(4*<_~-Y^g&?qBJJ5b00v?}R37qp?(-(c|Y%pSHdT3{V`gVEPXQ`kA{eRZIpy<cmVR+1LN?)!wCS9T?;<T03k(chC~0K?ct;j#>%2iVG&90r9VvZ?pJy6|QQ>22!pCJ|EH&rHwGQohLlz12Z}=2bLbnKR)j?d<mTzEaCt7lEpTi(JKv3|2!t;k8uwDb{ge&{8b?C9RIWiUu?{}=ZAWc$;Oh7XZESL^p<}Tsz*C@GA7yr@MoWz8KF~$?AyZMkIEqAaZLs(b*<J$W(_rpc+IDPJmvU3H-w6zd3QiRxJ6*p2msq5KNMF@bfO_V3BnK{A_~k{-eS^?rw^4{N1@a8<7SL)>UtEm4CgDg;Jo(dOa8W}1X&TV3zZSWLquIT^3)Y(Waq8a70Gsdp^L4vVw(QKasx-wxrm4X@zg#m@Jc?Ycf23EIbU?{6h=8*!~cFq$uhBP{XxjhHv?{FOX2w2sOX171pNWF2rjmGJ1}p=5X!_TQ>fD2T`G(2=1XY9ECk6)`g>Y@g&+^9_iZ4<oIg3Qv?*)Ek{D(agee-1qSey@+Ap-TUl{&w-e|U?Je4wG2rHT$x8erXQ>b+pgXurH^POsEND#TG=S6fB;CG7@)S+cBQ{BCz+JdcOn($N8=!mZHBhJ7OO?f~;k+&vXnF<+oCM2ifHvu{Yf`ZT;-6Xe^N7#3FkWO8RB}ZvjUe#^*@G@*LG+ZtKalmHOtOX-|;9=0MrT41kce++)4ot5w$DvTh@MhG3Hw9I(9k+a*;@6@a+PUzf+(Hf;7?kK|8o!8==fC2zWAfXZUTD8I>0LzR_l?ZH&E%kT)eO;gx@v1vDI(i=_FELYf`R_~W%|6nZ{PEoZqoo_(U}5#vUabFe(PLuah6x4dMi#KYx3hnhcT7_lF`V4>84)&iubqK)9>Wm4B#`O#3M%|f2_0;#1E~KF}{}(K<?KvFCf*;)Tjqrg{1u&>k-yhVbxFjrtaSoq~pVF%R|qt&P$Lo{P11_ZBU+47J?H?2W=qsyo?!Kd7)p*^emy=j8g~VQ(Sh1-_E&+J1@v`JMU_0%QLQanL*{BIjNRj4rg#e@!&(Mgh_}Bl>2-O5jPRA|B=G)p3D2;e=|&k8U(kjSyTd<7^nc+K2ql<v>PDeES}T)PRCRal(WwwpHII&AewyvOD1>cyP;S6WuJGyUddt{FKfqEE^I8S@m<|k4f1y9jXiw=CU|%`+S$+Q6{ar|uitj_r)m?@i;pv!rNWx5ghh4@V5F1l1;EEIt}%I?(+qCKlMlfbw^B<guZNI@lcsRT)-?-2QJk#&Mx8n<X!Fgx^_#&_UXjiNoHcj)qRkCR7YJWyUwveDr}~cv$c!c#ShPlu1~}@8H7mcp;G=FchpCvg;UB3?O9T)+VlOGqsrlxA*h>m<{(6s^XU28-hz$JT$l-Gxo=Cu*O*7oX?{NIh9^?Tx3Ev22>oFYA<-;PRx5^f3D(aXo!`LQ{#qU~^{bXWpIA|+l<@GT-hN*nnFi=@_&;llBy1}DTESK_KTiB%eo>mhVNnsz>;i=fE$xr?D08nJv^uHOk<9rsuzj6)7xE#~g65-<TdPI3dDBm*tFO=cRtCR$2Sl+x*M;0wC+k-%zD$V1ZnyOAqUKR^mRutX~AuOh%(&8AHSy?%s942v@T}H?06PrW;zVJEa&|3@*uOx(NAX13FavLF+gC2V;W6@C`-4aeQ3dam^iWvmvZsKoADEH334EE><nNpHYm{oY*7o!oWtM#5pySZGa9(M+|!wW|9sSWdjmuw`-tRz5qQpi>PH=&hLf-~7irNgF3anz!=Y6U<krgwk6(%1z<?#M<FHg;_k@*JV5moW*zo8XD)-(L|85Jpe{fSka{&KSr@$Bw~o*L3Gf^&$EBBS*2@(-pej0iXob%;0B7O9IPUP`*Iqc3Kf3Ac6TX+oO?3A^#;5OYei~K48sJ;CDrr4OA=6Mh0B|G2oIOX)=)oJ}#Dt>KB4H9<oZ;scAB3v{9C+qnb9h)P)(42ff~pz?@r6<3?DR4}Q{y8-r7}Q_eTSLO`*N0A}R&KbOw!0L%k@90g3Z)?1bV4BFTtUA%^-bP&GYB96?^B*HGyFNm3aRV=<*44wvWH9+5<{mQd>(uc!%ib~K--_pjT)+6xH6CKVP6YS92N}YbXT#_ee`xu&Vv*9|*>G$X!+O2e3nb@p%`Z=G9wYEozHkOm;Kt1Y*efUN5jTAyWIW$w*;gHW8zZG+)QxJqjA9~xq*=X$8bs7)n<GXxA{AWSF#zD)XkR8AAqV^B-5F}Aw;%(nj=RpSZ>Lp!eZ$%{udHFGy=78Oj%YVHk&@P%jVP84_?qPe{0xgk+-_`7qCT{+P64sYzL(CB>@3NR<{aEW}Yar1|Go9@dnG}JBQ{J4pce}gL8wabJ_C6w?uJ2hOGw-ZAk_B#B&o&a+9AQtU3LxGLS(gxZcIT$ZVE5>H%kqkX2={rmSH(x>EQ;f?V4_j$jfD+Cr0m4}71p%2ef*nTyg8<q%9>ng?8shqMqt2wZv~X1LVG`DifH+_e>p`u7ZNnfz53?%LPgMKIif61*71<mn|glSXnG%zODJHQ;(>YdwK{e~u9|DE0duwx3b=XEii2q<s(b;Y0o~JsxQ)o$81mqlW=$vI1<4}Ac@>pNE818dSs!2xV{bj07fDH-B6iwcSGdkV0{Vcy<ty&JkW}#v_?(Jge(VGSM2*Vway6E1A2X%>Xi94>+e$D~B}BJ=M5W?CD3!qjl5v?(vCPKtK|1wDxqtN}Blbu)esN&q_MCT6RNf4wYDKEX8NQn|ZrW5hU2PB%X$(+Zt_+I!i;`X=SYj+!hw4@kc37w&4A}vdCBK-fBsWOy^(9bKG|g4$yJvYE=69w(>nTW`;^85xVZ6Kq<fTf%&WoAifnKA?M!5Yv!4&~U>a$Ro$WScOHh>>%`7YUJnY|cIYifC-;-DoYW!yS{W5N&vi~^LseuWge%EbaoE}^K0V0BhQMH&uyJl{*1x*W-qA$?2JPWH9SjgGW7x>6*LuJUG0g+S8(WBH9bC(6y|Oaerw9w}AZNL+m!zfI;LB`;eSOf4z~IV`~--N9r|4Bv#_Yk-^iSqbt8?=XiEJqMHSEnz#~psY}~klZF&!IJL(Ti6g%oI{I%p$0)~NJp<qG-Zu9F*Dq_7Gxp_jdMwb%Pr$5PmKv89UHbNmgC^KF1O<HWWcv0S?7E_y$}&%0U={6x9B_Y__u)MI6JP}!&Oj?<MY*MXRLY8K_TV=Kv?VamkToody~~sBe%D*s|b1MqJ}Q=M8p=|hLUZj&tZ>+Y7vv?;i&Z3zr~V2OKkCHwS+7WV?;>Pe2dc+aMJ3L93#U2+0Y9$Q#K5~E^Ie~AVCkz49gJJhD<0h*2JYLB=yrJtR&B(WivnYwxM`|)<s6~d-K70j)onkE5G;|K&`uzN91lxpJnbX0h^jA@#Kj=*jV5y(2oQg@dy`{8|aApN2(nD7-SRI`{X{hLwsz=6TT_3T@>~rWf-eMo1NQx!A2VH#OioWEr#-8H|^@Ve38>-bbc7>d?mVgC-hEXY$eu5vat-V4Q9c?Xx<~`&3d+tHq*dw4s32uaJCZ*=vKshCa54UBM~NFx>dLE^JvC$`L5~l336Z$w6z6^0v3JltZfddx(!WLYWiig(WPUvPPIVYYSvvl2{v&+IGQmgLQTsDqJL>6MiWaGK1cGvThdPn2^RBdXj>)rSgzeHvq}GiIIS}nka#~VEpId(Xk1NQ<fUw#a|ABqf8?nnO3hOvuCJaFn<kv>1-i<phtJAm(+F5IArZ}ry|HTcARSqQ+yQ-pm+pf}pW~B|l(QMi-1Z>~D62<$NQ$@^LEBWxi<b^d3wx7tGIceykBq6LIFdraV<}j>{bz>acSAU^kbF?8%6-HMjl{@J97KZa<UkuErten=IEy14wwMO9{(GH4kROmK8EY%5F<jkJ!?Z>iK!*5zsoC(7Kxe1H0jP1|pv{}**dVsZ5Iu5@N60gR^c;stf$cwNF2_!*P@(KDJQX$!X-rS-e&QzI5G}?M!>P`Dy#Aj5Z$27;zS*(+`v{r9ig4Ip3~40{AJ-}n`1^qAbWMM6y8m1Rb>GGyVQ&V}HE2PrE=h8}F9)9l6FqpqT($dtlU$o3FOXD+yrl9)B_$hp2C0K7)G~^O?s-85)728+4A#oaWl?|`1H4KVD+b_}TS+rt{QtL1Ur7^1RFzrik&&`Kg`9Z{MlCo$Zv~XYhlhecwadW$_VugDM)*{p)zjw|SH|%isBdP;^8gCKxwgYn@K9lfOMPZV+JFZ%9oDCapWU;qL<KS+jEA+1%HolzMYl0QTPqP-y$f9CT<~r%&BE}BY?G`ufL{>__J>LoV8>SdBleLeIGF4dwH+eN>=EmgnX`UP>=<PjVf|_C2=h};?d=#}%rjA5Gt=H_ZJ@Ttr$3jXst4pYRLIf9bx|g|aQ)hG-q&Nxon{jcByJu}{ODPd$1;@cB<Sl8Q7n)?co&#akW(+f#_{lA@|MQK8efNh9<`zcm}Wq$A~`j{ZUeY0Cn4}fEMdy?nud1cRplWhMc^CSemFU`b-*RR8Mz5t72k`$J{x^K0L+Rk_5r#B!MFO-C6v}`H9zuzC}OwR_@(pLM@8nMy>}tWIPrv5IZKd;o!S9<u}?oPZ;m&&f@==jM@t4O_~f~R+X^nKNc{#buRGvGu*~#*$1_-abI-299$>N9m9M}rI_AH)l`a&as$Sb*s9^<<=#NACP-n(Ghw`<lS<z39v6<{TCfZ;s6FozEFPq&K4w<DQSKChRJe;n7zsbp~A0ZSDUS7Np@TM-LxSBVvw6CL-g>B^_jWO<_T4$ncN5rYI^}k)$xK49Pzja=gd|*D4&uFQ|D{lvo#X3VsiU0uQC8r5)6*^2MRg2b|aDm2BwU;pL$ML%2GNMT?$pr@W=llFqx${k(N?qla1y;?Q;&AZKp*Rh9V|<HMN!9~!K>0kaC@N%is`x@oxi7m+tsL(cwOUfEd8M?;7!#V5AN0C$4V)vB-6eXV?0YBe7QkG*OJ$N>)r0N>5Ve4%1+ZX5*R~wf;Y10lGpo~(9v`elhE<0Khbd_xO@1118En}(@!jbJA6!xhN=<fDo}78a(*<A4sPS4M2+;3l5-dYVa=H9AOjexN=$_5KWS7w_Nj2Mi8Y_XWKO^1p8~gW`IgZGFE=bK!yBMK8;xP|4er#gSVpSv40lZQb2?`)nHwQgh4FiA;88=S&e>dgT!!0eKUa|Sq8n0%h(IfTo<&sOodV2S(OEh1|gApYwJy!p4Ys36e_jY8$n+UC81OAu7oTnB7$Q+k;BIbEse#imtF0Sc97`yKm^`dR){Kxghm6Z!NT+$yCYx9KDLz2Lg<;l-wZ`j4*1>125KmW;_DEsvaOYNdlKp>+;Ls)SeTfj*~oCvIhdrl5fa%|yv|BeuY`mPc<7OX3CAfvKl)5zeiS9Ur_)Pv^CDl<)5p{iY-L%7%Utar%P6cr)>D_>I4Q*JACN(x>j^;WgWX9>}xusIgmOegXaqi|y8Gl@hmpUpAi%p&58c?^pyPa&3^EC~V;cun%%OF^08B0P4unL`xOYer@2%=2}iX=;*Qeso^s5d+T6-42*N!g7a1;#^teefgcytRL*Zv3&uj_d*NCpPpng?NMS5U+US=z>D1k-gYE@o}nZVUF~wGV<(UhN(EEC6gcEmhXZP1<Q4of)Vqsg{EtbP4pePYK*=xxP?C%ho&#IYwnArEZJV6^t=3EC5V}H%W}@pS*W%-Q;Q4VP(*bJv6$-}&P)hFrfDcD~PdN)$E`X3vt>1sb{{)!KXu=G_25)2$fmA$*Z2Gh1;2f8WiRCM6ctV&M%Vbrv(OG?E(Jka8rG;TVyKzmROT5VJIs?1tBHdR@O^%h<{xLBXg#5DzJ5RR1{rFxEUy5~3?IzVTo4yyB24VB5&BoRC1iq_-3FDV|nGZ-O$+J>oq>8JAS07cb{D?<U=_gM7xW&phBH)QC6ANnC@qpxG3g`+=i5d$%D<iZ_PRkksFd8JE37LJeJD|q5Psk+#It&bYkxer>-ynacztNQqYq6X~C8(5@qQDM@2(x`!>@g=&GOI5<(4HP~+EZsrg)Z*Br}8PoA^zL0T^6#S`KWx>o%U|?hjTzdOP`xlUaIu<z;Yhlfs^prHy;Zfu^uBkxOFRpAqz?yF;5`N(Tl(r&FK6)Cdd+gNFK!>I*Z)SoN@Gq1$B7EAd)yuhR)%cz3>15HL)bRi*G}cm<OLeF|qC`0Lf#mPz)4WL+g@{<(j%UHodewmN=ScN+4AW7_50mnlPJ)nH#0fKhg5QvX)-?yzh?2YX}<2S#U9p;m%;xIim?998NDbU$AZ?(G@gWbt~zpfiqI;*3Azl<LIk!4}3XwcBwqC+V;1Nl7rUl!zrLUUA1=aVT~nY0mYjoS6LX26IX{Lo5x?Q^{6HKaL|kepm#}o$9`uOGWjbr&07074SZR$sECv2?L32<nW>s`<HaCalVbWUbsyJv86rnOq`S^?=8&{V0}UhhWv+UgI0h`)&B!F1hl?^)nWs6mW;&(LU1{eQx}7+(4?DW~guPImmqZ4}3RD04AR8!$&;)n|pKagS`sDgo*u51-Y9L?HE|54DUqLZo@#-qaJ=tghX1nJe1nRmH1U=P<xs85Mp3eR@)?K1z{KFK)8BSG-`X-jti7WGKMJAH6VrDsPZSsZVL0ocLEhFjYV3;NC&4c%0!qSN0<Q2KL6x`(DM-XO%CU5iefW-3i@Ny5&?=e|BC>DXs463dtZRI`AF&Yd=rtFwl>u5|H;~KG!mmkBZg1O~JeKt4E`lSaHi~s1ciLM7el4}!<!T*zP;-)TM07I-tC5b(3YWT^MT8NH1JB{0ZWoT?I2Ok%Mc}%WDKD#qZ!uq{l0w)k!C#Rcv90a?Jre?TEY9LP!&Cz^~KM4^W>SG?EKmAqNTeQpztDQJ9;b$AJnpT353H%SXSQ{g!DB_3DAR|#HJ8v>H6){kngX+OcRM-<@?#Svd6MeDfc_4Ck#ruYZp5<**S(!0Wh?*ATr9+VwWm;}2?5(JTwWJ`2one$vreMR0>M)Iq2~gO{sx`<1`t<Mon=MX`XFiq><qR|RIz8@6*kVxu3-i==EwT_3nhMrr`c9@%JiHv5OKcVf8`#e{Q4IS!=FjscYsh`n#M|sF?bOAZbNWXM24uZl9XVF|>d6v!gS`)3mei`3sK%7gYPd$ue{o9<VhIp8nyDuiuq)kYnD6Nt!ON}}6D!L(CPSB*@ue|f>=u=Y7hAsNp2q(&NDXdRG&&)<3oT!jT$)+hC|dhPUVmkoGt#OL(Z__QcnU7%QCg#DY`v1;Z$l`LpLTwvmtvEe0s#D%MX{RJ%?%EKyuDCn9Lp27Tn%Wt-QR_%BtVJH%*;&t+v<&@m3Tu9${pH=9=bnk>pjGQbVSef$Tsz(;@t?(yJ2o1@1^>FR*z6fkm8@=)Qe%r=?;#__^JD{=9rRC(MHfK*@pAZ4b$%c4Qy<bg^K7-Vtedi)Gfq`Q|E@bLpdtDDIwT6bAJM}>}5VV4Y%xarh|-lV44o^zk8;`_O~YwgwXd7@B$dpb#R$(N-jaL5`+<_?EXXe#P#2=T&4riBzxF=;30I9@qO-xbDleRUz^kxahQq6zW0!xClC=To4|O<=H2LbxAnvdcq`3^hfvHRKec4_|HYVUx!tV@0gdM}Z8H*qPfW;X3`e|&Qzn*@`zV%5moH!a_@GN1^0=Ma)`{Q|1iZibtPPU5A8^NnIra&~^U9~f#L~txO#yFftqJPx-`PKf`WI@t7o0=U<oWa$Dm<+Zl{xqe?rrV*W^m-id`~Z6@Rt-^Q!9V};{nAG3w%gsZ&M&yW{S8+q&0g_mPOK-X7z$pQk0w|+_){P)jM86i8nd4J1Tgo&++Aqh5+Zkl@e@_&e#C9&rKc&z>^mU-nX52zef;svzH3qd=&!>P?yKFo!U9J<vZx_&qr&5=J)&9{Bk~dg7@Mz0wQ<^?SF97i^ebkwA4pzT+{1<v<$Uw{zTrnt`Tayg<}-YKh0iN`^R6={}r*egZ137U$duF4)7y>zvIw_)_VR3PZ$6_jfkGU0C3J!;ts!WP;X-YgU_k-kb31R^q=SqYUlW}(N_+{4#IuquOS-c$~4C&HMrJXn)qb2WkN3t&R-q=0Jcj4b(vPq`cn6<yr3sK+J&pwtgraYrl^YfKE(d8h$GC)`i5J)pBO_DdPu1dUNENUm!*+PTS4@$#*^Cv{c}}lA#Sd<)b{G!f_88xKC%;n^_^HBU#i`ku3`)nPwUU<{qto^?(8srM$)u$XOpQC0d^hw-p2`SI=lZmz?#OiR>8+d4il`5ochoY{s6w2RxwM&*P{%fX0g|}v9K)<$ojwb`$+yAXJt%fWxsmv4*oQ4L{7go0X$bOccIu-8&Q)GNd}#~?_%Na)fjgArbhGR=WjEk2~qr4ozQt}8}y`b?Jna0+i#*otzZ%9C4r{DQiQ_gU}VGqDgy|_SR=kqfd}^^h5*|Rcs6ONqvHK;Q2>>RfFv@dXtyRM!@Hp(23GcecDP!;#KsiRq;Cb`av)$8)cVF}wTdRYcq?tFuKB?9itmqoh&VbJMHBIL-oj^R{68;>J4V>>h=otXyiDR%G)*{w2w!<D<=;KNa<bK!_U|A64y^@;fiuuF0(Uw{01-z10l|d#a|9{mT*`P}uk1gr3*rdr&xHXkSeB=usGg}3lyiI%U2oEL)g%O#{Q<fIGnzj>3{e{@5s-k$f0nb>h9(~wFO{Q^Rv%T`7MS77CC*P}7Z*4H_G-np0hZk}Ts2h4egmk+I3WI^;RPuNFw|S>CWN$8mc_;_Fr-4hP_Namw-A3Kmy`5Ty)RN=ZiH7GP{=$(AO(C$j5@83S`cw*vF3on1BanMn6JnmHVateWahnjI;yWZf}=xEwtvE0^U1XI?quI@;%K7{!^7>Wr<nnFsDOn^a+NN`8H0l-vS;3#7u1fS5tzqHq98&8QLmt8WHp|NH2k1x^Bq|H5}8*^=OwU8)!V@vx&Y8TbuT)J58;7|A=F?;J8^HY+Oni{jpkYtXMaU$j?B5XKESlq%4k8kJ}%QYDEAZn0&m(GPc~A4?R*I^X=avS%MKx>q(6;8!teIzYwHB~&`-{4GD9H=Babn4SW)fr+nytVEWl=6xy^l&`H0unz!wKl)NAzSEw$;J%Bgz`A%5&->=Iym6^=?U#CdP91pwrsz5c<;$QFizTi(Efcg$H*I-GkD<Dn>>!crpzZU`GF-O<^LnZ4#M0`IO3_c|#(Kk+vFB6=hNwIz}KT3e`r>-=;A+=kwsjp&KfA~V)$(x|P1aZ8b{AiuSoAL^cjmAu1zvA`|6&ZL|ektw*mcAUSwo2OysO}s(=j1)jq{qNLJ=Q2v`>csgq>lCtfZY8+)UM|t2vi#6wajKFaE@;?;C`)z`@gV`Q3~!kbh+8#0&FN<q3lr@9VJB}JlF28XpfHR_ZoYFyJc=Jr!<n7}=vG!eMhm-Qn1Ci(T1B&?%70le7WopV?-#V`sbi&_$*$)<ovB`5nW{#@FuV3}5=5f8kSln|&G1i4C?BLME)<$?0d?NFmuw`f^Wpv^ni&SI*=6uv*<NO{z>JwQn37deQQYNG1fq5b!pw&>x{d;s#YKG(t*w9B6Z+WjoWxs8jdt>HnrOcn4}~!(#mx_><N^_Z-?8Vtd_sk73CyD35+F0MPgkz5lw8NW>{)6i0`dM>W)|6oAm+aVE|ErqXBI_w5Ss^NZuk=)|6kN_dIvn~BHMs@MNbFh4f-dvYru1DtCXyX0kPJhiEz+7Zy`2<?>u(pt;f;7d>sLn&0sSZs|4zBrSjZ?VxriYyQu3yEgo>cK4x<XYtj84*tS!YNr$_$tWh8yrq3XdhJ6D)>)K<wjVdOuZhhILdHNHw1C(=`#H<q8fGCLPyt|eR7C^cEte9|Xl9@S*AvHl=D)g`_L#CAX^l8=(b^+iwzWDkU^WXJD3#i4A6MLI;0FKkK3H2O^FWKmE91H<T)uV|f2nspYLt+_j)Q4;=0ro4IJLURiuQ`2sQYh^0_)0=t5j-SvMBg6xtKA&?V{zR42`hg|1bkPzzq_thh?ya}jNBh}nCEzMt=awZ^11#6$&z-U^{JGv+jqE>;#Ioq-k}L=K={ZKA19VklJF4oU{JnY|LY0mno{T=U0M!hsLlz|nRK}waQkTE%-MT5?3h2!TSQT_Qg)qX2)i0?CapwnrA%|pl3z9X9|AL)S)vcLW?2ts@(|ys_>;V4V&^xeNX!>0ZH;8jB<l=k)5(hvE*i4$x2{V<SD_g30e*}#1eiiSB3$~26^LNyYv1Oz9V8P=-yY~?DMRkx$Vb`fI&C%J5=MJ*YFU}_KDGGc<9Y}9;YZ}^ZnLXE{Y#sjE#fx?T`jAJvN<dG(9Ok1=Ri(Zl<-ZK6~$!Yas?WP`Ts%M+m}Gpr!30&bT8xSq9b|je1}%n92WKi<90Ia1eOgtKt$L*ZQpCnGt{@-ang!5I|CLSY#-7JXX2JY6Hii-&47nD3s-S^&I{?1NHbhwMiHZ_Au@uqR;4n%jc8$!@=J;of%4@G$Z+Z8EC^QJkuQUBbnZ?F7f5(5vH&6hWdl@c9$Iu<h=oE&5V&$abf#SVV06QU<K1*I7uSb1%^5UzEpiI4hPm^_H&fUPJDI(SLb;{!IR|5R`)5l%m%iW~O07+<;FT!IGI1qfCYG3)ksBH4U!XS|PR&!{*0%;iDgMwh9CRMcbs5i6&o_pnhhbidmlf2?Hnj(g+W9~rw;(hIzHtRU6E|+k+%ly71pKCTN(6#a)Apt@_aUE4Owdkne8O`o$wj$R@t-F_V;B7mUE195;1;64*lEC0f|(eFmy(lFBZmbJI$nlk<Jl@;6pTgULy6a8#3xGKBo)-+DD`i#(*e38@|yWxq+ESYo7d7!_nP;$d+GP5<O^w92@k&i%kRMbA8UI-W~6!f#K=)dzM*eKS&a~LeXsU(KbDH^-LZVw*$aIBvq@X%N~O|9<JhJ+^ZXMTRIKHP8U_oVHP8u_QCiO-wb;JN*T_0vRafo}_}?9a&$2C4PM<^>NBAh0ymBa^t2j0V*kPo)PNSAWOiCM+v)0TYveQBc*3tBqGNX}lJgh=B+pF`s@8UjoR|G~0u;(g65U4W1VQS}&{|mj{8lVyv_F%E3I)3KbU;;^<DFeB)tV(96sxnsRakHu!T>~&KjTe9}`E)6mRFU(o02|Q*4t<EBs?nwpbb*fb@H<4saGx3Pf8x9A)_Mz9>Ec?4#v#~+tjr=!onm)e*)&voR`AqW3WqB-Tn6Rh<L;j90PDwU>()eWI(Chaf6a>gHZG$ILA5&GS}lXZ34SlQ<|)sA=k^NSS+`b|iHfxl3h7+`i~mm{1+!3dJl~V;uIL}twBrDUC(vm7uZQLeX2Pt~as-<@AUk5=dd=zbEvYib^Y;t-Gb(5T{jj6kL(U#||I9LHXo(5<8VjdzaOXBTPpw_@z<F>pX5Lv_vOiS|U~3Y|_hQal|1ew^RjPkh`hbsicwff0zpFP%N=rbdKuRr2C^uZ3r1LnD;brtQD9c~cCxGqO_j$)W;`w=1TlIBZdZ@bg!eD{yD?<hKKpnq0ux(HHu{=)t3lXf8H0S#~wGlZAojTWCTKN>(bkIfw3;yoAR##XogepfsRi%axns~=}k#d3kX-CB|!H;~PxEw*hx=WwXT@=zv+?tCkgHE_#AHPQU*m*@F=d6FuDuBQxsmhG|r2<C&tJOXQsb6h8^ly+g`|C|w<fIIK6fM=x-y9a2by(5x9QgMQ*mE37<BD@U4^U);z-0(g$XHsA^&FlFbRmVN9mMUd;)YenOg%V$H(vJtu2Mjt7%+Igs~jA~GHT^k6}6utf9LRuzro@mC<BE31OR#!n>Z0EMNSzIoT-vxmd(@o$B6`t10MZiT|fgbL0}G%{N^*zx@{Ev1mr>ePI$C|!>~u<@9lqblZ!6`oCGAQhBG3a!z^#oH5<T)2)r2^9V1x+1P0{#?I%iKKmMEDZIVPRU)7G9se!JJqnLvJ%#TIW*q1jGT`Va4&G5hRd$ke)^Cy5|1sf3@5sXgdf|5`cr>S>Qwk9#K#|l^GJL2^H(ouv7^t`o90uA87!Bq30^1b9p0pd!Eik1ApFU60u&Wa@^lqSM9ox{YNz!7g?4Y4=kXTo!cOPB09^e(~8J*NSnZ(CLb>`e*oe;&tedPIx>jk-63IRIWP{}l`h5F&z!cfFjt8an$&h2YP5$NjVvHTvHuCMcMpKMVY4UKR(eT+aH4@+{YM=5!eMmQ1w#3EH{{vi8WF>|cbPolxl%Qb8yl`&Tb^DirUZA+<m60XF&XX=l*6c{~JUkXSn@qh!+s;Nf;4f&b~yeua}K8r37w%2|<1EC0iP?%_Fpdjc6ITK(@Be@^=OX#Uf|jS53@O3+z0%aH8CF%fdk)!5Pv9LH=}%S$VMV)*~{foT64(i(P`uq(pp$LTLHT&VSo{V&ySfPi#7OC-vL_=B6P<<kGn6#mYLxc;luI9JrjCIdE0XK0{}w~p5(I>UI{o1DZuKJnX%k9P@$+np(VbI;X0w%0>(cb^i7yx7Nz%%ryQa(v62T22NzN4|hd$gha!VqX#h>8Fe{U93P&Nr};=@7ty%;^*{eBUTi4zo@NZTP(yCG@U3Rc{?00e4$ydD&s6c6R=Jq+AKmv$&O)Nuo%Xq1_N8(qRF1gpcWV{At+Be>`ZcsZATp4G&D8QqU81;4PO+bah!>;R98D*<vW04$Aky;zh$L=DI&K6gr=FY`IE%vB0z-z7h~5H!TL5hu}{P@K&Y?Sr@0Lh57{>y09w7+83Wx;$oX%S2#FFC@Zw3vh+D8<Hr?5B6WPaTnRcIb2T?#H3hU6(i^Je=*c_=LMk$~RBsYI9mXRrZEg#ey@!htkr;CXlG-Oj^qs6zVpY`y*zqxBN^!5BR*@@0X+@P$j!M1}CWt{S8eSeSNWX^j}oPx0f+J4d~0-L;QH3g93pAUcQ@^m4iR_CZ@VD+FeoA>j%5Dq={LXo}&c?_;#$e{?&N86X`E#ZiGR24%P&0*7G)4F?ok%uBYA-@KtRg$FikMwjy22`XOrqRBXmO|IL5_=LnlE^(`L3G3Je=^UOID05j8Cad@?9D8`3(#sZ#`;vOEco9+;(h<)ri8l@lpS<}1ktlqH3!q(vp6$4%mPCcu_e{)m5UmEI!&+&j(%__hhk59dA_ohd{(0qnA`=eht@x{m-e@k+qqQqv~NnkwVtiavtzg1Dsa%h{mQ16Nl!@&x!_YnTVj*M@xh^tfa!T>j({1KD-$-rX%o%r+NpnyF<pYR%Bk0A-KGu`A2JgT8_Ek)qQ(pe{YS*DXQBd2-sws|l>v{?9al1IR!jssWT_n@?TvdQ(<sT}ML?EPWpEgp!Yj}#`qY{un?*_FEz73h3R!780D55hkMP#2q1YjQwHR8qT3PFScQ;sgtEsvsK|yYe5#}cgW8=OlhC^l?4m^1$O|iLY6g_)LqoYW3;;8equ<>Y^8$w}OdrB#X7KF|PRY9r-x$Y#0PTO?Mcjmls{Caf52mX>;0vmG@Gbv|Ogq?p!zH~gP!&mAQaSb%WDr11c0=?+nbP0w>O^d5G>#zMfOsbedNrA+ja!y#rcFZ5x3!sdR>n_2Nw#ZCQa2H!xe}a)EuXXl6HtIj3I)j~z0i_`ggCX31USq-LSdQh2YA!yfX9%bkMiEK+Ru)%DZVBOs;CD^+T9>m*3I*sKC6kgGKD7LU+CaQYjHqUqV3WoH)w+!%Y8J9>nGMB6z-2cg$t>_lSZIoehpy)GnRMlYQ1eR5%MRY$!_T9rNNVARajfP*!-@dsDJam-b<RL@k$2a3rNj7!R?uSWLxIp5U*|sBq-Bd(hD~r%LHh~lR}y4ewGtnu^+y@9<OCyfj6kQdEMQbf9DRDPHCpx@hsV_$RFy)eHrK<Uw{)Axsf%-(lDVQg0ZFq<G5Ooz-DH&I#`A0dPTSAJlIEXLT8$7HhHjeiwFNC^5}oAl<P)$BERvHRP@3o|tKf~94vb2KBiM>;KagOU?C3z?+%Z-SS<J;>Gc5XTFe^P$A4cwaoS`7T4ZU?iLYCD}8<<sttl_`^S)~R%wB@CV2d(j0z*ZyP)t!ztF)d8|c(UFP6NHR~2PqX6+!gsEa~TC;7eshC{$<6tXtd1ZWt#{a`LE&)OcU~c@w@}<*Ny)GMa6anH8{RaHUr{0{6q6Av80-LUxW1oZ=5g{4kkniX~9-t6k<*laXr^RL1Aab_qMG$Qnh9<EHqmz0TunL$UUms;sQ~j0CHwbEryT+*zlh}o^peJDY3b+ZsK<gw`pk_+&$u3sk*0;&E?n#W`_}qG6Pi=E+RVU)={w8iuPi(;|3@vt|JK}V#$StxS7~DZ+j`1vZO)rL1$FCq-^5OmyJMb0Q^%6$^1FOdlB8$23X#DZ-9c$0t~*}ToaI*ucPa_16GESt`%$6(HELpS}#>Y^<SI**<mrADX<>p*-n;JEqPP;Qk&z2H~!8S&fN$z2VO-S;q?n3&0eTvzI;(#3`hl?a8!!QE9kaxAnl8blmIi(xHJyj!0mDS{P1g-HgdM5()*d%FK#qduoT>_zQLmhS5>pLRV74XJDZr+n-_|<=tM6`sP;B%SDnl8ClC5QV&SM1B`|y+nk9FHIzAFUk#k}rLquq`ihTqQLxvyj<f@2?3ClV<Q0NAXQhtk48@M-N+1xHPkQlE_AnT(H^L{2+5I6?&iO4d%Cq_o%1ll-Dlgtigm^zHf5*#WMxhEX;OM3b55D-bARZ*#WxR5;{yx<PCS{y}qqnV1-pt*{vG}IVlC6=W8VPG#>iJi4O5s;Nwe2IxM5wk3${B7!p&Bs2RwS=*-eFd;Gsyw>#ZEY>X#qm;a42{*hHqkd8=@7viA)|SYJ=(N2ZJRaQL#ldd_CZdC%V0)CY@YL;83~yIRy#%l4ReDUFrBn}QYgrKHgY7>c@hc&1%|`Cn`ouR4T!7qn$=gdalSVhvG-*#xAM4_p&G6E`91h&z_Q61L8YKR_2H@Th{H^M4Qx&Zv(F+Ny>8CFrzdG&HtU*a&SUuQ{&_V5yjoudXZSAzO4wn<iU<%UD#=7rHKMSSTJ|cJyvhpD2PZUDJ{;LOd&Mce8-=8U8I~dd#<(?Om9z_8Mlw7j!c^U~W|7A%eF}=|#4Bu?Xyz__>6|+u2~FL9c2V9VTIzhC@P`Vg#)nk>Mnt@UvP$k&75EGFLl<X-XYJ99-+oyFzfb8&r^vIVO4M$FKpIbNG8u3LqEh8YMWvBch93s!bIZ19=ee}+NO^mzX@>e#KBh_A+gv`OOJ<2#{8;G}V-DKZ>3K^RY&F5vPic8RnWsq~Ju)VVg&S=W^PIWYP>Fhdt4nCCvCzUJKw!vD#eFqeS0HsApU_0`2Gcj#oCof1eH4yy+fIRPKl(&*HGJpq2wI%sPl86{iPj6j1rxMBN%a&NmkbFm4chr-!N0fB*SQF%j2ad>;{5hLW%t0fkKnOnqk}|=oM_!V*gr?o$s^If#31O7SZC%#qqhzb?lnc41f2&^+o88Qofj9EiTwO|HU;LVbXELLh{}H(XWmzC!Vf}Y>FApA*s%v?y_Gt7TNH>FVq<Nd1}3%iROv#0`@u|lGURUxR=t=9y?{V8Is2btxeEAk?2uV{I+13WMA2O__jDMlllVklccCoPa$ed6!t__Lt9N34_X<#x?3Dc`O|=n^Edi|Uc3>ned#HrkE=trzR2kXa9z%l8FXFZivH;zY?zYLBN{r9Q0L`=;CMVckrld%qwV+X=^Y$9q#WRM%L>@@fRiWFl+kl4+L4k)iT}sl0Z$TYlCD?@B-8k2ax!jE<QLw!)5)p5_A4O%i0l9@wW%n4gA<x?7dp<x#w7lda(y>&N2Xm;Hkp0BSmL|E-GVKLlRq{S~z`f0gl}gu002#KA+l-vd$S0$O*Xe#=$mVFBmG#VAMgtqFPVgPeWh9NJwB*u8B8f}DH<Af`Y0`}~GZb0pt9EfpS|IB+*9YLx3O{kByXk(^seW5a;s_K_1H3Av`D&jgCX2CM=#acQY|w;~)DelLF6n!y5{aizYrnfY*o$yOA$T5)BWUs&Srtk2TLs%=*SyNVydOKW@j^*7m;^K%4Y;FrkZOKp>En<0g6U&rp6E*|g=B#hqJ%q8_3P@#&QB+<bBRl#bYw_RxytEtm$l<Rg$@VGR7|g^g7Of$El(s_w225gukmO+`7XJ6EnOj+VBm!rnC3&t_nY~HD)<Lo5HOl$x~gb{ASCQI5f;t%y+z?YSgts6f*C&dxvX-(cg|6vL7C29xr+$LNiT|ni;iNqfx<hb*O)8pFp)cqJ1@&2qs3+1-kHC)Tv3GtI_5OUpqPRdBK8cnHQ%v8r4CWE-~M-hA!=+iW`I_co_YARzd*ko%~PT3#{`j<5nuYm$n2l!d)apTO7X8pit>noltzdhj4-2c)P^vKJwq4PW%5Z7QMASnHKv#Q?1A|!pAk$GXcBFK0#BNs7(b^P2TwuHS}lww+_DPbW%7pJqHG}0I-!UJP)}V{kdtz??96)Rfv0`zo73T$lxReeBQK!4Tx3gi(&<<Q(nI3cmDI3=W510cy(LvCBx-Za99}J0rx-#o*gEQs?2bBv#y@bDrU-{Uk$Z2k+8{&szJ&_~tnaHEEqFnwHzz60y*jP%4(`QhqRQ0Tpu!O7Y+4jmn?$KIzanz`du08#U6C@{dl(;Cm>)-_s4j>-LJlB(M^*jxg&!b6S(S?mw|B{nvE0c0LwZde+Fet4Hl!C;>=n2&!7I+o(y*IBHUK<t#=!>6-d(mUTH&8&?8VR27*3)0;2++f49xA<oFQcN_a4}ggCO_K`(1pWO&us=q&MY%&0im-OqEje5`9<-x4SN>UDd!m*o#F7G@#E%1&Ngn<yCI>y_o?wJMWkcpO+*pB}*@2F<;R}MY0te4p0QiRj3D5_S)&lKdM-LoWp3y^aewkmkHdPu5VZh^oxZy>^6UHDwuFl1R_jI-)EI#AeigwO_o}k9B8l?9f84nCVhi^=fKxoSqj1UL%E@YH{cfADMcn{T7c#xGVwwvCs=klv&W%+5(a_&3c3g?X_b+@{{)Q!T-OJ)IG&6eP$YW&OePTmn<?#x14@SocS_!%Gyc$JXjo?TB?6#&C;~26o^9BshSyOw1HmrV1*<@jQsUab!d1*d4A8VKC9IHZ&jUyNzeBbrsWk?}s&%J_+fVk$a;8dRZt$?b-+oRBV2(VQ^(3l(WU9h^1^vgy*vQ!U(F$g7EffWfiY{+ahd4kF2>Y!;=NmVQ3qQ*BtX=T<PC=5`Oh~2JxH(eLkJY7YB<dH)*ny|CDBNQ66%?;m0`8)KKsEk~JlmB6TtY^Kkf4tDXh>4bn;}}750v$AGgZ8x6F%Aa(&`!Gh(RvLVou)L36^5owOghmK2u0r9|;N@Ky}T^PkOy`Ov(FR%wccI-_9?1TClOI;JESBKk`kN`A-6~zNE1QSTENX>z5xrG~e80By@oz0|p(ZigTIa6gAjU+z^{iHuOqBPs~>SH(E>{3UKU)?HbAx`-3}sX1~K@hbt;T$8I~8G7LiIC~Mg?nz@449wXso-$Q1@JdbusUgm{ATDu@j)h!LFu7f`+g8i8BNkdsEkxmexxJ<(z@z(@DRkle82vQ=YHe9?=oDxi}Eb$T*hq~pi$Y`xM7S9p<S;1@YE4bvVFzod13VnW=bQOh-Q-*`Fy7ly=`WM4n$G#J7g&`lza3DyGGztf+6>5M%T{bY8jo8&tvee_Ca%^I(@R6Sshr-b5AcU2pwZ3*wWiRiNyTrJq=&j~@c?4>LBt#DJ?W719+tCK~e88NQ<dqmd1H|?!vYM^8^0gg0=t`gr4^=g{d*&96;_I`ZJXCX4be|~VNusW`syqtU>Y~U?ksg&|#9lMblIC8C%&{M<#(kuB$O6t!33I#g7c#8Ub1a_G7iHvxwK6#s5ue(Ewy?E*(1Vv$@obkFF}oZ|d8=Y<ILxFyKk_E0T>?j0J}jmI27}~FhG(T5)}nnZnxAsGbAv1#l{FQkxjdbNBsA=9D`byC9;PD>GZMH%T4A_@`T+cZR5aw)jJua0y&{jJVU(K|^#q?RG^W+9nO@?3(Lr-s&uvB63%M?a;wRF^+31UVL@<CX(?nZcj-?TOB0T}PL%BH3Zgfg+ebC9lXP=tV>|5tL?$lh-uZ}UuJhIW^fcDTzA>FZ&e~lQ#Kb1ZM;Q<xC6K)Qh?3~EvZAEdM%n7`j5*Q?Hh?3@w!CON22HCO=F!)K$2OB-69{~))Jhce4ks;-fkyVb&UttlHW)%nY8?i_dKGi#ts;7R>uGt_pOQw-V)^CUuDcIq%^$I9d5?t96I=~}{S%H6m>rq1YqBrCHhvzl}NVEB)E1q0ayKavD+$1b2XXo;jFfeG(QU(HB7YmEnGrO9y#|kLl%Q?V$<^Xn2SIa`RNwAg(zKR8X9$0=$IWIJV25n9LZ*%&U2BQr42{rt`ZnsyQy{|EoH$9!eGe_tJ!}G282e}NY^m^_ImMU$<RqL$UIn)(#Ewk0LYDlKUNKqdQ^u>*hAX8!}h{Pf6_hpsyc07#nnyF|WyKe;{SOY@k2Vtk>Q`rYVm2H-RpJrh{B#Q=3SR50}U(F9_!;~!5Upxy^9zMp^I}873{TaSc%0FwN9w--)ja&x+wm}0-7-14DIiO+0huS_7zU>gLGEuwY0OK(eHM5f4WO5YP-m`h4BDx!FB@Oab4@(?hlZlPnz!56;=z`h203#|Y#p*2p!@nY)lK2XQ)iJODZ!ZyXMcDkV0HQm_EQzs;`0YbIdN>?Fx7?|>)fepdvMYnPMK}7kKLXx_f^>LBAFc=KXzo~K4Wd%2VZhb_F;UOAt}oj5n1`%q!gkz9{OHEtYUnS&i0lOC$UU~;ptH@Y%{<NL{-@O|6CUkR*(lcO10xCpiqR<)Q#^f2!$Y+3AV<!e^aP_HhjT9gV?|zfNYZ(_;xD92OxbL=3<n7B8vsYGbo3y!YVTtSGnqJiR&(17b;#Gecz;Z4dL%@W<m%c-?j4D??IX8eoI#eg_r6+ebI!-=3@FlW_(`mapU#@(@m)p8n$)&zq#K*t(asn%5mR8i+>xQbpynsUYmyIiWyZf~CQ+T24^5;!7Ai_v3-oi_kr0u##>oeZrgf2e)0>`-S<JO(+>!XotDJMba=IvSgxl#>_`D5l)e-W!#(=#O*s8T(q>Vts7S4c{b%$&zrjt}scS%SS&wgM_YNKxrf<4cQxSPKcVvJq5PBN3%kW)b64@cx;emSjynrbIc2(QbctDmow4qG7!`VK)7o8h0TKDvwoXvt71nk$qmlUQ(~M^f>yEY$ZuDS43KqC7>zDv*;2&TWos2A9avP#{u}tx^oOmXK`oD|(sutNz&m*td|D(C|eSw7_PuGxK(5$7cO|0EcQHS$lE8+}|P~wSB(q4|^@b!KvY#HndrU{iH&WSPgb2mRgZOJ>+Eon7q->!duE4P#8FDU!M+`0`fhIBd8nBrrSaoQy23cj)MMh8CX4y&Pf7QqgPq{)=rZC6%B~wcWW8X7uOO^$gy%2yuL}8=ty;aR>fQsi^3r7hYlV1P?;Xn$JQ4c`Wed+pL3;IpGEd{LTb3Ps|A!BlZ^$QscmFarcok*;+UddRYN2c+fsJC#lcBR(s7y6%zgmZU7#zp*og!5rp7P?a}ew41?1u=${emZJJ&+r<y<WtCnk?y+E`xZ{GefJiNTK2K-X6bDLWU9?FW1@@82?rX54+BEtX~}UC&EEkE|gcf}Mi1aK|c~LH~gd#L!<%l4`jKzkmJ&+SD>&qCRKm{IcxteD=EQvhcFIgD%&)ZX+KGC^0C3IG8j9(0P&kUTD?50iqY8dElfQI00<*5(|$AbSQst?^ET2t-3y}5%U2CZZ2Op!e>q$FO+b~wY;m?fb$vHbeg@TmSC6I3dn!i1xmnA!M8m>7AeRFC_D~4q{2f}5TY)?{G!GHt!?`l9(dztX7jjg8CI0g%{5l;R}08i8fiyl{m^3t4I1;uVc}syHrk4}Osx7~7Q|NAuv(TwlVVoJaU5XSkKFUGGle}&H){t9K*7V|$ThSuA$_63THhO>%AgcLu}$kD@>l~*$qW&dJUj{GZ=jiWPI3~g8jql6=dX33Q~4ZnGfLJy^(tVx5fpQ?()elI+slo0s0_RsluI8p0(cV*Dy?i?q7LNWgL}lQ9|NlAB_R5TA3HT0s}K|}B+KU5)Wt-C+A$$R+fDf%h2u5oSW;QhUxHLFNPhkK><E2)KL3QTNtwgw*rGPLROpXX6?rP|#1M-v7}LYOsAPKsyqyM5<nd7_b!%o3y#$#9<YeP3t_hj%j7y>7c&Fi^?dwvf)Q}KPz>x0f&pYP$`YX-wD#A%jbq3#3k?WrKW+rJ-*g6Tzb5P};O3S~4+HTKATv!N~uTTpNh#G^KgJU>8-@g+3aZwfRQVx=vxI4)5U(gwdI_IjrQt^=7fzNm*F8mads}wbbNKwYEO((Sd7<kiyS4G*BO!V(-t;m8YyhP85+qNe_1bwZAW(4`n!a=8HO)&?l)zbfExn1S2+!v>8KJ20-pPN^a=iC`zTCD))x?;RUA$m}_4{_6U#s`X6deTsw0_mL<Tjq(ZqqA>t$to@n@x|V$X>Ssg*dZ$h4Yz$277}GQ!32vi)|<dRkcQCqIq>^waiH}k-d!cB(P{V%ikU7$z%&`i(8;1~bJ{UOozvaoSyKp#xEjCT($GKokGgqVwmNh&U1?UV%*Qux`mBHP<?VMB6ag_12QJ2%hxm(APJTn;B#8m7mIza&{@3|WJ#=TCuj`ovlt`6rm;XIBVa-=cs^xEchw&HAEFR?=&{i|;o`$jwNsr)ob}3mMagf$r+y?~Uts&A{Fob60*fvg*yRpd0<ZCPwfDr!y8;5a<ist|dn6B_n<C0)Q`8iCs(6!V9B1u@0xpKPo`c+f4%+gP@r{+c3l-u6e?FiNId}``;L$(z6XnGU%1SLL`32-RQl9ev_=p~|xvLCkckvc_n4BtSf#~_ME$<Ne__j3#9=qhvCRd{I02sl|KH>1b_HXMRRW7P!!^&_=s3%yUDKnoA(Oh4f%_LHwTrg1C@(gWe-=-)O)-$T%Hw7xaYO2@48JqL;N5!P}TE&_wOavEq#!9oK85+@L2|8gMNnklH|5b*0}VRB}b{{`cr#F?2UNR?ps^%!5={urIh?PAq|Pyq_1I8rlvZ%|Ie(?U(S4o1gN*%9Jr1`S(Pxmg4xt|}-){d_5%ewe-W2)sk_#I|>$NKzAoNILbA`XP<LZ4sQ=gRQ|H6|C5`9-!o7<M=W?hb^4>{st7R>H3XUr^zCeihEj8Z~xdFtyoqo84J4&_dmR3?iedSq{(?X5NAEqb(0gTMoN{#xzb^xiezI~fp^qUzAdisL$p=ptZtlb<Ub$;0e-@!FZW&9e*F~Kat+m<fc7kJJ;(tBf|7}uMzEiYfbK6B#^Cd9K=eNa7HJ9#0p$%PQ1r_1cYVkD59C)3ph5k;2Ftxm-cZrt5gWRlme+Y=kvcNn0my2J=^jPxO%lPswo|!M^>t23qb71<b%prd3(yTu`!G#M5s~CRB_jE(E+WaN?L$^Xl1~L4K|;hPL88rV-4#k7iDg5zP-Q%+HU`PKQDKlIGgJ8+8TKt?s<=~5N-EX^2@E95t1FVQ^&_pzOmilNy05?+LNT1xki`nX@wi<EZH|K#)}_3TK*B%wUP~PX%cUDstAst;)zfPwA!#7U{`U#PN%71}<LT7-$4;<o=%u{zl-Cr~eln3zR%&-y#T-_W^K-=Gu77fNdT8oD{8-tynD=XVi_Y<D1h0Krlyn@6>sC<<v-rgWk#!~P_I@mI=ZuU(+jZ{goH~y;cRMquS{g490l>8|TJ3Mqj7ZI;Y=j+hUU5ibHEsmPve#$dN^>MS3t>{tEL-DvH~3c#eaI3vV99YqbmrZ;kbmrt!F^=pQLSg<b_G=P$>~jK%7G`<dve18kju-hwCu#&HA3_WHC9O*-lcy`g36#oPyr;UGbI^ai@q2&78}}k*Q%VcxZPrusuct3K|*5Vh#dKMv1??NKlCsWuAYv)U@#+X=Z>PAJimAp;&Z2&jhsc!M$ig1*O(7|lbicX#yJPjFDj@fiMef;W<)9fOn2I&QH@D+LHoRdg2X4<VKuD=;((*}mpY>tB<T2~@pv_oM>V-k#Q$>g+RZRDqkn8TPd_&0Z=KSa%0}5GA_6vWG9aL;rOl<gU(BBACV;qQKWo1n?ye2*aC-3o<*4wQ0evU|=+{zO4Y69%N+~b8L0=%ABD09`-O{^_SlSA32uBq>MR%@$2`^2*R<Z@6YvGzqJ+PG?*wz#4!&&u{Xx6_I146XB@7Nxgn)-lTQedG?WXb%9Pag@c%)R`4j@oUsTH12X-dB7dZ8%^3(xDu(M~>o>0&EmVf;a$hFT^p5ZC!m8a-Cyp_KvF>gWf1m8M7ZM<2kG4a21T)LlG^0)9Xl9;WBYFNc=sj^g0U-VJ8V`*mymH_H6}AN5)AJn%}2@OEbAZ(?g86n$~k0IvGclt%~a-4d$S04+4F|b&ERguN$S4RzDD=fP69#fX`_hX#$AKIYt6jj70Xb;GnB&h4e3<8T0CZrtr9)p9G4T2mbu*dUrqn6|0o8p4pjIXy#g(Gki0spn9^QaQIhY1XDL)j_`Z@3<Jvh+YU_M^4_7uJ`sn9pm<wA$NrTHCg|z;5#N-xd*3wOC13am={@Nh1)LoNT+A0<iiIcB-qK2Kz?-zIs1>;&HHoIGJF;m3Jz3JDgXcXKcKGcAag4V$sMd}@Aj}37D_ep1&GpV#zs?IQrt`L41lvq0ly53^TPp%{BeP78feUTzTq{=>b!<IU@`iLT<`PRU|7P?LP#qf_nKJM~OV|`I>*@RgOXT$d_m@ygg_5)JGjg_oY#)Ue*X9l1&U))XvMoB6854BX#8?Q6y}Xi|YWqq#k*mfNvGzT}hzJ1{SLCG_=vSuiM^L;8Dv)XgGwURGX7O;l8L|mwypoa7P71S|an51*00UWxkh*Y^6kULd`%Q<W{t#7>HqX$D!@P7`x;XK)E9WkoHr|b{ilJ=SbEKPBZKaM4r#jdk>)jer=qrNw#JIbAG1Kg52O^w>Mejh<vd9;r+a1Be$ue!-i{!NmV2v4v7I}pfMkj~GTMo!MLjhuek}4?cdaED8w9F!#KH+&R>xo$%MUY>RC@5ZtT8DV0Sy8Z`^18VA-uHYYr=TpcLu4`t7D=;XHY5^m?(#1@5*!1-6Y7sqZfoKQ7=+#a&c}GkQN5wL0@bHK(Zc(U71Gr9PNBGW?s+CORJGJRDst2Q5N=<HY(aAhIPS-EEpJ`=yNgnMX|c<CV|Mn*I?pbniG}{ATNX(7^-Wz`5q1|%%v3GadmN!7-NsSD(HUXnC(O&L6ePIvOD^cC^({J?jc8TZ8z}P~>2p0iX6V?2QLGi{MQTJRX&^<mkd?hs7afqhd1)i_vqaL;7925m_ggFRr3^PmOhO@U(_Qt25Va{`DDZAkz5Bw!bXuk_I0!1;`{pE$s#JHZ9(LeRKqyLcso4Ur5`wEzlS?NZ(r`>|UBcvqY%wklQV_y7P@4uNgj#(=(FAAwoe2{^4|?O$i#k#{!Sn01c9<Q3x+Dx8b?UyMGf!V*VIM^3chu9#E=oLfqXEm<T4ET{jO%p<@`%rb=Y!^i&rO0%8TL_P`ASG_nh%YUmat58Lx<3Wp&U@6u1@e*xTQ!zb}02N%;3;FS#FJ8{X&oK4lxtxN7IAxkw~$IZ$G%F+d$pmnP|Fo4l}Fq>N3s=&7h<_X@73s^Is4q=-%+(S2*hFEKjS!6J}%(qNWpZS}}2vM;i8fvKWY|AV8}iYhp4FgN<1rQZ3zS)|gxCyaD12S!N_yrwKcv8Df%$lOkN##k4*3Q)nvbUq27A>PQWJD+8Ms(rk=U=C6LwP9}yC8U`I$gExj27IHgl9I)-;27GTjP$wV=hQc=XYB0$c3+oY$cu9I~AUJZHO&mn{HBVy4xwv5Q;6S%j^H<HUCxS@k9cuH1f~@=F2(dik5hqAzmo-(?ErM=k==Np$k1tjpDu!OVIo4ftM8!)UNUA~g=eT8uisM6;j@}2$e?(er!>8_HIm$+M$MFk<mp6b&cJru*1<EcPTl|EA5)$o5*1fwK-BX?nMbL@jkt0bRpe2Gry*q4;$Rw5ZN|U=2;&IR6uiVgtkk+jWO|Oz?M*QY^btL_fRGu=kC-L!5O3T=D(syX}qIIp105^(>rWo?h5P-Yfa~Y)^13Mo!%7!1dGWpU${dtb`RT~h`W80{wDRTfim!$&^{9KxiZP1g@e-pk8p`;a(&9FpF{~Nb4OsXlsn84!R8!)>A^yjL<U`we*i3HR(ylYn*y(bx7Yf6i8>T7P4^EpoZvl?FxC;=aILK$n4pgNDYMvk>_z1m6hjVP@e>$?NH=jPi#k-VM8`*LF=CuW<t0pVa=bZHqCcH5V1bO!5CcSA|qy*)dCB%C~KtBx&@4_c0LQq3e6P8e<%8tl#yR;4B7iA9^+#J%kr81~A?or(L}q>}EG8y-s^lkYDojk!nNlT<84tx>+3^P1MNb?6~rS5f-adlB*rQ)d%30q(0r>DMvTNk_FRmQ-Q(H>QMr8f;~CaEi%(@$C~&XiV+^F{G+3XP&Y|^#bXTV56mFGE!V&51eO-X9uc>d2sPfpu|$Ukt=1(jsbP3a5fma#QEUecg#b!EQN~sr(Kg_%$_z$g^{ojNhs-jVuNQxo%<*i-c3G}IvZg0tuev-sj_`^-WP&H!VZ17=Gvx9Vh@^aOAYp794jeLbl4DCjO1&MDtpiL9Y~}Lbk=NmTME{+!heVdqa}bln&AShd{)5Dm2cR*J!{T^E8Kf{`o!Du`z>??Pc~7_%-^M4X>VEXI=7Mal>dR1RU~HLXfsz%8kKj&q)6^<-covx^-n?lONfLQ6GyZBz!7)!U1x@MrO!E)x@Texm)25^z^&N34xfM=;78Hwc;`mI4xLS$Z;BvtR`Ar$W~yd)Q0IyvaxA1d>q0JI-K9-dd}A!A1Yq)6v>=5Fh)K=`h!meFyETb9#Tj%wE`iIEAlZ)i{S{T)b+e&xw*TA7Zvq_>k`rpbR<-80U2*?{gP?Z}+I3r?FLkX#DjFJ?&Zu{c-R<7Ag~3K~$}W_kh3*XQayRx%C%l_Dvm(ei@YcvFzh(o<9Oh~}f+1g@D<Bcpa!)H#a+6pOxFyerypaM_i4hVVgru#)n0sq{jeO0-C$2!#cVC=X{hPV3T;jVExqzE!*xNf!TOTqZTt#%W)$x>;uFhmWEZ!WvBrEzIjRok2s_7ALp#8XrnNjY&vSka_ia?87nTsvyn*>LRY4HtK_Z&(Fp8SQ>oZ^d5sd65~x;a7wR8sceNod-t72m<DWzZYNrr08Q?E_i-q%jl}vLF|*;*w>izJo?pkGboAC;&T~WnXFK1>WL;m6PpaKWjC}r~k4HR?~K2d#_BwzjAZl`VY`JxgxcT`cwueE`&FN{$)!Pk)Hg~-3Ra#D-?E?JKy1|?4vnDGW)Gxm6vFkl4B&<YG~<w3dnlsn03KY%njHtZF;E|s0f3Uo#Mj<PjQTc+0aErKM_f|uV~uXUZ{zWBx=!t@UchjGy1SYRNvcJ%7z4`Nr9ZZAm73N6vz&aD1{fmyDE_l8jp$+6a1*eg|Mf^eZuy7T9D+VS(vsysP3jKAhZ6qx8|7!Gkfs%l~;t)ec<}%zhMglAR9khD4xq53>Z_OKA%{0TTFHV5lc$&?miyyt3@1PNxWxEnF)^#gXI?N_(S$%>Q@%CkO5OVL)16OX^952r{$tRf0<S6conjCZFHz3aX{skVAAsD>&$sfiUc~SjYvc=N#k_Dz`#KD=xHcNd=9w`W=PosKN{qx@u<=MK+r2Z{I8nBM~voh*2gRiomb(nA(Kogr4;$)PJ2rps{~=7TooJ;1iJ*b1j`y*)#v=y-tlAmww6=dYE$ak=-j%*@J<d4*W9wTm@LII-ER7jni=8lTz~rRdS4UfuDks2_QtBtWwtYQ>#y6~{MFUD-L-ZrvjYS-9##8N8bjvqb>?sXO?}gKTc)r3oA0ff>8lO4wl?-iYmQk%wJldp`B-_cur&9lH+D_^1Nj^0M<(4n-*@fpfmw6RG`XFra`v6f?)i7iLzOFz-PGpRrDTzuuV`gUUAMZG1(I6owi6l+GAe4*#()8YcVp&G*K@mh*?P05S3T@`xb}>>mTXCv3QI-lH@Ca}=I-k@-?2L8b#1M+TzAKE+kf4<=5$qECfd%-&t{6<apQFSt*Wc8irkh;7mk%i8yoBF-`qO)#*{U=wV43}Ny{wqWtz#!;ONMxE&DYWzXP~ijgYQa_R0n<T0_mlSe!HNWV$-FZLeuv7sLqQM4F5fH3rP{8xF_CI~TKM%9~Nt+*i%~zf3MMk0-Nt+2rKhL`8{MwG6MiIG65{nnW|%*j}&C(w5DEN=<Lg?Q(M_<L)?jGu5%=c5F_?FtX;ZsIBXGwUaSjcD1h3xzE-vy?+~LH(hnM&3w1@<UF6%d2~mxbNhVP+-h#Bx797(6BQGJ9b>w1O_?bDB@kC2narx~gzL-Ru}7PNp2S1Q!im5_m%VdUXTp$)MKM&5N+|>3KYvQ{;9It<=dLSv`v5UnOR}n*zOT$(dz<6cR-O2{%e`xQ?mmC+J7(t2Qhi(3ybnUV{S9}|w!Lx}`sZu!V{0G%j1mYKlOW^e-hAFxzN-EHe{9E|Ch<O8JyNGjY2z||_h!o4zFUH3tD+e&`<LzB#QcR1Cm^I*RX2h2Sug>a=--#*e#1gBLrheDJ56TC)>-BECcB7HWq@D?0UAuOobkFZ!{2QxU1r!T+r*Y~V}M|?<)y5TePDp_THWoJth%k9oL_>JHg#*;5m|(%<^(~<ngJ6j*9$XK74J&_Rh~;)RnXI!;9&<RSeSq{fZznE-cu6Av4IwXmV$}Lft#m5X&l4#p3ZxUW3lSI_heM?gMx(xydVYRfhS7}<8Lgp%c6{0*3qgMXcA#n@BP|b)0ONzH7Sz^m8y=PwdKuyrx&PPYu{^vsP|$5u@Do=KCu47gh8`+?mC;&D2!q;>Bo?XH21B|CxdjTSanr%Wp>%v{Wb`H=XZ1y9CNm9>$$oVb^mPwy0&(cChDr{v3X(X)-3lkHI-w!CS)p7^mrGq%-81ewqy_i0g;}YuDNH*?z%>#<Ah+&LgAz010zaFHYyA}W=nallyoZ(tnR%V8x-CK1_n|<1|WPCL+Cvf)i9TRp@)Sw{%9-Nl#m1h^7&9iGBP>}0vdd5f=#@PFbFyk_AV?8C=;=Ym3cBy=aFCsB@_z_15o90ItX<h#-n%_4_ct|TzIOrJ6(RKQidiJ`&i{Ih?BWY7HFN+yRa(nQB14~8cl0+TN6uHPR+9J&PQE2TeU&1{I=Gv4sy1p!P&rNEnl6rKG$!p1AUi;N@M{gX)p~e49s&u^Ee_fo`*%)qnvj`{_cFQH^!W(`Mdt^xApg}i&C9ro~-JK7_$CVGhYU(yS>a-!GcGjM6!u!G#ZakEHlQOuS<}@en;$1^g-1v2|MM+&l1$;5ss`e*hDlWoem`b?<+aLvZYv0mZB0Y9?00>_lbi*N+n|v!3tHGs9acFo`TgtX*MiSs66mk7!?oRgO1CzKx2ckfblVD06Q2K7|W%B&8GAI;QSk<vndZvSx$an{oR%!x@Bu;x4GYUGMP{?V!7SFLp;R0hi7BaU{iXO#pXc?s34`M@+zvrB7p%Ss$&U3Xj5T9iV6mUk-z{JI2NEuBY_GTG9`&f5GCM60+gkp!GfytWCAiaDqt>3(twCc2^Bu;LV*MHB(Rm9C!!CHL*j^}XG!rk3`MqsV%GNNa(79}IeT2Zt_HOVq09eH12c}jrqt|FiIM??Cuh!~(|AfD2Z{$oo{OiWpuB`ANK>MC(7TvGFzaGnRIoxd5$UN3g50ZsG)P1zkcc(U^ssG+P*LhaWgBM)H06T}jK%<z(<OQM1^TkKG-7U^Ixf1=27^i+szDSwC|D(rs4Z3~Fe-gaxY<e>LDaV8>yb+trVE=M(eg$g%x+a8_NYQ(f}^%;ol!uNf>ciGCv-#|kh{m5HYh+A6PNCg=zkgsc%e`sgD^qhpaqTv%LRHCE>nf1;jB7eB*s?R<*$e%BvOz)6&OjQ=~X}^Nn#!eA_4N`M}&{3B7GqHSR4}<7Z;Fn`_;L0m-{PrJC)en+Vcb#oQ-O#t!8VTk(cgL#Y=ND9#oPH2q`q%9y}^&IN%JN1qAd63<OS+(bF+sT>Z@SU?Gp<B6(N`LmmY^9AE*(<yO^TOi5J`6EQ;1$=HpGiZfs^?;`^v?S4I>3JVTsQ`sPtko1~3bxw^#JGc2qa)HFGsgdLwNiB0-^bvVTZ8IA$-~}GKKz&GxJ2FxyLvTr8eGj5sEF3@*2hhtbgEY~a(!`RWK*D=Eo9BQ52M-5m@KJ%_c(9rkYpsRQrs5lyP0=ON#mh5IN>T@q%VmQf>nmOIMP;IU$oqYg?|M>4q@#6oDCI8E@l0xUbUZ1kcL%o|9P*)#x^%$lz?r@Wkf}c8)dswuw2l;uO@(joX}qVA%L*rGQs5|p@+PV1At<tV5Gjl#UV7mZ`*cthNSZ3DnhWSDjRnNWdlqlPqohZ*F=;reb0-K=q?l#A3%4e*AStpoo<(H2D1)RVJWB$E(IC=jpf;K!gen(~c{N{IN(z-xEb2x@IzdtQLcB_m5-y-ontU1skSH=KlL7@1LvXFy39_)D@Ssgyd6m`Iq#;>IQpE(Xf`J+u8cqg<3e1GQq{vemR1t*?;I4WXG|IZ{cqLvorKYPUQ=889n@P;vHh28r{l&}yPJ+BLJrx-_i0E1&%j@O7%-d46If~nC-Px<TE%x2GyUE(i?d#Ovd}X$(qSIyAO<VgSu41o9Ng#-5PymL=qGO&UFUQz$X>P77GH&IK+j*hBrut&;|6#HGrBg>TgL;-aEWJ~&WZ6{MM_eN?M9Qf+9^5Akk^2}yVG<^6Bydm{9D1rGo++Q4o1B6mNflp|f`Ck+NUv9~O+vS-n*{Hf6nhR5kOa?i(y(-Z8kpOyiFvu{0x6^7s7i)Q`=W^8Q;-Bt^@0XT-I)!JLD|rNFQRxVCuoE30&|!kQ|XalP|&lG9tV9XCm~eK0Rakfz$Gy~kxeq>a8SU93MQU|QW6r=#Gob!8Srr$Ce`5pfdvJ}1X>hKbW`5;wxWim2+%0BupZ?D%KKeYZX#Xm5T=<qJ<TWiVo)F;kFv0@&|h$Hq^Fp83nn}Y$>&-S1-HQ&`9-J56eg@8OPU0#SacQu0S5w@zyojs2!Kc=0ud0vMul^eiexCICP|VM#HiT}&r*352vvtk1H{K0R9^&=E(%0qF^A5?j)X@D<vkM%<>3o?3>f4{q$Umy_8fHJyU<`lc|r&fANVi=;G@veff-KaaV#0h1H?nUMFbfOW-54j6imF##KRzFDVTUlsRTi;!Ju-2*uyyMyC??5SQ~mda6s!5$Mj1zj}>I4)Sw`|$pdQGY*<+(i)HFiUJ^v1kNvyWT}@?9XUlKbdKMt65JpOx08w00P{Tfr6w{z2#+(DlVnDg0NU5#z|Eg1|-SPv;*M;HfTf55Vk=cxQu~{>9{N6m4HJP&Rdmxa@Yyk0=Q6_V0yZwnN;d}2fL>v?6Vv>4sFo1wGaI8L^;WcpFqh1hGtPBiFb7EZ}IR{SUN#DSkIFjO29dRbckq2I=wxzDiAyVsBgrS`cQBN5;XBpJQ7TGRP9APAkW`pVrilmJ60*nfd3Kr;~*Y7$1f(Z)hTv!o~hC&4<(veJ7&}iCpioo#$7G6d;?|G1EA;WnvlgVV*N&rg|sD!~qLc~3X4FwKlfeNZ%l*&#>$3r5*^6-dgc!We0Zd5Rliweb1rP@5SJO`3a%xy)HUPziG)fjsmm4;Q#?)8|<3#%qbieS`pP!)ViRe~IpqY}wHrgUlZnxH12!t6>|PzMeUA{6z~rQFuX`$$P*5iD?H@wBaM;JnD@=`{b+Y<yN%qS9RXA{=-?Wplt6Qh^jqL^cdj6CFBoCiW8mf{p<$ybBlbMGBHgm;?Ewe3N3SMUv-pP)}tAdMaoh0|_b<&Bj%r$^y#LpkU%fBG6z4h9K+6p9d5e$XBUQh!7}mgAAuhdZcV*4bpS!43$ziIrFAJN&gfT#9&}#a569w9tE5Z07(%mqc#z4B6aOA0y-tZz8t7jjoL>NOGHUx7)_5;fr%uICJA%GY0?Owr!N&0K@><KS!*KmI&ft$qErN-V)?6qIaFT6f|W<X2t&al_Ph>7!89xLG8CyQGIPDnn>vY-C-QVq!&s!_MJN(gM<*RPDw_#!g2o~PV%cD+z{+D4OpE2o7{JB>OIldvr3D$jtRSmII++y}m>Da1Ib9!7t1brVSL)>qb)o`&rL?h)$~9VLW{!>i92&Zhnu~HnN$iGhKup<zw;_Urs@e_I4a^O+SS%LB?%`yOX`6d}x8+E=Y^!ZFLE6>zEdr6=r9=eOWQNAYdlCvB3SOY#!A2znQVN5iBVxT1UDw6o!O?l(Y>~vtu<4{kp&^&uL=zyQG_j9M$GVuH{FoGmlphfL(B&yj7)&P&2bLN>HXll(!h0JV4c-N$=wP5CfP#sq6QV3&sJjFY8h9A$qoToaPX-JMpuwyIG!WTrl(x38cuInU34Fa+G+->RgYh~#P%-wVx)Re&whlo+Fc%Mu=Ka9O1q=rB=dl#Dd7$H)ty91CliNRka;|IDWXk^xohMsm-|sg6RT)cdE?X<(cbA^LpWW|R<Hq;Y-go}bmUUNi`Tv_UZmup<UE6=A>$LqhS+jS{o#($R>qgzyw#@DB`L(TM+#GAGyxLeQyK~mCxplX*?YidnKVP?b^K8G&obe~GH{Dcy^-X2XG4FO&_pQ6CF1Ph-=B_)<eQxi*%$9#Y)m2mfn`3onW!-$!xmmkjw(fq}wpUc9zxv&|?3#1VuiMsjy(Q;5JIDU3P5oChGxbw<o8wn?UDs#rtrt7%twQ4h1<o^hSfAHf%Y0Btwz)AUYfU}h6Oz-U;5`MFr8E}Yphnx!{?A&UI~lhPMbdx)$AnD<%m6MnC=r+k2A=009EBm0-Tr$Ist$<?4IVZSh1rUvr7S>|3tb8EBz}3m2pSjyH1NOy2poWzP$mpk1PGo<%Zy+U(al_2DpY7hfIw|T?K9>t0nb6{uH@?@#n?kw?|~SAo&*B0kpuvhL|H!bMfNNsa6q$!0{m0NK|&jGdKVXJgR2}44JL>|8yt$g$8lk{JeaaLcnl?2Ky*I)s4NzX;s|~+chw)|n+K1QaPWODRf;1?E0FZrpxy=M3l?}1HoPLZd3BjSlR>lL(sJTZ$nh#r2Op~FAKN&99GA!5yE~}BWv^D>trey1Bw{ro=7$J~Mx|}nI=iMY8<UyGOONigELUS~U0W(+{Rg4*-2_Qvb=gYm8o8XUf790GTyIm=UY9EMSsB}z0zsjux?+XOFf}sw@cj^t`zJbin0&iyt5uag{C6&^he-sl%w-65&6KDzKmiqSHi0O>0}}@#5?%Dgozgi>-uIP>oaD=^TdLM3l=hG-f|=-<lM^)<b~71B>UIyC+8Dd#R#EXg+uF>`)h)d(&6UbaF;eequ5F+H(1F^4VPt?9RA0xwjk+$@<<vbuD7JP)gkv_fi`A;s`aN+C15Kb~AY-E31quT}{4jDc1wwP7wr8F!6-pb4DJosrbTyrw_<uWPl8xH~b2DJf+}#63`Tyw$22S%~@~|J$aS%>%5AhJPQOf@nTNnFk+>mp<n@rpTgnNhZZOiTMvdOT>*dSt_k}e~W4zstYl-5~Nn*o3T05kxzKmZ&Zl!+uFi9nu)Ss3UWMB)ik$`7Q}KrtSuh!Apy8iEKA3;+xWAP4{eQ-SK`>R?ljb7Z#mb!gK4)RUL-`W~*(4_RsC^iw3HKCp+{F>R>c<9x6Cxmabv8Wsn{hK6O3_5OkUPeNh7{m%=?<l2_ZSp%(Z%-PwDdEIwfM0T+pN@)iBQ-Oq_Nhq=21S+bLJ~`=2DLVb(5hG=%lqBdXnWl6LO*$J-_RV&P)p*?AS1&cQ4ENLRsyBVSw!jL3J0o$WZfx-L%Gf2LV3k|w(z(sRo(fOjW}g1H9SYg4G2YQRLZ<oius&Sh2}{lUh%VLCzUlVx#fMTEJGKS}v<y@+>*=N9xRu(CM}r22I0?<Yr4g(UoJ&RwK%EA&m;D<cnxbD?lb%<JM744|^(IY2wcaf@LR+`7@x8EJZ^W-0c}21P6^c4=s)6CH#yePxH(f@>cfh@LWwczZMcN1gUYsCMbOnJ)coYIVamZ@swStt`kfmqu>ZsBtZ^-#HF?B6X;I;rR)oro5(Yg->fdcB+uwsmscKL>F;xKV#CEPU-SjI}maBYXBY3Q1{mw(U#micBWk32Dp5m9w3B|{z2#|ZI!Ql}}QSWsu9PgEu|F*XC^AM9{-CFZRf?sS1<ozQq2A!h8MTch-%coyoueEOmOiHwGKrwr(qW`qW~-Z072ic8<PdBuFZwxiNqruo<Pz0|h$!Zxc&bwwhi4f`Y$tV~HCG1)h&Zq!~^N(rt)>pNrCX^61=jG~LPcR-CJi<=UU!>K-?!XSCBx7l(w8!?S(Ene|sX2r4HXYn~ehzL}qQjKlq_(ZEfA-^5q4Gc)q=RhRpV3I*vWd=&HRnuWw69`Qor0PXrz-XwPkEPM!IeG>spT5JCx8msSy>)CnZ<9KZ2bV$K;#Fn8Ij31#^tZ8G3(rV*PA7&W<z;d1(NlZ5lO&{O;+7Td!;os0VJv|9R>Mp)NO^1LUn%)BvGx3-?4-nNDrC3$^|fZ&Bo%;Pw)tO=>MvbSX_Rp_+&JfJ^1AlV74{Yd6^1DPT)wXPumSVY5Qe_mUVmswa)7g+vaaoGluZ{HlUHzu%kr`iYjv7D7Wcb^t&V=lZLn!n%<UJgogi<cqmn?oF&3lI)iEuQT8Z9qlN~FJ*)!UEm6W7gFIwhTfD_;5;JR!}ITuAu$&*m(FN`b==oPH|x|41OF~VpDGJO`QMvRWe9(1xwEtJj>Ik9oOa8Ylc4$RdIS9V$OixIw(znU7zK>%||o!=L*@Q<5OM3y5aKxUToeoaLNWNbyGc?e`Ok%86OFhC=`%VCeWQGpvj$cDf-;=JQG952P8$^}6S3Cq??F*~#c3Hnk}+j7`5$3Xz{l0lqK(fYe|Pni$ZuLS_r4_iX8?~hympPz*bPj_=Bsn8oBXh7hHv<7KPYPb9Vy!_)*n<VVwK|ty{;cixw#Wtz<P%-08GtBUFqgVJY`Fu2T=pfWm!<~b!VSyVD-!Db`?wjNCx7|acs>mr5cX0MkV{jx|8i*blmWdqEOm_TM{*S->aH)dpA=@lOejO+p3fz`7(6k$3@%$D_t9!M=&=0=69uh?qepkm7^KKIQ2hD3n&Af}MWLV;t0u4YfJmztvmzaU(JdNFi?&QIsm`LsiM#+M7RNf*3YW!29VDsE7ZmA-xM$9M*ih-@pI>nKa8*{-=Yuc_H%)Uy*KZ%f|DmYUcpwfa$F<ggg$OjgJjk8N5Z_(pzDHR$FxgRRT{rMMJu8vR@IXh-lvHM;^#haj=l52uBxRzBIaG)B6(g0Jitv25&R{8S*3sa-~M{R4Ba;n7A*3s>vM#M|5Of?|?CxK4ATQLzG^at+I!mRdW%h0}$H9GC?tuoTqLB@)y-(MM<y6(LZ>C=>}m`)R$R%BL}0OY*DTy1AIB*qqc(9#OfuzA=K9=-2LH1|v#Rlu)1P_JV3A1<h@WRGV>R7#M<7&hzqbjkYO9ImbR2~Da*K_QieIM6`UT$J!ufi=ZQ>UoiuqJgSe43~w(Q$ih~uCE*pQ;9udL=}~so*R?spT4ek<QDV%FTtBK*TbTks7d*H{Egc;$)sv4Y2st}oxIZ77V-kHY`CXAggUruErKCoCyoClTHTP(w^5++%`>w6ulYezdrxPen&kAt3XXs^v&h(Dk2XKHEy2^R2A+=53xsk4MX<FLufB7^V@0wcE7wB?_NvPkYWoX_aDw5-<q{Pq1nK54A9zyI4l_z=qw?<S0(y}?cFp$&YGKPkcodz2FE0sGmMt7{>le)YjxWTd+0TSfK<R{b<xf3gG@bXHGGZQOg+b0&K@+j-;VIn*QqB%=U9EM|C~n$;_Yy#J-n9upp1NttHw-=#=hmD(JPon!zh5|=W&%IoZYkTJV(eG+CTxIq<Je&4qA1UIBZBdmy>cQD9}%UCZDdCvovTw2*8~cyeZpJ_z$e)5Nd%T$?Y@lP5g;=V$U%irZzC7^Fo7B|U?@QYVQs^}H+eBnNa-|Rh2=cSn8D7ea0rb5NF0~806566A;AwZ2@cS$4!%OCm@e_v50n2OX~Ygg{WX;s83Br?pP%e5N>W0SwAb6$_v7>RsSJ4v-dT`-MKXT&$K_2IXHzgyMHa22`KXM;LJN9su&W4kwL^j8KE_|%#kr-%i_cT_;4akm3>S3Ejy^$asJp5pm*0cgj&KZlz-LsmUtuLBQh=db+OeE#R)^_W7XQkqe)_G5O*xOwXW(*;rKVf{GW7NkLx%<{M!=zB9bip}$#ecLUI@wSM-amYjS2i?Tyj=vkK!l^g$wwvMpI<~cSs$8O%V}EatRi+3V#)$6mVI0vhNxj@Z(KP#NdwCE(mELxOmtlO*cEo1yxO%tKD*XG$^PXV)+q>Z^;=(Pr+ENcUWwsVV#+&4+oT%gJ8(IH}^Q7)Kl3(Mc>+L^%sDFURmOlbYAH`7+A4J`QBHaMVFkPDC}=2fO1NsZpyid`ps=b&4mCgOCwx>0`<@P-i&l;eq29Mu)l4Y1_#Z+Ov;-!Oo{2Qg#ay^!G>W`^-dC;C}3CqU|o)dPi`#kf?IZOyuFO@7-IKD_!c#j)T!U8jR3+xaB|HJdP>D#eNrlOP^*&BH24d%CvsK*88&_(9vob9#xE+GMUY34?kNB#PAd=~X#;fm!80czm$^ePV$wX#xa}$N_H$`5L?9ui7fl0_fH#6Z=p)MUyb#PV$)#HJB1!y-_&dJGhQicq&S<z_Z$UE{U*(;(yx{3$)ehL`09_j9TN;1wk|7vcx^miK?gyYVu!F~7Wy2WGO8^S<xC$ax6e~_B@@&d5-3eC@fuLK$hB0bu+NcQu9dipCyB<ctj>FE**YvUQna~eDB_Z}?CiL^@r0%RM9kLiFE)R8w9_+2BZ5TtJNg_fJm@FfL$|y9cUIH~d9UuV|+cd~MNdt|nf=*^?Z00269jKsRW^vuD@0v4p)u6H+uZ(d4fz8=G&EtHQ_G42{?XXEY-p#!WJWM8dUr!k-e%2Q?Tx(utf|_dMllDBf%eL|iv~}GBY<?&4GTy}`!F#%~2HlUdNeMJn*>WU#ZrLRbIVuGFjR>J%qSwpj5DvFSo^Hlvbv@Oqb&lJTEHv=f_sy~8>+qF22zT81zX}M^xSAtQs$4vtkc@nnp6lc>m-CFeh%fL7UF5N`idC!dWA^NU7IXX#G@^m2V>A_8t178p%|hD<tWO4AsNtk6(|G|;`(Wu^{}!~eV8FBtLKZ=9#~CUQJvrVZpSRvwVUqkM@c9L_DUs~28eD!*{Pa3U7fs`QhL!7|*Fm(b+DGASOQ5*Nloa^Y!wbTOUhYExOT#Mka%<Z0aiKL|e+3NM$lCgKII}q?_|S=gcJBqSL_Ib)OFuCOw8KBF8Wo+NAbduS68^NprU0x&Fxt)2DTjqTX7ScDQJMNDbh7Dc$aWZhB<!<0F(<;P^&=sMl>mrX$I@l3EnRC9AB5_SXzq&_autP%_ewbOJxHP?;3cIAozYlvviu2|9fRi|=C?S*Aa=wdQat@jVi{7;uZ_eq0SA9cs~TNG@S+cbgd?`5WoH<Yl(vv|2XA>!4F<Y|d)J-e4nDYk!y-dJ<!l8dJE+eQuGNxZCe6I41V&Ho??41<LF{_T#1^H=Kj>uZF=()1CI_YnnpDk88Ohd6;_Cvupx*_$9lyOhAXcxtQSijPANnr>?TB^1qT;nWmP~Zz`f_gLY6M6owxL-RzHg3OM<sviN0`;dC0~Bmd*;zFzlR$Jh3pM8rLvoTA5SVFRhNBLwaPRTF%F>8R<={FxUrCh8pbO*&;U5pNgzXMrI%G5BxTa=52db@H<$&sn)-gbzO(p~fR1@Kbk7XwG)2}RN27+X`=MxBuu()<{^~s($UkX=7eNWl-b)mn#p+_#igVmU^4c&erm9;QPaHtG7)Y<21#WBdzoejrpsk>IJ&z6-`lLR;6FGWlQLbl}xmyaBsPWqjyd<YJI?8MQ2)n$~+~e(|RjQ<rY%2Y%=Gm57p_=z$ojSXOEg|_M)EuuH8jnY@+yU=%$ok&+G6x!vmLy3VxWGR%*3@qPmEmS5swWK%gd<0K<S`zFl+^!rP%ekX`=+A34GBB%d*^$4|0CZWy7l{s$OIQnP5ojyAk}+E5W?DBw#M-SKPj78A)?{(6l4jpQFYM(Nl9m`K~lW}(HIbdKu!xm=hL`2Bh=2gZVV$l;e-6au0bVkj0MrWgiiKdzP##W(nrD~FsQP&zfEZ6WX3(u6Yvx^ZTj%b?sTn+>c|M3MsqXPR@DB{F9;%g#<~XxyZkY^W<R*M5}f&ivGi|oi~c+)jn0qnh+V32d98f<Q72m0mvn@Z^Kjx$u*Luv0>}U)sS<VurZAbrk7%y{qv?~*@b;R)Aad&7h7-lSA!H1luy2DgseOwuHpmm-a;damPsGbJ3%jjY^s+;B<)^Fx%z@)K0#YgX;6?)lq#^r(=XJoliBrE1W+nlJOKHcZzGm}8vl7n*1=@^^b10=3zh#n95J6f}Vh3Q?Abh}{7V>$U%#lY)tq^nILua3jt8Ar@YAff9U5t-*90V$Ap`bZpmrE?#%y9Nk<cv4r>|5JiSv+K!4)REkrUI&)g7zv_jgH%0-~nE0h(k^+c|U+S!0V^>?l=x2WPKbZrO7ldNl(3pptFX+0ji3ar9^w6X66jZRiO#O#CseLA=HX!?epSMW^whfF|=)|%X^QqKb8l8WjKUnqtlA7w|JjRJq;1JY$waf<11hbO}0#<(jBpLz(r`D&?YA2l3?~c?Cf#9B-(TqjoO}ZGmYH%#<ch}f<5b++{igC(+4bZ=gyG-vGfc=N3HT--f~jlpREh};fUd{DAs?rWN)`bEKyo5`J6%1{!{j}zQYW2iLE2kwP}ye5KuK2kG7=CMHn3fsJn>duqG!d_t}a~e30BKs(KEYi<31w)_7J{3~x*wrp*5$&oAI3(71dOJ~`ZJRhNY^Y$yn|m7XOIUD_2##aSdHO~C$~^96hw%*P^kg`C_wV$B8i)NO6iSr1uxnfz$8nIOjp8M;jRX{V?kVOD57kpa^AV7~VSwHst)!4$ue`xVU_N%SFeG~m6#t%P@na3GBPb}B6?V{TD<D7W%Ky(9RWyL!J1gi@<-;>GpH3)i~@QNfRHQumXhnw-Kjm~zsx@}p!b&*6+z_Ykq&4nZ1sl0utP^SN|Zaa;C#`tm1X^B97wrKP`R(~k9t)X2>t0EcW<r(6Cc-Mk0{G;}PJVg@pZgFKK}?0E$ARqtl@NzC=z#toPQZN$50TNJkUW+4+aG;%V3h*d0}?F9zPNU3Om0|}yRH~c<1H;IJuV@98()3aAX9R#1WM?#l=gh}em$S_ng?2>nD<HL8eV*bE@Itd|Q=H4wgj<KsD`2GIcw2LTxJSjmUFAe9_w~Ugq>9Y~stoUYw?aqC-VIk1!k<=)TJXhMH1kG>4wdoq#m<X|WvHR>jX(S36XCF25m1)2a>2)`l2n6-u`yvp@>N<91L`tKC-US|nHAxz+c8FDDvxy1Fuzd=~Sp|lws|5}Xr-=*t7=NnA1#thX&gnit?Veyt?_W{CO<8P&k;VR=z6cB7vz1W^7x=9``wtjfIY6rqHkJ2>c%Ve|&uFq*Dg}Cz!+mW2!68_mV6r#n(z?R1Y>dHSE=&KN&HIUpR-12m!ANajpbL19I~S`95bW0By~v*O4p|iaURKeUhP_l%Fz{NtQ|%`z2;x{v^bmJ`O7RR_rL0ZKP^!n=7Fc7!jj)1;XR=3+wf#E_j+-|6*bDJ<U*8F1-WxTDGw7Qj$i035Xyynz?fh->H<e<-q=jgYbEY7e15(KwM-uIDRo74M%_!pF=c#L{!fR+{2*L{dnSUHn!bO(OXdw-7ce-lVg6uBLu2Jl9VigWX;_P(`f$F&$sgnEJ(^Cc$qvUt|%XLq=bO5uC_~}}=NHfb~Txt^rTLEIH8zw-;zlEQhY&4R}D5m@meALMxC$-c2{b=2IGPXV8#W77QQx}bu-L$d6xdX=rUF(efv&}JsRd4kM-OE#hqS4*7W10YV5u%_pUpOHsD5uSHJ?buQ8#a}DRTQ-NHEpiOrLzQ&C|3%up%UNXV1lC^!9TI3Bp)iGEQ3Fc5wnnQD?wr7(VJ6Ztg0OAcg$Oos2#_)SI^B(Ri)5$?L6q*Ev;>1R~Xd5oVfis$#amD=rS{-$Qk)8{2hIHMrF$J`Z-W+jE>Or_j6^ijXq<Lz6nW<ce~;VM4bwQ!_p|Mz(sVrc<K|otW2GDwkmP%+QkGTwbxEl(~?!u2o%|lbrK_jA$JEei05)E3((98rkL+Aza=b}rY$Lw2MBtBA_z?sTCJtNpisA{rjm2hI{Q7jfV^nrO!vM5|2MXren(6=d}Mbh_5L-V&CO{#D*mH`XmL&1$w$`GlOJvLZ}B|yIzp4XH>Zy_I}@C>8~K>?3a<I-Hly$x^cl9~&`>Gi9ik&AUC=2Z>Fmm|v;NsSDMkqr5A@RvdBgx!@ZlX_0;PcDd~nKdkel#s?DEc(uQ<CcB_-{MwccUOTOmxN$#SF}!G+Hiu>bdX2jtoW3p}+(|5ei{xygn$pjul*MTmajgAc;;V1S(V#-#$w^@z&b=`Dr23l&L)3Sr&R+od%FAEr40v|Byn{1JK1pWy3;P)X>~O!*H(nV*gU^x)qCgrsf5<hu#;tpGkh_skpa!5haNRt6Y=SE<!@ov7@=O9L%9q}%fQKtWR=s%5p9%NC<+ELg2Yg5Os;Q=Y{tLUd_jJVxiO1-zo_xa%1N$dJ(@xCV?~aflQNEFmB)$~LE;$i;Rglj$?F#uKi^aajnvWsD^o<<?7v_$1Rbi2F@(Xu?M!5#EWdhDhWPkR?)R@r0yl*tOf6-Ao8gO)()@uX+FJ)s0T}O#1)_nMyX`zckzqKt{A5u>@D+p4P^0pi_*hN7|(pD7Q31j9pWap_f8LSOYyE6_TdMN^DP&wOd;c@-uW|>Jn~|3KiTxDZ9vE6n<8th|QF>T}U#{8H3CYFofR&2G{V)LEuAI)>!T}eFda3G881hR#Zy_S0?P+3>Qfj!u;R}{6<jPkAwD3KIq)>K#eoN)dv;2ayasm*n>fBU<H#Qthg~+dpj*zglo4jWg_2EcW^kTkP6z_*CM={uFs9yc(l3;xnWZI+9_A01(l8>(BfIn4y~e`rU{B+jFuZF#W&KWM<WYFFMjcE8*7B+MWsJ*@{ED)R%r~v*{GXXi|bEV_CUh<s_&dVsK#*oQwiBCe_?Mz?mJ<im`iw*4ajR4S`kw!clpa%&wTPukIGcOe4>-t4Qaf8BTQJ86X}(x6);qi672gMPd5aaR~VH?;iW(d)AQ}8(HROpUqD2bvU$a##UWq;TW30Dru+;%`)RAz9}a4hRLfoca(!*yu|L}5U)Zm8E1E<1Ld|4z28bW&xlSOs&_yq#pPOtJoAC)`bpB;k7>*M*-{RX<Kxl(AIgXi@T2BeoHu0h?`f5&r!Rb4^l2O#WlSrh@L(D_bvB^cjm_sE#a>IOrfUZV96ly`J)`i1>paA}zU4TQJ6zx#{K6DO$L$dH(UdhF=xnG<Kd{Bo?bY{k1x$N;kH+`o-7EDHp1Z_FpGOeJf9##S2jWFJhZAOH&=ecCcZEYGll4uZ-;u`FYvZ2g^uVCI0xK<#CB=Cxqn3iqV)<B_Hi|p6)Ay_cp<^FXA9Jm{?r<b6qVc4yahtE1E()J47_{mp6)~E_?3fjr^=_k~dGst-Mgw4%Dv0oTCy-2XVed}u&HyV>Ht6X+uDtK4e%Y15(OtRis>*PNkIFwJyO?vC&R|LueZt_lv-37zoR?)A}QToW1Vz~9t2ciZBYz>}{5dXK7neRJO9&}eT0f18!Yc=OO(-6HUO@JJ9_|aVc6UPdp1cKlju-Md48)mhf_Ht`f(DN@Z?Dk>Mi>o<K@y%cAZqW)x>9X{tz*s+f13pG%J;s(8uyw4GWi>k%uw)NAnR;F->o-aOY3y~HZk=BqOy|itjB&aKP_*_76jy#z0Y)>b{{UDT$?vo0h=iMg9cfa*6fW~w3%<k$vL|ny!W7xL=B#rhuG(yZUTYI=>KuGr>bJIIco&9p`Hx~(lzo^f`k6ymD~Hh9gfnYJaiYzAyzuvJ5E{A0s9J59?<|B+VgO)r12T@&y;zJ!6_a*&oRQ*ZEo4BnIOdN5-C~8FLHGEx9~GkiGH|W5c26rH6=c#vnT7^oig;dj^)bRVHAY<awg}Z&Nd+svXiv}WqWXvZFqw?iGkNto8x_g#q*LrJC21Csyt3})tHbA^wdkpek`RE5z(ZFE#YK{Ql?G^Ym>Hlm9P~?=tH`8jqIR6_mc!}Dja#f^n<7bc)VGs9f?u15Ikg}k2%eoc%)ZPCP{~B^mau7PB<yH~oQr?TY`+sh&5ewgQ?y3#p<AI7Ymo8s#RPS<ck~Fu>e%F_I~JC3oNg^mF~`im$C!Zfv3d>gEzN<_9fI2Jv37<QAZ{*NJwxH_nt`V~lSPn&X6p1}(K#qU(|bft){E%<MN4BE$ae1Mi{k<r#(&|bb;0wo1s}%EDn~Eay8)W!M^{>~bX|^^4B#wWve9=Cv{%G%WpuDAM&lfUrn$bc0??7MYan}yR#Z^9#*Gn^uE-4s5le+^kNy*Bu}8xIKc5SxX)PNdSD>rkSZ0I#$akfXJ=gFBO~FmwXHpaf+5NR-Km&Kj;m2c43SVign3L2jZi7$Ct{>j4-M2s`4pji)=Ue6HgsPWAc}<ODadP0O<bWDGmzLt~jB5;umYu>yJYVzJ{t|D`MEComK?L7$33st?=#^ogGY^ma;akWKxC%4_c2;F=;>w|45|K*C9Oq8ZaP)koB8SmGH1+BewJl7wD2c(K?Fmz<L|~HQIH+LI-o})?qw{WxVI0^rTkX!*YcV7Tv<0z;1AGkF7P%cAz^*F<at+M$WG@q%7kW@MFqU$-qv&0DGUVwUM$WQe;ft!k19NXs9e0M?Pe1}kgeUt|T$L{b`hLy)6Kp%X7!n`dMb3}jeX_3FHLr7xTccVKPx$;+#4`y9JgXgHn6X>iNrrlZClKSt^Z^aZ0qP?5>G@@NCdDougN6D#_edKE0~7GnW==)?yr)Belwc&&SzzjpkP%enhj*DR;`9uuj*(EDbIKK;YsUZG9Lnkrp%0g6;gaU&ntR#MO3uRMi?@7oIr1sDw!agI2;;+R?ugwXHmaRnAa-rl^@rY$-MME;Y*AHopH;TLP{@C&Pc3|nLrfP}4b7$upx2dgEt11UoJs-@ur%<cHnTAAdYiCm6kO5^nt|))!D<f!e#3s@YlUwY__CfrOBsMlf=e`%!m{3%-Z{kiJ&Hs9?!>}g&wyvBev4L@btMDy!1ZSxjptzMlZQS<4_Bpvzkk8)!Xf70y$qC|ZbMr+6Mm5DQe^O}xU~Xg3bJ3aC#9*lmuok>v`A(dP<B~e&FY`TDt`)61|72J32|2CvpO{4Nak!c3M2LQFM)bF1ENLvt^He?7DmY&gA<x!+6|B&N>-_e10$YMNT7o|<bffY>==_k8vRbNm8!?mkP&J7GIbsdYj&-6m8b8*L>{vIk^+o#k~|Q^^ptTD^Mq|XAPjJQ3icxRP(fB6HnNrt>~1#DRQrBviC@T&{uRhA^KWm`;`k!`3!VU@qi{izBq9vKm4nzl_V03s(kJix4{VtMnToX4L25l>VaKidqd%$beTc65ahWg3`VkKIhdXZ;pRBLlODH6d^8Pw{E^juWcDzyQ!yPce3Ta2BX>21<z>Aq4$d$+m9Z^Lf1uItscCTvp#hsHTZGM$VJ;EagCXAgiEP1g<+hL){8YI>yl`*OmE;`DY-*1t=sd5V21vItzvUdnI#3UY@TcO*+kr>T9q*8u(#QU(nI_nYEw?J)tMV5(oZYR~C=OFekg3>|J&<PnMf_p4EF`liUv4nVs!4IW&D8nl9KDJeMDITs1=dpGi(?FCt98$4`qI4}$z!gFFgq(mUFN^xekc>v|ftLXOQoxg?yR@$^cBF^H!fSV|ErusP0X2H)sK-h~!9Yb6&$6gM*+qo~>e}elYvj`F2`)Ce*Iyf(dh}#OL`bPWK$^@dMZd~N0?WH8`O=X`wgAyA>)-dXes)nhlZ+N%c)00c9ds97mb_72802|1QyOB-GgVG^sw@<)Jw_>Q=}wY<5rbl0)t_5TP0-Gv08$Vm?$+Stcvu{%wybYHnKy4!3>Lb<F^6Gj=RMS}D20?oQAM?^fhjW-m!{$hQ7_~7w@5dqLA8MJNHGqLqSP2@C>N{G@FL@^`h#7dF1lDdPO*pBf2XSg&C3i|g2|syk_fJ-a1k}5T^NJI^6@`JKmo@C_(k})&=-CU&cYwHXmreJP%blRBo+hgM`0px#Ve2D?O8`O1W{s$yO}rf(2YwKhP4vW3T3e4f7y#J5Vd%0$8;&Em}nn#bhQ*=+hHMnkEiKR;%=rdgnml+|4}lFK#PoI0+$-b=14s<((DCGg>Xtq4NLev44BjQsP^w;NT=6%_5N-(Aqt!#EaDaVu1tWzvhlnLt(H*ScGkt)ma0EN<`3BQ!Qvy1qKzCd!FT&0?3EBOsy(3&nfdm=!Z^U2sty`PtIpG+!O6%y<M(RM2`lu{SKAAp1St`U3ZspLi#fy<=hE6thV}aq3Bbuc@EG0%7TSmTo&^rMmX?8`YSQ%bl@_pfI}nUC?@|Lj+~=XHJN1Y)ZM|NSz=VI;<M?}aPy>1~EU+kAn4h}D7niCx^oa2O5(tLtI7SVWp3F0eA}eCgeNw$)DL=_VDSj-fFDx46lRz<Gn_;+PNX*?t=I&^h$-6A96U%bkf)~pHaY_KRa%yBj*qIsHUTNh(i}xOrL|H`ws2Mxr^&?@&+fR%nCori+EKz(yYL0@fgSW+*b3IYt`Z|{2@+u(aF5aBlF8sdAXlD?glPHF^LQHR~CfaTvmq+yUV+hvnbidn=3)D!r;P`_eNQ_9szhY=vRjmH!GSl~ihHHXyNF2&Po*R`JPPs{`fPP-J8I3mEw3FLC^L8NVl0T_sf7b@s#HD&1uUDL$K7-_N<6T5%r6;mrao`WOi+|HicJHJUk8nIW%we5rpyG5F`XHIC?W4BR-($bSQA_NIWi91J1!TYe4pabO94Uh#-OoxEa*WC6vVAa`&}0UO6w{_x4;9>dpIBKLIE~KD?`3Z1n>_qM1ZvRGB*sA4^=7Ma2_+vPHKFrGFIRe+&Y3zvXvhG%PrusS&v-x)H%i!RNEfW^d&x&(i>^nmTOU8vCZItua~Ex^Rpsb<z%Q$+*byDnf`ta6^7=f0nEjy+ZJ}#tMfF38tePIZKRPVVmJPXc1pVt#Ky&@Q_cEm0shJv<Z5Rp?)S;!$aSrnNUH*OCt+y=jx^mQZGcPS_3cc^Y2i^2`9ucL8nra18Je#2=XXlr$8Kkk){G<NvB0wT!I3%3t6pXk@@!SrO2y?JfMe@yZc4qj5fUgFma9r8OjhML}Oqm{n<P_PeDitaAK!2`S#RZlKqv{#fzBVL533ufKSMdTL3B+yDIlix2xS=~OXjL!B01zVvUK_P0;#!&!nyy;J<v0!H33R0KtHSE*^Cr=Eq0TutV1O-G50AQk2nFyu*5P&tY9-K~?hvVMpT&634>9ba@~PJJY_Hv3Q&0JmefK5Yc5s{O*G(wJtUg*YbIyzK^mKFuA!83*>@jsnTKCMLYx|=DaqkXbXlz(d9~Hde<)Bk}(q6Ijx0aSqb#u>lA}Gsdbuwgr$3DZ)%S_Y_UcsOhLDz#Y?)c#b;(91{h$BnE{WPfL`cGU8hk3(d#+o+9USa$ue2fzy%6FWw$DatJnO^JWfT(O+YE3V|6>Mu#+t$t&iHcD5Ts&tKFisb6M*=N;t=)kl32FsmY}S(rt*I_Wo~<=z@5qiNN<z&|Oz!%Lb`qD-Yhi&%SA5IeZ7<Pp+Dkqqm?E*@C=KqfQ!Bf_irbZe#+eWzdhfdHzTAZSP$TJ$a)uB<0Z~mg%?5DL;A%N_(C8EDfK?pJv*1#o$BRv#MlxeLJ&TB?Y97<taj5G|m}!)guT&Okur{13Fj5xVh7CiCKED7z41B~;_>g1PeHheMI3nxE(3s}T5U>XY#QH`!tNmsE#m|3sMc7DOCFCz3GqVhSuFj9P*Vo_DCF=k6*URNqjQ@9U_2N$_P{h)96g+hURXU>>G(3NWpWu?0B|4N%Kn`gLa;R4Clw}xfr6D++U>*yuPqF8en4ZKKi8(R_zKLUQS(JjYHPSs-l<lOWN@8=iOKf6>J<hRU=pi)D`0*sEY!36cUTyglQlAb4a*r`?@kq63&D30xGD?N?4<0%6%F%fdf#m4x(nJx+6SXO5FXz5MAsBh#LZqvDS||?Z0>)e4elCja>)EJ_rZA8^PP8uvZ{HS98|yP=$N=~gV-%u4=ZDNDS5iY4Z!tflLBC?xs;+FBgId(RTR{Hpp*wVrt&WO1;9tq!oz4&o>)}EaXQZox6*dk)+qSt2+K%LbVns`6p%>FG8rTIaiu5CV@7uExLHN)=OxTn5fz-6oM778iF&d`leAN#8|BcfZS?Y?#`n1huowqU>hU>X+tsUB;#Tn>DFy?%ncyd@V3+}FLrP9~vd$$Fr8He<|M}j3oB{4Uh-_)5ZQ=rh~R#kstT<LOx%trHQ*+RPXcto31Ou$RE$AlYm<Z^Gk>}BDN-g_qR!HkD+{HX04Cto`nlF}v>oE~(d;$*5?QRZxJp+V_>`|%qu=K_Fc?Z#%98P3i>?hMwSn(sWJ0UAJk9O(#yS<uF$4rDyI#MWtgX9G#TYzX}r!10k!Fg`hv1}?{dHz>5jhDevgWP735cj_}#)p1#Lhax^hB=oiSG2wfs9o@SKEmjHS@#QGN;kkw{WJ5Qf$l(22f}Bf<U=K8UE#gVY>})LaZo)*|slZ3a%!OtH9ho$LYN`Jqjz<rer@m@?IV5T^XydpL)ZS4OA-GZ0)x1QRSgKBe)_xP?a{_3>*>5a|a21cWt|qH%1cp7wV)U=hNO3v4@m2Cp(S^?m-@!bnFj-wPM=*MkK$|)C9MKIn#FC+og@&Ca1_~SJ70s6ei<|`X#eyY)zf76OZ{Mw1-&KtL!oF8T`J=ZFsO6BncU*QeF3=5-FG}1zv!EtN9DgsN{b)_Obl~6A*>_#WFx*%NgbN=h!t#`(QM=C`Pu71M8&;8?>Se1UtK&(x_G$aAf~{|MsaYDiY}Q~0OCtJSUCEsirFemowZaA~ja!0PA}a}a(~LV21`xw~mjrZs<?$BIc{o0+i%=;nNH-;T7_P7|tF{(IrQjXA`PIL85{Bk_P2bpiSI>(y7it<$8Ie997koB3xcnJ%2gX5_9aAFbt8Ip#%wGckO1o!x2IQ>Gh`sh{pfXK-f5Rv+lQ(xTFqlpDdNGuH`Vmt|JJ1g|QtE0KMccuaUMVlW*6)6|^gtc%1zKf;2VbCbqYl>0m<W}!{V?_bujZWsC1EN#$xa`Hpkw}oSTO`-<a#dkP)0U=@&T+&0iW;v5TY;KLb730(5aLxGE#futZO!Q^+JsZD`fD`iOjorJN#Ho-AxKtc=~?2+VCA#>GI2C7WM|G)~Zv;q0lB>TkCDP3(Y6-?pW&jCj*H_1hOSj7Gw;SE!S$6fG}BEcoy<mu;;CaAs)8XvWecb7C`iTiI;q=^jt`~6kbNBhWZJX{UIp9)jR$nlyTmn1%7kfGDydatGcc<d!=UDv+%r68~PHh<z(Vp3&w;j$r6df8q6HOa#HM`SJXh6I6ni2v5(dd|7byIoQ_0J^gT@vG2|$_SDJmJ+ZI-P`HK=d@)Px{Q`%60)P^BZzsLnuoPs&@V0r}J+LOjgGW6-^CsK93V)b!|TI0Syj$0Ej9R%QVNu-D6(4gf-_U}vK@S;8kG1{lA0OG$JZG@D_2)xB&k)j6ofAP_S)F#QM4Jj7~BQ0XRvAk93t~(cp?bJ;qI00)KZ!w7x&GnR1a2ah+Jlc~{TN!U2Rb&yaL;<cH91l*;h^|V-rH_OF(aqL<&(u3-S9a0Il$2<BF2%!r&sLBLxM(HB&8UzDD}r;%Efh#Nd@F}~ND>ksP9a7F4oiNrfIVGt)H4g@svhpCVgbwM9S^E?-Db9twb|%&ZpBmQ6X3^GI{r)98pLbgalI~=H)CkzT0LjiOM}~JFpBPP?0JFUow2HrMAe0y<W*(jjWg!F7Hd2FP@a(8Rh=;}F?q+zs-|y_rbCO(7XChj37Yt4t*akoNkX<zDSl@BMJOIf%POy^U1>yeGHpsf(*8hzBeb28Bv@eQV1Rz4Y-dv?wVc(vd#Z#NY)qm)A7D)t<BX`Qg6FhDw4>%46UZCw{IHZX?GG;H+R(U*1eOBJjA@Vv!2*9d!e2~+RP!f_K=RtC&xTFA%)rLM^m$VNtPHnM&S?_F=u*xww#dsm00YXranBGhh)=C{;OWLjZP)>*UG}j|D;-c~4<%oyM7vQ;67l*Uvo?T>L$*A3S0pm#1k;2Id-&(d;2PdNTL^Z6r7G#=QiPrF0~5t^eK<VS8^f`~I%PJmbwFM1tXi&RZaz9^jSVfwfGeJRGs_R^Kybof5pW@rc4sQAZKb+k%0hIo@OL3Cl=+5D4fMH23=Nw$!=i1pxI!B?5E?DfTc$0IpG1q5X#f{LR7S#t@f6Q(7xDxqb(jpRk2ah415fnSsu3_+{M$pJrLBn~I2<NGHRA-;!^HX9{L%o@cd%@g0r$nesf9@FZ$3Z3VtBWT)PV><0B1b^VdFAg@!l#Nq_Wm22EgdY4!Gb3eTS<F1*$NDPz+CR_Xp^1gRq$R$<0&%qTf<)qev#34c`mtYGX2TC>9v?tS?rC`i)!;>IKEGLexn`EV5EyXdsJ@+1^v@FrH>F6HtOu@@D$(gJoBphYTvYTeVms-E2In;{oVa1SDYZ-=UfM#jOB<`oIqukx-#i3`sgko8KdT!N|LT{(X-ZM5zYfAj^f;-~mQJoe$SUVcf4N^UKY$91WTXA{0+)D{`@R|0l;jI2CMfEKP(+9D3ID(+g$H4!fFy{h@T^tg4^0mg#Kzy_t>#fj+heAgoNu2+GtogwIyk!?6A{vA@43Z~su<COph9#ct^5df~KB00rk9n|xq{H!#XDd;b-@&U-GhIUv0RA+u8$aS2DS;U<L?rULfmrIPaZc_55WpYfctl#z}c3JUkzN3Kmxbiz$%kq%RR*K8pa&G;i}vF$G63z9jQJwd0vix>dRMlsNyWI%kMYhIBL@&#ZyXc&bJT;M3oX@>UM#T>@Mg<gB;R__lpQapDq%hyA)!tgPRT}fmOSR_zO3)Xs701Sw8dMoxH{)uc^{<=6gZ^P~e058?(19lcqXHCRA8(hd|XjNZB<+%~d28SX;iUUz0GB6(Qf3J1b-dD;){{?z&q6&2RvS#{-Hl26Ck~u>o7G|GC==HP_1GO2EuD`AOKb^tg$+l6biP+s3Qh=(`n9;tTVsGP8Z^4cz3U^!S_-RUxJ?Xi_^v_Aq4|*gMe@j21sIp`I6B!)wDA$0{zA7Y9RE3|^x%X-&{sCmt#heKX|AaAl1h(2VC^JZR)xCB62HG+lGvI#oNv2H3M8~N@!^tUB5@(=*YW=`Yi)3Hb<i7=a#!q>o>+pYc5BaCqm#LHP!kfjfeF;6FSGsWG+z)KO4kLpa(9f{qqp%KTh)I|C3#<n7LGsa%RX1;N^P4CNvm_8`aY9*mys~!EEAilY{LQUs6VOkbw%o)3M>Jl0uV+c87@-m19RF=JTFvRKOXzvg^F@g>a`bMYcTU2vM2{7U_xd1UglBq>$ZTEXKiFOr^zgXIlT@~#b@&8UU_@P0+W#yKnr%1Hwwc#VxZ|^KgH;7Bde?aPu~nOb0gNYe@82HpKQQj+A8y8C04_t7{el8CeKz&ZdYn>4x!Oh1*IsWEFI*-?BPs?EFgLly#&ZT#2<{piW7FCMIQWaO<YLabx#3ANy*(i~%j1lkwv+%joOXSE76zLbW1Cn_LQm5LdDA<;#;U-28=ithVt^dOOkMMg*C+w_y&GAQT7PSlp=FXt!0K52MlESf5UOXq!xaT;O^Agn>|etif|HqT_#>kh^!11tN*ce0=5Fq&-RAO~v^>rD+q^OrVfk5s9evyW<We@=x^@UqI_Ts5*k2`m(CJ{;q3n&`qU)vH0Vh~%R6H%8{VEQx!WtN?9%wAjX%oQmSG>O*7=Qb-ozA`_YBf#My>&MQoJ~8)^c|I|XD3s!8iGl^R=5TNFrBXETJx!@$rU+97;7)Gd;f=zyt#g><tmr<#~xuQs$Log=C9w@^tV~ogi|`ICJvlWWMkJ85})9>j9LZ5R7tpN%<GaX!%ClU52*m#q@<V7qFOC$-qqf1hTfyi>`id?CDCa3OPgrqH+K9rzYtsW5*-t@<_IK1p`>0CVk|V$pE`~Uod>>)q_j17by|sdwk#hOPI4vlNhig{)d-0q0Jd}%5nwTC)1)f(>6I%gia9*xm`V2OKvwx0T?SZnURfId5%CgC*<16FgrHF`zzqIuH)PEw<BJB3#q9>ZQ1kRod|B!6n!#i15h~~4HF^6XFb9HuiXcgwZ7JtaxQ!k4M#(O6P%|uX>?xx(lLaW_L=`}5*f6&njX}gfg>xQI61MAB2!8;vD5ZA8cF-AyMR<T$H3!?IaIB@73nj}k=N$cGXh^&KwS~{^(FLk&iw$1`-rJy`*#y=k7w}+#Rswiefz|U824ycCy9W6R=k6azL`zhtvWb0U15DU}W4{7=&~ahBi7q;eyrS3;%Azy%Os3>2_0Z-N!4RUS2h$Wz9Kup3{do~U@XZmODrBRELQoQ2iQ!epzc22I39qveUp_Uue*(}Mq0rA<)(nbs-K0BlF@zdSMa#_kfIC%?n!iW#mAikb4Eg&9N7AqrpChIX?i#_k+A;)G1~j4wc9%4-@Js(a{hbC*^YCK7I<|<$mjD3MmzM1e?<iZ9w45j4L}5<dpUkRkCRjK`iQX~5A8}{_)y<^74`E@o=r+1G9W$+6gr#oE#*tfpJ@B*YEn`XIj6`X9Ye)>QxW)Y_Ln`q~w(Ms#6Hjd*h)pdK$DB35)Ska&i}A1$Bv-&;`*m$@*`!~#vA##XO!+n%LVt<kQP!A#66_|Q=g~9BUamwh)y*={E7OMmdNS1LBlBxrG%|T`U^($0oav{_@}vg9_2zgmKdTW>T)*8P0acCteO6fbxQrAAP^b*Z(cc0y@2Yk&R`C`g)L!zGRSY+q2$3}k`8jw{2zu0`@O(0KB6xVPjNh}kHwH38ial1Y{___D`hh}e>MNMmXvI{DZBftOuXFz|1uCY5&nHMM1}wJw`bHdjh<VzEg}M*L3h&%Xw(fUygPSn1GIJgRTAhhNw$5=xfm)-r(VQ015(++hvy_*dR1+!F!N>)kcb7u?7v(#8WsI2Fd9O}Dh6qcosY!065Mcd<r8e0#WddDgozx(<gyUcL2`B}3!2W|32J8<8-<hypP<1heFqrx9246I#OO1*`ywS2kTLeIp0}Y#6|NO_Md1Wpujk(YiMo&p!nmMvhS)nms4k;6n!b4LAnLfA*9E8Q{_!4a?N{?RJok5zCBM}OU)@Xll!EML@OO*YKBU7}RcRo19!ee29qOOnTAiy6^s@2F(!5wk1(^a+YwgS30ST<R2&t$FD4;5okQ^aQq^*4XcHB(4dEVGycuq~+gLPIJ^FhHvppjEmnVd^T+q*$&uGjCQrhO&A&48RB=gPN!MYO_Kl8ja4QgYoHf5(;{b$v!Pt_560;c$%H1UB%oG{EptWvH`ev&hu63GMD{e)HyXSMB$o3o4?n$M#=O_LNVIijw}*tkWIG-K$s20T7R4vB&&2`DtZ&ek4MD_IAaf?R-(};R@hyamr`)Zj1x1U9(<h6%O^M;E)#naWPFl0QxV4AHF#*q+zOM)Dc|LZK>vb)xD7F8R2()?;9kQ5<uZY+Zq^HBXdfovT=KprtItGISr2ikshVgGiHKOzx`Pg$CFQ~m?S6+ji1=^QWc|J~OvyJM-E7tL;>k4@)YC#5qh>SkRh`-rkpH_1WBxzVO^#yS|7F8DN$fp?8*Fz>hJBFl76z`-;4^To<Vf}R3Ib?lPZ(>=dZ?)bMjv}@v~m3}bQz&gGSxE)f(28EZ0&i`b4A&qG<X$R+JJQ*z9uHMul~*vYJ$+v(*c>&LrQqR@Sq?FdtRc`q+{zR*;JfZiOO&w+-1xzyQe5Z;pEXJF%Nu(Tj_m1+o3D8De+POL)@c!u!%&f?)yW-`nDZPbiVO`q|kA=t&4Scu3@GDLa#U3I<rqqa2s_)m+(F^!Q8~)W^s--d@g}EFV!KO+sCGJl*MpX88~vmxeCmK@3kdcaU>~2Ita~t8<5-~UVoTeJ}-iCjrtJlqCN2Up>r6@X}As(8RvhdVf&6N@PC5^$N8Q~wLbJj?*YQzSo5ZujQ}bP(kCEO%^=hHp7&OO1FTAun$L#WTEbL0cKX2}pmgZ6?nW3`-i*9i!z=~R9($q(py|V<HMN_g$}$W}Nbz0&@YmUnJ`~EsGT3d1sv<wcQeN<ay@2R=w${}b03e8ptk&jk9wM}#;(j%rf@ToWnFz?gQ@E%mbGu@$3z~RYcgCygMNAc<HRq#fE1`v2qDxDH|2dRF9pOk8KfKY2T`70?tu#JLS87MmzOEOgq+cy4Qi$SRuKgu{1dcS&cyH)qs>u3oCT8m3b9GkKha`M}p`lQNbVpR!qZUt7z!B1Q+VEm9@VaT5q2$7!cE*o7zwn_@)sNfv9~Nh9p_y5T8Q(;uA%;kauGq+b^9yP^77~%h7$?67S(45dO>C+jsou|lOTekj$jE!rAC%&NQ+xw9%ajx-P-LJK@;;l_QJe#x`WjA}pclYkTM}a!e*lP(55tuLoS4H-%JfbWd)}wgAyfA(YiuQG^uZ1n{z36h`0<X=?OYiW>)beMQTHP|Vh!?TgF1@Vw}4@c;o<?SAua;3Et>h#xL;fKW5MG=$<4VWq`5y#H2sGL&8>DZn(Z#v(0DR*qA8#MPDOnPC9D8$M0S_98{wC{J5K5MtZ24R>)`_Z9A1#dZ>XMvb{5v_70^<|rg}tnGB0o_*c<hcc+ccW@3PTAUcvBnAllHQ-1&~w0Dj{@<jip<{M}8w@6#Y8Z`8G~)^);T_96HChyW*cwqpAnoJxi;%pU9J@8@^YofS$r{0P!^qU|^V>U5Y~Rd)VsD#z!$<K2#;IRJPb&)c_{oPll(OfSsWc^XY<yhE&94c2Ia;N3!}+73C0v_yNb;z``|_Dvb8McbML*#*C`QB?*0E^?lUCFuzgv%<OiT_1RlY<Y-Jp1`l0QCb|-{G{<m0=C}K={D;%aF=B1Wcz}mfCq_-OD!8(5Hy9Q5PB`)w&agOV^y$Bg)Y&)E*4O_g<iECM!hN8=V6-6KI3Hb5~$mDSm#j6Y7j);i2}1)i>9N2^bEEM&M%wKk}v69Y!pz@rQ|sIRLz>X!_5X->&`8FDG$UugGR@ZR8*C&WJuNb3`vS6qoiPPNXKCcQHI)0yH{JLfg@2W7cH|*)`dy|DOyZHnkTLeC%=B>E=6qevYS=?^6(A{w2=?(&wW8I7otubC{j2@HuRl6Nt_Za(hM^!K7cWK!nJ?9kV3%~QxyCZf6Cle<+?b>eN9@{wrV44r>eQ=UW}cXh5E_yVtHRtY(o{64pI_<@+fP72Q{QSpKVjx>X(g}qZ&VP>Bs`cKoXMoNX`ydCD7g*3T3yc`Vfiwi2UsO`F~(WLBnbXC>~;vl~mA8NRy6cKQ?SC>Z-6WqH?M*%~^d;h3&$^n}EVSUWG_^Cu~MtxF|k^_}BZ3S=fvNl<S;t`H5mTgE~G}sk6#+m~GSR>p#6?m?#(QRUb;k?4BFl6x!rftXymMW72b8%Z*Xb(U%ACJ^q5SWtIE3xewsTf?`%BEXH;~+XOs8jhegs8kiy)bjL8d;@gjbv+ww4_9{qynxfKa0%30X1N7%iN#$z!)8A&~tf*feF%%^KZwbIn=#_Adj7T|!B_y5)wN5Z##gx8A(84ohZ+Xr`kix<lu;nm@Q1-Lo_<k#Mu2~^^9B-GHYEUsWm@yU)0I-4q{`_BGyS`}mvXq(X^xTEsPs@gXs-)8HvAv)7!a9dZHS-u9`t2BKrrxEB$kZ#!YAMk7x#2`35a0S}P&l=!h^xLbevz8U1xjq!^E(cQffiF1Cam3~9;;J@l{sL^I^6oY8LY$N_)x<QHuXtaB^@SRTT?c1P{RWbkfy3sD{@v3Ybqg=69=uF9v#46(3&{(3@^v~oaFe8gU_zfw2Z(E$+W1#VFPVjIHTBS>&z4r!@W1fmFHSibhL+WGaewSH{n{y2Urs4D*RhaLm=LQdK|9ZO7e;ge`xWQ^nP&O*-=edv;r+tZ2b>bgrz$5j%(R$VPy2k(fLF<k?oaeG;m%(ND+>D3wNddLs8QfIe>c-3n0;m<~4ZgA60FDO-FhlYZKv6ynzfSV-P!uD=*m6#N+mrqe2#Bt+bbNQ%?>3$*r5X+BI<uOf+Oze4lEqJ~GyjVuBlr2+hDWW>hn11cdMYEI5IJ4o~Z*^gc9pc&ud2&Kg-ifz2Cj`-p>eNi2sxh@Pr1P_HLo){DUcPU#$%Lfp?iypxOThK3!V>_JM%B{%8Ky1?yE+zm*x$DIso@|&gAEEffrQyST>1)a4<o~|#uPq;=41&~}>?}f*?0s$sN(NcDYl+feR+qODvBV+HT6ni!({z1An727Afl6b|e8`2od$4-f(a`PdhoDQtRe9d1lxpGagSdau$UREjf{WM>bj#?zw$LGeSwKDwGw^uv-)AYo9^f;a3Isl~9w|c3B(WN$?$9UN$CM9RP+zj+zi+Ws+Qdq7El5zxZyS#`AP;<Dy3=)yN?PtL~un$E62`XbPkS%-$*kLib!q8Q{#g6q2VWow3cbuqoS}YAiYX-R!=7B(YL(q%sp;hcA!Ha_x2YacBj&e>pSuoW3a)~6>18)W$EsEjJ;#<yMl4XA8Ye4*nu!y;qWG-b4*2uj;6-6#(e{QlmZ_gYvt+Eu<&1zz(vkn4NHUvA9AW{Yp6}xnjQBhHkIGkAc*p?^}rHgh5ZHvdN!2>v1X9f=8u7Ix6<nOCkrQ*ea7svUvv0sQI0EEBf_v}cV4b{8{A*vVaV{Bnb`nCWH6&`W@pBH+FFcMqzM%g8sat@>ac(c5hYP`>RG-?>}|7}Zci&=<Bo-X$1Qs}i_h4wone|gjz+W?6<s}%$8v7UU$!O{sjtFHFc(r|lFv3M_AdnrkBdP7I1h&MLgkkWEN6SdKltiZ;h@SRMdDMA8$%6E?5dqnL~6U-s{&yk{t=>^bBa0AzXVWYAag-wVZRhr{J8jG4@jPGINVh_PZk>#saz}l<@A-1ao9r9J!m^->;?zTiorW}-QoWw{~N0ncO1AFWpSgD;9gIDeaqVQv=^DV5%6B<5M*rOxoqX9rhmET&gWz!D~&GZe4Lxf|_9eWav=C%$O(UV!`>B=_X)fBcjR^t>gDQ`kopjUu9?}wU4Tyy_=7T0bw1F1ZzGh(vX4duW{kH~ozLK>@0mPSs*>5r7&wag+p_NE{Tba=kg9#ogWX%^6jv@^E|$I|KvovW}~`L-6!bh4_t7XdEWT!KUI@Dd3cYDs>$@Uh;Bglv2=V9G)=QoZjwZAy*myNjo5*>ba~Q8U?<x0yb6OD4?$;7XN>#;h0jVzPMPW0p&MP9WkRs?3j|2r6z^VN9aD#0G7if=#GSmPt>13BUS#o}FbLB{LU#TC{dXiA6}4@semZSDq;`avFY(bSX?QrN9z$vXx)+s;1}%kkG7Bess8S7q<yoKP_;O#_i{m$Lz=>-acw3$Otngba=f*-h|?C?TQs%tulaV9?sqwd`a{*zi+tTfoR`X@FVjd&o!w4_TsA>HcZHS0cmDLh6MHEVIZ04-$8K=e_RVfSpd7k@p)k=I1R5~G#JG#K3@am{~XjL7DQpx3A2C!tV@a&yx_Gtwr6+%SFtK!U~1#<12ceweWxg}6f{)Z^XnH8(y4@b71>#|m3t%vrK5!K1DZSm9qnuv8Y_9YVVD@i08_gt!4xMo-5Hu;xb|QHhikuG__zO0#dszt3{fJ8`)od9DAy>wD{ttK6+7D$rN*<Zh*pcU)u$=X(}!P)OI*jEJM|o_;#(}uvOZo6Suiv*a;E{V%h%IH?Vc$0Jp;@~3dUTvT5P$#T{gMlvXTknATKu{M;Iy%Sq$z9)9wW$jGDhxWY$qvnfHsqee3|7C<aEvtZr=(`%t&?R$e19PfP8%sT|d0`&))!L5n8h5BLT1f^z9Rrn{b=4))3Edj&t8nyoa70`K>=7p$#LbB3qncCo6uH8YPIw>)^1%s2ijbHos+EXY{mM6dk$$1Kvl%Qqb8(Z3heEGbB>(8voNguVnAO@e2^+_LfqMSm`jL@l~;UzKN*!Y$tVtk${dX63%a!fAk$SQEELB2rG^Chw>noPzoau+*xg>yhVzhlI+<vl)r-ftOa{jjUQ~HO;!4J$`q|0YWECGlU0GE^dPy8wXi%*W+rEN6#-$#nKh6nPbrAW(NI~A@ZoZV{-?Z`*k=MS^RXCU@@mFZ!U7?zD-6<a2-|-KnTme0iwO5p$B~NkLEnQcJUwJ9DNG^^n+`2!lSwuPr?{5;lvpEN74M2_VOD70C{j6`4{w_IKEHzjTg3$`CXvbHKX^t!Q$KJ9Mb*M;5=V<hW~Cuy8~4HOS1Py()xcXL)s3Kd@3Sz-pV?)i<srj3tFL$`)`08u!%{3{JZ6ij9bM-YxqlRYeXbcYXzKNd}o3Jz4v(Ru_evzsIv4pmU4^Qtk*JG$NDvHp~8M83GGNj7ugbK5e5aVlyOF6@f@azX7{YKS%nR&)G1zvEEJDH5;Pu&TO)0caFeRD;mLUhz@md&5FQUvKmJ-q=*ONmhsWz#cmNt9S-ytgLUApG3>HL^p>;J&fWb7loF^9Cs|8qq1s4zF*b&tJFYBi4D>?{+4Z-gIS~f^|;&K%(rHm)(6tA(4)H_ui3V%%d$tQecwVp$K-%dv`WE@Aj{ZwL6PJMCC%gHToBOmYZ)^Ivrhq<JgWZ`bY7?-btT|*bg;6qx`&tzez;ZEGj;Hm6qRSL96E5j~?O_Z~$t!kH~dImgn^^P%j5c@?Ao%ByZb{rCy&!2*Nv<P8<ygi>pW4IqCIIvoU;;$Fd^i2f4Y2`bTr!rxa5{@3B13@#%-hRpe19@c~6qf;{-r7*TY^!u}**Kbnz8f;f*y7u_SC%rSCDAti@!<V#SqR%pSZ7eu(>LPvm2?Gpn>V_ToA|u<1TQsR$q$Nh%VU43UePMZRmaN2p1=vt4brvq?WDTPepMy>$3##z_8e;CAFc-cjPDWpUo#(8ee|K9H;t}c{KZ9eSRCLL^8C})513D`aTKM+i7XhhK;Ps(y;GGmqX3i&x^|N*+9V50rYpNhTpTbJ)KjI4jmI4)mDX%x_TSV~dA0(69*cX1$h6T2LAnQsD;$F2v`kw?4yihD{5^T6PLT==c%tuiJdyfPh~`av-zpGoq-u+y|193VkG*xWn-79bVM15XF$*ZctqACPe>EG*<;p&!c=CdbF&WZHb4fp0hNRXdmX7IHZ;EOuD^6^(ms_m?%d$0@KUOQ;Tb3Re!HPRy`Lk=OGZ0INHCpSvR*M!>m}*<74&BcA)rhE*I@(Y-?xi}`m+vXq*+q%v!!b9Yx<O%PR*6&I#^RZu3Xe3WZLlMW6bYS2QGz_N8lcfwEG+jSMyXvh>yL$@x}7RK#I%>Cj<mG!gXmAZA{*ZHX7*x2^$gUnt?&^S&Ag=GWx5As8$v!@*=MGR%VqmuTTeF#w4U{IRE18S8kekDy>#~)g4&W?V72ydG~V+_tlK6wWSEp7su5Sotuns6z3JAIBTQ+=cqwSB0hVIn%hu7ak|UVo8EB>1xC7Cf#yu?0Z=JO3Hqc&SzKk^OASnZAIe9D^0KhAH(VMoa+KH>E64Ai~xG%lfL|<>u6{tPoo;m=x?nU?uBVjH(0r{cbn(ullCk}XH!A`Mxj~gIOo{DG~nH+Z3I>_<i;Jq_X55@*R=a;}A$5OimU>w5tpe`?U$RkH=&hx)-jv&w1qbKZ4g0l1E)H@Ir>aIL?N#2~XTika>vrb|FO1SM3NW^96$qZfgBX0J@+13XPS1NSu(j_3=5Z<eWj`r4>K9LQj5ur`#<FJ_{t%s`xy_*$zf`%G15env7XhA^_fGaH#GRQLC0;zTW@9EWmRoD>|6=#bm)`XsI@D08OizIq<5m=0+xTz7)C+-6$<7XsrvyQkir7{J5r)eS4Eg_r0HjoJpa7E_+NZZbrM7JsT=ztXL>?<>gB<mUc1L&J1|9^d&sHXijGIKlb4;{*rm8=PFJb=fYBUE2DE>v}#bF~6GBvm!SBJ*yNCbR9YY)~m@DCYe1uSTr<u9+K-(ilH^oDy2n2Hixc&N4mFY`ntZUd)pemrC2*D(yF>PekL#3JcXdxkTJR5al_K(M~JqF4?FWw-|zuJg9Ck+a{rcsDA0$W4b5AUW}zv&4!{Z%`ieq#imRM+zg6A0IQ&Jy&M-jIH6q$A-UF#cvBMBg9Lf{-~b&bO9VVj<}g=Xo=?<dUaNc|xXvW2dZbF4H;YQRhrUgnwTrNZP-q-F8AR-bblEf*cJTUmuLzOBJ%&M62@Y$7PQQhS8J$2?yJa*1j1cf>(bpNwPb4K%*o1<-#Sj|u0@Nu*NS|&#`Ibkup*lLt-8ROl&=){*dm>z@B9kVY+Q2f9r0la3HoukGq1>}&B)r~*+Q4O^{X>`YusG}o5-WgLV6EQo%Iuz)G5AVjIGobKF+Q;plwSlC&vsGRthuzTfH=Z#8?f7L-kRLH&h<2a0?PCx>z0`yt*N9K+voOyCI2(Ceh)M$AfG*N04R<Z-Bb%Ivuy~JF`UJ!R0<kMBkjO<%3=LFk{J;MSm1YY(PvU8Adq}Fc{fd8xz;T;ud)K4NdU`g+BIBFeC*|;lOC>fBM8*Q2fnvymk^HbJVB`JTo?zyEHk%iiAO9ta!5)!QQJ2IE@lUbuWV(^gAroe(PLRGcUh|1oXo_-cyQY)l`VjikYNqGJf4r<Rqb#+HI-ANDOsyGoNi*=2Pr5>p?`jpiTG<(ECNA(X^8DaAfXKmgSyHl|F5WR_ffGC`5GE}bxwM;QUJ!cH<n(+9kKs1=7VawpTH9V_oAh3Tzv<;z~5bo^h3`zO+y|r6g6kx7fZ5SrS>)=6sv#tx?Lha(-?gIRQe0aL~8Kcc5RzFfrXIOJ7rJ~5xUFL7T&KG(kVt9d<-DE{4Zp(HJ<D9QBUO7h|pzM&@ZseX-%{CU*qdbb1z1UC>K3iP*xa9i7ByEKGmwZ)Zyhv_I{}eC6*9K6umK;CN)b!Hj$N<3O1uiBSnrenJ;zwPNCXrf8rP<Z)y#v%+`XX!ff7bCn2T%XCj%WHD%dem?askSVL-+uZ1ecS5f<w2)q<>p7xf6!SCr7z0Sq*hs-i(3RaXb6D?H$v6zq|eg)lfo1iSmeQ2GJ34kFFWa%byDA@b|T3`YFU`ZkSl0o`(+cyD5LYxN;Z*d*-q>%aVCZ52wXB{SM+%4X4FpX?f7W|@2!P*08RVOI5d{%P=F(xgnPDA73!F|q>O9eQf8~o1prL~L}y#3Eb=_Xp|uyqmxa{m8QXGELYnX>j$27Bj2j8_nW(#fSH3Zrp5Gf`@QHBHI<A>%A6%FIO50Db*EOo3kEomMK~7!sR7zB3`T#-olj{P%muotvwy`vx|Vi7u%|J3*GYwNX$jQ>ZoinnhJiq2+zcmGaeM;=9ba$fE6p=Uk$TYS@^TP+L@3qPsW-qnXZ=fe`>tO{X4A4K5gV8K(FxmzXQ}@`xaO^kqmzQKO!!OO#Bu&v76bM-;&-jqTWK-iR>9;04p;F_Y=O76ocp-Vzssav&D5<IN+L33BKjV6d6_71+g~2oYwHMR>0-9GCr<3krtVb)T)`Yi9$p{Aq{T1lK<shuLUe!8X#o_b>x6=7gK&B(*YorBz7yPcoLqpsIBz6ETUQ-v{aPP6!L>5saXlps<b2oTHYh8dcdt(Kjl}M?bupY-6rz<BPxL>>6KXY2=ZdH(KBu;d@3H+e2OUnC-C?DmAMkwWz{K#5MvS34OL5#p7gl4u#u6Zq0L#50;j`EQ4)XnVNzxo<OtVP6v(XCW4eNf>BCl5@<}54X_JlemO&-ph+}3+i8pDv3|V7R}Ssy-!n#vgX}5vipYT&w<&1ObbNZ+_#p%s1x-b18+~WoId#?`%r>jUeS@Sk2XWz^87Dnh?uQC1=Y(oJy%I%^1fRSBgs%-*e#5(Ny#=kLP}an;KXoG;`tvQtx71wERrsFbpC?FP#IVxZV70=l?QGCet?EnC^S&4v!o!;tYBQ$k1G?f{EsY46JR}8&B6x!cFon>Xwo-{B&|~2&2AW|lr_?9}Kib?eh_}$~r`G-FKDF7$ezP<TaTGi6`_egP&s{d*@SOLAew*ru6FEZ(ZjsuUP~L`K4KA0@OP^o9a4$|dP>-dv!o^c|>1$KfhiadlJ3Fg?!|3#YJ`yeoAY%L$FzbNA7k@spj#~0P9iOU1e8~^c+bA%yx+pO7nocriezjdY{;F$S(TkT${*PL1m;QmpFmP714^^RjY!uw-hB=+bQ2=f>W4ufig<BYhgIRSBVXH^V{!tgjnPlk%&Ox`4aIWaL4D}F*7o2Xf<KI##eD3<DUdCWT0m+G`)x4gc;i9TEw7F2ZD_aNoCLxI_IOAv<!TWJ`-Cnjcx%qBaWWu7zOhQj^M?5*8ewsbdXKFZjvR*PoJO==?is1$==x2pG&<T1nhOMH$M|lbGXBh<B7sI@pE(nO0wh1<R5}55KDf+VKXkIRUEdF^HZ#)oT+Ank-UY3a6wJO%vWZs;fk3CcyQi*5rD2Ucfd-54f29>j7SW~;!T8Uf>gUq(IlofJ?e&_Z<K*rB>D0qwx^kk$iWozE)hWEc8F0$)TuZtESF!O{exq!4FIZJCQltx6`KiDw_5CqcNxgw`4gSL^-98}w|>?%>7FASb8mbGk*;cfwSJ*!5(`~o?<B<E*LKI^@ANo6ig`B+2+su_k41z7F;wOW%s`AAeS3NQT=K3Pm0jkA{}MCI|GvQoZ<+PTW+xE&bFBoYbS{AuHCP}o=uZQ!36|78H98f+pomex|aH)iU5NtNQ3=BBi2>)}0Oz`VtS!YU&qydV=ZI^z3%wHBZOx1!i|N(%l^#a=4(`W<v-1z!^h&{pB4gvTAP3i@jmg>vE+-vWYwm;PWmp96B)0?Q?pPRJN;VXu~aOyUMEFK%6|q4~qbE0+l<BXegj{jBsb9guP)B9_=zU3CXTs<jApC%mylU$ti=o5V>5YaUtjfI;5DwXgnMBkrzGI|@}sT8N@1(V6`-)3H1AOp&Ai8eoai3#m!)NlJpQ!(H`zLI|fd13^GsV`G@w4?jGQd%bL&gLbT0p^pXMAE_luvBjnE^giB*@@$V{rJmk<=~Fdo;7j}Yqg4fOu>xx3zwrAO3lmwCIOO(O3?u3h0b<lDQL(D3gGVpiv#z3&>-sJch}pW<Qj7Qu%KNnuP5qi3H#_;y<TouKK)F)Eu<PgZ<6U4uD~wx}(s)fgHwh*|fg1}5L(;*r+FpC6;=$=M<Y^~Vg<PMD=AYx`Nf-G#Ue{4>Y7C}r6XVlvt@28AVb+8yB}!*UEsY%El!m>WqtB5_*>Hf9u)tt3u{#t;{7P991oiTz8U1y(PONy9vh>o081MFsQUKzlaJVo|vLMln0}Q>{t)~sE0wAp94p|arZqh?65{gIM!MQ{)YyFK`Oi9Nxb@#K9>+Q!`Y>xh4-`%z=uH>6!B$@-ddj1$=v`kG?>lc1?mZUiVFebfDX@ki=Jx32wvydm{@5lr^!adGtIJbHHbVv#dT7{q;)w%%FeHj6C<ON?WD5LlvnZG&S+W~~L?#;1W3<bxofQ>acE?oGO^)%u}{O>dPjumUDCE7rEbQGVn;{b!qHt@+viB_EjdM;skH**+05O`9hkihnQXmA24MF>a9j~M?wFa;krr5{FE3YtU%8qkf$;cDt6V2My6%Fh5&fF@ZT#d1~R@XZ%g4%#&^HRf6}Zv8SBbSmEJiiC$&JT)iUGfu58`SlHP2$w&Be#M?io{uISovz{1ZUE&8AGs^Hrly=E`;*+Y>XysfLUx+np}=K(0Plf}<oCK#sez$5-BjkEmS;5u0#ZAKlJsPbYitS!+G=pl`Qs{o>aeW2I{_N;34N?3`x$%03J7ur0^~K%Z+_~+g-?)1{|aJjQ5ehZOhwY0?o%9DyzFyiK+$ksLK)QPC1Kgr&eA^a`?@ZyH+FXG>h=;`Ao9vNv54V%oQeVwye97;49x?qup;bkp<d3a<oeKWza6heHUI!U7V!ny3x?OfO&CsS>9{f~R<5?Xap^#K;n5a8ED4aKy%IO?fM2I`Uo|uvyCPuKWumn-IE+=^>wB+%`%X|D_cnd*jy$EB?Q0-GVu-MMVU`<YTmb05hblwvS-nEB72TRo+ftCvw=H?T`q9X=m_0)xsG$m5`zn;blss(`w^1a_BVQW@_U@G@i<EF0>}3qZqa?SveuUNk*d9C*I^&e3_zZvMx1{C@HWC$`|6%uzZGw0@7`eN9QbWhyM*l#GiL#yfFu^{gWLDoB2)33bHw#t3<tqo&=sRmT+_TcE34+JhT}Xs+1O(o603%B%p#G|xsEo7Sh~ofT({RVWD2Z8|j8tRvZ>bQsZ(uxF&jVl2X2j-P-FSIvQ`?EW0+o=HgP!aMdW&DA!5U~#RCgrMu*Yn<i1$yVvwu~V>|Ux`(Q(RhfmI?()`^N_M&A+q7=#ooz3-1ZP;w5aN=K{R=Iq+X+4Td~s8N#}v*hxP!>-a5#6_rc6U*VEt=1(|A<i|>H`e9Dm1O+kI_5(<d$Gf9n&_q(idV46MkH*ADJGVx4YU3)SeqnQ5@N|9xY&OER^<dLXPO_2{X=P(ESCx17R-jJimbUG{RVl!*kE9RBvPGKrb^uoXL8)>82ub<VFrE)ge%{yHLE07;M&kky~kX`J!P_n_Q;13$&uE-TaA068N}P(unrNP7<W~a=B5@n6By~LXj`=yyOIzm3+ZYhvdYGJ;5eWG$^&*e@QI_%yjP%ou<pj5h6a8<z$vZmEH}P8wn3F#tNLa@gYWlv7;Ab<Y#B7Jzm%LL)+DVwa18<2W`lK2f=`uBDPv|r^n$!7P@-}GLO^5C2)Hqr_(h3)o&+jT25#&Oyk*f+ytD#K{@0#dA?P#WrtR}|{a^SzC=88s0X|U;OPIAeH&DKHt}B-txS0S4@z8dQ^!!JIcZ;(Q>=NKh_<j}KtV<X`LwdS|+~DWv5@7Wqz;YdG92jtUMtz@251xce<5O3ddqkC+>=0eDHYMc9gEAqjnyHS+Ks%}(sF-u@JA?&`JF$5lw7itFZdB(nla^)qVkL#(=m4i&Ie-cl5o_*63Ij#a|7}UOvky!%_ISLplIkMI-M6M-SP>>9EV}Te_wWDHVkak{L~!>oYs`Z@qWw;%9JYdjI+ZH2Q)_+|4SHK^+Whh|;YE({A!M$#k!hL)GuBh%HUnCOnqL;daY)-~#pshtdaQ+jf=-n7HjsxJ1_eM^GZa8-m_lA6<TL?YuD0)f0yITLk0;wa=#`wjKlFXFnxO(Qz5swwIf^JAkM;Q*LjL8&y@)s>tHpfY5nZoEw4tpWF;X)5>43?e_`N<!!UDdo-Zdy8C<58m1IgQYkEU087b8A6u5EG3NQY+a#62ctgx!eU#&RMoP2yYxSl((DySe_Xq?OEWEV6UMPvzriaXSb9iywqEKs)gt2a%VHBIO@|oKQGH6H_qxZ~+60w3;hzDRPv*zS;sU^gDoczEvD6i@|lOS@tIftrRlz`>{b46wGNe8QA7T<&K<vPcg(#z}Y5jD|O<C(r(nLv5iY%Bo$SenwxZR;DTZTP93#_XL`rDU3WI2HxYMo@}NdQ6O?t3`<(f20$>Pvb6S5*WC@}`q|lsY1!+A=eSk%C_=DO8VGX&b5p>c^QDO*IAq@eWH-ZfGwir#`+HT)Yf6*eUs3uhD!b+ANcRXn-@wpSnNtPir1)=;U41nju%UGRl;8N^*dkd&;_kFl4Env>)DKRw%<Y}6L&(^IvKc1rGKED0R7ar=qz!xdJ;g)kolae2F<ZL5vm;iS8_~7`iRCbi}u5G_Sp!}k@atp9*(gMe@jtCC%D2G0!-@A1icA8*J8Vz>IHD>Eg)~u=`!Bt>~Q@DG{JPXy1HIMMfL<2aRmZNLw*3KReP{wHb18u@GYsbC<DjsZlWXaTes{$gPrkiVB2#2p{mU0yoxXAh(ndWQ1v&n1IyQLUy&eizty8+ZlqJpwF%$khFLQJp@ZJIC%^C1*}|5mdMhwDvN^AOJQ?!&&71pov<^eFVOY<%NF&x~DVhpX;j!O+aIlM2P80(P<#rXfH#+sk&W6exnGL=hdpqggHK13r)(IHqVTF<}Z@j>!xxP+LJ9S0Qzv+6)Z@Nc+<yMBnk4az1My7eBUe_VAvqJD)Onh<1!21{2H;#>ePan3s!bi7I~`4ad^JhO+7_EhyRLawbDkJzS-vvP8{W8p0Xc&r1!doQp?D>;_YNOY<=_?!~@HO78)3nRpOwJ5UPZ0hW!*#o`$9`D*axyj+~gLsKAq%0a=N9_;}A*A8gdn7G#D%bkc1(apmM;S7d`mQB{c#dT3rcGW!7_G5MTM`*03xm!hM`EJ^fqhXW5u&nON_+E4aWztRRYTpZq@KGc(EHq4aSY%pQnwim4<mD89&FQNKwF}&c_)vS1tw%^qFoGQe1n1}wSS=nASswF-_@G2!-6o<0PWUOS48!+0r1Mi=U~N(=fyVcb>T;7Ifh&umHkQZzs1(i9c{6Mx<h&5~7KfJufEa&`+^w9#_Kq*)o6wiLz2o)S#fxgHo)p#Wh>Mq43>&q}RVoYmjy#YQg5lZB)l~`28FBQS<&73R&lLxf!ttftc1A*eRd%ZHd44UAKj8l<4dIUOg-%(;`*LHFP=t*V8uc?sOu@7wmfp?~2h8k7={(-nh<clSo)de%U!`H%0??L<r%PL|S;j4LSRWKs@-mSk`4;xgHk*^QM^OY!dx*;a0O$iil}+qFXg1})E|8I-jCq1jfG95g3EG0xnv1VAM|{4)f708dsT=W?br<H=U#%P99#_Gl9diNcHXEa2HkN*;-I~>o6MX7r&P2pBRU{KKHt>1Wy6~UllN4E!9R)TRqKb55alwvJ_ohdW_h06;4|SLIC<U2)<O@WlG`TcZq164|9yh=Sj$ZX9KD^E1$u1a6KsSVop~Z|I05k8pqlBlqnLgrgIsE{#QHmwPh{uAy)(C~>lOZ(*I6}90i`*@amEk3X%T%-pO4uQzOz<oQ(7eMSIM$D&sY17BNj_1@F-pbYIV~3f@8{QPrqb5r%`Ck2rZVURFh5tIPv{g#-NTIoyloJ!OCVy9v=yaqF8GH{?Z>QXT+rtQY5d+aP&z5c^sU$^Ec>jQ&*)<)qaSIO8A;lNkGaVxiU6ULSBt)lJjMviD{`_NJA`9brWg7CBn4!hlhVJey=r*_MO!H0T>iZiz^_UxPY=__SaEh$7sS^Kv&tLFcy;@JYhwRh0booNDG{H~1c*}GLRY#44JuM{#SOop;dvqHc-A%2IP_#ufx_j)6b7cilW?pkx?bUA9Eg)3Yp2XJsR$*Cbmi?a6s*N+0fAsjU8)7S81w`{c5m)A%H^l55f$!=kc`iuxi$UlO!EYjB*Jxd(qGs#4H>`YUo^~mtE2(-u+8u&M6UsdWwBWp2=|@SKWGwT-r-p%Ke;>?Y$j(O>X!gS{9b^y0I|m<VEv@0fpB1Yo$&}+AZvIo(_eG<y^5Xjxnqo+9bMny=w?e|4TcQ4u1JB~f_D{Dr45{>m<s%`kdYKHxcCRo4sJn6ZTWa4Zx?`x=#JfZmIZ=$b$yqL9W~FZZ{VG1n1G`y&tr7JF+LxmwVkouO#7+_cb2FSZHBiUr15(bkQ*k6E&sY0<ti<(Y-L{)%Ia;(@y)ertg0@WO6AwZ6b$+1S|d!GJbJsS^Q<Ksf_A5E5k^b7t@llj?+j+}r_`qC8ky1Znt~91%Zy%3-WXSNHvGu+-L0GEnZdu`eOd~!tZSl;qdsJWP71Up{4E6;Qbfpp2|j8OqwizNbdK~;VH=0W_0PT8k{x<DP+|yhhDmtK`{O7KOgoQ;jV_7fEQWBzJk<gFX}t%<5VJw{g?+1hAml<nzSpD7U=kcoZ&Dv`E)bjR0P2~?&m|5;mq10qn@z}J0C(ODCV>H0f8viXmmf&3$@e?MK)_La2jru?VPFhzttf&(mw<5k@x@m4=fhy6`}`W$#6L(5H!l2B0@iV*!p>BpW%_d8?sR)91ZUI@0i&K!Ju|T3Bg~aV{Zo*-bjucuB!>sfg?<_YP%jsD&jLFk*|f84U3>HH^{iyd;#<gL4Z@joHE*W@@E$npa0iSXZ9AM_zpMJ8H^D^m2HZI+GhC@Z*@qY?7@?CV7q>V*kI^zVX<q$!J^u3W)^V~nJ&grwE<5U4^uEr%g)=;qx%&jQbWPI`@RJrw;|=wXDR>aFxq@-q0=6P~KiaYldTC;vQ6>>j6EwVEPxj1>TbI70Un2U~&lRv&C`sa^1hH_wc*8GzetNJMv~%8THoBRO&L$h&-!(*BbuwtOJ;M1wOI~kuvL-$7)@I+lI*}mR1y<z1A&kpxzVwV}x7un_4PWA1v&LBU<D}D0wEb6HAhv}2X7#=d>Tc)i(mTwDHGs2vw=MuwubL;-USiw&I{L#=Dok?E&GhSNC_Dmb*W!RVDBb_c0CMy1$PSyW6XX=Pce{i`^`JAaL-m$i`m)%zuQZ&>4VG^{+Sx`03)G0v$rc!qnUvSI*BW@9=JRQB_t6N+`2c-{;F!UzhMq7`mAkve>?(qEmc`#OOr3Ql^SdYy`YWn|Kh!61Y<*FRG-9_7P~@ir3V>(dSe;3mpDK)>lFY-SF|G?jRg^p<W(tadA|&D(9rDBI3gHGEo{2L*{S{~zdmSG|RWedq%LlOcA(IbujYJ$ZiCux%EMv)X-sEKKD>3DiSWd(OR;CwqrsYgmTWx|hEDXbTUI*IjiKjCDa_=K1q;At#qSvb2pj5`k{>mqI{aL?oQ7EP!9m9qdU|k}Rs4q;=Pee!R^Q&l_`ue>~(^vS!Ufc;a_2(-qEs%0tT27$mh`U#Y`RdqdIl%Z{I#Pk`TtBTh0lwlF<5y{rBzOoNM{IN=2EEXJ805XK)mjyqX0#{?xE}E(8EXZma1+uqB<iXnI2={sm60Eqm`?C+m!0g|qFy6~A2<l=3Ln{(i_W{^FVALmt}`%WUsP;M{+ZSSFLRGd3x<8_>quQ-`;|BMSYmX_-Br0AM!z*yzv4EAOJ72TA8&j`L@3bP!vf+;Fg&@7_F*kOPQ!(V1x+(uZ6!jepI>H>zrd=VqZzugnt>1#jzp_VU_LIc+wA|aANJOEg_QmX)X@+q{u0IPCqpGxI-d9WD|L1}Q+YC!lYN@@z(QZIFU6qjw>}JO&x7V0m@@P#5aefLGM-zNrv0h2Y}13*R%`&p$N-R%AOJmoaL3#q(%a7!UyW8dOlcqVwp~D2M20>2c}3kZYd4v;+3-uz7opg)@6X4;<|?B>tOZ9I3RXcZg$$g!;`ILF06P!ud<$&HgJ?OWP|>*P0}n~!ANvQ4n{Iz)U)pWBH@x$^={&dwd8>u$c|_534>U~WHdW4oF4Tb9iuoVoDJB?m`^A`wU3zjIwgF2jhQ-&ae)gJ!<8K?^CEtkSge{$rLR{1t3l5J0kdoP`1A@RWY2*`~ppZHR^mJP4(fl#$i!86VoKfG$EHIA(g$5yKd6XgP$>;&dI?|#NpH_hH%cibIs8AdURsfX;I9L!#i3M|$W!SL&)RK55N|;Z>I@KUy;PSkRrAmwoW3oj0V24BI^`62pUb;uK(7T2h4uKk0+izw_uuWrz7<P3@9@P~E##U_;19$}S>4HH#Ju|iWpgJVzYy|&?0&EZ<bn?nJ!{i@`iUl-K(bT+nn8DXD-@Js$NA!Il10lYwjwvk1@;_-cw8}!Rc`BV(E|IbcJl@T<m#r*the%}wCRcN=dRX6wv8>x_r2xFB?6c59Y3rGxgC^|DA_9nT1d@#a-rmtf`RieqjKb`647*+j;E)-h^txC^6iR%UB?t!ifU<vtThB$oe&9G=QQ9gMZsE*6i|(?+rP+^)yezsg`X&1{p8@y0%|I$6TAMHKzg{F3XQBw3MhE&Mv9}mVS~MjWx^@z$uj!RC^k6U{=FqK1)H9>_o7=*Fxa0x<K3(R9`}We;m7@YSws8kQ?3yt=YI8!+5y^StZaDKP;XOBIR3U7Ba2R~c9RS7D2Er-%T7G-EAO0_Ff$ya==>l{6|DlU*`JOuMmGT0;`T1Ib98E9R7O2ixk~y6s+aH7ksD_REYd0TYl{EmeSwm*>@Rh!uqN}`~>EQm8`5+w)o^mKjy!LTt^A7ePLa%hn8BVtR2MSWC5aRQrP@GV#(JW{hKMXOtC~~uqgnMyd)Lj^#_DWRnV^N#5z12;TEt0l1qaG|D%v9eN%*hgT1cKNYN*{_%@llS?^4POf1ulZ#Xs|}jgX|>nqOwdtN+Hqd6H8qmHerCK-RfOcX^f&d*%B*_HEkn6t3r%^vBUh<0^=&eCZL=FY|NO7r>V-iU?D#ryte`uQx{_L8>_J?BPJrKq8zLWjz*2WonhW+PiImlqqKr~!|Z$MIUF8uNjf%FT=wC+7mne^Oar*(C?~StE2a}f>w50(XH`9DyjT`Kt|>R{d@Sc`AU%mvFOum5a4r98XbKux0akGYoueC8J&VF-zJ1Ey)%CcTsPeTC(#Q~mF9zNb18@A5Lt1)(0tS8ZsY+Rwbyd}jdJ!K)*bC9i9w}T?R^o1-i;WVtLm<3JFOgCXhTBAF7|Bi(zm5jEsENSycX6M~nhlIo%O1wxUlvX~s9s#K#lcSSCeg&2^EKA2hUjHU(m*pwjf5Kaa0t}tDA<7?ckP^!J(KjG+Ls-W5e@`ZRTH5<bMq`DKq3kp9>mHBa#MShN<kW**i?LQG@L_D<I8f7LY4F=AUtbDZNjn9QO183D4bQBps#g4$v8XW+r>1C%!rG0u3I0MI2R(wHJkfix$6blPZ{y~migc##A(c7l_aeYZu<Nw3goNbdMj<+1(H7zh<r;nQ2y`7_Sv!YG?tex6)Lqy?4VcdNTb$r&E*8R5%#>G_^7G4uvgoswd%E!$f`?YdQv6LC_@f`dg_UT5HcHbEZ*X~?9QP|IDxZaI!uvb872j2N^`R@vRYY8(|bdb@wI}wRbe3={j`=Tb2KgesxoKWkS-Z&n$aTlZ_&v)H^;8uSrm#3H<-4O@&~d@-fC4*vlDYEyda-$F}`V`aG$&Zj@YS{bwsfzO5ZZm8oOU4Y)w&D&S|d~H#;s+Ghn+9&_XhhE=1>B9$^(Ih+;@i#MCL3xe`Xx(@CilMR~}YkLVU*TAKP5kcE_f4wwfc0XHVqfqnmSzKMmt>qQ4`7;v#TZ9Y%*&uEXcX9~`)ha{&fgIAekAK&=!)g@&I38(p;DXa!o4VB1SvqcAj5@e;Y^J^2THu_H*I`-9Lw}ViM#-)OfXGAcXi6v)7DlU2%L}gELD<(s03ZzNsu#}uOXK3@nSapa!XCA+9MIkQrN;s;VtFUCpiUBgU#4vNe;*~ww_-!Vg&ZxeZEQAxjMKP3vef@8Qp6Oe{5{wFjIf)?G6h)hVeZ-anX6V3hGUFN$uSd~0e;KzQS<6iYir|6vdOCUa5%%&pr2Bxf&RM6fffRW?KBHUiqnC#%<sm;7sxZjWKORoOKJP^IR-nshRvG;nk=G>VfWS5gl3>yj)co>adcfc?7HJ2U@|H7^N^=5oV4@9Q#=T!_(E#f|B#6}{q&y{KLgJ~^aX{X(GPm%a(TP1$1+pQA1yJzyhfEu+Rb2FqhVCVRb9MSHtj^?-X~e&8rg(A(AVl)L&?goXdn}2eVdZ_9<^6}By_+(?$6kQ81ZaZSMi4MaZM0y5qvZtQ!#tdSP^SOB?B3aCm>Rqjc?I%j@{V@Q5Vp%INn2HI_;gHW5%g0l^-iXS3Tp2*F0v{4kQR5#J5hPIku;U=VpJ3RRKlIC6w2{TQshNkmZS_usCibhfTMbnHhGq6P;LC`=%87`lN*W{#IF-z9;JXS9v9c`)-rbgcfXx!!aah-dV+JrFoghBaUsDFrC4i$o5&*-vI(*r#UW}Aq;{J7uJC@lSyY#+CKs5C5v713R`1&B3_6_=<lt5NmDbp1&eC(#^D%Q4^YOB2lGJ69Y*n>5v;vStHL5d0o%EqB)92z0?cUN8w20<IpwJzz+Qrp9?$c#@Pq`3NvrkekNgkreaabYTGE@rSBPaxIRGdI#xz1T%<yWR$N-+fB*|3>)8W$5N0aRomyZ5C(7Ds%7=03n@IYOF7o6hP9DiGyHS2zhx0OvZkCd@ce>mU%47aek(vfcT51t9nOJ}hjCgZ<U6r|U?7q<cy`$u&6X21Qhc<zjpzsT;A;QJ9N@={<`<sbS%h^H*#Z6tA%m<-s&wpdC1u$S#bu)z2;voK)Oj8fl#s(CD+*Gmz?W3pf)P`%cQ%qR^*RLOfy7#HYkzfUug$6fr){yVo%oii!uyK4!)B5vom*6QI3_kk{vlh?E&v!XHW7IZ4U_u;YLJllr`elA>U-bhGWfz`%FNG6m!@`g80=Enf1v+(<iycCFdMG|vFBBLQb(1as*p`K1HgM{!yy!Xau_sIROeFB+FA@eCyktNrgsGT+0_3hQ+KU7%r<f+8>^f3suWVPQPc+NYA57+>)nYn(Ecip?}|a0^-eq7s9cDj^@x`iV@y6FWAbymcS?)!tC}0!jsD>&(eVy`Ux0C;W)qh3-w4y(wC+N=1*+5o0lp8hyhum3s{LWySBXHZ2@=Iqx0-cPmoiC!L@dJQgyGMa^mbXaR9)cxa?~OK>=dlRlx#sj&VI9lvOp1m&N7$aDQgeu|PUOhisaeOczeTzn~jFmJ*;s1cASTik3HW9e-cpGiv+A4ya&<Vr6=a!OMH3oODfNaD|<VqB?87rDpcVNEe)#Yil^Y008!lYWh8CU|8IzlG>OFWv-JCq=ZU-)Z1p=AtdXwDqUhgf)HDiLb@O$mtz1n@|@v$Ez^7o#ARDARc9HAOr(FW(y49$C3gtyw=iWSTV4Q$e`~kqc4!|W;-oX;y~W`z^+CwmS*G(xY3w^FRO<l!d9#mdrlkMl*=XENDp`vv<3Ipp-TFgi{C6Z0`*5Yn1E!CQ7K;=kwU0dw5aNh3aV~U<#j#>Z=~d!wWfP?P%o#wIngRJgsTAzhHXMNE@T{geux%uxSt;h+Rfn|%zS!iG6H8|D>`bOz8@sviTjhqYV@w1W0kbk<=W+J>^F^Fz(@1LTTMoz8TnD?tJ)|?mS%X9rs7RkG)jwkF_rMqiU?TPaU)vu0(mg|!?O#I5y3*UU=!j36z%>aoRX@;X{gcs<aUs>N|#goyK<TcCvJwKJ;XCn7QT%{^H+-=OgQ>)Xz%?M4XEHVG!3eJ?+I$QTD7g2ArIh;ZK)7&BWq{W;p9=y{hTQEP}h#MGaWu{is1lZs;McV9>uJbs<OOQ-KVN2@6Z}of*1_1^+`&^ZN4EG3q=dlDWOu~oI>QXr|`I<#O@fjop31685ymZH6^#Lo!OItoK!j%VnR(kaK+kSW}x?VI&q0$>W<wndL+t~C^?~8_yBRFm)MNUT-OJ6v|?AY*o9?kc(h~S*f8Ii_wa1$nc(CG#L<;rD(rC$2d*@_j#<`jL{%;D`@Fb;@d6ju+>4>F4uD4h%YBMDD6sox_(;&0#O2be+znvGls+pn6~Ed2(4-Qiff^HkS25N^4l{7g&+S^@or`nuIoCUlhBj*V<K8T85qcOv<G|ySEWi`-kTY~o9!f%0aFZuxDdie?@(`%tYOt555t}#TCy+WNZxF#%=-DjgHT@}M&>=Ms0HLRa?#jxB<jl8vYY#Pd0*2)vBb8d8%y_VjnWC(aNM+Cqddq@N`KQ#-#}8eiz#vFZhlxWSM#PLGs-N-a2}y4@*~MjO7(y+A!o_-fwzXt{B@yEV2o-AB?C&BS#B$)%9B#&ZRaf26)jT|oWw4<8$5`qPgMx!v>@ToXSr1&R6ymxJ;_@KKQR-3v<Kzz|q)XUDF1S&E8W+IUwz+zq3F|{FES8{`M0OIL8?$o}kVJ^x<`B$sA?kBb<ltXSI%$DcH5EgzhlR<cSl@+HurO;l5>iiiCI+a?>LYg)KKYma)y)GrE>1o!JD7Nl!%l1CSj0f0_}PE_Byi<sEkjYk+-CNmzXy%T{nKB}fC5N0bme{%RNRG{!0*HIB~u}2ct)#R2bR)<gKD!CVteZdi?Ad&T2CarR>0}@_*ARJ>$|oGb)%Y;_b#+VU)rUrM`%9?EJIE%Ze7>u`|L+{JEUvO-YTs%n{)XxWr|;=oxyS9hvRvIsEV$~t)cCV6ZrPiJrc(CNlr_|b8q?goN21GypO>RM<W9cc8DQ8#8}eZ;HO!aHYIF&8ym#OQ6WA;f*`D8P$g*hoU(FfN_t{B*B9zXp?0V+^YUai|0n|EpKqqwG*DYn_T`L8yAZe1@IK^&h%NxFBGZ|jA(DrXW4}qoU|2U?T}7M*0ikIWGLrOfxV?jldCgkm&CiEsP+HMQ|CSxFQlRbJc*Y^>YNZ&V=y`EOCuWB&xTN-&Kk!(G;7oRuW2he^<U^w~V{(#5R{TJIOl1Im{v?N=RzLZR@rF&OybwA5v)^Uqd%sAgr+m`VRVO8~KV2=1(eem8It<%bO#cO_0Xs>h7&SEl+Zf6^8mpPC9z<2E7DU8yN-eSsb;1C8mGnfNB<qdZEr2wIxJ2Gm=EN#8hl&+RQk?B_Ab!=bauyQF<`dik%2JaC+8@*<Q=})A=|TmN*5!|@KrgL53U$1XW-vjyPxh+PFax=6g>FS|)v*31DQKd&?P0cZOcmv4%pPeX$x0ac;PW!gE)VSr%)J7YJacVXAXy~jGtkICnr1Q}h-_XrUE<HtTqLS!gum~RrwNZ&H=C|A6L&?IV!|5j!^__j+&5y*{a_=2gvP^v6L@*o+0XNv&`BC{*p$(x93hJ2o4^fcT5`a17^Ag1X^<y;(AepFM*8~W`(aeXWk)nL^B|>lA;uzikE0a}OP80FHu~E{sZ!=S7fLk`zo4-L$^-Eye%kCLs0_Mu3rR&Ewg*iae=t%0X6<{kiX3Lh;lwT+2EvkTs#1#afq_s}GQvb3PXyhh3MSF<`#xMLVQVP`UP=bcR+gM)#H&{5FI`PcBqICi@9=_$9~v4EG_`=m#q|#e(YAbekEm26`YpPyt)2d;sM$rfz1Bn9NiHBRx_K9Jq!a!{{sf;+K!ZofUbN@YdtsBpy7~0Noexp{5*chP;i1scHXYO<=R*@g+GXe#<3aYG8sS*Yd98Sq>{vft!c4fg`ggKXPn{GfWUElJ4rnI`_cwdck`rsT>~X>G!N!r>qcX;2G|0%`@rI~&aCo0L)1ME=p!P9jkK4JNQeYn-Tq_N<zCat0-|?$ru__n8NJ<V=l+qrcyu!N0v~LW6AIOz%RFg(D(&A=FXl-4`;3=101com0e<4?Tem=S-HUqFN%}1bTgB<gJkUj~3d*L=n5qSWRC;g*N0Urkv`YC|#WSk_*E7k;^nN_iP<LFJT6dl%@+B~YrxENcQYU7332fs8g7RwA75f!>lW1q=S|IC|XJ9Nq&^X>?^_ISV~W2^5Z=ks8x`S28xW@1>yVTp(;Ag22qxu7<DOOz6i-#lo6Oo<N$<)&r`BVRyG&O<O4V>#+S@=j$z2Z+>a@)_NNFw;RERPmx^C&*J+c=$*dh3?Kc*=s*2;0V7by9?(cMG>f-gj<8dea^GKhI%lZ){tHlotj8cyT`~>*ceoKXX#7FrY)l=DRJ9chUMX6d@<?I!W(}gVRBLiASHwYL$P-KYO=o*vqg}Bn!gO{!C4`{XO3|IN56zug<_dUh#(CkktNN6MClN;jjz9!Eu8Z5HQTOu{4F<oGy<AVNepmZk;sGL?g5Nj%Yl9pp9_+VtfwSLZ91x`CYIp+$NOQ*rAxNol_h=!2FWK2fB+yN)wYC;kZy21?;*+1LQpU_2ET=X{BN>y#07Ly8n@hgdrfbE%^*BM@wy+IhyaZW9>dfe)JHzpDV+ui(39cAOP6FONwI_D0^-Kg3dCd0e_nyQMYvG4zYv1|Vg*$QUk-XOs<0Mrq72k#Bz>uJLJSGJNyoVL)$7b9*|v*!2<-E=%i11n$!u%`F8P5f-{mQg^e_Y2B$Cb*Ng|WJQ&IvnO@eEXkd7?De8r4v>B5u_H#vbJoU5M5)S+I+rBKurK08b-;<tYxIv&LDHNPJIM+v_v<M)XraXnuFzg0uH-2pi>Cg2ZDk3TQxbn|!n_J?s?{dK|e17Z?%MbcpPbH}qX?uw1F97_`T09N#bJ-u8H9Ssabt_GSNNrO===U0(m5X$a+K!Lv?iz43d25!$iRN6)exiZPg8kvI+Pm3bX$t5kKc|4&8PMp8sWs;X+tOK7SKZ(YslH=t=0k~A`00bR^`MAi28EbJhwgr0H-RF5#Y>`-o5c$%R<D`X?u+`dz>|=D1UC4@g+JvZ_AjtROA`|1296CqWwI{bjibOpRDaS1_CKhYnD1njlx86JI-&ndHxz~W;iRPXlSQxc7An_9ottQ3awcy6OM&|JgJqV!J2j5z|rF73sRI^nl<0nS|lNw5;PLjWS;ell-ISh&sD<A+xONF}9KI#_!BkA2D8ZZq10#7zeVPR20b;)m2itO>rx-88o{XLWn6`6H++vIUi({NH-^WQ-}qo&Cv#8Y4Txff(>y2IkfzPcWfwK?piPB>!g@l*VEhdnaD^kc{35ck<WyvTW_?t17xObNw$&GNNDvPdPhyIgyec*pT$$ATnu0X_yxlKr;4c#}aO>|iHkd@@8$1seY-7NRwvqY_MA69de!eRJ!oqY@ftg5f&o9Uo}MS*Vp<t#p@uLae0(DccW5N{=3RDU+I*1EPox2zB-Xd@$27$V{)vSgk152ny$i>5;@!j${GGROqPD+|4>2Pivx@K+4_;7Bs${L;nDr>cvLC&w}@%`eFHY#5QZpO<}+`5?=xd6AawWLHJKX(^Iq|NUH6Ip~TZ>qT~)WZFWf|G(;0MU!}Cn#U|m*cKQmOrGDaQNGHYx3#QFb67?8i?`c0H&$@458Gl)FUbxKze!>n>{`QkFiZDs2Q%a7Ho{gzH4s=BR6*|6Mj1MAXj1}CMMKT7apC^m_D!~Cv*91x)x>!IENr;mJMZjPLFaiKp1Oe_!1OKlA`#4zJ8cK)!yT?KIv*I+Yy7DnCvz8zcAbdqcM5JuAL=xKcU8Jh2Lsi{~1wsXm1rr=3YHwF#htJL2tl(;-l&qw7I;OIIXOz1dl&}0!wDmllPh5Pc@DV9wW;}iFm9#h>yni^9JkEs#N|g{6$Dm~BE+B{#i4+qG8h{c&5T&O!efM*;ZNJj&-C4g>nWl}H^igxlXM~f65^Jp}r6cFolS&&sWhu-p!31-SV2KZw5fO-g^KT6)$%bkvO(K14NQr(rW_f$x9OcdS>iBImy^wb;equ7>loz9B=J6ggXNikfm5~HI?CPf}gvy2xx`Dg<`m?oc%sqE<Z)CfX^w!nS)V2G(tSNSwX7#d{Vnd1Pt2RzrJ2Sc|JB8{>%(<JAGS6u#J6)9XI?*(%lw=!i(ou;-<u(PbTopwROl@heZWJX&BW}BRbJ1x9N|_}@gmc+OTsX0>hJE$Yi28_ly`x^~+r*QnaHNy&&>{L3u{1>zg>`?+R%t#ti<+d-)Rd?@YLjloS%urL)Y^L#Ng4g6kK(Fx;VAc~zArk>dQEdLnm1qG`&FLLoX$nB<3HLu8$O@<zn$&;7iV#7k@0B_Gy4}h9FC*mI@NyCB-aemhlj;QX&yfdEkYX+781=H^?jk%>Y%@EvfP%po4-3}?k|`eFsM)<Obi+@fDlnA4<I~vK#4Fhi12_x<iUal7EBD7Km!I36o^D3iUbA=rU%gg7+^qhz@UKw(St~V2L=luH~=9sfB`sQ@E{T~kPtb51O^cvL<g9n1r0nX0A*qjO`-)Nlm!tk0upfW;NSrR3`h%1kp`5-z!V9<Llj{EAreI>5gaT~T#{|P)_r~R|Loqg*xPm92E$r=bvx#+v~O$W)?5((Q2iJ08~K;L7ecXa<@_w7lTU;_8}e8v|6z{Ec$(<$f2y6QvbLyAGW$UbooF*d=M~pERo8QB&;T9#sWG00bIjPtSHJ7srBCL~*>xgj)1FOe!&+YNrKqw<ZyKLt5vBIR`t)o~cMcLszrWjqxE$ALS!YiBoUO<j48+Y47m>YZE;8q{kXz}$ja;HgZBc6cRqfhmbIAGdL<mGZr*54+@{_HKhApb;L};)ATpDyDcdT=*MBQN7$B4UrN-6KMX7;NF9vYtWT+`Ox_7F{mmC7d}3lpc5%4DJvQ7uYnxsi;ub!{IvUx%!^{95W_*Zh+!s?EJMBZ`!Zu8ShGnWNa4=+NGwG;GL2L`4qQ7zInkS}=RJ{=`XTk`w<<6u&`a0T}Qh5XBZZT1(xE-jAyoCmRn@0mi{RmFN#PjM}!VE7LkJIT$+lXtIQ7V~YFHB<++AGDX_SPLQ$Y##G1lTH*-NalXM<V#BV*G531fg3>Erd9>NUIIe3$VYAQeOY*w-6tQvprMns#+qt1rq(zIwrk*mB$vuUc%r;81*oUI4>DxU07*iZh-yOR_j_c~MroM6XnKq4JOi|*}Buj_&w!~(9XW!>`fAXlB5%zs^c_0fJ-(}Wo=)&Z=ePgVBK1bYcTTjx|M#XgYdWpJwpJUyyxj=YjwmZ;AU&raQ;Vwih5{iI2aA@Xc`1>H?d0-oBX+QvhCMG1*VW3BX0v`;<fiMvf6wqx{B!v!<%}n+R7eZ`#144vBR4(T^03tqAU@XEBoTw8QcMr{RnNuCvAqE;m3ob%M87f*dd~xdemK=X^nv+T46RJVd04ndbuz(=rpbF3ib4zq&D`~Q(y_6lZ0!##ce`?$F63Be2dm&4R>Sj;0PzMeiT%<umgAx=3%|Z@n&;Ut@K=6RheqEFO_ZLJZXmq3VHE7@lwXNoBV9U9XtR}P>ZsUQr%@W%>j|qKwtoWiBuU5ZAr(Gg)THK?vE7kI`U5n@ZI#lJ_CD~Vf{!_ocRxV_y7|yZpm+n!Ma<Wh<HyfMzIm3oL1_B~rAb^5_00|ffV1R*u479NnbzJ3KyzbxA#78v-_+#HF)P^CA2_`IP1V&{Zusq(lI!VP#HffxiGWph8YE0SXR#abKW;@C52QZDM13ka`an$4Zqlhe$BA4!0SNDG=e&d8X*FEG_sv(1mO=0iFrfbnOv`~%Cspaflr=OUddf5&wfU`4=qJx{Q8@BqPa+`la5j2Ea$+{%i&{mybqB$Whk)2e@58l~4Jztv{^Y)UdvOuJP0+EOV1{ip7fCUXuCNx+O;X!hs!4!!M0D=RP2oRzNkw`Qlqrf~>ri9AG^ZJo@vJMz55Se&RjneqRblRCt(fg_9b?@`cxsTbK%cXrr`JVaN>k?mf)3G`1{`ucpa#px_7dg}>r=!h_Nl3CnA^~*|AH{yoo8fgTK8M!J;d}PJz1>gEpcRc-s$fPiqP+haRiudfS*>U+k?(D*+9l?kR&j40;c+_HDvqPsbT}H-5DnM!l4c#`XoyU^gyn6^?T<MO8KF&WEYglCVry3-oqp<V+|gem>UBT1Yfi7fE4dys+tYLGrpoC59xbkKGK#e}t%MVHK8QFFp+u1d9<Cj>_J{R@ta*8w+GloYkbl1+s(y=bEx-GFXmsbMzF+TRGcR7NDP`-8lD|7bmP{`=6(hkoy;CKbrZU!KZ5H>P&FcFd(gAT^!U=^htrA&WbHSDqHJT=q&b2sgw3D{B))rxZvw{tdBwgF`25jyBCzD?`Q=XrGOsS{TUz!k)2QLR73|&{xOvDTOtXcX(k0z3%t5MiIFdmGClewLCqAgD!cSj|j=R%cY4T*-vVN~M?8>;<v^xYqO(NmkU)O>c;KjO-227EGLI;Tl$ZRy~1q+64D{v*%1ji(MrvnO%&aa3|q4l{HTLLENG!*L-Y;aI*<5Z{@Oi<VJpw?;mDe7#@G4Tc$8de|yQh<m1(taU#e3l!3^vs-#ey)m!HWm+PqYTR1GfuO^5lWlfWRMl_o!H0L1@_s%TF~UQU@f};UeU|v7BFlX3c2tq^n7JzB>$XyNY8h#->a{$~#+K1^9L0#3{)!{;bn(MaajCnxO(YEZ1_cUrm7Cj!MF(^26Z0_cTtjW<T$DI!@wRaXozHDFj=xE-m|-6M`E|3iOk3_BV=B&E%TdsyBu|BmcqBe7ZUaQeLl8tz%S)LxVuG_|-tw1!J#w-;9BHTKKj+)N_WQTxb1H3D_Z<zRc5-S;ix!P7^&Y2UZEXHNDZC9E9%ghlNc`Ewy0a~3Z6|4x+7>g1trM4eMsj!#UsG==WvXV`t#~4}$x_y%S|s!Ucf`Dm+ni}7)pNCM%bvQb%WZpit>!lt7@nvur$$~E^E8I5$M~z>(y5nFE;6@fpBmHrIWzpVh|c&?n8vYDGtFX4CxY!fFdppfy?p(*Rl2^PX^<WF+jSYUXeZ9Dzx=#n+1r@S{x9vMA1{j0w{dcFOuoJFrg#`nPiHTEx4&PPWYBXnQ>}!;`oc^KkGBfBB@{u^s6DP!M1*MikGY;Z3b*L1+>7g+%)GAaBnCq)?%PM88Xuh>zP;?$Wy_Zfn`Tni;-E~U9y{u~;9#zQ)`fK;n*<I*&w~L&0`#`eP&v0p`ineSY;Hct7k4oNvVbhjheg7Rr|YqRd`xH>!-#}X><}HsJjVWJ7Kp8Cu{{5>DxRu+ROK)W>=`N4@AGGqVB*0+qyP~HA`up#L?#g)j>4NEid_sFl=`;1qrbhx>A-K0F-QRz*17gT5ZXv6;={4s{yW^du|rlH%=VW+SfJNT(2>+AKcS+eNr88%EO&aiKzX=a90USU5{pF>Lcv0Z3Kpt^1r7&UfS#ekz<4qZ28oj)p)f=bhJ#2>1f6t|#kB^>xG+#BSsbT%6q+0mhz7)%#)BD;#$~9<RUC)QU>t~of+h1<A|w(Z2qeLT2M7zhE&_n44iKb(WR*hgPE=gDaFpWU;6O_T$zi~7c;S&i7a-J!<RUE;2hn5$0R$Ex#TZUqJxU{@aSd~-05N8$sBA0?1qGzo9)+Z1Bcj47#wwu1aSnn&Bp?zInoxuU#U-NA;<0cxv!_EK57fYfMzO~T2$Fy_*l#~jjUf#?VbI1SQLRyOCrJ~+Tu6*qj$|8aohb1@5(yw5kb?4*#d0d5PC*cboQOvW1wn?Bz<ChBLFyK8kW(2;hf6R4sk1~N43K-2I+sg?Q}Iy|f#ZBglv0vugT*otX)shsM0}t`L<EsdU<NpkLx~0YI0f->kP8M&b3ze75v+|17RiGQ2n`6Zp|)|d<kV#OV7bS}UXrpCvnScgsXOVfqv{5enyNAOxe-n9xmPpfY%P`5(K!>PF7r-DW&G-!YcGlzRaBcVn{5RP6%J-qed77q7^>!#|3_6M>G7L-r|b8t)s^97q_2h!H)uREyY*tvCHLZTOoZ%Gnz@{mwMx&EE_FLj1J!(L+x?^NPnlA@n8ZQ{+(`={X}B9?gM%yzaF9etfArIDM-fMp#N8<3UzSw&>ixs#;n&SLpK*B80@ZPC?T%K_xk3Z)%`DWeiZX{9GrQfZeZ*{CC`sxQHr6G<d@v>6-}|w6E+QZo5*NMefn1yok_{C6kz;E^pIl!V`<dnY=jJ~$dM;wFb2>I+GRy|9;KJPPefy1?yNj&M$o=<9_f}mP<CRdT7ML?4!MU3e$j-Vmp)*o}MdNs6Pzru5f{%za75(K!Sn^9gNz-<Os|zE+Aml(1P=)h@xM(m+QAPZV^Bj4x{>96TnfY@arft1SKseVgWEW3U2!_lMd#Vahg#-|oMi*73bZtyjPfkpHZsNwwx@^B?w5ua+8>+LC;#!5U&|JKQlu(tdB?&9K>rtKj4Dm^YppKTPDwf5;l?}5`1EfTR)4}n0d^8>(6>AexWC?U(sgN`t&c_C4L$kq=SXjq#v&m1c?fNL>UXCCBZ(=TGF+W@O;!gCNw*gMnUtPpYWXU?=rU2tSCL>D366K@DqRjbkTYN00Y-PW{@+b6cdV0~AktZ`hOb%RPGq-%qYr8g+;jvaUy;uKw9<yj!r(*j@xk3>*9gMl-FvqbxB^VeAB~7C9+8lLPJ3bRfto+!N+wP{*{@PiEA%SQx4&#9;EM=Ivy9h>Arnb$cHP%ScS2lABmnJ$b^?mbNwAc$F;v6Z!16OEnUZ=v$Maln)u579#4EmUWY$j0e@9i>A>ECnbyB;$|A-T;>kQ6%YLx`>RSpM&4qc1Yn7P3f$L|f<}a=U60Ynpt&PcsN7{q3|nCr)XtTdzb(%a+goU{huXUv(F*BHkq<Q~FKidarip{-(lsuf=PR+<A|lY~_>Ms;*Kpj6?P3&aYwYeN#t{)L)K=d3j1{90rt-D!{nAP;D{TH&1jvoXd7Uk>;4r{HPZFS!?|$wkh!uR8*e9QO8vU%7?8~Cq(@sUi-cG)^=@*2}#$cZCllHn^1Q`Bx+zmBm(-Ww$aoYU+?1%#%WH+vc<v_P0#SxG1s}-1?rG`9r~!i!Piu0;%oXkCMIJ|+;hIiMlUqK4liDKE=ZD2CWxoa9esP-e!Dh{2D`5*S}5nTx?e2)0T_3hes~;CBj~7Y_rS&j1SOcbs0RovAS5msmvPfUE*Z}$Rbf$<3W<~Ga6_?q9v%?(ceFcfKBp7}DngY+7iK^v5<n4L#{G(rNF*>qJ&+S&tU)D8VwWVMMG`wIK0cnU4HkqP41{?oh=k=jmkb$_O9N+-U@X95u^@yW9^e3V@qpYx`7t3AJs=4B_&9_}k3)~UD25U&0*c_{E1<+hf)n!401Ub;uz)pA*MOA40S04`3JYqO>O@OoVaHciGz2lTuZSnX#9;t{QfT0qP{6}Upa}(_DcY!T=L-HcRzo8rqap)>OH|kT*{<g4wlDO<yN0ONiD*u6_Yqk}lf?-0;}$xp%NbF0HCcJxTLXP;T$GqmLv(hmWNKsCZZkvi?$YK6(P$Lc<4F4c+2@iMcWbv_iLEWmKx{>PA{3ew$w8r_uBRe{4VTlqy_%)2&BXTH!$B>o=JM|@Kaj6ZLsRC(&C8vwZ;K1WSW3vi01pr%isCk?gGwyD5Qa#iq&*Y?1SufV@Gv=uD!p=hp#lyV_z4Fn9Tgv0_w@QU4^V-%GuwMN$nsk>J2ns}9v&bHHbJ4RgcYr1n>^B9*Ii}PgeR1UC2QM9SGN4D8A8xP!V*ixv~jWI%H79qY-v-*`M<E)*}Ay=Du54@hit_5-r2OD;RCeb!m=P|_&QnY_2;iDUhXMt_-ME5$ZIoZj4Z$&?B!$%FrZ8#4H%dj&``Y*y`?`#^k4H4ueE-7xj8TLM3ETlAJbge>(-Mc4d#FQQpoGsq_U6axX<x2w=Rj(xVciQVZ61QSvxsmUFScA$yH{GcZxmpCR2Fsd7KOxSZmiA6w^hB4G2;YSovDEYJBbXFO@6HoWDC$lQ*6F&11ZayD<eHA`pn&-k*lVQQX*)=xf<7nKZ8P(h5uKp(VpTg`!+FNSbC4x)9pDg3Yo`CZCiO!gM1?(%-h@WGkkMkOVWH%xF5C&jqE*3<onT6;NgzW-!Ez;I+FEm5~<9`FCeqWqNAy@wUz%ZFx)lqq9x*Y5v^s6eGh&sq)tF8o8p|)2yM<<T}6kj>m{gskElcsjV$aiZ){n#oDgHV4T&LTBU;5vhlUoXB+A_8OcHvVpuE{%`<cw!^U(SwV9{wFbD%(b*sjbH`S$>MdsM8^3Ocjrh{R>%_SM)!iKkq7pWHz7|A2l$7EC;q9|(F+T@Z-7^!DY<2)DZ@2|_8x|{xb>MRv^d0S4eqQ)vfN3%meztqmVl(ucZ!(@UL)_y5slxU*7b8E)UZmrS!?KAfd4~Y;S7?7Anke_v1RK9HN_stPk6W1?W_4Rq>|7KPEe(cJMNnjc)hOD{4D1@ZQ+{CpRy|)`TI^N75h*w}TG?^Y343&7R59T(XyELuRg$qq{tt<A%%AKb$x~RV}GxNI9cpA%Vinr0A-o|Ozj<D^rbYS>OJRJ_QfNpXg8wqV}RB%ji(+vp3Ihjq3Qel<KR$8|HwpsyWu}1B(dnV+n11QD49@dY;!LhA6LlSYxkZ@K8Byp~qObrnAul(7+qdKOQY;`s>Ea^oDq99p|>vt*-Q(dSuYFnb(@&=)1$mw&qMmgWV5T#U?Bhd%7F@|m&hCxyx<Df+@i4BxcnZ_NJG`OHvuh=XsEG8Sd;TwI~tG65XxB+3~LBh?}Bu@%DgQomUPLERYmG(5{gcm;C(!)*EBX)o!Ty&EGDk_u7NF?&XU@i~`3Q!^*BdX@Srob$R5DE<n_zbb5$Y9XRLyBdnLj{M5>rH0Kel-|GRt{?kjp%r6<U9`yN^T>;p>zw>0?Y-^IVVAy2`fXBD(Qew6$?&+Dxk!LjLX6jSDh(ZDkyqF5@l2bw5F(pReG}26##$$0K-5492k>L#Nlu>9?v5|P#@G`Nmh(d<g*wdBu_yh1Pvv?hztw>2mk;80@C03aO{t;lNl<q%MKCBRSv&Wbb?t9fR3wC@N)i4ieJ(}P+4bpeG%2R=`i?(mHep+>CBCcHm>`9a%jhdufP;VgT`^Iezvv9&XKZpdeDsJ)HNBK&Oa)7lC9Y+#-O0)SIx2sa#;`j2ct#Kz)2YFrG{^S84@)KPfr0@`?doK<AcWx1p(DO@+`v}?YohjXw4LIvmh-3VFDtZ*uQ|Qb6nkCwt5{k(z<GkCCz(CjX*kYrlJ;CmF(l8Fp}Q^CaxIQAQ_|4B!5lYYOGRHgJv5bpRTov-%zsVr;+%p3Ly9~_e%=s-)-5Kj3aFt`MR26IU_?Spa26q%58YZfXO~*EuueAk%1DXKLoMzXY?h2?IeNMcgp4!u;s?kh`-8T{>kmvNR%ck${=tfJ~toCdv2mSy@tNZ#d(DxirI0mx<hS4c&&zLO1V*#XcH-5MA=w-wQH~^_3tAs9}q|u(GPEYig0Wg#&)jkAL9%V!XIB<BReML;%cxQkZolMjZ>|BbKy4lay)svQDyp3G6=&#9g+MpSApI7<NsJ;X8<1SMJYTq2MlIgOs{PPOxkGO=Fbh*%^LM}MQ~%!3EZ}?CtHqc+5U}j+@5?duOuU`xMg|OQax4lYxPI&j6}ukoRrJ%K)xduy}~G`-OncAW*4D0cQj%VRFKzJRLRzZ^^Q|UImeD?4iBN^7z*^+skgygygQ=Ywp6l)(DY^)tV>AQhr*Z-%&zYn=)!A;DMa_bq*Mu({)b}$TYdfg=vm^x>i6QSXQ~d)p9QrA2E?K?K$!y7ES9aG^m5$a^lfc+wKJZ+hh$0=;s|35q&6KmrR?cw-To?&l5J8pwuPb?%pEjxxmj2j4-&5Q=v7=4ObpJ<KNLo1u7=+o@U6=J;kZRP8Thjc!NTSN$MzGF!sjBew`3xMS?fOo)_hjgiKKNB<okw2S40WrEMgC1#Z?guMVD6$@bDAJsv0$FkrM`imkt2Jf-tFSkzdT=tyEO1%!VED8A=iSawIj(iivznJ#l|>N~+_)Z1#;i4@>?@BxYm}98%Af$y6c42x59uRSX7RhH<mT$_JU&ZgP4*$+G$oQOB7f9Z1eHA~h|*?}=ynLGA`bp_{{XxXo8g@zdZBgtZ_dKm6qbZ{5oHV(_*)=GX4T+3t@hW`NWI`AW0E(`z6YJ7lfRMxj&*<<u|}46w7XCiV#cHm#ASv_Z;4i8cV{GtGt3n@Pud75SPLpCS$F3xZV0(ruS^rZ13OL90E*o%^e4Y{5HIyC09<lXDCbEb*-t#DHSBzoSUI8+kcykRL$a-SSawCA&Tk1*!RfGp-!9a_inBFVMrrdq=q-0I)Z4b2bW5+7L#<G4zm{e8-H+irk=x08tJuftGO(E(E5_jhg{c5<>v|p*>7W%)3wEmQX@=NW-3u)Mlc-0wJpFfjfw99S4G2?TDGCyR5ryJRstgZlb7l{&N1Ss0>%|a?>6Y>|G#wOj+y)yw5W^I8H<E`IQ47nw0CKUY#`C|D%NHK%*vFrO%tfI8@m<JXmGxn{@w8zY$wtkvoCnbpg2p7LHtRL1s&9*^Wu@GI?kG_O1qgolCPD(N1RIX*d$@jBX_zcs_yTGur93zrjDc2|7NSaGRke4RqA&?XRhy6#|NHF#+!E_h*^?C+Ra74qne4zg?}UtAdu(CR<s1hi7=*1#Zu?M`t>GOJXPnv56+ke4fe5VWxVCFfrCPa+TLSZsmf(b{s)MKos9k*ebn{Af!?C$LhX<wsm0UJj6UJL*nnwf#d&7J|LFAyLuui!`sBbsLQnr=l`h(!{jUzN(f-^8+$|9zY`7Hw0+jdrug82RwOaXq9X6snq;XWrH?Bt)sb(z3^nRqVa=z$4g^Mpj0@t~?Ai7RxMMG8T;4I(6vh6AI?pZ9DXoKMCxLFcqTSD0G7w2Ww^RmHi3vzMg>%FD(sa-rzhpxMxKCTzULKt#?U}1ofZrk{S%K&Gk;pL+^eWN!Whlm`|9u&5z59{wNTPkS!~f~vE4P<GxN;An$-~jy_<n%qKy?9c9VYaTr4uZR0Fs*)9s@|Mj?9O<Ru2$jdZn*upM;$_#K{KU-zi|Fo}KH$azLaz74T6PA&W`{sLrozsCE=-iE0if(+~wVnriYEb2&O&#lz=BDlx~VUBD0qkl7*>LUVKt6FJU*qC{!!-3mVA=d>KpLImTaF%2bYs5lbTq8TRA{tRJbju|ifRLgTW0oU;Sev;R(m<NL`QNgFgpQZ&a>wWa9jYuF*=0f38wNp+~ex=fQ6KMzUa;#U+V-#OO;+mWwRPzgnQ;5X=2@D8v#3x2ONBz~wxyxG-NpHi!h~5bES+5vVRgLe5EP@pv{NE#snFJjtbYOm+kWUYz)HKBoe&!UiBvo>pQ_@khE}E{1&^JpIKj6XaY`cY}7qv_=Jcxpmvl>4wv!q1W+Fe=>@HR0>a3ca7ShfK^dwDpre1-gkMZ0Vtwx41jovlPuHR?3T)EUUql`vA>5==VMs&)dh1m+mM@f(Xu{U1fHarGOO%Ub%r>#-&TiETg_CX*tTpEKMd<Li&>C_0EBt_tl^NqFw{wno`@^L#x(0tBQI$X=aU;O)_CBsnw`X<!Z6%(_^M<*qPv?=k?}J8U+T{pH3`SI+>Dm^cfl2;j%g|Cu@WlHX8~E(V(U<;AW(&NM0aLTLm}Pm~R#dTq^@g`z!WS4~WegW=R<Y6WI9iB^|zPEEAx(%k(JBDa5HHX0s7pcqk$bKOG>@Ljnx@w!UiXr59eUL6A5*k?=^zX?z<UrJ;(Ldvv43pqq9Sp;mG@K3}^_J|h`ljbF@Mdic~gU91zM3Xuf?OJFpFr0KpXO{5ES^$<*Dvb%&W-i*WQfz&Mb9zNRYKq#fz|hMW)%C-T>S>d}*cebJvZQ_(%oTDH-JZw<R>Oblclhv6Fgh{Oyv<?`2o4vp-0~q&7D|z%OW>|k!G7q`E|H>m3gAq6v}&i!v-GoHs~2gJ0tbX8Rp`>;^R?E3k}6fO7y1tYMl|((Xi}kMp(<i@ILvj>faOT!rvqs0hhMz1Fuh<AU>RH~$u6IWj60Ux4@i>i7Fm(OP|c3P_F)7%i@qt&AZFAFJtCS3|K?X3&^X{{y{3lxY9r->MB!ObXVO!Ona%_+orLT}fNK;N`Kdqvq%I~ltakG3|I;Hn0D(Fws~^5Bx7sQo6yv=<RjEB;r`xKzuF^N@Kr3TEl9<@#(i?avsF`syhtBih5H8`#{)YcnbjO(eTHMF?*@x!n+n`;KV_=5Fw(Aa4igbUKZpf*XWD?zDIOpnxO__X89TfbwUo`ho3WX(G%DRImkU*prU}LAed*q>zP(>ESPo{+<%4Eu3;6_u$9Q`{?%W|!lL{X|j`49*3Onr{cX{dgNeG?MN_-9v^<1L)!AN2?*KgaQb71l-c!G5S0o{yzK#q4fxOb2z{AR$$-Tu_pE1O?PijllS5BfOzo=Da}b*0p=&N8IkzpAG%;nGTmaF3ImRzp9@~`2Y*?y%+sKY-9hk1AH3kj5_$<`MXXF)5JEByNd*3p>O_!^8BIlf)QA2G7kUHlSblkZDQk4cMtSy68jorxhgh8qxK<+Cx@*OV=wo+-DGu5inMti$H`VRIOccOUHqR55(B&BtZG${P=7^1jL5oc|LLe8v+${z<IkmX{t_{?7`rvVgawKsKWj~n;Gj_93eQ?8!WA6+OICX2kH`A6iwD?(S^4!JcKQs8Q_RFG<rd=oYMUL73I#A?i4Pq^A;zpT-w2nx{}k(E1izlW7*0p;+yBRac>HOFsZeX1-X-nuNQ=@vQd&C7OVSa1YSdS>_nB5$_-i`Up{(Dgowd{<Xr4qCoqnWzc)(Mo8DD(U1vq(o5;Skp=R`D=jx%j^xRN;_hU(eA=8!3;-1<?}cq<T6Vg(aDjTGkNKIhK5VwdYlYFp{ROUM*6+(&*MFOaEz#^yDh+M85MC%^mvt9ty**MW{6fy<Jm5GsdFXsD`;-HW0?#MjI5`gS&2)r1}16*%7&83dS)-a25e-d})qGoomn-fLCYLRuW<A)CBUgN8eDoHxq(D?~QpdVohfdb8mGR`p%Iou`=_q2y}Q18@UZDFhZ85$u}Hg@z~dU%!^Qb2T(u<`<Fx73{L!QQZCMM#QH8F8=TUwcBc+vE>ZH?vzzo8YqsK$V(!hildcy>2!cZyG|yjst`>^1U6d;z+(F|Nh!4`v9A@T-z9JxW;%Z=L~a0W9j>l<z8|F64q{m<{@)29M^IggYqSFM07FrL8w^bJG7nT*t9r(a(&!rG7B#^OE(-eRC`5TaL?uahZ&FF$<U5Np;QYR-Utn>04kfyA{aO12PpzRB(1s1ia!<QUC>~qdSRzOKtmN9*^zFJg5NC`tVV$Es7eS=B0pHQk0@nI+RS+#02P2^^5u&OodJ^I~iOEf-xf1It8(Tw{aYa-50gcYs(Hx9jtyi=^Ju*J_q#SW)^uNcA#4G2T%p0(9)}v0FK(qi_CbEqOxx*LV1TY|){B1>b2*jR>p8kY)igUK@O}yYa%rROk2oMqWms3F7rEQ%ma6)Hp+gV-d^HzFCcl$%cE#OVyQLfkoD)aM{d0t@Jxu_F?qq=h&R1&eS`G(o9WG05D1*_B-qF978-H~!3Cz_PrmiaCE7TO|eIHrhB=%GiP+;{ZGn%&VJRxsQ>UnH&EmL60g=w)_>CZ{X@vem`PWtCAINmI)RD>26!unS2!s|lGc&`?4<u?5$(XuEy0`90d=WclMyo}3_92$cH07-hi`LA_5GG(Itb7yuRgkDA~93U05M;fb*^dmHE{y)$goQ8x}hKYvfB_sEgs5r^DV`_<AC?$YiNb<S*K6+HUp7io&jWa=HwSUqITsTFC@XeQ<CM;6%<2QXr;rbVFg3WW?QOlVB-$D4_YBqj4m%0gz-Ajwg3NTx#`nOhVO7>(QvsI92dN-cD}2bVEe%B4$F4_`EVTw!>JU@xv7a!8bn2JS@W8psA|)F>1hICf1uMx4)qd0L>r=N;vgP$<~iV|!wqDvUoYIwwMAKsHvqP)iiVnwUHe98T6+P!Y#OYF8L@B`rd#Y7_-PBRdpNQg<D}NthhrAfapO64{C*i-<Lk=95$^jqocHZ3+y?x&(XwJd8Wj(*?8|w~fm=`ZAGtej-%7)Qvr&$6Pe!Uv6%_IUIq^cny}O@GF;Q>o^^N8o1AV)%3#YXRL(fCB^)Mmr%qWh@k;F)igX1IJHg#%O}c2=MX@2eo)4^$|E7$6zu~oJ5G|6UTgOWVF#s8+V0KS9q!7FztbRC;)xYej)|`YqB~fepArzEqmT#n|A=Uk*TnWLMD!#CVguyy)tGX+2`DN^vF1!mMD6U=XaS{Vue4<2wCjQag%Sb=K9w_ZS;kPfdD6q7M8Py!Z~4Khr3CXJ;w*ivE!p=qak^eMmD3*X|L`P0(2Gldd%nf{L)T$B9?Ucil0eW(a(wV9#>D50lh}5o3zwn420jE>Joszn@WaoKHIc<D-H5=gS(LmR?e8{VL4k{N^s_YsI^cj&l#tBGPd_ACJ|-GIfS-&gXKgaq{^!xbdhZz)O6T3z1TcOaukMJ8G=R#Po|bzI?EKw)*kJr<VEgI?FTCa(JhYhl$5KMe3@u~Q5?bg(3ta9#j2RHC=?mW`3wQ7=8_o^E;wlKtPFPdr6&dH@DFUd&ORK&F$?eH$y<=+bG(05C_#@T_+kYOD7Srg;*Wlgl&g^f1@hnLf$R=OkMrpp2KwAlnn&FPA_s_xC$yXbzh<+Qr!;hgAAs+i~Yf6e{wO>lAWN>#^8UZx)?0Hl>&%BdL_T<`?-VP8WISOD4)nvA5k4*~bL5U)%DB2nA+H+ke*IAl?$P3QN9;z|@C*~AR#qw}tLK-TU+IAK?<1YiX5FwQhuPBj=#Rw0Z6`W}c5YQWAC0%Bvl2td9sE{fIu}<|gpK0wTdYQr;4R3i&ZPg0g$T)hA?6oOD!?`j%+R{RY0Ia*KH1}Lr)F7({HW@p~XG!Ooi@J8wpdAlGsE`mLeg(f3A1Fs=kimViC}}llQb(*tYT;t;*sXzDqSDSFv)I*LV6=T2FqP?O`pKW|Waii@k+)3*DSiaS>FgR5xXR1PsjDZ`fgh-H0gOjF2nvhURu7~TB3+3<MRW@}Ir(f)e!D&63Os~E#iOzx-GAwL1$SC2f2Z=my$i(3h&z{`H9Et|tEP{(dej~!-lm0PNFZ$q2<w|9syQiu!q<j$63tncdR&W?Ty>QD%#j+0+`!eKWE-6Rn?{P6_h`D-<>JeTKp0c$^QjIg<YS9!U{KLc)By?`V*X-rZ>4H}C#L53&Ita8UANo57A1lRH-K`$#@min%{*ynKFt(jOmX%G#D<?%lx~(<+%kb6P_fzh__HR8kBTP4#PnGIf9_`Ej5{5vnj{w^UH%%vjq?g*k^{y5#{rSmuza~T36#;?+{<jCD-Uz=<{5wPWwVgZ5Yk|mR4WwOFz|;cNmG+bWe~pWX8jdwsIvBqm-4~J+eQuqXzxRlh1c7vfTzzgA);p<RSu%k%b23@GrF*I9d}))Pz0RWc$=fEgf|`&w1@Jvo9gwh7r!kZeYDW(YSp-E0N%Th>`7mWvQ+`IdLEiH*u(OV-G@*ZOWmUJ@oLm#-0)Nt#o`>ZjC#LdONVSuKW7AGB}&x1WMo$J&fU1!t%$mfXIj-r=z~Spur5wL=*wo&{SUc808((%3T?Fh1dyVo=z|zuae@M$XFBy85>e20D9^V0%LsZ_d%V>gHLxAZ$Y#Mn;)uQPWSv<tBVsoT-}-5}+}vPP<q)7zf3be>J3#AHtS(c;Z81>L4wNd`0{8n*lvoIb^0WQ%ItWIfsJPUlO90Q36S(S|=-h^LQulkgl+by=Px3pO*e5hqW}N>5-T19xU-Yj;FG)Wu1(TkJv78TB1V3FS>cpG%qB@<HjA4K!H;pLTbsU2^!lLn;88voLI?EJN42F}A!4{uO2oVV!`ZEd~P!N0)DZK&XQ0<0JI%jCa-h$)CTNz9k$XY@$ri^>BsMPPt72=tVAeD@=e>gx(FJvdqDze@uH!Z<*v{_-tzQL=}CngOHy7j2!NMF{|OtpFwE{=n-%qu3Gz0Gjah?Q3m7FXrTnp7`omS!czWxv?sO7<S$$UVO>V{mOb7o52(;p}Pzh#O^pHl}(ljR750)lYnvl+<c?qlEcf5opFhVL#)yAgL(&8vH#pPWpz&3fbk^U%&z;)kD)__i<y_wf&ZF&xIJt=)O8N-4n8L6(6cEVNk!U5SGNTpf6V~fWzV9Vdul5b9d$m4$6yQ%{XPb<2U8H8gsvU{?Hf&5uEnE0uC2FYaAX>SVq?ZHk0=D1QaeHJ#H6sZ-nHcf4>uTcHz3W3{^YlZ_UaFuJlkrcR=OlCPdqL1V-lCk(&-DG>|}_67cRr_JfoKQsGT0jwerXn_?(^7K^Q2gV-SM<`K7x`T7fw3Kp3sc?-ysMG=Y94ak9L=uZfVe=uvt`_4B~%46<xLV7Z*Byb4Pu8m~#ztmkgU6_fmqRHXZ7?y%oAmoF8U5qGGNnYgHg?vJ}KtrTh&{||%gO&V8i&Wgi;Ncx~D*g}b(vQgda?0fr#PmPA1yh3PGo&(CD8R_)i=_&_%|<J*sL&{5imkUTYEkrW9IY|P8ICpWTWRl-##2;*0#Stl#mC`Spo#xJ)18JR%WExvnqh70j5b)yV-ZZD-b>!z+AiqQ4WCH|)Auz^JE}&Ik25}(YXY;uD}LO6ifA?I<$ZjHs+A#>pqq6}!t3$v)hx#laLM08q)zXN5}Q1s8se_=)RU@6zXqr2geZnnBWxVq-i7pAe*Xo|EK^-=_SW3Qs-saOT}E^cApmF5+d*wW7-(ghaW#^0L6G|?#gx>yDMs)_BOa8IJNTG8o)l{Sg1SBxW~JKa)BIznhO<vi)LpJwH6p%`5~*Due~v?^bLR4XC6~=yW3du5au8YYGnTw{_83+Qu9hSSoum^5rB1flZ2yB&|2o5LrF@xvx-Ia>nUQBfQJ-n9Y~`8%NsI=8%*6{%F)N4QyQDdw;n#oCRadbR4PBn5Vv%C5;737z#)w~Y3*&i4I$s7MAhlvr-5PS!qFLE;x~Hw0Rmf&y*ViVw<4n#}WsS4esn`z?p>VMXIe{WooYQ>q8A*%AA?UK8o-qmQ=DH1A{_o0l8G14Y;e_DV<)(G8nHxO~7*=^s%moU|)p*h8^{B0VG!SX6cq|w#GaZGavxU}U-kRJ+tPPSzJ*i>D*LJU37PVG*-{y1Q|11NJh%P9_B+cP!za*CEs5;}fN$HMT%zQznRSR92gJi>EM1;Q2dE;w_y#dhi^jF}sZxyfRg@IlW#%E4V?c=L{-%>N+MfUU?u+(lr-yV#tL<4tM1Q105KK8ZP(20U_3yD%VriXH5Xn-)_Tl5IQ|M?;h%&90siYBNrBlNrQgW$e`$%ddWGn<jXumKWMzFY4<mj}VXSdr4+ECN`nH{#xy515a>@rF4E1!m~l{H>JFA*oecY>s?yR6fLbRRCY|r=9XFfw_2_#&!G)_%pU!Zcv9>Vq65ewthsn=SFzSxZh%7dH%kKa*YiNoj2oqQdYY?<I|WzJ7c3HFaX*gd$dc#U9lw}(`u*2vB5lBOW%*-&br_92K&8s>F60rSSvwyizS|Sl`c1|wBXb1={MRJR3*+LpNrU+iy{+jx06?HJK5aN+Wqp%KP~@3tw?=!$@}Zw?DoKyhquTKK2>A`KPwJZZ<uUA(9R()p{>VrHc~|d4Nsu}ZtiQAT(97C@W-LvFCQS`{_SxJ4SNl6jdN>|^XePl<-d<ERwx%JzW<%EHv&ksK$qy%q!Nxpfy=7ez&@wDn>Gmd%ZkpEy}U{AY*K<7?wTQO0M`ObcCiOsEgbC`;Y{F0X}rUv`_$ME+_NR&4Bf0jg|#uUEx6T(Nan41B`!`t%K^kOUHcO2q^q+T-!Ag{83sinHR|22CB}~?L~znXrS%zRaU$!y=&OmFY~toEpsObtjBtg|14-cnLZU>jApgk5mz8dZeCw<MsSz^B{-QC4$Yq#q>gKQTw0_eWS5T!SLY(WCFuF1bVn$<EVDGG=%CCU990ny4P|JHQjugbD93SB;!)JD?064TgmhMUcPKAn4s*9_wIkiX~8@#hN=6~nZ781~f;-h})znQ2o<{GSc#VxwPPV&a%2QO@a|4+WPW9>q5Y$c_d0*9p}$pX(K?kVnmdNJ6F0fXLhgFHa6UP}loJ}{`o5P@mP@u<87f>>y&U4;!t_3^<N>U1fv5$Dp<-5{2P{~p81dwIVi&oxLsLrXnx*DA8;w=U&o&wqkJF68m&N%f=3-$dYZ$)-=T4KMg}QZ@KU(HIZXU96FjP)MOi;X`z9HguVuX#dUHhI@p`;AO6Yvks%FfZ*f-T;iyP8ZB^oNyNC6xk$>6!{f{R&;)8%UpZbuk(EzkG!5G&U@lrKYWS1uB)oCZ5H$m7khH{$BOpe1eO*Cyly6d-Ks600WE{Cwn{HaVb0`}XCs90|FBDX3BjJK@@VC7%Hx$Zr6SP22v4nJ(sy8l+WMWOww6=~pEgVm$6NM-}H_G<uplBxP3ix@IZ1{Zl`Zv=9#$@joV?S3c&U#_o+in6U^^aP?KU!dX*P}P2zkS7Z|0)!`0^rERej8E8zXgV2H4Wr_n`T{r`o054YdG;28Z$=Hx@U7eNi1h{k&A1i?}MlUkb1{73&H3OCpU$QI0#Rzlpjbj1p#4C?O`(zRyv_(5VTtp+GxId{eMYw%C;SL0*6`zh)k>Mz{~rM<i<uF?VHWCW7YEKuQYO8W0n{odiGQvgiU<wf>%)|e*cK2d0-``lFa9x&1hl-<tC%0E+Y4gfi()zUq@Uxas)nOsQ5})5MY4DYutA$1Ax*<QjtgJoh^48K&tQFC;@?yXm05n`6H~iYPM1Kxri=r9VH@$@N)}UB#{}mB}%!1*$M=X`$P!aSs5%)<9)V|$#+M5>o9O^>j?Ttv?zh~%CaId<Cp%2ee&A~x>ug$c~XqAgKCVn`Nf^U#t6viSlhBf1Fmitb!YUid!6JS4fK|v0RIU!biTXEqMZ=n`l;LpLE&~qxl%=<YR;Tau0sA-*7mgn8Iw+K0#CF%Nu)KchQOU*-NH0XC1OqdN(K2M46BfF9@6d1A^+Fbao6hT3lf*7)N42hCb+}9m1_J4s;olj)f?t##ab>6rn{Oz2(1e$hMD;#QkEmAV+NyDkTC=`gst5$BwnU=s{@4fyl5p=FsZAIF5*@m$*JZ%An0tCo<Lq%;a?Bx*z8&!eBQf(c$o#ph{n^Ww5~PDyO^5=Tnq~*mr%!RYq1)e@d-~fzYar(^Th^utTp4Xcr|}4618h4puCN(v#i%M6U^GGM?@kJpjkL+%7!gL95$hhd?zcOcdwn>aMt*A%0_?zn~p=`N&mD>;&TCeZU8M#ueJ;^l0e<_;HPZg5V7G5|L;Q!;zgEy^-%dm*F|tIYJEK8AqLN5e`QRy%9KaySeJV9$KH7@&NFD8lWTPV=TzN3KBGpa*+6lesa}D~<k~&O!<F|_v#VzoTz%DL%mML3>E5Vxg#$6YVb?zG6$%$k+<jE7`C!sn+T)9F#=os(F@GsS%?$2g9$4E@L3%fH{ncT9s*<oK8x;S<9d9<|<{njrWu)FlYX)zPrS{&Fd;((o5EITed<|ENI<{)!uA1i>3(80trwv*~wq|;x-aSgzi;Z3pOP_k*pMgJ=zL+xD-ZJ^o{71X|WJ7FIn&gT8iCQyV{aIQs_~btxq0(el5@xR2qeFKnuy{sl2Twc+KE@c+ay9LO_i!CK?4pJ;mVs;|emdnmV?pc%+cSD`&vgc^;w=E$Y+J@kCmsm;5ZJ{x*bR!eMRDfgE67fCJw7DR`V)q^-fRmsDkP;sCaA<j+qB12ctE7op`NnRCkG8^Sv!+iLS?oqEFObH!jXsNnO!nOx{6!0;1Plt&o-^i&Of0snYaHdQ$%t9xQIsCP=u>Vn{uTSP&->Qr_j-gaH{XX<qbc!JsSkAkhr;MmD{UDtevWwt~^dU7Z-Q!w065rq+R~JNi*5`VF<&aqIfY`>v+db<55a81b&(IFK#+oT*4w^gb;?t_&%0p`q~-W=xX*pM~|0FN+_%|t>9!<90!{!QpSw8J+ivAcNuY;SpJdI2l{vB-vbm^YF`B`N{7!FCLrSqF^!Di*^l(dG>nLtwFXwWg*dhHk|JWDFw}O6A5q&J!olb#L5K$GRkz)1zgzgCj0ds0$xZ8(W2V=f0eR*PP5>CsfrQj3a*PYus#6ur5PSlXxSF$KMi2Zu?d&RQ=ZTdwV|Y6tINs?IL7*ec$bb?IE5#u>s4|NjO0KqLMlx=YPQ;6d{0oT9Mo@*m(JT$gET>p*)yEy3Z<Eor4{8%3AqgMD4R|ks${@OckbQFqN)pa8#}RN9Q&?fa4QVJmL(2Y0Q>j`^BtGxO-PkMWH(!9S((~fib%6(2wk!yu5Ta7Bk`PP*=uMF|^R@p)4=IBezN5QYDv>Q#cw+M+ROevj>V;yveaU)Z@P|pQ$c3*nhgnt$TM#hmMB~KB(7g>{6B|-tX%yjYUrfrXBP!FdFB=m*!RNpz1;W>eaNnzEZTsIFCqNZX#oJ_P3>*}bC8OF}LtvQMYUCE8F{o<KErKxciJ*@gMpOpK!+;6Y;Tyt*km#s<E5Jb2u(*v4T$$yGAN)|vbj2f@Og1E*ACKc{*q8axC%S1~7z-<VVq9nrxXmzU#bPgC#u;fgHu2GSlAG*m{PYB~Yiuks5UqNH=4ib7;Rjg)p0RD-*v5065lxO~g%-Tc-#8ZXdmPIqSR01jP-$E8H}AW6<4+?b+QUmZw#BC>voXK3=JFzNOu2E^GB(df=F;9o;>ovjJ-*khW9R7^gv56(6P%;+X6hQj0T3u_+$#|RHtT_-RyrJGD@>)G&Hm6{IE|S<0mXPWvzpdo!y)}v5SR;v6;&RDRa%PZ+X~tEwNKCKVn2~GqA<4$c!tSA&f&gSbODj;SLf+&=LIZqtC}#z;R0VNe5YYgUI#bN0;D4-@h{v>9O!sg&eP?JSmi<H)>lW>E9ehE(+EC;H}uEND+w~0&`-H&6I<BQ{I$+aX~p*EQtHnZP|;8iB5g?(c~$J_+JOoH?HGP2O*%#Iq3T+_a_oF=Yvj>rc^KuBRLUIyrFafzG3KPV0Sci;(EnN_(kPbNBkO>*Jc>G|#=UV}ypG+~lne!QBU%hHMrw^|)6+5vMyoz(gyYF0jyn<TF{)AZ0sx^ris(!~;C#}qhtz*5T=w<=Lb02Qa~R6c!Luv!y8&(1#X<H7o*)E@2XC`H*cDe$k?sTmc3R*1&$mU>q5^IdZ(+V>iC-Ux>A*$)Xv8Tu<w{*)fI(k1jo6FezyG8bciBx=U)}PMB5#We&S-UyAIw(vmfC|uaqT9p^-;XJH^2f%3-T9zp6xuErLONHxvdzlVfQ4UAqaIgORMva5|-I;6TKF_PAwGldmpuX*RRq)f1rU2_2iZ_9nSKHtkCn~ehd!%MNPy5OGn4>L%bnMo-Bmkjf6)TL5|+#f3QqZ726+cS1Q3Vf5<!sG1baeK}%Ck1gG)gD3d$n-!QZ=VpV69nKn5tVX7P@3aO@@Ofu9|wKfd-8m<Y%W1aQicWoYd2WZUb>jrbNLX@`nsLwM0rxV4l`XostUl3so?G6uKPNPSVZ(X6i_QtZhf&rvR%_A-C(6xe)UZOJ`!Yyr2^auhR1P4{Vf2Kcoitkjh6k5RKUV=WQe#8C-yeJZ^tE=hhj2*Ee3H4YZngah!K#m1W58!m$LXs9tcM49WJsDRp6k~KI72PVU#yqB7?Axo^ni&2`GM2|z(?qPyoZwu>scmLOjUGb?E{rx`o=1muU#V4X=PQ|IT|~BIEt;chuG1O|=Lo)kNwZ!|7dqQ&KJR1L%?advUS@OW5Q7e&a}r@p8%LSYOruGg;ia*PvS8)}UlJ<EXa&k3g-NeF>ua^7P{<(4exrrVm$+ZhAiwR>S3*Y<&k>ei7c7b7qeyY0;{h~mmyD7AFVCbfFX1XTryZnyIxVQUsU|h1HRp(*0xk$kn}c;%9}Jxg1(4Dm)~<V^aR({_bp`Ophat~1sXK)(Zs>WKHF37bT;q+bI7lvJo9a(ein<l{{5-h)_@?4d-;Rdm(`QaG3vddD4Dl35AiQA<Q{t1(mKlYvpNB1QJV(H}Kq?FHm2~@ADBFHX&6U$zgqTDL-rGO~o<;@EXi=p=DQy5vt0umW4X5P<@>H==|KU7$#mmsbe2HJt$ZE2PmPtH2tN@jbD+3I#s5E^zO#IsYrwnhVLFIxXHY#Zl$<z#LUPm||CFmm756f}>B2*<-4WZ}~&sRM#ggP+==(rPgcH53Kjq|QW`JZWEW*^EVzp*$h)-MJ*d{M3r$D3L6<d?pcxa(eqi_+O*XU4b*5*?~6VCuO;xWtRox`?Amu!_aN20$uwYs~&|pK_45F?g6QN{I2vvHRE^Kd3Q+MbGfy<xR7T6R@m|1j-R?0`Ic_j9FShwh7^l#DOT}qiIw|slznrNz|>BE3RK9OKj8=`%4Lm)*unsG{@7O5T)ZF^2{mX{5W72(RLmmojYEk=eSDN2`XIEC{R@E-e99fV?^Wi<hRHYRN)Q)bg|{}DAV}PlX{|}pQqhX%#EO2$jFiasJ@sxovSqCsEuG!*&LiJ`;zJ}jqlxptz#Ttar}@10v>zNZh-Vvl`&I`T)I|LwANVoY=Q`^s|0gm_r9`rEN&DC%28A=8s_9jjUl)UOu$Z6KLX%rFTj%B!dYSWL-#q-+Yy4+C!z&R<}cNvo5+|J?;-TM&aC(*N7zp4c7!5SibJBMm^jFEnU*>ioR)$Q$f2TEsY<xLHe#pY4r3N!%%g)`C|^&AHT|)VGDZhQAt$I1yHV7dlA?yZ6cvb5R2&7vZxjwLgPRyQ$oC%$lWdX&_-IIWOSH$@_aN2u54MXEh3M`atjqZs$w4(Q9o{}+qq2L{5nWB~d-~i7CR%cftXOc-^!QLTraXk6zf4_zoI<-=1TR(;F{sGDAbyqheWA9`06K%G0K&dOFsVth5%N1!X~Kj#A0rs5)mMqLx4YN`U8v*E6}*Ayqa*2P(z8w4nv<ig&nMWb4KW<As6kFYuT*>yENFO~Tn>tX5~DJ_iVHj+>gYs4TNv;sqUU5s@}jeJQwn((Al1s7QFFY~wbN(Rli=WXd&>=$&tkuZiRby*U3p_!GQVl4;_mkX1%};B?VY66=aw%*PtfQ&M;gJAotNEUA=hqeB|2t-6rs_)C`4dI%nTqng_Y7h`9BDRH~Pb65LC(RcC?)Q$|QMgF0!}?*gnn3NS|>P_?80btUH;xV4OMY5SKE}EFsAe3&vbSrjWBBN5p`!-9eur<@8_w7+g0;GTv|1R%qb3RsWl}G|PGcRleL~Css2QT1uaUun=>`+})AK1kYE&3&j2){}J;`9NwjmrQI|QV$W)#h|PX-<UxgbioUVGWam7@Cc>f2n6G^%_&{WayrR)Hs;=+3qi)fW{j5^(N6^#cBwF<fFO8n9?OkzRjRu93C`>-4<Y3VKd8OiO=KKHF8h|T=<P6#i1%1e);HjCnp<i>_yc&}B6~*#^bXY5`ieHIywz^BxgrCe5@=69lORMg)FFCEyj5WM+b3#Bx(VKn*0wZL$*{vo|ja`f2Pj4+^*F599uX4R~slW}$<8)_n;N^sFdv4A)794VBNNPpg_aPkREy;HGDZ^huQ0{okltGp3xBZFCa$%-Tj@ExBQva`Pcr)4X|3&P6IxerdHO?7E<jcZcJo#Z`dA^l+5*#fLT2SI^9lhV))*GXv;Z)+iT682#;R4F^i#_7lkYxTTE#vtVSC93rYzlx96<O9TJ0m}SjZe7R7)tW8d80%k0Mie)@tB+T6gQ$Y{!-DG5;990?i58mgI3+f=Zkbzd@4@7U;QxDIn|lESI;5$dfm_`H2VO{AwVPjer9Xl{xmI`$!^Q&fp^Nc#%Y{T6y@16583H(WK$tFz}PQN=YX@F8j)b2Nhyyu>J-Kfdv7C83UKSOGw;HA!%p`<@66nc>0S|LyEPb3heoy6#k<X5Lt~Dl*>?zN_W59wUZ)7#sDDE)V%!jL5M^kH@ZRAJyxLLty2)XK`2&+wTDTY*?=YfCD;!jQWsX*6ZZ$llk+A)}_sbw}6Etyl>@c6w7kx0NNRAOuU;h%a>qC-Z9?&+_@~;cv#UCRiB%mbAR(TB27EAONA#so6P*%svaXZmeG&#|^%JMX3X9ec^APZO6_?!w5VC~>@!@PxA;OSSJ4V=J>16ULhuw0dJQ$kKxMJWZYvPc?7j%%gx?&{k_$Th_3DL2`!&QsYOI5}G-gh?Ce{X}COprfVjNhgw@K}XW&%(@3Ikb_v}e_<8WqxL`+Df%t@Ury8ZrtDx91(5AfgQzngIywWlu;uVz&*CWj^(dXD-$TS51SJyqye@-*MkpOKUT+>ang!FB1!@2|rawv+O(dbkn?LYO0)OE7&ML%}D5wMMTDlB`43WspYg8z&y{gEGaHLk_X3JGUc^v4|)nK{D(dtk5Tmx@;YHh-jbxwM$96{XW#W1Xl39JQK<ZrF%LU96>n{ot{c&!>t%iD3htHt)1rO;rTKQ6@LQ^4uex^Z@(cm_Z7N_Umc68o9yI@yr#!NpE_Wc|3>I5OtDiJEI4>1}99Vmhw1tFYv?eJWg3JtbObW-j@n)Wva00s`%;G43$lokf@(-%;p%-u+WUvFQ?8*i4~%A6`NEW*?wrQZKvj4jfk6KgF*NW5+2K+$O=9IdlS1u&MEz5-vi`uxD}&X0tUoZy1B+2rXkk86G@l{?e@IOf<ZSxS#$XG0l1@N~ROoU}9h57fQcB!A)B+H7V^HOX(~oW}3jw16k0LG7DckD2A=c;Sj!zTEyb@n1@ABrWQo!dBgk@dPI#o|H19?L`7uqh}cH8fh4)oHujZT&h(-~;5J0Yz(4^@&zK0MI+w6KA(Ng$P0;Ch*Q-g<B!i+Lg%!!KIK~yNUtd@z8Nt#xJXx%NcKn7)yN&Rqqw(D+BnSM_9txd$w93n)rgy<Tn1Ke2QPdtu52Z@P&mpM90%AHi*68m^;1<*gpwcItSC9-1r@&(%0Cr8{nJ88&SRAPc%VOv20|b|!WCcFoYme?Psx#6hebpHet%eLZ(bXh<Ub&tYdFHS_YB9KC_kT~X)W;;u#^c0qn&}PH{}l{jc0X1MsbSJEo!(F(?_=BC01-oe6{Ke8uVe)~0mS|5sl|3rTqcxcK##q2(xv}bKxr~v=*tb=f-J-VU1Gs$Nca+5CNRl}12Lhw-S&n;0_jah7|<>87n5(s2bdipdE^Msa2md`O;+j^cOG^OHzg)$1*@f-AdTV+WGy0hmuVd0=73(G=eO*YwQ~b)=8L_*!dA(4Ae=Hbmkw5}KkLA{bXb&@+AxWVyX{K1)|@XRh8PEWOb=^x?w{q;Y6T8-W?2d~Gho^+sWDK}CVjqCBzLRP5X~JPuAP}map?5=n;+2<@?3VFy{yS=BJmXm$#J!i{NjdKi8k%azPvDx`t6*b3J#|X#hz=G<+yDb6XOk8jE5^G9jj-v65=Wqk_0T_yqL0K(L8u6aTt@Y_?jb2`Urh6n=&Z2weNwY6a-<b+>UjabBci0m(|9z@~{98TupkAp9U`Nid-=@toi}UosqYxL<0!I*P~W7y1Kl>qb_Qw(Hye(>M__L!8UBw3v%~SUExrYaI^S?w{~4uq%;=%*U1}S_QG`Mj<fi!40cdnjvQCsner-}>XwX0cN_(-a61aKc#C^(`S1<M#NR+OCc>2|dE?KwMDS(?Kt8cMJ#$@{oXm>`P``-5$)y~rDgo&OMag^4IPFGyS!AA0kOR=Wx*7^~86bl!+6yR_HJa5r3AW~@E+FdFyH*g~2q&a47@RLrIF4dgnXodxMqI{D8waUUhPFSp_u5bBNtqxS7Ll6>WiNPyd$0l&q-vGr^I6-z5jqx$+%oQgq0cI!mf8i|hlGlq8*?rhrMeDsL|LzTbe~J*^f^h4`~}k_slmf_$p*+c0+=FGEF@;G6zBm5EB#@hMV)j_9buEL5+==5`I4`o&!c>7xO*eCYCKX_k;h(bLGiOc;=PD`W~6CE=ePx2dB3pOd<E8dTnh<x7uZ$(D=w*XH&<xT%1ozTEjNQ+S(1pIQFr<faPl#NwXH>ADDZ1q8UW0bC~sz7*1OiY2{V~dJSrtJ)>c19viyX52IuaNa9Z!DHiKJRh@i^@G#Ow0kV>&8rft-h#1J(Q-N?!VqFj4bzk9p8Zeg{FtoNIlv#_c5GVp>#F21MQ!}`8TWaX)ZfhLGQQsn4QivH#QIaXUXI|zZ*B+$b42;~9hVLyjT%?jCG4E0n?EF#hI`~<x?E!IqW%IBH+tip%>3uyE_7~`VLKN8q7AJD`JzemI-O^9p*S2OpA?Hu?-B#qzT`01Ye$8lXBpSU2=xA_4#GYsR}0Px5!fTXHaw{{MkN|?o>ncQoc$CZXSZBy~oE1IbcPtHXfS;9KR#G9!$;CD4w{*@v8w<6n59`uMjN;zIlkf~~W+$BRw2W56XeOxbHbAdzmyQ3j(qCuLEW&Rw}qVpcoIw+4&4EKhBAKZpV1TPmtR3?3wsWs$dPA&zMCuDjhvydl~r+qG&9&V5ZESYnO3c$mJ9Klk-CoKM6ld&DP8)}!<mdNZI8W*^$8%MV^;KBt^27om-v;an*vx%kq-j%D&T@^jGiMT(5_@!OnJGG1N2ZgHKfI@KP9UgTs9-YZ&a>lN2!YJSEm)NbQalME-Dv(1So%0Z3s<logfzW(nCtt&nCwWh?%66#)2B4w0){<teiaI#6;R0sP-GWh{=;4=m$}m)#kr6dg`Q0UM7PZR7faW0HV5E*UB$C)9RACFwnK7?@fBX~d_Jfk=!9jhRs2)wXIJzHfwU_jlVKU%Ur{vUMgR!+%xU~}X;zC_j5Dg2OQh68DDf3??F|iY@Fw0E9KK_yttkZS?)9BkATVLhIQxoyRn`8qenIy5OM|WV<E&B(F$_tBKLfB(Pok(FL2wI_r8v>p<rf>1zbTpohwjg90WxhLuE)4n8ezzwB!y5~je}`q6BXp1v!`TBedW1oqz2s>mMWBoCRYZXO5)z}5wRP<D%P*@UTt=`RB+|Qt4$;UH#haG;VDj(sb5izSfRR)-bhXR|Y3?Qst^w}cY1l_g-n7~>XHTi6?e(9T+83|V%xz}j0$L7~;5vDStw(v^?g2bV58FWUXGs-LMF!wYj#4WDQzK^b4Jz_SA;TRC>SyoW)GrR>(DeHlTcys81O4l0ans&JM4nTAEg6Y-Gm&*QW;;h^z><3~5Hw~T(v>h0C$Yy#>9WL33wsVn0!j!VH~`K(Pv~_i^D0+84Fq|J-n=x_?rOnJnZ7e^GBHWtN%4P(|C+#B1C_I0hrE;l;1Ksl%RDRt{eq88m2*FyTSoU3;(VY!5<GzaS^Z+sn$TD)B~;wAIPPH-FflUpNfV2~@yLz7v%LDsq^|rDlJlcJIb?)^VD^g_ax-RVfwK6y;5^?fMWsWbbQ&ar){c*Ouf$>xQQS^xJxts?l(*<IIR#s1K={4k0hphZ8r{-1*q)Pie=6FfocFJUyJRhyD9bL|6iJYLbw)J-Jl>qc*E}FGO?KO~c3YB@r;8o^UYyOb18?E`I^jK}X+<0F6&SGH_9&alLFVwe2WGA&i1TG7LpZXj`8bGkXfFeNqT3b95avu^vEeZSoXz=xhh&pZ7B~V+s6+-#U59@f8kVbA_*|^{jYzeti{l!5)Tzx2MwS&U8tUaOR#YS=frCOR8Z{{4`gp37qaJ>d`iIo1P#OfqIs@c{C|!G{<1Q+(V>)rMGAV5^=88v{d+VA@+x2=;2A|ueZfci3o%u_iPvk%9Ys7ZV8T~eNDON>9Q3KxIZzB0dX7eTgIN<&p{K6M-ieC~co85L3q~KmcvPBn1m!Dmra7s3S4q~Np6W~vHn}i}VVW}Duk|D`;zRuvH@GQlr>ZjlODPChRu*OZdI$z}kLI<=UaIBN8$qXER<vOkqagauRR-0)?)A|fCU~qEWu&EJ*P*5GOsd~a>8OHl)Wl>z${&n)*Y$^>wB{)RxF*yg(6g_OVyIT*m?rr6&XBw07r`35vyt}^*bZ33Bh6SCK8|=$Jj^)OxX-Lbtkp+E3JI@NP^GfAVL<07kgYJgP$Ef9J-__^YDV`FVCk8>(<{=)l@Qb!B0%7FCv<<or4(y_%0M(+AybadaXsv^@P3VYYc6CLdCRc6rs{eo<EYOb4!qX=-G!V#v9^ej76_AG2_YzoC(*@!JC-5`qO5TvQ9sjQ?W&#5p(*ttxe2n_3rUUWp)D+hDpw9dBd^(R@B8<V#YF|e>ili8Ibra5vR%lv`8{BTfgEGUxZJ0cAG#p<ut~KNVf4(Zz0nIo8|M3?$2=VBW<}jc*U$E}Ms4PP(YTN8NV~Xiwgw#yFksl5eISKmZr-(15%HsX`V(34v!2wFVW@*0pH7vjuf_&gDB?63-ae#o-K14kPp1p;qZ-uT=p<pq&td|a`%qVtoGl-UnX-_e-wbEMGL8t<-wUFOs$n;DA7xEk{uv_>j@}{)DB@@1kg25}4<fpWP8kW2+F@ypU)J1(dPQYxS9}6h9y2H3Xxv~CnFSDGw6GTR&Pz+iKo1rai{mnaeIFau(NrIGkj2&Bea_ng#1fpsP2ag~MPW~<cI%Uk&<pT%Yi=sooG__pow?m{d@Z1pU?~@JLjjrnNd<Kn)sLO|p)lrX0`L++!Z3}0LMAo$zz%4Q$0ifanq_G1lEFyT1>-a;lLb0eMj3BazC_XxDrmiijAA50Bz)0%r6UTA_p<s!ZghJ81ie*jE^2SwIKFc-K&;~0^Q4_Z6<n0bk$EeDnT}7>t0k^&|@?OaEu{<!yQHEFK09h4Utiq7#kA?YvY?2vkX~>Wj<@>Ne9t@2Fn=Q4HeMr}`Vu1&j4}Ki`F~?vvn|jZb>0GcZfT34lPU=bl^2?FKXHr<($0Ckk_T$?pAm$<=+4M_f7BZ4SwqY)q1mwneX#=8x4C|VH>45Dz9rD9?O^s>7&l7fNA~1`y6m)iWn2eA}?t~>;>>;+$HGFy8!$W5g0$6UQ&~MOWW_x|1Q}RSserLCzz!cb};&|TtdCf0dba+U1gn|oelQxM|=%jfG>G0f{=m)`#S5UkYx~IdxO=!er{Mx^OjY4oDWIy7L4nnTGP9lfVEz%ZXNXOX>6hcOGeTslImtMp@XcK#~=)V@rrak>A=1x>UE66QSmf9h6tw{R)tEf(@!aozRqly=-W&cxOO%g)A6Y`eY;^v9!W?BC;+T#sl!H`o-qx}U+&nUu#!#;Z0GG@PmtGUb{VWGx|EXWV}m^BvL?rj8s+#`G;0q4uRH(bH^IFoXiP>ySPE`zIcCoe23hgCNukH-Wf;6GkxYc%P~ZcOINbV<5!fPxJihd-9=gU&iDx9)|r>wh^^)({kK$@0^!-WcmBl<1cJ0cUu-y@uXyAqt5|xq+L7nbG6j%rcI*V~R7&5A>O_M4dH^?sSy71OKN*(R`At|FWOST@}sB)GSr?e?T|z6AR%=ByM`gU4g-rEzAHQfHcooh)s7)3-_b9qv5I<bUsT_%h-_{Kg357zR*XCL&31-nsuyaNIl~rjN*{r`(lL@uLrMR**?LNv4@Cy3?{iqUWi_NQIude$0<od_o*o64RX=0IuJCT8;B0~veZf6+j{<dfB{Z>@3&dGTiU~pDBw(->jsqxe{VVAmK(U~TUHZ>C<K#6WqrS^esPfOO8T0fM}D&dy|0Y3l&Lk#e5qeCw*iX<bW?<e{2%KCy6#|dx>vzO>!7&6H$}KuOFnvAa_i5oCuHv6z;EK1=pk4hgM5IXPtZ^tb@k!FX-C;j4Hvu=l1<E_!lJKpTcVx4)taKGnuNjbUjx<ID)_?r(Qp5)LAYJKB)VOCFCE9%#ceER39p;{u9TF6l2gTPsJ(!MRD4sAg8Kd#huyl-XbGW3B_*7iQL_Ktv|cb&frLLE{~;OA#8Ckm1fgS|FwwF}DC3dnV%;3n&4OOM*wrtLRu=itYcUm3;ZF2f+acsIa1bOUtx0%xB7HB}3@fF^D4itpi5m?{8^>5@&gE%Pa9jsQT6+$kF*JWMW+0nP%tsHwG?R)rY(bDCW*5@qJBC9G<28kfbYIj@J&gDsf@p2nte}gL!eM+mTG~RP<BURz`+|ij{oAyp3R!j~C+aHyM{E+WEEG8)W>HH=Dsy#av8xbV33w)bz_xBEGg<=V1Adm!UvD&6T=r&rPWcqHUts)~Rp%8*9`SwaC4u7~t?E_fd-IQh(R2~h8mZ1>8*kWjE)3gcy+4s6i6}BkOE9#-k!Gc|>Tml+pVBdR5UUUy^8AK6s_O*oe92Vm!kQ~iX2e+*vi$lx7*3^N$)#EyaQ%#w6Eg=3Q1cW(>G>=8Q+x7vdz095O+2cxPSdVPbPP>CWH175oNMY~+)#TbzO6YBa1Vc{;JP4)N-s5DtuSTo(ffaji7vBD15V-RhTo-;6GDT%Yl6(;CjX{(8b`SQ`tx!YqH>p$P?%?G7n=*{57`Q`a4#Zg-SEF--ECs^#c&OZZNj-JDLF*_9}E^Bm;=%;mKeLIVWhuw9159EFgk$H_3#LXvQ%49xi>uQ>b2HL;Y!qmG6Um4Y~<c@JOeRPysok3KD_l3tJvsBa0Mw1xbAZeXat7#h%o-7OelC85iFpXc8Aoo#1|su2?G%(x9Kqg10fv8WKpy$5rg1hS!*CTg?0)4BqhKqPixRb05y$NN@gLM6LIpFdbexkz&q38`oQ0U5ZyT&y-i-fi2<e^xL-DOvDi|GrvBRUv%DQ_P_;aLGsd@45o%Uq6Q_g*W(wPbLe=1si0YzT%uG4tOn4jc9)!RRz_nI5fIF&XIDldhO(AkdK&#o;;A+bE9(R_V=aQ)Zeg+4ZNhs9^Hoy!}C9iLk)j@cQ*%i?G=eq_|j$bCIq>VsC+-A))c)C0H_mRD|OKE~%{g<vky$ND)Jr6#$0FehJ8(eSP4qeGw2SwswGyK<*p_QpF9jQc<xV!Tg78Nfa9|+gz3WXFP`!^%>^*!1%uNaWsm3O`oi|4rm1G2<=iUMSXsnysRJ25J*N9#44mAvXr4Bc1}P?L-G{@{_pDwMS}O&0fQn=Ze}C99`l5#Zjwrt66x8q-3pCh&eH&sR52F7rfZ`x;B9@Vf6mF~O08+@VPDmAvQooqFR*F5cf!YkkSxCA*dC_AFDF+~Hr~DTUt`pL2<m3hTXRqRZ@Jh=^~ciMEtA!gJe_70VT%quhhQpKo1|Eu3Xc^8S2Z%yS7$J6Z(Js%%6)lP(m&0}GqPsaE?vk&TOk4}D1deOfdoype#!#8J5@PLe<`^eGk2nniFi9YE-YxXx29f)P;p%yv3<0l#L|awt~F>YTa6`nKKn`y%}4)Sk0pny$O2Fs|t<JEsGpo1Yv%h!gXOh>jm5rf!fC`F}=u`HPVg2H_P*EYxZu(qrixI1U#Gke)~B5u-7vey|8_7@Ksv`%AVVc+h17ZTKz=)~6w=tb^~^`Cp#X5-RkjtnK!GI7bj58rAkt#zIqt5il`?{J5no^uS|Tabgn%k)7Be^8FDUh2+&W!AR6gcu?DHhB~s;1^BTR>&B-%lnXl0Q>3Y^OCpjVdWb>42|$~D?svMJ4OKTwIW#_jG&`BG&gzQqX}n{X#rTd<Y@b9h_pY?v&;%G7mxbGn0P$q4f>_jKWP#uZ+WsL{|5mJ?P67;}kuqq0i@+U)_rkJ(q3$D3c6?d^kbVMj^We}uC{A5)7q8F>(aO#?3l<<IBX5LO@`mj8<)yTE^@YYL_0`?|%BdV$d<w&8rFUI0HfsK3Q5xs8jGfcD>(J4u1*ydpiDYQS|FNgpcouFdwI^=jWoyart5ZTpQs=6jM$*2A9+;jfQ*+Ks?%28&e6;48bGuv>f{~n48v6+M+ozMEH`H)sJid{&&jD7kN`Vc)M+{?uufMn>N$NvpYX|Hr4i<e4uzbn_fb0pSez5vI-THp_fQQLk?pMFK_zzG_4nWzL2plrySJ;?auysdKHw8LvD9fj&=f`R1M)@`}vAoRM4zNB@tH|A$o;GQPUyc}0MLrV*cL*q%TlMZ#KO8EO7V1X?jYocH7DT0NdlJMI=KK(I{v9%;e`_@g{|rgsAvzWQ7X`yhm)kH-;Q{Tdo6M#!uCc8GNF=y`8>T+ulZ>+u-|y2O`)NGN<0GCYC2o8J{}L^eyG7%D1^fFoaXJ}fZnx7nYCYd|PCP=TWRL_RVju5dR|C&a0n8yl*Xdc)sk8PCfK_wRL^OZ5h_rC}OOy0amIm_#2Y9a{VvrBPGBxI#23LZ_#>kkGVI`Gnlw6Uhv81z~0#ZGh!NcHRdFT97#Z?HgN(rO0abP6M)%CGRC{2QpQi+jdEL|hAXIMrn*9?Xi)cIB5QFR8Qd7!%*r)nhdXa2&6JXcN)L^Q#+;^?~vCwN^vxVMUPp>vnf3U0Js0#*?jYUJ3+d)#JjC~#l!oHBY9EQc+nrsZ!1`%6Z|F6RJz%I2T{RZR|V)l8a&nnq;(PAWBr%fw*GreiUo15j<Wk1%--EWwYkL50|Pseo;e9ZKNssF|eWanJ+7{~?0ceR#8vNO_qb+#VjHL~Wp{F>*4j*lZU7@ubFR7V^tnxb0|LQL*M7(GzotBZ+a&aJd#dgp8B?>`DYOX*4spfg(btPZ0DUv&j6;4F;uQ>X(igD(R*KqZ0S@G4-@cT814H8DuVzNQ<Ev3bS+7oyVgASy*T}liM;FvR#J;G_-nVzi#@82$ozZO$@AG)knTbX$I1tee_zIG4K|?FbM8AY*e{m-R&oebGKl4%A6MJ<!V&Qn&aeEmAQ3&CY)*8VWdqnNEswZ6eD+FP`CCPL?vMh9<2>!mdmQB2+ui%qTfI~8XAkZs>3xF=!A{Qkr`SX+Fzj8`*_ifTYQNL^&e>QVij;}S1&i_TZI<;Vz2WIg8|b0Jg3rJRUW2gHhXrJAelHM+fS}IiQny9mfK{|na-m+7b?YgE3rK+n|wrt!ikU@oe@s#E|2sF*0Wb|LOS>VNqv+3d+3O%`3$oNpbG);@|k{BDnR5eUamPIv)IA<;V7W?JpW3Xdy~e}ck)~oi368n=9rZka=+<>2D^FA$fj^peMO<??-~!eTaNs(lwiyFC_eX<nyw)cV1U>~q}rBSNiEk51RDib4}3i|r{D&k&~+5R+%guRRF7Al_UK`Grtw8xMdk!1CB$hKV5d22W^h6JzId|fMV{>0yL_@F5#M>Gt*oDjuvBR760tP4e@jiCUzoA<$+Jp>OoU2f4Iw%T01lIrI%GL;sM7m<*P~P1R((Cqewm7_d$1jdGmJe|_iU=p^XtWGd2{sI^qQAsQI+V7KzU{PO1aLuK_Ku%vgOqT)hO~}W~{%iZt`=zCtvOBYrhZYlOhYCn)WC#$57%z1{d<UFCWwnqRTb7h&9&qwhl;*s+A<hh=3TYPC6FsA3m361Z7IoeCep$UCoRt`5Q?eJQ6(#A^&sJ9dy}Vug=n&S?DS#Y)9ZkKi1X|v=J~=JEJCLPf<}Dzm;BJi1G=j|K&_jAon3I_`(3ejw=@7Ll0HC6PJfV8Q!%1B>{Hoq|wuhLLj<|RGF;fPjA@6<Jbc0qY1MIoVFO3;4SumX^%CZmgEHs%0u9~&`K#hzc~@T+HFLEhB$Oi5PM<CZW^#v5RmJ%lkCa63z*9Nm^4WVWijy1--X*rt*Lwfn{NmjAnH~62%?5Hk;{o?nbJD5v747DY0+uJ$CGum-J%t`v^3D10`KDB&eiqDi(m;$MCa90tJUgKmrpVRgmo#0r?w?RXE&e=pTG3Ok@)$_8XyWig<5_&?$?2FQz6ViT$aDqAf`yjAPJQ3HF6=d)tq}LOd(iDfb^kRJXUn8xvfqQC%AU3WzUiu;V-5ZC;$tUfPW?2n!EAtK$As)hRi(`0=JKpP8W<?2vEMBkjpZ`o-jYA@IMU6sCC^AZ##ID1L)r8vvG}>e@PIEy^vFd4T*viUi=0GranA$ydRUrmrqO=dfuLl=pcOWC2f>ps|=z_^U8=Jfe<C#(nFU}$P{5rUK{ttq&Na!0Xg`9=^A_KiaJTMkmUIRNxK?QUd4bhGFu#J>T)GZvCKm%Bjp7&MxiW*F(_tEkK8pR@FpMBf-_gc5j(E6%l<Z_Z)7oW>E>(=U@XuTxF)P0sgwM-S(h70Ab|ZZi}%@~{>b?#ES{7N9i>XYW<flYT5=IoUo!$9=R_V?nU)<hw+Vz_HKaI>1VYWhNof-sGpI*JZr9Qvf)-h|z7$-DY2ngTV~A?Bg<7yE-e04RTgL)OBfo55Zm(=9<EN6lfR-b;9U3((vyI!^TuSQ&ft9`_M+9<LVu2me6fJDnwry21=jXDOnI;;L4u1#VNzDs*DWUzXcorE2(fE!w;@Ln|B-^|;%>p)JxA9c!Hi+~ax<$)mM5;DVi~X!u%>e0fZ`IFWPQ~)j$9X4I%Phc-aWD?K&1;EDgFG&ylx}rU4G<W0up>a7=KTee7Rv=r&W6afR<Pzi(IqvDDNP1xLPWR63`S5V7$^%s<s)4IHVMjFdV{+uM1dOmy$bo{tx4Jwv<Y9Ss-V{&autl-G5~Su5U!9H`)n#=kF-;KuFDfb*c$@_CDgTg0r=*h&5gUtOL*LP_m|B-_Y{OW_3hWjTbNBnJkUOAY@0`{F+b@S;Gkcj#^g$zFF~F9r3#4fM&X8TX*glEOc+-y20+dEvMLsJr<s5if<XX!<fKOUi`UnoUOR}*HG+{t=Ewf+j!hHv_8!J-K)s<_@?|ZdI2a9GyT~jK1pyLxglqf%JP7y3s26#;)lHj{?m6X@NI4G=Hj$*2=fSWM(w{p)Ez^d`M3$2>=*Iw_<VjM+acR$sqc^Nlx;5a4E$hiK9(W5T6>9frFnXO?f?PCgDh_pLe2_wn4NnsO_;}eQW@mNtfE9unHh|3M&1BD}vR;l$rQ&GhfS5m*k$rW;C5B=d_w-!n{q~yaVlGvmK1Df_RcPs{DL@8j)cgyxj{<;en0u#0Ehc&3p+C(eT0*d~uo-M1UVla5^lbzxt{6ft!D5`H>bC%<4s+yJq^6lefW~1foR~3<EdY9Joe9t3f);jrg$W>No9F3-bCGITe8Wa)|2aEU3=S*oWxWFcp=L+{ty6`~PCYq9cd|Ip*H{lb`YTY{?nxT=W9cR7yJzn}5aGEw!cj&^k7odR)C1(4sCbg}P;JdNu)!R~apSzwbK-I1a;~U5NMTX2(M)nJ?D4XU_t+3;Zs!HnC?g5{c~afhgfTF;neL7f-eXc5D%oF%v$KoSm9BKKiZa*v{227)4J3dLL02MTs%5O$I`<dMjO9XYy=bKma4;1B_kUtQS{9XknCdXJ^4Lqrk+i2(XA?LIG(-#cr$-s#^|>mC+N1h?HdtwqH`RPwzh!T=e|NN-9qNkDRqMpq)OO_#gx&UnLE#QeS8+ROjf$+>UHil0%3A$zz5e!Ck&o6h?F<$3Lo3TdSxsh<q_su*PXsSSCrj1>1Ed#(+9U+&@zQ-!iV-}**(w_QffL*iu#euQHEUrgEN`_mjRCC>=+j2V^{;NeO;2Rbb?M~Cv}e#{MQ$Xx^CmAx%t4M@AuQ0|nU_v)mzHRN-*du?(}h|f(I8l?1Qv<DM3MJ<`Bb8JU|wjN5lZ=AU_!qTW<?nFu9*W*H<3cuAe*P(4NAkrW<GBkDWLhdw2~U2@|jFIr@DlDrh{1$b@@<JvkVRr>X!+RS4SMENFRQo;xicrq^4R~PIx%$&*`=PDfJ}T;oH?9Tna?>zM6quR;4Qs&$TJ63)X?WJ5Cd)DBwO&vV!_xU!e^9X}W9G$wm4D4v?oTb+EkBbPD6)h0r}Q31QenzOnz?V<{Dvc4`D^xwBfEd-+D)mEDBpxKv}pVIks<>G2Ad<#wgot)xbnsEI{c{0<HeLm;$3yDfleWfk0s_CGu_%m*Vk@;a2hf24r}mhfPxvmnK)MW%i$B+bJDmf16nhLc;lQNu|j4mJU=MtG^LaC<R*Yl0n#wl{p*hU#2z`bqMPtge5&0CpfD)xVjZ%)b6bDqF`{;56&1Fiz<KF?Vh(=!h_mR-n*WS1d;k^IFA4K_nWXn!F9!E`omqJmN&4zI1i`JKC6!r{x3$1&uMW7|C%sW^9j<$pQrZ@XwbF`+`1{b!frweU(HxVY(E(g8)&W>r7ybBZ`FflZnYNaYp`R_s5TX5IDm^LBW|NZpit|N9nkOkZfg3wa(uHdWV%S8$AdiZaE4~^PbO}K3G{DU@dcu*ne);TX=SmFG{#WZpS&u!s9q9t`60-U9LuVFLTlBFFC(Y<{RYN96L5Cb<Dhr&5hHehzO9@xD8L~NR=ib{!+}7@}~hmGDh+8Cae5}c9^;85Y@TpMz0WoGx<2h{R2JPWTFAf3S@4YNTjk*H*J~ZH~0CN23G(S9eyRgjf{5XCTiKMIcjQ67_KFb=7u&Z(mSKpbMk)sWyb;4p^uk`IwvfLyTUkt1TTkg#t<Ld=)ybm4)DttVAZfaNQ&{Zs6$k{1yd(JhIOG7jONh|9l!PvpbQNSWVWE+*0?<}aQ3P!{9sfX`H)CKXvshUqUq}fI`E}ZT#qdW8TrRn)a*E(rCNO|ZcAKDmyP$A&B)sao@KuG>_FIP`1<DVX%BAipFP-I#OaEN9TEWQ=@dL&8gCnn>Px^*ztYKn#QsKqu8zx4pwaA|8IfZa3KJt4S*dl34XnISc6pkAT2%&f@<;9}^^05_VoC{}-NK1LLh+ixc4O!8MX|c#%xEM(!bsOpSK0BGT>I=-z&IFTSf(6_Ti0Vo2paIXLS;-3!kR&PR78pUgor<*_D?gPdJuHqQz1t^_t<T?_W;#DfXwR^&K|Iyr>-^}!QW$5|M}|n-1VL(Ag}If`;qHK<MAh81s-2m5!Dt=FFOf%H}84v&=w!`YMfZG{$r}#wtg7Op<K(-by>OwjLBoN!M{O`^6_IO$CU@ZyB;(P{Z*v92as2$&7uL2@7a(o!xSqV+_Wx^oPZT$-NcAXVrK*v!N1HLSAZKO+U(-X-uKZTqcqcV>pmx(%}J@>A0zMoR!>h#npGIpBqxM<27<;`^bDR9Sn6P90v0{h&qAHJ^D5q@N75fy+2c3|y+|D$QNu>D#^aTL|FR6L5Frpm1QvEFx0=*7!25;nAaFEAwlaVd4ez$A1trht<VG0>#utn&boTBo0wRIerkpCJjl@c`^4TOrk$vj;c?M>v3^JiLH3eS|@pZ<&$kxlQ05u1xUXr=&9tXnhV3yzrF7#9a#_&&-bb+Pdn?xrGC)Z-WBm35Bdo(!5{Pd_`DK_Of?V^wn1Lx>ugu248NaayuBt8vPHgN4uYp**#Y3x7KY#kI7Cnn*34|E?5Xh5uwoz@MbF?-fC9}h5@#)Ol1luxGHQZ*JjiFF=4i=?H)$EKdDauJuEJ4#pa7*GMOJM~N}7;@6Q^Lw!RUd5svqd)<R`<i_K%rNP}QW|f?VS1eR%K;LqApk$&pt%>hpf;OMDXCvRVg`QB-{ay#Hd=bMCVj5Srsbn>U8oN)Ipq|f;h)u9iIIbp;l_gao_0|gz%Kph1z(vUeGoLLAG^?bW7N>hR;6xyx}(B5W(1UK2PI#HPxDmekaCPsXCyAy?T=OclGqprakes6BZ)^Igl0c&Ev`Y-rbnd`NLAf6P=icw2#s2c{?Kd;gVwZzsxoSR){l!KzqTH0d1KOh7O+)=G4(%wFLM);E~QI6^+<Yvu?qGpBtXwgt1txVixnm3*v|<Uv7TG8?i7q{I~-K&^~`4&b8CQgQr_Vwb%bKu&XTihc0-(V<$T_R5q5B+GYY9#DoUs8DhM{Bo||dJOubcT5$=tK#&97!0KLG&g>eS${+b3GnU5g<ZsX1GGe(`13`spq4UGEq0wsC7Lt>24nd=K78WJ4gAc~IJqM<VQUv?uUlpx>FS1S-^`l*4_#Cdur!Df{*35Pd@wiA@`I?ZeRa8@zV=5R@sVn5>toeet39z}SHaA`0IuI-J#6wbN?SfVwaa<$UI9xd*51ywd+m>Zq&&;9BlL&kk9*lTWu+%37mJ8BV~LtON%<<>nw#|V&D!qRjqs=XqSq?R*-Ss-x^==3u)t@DNUGLp4;_mwGjO}C*Zlq7t$y(j`ETV!EvuSML^GjVXmXLoh_Fs7gzCxiK*Ae-N3EnC^tez)8uSSy-UAx*8}fj9df$9lSeX+2-^1c^MR8v?VvR>Cj~Xrov`-Q8;AUhw<^LEV4#R{M1CKN$1P>!<FXs-eil8uyZgenAW!!J}ir1<omLFkly?idn(!!kyCFE49u7U`mK=kCri~{H#Z1Owaf-d(IL_i7B!ITYi$cp&R_9s0VBn)_!^K`=WN1yMa97Pe3niM)Ff~i9?UR?W465WC$|b#EV-?0(}Pc<DRT)usCVpC^B=a6nejjLMfEKn}Q6A$p*8Kl#52CO6(BBKIcIVNqOuOEiVok*m_g^$52(h30m1zbo<Rqo9zPzWV+0tSy*t4nA`?B>4EacT9IJy57ME=($`;~`#Y2L%gavYA$oTM-wG-fyM>jB!}&{oGQD)K;+PT7-nn2+7bcBLKK^vXKUwU~>n#2&askE-(Owr6RRi8R48iGpioi5vU70IF;KS;v5U;r~U&+Us(Qr215=^k>t|4?P%p+^z50I5dqC50F)2!b=;(!tBF$msCWF7;jySJt<rXf^$yGV-<*uJIUv{zMv=^h#&nIExothVPA8FzKVG>Vh+-ypuQUyWVTDwz5_XAMzA55Te26}gmI(G}HiN=xj;=udIb*t6#&5|E1bR%(4vlqEAY(}|3}uw>F~XOS4oMrRe&zLJ_QK)#`0g%cL}YkDkk76Wzr<LD4F9Z!6)k{RB`Bxa}&A$4{6FK2S&wO?-p1t0BE!#HU|j9NpH3duN&D5cZ}@a1zUWhpXrG}#u%V!tGjL^Vu_W<sXp(F|GZM+)4RCpRIn+yNq&3BRsp#3KH<Yy%5wt3_7)>k!2-PT}er68Qm@g-lNo(JrgHS*po(#IpL^`UZDbLM~C|e_IQqh7dB|fCWHFOv8Nb+gEXOeepV0^TgJ3r`g&5|0B<juI?37nk~HThbwIg<)m{B(civE*|QHg^$z>5loVlcVZ)q*3oZevBRby!dNQIfYN;i0PzWBIDLx~|4RP{lpy3O*U!YO4MDylQCn7ujKanGOgXx3!A^!J_4QC~XmxmY9d{p#0(Mk!HGL4BDK2)wpjKKvg{%keuq%XCYqu6ulAe%gf+pC^=1Vy*ql-JPEGW?rwyJ8wxeY0wnO;Yqo80<=dOzX*b8=5(5PbxN8G8>%_K+#lPo{5vt7WUll&;piXR56nqa!6MOo>8Uo&-^trqE;)@MjZp!g9RcXl%JwUl+a5WfgWczq&d+rYomurF9NoJJTZ>Mpt$snd;Xs>57z&8NLU-uop2Q5ibxg7Q$fD`^3Yf<$7;n}-h_SIIvsFaog01%D``0_UmAXDyu26N9}iTyQImU_2oq<%J++S`XAwEp`nt54nh3MI$7fQ}$fXTKuJfaapikdwc~zRO124;}AhoY7aW;Y(uDiZHD&)h6N!=D|wyaDY0wn&vQY!2<z04}%UW7gF(aodqK+`(#0q6xqvcmWgr7jP-ej_uKz~G_3bHyRW_JX*Jhh8A;CN?&!EQnM8eXa{iq~;!?;W>*k0%k~2-np`0gw<>wfs<J&BD0D75R|@;=~d^f!uDw#W%vo-pA6Y|T8fd~r1&9yZ1~&&O#)ON<+9$q^T{DP8Vmw@Wk_A}=7_@K-yey?Ee|+k95Zsdn8f7AMe3wk%Se4vFiJIPLc^Wn1bcQE1>G+D!JF1`pp4jUOuCPz<Q&#xqX%f?Rhmf>C<+9991B>}Xna$rwV)Vwy$fuak4*`4V9ucCkGy2M#rL`gIvlO=@(GF1Q}9u(sNk^ph%#CY(OOm~vinfdJ}8LDsS&3`&um~Y-?b3tIhugUQTPMj$G@U<Fz@$DkU{C&6sTrZQb5IPbV}IqO%A8=Al5FyZyxjf{&zyiAZWx<!wlcruldOEq?12W0t=Kf?)FE=cA!fd=!uX;0VL*2U_IyOglqcAWxs;Cg|Ut1gaUj*F1;hE3s^auxlquIDgikzNIeXzTX(2(zi8%Nh@y8qkOx(SBwDh_QaDQ9M%K-=(J>iR(91zB3JBON7^;EU`(Uw!f>T@h2%Xg-^Ia@{ZCl-W`EXA%n+9AUgVTcVSJ0oj;gS`A{zTwu7~?sxKWGDKTl}%-^6L|gt6!>5aRt1;(1*ocWd;LvOV}`Hu6R((5y5!YZ+VGG1dQf>f-DNRt>^l;orLS%(B`nfKZZ78Hm`iu)*2K4JZ^2DrYhjM`6j8PNkr9S3dqKH*Nv!Qf!x&qJS-!RBT14OTFpVA{x{^kZk*Uxm00O&dX<fPXHJwvueoVTX!yrXfM7{z6mHt@mFQE_qQou>i2?9rw1UEtq<|AlH{c&;n|Y1GZ#LZcyxoaV5ov;OE5$qvM9!+mm7aCiPt2DM)Ml5UEg0U(mw26joUcf~p+x865P_oqq)%(-Ij=GaLHm}oz66uD=ygjDy&Jkwwc~_oE59tNXsKE)%J&zljTUE>Z*hLC3PUfOVj-P=#0B7ecL(iz(y{27-GYvUCHdlbYl&<<($S_}&%bY()@sn8Ur<6&993My$Mb8RKv2dpjv9umsgiSWHR9h*fIe0%DEh7sNoVQIo1SSaTTs#?po{KOeieF2+)E*~hSCO?Y#LF}m%*z_D_a>n`rH~sa_IAf3RAQGgKv!f`nwF*B(ZGWB`H9GpD`TCivEJUjOTz1_yaF(6}Wnxl`9+{L&LXgZrTB32%ZyD!@Ya8I+HAj&L~e7AV$ms!G6Rh^sH%wJ$fZ<MRpxq6Uuv|)#?Z@lH+Q+os+21!i{+tN@9@y5>PLE3H{e31y<$v2rDB}?G?E`tNy!q($UvR+g&`=DZr=;E0N5ZO9$;?6a)gE3z4KWbn)7j%9clC{K^!~ji)qBPw3y62Ks)p!51o3wNybVqIo6u@$1!Eyk28kc6}Jyq1us?X53QhsJlFGpim4~GZA$q$*yPk0)zXe0Qkcp=jM$x<ON`kGoT6NI<rMYy-`*31(-08Xe9FLi1W%#Duux=NYwRBgdrz<sg7E7w^Gq|uRy3_Ga9SV5(S``>2d>hCu-W&)yx(i(i#1KJM_pZRTHInkgzq~YBA+S1c4RFoC%~@`~dJ6y(OM{VWsyoaIF~u!3x<dVwXMr*b{$v&*5m~U5cXAZirl>dE$-&#TURNL~L@>Sroco=E2UheH*jZ$$SC@61Iu9E<tFgv=3|$@logu4AKTKg(Ki4AIx-Eci8o<zX_<pp}ki{#<Tcq{NwxHNDBeLp)d{uO}QUQJX2|pi6(I;yURvV2S@S#^{QIu5K=7}Z(Gc1r#^-=j&rv;fV~G!0c^oe^VSAqR1rmhTP-Ln4$ID+f1kXDB^i@cvW&bothtD1I3~)le0!;h@o{&T9=#c};W8+k{_78wm8$#F<-NEY-{dyrMQ&EYAj<77^+Hc}#>kQvxf(&pcPNgb+Zk77W0V1pOC-faE$Q$A`s#)Kg!n#B-7p}^DurxpO)?%X((?O<Q53rmKx@)r#Aeg-v6AH#L7h|M`$W=B4kGXjJQ>DG#r3y-gnI77E|lUOPb!9n@>4=&iI>WeZ^voz+)qADH!0C*fe9*w2S1&6RZ(WJ0<2~JLk4Z=A2t-B1ysNc<q72(V7!>F`q{+Cl!G1aypAn8HvFVPY%5|=#rqU1Qcw%D{KTCGRF@x1d#eh42A}xzjCjz(ePHe_peCf|MbwIp4Iz;GngVVd)hK5xrv%bGWRC9N^j=TGev<S{(0EZ#QS_$0{ul&J5&)x>K>+RGvsxVryTV4%B^c;vXZ_Kvy$KZ(IrtGPjb&A5dMug3r!IX2bY9QLhtS8bfU8l<&9_z{wf``C{MxKtYINXaphWO6PvLxM0tm>){xdN+buUyLyGXB;u&mo5IXO4kz>BuN-K#S$<!m3!^kro%g0EaTVg9gc{DP2B#RZYD^A!V7-q^wgeQfB4H~Xhz2xCsLESFyl`Nt{l+;gB~qw1TBKFWEg>c~*w5$+r_?9;>SL`dg#^M<*B9i;%?IP}~V%FoaJzE|D{$W@C-Ff|U5Ze2P#>Bx&j7HA6P`l*0&?~GPJIEM57V@o4c(*Wvi3EF73JDi$8P49M-dk{l|Pq)$E@Bvj;-y+?kEZ?5^ydfP3BG==}Gc$-1Y!GQ@8!Dm>8d~f((i9cWp57M{lE$Wcq)xUAjV@IGZWWVW%fZ<1X}Q*c8%%LcoY6U+VCNX=lrMsg%2%7dp-`!<V01moJLlQOb=Yy04ds{+K>A<9lUlUe3($0Q3>M~!1{G9VZ+00j!qt~QXu2xfCUUp}0RS{Ylw^*|cX|ZjX~s15#+QDs7}F$k3`VuqidOSp#8FC~)Ps6x@-YOB`g}|gh%?r2Kg&l>>gQn7%_G?tl2-0$o%TC>VGFFTgpNlcAI9Kpzvq4l%1Y9Z=>`M{`<6q(xrs^<HyEwKawODWm-POX`xjb4?rX_+chk<+pxs?!H!@4)i&9B!9y&8pkBIBJ%kuL8E?*5hQi1EpK*b|*9V(fiOLqU<%kO9oF~L)lxR73zWe^dPD(n9W%9EB5Cfi}@IsL}X1LoHrmO51vFtqI4T@txW7z0M|q%b4ZQlUr&tP-*sJYCBevP6?kEEVwJ0^qF-RkiugQ&UbCt!#w;YIzgcz8|r(jE4CtdH`t?I$d2~lbt^be%P2k-7%Q!cse}#xvX=~s5=3JuUJ%mjy6Nn{b7fgboKl@XjH~+1)zQ}*`&*?w~a`s4_)ZcYfjagxy#?PY{IWATpbtTb6Wc1SZp1{y)fLP-gpT56sLGo=uuv%-`hRv5i~JQi0$HoM%sDxt0{pPr~)Cqyw5Y@3xxPCbv+bQrlA8ohNGs-f;?BF^m$z!UfdHc(KNTL@5U7h9fYk&?Cwr<$AKyMa;|niCY2Y_>JV67Od4KvgRZjXkEOjQ*w>Plx)>4z<4CG7GbLt1Crel9%(m(@e=269R#St^JrPvFugUURz=fKzh77Q$kJtKqBm7iIuo%hmtv7Uf$=hbamI>Hk;O*z9ERB@!UY^=Vt=2Gks6|m|LQz!-s0Bn54b$I#;kPJTQns<k#cLZesw*kC!qiF0#t55=2n^YnO#{F~cAR7Tqv<vMRv8pAiC1%|dNaCTv$p>UDVBwK@E1jZhiz;J13SlfA3S;$V73A*K<199_fh_o18ylWww6!WfHkp#{VPu&nYWp6r7>tI@+8}BeJA*}@-)PV;uxZxM`fr{-x+6=8|-57WntS_^1?1e(%4t@ossB}t7+N>VX%e(LGk~vP_lf11}Z;2@)7a*f!77c%EmMGu^lbB;0D<G7nNxs58K9YYB@ly3ej{*r0oeaL~vlX^QHuXl(G96Liv|wx9lzrsj&dUL0P8y0AXq%fEjqHYH^0{lFO!vs1ObvKnmiDyKVMeJjUMHbKl);y1xH{Gs!`dIcvF*)`D_>bd9oy<sMbSI=OH{Ffot;$f@$PfL(><TB$C~F+QSHC?{UDjM&2e@|K}(d6t4FArgz<#6`r+?3|8Jk&loa_CzzsEud0gu1e6RF4uNuVqMLcs$>yn;sZx2!r&Ag;^n74c*eQ0$@l$`5k9emXd-$TevNA=Svoyg0t|4l`2!R0)17cKhZfsPQ_6Gu*`y<F%<YW{cLxI-ZwibIFKT!ojegFWar1O2#uT=Wi>5HTGVyWwegWyoD}ikm`9f%19F@}TYaFW}a=MEY820D&dN^LCUP8dvHAZJp9ZG0Q8i&hH5LJ&u&+Z8>7K|SzsLEt;uTnEw3>rq_n;`acH=+f&dul*fK(*$)70ex&LtG6zqMU3pv_J-Hm9%f$*kXi0$B;xfFYXnY(CymTm(*t*qy#NAO2LI{r#m0+l1TjyQAEO3_1hpaAnijERv$5EX4q?o=L+4#2A4Lg{S4(JAJ#?D|Ki**2oGM`G3<ea{5Aj#V4Mj*C&w?8#L2t!_*hNmu===zFb4uqts0J{DyhKzn$-<&CE$YuujDq26#?wor7Z8#3wtGMPKyHB!12Y*Q~s&|<^L}9Pe2^`QrJgr2t!Sn>paX>%T`K4dQ`dT9_EN8m1wr-^|Bzr#fqLw5bZ$ux=q|9n3Pdw{aj&=IBVlKOGZwn+e+YrN~w9;$S-ojUxYi1c8rvkpeeo(iB(^Yl$PYuj}XP?5S`A}@AYx6zR{|HB-w!_2M!|xdF`zhq2?y5YQ4JwC(~mWZ37~}w2~%92uouWD-|F#l7;|xLb@`UOz?sPgLU){sK>t?;5XeOHnKX&={UX<M(2`Jdeyz1d4`D(bw(IPk?b&Pxrjp}uef!<J$d7}FP@6IJzMxC#D3uXDj56Mh$ErqSh?k(Nt<AOAdY1&V%}_{mxgOz0edG*4AsMY`>H)s=@1hmMW5FA1Bb;Kp9U+TLk#gO7X3=_tFwj_Re{Ne90(cDHH2{K;>Ykw7~%3f>mJL)bATa~3SVYmQpTE}KP3A_FaAyQFN=H-u8Dt?v8WA$Ab6A9m*I)uQBbTJf^1HoihrC#yDd#i89IN9xHylXh@GO*FmP*xD%58tp*N~K&FF*6RsS8r_abh6$EHhp>ZUBV`x0@4+S>>ydk1H>t@x%mFOnw%+E<Hg@Y6r5Fl}hKjh|DF89^}X)uj+D6p1wcqxwdAExIa^MDG$m{a5XO^DX@krI(RV|FU&CqD3`tFwPBcdyIoo=xx%I)LMZSrMnu!j;8pJ-@M}`ggM#xa?3#$+S5?02x-A(;%-CJW6nW@@OTAg;=cn^%OQuN{zHN!<eB&R|488qzqSk;{9KDf{|SYe6}S_zuQy1EKvpk(nx(%^sl)?VUz`;OzU_iRWfw0ReNYpm^MiD6&w74LhZF7<5c@?pAve`*Fxc`rp3j_r-kaCrJ;l!VX;ZQx7!z7j&NvOCCzYs%fGYrn@B&xg>>+t$OEgXV3{kZg2^4T2Q{?N^13<URx75e`2eoEXHaO@ENWc$G@uWlYL+ZENzT<z^lujiUZ~!qu`i@1)2V?}-QOE_Goz%{~kR;t=AcIj^stiv&=+vWBGh5t<l@tZt33JClx3>KU@wMW<BdY@seiS$|Y%H7WA9t&4^ARf->i$ais6;5uLa#I#>jI06<55ekZ&@f0=dg8#scz<ZHw*3Z^w0q4PGE|<JX<&jK~~-m_bN_T>(yWwMZBnjyKik-hp}0H?D?Yns2!5hIw`So#U)RG?R!XRESe~@r{4cD28!6f)kPet8Q3`(oq<J(Xs)TOGt=<NAe_zjv^muCo$OPlffCBx{m-YiSp8Dq<u-u0XRB#<Sz#Qzb=$ca(1yLYAlq2u^y<Du`4|i@3O#o1f-)Z)4mB_j1dSfBz;kW`MSW~S0kXs*;KpEm47#7)Q$tf!aM{S3!n@XljWPP=dG;DABkJLZT{9zFWQ&BU(VT9DRGWtrr7qs(e`5KPAgXl`WTO1O0|s}4s#0UBG<-FLVO!`&-gCP2QU%yLhVw0otu5=>DQl;$Z^M?r7}uaD+SQZJX+7DwBa`GLhA)3=6%Ny2&{-JmHed;iy8p%#l$e9I#_iHRfxM9_E)%DoL6V{D0%o|zBo{)17y)LBv!!aTvo%pEclstRZvfscS78XQdnI)ResBI>J!+VT;l|FGBF89zV#f1Gf~pzCx_NMBnrm|b3N;4OzT`pXgRP!Rn1voEk(4HifCnr2!+4dnHi`$_EnJS{wAeu#kJpv!|Hg_F>S4Q#QR+M_)C)Vlu3PDM-_ImDieL6(dC?;S3(&Kq*_4U-u%WyU61313lnXe@0tqve16z7-7frPz)w9c%!zV%hhkV3aOL3Ak9V77-iH$_O&2}oRG5UFbt5*mLifCd7nRayDudoT3CtxhM#1{#>j~$|JVIkPu`heK1@~5TbuNE1R|Jnq`dE<@R+DSj}T@+1=C}E2^D2Tg~Y#(#Mf9y)yy*PM$iS|@1R4iGEj!<zG%r5lzXPs7I0G-!pEn#gNz+;3d#UQGv-#4GU6PHIOzX_6begVA*FNh)rm&Y=B5SxTRB6wo1GwzK9bsasuNiSbN7;mmt(0xa(b;$wEXbfQheEJ_u3{hRpndTO6B_$5QL*pRj_OxJDt@<UAFeNk9!yBt(8X<&9sbHa&KRW;uk>Wkmr~~lmxIqWm)hx>krUY>w%5v!V{QG|++p}nkQW9lH;4DxsdrEc+Wapb9vmA70H^h9WCT+0yfP^`3Dx@Sl+>PaEMfeFE;krYsB<j*o#Dx|BN7I3GblP70Aji_j4<<Vl$hqw;r*{-&10yZA_un3m=`9q#E4_qJz%u?N3jd`-mR0-=<Ik<iCb*yxZSQ7hn3-;=R$Kvp1lnKL^$`g`9NR7u$0L*zov}tmY?d;NBJBG9_2{|~+3E@+lX{wOG~94ngsk>H<q{%a4NjvJYNLX%+Rkwl&#ok&NyM+gI8w|r#T-csMKsGE4$hhmS2C}fTp3SBvml5uV0KKVby+C8>HruatG&DNK(>$tM7F%;>w7D$6-758rRM~U%_ktns%Uc9_Hlfr7Z+jq=mpe#gfTzrc)Nt~nh(p2;AXVF0m$Vz!0_S#@e)+*(`*n9;E@XR?=ohEs>ll{ngphWg{Y+f-f+JYkOKwZo%w+(;jD8)V0V92HUGhQFN|Uuig`Lec`~b-l9jOi<WL||F)pFXr)?5l=Pr1f2DYpM$EcP_5c$hT{(qd{SAtGhXAz^cZ3M`TyB4+SYH#1$UqD4s$4gjQfsD=R37fLaE&HOARj8)V5EU(SPWgCel9W?tfd9Sbg|NbV*)Y<+M=fgu76*-E{oLu~l>k!O@4lmA4og=Jm<nH~P0gj(lR;{yJ1%_0oV+sz7~g~vzNlq|IyunS=Y4P5V#K!l`k$ZJJK<1X6*V`c*@fJV2~128agbu?p0x2;n}zAvGQra;fCdAK*ae;(!y`KpDnOE{vxd2hG%OQf3~SaiD@3PGw~{B^!2ga~N`~ouUti`g!9qIo&lZ*W8pzQ(gxxw}$<(nWqOX<*3`U`SH&$-I@#Yd1%y7PVKeuH#OHt}Zc5oJ6<3Bb8;*nq<{%jhbq3IYR?0-0b%$+=Src0`6TrS}zq5vo(F+jUI`T!$VRhjFCq~k1|<y@k5*A{YntlqN73R`{6QXaRkmeW>0Zc~jJk#b)NkuA;-FOD&CwD>8W=~ACl4F*vD2&Wydmmh|4Tjm-m!)VMYxSIM%)*Y;9`)hV_ohv?{9@W_TrQnPsPe)n9`4tX5qFe`JY1WnRJtYcwC`4#O+tE@#MJ-<u?W~fPpu>n5(G>!ZPmy@T`bYH~px@RO;@F>(>P5Y{<`C~6SB%uqUaSDZ7}*|-20gY}P+bNU!d$wJ^Bn3Ops+?UMxhY9RQ)xdmQdV~D?Jp_|0Y5Kzuxx~D;VskQ~>tUvTq86ICO-Vo0(PxAH%if(O^z21A)+iYw3S}^rv2k;k;gxRn?dm!0GlN@OM#>rWg7U0Va;H*yPz6A+0E>J5h~ur%<P0b8VGCoUZq7LX=t_XmqJh=o0rPs;34l=B53nwr{l1q6OQEYdo3*dKo|MCy8HTvqH{&AkY8<)d#%~J}#-W0iOh9;rZ8qVbKTp6IibEcozV|gY$WO9a-UFbU27u2&_VdthOWP$Hyg_X+Dh(MD>DC!?x2OE!qH74XMme1bAjC0UZx@0Dx_^4WqU_V?M|&V<_EU!}KBi`!RS8*uEpdWXy-ZsALg?(g6+XoFmO4ij-_Mki172B1~#<>38G5l>?)uLNNaRcdAq<?Q75*4cpuWd7x$*pN3eqDg|6%%=-I09JKu`e&WadHywTU8lM;=X2jaQIfqfAAEHr?H4}+#=vD?(T+;CFvap6Tv=*fq(5I##e;9w+OSqB}=p;&p%8I$hZG+q$BEZ<vFvjw8HKE<(9)nx=YEJGE%j<Gf>~#i~88OxcpYl)h1E|^&;4YZX&~C)+Dnq?v$Zpy%+=Fa!;uFN+DHB}GhXa~+fi)0!9d^2={U3?((5Sh?MTq!1e7FMVHnb`_1+#2<60=+3D|D9%Pi~`6(vUf~#-%wS`zxpl2NPl`Ra9FJ6DcO>CPXR%Loc!93&^qt$PRb(lwWC+n<gse_bBKzvjl6<17nexG!9!vr}n9GUoa~GY6#Jt*FffSu#2$=1hBH>$saVZPfCh=`oXQ9+S4--FCne#3of?ek?$S85x$zyS|svB%Oq7;cDR%Hh7tmoU<~W2yTF)fq$IrV$~)kR^`zV(UyUeIlAgwKj*}4jwCc=m)A**xrE1SY8d@ApHm!j39?}ghjFyyDvR8=^J8!NREQ9%+x&Aq(xC$~6qmo9sl6EWDGZmF8^`YkyH`ifk(?wGdyE&0Y{#7O;XOG0FJJ-TC0k7ucD+Ec3940NKn@s-ihvILLk=*1d5~dF*IRW1J=r3QLXLR_8T4TUI0cU7v(_?W03y`v4z;j9h;<TKHZvPuD3kI)(@n)&wPf!3K0=bAK#B-0a=7SOX$o+=Xu{YoD`v5pT{O?jt^hB?Rk>kl_@g@ME5ge37^XAD@5T%MgOizfD_2-2}QBqBp%uT-pk`98~6~Dz$0vi!=Upi%BFV>OmN;(c{B&9#6fMgB}h{bmEL0Olq=Mm?XJ#{Y;6Hr(IiPuA(j#szjLFU<EAP(8ph5;CE!($wOh4-<6p#p)31Ea(n_8~Q<?3OMBuLp;U)tpqc0B=((93FM>=*H5#9#<W%XN?Vx#%i<#vfYKlT{24lVd$Uauo-K*K<4B!Ef<6+OSaO1kYNwmSh50TFc~DZ1KA{a1zfinvgKiuNo7aOj9_t?Lm2!tawanR=+M9U$gFcktlMh0_pcM!@}m+fR=dc{GEfeMyoM;pcqk0F@}gf#w4szP$}y07<y?<iTi9%++KsYHt<G~CCG&&5Lo?+#&~G1H{uGJV7c4Qo;l_SlJj^l~A|EnTz^b5Q&wwEYGkaR4qih^J4#vi%GZzDoYcEl+g+ov<(*x4!-%lqqKrX&C@}KEV|C$(8k_Ay3?2RE3)7joK2+%}0nG$75JQUXdT)#JVXJ;Lj7AMoxTy0MMjRNiF(mH($q#1mVCe<J6a@Q?w%6WJ&5|dWW(sm_Of|1y-slf3)_;8HZp(N&|g-sC2W9`gE=AfYR2X7HlX)FVxCK`Es2GLQKIYJnzI!JTKzN+Yal}Q?*!yyR209Db(m02JJg3F~wF}{BSN;d!peK9qH1=lo%GP#cXeySEpG!5t{g(T8PG+%A;4N;xWF0n3C{EGEdAOO?GzgAo#%h@ve?66jxtt_CGKBcexRC3X==@|e$wE%Czp8v!!=SAm7L;F}^AECh(wug(oW74=QH}1E0+@Q@EmskODf}#x~9z<GQ?(oGuv^nJlqJWgYP1}n}l6mtV4v2eV_|8_-B@l=krq#|3Kms8o_NcU@Bq;BmQ`<FpQHsI0+iGop3M#v=UI(`kD#rs#UQKRusi~{l%A9l;G6AKbD$JJypO%AYKW=F_2LWMhBLhqp#TZWTMPfInHSTU#BhvZMj8tYBJWC^G3<5l&duu@5P^$pNxruUr960IJ*<Gv^CLI)=3Xg-GIJ*>23LX(5ALY)G_RsRB2A_L0Mx9M=u7l+X&dDnrebb%O6B5L><bNhHUb2%9KJMEB);o|xS~&fWJSk6*%olz?_PXb2)(Cz@H;-e^zgHE6N?g3F_Yb(yrHp+CG4<{}IRxe@kh8==oX;Jwa95dki!10(9VYF<3ae~5BIZ$62i0CO;S3F`KFz!0X&B$u{AWNNvpz3MQ&FeoG9`a+52693WCmlD3HEgN;zA1{-uk|RgnP*gZh%Q+04DMYY>Y-QUmzezzf74U5Qg5I(^HVrXtxP8dc;EUR|EdJjqCh@=qWiIr(u(pSl+6^Bz{26x|%|cnw#j^HyqQv&i@J1`7eAZ+cCZj#>&@e$-_P777dYXK#wlWJ*E#WGonU4Ma`*8G~v5=s-B<K*I$8~YA^{1*te2+Qc$%KfV0?Oq-)Wv!&hi;GFPcXo$qS5rQMRh<t=MC4X`EJ7D=11CSH>xV_5C8dK*tl;ww>V1nGG<rF7N?06yPos-1vcuy+QkD&7v6OpZGP4zS$KTOi~cX!>D#lXycoBZ$q=mlBv(fx#?tT3;HD?ZDjgmpQc0O41L-5w!8@%Um>DXb8(!Na|2JVNhyeF!k<@$Ed@_0^-8<hBL5wz(NEt8a`{GPx7X!eDF6*f!x0aDK+4*Emx*AM)p86Tx^gswY1TDIXlG9PZvBJwH(zB-N$y!q%a$f_;1V1`+Hs}wQ46bEGxb8w(WyRXqlnNSGTeIbd~mT>&_e0{swYvhiQytU;B2hDaE-$11!R5Yp|VRXYeV}9^>jHtFNgecsuEBZuG;`Y8SYW_k!73obh8kgtS9dkx$!+e7MNrE~=GG#?!?!q|1~tn~`L~gu0WMgdeG@Cr-9pkPO;Z3DF+J{hzaYmEOm4^#DH{`35SpJ4FJWvIV;c-l`&eBl@HYFEmBgG35=9F>JG`_!j+dW=E9nRFm)2HwOcW)t@pM!yz1Nuy%1N3<e*X8txDV#CFu6_vCcMhBmp#+H>VV-~;J5jlF4AC{}n}i*oVK=%8$%#ZaV>SdxqhyD^keR`)N<UIW<sS&^_0yF;`e&h$h_EzwY&*>J!LeZAGHJ???NLN=>a9DO8sBk}lUrD;fE%7B!LBs?ahLFyRWPM-wmG1(#tMVv_{2%~tBwD9P<8p6@KEfc}h1E7q{<cStBEAVAyNBHc9^4Xh+>(bL7!9|RYR6Q~=HX|qzV;KFEULz3>gF5c#!5=x_pjamgLod@@5*Pce0t)ICwd)#hpNV4I%M&Kdj}Ex8R26+`rMGI>wiqm*whLRXByc(>Zqtb9qNAq?P<hl>330C=qD7%F`S6<RZ`(E%UNL@!)4Rw7(M&&#4W;pR+SChb{l^Qy6r!e(M7O7#R6330tRWeIeYiSl7=O^xt_$NuK^?I|Q&v?h?oGqBu4E}pDp~gXktT&sPLs3Cpa=2fK&4bpcU16E$Wxlpc`Hyn7~kTexgQh*W?q)FK243QQxVDPvzH;VJF@-!m%S9|T=#uqC#4UH+>DZkd7Euc)66q=qk54-mol+kG=qgewwaCRD=dG-Zjx=201$0SM!|EhM-Jd^nqd=$okiapespGqn2P|%N!be8l)Rv8>qdU3(mH8@D&`2FKB48`hO6gISS?=UG)Canf0IiG^VzMm)>fud4=whnN&*wC_hF3D_;3sgP7J7$s_gtUnt5{`vVVse?XQ0Q2d(&k;v5U{C)T`(J@n3@!kzluHXYedtV*Kc@o4?(Soj^jmnJ|{DUAzQ$BEs@Jo5U5lq>L;*MI5z6cC;gfaJ<Lb3^o}=7tmnm3Y>eX!UXFGd}8-Sc3`0RWH8<P<s$!_X7>gaxcKopucb}ath$G8p2@s=YvAP=msDhF&F_CnJ*i7X|`F}u#Mob-E7@wBtb`kNG)Xw67sD8=fA7S-~~H(sd|$ClI(7`&`c9_<<z?}dnK1-x<g!=->ZH8Ryso>irWIb2KsgdAMOWFkX&}@TPD~q>TvehUU;~szBk6>bqO92JNU#}$Gn9QD?OZsD(A=lG5PgD4Fg#QZudR^*>0yi43uEvJaxz2ZAxIjzuVBJHdV4hb5{vXw~4jMMoVnBICl(aW1B(X8r(ZgOKjoip?+=d=`cZIew}sNYMo1}+F^_*!*<R#QMdfdgxEDOAQ@iD>ri45t@p$e_g-BzH&zE)SyRCHRpmJwe`!*r5TdF@r!#^iCX8OjQu2{HX%B?xhflNKK}|YxngD-C=ekMOl+6I?e#v_b7QwK~*1NZX;fMebU*hC56u#jttUCisdJ4EUjV!}Zfit3jFgg!o>I#+4fUMH6tC=2MvQNZ;ETA}A^LMFPHs3wT0Tjn_EeQY+=$gN)C`e@25vL8du$vFgZoO5bF~s4Q2HUUlIQV6=!j3nf`UP=owwHP({gX{(Ss}%X4lQL(guFuh29UvlEAG!gpXr*K%EQn}I%0d90(|(Dcb#)d{~$vu;$O+N2$B!WecK-CIm36=yl-O4NeExPt!=x!3V-rb#y2ad$$_2A1B#00M(^bis6%)7!b2^wUK+TW{a*qsM@pO7MMW&7+$3v_0Qf0_Ha%6|-l@a#zVy{9Hw|92FxTV#^&meF;DWgloGKwf1&f#5#&Jlu#Tc+kA-!L;GKf}l9V%`J7?QeO!iP7(HuYr?uUPSs-6I~uW`HN9+lcDv_oxP_eciyRes2e)uvknyPZ2dE`S6-F0>PwOkExI&=-i~`k~(&_=(gICKS)y0c4HlJ`sHBfloq&2A7&aqJ+nFrlEubRKx7g}Lvq|4%{5Tn&mIFb<NLCw&1*vTsGOchJ*tTM<Ew=wxaWKN)>djRv1IM>-65&em~5**@Ib6f3@s5M1`V<05(xja!~}?wEQLcbI$Sx_#xrDNd{7^o$2GD=g7SXSJ<<8a$dv9PCN#D2M&JTuI|KRxT`e)djHu=TfVOsl;yb=;Z-Dxm52{BO5t}Bu)&ZW2=}eXsNm3G<DfRd<5=BuIHxvaR*aFG|p8~gffT&7?OgM}ggE)u<&4-7Fz74aOVVqxwLUAUT-x&qm0_K~qA*JVWD?UaS=^Zc!lf&d}YIC?;;A0t?Wvm}tn4C0na4f#X^j717D`fosk&pDIN>^WajMWG=Y`iEkMr^)yE4cBr2<L?E>WdWhimD=v9GJ0|5OYr-_1uo`?w0q}sKQ__5hRJr`diUat)Dt*0>cc*jWwL4L20<!Xgny+^KR#}>(VE&*WP^z{?VwSB!~Ar4;9bTz#ThA%wYZ+v+Yg#uj}x%0D!v|A?9c~juT&`&#vb4QTcCjWHdMlIM=z83hEf-dcYtum<z0Z;1Il02*KLNuZ!NU1csmi^=76}!SdroMP;5}DSo4@2yDT5E)Wdskgvw5VSUXdWggaX({39*gE2JR$Wp=kyNns*cI&_{UWW&YhdOa@6>{<;TR`v<#Q%wUP@h{U7EZOfQC(E-LL7>s;09ES&gUWmF^ez+TvXieP(>+;UFn$&LltX7fvG?bws044_`(;*4eA<OWJ{xwNZIfwyb)h+b-A=+%2K!!dW`iYN`fW0s|uo4qj<p{Ok{ZuhQ~1&c0k;#0CSlXFc=yjnuW}0%(N+WX#KWJ89{8qEAc!gXi&2CsgY<T%^sox=CU5fyx(#yJ?FTtIr!mlSHiF*c@qW$tg5PFNI|gCo`Sy7oPxXob;J3}eO0k<%qjQZC<h4ggbM^20~`De=hYXHJE3}O8iWrNgmB#lc)47lhGE6<wsx(FR%6VZWD$WNeCMLEYmCU7Fl;Vcss@3$Fvc@zK@39ELJ37EmqQ=yI+**oejNkzh=^#8cqUFkvsf16Su(jyJV{(?Vl%-U0omt^o)0k^{`vFE;PZDbs!w_t)t0-K2zT!!Gbvzt&P|m93qOp}p7H--vCh@8m@wrgkYn;x3_>rWxyHtu85-`L9uLXudvDXX-T}_>J4Cl*6Ca9zKq|?KsGf&L@dI>OgmFRrZFxkYSR4#$kVMtToCq8{PJ&~HEj(_>8wt)P#szy%&V)^SN%>epfP^dIO4yykw7PHAmtqrZ>^6<l%vq^aDpaX_qd=}H<koHM0K%7XB=eXXk>*W=r>CFm3&Z#R{Bk9qOr*zxO&}hmNrfo72SwsOocsEP`|=u3Q1GV0grjIQHVzlTG*yl%H|e9RvF^Xxm@hFmqa=Y^4GV=)ScTQtM@*xs5TS@fZbf7hc_NXB^DB~UD9jaw!kBvtD44f9CK*F#3T;?rDDg1L!)8rjvN3f$+u<yZLV3;=O6IP1n4*BcSS%<~#~OPSCV?lI^!FgQy3PdO33gajLDr=t5)3=<w69H#_p;**x3Fz*43SMF;xMNd7TB+}pmjZRc5zI?=a@Or(=X-0Vb2d^(4$j5wnr~HT^-809Y%Ia)r#ETi|!Py*O&g|bCTmKbYgroVm~{2cg+9weRC$ImF9H>sFF(dX~-l{k3B+nQUBvy*0f<q5OWKnUZ>B7QhGW4N$+4sCc^aHg63;+)<`;aj4{dWkG17uT|mrn<uDzrMup=ryBLbqANr!%W~URMj8U@hjrlceKoyD)&Kmh?#H6bca}>JOA_@)1>XY8SoWq4CIDX!Wsp2Q(a9n3Tf0r0sx32YW!@B5g(g?~|SA;E+Fg9hATnNLD*i$_bhph!$758wS<5z^z-*o*(m!8M-a0nU+_qtcc%+%hcX|<#^MXGo_85mKqM-i(*g~rc^i!)ISC_o>9Nq3nHbf2rlq?X>iF(x62?&=YXPhvc!_!^Hj8f`)M(yB&v>>8D$VQDa9ZM6xTg&~K-vE^2h9a3*H&q0}(DU|DQC=?3Capgcc%m=YegQ^@NZGvW7BR+T;8sd8?**}cys!{AN$0Y9tbH2lmJmAB3C}r)<!~0@=QZj^ID`fY+h~V6@W#(ZUR+@3yv1gnRK4pB~K<L<?auX$Vu}Uc+wC|t8J85iu*2fDA3lYK@00Agxoip}#!`c2kXRjL?E&O?1$_Hb8|M=cFE+s=+>!dC%^@lGjWruIQC8RJFs--O7R+ez~^pErB$G7cK);X<1IK5}3?-{q>9AWLs4m&n%IwzI3evDMc_vjPiU&g0VvfF<-WBpiTPp{Q>)2H9mQV<qO|9wjNWQ4P=q;mS~rt)Kqw$3=Y+G-_)(`jrNAw!R|>BoMiRnqt$>!ki2t<$z2yF!21D%q`De-&C-rN0T=qq9d!X=SGrHU&pXD}~VEl=Q0wLvg>x_%FgaA3BA;_Mc#JDm-uIgakGZe^!ss;e*nCea@R2FXT#|1q>{F`4-mr&_esrN#%?Xe#7eYQV`R<e4S?T;!aeU#S4rV7%#jDHnAKan#!eMpign(@W91fk<$`}UHDCmh6`^6^d7sCiA<$w=t-seoSQ2Nnh2o2(wS8%6gFufnx_GTnVpFVji#y^bCd!~yAy4?lgb*~*Qz|9oA0gobtMjDi!m8Vk>fmkWPOqV&U&vXt*R<YW7Jps(bs({ypTJ0%sf$Vm#Pnf;(PXAA94;+$C$hwLDn&2>hsCftilz?55sr<bs6-t);S%!#-MhX1e%Wil}JviA{^D${$s6<(<KU1CdF}`zD`wj0*uQLhtVY8avV207@YgG1Kv14B_t%K4ExAWbT$-Mf~PCdZ6gQP5IWAx7xC0RVVat9#^I2@h#qAe=Fb_G*nHA*oTn19oW|DWW^wj6F@HQwjS44je2vc=(Ki)G#~REFoOKAqk?s7g)`q@_@fXBYKD&e-<5RYl@;jFCA@{rvICuznB0LB@5j@ZHzydquIG^QLu<&ecHb$pp%Qe#YydCJ&nJ{(cU0Ea-=Fa58JefGwWI}P6(~ffhN8kY701YVUsenBV#SL5r4nP0`gD7c~4;(abz<>dS1x%p<q!nhS0UDsBbZj|oA9^HN9+Y1Ft$#cjgP1`bn$T(lREAH+zLAU=GpEK$|4IA*aXzR)mp8s&_;Wl%x`T7I1>|3wvrap)90qH_9ArHWB7(RCc?^bzD?#MCkn1e4TTyY{YS*!hMhL#;w7y$$4RE@_f&l!sm9g9k2LognwBcTd8frlQmb0MAL6SPrq3XE7;=61^@%rAzB$-S=_4$IPKSx(%Om_^)9%>h2j%Jezw?1tQ$nb9r%3KG&JRZ1QhXEde47^GM+3!^*j>cmyIE{?OS|4X12*uad%}mdgJa`T~w<3894G1j2AUhlm2LgidHGkxDK+J`RpD(@ojE_YNxjv2+9?DpqCzSRb`3~|S_*$euoo80q@quv!tH>+ugCMleJ_TQ3kh{3t7MJuMLxV&nx|utHH_Z6OD)-Bmus5DIoB5DJj+8zND{Sg^wuLX+e}~hheU-}jCVcO(r+l_HjQ&&7_!07>eUE?z4BUPm#?UbHrk}Pv55M2r)(9tc%iT4$l=1DPk+R1~tF7+!*-A@0eyj()OWQO?%au+@=XAFX4rpLQ<wq;!d*x}V&)HJ;q#qelIXiZQbU}m$4i3jd;6YP50uw>OfGwS*?>?FrVFBX3htY6xM}fj*Lac7#MY!PhXZ8O`?QFY1bo?NIP|+~J8wzgRD8uYgNx%Uj!_a^L01gLp1jqQOfC4N7Objj<XLIkBc--p%VL$*A5)Uem>cPZautmjTh}$3{zYGnRD~rkgR^#fXP|L~|2nsx~@(JLLK>-7URr)Lq?y9WpZ>jzH$gY>?2BiV0w3q3%5&-}J012Z&03aTcjRf+5JRS&Yl(P@SA&AmSPy|Ut#h^3>bqvc`V;C{W2n-Me00aO;AF28klqrnPWWB4+v5~{tej&NOy(o7>p2X+n0n@2c({QJu<^#;&5;4=Yk*7s|qu}@41Vbpxi2*eNDps;R>`Zh0<6l47R~1`$CN+}}USW^>WNV5GwnGCkqz$$J5LNfp;_&Rhs$GwuJl8Vs&R`_>od{S{mJbQLwc5m#)9K58Ka)RLAtNJV(pd3VgI>M=<r;Dwe{8ol-<n|!S&_+oAM87GD9q5Slok3=>4-5F!z7hiU8e&D-uSkOivv;>Fjc)L(7+>+pY<e@<1AgCO9;1%ePKHdve(zb-lG05Nw~vf=TyC6Ju{&WX!=m(jOsuh7+F$%7Dfbtv!gmH$yEsx9NWw7T^@{2geFV?fFxZw9aw<Pk@8cCP#AC^s$U##ixV9{LC|)53-p)~BGQ~(>A*;BC$fwuDGVOjxbm|MP*?Vft?vGDql;AFin*M?;$WTwS^V+3Z%MA;Lxbm%C(Y6GTl%9ok~WCFNT|+f2F;%A+GH;OAz|GF<5>fy=Tb45EB=zwC3D4r$lz;GKnHDVSl|7<@aT*pIlByCr$qX*Ifz%t?O%~D3oK#_!BK67@kNl>+El;|#B6YOf4J$(^+cKz!r&T|Gkx)8IF{W=YM`}Q3(h^jUgjT;oCB~7qiGQHDuj94$3wRv{7lN2TNJ=4FMpBBh$w^$HeP?hHh~swPJ-M8em~d+D*Q_VwNNl&`hJj$JjIjzm(ZAtxsl?TJo?_aJ>liS#Q2v8>PIm#fg3QM+I3eHXcnUA=F#52V~mgF&5gtgYUQY(eO6M=+Jwt|b-UaUz{^@Ac6i|y%Fa)vU4o$2uET8<UfvMJc|ncBaz-hl58TAmehqT~ZpXiA>gR(8(#hHb&40s!BX>V}^tjn%e%z(y_bECGVTSho6_jJcvm*o?sN3XpI~H^GfeD~8UEW)H48WL7Zh&JmI8f!g@}isXE%K>p9Kn<ysTwMr`?cZE$Gc^=Am8d_rPHIKTWHZNThnnqjvlY|mLj|{L_iuoxnch|pQ@6Ux~H^u9=46Km6eV2nmQi;q2g20RU}Zp9$~CQ^_u<{*w@HPB#fy69Y^DJNMZg)eS~9k^wL|3PN`#NqhD({Pl76k9>|0_r2&A1W>i|0N7?LtPLC#wKwLYxyfRKO%-93z6xgD{`c2Cnr+5qRR!E`M?S@0DmOzsTNmBXq!pV_tY*ZT%WhW~l0mx97NQRBjI?uo0GmNfg^~YS+7}`MtjhQE`yx_uqL=VU@@>%^JNUISR%4{X^ff9J|c0T&;?9`hGps4_nM!JI37Wby@)ewS<W4L>ZvoRADZ<;YD3F>`H*hMGvdTf?)Lw0>$RPP>y0N2~CK&<?X$}G&JJvf_=UlXUhied@$WY}^TkTd|vA%PU$&bEY}D=jO)cm=+|VZ~Ux&m|_GW=0N4@}0smns^>E6o~Ndta;SETe3JK$yk`Zsjl_|3Q=b~fIIzqz$KZ5$74>21qpp!3~<??K|meF9&Uz~+NY2L`xQS#;Ry0i&@+$jwiZSU_1p0x_IYi;dEa#DGaOlY`ItBRFMfqaK>on)5lxgw*!)G$2I?(#kW_GoqN$Q!^z;e22m2@q?jP*b$Z7+yFz^|X+XA31ke+ppK*5yT;g^Ce$9LJ=LezfDu?H1PuFiA_=0JfA8cup%kuL~FJ8z)U_HRN9=*u=>xn;W-82#TBw*SncZ{=_C8zdE%k27LZS2f~`W`Ly7)&gz$>1+_qwkzZK@8Q>xep|XOSrM4%DW|3ebd8*xre?*g-^nB(Gr6gNYD7i(M-T;FKnJHx$9v@K0;ufsV;*2vD>CWsXT6`yS>JD7<g?#|L%#R(?H1#8zm>nj@m<Vk@x2>FOVxJ-y^r(eEJP~;*|Z2`scKB}U3-J^rrf0-r(ArA1t2*bMGfC!R3@-v+MLozhQ{+CEh3cScF04;$ax2l*WTIDh|!$j=&&Qduj3UuGql*hEwR7<)Qhk<f<gRYO6^36^!B)v`G67DP;uHU<;aWVTJtYINuMg)9GI?E7Ec{7H0{j%loGI#ub;Cc#~ToroM*%YNYUKph5<KFch!%<XIiWqGK|>A^=LaWD7A$4X04f%ARRNh36J5tr_n=}a&S4vr4x#Nlme;kfi4&Upu=MsAXhTdIZIQx$qk?0d;M1t>V!06>WPEkP~^+<qt+^Ack@p+M96?>QXmk1Pyz>kdqomlu^2Y*#DiPmhZSZJ!7W^?g0-7MI=R}ZZ7nO9%ZJ8wRQq*dxoRFAkAM(Sw+)(~2dv%#85=sP?gTm4ijD0=BFJ9!dwmMKXC%%Guj_}IixxGb&mf0r)^-Uz`4+NA$|Y4R&+yHqH=<XS&KjWw+0}AX%d=+TO~H26*-1e8Z}zizl}^sbx+)}!fkMC#nPLBzzGJsHN<iz69Et#5D*%&-YMuU^cM104vr6Djsv*n=?bgIef3AXe2I=bObnbTH+D<Xli6T^G#7og_?xY|twxxh;F?3ww&e9xDQlUeB#Exl+uhytS{H)haHv!}3-|Xkw5a%OLfmZ8~g<Lv?dsVJO#w^B7?47@y_U%Qi<Wd5aogWX@P!osS7$KC!;il{I&;&!#>56Z!BPJv;H9dL5fTMb%BVXv|O#30cwDkEF)c%p$3XP-$I_?T;imMw=c^uKud)!5%p0mLz*^M)5fY-oH;NJ4s8UHcXGHYOI*p0{&9xbQ_30bFxO%i9SamWhQ=~%RQD%^~srQCRjc3IX)z1=$IJ=omwUR*cf{J`xbPIy+MiaQx`jZH-h_06(lK5!>!yYp7FhfJN>&8;L^hJOvQhlnz2ASBTI4J>@^BHi#xd}+zXt2-9K0dj7uN*P@bu%#cg%5PbkA*`4qSsk5Iiq$q*;RoYDPw8!KiG^Bt8qNUBnm`i{sG`F9L|q7~mcQK9n;jLLS>5^Q)jtW5I5UWxNz{w>z3O(2iuc2gnBW6}&>ilqNu)riOeK}>me<*vOx<i!jv+x0q<4R6@~Vyua})lOu<Y+#+T!+WVsMu>SW90l_Blsxl9M%|lBBgqTp3@OA+k}($l(>kNvt3XIu2Cj9DTtZ<eZ9DPc?<>iFhfu9CRJyV^G|Hl23pl3$N>tzb2t$m_;zqXd)zG`b5w}s0=lo^JI>d-T5c5l8y2hG-T)GFuF3Aw3^J;d_yBg(2-6W%3$~Jj-~2ad>K@CpjV&z$B7Z>Nf-y!zZ(tE+ydD|@-hThg{j?g8&Z=Sj#dV;w7pu5?TCkZb03^a{3idtve4}vBEY;)l|>7%I>P|nm&Ed<IhIb;DF`JMkpNgk5|P2hUB=LXkmgC<@JN9n-qLcGopz+5%lY&WID<UbrOBwCzKfY$^MoQ(o90%2b?jGq09>9sX)D8WI_~yo3t<V!KobJ2+Cn;#Sb{fJeqjd$bvBRtvEOH^k>(?2xy1O+j!Ay2*>3<O;<&B59_OnoNG<Y0x%n{40?=k$MxUxKJc7kcr5ifhU2W}D$e*cPzO|Ge(TH@%0dN}Bm`u$CwQl&d$ti=!5}VanI{ZX;QM$QHJ{?L#0NYjy_GBqq*8f>%MW_u%kYzkq%%Qeg%B4_z(ayynNi4$G9d)2p3B6*`<|Mz+IW@@U;KN1&p8DG@W8C)WidT)|3Y8GPZW3<Uubu8h6(b?(nqi{{7u&@{7acko?EYB6J{In1;yPCEpb(~bXe$M&=H;Be6y93bGRH)(Xh)u8FemSi+#5WvbNvjIR67<u3i%!^#dL^t%E&rx6~^BrhbBIluds%Mm_zw8Pveczy`AgfT|A5`PrTZNw?FXqOn({AOe`Gnsow7`b9HKPWfo`%ryMgISd8czCgqk%eA_u#bCZj#$w}YrUquISLO&5fa-)*%uSy7iRm|Z2qM}tolaMUcJ)oD(vZr4H8=&3ptDylLcHna6`S62<u%~<=rZe*DJ|?$PFW$@=Vmx(RMMwz&*7R0k?_1Jr-0Q$nOV5>_u<-fY1}<^h<U!8fiaj{&ACd~9VT3zq<Bd!v2U)Bp#Z2kP5QSX?9ZDKjv%1_`AwYPVcxiwq5M~@h8Io|UwoG*$<9S36)dlJxlaTn^0_Lx(MJhUJ%giSkx-G($&nR2pS)2L+L<Gx{b43Z4BJQvz&zPPlB>2@E&vYlQqWm>!B1R6Jq#Q_Uxe<2|*0i<s=MgMJnnx2lPBo}13GKMTI<y^L3Tg&XcZ7KL4Aa$i)FhvCzJCq6gM<IkQyqL?Nlt#q6G>QK0kmWc-@C)j0#Jow8H7vt5t3Ml?-0QIz<Es6M*v+!%bN#jRB)ciA-k$wzVr|}$=ulPir5xD70yA@VO9bd53;bsP1FJh$ZaU$uLdDkEZV1U&tjj7q0WBSxDS%MR+TAg`3KYe_CQLa0hc<H?#U(%_3<C$L1QOqa8kj+Nc&v~>bKnoy<<v{&r7q)#Sx6F@X{m1-0_MmD1mgOAGKHp4}5dxLO}vt0Z|GZWrrxXOLwu@Uve3ZLY@MThf<@WF|r_H#W)!-VZCNtJa_)Zjc4D{#^f`oM>Ek$kSSEmNi|BRSJ>;utd{9jsv{&p-6zkj4eV%-Ok)`ib%`yYE}wC5vVtXGH@4(u&3>~cZ(w&iEMDF>Bo}>w_--tw>>$w`+<F?_k77vnJoR%O#zT&U^*qtCOcC&#0Oebou;>GxSFZ(v*cci#gV~=q9l*rm0ORWA&|V1NxzxqzRsct`1^3~DbE$2*ZbUqdzL<D7D~tzM*>^ig)0L8KB)W%TYNeHeJ(I3}2wLY>ay$<ig|E_-v0Q!gO$-yfP~xr)fdbC3jZgl5ffULK3#eor?dOWKNm0{)ojTu9DIOXtcfvd4i)<hWn0A<|lymNlZNtV?hS5^oUGls}0<DG;IfuX^As5InGl3QQNV#OldPnAZoLS@=qowHRpdnGRmHRHs><l%}{_X;QO(LGKWUe-A%vk14J%-)Q8Dz|FSRUg~cD*tF-+p9_U$JijlGGjxf17vELNJQ1fp801v1_+(AF?P0<m3pvqZL*Zl__3S=`tI_23HkkFsz>;D^XVM)b&4r0_p|Z;6gR`F4POTsdR0`9NvHL(Mus2Kc~Zw762{OS;){&u5WV$XrHbRna2u~Y~)`QXYJ13L&+>zB{MU$KOzJSr^ob$6QtLz!bOQght+e;kwS(6QHsbfS1W9QJZ9)r<G?P|>^}d{t(=WQ8|ZJDgVit-VPT<W?*I#gtaJuw(UPk}ZL=|ZYeYr`uq+G?-vFCYii@NWV7}1u*b=(z(_ddq{{>Kqph}+K;JMT)yr@3f6{Z_eWyClbxU{(a;k;4v=GXwl#G)BUedsqTm@ur^Djf7UkF?!HkYgQEX$(G4O3PFOl53ddl5Qv1QJg3z55OlkS*adiGd?0W7lueFHoNW&T;K{2Jt%Qm8|QRYfzDe`Oj;<ZawM^tYm?dOQU`drVVMq}5!v-SwfRo-Jve|AAJP%XjX$@RMa^?VAN>s5v@843)Pv~k7tX4wM5v^k=FdEKhg9G6BvD==mW_FuwGBIY>ff2ZUY~s?2k0*k$5~NEwDkz>3X!$h)YD})U{}SZQp=c8Ce;b6&3tfLD+cX6Y;imfm~Se&?M;S>XLD#N15LD}kNfjte5vriQ8^eA1v7Cx%T*0yO3v<}54*3VR_XV4HOw=0pi_ljII@l0m;yRJp1}vd{Hv$dL2(iyPBZG!mNZh3O;4n=PBJAMUNlD+{^o-sJDzBdnzSbXx|un;Mn^K7<a5ERC61Dwvg_u+Qr+ptvRe3|6qs?xBTufHiHdJ9|EXE|V+WjTFfG=SKOhW^YtcK=d&Z6p?9IOT16W2NgAU<mej+G;nAnJe4HP<pQz&9fLOnZ(2GwD3xDc^8!PKax2c4h_%l35dIY6*A+0i>x|E*`)P%+$OzQGR#xAe(+jJC#OZax>`Pe6)99FoMGOs5p_JCDnbV(vsZHr`CNuZ47V#``B)JQ(?M6JKmH%J75md~Yn)RvK~SU9u54``!+J6Pe`%*WH+4sc;XK$18)HX50v;4nvaD%fPA49nduT*kIG4pgZsqV|+?wgsy~zGVjr{h8fiLsdZ%v0suBiG~tH@VtS$nQsz3z4&%?uNZaX592X2}rxs+?`~)WAgGbJ64UlGs7D^d`5Im^mS%RNd`FMz`q18#j@|CZFU%yBJFQ7`T+vl&!vLooIwggWns19I3P83Qx@da|Xg5x@3yb#z{O@(jzGFwFypy<TR{E(v5+)$5wSHRi@#$z=lZVc*H#}PbTnhoIAGWT=u<lkD0&qQ>AAVyc-tPm*`Ke@Cp)YVvGvx&Sr-K5bC#~6dHu~2!MD)#|0hu$&SuD#JR$W#!g+jU6>@R%7uIxKT`P1N|3ZvW!GIAr9W0O=kLmnH+o5H02jxf<bJe6Q;y*z=lz;~QsGpQ%bRVRHGJ9&7Q3l}pz`su`bVLX%GYIm#Ojxi{iw6nxF&G9q_x6+FgjRu`KM2HCduK9W+Bg!HpubV*btuWY`~tuZ8{<vWq~pIi8}R>^8IRcVdPqiET_M>5%x{T*&ES_`HKObcWUi;=_@HadFvf~qqjV`}x~Rm0-4xB&)Hf$#wx`{13F3kHtX%V;6aTq<7K5NL2nO87YgeQayNn*}y7XlUUrEW${f{GES{rKdJS&&D4Ec?!Ec%C0e~-i<sirkV?T!p1B0SEC)-o^NAEP4mlMd8QTdv0|H~!^a4tUVG}mriLE+t{={f=cb>nozdRyLPgQ>Y9rSa+e~6M+zlIMZ3nft<a0WuJn+(rC!?23^`Z+-#yue(t)I{1F^Pke=I<Vr;Yb3jLx-3ravzwpO{Uc&a>Nz?8g48&wTiOTc!ZJwqSSzWZ}dv*fFF6?l9Cp~u!N7+eCMzv09B<`o<OJ_S^LU4_UA|f@Vybx{OW6u60oMkYHUc%YSMKk+3uzfA<hPcB>qNMdAqp*uQC(L(xJf8?Ln1XEP_a;VOecp_v;{+A>@{ULIPQh?e_%r3X*&@j3x}rlo&LDb`JLw8r}JAqwdd<WXu#Asu8oKfU0XE3~8yYSyPtoOq``N@gOT{wBsdW;2DY05KrewFzrE1e1AyXV&@Lh$HoIwWy&c>7woAQdl+&Q3evd<*^PLulk*k9szcyM62AdwSLR4IV7*o5lW+$-diG76EJm3sB+0&ig3izy*ekGl$Z(u18M%yAUQifZCPP>O&6fzo**ng!(BQK6o&sC<LtAo+BCtI~vLR1PtY|l8-ZMBk8nOb-kT^Y@bR=z&`&4fK(+gIYFJX*f6q`=W@~G&Lm0(6VzX=<~jk?Z-OFj)C@4Z6|U|BF<g%ILY9HX3Y)LsaHqrL!pq2^&3!Sb)j@)_7N;7rS5Z+Yd;4*{b}XeF_*VFJRb^z-{2^>vt(VY%}LfRrEl9^>-(%*zY=%ZB0hT6EI0Gkk_#VI~Vy%Z3(?Yb(eSV$KM<@@s36{Igsi-ed)e4IGUOFSn_2<X;8jWom^A(ij7h%lxdsjTl)1D^pu`G>%M?(nZAw9s_=ODFmTk7A7gKnYM3*RmV#8_gQMi8XMJL;f*^12v^<!OkGWG@p4D_p)>h>Qs<$iC)*$$7wYzI<eDv2mVJC4RrV9MyQUptn009fMn)L{c5WM-^mneJ>%uBoDOp2?U2J8pWMb2z#A?(+vdyPccFn(SQB{AoGL}Uf>yl%lB;h;XEEnhA5s_vAm=pszo6%1|nv>3F_xYS;zyYI+<RdAKDqXRpy=J^%ndE_BsP)BmL%)iV{Ut}tyuvf43!^6OReY>ycfu33teQNIKkP_Q&G0ZK^`;bI6)wXo_QF7ipBT)wTG*i{E}%@r<G<rw$<~<n!<Dr<l*Y^dh5^_B)VI(~7`<EowV#hu7!dQkMfmEqU<F1!a;ZpFY5laG<b3P%H;J(aA13grpQ260zJo!VglQGl%3#}jbBa_X4p#+1Zs7#z13I8n!=f;@vjuCA1xS$UXWL?jrwgoURRFDdnNRMuMgKU1X>sThm~1qPh5(RR74><GXD0bke|M%5NB*+=NOQIpC)4<yMXn3^8HkT8sIPbw1WIa$G<b4MKa;BF>7--%{AtpcOg%_pgMRxpU_lKa8)a#?-{kh1J`hQiYzyDUjB)9#PB|~C7(p`{=r>qig#u+{A_SbfNl-wts$HfaD^`5c5`{Q&=dSuZ(FN+5TnJ?Qf{F%CkhSCL|86NS;_1l`RqLBIIPN=)QpPXF8^q+r2fDgE`AaCy%iktS#1_cYe|ScLvD%Z|O4wQf7CAcsH;B|m#pvg9@=5}a(Sjv60afe(uoTooLOkICNA}{*U<uIz!82=11^~E)cq>92oUbxn+3*v^KVXJ5#Gcm<O)9?(LP4jDnhJ;GC5B(9=#%2%&cy9mdc-=3H&8f4?eE4DP45YE32aVqv?FA}-V?2a=PkU?a5mnvGahITt1O!g0WI|17SMr$w9FGmMLt2A{nU{X8S-*2e3-J_8=wk+pcXv&;QtF<xg8oHlvBLAv3pNIZn*!OdK5Y@0EGA`EKe9=t+!6EH#zmW{=$9l-CzhEth=N1mfzPopCaswobK)fA9<D@y<qU|wja3~G<aFtD5~UOs5a3ENobO&u32}#3rVFEYu%DpAm%9n_^Dsw8dhoszjg&%=M~BqfQX+kVGy7ruP0M%6X5-?=`Yk?#csqgSneM5>$J%kQDG>*gDWk=bcPa4Ta&~(?80KLWK8V}-!dS0g#R>9Tm!zIzXzi1He>Y!X|Db4ah1|W2@B`W%V!b84<l6IbTq=L{V|;i&MJ=MiEA-&T+AT<oCm>K<}8G?D_*IgM!t_Cv|AaVagl8$(}y%XTJ*v4&}t60;0cIIEH!>Lzpha;&?*v+K~ocdi7?lS7$m8${CSCfTzG$6wnzj%ELDbb1Z>vm6+!UE!_UspjG=zVp450c5|I0&At$q2Y{x^CDQxLKE%YT4$QjQWv?r3%36*CpjCQ0f(qjKagNW5Eu-=-XL%7Z&-5^;>$Qtbp1x^G>xbHWEPdnqGZX^Z;D<TY!Lms0R=_7yVV9aGVTr;k|K%_rpSM1386+z(=#`khkplZS;)Q&<m=x@>DHX3*hjA|(??DiBc?j`31_bm*FJ@s4MfyOpn2u9?Iw)9gew~9?Ut&-{8r%E=A$e#~bAOkmGaGekzW9mdUeMGp4qRcoED%ugkPm&0Bg2$)}G)hqyAZ97<*j9h#xDY-<$~zVwl_&5Fx&@WLv6Moiz@P8evI|bNxl$p|$(IyVFT^D=#0BHrIoWCo&V_n<$z%2&o0h^(_cPS0^>aWMTTSk3<BkI!n0eq~)x?rWU|pJsV8bdr++{A6$fcRA=QUH2ls}^5(OQy|9Dp?~7oDp+nIwp5&1+^n*6#9U64Xr#KQ7Q5p5%w)NvW!qo3mT?;{QGxC3g$n_Rt>_U$6#WC!&NaR#DJnANthwkNzH&n#Q5g_75vM&apQvZcAnyT;V(bE3tz6y}1fMkfm?3Q1FmqbhLcOJw0Yh3)<hXPxvIetn~E4$xPbuGQVCm!M#aXzdMV(7R(ZHaLkDz2c(WJDpDAmh`PnFDtB>33Qd@ps&Fp#sKps~t6wEvIZ6<m5DR+U3iz174|S(UOV8-#4-6pkMdlTis-3UTDdeU%yw~|$mtxC9KPQ|FPQ5;CE-}UEY?86-hp-~!C{CP$6h|sy?PLViFSe9aTh?A|<N*L#g>kA+0fNo;)LpN1j{)mYSN=vmL4%ud<lbL9wh88<+?OyIXo%H)TdFM9WE&m|Vjm;}vs4Qs$Zd4LLcf<j`%xc<yOk;^L~4)lm)A?$xq{Omj2^L4F<&sJU6v+#_i^Y&7b95lL-MV0lWc^K#*zzIJP|IJ`eXz-zFAsiiG~USBo#7y$h4>y{Q58#y}#L->+rm%vukGi`JY7r;3m1N=GR9fztJWx$J|zrN)#Ho52WK2c+Z?8>_tg6HUQXa!V>+IBb|)u5ic*Y{BUL@OPrxJ7BEcIOa4b!u%l_`JS46MMmPpw@pX3KwFGEN6u%!iWf(fX0Z{A54iGDr*OF1*R`-?TEXforKP_G%QqpNIl4dct@7em%jlGKl4&#IJAE3)#*Ii^Qm^dX!BG=3ard|?Lg#pydV}X0A5HI>N?@Vs3am#XvA|#td(w4dXdYu~aUIO*EM{^{uLl4s&)B;GUY#r9lk?8Pt=Y2-Wh*^dvrH<y;FZeq*v%P+@`&P9$hjdsGM>L4G-&5WABl}g9W?I%=c{s+|!A=y<Pq|wJx1EdmrbSjy?x9IFu;BEr`a7#eI<)jf%7y8#nri)BSC^zbin#}a@I2CF)c&8YMrX+m|9eTD)oVv+2Q4k+QiIi(!frK9>E3ioGG0&UbI$2nNcrTU8U*!tK+;N#WLl)0LPT$q?NDB%`a&vrJ5Ssey*At_PSJ>YkwAxFSR2k$Twve=OM%1e#!;fRvUhLBQ$n8ymkzTi>X8!k4fNL@XJB>JW6vof=RtYPNP@*L(rH3kq}MhvX-1lVVqShGBXKD+vZz3K9D`z}?vQ8!B9{%!h&BKOF0nkG&DH4zYP(3=;~VVueSt(tvYmY~s!5L`vXx9?c{k)Iw05Q*+EIE~*}*I<_Rc?M@DqBs7L<a8C~9m~)Ul-%UHQH2p~Mjlau6vccN!pYXSsUt9!u6oUO1>FpwS!Vw>`;#uNGT1J>EtGB=ox9g;54(<+0P)ffdj6+Bgrq1@khsGAz7>HjYE_Rq1fUrqjKm9)*cDsij|Vh5uJi!FLmxUGR`zL2+0#YjN1#D_kAX0YBa%uRQ(*Hq-Qj*d<^kIZgdS6B;Q*EvK3?h3Jz8Q(hH5PuK|aKwqb2;4^*~EEvH$oqn|0=}ftY`zTwh`%!{}e@S8sJW!|q_p;#e#Im&RK#o-A38M_+>m${UaZ%Q*SG*R08Q^3yNDxw<JOENb7&uUgQs`}f)!!J^!<-M$G-#&8T4z)|s(%X=BdB;1C{yT_s=6H@tpc$pDksGqL7Y{Bxl}|h?o30&VQ&P3<w9)IL{#g76H!%B*7)CtI4f!0DBfX@%V4@dcjECUL4}l-*R1jD>5_NWHwfcK@I4M@3z)B{T)}PJ{s=Y@Dcn$bh(cVR3E9k)OQGnEf|-;gBKm4-wv06>K|M+)+m-WjDRR)E5)bE%SF{LQ(#^!OEYfcTyC6XOO;$ksy%kkouEO;cC-mFRJraxLrWrOO@{M9nfyj6^5W?aT5F+{Cf*d7VfdNY21E#8DWO$U^eqF)@y9bodqXk3qlmbW3&U#Uf2MpmTfECE%s6izIrBv%IG!%mvxh$fjEHSCYcjW7@g71o6tG^XwM^^)u5LnRl=}NS0YiZ}mlkd>jQ8`Q*Dr$&Ch%iD}{@)0$f+#~J6(>s!E`-N*z)Tj@6;<C0g1hUs>bY?Z1zv)eLRO@9;utjoir82FLgpH)&~1<CQF%wOdexc)wV$d2e&+1u7LlXeWO^zmP?VWTVJ6DSxg%iHLLk}{JIXusggOGlf)A<XTc;h6X27YMCCjB?elIfHgzttH>d1&RK_b?y9;*+IJ;T&dAqC-PFJCkXE{15G+T!oa!Z6>x$>w0w)fPlgdR^%*6cb$*a;+-EhU;ekBGs-$zN4ARy)!DI(4mVP(bWpDmV$Q!5<$2el2ne)U9)Iw|KHDmaxEh)15`wt>%&}5`w(gIFWtk!@oiI_U={$W?+!zjC6#B6?BCD)nwGySh)4<w(1@uM)5?9GeyUXz?s3+-1e3PDAZfiG$r!yyLk3Z%m`Uu4FU|))!YRN=vHOw>p=kgV2m-ijOP#nV-+$~jd#2SAhYWZHFTe9;^edQQ5#h$R8*xWc4PW_mQ+5owuvuU6@oK$edR7Wtq$!I7E^bR+TezgUJn9Zu2yImF+`q~g1<M=HhW}C%BB|#$mp6y!PJx4jOGTg+-X8)e>CAK!Nsu83UD<H#&>ixmF^?c@4~hA-8QFZ0e`X6F25m`df7!7<7#C=32@a5c36XLYvt@Q%*~Z){Sl2z$Oeij*V<Nmifanxz;Lf{-Qrei0$vfkFd~3_73xPiY7Rrix`E;Vlc^BQmJ?scW2p!uA$SGDo6pA)_mC>-$Z^JT20b~(CEv=(Ef|`Iv^g7_h<%rY)8q}G$>p=C8TJ--yAw3Mzd`v>yy|u7ex!LLO6Xjd{rxK9rd&4@N4L1(@lv!24W0bLKD`%Tq+}JRKyx9Xt?fTt#2U``S7zh7pz0W#SL5D?I?iAQv#jN#h`1QQ-d%@f_Id+00Jz(KQi#jk<2rtG^;kElutRvq-VzmScgGR{N*h~x=L6_z~G3P=Xp;rBP2q;iv(^k^ulYF2~lFHcut<5l9CP)0-2PKh1XOk<?qaDMSNXiqs90x?@Bx<^=aagvBM)FytyouW0ly+8sPY)w^$!)wS0%w&&@G3|Nuj~{ObkXfBSpAhGrc)GEOI7LaS<d?dgYV^<u0gk6y2g3>+aTTDo-b#>Y`VHa{&rZy9C+UER*kN#%M&~QaN6c&>T`o7^opS}3Yz`qT~8*0h6PtJQP&<6L^a4uHip@Orm}ivPylOjAV;;!-v#=&9Z!*YDuN*=g3$c)W8eo|rmMC{awssfKI9z#MY!)vg?oOmWml0FmFJC|fJ^c)Ioh4pW)E49?hA$TxI^z#oy+$CI*d2vUwFl7ML{qWq^FocXlYcng@cfSU%QVi>G|3N`n{{z`rFjiW|WS`y+pV>-Nj5xXyyrCbf<lg2kf&A(*<+zmN^HLFdqBTG<C&PokhwZPx|_>Ap%9HI8>?1{>uIM@Jg5GBp`ve2h~f=quTtjg?pnO>v3j|WOIhI?E`AtPqQb7?->@tYr(4Ef#A8KJt-JMJyV5>u5Q-jXoTydp(<-&GXKA-Y~loJ17{F--E5P%OK6a`8$WFH&X9ZVa9H|Whr48>d@0{Y9uwi`6;Ym!o~&tV_lXh$=FOfJDDju*6^O)|Xk`-6czP+qz;F~C8D=L1du@1pEUx&65RIyOZrVL~UwewLoq*^AW0GRiop1hDohdr%zKP2bO(kYyl)N`iNbLGe!H8hjNM*b@)Kmz{i(9!&A&(~u1)}dj1-V9&Xj6wQ8(0dfC~N(Xaia$?KFIN?96J+2HSq{y0O__t=R)qo+}d{r5$UN}y<p&=IGM=`mVYdm4FMyCuWl5-jA7nz{WkE)7L}zHC{(TgKI<iuSh%d@5q`<oIVW^XZ19yxrK<;+4#0kh>maeEJpy&t51-aootbtU?tRVXv!6(fUZ?;Lw-IGS6K1p8A~&W<zp@o|(pVg1Umr_~U%kHiWFEhk*kZ0%QO>brr+(&rtY=q!ou8I1LEZAZQ$Hi8R%DJ0V8kXA2LUfJ;;|>V2_LY->1r3?xU1Utl{BtN6k0}O!fjbOY=I4bK0Ze}_HKfipr=+mM^wcnO1^VSU_(PhDH*!{j94SfI#6|m2H@0Exq6@+bXB*-zMd)5&1IWC$Z|3<MF;Xo`VR@HfXMxlZCtYb#0S#|N+rk&^^Q|qO28vR`Sz+L8LA8q#U#D)0H57Q#?N)EG*zhUB#tdqA-hzxr?_pKg#;-;Be)FSF#g}|q3H>q8d3b~{_lxi`*+XUhvB;VT&}A2r8;ct#E-KPjZ-ce6`KMzG32DO*9*s!)hp0HW7%UNZ=q$l(_TT*MhR{bs{uI6<aX>7q@*<|RGwtWHmF{xQDLD%D~;d{i)k|~GDvWzQ{qSPF;$ef8;9YkzQ?pON)M|lx913xC&T}ZqSs*dH0}G6H@?B)0YBK{-*>92n%_b9iNz9WelTL!-Ne*>29Q{FaWv?9b;N4gn#1&FeMYzHbkFn{g(<2=AUkzwn6WSvlVLe=w@GeRZmw;#*62I3-&7E|Eg7t%CEx1XXdwE&C`usfy};@FF~CDjg)88>WCzCw%Xtg?oy17Q0AEV8?FErba2xuz4=fFpVqIY-Q<IWLX~FQ|^L}RBOLwRS<XJ!`^@8Q{!xVz;0}L)2ga{ul2z>W~E_i6Bj2q`pA~YT{@MVHCQ|)JHr{QJAJ`N7GFpZ~*5&UeA00zbY{t6_b838mrFLyqi84iQ%&`!<pIub*2ML+%mpA=|QezBq3D2DFO^=5AoWGK7J)PxO!T9k>Y&|a|V!+1yT(RBeui(_&pVVflU$;Vp(ie2$YC(k7vI<36n1>VpvBN$ULj7NZl_kiLqhEhmz?Ssi(Xwqht4J+}4H0>D$K~6WhQ{p2$8-^0>sJ*iyh}%YS>MLEt80pA(R)FIY_?4Db#)8tabdaW`<;1Th;<XB@qI1N~jMrwcxy=D`1iWhq>yDmqYa<Mm<r@A3`Yw=q@xg9{#`AS)yk!fwiaU7&PUc3Vprurey>{b5@X6bo?0#)3P{mU1P@+9evYB?2)if1ZkNMhJ#0D$_Vnos0(O8xZ3%^ELu2hcRU=ipV2VSGleerc-nT;lmlI2+0EJx1+KNS?95kci5izk6r-h9>zb{@{p^X2l-q3|`A!>QeV@VtdVLw{pK_PomFK0GE>QsDF3!tVsTB`%j5I~MnK^w>vB)01UT-3RH9oyF!ZpP6kQxCQPq!NiKCd(jeYlTarWk*wNLy1X@o`C9wi8-=;7Wa%OJ7>fX4>QaVzJ7O`=f7*vVz)d|_Nv_DCoXD#Gdn%y-Mv#kBEiRh@G@c5Vs6_>jS*xGLgrpp<;9=zY7G`{eJ;Sf{?VbveWV4bILT#GxtcVI)LTcq^iXDN#;N@NBYHb^UukU3X0bkIb!G5BeRx>Ns;LvonQ{Bq17aFSCUkvw>kTG6D)L)Vir}a2bdr<2?ILa~gf7BPrg?mk`dE``do_=JcIEIpgGvFCiD)n@;J%WZsufCfLdZb_}Jdb@96UT}38)2^wAZXkT;o2r`Yt)6Ax|PKWIW<P>frr)|Qv2x%AGXAqYp^whh19H%xDVk)`Jle2gHbn8iGNMBr^{I-fG0bw!MeG`{Ut?l;4DQs(?uI_;MMCTgID2^!dh$884hP5sJcWpj}2{Fq7hZ|R3XNf`=CkE8hji43W=N61rMNuyz(By8kTnZ*M4^9X(Rm6NuMFV@g~DUMg>bVn;hI;Bw-d#KnHTI%J?LOX#!PdO69`_eRvTH3W~?ZBh^y}(i0{wM-#^DU?y99U%5&AY8ut`#dgPu0e1oY;Y#u+p~|BJQDB}z`_T7wZ9!*MEVfVE!l~FK9P22+)ExPA8(?Cy;ex!1{14Gr5S1zRN6Ofe+X{ofij;$RyTz%8I;3b@a^D4$qb`V*B5J>Gp<)u3uD40Xq@V{>SypO*q2l+3&s^D{E`PU+CU7a=PB^e2hKX#Vn?iO0J5&ng(L?~IcYRGO`Yx3AOP&U<xJ0MM2^+g%#Kl6W6y!D5J6pn<E+4(W2v}H~Nc6ScJc+a+GBF5sF+JZ*gFb(n6o<s%w7l5Djf1OvR%<ICFF;bkK@BNQHfbX`=x_5=a*!*h?4KRX87;QxZnu#8fa7Ai$#VxJVgub`LW2;uSbNkTDS^8}Fyt1A*;1q^NzKJ+%;X{|iZVshGQG8)>xDw+(`Gj`npo7pKpX%s0#bnGZc=8Tsn%}mS;X+<IG`vrB6>sFdZn)9C4|r~V1~qqz6o<jdE$J$j7(AC+T-~uzs?tePgSX@5LMJzjtz*<P(OBBBtU1Rro?x2GJ44@Sv~i0mk}*bwHKyJ-sK6r)$kVEwr>5*D|J7~Xi!yUPs^`)wQf6o=b#>^Z!m~`ivU2z^R>{My_A=?^C_`woQD+bKvV5TCt&@8GLgv1c_5ByuTM>;T7)?EVK?gLlQb6)5@_jxNGBS`JmCA}*6e8u!+nuaRZIe`2cG$n>=!_nBW(iwVL7D2U(uH(eH(t#Y##E|?h7nqbkPfF^@J%Qx^tbD3tnXw>X2(oCba)#B@5bapk%wkRoQaYH0Xfpv#zN2cY9jP<2DjjWp2CqiUt4&Jrc)X<&-I>#G|RA?J|#`A5M)sWT4%DMHxZoyjiRVa4T=8QGXUp8@SF_C|E6LgX_c)`ft!phldPP29#`;wU>FG)XG=p3BUeC$~%yd9*L-1HifZv^qDN9dW(DBj25w&cqse13PKiNF+#FDi;pA8u(;z@JNblG{+8yYBYV2sV&!S4sfjtW{WBqQ+&lv{3I9F%WS9v=49DoPG`zPeLztJ!IE96w+bA%tj&$~7X93TH0N=Ht=LoXFz0{tjKM+k$PZT53G5YM(q2IgPuTimIg>P@9exfup@{o@Vs)KwH0RdKPcHka>=jz@Y`OHxQz4kP<NpY3qrp!V=4hkj`gHgP!D~1#%Z!a)#dnr25)3#-<Fe4Dt>`*4#GBe(1Zo61ftj_O*#Cxu^V~}1Y5-lu>o_Yel#eIhmolE<{6T5>>ET4PcA2?$|F-|=%^u0$)ew$~a`V-iz6o@HfCHdzLEqQz-J}~lF!aQ}73uu}0ym-uq)<XfG>mJ`ZW$~6IgZH$rT(XUTjg{&S^5r9%n`2)hHk%2+D7nfkhqSUuFM4bld|@#%4Q(XMCph9(sQZ$rY5O}$tX4J|oSyOCEl?_JRAW`PFf+T;&1l5d6%S6ZktaFio-JQS^s2o;S|?e69ZIb9qjTGb2<|h3X`)$Ws1{RH641ucH0t}$nT=hYApIp<QmOr!h*yT!shh>BgF0&#b4qF&vI)0M>ysIpYtKeH#^)gaSJEcBki7uy1O*(p*<+^D!wrBdVIBq7Xo|*v`%oA!{J_rpqEktBW!C^?T!RyrCX>FbeHc91$W>n`xX<T~MK+Xzm%EX})zT0fBYw}~x#6R@@cSX+2wk)dOqBL|0EXT$sOCyGayR{G$(M3xR@#MG3}!2edy!;{pRuwjU3a7Rcc>c?jAaz`YQb`X?^O;cNCGYhv&^*Q3KOS5$PdmZXI_@!cl%#k>uimj`%oxfWi2>Ru&-vt@;3VzT<&HXJ~^;cUBb5Zpstx$!Ym#1I{4H3!UxyU55b4V2$096ZpvB6<mV@Sbh^};cN!M&GA+gefe7fNdn`%CkVduuKOA9FFi71Svd8iQnPt7;a7od|Z^2#oBguGF;<B<{p>^zVE_yu$UX}jJc~QQOJTL1Ujc=kaQrrjMtsz2IDr{3DJvkWw=EkqWUtQ1%>Bc@0oyL04!yTaDdkX*w<9lR?X}3-(-YCij4q}ZA&sQ7+Ke)Dq74=WuCQa=;bu~u#Y!rwDwHZ9)T~wO_7cjt*7||8sk$Iq1=0v)~#-zc+S1I3sXb12<PVu=n+JA#gDJ5EDgkcZ6bu*Sd)Q>=rC{JO~!l;R^9cYwrlYR`KkeS@0CL`T%hI9nHPnc@Qz!dGf^sy;-WwzQeG|ow|7FbsTS!fgJ6Z#D93{hs#lxg9tzocE5@sV@NB02}g?O3NvL~u4x=tQKXPv`@A#89QfpWiT%tI77&-bhxmkSk;P<^cFh&F*Yv<gAW1bo>-T%Y9G}WUvHk+TQT!lJxY+zu}55Q3e@8^HOL{KI=!DgfkuDgd7ZHxo>oMLap+H?T-&6SR3O26Ee!`!x5vqyNz3__nCjNo}TmXv;%&kayn>pY3WjT!83DnFQJrI(ZB2@7OBO^3#s*0T5sJ+3Vllom|3oN*}O>g6vt^EwbKg)8NIXO6wH;c+wb#EfO^6-`4p~aQQ51Ct;GEDwh_Kt_DdZ=Bj$U|CBC|^5)M+9V=duKh7LE=#k`7_HXZCV>*IahJ^@5|BOg4SLDstkK!vFG08!ZKGej}txk3e`KXyTt33f<o?9vB3lCFoe10&pG>h)&q`XAbqjVVSW@(cZ9Lm6^-+`w#M1>)~}s{-e^^`oCkn>eYlltb?C#QTzun=jiUzCYu*80DRukYsyJH%w!#Q7A>+{lyAgNTdS9NuAC_1V*U>?P&}J50+P5uAv`64<f&$br&q#QmZCQ6*E(BcrudGmC|>xqTM<JlwS9l1Vj8xXa-%Ji%&nUjgTGYiOJ01mZbp&BaBoC?buAnx)A0Z+ButoTvi(?M^UE8XPmr462)}x5O)!k*Nn>I(32iW18Na%P0=F4bX-?Tb3xHfxdai^d<YJQ=gM+^zA_TlObB(yu?vo%m39+A%+o+^36@WoAvHr%NAKI96&-CLjUhXjDl*?s%f1OoIu<Of<`GYoHIF8kPKM!Ssm=yMdWe8I;6p+uuNb3kwnC`9$s$`l$)^vLeFZB-8=k;b*^KT@>%f5zu#pF&OTN-j{c;^96tKZ+sCrhmX%()Y=XA<)EsVIWS9SW!U!ZR?#Ju2uL&8OQT|-B>9XwJIb38Rm{(`Fo7=5TgFd*?$8Y+W&WEk2U5qwQvm_&-}oH=c@_jjM{)V`afEco?6pDYO=G^<Hzxqyi6Y5{?=FhsMzHS-F-K9*WkJ43OIghgi*Vc4z4&YS$WL|*t6PVkR7fuQe#7xU(9@Jc1J$?K=@Wao;qA#$~TW=8@BjLnBQh9sui4dIQTY0#V*lsTlbm+E{&6P0H{vntAV;6dmr$u=MT2_SieHb8n_%)xZ~PJZkK!^lU)kiYcez#LlZ>ZS#dgNrQ94=)Gjgj0aOx#w&iLQ9R16Cir-^tIw!3||wKVsmeKX>M$%pNe!oz%p9nGZn`)Tvd<><#FPD0V{lTlhPJi5+~SZF|{FXRI~N9r!6v5ic^^<S9NIIB~&DxG^urBMODFy{Ye7Snambv>@--R>dgKPgZZdyGBS|=d^~i-+*_HykaCJvOIA@r&6)LV$MVF35j*KBa=FOX_2R$vZ>T@=a3a90Y;iN*LLpQEc!4*;H_Rb7t*P5Fm6(Xq2a`>bjUY7|p5oOAI*(2q?96xPry|}|Pf0tU&6l>v%9Q4w5b@*Dn;0Y@8Z&A&4iP=%IK_^*L(SdPTK7pqcF<&qb#EKw{HjuxiMV-f1ff@g>b(;G>)mS2CY`94)a4Y}In2WtWCaG%*lQFc%P|44Ee)Y~CQs@m3XD&0Acct@)o7Lf%}q8P1ZpB>pRMh0w>{kK3pASG(vgR}v`xRQhJAjg#B*$gO^Sl)(<A<Bm`F{Xbz~uf(~FNd8?EiZ|AhV&eyJnJm2Wk11Dzt4-Crj6y6nC_G>p*Ej=2wpvKvF%m7Ux&W^!^c8#PQ@<?z*@_U?WziGTG)jG_5e-Lh<s>BR!oT2-odrB_->dEyIYL%`eRQC)P!yh`Dh;zHIn4E%pOYPdHCRx-q>)|k6kw3hpgb&IK*ezS<&<OU8PlOyxd&Uw@tT)H315LCx%<e-4Ns&~AP69?z&0rrENn4^k3F;V5p!YmqYc-VLMj)}{nB?KfgwGvfUO$$BcY)B}f_UlZGuCifpD!L)#n>4MCrIwrZYf>SAGTBBC&z4z43BaKR=vs`UE2VHn*J(CMT29UY!q*SdZ^%#m90!!|d;xOM8{CmoZ5T56c9)yf=-V4R#qp9a&yrYBTm}NsYf~(z$B|68gP2%5f{h)Vg1(6?%0{VsCo75=zWIH{5^MgYGyM7a|5gtN&i#Yyd4auc@bC`zAmtdVXGM7wJMKxK)KryxaoZZ{w;I;I*fq{19p6G{!;8Gw1Qn+J1=q1@294$%;0rB>$0{o~M;Brk%CI1_ij%EYZ?tx%gDz>9ioha(3B^HcR~3H{ktY8$msMK~i!c+o+G#(jA7$uhxXb}9i)E8gQn>jW^17l>6MuVD=x0fqNlpA*WvvOsjNleUvl?pO562$KAjZ)|TXRUu9+S($c@w~9E0pwdcINpDpKdm8hmFc>Op?izBO230MyO8xKM=vonDcJAZ3SUf-Zncfb;-axlWjbCx-xp$T7R4}LYy6r<OZx{dF^}fspZo1*QMlL)<qR&y1k6pdR5U~!2N|<p7*L=dO$T<(vVxzBxlwd`L0guzDCCo^5}%;=%FDbufSPOK2CgLHa55^o>HPj5S7W~%G4Y+1@F{LyXIY)?nA3>?fjcESNcqUXBTY0k4`J$f%Z8URd0h;is=m|0w1jlSz>$k&CH;5ebIjAKB+uLte%@bwsk=7v2w@pB?7waIN{Q`iWxo;_$Gq9WGvsD8pTE(sBl~MXm<!zWvI!3Lrk4f>Op{5tAK+%g!Z@declFR%k`zmsCI0~J^@!be|^tC0xYy{bblEY>u4DP*EI^^oSvgK&L|og&^!M{Pp<LNP=4Uh^{lFd8*Md8EE`P`9ShbdQAfAvesOG22OOyTYBHyL2f?*RTqYrP((;%)#)lZrZ1AH>i{tE#-YQq3_^uv9={mLj0kQWlrv>eE547Q2c)-AuHf;TeU64e<7|xJfHl?zo8orIR#*z^>CxA4_lOY{(JQ0+fgyoHhKbD@JRXhc*QgyOJL?0aw_53n9)RKeWgc|k<Vlt0VzIhSnS&E!|W)>V&>&513AT=j3Y)zTA?a<8;GF+q?_$u{bp{jsA@luGK;Nf!lvXdB_oavGHp2Y4Q5a3=>&rf8;T>iz;vxPI9&|yb%As;vy$*9PfXL@dD7xx4djSx*W3zN6}FcPs=_x+m9w0ylK`}k9>&a?fT^rW2H_=JrGCGnvU`7?}<yVxPPY{&0b#cZqj{ao+^P7QZ$pwAPL5gy8EYB|SR){M4p8KQdQLe?1gM$252$1Mfw5FzvC0$g}w9-it-!=Qn(KNy*IOi8)Ifd)<IEr2+Kx1rFGe$g-Ur^63~P*aKc#jrUPWp^=3^y@$S&2W@5kH^fjjAY`yPtnJUgN0sr;`oWI))S8R1%)P_w(B=1M#r$8D$Go=lriA>Q#1XBjZ5PXqM63U7(tyLl#v|r<tIJ4FxNZ%qET)`8@j}Pr@jiH-|ElcfYodBb7}gu08;m38aodvpCf`|AtYB1X$Nykk<d1jwuuH;LBb<Gav_3qPwQ3^1YM50n}8<5vfyR`=6ZwvB#<CTM(o#W@q>|{t$8e=8d=~O!6+3{w#Oj2=z8%4tdST`70I0yrI&d{62Gg%0LWPKFdM9s3SAOUbT9kpN^%xB$iJBq3{hmdm4pne01u3$ctnKB*dSxC6+3<2EzV8vTqL3}3w)9=0tmQ~NJzc*U)mpVx*7n1r_bD-r(TfDyS_?Tb`=F8YcHtCmbIFwnMBU`;DDErum9vDv7X@#%Xg@jJ=DD5TGGD@Wf=o6xaj^v0N&@%BB&;m`pS9+8LZMmv~_DMR4C9}e;d!AUjeL{48ZXdTOkhwv{RsdK#umM^WSX9;g8CIDdt5_R^nv+kO$G8%yW2s((qz9W`irqI+SGVQ*2%18|t%JOTOwAff<R&Q(fZnk<)=B0Dnl=Dc;G;jQ^z!_H|9C0{1sYic)UvZQ1TwV|Mz0t)UVd^i1>(D;7PFqV9g(035oI!E&c787TTZ;wCmV2k8IL_l9R0o6R-`3k7+tc<z@Hs0i!B4gfQKn1N-{#7e9EW}&`;^=1RDigy7^MK4uRp|{Oss^3u@jm_5#3DR2Ig5I3jJv|G$(Fi2khmU<lFGl$@mb9}D;E<*8BMp#UTGgc?-4ja{%2vttHTW;%ICd&yNuRTWP!pH(ocBpxoQ54W%u7NYG%^k(`7=^sw<)%CwTc>~aGj=F{ra&Tozj4^OTUT`xfHd`oZ4X;)+VY&ORDb`uZI%9m3+cxRpH<@ymP{-XQzc6or>8Bd2>`HEZ`fosQgr)pVQI<t-wewI@+B%)gg>*d00%6IW~{0Lm3SfuV##i#;=ldd^KJ)i&YQOQ&%M|iSS(j>}3llEPf|_)Ne^-hkD)dN?eC+u`X5Y;u4phfB4{DJqcP~9k$lIlcNsE7pR>1?8+b5Ds5q;u0W^M8J2{1U@1JTO@~6fWtu=~Baf)PijVc2S8nxz(4^jcQB;X#K7>vEFVYO_W*7~N$u{7h4~Kg69p)T<Oc<UNGAVM&em3N$)wb^|cw5nn!7{Wz54doaw^)o)%cTRqx@rS}00m(TprSk4a3ohV!-ZnThl#~4oNB_(v$5HGBbvrTuNry%mx8INuFxkHk|4dy*Iy$PlR!I%v;pWuS{yUb@H;Zx0b3zfE11MTtkeGooFTAa+8{__ke%#uQn`c;SK0%w=0Mb~XL-I-Eg0r4p>l&4#UwpaIH_sX;$3JNcGy>RY-&fh<p91rfACIf5ethli`3@yhU(5}PMakx0~)fLDI||bAHJKycQEz75U=?VYqj9jv!+js!*T72pe#`bwFb@4;<L@NkIlNjzDK{HK=Mb5<A@-rGPsaR$;dU8SS+PPLsnw|gxd6M<6~JHkhuY^PwXl6Rh_$>Y8#)WoDd}M9T$7DYpfgF5&Qk$w;IJ^HBr8%W~P++F}T^`u!o_IN1z)r3N!yIIvoyJop>prza(VN;RIDDo~R?Na{PEWcJJr?$yC4|S_+v4C&i@@c^ez@o|igf+pw}+<aw2|FkpZ1fp!W&F3!#Uy2(eoqqOoZyP(Vga)mE?LD3gYdNR|Smy3SxV*B>X4JmR=$$M2ldtiRLfGEMipdb5*Xy6l1c}wKs14W{KP!!Sf_=iA1lB(OW_s+<)Yh4E$v17z?&YNkxqI|!q3dPqTo@{BI%WZ#N`R`7JggbOe$RwhFdqfb3hy!++h{-~Du*t$50o5Y<geo3A)!vj2stn`MLmtXH$n*LPM!`1%<2SZ{{Y@soKIPxaDs&n~B{g!`v==0bVdUWQ9YR)5V0o+`2Nd>9dS#RIEvpknXt?1CpMf>HQD=R<)=u3t0#*=&_*H%M!~Y;^R)~crNLIaIm-#ocUr-EsY}0XH!k~hk|FO0c_*HSisec54{d8s##A+@{eBtO#G+6WCze&<cmleh6Dv-)?$V#7W=W(NKuoO-B&h_a1p!@-H*LpzYkOByjOFObQm9E#R*8GXdFxa271c6acL1_p%P<zO7%}LOlo0%>|%bytt-Nm=G^>|M3`Odx9czkPoBl<Yxf2xrG<iVYABk9~9{6=!=(CXw{XNS$LE{P!f<hm+NC8mncDpoc|86lPiX)v1SC!gcbXOB`qFkwr~lN>TE$3GK9^M)y6G_|E9AUlxgYUsL>b`0|FI<E?0vzR#>+zcc~SaM8ip64f^9#<FZ+Dkc7#84YCQPU>()`*cpXHAzxMdeEGC^T@bgWvfI<a!W8nvipUCnKOlR{aLl2FwBQ{mRWXg|UwXE7D1!{Dz7QHYpI!$j!W7YQO6Y!V!V@0xA||OVq*>)>DrmvMh>dSK>MP4pAZnX#zMu%x(x9dbkLKeBC(?q!o)0HvuwpYQo7!VvE&<t##E%btzT>BCeH5=W5tghOT9bM<1ffnRmUIoTawPzcp9TzP$E$n>KtUXud)8iw0^M)jVuniFQi{(j~W#5*yDLZQ|k^S=#4$4~uT9pUR5HQ1jj`f{HU>>{&3ObCQN^dFs#XC&Ue|3+=0e4B*Zp_kxwTJ<{Ph<tz{Wayf2vE`<6SFK-mQh;5#0wa4dr>Xh@n{u69}M;8%0Lv9iMRkoVxo6!N#AfwFqY7kjZ(D0f5+WVx)wYq~Qzq<%`rHk|1rXo~%l5c=um*d~S>T*0Wc=)krp+~}$uE`Q0ArTs2_~h4DN9G!i0||8y!8TCxg|f-#+rWtC*E$5Pfnnk9O7EY*<68`77T!EEa4sHPnn6g|ZdGxe=$>>Htp$Kg)dCtB2Flx_q<9$|adWTg^aqc=wKn$RUYsIl-qTM;((C&J7$D{(_P7;xCLtTXn1w8+e?@s7A~<B1-2-udf5QWtrY89cyaUA@&Gu93=F22GOVZ_t80RPNK#hqW;RISoL(<t_&=YB4wjY5Al-dX!OGW-k5Dm3~cvvff3+8Z0_5rtOP_#;wyVTnDfKYe29fxzZ_VFEFv!UIcy#YGWJ3>vPetB3yFJzr)8kA41Hi&7|Xalnw3W>9X{r~9~U6a+*7H`QgdF^BqeYB?u*?=N74<7jCJfEAQf;sZY#k)JPy-;CTZ;n4bn5Ns8o2lfFk307X>s(`pin#tA3Y8J9-?EgWCZ@>x2e+;U6%_=-_d<jh4^Tlpeu-zjS=$JCQPN_RecE_ZYb>E0kQ3A2%6F28R1DjeL8qTs2@FZv=ZPxnS)E2ZlhZwk+*80nNwIP6miGyxWI1$!)M6HxuzQ}(?=Ao>&G`!ascfU2VLpAd?#8#%A)5Yb$N=NVrphlc#2~{s(ocWwL8PXqdl*RJ3RbT5>&JZvi8+h)%0g0JFwR|8pXhN07nshw3pMnfy`p*H16ot~B?fNP-XH=8wUlJmV4#YgI+)Gz7L6dRBK;wQA+b)WF90QUi-D<qN?UVaE~v)W?xJ{5xWNuel7X~<XB1~P^;CK3rIS<ccHo2lY3cM$qKT+aO_Td+!sxg<W<3*8GuGf=4Ec*{I_p=gGn>AFB&ih0S`6#cwYS<LCH<^ohH?6|^4sn%Q(oOsq6rr^io3#@*z~+L1gSz&p5#%<UokdnB5B4!XF&=PuoCc#QU0bj2jQGZBAmmPt9q%aQ=!vM8z~PdReO0xK%|+U0U0$XWght;B14j>xSrp=c4#!Y!Wfrk#^Bz1j&!7Ur#4VFp_K;!3sT`1N3P@#Th{Wmb6wA%z+vCz`(Xu-ANB|W;33VSto9U8Gfe)SCYoaYSGTg#lW8>PIV5xOS#dO0#oFu0-AKPw45kpF^smi6(}I%fGAOsB8{M7n0n_Tc;sS6!mZhp?1v$Uh32Ezad8Qg`e-T0q;;-n}wIJXPyUCCK$XlOowT2X+^w=)LxTSI@V;6<Yr47W->%@<R#IL&V<<92Y(-E5zE>w)kR>gwdhh&#iJD2mYLs*V|;v1KoooG%>7<@_z_UKiH7Czwnb{l#xR93rs!o;@He2B$m#GRU-b`>)t<aPyCeg{grhxXYv-d>*8k^N^34nopTFLYN@ld7nlD0a!(9x#-kXvMdD!eydMx-cH#bB^Hglgc1j5izzSa%`F*#vWx%YXpa+>-t5c3KpP<?O?kq6qq`Z>tR<<OV8czk*DOYV&IwMUv<I88o-;XID2Q-o3caub)HB#riXL6G$$?OL;OJp%l?5%CSoryDiGN9I1q)RbT&|i`eh+;O~tH~G^7mhml86-38xl~4!Dyh#KMNT4vRQnfic!_6T@TSfVF_dz2n4m8cb8p9(BnF!55BIj3}{Kfkf+^BhS{<JH)ID<`sT<KZENQY^Xca5eZ`BepnDn`+_twQse%0PoBzfBPlE3Bi+47FY{&Bfb&`%Q}DcXN1H0nDLOR5q9W73?Hqy`iJsnOVzmv^%1aii;0Lcr2|Qld<Bu7BT+(g?hk6q-gDoaa_f>XuKp3s#R-TSeNx$vGLB&N4XGxW~{~zZu3^y9FsW?a+;R&Hjd8Oi|c&4=O3st(Bj1>>;aORyIXPMdWG!&j4^gpd=B0H{$Od`-KI7w);JT9c+7Vz6rZzo+ihe5q)`-!OZ+_S&-Ap3``2dUI97)UCiE4nUJH#d;yPW_?`rwbM9Ls2U9mA%tX8&^mM>ZRCyjY6`1>2nOWSP)Dk9GV)>gT=_MpO3yGID*=ym+g0^FJU(a%|?0*ir|=!Ahh%1&MzM3({*9)7dOf_*?w~>qNPfRi36X48eqIQKX0FHY;-3iS42H9pejeXMF610Lh4bXXrA-<JiFww3MqECP%0k#_n=nHLlGho`ka$jL;<g*gXxV72_TRXfxq=)m|Ln=k#G^>!eW~!!Oig8K$#FT-?f}&7h-0YMp0a}jUv`&NN7nh8TB)LPNhKAstB#JK95QZ;y)Ohj>s7g7SMrO@f96(*wNLZA_;?_>6oegWRkrwtC1CU>ALu$GNiScf*uW*<GwXy#dH5*&cFoHxTbw;j!^P`oM4OH`NUNpWge^3!VZ4ZZ8_W75jJgnSc?8rEDP{L@`BM+LXU9XNJpwZhL#(WTJD2oIKc{T*4Wg<?h-c}P@-_NU3nlutB0^e@mp$(TTvNAA2cW`*bN=$jiy<P^x~m`Vr)nap!8+^9GvANT|vPdkOYiBHfr);l*16fg)&4z8(6*x_$oQz;5ZnkbktB|bAms1v6$L^L<2rkQMBV3CcZ=P1aR$yRx>k==>W7%>796!g0qeNR1SRq@oE@Qx4LU_^L(V+QvYZ=y=Uob=)<1+1TZKRL%jY_nn8yu9rCV~kM@$X5QW)RbpY%5<P_I~bVdY*jpbPgYX~9gM*i2!Lb6-EZQ0w+G4~&!nQKEx9y_oiPZCXGm(mu42b*p-7r2o4M;L64Ofaw|Gm(V`K8EN1o{9h&%?oo%w~c#F3Y>yDXC<qrcU5V77tGPt2maci!4nn$V8k6;p*rB#Z)X<#-Dw04FD_Lrvx5@1NkbmS_E@{yVD95KpL=|%`WVUbR}Ln5(xnSwYu@|=FhPxC8@8e9rqZ1l4iQxT@S`4#phs`OVZ$%MXuIzG8;xb$4We-m;G^9kjFgGXHLkv6h1kMPIh;9^r?-zkW%GK3fbNU%EBX2qyuAcdLb!Ae04odr4+=|-m=;l8x7&wI1huYh*8-aS;5k=T5x=zl?4YuTg``&wDc0~-AlXP|75&Y*gJK@$Y%Qkh12V`14%A4n#?#kNcyOjR+Uh`xPJufo0=Tvr(b3tx3!!Ci!tIMZqpi7{Nv)$Alyq$)2ysQPnw34R9EZJC`XDBbhE-*15I{xnfLH$wQ)hSeXKuT@6O`1@Fcy`MFP5K`M@V2sT)@r7#2_H;!q=jhQ*w$ox)kF!cv70q$u~4p2U+`det>N0w(nrz95!^5A0sPa!bB(s$AY%pRSQ51FXTsxj}3jStbHUrb@K0tzn2JyfZ;ei|G01Xu-3vFM>v;;HHyfEzslpP>Fa4~=^Vo82%7;X>&omd)1jOkYg5WGdoM6_s0|HDj?u)&CwkCrA7(_3v#D&q;=my78M_<n)08JM$~85ZCr$q1g78#UGoJc$$s3PF5-T%S`#pLJvh%2nz>OaSTzw5AaKMx<VM5&oQP_gn_qjOdmav;hP6G4#amiTOvjnEn1B8vAPw4YUI9TCGjV8m_8hGN$8Ng<kS>KiWizJN<z?CB?fr2X|5!0g563__4uk=_~BFH8K^PCS-DLVm84m%rNWJZN_=_z!(3|>vIuZJKpZW7V&v<@35*YluMeZEqBDDFMc&7?bV{D+zivk;aWzd6!i1q%|OS}k#f3Qf-nDa6M|k+9d+0J)4av~j7gRwi}rVAK(-RMLXk;RYkn+NElgzETahRRK`aKK9Bm@PRdBxxt1(Gyf$h9NEtNdclDHdam61o}4v3?NPH%%94-2jAfPBpyY_t<g^Plz1z;mv^`nvW&CTA;W}_SCjfv4_L}UNl?lY;hNi-oAln*2&vi(!<4;k2-xUZ{hvOSy_g0Z#9FmtHmJtEsM@TPQ^oMsA0+^kicqwTo;5ZIX<3XbZCvV*iVNSmbxz~^q&1id~Sn!ytN;&F1TQs08-yg5x?o2%^o|?Kdf4H7%Cb7AZNHRmYu`TjC*#4p5(sx-9YHfkIuVGb1<6^=}NB1XM6D0?YaL98jJos>v*#;VU7l9XYHfK0hZ!oT&uW1J_xkh}piae4LRo_6I{%R1yyOXpvzKNC!E^teU5p-NCY05p;)?@4?PIz8}&l5y05*?#KKs2c9QfD<Ybb3BTVK5`_AZDYv&VWrmF+$|gKjqllX9<W<CZ9_mwwCybl?PJN#w&cI`%_&W^x&Liv=^F8$w$$8snP8Lw{-~~u*uF4CVX36KcLzrm}4eh5WEJ#xcxvf*ouFNux6UOAl=KDq}-7@;sSbL021}m;jVQ?;qFFFq=6>qtImLq`L{(9P@r7@9O$j+If74z;BTiTJlwB`fRUzl)x+8h@SzVZVCNd3Y<f(Kxl*n~a>Debflweh&5lIa7xUcBKphAxIkru!lb-LPRW|84>5lL=lgOqD*7Ra2HhAG}Yi9jkl0xxPH7=M#Pdw2>ojccb(2sanS9nw#_&!9FK>XgZEJ<LkPx{P?UH~Znm4&r<3?~fpF6v($z!+;mJTg#C%JXf1ROYFTQQ?+=sP;$2i0HK9P@I*|W1LRUtlgAneZaS5j~5O~k|8se(Kl9QCVUV_s~AdlQ){Ijpcos${{5BU&4llcx!Rzw?q!&D8wK1a9ZSojs|?EtbY#>^^Ueb}ZUyi}sPHrN*4jYDjVBV9!=_VfPDixQCxJ?R88&`LG&mH5xNwZbZZ9KSWV`lj$Fd9zb)H2EfE+K=%4z43o2n5p9fc{!L`@}T4aOdOaxLl0kO4*rjAB%}e)>~5!6|RW%mt){l6<70pvx)uoMdW3u_4wBbsex6>jgDT4i-8G0oWp|cod(fiCRD;_(aaU4V}+#;1-<+KqPQKVbh~;nolJ?KM&`kL3b_;&r@gL32k7T$$JJgrmAhZFa3{ub-c<lbC@>h5;g3$cugyk>2TO9!Wl*djjzP{)+>EeN=a?K!B|;91XyUmp>eyOq6C86<RH1ggQ|=>5;Uvc5M==jgP2e`{TSw2_0v}Xhlp5!Tqvc^Z~BxusJmf3DrTX{WfzY<{FY}RiIF-GPJL@orK?E)bYD*e(|Tn9bFg6XoEQd8JmvKQo9dGgt1vg|;k46pc5*`LA9OS|c(5N(l+fD^NY?De1OHZ!d2#<qPEzF$MtO|tX|r+{bByI$*?W%yDXjlodt`-A8T3GAn7%i0oYp{Khyk6K#wR2Vfl|8tRMmzIsus#F`0%QvE;L;*iU}Tq=5tZcEzH54+H3Ff!Yh04!u`MkxRL&TQ)6do@uwSSZ}6WOYTtO&@u~wk@iD}K<A59PC~_aK+CPse4tYT$ZhSGkU=1K<63Ku!<^h~pUPn}`$>GA))A6-rDTRg9a}`ekxsJWFe~?ISyr<Nhnvkjy4wgsW%J)$sYv9NuL>f(&A#6#d1g+A>@ioMWG}<$WRQeBlvr<JSb{a0QAZoKl0rfl?g0w%1(5dR}LA*6~>Sznjt#b*I0FhUMcQsxq>p?UZY#`aSW-L>Qr91AvXVOA0Wpf+xjg)yrR-l*o!GeO6sv6+ZNtgRIu3AXWEXpOt_T)7GT63NeX26?lymUzfUPqnD6?-r<GIO(3y2+;HeS5<=*eTOE>qx;NG*wsY2;l{z)rPqx3SYR-tbZbP9m?t68-+#!Qr9#Mmf5$h;``<GYAa$wZ&;uLh{|>GmeQBde|{~-wSHAlLG>AFXaUE8lIs!UfCTB|sQ@qV=89P_IcXK4Gw#7;iLFy>3D4d{(o;j6kcLf(U0?p*@^obrnuDmslQ<I0POQJppc91WTpo2V8ZjZjiKf38VvNyxlaQcy_5W~S02@`Php+p-%j`0S3k+?l#?0<iYx!w@pX70USeDw#(G8;<H|^Uu$dg8`ogW8R$$ta1o&9(~yOT+I<{)uBx>+#;In2q$!3mDdA%Pd@R+?J%=HV9~RNiDQ;{ME$5BsCFmB?rXe;SwG9i$8Eq1Jb_rO{KfyTN@Aq8rienW`jmSnIWH+)Vo@WkC2Qq^&W3V&dPRTG}Pfz=Bxt62sT*d&7;)<7C58-JF1uo&v$+#QgQ#V5&~oaL69J^e2fXKu%<KSw1Cz?X9p;Zs9En$|Xvr{zt$dwij0S{`v4K-^XwE+~D@Wi^68KSi}tC(E(<!$&4-YiXt!o#yNI3HxMJUYS0D@K$guD6+3U8YfWRXdEW!Ld}i_W!>YADsB$-a&$M5-ctpg}!`#Y2yaJB!hQ=QFq=OYOzA{2PN=LO0sg|0U=)M+JE=-2;STdu0!`}(E%c>Q!<WuLO1M-rxXl=oGBLB~+W}_7{(U;Eu1`<hg0IdyVml+U-xz_HZifJ%b@G2#W62cW$8PmqHpT-tv9%;HZK+C}7vW0lDNk&M@da7E{Km)?V`eB9ZpcUqo&Dq9YDWHdcmI>l1?E7WfNX$Jc-M=LOTUsjD%oex9_-V0Qn92b%FbV^~T)Nkq<_UD~F~3ctp3?dmN#i8#$(iIRIhyDSHSL-+=*mIrtR#wxPsc6O5u9Aj-0a0^+niQ4Jw6u4LV!!GK4IYlTfj!PFGyR23b#}(l%^|lQNL%dxX}bFc9;D~U^W^TB7+AF&T}X|nCS#8Sb0Pxg>ggf<S|k^?9w^$CBe9N8-6)R6JE|Rw^Thksqj%z4`wk2)bNTfIDlJE!vSzO%qP`eeb3xYZ-u9~S8))vdA?WuU3sZX0PZhKO(@CnKlm;~%IQ<vE<Z0<%Lo$xKEPXK3+??tsv+`inq$lp16{NDu?uW8EFU!{4B2Bm(gnePe@lsey*o0i98d|8X(eJVgMoLFEloOmyjBluv_~`^@sJ?KC!++^SW)&_dWxf8`mZ5tJRDx@!%|O6(AJ{nFhOd^0prh@cbHN3((<G2@#E=G-=mxhKeO|$Wr#>lumDj_CHTESyV670!BLszQV@d%=G{Q7n0bBo(B~Ngu2fj{i!wGhZ`aUWs_D(rc4hsRhU|B!k@JWHKnD=qjY`Wx`S$@petlb_0S2T>0eW`87Cq1uaT@@&AzA?LV2TzHV3MCXhN4gf&a&<eM~h{P^+v!JMkvmf5;|XWU3Pc(&d4|9|Di+<@WrEWwE+P<0fhl#0p0SFlw<9RAAn`uGT^0KUU>13+ox?AEo;KGB>m1%YTHh~j%Ox>Y#i4;*4i1;5B<ia6%)E}`a%_~D#Gq<KYP~3_|AW)ey6vTvv2M9Y<;$+{y%NToGh(3rIyYPZj;+?EXw~SzTVk>XTC3H;WYEs+Qx51&vZ<;h&x>Fzn??jD%YBMaP4_BxlDuUZ?ct56s>jL`kWSHSV^of&+mNFD0b8f=wig2f9Yd?pLJGDXV+UXwW_uDc7yzS3ibJ)mQ>V?h?E%K`O{0G@_Uo+q?-7e?-6Nxnb)0q=ETI=vrFm~*WW-$V!m53W8LeWoEF&KgLMCHTWRjl;=W(%me#iOCv8c68ny`7SW?)59iH~hUnYbBX~hbe*>ra1v}M)A+>w-Oa-(AUBvR}Xq}J(8-#MT41;2@!7aRekboX@ZaTHZLltS-5EkXRm%mxl2V#jo^a32wnK$Ia|lU72oJrmA|X&aqNU6(c!*d>w60l1kO21Sk*FGh|N5Gs!wxx6OtTfu0Ym89-P6Op`=h=>S;O|`O-w6A45X(TH?V(GlCgn*<iP<bN_8lV_(dEG%u`&=}ZcZyP>4Yn@lkne$k10W=mNi|w^nuZd!bS9sPh72FL4V6Nm;DkGMR3mv^2qjWb0VNuVW=R!-xnNw{RCW8d(I<kj;#S!GDTCRax&)O{I3X$Ec{CW0o4M4jR3^=(BWbD;k&_A~+CI@-Y4JcL&eVA+1tOsPBP0tz;0K7pHiEHJdX}6^S0VJ3R4^Keg;aV;d7+Z#kv0X|Np;d9NSRF?$x{)jz7dyTOK~jrdMdKkk!IRRU5koKMJRz_x(cQ)1Ok)7{4Xb~v{B_)LUYdNwwITnjg-oCfEer>J-~+i_<#}R13x}4C^2e+u!eO31#?D?o5FCPE+2}3bOt3KmyW_ChCUw@l(7fo^7GX56ZDu~%wr{MM>E2}iVD1AWy(^cYJ}#TPMs)YE9QO+rm_f4+jYXQ5X{86_tSaGB1zWL-3UO61#6RE+R3rMi6|{Ar4&YqFT5niCd3jb9#{aHut0Qb2n+#dyr*nbWIUMov<U*F^oj*g`xc8_XK5U}iwo9dy4Ft1n30JACIt|q#G1&7mUDGD0t86uqK(xdMfRb(M_@cjd5ULX#+ZucrR5!%iWN)ZX6lAo6p2XCf&?TV1}zd$0$fm%lKg}ilfc1<gON_BGbIc_GT&sPYt?yBq^>_-oA1=|eVf&3b;>+eDBrbNsf=2s^Y!JqX#H5L&na(q`4ms+b<&seW9*q{-ygXTW6t$CmxC;6p4mTInzN1ZVz(SBFU<pa|Gvf9W#-6u>oxFlT5ZL)qMg^ekFf2$bY%TM%CgZ*mc4MAWw{OY<_gUYo^3it%7|%pU8$@gDvLp7{<5~qs#%g!rYS1%G}p$;Fw|?~Wf$9c$V_v2r@D2KroNZ86)#bD7C9@bFj8BwJ8y!Nn0m(3FO@V`D>2URHs@M1eN3_EcK<pp#yMM;Z{0su+DfVC<t^YJllt_~N%8dhp^|=7TkQm)9-6;Q?XB;vQ#$4~N96V9O2JYYmTE7H@uHTIQZTH=OSz&&ueJC7^^D&yWL69Z8Us4i>@%IYQjGb<*u?Xo1k$#6;%jNOw<pc^?@uhR#s0d_p82hPOS<*H)namfW;Mo>o*MQ5&tRXiI_3hGiZRpWUw@jv>3pnYb#2cR`zmqEDKEVc<MN%wF^XkX`hm8eajKTx9WDo8$O(j?63>GVgaA!6(u(+{RCz425LrmUga`c?VPI0wN~NG+^$oRIhs>H-@rOw&6OJjURJUltqyYc{qfh`CA}AHfqv2pQnkGq@<_DxAN|TEZX4FtAPD41QoMJ|30Av6lAOHXe$Q#Fn^E#=k={!#)Bb(IouJdyJ3sX{=!zQ4D-g7J&-H*P`SjE@*O8!({r#TgDR)tE&SMr+9D|nr6bwUUFE!TCfo!YqC+d&BZ3~R%wNe7QSC)ic&$WwVra*ws8QGmIXS7(;|S`J<y1qJ4dumFJj9XbHGg)=Km<)A!yOz2OOifW1omrY^)u5>=$`}$=3ZYtLYCIhnlsE!Z{6m;W}Q2*>9x!@SR8FfeAG-2`FECCuVB2yIBAQgfrZ<cQWU9WPYZoTSg#Heu?%N>-o07b{T#w|AAidS^SkE<&|IkPYd;c=S%gNYWT3DHh^c{X+Ut62vI5yRh^2bpMU&rri{f%c4{Pqqdsulo>65hfA-JeEtvjpMpzNv6w+sLo5#Gwi9JpiYU&?0?l%F@G359vlX*wC+O?Z`b>pL&=!;1hJk)Rh{ZvZ--?!`Jc|P1RW8a1i*e{b^5s4ZjU$Q5WapV>2HZqt&l&vUO>BFTxv^li`UnndN9iW>@Lkqb^`~ER5MkxC(p|EexQaBRsg)Idf>bCp<y`1U@aN-Q3Ewkvf$^HCnRd9Xf=GoedNzcorG;O<*OfXg)tKR6KLA80{?7QU~}u}vEZCmO=bfDihVcpdIlR4fOSMoUU)RX2i(xe6eljjstvi{-=t{YIKYsA`Eh8TSkl6R7|v7>0f7(8|I=m~Re>$QFMeY_$NYG_XmW@P)#EgH1uMU5ruyTnY|Ihy)J@_F0<5+COS>Q|n3$c}crEO=Y{i@N$?OU&5Ujc31RrhWU+<z(s5bY)-rxidmdJ8t@gR_=m?dut8_4M&+)a{osE80TQFn>}g>)WHC+V*qZ%P^TjO2n5NgP62-P9nA_rck16R&#GOtc$erkYYuqtyrL7=cELn3j0`YnN}NQZ4O*hqj<JFvH6(SLDX?KY)y7Y%%SP<STT*LXGXD#I)Eg5eIaA4u%X%FW-8gUC9j{x`?ug;fJcB;+^f9W7n#*dk5{U-utjXQSoE&v|~W68JGyckS>(?{6Fg*)@A}0RK&}J&aYqGPt<LB=q#;R+~hQ=A%(eI`#pi3fS%;vH1R-Gr*~7@3ig?N@XU94ERdp(DRr_Gi7X+NF<GS87&t=|Rh%}m2<qwu$qpV%VlC_rt};Zt=@k2Q&wVQpb65&&EjR{XO!sdc?9^9BUa=OyWh~6AFoeeAt{mSzH`YXxtyhbH=B7E+@4C}DpwSBHDDBzM1KjjvYZ>G^BRp)?$q|j8w*~xtl9w|MpMc_kKKDHiX8mwIeUCCKkkT&(bMbrr8rgEjDHO5@^ExWyjCuR`oCxIjCM6QlQ5O}k&Eq&*$KsZW*ZUPLXEmBvj*TXksYXE6@RB!ZGjFX4N1qSSs8k21z?<c|AjF?GnXim-G#BKpKq3lRg7CfGFO@gsb&Pf1MHv`&1jS<DE)|B({%LR<W@Th5kh24VP!YL{IPLZDz^OVkXzhZx&!H1YQEiA-e)2S9*a+0v2&GE<0S@cwXgk$%s|QUPE+C?CtJ`z|%<2ZrtB6Wx`x$UK|H-G;(nd^Wq#|%8d}*mMiCNzWR)3PMNV5Sadx>h2q<obPu`{_+m)U~2a{PN&Rx!t0)xBuBjz7UiXbeJ!eyKP}>VnhZUWy!H)!rupC!dw3(ptx5=6Z7%hajTjs{Rte+VQ0}Kdj#P9^VWkjb(9?b8SJFw;Y{rl3n!XnxL?dx~Pk@E0}{;pxb9Fx!9@%Yvywl<psU9vJgs$TO{Y`hl@&Z{+8xZDLnhrB!6o9;!OdAOQWYd?`1J#q&b2Fo?b6a_(g>2+Tg0gYywyX)~ywW0v&_~(+XbJ*HRNWnk#3~jQ_xq_A_+g7FY@Tk!K?MiHVw!Ex$mou44bjXQ#>ii9ZulQUe5Y(QS#YEN+gz%a8@}V^BE+hxbu!%?Gv9P1Up*fer|hLQweTVa2uW=%tu=kTZ`*Cv6{(^NILJ<a+b^V2mG=xU6qSU)qTV^s{s?XH__&7MCpGk1FU|{d6CKpLrNmg$__mP~*rT)FU-~%V|5;XrQwi#3pX#QBxv@d5b&(yw+poP=bdFs!wXtZE1q0M{0*ZFbHP~cpGi2FBC&*(#8y8T0ZNlu%!GN`f&m;2yt<V$DwIZp+>VzcATflNMpOPyKEH|B>w!~YL-#~O>)~iu^CmvXadfJ(2IzEi2JMeFunTSPE}-YUknu@tO@a&C#E!c$YG^2UX%z+?xIAvXv4p?Ai42G<h{n|xuV5eQlamSvH8#Pw%|y1GsL$|EEe2Kw3S$bVp2vaiYow|;ljnq>WeChK(4NF3M+d$jA=y_#Z1R0`T8UZ2YA=)k2-6(QA7O$lVnncA6y=i@6&wXZNJYyJCxWueH+VO*~vz`1;sMX5>EwFoQBSQ*~IXb+ATl-O3?&d8U#2j1fU=IAX6V*1sOq_)rFxU-bGCW(-pM!Wcv|TESaAxmlioV(_)-s8qh*Zj9a=}O}8k$d1RX11v4~(oKh4HqL6LEK>E-%gJQ!xSyWe7^$>D(gwu1@ypW5Uvg&}Aj7HvH0y$Y+N?zbD2+{aJutaB0MA~2O0|6$fv(6^PNhh8%kJQ?uEXoZJvGPx&g?gkos7eY0J0PpaWTsBToMQ$-TW*RU{rstSd<{AQ8s||G3>6?Zs)OgU@||&;uECZJM{SRU+9bAK4T8q_pxQ1>@wu+wz7#g5%;rUbOyP$>duT%}V%@1>%vfb#2iR1P+kw5%&w{^UdYCtD!lg@Mv2gU&iTN>kC-ib?dY4`}#DdV%YFNhed0{YRFT{HB>*qTK2WG{6G|aVDHfKp^Bsf|Cu7a#YH9n*#0Ov{=i{VfUb$lr*{#Abek))IG8n+EpH6Y~_ERL|9&(*qmhkkznBI8nfAMs5=0xojsND{N~YQ}@S9hN}})P~Su96QpR@!Z;VC|KFK&Y(D#s)mqCtRLP{ZBZ!GpD`)av<815)s+8#NjIo701!OkN?rg;A6^d0#Bpr0)Y6ED3x5HqTC>sJJkmp-1=lRvc|J**)n_1RU!hCFv66P%^3)p0e5@(9d<UVw6f9z3#H3&ejRRM~RAh-fCp?mVQWWAgAsV$LoSS2)tdTst%Vb|Gmz!bmla=#EsXJ&VpeL{)HX4!HN%*(<eeO#6M(>GT^y}l3hn#{);-e^Vjs`mQo|`UuLGi;1werPVW%ShDPZ)mMFw)=nfdu|+L6ef7Ev9@ck2>0qu}Q{3K3kf|MWD4>oq1kz32p(qV3Uj3(;qCqJ|m~LpGhn~skof6VB^@tP?=##2}iHSTv)=zV_c#l<C1O-^i(=ON%zl$)B!&?oZe814oG?coEj*R4s6@Ya>mQel&&Fu9(ilL1s%Eh7jh4-Va%U(UO3vXa+ftWz{Tw^Piw+nR-MHko{&t$!lkRz{;s0r@_1P{(-g%7UWlb6j?)He_@SZ430qk$ri+{RV%F3?$$I>P66t=ro*=gGEvXY5Puay8jV<m1XC|vTH<e_q^uQq?N2;nLF0tYAj%}%+M;!%jCiyeMpZrJ)A$+kV^&gu;U>4lLX@7F7<v|35aMg+#*5s7hzao(FWPpj-nK9wfYvV8bcE1KL40_#S!%J}b8rk`z7)c@n!~BLo)Wpkq<&RUN{Z~VhgRx@-|1p-5G^g5bV@NvYuadT+){QUxksGeu>o}sy7+6VA5}T;oqi--Ss8^suZAwBH;((zRAYrWL{pvGF-aY{d8)I0E86?wtDQ6sXy4yTT0tkYwj$tUv2fmbl_dw1(+fB;66DY6hCkzqt5L~PWT7|+RYE_>kBJ=ijp<tji2^T~9GPs8Ed{q$QVPnq3>X!Q(YivHu&)K!#qh8r(Nlx-{hI$g3AT&Z$0>l|n6OB+Sp50bc!350E#D^9~y2u(WL@P^ucR|qYVJH8Dhrq(LUOHy-01f=o%bKfPcJF|RGcF8*!^suQy0Yjv>Bo_R!-kwCLFVO(TGgr@5V6{Sv#KxYw~NC&U!s0PU~aLPat4Yf_jD);(_}rhJbC|*cGpOa7w>8}GQbfR#y$(e<)s115Cn4wa_sO?hp(HE|BK=P_Tk#gwAn){drL3xGb}_-VCI0x8zC(~l~4nVRio8}A&XucxowUcIwh`PH<z3e6Wd4s86=2UmN3vTL>Rml{b_gz^&EU29<-v-H&n(r4S{_ciW&L<?k8E=P$(LymI)cF#fU8_QavKvsE~^A>gf#-=xaVrk_OKAlR4GfKnvKx1^#ikf8SX{1XR%=;uyguSMBCFhgj&*`^32&X!l5A>KuEnIOF`4CL}nO@Lk$%D)~$iSOd%$22R!|1V-!JK|E|Op}f?D`Gus5&W0BlIY=-ez*JfTg|8Mr4EF=yP;-1D;0khexA@On6erR@VgZc32Z686sCs-Taxgk{V!QMWGPpDUnmqSVHFXQ2#g7|I3Yn}ymDBXHLJV@c01hs8RxmSg=YZUnu5k$bs$fx6)qta^U|s6~H$d6K4c0SbSCr+{-Y8xIoLG9;H;^wGRIDl}opZT(?$F;D(p-Ei@Egpf1fD`r2hw_Fgd>|>3u;SgGZ;Zk5j!ejc7Eb(I2B&}X=TDujt#|q^G5}B&n}t}>{I(26dLO$+oll5Kf`xHO#48v6EyLcHP?l(wH&;KpW9@_=R5D0MiW_X2u;#d$+FT~ON=rW$j~6_P0@)9{0E{QX2veNIPhjY%c*}fL;2j8shG1;L9x!D3A%GYxDB~#Y*8{|5A$W$DuIth@z|1BLOh&NtrH<D3XDwU*MuDcm(9<-%9`?NLYxP78xrYhwhSnQvC%gc9H#nJcq=@hua>a#>6=id=Sruf^_S%GvC`t}6UfPm%K;QJtl~6gBAgYMNH7S*d-07`#5~F}S3Vz-j-Jw!&BP1&(Bl-ZlL-G2K|-_>w~~;*>znwE8w&zL^LBgNH}V+_5;6{+ahg*}g3~i$uGh?aLaxO8et-@F{##?0Ta<gjD3+sKo}25J>C0-6_>8OlU6eXf8w<yv%%H&Ld`aeLv{uGdKp<o^RT2W5fx+AsTCi=8$_(592;oX)8I(h^&^*hbt}wmDCes*rrTj~77sp$bk}d_zi0gU*cjjI=^t<Nqdxnx?bi2;Ke^cpiXYbwPvg;HmB8WTG^-&|^dA+40cz_{p0vU~plrbFO1}dcHLu+Y9<ydyEfD={ihc0z>mq0)sgQO#NI;Mkvh&Rs4XNFF;D8h*H0(#H|Q<Vpt+(sA1^n=y_aF-zum+T#(JTtE$CpH8r<$@+<l+Wsq`&SXM+3UYA%+X%HJ^a5dmCE3Fm5$?0+p1rr@fP)eR&?30LBFFjA6$Yy=4mKt9P{a_fQe0VGLj>~gO{0l;VcHM1nNJmEoQ?l-fdsThYjwK*q6oh7cfx2rA3Y<+6$TZhDAg{GMiCA#@KO~pZip-U~W)DHNQZ73UCOG#wgx@Rx{iEz>hI+{m6jZgCw7(q>@Yp?&sw9^b+_$ATq-tjXIG3!bW~V#Pz2Vt+?#AY(xBl(-TBl2c1xpVHmp)scdL|t8jDakmpSBXkkY`+e)XK@E}`HkSOLt_t-<{w00oFhYR8&?Sh5ocj=53Oqm<%BrpV$$mFN}SHwMYuuF!?V$N$sqU~aAH!13B-8l!TYROJr1JZ;uswL{D$rOZQ1XjjNFP3Nn6al{8dI+s+q*nCzz7FQ?Odvaatv^5doAKMb36AqQ275hXg?Q90%mmPc1#@DliZn@98WFEab{Ml&b@fzOx4UMQVq*eJ4<zt)y-wEa1l%6kxfrO}K+s9JapaKrg~4wX?hkcgYF+anU1jip(&DaX^qyS$xk77Hm7<S`SON$zmzzSw6dNsEs{nfO^gFk+HNcfJ1&KP3oWRTYR!2KMLc=y>_qnzK`^pYVNh}>oXd(=lUN1Y-2!9z^IQ;TtAbH4b&8LxleTavD1~dzRO?QG8axy`at2i#Od2J0_PL5lppG^$<C*_N{V88-%3~k$Q<+YfX+?kuJ`t9vCGLea$gf!eYP3u<bo!|e6ANBEu81tg7G#LEcKqqB(JA9NX^aKb>8oVNHMa~M{)(W;1B48&v;=TgzmXTl^!kpbhqtveaAW*Kgq(&oKR1qV}>=!$*_W|Tx-)2oVhaDb4JR;(GYLdh;iEw)9T*!|~>X}G8s;)v5`5se9x)E|(yPL>G+w>GJ>tT?T3PD{;+7{J2@ro>pV(W*nzQ`=N{KXR+z0<jvJHfX@X(vwB!aiuGu$N63uU+F_X*PaYu{Kzw2k>F9_Yj-*M!^0_xU~+M<c~7`W)>kUx9P8L`dbMg4%vu5^bx`-pc?>(FtO_vEZ@NZKUI+Bupel|m<=q4l|zo5MZ-u&@E?l@+&W{EVTj_YG@zoYPfve5yxD25#U${OM8HL0<Re|KbuVNlepm|CSdJp_j1be7LQqrQEwadtxD2t2*U{pOPq&{jzYhq8p|-&$P`+J^&TdeUXK&-~CQMu6$;Kc{M77TYH(36Z|JuJg2S^dyn!{i*Dk4W}=$gx-jdEEe&Wom@7>zy8=vAC^xDPtW1Z}bKkLIQZGXPi*_mf@rOLX~1SmUK82U#fA%l*yaj}Z|m_@fuKuT9Z-?s%^zOY1yH-UyF+pU4w$uJMxvMMAIE2cmclUrd~+O&Xl#>*bS?Tkgb}DhOR#eeEtCC&_Au*jjmPY@;Rt-VOt6To%E=4a({eBM=|)43YoF>13v_Obm<8{7agTiHW!CD<h@sgZ@hMkoTq#x(mF<5?7+Pl%L~iIj$(KEcB7QgL5iSZUm(kgtoavS~~Ajgp7sBy(|C_KGaw^E223t#p<;Q{X@!<B^+3X1DX(Wyae-CJ@1^cP|Fl@Fa>VZuOL}+I#y7;;kav4s7O-TZKnO1Evo;**iaW)LW-H$FNBXK_fp*l5%BXJhZ>p?Bbyr`cP~dBMx0YAW@NEnaA<PRyho)`JnNMjok@fCSK$YhLj<;CigGyqd~$O7bsRVldYU~*5UBG&3V8?wY)Ul(H3#{=C8+nUO-F=E(C&uuTHR0qS(+`twq6bRQbZ_I1#p8<zvl8tBke-#5V0{|XVqV&84j^eQ+ZV;Nf@|u+4k^F#0|yt2a5~JsOqo=`%l|Tdrdh21?)kt4wBL_(v$85l<WB%uW5z{L6AC**sWdxC&VK(m8piLtEcgoc@-*R@)NsjAk`|%@S5xtOb37=PJFBEUk2`$Kz2Vg;hyj=1n41Zt#gx{{`p1{p>ke<4wV_xL0J5ei{9J7#<oH5^)b7vmn<Jz&a{sH=DDA84_qu}5-x0K4P~{?HGaZtT{~O)Zvj)Jt8;1J><=;ITxD&cchGu-*bVDZajUHgcHyBt(s(j1QK#ylC8`p_ay}+zbZ5kQD)Q)n10vF0q;N|moY)Eu^8jZNB#Z*(T2DQ^)3Rx)Lfe(zN!Auw1pOX9fz+}Xq4IPT8K>1qu>Rp_yDG#!RM9e6T{`GB_eKNBFez#z4F&4P;g{q}3?IP}ec0St7sk4@Sgkr+wK*#enY<M!e8HT^Ffcx--SznPE~lInh0l8O4fwM!qR5?2_E9bm0Q0sx2uW+A#YPeof?@}N+RP?EeZUzaVH8<hwZg8TnJT=mceia0HKZ{wRRc8V0+7x>Uy&lhdSWW!XfTM>*y#S$9>bz#n7^??Q$A{Xtl68uDkC^|$`uAKlL!)6lP@NOq5|d@U~vlmOB^mgESF)$G5v^6jJQvFq9Q8$Tf!&@rjfZMajAq$nD?|Ka=Kq<Sngeda;5UsPY*Yks6blm*=gcD^ZkM^16PU`z<$&~-mmv{Db_k#Ex|#en0K@?l^|Z5x5+b4N5QQiXDlf}{ai8?^wmcU%!SD#3DW)YfZBSiF-LoD_ey%96dJ%SYPz***5vA%0l4>{{r(lWSeV)j%B9iPxZEhoL&>!pT=majawd8=(Q2d<BW-gT{DIxWf`Cfp!OCI)n73q}>coBEs`#H_3HRbDYZ^aiByEerF%v{dBaS3yr(q9T%9HDb${{b?JSN>@7X;eaTE~bMjNLrFvH_@GJ?xeMDWM+s;^w+jHHhgKA+?-FG+~hMheLmfLusi_!!?O8qDA;v;;!Z#0Lq_{2hy7%QaB-g6VyL$ciG<MQ_4~%ky&d@r24YWMVFw7(sIw5G|&UM0gBtG9}w*`cfcY0kJtY~y#JRy7@#9#^}(&(G(j5ps?s9M-p$&Hbs~Qq63@g*7+$)Jt2mXD2*N#1%&>e`AV8v=fDS0N#wW^@S$!g5L9!9T{xT1|?pmQr!f=$8;)7wJS$T(;`0{-AKMO_W@ad~irj5gZv$WSBM-3!m5<_UsA1cAQ#@jgE3?er%QJ1h;YDFPY$&Fy)$|f-I(aih_X{L`Neya4RmT2Q5lTWi*&exxIZUz;ZI(zOU<sa_|%!X<?_Vqwa$|8YB$dXb4Qv$n7XDT5_`5+Hi_u;VlWkkKZ7F$#u+y%LhMh&P^F64Ch`wF6p`zq0fWDV>+FL%ps+*)26a)xEN3nZ(iqV&j6qfq%SK+y+)C8Thvo%%Y+L7N$s#9tv6kORKgJ;x;Wr{q@^X*>j3-?n*(B;p;t*{Iz6x_GGkhnjPFxPkpmBk7@!uC>8b4^??+88f>-5qr1#`z=*sLoA#JZn`{RLjk?136sdj2^~u687U82w50VM>PJLYW3r0CRt6j<%eNcjuGB^NUP^%w*(M+yxeZ*>70;C(I6`JTNOfjdX5iO};Gl>~*1riRA6s@)fef|G03b=XHURZI_XO!FU~o4MV5seY)|=JeUv_?l4q~9DvAa~pultQ>es)Hqam#oHu%kHT9K|T^3&*5_cSGGS5dxr$9Q-{LNU0Qs+wP8l-r)i#9kXN#8DH4WY|(-ufU-{7VceDV0NcJf)UsaZTdA7w(|DT4V_T<H+MR*ZocSi-xVW+e*Dcr(N{-bRj0JxSN)m}!WaHATxm=2xwxASZ0YC(64_Pz{C~zBs!w_TX%=@ePPKk7aJA_SB%0>yiH-VaUx!c(n3kN43X0S#Z5lnR?b_Ls74#ky+XOz8WbX>-et=!(QJ72~1b7i`TnIy$THAl)>UJk2nsoW}5k*cCH3r8as-CGA-?JEzLT@~#VQ;lR7oQT}ss~y|R9esiahI5m~EZQhHjn@&NGI9pn3^kJmWI%d#j#d8SqSh-F8njAjKRS{&c=ybS#}2rXF8k(*a%$~`O$`{d(X@$&DQn8_Th#h1@0L80!nFqK)k5P$I6{UZircz=Ge(s6>j`rjzX&lN?+>ecq5#(>AI;WQhgV=Bhiab$*0J&8y-_R&RuuUDb#6g~^JY_1sxK`GmSJ9M%GY)TWoxRMI&+xNru{8uzMuq!>U@F_#05c*Y}-%f$ZpwD{;BOy_eEEKGWcWo@A@dWzXE^o&KN*=?lrtU=VDf>(`nWn)nS$U>?7q<2b-!fFtug}o6ZUqQn{~tyNqK(cVF5SVQK?T2=SOR`BfL`4<fx`)wcAA9jjZvkQp+Z<qh|!M)dq7oEODD)T&{p7;QJ)3^kZytwA`buY_`cSd`nlGc=ouV5NO`rtYi=Y2?@`j-+-C>ggK%M)F8iJ>7vs)hA)gD_4LEteMybczfZOV2Qt3%kymQ-T}1X!SDosv5AG9m6E@<HG_-~>xDaL?~MkkpukrqA_iHth#MU)$5bfE{T_F6QCOg+1hle8JOW@&$nm0Th{8`W&v`lvSNMX2kv}<^_j3k~+fL5=@m&m+0Qwg4n6migV$bX$W(^a?7_|(XR~YA9T)M)V9HTtV-?Db00GN*^<b_PUx&awfu$b!TCw2VezR-_A{eWonpnMIxJOZNUY~4C>k?)1r2`dNxQxL!(J+Om)KS9}Hj04L%Qiw-vw^Xm~WlhX%05`t2+dP9Kmyvd^Jw}-7A92jumM*&DJ6DkmW6nX>lma!8GN=;c-J4wmJH6p@%fuFG{_skiC6dSqk#SdGpSEgdwCM7J`(8XHOFB=Nm>C<E#k*tQfqi7(6|Jd(R#&u%CJ-|jSd~)>ZumsF(ki=N>GndFXru2DrCT?q;7zyqXVxL-y*ZdP|JR~`m1g~G5`^F8+Cr7+7i_N*VyCmIQ1-dZzWSsob5iBBx)g-@C%(G6N^#_=2=c3kY-{QO^(+Ur@5;Uh3q%)^HwZfj(>SBN=met#t>I(;!fJCvA2_KNi<;Bv2sEfsVif6l7S%sY2l;UtF5nP2_>{-|O(|d*R3O1^P;b;mm%hp`EpnMd^)?np@Q;K*nWbKHzH0Tt!b+MTt0tJ~=P|#c@XG-6iwJ)QWy<kW$=NP@Jpv9irrez`Hm;8ib6jUxZt#xfDcv5iPSW^0@cFU)`2i)r<-E)(33cJr>P|(wknujC%_j67tGfy{Neo_M0wRE1U<)7to1K4)MIlR$VvMJlzHm-;RB`S5M+T!n&0c~gW@p#R^cu_-qRcBBf`&|EbMq_7_^(M%$a;S<bffYl)1;Uh0`~-RCm@T%=OD{GH(l#q!#)3G85ir(yaAD22Vr&t8cWq_cvB$QOQcK*qKRSFq1xFI$rm>o%^W5WMkYdDo4)kNJY-=5Jxe$_Irbrx1g(si#V5pt29DvuyQ#nLiu?T6m;foNxpx%*8}Jl`r-I<)uuoF`N8cSMJuO6sjivtZ{?9u^AaIDI0Jv0RYE*;;f=~5O4C4%~l7IT2@HmdAr%5C*s?1uR1dWuzTNQ3ggB($ju7X@fRT+x}it4slJ;AJMILkt^xs!L2#UviOPQEb)&@);2Fg__ot+}pp26gKTS79iVSsL?nf_Rgm5A5?OmjIoxf;PmxYO_a_uN-1akXrLWxa>}mbNHIp)OwDZ6`&`5v8zY~(IPjIXz$pe*Y`cf1&4<gzMm#;O=zux`=Sv2<?tV0icoI<W<5!}R$_S-AF|0l)>vXR2ys%mV+67@5=Q=3Cqm?PC8D?u4;}t5RlfV8zhS#vt=@?ln2j0`swiwNWZj;TJ85A@M#zYPO?F+<N=L&dHbkwVZ5uNqm&^;?G^-yqAIm+M!;&L0!EWN@Gn%1oW5QP8SpGVwD6-R>B6|Xtkq^~{s%Fm;D@qeiw%-=gAK^>Lz_JuxnKinlW2yuR$7bhntLY`yxQs{_NNnJyelRb8DuS1Bh@VLd(89Y<>upJNIVh1z8w8d^$Gil|pbD@>-EPS`s@}~{0g6Y*DDQ1VDBN?k=@DduwYausFrndCEZYUow9X0ei1k?J0rE3DaCdbH^BVA?gHWJ`y@3G4d2aH1!AuElWKN{G$N_?vj)oHPXwiVXHwO8LBXxah*}@*vGSbLZy6vpin+K|*EgGzg8Qdf2S2JD3R^GnW{N{J$NvE4V_}jelaQnlca@s$TYooyp>RFCKZ6$ns*?7Eu|En^J(t1=5%`6yHmFwR%CQKG?exAgz$lFjt{TkIn**m}wv>;$Yd2SSFX|fhg5oB{ELZ32KvnA9sGouS|V3Jh!R0tTI6d_FAj6}APg0yr8Y!|tfp|`vwS=cm&Ch$T6KM4Z^+zjjI_6ME5N2&m66B26RDRz>{p$}_vdhG&qx{vDsfa)m-5u7RQ#+Daa2lFDc_uRC3xTA>>@@RQl|21((b3~r_rzg>+ohLBzAtB{aQUhY1&-rY0>L||30g%Yo#KI8{o%#^jScLd@c8Zv2-|f+|v-Yl&DP{#(tk3Sn33JWt8lK?Df<*$#U4jUO;^074y^;#K>991uJB+7>hmleP6%?nHCBlar1hgsyO6~kBOW<-iZ7|FkV~jDz7=>p0|Ctc#Dof2&BdFZ1x6^p&Tcd>`&L(P)*t6LKnjN255?BU?c#Y~iXA7<Dosr)=5z1vS0wTs34l(=!l>(9i+5*wN+4;Rf?&#x{Cd<ZwMj%7F6vf=qaxs>=Kl(%%o-nt>b?h!{(WZ@zvQP_!;zTv<R>6Xj0u+08#2mF4wu}#Gum*`T4JuvxFwOH}&8;i0*jvW*c-{GsPJA*J4+#+UE$aXfpAk@UCJx8_eVR75q;W=<95MSZxqE_sJ(LO?W%SA@Q&mBK_}K+rOk=++E{jHK%#!ch3XPY`A|HKkw`Ib-)vis`xTrVRx;oPN7WJ#@kMGjb!hTiyFf8n@Wu?8#qy8Z!`+sgd-&HX^i#R5y5DK@DdsQ%P?`|h3AKle%Vp_dTpV(^523(X&pS$ks8U(|pk#q0(jYjmsjs+vcX<Ar%<-s~aq0$@O7Pr5L5_9?0N|2<CMeYhGP>KGV^vMd_pTEj2sdc84Vk$iA(w#NJh+)+soEX-VM)^h)H-kphtWv&Nor6si!mpW%X;jizrj#`5uYx<v_-9iFZ8SJHa+*`75K84b#VU=tiVDwHnfi9$+cY}b#;~3gRFWOJ=gdB04sc3BRkKIan5a8>+}rIDl8tyYD)m%d-rVW-eCCD`UDzGb<};s_Vuvc`UOg>tESVcS&BW7Q)x>qRWjQVMOR+P^q^_}Ggfv>*L~U#6lew;Wdd4@kt5;w~t*^US*L}c3%%qs86S5l0zjxC@)^sh+L<eQVneHQZ-Cenum4+DYNh41TYgS-%4Q13WoR~9a<kD6;1nTQzderwqv1VPH=8cPQG^#3*_eS^9$GnSq*Jw0)40_FK4kPcS!H(0~d{?1%-}qJC?QEKej`+!45%P4Cx{|hClQo&hxSF2L1Zx@t0!a;a#%fP{JPm4=1CbiUESzfNN<B>r-GL^Ls8TnVMZ2occ|RaJT`E8H5~;m!R}~jN!>6F77~1X)iGuH@`vJj<$ruXp%W0{k@|^@qk`}5&NgV(-<Gb`#8Y%YTXU<5m?(i9(|C@7S*yG68lSb}p-OkR-cRNg_OB&z(Q3iFDAt7az0JQ*>=~(AyFbs3-Uy5R+7YfL2E1k3Lq#0^ABJGFC>W^7(>-1lout?c9ORcQ%Vf}{En(}R1uM#?^LCojJ6OANpOq;PY+LH~-i4&hp)|w>hbVuNq#dUg#;EYo8^lCzsJwn8DvA;ejD29KO(Uz!-&yp`i<iZaBbT7Z>Ta1wU?8CT9ck2B!HpN6IB;H3!)e~RLwDxg_)Q}*06T`PEii8&G)b4Vr3VLrE)Xn#{iK1M)G#yuevTWzBK({$0FQiqBH0rU*G4>+s@uv_X8s2`dL7YvLD3e9tB&_ztCaKDvwe%ziBPr`#3}?)Y4W~V(T_m@?#AIVn9qDFFl)S4uI~%JQt?r(UEXg)?pP~8h??(d*Fc9K^5*ZR2BHjc`fG!z^NQQyYqK2KZcg8<4uF~9-iNY|BsmmD|6HA%cgWLPnEI`g5mCYvZ1xG~xra#a$Q51X@PsZ7c$-14WyFn-~{l#cm>vCstjqftn>7<r)Y`<eYF%+9~%D+7AS}_whiDT>Us`E9gwrS3dbqr=c>EQpr&7D!DCxx5Rr=z1n5|(&8w9+vci_zShP5nS7YPV@zn3dq&_{5W{+*Y|%G^~NmTFF{gvWj(;n7;@DQ4n*HZwc*N7YU(Ez@Y*FNE;rVa$`zLb63iR*7t4&#sBweC>rQA9g82Br1h+;`BN<`fjXP$q!61n!U!uSp~pJoj5Ypa7Ebr-0SzN(@(G`_u{|{TE63Z4o2Nr3cmftGQk%S|boX-hE}@%gZS`$gx!QjXMbIh$X1y%p3-zW^AjhO!lAF)%_e7*nsXH`rpP1eqgv>L328@?T7DBy;gDU{u^H4c}Fu_|@G4wX$M_?Q{v3VVsSNYH9_s>azFai4jDYp=436p9HsE2}V5#I(4DC&6?KQ;*o37r(h@`BB}NVB;7PTYxltpEwGN>nCo($U>6$8B7kG7%G#Pg5VTz%6634JtFT_A?-(MxRfIfs>5_T<Vy*`*z={yGL9Hx;w4`q=}j^C#aQDV^ErsrtZx?eB$DJ7r5Y|YNA`M*nqIc-S;Q1MI<VfRy4&Ull1V@IP07!c%?VfNujfBNLc!>qk!-CpQK~5p+|?${g!_G&$m^jQPKX7Qa0pJk~5KzOe7b|Y6GN$z26(48lXL-CS}=YbO}%a)N*OswOku$FW2b5x^$9{)YR*`(>=!{*rU-2F~tA3*1o?ZVMa`p;^R5gAUVL?H9sN|)FMAaOhAxPf+^kl^|Kv=U1LQ-`4pwKXXXECP3F75q+D?4;Aot2#<wU`{AqrF0Z`r5xzu9#Slh-4Xr#LGiNQ!it+P|W%7U(L5RohrSCl$JG{C?HR(&kMzy~G3{PzzLB;WyLfd&4>TFRlR$2Wl3p*2!$9a!L?Pg1x*7xYL-O@hkdhKgj$MB--`bhGYww7DT-1J)1f3k@O#FH9lq+>jsx$$>)$A?OCy!3Zq0AR&aZ!Ur6{;6Vr*aEP!IjBr8^6oV3YaF;{Tj3VO$XFZij_o?+MA{o^kMk|9kCFMh@g-uK{n51)M7@roZ)S_}Rmsrp<QmACCNLi6$l(916(da=aR$Nz?Qh-9;9xttL)``2W51$a&7?RfL^QFJn>eanVCCnlH{yRmG?gj@3iH~_fKr$XAJ~%uYLfIiBhZHeA=5qz`;$eSC?~4#xfb-%Jl`u8smyDYscZ*QmAigf<;$A19TC{7@@HXc2=Vw&;tPY&BiSSLS52GV743q~fw2KRv&IiNqCA#k}Cf6Um7Z^R`UYC-XYtn)XA+!J?9WqGAnlko3R^5^F4%1D%nEBxsN9mcE^v8z?5RfS(LK%^L+Ev^=X_GMP+kHPIIA;cJ5Lgz|43-}{jh^UWgnYVDR8|r}ibUlC#_kDZQ>;qw*t60ZFj;k5N(6jtMq7V2l$r=qh_X>fcgO8io9SXRu?>%OaM)DuiKwtSv5_rM|Nf0OqDf^VdYsKaKSilDOE*QG+>;VOxRAkw5f@C2WK|1Xm8f3G|CZ7z*Q8m52y{U}0fuUZ%X(e_0Kg2>bSvsk|BV90)Q(+uMyMC|`h^-X;jUopjIR2!_QL$GjEJ!v{N5T1rGnyCh0p>6!i?`y5=-n)DIxYBAJQ2iq#MV=+037ljn>0?_E0$82q~q6@~MYLNt-gQ?^sy+tPZyKtEGGzzsjd18Ta1H;&v`bWkfqrGqh^V`lMrTwljvgX6v#V6({qrrnuN1W6zt3m<E0HA6~LQc3#&6QQ1`^#Me?+?+M-8&#Z2Cj2;`COzVqyjq1~-l=J6vgfH57gzmoO!?kHlju<l*)4(+3vj!zU^B=<bvvje(K%s@Kku$P0M12gqB~en2jEId{<J;;s)@I+p+`FAyLrVF&)2ub^<B#8T{%!8bx{t>AFxkB@MV(xS7JT}xnX-l;i{exLO~<k5yQbsjZ&8()+g|t130{X6I!DIL%v6WZwSiKq4vI%sr5KTqFAG~g85Yk2--`9}f+!`{b&guvC?#&)YvSlKl?OCV(^R;#;(4x$ii%wzofGpCGdWwL9S9)J;rRitM5uHbi{%6q34<^I92_DM$m8)~I2z5;G}I52A;^=;k3`4<hM+h`R1gcH41&ZcPynESfWaUENU8G{{y%9(2H#Zf>zB6v?7$o-zdiqW3Ni>M7p~vjqS7rNai1e(@X7Ehl>Br8rtj1nbn}w&_6QE%pgr{{taoRyBZCzQD5$*&6;4PF2Sk8zI1opd(h>(XU-R?K%M-W4zjwO;b=+M5;k5S>fOcWoIO=dwB@!;RW=zkhvbnf4DQ&rYIkb~(B1PmVf$Ye_^+Ptd^~e<y>Nd!TF(qjdSySlJm0u*84sb~=M|@cXP>NsdOwztH+F^!9i_AdcD+ky6QnqSb&`SlNk@|3_Ca7M*+ZwMY7x(}QurUVn9kC`ve6&U|*^E$oM=eQ#D_M$0p^xIK0Y~S@)6#?jFp>xPRl>1MDYf6k<%5vVlcFis56hEZvClVe$FXR+Q@w5T>F6I0$g67SqEUPcC)60Z%@~@r*)8AJIeLj=^C~14>h43nokk{kz+Z;|{R`Z0_=BfbP|Uq9lMzgwqw!@G2vlg`uj3H1<H!3H8EE8G<na~U3*N=h6nYFS`W$R_NLT(SB;@cXCrZsjGEn7j?}RzTS(HV)nudy&oA8>#{*)>&0day|Cx6=wH|S)OC_qr?DZTE@9enBxcNNh^=gzMJhXPpDeQcK-x$^<v98^tdI#mHY#do^1<m4gkebY2Z8M1AVPZ(JpJavo7I$fPdu7i8#mX?E!vryyQaIXuWCbf~Be}3sc5NxJUrc^LrZy-o(<-)hZfIbIRQtNsWP?quKixla77rdz1Txyq&r=vh*E5H7+i-+iUY-Yr`rHpA{vfBo|^WwH72|j^9gn7;}7D!u01ZI<eoHrSf$AHZ>#kmM`gKd9DM^*EBWSMhN^*qa?^A)57`?ev&w+`|hI5ND_bBgY&I)>>xqt%J88D)Y=^}^IeaV~ENIx241_R+9+A$yzEVI56lzup0@vTWAg2`ECxiN@uE=T66anF8u5+}uNG78vM?#2I{GyxduoRu|iYQ$~|lXGP5N$~5dJI+$D^705~T!>v++6G71{@;D^Rs%LGcdm1JSkl`=EY=ynkjKa}c(nrG7a+kMbzP8K!!M%3xjsy{h#CRojLD>W6vql^v^u}+}?rgV6;-bQ2SEs9n!-AFGrYn?IHw;4%qHHFNXlUA)av}QFI&zegU>Z>``Dr_nQvtyd$iYdxtl=ZQK#8kJm3{{-gu{BYa|)}Mgs{w%{o*WZhnN#do3d&Qk4MFjbi$5zz(oMzVK}#o>uX#Ta1a|2lFjg9xLq*xV;*F2bjyYp#&HAJeOMxy)bGe5qSb;8VMYUkUx5*Do91r5D6a52u;!!`z7;iL{ND{ur0OjpEwkC|GxXu`FOW8r_inKcJv9Usetc=~Ax|Ct)sS#eMZ!?p*q%I7b2sd;dJ67UmEju30r#3#UQRoU2fw6kc;2u={poSB#vUWBFIrGUSbaurUJ=QSw;4{h5@Ui5O8BlGV$du{#%n}*&B;;S(}-DH1`&NDFdpP+CJspv!selv(L~dK+FFy31b|96iSSY$_egpFWb5}9xOs4AfqHPL|K+daq<q;p2v=qNC7}2kf;r46QdPuNtSco+|3#zHFHy>fykPK8$~GC=$t0XkBb<|0JldU>caacy<;Jve$hjWO&zH;-Hdgmla(MefK)a(id;Jv<p(${!WId&1mAdYYd_<o#q6VZRs%Z<><W`jszKv;CTO>}VjGcq%tO%C~da6Ae-c_X~sj>hV#BD-c!~NWR-sYl<iCt-P!*gNVY$@uZ4d$6`%K$wap;?Hb3W~tLN4Z)W@yjlBvkLr@>I9&v%jMWN-bkYw_*k4nbPm?BMu`AHxQbof%cg*yR!g&tcrxy$b_M`-v;|(k?u0wd>~-IXS%dFAZ{gRBATZHckFSKTR$=Ic^H>i>Sc28)h{neAqWNdKohD_B#G@QcVmJ~8g8R!wx5cZ&?5~blSvQXi#N9__ZT=0Ca;<XI)dsjGw>gG(A`;shG8<6UgXrNlDBu%G<g>-?L3s&AX?M*RXkX}?DWMQ5-W#tLgi|@0B4p2|S0-WJCr_c}eG<)cwf)`7q~Ob@=T^Q8_p@y^Pv-X`InX8hHd&{h%DTKpW=@;srDs$=1XkSa@l@q}7EnBQ#8jkK*i0|7-U7x#9U-nreBP`ZD!O(tH3DTE-zoY_Bc_BG#DZ|p`v`xv1m93Y!*hWW9^-!uIw~=4Wk0Mw54_J0oc#?z5|*#ENt5+Dz!CzDc|JhZO*<JlnJ${1W_8jX{2kV6(8=bSXlcM;{jx!(c4Uf6D6!5EYws3h0y~5n+jn`ZO0qT*sHd%6TUP?j>dxOA8eEU!(~rKcBfjcRSkrBze(<8xm?;E5wG9W?QzeQjMnUjDpZZnHoe^MUmH*$kSpgp1o^tlA3{Sziikll_Z{mlpw?^YD@>PbB+E+imWE!~n=_BQT0w-{17blV`&`<N$RBgIIF=(L^t^=Hmk3WC8h_n6#-V=*)oo*%j{PJv(>DoC?DoHN-(*f&eV4&B4(p5A!d6kB#48Z>OXnIq(y7_#JiLJz=n<ZJ^H#K!wkbJ<hylYzyV@8EbWroeoE70~QvvnD3Op~Cpp<lPlHQY;armrH?ZQ;xYk~&f$yUf||&`iQ<U8Ny|uV2&t?9|u@4xzKDpP_lVJs&P?Go_(UZ$($DeBV?8l?M#h#2X!plggQ?G>|GRud4FV3m!Dks=4M(^;)2=YNih#_J^Z+iuyr0R`!fVf*Za|bo3O?B&);XZ^R(I0aryWbybd%NfQ%Q6&YBe=U}WWp+%NEt766pw!8dJ$-6c(Zvd)TScU35Wb6&o<DZe;_W6*RqqQ|`oG$?akmwYGE|rSQm87xlqb34~HBbEv1T=|fBPbl(>1#=@@+>rYw-I7j3CH>YfX=%Zn|ed$IK8NvfMJD>oq%X4ZTefF2h=IP)qW$Tn_jm@7#n0=ZKF@jpgB}w#vtVZ)?vRlzHM=BJL58Sf#sl?5Fhf+46{=$Gyf2-8&A_Ke1O{>x*yA1X)9S$6kKy8%;_*0Rii|WU}-l2c!%F>VQWZ+N`IZlim;_s2s80emD~0Kayk4r90ZGH4!7kkGoQ&Vf3f#_W!+Mps1VpHigNB$N}xp)+c`{Oa|yQ^52vG`cirQlcgb4bHmG+gQkt3SKr`{vM0d=zzS(C<*30jdr`VQIk}(<DeGffHEr1<=yFtWAxiN1T2W(RmeAX{}U*N(vl@tu^{LuyT-Y0i=)kkZQSNn8ug_@l<(-|Q;y6nL{zSpq8wbzWX#my0EO38H>(gm*opf+2Q2y?s0kCQ#2N%1vptLVXx-{p2obqg1%&a9nq$a?L>x$n0ez|aVRg$rHJ^oW=(OocgXC+rG3^8xuIOCo*u-KHK=-@V5ceKaq~f7B;((yEL-pImOHp9;VwhyUulhBJawq(+W1se08j$iTiov*{%g!nd~Q)oN%y4JcU%H4NwiP3XbpQVb1wFcmvYf1s%#u~h80o|Qi?MXW)sXnMd@R~&m-)NRjmyB2!-$^f%o$Au0Ty>`%o-7qX}8U(sQF%0Q_YU>&w8|?~cuw<lTb4}27R4+2vP#7a!OFfkj`Cb5SNLFq7g*oBQEChJ6&30;%STYCT10q(0D~_$xVX1>I=G8pCr-(e#UVq=CmAG-7D4CF{m-0i$@VON;PO>AW2L#*{Q098aFcn#~(ykH-A_pJdh}53YfR&L7)`W%9lnO{wM;%nLVI2iPp#0}U06ZjN%3)Sj9fYBU9Xkh2U$Jnko(7PNH0XRsOD3L8iF?VNsKL6h7CHj&UQ+B(+n%)Sz8s>Ab$Rxw^=1GMKV0sQ3Y*@88~rJ7cneu%cc?Vr8bx+RXIVVHPQthkp7{^Pa8R$`Zq%N$Q-A@{b?V{18}1ryKYzI~Aa9JxAlEB4a^BF>9@tVZ1O+jEe{DJ->3@K;-s0`M5FMk?EHZ{I>;ig{i)0qC7eG^*C0JkRCQ_|YYD59aMXS38zREmrdn#ZTr^8Z~XsZ~D3P8=rdkUIQ4MXVC{elroOgVl!Bm`GrGO;_lZh494SL$UfyewzzTq5+1)8eeQo0iadt)<^Hnq1W{GR*YlFeHZ$4Cy4&R7>gsa(Nx2_n&lN!xR!nRk7s$uwE0*+uKn#xPFiq17wDD$<Ap7`8Vclk{+qA?AQ_%HJtY?)y*3a4t<08ul(?*l-elczy+o9qJyq^@5Hyih13r0VMY^peQJOArhTT|=mo3G7|7Ji>3QDHS+MyeP<Tq43ps$I4b5e9UXa}~`*Q$;%F&xbHje3?O_Ib+>=CszJ)PnAHO-Dk;OE8Ak{$5vMI3wkd&rIo;^WB3g*1-S>~n32F*13$bj5j~GTW|-;9>!Vqh~%8zMw0o1~t;?l@T35%Herwm;%#o?HY|T>X+BnOLg{+z=u?49`gh1G%fz5$FP%f-aS;}NgE#1)?ZpVW<_PCHqu5`Oll7oGV62gYElqN^&=d%(A+Dm*&)FKuf>)sX@*TUo9efEhH?sGnl`7dBuiHuK3x}C^#z{B31wPX2G&z^g}|A)3Qetxd`A^{ci0v**GmxC`VH`m5|8V!)d(z@mi58^gg#D@a>F|gK`N1@`zV878;n7C_~wM0<e~zkusmoNiUv%u4Wh^^q8z)Jn-(gepbcn7LVJQ(1;0lg>B|Npz<;Bh)7)e3(kIz3T2Lk>T?^VcSJlT;^RsRM_tYSN!1uwepRF`#z|$X@Z8uO0&w^_tra(I%cx+!Q1{dv{_=F-iq7BfaZpPtN{<uM&iDSNf0oeGAhSfpf+@>+I_H~!7rIfp$l}#J(nd}}GQyo+>vt`VQ8R6t#iz6aRNJ_v5N_(iFv8Nad%`EX7e-|u4bGOH*g=OyTQE<a#xh~6tNLj-pA3)i^3LAj*W`IGkt!1BiYhqbbWTQFHhT~QGPocNNKvR;!;6_vy>XvQNM9aB2LK<W=0~{s2eS#>>Fle?Y6BmSz1ruHdzM6<Hs@De`w+K_UJ(u<8h!ENwV(euwq5y~5?J1%#P!uzCsVW6G9eAFA+ZN=-Hx^Cp;g^?16W-!oC=Srps~lT<c!%qb1XSU<5VS_pOisirlwD>wGCWz@8GSD{tJ##l%p@5W-f~y0P3G5<%gni*Kpe^xv+g`M<T)H!rsOa-A7aBROMPYIhp?vm|7ufD&~r1u+E9DpbE;|!mP|@OvG`zoJUm=s#`1krrZjIvsY-EDzc?*p{AGN>rcW$iTC_c#IeI}z<4tPi*@y;CsxV#?gkz{#>>_k#vW(n6lL1U{AGilgP4|1N<i;G08DwiEiwq<-txs<B9&qb1a`SD?SAm1qnTMy$ks%RWumfp=DSGG@BXRx-+bAz91r&_ex)8yYa>>G}ov7yb<Q`auC=yv<q3!fYC_E2Vq5Qy<Ct*J`wkuu)Hb-1u+y;0QM}tn&VPunf4(jK82ed2GBT#1ym;9+g37nxZ#;$oR`+wP^QzPO|rAxJE_ni9Ilo#aWpVvk$OM#<O6;3;Ck3yB*)gPPCbVQ0mU2W#dC!nVnuB;v6;+X?$x-8$8nDgf7HX)7nHFS5h0z*x5WZ6NTBS#?9eX6=olk+T0zR(2N)pxpKzq2Z7zo9!at<E?)^F5m!LSf%0gG_kVFS6b1K|`i%x8$w$JIG)WmH%$>f-ar~;x>Zic9S7P_(EVdx2?M@j)(k#Gf^hX-)VPL{9x0aPyu5te&hm44<<K$H(V7N1LKB<j(4>j>Y&w6Xg!$vnyMwP0WWV?J7T1(6BlR$Vw?Ye3K-(~Q*o%4nVHfb&<whj#DU#6>qR1-udKc2Wm=2{VfcWu-BVb~1grUDWe;&-?c*0=k!&jK@em-yu0f-jddPH|_VaM;V_Xw2t!GOyW&QNO7`DmK07@!V&KuKhi!=qNbM~;H_SJocd-E+#O%)7C1(#vrj9+k-<t>+9y}6wjPVuiMZMG*#rD~l;DlUK(Tj!-X{A2mo%@feJ8mO{30o`P=TySs3S<*+j$I(p<AE|%=&gOj}sw%VyXn{-l!v!qZUsP=Sm6;n@dbRxDqpW?3I=x1pn-FF=ygNH6UGvUpRExJ0p7M2|&<ru)JO60DeHCLCcmA*iF_<nA347M<%z;hPWaS#P-ZbKIf(B`VrG>qHz7Lm<S7mYu8I2DIt#_lFI8fATFu}ziim0E@E)RR6GoCxF4WS=WCRmNkz|EPF|FIkyQb1XZIos($(k{RTgmkKEDAqN9228+^-e>;7MI0m}XqO{;S=2VQ2^9cT`{p*X%!y7vH?e-}Dftl{u++AzRH00>-g}JrJ5<}&Kvz~8d|C3RH4!DzCPa9#$g=^pJ?vo(I;j>uyhlcs646DAxH!w7v}oqgb<)?0SNeDo5LO0T1yW1eHJbw_%x8~_vbkjl$vus4J8(T|h=feyB2%zF-?Qf&g|#@6@CgD+Q&T15hc)1`fM@xD&t1=~Z<~4UFjRL-xBU+s>MOWVR_3A48vt2EIX8J}`GjcT4F2vOWM|MR9nS~ZK65HcC9f*s#w84Et-rt&*pXjwBw>o703MePMvMEXmsAK43zK)u1(c%Og1gzwjs>}RY$d<<r=mRWgR-x>jxku{5>?C%{oVa?4jEvjpwK9ro{XegIFfMtD5D-uYgD@~mf>c=x&<d~KC_WjjC7OgF-^E0!czvOi;8P17kfI;g}rSp>M&2E0Ao)QM|R&LGnCe9ArF(-J0d)ihV~?SpUb5QyidkxhftkWC3BF6*_05sQ+v7xM8q~js&h2Vwk(t|J|Bp&JcPPsKWP%#DuF9$6MO&#!OHv3ZlM;{n*UOU)@EMg3HupA0Q-ib@b&)3rczus9qLMRKcn)oP?5O^EPhMgZ0==hRL}|W1sR6|UlD!KsRG-lea3Vm)b;_iuGU)e+xpobFiB4@tin!ClR75$?>d5-Gn4Q@7Vf=ni2!~L6@Z3;Y=LY?!kWxD4Fyx$ZSkv<9RH?8G>+$v7o`slk>i^?%(7JxJ!>9z#W)y43Hi#~>zL-0H!&XsAtK6V)96(J!8We00+Zc+T{ZV=k40gW>p2B3!E=A0DGv|Nq{uPycnCBQ*Zk996#^BjT}M;8Brwx}1X$xl_mIAMm1|5tf7k^$IYXs4uz`T%PuNez4dxmy<(DyefHR?sQbn2ZZ!26^9QWUj&82Uc7z+e$H~2SMHuT*sg9Qf}Vo#+&mX{ZpcvE@@23&g2U+~QkODHu3(B77~>ER0u5L_DY%{PX~?Nz}HgIy{!*9vi@3XHd?V=xFc0o@&ze^3`)v|EsOx`8{bdgRJ-#qx>NI+3CH<aJco!<aG<%rz|9pys6FRcUA;>Gccv@)Qvu3{L-IEG1+a2EaV2(7FHFe-TYj13g$HpfSB~ouV1dtSWe8wz<E%DG9|ViABy3ycUXB)1!kZvMlS4lV3Ok4!pw-(IgY_lOIdPVG&0cM#sYwLIr6AzhgOjAE9lwh*^(K`-X7hb0bfMSRYYO_IrB?$Pi(912bTmn8u_DCpAm4yj41#7EOnU4gE+F(ATkQvsLKNb$}J2vDtTfRngO$$uF^^52Tj9ag;#GOUj~$8V3$9{tQE-1cHV_3wqEyN;^CixtgZd)Yy1-QYF-PAmC3nySkb8!aj?WmqKeS+J6(V5V|t-UUgip##>pSWH{<;Lc#9DA`Oy&xeOd8QKDYARIS;cd`@g12D*+?J1A<&PIhxC1*vq-*f|y);5paV(<=WlQjrxsW$u;Ilq4vlGsuuoUW75?W$2|5qATa%8ItBhNjN_%{XKUC6)7X(P@?KT4iG-o4vXDCEk7CZWPsK2Gz)2bd6tP&=t0!8{XPOXl%l@L(%YVcdTD`fY3q@kQN!vh8v!7{8fyD}S;`!&GWFVkIB&N7@HBF~7S+Ryl3M`UeH&i&@0NLz(!hks=HFMB2hxoO$}u$aUuJAON~rSeBblbXv+b-aU2w}RQUtEpjCM1)XCJ?|n3MizJi(x~uXZx67}&|+pN?)rYFf6UtUU?}54F_+HK3rW;H(PUuqs&5#OBo_+ZTtcpR9?}n|GOf=u2gWN-=zvJeloCX>9CDx0^0b8utCRj5vdq*hFB#kkW!!TiUE$^Jv<eXP?yYzs@hw5uJ=@hC<MPN|MtX;59+o2mQJ{o>_X-b%IpZyXdrJdLU#OMRgip1=_0e{g)=sXPWWcIP2Y*W`M~WT-tJyGICRR0snFI`BsW13)2eguaQFG-R6y6n*8={;bZCVl6%H=beLv)^zgOP8~%n;d%C0kE-4{`;<hOT@jV?3pGU?&qr?NUXZMecNt*%vbMh-t+{3__Nc-RjhI}0XQP^W!CYI65Y3Q`iii(G5(clbpB^?f`mrt&*N|7k*7)KT82DK|B^S;%_-%s)46spU*l8jZE1+SyHJE4p(DrWAv=eZ7qLEp!CcxSCMKbC`N5A^9blJhOXhe12M$!pvIx80_bB=wYJ=rKUUjs6z#mJ5^@Qk}sa@)C<*7g&Pky^iNB>(k@LN@P~oF&x5Q5IfJ~m3Jnu7AErUd05aEaQp=u?yICG;AretaGWwt4svVx^BUrUX&Q&G#s-K8=~wA0M}JO_{+>BmkL7#Hgg_45^LC!C*?yD?OALqQtL_tj8{k!5v2DhSNNPIY%|XiO-4sy1jZ{eCbE6>F8j)~c`W{%1`_t<6Vyr8!JX}&AEA{J?VF7Vg+dtl{yo;-_l%L9k{|>$xkhx49!DT3sYs#Y_yI3Vc-!P+WbCeVax*_zWlv@EUFBv>JA-xhD`M;XUgz2B<*`(_!Xk05|_L>5%_+8b&O+d@Y!cv?k+gByv{1MvYWWRo!l><<#8W)QvlT|DL?z3>Cponcyk|VJ{NucHGCWvgKX^%;M5c`kkHmrj-zLtSYJb8+eqeYD;7(QIW%mrYS+J0_vH913Dd(R;ymY}76vrE}W48M2<2`nDwQ%}a_)$cNI&naW|+kXMNU2^}uutB2Wq6!6QvtWCmi94rRB~+i4Z4{fZR3vM99Cm<`F$+jskQcQ|7|;ZswQBNEMOb7-agJSq>%GJph{&P?)+MnMvikHprL2gJ^wdlalXnEOeEK}Y``vv>(<5@M&xhDY4A7nEYV7=6UE}q(Y0)h%u&}ez0V8b(iDGU73!#fu+rSZ2Xa=n;=Pxe3@t9>Wi!GhljA>}xs~AyhFW=R)Ajk!vra0Uv{s$<CNBhdusRyU-_TC}D41Ei>Lu(5^xUC{@Zwgl1n=MBEMKlrAi$vx*UWf-a3L2%c2ZUBc03^~$gH97Q`pGl51>BlNpg};_AdGnK^!BaCOM}B+#t1Zvpw!8E6lEsE8RoC5+w`o?LWaXyfFZ}89(D7{kba%(Xf7sF*6Ef*AsRA;*v=#tu#SFYE=N}aiP|uaOS6bQ5|hu7-I7V6tSTQ27_)y+@XsP?n~)q`NmQgQ{Y$FhbcWtz+Q|rH+~_bW1t)yupA-NH5j@$VN*2{72+tXe<Zh^{oIS{^F#M(c@rl>o_$;pF(VsB~p~C_VbYct}%|@$E!L5ZdkSp}+K%pG&4U;45@7>dJ%T>N&@Y=(xi!{#`0FbTxTQ98HR`w$KjCCkr8G(x3Wl$4^vm2-#ycgLIRnj2lG;3U721^_^0vCch7!GbL2eFx-Y40(e;e4)x*-MG+89(mSH6W>$Q2>6I!XL2u(11lYk{)Q5RVqMgn(bX8^cfEb6m$xKmJ$8;HvkrbC(7HpPULxU-h&H0%!q<LZLBOtFI-)Iw_YDA-!r6CA832*t?$eHrAKK4`n>w{keju}PH3KAk@5~s8`xBIl^TaPmPM)A;>F|dP%g2FhujJ~<h+G|ZZ*UXcGu?|rByz9WqZ3$MfXAxOnM@|vp7o%5;{DF1A#B}@15DwZIdtb5g>((Sydi}Z{YMBQ-ZSh-PTCyA!~WViO!$HkNH@?wF%IZlU*B_eqP`5>S+%>nT<ehIu}!szgS*)d8Y}Pxvb7MZo-^ZOP@N#*M<p>iXKZ@B%Pf>Fvoq6)a3qt^m*_=baQ0oSz&uA+ri>6Sx_TH$g2-7SxD_b_&zwrtTMRzH-9P!#U6LOHt1Qe0AjLKB=7!sQiO2(ApSatX>(luXe9)pO<pi3Ses3en0rE#Kjs8p<B8<OIWB(vL$hcp*Dambm+&$PHs*@agz&dlzGS#AlliTvP42ZN?-MDwFFH`;h;FbUCae9At-M|1dFHEfy=n(EqiC)9-jwN-QEe1I=<g6NgOY$9xH;AL8AvanDBtc(o?Lh_{+hFJ?eJBc)+A*4nt^IoM%_zrpUbLY5gZ*Ex=*1wVz`(g0495B_XdjdQpCV`J{!3`_@vYIESWK*qpzUxslK0sf6}yST2N@S;}-pAVuu%^SLI+KObU%sOKcMv6Xt0LgV6^qggrdYyt1Gh1^ubw=m43d+18j=z*>IfV!HqZ)0v=r+<~gPmI1xaT>rKwfL%LkR>EZP?qF=V(jslWrx&sI=xyJiG&{7(AG+H^4Di9`Z@Qe=ZI?1)`$E$81>g5+M$<|@_8v?CA*+}s6a_eZsCK`*S#ixSopxy(XZsd$$u)8b4YjJvP%3~Z5R8B!l?26QmelSY7efZ;^h=e<DC+mqrztX@uu3m?@hiC>a*qq@2?o0hEm<s(jU;4pzh1ITCPaAOGWGlUvKDOUKP+|9AHtq20Z7W?MSu{*OvxHBI8PMj#mkW>y!ces)Yq}nWttjT59-sU#d&2OSlf5DdfQ_;BbA)2_Wf@`2Ju*Y5S6xg@;8a2@bKSwot!7YU!+p`kxMjT<OrQ3HEoCV$Ls(Y$x3icQJrjNx9U%SH<e1GH--koF%O)wiTe_KIhjA`cT$(&0|^i4xpI<?07WaYxz??=-=jKE$H8nTn_1s2pHe`d3NCikx$cZpxSTaj!gNO0{cnI0FYx%7Be=ph=Fdl4UQAsmY4aVTO)(dRGJhhqDhVN|W^9DK$LeS;e=UMK$_g(Kp0QP(<N1z?8bjqgC<S0xvBeA#j&%0Ix{9ZO@Se}z!V3diUL%V29uy>$v|)WDAr2{ahaH(#s2vc!@vzSm6{XI-$YxQaC)v;0TBB!4pKKf;xDPl*^9*a-zoGh+U=I^%>HeHS9#A+P#n)f~63-H9{-TeG3-IHT?ZIm8cJp5l>LBF@15kCrf%)$XiT;k~2<d6kVLl~EuZ)UZrOxPipjfOjyqH>4BqFncG|^Vu8)GSvB7!TMoNpP`rR*_v1?N+cKHrUu)U}$N`G}TJnrXwyq%#1oGrd6c1Ctf2S<g(#N8k`jRGg}*Mb^xc7>Yb9V2bb|kkWvj-Lgv0Crg-tvTlzQWkapX`NcwMZA*Fs?lIvegpHM@UQ8vVr^ps!UZ86r9}Af6Uqw-scKHguzr3Bmm{yyhjo05j-8q-W!tygAm?p!fPC$J{K+sO~hUtuCJH@8cPy*>C(|2RWbrPr3!ZJD0YDgYQd^=ML<33{m!3h>$)LskOm`}r{003Q#s|EWoEvE8lxWla{6QsN`5^v44^Sg?GBUGy2bkU*VYdxu()?v7$WF?I&$AJ}fiE(8mbwR<%Rmmlb1vGZ2P%!zpW!Y>bf%L))HBDHkjZ0=+=YK;{T=KRm1bJN)?htjuJtvn0b3S+KI^`;Nv}EOT8+J*nouP#P0fG+e*}F2@Xq_j5Afm}F;Z!L(${bm%^loPA%%0EF!<V<_Im$7Sv*6C+Z1y6xo2KI<-;A%$X0}tZVZ6e!<MBe`$pNOZ{U9>&1c|}u{WMHDoV#AFJd;MvOlhKPZrcrWd@lN_DeQ*Gqtz5=MZ^y`i<-l~iRWAgn){XfyDE!;72T~-#dXRrnt3*rLx}|huB0dU#h3lq3Mod46>c`XtO~*5oFoY&9@8-m?be&nX2Bn{)ATmH;REF?qSngcMF;h%>i}|wvJ8*fUy8P~YA{7L#hX6VhbPt1g@~U^@D(;ZE}_v39Sxl^v9^#kgEYOPCLL-*_!fTt!1Fvtw;tMai~`gfMcmIYE?U(XExF%}-LxY^qf?F$oK;ws>#wYjkI$UR3HR#MwiGIvimVnqJy9m4Q&vHR$MT}Lg-Z}Jqg})~?AZ*mo#316S86n&kibEgbR_2<rRc~0hay~y811w+djdMrW$wIuvnp9a1Y-M*=h%V|l{&C+IVKRWN(HC9Bg@;@tLjbc@JWljp3J67tZcYn&p9?%={b1LXyO!BoPHVyCNS)rbTMLinVS+w*?>bqUrcOBVMw5tM_Xp8I4%D_LL)s#5c|0t>d2e`g0sK+^lP5{y?Z-b(VtRX<(@Xq-`@hrH{+6r!+&_41SalpE+At=Kx8y<?IRM{IR;Y0uGZfTVzAH3c_cgkfZSUmjJBCHYXgI&+1sCfv#B0U%=JJ}b9(q%UWXN7@2yOpaEsjZ7pV3tD^vVgE;8RQm1qu6G~K_!D{W?zE3T&3==&7gg~Y4F@XVLh`AEa}-p!2a$6;lz<JQ3r6cXt(ui-yEPH_9x#JwZNM#00=1;0Mx#h~}<vYpl+=0Mb`_Q5bZ3oAD_=*WJo(5Egug3uamoK4N7tgveF_%H4Q)`pq)0P-jL9Bm7?%uN0aktAN|>6u;7OS%?Q1e^TK7R=F@D5&<x1jOHSZ3M&><>sg@jn}e}KnskWJEsB@igenbg71_1)gkgI!pI&CwGV5%mw$iCj*tVXSmiRUAs$Cc?UX1ck`@oazj@7$B6u@%>r;(bMO|Xt_Sq3ZUZ*&?<=otjYGvb)>*OCmV2Iq}3JnDKw=So@*}BBG0edL4m5w{)K5)xMAcF4SxBeIu3-fjp*1H7WsT?r%bDK*woO|g*r!V=N8YUGn88Xk{ITBw2--6P)sW8E+?J+a5Gk!AJ^nan-@OJLuIrO|J!e2PHn<rA>En>++tQZInOA^$lqb&n6{`Zz=pmLTU#sz$7LUq~&DICze&v=X~x)B(>7zM*frjP?RTJPA1;{&1<>#uF~FM)mhV!pT*Qk85ggBP|G*_SjPi9ca9jae40!5Uz-Fzr#(&JK`@M#MP9Dh=1g{IEZ3BAisRGkH>qx*;Dsy8cg^HNl<HVNS%%?~n>*yS$^29>lhN&|cS>it@=-XH1-luF=i@LS5Xx4EVnJEynj^u-GkWMt#m7&jn0Tl6-M*k)(o?a~3E|;wA+=bw7P{JIHpbYi)e+n8VY1Rj0d76#4)vS!?0`+csV6nH=sZ;}7%lwXB|Qfnc+<tf94XslaI9r}J!$ki^=q2j;_*+!HlAL(MC|FiSrKD<xTQ@3cnY)>y$JlAU%iOLEh~;-s{hKJ451hiFC{ajK;~Of1tn5Xrq#OP`~QLtc+t$t=rD2h79?wjz<437zphU?%45hwjQ8CDvW8OX4t2j$}Iff|>-YgB=zP*xyrGZ*xXiS9C?NwnF9x>F>(QC`W<jnd35-y)_Eg=LFbY@;v*@`pan$9TuS7|5JDK_roD(B%uygZtH6$NlIFOAv^Q>5+ifTMTYZn312Cx0>NK6aIy0FNZhbDKff$hL#b^#Q_Wh*l`H=SDEUF}!gvHmIPI~KfmfUIj0l7`b#(&%as^bxYF;VDur$a-@e@z_$hD$rUROPVbco!jP-cW68wEErGXVL&s;FRq`6R1)tpbJN4m|G=Dw7<ba3z9+;8NXFHdvBN%)yotO=kR)qC5+XL6!xJh!?ORhipnAi!FLTU~7%B&Z|~^Z%(SzCd;9A8oUh?zGbx*HG4gVMfH^?DjSh(PfkJ;A(wvPVFUh`Xy8X^e0#M|8Af>1I6kk|4LPjVub!nj;0xGRQSL1=#-(qWm0mGxD%Cc+jd&GB|I^^D1cb4P6{S%1ZVuDDVN*P^7PHmI4~R!*9*lVIB~ZRmq9N=|hO{Z7`VwczE#ZzT*1#hh!w#~|N<v00g^6j={wEeLeT`9r1R4-QUsj_pviNjcOT86a`m={DQrN2%o)^4RaYN5|$PD{{`ijBO!!t)_%Blu*kwQIv({xm+VUje8&VRl)vUR7)fha@3XBYc}1L{RDfs6P02%T|TB%2byn8Ua&Ui$rh<Mb_FbBCJFB2TLs<7r0P)oSR}=#UgWDic1;$|sJ38~iMd%{+)evBRh_1N(c@11lxpMhw#df&{K$>-Aht&%wfQq^L;nWS+~czLn))3{97QDsm9+=cx`yDGT8aDxN3HHojgl%H~xoW^5`cJ-Oi&i}9o^u_b17?){vP5iH$0<-Rw0Ygk#9H<w?zxC!e&t5I5Dy+u+lAnHtMi%zT-z`@ex6x*V2<d&~~krPVdUJSvocWtk=mFV1O9y}281;6z)vz<>|d}t;G#W><j{By~Lv++r!2cK~NkzRcp2V`Oe8}h&m`v*^yphdN9wm)OCd;s6l6HKx$t@H;u*JaN&^?&D20g&Hk)}AB!*t#4ecyDUE)cuFI#vfM9xT?d*RlztabM!fEqHQJQAZnO&nl<0<mSZdDbw}4stvgi0DehKhiZ;ITqe2K2eZhTS0dX_Zy(h``GLi;2mqnerdb9h%NC*gRae6ga%c2W4D=cxHfdW5FZibo^*Vs8}Q9f3HXa7r<ITEOM^ZOBuyIVl&795u;6k%i?Z9W4JN(|5e;d>5iT)YWtXL(`>;aHzjli-n$o<y5%tPwmwvwf4z>L4Kjn?}%IotmcJh6r1y9h$UZDRh)7>je`z{0^1}hS}oVa2$&Rfg(b(E%ZMo-w#ybkTVZuWF^hDlBi6NA|aM8Cd2+m5*}1h(hFYAkmHS^gc7e$P8=>z(}|gr7;}^w?I}^0-0Q54FMaFPLn0Yr0S0VtY@WhVMqh(R)b|8IVvzjB<eGfl-=TsY!DG<EfVEHC1J1DzAz16#hC3pL$W>I>1A%^##+kD2DXPwsKa$dlR#e9$q^tuRv(C>ico-8T>Si5+VmO7&nMKsW$GQPtjE87f8HmZeoM3-)wF~%POqg}~Uyfb*gFEM1ksYn2^_YWQLXen>b0>lr6!!!xtejW$`Mk}$E1UEp!b3!G0zQk+!yP}~)zD4}R_PTb*ke(*hLm*Llp!KlGeBTFL$c(FQ}^9LVC;&v&>mwfaXkcE>QNSp*9yBVAEdN#x9D;xsxX{&d79%UP&1`SoyC;Shz=RAEipF~T_Y9gcswBXRGXR@ZaAgArED<?llLW)(xf`w#FF{`9XQ`u#~D7#bca+l{4Qm~zFxJz*a4*Hejzpf#VMYtjQi3Cvq_TLBdk<5bkrmP9At{W^&92m;}BN+l4|K^1I<pCt?EF86O6~K)=X+@dRvZwTE5yHr>!s1<tM0FgeVy6pgltx)bVn3Rl-wM^449q%~w({0ss*~!FnE#h>boGCyR0+#QkD?>^rAocAd6u0}itbrl2%bDdHUazO2jmFN2(IdUlCn$*fjtrazwYH+^m<8yH7iJ4(yQJ@e^I2X~<%+CN{em0G#<bs$7kQY(k1yCDr?y7!5nsc=7;;-iJx9hi^_*#S3}zXys@yLC(DC`|?ZbW=G!PtUEGqr@Z4Hi5LKOl2jY4cXB#mDEP8QWx2E!c-0lEXO@mlr?c%9O<U|Qs<XS4Fz`K?F7zVTmO5dQhJMp)8a?N>GctQ`tsB(m86e}{_OO=55{~ve<mIcQABjYKKYckpdO!zz0VxQV<S@yM~LkVO;l8C*eJJ*g$soEg(-Ca`BgfXs`AOD__YYk@>Y+6MIhdotY7;^;GVlqgV2K`*4X?`dV5m?`3wx?q2#h%S<-ET(!qA_O<G2Ed*r4S+@f`B8WjoT5Q7k1N(`Z!oqs(0-UjjzeCE@B0+-$qnjr<`dp5_LZo52zWFir8PV$~*uIjw5p0^9?b(LiPD3p-VhtzqLFM81|{Jv(f_w1g?K|5*vraLY|*xXtO4MepKSGhMA(;YWKW!-yHcOymOb7fiF=4x#3gorKJAunMNdNc+IR<i_X-bYg!F>jGPs(GF?iS5-VLYi8cySjy5E>m^=tIAfz3Qy3-2mma!fSNYZpQIs(djZV>Xgma9Q3jHpwyJA9=<b7MI?}GZiW{cen$t3LFF`1kx$MXA<gGJh$~NX9fb-b1%_M#qXQeueZ&rB795VIB_?Pi)WO1f@<}n9bwr}Y_m7`i!j2jFNpCl&!{vVZUzQ6o1jhr=R_-T*{XkSghO-G$qIj|nZnx{Bmn2U;uU30mi+9D7cK=GP$g4=L0J%^d8L|m*a90gf3@^9p2C=`0ZugagfGqS|TBd@BQ8cb`^;%LYOt0EbM#M%(KRyik+5i7gQK}`{dD2*o}?KG)==<CLE%eu0|qXB>^ng#IC-Q-KIevRa^(fV~aCyEyZ9S+YVWzYmGxAHgT&hcXQDbmCIv}iD@FcLj?aFVbMccz4i8KO3N$3yF{&icb-qQU*)@dC2=Hf6VOZN}laJI)~0Jk*W^umJd6LhLur5QY~)_dG6;8XsIk)HL?ia-kgFpGxK%ogwxd3AsoZxJ_4=rxcn^h(BE1u&>{-ek+7^gh2>_MDv-BPh5v1#st#mzpv?=k=$h8>(HOhH~{GYMHDhc5Z@nH6o@FKjL;%_1Ex%?af88V9v>x5lQ`66qmO_k3ZIx)ny_k%I5v#RKPb0I-NRh&-H0kY94(EU@U&Q7HMfT7W{01mxi@wcIb3rMBe)Yxpc3W_2u}K+pu6&_BAyOcjA)<2wJ&3oEy!euxcBzd5E^hH3MP;1h5KtJYea@*$mRv2qfbC1Ji8fM3?@A$zm9IXov<#Cq*xZEM&v3-utw8{8~O-X-T;i}?5P|$IaF++vqIz%Zqqb;q3yfI+t&5Irmj5?dqz?tPXtgs#O=A^B@CJJT!lEEg%M*B2?PpD%ZAm(FbI)?53G{#Tz1yaz+`H1wlSB{u(Gfg{ZCVv2Q#sue-fWphmW5sm&hL|Kh3b*^JxO}O)_qMlc0z#A3&LrBIH#w^308w+S`MP{)%X%^i+?687>&PFl5;u(R$x)`8~NGw5?t+xK;O7^#PN=V~_kStngquF(l9m3N0O4q55cv44W2J3<6+EkEh;tlqM*vne*@d7ADJrMb#C#sYbNVAk0D;8VH1$jd0aguc;PiuV`g$T2tM{w3-E5+6pa3MW$;)!e%l!COT}LCL%2xYy)j5CprF?+?N$-A4Sh7B2vv(pQYJ|DjC2&r4suB7Tum3=rIH0nqJV(WK}h?q6@aR<Iy%Snv>$djgIBR03B2QE36qvXFVm|!DZffis82sCRdD-zJ<%9;>ksig>k_SVY{h)NR|KAyYJjJw^vKn`4=6}lyp^o*o;{PL**AKZMyHg^le4F;<%pQ9b%7CSq`@IytLs^>Mw7ZD)m~v+Svfd9y7dL_&KwbmmFy#?f=`j?@MD(CN<t(MQ}nbe=c&NO8-#WA(ZjJR*<JEzQUKnyhDVZU4w7}F92o7G1iznwt*ctBOK7d8JaA!UD9=0ZI*2|qy|-B$4Kcv;b!#|`0rJ6#k2h;8`raD$;IGu;f&T0dIpUL^LN$kTIgnnqO4QvWrY=N>C*A!%mh?bHOC&#@Niiw%dSJ6##%bA1a+6y_KV#S{=^Pp@F3?fTGY3o_L`+0spjRM^68P}3c1&GIfzNTEw;4{>VX5QtLH&^%JbEw4>yC(vwo6rPU2c{gl<L_Md|5LY7d}dgCO)M$KZ!uKpP6I8g2eP(xzrNMN^67LJKTv;rHKP6BW>#m^Rq}TxBB`bjm=^GHiUzQ|V3d@bw*>8_qk|JYg^>wPG&w7u{}M+x<-Jo@0##3M{!^{icj8)z+>c?O_1zaZMukB<z_#ci>Hc6gNf1!)cO?Blili89b7pM}D@4{G5G96%MOU<lZ{+een}pf~lODl*SiC|AO3gVUX>x4y$|Ds#LZkQ}-*hX^-}3c!R3pD@{vlG*gu>?>UR@xPu&SbQWByNx9>j6emD5({C94_rSH|Y;psn^b;I%aACdCIt=x28Tn(6-%l8xH{n(XcAniAhUa=pMI1XQf1<b|u4<|7HIn)Y9oe}#xQ?ivfmprPV@6A-`7>ku7kA|?3rgZzXH$kIMKe1W^6ab_@Q5$*F!cswHxF3^wCrB>Q3XHAkwRw4Zd0FRJBcx909QKgeK#cpCeQImWhIqGGr@15=0R>Pon?isfFHl6%k~?&4D+dvkQNLr&VZY_345_oqC1H>AuP}(8b3kA4%5(AYu>p7Qac|3ONBYt7W!#H?V>*dbj>ldX88^C)y^dvz#qDW8b$M@<+^Fg8hA#J<Y<wH_z34AGq>>XdPa{xL!?glYT9JoSG6UJgbikS;$~UZ0<x6m0R`-M#uwU%NWMw~7TgsPRA5Ja`D8KTf5vY<)ZB>s?Q~sc0^Gr+U(epUQ=9Vs?%r?RF8{{WikJS~N*q%H+~=jC+V*13PjaB;JOq4?G-AsC6%WV61&)m#3AS*8$>o4F2ng&V8AH(KBZkuqo7sK`tKbo@(d?E5K-PBU`qpIotU!BmBhZUm?Nfp(n%L5C(IqniM2Mo(0>c8blAKgK5-evMnjXyNmZI#P_68%of&K{@+SPTGk9;!>2t~+_><KlefzA|j>vsN1({WxFGGYm+!$qNQ1qg+Op$-TcU2-Ga-I%CDJc6T*B_o%Zj;@QuSAxXDTLLpO8@|l2ia1sS$aJ?dRWL<N<Ro3XG5QmWgQZ8c@t3+ij{Droma8Y$SpIS>1N9<s6o&wi<E~fmE!+$-FN$#^7G6qC`wWp@DN7(Z#vUVtA`Ym!?}@rePKaYn@vCHfNEtQTpdT#FT}C;YeHaBQ&g#uaip*VO+m<v<FX`TH_6j^)gInLGc)Xz?3j^4-YWR2&>scEXj=U9*%V*cM*OL~9nhEq|QT%b{e~RF@-#Z?^3II?sIu3DCSjG^_e1KkkKXy#6*2uVcM^W6kuc{a_GMuOv6%Y4MVR<7|k#~qO8jFTQm%p*RtOYjWv(0r@sW*(Of&&l$c&hY$4_y+lVzp3eM6QS9Q5V#xwOD%$uJQZC4bQQ+k@2~{G10un6h0_@!#!zH9v#rsPbJm*gR-WG{0|s|(j3=dMIYs)c;Nf%Gg$}O(Yg|D`cyOUbXeI4ZWG}tj;VH3J1E<Kf%XvPL?ajimzTKJ?W{k*Xy6F&3SE42?p2YF48>vaxk%MaXvjmHZ8_>L4o~;*3AAZM4q!vs7@|5~EK{MkLjA!`gVH6)uC`fB0i{vt4;N^>=}fTC+u87oACTW{GY)U_2@r-9KdcAW*xLQbhf%Jj9rI3xNW<Q-RVpVUw%j0XWZh?_%6>B={jiZHg-s&V#1+fu=+l{c4ux{V1lffCZm_M>PKr|6D^^81v7?*f&|0R-hV(X#X*1|72~&cqEVoL-ZX#4+YgfK+^bOR0GmWS(yfQg=M0fAbnU(8=dO97P>V~=lGukf^T!wc5t{(1mR_k(C=!L!H)0D0@7^QEu^3W-yw`!ZyF08p`%l6k2gh3IEh(`d84@It3><WR$<UZj;BRSk38&3~+iIaeT0d<j5wBSl(CUb2FCZUf6qf*cd-Cmwu$e3bZW}E*!1E+$>ES@cfrm6tbj$ni+eu!d*_E#WglR*m9Op(@KiPPNNs%!3Wx-_3|skv%te2kB@-(NI?D)~n{6M(iM1wm-1y4Dfw^Uu~u3(IJ{cnnthqf|N~VJ(B*F1RwJEKnvSFyC)h%`e>p)`FDxfYK2-q7;UxJ5u_XgP^C*3WiK9Q-Lg&k>+Hb#Zc2`IXl|==y6AIF{f{O0XWTMoeT26E+%uT)Z7<Fw3g<G4G237tiLS3ZtqR(?eH;^M1$K8@N<i~fTU)aORxIPbP+RP-Ha1k>~Zk|C;A$JpiTT0Ra@7|@Ei%;2W>q@S&n%n@<a<QRx_Drr4V2O@2E+d9+I2rVM%Uf$(g}BiVr2ib_hV+Owuct2COaD-ZS@AH(-+_ixTHwKAOPrEbpWEGwVa>b_FB#?WwNx@PjK!d<KP+%yI0)41|iM0Q=X98ZwpYL9D}hvfg;$<FER6&4)OixLH;luj)dyCd}D`Mjpz%MiJ-=%E|&*O97MUSchs+^iI#qWon@YLmM9Dbe@ADYFsawf;?-m@`7b?F=MdVUNzQ%J11<Ks`6+^DkS@`WtACfVVN}upN<O{CrvQ-9u{Zxo66|>XV@nCZRCT}uz;C7b~|-}OX?bG&Ji7L+ZBl8%8{jMfs5&@ky2?+^$3pt=H^Z+U#Le?C7q)JW567dLo2?w(Zzopcbb3Fze~H~7a&qST?=ABEP2-Fh@%R#5#51L5)e*H&!ynH8rxHy^76`PWhL5ff?mmytA&HtKt=}c-0g3U7MH*3s$GetbFzgfexc#P$Z@6IAR1y}+8Tg@sN$8f--7YnpMS3v=a~$VX>2%^7HAWCL(Tb{V8suRdIrhDdGbm(5A`ZN=v8mkmB&b{Tyl!Cv@1Skd65^tu1^zV8cpTU#h>T*o@jDpG5S{>zJaT60gI!E8&*wIY0}u)c1H5f)6rC)ZMr6`f!=Hp_P`@-?^Q)-fm9WLEPUc}+|L1l2?B6RolKqc#%hwk?&MogHmgZJIz{brx}|7C;Uh<mhC!V?0+CyeBAynhit**YC8#uRx23hGjlAwS-d_q|@l)_Pi}i%#@|0$a*9r{~hSYh5BpQZ6CPB^)oca_@L>@1e;_KqH*OE#U7S4iZ_5Y__DdK09m<n1Md3GtPWOt29us16Glt<~Ib#>@alNX6H;i5!O%!LYsDpEefm@@KYN5dzR!P&3rD<{q%UjX&gke$+FzsO2jgf?=$V>i8Q+DiKF&YL2zke4uMe!*yLe=U0+t34$iyILU_o&yhR=~#>D236={&f3PyctTEtP^b3dG_10z$S3zb@bFXEQ@;wEP$fvjuf}%!{Sx3<cM!nJ2T<vOn4P9*LRF$_wY&a{Cq$wyjdOA-p1qnh0-lk$dQ2{>X27b|cC+DBj~Lma$<`9GV;SnmaL@rpnJl_q&BOGg*50fsp@>>O8fM!nq)meXgMZRd1#XJpTYXd2R6y^&sXkk)k;Qq0gqqrmm4?r}RFIp@jga0sY4bSq)O1bYRt&Y}s}qSy3L+?Kbx)eIBBlmW#tbPa9ia+O_CXuxCJH8K5oooyey!b<x&80pX(z%QbTotM22bo-D>0kb`Uu6l{c(76a7;wSPyv28QZ5`tOUD@c{D=*!m?LCB@Khh$B!MPobrnviA$l<B5e%W+7Fi?$2*gaP5E;sE;%_iUm_jJh)S)^;NXtBzcee%EFo$j=x>u$4QGW0$PYj13><FSI(TQh4qqFnwMx;EY?5jax*-SPfV$iZfv4P7$VWmb#c4c8Y_AiXU=-<>0T8k=`Zt!J{pdisYpL;$&>?ha(kMCPo(a!Nxx^}~Rz`N6@l9djz9+num$0&~^5coS1k1R<63Xx=lOH8FeUBSMx6TDFd-;~PRGc3JB(zn0#MFqNgwQEWeOMA1c@>LLzlXl&Zmgf;e3{rpzmXP1{vuI<NyI~Kz`sDVm)nUMArCk9Gea%?}ubEF4m{CT+L-$pK2#SU0rB)xAotz*_q|O6z#R-xa(Pjh92eTlW1GXWm7vTaN48_DbS)_)0vttHi7$SGL^6U!*en2zqh`b(QtS%Szj8&}ZSri&}FS*0jc3?}hY;{KsTq@L1e|jSQQs*5#Bc@pKM^Y!Y=EXwee$I>{aRF88<j!NlrpT+K8L)6bOc6pT*h7j*Osu9I!LB<;X%f8qj}v>c<HtcU4QFTH5I`YIZzEr2Vr1?TErgALm#mg3$uLuzAshrD#MH<!-v<HGCPuhGOLg9LgeOV&sMR2h=*ByiUc43zps<4VtZF>y;0XBpg=exLasY>TEbh;-f=Z79r#p9Dzw`qa#O1I&*<EM)nsE$G7WT0&zWbjP9y#dZjp25yK^}2&;Sm;o7Fq8vM##Lw1@r69yt8nhsmDh{*P)Z5H=2nRbaVJwRrH{)nGx>WIl@tdiYC>V<}tbd&zIKCPz`|roRCxldtcG-IM%jYhdHjh{mtmYj5HG*lIo=b!a}e#>cE{Zqko~&v*z3BCnfKJ>?DI@8xJjl86aZwX+dH#Fm9PGouL~BC|#$%Q)7`UP?QP+Ok9FyAqw(a`bZ+tD-E2TG7!BA(9QVLQQPTXTgBBr(LLMA=n0Q$W;+*Y3h2B<awxQnSANH5oAe1T!S?5!J(eh>Q1O1(7`X+ZCg8$z^oz`|9_AKG(-{$<3XX&t!3KOMtaw$wm7<iso~^||-iy@-o!H(%wOvd#Lg)V<3Vwi`>A1N@d79+ig*1~~0?;u?Br07Lr5A-FPEmlMX(CWYK@+F&Dg~>DYA^%&)vjK1lI_tcB!%UP`Ebc^UZn0>?1S=f19xUS)r(=@Czat$`^rfXnR`Tc?VTT^rd(KNV0JwcJGtTo93wSUnOZQ=GR%{TYD|rGu&)`81HQ3oyGXgy=CIm^Sy{XyaUE9*T4ic=0^!J&X7$1GCVk6;Bbcq2S_IyHY}9^0(&4ZPN4Thn1YL+g{RboQV}!-OCx)B=fg=#eN~L)#(kaQ|2kd{OQbzkh_~BhZ+fD*{x4X_c`cI+@FEi(*CeA}}1Fgt|M|A-Cl_C!=TqsMIcuG!GC^Zx&Z;oIYMg;$duudQ{GueDjBMoQdLuz|_#*wOPzPjG(D31@t*{Nw6t3nfLW_0%vpAgDmx2rzspf%Q}kprZSe<N*3eL7#j^vIvn6uax{^s@QoT<t?0Wt_6wmmsuG9V4Lb9f=k4imIg>VRMMp3UV&G(x?w%Tlq8~dNQ;YicQ%m9@SP>nji`_vQHAQYNDa$`a><Zo|W@~6%FyzmV1K`a7QpJfP2OniPW?LK~IP@ZJmozK{4M^Wn9PzhaFG;+}f6mNGyq1Si%63?SfM5;~x93Dq+vqg<W{a2o98|i~#yUJ7W~x=w)rs7zh@v*2TLs=9v<*t+`?xi&_5+{DZz$TQAc9uhy$IPlSfi65~U(djfjF97VxeSyp@}p{;r#KhH@~sF25;&|y3)@gz%>GSr_9Qjj(bWWo5#n<XJ>v3qjVTA@tl*MpI;t9Y7X;qcq#ko^=@$Nw3-%>ALAWX6?!P;(5P_1sC-A&4ENz|LHNN<+L#z?_8^$3r)>mcYs2oJ4JIH{;@xTC)C;nR!`_)={vLc83u414YO(Z7ef25f}%Fm4308R`3<hj7?9(mQqsQkEw805_tB}orBIieN|KzZuFDH8rH|UALB`%g;yfyeFx>8Di}pwRUy1=*T9OY1V(V9Je~<oFf|~Ie!+IZKWzz~tf&Z)<^C_u#sHS$+p-cuV(ERaXJ*W0`j68`Er2oF*lT4=1-d?C7CcQ5M%s}|0xd5RGP5=zHZYu!?C7l<rbsnex1r+LBV^~F={^CsXuUPSr+g-THzV*hH_xunm3+SGW&}Wo;Q<;d0;tt|7EfJ{N(4EzSaSxQ!c|F_Al<J}#GSXoV3|vFQs?qt({VgDVtqiK81M;<HY^md$8?m4u<Po<Jk?G+XX446VT6y#B|RlZ@{8u~XsdWSGR3|z4rip|Dbk}`6##)x?eW2Pg!C?Mlex(J7^+=8p?IED&Ch(MTNYJJG*|#s<QL^^pZc}`hG$))6Y@eXCBZ!t;_aup4WsE6%7hWD8rDFXeBA7ru+j}}8)#1uBTP32hfatcAb@v0Zo$I%Cqs-&Bjl&Ff_C+ZdDP!oFu6P62D>hsafzjhh*@)lYNB7Vjd3ZEUTqXPC4Un24LuaPQQs1_?cFqlv)ZI_qRz?_bWXlEdp`6e6UO)?mqLW)p)pgvW^(1xqO7kA)N#y@wC@N6g)_+qtcJ|jL`e7~^F+6m)azn#V=v@Hqz1cxPS(=$oy^wKqiZJPM0Up7VYU57$7^<d;>{o+!aeS*y3<uTQdUEPmh0(=k;!vG@8)>A>6FivJiAQ=^%gRuN*n&DTEOmR%(yo5O_Y5Sw*jx}MI4qgwfc|r<Ao8p`jtrZ4z1eiG%Dw9$Y(jzsTmUb3ZP2n>TP824^3-W?stoFZ`9lVef9YkS84~k#*lyj#L@x>>k)y<0PbLHI@On4gz>2<%3E_{L;+(bHSry34Ra!P;c0_3WLlI!HZ~qglwj({r-Kchpga-7e+~}s#r-)#FbGkUTc*57YNlY}1p{>vB;1M8^qt-UR+H*J3-f|>+&>~~4?jlwAE^!3yWR@{N_+Pd`&q)qRCiR+hjdW~Bd)^!n?bk6@staL^or|vb4pi3i`KucWEkGm5PpE?BLtZcaCcFHcDRb0@lKREBGD6Zj2E{a%9Mj8O;!`|K*jne4k<Z{z-?W6n~^!DlJ8TODWxL#a12!Ru{%OSaXauwrs=l8RT>4kCm?sn@rJO>B@=ui6{BpII)yk^5dC}hmaAk=ch-!%swE7o<1}5l$rK(9C`3-~8IpFMV6A^o6&@!y0jpFTm*)jXYFv+FfY84vd(Zm&)VZSXJ792cZ#IzGhf-P{dIH`moXA*Ag+BYeXlWn<{f<3{jDM54GXW@xtld^qClsn0Q>kf9d&&qb-&;qN2#-2^gZBmZWIa<k#~ulvs6s9H(3r(!?~9H`^F@@WWSb&GbUP4&t-`W30fV6@9K?E%!*k<50eGR2#q_f5V|C2i6Ft2uC_SZYm_yUH+MMQFH*hU6@Ib&sGkxn|&A-=DHM+|*rDN69*pVc-e55yoA<>yW5>IgmJ9PdDONN2;K`wScyAag$<cf})m+)X6lK;~4azgO#j7kjh?(Z^G24SSQs1qppP0!w!*3epUWzhBRg2REX44`UExeR}E4O)tjL&f#_gSS`!pTAkwgN-d5u0ucH=SJ1JTD!CC)(K`UI!n(V;zt9jYZjj5n*Eg85yNG{w5ROAnFA}w(S-Ja+u1Fl1A-BpLx>{z5nzCk%Z<mN>)ZKS5(@^B+S(fmS9m25^7eaL{1D$ZMeCjBYM$%t5O0ElU;sDZun)$_AbqLy4}9`<8{UbZSQk`P-Rqcyx}Vxu8E46CNrKP(+ORqE%O&y$cy6?xU;MSRSWJ*fl+%>y8W*Z_W9sO@>&*@Oe+4A5PDxz`m7OU+4he{v!6n!GyzujorC43--Pfg9Ee=>BF_Z=3()>O@=?J7)Ew@i4^e9&E`@wu<cND9nf5F8-X083%qkobTo$0m3)8`h>$NF)SvO61iDD@5sA>KqXIaG=*?<}P=!Knegb5*S!T1&#xT`*F-Av>}=kfy2`&i|l(aQzAT{=m>Y)0w3&2ZtwY1S!^Zuv7#qSh&7S(-a;P{KXr9fdGT1K2VHz!>%Q%W6iFVQV^8uXw1f9g^Z-)kO8*XND}A6#;!&Oq<Z5@0Gv7trI!soa{0i-XM07qMhXA}v;n(iM2ugy30?rjnV27ZrKOY_+tKBI4VfP@hFSn6<B{h+A>OKMt_MQnPtDS2=kfhY@>+lU&Q#BpDaOV1mns(T!wc$;C{4ga7a4j8z}CHk?}`DV<)&JpvTU`a575(;b<hs@&t?ft2{XNn={Q+ip+k+jaZI1@uj)?Rj^SD^uZycBI*fNUPKekn(q#xQX>$-n&JfJi9Icaq8mEToZpRH&3Jf1xNbF$lyEdwAEI<*b1EEfU;8y`s%dAw<10OloH|u#l)tAG1EL+o=BQZB!Hem1(YO7|bO?<qL)y>02!Lf7_((q#8fm{4*mrKT2N~mC?b>fOZgRVHqyYtyo6y})3uitAb)ay<Od<IPidjt@*mcylixdEJLup-Pv^+3Z8m+go9B%~9LkMYCqaf-BNgx(oDt;Q|+h0EYz9lnz>nI6wOfwy4zAqv$YR%b)nk}!HB;$MfXu*52Qt1QSc>s90s%e&}mXJkic1u%-hc%l4p<*aeU@3E0Q<aT4dj3DG#Ap5wZl7VKMNK+5W{H!&su$oq~{Ck;QQl>m}iL>Ikjw!ds@%K5Vc4NA~K(|O}Zn=fQq%Z9=WP-d@Xnm`Hll+fpT9|XgRf-j@s&3-G*;*P#a1sw$?OzxSmFSt7dsNd}?$;8$><DHfBM6|T&tg@UVjZ(3t%L`lbW99>>!vEQ#(p*NPM|E^l~rNaRug*#7A5YdG@@RBi3``fqcsA(ERi={!qd!nMHJav4^c59`x2rs%A{?w!op<vbSSsjZFNBK9=~0QX7~NL>>ZqYX|E(nTk60oj<y7XC3AyYrK(dPv?As~0_7#L2C#LMX}qL$a@n{^%F*NF<DZ@HqqH|53eQPF2rTpC59p_vp`LP&(s0dRj}}c{39q12(=n^IR?y@c7bTh$B_S;>Kk<i8BzU<5(L<)ta6R*)__|e^c;NoTEHC+p7f;bo0{Od<v*6XkrKlKG$|X;->5T>Cao~w$0&fMTo$#7nL#4D0X1YuhDbAXjn)OTTtGSaEN!%70m4FIMpbY3^*j>%mh~<5vf}AqJglf`ZhVv5AZr&vcajL=Kx?WKC&{LWuXQ|;-aOKF+X}UhER`F(x>a!6jX^N{&pS?;b2sW1Ew^UI3Xz_w#>=IzoKrodLUp`hvGbcZ51!qh1h&-xZn5o5X7VK>bfrJmBycIT`c<uST-;z(YRA<;hu9`bh!fO83{h)D*(3EMHHi#ms^Cg*cK@nv6Kny~ih_YZeZ=EvFwwc?g(9z$8uaD6<J_jw<F-K%<xolT7^)neUu}PMVwtR$hD%1Oyo2Jrl4#9hC8UZF995K6M2@6JDO+=wQc>{1$@Lel}wwt`{0P5P~FVxk5RAz4qZ8-t80Z^_APk|cK-oQ^GI;p81sxf?}Gu*SF6`hP{qoJPlbY$E0z#Fx^(GaKhkE^4vr*CPnt~w+N8@PN+LSn_BCH$IUfZa#`cr$)xG;d~yb=LUKO=iM$nSh}YmiwS+5P=gCFPbGh*>Cs+P1#Pmx{l}3e3aOqjDnK<#YW1}i1y%5UD-NO5$7JpHg#FH3oUQ(Ld#JHY&JkX6fB0OitsWB#q#E?zB$}Q<w~x^6w^XMVr|dg+{&09U8ua(2^4FG63|enSj##QkKV-G2f}deV~G-zI)<)Up*yyCTC2~MzEH70BK%?qEl_}I>U1gcAQmYxg;S23tZ`i}NWqp+tk9Zf9g34p<ONk7Acu-u(>xhGUK9aaB|?&cf@47Aj-R-_=8}p`g#sEhD({SMy&H>k(u~#ctJOJU)OK^|BlW11<I<3ww4Rj#q~`JAPG_(@QmrY1&AKw`)vw7rWFg!6=KX3{M>wYJSEcfpG@_@8TA=YdSwTBH#oxPt0!)=DxM&;3u^mhW&I(;A!YmmgA>wn}Kzvb&ykY$srhTZ_Igfk~GjjD^>A*^S!XvS7tSZI35-L+CYz^=LUz9&fmD8|~8Y&%DmsZkJ?K7Ox=bnxshCHe-R?DlEP(ZKF3iacf4f(995vK}0T}7ZDV#FUoG0G5wPD6O($PV46WvPGp$Ly?4zS)wj;_Kk7N>19>PxCfKl8N!&MaE3f%{DPIYXUDjfu5091_m;yAhN1XQwm4$J)v4uJF+)90PSVE32}#J24)LVcHV@JHz!$|kBsE*TjtD_7K*Zu&@lV~XXR#rWP1n6X#hjYNqdwt6D9*)z~;=6g461ZuEJW(iSuB(p+VIa9!{2>lBS4N@V!^Fpeta0HqjN~{+8+<L^?ZfS<6<{n~rCDY=1L-Lv1IcA5h)>unkMK@QYHaeS*@uO<&GAtG_JmAe`e~oh}~2dwdQhI>}(i3;DC$tqXWpV)yG;709juS96PL0YV<0i!1;;9NJM=tn28q-%SKLlJJRnR|V4d2;LphzSvfSwR-Owt#Tez^?tPJhF|M%@k-8`Yyw>{!tTjFcI4UYFKLH{*WSd-U5Ea;0BP=~+whs7dvUmnBJ~4iwDh$%|I&P0L!D&sx=Ees*wlKd5*=afy0688khm$mY&;iPjhwZz9mStzCv&ji(|(V=S(XeO0?21{LFD75)KGgZJVlo6E*hD%BRtjByU7Ws;hqv6joCNm#TJWPx1{=nxi5|Qpw4b_Oz3r2S<hIA1`|l;2c4{<%0>;@@%EuVV#$^dNPCGbEQGHr0DL4_^8_c2PDa8>2g+3+hsPlg7y#Gtw{${=OKjG3t>b7E$RP<sU9TE%C-zK~pSlM~xC4Fiia$6aRwmu?MN_7VZ#v;g1i+_^|3eNp=&R5DzjZdF(qZg==XBqGiO?hwFMo4))+VLx@f^{VCEtJU1WrH=8&cvhnq8Fmc3JugYqddm(qaY-VJBmxm#u2(^^cr^W=MsRGH;UI)$-CaN_!WlxrCyADc?mU*XRH*b(q<6AzF2Fysg+le7Hy=o-9`}L&gITDJ_Blsc0c6Bn8&370%trkx0A{iEV+Tz9yb8Vyc@60lxdH(Y>o@6v3~IK$}2A%$ezoFMLy*0D0>Tg(q5Mv?|dav-0Us-14wsP-N-Ol@C3h-1gzS)Wv3>w}9m|#9$ahXBLU2xXJZoGFs!l*tEEJJ=Pyqs3Z*2Z=zaOW?*Bc2%=@Y1>}6d(3Mv0BJgotejFUR9JSC?pz4wpSMq_-82hz(R)9Iglm9>pv6|ru;^zYC$B@8RrTh+F`>?jx^!O}vko?{3%_1E_A8LU+iv5|nruyA1^a<R2x}nPcNL7d+m=--CE8z!69O6Wjy;0x&JI&9>q>a#CUBNz~CwWFg0G<?V7J&eu)XUEjU)Pw~<dCxw7RX9JM9T<?T-VWNt81DtMLpO?l)DsvB1>Bt+>1_rS9?%Q_tPfbJo3&|1uZixxLH)GvzviI728k$V)F~tzeFFFq`e(|)_dVR6kF7x!H&FwJpQ`Wnnw6RHqQL2-IBSHGw;AiAKBF9qoD968W`N?a{H;4CGuRpbUtz0#z0)(^5tO}3`a?wK0OrQF)%On|I|><+c`d>AeVM5;yBV-py2tNYI2PwP~{orh)sDU{P(T=&kuDcAmv}UM@}HC(ep5E$nyzh8P09!0DNS)JwF+@*5ZA=QUo}Ks^P$ot6#9g1K9O8sD2HDJ%6lSFa!tV^Wy4S8na4|SZwXcZgM>E%h;kMPgQ|nJwxqb`0hq9`4iTrxq*e4s%P+!45Bpzhp`tcS*&S%1OnWLJg@~Fgm@U)2{?+wo+2g?<q_o@K!C^~{dI&h_n9Zgr>|!QvgicK)i@ovQNvRTowS?N#cB!Pb!w-QvCrr4^~1)hLkYHELu}ZLzywtFM8Ux&FYH7IiGpMxwQBY#7V$I&5rM={mKko7KN-#%h@Gm{CB_Y`>12BYduGL4M|CW))lqN|QWV1~Mxz<DJXkLAYQH9Y1dztxV4oqjH0Pnn#Lki|1}M$_Tc5<u{kA({pOk6#>khF|Rr0!CNJ6Ui#qS_?`hg$_>>SkE&!70dU-YaN7K~ByFP8O$C6aLe&s*WjNCk}{G4w@p#6GpQhX5+@rJTb44kL^t8StIgE+|8nzk@EHW1hKWNXd@*r$~w9SP{qol%pY|uM_1^xgva9#X2QH@A!O@Y!!&39#msdiQS5KM=nDo82o1o!g!V#_=Gf4ty%^)E_O9-8%W}qZM((^;ZL;y*))G3f&i2dZZ#<nY~~w=k(54Gw8?;wfn_vyf<VSiS&W2}Iza-IO&~KtE)B@A+gCY7z{zz9_78MGZ_;*WEJE1O0eRKD=s0Q|9jBnEHrJ(D?s~y<4{H079Z#Y5Vf*&{qeG4oX)ts#p}^ruR9xCrU4mGalJitS_S@AdX^)7wr<w0)1@?reoo_u(?txF%6*2H8lGpKxb0|1$sCJQ@MU%Vb%}kOWdYB6D&)?$Xpw^Ro%(DZ*#^benVtCuSRyl$7cX=xbOCH9y-`0M+ybS-1QdY9ZTSuIKtbhk%w#X|=*M;(?SEr}ihzXT0lGAqhtQ1md35%A3dxOzeD8pxsKTgdLmM$yn!d`jz&DCAmx!2OoEVTXm6QObM3Nz;E4ZuTtIt)<okwNvh9xeJnPs)IHF9T^F#3J+qZGtVmnT4F<1v0BWfki55QvF|Y-BDiU*TQpyU$|QE*zbRutRp!^U9H`6-~%DNdqt^u&W|#8kr(9PWTarMT8eE_dnaiSL6}rv@JnGQG`KnWRp$MTcZ**JF3lMD)$KkG(GnX=0}>tiTjjv|PT{>3p#Y@#WsOHmERk~ltfkY?#a2azNY2QCzq1B9L3k{rZLOvmq2s_pZxLk5aKHgO-<Wr6T7y(dyw^avd7ogtTmVNCptpbGo?4>wl>H;|KG18L*-|}4Fdku8sN2rN0>-@$#~|oKT8Q1G6h%Mh>mrJ8wJq!PnMir+Rvmc`lW<3RziYLbN8F&0YH2J-Ikzsg5w1v@xPX$zxWsfol;`?Q+h$WP?KhE7%={ouj~1G?XN;(Y^XdCz4tCGC(DP(>*%D>wM<$tsR6d%8#ew35Du{Lv2QLCD3C^R_laRpZy{g$Hly9djYdVDu$MJb2=xTU$yD{TSB*X-v9x2C6Z<H|+tlu5_5YhKLNb(P`Ro9CY{WYf99X7YCS5<hRW7S(3t-3){vNPXOb*2j7J7Z~?yrc<*eqd#@RpO0suwl$OSrMr$^?FDgs}Ul}2VMXNt}=ZN;LA^U0mb)j4v?fjn8J__5+d%ib%<7OD+<Gh+L?1<WvBDuXE8^bg5gmZwPz{1##&!NA>X0ZZvZ(HibzjX5pU}jX^;{gp<)GUv@$%?D?aneQ9Zgg)^G=a1R5gexR&5+?|oE6hLLuM_cX+hEHl5ASLsg4N%u-m9{OtZ!J)5GN$CqXA#|?2)^(2AKxNadB&#bTuhUoQefla9`I?du!Uld{!|jB*7wa`|21(k)7p8`IR@r3f$gd_brKYSma63N)c|)0#G$L~ke@{uiy<Jq{KCgUV9k3x$WjmadeIrqiZydSx9;wSRIcz-YI#p&J-LVSFq*hrC{U>rxmjs=z*;`Zl63g+LiA?jdQQ2bhpy<<wrFWK?=^UA@CmBc!O@TM|g(C+#mndNfm6c>7Gy_3z$K>WfxMs2;4NiC4O;oy{1E7SjQWD1QQM;c1Mf#9G7}<6bj$6?D)!nu<TE3X)5Ht^*63B=m@S<Ejo=FYA0U{p~H=wvtBR#T}!2Fr6b197H)py)41goIN60}0w=_ywZFamEG_)Khd4vyYRxYS@TB|Q>iNhtw4^`1ktXC?cmtU9MdM*{)M>(m*CS%jCmHFS}mOoHpp1p;wZr-N&a5*TFw;to(;(M9F}^Wpv$`BbAPMH<xrFjg6X4zwOrz)S^)oxyh6$?d33P~C^#@Rj!yT#V%xT7f|L4b4mZFG0?EI6}5N&TYZp2^~~_k3Ie5`QU!%=V871-t;q75J70Fw5xKt!3esQysA8^>)BAEDl(=pfh{%hDH}r7tQ@pU4U3a5K?W%P^W`Ll#M9NJ?9fT!T^m|m;v(H~)ZFEmLXn5SxD?Q>-s?*tG-AvX=C-C*^?btke7kFsNA`&QHax6rDS-j(Pj>(%&}Ot2)p@q2o&v~sS1>cN%K+&4>Pi0_XEA%;QDjF=jUAPT7KRrNDLrUry@RDAnu3|D9emMzDhAXsnA3BtTwe!_ekv<G>lN%O#zaOIU60tadHz#$l<@^Xjh*umR`j|@gb<fepbF4>P)Lc!s}ac&P1!q)x*SCL#Fkx#i7{qm$S@=Z^m5hVnwUJu%<{JuW0jxy8F4(rwi>iTW|WKz*-_)B2a#Df+hc~<ZRpV}Aa>a>;n_!P3^z8|h(aQ@Ibp_tZp`OnvVv=xEL@PINTS*uyOWD_b~||%AuO3Ozp~m+${~OH<5OC>tT2#c($=}vfvXg41}|$>@4W1Gnd5aKapmef!L8q{F5Sy#uj-DChy%tv7~Tle2}O4Z{K_S>PG5ROXq`TGQDhy|X(5d%*gDnbWQ!+IWs4j{<2o&+VH|n5NB(4OA^$cf#quy%r||^0;8{~ltN}Z%Ua(V15PQZ^4G654dX_B*Z%ix2j~?|x!Inb}Nos9`Uz96r#As39#(HBl1OW_QXRII<N8xHfj)dJz4E%KkZJM)k;?x;?DU;O3%?@HStrE&};CLx$6gvpByJA?HI6obAKe{XX==9h%q|rrq4F&b=dsb1}$1B`xLk^`Qokl!s;8^U(#-Ff*?`~`Hb%p$)okMjf9BFS3v_vM?se6WS%-fWk5}^@WuQ^-2?hiT*)eQvn>;V`XIrL>XDTcK{?RkW6@nOg8p8@y9_dF))+&*^2O7~%!sGx5&P#-^-;eyQi;|_A+5WOmskc?Vg-;tXIAwgk{%kL!!CsPSV3(8Ohs#3N+8**dWTS<U%T83Yf0b#t=t{qs*^xLIn(EIBQNhB0#Q`k0X9ehs!`CB`WOB$7^aJ;Tn3}@M1k(=8f&>Un>508w2r-`Q*h)4M!Aw<ichfb4GVib@t;ib5hRN%RzcBy=nW4sc+(NX>J@QWF6ST`C`)C;c<Kvx3!a%-=Vj!GP{xOV_3;&~He)4v-K!|ckR#s$BfsQ{vXG>s)`Hx_o-EJ5EGUr1;?6&jf+p*tifNaFTwq-?rkl^z(C9F+9tAF73qf~Ro%3(oquNC%anl5b@2AG0j?BI)0h>=dM(K!WRIFCy%4HsAq}y`W)@@Y1RhtLe}l_tbgKba5>BTgBbvy(J5LL>zL^gDN{l9LXU+vc2F$=qeEX$FckV%Ruf49xun1;zL4;fd2?C2l{*@_6=rO#VhC-;UR?wKST&x)KqM}daVHFTM#2n%HU5{wWXyDRWNSaQ`d^YQ|q9{<O|}_FXz650CV&IqgR}+1wC(7v@jZeOf$v*CBAc?*}qh5tHhzPOS?4&M=zjVoh0S1XhU~bOF_9>^I>S}kH(@~VQnkX3=JaoeZ6f)o<OV5IH43MudNVmIFXOhaoRY#Mv_#=JKCo>8{J-<s!e;8jqM?>ZBm_P3WDJApA&?rQ&*c?xCOEiVM^S<tZ3`!Dv}b3iO?FiM}~NbUI=-BfUF|9JT*XI$;+ysP&$V)rVhzN*R$gXtG;x*c$iLsf|)Rj+_cj{5WvWrx!Sxv|51cRRwPQqDd#$t!|Wpw>8bLKY<v4Tw_|@$80I4pThC+)dk5;+yQs*|aWPW7&v9<#!n^EqM0qBY7yhfqTv-u@@J>uW6h7ov1JlsmazQI<hWnGprF^H!U<6_IkyYWhY86{#g`%|bFmArLgQ<L6sqNrWJH@f-V5$uBWKbxpd~7f0xqAf0D<)%Nk9vN+sRL~No%V3!6CoW_^2W4qp7dop4AC7;(QHgNXKfa)Hvz)3h66V#Ld3BR9X*HA5?iH;xfjYapG;h47lE<|-B?;2B#6f_h%$8$kX9*<mZTMDYE~ZFKuSXnIb8rbkSv}6Ihw})GC+5E77IBd>oEr5{Q;Wu_i-uYN>xhq<nC$r<P{<j1Aa_t33#D9DkoIYuS16dB(6#_BIdlz<;<vYFfE@LXsQIq`-lga1cZG>6k|pvk?^-yYgzjnA#BhJYo8{QcQJ@=SgX>YF3}ZBfbu(k{;Wcl__fZg$|!2)i9yX`zQ1bI$w0GasWGL|-kPvq>VcZwDn}_7s3I5OIIXLpD2>Z*6eI;5@@JzQ?1#TPg=xHJ_5(;!MWCT?6qkhtxPh=xajPbyH|81>?j2_xf~BskpwZ@A5KYK24^io$dA0x;dbBejp&n5CeC!u)&YyGsQ*rW&`ToLN1Ad89h{=aUgu#r}S(jyI`Y6XBia>2!?)=Cs_5uy8eLF=RQY$90SLSrbI-l%lB63d;->zf~*&Gs%DAN0*Y%l2N7BJjEt(sCT;JpfuO9ASHTZX~s`Ev`Z=0Y{%C&%YzpX|7O5Ud0oS+{=EYzHM`rpz<~?xG>2zal}k-<|Y~mQ2z(6Y?x7KhULEL}MyJKCcq3F|ma;Q%Z82<5L3|e^^aR)hL+5A%O9yRBFV@ybZg9FA(tb);0De>{u#q^K-c_UKJDTgp2>nsc0lxQqVoD<gG~jpVDu-n4Hy>->q4D3|D%6iO$^emh_d}&Eh+iyOf&+5H~K#M{}wNYyudk9qshKTOMZXzBsR|MN;P36Q6k7u*_$t0RQ31Q*R^KW|_WIbsLiH)ksV=%&w(a^*hcp>x_0Vz=Khw_M&4f{I68HHwLsZk(Gz`4qc!iC1|@^wJ>$<FpN}9qz;FZQ#0!XZu2;%nME^{afdWBvDt1O$y|Nc!}B96#s2W!hG$O5HP*{!^*ugq?m*HQD>t$D5hPFgbw&UhO%5V6Hup`ipKd?Pds4Ll-b<~q_CQZND({*iC1-pFx`a>~Oea6YPN46CBT_xt{L@7uWlS*DkA6o?A6^k5lxfi7cmW7_q<EJ_DtxuKU_O9F_<nU$Fm1DvV{Dlmb4dHzQMiH?#VJOfiIT}2?Jw|2<Yl4uaR>Db;X(aP*bxIv--y610bo`7gf-H&`G4}^57;?t@yoX&VLN&yB%hU+N^^X}E}@tf;x;R@BFRh0S@I#<-S#QYx)lEld}7*`kDcLI-9$iSXV|hGyIz%xU)lX(Rw)Ps0F>xalXj7<MyR%Fe$MsjR*0E7H~ss9pqaJ0wi}w@GhZUw5n8nlrPNroty;ibAMD;$D~N{>vDCB@Uv1*Ot5AcnLu*Kir(F_Nu*O1$p5#fIpk*K_DXUc(jt(UcYavq-({sDKD|}uRYr_mkw3l~sU`&LqEmWn&U4EVu^$nx`&Eg?<eu1*A%X)my8p!@C6QXez<UBZ~)SV*f<ed(9B0~TT*6*uPF4O_;+8%Ei4PvzC!^*&m2^kzCS7v5L;=J(T;(zG-`HU{zi+Zb41ZKLoWl^hh$#{bE&rjT>fVhT$C|0;C{H_?WO~F#7gb(gTCBeHg*tgLWX{lTd&9XHVU<Mrcxq3&l%-RL-bDlNJ8`|~rskw9plkeRZaq4$t;SscPYnesoyI%H}=GfL(!<dLAMvNAo!Sbk=rnz?;q0Wcf!SsL{W(786i6i+|va(AirF}r;#Ms_O6=>^z*^6uOaGd~ye~NPPaGs1Nt-IVt;w1y!O95H7e_;&>ux1|p=`%!!OQrXy^ma0&+RNm~{E}D#F_1Yidw}2o1Yc^Yunb|J((BT$ATNdSxZGvu(~{V|XXj>IoN>|9`7%3JX=lvO2rlBn-Ks`S{Y~0phNjL|OV}D`t3an`2g!l=gH6t((}ZZ%mIDBO4P08HHTAsCb;f=h2B2*<)Sk8Ve3sr;;InD2YJ26g!!A(@i+}(u-<#@&lXHvR>r)HntzZlNb$d|jH6IF-zV$M{Zp~{W%KDU77w(yhvo3|>{<`&AaG4uo2_{D2o`C_81@RelP~}iq4~~vsT$X+Uw^C7pE-Q@JCSOg29&kHa>Q0hRYHd$WaA_Nyy<UR(!8%&y%}k@L2ZIO{moF+4++JtnoCTXq(4gR>C8VWF9<s2Y&Tv|1@Cwid*8~mYM<EZmT4>$$(#W9)jI|!HU6ZLV)x1o(#}01-5JcEb&C<t>3DMjdC0zzhc%%rd1XDJNnNet{;A|}Jn>8$pEW2-SD}>)eX@974fzy4@%%kv?If=Q^fnn$<uKsk5rqqO-UBxKhX3k`uo!CvZk`iO`c#%SzphjYZkU0&1dNwQ6gZ0>BPizMjaKt+txyKdCty%}BJ&ZKyho~v#hh3p~hUr2vvIst-mz=UTC8jhl-E##>;K9(Fia3&?CAfwMlxS5ZREFA$`OpIetx2d7tVw6w)Q3jlZyJT#lwjvQyh8&klnU5wXe74per5YAlEie?pZVUI0jYub7%^4RDTpqOmUjbK1(wHSJ3{2_f*F8E>*6kD=`BMmd<DN-pQGD34B-wFm>H#i5T4KwC@ct!%z>(>;6qsOKzrRP%bsSchS#voMU^>mEw$H&F|`r~iOAP06r%Yq1D~RQ(-$=xiti-ZN!G$yr*)ctk0u9(JIk9AnarF8{3bXgMsk2^PG0w59CGv}HgF;E!98d(%$tULQRB&ep$?~|Nk5E8$~TUoFB}dbhf3dNs~+)XO4y+{#6!>Jv#7)nv=6jeVEMA`<<Occv4lKz^m5>lr+%bgqdHus7?xCMbN3B`U^nqjRch`I#ES!r=II0)=}0I*t*XF4{m}2%C**1^n_fkgO3=ixZ3hU(3Js*)0$jPYzifr$L5jc0S+xE-C7fJ-FXdq@k@)s9L_<ruMw~O(aX>*ZZp3;1R9zYTKfn^!$F3fdXX4w0>}?o%#v~!S;kR&6^x()s2Xtg%l#@;CyHqZXL{W0JU7O)OHPnc!HoT*YIuLd0w`TXKL?}bS6{E1YTTCo^Am8-O-46CGk%b6|b3p5UFqtZMn<X8L<f*_^VTZ%4q+z=0lf@38J``M7`V}DhGw28hGGj=ldX0UDHmLQlgj%6q>Pl40=O|iJaKjFKcw$`EDR2j8N@KC6A{UEEkl+R4zSan~TD8dlG2I;erzbq~l?-D{!9zyj&B|~q6W0OU7hw!HNVVrl+QdV$C}Q9-Kg#oz8()FjLaTR|y-3t%l@l-T4_YpVha$=NUMq;*Lalh@6tNcHkk`J#LmqQeKRAYW^a+q?IG<b84804?bPK3x@XP&V$6bgLJe{guAQdA#nNHAP43ATaoly&K`UP{27uqeZiWX5s0I-ZWgthr=qw^RTJxC!uQHmraoH0M^0E@+0I)F=*BOJ%7P$&b7?sM4k)>3ZnI((%Al*&Q<6_nru*&=W=qV3AS?B2N|b1GRH%d$>&j?{Z=F#Ly$E!f5wz*B!EBLZxukXS4Sth{x=Oz7J{MXz6mWX4naVx~ed7WX^@1Hnwx3&_<aAwyKyMaIA?a}6iTDypYip3YO#U#f4>!yug343HgI4mR4m9~$`Ht)#LS(Ys4VKp5o7mX=}7g)xcBK`hd7w$!8|x;C<jay}XqmY1jqQtBYKQw?(mCQHI;|9u)EB2=k-jPJRs0)W|$&}VIyeMGLKM5FuXZ%!d1Y8!CP=4iP*{mG2$4g=66Dm8BWV1F&Pgn+hk|Gi=+YS5IyIYc!q>Jy(t-BQY#3=+JxFX<4FT0*-z;N}g!l7NN}Yssfi>@hnwIjt2R3F@J*A6R96h^ad+AaBnoYV7Kj8k)J!te>a2hkHz2p(C7{fgjbM$H0n+o29s4O<pQkMVSTaf2b)H@z99Z!;g#Ywd=!+2L#RrXHAJQpto)>WxDEsadSO~ghq#89vTT6Z&-RIU&Oun`qe&yxdRVKO?Gb(YpIS>o8@vkwgTak#H6W0N{c4eV~LipZS!&VBnQx=YV4$oUxJ%1?CMF97zk&=Eaou=gQz?e(Imlx7X#%>=>9MymE%SuzXJHfpUn2HKo~&W9?W_@<YUPnnWRu}>YK3ksSEH~rkbYk1%G3?eo|G=@z$dJ)@D@r0mR!#7*}q3i=Asgktv2)P=8W|f&OyPD#ku&ODW%!;<H45h@n9|aZL>^MNiGU)u{SunDons&W!<aU#yPzlDM#nqW<*sd{8l4eTfR^46?<2CzEvsysJvI1z}5@jv7*Q(%9oqnb+)CMVJY{MG5(~nx^=pkTFtT`tT`5H4hCx%+82)1Cm!%72nDArai{;kO0MZJ2Zfrv*LZ^1<;$t6J(hhJhM~#h5K{t5-XK}c#t4uEZuaEo0cB^Y$;wfr<pi0I^71i;KwKF0ENPi;Ii1Xx=xy;q;>oDHhjW;B&-|5n!tz=<=OZ!qJPn@5{GT~A9ZUwAJHz*g}U2UBrmo;fbPbLX1C88%&mOv>Jq3a^k^I<c#s@lt36ssE9C3e@pJ(7!(eg`K&(Bsgo|#3JKd_Gj95$miUz3>LS*m~^Ie?Hj-yh<tu4<rHin41N}iWRQJCL+#U)(@efHlvW~@I;Ng3)PM6?|euUEU%xn`(r@Wo1??J1E7A1L8BRFE%-xzt$KX%@6|=fH_EqzLn-7>bK+WfiveijA3bkj9r_;`O2Io#KZYaXbXhL;Sskil)OvyzMc~qM}TOG65h*I}w#@SSpArH5LJ%*PdIgFwB+6_kgF!6P?k-WClN82@$YaPd(8OU0T3^kwQtUj>GApA3~iES(MWCB(YZ*{X|vekW${%E-55(O7{R9a}Nhw3s7<my+_TOq^dPX40eQK6-MKQaTSH{m!hdswr=7l9H5jLE@F8<s6bweFb)(A*O1A{NZ^qY@00XyCglpd3$;;z01AwFp=|Q1dW%&q6cT9?9gRk)+<#wF%J7leDBkx<l5Rckj95&NM-`eU2wPjLv?jwH62|fjk18~YB3Pn{G?ct8&8!O-`7SQeqCX|0m%yl$TdW+`GZ!BC;D7=6d`N=h0pOPmr8rKjCO?<6CXJn$$gfAUw2x#k%U#LvYY0gbY5Efp8jb~C`E@Q^*Hc!`StV#A-QeyEo!JAD+gD{%Fu;Rro?n&VQpb+4htO|Q`|~iP6vVpc4hnr<t(cvIfYG<hy)or1x0M2_P^KY`06h$bkR)cyqtlD8&V9k{MTw?NM#ejs7tk9nAxIi6%dDeAhTBXmMg`_cgVv(L`am{fDAzD4_)L{WXhxAsJD^8f&6tDEsHot&IB)XfK!hwCm+1~ob~R3<Hq>pAE5^OL$kKhpTs>3zcaF3o=zy+wRYeC5=IR@;s9$Q)*sb<v8O@oJE<R!<$#{8W&ESK(vkTD36C&yZ&ur0*p{Hrew~60%44BXu8n_p^atL2*YW%8{WwWo`rVAf?qTUHcy#<1Xfbz7h{|QGD{#ndRf78^d;G_CcX%LJIUsA%@EYQ<-Za@bgyhqC-5VhS6qZ~TH)wqK)zU(~j-g_%tz+Cgyl&hxUDv|M}_@s+1sC+ba$WM5?Kr9&{EIEcayJ6&#-^zLVfVC($d{-h{Zui7L(R8RIi;&BoW)b*&dm{`((`4rg?PAuw%)Q921nXpj&qD4$ktXWpWm$}_gLD1KY$s8z0DUcC%O@=s%x4JOzB*$JP*Cfo)f~SlLo3Ch5HxYK_6j6?<cRGdN(GbDra<E(;uzfhkn?0erx#Vt-X+`%Fk4R3ssy64A`y#!(wV`KC{kP5!{j^L(B!k(Tgu9x6jpj_Q~O^=xux)vC9AQYs&N&JWJ$q-I|sIo$X^_}IfhkAqYec3P_C=k=>Gpw!N>QZD1K}!<+Wb3GxE<fH%SyJfeyx4D^0Y?^qfNJk@Q+0Jr^9zSJ^WeP9b|Yz*BQ7%CQv8D15%P@|s!$3Y4xsLSfgM#%P)QOcH{FS>5LnGee96t)fS5@b_XFQ{!HC=@A%kdS2IGHS?Y}#_v%V$vRm0@k$|L`JJ~vV^mDWf$&i@N2Dd)O!AS=Mw73j%~X&Xj{a0bkD`l`D#FT(UM8T1+gNN;_PuZB63m3!l~o62^wy#$5yF1rQz7`VvjfX)Dn4Y4%HjlC<wZW<9e(DDeXHh#B=)kc8qt8}W{A_R`07y#aAWO?;VJ{c*-}y`(9t;6kvs8MXmrA1@!PaK=s|l%l>tvT`RE=Ln0ONqFk~#Z7WUC|1FQ|xS5ZBX%!vqxi`fL6GX1*@2NW1Fk{$eNr;$n3YcSz#MK?vo!=Qx~mKFetmH#OER##XJFNp+?v`EBqp!$hU4`5C>fG%#RH7`h`TK4+^K|e1f+nnTFetS#pj4~h;$VwG4suGXKF4u>SP=QUG@`6FzLtD0GV!bfs$W|{Smwct28nh(;!eGF~Ms;OZ2vm-X<6v!UxFRc;AB8^!Mb}796v<Yc^+^GT<Iz*^)FM7qCmARj({kG^mp@E0zh#kc1rjMk7jdYvXRmJvF7unrgSHjdnx5RRMpoF?>&y;1HLH`qmnx~(&Jvb2P(cxQ`gyfp7h=)f!N;XbqGxwMg<LQi3GA(0ww-xz?0ks-SN_;PN2jr$QgXQ8@-FNv2yaBW^qV2&ZxYd{)g<5?^6N>}4AYQD66yt^CO+dxdN9h;6vKsVV~m--hO9VlJUXQ%Mt3w2Y1Hz_CxDJc=V*bzQs*f)c^E|3?!^fdC~l`#r4*wF-m>HgW`cm$>gS~<R)|8AJxm>amwKN^28sp<wcNi5nwUpSoQHxa+uW%2J-TRbNi~!vEn{d@l_Kclt;e90aO>on+ulm4BtD2}lln_~t~I&$Wt~}~79R|yphy}gItIMMngj%3Locfb^ijWC2>}}kF+a2QO2N-1p!0#qNTl~Y8*L$U6*PJ#w%M2a?v03HQzM5<-^Mib%An)geWbYu2c+{P>>{p|sXInkw_UIlWbr-Fp=~C}6^JG`7<7ZgNy@9bb>{L_kn;^+S1ypRz|~?SsNOJngTY}ye=qngHr@txVnPDcAgIXQl9i;h`yXOnDal1C1xfTF)sA(UaWXF^EF!1K1V9%Jz&PrcGhj`sX{AZRI2`tDU-?v{QF1zvX?PvZM`U=*=LzPYTdgIjAjx0^lmK+r#jB6K`0<EY3rfXh8dXpV(t`EWO##R_Vmc3Jc=^lupu<7;FbO{#Leo7c1--Y_Otj4ul&*@#4+Ur^Wg%)0{t$$xV7&mPw1>ViSZ8&d1uNrol&9K5$JHRbFOS6Sp+rH?SB1v{3W`Y3GTDmlJ&$5Ykb{gI5`rT^bqnelh6Y!FY%G?LYfhIT+#dPTKoIpO4i|KX0A^)(E+CQH6cFhR0NhO~YP1h^?(BAgWvu+;M1|TPRpNt4WcSX<?@bgQ5(EeV0|fzW0Av7Z0Kd5k$1v)i$d240O|RH%MJ~(@g+kG}5I_ikmZQ|P>_$&D)vR|b$t1&zMK9l4S(%j-PvTx&jH>t3OUfWt)Yv6k>6OLT$yX;|4@94<`eTgQiurY<)}1`LVznk7#w%6^$scXrmPSgR2QJ2^tc}#trz~z9@4cd_qStR#>wIe;2eg8LjhQ4t?tP@|;h3fjH8b0^tLWbSX=blg6`#RXb?>L>W199I!W3ioUuqhy(C{>6e*LMtPgPSft*Y|cm)QSnTvBs$RK87e0hKv1#92jSqcJ4+*SMPbX&TdD78>j~sWth%cqfDqVl2gb6beE*ab-kWy)wz2<$f{C`q|iVz2{NZo2Xiw>D#us7e>fT#^ITN{c4a)4?m7VrF^ftq6EQFCxC()1N$~TZ`iwWnl;^?SkMq{x%35k#0&gvq>~9U;Z8e%?fVp{0|W&xv0zCEurz_CpaJ2aW^i9H^*ug5s(cUp7me1YFS#kq;Be(7U!;?2zF_Yu9uLMdC3`rK!{Jz_X>=b%a`M-t*5{Xa=Xi-_2FcSg<ZXK=0foZ6LyWefv}Zr-qGK>&Z$?EayN+l^_FuIk$g`3+5}m(f1qhrpE8-K%P?9Jp5ZZYt>;wGR$j2>=sNTb=71xM+hvgv<nd$-SwUKT)FoUQPXBg`VCIzMNSKVQ~AAY>lb~hbXCB}iVD%N3@>K-b11j!BYqvH`4qJHi&9z=mmBlr$q)f+dfP{(p}8Y_$YJCY*yVnjyfp>R9RN}LnW=F&}p=v{M!18h1@jp^4R$$?X4?kEDdN+t`C{>&l10TmEkS4V)RZTY^uC%GYZ15T7Rdi&BdhYU)zHN&2#>AO%x$z-T+K2)u?PZe)U1?;Vu@k|8Sdr}zrRbbj+N4yIj0cRX(CN`A|UPPQI4eCEKQWUXfyS+>lQOFAP^7yAcW>+g>Jp9v<QbYCOT;<y&4PwLI;<i@5SJq+}lm!5S^=nC-Glu2)by-ARfC*ygtIfhC)Mypoa3WTdjFlHyZaWXv?{d%Lg;=u^W83d84lv*&F0LG?q=D#!WY=pal4`Vyf>I^|$9A+?wDP}!;n7B50%Zp|Iv(Qrf}G!$Dw}u!zk|<7gM5?TtK5Hq?@SdFbschQ(PlLXZy-S@+?jW>^6qg)ka*QHJQ0shZg?U$rTE-<nDnD8{-k_-OIa-2_A~_WKxw&{apQ9h4Sq7fotgxkd@RbZew{x=gVv7k>_{Pj>M+YIVaV_SX1!2<_z5NCLZ--!7_e<V!OE}F!A5p3QGf{!VZXsdBPWuZ=k65|pss8dSXHlf-_zpGtcYY$ub@(r6n}G~vYQG(tM3oOhFJfLnWRWJ&9PC}Hc0l16!P8WG~};%@G5`4T;#rs_;{g9@Swgu4_(=fML)XeU&!6?NYPv#cUo`yBGq@KuJ?s?1Pm!5>a>eS>@;+q=sia}krFm{VZD_^$#{YffW=BN2Id+K#*JzeyjRH@X%aQsi!0wxH3bUShIG|iw;ZG)xIGaS=HJlC{Loxfq6K*(mX=pJ>SRcwKU}WD7I#Icx<;!rd>FhUsxn?4zv4{eqzTu<mr5D0MPACi0>rip%6p*SNSh}t?>!@uy^$I<Zy@Sxm;$DDqBEqH>sVhOhVKFCsQRja1>auSy!)wllPDZ9>cQU^#zNQq=rACk>c%6FjOX)y@Ftu7?_WAYAgU&6(710Br@2$5HOh*HmOeuuLOw_^s&xb~arIX9pQ5$y?jfcwi5A$Zv02#|*Hyd<0wN~Bi#Au~AgJF-p<o~tVS!92d!XSND0@R17pe!pT3+9&iKf6&7;w;6r8#T0CzojCHU{=Pi+N5rMh}ov?7q7X^3p%uY1)?9x0Gq^-J81rliR&khZg_61^MEHc^CB2tg}y|Y3dP7`jErjpQf>#oD{ya=|AdSL!QRTs#u{**la*1bSeU?CUTKK$U~rA_W*P|LLsD@f*@cwZSrVtdv0uZtY~hD&sT&PEORCGhQT`rFKi=)We(!WF=`I_QaN7Do`ZIm?Wrx$Qe8%<W7rP>(oM!Xlj6T##c4LO7sEk4oJ(*+HzU8{pzg4leC~H`SKs`KMxgsTjHlURO$ONh<c)|_Nt;e2VL5mmk=)_y$8V=gs8I{>7#b%YT1r1EwI$%?+q?y^;wQis^l}oIv!S2`BCd&{bmPULevUlDO6WUToH@QTI0Af)tJ*I>Y5+cIVhl70B(TzyJZG>*1GWd4fj*^7v2QrO=`D*kY(Xex5loB(f*D^9ZPjs`;9UdNnTm7Yxtds2CWL0UT2*A5JL^c<YQ8&qg(nzapJOP>)-}xs^NW^<Vt_*LZCyAggUk+Y*P~l&=Y{eMF})w1Z^qi^iaOOwk1FnU#LL(ZN+{cX^A=mvv{l*pS~Rp^ogZdeGzWcE)}P4u>Xuq|Ngl0ksZexP%YUxZs+=Z$I|HPX73#^aw~A6^vheze0cH|0f->cWGQUHWH&@jF68d=<!rcp@kvBMh;93&MCnbrrlv_WJmw7PRmPV$+4^NF=DfV}L#C)v6S(06;L+%aa%UccxaBc!~w-C>9ul}<RbnXR*_p?mC`Y&{7u>#SRVvsjNp2|XkD(X%2Sn>wzdywp`Wg%!GAE4agN4fQJP>%jaLb&5rh@>tkz`$Z?aJHHN&T_9W7~wN4e8v`U8I~TyBW1IaXf@I*z<6K{6XnbL1<w-7bkh-0A>|gW&Hy6PoZtm9V>AjRO;T56z7Hd;l$lX%%p_j3BF5p_FO-k1@_Ntrk0?#Fq#kb@X;j0`;Fq6<vqcocw3!y(q*G`*>Ai{A9c~&ZoZ4_hbb^<2P^``v79IZfgBui@L6!rSbGKZ`Yf-Ul*wJT4UNE=YMn^8=BnE_Sb;?$4C!qbak((k`wNDA0L&Uo=?0(&AR*Wh~MX<@McZqdk1SFQp;S2L7g$D&iushBHZLJAXiVh>fr!ddv-NMQqIn7#{M*sM$kY-o7dw+J@N&pp78<nB|?ZYD$M#;qM9V$?GgfOJ~U4j>Nk~hH5GmnFxa9|XEB%%NYk4R()hhl7gv>Z7B^x}Hv-={g)$>2nS__q!$4dmXk+MM(xiYb`}20z@gt<XT{8g0-uFmF6CudiQz2Kqh2lVRN;H=(I&L8RhObl}!tCO`tCzju-;zmvsqXY~B&DiHrv7b|*lJo6{}%epc=XU+*q8a0?Kfxc#jEFy7f!jxY$<oqU%scBtMS9zdbyGQRY!0Y4>)Kx9B&w@U0MTQDnt{g+s#E`;~s{8jB>{(id(=uj#!AdRC;6kGafngUMc1uB(5++5loY7CDJAE;^ea}C6dRR@|EcYo;I{P_HOI%Ad<`CD)A*h!NQ5gKOcjCGox0lh@9He<#-a>iT31=sRhSUXthrn9Mjp!-36T%%MrDQj7OmgB+iE58!OvwY~{Mf7(v8o)aK<=}^Dtj<*(ZaKm+ruozdRX!B#FMt)mC;leb;{z7`NVRTH+RrI!d(T(v<hUzb+V+kzTT6ni`E6PeJfib>%svyXv$xj*jx1O;(UoAYwAl=Iljk6@MLFDEJ>{Q4vyE*j!~+1v6-r0ZX@_khX^jGrDTwB{O~_@?T4PO*g-@lOL?A&h{NQ>i7<j9QsmK$eC*zP3C%|g|LTZUkc1&SfiaXP17s8e1qoQZYiAhQa6ov{>nW7$rW^t`yOZT<O}D9BW($eABfiubscY3okJQ!qD2>D^;jj7=#n~EC*7oTlF~7#MH{ZIU%d3Q3Qu=*-n%J(lFVZZI?nk@**okDxpaegDO>ONE)*>R8Q-JkOJyAS3Bq^NV<P=Llw$y&7zk*zmTT>4iG)U^$w5??ebski}U6gE0vw@>+C(9TY1`ZSHxIuW<d~o<L+|6@;IC}Nt*~SHfcy%4<4IPpEIbH}ma3sKYIlwN2{z|Ttq9<Oc+~gPj4uC;;`vaC}Cx$zQ%`g9a<;(%2{w|=Gx%+TOLI-(1K%Z?~q!+2==iBQR+{DdML|GK%cS=bC>(#bcoy)SJO<Hf{YO_G_utq{Z4Byd$GS$&vc#<^9e*6#yOyNfX+6^~X(5+%9@mFJX>K(JJu<4RGMQ0K3Y`W_I|H3Y%O6M>H4fEZh27sm!WvUfa%v@Dy$2_%QDOE{6^7)7in-g_}f$yThZX+}XV#-E0;GQni3A3|8U=I5gE!h}TDjjubg5@COJm~c%4fYRwG6M`;@#C2ulrzL3QZb4Tgm3=noE2jN{%;>qIct?oF}T#TKIAakvshfDmn#6zi74ga+YR+RYU~iW7gG<_V7F1&LJXAh9DnlR*7cXtH&pVSJF5M~2=Kjxea<3om+Zno;NeE`acW?Z*oL&l6Xkr$`-_hjmsFoE1x6&P`G^!2)a|#$2G%+HjrRs0jTMYV7_E#I6`gUHD-YqUfWkC|@!8$Iz&sho&~4Tsk`Itz)#g4h)LKJxK_}g>$^BDcNU0kzD<I-q?>q4w{?Sfz;zbFEKZjWK4E#^@`9lr5M}r*p)=A?DiWaqr?6G&Zi2)Ao-)9hlyp}nN;d%E{`gtQy&B4X~Pn!^1^$33VL$uCv$_wxWZ$c7PZVg6Y8TtrNMXhHTWeoFF8~s&R^!g+U>!J^QiP4*$SeswH`-<ErGEDh?h&x_$Pju;9cJgd3BK(J<c0;*3x~BLS8{v<Ipl$$irOdP?p3qkuJ=I4Ae-xyGmmhU;Zr=afC)o`@ZwCWhxo^vU`3ro|(wuO#IZ;#1D!%ow7{;|C<%b$^x<Gxy?(d3zhuHpV^aGmIc!mbUFna4c$o+Y-+wiJ<e-E_AoE%f@&)>$$^tXKtuY5`Ad-A81`M8jhH7>6S^225j7o2Erm2c>v;e^*^o#xo0X)P1?s>%aH2`RV#3_7%Ur<04_i~NnL4H{zL;<#c{?2Zb`x`j^^iRaxC^B+!2ko%OX2moKzkMx_G?jZC)Cg;c*>T-RF7Y_IGxd;~g%3v1^>)k?9S{dBQU@Tt@6!=6n%R$;32;a&nR4$a5#kHFm|CDpD^sxt+t>h^lZ{bqR1Z}_ya7=hTDAuLS@<sv5)Lu;2lp0hqxyNNf>?Jr{(8Y`C$0}~_=2r0_cJ3A2iD7G`Cmv~7Y&{)^AG76n6irW$yjLf(2_`KuFPTh4t=&GcgZ<aW&8*Z^2AWgk*9DrYe#Y`vXB<4}N1`xv!8Y0)U)H9GN(37tS<OXSQww#^N4lshNLnDFH4TybV(>x@0J47TM9IvW+9^}8Vclu`?pPg9+2`ae=yIliJ&E-aQIQ3kW7QBsp6nwoC^DU`;_hB1KtOeN{N-1VWJk?>&{hwx)b!#;ZjUSagGtkUR|V6NwMtL}fYr{rO-`^u-Yb1xPc!L9-8%BbWg-r-D?&8j`4lwpFqF(P*;MO?N{y~6zjsnB%}|4&|9h8w_?aCqyP)I176SKr-O{T;thMP5jLbtla#h1DkMvL&F{|0WWMWDea}NPQh2(_l(|m%FQij}Cn-MOr99xWh3lVi?6rCl4%H9&@nS{Bv4?#lE9B+Cj7dZg5+$1eXC@@Frc}Q`Lrvn;21vWqsONP_|0HVL)UB&CrZvqfh_XgTwU)ZZcfrwXfL=9lv@`{+T@jn-X?A=NpXOL2+lv0ZPa%Vpiqp7OuD&TNY15g7p1G<!3q4hbvwuvj3IBBwcBTJ;>(z^_qNYhcnY$B8XY`=rdIK5rfUb#p}+dyK}s2%x$i9}AtHPlf)|0HU*h(~N2Z4wlT-blr|gQDy}Xwv_BIsjBvF4<3YVXyD6wEI)^9P;%hKCP?XyGjIVoCS-5h|%oLoUNo*QbNMgdvURJ!F+g%*F?Wpg^#yb!fO4tg5S*IA6sl=sh^~E>UQh5c&y)EOe4n&k6rKIliE|&7q+Rk^TwFlY~4=Ckxx+K5_Xec&vzA8^$?-ZzxwR3o$W&<0yUW??i)o>tqWpMK-m$dJy#Az>IRdL0bY=Rf!acCp|{i4uAg7q_2;jlZ)tb^Nz!LLW+W*2W4`|}<GEt#P5ld()lqP9>N$0dh08)V0}>+8gbPl#%6oLvloxct=%HZq8$lr19!hzt6at79)**8Ue5wvwB<gY(L=?(@3wnL8)3qQ?#ZuO@C>l*tD%L~=rz4IgQZ%^?nu>^1krNdfWu!tFhFyjUvj(=Mk!JO=)EaKb>>tg9iHM^~l!`Vzw3bDx>S}C~6C>yM@zp$8_$(eC&3sLniw<Oa@bS?;iU&n7vJCSv6y=JDpx<ZxgX}RhDN5;%l*+wF`8tEYB&l7Li&K#mkAsK0Yh&sRTA9zu%*6BlIS&(ct;TGy*fyB9c|;8-D;!=37(|MQ7Lm<Cdx#IQJ*<CE<LAdq6O?+BnN3tK1E8=PNN(o;+<2M(OXyGMWqpAPJDa;qm$dJ_RdirN60)N8s{Z&?qrA!o+Hn8cuKV4<?U#CZxj39@v(3))dXRl#T_PE2bF^WQ!@@=jmq(R>cNv^5L$j{e|5)^NOB@y;WYIqOpay8;ZD{*0Zl<rU!G};=-8bgu>lDIeWxLVJP-{cV-Z6jD_PRTD-_?I^w|spTEe8nD>d|{>gX#`lRoxfD{EmYQz3F>9cjaH#SsX>w;>w(3eGT82B|A>DK?l(J>izrbct`%U4>`Z117S3g2ou#pi3w$7RyrfHGBPeQ1HvT0M2%wuRfy5VlWU`(N&m`H_w%xD6&V$gCX%ZeDxh8!7aC51K@&0PSymiba8jeuSX5lIh_qtiz#^MP#35IO$Rf<Fly*8)1_~$!nhgsr1U0M<1ctB<39$?ikpa6H8<+zG2plLT+<;U~4V*ODwmVVh&}~;bd0$DslKPdkTcs~e6@#bvRh2St*3so<Y9BQ%OK!Q^X`8>L*V*ZoZ+og7<tEpG5caq4h*2etHf&X+z28h7+iBTqEa+oZaNq66EYL4xQj#1?&Snui&tyzIbrvbp3}nAgj1+?gPlIpp&|tZAz8IMJd}3D1)i5X^5X{B`1qF=6h*(s>z_2GiL<mq4#HjIDPoK82As23IgDybY(UX}-jFuP?LqR2qfGW|G3lJvaKr7l*RIIg;2O<lvBezt9=y-gj@&VCt`7u3a^IoKOL{@b;8iksJ()?u1jG9N&ncZS%-u4yL_3mzMdj0-bmwu~q`@8MrUf%Z@yKI29KI!x!^`Piozip5}-#G;I%bNM)Ouu?8UAqBy=dS|hVxywjoV&nHE48uxP;1H6^LqAl=lau+8`Ebwe@{a7vzS7VJ)HKrSu+$OIPkuTffvo*q^|qzR<2DGpSC0NkbCc@`PKE&UR6c2JmIq%d)*qV!JH5X@7yYZS9@4l!N)XSYZ!0O@(k`$ePl8+mS-r|G0jk@PFmHTuC@oGOO-iCuR;dw`W?9-8UiXjO)=%l;Iq{dyyhT-{GMO^rm(REkvv(D|E#NjI`%wP*BCqJ3~b$*%&TJTulqy=i)3%swi$y(tJ63K35X+#IH0JT$$|$b)8k4)^1VSE@&yN(E3@U*bUIIV-?v^y@mI@(jmboCu9ZnSzp9>ooUp8yL96kl>2RG$$ZlYkgscz&lbL`lB4lMxs5SG39LgSQ=)Go8|GT4(xLjwtka0g|*~w|A585;oB_2d%N3FtHTX}4kw?``)xE6(DViQr;W`YCCjSWQE#0Vxfk;0LbO-@X&zTT$Os;2arB^>RigVE~j<du~pH$A{AY>0D!j1I7r*3IK`@-?@r@FxkBCLBG?c87q50QPSs-rVb`nR|g%FS(v03@m=lF|ZuJrqEs<8&x=w11+o-tySS{^bx~DYrV{P6i7kwOF_|Z8&B^j>v^PTTr}L7S#NW@1`gg@!iHS?aiF*VYOV$j4hEd-{xOQ(GJ`Bv!)E+kVLR63N1RZA2aPP6w%j#y;B4~SsJAT=SMn>J4*0-4hnBZLx$eGr*3r55>wj!9vxZH(_Zj)iUcq{~?132Kcyv9qK6+18l2yP_Ls(|EcG|b^*75JIKWol&wl86_KGZSDR9Uvi>7KfX*C#BDvt@u9R!5T|-K=h0vvu~zhQv_W7)9f#yWIbp!RJn+#hrKDGl>VJpQfi=dy`3Xb<ml4!mI1;?Jnum-P(_LC5dGE>G9+>XD8XoM0q7u?<NyC;m6IBlYajjOSo$HW$D4G{q&yXO^^SbR=&yb#g0khCaA&5(0U*eBuJ33HZUejMH2DgLBxY-Re>gOpF}jocz8e%WD!L?crxMv#zD-Fpb;!nWU<6$S=d+>q+uW;F|kNo7Ft7Ki5AO(ST2^hIuHpO5g-ptm>>|-Q+K}av~53Ye5f28B#Fig5+;ww!-0vn^!o61Sxe8au_B`TsxaX{WDzOE5IM*KLOmY%!b({;+R3}G>*L2b-et_%lH149Qpy!%>mReXc$tGk20_^MT?SPit5hCSeoagJH%Gz^wE5NB)qSkVn|(`M@(lVqJaY)^SW~c|s6>YhM#nX!+N#D|O}bz8zrOx`mO7tTl9&E>dGe^~C)4!&ZEruxS(@5p9eZ{vsXH$v*D#PWGa>GalU*Ifo5X2KP%Mvjy{I9=xy++P(<fnPpw&4)cb81dn6JLcS4|nO?cK_xlALc?eH-N@l2xrJI6-~h+3P*)F0FypIZZ*wx+%AY$^A4kl1miTk12a+22!b7xWBH-dh(~4*K=FRW6jsA^UyV}eu`~ZrKa$1U9ErzfE@Js?&>Ug(L&ZO@q16o4Vgi1%MHCHe&n}vZ*y;@?P@n-j*=}01lhY(eLg84Y|#7puGenLP9+IuL=BNi^(Fi(Z31o|F?cG_vbXsvjhi-W-=`64#Os>97-2b@!ULhRdwZ&7Tlb0Uw^Z9+R(I<dx73A13a`l=wmFqW{J?sLkrRk^nqI&HiSex;#~LRSoY=iRBT9~4^(^^ow2tYDxW3nq-*>Anm4%vsL;zWt$-FCgu3|}ygm{^-SeOJ<;OQ)0Rq$L~E))@<fIxgJ5sL;)0OAlUhm38tBY`u^#O10O3>ZNbXo3hD4i5PiN`gg!MN4*a`8Rf+N8_;|Fd_p729fbRE><RHCajG}^Z?T6a)}c%M&OANLFIWMn3&kmh>#r+xt@#}Gd@WLfB*{?WJh#Oz%bE@U@Xr=HztU$F)n6(G1BG4M`T^Zs1^;_a$pvb^=QjIjiRa`MaY>wMC0;^88c?aj<q1qf>;p>2qa!66IR1hWke&Z2OP)+lu87d0RRLM69J3_EGa=A`Aon82vPw9i7|q;GUB_Di7{8Ck`-Wp103*(3ML>0EFkkpz(52W4+l^nF3`ZJSe;l|5J;H|CbKFru1rJ#4OS;MJQHyuDL@vhXml=CV*?Nk8ceNmd~l!u4Fo{q!J#6+f@QodP2Tie`5{$R5~?NmTH4kdY3_bYm3wd_j#;{<*~`|^?(VO)drtVUef5%SZR_lQ-!lIzW2yUDNBR<fXQozK*Q(AauG-tXk9``gKi1t{Q4Kl-g<SVnzxIS`jorT+H;t6?<cojbR=ZG72zxw$f;%(*k0t;Bf(fj<@9}ntankl4C9`&K?VqDyfPM^lKr*2u8$#wPo&18!P~%+F``=auvBx{>f0pnuf4<Or(dBj3)U&7?BEq21=0hE&I?K(*MFW)(OsQ0ehW0O+RE~15Dyfoqo9?otc(-oy)wZeAljhJ_y{Q2Gh1}|@-mbBOo=?AT;#xz?y;h}?=aQaxnLEb1k@I~FhZ3Wu9x97jHhoizT~+PT`){QRRuje4Pbhv~IT{|dh-jncAc7of5zt0a1g)wAs5yu{oN8)9Q6sWNq&kSYAP%RauGMX$p`7bXEm03q<(Y02DXC>|zyAJb?+aU7UnR%uo_qc8n!mc%NY^FuNR=EYx${+vkhMlS>xH6(DhJw7BpQc9q9%&_eY0Y#Ugq4l{YdWWdki|~eAVgyyW7?gbkBa7HIJXO@230y>)~3lj=g{83__NmBEzwLAl=rUrO}46Px6w<bK17GJNixD=(}~@y<_~Snx=DWn|ssS-G%J^a^3Zq_nkec5FpTKC9RYB@yd;<J7YI_%pg^DxqM%#5UgYtJi4L*f+PXsPyiSbkc}krh(Mm`X%uoEYL0W%1N6;zd6cHUjF8<ngz$LQ>w^J#swaF*4;IStUY~{WW-m?bpP;<zadjf){hfSF8p^n9PJ}Bq3DYlXwDn}&KT4aU|Ioopo`fR1)m1Kl+>2DvaZ8;Rk@R2So`jFl1OUCHj|`L04PAg2yFme#6UNWW`I8%DEIZ4O;z=Xf${W$W;69Aw@_~MZ$K_N?m&phkbE}ALZ9G8UgV$o&js$+)SDMJz=GWI`=MC_aLqf!P*E&%YaajB`LxwMPrsJsoFx;><%^E}4wZu0~N0<=H?c#*-VS>Sg2y?4c1GiK6Imtn2zJyEk?0(z?)*wB|GcF$ux{ZEfi^Sr5sT9g)q-jNs;0Z~Zo+y`bNBiy?pcZOqEr~ULCou<CE=vNHSTp&u#oIx-0TGbg>+;Z+j|isGPsV<7f7la>M4W4RNeLDx@fGME1lfkI4-W&TI^czMh;0`0rI(D@)1|?`!944g$tm<gx)2wBHlL6%*PqHt3GH8_1}2O&NCYhVnbqERWga+2pTis`HRx&<aKiWk@th<a5D8xvwR|AI!neN`1FY`tA#-F4TrrtY?@>m<Ou;35Qifm*0*f%a>4jl8-L8Y|L0unvmY`Q9C*HllEi_A!3qCoY)h26!ZAe-C1G?7f$#pw^oK~KnZq8fhx;vdZFWs|a=(n3@U?HY5bz-pXg7DX)xmW$14$=(ePM&iG961<)`eH;HOAoYb2-(0UiEF^hDpnK56l}4TN<c17uws4?T)kFRqW$aA?CcCElc{*BB>WaMn!?Mx2&w-`QlSYt3|uv0IX!1ISlI^b`X043(fEZUAA@s)F=)wO5f8k~tUU800l#0&W>@wedHbQ{tj3wpIGqxKB#rOmsVRg2@NZ9o7MDEN9||S~p)khdDBFV*niVjq2qrA!@|3o`|IBhetC-Vh93{~P{+ht>_bj&_RiT5qZG3g=o?upgS7MC-fJm=?s*kaJ?1qwQAhp>4<ZsU#Ado1{cFf))Gi7)M1nDU_tc-u*{k%8)K-?aQ;~t-FpFxuK9YgvfvE7k#itG)W(S>nf<~i(GB#CEIY42dW)#yb=C0$pBO#k?h$)S)O#?Pt$*aRhFwc!h4R4FBAN{`${1-`0fJ1q>yGKra|-qta-P|hmPyYLlB+}y-MDKwKZ%AJW~rC|O(M^+FDsA)lTn7b}2>A9XFcAMXg;7a~rGok7CTTo1AW}`DDo*t#=OzdFbnc7#DRBRUBzKH0Hb7T$w|3&n1J>!czw&nxjpW!p`)^#8p2bZJg1>4=-Ddm`Y01tx-zqQtax*)v&4W2yfvW=&697~MW#aw0QugMc0#eV%b+tEl5XxDqj0MERe7OT*Z-xc(r#$5Ct{B`SIe3&dK`d~o%$k%kpgiYa%;smV%$blVWf0I;CtZCIfo+!=TBfowUAcsIAF!FaKR|dOj+hMPI3#wE2xjvD#Ce|u~g1L<~yw}G0{Sy-F?ggpMq#NXsv#DLQ%=xdu(!AhGUbb1-f3CTgD(jIijYJYL&Z_gugc@?VVd%m+v1lrW8yD#;p2=nX4QjDLV+Pw_yw`kUUIhgWoZ~XtA-atf0X6+^kZsI`Z-N!mbP#oh(<`fc%9R|^t3i~^H0+@a?~56hr|FxsX;cW`TH2+X%BB^zRlE(3b5|KJJn%Yv;rxMnn4PHrXwN5Y%vpu{^k`M{YFz(N&HXdo>>(s5W{K=+Fo<CT&4kybaIJdh-e*ReBawzKV+nmkEzYo#ZGw|dLVvXbN>5cs^6)EXYmORHlq?uj88~M;;p}@t)}tT1+&$FpcENk?ei9Z`w~H=KUjrYAddS=^nBn7&Wda#XSb@a4wcQ-p9|2d{a-1E@5An7Ryy_9$x{9yWLT<B-fs*YH?CZ4}bE%Ho$FCO1hjBYEUo*2+HZ>vzTfV;oUh^=#rv@)rGRAWT5<*2!lj@uE)Obbz)be|4Phn}}V*XwSrN+tZ9x7ZPjc&2%AtacuTtHD%a!yMaHeG=Ru6N*hhMgv$<qLnZe;e9sm<?e6wmY~q+wr0zF^SRz5UYEhs<wBlT;eT|xKLBb)};>CdKHj{e*ozp4~~Ka%Yo#ZHA&nL(OTvG@AC-Qhr9z~sRz~JY9>lS+E6@+GQ>=CtgO*swQF5j{E}~nKe<Y-!XL+S;Aete6PpP>e~i{=?q-<M7*i)?En)fbq|Dv=L%3HNHl0-*skjfdCvr<<YnX3SWjT7=N3-Sw+Xu_`O|a4mOIJ?$h$71ONb^+HS#M;%X)6~Y#hdzK#dQoRZi(@(M%7???eY+!DrIujM#g9CW7<VkdI_B6o>6@)hj;#@YL?|Ih3N$RSr({j;GSqMR2Gj&5R=-DLKL1+BC0xwuqQda$C_Z7JIY?V7j<X2r7*P6oF$KV$l4_$;JLyWD7}!?UZuKb+Tu!o)BB|M6N(u9dXrUQPt>ludL~^6R`<2(<>s&W=4cty8zG&-J%nH!*BAc{v|UBe*ZfuiEi5$b;mr)2-fiQ)lqtrdY87JCb!h?C;sEzoU<%d%BGkgYqKoSRHXspyxnYd4m*0gwkQ;5=Y=8p{x2p<!xVW6UMHVyjjhT}2@-<BO39zkCw5DUr=3*E9Tov2t4aysE)DCb=l!z4|WLA}DC2jvV5BQHl9am|dvF@%Pbb!KT_cS|kj#UE1xm?Z|23#sapXdbIF2~|#NjU=*6nnk<?ZQ!nQLKZ~ciQiotj|B6{xhu4_Z%jk8E%T1faAtGV#|ci{;zVzPj5{!R^(h?<WboZ;6O!gxX<Yr8V1?IwGp=#)yy+lcJ>6MXHkeIo|K#&kCgiG>r|Y;d?wuI^qzUrXm6^Y--2UYC)7Lzd*Nz^j99qCk_nNq?@Xw?e=l7+7ThySyuz{R2O#VdIig|t#DqH5BZk!BpH4(aX3ZLW&00*g=HA-hOAXr*D}21jGdvOb*qT{FcMYQD5AvVI-!;TctDBxs<e}U?T1);Ah5T<8;rof#tF<8<=?bzf&I_~nckME;VeLy4I9OoP&Ny+}11jU1(TaxPs_B-Pj5r)TTcg9<*-_2!-|%)$UOZ^-<XVp=Rfx<KuzGO)O$q<AOEwo0Ma^m>ewQ66HY`uYk?+Dq-y~}XFNG?Cm=+dchJ%gH%$8caZfC4(-O+8~i}@KbIyynKybp|Th*`I9A8F%I?T05AP*|6*qw=QdjMfZ;+@Dvlp(DmMdfY4Ziwu!S-WohKHsU|-B-cvID|_Wy+GdwpgT+mR@>T4OreL6x?k3QL`=vKBb;SdIDw_~GT@4|~v1Ssue#{P5gCB4Xa!&VF1l!6(pDz%i{D2)H$qI&WpJt>~k(XNq(M4gFvFcCNB0Q9(X?XdSo(Psqfr@poj7CH_RH8qfggKfO8(1YE4?b5)pbzl;qpP-f3tj|ykieMzMLU#y^k)BI{!?gw7XDBCA@6OY|Gu4%J9UOZeYP^fk}OT<<-7S+Xgz@~cl5)vo6A`HkuRawdyP6#=Pm9A0$@Fa)mzArFFn22srzbw9TZxAmbN6$&b1SlH?-#Mo8B6-xVnqaP(DCML^;mg3cka=nAyUaRu3Cr(p`7fxp>~7F>wuOygCTJW)e~`4TC7FB#gQZ=$7L-V+oleos{`gbxl3xavYSh1O8O_)l3YHDd;c-yu~27pnt=UV+s4SPAiB39d7*ePqgf%VkJBJd~TFqyItXYzAI*QE)^QhlKxcF7G=a=x3}=+uWs>%FdUQk2yaRVnlEM?={;N3)R+p;g4D3EaDGR9M&r~}ytf2bR-@4+^4>`hS_CCp_`w4@*uP%$X>g;4Y1{K59&yUMepxbUt=p<a2OQyYuCdqh!^C5o(X^H?w9ysbS8D9-`0SGQ_SZ(jC05E+W?RpLT0uIF83-u#=>vTyhz~$zFM1RU!YeQ+pLoSlaoO1v*ee_5t_C%pZXpTC9)F>Q3G$nT&tY0isW+3?Xm@=aRl;^l$b;vlTAbL!!Jz<45?-<gJ?jhuny-6?xc}YO!CGXb49gYG!Z17;y9iVN@292`9KxzXmH2el>`HT`Y$>-bx2$Gl;y&$x{2)6ecD4<Cl4BtP@0!vsrkQt~D#sVMpFb$;U4?Un3F+Fsyd~ys+yW{G;gomN=#dp22<f992^2o|zG64rTVQLlwo&&oXs`zS@ahVmI6h%DsmtgwJP;*gfhVX$>Cnz~Msbubw05cC+JVrFqF+x#GV6|?(SiGOvg|rWk+E>{#5DmvQab&Gf;Wic7E!Ga`ni!_>56S>Bg6;UXG5I`1zYjhWf_m{@|+1fCl}=Tf8Wqvu?cc{h#zcY++4#unh`ePO9^zR?I*l#j-6&dN552a$JAEu9nya~#JeW*PM@MvUBwN6`i)-s%0E4C{6F?Njw<gpw46gzKX_9I-^47g@fx?pVCvZ^T>r<+9xz8QBW>l_GB87jVe7JIoFA||rI@EKiEcA|6$_VMvvs~8dDAA{7Xcv{K{EI9LRGh?@VpiAx?W`74a2$1Q<Kls?hHH*sW7GthkORDz#DnQFyztY4MKB>?1HTphO4ZM6Yd2_LI8hJ@WcHbifBAFOP-6M&&QHynZKc`p#mg)_3amO+h%p=Q-@N6=xB$+AfSQC4o-rjNdt92YG$cdxEGlwQ7=ljDdCgBDpVk}FwyCY{gB`YAM%joUSSKeF>0D_QRw@gnw`|Baw{3v65?#T*U9PP(pG2O{;C1ND9wLa%`_|DB4;zNZ)NAYQEJ9S40gKskZ&Wqb3uo%gsXd&_<%7_SD8ve4ae5*lva=h)<)iShpcO`#k}(6VhIUUx5>o<R#82B*s;6)1V92u5P8Ha(9If1XNo(@tmR<9E=ukheM8$8PLIzQbfp!Tn4nAJ@gi06QxOPR{9dv+WtGzQOw~VFfl*5>eQa#FT;FHOu?c#AyBK0NKrm2<fc~%x5jaDGc#`kvF1uPC@0(Ne6>4D-wR4;<j@lq&o6BWvcnk%d*w;S5aNi^cM!S;Ih$ka}JknaNk-`4}!Eg+5d>f=TSQLvx?_a-rHPF7xX&s3l2=L1>p=%2go7Yyfis{_brIyVH%8nTcR{!J?^i4+N@6C_%erx4%!NH^k&KIXQdZn{snxI{qT(#+ucK!qv??H=eEvph+-v^NsO)2RZRyQNX|Ll8kf5!xfJs{4=V{sV?MZVkvDSP9lK%PSo=pp0)MY9B^#FJ+7m~y^JK5(WNaTqyIJV<eBG7D1}(P!gS#GnqYnH<;MP9~=vA9&_l@L@|}&cr22%egoc9>op`-Ghb0t9#FH`(%HeeLa!VX%KGk(cdT&T${10#^rrvSFN~gPz+4o%m`iTs*beviA03=^lOu#4c!vN|9dU{9pq2d6g#2Hg62P@yT3MxUpBb4rHiMXn`WY|a|pbj*Elxg{*ahO#=@Mp;IC|@!PNzRRxWDc5Q9#Q4!O_kxNdz}6RuVC=03Mlu9gq|xiI(ByM>X+!%w>>fLUiW&T-ejb|6I6H2+*N$VMPq?|E0=pUtvTh@VQVhCc^8w9<z@NH;nPx=u%0>{f)k?0#!glZ9aWGw^A}od0o-Ly}Xo+aoTKTEt+%zP}{8tn|`WgpD7NdeKxR77PWtoaWrWw-ez4$FZE9(&0>E_ix1|QP@c6jX)nm+#5c**zu+}>dGR*<!6Yfz{C}oGTaY;zO+zA<scU&GpYD`*GmrFm>pUQ{F)iSY5zwsm*42y{Uki^%x1ZITx&Ro4Tiq!Et2qqMYM(c!O!ACv_i!SJ**=*Qwkg_<L}qGZGjoY0677ZETESifdS=NN6-x?0{*zIywRig89xDyGNK&N7+VPipU1AHVGYcTW4B7J537Y>iknIa!_Ibg(_sOX54g#{l{BYco$hxfKsst#fZBi*Y6#NKdKE)wG#HCO)1@Y$zIObUQ*Vl+OpCPM;BN<S=HIlsRb4NE13MiDvoEe6Xmib}ivo2~Z=k|1bDH3aw=8y=#mT}!MRZP5w$okpNxdXbi8pO9LpM&m5;}!30x9;hje9Yf@2(6W)~V!4S3)pQ6cPnlN3A9gvm7KdOj~+8L=I%2pf5ft9Z*`N009*C{&prZLxFURdq;Xh_9Zs@7t<~tjU5_k;tnUjDbOV$6vId3t6}9eXobd#X5m48sdg;FL@w9v4+!FO_q?O9)>e)j6zfBnL=<ak?`k4cl2}(aag)%0b4O@a(OeTVshjccO6q^uTK9<<_w7hevq+<z;<<I74-bYQ#Gn?$-~}ZC*J3WOdBMbh=qB-H%2X;A$a=zB1qBN%ZdbpB4OlSx0<h}6ZTy-*ZWvdz{;#0uGdT%K<J+DAV{MTKBoo>6*I5IpdO>oh?U7hom<e;+2s1p;MV-8v>Ji95&8e|WFachdV?t6*ducyXB1K<rVucTbO|RzAT!$co0K;jB8ScHgmhK4H=~GEVkP{YTRFu0}$lxJA=8yq87Q1QjuO<p??X@-8s1(WsUP$Nby7qBQa!Iyz@kug3BLv{YY!#W-83tPnYqzBtV*A=Q;-!?{k;fTs5IqQ1&2NPSs4MW0{vo_&>~^IMsPAWrhm!*5MZKA<a#<vcE-MlEneW;+ir4e<ju}x0Aoaef<z}M$BcM>o6jikjH*Ldg<CL&5+uF;L-gaYPB#E2E4P0bSEqtE*T>NN9X2~N;M8z3|+-$dMg;`Bk3pm?+^KGJWd`Z2{_M{}gBdGwaHrtWQ=tVPUTP)2mvX4i)S&ch=YCj9<CVn)uXWU;E(;BNUvFt#>4Q%1?&ukton2>}hG{fWjC>1=M7k8wb46{F8j>zqS6GYSG@X9ke=Hm6|V0^NcT+9AR`%QUoHSt9Z!MLZ#8EpLPaYVRKd5oh*T{L^jDU}-;mF<}0RZiIbnMX;@XBz?;3TZuc(BQbnxL8LEhVwEYPago<i6rt4BwmD#k-4l^DsX7WtQ#@~fdhE4S7^r19H$S<HaFQm2}#uyb~l$MRC?DVmkFd{@*~T1fe1<wji<sVP2)VJv<Yhg4|DzxkEjW0;+vSw-DFZU)rglzUV4M14~CuyE6s&jqi4K<Z#I5`DA3za;GvAEx_+~SA^g2sEAcpiir&*0N5OnPlj+lT#XCz;{MHK|fjrilt?hs>+rqqkkXy8~mMbM5b|cO}3-HJ^Fq$=CxT21Q(K-K1s86Dc<J#7GVq{Hg*?$S_ur!=crujnB`@_=^R1oC7d$3wIC~L=!bW<BUlQ&_amrKM>YhoU4#LYK87%z5asl5GylqpNr>764SBvbD(3IccolaD4=xazQ~IM&ZO7v^nbZk%#KZ>&LpK;XL55&|`tQc!}042rlm6-Jg=3*pn~__M2!uW(tgOY_rtnPD84Oc#0OA36K4FLWFV^@@ScA}afV@stZ{c2%D=ZtJDo7O}^MJiuk1NLf+equ02n>rhI5y5^cvRc>v;pX9LV=`yWE&)VoUoGHL&PS}FK(Uk5cRRGdh=L>mxJ=02CT324JuhA5%B6GeK@?VNORA6J9D=U1YBxFVT=T=881fnxh*xt;FVhI87%3@i-Akt34&@8PvmX+Me+K3NKT}^>490V<w+BQxa-5;@^i;d3pW4GRnh|k;;nBt7V{CKY0Fr6c{!W%{gQ-{qs3Zi(6esq~@t*4eT4XwuKTDO!Z8GT<1ZpPr(!$!mBjQR`$QyHH(KrpU>sJ|z`DU<UumH|XdAlQEoHLscLiDim*WF9@`u*gNXi(lj2@hWGCxSzs6iwdK2xq`W;0zltMzY$ero8ZnS=wG1<=tqa9qBH&a5d_?_t4dZQ#cosBCY9}uGUrW3?yKa2+C9Cu_<wDVzCdl^HNMAj-s#%R0O2U@h2q+Ua)ch!X}AAke7NomWBV^V=`r9-kXRu$4yXnM>!zYtxYRtIiU#RhK_ql_+p78*M1^gr(sl!ayU1xNZ+<SY;IX{KAw=Qtwc|7T%-o5Sn6-tQ$sP)DGL=4^a0)rh6dYEF1=MVvRGEdCBMd*0==$-0M1HZs1>nS5qaf&TQ$YPfh`uJ!77sdUslGw6meG*M+{+YNDo_gpl5@$22l!}Y`vZJs0>o^TGkclWI|Izjde#37#cZQ=Qo;4q**2Nlt)ev~R--_FRrX-JbGrz*Oldn#-^3ISMtJ6sUgSMGD40AXrx-cQ?9)2Kw;y1tZFL4HY-ho~=>-HWOE-(WMUPXDUM{=6V(foGAs=Gjud#&A@)+3;0D)l!d(s`T<i?gWg@60xx!P{<)0t}xgZ5mgh>v1q{>F@mAzbMLl>YoQ-EIk1P4J5BO5O&(6Uv{)O);f0{<GZopG^?m*_XHeVbqBIEfC<xLD!By7wYZOJA)7aeYkn4V7<!UEICu#6M_Ze{GnJ`<8_kJ#M^n(9HYzGZta~KIQ}m_E7YGuulw^p&T{sciWp;f2@K`7ez$n5kjmK|hY9kPOGY{T7!-PM4yuJol(=RUNk?HECc_+!z?TMJ>H#q33hZ&<DZm-9JsLy#5AmN~UXlo5=USVqAhv91>;sfLvJy;!H9f$KzGT2HkiiVtr?o@mzfHcNE%6;FCjM#_p+g(oM#f@A0}By~EP)2lngZ8^x&#uND#<ce9>vjO-$SJ4aEVuF4ALpYjajBCRP<XVZ&*YwLt4@d1MwHFiU+e1Qie!0hnXRKZkegjZ2VYeSddH5%#0sqBdUT3gn_-wGNvXE`Pyj%_3C<`B@XxD%mUP;bT>>5Px_Q8!XiM=gxmL2RMvCCI2PUE2k!P9?$<JP0<}Q*35EKC+)2!jJ8r)711plcgZhZd#aiRd=g^%`df4&g4jER>5;g@i78mC(Ulro}aPAlU0c%0CYaRSL9v3)qKI#eT=e*k@ffZ?r;zvPA4!x{C<OIf+$59FXL9e@Tnc$Ia3-bslf9`|ekMx@$HIHygjQXIonyvk`-+noiVW@s1lHZ%P_jp-49iTrvH)n*Y6GFU&ypR%=fA8xNJpBok%PjYTexZ3#k>6a{M~CeT|HIiZS=czk_u<S13OFS}SCeZmCzUHn1y#HDvb7Yy5=K41_}bgizEF;_6KzD~X1}=HV6*PzKSptNr=L=j%ZtdjJPEc|GV9yCGm}dBX(Sxt2)8mqBSJ`15J*?jG5*Dg?QayZm~!Z2oqK}~lbCt56#O^zD<e6o1M@<!(18TBrDmR0m^rMYi&uZ`gWr)ugn&~kvg?zRBsrbZxnm=zl^Wo_%dUss_tMl`MFT5z1OoY7*>U!`Nm$%?y&>1k`*Ah!5{JxqY`V=W=5)2IZ>zlcGxk-Q9UD>*S%DW=LFYf}ONcT029O7qd%Q+SeN9y_q~|ju7w9zU9$C}Nu1}`c_{9x?biZVLL_?;)bfC((#tVHU^{BYOt<i3!_7wY35OKQEPG{4G8J-!0cNn<Afm^A&OuII?DrUnOI*Daapp|jEqCm#lBWs-lQ(3HaNXlUm%$5TSfMJs>OzJJ<%b*Ntru*LvD|+b`$aru%!2B4wOagx2eo%xTdw9$)GKAYg(*;a4WPhs!{#J#V=_5MUWcrx)J_3|WdU4D?eYrC;m=WRu?#SGX;z)vEW~(@bpMTnLRnreMvp30~k7)0e)>W~~7!39UVYDix&GgAK`+w(Oho^k@^!$r<Ibyd+(72sz^|SbN)|@+@!zJ?u#=8{8yyhx3x479dNcV}hc+>HcK`}4F2w;YbT-&pkdadl?cj<o9K8KZMRckzTyQ;GrnJPsjYid32!*f+&9B9O3S>~35hG+av<xZeAby2CK77v+lT&h6FnYgjLN6XW`4=WJMg8v&6g{|d6Z@+gp%W4!EPH+@G)rzqdK*j}Kh)<*HQNwpr9-aM*h&LtcPe-8XVWy#_-J9dA@vZI}DsH%zz%ct+Jg3qOOv4FnPrH$}(P1u!o-i*FK=Vt$`&SU4Avmp(9DI(A7reZr2uEtm(p(LFxVbPla(uQk^Sl^R#q}0|M&M%v)11Xm*wonv{0~Qn%e3!gwZWkPi6js-mwu3E@D%o|Gl|uN5mcN%Z<3+?^WBJFL1{Q8EHJ?4lW3bZq_@Ijh$g4=Rgv&3-Ps+9Ouu73nB0*cjqjH9z|od0MT&s$8X%Ln<qtbYA&4R)a8yGGuipqlBOmeoFb;ve@Sg(3Pc1~bRg7wID+;>#4M&BJBR!|5FZ^W|k{7tnxN`aw6oqUd#Yqj9t3h8>K80JwOUUjbk2=I(nAfkhJP<a|HTJPce9zvowL#q}RApS*^~!l~14r;8>V9P$U8=W*c$oD^l)o5MfLq+Z&x14}BQjo)sxu{RGH&et8!Fn(4_9J|xWjCFnddKsz{$4rcBseAJP)3%9p)-b9aN_YTVj^)(^3$`J+a-Kk1crQb9MXUro?H>IDiOd?-!NjDESp_HF)NCqFiiu?^gr+sI-mpp?{?Borm08fd=0OQF~EQeHDF#U2iJcRfSu0Bd~FEAl+G^RCfo?5`|=Nk^#Ow;xQxV5}PCNL7VqcIdcX6&>fPj2m+34d)OXy%vLa`#l`IFb~u}5H3Z*mDjrPRit8Lh>97}b{+KQ`dxq?YY`<J!5@Q@2q};xtu3{ufHRIf3e?7OGB`VMF^_huFB>I2ZDF?!CRseW~?5W>v%dmYxjr5kPftW8o2G=zL{K4Ur1$FEbFK;5+3lL}Yi}uEiILB!?9+{A)w%oR0%Q|GJjsb+}#!*gh0<pEL-c^=K*AacHekJIpNP=dLr6!EnFdz+JvQTCeu`vDCNS4;DY-du>l>9y`bMwd>iEcR&r2Kewg4+KfZFFYW(Xx*vyX3fnve-{PLBy;e%I8j?xs~@vXS-A6SI-HPKXvdpJ}xax@^oI#^tQ7}h_0%b&=po=9;rbn#1!AkNg<%U#YZvK!1qjlweU}9!APc<;w)ll#w^JV{~6~os1!aLANDAc^sPb27C!B%N-kxNp|T%JKDWCyoo^Gjx4MX7*D90+r2R&o;un<9mQ;R+;sOHevoupJh=n5G)OgRXXZa(&8X7#-uHL6qJ8}INgZ7zIvCk#duD)!hTo*tV^UVVvnbTaa?OJd$y3^=3S(rQBQr||CKnc9FX9;FRm(<0`5FM*8K5vFg3)!ppkX+mc(!pjOQfAYJ<UNO^<G8IuV(1CpQ6t&h-*y^b4%dfB2@!zEsVy+v)R;lS*4vPKC<?CCE^@ULt5(-bfd^92b251#X%{lElvSAYnjWQrDiC())oBrQJf2!6BrQ67y{N}eTSGi(RbRdiMFOQ@(`56&qt*1?yNEGtMGq2DTZ<MbmJy(8CP48i&r=a$Iw86hfT)>HaTQ5fzeqNR^1UPD^~*@Q!y|TOlrUs@i!Wf>IFpXCQ$?d^lMYVH&C2aJjzL3)i)u~mwD#wI7C^041Gqs8{X8X?+EB+tL2OP1mlk9aI%w>T4F%RJqoOz-;a<J19+Mvkb(Pn50+W&%e$Fg0O&1^7N8*M~i30;M!T=iXqtyfuSxL)iiI11UaWKjUH3|}>f=bvzcc=P)QUTdKX<i-$5_Gail6L|VaYtjvh9>hR(jYJ*HI#`|O~f!@Q|g13qHp$tL15c_7h~z!t@TzW4mhOy`-WK3cCx{c+>hlF&H|bV<J{mSRbb_@@$h*0@M*@!hlg;iGiitm!8N8c0ab$JUAE!B(C@`~49^qGf?izcp+SE|pO=pYUS~IZuV#`k92eS!CP9Yxvv@5X746(fRoK}840w0>u-F?CL_Bd0?OIHW1}z7%wN?|3iu*=+SOWQyM=!HAtegEb82o+N4d@B@>=oJ<v{0Fs1Ip&Aa*_pzC*H@yQXN_Ba5Q>Kjf<!Bof&jwC{f^Ih%SlRk#(3GiphgsCv7;m#H|?&;umu!{X;KP?j@9nUd%_#^!hboFY0Hp6Pew0CB(Ez!tqfF0EEq$@u~!<#b5I{nn{Z+z-<(we^6sK+%eYj(X6gAQf4`nnSM-pzWR3N!}Ef)avD`qyX-qo%foowc;V~AbuXAV#EV(em)Hg$43~n-pfH8y!RBM7i$)D2hf0Mpv<Fajm$)^d)-O3P+FpPbz<F9%OB{ikbNc6T$QyE(tq(2e?jppW<6G}t%Qc`o1t=RH%5FOtbTLH|D33vxq<}|st<pmXV@FT5Ll8qGE$F7CDFik6+Es_=Udbo?O@{&)N=>_;mt_+{wnm0AsPEb_6IXRO5NAhm39?m9jIogqB_+w}?gZEHctjF82-yL!O5L%8XJr+vYCq1Il`tIsE4#&XYJOCTuHZH)Z}_nfvd_<MK*g^q-zNZ<)~-LrxinX$F8563nA>N!z=pn6x#Xz{jptdlaItRgr-=G(8L<+C+*NZXxQq;9tQp<-4-Ig1%FCQ%oJvYUx3Steq+UL-92-(s6F?Q*;mFHtG|0G#eRq~$1|Vm6c$p{Ori{WlTC1{bXTc{_?*VG5;L%ndx)#j};VN*s@n}PP#nwoaP<_I2Zt5S<DSDsKf(}i$zXO2bEIt!qoycw_l3Fz^nZg(3%xSUo7~c_<my{Yz9(l*R%%Fi<hZi%Nen30R6O?F~a^g^<erBKjj-W|MGYN1;U`x2S{PCUa)tf59Z2`?=DQc18S3&3|uu)fRFl%11O$~ozv<WbF5Qns_1faR~-<kfcFw|rj#(TRSr9#Pj`I&2rqS|T}PXV8k){$ao>VD&|)#227nh8)4hs_x8zX;3PhhY%43d!|q2Y4<<1N6@0(2T>~osz#L1j8%I$Z#Ibxa;&yJ%xxB4H1T154V4z5LWr;p`fwH)A|HoDngB;AoAyTL9gAbhZ;A19X>x|ZXNXiwiKre2MABzv&0D-I5R3@Xu2;4uJ#V(XoDsaHdvrxR|Qv~Ft*>syo2Hi1@Ku%VY0-SjuTy7$2RcJPAICDnwnUEUR&tbH;+~hpg1Ao?8rn?9L@s^6+!sEuqYlCs4R!*usgE{Gb;^KQI*(PUBmYF5L|3moh>Px*0_Y#YbiAW#u~Kc1ukT~dJt_J-i(**!nFY)^9JdjaaS*8ASUrjmfYM}IU=&&vGEc{=;E>QjO{U<fjX0vOR)zqvF3ygnlLf;@DgDfTh_l=T*+;V-%i`FsH*nS1=tg|tLgzzd0!?-_VUV6h{A-4VzRCx-DR|F$5mNm#`vvzq4{ai$wztu3q05}gFSHLp}<Ge7{h!1ROP-<3Y-LosX}kU9B}P@HLaZm8+E;)s!DB0m_rtWTbl2zux1jt)p9EwYD~l~rMn6G)k>R-kgH1AX~~be08WE!7%xydf+pq?d6}yXA)k9Vxkf?7tOkl=$oB$A!%uJk65a3$a%G2fb_&!&@j0L$Ix*x-5f^!=FmVM%t_gL@c^Mv{`T^$vU9fM_A8);O4Khc_gF3j41#N%7F4J<F9viBnetP;0K!}MhsH(!&=SVa)WM~LdL6VH3Ku8Y(!pt}#PKqPhLI#}bD?Ln=SEFsa3y?J}E4ZP;MO>TdDgqH3mJvBBz&;SWT#MyE!0Y^|q$$-V$z-}+@UN-+FSAO-O`MOKy|Xc5DwqweQ4v>^_OwE&DvB+Zuw_#U{Q)c^h-XqkdmJjzsYFwQu^Xq<*NstzvGewdk^=iX46>%06d7W(R^Sgop_N@K@~L;BQiFF$uqJUmNpWmi*ES{#7fAs)6dgZb4FXDpkgl3Cpri^&oqrhB!;0^;|LYAS-zUJMRsJozM*5>v!@CO*3~ybw_|+~hRN8&3kWBn^Ee#<(M+{xG>O3}BXN>+DizQPfatI<hsLi5?1n(exDvWF=Ag*$MdG#&l(~V;!KyIx)ljah7Q1oa@U`W(B6!6Rll8_*m3c@PLz%3oEt#U{ib_jGs59t@dt`OPp5bA;Xfzj=_A7|X{LMub;GDLHa4B%+e<0c<CvXt_&W;=GuV)SFXX@5H-$#os53Jp6+U>j+t6WYJMRR1ih)h3PB;22j7!kil$=%|8SAwQ=MF;=ECF)N>H;R>7%M4U_M8A!<D0-Cz#&c$UVjLT!99Ob#XcheSaj;e;dt~E<GbM$9FUwX$VlOY0Cyn$3i=fO&TIXFP67F5nfnBA=z>~N6sh!XaEeSG}@=|V<nhb?JN9rQtaI%o{38}xi^u^m++Wgc|3CwpXXVe`1OLTm5$O2HawG@C^LC!-NBuI9EcN>08#QaFh#IdKL=_9>F1%klJ$^QL)AUxtZyC)ll_ir7mY{e(Qyh-dv^7l;9E0MxiN*rdY;HCtaKe^(wxDO{3is$^I=qGKZ!wh<P|>2Q|b3=qfBE(Qn<wUG4!1Up)QIC3scTKWu3%T$1-1_y#CBvHfIp_kbz(@@3YA!d)t4!sT(po1&0u@-_Pa0T{bLe59}&C_Ce6Lbj-N5FU`Neu|_<w+l8ZAtYH6?a1<_Yf`7+U6}*gIiMB7J<(oeU|#Y$JB}=jl74o4Ss-K*oWu_uRb#T%=h`#I=SpvB{;8+#;(}Wpe+%LWIb(&X+9MJpsiTim(M;j6;s;W>282GMvER;k)+No{wK88h%ms)^5-2EIgk-xDm3m(6)Gok^6)~|oFjAXirolHYgm-c77i)x%$2u=81f1LFcOB6YC*&2H>f$uEWR1rq^skJ^BWR*pzKat9fp0&SJshVU4Np3R@a+(%KctKR1*ohV62*LqSUb51UawKh4Y;=Gyd*8LWG}p*Bd~E%*r;__S|8n3sKxA(T@O}9XF%Ul%#>Bh27JFc1aeNA}8>x@oRb7Z*Rj<jM+q%;>;Mm28S&IGyty(Cpoii0xL~-q3Xe@;xN&}XGi6(Ue6?JC4r*aGpcCv?6E-R79xwOoN<J<H=~s?At}}jKsX5uv?z+8ZDnrg1}H^iyJwZ$HjD*tXySSY$S6d*YksXi+dtl=7+Cq`LhgQ3esa(ie78K;b}e*4nlcXj2P2!ya698hj+j{Cq}#`$DYzZGV-&BNI(d3PH4&&oY8Jvx^7;149msCT30Ng03vf9ohst@t4K@Y7&LVW~MiU}cC)Y1L#5O5Fb<#CZXFz+K%uso-ETmh8I~s%AU`^;OxsUXPw6)IGp{Q7>f?Hcz-NvvO@M5Oc`u0Qw_5S@u3i)xJb;o01Jt?>}-I1zcY#g_y{_s>V)dV*$OscW|SoT>zUTXcQ7QUdLH{?1sGv!7Cy{QS_lUf?QBufPte9CE2jfFX2#nz*#Kr3lk4~DOcx=QB$j?_1eE}AU<LOXY{;dFHv$5DgRRS1EG1DoEVVsR$b2(2I`j8OqgkTG#=BN@M9bl%ey-3%QJ2~d!LSlzL63E@Y54r;px-xh1_GVMa1qd04aaBwi7oB=1SCCzI0WCnSdX1osVd=MxM+{aO<vUF|W*I^}e?sTzdHh&`U>5l*cp?<0=|KzYWGeAtP2OdJFdFj#&ku+3|$`ya=n7ByB{!tmBdc-sK8vxsZA*#WpMdqNI4xa&XszS~NFtfCj%39fJ+aZtCn9KOP2t_OreS)#nmR|+5a_%@>{$Fg0s_fD}p9si)$ctF$2Yx;23ZtT4lJf5&jl7LCCor?sRBj3c>|9D1Wu6hts<KIKqAmyTl*>{N>jY#E^f#J)lgAo-i|6{?p4*Nc-Xux?OHebGCN>!8Lt996+}F1KnmL2L&;rnj?Pzrh*>kA*QhP{rD2yEsw7`EShenqAXi0OkXQ&ueFRU+ISJ;$nZ{H_b@0*G}ktFe<`FM?D_4=vSbw)(Z-mJWd`BPa+X>zK&NYJGwOVgM&JtX87SOQR~<}dB7NMbZV6Z;Bv;31oB9JZ54uuG2f|K4NBn>lUe@F@rBZrzAZaUy$knmE?kV4;_>91kw69*0}CxN<-6lO@*iY0i=q#xqFZ^X=l6Wt1Q@qV9;4#1^>Uh4k!SV7`k=LX6!4neSs@#1N6Oy`?1K<2gvJtK1q3wq%t?EB4t%nJ>&BA(SFvWLc4Wj;au1*)y>09+`6H9yvcad_k@^@|X?#c&-7_;)AHm|Ey3kj-OF-(xV#<;IA4CYueyAJ!PK;RV15do&QhEJZ=~P#;r$0F}Et5{J}80X%hU*-UOU|;R^6_>xqGNORR2?Fr%(7E4m7j*)7d5lMQF5dPo+8>~`^+U%Uugj_OmcjH&B8RlW<2%^&;jJNjeKxZv?Rbq3vcw0q?9yP;{mk6uye4;bX~)N~%@(aZZs6lR**;AsJ_n;m-Spsfl~Nb6?#hxa>eFke-&{8+_JMKh1_Zo?YSMs`nFIFKu#zq~+?T`vF>K-&5F7`UT=t4iu(`{5A21EhOfkffp;K|dpm&%5$oHV82dzP(1cP~>?1BAat;|B3-PnYHNDU@jOV<$*p>t_x<#p<AF;aeF!d^QuGgG+?*h@eO$vr6lVM3*JdoKNfR`xW;F9eIN$cpm1aE5Y)$gcS25gbq2IlA}s5EnX+sy*izXt{Jg|9pl>JxtuG+0DOn>yQFQ7!;hq<Is)()oXT(yQspIDceGbmuxk>!l23{sLw>SHB_2<=aT&=c~xmpGwEh4kk#DA0fYpd7r%-GeeLZI<fJd9u@?zUp^!*1uL+O2xZ+qTxkV;INvf06uh=S5SPW!Y$M3}_d%rCc~$=AP8|;PH0BD2-ywTS|x0fRsfVimGuGv^9hAOIRFs&zpwBpe@(}n5%QsSG8);&XL^L|3o}a)oN60^vNyx{les*j<|s0Ptn0m7dn}9K@NPKVh1-VlTAx8*CN3O+`q{6-i=AyEvIDLMR6V$NWL5nQ$^CK9T<$;vpb{dg9Pqq4S5WgE?i;u!;c@zD)6ndhIV!lG)Zdlr9gye`gCwr<im~lkITjyn^m(rV9{O{IYbQHiX61|q0mWDgH6N+eUSmI7sm+#Xg`Og2qCl-CUeJf6Z)2st{@=*dbrkPu1(af)Y9>S%XLbU1v-+JL|gI6inNTvj$8UKY{@yI)7pP-{5(6Nt(+6$BS;USfgdt~`+^umlM@h-PDWWALqnRN=z--8ndY~~>l}#!V8$E;Fzy^+=XU0+w8RR04OBS9%^ay9#aYwW-j5&M1G)de9xpzlWAg4Z7z$3!ThBe*g|V3HRLDDC96(cX2@h$$=zsQ?v15Fa+YT%qfy`T?8c`d(a0#AQSzmjMpvD)CwmNR~b?{=8p&*78oi`<p*&>0?F$9oVKsa2`*tF^&`Wi<cN|D^bxpX6R_iYs0KpAArADXIKm<P?vEpmFXpX3z>$O0-2E1F30rNmf^sU^e;F^#0tgWopQ8xFeZf>&?dMci;Hh!AgP-c|$3n37J;2#qU3MfIiZ+S2sL5d8~5{j+b5ovLIgXyLqFTc$7M(J4bEy&>>j2ALN<a2>f{4y_0>+Bdv1^*Os3nDVTu^}LN@!=RAQy0HuR1JbgBpGbS0>~Gw`A$A*y4dY)3=&fw<PT%kbWsk}@<<H?s;{i2HrK($P&g>17@*Y=qe0xqj32PPOC=sVo&cvMrH}IR4R@o=O)WVN-2t@?0V&|dIv#AL%<m$sV_YR`J@AHfD<C?IFw#RWV$Ny*s?%k!+ijsj~%yXL~^JRe`dob!24M{UVvAoK4dDY}{l0OAy7lqajOdwPLK{v$Y0k|JOr$-{W&}`62^bB&x@d59PVzOQnoqEge?6O&j5!{6*rYTE#EirxQ(c_JWxrU{f3%!8RibGk6hNghwB>zc@{~*d)j|+$9UF2otS84a7N@w#XyHn$)BA081=X2MS*$6J$rAc?S98=g7xyJoSd2CiYN~52_at|fRXQ84}NWcV7wD~*jCfC^o5}v!rzVxyD-F4=o3xm8EO)X&-fs`}<s!lnAOHxbMW_4F1EaWe1{>)1a)Zx`7!)nTrIWU?6JK`8`etV_<4geD4Exa=<Sg#gz`UQ5QMtKX?AhncqgCOa>`>3JbQPKqA_|b2`v>wO=FD~g|&ymaU6=%m0ZF=?I@q%$Ni_%&HuqhQ~Kv{Ehp;;$koTj${)Ke2SH?rm~wZ|Rd^he{GX=4W90s#cC1!wmQIulIbmr>%?+s9`F2}15Ww};SRaD&!-VkqN?^E(=#*;65EYZ-64i)Kk=f_1vKB4i^7)v)jHFnvZ=cvzDZ>-Et2+EY;A5oh9qgi8`12o#jUMKO+c+8<X(e^ERj$mt^7afT<Ln9xFAN?KdDBEs&l_E~#}Ftpv_y$WbOjeIC_JQ;;r8TL~t$ouDr>;}O;dZE;`+Lh{z;Jtp}?joVB|FlH3@toKeQv}^xi!L~d?ubo~vZg?=9+uZH^hUXi0Rmje&!jv$!k@op&s!-DiWX<hh_N&-<8_osayE?sjJUoHgyZ)hL$Di}*F#@ubR%){l1zM=)!<YZFT*Y{AP}J2Nx(<11hz-ey9CZwPf#BEAv*SNbFC4N*c>>Q`S^xqwK_xEg!Avy)^9OW14ik@fEIWqelAn7H7sp!X*djvbU+P)8F$oEtmL1*Rvt$$?qVX7@@#3Yx%b4b-(`DDxPZ4+2eS29F0`mJ(C1aO>w4Y^D&?7dioH&C>Rk1^vWlW<9`X8pEekQ`zVN-6diB>*xtQ1sayM3>ezYZ`_!>ONn5|E?+rI5U&ODWP2l92l-m+>>vi=IX_yf@uX(Acn!jytI>HzD;gb$HDb}~cI)J{BXie3(SgNCcoK1m6JTn!~U^Q+lbDD9d+Uxa=9IXNAP>$ax!V6aj|P{M|gfW(4b<c+U+=qF9e2o&h3SOl0bWmVKrl9DKZ_JkUpQDggCCLG)dcH=<4LV_W_)pIt<8sck>c;Bot_x#$YqvCHe;NQqkH+W>EQ#CNMGu`yMiO)m~owZ2Pv~hm+o+s~!I$|LUZ$9u=T2?}`IQI#RPFNh-FCay_&1}L<x@x%^sj3sFli7e<IWc;`P<b3UA^*-!K3FbKv;o1#jSkY`Nw&2u*&o)!FSc=IhQVLYqCbLc>*E8Tnps!*Gh+i7#icH>m(41v%^oQb%q>XR4x5?|21V>TzgK;QxG~H>^>{=#RZouBckQO0QYM@`Oe}!soa30C1#|SzGZJj6I0?jFB%1H^3#x0MrKUrrpU%md^QsFp@QCw3giwPD^`T2SLqW`wstV*_+$dXu^eAId{xo&wr+p`Xg()|L-g{Gd3$k2yYUr9P5PSm*2?q|$vvZT<>S0n+yB#=TdRUW(i2&nU(Le(M%V6Y9I0odH(u}KJ0F1_up*MPV4ij(}Ywxb$*2!F9@w;Qye*0~p7wXZUEd3GUPX6l88?nngrJBOZwc=a7)ba(&_Rt~0r><=FxkYeX;bQVjxTvFraI$zd@gFosZg5$7nF12MJ^&EeH$d2d39OtsR(jexNKF{<8=nZYg>2x1P#ig78|Lv=WZbYtcDoas6i78MLPU-oR(1qAAF3ab7X6BF2H2`c<H(zd)Lo8poZvtI%ugN@Z&_$1!!H!t72H4CA7PnbH+eKnmtE^yYZ@3B=&^I>JxEzq8&!L{ENea*v*|`zcoa7T%3@O8>FgGl9r=U)ugcW=w8>*mj|rj6k+4|#$UXJ6g;SlKdU#if*-c$_${@<1a}kV<kfQ9D;MvIbmKYm09WpC!tJix(tcO*$C^jGpFF__AwLwn~2Fw;2%$mwdPD?yu5XRJ#|5|*JNcS5Kx8m~PEM}E=cY7L{THd5ebr}26YwQXx0G{r){+TYof8mq$F>;Ncn#*(jTCc4;zy-9|Np_fEtaSi!9A&^wIV#(w3185tRHVwZ%HW2UBq*n1ykL_|k2KL8cz~Y*p-mn&HPgk~DNq?wQ0AL-k6aGTr~p1&xHKeRpd~~9+Srk)Nz@t*anG;JERB=Q)F;PtuRA(b9?KYj<T)T4K!g<wWI-WAG~H*MnS7bYiC~yuXVk9cwzrB()q)V+tILNCh#r%s?v$-4UiHBvVK^h{R;y!3)uazF6x%DO7)476AC|xC){=`w(P>wUKuG8I0WXX-n8lP-Bk6uNEj1BAR=kh&ltG)s%<H&gP+gS?b$-~?TP)Wk!ywvGj1;O-iApF@KqV<?HNl?fLv5wLR6|gs;whi0Dm%|ntl_1Bg|7OS`&^u=cmYw>;N4lWXis>swE<D2Pf5eb)U;--h$BYEilBNh4-c?>Ne27jxb`C@y%!{hcjgY(g$=d%K-fFbSx=$bErDjeE>jJM%CU$cKCSgxXDJgo7GT$`r+(@<ZQhNClFiPthg~csu%E|`$O?PtnIv<$?adZ`TA2Y4kZYCJJm3m+x5sSw8Pr24Bo8B3j-MNCG}SC6oxL2B&?r_~31nlP%$}M#H9=W>ItMZWqVL>BO`G;JR!)x27;pu#_xvT(t<E5<<1~>mv<Z1TPwLF@;ChX@w>AE;pD8F1b)~Y&jeBpU<Q^vA1Ym2cCYPBJ3fe@2i|R=rm6bX)N#Lw03q^2`7Ir)W?_#JTW5&dRY|<!6pEt`#Gco@GTxFvumOwa)jnWXHn1y2AxLNG<DhrB;6Vu`n)Gz{=i1|;u?b&#(tpDx4|BTjc=>fvc1wSeqbP~-fQ9zq?`{Eb-*g(z)&Luvqdn;rn)BbQu*=YzMN;2#4G^yE80Lw^ih|d5&8=&Bnsg?(0^9uuYoyAr7+o*IP^MMd;gjOBd94Xns7P(W$?~)$owP_#shDb3!dQl$$a59)9_0p&19OzzMa;3ynB0vOXG3rH#YAn{!VfrI;_TQcbE-cK3%5)_iCsJ|ghsE>@yR4_MttZ$JK7(`@@&f7#`5Ysc)2kE!TSNk7BmgmD8h?$KZ9LIC4+c<I#0LJ0R4>#2jo~@ibppG}kS?z>2&O8O;coc28AWw?(Q{fy92bwITOjc@obta{N-qbJLTbg&8BPpnZ6B#?lzCDe=HqPv2aubO3{a*<&%9gRt2nh5{`LgEYPin_td(}l?M|&%BzS@Wi^p4A#iMMt9;TZ86b#unlJ2U3&pUE!?M3VO)B|HMG>4Udt}uOr`!N%mZ$^T18qsMeALRihN@)_MtubL!=3{gO%|f_PzP%bs67VQuVs9tF`X^1yAXea8KQLiM836$|ul}$<%{pkZa;ra$8w`NrKgAR9ovITlqI*k!UVve_D+GS5=<*F>zx!qz#)R&5@q?Th#tvWx68Mm}qKg#(lE<-Nk4#e`dUzcBu(&dH9y|`Ls_hTue(J7}Y0R81FdzmYzS_L2VV=2aGT`X4)aE3woSKR+y=KEwhs`+`em7Q@&YcaOi`*mbL*7_3z2A17{Ipp<+BJF@6y|m=0Idd4B<$00Cb&iuFr<lj2(@q>ZYmJ9v-tgi+&TSZ+NsznH#v@v<VXrTECttxBDk@<TFz<lUq<H9llia%E)+c4awQBeM1el^Y$5p&_K{gTEvwG^ipn&}+q)8ton2QHaN2oMk~l4x5b3}%*`hb3khS{0ZwVxSA%~zhZ;<>A>%1g!LS?@`t}pN5H;Rtplg~695))_5BVQ~^;VGEV`4o@px!Z@I0ZkDfzx7<(axi+94C}58{%GIja_l<GCHImPq4j)wLI|&-l}z*CYUS0Y5o+vuH~>yoQ~`8DdoapKb}`iaA1FVz#%MnUq=KN>Ix&W=u2ZyLaU`Df&*ZD^vL$3L#QSf?%mOBYmnVO<7Sn<aiEz@fS)ZRB7v_>Bxj8*y_U$q=hqK?hXC+a2IFhg@_5L9dA8)81`nly2IRt;Y;j#N}fx+WPQwFM#$!>-eiyf@d>wS~RqOtqX>pD(pDJ8TXL8be;YC02Ry8}&VRbnMgY^65Q5>V+0&$Z@ak!N3yrRMc=|2*CNDQt_}p~_GQjxj!>=j={q#|c6B#%Y1u39%Uhm;`b>hXO85A6-3jx*(<nQx$JZ+FT>O9)#__zUHXyLX&gu`E7lq*EP+yFiihkCdygrva7ZV9v`zU$3SYA=Hi67E5|4E9-MXX+uD~^>q{feF^0vk#hkf#iX2L_IIbDr0qg21_3#U<(?X3SVV2pIsohQ>>OW-(3666HV)C!8SuQe%4X_xFgsDiT$z?wQL2kmKWtJmHAgKMSWn3_-_^Kd}<w0SQ_!c+O)cC!()ivS+e^3`6c<i}BTXQJlp%D+cyZle5Rz5JU5oqw;v|@)JkS7W1Gws8?y)aoslF{{#;5vDQ{22bCgD~k}7R9NSH_Y$=pnu%cdw5CB`tXfBFsZ!0dnZ>?*xH)ebD1|&b}fovU9^0wv}FYT9z_e^W1PkvZH5z%K+DGps4IZXP=5ArfjgO6?zq7)s<`~~E=J=9U*pEz4zn4T-eEUS<R4V)CMl-9Q4Hbjvgu_4+;4&~SfwsR6?mplM|t_A<+I9jBZ=2%hE+Ku1j)9!heR0>fQI@4Z6E5+-L)B?DOGCt$@E}~yMw{v!G}JhijTn>GkO!ogy6Ka`v$R&2ynvR^4pLG%C@7QA~#pIyubTlo;1++RQ+{2x}DnOzci7`bxq&Cl_=57Rh?&ZHm!o<<s(4J6D|}At=CN<7TBp1{6f#f;{`Y{Ea*#9cqloWgBk^O>tg0phh-aev1siN=?YJ6W*9x}du|rP2PY2(&b}w-n?x@ko?rui>`uCGCM-U8FuQs2`?&*2U4eMr5Eq~6$)!-Sg1)+fZ{KlrT5ecXq7&r`(o$+&mRoZAo_RPhXq-94zH>DO-JN|Ss=hR;qqcQS+hM+Ij5$rn7EGZfA*X86w&fF?EF-K|*>MYs(&mGs4z;Rq2&O=UkXA3+;kpe;@U*I$)4i^>bB(+~P*M!bv7c^sy+g)Z*iWS+kCoIv!<ytd5HS5r#dR~uQ*5rMYX5ib0Mph!i%LDKy0!ql5<IGO-J#CrR&owCkw0>f<NfZ%P0rx1K<?8rDVMpcbq1on0ibKV+dc1CUfIdvnxBgQb%Ql@?Hnyik7Yg=%t+@t79jw~0@0*a!wvwi=1byIRyq85heJ-n!H&)&rHi}N70H)C15cw|q7Gm{NmhxQofjNc5B3Eh%RMUYiDq^G1p1$JO22Dsf^W&``4}PRX~mA3X}x~NVF}KRLA;|b=ApktyvEs!eb?xQcE+1EuIzsgRoe=kkpvhpjR=vKARz7}A8^zGbb`IL(kB?l2rAp_9~ZJ!=BtSOmw<^}4aSVP@?I%Q{XVWo+5A+caH?f*DyI~SniQi(I11x7qx|7~F%s7yrf4>EQ5jy*`9=m}S>%xP!4qecg7@`Kh-4h1=t=r6`6o1_e*9LHzxAMDMH!kn`jZrXgcgzt)Ub^mC;tR)qHLpDegpNsz-~liKxLf}M#Q`HgHtU58%PW*39yehE5d+N`qP0df1JCNeu6j)ZF59-AD$?3$Swg@iz}U|a_Sm=n!`3A#a=#_2H!w(YJmDqN-~GSy-@~%L1pwER5|OsaSL;1)jppqmU2Z~f!F??Sx^N8V8P^K9Y_j@$51M);2H%`)`0}&l5}=IqVmg?Vy{H!9}g)5(TYVpd8@L9CK{%vi0ZJk=vM`Zb?Bh?Sz+_5l8DxON3Y};<cC!2uy~Y7ltgGI`_-r)j*#0ci35*rYe7|cn;@jLES7ATN`wG_QgusafZEejw7wUW_e`K5qQfwU9`^{Ioo(3ifa=1oMn?<L;JzN-cxi~=BDula06!B)-Lx7oqTD}?Bv!_@q$5Iok5Z?^4t=M8bPFtO8tGn?2qzJ8qAPA0FX(T&gcsG&#Z=!zS*#|xes=PIe1I5Bvxa*}KO}jj7uFDcBO*uW(dcr&m5AxXXQ55y(2R18h6ELVU6xV74~;cX=UfVY5guAT#7t^`gm^HEps_~R$gA}Hx1Ku(bU-%c6rMxU)#XvIYSdWuYfJy|>Vj`Ou1OD1G%E5ut(Kv8D^r0!0jd;y9%07IwMLkLpoyk}T*>y{Lm*K?HCHN%y!6ypfK)78nL&UUry3p5Bk2q?`74~%G=IYni5DOr0E!(6$RrD|g#!Ao**MH9vACF{?nbUB7+JFOE)vR&g$@{@jwZ8yOKNgVeCdKl-USkJBD|cIYNdZ_Mka9P0-l`b3L5j<$9qS%?k7GHag@@;;yw^oR#5Dd_%h-VtMVq<cWiztXiZXbim5>dWYGS$cp4&#dnq+*IDr_08Sg$9F2xDSZv)~Sz`}o64Hd!nK{B@upoA;B`V;<hBDdPPM|pYD246Nd!gQ*-W6f)!iCT;)%M_bJ%yN1;psX~c{JhT)w676INJoz%Sm)uQL{Z$HzznN9Xc0PZ{?_I@Mn)INH!L|FaNzUdpGM!0w-~BI5mJPDlUh<N1Oft23nx?Ss442iTnz!JO9|h~xfXnYd}sYW55UmW780dnAKSqv5*7Cp=FE*^DZBVDfePzAx0U;0V5hPhLs==xMDbyA$iuk=QY%8vXENpWqA10-^uP;=?uvsJqyy?U_T7bq$_7LVg}t^as5;rp1%uUBr&%yOhJ*GztHfJoQlh8s70d>VXchOV+hgIovr>gADDDrNDbrMI<xu4;do_p|^^(m>VU*{TGA7*xxTe!-tOkVD5PFzG39lL?^XD#drKp2^Q8m%R$Uk(4@4~!c;L*~cMU6{LD7WT3H9zWG`8ev!0|d2uT)K9?3^5gkRzLdmbmsu4n=VAIe9HiAm`&uoFTK7=xq@;WHFr9a%UKSv8|(x1J>H!f3MyCk$`a=tUl2!ZJ+2t4ym{dFFaj|sSoRPxF2x!n)e78o%Z6)#O><xZ9@$`DCQ{kp*VQGj#k%m9b=adx`!=$42?bDs3L`1^AqDJJ&G0_Zn=XW>NlDP$Nxk0y%_}Y-&Lu!GruC(Xm*O9rvycFgW!|n{N4e=O#3l#<)BwO(8_ZDe6dpi1&Ul4e`~jNoo!d5Q1k+T*b^)WPZ*!OV-@dQgO|$v&uB(IGl0-rkmIThZy-_&M%BB^q&l7++CNuJppH?x+6*D?D^}jK~K2b>$hF_~YzcuyKg?fsQwt$}lgV*9W3Y31~fC6B!*;hKfuVs{f5J`JL^3^#_XgB|2w(n<pP!|yDZIj81$k!Ye{whE-m5wKHA#7K>1f`E}Wv*wm2{?Ril7_A8lsKUx!cbLo?g4Wm|BGmX8?r}BOu&)`dHk9UXJmYsvnS7>=DR91Zijh?sl032$4rAB_E`ZO66;MhqCv%!L?CwOr6hVDmVSO4Ev_{a(F0<}f8>Dc$2Cn2Jn=t|<WAjj8sbIykDhW_7@hCx$6OF!w^=xJDD7Iwe0B(trx7=RL*#n0bS)ex?;CuT08@qzb-&DFWy<D-8`<r)q*cAbo{bWpZ=%u){Wpga8b^Q7Q4}vIv=pFN5G~MT^RS9U`q8?$?Ew}V{wM*v_`u>7ZFta4r;bH-M8iHcrIYRv<Cc_6C0t^{bxoun4U(H?{R1sHBDSP^$Rv^iT3{l9mk(4ZnGdi<54tn>kX!XI2E8RtUf=&HAYh#c9@{Ua{l+Y2omf05+>X%##09&?9@{%bHwB;OPLh-YR40g8$#yp-U(I5osk?DKk1%FXG-Sw$1c(zJexb$2*A*ySGP(PpO$gmmZnp6cP;^~HA)hr}kl_;F(%s_O_Nr4ofhXTnGp&XL>Bb?#sS994Hz|hBaMPAxJQ??BhTV`9B0%G-J1I7S7Lx!`QTIzq8W-{f1c-D|#w}6Q(x0fsmUT5pQdRmx;a&wv_%~wA*)h_R3{g%CriqGL;uui!3h8HfvC1!e#Mv98EFsoJBotQ8*l*k}V_4JBTF4R%HM;T!ek_V5F@r7hz&lYKM+*E7*zDcIZ|f9y)g1B=Y6uqz)Q{pr;piY&;r9B&pF(ogdxL*|q-@5i{Ve^-MJ-}$lm9?oRN2#02|WhuFt+|^q-^saKlG;{dY4~Nn2-k~JJx|@uP!KMd`shIb}Ghipe-99XOyY>1n@e`T<j2S_f)<-i7ql4A!nudX^>uetO<hz)Zj||PKEOHk{GZe=O^8c#x2AqQc}p&F6dZyU)u-vu{AY?ue35=Gbf2%x0vs1%3=9s(J}*8>sE5BqKQ1~h|C^TSSxo$bf<3MyD;j=Jw5mr<g=Q10e-bjt!tB8k}Rfx642hG^zIu{4*AvYLnZ#DqZbVRl0Y`9FiWMS<>R1=3(&*aLe9O)Upo!Gm>rwU)3vZj|Gn3}drG#gXgQWR>c4GtBb6|P_vMAZq!Yd@SUJPYJXaf^&<t!F=}stgt&R!bge-`2aYI!w0>aqDDQO!@*%CY>vu$(Pnbs6$E}yE)v7g#1N@GS4=FULJ@iZ`aDT!Cu^PLRt0`X+G3Hb$|mz1}0!f%U9tI(0}=cg75KjGYnEUN1mQYa|Aam}2lA^ru&Cm-_dOITu|x<cnof;5<S(w@(t{90%y<r-Uw@iUKW{vUHvI<m7r%Q<?qO7lbZJ~o>>fLy|3g)}iJ;Rf5wP+Vet_ZN!W3!j|fmS5);sE)W0&fg!IDp>SF7B64ib{LfS2!};V|LJ4n4*~x!!U%|;qd|4xx8<e)U7oWS>({911Z4omelYA&MCL6^tLKP6r*Xt)wAiM!l#C%azZAYj;6o&Cn0R}v;gD$kg3MD}ag7{S>?fqe?G0Cs=H~kD3zu$!-9R&oZsQI&#t%=2nTs!E(wdtK#}4RO2S$&K0M>ASldTzkqElM8BtKLmfahtWt`*5)d~D8KHsuN4CswW=3Gu9eFVo!IO<6O{?JRXn2bl(Gt6x6VSk>dg%Lne$W?kk@m8Z9d1gYD+9zd;$r?r*3<qX$RZX16q1B-RDO2OInK1gvC5Gx)64J}1GJRFCu9R0H^_LwM?J0msJd7@kF&R6sxvVcPNuO7BL$^lf@fL~PLpx+%q0)bvd)|92&9yJ(73+KXpk5f+N&f3O_C7ZOoEcYDE>QAzEDcod1>Wl%!;x>Ew-6;Jf;}JR9uTLbvi+?e~&kx*xEyIu-%5(Hop~liqC>6j$8&r?L`kKT-h%lT%`B2LzbK%<3L28NQ01$Q7rLT_r*(xX2i8y=B4_bo7d_<=b4h?^G-=o+XM5A*c+<l}_4YJ#LTX}j?y3IwO{A|ls<fYNM|F>o~Z%>rE6o^7;m<uo@bGA1_`B{Dpf*1erphiGlcxE&Ws4I4zumvvREF1y&I2Kd;ogdBvuOoPNdUJ)D?vQcEaqP$a=|}~O0mHJMxaklH4gJ6`<o1DT=yiB!|8FmdcDoxG6+MQb`<2!yaV~RtF{~*}vo|zeU>lCrMT*zLxyIfhGUz7DOJVOy2RpR6@2*(BpKSsn#Qw#|p3x`U5+fsBuvu&J%ow|w?&jl|(gFm%Saf7e_2<B0;KpV5=v;e4P;q+{z6t(V=@A5t-nka0mo77Iygn-ILbZ=?=+ppP)C|i%@`y%ZHO~hKgrJ}&$8~vw@gDUo9KW7@K_r9#MENy6S9#;2*HkOyDF1Im%=&Ig_${Sm?u^^OQj>ad<v$&{#M9mr{aacrby(#Jj0L%nlt^$emlR_N<Hraz@HBFGz9_oQw(ctYEg9tYXdM$*xD^XBQQ>MBAlr)87?@Tx$4_P>hODpv3T2+spTuDZGe<VtJF)kUuM9F-v+ff}-t|=S8z3?ce#>Gx;|{j`YCmjWB3<LqM)&dFz%YD!6jvdH<3}@_!@&d`R&Un0uC&=r;w51hLtkrdtCTe~TgV{UdgcP0B1@a@Pqv?}8#c{%Zvn)<%%;RX9}rd@qZl@Vp(8`8nZbXYq=STuTfABvr+GunA!)gk!Dm{~+jR)bxsGFBeMYzpxxY{Dd27DvNC5YCJ@@A=?5PsgIoyJf&&9CGR$pg${R|d?5^O@K8bZTAEE-7L2V%kqD+ddZN?H$%!B@d<D}A4jQ3w93<{WS@7+UWP%qHp)mjOQs?$ikHcWC2BTv$S;do##nDn_J{bBN$mZVyMDrn1OSaFswr?zw1^&M^QZbMro?$mu1u6v7qWX&ZWyZJogw3UkyB{FjjzyCG7b05G*QnD=MK@f88H%sp-v{l`KwpW$DqXn_bxzU&6G=bB(ho(Dfqb0%)94x_$l@T>dfvoyT~FNSHI22UAB3-^P!h60k=M;7Ig2~#%R*iAb&J<zwd%v6_(L-#-l+2UNrMQJT~9W_1`#z6(m0wr+O2wt-peJ2&+M6eyI*hQA>Bi;8Z5dAjmi$JVM1TQ$wMn$d@_pXGm_z*j6fU1ME*p{s;jPS`9cE?o0<)tnUFL@43ztCPeN@eZpb<k*7pmP+gRa>ZkA~-RNV9<*6yo#MnCEcg0`s)vR%4UvUWzR)UkE&T-Df2Qz*|5YVS6ug&nN^h{-G&C#D2W$y^m!h!-ACnsK>4H>SoF%EiYG6^-hMqiSha7OIp(4u=|-4cEwR1u!zSI?#3$;hdRyDKqgal|BK)wnn1~VsBDZIIg2kVPX%w7?*X>&dJ=r*noD!8P?z|Gn?*+0rl^VxGhT?meibgu;mS(w`^0&Ao?=y>S0OFBjt_0G^5J+Bwg@=&O=Fh*_o-4p<BxwZJ9ai#D9OxqF|BE>Soy^!6n%$?FaF==gjb_L<6yV(*|2<p)VC*3fRc1R2j24%eqC9qSxR2i5?}YfDY<U1(a_xgBHbe6uBozLQQfY_t?M$G%o1y|iWOCf0!TECkBK0AH*$#r!kK}UBM$pjFnB+HH5ErA-@Wgsz$Jn{12N{+7(T4x`HkFg&hwq2@bT}h!IFFdYs?<gfb_+!G(WUjIoj7ellku%EEsTZXUFo&G3QBsw@Wqvkv5u<3gi%2WMb^UkVl^SqrfCDzB|x9`?>}TW&@R7i5xD356d^Lr4VVoG$}d8P_~puSQpP%n8kS^GQ;g30UT<svr8U#3c@MTHkjfMDK1a-?32cP!au@8_Ho}zVg-l{w;1%ou7omVUCou)^es)}h+-CO3$R*?(4AaBUnD*#IsAI>kwQ&xTkRAk0WMp11*W4U7%cW$pOsL{TxBTo+JP2yE)a5D+EP=jVq*?dX=GQMm)&J(y51*>#g&W!{Gb+=x<P;%=BC&NtQ%3+h!tXmIh8rwP3t-h0FO>I3$<bcx_6yi6fK%bj()%@|Ku(pfw^+Ai4G#Q58G_tM@+mc$w~vce)k~R@Xmj%lr8-(~DnQ!0B(*?{lE_D+4W(TgWdI#6+*vn%!S1g8A`=azj{i6SaJ%wX?Nv9<%$RPFoUN%q=i>&OwssbEK${<kA<(n9ndGx2_k>uAloI7Ghr~{SZ9Ssb$xOqHG_)v_R{CN*nUiTskJztDnrYyOh}%VRiF0cdL_CXs6tB8XYXvlkrXZbK$klXCIpc@eA^S*pkLPmhlPef9RaPp5PodUL(25X?F#XxtVHVi+k~5Z-A=wqMvcwBuEhPybfn-_b&yCPwv3vvDnrYw&`o4yoaB=~Ic%BoxW#Il=5ep~cS^rnWXFo<Fr6t=pTW$qZIfVzkiCr~6g|H`#Dz<+rt>FR}Hk#>hR14MF!C4o*YdX_n(-7G>8<X27mNJ{`Mz7qiO_CpX!Bt_sd?<=*u`n0s`>8s`w{Qib5Yk{0+ZgdfTJb@vy=nTt0pJeen2fk<DFy4ONH=kRD!nm)t8MvJNUm<^V07`7pyVN}IrK2*F*LSd|K99Pab>ReuBVC|Q?7<Ky7ZNa^OF04Z<Dq^v>aVW_D<VUplxR|%NU@v7FT)VJ8yr~3Nj_||Ep()u=bn=WunXXGXU*)rOew6QQ5{nl`RQ#M1KC5y6?Q}mvT@0%@mqy4b{DJ<xs{T%bP6vddG{8sA33Rlj{%$fpyYGOqnhV#B8oE;%!?gwqbW0=q%pM7YOi}jolhq>~#_4V3*7IIG}I*^8KcPU`7_FV4@*KQ$inMymI0ETpaWO3ddYtTWq>W4&57dL>s$JPGHe<DA*u>Ne<~lHm~PxUz&?j$Xj;<EdQR7#~>=!zSW7kgyl~n`3k%UZ8%xHY38yUDd5;z(?wm_5rH+|rsNV?H#}_?%XOA-{k#3wGiggKdGa(E#oqPpi`j=;mgr9*wGTAQRM@Cw;HQ?2)B0&W!vi%#q>Z)vOjQNIq6-NP0WFrAESl<6+R@7qLwJm>VtA6nfV`%F^VfUP)FL)ED5g)uZPp?M|5^+@n3_U|lR7<brZN_KH{R<26uCUd`L9*pAja=xcLQZ0ncIJ5{L7<`g1E#Vk0IpeJ#zfSo|>F+Ym)l-*_*shptT<B(EjMt_K+>4&EaF|Mr}hf)p(6ktJ!bHJN757oO0G<<37Bq`b>#6VvtFVHtkyrcD8zcsa?F==lns1hG%DR813v&L*aMv)?X4J%Np{Hu)t>~i73?YpeAiO8d%Km3W!Z+W3P6IlcT3sh?z@#mwFm0XKC!|I9fyp=q)70^dVDHG*hNKtnEdHOM9`nW<745Rjo8@^KNXH9G|*rE%9i17GouO-0;(Gmh)vFhJ6QIwy$38X=VHWvebVTn5JBnjI|Oiqf6WEAFUQ|D6+vePUtLnSMF)2Xwob|NJCmYL!b6;B@h#`{Bx9rG&xIE)+u(JPP8L=h;Dbp3wYe40xk!T-^#jd4||GI22^rOT%i07Y+G2@Cg`NWx$JZs4Jh3_lQUmR1|B0mvv8NKK6t}uJP)v?v8kdB4hUsc+Tq2bZ6~*k&aI0WHyT=UXd^GP1Ky>G2MscDf=yXBdfQ1VGAExAuB~6M=3x~)L0kj#a>&B}ry$gw%Kx~`7fvhf-7uv+hkA9fec#$DoG^&CX`w06v`e!WTn?y<h_9NN5D-Lo6A?Uy-lUep(_w_u2b4b}=r-zIQL!o&Wrr35ag>8OwUtWxcLe+aF91Ubs`pRjQMaKR=~#MRR0S2ZQ_6r2fhhVUg~7Glm1#|?Q|Y$Bv=ge*>0UP$vt%m}@Ack{1#3;*A!)oY5skyker=IY+O=f*KPQ+TCjPYDSf(~`R&H3<Mn$=64+53Hie*V*`+IL6Z@W%dr47~`l5J9U_h@{(R*d|Q+cf@`lmuq_EK?nbQET@ElE4qQEkc6W4M<BBh+O3diOfM2@;jt}nqNcXB73Q64TjUb<jN$nk^>^S&SL;EV=2N!Yrlsq1t38quZ%&h=I?PISKCBwjT!ZLF)}BP%s8zWa6WbUR_$VK6>f{i#eg2DdRf1g<eliI<Lhg4lO=oaAp3L#Z<C(efL5gu2>=BnS{EeE8(SsR&O)8E;~AtK!Qc%pPA!C^Q-@euiOddZ`5->92GumdrvB83;?o&vKh#(dE+ouJ%xXlWhJm`ZeY-Ky8f%~%W^xhZ5iA%fVk>6^g!rk7ZQATsrC~d{)XmHPgXA5?>q(2@%2Gzsn#e^3pr(?rhwNi0YrV#pH*j|UID@)6pur%>5+#@C-^I;|vfSFg<`Ond!r8T1eyx2p;Y=!cozGOmP;yD-6L|Yfz_{(G61o!b_j(34jznMjn8>C!1pz62B57&laFo@IfhjeQG)FHG(;{lc-(tbmH*hO<sELMYs~n-&%?fg}KZX7p)ZJuBc$yVEpG+cL+$9AvH%pfegF0Qexx>VG3Q?YV@3~wL+8-~8CeCR1ED~^FM)T6JVD`x@O)(IVu2NNo2q<VrwyZcsNR6*Z7}I`JtodyXO1$sw{3mq)_8^0Kh|?X7YP|nJ|85yk_MrGMtX(WnNX*ncdEk--MXW<L-(Jb=@4bdKr#(64>Bh-K<6{yMVB?vr0W8aonz~O=Pf_<@shxN@wL3Nw1U#wlH(Ef^y`F503P8w~qzO>(hTdb3v0Tq%S`(?@{}S}jSZ+apaE%oNiC2B!AQc2w36<z(D}#O=@E@dTncuRMlYF+}V$v(V(xQP;veF)9D42c}S%}}*0LsX;U3ROqjGIIGC%4pe!I4>T{1fE44-qGmvtE8;f@m0;G+5q-2ug>@px&&wxdO}T(6=wL;zr?Bc9ldZ6;P=ONJ2ipQKB>U4olugGp0g$^yS<n2x3nO&L&vI27bVcU~Vj3;;zF;!Rg^3LPaQjo3RN|;AXNi`31@X*HvwCK!vsAL7M<D1eBWitvhOq`n5);D7r%odeW~f;Qv?Mx+G>~6DUK%VV4;m8i2=G_0lMa4b}$&_puYcY{=x7@zfSU`lXa{p1tNzR#Fx4swO`MG6%5twJ{NMacuBYA3WQ)g-IxN$2iJc0_itPiX>12ib~*t`zk1=xWfh_9Ys3Y(X?-PJ~%Bxb^xd|R+rSR?JH!+Z;)P3<nl|4g^e&(Sw;!eR%~X9#FZq&^!Hp?0AbdhpKjcVPBBk=j10r~(X~$y5KIfY5klHRq<-p%G!vIB{o)^90wETP(+n9#=gM~vX)R+3AHX<#e1c-f!fH}+<Kus53>}ZICl(lg5<BZLZ1l+bi6*7CMe)U3)ST_SR67ZHi!H$aiSz1Zd=xST7t^&4a5LW@3vp@(^Ej+d>MQh^{z7b7ni*+QVCyg*J3jt@8K2nQ_i}A$b4bB3#4R;=t951g(tUABLcv%iL;<SK*hkZp{8CiMZOb&3qL9E7i;)}%=daV5c}YVc(l<~0T{!4aHNKc9A^M&zqiR+<A2)D*-a)D+Qt+HJ9%-^rPSkzN9Ls((Gt_QO^Qtx*vP>OQazJYf<i&=1(Ok<?04k@bR{*EQDgVz-1VY^*8L4NMSO5~hKGa2*6l|$WYkG4=!G1oZ4taFedHn?Fk3dAQs7rbG1S!U82UC7*cnV1qK@(7R{sUmg7y4k13AJ`LfTZz8E%eXmbjlI6IN19@964&;qE@r$?2a|qJ2;+Ah(2Ml=M!nmHkp#2n5OxV@%;xRu%DVMA4i}yI&|dEAw_!$a>Rw@;RHm49hCvJ0rNj{8fS|NPY5U0JKBp6Gje#6w%R2R!DK;Q)VYFBmo;F<48rJxD!k*lL)k@?6&uEaT4RGIU2fhef@t9}7QAL`0Bh+gXk)d0mi3jQyUI`r>U7mCO=%Xm07?#Q7MdZ{*?m6=C$Vja)5`CnnO+ime*u09o2}OKR{;FP9-s%#)@P?KYxq+kRcBB#NGDR}h2D=OKB*L@N1#A|^M)(bl=6*L7VBGB(!J$kbI={z)BVKtm``eAOZW`&AuUPrF^oF(LM<Fce@Tx|2y2Z!ZROQG&dqt@&D&+3k{OryBbIAO2(yV3qv)1Q9E`Kd-chr+@t2H+!OI&zy06Hn_Iyh}t<^p`S6Q+e+Qkg^HBHqW2K9%s>-W3eFE<{j7(A&7u^p>p(RSrOcb&5YHVbe)_hZg+O@`uoIRFFKf~8i-|HP1Ac}X{MGh%(qlq{`^kJ2@<vY!g!JE%nvwA$fs2yJR`;mGxBE2}VxedHWjEUt`AkPx)xFka-XaZL+qIRZUxI3Gc(bZ$=8WMH(U;SdxX)07bO)WzxM))$i9{OZz;+hZzbDQb0kOv|;6Jq9L|XzQ3WJ#0;P%GmHp>WKi5L}jgi|3!O!%sg1)b>W6Wcpk<yDvtF}dc=T+qPH+ruYiCj!{4Pd8@@NxJ5A;<3IT8d`A(jv)an48D*adEE;uhl%nXBXA<1`wlj!9Z-EW|swjx-dDK(?Oh$+=*nuA8~l0ds?$4A+hB#dF5w)@etft0mTSl}?3lh@BN;Q+wl#IqIQisWh()vCZKJHSK}Fb?pPA73PXFs~E|5dF2#d_K9%U{s5+GvT2}H$a~iA}jf&3h=xLHL!<Cyo51Nt`JnA%qHD6Bn}4TXl|}BRP9xQC`zO*0%z0MXqIP@q(1N?yDqv5%*$kr=#wF;Sx((LBnT|Af=Ro>doUS~kQNwj+aza|WH#ZJeJj!yg}y{NoS3fD{#$H}c$Nlql{0lRnQw9@r@a;+5=?)8j%^%-nHkJBQS=e8UFx>7GMf|hi2!7mm3}L6k*hQbpG<2}uCrY9$HCenkZ{5hpRe3+@3Az^oahnO5FPnx+6zPREr_HRGR=F@G=aunmHKPjT!5r;F+GxvwM%|xzkcbu%95UN>>zU?lkOW#!g!;TF_aIQFCpN0B^z{jMP*B#Qsm|Zv0DK!Ez40)M%QX7QN^KC2Uy8`_ytS|%=RSas;$64@9X-614`$><B7pd<Pu{TI+xuyTTzoOhyMVGW?^eZ;c)?Z1--oBx!G_^RwJ>i4KmMhinDc(pGBc-Q(fo8qe9Q972bws3yTt2SS{~LJW(Eh`nFM7e$M={^UrhGol?b#!aN|~sDL~fN|1f9oD=a+srS-I0W}W!OO53U?=l^?Pq0}IKzKRXxj!2(%*0#0VW*#|2o*t*MkjcXBpuK!Dz<!A%0iUn$DfGO8HvN8=2s@F4Qt5xo$h7W<Bz-Cc%wsOft4fZ=UTt`Ru50$=8t;^;9Y^sQCy$+*UCOp8vjwbpk<R6hBf$2Wa=1)fS%mP%9Xg{Wo!xBq<*QnYVas$&az)*@}7X&Ga<YqgQU6MB_fa#H58Fug7g9^+fK>!PIFwi)8gG*S$oj^=S|m-7mO`DSewsvU8lqc+a*G}HqIghegRr(Y!f^HmD2(I|L%VrCkMvLBgD=CeWZS__SkSH9S~(0x(;9>&!K}*?Z0vldZd&xrIeDlDRN8^ZP))lyncm40TKZ!0VjXhWip+xkSMkf7ZfCgYM_ut@{fs}RK~)n6T7Xh5GSh>&7AqxRf#%LjY&#snG^`*K<^4aFj|ZK(xTnsp@Bp$m&&E0TqcQhQl(T|!%}KWN+OkPFa{?zU8c)aVJ1^ET_!A|P)J220%b031|;RB0fQ2Z!#wlE@}<U7`55t7uB@uCtjgx(pam3!+6++^raDsWn3a`Hk<8P2Qq=`bEt%GuWwi_Y*{%<S{w;amg{89sMfZ0oJAgne9p3Z$dZc+s<c8ML8``;(?C*1C-m03jCQ}Nf^<S5UQpZipQaw4Rx<FwpYx*-grhdlB3iE*IvTlsaj5*PGJRWOBMP&y{)h?CUfNC`}boJB1!-WEyD^*jW+H4^`Da|}-Xs(zPMW=|$G+UuSpbUgXj2|anLeJQoFWRAjAOoWT?C!yZ@VzLZyD0aylrg@1-EyVAgzn#EzxdDn(OELb&IsGs@wA<E-tQH9e9x|<MqbC#Eqw1@s3Y8woDvL94saMCIKV;F!tT;n!Uvz7TVM9)-giUjoXh=pP-A<H>!ORi%<NLe_jfP4^L3sPcM=ddJP<k&PEZ_pP@=yx@2<P(QOdU)WsJSN?(N>I?|G$zPj=)7wOw{UDf>N^y~_VM`ZxU8ao5hHH%M4C6ejY_tAQ{WeZJwRkQpXE*e{`NvEjF6k7-rh&Hv`XreaZ5n-@yPtbqqSPLm>~x!On!P#mg>%o=s9?nCQua`-o*F84N|tH#5^Pq%bc8dlhwFYKL4*ywT$jh|}@EdeCVq^+K401Oz7W;NAcbdLZ5Z-vXer1rF{ORiKU`T*xRNy1F594cD8$UYw~`8X(R5*~E4vfA2F>8L`u?ptn6;|Q}WXo9NIX!IjK*DX`U-I}OcS7{URX+>0O*R+^2p<*tJW;(YVE?GKb;M7(?S%`~B-(uL1ESt$f8GubGKsGaKT1aUdL+WUZgS?wyAQ@`ZaS@1ZIP*e*k!4v>36SD4T`&-d)DuGIBjf9Re$v~eTkm(y_oY)P*EcQ&3Y`QWK4cl>a{Txl>?j}dbAH?J3}rhPpM3q#xpb1~c?dq769pS~Kels_;e#@|)Lmzn>mqyHk{-WqJ3jvC@JV&(+WA@f^Z2eMgzmxk*0~*g?>r~@ZqT4JQVFO`9-x$fURJt2q7O3c<l|@P-yHu%XZgM^qrP)T7@<BX*S9n2T#S$5%6{Fwyv!m}>E16x$S*#BtRd6L@A0!-C|AOlu=gF@XP4ajFpDdl_nGB7gwFo(T|0*-T|WP3x6J$Q{8(I^;qJR+b}>RJc~|bbb94^;jXC)&K!BM{%s`7dfvC>85>6D1oS;-KDjBW0Tuz8{B&IEm4QK~AtW2Oq;FvCE-n7;-0W+YGL+!Dt&Bnd)H;w1|`Ttx_4HK@Fmzg(>J<RrT=leJws0jVv<E$zIl~T>$QWlsPjE4?&SO^gX4mdbDao~BNVC1F3O9gC&x>sk%Mv-4mrqxOiT-C^TG*V}Ekjdh@X6Be$e{+0!^}>N%ZBEii1CV~KG}))2nGpaW5fCJ!KmZsT4~S&)U^E<!gB;=02V~-<hvxLHbndi^<#7*ac-e|a(I(d8?~|d}EcsX~5;IwQNZSeT76TMGb47^r)0H?}wX6^*(rUL3E{JhL%hn-3S!wMWSr~4cF@U^F6|}rCaobRW6wJ~V*u4&mSeHdRKR7pa<uyZ(d4`1Qxjyt34F#ba)`?G;(!CHTfi-D)D`FTy1Amj)ib;j^jmmSNCe1Q}03&3u)Iu}+@FCcYB0(w2C#=rHn@#y=U2Ykk><i<46EOuNdRxn}eOuWrc-{VQ+8eg2y)#hWR>#y2Z?yx(lV-`hw+fe_-1+qZ!*XRIpjJ}sr;I{sFRTMPF|7G09jMCSAC6~GEo7@8p;SVJ2w0SGfjk~yiKW~xl+r;?DSoOQ{3>#0w4WpZXSg^29D%uM1k6?4@4{1xxj6yZkFB6=_&*si7LA+XcE8Kf={t06%22V8Wy8`4fZ1|pk}LNN;>Ute@?tZH;SjQGHgYg8Z4dN<aK3pfiG~0iN6HY$Zw0FO0(3b6@Ou-_VzFls$0kLMt2nZJvBh4o4TPDjqRd4%FJ3K}v9qL*9BCKTFmE@#O6KxmS}lgi=@)RgUbD%UX(@`4H6Rn0Zh^sj<3`a=-{iW<M_P95)Zl5A>htm@xzKEY?3o$`iVJnqBV@vWO6^DG#0GK|{gyp#-(rrqL_`=Tm9qlu=%?t9MZ1aU*5foYZuW2d{df#v&kA&;5+kXTpnd5X<bU?|i(!aV&y<xX`3KwSi242Oon>2Rrx*k2cKK*|VYo*2gPu}Nobc#l>t`CRyG)BEjGMXDlV)`1|L8&u?FyS7>Ra*v8=U7v(?BI(O=`ptVz_!#H;+3tILnD0%HD>BrM2Kjdg^?EAczIR33Bol&4Y`JnT97Q{q-<0LgnxZVm68-ezjv(o{<DHI_c!$cGlKUzJk``xyV3G+n7B%4g3F6j~|Ui4rsW?O;>tTU~H(r&uwCIlAk3;ZIp7no3!?pjMK4o@&i;&oHD|rz18x6*Mtxfz1^5jjP8gn1=u`GSa>uBGZB%+GWE9>95kpYF$*cX{8ac$11HigkIPfx@7Bff8Pdycg%O15OeXfCBmW^{$xiXP2W*RH48eMsMmwM<{ld0KOhnB7p-gCQt%|9N<xkIAlmncMRXjQsIb1a5RXy~7Ku|}DIIRB8VE@sS=F?zzBx=%*+D%}8XxVE3LO-r8>g$##xy{g&<O)Id2-w+~9W|{nyQKOt5U}6#5=xwI?Ar5D)-WgwFf%ETbS;RcFrT?CO3I4kzHGuJ#StL3d=2*yF<`uH10(6s-QWYX_6iFF7z46i#(Z80b3|_HsiV2@D9quqs)B*+{6jU}eU<_Ef*xJ8Q^KhVqu~nYd9BBjdsOSU&mj;KZgEjsGt<WhjBaaNkZ#r}hjxwXJT2ZqhXH9=$Z~&VPtwEQ=0R0i)usJw&zJzC27wNXP<~9$mx4~>gx+Ei<nUwx`AA_PDWy0>YQ3R24NQ4E!f~_k0|eb-KeaRTZgoZyC#w+dND)(E5ED}MQP81pl$PpoN;Vbe;}W{q6(ziZZ1h1@9cNb5koW{@u|mt|odo<Oqh20XEU8GoPM|BYrtls+9s99ABHmeo=&lx7n*I<O1}E$^=Mv1*4q%FmJK}qp47zk*r@pFx98BQoP4)y+ZY&t@8I87#8$+1n+8<{BDGTG`UnJ2NXzJZBlQMzeLfr9p0vw*c8ANA$$XyJ&<KBn|f#npgL=3I?<D~xd!PQO(BjCzrZW47-BXKo3oX`ly&5xM^aNpx1G)+juN*I5RywH3`t-W`fQjmw<8OGks_}IXIzFNmnZ>=BAIh;McN+WmBJ@XP9Q<}P|%X;>r*CRJ|?=2CQi~k2PrwGc1BFeMHW=O2Cn}>myOJX$x60tFskrKt5b4*%57r92I1(Enn2$L0wuS3JIegxNYK2e&StNVE(@<tWAb;Kq<40^S~sY&T8F3Vx3>2qZY(nIt(v<2fG!eF|Dq5MVoS^8#NGH(*Jae8(=9YzJof%rk8J1rz?L1h@P@Rs*bUZ_xrE*nao9t**}-|Tb$-I|n=cwx)NI>-#Ur`Q?(xvU;XD%{op+8+(l3R_;L6<z{18#An!65d$r9mj=FQK{s(<RafKm(giVJPIzzY5{b*0)d8I0V*~7vMrZ;w%&nBZmQ6(a_l|`Wx4!8z(oB3hAzQx^(}-(c8RkCeZ{XNDvfKr3PVeX0=ep(%~o)Iih#p8eFZTEXdSC;gu-h{v2=95u9Op3SHf8bDoOm&XGT6}bxVeP8HYow=Vub;0ugZw{r--HvYVki4uIYjW#Jgsd<}174<4K15U_hpiYQhpkX}87TQw2QD`2p7cq6(I>RMjsKQ|(c425|vfjh?qD}cs~R7x}C0AOf+yU+W<vPk|w2W7Ovu%%PW)V|3GaCmp@v!7hw!D_M78Z1KGj4}p!oBSi|(Dwp4nA2F+&|4>Qa6awd$JoxoXg>9<*PLGgfpcNT{!HM@q}DySJbI!%XYTZ1bQm$&XQ*TYiM;*u6Bz}DZ}*2_`<M(qvfh#&_|&21$yD_n)E7rA+L*35HWn^w1A6+yg)C!{+S)`fD$@FvN>tE*G3}_y3cp?C4P01KYTI(AHf2Q;0pvo9#7n_NUvr~D!D6r6z}O*l(ymIN&&l|aCuecxBUmcJzlPByhW<1{ts6rJjq2|(8|Pz&m~ilqO-l@Rd<3@1C}ehDpCPJwTt~wemg9RdJkUIcNmK*NH0mQ{j-FJRv-G(KLyZ$KkAe^QhG4aO>;bnYIrOBw;a8%aIqGt*6FNTEat~-ubr6>;i47=!d`Z(WST<?#mRmB}>q#vj{gPPj&$2pZnyhpPOXTGsHd6O#+VC)RHPV7xc9U;ENL?)L`5&4!Po<-U{sKYrN1!X*$Bp(q8RZehk8Sjfk_H;5BWS|%rLsaRdf&kcuC2K5SX+@fdoUbP(QTphQ2s+N+}uV+k{%$SLmnY<Rx-w+kx+@Q$Xsr20p(1@YxuUc5*Mj1w}BIgIW%0J{gHwqv4WC%tzcwLri-@ZJ(7B}-*w0p_V%ChT0&ZPLW{1o36grvl0Y<8xb`$~0~|XPH;m|W_$~{0$&k|`Q}MYP=zK#8t^n7s;OVVSfs<qWqk#6Q<zJ}cNFo|x#{vQx@-!jLB1@Ao?whIyRf6dZL4EtjagdCf)Mf0-&Cu_8d?faDyg9N+_IyU26uKD;l77q4D&#G+REC7En&!cX9M?P>m0q+ox}o^we(<Ctkg9~Vm<vv_)bMNb4WDl18&P1NT^yUbmvaw)FfhT49s^&!HYRTgwfFko2x%caNOwG$kJB}V+l^>z)`q4-$n(x)wkaH$6`|mjszIpGt*>nn+YyG?0#`|(B7iDYlaYn<3`qN`xH6>`sA|s4f9~v({ZgoQvlBF+7($O*%3A`A2;uai0lBV3;;d~8m&p4OO^(c|Y2tk1M6-{;4AZvPO1`^ex22vvf|~Mv%F(7`8*>LT#j6o!Lffk5JDsIe?@tf2fcrnt6SEbZbT!;Y=Aofh(<g|3o2XSs+1(Ix0C;{Aphn?!8O*yr1ZNcJh54zn>iGd0+|bD*$#6w?he(Z!*d6U^`D<{*)mj#rCXuVc?GkcYpBVr=_TjB=zj~`<QaXUa#b9r4h3-hsbgNRTlEFUvH@F&ng{!%?hpUOhGC20XoN->_5NR605F%u95Um6ndwZH){qfzg2%I5fpp;R#8hSFsSt?)CBrYjjHR*Y;i!=D_w_JU1A>sjz>_5|Rkn>!(2D`Q!_MBBHOZ{_BZprDXKZAC1rh8UV{UvT6)T>}TY1~~Tegk5F;#s7re0^%?>e|nBe`Aid=qUtob5))IxXCJc7n!`&mk6fNQT+3uy@vAgw<lsI#r5k;SGQ*Ummk2qL%_pl!bLKMfT3f%UJY@vE~M;Ogsen-+-wc@4C%1Eb_b0wYNJ-B`IBM@@G!OTlPHZ-DS0`%=+F;$8sze#KpgNGB^07<$}!S|V31VN62!FNKEo#o`bdaHoMDeBPsraZW<!--w!!pZ1nv(h{y~zr6r^a%^dGAw??vgesAnmGla!I8o!z}cJ5->#Ho7U}(=RB-RAOLg2XAdN;j{}>2=ZnfT?ou4{nIAZf)<$TGGH$D2siw7cgRYe+2S{Mu=rMp2GCIywxnY8aGJUC`N&I04F=xkYs?39-Nn2Q#ou*lKxTI2BPJj-v3H;_B`&@Rlx9(;_A5{x{-z<J=+o1OR`PP6!i+)4!-R?1O8$R~^NF=kYHbM}G<wDdT&T1@(~Ci(VoTElDb7s6T|#9PO@Os~3tGgI=~BN$;Y_3xzu0{oP{R2tL9{JLNfd4E=u`Wo#GeNV5NnlO%POpHW2;PRC-Q{+HJ)4o*3%%wdv#ad8|(HqGv3*UFMuY#J?>6AEkSs_iU!EUv)wN15|vK^RYa?KmH%H*u{M(K4jdliRaz$<pFY-SWTFCRavPh4XfU-9*07gkZz6+Io|ZNcpfp)BTkgRT76e*&sb-;9y_9@WzJ0rX7vZE=nI?F<&e}kf4PwU)>@P4-MPZ9z_Mb_G*sE<Tu-EBa?R@Y@UDO@~0Zu?jhw;~twataW`&bBEHMpiN$`%B$XgpqCInD2b&s)YoI<eQDqj(j6!FIFsaMR6x<CM?KM|$IEmRTxOPLNCj&Az#X<51i%=>%ZzB_G$HoSd#fUa+>C=6^<@w!>1>ORu;2o7hX*$I6-5^<6>v7r?O}W2ka4tEU&hdEwPm4mFuY)bE6Y`FFzY|G+?43)UH@y3`r%CGv|OfK5qp>qpndvRNfW`D&{L;8YDNXtb04=qQK_Fn^1n?U*#62+#;5gGbx_=N*!mkom6Q{o!7RTCPPeAEuulS*l?UgO$kqri`ffr(RJA915`r-Md<b7fI8NJZTrYsO*6sRCQeQRvpRh4s9ZH*@+}A1H8a7bf<E^Inv~|=C(v0fM*W59z9O_2b=h}S*68W@%Ks={WyuKOA37g$lB0xj6Zl#<FmI<CJ%HwT;b~EPmKLCZ`g1zdyB_%H4b4j9yUqcb`$6k!(S)prBzMTwGOyJTU23fR~H`QiUWT|zokk?%w3fquOzBtf+nRn=~O@&^=?pi=GKBdF;C&RW)ZurNgCk8Pp={EM}DiCn^KitXtb<<m6?XsN1Ibb9xHTpNu3>$J^uY|%r6IF_wDTJyVQBtHOoahsft34xNg0dB|bgAC<N)Y%O8rhnqAe1?ZjBIyi7yqz>WBlG9xA&f`F~~AZ@p1aOf2mXo=Tpm6YPwI=<idiUYzbz&AO6K)GIfofXir?zEFHHQph{{Tm07j}bd4b|P4zE2Z(Y5k!>@5XFqI)rASp37~+uZWK+H*(C(wo0q%(=e19sTTJf1W>2bFi;;b^WK6-sL{-xIt=*+4Dh2Ytz4J_zHbHK)!vz8is2CZ@w^DA3#Hco%fo}=-GPLhVRt~M{f_E~T;*z%d3$Ww_0Ia$>j9n^T-SQ}!^#m=wT<k7M)P{xy+YERTWd~R1sF4$VY8WxFqnyc^a*WQZvo|#CKTQDcXFqwwW=Kqv8B0h@Z(8l<HA0~pMtgyJsu<p8AaS*zsIh&-b-|xB&TV5?9kBPXrg+lNb2|+Lp=iAh4|m-Xl=#a(Wh)aO715d^bCvl1KbeD;p<FacY+F1#fGT;Nm^Mr1!S>}~%JByw5bi~G&p6`!I4QQ#i3w@j98acs8ae#i4b*R-?t8W=&Cti4U$QiCO#UMAua(x=RB(t%n5Xg#cH%h3g0{rw+(BWqQ55W_+36BoIp^xsWcCAOCy~dH3OSqj{)#%TDnu9KA$Ubs^V!hu^yyQg(glvVM?NKU#Q4sjX@4AEdOMw0Dd^go3qgRdG*=0s_Hawa_)(k2n_9p0*^eX11D+^wU$oFCV`@auo#$($usq$f?Y|A90rbWrEDV+G)jb!3=6MCf=~_a+Dg-dJ7+3HCe=LX(vNLMX1YKE91bFKP<gcGrYT=6ymbb|}d~}Xk#yB_I*`h-GpT!46d_PP35y_p{4})Ai4NFA02qa=MBlY%dYZUY#`Pv9l6^+*d6E2g`k<_b4@dZt56$Ri?os*5?spwrCP7{JBxT*Ag1r-(;LW!p_OdD+LoP1QF6l`7IlA1~libP^0rZH#}B%)039$GQ#mYm5Y)?pt)C(rdqJ{tE+h|LGKKDbeHs<_7~x#n33_*KZKWgPALqBHz`aWBu)v=2WGSg*uw!<-d@^#<OC8&C4=EWTEG%m+unj4r|~|L*-#O2QLOrQ=6~QQ72Sd5dbbWFI0eR#5|`qNtN7vX<BD$E~g$=b?`z&GQM11A2X_q@!PHm~KPL?i3dEm1YsN1#)~;zfoHd)HX%q5Wm#^n84AOPQ=174<L*rNo&XY3K0)vVFu&PRM`>t3v^OQ30SW>4vUPY^Wf)2=$E+ElcgFb^x{sM2u?NDLKlH+8Ud&g>VhVQz^dQcgemZ`H;f6DE2s`tk$E>fOB*p^Sr-DfhXI#z;t4|<ELc>FkY+PEn5-n(nyY5bUH^*0GL{;waNVIwbp_ra-m%N1u6>!nK=wtTG@A$o8n=8P-$+*hqt)7%Mk5zWYg*wlnO)!hS;lc_wIkBMZB5Qr?<g*9=*Gr-QUlcaE2??_L!vCFMrEokb{_U0?Lj9)^8#{A3?R#6ahLSe6bj~s^CONof3qy(E`qvnD(XjjV&S5$$bbyo#h@0Z$B2op8)hIT_fddxYF@GmN9;{H2Npr}u0ph%_8N2}V+&ZFy=?Sx-KFxl;|(8Z`v}dCGZ<u`Fafy%OkT>125(s$zA@K%eBx6^D^ZZc!Ibj+u$ds8>ra8wuupXn#@EGBA3L2Ji{YOm#~8ul_d{gSm<RCJ!DGjc?@49(*YW?193RQ=7_lm!qp!gl+8#)Mhu&TzIO9lq0Q<mPjXt0ES4nK%Vm~8CDzhseC{s%E5SFLnVL1>lmFY~YKv7&Mek9|b@}k>+L7po>K{2N}Hv<Ae?}`P-hgKc>F1d2lW*&rNlKzZ`9`UUchayLG79)$yh<=RH)^MPYHs`Py43F6Hyf(M{ne61)5EclNiKDV4VepM8a;bm-{ptMSCIe26hKMI_`X1HCMpf2aE(j(O-0(#Y#7PUiFd{j!aq=SF?`Mv#puq6)2kj4s*#t+^xM^?0zap#$ghqG(W02(Y0YREf_I;e*Esst4<L0woHqKNbZZZZjGWDq1=e88=ixZ0$g3&|!kd^|}?F!oVnc}OsKkvTH_bD7cW(atUH<7IZx2U#L-w(80HP*x&ovjKm!-N18T@1BVRLagN;4(J{LTIN1SC5-+A=8Tt=OP`pZCQ1_S7Sc8D*6GI8xQenwxXahhq*V(oZ_~efT6%x<-7qOgqRaup`LRYtSFD7LhN&ne^wyy$+D}*A6PDSxB?h5MJxe4KYo?usECFSezN-i&dlHzjwJtvtF=wch=?JeZeat@HdNqNrT6pTL>MQBVPdZ3;g*l~pEx+*=KE-N2uD{3ny%!LPr*|J5#5o0_i3A$srrCZ5*->Oc2iX*nMdK}llkz{Wo1ed>Z7x5A1X15xzsW`2*m77xIv8D90LR(N19a}zok6mWc-*<y*8kEHif-4X2P9mg0D$rlJ!v+zw%e@KS(CR9m!M4*Q!DC3e5~BOe!0IIHvlf?@xqqVB0}Cry0!7{_c1bStgT$zNiG25z(-~BIl1IM&pA2mP`FQOz~+BLi&bSb3%9bXFx%=<4zX@_j5qzPR};77q^qBK3zDBRiBVxf({AN)`?4o&lB>m#eAWg%|50M&3zc18n4;HqB_zvQdEW1tU+lm8N5HYVh<keX9Q!sm_<bN7t3DQh*PU<lMKbDwh_%@1nQ8$t7X!Hc9L|{;n2nu!rw#{jswnCp?5N2^~KtpHTE$tu^jEaQd}&`Ld0Q??OeVFgj4!3%X_a>9mAwSMyYpz1b{m($la-Rids@5WB}u+VN8SIj%yFz7H7XlO0tj%=SqDsRxkhgbR8n*`2^5TRs(Mv&|gA`@|7*Mn;~?g-gLwOoVT;O9TfW_k}_`?RMG0_tEu-?g@_;zOX|D)@fm%SoUrh%Qf~gBpCe6UmWba<h&aotl$Oj`A!n5Ina>*>JMLZaud|hwL6H8c0Z2#xlSh-RCX^LGdS&FKY8OzLxAXP*3c2o_plnmZkm{WuWM#okx9uJD)A5p6<47)=g<w4c+2!N!&C;o(r%m;8wNS%j>qbJQD-^7#jJX>2J<v6tuUnmOv+oGd`LvMBwzRdxvH6fs<!!!x^DWymT`dtnFoA|JfWOvirj4vxCg|S7N7EO{n~7FVc+7BxqV%g+_nxj~XS=xHf**JJ3k#q<%|<kW-yZ;CtG+SYHOOXwrM9BmQJgA7p4abtRtDWK+3$XSiT&YGWWQ%f_X+xYm*v+|L;RV8#^Hk_z;tXW{2`JF??fHB<Cw>mckv^~KN%UaG8bfOL<sL>IO2k0fBggAKGOW#TJqM}zd^?VQsf$FFn9!Ai&}s=Eq!U~PyuJ7&V`oDWeZvZDGfiVs2AlnY!4mVG)*?#%%qIt^%&>SLqKq<K(Jr44~2+UyE>U5h-9ffNJoI$UK?OH7N4KYw=0;=K#$NwuLZ|UhSo1`vPjmji_pG0F*=*{O%qCi*oH>3Ilc9D(x&e1X-zpoWH(5vK0ZY@P}lcFw2qmL80PARhhnNk44h*QoH9@qaBp!^QyLGX-l7$*4w@0CGI;2au|p&QEn}jn^L;7ax8CN#&4LMnd3`mKdFU@64^{J4Hp;Tb8f{U?V-170_1G^gMmTC7+i+yk8-EDM$=F|r4d9&uIN2Q<YSEw_0=@YLdzXll&yeiGsixm0kB9Q}K=LB6bH_x7mI$&G5!#~=T73cbnthJ@0$Xfh1nDFju#C(Yaif%VXjgd+1M+sRA+{NdP>g6yt8lhq>mbyoNb63(6r|kl*53T&5?{H{)I$f9@Js;)BeI23C>5n3MI{uLpceGV?8b0{tt6KC?ixsMv_W`kBnLsqQS7_&x{qDWmVhpT=!nyTr?IOy{=m}2Yz9dUzjne}%I<#7C1h-9&P*-2zuVbdafCb+g5<^sK?FaD2|;REmk>Nr*b=rN2wb2aRc&=(vCK3`c``8?en45ciV;V1qiRHW#-T@9xEh?h1oY&yL`9lmI2X~Cz26V-sS^!SX#v`xL8X39EScm3EAiz85O?(r5~N~*R6)H3J@yESAyV~Gx0w;lpqV5oqZ>4T>OGw@%FBTX_`+bCLk%?U-ZiHPKU9$qkFuzcE{HO7IDDGf?bSxpcRtbmc9gq*AZflDuJqO}%I2l^NRo<FbS4JRsb*z+^`y{pw}{Fgps%qI;1ncKQn?AIu4LkZM_>Em=0BqEcUP*B2!FYJ5V}5d?7ZA59{e)M&g-x{6vP`^a=E=3XZ@VAO8u0w$)T<3h)52j<Xi&&YaVDQ7P9ga%8c=c#3<c}z~b7tRZyymSvli^r6uBh1q(H9V5;aUcOVl#qh}AOlUI9Tp$m1xs1Xp>y&asJ^hfc5Pzku2*@P#C0g;&+Hn$fGF>dGx2=zwv7}h|8q!l5)aFc?kwjD7O;yt9|%)y>~k7FzV{R*73EE;Rf?P8zN{sL(Xcn{u!8POF80vyTIe>Ck&<6g&bn2@eu(X_#{V{+ql9G^}XB59I2r;-d84hqyYNe@<r0W#;ne9YA4wWa@^SS7<jPOY_pE6<IuHz5)!@Rfb%X%BhHk$Z{zp?ZS#Iy-+3dR=9`K>N4L04aHa@g*@Z8;v#?2s4Av!8+47yd1aN<Y%7-NQK}u3dtg5Pb8S6z^e<~N`jxr2fN=<BHkg+tO;SGi7-JM&HARY+YZ!oRk%MqF75dl`T-Hn1(1$1Ot~A5AdG`h&C@TXzM%hY=yalHa4YPwdy?ZGIFH@N%PP9Cz+kBe58%?$0c&iTC>R0f8@P^%kxrBuD1aGbC1_zI)LmIsm`V&e`D9)hV2=7Qxv;hc{2K|iJnVAzxdT#K$Hk+fY3>*JrI3AIIneFCj5~t7*AIq9itc$slRd|SP`In~;?|Y-0U1as7N3#(D4q<!*zUy<6jdgGqKeI<x{5#+3V*XPS4+o$mF7AT9mp)n@Vi@tWJ~zY0kM#K9@Besb8$|XKT?Qna>ckAjxY_mq4H16+-8;m`mA6WideUu&X~n~c!64Bp9r`!SOY+tbdsm{@(-Q1;(J6k<(eZG>Qag(T<2VC(<q-2=>aFFjV766s2LGsrkR3jR$yFTAGgrFe*emPZy~Plc$YbYZ?^zcQ(#FgX7KF{F%F-Y7F<8Rs+arG$-1XnkWZMkEID}*2?rt7mvZXf<sZ)^h)hLH2T}F4*Xje0WANc$Kn5o9sM?vKy#OH9k3XL%>H8!u?b9N&021T9UI3ju#@>Mjg@hg=y2^|aG@n{9=`bG#uSxDaRs8iptRh#ksPi3Y)`cuZa0j&8mt{MN9e7~y(QPl4DI{|Xnm0u#-dXJMsqO06zSnj_jIE~yvCr^0rUPiMadIl~P^>STqIFhEC?X;8@Vd}tlr$nDp#f8re`F*}pVS}IRm!s!DQ3po=AQsAZGs8H{DOapZNrZhYdZZlmPtLh2o~cof<7|`8Kz>iU4ja&p+t2f^}ig6eWi*3DVzZ6*WeYfC%eBc;m#uAQQ+G|9!p4OLK{Mf*PWev{Z2$6n8gc8LS2zkb%OPvss1UZ`8VxO9?JE*jr&=C?>dn#Jo)}+Y(S7o8vz?OpK*Tzp(hXS%U1-AME>HV_WlsIy{aXaxEK~mC#7hoRom+N7lf%-agS!YRMY4b-Gla<eOf*@zIdLE7};cpmhr#t4qf$oKlofA9x!9I!<JTiEP@vV+H`R!6Fq|w*+lN3)23K4P`6iRYN#M&gdSBj4`qcB44kat{(n+?93urt?eZv~K9+%Rl_ps`(WxDc9DWMKYVI37UlQ7fPY2{B2{+a&J~6k{Gl|`(BhJ)VtpdPdb}@qibEab1y9bXjJ_DiRBpb<{ea#x}m*$E{aS?vC;K7Su+t3Ygp8L5z`2Y{*cem7!sV|e9{3~yc$37p)5u4KDxmDIEqW+;WSqXlQ=^-o1Nn}@XZMf1xAw3hyZRj}I&byrTB>{r|veq}3sDgMQbG4$?GW3%cRGq4p{}D8E8>1U;F6)q{yj_I@5?&>UvqSm1IKKc`)Qm!&W0L0D#F12$JRmXr9A($e!PBQ32?V@M<@{41uP6#*b;hmwPw=_Eq_D+b@3L>Oi4_a(U7^7`6=CFo(8g{9<3v?n2U@zVGg6~_5W6Lmfrlc~>$j)joN=B+BL(9*qoD*f0J#XkDdEM%4a`$Z%VDtDS`WGoZ^sFw4nwt(jy<KZC#U`OX=IwrTj_l9>rw=TuH?ly)!e`w9)(2{!*k0#<U-dEU4oYu@gzhL2`sSrd!;F~E@vC*9oU(qI2(3E0_~o^RksP8!@FYsG4F3zTuTU3*P_?XY*X|xG08O39Y_%Z!XO&%at_8La$xuP!Vw$l&Bqu{rWIj~VT32T$KsPTI$6LQ9a0DpZFC1>O{&jso^#U1aIGy)OJcUQMI;&aRp6!~bb~@9LZJngsi7EFP^m8T83-8NrG#Wp0+9N{wn8gm7w8W&PTGaz407YDjaYx{`dqFH^khh;n29uh;d~-N2G7!D<Npdsks?b}Q?j!9BA$p4MG59?oW+_g$amc@AT6S5@Du!ZJ3u#??n@i*JoL<QE#q_QxCvn*=ww6Z>_wzoozyI>m%E+EDuKiV`Myq*CwVs!;<=}SNzRru2rWk_l6i9|0grGjg@l1#=L5xR0aM4v^00ai)ZVA=RQjrXdxNyM36Bg~hz^*5iJTU{IHUs;YCJ8(k8fO)Ru4dHT(=N?rec0b=61Cl3Bm|*92D|sylQ0o=~3n5Bepc`qK$bz)i+FvA6nNsm#-W|MbyOM0x|=jj)z-!4KCH&LCoCZq#ba1D{hk+uq(KxSECf*Aie7<(LA*ZAYg>cS(>q0a>kTAqrOyetoJ=DE{ED4YCJ8;&_$r<9ezC8w=FIe(JTp1@%c(Y=Up~Y4DezPFdu`(({k88fq)exV$+kI?sSaaZGuB07>X+yziJ62;2~M;H5TOhKz2N+xDuC7?>?6^G3xFGDNw|e!^OcQ7FGe2i7v)ePE5|XfzUVfkx376g(D_kh^x?9z3tM+dRX)&AYw02cdqlE@;{f@MtsSr5)@=e1LT%Q+8?7;(x`{{wK5nW{51H`H{-d+{Q;abeR3ECB;w*d>Fx=Mz>e*qe@o>9XiIy^d4@Fw8RLBaNaIY}N^QAie0BdGeiz$s+=BFGgm4m8O{#{rhKlw7{Gb|0Sl6Vp)lireuGsk|-|MX}W3z=NBFL$fYA6kwbcsuPjA2Up^>jMH*hO+uX`c|$PtZS=OaDM+uCU&)KY(#}vBEo%3+0OVdh9gj8s)EO0zxsj@AMVdqQ76}nn@fH_GGR}rYoMPqBt+T16lBrFd`98-0vHoIJ^1Yfd~LO^6_EdMnA?dZ^D00l+ZPVTOPR#FA!`%5AEkB@z5yFk6^uuv))LI6uQcApn2E5fhzW#s$tZ(mxSKT9H`!)g&8lNsF&h?Ycd}fsDOp`Okvsc`7aJE!G8f=;53c+pN2c2H;^HHU9j1!{Fz|oQ7|G%W5L(nOWx+zt#-2%skR<FCn548z~=hi8Ev1$tW{P>xa<tth75-b$v`Kw_YPdN;C7^hLx)PbKNbPUs4luHh*+#+U8SG$1=PeSib`$du$OxAm7kTT3V=93@{Q@B5s0D+IeuIV-^Qt7VtIz5SCS8>&Ix#T>9^OC`Jq@TfM-g8RU|}lg%S55P<`%tF4tr46bA?7+b+HYMoh`qt^&=6ecLYm(&cubbQs20!h0XW?s0Yc4?O^m8%6MU%D9BFWsh^9%H%1ApMxIuQATo!hXN8m{)!F7mu3vkqZN>OlTY>`9#}{9e5E(=tep2e$IIy8<VNco<0U?5aKkk4_f5C77$A`)g!8o93V|@)QmDXT)rde=>VJcy_83=KIoig@O&w_r%#$k}0ox&hz}|4hHIwa8b#uW5bU`}GwZNM&86B`xfI9Gc2-ROyDx@Wdd%P6b%%^<DJOV|@iOPqgXV_Cd&eYp$KMQXq9?-be)7CQaju-aH?mz!^mg>+szR^DRv*_L=WPn&ZeYn=Jef-5kPqhE~1hl5+Yz@tQo;c#(MrAr#JD9VWtHC9V@WMwW|7?1VwbWt~tRBC(oOXL6gj~wpSuKY#nUiFx@=ZbWTHJ_l1=xjx^>hT`%0&s3Itj0Pd6^sm#-Nk~9DN<b^yEA{$nLlvvwDy<)$IcRwObQ8>yX{uIp)i5E5au(V75kasS=~LHRf@bN7z5Xw)r0b*7^&UT?!2GZV@(#m$27~CA2WS;rc7G1mxkax*6l?!jvx0^upK`8&5cPFvkpv0|3@L=j`ngF>q6d9s0vSXXIwFFGy~|W(j$!Nn3}!R17FA8HwPNcei*flZQpvv^>*o^p5iKZW$c?SXt*gVF56!_E*9xHQTy3=?u&rnW&?s44S3F47z<O6)L)ofr_<ga3p_Y>_n_BQCTqeZ!U70^yzk4kmSJJ7({JZLx$u5aae8_4EdgRff0668S}^}z{b65%@@O2N?I3_SO&yVn=g6WQz)Y{)S=}gT&l%f5p!mnnZSRaQrku1S0&}La>aGlgsXfa7*5xA3GsMODlK%PetI#^-6Gz#TMARTNWn~F5qgk}Mi(C~J$eyN?Epb=4MO3X=F)n%u)85Bw|3F%JH!WMm+m4UsP^AwvtqaIs?;s~VX&|X6V~6VaI+TP2Ek5YQp>jtTx=}iW{`5~Ab|KuaWN-?vTlG(lp)Tz8EUOb&L;-eQz0J4Sf*e>d}PA|@C=XyW;8L5Qm6L=Bc*r28HUIwYICI?kYHOa^a0y)$=9vlKTAG;u{5gp*)fIbS=fcfOJgRpTFBnG77UqdLM^H#ZAt9*cyX<S^ALs2h|d6a-l0+0Hmz^XwF$_Qunp-uDq+O9A?z$J|ES}ZE+Q-6<iZh&sJBL;cj)g_jkEs>v@d5JW357m;tA9C9m+L{Y>qPWNd^r!N3(rAoW-WZ7#<lzxn@&^VQ`jRfdEEl=q|MQy*}10B!yO^Qxzm=nhI3w0_xsuDMG-~5Vrwv5wq*8L(KhjGnH(%kk#j4k9y#<_M6~7P><k+rbSuRDk!Mx-Xg>w36SlTy)*KAvr$|~un2-6pe!m7kOF-IXaXRT%Y~F}JW+=Y0;mlS2MT5$Sb{yxn|-+I!->n40h%+`hILi!WxC?=JQ{Y#tK8&6_U`2THtKe1lQoIUlifF$ozJ@Bvo;m;F<EQ88-EW7VPV~?Y1zGRGga5Cl$Kl!4h#?Xkb=;tuY$dfuTGc48xy}b^9bqA?T{jA^rMgvOUXuTIwm75%{m{3he@G77vV$r{QaA-qO!RpSLDk2DAu(?ln85dzR>hSlMdYtB>;z$`H;C8c8x2N@wq>DZ^vGJ7zu17AYzv$z14OJcd12eP_!wkqBl*ZqEezLilV3x1!PcE$rZ8D9gV5e@vx8|<+~C7<y%zE;-Ug8G+a6%mg*IcL0xznD|J&*X{E-BN&Pb{8zSVtu813ad~ZVSfCTz$4Ehp#cNr}4sYSIhkT#tuFD9KJa3Yn}!csWrlubDxf<*=;frivd=;*;#r2q|JI9iAW!WupR$yf}+Ho=12kT2<5KmzJm2}y7%Tgae_aPio7$ML-A^G8BRK2DUve=27<VE_;gg+Oy55#j@e0~(0J3{}e5A2tq{7z#$PalppZA?eIYe}$=o3`9N{iot28)?{jpJwpc|Fi5A5K4`=!Wqm+e;IU{Fd+Q@qyr+G&K1ly+-86*IRK-Zi1!@9H1}a1b9hAT+!T(4rjhJIL(w|WJS4pF+7S;)&d$iP2kMk+5m~=?peszpam)3vE`2X{1tPq<oDV<b`WSIS*?$%a2p_EvBTOGcv)?$%D7$KzZ*5yC;6vFxODQYLJ6iSbdVGf_VjP<R*e2RH(3fgxGWwdm@v~^B7EtL}b0(OE-CAR~{#fJm#^iK9l)T#W;hZe&~9O=^jgzi>a2m{Uoux>HyKQ4Z*r)<`?S?=?n%RiJ4i2GQYw|v%rZlv*9{<%MaP&APB*R2KpqK~Ocr5LTnoIagSq4cg8q*hX=m~^i_sY5v{tkFiy{=3EK`&VqvuX5H&u?Q`Uan|T1D*B}H?N_h#LZ^(>VYDwX3VqH>St-3%kCIM^jhKXJl?qSxnly)*L=T6Q?!A1Xs#Kmr!vUQJ-$O)9E~bLr-V>%Wy#?+G3fInEl||1fuk2DtFUN?Vz-Fc}R<erinKZ7P#$8txdA@6b;Do#dK3NF_nl5PaB#@+jLkmKLMTG)tGj)}7L#-aGP(~U%be$+;I4?-A$W@@CUsnLtJplp$3n&oMd^dCng_F%Kz2#-4Uo5X$ISN1Yt7>X#%vBAfTGE9q9(j4t7)+JV*jm%?kk&WS=|oy+k}nd8CMgn43PqRh|Jt<QdMf!Gy+0IlA~&a(SG39ZZ&=+$i$9D`YdS3-YDAuwrc=@BXq8l6&F!pEVeZvJ;>}bGWInjk@Wk*bRYE@Nrnq#n+sQJI7go5QPss$t{u*#FUpjqTyH?(Tzq%@Eoj`3uLB?!kie{Ri&~R|{)UHS43j)EF3J28HpaOxKZiTvd?yF!H(CA4iQZAShenm~JA^|?dIR#QII)&m4rNc)lzz}l^<rJZ6KEEN7*H=?{l}j_?a2z8eZsv|AX+}LVqADjQrWR-hstKe?OjBl}uiCiN)9|jq-h#f$Sbc`neorIJ6@&6Q{<E|zKL0;<bm^E&xA++?q$(s<hGHa*i4K|QPsN-SGy{_vwsPrL?$bh<XJf%9vs6G)Fi@1!AR+nin7ZoM=}RXR@3<p0R$r3_x;#sjShQ0*X6J;p1KD+WLTRlHUJ;Y};;c}UMs334TrRGz#VNtZnX!YzC2?@DMsR?SGmhoOsT^DEQB39E@NWl)=HSpHI81Lj)5o$jS5#wpb7g_R`B!Uhx3v%xasFm)=#K*e(gS!{ZuW1!o?mNAI!TPq_fM9&CnQ^zOh)D}YT3-Up?D+jd3v%L_4j5zb_~RTFqp|9=3}}kpT@fxxfX#Xk&@Wcy|;}q8`x<kH`2@$H{Hy8w=;SZOWxY#qhcP?Czx#eJe^R!rS3gtyze_w@A4%k<+Kw*jLMA@j#2*Q5|e&8wXC=Ak`#7-Zm$s%BrNVs#=^41$sOGzCiij>PS~S-TnT$A`#rT%y;6C;%!P#fYU0xNd~az>iwc)t-+V}`8(`m~(>aU(`t+T2aONsnN&8PW(Ikx0PT4;z6JtV*_D`#Abbh~=RCbzgJyw+}&&{Gmw5V85_t}vx{K7Mgb>xhuafOoK?W;Tu<NF5#;PKd_^95scNMC%_{YCmDj8}cEWwaB{j~2$aO*`R#@6Tf`JN#H#A0-fS#T@EWg!EO{?K^#_!dSJ8)F+Iek-EI%geAucdhxLLNJ!>AOUYvKfFFRhxi*`LVldMqc_bxAe+wynDq7ynXM`tz#f3%fjDj#+v8YUp#)og>jS`ehy<*l#zxLP19*#a~Ps$O)F#8n-F`qX!O^&enEjN`xb%}(>C+B7;MG^zzYLauxp3-@hQx#QAh$Z7y9!?0Y#KTJv(B|4P++aQ@jLaT@#|lp1B_cyas;98x+wdNar`&M$#A0YWyp6(+9m5VV(pfQgvk8XU^Wl*KjPRev`RH@M9w|YTT+QuhG?#O=$;7+?UHsuu(HXyE+t|3&MEc3}mnX#s$+;v;;-x4RkkNb#=#0K2lc(;1=>aUz^0@Z6%NO%SlB28P);5yub4whaSTfd${^$vX?3m0@f12;zHk^`1HAQi4xSby17{MfZD?QHUv4t>1cqpLcmM$0OAGxTR<A_wE8WL#}8I3lrM2||m=03Jf^SHQuA##yMn-*a%NpvxCcSO3}iG*?~oH2U;Ki2&CVYeKF)WQknWH$;~@v<-&4DCvLhnVgnDSnBG#7n#dl6Bx|VJ0BgRwY0YRn)rI2*k3kk;VeCGDpHpI#mC>!_7F09jQZx->>FqZEh^lU!uJPy`#`W`6KsWd<2ZFe~%H!9gRwe<a@TVqJUHrso7$&h(Ih+i1t9?$|XRlEa()F6IG;(9$mEP;!a2-5C8zEbOveEmxQrU*bgVZZ~k-?o!Gz;iEedo%;0r1I@z0TJBu%uO+Gb#Vx-gR?0u$^d`~sirFcCFSQ_byNK$htnv4r(e=;PK5s5@Bg4kqoS%kzpSGoHxziueI?|I{RI3CZWeRIW`Y&71`g-t==erTn(T#m&)3Xi9fnS|M9SzMlS+a~6`|E4)}*=AI2*EZkUs>^YQ!~|V8!w#JBc_<;SGhixVdGK(7Jb1WBljEpHI1leK(&zs+%&2j9Gr8`35I|#5s%hd**!8f7g1uApcJ+NsQJt7bq>Jkd>9UzHR>oOpt}~F!EM@}?xR(ix0h6=1x<D7ma?yKfj>#os)(}BrRR{uoLYE0Qav&`)?QKlz=-}X}tP%I~`LK0eD057?NTX*7pna&MSK29>0RRB>0K-5492yZwB=UGX7)z2Mkdz;U!U~j%Pes%)9Zym?#7IUGqmV%|05BlHAOHXe#NugVl_zC<V+DM4f>k}G9(Fw%)TCJgwj1m<#2-OD!1{O9V-2MoLNoeK3pHcK=N!64OaSH1UE{o-n&vbI7qWG@$zXM|?w$|4xg(B7HQN)Tf)^mgUOke$DjH<ao+J7y3hIH+5aovaX}75@*N=jNR%3rVwQ<lreX|rbR+!77(v_eV#R7Em)J^u9m(oULV3?0|4+vyLuraCvXjqbc6^ievdo*vXyB$Nk@qIRT;Znd62&?$@bKLj5fYg{OeMd5(a{zdX9pbt)w_*kQ=(<mARe?%FBt8n6OjH@q><l}O;uU0pMQIR-aF2AxU9Rz%6=&5O;FoJ{w(MA!d-e&#igz8BX1~B>GPt;LP^;^}_`&SITLQa$gVrdSG^w~>nh+UTLJ!IeMiIb#D+~3vI%^pN7P=>qqIHx5N89-r*5O>Dwxx0q%Vig>Sj<lN9tHJ{A7M_Z89nhn#?{p9N$lSX<7&W6G-mJkND7k_F@yi(UfNmE(nNS5O*OUpwjh;E!1H(?lD|(9iUGwzpgZ^t<NCgSG9j=p$t~yy*3J6p?}Frg3#C#%s9QpOa$a{qw$oi)1U~=H-v}>;Uu5*$$f^Jx0Qr#qDZT49f#TSD>QrtY(v!-hK>dK`N@^^@JDmwJ#B0u9pWTuFRr(C|V77p^oewW_G0V7(SI*w9lI@$6!Cl9C^p-niV7S;+qrYMsFcEgg&4j7cX5Lai-LTeVdU+hqumtg`;EoBK@2v>Pw;jy%$y4Eotb0fM1L2FxI-)aJS=GBLd+!=0!aMWyFZ5e1e1T$R)v*FK9|{<nl3Srxc9F<=WSH&aT}|uiUyz?^&(AaV_rBh~>Hu2sNo3(Z&t)5TJmr8RPfo;4PsqQb<n!Vp;q6a)V~l^Z{D4k4->&f(AMSqD;D^uPSMSuwEd=>~0pvn888>|vBdZUBe^`~i6*UcJVHSAiP=^H+YyN`!?{-I@$(Ii%!_s~b`V~Wfkvf9q#qQ}690wQ<Qo;xQx?>S+2Pr(c;e-y%p3W?9Kb}JqIG~9Z<Y00ao#!-cXwL#8%-Nb7z~xh~{`&Ui-`GfSA}GQ1XzZZBwGj02eNowMiHu&9R~0OC6A8{9;4QC!7cHN7T?qT_6OJG-5`86{$af5nV0bGxs;w}wZjd@v<6%GCWge|+W~NmU)c}WMRpHNa1L|ixPpiU>s8-D`YgP0f(O1`6RprtyeA(Y*N&tuay=GZ;06=1rv7a1k_2AXZFoqf;n_k{x9wZHSDHuKyK#H_rnaK*<mrcoO*P>QHyqQSoC6Slq<l5zIE`>dfn8J_nff88@rZ8d@S}h1|R~ZvyvcP&N2}l>lh)h`vkvi?3<gcfHI0ck{a}t9e*ofp5jiH3TOzWo}=Gf2Huvm?HtcOw(%B8EKGfStb3Q$#$Lg6op({C<C6_4yA8)`_QmdT-^DHr>yJP#SU4b(aDooyB6AEfLjyuT`wD*)`js(emdLQLF>wbk=O0d~1z4LUqY0>_OTHJQ}zdRV#{)ak2+;=1F+QE}*%W_3L~fM|&|)flM00YzelicP^8epxIO&s>FeC{Nf5I~Q!FAs{{GS=>K?D0)G*WXY<Wvs_UGCzc`22G+P0YVz8PyWgu{n&;R9d|x{S@ctaGi0Zz1YXM7W6H!(0EYIW~q_rL57P5D{ICO`0;U4S5C#(B>ed4mlEjY>C_CggOaBP(7NFja?7obbjPikI1xr|@9XRhxwsdYM5aWrEIMLZ``!*S8!ei@E?IZWCjfnRHFm~(A+qmO^8@|}W|NXtsQ|1g|M(iWRTOTMxguwyJvRRoFT)e9Ld@>Rbs@cEi+rEmZld<&D^Mnt8>%IxnEL4@23+rb*2y25Svt9%oysFeaNHXKgNNIN1qU9&~1IwiLggyHxG#*1h^5T(e{R!|~oDS~ZKTk@X5_;h@#%=>4-hwnbNM0n-kFK!?r&6cyHBzgeju_bOPpCU(H+*^;(P=6eF*_$wl$>Q~g)a<EO5^<#b!A<<mViIHE@S<R|aBe8X#0?SN7j0m`d3bRl&7W99?f*JxPKwZWMVYPPLucBB1p^O2+(MYA(6b29XdRVq&T_>_j;^W&7-$uC{C;c%<$zRSq$~bp*z|f~rbbFtOdcz=yX@Cf+Ge<+gt5_j@tPHmJ;+0!4uto)W$LML6AXaxkvaKZ9s#^xFT=luLAFKm%QPxMm&1u^P+{6vbGAM-vcr*ks`M|=N=c%X&d^+R!Q9G-{G=A2iR-z{%7`@_Xo-1bE!WdZ!8f-MP|Hv)si(lf&79{q{-gIGT@$g4SypX|x_nh^60+yBo(VKI5>KD8D@WySr3tn{%31e#Sg(sR)4;xs+a_e-2Av6eu_0+ri94QdVS%>e;QqUI*Dv3oO*y!^&s}T@Xuw=8#jKsa@UOL#$fjzgLtJzJVvq%p9ipxmdk)@@Y~BeYz`6q6K5F!8JEqkJYr&E#)6?D-`*nw}@bqOo>@M7P+;o>$SZrREpsI=X_R3ND<6>B%*c(p=OX3=H?|Z}tLHohz98w@Jx!X4RX_^d$a7&m4TSjEPi_>@yo=2dqbkyCwfx=*k8W_cDZ=>GeW>2l3Y!!<VleGbhz0URrJU3!**8~3V@^?2@16WpEl=v8z7d6hpbsv{hgXcK4Hz}IG+C`}0ANq)TZr;f33_>l2$l*8_L&-VSs9nYs^q)Q?aEY}k1mo2sP}v^F1WFYu%c<kCnzR;b`%iW~IdP*&^?VAR>qeN9Y}<Wt{kHQAx|I^-2$(R&uU7)vTQH)2@`DOpN@`G4m%OAqRZCo=6n$mVTs)ZrZ?E9ID~to##7*3>7N6P~7J6pS4Qa1zuj6JkqYzBmGpVXZt=vFSM1UA|K9CbG#G^`*1pL*{7C%YN_r*6b(;jn#Y{B9}@on}Y1OlJ1B%Ar@_b}HpHh_EAggc!VYhI+vjzzXNps?%oFD9-AlW++7p(1pvnK9^FEolu#9h{EGZY|fR(mwA|(@cuDSBp6-*I{N}dXl0s=limA6xKQnCI(A~Ha;td5oIw#Ye}A|EXG1Ml&pu3;R(ztjerNWD8HN6aSq-}z;5-{D-^462@0my$NNd@pXSccD32~{6gtCb&Q{2bftxzBo|n2g8=zO^Q9g-sn}>rssubV^U~`fXA+5?u?i)r<l}rTz0xoTqOAN9wS`3(`4|pfi&|#~OY)^$MJ5(Y+xi%oY_7{{OSC0~A@Cn#aL))m24gM<EURGp=7U7t!Ya~|gVt4sF;B(S&s-`T60K|Yc#63Op)(fKxG!4Xsl29G7O68=RIlc^aATxR(ix=AoiI^nawI{;b@_QJV!)U2&16|CoRN=nx7J&Fl6ZLg+GkTX~<z9c%<R7%98HpN?Ltk7pOw8&Ts13H2$n%$B61>h|G;@l1i9lr<tnL$#W0txz;$16Hcu}CVD{QifH|_#Q8amW-xc<%CJTL)p?Bh&Y&~{3t0v*vY5_CuZ9iyPL#i5)7mxG>b{Muc|h$4I6v;rhdkBd}M&`dTS#EKA!7{jAm#&E)=hstIaw;m^R`%@m&<>8Q6OI=6*nAr2DtZra)Paq@X&I+M@s)j?!(99Z@IIHC{9BCZB4YXE4=c0fl>}ZobB!E39d=_~JwMsSuRHYe|o>cP(kv}*<DC4MfT@uib@)E;omr=j|`B%%Tw<u(7V$w4O9c2(BILQ5C;pp#CD+ZYD+3oOxS8_S;xH_Jd3NCLTUy_$Ce-9|XPHDDNMKU`QkB2)&n#jbRwpo2864lNKx(*M!A{VwBfH-JcRcSw+ly_@8$S1XY5gbbA)&T&%d1@f|rnvo)YL?VX9d3)igd4ZI)*nSsfW2@kEk}w6A?(wSDceNcq=@JpIdD{X*(TP+1#5HnjfIXj8eP8<k}&2?h-_}-$?uVFYB+<;AK%1B<zao{v<_h=8y!Y&5L<jB3~G2@w2%`#Z~Zjwx+}{nYqjo@5b)?`MeQ;qjuy_)bcJHQ)IdK})9S~4jl)3E3UTopL->w;%kl|Nn~y1U*6(y->bSQ6ADm<wve3>u;Rn!Vk)tJ8l*gj96Wl*rp9zqUe+v0o8&Zu24H6`_Gq(t>mHNDvNyiXB&1rm0Z6VHbC};r_@B`!~e2h!jQ2n3oCmt00ce}Mud#3}qDV$h2X|dcgUVaEsit$5#EK?WH>t^?-X;+K_((DHR`DN+|11n7XIF|wez-TAP(^=9`*4E`3CPQzG!BsocR1_!&T=hY$(?;mPk>=tWF=nCddC;qr8w$L05+?V<v22PwPsL>}b-Ydv{SSwui9v_o){HiiSm5@E@X(Ua6AMM)6BvM3<F45Nx+lqF|MQWg6dBgjlG8hr_CEumK%g<;oA{Ym{_`N!1<0qiE!XcWU+37-UrYk@bw7P&>Q)!2krWHCl2>d;?!cxjvuun;X>}0PE*I=A{jpFl?@%@%1>=3$%4>gdX5b04r~M??P<qHkJ)3V2@;!KF+d$ETp*#r)X$?d`kl`2*zIzedovLfh&=Y^h>ftuj-)v_y#YVWd8m^~saL(9w&%sy18jwV%OnqjJj6iuAP11ZgrsT%gY-_U*`U#?IQ9^O;6RMh}#pFCo+lhT?6D!v@8|fu~k)u?@AsnrEcQ;IEv)}0*fccj_&Ye6WhxltBPqN+cK)DQTrYD)KrZ<-rHG-GX=P!|(d?L^ZDS_8Y<au5K`Tn3qf)Ugnon8<K<S3+z+?7T1{^My9Ck{(u*B+q-es}4+OJkVVBSIsfO+BT7n7Q=)dI&bGref7=l3GlL)V{*r32Zr)^iR^mUu)tp*88wdW}YetE0n+;_Tfsh37I^4PGs_Qi~E$RS=lpl$0zie@%brLawf>M&72wXnC445^(=EvN{|7Dcqmv{S+MRbz|b#3$}BG1x-xU5Wi+$BPxskO4<9o{Heo3@pH-&%`{5cwHYxw|c@V+w4b#u%1QMZ?9)SIY%S@XbA;Q;-dvWp#^)L#}9ke5fMW|xSGiW4PYM04BARYk<Q;>2FcFu0a&H9gr@PzsGw~A0`#5=+E0bhn_ch6dkV&RS0O)X30@^Esn$uFlg6H~!L49eMH?3ue@4HCu9>!NBOnG?tf8*2vlBGBVo?@h<+VAIiN0#@R%9Y(|ennMXMe%V=N$kL?LHA;d(Axb>J%c4yfcDx}L#-y)0#5nYlK;(XE+w7H&3E5Xr(6WE<3jkjIZ66IaiU<i|>d4aHJ%|EkhYQdpC1no*lbJY!A;yaq-~=u`;7@Q?x<oQ8{{u}lJb~o3ueWF}%4Ju$49a4&1^JbiJlZEARx*e>qHq1MN%+1z6T}rs&l-u74A3GSCBNW>hFAqJAFz3UKO*jM{Xf~JxK9_@%0U2xJuQeeq-A$t<u79#8~xgdwC7W~M+iDh5%hw2s<+AXEVXEM3#$_Y?K{!3=%1zNAQZ%S(p0Psp@=|6)>?*V&F7{ls+)D*1>2I~>rH;WkOv|UgE(Roj{(t~_8JFTEgb>uB&liffsLoA*U6jD(lZvkdkfV>&HSWx3k)QJV=TK2(7;$h5%~V30`0QZf*Nh@P}7nyWEKi!B+D)s;dNVH!5Hr-|9KmG@S>@D5FPoq-74Uq-)VChf-*f=*+nRx|6eT`%w)p`s|xyGXi6-W($D-s?A7O^8c4FCW`8owjFP@#Lcf}oJhLbp@1E_McVpiOuFTiUTV^sqL6^JVnb<O+wjVD<=?Yk|P|CCy`e{UsP+|8W_pBx@d-Vf1p;Jx74MRdjbC;`-c1F>ra1e-17kH&&IsijT>d6l0$7uZ@ywA0;B|U@-bf)DmG|BQ*G>%|(3{y6PX(TlfTy4*ggu*nOXPXEBAOY?HO8qB!h~a*&t+Cs;B4?{&prfK!e}`Id1&2}Jo2sgOU|~DHlr#`d_800MpQ33rMgRw#;d*V@KGFt<h(mxu1^nn&%PA1e6^>N^X~X2%UJ9o<owG4hNE=kchz!~@2(m9<e5&0P0Pje^JV|f%>j}o*%_kDvXnVVd`<8S0<u+`~yXkMS;{6X_N~=>-5?}&8-HMarK!<<@@z60_FjI1MsZq-qPGb?nV_<a7T2-YriBBc$QPSl@V`a$4JqB{191g1Y2#-9|dg)|clM%ta22Gy(Eda<-xbj=mb<QYkcwc|qxk{3dYvgU|yhCr5#r}^0E1<CkpYYP!K^V=xt0<?Ppt-&HzE1~d*ZX;?2@0!>UBz;}58~Tf>c)fd#!lCprOiFFk$yjf-zp>kXOt@BKXn8sgEKf_?Eel9&bt_%py>@WN=jD!3};flxNb3aG{#8~j;aAp)Ap30WGl=B+vQPrX6z~Fw4gMHNcZ3P;#?cYk=PSiQh&H$II`^atsP{1StQ+PW6)m!4;wgZ)G%1Wknk3RytI66VJ%`=28f6oYnL61uK8_cmG|pL=QV_8{Bd7HiQOZX-y2mfa^+t~FfEwCw6CoL?|ak>*4P;EfLS<1wYG_P(_!oI2g5HsgH=G1>u}Y}>fEi><#bp8*rG?J5wo(Ejn<;ZTjK?nI}h@pHB)$_Lr~Po^z`R#7+a#L@V>4F_-(m(gOvQTi*Qv3HNthzEj)zS?KhMPSKV%~l18lLL!vUtULqxZpDTEDz^?O)NQQ9SGzQyE!otj3K8R;0Ot!23c+?;rD+)9UAcRf;!~_1ixQfMkrp5eDr<*qCXm4%6ccone{CRTA(1SsAG&qw&txJB2qt-u#Z@Rw}{@`XM&dfZxwlz$T@V}o7CnNG68w2-x5SKjTt+zMq35ztN^g@JZhAMlkxHOVJ=ZnwQcGdsB&p#V=)=LWtuKt}!3nsJkEwq-{DL4zzWqggr(^5G#sQlU?occ!0H<zq={6b+gPA!l_bfs=c68lWFLfhg|X$}#Yh`8mKF;cbQ4%7d^Iwna0v4qB|9bu%S08}Pyj1?B%?rOL{X!=>e$I#U>>=8Mt&5lDWN6#RTRP{~&gh|41@Nv%O90^Rm82Yap9LCJn5Cq!2U&PHK$*{mC-7xx@05cdd)gT1$wnM1b;c_D?4?akc?HYs1j#*S58zO^k$NyzozB>{L)&wN{IkI}XiLa9(Z5a-ZU@mlcl$m@U*h0KM5_}gmO?KYpb%y?8A49Y7uD<^(rkyd|r?JH~wa@MQvT)3OP4CF^lmLV^c)d#4&Vf=tDnI<VrMo(l<~;4>M*uI~DWm2$v)2C)4MO^ny|<CIctxlLCSuTii#5SqVMJ2W2X^zo1t7ij75kWlfZ1dNM3U6aVJ6;kqX+BYy}$zG;ru+i6sDzgUP5hd02*$|q{i@GD9Z76C+OWS-;v)FD%uB6r>h(B&K(vsN(j#?qgK#J?)`#Xk29bF1!7Cns%yQfjxxNwMm@h=5Ln?6-tM?lgv*Sy=2S=<zgRtVEw=yRddI(}ZEm$}VS68jZ7BRTK*GIQ!Ir$Kb1BkQE+QdrVExP%S91_KU^bz=m5LZ1OMC@n0V09S1!A>mw@wNQ9Z?ShWX@Qt`rFWP_rTUeFDKO3?i=oN_5cj(n0;J@qYHWT2n{4z9!60cEX+pTa8z6|dx#4k&)a~;h05FXt2nURuht+!g)4f(T**IgA)~p)M{p~Q*U<%;8CLoO{`LqeAh?d+R0@A_L2kX=IPJj*Wc87NVens+OMVOxsq<PHe;Kh>aaER71PqU*Rt7*1xxoa3XCp*OCZ-R}=mOIkTriC(90XMmqABJG(0ajc!)}WH@;3<GYC71Z)(fjW@<L#NJmMOhZO~oZTh->_$GejCBE06xx22RCf&mV~sl^94>AKK2<Y*p^&^7|&<_>5UT>TWe|Mz-!2&DR&Cq--#tS7K@PY?;Gl)9lGDm`-PW&3-7SJbfBl!|1&wl44@th{*|Q8O!Thz+(L;<81yLVFZQSn{1r_ImVFAput0l9IZtQq|z3-E_MMcmnq->CoQ|0ic2lG9D6PzFTh`NsiN{ha6deh3qDci;fiQT)zU>t3!gY4F}OOB+bj7#E(BxLjjVPYW#?7ek>P*KVTbrqz!Xqq~%HK(^$D3YW8NFG@_eA&d@@5P(BG8okB!YN>SR!X`F-?<NtHf%}aAX1kGcis6I<|n6wk3CYv@<g6^K#;;p3OHJLyItnXo5L%h8=1EZJ?rOiOvs!&1OCB=lGF~LsmIRzDgndq0cwRnPjkVp!+{r|TPsgOX3F&-|#1)jW+cbXs~Be)ahB{(l1ubO^J1s;t~s7O!}14cvnuFmGd)3^(cxRpjVH@Cu#CXso~(hL)DVY$WXyafre*(L~}@s9pS5snmq26#&o87VBieVC*P)mqfrCL}9|^r0MZvF`+{<<1+KutI_^a5X*C>F|6H<ZT#?qIiMhQJ=(1Ore1Q=A>KQ7ANT2dPaYz2OQJ8X^k7*AtoN(K`B%`3RCHDoU2DfVG<%fh$TA8s}mH`U$64eAwr--Kq)=KDy&F<iA9)}8D1=Cru#yWawew5^yBM7v~()qFW7I08v=~DQ21>jncAFivon%RnnjKQ8MOr^>a%c}<<$J2C$8aw>*iv2+77-g8}5=G1%u!01cGpmdLy{*#PLJW!)YsvJNtpGa7vXSAM?SL>%&5@14&uOQJv<%$|PLNi<zP8O<K!AU??Fy@k4}eo3v>;du?jaowRBQlIXozevs2*yEvq#S`3jy0Kn=J4`SBH5x=f|IG;EQJPRhi;(*HN3rpU}XyR*w{wG9Qg;r0<eWWtq3X22jMjGE#j}~ErHUxfMOFN16IXB`?NBmK$G5vYzkLA^XE||Qh#!>QUkX0dOaU4;4!8{a#U4r8Bn#g`S_8<p1$o5-z%*g~>qfvwz#f_$V&0OrUdTNetXgJZQk{ommp%}S}H5fv0;Sy)QulZ73CA^e_uSApsXR_{!*v5gL^P;&ycwumr+`13Xu|5&kfQ-|ycuxz^6Ydq@oht&*j;>f~HGT^?ENRBx?SE`@1Dz*%LDM#nQV$HD;l`PzkuhP+2jM{u(>->TEn+!h(xg_~#R3>70R`N7;Mf+dOytaSGW|ey?O@T@pJ~5TubnGnSyZkt#(D1kcRvYe7YAwnb=!=dR9V?3i?INHS;n{ElZ64A^uL^g+4D+b1DW2p-YcSLZfuu=C!^>@T$E}SZjbuD#Hs@={;16_tgGVE$QktAl{Lf=k2A~lNjAJ~JO0MIo>mtC?tp5Xl)k1LG3qe69R$~Dh9Pw8wTAF^x3kbfS6G4JM2T!TW##9p1$(wL=0a>)#YXH2Ya@3N6=PTRRfD&Mmp4k+06tXbLWcjGNru-v@V*7LPzlknCrOQ;@9BxcmtyH0Il4SDMoqRAYAN?(x@(IwX1Yi6pu}uJ@BGP2pmnjdl1Mbg?Bbme1nuonkue_c+7eOZYzche(R?$TSjrMgd_a4l`RS*2a9TK+*oZkjb+~M#Wg3bgW$?(hs2t9n1R9<}f5UNdJaZ1@tdDP=P-Y>KfO!N7Kf4hc{70F11+v-|+%UEw7wvORjUil8!BI97-;xASPpUvT>y`i{|Cw@%R0=5BNF=Me@5*asECA-7HN>HK!^+;H!^BM5<!I`w2D2c4B=#LF)gsB(^%*fRl<j+`z)l`l0kdmqfIJ$%)_xg<YxH&$K<YWjYR}bvMx&471aa}Tb2)V>s%$C9OpZPY6%`K%_;!RfY8V4l?8c-cuvF-P6fNZhWFY~Czd-V!D#4!ps1jeR=_^@*(cAy&`bR&Zke&J<vKvl<Kgw_`I>NP%!*gCXlZ+9L`=r=)d#!AiH8MWYUhYFdmyk=Pa|XxZXQ-%zdLngw0)}BW5Zlz|I&}Tc%}zUwhaR&%(cm<fs;F#%3Qb&d7g!EZiw>=MJ*1Nl+i?`}yptIva&U0(s>*3>5Q=Q0bX%l$a>F)xR4zv*3Sk>n2czG?7U)9~71VlzLe6J<?cih(bPBFV#^<5K-|7py_hbgG4S@GpRM#%#uLxRGHs*J2V$WLkA+62=NBjK5PYXVsO^JrrFjX@CdtFA%!{pLy@&9-{XhbmX0kBSd!Hq;4{LIj%n}ukfW$Ca9?Z7nU(1sO6BVi`l(3a-?3`q0RkrvwF-*sr?`kYOd@o(>m0=(>#BMxx;u4bLg;h+>oNW=J^GPe(Ao&W3pgjqo~hNlS0DX!L}Gnf>|uD2Kut|}1>RSxt)*FIck*H{3^7HvTHJ<!i-DXFH8R=A^Pl=X@7*Hx4~Nx`ueNiPYjP`DahPj2>TPPAc~ipvAob8M*Tyiw$OJ~!V&O_<rf%0b*9_iwBRwFAXc3=3)lBOb<SbdQg`=9$gd++xx;`AZiCfJh!33Uf$Je|A(H^eqO14(U*ZQ@dpa4rGDvPhIUB>va366s31TtMX$nK(w?d4tR-bL01Ytd#?=?C3=%{ruH<;rFMvTCVV$&D;+YZEPnDf(|LGg9A|rp+Dn=Ys%)&WZF{P7T9QD(&{%cBr|gBRcgem-N7g<dB`GkX=(^jFH!1cJHoqrK^1`^dDrmTQmkTEvtEd|Y%@%Dn@6S5jv`Oq5UQw0d)ngfHsM*~dt@jl@ooy80=0(Yj=>EFq_@-Yh@31!=L|JO;A|@RorUl-rWT+q1N*ld^fXX~ayB5v5E>$2+=}JP;;3UgPFWFq}QejTo)(tk)X>;_#K=m+l9nUAwPg>IZ8JV1G@RYig^j_JxitppFud4TYRqb$Vy9nN*Uz_At6C7LeB3OoE52})V*Iq<u_03~VYxxt-zN6T;O1;yY7oU}0N~lla&2CgaDTtcSqb0cGM%iFKo$ss)*}j!%>rVZup$h{WQ{dhBP)Y_jENW*NRTYE%PEx+hFvK3(zT)~{ay0bvMJ>P6MT3A+62^8%J&;ZR4kH41=SN7)9)S7J*+t40_7bX~vjml|fq#52#II$gLUMe@nk)+2GX#h`CE`9YGUyH7Deb?-l%EL_P0lFvC<lnC_WVK%#`qnV7kFIuC~gLAk_mXdbjuOc2+D+U+SD3?>A7i{VO3!?nz?eqR;zx!7c9bq>o2I5!7v9{1#Nvyvu7}h0)A+z_viy7Wo_~#E(o|F;D-?ar#umhv@G_J<;9Aybw`n=S~Owk75<!7jA!;~GeZD~A)i3W0M2E}Mcr^{`~+QoHQDYLWf0jtPalO6JVrp2;uSq-(j^Pj*T#O>=@KrJi>B+AlLwz3YogxvL&=eCX?+VHla}f4x6?BwS3<O5a<31Hk*DzhU_jr%rPDQt|5U}1d2gf!cM7GgGYFsrMS>|3us9MZdUHpBBOcidg7=ySpF3w*E2&UYU%fRP_%4f@Ex&dNWES|6ihfp!;GSs}*pcT`&LiB~ca^oq-(JY&ogKw*mmYG~1|{ScB0X3B={52lAfKEw;?k&<Xda2|L^%9gHmgY}Z)G7AnyNg!<PD7NCp3BB#07ob<|)3F(%nx>DEz~q{y#zzQMwD}c^h4v>t09EP`e_vfDR{oy~1v0G&I!+>b3D<QUsVOa0&rtO_M(5-c$IViplfV_D<Ip0dIeH9|!55Bv0mF&o2|hDj^y%T&tr)#_G@c>%Zett<}RMe|!x3b1wtYKx|*=Ny)a6sBl>yLkN|c96BzmGuk$X2F?v0k|Vn(>wOK%M!<HCva*mvo;R_5g+M3TVCk=f0(6W=1@bE{*|?xLEfKT@+FBiMKB_(?L~pf?b(5iiz#>~{X0Gma0}O4spe;W>+t`QGa}UPeQ!=_ZHE{rHm57EOZyUy|{z1@^Ae}`V=dEfcVI@(f_Q_HfR^omqhLzB7NNYJHR?;`zIn$e;QX`))X7_05^>_v^<?qh3oqOzL#N&3R_aGjZBWirn4^9wgtx)`E*vff}v&m+%?_-4)CO-M4Gy)*8fl6l1I$fgCdEv)j90(nQk`p*^u(-b=e*=PKoIO7tDW{=WIr%0}#P&=6cAX6+rCPPKLG<jYFN{3YhSdb-x7(+B_z>9GS2yG{=wH4m*G3z@ZBVPKdw;V{fKjCdpo21xeUTgseB@fyLAO!Dq>QJPBK3fs(AgI|DI`BfA$iVo{f~4wF1i#AzMzm8VOhZy9naJg$RewTkq90m0g5)#6&xgpYcti4WrQ~j=yPA2ZGt=^p1@nnCAhP};?iW;xsbTk=z0Y{PcgFD^Si4+%fzJs`U%=^Wf{G=zU3TFp4jBfbVc};wXNiPHHpkw8FxwOo9=e((}Z_|X6;>CQ^|=)H`;ieBqgG<9Z1Ik7@mKBJPIZ}XM=3h7G55-);|@sp45S%7F7E5d0ipz7Bh8WnhZKODtk=o4hNtXsmH*gXI6R!zMn0Ew%abw>0&VK1Y!k-=#*FobTs~QQ9720C`h(NWdrDJ3IO)o-xidwp(GnNiUeUVePc%Uw$0WHy@5?<A&+9e#NL19xRWlbtBT%fuwf4!8aANoEzg=lDjJ<m+Z3))aMgxPML<?PpPCOMtel)*yqKnk(l~zjQL_F!QqJG@7Z_m=a6f$4kb<*MR`ObU_LO?eTm=Db-nwVe{$rWjn^3x?qJwBStL9^m@}rn5nvNqxv+m|OXXUf*Na9i-<?+x}wbRqozg+>0o*<p@V)JJ)pkwC#{gdUUIdYJt-mL>_p_p@1{Dg7STRtlDv!Jr*@@qF0FI~p=#MiDr?E(mJvl{3SB{H1kQZV+l&~DJ)phTueG3h}6c%$jre<XTF`iuRFZwu(KlRSH(Ne{=*;Tbtl?PN6q)i(m-30RzV044~Ai$#9{3{H!1gu|O+gp6mwe6RP~|C5aecmMP1=P6cTBCm)qVyLwegCX2fC9ISKkYsY^+bV?=o#!^l6pkuDM?){?o+G?d;&Nq)kTkvjODQ%u8ffZ8Vl8a4fUGu@0}YD?lk|c_zk6Z<aE3pr`tSk@nJp&zP+maA7E;+%WLI<p?Y229YSARgcPGo0GK#!8frur=?}ZSAi=$;%O@!jI#DNf&i1xH9fr2w+*)jeiFa1>~IJ~um1dHNDCHzT7_8^p8x>0*_?%pR(RAmyIclzh0z!YN2U7^>B!}t|A@SLd43sXLSA|~55-NE6{M_EF_vASxYFLr8zh1M4eY6zqdOV9Iy*M9SgGrvh>3dmo{5ZNOKWKp^KOeo>h>vYIj8scEOl9ZZ5daNK(-tc?e2zG2Kk~4edfS6}V;-V+^9ZE{WkvdF1)-RFqTIzvJ*t&wHGiV|EXC|wg+997!7{<Od9cV_fTIZtSpl9H3oPdXTJl4Ojgu%Sg;-lWjWdLLE?_Yk;gRYbu6>%5EF^B$kcDrvNV^F6+Ba5k_CM8qrwUZcwEz+EeZe_U{WkgAj-+V31u5LV5f<bYklY9pjx@yxL;#Bi=$}!ypO0jLA)L;{l_^x1!LR8~~BC0F<LSROk6x!;aO)t0zzJ{4>ljk~Co@A2@b5QJOQvgR4ugiTdZ8#S7Bc8Vo=bh}n#idjNT_?%Nq8jX@Z)QdoOY=GpDOm<-w94xp>>{^Zu%)6W;{`=OJ2XIgNC6=`KAj!DXt_rlH!8rO`+tK>VQVpT#oFxo!{CQbSeY`8jH3^_{!tLpk-u2j=6A<Hfs;VY5b}8^*o9bixaaLCF6!9)(82HU=V|<k-IqA^VSW1A_oFqh7-4E0v+#rR9+$4rY6u;{cb8{&@utII#^nHGi$~KaNFNHxZns42VeGa^pP{3GApqo&=QKTL%UP+8t2%!f<W81W6+3JK{J(DN7K3UhoE<xi3yxkes`#};3YcHwJuJVOZn4<aq<6wqEgPWI>-AeEJjI&C1j?5@(Cfli+^KhglqMC_F&1gcq*%@Kq>->qa$fxEUW`RNW*(JGR+(PnwGhy&Tk<GjERPFh>tRsXV%!`b3$_u#sbU3!_BNn#w-tWqO~GHQqHiW(V04?vhVjt?5INp38x-&OV5W>8+@!v7E(8}dqxM<Lec&G~>{4(;>{G;vw*ivLUO?_Yaxx-M)7`V~``($8r@{cytpf`Ie)V-1S;n`q5HN+LCys;qX0+HM%9|Z9_7$nqrwve(?Es|6BQQiYL|aC2NM;J~f>q}r{Q?wjIj{Xt;ZN&3G)Y=p@nN;kn$SN6$GAv#T;5O+I_5NF2156Fdtf`%qC5g#Ml#<zift!S9VTGyTgcg(FeBH|S~if+rP>o0W&SfSu3YZ1S0Foh)be=$R%&qy&hk>Q-JZHTk+I^mxkA6aL_+R?Dm_@Q07b1devA{o?H7@1$GK=flZeP72g>(^e(w6jN5yXYK_-aHbK5ae8^MbzmzXw!$|2jW3LHh8CyVgYv~2}p;jp{3)r9G6Ee->S6knjBNY|d;MA5MGbo3z8;)<;Qe`jI}=RGcO(c{4ImGIR*A|A=6`X24QYbaa*rB_ba@C4&QFw&~maI8YE9R-90x$buGl|;nAQJ5|g0+C{=%hYQ1=5j?>uZUdFjsV?vj6W9bZ~;oK6Fr+!k!W{czD<mdiOk;2DjM+e?6yw1<v3C|m+&(J9K;h_Vr@8U>7;<0WIQ1?ntjTRl1FfCkVW?~Kw@8_&w(poIPCBh{jO@Gl8h{Iu|QouzF?MWBOg(YV-{*V8eq244Ir-p2yp392t#ckhMJYx&(Cw7(gSDF?7vDr@sFFcxBm2z%|!$RpAbeq@+fJPDiQ!hkt;cz)kpDr+GIGC0WCd2oZfraNbYf#mIP6dN)x(X_ZuVx1`OBUO@+Ma%{FP~b6++mR5iON(ZES_Ik23^1PPau#NGaE<YkrZ5+tU7qjk%psh1{_#zSr(;rtKvKcDLu&hO-|8iiMOr%lKH3g35a1`;0dSuQ`z)~q>yun^0v#<KfLPhkV9uh-Mvl`@{M=!fob>}f<m^NrA@#Ta7jGvnnq;I(ny_M1=p3l%a{k&>nEzR}MiC{sa+hfbdeys@3x!rqa=T1hHgEI<~3GQfdb1|Vh~(7*jG^q032?$xM28|E;DvEl`B_BG#xJn=3}kz1}3v^_)Zyto5L1`X{~{wV~I8s3T71B<7;8rJ(bNoD3*kur*iy2v;{W{&aY6s4!<zGh;Reifgh#KkJh{$h<&1ZEy=)&8PEBO-%Na-F6*#fLQ|U+S{menErcy9Mf5O-{hvh_Jm8<Wm|ffOrJp4^vRs#DCol1?~-gCkEh8CpCcroRQ4o5>1d?&G$=41A=7#12fk3)yiY0@u|d4@5;P7mMEBFazqA!7K0I9>)Hg#Vy;hZf|?!HUgm9rYl{2acPlGo>e7ZgD8$zFJqyaS%Hb?iR9v72$c~dGr-Fcu2tTq_9B8aW>b1IR=?JIyyruWdWita8uK#{>I=Vv=EpFeo?pxo);93noZRo&PPMuaZ9E_HyuGl-3graHSb|s|haiR3O#%kIs|KsoJ$%LH>NY!!!Y3oXhWPx^<N1~;w^aK)ug(*|vz!RbfdxEuOaH$%xQL-Jun2sTB3k85k)m6R%cdlK_89qM3hG+(JjD5z^oDd%~>z~XaH#vs5iV4qcuDZp6fjdK8y+S;C7WUJ<Lk)@P{Dd=DEMU2FwGL`JF~ky1H}KLk<=847C1?dx3snhAI`VEBp1gH0GV7s5K8;?ZfGKQb5igBfg4D%fsk}!xpwJ_9`*p_pK0!@P@hWrRr<>n@5hDi*6kDf%f~?8RH3|idnE!LwsEPPb@>5|ap;Tk5$h{kHE@DVQjSo|FqQ~Lbbxlfs`Gv+-S|7LcVToU$fn|(udf<qELT?HAXS4ioRO@nJHS6Zojb8$I69b2_=DppLi;HI<tiOoz8bAO;{W)?n<?R8<XBOiyrdn*C;BhGUIkg+o`R=Ju#?B`=3?UwBS3jSi?>?V!mj&`C^hAL>RGzO%;Ao9U*j_`*SXS3>8$_RQmC+|C3BX%wNG;Uph}!27txq^XuG3Y>_Y&H&eBOaL>7*ggyD-b@9bYrNt|MT19I_{xKI_=ZiIJ9x&;FKgl|HUxQfb_p>y`(*nl8#%?Vu;KI$9%uhmgw0<H0b6cg}^h3PxmtL8>sT%(pT=r4Q0Z5vrymgyIc38vY?w5YvsL%mTx7hZix`G?V`AEi8g_g2+6i5>rf?J_;T~S0x0jnyHw10<#MtrVI~N#NR1=ny*kQtHcdDULo{u3u4E^SMhA|M(B!qs5nRE6-M7Lm@e_NaGsu9xDFxQ9;KZ61cm)0C%DA^%9W)w2WH~U#y)9x2Bwv|84cD&=nsp5C~zaq_opy%sXxRXR_R|#s0{#%@T;1Ken5aMYZ4$zsc@MN=6lYiBxq&l2)LHyZC%L|y%_9aZk%dQM(^p`n{fXjpi1wKUWqDXp&qS!mqNf9D+H+N*_Y91X<YOg=h3Sp*?|xKfJ?B~i)G;{J>oE6$_kfI*>1H3FM=%uYYaBfX5l~@teL4G!7hYxkxsTPWK;nav?&Y#J>?LNT|>GK-rZiR);1esTiDa6Zr7al##dpi<zL|tWyQ_#Dhs}?n&x_ROXABQ$#E3=e+_ghExP)>9RbgroJ+5M_GBt1Ie!7?AN>cce@)F6X6#YAXG3Sr+UU;@5tLr={>oM92O7y_S+r;5330a3GJ7P=xGGa+>8P$rgbP@sV4)9G^-_DUQCLqU%X{v#fbI#vDS+aI4b%VKo<FQ^Uz?t(yrI((EgYo_8crUvjX>Ic)B-7UJQ~|*?^4M$M}}j4h^Vi_{io(O#_U`*i=^#UZ{2Wrxd5f44H+_y(wzg6BRzdVAtQ{PkxN9oSxy33DEse@>qmR#9Y9tiJqLPuaVoBg+i8xmS)*-YkIi5Q@-e26hgwO=p6+v?Rxfs2J8&6F#UT7`H_oaj?IoL|<<>^gYbgxjgQZY$Znopyy+B3I|0XUj!c0|CE)+gwL&aNIL|A+YVBOx1n0jk5*X9)$RoEW<@YrD{3AnfJjk8{_5B`VGQ|@p1FEDq7{5p+PcJFX@h2t4^B$Sj?jJCqSb8p=bYjp4TAk`xygn0Oy6?q0Vjdm8P*~mELP%}M4$9#qn$7S#vc*-v`WeZ>dDA@u?<g^T!>^hIV00=L{hEiMcR_3$q;QG=-2mx$94^SnU`Yka;A@vk%M+gyx$k0nh4cW_hDeG}8W|J`=d&723=v=k^P%x}y`xHT7o!fn1Iw~5k%W0HWJzav_(^bPJf-1W9AIzmAZ!c%^AX=T6PXU#Q0s&O-z8Uye($5H&WJ=9!0E5585x!}352&j-A0oPgZZO@CV@9*Fp|;B$h$1@k@F8u1J~@-II6$L};QZAyU2O2|&6QO7_c&-ed4el84F0>QRzkU!yU6dMKBMD;c92f6mR(26S;e^N!C=`7QpSZJ0k42or3Na~_*I#sXr&T1+sgc*UneTmtyr0lLGg?;K%FaMwmlxRCh3rqeb*6RK?lHSK@e2FRJ(ZTZ)UOUB^;e)?B8A)0pn=0Af^fGKxF;4PMg$Z9}v)JKoBaPGet=O?G4*J|HtI++t25b9yQiNXj|z_f?<>SKm`X>Hd2V9jG^Ln1l}7TwJ^h&6M{cJgZB(g3?;9m%PJvW&X4`Wc={_!*+^W9h?oS_&-utg#W?3Jqa(@2(~eq#QWSC-+P%d{USaZd{iEM4gb!|onPyAsFVW=RAD$khIrwaY>_zN@$dte@;X47hQf`dix7|4*;7kEQgB?5lrtGqvdSaIiQRYMH>#qvx5{Py&E9T&*FsCQmX7tF+pvIQ9dso*Z*cvlf5p?*`+)QjT>o<*a$XcgjJPB)EH8Px`Tk&d1FGO8GYq>4KEWx%h4~7{WpKxth;s$kS^O=pS>O7L*P-@t!PsAXVEYOXPEC1Sz={Z~nUqFG+(we}KcwiYKb3}&K#0Bu7gDsZX1#Yz#8R45``~h7K9HMP1LYdWsY_}|AzmchTVPdZJGMtf$NlL2+wmw8l<daXL>6Z2CN;u;1pX;XU#e;u5))6>P3jcoq=npCJ^V)>Rwi&_1vCSH$T^mxH1`zZ5ctdP+U7J@Qy`cz5X1V)X)y&?x8B8W9TtM8GJ<w}Bh`hl;e8b`Ogl<Z0`B+QA+#XQLa-e;J3SaHvpk|53lTN|I#r3|p2kCV^tz*=uy6pL<5tLu-woRy%;~VshV~+JDNjTmVz#ctm;lMgnE3j9MNQREe$;%+t^)+1a?<I_3r#V2nb1q^~q$`uc^U}u&Z4!%DK^<B$m$TNOV@RYr0Ro0K%Fr<)#U^OZ)Y`|}pOF$;a6O7uC?@y~ByCAIAkzlzE8(tHn|uOVT*-Dc4s$Ev>x_A2iHz2!E``SoROgHlMnbB07{>hvCUA3LoZzy(x>p1j{V_|}p1q(D>=`*$U`5gIL5t%gx<rrmLXkdUDDRozzIpxE$jo^bcY`VSWk1M9)w)zkA<H7vm5+SJ2aZjnDgMtY4VJ-)$1T)p|J337B^Y5#L^m!{2*Rw2<JmD*t1sqo$rX%o=z^hKq~hP~#taa1Wv2t3p<-_fOw1nP*i19Kt=|wK&d5B_kEw+uxV%eYGH|jz93K(GKK~Cy{U)9LhH8J8HLk_q1b7}Su2hL&HgC9+!2f~)11?TmRf5Y_eYI{-4Wu=xJ0bJ45uXI}?C^Z(XkzSh_N?O{-dNsK1qAceaRP>7B<@r&|MaLXvVPtwUwt_ejTh$epiRx=9TSgfeOOlOFa%sM@Xiup3ep`w&Uhz8TSjiZr*PNk+#eRU7H?)sL{bFS%-t9u5c82OA=Uz=-UpSTIz;W5x82|^{ktO;_#jm=Ryo;zYqR(xz=BdSX}x~62N-h&Q;u7u8(QEVax715ra}V7P3UhT6~32&Yt5AF0zin481yBALbasFnp7FG^xTJY*cZryw#f8wR<bq;_l$JOj-Ja+OEAV=BceByj5$v2C7DR}uT1C#Uu>8EI-|==Gw2y>-|-4lns(FNA!ECCZfn!!Tl(91;(icDxUGhl36GKey%LHZpaO$L#=g$#Fd%-)5@GKuXjCpnx;slQ&v8jJr){Q$`Y-X_`1b1>%FzHK+HZ|Uz&Ir;Jk_T}c(M(Zz%L>dZZ$61MN0I)ujEmSgOS6I-b5CY-LKA4)?rE`QwZX;=-DC#!!nwV759l?0Pb!6WKlP^G=nHU>$Owb?DW*7BGWWveO@2T8u!=~oX6Y5Ej*LF57*KV%!qTwzj>;Fj#apUt}(|J@lF?x>Y#W^v->3qjWMZL2eHuBi4l5sAFkFaola-L;<E}+pYKx?OCNMdgmx@Se3j|5C(eHTgY_(c%`$;C2%$iL9l*$$9)ZO6iS?Trn`2l_WL8w;!T)GK?SXY9z7A+KJ?r;jE7mJBg%XV`y;p}czdE4VGR{u1bwA_t9ak>(*w5yf(FQE>xUX+Xah%+{H@O`e2b%sEONZ2x%r0NX8e_0ma@5rMa;pA!yI{k6Pf!TBP&KZ)SqwV6!+t-Qn!$KT3lRfyDObVXUT;CCHo%;Q@W;&jLFU(Nu2&%#d`D_~4K_r5P&tL~2N#D3n@M$8l0v_;zA%OJgn*{7Rfev_-N`uOW5yB_5TL{xe=j6A6T8q#tnriR1S|CnEikBr9kJeU;<DjoOQUYqU5a-;69tf9`D;IT7xY}vd!<9A(%VCFla4U*{>`B(@qG2i+{gM!wxFXPbhTt-5}`)3Yb8%`P{EtJkNMY7ko!YTyU-|tm#d&D7`4-apuEiwf1nHwt5s&-$n@7f*X#=6qUc(K7qf)hWOm~(_Dl34J-MWCdqn0gxym&>a%&hSS>)2u_M1TboPdD_$j$g`N8~b@|D-bN`!BG9^>|umh)4t`XT|6cm`DvI2<G<G%q(^e(+dX0kr+;^M;ckO_U<p2IbW_C|EWO-tPWJw@Ilq26L_(Dk7_ymvhh@iLr6akA0+8FMq)8<7X7x%UWL->xqLDB?8c&tDlyKc3lnKYdqJun+;2$)dmRQe*9AxyA`R?4K!+j`qTYztVbMovmx1at2QMHe0>~GF;=ci+V8d>PKW>Z8&O`P$5QqK9h%B-YG~9A4zr``hp=wkYxNEHB4W+Uei1ma`lWu?=8!si0DunlIul*Vo;NMM{rT2r+JMex?1Xf7Z3yODt^S2b2cJ^v5$iMJ63D(uw@`bysQ325pkiipPDl>?X)=0ymh_IVN93vDUgH{#!J#N9bfp*TpXpuSPnaRp91VdV`cq!0`nP{8kV>4?((1yhRP!q9yys5w^BYw>_{|^m+IQ!)u@uKY4ZQTSYp5c?DnOhb2g#~j6HJr2mzvxc4sr<5wfT<)HqOmq?{KIn#=h%>^OXVpJP-7Op00H_jPnA8so1@w5hG!CXXGs^f!PRgxoGpUE_%d#>Az-4Z43Vw@SE`~!1OJZ=q_=J?A3GomnPkp@J^b5H9=<F$YoTGc!iaaA_Un%voH^+1Ny8kGVqnX}A(SACt_r|zE_Y`at8Q9tDR5l=@#ew<H55#MR<;`IQzUeKbfR(JU#(>l3`LoDt!XqIYh6C|KCHmqyT8)*PR6|BMz^<0OSc&FcaJ+uF83%g?4GAfO{SJx6C`@=wL~Rb_PFd<8>60l(X)vRXoE?-wCg&j=@2P+?aRi2r#NBHltEceD`<jn_pm!K=$0I-QGb@C4~q*?kdh|7i2^bb>wdfTz}1PsUI0S8t!9<C$qQ2{cro{`IofH%cnQfKUgH3Of-W{W=T#+ge}?0R{xPrf!nvD_T*|}e8og;LUt;XHVu!C&6xyICM=}wTjX0T*nv_5V;ya}M66^1P+RP!}M^Og)(7uBcf=@d8EOlNYs+RLa6Bhe$ca%j2^B?_pvd>x0*PaV9tFA01HM&c7F$U5wiYZ(&fyK?UT!ZqW4*OO`3z9@y;3Z0{MuT+aPJ=E*j^0Q?!jBfzF^>CdQJI=%eTWyt_R6ZpL`!=_3^&XP<5EejfV!8N6|?p$t#Avu1}9{uSHrY@gW19gM-iMb?@i{t8?6(6<q|kwcZVu8W3PkBKv)s1xQ0f&YvEAl|0)_Bl&iYlqD};NLHNWpt%vzZpB1F0D44Q4T95vn>UB+539$2K10A!-a(q}$rNpS-nqq>^T8aqR-Ei&E7a1wfI&@uN!JIHuUaunz-T8{-Y!a+Pyjp%OEC67pnB87F>*7Ot^h23*fVb$75vxog)ST(=<&)mE_b^B3<EZ^qEqpo`!b?{h=V~=P74gq;IXHqFPf8Bp?ZYaulKP7Z@>V-PAU9Ei4a^LPI5X<C(qg){Ic9U^FB}95=yzmU^<R6>(wwm_lLR^7i0$UWl7=sX1PX5_Hpz)W4u272<*Pk!^;Gy0$Lk#;$4*3*A={Vwj6I80A;l>okj1w@<@EcdyAad_04w!D=47ig^|AdW?eCad9s6EH^#!nr@*_Hr45*L(fE%QyF)0vLGe|*w0fEOaQv<_~y*0Li`mNKu*df%f+ff*uVk>by4ez7nU*5nLhfYU~>va}frePGTv)(%(mDc(ajDSYoZh4V!M1@3dt|GS=8T|*#ZUZ6CGTqlOF2T=t?_5PWWjD_ng^Mt1jj)So;6l+a!X*|T+z^>>mpG0ZuWj^AWJBeNwQ#ivb4`*7$8+rJ2}FtzPKRB;UR{LJq5XkwmdhRI7C2|G;Ye_ezNL0A6bWeG{tBw2mByb5N?*)<rZxoj;x_s{r661uPR($+m<ThZCj0rze!`4I>Zm+cg~2@<F&)n~gTUh+jfp5Mvoj2Zm10~oir^J)Wf<HKT`z2xsXRr#s~}J)k{eAVl7dBw+28#MhCc!IgrTQfb$C^6U#7BJLI|iO`oKzKeeEhN7dK$SqwlZC@%Dk-5J5#?)GaanK}V##UVw(e;)SjH-EzAp3)JG`1qNdjDf&8__~bh&_>pjJf`1dNO$Fh*qvr>ggl%4azYzUPIq*>TmPOEL$nk}dZR3B)+0Ys3I?L`&%g^n>`cZDh98=bUxNx|o3|>D&JfFbV)(l%B+^oC>BH__ZA}?;7ibMtqU|2wy&3Nx_0FPV>!nTSct7P|?laxS&UO_s6Y%5R$%gG)l$_4B{k1`E>bUmGRUQuZc8<Ye9SJ3?isp!QaHk)B_SR6zuU`HCVIg~!3M?hy0u-t1RZWh;*;S9??8|<f`k@>0>1cc|nn2Hv$gn=;?1tqKMhJ-RD&1P9fajvST@mKUJqR>aZC?jWB@3zFmq>>_WPcKTq|J25Q<^1A>rSy7tFNPR>AH^;RRqKy=2ofkxuS@QdZ~-&2*@dkTdS5oX=&tL!O{@vmH58bL^~x<P>jYXJi@@-If&#NvTl$E>?xXj1>O`w{O(}3U?f<XZ;bKn}whTNMt6DlXMtR;UDQWm#@72W=8n9;k8<dM#@s^I#kPY6%;Ew_nfar=^7&KWKJP*!NM^wHS3tfVP$f5a;j;5P4DkJIaIxJ^_SX{t&Qh@-1dLl|dI;U9Amb%|f1tzf_gaa|@;*^R(Q@`~NjK%B8r+;E5x}pP!i7(hyOhfadLKD0K%VLHVmH=6k{JyDjndP81Iw(PyCzRSa7^x!D6!yp5iat`YL)6*S{~g6N58#-A#|8#s!~ESOJK$VWJ>nfhUf^}-a9wsCSqdV~LFXNP{{|arbWgg_Ck|jq-BKo|^M^*pg7a07<pE_{%hUtw@%Z)9&XwEVXu8?1>;HW|=&_~}+Js4|=tzJ8+|}{6mcW8k@mc;opSK%N$Q^(+wq#jVn6wJ}NAbsfq7p0RvBao)MNeOn{V{x>c=6x4(JGZ1oj*8=_}<5LxiCIXsIO9`XroJ3*(st!=q{F70IZ<q8po5&=5-W}0jk+aBcdqm!OVaa9)5d>?K&`pPLOkNW|HIeClse|d+3hTFfP?cK1Q3Na9pizq?_wkCo^3p8;zYgvn=jhLMttp=o|6^xFw*SE6#kFU3bSRYs^qrs!k{hw#e3`3U&3rot;VjSY^%{1QI1{@nEl)1P>lzg{96-y!+6VLFoo`KatLhj8#ybq8`Mo^w68KV$1zWWkg)(R?Vfy40E!B2_xkTAin><>GuzVN*_mFW<nQ?YikVaGSPECpF~9Dztcw<dseU&hzILh%0g-bpa5XfAn$4~EG}Sx25E(x%NRzBdT;^gZb8jBIT1R@?4Qw-ed!Qau`g|RO}}}Kh(RiaJMx^%rs3``!*-nKedA!V;hunjE#pAZie`^+HAef~k-Q0+U<pz?q#VTQ+ivbUc7$Le-|n%cFp1b^PS5@-o<k(H*W*?!Ri$b5CxkEv7$ReOr-#3>=Y^SHDNvnoYoyVZZFp#OM6Kc3f=R-%ZU1^HQ4<jzGK&WPq4qb>*7~VL8Og;gZcd2dT9Z|h$C#S7N4WfCtP5|j_;Mk7Rb!Xgf4|}+PFWv-f-F`D1<0$Y63nkSZNY0s4P$^8)OxP*1rd@{9_CM?QIO>*C?r208F?4@Go%hS0typV3eua64i@DL;+pFn6YsI%VtI$3aUn4$vc-iQzK_K+8Y+g7b&M-<4^%OCOy8LhAVRfZaw5U34Y|6l5TAHr)gY^Ui`Pw)*`d+ao@J9PmM&wZpF=d5%E;GfhjPm`_jmlKUfq{5LoUapWetK6t(Sz6UDbu~h1jzCkgjjQV?JBrP@!v92zo)7qDvV{)WWhB$kqxCA3~dH{;P}4E*Y*0z9t}HGfK^;%AoZ0JJn_dB~c5FZCGN}jExc&V@;WRDz&L@2pORPj4GJNIxr7}1Yb5&cJ=X^N^|g@cWHQ}nT4r~=AP+)!dIiV!o3QhDh(9<Uh#)G6~jrQxmvBQSKkumfQHo>@KY|2<k=)q8W)VG*&Lw0CQnSFnLd!mX7u|j7RHPhCxAT>w8SxN5+9H__EK56zpIXBzk`}(|G!}T0+;S1+#Q3mNut)RqfqyWFuB4txpu0tY^4;vRKVm=3J${y$f8pJBGXO5mn(A4C#J4YOHtnXJm>egb-c8+V%VD!$f}ZB%aGT6OAONI*gBmQk;|y7QJ|1_dIPMxjJi?lCziwqA3%mFhLF%1waR^fGFCE$iFiWW(9FWCSGYMWP#nK7?H^zoUmzTP{FSIkAae)*;CpF${AYk|*v6uB+rGsFY<5yTi{&;^wRd=uso4-^3@Eb_h~%J$>teORE`GEV;6@d}svy(@G4?iq5J$X-d6>y6t1TydkxXGe>*iX!!#9wBA9*BSR~1qts5)YF<?efNn;dkCNaL}UcEM^;+=sdW-?vmGIkP$R0$fdOZ{D(lP*U3Pk29SuD8|Hg-@ZMoGgZacD1mbcDn$K$nmg1-C52oeNbA8}t3SL$fBEu8zrH?0eClVkFs;_N2!PG_6o;fRl7LW+U_SjD;1=Y!LVoO<u5-XBj0+{daC*5yuy}xmkP?OD^%Qi3vlgJMK*8LZe-DWoQKbw*-XJ05jynFej*zpBQOE|NF_;m}P<tN?U9sz81(`m4HvtxSVZH;z7@76}HdQ2Rhd%6Yf0e9m^da8{;BuB^snQ;?BDhtUgWhRIvAj^ma8~@$R!l4mYramGWZ<EMjP7n0%V|h+Zv5_Ka?{wLG1(!|bvEAc#2M-Of^ax6KaIEnC}Qq#iye3BF=>NWt&6ZM2kAa8D0$DVI^Tx^0HIccfrXbE3?@qFp)5x8NQ*D0Q_l}Mw~#QmBpG*5Lov*;(j8QU(b)=tR-kqN4vmy-a<^?jpI9U;1A<Lr6Gj}Sj;KxSjXWKvyRA9W3ODB4a}C4KNd0Z{x_Kr)vzv^wcI3<?EV2MUulAfZBMub-NkTAEAX;=7&{&au!pXFOvJ2f2YJ*~>biuKJxcjh3x>jsMdvO361sv(~?bEcy1g%K;Gb#aL%@Q#|7S|;DsyUS+i4x$RnJrubA?36i9&~+%zH>gX`>gq`^!b;q=gG&ptD^wJN07CJMXlfZa^~#Gu<8yP4g}ZSp_h?1p;B`z1`h13!_3UY!DsE!wGh2yTa@BWpZ4Wn(`{hBz)y0F=?%g<E(%}|LYxx4{$S&@MSYLmnjO}IC@v)TY`W_s->)H3iJ!DeGpXA>OeVSSKTUpv+}C^p1e}<Z2GUr7@|<TZY=VF>Ea7EVnvWUls_}Kf;ax#6?2V0{;vymG$H0+4J_ca^qdzI~-0PoSzT15RfkK2bi<&zffH?%>fN+7d^jQ_>j44wqk;`)4^;Jc&>fG!6bgAgeNP%H3l3?#GU^{?+eNO^E$Q$ugHOHQcHLUV8(gbZ9kY1wC72%`f0+Ux`N^Z7(DHPg|(+~O^0Ra8vgTp%DW|<H)CK`)_AJ|d5ic&|5Cvj?)>OSm?tb+k(;%5$zpmuMR<QZ@p(L(jV1kDBc#Z9zNSwYr2waLS(yjuS%q~$ZK0mjEoYB-Em1MGN=mcduu3(@*|&_%fhnw&_ny5EK1_k{ZcW(8my{kQx+*D1Y(20?{-;)LII@Wc%^V$1aXbK|SrpM_s$o_~mwz2d29GeX*tP@g4(eYntcAP@Ppo~+55T6;G>ZU|n?tftWH8M{J~SK?k1DdRoxm7W}1QAMm9$0#e0|7q22;8*^G(I$6fMHvK<x!L;-mY)99TB16(pV;6hUBsSudieMA8dzoCP9Q;GL1{GDkD=zp+Lirz@d_bLV>8~|?_CVv%YD${N1p#gs?IhtD6Lf<V1Fn|`-y}G$n26k3<~|Ll&9sGeO;|JW-9Z|yUudxweVLh7Fi>_M^d3*Ry=H?3mwOGduh5S8SdAlRql}xl_3y^i;L*9uAbq{nu;$f>}MKGlcu7SSZ592(pfO1p+)d&)m}dMV7N3c&3oi1NY|_Z{!V6E9D|ruP8{&8CRnC9qmBRMvfk&QL8r$n2NcFI6I#g<mU5o)yz1E0SgewzZk3r>0yP_#3#V8OTc9-IM41mFrq%7-PqCgN``czbEycg#9RX0LTOE=8cU7lHjA7=vGLvm!^pF#(-u4x)t?Ao?e#P#v!CLZyxfL?neAqVfFfTJxtnKbC2jER|tfeDn&%%?fCQK-v`lJJ)ob{RM{gi=IptBD8%_574!3s;%Qqx`R%l9y6uj98HdxbwGqUTE*b7U*gJn%7XXHqD`a4oSwG{rc_QicRKW&Av|5+rDx)l6WYZQTDSK0!UcOzR)hezPwGp!v?uY#ISiz)gh0O%Uiv9n%L3Wmqq*2*u5`6l}>Ny%l7pRCIwMftr&?*_KOE1Vni<|G)UTk7&%4NbW>dH(ntH$e@N`T56r4K^gj9bzWi-VcXjaXf2?MIQSjYeen1IjhC42sy&|Ssv_v;FPTG8#5rK-MjWDb3g551v%=whL;~DvuLz=_m<^P<|M6BQErvW}YG3_2s0ZTqla~a)<zDG`H&g-a{cI%2^0D1}vSX{jxl>Zk1v@(Rg`hwSvL3KFcxXj!M9Dwuc2}@KfY=q5kb5Gec1k7m58!e^Q$G7yE}*sF;9?P3R!KC;y^Jc(M#$B(LYSczANX{l09f%t13*;kuMBn?bdh`ViX|j2GT@iOjgrW)jR~o8d4disL&+Q{kxkG4Oy7TkCSuiYU5G^7z{q6q6|^7L{Ih)EhN*_l{R9;Y7i3>EIKqlT*o%ZED-lA0fQWJ+JO#m_+B)brJcd>U4^RVJBU?{bq(@PcXsooi&YsG@3$vi)j_%f?|CSRuI=fQ}_HxR4SX>mswOPwS+;_^tLEuvkSbu&i7Y)&k>R@}kXM{<g3}PP#n>MR_67<p>$?co7#y)?1ChKJf?=Gg;LjeVgj#TMvGP19PHd$i_3_i%JS@l>*kx)5$ZJK0l8IrqAMWOHV9f%EK#iS6OkXdHkRW?*&Ar2RfyHtxUp+$hn(8J<T5w0r0eSJwqnWiY7d1;o*yW{iSea1X-Hib%L8t`0Ap~Qb~PKfzX0mX6|&Lkp;+g9bi|AGU`{{N_Z^^SVz>>M#REY+qCb;+U&=Na~^vJ551MzZK8U!NK=ipm;^YlYH)6;JO~OSqZ3OGnkOU#cmev2d(6i~0caZ$Pp{lJc>A_!=O%Il%m<w2yZC_*;HTh+YkX{mLl(op;DS&x{;xE_w0BdIlKZUFb+pN?t8%v9ROjjLLXwL0owW7zMu|AqKy}G&=vm6Pm$Nz<@m2l1x#w8%{LC>;XUzmfp?Nrtfh6C0Zjxy)yt{LqSQj1db4pM9iL*%!|8KGoZSvlauK7ykS5P8~@L|<hce<r$FEJgI7wsEq8BXWs%X#ecnhTW6WZyjDzV#4VPp%p}$nP9ANH37KmisHFv6IDB~JDY;e1hH%p3b02o)%xx{d6AP(U+rAUuWO^)>>gd2!6ggzRMmae|0$QPS7Hqc<)=zLe4A(3<m$f7a*Z0XsU0>|cBt&$Ev!?75sG~EYNfeg9D<0`7dmT8qff|5P7#z&u=@dNE=U`AuPG$Yi^-7IpyIM3-H>~A)}jC;QR)eehYS_!tkn8nBV_rtp<^n+~VS6<L*8%cZEQX~8lfn=5fs+0$y339CPz%2-{A2z3{7usJ_$7)6cRG`O6y3Y6hDJ*2WAYqa{R6L6##=@?lr<>vlB7JskM-24EyNcV6^fDk#t*dRO3{AIn1Vw0bkF`28ivcBq2Gn##El&9RT1vy;e*!VZRO$?583dXF6)#25PKK%t2>8H*9=aOoQDZG)ghL0j3=15CZQH8)8nCQBC#O|?b)R{etnnPR?=OM)T9Mt|J0)pCLRv4n!~wo|6kKgU=mPQr+5*#2hmNeN*1BuoUe%WPv9BE%W@@`Ga}mETv|5YkbUIsA)nUS>s~=ixtF?1>R=mMbC*}yQuzUeSn>?Tmsj^sDst7JsS=Bk;CG6bD7`!h&05a9}A^<o#pxW6^r?ihdD#jwJ-|%pODqkWnON1ACs7|MqXaoetR;*K5jOnh{p{R);ShUaQQyFuyAqov{eLj`N`*AKcPUV<hbl9l7R9P6TV}=XxpjvwHewYly5f>Svz2E`!G;Kwu1IjSx!(}^S8V0H?U@j28rFr;cu`ES#z{8(UrQJgZ=Tn*BYZ(upt9~{Eg8~H#idO5Wnm{3iKGg@4++k@*-Oae*&%;(e?>|^X&0z8Qd_JF&gyp(g53N(L&b1Y$y+hl|S`nt9iZc9?QQ<w7>O@sD=7R_j4k#ufL`)=1;0cI^g>J}(op|5x<6Q~=ciV1|AaA>Ri6OZ0R)fS&fl|ob7a2ys;OE{g?zHNd{%%MT+|>ZFd+P7piy8Ll8;=ZYVo5e>0C6#g^Jr*~2I(M-H97=Gzo0GH-uy8*L$0+ZvcS+<gYy!fh1S~SLHu@(Lc;HrLIcdAs+Gg^zIm+|J3S5;+w#$s<*di%)$nO!H9FNM@O-kba|I~wc)An2TmjyfmoKX;E2}2WRw4pGCarc%Hl*3iF6pYIN990zkSHkjH$sd_T85S21PJhegfF(6?-G7|m9@{^U(0#u{J|;C?MEZjU>fNfh>zd7=v7REHOxAU<meo`s95nms(1IkgJ~k@F@|)cALP%YN8ZwZmpK~ezGq6Oq@VqN#OdtL@X@XBg*&IeC*x;N0wsm;M+lwMvGjHm*O8z5IJ;*rgp@+&WVT<RpwciVl7H8B^jNtIP^jPZkQMnyflf+(Gs>TkUov!&3CDNA;(Wqjoz7||Oj9*1fn6>zV6Pfj8Z_A0pqvK-<7wR#((L8a9P|zrG)NyhY{$Q-E7bLY)`z01vEQ&&q(d9)TB{9`#zs}u<)|Dr0>Z=ugbEdoT4If+Qae`jA>OIgTI%2sS=ORraUr46R25VSSjWVH39SZF2nd7(1O^yncc<!tOG`}{1*t>Tk^7z5!<$D%q@?mPV^ie~^TZ`l#{;bvs$%Qcj(1aa6{^+f4;NhGsEl<q?nqz=QJ6jKSq%|~R^ljheHe|P<Oz*J23tG4<5SfN70FhxS5;fBSZ%wDHI7<U4nmd&78MHybyRBgSSpLfVyPSniG>UU&_F5`w52u`Gvu`*_WK6x3d}y-4Gj#3YN>Ky9#32N`r1b|ZAGczsI>w`VOZq?gmq9du;4*uLDU{C^Z0xy0emvRunLuG!2<^zp=1ETphh^}HRdV{h?zTTWlLt-2UNu%QmX@~wv0nNNJ<=40*OvS2z?!R_#Sl#V3$ecBw~T*(mV7RfgKcqdl&HOGVmop00bBS-Lpp<2IO1-2p&qNA~XkMV{X6({2d5H00WSKP=*5EOK<`ZV4gd`11^qe6A@5Cn+eE3qnOedw2x4aWzrBxU?QPxf(Mym%LLk>BT3lO2tf1$4v?7s@q@`sf&jD&k@f+msEMk~&w}$j<?t~Dl?@G^M5lcAD3nN)K;{XO;wX^#AQZ`@lldlu2@@`1WHO07iHl?~mRv?DKb06D4Ut)Vaz@(lbvteN&qa#Khh8BhL=eG8Kf<OyJ>>kgeD1N^Ip^f75MgMzB%z~Jw(~nUe?tGZpt+b-e!D-9le&&vdJcZm=;+f7LIV3m2tB@zv1N7B-;>YL`cuOB4P%u~ABC@HNBGe>uTcK;7ajFk-;2(@=bW7GPRge3d_Ha1al&t}@QU~6A0wnc+g*Hr^WRHvf3dqGlo$TtoD{luIpu_o<D@gf_${aG$*G{QLQc?>?y{dkI31kyLF)e|q!jiyob<)nPAO9rE_$3%&I}~uy+k++b$|;67PA%^2EoJ0Q5kC@?Z2u=PwB;FpI_sA;xp3nqs07K(ClWj*|e;39-90d4TVD8534@7cP2D4%b|reW2v^{>VfUlTsyUcY4I6Ktin`n+iW7nI~ELVJy|T%v-8yvM_#{QD76Pp;smnUY-piGqXbs&ef3Nf4a)o0o+_gUfLa=jI`lRFbI8Fk((1qg#Dqi^;Ry#2Ap8Jg;sOX2WD%w4T6XEVmd`bO?`NdaZAvmyhc3qXq@xo`=uW5n_%5Y%2zy!p5di_h`BcU!+vih<amJ^!e>w-DiyvXXi_<~sUiPEz!JqX1O$lko_dTh6lFD~4zNY?Sl>W}4ob>s0=|q-h;jDIS1rdiECh=cowTV{bSuE>Rj0zRZQ!g+NHg&zoU<pJ7Pf#Wfrb$kj%~X_9EW)UENLVn+nk13&apEQqKFPC2=<3P1Mg~KaNid5?#&pPN7ClCzR$0wmISeigboViC^%+<BOomI+`OAhAQhpcx>2t6r_Ku}ThjCCU3s%xvSygUfZK$?BDhK1j%rg=JkxfM42Ny_S3mjw<VubuEho7PQhls!-p}|CnW1%RDVv6FZ*z^&`fL)1Gd6?_g(OPsms{5v`#{?BBTgpJ~pr#V#I@Ma4Ev$2V4BJYSEmIN;->MkNn-4y;yCp#&?)Gn(B<y>h4tBnWSHuFG|3=kq6`3}ph8J>-q1zcDo%Y>x5gA)OrvOF0rx&k<RjuIyw*Rj6)9{hO?LO`~H*6K(mErlVZ{S|rbKV!KU!)5g_$*QzS)`HNkVvFu3Fc5`{~^@deFS(?8=t>cK%a>2Z8gz=;;F?687}Ob;9lxtVPP?CI1l;wDdu0C=UmTrvVprBKCq=O%u7)tP=Ev^dr(5DgFuP|(&%JHfkY%dk<gdCbI<=h35l8P2YK1Mqy8<?H10MQHXMW@5|>G61}P4*i$s6kiai!hXM)-XiGnpm4Ln_*2Pu=8axk6yVXxI5n{ZB#(dMbdJmOkG@zH`Z2+fQ^ZO31K;9$={yRqq?ead$eLK)rB-c~_d;a?I-+7-Lif%GpAyO?+1%Pj8WjSUJa8zm0r5jSmsup_k?)_Sr38mMOdfHAGN8^5aF>RKDmIk^PiEr#wnd_T;Z5Mmq+3opzJH975nxF!E%KHRWX{cQ7e4-8k)rbNoXSk9NN*2Ce7t>6x0po8>PQB_0h+QMhClbB_ZJQyr?&O5z57=9%lSJ<z%nLZ9|4i#Z34+friG1f2U2Z@T^@G}2{SS4CY)Yge8FpH<F7Frd<5zd}YF`hb{B{~^a7OI%UV-!~o464yh7+40Xm^he3RQ|LMDWhU65sgV^?Io%Y^DqZdMj}yE2TWAzDDj1*ADq**M3q18%ZvSS^cf2=${cU*esU&5!PeZ5`O#1>(Zn9n9UdMJ8+Q45Gr(>XR4S&5g(Rj?YpX5xs;q^xf&QbNqAje60tHjppde9fdgaT&WKh(neMG$MEci%7jr^+I9POwgsz}#2TpE}Gu1w}q>jgunxzWBj`<xWIHdlrXrY^s$J!_gaKC7dfo9V%tK|Z8Q;(foUU-8{f>z#T>uQg;5Dm_fQ1)Y1cC8ds)^q$7^k4wE}BL#<;!|4dsy1}WS#b6$bWQ88pwc*g?%7EE~Ub-3M!-iLb%34+_*Hnr59-oD*(MUNjTtsBhP64qDriqDfL-_cbp=2YR-`@MzMrY0H{e@*)nK`g*YB{maQ5YX&p+JxRS${`E@z|8k<UhA$`JgX+bAr!7cRfDb7wqw)uhY3)VEeoD31j^*=<*(KONi`82P5Bb)_VB~gL(O;J4oO0gzJ>&Pxz>G?pK)`F4lj0Df?3Bu(3&UCPO{*9?R#7Yc&0v?`R5jhd7<iKNdoZvlhBKal8So?x^%wdZ`fr0001kKmZsVIwX>agVA6VMR_7=J|yCY(uvMQ$zqkDFp9}2n1LDNkWqvI0RsUTO#=X~YSG>!qTFFJkw@*a(-WOCa>5|~UD=3;my#OsGb9w~BkEnSCZ~MZ0D$r&AL+3^MQ|i|zg7dF<TYT!K!ZN#fX!-Whm$OlL_y9*{)$woVx{3}^XQ_KRQqQ}QQmP6Mvy$X9v%r2JE+!#!W<}<EMPCHK}(_0xw-Vi@l1K_ljbT<1xSk_s0ffONEjXNg9(^|r?;1s4RImDpg|q&(w++vE$zQsOAHYBYG4fwg?9u6a;k@x{Ll2=UXsniEd<E|A&!~@WO$}fZ|;s3>c+69AEEpb#Lp2TAa{Oc;!G^0$z3Vp`3-*T{bP&n9LUbLwJJJxKRZR7T|%)}bQ=<>zveuQRjAFwO?7Ia%<qnR62yWB$&-d%myXLx5R&233qv-B`RPHGG+iljb%DZZE(&PNY<wujx|PCkk*~KQt!ga{1PMi!qvq;MrFB8Dpn3M}(BKSy_KR8`rcfr4BvM#MD0{?IW7hW!C<Y4izd&6a?}k=I*+Ew7D^DrUD(Xp}#Os#AqtN3x^+1d6JgyR`Ms;VZK)AOoQQ9k86;0d-kY?Bc0X}v+2dbW}is|Gy@OU%!*$Z#k{^C5id(ARHcVJym2ecXIFc>yL)H+YXtT+M5(;$x&My|M|wEh_qNkUA{ylFLtYJ(*Mbkiz#hO_{7xd}9S5C;SlTa=!Nf1tkNiH{e{i_L7-6rwWv;?)Igu>{o$CG~bxjdurMx*MnvEMFA0K)K!-d6Ma-bsFeK=uM~O8gl7vO~U>rnvW)-pt&h9courpkyBb=vBB&aj?o4KVCr7%fU*RKhslG{AImi{KyucV<E3j<Yw|`nASP|M%Txv!d5f9G2}i7NrjR3|Ot1R@)h!U`>l$!e`u2bhOz^%#ZnL;@{Vhus6_NjUD#7ojFHY7pQq3_AZ#4~8Jxxa<C2oIavZbJzMM}i~oW(9?TG{YaxCgso#?%yTXaWboMzP4DD2oXlw?Mu74hY0DDA;9VVzO@v>|`cP;7-y<oCg>RoQa6=1ZeyAXThZ%O|D~vU0exCw>-6jJycO|n}u&t(%pP08IjpCi3`U<gHZc<wN^|&iT|Pr3>#S|?v60=vJ4<4-<t?K@U+PE^WDnl+l0(0gNDlOC7^XF{YGE;=6A6JXQF)aUDsru)rnz!_V%Sy-`1YdU+WNj%BWtdK8X(jC4V&vGre{B4E$p3QW(TI!=rGN-xKh%1&6L|wcuaM{u~)Oi(m`e^KEL`#kvttK?h?a%{BSJ7yKhuUeSC{aBGp!LC#W?-z8;N;Hx4fg<F;H1Z9kdz$JkX#Y&7Bx+-kkFoyMA=9$oe7J%FNaZr@{ORB=BpRk+h4`{g{L#H8!%Ax7$3bKBp94$Fm!hcMzO~njm%|+iF{DoFE5v1gI(>SQEhmD=cx=YqXhsiZ|SOC@c3LCt`S$1hwD(B;h+aC!~pG*2tiLyV#3CCbVL^lDmr}QgCu9k>yr~sEZWGm!E@h*i{k~Bz|Lrq;hi>;VrEl%S11wb#^ktu@cH_CGFP&~5wkPSU8Q;xL1Ka(yae*%N0BGaVQ<UW9BzWzN%h;RpaU}CeSr|`>zu4EHgxl_Q-I762*sxPEj1i;(}$O@^lMx2@Q^k`OuWF&rF>^gDEEOx$|9Gd(Lo(0?ZnbO^VA_k1Yv;%gvJyS2ulQgn9pAoJmO$CHNn$pU@#f_3J1QtmL!L>H4Pwhi-EosCNIt<TC{7Y*TmtnY;#W|~x9WDKR{}i`g_P6LbBqN#da!5G2X<E-&0#|nir*bH&c8ZyoqGI}Nk7bQ9$#50)KEX+*bPZ8eCX9njB#?4maqlGhlpO+<2!7N~Y?7dWnKg4Rh%!2%{(^R_>lz172muFgRInC2f1XH37$s(C(gtTm(Z_mh@-kWe{h=>u#zHnj323cl5G<=>wya|DNb9JyISRFXw8%+EcYaV<h3^wJ655_DInD8}5RO1Zt;VcPa^UuzuLr638Dty~wlsMYSN+F3$TI_LrH%6+pJn`h_Jb{RnFi(zIdSIcZ=UyvX0frCBYHkqM_jKzj{Xhpnp)SOsFu6eY6N>rFD0K?UK(nk3Bn72PQ2b4t54X%b8VTn*`;X7GZ=-91lb_9epPv5)LCuccK?}Koer<%pY~?)QPrvF9q<d|>JdPv$(xY@`c2k<Ws3e%2SX$7U02Syzv&E1Lr?AO;io1l)iXKQOr)v~D<RbB9=lpUZQWn7d1~%_In2LXnnlRvR>F`(q#vA%{pd|vx@0*W<XK>uVvN>bvr5Jv@2s@zMcvJx^PJlACt#`oJ52?`$e3{EV)Zv(-U2U>HzOc^?!*CpuO`U~Mx;wdo{zCtqe`q?-N8|&3<l0TgB8x`GD!T6hZ944-fzKBr@%qXjidIRul}DdeAuv6ULOKJB0I-u{S6RMbr)|C6lDJ1xaK64TIOPj*?kzv8+)TG&aXj|y}Z>-)jx0vDE!i~yZ^wNK#cJqab!(m&Lxg!xf)afAgU$ZpbXi=xW-;AR-K(UE8MAYua;Tx<b*D;oERf<Ma*>3l?_36f*fp!e$bw>0E*V@F~a82kf)YAa?8_#GRI;eZH40Onzg;^8W`qw%S#-C6Z_<nTel&u3<|wO*M+cwJTHV(nyuHA9YSLhq9SL>6f9^Cs{dsU^leGI{-m=)(X<;AL!W&T{Xc@mSZTIQ4w<3Qhdp37V4!4N(F-v$OQAI?KrM&c+Ih&OWNttp&WD9)pEm!GH4;$B0pfr3f2>1Zo&@3D+L&tEh<ksYy?-&zg;IkdF{<P2K!HHe?-@d%qza7Z`>rOEjo40I+68o}0HdR}U3Mqj5Gv@{fx(qJXh}3!=YM|R%sMN62<)15gO_FcAGHW$0_4~@eUnwdp7T9=w({zA^tRzHgXElGyEQ$E*y}$4b6k5y#`jdTVi?;Z&hwsRJ0$Scj$z7{(ATq2E)D5>eb#rF%5yLPpXaldqcdqVFU>-20AXeg0tF<;EdrC1wi}p3MQQSYJ_*WD7_~G~+>-M<#!i>esvX|h2i<Z3USrhF5FqKX8_@V(oR+$YMFVPyGHM$_jL~sc%lJKCpbxVs2=z|en#+wA*PIQL)*1tu*jB<-hff8XunhY*c=C&6d`xZcpO28rswgiQcSquG^gXPoMB0t59vDm^GEc{75z=NPYP{)eop5l=r&+!Z*0gQy2X?ty<OGt#wxcs8B&l+Tu^;KVQ><Px`{zDeO(D<|aD-gRiMD2MlKeso`pnQhR)?gdmJc~OMU8i7kGnG2<4sx_fY)z$FZLl~Xt0ljdY7UFh7(PRrE7!WLM!;y7FIL0e6!_>YZm&0eab$fs%p`@gR*qT<$w0rB%$cnXGZy4Ak;xd4%UK24VttTkvL7hU%4oY%+(c4tZk;36r4c0k|~~KZS=XW?Y~&WipQ<G63gb_Z%kFncsm4l2BFoeB#K@2!ai#7lx)ICyV+AL(AM(iAE(xj9(llxr1X~IhX7TQPlu9Jpo1)LP6@T;ai+lZ5*tdAJJ!PqF3g4y-F$#&`(sMEUuLXF2k87<GP>pKHFY_%X`M*dV?B_&ua@mg!wb(*=Fv0;@s~hVu?n^NEe#4B2AEz(V>*P?!y`wcz=TvG8a>1K|A+u$%`#WlIA2#d$#FvLZ+kVj&&Dy^@RCdfVgWuZkzn*PGu)V=lmo1?Ef&Em2@P>qc^Mrk0&vpiMIcW+MLS9KlkG^ypt1gGnRMQb>6atxMhS>Fn&$4H5Y#9-VgA<?EMh(FEZ1nCNi@cCe}*m%j9uDk3$rG|fC$U_%Q93P0#1-ztbWT0siJQU^hHd!P73Fc_b2_5?}`Eucycy3M47lKxkY<-`t?$w4nxSmb^cZYNZ}CNIwOxnjKMQGb*eVdU?RwCnfPAPP-cFf+$81_5d2Id6NQFobsanrYe7j|Vp>YJz`Ui;^nCv>_bkmBnE{jJPuR9vQ=w#_!(nm{={Py>e^srm8K|lsxw24a%Yr4?Y!da#!!OhR$9k;{&C%8*derwB+LqM_Nr5K4z(H;@mu3&%MxeyyAoa<rdk1a;Xes9v_<X~LN&Lt}62Jt63+*7a)berrS6X$uwQYsvoSM@0ueZ8^DWG|jL6*KysPUrm!o3s*LLC=0E7A~dBd)KQs<)a&y>!f2ToR`L3WUB@tUBD1{=>N_L@io&F#?6Nv`TCrgoX`-OnIc8$RiB}c#0Lbw9q`sNbJl5annF4MEeC?CL|E_*VJUggt5Tz;}V<Ng~mHAEi0p-QWLX!U9&~Cfc&DN)<~Cth<SJN8!DQqQ1y5m(+D2Yg(mfEmDC7E2x=mWu__`(A84Hg!85+eFQVe=v{NMyMmL8gjUWr|wZs@tc8vU>v4X|IwU-Rimy99nsNS5}q9f(k3a?<!w_gMwUG$!b#I@1wldU75_N5Dh1Ae|>5~oXfk_(7cMN7aO3$(l7PS51mSa0KzJD4|UW*-u8@jdt4U^M_hyb63X=piX(TCwBLtfOdL@PN!+&MlA)Ry1lysb&?ZO!I>;m05~8*N3Q|Ft+c0v7xDV_PFI&0N~Aprldy)F@>%4+t%YSvZ$w4pEt_Os-tJT2+JEzKoVO0xUr9uFUO&0TtW*T21&=AW{QU|Uu{S_Vc??#xIw5DV9yp)Mc_yUH303=A-?+*4+%R$1@sKLz#axbd>WgCAfr-8&fU+I12FZ07~mMqr4tshX3+<*Yi_Rq>Kg!+bCz4)1L!>N<dvX++WL@*I&4&e;=}zl4adgf-li@c6!0`yKPr1SI5BUjVoamSZ^lo)k?BXa88(K{`GUm@KAw>DmU0Vp`qsjNA+IAQ++K#_xM})lW5daQm6S`{gbYFW?qq~jz8rX%Tc!*Fz)?pf!+oDmBmesyoRE;C*rWBOnS-wegKes-NS)Q6dJ<04p+?nbCHF!0@Q-Jl%-)(*pnr%`g&QGCeVWEuvRGp`3H=HP-h}ZWQbG2wptB8+?cD)W0$YJ$ziQq?fjcO2`a6BjXu2c>aX}mePi9`QUkRaP>7L{5g~xfrh^K)KL&83HnD=?A%G7#ddGZ|@5?qyp);ZiRAN-gz_)G4AxJ3>6fou6_X^yN>_T{B*S^QccLa_Gq^;CTJ1X1)|IucOK|GtGn*y&V^!MPl4`bS0if&A{O3+F#h@}F&y0&5D5<|cY5{i}4!K6T5Q9mAVPn_}a6&arbhxf}*VPZ}25mV}_qy<e_uW}-9)lc=2cmdY2*ty`ry5h(5z;!DbTiQF(9>X(E<#2lUv#KqRIQ-L~zac~2^xH3H6H+n0hPzr<MB7TnnI<<<7$qitsNpjd$a@2@6(pfUL;k@Z4;V)SB&&G;+YcEQbZa|E89|l`15lX%k>1rmXMeK$(w57c9xc!0s^B#SdGue6ALv}Qx10w<WV|y`1Dn7JTTu5u!k+lM&fks<;a{$OS&|fu;V_d52xcl?QQMnVpx9UFbw4l1j%o03s1(}?t6MkqF{R}96P{65Bx?4~Nmx}$bD&S_%<&G|{;+zqbaW6++yLLA+=WV9==Pwv=>5^tBJ3UDx(M*Z)MKLb?(aSjeiN>NS^wg;%i_M6YG<IV%eIyE7z_C}3+tK5lt+Xx$ki=EvQt|hPkSQ+xjr2yT(J|0t#8#VmGQoa<cZo5F0(}eb$4LoLv}EVAG0#qN9gQ8c8(`G3A~&Pbb=>W6YtE;}3=_hjflT3*lte;6xOM))l3D8a);x2wc2I++MgEteiL(X+!*(yT3oU1r2yp05_Xjr6`{)ye2k`sd8UX)8?dDmx&f7@@{E;#9p)1XST$=)I0cPE!b8O<2P?IGR?K$Sc{pDn2N$3|qkDMZ@l{I3fplgKIv0w^katKL7t(u%0xtt@zy9LIeR<t!x8YDQJ*EA6ex2C48`L^>suZBht6175}@4|XJ(t{rxChY1Hw_-7v+g0?}+$J$SDE_3|NxAoCr!nqez)r9+9<~yl9yWUcV4!vBhTnvys1$-wgmRA~XN8`t-Kwo_m4rb|EmEqV^d(X>7@kBPYs+S2`kp}P_TpOy3?BA>9u?IW88$(2dwPN*Vs|()`W$Ds8bw4kv+%MyIZaQWW`N9g@S4ayYHe@lWpYo9l8?^!X$5;-gk?|A7p(tFUYp_URR6GnWYgHT)T)Bcs8gg;$Rx?2b`CXp!+x48qVWZr?190F3TOdSb=(r;Ui7IVKeT~_=%o5aSb6(_Tk9j-4-&~+GAL=P840)(4qv54U;`3|nc>C>;3p1rp8SeyYzAUli{by)V&7NAP_yRm&Ilzms(DA|AUi~+UeCUIS?D`3R_5>yK>5tRX~hTH93MJ`i;N#CEk3`B1~H=y6seZx;QeRJKaZKr_1=Z|<v{cpBxZ(!M2KLaaZl?cL$tVKRki9MX|ebokVJH?#MV#z3}PxhTiT2iR7ZtbB!WzVm7dKcO=m2x2|h3JudWOO8z1RIjEqxXA+xG}t*)nD0`MKTCzyeS7lnjD4l2DT8Bk1dO+*OLiWPtL<$~(DuVobk0tnwvwd&Uk!3L1PfK(T24K%7aQ<zuC)L%U16#^}{4d;<?XzkQV*L&zvXaai;ESyv^Bc%8zG;xzrF4>^)7r7LjK|rk&k|lHi{Q^D@6HtCkOF<>PzU46a=@~)^ZvvIUo|%UwDPYf-3scI|QVV<#_+<77&7rx0V`LcuA|;gesA;5wOWL1Y{0Xk7fwF|U-99YIndMo^?z3O;$s`PV=VhnR#MMjku&tHYF}X6J5!;m|QkJ|o{X1G}Qe%Or6vLLyrma-RlJHhYW)}+KDbjbgHCy$rCh^h5EA4G!ZeN4hGbD^XSH0G&HV_Np(rF&}mx?c~JTp_LQ41DpnM9I)HBygHiPAW>oXia7z#Y<yUOu%PKq5KE7>zXUo(de8MFZlhi^#*(w;CWr34FOna$pb_{Eq~q87UvAR?8p(XE4lX)|Kn$ALs}W9dfJ|)p166WzD<CW(5KFVcmvQ>WjqeKY@{fA)`STj=+%DyAcTe>|pkzwi~+qX?4Yk`mGn|AS%m4yX$@tIYkG5?f}XCKK2X8cXOTzEa-v%k6$??xgSnF6LVxN1Y>Frr0J4c8hPCh8Y&hvvMNnRV`Ndu6nhwd7KHt*?=D1-(gM+v7b~))E_?iiAJ!k1%?S9hdYOO0$(wUubdXk!H7}CcW~i&&%wAEqpk(p7DH+6M4tg=-v(uB%+*Djm^iKf-p~RW~3jOIPnM@(TVWf`dGQ>=oNMrY+_^L8M7ow4oNycB%+H@B3uZ#F1Y*a}7xBiO~rpNS6*ys9xt-+U#5N=P6M%?bu(?<>*01@KrpUc&-wH%t*_zd!MQ&TmF3^6+Qj>Ot~=6q`M%e5bP)-y}IEiPW7@M6aA2vvbWN=HUFV=AHY8QJicu%`cVVUi&28pi9mTYtRNr3gu9Nsl+4_~1@bf!d=yLh+dkw(Nl+og_K1`Ce{)kj?Y#m?rXt_2AI1UX#(i>QXe?y;aZ#7s5k!WF#&!cVU`{(da4=yufx`)$?|4pjyaLa5w^lN~QBS?9?sX2UHd^{b~bAhrG@>_ec!6nCy{D9>T!AKj_rW=nTezV-<2wjN);;xfHhvtS;T`&ik9oeeFa4wJ!uR^8@I4Q>_*(?vj5-V0cq92R#x85p!gW0}0;(HCW&u*bvUbDBUP-OkkgUyw~aOSqxFS_&p}7J!C^ZmjH$WCe19fXG2e~b=#cMlB0Vf1=g~Rh`Pg?tx&o_bw|_cl_)ng-uSCYAD<V*j036ZzGNzVb^$?%ms2I<4~|Foa%LT@3d6(b$)XO^J;ejx1t1ZbxNP$O$N9OIW?8LA{tw7BRKqPr;AAeEwdxia2_6gS_3ihzI_&`jKL2G4@dM5p$c!Q_fJdtL<ylB4t~_T*LUOAwwyr^X@hX@T`l9sbJSb3DANt1BP!VV|p|wX&gKw^zO_%gl_Z@bhDW*>m#omI|5pF^XDHa4#LRKoC*}au#Lfz{OArfFs5m?`|q@PHpGc86&PWdWDXk&BoztcJK94meVS*OArA$1{MV}psro5Dh8MP~%&!ix}r*+*ePxO@0#)`Pzvp<1F0RIUtC$(~CX#`|Q9h*-Afz@;^Dgt2gAF`VKsuU|8D2R7fWjk+VfOf`%l6gE^}-$5}S(r2Hm(EI^}6%TH-%@dH1y!8)e30+jel|6UAS!elLWF=T;=CFktKWA^lsGaCt=YRGW-tog~Uw}*J(ava#hpQJK|Auyq<kOB}Qs&Gk;QJ$X5iXnbqn&dwkJH8*ZaDfM8;CHwdUZmIUHeC)E`(*N$fHDeZUj3or4`KHe+4wSpGJ99N@?e*#08N73yXID-y%kWKe+kN2{1`|4+uvcjcxb$fjIGtHK!ZKSh*p!C3=Icbv;vK``CQ)jkK(RAi;9Lv502b@y7ZcKKxi5QfEh!bnGJ$V83yOt?Qs|8zwg8N*b5NO31*;<d?E}cwPrsLAgNmw~gF@d=1h0=%nGsiABVRh6ZbWoE^!h0MvG%6e6%~ZC16$Im#7;i%1!bLkkulTg1`P(+Do1Yyg?&HGR4iP0n7n(d1|tk^+of3WdfwxRA92L!~b&NkqQMz;N%5#~&v`Aec{6B?zD#K%WCj+k&8Ef!051k<o$?J*}Zom>S&#>-vUAjFoY;^y_YOS$P4Z2NMeg{0MY71(SaV|55fp!ij4u`#kIl!FI+vLdfRtJIZQV7!#I7E+eE7SpZ<67pYQ}oJQra%@HgQQ^TYz(UazNdiHomo<s8W;Y=l#A0pS?#Yf_Dk$I!j?_lmzKdMpukbMlc{%cS`dF6<Dpm3o=h0!wQqUCTGb2p|9Dj++&2IPp(=7eR+QxtYHFwlDyp;wTm^-o9!<EoyoK9Nc9#ak6s^kd1?kszdJT;qr1HiqlexUuiU0{INAluuKQ8ZC8LOGWBG)cbFDuipudG2I-w)CnnELyfI+uq`aZ6>zV1;k&At7q62>V*kp5@DHrxp8kkhC^{&ilf>A=lM8+o2b<%k4NQ}T15oI||7u4Hf|8z(N{7n?bl;vb7D4+LI=5HcEB%1;lbJJ=mlELg0;m3;WBTXq#rw-m<PKqsOnV@UZlRZ|>nvV)rDk14b0)-`iK&&;-|d^q4B#!CB?3<5<tf>)%%MIQ*`GrC1gkPOND`IIaA`BS+UV?C)T06HI^;?TR9qh1<d9Xg<*5jG&u3VyWv0$spc{~-kR&W1jkHETh!f%{$AU}CVEG`%vi8lGcmADPx$cDkL_WC$RO-$k|MM1wB7ojJTo+4|D-d(zT!M}d5av@CcF0$oyY-pJeMh3BwH%-ZIBR^S0Wd_(Ma8)_4^gC4lt5akTWA_5-_5my_8lPP#GnQ^f(XRF!<_|W@7uPF?ie8yWOSH6M9gHlZ4A(m@6N>$n1-%I*zA{u4|!ECN7PQ76-8X`6`pPH*MrVy{1S08WNWt}JpwiD2j<I@)4XReC$cMoDI4RD=t)WdPHPmFOPYrO9bA4D7?&8w1NS8M;Ma{{02m;V#z5}-!S#9*&M=HWnr*677EonEb-8U{w^m-&94Nk&CrGeRveoY(*>p~i>PAr$cK3fSyfVzPj%DM^m*#a32+uf^#{A$_IWxhU!v<U`=7QzG=m{qniR5N}_L~0sfBKdSr%u}bY07Z(f~-R4E%W(Q6a3MF+AbLrE^A=<bvhlSX~f`)dbRJgH>NL4oJfc(n`jgd{Uy!HxIdj=k7JZ1lp4{&8;>f%-Y;}Q>v;=3QB~J-E<1t!+js{{9suOj@9)9KNY0tR*$I!E=#;xjTtaIYykEbgA$F<ZtE)xcZgFdb7eea!$bAfif{21w1to(pjd5;xmxHW`Y#w$XaXmdBQ*Viv3(PVo$#0(6M7C>O!hI@!Vpd0IxLn6R#nJ6-6KMilMy>pyOLs%X!Q#0h0<=GZK)WkNRFdC^u&SM7Z*$Yr91tU9Q>BoFAUwr=7&iW&5Vf~?O&cj7L4dNFPnd`A_gXOjXz<KnvrGn;d!pc(Ih7xD!D{rG0(RHms%VH==KGku*C(<381*&#11&ZqUxhDJ0jb=h0X+$(tb@bH)#`aiI@ZnC%xXo6qa%wL;UO9wp%S8jGq?UhPj$?5Vy}Y|M5MMq8LbSLhNWRom^VAQ<9=4hO+g472gKJ`r8>CaqMBR^?Qj^W2=1*_zh`T4OL(r@D-H4X!IykDu9VNXpN|~%en9)Ot@Gwxjb9z?YEwgh1@MkZNbJ@Ptp0dV3vkB~Fw(`&B{n0C)#KOGGwG>9_8iv!?=8E+5D_d^xe@YWa@R5gq1X>k$p~bzwc&u}aJ@t}P|&bj7o~{5ggLil;YYb@{}ZbX3Uz$9c(p@UZvmn{?LCkBLNs$-{3<XX5=g}Mmp%(^l6Kg$AF6}{LQ8S=jEu{~wD{LImggs`Fx9-Yerd8m|30+U$+iDY1UnfkmB`lq?Ad?yuF>4J<zL^usqY4ROe}ukNL&%DgOU$K${|A}B!1BLUHdcw7*^(r2x#&`eo3`BwlD^RM%IIXvgRm3vRur8xUm|5fppKvG7z@!#sd_9>vRzB3>@_c@nPJE+s*t3U&*UCUAT||!QAJQXn3|N8+|;N0p%rA5j;JJrBt^94HL#(#TJBuGBulJtEX!<&NMPL18(WK26sX!2S^Qi>n|a_8%eM#`B`(&N>wR2hfl24U4TK`?v8Ip#Qo?tDAy?xfh7Y5w~#xXucBh^?XZDw0*EF4lroHjNR$;SO6lFA68NLKsVtD@<3{basd8B#B-kahyFdcWSYTpl)=BmJ%Q_lab%c19bqnOST_&}vD7-Rn7DX>wcU?V_7+3@-tq5+5Jvv<>11VA<5VG!+qUog8BYffbgRM2)%v*34#176$lafHhFtvlCVS+eH%9(;^=x{7>9HGRN@-eas5#9%E7(#%gAceIut5(*x@n0ZVOP`S=W#2_i|F1thTG+BdlUXSbkp_XYKhe(u067#NCldZ<HAk<&7+56`6&FK573$ay%@O#=1R;3FZAX0fVUheTmgG+%dE$N1{%52%eXry(8rkj?mn$ue`YLpIxC08Q8;NdU$%k%dg?Gx5hmV@k$m6#j6Jpn_-)<>fsRg+VtZf>AFAE@wn|z7$$UbDn<k|&D>YJ2DQ54h(l9fo?!C3QGDPNSHOuSi6c|(=EvNg@ERDF%Qjs+@m5CIcC_5&S?eR4@CEtlL0oIx~M(!7rhGLvXmFZ0_CA)5TykK+lhem`c*5p4`S>n?wp(3@5;Lss0bn&__J)|hIu)aYL$+x?oA0v%j_e<togf&KnR9bQqaouCjg40a3A$5p~T3>*`iHAXAmo>;AWun;_RhZhyHBWGlgPg=V%_*NLI$(b`;MC)2N3v|qxqqPpA#w=PYC6-jM<*^ywH73_;_jCC$?8K?l0h+8Xafj|hAo?U7h;H0PGd!Mc2wixolhC+3uuD8`uFxzC>Pgy)E*;bk1P%}|Z9n7}DF4i7%i?ZPXx}K6K4$q)WQ3w_egB6tZYDfuW1?!7Q`B3GP=#Gyb?J#~D1ydyF2GNK@@UZ^t&()8&D80Zca3gZpg}jG-1m^^Zp<-Hwrt_u4Ta(q^&J&fW96M^Iouflkl5*B4#+Kh<`%oC5(9Wws%V+ge(Krk=Ui>o?1Q$^{HTydUCOg+fkZXvT_2w#=C$klO(YQ~7vQ35S>BXNewk0yLCjwd@#aJTI+*F{`?Zslg1r#Or)(d-_`_38wJ+QjiS#fj)ypXhfAkLw54HgHI7|Zn)h@jt+<+@;498ao_QS=E6tWwZtd}!#fPuY;QTatRZOPS2fcP7wCr)bV1P|sGGw<dJ%yZ95M~?Kw8ef)R>etsKz!@>8Gar(n@Q&uYd4ad^wIKvng*X}(800YV67XJ@+m)XlQhqJzV&C+T5Bh%PjbKFH`7z$JZ_G?l<}8KDz#pdJ4DY18t~X_|=q+CAR$oq26#Y-~SM~>4a7h@a_f$%3h9LU+6y8m}RLy&#=zcrokKZYBaR5oyw6$x1^+os;Dmsz{APvmhRBbdaI-YQay>0>rjaKX*gAmoRRl*8hJXksWMRRKC<A#&0P7*M_!^t!i_siIRCf`_|(Z{?gWfYPCk~*qRK2f)|^O;pI<8VPWAkaZPfcKC;{890mawnuq317;RxzxOLaDjZjAKJSWWp^0FwjhtwzRP01px1)Hz05{))PnfO=-M|7?6Yhb7`Jg47)SoL4x>Jh3&9CV@OEKu`q>$%MC$AKKtmNfB^eU^z^EtH5SITpvw%U_dy{uEkBv+_;I?X2<QXJXe*griqrGCsD7xtYQk3ctN$Q-~Z_yxAdfVK1psl^aa0^J1fSGCp826s})ms6VDc&UW{`$vlm1rQ0((9}I`bVUNC1)}IpTw{9xA!dq8V7uC#*%LsFlUJN5y?a>Zv)e4db9Z#z^2$uS!BuoT&7J`pdXlp!-2hqIsLT<9wi8v9L!-x((lxA32^=Xf6V~VuaKKl{h8JTQ9$_Dr(!%q%j||V<@SbJav6RzoTW>Ep2ulvHDYy=wA`3YNwNe-U{f@ZiH6dr8W<xezj-GR(|d>zigFF^(r7qy7o9OpflT-vV&?jcENVX4Qo$2v*Kg5cJs{^_I<8cN{Y3Ag1y4`4oKT^nmdFTFtR)*_Bjwz^`UgqNYA|0OEy9Eoi5I=0!<Kvvfff0$J-lWl)hP7crTBPYv0^4@f9&U}I#R_X{<>#Ac=kTZ8N|f+kkzQ@RtS1dHDjt*l>h>8533F(AE|iG`8ohs3b2e)F;hCNJcdyGV-lx4Pn+1NjCMG!@u{Fv&R<yj8`|NRG)JqIaaRIlBJv1Q(8QgF9_}+Wib((nWA$PQ1tu*_iWs%~nM1*@`|~MRy-ZSRmJodhW(;<<j@krn#Y@P&S%s4mX6<)`6{xZpD3#|GUwPPsYCN>nYu-C)VzX`XA2g1dkR^QIthbIrF^ux*f$?s80w@XceXrBrW8K!FzCJb>2Dr!LBPIO>V2<Xf@*5b>Rb$M*3fLjce$O1E)KM2YJL*hSSj{YLuZLn|n~%=vYs#eh3l~=Jm@)5AAVHNEg<^DjP)pF4iJtda0<{1>xTHwA*jru<d|=?-=3n;+)Xpa&*$j0AhV?<taIvhCN*<Cd^mHC;_YDj>QYz{EE%L!8fU++N8vl(z%iYU-(4>^V{;yVn+`hwOy{8tR<|S4s`ntDEsTvA7<=F|}vWM)0V#qL%jv)^Tfjd`}!u;Yb_@Ox30IY%*V|4v3I4x?Cgkz0;O{52;_iUjZ)4#pcM^QwKBEk39gr1R6x7XRH&J;G_WQZ2N)758FsDFAK0az-u6%7*oM(4}@jblP^t<KOMmgzM@d#b0LOS0Z-h<J~S(pCgu4OD@%h*~T{Ze1mmj5G5Ri#+`e!cs6Eu-r({8PfQ2hA?FLR>)ZzJ!-<xN=vvs&Tr{H9EeMdM?|#_dA?T(%@bSYeh?s!!5>5H&i&>36rc7zEaq@76n&N`E5Uxg3>(Z^`%JOk-1&FLK=!yOneJ$pQXi2^LX;RBB;2%h!iQ~NcX4Q7XW%K#Qhb!JP0rxq0Yaje)WWF9;mTq_W6FBsML9nf$&=nB-Eb-z;!EPpwyukW%gLX<C`@dYCmeS5mcY93HybTyd8|8=7Bl@wm~=Q2mMZe$@JLDu)?178VFuPC{jJ+Htk*G~f_Jmw2kBcKtXHw8z;(ePj0s}a-otdz7Vf#*Ns!9AH51G_)k3#k`gR0!A}178Vt~97)ex;YYT<4JzOSx~lDL;QJf~_EA$7~RwD!m*ekHurIT`xa;@&-~;qu-KCeB-xF}KRqavjd7K6wnx3e?!xDH%@i1o#So#T#$~*1f==-mSEh^-KvT)qPYPEivpboj(8ac-Lh!DTFNg9rhm9X8{<+?_YBS8OY-M+K*Xb$h@Q(7QfxVD_^w=%*L=>Su7M&;<a?)sDtZnp!e<2GYqB(iri>9NXgZ0&@tH=EWzu%*S8pR-_Y+~*fge{e+Z|71+-da8WR$>Ud&E+!FNk#tLzG>QbX={6i8af)42{kCIZbpE^!i((5++T@1fFdo=a%iOHW%xA`+VdJR)sC;-B_9&xObk^f;TFNRK~Wwhdbynvz_5<Y`cn;4ecM$(*pQ792&i3|#1J6eSN|W+3t-Z#&}YSHOAE0Fv!+kDqMx+RRo@hX&dS>wZ10v+Dw()P2QIBy3}Ds&=4FRQN6bXWNk4JR5>6&ZSFuvbjnvig0Co%eUl^Fcs*Gf<SxUjZEv%%>PsQHrvoZHVNGugRjZ*<ZAvT+J>ZA{wX%fqWX{33tnlZJ4mmQ?0Q{4`lhNhya+@n6%paMp$VlmFkiX8O)9Zn^Rv+C@O_A*Ev?XC087be+DOxys8X+?{^l-NyAt)ibq)=R+XY{qX=_!UHpj%&sA^VNUC_G87kXWdK#v<_qlfq|;@)1!>|5SU#dWglaJ53p{sn}on%^d-qw+1hguT%=>nXzuQB>pXDDx8`G%k?DRaJS3tdEXyH@?nZL=pHw&im1pE|QqEO?@YH-B;k;1S0czI(f}>%|?Engtr1CN-n&zR+U?3nKytw)1Y$^rss2(c}VN$==;kbl1vgkhOhw21PGB6(l|ZV8x8+fI<_KbLj|{hjELNmA0G;*qu(R$bU7`{V9*i3EreYWdbEdY-4!<54Z2akDs5^7h)zL3vVg^;3X92Cj93I|0ENGjn^OU>(x85g<mXPrXP1`dVJs#zlR9P0P8s(ccJpy3)UkV`3om|Z)>t<WH!V3lA=Q8D&Lrx1^c*^nHk#+cFEJRVF~FM?$D+i0v|J89zPOduq%Q!umjg>d12>O;DF1!<;oxdNv!e^Q;QaS<7v8X(+Ek7pMZxe>iuqG&O|>a;{V6`~PxXSI+IC>1n9vI`QLg@p5AdH@kO=BfY+1*Ae#RmmGFkB<oVwv8B@nL)6dzCet__Ea2M4zxUQMFbTawi~G#`076jReySDTFbL+1qGFe)!U3G<yMHhIf)B_0lLnU4R3sVZkb^KasIVaFulf^vB|g&3rT^5FqUD%+r)0A^4bDNf(D-Htvpo)uQi2{djd5`^}Z)$=4B{gEqpkO#+hdS>cn`=?tL)HS0y!`cU^j-oFs#s0R52iZx;#j5R5Q$bm&xM3&u85U19G{*2S_h#z+y0mwIpGo;SOiJcov6r`^%+XdWBVu^|$o_M$u?CcrQX1c?FDLFY#@M{r=YS#?u?!4TjTTzRh$zV;jOGua?dk9QhK_xxSbuJ-JDj7Pk+*)*Sb|m(bzV|a?TX3HE3nW)q}Q~gdCzmSj>7xW7n^7g3{d@Zno9EFef5h}zemLPG7^iLpZM<Tx5C+bw#}p7YD36{C{4_l25($4MMlHsLK4GdD+jP%=eA@n@z@PPi9!DN$;h~7{_SK;$mM;@N^`@BYb>lY?faz_q|o_n%@~+JtH#yMI;&<rk-a|M3@r**8Do8xQF1KBHL~4AxbId%6B|OPdX$O!t2|j7RH}z9KW&h6Qgl%Pmc^K=<E3UUEGA4a({i|pIKfI~VjF57amdag#j^qr$7r;ie=CS((J5#~nZ;*XY|<tU5I*i@ru;~(LJZmBZLrV^qHT6M82!i#>fGwP%)lbyvD|>EhbbWm8Apk5&d$^;QUv8|0zvLOkKKVVp%9@LzKt=p_b%alwAw)eAPnjFkwzcaH?XC}eL@`$X?lvHKxAUFnC1~CUx?j^v>%yg#J{{Rk(*Hv_V)gaW`7ksm8e>WY>h;UsBEgk2@!f5^xU`SBmGH0u#hg<s)dJhq3bH#M;xp@<+&mh+X$hd#Yf+7Z7S_1s%tq{{L7CJQz>qD_e@)Mi*qTVHJKn6{YGI{9}c^wta&dH40$vkW;9NNaPOF`8Y8l>5?wSPg=<)^YL3UbW4$M-iwQXt3)eqjWWmR!BZwj<wGW?{qtKD$v`Jbzx`w_1tP2vt4rULOZTwb$Hm__bB^rbZ;=<i{kKOA-TBGB=^&uFB8g3~h<(?ZQjYtx$Y5&mOjdtizA1ATwL(|$eflf}DdhDa8tjzM81MKjqEsRIf{fLEYCR{`Vg2yb$N`}|Rm9Tie438uE-a9CujLWOxm}CEYL{Ri*gYhTJmFuPWnLR^jugZ=&mgM0R)q%C<bQxPoD3PQE($Jdl`@$xD84x*oHXBD%m5Z`++NO-*SnP$1c0|6qOBBLNNV4VY)@sv|16hx+7<A;3uzuhlT;=J%Qf90z1$tfHyAT_n?;W04;{{!p$yQ}Co|(n;FH(}`yo7`z*e(lWaW3#(71TqZ0MU;j+0wLnqg@#o&Q}W9uWwWQCCoOeVNL2KD-jkL+%MG4D+3i&?1gzKNd_KCgk+pT5c2yS;hc6$TS22{mtPe|N#m2hM||xPZ||m^-R`Y~s$oi$yg_YQMGV=l?tVxmINK#c&9G01p$)l0%xX-tEB}hhYJnJF!Jc8r#hB_5)xrsurw_hFICR<}>Ds=!vMFWU5m=w!jKQ3O=SgeoM`$26v926l>`~;jN59ykx~&trUWnV<p&jm|M=xD51Tf%eK%jHgsoW^D!BGddbs@$vGL)(NPpaW4&_rBP55bll1`pAEpR-36MNs%!mn5NzG4$JXydM*0A;%D<v^y%o>(w!2RtuL0Gs%~fahU5t-lohe0ZFK%+NnpP4y(qU1Ht}vC!>j+xZx#jEMK))`Vjt`F%|B&*~3yj#FNp_y267jI3Bfsd}^>vmr-}Oi+Al>Dr=DRM=I6G_QGO6Q=w}6<ItOpflUN>&?<dbTrXCS2-I6VSjVar40uG}Jb4)h54&kURoQnPW!o2iMPs((-bcT#=MkgM@EROCCKwHkgGiP>1*^8#zKy<iv)0P$Y%AN#di1j#6};{Cjs#(P_~ha74IH4Ie(BL^>{h17IUuhj(?h|PBKQmX$Mh&73ssr2b24%1LGAdGw)E&5iHtC=+R_s4fYUGlv@k`3ZHiJFZq(6hE`;d5q^r$Bjn0ti8gq3)it15n8HwtCw@V3s2i7lh`(pB3K1Y$S0|U|{M)l+1j!;+(QDYaOLmk_b*waA-mZ~cL@bPpMBGof+WOf}w{}gH0k@?ahlVgy!3(?__AOGPM7s1ebY`!2z>>a-2ufFqL#$j2=S;N2TlZnEBc<ELd-m*wcQ{FdaHqr*tPv=C;4OHrX(>2~!2g6|&y7-ik{FBe0UorW~qr9}2)3BM`;4Q5VeQrnmJAU4T+Z_y#h4<&pC@p2I<xbem>ZrtvDJLTvJUY{notVj8Fq^BR$}H$Sfodv!amVqm^|(52K(j&K)tjQ+&=cxb7!dR8U^42((f4t6I5o>hdV|U4r;34pv*!`ixNc=Mp(8OP68Lf8G5bMtH(FO0D3cpHW|Q5|ZX{h@l{k$+w-zQLIFFkm@-D1iA^Gh#u1r-<M|11YQn6>JiJ><h>K@J?3>0RDtIL+d>QD(JAEd!&>u72X8gSEjSrQ}8J>ZE5NIjUH8l=7n{ChQ9db1p$Ik7>)!HFr!`L)cRtoK@M=ntqGQbF@Z+c`C{lg3p=t$5gQ7Y81ihKsKB+TtGjI33rW>x+%bMT}wvwWG0~SX2^{()BU%6nZ_F@0D&N&!)X3!D}f}EKz)6II-F1fY#_D@H+zq9Ipx`{GpD}V>=A#KRXo$-DMG+$f<C4G6;O$SFXGOJ7E}#WQ?vc!*<aw|GfZA^<>wP^*lR3Mg!5m6V$lykOh*w^T>e=cruR!VC{k`Wc!rw(wcegb3%rvNT;)Y!6y>gj^;C@<ft(CZdFGGcK@I{QVul6lsjbC$iYE%dG_=Z$$%y4vv~ExbIUwwz7>&CxsJ9JuxUSzRe8R4ap8W$f{Z0GRUQ|Wdt)Vv+D6;zPbhKIciM@Hzpw1Sl^THtfIFeE@)SD`I{4uq+S^Tk*$tcbEurL)&!@dA`9H|v_Nosu+GiC#)21oF6cGF!694H?2NIp6I-<g}mU9TakvPG}PIgy?3=SLn&;mCSkwTLp^d}p6&lGO`wDu_h#l~mI8b5(W>M$!HM`()-^{s@mLtg8ZP;l=N&vi|4aKNJS!)Zu1MHmVpOjy$o$Az6|FuTuT$_}bj2xA41v}{-%2g^SrD?q!o0oo7sd8E&^0mDNwfSr3h_n+<(U3mDk&6#L!(82@lPK4`u0)^3kc_`l5K^uyF-<7>$M~SFva6Qu@h-fgBh;y34qwlH?Q%q3Z=7Ogs_!~8boh1nWXEO=05(>kkY$UH<18PtPS*PIXhyQU`f-3gRaieA>NYRSiT2lfUP*VQ=!h@F;-kSv21D*Y=Sj2!pfG<J}teiVgLh9MSXdb!9SFH7MTDJMV7bs=A<q6!Gj|Im1tI-BhCj`_$=cfsN<J_lB%3EX)6Pv26K)NNkqjAxZ4MaLfHM>xmfMQNHs>$hIjm)Z+?_hJX8fiQd;k*R3Sf}gp>C;z|gRiE=e2h;xNnz3AUHMnk50}rQwFO0CSCQQ8Zl*60H{A+*M6*ucsCfM9a;?QgS8Elmj4XBGQvt?5bFTpkio8b2=@=LjKpyoO4n=)dVgF-I`E;E8fnYiKvza=&H}Yfm$!3AtpOW}ih$cf;vn^Iy(MA-^o`l}7s-`Lu2wpVR7*FS)`Yl2LFvhZSH<R_CWIToF6Qg>ie~4O`=cB;B<Ge7i<lL{h2c1aqcZ5*Q+zDG(AVP}a_M_~=`R$(mqj9@pwh#GzV8Cr)^lB+!`qAwcIOl<9j3uj4Lk&Cn!W4oT?&S!?CNPhK)2*qhH-r!S6LajJM&HwDi=cf!YYR>)DR_cW8uDsTL1o%^a*+i2yF_ELs{xIvD4~L2srLcT7U!+yM|VSN@;Jc#5(~AKTkYkcjMYIPiWYb;cM%^W9D#|g8~SN9AtjFrLVm&JrE@v~au6^PY1uoT8vIda1t~P^XpQ_liDOq*>QaW6>J1IpqzH%SqgZI+g65XkOQ(Gec$O(>xCC9ogXkfc(+1gK0{O&XV3JKB!0xc3?m0ABKltvY`65a=h7M8ovsB+y`xGrV%Jv)ntM!Ge1;DU3C=-L4OD%!`pRxUmdTad;FNgbyIee8g@S^i4S*RKs)2^wj)c*W4;nkxM7?H|W!r8Y7s_7}aLx18m`$BGHFUI`!$$UG=CCgRI>_oL;|LD}zM`xN4Q|67nW^XPAg(f=uqMn&Z(R79w4O@V+@!;H`FRqx!w<LQQ8Y*H(Mu2*qJm(&j>`+w%fPbBnutaQqV>oqG()h5VCUjA5cVXliSwrE!4P1r24Dw$vlsIa#Wp#s8a#a@XkJLcj7L&5)jD{6bSRY>7dHjWi&H&mg4Z@I?KdF`UTmpF4=FTxm+M+l6(0MfwvlXnoz=5z1fO}AZ<x`to&W!8S1>Kx$Bs*6xyDw|ynK!HF%ibjs-T|F4Zfgtbvi*pO;e@JOUxJexN7&}A7RY46;B8;#AQ|^^&%)TJ8Ymv4_;STMUuy}Uv=epk90n1OE6}GUJDAqE)egck>5_UoHljX{E5<BH^WX)*dPCx;iB=BB^ckF;;Gj?@g;TpTIg54cMj{<(5BDMT1?&WHhtpvxM-(W}uV>Wl1V(Agp^Ulh{#01S$p)zS$SPncm)tXM3|}7Il^d7HZ%>?3OKHLDtPhW@-W>>Q@+ojNzb-Vk$Es{FNVmX&$Cl!d$@atoRHce<>FV!Nx{Q8inVoHn^iPM}Z^7FX;n6PVqkZwKpKvo#aSqNI?MKr_Upr=@q`~yJ;SbP!rDCwOXJ$Tu%ydwP;+NCIWLDICc1EB2t*PFM0;R<!Gp@6JIeGG)kkdDNqPU13WTY63UF%sAKFqzNt<yo*o(?G7tb<Ud#Rup4_$Q8htJ`4zTPaIreOVKWIBK_A3;ME-Yir-ME%$YlV|MKvo-4&o0u)gC>p)94y7@*E6W9gt8SVler#r*d@i;I@F6t6Z+^qQ~F+s+oierrHOXIa*ijV_b;8TNqC#GBj0Wv`_<~~DUSyEEId00XIDzBh49}%0wd3(WmY|33|@^##C@v^iS_(S0ZMS5(yMR%y8yiU=_Bk_peKKY>rIy#DuoR2-m8yP0v=R2y)Alxi#3$xJhekxZ6%7P5l-mn^w6;z<|JGupb{wp9!k$PJ}BRjqj5eB%40&VOx$wKfGz{z<99#e};t5}d^EWDqd3nxpvgl>OkZZvn!GDZX!hX)>%TF92@TBrF58Z!L*94ZN}&l2`oC&%1qj8L8zB{iOK5ZwB|iwd1NFQZGz(s(&b5JcL5ce{gaPk!?2i0TQC(?;1!ghthz+fpBT{+9?F3qY7Tz*upm=81k2I!Ed4D30=xH_7oVD$tyyJ=3o>TIV87%ez?}nnuPOzTxO0dj7(J#4xAzPy@fOhY24mw&_+!Q9_sePCCa6={O8<CLWG9$U;%nkb{4DS`8vwek=M0UYaq0BuVG^$1n{HIhzAzyQjOIed{0~^<CmE>Y4O3`%wuWg8CvYPSt)V)+8F`Z@IyKEzHcxwM<$ek#i!9U{8lJyD7eN>|I|z-V_4LaVG}P>m{6?@$W{Yo|?*F+H6)$mR5d_?8Ow8o984mxP5~(fl^Wl>T!+wVFR|{6Y`5pgMURsiZHP60(&fS$cqo1mAvOg@|)fu&<n)p#d9#wyEYb8Gh;pYl`;RDDvz6!=)XnGr^R1wF19EzfVXXA@F}c+O1`_+J#<ij@rwK_6$XxM{x^eveu_?nI_)tL*UEwFQG2M5)y5eaEaWmTY^h-VZ9SN*DheLEX|aqa9TXg=T#sTUxHCvP1Lz`xC|hg+6J6(iOrKXf^yJ$JU0T+#A7|=>i5P$>zLF~`Lcm4UQtM<15uXTo3v}bBz;J)D3%lg-$;nNk9?>I;gjNvJ8C5)?26GltlQaZQ%VKqGQi}k_8n6`=u}lRYoYd%#0b-nK${UJ;lHYUMtrONZc7I+S4CV!a8sawI;Msf8?9Mdqu=+0HPC$d?X4_>;5mbb@4$6lwrFx2VpWX~$HAr_)*#^)>9`Hc1GoT!znZ3ySxSM~M1wi~HMd=x<$+TfMj!ht(1tQoQ??a_naY$mjk=|ro5x|nr0v9|=MB)8q?^q!lsFRIMNo28tR$o4|bz3VMj)9WC3(N?x8&zY(eo?tX3Vs^DZ3|GJ0G+Na5q&f@20>5?okp90a*LR#^;4jK*h+fg1>Slu%SmQBwv}RA54K5FPSABjq2LU_>isDhv=D@kstBDU^wj067JPj6Slb+cwIShI03FlE<un&MIwLPEg%w{%(4M0fpwKiku3H*Cz2SwVK?@>jO%4uZBFkXcMAuksyHSEu*DET64#`8rr^n-d(HmhwO4dV0m6L#S>62uf-{gbQEBRqJ{iM&#K5?$NPFOQ@{(yLGNi||X)Q!&`(Np(LE9?*PzXp)j<MMlP%fTogj7_f!S}mT(k*deg$?U)7jtIDheyIn{g--g~M}fx8i#rs>urxWhEg>ZtR~DrH672mbSp~2Z9panL%*f4P;<HhR0}3tHXI<^RPh26c_A;8~JVu9vQ$uSw=x>*9BW1vLBq!M|uYC&`MVf|pyGnl?^s>1NFEFXG*{E*{GujMtaD}MBV?-)g`7{Gr!*oE52h7rp^+P9wBAa6lm9o*T)<Hew;<^8lELN+6exyb|_L!pZ5##1xXXwqn=Ah>U9VS3i06!Qs@GM^&N-Tg-Lr&^s(1z)i>@??S$sRPO`?4CSf#v@3D#jepKE6MX;yG9)eH}3G*5&saP;jyf-ogp)7V!pWVahvL*^5-eU2)5~ntHk^P=zC`?q`g9$faRMV47`ssLKQ^We@Zxpkl65tyPoGX9x-j(|jh{&^%~w2@GFy&WKuqtTh#(mIkMjUj}zRDH~{6v`&`kgX1p3W7Mx1Yn1>lY9pE080KSQOq9C<+Yj@8%p#E`Yl>T_-H}2iI-O&b>VuDGkxsRt(kss*2?8a^Y>F$f{mMpr#k9Gw)BBR!kd;@|Gti|5#WgHYP5kfRJJ|aFQ=Ka}mad4)i67?V=d>9#V&2zHTgY#V3nb_FczjZi>>Pr6nNm+hL296YNFsOOVGeu4oEOz>@??XA_0wUqV2=YV9Xtw~#B5YL$iF;b+ILHjS@--u7kViJe1G74b?0#r_ufrztilBtHBlJofsnmExPj+bm|`6c%nvLTNv&Z4JqD(`x=+Xpo+X%7E;WfmgIxFPlvcQCYgJhnKG-@QEn3s?s_UI-fPY=#Cq(oeLh1vPm_>i+30Dl{nXG5q{1xJOChMj&t%+)#gUUxFfBN{ET`YCU?v7q*w$V*Se^T1d;ncdHS?Y>u2ILW+KaVUzs!_sC2%jmzk@wF3(tzE)66BiL80^t3KB67=MwRExn+W-J$kP&WN(_8PIx%v3pNp+Vf|oo{Y({^pj8=c41fG+$66<GZ96oUK>gSO_j|uJ3^R^1xowA@@AYvVeXL^8X0?!Z>i1emFClA~kg-Cv91SR{MWgUXXF&D9PJ?YG*_^+hMSt(Tss2gP+>5U^^GD3`$Kc?JW5lLA(0i-+zAk$X8&nS;87m;_6&ET#?U`dGVz2pXteABHZPAO&st4&0CzSb2G<)FJ1n*3vaytili2C!sLSY{hZujcPz`g2<6H80bVSS>r;3GX{)8SN0~q;i5~Z+{s2+3jHTiOp;M1K`LbsUncL?+JPg6`iehsi!v`gyY@+ys(VCeoGMN3<EU54-+2e(jc2$m_C*oHNKvgn@(c^Ejd7@G3TvS0E-W)lXCYh!%iH7V25u=p}30QDQ3U_)JloEHfw}TX?J*2bQRX912NA`DKxGuuFizN{#+pfAs!SSo@o@?GNjTb@3|c=GChEKZ|}h|A}U`JzJ#r09#|URXiZ%a|IOT|uq78PG)+)3@kOoj!Tuw(XZl9fxiQbgzSF%Fi)pjWgmt)>94;^RtU$p&4I^zapv9p+%u)4`R~9M*=8~vLHoB;5OgJ~17jJE@uM?m72Ig5N5nUWtA)mLuzeZTeyJl~p6JD-*K;oy7-IyyFgij34xa~5Rne%Ehl81KjQI+JYum5S=?o7_0XeVtjAfI~?Faj7rERkAjeSFD8Ca><$ANXRQ%tHUcThA9m^fbw6K6Sk^|4O0bZ>cmo29HM;NmHODLlDo3AcHx2Al`ZlT3c4Xx#E7Z%-SAkEgAf8!k+{H@s>U9_3RQ*5X-vW<5l-7I&gNg4*m@4@Ucg7Q+y>(%1Mc$WcKGV*v&R|RE#b#Mqr@Pqn8j^&+paPjnJT~4MV{w>7&dbwewYAl0j+`B(V$RPuT&%+grEg)RALyB0L`j6bX1%By9bW9EXs=YBMzCL6<iynnSR@i*Hdfh<|qfo}`VP{G>xZl>613XNCr5E)*{VXK7bJCawIF4@lKLQ9Ug;k<JI2mDb}NpfVWQ#Om$bLOc^=*PF=~+cT10D1Bc`b0|q6pBJW5F}4;%IB^q(4uFaP+kCoV7{E!PTAp#7ykH*%tRd+bEUkWlkBqG~!sqd=k|H$c<PCrkpOgH6WYUq|=GSd>@SB&mIr4zu`={S=k6OK_;ez?olNYImZ+~fMd*6?z1)H!%(An>x^@iHl@)l5;-_J9HP@xZSmjTd9=Eo7n7PY#OXa)J}o_&zn_A9$49fQgK-&jRUkx2-le0JKSQoIuTwEJ)he;|gNm%*Qqvk78AG1{q65_Y?_QmLzxv*q|=s_D?blSI#yYxyBEX9TRCwz5MwVnim<$W)Pkq12~Zk?69R=D5MLBz+GhhFbO@#QKcmtsI0kL5T%OB|RN>XX@C%%7dSs6hgw%O0gr!Ro_wM5@v9y8*n>GTDHe%MF){#s>>i=<pPciKzE`oj0ECOvgiPNb3|js0YpujcfgPo4&8_wJbyuXCow!VN)opI9P*|ptQO-BzVZ@6q249=q!Mf<?jEbE@7<nS)HIF{X{1_6<-@xW0ksIGyk2nVwa5EKgUk)(TtqJlT{deC_0pkDJ3sMDEH4hcc<9+~c%}j8<x9k_>i3=!D<MU!1ip=?0`F;SG#ypb$re<^jcRhpTJpZ}{m8dx)3KLJzze@Z7Wj;fXl#s&YS&xcWbXntUFu~@FV6SM6ZFcY-cS82->VsKrQaQ{K<r~NRYgE+ffOdf$bEAzG>Z~Yzqv<ckE3~2x#l&*tA%yvI>Y6Ll+bMl@1kvh!yk@3!rB+xL%eeO2Jw*2sa#H>2Ua=T-!ptIj?Z<xS+<J?#7_nHpk-0mTPsSfShekR%`tc=tv#T94)`nUxlr#!88XJZi-$nNWpZ8cir$a<5vO{z+^#O<ct5P53)g7WV{xO4<comzX!({;L?A@Jg>#c6Mm}*$OW{}1Imfb>Fkp$5?$EuE(=HI&@&qbf^^%dm@OiUoMEfVE8NhXiSWt{2@zLP7zzGc<6urv>O<zRUW%)c`G~no+?U{^d0s3tWj8R!!628K1fTWvg@^odNGG(k*vCnIkwnWDSfsjnDcE)-HvIY>(#t1`rf85y%0V2Y|JQ0}((xQKMzS=p`wgF`i3Py@Hy+2nUBY)`-?4I{2eDp!3O}5>T>GO^J!t0(cxPPB7_A2NpPPc^VS%r;`t$=3I_~GUu_UqPJcpJJ-LF!88&$U7NCwyM>BFblhI$;I(tg6C=q%r(Ki{ga#mv|u>Dgowekbcq2@l6|}hkkgNY(qYDgGg3`UHHiMa8-7?S_Y*l1wk|3zqHuwM1Ya@`?>P9ATDY7*{Y^%fPiw%;<gLGZ-8%FCod+XyEaZTz$j<J_8#-r#UyGP0-u7v<a2p%nZ>H*L&|5C{@C*|LNf->81gQPNsFN~8QLaRdt8%(8&bUhWfO5tq>YEaJU8$%Rcaj=ZcuZU3c?-00yx|?k&zF@DJXNIfynqbwQgbmO}QU9!l+PcNw{)uk<vk-o#pQ+zea+=2#@|DJZ6~I8Ug}+Go63gcO8MCb)8L9Ur(lc%@l5}_jNpePWsqxQcaMIq5ka5i3guB^4%>2y)T)79Q489>L>vU#4A2;yhPT4F}9Fa8iQmy`#0)<M$B58O<6n;`RfeR^IB3GqVa&^o7)gYlGR3%%A{fN2&mF+c-K%G>(4$EC>!Ij)gJ-7{<j>hDH;w&@}C(EX`u?)N!y3h&JUqVBp7`Xe*YCNT5G8mI#Y%<on_)cgauGR8Z4{!-oyM~TU$#KR`uyVb2D1GlkLGO!h@_QnRtj1ri;2S8<!y}KzrB(S9IRA(j2##d$O@HIKh%=?<-6404Xp|842S`F<fnn|L-gic7e>L<c`t5G*^ymaq2(7R+>y!05=s7D4bQ$0)5eq<UyjBa{J%lL!~ehn-SOk#3gBX!%M=%sw;cWc?@}@VYGz047_cw@R_2nUu-@gw`b{4Of*jEr@!jf$Gw&sWzsMX+#5~_Wh!ri0Yq6ZH_FxjVo74=T;%jbRRY+{h){E-X?#gzWJO``#Bmh`9rh_By*|3cID>g3T*;97Ty6Bta3RWSR}Wluz~$J?Xx61`!{M&Z6IA$S&kh$>0JpszEtET;H1U%*KI!B3%^pVq%Ur+x<(mSqN>(N||J*y6-zs%x;pKi7X$a*!9_Zm%sW0nDD5wX%n81#)y}y-hVE%^VP-x2&1RKta*~K$2`o4s+>a1p8L@$<ds2Olw0qzQHZvAtpeI+ccO}?b2;`O?wGM+cyUVidte(|NOhYlFa<CqwZ^BA>}^hN&^XY0tE8WG}F9YVN2Zf7SfxN?A~L#__+Lkrq0_BaT1*-Rj!G(>QGWre6$QL>2Ps2iris<}|aog|$QiAtX4{ug3OtsEPq?WwO}B)Or4PZ~NV_r~urIX}bfSf(ZnxL!UIUBt;R@u3Xoa!8m1CQ4@jfP6|pNKU#n{~Gi`1Sg6I7@6ZkIcPrF{fqVXJtn8+x&hvO)Xb83%o2x=9=W<8sxnrD>6CJ7@sI&dJCZ@s;KvUqUS~{8HqZ8Of{gW8?MjixMlC0WiTUZ^-Qs2?s{Pl8wiWA4)-QlJn@t;Qk7&JAib3G8R>_=X0&$!absw#xy3rC?D2_gRQq*@@_j&6{0`P%k?jS>bmQn;wYPO+X66?zrNK5!uYHWog$lRby8(XL*NyBVW8d#-jWjrKk;p6l4p`i7b4t~%YKwx(Tbq%cT6}1bJgts9ucp-RSaqsxs?NL>5vx<R?h#$;5YBZxhDTi0pCK=Q`F}~`1?l)xE6|^Mif&?=1Z+Z?#Vgt>ah#S*KFIy?R{uG;ayxl#9!0MTpbk4p}aOFFoEJ7f?@M-9AjIDu66B_!Oo++cuck#GInoV7AQ~DDZcM`dMFJ<#))r&NaufFsJ`j=6M#L`R`<k&h)u~=-W<jcE9{yWE6X5SgmRUP5H(6S7QVPDq9ix;2}4T2|&Z-Pkd=_JBPz$mJS4+)c-A>7}R%LgejAnh5hnUn)J<{HzYTBmD!s0>+o!r}%72F*{&K1n-%O-)VLUQ-MIc`a_y%p#8D+1yW2Q>MG!W6hmw6(GhKL*)vAlr1R49ZtIdCUyRoF^Q8twKW1`i@_aQc&3~Ks2MtB5=rEA&KZ=-!&--9p&x0Sycj>)3ZkT^lAe^4B%9yhlKY>N#m-P2V(s^WfVbZr!4bmZQPBOdCKYW}0huX@{wPx812>Io_N4_38luZ39KT}aBG}fbE>o(F>12}#M4g`kp_CgvhY<c*xrw;bD`w}!`P-5(Y{sX{1YkNDY*xv);+JV+BbsC3(P-puEN$-<!-4QDQ99Ny4F}^{!xwY_rd6;M4g1W83d8+J9m?tH<DH^lA`p(1R|aCht!s`B$Qn&ZcmumBOS$n%sAwF}u2eBg7BUF_Fpk|@qS$iQ|J@3ljC#&Bo*rCsiU%s4^i3zE2J)hu4R<ykI$x7fcZu*LxWX2wa221@K`xWERgmpM-Nx4DP}1~xHdvLg@cSJ)O~3txDlxM(NxqvAOCU%fI(ck(SIvop$tErk2%&H#R}6!8)*oCloTT|-A-|kn_h9M0uE4X{<Onwh*Is6)xOIB+*GepI426J#_^c#cb&InQyGcSPbz#xj$9kN4PuH<_-Yk-6IfT!WQ0OKq3t>?0ADmX4PMF{D_1!Jy`n<7BSX&phyx>Bi<Pk2#bpvT+E%T39*Ba8BJy>_R06Gg~VPL`V0J6#;cs>QQ{%MKORYW=t!U21}`m}{GSbm}h;KvHqieX94+<pTjyz;sXC2e|Fw=)TnFOq46XmEW|n<lce5MvTc52U0EbI0O`d;o0Bs7&fi&ox}CeJv4f5u$D0h&K*Z4&TEZz{cc0dQb1JZuQlrERRZ4UbT3N<ZHNWPeDWD$fhfJP4uAA5It;7j@VGSGuJ9QN`_%R0<px2iq}d~c;z0(qI2#CHl=lyeKr!_iXEdxxz%xjw-Egng5O!N3FxkvM@wRWj3aXWr9^{Z?kuRWbMgqmj>>yLHeYa8*%##TuA|t$?yWqcY`K=RPywkpAVuppXHyl&cwkzXv?zt2N@<S5=S+5OL&2TqTcZafm&SZU7x1j4&Vc;Ekz);egpPq?p$WR8A?Wa@Jb4CnF@V6~apFe7Q#j^<lj)^ddM<;)INYhp_CQDL@8cfDYF+bYs_&{Ln-OA&_pC~8f|r@wB{Cokkxz6*?%E1jI!+6LJz7}0U=AiKT!-n|Ch>Y{7jN&k?zYygyEtc;o$9S0!6a3KtaaTku38Ce3$Xe1{TJ4+g;OqRI&wJcYP#sO8qUB~ihX~rn^ki}2>YRc+xcdummVpRK1x8MfWr?8AXL#-@X|>cKFumEtBv`ua!KEjby_!pUds9hR7CfVy;m+&XhYH$N8b;Y>IhFPw6%rk_=-eCnUTt|q=Xo2h-*zkdtVBN>EQ{D-VX<~Mu-H0t*J>z+*>TSA3OnGx>MX<rKZY;#!7|SndaN6mSB)z1@oEoTWSGn1}fw-IFZeAy609}c1IJ(Gdf+Hell0T&QhnT54pyrQIn2u>ynv|OVA!6Sp=mNu1Y&9R9!pnrARy^lEm!V6RL{k6)=hp3b@6v!GBf1SmXb#uh`aXgTVu^c!e+0P-}{}qW>@SO)m7z=PHE*!Bwx4I#KN_CD$fk*XCxAo^T!!3`LV}@FmK7Q*j*!om3=U2fPcMSR40@2QWk&`qITPm+yiAL^OxVsZ!h}8l5PrHiqf4Ax6eNg<*F9oN+tsfJWdfRlyAY%a1;J@EfJ#b5472zYIa+Qd|H9CBOsDXSx1w-mq&A;m{&e5paKkI9<5apUc);Q0t|WljldcYn^ic@CWI<2XuifFlzPV`ebs`MBaOx9&6X&>a?Movn$7=7H!BJ>=uXY94}p*V2KsPY_NeR2q|!GN8rAkUC$xvoN(fW_$%nrJmn8e(jdLAupgqF){rgst*ppSw3#hFth2J|56YGQdF-{w#)^7++=`Gq1jT?$kIiVazL_LEH9`AC7$)=;O632~O76zqlwP@G{yDTF>poo#{uOzJp-<a`yW1Kg3*TanT!0Oe^O><SAQPj$YdES7)%vhSXz|~X2ho~|@d^Nb8>>E6Z;_IT-Q#+_dx;Tmtg8!+lXV;X|EhlR0(WbP<&1DOTlKqP+5&>x3%W6_O$fpuL4+yYCeIlryn)(t7(}j*A8|en9%ABC%vGcioGu$Q5Zh4tz#|*X_8bsksFuXPI?Y~g2`$X%=!pbmJ{0*Ptu|T?&+Rlli$qnA)uYV)+M&8X)f_Z&6aA2DM{5hye8y0&FmU#I<r0<{tYcD$+X<1$mP=O$y6O^^Va_l1Gesuk$gv4Y)QHysP80)D4)dfUj=M<%De%HyGz~33d`O}W#Q~Znvc8m!vQR5_a-=MWgXn(HTCL>B`Ce71#E$xJOu_AAKdkFC$#?h2`0elJhb@D{mbk6cYAJq$U~w!Xz%uI){R}Y<C_>}KbLIy2d8A)}9}|#*o_d%~0Wv{?`XMh{^PJ-0aaY$4@rCP9v9Y4hZF|1gRH-Ode#iv2SR<^_;Z_3Z07z9a$;*lY1E)fR=df7;Oh5ofDqDRSnE|sA4DO6zkSaD#xYLP3<6a&f8CE=DRJSsdoUfxnf_nycG}`Q|jfu|!6>FQkgpBv4tLv+c>ezjLWxg6@?ay!L!t`16BM@+h)RY=}*dT#I8PKcbCvNdD;Mc{iZ^ncJi!9w!<<A%r^Al)9KY<R)(nq!k^=RDms{z;~dLrp>g_upSBB?dwEFphg&pXOWb%2uiLKq^iHdl)w#ANF#C1`8nb!`SyQMXCh(>@yru4u;f6rG};YKsC{nE=<`tcvW{VDfvgM7l)*7U%#5w57Kj!@yG#ohq_^FDp-E`i+o-?>+^%Y(02V!E1UVlSP*graHxCgQ9LaG~SO-W_@jpXn#_i$0EVPas~*<4B@+VcqF@P&4%MIGC+M)C=~{#2N|-O0kH=?0!J)=Fy|ilDTsw8+LWCj&_SPsQwM2*nvhmSSdfzu&cP$$EIJ_-6Q+OSEAKK0J`xfkn>=Nm9$QId_O7(K!N6a2N;dFduz)*iaK*~D-k>>kt9RGk%UWp<`Xt`>TloVnupz|T$xxr;pIas>89x4_vJZ7aetkO5>JtK{)mRxSlhC{C?r?W49}7}(MjTwxjd8%Jnr3}`^s~b?47S}W@m%;g!HnVlx-JQuq_En6;nkL8=f(fgo<htef{xPk2o$FD4`O${&aYfD@*r0JZo+~iT%bFsu-i;SqD6<A@}H9{sL?8@9o`yLhW;>!G(3U-c97uXJ3b2KaIFvIuH7B~xC~LwK-hfUDh3}1@pWjD#U*XHSz)pqir1gYS-(nwyN;8`^KHG(c*$h4euDh{iEMRCeVr)2Tx{p``Hg5GcGTbG)&!OiRU@av&*Fs^)wdeSb0xZWgPYC%JeRZ+=vw&8fXX8&9C)yhs<;{Nmf&g+1gCCR9ioe~sBwME)p&}xq=_+KCqX&X@-68wL!4AdDY#?lC**FD$cv@>hD`U7Q;lXs8_GYLriSd4mS=i|pPl^f?r)0(-}&tJ?%3y|Dd^WOKK44IGfWwHiAz}Q3M>g6ZlnwJ)m@k4Np74i_Nv|>&j<&erT^l@nH_I(y+OyKwv%<Z#G;niA0*3{X7>{}a}N({z&@@7^t$&uW|0$!XL(0h2_EY9!<s5sUN7o2<B!eM*Kwc@d{O6=F(YqDbl_(ZT214AD);b%qH|fP)dFEdx@&Om40|2oMZ;-%<J`t$A8|XpKC&^ixyUx?))PnACjRG}2%^fS1>hl(#YU9j?Feh7dk~6#lSrZLeFrh<Rdw{c#WuOHCakn8(Q||Tpu2h_&*FAvTFHwP7(x_nz)(kcO|>GR;v`BQ%~}~wIxT;zVX+iP>!4Rm&V+QuY8Q+^KUmc|i&h#yh4VqPACrCqcc<{4jwtDx4XBGia`|-SJN=u|M?QFd*fHB+16#ZJujt~^-FCr<-%6f_+CMT~*{^LNs3@f%nb|Q6mZ%yFR8=m()rp_RCer-;9prs?i1hMjoRh0o^1V)GYSoVFUkD8g{MC(NMTAimoFUrHHp*5(GEIH`>*X!3E%g%VJfhp`qHX=w+NO6kO9MtCr5l)izU?9)JljWDG9Z};zx=XiFj%1IZUU4D;~thFpkpAG{GAiDFLoKe!20YN=mJ1n0}~?^rt3Ko)gjFqr&RmgdY;05^sC9K{P<Q>381d#TMxi!(^cglDl2UzpIAUn-eOc9%`Z5BvD#Tmdy=QnE&}vhaF)W`u~Jp-4PM=4r6B{t#=v+NjHUMRrbH9uXdOqMTeRa?17`BcCddv&uC;SW`cF6}k;98)Z$t{pU1{*Go^rz{ZJi?NaVhXu{M;6SdqYBpk32420)6xA^_T*5O9^P~-};ec2pBaaUSgfikDhy|sQ1WWi7oGw!KZ2J;_?+lsyYKgmJNv&#_;exk=;3Hh@$q#@S4bojhR|PXd&bCM-yMq%o78kX~fX`L<Mu)GHt4sjss3iu&UIoU<rEdcEw!Q@Os>ycifdKD<BHyD|7O0Ldd^I;j3_I9Zd_-1dgIISuM^AfqgDqk#MmRfJK1ZLeO>zBpJa5x=<fln9x~h>wrF2{ciLs{;61(m7Q6)R3i%0g*^MVovX(4SFNP-QX4`A04P4E<W7lz&k?|r=eQ#0kP04EJ{P%`<Uy854txR?V6?0eEpK*7X~`2(xcBzZC3n<1_DcfTgxo&p1$f8--&LTzNfmGufrQrmPjw@~N<u`H1rfq%dcqeG6pX9ydzn(Q^Rdqi>|L(3WM{ct=j7jY{@M-1Za&IKwP+RjYk_;GO?rt!nnC7w!vEGUx~x?1=|kbg5>41f;u*V_O)A^yeFjS&z+Ie>i|UEm#h98A=BN8QxHnN>e3Rjz)Ad22vBo7ygv`1#R}MDPtweKXJ)r)(!3*13j{XJy;z$t!N)tx6>YxVrd*W5}xu)9lOOdI1HiP|$vSKKS@T{#c?~g;oLVnlPDnilw`mqq8be!8J74(ROjYSmBqR1=<<oY@W`>Ifo+X<70LC^-WuH*z4@e9|6!N(K4@6KGoyza8Op5BvT3zVdIl?7{=(J&mVqjbSuD?JNIus#Y9YZvLTJ)Y)w9x@3O7`#qY$ZYsaC8V0^2J@?OKsvcM_-sxlGg_{cB-EuapTb>^esk(?F*Hz<)(}wqK};gFZ0NzRycd$1=B$4@<LBh0e)V-kf|3jR6Zp2Ab&zyy2Q4w%iu+v{-=aK85CTa%OcE7<2~+eufbl-^k3wYUKTtL0<pqQmNWCx@iG0wWejFQ^m4&@@X&u0ai~|~Q-Y2KS9J4Eys~ynOG&cp4@YpojOSIoFCwu*R*bZ*PF39t8pe_5*l-D*IV=9hQQE~n>7F9r_VQ*>rJI1jquKg}C(Q<e^w+!`rA54CLZV)PBu3FKMaJb&(p27Pg7e4p2L<_l;p))U(WdTRMmYGECKyC=KbFkEb5Wr;z)ms8$Fg&C~5#YAS?M~K!)DJ%awBFsYW1-%u01pA>{tMOi`{KnpV>_?vnYHV9Up(-rU~9^YiG};+eHQ=c5WN0*AtzG#agJ_64_$Oa(hlNjoLqrxOCUMFTv=T&bXmX1IUrpp0mqcuS;wJ`bsSxM+%MV?6LDo5w1X5PuJ$JJlN^XWcSWgxoQINaw82;pBUbaRDdF2I3%>7@oW}}D7S^rZ@s2FZ*P!?pw>@@x{FrnpVj)#NDz#vI0?GG&|C<?LkYv)FR+_YMb&PM=r*F*nfbrx|v8|aiUVHiH-H$LgJ_`y9`)LY<^%wNsn`?rSc|;MmL9VRY`atxs(}8IsCn!pKAdmdmR&`$hBlI9LFnf;~$qkWC7qCF3`Zn=vdkJcZNjQ}KK)Jg%OV#BOEi!Kl7<O>~W+H{cWhIAw>{-A{;K%5>DXLC#IHsy03}21(#3usq$rnm(`$-vb<p>(}C7N6aYcJIBVmX>TwJYo~o;D%3>Saa`A4UA$2>&yDL?E$SH`|5oA2?nHOu+U0E1>K`_U5;Hult($NEx1|Nz!+7=k_mx*JVI0ywrbE$0YazUroWMQYGP`bPW|eIuJTkSLak>FZoO5jjgCs-SZ5=NqEv&-@kT+Mnj1Q1KFw%8}apQtbhV*!bg84?(+XyQsdW|$ux!$aCESPgO%UYUoYC6_s&`!rgHO!M%kO?9yMx&z`4MC)KIMPC}`mIc!jiXl<9FP6fjzD4yuY^cX@O^l%)Fc)iCoqccoTNs_`O|rZMIT@Ea*lt0esjBO-Ka^>B&17=hEO;K~=G$P+h2O6_BDZV>=ir-e5|G7a8}ATC**1;fmjmB8ozsJ&4tzuRGmDF_$3!hTy+W2Z#R_1Rp50ckNKoahy-d2)O&OS><0iBfrDZqttY)3vG@Sc>B@GC8Q`u-eBTDE1T$LxU?!Ak%~i?)M60oa3+9m_M~VU)S0GqFC2S_Um;5iVsu(io6T5&0})*dxkwx0337!eV>`n2%6@D%$wK=d<(e1PeSM8Ti|;#;GS2q(DaFSmy`)-_fHx75iuJkW35B@_SFPdwAqkJKJsu3oEh_eN{U}iCx*cA-X~Pt`d<#Ptc4FQ8HHnOM#3AG)*<|e%a;0bm>3*)@;<)D7!*q2)%I0C`~_es`Qxp|9~o04cEKG|i0zur`&*nQfo-N|;h_=|5NjZ|eS|Zk^Vrzak1Jj7;;Kbm#Ff`%>B21v3X8A}^y>CJshB$PCGSuHv5TWphLUZap8k~u)jD3mH`#|&{ef!EhA)lQ;fBH{s_}fB-gj@Vb9UkhjI13OBHremNY+P=_Hnr>)JV=DZ&<G~N2+$n&MEj3a|12pdm{RlzWD+2eQwAb*@6-#@lXP}mZzsp>;f|}63KGsl(J}LkbHUpebdZV<@Nvz3+AM)OY|jt57%A%0MAWy37|_{-*S&^P-5M#WJ}&x#;Ul;X9VE~5pOnNyC%4N!ES~gh|Wn;&PW=jJ+D+F5362QHW7y(FSGH?h)hFHjO+2@9|NKUhZ#nugBI@>uUnG4Pd!xi-mAW!B}cO05(;as;xXDc!Q0VBV(1{SG<99*ja}Z1Gg#1QQ6VCyER$kB9`g%YXlmFcxq*ga21SU!>ez@L#b{L{;(#630o6KJP(W?6^a`UooHV%~3_Q}pEqc<6ufakDd8!Hdv4wGjCB<(@8>MBq^p8Cr@x0X{n9By9r|-jPgHjH|0Zaty{R-NocD$7y5RR-Z8RPkWn{<v2Z{-B==2O?r$D(wD9U?p^sLJT;_ghD}$Xol=Zam-Q#|5YaOE9jxa6Fxpn6Y^2ayS1{qZ>>y9-K0{&l=pJ^4d8LTrjoWhP6!Mh>?*D5Hm+>FhWgu2>H|_d9Zz1-$N`8i@UG21a?6~gw!lVYj8?3!2GQa6ql!<^Yg>$6hhOmA}epd_-<Atzp&@|VmxtuS&Qf2DBL{2aR-Oe^q7cP(j7hyIp_f`c~v=~q`q}RhH4;s;V2hId|h<T1OgM>y?05nS&cVFJSYtMjn#qwlsfhK2);gPqA%00c3-Q6pXS%BR8L;7OT-g2nT_E~NI0Mp$(3j!ReG&?ULo4P#vxXiK(hgzpz}7yY^WZGSWcLx19`jkFViPJ4Pc3Bu<+1m<gqal5rs{uH@J0(1|(sUA;h;EKnt8i0&NKUQdYcNQTTkubJh}vNW4FZQ_U%V;EwGLffwAHnN=ibR|Jvlek43716cVP<(O7cNBc9ERCp;N$!=W^V-G%dpJvFy6tk4<9`bCCZ1cABruySZepWZu?BZu01U$Pn3Wi!K(gflo`&Uf`ZH8f24Vd1S9>~zKLQCpMDdMPYy_PA700({~IXddm*Kg1cD?K1+d-Y%DF{Yv34ep4>Z}Ti#tSMsV8=ko^n4;-$3R@d)M-F^aa{WI^m(8iUOZT$T^gqd!{}XTN`7*p)JIH*H3-IHN#4q~p&<_dC3Xmj*G~$=chB5CL6=-u~<v0wX8>^mI)*g)XrL6AZgFH;G(WwOy@p87v=U=$bZWFWIBL+AJ5?BBO#+?C$;W@4}*C4#WB-XvU`6<fawKt**_<WD?8+OEVLzpVye#n6$L^+#lANLXIq`(hrA!uONKapzfC|g3q(i(eOT2RA4wuU><T@H^JL9El%>7W+z6Qix8)>8=VYS}{chC4s~9!?vkPU<btQnrqXdd`@lImIZ8rCmTHY*Jv<LMIEvOPugJ?6yD&5Ibv;7X^MnKCfh)@<?6q=fDwhM@3$5!Lm}=;(1z>fOta*BA&)ul&(nFfN-{zdiZ=f+8|R$2srawcfTTYW346CI8ezPhh)b*GZ`EQ&HL$7CY^w$%5NY?pF)r>SE2|r%Zm0Asf&)~FdpytBU-2ExQGMU)2qXy7M(7aF8BJuDd7|F^!TV{XXm-3u$3zfp>6OV4Sq)?3=AIHx0%qnS|o(h78#OSnWc`6w-=<~g~q+z3fh-akS$1{;$ngV?w6GQh*TZW;&U&oO%Ex>F9{Q?^&%Ba=t_MrBfEuH2Ei>QwVoAHNS(xYTcOp&L0D}7M593n&IXm;VyIuTpaGZscv@_Pa_9@^gDRL&1ur-dEg6_~N=PVP-}FuqGwmJbm-XaFBM|=pT;VyEzRYf(lw8>31-y>oZYWHqs}PU@YRxEH8$u!~3zcQSoK=~is-@%PB<rsfcH~GIQ6O8KJTn_A`(NnRYWHK`tP~#t&Uc)qioup|_bgE^5A3kH+Q0@h42v~DgAcc&3WCR=;y-*!C2Qd@9ft|!Cz&fCJzyD&z%9o;9HC8(tR2JiZ^^=>X%AEH4gp81jy+u8FNYxcxfWu?mMx17tNASuoW^Wn`94Vu)#5sakH&s1`Oyj)HnisG*T$HU3BasUAcqU4XH+*han}XP<AJ9K2%$ZU2lBk89VQ`q$?XWygwMIiEIVu68Ri*TwgFyFq2rDPgljwqrJwVWK3!tNmP+7v({%Oy&+Al>|Lz$rxOZclRPlVDkrosNoCP}FH0s|A0t{0-PO&Bqx5jJW%?i}%A;YL<E3}${@L#Yb2w&c{XeW!`^sMpUz)26n1|YGwE?Sd%W>&n#&qv^YE!shGEATQhDZOZKi+AUF!>|{RFKRj$-mN{~57mF!2$HQGBleUDQ+7F@!_<<^nD>=acHHD*P#BWJ_?kWDFz(=qsToT}q;sXvYKdfPH3-5t`7I+?4fQ>H1_9q)6K;q^sD9a(r-fT^8`hB+_7lHtJLqAT84wx2sxz!y5+rm`@NlbIg`{A-l4HgCjF}^O^GvBE;8oa$#rsKB@E<vRJa=)&L&FOEou9#RS8j?b!A6jKu>Z%fvp^fZ%sZF5=OYFgp60t@z``4bJ!3>qbHf0o&<#U2l6bZky}bouV-HAn$F|%BX@AyB`x&zYHI?jH-B15jk(NF`VZVp<pgl;a!v}kq;?p9=&gcmPv)h!gu-a+DtD53OI-H{j!^G|gZVLPb{oxex8Z>ndf5EHcqjyd@hJ9N%sR_aE&0cTi6i(O@BANhoaV;)_;R%VDUUn8JdeKxHc{19esvd{;Mh`ADRR=a;ZyFu?(3|DUk4^+RgT+B*E85+p3`X;v2@&E}dllVyn*Bt{cQ|2V^VA6<D9LJ(mvub$``~1rzn)ysZ+*{KPqYA+LyaB!ZA#@-XTBW}BFLZ4<XQ5EuX%K~Sbu0USP6>*zbA5^-w6mlkXIiSlcKq)cxUMpr-ly|JlP?-JS}4b4zRurU30|-@a}mif?WA>G#28E1vK`hU9dtSyASCs|Ds4BKCJlwG()j#EZJ%0S)D1el^fdIJ2ZJO0&cG6sZVLvg!Q)$!;&@yAPYX1Y@sTt)pZG#*>Ou!)u&~>t<?qf<j58XtW94e2u~FANPqm(t6URumH?LPX|1W-+{98J=5oNvULWPKP+Eh%xIJ1w*#Y?Kmp_?Lv6vcodjR*@Ur5DaPWTs6AUCf~2M$6rO6WSn;e_>=G3f2FSekERotMf8yzN${=q3L68&d3jZs#31>hc0WQ(=@xNmx{G^m~4FvTB{s67aobw?or49lWzTa#GaF#!ta2`z?FVnL73zAG<K8$n`2Z21*atk<Umroj?;HPCW!arUG5XHOdrv1p^wQ9_+b~Rp&XUJf*c35lsmg@fL@OV`7YH$pg_?H(S4ue6sB1#?wa;1^XjKH7A8qHNQML8GH<r$kM;4defM2Gay*Xq4m#>!4vdQ0X3%k8|2&0z7x*R;JK#KYtV1#3YYJB4VUcT<~6s&Aoy?*IqFOP9_yLX16;fyLU@+-pnA}u;k6Np=OV)ZLocH@!DghQcgaza_v5i}dQPbc#QG_@ICDywHL=K23Wb72<s;7$f9&b~WRtmtJo7=0BUUYg=#0=NNq<4gWLzFYV9USza}kI|caGiM^~%6@YyCj`>MiGlr`zaEhZ=Bwdlooux?IDJZnm;&K4-ax_{X7+wbx|LTs;v}7^ObF3oZzQhZTgmULZEDugwfh0VMh2N&Qd_;?689Am|vNWHO|aELRLht?7A$5A&Z#EH&@*sNVV3<QW(XNN%3@!&wNQ&t1jH)$B4`IWv%3J5^raf1{~jJ_Q?fURxSD1s=>tibwTP9m}O}+Jth!oCl$Y_Yp6O(4#MBHktlf8v$DXNuWRAlIU54+WXcaut{Y%V(<6^{ZiH&%G9JU4KxHRu|K=f41)3H%>nj_t<nG#dY^rnWNI-ku56L73@WOzlbBLPcC$VUFDjX-6Kw0bunE}k>lko+P6yPYFk1guW>!v<?fJPts7}>m#U3`^9g4&7=nc#E^DC8(E4}ryj7W66k8otlU}?zp!MHRvgFDgiSS-3U<jVIU?QjhzCQ&+6QKMbKH)kAPy&b9WcPxwLWct`$^+|Q#xAWT{+@`#i<S618&oS?==ex+mx*HfvO(X9rgi9F4`(=XBHH6m)^HN>ZGy`b=(TRY}<pR&RnL{Lpf~q|@LwDhCILy`nWvFkG2-HuJ<);E_Qi6xNRu29mfP=JqDaltFCCyvl3J8X)xIdU#+IX_zgDZ^f?lgn>)hmn+EmjyhV};?6CKR&BL2SlbVO%f?S(-3ZrM<%@1eh8}g&}>EQFtkVA9Nq?L+lr|<eEL#Q5rIWu#a?7NDlDhQs0@tgUui=<@Lj}KOfd{5?T$PE&2O}|2OCKnAQyJgf(ngA8Pu79iM&v1JY~JXHqsaBoGOsuYxj^1y*@`x}cYQbMOOn0E<Tk5|x?`7^weXs6wSEcyh$8&9WQMES1@6%1XoHmdSYk!y-XEpY`cbePzDX>&sL|+Td>Sf|9BS;t*Hf)QU>yBqOCZ8$)>(dMxuu(MPdPuuV*uXJ=v&8+?)T#P@QG><MGTVhIH?ktm3D@b1G!V=kX{Ueo;8skC?khBGlrKm%BQ8d&D#M>0py^6U5BM@t5TOi}ysG-O}m6KZ^!@;z%gyO1Li2{cm1Kc2u&KGVozUvaUMQh6eXe6{ip?PGk*7LA+AhBhd!oc#(CQ1(9uy2cMOz>~`pmYbmvh`6H<H++LhJQF6;_)D8~7uJD@T1hRe(uix|(8VKU%bvKqFa$F0cKtL4De6Ex*1Nj;_>RzYT@jJF-P_JKs^%yk3n8FmEWvllrcfl4YHNe{Mqm^sHaz^!Hc9DRLD@pL>5j4u#Hs60U7zC23TT4SIdFNPlndkrX&8N-b-at>=$Ci&K`7FK#*6`LF0mfxluZ^;@1%?YZWd<j%e1{-BFbw$mvozx;P8ls5j=;aW9UJ;Ef>Wmlkr#K5##mQ3czs|1ov$%<=3C@Z61qX`gk76KuLpNG)Bb<GJ4#S2&K*3j-+{f`g1;_4nU(h^lim@@FKbU#3VYFf-1jBpXR5BJhyLoMj_ESHFOF_%@S2_wMW<}nM=r{=UL69MpQY|KWf3tHJe?B${~$z@Kav^%{OMUn<S2s=z-a0&7omLd-eiI2a1%AO+I_%D4dPPk&!Z{Snja@3GlUN+9dk?(oy^aCjvQmLVlG-Dq<R#6u;4<Gj{E`{~q9m1oZBT_+p?4c@`SVgscBIVpQeo$Oq6v>8a`@N5R+L?W6`DQX9g2`~e}Xn|S_#1H6$95$C9AIXNUTI?bwW;`N~r0JZXBb56+vYk=D;!C|2iF%I}i|4vr@tvV2jj0i!6=$A;7kw`P65^0=1&W!bmmESsCg$;^9xj}4FuYFC8UD@<+uH-biB&JhL8RQ*OL#0(TE|M7#qwZK1JH8mgC^~;ca^-`ha+1;W<JSc!Dv3z0Stx3Lm<;tViJ9&{bag)7|Hn6eaGlJhNE)t}vL&uxO5uFE_E>I2FSu#gGs~@+?le&B7H0Z=RFQcG$p48iK|g@_9y61QVqZ+&$Kw0912s%Z=tI#%_}>QbS_t_eiy26rq~Is_PEWFZ9NqcCycl5zOQwt5cU-J`*<<;UU}KmzL7gJ?By6S<J^h&?!NzBH&ZCu^7=#^pF9Iw0VBm0J>r(2D4&@~%;Gg4G`KyCE{#0Mevr-~tVx`1!XtT)&a+;qsd}*7XyDwE(tUre(!>707{KR-ma(b#8Is9c>B4cVU+mQ_MK(miTTF&lpqIs#~$9adFVm2>wV)3yPaZ^jlB>o?NY4vmt35O#eERw_eaViC^El>2-5Au$B^#kD#L^r^C6YPgBe|ZG(tIEZ_ULFy5RG+cO2^+=}Vn5-Vn@YT$O#HFe6^`>ggR_!L;7zWR>YQ@QlrY5)UZNf15T>jPCPE#k*ct3QCv1S|^`At#WIO9N{!hV$0d)XN7_PvF95*>ei>2Y>^l;TQWZ)ga!uLKh3KcHg9*q8D>3RB(L%N=Yr;#*Vz8OjtiUm3iq6rA-G@^e_*4(x%*t5|)z8n0-IoIuIz<W~Y^h27hs%~IFA;Ta8jE}y1mF7nG^3x3n52fHh!7kDe`M;OI=DL$WHl?xSFGD*d^}rAju5XcGfgx1D_%XF#p%5@@+5gwvY|qp`ik%y^(t6BBMHuEm)htEF_-F~C2$7K)@G}~h0bUIS*Hr?~)|Qe>$t~oXM^wWD#P#KhB4-36j{*EQ1lk`}Gehu9rlt)nl0^dvnWHVDG0E{$ezN^39LjF>`}nT(O%1MA$NV{qt)qmk=QFAw(*q~6d(%$IkUJ5QQx6G-#o@uCLO=r(11baZy@_*}NGa)t?4BJY5hAk7kIo;WG3#$G{<GhYWOl^w#?7Z>CEVD=LBqmMT$4DS78f!ViDaT2m<-rYG$mD+cy;6uth(KWG$Jrj#L><uM5ALEv8ql}W9qla5XWV?rb-u_rq@jA#QQe;v1~AVtEW|U?vS<h3{E@AWvJA-#oURhY)pt8`bP$Xd@F-RGG_F!>$%6`*aVFW2a{DkGE?fDX4Pw2^TJ}OWrKP~F;US)6Cw@7T1_2>)g6;W$7BN#0JQuZ98{&=bAD7V>Quygm0zM_U4BYb=&LIGJZB~YBhHND*pgIP%(RQKigA%7oh0^vh^mIP%iSt57p9^WYHV#sq@$suV^x<|B`7R7x3R$}jfz2+M&!a9Yk&-bsSyzbfo{-V2Z;QPbi&kDCy8~sW!s|vqLskoW%>B$W^PnkDRw9TB5;Ao0u1cpmke}cB6fbS&86MyWhLoznHv|_4a-HV4wLZP3IpI!Tv!_8WNE8wku0kNT8`SvjW9;JuHse9$s&!&*p=Ku+OQz)N-p|i9x(w$MHNI9unKcc%gzcm7c}#;8B+xxkE|J}jLb<$e<>JGGH60ktD2c8cCtN$rblLC*Gz*@%$9Q6ZE1|tS}<F&>QI9&hHq$!<|+je1BN0X=7dR^i`OKUu@2A7#oN#}E6a*FCazp2hG{kRVUesiAlvYm5&fASx>=AzG9@-9$gpnE*^zcMM1Tk_a+s_J?GQzH(7-34a9|PW<eyh@9Tz_}l;$1~BA`%d^zfQ{<oQM=C}g1GH&n_tnyHzXW)o2x7LAWi5_3XRCL>wQh7SoG8O@p+4h6^H>!HxqhAK1H+K*@|lduuA!z2)xgfWXn<20tm02XXIF}II8U-suEq=5u9sc52>@<5Uv1h9~VYi<7SA26>p6>Dnk;6ZiAu=w9|4@%)H!>7^>)vG}OAbsk7T6U1yj-snvy3MrNIO$v~xA++9>&nMvVFP36;LT>A)nnAlDd%EiO4R~A=qAaoN-b-#wu76sd#<sTy%!7RANxUds%d&Q;{wysiQf!PRU~+JaBTZ!x@253X2)f9EoIW-Gynmr?#!&}W@>hpgDZ?hNyacX*vB!>Zci9cYZF6bspue^)^p~r;(|ZiRFus97z67yu^MdRJwEt8DSv}SwX$V%C{^xCU9Sq%n<&-EO{?iZx>`XLN2Qa;qI6Xs&m-a!wVLuc`${uarOX>X(`kYgWx;`zqI@}P?X{H7E>M}u0Mt}LZdJ`a28K&@P%NWMXSF(JtZD9i`rKPl1BH=G9ctB)$!PoGlzOk*;$Ew&Vr2bPZHph35k;2%(wC7DQ3a_~S;n+HGt<#P=ul{NwS$6&CZ#M=nUH==>sbzo)I+Lj`p{^Yg9wX+3kwey79J$#?d_gtKnIyK>wc`8f_t;s0D=G-<wrFH%Gm&O(?a8&TGrV7nOkt&(+Kyy=->7}C3RZSi`|kV6UAWm4DrWaH=Uex&7w%RBZVR;iaH(0B4mclXgV-h3WXA#L*7x!Bb(GJV+Na@Hs&oU2bb%Lu>*n*a?X`&tQd`In-l|RR#;`XE0h_%LolbwxsXg1cC4BCBi6XjS;d)0+@LxJ0f-plu4uf5(NsFN1T8{_v!kgHO&JL?(}eiFh*f|fKG?!4tbxos=alHsfMCFyM&m%^VPgXJ0Mj7jK%q=ZMtTB(&lLs`x%Uo*K@diQ2O1VC4iJ-7O~&M?&`O<haMzGg3|M9{OJOh&yXbah5wU168%!Mw)Xa6nVzO*?x%8TmRZUj?%^k|0ZIPio>XD?6bRkLe)8spT?2jA#)?(bSu+EL8Y_C1%x|{O;*drx!JJ;_fEjIq>;1g$ZB408@eD-D+-K9T@Bu<{f6o>fo`TKW~<$I6p(oJNH5(>m)$C6282qAfhcdS7M9VX3L!hcDO{F2iB&=K+^vXsDw?m6_x9z!(e%{fRUMKXDC0wJNhjF0;<bB;3k_MD9VTKap4__!Oz;icq3K7I_n-?MYk-?`nvB~e05Bo7YpOp&mAm(Zh2ihFPnva$Hu>*mJH%$;LVGI^3XVTzLv!Z~EvUP8bKCC;65uAj39A&HXsz|M@{8Md$~)ORO;fy7oz6#+u!X$K=ejsFlj%h6cvo0xbQ4yzQ6(o9VQ$E0*;|Mb&hq%I<DkmU<~VMbHj!lLucrUX%}#mH1^ox<?&V9_SB%~s9nO?$SQ_?TD}6Z^5hs#Vo%zfBqfOn~fDmg+4{<O5{FGVwv7E6c>h`ZMS+4rk?8t9pj{l&)v!_yRaksyPPxW%Lo*i+xLPYeM2@hKB2dBVyOV(ZTUnbap9PTX8qX$Nm5h;MY&G)$llsqp@Q@Yf>Gk+sjW?<mtX9Cu(^oo|StfyWvGV4EZfqLqB#q3!XJZU7*;WW9R4d^Ah)QIGo2Cw+QF?n;QE)JSOHKB=1SeFN8#bIU$IGszKZGkzn;=H99H!CNr5#NBQN4zU79{9sYZC?z-FYv)A7!{kd)#9c->S_`bE~BJ`FVmExEfCZ@$e-M`K%izOLHB2pf+@~H2xTQ7P%QRDhckkDH5c7uFWw;%U||Gvd-j_5$-fe$c1p8}GwXeTyONEv7#aG+mxfFuDxq5?@s(j@s%i2^!Vu&B%s&bpTo<q)M+NQIi1N$IMjm9%{-)okcUV5?z<RCJ0a(Sv{mqSZhJb|WGt9z;_FWt*L@tw<2kjM5b$h*hSJ#-pQ|P{k{iRnc!B%f6i3*tx37I4lBI7R$U`qL4|uVx!XGKx{`VC_WeF)MzXVXIO8sPAy&MYFX&|HU$(aem=#nJUG5yd=0uM{k^tU8G7%{@YNOLpzG&o!Lq#vrom%cu!w~uv}v-30vKsO;E4{{u!sc|E=xV0$+KDYi@rM9yf17*rv_1lS`dL9Q~qvDKQ4P;{xyzXbG_?6wpMm&zK-jc#YcUM3RPqc6N59BD=|$ReP$6DPz{Vmqse3{E*i~$T-g=OUeWLEx&kd;xM%H<J!jY-_4Y16U_TPz#~&Tz!F+2kMVj3P+9pb}1r)YbXa`9Z3F^X#nP@gyHO+tb8TrNjUQ`bQgIbNb534TNUJWzS7nTYS;viK+Byx~MibSPstkYqi&D<=Y(4E*(l{hy$th%?>>2#vYWTTCmAxe3u`-u!AcUa)`yLav!|Ks*xyY|=poP4dFzjW8+>-YM}7yn~(@SS`7{K=Qi?bfA--n^qiY!@4h@kQs|+TZ_^+b;Txkp0Qm?CpKO|LE?eOMWrF#|GhZ(8+e!+*-OfDcjjKH%Ws3Sd(On-I{ZMch9A}dks1X;cE{i<kuYC!6^Bmi?Uto*xgz?Y}U|ylg%|K<70M`UB1JPQpWy$Ny24=558WB;$M{So{Y|(^ZD3bTnL+Ne*dDB58Z<X<$I7HKj~nvm)sg~a~&J}7`LH!cdvB$zWbROPYaLuK0NZh=A7e$)=pk5{8Jgq_2l3XkuX^hAT)41;CK*W&<K;&VA`n~OcRmc4IeP#xq#l|1H#d;;RbNHF9hy{&H@UogP9yGz<h=Sihs$gMy0bw6cpOx#^_#*OiYw|){M|-zzSp?H|wZE6Ivd<EXuNUF@qxKOC`D<>rq{%%c9WDCIXuf!NGoW*SgK&#7Vudy@sxC-*b0-j{Vb~xxe6`n8*4%5c@(bCTiZ(VIeHXgBZ8TDPgh^CUGAmEG1JFf%@b`K)E*e{<-^aO?gbgtM;EqW`t=~rh*9*WVwQB0)uCYq-)pFIbTWa$gsuu-ap9p6X+i)-!5KN8`|EJxJl#oT1XUWb5*4d@zA`*e@N115akK0C#;Szz1Z->ake#^<2m^BG~7DnyUL4MtG$_~@?YoGYt;m$S?~0zq?3V2R#D(t91p`<o=x?!=0^mw6Rbx>s{MQJi(+z`cUlKA1Zgx|(P(%A<}s{_Z&8It7MUQWgbNXmt?sOjXh0enj0pFv9W!7N4l-oaS{e(BHZqyVM9a<3ap!P2925sfv{9y;$wRVNJ?veOp#Vv9&S{2di)gsaxp`}f;Mk3gx$%)Muz-~|fPj?}pnwMpXuw<ti8Lh=q$yz|II0E!Y$hCY^XY!>`odwyi7~!-(Rk5!uQiXiA;38!$nHHXob3072`K-&$b@)-Vq1~Vh4u9n-2e=_yjsOr812xPg8z$r{sFIztW=okF#-TVkO0F_0303@3B>VWED}lMFi_Mz)x$&6rYo|gP3Kjcq>wIQaBBx%%wn~U8&3lgk*|-ibyQ{k9i8V!<-9P36ZVHTz4uRgmU~N921^m@1w!;r%&r<>;a`X@i_(TwO$2vl3W>E3)and?)zEntwSFbIM_tr(v+`r<X<JI*COI^6Z=~uaP(e0?-ZZe#hCg|sumZRf2|{f*T%x4e^CLrB2Q$0^x3I~vRc-l~z5~-*e~Z4ufw#4kjt00R)OOQ8@jyY#Rd-hiJGeF4r9pN^^3;D2S{G}<QqYkPN+7wN`CddI{HVTLX&E-LFMQQo$M=C4W9;WZSxtyOrM17mJV2><P^l1PT<xK|eWarE46X`?sBmZr-g4~RWo<uTEhg##r&`T<2j~5siJ{I}oi6niL!NIW92z?E{eI`=SHIU~z40+y3q8rkQn!=<$}d$$b@wJU!Q(rF5Iqox)8-*sJyBI9bm;oIjX7L77ZEdXXkc5(mtc<QO!HKEK8F^tF4VG@@3rB^*Y1SKmE9v3%Udjjr|F7V7qq7PLx+n;G8-6xPv}(Bc^Z%ddvqaQuW7uhAS$yII|+42l}nBNycVGLjjFHzk9~l(%M#R3XP|glDhmE(drDx<;VQX<3g!Q*70}@>0W1S!ZMr>tU&tWp5j=Ud@YzPlh}z#sFKU-FB3#N>fA1=@4vCZw(F-G@vnP~prCA#)%8!3Lh=X@I!pzfye&({|oz^CQKf$*nKBZa7H19i_pS-mTiTz^LQ5Ir9m)7F-A@{cV6Qr)yHe*Qr=eW)y@5{$YEZ4xwv<tRE#LYjwgLZ%@Bw_-U%Ojit*iv6i2R$||9Qkfq)#~$Cz`9U1_48q(kc8B!r*Pe)fH-m_xUFL@8~b<_ze}JxXN3|-8y<oOdX7M9?OlrlqSUlykxalnfXZ@j1f`x35MW5wx2EX2%`K0@bbI4GMPwffOgB5f?c3Yxx@~hZgsDbIicl<|RbhoX-t5`w6Rb>WhgnW{2YZrODwg>Vf{tN2dC(}PG&NT-yYATY)jH3?;Bg(>8kFGkf;$l?^U>p$reLt##iVMfAe5FCs=#4{K-pgFf?MTo8>qAFa)6WPY)${-Yl3^kK2Q^32bX<-vey`Ahzjws<82dwa6oUMpyp_bpP8DpL9qAs22l~O-{oh?<oX1oD5IcBY@I+cX{cC5#L(#km6<6>5<(-k3Dzv5yOOE!24$-)r^XqOv_-VFLTk(dH0k8YOVJQoBvl)-{bW>HNVd9-V~(o&s@V#mUr(5X;A32)I=~`{)dpf`mvaqvkck91Ii%1-uq|FX`byR54E^u5K@dmB#(MWgc6suDBm?OtizYz?jjc$1jdlRo&ZrhSH<@!s!)9N`tQPQ$F3T1JENVQY#Q;v7o=vd?xa&#snvji1Oyl+PC8qYnKUo-3TV*P^IHhG!NWCS@tyfGYh-&l4#m)BK-897y5|AfTJ?x{iMPEo`Ki?3Z<u;+%*wa;LHU}wPA+4#dk3;Z^lWgt)P>JMg=~?djA=m;-rg^j=cu9fBHt+q-=(`Idk+c}7rp>=MwPnqnS*h98%ah~MnqLd20m|`k)~KRzlK|kZ;wxx+$0vimNLWSjfiA^pp~Owk^<)(Zq%kzGI517ThEV)9YX-tFc#j(#Sl^<+o6(x_Is^%1?c^A?k3+b`^8Hyq!n|fRdIWC)Z1={la3Sl&=r$FMycfflEr68(<6<3P`l+nlM3T#gbv!hL>mK`za2~SSJpd>IPXsEd6)&hUw(hs7SSYICu%RTsnhA0r2bAUmfIt7WcqTeqrZKos5A3DSXG7N8Zl!0qD~UZATWY`7-tC4&pIymT!8km;4RMVIJ~#?FWDe=QNtgi#=%8IU6gXJdqo%W^gMI<1F{89MqYJo{m{Lw;@YWLoXk9pWOKmCy?KR6UaPS$PWdtUKZODHv$i&y{?i|4f!y?ggQ(Z$!L5#n6=(Rzt&vyKnVty-G!DAvkLNKl@VWRn_Y=P=^cqkI^EkvEm3p=udIg&Y@0;n6pI!{y0h1{_Ryk{fR%H=+oNy#*LGvN@`5)xk_$wmO1%v*_Z-ZJ-laxY=nvyRxH<8SWavO~cVnBfmLm-dY4+K1BTzZlm+_;0?1npZ#~7esV*)#aWg4qsr=9xm<C-RmM38Kj&`TL^G4r}g>4k@uZobGtPR;1xR#{8^Q3z?u@DQH;N!*&iPyL)d-$z_<X7LGKldD0k!-PD^UJ3wcb7h~vGqmI=zF-?^u#{q&3s0(6v11G`B3(!%VTg?TVyVW9>T$uoI?^m(ONw2k~Sx&3?pRJHLS%92UcgAhKxhQMEiC;)Bvme3lP#vtO$&{K;RX=X*Iz&}c%q*QyDT&K(d038*at<I)DADNHtN~z`s@vV+hJ|#XcjszNmBkH9`>R_HRP}2G2V-r-wT>`U8%H#}xuNBy)Ulj0t_Ktb>bNoM?`z|^{aiFz!dL_Z!rk|lN0JQ5Vy>VpLd7KLLm{?hxWV%f)LJl*^8Ki8lHVj5dq(AIQX;a9jEhZYW-H~pUx@zI_G2NCVJ~GjV!86jA^xQL+4apw6QPAqisuVPPuNL<_RkIQ;@fH87u$@$bst^x~VBK<|yVnfW0L71E5SZf6P9tO{({e;g;NM3Ovf#;Rb@#Al)|Hzu&zUwnC3b*ZI)d%uZ9NHYXvr+j`vY19RDXeE>aQMew(%mCEcKRBiCtE{Pz{sK&~=3^a7HJ?R&}PwOF*AOvJfz1e6HMJr$fn6)+8rLzH)3J%tAji2!yH2AT@6H+=@~c@e7|MlBqu7#r4n7(LRGb4c5Y3l0twQ6+Wd)B=gOz;=D;n(N70?7rsdTAc$cOagyR^Tyiqc`y@5`WQ^)^dIHb{^YA*zQySk&4}n9Y8twEOP$?w078bQ(l+nw!894+mg%Plpm-ZOJv~_V&6U51Ns(mr`kTN=RnHzG0oOhC-HqHzG+{OR^K>}t;&h}rD4}uo!(E<R8TJnI3!%C?b{et;b6sl>3<QG~NE_OZHmstnCNhM4Bm^H#VmUdx*)1EP#rBAnKm{U-1^f2}-lR8xq*ZwFvNC=%x3_QmMP23Lo^y!Tpj}rQ@I#R5i62U1%V7++i5wb^)q%$#(LqVNYK`+l=ms>_c8CD-Q0OjiqVj&U$Vtm3wml$3+P1!JWS66b*GkE?V<j2fEg{M=$X|b<@{-b;Tdu0-l_DA28K-z2w6F4Pj&oXQjh<|er)@&*_5Fp*#21u_+0%utPF$DfX!61hVqcuGI0A)*T;G|jK3cHe#pNe&wC)!8~-4z*b!zd9$q>D(fxU2yIYOAoRq(Gm=AL-q)&RIf^D81h|C{<pw!?d$eoR32jk7ALSG{>!u5LhSz6VWR-X?q(YRe3*2kt3Z`U+CG_r_mJP-(HOE(NUy$fM#{j2iQrCh4H`xy=r`b#L&RO<lGl4LL)N0glg1^tQVDtlt_G03ugINu7QVcc|!z^30v^bxe*%4*DcsmQHy`%vt=LnQ^oe?L|dgCFb4xQQoZ1GNlkRCU>2GX;=}Hr+i&gV)2zssi&D~;*GdyVzxLHilMpxyttoYa>T@Y;vaLqwVQ8w?X54A8Ea?t_2M+m9b{1G^2t7C!$@_*$EmFp8p_1H^f7t}VP@T1fwjElz>c(gh;~jVg@cZ>M<vQ)VLFh)!jlY$6cgm^flQ$yQ2vATK6jM%IK>T)26L<|h^udhgp{|RL$X$gXk%$$5x|hnd-7ZB{aq(bHUc2-P$on1049NA=GKwyZH=mg4_h%r?2keSvz>MpOargJ}vN$zh#`ZQUW*iwL0yCd*1ZJY2{@;2fmkwn9?b)Nf!9dbKR!V(lw`ayJy<vuWVXH`PQr@XbSj?cA57a8PBbR(bNKZ%}9SL1cP@^p=<n-sVYshERn00KS<@w<M7*lYLs~O$$y43N2p>imd8gA{MAqMi6kr(h`?}XY;2w`WeR?FC4AQyUWGsIq8-JW}~^wUaof5CG&Z{d59q*S9oe@E5>tFRZ^f1{dg4WJ*%%Zx6W{LJW&{DKdRoo2VU<s*#V%&7iuDK%b(Wtv$tDS~B3v1SV8GDDGVvsnDm{HRNj`^!OoAJRI0r-xuaaPC_UT|+T<Sr@(J?@SfS+$3jC51HSK!CC5fFRlHgv{BTag>7&8EVZ}F4}1y(P5oUE7;KTVWb{6I1=u)025@Sb5rPB(soZPRyCV>FGf7IkK9W2{H>&o2(~M)c?RH{Ik1B_LX0#k5=dIqqYCRIo#hy#p3Z3GUP5S&EdNvM59i3uvFEMOuAcFBDK$?UuEzxPINMc0J<)hXuH5kk5RUxm(#dm11FNi^hREJFQ{)Y1bCG#^sDIQ@uoDpy+`(?^n!BLnT81>p~yk(Z_JkEk1%EAf*@hge!<gTh{6qvKt1MVb535($-q8mc0Iyb`C8*q<~{S|t~yp9py0*~!FAa(>IchML86qLro$_L8?Am9@<*eLIBZbZ;BaNEBVUfL;kK_%KHxI=Y?LXYn()?iDVNU8D%Oeoz#mFsVb1T%FiQ4L5PbG^XBgyXGKo*22HH4iAlbV^g7XH{V)uyNC>b<R9c?Co=G6<Qz;6$_{05ky@~SaJvj5D^6WWX=nQAMxI5SVlrCZ2kL!t>BVyfsMiJ2E?WCX>Nf`!hAiZl*pLX_OCocM2$3Gmo@q;70qR*XTuDWY$E{&SCv9-WF3Uvu!+&&?XZ@sjROiHNpoR@XK<HU@+ZnFvFN{VLb&l5B4L{U7V2e%na?{Yl?>zRxZ86;9T&YA#l&9Nn@ER)pMs=T!H;l%A)yZsAm5bgewv8yOh9I8lw<l+3qZ=YtY|S4_88(GeFYs@Y7m-HJh;)2J#r%G$bBl<+iJM@Yo2l=h;bxS0tR&v;FMk6ivz=L0yG`^;?DHi7wq0_6h%ouF(jJJIL|#VM>}yKu?5<I?itTE&TeQF=@D4w^90?68A=`ylBD=oSLP4n2?AzGWHyDzm9x_L-{YU|4gWs|KzFm)!|R~(42&VMAI;|dNPubRJFm-z!}+|o79V_d1e9lJBiRI*&=h^(vfdWsA+w=)rRImsctIwpXK6UDP@D@{1FiX38D~!)t8L}y5ER$#s)CkV3Ajh|8}UBsn_5%e9Ke}smat~PsR~pcn+Q?H%65QN=9HQ#xlMsASW2yAX2>lI0%61ddCUtBvd9K(8^YtkXaCzdg+8YJmzchIOPs^S@M-cLnQrr-=G-V+(>;ui0J@X91u~JwKh=mmht6-;a95G4-^Dq#C`&20_^zyWWsR{=knDridJFP`V<oBu6ORa$?~I(y<+RLe^DM2R<wnRLM-1gCNR-bBwzMd!t^JCPdD?5`tpG%7TkYZ@d6+{u^(k2KZ0E9@ug=lZp>*8Bt+LQbq@WVeRLxi_7v&tDK2!@Com8%0)jjPjRgF5asBKKI%s*oemw-^~F7|Rh{!qJu9`t%q%YLY#_O=VL*&9p~jaqF^BwsvjvyBVFhk^x>(~vO7a4&gGGnF-Oz>|DsS(rM8H?YF6e67P3bvjl%3>952Y**v<jGGy#vo5>G21_|{Uh+Udh}-aDMZci+n0WjL0=EqXS0k>hZbA!)pCdsQ6ZsHxCGgC}Ce}j;@)Tf(XjQk(`=(K+c|faO1*pIf@OOe??0YV^LD=4^*Dr%yhce=Ys>41qEb@GGl;ux&AQ9pdwMX>8KXls_ma$bz%9hOaMvehwj2}@m$*6A$il2ss@ViVfM<jk1$hv91ek-iY>ZPJFNI}eFbcgxNH)|BHjeD0;;MnT5Suz4UE&dKiIK)E$-W4V9@Gc9!<BuHaDHwI1kRN@iA}_B;saqFKq{>%Cb>09z-Vi5je%n*`u|T<-Ps?vikaYtST^A)5VK^kA%RS84&s*6YSu;aM-e6|-jfbd|llJR!M?gN=inu}|*tci-yqj@aRznEhek}L_BAp`~5L?}HVgcsRf1-qZ&-n*Rzr=~x8tN<0W$Ct@HBdG?o57+FbiBNm_NL|<oMo?`2zZ67A;XX(<;{ac*9pCG32@iZwwnNhV>n|hqK5JcMNw9|c<tZ6xln^>)pgoQn1g!ch;&*H`i#>M9^h~uBWuo3%#hDCYGLOrRzp?xG)aX&P0GcBmcoxmDs<VB$yi3m6=<?vyO_5-PJq_Boe6h{;`hLb4XSgG?(Ld5B)S=NrL9d6O4FDC>%hWo;EyIXWBx2{EoI><D%;x7?9LPP{dzMND}DxN#vlw7#1FTwY=*KSHf_KWKvCq?5+i15umrTB+@dTPGB1bQi}$dKl%PA^Ph<hVqxb5ckS@C2S(6okWQ|RQnV}<{ywa0;%Q~KZ(-3mL`qncKSVRWc18Qvdwu-eBhQ%-^%&!bI%KcDKoQpMJ?YG*QB3d5Vc(9df6h(TXf{(Sv8mP;^SoAMD0-91wnUz2jk5$)LgT4zG-*W&&aYYY@a3Fdj3X)-Qdwvt#iGGUN!ivF*3~A3!IjC#R#Tx>RQ}W+xt&0h+53)SR<b%QMhoiEDoR&zaWb*HOef)Z!O{>TVzA6I%F^}Gq!)QQx&M@drJtj%jwIoF==NCb%H~^T`Bsd@4>qpW}x95Eq6(4;x!KY-tl7<@MEf`$vUq`!=6d<sj-ciBuLmm$L>j$&w`BY|A3l<?-!@I{swkI0WQ38%QcB*{?5O`1T7q6%<HU*(5<47J5DEfNGu-?S0ZR};k4z{T=-j8lFS@Gj=4~$WmJ!od)P(7N>LOO$+ENYj0MTR&KoU5UbqOW}np+=iWFxqnl90{{v5!nK&^TaP{Y}_59f0@p|7)6Q2+{u5PZgC+z6Dx=kv_eEp7EJW?SOENh^d(N`ISqy<&TAzi@M8_W=!W|erEihl4RK)`I178fmV8?P&>}=ETZm1LyMZqnNt0@73o+idm5Ggexxx*!HYr0N$-qz}4;ec3$OX=>-<WR@X>>U~Ot2XBY}qx?9M5)+Xup*90hignX#yORVw+L-g({I2Daw#)j>wuUBxYt`F4XO(aKwQH)vJNX-AekUf)4YDGT5aBoC!+?2UXHM+Kex{^|%#y*CHVL(ZOIW=^;+QUKCh_+dWR&G5HF}5-4+mM%cfX+&n?*AWRH~Pp9{4_vfxU3Zyl>_OfrpIQNr;OW_+)<0w*Yjx$I2`sjtml;9L*BYl$>i<Ye{hm?h$)cuMP2pbYHk3gzx$`{|1Wzq@)w(i6DHd|NDU~FfAr2swZTsRXs2k>*I$3b;aGjmlzHDM?&wl%h4y%J}N>x_0oDF}p2XquZ>**=aLAIS&TjVwN*?>x4^EdY;LFc2I&bS*?R?`LY1MPNt8z}&Jyp9VtI9i<dJ+}Zt~EbKo(QIiE~m-lSjMipp;Cl}C$s&kyabb-wuM*qT#A!%I-teY-NMhAj0o~wBtXS~#yyA>N(y0&Yc)cxPQt=BxHKUiO5dDnN`20JVvySXRL!yOa00_o8w_hT+10uY(*o(%JpttzlEeQj*J1D<nA20SN|KkpYiz?CAxV+Ps?Cpk7G?>YWdx>x)n1E^7j_Is+Ut~AQPgL3HQJzl|XHWxns>)~lJ%mN~vC_TAj5-3Ez{D-$Ls0<+2{Orm|rVHK#^J!snVo52Nu*VSw743BHjj=VAWYn%GreJ05P^^i3E|BMYol`l5fv5-!hiQjuXl*d6CtW0sUz+t6xg1$fSdx^b6F}2gr{^>*`ud@vbjeO($5@iYL?l6J4AKcvtil=<PyS`VkWl1XzXgE9S#^X(a{5H+!hdFtX>Y_0C2{=ebb@)l@sEXkSf7+sEOes!xM&)a16?S4WTPuZ8&KE{FxtJ?q@-eWwTT#!_6f91l{l*zUr7!<a*^^w@EoZ=x`ygYn8GU2(jdr_qB!DKrjR~9z!7>O+p6UbC|I+G%ncTo%tw|Kb7ww4;NT+dc6qMx?QHeWex9^N@wiskMvLqNF@M|jv5kQCWPubNL(!ODzlX6%2$Xl{8{l2(s={kg8%uISMN>EIXY0nOR-0f`^(S7srTsgXjPA#LXC#7ftcAu!k;BPVvj;Dk;4iRDcoBrWZ++g8F<J6R$;R4=N#n)De7uQrlJVx_w)~nt?{ves;mF2@O#g0~SpC9so9}5YI-5=cmCcr`jb)7&A0+Q*VV!~)dO|-SJ2K{6he5ABSSX?V*LDJ@OeoGr31S~2B$oQa)a6`8t@McN6~H+WUFRfMStohrFd!zycW#`%b1F&NXRu-(jT1NA14XNlReOkRgbg)G^b!0p<lAHDnV;>1Pn3YGDyQg5f)PvYXtJ^IIcTLLl>zqlHu3fD)vr!LlapA^bWFVK_#eNDR2s|wPa)l>3vZTLN(z`2V1a@T2SKY<BYj^>EJAt9^MDvWc>zNA@|8{sI=4@BMocQZVFG+ZPP7Dnx<Ytv;Uv{}{Ct(H9_s+mFg|KHQ@>pqGqC-=f^yc(D6CwlQsc{xW1EjlSnou4PeXy*!iQ1|qG?Zf)53X7Yn&iwa7n+h1uH6s$h{heNBl=@V~KM<1fqTadg1^pF%g!DjfaenQf+Q+-168as8>}TcS(R}fbw3ng(|N2?yxpd-;$D7<R8cSlN0^Kd#?A0{a^68=cgo!L6f#?IBTcD9?M9*4iC#gH~ZAazfW5THlUIM_uh4hbm26|F^o_7Twef5%5#B;&)vfv(mb7V7AJGnL2T<8n9lx-T+gB{4$n6`s)K&?%<e{IOP`qF$Qqpsj*cS#!2Wbobi$x!jzP=U+F+V{(BQ(L8uHiu@Gu{D#<i#xCBG<slByCM@COp6?eIJ}^N{3kr4+GNnrY&9b&+`%0!}dm|DT7R?Y^<){w@BB$jKnlPM=1X=7$tH916vcW2>>|l(Z59^{~BwDMR53^#g@+{Kj~e9suwG3jYDK5D?MW(Mkk~l`P!N1@b@-E*E6-nNQcfgeR-2%C*IWBypi}Np?+6A-ily^n-X%omqjc5_ycet?6@q6<#ps9Xgb60w_4QC5*GxqGI^kXu=a@>9aCS(_|?|V=D_s=?NO&7Y(I*JvDjw-vjeA8ur^8v|R{#3YZvBqx4<InP4l+->P1T22?6=NQ7OxcL5Yu24OP$*`s<}U{b+Kj?R#`nkz;R7#Zz#4T}K47-#xchL}kX0U(z+N;uZB-P`lS-%?aWxLJWs&BLT^obNA3#<qOw%6pa)r(8u4GMi#qfyL_A&is$?h28G9h-M>t)%Apb99w%Uuhxhft$Lq@FjghqhF3>`b3U+8LNkhLJ;Xa5?@Xfp&9$$RF}-gYy4y}0uoOZ0XO3j?Zc!&B;y{)-izEF{=#OgPw%>zpg7$)h2Z*lD^9OW+AfXgYtc_BUqz5f}U;;h>A{~rFp(7R>Dgl@GG4)NN=>drVxY+()zyTw9xyQ;P&tz~<{To~x4N%MiT9ecrI)f_WBZ3c5YVVlVhsctVArg^~-`~e;i#bu5$6d5!61s!LV?Gw};hE4tmwOcp$x%M8{o;a`rOp~(AbSa6Qqt!H^roOGdwN9p4BA`>Rtw>MR+?o}|6Dy43eWe1i_{2pfwIP%Pt*{0IMgetl*iB?q7q1=W9~@;w*e22SBV|F7h;iAjzXG=2s!Xj;4c^(REG{#1R3t(;OhiUi>OJw(A>J=7;-5nh~nABwK9_eeW%ge5e;1i;RD3O2R+JO6}w4ZjJlgdy#gyrZV1~`DuO*6K2{owiVT^$q=bB<BWZ6y-oFHs_o8Bq^rk0IIIMiE;@cdb-nFGzD;i44+4gQm*x^gsp#vA%w9K&m3A0A(A~+{no1HhCn%Vftrj_o=olx6oiA*TOSXu=W7N)hCZC;es-s_Uhoom5C&6F3Oh+UL!PmQyj?OEq|l&l(;zM?)ESIn8GWKr&&PdZGc<Pf<PodgU}iRm^kWHSy8*xZUS6FcSq_bN^F?5rY(YgYin4ZY1?Vcmiad_Tbc9x^b5B&#jn+h7zKg=eN#cdrUrS*|mQg#6e|Zx?nj(U)=^wv)q%J%Svy&L}31U==x@PQn(<6r#y4{r!TcP9@2{qh|-n1ldeRUn!N%<?46z>UVi+-#oCSv27r8N@I=85dVY*3rl=Uz4uHN_4=C#(32Rx(GI4o3R2BzafZ)3YDz{|^0P*tZb1bimT1@6kZD%dZTB2zJO<v7+XYg%+SelmETyYFhD;>mgIbsXRv!!vR<B%!ScoJOehb~&ouvB|Tj4u>F#O&5Afr5nE0qyqIF`$u88q-Y?yPwg@=^fRAqpe~5z?JHMGmo+0m#&==$_Yb0<=|&de|I-ws<v&oUpM0?}I6=1%9=gUkNd*sW(ePr`=x8>_aOc`Tx-p7mV55KO4Z25wNe>6D4g3Drs)2X5K9q`PIw#`4AjOBA*_(DgN;>S+Xm;CBCnO-b^3<2E~x<38ve00>^O2-6?z11$lL8Z($c=miO*VFE2omxs=i5w1hNW&jtMBU&$X>4&E#fdi2rn2&zT;<yex^{d=~uP+6BtzF=7a<<tc>CqCT)TO;t)rz>fJ4wq)I#DL#Wfh;hnpOO(t8-ITCcpMsQE7-iUd}`#s*j<VY*;a}ISn%@^OV<M&x==8<<2aSElYlS>VWu{UgKnoLAedR92thYVQEC)ZVK(Yk<Nw$Qi#R=x(ixFlXygN!2t{SkvS_|bZro@+s?m(Vg)VaDu(uFuhd8M0A&y%eT7ID-0a*vbw(D|g1o&OvqOt~WA{m3x9z(_1Y}9ha9cR6H8eAtem$9zS6`O*a|Cfe9O$S=ZXUwT=@C=Ktl5y>_Gm{)~OAcp0lx(`D-xdZ{k(oT%npd|sgx_$|aZYq+jZGvH1&Y02ZzWyDf<w?z$ONGk3x9Ou<kIZUNc$=JGi~8FK5cOSc6z_t@WXvw_fQ@2|1-&)gT?_TJxJ{B1#DiSMg_wCjlO4L9#n_4e<s>b8ON$<>~zsEA4VhPfuFooX!6G0Ec9mN06op?pEt+U4u~9ybPB23nH5N-a!;cTy6m3eIKZA`ZG(w=abn++rs6+oToS7OD9g`=@3mef=|&N+6;do1BD{?Nz+S?%DVzOhE{kdHwou4XIC9TqFFF|ofe1D<cWEHZMTXQ&sWEw=oTsz6k03=4HXPzU5AS>ub#d7g_5rCHxfRC`O{43I`b)^@;HGYbCEQWWG&;?&EAW%fSsdxe8K<pGXpc8AMPdnj4E;NaQ!Sn%+_mnd5Ybpv1hS`gBE4%#6ysgxnjF;Xl`|)XBrVkE<RbnMQjfw4`~=H9@m?P&5=H@H<eYRQ+~3$hBQ@syFQhuicACmE5iud3&bU`7H@%tb11eP-WGFYsQ@9n*1D=IxP2kRORNU`s<4-^M`-5VzjYrmC<;L;m+62RR7nEiDVj8gz+Uq9ZLDdjU4lq#G58r@`W5MF1j(+M%TPCoYnUcGaHxk{mz(55!c1jLU4vKbRjZ0%QL)N|!o<jpk=pckBns2u`%OPyHj(VNrAL0gz3=!N&t%GI}MyCX*&Z&Y5u!No(gWoI81#=!nyDkJ(-5Oj4R;!n)+<rc##|LKGFxIJjk*q<fa~N?mhHG51B6LMjB*AoC7^>I35~G@B=ni3kt0JY*uLA9im1n#q36Z|h;o)u#P6;W(hjNXXCqb~+=i8ZO1{X^~*BD=~V4g)oTk73J^^GRtq*3vWz+COp0sjleBo34zf%BMDt1&kVRFO7f3Gv`)$$!|W);F~O9#0!lr!*((5BiVg4~>GL=Whs=mLHQI==`3M(_R~ZWnmp?Vt3UpYA?%NOhS~bPg>TTJb~*4*Zw;$9*V1LgAA-Xw%&KBEk93stROdRy*KU25HCu}x6hJY3WeqO3xI*KAFgnX%Lrba<-63#836;d>5lhijz}nzl2SZ_o9v4<wbuX;D=7TXe?zJ6g1VyB8DO&HL<>p4qe|TfkyK%t_1bV%hgn0@Cr@dRWFTNyy^t7cRh&5GvSuF^zhrS0Wf#3sfmJG<tgQi?RhJ?6Qe#M}BakK>_O5AXXS!5ESa3o36ZtH}K&nbt&jleL8XfJnf~a2IV4k7&APh#Gf~v`!Ry=75PY)cZrr2RX;~21UfMhqSq4zi0!N$I=8dh?-t)?37Y|V5=0jgCayc_kT@UE+HHo5|8lP@*Pu1|HRZ4w^(dhIjZ*Y-240JZA5PodzGF<>GW#1<5O9cetFvTljdCoGHswLDG;uts4)$x5Fv@9s`5Y3&=Mv7fX{X2k|5!cI;Z)nNzG-$CvE``5OdR{+lclEgWN7hy=`nyDMPjdmyZ2_SgnRECGnG(Si<4QB;!DXT?zsJzY`KMPBfotx$Ge-qfCZ3(15Xo0j0zLxX#EAghj1ojZbYjU6NK3OwZx4x0jw4)W9C59zTyfmn?QJrCh*rF~ZHsRgQ@5gdX4n|4nY}WN473<4B_*P-f8Z{uDzN)BPPejG(Ou?MMkP7^U%FQ8pWmQpJ3|yqY;o#IkjDrxoeJ8E>Rj!7WbRRKb1x~Uxd44JPwpzj>pln3HV!5WuOFZo6h=}~^jYA#e5Rx)(s!;$ATtH{f7q(~cVc_9(`3pJMOY;jnY^W=2Z(23>?=z0-0U~_j7-RNjq@;etX6H$*gbnkYfjx`ym$xIsk5`Y;d4MBNNVfAe10N&c*nF<C6(E(5P{MFb#5pvxTesjjDo5u#v$A@XCW+9LReRWzfEs1}AKvau<$4%TI~RFblrdJifWn3ZYy5ejJ|W-es^B1+6Sg~rnBCbF>)w1Y0QGXZi`|ltID2C=XoZ5DqhqzKJtRU%K+R8Ab~ZA@!5OmB>-LPW0S}=Cve8d)u=d-1AA7#cDH<n19Y6*a6CPSN7g9#Jv28B?RE|OIGh)DIJq3s(x#zjbaTY1sHKm5Df>4N@7^yp#EBY`=-HABNM>`c05zr-E#x*yDM^%;`ck<)o1&WeV9$F-@*;SKwAL}jjl|mf`>arUW0^aA`P&pm0pfb2Yb#!HLWRZCFGBmUWiOUcX3VUfOuz`>s%?M=J&fiID%y2#L^#3#w?n6(+CqaNdxpkrS`WUI7x_Ia;jk(T0O1xxq()5#9eeXt1h!Dy<HaIGAN$p`6SKz?0kG|3sTA~vR7Ln$(zaS1^RVp9d<KORMxIsf)3V%odT2Cw1f4tv1q}#Bvb$&aKATpNrqjUU*+oPN_L!H9Y6^g7^XysB6r@W)8qi_(Q%s*L@nelun8uwFj{>b4!Kej3xC_H<Ha`w>Kfub;yCq*czht6X%WVD041|kT|V@bp{0EWV_^2O+ZXq_ExPq_47SO6oNzZi})ae&2BgSo!zSMMxUF{pNtWpjhv=hVEVW805qmw!=9;B_~7+QYspfS*<nb-{>U-`ZvEg3Z~S$e*`k?YZ*7X?j5okPPimZ8m=G(;2|#34H(=Bs;Olok*mCe5E=9<9e|q0mVjC5CMo^U?)M7VeE@$j^{(H;CZ-l$Ue0<rG*sk5qvKt0xpiH`~itof3){CWDW}N#}e#h+BL#(nbM}+xzSGd$nFlKK$PBa)~eWAi(Tyr09K`=R+x`~oF!Zu3P+M~!W}BmxjD!i9O4j*E!6!y<JTqN>d*=yYjm9Lb;khsKG*6ccbT<a%@3JnnLnNVszsFQno)h+T*iT?MZ4=+m3V<pWTF?e%%L~D4Pd#ohP6^rV({@qmP#8L^v<8Olu1q6lG=yZMcQgg@zzT~G4ryV$|wh;DSK1{*3m51Zb^^|hlnczKXJmfyaons`^mc{oSrxf)g!kYD!=>2Hhj0Fll8jB3#I<HIy}oWyq6V9V6a0j$6aZrNP)?%1|ZNhSVPB!tw>o!<ZK8W-^Om7O$3=yns3<k9tV@&CKZk<69xv0u@i~tD8XjzZ9Lg_RN_*)cmfp+z!nT&hs_*6_quJg7hFGaoTI*}W=dmJf#-7tstAVly4-stGQ40r{(vqV-VRX9VBbW~ALROXdHCsm<VIt(#EA@EQ1|?weMU0Pl|jIgxMQ8f^T^{$c?}JL8n(RzO&xOe^J|;%aa`T}>PlP}k+nF<s#I+h_8%-}6^?`~#0_ZF_}-849GVI#!R{Dhx7t`8-1-OIl(Pfa%B*t;xT~ECOptic1=ekQuSzCX#W|N^bX=A~qc(4a$-saMjY?DJe?Tf&;Q&=!J2P~qSMFzMhkdi%VDQXgzS1t^kPL+}>kxb?4}7<7(_LKvB=)s3M|=Gzb-v**1gZF*t9@K5NlbCp=pqX&DuCArVg3)6D1q`}o!l#b4y^_dt1iZ2d#$J*rgPn*V_>F_7@)@0-+J&kJ&Ll2elH}plj(O!UUx*o^+FX;r64qix#Q)=ftd(OL1@p$1+EdcT`y;>BXS?K<ZyfiZ~wvZ+x>b+>=7bn%hNeZ6BtJwORbl>O!iBq@CC@5;#3w8r@YCZ;~^G8;TuVe#8&sPIY&;EF~#gC+S=CoDno$8f+^~~Yls7Q)!?453XPkpeKBqd8RL_o;OX)5-j1w=>ha+hSTwhL;0TW}v<MK@tR^X!p&oS#N(;1eU5qKb2fKU!B4J}p<=6(aTl%T`mJ)}aYiWe6PM2(MSRn@hOFQu-?*C=NO6t<PJ-`x<<qze#o%K1Jj}@w-TRTcg$}7xyz8Lsp?UU*b_1>_nNlcu9=p|nl5S~%eZprtw>x)IXb5Bv5R!A@^=mh-&qLE2Dnn)Ga;B!f3bBVOCZx9W~DMNSb0-Ge9d8*i+iF4DLoTL+lStq0R=7rY-WOf7}5^=7MU@@?IGSNcdgD$N;Yyecy06N?dOWS|uHm`nB2{`F<Z(!m+D}*>P&J>@g8nfgf?T@JAKXddHMGfhTzo%u<&Fqk48MCvc+#nRd1CWZeF5wS-F$L7(;I)_q+Ojn&-?P9Z3szZJY+GM}ffx#-<-4xohCTl9KmqtfrqyG<EG~vdi#U{@jA&w4-bx=qrZ_pg)7EbPu0F3G_hNht5=Y^gS6!Gr4BW4&Q&#>`f-ABLsc_lXQPfN2NW#Vl_Yb;sPGD2#44Q@h|Ep*~dN+F;e%2J|a$wdXGqI+oA9kXUtZsOXfM&)#=n9UxF2VF3AL{Igysg~T?T9lh-WAc>aqQC`BGYM(1ZF4t(qtkx_Ry$;6Jw8~PQlf$5&9b=eq22K0b$Wriq8+XH!Sgn3^0{{q5zG3@9r#`v;QeoCf<LkqKA!sZ+c<&l2##Y1uf_80g(`c<n+<$cRk!Yn>-4;cW|ic_sQ%Kl&KA2gc@}#s+M^c1vp{D#laKn>k&@XV(=XMG}#xKjBv%);+_`nfF8??Jr0dZGfZ+m$}`zSv>@flf@p*MqhYPykQi#fi1*b&-(%D{IUqK3WxsIp053OlD06;bB#t}(5u)sZqGoK8TnYKECJA|9p1@hR`jQPTl#IomP%qs@#X;K8dx)8IjdW-jVQ!c57bc4qTkJ_J_%}y3((WfijSXM_eN#r<`9{oE#}=JvzI;~Ch^0oFl`?x#M&TjFQ3C40tbFI{k@?$MyWEJ?oryL12jmDxu}$Xrxdbhv9z<H{t!!t=<1cfUPt2WUsRGw1@9LA8gz9SN>wN;WkftqE*Oy26M)afO{~F3oQsSRExG*KC!8~30vBK&{B|;E=hyZ-<mY)59X>X}5Gu-S$y#_KBt5`l~4Hj6a<m~0Hj6m}L--6V*Ok7Y5;!%Lzgn8nnEzGvmBfiIQdFO_km!+x`x1tz5po(cRw{X<13CC?oUq86`HpuH$vxsg2hWL6~&L9cug!}@m<;!tJ_Nj_wO;my~ck@A4a6~o$GcH-&;Ig#Rba^1uz-lYukK49upB*a5S%r;V9o<b4;U<jMq)QZWd_^`xQV~F1g^5<fx?V9l;eC|qK-M7(Cv0@14c)la^qhUhf%^hj%I~+Tj7=mz+MUOXSj!a7O+7>E3v|NW{yJka8fptpLL0S{T^+-{GEn+GBrQIX(`i-^4=|i&141)VAMl%!)~&j8pv736FlKC7VQ~7T*g{+N`>9r0mJ6r{mxr25`9XaY0nyH0!Iv^$BY)2twvPNm!n1Vn@>HBr3s;eoN|qz=5K=|`Jd_IT5uYd?*v+2UXIj4(9MQDJHLo4Jj>1wK^FUt~bOh1m+wb+l+6fcm#r4c$ZNN$r@+(-f69EDw-b5X@HNm-re)tMa#sgy*OlN==3(X^p%T(z>K0M{Gc8*q$t1Jlyo1z<#to=j*(wls5)x)Kd2|lETXpB7R!F*7#;U&8{A-{~a2eoH)4Vo8`^wYp>vxvEuLA)cUh!GE3{(QVL#jqTqPuLOmhQ&UehTi|P&RcbjvGO}Rutp_=*u1G+4XD7T%By}9&I^yJ7gIS^;yNTb_%r!F@V3l0Wk?#wEzA6m!IBgt?7E|XqrwH3hF9Fx>i%(-8>(QtGW^la7{Q6T3J;-CK=+f$iI&du_?21OW!?t>v5$+d{&yr`y%@P6$~B?0SXaJFmcoX9AYzJjiO}h5=m!|k6*<3nI7|z$0><v?RkwsXawA<xr35cj-F?5Jy;%LuPKw&Z(%VkzDWF|^ICBv@<Hb_7i02^2Gpiqh0v>f!@#v89^Bh2(;sM!_3Q(Q$Lm~NppNO$VSV?Pj9VZhY_RUdy5KJ@ryCA5cRfN1yh&~$|I&5~=u~!^!wgZkxqiZF#s*9f&CC~c(2|53Fl<`?2O#H>_l!h!TG}YL-NSv{g!b>!JW$m+Amio-=@*e2RNvwhzj3a_gV5$tqS+ugxAx{|&6q)5O3+S&qr8tnvr*Kx68ut#I_2jael2~2e<A{^FCP;Zjvy*Lh=TCdYdt@_%$r@bT>v&Pou6FkJYGoe^VF!sjuMq!TefVC<O?!Y#QY9kV?~>sMu*v$f;HDq9eFeRNv@q6EGp@37_5?Uj^5e6=_JKNS&-2vU@Wlq{KRavZ&w}x3W<7|L*5||`nomI{2bSt^%Gn#hcPHFfZOH|LADOuE`vhWUJAUc>6`X#h;Mpx?Vi$Pn3}S4Olpgd$0wNA#XeH$dm3WPQ-m-{@Ta+&>l+xx_o}@)i*pXH_AEUwy42}lu<`fM4TDWI`qglbC&jRN}n?SgL#}2Oo#UWLr=WjKQAq>6d<IsU}?a^&!=UdK_V^mJ3AO)0>vP!2|xDFb7yK)ngz=<Z!L(Ur$-wPkqR<XuAssU_L>3J0<I9sBta!sot0Z*T8R-%JDRX5`cB0bo|KvX{@<~bAO5ALi&E)<!ZFKN=QS8ksnD+E$L861o?8-v+83Trk&DhF_vA+W0=qb!p9reX{=IW9y}I5{*Tu-C!mVKXM;H~5ynVp0hUAC5joM-iA<fGPjgIRu0JrqiHaNABQ4k%sPfZ4Lqo9J(cz7iR<;o`L^4=G<OsXf+9HkHTR$A*`s(Ha@2|gY^VQrYN^1b6eM%n`B1&px%1x+~bf4#(eR1s#sMIFRyc1#_ZyJ#}!jOB}&~;X!aC^X6qxL)Ewb*hD|9G8CHvj>3+*qT(rwVLm#CIhyjKzsBT(!kVo(o1h6<v50p)W>J*?}bzmQ^mBFRA63xc1B?NOq-wY0CiECE@h^d$wg^a%Q0_m_bp6cKCech8|=0=VnvAQ{URcgi*VSmlpPY{Hc{nWMJWQe3K%Ctlztl{(%utl=a2H*ZC^2I(KGy-A}pqVR@6DzG)3WE2_U3fjkLxv5t>@qylu(<-ho)IAt0&1ZBWvNrk>VCYw(|v%PoJru}EHvkraLiJ0uxeJuS^|pO-6N<U=7x2^J!KIFq>@z3wM}H29=yfDWe9zwhBKeh#W_9C+#eykp>Oj~GWTJTBKoSe93Tpm4X*zaC-RzuIZS$$o+WV9&%lNGWFCd3gNZFKIUBBGcN`5j`qTV~-7$Vz1IxZW2)Oaze^h{c2R6B+MrS?E1b{L7{HpkHF8^w}m{l>3;3w2@ZJx%c3PeG?Bgs7LS`Xm0H?i_M_IJK`3A|bv12xW84<nT|jBCoZGe+CfKSkGMP0&DOcn*uUiwr{<SG75iuB!Rcu&^7hs+}yit&oFd_SP*rVm!Hxp#u8iHpL#1E`s{_+IaG}&eMz0KNeLaiqAZfzs5uBkslCVk#@%K*GCUMLe6MCq9&6xLa&MkXjeNwbd+1|Nr5X&z2#8Zz1(7TJsnLrDP$pSf^<h6=h82dm%|J+WXMA`p`&|i9RKi<=7JmK$0$hULt8Syq#;v{%8eX@dS;n|d!F?DNUgqqoZoLg0Lfp9`soIl;lYsCE`}WjQe}P6-(Zo`Zy4Dzn+>mqX(lDEEr7Eyu=|FIb{d}Z5OrA@eE&jdQ3cC@7y;t<jl?LTe9Mp1jC9|vWhZ!=nFKhA#Xiv9wdr7kBNm~RrJ1e-;72W>{~4U)j%cDrZAm+ejd?^(DHL37Oa!lRf=dbVX*|F=|0<)Et4o#w;M?o+mS7EIv8t{P_lc>SGabOz6hR6DheNsNfYka<GCK<<gBC0J63=E&Wq>OU6>~*mZ_MLYvw?7oAYbJ{?Cq=Cm&q8qhwqFt$u-_*hX!u=+=D2DXpBk;kdf2NxVwVaewcO5hp!+6JHn)&Q14<v0x>Qn0^|86SCK)^r8~d3lQWk#r0&+GB14`13IkF@?`m`$u^Z8#kydov64isca_oS|5m9O9-zzx~<w<-_rn!U6X}j1vs)VV~iM(+n@VBs2lT}T?ZMEsD6_kt$hgbk^%opMVjU~)+*j7!h`Q7f*t0<ww2lJV(s@oexv`TWuc`iz3gx>&0FseYW4jtjm@Tv;j`8(jM9qq?81WL)3pDiC|KF&M28_@zKty>aL$8ItdGlW!y`^P)4s~{nc3r1%f&03DoS2tT`N(rT<?a1-KVtQSCNipgOn~O%NMVvnAr6DU#N5oh$pxG(;SWE~Mo39y@)xZ-2I{>)^e3K3`7v-e24X^~@Rj{a4{=gE-ZQUR<@g=8NoTEr5X1Y1pr&n<Vc%czGQ@AA!Px+;g*w$zp*Y;<(pE`>&y4lL>O*%$&A2Di&pum7jo+{$`l$UrOn!_Jt8Q19EMYwAeP+%3UbuhqHGPpV~3oWiNckn%xP`-M;B9mZ%Dx$(*k6A%u^xXYy?oO?|o6M;Jvh`U?(!_zgj4a{maGpyj5cM2{b151Nj~47U0NP+Of2N>!*N+e9S?Q@Qu2QH?9qJ|%yzyTRkCnc#^HB>M7O^cK6V?Q5bn!7^`|CtY2iq2&FGRP??hV%jaeRB34yrGpaa>9@5|XDkwzzs;{x9P49H~EfO4RY_lxYZ6QdNjN=%`hLu5@~Y7FObdMP!x}D-;DIZ!ANZSjk+`8$WjnA5#K`+Mo;S8{)?aeT)L~1YgP0nyb_J)pNrGRzyOmCNy8HVUZJ^@MCO*vEG&B2Y2M?>cZ<xpoi=f*(&hrKZ;i*K39L5s})V4e}rEas}e3@E^^k?dC=`HOhmaFCL82K$^_?G$shR17>GH@S@(L#BQgTN>`x(St${aKAdQc9k-0rW!BoQf_NI^XD)6Z3s2z21_V_tGhA)XD>CINF?6>RC2SNpFoD%70;revXXRR~`-~l3BCN)?=X^3~UDv5i*h!{KU69$oSL8W;>XxwIb(3G$YUY$b9T2EY5BxB4_lce+S6Z06ItGYs5<^5&Igv5YD>utRDY&#LoHhStxpd4$(s*)YS%$P#{%Wx{Rr?;p+i_xp4o6(KsN>#+GdJC&pxygztqFTqqhR;B8jqr}*>;-iq8d<WF(FF}b`xG8!&Gr>ik@fNguroFgm)v0`5nWAunVD?spwN&-6ib@g8D@j?d^)fd;w*uu{qFTQ6_Y~L{tzi)NnbLejxdwHw0l*$KLOV{CML%u3;ZiU(~>7MMXstr$suW<&e8^?uY?!jdZC}ko;Sp@m_B0Jq!7)LNRoRSn*C1Nu~0gGCrQGq_Cr{z31U!ChfpMWlfttp)*Lu44+@d3dqRRB{j9slVy<T^wdrrbnSOuGseXI5-9mKY+Jtdy!Iw)PF%KPs#&$bk={u+Jh)csicn%oX6$S~k-WhFb1^qqSOkQ7vlM58sNUyw){tji79?C)=%83rk6Sb3|%Y_L$7j5~ba72f!XGU@22in*fm}JrC7TO?L%#TfA+O#W-ns9q^p)nVyIY3z<;2+8lsF9jTT(E<3xQdf}EX+8~%kkjLe21Z%fx29pe$A!5eeVScojc5*oBV^ZgV$$-oG`B|8P$T6+(ts}MJ%_QVYl7zRBAM>gfBv!@Y1Q!6(;r|ce-wE?0vzDJ<DeY1KW5%=!2VmS$QC#UU$%DC?}3F>#>0EwEoR5X~>kJ!47s-HI6O;oJUD@XmIl#{z+t>yz61;*<Duy3n)dqn*8{`#ORwO;s7g&WE(FFZ=E-$8`8dS6)W*BSihp_zX|M=`IzZy<ED`ABm`Q~m<T>6z?vurT(V+a-iQZC+{;(*W$u<poYX8gr<kj?yPU@v4BpN;1jiWk0Pz{Vis`eDk`dt?9H7P|`8Mrbb&1E6vZ^^t4P1^POBF!)UA^$nWm?AZ)t+Zm|0A(^d}~?g2C}4}!}AmSueZV^NHlJKgg=LnHTVre$>ZV93uIxQ6ZmpRjU{8Ns>3Nx9jA`BlU@lo5{P7_xUA#v5Gvk<1@{HTECIMvXtM60?Z(a1$^Mq=7jd-n&d=BrL^eHn#_D0_&@}-T{c_7UF5rUvd|!|pe>c$NuA7a(k6-U<CwiVs_NR0*0~o=<6wzFHqpRw(8i6q7pi6#j1dd}hTdP6~+s=!;Ulls68&7-!C((U!9?Ck;&4DR=08|a~$S%3Iz-WeL&w_jFjT-@DCl&Qc8TJoM*s1m{CV2oRWKoze2?xklbf)!X9i#?-6GXR$k~#*OF5y-9x#{#H|76#}*h5HYc4N&3E|`Co$o6bAf04hB6-gNH3E>a*=X(TkT~yQ|Z+c1Tjv>SQ6k1hZ&kYMaMEi9`LwPcJ`ioX5>&>?NGYX_{>6Yl}fMC&A=T8QB&K~=8&LAff_{a1~dIlTskVuRM{Ex8#AZv`8i6e}XhWothcNthOrY0xMSI+*oItVlSt;Nk(5K_tDo_SR0I{j02i`Gqc6g#8O%X?0ko&AiF2ndZQMEoi<8Jy>z1n(p7wki-HfmiDlPvYKy<UigI5}t-E+j86#kz9I(oUUV{ZNT;#V&T}j2?d49b<+h}fl}qGg}C*MCk`IvGCZU$(1mw`F|GhCS_H)7F7p3+JoYdl%fLvqNkSST{_;7VCD%gJ(B8<vq>qc$QFtf}k8|I~w8l4*6=5-vG!3!|0}UTfC<go{yz5CSab<dmMPkBSezMcpBC$#m=63)hDwnina54kcmU1O-k2j(*3pf=V73@%6A3L=w(77Zi$T&)%uX_9Wodz>AcFM&({k=yWN$kbv56|up!Al$}pe_Qe(X4vm4%p>B{OTLECF^Yw0YDR=G++@wz*bDTS<<M`NdjncHMwi_0J*dLDgWe*QfIbNB2xMl?yXZfopU@E?JPZx<MEVb7?&BsWujM$vXm2Ofr&}&c<xfn@Z48I<Gk7Efw3SWBw-c_!j*K3Sj6xp2TUzT<mXyc{tXL{+&|=t>rNx3H1<0CCk)w@`k!3T$fETCP9hW!U+@bVi;@f^S^Ra-f<*)i<6vHVUN?an`+?V@K>aYs8!U=jPyWCjNs!r0jc2(^zqFCH%E6@VM|33hTk@+0QLjq$Uw(W=UZL{d<lO&T4r+dzb!hgq->Jc#n=o@)%T0^+c?fpq!**aYA6Mcr6pMG163oc|e2x=zc1+a-cy{_iM3=j6LXjEBxI1uIQ{Y`MUtCwkU})bwqNPg|D)RqQ@YSUd=kt2Faz_N>7OuUFRJ=SRQ|a#MIBAiG^&03+L_SjHmLfy4C^)H(_A-3`skF}n$uMFap_zk)Uw}Nu0`DBroS>gU9M<k*DCfo)OLHv9;3fL<ze8TV&~`>wQKG`AM1<43H<i!`XdHEeUNB!ccyD~Ug8Q78)3PsoJu%nmE@Uh4>oe{fXWE-B_IP^<C{lkG;h3liB$2b@jNK%r<SBBmWq=i=_K^r0k*+AqyKyAa-R?%cPpV>m=!^FX{Df>I>Cgo}HzttvT{q)aNZ1e5sQ<bdG{sUD3vwOa5tO3Y4p}0Yz4d|<Hr{;7c}Y;&Q%Qhc{L2t5D7-(JjouD;geX|iD~gFYK?zntKIRSJK_xmMFvCXcwB43BE>kUU9DTBYc3YWgn_^t&)<08Nw9#4%M*K_;dq6a}97a*TD8E}8xv$wC^$-p6F4=%uSO#^~GrzYj;jf@tY1wrb`N-EkVjOB{1~fj}!O45cVnCtuc;4ED)$*xDWr+#~Rv%f8t8F~qzahyc2XsB3b+`sDk)U<wMyX^cQS57RiQ-=i^ruG4)Z7hZre@61+UVqtTAUjL*So6Ug7c$DGMF>yb@Rj1Xs~>+@Y^VTBgA6a95wVI?-d#^-p+?hd(h&|?F#0p?<&=l@rtWLuYq0p>)b+_XnStALo2$7&E@HW$u9k+C^Ff$EhxtYT7t_`C^GWo$u!brW~I0blIDB$moTF$ty|;j`?OO)1-O=r%#kTVMjoGTe#XJX76UhHM;_KcGeqKNE%2{jvA|SaE-0*PCPJOLsgKeHOV?yEG?dANZVJX(%GA!U3)t`{&HWa7oSu#XOMHdo5I$!>5<m^700zPVZK^4-mT)6SAZ}?hoLn2j)KVfU!bVTX1;6dmE-3rX`KZe2_VIgN;{0At+<X)dd8w(U7iFDLD6Y8de8nZ|FpM%%_l4UQm(qq5Ja%_|TwFvH_WLDSV2203UH@fbT1uY4q$Y|wj@+4HHp<oA_EOHK!u#4;nX#NmoShot8I(4o(5)C$^e8Vvps2RE^%$Yg2Vtehax*NHF$Zcj_u`ho(eS}*NdrS4JeD7F&v6D{Sf^3kpQ_iv9O<yeiR=PQ+r$*-Cb9!Ona0EuG+x9m_<QR-q)F`_DQjcV?l=UzveAS*g>OJ=hn(g=q2=!uf|G-hB1;(AI42_^69%JE{y|ZA+XwRy06h;e9ZC-|wD>yvo;W5PTWt)teBh^pM1p}&46za8i#Hb6NG2Jf4YPdu2n`*z0gFJ3%&b!?h*Dj$%VHo!FduTCRn(~$ggT2LLlGV{t!>NZPAHIPftL5M@cT)D>fuUypzMDV)>(V{Uya2(yC`OR?}A6R)60v>rCqvoER$J|kidl_q|8}ufr}bMkYex0(YlOq96AawkP=gDbtpJ03|_K2r64|{C0T}LXqJE8(2Cf+Aq;bLRl}2cplW<yJAV7;R(YKVaK4jDev&OeJ3gKx7El?-QkVzBU+ry=QjcA(!$c792^&PNEwN8q9=#?b>5MJVajcqh94nSU;XcdhyplCS+D!kaC6$MWNSuQG9&sW%+=jkV2rXg7V63m4(S=LZ8PKA5|5Jle7?D>cta6Ly8VS3NiWt+#YJqEU8o8<5!^f%japygASO?zyKkHfXh9_FpoW^|k{SMv6icT}vY&*a#`d4L=uhX-r|M&PzH1zABQCn>u03`xZ<(1_!0Oh&k5#S63ZAM4oow_HY&wg$b?I1>IgtzeA+zI9$0mTyPGrHyk=!AbE=5%n%h0;UX<#Bl+kf(Tfn3vC@vRk?+JmS_50^N;P#^^1Cgx#A69Rpg^iadIVfWsplVSp7wV#8yiNj5{8t|tz~+x;Y(rVYft1OzPwsh)zc#n><HUs!<aTo0Z@86p-<O46(4>e$ei1)FEu*2Z|YZGpH%s(&osUD65MfDiS(Vi4PwPm<#&E(XnPY4Nd-88Wfq{Ia)OQV)KK5-!Z@<eu0ZB%(~}io)6qA`m01+n|paRmj~*2e}0%3ThdL7@2s+!L>Ba;hIsN&S|xmfa72RqD#jep!xm_w<ph^vxv)eQS(%K*nK8r(}R|Vs)R!qMyiwR%OA!nZI2zVx?zYoj@sojD1Z0^ssu0F=~UPHNhm6D*n*7I-Aqau(LNkOo0K(f(5Ns8CPPd;xHY|iq`a<Vc$(Hv=^8Xbpi4=5K2JgKdn62@iLugZAkzINV2KyshsjIBrH?3`SXzFTi>~wBU!Yt$Psggapaw5g-}#INO;MbkK!<}=W84!+w=)^6+D-4O3u|e!m%iRc_Xy&IWoQENN7ceW;CD+e@FHI49*2@UQ9Gz@zfKB*jy5=Prl<!h*5>6yI+l)Y;!SkVhbgldCSm{J(Du^=E8~Wp@iu-{R!M6^p@yrn9=sapD8Pj)(w^0D*9~`*e&Q`ql<}2g3G1m{0~IUsHMb1}IG*!L_$vav*k?26`z^HUDb3_p9b9{evVi0daskD-a5~m|<xJv;KBQhlW|XD5yF&yUo65Jg>#IfX)>ZZ@B5NkJx=0sMBcDr{Wk_*%llWrK)zC`v>-?RvwyjO4u0QQd26AaE>hhqG*5))euGUi@FGjlf$%N+elmiVye#)}Kg0vL^P04So?C1a8Vutaj%p&v3g$P+tVTzIm6M<q>nBg;&I|LJ`a;gm{Q@G372(H&u{uw4@?8h~IKF3iT_O$0+kv%q&-T{^->v0(gU_z~tDSB)jQOTGss+p(51<X}I$xyiO{OM6I4U>*BsKVz<|HY&#b*feIW~drFVI85Nls$|DzuRmvY{sROwioIDw^p2}-lP)An2|KHf_%TnUCJQ*{++TLmM}-vFTlYGbXw}OgO~r;g@punUQNSC;)N#z$6bG)u~wMi3pqEp6(d++6&PDuVhIG_s-UQ#KfDd5m(P19|MJs2dt`Oq0+gOLp2@EM?7A~2o`k`QgS$^TFOV|dC8+|>O{_r|2=~+D$64;fsdFlL;NOKxffF$tA@+1lvnH;fG|;bFq4>Aq|CB;L>O#ME@4E0V_T^O*k%y)qI^Gsb^P*=h0q_z!{zdMTQ@jxinegy$5Ei_GmwbuMGAIf$L1S->IB3?CWgEt9DgQ>UsNtOc<l;u@%{hvCFo?>RHK!jdjz)6ggbAJuy8NwQitmey*(C4HsX3P2sGOChW=wx>Ah9)6uBNvb{8$XnoqwlMeD*aU|4TjT=GV<~1BO_;1~JJqz-j>H3giE!<HCz{bgAz;llLzVOFeOpx7eejOu*vFOnU*u3Y@jyiQz0Z)&K=#AMN;belaL?IzzlhfdDIgN;9HOTGy45L<S`0mf#r}rQp(#G&?Ei$k?+9-Zp=2>Q7~-l0gtpzJvqFB`ZA52=88ilZNd;>}xoS{P<_%gF{xmGRMQc11zMwAqBVBu0tVUHfOKTW&Y&^93Gf?5Q&AauK?)BBA?L<hVF_3&n4_6bypv+F^BGK<|L{*VadY}ZIxhCoe)8WaSzvoc54$qR4}9&eH$uW=hlQ@=ml>KBPfM@SY5knLrmf><RrZdtHDX_2~cE6ajcNE<#7Stc5Sa$C-AK_8R5WO9ie$@$&6d%b8gI)r<9x1NAEvDSF-UF>vExJvmIlerSg1&=t)uLDU?33R_`$Zz38mh{^B6^NrSgwa2J!V@pJC<)#>T47a9`j1i_RD9USStx7wGY{FSZ{{!`o?>9^GGq_bbaFSipNBG*Q#TW0`Hot%<@ElfK%`^GUkQP_EiZ1_kAkdp!$5-Y7^g=oM(eNbTOqyOzd`^Y-0=5u<E2)jeGakU3V_%0A4mk!Q<kx++)Zy;!|^yNg5GW9l~X*vanlm^<dNkxi57($w15iu)$FOO7GA!?Wp_U`1Vqj+$(fVq(w2~;PShXqx%jlvw7H3)sB9F>1EfN|+PsWuC;lkaejMq_CrfftU4TodMdNT0;2z1Xd*u76vfg!Yt#bR@&S)#bRp3EU33`Jzsi(G=3~7Tov{Efohb#zC?FHQkDthA>Y3+(sNt^NSr&jyjL%daaVRAMbv8d^AAdVn#D#QvtXErsh8@rO)8EIC)6pXqiU(bUB>*lR3s~$zvOV8a;2bQQbUbjfB|oR>8p_`uK=MGjDO7Six?~TFMSehxHAZhb6x%U~oa{x+-poJg}@R0y8b%@qt)wWO$k*Xp?^p@_ceP1W2UD0=j*+`n*CC_zMff-PP(>^xfS8(h&P0z#~%P!!ZxS3iA1hU8*~#WTkn!N@#6umXIUj=i<(u2;<zgq|H>({EW16bUUl29AhXY_t(+m#C;I5ih~H4?~!4u2g4_AO3aR;l{W;;jgU=@gGBwaog#{&qCjRJXv<Mr^u(J&EwH=R+;?sw0taNX1p>6u&Qq6~*3mAp=CG3^>25@aTcIl??J^DF&z9@*prLd9T*hXhjg%GgN6NbcZ|vr;Z+&cDzDB9Xjxh)#5NSmRMBv}ma>T~-^!bj}LHmOr(4OsB?cnz$GDi7qf&Q1GyA8+ei<q=BJ$_>$<FJt-ma9QIG=S^C6%;Db!b8H6N1+@Cmf))vVB@lrmPA(8xih41DU2yQKRdH~u6x)J7&m!s3$^C-zUJD{%cVsRrQFU@zJ$mejI>U>Yrl*2LCSo#%w0&%v0al&&s%+Ks5UL{JH#^}p6slWC&;nm<r)2=%)4a%>k+pPa%giYYK8dJM^unkedqv(1id@t4^V0!INdro#zo{`<?gPSpNPMEmww-wsIuJ7*h?Re%9T8~K(bQ>)dhWf3)=ynxRQ4iK~sRE-EQ|HC(-}yikFv_YWMGpvj~aHssVu2Ldu<I|BDT7wNoJdL5B4a&X+q(bU-!Bg^2p?2%)_<9}DO2f@g&OdKABN9Kprc{@_KMVqB`dJ#Fe2GOZr>{E{%*ZBHeBY~o*5-G;6;(2y%X<f;?a>jA`4oS;5&_~R-`0TmR<Sr8Pk5D+$_Uc*l4O8B6p{r&5pr<!_wMfMf`&f1U)eEn-Dm{6|+eZjy;7cv9~*XYU1H1;oNOW$&C#F81E0<K2fJxn_Q4f1<ueg&B`n3vC|MykC^NADzdk-}}xYcV4711w0HDTg542mJI=KeB&EwBdF?dNxwV)V_p&Bi_XXI}d@9gOl|odq6K~W6avI$A)0R$NqoJXKrYAs>OV<lgi<{*ClNDc0~9Qz(o4&jCHSLY;0zhzji2&e$sA`m(4<;m&iWn!EkP#5i$l*$Ms8G>FHw>lyHm&K3W<`p3F~Nm}bp5go?=tXZL6mH$1Okdcdv&mgwXvJYdfT_mtSh8PAF^thARe21FnY_!?-&`7)|1Zh-=4s~`dSWmuLOydeO{wp0KlB)LuI>y39jzL?krLPdhMY5j8(xG&@l4Lw^`$D_DoyoXCr@N_{5CkRkhCK0~I7`S*Q|L&+Dp*toD^ZMsiPDhTZnpU;ZVURDwNn<l05(K`Rn9n2OA3eul`m*2TksNWw9^~>SYL?|mh>O&9v8Q9J)Vv22@a-O3FumqtJlj%MJ^UKawliw*?1I{x^$xchEzsgx7)GM+?-Qz}M)!yf0zfrpC&zp9LP!DPY(OA7(DSk+KorIk>OB7CCFX(*2x1H^4YqfzSDG3jGDn%D75*_*Gd4`3Y6O#wnG-(C(S;Wg+_G>jpSe9sIhY`%Q#FFf6Ew}d$8l?&TzmAd*7Ft5;qtKi(6ohdsy|)~HV+}2>l$v;JSK)W<Kbuu=9p|0(*>m3>kAfK*(BbQt_Cys+n|<m7R^Z1?Lk*cf-{#I6+KYR4)rvMD{Q7`ioeB*mz^0;=~vG=^rpE`CTj1V!}xQZfeA5hJw@#%;bE(k$Cg~E9*4I|V5W7j*z=Jf&mmdd-;z8t!b#g(A{CG|*Mbj?Wu<|#W+sS*0TH=JNVt-HhtEVJ-~HY!K^_h8lJ8hqv$TD!FC2}2WKR&Z>>-fiBP}4b&e3=GC12QuGh$H5BLqhi2-wPm!Q#5w;h0$Ub65S$6HPh5#lCe%UX;3ra`0~+I%#Wv1=%|=(AS+<j~nZ5D{wOONa@voknim?NTvzjLaeVqhT^29X~URet;2c@JdaePsKbk{JJyR^L>b^{;%8qGtGmqvL!?ft0U~k2LS$yyihlc>N8#d)kIA$>e8e3W)@ZAm_tJfv1&eFzEf*?D-Rbhzxt10#(M?ZMvV3n<{lu3MoMrrQDqWZ`<@+8zA_eKvvmKl*G=A*RB}7j!);gkfB<Mfw4ap8`eC{eF9uI#}Tp=HM1ujr@1DL)VT>?vNz%%dl(b|lVHmNg)mRz$Z`_3x0()F*+^M+REUN~S4Hx{m9u##Tyv%r5^kdxD(HX^FKJ8z%p1#IQ8O*or0k)el8T~$>g#jgQo>d`_O_uzy6$S{-eykylWuv{ecjK7w{Z%N{sA7Mm1dT8$NDaZ*(oNOYngxF7VWxJ*4&r>`NJSFuhnC<l#$Ma0?Z4v%O1F(b>e;}J-Xi3)u@e&<-na7-Ce=pgJfCTVR6qTKfFtsgGmPUrlys)=VSGT4*DnyU&W~?CcR3kyL6}!AaD@zQeH;v~9+vQ2WFxS<^u^f^xjd7f`v{Q!VD64txo$vy@1=xrT%(5cTD(U;*BAXgEH^R7i0`H-aM<Jx&qM%NGvA0alj%;1DAHgc3v)cfZ>KRra6)6bNNxH(ITuEZun{EeZ{G9-zsTkaVy@HcvIx+&z!KbtJcz~S%X-0GQOV4Na5o3D``M#-13ad~E3{k_PQgF7oCqGEwS(%}}Fa5w<=VM%^-p(-{{88oI!)q$FZ9Y4;zg^n@%nereS~tfdgi2?`Q6!GmV!<_2VMJnlG?ge`IJT4Ff=t{asRtxX07*K;_x6awN$EKtI0#sbLYlVrC$n$=<rYZIln@0H4P(3f1=NgGdt##UP97M5@Fh%g#LH)2zvpZ>DX5qe3<2YqKF#yCIF%xkLTwwp9vpCvROZuJLQ@2d(K$Um5xQo}LInQatbL8{CE$Z;M=nsahuZD>+Jz4N$O@@s-e~i4#BgkINL!o9d#q6hg==?R;43CuY3<fT76g<=yr8u;kJ8}nk9(P1%Esmi#H6I~>$8@$1w~`yvsd&t@a}-{7;K%u%Obhy53vvtHGM$@(nws!p2U!Wa3MVx&3!_hnXYDzMU0z;7cv?UZn^GDSXb@bBcK!ue}(=7u~-<W^@0sPXDV-h7jWY96E7~oq6SwAXp1ji1#k*$E(&DPu^=&jK_%4nlRcWdu60B~kWRN(8ay;fgb{%qnTOAe&nhfu1BZZJiJVgU4)u>04&?tcCUpbf-IG@u#XrLAwP`Y(8hGnp;d4vI&gifNy`~+EZpUT5fM#=PbDzvbh=zU@f03*RA(F+=o|Uq3IJ;7<F=MirclE(G_-ox(uGuq0q|gma(!EIrv-$5h2BuHaah~)E$9JljF_pE-`;gi!Q44BC<3Vv*b||GzJoeqAQXIUhfwF#U64}*KDGT7cpmI{S(n5j*?Jl#52Yi@Nb@az)$Pga5G=Lb=;%&*2fanTpAOJd*lJL_o?L>@NBM4C{*%iUpRe%-g%k!Ti3?k}(S1x1Z4Vx6bhv_&J^+alNf?N0ig*04MJ>Q<L$ERCf`|YUGik1mbS6=^*+k$5ByCG{EBo;C8O-O)qSfltri%LmiN^}E#HuC*a=4@)4bYgD%qp!}qU4_rUi4Xh!B|&ivWZ06~3v{8<@f2@(0c@2HT~N@<>*K+bb((!0$I{2}26PmNMWp1bW+{jiSMBg*T_%VUim>M#3xwgyr=a6#WagetRw+H)fE4G@C35Y7>hniMvHXcgQD1UbbQV?X81OQhD#@W!B=kKI{Zd~<?cGtb5H*kgxZI@Qn^$N6mXP!Dnc$=3Hs2V%`s*kZvZRhcg?4iC=vs9C^Tn5$^6hg((g-y?EBb#1FVi*^xHF7<KcDh|(0z^ZKyD?&UA#5inT)$5#lE0i8f<L^mOdaPBMMAm4$+F7jMowPYg->{<LwOXz(PA{JO|{4GwkZ7!Lq!~clL8NGf~lguR-0ZPI*-HnvB>SKS@_kM3vYj8nHvSpCRwry~HdVbI)mW@86SL@fC{x_Z&fyzX+JfBcL<qS3-e_fYiX&s8JQEGj7jP@z2)^M_IbOjz!k$bS_J$`qt(ail}wgz=Rl()5@m+v$iTb1ZVy8d$8@;hYpRyHqgAalQf;U0Q!oG43|HFUdxIT?&-}H`t~}OL;oSB7(bB&YK4V$BP=6~Q^3fb?}lAs_6anWX?D&cq4+#*B3TCY4`mmU|G}(s8BKkSzFcuQcU|V7z@0CXqEnN;(UL*7OBAG5(I(EEiTF=)+n2So0T2s6q$zBWHnC+9)p<@AE=^s8Dhqr;1o?W`Qp9qZ;B(4e+%?wg9H@Kez(SimesciC{&+dPrI`CLQ>d@P=3IYh2zWz(h&?C}Qd)Y+vTfe7-7BrfJ?E^)0bK4Vp|Qtu_l4yEwvO@Hq_<oleZRgHX3L@%8d}b@(2I+2gNheSwi}KcWm9RRRqJ|326|$vucR>Z=&iRod`sw`O`>3-*9>%OXD=~l^SGs5<i`Z8^#`)yIt5(7vQCpq*8EtBs;!6_9#T!@d53CoIP9QQ0929)@KH9>a;i8J$z3MRMZ-9gZWXqlRHQe!z`2l=mk25b@fUo`#)hw|d??-|O~PD2j_2;E5|?zr>?eyV3bs7^k5=cWuH1>W`9WGcRthdD^63S?GLhk6lNM%8m<HJNAIp^BWihV-!s^4gD`AGEqJ0|Z7hvVd0jyXe#?J)yjRMf(%^F_g1Vz^*Rg>uj?Uv@X7o?d>^9HN&uHV@68{lTy9S(o;&p@NyxbOqGv7`vr_p*7{41^gD0CMG+tQeim(hU=FzQ|{5?Fp%Y8PXjN44?$Qq>-xNos$czUWHFQSVhP<2#%kj#GkWB5=g8d#rdp%ZPa+!EdHISZrMVFo%Yz?Rc%$7XYcTH$z-G1Je4?0^yp)Ts*mVoxf)8=JF^F@uYV#5ua~P8+0VI=-wjo<ozT+l{AeUX{E}8-8(A@oIQS>SH39eJ<4gLbH2D4SJqW!35kQOyi%_|*$HUf-Zz$|Ts39<HgwXA8dmt(I5sXXGxSpg@B;NR@$>W3Nknx!fYN1+W@#>w<O?-eah1R~4k6$z;lFk#(TVf|WZzgAJ9y)Ebwygyc6!QZQMg0~}#apX^uNy}(>QhsY&{`_qQbn;eO-grB#ox0#+Nax+J4_gBde?1*4kS>Dbvo;-V!IhCNvI2M+svK?&l})Jdlolf=rlb+cMt(W(-Ycsa+U}~`~x|G9F7zU1%*q?e6ovtVrwb0R=tT5UqPvgQ-a(_g&t|TAs9tfbi5PmwT*Jye{XaHbg5YifpGQGQ<$G<Wb|U_$y`}e9XlcVLE40kK3S6UkJA-}zVIXPh6eT9vD8L5mskQ^x|PRBtM%@p1iqJ8>-}+mdN9Y~9)M-7m>Ws>HhWU@g-sceddg5W1}iU>#;#w$7CjOAWI&<L#JNUL!>Bk#@}hL_Iys9|R{2}v@X#=~_zR}aq%dOBd;amN{-!Wu%E3&K>)dkZTX~bOqgHVZYPGJzLA(&N`CNoYrskvIpDe=UlF7$KJ8f&2!#o(S+@D-Y#u20VM~5Uv!6|#;+-pg}dLN+)n)_pQNA;+i8`fXT6H52n{-eNoO`g7zLVrkI3Z<W1c=Zt>5o_r)fwltj58J*?L7_PcG9Q}OTdZ2lZ?AR+hv4RB<NISAyMBN_d;^2OaS}#>gIvHKFTvVNO>Nv|LRnqQMke;!dge^(Lzj*4_8?o8S!|RRiv;X&m+(<D4XwFG)^X#kaCMi#XW`9YNNh}ZvA7&C1kSNlZ1CrePiMj8Vc-!t-kolzz%wT+%lP(F&Z7GpTFjiyx#||@o|A&Uk$aYu2;$C5R&v=enItZWNxNGbKo(7-pdp!C;EnK$4dUZi%%9#bnp9Hm*r2u+v)Ub(or)oJ1=p4wi*eJPX8_YTrW^krOodGL_&88y6#W3cE2%toTj-Es_kVqhGonrEmnd#xK)0A+w0GLtnZnZi|A2?C6j;R2i>bJL{v}sw>dd5KFAT7S#6rgGYMm$THFkF@bzG8CzuNsG_}Ua)vRy-7vQFcBg!7(5Ci7~}QfPayB#Yjbsu(fJIOPv^3%Eu+y{qkLhb;jrNd4*M@n$_REyEIqcKs+N=Y+!avq4{**rHOKf<Q?xP;F8l8Z_#rWSn<!D?W5_^lD_}mx1iqjLy(6FyF`TDGHOW{i5QlAB6ynzUXr;bdje<n9$}-P+(x0CW2o})T-*eBSQvaTY~HE0Bx0~INGLKAe0Q`+tb##NmvJ^7$^9RL<TG^S|jZFRjSgP-69<f3jZg)WTe-MCuWtNplK_lE243Jg{w8JpAiT(1h?!D=*QA{W*T%)YwCFaeN7Qm60@+hu&vq#1Fie)&wm_wmgWupqRi)wU?Gv6*a(76nL?6&6Iq{&31LFdn&3%p513e$Crm{;uN)PWICh709+nhsM4{$xMd#H@sPMjT^+Ge5MmlK(9JpVkG~dePj&pc1YSyQ#(SY(z>XD3Ji6rv9R_Zs5OgvPf8gW$dP&eiH)S!It2+_;7^V<TsW-TAmoy7R8lT0qozka?wSCOs1R_vSj$iAz1p=#}3lgNJ1KgYmncZAZixDKs4T|fO56noErh*RSH6Ar&?X3gAYE?5YZxRnLcC9puX7DC2Kj82bmtZ9MN)s^J>x;FJ=FX?%^UmfU+KX9#Z+*Lyqf={k;s_+%Pr_`DT&s4xeawUrsXUBp9nl9Rs9!IaQ1ks4diCKGuNmQ2Q8YcNUg8rp|Tnc_$X6(zZf-`2X7vE8zq_3h;{+EJwS>b`z!(}tq*>jO+#u4C!zgLPm_(t>)Scdh>!bq9$VyJ3bO~g4(3XoahGSo>fsr-x|xY6ez;${mw%VLeag*+25vNq<v-Sf%`lFCn8U4%)G_VgN6KyatpUFbJg8zi`c9atwu+u#GdoyLh~z}eXLTB(RFPP61%d$FeQ@M_XtGpU$yCUpvX%mVA`Ky!NPmam~R#&U<WkL&)q?_M`vv?Ah`<z;iJr_j4c88TGN0XSpFcTm`5&SLA>q?q(8>HYGga{k1zw341^9eemGpa@#~<&{<$aj!sJ+lzZ1i15seBZp>}-pdX~ez6ND7VZ%~(g_@Z4V@`FrA=yHQ48st3msLizG{=o;DAHD+d(ma-eq}g#1&*9pd&6T9vOxj&V#4Le50o6x^?bx)O#DCLOqdVfawTbzLJ92Jx6l8K|$^0ERp@8lz0^d@<NtRdlc%vq%`u-Lx7-xyNEAPOL%k@N*Kw9K3v*xP$-K)9PGDHh;(Br&9ztQX2_XSd2l(|3EmC2O@ho(t+5T-c}#G^aqnaw7S|Nwp0`yCPli)ns*lv{5EML1;*4V<f2znPhEW(eIyG9OywrizLgQORotKQkFe9*LC5wik<CO6EBQlC7bByAN6`j!3zDs)T?~;@Wp+7TGTMdjwmTEu8s`S3eDDh6g06%W5oEhLc4|Q4THW5yligD;?!!rh=ieh!9nT@0N8+U#vUL+cYtKWZBKXBZBInv-oWVfd{x~)aE9zoVq%-sM#_QPRt@}*-jZFU&%sSBR_6m{JX-S*`})O8=hsfMU%SFZF^G7V6nGz&j@8D7;Jt8N7Ft_1w&@FLRiKkO?dXEOXxcSl*pT2A;zLLR#_*8n<r5@fXsW{9sbBh4y}_)Wjyp~0Tj1`1jgM<xy^fOF54$?c2`?b@1&Y$yEx$d#KMS5j@7>5!B2(8&6c#;A*pKL3&+;B<Oilu(pG5}+7wjpc_z>~ZW<vmtkcVWePvZ{D2yV7mWc+sLPk5Vi4)QZ8jHp>U0fuqpW`+3)5yge79PTN011|L=C=LvezEb1Vs9;2Ta*jE7$rGYTd%+H~d2I#*7(+y{srkzy97xKDA}ilPY+T>y$Iu=^=~C2~-B-E^Q8{uVh?r$D%$a&s`W=_izhHj(KKM3=uTV<+YbS{w+m0+A>^Iqp^@3QdM^$_z3+fQ0Ox251)s2ooa>*>GPhB$!X3ApY(-&5wk=G??8Hdzi7~`=ccOrJb)R;=EqKV+2|bohbY3GH>S~yugA&(1elwLGo>q`@!at4j(MpD+yK(mQu!oRh=^&%lHJ*aKYyebBUGtC5~7$TCN^bf&$U)s#&X#7Z;e@(%OeDK0E^)=(3Xb@DQ{6;Sr&nZ-7;|aZ|9AWgB<ZC?R#2tTZ+eA=_#1)fb>wvpE7NgR5{(YdDf(d0v$3Ehe7ac;*xFB;{m1!xieEQtz)9wVw7l3GyQ+bK}f*hB3myP^0=BEdF5KD|5pOGc$()U48Ekwp`OW3u3SJEt9mX;ek@T@AG8u_{XWvzckTZzH}H=LQi3E9{p1)N`8`d)4$>6v4bAoKjjFU?+uuouieIL2GD8841^w^ON7&bn#p9mDlBMX|6&I{VAn1xGBi}9ccmV07xoTAHn9d>R%rXyAcvTh^@(?EZpUv8qb=&1uc^ZJg;dWl%wHK7{yfVmm&Ro&Ur0%$AXJqlT1-OL(h9%|%I=oc^(ilPyEEgAQ#cJ?g!(KRtW0jVf^CW!o`sti>3qOS;L3y%@m^D*Y;6fR2Rx-NUr#heB*#4QLe^9SPc7ks>i!-sqw(yo)z(5Kkf?iS55m0?C~<DG+^YwUDcLti9vib$vIV$h0g+;un)chO6+l^Y_n?08zBBBwo^<pG9L_;p#4-uVgJlLVX!t^&LzNmw!D=AKQ<QX`!pzndUZGVr#;8E9H&TFLb|xX&?JCVrDHZMtLE6y4<wmxCA5gpuk=+}95G$)M=t~+7q8npbp+ATz(<XDVf}t0OWMG()4%}DnGvxh>%LAsv(R*E1W61;RxKwl8kox^F^ObnW9`TJYi&sa^>Nyr7%W!Cr{bPgpt2qp@$+?$DqDs)3e<Z+bwbyCDtT^k}*k{$PlNv~lvL5#q?Pdi0@}lk+O+n2t0@s)HUsbFH&@YD*ci&9X{1uPN#It9ixh6o-K`IGFJzOVP*i?>xE5ckKkV<Eg9=;_q?nG%xRbnF#;zuRe&+060wL&Vue<1p$Lza883@>KB#j#5R>5f~r#TR;h;o(LA$HsMBpw>X38cwL6j2vUJ!7OxgwC-eBx;d;M3CNp}x~r%x0Ex3mcdXK^uO+2X7TEqXz{)_<klRy>YODGGmZNxgwgYKD(n<c}tXXCF%HpAT&H-Ug;%~b-SnlGv<$jc+8F0;4{^XKd30Jk7K=c2e*heiqI+zaKWX4MFzjcZbbl?Q7kAayH+$!u3t1f=lwVCC-m&0wuwp?a8i6nId$Qll+g<!e~LG42KhjYq!6IazrI7ze*)^1PBgs1V+MJe#shAn$fJp)`OK%v~UwlyS$F&<9HZMQ4Pp>Y}P+;d*(ia=r<&#hp-b-ig*tbf#fL^Xd{28TYvLMN`*mTuvPP)K?Xype=7@W!Sx=LLO7r2Kx~z%3bBr9uB2QB9vp&n2ZPiB&g{kEYIl^cya4@BeJB@f+0=Aj0r=p2nRI`|t5rVnLyLa!}h@x(fE9AoTIq0EZN~H$(9Asd-TB`7C08*)I#pJ5i#czH6UqILAFuj*CE;Q%HuM%^c;b`t$Kyw0=vMQIR1_k$3(Cb{_DX1Z9;_DDU;=JcGJ}tPz;$Bzhq&;7@eEz+E4l4IT$|76P6dYsja=^V^Dx=rQSApue&z%&aC0&5OpQ)t&ERgyv2oQ<#M#Xs7$x{{xD@&Y-m!4}x9w|G4i{h6|VP5H_DnD-@k!Opw-*f)vwb9)iO&V*mzD7kuiTC)YszsSQQ^rp#}_igWL6KDf$TFMWJ@1NA{5xkhMvoCS}}7lNccPp9qthfwwYgV_Lu5fv%|8l;-`plAXo2f^nL!)xQuLk(eiS^)r!b2+4%7WC9=*TA97Y1?}W1sFHMaUZ9GhG{^rJkoIOB9d|IAsd+JdIl=$f&d?s0<GHb-?B(P^PcHGvjPLa8-)tYBsU8}X_PaDx^?N+xKpb<4f+=5YG=ol5jge1a}@A}bluhf{ir6~DoxBjgIQoB&nRXIgSCQv2StGa%3$2f5n*^Lnm-j>4<Ik<|BYjkDc0g?t^@Am!M%PawOl<WFI`h@oe^YgNUfWG2kwJnWeoE4z0;`XMRZ_m>JLr&tG8Zrqww?kx&==YrjTr2!@nOHF>-nbrf#TMedmT?k<pr91}T>~Io?_}<KuJwqKMjJ1nILkC(M*L9^cU88($r3-60V^7q+iq_&Ik3!4Dt^a=3Pvx==l!l>*H(70~g^{sH`BWU%^mf&f0DrC&m-z?ay8a#qmWPlZYX?vU)qp1ztTs;D%sl+h)JBMs#oV-NSOj6B21vfPQwCg7gR4fHGsXA~=bHf@_=RT6mCaMYTq9y^vt<=V%=1dO_T<n4&4O9j~cDrp8Qp-nSS%l4;>^-oh0vg<zXzMK~M<;Fe)7mO980z0FWF;;XMlOMpCyo`Fc7iBD4BX)Ox;H!HB-ca<;Ks%X#BP&JT=!k@Vv&5-b9**dr&ChK2o0{GPgg-F|loz2bJQJlxtc_-DmF_~hgnftDQikCv!H-BpWbYwVB~xRL4=m`)0wsxcRy3IDg`=vNA7kz+ps8U_a*RASxkU(0a7-b%#y0;o57vyjpu=Hzx;eBUtFnhZUU4Acxe_bg?eeS~r!`mUowHTfRfE!-0J1(B5R@3zoJM%ZXj`)BzrEZHy`ygUL57PNCc=r-KNP4tX+C$n%`v0ceuJtM)ES{aKE#MwAKU_IUReeT?C0J+ZG4n{UX_kNV$OYp_rQ<S*b+C54>@}k;z=VW(w~S7qS{_i4V@f2--NflCb!9aXs#4KdQGR=ti}TFvRIlwkiw0NVy1vhx+u<w{I8_q9uy3)$AsG;cIcVo8-^LmKMSZ~6Q>(^_Yx<K!Kn_1h5F<voc@!i$hL+j_qX!Mt5!(V{aZx-`*98#`QTFHGxl9drIr;rvKRx{<_xDWR<>~&;}GYiJMD=V;$EBnHAsFfw8a|Ra!j7z;|<`1RoCT#m}7z}*yQtBgJ$~%;wJ&EM+i-XqP^4{>JC7lP&{G;qR8&*6%?g)kQW_+^uFq|HImav@xCrKQ&IKWDbDZ*XrhiDwnOJi^jBvmcV?!(^Z;nI+))5NQg3h8B1^aSZ~Iurm1ItQ`I_l~Mf)m^fEcCtwmTgWzYz3|4XtH%!7cL<UbV`FynX>_fIi+nI~UG5bjn)gMwrdX(Ym09>vpk{z`i15c$Cl7%&E<S`Sudn0SR;nN+~{cVp>^ogvHs@-DhYRGU)*@7dhN?KRb(#0@O(cmX^Owb^Lh7DRy-Dxtn~-a6AYQ(}3&#OS;#QCLIZlN<8x}Gp?h3k0z;`LuP3Z??N*~kLZS4$UXAi@}{rK9GEjrBk23G!X*!4fI^|ZwYzMdNjpOE(lz5ZD@}ur4@L%xt;DN#tyL|orhmP$Syil0V#<PaNxdn-Z8M*o2erFeC|p_r<=Y<8v}QrUpilXqGeu*PpYL5n>=r&mRsQb`t6alei56q1Y=b9+p4@ryMk4OVJ;J|DEVx5CF*mpnlhJ<8SjimNS_u7AKmOQ`JwvWsS;L!OPs<ql#;SDnhYU@{34=VQ5&y*A&p1Ki0!FZ(a=lKqWlIePz!!$@8$sQ%MP5;9Vsj;Yz{0O?U;2|BfQ|;Hc<jkX99K;$vGjf$&#!u#ruZurP(~W?+RioVzPLEUGf+7w+G3F!2QZzLD3vkKy*O=CXZXwBwkuDlv9>F+*FNm73~LH4lGAU-%cg0xed>R2#A{KF&3yj@dayZIZ`J0cu!<EtkxUdHLur+!!{fhkK0rmi_rr#fg_L-{rGv--z?WFnQ4piV{*8?Hzm5ILNeqv68daO~Q3s&wV<U!VrJ4`X9BTh@6bRn#5X&?eJg+8MBPwZEDxbvsU$_Ol_|}P4;vPs}g2L{$&_dB;MT(02>!u)%em@v429caePD>LH>$eeWLq=KC@qYPVuaF!eD=zg!4VCf7!6StD0bwi^q@i|<g3w9u>n{@_oEc5%>=_2dC86O+Q`r51L85t4t|l@z7!(m{L!~-P4lVD6PY<V19&OFyx}NEu^aPLQ1z^Ra_nYds0^A@d(eVVAfWgcVAw9#mn5X{U-f8~e4|#GOdZhl!A!Cm)xOCwD4B!&u;)Tb=H4>>Yt)TVzYwj0aApfNnaFJolDs;=?%;t+s8Li7S_R~0?%cv7G%M&NT0E-xaXz4jh4=j=Gv*)t+RLSUB%k{!sUC)j}GP)YTgl{sZW$X%wJEqGkX_C|Y-ICIXYf&1Z*9uPFID=Y;-?n^PQKC>rd+vJf#y+*`Q@~<k929p8*Pq7#rwnZ=YWnAJ{=k7G2QZo&1uBUmY3Q$tBMJh-ec^oPE#ujwHhOA4nUv&T5}&8IjqaiQR7%m&ClrpJ{v%C_qC!$vGeUYG#|EPOWUEq0fl?Wr>esB0F<-Ot>d}VSTv+)~sYl!#Wdw71zm+FbZNbzcj2B(iG;+2VF@+yL=#Q~}ss8#(SGXxj1z|hwx1raiIB09)=>ZMheSExN<tGE=ak&ikd8s2t_#l>@Ga<kA{P>8l`>?E5w3>N9**Y20S9&n=&uhc;*fX`t*^Q(#Dl1E^Wj+CWk4G8r4Mx3s_r7-k(l*rpl+B>#fXAaZ2dPIGByviLKy!08!~c;O%8RDhl%NQbmqSQC>ZkAMh)%9JT;u*2n|^^wTs5qV#5Qyv!kWnrr;A%M{{*clRvF08QER|hxyDU-c_(Ps8W=*0B{n|Ps4Gr{cOJhsp511Ag`zBCY-(!*-#d*6IEvyIjZ%E!97+~81z9cy3&{#v_cxY*-(@x_W10Mospp)l*LZU|RncO95dRL<-qDJSE#8Xq=Mkq~FpSOwkd2@gr$=U?8J6z@h0zV^)#~2z->?^hZ2XSyOHbexR8I{5?}@F^z5w~Au7`zgi5Cn*|KZ-&@o;)B1F}v;*<~i3r5*@6KbVOaRPuWLZNJwMncEQ3H*(q?%hS1D3S$o-=u(|3eEA`xRm#vxzXCoJCs*f!N=w`?*@4|==oD3a;XTW*0CD4n<J}Sn4pCU|_|#0=7JXB(nQzXZHNPz4aVC0C7xBAm;ALayiN`vQh5ah*sJENB42F7);7a&*zNp0Gm=S0zwP+BkL@AkVO#Iuy6euX`<st>#MK7d=^#SV<5Sf5!H*#jr@}2XN(P^mOUOaU34BsGitiSp<;4h{9`mykN)feH4pcIpTDo`#58#l3Z+fC-^@G<ULP{f>MDj7g&!>jKdeZk|hJp^gd*6)kO3}3Z5mFJwGB2Y?Gwh~L&!%luDm@Wz<Q2B_|(Sj5O5G#O__r>(gU^#9dkv;kaO~Ligqd;+^7Sv4djFUV^AgQsYvP3WJ@n*uUP{<>IS;`B~F1opTvD1p1g6nEf=#XeONV|!^o`e!~htZDlFAYW%5q@}@<gpdOCK&AB0tYxky6jzKY3QAj25Tmbrm#h-Q4t8)P%XwRJ+P_Nt%-c210T(VHmVM<Ttb)+4SBOX1Q{YQd4|6Q6ci%@lNpESQDs95J9?fEF`b5d?Y`y3geLCM5@KP|+QV^(tL{RYXUu0c9tP@i?4n}NXQ!iNUE%XE<yW!Wr$?BnbWlfqX<_06EM3Dc&#|gvzQtOdsfe@@7@e6K43yFVlh+oM*d2Rme7h?o3G?Ktx&3X!jO_O;Q{BB7w??%07QX{L)5IeveCAS^sv{+ifLFfT+;dz~py(q*9aRi;(}we2^juC<kBZ1(yEnmX@xBOi4B|81*e5Cky}y$(eH(mO`@i=#ySG7fL1eX0q&SGX8eaEx!syVK4#8-kR{)usYwC}@?m+IGjT9A&#!;*9P}3;BRQMe5K2m}T-iMf)!DVce5cNy$D_E14Nb}~(pye=PESpN*e$1K4WGL~lDOTVlaI|ItIOVc5w+$-ius4X*-kzK?0Scn(XSzG4dN{mjo#H4)K>#)ZPJ3b*+H`^F!wtotBB5a{5uDRpyJSni=D2FuG3zHYqum$^30TD2nBa*5aY?)iASivpa-^o|$~|A9%-ML@Z3uNnUashaXkh+i^+eL=6tk7n7yv{CS;(5y;i&b(%De+WGViKyU_LdgH(X``%uhH+d@Uv-Js{MI9V2iuCCBj`RY_tgGzaQFU7W0vjg@|9O%{b^zh@k>oM?Egwn;y9M69WNk4_VM8-U~44TX#W(0*<-Gco`TZ#)(V$~YJlFpMOzzZ}9THS5d@lCm;t_$>vD*`UrNR!8wRoCI+`o}>*_)V`hfbS_JdzU?CUv3cXb-P<6mNRf1+EYxsAkP?qCSGkFLc_Rzq=O>p3QMTz?aEp-WkH%qp$H@%~pD-~nw1Bi}NbQ*_hm1T-mt`Z1clM0s_l4d*{+QVs*Jg0@;C?ux<mdW&30Vv#`d7+4w`>bmYQ<4IgH;t-zB9&<yuEuV%EjGfHqL!UXh%c@L1_Z^##*cmafI%noeeWG8%DFuHJxGUhEmiS$VfJfSxWPNc#k^SSEP$r^*Z>PwsQM?iVF<FE*dj#IJ-hzlsKOYi5X8vT4vYNTO+c(ONv+K!nJ0@Gr#kH4=p#Qxlm<T?zG!5k!k($wNk0RA^6TLhgf6FZi|H9fL-G7))e5A#C)x(iTEwAc`_+hbAD=O?9ksCtQZ0M0nHp5a4Sh62M|xnp-2pTG{C_vD^gY>!`iq1|Ax*1!~wwp=SuA&mOB<2IhksTJ%(Q2iVVw%V4w)^=|Dh?2RHk&h^HP+&&4U?WNm-}!lUjp#ZRb^%Sc~k2=O;MlX9Z=V|+o8?Mzz1YLHw;vb_Y@!&T`+Z{TW?6%nEtWJpG&l_s|{I_l}rgkx}tEr?-W2o406N}?h%YAi7$i+Y;`IhW;#?aDKH!{ogaB!VJT!h+dcI8>zFNA*7aFd>{!BUGeX?+xc6&d{-o;bvrM579cQ!kW&20%sQ?jMXL5xjfJw45O)LxDX-Zs5Ha|33Xpi25<nab(r#A>rLf`m_V6|UFgguq{G7K`sftR6A1ndo;hb6+BT>nY$iA~A^`&siHHQL(1FMt{^`_LC6r_!${`dTPnZd{v^+1Lkl`bb3pWjmAPO1;HCCMIifE18e<;r+3NCmmjWkB1Q{nJ|AOHfGhUZx*_hCcA@`U!pclMXK*+cM%9YduMp>)TDFEcz6rT_pyAn^qcumm>+XauK=*A3E9=T~VBkr%931WQ}_>YV!(#34pN30Vu2pzC>jq!K1<SDHutZYKB*dL{|NXoN<7oiKmMKGMfJp6UqcZz1HE=KVrr;z$k=6a~XURct|GMH@1Iz$4vvN&iwp(wUSPM7kk<v=Kbv<wT{h<G2TL#)K&JN6EfB$(ig4ilgq0uMUO(jTb6rHV@@O5=7i<$;E_GlWi&7(=R3wnaL}3dKV%Dh!cjQoQE>QIb?6ec2MZylk+3IsA~R7LP$#oW7bZB_(Wo65s6Q+P$3sQo{||!kN<_&VK-&Pq6lVNxd<(gkX_<JvtcYTzD@|SK`PGTJ|`B@I6nS;gqVcN!Z|ah$5)s}BhXoKq~0u-%Xt}dvH7;{<swtXCJ`h!7>@a2^-P5x1nclqS*ZDc$dTph!W>Uj;@?crVGR7obz~79*$5$>U`9PY2YH+LQH8$aIxGwX;)}Psv<R*mYK72p{2n2Y^31xK&pucr=$t`4;%VR_CSijQ*$FXCg9WD81aSiIkxhb^un;eZIAE}957k^}5++)G_w^dG#2t3q-#iEn74wmZ{^CC~#46&2IUy>S0tM@Yg{GGlCWJEyi^S>JVNQ4Qm1v`vHl{H-j3N^;ff%w18LPsXiPCCBL8Q7to(Xt|a9Ig-Fd7a{>_lfp7SsPRk236gW$;j-Cye`nn1X7*d$@*{-Pbx}90G28Nra{{5POGUn1+d{ywF$^%)(IgH-~f7g?x*M@LXkB6r)A@!z>sXS-z7I3N0+TY$!9;Dvfn25=5VZ<{c^x4u=*HA&5-!Ec_94$TW6&<{gsgY!NdHu?r=lV?t+osa!p*Ojse#<a;XQ)_x5i6a6<tn7fk^#ivEqGnalXnd<QgmWj|ylbA#gIou9jM-yT~7~-HNe-#{&<VMU6iAk7gB+qE7A%uj<EDTi8&~&UI^|&E!-CeYE!pyxl{}j}mG4nlQPE9AYK`{~TSY$pH=`X#uqiX`=B8r(7_e^8J%Uz}=@`_c?-*u`W1N$Y3%v8PIW76UgqMMMJiW|W~$>DESB$cSl6sgf`Y_eIC3MW|OE#*=lqCCkEd;Z|v{h{J~Pl}m2D#K7{XqO;n3Q(qmNT%#!m&eRLgvUscClgvkjqM1JdpzyD;mc-7HBd(IpcRN|$xNKGU4-q|@n_RtmCFkm%41~7jHiUi;RETIGQio-z?gDxOi-RlyE0EMo9~9=t35a7^cs%3-YBskp$I|Q5Rrzt8EnqPk{0E(5~4K;GDQ7tZ%pTzx~pR%9J2odr92O&gw-C%Golhgi%J2XiidU3KbP$349|#$|1QXDSX+=jIt5L{1#W^P5`k1qCo&N{YrNU4FdFQzKCWfFgp#7zH71Iv6i^m%$ao^=eb_O>@WYxQ6GKQN=HfJrRvD3)F@k3XLZEnK<Vfd#A4xH$V4d;nla*1BnwLCe;;}4#%_B?{dB&fLff5<9Ot7=5M39-L71~%}<z0}mKjedWVO;%Vj+D~Bvd1-Q1TwR2BQ0`z)wjxU=y7=L$FQ34{==rPU)o+&1wQ5q`vqzW0=CyWy~3kjF5NG6Ob`XN98<2|GZzWz10xhN4ejt_&aZ^YB6w7XW65w(1pO<p?;9xLCWLpT9Fce(^GXPk1kEypL-7o0etv%YtLoi?(^3ncsX|<Z#2T`Vgkq;y&PDkN;gFQ&(a?i1%#;;@$T%T?lsQns@Ty!aq)eDZD-4e~95jnW^|3)5u4~~sh$7S!i?<8wHRe5Q9Dyx6RwvP!(a`=66%~n@R;T(PnT1l=<Bv@Jwh}XKgXuDpw2at9=#8Xyls$N|hT>IE!h@i}lMt~HQ!>`UBk^@K6AMvc7!%A;CY;mdWE_n_s8mf&4BP?ZqzM2>6eb1(!${G@3eX<(z(*9G8VHTXrSNDJG=-56(ojHV6o3E#0{{R3b3;8N_c0Y#)ZK#OLu{DH*0C%T2XP^xbuZsO&_B<NNO3ve3MgvJk?P$}!c-%=TX@tbLQak+7n@c*P?s`&b;=QxfW5bFA#I9nV`G+Qf&eB#TVxOS?G=E+M8xni<8o*)r{N0(zY1}PhF3-hrTIr|oA9x4Sx;3Bg};f=JpGXyR;SA;Jfs6PjhOMOhS(_O)T-5pbQDvQ)&fBO^0BY_p?OB4M9VyJg;*|n(aGyZyg-$h=r!{)WDrg92V^XZ53@FM`pAVyhM64Ei^;=CnlI9nC=ZmtF>8+%{(cECa?;R=*BDMPZ<l#b<TUiUAk<)V^C^$XY7(N$YrBlnFoQS|jV6v~kQp?P8};sfEV{0dg&4DLYWU#P1RoMTf>=(EgP<=D=5Rv{<Rlu8+o-1e2lw-d1A_ih4*r!)<l6zthw-zKH!92QdHM4sJ+?pJ50wAHfsc9BM8Kb9Uz!v_)M)oIw{T*K9?h+MdJ^j9y<hIuP_tzC{n!?|GQRc@uYi}I5xH!au`R>7iV~~$kyKXn5o5ux>6cNl=7R_3_nz9+05r4<uA6xn;$yV`b~QrPcSt5`t05G?poB#mBqwZ4>vbncE?8DM!;@RXZ&!9VSs5YGC9*Cu)=PezfV*0LqB^x?<n$l6TVZ@#R26@k3_em;*j!VGF6>JVTz+3YoKeoO!j*G!S0=cic-~My42BvzyaQJO3*4tv5yZg4|NDqe(zfaRV`pl&&?HGN6gBxVpwPe=r-rRhyy`Br!;c+^I@VOuAx8?W5mb%3EwyFGdzpZEn&~)MJxmSdv*LceZTxo>u&kprT#6LEJD5M?(U%_z6=|lSa{Wwhw}2Jm?@F*5-J>sg$eYepF12P|*Ix>j@-0MUk~iq*YBa*eEL>(amP^UtD@D>zx0Rm71*b#}3?16Dz8DCQ7sK>HAsO8vh|5<0;@W5wMEVB;0FgmIj!6`7bi-@f1%SQJ6PDNqhylty!B307jWKK=02|!FY@FQk^=76MQi?|}BVNm$x1kPVvN#*A&zsypm=&|=;e^075oPvy3(?%v{7`{z#0#*7jOrLw7@bemj>-zVJDzDyJ;lUVBAGcy3qZubulRgLO3ISj5fn)jV~Rfj7~n)@$$=UoIA&Tgl_nA?HwG?Df~4RCMGt_A0m!yA79D;TZiGD}aMlLUC5vkrj&3k`=`E4~`7nLmF_F)R*hZO>#*e$!$J19w*)=($|1`=d%aA0RgUgTM-&^b~Es^yY{QxB^GsQIZAxT~u<Ia9bO8F!)qgA{=uAVHH5R<|ojR#@|(#CX)d_EW^y8;cO-AugJ&Q%uT&2zi-!<4c4Apa5gl$j*@Hp!50kbho#A(@KD0=@2$49Q)`Q<t6K<xM!I_ym9ss!FY;vv~VMmfa}xb}%`>n~+FKVRU04V?VpqZUtW@C0nj51Lnn^1y+lM4HeIyOcmm3jywuXkFFKyXCx@VzBhPDl7fg4{t5w;lU&UliymnNoPOlkq`<}o%Hjj6l_#7p1o-peI<46ppo?EuVC*dI*SUaI00Txb0l`J>%|A60u03sQP<~rgd0X1I+xA`8R?f@WAb^oDcC7=JGk>6qcET0IA(M<4vv7BaK|{P;oCdLgc!KX_U0Md4TGp|NOvBWGR*X#AAL|5JxDdaQ4S9T=`60*_K|p%o1RV(rNbVm9<UmqaoC@_epVi<TyJ0R~*1`~kV-SIQwT6AK-m|`yfJ>TSna3bjC3|^~T$ImflAo)=98+}_N1=LeU?F`hOK8F;+0=9xX!GIyL}4{6tp_sG?l)Q$#@Jyz->0yTKDrQr2u{(T^qpUNi1xhBw8VR@x?MO8f6*^B>Y?z54`~C3NuQ(bllupU?`C!mx@zMc5<%J*=eGzq#f;HTo!<pR9T`2*oEf<ui$31U#Br0C5QiEeUNs0}6xYdKfiqCDxxNHDgX|L|XTSnGO#)r{5}g2DtIij+m39OcYOlfIRp#I3|Kd_|x&9Ys!0VjGGf!)BqaT))4`>2F>56V^lqVzfiwHp&Kje*Kd+Owr5R?MOlq#rWje`c~?lFdlijBam&3co$>FFiSWj1xe*8f0Khhx<h+JNRH1n>1VGV?A$U$1aLYVE66KO2Fxq}b3T&tW7BOhXfVaIeT+N*Glm-kC-hMaqJA@1#KvpNZt|M-C)-W=!b2dlUulAuPewW2^>mxEqWkAl5ch4cHmgNWy^wge3S?eGk34ZhPphpa6g_M<xkYrQ=RlXm6DHr>Y70Ia-KAri8`DfKf%<C*`B8e~HMd)*_BaacUbRQjC*)&wH_&2?FHF?mzlVD|}N<L%je7_FN4|syaqBAc+^YhremOz9Ug;n%O%nxeQNkH1bI+Ai4w6`n1-c?pE|qg`6ufIQdh`7lB^Eh~z&Ro*xg;41^%bd1L5V?dNS)<n1v3QM%V`ycbwF$joGlD8?pZ_UbBwvu=$*$&GH~f=%)>7r7s$bj>DpV(5wb0BlkiD>{)aG7>NiwO&@8eM(Mo@Wovl6+V1WuGc$^o}%(;eJ)3b7T9NlAM7%g@~07ii}<SD>LLPt7gjOKuW#o#WJdq<Yp_A6Rj~xzQx`ar8=H=_c)fr*<}_ta$uz)&X09SEkSDvU{2n8ZTnb+7hAlYGPzfWimsZi#VsI5CT@Q-$y-n&%Ec_pR_p+qFNaJ3t=h7sZN1!z&*5kmtBD89>1ZO`J!Gtw7Ow*&Xd2G#zNVv-y`syu+5$JHW1Tc?p8)=XZN#%e+KZym64xgSTvpgw-6Tm&cbTD^0C}@1D(Ya5#f^0?dD1QC4&1$u0P}Cxh7nnJXX#bwop3_uV{jNMtZWzNkW6nybJnTOKk}~&04s0@;VGOD+$4=(vuJ#NvfNQX2+)1Hja?*?vepMDe4(*ZR_fPrjF@5Uram15~WBM1-W{j%57|ER1q_+_cGW8|_1}odve_Xh@B~G0SM;tx`6Udb5kjASw)?amjuq6GO5pP>F|MfB|r0*2IQo;(1b90K3vT%VNR`AUyq)u2N_s6*709Hd(+Xj-qXffj&MSC9_`*i?5jb;QNN~?hK&qKt-D&9aJPp)s?e67v04Bs+XPb&{De6b_7KpLf2cUT@5tEzU#krqJ`8xq2I)9a=`6|Ph5wkoMDgfrV77c7&19(qt@bRqR9dq022wk+*q-FG@I|4B2nkYrygdPV>0R!(MeBP&1Mf{lUDnc9PD&eF~FRnmDa0(mC3*HFphKx-2OXCcbNV6iUGY5CUOA}IL+aJaf<5jq>YfR;Un>1u=cx&=dj;`-iprZHv^h{EFkcu&876HoS`tk-o=z4dRevK1auq9&^Wi8DK6xC$i#x-_tk@)`I3`WG9wguq~JK+_<WW=Ju#I+`)Pkh2Cjf+rgO$;b4yEIDm3i2u0yJ@$h*Nl{xUvx|P>`=I37CRx#2xO$35*LqxN`}80J>~)jOEs72S2h;;vXsXYEoPC}DqcO~mM|uC^Cod9o7zlt^EPFS9W&M&EwjdSv9(I+%-Ai(|O}%1$x)zMMD28KJcE%BH@pvqDyU-1xJ3jLM=rkaL{kb1!#)7r-cu-eO&sQbSDi>i0SvTM>;$w}Utf**c3v9-HO=~&{`24<s#4!NNCx~$GZW07s&94jMP|R~Y7&au41uNHhuADv%;?<;{R~7Cp4&z4zV(NN+mIhh^+bf|1iG6+nkT}3;f8I?X3!(V~=c|!s#r5mASLc}n^iod|E#vkdIp)JcajGk>D)Scz1+hL{Yv|6Wk{JQs20#s$uLD(i)4kJ-(p7FV_+F_2?0!V@(!RwTv0x%q+7}V5?uZLApPd*8sVS9IB&X2Y;0Fo+wIZpN<D^b?BC|#ty<4A8y!X{${d~#idu!GQfZ9!~>i?H55O>mh>6gkwpbOt2>mR1J3=Rldh&2Af*C0?3x4&Ce>g-1V^Th$>>arC;gLW2I(v~b7SM3VTrW$Ma9Jj!*Sn{op*%d9^y0`Q#h`-vx^<Bu5-EWWCLW0P2w7O?E!Q!Xr${J(Ff@?p~;Th)RXXiak1AuL>T*Xq2!+pw+X&7m_0YtX%3h+G<*nrd(83+VRDQGuw^UU15wZeeOP1~R{x&9pZ^n8e1xcEIB{$Aqx>~MOf7WbZ%rEXm~Vt-i2p0dSBEHl)XZ5;-@(zC=lX~V!DvpQttdr9cr^GqYTm++eNu<uDW9<p2ZQPR`+Pc&B~@P{5}mZX<;D(xS_rKvGzGH{WbCEvnRKI-TrhJ;W!3F;KD5$X+ZeC-&mQX%EN?(z6XBt}WC1NnT0D#ltU=vsMD3?)b<PRJI!CwtKY6B$MFDmm|X+}~Fyhdx(EtUg8mppD-KO<F~H2)3*Uto8(1P<++q|B~z|!NDFvyP9|i>`GKRmfI{sKcm*ul?9)napHps`AIk<<i^9JWC7>D3KNPe-y7lSLuhw9#A*@kuS?Ir%P=9H1x_|zMNW2i#r2Fwtd358xIkJ_)nN?RrS}DSCJpuEQHu9ODthfLAhALp=&Aqo1F$CvZwp%uEpGGE!OE0lU4ce7={zhrMD}rN5<61m#1QF>nw$egoGL9UCK5u#G^LV67myb-Vs}w|E}SuUk2X@otM1V6aG`X-zHDe@2!{vx!~+VlITd757^mSsGeJ}%6}lBc9ej|0coU!k_a~>baFFR~5mhThIY?G{ebqVo$<1q9FuB)^s-ZPvdmd`1%oja><5xa}C=!=cl&Gwl(xnhRP*m^-lOE(PQ41ad1e`}hF1oS9@vuTrlQb8l-Syte_`#(V)qQ|H=kwjY%XEYxebJ5J@uZf(<pBVC`|U=4V*|CZ5&UY!C8Spa(nTEz8y(Z3)N%VRXAFj-*8}??&Y;k-kW?a7l%<}G4U59<b68unCD`zADELVY4krHuwkCRN^&5KoMV;b<2FTeZWoXBXj`-uflq%r>4;s;^0bfr<@H|n(wdN_QWOcNlk@B&P9C|icif)d_DZ9#*Pig1_Z%i^cF_YWmaQ!n%uP27*iwbos9@fLCW8?G|b*ZsDTz87#LtQS-+=rxnSYVy%q^O<gW^jT;mmDQ+Jdw?1k<pARK7jA*E$SJ4bQ?DC8L%M0%Bx=$!PY_hqxT=c*xti+Fh#ypFT!lg-X@i4o6g;JHznF&tv6L&#^YgJB4y%rwsu3)JS<e|>>VxDk9q2AMXMeh{%`~${7s3{L5I^yAbd*wkAD{(7J6&fcGJ2zJHNd%14wSqYFL&fU$+0krQ2S<L#O%oDKnh8wDsnX?69KE-<+;}eD<>s2|o>T6eNIe>cx_WH_VCU$K7Xr2Rsj^yLuvUi9ppD9J#b~uxXhy4q&cZ6tRD7L9<W}RSOr2pt7S*J&GC<{<rZF>v4eZ5^ZHtEQY8%%conQv=w#CRn_)gLZa`*N!4+`inj`oJqJhMj(*@TKxpRUX+TCfRJ6i|{cy^|8>$k|)`wFs-GCm@D5b!qo-o9E*`fB11J>@<p7Rm$6N`(7#W%DAS8CVaGk}C}q10RikKM`Ip?Hl$X=^POjJE7Q1dG7OJDg88W0NB?)0_8^&f{jsT4NHsMmZ&I4MaTjQwv7MkmN@Ywz(ray+a?UV4j!<j8UnrodHlYogY1H8+D{Nla<$}jbJ@Z>{;?Sg8r%Y>Xv6SB=5Z%=rAJ?fGWT<>U)bVGTk39_Fn+o9^^QFy?vu9sSIyJKf{4E8w~23#b*bC!AwSEe)&{(e0;lZR?CNy&*|sK&(FBOG`m5|P4XdHp%%cX6849(#gi(OrvMxvdqU2GHqP_nmOK8%zl1TJ3%(4zBKO!VzKzqL9qIr5;_gRp^c!&I3aNs;`d4y|uLfvPG5uBGNHWNG0papLH694AyFxlbomj0FZ@>cSqb?9bk`ZqK&=)8kg;HsDU+e*&9Wn70H!G~@5Cd=s{mdHQbC+w^VM+@LsUcFyK7fj<0b(tA<9TG%N?Ok*`CnV3gUnjb)G<IXx)&C$q)=c&09?Z#^(cKDt_V|s7<KYb3bqxIod^DK82<6FEJLT%eqyn0N9HsD{{S6qJMZp{=sthes<a-dSk!H8q{kLI*+lj*Ziw>|JA>}s0#^C9Y&&8T7TroF@=t(oKB^hqdCxM5Hx^K`Ihn|GnP)oE0yd{jV-X+nk8?@FJcSMjqV*zQ9!Xw|KNv|DV4WMuB&i+LpN^vHnc)xm3Ex4hKzTzuAFC|!IA+dR`N$tkAp6E#o|xRj<7}<~f4td19gfhhm>0{TT)3WdKh#(dwH){&g@!tI9$_bzxR>ch_*(w^f$@zYz6c>1JY5M{QKrbCDTSd_f+0j7R>)9y@^hwS5rtFXbnAu#hAg|B;-${L&u@)iovd8>D3#S%)dRio@L6O9bDvHY2n)UJ^4i|I#x_tQs;GiGZ2V4e-Td>t-}}<S7AcHg`%1G*n(d$8Z~n)A>YlQ3?p<_~bpeoFUQ=?V0xF=ONKLn3p^H=+y<h%Fxtq6&6Z^hZn^0Bv@4|m{0*R6=kG%Ld7(d<|9D|M|-v36c$CNw~Z&d0}Mq9KVD$;9F(HZ~5)Jy~kBGLZYcdz{h+D148zHYibLZC-a#kJ#UZ3XMbl$fq%i+0{=cXe7FDhRlfIqNE*efD7kM1%u%Vc3F1(Pe<eO}BN?z*_zf-6O%!@K|Lw9QYq#GjF}m01;@RIyHlD{4e#DknK*%pnA1ji}DyX&@Mfe^ZVYRQVcR#?}WXx4*ipN1dy$v3jlofcSi6y>sE@(D+K=4LK{=%y#Qp{1Ymvu7~iviZbZ0?_!jGwR>^zY$!L#;2@tIC$#xfsi;I3J6LUtBn2qjy!BIAR%Y$`DTAnNVzTLUtiTlmIn06F~O`u<QjH5+~gDV+zQ==Hif;~t3GwrEhag{wohpVy3|F6?$Zwh$mrZnSHe&qPk-@al=6XNLMoBJWPA5GHRut@=Mi|;IYi#-J(@`1nm)fYG>)KL5_>HCp8jURDz%qum*PjoYb+S}N&2a%w-T}clV*Oj!CkmAtDo6pe9UD$AMTj255&ouYsI71m~Z;k2@h@_=+sY7&hj!F7&C<<W2QjJG}m7~yV<!U)%S<m9;Y{Hi~Hjdv{SVLcX0rO97PRD&R?<a*VNtu_w74y2$;oLRAtEm6^;Ix;putD|^<Gw-$2enyZ8-#_*Gj>a*EG%}8NbKmZsZt){ji3zTg^5Xw5k696KMk0sB2IO(!4NUmze07C2>nV=gjOz#E8uy<AfGPO5Kq|sG(_Z^8>#~GZq09h6}t^<Mfyg$!tB1rL~wRM`Ty>?yOkp@)nRRXbFrLEXM;wQ=dYmM&^^~DHks>ZC>~r<)RRP@a6DvsL5_F1*mtE_{FP%5l?{2lWxGn0>fqf()K@Md%_83Rs|EbBgMS%uD?dgSOMgmZKYg(Ls#P61v6Q$-ab-kLWedQBsG6oPW!)7BUUOEr2(wuEID+eCIi?Azu5E}0W1`X8@ZtE(#Kd6r({-?O8Zm<CkM352HQ0L2|GK!QBHTb<E8wr+w4d4aeKMGIS1B-ZbZB4FEJc$y`NBR3R%a>t;@Y*lhq!%%|Kj6s`ITYqP3TECWx=Sm?3OfPp|NtC?5AM^=K>sK6TMB`KT2XfqKqjXjLSY20ezP*H)`cE78!@vL5p~&6wXI>&M?CIlWNM%ZLc0z*iUTm@iqRvnUUr~ju@L-PeH244KN;>|5^W!939A$>%{Wg*(@u_EXvzu3ri`M$%K$oKP+O!k@A;}DzGa&Qj5&+pvUnXp{L6k2H3+;=Ex`XaPflcBjb2b#hELo|6p}~^RCqz5k%;K-;n(;Eim(2GE=oh1?DaU%D8TA>4wTgV1xDbE*ct`Jh@m3VpI9_B?dhveafRRmpd-EiTYk?{h47p9hL6^Y$`&@i~fTBS0xTuoPIZVZ9UQz7wo|H-+sXQ`cgY8^>wG~E$9~~B+)ckT8yLsfWGiigQ!|78y8h-E4WiF`Rf%a61|qQjm3n)AG!}NeBle#sO^`CSXn4qW-NjYB&P-ZUcCgFHr<>PgDM=ff7B+}w`#>(RTsgf9|35iNOe};P;$nGWS$wkI;XbK;MU*d#gfTyx!PYIAn!i~sbPSlpnPN3x2QLSvTzzxH4$|tf!RG@7SP)-+}4W2mHrYVkt+I~qyP@0tlDBU@dwG-UsDN8w+AU@^bU3cr`h^8l({OCbYNL<JhDif*kzxvkCgE5qe7{?nO9`CWHJfz>Oy$7h1^25LBG$NFgCbJGEu%xROrK6sg7%MgEu(jTGQ=I1qQK@Y*&g4Sd#m?tn<&$Mj4%DdnE0V%Ze|onz5{isnK~+1iE{S+KYbp%`Iv(!|9t~Ds6*lG<FMGA$&Tcr~={DFM8ZtS9v7W^uU5Wdqa?#pWYD2W|y3}|L}fJ#OabCCg!kgm*`wKv`I>C$*d}g-Rf@{74aK}W?=CoV&9Y+4;?~mIc%M6!#;|fR!bbB3I>$1B`pRZ#H?_AoKD|z;bbh}#<jWG8`hl+lf?FN(kYV6I-9G$e~Gw52fHT4)ow`<Sx7*_)u0HZ{BP1WP+lX`tOZgkaB#Q}eXKE^;h>gC7_64`1Lo4y1^dOrHNI$yh!x+vjEl_D0lDu`zSX(eAif63OW@0yu;&R{7k0H-^rT|iNZYos*0hLKdUbq%cEowqqGEg==}|q_TOz8|MF6h}I=0?KOUMIBgfP+TDDzJ_zyH}(w4x99W_b2kr^NaE89^&wU_$$4e;kR=I)8^_gd5R5!s-uof^a}<AvvjX!H_YvDJ?P)Fp6_SQXdg)@d!dZ9Uf{0?8p&IX6-3&EnkhBSrYYAbJfZsz~E`i=eEU-Bj1+)_ybDnt8OH0#5o*2Y(`w~zE^#?Bs4rD+UVRVgKrTx6C3k*;N6<O?h7db4LO4Q#xz{^PAn*un<G$7n7MF0;)1iNo!6+nQeml}XcDU^lBOzb6Q)yTR!DGrSgqAMje-FJjefOjlS79H-4U(N*F##=%ZDqY;W{hs?aXc(ZiNaAu)&N=*=m0_Jf<C;prVv+Jnb^4OaRITjvo%db3E%V3A?f?^;s`NSO56_$4&yJ=<bMT8NkQ|<e;p^f9ImP>l0QmKP2lw?y~gCy13g8r-9iAd+C&rm*+=@Dk9YU7}c8BDd(enyJy4Ju>`PZo#uoIA7w?VIuSdVmFh4c6u|;2<&Y;Zu&k=I0RYgX+I8%@NL1Z63%K%jhF#^m=Ckr2MqApH+*B6r)J?d-#Qj14!TyhNI|4`ov;vQxl~w=0W9=!f3hK9uH!WVf*QvH+e%$S;Q`dRx+$}rZh5P%SukWm!s=l%6mYwWm7aaz`U@(}+;l{zDd#Obx|0$1RDWHL&jC$;20>#^dh95Lbf&x&?q=QM)Lip^dKiAHG_4U2h7-5enu9~had!YB;Hl!|7<F_^3Z};4f%k)~^yJpt5E59|6bQ|kR`TrWL2Jg20w#XbP6mv-M;LuR5yvxg9-}%0NoiyD#t3tX)na<<X7~?lHT+*Q^6`EPxZOg{N;23JcNbv$j!5A?M7&0?rXl2%om3!;^R^2*p+q$7P-R;Kwt-%9;$2aG<plVah?0L)WQ%>YMsEM2=C=NNP%2U}$SwO1NPdyhZMP-WNH-ow@idmJn3e8w`^BJmjZET}VM))pUs57F>=1O@~(`@ybrO7myB?IjvS*w!oNXA0pffV|iY&uJr<?_6zjiKjz_VaHi0a?+YqM|}#b5oNF(ugJ<`W+=ayt#ks`Y{9s7O+M~B0_?gJZNYr;a&uk9K=stLdiguTY(?hri^~Pcgm(o;_*O(bnVa^d{=g_ut9a^X8(7N8#?}G*t^~On)5z=&aJNPgAd{Iy6<|!*Py$H+T8x!c60u{kN({U``@|0cjtxe{IKEj!*zG~Z@rfvvODJv_Va&VXMe8u-}|=g&@JTV^tm1L<Nd+5t*w6RZ++j+HFT}7Uw8AdE>!h@W!n$f`dfSFzYN_u*7t8=H-6Wz4)vXPCYlFAF^4mFqaMT&RS3X=hKDC!9LhFcP}}mMGPNTS^C4cAliM<H_834t@7|m)Y`hL^y02^AXX24~m{@ko4th3@OPd;!gvJEC;bd$ghna-tstGMd0%A0PH4G*_Kv1#W^}eUzc5}+Y%lo?f-4nii?NHO1^Qmj!+II7I&#m9?d(My@zGbKlx_y2O-8KLA>XiHW`|sCXQ6<owIlmh#t9H$<Un@6%P49YJSO9~A1Ke)v^E>lvkhdS))|Gi<UVl!x=}{IDEZlMHE34B@?`?2do#TBV0Xjcs-S(8BTi4d0>T~Yb|G|geuX`aVZ-;le`8x*xU4x$;jBVFigN-9J@OZehd#d`>;lBkCB<aBYIumBi?c6H=X__S1su0;g8)mUl%T{6*49*;65iKCTx%ahJF2A)aZyS$6)6hI<SEJLKI%mGihpEi(zPTy2bT`rl!?D3&N?l_Z&y$q_VG=wj)tE-XjZrXzVkwHJnb}1UJ-Lqg8?&UKNDWl6G^q`uxK-*=N~v9DW%hmc$C`xinn*WGqrRxFpy&10R}|=}v%7Y4dtY7pBBtQi`Wt`a1`93|s~9t`++e%ihK<Q5^z3F=RoC2u>N3*(wgvU(_pM#GziTWx6+UyOUnG3qwmJR_ivwLaH83ckfx&|ZCJq=xcyxRsF}CQN1)z}OITn?+|AL1C9xW!t>Y-FZIf0GYnQAI->%G6LKs)G8)#3m1`}Visd3VGFMubw@Q1skCcEQ<l{{6K115SBCoUceVTBPaLtU;QA*)JtQw5=9_V3vkiA_y5C49l`mXvS?pBGqkSAO=c=iD1NDB)dKBrdl#0Qfg@I=!C&UNs=&1*&UE1iP281A!*Lo=}d7yYU8DzUs1C((qoy(i5NwZ!(v(zYBeRMj5s-g;t(nMM5&TjDwT?%q9&3_K8|=foYh3SVUx|op%F2P;Zku}PUOU>n~WABs0a}<RrEN*f|ypcFb@stS&K87L@G8=Ab>!E1c;h+!(h5wqandV!-lD?XvkD4f=~bi5;PM+7SPF#1zyeKL}=C~;=y3_X};)rBGbf~sLJIs@s1UxCLD=`H;XgbOrXWdwQ0L@LS9%%q?w4oU=kBCmrG+JnLs9}I87oD5e`noTFjA7$!m&G2_qzp^hDJGJh8&#2#TbOhzS=LNx6Vr<U~#!5;hUzi*S#&NOdA3CpxJ#5OuLG@)9o>s)-_pqcCr$X~JqIOGN}z%*cU*48%bK3%U9c2M!!m9FtBt$tcO(h!?^t8cbTEiNne1f{8GiR2T?mMKl-4Wl>1|IAL<ST#`Xu<mR#x#JCO$6Nx^Enle*n9y%L2x<N7>&FrX!sFM*7jgFKt!9yzR*Z@Wc1rE<6g98*ifKx_P-$r5)5y@hL#WRSrHqQ`=wW0838ZR(!>>FF^1H1wFRe>&O<%+5-28~D-Q{;G9CNeDZ2%yyC8uRg(2yigm_(V24l{2=QbB3ZPzAwoA(P!2e5~Law!^DW86>LIsXEI_$pqM@I)bud<lM+x1JRSxZ5P-m>KmiN!fdmrXQoYnTKq`<(9$*{YY#f`-gQz}Nnutnb(!<l3a8OXBQcC$$VHGAxC6VHUjsr=dF6r!PSn%+`fCddIB>_?6S|I`h1>Mj9N~(^3RnQ_)0**;1)tv-Vpx_wPN+Rt@CK*L_*0#dR?#C#E5zI5pJKI;M?RgQF{HatbnAmz{97$=&@*xAU&URI-1X3Z{)E2dsOCe9UM{zP5IhjnFV`M2+7cnlKNhMWhqr-_AnUNc*R4S4Q$9fz<E21QZ#i=wbFnVGlvT>IgZ7pUVW^uF%91g}>ImJx`QDlZxB7is%K%40Jf+JHOM?RuB3$n3@DjN{Q8*x7oBjKP2V}pXCK@lm`V^GbYED(w_fvVb*N39Hu=gCA(VuZl8JP(9PFw`Mbrc$?5OQyUVq+vuoYnKB$gkk+ENB*^XBl%cDJUtYRMrAgbaHDSuD_6vir}Q{fVJdA*(NGi;V-`#Nh?4v_nj#ZqiWEyqZY7C&&Q?;?Tg$0bwj>*@7&=Jf|A_W_ps3Lh)$Qo0BF{qgUeaYbM6Ji3vt7?;NQ3e*Yq9h40+B9`<z{fT)o`ImIX@6Jb!tm>zWEwNH`*n=|E1i!CWw!;!EOatAEIzt-4Lt7)mo|rl`Ex-D&^HkV_FrLHC-&8zqvN|ZNyK$&($XNG9_ja!x3gZIZE|?l#LE2RUK5p5LLKfC|*n%ff`%CI!2SKXGEJ?#E_H6>Ea?vl}fxofr2)sCJ&QTo{PhBa8MSx8RObb%@(aT)P|#OAs^vXD!rM^vyy`Wv9w)iM}=v0RMkbI!i}kKA!1-aM2w7wHM?6@eec9g1Fp$JQSg$9LOdWm{t<%$5u;k!Hj;uUTm`uh(M)Jk!{IEAa-_?dNy$V`(I#>#x#7-d87QMNQ9%&!N20|AB^5=ZLKr0y&{#x7I5?F~Or-&y_oyUSYC07V00U6~ARds(0}^>WoCYBh$JrhP;)j$BPK61QN=TdnB8X%tFb)|62ml5k7&HJ2<UTanWXr-!jG$tR)CyEnG&$W-P(LP8wZBa|<*{yO>9v7x>tf>;KhWsCXMZAMn^#V%VBywa$q&Zw!`{&L;Di3<YMf$E3f)Nv8qdo$cC2KC4xo#RA<AVpUuWAnJm5HBh!~fC<wE!2D?b@(9t4dZk80Z25Nt4lmPm&$S|earU6HKELNw+h*oq9vg$ubT;hb*0Pvf8ru%bQ`3q0BUcvLc{D+vubC`nLjU@hA|X=xpnVIx79GmgHfMaDC#vs_H98^^sj6myM_F%1&%_DnIXEP=LGdM*iiQW41yDAH$vV8IDGI){OVj@z^NK_PfqS$~!I>#t~)s+WKzA3A}2v3Xb;l{;3rrsse{?6au)2W@2sdiJxi)tZ+=#xGS+uqv-UCFOYiEoC=&)R3kMWFKm?>T_P49x`yKnmphqLtY?%e$5urW6m25ZuuBfX8oOQsJJD=AdOW%Izkmj`Jt>@sw=w7*nj=;H;8NPJz$erH1*c7HUNTJ0k8A4ti5=8g=KE=Uk5%Y_#3r06m_<PSm7#C%LBW!O`B=viGjE<)k`Y=HqXM0&tkUpYSns&u0qM+J9%&{BS=0l=n?RW+t2WP)`m>bPD1W%7gmfTbtO&c?XJG_HtQRLYYti3#gWN)6H6CIy`T3!{sMAwgucjp&)sp<Q8;nO5l!T^MyU{b88VU1gYx;E<do46#)S%c992?^*z-@*HWeCZ{wPqFykc0i-DV?YG~araHi_z*tDl+4Vu0|s(VB+%j`n~^Bn~Cpq^t-k=5IB-+kMHhl#VzR82R01C+`!o>SaDQ&NYe81^Qvz!vwEB$jkb<B0U4WjZ`8OvEo!*#ij&<InlcrW_K{HVWxUHBovbl3sp6iCj}m<YkFSat17w|1C5|(MYLzE;&Iz>r+#z)J**SQejV4Ep2kCebz#0LqAtZ`gae{pl$KtJSyNrYeRM!oh3nnF?o4QRDy4BgGb@ILp0jC!>uw%IWTMA&#@q_3T<5pZuB?^4j$%(?!G^H+pvv&VIs9mR9sZhXf)WGQ*+2IJcd1@89!DD!1~e7=FG3DhJX=8lCbZ)lfQm3p7&ufKIm1DPyVuop-(aq2@kF{n9Ty+A!YXy7zq=^v$U9z(70*p&K8XjXvJo0^6cFtF0<TxOKv(HB@t~DmXnW!j_qzVxy25ANvyaTQn6xrze?1i;oZQ6CW50WBeQPwJMucqDPIR4-JUw(QV^-&aBR>xmqi0fX2v`&>6%EG!yVNe3WRdf{PxFaRejf+*V>cs{Kd3#1l8BAUmT}F_nrKg1<SNRd-<Y%2Z@^R-{>?R6KH1AwMo_1$40>qG8J^T+6qV77xuerw3aSm-e`2F$92}3cbj`XFB0KHTSW)8Fcs)CiSd}j6!|^yL>D!P<16&j1YKy05Fw_MG^R?&vg8T0Lrh&^?B>6u;W%LC|%mL`Uz=eS}++Rg*=2A0;lAAR!UIO+?sR-KwJhBR%C#sc4Bw)XH6^u|LiB2quT5Rk5V^pmEpOX;xAgQV24rrMX|1zvKb{`3!g=>Jb79}m_9E~Hu)YGt4yn2Ex`aulTi3`x@-F0x{FwhHvPdPgn>Fioel0iWcQH?oKj%Em5g|4BqOWmNOE=tpp=JsfAw=|R}a;o<Ls&2go|6r1l_Ee9Q$E6xbl>G8eRyd4l1T?@$@W}M5jIqIVck4`5;UvLIYsr2$$p3rs3HTwvqe-&DZE$ud_;zyw-|`wuUn=6E7RZK`uZxr@`$;8K!QOgiMp_eh;6qK+LeqvO^RWGF)s^1_V2~M52<prw_@=d(Pq3y8>EjwJ_ATknZ#MTnj0lIJVG-)t4T}CEo@^0y?klf0Jgj4sIWWw@6Chq;`^HOG)g!CZh-b!60KrfxM8{HL_z_Fg$YXs7Hs(}o9{;duMTh4dCF;<mME7$bLXmm(P*y*Rt<g2o=cjB6ajR5dkQhQdZ@xPL<uEXc8GRQRt=Uv%fzhxW@vXdTqXA?yWzs+(B*{z&7+^H5G(Ip|5vmT1rW1#gef>o#gFaNBu|f=t`rLuh^}$cOT^@1hE$l_y)#C4oiBT3MA`e^jgb9Qg6}l5fQR;`$+SE2#UxiRFiawX6-vq`%)EXC;i`6})TEsxAZv)>uEerS)!MC~{!Vkg%#jbWqoK-NPh6(8ak=oOXDH%!{gt8KFzyt&x8mQIxHeWLqim#zwlIYXOCMd93QOVw>sYpO&LH&awW)Hm+>0xEI%tn%ARHkLtaYmwb0vwQA5x*`0IM&Cc3pRQ%O_>qhT`*7s5GJ(7SlU^DroATH{rc)-sgl~ddn?D7xdn0RDg-bA%J!r#1R6;KHK|Pzb>H@L;@+y@>khE$KoY+OFt<Qg6od`}$3RK|fWT^k=up%<r7+k|61O|AD>#qi)Xv;ua;y37A_rTI^a+@PkDS1!#P5>?!com{U;AFs4#40L2z=QQF!CJR;dP`&+749rnqX7H7B5X`nFsAMAq^U&K@j=$3#cY7;OCqRN0M6X`1Qg5@BLRB9n?}OIKLGw3Matqb{c;6VjProRf+t665N&6E(zTCOpQd57HJq-r7mn9NFT>NfsSw%F6{=(=za7&qL2`WDvEu8E|Hy#s@qAKE#9bc>KpBui*8TSa(%Xt)msRnuzo?IRR?eHJYZmk-#_V`PKlG#5m2obeF(Fi5e@-71I2$fo!nO|&OWKVBAV#%Ce$G%86XUT4=hOZ!h*pyildwv@PM4nJHlAgq+d1TFQKi$r#@h&@F4;385U;37$=uzEt&_(mqGZRC3B2+h~@ZJ3q+l_ktBKd{1$JsWMSI^cxg!-GKM?mLq%IZP=o1KY9HXQg_~nUp5)#aBG#L0mIhjE6I@s?!_ulZ%CxMH1WQi(q`o89i7Y(LHVk7Wq$CEgMQlhkT?;LuJ7IYjPJ3F?Q@~jjvWo@JzOviG`}*`Tt>vE+wgs&F=c~2_cy)P37O;*RZ5Y)S7Z8|%L%y)mzX^E@84!EE;duD<34BHU1tY*_HTlTT!MAfl%YNe`E(5eln>4QF>AW9xSw8hDJJ6@(UMn+k?B`SDMClMaQ9@Nbf@-Lco-orX0@?SEnwBnm3T5jbmEaf7#EgK4B@KkvQruKLOCX&01#GT3<*r|c@M-5*+TA01$!y8|;^@GkgGHK*+|wkQq${BrNC-nMJh4RBgCQ&9bS~y)9HXR45Rkjn2&2_z!rtpZUZkuh3{?z~3P;`~i1~{ARj|^ooPX~5@x-AvCQUoDG$^7*I1YrKQo!gUs5LDnA#d2#sJT2o2_U(WVt7%Ygome7bifB#>LPYxa~J&<^T7IZJFk)5uRAPDk^@s!Ez#EIv2W85?ibh~AsvSVF6@r=KhOURPh8g=_^%}M)n)|lgU6QJRtHpAwT$IdVpC(fsSF#}hHiwW33hr6DCy(@Hl*y@F{D*LNxW;hJpdi){n0&pcMjPwl8J^4-AN7^Wrp-!mMEUlf<fEHd`QA;+#F#7FBwq%^+{3y)RaIu>N`&?KQ*~6l=S8=wf=){jfAy!GMt5W@=phM>rllfmWDdj^2;ucZ{Gc5V@Wziv}&xcsMW|~1*WG}6RhscoXSLyMvlP^2*aE~CxUQ=X3JST)gXoawv&Pr2o$w7Ubr9vB-{Rbj0ZO-x{rq@+U@5P+XoSh;IKT~7|Vv4j|$u|i+krt)=UkRQn&kvh?=b?b)!e_5toWc52|?c)RIGm;DWr!FLKRvhrAy<i%Wzx$;6E3Ra;k|bugRORjpsXh>II-^dO5Xr4rHj5JrsqT^TB}yYHhn7P?V~YVXLaFM)jSW$%i>27kQMjQc6zVp9rxs{T=wgPrPhx4{<BWxjy^8ZlO(xTn*up*>cg05b=`KP$^IOEl;e1XUG8ZQ{qP;FcO%Yz`9{bc?P|!3-Ky>IGo%?dLtCbB2PCMuVsw^|$wD-7D8@k0gnWwp1fQeh?GW@~C)=F#Xd@<rj6qxt_6~%wxm+g5GC$bF@DEdGhXs`=0Owf!vd{9l^7_QVMVpp{{jL!6GjKQs?G5J0_cjOcOLip?R8_AUsBS{}dzt7gLml0b9mT-1({10lnAw#C>p!eRC?*ttXGK(0e-pHlk*Z+viHqwI$KJz{{>itobI_9Tvo(Z9LRxL}@(Jss#kw2n>Jp+_J=<J=>_L^#p>V?`e;42A5(2Cgi;ORzhgHAuls>`PZ5i7|j#maJ9qulWgWW1c#&U7yF^v&AbjOyXtj`pVir|{pfaF^Bd~b9{VozvmO8f6YXGF7jaH$6o@nukfGSP**E1G8{J(sa`(HUG+Sel5{&AwG%My#I&)Sp3uh&&BLgC`3Cyy_gLmNs3K?mqag3SHp+~`+5dByP(MUg%1VjC&#&fOU{}(t|NnthSHD@wbZUltXH!pW;k14}fZ(KsZV~OB3#zDHrJ-pE&-Q8##;2E~EQjZ@dx5td$Kq%P#&OJaKjT7Uo$<-&o)iROCv1uK%Zk!j8t?7Mw?1(TNTK%>yH)7Fi7sTcrL>EvLo+Zls)wJ=3jTs84Ki5Rn>a#uviT8$o0d1t+O13NZ8tDU@>kVa=S7uc{St9<?txzF}TR!YM*5B6DGA*l2wh5r5O9MOSOyBrW2kVs2Wd8(9wuZ=1#XEZ80>fkg%Ya3Xjz?Mad`QiNg5KW;L%S?bvH2-#+)>>Wi|D?AFSx-5_eaTsEo2+t>iC`iFG}3ofv3r5A$~o|@7Px9r#gtESgn8BN<PtcLlFz!dV4NNO?AcsJT7%bUF68v+kRkK7O0aHk>@t;MCOlkw7lH8jUcAgr~5pWO^8TRJAo4tf+w-&T~6v!4+><kwgDHBW0(4DkGWPNgm-h%$Q34s%si2sV#%2Z>5%QkwivzjU!=eEqlXP#Q=_Wx(#Uu#lAh7TT?(!^waIgPMs9$ZsrH&p_-MSMFs8^WKPZ=c&<ZKYpoI<$THk;nttpxHR49)A4ahh3)!{6({L)=NJ0AaMm0%PPXS1ypscRT6!EcK0B`I@EjUGwavj6c>2Y)uhVR<QI;bCzb2()DO{*<d&kacvvxDwfXkt&COpzbdiJu+~tjn?ATpp!H6*p<-QlhJb}tZnr2=tE9vjwvcmEX%mu2)#T`HJSSFhQqO!T_8=(K}UK>K(Y%>hi4i{Z9r`pYs8v!db2QK0$p0*R=|3%qOsQS+LrlBDQCm$eF@_D%;t<q;+j&<hl5&@1yzgNuDvJ^GAEXGozY1^0pCS}R7w4F(Uw~lZCOZveVvnrjW%Dz=L?mTE&Z7S)gm2{p^i)9FfED}J=2*g;=Mm3ajwkI689WO`)2gh+JwBbz(Z{g;bjsiE=w4JP{$0b5-#szuBq@udHY38F=!0kqmPp?6u$FaJg33Y&-Jc_u4B^9r4@RaC6rw^4@zI5(3Nr^K?l>a%6O?4(+rl$j-@Pf_%ah7>Cv_Mv8XAi=iV&Q61H-2$qULqOi84do6uv1D?1vxa<ltNeH;IT_Xnj!AIz?7j4z(XSZi$N*Ii7Ss;mUw<~be0aM!4;y8F5qk|j#FGMroUvyl7U{Y3qeN}u=T0yFve69zEZ-{Y?|YL*UFP{B%Q6vLrM$39d=XGKWdY3Q7onn<0)h<CCv&jsYI^NXx?$J*Fg9faKcdyfir&(*4SgOR3z2Zw8`(jtzn*y<rTet4KmVNWxy)RNSw2w6npLqK$w6XJuo{<&v|()uKq!0>4dp-lOyaS}tKENqEvu$o_#O6J7fg*VR}d{<;9gkt}H&sHNO-8xI{kfe1IIaoPkXJz)BLxFvAHg^l8i<m?Ukfslpn5>X{t&u#6BzO9Wh_o`wYqvum{F=@>y@R4b0f5f>rVNFo2#V1dVSjKfiJMOu-i<?*S5F1cf3C4fwcVM%g{f4?sx*Zaj?t<ynK!?FHw%UpSqrn73P=t2jd4YOzINc;2g$$jt+W<P;8RQZ4XIJIM%b_Brw6m^M8~3|jg3;J#)ctLW1HAUA@2*X&tmzcKThBFg^Es7AcS$%c%(ydfO#F^mNaYr#3Q`e1yz$ujjby_<ZLkPXa%DhDIs?d9zCV+j8i)%>qzY@9Ubr___GwrHKRly$++!{t0hz=l>Nnmu0aPJnW6HfSf9CNTKmiYXb=)yi^I-mh*LKU;_odqCd)uH2&Xq;O*EVivG)G;Ic#Cu-iJRRA@G(X@bY>%(@B%u!!F`Wji;5!!_o0(z89YH>^-T3_-H|mlSKnD032_d>q#sn8#S+@N?a<Ju#>|&tveHwkgdH90;EJo;yq)hISS7gXqw1b7$DAAxbsJ#YI#jefYm6;#)G~_#)NQR$GZ;s9Vbq=`!4K+Ncfn4dwb&!dxB~wg-1*_?}XQ3c-6dnh8xb{4;6|x`Vl6briK*x-)GnWC`biBdT+EWI8=eH9a|u&B?rneJtSGvrN0_eaUSBE&E4r;h!p05Vo3PkNx*AlAM=BtU^<`c(K?p{UdPv3n_^8%0;=^XDh3UP9^?7eJ-%BX=Fgl45}jcShb6y1!Vpv>xrh(qD6k=ZL+KJ_iNwJLg$ARdFHENobb~Ud?MNd{fQlJv8L1tS?$aXVIs4f$SlK`{r4jos24PjR7PBWT%FVi1nsfPzJW$ziqAd*<Kx;+nkPlgp_qm0s<UBX6OIR%K1>30S#{Tc^Bk?0VG=>o*O0ExSiaIuGf)mf%@ZS&w!!NE*dyCWYyT`s=*WSia($V?v8r3bM7P{lIEGf9zvh6hcM+UlT_xm*afz2iyr<u{Q`WTP?gWz!uoHV@QR~z4}OTe_Mc7aAt2oaSGa3EWjZe<!Yi6x#>?`tD(PX=4ZTeY5KrgEtV@Y@94lmEKYldxak@4$BxG4FVTI^M*z<XNiTe=f}+5Z<&Y2*0MW7$-~tiQ+nVCTA7*NVHpGO;DZ07*fPFGzm1%Z!KKb(XwX?)w~uqH0(Ja!GiZ4d5iMXIhRGn-2(A9b-0W+d=@56HWG}QHx25D&|cxUEYQqwpzfCgaI_k#_rdtfjfO0W??6*4<|bA6tQZpb9u|Yr8YW5xd|$-3iL;+MLLP#zmwtZ8r$ul6*mX8K+c`DDe=*^OQwk5hjP=7%UDAg^R1-G90c1&`^48hVR}csTVHu7qgPg8cXuv!}eo;vVmV)DXqvo`_hsjyEgjNqA4U%9cK0x(t`_~rSxMv-)_;K8R<^vvL(}6&86#~Qbu`aeJEvg7&;{w;!To}?IIT#m=jr})YBRHKK{e)AZxj2>{Q!?)Khe4)}FbVkPDSyXe*^0-A#B&=+rFxFd3;3`3*gw#&@?2z3Ldkd8y(L0^nAfX(SJ6CBXrYIKL19t6PaKY2NKr4qY6*fjYX#!!U&9h5YIC>bR=7pIZv>fD_mk`c3@0#cf>vo8G);<$-XG7q>Q0bXk7%e+2k7TIfvyF8kn97@TrS<HCsL?$C!^%R+_US83FI$x4Z>?#sJ<FZ>3B`jarX6wYEn4P^s$$YHq8|Sx}s`fS2tiXt*Zg{-+m&m^J%s20+$j2`qbSd&vv0f9M*WTm=1&+(}TBJ()xX(F~kZ5fv$sM_`@dajx7hVoUV@!Ge384&r?#b*u1+AdC)8W9~3SsMd5N%DRs;Y(Ibj$WnE27gh@*sG_i~-a?YwTS=CeQR=l!`5|5D#b>zXKwGq>RN>;JUvN@1A1Osj*+ZS%ZxCk0%9L*N>JE&$rWr~bD3O{<Ex+NEwWRN5n%i>H%4N5PNVAOg>=z^FueG*tVCzQaCdM&>^J@c?|O#S4xc4+um5=wC9Gjr0wD_oJVg2oROG)u|C-ksBAZwl2O<jA1HD0@g+4_8EWm21cOZ=sGbf>ZZw(Cayo`1w~4c8AP0QYd#$GyVZ<C}6U;W8qQyVMXd5Ax#p(3Wu)?57`GP2GkJoaP5Unbs?+O_Cl0j$bizgXeDJ^x;(Fy(07HjdNF3wAvN=CO2($gaCpcnA;GG3E(hC%GOG5nM8A@dJa_DwgN^n~Eye#h^?*GYQDXXUe4r_Q6_Hs4faFw$q`+WR4bBy3iC@q9V$1IZ4qfS33$fcLV$i@#Fx{QOZGJKWJ1?j_0PM@=931!Z@X<Q1anNQcpE{>7V@Q2}C>z&KR$0v~sWen3z14U#HGilv8Q08iaoh}rv<7(F#^gQpV7&1#h@p+nni(^%%6vVIsXgh1sITtMp}GVY8L>uZ#2rr&Rnt#vS!r)_Rd%G?^F<6x-pHN-Q#88W>7vjf83acUke!EPFN1oNjDVmcaf4Ap?N)SXp2bxX`I9I4ngRq3Ysq4Eu{Eo%YMCj+|18%nw7Jh0d-j|hEqewKs^^BV6CyS<)v16j$DNRDKt}*SmDgG1fv|1cW5R5?JgNbQec0J&nV(Sq9D*?^fn+=}G{HJ?tuc;x%I?b=qf9f@_bX~~js?#-;5mu`x@zUF;M3>-jfsGO66#)iS6(euGcg-FyT4Do`!>WicglzT+Zlw~oMjq0k}kb7s*qUM%RC`ezeX<f7%=X3FIH}D)46Z7IR%hG(}D-eDt!4jGRjJ#llpphsmwp7-!EOIv;1I5`=yqAtm=tj`9tYDnmH|X_IHuna28Sk-}3?N*vI8GAuW`mZ5$z$JN@V0tdVuLe~O^7R3J<x^CJMeq|gtw844b9`hV${lAEc&7?CFTMYyRhUVBg*{U1WrwU~ndgk8Rse&dliepW}^8!EKLz0pZ#+fWaH!BYNvJ=~gIhAO!ShhC54S2es+YSk_b6IKVEF4AACO?qB(@*O|FDP%un+G#&bEm}n!>=0QKpJp)0;mMq+X)YCyK|Yoq%)$SmA32b{qdCX0s!PNXV9g2P#Hc){rO2v5=@TnjewoM~EPuVd@hSRxE^M*avAy>*<&!z>;Hc=mwL(vl?qIvR*lO3Ep@=c@1adhtD58`6bw~H^zrCdIfe`jc9{1^3$EWMYGKJ_b0=rU4J7M6A0<hk#Oivqi^)i@M?fiHQ!-`Id4Eml6`9?a|H@;@2apD0TZZ2TbI7e)t24(5#X9oix2NAJBf*}ySOw0yK7m{;<+Hsr&MAZzipAz^N?4AK*2zbZ+1|Lc(CD^Y9AqdVu`vLO{*faayqc`5TNJxMW6*`#F@Tfa&hmob-((C`4iOvKZ<*m0LiL?E*^cxILKgRQH=OG1dQ_sDy|8c8mQ6dWIMy?hKR<G~ZXIJpcQ#bJ2WF%LyLP0ocK>z4X3re)-{5~JxTL2m}IBk+hoyXajfTJetupzR;g6ScJ63mA!Hq`BV8*vc5N=-h=w<2jpn$ngvO6&+RFC@$uO_o#WvFRIln=3erm-L#{V6Z^ST}1FIBHHe{>)q|D_}w6!ER&lF!mtSF#ci%B1a__^<~nhFy+QTCgY)Soc4b_^XNy~_H%LyE6JLjikP!atlP+ZzNr#Q_PR7W2PM!2m5A9I{0uQ)p<Nx!ngM3WGDt77u&(y(xp7daC&u%m90#3^E9Uqo0iCWsG*sF1tS$9Xx8$K#b2iu(?XZm;yeH}+8HMApYD%uZTb}f_VHi)-*Co2m01RW{MJEB>A-Tk}%M#tUC##uC0m|su)Px|w*i7pMme1BaK#nHzR+*edqx%-@(E%Fpn&p}kjxEmh}7kx|n4o)3*)do~KDzkbDgMGW~>r6Sd!wn#XA>P<^;4j*zLhV}u$U@a@;Rh+tsy3hXP3*~X5N%75XLW0Jp>_lIk({VC)y<n>`yYjX;jtmp9Vq@%ra3W6W-me-`9>ukzlG~C?-bopl7O-j4L(ioXb+W(@n2cffRPZQkwR!q(ppMaiY#&DjijW4sn~B3=^u-3aVb|k%4#y_GRamCjVD2BPzU$N7?Ig{lBKsCZnx|cszyXtw1FQKi`s-K=UuWIb7v0~&-4L(>UnvuhuWu0$yWBYi}yPZ$G?!+znUSgKVlwPPh50KuIn_Q!o?~ZlWEUKs@fashuHgkRG0*YV)%it$O66dgDF(-rmF<pT(QB2^8#yjuHKJh#D*1R+48oN^(RnRlw@;S&=Z$5DdouHnF-t!1TgGWP#g0VDL4l~>~nN6eEYBF4PoAAJS|FG&F$Z@LC`5@8<f--U$UbDfj|%^o_2L=vMHO7Q8K$B(LH;Ok5<6bd!9vM1UoAAY-tglL1I!j3_>=ud|uWIQPh=~q*79Mg)_E=26V71Yzq6D3<Kb)xW<~~>In9G=qbfgH<<upDHoR{ek4Bsh~lw46v39}-YI0A@hJK|(=`H9EAf()Sx`q?ZkSiIw*{1v;__FZfhonLOqz4l>zQa{KnCBsjbdfpM(=^JZg&v11+!_@riFSRiLLZJyGC3E3c(Xqr3}EHQcB(ko(UmFZfpGVRtvUJu2{V`N0Oi8a*4_r(}$ueWsvs&&S*8++)~HWrv}23mPg08`nyAfB5WS}&p6Ug;UpO5Hhg`iZwU6)KgI_hDM!8hY9&8DqE$zXt|B{uVBPD!AmBYhH=F?<o~&Jy{MBc|3=r=88b=?z<JkCk;q|=g1h41Dzj13*^A;jyRH&g)$gjRe2c#lp77tlf?*ko4NY2qFlr4>F(|uB7)r(+s`EUH6^R^J56^_!8o5)e-#J07Ms;D?vuy6Geap?Ub-$#yx_8X$)h*8TF3Y``0OQ^9JicQ55Y|Y_E@>ji^mJ+Nv`eqmpxzrsaqaC_;88-PaLScbzSrnX@2v&VIFXh<nmlww`RlnA9jI*!$MEDbOC+HiEsv9oU_;=%>-B|E9`EhY!CP<`f=5y*vDuZU?&3UZnM78X?)gO^p|GZ>qgD)nQ$2#I!k(XzyK?E-Do-_j^bY-AdDG;YL`2Aw;@+2JNtlY&H6@%8bQV8_M=#k{tiV(&Ge;xrd#IfN(GNFKElfcSv<(3MR#??=i<KhX7%8-pNep)5FAfSA*lS>lgQBZ>+L?cMoaYZek3!WKMZgW8x;8@?O)#agE)-ZhW_dYx-?z@l%4mChJZa`wCu!Ru@jrcAhlM{Uaj$Yq?Nha={h}Dx^U5XMMXBSV%$+6kAa(k07n`#4<ZLoOJc51AT4+=*>?H9FD1wcbG?Ksr+Yt&j0JElsAx(vVhDn^MXyhr0y{}FDqyWgxMdSu@9p}BHT!-vp4nR6{IehdSG!I{}x@*ATMP@?WQ@oN}AIig{kX<rbk&<YG9F+vs1lGJjvN&s9``5sy2NlcN;*bqlbxT2L(fQ)DOuVvgA06;jMuAMD6Q8h4RhH9XK@=Z)fi`K3?v5_()j}s?&Y3*uEdYr`j=1Djl_BgePGM1T&wT^tBji$Z;fD}wWJ?vMkwIQDhfE-60fHE|w$n%{w;LA0|0P0tP{Kr3}!V(OPslq>C#FM@~tttQ9novqg9M*?qG3aeGlYq0D$_5tTrHdra>yS|TDc1oE`uZbP{;~*XVoCY_2#F5fIn+cVVOi@C1Zf^G6VC+>JR%91vUw%?kB?g6tJHFKQ+$f<qk`20obfTUE5FPtS^YApRMAvk((+jxKlbEBw>=qAe!%4>X_0jejoUPuO%^J_w2Vfs<CV8}I7_Ek($dL5EhMi-FBsl)FfyZ7gu@mCx6^2bO^~CvIg~81biy(|YE*DeoKz$*H^PDuFm9BE5iAJZML54noQ8dABS~l+InPF1hEtqh#vJnsO9j33qF=ZNnd!>%8B6{6S^iC^Uwk>cfQ5n6)<~T=bNBjJd5)KOky(0KQb^2?g4lc}uNzs4Q$U{vdaa>PX|6Hd{FbRExR>s;H<AE7G7haUMUt5?u2&@|PhB$+1eG_x2cmH&k8&r96|sDaY`qLP&N0cL5`U3^g?6xx2ch+a6$OU6$+G616=l47@lHS1)JF7E7D2E^9B1>ts_s!w7UPPd!?==*E0TqiOS{C$TOer*RC}@^ufG2=7v1{?EK|o;QV-Hg^!qZ~Yeomon!FY994yj!2MYYRqe#LE+@6V`7YdBhr6jc+W!Or~;HoU<^~GXHt%u07($Zj)l?ZYIT1XgPGI@89Qs%p|VmvG^?tDz>vkoBbgSwxcG)S0yi(bYXp6JcQZhJ0Wwx)gn*Iy#1Nem4r%9dzvy%d)hbWuobG114(fgEw9Z!UdJSJ?R8m4C%!+I|n!xPs6uaDOV2C-1a`kYeO9Q0=_jG{<xi-7XXdK^g`I@x8viY@ldR8x7STF?G+8QXlH`VL3Vp?X3`7=oG+^zQCQ>i`xXa-No>`6Z6`A1i}SS?r0i<P<XUMegtDNefVINhv^<!<TuK_e^3s*D8TFsMV?oRH?mHXo_wS)V3wkcwHfo)yIdG5Z=bo%11U0sf*t5mKaqFR=<}ujiObRp)_SXmo^W^vF=&xD906=Yiu5dWzM38FrAgeI#iFHJHqoVMkqcyt@q60{N!<V)x#Rf~X;}wJd1faHsOzR5OJM^BA#&IkG<C2<=>Q*;?n!mjRJ^$3M;)J0zmW8l^IM?_G&WtE!h|X>uOZ1DE6(Fby^)`Tv9m@l%}aHoy38hDI^2JhT#StLe%VGiIjNh3xpT?RV4_%{IkweF;`Q8=@Ny?D;oAPZKu#Bu4;umuqi#gRs4D3vS1D+&n(n38(V`Y1f91imbdh9WF+Lt2%bK*4^(X>LSxZPx3}j6=gVc~&aZ$lGVgfLbfIg`p8J(hd@7mfq+~P4PO6h)jab<*56_T>^<MYT4zgiK@W&|1vBnomaz3e#k^yyU`RO?*OHp#yJr&}}||5ly)g3p{v2<sY{0-4tlnDemcmdp8a(f|#J9`EjEn8)0jO8W{R;@yK80n8D4Onj3Dq?b*6h^uyaW?kRjmR8SNg=bdB*G3ROt8F$a^7Q!>EnZ{n1<f%zBK<5-%KIg-bYianM*jqd`2wKnVp>>MnKm4ml1v-@l`ivrHD;z#5EhJANgH2!goy(eps~)!R&}C>UPhn1mi4U%2hmmR-dG~0e#5PIB15A};Lw!;17n#(YE_$vT!SkkfYgm>jDuuDBV}_3*3ti%Q1Hje6aJ0G_%zs7PpeAd-yR-~#7nFkO0|V!sbb(SgKK1n#m-UcpiWbnNvi|=04i|{5a}Av7ttfE8!0PmKD*1yWxrbWAl8e#?HP$s{6bxzxtPe$96kLKWI(5h3dm$>L4^7r{p%<t@U|uj)=rcR3jkC^*o?JQ{%{tRPBn|*ROMb<Z|>fD?10z>D6ox0s&^>s&xtM|(%C3y+bYmCwN8Bp40@LsUo6*Gmqhe>Ok(3>nmliO<c3m=E`C@zElz>qk8a?wT?LXN5BlA@-UD)ObL(c9T>;jA60lIn-Sd#XUiUf@m&yy9a<)4mfc8})n@nnzfpap-+<FYlhj*Zf5+B~SD~^V)hqIkgvPgLj6TiR10)XWh=^|q3|DQ``?Y_EV%at&W5@_AQ2aM8a@sAm0sT&{%1n1brJpt%qLI;AX_o!I*>{HCKK(NE<<kjrFm8W=QQpj52$~w=<e}DJRI0d}QILMPv8oL^t&@(tDoL9yr=)TV5)rWYOVE!X*JJRnA0`ORW+)Q0Rx8p$NS7m54ckJCDS(SGatAEEeT%^*^HIwfH`)3|QgH;Wowi-4I7&sIrab3gS23DxIbTw$rpAvy?Co(&eMh*<w;1caT&2vu=wKBGPrc@GHTWyM7>iQWgdkG^>Fe*ecT*acBn9ROJ9=GP#1M)-D@7z6ugC*V!KOfn`x$_&4NK4{0HA{--9VufqZt~tV*T8ZphBcf+vfN~ieXNCpYZB6|#RmXcq^6fQ03DTO4fNB47XGc&l&J?)jhatnsfW&6I`X6*5MV-|a>N<R_?Wr2l}u7g#p2d>HxOy`AXK5HqH%~KmKtJ$jS4jRqlc`aMC=td{XvYp3VfJ^y>{60Xs5?R$usII<$_hoVjtwI4H@?9eh_NIfn8}CNoWnuDG&h<F0`-SZ_$TS))mvXLa;Lv(uI}M>`$fJT8)L@k)?r9Gwu&2neT?6xm7LDU&m$qTwE`0yhillE5GP<%3>Z5C8MKFk7P1VRaPjzI6YM9zpq=stLnrN@`5t|2-5=c2vXOQWD8tEA(Y<yH5Xio{*j(>B6A<`h9|`+)+zp&cF5WBeo_?2{g@XG2<4M`?FMie3PWTm#L}K$j3_p~zaveBi17x)1u(!XlYH?)d^J-NDZ=GH5mTqNU7Hl}H`zJSX(|aO|62`p*6PBD(1bOD4jzWg2`lfRt6y=mb8BH-!9S61>e4FTbE(=+z>apC+m4hnd(fVP$+yeXKN9(zbur0V`^Fm8XWSat8HNAtVlJyy123XP6f8z73uow)=UDSwm(3_FdEQy0)>HME*8XP^b&YaNI;-v5-3z=<b<o)={6X8b%!!elLm6~h;!r0>)TWzfo&rGA^tr>sV=tw&Aznl^2kc>`Yo(%#(1R7Z<B@Ep&jn}D@tJuS&PC#-?r{ooC+?bp%7|*p!NTcQXctJG+X5Zh{Q#<(rA7Q*EPR(m7h81PuH1d>BRTIWKKDZn&jPF0sG%&0;3bDn=<;9SB!a=2tyWwjvj>XB-cNadOnD=#aRbL{6o4HiQsF8ZG*<UPjQT1Lgr(K7Ng8c67K4Wd4cQoj!<g`BFJ-m?LoLh}=r8HnKt-b`J3v7ih>V)2yk5ZsH+s&r0)C9q#QPmc^I?;0)F+|cuYC(o3B!sMQXDu_&~^P>I}Zqq^Hn;hmA<U>W#SCV1l#TQT|-tnqIda0v~lGmHZUZ#MB1goQ}X4{>L(EGVBl3i2_d2vYLB;aw=^t$iayq==I7L`Leom6zxWw-pm=CQdCq;~tTnZ_NM<^YVYX$7WCL^+oxQ29s#sMtZMb1sl$RGQmpIH^P&Y|~MH&-q4U#jN`RY85Tn~Ckj;|vMu(rCRFj@LO30+N+`))NeVfo7(ojY=n1EiVR8eePdfK`6Jmd<~b^;WL=NM6v(euPE%y|seg?&1p|xuPQLT9oUIKVLN*_BwcOmPt}Q9kWtT$rkZf(iVBUS^M6?k?&9vqX27Z&9P>_xqa~h3I@=sUe@L$G%(VSfdLt-0pP|{VmFi_x3sGvZD2J|%_amZ>6G#@@5XrTI|Uf46kGl@_(S0xVEMcbEO31MeW2J!6IT@-A1$mDXGY{As38>;L#PlIb{!@aVt!X**hDg&5zavoStjH5WO>q4DIJLuFH+))fVNt5jvcRvStIPXI0X~d^MV^^`Ld|!pcr8<ovg=o4X&6)sTg4MUjCD_WId%z2D+X90Jojzm7<Oy&9nTN%X#f=<ib|-lZGSWTF@vEs*az`l%lZEAb|r@zfg)UXkLQje+J5yQ2L~A4OURU-LN920-LtLeMqhG9``()6L<p?v5R3S9tH4fM#j2!<EqA$Y#}D-6+&b(ykSL2Uw8-?v{hgX>jst<veSHK#sKpb3y->cZ<vZj34!oPb~-&j)~}CYXC&E&RTA+TPB<aq@EHmCMA<8(iq${|wkOoeG+cm4AK-V;e|Ka^m7;U)O4!E9(Mh>|DzZyB3Hw5MaASIER}EoS4w^?D-+o@Ppc177qn9J`6_Tp%N}xgRh_Pwr5bOuI;U0rghOfZ{kYK|y4q*P`g2ML*<&S-$d%La5)?9?q_N%!&;cBQ_AF8s(n!=*|d}U_mAa^QuTz`P{vYdWn=lS2Z`sBUjzMpX{T!Ng?RRaA;;1-EC+8O;G7{?$s#LYVPSy-MD)!u#uW|MEOMtoRQ9m-m~h-z#^NRt?|(t5`>!KLpJP+sdUcUFhm`CSOxw8HNt67`0`4D4=9S+NY5T$rjxy-v{~*$#o!{PAmkVB9nxn}+whHVyV^U2N=u0CU<CIa8eLXK>)%wCL`d9}F*U#4kDQ<xx>qFbwRt<BxY)j7Th@9kKHEPQ<C)MA8ryGP5J$@LS^8oq`~u(T$Z(u77+8w!AwU4aa^3<Lyqs)?)u5<_KXy9SWg)V@?~5LahY+k#V`<C=`jx^PWpd45!><K^C6@xrG<^>o--l+$tHaE==u0@og1kIL@7`;_jfnESM|neChI)P{RZwQ6d93oJ3=Pd@@x<a0~l3f5Uclaw2nLv(mNFl!GSF%C~Gw#r3;@WzR8iA>`uc<|7K}EmH!)^^W{)M-gS0D~Dc%@rJk+*;v3T3^mp+H8juT^4EjUQk&hELOD#aNJGK|D0}o3&VG7Ml>to4t13qfF#JPm<IWSf(?&Ifa_G*D2$ePbsi8Q0@jHWc!98HV18DfeQN;m9_prZmXFA^JzhvYKNEnj~o8%-w+a^+ZaoOPzewRBe9VgqKDWf@4I_S;Tp~sfn4fIH!8)SDdX5df&#PJr-(-m@nsYEsxDaB#@ijw5&wP`?J;7nG;Q}6(0`AP{_9DKhI`s=Uka;sT(!&;;<I6qHu$ozK~M^yas`bwMuEY0f~>H*&be?&QGys((AqVDgJWGH{*bSe)InogB$kNs{K%!`Lz68%)SSn&>oZ&MBoY^tcy5uNVP8S8i=>ZURnHPo41=bT*_6l6Zu6*L~35N*;w&E)_KI=6i0c7^`1LWhj-X2@DVI|-{AT^gjfT;y)AMo&<L`b)6u^OnZ$$-TP02yC}Ust#H?2WnlQKNxB@EQr06W`anqC?~!+6&{i^B@XI6^(JYT`XtC}sAXZ7z-sL}aBK6rsg*-~|4gMLaY~jXEqmKf`|8NldTe6d`gDg_Yjh4zYg^vT^|g!cZs7&}&^p~^*zjzdG)Qnve!lsy3>B6a@%hTZW28lx(%=(1cg>Q(*??29X<t{_r6<*kfLibUeV9jDI^%LNtt+w}ha?y6JISZI!qK-VkY&Ts*mis|2E8f^1~BMj*nS?4)tw~R7>Mvs^6r)h5(HL^;>5Lu3_tY78WosFc!&oav#bg&s#3}&q~(|*1p!Pjqc#dM8?E{iwQ*;B=MYF^<xLX|1SUmq>?X||Y3=6C;<W7^mW!S;Z|<naPnA~E%Uw>wYwt2l5nuH!^3Y~Z?w<MRAJ~QtYTac47C#QMPbB`Ha%WIkBM~s3r_g7{@H!g-qlR?hK!hTiKRXctoZ>wa#zMLwCbEFjEv5mCESYqCawLrH-SASd`I-XFCT-;;_$e@i;!}N-gqbA@K*>w&Qq)Cn)x1Q8KLAqN$)8Rk&EvazPlZ6(%Pk_8sKG@=Bxr~&4EZr)H8e4X;RI~^qbQS>zd(^XNhhRnN){F*&(1%)?og~zLN|~=Y1-kK@QZJfO1zl?ASS^mB&~R0858r1^3Sa@L|>0u@biUTE}twnK+0ewPVu&1ERMZ6&-;e|RK8w(9PSih+ryxm6xJ8-)XEoM>rJNFlLtY}F^U?~fW(88L$-QUzN{0E3{J<`aX3B{4A-we%@S?WX<omxvnCE&UadfqFW$ZN<Kttq$T`GHQ73ntQenQtHR^tBVY+N(VM#v<pfD`BSE0fdBC|;pmd=J9G;$eC7)P{+zrcVrOrZ(zbuHR9r@jLEe(k`@0v2GP>!v}12|HKz1;GEB#wd9hY0y6UWl|*4fS7DqyzwIUiE6Nf@WbFp9<9@kg6858gbq+r9M|xNw@it%Q)pFfMW2&BZrdV4U>U~`L1WvxgR^GrN6vTyW6leK;EHRK#3MSWYsnQ|c-4rl7Kzlba)_|=AdQ(6cR=hh)E$eVwuxmrek7w4iZ&Er(s6)FU19c;RO0a*rY5u8+IUQjxG|0?4ZJ>gRj<&NFaMPvX|bysSO%N-S|(@8-ZuS3!#wFDMc-GHE29g)5YGTs61Ka%lHo0;SxFToYuqsxOV1!p*@}e-sb-@g<bebVTT!5+l3JG7{v|CCN(=XINxp_QTDG`(&U1eC@fY^>0dk&?_b<yYIR7ZYYTB-@kCC#SfElt}$^bJ276mk^ai&OiWb%wTYLh?s>~*co20sC7|MQgx3LJuZgvCo%=n|q{5fN#?Ly(f!zJ~-(Pn`M+v7!eq?O_Eb&Vd?Dbj+gHkS+ofjTuljrq)(})~DwLR|Y;P8zY#T)(>HX5?sg#L6EorF{FjlG&sO!`74AbMc6_gHTYR4%4jy?&^TJLz_+8?Toy(T7sRROK!M3Ceur-O>Y%HUF0JDMvT<2+Gd;f8k`a7cxLCTb6#~A>?9e05fKbU+XaJGhEyIb?+KFF5FFpPZ({uv-)XWC<nY64N)|FP(-Zf~oJrTE+ebQ~+2A2MaZkBtwGnc~8|LyHL2r;v0I3kE%r$S1d{I>dX0*hFoOt-1iCwrE!vWSU46TrKav@7o2D>fdX)JAwwz7V-;NSU=_di#;qX#MEacRvKWi3X$!Lws%2?V>-Ndm!Fo0WBMyn1I+=p??CEObWVSPK}{f^8{5UrUZDTv$*S^z6K2dM~HUh$8F{E7c|FiV?CIfQb#SIIXvDazz=~)DTLvYVK`M91|twtfOrC1IypdC-TXTy38N@wTidS1XnvgplwHUwxg%;tw8A4<vjRF(QqEt%iP35oq|I14x#)S8{KNrur{1dzZdr1#%6CC<$Ii-#uX65$$4Rw&*PpHR|D&e2UK*t=eGF+if*EK!{Nw!A>zcqc{%5gjGL~ulCQ4=k61~t0><RpchDR`NBmghC{i-nJFYq*3^SU8sziZ%?IL)2v^nK9#gqr<pH(PZnWTG;J73nYa?D(CjIw!=7GfpBTa5o<wr)4p6T#yZ$Lnf7D3?2GV;(1+eU|^qWbVUHSHByK7SBh+LJb6Tz7^XQY_fb4Z-BHgcq3`P(F^Lo@Q{%3E(!Pbdpx6|(R5QuahoBE@K>Kw?!%O;-4MmQ84m=sO$MC(!s1ZWS_#vjXezk#%M)L^PLF8v9sEO1yCV9{2SIJ|qO*pV)f!gEOkPc)^Y{y5#%#w<8$li^P_4<mn9oRz0>yP(N)5_nJ>~vG9VKcN|(wR6R!u~_FxLuTZoKbq6^++w7Y*O_VG6s4xYK3-ur{v5!i^DFNkb)K|=v)b|gFbgy?!}nBRw5k6>B(GMJe?S_tn5NT`pSqGc`p5%4M=P3T~7k=vnrqv!sZ|dykB+SKv4oZNSgdO;JR9`Ec*SigKuaVDnS=f_8Ze<C0Xza{Rv{Hm?NW}Q#CpTh6<6~J{QN`yW)Z+E*5Whx@R^A1c%Ukq5Fy<FJ}KnskaH^3jCUlY}96BBfwy9HK>RcsE{$8qlJe`u#N3YAsI2?iE*mPs}qr)QKUeW0*M{uATV$E@Y;et`^<zvC$3cvAmcd*y?~g3=jXvwdB>GsFn1=AM4JVwD*<sscm^edi<UcpQW|QS7zG03)}HYQBLx0W^ftXZ&Q|3W^S=oRD*%cf>w)xdwqN76fysuDU_G;3DgaW1>7NR+1}qd0sGl<P>MaLW`=_Ca2zdusLKSDT6VBpzEB!#$^-!4}aVm(uJ?X`DbRud~a=nv*AvRM<*?s?Y;8N(;9^qE18Y;2!?fS$Ae3P|mc@a0_s8CY?<d)uq3DA9l3jX(PMz_O*(u$_fjR;PO8IVqF0V2o^9#aGY%l)gk|Hk{~HgNV6l58=5PgY<vLetE<QRhIfiy<!eXv4iow1&C##Za`=M64iqA`C@B)lM55c(Ml{NWs>!sbaZJb?=7S)3n74OG`!&YodrMc`57*rv3u-khFy1z!2=Sll;aiKTZa1p`?O2&={8+8_q>4$nVm839BQBd4g)KXQF-pCX$D62Y57QC|Ao4Ux@;W2_Vf}!4Jw*U#|~(pxOOWl!6zaKB(<{SUV3arYagz%AzuvfnTa7(7)(pAa5O+Z6!vz-Oh$Yb^AgrdJpxlK3B4IiO**MM#DZKbUCHuz4A=o*W)5m5xxjUUJc<C5L&B<0k37&Y%c)%;z`rfyF6AfPv-I~(aRO*BoYsLn4#{0wNRx^19gr#@%f*}ONl#&Gys<BY<a<Ez-D|erK(f;8A_v@L3ceuq$4F<+OK!oK0OqeJcK{LE#3-x{AUR&&*1|DF((qq?!I(EZR!JH(8WAU{!#>f3lt}mb&WC@q(zGE+O+4)os3$;8Kik)bh~@k(e)qiYo>8~+UAcj&i5dkxlq*NE<f0T)g9|RnM%2<K>#rbT%NEjU6<HR%&8Cp*!{g&fEN3$TH5)z5dq^Ltl${bWnOf!Y8b!^10J#EZF+g^2*5<H<R!J%&)-OK{8r`}wfgcNMs;EMX_Qw}ZRExUeh%_RJ%6JF0^jI{d+oK4E;|Pv?pxXuy}mxw9ex5>Mh{74^%^py;io8R$F7NGkd^rV8L>1nR9DCY4TPWkt7n!%%gXolSCl+C5p>c-<fv@?U2MXM=!Da6vAJwLnGNo=12d(tyj(QD--QEc{(8q`Yda1>s8)#fuX{y+IMsrJJcWtaTVhs%j=r(zEnT`qPH(&1q&)|ZQ=wlbQAd#|xXrqbTbIVzxqoi%wjE<}Ge>KIdY9YJdD^0D+e^sG0*nKLI*GF9b>P3IQLT%~tDEdCDY`IONLz$;5x2!^nWJ3~HB{4|CKc%Hm-&XM-cr0Q_Fesgl33sBZj*4OZpvt%Zc3<u11Ao~D4Z;udGR4_@0<gQcn?f96mk?TO+6vKlMT`sq<@744z$Ld!IqP#3KR;q$`?~PU4O-@i^%THLxlMjXLjf{*htGDZ{F6z4V`>*JC*%|>w=c#x$b|*z7@0*s>+N{mkbf2Q;mp-$rh#xfX`Bs9ZumSTHL?r$=*|TZlV71iOJi*+3uJJtBpG8kOTD!g$;VDG7W<#u0miv#QQfME*zumzssL7lEiYnK##}OHPMhdMYy<6ukUP)+`<a8E4H2*#4OQn^C7piB~YD24>u!v;K~c5*PYZSrvMe&F8}~ijeKg2r`!4Dpm6QhbwP@+PB>moh8wZ%`dUuq^|vQs>zWkKK*NQq#g@AO2H2<!TlXg+G^p@dI~(4$09I1jBgzR6Y$hW^$WbJ!LuPQ#3?m!hpQR_|c5Gl4pA5TMdmkgy4eYwOF6P@ZTUrrEBgRv_u63d1mY%VTv$c6)37_<8Hu_PLNwKhMY3PLJ8{SPZrnjBM-y!s|GuiEKG*baBu~kjOl4-EY$R5V!5)h&9DT!ZSMCN<VfqJj0Zed~YI)Eo)8XM0o4E5l46G}k-V`*-%UduIDagDC5ap4?b2oRz}ollctE<n?MBUQ;x1Ib$H0!u|@n6+EQX0mcU40;Jut@<O8lei=62ACKh$wUfr?_eVfpVNmbCLeZWI;Rf6)~MN*q>ykK-)+)QG#~n$TFX`Q%eWT?)Ck!YREQW8@qR8i1Pda2#Dd-p*PtVgCVT8_`Pk&DB>OTV0h1c`F5k7(WGBmu`w(2A)62-VTVxs0lFOih0Ei90DPh}i6&5HjJ4on-nbEM0hWs55dMiFA+Z7ouZC3A~LLqmqHp+1=+5-kNs{i_v&&oJTUHCJ%_4o35?F6_amIGn0uzs*-4wxZ}KNNB#$Y8+(bsNb;M}Zm<gN-YzMO9J9Q>1wO1|hVgl)1HnCLCdpmZVx3#tL7Txvn$_NP$-^Q2(eO5;$mCByr~zhNHusc4dVf9m~l)i*^9Tb*l~9AitL@R%b5fH%L9*`ha6#bTO0Ou{t;pQp?fm>XSBbMF@{$JK?n%n3M+(=F<_<x;X^EKj~jS$BtT>=YNW3-q7?d$4f7ARdRz&0`O-%>5B<3VLBiP2B=`dZS1^L(*qXTIGqvE?NX*NU4$)E(U|8l#^KB*%8;%mTB*iQ8Aw{vpDRi6Vo4_KMt&~jRZS&b@7TRUL%cXEm=rU^TZw=KR@fRHUI$YQukzmm`k|B?Lya`X@MjELJ_Q^FD+4Uea$#tao#DGh!5Ap={al)>1099RXfQ-Y`d*g5F+{#h8zRyeR52RBBAU-SQ<uu*G?xyS@r)g1C0+dnwsHU2%#P!e5;>&7<Bot}H5?{z*~7OM4;U#dUSh3$rE#)cgwicuVL>=Ww57>M(BWA_39_69_st$zgcfOFm;}B1dyA;9r@X-;h8Pi?f)#_Y8^mRm<&7lM8F<*+#aBh1xC5G5Cm_k+VgWF)ph-_?<r{7!lxzv$DR=AlrNm9<{Ko($DjXacnZ#3-mZZiH+ws8nV@<#BiI&-Vo@6Tc{xy}#7~^`~V4kJyyw2KP^?^}$y@4P}zCIpDXUzaTfaqqj1jeC#8I`wj)sk*XJ-21$5c{I2bg<8pyjIow#^$=^1`l|}&4l>ohhTI}$efxHG-%Kzsc)|nGXGX~Bbl$(;Vyx+wF^nfQ6>o5PMs<d*@8Jl!$YcoPD9}=JpU`!1{+Ycoro$`G%s`pRgk9<<dV6^Ci6R9VDV*A4jQr#c!k$P{B9L<G}$)SfPK{#?lEj(-Ty;<5=>Hu+y4R*kNJK8Sof8(m6u;$=_nV!ksldf^9MR=iP~e4!hUhfQmd>_Da{W#UaQ4QxRJ$>5^0`0h{?KFG2CJ|RJ8O|S=k*sh1w!RI(vqdQ!_U%d&4_syy$X7B+HziRIexP>qa?8KBNGi@Q^5VyCF~SRHGU@<(+XVGU(VJsq0kZfAkJCTIUe}Fpwkr<4~<8Q7cB0(~5rAXX(62%FPIEgmUTO@l|^Ut?`a)nsLZWE8Nvq)WV*ClzCT+6SPQ3HYPhvC2Y<z^_ZLFV3!fSDTEYqaU+8_?l-pQ{K%-yCphtg2~sQ~6NT2i)RGotHKbjigWBOC#1rVb5L+$SoO~445%~TI4w_Mwxg#On63F@GnqZCspWPQ^_28(MIQqSL><@}ef|>Mk*dP&h9&@9!40To4c1c}hPJ7qJ!-`R0PKhDZl*3b`C_2<^!hwc?)mLTz!wRpWFa3aD$vXsTM+Z9fJz4Y5*VE*h@l+XT*R{$WLT0GK|5DAPcOdzRjb|EM-Ky*40PVEhiq{BGtiY<C=MY@MA!Q1?LRl37Y1739&<TRwmT#<^iI*>@wG?t?*)WGi6LYMNL<G~ejC!#){s_IBpK@MfYJgo^9eOJ3irt#PoG|vA7(vD(<}|&-GDExLah)ZKrInjW3&|*lc@-swI8@M^A8a95F&az6Bqnkd&iLxXqtq0fy8mf;H_3Ksevy(tId<)kRfkJ1lxdli=4QOw9pTjb&j7(M$Pk?vF>f82)}gUo+oBlVN1ksoW?`U<vCF{OSX7TPh7Eg%l0r-<kP$hbKzT4f?9ylWVaEG&B3_%7PdP{(yl{i*H*dm>oto2C8NYaH3cGhi#5Hhjox*LhqjEu4jCQ6U>0NdKYkhHFLjd8lfA(_q6fqgA-U2+jXx(nARLvI=&|)vc+m&zV_m%Zx*oDmIR>zhui<ZvuU3tr>CC-3r$ZQ#|ieCEwHJK>uLS@yEEl`6$11r!ABcP_+BjRBXlR|G2sNVExl#}64^DG7Wo&f&Q=or+!_<bPR4dYtq1G@!NZ?CqWjg(QVV$y<_4<0*{K5p>IiV3y0xKc@|cJUe#tV0X~D;D&sd^q0{Adl@}HDMWB%;wLX)XS-Xo|D{+=kTlt`W2ZXJq&z28L#us9PKuoxvok@(azig7v&Bxz#Lk8VgrEa<fafqCnSrin^5C%HtP5^PQxXKtHG+~j;5d+sdjAJ2L$+fE)PmA%Pq)f=<EboAEQ}Ua(t{D?=Fale#YdEaX3B`5Ezafk@@XlT|g$|nWBb+&L0y9m5Sn}?%%+yb)yr9nlm2OG<^dBo>4HAG;++o-IAV5+z3hP;v!a_+8y0ATNTwCppq5!ae4)Yhj_HYK#Q{W*=qOewa^%hS@86!zH|cl*QH#eAx4e-LLFeca%Ks!R!Xn6jrhFyGiqRlfBCBC{pO)!a6#PbSz^+qM~74AFV6?A^|<cSbUc5-o>aykNh%0Luia(T^CS$#t0B(6?2}$iBV_cg-`iq9iX=$z;+eWgFt>r?y@$#k1&{c_@P^_kVcGMF%zukpBmlIY2tjY!3U1Js;3vfnX!5KwfEqlcdT)XZgt@ahcJKeiz=uKI)GUniRRcI2WVlNFXE?ay4Lrn&t$db{&|lh&<n`a+Qd*cIb377$iUR2F6If`t>*~%g!TV8tRu=%+y5oY8$&5VtB_3iNLNI|{4A~B9P2SaUeo^qlrj_Lp?gI6n>D(!$AiIpwilq-e4rZX2)rf$RbZQ|TEyaWD{C0Hq8UfVBpa9guVI%4pGmqet5DVmB5!du&sh||sk|Jq#xwiIvmNZM7^{_wX!y<+KW`)92f-M(P&c0ti2m)VBJlECu#o{ra#isZmay4OlQwV@TlGZFP3db3M0B}8c>Soc7fp5CgcQr+#fH{HCed*f}X1<t1CVvcAIwq*b>L5dGH~*U<Fe=L~HBY+OMvyqKv|OFuHZR*u&1>jd%GnK8PdcJ~$4Ar8&t0@p;k-o)4B<r1RgI4WEJ?5f^)_eEOR6Bv?FkQ&SQ{^$ITAKeHw5g4W){|%nYD%Ug^KUiKQmadb)^{m2@};Y3DA<D6?83%2~?JrZQf>q1gX9yvYO(EIG?i6HVY0OA!%&|EG|eE8ZKU`g8Lv(RX5al$+ONStx!ZxhcM0MHYVNxYse-3HNuA57@#LLB)nAuT1si6bBe|y>|@JdDH#vY9+qb}p|N(iXPb)xuEs>*YJu6VV<W#)TRI;jgZpR{o=7lDXfz5kSgsCI<HdTFGvDxeF|!3q|B!qM4<9s!)>Yz!(CxPlav%fB@r@mI=mJ~-MY#iB_MK2hELNXyYZdZZ%YS2LF0Ejj*F|H`JK@F8sp5ki5K|}O<qStn`7O{7+MKM`{^-SnW1`M`2BW81NC-|dxWREeH8^+C;qFgz+GqAQio0dju_<zpNOA~83r*-tsMrbx5GIq@Im6g;mCG?%?^A<v?B})tS>U7K1}^dHM+>>G_7y-ORPt2ysg6KMm;)oChpPJ7bNl%Rg#1zK(tl&`N)=xsn+Tm`76A#;3k+ZHS1!zW+pUXJZ(yN{n#shn%OV)>F*Vb2nOhS|10Z)zpP`u%PGr+%II9h!p<XnrYPf}Qmp9azPJ158-mkfOjNaz~9JId`=@Od;X7%hCi!bkmKTV7H%U(t#-!K&*Ud#y0ydl16MX%7(<LrNwnJ6+i0-}<zc#kA@3Zi&~a~Oqonrxxid?BiY!Fub;;VP|Njr|@Ektd(lV-Du~-cU}D;Ia|!D8Xg7EzX&AL`AbEIank+8!&>i&w1V^vYeIu@}Lme<}aTBxHDwsZDZm1m7{t~s2J>8m4JEf8HXyg{he6JJ`j2z?(hQfu%Qx=28Fxm9$a0m2_+$(u@pClglHrfLD+O5<L`_fyDh6|5e<&4&vFeheMD8&B0oKa!(jdW7JdBh@&MuCy6dZ0rA#=hRD-qsVM2Z~|AvURip&tbQ2Y;?e-~r#mlsz*6B3oiVF1s#V*{j-J|ohG&A8xX(EqMQ*cj}ZzXvRjua9TLlLUD>BS<g-N$n+95<Yi5+P){co*-HYH{1=(bl}|6hojtg-~wY|bL}ZLY7-yk5Gq}EXODh7&fpujRnrK4`08#)SG0x$+*@^OJYI@evv{;<P{IkgB7MZXLSJS9OhETm2h#&+Tsu7&u*FwRIy#9DGgG^fStIE@!wDHpUQQd8Y0sweF?C0{#mkfiry_Zf^%^1L10gb3sM|U$FcJQ0cM1qm%USkRJzrIV-T?kP6bJJVN<$lN<t-%}S>99R(vdS!k%XfIo;m<KNFzf#0B1$tXe6jKy6%L>PYFFf5Q$|QceN6W@PUv1vl*_MqoE57VaXh@-JEg6O;|t=6xZR2_~gS^)aHW$R*QQxhj5KDDhrrpke0ptK&1FA=P7C9wuH{>0I5WzjBZyc2f2L?WC5#=&BT}eW@K^@LsKmgBEjO#ta=V%$6O@EZe-1%>-hFf11HsH>kV-^bZXZsviNTwyVt`p#Z3XQEP|$Px^(dN1iQ<}=<hywU{q=*E+DTeKZVB}Mf=SxQJF$BS@^bw(p^+)mxpah2D#y7PG_S$0YroVmK|IxK#y}j=gAdulswjIAF&H-gO*3Z>|D&Beo&xIq)akRktpP&3W;MF@ihTX08Ic<0I#>5rqaAo?DyzV{nNFUd;yDW&IrYCnI{2_Ds_6;5$>DNwaDF<#GJ<gT=rDeZUzpw>69_-xySAjBh!<4Qlrr`&gcQFp>PlnA4&oJ++#q21mhqPTqX#Ugh}Kn1i1-6pI_)xOD^BJ-{XfD#o2s^BwWV`RlY-JkJ0tL>>B1`xg>e1k8I1{sjaG&Q~UEj{P>Xb9*C7|9L{W+mg&l3p^Ci?sG<-;>=C-~GFH(!emA99b*eP5RGP(4|B~M~m-k8$cjmQM=Nr7B@JM@{Wk}vhq7wRa76WKLHPFB?@y+f**Izjm1M~SsOKG|u%zFTO056-4aHX%dxAPz<BU%cDJDbb&hfgHINlvng9q&~8yQ_p8*+)o+2gtUWS(dd{M?Vo5rm7be7*k=AMEdk4dSw^priRmn#<+vLI!fCCvw%T@=`1V?H82RF5Ml-jghVD75gAF6q|yOT_W*zC;j8r?BHw8;P~ZE$P0c|}UH2bsJ%>C@7SU4%&pw*PS{~GyXlSSyY2{jJE{DB3eo^UOrg(nISrLO<@F{tw<*8ptHAxljmr@4X<X8yT@0fdw?adw`CD^xPd>jYF<$IBQOpu`920*W!%<h|jFX=g|571Tq5x<9ovwCpz*F<HifTC;Ja+%<%`Hn`#Im*CiyS~TR2-=Tr0GArgmY{blbL_jXEd^&FO2cpF{bCw{Y9S|=Pbb78Npn0INu1jG*)H6cio}^Hq;>{DM;_ZS{iZlrRIY`)J_Er%x4!rIO;O3%t|rlXLOIJD0UiNCy-+X=H0@Qbm9O$g3)xKPTn=Of$esmKV~vy}I3Kf+**~LWoPijr{Pl6cx#T6q!ALdVmf6Qd?%IQqH{6=}O&-#Jzi&)}B~bw`&A>AXE$0><G0tC!Izcy)psF9AN|Tb+nqUE^iXJ;TmYKpqrFgt%hmIk|85kiq^0&mD5fQt81j8piKjup&P1tmTZF=Q3!;TtjS{P;EwOTo_M5N6>hN^|ROj5-m0Oc|@upq6r=lfUsYB8<Ro~lu`kKSDA9kYE@mzxD%dq*76uNBrKF+L}9Yat2i6D?k}velpsG+`Eb8v6&8)iaC@gYK=tfuyRM)pa+zo8G0;Q6F{AI=J(14oRcOcs+8M2^#jhf)3;L(Njl<7$QxK>(Crkkblh8t=g)_(Aq|{mtjB>A{^9XfQ$}s!6lU=A1>%M46PdTkv1#tGKBMF);VCwb6kClH!P`o#$msdezTOw6fqu`nVQL6+gG%7;NtsZsls63+GHAhXnrZJ$e??`$+sTx3dNPze@X;o!*hXZo)^7|PZgnz`c&iU5PON@@AQ>;x_Qgevz6P*)@=<L&9xADF6U{E@1?8d6}^)sz{Ktpa8o#?TVd6HXv#j0zWuMzVKz1=8$l*+ISuBCi99Z|JLOBf|0okb^69FN<bh6+p>h3=PRE7mg$sml;BvOL+X&Pv6Zs&2-`EQ_+bwDIIeIRL9Z5x>*t2d=pA3*y7u_L>*Ek4u8`tRBo7PAl%1w_#S}L*pzrwyw8?12D5qJdVPWpn~6?^n`m(1KQBBT*NaDULLUxZsHq#H>C{{aYKjBnId@3o<3nbp&BbGfWZu75LQ-m4sx*O17?<|&-B!WSS!m~`+751Y(!o+?dFkRHG&|1<X3B18G&tlMn#invE^zK$Uk#1Je6Dz#384#9jqa8TKa8~!ugE6wc}FO$tjc5EsQCb)rC!zU*abN9Rm4Nemhpjc$vJPsh458Br^P5FBcW`dNz#IH1QN_Dc#!F@?Nc!swKoV~}y75F!%6B>x(UYsbfty`AMYtnKEJEhMTCnGF(`x7gFLE_-P4cCY{%eW6cyP@##v!GGu%%sS}lAP6}{2#okk4yu7^g>O{Zi3Z^+8mH5M6!v7ORiw1KlNdQ46-GY4ciGDUdO-Ya}AH!<}>S`LaU#qiZkdv1LCG=C1#Xi&r0VYPE@s)J#<n>b&t+3%H=jk*AvCR3lpCE55i!jXH&}|tr4vuWDG{gk>Hjkx!5FoAA<%<c=}x<0670-It>rH#&KG~od(h!=0(i9onui`fZLk|a`+8w+g1kXDIGGujI?fI`oPaV-BSgD?Dy^8mvZG|-ML<Y<2uyGpeuzF!4SRjs#5HG(1VMm_ACO)p}D-41^o+D2D6fLUzYCp4K#uRTGKbTfZ0*z<p+GXsTW|frKNB2gTo=`jR4^rcv)JuGE?C%IA93A%;2BTLv$ycx|%M;O4zb!RWN-CE&m-h!V1#Hm(K&z1{$R7^$^bX9bc#qkIss6!)urJ_3-^MRIm{1vZ5-WU*ZvOZsT2?(MA|kKIrz;V2WFLpwKS?K#?VSKtBr(xp1VVVL`?hr4x{9y3NLKCz-%F97I`i$}yyvhC%S?$!dV$CAC**;I#K18THzf$YsuQRE7dXlu`&T#-p@UHSjhOi16OD1vv_6972*+W)gO{KnhsnHiWgq<Jn;UlzSygs7F1f$~YTVhnBoMqPTzXmr&pVhLv5F*UiPw#6`2NGQa7OG*zmSr6U6kBJ5$V=5jh#_T`ao7azBqvt2v}m42`3I$+q<dfK>E7WTU5ZXRK-W3+M1;}$03qRjs!blz$&DKxcI<8BV44Cr^%?tCx*&=j$Fn$|W6Hq4*yI!%`dqaKh)9J3WkMtA0HTe!np3(X(IwzlzM+Qexi6Iy4(BXMDl*UlBX8nf~CJ6C?KK81d$dDhZ+Q|xDmya@AmHCGuIHgp)m*^43C8{j)9|Ll|Wz^k?v^+1lPKk6>b@{$N}j}ZE>L)HwA<5L#_LmwCT)U#||J&21T?4WZ;m;>MzPQIjY!hJOS%Ed@x5=$Bn>v3L^jpZrrsc@FT4576M!TjTRbPrI_R!s5LT=s}(v@5@So0vLSqp;p5iR_2UT+GDSN@Z}t)uI|igX|0cwsNH1*JXFCikA7Q)NUX(6INM$fjU6|kIZNGI|aS%E=C*N79_siSL)|wN){5qHPiXdhTp($d{Ad&5;!$Z#zs+8ZA8^c@O0g_e?&GS6(qL^nzW5yiC8;Tww9nnv5tWmPvjLY#RU}_9Fh38Gga5n6+9UHE-B(QJ=DBnnfM><zW8dbFu9A{`2LHw!ECl~8=7N)u4@iO{~94z6SPJ|(NIacK&_E^Pyj328T+%Lo?IrXv0(;puaT%9pMfmF0m(|o3gC{Z!ABh!_0pbJ9stGn4nA{dX2q$W8E3D94W|N?z=w^5Pdtt%gw`4{MZ9ywr<~`_>fnjDKA4UL2LpLlq<#nP>QV%55z`vSUWrj}ASn|fPKZWQ%*~Svdd12nB3_EOl|}|Bv<T#0kK^zfwMBGf^2>a0x$_AQxS}whjY1=7!(x&#iI0ADBxl`Lpt?7JBMJo=V5{6bb-!9Tq-S5pl4>Lnu^I1W_P;|nSTrEsl7!iC`jQP|feD+O9WVg8vIyvuxiv^QFaaApR(OYWVZ4^Zi8IXK9TOhM-F<N@=YL=`wYjZfsoZ4bApEis4L@t--d)o4m1B?852yxWhc;o99pswV+@dEu61ibjO6M&p2ii}qbHPJ)P<QHJie{@FmsVj`Q$?!vJdVh;-b}7|*KCFv3B=DFiKqE}MTfkNx=Qm#KS;q8AyLjUy+XoxZmr|!a!(l2oRKoX6*q`NB0MfQn2?!d>Oq~}xL8+T46-EfQI~e7Yt>Z62Dapi`O^OW%bx<8M`T17m2YoeUNXP25~u97u%wKjWc`Eg7o#s$=qs5Y&wu&jsc)!=;O2`&r<AZ@2R8+UG626#N}GNbcI}t6{+O&98Vq8N4C9SHM;8p=-B{c?z6b1~34xj;re1ry0^<Y08pcOFNO3rL{`w*Z_c$(4xGX!fl^2^Ttw<4Nf@62V!;?LX<|pqYd0yu3vh4-ZJbx{D{zZo1T(GVk7R;$?*BH?C#UllTFeouQ*Y?Xlyt#Fi#Rcif3d~LsgSAFgLSmR+zwM|dhnZk#;rThdOC1BEqEH~vV{PyQL1eWB`ZlUl^VGKc?QNb;n}m_Sha|CBwx%Nlz?Fi7Zr$?W3P;|11KcH0?ezxu<=08s*FqJr&!ei%0`)YH{idEOnMys~e1`My)=u4j&~SUUP76)j@}R_IuWl1hw-?lc=MiK+{Xvr>okyLP5G_ugt1Iq0Ni4t~E`AI_xea20w!fci^DfF@Q!N%P+t9ZH&+Ex>ZQqTxE_}lWHv&wy=8n8gs-}eP1adDZGkY@Rc$NW<=n>=C`vsDHckq5L69b8Yn(c#(h5C-q#;+u`kMO&x2|+b4(xDI`9#V0R4TdBA5{0dT8Iv`@l+dzNhoZiEoz&U_9nc`ZUYTrNYLX-QZ8X@(dHa336bzHjPhpP7RX{Lwp!66CfDOC0GlI{!uj?`VbPouz1||I5cXE-IYgtCYRMM9qF&;x2Xh!Mdce*YLUl}^A1rgh~lZA+)ndZ?8g1LUJU=z58@f1MKnk8k%90J0DHKM~W0dh@fIkCNIPD&{ng)&!@?=@+fbRYo%j3|ocbb0~jt@*p*)R8Cs#*Zxi@H?1-Hs5iCI$D3mMGq`BGo_yIO9f9#KNxaQh6Q5p03;qzK<bS4U=jCnHHonPI&5=Aj&s{vYk;Qe`#8c$#1p=DJ97<&q^V&DNy{|XpZ{orWU*ueW_H3i=TMmr9;TC_N~5;-iMAAy#lAo28yb)a7S!h4DrZX&ye;;}$+gKM?PikuDzp)ZBFk!rb%;_Pz?Epx#h1j^ST^>nk}{5olprUIzT{X9xnH>ht6=&+#zlr?!R0{F^ygb$58wXh0zHH6|7aXs5Ir(eBd|Eg#hFJcIxhDrb)wZtNwg0C3Ju#K8#C{2$)BW<O%{=m*0$XV<}3kD-32LT<*lA0b#1zd`x!x<Gso^)C7Qw%+w4%ZvGAKk(#I|Ssm_-AQmraM2iX=6Z}F0S2up4Omb8WiP(g$|aE+9gzHC;nVPmCI<vA^Jb!-hi>cnRmv#-5CCDUHv98w_UIh>GBp*4#Lga}EM*-G}ZZ{ql4IK*-lXh!H$1kN)q|I=A(NP*0c#vBo{r)kM#^tdWKE?}&UA6+QY5o7DmLHu9OiMzSj)~@Aa?Ks71!+tmX2jqQ@#6fB{xyY7U<YCdxD}6L0P@a4v*S2ULVJjbs%8q_bO$8(>t=GSh>;7#GQ7aBJ>~;CXp&Z{I$$`a0W;;@T7p@Z79019!1w+k?Q4?{p69`a(<Gzv&j!`j#Ca^iqH$+xMKi_(_9(co2y6uf1EXOz)OGYB#0iCGW&%iCJD+ji&fh!WkvX#2Q7i(_^8$nYVN*P41N5(HGvr}-k9t&PLXSi6)tE59tPYaJ^W~K7~G8#D0Tp^&v!iK8bK7xYsp!?x_CT{2Ad~b@o<mobF898fgomaH|bfBpbJw0LFxZ>Y%bq9TH;Uabc+~EWIxZom7@Q^qi%)n(}3)jaYR92q7Cy^o;#!c}sW;wjQ_;`Ir$d;CE#ONgK*X;U;Q{l(?{!aXl`5?n>%PnP+DHGW{H!-Nh4h@S_G@&6y0wn?t0-%+$yJ>H~PALRc1tYbe7$#pXD)jcTHn$h_cZ=P7-g@P>o`M%h$O!<Cwema;0`hbm$m5)+a;nW(xM;~TPBtU^2BP;12Nx^{GsL_IyaTyl=^~wlJA;uNL~s$~LdJ=)6Fd%etL4aF;i6?z?E4lITzr(#R7xS^Fv9M>n4tj+`_Gpb7bZk0V0ehhfP)7YpW&1FWf`#0Fu`UlJXnzJOs%}&KvdD9fe8yLV3yM&#)BD-!V3<J*RJ)WGSyC}bMz8kmLnqs=J=+36fm^-U@|)jmW~tSWt-YShUCPMAf|?w=V88hF$<#trb~Idpp{or!FF4)78w-S@FIItbn}Lhy<{m+aAw#IynQPa9JH|5io?2OG&~GE*lp4BmP5H&+m|iOl-i@;CN_d+DPuW+F(Z5H@>n{Iw=q;y<(gBD6;wt>(&vzy2mN@M7N^W~>63$QA38`rH1<XZ$BgeE{zGzTDX4HI-H3;4FFE*QcKF=bP=G=nF=}&CkB!*CivqK$hx>$q^Z5SYA92$<CjGE|_=>r)+qQk68pkL@GMTVY2=B@pkv%3q2ge5ZgF598%pOd-Ay-~th)kF`N#HVysiESQC%0dVE~?$UYIpHYXhHi9fl8KYTf@>XW=XOrD6Do+G`g`9OCz<5Wt(7``GCCbj`p*v=}rq|q(>rka5vT`13S}1*Pz`S$Q->#BPtT1)=%3qk&dQbnWUM-M6S;;5o`mkmD*_2Wgpnte%3Rr``E6Np9Pr>sAeQ4_2$IVyw^-<t$NbE)u&b{f0xrht}?-mt(>(o6H%hlYG)t4K%!qDZGxe#s_ojjGNu=jfgSE}S(mCEPy^JjYII6=dW9vB1(H=Fm1iG`gn|%t0`?`UixO>BuMTEeNJOfl?cS?fH9$JZai0#98&O^P;g;J*L2=gy1%-m*l&Y?#ilj4nRkfqh$ds+fP)_O-g;Hv$LTH`r)|w)_RP>!ICjJLITgZJxy4JeddAgSxnYxh<MuAW$&)i;Dx`-0YPbGC{mdoEfrI+Z6J?pbH!w6*3txcqkYTZSttnumz6R@h#<(c5YV^L)wYFDz55N<;jYKWM)swd@Tv^p*FN-Cz5QaussI08(7P&_&YP~qrKcEq#EQ)8S}<Tn~m?EnCXr(5x;aB$0y-KL)Ri=<Qn7TGRDO?#F13U3pU03=LAjZJs|%xS8ZMt_p0>(=y<Dq3$mEx55TP$ncdcv0Pm%writMtnq$-3(@J(&%qO=B+}bEZJq|v!XU+YLsd(Seuk1wfHX_RlIz+%%<(F$%(!Dw__N{=s*f*f0NfACQj~-Fflt_He31}H<*Ef{4HgH7#UO3xML|rM$gEhK4V^+n5Z;T;rA3Wbif)*2PSajjGAYFy#?IANy+p(RMLW`@Z!{2K$sEdjKO&qN|b2X5Xgdku00F~1$Xb9WxDde<ut0nwUHUOZW3Tn%{OO(VjG0(^Hm0PKrLea?OG|LB9ekxO$-#OOcTRPu_}|6LYy$*-{iuzYIetp`!zWKmqvFHNs>*4k}{(DB%uzQ<%aI0@l~&V8uNFSpAPKhrLr+K)R5J#uWEC0zg%;vEUYrBt@jpXoYb*x|3itELPAfc|9@=%;BkZ}?mF2(ioKBc`5tnzLLe#+P~|=bR5e7RGkI33t6NpIsw>N-?0OU+r-;t<fgnii`#h^cD6)1@Z%roCrlM)xv~8*=+B3#?Q`I=>NI&8Db0N2DOeq6%TNtDDtVRC~Ton=!?dha`w`=ZSJ}bImrvo%on{Gmxo<nasGJ?^|ORkfLIApgj8fA7JP`_ilte5{~smyLVH=C>~2WVJAD^A`5_Pt$`lkU`7O00h!KJ{L?eZZ9e)SJqcrZ-JeI0ZhdncgXfo_#u{&|9PLa%7QY%ax8%LdmgD58E}X<TUcx)3$Y)2c8y|x;||n`#WV~EASl0jaZh6#wRCm1mOs-2rx1LK6lN)oy{t&@srRFY@S`WCNNX2Pz8lF-lL#8*z)AokPjlDf<E(lA_OFXk&$dcp}L|0VN2C?W;Ikp_04RfJJC3S%$)&+LM+EsE3+h1MWG;RL3CKA?(T?Bia#664q+wbiAdCSyJAPvXx<gBNz`F9s`ljBh0BdGvsFz*^%{Xj@nOYa*N#Qv8C>;C01+fac-#cA`1wUF2@xwCXSahyo;@iSduvU^^Wl8=$Z4c%XM2xMX-sVu(yfG?RP(>4QqZvy(}nMiRTf9dE_s6?7oqV(-RUz#hZ@4CCPasB__Af+%=r*vweudLgS<Q;NJeBJuckwi=5XufiIF^UDQREwT$!4Wu&TD=ED=?G?2tBf|5D~!Mgj|9_&ckxGp5|R8&vM=O|cU1XN-?F&-WzizAmZcNu`E*{6{&BM<S6nPR)T#04vPOH`%hE6nNAl`>zXk^zV%GoU>Y&b52dWdkOMi|1rLFyABBbua}z1KPBbp7yBmH9iXpmHwrO2isRmUd$-4w6)TZ5m13FCvY*EP5bA&a^eV$7|Ht>i12=et@ttR=0AxzZ4t@SJ^-S$nYw6BWcEyD_npRK;y#&I^9UGKwUS1|CMm6d$YgK7r$90b&IJX2O<@awYMXL5g^65?@Q4;*!YUOXQ`ESgU%Ub&XE@Myb<NHPZ>Q3=9)#S4!W>7J|q%h-wnetPbX|XMw^aM!-D+~JcPq*cC@@w-uv{diC^0j_<32Dz?_a({o?fm(>HQ9z$h0ww>5b&>_8vth9K)QXsms#r=#~B>}tX{rZN!!G+m$IKapJ}G71mosAF%^}D?->}a0;qI4S8o6UgD?OP5)MZsGKowi62>?T>HQR;$WjUuM9acfWRij^2og$+0y8iGFaThH007q{fS<X;yHN0knC)0qCYI*V(BZwlk#B!tcDgz&5GFsFR+S}$Udl$ysR!4$Hy)ZIbaoPM<Zll#!`Qe-(jvn8h*(sY08QV!LNC4;aBG(F<JY*}USi)q=+%mGOZS8-u_>Y&bI~#vW_V4Y=o5iJ5h%7d%m<MvZa&iM;UuDYlDVq@7)|3U<hs-)D3o|fTOPBBr2VROm60T{9lSrjd@OyC*0HY!3>HsoC}RBVW$=bpwfK_zI=9?ci#n~lOYur*Bt_}j_kSA-98Jy>)2RcdGdiL$Jz@$i;A;Cju3v|sHdY}#_2|L0QM@&5RiY<0jh6O<lnz`6i9sZmc4QoT(En7qM+RTP2rfg_6|UTPlt*>;LSS^G5r1U>Ma#HVDRkc<{$nnIo36uimVW$Op?l|p8Yx~6{W7ZjeoTgVg%W+U8Lj`Y&qJ~wv94Vq=cuDmMs~an3v|1{$vnCQFN<DrF~PAuaX*PG{M~+H9zy60B|$>QjQAtsJ6?Ag0^lRBB=Au^yft=^1Dw0@rG=<lcyCv$FQ6!gxEh66q)qH4K$k!B6Ind*1otXs;;0J`lIF&4p6#fG2b{D!Osdg1ThJ1v<q$%GFL9JMAVwh=st8Ob?^p+Hi7hHD3@pN?KP=v5@<373`98q-z^RIx>f2&gIlENsJfz*{wuZr3xZ@{T6BVs16ZY;6Q4_$ZzE)lc2LmeSm7>8LhOf~S0n!n?twerb`JjZC(En+*GxBC<OzbN;j+^U5Sa<ri7_4dhwBKuRC4kjXuLZR=*@UCHJ+;3vbQ!5fN1VxfqRu&jZ9*|_tDe*ipet*#1w>uy@@Ao{ps;Ylycp?uUXVrf;~%U)Vo$_gKsY*))kYk)R~h@fBLMR5`4#ZYJM=1BpTQClK1c>y4aGIy716e9=J88vDFD~(Mhud9|6NVA|5yHvO({~=LT9pF%~Sa-pkO#Fm0<OqRT;hbPOA8fsns`sMK&X?+#c^${<Wbo^x~qmTTx2I5>hHZ$?;aP-GFB0RdbP3x5IDO+S1i1szL(rs{Jf3wWe0R{&MEdlnnaR-&d6r>H^fasR|MSrz6XjcsRWf2V<r<&tir|)B=X}oQTPbi>D!zxz^=#yqtXq4O}lA4<%U!pRtUf(CCQ7*J6m^n@Jgcro?i+;6Ir*!qL)xK69i13G8yd99)aW;F*LSc!(MtdSU~cQ^<W+^4Xe6eX$T8SiQu)arM8v-`DSJ!6cp<O-F6aS}$DL$NT;yu*n`GO`CkjqKf2*%+DH`Ff;JcSl!bWk{>PKo1+d1oJ9YN>2*U>QR`XF66l(+NqXUt{k+9Dl4B}GxaVhQhK(N=X@G?4WBO*6)<73-Xo8MT6ZCt~78g^vetyMp-3||Sie&%LevH-b#G(z0iN`r*Bgnio@@Khw!Fmh*R%il&x)@U^g`xu1kWg8}=fX8}>6P7yBUQ01V)@8+_^zdN7icb5Jh1A4n#Gfk|G1KVhe_FnF4lV7Y69NA?-}oH{k)EzCOVTHw4g(#t_?Je+R4(qv0SQSqGGV%YowG)M|+@q57Bq+U4(Ue4wb7S?_7xU(sfpPP%=1>Vcm8W=4-7_@^Xxx&o?!1O|l3V#&ghpV>VTlt?G(b9FK66Q_s%uw;Qau>mV`U(_69VC;u>rt^9lfCB2vdEE00SqAVprovs`_d<sEo4AjGqwQ&=bJ0J?^z$N5b|6Om_OD4<#jaYS`&Sk`>!*W*l6r!4111j;(p?i=zb69V(aa>eH!<Q|&yNA!2h7<}vNbWG_4%#n#{JX&wtI3_F5DL8NfOQPYWDty{zm2_+0r$(rzA-<4XL6sbiPmG2I|MgTS<_9?;6kWflZqA`?1#TCGBig}9ll!}bqt|%;p=&IqN6HAbJK047=iowp~r>M_Ch9{Y|nrytmHQF76l5ILnU~mE_Yh9abt`C?cpCBr3JVCO>%&YW8iBU_*^$aCqqA<IN$eq;-+sSUcfv;s0Q^a<RzluUR(|4_}Aq(ay8oT0ULWPokL%QPG>~+Wm?Nc4YOjV)yW)&(S~PG&I^GeSjv)VQ9hXynZRumOE+o>bwTN(P}GeaD$K&x6P;pTGD0MV4@ltU&QrJdGYatqLX@!Fgop2Oj!v~SWuP`xijhJuP@57aC@4o=W*i_vviiVty8$*QHT+ei((EX(Ks^UCKo9%Lt$b(AHS#xU5LEE4k`M1HZb_eD78=?pmi;pvS1sQaZk&ykSnA?I@DNK4oCFQ@9pI{T2!=Lo&Gg$O@ETGv<>kW!0=7zUvz27$DquIA?RN<knc2TTbY2sZdW;5ko!cNAbRC|sBoDyc0fdpj^OtYt7Y0`q{TiKkcuB((@iE?~!Q9@~cDt=9x8cjpT0mkqd~mvLhnKAboum`jniD13eb(LfPz1jwl(klyyEiLjAGRYve+MNA@BDlaQF!6T#aUyExLx5J+YMydfg|m1R1};qWVZ^cgh<KlR6o_LHI?242+=$TZ&@h1NnTHpkS-aXSW3yMtXX_1XH9fsU@@TtPC2KDqo$@9-RnWUp`2*=J+zZ)tNHesY|Sm<W-N=epj?f5IK{C5DZ|g$AXqcVclfQ~Sk4UC{++vKSr+G>ulU-1!Vi#GWAc-N)d|#CM*NK9&p3+Z(mC|C51F(_w3*LdZ@;NQ<KFN);~tE1P5yT=;h92W-!L~BZ_Ojeo}Mxl^ifp6WbPikKP-9LobLg-k@&(B0#T0^O)_wHLhG!<nYqd|W@|LM1I?c>X?wdKwH|)s7R0pPLuya+t()Efz&*WDa_}N+BG`OTrf6=m=bdBa3QA28WVWJZ+lLZc)T)vH{Y0GoR>uQ*W8LH#&QkHqsk?D8fWZk0en<D{V66jni!Iy-CJq*n$>(gshcMH)OU`YdT84d;QbK7g7$+ID7Zn5EK-X`J-1a4NnepuV5fc~*#kBSIkdbr;P+L(W#l{iq=UyH~Oo&h-Q*|Cg-Re~pYoXMen*S@&jWQNvz-cw$JpZ|+<w+0STAt<uv6Oc~u^uwwx}{v=b<&Su@2(!m1l~bzhK3ySO-shGG?QOy?Jz3-pU(W^L_@R)*Z_mt3NH*TASa9yF^j3?@Hs?l)6KfK_m^^LO_qA|N=-=6K;FVk4YBJBUrvzB#O#G-9AsBWn78;~?z>9M<5P#inty>DMl{YvfM|5hY7<R0Nunv5dc*X}=0%Vk+$hRv<Nn(jD7F<wG?&kII57UV`7~FYwBplLuuSM}yY76}gPD{Q6xF<2N`DhXKbH3<#oQz>Jykue#&<;WR1QRPfmAi8CTK2}IVD6N4H0v=0f-KfBY(#i?M<*l6Fg|mMvg*O=|e<4hwfsbBoebEK8Ui0nTbpOqj?&zQ`DT_Iv-tyvFm5G`N%v_RvQzJa=VKSKF3Nq8j$uo{t1}TCmS`7OYt8%rC!i+i==*>-w!=$G=n{t&CFZ8B*<BwK{dZ|2IZf`2{hfYZztbcalz$E$C)!UmCa1oWl^MNAvkjv%B)=|Yd>wQt4Dg6M~><xemDoZ9&`;47%TNK)BxivE{h$yUmLNhatg6%AqAT<afW6}MOClcxBmiZi!Q?whXf7D@!^mKP}BI1%$R{5ppRhl*fKo+JcKM;e%(t%)fO9eU(FgizhY<#C)A#SA(*#S36vA4`P*~YAWK_iCK2kJXXFF;Njb&K2HQKxmw7&rxO)L9lO$n*`%6Zs{CGh1(KBR%%WX$I!2#O|%+!pX*&eGUP=!-?RN|NWVg6vNIiUn9;cy`zBqU<lq&{M2a7kK(xq_{Xe7K=AfhIo$IMGm??bUDpA~{c-P4n^SG$TZXP$s)K3gbr$8LZ;y-bgmPw|VmKbwp8e`5#zR4E3a|N`N$CqKi1a#69f$%{zO>(QsfPf&qRBOk^i^=B59{G@GY^^s)@+xWAzWRmKG$nZwJP`ila1t|kW-v?|I6`72|2l6ho)bBw$>4Tj!&e~KTP=4`ovoOveO*+h!&n7qAZ^uAR@GJ-+P3g1o3dPzXQFWx5qle52mQ2=)ouqyV(s#!}3MF6(hwr1AOSl|chhjB$Ski<|Vu8Tvgi;QoYnYBX7!EZ%;ghR!+_n-Nj$|6%fNl~$P2am!AWj#-IH?>QUvAXNo;#{&`!|M-9TVG}2Nuy=vLG|N(Q1aB)YL+gpJOLfEP&HDUgnLA#8qYZ!ZCe(8AQ>YJ{S#2d&MrKP#ER+x2S1edl9RjbIs_FH2n6+VKwoesjT&9E7X+6RxFnoRnba@Yw;Nb!b&9A{#iHmrO}a_;n`1b&5#o+$1<Wcc|N6+@5UEJo&&5Wa^a?>6unqHHvEuiT6uE`N>mz^R<%t?tknt9o3NkG04%rtn4QcohiwpztPw6J0TRAzJYwNiayaZ*Tg?XZS!?lNvoB+u;TyQFhh6FA_Wtb<f2@GQS2nQVgDQX8G?NB&SP05pXymH!M0q!N`&Y5Nmo8TsmpWVlPeF)pr%-E!?<r%R&^N6(oBu}`ZHYyAMZAG;M5KFs|zDeX`{0nZ4{AeFxQ#I_J`c$MCfA`$^eba1X)Rr~?9XlHDD1LTA<3;Cb_0Nj`kdNm8i3Y)le#D*wd!?mF(2x8WK<>&t2F?li_jMc1*s?M<_(A!!ux)%sl>vLpqwu}35t9AJH;=Q=BpOJT1?}Q|t<IokgRoVOLOA~8c%yOcovdv6YCU3pIEGu<Nq*GjT3m5GRbT{x<6#z72e~xEpK0dS%<E1+AUXUb4yack$-#w~gV-hiJny>EI!>R7{^ndk7#mlAO!~nU!=pCIqbugfp@pLK;ttb#4TD6eVDT;NgXFq&9if5+@-P33RT$kbS%AE}PE;^`(ROj`EoIn%?~6U;#?SzZ?N$~yHbQ{TF%L73`!l4n`DW;@A+i)x$f=$~VeF}n9yBhIGMrS1m0VrP^9Vq&mr<iuEG0NqYA|#};@&;mKR4DcM9H0$gk_<?uL+T~h-Hu@dfMv2$g>bV=J4;H{aeMv#uV|T7!M9zg(wY!aO6?lCn`aeRk24WW+LSkyHi<_<a3W0m(v(e;2qApmlbmlI^3onbD-d!P8k$lauKx6nP1FuN=$3Vl>iANF4(;*HfO7$56sQsrdSS=@PQlTxNJ-*!r+M%NTGQsB*}gW`dBa`uwoOi0oY^He|FD|HE<JT(dNej<1b9?4UV~tQl99<@_ZyVC}L>QHXD(%FsKiAKu*Mw?j??!F0ay2hs=?*ykxc-fJf<71}UQeqkT|1*G6P~(Mffda?bFLZRj2tt_qC{CTZ@DZfia6@!RM?NWb7#(-e@SNWtW>d1y5`2`0n{I?P-czR0phbpO7fP64(U@99teHHrM>klBaBS9uStszhEju$7b0)8KxW{*ot;?Rv>&=UW%@xgmNQl<)O17#|;E3R&nXxUC6Ao#=6-J03L?{Gt%dy@nH(FvBeYslT$SJW(l&;~zvPCt*kc#g{!2BN&XD2j+8lAO3MPj%-gfNMzPn*(Yt4082rw5NJH1u+j))4wM+n#k%HLEg+)r@JlR|uB0>vObu-qs8AW2FtJt3^8;c!&fPI7G11aPoAU&>Z~$aDy*+zGG*TP|1OGH4CQ=V=zinRxITOSkae@IVLxD2%FL_)$B4zSsV2yKdq)d^lF3~&p>Y>I0^0!r8q6qmTd>Nwf{<j*$S>!51T@?H6*U?pC=8M99ifFeX>GT_Td`l{A0E&cV_#CcbJBF!K$d~4={tZ`;jM5yEp=vUnknNsyE|a-I7&0W?#3kFSNW0`f@7%ODEu>eBHR9wYM!~HmbJE>UW(LSV)mwKrV)oD}=2;l!osDfU_LbE<Sq>?4jGC|p0R}{ly+%)dpImcbtrg{22(z1A5+^9Y<T_+8Lp98cCiwvbo(yLh@A{h8Q}?oQXvh~B-9F~Ys$TKPk%;js^A7k8Bs&I=FJ^;au6+5!Qk1e;*BxW(a~8(Q1l=mkXJ!a$meIR{|GmNb20lWUPf_senKwsuY6bg$=7TwJg(1}{KS2F8#5gN}IXJK75m#-gslstqI2WB$U7}TwkEJ*#3i^?y3oSCGkbUW!qTedpQ2@%)l<t<aSc$>Aa0!2UagAWWql*k@j57i##_MPunfGS7`7bU(DP<G&mK^es#D^6!$eESpPQ^C9gMGQkG&01r)z0-ErJt*(E42_1@JO>*&rn^6g^KEobfWf;&*NKARTkR+v<4hM(b3O_zqQZvRYmq_p$_~earQjj&A!5z?(jZV&oea|Bzf$-5SFvz4cdtI)ZBAexuoqc&OE_fGIl3i4Pf10#isbCau?Gk1T8*W5C(ovU>YB;5trfrTeZUksW1YE1px?HLk1n7<20NEiq{y`2HH6UJoVkNbN8}3W}8<K0h>+*62+kpe$?n+L{HXYn2k}G(@J1d0ErHhSw?boWr+^6dJ6;4P+|_xJby6KA>K)u939@QLjYqAf7cMDz{A_&C6uvRE-T2(HT4kr0y77`Q>a(05F%?3FKj5aQpXz0v^&Z&m`bCm9MSapU35>Bv2aeRp&#PooZsD3y&YY1o%1KuB;a5u7+UOON#0<qIzrPmLzp!U`Hh<|Zew_av&KN4x4_n@MRS`IB5Ez@QAq|SfBgBM(kE};`d}wbltuWCK)Epu(d8yLHar_OQrVLD2qgPv4~2}lhkNHpt3%79gbFs=0cAi;zz-ANmp1b>jSWUDVkAph-Q%(WvhJn1JoMlU4amsDyE&Cpm+QZ(*LmQIiJkcOW@i?&or3N%z|gA#lyCs}osl*gW|s5+!GA==oF3lIj(vDbISuWH*<HP|W$E>9heTz}e!mM3JSe+dhi4{ILLy)ilIT@sX9f){Z6*AtItAHhhDstqig|~rvS}l*D)9h{uu>g&d7F$$3hK2ueJ;jEmD4MsS(zJ=nIFeE;&Ew7APs~ea=#TO_y^B^^XQ0)jHrEnxk>-pKwmHo*2%xj8tvu>j4Z}A$=Qgow|eP)u9#}ZBztvR7Q*b8+teXhS;7KXWgC=+By6riwx&!(f+eTZk5MhzfCvd)*LB}}yE+J(;=6}Gu7h_H&^@GEKmrNB>DZWl1G#4cBlQ3JIA4u)Vu!9fC%k+P)I!)}{o2TSI5F^zGkVl|6YYsfrP@p7jO$;K*#j0Msp=6{8y@~feHp!3kn5qsybPSj$a$KUtTBRb($5teMi-z*&%EJ*4}zYSM3k?O3^LDD-d;31{vMFK*g@h${Ly7GLJYOzb!*IFL+dM8OO}Jg;9xv-{#;(ZlL6sUOH^}chZ;aB6mZGb5b=GEh8#-f(G;5DFb49JNR99u!go_-|C#uSpbx5nQwfh~A%z$86urU@vm}J3eTGVg|LFyv4B`;$(9U#xZV5}Vm$PqZ*uJLXB)aYeUNJDojLdBaRfl43|JxJg6IH@`HsYtxX9|0@h83iSPR%G?0o564Lx57>IF4ypOm0-&+(dC3K{B_CG_~c@e}-IUC$ga5&BTkh!z;G-%aaK8_~y>WU{ddDm28<OSZV_`P)EMvCO~k#Z{Nkvt=JNF33(FsY*Oc{VCiis54HR&XZgFIF$K4E^fF~S?}2P+<yi0Gf`$Zmx;jAvAl?JN=Fc)!=kE_RVo(&+uon#+$T)rK;=NuZ2b9RD;dzHxJ6w2dJ{o`e^~xmjS%@e-Zb?o#8ImjF3@}l$IEJ%Dj&AQ*GbeO%>g%F_+Y>`=5st+TIk{&7@DY9SV27sc&3$DtXiZIYC<`7zPLr-<e5Qy=^x|LjUQIg#CbuxQ(Dwo5jfflrY|o1b*dv(tl4gurt<*}X6!AK@`^RXd$f@-8sBFtR3k=VdPwKo%(oRPg0!jKl?c;RXq&?(5yJ!ORqsH=kSdbuqqi;oLi07yS4t9EBsQNsZ?2JB6JfX3>dC1C4VP@HF6!;p`vrilf8C8424GMj0(6dy!Xhoh=P*-1eNZBPiUj@LsSc2cx1YjU=wa2mbK^d<bKOQ~7-a*g%FyICX$^iJ5Vqw8zMune^;3e=6F?b4i^ZYR!%b}69p@K3@r4`qiLo@Y~6C|F?Eu{$`GW~jd?#&-6jN{i~H(_K#;Ws8E%{>?5Fr%X#C)^*+IjJ+t5#n95q4xfI*8zH7wt)fQjRDkQJR?b>-w2sZ{K_v}01P{$cELJRDYq=BWR)s`RG9K>JwJ|*&A0o=&^iC;DZ;9LA6nP=2!~5GJZKy`8|S875p+T~PIB257Omib4U6Y9@Gz3~5R0rw+>E<&4C2gKpfPe__=)J?DwLcB6`|kPGvHw2YB1?h^9#*z6h)dhN=-RKZe#b9sR!_lX1M)mDD3`A2K=3PC^aXU@MSi^OJKs-*YY*+^vz*ym^a%PSKDhDrw3W9T6NI+J4b%-cl3r(H<U}ihn#-7)Rx>>YiyrCr+O?@Bv33icG25hFtz3=O6h#oorBjQsxgM@>5Pw!>tBrd`RBnFe&4qm_!t^$>Y$K2=HoVqn6GTWIMDLkdfj&xoJFx%eX1Lv48ij+zFU+~8RA_h2R6{J`9hyQAJ@A+7naew51pbjU+YRI+<~3+Yp7*l4|?bL!@o~LJ*}P)AM%xstw6j4=3$V%^}0y)Qo8g`=XNrbJZZ00T$ViI%)}eHOG^x9jnWBKn8ZZTp*#~x;tA97J<1t6(+POAF}l{m32CW`8lUB`B}k!<NyH+@%*#vMAgHOd7}J4wJBINwK>~cW4;uk_tg&KLX3@q)jQ=9p3mAM0lr6v^>7rP8hoEl~*et2F98mO7W<sRy<R*a$QCe(*cgU5DaP5iGLv#&qpfj)9;V1><nUg#~ZEGg11FT2R2#!&UhxJQp<m!QZm08?N!~N5EQ>dhjX|S`LrIDT-<_&~VkG&ep9pT82n_);<;79Wa(X!y5uYc2tWs*yLU3xc2^Hs(1XfSRrE{in%x`P$DJ3we0jBa947`7OuB@4)7^4Q13{57-|n66?dCT*0T#z1Q{2;NXkWy?r;*JtMf%kKb{Cz-XtQRI|%Q+zg?m*hFfJaxB$*+<(Sfq*fFL*d_W>49tmfE#N0C$%QkE+|WY7_oX<(2o|w=mGja5QP!^{gP+*0`T^MwB{+RK+%4t`u=NvyleMd(=rIfWv=7h)_v}!^3KsU%cHZ_q4UEQ<ZN35jh59w6)YFe@-UII%Mn-fdQ%BIA=$_^VhvblCOORYn;d~;3(|G38hO0}1iJB~j60x(ek7k0WI*``it<RR+&OK*q;E~h9Ax*T+FOR??n_8%O;D}MlrB(`z|3Xh8YdBohh4XkjC8AyvwBDcq~vXs43}A7;_w&*kqD>VW_tySiE5StyzJsb-XIYU;UJ0lV=zHufN4!LjILHM2doFSsHtFrg>fCqPZpUS=E}|z{HV<*%WF8nx&)$e#MyK^fliKLQKp$vo5E|rISMfhZ1_K<d;asSCupH`a%c9DwntW$3ly5t_xk>cigu5*K(JsvmXsnTJ=;{)EVrWU41U8-k{cK<VHX`R8Jr=g1S@nZUQQnyN0Wf#J0icy@)~TO_>5U)<Nu&a4%j?BYo?^s%ah?8+p#BSZhuR1*)q~Ol=IYDb}jh18Pb=(kp27K-C?D6wG9X9Y3l<ZZX9MC1_I0Qrlo&O5tEeW+UQ;H!-Y(^JcL7jCO))5RiPWP`SdH526u2zlav!E!$86~!bn_rf+TtA&mt|gG>YW$E!f#YX!vxh&-nGjIx??P$EgK%#IEqBmh{}{Xe0>${4@@()<`zfHjC@eu6uHV3qZE9(oWKW2lAZGLQ$KWmZ|8QgHXtqatpqOcI$6~F&2F`aM8`OsoVz+4{_HkR&Dfjn~}PpiwvYY3<s!VdoabUac^&ZGUb7~<w~?Si%x?2aA8rzhe#cm-RG9BzLg-IzNtg7)7v1{gv2kygV9X0j^f9do0@iW7m_;<vgP*oldP3a0-rj@de_LJwF_CZO+y{Xi`H895F^7VDE78PRj|Bov*&IH5?{V06?}LM+W8QRL0{Tn-_NULtI^6rhvu~KNGcE%!;&n`CMrq8GwgxEUXsVi$TQDq>0Ka$Bn0<iJRDy@VS;5Ewhz}Z*&hoFT{&JE-;P_R<Rcn&(!o9;N@r&Vq8~n@kgFmJX6p2Y)Q?nX#ClAVL@M{6z;2U2W*^qWKF`<6gjzsQHpbVPZ>3OiyXbb;O0_8u#<#HX*xXq~xF5XZ9_so8pD-6?vhrX~JHS4Tld4_lMgR{9zOVOBQ+IIxX%kF#7A+#ZL=y0m=nxxVW3hy(`S?hAYsgOZ=mgvmcIUPkDf(%w@%P81u$8u;6DR=XEr$@jsJ~uZIk3nzB2Gq|H%M}3lmP|M!`${2XhJ5^xSi&OWaPVmBvVEM#Nx&-u~Edl5|M2~9(PB)Ukl#Rb-<l{rXSHTxn$JqC=zU!Ws@1Qr1hv*^Uo~gK(*_@Tue^LjAq@qP5hAFHd0w}W<xe=--#J4!;U{E5)&BjIx{X~Day&gew|hwgf7||txZ^35rFbw@AD?mg>bKJ$?gp+<;ld9NDa~BGQ~a*2pawl)=XhHq^@yru4Jsy$Mf|>9@8;K*>t&YDxxkN`x=Gzq9QRlf*2~ld7mYSBxqdOT7IMC3KQZzaOccv+n53d_T>t6q+mJGC!81D{QMW8gWm^&gGA$2!G}P`f)6xLPwB7^1DAn8Vy_4J<u8Rrj|5<ffa#OSnAT1@fzxs5pm1Iam!zb)6yI{t&Yy)#FNKjIvzJ0t_MR263a1+6-0)IX97FAWBBm2zWs9n<D9yKwF;eI<-=IcSA+n_)_dB@q82k{fxYU(vkBen>@#i?RE$Xo*c7UNMpK<;3v@WtkP-_nLlknm@OK<D<-qwFG+cKxUR=pn+B;~Z$7^i!e#)~DJ;a>RMI*#wc%`eR6pmGOlMJ|=EmBVO8{NP~WGg62mPXLojgpT*aisY5n3Sx7p{PD9YJ34dHlf?3Rm9e2xV0%;j-w_4qROKPAa3&g8xf_U*UU8eZskV1gq?}ClKA>%`llh(E0354EKg%nDhsV1KN)4+A%l4=%s_5+Dl02EH3sB6RZofAC^5CvffW9eS0~F(biZ(jmN$2bt-t<Q2=y)s9A*Y<JZSk?z%`3L)DNf2=En^{fdz2nJeBvj^*%X295?87&glMJ%22y<zBnCwuq)YKG7^83+Su(DzM_O;v^(<(fN|Z@aN(Cm8>ALQbla8Hw8<y*sp(!RpgRZ~ob_A-|1PpTkZiyt;50EMD;#9K!TPJ7UD^YT=oG<w;rwSCnQWt-=7O|jy{OG&aHr`bogeE}6SS?@v$YWrQd?86S+bz(kEHDo!lg(Ga*if|B?Kq)S+Z}N_6<v4qs$HumD&$y6Vf4L@oMGvlkt*88xUyzCYDjLPq?lc)hFzV*P*L^Y#p@e3<x)uS4o!_3ZN9Lg`IKe*Dhi%Cc4Y7qYD_T@$|^%Avx;J2tP&II9HuicshQJgTI$WKFEkanV5C6rWG9DU$5}c%dd@LA5TUMgC#O?Fmcrh?t2hju{9`aTChKfi89EUJZo#wrUT~jZ9>t-HED(0Hd?4C*72}e3!96h6#=^rY9M`yp6Ss~G&!Td1U92-3C~-YCe8g4B00_age&C9GgaW`-^@v~vSXNUrTZNV&u~Aej<4&RI_jcI9)qL_CbdZGG^MBvqGAU5NmrWq0QF`CTSV)bxg40%@ql2$)9}i9_7>eW&aQ_8#jjLLL1f@)}-)Ojf_6Goy7Vd&5gjPx~vNPhdp~)ZiAP4q7Ao<5nm5Fn_J7!leAiZd)!Vi+pjw48X3Lq`w19hpQb&q**k4YWa#GW;J;AyH6)QZ7aAqC_m$Xrna8SG<AF@~tG>8&SNEVN-M!8Z?6F=ykQ=ywQDd9WW=i1T~Tg+d>7uvm~h(g2tCd37Mb_nIgb9J<4EE^fDqqDq!N5j!W@Ko1pPA#}sgj{qtH0|EbIavXD9ntqx&VODI_%cdrH*kH16)#J)^QVH^i-L!uYS8Hd|R{z5${`(#gNW`yH!9#|~C0|GW0eYRs_>ci`aBU&3`j>wEIS+i@xp)1F%a`JA&oTdd<r4EF<U`duLshq(ebUg_8Nv}wAvQ&6svqGio!i}QS`?R21`LW#=`2=})?Td?^Py)hdbHb39}%3Vb)LVlx`icgPC0#DMQoonI2%nRn3Wd+sElt4+M{j7RF4D=R=DPGGlee9yF#BPv^Jb{-rfF45e=@%aL9zi36~q>5|_RzwI@N&%g;<ZKjWZ?ZS)*JBB7iEHS>(ZD?S9*B*7${<(Rc{?JgmJ<3T54yDJR767dH2)QR2-<^IuSGGd({%{m8ufG9OuNV9VY&o*D40Kjc)(jE6}OQu%=PrDW=3sv;fr9edIcnQlWOc+EoIaUemSQp2^%$>e?E}5!4Ke)x(x}_}BjR#7aR;~o14NU&tT;ewu)Qoo@+@rxE=`AC+v2#NDcR{^CQf~K%vMQTU)=|V?F*KtD^!6k`8X37;3vv9ts;E+0*JG+F9Q$0ObqZH1B@z{Mb0xGpjSU`3Q0~q9osDDcz9aTe&%AXq4SGZ#rqHcY8X1DC<OG3B%P3FvT@F+;NWmsu+<|x%oc`j>4}y$`w_)(cQ(EUVB~q~az9rTwf=^oxR*wgW40p}>D!-e!xmb$h^G(O*VAXuRkvjZlp0!5S!zp<%a2LRbq@BG(FMm?{F1k?mTGrM;Po=W1$xhJZS$P5)iO%(Y2dkO0>*khA?Qqn{za6MyeoZVGeSJ=%UWc#Sr_93!@@a*M(|AWmgd-w>;9VVeyB8nPX2!Hc6MR7_raUZCwZv8VZ6vfpiEg`C7*1VgI4+2Wc#ts!`dU<eU@NzcVXfIJOd^xKV;xgX8Y2rBx9g<evI9)|tD=-ImfS~&h@+Vd{BGgD&@)$DdFy5n699O;?s~`7G<@kuPM#Lggqg>6*Gx{t%Up;W_noy6law#x^><Q=Q!Im}YzQYxo9J1LjIagPgdO^Qc5z9N@UT~~$yJs88LPB*iUxy0&o1-!*aAB~BbcQNV(UtRk8o>#j0uJOGFJ{6{jL*6O*8)@Y6f^+K4MB6FLBZj)I~%Q{tatk$K|*mSXS>#Pl`SWUL(6G=<L?@NeWPm4&<LR9%dmbHg^9m+2g!!5U-bon63sgD6V=3+D8<wOL~VmX}ZieGo)A)Sj}`K{*mlH7;e+;lh`yK-Zphs+4GE>JRp6PKDf1HG2GHLmD%g8f8ibPMBBdTSpGTqpoH(sn6jX;;(?j(X2y%<jSfSp1*;aH*p+KB5x*zTaO2TcqEfN<1%nnDA=77i-I-qFJkGE_f2RO?97q@-DT7D8Y6!MaAUB=4C}pc+PiOmvYl0*Nfc;;xRU+8Ocn_3fFQ5?T_P!B7H|;=3p71v%ES?>o5YdYA%GuE@MZ-(tQCoopng}?TSa2~B7GKn^8=6oHCt9v94Iz9)J?gaA7G4>^D%{^xNFLb!0LmNzH6IZS=vRgk2e}Vl*Of>Ep~IB}f9je84ZSZdus5Q<@j2@ViIIp_?K*U?4A}08OZI3S7ZH9q7=)54=u{}mj%CUV7d{ohd4Q*Cb#gMInD2u6{<JfFyXQaZ0J*mmPsh>OCqAQN|FqpCQnhj4ZWQ)6s(vp`CG(Ft%f1!hAo<pqFS`3&i_a6bLwv|Z28a->d>b)9{^L`y6;IEl(eCITt5vKigwBxtD%1LOn=a1E85>a6L1JeH-xN9Bh8NO)X{dNl2Osj{WTcuac_5b+$kW6ULI3YF$5E-Z97)@&y)?1-ZSG``VbAapbc#)dZ#yA~o7X_>>k<4cT0}JDve9Oq@Z$qhyPI0T1N=!hSP`FqDO;L%^v4tAux&gT%by8``U+&)7fvwLt4#cYe;K++KIVY{eI^^pG=1gMxIAljNrI^P4R}FC@AX5YCzTg`{+3?QJ=F`^M+yU@OC1XzRh>X-J$C}tOA~s*!AGCK7-2N;%e2K-UO;+4iD2hhWUg+2Pm>YNYYgBdg6*t6^o`I=_QQRhl_^IexNh8kLVCW*4E}wcAMhv-gftLi0lPGX_BDW5<Ab<=qvUt3%^Y{N)RldOU_LWSxiDTKNJo((p0C{KP`j&ogyuDY1=tY+B_lTVScsbP=;O6DqmYjmM0dm<k~>8Yp61+~r0j`~b0yW|#^!ofAmqLG1R^~`LXcaQ5ILb(n}WF5)bH+zw;LkhMW2IU=}0k#+!oXy#s*+Cx&D34x>yVZfsQFtG_fsW*_+-FzugZP%i;uQ9E_}S>_aXlWmJrFP@p5{1YI{tC=-gzLuj6Jbw@9FO#=n!jgd;s=Wrk?@osYK@i&E;M&_KE9<F`P<6czMo><b*90`%r=pM`hv#1=PxXKJ@ZpxS9D9lBp@wb_z@D|CuDSP@-PHpEG4=?E><UX1<HQni*d%6+e(bEE1*!EeGy6)Id$pTt=?D8W=E(5_nvih|A;@iZHcoYsj99$CZ4c_aYCb-5%(L(8e;P2(ZO1u%=lpFQ0pRP;nNksB8IT8%=Z|F?dH_=yg)Pk$DjEU9GbVV<y7K5%39d|B7v(aO!h06mfQq^7Y<8fU~m}f*6U6-ern5VYul1e=fss0!@xY(d^H-}s}2!h-HSvMI+*K^n8;z9Y9Z2*IZa!U2;l;gaoM&hm=^5KVSf@0xHhEi@3lM{%+lr{R|{>U3h1aWk(Z2z!S8fbXs{(X0#Rm{J;^VCdXl}uMUNRUw`B@p=p>IYUzJtY?foz%W@%7qCZ2uE(7)73(1<6Wm=YLv*}O_)PCId3Q{19@f`&}9fTky=90>I00=Rn1evWslG-aur_6HTTGHu}Tw2{HHC_c=mlb2(&gL+#DgA9XSP3^rb?I{n>`R&aJ+hLsu?<BwDo+RZI|rykBp3>Khv;LqwJSTHCzz9m1|Ax_Wg?xy5;Kg$eN_WtC!mlzsZHjIPW(NweM_4T29oK1x%9REhfmw*>JJcZHf`Ix>lJH>TJn5x6ECran39AXf;<MQ8!IgfB+vox;!mNfFSlmCAVF`&}RDDl~vd*?jf5i{)|0A2=9_1fAP8pnR005u;D&l*|Pq_X6jP;C50cokW>_K%KhnOmSj(11=;Y*cSsHVLjx4m1K=3S%JXU&xHq0hLATT4~f^rLSY>ZhN2oAPd5-x8@%C+$dwvl%@wi6>+Tjoftu-t$msj8!*~~f0)!Yt>hp;NS)WI?V<)~W5*;CF?3YOQbLR>a*SCs7g|##wk_&z0*fFelAU0`EB3j@rr*#TT7pm!+kFtKHNyU(d^T;|o&ohKvkqr+#Q0@$?ZOC37%=w&b<>`h>PS||IK~9zfgrdpeXMz!Ji2t+UYeOz-D2RY5tfkq%;BW$YL%p-jI7Mp+LzZQO=zLy47@O#|@6R}`^kOv0btRfzJS!)VP5-Y5^aw2V$f6jocuO93;<!=jMZs>a51JJ!LbKJ52hF|rK9EZnIVH+oA2h0;czUfo>3-FTkCg^ooj$^ccR2`nMTVt_TJ6Aw`BXxDCp!bPl+XuPaU^M+->rD@A$RuVT5&F5M*R9pMe!DaJ7A!<3#W==46lL01j{ehZuMtvN`t(;5k&OI?qTBWM7yG$BpfSC&b?)>&9jH|hnM6fmqMj0zJ<}(HU$514dty1L%A8AvP$&)C`>=4D8NACnM7&C?KJ44Z&!5^p>JJfU00dn1@g<222|CsO#1xQ%zyY%^AdG&C4Jg%K7$KNn_90PK{8fvT&$T(4%qigfS7u;7t^T46s?5vAF#{UuZ{_r$@*5Q{B^J2f)l>oj;8H!t`9j6)b%cF>No~v$p92_&Vo2QaV*Zj>Ng(HVJ1eKYDfc6FKj=MT|qr48#;-+eSJeCyH?vy1j3p#=Oir1n-+hTLqkxuA=Xq9B26DpEi{MotdEzLbtgm7yU>qSr#O*c28<EW8~fP(tf~nqVxN1V;YX4OB?}FI-<$(A^dsBmzSK8gztlLEoQoyt@bsU*m2;LASnit0yV2NdKQ4fG8z3w$9}tdL4K;MD!MPt&*mO%kJOD!Xv?1dC(e`tI8=0G?S7f-@68v8(LY?oT>5jCEtm<X`yW;gRRVs>MKCZb~FHzTTs@OEWt8(y-dTr<}>8e?mx(WRM3cV^O!Me(QO;Dl|!@=l~QSUTTd^7g*K{>~Fe?_v3FMvS0DCn$B(QLc+f#zn1#y_*+XQ{b5NR|?o$rDu;iB7q4`^Xl$cBihewn^mGoIySk8(!r5+yaVbC~;m}28T}!#8q3J`=<6YkXY@Ra*M_~ijgx)$A?{)MhPpLM4%=HQ<hPJMockcvo>359M1d@EWP}9?7ZlSj67HmGDIhkVf0vuotJev4qn4<Z??kCsX^6)F3i;YzA{!&@m;A?pm+dG!1&~#gVZC!+HzGB{ZK$VkVd%VmT6IB!$Rme0&JSs`QLLjV6X&@?dh0YEN9i9Hu9KXmYml?ZkEi}evzDxL!T@Gd*dVSh+w=i0gHPIagPoP{w}gCDRCeci=@Q0W2Gr1gTN?FX6W1AaXOYT%b%n9$X&~8zn_zge_~#?st@Q#GYYR{nTh}B?*0qyOEY7C!qh;K0WruDKXbV9x>PW1I!@-WgIZF8h|XY@C}X(<mEJI=XXBYaM;PA8<k@`8d2dTu^?Q#(?25;y7BSi~0<%aJfqig%h3HKY-Tz}xk!Pg5)F3jNy*5N$-CUT+%}ZT-{bOv`!?ox3U;L>YGdJG(9CM!Mw9K72fN9r%W%>yFW$H@ZSRr(*F&Hr|>j6WtGR__<+4#9*(2UI@&#o8#A+*jkX@_L4L{<?yUsHdV(KTddw$MoUr}#Y%av7vKU)@S~COEUdw=(TmJ9oro<v`qXL=#gq+1xo~j?V`|UgbAYBxM?q1%Q@v)^HqvpsUO4US39!!8rvDY7_jQwlBw$O|Cx14xfNPG_O3>mq^d*LPOH>UY#t~`pS5kt*FAcMwM?NFLqxtZj4ret+cqv+V+jwe|jsVXS+rU2vTGq^i-mfxl;^gzdfmZjq+TY<zuMqOGFuQa|RWbyd$s~-+)K810h$zQ^l`dy~^9Yk`3K7Bbj7>uiH9!+C0{HAY=){Tc^-LB~-V(7cOD6Q2a>d!Rx!H`mRv02t@^pIBSxpH0PM4d?<*suqoBsIVH6r#^#$QEK2$YQz(^qY$|fij%ZXg#+F&=%&P;+SsK+4C2Z8owiVQVttx6Zl(<wGAhW;>0@DKO*5l><*92+ePaRs={}3B0m)TwqnmfN{CtjXOVOX^JVdvz79t+VT34|+@PXxuwUo&|Buh6&6mfk7OO)jboHlMyFR%y1nn8)|F#8h<O1IPpg9e|ytGN58yv+Q-1|CeYhrYbOuNKgNS8s_jRUJqp&w|`wy)YU$hh)6O6Hp`eZwT>wo?KNDofF)+4Wq%t<)7PP*Z-t)rK+lP;lr@WakN&zeUmotM$S-TjnU~^<inH6u5Nth5A>B{w#&s4kxX;nLX}#P^HfUm`S+?{MQYKkuS)-vsn8Klq2rMp|EwfB<+mM<m((02++(xi%E-OXC0`K=l9%-XqBDS%ZN2(H&s990tBt>1yecxQUZ+{NnBr;`61^xakEbAL*G-sgKK#&ek_bI`?i!QaqI3eE7I>sVh!sbg)nBYYbt(zhiB$kmDo&?j*3HX3Jt6M)kU99$CIwrKQWO8#0HpDF(HSdS5%H+NV`Q+thI6!yzZ6WAA$TCOGB}X76bZJb^`<cZ#8-d9Iye_RnT2Mc4Lf0Vcsh~rUu6#&@@F5CrwUUc)L%yyySFhA^_L~M+(!oaq;2@&~wye7~ZFypx^xC8_Y24hAB@W^18_j7s)>>%1&Y-{QZyNU6r)#jiv}}p!Qo2A+fIn8@kU$PH&plwSpmB7-Iq99rKV%u7=4gqLM!%scFj`D}q5)*uMb_X$0f%POerB8|XZt-Hu(0~oZ$DhFnL;D~kO|s4a`YIZ?LmQ{*c|<BU3`?ZIo~vi^QO08N1&Wzo1l?4Y5QS3BU#>caK3>W6+T%AT4v#QPkRQiCE4#<08M2*z(i0EmSzfLq8vr2H9$I2Pc;+fS>F*!!#h^U8$lpqN}OA>?!r6a1=<9m)1=9u0kUW82gMhoF!&X^WNK;45noQl3IQlL!ufMj!{{&yd=_4k7fvQ(S$rozb~A^K5zv!9Wu<-`dt1tK-I*6*NE?AQ7}4&mRKt4|Mw;&e=an4h^~7>j$Lasa?Q*ozpSnkTD|9=E2FC)P_ZX;Go?PdnpOIslf@usqX3>b`6+WAd%<ID{q|NYl@4}CU{H}w|Hs@b%`>A%>5tC`nu^vC7v2j=yJjWyODY*Cmpewl+z#Skn<Fc7-G*Uom<V^ld;t_<d#$`&4h#3}t|F}y@Hp--56met6gQFg6x*OH;0c|kWs5Dk<^+IZQ468<fP{3>&EPs10SBrhcR4px8VA33Q&l+77nJqY*$-&HYL<uLm4rZkrb!G1d0$uLO&R(<7dgjS&NJcX9Hp;k0a?dAej?lSFdNyHDHVi3EYp#~+*IBD|KUN1~ei^hI-){9FoJ#`3TkERX+OJSt5q3Ir?F3ASAO#RZDx2^V?5P@{Cpxka2$xrJ8k;wu>&E9c&~Nf8iTxGRUZntc$kH6&6;{=09NInG$G^-d3Za88vSLbLv4%I68?T86@4NnED*0ep!<sW5QVBvl&~+X#A{Ng6Vjs!CGd}tj|JZPZYlQw_dpPayD5w8v46x`9*lG=*h-!ize5m)tkKk}*e-Lxa+0g=po7Vc5yXBVrgd4T>4@o$2Mh#SzmND+g7P`eO{f2clYjV>hBA2<n*@U{2Z`_wPHC02*ealH+18fKaHRzJ@c~x!{iJgozKUi+1FzS7uKl9==bhgQ;m|-^qj$r*lwRdgAe@%oe-DfOz0mxX^u$0;*l)i38dm~~}9UA^idwK;5>Q<?XBDSN`*CCv@dLVF2NQ4_hk}z)DYBE?_rQFFIibtK+3w7g*Hh8CRa7vjh_GYUB_K(JC8C_}EGb5VL`M5#a8Ocop-nn6m6ylt9^uuN6gZwMXplS#(-s?T&B(2A=o+=qxd7vOlY@1<PLBUDH=rMr{EXYn{m`{Js?jWQZ#>^e%oZ4`X?2sd*Rmn;4Jtk)BeY{1Vp+F!zD)jnX55f_6RV%U2?FPS`{?Mp#h|qEq3<Qivo+e}-DNO3fACwbL;<x_Tn_sww%EAsMKgrE*H~`?h3~;PTOuI;%$;s2{wgw0z4q7Osh4VoQPo5rZ+IA{9M|2_xB<w%v1+|9_Pa8*3!!&DooSg|k#xs*FrDoftft5~^`XJjYnX`YYt!7TY3G>h`kO{Lf*INNi7OV+11yj=SWDqC~!TG+-&tGI#*RbHH;<Hx@39!sY6IEmcq7cXN&lQTF;HljTrPqS}3H~GJXYlUhXP1~<W97nu;j%$sZ`TOfp52?u`FRjhm2om>ad7+0&8<N5UnjQ$J0SUOjK%^$G-Ml<<7A5SN)qg?H1bg?m;g<l4kif_#qGmkR(lT9P|++Uk;@Wft@5IfTz2EVndERYaKu|USa^JbChK9r(EP&Qiwef1=t=>+PQ#5VCY;D;fVx(#ftWi2J-{mw9K#$g>}9$Q?azW|A-{8SSN^Ox(D)Wt>Q#5~@N`A@=T%*;H$ZOwX1@J)TYcaq&~)D;n|=6$6oaF1Xy2{uNK<RfirJ9d2&o`uE!e!BNY~hGfc~(;rRx=r3#94tokGoMr`DqmMwwGTI#tPqmnH}EYa%(W_%Odd-XJ0>2KwrK+aAE-oVkOHrbQIo8=~lUWmQuW&B|-i^i^L??i!G`uY?+dfYLfUkazO_iqB=zk({5+^`yUqHpTF*k5Tt8c=sh3+6lhHy=d9wlQJQb<X%`VAJoNIKup#U1H&RNa+S5!s&9r>#d1-#rmWpe0i2IeX6lzrTA>wBiMAt#AGHn)nu@vw{0<WD_nLOoF8a8Y21lef+Bc$7oWkW4cEGS+i2*jJf1nu_3X82d&)lXN!Liw)zN+Vl<V9SW^<GpAf@m>KhOQy+DwrEgB&v@@q#B43J7lbiJQ#0tfIH-xE<?@?>r<p(V4f_G2U!~~pA6!}{i*ND>ice?J2^V}rRu9+&%+M9aIAMkQ?Bu;J<K)TX5p#Acyx&`x*REs2Q;~#YVRRq()sjabQI_sFMZEqX&r_m*-lm!`rXB?(K%zo4hN>|vRL~KLJ8)-n!oaFHn&ZpA)AxpgizJ!t*p3rK%zX(K@&hM)T~qzXm~l2QkuGZLs{k*I7sl>Py;iGEnd4<@D&`W3@NA3x-%o1!1*omBf`%(92lBROB_wOv}eH)o#2T0SS`<*6HPFYCW_|(^@P<*6VM7#Wp?u?K&uHbU;qtZ*!Da!*pTfPcg3$@jov46kS8=`RA)07(vuIXpmoSa_G|dkFb6$0)F*82XAYisg{jw3Wr;5NIzlmvT+GeM>ys6^Q*wbK%^(<%aC^6Hw@-T5xxDQLrH2a_#?(k5G@hY~tl4Fh5p=1jYdID;gA$+^gG09Mke$iNJ-~y*-hh**g*G8SfR;d?<dJ;}-!dOtQB!I3?*p%@{M0qwIxRzDUvbpFj6AF?<aqv>b?USZMm_8?fPaTcKwzS^``sg?tADkdOxkzc`m$K~FWHGP#dRqr)3b6&cx5$he_6C@5Mp6voOwkM9edpT-%tbcP55>*#zZ{e{E!q$p_QJx6;YI+z})ZO)JsAH`2sWc4GhIcHU7{&u=UECRsm+^MAUdaJ<idiRfOmclXoCT;t&mkahr;FQlE{DbDiMWA{d;z$Thpf%Od&I?CHxq+HV3eY9c2^VZ2S|Sd^-ObGTcOF2SjESj(a-ki(=uhD;9U@Cs><)%GfdDrQk<+?1>aJ;pc)+YT6r11xWn1w!Xh4{|kkLCOM%tKh=8Gc?45_=es34*n~5;T!Asb-J;t4UCUPAHByY4-lY}OA2>Wbw?DDW(M6h;IrD48v0QFVe1P){#RDrbQZWP)0DGLR(Kk!iI6>ha;VErtx>9|G^M+6`5q2chn)Jl1M7N|V-+?I)_N1$Qu`@o)-HjFV~W;0B;VxkA~FY*Z{qzlG5xaoBa=O5Q>Ncn*X~wz2pIyQgq;MRPg~V74EYG_uY!WYUjPh!eI8|nPNavL_fz3&vHViJUBMJ9L12_Qt<S>}lo_Z=5U{=J6-i9J(g&CtwD6GE-%GJTvG(`t?ftp)uUm9C09$mQ{)fXW9jGg6g#0BM?yBu2-kFG=rpqpCesl7g?PJQ5mMDu^g&0LOJpCt6OKnI?jj0kRkR*da-yxTs)b-d0qfbr1!iBL1n^e=b^8=h{2O>Ge4ZHX{d@JVxVcl!EzZI2(#+j%A%-In&gjnHiFBlh^sFkzVCEXO8=PxUk{0DwNLux<QA<27(#&b6^^3xroDTH|toSbS}(<0V;{|~aCXWqAjDO+7GSJq}|^I_@?1Enj3z&FGV4_y6{sBhF=QqfM|0%FH$@0xb_Bfq(kd5?&}1oXWSaY=9tz}*S(<h(t)eE0XW!wtO0ix#gZmt5d3(+_vZLVd?30b_VS8$#$nhsao|d6xf}%lds5pqKwuct!}Qu@a;(H4(0f-~}kkXGCbMW`=~MLu2?F%jzh+_!w?<X~$5y*JeP~Raw-m`z9oKE-SX&**vbBc)kX}Q5R(iN>FBy|Ajb;INOQlZm*j3AB~HU?>9#%^RA6BfqK9o2Dt?%gzFB_1>ieEsI;sH{KsDhP52s8496^tp?Wrx+12b{mHVzL_GcOB2x9M?a34G$^j;u0ea@<95ltzoHpRJJF1(V+a5eCOuF%aut>LG{v40Thb<GISb8@GmFB+)|1AsR0RZeqG`&RdK1UEv971)+m8#Fv~bpvCqf{*obS+*?|9NlydDVpPxR0AD;c97nzTCzTDuV!PoVd|u(T0)&+oiLq^sKy~h#@XUZuK1uG77?_Pnz3FTEM|F~sc8^kBy!^K{>kj`=*zqx_!_Tk6QL!Q^zJDW<^9UrbOmcW6=GCQG6j_p6Q9Y;LoOhefq<Z4&F37y?;k!mV=KdCK;6GFPr16efrt#7SC$7JHXm0g@TY$sV6e7?ieF#saqMe+|I`=^qr{BcDmw*c_I*^FuOQ@2CLekZraGP!YhzE)N<RmcE$SA0!Z<MyT?vtIFUURqGgoWfWl`5HOGAizfO^&lhJ;y%G^)5gT?=9!b(9<OPdZT|>N^>(a8d{e;zQhl4g^sX83g<>s_f+RN47q-DvFv^1(Q7|%b!k<@ff!KXe1x2+GSRri;UdMXJkmO2R^iPgsB~?1c<)}F%VSG;eDI1cbLb^idsy!QKDhV=`?laaIHNRgW)~!^ZOiI2eeC2LKj^5`fkt@fXRebAL*4mg3<kC=qUM4U?t>3fAm&Zkn~NG%9@Whf9ZoeZ{QH}>SIL;c*aMuB61+sNpsr-z8(<a>-Q_PCy4%gwvT_yfFxp3Bc!*tW}xRuDM?Ge%WBSupX@Mc`XeI`7LpQE#M&MknmW}7DWA!-BSez#3X>M~a5NSiD`H7Sxe^EKw?(1J7HvM|L3)j9vbPOME|1bSwp8k1Gsy3Qhyv|`5H!CSV)jaAbRjH@5I&vKw6m?2=g|kaQz*^>WPJ@W%Pa@|#~2l}Y<i79<F_)y7>*tL6ALuG@qRd`7c2cuKtntlTfpQ-sqfQ?n!jX6^`+B3NnCB}Xs8d&m(t{dltuA7r;a}TvB`(chYr{1qSRSCJNFT4-DTht0e&2*&gW1I`X(WMV|x-Z^I7i6!hV>-51O{Ywj$Gh4U&t|eb6@5GnJ1h0>;8dF67cHL0}G;M);+CC4&h;-}%ar?z(?WxcT3n(~CxZOz1pg;f}aoc*HTEgpH$R6L6vR%yfan(mH;rPzb{IuJfvvnBkT+aZHI#N!2c_L0$bxL>QRx!`EFx?5Wn_;Gwkbi0^O{#Eq(&I%|;=GQgMbU3r4*>S8*UgGGMqVqVbb6dszr$BWg(_X-b{W20kc7MVikPPK5b*~WChC98@E4;_a!LLIX#?{wd9G|4vhVJ<|r!S;|%P}5z?kPfJA+jBr9Xx?e?RRTJf_ioy4Scix;_=i2qp2gDi4=F2=2(kEYR`YFAo!fz{%7+I6C9R92+yh{F)f}q_;-@)8Va!-Qu-n;eVgAASv#qst+d#%G!L#PP-KK6m&TpmS+Di0kbG-q^{8l<$jy&-5K4bk*MjCmhHQW)X$Y(tkQ^Me)WOvP9p;;Zc4oFf`;GWa54TVQlMeY??RV&hphM9s`aiE;gXyTtt9vp-Ynj<6{(m=xw(!vR|fz3nUzMF3B9h7LwKyx&gly%Fhf-PpwA4u?lx53D03%k2-q~v6=MTBlF(*lL(!vxe+$9ff`67awK{vI|bFaQDwD&+q1A5XxKl(eGz$C`Hli6WD;q>Waj-R6fQV`~E5d%v<^B1_MPhScksvxn>lyB(^OLJ3m>d_^2I1+2bR>rK?sK`22&g$3S%<Nxzwud;r>cK5Q66}sZChxvn>gmF|Swg0%OPxz4mH))%PA6x1FwMcJ+jW=nzc435~RFHSil$FJb9q)AKx>}e=Ou;8LdvfW4u&Fs_4Gh=(VRCW!ss}`2gfF2gR==XdTw{wlhi8|5V2?a(!#~J|2a?CYeb@zaDy)}`#bt2mf{Cn}p1)#j<ugf1BV@Ul>iPmYze8MY=rI#DZgNDG>AmtsF>cx^9Nh_$0dA*eEP_gVsh0V(iT$A>n`02;;hii>*`~sHs^4%z?26Og(|U_3HZ(G0I^`(D>o3>YVKqfsjSC0tBS1wZ;9Np#B3sg8kuq6ambXVWYfwHv)ZaNyg%5^ZtF4)|CT8VBD&bhgt@1#sFT<k!I#FV#glRaeYxgE0IsOxbWG=f;&3u>%nn1Bftw1M2f@0vv*$WC~AyB?ov5ABUy%a5QimSK9Mk<o83@gdSfjmPYGg|?}c4OlE$`f50t==9X2I76;a&w&x1X_%0_%l4B1`s&2Q73_ZKY2Ttu>r^3%77^c4VWoT1A_NchSbV#NQLR}h(YMn&JV*61YM~&8L=N2Gjbz*&YG>KB_NOItsT&S_!?`QZ~fAwL?8WibP?CTyj6#0aXep4PWI?u`m$i~n9NPaX!^pab&OS6?DT_*(w8W@4T;dok`0tuX%Ru`ob&H>Y+ye;!|x3iC7L;_O6bL$xj5f#9+(jwCMwbz{ynyk3VPrmOt`b20ja-aXYyb2-Dtf$u?(yaw)fQ;i14%j_Yv7`bJLQ*Wy5TR^pfRNvG_<rSw1kzNym&|()#4Ax;C<O7dk*tpT@D8bq;KAf1^!WTOhg~0;rI>W1xbU0opc>`*}9vw5Lc<$#iY85t9&k%?PI0=k!To6j28c1NyW|-@#d@31Kem(F$U@#<_cI{kzAU)KGkv$1Un^z{cj=!hN<jGEw?KB+-5r$s?rc4)f|^H1DJgiqHk@IEaEuoj78%`IFC=4wrws;m(8(lcLowOLWDf`N)ajS?$_u;0~dY36_P%xgy-N4)(fw)`pn;p^+D(_I?cBj_qf&Zo#t8Y}@q;fek}^XO6>^Rmk00Jb?Jmm?k%YB^{WAW!X>eonQpV%6FDAmeo0S@xrsIjw}6{sC71k#59X3Vi3nGYdL^zTv_XBAx_89IVAzfl{Wlzd_+?&M{i1Sob7!fiNyRM^v}*S=sIighZ0){RLHr!vMPTz^F<-Lv#VoNk}~(ZrxPkQ9GAGx*(|W1lP*MhKqibHKdZ<HU?y69YAZpdEU5iql>x8}Fe_rbCXfS{H=mlO6M+eb*nh0&3lcAPzjg%rf)Y0Vk`Lb9+8jdwIh6O#60>+-pB$jF3KFW<?=j_}7pHG_yFf9Pg*ai@0)Z^n&a!gq4WRn|eoRB=iw}fTbWH`{c6IefT4^y8Wz<L|v=pK;wcLci&KNa5r{4BL51B{36^u#mPzdX}OB5Cmn}hh-20hT6^)*xu!LF|<!|ekl?|&qDPBC-x#`XZ(eWuOt46Mtnt{FxmeJ@zQpobdI_i-6aG+uQBOdsYD7d3jOJ$S+51i)`O;zfFtWv!`EEz7GUCEf>u*l_2ODnQ6>VQa;P!G@Aj5?3|{eA2zGxJYFfk`Lpq8QV>day#jm0yGIe@rs<>bWP_w*QAc#N5F)cGruw8MHoUII|Or=1F^pSMP6IrS=Sq-{6RV$RM<(J3Wj^r^Yl)Ct7SRWLdF0aU6y)kaAZ0k%eO$fiiPu7+4V*jrrLofd$yHo;T_YDT7d4tuM1J|<gr?kYX`J<G(kz1Fth>akG`N+zSP^W>Q~~|8p#J0L1OS!TJY&@L3$UUvUXq(+6~!?v^|SAeD?Fpfn)g#ql->5j}D%VOD8*i>T1W;mr8|)+@~grRSc|b$Be=>S5`goA49H4xaGH`o<V~e2)N&x_y6b@jBIHc{Ag*zTPOveS1s~a9ov%IM^a0!#MWawZItO3Hza$Q?Ph}%OCN(4@JC3=F-Tx{V>>7ojNm>2G?^jpe~UYr>0u1+z5F_L3M^}F4gu}Lj|*Qcl(LUQWhPqCzc}o7LAcJd_-u*O(DE)y)(SNm@oUp+6@SinE(Pm~G-P-xoIU#i>P5OI4AZhYb<{$-oa1ANCir_t5Mws!<BZ~y6EeBh!$N4Sf{8Yh&~d*C%AvHrw8&0C6wNhvN-3f|S^vajzW)**a*L82;M~a}cgb99fXI7Nmyp-YIxCi|%nc-MV7-PXw2Z<otiz3`BrY_NF?|wEsJjcy#)9Qt%u)-}Y-2zI5w0F&!e>0Au2}9o3u2k?`5XjEjM%#mb;Cqea`MBa+$wlf<^HgmJz<Roq=vPC>O<Gg(h6zA;L<B9m{XPbQ3_FiWTzk>Neb_uR{tx}C}a~^rLMro8V>+f6J*9LtZTMIQG037Hn4{T5q-nR1MJwIELi@M9%$13+WX9@=pRW1;X>x=*?>vdz9h&B+2c@x<X+om(!HnnL~zYq8IT=uEm@+%1TJScx;(_7otr(ziGpPt!uN7(Oi%!D<J#kz9AAyHFGdY_ip^8Rn2__j#t|_5pfUftV0qz3Tk&SG&iCklN7@ltsSMqywBChyS->az2%Hv~DP@7-!fVC|b8#I_5Gg_7mH5abWAkwj?pHA(RnDP~*J7&RjS>+MTcTjQGnH=UU^F3D=n4q>L6t&VpqO@|kvzzyyb<OeL9d5ZS{G<<aa+ws7`PgP1Hxz3(yUM#>GTOyyyL`2Vi0)0{Y+c(LdIBOkRvcs(gLPGu>gCvDkvQqEmUAJbrJvt+~Al{IFqly2Dn)<YrcG%nD%@MIP{K1cPdK+BmOP5b%1$NXFESy<sG;7G;-f0H*3Udr~pCZ^|cDtFG!}To0sbpd7p2?R?r0Dm*s_eW-$zyJVno8A>@r><}8ZsA81+FRhEuu9|1|~h^x#el`67iTVDfNtW=A9aANNUATSDUxnUY)9RC%jk16TV)cru<JAB;-Vg^;b?T1Z3iE6})j?4HCmPObRxXyCu<d&0XUcMEn`b#&!aX?ZzLMf66wm+M`uAd^M#ipt;>+y`(9IIk4W^arcRsLB@h~U0<els-V+YT<$+lVc#2Jc-4f>~nkwA1MY!MP_ExJvVe71t(|l>g@{17XEZB)?g??m;k}K0U774zT<ZC}Xb31g(EpY7LxRqykzQ(_%Dfls^b#dsT0W7=|tJ;1H)q_G$)U_fw%q?WVh{ZKQRY%EWBh&-P|ZbYqgM-V2%XUW7QvNHAxXX9#3A8zADL4tDPglZ0~Nr3waP$G=&}DFh=zFR4Ki*bmK*q<&o{x#za}N}&DAU9>rmYKVp~rh+V1z_|8dt2tO(9{pZmb%5z;zG^O+yLL%em9#~}?KMn98{H;MX#ev{c6&wNSr*+L7iv#bg2F$d*bzaog^&*ert)p=NR#IuqKXi0oL2^`3MGJ*gUS!ydQW)ftvJ_?k9_aD@I@omeO)es1+PC?Z*FiSD^)stG2b^3Dl8qftT>Nq3eUirE$o@8E^K%Wbb6U!WY3a2bzBI7X9~0Q(JckdZ8Zp5zG3F?zefG0lGe>NoBrU0e#;Fk=O^{<H_@-=pT#jY#CD`<E9F4Jtpl7vxcpqxQ%wL_EqS?x1)iPJEC?NN1~9%jw;&HxQ(55)rA%5i(T`3pFuKL46RgDwyYVW$`w*a@m&8#rGuvHC+}S6NVMUG1{jM0BR18tC6<`YC_Xk=-EFF9M{A-CQ1PIy)&=pWI>Vgw*N_GjqW&qAlMA`?Xe6HEG)jQ8gv_e$dY3fS#&#A+IgdD0-&}^%>Lf=s2u5@SDE*F?Ijlyz5f3s)sN8*h9sCoW%B^AnSDw~;*KO$?8Ny;t#85LxaBQ#OAi`^A>AZqKaRb`KY96L9g9U*aCXh?}1eFQbQj-l<B>yGLsIDeyjgBe;lUM0J*VHR{23~`I!(HJSHzFlnt%*+B2$}G*h81gP3P?MQka;vgffd&H?o#9&w#EvB8bpTTEC>3Qe2c)Ny;#OlNsIN)D7jJn71L8vlTC)!Y+gw4IrBFrO%^0vM(KNB2*~0vK3U>nSK!?FV&<^+u-HJ`z!#Li1V6$!lf@Y)53-cLmwtAZ83A+&N1Zb<ti`cYYifIg!X%5R_Hi#_PBTC@=a&1)P`6a0f>vEU{3=iQ|vNfPq8XvNOp)SS~dizrxXQfWRWgX~Ys7H>kW{!!Kg6MLt^F@-tT=u9G7oC@sy(RUs>~5Y|Fc=}`+^yLC3VwC5YJOY8jYXH;IYCg>_h0+l-W4&bADeOW;VVx4MfcoH)gSzoBlJK7ZWAr$%W<H%1h_#x<s*o8hs*E+9Bj*J_W%5W_e}QzHnBC+gvkd-jt^x!$$VBN9V^=@LN-~F&Dv*mRQ3NDSG`&>+pbpP#<bm5p+a4gST$J=-~IhBXAuvb184TBjd27BafPY(L05_J=SN?=I?;;%Qwh2hGBDoj&7jSGTpPjVa@)NISayN<>es4e!1kjSBL17!y&{7TY=CZh{RFXc_mW~pr)ZB6hFSg2sEL~LChS5!5EsZ|J+W5XE9JZypIeaH8)!9+RL6N`7^T1bVDG9CYi?-wujPiTYY&Gt_onZW;kuMRQPR~!zS#f0u(txjfFs{{Pt7rD3a7OkzU-T!mz0<OD5^WHJ~VBwD2eI~c6B1E4SKv8TJ}7Cns0}Vr7P@3{y^IroyMTg*=F;$kqgO4Zwa`n)bk6fQ^Tk>2_gE$U@@`=S!@Rc-4?R1q*}YZt$<_DI4V${3)k<Mg`4p)HkX^;wC7Ebc!IAU7a5!PD5?p?L-8!2&!D77v^hk!2+@_^RTgOH8ghKH^QH$mhs9ArEDI6)_@q$BVDl?w<7AoeQmROH0KQL`U?EJc+NG{1JI!aB>9rT1u;%IguHeXjD%XzaOQDr_`Y&wAo>qx*rDv;H1G%`^^|7-QbUtybEWKJXa(dQ(3bRarj$5fWvq3sH!L9Z#LB>vTv)fShLb_Pt-tC(NZZwQOG*41?1zA8rT{)tmc^EFVtmR^S#Dxfzo)@lJCW5P*GG(e8T-31aX1mtH^KT&!tQdeb9}XvVRbdQAb6o`ut&RNaxKJtdmjQu@z-90aq3dn{4-;(WFCxR<RE?Eadv2dBKG>2&+2M0Uae6~;s&%6RDPm)-)s|b90wo~2kpBxC*-L8=Bq6)jo(rmMZZ3ar{jf!r_qO;J{)=7?IG2E{)pBe>!y;C&oT}zXuQ30OK{=W1p9VWcv4k5Jc72#p2N9<VTRX#dIA-h2F?2>WWHPrNm4rQRW*89iS$xtdo5xFK_4TI6sfZ@*c&a3o?k_4DENZ2n|80f=ny9L%sOtA}Pt0X;*%2$a)*v=xRFagI7f%?NOD}bsu$VQZP<-C8S_**v=NG9|h-AV=N&3;QHbGv(bW}jP+^3P(bu}enIP?VEaHkv3(l^x#{Q3-DXi5UJ*{87%Qvbr1HztKCr{4?~Jnnr#S6@%oTBgeCk8~Y!$;{*7Z;ZE%klHYm0I7pFFKMvM8w=E+Sah?=)C9Ujj3z%jw}q<yOtA18I#yZH*>!R&4_3+*`Z_+NfTTF)GlHG8WUKm;L77z+c#L;Z;F+E7q@C3}o@n6E=c-Iywo60b@U?ogCIk0qMEFZih_bP00Ssmwhzo-U14E;jA=XmAbj$+EA${|8d`wg5Z(8k{8g6RTB88TOb{*P<c~q<1X=hmDm7&xIE~IfW0ISXU28-G?z2lqP73MJ*06N0B*53ToWEECp5gNQXfyOnEC>eZHNRkv(5>?Y9CX;*r9Q8)*p2N>VIAxQ=z=A&hg(U<Hj-Y?<T@|)tRDhd%CK6$xr7&c-m4-tSAaRYkHGd3W*sZMA^1$0C)~%sxv+}V=jPl25bSY}I8W0iw8f2YSOr)#CJkiVn(Pxf!pil4v-y4Z>2i!#8*FYu*uVBb`BE(GL*`>FUO9ep36;E`7YH2{XE4k?bqs-yQ_Lf1SKuv*IO^V<D0JBbo19}-0=zD%qLJLxv@VA1q)nZ~+Sc2!?jbXb*N};9jrXa#&f2rOq_a$<|>`~C~Z9$b?I~CP|Q>)PyU6IXJ+Pie2_J;}PALP!H?l2*3Chn%AU%)SnIdNTO*or|z($9VEwc7G(b!;1g-NeRiB7sSu+AA)klyC)|oLoZ6fKascCA>zF)q`;oiJ+OTUVF{#JY?L%giJ!j!ynvqjWbZv31$XkQbxWW$eyOF!@fI66bqR*$Xg#uWR-}!ENN@s(mIAL3gs~vv`j-qZ*o;<eF0zs5xI?21gGg161@*6O~{{lV2Wan{?NHsc&q)qyL@FDqb=}7BR*_{goFXf*4EI5P(SDUD234+LL0UA7le@&BOPlDaAoJ+9o1>M+Eo80H9NXl=z~bRkuDy)p={FJ3<yneE->Z(JHnC)^3%*K_zqO$)Rd=t-Vos>tixtp6C+h-(U7{^GDR(SU~A4ErPETU{_cTh3~N*pZqh375A>0m>ciG^kv>lissuHQ1h*gq3j`8MrL18rag3JeS5o-!zKNi7byQF}WMv8iC7OZ_0vrpH4M6}k>Qv)q5+m&#<c|AehLxO1A^M(j!X+tL40U1mXo@fX1a_UBJdw#KpeeHM)gbChycY=XhT;4@&aVDu?`Pk;KKq=eJ1?p5@#jOJCm#?=2SH5ld)3d304M65#nBcf#dNN_XL?#m&Fddu71aH)v&3~_)>6Q0KnLHUYPbYb&Ih6kZ}Y0DCfX+@iB2v*@f7W%6l$Y8x8tChArc1et18!K5_(sc5cCacLoe?HzHkxg{9x0@jV$H^BjB@zWPxO)H@DZ?1vmiUd%~9m-i%lh!(U&r=IC>S?4T+|Zc=|JT*{1;y)7u+4OCleA!th23t|$0MZZj{5{l8gwBd#I<dUH+$hHZ&ohK>)^rUQ%yTKZT#JtouOhE3?bj_Ev;Woti(wERi4Vwnj-_TnD$Q|B+F5K~lk##%=@oz%}LToNc>+8h}+uc=X#}q~e0=ncUDs{Gx$MqWRGEZ0cAaU)Xxt|_JP~DAjYT7VR88?oo5)rH05Y)*hrnG~=<J1USF&wM1gBaDpBdd#2gNGmKd_q_cJmEJ9Z!kk?eD|ULv1qZmP${NOpo}X70KMRx4gRm$@EUXd!6ZF;lc;R6QDnLrm~u~bS5;jB+LoRD1%DF$Y*dV#`la&Wos9!6+g!kFu}~)#h8{T85bz%u6<IMj<yGZOqGj=~LvST?-D<!h0{e4eJ9(N~k&l9G$RSaAo*cy8iRyw56HM=8C)#W$t0m}l$IhciBtW!bi8t>D6gcX5PW=aa4xjlz38oFVO1#4J!MeXsP6CfSYP4mO)o_dDc*=_a9rcn+T?XX9pN#|TRqq7xk%KcvJBg?765ImY&GTqW3KR^AfPO9~0QEex<w5y;R7LyQel~yRY5dVn@K>238<D|=E>hwvt(o=tU`0J6fwpqC-jhj$!J{<C0behCPTTwKso^v)w#6g)c`vhj16~5MV}wy2ETe)vlIF?Xz8IFmmGgYUy(YLNOl8GOMDj6-sfA#c6%5#!Mb}(v&<b}oWeC9kt|3V-x#}Rcu$r4ibVQ;bo7Gh(AzrRi+O>{p1J^W5mRuFfo9eY>^<xE1&3BLLaPwT=anFt2a)8WEB_aj~EWYk`cLTwpt{S5ti(4=nQ|RV9g4&-7_N}d5X%>%n7iJU0X-zm0rXj#*pNg2m9{|0aOTQRb)g;r<#-KX<S~-&Oq0_`3&EJ%qmMfi)V)(LmVzJ<1s+J&&cViAOmb@2187tOp&06Qaje=rRodi3@CzLABk6+5iZgH5Egf$O5{@JS~B>|?$OQH=}5n~l31Qf?MtSmR-)fBIik~-XQ+4PtumC87|#|E>Dw9A3*(i)pxzX&aah|3Lc*{!&}g;U8Zw}N4U)EDwk2HG7}MnL|>JfoA0T_*$pL!sLwa;<^RPx4!>)-cVF$4au|!=v-V5VVA5F5+?d2xj9MvK|JeX1s>#WgRc7OkWN{dV84k<uI30I;&OrmX|EPhJb&-_LAp)MV=nC9+}eKEl)9(GD)tXBxTQGI)D36lzKFSt%UJ6Zr(J(nrqWW0z8#@R)0tlF={J{fT1b&=NBBx9M-!?i-Y8DDbd6w;WQn_TMPvPD_g+h0?zbA0dzA9poIl8HB%IpzH%=C4R|ECS=D^!_D@hz+XcoWIvKa|w&un>cVb=HaO3VM%w+Bfqo@mZHQXii5BT9yK*9nej3vB3S5?wv(uWEQO6ctxz<s<!Zwn*!j1E;7+P&Lk)6DwIlb={&*y~c=O~qh~esEa9UpdVm(!s`Y#DlWX>Q@dH@DQ-lj)+wmO$Gv-`;e9_{J$Cv>3LTyi$aja6PYV;ijl>oHoeaYlQ7KxDOVI>G_+`pPsq_aExrErN-nw2Ygv6SnyFrj$4W|Jy@?>Ogu=Y4JKC6GTbtU8S!31I&+Xg&Pq=ybNzBXRs8L!CP_j?3E=3uVINe*1il@A)2{rf3l-v-Z#dhUrsGe8KAb|A4@E?L_Owdr$-OG|J9_~*#kKkraHrsDVRd*c;vcSitU%%2*$M82z;~369_1cy-X>-@FFzpRzTD61Oq!_`160d2O0;6AIWi(Q?P&OjAf~n|(8R2}idvN#wQqLG1xn}TNwjSy*ike?-LpWuMI?)aj(%d^2&+sQbw0|_R(R>*H>E3cEAs_-7dv?0XN~v)|Sh??5Kav<pSbZdn7-1mmXo_{37(B{|jF5;j3krdR70i5RXb#cZEdq(wHW59@<><47bGXig;GCVXMf+gQMhq}`$f(*U(<X0QX-M<)QqJ8*(OSNtm62fH?WzH}o*yk|{5>T1$-emuEj>jocr7jE5fEYf4bbbza9Q^Kd*h{0xg7YKta3Z(`lrX$;bQD~p#W@c^OUi?(Y7pyF)4@K7nz0F*MJ$eKjtKi%n<xF2f)iwy)}iaXaUbHDf%2rahA;l(PFD0BQ_wi4gn|nqcO`aQ?O{xv;IqF(f*9kNUs{#x|fepzfSOQRrR|=4r>jtN19zbXgIBvEBQt(b<(p#3w9}`yDlny%AgTgB5opupr5Y&&EE<Gh%2Ne3Dg&g<(DEx{K$)*`bSA!iCO)F<MU=j$^f!ruZM9e4?+MxF`P@6o9CEG<q=V|Q4tCgtEJ5gqNxovJ|l{b0cJiXENGR_)tM3FmM4`(m}%VMc`&0QtA!wP13NMm?#dAlKyOU)DSYTba#k9_F>0pKn+mEJF87Gh+Mo$R;hB;mcW4TpVm*f>7;)rNKX@19(vYp8FiAk!nHP!_iA(>6)f1LxIgfRcLUNLil~NMNgibXMosW%ABSz?G>N^QdClJ<kxErdA*<Zy(KZh|(G&dD%11gJsq+4J$z#eq&qUBF0GfhI3C<*PNRewYiaaur8CC~>FT^RQO!n5ys3^%kUB&=j-^JkEpY869cY;VKk&;9s&o+SrrXnE0}-&(YfPBp?HjI1nyAM=%HojC*}Y+;0`!Jzr-0MwkuAGgl|8pFW@@!VARRZsCMl?l_*@CpBN&3fmDDO}7kI9x0LQNw;gZ+$kR^!c~ubtGbW%ESoy(e@7qq5$Bn!<S(&mb$`-tP8-P>hc8Uia`a#Ikj>-qN`Ut1^dNf(e0F);!#^u`;ke&2dd+5@o9v0f4(zRbV<Z`>`W*v_9qWrywz|5L4&1~0{L_O5WXO_?tLy+m#$H;UJB~pmEU(HZ>|Ri2BuI^7aQE!H)%&5J@^=dhzjAHc(@wfgaU^)7^$z6&J%yjw;oJ8o-(v47~1`>L{KC%<RHSqD*6OCRhh62pl~X5=A=fRP3KD3-q%kGHS1LeMb6Q%$-NvTDb)VMFKAGDD3eFOC7G)NBXp(!sE`J98fU%eKqrKKNBv3N?!Zx&@RpE-#d{@)c8&pL%uF6M&vwR&*4lyDI8sT}f`)BOUTe!^AfqCwiw4M<RVxUN^#Kh_&48GwU9QeX71FVDM+}qF28H<I#F(Q@`&K%^Xi|y0R_q7KWk|wq)bF>ffwF=^l+xAblEkBpF;2n(vJQKRP(oVj9c0VcmH<j|x^0tyxov42#>XJp<5s=e_fkf5`VXqedJiM*$}OH7B*qcPy%T*uE$=&|Otz_}Z15M+&#yG%Y0Wl05pXrDx8MhbAfP+&`&EMrx2?jHc(}()gVCm!UqN?@?6VaIIrr~+-BhLtPRk#1CF{anfe)Z!m#ZVsaaQ>_5PFC3I=JdD(Uh&~LkFfo=4n=;0@maG&NomY+q(X}bLlNzBjD^kIj<B<K!Z4^XzIDhlad7~>=+K1Eup2^`)v=BKNiTE23ZZ}mD43xyccR*4#-%W_PaxEQL4|fpeA94n7?nXO7-{%E2ZbO`Sor9Ng2q2+5~|n-&0M1yYyO6h=fv4?=TlvzQf<=G8`pr+Li2HB!gGbeIFb@3v>TDukc^H5M*$thKu)=h2@bhZ7GenGT%uq1!QfgR3*cjv1itD0H&(_{((<fk-Bslj7dF^Ga%ak=sIyEv|bpGp}-k%OWYV(G!9aQT4tTkZqSIGh=iN0SCh{J0h8QIm{VjzmK0d<oI2JF;Mlm;cQvRr9{M?P`N#_g8oUncAB)5sPZCf7Ow9lclK;}#vj+Yj84j&-Mlf)$Zy7@^OJ>T-2I;lV<BZURK9M`?+&SHmS^ck#lfd62kn_U@UKR=!smXun*S(XXmFJ}^O`q?6w1B;RH}4hs2U;M`zG<mYfSYW&Fye^4mr#QHb*d$T=FPh<U73vlGyVlE5i|^KFUbS5dTn$j$+XO1OP_KUnf;8@<Y`v+Z;_^Bl7bCcK>1WRpzg?j0Tz_*6<X;oKI>uPWdG$24{!I-RIQano9azb`&-$oB!c_nG>RF?H}y@Z@NAdoM@5@pVZA6pdjL1qu9Gk{gsN~ZrA7g5i^?#->Z@R-d3I)WbBCXKp?=u&;Zc3`TMRFEVPFmmH_Pd9YFVx{t;NQPQL<F4Ud%oQp0`HqrZXm6)&uLU(C$hMRJJOKoGzJ6d+<K>oy|^8!`xPfP>kuH98po(5wfhf7pdqkSn4^S?hL`#C}zcA-7|hz#&wpstbr7Sj(ghTF^)F;avV@+aGcEm4B_Bq?yqu^xabMV=`EpblgIeq+`_%jCVoNhrdMbI{0bWQ?JzkwvznZ6w><Kxp~H)l@f0?vg8NOEP&da6V0&J<&8a!!hsnNC7;aL^XHpgXvK39p`=Vz_(H7i5dE#}1#o(QnX<511(gWq4E~}&*?`E=WHR6}7RsK*t)^)8>;k2^d#8b9?gnt*{oTW-8Ghb{oy92|q7tR$oN_+Z{ILpL5>CG1gU7n?^a&30^)U2;OOS4oTy?<~C&Xm6KvV+67vY~MYuTW5V)dD;F!VmqOIFEt@3DSh$QFKygSmgKkqL8&tDEWPY?a5FVnlEXf{6rB&CC;K3lJ1TmTHI3I|5pP{=&v#Ceiiv5s$a7@S9AnvgUzPex;@pU^m^aUH$hE~1I>dasqvq4w%gb6m#Du&5r?^0x9s}`xDnA8R{5gx^wuPQz#+IV6SD&lrHrO=aJCu7j1_I)Ot>$HSraiQi~TlZ4F7O!cD`0JGPBC^C5bJkWV-BfMw8V*{3<a)C5NhJite*+v7SVu&DzU8v$_DHfyYhl^pWu6AdLx)3LO14q}$-0{c?+;4Bm_K0;BC2Z<rIOL1RfTzo=>xsmqw|@nO$z<MF0kWMf}f^XO$(_JRZHl>f3N-;tniX5bKyeNJTc_K2;HdL%S^O?4(#Va)c0*nQVrk<7j&R?6&Uwo`vA8(-3n<+ToR^FSAy7?MQZ{aq-@-mUtYF$FxIp?1DK{I#Nhep<EK#s>YTY^{(e7f_;EFyuA<n)#aPB^*f>r%&$I1QH3~X_)SI&>RUMEJDuUsza@8F_S^EiH_J{W#Nj%#fE{xq)1d#`y$#pb{x1LQI+P+<Fr8SyM%0F5R0d0DG_Vd-RERdQo1^x+cxao46MedRrCE=?&M};xDv|A$!OQ9#|BQU^9~QKu??K^f^fsAOT-}D?fw@vca+Sj?!uQ>EBSB$iwTyA0QY?_(+|V&cP|MU<EV4Y*5A68wjP$P@NjKRch-Ou#A7_CIe5nVKRBE?2(iFem;f?e){P4p)FpzD%FHmtgyoKJ%IEX`Dsk;(Xz1w0#g{z6fNvB~1Zsb$8%0i-X#lK*K&3(H3J4lG!LfZ0A&$0fW(miZHD+2uz&TOiECnPu6HCjuBA$#-F{{G5)<NFBS9rRV6#J-+4!F-yb`CSZ=!$6$M;1i&oHv0s4)hL~eEi6h>hht9{3B)xdNiX${5!q5j9VFUvT0?MnI94Inn4j<DK^g4<M9#?sZU7aL#d(*W!fAdG%syqnXfL^8XyZ^txxrZ`H<OR$JR?p8EF$fB!TcELFa;pCPL1!V+IeLxE>E24-kVWxl+7fNb8dQ%!|RDuLp<AI~15p;2#Qer62p8;jg-4rH`<8bI11S9j-a%KMi<{5Lm1o2{?6=Lyq!%(5}JuDsFtx>H&e7reL*CCSvh4WDpL`To{qYOfSVH_PM-&Xz`H>D)T=kQ?jf>BK1(crl7RRfNkw4kv`D>@J~AMcw8cmfHsR4Y9PU+@J41ekyU3;gJ3DU*^+R5J@VZt<?@*WR64eSiD<;g5*dHR01O<dmSzxwS}|<*&TY0C=rDF;RHeH~F&Grb4=Dk`#f;XcrUe7=NV?DVFXQ6cvHN3t<@xGKFViQ;qY6;6>Dg&&*JyFbdNH{+N^@-&m9&q?xcel3B?thqjQwv=d`6*$raDi(YLpS5mKjA4GOcb!SyiSIn#yUUNUWi}K&XrMAUzPn{A&-xDTu7Ku_q*3rdPOJsyM=nd*ApI(Wvo|e*q~ohr_Wk)U_&<ei77s#DL;*B?zGr%I}7ix)_0mcVXt<Nh`Urm8d1(RI^&LM(5aIC0<2;nWpMxuFeP@Dq2Q46R!5`JFTe&rb?a+dr)pE=_$7`@y)3~IFb45S){)AP)ug86FeWh{ff1jbf&Yyk};@9w#z9b0X#SSz_*uGbf)6uI`nYSDX|=e7-~o5)CKv%CXBMuhNN2Nj8B27D6)M64lJzCDEA$3Yd^`Y?nRs}&2fA7Y6CBRY?nN0?C$T>CT&Sy==)(sb^sihl7(}ZR`7qBJ7DznWH03SUC9A-QBRsC%<gAbmblI-n%@U)no2)Ql8lvIMfiB^#v8S6NnVM6>++}9*8j+^+!u>AF9?XJQ2F@>&w|2)0r7_78Jy&^zikMD1Nj29J!+Gck8$(a;j%{1XbmrJ-#-jjTDQb_%116*90Sdr_^nl@h-+ZM0w`LrF2bi!F#<aV*6bO*HMYVpsxUC$giJN6*--+{X{!zpaVss?<0kGSb0@PrYAO1GhKBMlXdFX}$QKGt8&z_Fc*}w0G~}%_13;(zNceFmG<h-dN^&gMKd)Zx^$u#`U5QwQxuAbrs4dva`9E-ogEoC%5tV<nDm!GtR2-m$^GQ7SsYdJy*Eb(i1I;qqKDNzCJ)QLVnQ^pzHK6Y_$VzgJBF8A8;^&QG4zxLdlFITFm@QIKnLb_gh)~8Ll<x}M^)kq)MXf2<#a^kBH#3<DZvI9jYUJmbg~gAS==c(Phou}saqmQx0a%^8Q{b^+nxWvh5z^C`!R8{|L8-_bLPfg(tQkwI#Xqkgp1{Tcr&xyCNMQy@0`c^RN*KvE@q_?~=vKdX-Z+wk;qlPl6$*pN2NFgA`pgsxWghw)$X<`}VzDZ+=7&{<u?+@<EFuzPx)mn$%Q?T^94qYcX?v2FEPq5F!vyEWr~y_AlT}>1A|>75#6tox>k<1Kfaf|8y?Nq_fJh>_OC3+EsA!OE>)~P%xTzPC`?$MzTi$U;XZ<~!1!~zc%>{uc2(O4-t1=M|&~?=G-6jw!+Cb7!Mv=UPMb#}L8QS7{f_)aw007LG7Y7#I8)GTrfw5UgoA5gqVb>HaGGj<dL7Ge&x7dB*Y(}!Aw!!BqZQ3U$cfRFp{3sf^xLHv_WWj9WGY?~^1{m*tWt`7K|4LqJ)4j6{ObrPEo8`LF;*>Xg2N#{!2%Ug~*hf~mc8Xfc8Vk!{b)wc9ycB*HIwP)bBvQeWGiBF5c5?(`Qk7G#th|bNnJ__q-q7aXM9nK1NP*L#x?i<}0wV4DZ;CllJN;yL7=coJ64CQ@Ufp>5ds*@hVE!FSUdyrC6hEGCp$76m=C1QxWm-}W>_Wba&6}bDF_L#bj;v#rX`6mKdaU4VA+@uE40gnZ)yn=zH{HvAPrzPYL&xr<TzsA&l!0T(P@(`M75T_nG7&;53Sf#JsHkie&;%=lgUII!g$NUY18SR?UR5K`XnUL%|FJi&1<-*BH?4{X4_L_NZ%Rmr4Lrs3X;;*{o~uN{)6bHQqkw^iNoYJ;2vYFFm=*;)-QQajLn4=CvVRl^B{`ll7f^%E2aD<4kObOEtKu!jHO<blzn`vW?<3g{bx_p~cjfJfLPT=>Q;iBOMA-4kxXFFlifN-weLPup&-2^Z@`P<pQ$!y&A!2FX+^xoXz99PrK-0!a#@S7eEu1o3Fo;~0Lm2?NI=83GqX@Y>T+C^;%{k}=AwAg?(rKWY`P>y+9&tdsqZJMGUa-@KOwm@Br9r^P8-62q`yGxGHGG2cHMM)%?Xi73ir##xCE0qnQ*U211)96;Drw+m{j-tuZ)51(2rE^Bj?bBalmVst0veHg8b9!GYC04{6&`9R8;*f~49bZL=U4NiY*1!MtKKDXN!xYmKSyA$>yO<Rmh+Y}rIb?2AvYT_DChl##o;}Z)1LvR0jL2DVY9BU(~o9JluTF|L*j{ui;o!V-mTBdt{dwVt$T}z=^|mMTx+ooYDI4r>c1&9UGVHDntZ?r!H7V-IgHH5n;H72do6xsg#M}KdzkW6HiFOEA|ko-I-N@Ag2-19iQ`qqJe6k4HuaXuBa)oxx?&1OHJp#N@mxetW@hBMh#%}C`V>KsZ%D<`iJBIumebv2R)(4&2}_DtLRgpqCPGaUQ3P^dL2L?<(2&V6$k+lMKBY`VxW<MFaDZ||j2|QuGE*k1z%fw9BXeo2OtgSuE|aYoO(r2qEMQ8a5v_p8jqtE6>w+REvZ9usi<DSXlAuV6?&)hp>~l5U#~zl_Y<GDB9tCuG(XGJ1q>+$a4-DgUQ?A7;CCQ?DJ4t9Dr|EY8?eRh+07#L9gv4=jAa9g6@v1R&6O-n_nb#-NE>QY$Lc;arug-NPrO90c35pR17G`>(60r*=I3X4+=^q_CHhf$fBgU?agN&iDXaNt5Tj#H^N>*`bW$$#qJMC<T`G2>6vD0De%bMZ3hOC|I$`(%4{w9qC1BMJ4DjN-ied1?on@z_DNB5MB4GW5P+PUv4cW+&Peq6IVEDrGJZ<w7BWBU`n*Qd<HAEQ)ID$lvM&0j3(??$o8y7t^IP$tub@7F%*O_Sq_9Bf4@dclogFey>`_^^OFI509aXmI#g;6kC6m3gjVrZcTBv#bHpSe4}%WHSxFVYari^YzuN)vq0LSo4}zS53w<R`r^fqRj|KNJ>gX;G)?8v6h*d<fzz?932`N{O;_Wa&2T_WLz%ij|~Mlx|1XC?xw18T!VnIOe&Rv<w}9<8j4>w5(4wVXsAa67>!N^gmx|ysc4XRK30eZQZqzG4R5CltCW7L{diMTqQ<4+gcbfT-~dwaKnUJz!Se-yeF8-x1K;N^Kk!r?_&a>=EBAb0gAVk+tvV281W&@l<jw$6?%dQhC(xkxH5EaEZ3p>xor4;6qehVWEBNrWda!!?%nh9#bPp5gkQ{5}?%jj%Raj)$$S~l_3116G>M(%Yjwl0k2KabBVEAA_6bBjB$%eu{7AzUB$NsFJm|54h)9Gw?I-SlXQUqB#eT_^kD4azFpD&p&!na`FS`r{-j(jpQDOrB9<dYT_1{9+h83q?gCKC-}&4O(xq%0wd7NnFC2$2+%0t`G56~&Sd7!}_bKcEP)iwuaAG#fmSBqbs*GCo}Klb1-^On`VuUrj_RA!$OQrBP5Z<A@Py@pLjJ4~AMofC%9M0#m`M*w852$%bdsC<I`XM5EZq!SRtWRv=)}p#a4OhYII3YEWFfVna&wfUyZSh*_B{Ba|T-aY8&0<8WBUi^Ssb<dl&cB0&?AT5A%VPM38$jFJFjCmuYUWE6G4rV7nW2s=$IKc5IekzJj$>aXjwX7y5@Dtj_a<`lQB%^jD^!<#+!(&ekU*R%T{Ul)h+YWpV2Q~hn2E<LLi@2*wpx(8K-$6Uhd={{ew_BWahSdPOg_uDZ8Mb@0r!rb>qlN}%o#5Qt{SfrGTjs&`x$x0$3Q73{*B!~nhqLM`??c`*dMu3RdWdldX<s?EQEZLRuKpA6<akE*;u+QE01;f+}TLnZim>u5vGv;Q{Enjr7cN-Ybhz~S!Kzhd|Z1ON-nPemjn9e29Xrhu_fW)JM@4a)`rbFbR7BHGf(Lqts9B*5ON>LO=QIt~5|CK|1?m0u)`cGAv&D(G)<#ycA_xqnd=z8J8|99Fd-lv@93mvyQg!~TmKef``rSe~^oa6S|Z3SKTw`x15&AU&lmyTas<2cVDSCwlA+nsv;XUh4$g;4)J@A6x9zxwJWA<mm`w;<jscL*1PXj%heX~l1U<K4eaLC2NvgI+zj&d=4;r>gn%o1&a9^{LO4_Jgir1*>1T6|~;J+N$b@t^K|8u3l@!4J!`Fuk&lKu{SsD-B*6=KwLM-Zx()UIGWWYgs<vb@%wFsm9jhZ^uVyPQroU+gqbQ^12qqFv17-o3E%hsL)Mav$g*?AiHsPVAQoalm=l=PrVyJ7NRTL)fZfW@upLzGXWm_?4!V2A4_3{rp|j<5&@xLfbY^hZy#OU8%mYS;1`R2Ir~(cbW5<F8qBW>Qx)*N%AV2`4KmZgLl!yfKfG`xv!Z6A6el!8cj|mb)ieko~K@^#yNQOrcWRL<35W|2Fln^xl>G+DiOrk63ro+E%9&&$XOEfG`G57+2B!h+=dOQ9lfck0ArH!n?x5w`;534mPP3B3$N%ox5Y2Zgcey+v|-;?MfJ*piz9Ze&;LvYhf);4ru7HiHA)J)Nu$VVdz`cgz{-;9VcTZ@iQxq?Nc(l76RIyYo_2V1rRn|JgL$zDAJDTWE-_Xb|sS0oSUggu$r8h-2c7zs;Ux%-^7b`7uF!HUcL(PL{bQQ1RerPBmfiPu}FuGD#n9H$3J1mm}RF~pUfZelJ8C(F;GQ<i(~w(&oZkJkbEE!X^JFNCJvI5QDwilO42g~*_9iO%`xk=JQu3#kr81?}1a=ErW>K{?@lX)m~;mPW6x3SrU_=02pbe8$U9u#Jb(w8-oy#pY;}3ca0oOK-1-=-D+UUIAb*wT;TH!=B;kJyEM>6DbpeajX<}t9^DBxopLPe$oEegmUNAB2z~#M?;uU_IRt~M^n$Aw;VKJj-{v1nYp~p40^KrGrrBzze%cqu>n<NXe^j|4I{+ETx81YVkf*999LI$JhQ*Cg4yc3)%6^z>R+*)lBr;w9I9?r{~)J)DyU!WK_4-O`oa(U#7lyu6@aLw{qBKoM6${?oPwTjppV3y_?QVAQ2iePRLX*ISAIaGn(x+$3<|6AWutqTBCuwz+}|lj<M`E@>h;jW0BqNs3W;f(+-DwE<KNOsBzDBkwGw01A43uxVxT+ksVOoiQjKEc7Z(ORI(O;GRcMg!2b{$gfYpC?pf?}$xK9BhORMNiJLfS;3QfBODpWWMtHz~tNMeh_x404cLYOf1Q#N{0tI~iIeh^s>be<n$<2m*cc1<PMDgQVM4{1UV{JRLXK~TYsKfdz}F7<6GWN4b;aDl+Yfg0UeU$YKnjmz2p5DCtZB<NLDX3xsh38@@oHVKXc&Wq*sh<`S&l2F?#JVZmFd`lJ<Df7=p_<2#=WCSRm=6jH%9s-Zv*hrytEoEpVr4qs@`S5tVURh$jOL7x%Gzos7PUb&;a2#A^a|{i9h5`Sg2kYtz(ksc^uPrTVQh}H>WA;#?BvH#*b_R4kuAZZJu^hM2m_D=7DQm0Chm3`S-3k%+3p<&|(AaVR<&hu1Cn{~0C<Oq|uk!Sz$5zG>A|zzO#I|LZVXRW}+n|MkxT#{PhqgiBqD8dYa##x`fKE-uTA(BqMhGxOL!Gxm7T?smWs*P{2KSjTqVGkq8D}Pqw)1}M+{hW!jAWQFboNa3fAFmiRARJRVaTTmk=xx}4uoFDPV*HKTh4sqRHZ=rH<v5I(HP8QuW7tUfc?5*zz;q*?f@eLW`Kl-Let3rgn0EDgZ(;&fhi^I@0t7kfE%C^Ma0x)$%vtw?$lteEhaMAoWoUXy;J|W1yxn+BU}8@5MKmVph<kZMF7qx5Ym_dI}&IdZhG%K5Y{*Zwmcqhn2KS%Nb*thghK{WSKz|ud=oqj5j61R{>b#NIDmVlz}M7XL~E~-^&aR@b)}qc-4twMQ*!_Q81(KIFDJhgy%2BxC{g&0!n0{CY)lSIN2Q|g3URY;4&AgEi?HS<UZa<-_Fz*H7kXW`iBAqv7b%50CQXEScrKSiQF4FgJPDN~aTb^d-gdzRAVMo@g&|UQl)_{);X(6LF$$BD;qw_lSmn;o99HMB;D<`y&ubXETDCx77G@k6<bT*_tE|&qq@I|WU<|zcoI@gNKR=%u{;@!3K&uzq?Q4(FN`Zd@-222{89|61x4Ku{dC8aeE2`Y$?Fk2HH2BIK8!7Fty${P!8E1&rbA!rCoW=0*nPPW~QP)s%A$>fLoy<wY>XkXCS>O3#E8hCmT0>~&A6C7#UIK3k<rce#nqEk<U@#(nknN4F>(2}>CDJyCzZdy`%po&dN~R6`l}HJ7@lyM*?AZcTUa#v|HGBh|h~M8h{hJG^+h}BGS#+mVP`R*?8S}?zmEsJJy3|RhJKm+#f}9YrZfP1b!Rsl70|qVC_{-8d?W_^r|C*`_93r?P`WyRAfOY*JX6J4l<)}F6&~TfI4Y<B{dc{MacxQc1M75h`0lY*cQK{3V4=u>s0LXJT&u4OkgZQngEQ|j)IiTgfAi9vVrt&Z#cyO^45z9Yd&Zf3;yBuey|6tVQDC22?d!IBeotK17aY>l-Eqj6ulIz8y6OP<dZ7K@Z5>!~t7VQm@gb?$n&m;vgvDdnc7>)c~g5Of!I<EH6aQ6;z70uf9>JTbuZ(beA)Z~*F%ajJlAh|7rjsiXy`(t{Z;C&i!ry6Q<W|S?Th@1Z3SR#k7h3?1)3vc7B?QJp5X0V!zN9wZt<uq^lD~;>xKXg#hfZim>)p0wldV?KDO4S5@0_X!YQ97qF%1jd!W<h70tP`lACNNHoK7XSKDg*xfLBEVwBHFz6Ul`S+|J>YvgCfNvilS7%a7N?j_^B*={Y=A{#clIheqc+`*<*3LspUvq#RVqbGJ_b`Puah6zs`~>+1O*>Y)L+5#43r~_Y58l-!dxmMLGKq<krx9%qo=?B$7!AK56C3N~b9}Ha3{j77Ai0CH}4a*#cb%{31WB$MTY7{#?QjnfmZ#?_wFFEt8f!4emf0C`y<5HMp>Tgv&hupMR)PMLZ2TbhT)Hip$GKg)=RBPi1*H?$zB@)CB?IP#F(>-1(fvlAcE_CBwK4FLflMaOCnXiF@mC=iU4RR?e8(ynLp_L4v4uG!Q4@2LF&5jP7*9rM!Ci%l^t&IBwb^0gd+BN~N7^xo?e)*_laX=#bUL4y5BW%ULmG;lAcjzI_=6E#MGxb9oF5%KdNSJcmoEs{u0uD|kuD)+JVrGAWgju^S40F=rBTXeuNrE_TTP<ulheL%0abCdc5MmKkdest2Z0Z(5`*%d31*Gm1ff&_kn^mCG;!POqy7X+;@5bHhcB@{+WQurag6;A%KT5<Hw`1m94lwFCpQK{-|~f-VX?VTGmWWmKCdb=HR!z)YtZIrh89u2OU}X&V^GLKFhy8vKcMM{fd+t5pDrjZ%m=F<6M5dAbGr|Mj?PD9b<%4JH|NAOw4jxl)(k&Stzdw04QfK3cZSm???F7<7COlss16@ZRKeulwVHWM4=DrEvvETx}-kWKPxUt5ncIUx*jUhC@WkEN~z!C^AL{b1N=Jf9c#D;As@BXIza`O-IAjB8ZjiI7Bfq-Ig12y8Lk<^X%UWd7`vMv9`s()Sd8I#TRBU0CD*L$>i{d|5P5`R0L8(s$J!Nn}RzF|ISF$F=`e1k=R32i^Uj9uc98NL)n<D)K=JS?c%)J+r+0ipg<_$mAi8r`=N_R5>1*GpnK(y0CiA$*?t67a%XR5C&U~6-!XG4m54b18u?Q)sQT!xe7=^{Jcc4YRr++#jwo-@3rds>O$;h`CNR0cWpv<r1yH?gGzMJJV&7z4_y<VM(RJV0<vzTGo&3NH73PTpBEi)SCr&y9MGM%M6o)`q8-gorB+yp4npQtW6E;Np17t{b-<a1umVpmh20p;)3)xH|t+*;b+!at42J(e7cuNeqS-FCOVE&JKZQ3Z04AN&B>WN`y+)Y6)lLhHkS<D6X^q+^i)1qm-?vspH(#=eB8gX_ZXr~@mPqd7(1^^toOTH1#Gu24HA#r$@$;AEj4^HOJw)WKW0ZJQ)+;{ax4RaNnR|IGq(JuB2U$Rypxt5p==kh76!+{^9nn#tdQMY0{kuVc4X^TY=aJJpdkEi8<p*qE)p7j-cOvK?HphB|81Z=)lXz$VpR*SpK{9$Opgx+o2Z;6_VY3i#dLuhC3P}14w6F0FF(s@}TU$QKqg$RRZv&}F)JY-wRttf9>-crm!9i-NHGlf^q@uz9FAx(eiD6esB_n5~y1Q`SGROp(a6ovc*v$KeB={-~yQ-E<=4<5TNKV#chYNFpruawjP4VJTAEr{i+CDvdFC5HYBUaDZprLsK^X0Gy2*~t_3iXsBN*j)YGPAqG2jfNTt=z_Xl1p&w3&$(A^1)h{+bxT8^Go8vDaF+;d)$xSfnlxCOn#bo;dqf(wv+?zp@!8ZShhHIcEI{S+;jSN<qrx2`ReLNmhOwk9u~&{lK$f-+Z6FXMOzWr4C9Zbj=0mZcP7U6&rj*{Ra(!Bju!cNM{S_ggvbLJZiI&PRnW2|<mKhR}UQ^LWCXaxdRF<dgvQ&UYOH>Kpm9v7TT3K%&MZiI=VQcT>vSH6rVjOE<O+{~}NLAk^@lng)`_J907(m~O5_Y3Iwand!MhaG}t1DMk$)%R@s@lCb;bUx#<-LCksxj(MKc<I5+xlZo^$S#$hIr}$j%+TK7KkXv1j2-gBzss04G`A`Q%Ng(_g9>}(d7}!o?omn)o<@297AyZiVKy=!V2ssf#4$)fV+*%=0b>|pgY%LomU*S`$<Se&-%#4fJgjb3_#dn0pKjcGcj@<=53+kYevWAB7$4v_`+yIq?{AR=D4cZ7W-|GglEjkbRy>+7nyql^}@<CoMFENOihpGN%>=KxPP)hvZ<{MS9x2z7>xf(>BY#u=(?cxU~kFEf|3#(%8DL>Mjf=?&8^Vhpbnpj+GuwQu*!#&4c)DH5aeQ>+@k41-i!q}r=@g{%OpOI5CuX?Y1e7nT01N(bYbo>+(D&0Sh#NZ$Bu!%e)NlTFF0)AuG{QY@#+Aa!^bPWVwQ~?*7Yr4hI=V+yFUylhUg5Oo-g<X;4uDZYI#CD*i=u&KkFpW_6G$kfUTEVfiO%#{cUk-;;~P&dvINpoSOJ5vqJ761@N5^;d0w_8Y~TQrc_*wDH{kQ{K;7%4S_TC*s3}9ic`-Zyc{uZ^0{qHUK-<+PiRIl?{*ppz7Vd}UB<1|L`utgyO5ouhfP!?i8&P*X$^0$?YcE(6bqBYcfZD{Iwsysv3lA%UK6Ko*Z!fqMYA3>F>H{T{tmk!B8HN4R|Fdx``uHLsAMFvhP+3&{!Ycj0RD^}gozf8d(XHhyLJbw7K{54TFqc(bENGvJr)rQrW@K;kaKYIdn$Zcs1vF%&Z3ek?$rT_Sdc}pgiM66BCD;=KDDoyrcY8~YpqWcWTED?9S;FK7s_-fQd1we>j4lTuW0>Vhudt)ckIbLcEJlb5W~nR&YpeM6>;niK*TZJHmESr3M&kjIpA}lkK5(gL2YcqVQ_MeN=vq<Uk`%<&@IMl_+PH!6~|B)@>-2Aj5Kf<+_VAT2-t1=IQ+M*=-jIQhvQlbzrBEt<ELyIh&cw3(=L!ZOhTu5Q11kErUKxJg;4Z`vDip+Oxn4Wn&lbvV1*1Ry>Bq)_}x1fZ&BJSmA&}A!TaTE1?;8wbj^iH3aTQId`4l$5TZ$1wJ`7jWNenMpo}4fde%dglZ8e-Cl$Vp%f6EqT*dfkjoeEe_`5nZ@jVyIEU^Zl*aT3^rXCIj#KSy7AfWcgvJre7NkJ(y+)LeOXx)zEEcwbXt6`eRotLm<gd4tB^N6nb#21KJ1EX5z(~wN$W%?rB;G!PixEI$i=(8b>GsPDKu%|PSkl>97te6qou3?$>4DsOtMK4Aq#0}!Or0vs;0w9z8yO>0FMJ`1{qmxArW|z9P)}~D0VY#EkObrDnF)Q=FHWuvq7$`lGiMpX6pTQ+h3bQUq`N;>=|J;WONRC~baZLf@Ujf&z1zbQkW*T-zo1x4_-+@6-J=zXcy<o1wg>ZOZkx5jHqvWiuuu+KUgI6TVlNDWxHX(XoWE{F~`lf*W-T_;9b~+ivANF>gqbGmJkTNUUlWdhj%h8R5Hr4z!+*M@TeDFB=sKt2}LQD3hq8^Swe<j~PsXQrn#uR@CHNo}<R^{*qCiI0~B<?59{P`1SeIC^D*lJ;>h@RWYZLi3oG#t;{h$HutDIB{iUSp-bR%fn029n-ZWJ>kQls;{ch<Cyhv$NdSQ1K%n&xHB<0|qq;RBDHQSvm%EZ)JOcwZ~5K^ZXg|A;KK`tKL$Psg9{Iv-l*-fPi0sI4*8~_GczH5DVuYsFW)_26qW>_>bY_`&(~|gK~szUWY{5YTzL7gfF>p(&W>fI#B!=N8p88eUYu3jPDCq4q(`1I=JXawUSW0zSAr(j6<HwI$D`zuH}^-#6pe!h^wvQNv4YFz|f@>(@^>uhC*WH*0wAO;McV_?`Qy*1Vv9g7f*(GP)nJ1l#FaN_`#Ttn~8)Y7i3edBX{&KWLR~tElW28UsM1+$h6wNC_cs5vbLxn{$+N=XdZ~aMCY<nhLPRa_yJh!T1FfFjnN2Kk0oQJ#YG7YOs-I_*RJsN^!>coeXEokD<q+Dj*><!4l#c&AG<TMDtPx4F&#q=>633Gi-9Xwq@;(2RFV0}u*RoPH^7i#ck?z=z}mHFMZ&NIqt<9vQO-7(>(wdzK(<KvfDG<mY~pTtCXFQ)7CcPoA}|t#qptEKPA%ch>F!_;;8FglUl83mh0wrW+^DaHMiD(AfLi3-HW9X`jg){8jbD8eong{@N9F(gKK%m;ePI)}73nJl@H2a^S^6f8<ON7Wh!xKkeZE$`O4MwsDBG59u12M<RGYQtnlUDj?6LF(1a5NJ`U%fDsqC2@yD0{A!Gcn#%xyS3B}@Tp8W?cw+#5-~!7C|KN^8Vei-nR@Ze9QW`okTtHgLMKZUZ&i(;2@@?Ng};1m$1o)Zi?j6Jw%bI|nhG0n|DtD;^YIs!7^o(COT8d)}1w>k}m4jSg^7a(fzLFXjq;LD9FS-b^=hvWalJy~Pn~r{Gv~bB<eW{^maqm?eh+VQ6;k*x1e^<vePF_HxfO2_CCrt9^P$_Yk1E5am1Zu24~)Ph5yReCV;q5;_5db>$zy%X1Rfh_MCc9s;v|0pvc#m*}C5_Rt<=h8L_DR=TnGptgT_yxp9tlI%coUCCTmi;6-4U6P{uIY&fW35JYnrSLkEVnYBc1RwSrC|Jvrmsa^oRFd1H6xF4`;Re<fbtiXo?3geT34U^wyD-x~+2cx|^0we_PHjY`w63`fOHqHZUNk;Og0#{Piop!>6(1YQ!xe37+nU;78c3vZoQVLw(7LTTP77Aj*CQ}+C*omC-_z-b9bCR_UTo8ryc*wg-={8F&bl9d_KU;DJyQ%;v>)+Nsto@)Hd+Xhy9o^x^O+MHWgLn74t040&FoDTfj2V@&!2dR@D_$=o_5kYXp=zMH-%MJ6>K22r@C_X;2&V-8_E&dUBw#6MmjS9?UWHAle9`Tgx**b9f~oiSd9Qq`PZ;rqM&mvNAee22!YgOhwd3MQv?BGj6rKmgVr=@a#w9zzWUnkhXgU_2&`rz4BSvJj{T8L1jVgOG*#U`f<O0BqKAAwCOp`{%tV_NaRLr6c~D=GPww#XT$I{%RI5g&*04XyvCbLe8YFR7+$>9QFii6=bkk@7=rL$!4`B9FthIMtPAkF|d$`h+85#touj|URhvSC=8(cwL^DY_E^AlkvA>e{eotI=l5t@KRh{nx2CIQh}W>uelG>==^rvAUbmKk4xv_W7c)F7!czT`{jnegd!A^#%Lk8~imD9GtNb3rM+v?Tk^MV)XRBUs_xr6)2|85ng-Z=xR1m`!G>(|qiFM(aA;up!C_j>%U*+lz3<)WihqB-|m8YSZ<OGO}w)4Z3cvjui7OhBvKwVHHub>fWzN`9EhYwGABU03LLuwd03R0yxl0oPlH^?!U&r!-ZWaM8f}+MWYKQSM$vVOLoXr`5Aba6oeg4TWKx|gNo6?Dqb}at9Qph$)+E%m_^h3Gl{fxFq1;y4zej@Jf%}uP;Oy*;=xiE@U)s9tgBgsdGSL4%Nj3qVi7!Egt>b~2F_-8i&*OxF-w1dbiqSl29#oRwO8E2pu@?1L$-kHG3|pNN0mP;21HiIXXm-iUuwK})aNj3^CQl5f5a?fs(MXUMfw_lB8JTB&dq?vBc$7-c$q`2Ocjf8Ni;4{{<kZ`fjL-n<Gc*Wa1k7do(kc5z$~K2rH7=)0Y5)`m@sW#K7<va72wHUjkv7ASp6i-a}s;<?yytM6TSaD9}i4u|5<ng_SLm#+gY<iJ>6Jo>zZ1_+8J$|@{ICGO6TmAI}3>BE<vn#DN`n$xFv|q!Dr7@Tl_}?`RQ1@n$Utm4sw=|iE6LVvzh%ae^zHV*vHg^s99<no0fhILJ~CE>d61}0%2>|U(8W^nE|o5hWhvG1BMo39>keEHg%u#X(ozDQWF6-_djGd3!&Q6(Qr<TZnm9n%Sw^&;ZNTnq|T|t!BBO%J22bOO)5SER~%|!r4*={ydVg~U9c4j^YoE_j3dsv8TPk0BNJ3qJsgBk^^_1Z93LTUOy!4*F?|*(*CBh6?9HuAK!C+CoUKEPCak}zn}+onhETgUHY<hd*}9V+%T{0kBZiaiK5x$aPi$87UJ0DJ$d*~ry}}oEu~!>=^-{J(Q^`N{`2qwlIqHJOWE@Oro7dAbvPw|J=*ZbQiY5BbuNpVY3Rx*&?xp(l*m^iudnE>VF%eUdqkp}|cJffMZ98thhzb2lia_Dd*IyS?2GIGi%!25AFhN->3K72T;9*m4H!*^vsk#p2z13?$1_)}&P=r-+80bcnSmbty8*_UdG8AewMS4xivw2icl1`mn0Rd#tV%T~Z#x3Q-VtJ1A;oOE@vJP~|A0*SmS8I}f|1u}G@2r$v{^e(G?~b1Yn<5ldyTE%kFVOb5)*qRbxwqg*{4hFywj$mu`sv>9oPAufdsD5y0Hd~(cFEbHcsAG1h#epi#?C(DQ%V@L_vec?l^#Tt(5_`)@2lqi4~39ikqOVx<X@Iof~r@0-0F{1%7-~2T>U7pVRFr&z;&%aiRnTE$U@EcyQfpqlJS~GCarv<l<9OJHzvK+0YG}3-Vq@#aO;+BR?4^dN$%5qw&|<V{52GoGF$iHjPq$&UgXRFB57iQNo=C%#NyCNr#CtU(;hKG#z-DluC#1DmGXtr<e7g$CzMN8Z%?wq+#;V^eCt0p4)UMX>=yy|BA9hX=B#%q0Y%lc0tWbN<8ccyz-mn~_BH>tEY`jM50))~xyWNwjpz$u)Bai*v1|EjzoOccm8(9Fc4M<qv~;c}mDjB5O_0t8WuEbKBuhN3552Et8bj`NKL;p{TD5KICt1sy**oFo6VYGUNlL%i_*zx+>E5-)8%Xn3>%s;Fz1E>pygPhhorJa{w(dI7xzsAlNg1Fwv86+?Y1VYAvT-PJC;j)p--m%qcH^fw_SnHa+Rr%rRL%LHX9A|QRAQRv((re}bk~^-^ae=BkUsF291KW3$8=1$@Fh7IaZ-sJ91`8GML*nuYLP~qu>ZFJKtisj+|<kvj=1E)8JGNoYVZ}kCRZeLBG)2fvcyP>pdXQnF<R;^A(0OLj0N`y7dX6lb`e^NS5kqjpOhNl2c~qw*Ydo(dzQ}u_cSz#^+$f%{h}r7C<96@k!0r@`A+n~N<I^G&+mPRa>L?{0tywjW1d<c@^s#H@J|LdQykD%tVi@{rFLz#w1HDz6xU6+M5P$sJ~qEdZ6~y#UF-QvEZe{yU(?QtgE(-XOwgUhDzbzc-1SfaUzPZB<%Rr6{URv7R~2l;M6`8p?-0}1i^?M0MUItLw)L=aJ{SV$4u4o_VEE(0tn+D7@>k>UzSOcaCn#!r7KE;pP-^@{q+k<8ZM(JXj*4ExlzXs=p&+91`VipGO_au_6Gh6A)s4Yw&4=>CM<Nu8N_E5ntjqs9S(R2(ElSTX;DtJ-x>IMi^;xK?<tCT54?~y%CGMRWD4%zKOMMY)2+t{a;Fpx&SR?w=Jm^fw6#Mswx-X5<l=DG>_-45>p-jK$3}+11^Wg-e3k&(c#Uwcov)d~V@L`Ou)0wsydUw{SU5a3iCC+`QhvYKXnt!^~Q5nY!j6f<Wh~6LG6&+bvX$=iIbNgU)%$Fy{=+R$-2H(PMSN`^yXW+oePu@G=w#T{--w?g8`@DhKbV>jTR+Nz$53X4(ea+&u^CVzD#;q}D3?VFSl|qY7xB6L2@BzcGoKY+kNTe(5q_5(n_!)c>yY#FnMfc>uj$i)FtjbHzc!2m*0apSzO`eU#LZI$Aadd_t$|<{5g8UVAl0y4}m9jboW)Mva$SLU9yVT{eCPibH0vHCaqyD6}v&JLwy{4>l=idtfFnKF>pO>M5EzI^2J&`bXYChYhN@B(goX<6Nd+ad&C6bu{3dqPLtl-@KrTRdj-XK?mYH?)=?DKiu95ww|XI+O>GTi&Kdf(*YLW^%#$yqe_3kZG*>q`a{FC6Cxsq<^+ir}ju;rD<zPo5r;Wv%K(eN<OjV!;KUAFBGX9gV5|49fuq0x%ZC-C*ZD$VF;8Gg5D^lhuH`tOS_n{PXfKGT$jtxi~QH$SccB5Z(2wOmFnr`Gztu?9;&#H3eFQr4>;hp32G1h^!EJEer$aopMid1FdB4QqQs@(R}f&dX_~!muI^0+3K5N^KAkb|DBxFqwrj3eB;!mp<1P{$gW2(!!6hqQNV14ep#-3FSWc3W!)U;QFLvhiTZ?|*jJ(ohBt_!{ER$ECi14CL1L#=hGK86zXb&Mp0c=+7N=ZhpG%^_U!l&%ugR}E#s#j}MAZPKIo9^$pGG@m3K3HI$t(o~Ie4z^<wqt6v1FmVRsPR5_7Kw^KrkF5U9|m0aW>3~E)s{&MkBuT4hrTEq1L?_LWb8~j?G-iLlWn3;}_ufecWU5-{87()RZ`R)-_qUc_W9~vc#3}a;j9CF`@gycxnOZ{-TrA^$E^oA6GRX5M{8MDYOH4mgK7CEBDWT%4cE5sa$+RC$ZI_tr3mWYWhFcs4HxtOUc#Oi}VYGf%yUu+E1RylDF94$Fa$%RGvFoTH$mifS?50T97z=(57z#L;~fj17{XXeTJtfcu=UE^(4Ew4+_30o*7z_HY;A6&xjOHf3AWbe`haGhslpEU80*Azt)esJb5!WewE1|K9KbSk~+KCB6=N}oKKQl%yCFDn+zd#vJE~xOC<%5wjy2>Xbmi_jtYyLWw#EZYOHutyq@d$*#CnMWp$=15W~#G=5a=dkL8}z>`l1IXpF+g@T2LgeIm1agB?rbh(jQ#?6KVy(T-Gv&$gSe#|^7N8>20f$t_Jf7Q;TY=}S;5Qx1>AkSVBd4Q@l)wCCMcMp5Zr>8%wb>pKdyZ8s#!5(}3EUbTpN+&Ry)q#OV`Gt7Q5cu22rCw$WWI<^hcUp2~D^DHj6Sf%Fxn^+XEh4F{8_@5u?M;*hcEY4naZTU50FgZN~aOg=m4-c9C6^cKfa~ZNNDo>5b1QosmD&2@uJKBb3hJF~Yfkr2K7DLew>E}TUE4!Tw`~i4TU*B_z4ZJj=BT2lr!_nZ0Ovc)Q9XL=%!dmro*PR0rSI44|5FB7Zp^=yrjS%qf+9quTG7BVhh?0at`uu5Q>I|vAp&J__%O-3{?ylV8{)Kc#XXh_`)L7!v$<?1M(b)p|dr=g^{^m-8P;R~9PCAV(AlnGGbc>#)JvOs;TW#U{+em;f<H3GygW~qSfDwGRV2?5Rm%N}RVz7yq`d88W`qq`ABX+s<5Td{0H+d9&%)!Nt*u-^^E{=j?x8U)^e^Wqrmc0^Qq_+V!#$h(cxfGtB0Yfb7&hA}G5C1pEvM%Kl-A}uW+fmJkY*OG{mR8??!TJ74Rse|gH(1$*LS4lBbKq2d@$o&Jc*z^roR>kWGIoDDVsH(~JF)uLF}d)vqf0JpCzdmyi|Mzv6*K`Zwu^1L*Vd^)>rj+hJ$d6HgkYuLS9&}^VB1P%Rzp*v#K69_AWrN2=Ci_kSD8K5*8-cjD><WVu5v4(x?|ftNJ&Q@VyrsHz8EKcXK{&qsAX>RVoOQS*l7qE^bB}yj|1U*>8Y;rPw2EhRUMWG&NhxgSrbn?#>-0C&+Ddbq5PQ+_CPsq@s!TK1h11;J^8d&=rK^{3>}T;h5D<9Q7JRHh`x?PwaweMXwb=N)7&bD0q|uY>TR9CoHewYssDovugbon4YPW|1afORj0pEWzUg@<2J-%;Q5b{E3B$ARuio(mydh+U<BwaNkZ6^>$aN0rJMG4UFV$XATyG2io3uNYUaUz<KOUcv;JlvQWuZ}B!{waWKpsufE_}7|^#5+JB^$%1X47;FE0FDcDMyHkq2)`XrMj&QQ<D%=mwu5Byec%q-kiqLotJ6$$3-K_;Zk)&^gP|<c6bX#|H9ZpN~S1I4A6wr(8AnE|4FP%(N6W(iTn~1127GGn<-;@M{7K-2Abv+nV|GVkL6H3r7Q29FvptGUvviqN7O=b>(|G2&~4Fi!Ma`?Vf*&56e?E<vVVngdUlzU3F>EwCII3U5Z=<nPHL;{S7|d^VoL0L<Y|eK$~wNqw{Pc5A1%X}4Zr1JbfIgWKk(WuPUpc+PdRh|x`{OjaL6=9!cMkNQC;u1J;a(DiyRcF&yboOos`FV>B$B#XL;Uf`R7()WcGMr-sE_uZsxIaz?^kR`ZAl;_e=h)H>+zK3bM^@`|^QAkK8)2f->D^sb7R3lrv@kaIdZ{&bXGz7FN9t2oDLzg-mT<M5h;|#pkCXC76$@(?v%0Tvd~P=Q~o?ml#-NdZ5A=I=HNjEV?+E#KEgSfV@U6N)6KB!xa_5RJYwspQ)}w#corbr_0C5#@T_ZFV`V^tTHj_a9UdFDVG4HSk+bxl=myfpd1uO&=Z~+2G&;lp&G{+YC~zQyGT)tv5_RFiOlxv^UDAXNpo1&iKl+0BK~0@!VG)X)|^Q|4R1ttuaA&+5t2n?5i|sX^}fFsIMVm%JC&8<qMQ6sN-hzbeIBsqp25SSV>DUHa@=CWEUP^%^Tu3}BAA1hx>r=wL4E&hwI8BPfh)V|!aj6;6QUnAT{8ex#8eeutI+=$7$x|yO1j8fWLm;KIrCb3coOE(cqk*D)fwkk>B<g3Neuvmg&j-%PDy8ogf!eKQLn*xj$s`v#{SeD9B3oN7XTe7(PwcJo1DE;6)(gcU%Rcywyv3`5GLT9RoikhlZ9cw|JUIh?17Qtn58Y~sl6}l;Mf^Ysyyt`eL9RDuHzzkx}3YwsXvp}qG3ZHF1ax9<%k??<b_<ujBj{=u_&geCkTw56)re|?3Qf(SiwJf9M37TC)__#Tfrl}48cw2**AhgmwDo=FVaXDqewT~>+TSEaqPIpHLsPR&Y8!dsv>52PS4?rLU~Dxoaw<sf7GJM7!s!$M5I){W(R6A-5O=_r~mNK)RGYDA}(p06~*WTFL*e#*o8+ZXb^jq4N^+2O3mC>QR}hUxw=N~w}ZR~Ny(-0)Wh-2Lt3Xs{D%^gR=C;fEl4~v;ZZsbpvLu5v{Es$cSbfvKTvI`vv;CQ0qo4_S-g(t)#<T;GUt>!AO!#(uc3yvUAW-uLv;|Xa_->|P<P{%08D93FDo1^y7%NmoU^2W=<LPeZ9QxdYJjgw#O2Sn!;3W*k9z5&_TmVPGhL(Ty9~jkXCwf684qFfJkjvd;t*bOHWMM5Z;e4xb&V)^ABAD4GoB-F#%rAlAA*2NZ5#csBiUiEpIb}i<B#Q;sIbv(EbS9Qdz=g>;9`9u7@pvb&BqCb6-F#9&y9Q^A*{7sqg+i$na90rL7_hOLS9gj<0U@A%}DZa={PJ~^UvexldtSL@YAS&XB)EEHi*ADjP0v*f2<blKVs{*vdzRoSAkuHQ}sR6jLxw36jHT3YK1EQrKVFd@-1r*J!iyUUJb(NDXlOBoM#VO{FXv6fCwXt?=x`4DUP_yh0`$_b84JM5}(g;DY__ds%*OM2w{K$1^Wwkq!XRTHy7G>|B%vP0%;tV8LIw=<&1lFE!^j@8f0MTLP!2V)^+oiE=au0tiU^M4QCuh_3DI>A^9TCWM2dz@;qndWX#2oEVWX0Ja!3pDub*$kpQH|iJWxuhm8w=Zx@nVKPv=LD}k5dtxKae0`gx^*twmvgXBr)9Is4rk=GHf5wpNvpklQ3nB*k#UC&3qYUp1sJ5j!4!*4@=2#MkN0O`S>O<p=s{tA*;ax%{f`GyMU8bM8e|3%~sXa}H6D*gO!_-jH(0}yx$bh%N3gY|MYZs_M8{4|9+Km+DT_HI7w)dwYTSpO8upa{+r)Zanc#L%Ft7=m^9iwRVG&dV>Cz6;o$=nCR0?aN7fbFP++6xnQjUb~!U@mS&{!A%lheWN_}>%#PAIGiHG>exuql3Zsm=fehI>6TPvXq}-;H1<Q+S<~b;sg}O!wb_sOav9*AK~E2Srv)~=A(ZOY4C7%cA>t#EJw<G~Nfa^>UPz*j)8g;NM2n0To1ov-qap{Vc%3+Be??nXjgNGTI)EHl=x&wDh!~T?$Bgl`1TSkrg9|B3(T?^*b??TWDCr1I3l@{TXss$t^4APsMXofW+7e{Q@!tDOmpPrl%}laRKZawAvoPUdf8Dj*)Ec>YsPCDcBT&w|5s<q{S3V9)Y8R8HycrzUJffX11`oWPT9R`gXOy*EE;PnQ*d`!g{*D58ri`2=tWjxK1yKMMOeGp_q90ZSVlp}QuNt8pnE6NW`oIAI0d$-@FTf~SeM$nzS>>Yj#2#6Ff1mX*RREFf2t=c}bFD4jY(B6dWY{@C7eT9?%37H6Jza<}9F;~?@w!KGwWueBqr-qaWev0lA25B0?j$?)=SG#x_c}07Gu)MWWw6ki>uHMOn(WynHyukf1Qm(QuZF`p34>eBhJ>}6aty>e=#x&JjAc>X!IKc6y;Z{QV*%w+I-@*&=#ZotlmzoA)+Hb9Hr7ZOHvQG2F1}n}Smjam0}Fi%qf$XWAw~?t$y0vLZ8Jq39;ncf%5teHLu3O3pU4&6ZW==XW;RDXr$y%-NKRnFk-WWQA;`F<FnWtN1ibd86-}mkU+j1=>AEYgwEdJoic?#>SJ~Sl)0Nz+t9AJIC|z2~lW&QZkJCO~S>tZ?g@rjK56_oP>Q-g|IW=TpegfaAn{_<)D6puo>v9y4Zz;;X$x93;_e$bo0+ZIzSQ!)x@(}eYmOvy~#78+nkh~`)21VrdCf2lj!9@D3KX9YgzT5qCDpmO23(6!XiAcFYyPHbyPv+jb+-VD1ix~X3eW9B1FBU^_7qY|5M#hr(sdzL9GrEoLiZDQYI+7~(Bv?BOuk1VPFmXB?f=RRn9W&=}gt44-7tk)yJ0w63@nLsxv{8Ds_r;X<=|68}bV$<~8*V{{x%US+ESqrejp#B#)CtCKJm+RQb>GW<d;Rw52Dg_wsD?U9J6|g#nqZ|rn;5;S3V}w?azZx#jUYqqqWs3GBoZP$Y1dBi0-B)7pvm<tC^yi`c=B20#s3K*#k8x!-7Qz8u0V%Z2;L3L>(g4eP>g43NdUN2vZ>@)_Fx!k&p9xX+m+)nMYyK#n=4%P+0@qrbWiI=gBr(E<j@v2sI^tv;F$4*S$Up?v;lx&vP*CB@+RYVo)smHCO(d9P)?s2y~YKE5kbevcw~a<fkBrpej0<W=K|c&B8{hizx>d~@?uZ^h&wXFhfdLkK9>$~!jwkSkZZs9!QTnFs=6Vk8Pd}au8m@*!qXN-q%Ynbv;{VI=-swWie+&v--6ASa28P!eFoAWkHetn^?!KtTt`HcqSj@l-Wkvy(xEqR+haYwop~_{eg7M;X=32oF3<P07JoG;MdEWqnWq9%L?QeYe5?dA*^Vlq)za{AN0f2}$)?qy!vNeg_}=M2SvD_gA5Hh9ylVq(AmZp&skN*gw6liPpzyh|&sS>4!Nc{N@HV@$RcjVXFt|0~<s5YVOe!G^HI9_23#*JW<+c2FSDf}z2pM#K=SIXz2>1LCDCzY;;G|f}Z19$;n4S@VdKhj3#|EQQ0&XBT`p_ig?d_lNIIZX5DM6+unBTupcH$>~yed-M%`Ihsh?LG8YX9rV?`qg(O^Y;vA-pfMm;2KeOwjwqOO{($Zs)(pI0h~hxQYf-Q#Q=S8zBbEZ;j_hSb`)$gCVyaqZ;>Rl~LNpq~}o?ZfpT9$PC&vY=K}8?bJ_hiwrQVhFA^mwnn|njZ%Pq5YI~%r(~Vw2@7Gf%t7r~B)I8h^9Uxw+4)vAjV}!4wB2>i<4`k-_a1bkQd_77)+q>dsY0A>e5G83Z6qzo55&AJSg<cAKY>On>1YNt-M89~by#nXB?-BBQ&IMJ+rTNV$2W$)XXqBe4{Gr|Mj($sZTjz~>HTw-S8}u(JN{BWV|*eaw89q5ZD4ENsUMo9)P(UNYn$4oO$(x|FScrhB%MV56vr4O0j|IkvX}2Rm0LB+fI{|qsoNEs2m%FrV%Ir~fxuQ@*|akmiBTwz7u?Ya93%R|7Lxf*N(s^t#P~hpzVLKHv3W97<JZ(CJ1eH)12vy^f$M|V$-*I*ejedIeN1U$>#pu>>a*9@9CV>{DEn6~sw<9RGIaVl<^F*D8x~Nnk^lv=gX*EFx1spHS8~JkZu`ztO5A_Q5MP8AbYFG=_9_avykM<Yo=0FpKy6!k;9@7twBXdkVh|~J+zq#a7|P+HysY?SSw^uyN<@vq>cbY&(`W&F!2S-Kb_Ab?R42wz^5|+*uS}$BF)ddXDcIrz2RAA)F9i*8>;U%;jB=XF!2lU2oPt@{kXAjlizQ^aFjXL@o>rv5_F5GnLJL*{SgXymwu6_Wc3I!dM3YP#Xi8f)#2Be~Ji#6?e+r8k6VRki3h)GFF=%OlzPd?>psQ+F4MJoUPP;kLR~e?7&ejuodBLzEHjrh}{N`1t$XcH~qDIuLg*gQGS=`jjpeYo(uW9CSj7VBVjFp^D7-vmhQ4p=$-ajl#CJKY)=C`9zSG>QHG~ANlAEyz0b&U`Vss*A+Z600fm7*XR8bXeu?Pc*Gtt}G?-hN;m2tNZ^a@A{mlQ8Mlho`J)AoSw&1Qbb2r-ue6$gvt9Y3r3(nod;2N0wM1(mK7=z~Zms#cD|<b9*JAFkjVpS32e|BKYK;T7_b%Ogny_mW0L61Qw!U3LECips-nX!Qn7zlk75*il*{tAvV&-@=J=IJLxN$^yIc%;hv{^6Rpd2D$&3`IH|Tl*+zUs3AopT@==~Q=1u*UCOlSwn09dy)kIBBZHw&0*>ByM4~EGwuX_ZLzFRT|#vn6U7HwuW?5?!BCjb_ny@FzA!Kb8c@uHSZK!q9-`m3SwuRxN_iyS<f0~Zw`8{MD+?d7hxIb8^ik1Ai#+^_i6{4+hrFdLIkm;pj9aNc_-4XF@yg`?Y{%RyjinUMqIaY|A2r)_N{MZgzLZBtrc&p%PgPP39Td`h*AsYflPceok2WxwBM&;#qPpJM*Kyp08g%|&M?K`4_cr&Zz&bOsj~q_6uM5J=kY`Vhx6*quDP-xXT9zy}QRRgRBz>cS9^iu1Y(NS2bSnU5v_PP33B&KWNTm@x*xo?QB84qpr_^hA5MXCq8C`5yml(2NvGEoD;C+h(JkW8?QQEuKjiry{IUS||``)5sZZIHC+_n<CA%$AfE>Eg@nsmepR~lP1?HsrI4Gi(E!$R}MZ~)+=ml*a^*<Z`(C!Pso`jVm#LvWCX7>QXw?%t_(>KI6Mm;D^Q=2XQ|b`*6d5PNBX(EGfL0h*R1z+A)*gmwBQ)=`?hUpvB|78`K-Lt<MElbhC7Ygx@1O?SwKQ*`WQyg%riHQDo6X}8AqT|wykT$tiKXGv$E?L*FKom8Y|A)Z+eX9<RNk+CT|2s2_W5sYl4Bw27~AJ`V{Q>in<?W%ex4|MHAk|AQDCXm<-Orw<hj3Q+j`abcZHEnc1a+95^&a>Nh!PfK;mFeH+9#rAG8aVkgE8rAxgBK})HTzg*s(rFeL^0;}L=!>0Mj{s4ej3Cf(;b@XiA`!uKcN#Ik+1dPA<6v35z12n*^QArHN`IPMqay{W9{F%nF23_8YUQaj<q8OOgq6Jc%BIzMfY!~V~3}UX6W&3V}fstp5Nrt>V{`VpGJ{h&6?fex0ulEFM(q`&a!?%qDLsLJ2<%)JwjZrCOYQD_OPT2NinEP^>T7ih<NGl0x3W#33+wxA*rf-BiO96hXkK_`XfC@mG%4Q`&A)Y{olE4rSJ~9Wk#cEEf5>-&|)BXjb%)zT7_5CPgNQtGDZ(tTjLqX3C&`b_JE#JaUqYl|6^P~f*pg?XAJ`c{xh`3(!A0v97X19)^*yffPw4hBgZR4hbFjZ25?PaUA(*b#z;L$$4G>n-a%M4kJ_pYWVkvrQ~CBYL(5hU_3m?Qw$LID7d1HtdCq+pG25ZN8cPS)sEbTlK~8zY=O9)qDSkuRise|{^NFlutQ-)bcIThU@k4UDlU2pwgEQ^1WfOcO$G!AWLv00dNM&#n%TkZ>edaBmKdwx0-s|0AEocjN+4_qq_<o)WJkSrB<W_vE~NSp|5s*N7e8<os8d)p4DxUm%^p5{t?*efi+cCsm`2RO2B^G*)nL*`#U@5fBUh!r56|#U(!c;3V3QAw$Bdw>7=+*qa#^*UyQ}M87ZqJL0-Rnr<Efkt<awoU5Psqoi9-H9<Bn&+Pz(oXYc>`v%9?Q9cy&QzDgiZm&_9+QZw0K#0{XY(5w)%_U^#GCbBzYXal|izL!Vi?Zw>YC5yIkh<i{ci)obPfUj}+GVhzqy;kF9Ld+h)N3*GIFCGpKKTmhNp+is715eegKezRHT#Z?G~lh;rd5h%-@W4`?~fE*)?G$U%EWyPoe^-Sn&duGLf5DAmY>i$688!9^hgYqT{cB1d3X>HjPywfFXD0X(yjnJ#t1T24d~mJtQFPM1tNKH^>&#9{WY?TsKlvHbdBuY0gL{yEIxT1g35#SQf=D@2+Gb!AzfmPr~wv+9J3G13&%LDHjTM<)Xb(I^FDnf*cNW!#z%?b=uPsBIT8VyeMmk5O>--YHIv<<G4wy0MpP<Cx<Pty(>*j;w_tVo^`D?mXT+v9t4lZse+SJ7=F=<>tX`XhEW3B}ZYHnt-5LWpUL$$NaF?ht{Jc*@S(C`WJD}htqLm+r9O=`61O$r8pv&|b)PX^Z^iy{uI247GCxpwBYfTnjJq3R#E?j1!3l}s%jGUGtP!Q}f%E(Dv9R%^@Tnbo_M`!#&OzjQ8Q!zk)RR3Va>LbN<z$9mVD=IwWM|pHWV4h(^B}T3h0M`LH@jeuXfqrfLc%qRRF>LBjed%<j6mAxpWe=Bn%l;;7oJcf8&`MSqY4V(>D?g{ic!qt^(OchOPu};|rjzttsyH*2*lrO5vUvPj`%^QQX<OX-ij!arLEqto^v6lH4ox?+N2qX9(tF<xAslK|1GbuY@crEU(4Tr{E?)D)!X$Rbcr|Q)PhWO!HLcRqY=`lGB+%4uJix}rX92O(hD)(mFuYZhG@$LD6s3v>+9$^*hB(YDAD0LO*su9~s08exH?aHn_z;C|+ZZ42GGpTK?#*Rxt}#1Hh%*U-r0(Ica7t4nipSm|C{0<Y4>oXyJ#+dH+qsrfKl_2=NXxf6h?QeoQc2?6(05WFu;19Af(ZyurlA|iKd}&z_z&`fF@sagwdX?MRHm0uWe1|s7lS{WzYPa&>a<5)7c>3%CRZ*ns^8}>cn^bBNWF$RyEKp{?k(%2TE7-Y>wHCsqCeyMyqWUYrB4aY4m&r*n)yw3LrSoWo8E^yph5h6$N%hbi<)@J#*S@S;yFbXI6R4ztEIYP!LO^Nt6>=3#UXo<jtk@Nlesi>8W@^Dj|{}36uFtEvq<?A@{Emoocl(4-wDe>_9QWEg1B!^;o8*_#XkY(EN@a0>MJ~-L_(P`GoWKF^&j{k1`iX;w3{$C#P9+RReKx7;kUQNO{)EzW=PlbOa-`2`9m>*ms*8sv1I}P0MC;yx&XkjX(Q72Cpa#&5Lg->gLruR6to%q%ZE}UUTm&7H0Cp{3)qwx?r>;X35Qm<c#@?$)fS7g0`LN4HzHZ9`VYHvX?O_C56`A%iD$qB=k6~j2NuPWfJx|QcTa0?jM?yP9IMpF21Wh)jxmI2k-=4QOt{J?KHwXg+n|FO4nt|G-W+<9v>`O*k+{pTY!}Va+SvPIqPUUX3nq?Y?f%r@@H}Td=;pq14#qSU$>vE}>knsoT9B!yK9i+37#!)gCOGXl9`pL_hNxMP&Z=sX%RNwt;4U^jf!_c&%!eL@VNmX2gC8Iiiu_QPw^CsGL!)O$JoO=sG|VV@aPjre^2I%V<7L!$sWH75WFQ?gQFJ)8)b3lR&^B<y?E4u?|77CP-5>$-7%l<5`@tGg{K;?}0&0b#>`8&OS4W^m^5mRF7-Pp+uVA^G$*7n=EQ1Lgw@w_6EpUhkGKczuB0jf!4oiunh6<SRX!mjg@U2oR*ir}bN^L9u_4<|@r=>xwt1SYjfGAEEE=qMk%v%!U^51$iZS2ghg1}d4)$4(gVyH_-#+<U=V4;MhYVEqgpn83O{_Zc&AXza@jevY&9kva(s#jmbUI}AIZmi$S@NMdeQ1Zny?2b?OZ~Gf2AireSc997EnWzW0+B_6DWTAiWEmz|7C}FL4HDM8T<MD%)w(b0J6LQhXvdwHQ`lW!3%gG!*SrTK!LL#AEkC2CHpCU34nwBO2J^#6cBAp6|=7ltzH-^;92zx!W6IGhZW7|!(ya5$pGrY~<vhrRH#yT#=OKD_p{txx07{6uR3@ab(70_*ho(%!0U$4l&+%1M|{iirK3vmx36{__lkXRmi>g>PELm^39En3HgPmdLWd^F+&o?kkpob=FpgAvuvHZps)JJybnGNb5gold`zdT6t`9PQ;avtu+T6#D*B!hX85Ojk&QF;My6g0{Cn`BQ>Ldc2e>MSei8`$9?1$}$bejq$!+5~7yKBH3xv=7&Fu*a-9C&oM|p6hfz8I_v4mMclhpSa~u+q{0CpZ2J;X;^(7<%;kFQYS@tAasCnxrz%Wo!V_P8Rb5J*1UiGON8`u@$lu(6`B(61ZtU#dt%IO$Q4oI;g9q4gLq%GIc$O435U3SbF-!H-?4Z)E!JaRqCxAcRj=o{cb<M;YFA(Pi3>x^Q-X_4pmOBh15`41jBiXxghdG(jccw$H5rPn@DbPb|$QtvEu(t7o3t|lbgseWo{`~Ez10O+Ew3FKO3~Wq!nP=zVg*L>aAz_%bFqqLjOmBf;7vV6PitRS>_9RM1R5rvd-Za!ZLrQMC=cvlF%r3#{p5h@VM`ti`Hp)`s?HaIXj|fjZl$n(*fk6kbF@?&!c8=FT<|UB&NB{T9Rl`Y0z;J7>p(R^ai5uj?x0L;`AHIr7*~%oR?~Vz=F%Yp`8B-M2n{s(GjejEU;@xg#8OpG#VdER>&7%<!hv9!(Ggh%_zMB&%m2nJJgdd8C2p-}eQ9<o3h8Ee3t>;?N0*-;{@nUwTK{8HX$v7N)l*GA2434j>w;4?jo$<7iE=9D5%__*FzPWGlkf{$n(WrDG9_A*<Y4?&tv2G-mw>QR;Z9r_c-Nz<C{Tq<x!jLpvh}INRj0;w?WKoELOGnr`*9m(R$@fP{_llXO5%Xd<5P&6}6izg-RV>d<=N_v=wkhQ9VidVcJLQ&G`BpG^Y;?8LfGO08kt|*(xo6nP2Ek3VM6hz%_kZPEC;w;Vp)#to%k?WOPR<uA0ydO#c56o_gfimout)kIs-^d?v`-nFJwnni`61ywg&5h54~?bw(ne1iOQ{182liyTkCm~5Uz$Ui*7<cVS4S_3Oi8giHHr&zUd3_MY6{L6?GJ1|Mlj>!zS{@oR61k@7CnTTuuM@Jh)a1kA}Ne@VwUkjJfd#mhygcB!Ld&YnXM5|m=L8we3UTU2(|0^>jX=r50JulqaE(xJ7i`tN#X3-^t{hAx3|1h$m{*^tmr&%1pem^=dwAuYx3W&VHNQo#+1g%wYcyb3v08YkQZAG%#R}~74za()YAds(;#1}n@hBSZ(nbpUmFV7aYI!nNa^AW6=rUeDg{lJaCXj(WciW;?4oHMWP{i`37MhUFPh%H0fT`oQ&emf*tG?bl;Tcna%aMkKS%oH+7yrx;s_Lt1qt&Uc1=)XcvO^VGgB;)AFRpV&$^5_{gn9x-!o4o`~A40PK&VZSQ$JN49vt&;1d@<8&uH3?B|iv5ff~ER#hXH6dojlJ$isndvXjLs9g|3fOL9x?ae`)=6-gl2K(*Jf*_BmB4F^fAzR4aA=0rANkK}IiUQ%A_UWL@tgw<vFl6pgzu&OzJ)z2)vlge#<Xu&xGiP1K67a|PNvOZh8taUD;b~6sxh+-{p?y~G41BSf0_B0kQbv%qY$YI1k?p#A7bSjvtS}0%*f!5m?>t`$!Q*1iahR^>9~H*KOrs~ew<=1zXnNmaRW>;D*W#hLk!FLAU;tH3H8-xI!`a2$e}(o2H?CJl7bx|3t|tg7h}f&ou!D<>j2&c-2f>~s>&=KAG!3e12hYu8wu7fHFb`g{E_$^^^496WMo|BoexLh{MME14(I5w-6)Xr-3ov@c;r|BOx;DPh{>sAfh0zK)qx5^BRn?S;?}bjM@P%!ek#_Jnya<LcvF_=74=ga<E|NB1*jiY<1+FX0y9kWbW;N;8*BCDh*XLar(sZ3*!oLNOBEy=xx4STO)rPR4EEk5_$Aw`gbmxW1N{U{XJMlwESg8Ysk2e3F1^R(+%oVl34yLgevQ;Cp3-b~%f22Y;WV3W<69-Z%{jYCFa77c*c=<vS!}r4J8%ae=EKg^|*3zl~46W5l5SCKhJd9J}CuAA_sQp6v_zDp4e&GeS(TR1r$`;Bns=LqP@2~w#h|T69C{f~f*CbqjXLiLhn(N9dP6h&}WZl%#Toxt>hLEJ}y(F+FLqm=FIZ}nScgSQT1a9BWod&LKHgP4p8ir;HEH<1=8R|l_GqCi8LgfXbS?U&b+1guQ#mPrhG&F2-v-9+hjc++7oP(<R7b*eVTj3U-`bMGV(p+Y|v<6W+gJl{^GbW6XpzN;#ln)6;tb#GE;r^>dne_a1^dOwM7`QakZdJX-W8OXEdn(8KflA^q%*S02qSTkt@5|~S$FO0k1v+~@QoAm$a6q|S`FcyQcKkrvMV#GIki|jcJ26uEOgf?J{7sP)H?idm)a(7E`nmWKQz9Z3!Bbg7T8>B8=DTF;kGl~a6>o<&pwoig4uMYkvIjM2ijx|g7VRNVLDbV-{a1zuX@+g78~80AO@uxbhmcX51MzpLsbJQF>S>XxV>JoDs&E_;lgwZ_8}`52$U@VJlZbD~K(cO{VUh&`{B!o;(z&Fhe2>w4_-Fvy&lJo>yK1Nt4Tse*>*bR$P_+Pfqa+ZS{RU~Xc%C7miI9p*q~r+v6hPA#Xe7(2jc*S(i;7=8vfvdbEVNJ@+%8*cod(5#8G&$c!%uV*6{yZi`dbIZGdr!IQzn)aFe|ctj+y)oQ#ewjkP7{iq40ofNjr0q6~CKs?f;|=wPxM1i#(Faxz!-k|Mw03(~z;sj?`{UiL4a6D#e!h<F4HFHuq@0U0{*yxcRIPu!NMbL5~hwOPoQ*L4V2D>^AOS`y)y}GpWhag}d5AY}-r+L}`1vfZwUzolF5;IGRZjxIw#En8&D=wE+2T;xxrxw<gCEy#%mAIz<*$P>chgt(d_Io6sraY~|>PtSop_4%=krt&J0KjH^73@G(oht1)V;{D`@ZCbx}NSMX~@sfMz%IvbKqY+HNv%t=B|&_*bfHrOvQflgf#S9hweYY3p#N<?x5cBpEQaETJxtW_R6K`X6Z@NQmXt_)71-@+%MSBgN~Hw4KvZ2ct)5UBc~52850%xpMeQ0}>x@zns1%7R%BO6`bbuZ;WGrqMe+<Oz}=pa`7kn~Ie!ALvDYKjMA<oz1~<rDcd=U<q$tC~40lnz?2gHD?torGYSndK&$+A?fCoQF6=hLm_<}XPArU4o{N=CTJ4jBF)8Wp+rs;HI%=c9F}Q5*Rp}1VFdrePo$J!+{`b2(wTb~N5?t`58&fiFdYBrXMQsp=FqQ|?Qs7l{~Jp?s9<=$aG_5g>S1K<H`JzZ01#Gk5GF?$oEFf7834cv%`f}bqzIOhcYJ$CV<w==pcY?dN`G<==svhyhsyIN(a=P`Q<sem%^SBX%w~yKKB;&T9ud@wYPX-TZgC>wD`zw3y5(dNWZ0!VpnS0RI>Art{=>b6wMEFK&#4M0uOA}g)3wDwz!YQO0;7a~mCqj()JCa1pJ9LHPGQ=^+i-0ib!SKhcG=|o68J=^6=41bzK9$x3k+^d#%L^H-(H(nrQbf1ljJld5aL0MnzvIq)G;Y-d-taolz02Gy5C(ax*3uaGKK-Hz5oibf0BfhMF>+C=4wDQ-E1+1BEQ&p6AciKL^KZBlMgNMUw`F@*urQgbk(Qrr^;!Esy{QpC_yGOPJv9!((#)SFM!0}blQ}O$*<Fwqm=qd*#H?Km6G=LF3q`?<z(#2vqhDt3*)gHg^re4)_#O&@~JM*h(KO27NQs6l)h>%rC<{_Tuzp6#uR18Nt#xL;ZgI9o*pODu?uRUCYy_P3ldC=u_acpx>7lXWqH#uQPtShchV|2V_dl-i|1F$4Gs(Mn;l+rmZ0^B*u}04&)ag#lRP8EuW&ZBt;LhUcW0=Ui|AWNP&FmltVCFuo<s>!_80+SHd`+PebiHuS-`y48v_X-8>ql;T66t_SQ(POJmtz3v`}?h;m9Ku4o;RUob>zGmN@NYVPd)IY}`TSw6!Vd$80UuP=P=onrrP_LD^R1%d9aKi-#T@s)erXGwUJ#5v5GK@UYHZ0+_OXlTt~U)fppAEBBMY+151Q^-Ydatns!JYItwPo=A-i((NzL96l(nT*|7-ms^Jsr01k)OA^<QwF1Ht=B>Zw9Pv@Me1Y^fQ!{km%2A40Uv7>qTxr-`N7LSt337-RWDm!^nXV(45In%gkKSS;OCX!ikNxffV@=93P`s*z%$(<!a_=Cq4XmC|Yo?LJXfzUT%R4W=F%6zbCWXgg@J0erRZ`*XcoqF<anyT3av=&j3Lp1Xzpl3uN3qU&#~C1mYE(=XI<zOwn_&2#l1~zjU!xee@I%E{GW3O4mK``GL)kvxMT8wAQy|JPH<Ym9$CNO&JL=)BxyTJdSVj5jvtGDi!7pN3*`qVl333`BF-Z2L6NPbW2)z3X3_~VuT(qZ@d4nQ5hmH|t-76~z@wHQMCrX?L?~y$*3F@Y=r9Z?uS+L7=7O#a<$(NV$m{BEae;3PEk&S!F^v(aURq+!cr#-xSt>cF`9X(e}(nFzfdH{chfVBq65GsPZN46{V9sQ$8Nu6MyYJ&=H2OrN^=rq_gRE!20LT#`aUxX9GL7f(SW4j}-Zh;)=@P`Scx-=*a@<1rdj9{7<_8$Ot(hU637JYQJMT($HBI?4e=5Q3R87r*ewekNVYqlc;1$jT)xe0?WiJ`r~04ILqh)=Bz1TXaLt?NwG#7Hk604v$RpEaCd`mohybHo4{AQ8CS^duDiv`6=iWG8iD#s4@$X;WBkX8r3i<q{uU?D|Jz66aBhcIUC(kUdW=n7j~iF|O`+=O1UZ=S1^<XKErgUMMa#PmBz^eG(LiCQC!?@qWjgN<)_K0(^IECobIcGVHHSJqtAM51ko)G!2KLsNl{1z62^S*hG#KWiu}UB_WZ%+?N*VG=Pb-7o}TSMe!>Fb{gJ{gZkOiVWa+ON>(9KsFVI!z(2aQ*t}8gLX`)UyuMtNZp-RQM1W=yeah%=*?SZo=Xj1O<!1d&lef}}W+h&K_IpH=@U(?qVP5EmJ7e*l=4~8Wnn9u#Y$M?Qmq#7K=X7DUNfaki&X>^=VSQ9$o#_Y11NkCRr4Tk#l9pBC6AmrDU!i0-R!e{&?$_ZS=~}C1r_Yi!Vw^4)oG-dYRI?03i8qCDZ{3cpl1OvG9oY}rxxclMBUMNGro(@s)G;hpS<q`NS2C_M1sj&h;A_Z1o_nJjcuAa*j(dzVz&fWsKP-9`i2(XU9$4!{&XrUpUZO>56^A{5QUsl^G5NcLYIN9a;KszbeH<Xs*3J>Vvi5=2&|K=<<u8Yl6w3RS#_E6V1AN69Y9K0RiqQ8U7F>)$OIBp|>SunTSkS69HVCAjw#<qLoT>=@d}<vDtCqLhldXCx+#oq+K%(KIS&|_t{iHU%HXcwmjn0Dl$d?KDoe_%4>JL;xZnslL*Wy6Gf5cSc?|1YnW+XMogJ+-{A=;&JT@gx>AXKQzVTSfZe20*U9%fGuXs=pjZ>&E}RrXXYVMT#SSr(3zeG2<=R$;;E$9ep+H((~Dj3&*kHAY>}xL}fVe`-L&7!$4zj}bK7C(yiu3~K}PDYAAxQAC~$+1OS%EWX(EBfjVC>YB+z2pi+e5mICq)8Xz2c__9?mFhj^^ONO^JJgT%fK*ci@)$S*tQcj(E`o9sT<Zk`_l(jtY2_OWgC0M!qP<Zn9aa3H6gi{Hm+j9$N5A1fKW6AO16OuA$OJUTxaqu<jc2bi?$OY|ERS9&3Q?YKE(LYXS1`xYQa{@7a@#twry!am8;c%OO)tF;#Lt3*d0p09LpVOw&qu1iVQ#^?s=}Oqjrcx1;Gu+0_0tBH8SD>*!)Y@oB_QCWcW_q9LUvrPIW|Zc*XRL7jNz+`#nC#b;%~PFjS;q1EhohS&|pwj4MK(SA%@v(*MA@Mhfk8mX6<;HYE`Xa8*8ScL=YeE_3`=D&?YQi3{#2{2eJaX?^H;EdPm)n2TK0%v;t_zurIsE0<K5@xdVV4;#p6ISWq3gksdF2j0&S8YoPRmd2-iuJ#FDT5N98+OL%g4seT92n!3{JYAjIlz-GY>N(JY3j)~4c;4Ubh5-9h0Xl|(`GBn$};Fz3I^Yw7FxUlJGi$y3#g)CP>|DKCatDmlLu^>ud@7XP6k)f)&;>m?u<lU3Ubhy98IP|H}cf8L}%<z$5l&uQ2MN$7v5uYlB*M`>?wC_m6bNZsu=U>r$Uzz-fI3tvtFN`^-h&OAY-4W;`@lFL=i$TeyeRr<l=fSP{%ql(|xudtrys_inf^Lj0i|Tv~c6tP}BAFP-@EyPGnOtgge@cDBd!zVpFWj~F=!!K8&P}!e#KmbMNKw2ZUN030oc0qs2s_cdc-p?^CNrag1gzX34dP~@fTUbY4J%3?nQC_X=EfWVp((C%UDHY*)UFt=gZK{-QC9yh!u;xY=WI(`<eFjC=>%b-2}9?0m(tVd=TML{Rrm;J|0&k#WUV=hRs`DKa|V{ttbGLuN&zF%|9=cboa`EC3I@{>6`EFD#}%~pfvf%H$cNSHK}RJz2;gdM#-h!&*iB!obRH;ChEXj{W&jioBwrp;Ze0UQQaNw{tV?*&r8|(F%5(m}){4s<6$t0m7BnLYSM4sl2Vn6uX0QmX+9{8KhL&*#xzB`)VP1N;6ua~o|8&s>M|_nE*-{T^UGxzYE)3p5vEDd5bj~gT2qy0gkJTjsF^oFAuX3V!fElMKP~GaMX4ne<0a&Lcnk19zt!NAy)qpE1B=yBmfsts`-9?8@=|mI%g_KzJo@Bz_6Y2=gl{_<Bt0}2qiCi81Kef~ex;cDAjd<YF5_zM6d`uU^$lmUy`u<@k5xC&ey3B>+wChJs*_faCv!YVkmIoPk_V^7;=n=^%)J7-NC17Q}+Xi)=KEO$tgkhwjlmis&W))66wEV3Q6|5>D3ZArh`i6rr*eUYaO7v;BkK|Y|l72ZY`SRl>zXm4FSq|jZ3;$j2wI>UAh+e6A#=(B-AI&dg3FHsW^Tuis|2`13w>Nal`#3r#%K@449Y+FUwtdjU_`oi_tHjKwqjrIMxKS6SKfq1~<dXhKjE~icz+>lz4QW+>e}ZZWB>z~*bi%)g^NaryIef@50ewLjOb7x8P-p){lpdNK!tYM;{kjTkNbzQjDs`=oM`y*_#ay{L=>as%q<tS8LR>qRYEe^cpp|)QY<#05b(Koie=zyO2!wG07%N{=T&d?VZSpV?!#!Ja-zeRNY^4~Hym;0&5c~FuNSxNotBXwa4W%@A*cq#CpH+nOaYMbxF^Cu7Tf9(<#vS<uujT^)<0A{8&&Pu|s*n?sq%<r5#4e-znRPEB+UQa$HTOepLJCE)$t#GIi9#VGLcgSz+m7Q_*+5L?DN35ytO)2co5-#JV4N;5{#mv@EQ{m`qCL~m^g=9_VPboIV%H@-4Z<6yw-LJNe-GwO+Ehe1CPJF1^q6vIPPCsBN1iBdrx+IdUV)%prQh=cwM%NE0^+H*Tg3+9i)wVKvJ|oSu#?kchVPP0PaUBPIEw-1FMN0gQBLsCtQ(8Vnd~v<{dfN5u*piXI+9t^uz7=enM8v3dH@Xa;-$F5J$OO%itVIov_tjmd6%>-7y`kyIu<kRxxbH+V(XvJLs+fSg&d$>AYuHuk3vO|5*tnUY(9b{w3cadIV5D?2|?$sSM5Ij=FkhJb#!6x09hfe^)XYs3fU~sIQgY<mv0vzdPWVCmiz|3FxBAldG3F=B6R%5)%gEM(BVh2QDe7~&(sxaun@SI7S|T)`}pfi+%ouemBN;B)$Hpa(f|KR>xMU7=G<Ta#+din0s09SfD3`wZ{1Ye+{Ahf`ktI1PmA+8M_f$vriiThz}?~TLeDO1OGW{_B`o>qApJMex0rLf&(X44J|3BwSe}R(J)q&Vx`>tVthBt~`~OQ}UusYVbdfU^4fW{8L5CTms`ESLrls-1y`%sQrl?H}%>_3kb>$Qv4471GWE$y>X=(KErBeX}|5x>T0P+xM&Zv(Bt<(TP4Cly1?e-3WjCQLp9nzbv#4Vxtu>ct=t{W#n$OAu%79ySww6C8(#q&hN9I9xsv-seYwBbRHbJ*7V+Qgz;iNvl@;25@x${IbA(VzM`75t}%S#zG;r_~_k4S={bg)44wqGs5r=7gEipISK$7W*a}Gt|H2^pUj~Cj_JQPuuQ2J3M*6F{2@OGwG8^=i*_Ua(h@!U9DIj2VjDOE=Wa2!6~p1Jl_GJY_u393DsD2fD8R9hf>Ptpr3j@OTACxBva5_PAV}owPOV=^>Z<-y(M{h;&=UuRg1i}nOlEmcqyZ{qx%7ci@41gFMuY&TxE+QDH4)5uffO%Fx`cEl}3Zllaj^VA~Orr`An7yyP0<Gv&t?&7Qt&75;?!wk97Mz#o8Rv4<60~ULe?a%cwwIU(<Zagy%QbP|(NGU=JFS5i=N6UG$>`exYYXKwf-+ufUa{k;vZPMG>$<q{KXf+<|@ZUVn%51)Mj!78Cd-XdlWzdmXDndJhfpXJR?IFE>WRg8=*ilE3|0Ac093T9$wUlZj^4iv_|wyb0^q(uj<ix5Y#kCzLL{?j{_!`b}>5ENb_wbbpw9=2V%O2DB8WR+*(2i_q(_#$U%{icH@0geLW;^@zB7yaT@-02iL%g5HDN4Fdgho;ya62CgEA*vl_*k5^zKxs(ajm=ff^qi>W(82|tP",532617),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",32795},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88616},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109708},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66704},{"Rise",10300},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
Atelier.market=Market.server({store=store,Motors=require(store:WaitForChild("Motors")),Works=require(store:WaitForChild("Works")),Economy=Economy,PRICES=PRICES,profile=profile,publish=publish,
save=function(p)task.spawn(saveWallet,p)end,touch=function(p)local pr=profile[p]if pr then pr.rev=(pr.rev or 0)+1 dirty[p]=true end end,
guest=function(p)return Atelier.estate and Atelier.estate.guests and Atelier.estate.guests.isGuest(p)or false end,stars=stars,rootOf=rootOf,players=function()return Players:GetPlayers()end,
share=function(p)if Atelier.estate and Atelier.estate.share then Atelier.estate.share(p)end end,note=function(p,text)FIRE(footRemote,p,"note",text)end,
step=function(p)local at=carAt[p]if not at or not Atelier.estate then return false end local q=yard:PointToObjectSpace(at)if math.abs(q.X)>66 or q.Z<-122 or q.Z>76 then return false end
return Atelier.estate.leaveAt(p,yard*CFrame.new(Market.PAD.x-13.5,3.4,Market.PAD.z+4)*CFrame.Angles(0,math.pi,0))end})
local board=function()local t=HttpService:JSONDecode(workspace:GetAttribute("NYDMarket")or "[]")local hall=workspace:FindFirstChild("NYDHall_yard")if not hall then return end
for k=1,Market.STANDS do local r,p=t[k],hall:FindFirstChild("Lot"..k)local label=p and p:FindFirstChild("Text",true)local m=type(r)=="table"and Atelier.byId[r.i]or nil
if label then label.Text=m and(m.title or m.name).." "..(m.series or "").."\n"..EstateM.money(r.p).."\n"..r.n or "МЕСТО СВОБОДНО"local q=p:FindFirstChild("Look")if q then q.ObjectText=m and(m.series or m.name).."  •  "..EstateM.money(r.p)or "Рынок машин с рук"end end end end
workspace:GetAttributeChangedSignal("NYDMarket"):Connect(board)task.spawn(function()workspace:WaitForChild("NYDHall_yard",90)task.wait(1)board()end)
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
local text_=workspace.NYDHall_yard.Lot1:FindFirstChild("Text",true).Text report("MARKET90 board",(text_:gsub("\n"," | ")))assert(not text_:find("СВОБОДНО"),"empty board")
t0=os.clock()local lots repeat live_(.5)lots=0 for k in pairs(G.estate.shown)do if k:sub(1,3)=="lot"then lots+=1 end end until lots>=6 or os.clock()-t0>40 report("MARKET90 cars on the stands",lots,"quality",G.quality)assert(lots>=5)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={player.Character}rp.FilterType=Enum.RaycastFilterType.Exclude for _,x in ipairs({-22,22})do for z=-70,-4,2 do for _,o in ipairs(workspace:GetPartBoundsInBox(fr*CFrame.new(x,3.2,z),V(4,5,3),rp))do assert(not(o.CanCollide and o.Size.Y>.5),"way shut by "..o.Name.." "..tostring(fr:PointToObjectSpace(o.Position)))end end end
local shot,pics=shooter()local K=G.market
for _,q in ipairs({{"phone",844,390},{"land",1180,820},{"port",390,844}})do VIEW=Vector2.new(q[2],q[3])live_(.3)for _,tab in ipairs({"buy","sell","mine"})do assert(K.open(tab),"does not open")live_(1)local g=pg:FindFirstChild("NYDMarket")assert(g and g:FindFirstChild("Card",true))
local page=g.Site.Page for _,o in ipairs(page:GetDescendants())do if o:IsA("TextButton")and o.Visible and not o:FindFirstAncestor("List")then local p0,z0=o.AbsolutePosition,o.AbsoluteSize assert(p0.X>=page.AbsolutePosition.X-2 and p0.X+z0.X<=page.AbsolutePosition.X+page.AbsoluteSize.X+2 and p0.Y+z0.Y<=page.AbsolutePosition.Y+page.AbsoluteSize.Y+2,q[1].." "..tab.." out of the page: "..o.Name)for _,u in ipairs(page:GetDescendants())do if u~=o and u:IsA("TextButton")and u.Visible and not u:FindFirstAncestor("List")then local p1,z1=u.AbsolutePosition,u.AbsoluteSize assert(p0.X+z0.X<=p1.X+1 or p1.X+z1.X<=p0.X+1 or p0.Y+z0.Y<=p1.Y+1 or p1.Y+z1.Y<=p0.Y+1,q[1].." "..tab..": "..o.Name.." over "..u.Name)end end end end
shot(q[1].."_market_"..tab)K.close()live_(.1)assert(not pg:FindFirstChild("NYDMarket")and not street.menu)end end
VIEW=Vector2.new(844,390)
assert(K.open("sell","treff"))live_(.8)local function act()local b_=pg.NYDMarket:FindFirstChild("Action",true)b_.Activated:Fire()end report("MARKET90 button",pg.NYDMarket:FindFirstChild("Action",true).Text)act()live_(.1)act()live_(1.4)report("MARKET90 after",K.notice,K.tab,"owned",pr.owned.treff,"lines",#(pr.life.market or{}))assert(not pr.owned.treff and#pr.life.market==1 and K.tab=="mine")local mine_=pr.life.market[1].k
act()live_(.1)act()live_(1.4)assert(pr.owned.treff and#pr.life.market==0,"not given back: "..K.notice)K.close()
local offer for _,q in ipairs(M_.npc)do if not pr.owned[q.i]then offer=q break end end assert(offer)c0=pr.cash assert(K.open("buy",offer.k))live_(.8)act()live_(.1)act()live_(1.4)report("MARKET90 bought",offer.i,offer.p,K.notice)assert(pr.owned[offer.i]and pr.cash==c0-offer.p)K.close()
player:SetAttribute("OnFoot",false)me:SetAttribute("OnFoot",false)for i,m in ipairs(Motors)do if m.id=="treff"then index=i end end spawn()local p0=(fr*CFrame.new(Mk.PAD.x,0,Mk.PAD.z)).Position H.atelier.estate.leaveAt=H.atelier.estate.leaveAt me:SetAttribute("NYDOwnDriving","treff")player:SetAttribute("NYDOwnDriving","treff")place({x=p0.X,y=0,z=p0.Z,yaw=math.pi/2})v.speed=0 live_(1)me:SetAttribute("CarPos",p0)
local b_=pg:FindFirstChild("NYDSellHere")report("MARKET90 sell here",b_~=nil,"car",v.x-R.origin,v.z)assert(b_,"no button in the car")b_.Sell.Activated:Fire()live_(1)assert(K.on and K.tab=="sell"and K.pick.sell=="treff")act()live_(.1)act()live_(1.6)report("MARKET90 sold from the car",K.notice,"foot",me:GetAttribute("OnFoot"),"own",pr.owned.treff)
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
