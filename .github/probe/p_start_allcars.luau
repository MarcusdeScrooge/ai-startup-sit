local PART={start=true,allcars=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BprGm;0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8sw8{f&i4{mvz;KAv0Vs;1=qd{PVos{I>MiwYMXHI>{Fh4C;<#qF&$=l7$A*y+;FlJ_%Ush3sycYs$g4)akp&teXeniqGNs5bceeG&rR~`^MRAVnAOyVxas&|sBeGXku#AiAQyr*2teIsQg2Q!$*ygbr&SP!`=dmQ$acNw}<@+L?1OOCRpnwzVicq-^QZSW>Tt%f|!Ua5#!3QW<q|Fi_!UrB8pt@iJ22cX1Sl|+1g5@dzm~f(IcnHCvI2;bQSrE}#FlSS7Qe`8k<0~s|-rIInt|eJe_Ekf}!9#}Vx@tODFe>@(xn|h-pvmk9&4z~4s2qr>R!7j4HX@D6BH4f#8QH2wq+H%eG?jx<y*fTJ9Xx0Z;6kk&oNTt+HAzM4chZrp*dP5-+AmIb_Br=SxR3d}+rjLk<bp(sv3u!v_>?f*lZ`Xnheh)6a3w$@3Q|e)kuJtP;RPggpgM(sfuUk_J{Abp@>I`HAcSqvf(R~*pnkSim4Oj_g-1!<aPsglZK{n`K|lso2pkZm+uyX!)u^KmusMY)C{%_1HH-wWH;;8!s?18sDs8BiGE7UZc6mtdAvF)FYbaD*s2!ip#stP_REdN_A3PnGNmOE@^KsYdR00r0@1P4(pdNlkGoB8c4m#HDMb~|zMmH@0bd>YIeSJB;#%M-e@96^({L~=U*?Jb+xeAE42!Y*gpi0M>NnTI|+r7X5SylUD+?Ei=l@f(5p#vG5&_5$=-*<3Nrxl<80W2uNDIf(8qC0WIxAkXB7s6_7yRRCHY-<g)oEBLYxm@Ldq2Z!_%=pJ>fzm=-fB=gVstYARi)ur#D#aCVy~S-4gK3b~y^Ur2?5Y^ml|`cz`dB<vD@o}4c}}<<*Kr=PLTHd}>&eO>%a60&7_Z5+CRBTZ7oflbA<EPHxS_q+u3f|nskzYVwUQv!nh}C=Rx^uQqB<M4zSCSMYZh%{pssaVaG=bAE~}$~7e!Il(kIkDmG~+yYX_1c*Gb2W%cC7t5+NImLYmaj;X*wj{Q@r<gVe-g#Z)r0heA?0>8P)LN2fmcAO(HhsnlufKKPhlbjpv=djyAw5Fj-8(18QSh5=;2aG}XyE*U;>U|@KYiA%L;?`mF>pBJ}WP!sc%bV3^pWcP3fq+o&wY@h|zIsifs$&s^`8SSiPQ%tu=A+~!xC416YQ>UaoMVpnF%|9_=SXY#eiTZ{T65)h0L{NejBCSOuL<&_SG=vX80R>kf04}5;lEo6CjW{7}Gjq1DnoMrB4tXdH5TIjI<F6D-*b}z8P*v`OkJ(PhnJM#xd^Q2rT9&oaGX0-7Zy$1Fre(D5Q`4q>d}TZW9aJyEt}eXE&%HBd+p@-P{jcS;JR!Ty2|>=HdqSROD{8M%ngt`uLdwo-tpEnjgbzdj1D;;NZx50-oKD1_5LVH<_Sy{VIiW0%s$6xVDypLC%_-|im~N3iIGW@V!0kV|7D~th2CNJAQC<k3@V#(mCoQM%^af}5$Am;f<2|7uJgG1%ZRu%*|Jyj6O^e*`m!7>%;ZDor|9u@r9UqcV$yz2LA{`W@54!=Q0Rsb<#NRe09S}~nAlu=rrPdB<WHcI$Mk5pusDdcoLkbY7g4&8x68d~xW^@~xb1s9ZR0@E}0xfZuL#esjQAue@HtVqoVU)HcWWstWUvwiM5)qHjNNcS*3zbHlsDk$M%Obm~HiE;6JXfNY@Hi=baN22GlhK{Pp5H{{>!lURhQkNP#0J$G{Dmwc0vT1)sa9Bv#0@qIR1(0z2<#Zn38928Nw{awJ)8K_(Wj;T9qfh>eq?;_bqZz7dgllGV393kB}@%=+RHrGF+w+8XRr62-lQHg5wuVOv;k*D6|IRds+A~8Y#>F6CIKP*^^VIYUM+E&7XSYfm3sE<4torYP0=xmgkVXw{Qnox5=-9CSz&|PE^dR)wD8GH#(wWD4FE|2{z(b|61kF6K|t17#&zEJfjfTaee@}>E;O1lXN@YO(O}p6(X-ZTGJ&Clp~<`l4wVK2(?NrGEdPHs`lV+YzuyhMZm0br=sxmKhR(V2$v(n%Y<+KwK07{#)1AzWOG(|o$Q{dc4(0bnUtBH<Wp|Q4i}3<pVC0rBLobHnBPjssI+;wJH|)1G$EF#(h_$BLGCOony6LWI=H?pdgBp#7*<nW|Q9VmLj@yv_8Jro&feM5ONMIW~xov}@uA_^c$zU|J<MSvfxqz?Poij@}VZW8V(^VulyHo9GS3aH1rTqWfd<?S{X_Lvfl7hXI$tfsTYc1LG8kDY{co&T2Eh5|%(ns6fvV$ZPpVt(aGld9mGR{@CgV42vqY5b_Vf5X$pHpHoA0f?_x}`6aCohd(88OVb#l3l(pFlz<N^Zk#Y`f}4%Tyk_n{io-&nYbu)19Fj@4BIb1`G|yZY&4PW;AnNn3|!%bg)nlm%nD7Kj<LW&Ws2l;z`USszh&5aTcn!W7o1Shv6f`d4Qgd3nZ+Q4N6s2Q4;dNDyVr}?W$VyR1P|w&YC!p7F0o1^>`M<m>ae8(Na~Yl0u}Ar&C3c4(c*wE7?`BN_+3PmOeTqn~p9<thIMt;n-HGP*m?66M<E(N_WdZ@p>CY3sHI0ZHUWbA*`D<;ot~eA0-v03R+qpID@@b3JfrVxF0bMKY8thBxD~jzzjtA;LXj%8C45vMiZZPo>}WBx>CuV>}(P{DN$5pW|6o+!Us4VSM!aMOWlx}fAnx#-|cfgl$PaOXu9ioyd7x<MY7}iEW>Nq@xmZ=Pu0>vE>wl6p%U%Asx?Yh+(zOl63s)ZmE;$-^x|-@LZWdHsS<4i*RFR|NuuoXAgy!KqJlUh&-LMHp6WFbimOsF-dZ8z@hmD-kE_km$(3z30?S0Zsh*K4jlNPlm4s-O2q_XvlvzhAvUh0i&|&hVGO{BTFX50ZO?^u^*XFV`k`m7D$acor_<mGc7V2CTg|vYqRh4vAkSq~iX2vm{Vax~V=ca78zlhK6q%Q7j3XZ18P8Bw2m8Y~J(x9UX!B(n3){!VT^6=Pv0BH~q$RHwI2S0=l_sQ;%mb8_KdhA)ihDaoGTe7Loc|NszPF9A+>65Pcq@6=<c2P!uj<aoef~u?%4UejMJSR}W2+m`9ppp2vHr)u%9h(YFw<szk3vT2ZA$<haW!mZ5%JqeOy{jf$IUAE|!VzK{DhbDNMo6U(r!{n3$vAG)I;(&jheN7JZUZTc71x$6uww<%tE267IwvYvR76<BaY!iU^v11`-gSx_y&cujiDr>nTgTyWE|KOd>hD+Dh^p%J-Z$@PX&ZG^RfN?m8qL_kMCjA09jDPw7Rah4N?arHB!iu8#AHA16c?BMC4YP}#u;P#d>uEoWcnU1rO-_ow>1UZoh$Qqbs8G2#3`i~rB8SE_Px#ixp0s10w2aTye^>(!Rn9EIX~xS(LxXiIydRh_UL#v$CfywbBXLorQ-^8b8i+e7mw*kH8QS@{GKgGjdTnzGMMSGDa@Mb!3lX*Aq(C8_b;0FiTU0pzx|mXg_@?($r&>*^R?ZAiTawh>RC;6ozu`C&aU`uOIpF$&o8_AbP!f^9dgS)S&ygF#(4ZowAf<pfAf^h-WYZ%mX$6c|HtS(_b0n{O~ddXoUu7|5ppG|%(i|0w}vsB5iafgTjujjgco_CnXe4VxPh>c2wf8y!oFyW?5u64X@_g4`C~48`|Z1$NQG0`w38Jfxpc4jH@j<nuq~j-_n$mt_r(QlZ*JMJIXixB(w@B8FYVb8L^Cqutz$k~W3zJ$ykKwGH2%L0Y~D&*+V#ZX>u901N4hZ3wLu2c?th7WnU;%~IdQ?B5I*hg`96BA_3~h|u;eIVeCOWt`}M`QF%4P(?YBwcQ2}{ma$a0a-_LaB@;r7y<~BOL9|UCqIAzBt*|815CSR}J<Js+?N2c^SYjPWNM$_=Y_u%}z^Hi@QYI<db%6Q?J|2Qe1th;ttt*WQ<n`fL7u&gPWQ6@#9kBZ*R&)%SaYfSwk2+foeBi%KMaSXdSVQbG6B_E~{QiktZuIv{z8jPbHogMR#P7AwATWBHJ=W2IF_b?<2xxi#FbJ9&q*DW8mn~{cq?mLKi-0pQ;cCT=-4Q(ggq|?cZdyq-U0K3kbRb>?ks*DDX>SFyjl-oAcK4xYdGFQ>Hn=Q8MevNA~>$JUmZfX}}V_UoC*_hnM1~>NKu!{Y!F~*!)46gLK|IN@DK8H>=?$2hY10#w@W4<VBK@8<NW%ljADx^6d!|0zy%rWfBHpO)|de#&tu9Km-4))KVO1RVAahp4z;r?`yemu7$oXgw}S~fK1`xre&ib^vE-FrjvxIi!%x;Nw86KC%z|5_v;4<0V3hV^70^{y%VUdQU~lMrH1n4ZoT7!|sA>*v-3f|VL;cmBborClWGl6VZVq7bKUNQ7Wcx?&??AsECm>RL#p9mb9?kPEA3NIdb%2qQ7MR#KBzRI4e%+N(&$-d$G=V(sKrF^W=%KvX<Rm8?k*CJ~Vj&hm?t(&_vEA75<R-uZllNU|A(C4)wVp+N(~;USZ0XvoOufI)*MLj%HtMr)^@m|sf0Wqi2Ld&Z3uK1fCR@zIgg;$JBs1|2jbG#DBT>&v0Kk_l)76Aq>QoT$^|cV^g;o89@><xhS&+ofcl-H`r_aymI>e5c(l=Zv!XeK#ce00A+P!c0kz$yCzAB}0SiFRJHNhNgpu519-P9q3P&&*z)+%@?Vh&fovu^i4{?`^7mav}isPW$dR8-TR+(?;hiGXsISfquuvwaFOwl5z&DI<7xZT_}w2FLMb6r3TMC5$#F*iXP%sS_lr<Y*iK_dhtn?_mT^kC(Obd^67rCk*uak_fJUSGj0vK84rXj%;NT&{0>X0H&~VA{P(`E~pV>v|-m!c3a}IenjZ#j@Pd<gS`B567W0zC9PYPYWgYg@>|Hm$!baprW@}jF83ZiTlzH8=FbMNdKKbqvhNik`q*PYz;v)0B94pq#AxYz&zqJkQ#cWgaZmJJOfI(W!n$=J|<;805)T(RduB9Gg`g-C3*_*7eMwVFkuPPN2DRjKM#p;P5hbC;;vP!`pBwO%k*pu_&%HrCK!Xpm8P=ulnQkl}%&3ZdyhStC>qU<DHjMKusggnP8Z8FX>{=WcEANR!6zB6aY+_uPH=bhEcT%${eTH%c$*Fpr66R=nt<1vc`|D^?^bmDU3jEmcK+-$q;@TDuA3vv{^-Y5j4=2Coa;PPEqxS;SMIYe8BoWf#?sN$p+L#w)Ut3JVe2K|$`Zzp}kjQmBP=6%NB&>{@P8!g9`qQb;x+*U>IczCs+ly(+cARgFYZ4y5g;g)ZqKu|OF{JxAD>s}<y;UZ}I74v2^fbvPXAZ~#KGAX~aX)`ixEs*&!rRzoEpl!?fsntVXO-=JuJe9IQJWVgqcAy0^I3-iq+pAnB#$zw|Ktf_L1>2JT-rx~{$3A#V`@KJ^tb=(deJEdqHt9H<1bTc~m&{2jHQe>ser)xSX7NRI^qmiYHA0rlmp$4Dgg4pYjIeET^6aK>{r|8;k9%JRXQo>%Pl(meWafupcvUn8{(wZEJqEtZ}6qO!v1#M82MxanBqe22o(7^@#9e#{3OF`wT6i|q6c6^z|e&<289XP}6!Abie{1O(0>;N)gLFIx|d>9|{#@CT2=>=P*aKQs#@)?0l>Eriwn?~nsI>}G^gDy!vA9zp+pal&`flt4lz0cy(DMQhD!^p4&CWt@>6$tHOJ6jK4_(%KnmRhIwU~Jhe8)L!v@HImNkV&O8zd+YVgz?@8j>^f1#?dMVHhSBc$*7)$=x7`lO1X5-*<$uE3#yV)I_kDvDJdx?b;JlpD^R*sv=osDcD2N&h!zF9MRXOQCvio)Hr&;EEzZn>R!}G=8C5w~w5u{2O`viQR&Z94V$%EYs_;lL$xuw%Ww8~Lno^l8%BO^Sk}XmmwIoLJ@hS)bs`99$)yss42mk^Q0K-rK92yb{L^6>;ps1p_2UO!s6NpbFl<*|TLof&_1&uMrATS^TBLD#g0087K;wq^XzE(t5Rp~zY#-)r~nGGXazqPtqc3a5Dv!~j&5&;c7U5)12C@gGO!H#SGrUpOfQ~Js*%I*$`58vPW{MScwfAm)m=>+GQy$6nY`EhkvV9aTwvcAPVM$_u0u2dPC#U0UkF%EahSAhk#?wN)U&gXoZ6P7bs+i)bhXD+M>tu|^~`#HrBQS2jI1yckyRMp`SOMB_JO>1N`+%q8<;!igl5+1a%V{?$~46k!TF#Xi4V${c7(}UU<DA1#`aJF@28byXxxFF7mT<s8bVOu+5EyR+B*?fv;ePE7Qc~Yrp1e-+}#cpn*PH73cBw&tfj>9~QLRp9YMRX!|)Dso$6J)O_<fi`naoMHT1nrrRU7Zl7rs|RUg({#8@M|lqzwaiO4Yym`=3lvo?U|?xGEC&Xq23p#FayUamF_-T@(!G*@VD{o25ktg+1K1@*VkWcy57mncWeb7y?yMVTg>Zn(ajKPjadwvs<<ojSr0sI80xOS=CZgf>AsV?36`s1_78{gHol27_lTc>UQ)*>@8vA1i$?`B5^&RVyl*D$+&2m!*#8>fai-|6$$q2G4Bf>EWPul{%=Jy)UQg<#Rc_z=k=t~)Z0=*R$TVrtKIqfC@8a<M+Nkb~Dx+xUT9g+x>WB9XMfAM^!jm5f$e{46=Fac>QM_*Zm2MDUugQxUCb9O+8TOuAN;p=ZjQuW*_dVO@ih_UYZT4^5simr%B+x=_sw=*Il995tn%*DmF7smMFtBxJs*zL0#FVol<T<1F?NAP@^_i<Ycedtz^2GvOhO{=*TiA3<LAsoNWbbBCwxw(1GH#8*6=xD;|8Nb;A4KyFz@;Srrx$RI$NLzmqNpkTr)QDE+|lyLnt-132DxX61eaW4rR`<fC}+dCY6BlTLvN2`IImi7Nq<%1+M9A(gF3yORkXzz5Jv<U6%XGrjmk>bwW+v_6Q)WKdzpeVH?u|Ckh1^p0!<VWw?I22H5c?^4~)yzD7MC@Q#_E0UAKb<avK2HgK8mzoJt}22*@GQIK?uUOd^Kri!0-l4Y(E{Z8L6uYCrFuK$doU?R_YCjB#;;%q)DUu}LF<#5VAGeJx3AJOVRzU7H8UDo15*3AcK-y{R$Zo(N-fpn5|Qzk?f!dL(KW!`m2i;hC#c{ADGQC87tjlB+OlDnD!noV5+AS$%S$l9ul`Gh5_`z3Ayi#J7pS;sWu_75E;M$Og(9Q>JJesHuX9YifJvS+o=bYMrrPklPB0EkMM$;}Z!z7QB?CN)l>AfTFpmomV@ld863ZOH!(MxqEvO$oMH#d=R1c=&*2_7tqXbAz(R}pIz-MW@hgF1l#Lfq0eiA&<99y$vy(*)HX|&3rDA^Je4h-{A~0zL7;@=`FpWtx_yU`(+lF0TQWLp=JZ0Jk~H8J|5M?Z0-^L{ER1TERbd`}j<f4MMA~$~LG2}4s{;{g3-~>jcrGXh_<n*W(i1B5ZR(XDPC}36w|O0--IH`LTyKmhB-k1M0Kl+CtP)jrsV|nVGmkJ0<9Ou7VO*0PsbW3iviy-&qAK)swwa0D8?5AxeokSAz=~J)zwy$tVYKu%$ev1}iyZt(g^%w=hpc?0*kC(wcdtsYaiZ$6at{3@M(x~f(NMw8OVP@tV?dTf*7zN2xT7bwA$FOh2(?-kgrw9YWZ)ZAO&6wF?ig@bNp;?{UzCL&x)!XJ1aaX7)p1PdP>J*<n<>rrUe?rfHl%D3^(63H#bHZ9>yE#QF%13$On#xWtKwEPZ{2lksGLB4Sz5oDPgH8sktjg59n?&!+B-h5-N|zDGN-;8>z@CSP_}Nqm+*z7B5OF6PJy)D_e?Cyfs(E>lO~~_NqHG#faZ{qgv{AkXwSLN(g@MH_Bq&AuCVk|R&v9>zQwL^e+sT#X9Ai8um_1b+I$E|!XfA3+EGvNeWKfes0qm;{Is^pFEJPutL<Lv4aLA&*lX@um1LuaL^Vt3yT)YhVoNww)-n#n$pD(_y%J#`f}NJ55s*9$oUnj4J_n(e`IBBg>H!#$0HFC62qMgyqDVK$)3@q9RQ`ogtxoT#2RGQNrOG2EP43WwGO`Rd(@r&GgyqmgU@J<yE2bl6!yb$4y;pxu-8#jWNZ1Z>fhDxjOa44U9Tt$aNS+{KV4&u{%#6TP0-GoI>7HQdWso4#I?!y7)TN96Js7qc^#vBN3l0Nw8R?1764OM@iJE7cYNbW({y!+Ff*n<e${sB5l!pxX&~5%;WTcbQXOH!=0hR~Y+%NfCAc%ror7eW1u$A128dy6>bW`wK2qRYKzwIcc(p==YrL)>lb`b%;ap-Hit%X}erD-YafpvFtJ~p;)w}@={x~My&2oEJep+J3Gi`(*B{04INhd440{$=eY@R;H3dWgS@>;gb0OzE==^MJB2N0bNT5KdbG`S+!~o(FHh)D-&6TII7ZTnVVxp2S$<o+`+d9-4&**dm7%;3D*xE#Ar1%Wz@b4*O)iBTu+#x_$tnsy_KZ_QlE8LXe}BR<i~srI#G6g`zgZ59cbJm%x)*r~k9Fay&ioa4b~7!NdPD@IGdJ&)fNq=-&+za>%6!{zr5^uO?O_;-zZk4o~lb6Ot5z9w-XS=EjZEcUJV)<sG8ksW46kd2=xsvfYp=7xSn{yrJRybLpXAnW61*{eQ^)aJ{v9)XTx;<mDRU>M74NUfC@*a??;rgK}LaN@!_lvIq4~EEkxb7hX1z<)kYy6m}_vz<1vGX7jXwI5|(M-v(qU0A(|3%Flmqy<L4^@z4r1=U!u{UkU*H?d_i`7j<=daP;I7;rTn%BlGcTDnCIkP}DTT60wdvjNX>}s;@16cpFXi#98=f=?CZ-acyF%dPUq@r|{j!U1b}IC`(bJ<GP(@{Wgg0ip)naXcOq=S4_@MHGC|(Llr|Pc5#0WAZ&Q8{!Q`f=&1mB#8v7DLK~jb85tpt*5&;yxMTV`XzpZV@1TD-<UC)Dbnv^x4qxn}<q@%U#LwHNzIh@uPVy`kHLVE+4&Bvn0b5vuhI&x7zCtisyd|5#VI}c?1&i2UDs1#Ij+UgPzzWF#*~9cz$Qf2t$v`ZjfNUjVG+r;ty4AL}R?*%WP~!1BmP&1DiO#<?E3RO}QZ5db^o%Pcz2hidNCy)b0#h~stg#!6w>#uvyZA4vn7e2~hTssZhPPM2qD7`SQ38lLbLt@I;_VKjJEI|R2M@7ZGxp}@tebY8D@**J_0$whgodX|oF*3aB`)-%_y~Qo!7uO}VN&3`dL-XnI!k1M>5^!M#i#t5(AXY{)y5(;LU03^E<j%(WYl(o3ju$7_20!SjYSQ8ImD*zF+Sd&1A;&?c=|FTmfjOEL+&-FsNpi|j+)(hGU5Uhm<(GJVqyk%e@7P*Ed??<%T*V{_j!2aMO2e70$5^H_wJ0FS7F{CzgT=o7*;Iwrik#UG4363FePET;H+cO@6P*Wl4&4o_K{iTBHzGSM^ECy$|$1={&pjOmu}KHhFeln-~vVh*l5yP03)PTP86z3yXHHmR4W-2?g<7z!Lq#Ul7>zft+SmL7VjA%SUiUl!krfvq{K(}AWBb|XWT<JXrwugnT+WgewbEdm?uyObF@yK!bbF_wKeqrFT}X3pkPy_f5|uTcS{{lJ~Wbw2!x+1Z1*j(_b!OmjWOL!ZdMoZw}=1jnD3WEg+>jA+X5G?%}b^^1y!-RW|+rhRxC5xhRjY+HT=~~rcP=~am{N!d>qC$g&V3t6ntn<Oxwv)7Mc!@J_&C}$UnkbI}mB$^YC(U76Uh+O4>1dWww6=iVZjp<DthdB16|35<1q`ZuOc)e9j2Sos(QHLLZE>ED+CMLhAidfm&@|-?7~tZ{xacBb<c4JU_#+k}7s56g~z2j?GN40AgWe1%`!KQSP^{#evYmrGW^Lc94NkEen&p^uFOoN~Q+ImnWLn-}YRB#nZnEYf3xF9VgXvUewdZMLRpq7pQkFkRsoU$p)Es3a7d;*`qW!9a0)R=_F?H|2iei!0zsLG!*m)n?^pdn?%-dYMT^$8No~&+=^+!;2ls<K1UhumPq$eL2M1hSkX~%bXU$SVzF+*2|d0FH`WT~sE)0cR)-1W%5At%_R~f9%JAY8q%p}(%=A9DpO2JqR0pIc4nVdl`5k=?^*(YZPlg|`k^Ij~1-8WFJ^cRbc@D(7iXx_Gy8_Ml;0Z#%%O4MN9723WsTYwL&vRh#CAE;gAsaw_m@_%m@mNUPs@@YoTBm1w=*JB+>UTFjHRwuo?XCuRBt^^lLc)evIyAFB2iu}2s*fsR(1u&N7p92FrV8I0+hrx<utioTxl#=m^%_Et;0b_Q<Q~N0)oZrhP@u+2mK6vE4JK~rN)@V!Pi3H><%n2FASu54hRGURT@W;Oe8L9}o}(Ag6K7bG{*4yog6}R0PGC(k>jy}doz9Q564H*9ffvy+A4j(t2;HyjT%n^J(nbuwl&MCnIq1-cJ5QKHMht-Jc#K$sl9*5POKk5F---hnmN+!H#9|3xZmY$rEoB<1*IF#2HsuTu*ntthI5SEzRqGJ5lS#<3wc}Kt-427In(JhIyVB!A8}k>H2t7*rJ>1~GKsWvh;!AP#508))Et&+blzirrl1lNk1&eId1{<Awd<e1s)fE9-OO~fbpx-sVsD9@2D|@E_el8=UaRce9Wl>133mu!eWF<f5zEy|bB|<^RgY02|#f>)o)DX2D$yA!8wMR>B1T}Cj_X#?-X7$jO#20)!(flp6|EW~$mZ)K1dAI&I`_%DS01wJw8kXIM+1Pn<)n2{tC;2}!!`%9vKP!(EbE8Ee>P|xmq&yHi{;n++H~_!9zpeg^3AuCAyTJ5tV5HxbZ2bA4Pn3mvd7g$Btd2qp$@Sm`Z`;?nj=0k7EAzYWt{&MnGY-nN1{%0Z`tCHR{OXO-7}pfP@=j4V?(hC(LP66W0$@rUv>gQ(&%E^KGEGisHXOQsl1GYpRqJvXiNHd%o8Ak+vdyVP6vev5n#SF@jPl`y6>;bvPpWmfvVmb`vITOE$`rEiE!*1vO<`|kvgiibbzosaG8i%n>R5DZ9%0+iD2o#ExkKuhuL~VHx}vl?o`fW5l>;-!N$A*!2SKVXf1yYb-lYOhIkKA;Ut0wWWQQ_@3tktbVQb2v%0UhrY###L31|@N*d0khE!_OjQflIovf%%k;K_*Z<PNPhKXeY3kSp-%9+5-@T?+!SlAlZyiD4J#tmToXh3aVCEQ){2t=Hgw+WgSu?S;S*sURQy?l=syv=;?HsXW7@!&Ns`(ova2MAZwsDVZzE)_jn~>0!WC5~`v~xV_g!`6pIcO3R@rV8t+L|ArziDat5{S|xri*&=v#xg}<NAyH}#;cB`*srpvB^lEV0-KqEEvEAILM2{%aEGe=inv;SB?6#krI&#_eD87gR`;`yu)Dl`;b$QBi5g*~2`p;PO{6vxY-Cl)q*3Q3e7hgKRUNQpyRx%2t-E)(%^8Xo__Wa;AY1H)(7V!c>izQ@9UfG9fEu%XrLKwhH`yqYPod_M<mR>i&#!j<;Mo2q-mJ8NtnX`MoOmhxSS#;6w2{dy;_F0eO0|zJ6slxddtS3kPTxU_iMeM{`0Y-{^P`uY9tl<O$&#@L&05U(q_S#phVFAui%ovb2vN5T65aTtSju(c-0TUlMQS4+3@4F>04+FE>RfXtc45g~f&2r({$nau%n)crPWZ3?Zum-U4qVx;Bcp1-aDlzI3Nd5JHX&Y$2bs%rwN5xz3u8NN;|D1>KwGRT~Z8x~WPrTm0{5P|yh#_|=h@?)aj*3Jp<q9^72<Q*Rp941kaMpW^+UB;jO$^s~^X29+D>^eO)O-f)yeA6LaZg|i{}YskEJgCqdY?^veru72NDV_d${bMQ;9bA4O-z+DJ$Fwk5+bz}&MF=l5dRD-b^u;K!eYHr)peQ>yF4~5yI}sF?n94Qz15b|{1S2^==-2ypQ;8vL~cY(UbbCQAJnX6&*We1a|u2Yrka2G;iBUUL7z8(V}SCq&EC)V*~Vu0aSLYb9#JAh0K+_RUhVH7CUVjcFfr?f>u+NQATed%%2CjXClJXp=hz9Bbw!@=B#M;-(osqkEQ0UhBJRE8^u~ZSfH=@#_$Os50Le(G?Sqo)IY*1O<x_ge({<yOiQe|e@aiS(TDq~RU{L|uuY*;#DM$^10;$A8I#z9Y)d70(IOofS($(?pu$U<mEVBn71>4q6d}~4%THjQM8jre5Ewa~3NOYEop~wWxtqa7CXG+cpHPJ8$h=@?EFNwg7>Rx?ED<jIHlHHSmTsSD(AgB;$=AxwbfSosRLY+2Z#T6Q^ZZKrJ(8%z%w-?HnNOrmas5S|L!>42uZ{kc5BCT4EOoZT-RF+*1`oU2VafA=>NwS(26-*qRJX3&!gVu69ZCNgHQjkd$MGhy$soY?DBpOSgtEn7^$Ji5+=4=K>TYm#S1!7v2D{b+D27~i8WEYwH3%J8kEkB@hTbP=OerW|>-6|LuI@Nend2<|~R!ShC?CTI9j#a|b48yvLH2TeBBK|IzuEA7>motK;>m6jyu64c$V7ZlIcyo~Wr{dG(i|`&1K?5sAnLRd~B^^?~*fPH1f?|S3%#sf}$IlJM#XoYyj37&4eE$)MkTn$nOFev0fMDGQ4|Wqm-w#LimxxHpcN{0*PH+@d?#<V*4li=VyI@~1nH40u5~XH;Ux(C;dibac?M0Q{{f$dxnB7~aVVLmwb*76dg_swqGKAx9z`rDKj6PxUdLpOm#u3Ft(l+07aGM2yp&xR260wyEXRYftD|_h*bF=4=C+$rk2z!CE<)xfX^y=aiyZB{?Pv4PC9>Jhs6Ari~)7B%(;@$!he`-+|MRp}EzuZ680S5T%&?^ZPrhqh}HaS9xslXRz7ZO`@jwPMrSoJF`Q`2ITS`|xi*^S92OsCRb0V20$b)G6{qY_F@4M2E94f2D3Zl@s-05FQW3S+th?g{-3V%rTTh6_dLm92>vzDi!B+dGE!(9{j*E>$!2s?Bx``u2@V;KYXk`Qf>M^;8K&5pJ;6nnp8w*M9=<pGm5ne-nr3EUwzn<e6cVq^?spNIMC@bd?3LF#b-t;^?ADx$yzvnYA)KfgEF7fYBg{Sq42z0CY_zC&5(lscF|v59G3j15G%bePa%&DsYEbL13wI0O9<9V8|=UT5S@)skn07u}V<eW;Dv*A^ZnvzXCX^w9=h&hyW%dO68SsfV10nk<*Et?@>3eTW=086#y5F;7_ady1Za|+cVm5|HumG1UcaT+X$rnN_~789~ND__nx!?qJQw)OYO8`Q_~sZ$c2wLU&I9ZI~Q4@nH~t#47?tuUy%_E0zUIOF!j@X@z-rp%jXlCO<Pn%tZ$D!&&&1uye1YC4`WFl#SV+?Eyq$)MxK#To`T2~FsgE7fm5u~35nt5a#laLE13vF1R-@$RofUhuCNh<sK1OEXpex&hbX{h!RQLY#7(RJb1)u=U{yvGVK$Adqe^`sBR!Y68Il<~yyyXzV4@lfLbO3POsgJ-*^(`kcy$98YbzbnK^Cd>0Lqy10kQkA#MdlLCJCv0spe2#+UlO_v}&aF1DX`-=F`f1hIjc@pel`+DBzzW!(!WYQ_>Z}FwMBS73gP!D4{p(c069lfXKlBXU_nxDxnZa2?JdVDhD6%;zu`BTs0ossPoXFO;N3HF<01{|B`$Q?ELwm33VA(10;ylu%w0GgF9g|q9HMFeM`(vBm=@{2D)p4Z}qeH<yB8oTmVTqa`EhJvRZ;P4fbe?=GLR(kTG!pwR2IG0(Ek>54ULm!=RoB@k%N;CnAQAe_&y9H)!A5DKIRcUafv93_2jCmqZg|6BlwxadL^7>{Pl;7qI6Ti}47AFIZ1(Z{Dda-GoX_+(a=^M42QF)d1|~ghMc9{XyJYXvh_`c|&=D8;=5v`Q<d8-Fm{UJGy_enZBX#R(-3`8_}Sv(~ulZDM3+8)LDp4iK5gJi+drD5aI1rps`DNGX$yDMGx|$pP-#96fCV~qGINocQ0xI&adsmZAI_?=Qw+XsA2EO$YcU5-R$0;dMSk9givd3=K17fZNNYk2kXqFLowr$v<&DXKjX$qSSUnY0F?gMx(5~f_hgwapA(=K+w(Dvq7`gki|l~W9e_p6oMU|l<RvYUIKx{;-YEQaUDmp?001ay$edETB20_{pfjf|^%>cyk-S_$ivC%o%o1~qP^NUX{MDQo989_5H*M*E@h5s?cQ&nG!eD6kOtaJhRy2Y%)3c2e^vBR@oEtN-*)n6ua7!GvK@l3mN2!=mSl999AOkU5EGaHI=UspvUs^8P3cxml0x7C92V!KR{Nt*WI3JRv++nl~vz0<4GLMlcI$<^bMIYBM!Fg9Fq7Pf*l~EzJu*bI0nwdXGRuiBU{xMv<H;?gYYa%WiUgBOSlVP38>~rf9?&MkH`-2Xq`Zthl4Q)tsk{h8Dpx+&et#=wqsuK_IMbL`Ql1r4B7fDJlmJ5-kZ9@Ds-lb<6b3<I34I3^o>1zF8j|lxJiE!El${OK3>d9Ya6_WYCe!4i|r1Dy~)k*s`64jpLJ;-_Kh_P8bSIs}9(rYEiiD|GzKyuC>oFgEVy(7ODC?iav@424$q2!+#oUk-OISo@H(VmA3km`<%WeG*I#3k>pRsm<N7Z@1Xd6xBL9G%XiUeT`g2Snj9%ThT?AmUlmNR^^Dwh{y}BZv`3Hkay{W@Zqye;B+j(ehTd`vq;a>$@Pxz>8x2K54RMWNbAQHb(%IYQa~JlWPiWo(=)f^}$tDqKTHdu&C5&p-Q7G71P=^{DUvttFW~Xse5x<CN5;SzO&S$7h*gP8Ehe}vWo3A#!$mRT9w;I30KW10O^}y-Z+u-MiSw%U~r!=t4ND_&J022d^5p=69Wq`G1f9V>)J(;8c~^36*^yhwd*k$vFa$6_uUc-U&5Bx`{bOR3YpzQ+IC5*E^jNSvNR<Pw}iXiV9oS33wa6b7iy^xt*^T2_4kz2_PcO8Is`|Y$jO_7b~<ky%KZpJLM<+p9yZ*^;vnc#a<a{*{*S?1np?AE1~*GWllx%g*adPGog2PG2e4Ej69DOO|CCQaRmtQt2p^^!jwfS!fn%q$hNZ<SD{`wz&hwc`rr&Fckki^&@hx^NQUbwZxv?lGfbgniajeqe`qv=3ih?e<P>>1R<f}FhC2VA`Lex;iB;wUNr4v(b);(h@Z?i7)zX#hcXJd*rQ*`3hfprUjB!qMIrN~oP-jA@DB;p3HWi)w8=Evt2NGg&c#>JCsRT01Exa&#;Ub$MfRBv;5>XB=}W@sn+`GtQz=lup{7{*k2<*`A@t~M?BdvV?8*}%C8>Zr6*N($XK%|{N9IO;R0Ej$RAC<#0S+PDxv`W--29YWCEXE%oSSH%_prKipIp%9Ss@&F;|^HXDegNu~B=aW7+d1_yvXW|U5v7huUB%tCAul#Sed1Flz%gfY-I?v0_hV2W2Dhee>1wPDS@a<3nuV_g9EmI`&w1MF^eZt2dTm}%_KntbIrPPhejkC7<s}lM6vw}KbP<{{97dhz_bCckNAJ|;2cfdAKLhK3(`YRgM0*OA3Ku4cVHP&lPi76Uv#I>@Y9_2z@%Uup;l`f2DPc2-m)6F^sNVQV`6g1_$?1QS*%PwjjD2bwcGd4(ZZ7HveAJ0Q)KE%<n_oP8=F;YhoK*&^gS`!DS$op)Y09ouUWX}Z8#WD=Lh$?kPHer^XL2<q7q^ZRgrU}c3uzE!#Yb2?{jUSQ0lP%O6*+4<9K_49k<;CX6>9&?xdM`8!c7`7=_H`~+iXaFc^ea42)aqft(ZFDj+GiYd2m{^odnwg%#Kl~IwTwV?nwtT?rBaOw*1P=sF3JX#Fsdb>Hh-Kb^7lDQ{jxt)X58z3gQNan^jS&2DpiHm@$F|6gi8er{3|}L-C?z`<hUgX(S>maA0rDz_OmeB59wny#tb4}KK=K#sx&5f?R@BPU02u+?#pBUQr}x=;zHC_pK^2Sa+O=h<>J#7ISTlunScQ^qm3&*9B-XX|9CB{)v%GY;(i!zy;qZoFEnH90hGT~hiO2rGi>+oH|t!2W&pV#rr}oO&WsWI&DOLHM^=RiU4?~587KXP7ie2vmNg?P%M8+3NSg%{1ZONg*<!2q744I(Qsob?o#^8#xp`$Us3?$0mfde?#O(d!W3=Y8(p~{=E_4PeRDFO;%;WT^d05jFqn8#Q^rh-D9ebScZe?`r5H=AeOqJC;%p5Gsee&T8?Y`?^CUi@`Zq}%L4(<U>if~Tv&cWo&^t~>8Lywuzg_e`TzLrHf;9ZPqbD$3^oZzyT$-B#prL#B;#oC0Mx%%LO3FO7ZqEYz)8?{U~)%83-{Q)PhT*+Kz4<SCyWBd8tkO(7t8+CbZBQ8F}R3lNto+T(=Obl~FQXWo@yc(LU5!x{xjy4-2ig=)ZCR$w3Y3xslRH`2gMlM{VaH56_{XynaiH4s<xkc(x`dY~4;?u-fU%bWkfq6|M^=7}%)>jYyM?aRQz22s2A!2Y9;i|0I%q0b3F)h)TuX_0ra>-o9Zq3q1A&QysrVi|cMn!oVKAE91%n6kB*tCX>C^?7@*dhwBW4g_v1nOU=7H_Y#&{H-q1On?eGX>ZtU?dYXLp)OX$k09o8cl#+&*h6ZrLYjnOU8DMAx`NQXDO_Kn|Ss3K7VSf6Vw>WD?Xn0u>+qpa`p4J7s=WaI3>zK7BmVKpj-?WNlDZ+a1|f-dG>fCJish`$nAI8$&(e-$6v1}3&>5yOc#aqffY0eaOM=&S4;dL2MVY=RRf3SPh}jR69fiV+=gbD25s%6f6p{UmS;Y`YEwqUtzjiU_GAz1roY9&uYzVTcQQyPqSP)l2Zk<?%%j;uY$TUndzmt2o~#>?+q>3hASl0jr}@wL?Aq(%I{s9@KpiY+jTvYXSavbK1mJVd5aPK$w&R@VoX==4bnunbce(1{+|}U`q_K?5!0}IL_7R+j_fFzQFmqnVsH*JkxSe}_HkJ*3yuzJr#tA#5jwL#W@%*h#*oy;G51wlzb$u$fs1qHrg&hkEEm%}5SS$N0h&{FGKtic#?@B$+HRmKd=#7uXe*H6PL9=Yk0t!nNF<(WU094s;T$^%|oOn%c1fzq9hW%&-aRR)^5{pF_eW2{>AF-0tqTtyc<61&AgG3LrXytoh1$z@izp%|pzmCM|q2(svmZJTdprpjMTLc%(HQ-T3d2=yNC#goI!&Ijj%Gj~Uw*a{Dibs$LFPjfxrW1KL5O(SS=Mz?|HGEk=mvGD2Vv$+O86VTw2X^>|(i3Kq#}<E(owjUTr6myC*5HY}QvMzRdK<v;X?7r-*0V%C-&*ur?ciMRjME>Xs_&ot?PMQiGqUuQ$)+;gyOA3T-jC1IOSedgyj9O(0}fw3d@uBMbA8t7$MKZkQa_)TdLJVRy{c~v*O<2A@g-tdaB5-?AIWsy;JSk|^~W<{+on>`RA%Mk;pHS16Kz4Mj%KK(QJ}hJXePmsBWsz}jzM-x3Y{F{Oxjx9dX>i_>SOuPZ43zTui&ZHMy?0WVn6e&u>A+@{E7}OBe}a1wJx_0C^Dx9ns_QQ0HXg7CLsd6+gq@+(Vs}&pkPHf@!aKV@fBDV3$4(R+R$*T$hIUx9JcP_S2h{(Jccssp-Y3Q%Mwa5h|*Ffpe8*Je@WXj0K50~eJu4&gRoo3l>e}%?&dB5Pnqc-5XlkW>uLdd`<_9Uuq@q!KgWO;(lNXj=Oa#M(D||YERYiICUvuew#g`6g60Y5NJRrAaDk3uboXFn1U(fs=ueFsNCCsFEVUH%EbIy(D_>8`vSY8!K1@mk_Ii9Y6!j92o{W&Zn9{*=2mo3Z%VqUFDT&_V+_48yXA+|rDqH$+6_jGH#HdS-RJUQ&tnI3%iKXOpaf|*CvLRq7iX&6=U017%Yd}mudN5o*B*MxIXNLjLDvpA5t>h^W_Co&YMc65+lT{>A*y$`qXb6GV1aPI^nfu`o-($u<$z~Sxns4M*B#^b9r_8vj7plZbUCJZ(F?TUXcT!>cXwzFt167rx9sp3ulKchown2NqTy6D8e}gdX4F9FZ`;TP%1Pu@AJ8nRyyQ)-PY@{9<Rz}EKm&D8{g+)8!yQ_EiR=Kc|i^meWNW4V7>J`fSQr9g%mwXS5fU>m!4dc=R*jC+!T^nfu|C{8#9IQui3UD%2B_Xv}7BmvlSgIK_m%+{-jV6J+@&>4d){yaaFnS>F!=jcb1x2EQ;s1}oF6A9c8;CO;)nLG6Kaa{6uB+eE!V{B=Zrmjm`f=2_`VoVWs15tnIG;j_a8!$kr>r``^nSJ+3!HODj|{2`cA`+H^C+`*A-3kWw<IeZ)l02Qa4;`EVnTDbUe`{X-mRs3rRsp$<VPce<jY9|QYixt79NgGW)E1UzvNH?*4sq?){QM`iaHIb(LKOrLyTHsOY+1yFNlS<b4P_-@^1FT-bakZmRN=6>Kcl-w*eBnV{s61F;q?!8>N9Kin~3d>d;d|5R}MH00pe8u^C@chu)Py$|krFtr$Q(6u?r99Js$H;uA;wf+E>Bt~l`(V4a=`#B=Vdt%G#|i1Xfua;-~qC<C;;Vl5mSLHr9_AC}O!P%nI&NxH%Pe}*L+*_`4C7!(HOR$6q3GRg%Z$zhsD)bOKtI)e{ft+~_-7|c@sBS;SpE8{KT)nTAc;ORu;3i)0~j?gG5-o!Ul#=7HJy?FMCsR&=+3P>jCg|)-o|LXeKDd?d;1bK<kc;7UXcOxrs8D*?7d;1GE#`?3u3DlDhDl%v%lBs_uQQ|}p{=0%;@{F*p)-|n_7vk#O9;Wx6s?a#5)lLAI{Pq=P|7VR4aU})HRra*C;UGGJIWfG^>p6kg@FK{_Y}N7CSJrWD((^=tU5-1w&la5cMf&Z>&E3FHy_*8O?q}gj<v;)KJoscE=?JW9wzWw|@l04A6}(#@jiDp$p0Ep7nIL+nZ{Ipw%>zYw7$XvQ<y1lDG0kpB6*d#}jS4Ey1Hk48@!BasCku4V$t4|^Fy|5p*$g?330+EbV13hk`H7qme$M^icM`C!f<)|kJ{EAwU@(o+7PwIqUH%E74L6SB&vga07{98o^Mbj4uLPeSak6Gn(tk6g#vLKiKJSl8oCck}dbTr+)gcCEU}*xuKo%hWQEDw8!5zm`6}sr@^2a9V%BBdF=aW&9wrVFOns9y`GI3cAC{H-q1+c(*`~lwGiKYa%D=QtI1AGNsyayO}5vCxgdS4i72cKcr+MLz%P5Spae~CKcl#`uez?d9??P%XRri%Ly&xO7$UaYSogB)G=&mR3+v4@FvIOn$F#exl)J?M=xqixuQ%JO=$Tr#<58-JfG$j@5UI?0hS(AtHVF(mc=QkOIpAB#m8B&eY(ufll<^<TI`6Ev5^&EhCN9aJ6glzi6Z_wh+Z_of{tQ+G=F3)|pYh*V#+&E?ug#wFpz%}1K;y<)kNE4qHvj6Di(V-$x`8g8v*E)4%3N6-~o05wz@djQ5~pac+JvI`l2&oxXLVB!JPk&u-NK>ztw-(Wc9k?;h;xZiy*QQ-WsRTifWOtWg=vG-+ceH{?2dpQk2zn9IH*u><Yr;Va-5jL)tt2#2qg!D@Oh<CP+GX#fDh4n)dC?(_3o$Y)_Lpdl=e6QZ=W{l5-5fb7#N=d*brBm)(b^3Jq6M$y{JzwdPxy?T(Q0S@W)%oBc96101-8vTU!Znr@L7F|?ovkt&ex81u1|`G%tT21~Ua;5*UH{(h0m2C#&i})iftIke!!OWV`+=C%_vv6$dKX!2=7N`#jj*u(K-C+5+S*6_U<Odxu6^>^L5`sHp1JSwk6p{vS-gs^!V~0Y#~J3IcPf{!f4g4#%HZn3|5Not0wA0367T9FOBh2CP@BOgh>HC~0&f5jv9fprz<w>OJFS^Vu{pH4_{FHsr%2yj9mwfQOS2B7)k$SKmv4!)O@WG_412ARfsu>=7b-%Pjfv|%YSsY<mbLO?=K*TK&e(Y8Cq@qvuzjEgq9BR$vaS0(T&P``Ezh62ebPVsbY+E4djBL~42$J@_PWMe93vtuMc8n1DZB;(<gFDT$S<|x1R>rW6!34PtDxwY!Wr{A^9poy2jv$a;Ro?*!*R?b!RK6H2W+192e+bBZP`-`S8I2$u#zuBac-UK&gjYL%l?ssmBOms+rJiBB=*BeNC)pT(_EAPOsbf<QH?_#i^LAU!bZ%L7HUhKCpkLR30eOPtNmGo?zKPdLwT~=ww!ZovrV|&pC`E!Y8Ut|{NyQ7k|jjvtlC(b{B<wUSaWI|oZV35FokL1J;@d?g<mDFLq;uW8cow6seU@)nv#ZZHVm}g`KY}90|^At3qsMEHLwMI)8f8Z;kL+w$3P8jY9HRATnj!I2jUKLFGaaP`A6GX1xUjp<mA8*Gf2JNGx3I^D`sA^JnD+}Rkm3{G6K!hV_p_x#^v1swG6U#8u9wv?Uqt4Z@f)?&q1*niF1}fC2RaCPDzI-vBQP4T%ogZIkxYp#F~7+*c2;P?FqR4eCmaWPFI1zRG>im`d!^o!Qi?VP?bro!jFQHRj@DV6o1nkhBHh1EeVO1bq*X2tS5;$)=fe1P)98*2t#>1&`EDtm?*bMji*MrN>bHPsJdR;#zqff47TfE*y>jDc5XI!9$uI`LZ@>73U-mnqDqUi6I1+jC}jp4*(3<_q<uLqa#rGWlEBzD)?Ra!;mu83zUt`65f-k-%U|Em*Bzheg<Uu*qn+PEpv(ml+KQ%H4)M#evW!q=*c>2?yB3NAW>YUbB)QG{dYqIWp-t6rlN{2IVQ)??DZvUI?=~R#WZ`m6yev~i)xj65a+|ZBbrU1J5F}#KMmSSUn)16z88+*KjDgNIb4-LK7rO-_(Tn58`e(q0<u8(C2LrN=FROl&LjrCdA^|78`3Z((C_b!B{##3JW+}Fl9GQGB##tual1AT7dQzHP6a#<<;V{w0ERoX4J#F%YO6Hiy+oi0Kcb?-2m^dBXWPd_jcMrH1)yIPW4`k`btqV#79g~3z7~Ozgu&LgKndkhc2a0$gMa(1d21YD3%IU_UQXMC0X5It=A#Ag9f=hulO+@+Nl<5IOZ(7fqf=61amQvP%Bb9+VDX067Xl7+LJffqL;G<z8H`<0fk)dhYHhQ>49dEren6h(CJm|;Pb$R_##a%wy2IeAC9eTo?ezZ6ui%G_AHYFpBBOCwW?RgI55%^wqKfQ5xDR!c#F-sd_H}d1dhm?@-uz~3hz#!5zt3CSS$^uh$qLL++@rV^QKpt6vURA5RzAMwbA{T#A1;ZP#UndBJ;V9SMYOI~>pV;UKg(MfSH)lUoyRUK>W}Q~(Vx0I^Ip6R?zt~UXAhw@-^`aCVWC<4b#NT{FFaWS!WdUqOh}Q=WCNUgqrzk-FE-g4zFgEU?!mh+K0Yi!xeghEIwwk2BqU@zwpvO<k*KNj-^5851u)sqsupf9F>DkZIO^TVF?z8kiUbq?~AyGJa;E#jO(-AnhxT3bh55*xKMKs9@&DOjx+ZZ3MVivrI`3)ceqc?(z*m!Qu@)#W##4pxUjIvQ<c2V@d<Jpnu-$Ed;NtS0F$y-Vd-yA4P>RA-53SzG<W>pjiG?+mm?schQk9GlZftYF8JBscc2<_h58u4C_Eu?b8+IdfmC2g;Ztsp(A!%ND6-YK|tn?C=IrA<e+OZu}}CJbB|l|)};Z(Wn0sWg0>4BJBe`E-Av-Ut?k5<Fs(5DSQ(qJkD18H7Q<1jjwmWk>}oP)BnLbvU&M>f(w<BrPttgrEa&9Dw{-<f9QEEk-e~q|NlvM`{_pzt>Sazd=oU*eA!#Y>+8cS4AFJ>1@_cc8nwVL#5fpi3vA><2NzQ+W(reb+iJ=ArD2~#&RhUw5A~d5Z}0Hez*sX6Xo1MGzQvV(ZoCI%L`EZ$NSH~nJWggU|%1UHWjh!x^BRCJ2%-hbK$rNW+sj~I<P1h`g>@PT-(J)7>|y=3w<-$WTzYggiUuV6YnyqDkb3ocr!{0pc(w^VQ{PQv*-^T4tC((OQTOZX6gKut9SrOJ=ES+4v-30@76G3>QT19NIG>5{Cl8@^rAYGwS<#}ekSFhV{^BIU7V1;1q_e5LUthnFrMK>H7(5}Qr?$Tkn$<1#R}1)U;o2HSg@nB?02f#y^f~=qVArA6hpr<a>AS_Ln<0pX2WBaHN)=~YkMn<ZOt8T-`nnEjm8ygP_|NJyU>(gFE7(M_;m;hsAB_GvsE>rXaBwiSdx9`R!h(r2StHmf6rH0e}5k!;Cs`REB<NH?vizOfl-A5G}}Ztx|r>ul5WJWF!2@{T5>T${1>f{Y_wNz-E`EEkJA*rB2itqd)o`?vR3#nrDP*e<ZrBYburOoc`9%Jx5<zY?k@at+#UR<r2dA-_R~#C-)bK%<d0GzMGZa69OV-*63^XXA95MeTe>)s1jq{LZooKEXx)``y@wH-&s;9TK7+UQBdf@~gg_dj-f94&C>B%=8LIf%O^Fngts5^+!C(uagop~`wb9`Lc$*Y+{p5-Ea=6AhpMS5?B&bYY2>FR8`q!EANP4bhKbt&OLR6l}^lptz(^V#=u>r9SOF`Z{w#pW+mv%~wHoJhF>yf`nSJ95y%@i!TEcf{doDPK|jj}M|Xu?bsekdPYi$79npDnrUW1)46X;+H^TNSZ*?|j)k!kU6Vtid7dB4_LhvVyBrH%JazGn{bmRuaRAq()zDh$_rZgzEZDU?V8M^yB-(CNV73Qu|M-x@^e7QH<C%`Hk1OZixm%mz`L|p9~(i9A{S<5_KRVjgE&Lt0h@p!yWoW&TtmBH8-+2LWi@iAx<$irK+73H_hzq593EsYo3Y?dnuzIdI4!!OpctYR#Cqs{ZvIqA!00gm9AYwd<;rUJ2id-+fjw#!jWp!b7>8!UZNjmHi|<piT?{wIZV|9Q4u(aE|m)HCr=(ucZKq*?no3GWIB~LKskrohsakf6QTk@)Jxke?B5(kD@yYMS<;84FW-Fb{gIF?=H(pHI!Dw>cc;6{8~fsUYbQSm!2gB1B+8QNDiJ!x367K?#-7Yl(7q$PD`uym7OEbm@#?08HU8ZJf`Nr@NuhqEHu$bymLp<8O~EZ8_#-?;)z_v&!Oz|S7)%0D#9R28hmSyW1sY6>yG`VOqhYZds8TlmxG*@G{tCc%9Tym~<nR)njn$RfG}I>ey!<UuQaL9IvXdYg>=GK=IgHfMaD%X{zq(Gu``WFsl~u6%=;E%cizSTow_K@mw$Ji!yc|{DuJ>9z1pD>PSF|aVk8OLT5D3KNB$i2Htl=h@WXoDQESzrcs<zQ^y@HdYZ`j1_QIt59lVa&#QR0O{QqIX8h^la1_RXqMNTeynf(^p)H5DNS5i;BHzfo4JEY7wv=`xFG7?qaHHRra>fQRhem7{pIy5;;#@B13D+y-Ix0pS8eIin!|8bMA3j77_*{Tg&n$^RFL-rhQqOWf0_?<cdHMuPqZ<ZUok&=Bj>Dm0wJTl@5D{HDQ|pOqX}O{<muD(-ZF_cf=#`0YFqua8<OaK;kt`~fbwXtk?T`wVUFwcOr+=N>S$*^2c=Jh|FEZ?b^_Sl$WQYFE#_#M?mRg1N4cBx`eCZk`-WzR!oM^cSxK$1sJ#%^qUO**8FhxReT7+r0@=4%TGf`09$T>~P8#8z(zHc@;YIM#i;;o%l^g)uvyEX6k!g+lG2N0sT>}P{8k3CJg!`oi-pc+MmxlQ$=q>dB~V+(<o@6Uf>4oKufA(nPpZg1@lFM0=qQxd=_)??MohWwMe~Ea{qCVEBYXi)`&9dn2-8!LuPDw!Gzdl;R%GOw|Dt(+(L<%YbL!ag0fpAda2`Jh{YiFc30n|{Edpi18A=IzvK8v$qK>WK3%NH8*#@mgkAUv5UUR6TthZuP$;k8r?K)9juA5+4CNT^lz9BA{6fYbF`HM>tHO_qX+KlgD^jLTyqPE>*3J`(#ZCOe>W5?2*a$iMy_pzIAdET>e>Y-J_5Ip8($T_YA_3Jf$FPvX5b_=FxI|8>X%8UbKEc`hG?hsRIg<v>czwvsJOX!-qs0Ye@OCmv=pA@H^wn>t!{cC~r2=cQH3H!9A{5$+NaY+KsSCNas+4W|TGF}k^y4hKI=$0O0-}ahj3TZ?r<=9x49nXRhQ(PjvxpS6++wr|X)lPI+}<4|gPokV6OwQp`{8;kf=yFPOQdlgK^?Jn1T!+^<#vWvUQFeDooL<-6ocjMp7z{hz(bXi)4)~DsPp}{U<745D5cmVa@9|gJI+<8nq{uRIf>HBN&wm>%J&&;K&lAiOX=EhKR8YRPCl2fD9@UVI50{l<P{t68UgFM2+@x)LP%V3-&NjC#n0!&U8lBq$3o9d?AkHW0AS|-Z_2)DWZ97W7^Azh(Nki1hM2(lqG_d^#;W<@Z}L2p10<%7*^?h$N<ASCH(Gr@o7nCx`dixCWu+9)u2Ov*H=r^{aO%cqoZ`R>fBQj7l>BR7dUXmUy$K9Y)z~B$wJKlomd6*Rv8-JlpMo8123Ig6N9FHH8V|$15%AE>SJ86%5iDVsB}j!IzE+HgpMnCW{gkNv@0G&SjsKi!)j-^_9{hTV-?;we=vJ#^Lx*uad?FSfy>eBjvP=mA#~Y>ab1hfVGrVR`PTG?jbMR?sF+W?6mc9Y0-Eo|AkyBqWy!Iwt`9yX%4kS5F&cUfh9<?Tu<h7~;W&&MC=^n30N#ott0#(GoK7LoT;{owUH8MD!t+hS3r5MSdm2-<|kB+1%S?^p(Ds?z&8ekSe6Q;O=VuP>@{==fEM+6SF&%SEm2<3NfumY`co8z|HjxX1|&HWou1qlJnHlf@$(e)VR4C<PkX{1WDfmVV&%_Nbsl{Z8M*!zdl;3YZ+3#C|b%rVD3jHhUT-o>)50yB<G4WqZ*&<T#J0f^3!*_hu#Jw}5QxKWgl2c+ip#EIMCu-Ip7URC+y>n!5T#KaLv<uCQ;85Yv9dIqpVF+3&G$e&VDvmLz=U(}8`i<Raa0IU{5>i*gkGu7snfjrDikBz2;cwSH90HUHitVC?5`o*iw#uiwBL5Nm@3K>FER2s#dzoOKIEvW#6+9J^8kC9oOWXHn!KtjlIX4ieiNY5R_Vk-&L%-S;)yathq9Hpqe#jX^(IWpwQW4YN6s4rgNF>doAi-g8Qnr9!7s^nMZPzvWNV~)4+QFk6eK!9B8wx5gBa9^X663~T*hL&&Kp%SA;vxmh9Afm|a8w>@R4540$XqDc&qg~A!+Y+#VVeULyBwIYGmeK6lN<X!qLwo%loVWa0nnsK%DwMl8aPOtG>yZ<>Gh*294Ggn#D1adGCdH}kzLyR&6;}kk?;pr*?*<Lm?~n@p%%$+>(?&-)3^7G}m#?7rvtdhh!h2(<ZfeKX!9nWrqNPN!$bFsfl4APn@K0qDUBaHG$krk%ay1ZnW&-EHR(B`n(c+?sOd?BE2Q|g#w>O|YTrF3%jsEtogB<B8Py_cNHs8aC8!t5dSwvfA;Y>T6(eF#M^8J*y{1*CjzT;7tvD>-aM9U?)dz0A-Cb{$63<ZXClAY7pWN9kye0+MNCjH!d^z|fl(^O!F?5BwrKMKu@CCEn(&aqMBj5Agx5g-#S@s0~?nTm>?JELX#Ti5<|@i{7S@VL;shENh)p0zMPd+Dm~7%d5<ewYb3*<67f>;;%#X~UQ{WZic_?z=DL0){PmoSQ}oX_MxXHl{)mwtHybKM#lEJYM`>?mZ$OpUGPv&V4W%C1AZ<nT;!I{l<5$lJJ0U-r7zqWYOb9VEBtZiI$O1@#hh05cc)ciLR;AwaavX$I-BCv)FW!+nF@v(**Eoo7qOKKgkt*t%SjYtiUR>&y#Dcbo##%1hZ!YZN4BTfx#X<qfk7+wIB#gdXs3|>Y5RGUuQ_)aC!RwO0UM*KJaz5Gqt*nG2_qye+f(U4X9CBS}MWJdmRkcn#rU*&?fdOkQoj+j`kRBZu|qIs}#`&Cvl>cxJ$uIZ)S5Xo&rVg-uX2i@JYuswoUB0oLB6f@~A}2agolAkl_Fjqkr-c!T>CqUxHa0JHc}ippU|v%ij3w*yzCX2d>djjG?ty1_#e$dmGJAPj3|r6p*>86N;u1)QwAFk6X3~>Ng&M^y%IiYGT-#x<vXGy3z7FkJ=C`x1fz4O%eC<SHR&qz&)cSe7}OD=QyF{P~<z{Y!2*ekCO0t@A3kF1x5AAN1m%t{Vpx8Fi|0gy8G-0b9R((wX6fv$Fy}3zeVTLgPVpQYj~2>9i<Btwa&2PsRXk~gAEVJij)VQ6Vi|Rr1n=~paoc00{;=$Q2wJFzLXYfVV<~nxWn<vc@!1|g+&%y*DO>jJhb)ppoD-O&iFh(&ttd1&4;P>Ka`>M$tXr^YN162?GISLOV8KSyMta+pyl&|M;K7~8H_ZN<G4B-{EB_{7t2b{-3}wR(m^?xSFxH*+atR5@(x3;EYk~+lS@c(8F|j@BAesoo8cew@GQk|MVJ+q9*#3c%r>Exih9C%#Cn7LlUHR;sFUnXE=u@j!9$Kk97ZShvK#3yiel_}U<fF~OURRsDssw}{3}+&Co-T@5(qr-h)Mr0fJ8%iOQ&_$9Equ7B|zV9A89)*0B{0`CSz6za6j9#1hL(0B}9>iLD3+^B~`WFJ@?09(do;1sof1-IjBJpR8Z<rFLX}%lO#t6_E6FX9zAlhT0MbbHp7$bThDAI-90hwO8-gl6poh~E%(jOJa&Ti&2<(`sP)f{|LlwN=ZexdNCnT8FD99!qb<8MhtpC|!uMRAjA#IdMiw&0y|B;`L}^-kxFWFdDr&glt?CI}t10j)RIUAz_9!~SaNW*SvU+G>dl!PA@*9k~mjwP`P`KD&yBUGPezOGxtgUTte$xlBf(rE#xgWqJms6CDaHLZ)w@LqNQ%L#(aJSgSkpFmc17S~@ZEsh^AvLL`HR?kA`{YHk%@z+X>>O#8+h|B(D<MqGX}=@(TXqDFywm{7701!z)yW*RBgI>aEMm)=q(sL9fcVqg`#*vj*nUCvqGi?}KyMgYYG*)@kxlIv-1%6YLpNCM=X1-!u=jJogrN!j9xAW~(G;#!rlK(2NV-1&vos-V{K=(qv8CSap|%9}p&Wm*^Ok5$7kQ^k+H?3+wD%f10J%=Hv^^UYL=x2Nu5#b5!e+28*aRO)5Wz-ae7E4z%otWi^{@FH@V?ZLZ9&$6M25)y5RNe4FVp7U1o;#wO7#mbtuOzi$G*Lx2MmWKEa?($fbn=@%N!;x7S{4biiJsx_k9&-rEVU{Fa4i=UBi$O4PbB|(vNE;e$1E<?X!cJ`jk=n*5{gCgibvywAgbFRIwb$fvD5STpRRW<$^ep4ZSEX8gvs^I4(G_7y_6-(a=jw2Z3T|x*g2k3AInBxpkOo7#|oqU&gRM$+-j$VWkLD3zBP(c*rOTq4o+5W#@?_P7loYlvyh|>tv1(iRuXjS3dxWdb2o^DiCHGid&MpPK$a4ucu>W>nB6*G~g5NjE#xd77`oHGZKc4S%a}NK~N-#H$0oi1q)DsA*{g9w)|aYF>`-m4KEaEnThpcM-;%s;dCevkFtVx^FKdGE=Q9*@LvfSV1y)Z1Y&G3(W^NIT&v2jA#Um16^-UVbXdBST7y3(Z15bBf_1(i&^U>}e~Ag*5i#uplc6?JO-YEM^+B!=yr?1W87ox-qgB)Fz+{9-xiv9wt-zDKMbk$OeP?2K$xlA8M3W3HG^Nx?>fPG?BHpY49Kk=Sj)e(#TAwDxHKEhKF<Z4cSx4Nz>rn2M9MjZwtpn~qf%19lfdZtdc_@Vbp)ZBxpYp(ZJ=zs^elK#^?VzML(IVK2)06V^iQwSj#M3vmLt#HtVX{1aWANf^y3AfPeVbI|RmDun(@Ewhc1_z-Ai8<Cbs}!OK;sV3gn6ARVwz35JtA?kRus=fyywWw@K!h46v@3mn~OC}%Gv#ZtCx0GM?+{?jvV12o<DR^h4*GOuX$c51Z%5IP%{r6kaAG)U_XUU515J$#Qt?)w<fpg!|~-!fRl{(ujPpB+hvQzIO&LG4#~-mG`!0K&bs^=3B3+i>A*?oiuKA5_u+`Sia;Ux#068{Zc&`mL7;*1otz)mlVn8-?9s2pZW|Fq#M4xtTFX5c@;ayCWi#q2tA6VwS5HZu7ZTDHWg`mO4XGX|F)au|Jw{ZdFd#}=^To1|N92-3|Jq^629Sm?YGFl60jc6PGdJi6wxWbKjKcHls8;XhQuqX2pK~zIk8TPi|59f)(7n{%PWA!B%+>)e*H*$Dx+T3_T|H+gR>iF!1vDsQR87UyaOi5dsPHALrt1OZuSg&HdmIbHSutT2pm@NiIYcp%Gl}fm8_&cDrTl{4)`9qxFTvA*XFLmdC=MLj9!Vk9Gols|vVXdaz|dw|o(qB%RK4RVRmhV-bHYuoWS+;a5?s{QQX<5sRpIADdq0b+J!~;w&S{dM1#So9OfSdsm-^T_=Vb@zNIa<sciLwnjvFgoL;`37E?YETZIS937dZxh*sD1aA*^NeTq6MEfRf%Te+y&N6q?!#S~8N)5CvInq2`07{YkL8>K?_ZzKFB2oD$747LrC9U)SLw(R4g`*T&j+fIDQu@^M_b%%uu1(n@|nHX+ijMy|RR+?v$pFsY*uYtx%u?Y6)I)c7ieFhv5(_v%r6WaPPj?;4|Z<E84BCx${QVtL%2HDpF~jn!&78O-2<PGY>rO=syDVTyIUJ-i>gBbqv&X&}@XwwIRV@g579bpsK}0mxq67e%b=pJpYm?Bf@7(8^g{QZG+smEf0ws2_Q@@0x&isY)HWhGy~zxCjeX6gci^aYD<@yRTRG&=1wPio4x=H+U@>Ce|i3JByf!<wKfEM)(RjQ!&zo<W%`&-{pY>`4qk|ict^fWPtuCLZQB?Xjr285)5;&5A~`6T<i*w`JOq$jYjFzK~nJeLLfkK01zfhW=(WGNhxxs{dfF0DQy5Lp)K-#wyXbkAI=AdACHtftE-0qd|2jVG?Z?j-8vyG)-;tcvoicwa~KI^b}G3{Lg}UsK5yMs;SDj=<vwp0hO5cUXu_GQhUoz`McY#kZkgBo(>;?{I_SRUTk~X?md$MdzC^D4oZ_5{g%+=<6MSA;5KNaDyhUq1Xq3AE{n-5la@edAOarxPmGqv$pZaaWer&FMlp9>=MLLNA4Mu|LWyXj1M!JNwfHUuk)I_p}`X4l(|F@urRmC;@I`eakqlMP#0-6A)YAqct=J}7<t5Y81W&PQc!-s8wA38=^A8#4_E)5Fbf+B(le<eV9%i0JA_B??K_Q5w-phC3@eAJxWVoVo{Apr<iXJK8#escqjP5Y+2`V)|!oZOt<>yX!4EEiH2EjkupcPPS?rZVHAf4P@4N<$?mUnepo?(;Fij-0+Mhj0*NIi>RPbI`;jXE%^0eHvhU4=#K2p56LJLd_UVlm`LFZL;3qhp9_xmq6LNSmfLMg{|ZjuhCaUZnS4zo7W(oY}$K_n7~6$o#yrlWn#_%Sb|NyxD;@)Kyc>tDL$Dc;uksM8uvS4i|-tcOK>+BcA`Sme_-OXMOpoq!by0WjkTkm0v@o6{E;jyR4Zc3Scwzc(yGx}S)C;L!HLXrpB~Osfh~7a!MoW#U#dh&EXRSy32V1Cb@O=qMF0;?fy04ni}c;|;Tsu{7_To6>Q|S{8M}m|Aua|brGT_DmVU4+I#Y~<?J~MZvO-4<cFbUN=vCjJFyv4u2(7LfH5N-eD&VLo-5RwWM%)^q!~)P+HN+m|1G0Zc)fCeY;8#GfWDl&Zhdq&5kUMYjloHgbwgn@Lf_FMsO2_|HqX_b*@29FcXK0jB@`HTMG{p3sk!c42f&PpjU9%w|?z)2Z&ghO^WE&)D<Z(#UCLCpKkwCNrBBX{Cy5XanKqrdr*k9PiZT6Lk%gv!A^AwtP1hJW?@eF`{GLPnc5OHaD9EAA0(Pj<(-qsKz*4bEjF$yykugKT~S^OdY+N4Vmds&<6k7;0dQgv*<%j1%6Cw**cvJ7P3%jDFOiCg={g=#Ct<GUV-X?0`opO`I?sIR<EAm4l}h)pqjz8=tB$AJeDEKNJFP4X~Tqe!4#LsI0b!`<L5KCxkh1udW4N^vB^)gAZVPt<ldXU<?Zt+d4Gn+U)&a;JaQG)(Q2Np#!)jtodB(Ux6HQ~Y@oGGqP3Co-|vAQWOa)@bF&ox&C)4fsa-Zoy<98lA)UN(egW!25){<VB4gclyPKzO?$7kDffNIhqYMr_sRe0HZpEM&2^XL?%8mh*)1pb|p<x6DEUYt!5HtroRITz8vrYRC?PT7Kb2Y0*#Fgb^x<M1&EGfr=`$?LDPH`zK4f{t$N#=n4ovz4A&g#lZF>mjRQSb&^}El8%}J!pn26$vIU7jR{7i3XRQUBLF`9^^mCz-YyaJYcpSI^2_1IrY|I!?PJ;$60MIK9>RA+@P&U}L7scY%;xroK*Z5@4#L+`!-oX^^epL&w;Nt#+*FYL+&;<RPd)#KA95%jkCC0oJBHmO2L4<6X6dG^lV;uz=`+>yE86uns4&$n~>R!C|x(2FI+(t=GOG<6p3t>Lxs<pMf#4Te+%4*&R?Nvx%E~VHs6@|{NC8yYjn$8I`Jk5+w{Ro>R<U+)P7DsrIGnZa#aXtl9&~HH%PNCWehWc|mX&~OzLyZT<QVZwn6s2+~xJmhr`Q*i%GkiX9?qCOP(fB_OQ+dAq47Gf(ro#IK7Hx;K89X*-N1S%VtEJ@K`KG$yqS|6ov$XKm{_FwOxw%eQ00CC}IX9EC(F(TRSL5#sfJsGEOHvS1NkKy=8$O&$sp12j-e$FGK}^Gud|)|@fY{xZiiLN9HnR4HN6D$y(`%mb|6(v@RRh`Huq_N0j)VnbS;chSx3@$QSs|~686c*fzsz8Ai3wl+-2JBZ+BWF$W*kS$;63pQ2X5c-B;d&?eTgpd;_zn&;NLH@Wyc#~gYppMWuFIiASjB*ZZwo)za%GxP3WX8_X9V1P+=7@xwfM4X*8$x^pH9LUwT_$RfACUNWD<%(k!tVDUhakgka%`TmWj;9$s1!wTgt?(X$1}E<q^h!ELa>vrCjU2`{M%Zm^n#{UxZApmGs?!d(d~B^?idt_6h$8Z=1~%aYiajCtYMGjdl0x-oT0z-=acKw=>)Y_y7_-5X#RkuGU&d5)K#Ka}LK^LuEGL!q3ok__9Ez>0dSsETw{GL?mXBb!OQ$YurJj9n(~lKmFu)On5{UOHkH7H48W>*acA=-agNMxpg|+TQXsf`BV)9x>=UAe$M9%S#u+4e&HCrIF3)1~7<vx<IO6z()cxchNe6lZeO-E%@Fgx~5QY-B%o^Yf^njHIpNRVnl_oF2`jF)E`nd002VOJ7XNYA~!@NefQ?K)c%HCxznV5yCu@PDCluD4XgT0@D@%OY3mH1XI<&Sz_R%RoDIDJNXI(?H0JFJrfFR{hm93@g;5C+6YB9a3(+6yc;IXO^o%S=ilk>~RLaqu1Bd9OO&T%WcDPsiwyG9Xt0c`%35vB)Q~#5?TuVgm<M<UA)w9ml;%k!$MzVus{?dx5qouiKy)X;u-zY?Z*N~T#Q*J4qUoh=~N&4-3MlxwqwdmfN*bX3|x~U0OGM(yYryhf}e<|xe{$FY_8E6vm;df(>Y=pUq!m_Jo!D8=NPh_fT?k@{i>IXR^_PzromO@;ZJrZ6Bm6lRwgEn69Z3B12w6ARksso|69k(_|nV@=%Bk8hM!Vp}kIc*TaNXg1J^{WMZaNpTXKI3+6G^AX>?Lo}^Vb(IE0?Jk_=@C?3x=c~*dIr)^#c{M(r_L$wb}Rn7-D<iZY%;Y)<nLrxvZe{TK$+-Kl$5RT1vG&Trivc1Ib-IdA19mnMEj8ts~4T|VO+|I<P~Ta$q6!4@CNUQ^y~y7lx5B%smBi%|4N#LV5l6d=qOWq#5y)DvD$S~g$JH$1XiE{Ssy`tdan;2V}(1)&id6xn#R=+$Nq{%)4-&PZ!llqel+3aNFt|}N6ObQdMavC>-S_}q9Pz(u;skRZZ`*<2H#4vMpPX!Hzt!o<<@bgc~)IZpI00X7$Q2T5u&HyZPJ#V{*+Azo46@XivC0Uj(^1QpF*oW;#^_OL0|+V@e4Q!*v7vEPKMUiOyJX~BH%vOvC_F-xEG-it3Ou0)060Nz{%gmCVXV1!z6^=ZJ9c7bqq{xDf!b-tl?!GWutKH+p1u;fuwJXEn1&^w5hx&i1MICQUt;e2^dZ^Ls7Ud;ZKs~UOD&Wt)=vD9F--lh)g1d12AwTsur6K`#52ww&gJsnx}@4rfESyHGT~eIGY9b=@-zcq=vY;z{_>VX#GKO+eCSNf%V@*PInR!@qSWzXzJ9j$3Cf5KK5sHdRiV|DML)P&+f#_A=Rymipv2<dnsydG954XKie<|NY9oQWb~Y?y28{UHpP3kbHUEMmSc2}x^Vd8cnf&v9kM+wcPoX<49pC|b7QvB3pbS3&Oy4(5?Sqg+c3=ph0HgKhKa}WVbY_whfarhwyYC~)3tYuztY<eBqSP?wx+mimn}ORcOhnte{t9Np{3A`5Mss5SUb^RQwhdIl*9w?>kyZrMM7pGXV2Ig?qd2gT+qQJ^UM4yreZ#+am)Jz{L)rRBgF1%<IFJ@vi=7$o~P(?(t8BuF)L0qy_)~k{ql>}iH%yJJk<LfaCO;P&a&-(X9jcXK`h-%E5IM3+9#vcA~f+;9vE+eFD#G01e>r42?8@6i-mIFU`_wbZ;zB4@cH}jli3r?1a#0FoI5jFb%$_Y`hVWg0p;#{KgS3(?mOmM$$bgs{_!($tCJoLK$>FVV=AjwFF|kF_sVH4lHFx+&Z2E()PTu2x3UwTO2ma`sTbHyE7%g+LnHWZTiD6huwY+%(-B()6)w5@g4#Dg<(wE91yv7h{z@3Ef9(Qo`qSdXcBrHTZL_!<Fl1a*&TP+6#orKBZ-5@J|5s#u(>{eN%snf-+qT0lxH4JuT+Kvpw|s{K#b{EJLG3=vO&B<6MiO)yFFkpS7u$k?tj8x`zw&Y3cseL{Pan0wQv)NYuM1`>)(+H0d=+S$3gc%YsB-%WEz$-{3OKAwy}qp2E8&GcQ_-xI=hDc`QYRnOcv>Aw6w|I<2iv%VomGmnZs6|7sCknwd1mY@BwxjTwGlEnxxv8?b-xx1Aczf}*Sh|~7Ab(@^a69O5|I7C3cUgn?Siw}1atvHvqie4p~);SpXTT$Ot1>t7o+5wKDRF4hZ-C1e|FenBZ~z1Eqb_d0k2SIbN(?+F6O*5pHHBfw{ICu8Vq#zL76YwAW}%k6BR@3t^6Uk5riCP%(jg-Ro$}DyWH5x56ro|6KO(>$Oc%+KUjk#!0Imt!5Px7TYv;KHq|%?{B)r%j#Z(@HS#t+{0zfXGw3$uE{8dnvog!qnu365^I@%?p>FFUzbAwX2uUm&DXhe{+1M;t|M85FZ+q4~d2D`#^Vp0ctC(PX<uKf4_XIsO&<Q;7^clTbCwhR}rJ8=+eLki@(9k<Adby*6VsI)C@<K6QOdvK%c)c#TIVYDag1kwXL06|guqkHF#wKDzM;SCNwP*NvSk^%;lkpi?^~1e3!e){WjgM;H<Bs9l&KqhSaEHeH(Q<3pVg<c$CMw3NfU<Rk@<Hj1^$K%!5Ksg;0h!hOB~mtyrkrQp0wsdRQ?U)fm8rv$D<nWA4GOiZGjvdxF_iZ)Ev6b|C?5$aTMkIL<Z<*Y8aNcouTrY*$`NC#E@RDdPs=lzC#VX$tH^GcRsv{yfF}%#Eq>lqxKn-0Wq+{J#vjlmKCze$8%HHP>MA@iz`{?`14esqs>j5s5_765b>K+ZS_MVM`$ff}mglFTSFls0r2Lv08lX{KKhqy;M{K$jW<h{i;Ovhk_IV=|wMq3;z9K~EiA7BnQu)nd&<q<mjv8%J&-%36srrqS7&=@9uwzZtfc>O2i*27*3F+IdCIGLE=zO5pumRF50(|Mwv3gD<gK>t`XEPUyZfV-W9@=Xp%fd=8lYo~)l}!Sa_YIBW)o47=Wazn-7pc=HW9MITdV<TCb1Z{J&AF;(+qA`jvpL2trnnBd=<4K`$^n6W87<uD^CASRu-NJ5LdrG<PanGjpDbH(mgvA_zvOuZ+WYfqKJW~3OJn1Cv!n-f*b<o<W4mXc#*#o5?-l`@8_2_7aDbO_+n7_jtPvdRz_A+E37ie6fv0^_%g~VnT+tq6B&B2LGJ^j6TnQ0~(j=rfa1xBf`O*R<bzTH3;y;v^>CDK8%mML5p?RJ|Q7}>Dw7SvFvMI}AYX-fmUIniQ21bzTqvpvOgOi*9iwXqFCRY8zQRTL$wI{P9oR+!P?w)PPLShJTb|efwN)x!1!iB+kk=rZjEoFaLn2^?K9PdR0O<O}$CnL<@!^tPV8E?0C;^*-GD`LXhQaGfCNgqxbc9MxP0Gk4<1+MPf8nRgvis*G-!Vm=^b}lL*;vIOAG|%L~$8bR#_eSb*$)i=rHyMR;VTUhKupog4>ZzogSENgq(yW!2S@6LRMh;TS(b!<K^@@hY!+NOdA8(K<lA488Ir#HSlcFF}I|ht<Gf>*t0^Bdb$a#4Qn&c7WPED;%qHokcVluF>TQD@=tW;u-5&-G)=6@TAkDECI1kF0rQHypB14RnZVy1sZs!Mp?tzqzgP-XXm5%~&Sz+5o%N|{nA*~50N55WARD9%bC>eej2I2YweYWd0wwxIb+l&lvDWwzZ9YeW&X;!urM$ka!<g)-J@XjE?+txl4!rse7*D$D4D6pC2+#1hzjdF1g$s(CC&DDGRo%t0&@o!3Zbq8%msdciOjJ42rW<$u`kpmzNMT6?;hEXDr0m1H`qFQ2PFwl3jOrewP!en8}Q5@NX-5TLDlxFhCJU%JbzA&M87Cc3l5&31!Z7$hYC(`Z3}iCkYH-!ww7)f%lyP_po@!l1PPXZ0VT0dr_~gDx;7sX7v|GMuA*ZX_kd6{=u@3NR%qaVBVts6cnfP!8UmJ`lt?usEBJ;hYVy1p%23hEacll}EB)2ZA*{QVGNNWjB|aM!T)oDKj2Dg=S!XP$jcou#qX9ec~KmGn2AL_9ehuL<GWh4LfeTO5Tla;gVDVZBh=^y_NSDDNo$RUJ44CcVY1&kPCYe0#k}wf&^}L#-+K^F&dG)Kr=82!A&o*-L#8hk<&tJR>9-8bVwq_H?B{BPMphDh}Wr<$rY7!;Gh+q3la_31=2kLIKxT5I}Kbi5Z#n7Ft)u0y4Z3WwH!2J)N-NlmDw4MgVY0*z?I>?FZ1xUa?N6gi*z(WA`s58>l}uL&2b%mu88r&DgCX;_~6h-PDA?2-nJ!N3*G=uFdZ!;Yp6SJ8qmd0xKYW=VivFD9gMh=tQ>X~a?ah5g~z?l7R{8F0A5;*e`__%y`bj-W&oX+dDkp2Q_g#$N_xf{^|wKXB5~*hLb*fMgTA(+2!4*eZ$){b+c-W6{5$(s=g*-=UcSrvUdof~4Iih~3k8l(ck9179??w#tI2A%0sTT%Rbnrc3LALI<o-LJlMfd{97V*qy+>TdKo1p~g$U+<it(%h{#ZZBy7>^KgQGy-R&nHwIs}t=kjV<snxP*e6B<ZbIw%O{!Rw$uIXqzDh*j!n3`j-C4cyqpT$_l9t87k0K2~I60lZkJ!@>_tSSp3F*ASK?z2VQO5pN;x)?g%7C~SEHNt#76=ubR>u+t_BQz}~rO|Gfq<ie+U8p;rw^ccw%P8)F$yfrQ5Kib3Wm>HiS-ejiuG(TTTyvi&U6y&%}Ci_PFtRo0rLkRzxGAiB9i?j^)+ngzgmJ&x;{#L=*?Yu)-MYhb-Duuodw8|;`a)4`5mS3dcJqa^t2X->`1CGU;<s>(G_57bR)0vqZB{@*_W5~d>Gq;e}jwu9vP}TO(|56RPh8@nW9O5#b>b)^6f@%URzFB(8{4nE`WcaacE?u_`Vk1rI9+2}Iz~Gs&%7$BGVd9h*&tQ=Dl<CjOuOwkM%mGr=xZ{+!)tvU_w~DW^nY%JtclqhrC)noj176c+xAtlpUVzYLa4MSs7;`DN<gqB3zC*c6G;|s#ES1YWi1-4j@L}?olv`#tvxuP`{Pwa}$?Olt_!GsbTkl*9u{JOa4YLC9c*HUwXX0J_FgZoby!ab>8j^4}uF&KinkTipEZd7?M<Hd@Zv;D<<1n7Qb_<h{4zPrFI@su9Hg$<kv0k3FawW3`*r`aedJf@<*S|`Hj~O|wFM-FbiQ4NtJ|Z*sd@V%o*(U73-dl*qj~FsN)p3L;FJ9O9t?Ur@B5o2j$5&XOXSWk=1O}T;)q5p#L*5zJMkKN%i7nK=I^F&ZRfNRgAE})v>8%w-0}s5J<}N#`(0gmqel!Kf@N>y2O9m^cMz7JIq_%^l?0cE;kTZ`^iC)HWJ)q2U6lE6GA+!l`uvk#icZ%vDg*q-@1akERs?&4R>{G+TmO=8@gPv-q$@bBUV%XrDRb^1XwK$!~&<N2N%IcHYB1>xX|A2s5usI=<9CN?M8uMlk${(rb(MR5b)A`C{mVnaw_Hq$Drf=+ADP-6lR5J?S5KM-+;8ExQYKF#WB{b?NI3a-Y)g4omQwCR5f#gn@-=3mylq3JTCjWktaYgz%bHSj)w27h8L~xSukcx3ElY4KlBsSboc}N<QokZ|&uE9Z7ZYw)5Hq%+4O~U$nY#Y}|>qtw4qJaP~9+j!^XG$=DO=4C4AYwI3B_%bHN~a=He2g`owAa?S=yV(CQmAe!=dE=<LoZQE)Qi@EL3q>_|1{X1KF?11{15^QD&#hAf)mpO@+B^Qe<{Gh$kSK#jkxDX?tDchvsEw)L>!k9QkO-1q*5V3VVLUd(KnhkP_e^{4>rUOj45^o`xnbgD~uYECeNg%TO5otd@j2XR)jtm|HeO@L6L05W1t7#lapYVAPEdId&re=uMrP02f%qGQq=Qgqme_n9%t>)o~{Gc9tFGc=ZtW@ZVr_%{d8waFG$}Ut4())R}inI?@*zh)PEA;97i5`gH4@%LEYweI?l#`*othnrWp6ivj=8fJ%F^5gJ0?eAJ|wJeW#S2WZ~4jIwY6YSzcZXr9L@tA8gh6C<e)LI?`jAeSd0!q9?E+_#W>nhT4Pv8~~GFh4XJ`nm_>@w8`J8!yFYK(pSI*7ilR{jMqp+6J5mIF7(59d(-`hO$vOH+xQMzrArKg;3dK|@8F0|()0aN97V~J8pyur+;#DQw^(qIQ9BGu1;XVGRVy4FnfHZ0AC{uQM=<$AQz}kiT#{``!XUYWLVrdJgRSNKtP8TnS%R!VyJi@%-#9-jnSIw*(vI5%X8tBB=AVEk>wMHiq?9(~V0(uz{q_5GLR>D)1VWz8N)Wed=k<|SOEqRJJE_l-*uxS$y>4``ryi%F#<OB(pcynut~Y}<6u0P*MWWm?2b^W#qX)AH(Kcv*irme|+N;>lSZ*ehfd`oBT+p_m+++0EFFzf5{Xbvb_N3uqstr=JX;U1X7OXQbJnGOZ%p8y1<A}E6NH5}NARzkL!Wv|QvR(er!Sc??_}j1>#45M}y(hPV03<K76g;vsLu*YQ(9yCmX+`IFJRvn&@zj%FQM`}9G&p9~fa&VRMsdELW~6M+Fmz)N6nR$E(D!3j>RiaAs5n1XP8KV696qRqc$*@13=>bGm^PX5e~BM8iol(hZtLVofV>ZlLn<OEj)bkUij~&)5jO$n@@`^h>fWaR>#X3yl1Y3lQ5GYbPSPEgdHqSVg<?E!wKPtOZxl7-xqO!$ks8bo&w$nNbfFJAX+zt2h6y<fAM^N{-*?WsSV^USp3l`33;nKCu;)(RwHa)L=mdf%c?Bm6wm1JkG1wVeArx-T6Vv7nK=tU<g$MD!<u{KPu#in4<w2ka7ekXF|EHP-s#w-Sv#Aum2>!SZ$bdD&g(&K0D+K1(m(0+=-2#A|Gq)?;*mB!}UZYZ{btKPtCbA$=Fy*I(oWM|3*A4A=)rwd<z!Zykbbv+sF9t$aIV(461{6qiL2H_(@(!}d401QVx>a(Sw>)-+RjhwtNRFZfU;>a3*pXw3$=@4SVzpoN5`PJIubO}#F;yxSAsCz!P74{#!6CZp&WSb<e&*s&*cbQw?Y?cu*B?-CcdG565xs?2$QzH^faN0U(7H(T@(A;}z6vCtk^OUeEN>HxT(jKtin8OnL32~vkaes)j6r3me%AtGoYYTm+6b(WYT^7u35Qr=g$CNE1<xqGyMs-@2I5k$U$64Pp+;1-_j-|oxsI*pGox`(jI(aYLqx6NU<eQHS$3hJ_?HN<J80B%Q64{^UE(BNj#aFdQ0lM!#SU?hW@1RM8hQ*j*txL{Lj}oa0-aVLcmgoSqwh3&qqW~v|5>ZAqgf(r(e~-_RZvbLqc37OHbaOh)>t;}pvDlm8Mb)tj;qLGCM=`Nr7O>e{n)3HHZy&yI~EY)i+h=_27+)m>uCRNqIA3EKCE>zkKSThSo88qn4q%<XCQ{AQ?Lq1Nz?K6DjW-^AS=inI}w+v56P8&V@QIS&IF3sIt={qMR0s1_1G*saMD%i(SsZ~aVYN>S$r^|93?dxUZg3Mw2QG1&#e@Y;ng$WNa5sScFmOpApAtLRr4XK>gGTE>ego)%z=Z8y;-QNMJr<S6G6_9vaLRw|Bu%a6&QogZS#-#>CE!v*O-a^6P0IQ=0|JQy?73cpvYwA6$(I=l}g9aWPtP5EI@QtcB55!w<BsW^l$j|>I<}S+<^&N_^Iy95G~WNe;dNap~oiQO{pfQpwA4Hp%$5=|J#m1d#gv$*p4ENly>zU(vQd}{4VNLmEY*SXbyWBFEiRxXhe3~;Yy=;<k#n$rcG#(gPw$>ma2`s!cp#_h*r1ACEa{m${X(dMpD>du&GEYXr-d6>G_=(iHvaclf^Ux0jS;v<<q*y;&u42MS0H``NGtDm9pAP!Nmz+gbaD?j92F#33x6lsdlEbH@J};<R1FKP2!6-A&}w7$lS;|uY+zO?0P9JH^?E=lxnSgVTlhUT4P}A0B+(s$b0K(x#jiXgdTv-z=tm0O_7vQ_WE!m1LcL`=}x?oL`zNWAFlBaerXXQl$~;iYKu}Rz}hHE1!MObOs}LlNw)J-SqnmxK07B~wlyWwIP0D1c;dMrT(757?{mts_^#<bVTWCx6#5xnyd90QZ*D-Vax=cp)S7X*bA;Q@Sr}5$EW($Ip>=!+q$R~>gng2&AO);sVzRfr5lEJ5O5aMKVs}bEI-^Q-X>l)y?7g{_lGC;}@^Q8igOg%yC&iuTBy#)Y3<o_2?6kUJbI??{+%~FhARkE)q4(%Y$R0IrSCFI5e(gs%l%zP%CaJn7N_o~@1q{p%${Ac6`9jev#}HxdgFS6OJiFr-3aDpJei|MO`fz-H2)9k)S3n14G>!urS5jdV@XysH2jx#rDTqa0Ya{=hr3UAK7#9TA+G)LRAPHE6ihN(d$GSi~7egcdrdmJf)anw%79cSKZ~JuPrv@V>C5sbR))#j6B+oEZ1I)F6=S7MBV~bhVFKrA`NUbsfb;r0F6VV@g35E8rTp9BuecY6P=p2gE1%=xzut(G&6JndOp%y_t)oduavFDJLScp>t7~w?#j^SaFk);B)ShjM{aLTOhP!7-zvIYUwt_;73GI2n|Z}sq2?SjsPnp1XE$CUS3jcI$n?RAIss??;gz(ikKaaJbh6-)yfO9@d(OfM77^;8^+#a2mmn@!p$>9~2C?tUO`tvU*#K-B0dpqEzkMBq0vlIV$_fdc6gas4J?a2V|!<2k)kdpHe05&i+yyHa}Gdz`TSmBU`jlW+k=rkgjpvMbd`1xO1HgJ!Jx5_)z8wO~(@@sUaYX;EB{HyiC3uj5B|KzRPzeqpzOf;~UFr;%YZ!H=73DnPtPJG6lK(GHpn1cVk3Z(v0p=AAB+$~tU$DOTy21e}i8kUUvpt);mJEqC?HNoxJvS(gSmG21{tOMOQuwmx6W1LXezx}WqMKM-rEIsiZs0KnZi^pwB82t|Nt5osgI2%rw{7^p<vD2@(Mi`#knoQPe2o7h}sk}0K>Qf^Z*u1ypG03twDl>xB<xdG~{y33pJU-SJ!ju8gP;+za7X4pSp|9y3SZwew3^bZGfz$#hEt)woi=dY$K_lp<j@t-n$z0MB({lQd-3L+xwY@(+9aze+jHP^xCx%w_m6+rqxWkqm-<rHGoe>9jxhDEmMrTrl*Tz6;JT~_ZfWqu$eFo&%3;Y5kQR35{w?fSX5YxkCW->=UKSWt0dmWfeyzw+F|=c~^fTvc9o6h;}T_tYWt5Fz=3`IqV1{G9vRzH|34=R*j>{i;pp0}(;Ni5ATWU0Uq#bsw@bEB|}HeO7NZ(aG5Iz3Tqo3p4xG^ReoPG}6H6rL)Phj01O347xww?e2HqoO{)MR_2aWs>9?CD^2V~h|u}C1zx`4yK@fRzvrvYQp`hj$$TK9GA8-b?Edtnwtd-hv%zoL@0-<CU!%G^4^=m3I9TVw6H_bNZks-JPj#E{^*dcb7N8P)bPXMdmB<^P_rHG6^ZEHxUd#7)wEUpM#57UDqTG))D?5MB2fN*EzeM%F)u$s7vy3OAV^Iu)&s_l>AZ2y>uhMj4L-!o?*B@Nr$`j#<L_FYh;6Jdu=bA$Ax3H{R?XMUDQ(QWgPk#kM*UA1CXX%IaLUUvcf5quI#EA)icIn<!A<|T1V(q?)*h7|yn2#pi^I(<?({!>=^!&o-)b~^S$S1;rLBKMb=+Jq6&TwG|=_K+9UxniGxoA2M5IPm**H*Xm&PZDh691d;>!3>Ht*kiMCPEXraDy+MD@$d=x>&E~80OU+)V%W2h+L9uuMX1kl@~~5Z9?{HdzCElEv)@Cf7xY2xICn5=6^EmeG;e}yJS2Nl?JP*qd0fzT=gOB?uG7kh($(+$Yd&2IJFQA2k#{^_n@b*0Fhrz&=%2<hB!1Kod#2R5b-oWhHzW|U3Vs`awt@qu<o+ctB%EzYH`WUzP|bH+{yjy?{RY0R*@oZu*?&oYq=zRu3ewA`e(jIa~xpoT>T+Th9SRB-FI7aK^d9&@b4qMutjlx>KyxXuC){)Xuzus`?wc~wMBUh`T4PHb^P|R>;4A<+L)lyI8+x+oS=vsNMTi&p3dF5Cc9G)mkeaGXu&+OBgCWz5*Q{7xI$MXlUD-+jO18Xt56|fV`C#^BO`G%$rT!rBCHU@h*ScBJV4Ju{ZRq=<9UBbP9K>1{&RJZ`8n-M0(0A8LBthzPWbHa{khfNl><ye^!%}0hW^f0vL^FlI1w0<2;=*oe_5Y5Zoc}?6$XPfwYcS7?B=?SotyhQ-AZ%uT!9wH?f=i+RN2?9R+~-Sh}~9*>qAXmOBo`z)xgqq6Y{nd@*ZL$9tWCEdPqJ#J~lo+tPktM{jYX~DL_h?d<wk1-wvDiwo`xK*1|}0fr0u!XdsAAAnfz8L=)IT$Yg?6R=f(Y_;#UC1-oSKb-TX5$sjA3A5C-q@@k(~UhRq%8wz1eJow!Y2!$H9=JtGjFr(>sVCOT1-r~R#k$tL4vv8rRTZ?|oFwOsiYDFrXEH)e`K4>B;8_o61s9sqjRCeuj-SBu7w(-OV-uB*29TY?yv9Z)-k(l{(957D1zUF1q$O0=^Tt|`kWH|32gqG^aqHeqLu8EmenC-qXjY;mu{+>dR3=h(2BhoNWUxn3!CyUtVI)&S%QOD@x!yJMp)6ryJyZt%l<9t(}0~aj7z&dBiQ%P=%P{fH#>|~XUkm$9azVqw)M9&7}&0@p@h)l-_7|emC!`F4mG7leqr<qIK<U@#DPx-=0a-p4EWa4c^_3*)D+(J~I%<@Vx@c>bMAh3y529Xa$rTn>MHh!tH3nsIIh@4JEw_1IhD^U#%QRr%R?R6)}kvb^6VlNPm<^7kf+59pgyK9E)p2BpFITLQf-1f&nGau%<u2On8SM~kFW#I3*>`qnn^lk=mjv?g=xtgRQm725*%A_HcGFeDW4J4FmbX^0KtWie8C}V((c3q{5t6}6Jp=45g8LlhUP#Bb}T_p=7bzLZnfa{{7Igr%oT978u6a&VEl28~XdokfjQzi<cFicF7wi+5Z)oXweLj#Gb1%=_#Y`893s8u1WCkqsvoG1W{_PR7m7m{Y$NOeq79Sx|C3Ccn<QBD$(1xqwJQBWe+Iz^e{Xef>*Y6qkmP@pD3F^B+=U}YND1qld9>PlU-2B-^lA)2HbP!m)tWm!;A6jBWniSulL5+H-pEJz(Ci<k{A$^ar56Y1m#Xc_GyW4Mq+6+j#bGzO1|tW?T`3DPKCRRtAD;6MZs3Mdf-u1s<fpvf{#m0>I|p+p-bj*A3}9v6s#$5WAMBy>&>NFApDAS6sU1t6)=WD+VeOp6Jqw6SidDRcq=1OU^L04y2|N5c}CRFzUKALPUflE}}d6v>j}7)ct16o45K7yxJp1VIo0_UO(77qwGEYVl>@!H*zT2%n^_15|UU16lqT#WhpoH6hdY97LO1m*TVWjr3*Sd<q^N-j*L{(O!WPLM$`;y(kcGZ-+?Ox6XG8a8EIm@_=eXrMemE{`^8wv&+VeT+i3dQb<MXi&}TCi!v<=OpEFzJ9U<kjdYaSS&)W>lV)VVjKcg{n>3eX$Wg@2U{JiFo@OCmVz^5HT?d*U2HK{|3jE1_y|3{I-hIJWA}j{y)Zr6X%P6my-y)Rq?K5Z__N(<wb6k#3`!}ITQKG0k(+oDQT7L{=jy5t|XgAE?Qn6`X&70V5)wsa7<(_Iq61m*=vOV^zjQXzPZ12xuS3n)9i<mEqVONzvS2wv>EfXS<AW=s)ei0jPS83J$_aM(Ik0K3tU=iuK%Z5$oPd_<TyJ+Jo-^HV&6X&Ek3)p4-*Z5o_0+PUK)V?(t<DR5V*I^=hNjo&m4zezJzM+l+4@6EY*zuyrIsKO@#FvbYpZM(X9^8en<=8?%vhS^@3g5DH6VZ$O$k7In*CKw2U7V8m{5Alh#tuk}Weth)l3Tt`HRwZw|6g??6oEc#;H3#_)Mai~eA?|4IEPK?#UOP+#-SG2s_bK>bw@%mt#1||^rMgsB{4kvUDbRzP~hR8Z2O87ltwbeX}9rpl(qK%{1jL_c>~)aN-3y~Nl~nk4Ql;_4oIu+NGbF~=A5V&i02OhfUHxi-28Z3e4|gEG^Dr9Cr((bH!%H7dQ1uP{xgpWf4i};#hynK<`m-}NUp1{#mr@ll%y~w?&Tx}1M7UW8wCuh_VOjQNcJnoR4!fs6TX=?8{d}#**EDNUh;Po9JV<_-wKO&r(qzK-AjJTtwbQu--h@{Ia?>rx<}7WP-)YF0Sw#v^j=T+lD9by)(2sOWFb6bg0~wuW3(*d>h>94AiO$w2fvL*S6L|p54<+^&>VS9FzXvR-1K$Mm};kwH&Z5?A@}}2W?xp8G3l#d!^$RsC?ep&xKR9CO-yBMVRrHGQwb<x0Dg&OMD|UY(9S)Ep=tDQK%a%8#v9v1W$H%toXDtIT6h##TFYNE%nxL(<N%7llLFN$KBuvZY$n7Ql|#)+h${s*aPw_NgQoX=y?D8Q?-__~kvKK@AqBVUe>hLTP;_XVp(I)uBP(gGlb-z5yrkBXT&L-!0Saoq*}6tOvFb7DdX-y>SA^T!Sb7sJ?L-O8Vn03sL`l`tO{io{)=T}vfNjc(C?F37lE)GJ9QFGKP8D`_mYvmZ?@+7h8`<8Gk`fSlu40Zdg6xzRT_zlf!kHsVYi`S2bvlpGjl<=_a7zkkLwy>TQ!<DZ{*9e+LDo<|<*#?cVE?cAjhHQ-nGA2LO_%B}UwEQISB;0gm4pn&FcQt^o9r0sj;yH}V1p2lCTkhS9dty>TeoJkFLJN|qdTr0i7W}!<TkMg5fe<_X|1?F2lG2~g3;1-7&5`QyB5$`n>T}pijdJIZ#ubUTbcpe{<SEhsSbM;*OAeIm@?+_qmIG5bZO~+Ab=QCA!mJ#A#1sY)|?JD1=u5H;&L)1nH%uQGd-Cke^7oxpz=FwYXUQj8Nu{2U{2n!qUyky3btWzX)a*ajW88akLr#ILbO>nOG#`LKP%6=bbNlY%A6e$Fl-|EMj@mYB0o{dpf<L=jL%=CPOH@BlV^UbmsX$^m0_>}MqU-v_e2e4_yR*>X`U2AzPJk#^&k#GJq9q@N?-R}Z_wn$KWmKoTWS*qJ^=S#8F5=MUx(iLRhA9^?}hMLj+aN>XYYQsfdFC*-tK!ZJ5XV)))kk?@hn1uuCgXNfSS#KZ+8!_<dRh0_hWi#CaeV01xTF7N+r{I6f5g#mZU7#vJcod+c^14s*xqtOf;{IZQ{&<!g3vlutRssaANEM&~W`~-SQ4RTf_X@WY8Dyl9N_%0^21jtYnX+yrK(7hyYZaBhbQ&bPIhx?+fATjEa?P6^u-H1(!~%?b_5NRIdUj?z&!rwXv0PA5>F17h=e{97FA5feQD%)p*3$mlf+0O`A!@1np`)r{@+J4n3`%dqS#h2oXJTKczV*njngZLy=V97G(z-F$7BBOJq~0qC#<iX>-mxB*3r`@u^T#fvjWPM&HD|BrXVe<kH)2!J}rTFpbpXi+3PB399&~Q4>XjJu}YU#2&?PXNqr|B*pQjEvPP==7-f>f(T}8Q601vV@{G8{==eZbef^%8zikBM51Fp)oXqWWoJ7fJ5v!tl}Okpm9R-mDUE~C6nyo6=)@FoS0vQs<J)zdOeZwZl&fhe*I<&7bfBp8LF=)X(V**kbPlN}qwhFq5HnypszKHjzoh(fG6*|>NNtOxL&sM4LWE|E)@X_%<4EU{R8&-q8McsInuZsm+}=c(nMyazkBtigJwU{UvVv~c5ze1}unZBZM9O?t&^?B?<;kjy#Gwj1m27`s+*Z99IAh3MT%Y$FPON28OilWaS!FKMU!<~qy_^m>)&Y+8NDho8@;l|_dbaz}Ag3xuqFaW)U7~Ea*X*<^Rb34nuMEUFU)RZ$Yx5RU^3Qq0MvH#q!dQ3@soC<K=02|3tpcF1?2wtutTNWvn&N*soFBB^)zA^Q=>3=J7+r$7+_&5O;r?&!-~{&84rKxi=NEZg07MlxOYKhv*sSvHu|{*e6Z@r6Yh-b4;k6)(3<pyT6<M+3oWLA^3<E!1L1nR%L3eEY*5o3%Ml)P2n{>jqkRYJB_JjbK4gxrfv$g<QIXN-uXghYlz*Bj7x~9x@;2+|k-;p1*1W<>MIN+wSFvt!pl{i!B1W<tumRnfNF4JLZs7KDAw&5%boAW<ECDmyz$h-#!JMts)R;=;}aphIT;U|?x3w$#f*E>0e`-u^5n8B-(D!s@6V_ijcPjye@Uu@f8qOlH#5eGK<0&{%Xf4^b;bKsWYz??OR(;r4Yb5@utpG3-PH-5fFxhvOTZ(FGK_hS$f@Lq5R_GoQ+$csflNftc=SUg9{{y7z@Ov_m4QYViB0%Bv5J-kT3LHoe<e(LYo17k5xU)w5h(H30=O&b&O1a%%21o-?Hy$DLi*`17zV$uXk?{XR+p~D*WTs!pAz^d7i(0IW+0o5}?b<o=6(Gq2W(j8sXn>_Gz^W!@)-`yL<ioEf<QMw?gkQ=|FQ(kQV2Trb9O+KyhS`w=9%DPq`V`{mqNvEvugWW05CZWl~iNEnnIT7=Mt@ArlJh!xRJ~MD&XBccwJX0jXSMJS>_8R$UWNr;;o{`Y8kW=ed-W&qU<#M6+&|%78=`5}yJtF5sr`R_?hvS4_^PEH2-n($I?cCF+I9D~D4+azlOU}n|(D=XdW5zPEC}*)j5#Q;<1>8B~k!L}3h0r*;<=V@s@49EnlXVE_to7?)K5Ee`iH!sMncr3JBe7u=>W2~)LvgSJAUEmOAxE0Sn>b;a!cp}Z^ysi~T9<`q=LJq7Szp=}5ZJRoNHGtlCd82Xhy$9ha^s>lJ-68=d!6Bm<rx6}xGjoST6&bTLI!@Vk0iB~Fx?8Lefgch7rh1M=W0>pV<48?u22jo6e0C&$JJvy1Wc6ja6U?Ngg4Muy*+ceIKmmxpWz><@sO-?;o@T(rTM;;hI--1rhddTQWzl~(lvm-gZM$zK7qi3<#?`;5n$lA;RHRN!~y=zvV0x*bMyLXP`Q@=l-aXf9Y2((&u5LEmRjIMLGlX+#CUCSIS}iThFfqJ0HFh+Oe0N!c3=||CgFhkWp7Z;$B=tiyCc4eV37%&r~n>s*<juhoR}{|IK8Fte#Nz7!CoQxA;J~^U_j>B`9R3ULSP%0Ajqr(&xj17L0jWMl=n6_X*c^Ep}isyDBK^cAd)nv)Qk*pZox?J@%%TCT$%F`)Xa-h?sVc+!OOqjB`5o#hV5b&PUz1T3q@pRh-6V3;8YtCa5X=<lS@uky)*2Ft^;_0>96_D?lnjD*kbzQi78S~a%utBodvV>jt)*&{l}ETn78_Gqe10d=h$)}J=B~pG8TH2SR{NC7IsM^Kd`W>k%{GJ08NQ*@ok0FFQnx+_2lZg@&Uw?Y3MWfgfV&;?C?ML0HmDFCmev+nNW3N#Qt+Ec5*%TY{4k<pjksuD*vsIsNHEB7;UW@B%tRexgVe9j-HQ*0HwR&XK0B@Ii_NGO*2G8)&XW;$IyS;wDtR5XeW{q;Caz+7F~B#S%2lKXEoR)Tpr~)idE{3)%sVHAK=<R_mpnSAx!dOLX8wMbk*7w;GdYgZ~}_#`E^RWUFg#R8oLg(ffi~3{m?xQK{Oyw?C_w4QK6OiQ2Mbnc_bULoZh)qLbJ+LjGo-o>s%4s9YfeR3}d!8Y5C#x+`{dhatmUu0+%V#;2#sl?}@S7qk&432{Yrbcp-svH=;}T9v8y5)ne(?e$#5A0-s!W60pM>P9mm3dp|0&OiUH>P51FiM!hghli-6s5iRH8J}g|_=cf&dSCkyq=e^!&-I4)ru}9m2jR8(G-K+~@1DSt!X_jgfTph1YL^XNlgW3OBjSJ3EwTfgiwqntiXx7R4uM(8Ca%nci?jOLE#Mjv))RNgwCG6v{D?5u*P{yX8B$(!?>JSIpDmJ&(@|Zzzj(8jt0xlqR)hIdLP{=;j52bI2K*^dkhu1r|B&(&wNo}gS=}yO-PUqQ_>^`FXAF7UJd8>+}a%;sE*WbEX7KYLOTa$<4S!h5eMMIlhLxi$W6M`&YuuvRtmv4G9fF@7zi7A$vHHW%2QzGOAq=JAnUdRxck%jvSnEG=_`|SRbtt#`3!cb1Nq8Hv5?5L)<9tgm8Nb`D87<H@cIObim8s!kqyD?b-P^pc<GCDi%s2rS5OA;V|St3!e4D~-{crsC{CV!Kh6vhC1gAUqsYvsgn)$c7s^fO<((jxyS56g4IA7AdTKf2M|EMLP1nEqa*<H_LMZ2N<OBH~B!C7zf|IFt{NQ-ON#KNRwBOoFp<jTj181x0$1)4h_E=uc<UzB<4CV@^FpwEXjiriG{~Fet(pU@1ndkjUvdOgU67>xCj^>Y0L3IVdIckiA2*Nqvy@(0ie@1S!=;G%+@0z9Fg?+YtDpQ?R?$6>>V0*T93IJ(&~((*C@;87$<2YSWlpIeE-sje}LN_hf!<$?QnH<Z9@-ELx%i)INBe`hHsIPGVv9dneOuis6vk=cP*QYXXaXL8;rmWrRupUfHC)amKav11CU#k-=Cyy}ik!S$Sr&fedSpEw}WaWrnRuHIVx&M9(r^d8vE=&@?~Wj4yUBM%&HFiL0pQp@DN5Rz{*Tj90*)-Jq|w$cR6lG2^}@_{`xV#dE%_)t61tuuLGfGc#Y^`qKdLh0{gvFNm4Q6_a;z<S}b{?;k@4@Gz_2V^6DQ+)oUYoJA$uLsFbgTn->Pu7(=2GSx&l|BA{fHWnaSV4~7?Qx%D$<NTpKHdQN~>h%vu)#L&J?v6wv(Nyh}U)4uSf_0kk1AK#nGJ_Hk1?CS}WSS;)2@{&)0bkQrRb3wgsF)3_xFPiz1yDyj2jf~0FJfzz7-)PVA!u<^#y;6Z%GLu5<h&rYt~oiwLw;<Ci9LQa(m24_3#ckq1@+@s01dh*GAagI;K;LI98Ll0s>F_8qqG57mb~N5C)&Sfv-I*h)wH+nN2i=1LhSn)6S=V4J;pSJymMqP;Oeu#n}y{1z<Sq_FYah?0|)kyI;UO)T!_yz$@bcCyUsfQAuJWLr@2R%?aD|2@tL{yiPkN)FwRZxh>>cPe}TwpDbKYL|LO#95nIn$<UEjH`-7BktI;2_H1u8U)bQgA#oE1vIPix|n+E%{+wc~Ki`U_siTEy0I0Gh!y=dr~#MKGj<3Witvh!XYYi1#o0U-farO?fwhmCHO40A>PcjuO_r_W^Ld9yJP^!crSQCk5~RjRYK>(XmdB&@DJ0_Z@2qUvNr7gyq9DyPR#dOFq?IJ|!bfl<v`5{<O<h%rl!B9~l;;fS0cqFJ5d+|Pjmlmh>0p>CdcJsdDv54A7GNr&yjqha_XQ>8Zafkv39^OjKq@|`vO?)NYL0Az)x6nq$SNkVx3{*u1cPV;zUAb$%Kwj_1a87=(-pLrDY;^`^KayJvkOx<@Ka%Dn7vg3>|bEbZ!sw=aiW|d<#?-Ae@lI$xjgOvim%LWeE*_rPW8mQ?(>`NXRS!zUth5A;NP-|2X|7q+KKzmJ0B$JhMapF(-aWk98^l}n*POw{c?^~P9aAuPeiEifmiT0oR=zo3(l4cX5I%tk-`aE4<n;Wp2u)ItY3?*U9DTE^L86DHeu&EY^AE)ITmk8I{U`BlH5*aze8wc;o(ARCh=S?JR=GqnW@D3-MH(P0<ffl0<#QCS*5h@7h^3IrySV@#7dh<C&b%Mi}c0D@Iae5Qn(SB!T4$0xIOcj5e3MU=+HVDdv<;vYH_rj*%<$DTys<}o-DdHU}>bG6ojyQ6Gw^fpgA%5^U?$k%6@_X~*fqKyBfEeXJhlarDo6{H?5m2?kZ3KRDd0c;_-8(w#3FAg=e=R~p)4Y^n!L9nER3_6*gSoa3`h+Q3$xHbH&U8*8zp&h`=p95~cYp|9?ic&dt5q=c_aAZ;>V4fdO_VFIq$M`?`nTb(3Xa+1dli@7mdfy|mUw9ItJm-#js<IQ7{)LJ&|b|)3?rV!UpmX|G3}<*EgM^h2}uix@u8^xfFWvRxO=>bMq$@9G$-B^X#9B*2O%`mJ9zc$fn5<7)X2~#)?NU}O_EgERwsE>T~5q1R?au!Apf8jG*!*`Fy50H{!Cjp=O8P)Xo^9_ZHES;N;m9k|0_L^Rl0K^o3kBg95#hjTCNqA&2vd#NdswBuY_WH%ZCLQnL{129dHEWZKPwlGWm}B4EUG1Up2KA&$D47&L2cCJpAvEzl?wm0%yy{B8AI}&2$M1EU+ceeJp)W$Ili=qJ@~Li{X>|gP3mIzRhNvcJx)~(jV;wPRr7*(%42UUhg_Sa>t<>8V#`}hG_?{vq?|AedB?D4iiYZnIE9B58g8Dd|0w-5UV?dNQTU{X&Xk^hG&AVr`f>gJ`xwvO2c)j@eaoLi3xRU7eUNd%MzsklNC2-a?GX-$NF!&m09n@z1cuy^F56x3=Xvt2MT0~a3Dj5QDiJ9gH)>lO3h^XbLI4~Id|WhTk~|L+I5yV=)#(5&s4qP44>F)!kR=m1fXT?tPs5LN#Lr^kA(<M@M=;6dz&jG%;8<}7FT#x6xF-da^bG7jcH1Nacuy|vdC_|3Oc7K^+f?C`Rhsnz8`V8qB5OH=&S!Q<JEeHW+jVPoVV7hv_NSFCaCvS{Fm7(UjAeg!NZT^dgyIl%MLWrN(CmKtFKTb7`}E$Y-P&Ml%_8JlWqdaLY<*tSSi6BoC5M~pV)@<fYrDr5eUj{XMrAt?UR>%@*do^MIi7aPURl6qw%b(rNJhf4^&9SkBYvCyQ$UW=?(eoTv7Tg0Bf2*dMPC3pjV|&<mpAARz_|02<3T|1-Vw-wWDKDQldn~g7<@kh;R9H8?N>$R<7*DRr->Y#TwnVY9hK~%IFm}>xWv68UnmuhzR3)^?V^AkbYM#qq&1Xx}^ap0vsH~J-^p#QaACV5Xw9Tl<`>YsMcHr%hm%+HmVu<1KNuQQfUY9;olBG0SXlUy|0u_{j?}st#N?`h)8R)C52VLrc_<@ni6!fi#VSPal9Ex-?qwGQN^kbYHJi(4f!dxUbv(OCLI?`5EwFf0kr`v<0^HFM`eAv*vz3)5dnIEKMYYdaRDoU=0z)6MS-@U#oHRbp$(O@bk$nFd`_k(r^P5tQdnpYgy3=q&;=@YlZ<zMI)NF6<}RitTa9s!#)8`HNtl<?nbmQ6(<S<yUgZe;bgcW$EBX=Z#3RzhXt&|1w<|bo)y(sLHFElj>WR|Qm;8w#t>Og4LPx-P<u7mgt*Hmr$j>KIfpL|a6lX{xP61DsmgMVA)M5mb3G^eEay@M3+z_UjH%LrXM`rR`zp)~4uq{YNZ?PR71eW$CU;^N^|Nq(>>bd~SE$hT|&eXPkv4Eu8!9u3wPn54QS=!a3>@>@o^0EW7^G$JqmV+Hc?!Im5*~OYvj!C;@PVQ@)5e8qht(5y46r|KpmIqzy*>~uRhFS-JqOoz<>_z1)TeD3IEPep$NSp{8uqVp_zyjj{uB8wpK@1Ku$t06Z$?t807Di8#0DAy>03R*F`G`n`{32MHAZdS2x;#<nZIEgA-1V?nQY6gs6?u??G{WJf_ea9OD52A`m_cDo%2oeKF{F0Nb;ybz)-JT{ck7@K#(jCjMrD*y@)-D`OURuVti8LpT0EiMDXAD|Ppj!?a{z!8Kv2NIK?ocI>_p%o0AZ+bAW7jcU?zlvfP(_z;6NA?5Mls>1qvDjtt+%YRqCT%>5r6B@+HU2>Lb>>9eIn4e8}b-$@K`QpQ<~qjNA4jF-=^`d-|m4Xi<E3GflH_9xSe-C+f<~d1tDBS`TC9L;9ID%#|q4lE%Xe^TUY7%BnE8`Gf9YoLDhs5e%A+q13U;8fBpTQc}ceD{_0<?n0HP$DNVRz55}}`vxbZXP)^xoKDv%t@ut|dp34CGE$7Wk-ilcr=(3@NaM%{YjlIFioFS;(8C7#a+7bpwM#+QU$wpP{QFMco}@S$TPLsIKgcgL3M`D(#bP^^FMqro9bdnw^thCkbAn#6eZ|TnQBRz^`&x{6O!Z22lo&+BKoumz$A+*C_UjGuhN_xGBna|y$qygneoR~=>dyTp5oL`Sr|S+y>hdEwSzGy&;7w9|-ikIP#1TTO`a<^{?}THttSl~m{z(o`JGmzRL!K#bcSCyF$!M)qZjy5IrDr>c-&%{$y672F_}+wJ)@L0znj43;sN*`mOC5vq2w=d;e58hP7PZX*)6f!1@DkF2kr|m05tB3-*3dlxScydq5^`_cD7xaI?xn>KA-Sbs5T+ZcvbnsKb$d;qtJ}%=iG7}Ob0^5z*4vQ%0JV(QZv~KYk)#F-8Zx7ksV1Yh0ALiSe=Ga*e08_8HrpYq(e4r;MQ*~&Zdod4aE1#s{Lf6TW*r+pGOy$V=v1X(-!J!9Agw+1JdD6Ix<nWSwuZ-Pa%ft3*c|-HkS&QZS;fHsc^`&H7}5r?jUF2|iG7#Sxq^}|m>MTkTwS>yBjNqC?L|Mg=Q+j#9Na#!>m9bWdM7})NB97UAfcy#q+$E@UMSPpBg4=j6L!^YVhH>`3=3ZW0Dwf|oV2-Y(Cq#}%R}(~KdZ4^7U$m<w1w?LI}(OUdlPUHrTGLnKGg5ZLO<-R0}6$x$`ghnVZxd~h?IBM#P29*Rr7&do>jR}V1aOl<JI6v<Sf^lme9rB-Z*rW3b6kBcH!0_!~|LRVPnWbhvDGehVik+1jn)a#<!B;YjDUuHi!U*bikcgF%`zgu?b5Oeh%3BeH&gx`SmGcd}ktx4}^$#mbMO2*>|*2wSVFL{3k!@KkirbKixy}f9Fs%fn)C;DYZTED=`uj^nsO(w+)`^cEr8Pqg%fPYFDgyb&ZO6Iei}L>;^rbRp=qsiJq3J)l9}gPI{teq6{Rf?G}sZew&e&-*OC%efwUgzUBOOzOj}<>Mzbf{NJQ-5YN!wAavu&2Bo06r7f#0$-dVp)+@?vz5GaAZ-;QdUd!JV%efEu&h{y6vG!$BTqYYS^boW~Xag+rub<@Nq!}6x@A_ERcuz9$j;ZFcwboVD)4B-O&w7ii%Gz+bf5qTuyXM<%rh9DJ<DfOcXzS2WPqQV{oO350beDLk)WxMY@)J7N(}JC&n$dvKs%aHx5IoNFnjP_~U``hjX<ockiwx#OohEe67ZhX>a>NJ`$b1u?DdWZtK!GJlnY9irPM#cU_D0o$YcU1E&A`vmXYN&T{)-lW5a$V47jKtzF8Vg!e5FCyu_X|uZa*i7AE!{Q@6af2UvO-h3yKrhIL1!faOx}hELm#NlLzyJOt}OZSlT@v!kNDw0Sh76kS|EuSDs($%;e@Sv8;ws0CDQIr!k>udHk8NPBFY9{2QbW>78v!DY9(E3*}6_X(C&jA0P$b03h4ghhxIlE2lb7*wZ`kr(OJvyoV`6I7FiOAA%R>5vrokh}U3m>^rq%)vQpFNLt|)@rq{pR&ZYO1W74}Nbg9rr-!qU?EC34r)5!|!@-?Dwy-1av*HQj>wh0pv5$|*ydeb(?v)Qde@w-D0+Diq=JaI~N-=)~S5S><#G`E?8JJz+gn1ia?BFSI`rk-IHm|=>Oa@&BR^-_ojK3(Rqn2c8?hwZsZcggFk0oN!rl;(SLJP^6l`p22M)^xdCXAAp)ZmwBRpU5DGRa#k?<cv@SqxSJA`e-`og59P=eRr*Ec)4B!WHiE;8ujT^IKc<{DZ<rkogGQQhXUGUl4Ac0DtQmC`{MNRoWH66!M3Z-T#O~1d&$reZqk^!8E)B1<4}rNalOW@s@cNi2d{hZCUCOdCxW&Mt?Lu5qc~=KKBTW67p+jw89B^+QIehtn5c~ozUL3X&Y8K{{10J6xi4_H^25-PhTKBQ&rOQ6vE&})OtZ<K=MqLN{S+$OoQ1t^PY@#H>ETmV0%F=H96q_YSEvx+>?5D)^IZSHTNjxHR&MhR%5Foq>;um(wV=~UE*shg{UD=O$pPK8^`;@3C?uab{W))ns<6xe|A0{fy-S}6mmueMgK%<wJ7sYT@1ys%IB$NKgn0d&~taoCqjIt#o3LmHrgs<BjqOgpJs!hmcU4>7dd<z4=eAAD1fnTRy^**c`>pAWH9s8qQHF&#Vv!=Q%wr9?1uq4^$Oa(i_a~?q2xtu+x6Y)`#6OV!M%(yEhe)tx4~9_c_`#)nyfRAycG81#todQr^8P^M>DdUeJw+_;}W3}ttfYFzbls^)JHE(L!p1MNr6-_*1X~##IZE(Rz8r7QL>@?s`RBYD8h7}dq4JVzUo~JH)QT$+ryGROR}-n5GS+%!FI_bc+8l~(*TZJAjrd?M5MAbkqnb=rrzLf7$(YA{2TUGC@Ahzc73E+wJvYf&0$)8i|$s<7o`x|`--p0N)Iy3^SNlibdPqbYwFxRJkq4V3zpPw!`k8NP<^md2D@!NNC`J#qJ@tn7&Q@SWY*({U#n_;Jn}d(@*p<K980{Oo-^WWXEV*KS#^LT;O9@cOgb+J+y#|K9j>XnVbQ27Ln>S5y*pfJm5UtqsUt1he9G=TGM=<d^|osU1NVeSU|at%EpZK2a;{)qEQjMkpPD(;fjE6_O!UR!71{?$Q*D-Dz$nV{vkc^*@h`29gcxFF9u4oy$P!ioI4m$UpKq39n*4zi3B}e0h)|ZFS&JRxtfT))8Emg2Bo+<&*O_+QBKdkHgBmuV;c?w<TTxL(lD~T>^&s7G9KNwjV}Md=<w{<?h@++WC~iD^w*!q?1vAkal6|b<1TD?&JvZ4bySh0rsX>X32uL}7q{ibO;px=SAH|SUt86Ne39rvjXcbs`QIA+-is!#>n6=mIp>WKZM50Ws-p3{J(Nu{1yY1dc$XLf=W2<;obx9L<Tu%66_MYWk*;zoD7(jQbHoe>QKC$p!jHay1Vh=*95T^fj@*TD?AJk_uxr?nNNzDL|D38S7Td};IifIwv<%s;}=)eT`5Xdn4gIVG0m|KZOJ32D`C9KS@8buBxSN{Wao)%?c!LM@{rl~o{tU0wr)Z2X#u@Chf)(GE?+)D@!Trm3suXNLWRxV}t!YnBf=*TWa+Pz|{IV`_V4O5j^MYgu71h-oZ(nI{D_$ej-(cmdT!^qQ`S#{RVxx9yTqZvkI&`8xMAIZZb(&gpDBf^l?{Lc!yYr&}YUxK>lgaPQf0b0E0_Xr|@R{d23gd`OF%e|k;M-G}bL+qM~rvW_-r+J44n)=EhE>`3XbYR;lU-}Pql!lkavJx<r&XL=#MnVLIT!w-!YZJem$*!dbXfBJ7w?Pd7L7?MDkcIGZrp6<{5S_p)!~$!6t*Sn&ASWM}jruq;{MAf+g=YPqf?St&c;;(|!yw%2Z6@gXSdG!hEav;OL~h4CBd0K!-IL8x8Su-&$&|j~|19f`KAA7$(Xu`HX6+E17rUKoiW_f672^^Ldj}qqLvVLI1KcQ#nsO2LJC#doQYMhu|Gs8*!GuY(-}g3pVlm4RkI}A${lf|Nvcbxz#*K%U>EPaSiU~QPs|?g>pN-ar*KuW6yEM}9(o4(ZI3lp`{LOwv_3Uz$l#!k{H-5gI)|x}Wf%33)M1#JN1&nfmx^q?pn(hxQEqg&jFMHzwc;A@<I*0j*@USIfsaqjoGbvy2FQVmj>Km%3j_;nymv{-g*R2Q$8%XWEs5nlf=iLsuTC--NrYEFODq+cwr%NiryBkQPwcyW>4nnO70>JiUR?fuIwSl@|WPe-lRU&KQCtTYJ0B8S3on<!vy@mmrng)6O5#8rT8oY%Wd23wzH}FO!32A<>JpAya!a}XDi)Ie2^|P!f1>=_Jc~PkCZcdfnb3+p;n}xZC_ozx^O=#%E;GLOB6c`+ZuWnpc8q5@CW$>owB3jWPJA8Yu2TcqF7LESa2T~)(fE~CvEzFo(f*b9&D#26-%UeB=z-=!?-JuPCH-=LV49;z~TZUGeJ8*R0Yp@`QV5E9e=bCjlW?^R3i1ENRJ^>wsfvE$!%8pYt4Y&&*SgNlK17}w^I1do|F_P-Q(OcNQ#0onv%g*xx-f@KgXu?dHEn}AF7Fd7UbV29=H#jGxO`IcvSRzJBgw>288$>W1Se?|8kjyN`IYfXq0*gcBJ|Pkh$nVie639^>jHf$L3?s((4OPWAtg5p~V-9=*Bc<QWD7Vzj@2@jcbBS1mME{L&kl`|P8@uNw2#6bJE?X%eyNsp#1s_uuzQyZBd1;=OC4b~_d3cqX92b$j#2G&}J*3>sfwz9a-57;@6jY_B{@vHKnbP0HaPOOYz^r|Lq;Or~@oe*Lf+c-OS$T#yU}f5efz*u(EV*N-)=Rgjc@0(p+N%|n<zVxDQ_3G*7p{z(|J^yBtWCCss9l4CV&B;RL~&I;noWA$Kbi+R6-E5xz4h}j8QSr?7~~!#{8Vhc5jhpC1g_PWA=xX)>y{DZC>CCI7q{CQZRh6eZ2{*lbF<?t7T%v@?IE!h5PT*fO*$TroiBeo-X#IDS}N3Wp1Tac_LoboWt^C;3~6;e<=x_NOzG9ma5*j&t-xdQ-Ax7BNK<qvm_d{OTE2nH)9iZ1FfOv!i+Hi2kG$((64Ycgs~Zsc<_mvhzb?G&F_o<H0qB+|RN%Cvi?jk?Jw!v&7?OY!NZsgN*k$*^?ha`$O_?ggP7QU<X4>{E=+(<kKgK1P_{W}=_+^vPwKN5gqWwY9$RV@oNkJ7q9=X9<FwxBjjGO=}d3X*aU`>+YgT|u7Zw^zzKfs0T07v7naL~#mlT0#6zYlZ-k|ekS*8tW4(*R|hJ5`DDTF0lMy^4^KF-OUeMs4GHs%D!K_cMr0MUeIEBc*X;_KBW#!>dY@G>?!n-g-!ew|qpb6#8>6`nRD8&iLVQOT^0Z^ynk+J0gRrQ?l!ooXI8Vg|;ythqEa$8T6Q}gXcdd8heH!5p29L!9hrN2#QxN!?=ncruNy&8mUE1QcOz|armPUIo;lQV?1qEHx8uIh+T;`#)YGlP|L&;GDiJ17N_HKFE$#Sn@VPI`%mhDBO(2!HZu`kPQ&o>(-5cCLuDw|s${id@UcO539^xo)`^oO`%UE7SEGVhWB2@HN^YAXJtK|=8QR>RDwQZS6>YK^*GjtL3`<^JXIw)mX&BF#DjO#bA|Yeq<fsvbguJ9gC3zT&5QE0}c-0xXLel+uro=<?89TOh7)B@PHDquO3u(3r8CIi*o6>7vE0J-@hHt$3wUkP*CtgEJKG9d!_ND175=2yR#7`XErPjvq>MsqoQVu8aey)*bRVe+5)J&AzP%5e-kvz5b+R0vpa%P>BO<jphql($Hd5tzAWV*wAa2Z0LFRPUXAzMl=PDU~-&p<0h_@bB=Qp2QKoUpXXL-Vz0<fXBrmdy*Rg2-4%v=|D@PRz@7f7bUxj>;t>##zY{BMcEPW-h~T%zjS3RQQrfdh)sK^~)V3BopOaoeK_YqoruN(F|ftxm}gcxwF}xl)PXQYW%8?quE4pk%&?CTl6U6%nhDqPWDKRlxD$_a=kvzY?BQ8{f&eVd4*_Rk~Fp)FW2yhXLwN7Vx6>-&PhnakHz;v?(T-~8A)_3lBSraU!okh*W8mB6(P1ys3<9(67QW5Ljv^x0t93c4Kl!B0tqId;DQ7SFn|CA1PEY&Ah|&W7AzpZ0TH+c0B|rwJa7Qv0SY2eAcBKCz(AZM%|tjAY=~d-QMV=W@k~_yM7Kl>)8{oA7aNLreX$i!#J{qH5AxKN`A0BHKJrOdLg#H>MV!$wUv)~VY^p(_kQ`sGNyr+>F>Y>zZxOM^o?bS0v1O{z3`aH!c}I0tV<F?j9n)28b(EQ?E*YHYSVH#*m87~YaP(DyokCcKA>nE41-Wcu-XoXj`<QshTg+<dlY(cuaM2<tEE0b-4heNqwU|gNP2mi+(0QO)Gth+Qa_qyL4~Mm=bN5sANe6?15DX{_%7r7^BzHCC0TVIvlEjdyFr}P1Cux$(Fb02|ZH2<Wf}Wi!y^i(cQl|BPfEDHx+Er^<KWUA+x@K8O3*sk7FJ6FLF0{2QbR8g^_B;xs)htZGBaie?%k;xt;3-h(Y-HaB^?@(HD}`Qo1|%YYwfsa7u36V5Noi#YuIGkj6pFxVsQGk8G$|OA6qV#CsFCzYyTrAvD~n|y<EmuFJpmb4ojsle4vJc&h8q-&Xi$2q6h)fHxJl1N^68pykwF)WtzC*VGJtjVa0Uw!HE`EIxmgysotbfK@K0AOqQ`J>EKnWa{|N~(MWkGbqMK1l(3WVJ<u1kl;slz#@kq}j67=0@l0HYH#RgFk2QiT6IhgN*=A%_{#W6+eR6jom3HmPi(xdlM%&;~KR6|F;&#9(N4J&ucvNy3L;*!5CKoWiOOox22-9HIqa#)V`JLq_b)==q^y$^$!d%s6U;}~2!$MYv>Ln>mz03qknF%{gq%0-SWYX219Ukf-MpoS+RiBOgJx3XGDk_sC2+E3y_5YrLEjMqK=t^)s|!gSCWuB6?C$xz3-R@$qOxJ`JMg4t7U`+IM}Nr=5L%{W33xsi8~f}B^r7)akYPj=cTTf@sKHGpZ^t^r33(GaYh%>F;_ky4lAl{Z5<o#qRRuE{oSd&YAmuciTuO}w(2$@fhUAbbV0a*WML4R0e)rTeeq*(90Ill%bzA5cEQu2)qZ*$_k?4<FdO`;k?yl8sE7Z)iEJ2nfJ0|Fup|mZNTRxgwR^PJf3G&p2vrh!6idIE<^mIatRDX8<ZRda(S$|9@9aXBhCnKd6=*T~tZtPxzNk`c$Vp$`Sb4{Zt0=OYnd@WftFQv6IhlAyB1Rc8A@^6^B0;(Rz7$TVT07uy;&#vht?LBRB|2OVE{%!-B&(&tD;C4pn3|flzLCm?n@9@T=9Pf2?a6N0ClP3Q0Lm@^w$=E)NgUJ=>C<vW`}ijlvvIa~<@6ad=)I>(KLtn6U(pcxopQ#R(a&*yzWLnLWa9RO~R`sDEsc!*j#$-2d7w_%i<5nUp0i#OlZKqpCg(?j9KqBs|h48!@q47Al~JFZ^Q3;~SHJBgYyq2kd~INdRKL^L1zOQQApi(WW*$rP(+L`Fq+wU1cIxZ~)Ap+<(Q*h}?@UVpnLX-lL-`UZn;_T5zGtnwHz<9NqfJPHQ7HTb-qrzXEKA=FlwUyf|B#b5L7b-=f`PGsmZ~)XSddAV9kqN59n|>Jq@H{U6hsUrmgDyw=V0o6|{{=Uuc7tNB{OGivUHU;PZgRK}Z%Xr*MZ+8{E)F{@@MGp-XuzL_3N=T#GoB`%djR~8*Ohfq0#g;O@%`FstkM~CAbE1-NNq<N(DV962^4_pI9N&^fkM)hl&0(HRYO0PF-fs!NOF`dQ~Wc&W(7=z6Ua5UPd&6CEr!?h@gu)`Z7X=2YvfxLNeFzb*(0ZjH<9N8j*Cl#e?Z%?hohE}Uxt;Nx2R=?rz4$Pw=p%tiy4015S6gSSsq--9b^5$%s%?1Q4pQi;nomm@%G_X3bC>>nSTXR&GaU>COc>olYjzCrIX4n-y$?zPfMW$>~(f}-p2~is;ify>Y-|@*H;rltXZ6%M45*&m_lrmb}{GtgA5a6wmCLiQdFlfI`<4?F+27!nlm&fzjz+4eJ_%WBn7mJ11q`pAG^jcHUCEP4Ud#+n6a<OOr;Lk7iqJjTdk3eOZYz%mg(Rn^-zgsoX=6xk<`_hxP1VNj60kG1z8EBJ8mhmlrBA!tGR(syOZqsr@L^kHSxqBfilkWQ2^`Az#wCeMYf|~jd+MwuhwmUYg6BF2u4!XNR!-1zOy57Rq)SJb_znz)6;<H#nElPLoNfe%V4*~_|a-f>G6Sv21!$ed5_Lchw*;`d?-aHft1@sAwvA#Ha216z}P=yDk1VlZaX=#7}RvSK5kwe8t-PH`8LfP`*WnIG-QZ%rKnY1KMPb~ql9+q7Z<uEl1FXL`c9o7S~@EgarE3q=%$V!CggKjcx1F7FmaMf5vVJ<I))z1*eUt32YuRjkbct>Lq<#aA!4D2wYC|$)R-c!<CT0PK_22qFkk5!d~*QXgWcu?=kn%5^Vm4jKQXd(7JREaj>4MjS!nM>l8l%O3syJ-+R$@(ETKWy)xb=!ET6?B+Wq7*P6)~(ylZ86VNIAjsP#?;Eh49$8{cPZf*($2HJO~Ngz*HY{>D1_H7O%Ut^#&J+GjqZ{5k(iC=q;y#}{Pd^FLG%iA)q5Y#J>q=)`pLf9?OGIoM%MI>XN7hno#6|}=y2qZvJyVOecQ^UUMP`KN`3~~j!l#~j6Bg%p>e6E7fXLK`iDu&YRuguC9d4<y~!n^Q06hiJz6W81+OU!$ot_!BGLQ_Ay;n|dW+);ATSEMY9M5EFYq>Ryy8CBjVQpTo)1@K>VHeZgjnn^4ES)~i`~ZLu@2*auiEo&v5LgPTi>YiEcEQ_$WmA)tjSvf0XOsMRhrsZd6)I@ATqRd#`=;{m|8?{hJ48zh|5L0RW}cgQK4+tLpYQWacmL@TW}MGF0~*Go=#rAJ@v>;qMZdvk+xRB=+!a;CvOI;#!GJEa3PCyOF|W6fsT{1`Rj}HfD4--37;8!LPC&m-8HLb-$@^?MYSSyA<BBb7K}isJP;566JcDlQ@S4|rp0V6YkP?`<3wv{Ng<V${e~G`e`vOxp`+<s!jl*nua6HXxR-?}ojt7`^loyLUt%#Kv~)&t<u_%tS+tJf==9D_Kz_yUr~yD6j4c4TH^^j<X#Q{iRA;}YM#x2#bD@XsdD|fU|80SgZ$MP9D~IUJbv{h`@L*#MCnOG_Z3!rbXxGASd5<YMRPAY>ree-?kvO`Ce7|8cjHfpo@I80Fj2KQP1-`Twe=C<?njrIL5wG`LDx(8)m}|j2Y;Nq{yXS+*3wxS8-UKG`ZJ#(7&{ddRkAEh?or<T46ry4co7KsEmQ_+=u7Rt2%RDPHq^u8D<iyW$RQGnp!MU=^FCm~AjoV`Sc%q_d<`+h@HqIFt$(9Zg<`9g_el@<=)P(urG??w}T6n6x`a*pEgw%qkE`h_df||g`#{98WcD{0t;_~+TKG&(UEIJu?f4}M^s*oE8ASO^{uGbzt0YH5OJotsr?TV==74h$+_mb*xz@l<vrL%5V){m)V<y^S12CAV}5hQzF&0KDv{LQyOiG@BUg+Z`kZW`rSeRRbbUa{Zt!kc&opZ|k3m<Q2_Oq#*qX2uXFQWGAPY-ZdrMa=>uveT#;G_i)w*woe0WS2_eX_z0c1|kb01WDOp5P{<6#989tVfBQBFkUwZ?SXAf9*j>+Ike8%y#ahRqHdsSIG6vK{|o{%z=4(Sg1RU5Ba4!Wc(q8p{-VKPa#7u6h)MZIK^DLzKOr2Gv8y;2Xxfi;D}!+Exaw=9Nutq%B}oR{2|xt~#HO2z@LUJ84iAi7gV43;c%g6_H~P=qt`{vu{L&Gsd5ZRz`UHJ`08E_C--itgmlq5+oqhp?Zezp{T=#xFgnOm|Kx7o!!XN71b@>AadMW;f3qXq!YUXLyMqrESXdqJI&mNCA#P4-thGE%hN743<TGj{5sHC}V)$1b`c&kYO7Q<kb%EOoq3AsjGbCCGzte<=U#r~L<Q$bj9;>!>XYm+{zFyxlt03lebofxjciP^;s3fqANc_Vs!#Xk~H)DiQxH3^rUv>6P5<l`>up%RBXxhNXf>nbl7PV~4q5zXo(ehH3ZWk{d`(};f%hrYVkiiUBVqFo<&jAwQ&LG~8-GKW5q%beUDet5sBK!Z^ZZ9tzCOPgbBUN$Sd06y#Pce6g0(u-AH%|?6HA4~^O;7YtK9S;K(A6w)|Y~8Vhse^8Uym1fX@3?ZD>GWtLa;4(&R#2Su^(2&V5;wy_^ZwKc5<O{+l&c@)2**C;QCbgNwZ%oJq<Xy!#O_1wT|K;*4hXvKF3)TRy;9ZJmk-5Rx!fjJ8Y8iK2Qw*FT!q3*l_Zkvp2=QTxX*V+QaQ4iqNKThohgyZGO+{^;{{_!mreA(-<J+)t^cGkr`|(cp@C-`GgTDb`&YFc+0b?~`B8|V7<0tzM{~p=2<ndpY%3*KUM-KGbQvZ2YSQQ0ZzFC4#EwitVIJntnB<^es_&G~O6_$O<Ggh7E0W^$&6sMLXTF61wemN>yE@zPVPPlzE-nV5eOr6)4PMskPG^+&t?!Gf_#;j;UxeEZrEl$?OrjbETt7}njt1INHAY_y5Y1pi;jTq5Qxgg6pyRIqiT;#YO1$Uh4-cx?1gc37LhDY0<dmHxC-sK&Eor&88CRZ{cg&MygL`%DW8stVYvD1^&|{@DiaU2T^obzJyK2@ZB~BBvZQBmZt1|by{nR0q>AM6c7!{}`WSw3tO>CtA$M6r5>bZ-><;e<Wu4xx?mt<LUOE=W@AFkekqHZgl4QIOGo762A1ERx*cKQTG@e}R-ID|ZtK@7uvdiXaL{;;;rk%JwIpEVGZytXq#V5hJYzL9y<N9L+yiC=<bk*^MH9?BbESF-P)S@ptqjX%OrQyKGb#`<fLpjDy8NmeTtWNd%l?j}+j{|tIxH<PPu2cL_={|>QGi+|jYl1^t4C6xjs{6Tidzw4?69tP3JJ=|Vt-0utc7`fY+#fMw-#5%5j8K=OD4>a&@q~l*K-zMg>CP8#eOQr8FOq5EMktwD#rR%xc*?7KU31=FMjk5XnJf$G{CCP|wz^!%|g3c|kjT?DQ_&|p2(m;88!sw?|hiP`%sM-3)SDpoZ(4acIwdztX%+4}}b^lGtoQ6dZwX#@e5~>LR3>I+9r`*c0`A^zx<oF(3i$H->QnQhjygJJ>HKqsTzK3|rq{__#J*^>ii^#}aGD3_k`VY8veE;xWrxzg^o!qhDQ-rXQhE-<!z94saBq!V;y&GJ_f(N4)+lR&TE&nlr(QSl2c2NFM)QjjA<}-pS>wcABY)0ZWFlz}gS{edAK<qFau$4gJSU~S+=&TNHht!L0m=AEN;6D)o0sL}cHbr64=6AR)uYhfVBpg^$X6iDj0h7wD<i8y!5f&4H7T+)7saZ+vd$YhWi9r(zH=PvPCKh<8!c86A^C_#$=Idz$N`S7dxYz1Q$v~yQL7e=k_Ko~F1p3-I7K{p3l~U7VWF~WXRoTBaC#(#Nf!P8E75niJ#E@QYsbp{+L_I`~;TmjT5mTwcbd(IV0YEtjVv*aCz_&_kv_DGR4BEK`&wr~1EnuCDT%X&|h;S7OOrZk`iS0)~&`PFC9%N00w)}!EJ6OVlziWI5*u=K3>9|(=z5Q+Tt=r7~+hp$F$iHpN7d|a1LLy;EMz)VI+;D{#%o7i&g#<_hVg%F<IrKz}Lo)7pUP7sx4Ntl^CHc6|sKU%hwd^pCq%B6~m;7|WIO%d55-loPlE=|$>Uo^M<We6u-AQY;QmE=PB@?!~0Xfcz@UK~l#wC^b#!2n<=J9A?b8e>9+v^!8<t!z_XO}s1O}!Pj_2Me$mmGhz(7QK$;}{EOMDTb;aLoqu%fWV;)*=fM4|b*BCUup1m{Bw61${zWscRJVAdR*wiIns@ajZGQI?1?Qn*UBzvfxJu^_xl)mL8ZeSog-HEM+L@Zg1BlH-09ky&)&mBJR!Ad*eHosf@46h|B6kQJs;pTF1%r=Fp+_oG3IWR<)_kq!G+U*tN6KbEMJRQ<F3-$=+W=B0cT%I)`RP3$uq^E^|m^NmR9LG|EUD&$Y(k`1SU-<=JIVNEeu0oMby5VT)jsXaI#S7-0m8Lt~LIUnGiAgk}69+H^7!B@?+!<XXupSrVsgppBG`#j-5R9eVXb6a--x2cz8EWTmR(D_PmdNh5FA<rysGnRw7V6=zaix+5wJCgKCj%4~dZTkMNAsYf$;hLX8$!!<Zr76m5(nxx7!8f96N7VYIB35Hyhy->_z2a>!)SyW&^N?3>LSeMr6xQAzSFs6NlB4}Rr{Np0ia8C$slE&ns9r6qRf0k>aSGl$?Dk8lxbb08Zq-2jo$~utLxqv*-+MPe4RGvv^jBwkJQcF!C<fF0tghqSHs+217ls4n0>^<5R7mi`B2b+}hgXwaqXsgh$peqXt8UWGaSKmtg%V-zZ1qC=m1Fl?!2iz8ExK=kXR2E)dzypAR3NRp}(&;gwo|EHCpM3-h6^2NA2*q-HJmV>CG(7J;w?H33Ja+hemUsWX(IZ_JSR!3+nUaxpkwpyVpS2IxOnv%GscVk;HPzO&m6t){(kOm;^|Uz7StTS8DBSp8C9OJ*T0N<h^~yXU5(^CwWGr+}I;XTBfv=XcfdNFlA|80U^aKkHJ_3P!?4Q=;?xnr=-do-~8kIU;a*O3uDFILSxQ_F+6SjT^%@Z?7t8@GKDqn)(iqy}zO8oym_LRu#uDR_PjaxPr>d=59Geam4GyYv+CeVtdz|}HT1*<SA5-c!aui#3pOgN}WR2+1*Hcv1-R1zQxWQFrH%{E)Wq7vcPN^h9DE<7mwd&1Qie*!8h6QAkTuIECf2@nho8Xy+_Gi$#$*QXJXXi$OEDV0`h2Ki!{DVEe3fq1}Rf#0dw8FoGjL@*$G?|%(A5CwrKxkm4W7_S~%+Y2gv66BOX0VMtc6KDVf1VO%$1BfaZO~aiP0uTnQCtSeCVNL{GCNvaZGk}q>07L=?n1Fm*1Y*0Of&jaG?7claS{7xoz&#Bb|1G?11R=8CdF{-oZNdrdQJk4avRJaW(n~7`)vLCsNM!kRTA#mw0R_c%Fg<eGDzW8^-dmV1vM7R7#Lk`;T-0oyQf6AEukD>y(rIt@*(7y~YfjUwo)SrlfIj!uy{|{&O=&Y@R*h|O&5l@u53e;Mht13<$-SyXBKOKgz9|+<%Qla+nVMx;)&;Rm^%_>WEcC9*k=&?~kSuPIWEN;ui(VCUY+}_8IVoh>z>LZ&SV59yRhDCxUzKAQ%eqwWQu%04)}^wjPsgIcxa(z(X>emM#~|}14FbV*4-in)o(~qZ4?{VQmdfIl1@4c#rC#M#jdVjG@COKJv~)X|OkOC<LL-O4M)FW3nP(!&TzgpS%aKy9!fpkt5e#`~G^*TES_SgyC<of3H1n#rr=K-LYFF{y)X}wjsj2IG_9;1|l$yqW^nc1o`Fl^kgBQEzS>um>?_kcZ!B*|P)W!}SltJo3@qpYTWtD7XHYEP>){W;J$<pY*!x_{{9Q)*8bCk>MNyfdGc2@edK1ZW|_+PuUNj(2i?KR~vRqLkcxi65;@V9$PaauwQQ}r>5A5Na~?`CLVU|0hajSZ)%Ugx20-bhi;>PTIybJK8?-yAyW0w3!@3?}0q_44!S+-i$a&PfXUzgvAAopM=zbW`*D({nFfh+{W;oxazo_m(Pd-@ZMl9fF=QAZPRYwED4)l=HMaCDhaJ@w}TFm2u)S%Z6>b<`=sRwju4aM!iuXh7JW4fF>cxjpI{lgFx6EC!-OK6cF7vM~WweT{h2bbdtM(vC>Gn4=J~i4^IX*3mdFYc@H*su&_TOjYbMdqx+QI!4W$pujHu>x|k8VW&vT!;LG*{q}DbpEZAC>z1A!j#f6PMBKhPO)^=)ZHjo^rhLth*roGOOeqCnImVq0Di8z`M&c=ncNjoF?w58QLmNzI8Wz)8FMAI*C#tHIllSCdAq)Zkzq%hBM!lMDT3{IF$t*miII2rAiaXIP@Tjs{PQSHiOZ%{@Uju2>SD_<nCY&sF}TP}<Y%)AU`dFrHJ{VDDq4G69~0#fn*EMbdC2kA@XL+q|L=10k>u5e#0$c{or-5n10cQb~IC_d^_{R)Wqe~vf+;vX|&smnR%CTlaxccqyrlI2xrV}qMCT`6<<Dc$tUyVRV!Gd`N1&Hh1HiR5UW8;_0f=8SR~bYr<XT4&`X8&%TAiVOJfoAYs;(BUb^>fUs%QmV>XpPm0y&rPw~;=M1QT$I}EjZf{}@|?dZ?`eD)12OvJ<-ul88+QivFf0o$H;yHIw8=4!*?ZfcQQLpf+K)CjjcL?1Qaq@Z4$laYAC9h4&$zZ_U~CLJTcdL+`beZ<3GIbX!N6Dj$r+!$^36;krJs$PcsuN#<}>$aewDSPaiKCWth=UtNuy7}Oqfk$XVNmX_(N_qBMHJjJU|wg+drbq$IaofI+IJ+bgZY&>$gj_l<_@|RL1>&zqWBJPWsVmrq|AQ0IM{XOOKj;?YK}X%}FJZWSzWQW64Gml~I2YGwiF*PW)PMm`*K2N!~pQgg6T&*+?iCdboM*Dfgm9X_8F}6ch4Z`Pj-Ub)Go#Q(8IewHD)=D-a|UBCn^^Hd{^gr80p5M1rkIkYB+|T9Ka<BpMp*^dPCnR`|-09n1y+OnFwGI#5(LXvFuVfk*|%BN36ffI(;>2Ppq&n18nWkdT0AkZ9N(l*}a0G?D`p1P+HHedtW_toBMhtIbwdw{$i)UyT2L{Y&q}IqQrywX%Mt7SD?Htx`YLIM<5h->ko4eW|@p>8#c<ozecw`txbMHPd?kzU*i`&5?ek)n-|5{Y$U@zc25+PaS7WvDNriitCK>XSEi`tmoHj_2Z0h%rs(ZZN^XYtWi>|ePUVXlvz?L<>&mDe&nAK`^)@T`coPubd76`H(s3i$GkP}(&s4OVhJQ1_5?+O2Zw)dayMmDDu|TxQItF<rglgBm-D^3oF4z@7#ffS=rWo(9bc7k&-yMqjJhdS=E<BiN-=3{CK(tR|2Pgzn>uGw5aV>@jxyx&cqoSjb5bp5ofq4BDb4>1CLk<ez_7pp!n`@xzck-U>(qG8OR;u3ugy}=irwZrwf%cD&JUy|v>93M;Vh0G;Z1m<uB2fHnsu5^$eFL*k4xDs8;{1vv3aYrVLm^uRn%1-M3|G(@g3B(7B+faN9E>Z>N2}}t(VuFaUb2i`Ms@q!?K24W@lhzoJPiF)C@YO>$sU++lRLIR!cFx^=`Cg(K!7S=CI3XzyXWqJ;wG*hjUzewayJwTd8aGtTV3E2Aiu~pcT)nvwi#WVy$b<_ifGBPF-=%33OhCiLJ&L*92=bwN-0M8LX{1)&-oerqpVhEmolV))_Y;46-*FzguVHK9w*V9E!Rq3i^C&Zw@k2W>F$#%zvBY6J8W(EDX&fBgP0t1jF(eg>*D9(?n&?(c@bKWM#bgcr6VL8kovrxgfk|Yu=os`F!)qxt$Y9UCrX`YjZ-PEuvgjyP8#5mtU5H{A$w^`dvXQ;~btT!a#cSj~v^xIU0qTCim<HF!t^!Kwvde{(aoo^uR<XK1~say*Zuh<Nh#sapBpU&Cb}?lwoa1gm<;9PP028@6(}m{mH}vPcB|`&`eVVOVVBaO{h)rmvK)hO@5^4IiV~P$#%?hCl&~W?fn3?K)hpO02>vCd8osbp*9}dVZmQ!B#y}X$Tp|ZSrg*FR-<1}=E1H`NpsV+_Bm3Xi^Abt5R)|Q5^c+Bl;pA#Ja%QGd`q`AK8l#Cs;Xuyjcz_rj)Q}$G;SrlgoK2tkuakS14$UT-80OK&^&^}oP}X96bgkfuR_}jeJqf(Ku=SFTm?#y{Nsof$y2Vqr*;IZ+SZ(s8Q<L#&LeRkiS)9psyxe$L@{A!2{2Y*f>$WZK^G2c5(oqmjzm%*M51YCo;OMFk*-O*AoeDo&&=S*Nf+MXc@-RY2xU(~4tnUMg(BTsptMMuv_MC_1-@m=(0-9fBobAwTh`vCSf&eD0VgS|99CT-jvuW$bmwU9@WSF^??}UMs_h*yGi5qr2gdHeb_Q!r$|v!OsiULAHAuNBS}yJ4!otEU;)YMjo;U%}WSW8ibTq#-myKQK)YulMfy3Dz&PE)KK0F+g-1`^ofZAkfv=K^-=Qw>v>gt8{>oodxy*A~9J%5uEMea=oMvi}7*L9=U%VLU>fkEd*Q3|}`#zw7VY!=JS_<<H58Gr=|-W!%>*gi0KiFk3B2u<c=d3F^+5JQxTBBp7PO$dU0a9lh%E)8}A{rKC#rw_NbhxITkkt|a>Ab>3MtW@$6DUvu7pbcAPv;Uc2<A%sKWtH)@Dyyt)q(jZz+H{#4c9;5o2j$?Tk%DQI$QwW^jnjuk-xOh(6576`+|u1I%`=f;>3}#Q{yx2eZijN%<UQF7-17l(45zNtPa-~}gY8n=li46UG2Yvpnc5Vq<EBv4jvLEy#@81J6t@bZ?B-YV1iwd>8K+k?&abMT^uESFC#{-h{rS^Ap#%qiz7K8Gex8qey#0mDP?@-~cN}eGU^rkH<muLQbBoC7P5<!s@T;>s9Y}tR{M@GY0Mn2vC8rs+c~HBuIK|~=uRr6{uhHM7$8}2mPIj`{rJSY+h+c0k|3m!mHNOv3VP>3Do<AjS*5}KQn%(H5K#NJ`p5ksP_bOGQFiW%bx-JQ)1WuQ=UFZqoBn36pbzK*vHR>{^du#S7C-EAIxGtJOHzq$krk`jYX%UK0MxkN;z)w@MA$!X3*+2t*IH3=p5{t>_yXK>}MIJK4dR-SL;vUmv<8P0<wy`07V`I0Ahj33Y40~Iou~-SRZ1>E;0>%xWAQAKC2~D&M8!3whg}CA3#z&Qzd?6M-9w-(Nc<hFRio`U`_yB_m0>bGia7@*N<{?3A9+7gYRL9o{Rk0F3pqQz{hvI=ka%dzJSo+B*TvwYE>uEeYH<oL7f`^K@uZJ{Bfrmk^4Q#D^M6ST{BJF>Lu-9Ud_hK)W(o1K}dA_6(dd|01VqE7x)N1RUkLN33e5qxr^xMB=D`~FOUi!MW(upa90-gU~?X(IN6}LjjhnIO$Td7#COJ83xf4z0Btl7S;^8YH(DM8na$ZuzDaP@0TrZUs2D+I1u0ixo^m`fEDX2sXe|I1)eOCQgt6_v=97|hgmN?Yka*jlf8?OO#+UqQi634$>5MSnFhrdB$wu2tdIi=DdS3W4WksAQ?2;1P?x=={%AW?E5E!BD{<<(w2^0%9qxxsugIUwNmD$P~{?Ws;DPc#xo|Ue;^L7))_~`}gtxTd17!B?JWz5DgC?msU(bo;I)&Gvc+pGQk9-S_Y{w@$f*gfIuQ50^&g-;vs>8M1zP21qcQZnSjE90319bBIrYcE2kC8;Ex>A3Q15@`WnTd@=wF0K!J*QB6}f$N6xq*mkY+`w2RygyzT@pH${a%cvY|!JoW+x1_Too3>4pFf&~Z@6BP&ti-Wrx?8)M>U>bK11B+5tZ3@Z4cUEC8iqD_%ytQI&DT1lRs8sa}oks%z07w&25GWv$iDn|1JWiu9Fdw7?OA|>EB((S}NmDe)Fe8mI1_lNI1`q%MAONE+6Yyl{iJ?=9VapWcq}4K^gj<vYFD5VUEjp$!$p=F?;5WM{R8BI~M3L>_#nXT5?CG#wsu|G;@`5=_1=L+9TL9kG(-Zl=l7J;U`XOZ#Z*<#0#XZ=!9z3-DL-9iJ3m9o5J3lAD`+zyLMAp|E+<T$ahK1exd@UX1+E-UB;0077=cF&U%4ubKZ!VgN8<F0?|4=!bJBkVcqLk2D5iS4y2){j}F){L07{4$^92I?G$WBM700fBycE3K%10>X3m0NKrEXs5Le5t9Kb~hc*w#&f@C4mzWyslmrPTUOH3GuwH+mzMx?%G?C#+A%iwS6YpoJj-;WO>&zY|SrTVJb%IJx~QXJP6D<|7LuvtPbR8q<8&ayH=i*)cvS+M!`RYpRNl^SII_(gwiKM<A84K;3ZZz-K$0Jx<@Cwna9S!d|p_z{Fh#mAiScCic|v|Whl|fgXlrosFSjm(&ZKwGw?TV(xSnh`9o}%biV-?%Rm+y@7qMd8Stl3WID`1zt4Dvfk67znk-KzOlYtdLSVu<?03=!1W3#!6!H-2$JG@Tb1QdBr<gMVV>yRUyg=-HmR(VM=uKR+n8i(yO)JE-3aI+S&sHGN`tS?XG57`qq3VN3BR~nX(ndNNOZ6_4w&C2U(QDT1W>q!<Kn^xnUo3AGY%2j7O)-#lfGz?EiqIme{#BS_mYDvgEtgOssrT)USU3)eN{lk1Y0<jqgAvCWZJuc-lE=<{`7I#zK@oMCHAfT=KIfY+k$=#$FIWO&S7dvWrzo7LXdM^n#NkswSdp5H{TgpX8Ync++JobJ3DR#f$tC{6a}23|yi&>rZ?-`8=20rEJX5<Bq-Ylcn_LM*czh!Alv0jLNm3I+dUw2g6JL{)4`Q(S%c*)mC;OL%@Sz*utvo|V#HSo1a<Zqx%!;WHP5j~RD5MRG1f?ZV2DRwaQ9H#=Su0)4rng$Q!$x!qHnbG1^PS31(sa#z5<u`J=oawxxqkHhO!2QC`AwJxU2rjA*l=nqmpP0Y2Ro_>F-x{FF9C_hruEytnukzefE=fXcn*JXC(q1k@K?AzReGE3=*}>x$dS#*)hx{wka`R=C&><}4D&o(B}1r}N;cTVqHZagsV({ZqbAsoBRy%X3`OmP4w~OIn1s95zRUHSFfMqFKpl{ao{AHdnA)e}akuo5^lE)<C`VXl<<sEj;gWr05Hr?RX!PZaRg^Tz;$2KnJw2V=W{lSHoh(+w_rdN0!C)j89ULpv&eGNh17M!`H(oWcaS-}UgeKu*V->){kQ}JowD*<EVpW?3;|&;Imut7=y4A<YBa}@rPo$o2=bn&pMq63u0|r(}tP%k-u4AtTS!U}lpVOhkW#rh<RE@c<8YZHVM?VWB2XR*?`b6v}3F~It@*rH}7eyggA%h7B#vFY*O9Wn7KHGj2SKPsSpBK=6>QlS1>mR|q^k9moilU6rVXYjeVydIEDi%%K$JF<d(x$32BNV}rrEgWOhLfw{%Tsv^)h<CzmjBZ<Kru)l1<S7fNM0z%;_j3noa?7R$`G$1HN{eY7{fQ}Tp^Yy7;ielgrY0T(voTiB@6h_!-RO1CK+@IG8l>nO`={c^czpbQz49}=`ZmPZOC}!!8BE(&CB{0KUC@)O;Q{>0)a7%Li<c`DUEm$82|t^w>AZv^b`VohUz0dpPHigO}@TAf1K#QVhpAaCbWFso-R4<4v*}Ye9(-iLK%o?)HPpeAl?Wwx6Qk9k;I%J*kQjZp-1|NDAB4hMkUl>kR2Pq;G5L^qo@k~<T0J|)G27ARmvfztGs<LHjCHIYADz@XpqDv?H%)}r_+Pcp^)j4A89nYOXOA5oNy6ohypEwE4fe&9zkUV-3G2l37(F~2L2C(t+6pXsV)wna3MQ(IQrwju*jz!I;VsgpmCM5C$^mymLoGOU}ev6P&&>zpy{UwO40GM&^HNE;>#`Hj*11!4(xeL1dBgQ;7<Ny@Pdn$QHFM+!vCMTnQBGxED{-(;<~yXq3;h*i{6i4Jj^kHcy1}!(oS(rIxAQ1G$O8*))%WrOiIj{`e4-;XBvTBi9zGZyS;S3FRPu`E@40}%oIg1tQ9N}G+Nwm?Q1zh_5o|MO%K46EbMQyd|VBiAr|gx{$CsBv($SoX+i1tAzj*4EMV);KLs@YcEj~R3B(_{Yyk*^2B;rlDvmiI2ofKfaaMlYsn0UeQ;GxBPmKMZjk&Bi3RL`TE~`@RCY(uw0O~>EiLX6vA>hOj`oqx``@8_lD!O6y7NGuDH=)F&0$~OWEP#f*2607me^-EjBo-i<fs6P<hkEEvIDkB-@olxQ`-STY+WM4}-&RGy8&?pLqqw|jNGC8=T`Ge=82PXl@r5su%=vOH^+$d4Y(BDv6OGw7<SjA&@<uExzIhb&$-!wGwYl)@=ET$JS0;P*IG$i#auB4$fN0Gn=4PDpq~S-c0OOTok^<Yfg2D+F4}lIQK9?o=#k%6TtMi-jxiy~@x858dCuzpfyWXmB-7ieo{OS`>=OfpZd^Hd%$D}$SPk&C#d(a;`HYXqSxZj#^OC$E0Y|jm>=?unQ8nw>RD}JqGl4+pA?Qpsv$rgtwxEK^VqKX&yFgk2d^K0=M^(l1i|6VgiP@RAdO}>6C0j9mMdw1_$7#FR^$@SJL#h%*Tn<gF8bZd`4k?_u|P{sN1bg}jW8}wP>V;Z=nGL?#=BT*h;E35q?JpvmozytDd3?eN%#neS5&1KV{A5ZkrT(r@~I9=-<cf+QH0JICGlVosh=wLC)COG0K)97>xb1E-T?D_DgEVTW|QaHByEYNjQGG?Ra+|@@8E51trGF)$gaC7oXH~}KHe9Pjq2eS#N*z1mR&&h;fKYN;?7FiQ2;%PQjN~E=zm~9Tw%Ras8SGWM%ijWlAmVS~0;BAZY>RwNqJ>&r$8bbD>LcrK(dvnx|UpCf$?e&rF%SpScz3N4QMp#WPE`~}$Nj=#zkPV(FW8n$%gdcesxpPb49pHi6LNA_1T{JYE=$BTNLG}d<I||w?rCZlVr-g25d6kTw{3KCa(OFBzZ8x4rR}g^+I?W4~Yak|i7MCa6lxHGnKw8&TdOoC>wKJgj#rU2XON{TC(*Ajt{2n7Upi@#5K+(+|3y7%d>rGL=L=dSlkzUm|j!^PT*-MHaC;rk=GNlE4aPH0rg;6>|1TPBlLx2EmO)n-_Ld1C(^v$ltsLT14Y7=+IFTQLUI6q}yT5hOV8W!;8Eq9$uX9I>WVEk`6UNZ&Xw^A_3QfKx{5C%2Zr877!&N`1341+FMJ|s|oF@scV0zYu+C-76N)d}+)r#Wod<oVNe6|!isyRI%5R=CcG(UedP;7v~qfqY(Ebo*O)v&RP#YQfC|(079YfLJg6ctlu=ayl6m5#(TBtq&h^J`jpC<*Tgl(mD4zN{9)2K;uuqISXq!=WS^}%n^%%5H5+K#M=~n`;~%-%^!4$$1z1k20bl^zJbZbR6*ozKo~jv>Sx%>^qsGD_VvF~<-*niw(mze!bL=n#WZO1ABU~KfF#;<j3Kc!|15~XM-PiDw{nU-<gi_jIT5*LuHc0=jQi!ba7P5#f4fEoCnP^q5cnklRU}CPC~4p?;y6XX@0(#J!b9Ct6Nd-ywDUbpqR2J11)ZqY`K5@n?q*c(syzopwnXvTbjF>JVR4<UCZ(a-{bOQmqF2>Q$|dSXKgGBS?neHsBrisY5&S&V8&<t5R4duS!j$%tquMtmL)qPPk5cyHGnSNV0+uMsrO7X*PqEPF^JnG~BwZLGk1ZPD2XH*F5vr%S5y^<G*}A`CuOoD9fWWNslklgKv@RmMK^D{xa2vlyn3u{N$`FZq<@APNn_8(8N$>zCPy#)R&y+d6xXhV?fN*-1Is=t4A<@BmGqY(?_$3k+Lk>nq>L#T8Yqx_VIue3|E2+Q$PR^3d>=?evw~^E@>#xe4lo#uE+76oF7gP?TPA*2RRQ4oyA~3?lr38f-l_Fsw!UM=5jaJkzkeC@@_oM*JSxw2OUrlSpC@?Lb=mGw=y+TY|b}dwhAkiiqG&jhy<{-FI^uLSG3x6nfF=b=odO{mFkGwo%E4EnBi9uH}xJ8kA5ZDi~Mp)yMK1yn`8b0yQNr9W!qrG;Y=?xA5TEBMBDCQK^o~UrdjK&y@75OMBNW?@9605WpU>h-zLUir3(f{cJkD8H*H++js46-aigat)*Q)xjJszAtu6Rt6Zv&+&sVn(k^+QVE8%5UZAAKt}8xt1-5-q}~0wo>NN%lmECe|&lSSH}p*z*yUM*gO<PoU+b^iSH8g@B0BPWeK2nN#WG28Ou~l&onR5GRwF;cx<xpTq!XQTI(0%FJ!ND2(|7g?@wzM#!51wf`cM`Zv4IHi7)9~0byp-M%J=sXh!k2QI6bwB}aIfT_plU)dQfq6v^?P!=iwr3P&6<nFr<9VW$O5W5B8?A)vX9^lq=Vr&vG%rKa`!Q}gqah_>h7E^#q5T0L(Q%a(hOoHtP>K?!ddykATd%OZS)7Qv0$XIl9v(M0dsH&FK&7{VBVaP<dxg&!whpHnyDZ3~Gl(W|Uf1lgTIm=P_<Q2;b#q&6zI_hAyC1=2y!Pk4y^Xm^ci*n|R6gCr}u+EVL#Kt&Fef#bgJr$g<$7Q|tO-#nt898`&hV9HGfm$t7BBukt#8TWDkfOS`3eCXp93(4vGLVXsDhlyLB=Fe3E+|3ak>ku09#)N;+tg3@$f!C!Nu9<5$C`;pMVdjkvgd@S?2ql@;ORt2NjerD=3bNEsoA%K!%v+H;CB%~ZZbK1MOc3mD4EoH_r*IqEoZ0D?E*%v&?T!aQ_!w_|UFBXyJ>TyN1q4nX9rtN6ixQ81@x$*Qv(X9<)LSukOX2>Vm)wl8l2Mw>kEcHCA=6FPrkWC}L}<!JX-b6Bt^;=(_-*WT;kDap9#<Rhj2!}m6vU4)_0`;!5v-r0u3rW@3P{4`?GgS61o_h4G@djlEdH0sNx`A-O9$H@qoCgiB?0C9Ng$CgL-1>X;Xgy4`D&r^Vrj<QQ`iw1SgT;7OC9<COiWTorU)SBj4QqOIy-iT@a^qXkEXizDe3p5fVR4VwRT>WurZGk)jC2V<W>ubP^pJRh+bQMZAgS>gV7Hn#D5SX)NT{p_OsLCKTR!s8=E<~g-G0QS%@r=p$vvh>K3vnmV?IXHF#<e*$&APuPYMykBL@hl38NF1d6&4Q0c6?0Pw6z$89aN=@%<zi9Hwq8IV<r%ED{}4)TIliSTF_=~<WH6Um_e+A!rGgzuB}ut!BOz=NehFB`^x;!5=*;gTFj47`U?&HU82arc!wJ8_6iEk7mtzQ%rys;6^~j}6+l7bQg7SGJ0c2s;#w0jJhYwRIMNyG;OUGS)d`y1RPhx$_P=Eka{)Kmf4a1q&K2n(n2w)MIOqfr|QKJ>AU4a_@8RQgh5MS}eY1R;f|XaSsO~nGnw5^?0b9pS+#D$A74eL2qP$qdGM3plKc>&UCTlJ!!z}0tc*CUVnzO6L;S2THH9i$X3#Zd+9Gia4IN1D}WPqhHFIEVlPI<7MqUmvYIo7wp*;J`dDQTB8`o&97oOKol}+nDPZDWPZJv2OJtPg+*-=>rlV@pk1QeP6$d2d=SH1i(N>yYB;X`V&wckrEqUVUZkxLq$#^Atry-bvUU_dpVQxtXVta`1Osf_g4DP-*PWu8XI=&Ph=!i6?CYOSEx+ZTqjLR80@N|A`Z0h_vU+{MPcZt-1)k2Lx*)R1X0=1PVvkwP2+qNENzdR?qR_OqCY{7DzUMDW8Npow?ms%re-Y>1RqCe6XU@y`}#OtKqdBnmnr$b0q@?)=ab+&z_X<Zb;<Fv24Nb2ERdOWtC=m)0i$2aTw6Z^yOyad$)FxmG3p$MwbMqqH+QTcsTt6Dw!de&z1T<vuDoP8O1Ini(w`sG4-oQj-YBxRavQXg^v047AQ&$hd?gYnJ>)NKBM8r9Cx^%*m5Di3q~vb&0aJ;$T>`2Q;}ylkG!<S__8mX}^+pttWNx}oF&Vcly5S0jnanXmb$AfcI$&_uwbM&u=aK_|a~vTp+7s6=!8zX!eFKx`4o{V_u6!0YD{C_tH!3w%Q3X_F&V(h3<>JBiR|;nA*W1@o^#=3Or|jjs1sG&nx({a?@0uJ?2Df>;&9dexI(p*awkvpvkQx79$ge&AMgtuhM55wa)JFCXYTF~Bq%ca8}A+ZY-aGJ9K({i}H<Xn^n|kwhu2PxRPjHR`d_i_ndUO-}t^Oenl0`iJ35AGhIGbm@vsi{wVlX>~1hg0b|-;n{0pJH|h|HXh)`F6hVuj%)xvxkZ?HU+)F!mkoj^a=Qh`K#^V_5#i>)CPD_ez}%`@YWOXXVvyc3j()t>hw`cW;as>lmcCu7@ejl^k1E~XyrCr=+uNa{PZHwB;nrMLbhU+2B$p9!l<#+AM0(>QqVQ?9_ayjyZ4Tb5{P$qk7A4Y*5xDZnSiWN~atJjQ3M;B!5oji2P<n(1b=TF6bP!G7KvAw00JZ_pvU1FN`{4y#Zbv~jVyqb&z`GeCs|m@u%a1u&7matJPEytYRr*yzW_}i~xF%+r;@n$`uH|th?MlANCD`mXRI$r_yC2<ji;bdrI3<O>Cvw)f;xU4^X^nP_bC*Y#4%p8k<4fCoTKqXI;@Dgf8_h(|rh@WN9l%IYQp`?}7J3dP`Fg>yK)cFRf492B=a?arKM{*qLdDtv#rk(E3JRg%Q0nG4O_3>M<HCI(avE}=vXqC|YUTfvzJ4J=BwX>A|MW1y22A+W{)+`$lO161y1R{kStLh+;^vx?%zJtYPZEa4X-%Q%(oEt4j4b1~<UVRwJynFSBjY_O&jlQkW7?m$e!@HHQbMzuS#f-seS-7-oj~#H)m<5&;CBj_KRs3mnmGNPB=a~zBHhLjNFB-&Tf9ratV%Gz6iRY|4qgzbPWD6Vrk8Hb_v4x2Jbvjw10HKz^y7_kkcTKT5)zVL$<>9hbC)BT0~AS@Ex0?J`f{(tB^jPIoD@!WM0(K{G_|Qv6?iwP-cmQ0(3R;$j{ypQUn#`VyU`udoE<omArNg>M&Q;*a8=ag$%LPZ`v2C&lJGmi^jAH27lh;kweOR|xTtS?{c)DxJOC2ITBMA_sv{y}`P2@S!+sH{Z)QkRhw0m9;d>i}6^zgC_^OjVC6>o|t9TV1N^?UKvH)r=&1!%;e9)BO)o3G^VXssxjS53ebA9}$B_yXT=nyR$&;doh;3id3FGYyh;mQ~60++FEkmWXw%_j`&A{A9v!Gp<x^e7b?o!o;;x{a_+mWdN3_01q^ygA~V(F{uSkL`1lR2Q90NSzdP3-90+PAwe_DU^8PBSR6vP6B3ya;Yf|Yl12jnG|n98_(gG+{F=N7I^eScc9t->arVqX9QwKcij){xZe=FBb*%IIs~Tesh@&WNe1<E)HF!l`PNID7dMN8&3uIqvR5Ji;aNZm@OxvTFh*N*6S9s9L%5lpi2){|2MUaCyAd^B{)=UDM5hQcF%5l<6xrNign2l2pbxQvhYBvVrD~4quRW1@Bj4EKQ^HzX{v&jMq@+%~&RR9~e>0$4k-mNTkL3e=A1a+gtL9*PLNQ`D;n;PDk#2oZM0UOjSrR2LSvp{-A!Uk4`)>G&JuIzkvpY6>fvDO&!MJ&XvIWYDj8dHNP;PAmVA|a|@v8G;DGGxXPmm-PK-C1jb$0+Uk=cp$qv>ah;$hDruQV|WkcPJ|VqcT3KdSjBZ%48;CgicbFK<!#n&b+@rnBR46pMtC`T?~uzBHxFb%r3^70i{|rZwn+3At+%CPeTT+!AC$k9}21?>bzg@=)e*buK4Q94KERO<K^C2)wf)FdGh=^)8VFzP*j1qa*#nWsZAxaNni+nATv_1ZgFTga{n(pr}m}7by=qrEx_JLjDx@Ic^kVF@_H)QR*21-PR<qoyVTBaAixc7HYn+Y86A!?vQoMdwb)Om&xM&!q{ly`4M!tE#t!UIyYRoxY6ZyhMvMuRIQiZ<`1BNS{}Pc9Wj$1TaJA%JTo+Kf@8agKvxEWm9{1i7j2X$uG=;8vR4Y1iP38RoRsfQ@p@a~qw;}wMq|~+;KY!<d=c!#Y&A2O7z6muK>^8t5T{>j1q7F1s+h3VKHNTe<M`bUzq_MA63fiYd?Tg~I*rj=olc5uzV}!Xqw&Mw6J~E$d!Km{rbF+^4xtoW8XqHv3KQ2krg-W=(Z%2ry#^(wH2aB5+3t40CV2KO8#GI{#GQDT9D@csW)xsvHm>;u|I?;b;KdLkc_VQy_O@*N&lS4t&Q@6@A$Ayr-<XJCGG?;RL704@3nlE^!@p|=7yCQrt0Of)xm3))Jd|w2S!igkIi^26lLjOZTa++j@CFX7xHkR)E{-KY4>bD%WcaKgohv=qlsoC!ft&Apy!*u3=NGl@AJ?%-6u)^!;N@a(iPMo3CexK4ODls}OhGokRGHS8MwLM^n2~!UD!}zpy`RGM-`OWT4!D^W5d=Vhz+qrWKu8z}6b2Fw3<wp1+co`-{jB%64j<uFMhx%|oyYS|g#get8{EDDl*l=-LmNd?wJ74m70RDutm_OM=7PjtPQZdk$5ML(A`})e9z_M3$*~O)6DvwZOJIUw2KC0IHnBv9Z0n(^8cW+U3~xi(Z1u_+`|AfG1&=^~<5im(rec~v`4=04w`lN3w|jVrDJnEiL!0T4mX6`QxfigR!98>85mZ2<sAuGQ?*7C17A3M)5*pdp-eBLERwhRJjTr-i0^qp2cy45}VNk5AOFZO8t>gb`A_nsY&!q}N&GE00L8>60-YWV=!eJ8OAwlUY^-k1oBM)kqjCM8!z#i4Ly>t2fSi*{mPP8xhe5G5e2@J~{1Gf)DzcZC%)jw(|3Wa#B)4UOmpV)b2iLO{n3qsuc9Q>m%YB9>2;y)$b1C=iJWHd;9DjtYUm3TR%3AGa@07%CDW(eQ57Wn42iqIU15=X4ezMeA%Gd=Er@C#h%6PGnI)dsC<#~k|qSz4z1wLV%2i+AHd)?}Kn_eTw#(|eVn5iOZD_nsw`EcZR}{5Y`p$zCCY2Ln(Bw7HOF1iQ<fC<L1PR=Y>y1nUZFWo6&G<X3SF!-x8<lNgr}ai?}hUXyOLfYKCnJai6K8ph$jz<#&vrV4rDBGM0_T*Exo7#GINi{>7YBnxo-cH4EJCN&ao<~&xjJ*~(_P4rt#|4Ug)l?0|W1+6aoY&`hKTUlF71aX)F(y9dycG4IFnm`om@k9u5@tk0*895R*X%r^*t5+AD3fBH*i!<GD&K&dHm#<KuTk`nxYuTz7h(=G=kjMW)-is7j{QHWHMbp{I`0u0S%KMC6WmkvCR<Q8EGZmR}uyk1BHO&>j#XOer$`r!nvj)L=o~bdMWNJ_?Tk<W@FOxL{-n52H>(ihw(-Q}?WrD9$3?kDN&lg`aTP>JVP5fBE51T;Qzyq)|;M+!pdvw9@l$a=RJzyBYRfgY2dmS;zC`JObg%A$FH*>cF<yaY5ESa*jjQ?-w(vA=C_%`L-MRt)e&j{vTsS1v>@pdW{4>i)L7ji+8sq%K8tw^L80RE88ggB$-ocVE>*a^L-!MVu3?J-yv9uP2Yu9t~GT00B(R)Nc}{6oTbicFtz7%Tnl_HbXiH~#_Sb(}QQ&%2p)J{p<Kj>bnYQ3v<|6#;^R0)a_C>ceGaHklf%O%p?aC#L~NrYCj-)eF)C#XhC~6IoyKeou;h+}{ljkN6kt<zYb#EagxENXKqyoos3nQk9c+=E?%fO9!Lm%a>7C3jXVELl`6z6ch%(fUw-`hy@HTg)%y8aSw)B<0Kd#5RvznIgn1{iYy|!?7V&C@u*3;BII4RTu$6Zo^?U)h<Xo=v<Si+otJ*{B~hIyGsL8GUbTZ_CGdrHGg?Uh>e3~<nad;=PUdVP@RC5t>QAMMi}R0ufaE_T6KB(}UcQM~`Y1_6<6&sUZwJ^nHP$0B(cn&20tAf^p=S`G)l^xU6H&XqghU*iAYOkwPK;c}N{d`f*I0_>cA5bwmLCTK@$_xADC`P3ZR;KYvgWRkXu>o(@eL6SVNFikKD7HdhD1dehC6A6r#Zh<8~B=`<2WSWLiAERLIB5cR;)&|Z!IZ&s5gbCy~+$EukI~LWKWqMcp_MplBkBf)z#6&9i~Qx_IkwHmyQ5gVe{=4T~?~2@UY2*Pg&vw!L9UtSxOVf{yEgObOulcK^p4ta6k7b-WrR1r350?32Tl%iyb^gw&gdlDF)j`mgWFQP5hJ@E~_?92sK3f^=dM>lyaKYIJHLHqq6mA9D_Erx|JqGkPUjwXd9o}6mpiI+rNQ$N|ZSk{`Dy{cA9Mbo;0bf=^P->@CzX<zyRRuxac??ZRKcvHd~x8=yx6;Pqec9Z!a(u+EQF31=4j*2x#(Gd-?>t7mWMd<jyxc=j(4j800NEm9zmsIN`V}a&}1r>0Y5hG`e87+4uLOzv)eUER!nqDk6g&wpv#6rl@seNaWaPFxPsk7+0X!=*I<1$3NPGI>iPGF4F2dG8UJ^VM}Z5+%Om8(PqQP+{rL;OB}cG3G=z<52Fhsf$BToGSIc(Ow`Jo+`qj02gB)W6<O7$Uh{n8=6n)=l$@c^f7B{3%`!g)4x_>83K<>Yxgy*E^&kny{)2N#Vc(MiYjB)*qQyWJ)$5h?HzZX8>J(aCl*Pn;Fw55vd9rgm(7;zGjcdFcLk5g6aN6iRy|ApR{>x_tNa-`J`ld;Ik2(_bD(k3LjNWSZVuXMw4BAql)MIVrS^1=Cr5J9mdlHa=HvyFdFeQl$r?j2`0q@6&4!JoS&<e`AcH!uYV9Y8=!#&gAD5n^{B(7P#s@lcJzsX3E0e46s$5Tw3qA7~lLNW2#Ji!6owY&8G4BU8u(ebL!hYxh3wAejpbW7wSg?eXR<AaLD^XjdBPcaP|WMSkOXz0^%7!Cx4BylX8+&nE+gPwF1O?176VT=E_%410P#K6>+1l&$)9(Dxe^(@ua%sj%pd?>|2+wU=h%WE2UG8h%j<J^CKZCFMWIj9p6@4e`+e`2)h+pGp9ouNLQvvK}DlaqR*16sh>pE^CQUZ2Uzk9kyOaYWlSp5+5D0!Q_(!zu6`joCEoM+G)qO*x%Z`ux{HLEdQd68uSv{zAf``b&9Oe}J$4Im4J?+|fR?`T%@CAY`NCeZzsm3nl$j6RADAjb&R1`mOf9ljY3@Rpl?*L7|C_W4WLkJp0o(jz7j7mug~Z2H*da6i-wQ<2}%0QeA#8s8Q`t;59hsc0U^z;IE@r_uT`L6QmDoExOv_A`%#f4G(7SMw!YDn$JDsMNQJ<)N`2vE2-6~WmRU!)^CnF03OFHa3<7A4ytbjo9>C^F_5;LYzjS!FA|RiTIS0q;*xiAP+DGkq*w)S%x-8+!3RlgjEBG=HZpK(RJn0?1j=FZP!{l%(&J^0??T0!l0Bt*?21=t{-#H{yZNJV_Xypgemh|wjGPF@Kz{1ElAMg&Ai}eo>Sh>FsXlc8A0BtnV~Gr_TTt-oQ4Em6<n=UaQfq$_$SY2V-kDs?f_?V(@`qj+gq4LWSFY^HOniW5wZLC~;zh5yV7KS9VTuQ|z~0?mH^<^Pkcu-EUtgTBi!PZf-ktP`J1gk=<NIr{KzF|K9q#7L+-^)`8zYkR-fU0Ez~eMBL1R3D4z3?>Jwh}L*q>w{pbO*!9INW%@EI?%9_TsB)#UiYCNpuRC<ZJ~CZ1ck0J^`+glc3aS{QZ!#j5LfqnO?3h8~xl6rN@Bu;0sx9@!_}!(Q*1x(PA}7x7FH59IqO-8`4bv#hSz#5GPc5|j&4x%V_B#SbeTH8xoCAA-nMBRZ<l09rakMSv0Gqj&iUJ5CheH1sDvL;T@*C{=W`2!S>Y36lbY4bNZr<NV~W^70$<hOr@HRHpiCSrrEFYv8E;yH(yja|^34OyBb(jxqatQ?#aCm0Dm3TXippuK452%#R;`>r=Q#A|*_5_d-0=0GSWw1}&{pXKmc$S*)DlgaKlj*nwy(j@ml=DaOTt$5~%n1#+Cne0SS;dgkf+?z_NE=m-HB3bnS4Ze)J}8p%2&q`<@1h;(z0w6O-fG2q85fMahf8~OU-jcKAZMjQ<d9Ms}kN>v%+9rz-N%2j~6l`nl}n9?*V0=KBJXcp0~8x;$h5jm)8$*W{5ngR7meaB=#`&<FmbFE(m##%Yv`l)xYkw!kermU*vqPqc}iTzrPv2ogf(4k{}*p^3~BvZgxXvqbr3k><RX~qGHw|nwFKXz|y?@Gc+6)^(kHq|<KG%$~Gsc?_;u%dZkDtG6i2XDM1M!YzMlMqgtdp1-wIr4!{K_w?f81AWwqdJWaBOk@+3;yH!HiZ&3Lh%8hVm6+P*!;B|?jwpXFApbnVoS7hJVaf?Y)e#Yl$#-mlJRyy5e()0(-^&JIxhkwMV?*H0HR>mQn-624_AoLyu6WKo`yZ5cKW|eIgq`0KPI%b2KEG?goxv@Vp7&k-;VfeyqR<r^6};wVAEscBF`J&>sKFwh>lrp>3)r~Gt$?@az<mewFEVV&+1DsNW8~IRshf$idoDtASq<V?a0rDAgdJu7Z=C`ItPoMgQQr{b^7V0nVld7)p$)#wMi@deONDK((d)AjQAb!(CZ+8OS0-(5=L+ex(EDvc_yoOc6WJ;vY^tzJa}g|8zo42{XF4RfX^KH)M!dwKVvGO7tR5o(Hd8b<e)&j<ai^9;}JmNP9GfMt`ydE2ll^4625xbUD4HFepHKptTDOL11>Oax4P|<*gGoXwc%WjnCXj;HaLLKKe<@&Mu$}h0`*_^aEYQE3Yiw~wE9m}`!-%Cw-A-&`>HGMIB)iq>|G4$ss}uRUp6OZv6Y{uKat)q46<O+KX@{F$^^QOsrToLQ(5l=ROn;iaHGpGy_{{d3|3P=#_IB`u4F?5oK(_nQKG8x37LIGdB0e1Vx9C0QYN4PuqNFcq8g!exb6#^T^BN!HgZ8jNQml&1Ko=ndk~zTl<nYz7rU2aYWxBq)FUx3T$?6|LdMz(F2RdW_VcUWTb-b^>kGwiWL8x>p5Lhl#rFXw_a1__%qCW!L=($P4WR`C;1p(&e@w*@jwo@xYR@1@VebO=hZ%6a!}t4I(j}@1m&#BmMJHe>|HHe8!IC|i>W*~rD0dA^zY_+^pW2?ez@IL`{E*sLc|NGdsiGEV8wXTy4pl0lXX#BE-0ZM8%5j}Hs3!zR3ng(xbd;E2mY;k@tYvG~iW^iLU#oe$fDmSn&T`P<DUV{-8w9*UBvQrpq`8d3{g3)t9K+#pp|{rIXHPW<^j5&=dFH$7sgltf;ENO}V!o?rsIdwg-jMrhU?6sb5IJ$h`*KfUNM;yI=}Vh+h9w0M1lJ~l?fNyl%|`~59|@42n9)Zd6_`xcrN32Lwh6XlS3kj-H0B}$cM3-ARjn^AK4TxO5y<`$5S9;!t!Hk)y_+g(@_)=GT#;cOZHklizTlV<>82?BE)w(m7Yw+Q=R89OT9cg@(NvTDg<B6C%l_x`ygNEqt;MdkJrRxLxXa=|{#`7!(u%z$OYV`prJy<e2~GgkTgXVDu&Wyv<E;V<BBJBz<vXRPexI}5Lrvc>BC<YA#X6g4pmmaRI?Yx76($i@cC2acM<8ka;AaDm6#(k6T?%HJL)*ugJiN%~=^#|8f~y8lV-*~@jbLrFG5_YqQ?D%rMW3#iYB~V}jf+VA^t?n2CLf+J(nY_cd9QWlb6maTpOc7>Z?)GmzW?G)qETghp!zDBCohL_^EEMuAFUJFeH>&&Q7_N^+CVm|M?ekGEKYPZO}x;ylwY<ZPTdtOm^JrW{yQ7pJmU<PI$Zr;xzrAj7u?P&_7w)W&=-t01cm{DC&F7Px-c&zN!DfVR6vrnXjTMuXi7%!kP0*W&_Bk@LUBmxkE;0M>qamfXiobU^_X3T{wKr&ifZ}837h?N^)!wsHrd0IOkHYsLhykN6jr8(0rz00TRl+Tqn+020=on&^IhTr+I0A!Wak`qMZr4##ac8H`XsO&M}hPD5XNxta<5(AFQBG-7)?Kv$IgQw+)O|wiAvLub7HdjP6Z%!Le|cz|3B|>l;0LC4Uaf`47T7gU~=(aR>wepkjGO+=(K1A2<d!&Sa`)zq52fg=HhY0vW61s_@F3u$p?AsU56~Cd<GQZgL~Yje$PbWBma=;!Z(c41<?w-n4R;y_nBl&i6kgKzoZmf8gvB@PO(Oi0Wfw@(7r{1t<f&pFIT7oY?%{UuTb}1FRcY3tzYh>Ki?@&mrsE2$Pre8S%&_tOR{4f%Vi7DC)<;1{7>TyV}Fn3(8$Zo>Z_d1(oaz+9*|A?2qxtV>Zo;^1R%}qmc)sabJ4ZF#aP-xJcht;ND%|0)DFECks6??HVH6!O#MBmU?+Y}I^1X(iG<7y0vlqcq}#l>npED;1vBRb3Lsubu0X^!LBU+#HtKG+!beS<Oqu4hdHCu>jx0D*epCJ?Ikf9Xb8ahG4_Ub+rO^r87h&owCtrn&cuCtMG}vdTRfz@QH286>YeAZSef&;1zTxg>Y_OvMn|rP*e+Db`X_Ai%?Cicn?BJfW0&UvFP*|OL5UuFb<hMWUFLO^H$Kv-?$_q_yk41=|=s*xRZQv5HV8b-+{RWQ+hXO-VvgY%S`L{LnN+^=6i#W4k^S@4TaRSrJ#OKP3jI4}G46d@FXVCH2!rFxeYl$xL3hQop7r<j=NIb%Fc1soH58bNHzK*!9*uUgM*47v0PR`>l5b~ZS^z(N~I7CyTwk^W%A-JN+row1KYksh#Zg2NxudewV$JH?g@sMV+XGA7Fb#)OgXyyI<I+r_SE2#-{+lNX8qE?4uari*)Xk4o2uG&2T6Tw4<!Z9E`1ja^b9ffF|T{KEYIv2l|RqQG5krlLz<!7klleUC*ST}bn9`!(F@6;pOcPMe8R4?PUfwIZy5LKMGCcbANyKLfmPN#YXhu7Z_#IlO%y_9$3VIMvVc@}X-s;=;2fV?N_<K9b4Kn^J(B3z{p!1C!fn9tAxBr;&_?mKIuwv0wTm+C^n`M_<ukE5*f_K)unMTz7W%~b{j@Gq3*BsgMvs@K~TYJwy_8wa%`BcpHf4#xQmj{4kL(i@E*0BKqtB2v4nqr2Ul+b;iHPF+DbIE0|LsAu6ac@IlLQ(8!|g>HF%0TJhWT#7kq;cX(QZ3PQw6Jpz119vS&SEOvZ^7x}Z$>hRm%^yeX#2%J@-C)M-B%d-<d)2SJ(U|=5mhdk{kK@7529e2=E@qpgL+skBm(UuC9rgz)2gJ7F>u<w9>$qW4-|9;_?WA8aufQv_5wWo$ylctThXHlIP}ZZSv4iHb#AhZ_mICV<CknJOYFriDABXS7vv6}HjFSPyF+d5Q4zrIW7$Y1H4~$5hc09iqK;l%8Ok_gvL}1!Y(!wbWC%G)1KtwUV1QlpiD>z<7y)FLFTc|Sv2}CoY$LzSrM^NA||6-#JgouD7net1J9)di0jK;izlL$_dTRw^z3v=4i+Zy_0_6$aNC|YN^{;#WJ)_HJ(2m2jy@Sy_C!Nz@L9GW-{kK!q62}_y^OBe6I6PPNMSaxMO@3NS)=GGh70sH%m1CQAL8PcBgGHQ85+x{!ND@!o-MT>N<&QW?eH>$vnpoZxe8>vsL?hLGaahC_#SL_6=seT2r^WkFyLZO!?sbOhL00)1ViIWXfn$Sgff9cvyp(ypH65|MJhGB{KlEYrT*(8<Kn;%+ae7?c5<xlA%Is-qhnKX<w8Sgq-$#u}k>#dDP5*egL8y%S$W5^U-lRLjm7o5tC@H086r_M;}bgk($z=1KBCInZtB6S)PPUDE7mUO%CC1q&Ko#!qe*nhb9w?s*X*);Ap=A2GPhA6qGX0ho<MLuh%hY^zs5J6iXQrI)D`{JYVJ2^e^D<II*^K=Ibj!&hKW8gy1QuGRR2Z`3*xYbo4RQ9nl?sE~N_h`NxY0h5THYq19sbRWdOo2$M%v_AgE=n~qmV=;+CDPTQJ34~e_#kH|k2V0w8#tTTYYv1*i0H{?9q1||{Fdm=BP*+==RSH%J-aS^GHk>gMt)9WN?ylD_xgxUgfZfwPrWt>!03<=`e|s_YxZ0!G^GTNhff#CXosq_jq<JXRGEOWPofsLa+opDTaAZ+92<YOSZF!<?-rhE+e-FO@22y`J3fhy$K9f&>m+b*%aIv~u7R6FisNY8dng+rR|gRC;V0xTEFX>gf{4z({#M{nn@#IFLXI@yM#Uqt*=BOVN_y^OH6_yuj~>UmZ(#Ppy7{bg443TUP?!u*_He5w6&$YhWYZ8q9}-jPI|?z7q{RG;BL#s5S9fKrTc5-~yQ}ht4AIpx*+T(alfwn~yUMFeVX?~u7Lux2;x=+~&RBT|OlhJi+$hw@R=%S<Tw!#R;y*?(?Y0&vJRxL{CuKmQjihcyx_a{VpruILU&mCK!s9z>zv7r5U*1?kd7T})yN@qOWWK?;yr8*B;CA00(c}s;^}Te2XyqbNi%`6ORb$Ne8Bv`9Dl+b;KMb+;^&N&PLNv|XpfLTE9AU**64e_+qKj=;tAC<nHm8c%NTUc-=K>{cV>{6+VjhXl`)Rr;_CkIMK$HS&xNU}s1IenCL3J|qoE!3cJ@2?Y(^_v`?^s%jir+|#$>ItAe)10!+j2ug@NmC>@nkC6UGiP?djTnALWtTVLpyt2gi*dn0?3pe{OycJr>x`TvJ#zG3?#*_{X#9A84u!gszH6~q~UJF3;0m%X<JUmv+}NdK@TBR-T!}{Z{!;r)|~WzY?s`Emr*G?pmqh_<L(5oAGEGzaJn1Wvv(YYw;KuwLfC>oKRXpe&io4n7MDGKssVd207*NEUNTi+vB8La15QY4dMO0@7&k%UYK&bEEDm}BI2oqTbmvDc{OxNKdQ7m`=9m|oTA<kQd3lyJmwDS`9{6ttISHi>=Gn$gCMNQv)RFx#DX2g1Py+~BEbxQw{^(C$+GSnoego_o3HXI?{WBGR+kx$d{{m}iVgXrDY)*mi2cYT@E*(nUMzVmR6i_P8&1GDShZbbY#hO#beAXz(1F;Ve(yt+?qQ^^I^a@^5diO${#CK_{&k<?GH?kIkb4qfx8o(*NXq05P5qH;VqDL?OXr5M2mkG3fkI>>IKa|srwU<lPWfFKleVHuMaN?b=I&htcPK)*!yyGk1?QDYmekR_vilhaSBeeQL8oAlpXEsJ?XEFGmFW}$g_!WI3GW7LRDWCaZpf@c@^tI0ZxV;zgmlo^30ze<ge}Uhl_bw8B+x4dz1<OYkJCP9biR@lcKY%A)s2k|vSUs`c`xDX|s75PaX4(uLA%z(ut&9+hP9CnTR!#eCPVpRkrQa_tFS-Q`bvwnc*V)x8v2H6%aYL3}|36P89$~*C3#%~Y3JdpacI(j(=7M{@f8eBm&6}X}%52Fb>c#XDpzl{Rfc~7StF(hIV{sT;V6XXc@L2~_@}SS)2RYsn-<dCVm(cz+<%Q~R(LoDPt(!h8>I!>JL!m2$uNQae|1enucaaiLL6;ImE^z|a-%H@7XxxqPjZF5gJfWU!j%|I(<P&4fKu>HU^cfmX3b0u-dxT{)T*WFjB-^~bR7AQF{DPuF@ZbZQQV9QEL-wI%1(Z&DY)Xy3FIhDzvclClY8Pbxci2?*_Om-fI_i*EZr7BxC8*AJ29}=Y#b0d>22sGUT(*)bdkBSfi=rQ043u39{6#D<=qdXxkdJ>(f;npDU$$CQ-Fo%B{E1m-pF%Ys<o#(kTM}rh(G)6gCA~+nQU8gRfOR~Lcma;cFc-r=f)gvOC^ddV0XhysiHlQdzi~ky24w;fgfCmeLV^tm9U+qv)D}GxQjLCSo|dhc7eDUHL0^nK@lMHdWqv?XtP<QnBeZS?@X_|!P{Q0s6gW9nOfWf$>v8AGxh@B4pn*hz*Yp=*4;yi#lragJHMeILrap^Ts}G$%Td$r*=<NKlD89%fEurgP!e!t<+S1%7f=-$k1~7j-{~ba9y_V0M7{M;+-<0Z^E7<*q_}ssq=OY{H?6tpqtk1#1lhi9#olZf+4!lq)rc~O)1ZM{#3C@oKSAAJ~L09_;cHm3=)FCCTR&0ARa}RV&nJeoT%l^@GVyG-UIJ!Q0Bn_J<Exd>gov-{;5}T;RKm7W^n|^~8F|}VquDw8K$fWrpMu4U1BV&!R1vsXQcvsNyh~60aTc?(+OHs0+F>c17-iZS;|A^<E!{>(&XQ!DvyGI&UUqBYOPEE5GeIXAcIV(YY>Dj!^2if5<=g6=w+_|yDnq!jxAfiMA_wv|{veYH;ZQ34<AP3|4?FDKq%++`!8OqJ%odhiy@g9sD)<wJ3&$t_O8=?DoDn1j5LRe;hufFqHT^YQMN2}+9u3Vg7<TK@5OJlN5s@9qr4?61@(x@$jAAy0*I1gxH5bw6?1R&(1PiuTe>CXlk8DXD_asZRifz&Ed!%1(pIsfdPKz!XklB_x}!f`M>U(76Cp=}5)FDM@HjG7e51>P0Ch{iaJC57CoKsfZSTeY@8g-3px>!R*!9yG6-fuYYB5^!Jki9Vux-=Mh2^meYwDjK)`*9^;oQeQ<>%E0D+;z-SrOIm^yw`n6w`UYuqBJ&0eSm3kG_y)B6N3gi0SB;N+b7re2{yhQ}UB?JD4YVeD+3fUEsm~*eH)+ID-(#!SKYh?{^iMQv4f@Y@VRzhiNi-_$2W$uvlg6)j+7%)T!B03m8&#*i0bo3Fxxu1p9nwfWFrgSKfPg+vJYhCPy)DN|*s1TWXiwxZcA!lLL8+*IFrO7#dhTf_=S!cF>`#D9MG9{0spw?0A2DAd!3V?j9*ic<UqPumBh@&_+)HMskG2g*opU5Hh3IwSNP@MaS9XUgDgOR*0t;Nb9X8i7BZaQU3eHttZ=A@R6`O;#=prd!9@diOjaxmrqgGE2XYC1zAl71Sx9UaX1ODG62_8nWn@qKqoBkEzWb7E=6kQrBnC!A|N#U1+a7FiFi?3Xr`!SCtPkKvD@Xl^VE=1fb@d=Wm+L)cn*_lIDq&GFe#4ihDi!HG4uc;-I5=!A51(;9uno2Q2>}OzMNF9k08%LEJgEa6T!JBFn3^ie5l|3r~Wv}}l4#SVPGSA0kC2K89<naz-QS>Ekk62DpQT=9#nL)3TSbZ^@cjy99X*YtF4L%6Xlu!b6?vYo`uGS(u!xB~qYt;#0xBnzVaO(NIRmU5@q&jfXtz>v?t>NpDY(RsY@PfO{T`UkY9Ds8k$P(x#T_OO!)zj#Uym=ihDtdyL5frVD=7`fMQ%E@5wP_wxAva!B&Qv)SU}oZew2fFP43qI6TP!Oz%Wk3vvAOs(>k|L~K3Lpi71D6S2ywMz5`VMaMyrFtl}}@>Vfk8S7r>z#^G<VHs+3A$kT*raF(+TlX7>eZUG9%?p30?|n{x#?L3STp=VPPLO6Qp%`h*ZhZ(+vcpr`WVmpMIhn3#ZoEeR@SeY=#Sx8)GIW?S}v<|WtUx%OT7Kw2d2eB`d|A)INhnaOd?Ky;u^gVzNM5*Qd46m<h4A+0nm_?AhBTEXzixC3yIh0$*(0+ml>#vV$Dyyd#VMb0>F(c~cyFUqk&)Y^ZolFl8$SP&??Q5Fnzz>xh5{34A*&0nDGVvOyaFUJ_QUtWNlS+n8eH&6pIiPU2NnQZVj!+b^yN`oqbD*Ne8c-f;AW={XXEYr+J%p^z&@(~!o!hrWPT&W5JW?tm-^tre<l*B(dztqT2isT~V2$Hx;uiDBx)i_xvtE^Ivk;;Km8$#{a?;;T*0LzK>f*H|y8YD6*hxLl+JzrSB-vV3X&!xN~5FQ7WO;okc3}^L{WSAaSRrzZY&A=ntz|v9hXv)0{Lmo)!##mIi;(FI{Df0;ZYQPe3xQ_}PspC)bFMLV_U8aUN$<8z)`~$)Nm|@17`@?%@LNvU-pjayLD$GDOM696#pX!HJ+GZ}VIGP|7FeS{i$Nddi)zXI9oUA#g4#grd+i391B4ibe&C=xMXCQw0rs$hzz<9aPc*biUH;@bU;x+fBqnO4K=1+NzRaUPMvZDwe-IK-8KASmCAr5Cy>_Lo>PI9P$FGs(*@wyTSEWm-?d9wR-YQ?7AsyB>j;t9eaPsPmTan-B8Gv$UzWopm0J^=g{PBqqi@QNRMi*g-jw;spbVe1YMdW8$>V<DUq#XO*uWFmVijEQfnu6acRfIp|>?SK|&(ACqQWXte4?ivL7CGJ_2K8DT&{sQZ$`s)x*!-eaMMRTyo0bDO(!hi6ZPnS@QeO72ap9&n*4!cf?#Hr9*Qtmq*y;`;x%c7|!vRNx^K32_?9Rc)qC5+c7PphJtHb*o9C)Rh}=jWTc5MKW4B4vzP3#l|~7U@jYjh<#VK$j>q5&&L28kB&92K2M-0qE4m_b~ED0`itGBHZO%9zemDX}gXu2NeYORyQjzL=c>6$b#YpxXNXD#-F4F(XGxQv6BQg6Fn{?rMUAW*h10#K_<ubx#B5CCO&}NTHn+H&7CDt_Fs__+LA(g#jiK$&FPj1)^wxYtREj-w|C72K_6rIzSc3jTQL-TWZJ#z0=5{lc)DgN=(Snko&dEU8{Q}Hg4j7(I?b$hWQq{L(7Rq;1u<0k5MeRB&7Y`hcc65w=CU{I-ANVT$e>>Kn(b>9FA3V^QgGw^knmku(Je*6_EHU;eg+v~zq}>Ny)f4@{m;NZ|8Tq+@;B>et758z2L8i*{3BQ~@P)<#EwZgG%fkzBq_wvbo29Zl5NCg9eWpmv4+54yxjHBaGbMyQ%obt$Jm%aIG(nGb5O@y;ZxN*k1XISY@%3~vj_xg=Tc4W0!z=ISvZlqL)Sif$53R=1@YG%<StTTe#y~Vk%Ix?gUGh<vC?e9T_kY%SWAo*Uz*30Rk3*-bI5=&i2YX?6t|4kq9Aq+k?wWu;BDJg?lft~mC^_`6t)us-3D*9C%@qwkC%{*y{=d%<e?GzNfJ^>$+TQd84#3MlPxx}W-GEsNfCr;xt{(gh+M$WoLBg<_4-W=2bj6-NKL<s?;5j-I+@nmEmWVVx1!$CF@cA>HK>%5VHNCv4tM@-Z8<yAo+Ih>n+8DYur=oC;L*0G5O|+Sq!H6bUchHHGF8@+@N1y1mKmvz!<HcTPZNe8FaT|8doO!B_=58WJD;{u`hd}8vr75}Q%o>q89mM#@YSl|TU?&S03Cv-Ty3{jd>k_6VIQ@We(_Cs>U0f&YOrS_Dix%y)sO>oj7bqd|)T6{vVlit1MFgaehPonaonSK7ia>Nir{P1xC5;-iFu(J-E!B~F=7%(})`DEmR7lI2KJ1CXc0Fqa1U=UHZiJ)1;|aK?(Z^#98kl}Pld5#iEC&GcY#ZJYql4;NpfYpP)pS@gX#3RU%J-=0@kquDslr{Hdv3;+4I4MdFxk2wua^924UK`iL5|h)6gwH#1go~*w$OJo0r*!2Nc|KyOAlV`6w{$LhWeg~QUnH*4c$jfiRpliocSFC$<6$%0d1+-(z#$1^C6)iS3%>(P~*r#Wy0onBB(`^h7n<);p($eT14A!=u%;0N1-Wr-F3O6mwJdoc_1gunJV(?lOYfM0K(#MN%`j#xkGs<=Zb8%bMT?OZIG~%@z%<#uwC3m?h<D^;9I1ukF;Uz_eox^NP#P!-HiQ*aP^29c)!Q{w|b22F>rY9wH6%A9}&|Is4y%s?uy;vK4vW;u^bLK6c>}@+WLmuQ!tFkK~*$_;46+Xm|US<`u!e*_$kVAqv+X+l>($Q+>pyl4xqS>(IX|y#Wp5&5A(cU0v0lOCFtz0(=)SoCp#w^7$uT6Q$6}A!>lUSfYmNEf$Z#-C7C8C-2k{l-$!54$u_4Q<w1TS`$t3gQ9&2;O6s$V5%NlP*|AW&*3j09#5=v5Oh=f?0EpENtHb3v+$}Ve%gWO8%)*<Y)pCPca6qe^pgAJ@5q%UKq9AsoVK7_;$lZwncWsylW`c7I8EGr<<<yeZXdvUzlV}7zWnoW92}8bz>B&jBdys<IY}28g;oxD<NrUT_3@D)KyYcQ<0bT5GBOUfMz!GOLZJty!8ANcg9Vc)Dg<(_qwB1YD{kN1D9!mo}@xC3mW|-?$VXn|jFM+6RDN*__a}_(aT!BwkEddA5SdK%cyE|R|F5#z_Kb`V6zWDSI%pk?$V?5SEN($2=Z-F6BFfWh+A?!&mK3{m|<Bm@UH_+;!u0~>`%kfM#x12|@B5Ky-Xrdlhtu%eS<U5%pDebghK&imA3_t`C2E=YWi>mm0yqPNB)D(eBCqI3YGy;;AP#I*n@PLak+<S=6O*@}ibARZm2UfV?_@7S2kB+pan`{9?unc0jj_aN#JP7<I0Q<JFre38#QV}jwHU;$kJ6YuCJ12$&Ksu-9sfjgfyi2}R{bKm*Z64GITNF-}o)0p+I?;D&|3M3-4_hKhf&;iUh(JsyY=<w&$GzM)Wu2auwxSthi_RaH{A(vqpO<D7JyqK65pG;fJE~>&PRANYk8UapI&e#XYKW?RRFOkRZXc-l2=8-=uZ>!pqy)R^Mp=Q+>Jt9&q`iQ*5un_GbbM@hszpnIj(au5r)B6tJYfGDbt%NM+y@6UKM!Epcn&CcnheJPnSFWQq`)!4<|_$^;)5PM-0d=D6MSNq5K*t%3IV~-DuO?TGf@Yy4bhp@9y}3Bz==U{h356l67bvf0ALXvRQ?s9_5TUG^#)>=0TJCxXR%esp_^le^y0(@>0DdXIGqHW!rN2(wRmAtrN&nt`(^--OAV*B!wvI1KGcD6f8MtK2-ns?J+nU;zonuz_A()a&$v9LHF_Q<B=TLb)quEUpF2sp(@Or6vQ40aQB}XrmZ0{VLeGR6&%HQuZQ9To49sfbnpxw1DBdwSW99rmI;R)1apTgLClog<cZUJBRqbI?ne%!Il?VGzYo1dZX<L~=wSd*;CtXW1hru|(&zFrS*TZlfR(ErK#FN(la@=~NK+8#F3g>2$(Y=j;XzD`Ea|vY8RwB^FvD=1oh=LEVOlu@|Rl6_-qP_FV9m*3qqmW8Z8O?66kZihB7^diC3C{&asMWyU9Iu<GGO7b_B9K>UwNF<S<K<GOB@7LO0I5;)1%+98$=}AIiOLD9pHnOYj2@3ev`r;E`WwQTgC3@yP)KwOzv#|m0X-j^<j*W#P8^Q&BkAt;uLA-r<(EK$tQLPVy4Bd&n9u4yb0fV9PN7}m{ZS9@D{gKmY!0xy2)vSt)Mz&wDG`wab`wu^Tj-WPs!F@|Q5+=R{0yfy{nQ<Xeejm!>1FV<h2^49b-H;8dxErmdUsd0Q!U2lkyjFCIY1OpaL*OwG2cJH0G0aJVL5wYq!E5AHd<%ru8>cLkTo4a$C4%>n0+L_N;3Wyc^ZSlvT~3k8Dk?n>(a3>4)6I#A<M+umD3HVg(}ihKk67~ZR~I6NDM|7J+PtVkw!qCj)5CJD2rIXAPC_Q^VY?s(weZ>nqC_x`5PO}%L^w7twJb?XvfPy8flGA$-NJaW9-lQt-}IlSnW4b1fjyi*Vsn0*z*QFj42+BB}D|II$=x=V!rlJbQCLe_6h2D)Y+vVZiO;~V2pOF;A$3+?YU);%SfW~e$Dv{iuAspSVr%V&5<J8iy<@4Meb*1Z*3R7t&J+57&mq{BKfOV?-t@{nVK(OwyGvbIma&GSrlG2>I&awu^BZO+ne2(+?tV_6V<%S0fZQj@~(<_W4?03SJp#eXS4-B*MJHo6c$ivLu>Yn-H~kgfA?zBt1!@Vz_*q2kp>~MfF|O4K2t1`pMOlDRVJX;viJ|HTx@H{@xAB;<b!B#YuPoOdDPPFgY4SWOSnd!6h+F{E!c{*C%|$Q<HZ+Ofy844C8|FX7IEV{#@2}ODT-&CM-YSn&t5)92~w$svJKXA%VPj*;(~BPeJC_0h__R2z#bwvb*y*punP(~Z???54MPxbJxdJ839{~^>*Fn2A72ZnT<`E$lbjKC`blAx*Tro%A~gS-d6JCULV=zVvL{`pqYobQ)gfMKv_D=sw1E-r*Xn+@t&Lj*cp3|4I$+3E*e(<kj5O?0f#VZL*zSOTX*qrCt6!dRhTA{=K!?<HdNt9|@E(E!&*O}dCh~s^tC~c`4GT^<q^rk^d8AQ~m!sN{;C49tWW2qD*0^W{4_!@6U9^TzqjM9Ij$$kWr?XL)yJ%?1c10+-AhC0oYJOI};xfC*FnwPqrx+I?i(sLmhj_hXwcxb^@||yzW{bWh7Jo7{5>KpDlus998+}OOS^3obMeV_Fie>8$Y!@Oy>=MWsKzt`cLV&*(BD}I>C5vi?VldbItd5TEi5k)LRdw3%9}gZc?IsgOFE{jdN2!daoGI)X@OIbJ5;3qNKJ$Uo*sI6+ya;Rr&ev!-OkHe+;W{e!4|bADwJlY8)eR}<CB4iy)Je9NZZ@{WdVi$BGA0UYoGTa_)X)kmQ=Nvuh>-?)7O|_>-6mSOpanqj)*OkUM*V*si9%1J>F}d1bmymcj!LJ8=>})dA9X3l3&TtiK4wcOIQ1m&ywg|8ee^^$c~(&b5E7j~L={xYy+BmCw$S7-p-)GIl=>uzI0=irJ<Mj%e&!%!zAxeuJ@qGIfV?ZYz?t)~p#?Cz*}N7Zp?YmPLe3)}i*5Cqhsjb51NE4SZqtRgn(9{5nE;MGK02*A^QbRZ^shEduW4~Pi#C%z&;H%?$vRdNVJ2FL6f#C5-%EyYQF`O19Uk*>z9lE&F>)pdcnbDN$)uuL3|J8mSimunlT4q#eB|jb|J7wL8NQO>LZJT<Wx93JAXESmN$kTGMh<WQhXgjm(}K^Z?aGv3ios(xt_-`g4jio|a;2~8tH~JSjskDp467xhO`UlyTQux<d8Yzih1h+)z_|huZu~asOLLO%o|H>Dw`4)I4%9d@XIfnNcFG7t%}L}5Ao=}HWyp+$1%t3+Kofzfva(fN=iR_bGuGiPpx}C6dHJD+76@;+t+Q)%)X?F{3BNc)+f5q|Gl67<V9lA7xWT<|b?cwbS`=@bAl?!QFtd%j6h8wvdrj<)8-ycQQ@mVzL7^<3#jpgP2-C<7AEqrB{xX_^0R4*Ql;JLuXhZQqm}68jQYG&uQD;bxzzjr*-BtKU?A*#@HfmO);Fg{#cluWb;|d|?2)(x>XSGgAq;q7ec2R#8%;B+UuxethTf^}SzqBT~i>Htqc`>8DT}!dY&iFZew1`Lb+8m)k4!sH~vM7oCQQ+9H?Q_Kfjj`n&K#m+dzUKHR1J}_`>8yk5J%#A#w_eB(DhT$(Mq9s|;n?vb&SeX<)UY9ZUz>P^V9A#kruxFMfTXcUvMBOmKwmVnv}VbGNcuz67k}vwaiQ#QD|-Q|5nV&rETR{l;Iq6fB;c53c45iT-nL<K8?OvYT)Pi{HRS*Q4;zu5OoHb4dNFFc%B+m*a-#TWlr~6polZOQp0rDgnlqd<0A|e8HKoops+8zM!y^dP{gbGAC#=};<VtTntN~q<#C@pJ?=+T+DcD)W*GPQ2eWrT$GkbgMKlmRLDFKDzYY`_IZaady&b#s^UstkVIky>yMC|c^QkyRGOiI@5yK!;Q<b#`6-U^tX0fVv8dJWHHNK{+1v!=L4)}d88uq0t(sS28~G>D`<TN(sWs3%Rm5<vD|@Ge_?Utk6smrkB$hmR+5=Iwi6P$Z-yvWu3m#rl)O(TTs68-zi4AmHV3M|o7O#~&_m72xF!$7&LtzI}L{6J%-M9F5cPk?6=aY<<vB8m`=cl*gtDuKA}pr%cO1voI*(T1=PnG=O7R2g;$)vkqNvP-2S}Q~P?u4$oRLi>hE)<d8Amy4N)bntbnkOJU?8io1AP7t)?u#ZA0M-%5zKQ#&=-pBG&)S4)&T<iysqyh%F%jS6lBy~C0*1I%mt^3-{o6ZB{jXtS8oeH$p1cRr65*5x#f_IQ~`wG(2TZnTS*5m`uqIjY&}*$NKfgH=i7HVDSQ<Z$5=^mJCoqIJQ`oH9%Hht07_TA!HNez#+rgtUqs@XP!y^2tyQ3G1hnF&zZLA^i6N@+E%UPu~bLi#7(Y#+{ai6=K8~w&Ar(J&_*Wjq7BWI!GLlSDCJBP$`5;&K<<CJ!}0KQYdaYvRQ8d34U}UQ;FhUxe*I`J~)>)b$J!hzo&+7gE-M_-K>4rW2t)vFs5$znJ-{WmOgt3#^MLfedURo+SY|fHas=;k|XbrD|_-_LULxL{+|H1`VjTw9$1ecF57!l4flO5C#76H>J>KaHox#jy}@A+wzFg{Zt{?#P&C_l{#r^i(wBWTG}as;mrEB}w8B3ty1LY!u)nZ%p9h5;a1)l$&|#ytji#_6n>?&Z7i<m0Cvmrb*95H4T-+~!DR4ywDoY*);ZGExWdm<qMvu_cxtO2YRtR83p+JUG1N*?qL>0fn;{t_;Ss;K?DfHQcnq-g=dUvI$5W~R)%ayjV7fN$1N(RN})~}zmiM^n4Z=Qen@8o<Ekd%0p@e?6MZk+zjI*(5(K818Hze9aJP;eJ0n`OD(BwZ1dnZqNxW2RIw+$@af9pT>TceV_}pc<wn^$VkB*$9A1%{n;cIYat!mgR#A_7%v5(c#laX1vl5^o6ZA`4qZOXGe!KV2k+`ZI%Yp(+7zNy|Y$W;PJhY{=0=TP$^J*Jm^S!K4ek+ccGqWBE8Msk?FHuPUTO)arF`+*UOl!V>eLI(|1yi_n@L+bPhAdd>&9h-l_cQw>B@}@doLDvQ@2EBb5eXSx1uxQdjjYWA>=<@G>oo7ddt8rz_&goS-Z`1Ve22QB;RJDVA<RSc6qU43#_tIH*u!ljv71qXBy4TkW=4ss`G7VxtXOX)xM?(TYUn;rl@cmq*ssbl?MLJ%l*(2Ldp_;>!{MPt<DZR6Se*^Ac`i32i9_5f}=vJIB`kXes0{VGa4-;jJ^WatVscjD}a-Y2Jhp0QOO+j823QwW%7ds3WEm&K#Q-AB%wbs{0^0cnIk1TuhP*2}6@r%(Z8WldY%Pk@_~XHmwdCA^`qGX%ji=h$!X;d}n~mpEntxz!oyV4mnhcs0jr-sABd6^n~nXEfn7FUtB-3pWiDr?s@YPNhD*2!fZN$0gwQ`)Qd@Vb{V#!f5?90?UhslSTL?(w)mejH3NlJK!Ynu^O5Q5{beO<)a%7pj}nEE5u{MY8lZ?iiDNiG44EM)MR{37Xq0fGfE??^kr%imBwb4hxFMr;<OriEnrNCw+7hq`{9^5YjIn$ovKVnKp+-`Rb$O+LsaYL%=&y^<`6!}}$nkB~tdl026Ll*&rNkmR5S3a4yTMC;ERNY|3??vv<ZD13)SwQR45d?0vj?p1X@c`oD6iP!et}a+rU?=ZPxoBeTQe@6@YOHOwxoT>BJ{^G^KB^OXXhw_JUzbWYBs1G{SU@*+Jyrtln_uN8XqF|v-sH2N--6Z7>($`L?@2nz`}k&eFeh2qD6(Y3YoQqKsc#aW%2b^(Bs_)1INt*Vy1o;=L>^fz*62;T7T{u_F*_+f?S2|ywR)7=yLwyUvOuMcz(%P-rbr)F*28AELDjsc;nMZ!q}B04g4Cju)eAGe-~G%ACsy$BNv%;Jr7{qG1omc8pcE$a*<pMH_GVc2rY>LJAkyxer$giJ_fl%_@W8f!SwRUkckS?t74GXXt}6n77v_@m?)F_xHl|0*aB-)3WP|8>V+7`6|clG`Ku&QL-2$$sl+Yj4mG1i(u>{tC$#wB@A<PBN&no8aB9#=ELYD2iO1)VO#x2TT=%)LOcJB``L4No+zYU;CrkbC3HD6DDc$z=JFmc(0HX8~``5J|E-^Q1YH(%dt4JiaCj!XpAbTFbfs+*a38u8rL<Gw>G&j)PQZ)hx77fe>>*W-Y<?q%#{;v+aPwT;{?yVyV%oMBp50hKjVp$A(GAxuI^t9<tGKZk<sLen<W*JUirMf*}6tFC@RqI3Me!Rk{VypiEDK-|e8x=^I3O9dThQO>1cO<4IUNtcg?XBrwdT}IS<Eo~uB?SraTC!^RO>;Yd@U{SOS{SJ~+K4@!#M-Y6a6LXmCO<IzsWJ%QIg14F5$F6d{Z;q$TGz`?46y)|#0)`indoKh!cBBc5+k{QD>q!~-WdSft;#l4g(D8LJ@wRY+1F`hEl1#9ZtVypAD)?Nrj!9o$CVxAmJRLyC}LMOC(~^Q1%}@zU+ILyqr&tO_0EnAAyOR8hu5wo!9P>ppFzr@jzH|=)g|;_*Ius;OHgFVm0O4^@A&epDlJ$d!or?XjA%1GZ<0GjV&J~bjZwtZYheTYnDv+aW}bVeP}sEF;=VmEgrak>1?-~Zn<y7rn1$~-i}V(Kh1*FDPIhprfLYm>(hbpDoQ!<tsQ1IFh5BHdJqIzeTxGbc?t_LI^28amnDFRvekyU0NCjFbT_MdQGB6>w^fq>h>~sHrBIC)J!CL>3$RGn8N8)%j_fEr+s&EQhVbBRSUL5TR9mZ_}SrRG7BVyI0|NBTMgYG?pXD@ubLIZF=S78N!fGe6jLBj<1^!~Va3i<48I*3na`x5ZR*z|=wGHy_$X`QZFM?aI=l&HzaqcfN7kNY;YP`{4GQOCu4tBA?wR6_d;*uRT6V!#O~qe%yUyf+KH5hcPs9?3q@xrkQ05~<A8GAN0V7}NjKvJ_hR{}qh998HJ-i93M>fY`6F4!0N>iXeg5yl4uL-mw`&iI!8}j6HPw>^JaJ4DQ!!cQzdK5rqaZ>-(DB)57wU{^w<qcEg+bVN92#hk8Txg>By(n%1>Mkjt)T7nRgGYg+{YOw1WW>I9Cp(3>j2TqgJ?86{s}jd}^b12LpPARQGG_IFG~q1ThI9X4E?tjYt78;o;%i3SnhP4ag>->Ta#5D7Dxu3fDZ1U{S7tg&;NRLB}ZId}sfJcik^$leDB#|Aq`GbN$lG6BD1A~|S9)V=tgA?ceeu*OA#$}3RiB2wZ89@8wqpBKBXan!E_{FFPeuLyoqD5|z=GV@gajjKIV{)bwo7wF3Ka}oA{IG4A5?pvxTrQ%r-6HW*SyEZssk+#NuGAyZO_j2&F5V`VNXvt*%Cw7-voG=^E?o&{PH)h!BolSK!d}cX$K=?Y(h2Wei3difG)JkTjamXBSID+O+WXaI@{A}EfmJ!Ou<w5es2jB<*1F~G9n!8)|SCuFc?UUoQl%b<b23G|>0Tu$PFriGh>&~E0QXzvC)Rw(_=gS<N28=EkfBrNHT=#(ELW7YU;bqG6lQr!4IIDN-F#=5)^#@T!TnIC=fqH+OFagiDetk2_hQ<#cj)Rr`(ValYxGg9D1mW)sCPJClmLNfsPIdZhv9K<(%<Rg4I~2j2GtP0-C!14gCBrJ;Za@+aK_`FqrowDeaf!k_;SbH8`)bZ?J(=w8BOW$oR$QXpQI$RTMm6I~!z1fWG_MS79+kPSN(d(@xSios%rNA^F{j75D@tv*jo@^}H+jpbo?B%P{sa$(i=sG?zV*@^H?tur$m)IsNa;F_TmeC;uuc-T7)V--aXhUaV<VI?rnqwqp=yT0cy+`)KS@&jIYt8_kM>%}+H$B+AJY4}_t+3p7K*+FJ+lojKJ8|C)qG%b>!I?)rm2nu0kJ~K^h7+Q8r}TaMq0sZ>_vb-jYOYTF-?Gr4R#b?y44Rf84Why51W8t8E=^_c|Kw2^Y2r&7QP;qUq}NKN&^pZrfhx2*WKpTHbSD!HTfNdvGeW9t9}Tx*U{q?<eWPTw<ekrQT$yyY^`qyp)*p!V3#@zKG__@WRoSV0}$4i0dg!ijZRj${M<pbDv|gEny@N#jl~WdyDvUM>Fg7(!d<)KpEsV&w<r<}g#!nCGqbr#J*OTgt0Sf;1r2l=yMF@fvOwC2Ksso$M*_cYcEqGr_SKFA;U7iofu?xNr-mt=21$2Gi<Xa^9i*i1K-@?&LBMMX=rBfL01esB2*>%wC2Vmvx`ML{NFK+xUZyg>eGAUuqQK7VF~kVLvXd-BuOnT@6IiJ}Ug!UK=bhoLqPEe?4=rwVZ3?sv_5^hgDLmEt;}7IaA@ll2SVPFt{YA*`ww{CqNcC0D`5iH5z5T$_6_?#fXkB%Shgum@@hIVcOnI@AOM1h~o(H>zw8G%%ue>BDv?z^*Sz7O-1}d?*`!G4Hx}vJ;X_@7nF=CAUMGkDduW3Dg$(RZr+LhYJq9HZDTw0sGI~ONG`edQ&`I1R=8<I9TmPH_`k<1EwbOd2X4b$5qD%hlJuqaXP|Jw60#z)@w^m#;(D&4PH)N?Wiu#(Sj$HkMFl!7QAIuh`5OgsJH5OaA(1v<VyMXpdV+6Q2yj`0#rmVy*)dT*71X_G~Y1O=xg4dzOH)7@a-YA3dh5Tu8_N&7>FG~n3<4v9dZhaXJ-4L;a9y8-S^UDUvZCqSDAN5>kaRf~XMmF}UWdbuslhjX$Y&$d>>$|GNcAwfJu1`JwKq}WFzO@l(JEVP;-)vg<S$OHtF!Xgf)@W2k=M!$0?NkSduAg{F*T4^P|h+d1lQ^k@u$>=5Bu#e)UetI=+)shsB9NS>E(hJ)iiPQinv&ydq=bM<#sOiJ9CHW_ENJSKG952Fy(qWZ$H!opMUUzK|wWxi4;y++CmKgZMj0`3|sL83;wIKe7Dh@79kOM8EL+V*~Q)_8$$y9DOf=sSQWVF{%9z+TZ@P?=9a2}=@?L)7P8HuuYGCn1rhPQosBxp_b_D$fUFNJ2-mGh|(JX5Zn{=1i)5p7x)^g@3i6&s>w``V_tUCg}1T*|HEkEry@phWPa5Q;h5B_q-7L=KyX(=<x?KlI;#d;t?cLa5A^R1xTbz8Ohtn1)K5%@t-5aug3GTzXz876YULqL7;$)c_}`KmNS}-&Lecm}8a6>o1Hp6>|SzebPyYKs+oomH1w?j8Inqagu79|2cu#Nh2&tMK<YMZ_!XW(d}{6%U4xMWz3!Q(C`I3RaRoZ0u1SG!SQ^ultd#4&l;u*{6UOnd;B2E5RoB>f%mk&>v)rCC5bJ1f~|AdT42G7cC^Id?7@AVYDCAAnmL)Mv`n;!_iRIkk$Yf@&vr4`C7WUHsqf*N2NfzpvzXFFBIHp<>13(IMgu3ut2#+Xj`|;(;xIDqL)TRnm24pDugJb-&71)~>F+$4<Keqa57ax6Yo2#8p3L~Q0k?cZG-ViS(6avZq8{Eq4F<H69G#tl@(Ca5z*fM}l3EYH1RkzE3o8i0PZ?0>(D18arz~7i-C+jZEhF*0*zPPV-aLmbA>r7S$?i75D(_{O=pj!btOG|eV0b*Ob!wq${yH~E&GN8uyfK4jQ|d){-gg*fl9fM;Jlrb__~ZF`WP{`fIw#dAF%AmMYq4YENh=6h<l3P7h>$ycfZ?nQ9{kVy(}M_X$7RvIydSdeP#w)KYa`iSYPj4EXjb(I74C>wM<ZHFzo{TsCeK<g|66uGNjIltW?qz8UBSL&bwx*%v+3>d!-N>^Q4CH~!qL9N%gXY7%w##GQaZC`1kBUbn0lc-@w+#WZSLqj4w1Uy$+MIT{fTn*Gb0rHmuWg>5Q0s^7;h!mFYBR69|ruARGxk!BM272KV^g205?-F(Y{YI@)eVCn<M9^Th?7Cu&UcK^UP55iLEIkajU5FsDjM<fI&0}#uex>pf4ziu$S2)j0`LpT&(eg4bKpmzL_3XUUsK^TNs3z6GAINjwRu}TGFsteu4C!rdTE>SdlJQ0r_wtdK@!sNEMiZfY`|G!)a<u2*3n5-q^onJ)hkYJV&ZK)1VR}Xz(6B1lAuqk2ej?KqVYwMQYpiM*8sdZ?c_EaYf94pT@t1EFodJ)&rKsTgbIKX!z-`<EELQ7&d>d1f#k(RW{nsLv+`K$H{aXWpw_~Qi^52h`Y`Qa**6Ku?+C}!q9WyR;mC!X~3%549A}ED;l!^DZZ)4tOrrd?KES)=XHC9e76WLd;${QF5a?Xg<|8SsfW6Y9ZATp@<mQk8wUT$q59HqmRM`QeD7chw@e;kfTMaRg&jLs;%l63zAa5;#H&d|P2Jd~{XGxpa9<b&&w8LaRkE>iY%Jnx4j6?DAP8Pc`!-j(?hN4Sdt(UfCD~d49V+q}P0|U@oRVTfYCW^~02k~x1Wxenm5^K9uW(}{mJpYPo=Vz|J#edkU?Ms?$&j0<4o6Pw!CZQ4%hK(#dinwYtz?jVt>#K7#Jq>L5EaR42^{HrfJCEW0!Q(!U>tPc?&HFBCdwm9(ji6l4l<XZ?&{HWm}t^BaL2vl$C&=l3j@ADP-%TJ+q#x4zV=g3&O?E;T{rc{6i^I(Ky3x#JQQ(?@clVI?e-mu;Q971rhkp6kJ}3bXBNUE6EcM<=uInKcRw5kWI+HH(?B5*(>DAni~;zpE>{0uG1tg+oIF<8-?yn0MNo(U095e|H2^pOIRLIdWVc%n68(ia&epoHV{CPmy|Ni+o{8SlZO9wL5Zc`MVg#lS2rbiY-r^@=;R@%ig&!^SQUMbwRBYVFS*qYROF6|Rn!Mv^r{fc<V5xAVk$0i}up^&P6QA#W^|dUPxyBr;GS+@CT9N_(pa;HZ^h!t7T+85ewhTuB)%nlNFhhPC5+<~@Za&XwD-W}{90w#Waa8Z92Z$ZSU=5=DVoSdS)lv$f>Ns^}g_9`O>A{SuADDxZ@<jY|IViJWN~JiF_q#7mPZ8&fAn1*HH0M(QAepJ34T96W0<K4CH?<aG?Jo-xtvzVh51&TH#vuMQ77RN1qPk44unU<u9Nx0ZU|g)mdfBt^7Wo(94de-V8Nu^HEMdsQ+f%VM4b5%2`4Avl;6LQJ5_9OtI~}Z7rg5rJI8uqSv0x)O81M2Hab2K)LV=Dd{<iH1O4Uk{VSzKT1nA?hV$e};#05wY8;c{u)Ru&3gAM<j<H>c<k484vEKPjfahtW%@S!7q!m86p#!Ze5C_51-Cj;?xxL9zQ)N$QxmDgj0-RdfYPa`cOB2!qMyH>v8+{>br0R)9P&ZziuY~sq7bfO3VvDIQL^&ItIMBK9hDzxkd2yFyo5DlAakC>wRnYpxeWq3N?tXWxJZdOZ6?jVEL)SLD155<5iDTZuG`Yw65KIV;~<j!NbGu;RSj<VO{2;8L~nmtQ0pYNh#15(?XaEV9d0(9FylJ<3DStuy5&j)Ud9nC%$fYxclaJE!3$)vdWZYsGcxCnjYs0Ze%INPcaf{~q#&>k*e&SF|ZuMkwtx?kR$EBr~K?+q5D?Ohtf_rF(gD%8nKm~@>}2r<OFRshEbA}owR-T9+1iwQd&RuodOgi@YEWkby+D_Q@-X~pD%6VX5XG0(3Ak%00rc%n4ow-|^S3M}VlCf<H9fDdCpj0bCWrPkRm;p4v)fs6w^M#Xs)$QzIixWCt&qe!A?Mp~)WPwl~FulE(DPm|j4eO-5z2HE@SJy1Lv(W-@1Mdpip*-rJ$7KVBS{L2X;&Lh9AMP-~F2i__Ij1iLy`D=co3to}T>Nz%I)2y{t&7)^hg`t^`ocarni;<&wRLqQV$Y80`trLXzjZ~l!vW*)kh`rT<^Ul&t66g$z*xcO~a;fo#HLAUzw#7Nk_k<BEvJBQ1mbDD~+z1tD`CXkr007x}Mt~bbiC_Knp`R)$H@_N_?*!@pvWf8S=hUk!dy|9vLlG`hKrZzE%j(0QQ=tU%k64cYTf%sR@LaWZydc5Z#A^yhL?JX+c1URFE)=JKH#3}jg-KBgj64Z!Ps{2s$)u0KRK#0z%A+ILcE3)fu4nmV?r^2Er4y25)xC`_Dtts(xA}zawVpOUZ?zrKVgqGxiK_~og%YBYrAgxcXlB!XL5$z`|D@CN*^V%3CqSezo_?5pGs11Dkt4#%QB)ld6Si|p%~lgH<sHdQFV*xZmykrvv`L-IX>`??m{~`luo!cDi^L`nbW-!Tq}rBEAIUrtcW4oH39-zMHmN*kMl{r+*B3a+jMK`j&Il;7UwMtssVfMs;|7`-Y%sBf&4mL|qy@t9k?lwryPhS>umNw!6R)Qb<490@A-MPeD<V{Y$iT>8{_zFzl?B*)dxFhGe`WYu1jK!Jn|}4c)kc8lm28Q0vw{TCI(bO&?5uK}&dQXR8)|1}DL!W<3Fd`~9xX5oGHW_#aVcC{#SICo(vcKMRotzLah2q9tbL<qhBaM2Dq{+x|HxyP9F+Ay%WU>E5HG;Sz@Ac+)R?QH>C)e(r~Z<sw-oarnh^Jouc++7#3GRBVH}akXPZVF#ue!Hh-WOVyQIXYcHPzS5axPmx9e12v7vWj+pz_-<k^QI*HwJtF$lo)V(*`%)f+4*mj!j<P{!?j8OD2XmZHKBKnG-oKpXXeN<cGiKr>s9$tiu8$r=d<@(}IIslDpBc%hmnV;+XJnz6fJY<TX5htWW>!+vL@bWuT2C#;@Ls)-xtni+*Vo<xh|cFxz)qb*H)!)|19i}JF%3|ce;!x$BP&jiu(Rw80(P=(KPsQ7D7GqUw-V%N>JFTLTbr#^`X6!+cByD~+B4@3I5mY>!aVJ8m*a=PaUi5#c065yE&yuyZN2p$&81wV}jK!ze!)ZA}GU;0)jx>E+PNjeklQb=0B?X~LzT+phVxDsvpOdWk&16reT1iGsMMhV@&+N6nLE4B+a8JBkqn*0Ox%$H+JN*tButFWo)>+0l&?=6rD-BUPRCVwZZZZYsoV0*yn1(obmU}x5rwL5Vyzh-L#gVl~LnjaT^V8!(9b@ywY=u0Zaf+sA^gcnxX0fUYv5IG&^Qkg;tShb%@gp#e!SbK8vhUUXzCQdVYQW1wv^@$!lYx+d`x&b?I&A(fj5mG(|NENgq+e?LBaZe2u5%?h7Z04d#``+UJa#1ekvjWep&wQ<@9RD-lXtcgb{wtb@Fi?6?5L{G=?KY^{PSG2);W<p$hl}%?HDrBk$E~IL6!kmN6X=j>tUxhM8HiXi*qD7ssl}yN1gcT2JcY=fKQw04S5u1<JSQ%a)4tJ3)Xjn9<wk_=KQT!E7a0{NAm0?8Q2rImuxG~%Q_;M7Mi_Q+>LsPTPQ?!E^65A7x+5#_>L?Fa=7FhxK4-fbc8mP<<p4_L{2CuXbzwO$a~vDX6>5W}e-Os?E2T^_rIcj<)M<w40!-ckm;sRibi*2)piIbEhfN1DY+PhiKlE4OxBPa}IK?WPpvfn+>dcQhbV>MC<05x8Vg`jsLvE;H^q9=z&}x~t6FX1B(kx~OePoDgQ$d<YMdy7)KfG6ONGu}JbnYZhmSH+0B&HOrF%$`EgJM2B>XQB?svrqQwLC<OONnh!x|)9ZjHk=KRMMW_*g5e>bqJ_SH;-UrI}mHq=JDh3k@=|%XGJLJAvL4K1T|ts3mF^ENl?JxSU5Nc2M(YR9-cK#EBcxwUN>r7uYAY3VokKyJC(ggE~jbhJwC6n(4{gX^w^NA8y8howNur^T>XP4DrU^tHiyxIwRjy2WO)3;a!V5?)PxEZqyj7W6C@~#abP%BkbuG|hywu!!j`y8B4vnB5$7AK{u9MzeTvw0=dClYvr^K#QfOE1Q^>@LWsycvjy>*u8R|SXIviDD!eS(WgbF+gL4hLJ1qKloFeC;w%z%M~3?@*(0R@?;JuHZcUWhQk1)0;lFqjGv$s+nY4i`z-=nxU20|O%>%mYL5^T4o~1ulH>fy;+6Od2z*9ip_Ey|1YJ#2J~)G>D)NSTHa!KmZO1a5w~D!4Lt0K>!IN_yEk|8wd~#VZmU41q~QBfM9@x1p+mzQ?0?NIqvHr3hq2mg@~m8{p=`X;?z`>NOw)GMU<?(m~)RrV`LWfr@SyF!LW4Gkde~$O($t(J(=P9=|Pr42<T;$zWUy4s%@##$T7zoYn)LNrYJf)mlR8t7&1-?g*)3U$uPpNQp{KDYVINy`HH^zL+*a|2!C!(G+CZTJbt1|cWqu88K?Zm5ZPoYt0*sB79#ab)_nRBc~B^$89FlFP}FG04)&tldl#}N8Rl^4)QujsihYK1&WXrQL#ZOph`72bN9!$62Lcir_-YT#67U3$pyQ}9K{BE6nEHM8K6Y+Ksq!r)BI8eq6oZxgD@2AjHy&YqVyNgNL_&H!(8*1xNcD+fJRS<pLa!4QnY!@pl~E;^If=~vjzkZC&|<YA!$j07qjUHvmY6EOaCLckwOJou5(zo26V^YD1KrJHx{thLhy+bR%V&g$!<q9{LX!EDfox9Lo`qDEvY_Gr8dUuRHzfO1o{`4XOqrU(ic2vi>r+zvWP*Nhgm@+{iSMT1nx`&j=h{)uV&)@%vk7r6vzc*R=#Px+ox+t>lv|q-hf}IP=G{oCHam?uWOB~j6%%=+Ql8RdoQ|AxSX6PuG4V`kH7$D8sU;V;yqHqGp98HgZ%%FcP}EnMQ;8=+;>?L={MRInnQ?Fw*6i+zusq>nAtKWUjhuIClT+-MGCVDJ-Cw_YF^ilhQ=X}*Eyax|6^qd5kt$QF=))+=(CCOw(KI&2;+;90mS5p=$P-dnivOykY%1s&s+B&ZX<H)Krjp9gtoAa{FglG78%Ty3!_4hOZLGL?N@djA$0e7?Jtq<(bA+ixL>F;U5ygnVqTdrGxu_<qs|=2(`A%Z%EXrI$qDW3T5<S9m7X|BCS!!cl&Zyyf&v?>eOMjkVwans0YI#UKo_Z%)9W*l6MFx3lA4Z*`VX1Yp8m*I|v7U3L9jT==E1QeyS`7wU^PT?GqP|+|qplpqOofI@{tVMmbdCBS8=+R6Mj|l^vHiKU(H3Wp=IFR0LPTG_fd#3%s6>f=;Yl6u;Y9lvA&+=E>0S+{PAHVvT~1w~$IXfwiI&GTEV5?BjkT$Xg_K<?6;(5Oo@hMvT1P&j%^W{$qMvRYZHup7M)AZkCaH_693F~kjC59AhV^P<>}iXy^M7yGh=wAHJ(0wuR2dT;w}`L5EU(~OnT3>M^AbxIq1z-WBEgsvFUV=+rBq@VW1*DgiAJIMwUR%EK^0liCy^jiUDN90wU|#GzFbNq)hE^}Z&A?>Q)L=4$wo10D01>eGObgmb&F2q{~BFs@i6q^h_J7ojQI>(?T{^U!GsNwJc#@fk(FyX%8llR>929GN>Oz<l$kp+QJ+UkPH`C7#!u0Mx(_?qi<6OHiMI$xJfbr*#_J;fkBKT7A>r;ZmAxu#g-cfYkR7ValbCOEnQ76qlA5QOTr7>`zsqPBF%*AD6hbDqDrQ~SF(R1?s-odW@?=QbVrm=_b}E8n>1iuR6)~LZYKUz`&^^7xnJMG58h7KekV|c6IkWy0v&cN0viiEzOJZggRU9s3?^(05&QVCpMvZVD-h-&pPK#2gRP1f7y&F&f!({;w6bi%PNRb4sN#p<o1kDmj3q|9Q91f+xAOsCG02m@55zS0t01yQItIe>YFE!5h`~~7rq<U9i%}$kn=`uRQExz2xsjg4~#2NZ{Kk9JDIUC9uK*-x~fm4S_T{C`-D;u3kY<X)H!{m`WsXf>-8%UjT+~8{7`OO39C;HYnpI3d>GFS2-f=jd2F@4b0JPa%y(VGlgDE8&DwO!c?lxb;(`S^eYl&Ld~W4c2cv)zV)%*9#eVr}K7WVrM%GxHxI%>vY8O9Yo_SRNoj?xw12+V2`v2|fTCXJ^{vsPRVJcJD(oX!(TUVAr(C|9rl^j)=W}o?fg>Y!8Az>RC=w!$2bgmX6I$cJU~g?W-6;8gBp0Au3lf?z~|8aHRB#$&js;Y%xm>q_;NxDhQbU6v(_#CtHhTh@gOxm2}oax1usnc)a2kgXfU$0-(D?bD4~uech%@Ff>t!cv`G99UP_Nam#9mdO#&<BLx%eKv`fGxv(6d1<3@cbF%92%|Igmd!o%SC-<1fVz!(uMH^?)C#eDRz^92<kdXD!DI`$aKYgcaj#r|O&5qry^%#ECeIU<`{7fTmBzBgTk+kM10VC^G3@)FWvEt83mde%McW}6Qc1YkqMw+sbA1oeD^E34h7rUAZtJ(TzZ1A$Mm@K!6{r6{nfu0l|$nRJheK{}fyV^^^Z8yat<zmZUlCNq}(W)u{XAF3kb(WiiYFVkbH)3g(xJHrh<^`rc2X)3Dy_`y>1>nLZ7`3fi><<9Qk`&616`&jb)9LTDD@l@x`pgzad&o-00aQv+6ZSxRO$g0*ZPg=raH%L|6qySQCRSqtGOwTaYJI;)M`%f)UPw4~kp($P0wnPjPDN6m@)97|>(uC-8kIQ!TMr2Ra@t9()=_GKT=C}yz=yo==Oxh3#=ZXI1heL@`R^5$ymXM*xrdML9zqVz_RxWlo6P`sz|dhs>r&H4if9ct-A7yX$SVLEuxI=M58Lzcb)g>)j{>~;nAA%iQ{o{OxRez%J5#k)XQf)((tr5%-1Xq_UwVXsfvKFmdNztNOWm%Xpv3XaI=0!$@=ZucVB1U_*?rXD>5{&&t@UjUiD{u9K^W@q!Nw=tuOB)lu(E$ecizy37RnS2c#CKz2nf2Gh6>eis8QzT(e&hL;&uy;*7sxE^`E3SXY2c$Nlwe221(Fqhu0JZ?f!pwNX)-YB@EeXi+eCg%T||Wcf#s_r=&i|^VSkt+T|UZU*h!}?XG}V>VxZ__T4)rWncq^m;6tg@k2s@I(cJDlp50e3DD5>`O}&2f#(or5skfowtIn-0jkc-7WSTKDKm#jJD=-YH$8E8Okij9QPD{zKS+C&*VL?YtZ5qd@JJ0RKRWg*TYvu4?*B-vFIq1=`$5-AMGrq2-5swjw8RrHI*@w(VOQ_P+Ex(vla?+HUv`I!b!x$x5E5!5`Lb7FlJL^d8RJpD^$bSY&`Rr;#~{gSLJ8~)wyL8XeDHm?A_16N(#ThR=w4(3YH3F&o=fvoir+RJ#niXlpDZ|P_VNjqh96~+6fhKi1!0k*kxNr?f0XU62JN%eKNA%io~T-@39rI6k7_3wSs1W<F!iBC0cpBcDp0&w{SmN#u3KVv&M<xoXquL@m|V-UJHMKbDI-Pr4+YlArWFgHkvodhSM<Yr+OJ<Td_*h}DgeR}iRs$A_#Zm=0rNSo|L0_-Cec%Xf73?L_v8LhtXvh#FBi?<O~TQz?lQ+QtnO=Cw2P;<nJiM&;#D_x9>6I`ig<Q>f&u4P4V3;l(%+3x{ZBmLfQi~b88LDJMnr&__wek1aTb-mx|=4T$moQpB-fEj$v_#00=7N>UxS3J$ZJmlB9_M<fs~+1G3I1UF>ljbHNMxBtZ0AxHvkIQXhJ=J+5aP7WE4|IR=nc#@Qu6*n5_V!XwBX8uRQt6{>yCtqu?LHTBbH||C#d;VFXZSsD*xB{mlt+$`JovS!G=JfP14qmo=0u3;Shc(Nsa*xw#Xa&enAc3=Z)C+b#7x^nsxNH{$ROVjgMUh?Qye=+cY>Gm*H&<IV#ibO3PGC~QNd!8L?6jMu~f#!C(Gslnhn?*Q^~OD`KCEwN>BJS+oJ^M9d=>px>foLY3klImlZlt5E$DlE@vQ^oJmDD%!T_z2t32VO;Pj{ZRDk^F&M0iNt+Zq_`B($`v1x(u0W!s25%54zwawR$ico`mRyC&7TV>)isq!PS#~W`Q<Oo17Eoyd`VxxJVcMbR4fP(3F5**SEa}Rs&mDSV9*d&eP7KQ^_HGgW=T;`%Io60m@}L7&QvMCU5`N+nfNbmE~SaSvN9z85MKn^d*A%31<Nx+jcnB!WVNafPksWHV>g}AfF<mAVAF4UI_3+ot)W-6E2LzH+8^7wZl7gr1k>wtrKPAnMAJw^d_kF0V;Z}r{)!F)0eivy}=>gav3cN5K9$;C3)`}REs=R;^NpsF#zLr*N$bKGMuZ+;~@rmN}Gxa!4OK9?&1<{W~==cL0s1wdJz&O3V#T66P-kDQD8dD7QV*6zT^x*Z@3Nh#O=*zOmCE4hx{AB_(sQaqQgC{Q{L{ZEb!yk6Qi6$GC>|3R_2uNPRTH%|IGpU09?}>rJc^7mDYh!rp`Z&l9cq<VlGLh%CZtBE2c`k0}=K+W!Wy@9`sz6&k}ElgC#tlu%871Kg&imIq!d&%HRYA0gwFr&ZDR?mw2LSn({uqA0J71qFyn@QIbKFd}zIsB!}5GTRvVO92p6x$5s!|XXh#7_6U!cUcF;ct(Rs@)f1PP*?PF1L@Zy<6)wcdJi`eAY4<GSy^3?tJ!&IhnU5D=uFPl9DlP-AY{$u*3$r=S#0k18r0ADGW`s~dfhWBz-mX8-K(lE`KfA+Z8jTVEl4q1E9{n+>@oxsFl2th==j^<L3KYJwF3jQ~&7N7Irt1QSd~zN2vRkT|l8g7H(Pa9A1}|IZvR-NTanrQR=i>2G$Hf2d?fyVfBQKIeFz+$yfM%q>MAuk~9D5-{_M+W6vs0e<dG2i_I%kY4UtTPv!<UGFt+j+@iS-P1q`-KN@Jyh|JoK)|{CPmaR570ki@sxeDuVb-hqK`&qrer@i>*T+=ChAHrGT0-(mn5<(l_lI_q^qt|C||%4G6D2&tL`FU@;ty2sD(+b<Aa>qGl&RX`w5Si8BUF6ZK$+00J%gvLZA8+Nfs}19?49(eGfVABI}?kC9M)d<a8K!|V6(2_iMQp0>*tqvEguCZcY%Q$)Xfg7SOPpRjq`BlU?EJZ7~noHC1U+_%pKe*z%SN#VX#<h!?|>L@lt#R~n4g?ZAG!I~j&l|%>SsaK3`=nQ&?@8s*5(J+JlnI3{-8UJQbN7R(h%B7T*3!Bg-cWJdlqQQw4t;-F;{Yci#*=F#US}4xfMUg32a!c0|+@khoVx?#+`{_)!ET$|s+yM}eP9UJbkf9B7RGfWyi@5U-rAW^&l4LXz%SjfEGjTnyaH-0^Fm<yVT;+}UIDX6!0={5Igo|2YH9LYnr`x=^QPae>@8`YL5@@&L<JgmP+Byv`8N-X?M`E>LwW#Xj+^|^y{8oR!E^Y*qH4j_F(Foe=S1Y)BNGRzB0UbqTmuG^nC6*N5tW5)Wx<@EhvUC=K^ZC7Oc8ZRdy$8=&c{WMefBm&fC$KC<l8CVH*_Y>iN^|p_7NAvU8W+75d-?u<@@*n0tS6G=b;}-H=ZbXRuo>V)V0DXRh_O|()BIUXa9y;n6_k&nRbMct8kD_?H)$GOzNHl>c?hxyB>~MYQKf<6qa7kP2O8KMiHVo6i%mi|k~3J8x?OILIkUuF>mKCQFjp~SOhHxHK}U03<zntL#q`_Wy$!CuVAuhiTeAJivUW<*_J)|jAlE5r2)hlZC%JIvwhSxBH<#gE^FUC+o@LB8p^d^|>x8S)=YLEcR!8l@B*>j9q~6!K&c8gkam&Feq+K8oP0$4ph<2vm8`BMtk~rQ@_I%>tRD7fSxEG&93t5J`ZpJHugM$80OjAk;atTB(4VY2$r#%k7FN=SUDQY!tAaQ3acnpbADyO7BtejFQeWh!mBXYv#=tP>xJhC)hk>1<hOOFitkgA<LApi7OXi{Nq3vNcrC7<v*I;LJw1ERi)5)1pSwvGL*E0(Nd7oMFh{N>Hpp9PN;xzr6neC*7bJ&_TGjb{lAoCRAJgaMWD-t(zi%=gLH{W{uRN7)5mXAF6IJBAL0kI{9?Kdw9^&=nJ_O6`fS?)k3Ce=C)xEV|~dO#K*Q9eK4bWOOmdqZTTtz53|;q-(Gz5s)GQ1v=0O3IYQ_klJ||k<gQ21FS-r)#Z5Y&vcq6P=cHp$ZC#Ftr}BPtuk498_MJxK=9I_QRtq6PhiQF3aE%0S^_gx>Ety8fj}4TvBUZp<%l5viQ@S%jtHy>>3UcO%H`#dChT6rVyM$A;KN7ZAS<<I1|9##<n4gh-}Wtyy4+N2yaG(4>h#TaF-1tA?gUiNDS*>^jRVLWKF;kGT*+!wwIDTJWuk6QjK=?c!REX<zj#j~rZ{YB`bB^o6A{r~ttZSKmx*$UQ7|#!T*SG1&1cJZPnj5H-$MJNO-De>u%mAcZOZ;a%G4~!1ZXt`oPoo#Xk;?}&DHS6?(ohS@co;&Rksiw!?YF?3fJBGWU4p$A1g0)U=U~YGFH?l`+Y@99VWmg@g<ZEG5VaxO$KS-=tCa<sxB$({W2f#_(qf;+S-I)$498swI2p?VISR0nqRXXj>yD)oKJ@tlJIVLk)vJNUsGxEBTa9*?Bw3~$Gc`a>?MS_kFZ?j3*U)&|2_lv(dk2^<A)n4)}i%_QF`g!g<V>SQ)Tw#{yqH01}I$-E$HgkT!k>WoK?a7{=N6p*-9l@_xid$TwgFK#6GA=-EyLV|8G(rFMp4=H_xQ#NniN8hgdF-a&yJ2l81O2fsL5~A#T`LhlwAaUtbP&-^7hmaW~*^lU+H8=#X1WXY=RO%mO}2zSQ0o<2@`pRBkLnM-}0vCP>4FJIVl)yaL$JirWSR%AM0HSIpuD>zA{+S{Q+Z-$uVc7g)uMIv7ci--7{I20$f%f7I_;Jj?@!HQ8^keK*<UzD@K9RID1ZpJU9*WrC^<5QgZwnKo)6y2~2SW7~Q<tF9g|%$`cJSz(_JjXJskU^zF6DbO<iCz{mz&P1w^BN2vQ8Q(Sz1a2b$1qFZziUI?)99XRYRTDH}7>apJ_=F9Z7jR9%1ObNLTGR9f;6J#kd*B;}3c$INVsJ)!P+Ex|foV*O+G!26qdIAsF1s+nPQP{Z!))e~#jr@>QC<q5g9k&vPJW)%c{3bscz_e=-ueLmW`4%`Q6SZ66i$4EMgIf^U{A+<>oEh0{#RZshoP&$Ld`R8#s_R&&Rj(~5d$96$?tvHTW$yKZv<JuaJrVvoEa)8+Z57dim&)w7rT2zkiA`R@&Rr1|Ehhtb7C8TbdgvbJIc`loc%#U3F&|5gSt*ImBFY0Bw7g@V)6O^dT-t-IP2Z<VE94upOgLN=>L=bVmdew_Wh>O%!hKMDkK_RvFA+>vNGWwOGA<v?&a%))_*@~0ls|RNjN1W{ncmdgeG14@7G1b*Xigj>rsx7|Ju3QggtcZu`@wjkCo!h@!;dqVa&c5)M^76^!iE%G9KC>w|D07bXF-mUM0KUy;yj!y_n1ovwo;A=1&Q(Ey7l0n$%*vES{N3qRC2!<!hUS=tL~SeN8daf*I#syhFW8GJMCrF()DNxjq^WJ0x~vwRYM%*%dU^OE}bZw^lw->fOchm2Lq`ljuD=oGAWNu&yq{CbdE2mZs2zP~^`&Fv3E(`tDj%@|S>&Hoa-w_f3mJ-oxOYDM+(E7ZR4@D^#p@EP&F@1Z+V4krfdz3_|71vG|kpO(M91I4y3~#Qj=gaEY17FF~m7ozLYSq!&4u6#zBbYYf@i;R=6YiFmBUMAw>NT*M6aL8-rNS$*l_dtvZx*@45*CR-f<^l%8l4Z&HB__6(1P=4rRQ5ty*U$?<}gZ1u+M7B6Y22`meHdK6kJd5nTndYuVp)U<M_kVMxdj?%w@oJ%`GEU;rd;K1Ztj}vooI<A#D2b6q2`PCKo#J)z4-Efl;k*=lR;TC;>>gB(=6>q2oPz#UbT!|y%zN(~E);1G*B7;4s5?@2-QG(-zI7~7bmlMWLr?dF(tpXhl1!z4w4`{nN*OoxtnYr%QtawRg53^&g~`3@g&`2vN&wvUaA6}+c|2ae6Q$z?=pay|uIk7#77sf7-le1zCC9|$PUd>YKQ-f|?oBP3O=@pJH+&pSTE6%3)Hnb2aH_P|2bZ#deYo7%c$64*B3Y)h9-Ka!J@wyP&fHXbZ$pax`t<rI=eb)h7dTwq{-~E$ZagLRcld)u&m%N9m>L`g1jqXgxo=<wgc*vUVK12g#JKv(Ka*>QI43+ppZQxPWjcIl&!^DhqeO`+ctB`zf9>JpMNrZEBsu-md^_dmRJxogpU8NJEPe;ru^R4;QKRIW7ok>4RUn5MXLyD5%JJ!ejZQ`AliM?Fd$FA{66*cOv)9Ct$hny899rsE)<loL8%(>+OhHG6ITMuT$BY>pnJLhp;SENQ-bom2rHBTj9x@6-lyN!eI_KC<22lfduzWJ5Y}A67@j_BTG)uULlpylhtLX9=X2y<RC2p8a^nob8_#+tk7si*?lTvx5^hqI&w>s+6aw=&O`YR;yeKp!^zwo4bA(T{zJEc;vjLJWH?Lb2r$#y||8C}av+Rt4ycDX~PR>><*{zu~UA8DQQq$uDi<BGu;_k*oQelh2L><y^K#3zZJLw5dNHfO#*V+*WNykQsz4Jy@CN$OywO2RtOIa4OJ8%k{X7cK*}QYl2WUlMG%#4W4!e2&PR5KoOflzj&{){T6by)zQpb&7`#U1OBblxz4PxV_T&AUkaC;ggEeCmDbzjE>baG_1%R9*P<?rZ#8b{~~$UQIOghZ%Batj*5&A$b^RMbvA>1leRHkhK=W>mgqa~E9ow_+K3M=*C&bo6GRvtfkLFJZd`~(;h)h*NL{1PF0#Yp{4^w8Iua_OdU!jnU`=G47SEdB<O=plU1@?_49F0?JED~31OD0OPTNLcS#zJUT@8Zds@k;qUyD=mO+rrjJK7Qe6PQ&eJz~<N#IowC9jt>~fd~)iRwTuN1c|d99kjM`#~T_ldd}^d!R@!f*^?gOr0k1p5yGgux*$f&YRCr_s|Lbm1P1Z(Z@?_N=%w8aS|hjt`i*$1G%t4tBsc&UJZ)?MYXEBiL?x2b&oi5N@Ijn-9#a$=9%3~_BBI*~>DZKTG)r2`XagIj;vKB<943#C-WazcR1>svDrWpBb4*DUYr$15y^L(rsF^X!%1m&g7mmu4kmAD)L8{!bxi!NQ_Fnm**QwH%M)Aw!GGROkoe~}{<eE(M-(u=HkG6(9&Z;p*sDf%1i~f^YOU$E$lM;*m{dp$_EInLP)kdeX+Ck>DKRjh6w$tb!E=zQW%rrCcESor`Y}#wG^|75khbr=^@t>0tT}UD_&~PPVp7W6QVT$GL^G8)fL8Bk0N-D8hWMUylWicn(#0V+Xk&Q9!e|w>+Pg0QP&m9S=7ZExtFH=poXjrC25gE?j?Jlv`JjB^4EagY1L$9@TskD{}bHW&KzM81=;GxRGk~@}?ks5V1DrVG3JEGT|8nH>6sw-z@BcTYXNh&JqbYHkJ6G94AZbwZ^G3b!QEazVFVIS%>%|-4yS3WgPl+v-*2$`a&bqW@`875M<Y>VefBTV0<$W@!6*}Y2SjxdDEMGcwKE+$UNbVNaK`c<&x*0cH;$W+YI(Ns)yApwHasIn5fK9X|+f+$0zQi{@(1Ja;O%3_#7gct&qQDj6!0tqA#5lKNoL6Qz^_(rzIZq$_*FwS0rB#JZ;r-rBfwheFq#m3<CvT4Drb7Vm}^xGL{erMPr)UN<IsD@c90@Epwh?GpgE&dT&-RfH?9`^TGtufrGxj--a^P2zm^a&5!k1Y%KZwx5==a{PD$N<AwbFxkaX!*R+X@%StVhD+^k#|$8jcKA**Kf7Nh$wi<AR^Akl40O{CA*pH{bBFjsc$U+%D*#`Nm{5cdtYE6cC3JOMr3Vkp3c|ckRO<aRPBI#8H&v}awZ}za8gc#$eUGnBtA8r;2oP>waI>ye{O$a(G@ZA-tG1iw4&SGSivnoinnLFX}2#EFq)HYS`D`;jQQ!((MCJDnIDSZG`Ai4B0E)k3Go|umkr8-NVmbOXGtm3`CQu&0A<l}6Fn*u1ecWn)CUh5U=XIFXGe@7#ISXGUjtYptrim_l)o|!{(B%?A$&tXX&^dnqJlsWK$cEBXW9BFeu#m)YePCL*j4Y4>hUsA@Rw-A6(t!SE^VH?HcwW__+(!5b8*FEMmF%1#Ge{ar6?=#74}KS=f059NIG$l?J?1UK$tM>Xw!m)#diS)HH(>$8_P+OQR9C-EAocj90G_z^R>*dDQGUQUYS)H0)V?kjQOelQ(rm=Xn-ib<b1Vht5c;m8q!-@<+Hma$6yECdZgsC9Ka~?H{?H!zsWSGy_#0k6pP5)co-lckR{#gLV-@0<3;cF9)OvHU1nbJ^fjX*BXbwqFbi3R^WZMo1q7UFSeajZ#N|s9iQ1K5?=0R~jCzB8W-Xln&ndJ^_)`xh)AssD=6?$C!tTvwk$Ay}68Zx6<&?Pc2}I06`R9jo%eex8dJM{gl%a#jar`$CCKo7@0-3`ElyDzIb1BzPAqs}+E~b4SfGrfdYdIwQ@^X+n@SHu7-Jup@I9x0M74{AR;76zjR}L$ofRym_Dbieo%0>>GFifcdQuXxRed*R|{F%&yn4YoaDoL+8WcgZz9Fgf!lc{V*=c_Bz7YC6RZt*L|mB~sHFA_JPXUonZ#>t^@zGGqmc>OH6J6^0Jk-Ku3vd21(OI19x`!on1_|%Ve-OXQY;FsYGm>Th{R3KstS0;INQMtxwbt5pjL7X!EErzF3hmTYt8zJ0ABroFWinK)Kr)PpdOB-9(=9bwYQI(LOos1xW8kc*JKLR=j1|1%&nV4#jSEqiX1r5vna=9XN%8I(%czI=M9l>1f!glk6+FOW6luZ3*6wtzYuiHOn_<w9$yqCFfG_gRq?nb+YkaIwiEkE}kFU5l#3<%K=fRpeN-^a2}j2~pzH=PhxDd@8}!W~}uyU3wa6C>|QrqD<pcM`e0Kj~;zAR-(Df<R2B=i$-(fpNa8LAghCtlvD!#-}6JM-%{Lto^9BK;vNgu^@SO{27WpmI`5(wZfumsTr(v9@r158AL&;G*z1ZY{0&=*lTNDg1ESec4r*Hlb8bxht*@4649nEU593<tuDwgE7iZ6?ZD)KNe9-lEl<84#|;PhN6EI*?99wapIWuR7}||<vw*U&5?t+GaSR0=F5nowW-YKk`NLCZEFa$G<tXMOWsVJR%#*LQNd&M+kcQOBMsl-E1;bQ@Wb6)!2-UJakX#$l5wQ1N1)n(%a`Y!OEJznu4Qw?SQ0rz{+U9|qfcs8!;sKIU<=W%iJWTc1J|t7u6ZQfO7{|cIxA@%`ngGH1Jo3&q<Uj}9LjZPRUnJo2qywY>S~X&|2_7d9o`ZI0O`f0KWH<K>c60qOVTNTGF9b#aQUGQEj?15(xoSF{{Vx0eXRVyq4STsiw|^V)Q?HrV)Rk{-pYEe6NY|N}{nGZ(&?`lgyJPNG_ltIT_`Uj(dD*r9e7Q6I??3IiE<X%yVKtYT=t3U@jS)lv2H|rtxKOxQx{_+hg%7wUBodXP66e%w`wrDAZ<Bxf>v4Ol{i;8DZ&r%;%k*E}w^{YpxbHOcF4d%Mhlgz)1r7}hBeGc}O=M+!l>`;%2yh50T;0G#MMJ`oaAZg%CIkR1A(={qF}aS<PN>V;oJJPjyc?P&1l?tmk??zOqu-mgo#kNRlaRT5FdJXPkbzh}7tH2V;S}Bpx<mynkmHRo8ciM%3ME3JOdOU-fCfXEL@-d2ML{f1XJk=PSuA9$w6deJWJKEDf2U!ehf$Azz4=i+oj1GvGhTPLWoEN|&*koT+^x;b(K6Al<JmmL^TTdbyiS7Er~=gzN>WrPGzL-`gds_gBQXr5l+qp_a%enCQy{}ah!Kg1AtWLqfrtbm5+q5ILI>Fln(1rJw-y-KBpn#2wjXu4%Z?poc;t?!9@kV?Y6JCpF@0M94i!(G+1A3{1Nri=VFWmjGbo;;-%1(Aqo`hk2nLA11;LGo&zj=l8cj8mG=?N`?)8eE$e7vCJ(N#d!?iA*Y(-vDGXguAcU7onAX}N3uX4qAUhp2@z|J+{yBG;pFFaOIc@o{Q?XV|pb5BBTIc5onstHu&4oY_`lkD(-B<2T{DrJ-gw(D!(zo<yRV*fn`V)$3L%jp)aoY_icLTbTvy}K6fiBz=R3F1ZClQmaLMtC@jbezmsj3m?PAtZ37Vg`F+s_k#KcIST7elNJBXgd;2Z`yk0MmUl>-}sRFB8M~Dc$B@){!x*zkGn)mR%^Ih1b3ci??~VcAj`x=POxHax_x{6A``}nJ)@@g9iG^6#tH>xh#k5ZYKUAy&@!*p7D7q!)kOJ0QIuoZIUp({e8+}y@8(oRNd5+0pVH{bI<M&GK=X6vdOtS`sToe-g#Yo?PYp?w$7f&}&%HRK+S6RZ$I)oxY@jUTae;D+0D!DVY^zRa!pV@D#QYl6W>{3|=d#O+!vH+pCe2fIM&8C$_7hUDNflv+zQ0rc0P;D#2srE>NRxB2^Rh#C-o~xHszt^C)I_s8lj9o5^Qg%jQkr4?B{{lboE)>;wZYpt*;0nr6QWM66&W5mE~hBmV+xG<>hPPg8%Q|__|9ootm9Qd>iGci5k&QeL}EsX=|6Vk7(lt2%j13V?30cN&U7>P6{L#X9<*pNMDy^9b<?)YLzZ~cX2C=jy*Ln*W4?2N1U#5k_`t}wku*Av%7ha}FYQ{k>2Z>QDYR5vY_0-EqK2($(7{iGT|mZOhmAm#nm=*uvs|PCbp{2$!w3z=VBR|@A#JyJ73du1U742f0E?QFJ93CCYZwwIn25(3)VLkU3zXF_JJ><h1U9bjvIp280&GwHL$DzzJE##>x?n?k+Zvppq47`W^3*>EEX#>H7IRJ?M+>iWCUGj1|JD1OM0L*B>Rl<aS`g}IDZw4ITR}N`8PU!pE#M*LTE8LmT!00#iZT96?MF3)Q_1Webwqv*5*tCZHtE*mY51w0Jz_1Jr^>NOsi-TRw$l{WXIu(Cue$dIirZB;-U@u%f#|i;CKgPKBMW$s7S18egLJNP%W$;T)e&Uo>*iJSRg~{8EBpR;CMVPWdVqHj@5?Zw8wmJx%e-}Un+Q+h{`u2!od!LDYjDq6hzSP0NXp{StDP)n+D01opk`Vi!&-_*qa$9;y-F)iTFx^zoYQAC0fvNXO8pOr$?iRFp>-H69sA!2r{{W{fuRQlQf~*kNMv?mh{HSq=O3~1R<R7?u!IZmqrRxB;Cu;3T!Py4CZav(fV4S1(sE8@4o>{oPGb}I<4Oj8h-Am^xJ(-tvz6Q|HN*j_Cun8h_P50%17FCL?d5HpctlqOB85@+2<0OI&4_O~Elk$)H}H)Von)`|0t7gYBPVBqqR;6DKHW5LylaYgrWah5?r$9q_#quG%8tnoDlL<Hi;J7!z~S~sKd;|s9?=+C_PGngblVn0CnTt;oeGSrFvyLfg6fBWzK3Ikr)WQ}+DS<rL_Hx8sZQLoAYTwaA!SYGNVfNM0xOgCI0Ysd4ezGhU$h@pgDT4S&CsTb_)iS--z95E;74>NHxwVUwT8;|ajWYcaKu?{i{Hx?g)D<v@)z$-Ma`ER(AiW|%n7>ok--u@jWxg90tf|eJDtG)*+fm#u*U#G0zItoSP{i|^jS_xIZQbd;{7vo4uWD3VG4><x9bRU^7Ra-Pd!8Y)Q^e8rKGOvL4h4ZXJOwX%VEqM+Odu&KQ{@!6*(*27Kff}fsvns&Du5^Z<xUjWo~QV=kRn-a)uA82_8>C92Pf!oJ6nwm?3(ps~23EgV3KyV+by%P}D*uDvtgM{lMbrEr!{Y>fJTGr2<LWj}WIIlp=iRWvVOVRgT^@R>ZDnLd5UsfT#JRLF>S(3oF_G96Nge2Z;0K0~i7VHZhd$jZ)HD?KjIMGhz$g#zT{T|GH-`g7z+m(bw8tA#asREkUY4*o9utP5bMTU5+<gb~X1}d$>=HmFl!OR5CSj1d|M1K=s7BNa(LM^YjA>mV-8{lUuwy{)=(%nz5g6u|&v|!k>5DzsIEuVN=z412x<lNP~NyUtyieb6{dTW>!AeF;kh&s))8^9gJp2^klOmiO^)<xtjBXEf4kGd|B<}xv(D52X6@62LYPOk6WIJ3#5Sn#_ES4z?^NM*v_ssF=PDKSLuhKyTP-+d+A7}(&V~|LUk2@fB=F3djML{s;nwgKlg50HEr2X+m>ZzD#u+Y+MXx-m%G|`vG0<pf%L{eUnc`qnTOW4AMbk9@4WY}(Rqua=gAA8uXSJav<K>ayKnku-}89_xBD(2bU}y$2=muHTY=)}c;$5Z(a0>xk$*xwO;oys3W}SeLbB&^8*bC#q#Vw<HT_+P#Q*&BRj-Z9dWSldc#@8z=*LfvhAT1DpVP@VnRMPnGRc2ilH}_=uw`{2z~*+7l2ip>L9y5e2J>{?pyLh5Go_o4S4uY?#RmF#+VxE*8~YN6eV@NnLCvw%E1u)Ub1B%(4A!3MGTXYYE6?yJtb@D1Q0`W|wk-an3WenZ-lzrd;w)D0Sk<pRnOK5hNRoKnBp7N_kK5d2m@^>fQ4B}3B(s>!2;=Y+#|3vjh+6A1gJQ<q7t7prls$%Jh)d0ZT>su={_#c4aT}9cj~Q%~I^&ZFvL3J;$uj&Ma#w5px!Vv60|mbxFAf0wuh7-y{EMEdsQUsW2|ngM#LbNVAJuEvwC#+xRNbf<Gr77ollj{Wy_|m>e2!52xU~gRj+-V94gQYhpXA0~xUpDXP$b36+9PNhIz#7Pi+2yq+~zer>euTv>hN>Vy>|}0yL=t?t#|zaESreQ7tIXi8Ta6k8%nWI`&hUNwca@-*>Z)ds8bt1o1{>qF(WY$93T`2gd%Y$7({Sv?g2wlB8q4f4}&@mML0(kab#qKL_|asBuSFt<5n>;PZ~pQ=f0D?GDQspG-@mEVJv*`H;Le5WrA*p>9EzCk>Ne_Qcq(PEPxJ(;xKACD13D0EH;kLVro#b3%ij}#%QjTdNR=UN%CRYB>VHXd^)DVqEI})IC@G%MMMXqwo?@j$gW_TTgUcuG1!zeB33I?cD~@oRQ4G2Y$??mcTP%@ebj#4Q8+n2EF%bo&A(VY0lUNQ2N$7{B66VMIN{hOwIM@b)f9&SQAQ<lv#vHOkZ$?o(~5%LE&B~rxXIXCBYn+dqwx|D8R0bHGp+wcKxi?ZCb}{}Evh)YfRhb^V`B!VMC;IK^nO$d1b=`+2u@!>*M$A42-EgNgA;BD*IEm8+MriUa9v40jbv$E_LpadF1jEM+!S|{ypGE}M>ZrnZqlye6{DbZ%tM<{N#C8YJTF#ZB+a|1NO?t=`;uf6)qt98!9keaXzej#3Z4aOC%q-rlxFY&WN#<;F$g9O2!bBe+yAo`92c={kX~_15{eLS;Vv3Q1=S)aIGK{VQp+NE_0)}1)(C(g@`G{?gP=`Yz`$<vdN|qh0s<vWl3#wc9JA<<h<#{}x)J$-bCm5R@e2e)Q9q?ge0H-}+kinH$=PSSfse<MRxcC&Htbj<ZG*CX_><cQ05}0)$Db?l-sBd)JN$O?*Wywl*za>Js1@1D-O@6n?ac+)GbIR{PIlnzRhPr`FieGO8Z^X)olE@<Af97j7UecQL)7xS{H7(?*;Q2dd&GTS@a{#d9ry^J?r;;lJ|JCjmExWxao^392!r1rK}r~FR#L`+YQ0#Gm<pERaS;oXp=2l)WN2RkhmIL+(q}Pom7t^<u{G;uxUx$t*XqMN`YcfyT2IWLdKZaOaNS<{3J}?s-CJl^b!{E{3d5dok~|C!rAYc&(1{TudleIa{z_BR>&ayURy_|a9^j<{+KBu%M&z?@c!0`gxF>fUmBj7~ti!jRJ(Cm^?SaRST*m)M=fw*{6CP2P(vfd(P)i5CIx$3sHjInF-Xjl;=(4wyf;-5fpkZYvgQqUsq<ChbTQ~UaD5RGI^Gu@Kl<|j_rFMdds1@ScFjM3v*T(A~BCr_AlHj-tQR*f*UkwV*idb+U^D2ZR{IhaxY8r6Fmtz4(LL<}~z)+x_$98)Ph!7+NEdori#bNe@Qu9nOReRK>-;CYI$`Srjd+e587Kz~dfR@V?hmjL?7tzSoc0pgdD3<$OW-01$lml1vIBD*5Z7{beLtG5Ev)MGY{Q-&>ij+JXf3(aA|5g5J)!yBXy0h-2ksM%lTVY0wZlfsdPmkaSy$}N3iUV54qfNT48*@IM9fa7SzNhZ47Vd*hrjVM>GkZjZ+l>Ubz-+)`M3sIB76NGHWNB(ntj>LjuL19gY4A~BPZ>~y>Omljz!=&wx14H0N4z5y9@WwvYk3hWb4x8DaVA?1e>Pcw@{ktY`~F&Naf-WuT=$|~6mGfvcJSwNZoQaM2r6t>tf_fR{t+7nQG|-iP=Sx(7!mjS0e2NY|C6AX7u>=mMu`6AE6@M(y7Z&1@T7HTlqw!CvK-?iHl2x%GJ{R(%`}2hMa)^0IK6W?8fW_C@pMLQU~gIzU5GKUD7ey$SB9KL85`Q4^>(7oD4;x?6j_|W?HViNnOqZXj&iy}&H+7;>MM<fLaNuj_?-C!o)zO0P@*xeNToZqOnWPi_05|qBJZ0|xMp;hr2pe7L;x5Ov6DiZ)kQ?Ubtb@FOhjLt9nq}TSU`pdo!O^9BXl)dLw~l<@h*^PxzB+D9nVK}Ip#(Nqz}(2J$oXf7lcFglEmF5vpSb#I}v1gcLFSQ)w!_yOQee>k%F2~ncFEE4JDxXk8ULjC<kzn9614Nt1hBw7#w1#fM}W+5y?S~DQnY_GtV>es2Q*6#wVth1+5yJMq5XUTd$E#!b^*r@w!q76`dP(wqjyC<$7Ntnir7?@CK_6RQ|9s_ZpY}cht6ye~Q`olPIy`mxTEJcEQ(@n-=OHE*=%odLRynDM~1@yxQ-g$N-ZKH`UdWk%eL9V0N*vA2+8B^7)y}>9oHg4B_U}AC_j(H*Ah6b5m6IAdKslV-WV-|1Ls^xX{Zc3=p+(Vn&B^TKs$HgBuZJaDP88O7AOUW<vW=RnZ&1@(I>KT{GPWc9+5HVE(^wkJf%Skq?rinGS~#YR65b|GD`P3L1PH-&d4g6~ry%;H45kDo^PkK-x1%H}SuxGu(k?OZidf!iG<Yn&Bf}OnEFI>!ft)+xy8e?;HyrT5U~AY<y@C2X*%ZgE<;=?&D+6le$>p@@H}N)`+4ck#E{qPR0b=gaZ2~%*K?OxpxD9CPIOjs`vx~+N~*xS!=2^|5!@%G0xr7L?%woThRVXN1zNb6x$V*#Bv(9XaFSxCQE=S2t}=A=V<<qfa-=vVXW&bi$zp*(~#PAe@e>N^#&1H5ul_8^=lSx*q1AFG1hACEk=%9Xzo+yvq)}(O7T}g*!W-spo`EM5a94-Z?7za*LVImbG^{TN5b&n)W5c=!Q!61`+MmuIk$#n>pb=13P=+dF$d;~1-hc(f$<46D9@lwYI}1du!=yVieFDA5EFE#F(?GmD&7#+E=&lmzsm&HAfz6H8wiKdTIrx`Gm0qivcP*&Bu@-Al}2dKkw@g#J}4tYes_^RfRBy;ui{~mpbOyj9IEiURkGHh4d0P^D;{jnOtPiT%2o@ArZA)}A5&1mY62EdC3u|y|Hc4$2`P$$+mYMFiu+&5(>+5Oy~lk0CXK&Ujh)GFnI%kH?^#q7jsR;TgS<9KFmh8twmM#aE|hD)nu?l-+7sh<25BD@adaJPK?F&Tio!uD0m@Rgz@g3j$$8S^{8F+p!VBD<yeGu#;;+F3AtJWx-iFF1kg315@N#x*&uaxy0iN9*aeA4T{_L{yvgRvz{&?U(?<h>?Bk{7A#EXM=NzKcR43es7(TJRU=Ng^g7zjvFKn}Mb`qixWFlV3j$C>lwkHtzzH#^79YrT^w7kY(TtR1*Qe)Hm0BJCKq-?y#miT1!q)1E=8V*=Y~(<=Y|A$33d@D5w=GLKrw(D`|9Wxz#gZGywnTHXhmd(GTi$w*3ojaBOS@!E1IydBOp2j|g*m-6{dEvs<ND26W|C8)QR6MDcIi-&}=&m;N@<!;o%r<quw;wUeB51Sw0%U$|j0(hdDJsmK$R^i2--{vr~1A;i=-$Zk&N0oHZ_{{2_HSY!JHesvqB!v02;0bl~H}}$2c4c(w4T19QEVb!n%ia!>U2;<c5(w3w8@6Em>z*ThNknQ-n12}_tZsZ(qM5WYIa@Y%8PIL}@fP4%gxfCfFncpAQsRMV=RxVm(=U+qXX*B_-H{()OX}(;#p$8q{h3#3RR%{AP12Qb=I?|So6gP_V7*W{7kN9-_E+AA($>gKxYa|qJ8HN1Dg-ZtqM7uFAZTr@j#RfL1O)Rq(xn`Z-#9DriRYOfGNYoWFW(M6f(Q2J%;7bae<AsuZ8AOyI^;0(rVit4-Zuu%Vhrb|oVbYo7IqUqDerV%h{0<P8@_|&-73*gI3_6rgzGDIysmr_XK>=9q|Rrr4Rk+{9Y^EmY{9~Rov4u_`vPIdPa2BYeZj9@K>Wj||Iq>#A11<T<r*A4(40sCp}VL#l6({|Q5oDEX29h7C<#@P9Q>bp1q+^Oeu6`gr385&r_$5~|5zEfsUtl7na8_P$ei~JiQKbD!-rjtVn3#sIy4<}DZh6!r@FlFPlEpYM~Jdl5hFx!s9_&!b}G6NSi)kE!XJjF*%X+jN#9tG+*s(iuwMO_@w(Fa(Pd`4bX2QVtq)sGwAj0&bPV~FE)eFT8zu!mLXp~D1;9%R5bk|LqcRp9GFK>-b|e;u?b3P&z&56QKV!bHogoJ_QV_7(StxB1J3@`&b}WpX%NrBB^~J(F7>)@UNb1b>T~iUuYywNsq-&BAALCOiN({1s-Mv3pUIHvW_sMS+kh}%SMXjd8`VXx>m=9}ScX2%VmwKcWQSrij@3N+=s&~~@5>)wuod6Xz0fH=3Gpi2x1UF0=OSGllAj`2%L9+#A7g*+VZQ9_ch827bx<X4f2wTT-i&~2p2g)``nkU=@o{wVzP=DrsSZ}Ye1$gj33-12{vpvVU+jSkafALJ)i9t~17QJ%u$&Ov3A`pZHh*(xS@jMOTY8Xa)2G_E(z72n2A~TwEEWOpJRRS+MK@yHe)oyrZR!5ZXN1(~wkIjLLhJTUk_IN<r4YiGeE<2Df=9tZ`wMGrJ>YN<pa`c6*LZ|1jYX<kCnUC%88uE-Za`#42Soq_R$L{+QL&I{@aGYAld&>GhMZV~%b`EE7U$jN7j#`RH94}GV!}`;8MDmIN46APei=69$qE1m>d*%yX7b@r)nyz|XCx4eaJ&h3EV9-aB^x>46l-voc{~Dw2;e2h!n)KCNP5B~GQ!{4lYboWY>k{A!AA7nw8m*j|$}J2KYtDgZ>2H2_%O^`cOYgk^mOwB@w*Q;fi1kO`W|yCc!LC4`w4iST2l!&u_L{!eow4Zz3oWUoX8^OIChI1aD=FKp%)2*d)ERS9)u;&xl-dPjKn@P`ZD>+(8pII|Z08~+y!`>{$kZV((1?!O0~qj-JBdgd>VXgQ2tFs`45S)pr)&oBU&>6%%t%v9-8|%)MXqLmshKJ?0_*|m0V-tij=cADOpwEYlnQcmvUFhl&Ng;gw4s)1nyQ3VeYaP4t}EGfYC149s8n_Q%$GO!omx;i_iyVXYHN`&JnRF5!#1#f1A~Ib-gUc{&A}a*0|rA|*oZXut<0x_M8&GByp`Fdv-|aj{^oCV5FB&*`gX3agSvl*fUQlNOAOkoy4kc)nm3mFnVQNmT@x}DDQ+&F<(2iyJYG))5DyR8x#`?JJM3;NL^{p~<|rJT3l2(@QUIAOc+8gSTq)^J8d$sAf`D*55Dg9Fzy%OK7{%~C6Xlr8y>Nq}&KzIKri7$U=ku|Ubaadyc$h(+-r_z89U6bcD>Y;Ss>%c+g2iJ1geDrikOmVCB$kU^>58o?FgzC%g?daE_;{eY&WczNHdWxTiyHy6R75IbDed$1@GDhOpC|Ek?ep^1$t``IOKIBm5-3PK55m|e*o6R9he&{wde-tK5D|GIB9X`oSx^x&G?~Y2S{EoYneYK41HDIqfC;HcZ^8&@ureSvL63xcEo8>aK#WB3;DLs8p)p-N)IbJo!h0wZilvi;nj)6QdL$nT9|tNBDFzI%7Q6^dz@kE;ct`|jV7B`xk`WwX?2$l*>@CCuPE=F`0|iVlg%b$^4Ix?RF<^Ts$%2{sv$8sltXC@NCQNvh*FY%=%}7KvkcbfZrMe^yQLAyXSX~j(2TmS^eCBjD-S29qL{ec;mOKg(mxu+t3zei6?U!2SHW_}h&WL#zifhI!*S2K3TB>hb)3z>%7Z8awnMmXd7f1h$NJvFnE@sP=cO&;zGyf}-%gfWr>{T{7IX6)`K&;w@S6!S-cS(+60NJ))mwLK{O3ik6yWF_3xs7he>UcBNvE<g+IQ7EFyjxM5uKSjZ>2h;!t90)3y}9i6>zvJXwb?e-yWS?(>Q+8$I(M7aAh_8--?>}OO>JMzb$NCtD&_+_#&l&aT+>FB{Zgk@CzDzEPRYyOu}9q(LyzJiL=kC#q08NJ)yRYs7$}ONdQ?gq5dQ0@6eixYwRY}yyKQ)2SW975IeTAOx3+c1t4+1U&t2=5`_}B-eg52c%&eQGdSBOgpM&Q1LApDA+sa+opRa8n-8t<U6%1fZ0U0m1&DXy2RqeO`$L1JA_Bh4kw05LUm(qsI^t&5VR{z!#P>rpNws6_6Y-^kB{tF*^B7|902Z8fZkb#ZpznA151Vb@DFsS_IG?^XSW|iMI*+tyZ!46JF1u*zn?s(nT(eE~uE;DQ^ePSEsrqRJ<%S%}w<7jkvt?o-!%~zY6UxJjny0xtlnWS-c(6P2~iIi&#GgB4s%KlZIOIlUm)&xBx9}h<m0t5*k3_%A!@I9rVLNd@o5VQ_dyb#R10}A69uJ??*7ZXNAwcN>p6e(_Itm9SKonk?fgdavkspx{FGM<$IWn2=_U=VpQP#aB=1fhw=F|Xz;OG%+Ji$%?-NGB+2Z6RK@NC^YLC`>+&0~8dQl*vJHK*R~SR_z2~U~n|3Yb&p^_L@8-3`x59coPlu@W6<4a9ms_>?I+1AbARdN}_OgqFw_SWo5@J@v<p3TQ!;5bgkc*#LTUC>bH0F-~GkR%bcz1bH4jKe)RXXoa(Etw6&pg>r$gzhG;l<>)7JOU|5S~y3MsAH4~!Sef#X)^}Qy{-FErkT05&cm)V-B+kV}~-mk6At(`ZwGBq6pc~q^}!5K1t>u0W*-~U~;H(m2(`ntdQ-Be@xDuYd%I=95#F>_C~o(q#xK2E+bD2>}^J3H6rAir~RHqyQ8eb?F>n7L!7$*q~HX5W(8ZT{WbXg3$Ko9b>|N)*ZUidK5+y46}^21!k7z7-e@GAgR8KXh|u?Q}c0@v`m4Hf`0z-p2Ve=G-kywxr4hWuh8Yzj14~@7=v_^Bt>W-d1<_+-}EmTmQOs?sQe%Mzk&SvoXc(*g2gWe^b@fRz>!uDOntA1Ol?n{qELvJ5$!=ri~XakhILAUZ$Cx3yqD8>e*g%@l&AP>VtG`xo2A`0ET-YmkH)U&oXtEWr7!qkw{NX5aixuvY>QYN1{{bp<>3EXIcagCQ3ChS?AP1Q%+be9t3DI<#b7#wqP&wrIEYUm>W-;if#n5ppr&8#G$cZl{S$tPAo1eaVFesN*Oz9ef4f~+T29T8*!N3nnc{ugrlOuk?-1O7LdwGJp|Q68mN0Sfp9<=6_uu;X#X%7Xi=KT983;GP=W}h0zC<p=|aMYtTtC9##Y(ouZSNcvghI=X*9h_N0KDA$qq&5NzMb#Gm$vRI4h*WVzEHV{;TEEUER4}u{GD&{rSTpl2MNCd^NVV8F}e0RlM{yx3l9xrO*K(X1!q(!DE0{;5;IDU^u{rxI7?3GIl!Fi>sfR8)i{ac-RO|P>({WL4g1imz$~wV@hg*mxvL15lzQ}Tugf5a(NtV?za=7K$%Gfq142w<>VpSa=l-Y07%T58cD5@<eBRtj&G(j01UuJ0Z<%Cv1UUW$qBeJSl@#jDi{)wf&}z7c0sCWno`BeIFRw4k<435L1KYKg8~dVlZTKAUd@ZOD%L_MbMXzAO;IJ%#mX~HO40<KN+pAw?UgRMQfazWCU#GFzpHmWNh3jxYcxuAQ)r$^Esf?$Nqr}9D?x&MXhdB~a7r}O7lBOmA+HM1?NOv{bil|&cz@61J&#;g2tm-~TpS!dQ0?DVB&p~jD8iVC6h;y+wWz66VV?=q1d^tSD#ijy7|Bx@35b&SNFIboNskI7mZhi^wu<7L06OD902~|=P9zd}M5M?;(|n}jijs;=gv2l{mdKD0at0b=5FjuB1cQM9AOIqi%9SxzfJ(}W&oVdu)qPv{UIp_cpAu^kAwQ7`Z&W!*SCti@9cPnRTS|(QP;o#iCI8)m6)4IuoW%nH##+ND@9*EmntpmjQ9XsnkAOk)q=T^_%#q5v0wSt*&Zhv*dO?>WCV>hN@|_oJ-`HpaU9TW0AG>oP{R}LaU?XK8LKyK*x?6^^=xju3>bw5pZY9k|R@F%sC_J)bzzENQ*H;bJNM2V2-u;(sEi|G@4rbA3TCSGSe{s8o=Kv+#>L-a8bQj#G-_tG}g^THdd4P?%Yd`Ao>}=<<F%6W(8omQ8{2wwc;iz8~MFzd~4Ze>C>00hd15(u(Xgi##s9Nf+7Esgwg;lp;XN_g>9mgmODG`q49;2kkN^Yv&g!49^iYTgg$glNq617-JZ7oUR#{iPUG0!Bd*)DdIM5efD9zpGjGr_JWRgVjRRi`k_ifg<^GB?@iF@Z!aAdaLPxY|_pO!-5MpYb`9oFL!k^5>3tSul$%9tY}3lNJUNrwQXJxK<ja_?gwxCID%pqj1QH9F)c^n>9d=Rgn1OctBK4s1Ps}z9_7ffo*X&qj#5TVl~Dn8IQK`v2KegRZE<d2r!dj3#!djX6P#yIqjqpGqIA2vWgkZT&5I{-I=>|UUq2YBc=r8ObPm|f_nGj$n|9YFKn|!gZuD#$$6%NuG!ybj2@<@k?e)2I!o9b42*2vy4t|Ysd#b@ooBHl1@Xul$-_PAG_0^Z^c|8y0TYCv(djv0OrModF?fN^f?^jRkgcEN)i@wClSPh|#8Ah&b!>nTqHtkRdZ%$KB4VGVb~IkYTG2-7D7Ba;^9*pfsbOhGn70Zo$aiVO6P&|SAOHo10u$T#kd9ZZbO?@mT)!XRh{BN+3@r*J0Z31oXp9HJ^*9ODNfyfK^RPn&_Ew7O)UBiV(nt*7{h@MpsezGVhE;JyA!}^1;q8V<7>bI=VTg7%WRxFks6%+_39KulnK0Coq;!6VOKArxCMUh0oWU+R76vF;n5x_HqIz4NvNLY*gn9P>LkAXQE+&?06-?r!w2>dHp0#lhP&<b(k)Dt;Q_hXq1LB-cbCrueEJ?XLLL=f9@nDkuj6Gb)1F``DhLFdv^2<WTCk*SoYR0F(!dU7)6>DB>AMMDps?W@T0+Kulk2oQD1WP13ynFP=t1_(bda~sed=j8QXh&q?vGVa)jKbpca5951v!q=)MPY}zdTCN6!_wOhLUC1Z;(u&G#P_rp1KxX!lT=ak;Y!0;;o9=z*}+<f!#7YE{L87LrZ}BLw>r)JssY7vsTr$I2y$ttnOvdk93J;AywY~4)_j}0x|QmG)<A*Gn{#?G%MB=`@<o--b-{ubazCN%M<;Y^_QDC}ntY3u^Q%lFDq}tgiS~plFiBOAo-2>gyksL_&zD~73jFn2k1PV~G~k5|tU*cYxPE}meNYH&uy>rTrFbto&R4AFVww~|=Qr%igU}$l>PD*TBlY9hmHpi)vbJVoF-+7)iRPOHj%bL~YPj4SQNTra*?LC2DsVV(rCW~)-fwp-5kd-rys2XwYZegnsuxfh!HOY{i(AztO}^}jdY`OZWB6rKt8U+K9;mqw{NvO#ufKYf%h#q>!Fh#k=_2cvyS%Q&0R16sO6k^46RaH6=4;PBCxh)iXUV1nO|dyvCTXM+QC3V;5N5=_+!qx5VfmducOc6g$Uz$|m;=Z})Q<^SV2z%dr5NYSZ$IKncQ7sj`CeFzi@cSc%nhAumTzpA4}6~RGwN9TbcVD1KS;l)8FaM3#6}rxhz^s3s%-<W)6(XAmwY6K9M};3=J8XC3!OLZDR<U=8bMSU#cvBeL#n<tm&4ouJs8_x0VJ6uRaN8*?gNu^MU2JYVGj%XC9EC(%`R3+?2T*np1L%x;d(jUoy{RJVora$I{ja0rs0-1Oc>!+!d*2tKdEHS3o2dptyByCSA3KB`m4p$%7zKxczW`Qu3V0P^3jIj7id{z=rJC7|E>?neH)L>M<A$DqE)@@R^a^q5XKs4gB6L6wJX){rqQ%l9W+7^ZHrykR>KEvKDN@p%mkVR`Hv`3HvmecF*XD4O<m}%ME=DDh3^bN;v^$p<^op#>-Dz~R1b>E?ek{;7g!FYK+zqD<UHaHG6$((p*a@_pmh!^m;0cX0yp5HY%%G1e6srhryI0Fa7p;s6|BPwVT}ecRUw=VzCIO#tUd&(qeE?V4!B8L-`ZDat>DrKqw9xyMDN-<go>mw^>Fa6OlU-bs!nytw6+ei%)$4CgB26U5S<KKN1p-whB|KwY2BhOx~Xzr1)$57rc~$?)OI%F*^m16TJ5lGQOQ70Jef|in-q72;Rwe^nAc0VD6rU<{S%VPLUoDl*f3f=N*JRpn3GA*fZ`pM%D&SKf{J8WTTotK^3X)C&MKE@@Rp>@D0J0h2q0|MaHDJnv<0!CEVML8ke*h|K`K#hEevY?Q0s3H0BYEL_~39!0@#dH$c2I{i-5FS`}-gPcYMi%-8NOVNS0xSlrKx3p`z}r{lBUBMHF%+mwgLRM)D<HL=?(uflKZzt=A`-ldVh}`J3@+$H}7kUiA)UK~Yx$T6vU+Jo1=qi?hV)ykOI70E<REO4qs^Zlo(;+Tgn80K)EGyy;&E@{b59tVM0Ltlb<Zi>ze!2a#MEVwaDhMcf=5D4sbD+nx!q_{0A&BF~Q^^ww}(aH*fuD43MFU2=u@%0)c}9OP<VEr1rNECAh_PI=xa*3Jvf@;*6@vGT0^{y-EC1sH9|2lg*Ha7TOJMD+L#=GN)4Aw9Q<k`<^^w~Z!Y#|q6d_nY)i!UZ*mO%Jq#7;eW{SAjJZr-B>FQA~|s66E=D```HiBHW_#&1n6zG@%5`L8#U$D;rY=D+^GfhtF2)2zdAsfuUb7<r)*St7+J5!VzSku>Bt7wQb`aCq;|HxS-I9Q&zHQ+$mPw;^R08Cru1G7u28~Fi6j5n6XycD4^KG$SI{Nw0G!Naw`V-N{PX8@TTu#{(WrIZTOUOkh}I{FW4x;gMU+~!KLAhhF6EGQM*Rnz~ERHqNnB$q%v6U`A&Pf0ilB)$P`$dq`n`+X5hP}BLV%}ptq)5cA6xSloVN8?tf-=P1ch6WLr%)oKCw8ndczwWO)Q;mMnm?DKhR>M_u0Eg_exw5kMdWRujewRD5R|AWM7euEUVrHC?Oq5GcDIew3>~Kr!p{F*A0)KP0WwJ0?9K1uKYKx?<?Di3(-zDr+*bRadZ4EsHRj`<3F~2ih$9K`2O8%Mp%)`Y?oxlM@F-kI9F8TbZ#gEhbiWi0+O#hN50HtN=s(c8q=LF+lgkW&b0E)(ECdh#J7t(kyzT9v<8b6Z;#OnhNKlfs9PB^c-;AOaL2BZH7!DeHKC<d7{(ivpQIJd_6e3irUpFPx*?`4vvVyie!iA@m?#;YcnnN5_L!YY3YhWRQPs5;~=hAGM=u7RmyTpXuS3z;Gw-pl}p{OB_Zdx3hgbtkD<5=d5fsNPRS+uKRoAGDdw`KM^ly&#}(!+b|0y`i=o0Z!_o&WpudK*Y1?001zMxqt=unrB0kMGlOv=O3`rd}qFbQpf~G8XY6euts@orFRyEDM;W2B}#ydWN78n_23+XX_iV{LujZV*O9>QyAW7z%STBX23!OXZl6Bmm3FjBrps$?OO%i~IkH+%$yW$5m95p<*TV`=0FT6rJ?b%ByEbvUBnJ3*-qJ*?m3xSjv1XLlZ_RJx5X$Lq4`P!+=L+jDtTqMb;T&Rw;M$O%D|Ui_ro0%8hjWKC-c8-zqaUJMwqbT3}e<GWw2@>Ov(xU~4g8Z&4htg<_A9IT*M2rbX138aD$8;{xBpMNxXf-JHmf#amQ?FeytrA%s>qUu#uKOjwmrlcu7fGDQo0h%qzD$<k*-EvDv-k?YkC9}Q6ft1}(IxM#X0&fi;SYi**P-z3s{u8Al8&U~1=y8D@))7Pny^QckxM}!iPtRo9Bb^OQB}8+7h~@!+W6SsJo9*Z?DXtcqL0A6th~h_N&|HW#7ehz+cjgBFMK>u^2GLgbN_<>-wE;kDbO3KJ>$ax9)L8q>p|qP8IIA7z`l;DDC-yq=J(-BWkjev(!WfPbS!B86$YSt=y6Gm54!cy{OLz1b`w~L?5VRXkAP&1ni$J?|mrJ`G(QvTa!T~nP=znYCC)nKfww_}ND22E*nwW6|xS?@(ba<AVo+y1A(1nxjLNpOZpjMy`MO4arVC;<Gh}afj5m}%ealA?k7v&@doKT|i_X0@xbP&Mn$3;;=#j`{tq%j=RwFv_(b>7m<thPq7QFzNdGWTSOpV!bQyb1u_<B78kGiYW!AP?tkI(hpCynKst>D9p((L5E6_D$P1Fv>bT={rbejltw=JuJ%tqorl$*G%nk6B+dl5K5qG$v3EzJ{Y9pJt)xzA*o0IPoj#oeo=nIv3GWs085K#sjq!s5b$?3?4*Y$k+33H^(T13!e=}~DsQz%gz0sCApZ$k6QzRsOqwrh+kB<t;X#Eg3*vwb5<DoR98X@HWHk6y)XbwJ!4%%SzH{qF!KgijBCCLlG<9}Go+)Uk@W@u)^T5hlEq4AsDlRiGmI`3@uFGpQ#-CbaDnu4*8Xx3&iSz@PAQsGIj@J033un_DGV)WufFAXnOq1#fZ)2qpYz#OQ7Usaf4c{^RA%Ude9iVhFC>MJhXAUHaerZWWhNVm`peAsdf~w%YNk-VFTm}nS`>mNDMNi3HTopSo&K;2A>^S)j0yizeua_VF<H{o3P1LDiRd%B#1sm{Vg^W?z-Uc7Y9xMX^Q_63KT-)O&rU7<?T55{u9{OS`#%i9dW<Wd9Ec9bH{=k9OWaJldy`ACSa`csN=FC7Kehu%1p{Y~`23umVU(Jeg1q4a4<Bz6Mt$q!k*i!AWs*9FV#Ja440oSN(osyAZv87t2TC!9iS4gwLNUzxnO^-%yvex-iiWdADnbPJpjR?OzjXnd<7*^2Ga1B)LX5FM!1`lTM11pF{mx&HFt$ScCQrI;uYpIi=8IbG;b0`dn4jba8lj}oq*hmfGKf!aQIeqSvb|zXOKL?>OG|hR;P`V_Juo&P2!={4QPwSCU3|-!1*j~3;7#|1rW4Tm25GTuF&<XW#%{F5H5kR<kR8J--dJj~aSn{;Z1AySoP|I7C)*t$v%bgBBS!MZ-EBM%-L?B%X?-^K`t=AbrP)$IH#rS4a4gc{nu02@|w)oF!5<q<INy!t3C+rLanAa-@3!3iR3c+;!jQ~?-YHffG%w@Uq=Qp%tADtQmU^%<WE04h;M`yXJ?h@=oGSeX0%i7`PURlXQ%e-LZ`g2pLTb^x$W;y`tFb*+xhU|#LahJ4^vKOW~FPH`Z#c*2vdBnqJATD4$Gr7eV{uhNTS(B+APxmj6Z@Es^hQD8c<+5wt5I@#Ah_WNdX4%N&KwASb6t0BU+eZlfkq9<Wj&_yUCWjMn<9oYoQ@EJ5#gM^-_d6Cwt-CBO%PU`Ht$)JzCq7ry<e*0h3BJvs24c}ex$v3f!8WJq@44>?GaEfC9NbxI6gwM}iaDn$NF`b_WJWAIX&B#H`R08n2eK`&ksK6ZywAqGW%NB`%Sbi0B~HLK#*>c^OZ}Do5xBhU3HOcYeUVh;<?5n4Xa@~}Gw*J#+_BUd!i2^xPiiDFe*F|R;wTZS(epoDJGKcCz_b;u7=3yj_GT|6mcPR3y_OH$yQ$Lw=jve!S{;M~%4KA+8T`aEDmJkEXkxKp1#7tV11Fm%0;VYoY_E6VdCKRf1^CfW+VcVWOz`N3R%I52KnnSdyuz4M<8_()9TVIh4Ovu0d1qgd2mEOt0vYcYbxDK!>tqV;I-sl3EMn&}*(#<&peTUi(V8j<kx-QXbI3#p1GP&$tp2fxuz=7F^3N2J|N9c!$x1=jQ~i*X^81*ZWyrh$hmi;m&Cgw@oA)dYC)S*-GqEY7M0sM#hLz2Tc^XP3wcD&&tKfEQyPBshL2=NYYu=H$FS)Uoh5n?nh$b5$OE^#L+Eo8*u5hj%Q_b;HfR(5-QCB7B9}va#$*(m{^%d-#q^~-usJQz#Q_ojHLYHzpEvMb)2(10sd{uQ~8$E8R-YE<l*YEC;2u*>DYpb*bo;TkZnN3LIm(+f!exI)PSd~E;t)d|e-tjfqTCuK(&FoJ}o)m8|165%d=001I{@5)jJ6ZNpRbb6NFpjz=G}+ax@UD86XY-w_d1g!tRBTXxroV%iyPg#VwtbQHKQBEM$=fSTPtLcy>i%IgpNb<W?qs&;<EZcfj4K4M0ycVBv9Gg+=bvc*Zk=(O(ebb|UFjTGB9Ho{SQnBbS3i_w7w(Jg0%aAB+$-oH-@)!M_VdF&mGxdSLL*lYY=23s?DJ8iq+|0MY^4@3UOG;|7|?3zOcOd{nc37a{g!Cdv*!^l6_?*LwvV4ORPUE6$jw^)>P^pH(|rK-u>l}j0x0zS(vI0Pq_^MLUO259PRp<#-$oQ+L=~3h@1^brH~T>KsfNu)N{U8@Vn1X*A7t^>7Y$Mi9A#Nl6$qRplP%1p3U<Ibp8gYT-(jNVo~mDo&u<<QCLg<Lj6R+ivT!;u+^fIyH#$#&3A~?EJ)1?*(*+2oa^H4yqQSpYT{Hei_!Se!()-3v1sk%`8nrzj70Z|>VSe^1g5%hA*Ck)Z@f(&-Xd&+F3@QkZ9;n{iD2uzs+;j00GC;(j1~8_yM59GAN(fo9Z$+Zsf?14w1qzX#vl!CQ@#K}5$vS3H2}V*7<D-wReHSPkYAZmM2L<Lfia{*FFl^oa_mU_zUx#%cYa~f|{^AxBe#b9a{6E<5kc7TbpcbM_(j~?j;&KSovRa~<1;94-4DIa7O&;700V9uWQxkZ!e7b-^q`*ww4N#E;2O9xqLq{7^2+drH{g9XgU9dpH1r2~k)pWs{m*u5w;!t)2i$Xk~Iwn(&?S`ba*D4Y2`BeH;=4{I5qVFcxOC@CA9B|mQ$ES%={jR>aSr$he)Qg`;jbEr>I5VRr38AtJ0O4!F=fSX>BeV{`4(#Oln;rVFv2*Aj@)X2Ymvuy;sE66RV4w<6M&R7WT$Jg`jlhbsRK2%_mu|1HDm#J49+hFM2!Te_*bjj)V8{y#q)kKzdU2BL^~*N%_BLs1q2KG?VpHm+X~BW)ww$j)3(7FcFoXm_x3O`BjK4>_m5QIq!$kYY&kYCdWyO_y1~RsB&mi^+&K`sO2sG1ntgVtW2SfP!h8$H;y7LGuzLf{ilv<0}YF?e+-ra`+99!Tm4<-#VSNb1%+Zx}qB5#Zr5Y*3x2m~~J1h%ODXl1481hUOzByZI`?q|U~GO;Wi(;kr!;^A<8TSD)A|8y{!=<qNdO`Hs9$GjG#vsDFKrvP2b#SQ0@Zi9l1P$78vKPXPJq!9{&-3`Nt3XI$nAmJ1tz;(w65^V%32wF6pw#TU{k41vFW}77GC-cN;!sR-eFE%KoZ*;S7l;f*B3M|ioanhUfd%-*$Hi>|jCjj(3(%nb|W${zOewvo+-OWl>i>|OG0wb0$L%_9#c=Zdv=1;4SYXfQm8XL$oV<euI4|O4u{5bJ$5L_ap#QgqNV?AR-#JMPO)<rv`E^n))HkQ0GY0+J*8oS}qUM3aKC|=*S^#Ws`#Jv^C33!~c%uIsty*hM)h`KU;d;6b*uzIj4$g0A<&RKGXcqCI%iy^s5kXi7kiDtf$#mg#A=$!1~F}xHukXs%8ZlK4z#Jh5Zt&!3;KQVGj2fUH5_!DA+(E#PX)Ts#GWznjtQ!niUiuT5N83u*pOiJFZAhDs=b})sf<R!vzFpQ9Bfib<)nAfh73#Ubozn=Tt_3SF1I`C+y{m{Y<O7Y_YKDyK6Z4#=k6kl`8Y78%<B{^s}s<Qmz?dqkK28ru<5i#cb&-b%6fapVvmq5sF3K6W2O&cTOV-(nY(Df0dM)&3;1yVl#!S*D8I0t>>%UqAFmZVZZd22-)ajYd!hQ2OPNUO61J<)mFIL?-0nxio?sTY}C?Ex-dSqRB%_7Glq$O^t+654$Fd^nlxSz9Yx^Rz<9ZTl&*$XC6>Ru<oVW5@&ydrEdq@z-OG>sS+wwTG@TDg{F<F=Pm-8CdP7lWQ&{XinHp>7b+j!&zQ!ebs6e1thDgLy=2$%qYDa;eP6XfnYKlIs*r>6un)ja<ee`nC|)Ddor8{2&B1KHnLRKRKuq|B(r&yx`kjNbM<2_vFg}XzOdyl8_SY`ni-A0J`0VI(;FuBn}tJO__4Gt7k|vVWEiOmB^_5nK^S?-F|==8T<q#W(t*orNU;N{%Cg-xJ{>%4gsAuQX(t@zm&@qSSG5CpQw(^W%`0HxQP9Mqig1miE%U~F<|#Q1qry4lZX;3z%urKOg6e1t00mrSOR*QXbx?`|lOgb~@2&x#4?_+X9m{9b{~YZ&LsNF<npct&2zcRQ4Dj`DU+|=C6PSS?Kw<rEWl@FQ+HrJ1_O3a%KeZWDZRAfHa4h(^-a(i|+x2#H5#oa8Ny!PBik`4cRoyF-iXqS%C@BX0TghFCI%VrH)=gly;@2Y-tfbDAquyTpOm-%Qz^lZOnS(3#`;(2|ZPJ-Ub>YciC+#GPZ$DV~zqCCQ)iNL$LAESc+mpP4<2MU2kO7+raG%UpPvTL3cKo_aNdC+kWGWfxD6~$~$-0jya*xBL4?bO8us6Tt2roU&uF!o>a9<I%{LrGZm2v-o2MUI|Q}N}7u8vY=M=+wuG>Ps49U*YbGL{H)`RVSZL!Pm`5`@XbAQN?6K~P{7hp)2GFGA5U&5szuPBth@g*YXrN|b)(%~2)|4}W^$VOJnZ#4sL(@;}6E;GDAPdlI^#6TUSUFOHq6RB5(mC0?I;_a0+X(}Nc0bR0WrSQcESU4wQ>ZyN1x(a2{?5RLuX8vz}t<uE1!)O1kF*1@O<Ej#yP#$HbiK2F|(x)_E6Eo$%LTpY<37||{rf>lKM)WRM@Q#(QSyKU{V65qn&x4e@YW?3X<(@=$KxV2LWRvWYlOQPq+IF<|rCdRWT$3f`UB*XHoXi%d3vhN5WA;ULx$+x4X^IFWuz4&x21=;_NAm9Gm;TSD(kcT!6ViO<{7e*zagtpK$oIHk*$rpn`gNR*#wDWddG1=RNCH5|NyaZm2qtr67a@U@B&<QC)j;nT=x9;;`^M<40Cm{zhACFC{L|uzyx2esf=O~L-n9ex)(kFAKZ>jwZ5$Gw9?fmc|P~wh_+EMl$O?a8-EnM8x4512_Di4Y0IKBn9)Q$oS37R=S1&6%T_EJyq{$5!vi3X9tsXW^Rr{H2#1v(TNZ}z@4iJ2pgpuugEqZlH&%cjHkgdaq}K!oFC)6=eV-;6i}Z=DArq0&3!9@?GX6oBylJJqq>7JKN_E>boy&@QR@JB{7cMP=d-hBwmRh?|d^ynv^hR}9=?aXloGfWQnH%OM^tSsYuJx%_=Oq($VT5I(6ma%oJuyg<XuAJ6c$))Y7ZgLw$$2_f`RNC@aQ=sA?s9e}~+h(ggHpYasIzFxc=>=~>;l(5Sb9THk1nt8qA>+j=)t0<vI(gIJ~Az{?xpIfMn4{Wj;)geIr(8aCzjxE!WJWl`BzOSFXxNf{jaN2dY^HLnCLPdVgh7wHvlcL`MZcbHE!NoD0QZQ^BN0l@#CtDANi9-9GL6Y3Vo!aTZ?;WQ{PdF;o5J*~Tdbh56;vPsPHtoKGkcXQ};{~fVP__qh_Pvck#+JwlIAFgbBlDq->(Kqqo~&@iP~l>v+lvQLxz|qGBX=_Ork7qktq(kF9k(N{VctGEn<%QSfLo4=17R)6ek>{HUG<0%F3|%NjK>zS64h$EmKGpO16U&gS>jtkL>51EOi2KDq<A&n%av-!A=~M%>CgsSq!Do_UdqDza_dVgoI5YP4~_IZMDcLHSVlLxwSP)Sv;&6G(~C(?x@-VCMT7t{f9O%RSJF9?_87b#DHg88ipAktcrB`-ueF&OuS(#zj=s{1_2zU26PePTmarALfO=^M2hQ0Dt0WbVK#MdZ_c>$_5i;h-M0+{MAhppj&$Twj#PD*f1w+-(&jlC|Xeq)uF=&g(WVg3gEs(aE?GTdA0dF*fJEK=BwC9$+XjtG*vUL)V-K{tcn;O^v<&yGqpCxN(Q~DE!2I+6yL|N=1P$xoS5|C!4NMX1UHiTN;q7ZIWxpfnr_v{?+jlw6>n=j~~fSgKlVn8y?P?P2}LhQ5oB7@rb(Xl{qKiZ^`E``@8`}A<+BwHuV=uc~Wdgv40Dh1BA><+SH5g5be%EXz%UkJOLV|mM4jYqo|nYYekv~WijGTZ}A6@ODyH?8eqDtEvVkqxkwMq!Q#GRN#a&#oZGUIpb=mY%J0a<;ox6s0YM(@IzTpzNUKmOejzYUQ*AC$NDK5%oBgooIs&`A^w{I*5h}8ZN)l29kaZc?Esnd-j7?yS6nl3wbm~2#!Y1_@ob#$1D7<m+q!>nKXg^U2BRN0K(5pmbe)eDoRPRWK~b4DsS$vAVtzB7<&28B!aiTAz{0VhP>0zr(!$h_O@4mZ$(<q7i<PM6hIl(*^Qczhgo5C+d-0cj<cD#G|%CWya~)!_tr$hhU}P*Azh6`<(RcpC_B!Ioun+rc9}IAM)gB2HIKUxPYFyru>>2c81t~sX8%4^oJ4GN>9xV0J2}kUtdDtf&IqWy;F7$<0M8$H;4lgYuLsx@0N$T66I8D{7;YdaX|YvSr`!ox!Aqwt^O`R^{b>r7@bSpyfMb2-@)NChGxnMHNpVD%bE~H@%SILn$~G4FJ--L2B+>CPr(rvc<F2}nl_ZxG82^t>Q_79bDgm!K0QMqjP_v8qxu)(58pP%*L^UfW3%-zy*OTf7z)90#ckZ((a^_c`+vDU^07qFEs7S{?e!R`;r4lRPR!#6i$GQ!v=U&vr<Lxuc*im{&lN19!A~3yCeU6T1MuKl@FOJu+)(RQwl=bXv<7B|?BUT#-A=GdT0|V&#654Nk)4er}ZO#R9RBdtM7Jz<~rO?BGYtW$m#hoe(iffqy<a8-&0;Y3jbh(&uh{qsO2QMO8l|I}LVl!T=_+e)qed&d@6?qX_Cz*4@Zcd0QgsKijQPwk}S|gDg{I#}7D~;783uHK~)7594c~)bgn_U?aP<W;XD)H)vJ76ZLNrvhR18Kzx2bX~-mc}6vYt}5hAV+?xbTkQ=Im*Id85MuX(Di?y*tzTfvoPuah@U`<aX*A$)AM{-K3y@en4SgT%Z5AYHC{Dxg$mt*-69~e8@v+<$O3gT8#NUq5pLHkpk%Zqm3+CDxIk+vt2f=(<`|{s;-hs%yf1NdX2%wrF}I~fpi|hFU`yemQZltq2sO>M>IS^p(}Bwdf%@CPL4GFUs+Szxh%?=#Y>r|=T8G6k4gVnn8g;ZLJ;YeBRL`f13P_6ow>Au=W11sAFDnR}Nw!4wX{eZEyylFXo_got(|ROsXLA_+C6m#OhUkBM1DHv`j$YY9{fQUQm{RS|nf)Oyd{ptEL6squPd*-1lk_ogsL@iSIIsey{i1!IJw1}^_N`T{*4jvG7Cv<OX(cU@TQ;*wown)Y6;0K{4Y88wxd16BK^bJ>QYIe%x5gT=Uv?%VFcG7|A@7;JJ;`Pef1!G*42_>iLbBj*%Bx#CJXGYsoG%xz_4(aqO_5PcZ=aMxDCIO?j7AjLQE=EgnEo$QgO~c4YJ;k!z}C@0rK|WT)hZ7VvDm3tgsRjDl3Nv_M4L0}jgDJ%HHA4up3%`-6$cBpN=Nmx1!{x{&?+e50?w&(4;jAGD0yk?{%6p5Cfn073qaKMjtc}Xwze6Em=%HW2c?_5qmnb`{&D5m3c6}k=BC<cqEXwk7wMcT1^z1TbNT047@1IV*~skk$2o#_s=&-Wu|R}K2qMr59~{lVKtQIwG+(v@W`3Y3y6f+SsNH;ul8ff^Glshmnqm?n%tp=uOCa8eAav$S{d?5+KF+|lt~);yG{KZa%&=B&r*YUSvS=bV<eJ4nVEXW+(t$M-P&<lM%R{6gKYrm(Vb>MWAmo7n#R++zb<M>g$E_sGYKn|bwrMNIJ+TO-&O=Ga?cu9|&m@^no@5sY$i@q#WAEe=a1S9EPk%E5{Uvfcf+?ZeE-W9wIv1j<5aXXjP}6HLd2&1fxj8<Vy2HY^ex;~2>~+qvnXOz6+tJ}Df~WMQlB6uCu`>GG;DI>D(EwYe{vN!J*@(be%ZGH7N%6dI;d4ei?X@hks+jUx@%@)vlt;LI)Z|DV{0qDUA1IiaMewL-2hh*Jld|=;>E(v!q7u`w303mm`$G|UtF)2({m?pT`So-4cq)4n9pNxw?qO~z`Khed4-S7$G`9Lbvgy4{QYyqYvL~B#{CxJ8bP%T##J0%e^1P#(qgttEBWMK8P@!o9F*|VHwU>0s*)ME<Z0aW~shm!skJ_$yhNxeR2Kw*Vtzureg383TCUVPxnh&rC&nwMaWcwl;s04}Y2AVW(Nt<F3p`iB+V|lJm(P>?V|4HuL{A9Z&3kr~;I2PduDhiQ*gZ_E|OU<K5DDfCYDSfv)gwKKOMS9s_nDdDG#~u?EbB4yJ4W0C$;uIDr6qGtvUQSR(wSi?426y_7#ePHLM5e3T*tv8zf!>=WM?u+*mVGJLK^m6^&F?PQd|s}m^~1|uZ~%i{2eV?JP-RAPd<UEbi%GhP-^^%@Of?$}yJmKWL-r=I3zSW$VL8qpJ7*o(0Mb&uKVe%?WD>^%JKjos0uN=9bFR90>1vH{Ue|(HMUa*d@z5)S5b^EgsbZ@b-8^a65Pk=Q#qY&jq{$OId$^*ujA@;-rJLF(VP^akrB`<lOdX!AXlBu^8)_y`bY&bYO}JpN%v-&kgrAGVXu78q*?xAol;q$E*#wO0*I|zrmS>7+qw$FZ*31^YkRUV@UMb4LhL>aub0zn;#t5KM&?Jb&RjJ{iWHgcflG|yZ_!V`SJ|SN`$<eno-U`Oh-M_9&OJQ;X_S+63Dz--^EC6Wld?am`F(1X@JPANjrX`S2y%z_w0~pn(;A)?wekP-Uo26IwCJG%|?KZY5CW}C+{zQo(%nk-iHMm)s#>#HV8ai7eOInp!$cX=V9*7j>l*t#bz-A(3SM7GQ+)pbBOwca}iE=Q3yp1)PqG5IesT4yD%~Izc&Z>VO^fAwEyPQTqG;bTJjll=ZRsl1RldD`H51V8IGZ<YY5l)gsAlBV$5g<_sW`s2IUJK?M5MfFalYZRfoFObHJ(0X!E{Ub^u@&3!QH8N~bs>?ai?x@2{mCC7)-KoY(|+D^+7Q;3hXCFTxpgEQ4{HCL0}#9y$<^Y<K*jv}Vbd8enOz*y%La27QX1jIpq`Ee4L)e7O2SIL!qc+>FC(u6&5!oM%8=6xlggvYE+9aX${&d&o_7OB*dD5`krJ+Wa<X9gAXd|&*m5wE7KKgKr;17C-*spy88%*kuh=vZ-844(9SV-6%mx4H5M;;2ub7G!gWDEW2U<?zZ-rI~=SqT%eA<&#-yXHh8Zs%T5BXo#Pc2Of<xqokEY3sqLQ%ibqQsKhNbSPqSybHSVj>W1jmK&@|LVP?ev)SCf%O`4JP~q&{N?-}xB`g38G?L@pK3wZo6b4@do&KvsWG|MU@%+e34w&*WPD}>e8Nf6jZJ=w9S<O<q!{Z(Vj_STLqi=FU(_W0@26jJH4F<LSnm~PiByEEuKuOxiyp14@CAvAB16enk-_fR!#DLLjnwJx|8wP2V44siBKjgPt0O)V2P}Y-_j$(FhVTPDSSHVtN{w6^dQbo}2s0M<;6ML(FNb#O=UM!+AS|wd$k$1drIgecq3KyOEP$mP3y2|R{uus0`6YXCI!z#4o0}l!WHf6k&iSJl;<nAjSTG$d!ZS+C>v6p|;2MujXnpmL%NltWxG`2!cWF(CD?&di_k*8C)Po~sVjFQllu>{H+*HX2?>eT>0B8cQRY2PVmA|k@J@4QmyXz^XswJ}S+SK1csVEbqEJwjE;kUDUeRyN{H(K;8SahLL1$NqQCe2OB^fK~9f)Xo7us#RvKgm#s)po|owlkq5XJJIiBa~+Dl5cT{CQn~hwC=+u&3-xMAm`(%Gm>)-R8(Nv_>!c@;Ak`YnecJGoMz3w<N9-(-25a5Ax7^f`8YWkP+}#AZJzBajK-Xq@68;!i(w7b7-It0-Al%pUif68`Rd#Z_($Yo$vYg)(t&Q;_Tf=sN3X(A>8Dm<ywc*#FBMmcoB@O(hoEFYMWoZLO;l2E+f1To`hzyjn)kQ2RIRdlu8uYsEIUU`H#K}X^hDg0W-e3R1)O>PF?z$ge4CiRBk|maz7g$u9>NNX*onOWEH+$^RSqS)2wXLEMA%%1u=yjYwY1y<fhs|u9$-(c+);%JIsdy*TysLiHGiP@3+@Y*ydf(md-Z`C`3gHg+t1;9`rKAzQ~O5bzYe_%ekz81{v}@(PlhuXb2hOTpNRz<)5dxqYbHV!)h(UANJbB0y8S1uXDzUxzZ;2$NrCOnKWiy0-defvvE|%d<Ons2Ch41mAJf<{<SCqGKU9`!6Qxydo<uesrrGBHwvk&0-OIsiHcpH_uOC$6rDYyRav_7dO_=v`74R_N1PW}FNN{e>x16Q5l>y__zbqK>27h9A$q=$98;6NxA8rz_BYQqmZj|npKf0;8#{oHbiWE22CCtwFfg-yH8rp6Eq%_qvKT>S3nGs^I*z;vzum*&J)9a_=pQ#G_*_*;%aS62D7dKe^(}WHLWO7AR<T8ks7+St$N(=${y6;4Itqz(%^Y9M$7!q+Y*yV<BcWqhj1J;!cMb0SP9<(2t@>7<QQcyRS(LTEe^I?-E@uwsvQ2Vl387Xbi>F#F*EuJn!B^5)F#axtz5K%?o#vB&V3#^W=fnx2M>jIng=+3v2JZjDJAkT0}M*Rcf-xrwuKNt}u9}MvjBJ5z0i4d6f0uz$7A)m|3g1j+h2f&8de?xB>Ag@XQU*!dRvep=Gz%O?5Y#_z^E@y>Yab}o5MWP2(_Q9`mO3J+9pa!8kLsS>>+cTRuCZEG9lVdVzh{!?KV8$ix)5sCfM=)g4l_uWuM!1#Vnuxt{qpi>t408RTJJeRg0kJB8|HC5$c91h~KTxPCWctiJRHKExAmZC`?G!)&cY{Bqpgmz);+_<w*Cm*jkQSGiCdR>rU3iDO<k;2~o5VR4)!P~kFfXH^UOdRDc+d?L*m!@tc%}>0mL%%PXq2dXiv3sa*O)x@KYr})T^Vh_2x8cm1gxG@KtGkeQ)q5%h>lY=iH024ZjytVJs%>d*kH(IueJFW>$m`m3)@K|b7N19;lIg&j2?<EbQQbPwHb-f$WPAg_OwYmqYKPC%Uh`yZ&Xq_AXW)FJhz^zChU<jejLf_4}V{nVWcjMGXMZ$P|2zVAU-Nn8^k`SfR%c(rR1X=H5GQfN)<lIO)}u(Q1OSaS)qE^eHYeQ`{<3Qk#j|&{SRjxIm@{T?qfCp_07{`k)TR%iRu$&w@O)HKqV3Zyu3_LsGwp>!XbBK&F5r_JM~-DLFsv9$Le~*_zZ!FV4^%vL_m|sokpBTtS+r2=kih{bZh>7vQ%|5f*Wj)U??x>Bp3`;%=~IAW|nZ7kYOEXUJU&u*+}#D5t#xucNZ+XyjkGIyuIL*6DGO|5DkY2!2ii+lU`T{qfeB^u`z#$`#!B}nql|Q02iweLuvu{WyxnFSnHys>N65&*%i}T3u}j2%a5Rb&e)+8SxK806RsXw9F)%Ai)JifnjSX5w*ZeRSBA!1*L@$3O}MPU8E=x#^clY*K1s|t@W~*N(KMg7<nXM>nr_TWY{ms*z!QT;`<*`C&BcOehB0RDJZ*)ts3eshr!bO3Do$&NE(@Rt;1JV!`tjwE41y-YD}x)6nUBo1P?SmG{T0QC{#5eRT1=85I0DHq{4?+Ds!AS8Dn&RuMXp8B=droipuu+2HjDWEA)K<=a;Tv*qF|19O++H&8dCEF=#5PGn+D&tIpT>ofoKH}%^kwBifAxJG;TuEM+*><i~gas=mZ7yXB8%z07_)neC@;qq7EO^%5v1!_x)|21uDa3Q=Wm)_@yFxEXg=?G>!%4eZZShd9O$noqzPC@J4-i9fS0Ciwgl#e^YS}hQ&U3^U!KhtS|kYSL5KLcvf-18$BNZsSfSRM2#zZVtEts5JnBo?XMy<$RLLZYVLH+7Ip=A(qUQ@=8O2EEfU|g8#GqJ^qzFA*(n4QrW66FB@|83Af-wE`Cd!Ns;m*+sXD-M?fP!icVKQ9|Li2<WO@|JlQ!@q0jD-~0aL^0)31zR$|SWRNHmLcu!o}^e8?fRc@@*~XAZJR^w~2^%!r9Hp_njB2+)Q)y26^u@oPa)4aNTzF=(y-_(Lr1FyE3j44)48!mmf?&JJ;3y!@)WU(U>y9H@Kc;tt_xUk&}(JuR_En_nBVL1aMcJzb+Txw;#S3z$VhJyT?R!Jh225(Pln-Ncqr?Xp)Pf>Y^$i2SlY<e-2nwy9|=vgC#zDatgvlrXDRSpQWI=ga`2P8C!qdi~AC7H;H|8$I8zu-AYsY*NRlhu&O-gUeC{+j87v0naqtNd4c}q{TAKMcS~ddSHnZd$a5fS28@CVkdC3UedgVhs5~8%$T3CW^5-n`>ZXP*N_=Qb=A~E9gbSIsy)<BWkuQWzp4s&x&Uv-?OS<<1Mw_e&c(zGLRf;#meZYxS?PJScPx(S)|vO#$e8dx%~NOXj9Bu8X)unGu4s)*OByOD_mCt{v-o?n3sjHR(aXHmuj~T&MHH5jS&T#*-jdpr!2_taTSHNXz(W?3>Lw*s*8m0Kk<y-FN+pK}%sMV!A*=h?qe((8X?Z4v*oJbL2fa4i`cnc3#dwL7ZR^H6VzPv62OXzuk%FeMaZPfX9%+WNe@PDWF0xwj0#*-^fzGP5!U9>zGXtnkqB|MAz*}fGXp)A2kDzKK=bJC19#61ZIbNa><O;LS2lRruN-%WL)?=nprFZ0AlrJ|F>^&}{>it8&xmtz%e2h_W(OF5Pc)*(!{>kJg;0F&$V&Vm-M1WolwO586c?2N~b!}X^Sk1;>{KH{_wEdqn!q`iW*DP!R@v_<9ycyrbK!U-6l=N3br$KoygP^bL#`6KBi!P$ySr|yzjUGpbCdUFTA|-ehspQz?t&Y1z0~dG&a7iJ|Hh|b)l^giwk0(A@xbRP_d=w*4l8Gc`h*IN96w!f+a5zos1>2CMAb`RVuirBf7685U)?@jV+vq=!0!J~Vh-KMjLa<-)*#uzlXZBvd`2gh~UEhqTCuhW~aRwqGtM>o?{q=0MM-A{ao=lG>K>9dnabfHOkMga>u@OsAHoS#yG=MI{Q3St@CB+NLMVaar(sFH$Y=NGrl;i=Wyo6C|1MC$c`S`-Z7y;5I#lKKRA(>m`_`ysrw+WtmJXlT8LyjM8Z*Mx$J6})pa|RYokA*eyo+II|=f^3qQyp^9e+Bls(z^uf!&lJQKPQJxPoZGNBpu+-_eQ5+b^QG1D&jF;jrZCg54VKLK6O1<un^4|ivc4ATV%>{a8+j1Tl)cWw~P0nup?#VB%haz7QafTX{&@kTV<xRU5R4DIYO>K*D2|J5V&2d=X|8m(rh-tnv2iHhWS>0q1SNdRUQpvH4cN}JgzY^^^ED@P=Y1Sf(5{q6Ml^EK2wKGl8ktYI|(!p#6!=yO`*C0AV_*Mh-FQpAE0=&;+UxJ8MecTOR4$yr(Mq>$S3BqyG(lJ2>m~3!l}#PNc+IH5x0)of;xL~Ld8Uyc_Aw>iGzkS+vQ+1dhN(MK7I$Io-Vm!h_Sdwh#AkIf%j$EOHb#=l*RVoEUZ)sFUuZfL@lw^*Hn*-d`S9pTga;3m97c+Cn|1D0vK|U-W$iPWQ=W2AJ*Ske>)109Mif@P$=}B&$1RZg%rH$>+yy#YM?wTF}Xbz^pof4*!trDps<2?cb)1iB2BGG(hG2ko#V8Xk|4IjJ9kw)^N$`9Le8NVu=T6D)%<h_m|X6h&}uvrJ)?`Z1P)ESMDiQ{tqezW#Gt}SRk$kw1D&};L;*`h<O-fb+wBrqQvIG37_<;v=SkZ(6WA4vOE-x$^W|}9Es$>k7o}JN8O^#T1&-CHd_<i~g$DuYj)kh@N|nm5F0KT$dnSyWoh%Zb*nr`isl*@4#~?=rfxR5i;g0!0w&a+?@7qSC!^s{eWCBEa0=mNBB0(T)Mr{BL01RLv4hUcb2OR>8Nf(e2_)onaoXspEqOqaR29-*s5>1@>Df*kNzf^X2_s+=Qlq3bm;X{BBAW#@H0v-Y!0^RMar$Wt-C<?JBa!$&43Ddk8p_Y6y)rAWli44wlL?gkOcNuPtCdyDi6+zP)m-*JP)9`nOT}BFZOGt3Hhu>Y?<y&$Hge3PJ&0=*XC($}lXN95%hxk#M&<wCL4+`-Ly~Sg`qWJY76LtJXkFjgh*fcg@hiig)?=s&OsI!?oh)(Tyw9G%|(lmHH(IcFVat_<`ob$+~!;bC}x;34xy%u8Fb6$Wp@N=`NOBem6(>XI(zJ`&J9xU^42xu0Z$nzfvizsrEi?+%*8PXV{@yY2RZ1$$_Nm}WPPT#l9Zm6AX=q{O=<I^bJ=$3pC+~122y65l^?c-5N9*;*#m<OG6RX+J(2#-dHesAIw_u3w?I-HQg2m6!|k}K3r2o(eukBvRyK`E8*!N7BEU7Wm%S4<d?VZ%mFY9-T|kXT|f7mA6^J2VOF*?@r|qku-UkWk<i$k<R17ZnGivWQ?}F~QMn2&k$Mm6R&!ti+BLN~}ECkm4eZ^Fd3T9X<43gptZOnM^7S@nEc!N(;5nN~wsd2??)Rv=ddt73|O~%6w)eG!+(*Hl*R;RY_<Vli_eU6&An%VJylM!OM=_KBNb81yekri9`_5MEyX94H`K6s6g6g%#Ff9vcAGS7DbX%=7)VIMj>1H>f~TLN)|$oa@KyYv8@tPP;ZfaZt({vlvap(!JX=;H;YgsGc{xbQqtAR^`hCYFA3&?ffP|Jj_(b}E^mejD=Vhid=4pnUY*7I;BPeb#(@-_aob;`J39CtM;Dz}Nacjy4|+R?{{A<XM5A^`HstK7(@o9yB5iKQ{|}iy6o`UiAIQdrgbJ6ognR@fWo*kWbO>a<Dd-QZN<b_<qY)4VVhelY1fm>d3isJudXr4swM`ZtJ2FM8Ckc9xrQBop9u`g<wm6=OUA8r`mg0kj#7Dyf*Y)vVLi%uFS4WdT9t;wk*l7(H)2CAuDy$5^_?AFXrZGTLV{||fcRHPpYY#wH!5<Jd6;gdkg#olCc4aub9pVUSL^RMeG^C5?kd`A+NUY=St)45*Phd_#INKz}w;08CI`^MU<hgf@?OpATH&Kg8oPEh=_}85+iGMOu=bcB`F6;$f&U+CUAm&v~v3YYiTQlYwnBa-`**XGxsft1o(&imGdfuAXyY)jvFkpL1_&GAm;UZOz*_$g%hTR<L0SJT^==hEf{%P0a;Ue_2erg>cn-i1$lKt(>iZpm0LWRs_;;Cw8Wge_1;&6G1f`=V09O7UXWuyRx0s1o%FD<i$%2yP{BG!@JSC@`=mnrGwbV@NwF&XAqSY!ZY;8Z*YrWjZZqII^KxSG61`3-R02q@cxZTD%?iBYbZ8FM^Q50c<a%qNO*Q_R^o$|<b(?_JZvFy_(PrSlp5XdP*%#p{|nN#-?ZGGF0|vltJ?O)mP3#W+vvd<V0=5*;)~e(yDG^--rHow9XDcjxNQahyJ*e9X@|wrL*-KuAacB0a7UP8zlfd2;i9{iL&lapi<jLU!uyvbjnrrMaffsf>n@rI2N4;-lhYnkwU{B)tL1<gh;!DJRg<kGiERuHr&fL9!i^TJIY{-Abxfs_t6M7jAYfu=6FwMwj~J`ZmrAA5rUG;yPkgpsp#8Ysrd07;B>-Y?az9hZBh61^G79*dUuI8%E+^UKM`h!(1%J?nrg3BN6@y^V`&V{thRZuyYngK=votgIG2P_2P9B2X;xgMNpAcwPVl+13x=lUa}hzK~a#U7DM<!5o$9e2uxr;7uGmj;&k|;oNaOkJj)nQPF;EW8r9Y0k0Xck?xx=RnQV~V*oYS6sV_?L0WpfX{KJLEJZQItp>B9QDAC6lCT=o(%*V=1geI6Ezy=s(0009ZNg8M%zy^t0sg+iSU5YWb3$k~Fye9J%i@RhZfjN>9_m>vi>_$X$lGx3m2n~+Pe>Bllo}c3(99~eGmim0$PuP5igo{IpEnp&u+yNXdYcjY4$~;KZ`R{Q4IZR_iW9bBij)prK-b4<U?_8e4oaS)(U1w{_3&=LL+;b%K-z;Pu^hj)y&w31!)Q6(YJr8}OHH)l;r!-cisw(KvnMOlpIBaZTyf&4vMt{%SA#CX${MXt~Y`8C;mR(pC$u{!dC+9?#IaehcZGap=^$371*oV8OPCj<jHH8Zzd~g6MB}v>zB0Mrv6ck(W^N&OVwcM}Iy8q7xy0*csCfW(_xMIQ*J9?CVH5$!A2pDO$-*f3?73~AWPrLapoS0`8qaE4raPr~7M)DOEY!X*=Hx%ua-jU60>a+a$5I^rk*SjhLe>RTF7(?t(JGQtq&bXENCJ@hiK}dnHL|&h-Jqhbv?#K<D#<xa{?YVB#%_n`fJLvQ+#HRHEyLkTGV^3c6o6SAGFiAQ+daE_Q>F)8>-gXKda+I)QsZ`wM!exh0kzJ+GNG%gaI`Ii*LZhs+MfY_IrLiAe$^-(o?guR{z5C%#fdm~$H?bsOz$Ak7@HahvRM*N4AC;{$RVE*7arVwRsZ2^Yi8~X8uwnBB<h@R3u^21mwND3YtIye)#-8nUceglO&gR|PVRH_Pk9xN^X;VrDdj<zGWI^0N1HP|ZdV}7oSBj-Voufwx$vyWqxX)R18Yh#pE-Wn=a;AO{%UKJ)MK@TncsKS*oov_3tYXf2z4dI=pC|MtlF}$Elb&!=AdC<kbW&DI#UZ6pq(G=mnNS|(2vv)$RBEAcRJ)Q==jaZ~HsNI0jn>JeQY@89i+uCJDC?%mFp;5R4y|-;Ns9Hsuw^?#1~GGuzBC`3ln=r;+kMtbeLZ9B*dm<G1)No=6d3unngJ0Y0D~|993CnXNhBhHG!4Tjkw5f-iPOr?B-B7P9#jz_BpFJOF@S&o48RP40RjNI1EOQ-wGa9-2R_h5$OPL?;7^a+3cX}fGy!J4A;tp*<OC3X$;TjP8lK-Sjm5(z$sQk3_xHKZ=dJr=qd0`>=@U^9+|0b{pV`4<@4tDW)Nb4U#=H4R`N;~!C(cem!^B3?3ri$zoNxt+^_mVdKrDfITL>7q#@?(|J8RwI4MS!R5Xi2XByRc((Y!}aE-vprbWZXiXK^2-W!euV)H&mLdvl>!_r`{QJL!2Yb_t#K0x769jem;HJdT23Yu&Kcfeczdy4RcsCauaJKLn)TB68>_0Qu(pG>nb~?ls?B;s>%IT@=HSCC<a&JHY}45Na4hWKs*+m6*b&s(nz<{hsvSTpxc78eS;fPCJq)CjYW~F`PIxAk@AagdBHL`_fzU>+yMc7tqF1xMd>rU8yo_07p3aMu4`3!xbz9vg+VGiM$(s>YQK}B2d97vsj~Va^59YqOG8S;b3qMvAn3)(={oG{#e3Y(4c1^ePjvz_;*Jp%%iQAcMj^Mt|G2#mD;N<q%W<QqV2d4U@f{ja>ToqSYexd^?#xsZ>Xbl>sPX%AtY_Y!#_=hLvIRSRBU!Vw7cL8T{;(s{6+%n0BY^8pSay%I4C{4Gc1xM0kvdby_ZL4^@DY&zRk^}?N@Vq?#@*S3Gxijby>))KDP#EiwB0m-jNk#)0X#!%WZ5GV3pwzn4P7yS8q{3JbgAczgiczlSdUyjx&jBkkb2JIp|$z+HTVxa;$J0UiN*QOF5M}i#xU{ax;S->(Mlq-#^*9rU!E3&a@~4ToJZXq#6Fi%Fe1q_VOwxRrGmE(C^&seqf@aq$Pe>OFW4L&XUg=)Ks6k6SkNPn9CF$(XMT(I<Uvlyu(O{CbW^jCcEYSe~c~;Wc#alN6l4btllYe)FsP+2$0AqLxHISn))A6egSg_gsVZ%lf%hWCyZaimLT*pcdP08v@1x6;E+^_81&bvFEE-cZ#lUOf@a$B$G1@aQ?%W&9%}1Psn8BHLFORH;M}uMC`CQp90XKB`)>Yu-xH04EHHG4uWG-dXCsNc%v=WC2akEl?hXe+aNkarC2ig$4NrHe$CL;xaue+Df?@*io8bASdQ8&0VMeIXj{laPs3r^Y44kRnD;fGI^OT20BQ-fhES!UY;~J-2%~`FZdLC|kZzf+^CLee^(4+w99}8O3Z|jaf;{Y62s#X|dr?uuqDL@lu50{i2V`-lUI=A|?u~)ZY(h9TMHz%gafqt>pAKU%*zCJqioFI9d_J!~lB?ihKDaDj=APdTZxy;|t54*BL`*+qh4l;B_FuL9{&lm=u0svr>bzG^4>a+IJZCzvRHZ071E&}S14;S>h?J;M<NuPC1LAB{rF7~TS6gl%KUhgfVT(+S)f?E~e?66ISyUn-d*;Po*0LxHIdnafBOt!YY$r`62o`f~S%M8WLA!Fv-gl(l*_+R|k^&WtzK4c?+fI(fiQ%31FN)#&?r^zO%0Jjb&HMS<6Hiq05FfJh&a(f4P@-zejG0sl)IswUlS>|+`QDjDtk-IY$Oj8!JFbT2tr~f3omy8`0!Ub;Q9<m3{a2$52<fc+=As%uk9dr-5pg$cxMe|RJz<S2Xc9{F%3Ik<Zcv0<M^xxTdTLI8vv+x!S$l?dOAXu?ecXa_vZlS!F`83R0f3~vzd_VXdW5L{ORZO*%D%1GuKIm1>&#YrzrCMV1jiwTw+pIO#+6ddi@;LLWu?l}@63r)r)@{Oq+~;({KJTp#A~gD@24wFYxSKiRswFz~Vn%`M=h38%u*Y3rkiDU?M8Zc#r?yhrPg-UG96UU!>#Z<1v|J?f3h?D0hh?hqqUj*vP`JCyXspz(ow36hS5@JDA7+QCknf%=p(?qIK0V!-ST4cwW?lCxpaXbu#5Y<kzK2rI>{1P8uoYrNbi*Q$ZMRqErhY~eh+@k5fiJ)qO!;<-yB~GnXfNA1UYuN7KXgHNA3e<}^e&2Oz<!-kbUS)hkWtnu7P>rjm%HvJ7NY|=a+HDEvM}s1P={$!^Hbe9Ve2psa2Y7+XSn1hqr%{B7}o;lqEch=V1jd23ZIzYB##tcmU)qF5dq}oE3veZ|28MitlE<7Bb%p}XdB12kmveNMONUrlBt2*+g;oKt}qaT#TfoLjW}q0X(%+JcpJ$R{xN;JM~EoL%N=_}qO+vE^XHPVjatS8efE+XKf4A9<~a2Thou1?#YuGec<RGFQ=xL|YzE-qZx@Yv*6v44%_pn85!xO)HZzwte6~ASB_4RK^h1^MCPiK64|8xm$+Cn`;U8iI)k>&uXhlk<fI?~$YL#hjq_gRh3qq%x^l0u&ZN`s^PCpY9PW;$SNFBA@vk~0f9X0-mk7y2qx}*<kS>s0n^)ENxew~11@i#a5_Ek4yZGC;LXm!B+9h)iU2G#+#%;85V)iqB>7Lc$~LW<ngVRQPqc~T>>Q}e1}XHvmh@c5J{!%)1piF{?ciGbFqcgDNoz-`$;X@Gi`Ak@h#G-<$E4&4#$*jrUL`JQM1kxiJ%M{87HB@!h!*RU<rw|ybv?*}emAmlOTlq1u)6ic~YHG4Z5Mj*n4meOW~T;0)Iq6C8o(@X=}&2Hmemw2w4AeTcp61r`s2*C9HYZ8Ahd?Wxev~B<RHR1Fs@CQ)Od&52O;ezL6B#w|PwRPtNlsy<@poO378H+g(VG10qj282&f)Py-AdNwS?pNn5#)^JW%;;-85a+GET}5Tw-dWp7$H;Yd8-@;eMM@pZNf1UOYy3}Ei|yE#;A65TC|p8tk#B1xV#y}7^+|^PB*P6NHdF01QEq|A1btQ!5@`uUixjh1tZ5nn4dZP*Mu?#%KjG5rv;OI(P)<RnO@S>;&oJP*GaAeJj?xdc1YhZ%h5_Bcus$;o>a$lbWAugCcN>Tdsb^=xPUV3TLe3uB*fvfnVrxr?KSQ^vF2RK+KE(qT#n%Z8SygIG;>@ykgQV4*H_v+B((XB6sC_PL0xh$WNa0?qcb*g|GiW@q6_rd%mHT`f%tikPJ6|1$Z!9^<aUG;9xH~U3rg3Lf-A;wB%p(;NYaKBX7|SYTCqFJp)sA8kA!@g9d?Iwv{x^$LC<5(F*eb7@Ud%0x9<88-&_I&ACeM}5ft1G*<npZUhaL#039G`S&*EU3$D7P(@W`0RuV2G$<c+wziuDJEo-wB#(Hes|8}%zP+d2=+Qksy8@+k*dssS=Tw1gweAK05>_l+57$Ti@|1`rnvco9Ha!0HvPXI}T`aXOVVTy(kJrgQp5Vp_7iNVklt-ma2xz{}6Gzz<loLP|>J4n`A}(9s`-Hlg4%2CQU>;zZ(I4@@k?XL?ac%JLSlhqMa1U|DTgYN5Vg2(!eq@uN-sZThu{WjSKNRO{N(GvYiwbI%U(Fr!CEl}$FtCEgRDbyH<4mV%SjoW$Q=0T~A8L>#jU+ClNwd3e1q3&t^+yJ$OU<wU5J{TE1Q1hGQVp_GgMs6Zu;vWdZl0X;^}0JVT^B>+dipg`r~**VyI9g6i1o#Wd;C?qP+VsT2-FV23s(gAtYH9My)ACDTW<=P6Ii^(66pd}}mOz)J<L%$K;0i^40VZ=~7J8NDXz@~>rKn)@^u0d54N6M1=b@v^%X~n^i<f=#|wM@OXOfM8|U$5ys9$grRQ!jFL09+yB(hGvEh5<_>h|eO72<#Q5;L}LOaiPoZQl#hbzdozano;J^s|Z|Yi%*7u^M@pf=#3eNm7@Dkvd-&9&;o~Oa~VQ+=Gm@Spq1Ri0v!D_coV?7|4l%r5t&>Vv95v@a7)oIc4@j0g<|k@t3N@VG-y5CAAvnECE^i-$LwnS_`fBJwZpmA!jg9bCO`vNb2Q5T)C>)wMF;E(|CvhM4YNxWem8hj&{Q_BB<#6k7g--175I%6bxz+gJke^YNP&SrD|tRf;CjPLkjmE43SyOV9L`L%kdA42smQOI0AfRKngg9*T$mh^b0N_L0(xofF%%bPD~63uR22pwR!E}Gq9Pp*0d{Cf*->oggBMZ>VaUS0)e{1)7`j=vNk6sm6nd>rXyf?c+iAb`t(lz*;^cXmmD)CBP0=Gqh^;}PwGandE1IIss(73C?Q!6t8HWroDSuo9EE$Jnf^m%36S5>m&K98@9t#BJrwCSXTs-E#A7%*Ni<`uM1XOr`Yt?M2tW(#3sA1F#Wi}Y(i@5f(i?-y*)(92nw$P3KIS$r-(Vl?q61NZgsE~tX9wVz`S(cL&mKrnpB<0miUV$b%J&_KpAB07(t}ufDL<Qctf-0BG?GYNlp7X;%j>9os61XZX?S8Fe*0-Ojjc9HO*fyO;qB9Ijx^eV+KV;tmO5=AMzY+J@Pe3GtwI0HIJwbRCmN^&hsmOj11Qct~UIC?s79cJPyI6zV%gOjuUki(e53JHnM>+|x)gicS&Xh#_(|g$oSKgto0n%x6h`Pssls&f2NCoUoXQ@kTI6h{9>)v9~*1;cjc=2$KcA(fEv{v<j>HU>RBbKOjMBq!;f*|xS$xm}j@)(p4$4zHPCf{dwO!KqdSya4El~@1(7nU&S{|PF5;>t69SkJP^p<nl?klxb8&t!quzz)iUT<cre!6=qmR2#xrtU}4d@(KG=UBfB&UVF2;RwIBF7?l!NP9WgOP1R!G#_-}putn`_(%Qp~{kbx>f<NP2;qkK-t7%l2lLjqr#$TqceUpStw?I;SO91!hVy5L%>ZNvh&EH4u<jc|O@R5|0lH%?RFOLnEU0|p59PqH_B_6v8SkSLQG`~?Jb@9%qmY1?VJkk7N0FraL;%7!8-y%A!734ul6crUa%xyu#GXgn<E3SUn;Z+%hZD7$NA;!24ovceGOztVYT9`zUHl~CK{qA{@a9|r?L3Y}C%L9Eto0L7=OQ?TyAoS5FE*+@g*OUKvcrL|omw=-6h|%ar33<&=h9og#kh7f(dvgzsJgz_JgVV~}=aeUrR+F6NWi=xMEnhQ-WZO<}gxH-%cC1O-x~${cXR#or*1{UQW0>F4_>19x6l_O8<<(jhGE@pY0f6SY_Fq(ac`(hIKd<7MRL|lu50nXW55n9Xcr%H%=OU68IxQba14Hl5E0Kn#J`mwQ9K~!Lw=q;Pf`sCL0ql5C-*4_5itan~IX}_D6+LdMRS>~V9IxbS99?lbr&B;>j{`80#s@Urm%4SfYdE`#T3d)zd~f&MrDn;Jbd<Btx}z`K#((suDtR>z(=k?6<s<_r=*rj&x8WjeCAbDGr*VkPEWmfWn~WKSN~{g#P~$Xk&|km>v8nu80et+sFefmfMPrigPnQa?toylk4uj8z;@tPk4eT;9;6AE<q17B+$u1T+w_MRa9ZcvvbTE3DFBPErD{Lnm=ltE6LMf*wG{G~W4{02V=yG1R)<z~KYm_~3l?rFCz3(?|>IjXpt130FKM7X(sUTUP&_Q4kXItH(hh`UPIonCX?A~r9@Pf|#Z*eJhx^vS)lw@Ksqj%(W1LR-1yY+9Y#-t0WBVh-x6U4Z(n(+jG`?*9B(nmMsiqyVD0S`vhoOP-S&v$W4$CzJ;0poH489xLyr6n=%;9kcsQ-x2VOdK65OpPU~1y~D2HCkE(L9Ojl=lj8fb2ihr%tK(Hxz`stFHQ-JBKv?uBoRS?tGQww>_6o`O`l9Jk!M8=GFCHFK^8iX!cM#zR=txxCc|@HkhClFkreLFizJqwbT0UfMve#N{;qf~XPMyfI1}{&7BDm2wsYT<+X%$#3#cA2_1B@s4zxZUk}G~HuhQd-erF=}_|;Va!p8zuxE-S`+qOr<k*23PNLeR^5KRy+g5`V*-y%_&cFN9mo1y)3G1xLht{&S?p?k(iOlTfD7(cvN`p~~R>wv?z1Z(_57CyIt(4}qjDD1TarAjey6Ec8bUa_eG;X{Ru8{+i^r<Xe8F|4ZYW9zr>Vm$OOj%k9zJSSn;XqmRw^y_^42}uGXKQBv7<Q^#r0heYuY1gHK>cUuhxD{Sa=h=b;@c~dHhmMr20t<#2f{82(21+U`EXSlxj9$SUqdei=@Q$c2rktIO1PCea1BP+dKbgu~0*m#MMDGk;)&Rjl*@EuZ&?qfTW}a*axanXLbQ@lXd!xJoj2R$)?PBmw1%0dvswP}JTqzCL9bdl)0fjUbXRw$=q0_&Bfgqso1A~2dz!K@ptR_CQZyr$$Fx?nn4qvkKF13_NA%$b6Dqc1=RrJK=2D1YHW%hh4@<tO>aS%v~#oQ>p#$ybfF$NJXGJ~qy_&L>DMSoY0Jye@_^i`TXnMx%n_>-7?aJ#@di<*G}x%<FA{@w~G*m#~(gd?8%qKm=N>&q6B+QFyIOnelJLHj5S4Mf?>19|&oyAT)J7y@nPMZ9?9a)nV<iE7e3*m+y_Qf5T8f-Q+EMv)}SfR3syMbdWIPT#sTZGpIp=nIvYlKt-}ku{I8Bk_YrhT*aokNhz;z;cArq$Gq<?9KsmiY%)5eJ1auoeLhfTzWa-l4nUxR=Yb90tT1HWtvG^f?3OHAD&ub^9iay*wzR8PZlNBDIg#(+6Q4Y1fkLUSa%5L-TKn(T;)Qw8ph+!vtq-EkxfKIDrk)^%IH?x3_i(Fc8Usj5eaWcv@6b5YnVKw-w!H&WB!+8aucezPnkVG9Ohj_fKfD)_40xiBy`Up7zf@ZqmHsqKvuV@5ed)=wUQvhm)PUL9avCvd0i}66s5-xXX1+kt_^z1UB9}67axw*0ZQkIGwFyGA?LmVz2So&K|+Bac-51O=Ex*WJk-Xw-x(-z=XK)Fhh-vX&gyC67?<nCQrBKa5G<!IC=x^UGh3vsHD2xB%Sn{-NDAu5&N+Xik>d6^Q{zN03d$0aPcJqU3_|dVpE=JHel40<g8i%D$6Zu1H4XT^LKB=9_#C#L*+P%r3L#G9`{=Wxw}!Egb{EOrZok|k-2#p!2|;hD45@WHt5C7pnF>u>6=ebjWt=$JesnjwLpTK?sDLhS)doN(n~2J7>C4+DIUauo&FM-F*kYyHXh2FFmOfK)IK{ivXk|#dV29<WwBP%tZg!}oqle+>bvR`meIRbOBYg<x*2+=X!hf-UxuZ7dNPxogB0R(qD5sl%5vafk>4wm2U|eq#_6`Vv20AprgG2hXd98=~_b7xa<AtJmyUo2A>olY%8ASe@&nA!2M0TiBvT$H7A57I|=AAY7c$$$ES#o_LgX5mQY-1;Ep2~le5Z{o6sq9N7vGB6%;Z;<lA_69TLNI7|7OSn|NIc*>YqQuP08GK%1Hs5Wqm7sjkrQndwL3(0Rw8swPv8%i6z7hOh$({h_1d7>u&de{n{aB2GqPh(K-zZZ)cJq|ZM#cIh}gB31r@IxJ&KlO95pld`S6;X!p@_o6n&=JV!{hEw9mDEp-~2zlcF10-m*QQJlWj|k?9sjc2hiM0VL2Itc9cQ9rVcz6bSfC0UgI(G478dmxE39p=KOKR;-1TV*TjbicK`!5*2CBle8mV8Bv0pd{~Lo(FV~0125~&ajQz>hKtdHntMU803kZiYa3-6dxB<^ubD<y94Dtdu#X7zs#-d3UQBe2sB@$a7@alkvETPcqF0IFGoL?uaAc|Sbic$~`>e@&-j!jG!rakT9#d{?+#cnV^xda0WCum6KWIWd&kE7-%;6G+=aQq*(2UV=@w<rUp}S|$v$l7urhAtTkIaU_^kwS}2L_#PPo9k>#aeEdPx755C#VXqYB<!sf4$u2rNk6ic?Gi-s@H=N?8;B?!)emz9EvPy`)TTA3<(Ft9_$Uv<QnjPm<q<P@4(~n;rxyhef)VG9`Ra(X@E+6IkTPsDq$O9sBLv^k%$PT&Sm?PfI8>G7fF!L-`kx8Btc&ecG-IJ{+eoes@PhQA;^ymlccD**~w3>z*=%~mum<gueU17{j?$DTy2<=Y)RPdN(1;aX_rV<F^pxPDJ7J`K1rZ@OEuw*X+(VkouRcTYpB?o+QTF?__Q4)G~NYuGe$?J#kjQYVsPvBDVa$eZ4nn#ZJTL*R!T^Fm`44b3>daZSGVD0KO<$qY;-VOB=ZZ<XQclPrIp>V!eY>wLM+RA-+eHHh@6P@D5xf-02;&lP5M^``LSoo9nY!XhUj61PbYO*Q3&f{RqRJ<i1sh{o8R)3#{c83UVfqzZfyxN1y42wnQ7`y;$Q1MM>Gp7G)PFuJEXbKv_-vhR7+tiQs91uxot2W%t|3KxfEmE=ZF+)W#nVNs8*WGp>j6+;Ex_4_S<e7(8LTF&cl@C;gmDxSq3RT$4Z!8Bg7~t*Z+Wj4-^+nBp5WH+AaPEaroN@DTmM`PUbo}!Z?zWj6}}!MDi3#l<Jgl(5WtnE5JpaH8k3{fU-*|;WU^jg`IFwioArV3T!<Lrz~4$ygrN17&br41WN1EcU<mm2^*?7jg<x(xYoGXR_v#^+=3h#x}<&K+ta!5LDhjZmF%=-hR1Ur(6ErM)Hw{)S?i$@g_!~uJP22c7Yp;=Vh#<tI05*0vU#eYjEaASvg{#N`Q(P>L+Wr(^>IB{^cnc>D06?j8u%w=CN~y5spvjtx(5&$2Fi1gyc}xITs*yFG2|=2o=J+MURg~`C8|a@oy|GTWTxjv2?`ska_%7~(%G%0cfYx^#~yNdMNWlIG_NXKT1byqw<Qr1K&ZZ+6EJ6YVN%9E`LH;mojB7Bm`Q{kxo(p|lDi!)N$DUy&J$v&ZZaWO_hoXP`=Hdn&G-$Iy9mHd?PxH}j^p)@YX_cB&2}CL0S8d%Hr~8I18!sa0sju%yS0hV#-Nv9iRxZJzyoY%7}Mv6feA5o3%cd@(C2ayY%vu_Pvb+Ok0VPhC<M<?S0Z~c2%j9x(Ho1f4=TYtUpg=juh3w1HbbUR(k_A$hP{-n_6*T48&4;e%qHEtNnS$C4j&Lk^?HU`x10I9Tm9GLcu>GRS}VMZ2vLt!n;o2>@E#QrvKlp0eIcs9Qe|wkW*;=45kObyMX@jnS9&^YfTucJ*sebpOM6#9D#h8ruPQ|i9WE;P4xL7Ye^q(EfxkpvZDs*-geTZ0kW54#nrN2WW;f18?D7VFF^SW~Ix>L;rZ~s%&aHVgPE1gaeKw+M(3=7RZ<yY*EjtPqQp4RZHW!{*EXf^5FUyOcR8w4g@>?(alI3O&hw9kiT*Yx+o;VnF_p`)gnQeVxt?G#|8z-{rOFFbp+m9D)F|y;Pq{%0rhQ5J@(X3Rst3(w%M8Fzj%%Qn1*hs`Okz&NS+lu+)Vh;-eZm&SabHfqa=e&s5h21w(cMrEA2_tD+K|~7ld6-}Ag|Q(U`&Zx9?=^Z}5?qKBJ!Ry8fNc3}ba44N<lKA%gSwgo!dI^wevteUlvm)Np{pSmYDPq~R{<%*mV6$7`M$Z+2>on=(TnlAr;k4*T0K8pN;y&jB-+QdU1+=uaJ}1a>1j58TUWH6-?pq#1#o7dyaLrfY&wJudZ+%A@V=bfou51|d^d$pTtNQTZ>iBp)ztb2a6yWY(M{Yx3WJbr;=MYxPyR+yjsJE1hFV{I!+M1e>YZTuE^fXb3#xmva3$s6&#!j2!&X+l8vbBu@THH2vG6vyrcrI}<8n8iPonNvZ|e^O0;))rCH-8mCsf$F9wi~CbPA@e_o^(o`)1xQGj^N|6UT^?zys%=|35q8`lU>^PVqzxJ#>+9?GJki&X4d<Rjttxn)93VmeD0<Y-;YMqPIJj-la#`v>}^l$8IB7hfhq%c`uQ_tbt1WO7YsTzN1X|-+DNVol)qnb_b$=x;}84-06FWp)Oi;G5aP%%ThDzqYkHI!$i$wO1qS#FJ&G&FM@`O)3Xk(Z$09$_NkHk1YKcPz7$@qO2iGt<PaCdQLh9L0g*(S80i564Timt`L|O1yz0*38jjPc01@0-8o}753%uoFL0S#Ae1VS#!z8b!Igr<Z5j<j8SZOO|*V--)&5#0$xl+x>qGLn>Tq1-m4^rgFfWk|5Rp853>;N?jj;&eFls6FPve1O!=%zrR=cJu0Vs!;)@`+JA#~MOhu@z)LCgYiLU&xTg55c)f_z6tW-g$=zNNx-~dLQx#1ul-Kx{X&s*NPc)MFft48o~C)1pQU>dTO?z*^GZWxA<1`N$X=yy7f!BV&W0&xZcVE{4sQKJvfN7q`~F*9j@$w?EOH18#$^F3w7$D$BMGF0SmKUt27k;B98~`cFdT9akt}bsylx~)1k#7mip`4<VTEg$JMRED@9qb%fd4XE)zdUs>(y(oTN$4F)eTR5r59X8*RsW4(!u8h>V{QwlQw?D0B2GpX%6xeV?e$Lx^&F@f>wk>&bU$VjRM>WO?nR4F+M+ro_RvwhDHtuXJabc@1>rS4v9b0$P$(r8fx!NCxowY#X+lZSy{u)Jy{)T+)_UISt1EN6J|$4;h6+gQFU6W{BYB;i>uV>~3ssjl6@fX?<hU$}jaV{`wT~tY-m0eEP>Y?_~?`9T@CQ)fj4n1%iuo{KLjUAU=h)kXVGAV%AGFgbnHg4$93Y<?tjL!)S-~=xk<v$$4gbfT3mf6*A|Y4bN4~6gLNW*N-anz)Aawz=uHD9U)uWN_7&K1$MAVc_F1Qr<*Ewau;G$lnfwrewK&P2KRKI#q@sIQvT;z@bCYMCJin->*7LqE;acNn5@I(Z+dF8?cHgjC#r_cX93zCifV2Kc3F<s3AkniyTov8d;94yfTI7E$v@vp@HG`jVvpoAF%kpdR*_5&0B|@({2vC(>2CKB@JA|vBSZj2KUS!PP1tn&n^2fb0tB-^lYu|b7X|_WbR}Tok_`ZcZ>i8JN}SC!?)`Q#nb;hP0LJT<QZPaxV&t%GLDjW2EmG!1Vg;TVKm}#Caw<72=1hBF<E<Quv{F!bM~E{<O1kYD9g%q68g<+-+YU7jaDzLXwPxO{Py(*e1BI9=B<C3kO2OMr4qpuZ+rYhZuxanFK{Uuxp>cSiHdyO$j-o;XB$Z6&W)X+kCi{irm3EvcJm+7BW9wI8#rCX32*A+EO}{!&yX=6wY11D%J7-JnI6pnzir=Huu^`fCi=jfil-NL`u3=YM-1lMldZh1<dhT-LuN*|+WM+W9p`Po_X`zP`s5~~Ei7o!%G~@KX(|8>K^^7rs^k{^frtp_bSZsz(?km(Z=u4c?;@v+=AwEAwd+u6BI_U{0rEiT~ZQ?|5XFUspnCc<N1_@}!2Z6@4eU&coh%Vy@J!ZFl!eXG_?Bq8C0*9R4EAk<IfRzlwY@vY={P&Ma&^Kyk1q*Y@x;+G}=f;c-qB@thnnQ|Vn9ZW5tg<F85-3!D9TOGG7POw?yo`E~;)^cpzkUu5$gp!~bWaOf0+tb{<3)rGp<A@u5DT}4$u=XL2o7~y1qY9x#!y-Ar$lFG8Vza<(|o##Ds7kVvs!m(((8sc6O%2m(0wkI=ueAWv(z+n@@?Jk;VhD!%)<puc<=a-0@szsXq(x-(sqFwa&<smw{uO$eWq|$qK!LD!smndPL3`r4S>FS)&3{aXT%d}0>W%nNL-;(D50)FF`0D55EGzOCh6>x_2d!wYgwf%3(+Yp^7!qdWou%<u5j>@C=7s-Q?Q%z8kIy{Q0}#Uc&1<3FChFYfuRnwAJpHkP*qYr<Cp8__(j(%HoqnGMXxm1iG=@yW*y1H3aOcT28vC>x}G7zj@qALRkaV$jGe5yE<8;aQM1~TK=9!gQsptmni^m4i|3qg<k9AWAg+$wBnVCfrnyhgh)%i?7GSyiMjS1X(~+IfrjPnA3d8`S?}fGb-o+9bR&n2J2i+0u@V&%|HGBWT)KM_E4@}-tZw(s8SB%1CtvWW&=NVn`%WiKAHLqE}kB@DGRq<OKxOil;ST@fJXdsu-{#@cH=6l(TwP_gT%kZvm(?!#sHQs0M4W3u7iYgLpgJF_2m(kUK`Y}2^gxj-vW&?e~UC}Ypv7G>SEW)6MPGjE@<CGRpGBw%1ZAskv5#18tJ*NGRVTPgMw`PNj8kC-}g=2p85XyidxBXm{Jn<clVW4h5<88waz<j5%q-Fp@B1T)Kn}Fr8LYV5)nAk5p<34vCsAD9SS^@oQ_D~Bs*@GG+UZ$)F%2d&mVlWrujau9W!wJ#TT&>wF)65tMch-aLv=e}};b!I_Q0kBm(=v65Y9RAZ#0#}IGDO!y@nc(2Yp6WIJNs1_#uX7TyS-*$6Q{!fcmMjfb~xVrQ!w4U6oc+Eh4t1&5noNQ%*w--X~R#}&@O-pYOQdMjO%ntnrrf@U`r7ZDVgBx<ot*Yk7QbkF}Iu_+O|Bx-c-9ZBFvwpcIn?|Su?F-<d!I$FJvr!he>>gYcQMOE>M`N)9CAz>5@Fd3SPK3cSCKqNv|JKtsTkMwc(bC-ebn>U3rAfFill>^C68hMqhKcn5Ra@jrEdx#ye5oB=sxAv(Vi=PC7vA1illE(w3rEWyQwzvwSe2_>p|@M#>o@AoN85AW#nxpf``aM@9Ch|1T;!ba?7yI_h&{R=Fs;$|cnquryo|@n@J+H(fG$XS67oq3WEWMl~6x4jP#U={b;vnht;B<M&7&1CQ?06^Avk2JS=n8Z_?|VJXqKduo40_S=z5ly0ek>Sf7koictgJFht?3J3I=&8Z!rF{lDm{PBSHvs1T1AOUc2Mr!WdUM<bAXoZ-oPUf0ahp}uXS+b1qB98uH@onSE;r&Mfp!h;g>W1InwjQCnRFc5jW(GX^k6f0hfHeEVl^4#Tg9J8l^bbcQzYEl5iG7N27B;-uPgzx3zA$WAE;^aIf_DgIv#WZy(2UBRw>idR2ovZ<Hia3EbgA$Bm~mwAjhRl>fx!qQQ01i(Go_BUFYZu@dLvxEJn~&NOS2gvJV3cD67uu937mB?1UNWg`~CVL1F9glOX|rNA^-9T5>pQjNkd^wh~~7tYn0<oB^FdYbVKQMd1+oQHTkOi&RR}yNn)=$wjV1ZGyu~VymlDRr-`cF^JHqGFmv7Sa#bb>*6*;KN=U8AJgkn3n-<$WsKWZ8+cs^6X3BB_thkx{@mP61w8-f7Pf2nNiD7w~fNadQ7}0-kS8gQ<>}QmS=i5Mzh68G2-F@({_Eg3)u2oXv6gw=BqncZG^_Lv~_X^jLsf~undZM7$8FyELt%1+<dyu-9RHB!dXLI68z|((bG7z;hb0=Ih*gT+PWbmKT@KeWn@&HPZSkg!bpEu!&G~(_EtZ|rMcZKCzyh!qQo#1>TSr?r_F!P{p7v`1Ji4dxKBCd)_Vk05@MIrG)A0WXN^@xnObvltA5|;Uwy8Em{W>m0)8j68w0jZ9ld$IV^qE&F|6y-crdHL4z|I%9ZQb;&ANTbdFWVlCqF{=zt+ptVuLWANRZzWs$zN~3YBNkrHLsY7>Imq@AM^v2}t#jOJAzHc-cQ#82<@v)kn2x{CXWm`6>0eIo=xdBvvb=bjfD9U=rl@J@Q3$^N!txcvG$mj8PRSe)ukrXdIsqHtM%`bHF%G?8$PXp$Mc>6J14GQO4Ddx`T+>!j&kc+Pz6bz@+!L_r^k+<F5Gu2za)LrronBS?(qCks(F*1H!p={0MtCf7koCd8z=2$>h%X7t!Su-7?leiTapWqjWv2M=4sK&(1HZFQ_xMRt$H(%pA(IjUwR>~|+Ap%_Hx{WB>=B2$KGm|g?br>xv8w-NQoz-3jQ!Op^^j8D&Aqx-4#*+OOv>?Mdsc1IqD#9T;Gro%ZLPJobS;}nVb!}HWUPFLvd0>X!E`uA6Hko-#%e=28C_5}TH@3P6gU-=y)8}Rk?Sn+IJ<<_YQPYfJ^GZIe%w2uO(zxPvV&kIJ3(J~#IS|1xiq)tAnBC~ldx+_Rb<JC&E^jP&<bMlfAsT`nP9>sZi&i|$2TH3yM)>)1JQ0#nB;huT;DOdiG^jHUYDC@ea|e#g==1uK#41uEcFBJT`dpI%o)LCJZ-Z)@!UW#_@^N@jEY%^C_qJ60L@Hbu3P<uf@`Z$dM;V+BkW}&QKU{=LZ}8)hja)X>E!Uf+mY(KVf)@;Bm!S%T3x?I?$WW%PtRJl89hB?FzTtVTQpn-CeW$#U{!y6Va$C*x}hB?_nUf<#@X+vtqwl6-LdM;1hOXK2871XFvT6`z`vsic%uQrxHId!=^ZfsF`-yx|G(T#1SQK<g-H+tOcIj!#YG|&kHRDVYAxGvSb@$d4{B&6J09T!c}Y(<XY7y?Ts_w}2LoYk*b^@L2_1`_^_z--#iXnbgm^>Sb#sa$$u93AiDiIKTPx`EnG!nDN$J@#8`o6-L~Uq!-_um6A;o_(_!}=w3hfwS>xyvacFQzis`ZvNvp0YjKCxJsss>%c8)3%Hc?_<JDq7y>667$#KEK>Pq2*6T%4lV<k_(<j;5|dH*{)TdKo~+KG|k)K>k8h;hv_Ki#Rjess>Zqq2BtkI5QZ8dS|_Fazt3Mg$o&&g!<Xf;e$RBPk9K)KKy+?wZZp9~jY`;L{}3Ph66L7x9U#C_R?uXIXH&OUkfscp?mY;IC>d^I5Wd1S8NC6~O$G4!Fi{iGy5l`l^UKjmWHxh1n{LwZuh^C>M0w<yql+OirG-#*Pyh5X7c%A4?&nP-yimVUYx`5jQ1w$RM2&!q5E-(=TKp}}MFN?eE4C1|sm<EVxULY4e~((LK8idNx~!##v?_wnTN&99etR*=1tW1eG#p|5`O!Z!Iuh;Ut0?8YB_Lful<sm2FFB*6(!B6I(5J2E_4<sF&BurBEb@nW-2ekek%x5PRM-JpJaQfmWb4%JNx;C=)6_!gv7d&CS$BTmgJeq^7y3Wh8K2PR(y!v1@K3_PVCjm%{X@P8t6HHUMNC(<iwS}^zWK4KNhMZ4w@Ct^tWrgiQ=&(y2@K$izmiSCmI6qIb^%edbs)R}*r~VGq*;0a4YtpClkp1zIr(s3b8xCD4pOFYNh}ysdx1?iaw)Zy;N1s*yf_7l7v?uLLhrHL5QQ5-w-xG#<i#4ol2vus>{CGt#~a53oxxx5B3YFE(#T(m`ooUKk3_Rv61%)V*fYK6)^t}pAI+hcyEk}Kw7>-CccmgULL{tA9TB>)ElUufQzw0uIRLf1CvZ5wx&ms$Yo(s|c2--`E0f(2n{bFMJ<{h;Fb<|7aRHN7Ew<6XYz1=#ez?_e@>P$o!B?h9$f?Ka_q!9ReBZK{Xie5WPuGNxDVB2YOe8k}sABaw`jU)ccvsXFanr^1-DlMqj%Bc&$~aDq>U1YAK0DHy%6Rjghuor~egQm|hyPni=0hg|)0O#ks>I?Qe?u}MmE}wj<XgDqydjdEmIx7oIf-kT+tgGfim6G5zu?R@sy6BW0_%BWkx7sUE416A^pd^e$Sn*?Qv5m!(k?Y|%?@33at+|51&_LM6?ST#O&Db4(X_*Tzd(Wq_wrF=LlXj;UJe#uP2slS2dc3@@HZqEOMYDo;J5_|wQU&Q6w^AE*l3><vv~*9ZDNjSkP;sRNphlqZD|ovV4MP}^9pR5(3jUNx68)*E-njF9!NY$KE7qmluuZm=g2iNeBq4eT{A{UN-BSo%3?_M+m<Lrvw*TaIOOgykLX3MANM?od+$him&*=p^KPMOK$Zq8h^5K5KJ?ZFa3j>3kSFX^zkIxd0%PUFzNtl`{sS>#<B1(kIfuU0++YR)fHZR%h!5l<PiXC*L@2I&%ddL;ICXoJ>uEYSYjRurFB`6>Dkuoy)C{IhuU0+5kzj&ev24qbm!>F*VtMGa-3Ld~Va&EkXqPX;%<%|0aruAb#ds1%`T_SzpY!4g?S(D$cAF~6kyuXT=fcmaYXc54qH%(U7_yR|YZVHmgVBErn^cSu)|^Cq5e9d5r$v||WP=F^xW|)^bZo*77r#OAACC8Yw}SP{r~$doxpWO{xvFoOxtj7?LX)8HbG`o;Io2b}^}L#)L@4KTrklDOw}F*u&6Or^&Qxx!>RDWQDBt5?C_j;MUr7D|B(+E^I)de}ookykE2zT9Bden+d>!2xqMN_{Ot{I!Z^oc>s47x6ofeDD1%JSd97VI-<%jU?e4TZ7$B_`#<Y!0!%avUPn#faH@UVo)wV?L80jEZ3cmz#0Lx#^s%A5+UB>{)S*s02XY{2)^oq;AVtH*Iyxw0W5gF(pNJ8r;`2Kb}?W$n16$asQG;OP;9-XFq--_epv&trSEzY8m|kP4F*y62ly(9C;RB9W<uD9aVl`*UN7MnK&3u|+sVR3@lC7jlt)=D#I2_4sZ-xFt!+n@HF-dn~RE)~W%^C~)fx&0si-6VifP=+wtxl{hm=WR2#=LDvj8T$&`QI^>ia)|iB}P8{OpEIUB4s;d<srW{f8K8GJii(PAIx`8B;`J+nD#t2X0&C;HJ9w`RuUPr@q;QCjLwUjb5QXs<sVI!nHSU%?pyIYJuSngSPAmVLJC5Np(1lh{Hn<jtAXqv2bfvqW)`9CV)pfY(?YS}OlnRx}<{0@!<?v-FSLcf48=|wk@c1!=mo~A3A;XR26Na%)E+@y^Ui5s$oV;+mz0*EFS1{=eb2pn+*Hdk6B9=<Yv$TS&(_T1fcP^HT!N6ea7^#Rc^C+oD||6{lnawZ4>0%1{^q9&9(McDK;8=DiZ@35&hNY#Q~R;R;n*%X(-Le$(62-@X1D>=ydgXpdPib$0-%+6v!Fsb3=f~n7QnRWi<x}0NuPPUd3Qpzo7h^vK4+zV)$)D9(UMmy?ii8###xtT_2xpud&vFi|9tZHkcP|T70>OI1EZV+IaBIrch`#62aw;ya5ZKEpQ1uxDw`2UH}Wh%3eP9=rWtEV{;E5nX9M|1Nbf=uV$VK?3ZyZYRh25KzGEklT-H2f?t3@b-E<#J4Yd_Y?!e1lt+dkDvSEljw-9;Y*|gW`BVs~Vs$uEfTh)dmj&tpLFF&0)aTXR;4RXfFyb6^_DmLrXB(Z4Tuxvx)GaZ75<l^5H)qfXbLPuH{vLMHap*A6?~&Zj6c&!5Oqu#|0(O*>6M~<yt`}<&)CO*F($D<$%`#1s|Ya5)I`}`BN~{`*IZ|?d31yGg=h-PT^)v6DrCG=2H_WO-A&wmKPR{5?0T>*c!Q9WPj)-F;8KRkrj^=6hKU3ku%o@^9O>%j9^hZBq}a+pnOFlc*F^e!e=d^ihwV)TS8luR0BG|>uJnwhMNHmVw0Iru`0+H<65x$*K7BeMiGZUq3CSes2a??Ul!$+?Z*&dxAolsg%yvYe)@~wDSAYDy-x==Qg|NekJ8M-rGj{$6*1~9@dW`&t;iIVM=CD)+f?YAszMVxrM}$$Ztam`CTqozdhGjyOui&_9L%dd<B8fH99aU_p}ka`>-cJM6R*=ap3<_ME^Xs9u$JyhjjKta*-M^M$~RK)O~>}ABjnija|V8py}=Fbm0Q=Z&Hz5)+LMDL#KcQ;z8?*jrx@DzEVDGNnJ9(wqc1>kL?ANjDo=;|DiL!JN?EIxUdeQsvSD`}UG}B@TK-7bEVgM3h=G;8z>)b0wUa6u>}hvaDqrlL>CoVp$K{vzl`-`LS2Npb@5JD^bjQYpBcayQMm#XPc)Ah>oXDB>hS=JQkbsA)E2CF{h66((M_hY;*Nbca+L#rb>tg);chTP$K%`7oa71IgEzt;OxpK8Ex|RdWu~a%tpab+fc|dhKo@xQCNGrXCzASc{&`s3{m5)_QrdY1PzzEx9e?x8x(rF|hndSJwB*%I)N3K!UC#+V)c!hq~2~%ofmtOQ(%kpef9}<(D^o`x*EX}hfjmJ%fCVE#7%ZowMgN|7(jiJiHU}&7L&xzT#6*>~NlGuRhIiiHxXf^S~^Y^P)_rfOqC^2B)DWbzLN(zH8#7ma-VdbCNk?VGqq-(OXBEGhpqd2*V^ZD~wVWF9(ipy{TIBt_`mGFZ>$epmRDYd8*axf`cnB{R}xQ5p&@0;BFhzE2?Yn2qHPki=oaNMGY{jR|MDB!%G#uvwi=*FaC)(e$xgi=D@JB0m5WRj>u1OrKC|9~sP$|DS5!7T0AV|RsaZRtvW_k%ZQa$X)IWOMkdRv2NUPLxIRU?x&mK&sckvAM%|xYlnF!_pc5WbGdI45N@J?4}$8hz=mIs>B6VWM8yZ_DEnQn+hQTlzal3xZ^IyOg74$W^zRTOY5R>6ITrb&M*wa1<d=mN^$MN;3hugpLB=9bp&BXz6XNQ1BH6U5*?s%XPZHZ@oan2(E@w*8Ts#|@Ce}&C)#tzGzY8DmV9%@ZjGK$Vl;B6LAcI4rit#JsBqm_nnMbHK(*TKUf(C1+;gnFM3Rx$Jy1CemFO0Gzrvh*1@<crODZz!16O+vijh4^0FEw!5zo7BZD9MTTS-@JB&Lj|7J=dhckOg-3Ksme50~*v{BM*?<C*DtGWKAPc-y;C>0EJ~IdMC`y56~Z?=<lYQ+AN;KCEgfsHN47e`&QzufpVmWMops8#lPR&nvRJBe2@gm|8Etvd37>x{;B%=)lz~zyc!>4P#!aUn&qrvep6<8~PG_c7O`Q#h%umt8OpfX<y{zPZBb5SxfXB63F0bB1Eo7UuA39N_$*$!tt<G`S>s+5I%1Gm)W$c*K>mlMY4D4?m0l<lEFFkAZj(TrNG9o6?Q#aO=1lBrT0maiZpX`Xe*4apK?d{>h8_vV9Yz`YEh8O%#vc}w1(nQ&b8WPloFhyxBybom2Y^TcSMXFbff0nhjsanpqD(&{`<kzaRPc>Y+J&@FhMtt=bG5*p?&bf;DBhuAJ3Mw*O)u&>xLBDWA1yg*O86v9U8^=IEHThvvU%>?(csS(C)kNZ&UPHkwFIBWMA6>9%7tN-Y}=O(VFG@ZmsAVd6g6lvMEF0Ib3fsJ4%^w)BHW9HEM~Do3OTh5Jao?6|b{L_ck}Evi~-go(8pP*5g{T@imS|g^qF#t%pY!DHf0j{|c=XcbW^#5N~zb@#rS3!ef=X5!ZDTiVvIvWd~B_NaKz+7wBxrIL}RAIdOl(y%ICy9dq0@ST@Wyyxumyqwzvs7$uH&t`$8C3X$m2In8qU00Azp{^F>bz&E})(rp{dh5G*G)3L9lMi?^0x_#GzgUS;MDt1|Kz)RgZ!e9*E+3(Oq;QRYeEgK^e2rg4NjKCx@h;+ND#9GPr(tN;^N8Xl59Pqx(>A?+Iq~$xS+?X-eFTGcdnR37tZbh5nz|Mno+)D5#2WAZx7$rsnrcKTgS(+`$?hK?F=gk4#LGPbenl_*E95p1&AHe`EG)W?U7I{9OOmGKGK#ux=U{^0JwsSrSwzwnh6a`i#@!qo&2wEn`b>XH7;M;YGUR02JR!;OTTFuE8>}b;OUN03x^6z9Tw~O(qShw=vso<%ykk0|aI&MLwZxqi9-xW_!-XBYCI(ctVUMiB*4sLVHDSs(P@qp-B-^zSXP!d0C(c1aUS6wyfrsDrYKtQP9c_N!TTgT~d;(L(%k>*3L51CoDiN_$unfYb)@o@%L$mdHhJrFjHW=MR?=np^YfPRyE(@xFnL1kGHWb1}dq{)$%nOCThkmIix_l5VK3)5V6oIr`j#USq)C(+v4ZVnbMh_gl02=%oGa4Cq0(3D48eF&+#y8WKCVuMH}4S4cDEFO&dQ1J66dqXPtY@|jmFSjK61E<v13AP*)5R4&P0gv0DtZGGn>$B8s3R){jNVW3|a+1lD?sQ62WVHufF4ekk4|S8AmNMjIEE}B_8Zb0Tlm6iA<g`>bz$C0#K?2sj7@J{9!mg3*@{7y2ZhES1dFo<f&gWl5jnUC&bfZSqF=P3j2Rr)*vHQU>HmbuZEXykKkh9q_`%~c~>^cpUtQuui=#enUL%9Ypj29AjnK$2RH!au4SgJeN|3Y}u42MV^gIV~2XeTcqyKEw($(Kl7gJm7|JQRp#fGJp*?s1?EAyG{AA)^}8h6m;@rxZN8ym}C(L@=+xCHHqP{Q!pO+vn*rDE3>vrHY!pEx9GP%7mAicZFkhyYfb+6C{TvrDfw;(6Gk36!R~ULcB^tVUD??Dox2fu&*!ePkCVLJwmsUd`S5@q#!>^nMBL$(JcVLt=NZ!G(pt{s+y^6zmj0TL}3$Sx;-VJmd$Z@(6G)%!52kZEc^M&r*1weRIcfO?2&cm>^*J~rKD8k6C<;L`aK$Qnv!VmgzJ^<yhofRz~e|c*BFW`_dTa`qz>j#=--F=|I{PM>MMgJVYDTXfk@7b^gU;=Kj)X^#0|8?KxZ@*5(}V|IhRCIw9%6P^|DXBlO8Cx|6QKIK)m)Y0Wub!y;9=XFPP|yY+-yB#f{Vsn`Lx7L@OwVt;i5GgoH%#;$TBdB6xsnY537EtN7-nR`3H`R*Ty~@)1k3WhvJ4lWp}4L<1vD{6TUh(v|`+F7$a4i<7a7$<~D<Za+AyyIa!4&@KH#6D|aRzuLZ!HV5kyKxwM>Q`pX51Dqu4LDVP3nxy|%eG8~2EQ^?9i+Twuoe71k2>{-wPH>a)M|9+(uAy9If<{kOO_0PJCZUo@|56HTX^y~5FeNcS-8c5^Knr2S;^F*Wk~ZEg;;i=8h-O1Du^0Axic8%0U{C&pp&iknFyhvyQzgL!ik&RMP_DrrSTeR6Ohg3nd5{&am363Kfu93oPxtiRd%fht*Fa=x$`Vp7wpqeZb9`W(1=o{amII!kAj=FShxSEgn403D2`N9W01<}W1{lsQSWV^UlYwrQ>s<O@eo|U+S<%d!1s|%Qk1lh?#F?+jwPN>y4v4gjUVYQl3BJ4aJsJAI{on(llsan!9^Zg_?Ane9@S!+d^iVfFAUz@ZN~Ktm2r4terTEkcAO$Feapqpp!HDDNEj8F#M$2Y$IKIFSw+9nRWgA^=13+<*1lji`Y=&x^hhk@gNSv?>HG*^k{zF;g;Ti4?>=)P+ty<ml>gmAA7#xAa6_V1mF-}px9h;<^P`6KEJIkf9<N^6%S%Xl!VJ(1KA6idGP*7Vzx;AAGq&F3du_121d*y!+)$avN3K+BJrviokqJP8q-L&mN$*Hr>UzLI?)W~}N^-%<19fd}Od<*;&7wJrD)bdE7P2^1Cudj9goBvi|28m_47_5e_i*H^&8vFxzZrEmGB7A)|)hsaC)3FDY@dA+nOgfWvOFa0Cj`CEI6T5xW-#_?^jAEvYJ+eK(m|81{o4#Qu$-;=EYV->fx9taIAtDKx^xU#B`jsAFnq<hhYbw~@QnI37m@Y-3j<$kU^zj+MpJ$^(z-z@l=0v_xbj_rTY-@f2QAL~QD{7_ns4n&b4XJuHaP{i3hKo=1!d~=P3808E4Aq1~k|*NpucZ0nnz!O&|38`(pAuLq;>e>9GI3^)A5!l|T8oQc>bk)bddzdrv`S}GC4y;wL)Q7JV_8U9w=aXEjFDTEE(m&^;spjyBQEfD`A=FR_Sn?NN4?K$#J%NFq99x)VvV$>pncSrIv~cbDYr3N@hhODMEqDBnChLm)Yx;Gl10?4izUD(Hs3=HLXD)zt7Iif#lk3BlTI<(#g}@%(+ai<K`Dm8O}Rs*f`d;fjAbX*%~M5;i41sJN6RwDY$=$FKEZ33Wo;O1so+<PeJR~~+9MMtL2qGtk&9)VT!qoqpi$~4+8O}_ULjHZYPWSML6paRn$F)D0511^=~Orr-21<bs9+x8PeDZ>gY<RVw*YJ2=dr-^TE~1S1o2HCPZ)nYhn+U=p<+0Q3W+G|Bq)h*?SWYpW<o8V7K6~8m4$TgXM}f_!dcH!R~>RAT+BNHb}LWj{#a^}u{pT~asztw^%iGDW3f|V_@)d-&IjdREH<T6uKo*?Z#yv>8n9ebk{)oIL5UKPU~RrHQeIJbsc_L|Oe0r_;h@`;v{Y049^r4;Qq{LR5?M$FpGeIv$qqX~By(#`Mu)<o2n;lv3|mTlMvon2G#0}&UM6@ugCX`R7+v(pW>G%cdV!^?)7T;!G*6xu0sK5VwXtg3*08TJ&95~Ob5<{pFp5WC1}VxM>S<#{P0RKZ2cG5VXD-exj;+)tfY}r;1k!(*W%qsYM1bX6;&NI8G6Fj?f1wO=haAV#1~;fevlxg(UA90*VbB*oW1!{2K0|!y=8yQ6Z9pVH2wuit`hb0x@sk`F2Q=B?Wm-LRnr0J(W|*OJ1EOAxEP<h8)g+t=6JluU0ir?^I3S(J2v39Vfwbw0j0#EBWZt#do8ssP;neaMhd9xKHgpy(-HKd?r;#6*c_THx(Uv4aV2}Upoo!EA%(HeKeNc51(UuBl0QNKU6b}Pk91^}*ZU?)cTw0DD(?Y96DZ8>@#}mG4xQnb2#6&FoMaW7?;ss-Ivnsm`_lpWB1e^3jw?SK!%G*c5`3lQ?{a0fY8e~UAuZCPWajTH2+Kdr6@K7IvfT54H9i_tooo#2{vRyZuqSba3waVt;!hy^<(O7Pe3YpFXa@=|oT^vcH{Q+cW{#bC~U0%J{utC8S6k~52Lnit2GQ~Go+2bk#-g8g}Vku&dv^KPk@@j#4Q>q334L$FT1jBClQK9yhp?^TjZnafHBza>RoFKCX6QH(3Yu8dqwkF4TEYa4m=2<Ni5U$GH;nyt`{i!)W0G}G*W<U9$g~Ex4cjBd5L?0X>Id9HZRGu-_f_dP45!?{IZDNPj=lbsQZP({rE?^s_bk?KdKyj65Z9ZS7`A|h?ll{+^ze^w##3SKSV*Qf@m1}cAK^A|W9LJaB8xXgzbY<X^OWVjA*)Ph+t$Q!Xm}BKxYj=jzXqjHKTprkLwYB?arwwZ&p?rV}F4qk$od?bU+^J*SMk?Alj8k5-s%gen6Ef^a*A(|LOK)*b%>0Nfz`o1S21IzE(uF#HOqGJ|-<Fq4=1j<9a%#~u@8dHh%$9~nF4Tm|_Ho~&GD#5+Rzc>@oHrSBCZFndtxQmxsAT>G7bT2C<G<~}@}!1~k$sdQf;iwGH;hMUs!s}!K+5%v7`}-6p05L7T-P6nd%f1%e?(hUlf$SvU<OZW_GK+cXt~2<hx6{-ng}8KFGM}O7=&(j<=4WtP8_@rJ}gnP)~sY3@JOxcG=oWv_%aySYAm!?;%O25Z1fgTak|jE-C_(#Ed}Q?#~iLFW9ZV4=6`H>>V6FB>fSYr#p_}le6x4L%aMY#z~|6P6{-;p`v(Y&p^ZR5?OZ$4?w}n!!eAH}XNy&yuT3`_%X&5zx?3p3W#!2?1woD{$=M~(&)U*E*aym&J{Fb+lfm;tfrs+Kt2OZCi%kXfcxkBc`Ir#})T{zQR3`5!Z>EuXVuRR?zs6z`k%%zog9u0tVZ41JCVVNDXBpTq!N>-U4iqf{+6)yeIv|NSIl+=403iS&gph_7F@(-yD_+B3J}-NI2vq-yA7l6<__|voA&AP%%*>SiH`#>tETaJcSAg=q0<Z$k0<O*?3Sz_P9Ubdjz9xD{V^3zHiIH-wwOQbm8{V_UVZvIq8mcYh?1lII!n;Mx@_Uq_(p^mz1Fc>jsgNm~sAu~6Qm)MyvTK*ePT3>-a2An8Jf6=oZg@dqF}sH&7o9}a#%mWx6TRM@e&;wQBnNU#8tR0mgoFvGl4BvqI*yf*k&&VFBc~UjTwUhdsgC+<*6D0KnaI2ykjMWfNLUz-feRI)XaYn8Llr<g;7FjuM5#=KhtoDCOh%@GgNBevuboFPViR%?26n*Y#>ueOdZ6}!@n998$$da7^W4XzeIS%+2xTVpk@(nrs0$555eJ8Z$bp3sl2HRdTtq@TsE!P>UW5k=qRfR2%y+poz@WhjSRmPK6!u1H0gH>}h*3a7BO?mQL>?YXHRVRkr{P`8UmzeF7!H}{m8c$r4+k_d8X=7%4opop3_>`s_s|#pwB6NDFMkoQp}M#Ad@Zs0`scYLwszQmz1Z}RPt$MLzqRgiKHT(Y_m+y8c&YB*O`GxW@H^cb=Hs&GwQc^5pU<7K?Jms4PSxdib?p46{jC!<vD=~YbL+LbnCXt!pXctsj@jIN?Wv8MI_4odavrw+#=DI8zL<!Ad6$>2&8aQb(+?T((7j)gS+Q+%9_zOK&6fP0E!%NnLr?VGOa1<5b<9r2<UYM*{a5zHM)t(JJM>dWWK2eH%e|?M!UYE`Y``=Sks^w&$*u1qOFiUjt6u9yz9`b+AP6FgATpT3kg+xkos?L1Z;P&bO?&g;;G$t;(||?=4vIx%3Lp~w^c1a}etHx|mhza;fP-l>p=e{y!&Jv4feOg35>0T%7fHCFF~EWc6crQ|i6UK?go=pNcb1D~xBX@`KtV!<N{LEujVC0q2!UuqVJ@WzVdz+`;nIAVxuaTh1ER<zfCz#QLXvIdh=WGxQ0u$Bm3ZCljk)>KR}dLGOjeS&-Q#)Mi<!(9J36A(obr3CWA$O!petAA-IHVM@8*nm=zN661X7GXn65UfC9xeoXf=saYJoX6a$>iIDV?1kx~G|>jS(s8i+s(|M9b|?@0vGW>s=L4FYHUDo-EVrO?<BE-|;(oKpHOsEw!|l13EUAfU_By5*b<n8jiMmBx^NB#_)2}kk{U+_EIWWbrX?Y{jCRDpUL{}Y^+iUVN~G)Ls~ACio!dk5gs?#HaVH{+Hck@lQkx5>)UZJncvNcl4U}@PKL3e8w+D|5yI`EIzCX>U0#RvjY38O8nWB`?0A(+1u5%V$#Vvh1{gS3O>gr&G3Pb=X=)ziTXzaH&*4&d4c%*$zG||KXI!YE-E&alPBebYYp<s+Q6{C}b8DHjqLpinmk-ryx_HtT;j#Lob>c%6vv!%EMc5a=K<R8WPbb@`bJUlcO+4AIy!(A;$+yS7e{GrcGBQ)6Fa<X@P?x%m4SmaF6td(dwzhBV)tc(C(z}m8>eJ4ry>jPCZ}}<FTHb_)gAJd?`gpwOy{*tv^@?96O2^9`4JfLx(W<+-II>XjegD?p(O24E%9(t5*v+#^%&gFA{O4#ymLYOK5eP4jmC(nsAi-cH5ruT%U2f<45CM8<8^$&nHbkO}iwU(f5j25ukVf-F8VLz@hJhH-+9ZG!LL`ca%~^&zc2U!1n+K8>QOF)h!reV6(3)f=7B4R{Ydw6Q?qc?BM-3QA3l@Y+w#&mfn^_8S*LeOx#ORCcm^e7qtdJ=NvjIcMiWGpjh&H>A*QZlX+CEQhTe}K04)pS+^dX<P-KCh>HH;|cZ3%^k$yHIYq>c{fBB%|HMg(+pL=hw#9<G~fCvFG4D{4K}lZY@Y(hy}hAQ_X@Tgf0y1Z0Bq?IbWlwRQLG;o4*8hPmU+j0|7b&AgRL{Zc)xLi0Tg<?8F`KwLajND7cNkU$u~BB?-lSQyP4VW{3khl$dq&-g+d6;bhWno?Tug2~v2x#^4&s%EhG#nqCWtMPF>y$1zABz3!cE1~6TVj7@Z{;+NWJ()>_4YOK=8?8*_?&2^m6gY?=qR7IOr#Q2(r0N%L-rd-z3x%Rmn_T*~I7;_7HO@;~Sn7SI<fM{Y)Ux{!7p+rbCqNoXNFwdu{v4^vMm<gyDgFK|l2g_;T)O<9Tt(&i^x8PgPS2eUgc_7sxoi(vCL*rYwXJs|<Ec<`z{6*R!oP_8SY}@A_>bSZQ7PSgO;v)uQqvKWsrqVr)t1K5T*xf%Z))k8d=*Yc4E(u`k*U)zs^XNbk)jr*XsE~Y!f{loi8|@vlaq-;WsGB}N|F|!JWJMSfmBICOG^97R#ER^1uC~;gv6tve8-Nm&72EMZ8K&mQ42&`ZI)Okf67+eveIUSLqa5fX(x&_SsJrH{^gs}P5LP%3R@&*=~FM=F8i+2zqce!8|f^eJk2Nb<g#OW>pi@=K2bB@-@3Y7Rip3XlVR<1D4+2Ua!hw+<X+D#%xZdj|Ec&4k)7SsVQKhdOTAZq>g1R}IAAnX;#x=#%0zn6MglYO?I`DrVk{(GzoPrP%HQ6-i0TU{6%-fC0}2HLiU*R#V)4Mj!t#JZ0l~szfrAB<2POzWB9SZ+C>BsGBmo*Um?|s*NET864-^X?5b!`EKm~<`M52fwkr06bf`uf3A}w%WQGkU)AyuRSBo+uO0tqT8Dl8f_m<FIo7+6>XiUfcMNkZ{JB1tR|Di-K3({AS9?#QeQqf50{9Zln8#=my?!mZD_?`Yilx@^~5&bO}HtP!d)t6oU&0+I?E5v3HZ<l{=H`^gCi%A``8VUi)k(x_kQ{*?M8f<EcpeyrD+pA8eCY?t<;$#D>ehLJ*<I3J($mGC<okh{bem2c&vfg6OU2|YQ{P|vn|FhZ@S6RrW$keQH}Xwc252<Hut%%g<KoB_T0c`j$Vj%N3Gf|{znh~+I08>fOi6)0dIBlF}__U|f(wei?c{XS=SBKNdZY>NDOnd$$~L941%GX%1C5*+gOyzjZGH#`XQ8lorjlX-h<TW7Xi{0vhmk5aN`uE%xA_Zx}NqxSBwU9H5eWDBiZnD;A_=K4c{y3}0W|Im9ht2rJnO+V`|c^CC2kJ4M}^mC7+IvLjbFVEX(E&1xjyicxg`KZ43P%R>3kBT5QffPUqXaWSYJ|a9k+5kc6vfNFH3Ei;uqw6~JTikwDO2$NoRx3ACXV*txRLQNDdpLW^xR^NUVfd0KZmnxkZSsA4Q`D`G4`}zEk4Zzy8Z$oY_DY#5n6J07?ir6|Z%o#$XV+){O^AvcGOMjje}0M40?X2_?&)`%FfW*m>`~e4Hl}9kzOpLQM0YTntz_zAN<38qeLKyy=c+t|F&9Rt7wtZ8Q~07;=&QG#GrjA!kkUAPeEIlD?iU9Qhiz_V&D>vAYO8NJw|(l|scoC2mEKO*g<Lgc-BsRppC+wvzlNWN+H3vA{l3if=PgZRV>h3i-<NAoHm*?-QR#$&HakQLeoNKuW8}c6^nMKU?jk<j4;i!;g{9Y;%X-?2yQ`i0;DwD~mcKio`22dIUAmAtwdpQo_ql<om=$gCP1fbwzGN1jLx-3JW&s_D=OSnVVt@gN>sN25dby=^y{+i+2A6%P^mHn<H7fuJ1VK>%<3Ioy8k5Py0eLhYPy;#bJLDk>mdj7%vp^*eHB5+{fyAJJfdL301OOlaB^5QhiT$njd=+72YRDrJ3aRx_OsMNB-k1r`O`v1uK38bK;SzQ6?!gX#cj95gIOAS_=fFmlMkv1%c@x-d3_eVTh#sm2MwfWelf2!B7(If_ErG}gnO-=GWn)GWsH6W&tEe65<JEc!t88kiG=yV%yN_AL9O0O{&|YB5SeE9!Rhl*0Ex%kUb)Xg?=(u9ChfXO3qd%B<d5M%!k9S9Dkx{L)mOr%AO(*xv6<}-;-ni(*`1G&dXUOzo!EiS!<ZF|QFiHyz9O4tJmfPF|B3+EUl8C1BC+!u5NV<7Jn1w!gz>m(A3A-1_Awib)?$=s!O~ZzIl*rkYyk-Kl@UfQT(}M15rfpoM*)L8XLYJUB2`GH9KMfeDW#~OY-%WQFub5_)&Q0YD;K!7Wq56FRxAMB=^NFOR`#Q7DUCK}ZOQYC{?z`8{9u>ctK>)w?uJ$P{ez5lCm9Z|w)ll^WLTU(x-^&K6`lyR9@YNl148XHW*UanK<>(yLUa2BL023Yow(sX3kD7;`3CiprNr)5E(~9r>=D7hCd>K&>p@LfdQt$hGKqR9fAK??uAe-4<N-kW{Bg*@<+etg|1|Cu2ttFAl?DBE<t{SWu8vB*S+`ScA(L`Pfoa;<cK~by0Jf6x$wVn{$V_4I9@F6K{bfP5+hjd!tYwQMshLs1cKR7azSEa)D0S2)wGiw$WG9%{Lz+oOh{`fW$T>HVj)L2*dZ{{BEWPS3hmw9OKcfMO8TXAhz{T)u~$r+~C22e~L@nkTU0dxtcQT*&rZ~h5FcQ`KbUraB+Uyt^h0!!3{ftiJTy(9#t;l!0)kuyH54uyCQjCbsOoTQWsIhXJU32#z_PKrOWAbzy5D-xfEnKPZ0|07v20;KtG8^W|PaQQxKC^OAb)!Rk*e837@3TAuNmZp2m0wm#+l{z(jIlb4bTb)Mra=skO753DaQ91{veq`3rolzGQc8HNnek)o#^&2=dbTOJB4pyJt0hm{_#AP^YOHdRvqxDTQjJ~*KtZrw;jb#>D1&Uuusu!R^v9A7!&+bJxj5te1>@jKDg3pT@F|K3_SqVS0>SLs?!2Y!>x3k7pj-cRKE2mLrJ0V61Q&?<TXFyO&;f&Ul*4}L<#uNXx=ob6mL{fOe^jgu2jz_a)tvym;U7lkmBrq5tf|huSEF)I^;{qpG&_^%YNJ@u8!8lPaUzwN;Dw`-39uc}0sb?v!t|RE`FSc*RT`Y3xlmDGGM%|H+Cxa+}ZgA%2TY`O6kn2C+SVR?DmOF`NfBz3t$mEKqnA&Z@;~&a15+o|^&=6fJAEl~%z?t>We;r9tN7wrD9Mp0NoTJbw4n&g+zKC8ci6e-n<V%?!`8$X+p9cCY-1>n=niBDue>#oXf%PLQy%(T7>7k~F=)yDB&-w&jUM=AHsKj-mMG0PG8l2HBs9Yvs3{tUpT2(`*gVcIm#L%VZn>;kP7(VmJ6`f;K-a<pP{%<Aj0MNkowM46QlL`*u<@E(ji6`6Je&(zRDT#q4E;=84isEN1Cv1YYsNp0PvdMA)i0O=yE?TAX7?o$3%+E3-!eVRN=w#rca1G3$xGQ=<jwPh=-{XoVb|)I`H+m5BA}9;wAw(kv2}j=?=1(-{xtjkGZ?aa%LpV~tqFj|-+Y`P#y6~iyM_lnB-?WKDo!%s7i#tsF6x2B!BXxceFUJwK?><2HSF*!|y_tSbZSH76M6Ppv3EKQ3!f)^K<+y4@+)k341r%ZZ=_s{kl_tJ{rDTmH`>)gr8{mxVuAh$%+`?i~CxMz}DO3J{1WsS^7M?aTv$JrI$p-NQ%wrOO9v!{`=z>wQ)^m*Bb&nRmV>2iL=R@;y>#=4_iKcr&ccDQmwpxl=5Rd(Fb^}VJ;~pi8bJ9Gz=L3D&<a$3fS+fazOF%s&vnfD}b`DI_W1aJ{?ZZ6E*i-l(c*s5uk|evT>4#*r;WIFr1h#mTvw9=TCWoMHFnH2y#zRw_p8|&ie`I@ZdFxah6v*jHoRJ@wBTgC+BkfAT6wxG$8ty#v;=2<Zx~_Bsu-2uZso1TMy6?Y|BlWQ^1{jCeK9D5#6#yr0OlM6e;7tXz^ue%o2ihWoHnp>XL4ulc^Rj_Q^O7Ct_FkdON2RBy4pA-Gg0t#~>Ytj1wTvM;x?iOfh^mp}5vNni?0PW&zz8#cG`X!#Z3RB=a7BJO?s%4fn9|2Zq-JWFLdEy!+;lNo4lCn@*)EkfWB5q^dmtnWXso9yix2s(smbsJ&7WHW3;QzeA&rjJMV9>P3EztX#Ld?ZttMv*YC6sZoPrI**xToX0U$xnupXwaY_?x-$0TdsTrkrR78>_xVEiKcT}+EgdY~m$uo4N$BJaZSavRESMzfY=P_b$`c%bGKn>DKjwA}|6T8N(ym2Y4c&&-zuSnb&Aa*~I8#%&se9vN&2zREyT&kYyG;KC>3mxid88Q(#pM%&_wJ#}Z5Xsl*|Rp;Ns(GEW^<HF3Ss9W-a`IhsAknRwSTe`<fWLUsN?jp$sdq1bw>1{>0-g29m1}=YCme{QHhjwU8Wc496Tbc@j2jiP&k(`K%jVYj@r*1yf5KOvDF7#{nd^IJKle9iVpe`!psW$H4SHEKAV!bgM_XMgSiJEfL`e<6m&6C5DFv3mqNfvTIPPT2GN$axE81Pjzs|rhM0+e97js6I?K4`#yX~PZO+r`khNVAI<q?i#P8e9UoQtb~C2gD>h@HI9I+M?J!U9zS8qu50fp^0!ff})3}Pb_{KZ^c6)aHf|=GE#bF#$oV{GOE1XHf=x40&BF?w?*ZB0hrN>UFER(-@sznW>Yy!rxWOdu}gP?e<cTs`g2^+txz&`v9i`IyL@y4wPB$9`cg9+w3EwS2+D57-F&><Mi1d!9^=#)HjnCz2A4PfZ7}Ggu4BOW?vR<52EOS5B6ENqJ%WhoF0WSsoy6%C;?hvu!6k(wYQAMKZ3fO(?B)Wu*2Ky_PuMjo<9{&IIE+pdnO~q%th?+2WO|dsk*smIl9w><L(2j1f|ml<-&wj5_A%Lf`}IvbPt5c=fo8aP|FI#-3Q?T0V}UKQ5z_2$Z$i)SD;~W;F_9tC`w9IfJ`=)$(=>NZc}ByK<`pQ3r2onTUifhR*KP$S^~(t>gO0Z+!z{b5JAypo<+Z+)+ScV;odWy1q7%uSUAnYBjA9IdaVtrFu!}G4;B4_Lwy#WUZs145JV^eDNu2lJ4RWa2QA_7bh0ZH^ieE3;V&WPbWEaTL4#|!Pnz9^H^Iy?<@r2^b>zi9w5)68VC6L|^4&V=Paqcc8V;2i@5Qah^*CRI&ima+S7jU`rSi+WG9W+*#i9mgGfwpw5kQhpOmG)Jfxm8EDPX>fV%)nq3tnl!}Op+Vi?j-fi+zw6QfoAm2>?r1>Qp}?Y`w6G$R>OmMkuXNL2o8Y)^dptWyinxSGt-CJD<pfHg><#29a2RP3ppH+Ii@I)>kW~WybJCaqxe!xQe>NIom2gN-5x}qan_jOPo^naqQlT^`Gxc?=twGQF>Vk&fI?%~Q{KDjM<7E!0;U6~B-a^#={bZ$Lthme&w>Z}ht#|=usp#*03riT{2$5kOg$MBn<_?j&5ep4Y~el0Yp6~HWQsDb?aZk<K1M2zP1h7X_U>f?K%qYK){U{D;6rJxmK7EIVMh$V?>>gzo=JKw7r8ckU&I?LCJKdrpQwqe1Dq~BL@_wuW%S`>>a{8h^ZnArdohE)Nr{jbS*qM5%Ie<tLc3eWpfxYKIxxt0Sma2zT9;?Wz71-Yn6-)8)Da%&YnUb@@$o!GDj;eY6f(q`xPLeW<-w1kfOLldtzm|dMbk<}iq9+mJ*PH#YogBy%JGaO8K%?gFFk(r?m4d!N{yTztbr={c@kOudF3o`S6mc0pL|npQfX>|d5z>BsYJX3{Fu2hFf0Fu3GmrJ^H7BTq5?Q%K`5>MRDQcsYg_17ZXDcUE6MBFfVx4(IhH~4_o<RdloiP3$z(X7J-k=$v8sgWh`z5MLMRrl%lqDe!jy_zlq;HZ2w{kl3Vh<IE;&2wT|$~&I$HCl@jaDx8`9T>=9GF0+$Y=9Xz*l`bQ-NRS7>uDtF=;LD=f7qFtsB*>u56lCRA5)tw!v}Sk_$?#}*lUp3-OFx_a$=NK||+Xf+z$yzYxp?HOjTOPeK?n&@yiC=ou2CrdsV7#^gW|9%Lb(yMG^wh7oI?6dAmB>I<3`GU4C_G-PBI^G{PrZ3}5+Uqm#r)sc3&Sf0SlEtqG1IXWF;Uj(QSd2EkhAl)aC0J%GKeOmG_DB*32RhuU`r6RPYVVX7k_tQq9;$<V`g#wC*j&TUjAz$T&gH$PH)%ro|J);b<wF*^dM#+Cv0>6}rmkW1za-pvty?Dvo%hZ{ii3;eybtxIQ9_!AdM!bl(d`cBCa~LX$M_!P!C?HhQ;OyIO?@l)8U+*eMEHjIAeb4wDnG)3I>A1XR<WT8$`C{2s3}dc$r1W}34o-rc8>&-?ZT0l@V~3Z{Hf(|^*wD^Q&Jr_#{o{%IaVK!JflTl3`^XjLEp?!sYMV>J*u2@WQ%L(xC+kV%LO2fG4P}|UoBuPU3NlYirk-iTwAgz!$m}SAVJgXmjXmHZwLT{KSUvO6p~YBpiL7^GjDve(~6D6AV;TE>!e&}$cdUbmpp+3_2mEaL|Xi3VJx6C_OwRwi9{wjkiv<Wm`9NIb#`d`DqIE!)fx7wXd%N`lhp4AUxMM1G<<Ud0+8=3^q-5fl;Mum8q^m==)t?=b-91<I_^MA$}3myY<&goGTo^xk+YVNV)KNUwR=P^l3fCy2do?p*ijZ-(*e|j#MQ}7N^_I7t9!{G&6Sg(ni^Pm1sp-GNZM8ZLQtMSLTa;(HNxrFHgh`v^89dAQNkFlbGIgP6=95Fz!S9@sbk2H_^1*TH+Z_iEhGYx?k^S4-~?bJ3{}haM_5y?E?UqO`_<Y&WLsp!%o+d=ujmm(CDiIXx&l3R6<V<o8g$2->&$U@)N+B(JxlQfsyt*-@8M{jAnv0-#AGbj-+^GtxT-<ak1CrCGVAaWG4)V19k#`(Su-F0ZuBMy(-p4IMHtXo`rc<P7;q0p+@n?;F2uyKv(^vD0W|o~j(YT#(g;DD*ut3ed689=z}kZxB#Z9z>~Z8Ey@9>VrOLDd1HL5Gw0)3w+f?~LSBI=U{!0YQsq${PghG|DwO~T^5sh>Z4_{)w-FL5YGFo&5HWzQvi|(PT*a}$6Ga&n}vP8=bsJ|a+V9ZKw>JgS0($}`Cfj^CAlFF{Z{*hp-;AOHlBEWNv{l<U<Jq_sRg7w=%g270(P2r)Lm83RnTBfoF17AP?S{lJU^=w^zpfw`X+L`*-py1YQL*H^P!}R%}aAXvME!&uJ@e)Cd!b&M$nEIqdZKu9Q1b;TBxdC9IcDiHh)%0q=!w<Qbgrh^NdSjqpL$m+sRCbbi&?ZXD!<uLZ8J#?RAB_AWz>om2`0YN@52pOF1=3PAnS@UffqP*EtpJa{zu)E^M?G-KwMbT;>YG?!E5RUUSI3YdPbWhStIqfsZzmV~mZ{#pvI}(xyI@~8I$)+lzMlpz2m{rq2vGlzcuH2fVz^j|M_eHeKXH-ZNNPOeJ~l>@3-SP4KcaC4<O!HDJSPqi_(C*y5@|%jh!A|5{i)g7K%N2n(MGYCw%fp-4yj!NRD-gn`kMG?)C*?KrK;gxzJh@C5mCXJbvIQom+iJiyCAgn4xUp_w`-{gkRH#!rds#=tVM4T&;o<sha2U?dq-dPE?0vPY!1i(DOK%UI;bU0#d0%1gKPeU>tUg+wGtn(LcGXZ#c#`lOF5aj>^L1oCuUauazr5?xjF0+%$yl9rM@4P$|EkfiY(tcHL<DuLzvIbo+?~?N;Bg9Oj<BWoEscIHw+oMF6t1NM33kLaWj&okTZFNpaC{NiUB*FKPPkdBCeFKOxsUeI#L3>y@A5rEy2ci0?FhV>HpDu&$~Nr#+|vw>S+hKrs~9;R%fc+meX-ZIqeGgVn7H^gp}!i3CCU#IlV>h2>TO66TaI_ml<$+jnQvahX$IGo#E2Ih|0#HaP$O+1>=1SDpfML8!JRDQ5+-rD+oqp-c4t6Pke+kP^<r9Z5#~dfZt(#%Gk!Ea~Y(mq=DPU3nR21BM@$0kW6IaFDAwlsZXwyl8MkLr7Tnn;P!C0MtTv*dI{ZtZG(scsTYagQ`wwbWUpP@m2^`YoFuIVHk9)|tY<}^-nXF^-nX>M!vk^hX+SK%2;4u*tnS=rFT+V<tl8u+{SI8D&1_IXU{x?-sTP-&8E>udLDj_KX3`bG^6U~{?-HDSZ`J4(60?DJiYZh6&MfrZw~26nyNg-S5SndJYopA5OJ+*K-YV(z*!o{70yJBGy^N4xN6XG7Z|zXDt`~0B0=FPfQLl6q$Fu~qK<{L-J&2^pbkdj$@}JD>F9L<p6C>qNNEN4n#2U&0MoS{<M@VP0VV&-3fbemx{?MX;B+msUhk%0*^4D7pV@;MqTQ6t83A-P0_ShxPfHp9#787H=r(qI{4G;>Y;T;*4uDqK<y?{o+;z$RSO0@>qO1C76izZM!dA-Bv@`=3{q_y+>Fj=I?6Gk;8TZ~$Y_h(Eivku!QHjc`MQ3KmE-CuO_4GhG<7^fy`G-@uqEk_=-3H7Hcmg$VyG#l(NT-ypdI~L-+R(Pe=)WQ7*5d)Ii)0(cqQpX%4!X!1sm@BKYPZf9TtbtyYKl9%Lk;=J-E-u}E4DAUc$e(Af_i{W3P&=VQWbVu5SWk)7$lkS=oTkxa5!HmP@$+RQV7((m+-Ubj`{MH{C~AM8MAPTTKhCz@(9(*n->*nqDM!3Oj^a%i*fK%}HC>U^tXG-BAI*PfaEAt86zyNw5GhYgDT{KS>5d5g`~Zu0$cYk&Z<6(sJR_rhcV!d4q%$fue+J0zq2w42g8ghosd{+vMZ+K08w1GD*+CL@mw1DJG5@Xf=zqMMBSE>eUF2AcHQv<7rF(iH6Nj+!(o<Dy_AIq_c!SNMj~_32r+f(W8S~|`lq^hU(pC{rg3H|9hGHBWW|7a=6=)_}H!y{QyhgPN609vx-zS<!&K1&J8CJ)0Ef}FrDCMk>C+@J`APE9FYxF6M-E^fT9#Hnov#I>l>jzi!7>XsO&yVl8tM1R_Wt^}mAR-stMCntf#X;icc<z1v3E8~bp80<6_Wo-bz}V_mQN~HQkWz`>0bEfugvH2xljbb<lE_HunO^ld5^11<f9W!)2Yj>2@~B}4a@ydaY@sw6NST+WaM6MPWJTMoFO2^^T)@Ey36eb)5k4Rz7)B%)gFwI#N4<~`-C~M+Q6N>LCmu2C5#ck-xhtx+NZqr9PGMO&|IxWvIqJv)PSv7`SFGmR=Gzq5DlPkzjdgZ^)V-C^g6;7(Gr^bf^o<3%0Ik_C8}S&1<ULDuqdxB@Z(W{nO$*)0Ow|6_k`DyA{Z4Sgd8j(B*rZYD<<zd0-F70vX0hU)Lg=RmlR9-$$J>jA0BNHSwx^ZbC#E>P@%;l-h@_PR9mY->92}5=ofmQ0h^r-IIAoZZ?NF@}vin17i|D|&QBM5L7ok;++nRMhAbz&+Oj*<!9_%`7H$iL?Ph4<6*058(2~af#qgP>XG+p5F*%wd?)j**4z$(vDi%`JFhR8wzH57Rti}x|nP2~tQG~?l7JZoyewH8*4dW)QtYu{}>W)ADNpcC2ZeV(X=l$?iKMP0c2|5W&H5C!BQNUiyOPYmuIZ>JID>3DU`uyE)yT`7$}r3wVP=kwhUw>Ea?l(jU2&N@ba;jpQOXor+8r_-^sHYO?H81AE_+ipmsXFC}FZH5yVL;5x+=$eC8jhh+!1awBqEE9n}gY<?n44B~oQ=}XXLKm3r)t2SCPVHnsApz`Xy#e@P=TI{Qj{?6!e{Vx%$fMz^&-lL_<FUky1S1Ix5=Ce8;MFxG%>|Ad^2&{$2636WP#Vtk?Qw#pH0cm<P{|47B}8i@!NA?>*l{Gp4yecDNv-QYI-#X{*a2fyKo3iJ+Kw+nud{vmGkFl;Ur_HZhUSR?j!H_TOdJq4G|+;CXxoCDfu>nyB!)z?4gT$oV%@5zsI%n^PIwPpf-{Opb6+Kur_FFz(U^1?-uNF4XcGN0`o;ei6#_md&92vbTv~CRzu9|tp}_=<*(E8Mu)E&g{T9~hj=+a@Ct5!(y}sIL%=p(fP4NOX)Hsv=J3MLBsu#o_wwQa#^^>IIm<y-cl?J5KuKG#jdsCr8a(z)$>W!c}(cAMjSWN+YyU|+m+BP?s$SUX$X=TvI(b<{ZBNO_}k;K2i`GgnH7+mi6!`Ow%Bf}&sk;@aqpRqp@zRTdO0cX2Lv4FY4L-z}}<dl?=(X6@w_|v#DL93|h#ha6FB?@r}WWGYm{7K?j{Z~p3LF&xZ`}k9(8X>MpsRkiAexeJo;KX}OqaK*#xM@jcSDh@cgpx=+mBJxH`8VH2*vz^OrG&{s;G9x+_mnaaQfHGP+!pl3ZpD1ZC2g?#_Cz0VE~YFUZgk{mukh%Zd+yM^67^AKh+7oMN7E7I=(4*~PMQVcM<zQI*y`z>3+^a=a*;?IQ-2nh^_C2L^<Us9;8_2XcA*Hmlnn%iskxPs7F=*a+Y9W>D{Tw>rWIzXK>KGsJ51Jl*$!C8kv4zPZjBPnQpeb30B1Se>R*=ug2-K0&`PTL`9@De)(RxsyR%F9!V&Zv8PqmKPeq>l8I`NNK9e+GV``KE&(PgQl|=O6J)9{EGp@W{HGgHSpz<FUW3cj3O`CkdV19=xu&l&#;||$E7Z4YDYu@*YzgDK<gz3r&03x4&2CHrfK(LQn3u7D*%Lntg<U_jv(9w1sA>a?oCxj~F=na7T;{bl*0PCx#7^c|~4shcN9Cn$rkg4zpsC59QRTfaY0N#fEPLT)Pd=|3<Rr^@4n4s>^D%bprBQF#<3yP5G{4DF6nrfAJ|KzY8s6Z`2Qcv6PSI1ZIlmxbb1U{;kR1*1?kNiJ4(61PjJ30`fR1E@ko4j6Zp|-cK?XRKgxsF5!Rw7Jn%A#AgL&&P|!;lW)E%co7&BLS=)EQHGJ$fNzmE!ZBw@2FdpE47mfgo!}PgSQ%WFS5P#px=Su*A4wvr{(Ogt?sMWC*+V!d0W2lfCzB3n64BLM<?&q<DRO<UZ5f5x?(i*QsEofCNwITJC1E17eNkhcrYFd2Hg^nUSsi?$a?<1dmq$a0XQI2t2S57dRgtoR+O{R%5gxIZFTK#!W3|t$XS*SMo7ufvt{vEhTFD{!5_BTV)vK>}S*H6a}&phjlJKEU${EK{RIh3CTKi>ANZ2fT+zSaAq#(;$1IW2G#b47NM+jijCET5Lha~4g0h0nlz7Mp_u4-PPj-W-8@B6mz-)`>fv^fLMZB_K$}UY1&lbVQoS9zo;sZcZ+<nmEhIv$e!znugsoGv08bWHLTZc8ZRXUB8o95G$QDP87w3W;?HI*1vl&m%g2B*Wgi}iL%Ln6}Fgv`(<P@V3P-y8Yxz&fUqIYV3;{jJ}dU{~QK4oorqvMW}!0Rb4eTB{#h}i;FpE`+|qGDbz)Y^9RkWbN)uLyBgMVHPoBIfjIktA6dDjD)oZ6DB&v<W}<UrY63sWdrw=^vy>fyIjjfYe5|{zilQ+w7Yzxe8%c*3mszodZ%D#iTcoU@=oJ{1}dwu-l-OA4N#b;ioC6mn7jdgH=uiu)DMjLV;LB2ZOnpx?u0At1V9o=72M<4>*+nWYIyD=-$?AYE*gh0`ScqDEKF;8}>p>lD}*Ui@kgvhnp2oH7}~M$|-a%*qE<M(URNno9wBf$1u871iF;l<j#`=n!RJcIo39EwcO5Hj$-8CfQIF#_ef%Xv03uZeIRv!iS;494?BlHtspc34~qW=Z0P%j@x%f@kDLOE;h{a?uR~{eDvpDE3NgK)P(N+8{0O^*JdIYP1G;6Lc`Z39O5R|uEzX!4QX+2;V4h`4-V7TU;AXXmqar@Wp)O-Ixm4EIB0iwskB-*_?015Rn)ZgGMN=&@5+$GkkaM?wPzcE;1ob^4mclrL3*v4jtQ-PC6bkV7;blW1guVvhXjm+y%m**i_`I2Y95>*;V=?$Wi!G*v{yZu&Txi-pxYsB$o?XnV)!L!-bBO#1Yrce=%MB+?kv{j?Ewc79w9q1v2>QsB{?F|%$b`!Z0&zl+)>s8x8*QktL%cS&49xHyS5w(N9J8~9T+K;1g1at8#eNs^G9&rijp_L`b_}T|KHNp+j4~S$;5txHKw`=>2I-s8O2?mj=29jNc+?#>FntFr4BZ9VPBrbiBo>MWGbUW*>#J~SM>Ln)m`Ga@vYSbTxA#{l?FHVU6VK!!6R;M9<}~IJQ5D`JB&yI^<GF>HH9?wVsW1)Ay^$8w7sOf~n)LKMrOlI$s3O0iz?9hytU=gnVJ}oGT9%i(zOZ$|tk5fXl=iQdOzM!0Q3a-dw}L1C+-7^5B=qSAy?W?O&otmYhQ1dZL&qcTcR;$dHCsw`cae$1Luxi}P~Xt0*wQ${dO9g*cpOm@Vvh0-*NOE@$259IM@rK7aa_kqKz<sF*)4kC^kY};goL2kvJc-cE8s3y_cTsYStZ+7gK&FuI$(K-k4)Sj0cEWq;|g1Ts4Ho+TB@j6TdAiYmn?Ig2N>PBg6a_`cJBXYB4nKG1#5fd+$J!odA^JQ12*Ksq?q)E$qV|SUM*83yu#y#c<Tc?UO??Q!OQQ_L<=8uY7D<mzzBj)5Q}TJ&?O6I1*c?CM9b*V?SIo{`Q|FTYBopw2?^vw;1zL*c)mZb`A|ZqxnFDABI!HK+Jobe|8AoRG4*;na-3$#xd~|E2;S|}yw)6wMU~=jgD3p{`e|WN)1%WhW78*vq~hTAP=5QBh(T1__qteETy&0!MW>G;H|a_ZkjXhf<+hs-bU8A>Bj!{9Y1|Tt0C)qG`w~x%zq)M=xdg++FDM5Xj%BqR5Qg^&jdcRChR>qJVeu2ZOZk^B30^CPdZ9T|v;b~nMZys^QBnO#Q+b>huGa_riUvV*0`YYhz;?+w{1?{G>#!yBSVA_FuPhfOpd?GLC&*ChDwAY>%qW=+V1bm0-&jz$aBRkyBz*E&CRwm)bEDImhSrJ906N8Q1aQ@PlH6ECVHEFlBz{zi?bHtKQ(2k=pMFCWa4-t!TT1IcC7Sl<o$@$RbNI_pl^|<`uGFuY;9?j#M;|gTuy;gKZXo(i74IjWc<4fvr#H~BU!#XvTtMVkG76I_u=Wg1M3T(@wbFYw4v!PNap}gz1moI5(`#P{!u<DHI0*akYeuLgc7gnNd-VGHjVeKbs3Ciw9vSRxZx@8Pt_gUFG9>N@>juxCnu)V>H48Q(J7cakWM4f3w&x^HFM%AuU(xA$k}n(Gw5FUD4<)g6k?{#v0st88e$D0`lYkGe<26a*sFXt!L{6;Ly}vvt=>0Kc>8cKvt!TN%?Ec);o658hhJXr~8f-{cao4qjmT!b^LU6q7s3QExvVaeQUQ6BOFa883-GD0lakMHft=a-Qk2>D{RK*c!sL;<hB$D+sKjC7>64lvSnKeq#$k-_&0;$<dHTXijww-;4XDSqJiot&CdAZ(6o{J95^J45&C2ztaCox8ieMjY<_A%W5pM<U6!%g1Pm#$VfZh&{BfHAf~7kfI2ww-v0XblVA%RgYx6t@)xm4Hk4g9bvX&3_As`h@uO->|f?w1H}N8Ui*G8raXE9aX8kcAVOpl6O=ry<JtSZ7j^#{leQZM!*~oboIh`P~Ajyl{^{=oy8NNGz|)g;lMG=L89lvHN2C6Fgi#Fd>wroPN<HA7pFDx-5EEkYG`iMAqLMm2Y3(w9-aP}fF4n+Y{fYhxqcqN^TJ6|!3icEiFeXT4N^AlOP;=bjX*fcMPsw4x0i<Ud)&tQ=QPz!cp|`=eU85KHhP!_ZA-g~Nvw}6YmTpPTcE2R<CqI<_a`hFLy#N_exG}gG%{5QUVyHWV{&+@u64g0x2-b{xb&B@DGQ?Sx4C!%GiMRf+d&-Y4(xSTA-CC8(4P;3`W3GB-Eu%P{LR66pO|ny2mPPpF0V7hY-<k1I6d)z7i9YS`B@odM7IZb;H=7^Bc;$Df?QmwLXfLYP2oPARx<P!?uXd^11MV0#|@Mt*oGk>p%0$oIS~Bb2#+Y1duX=>?(?WZ6{rZS=!WYy#`9RGG>&do1(go#V*9_9{#|VZkDAHo*$>Cqy-oxOQzkTO7{M`G$JR>vREYFD$35+RZUZP+4?IWjT4tOXh#_hYvqbyvqW1LsxPHVH_>m1JIe<E^E59UEEh$hwcHrrrtmwEe+P%zI*P#xZ+81WG?rS-h8Nv=jsbg!tjV2Rg<Q{lI`)PWbC+htQq{J*d+Zzq$*|2$^_wBKht0&=|!Oayl8WRrV&R|n`b@R@PAOcMvI^`$cL;j?R&Cp9py(!2L7Iucd^kjNAy6H9_=pU)6A0|ig;?*bFi)<mOk*~mhlsW-VB0&mVqgfO%Gbvo`$2i#Duz_9;bcnE@;gcBpB-C){1FdF>iUWp0$`rV)g^T^Z2sqI^FE-#OdfHb#eYVAiXQ`ecwk+HZ4SIIWeat3b=r&O1YIrT>TQ!Go*2Z3^wM~OmXwp!%a~3N;FMS2%iEvvz6+MRB%`t*u*o**DYfo{mnxPzF6olB0(V0V(XjgE>%$C)N(Q1e1HutLom|BK0x*f&yEY6BCfDqN8V@OZhiEg<l_te&~CPUm_oBeP}Da|J`HG(Wj_RQ;`VkHjgxgZJWRpGcjj+^tG4N`g^v{mK!;SLRm%%|`WaiJ`LA@r+?cs77Z6$snmNZ33q6Pr!#x05enc1+Wqg2;EuU#06$dBkw|jX<oO=@dN%A4UTT=n20*3ZVD+bi4&^!p`6$<)+}_x8JltsP%O7!TUuyusY_67_*>6iajOC3vsr283i8wvK;nhTY6R!FJMb3QqRZ*F@nZ6R7`A$Vu8MR)v8VIfpVIi?kX-a6U@DMWL}pva4=<vNsW0tCQ^gcw>OrrD51w>NmPh<CYiWIO(aPH$#tc7Oln&un5O4IV_YUeEzXUSmz5R~R({uK?=z5=F8zDb%ad49ZZqOEdWO+q>BS;qOHqf`2<z1F4H|pibLRSQ;_mepFXhOJ`Cgk3uTkFi<OmZrqXPtZRsb3#YU=DftpJPEws${QlFyB!GHn{p-Qdy$6fJ7$N4S3(VnMlNdUz$!7jFMZz{WpIOYiDSxC(yw*Rk*p&{?i!{pTi-5;j~&a!^lq#OK<<HB2%9`fznrk3YbEx1N}V_8jVhzl<sx_onXJnq+BPSCaatxKo|WX+v47(1Wn~oKpW49~C?-E8nDCx)t~qjL&$59t4Hsn0Mf;cUI$)RJ4lv^e)ltjznMoWuFF=%b!iG3GIQ0nlF_|Znq_On#s*>E?!jfKt{(^b65x_o7p`Ah3zVKU#B_5uRH;w^Tk-4d|knTt4%W*v8gS~)&@*frjktrs-2YW_%<cfbS-1#Evh&vL%l5(LCN>F{5itryb0IE2~Lv*UhAjp(g9`WD>)aH>G10g+un`<ah2w~0El`xhIgD8d8t;mwTjHtI}ceTezd2*I!W<~<`au`9M*h9JoN5Qg)<G@HW9;qqC8FlN9$}I%Y?SMv;$B}uy~vp)#M><ztCBMtFcZ=eIJ0lvxPN{1v58L|J2-oq!fvV2`a0uoX(ApHzd~ZLXoVOg8`@?776c1VrDt7!OuV~o>}ByNUPe+oD}jQAVAaxv>h=-fHj;i8?Nb<v$BDtlmotou|6Z851uoUii}+hNjmvVGay*lZ<fj{@-vq2ovl;2a)ZNwWCWCSFOxmQ&GK}$4{fE>6Qa0e@cL6Xui&<O3j*59uBIiR{o)Zg-&F-qGS&AgJSs{+0I}~#jQ`A=2x-B?xvFv|@jr<3HH2`Ok%2>e=tr>Idml9=9Ca$Y<A*~BVq33bXmgf2s?f}49y5=%+OBcvrdvXX!M4GYLDtFLCORcH+=E8HPHhQ7V8KDBt?M)s5m2b|pN#xuHl06cWFw~mZIXe%ypC-wqUnyjxc4J7=}cv$mFqhut&Zm$@h8o0L5PZMJ0AJ`T?6J`a!466t)yRsZH}yg_libbBbxvNM^SYpttp=a68+lowpzS)m#x>{7Q=f20CkefXGr@dkgz_2x3?6GZW^D%fC*>B0h0Rs#F$ys%U0@2lCHiVM6&CNi-(aeaQSj6x-NeW-^~%n5{Ik>4j7lej3@|X*Wsa!ERi=KY@-QPClm5RBSC4@kIHwCXQ&mVF8mD&g5g=5)P?j<Gsv>!wTpn35*vgcLeM-Sp$)D$nnCx&wf&Wc%3?U;_AU;5cslP|^GW}NA^Gv|2hk#EJ~p2*ACx)Ybd~ODTG>gaf1|l<bAP4c<cGX`H;3s4!j1!sB%aUBYY@zfyfNX!2tvJMa=`RI+OVyZHsXsrT57X-sEk0hq7>SE_q@HqnAI~AQm^K${^N^=bbYbEd*!D-T<{~oK$sB#vv~3JIF8h|tX5$wdm9ve3!<H_L&6Lx5~;asIG{f83%-5gH4C2V_t_@d?8TFPHZCdMowfjZtZR@o_-*7BqcbVh{*91#@W|vlz@=IdLxdcVbCZ=TNZhZ6ZIOj+Bq>qly2OZ@m)p)MByp3l&5W;hhI$mVmCfoJPz^^<vVlgX+^HRBk58HLr7hagLL;k&t<t6MCJp}h5-`)Y;K1M7Ak8J(*s4CvkXAM(t>}k5H0cr}oQQw}4Uwomgr6{a0Fg^Zn2I(|T+Y|Vb0Z^PAq5MIV)53bfPNA`5l9OaQS3*5C14euHd^tj4(D>553=O63<zC}Jn4jffBF?mDJv}!Ux}8N2kKFqOb?a&JiZ4$7wbbvNVb8tkh1`kmOh66lL#_@{B|`lxi%+rzCf!0x(sVL58k9pREUJY(krvwPer04MMAkl2~4O)Ho=)zdacs{j~I`<N%?}T5)`G|x;fHV0>7I>?6-%zz~!76-lTp<>*cL%J4Ou!)*hUlA6L}JwqjQx0RxJDIRjmOg)!ha;pr;O(?8hmg5pn%*;I|YEdFjBU+z1>f_a~fx|-3YE)m}nuTJeC^WKo0aH?>Bf>Uw(rFwa^41po~LKDy;JqY1SQUnvFHheXq!9PtQ<0)WiT41LVNwso+=uKjWs?W^w;mU37R4=^CLHr6Sow(vJLOM@jH@@w(v<}$3Y2Mgf2f@C_ir&szh#Wz{Q4<6NuOM)9j6z^D9I_LvsX%U_u}JRS2Ng-G-f=3!*xjM2Z%~2DOnb@*8%+yJ1nMLI+eZxy?d2N;;xK90$_i@`ST3K8ak0Y!KXfHqdcD!1GSorB9+^W}M0Ga*87eYqjZn^~f|?Q>0d)?2c$rL|B0OpGHpi>0w{FQzM;B|>WgTxr)a*KRr<GoiW+!!DcB@kAMzVvJw+yIEGwuQ0UYI0qq|`HbI#CF(ZJ9Ke@%#gCFNGj`VYn;Ou#^Zzt3LDz3aiv4ob)ZLI|%4%{*+#5C7y}3EnaxEyF56by{8(7*KZ0a2YKs&e2S2z4|mJMHsTQm{w<xtxYBpa*Cv>N10IP$xtU=MW`-XE6)3CBfk^5&q`iK_Dgx#;NJ4in<VrCecNHS&T}kRcq8W^Q-8oTdI()dE2lD9(vfxo{`mZxFo2_PEarwFOn73FekvDf}+!kq_#zE~EF-6mfP*PqH9kzLDR!)#+so7(<nw^j^(`bwdaIR|CG#i&U0RELCok5SwZ)PV!cugt4C;zV|MZ2m3a4}DQtfFFZ?G!gitVT$5)|v2b|FX8Z#m2HQMV8CeH`_M6#tmWU)yC=%A#jc+7E;y)*Sg8)B4gGF2%=xc6%mOpsKt_fGi$4J6$P7=_c@#T23#k%<Iw8?U`)i4^ymsl!sSw=Do4$1daQllW>@-2B8iq+(SXGXIG}Cg93pd9&ZSJPo{6dTV<XF;^vbN1%;f5TiKiKPz@i(<3eAz}LDzt#CH)x!CN_>mM(XXe-?E?K%2$iNDCphs$y4z=fWhns<M$S5`ESlBLMJ08IA#{{zovfySycIE9t4k1WFG2lZq}miH0(iUl+2AEvmxr(e0I^R<0W=f7s3OxLF#&`ze9y~(3fP}(Sr4Pa}LN$u2fB-<+~*MDnI?NB>*fNq6<N{r!MP%L)N$ezLLYaO2|NK4G0;K)}U#mga|(X>-|2{#G<u)f`G)WBD<Ji7oH{eL&dVU56FK12u*^CmDg+TfDV#8HQY1MHR#~R1N}>pp3UYA^qux8RQNh&N1fBIVn&oCTHi305h`2&+fkPjzeyG1_a83D(BqVwg}{UO*9C4DG_>aoIpq0gj#hK?Lg+8J7yt?OvAGH~pu9^l?*oxKF8CB`vAe#8VTo=9dIw&3B*H<P#0)g&X&@(b>Gv8%j-;6=3L<z_d80C*MvfW<EYH1SOWkMH{1T#cAJ_)TDURb5LN2IBP0N(iq^}Z*CK3Fg5j)-uRNN9cE7nmB$q%zH^ocfQEP50y;6j68>Ni;0&ux)a-Vr(=*fDutRK8WNj*82podo&>E9OSQE|8-wifj#~cvNjZCsv90fX%8=CS+}U$~dKNIqB$DLydL?K`m^6swZ<vy~hkAc^Alw_p<sOwv6H-x?q`cyy8aMYawHw=CV-6-mYUeqVt;afJsN=WyN#r5|C%4)wS)w@-Rmz{rw}Lp{9`I8@($h$@DSNM1fx#UD-hEKP<VhQYy}wsFXX20Y0zEz|hA$`Xz};Ri(JMRuBg?V6us#h!ufKF{3?R5-A#VH7mv@AB&V;x)SH2mc_}$%<h^f+~{#rjQ+{LQ=!k?n8zZ$DfJ#Kw5gtyZ)R@Xtw|;gTR9OQGT+G)&bCMsfJMWqZxbktU8gFbz)l(Z9ir5Yu6)Y%8F)O2>kn%_;?#u1890-={3wD$K{^sLdXh((ExSqJ6s?|$9_K}>aRO!C^NSZ1dC1tJZ2aE&As+<LzK&YSpe>wy@H5bX3T*@*_}3Z;71Hi4-C(0<_%s5V?lIP@_J$)LZ$NgPPJ%C08YZq5@^=dk2>2N+gg>*H2_c_Sq<){jQE$<_J~7HCc@F4mr`uViW5em0^XO7eCLlnqph*qIb~85b35PD|wJ5<<!)9sN;CQx)Tl;uqF~o>}c42?dBTnJFt;L_a8e3fxdtjn*(lL$F`ksLyg4h^Uxr!CvT0!p}vIp$L>J*6!wL^RfUqbo=;^90JHE?@%H;ewyIWsuWM|DPTJ|dE60#QZ)`2^hzZlU<wNK6V+l4D!N2$*E)z?f680L-sQKTA)9I0UKzoDC5jBtQpqR0;v&3K8BOg7z=d*f?x)O;btG2;MyH_sN-29%@HYv2Ndj|4gw~1<NR~kp&5=P9yw&sJ!RmPYUX{NIVIM|H}F)h&-X{t~fAQJER!m6@Re-$MPH2VjkREc0t%)xENc$k`sbHx}7JR$=;03W5&3EX-6%eUP^vW!A6T{ce~ec4PIGB^M}#l=-(m+_gpb&LTJGyxoOo!8c2g$y&Vp07;#h@=*rqfn(TJBAd^?IK}=$!5K{YPSy36T!yr@<;8FOQ>;P~;u7}qQN;OFW_N-NVPlSq{u+Yqc*0cbaSBVhIX6(QqC<4;r4K5+w6glE4pv8O;kIjW|q{8Q}5ApJ=5d-~Mmv;16VIR6^&|%e^rKAJLkb?wppnq!|z%?g!2ij*#TKNJ5(PzLk<+cc`VP&9g<>GgX@x(gr`Am5fg;K6gfpDfQBIDWInWs4=xG_RAQ5gTrp~^Y3n@}CV4{Q|zkGrwo*7x9!2bgsvATLKzTbOHI0NGx$VcdYy$&GIeCQ4{n1!JknlO7kUldjM3{SK2I?CUCTHC}?IR?{{V7E{oZGsu7`fgk4Sh|M8a1>R%9%hNxIJeVmk-4F^6F6wwHpv?!!M{ltJlEf-h;XF17x?~{9sn2Ep(6it*c=K);5tiS_2?%|JTD_Tle=*zM{)IRcfp7$1n8nh;zU;}{h<an^jbA`z%56;U=Z%5{li{2nE&nZjJX$jzRt>7-#$c3kTJu<)u%m8S7<+>a02;@UaLjjI7{re{P&jlu$a=z8FNXF7WkJHcaY4`2qa&!+++d97h&Hf*p!VFtal1;ZIK`^YQnIP0Y(e>I_y`26FEbGZAe*g&H;e(x!(l=XM(VvC#yDq^2qjv`G6=8IjKoy`ff_gmNCk*(8f2l27gz=5m#Oj6Nk#!6?ZToMa!*sInXIe^we9C+;4KXASF>$hFhG0WBLZp%80mPAdv{xy%;3Ie<(qh@KC0o$?j-`$P#Yhg=VV{Dhs+>S*8`BGcM_0!7dr{wEBb1%f1Go4VB34kQP@9aul%Xe<@Y!GK7Wa7m(3wS8$_O*$JKs4wNt0YZ9H{=PcQ84-SW18o;vV3y}ZBjo%prphB!qo9+4r7cred(l`xkRNnLCaST?%IYhx8^tFV1$;ek+RXj6Pdq*L)|0UU6ue^o3CZR@f=nNX0h2Xn`520UTB^LjRiGfeGQD>8_FMc&qD7#w<{(IZcDy;BO3e8&H2JG3b%?)fHL?og);IgiycalYVs4^Y=ZL#?W<@IEI{LC2JkjH?H9!s=h{kAP*?Do%cCisNIgHJ?=h0~sWW_;pZOCMU|)iGk?%0!KwXNHk09indn`|GhQ1z&@SZCjKP*(+Y$D%-K|;mn>Gp<iM%4i)TMm&itQnJk72Ke^BX18VGeKPH{3@PZVM}GCV|CEL~{W(iMi^p59Psyyk_zJYiA2yCc8w^CXd8Ol`$RW3S1yPo$Y~<T|0gzO&(C)BPbQ)Bm$~A=~^qOe_;d@KZ?D)+G*41|Y}?QE9E-XCXjonlys&$>CvSpyRqj#DV=F{Hv{4-{`%Xt>CC5zm6T-wG6X6CTo?)J~cN35$sEFvugsj$U#KViAh}q$Oc9ZOnGlo&M%cOx6h=e3+M&CA7nM{cCaH>Z-l<!iM*%2lD8dk{I8f~8#tw9uCKnFx_Fw9oRAr4qA;+{adlU6W^aUXZQKU)yC&ekesU9k^;h6yd!1qR>ht&Uq!+15>MN{SrWwTufavfxKdW%VHw){IZ$4=N+;Aii0cj;Q?zFdj$h%HWgGt#Uvi2+JJGVb6$tW#FVr6>IqPQ0X4G4?Bx`hL6N!lo<P}0C1NKxN^CFr|ZoY)@5t_^fBRpN$m=>i5sm86ohKwZ23OGO$CZS@xI^WyKC62+-b<Xq7TFSqpxT2uR|j2|^#n?Z}@qKyLZnjgb%?u2^8_~<<=DPWrV=vm45q*||%K_U;>NNab=It2XK#p#W~_~t(^p8>o&0SckW87aV2Z8|h%3jl8Jb*;4BL83rw&5t*2B`UkgZVF+xH1mMGAP9m`aUFz?0h$4f0T@vva-hKjih~9ZgGl6wZe>`F2@yht(rE0b6ir|NL4?v6{l%|y*l@2@RMF#YnP|-F`08cbZKk8+9Ut^YbYyL4J5;gno9%XVe};O~sa3s?q`255uUZxogm9^LP98hfyv`U+n4ox8&6;nssi`_9h|Kt1sB##&NUpl)Q-PjkM>B)L5OLPm^oAB|zS8~uoGmu@8TP>_HXlslia+JJgwf_cxWa=Qg08;q+iKSBO%(H2<Zb00Cs&?~JYxOj$M7zV*^fIh@^n?G({`6yS|5MrUc2|Br=0Of>pxQHqGMzbc@VjHA_(reoyE>=Vu$ldeOCu_+c>)V-=Y6=O4qxc#0O?nOmAb=<6X5%6Cr%o2iKXOTey;AF)b2H!x~j^CFa`1&DXeyFxOz@P0rpFAQVl=B*dYk@OFIV(J+Q%>Eh)RQ7GIS>7!9{KIcEj&MP3KkznWRhTOlqQ=(Sh3txx*5aI~aRbqv+syXM9+S!PB>Wde)x_&57lZr|ABrc9+H69k%xD+~=oY@KCx_D<hW^I2_^UuByOjmt&XlN;Yu*(D|Dd1wpkzOy$zww$9O@}f&k?+Ia^-Fr~>z^G9k6d2L1JPukrhr^KPKl8sx!&2knl~qRejZX_=jSVD(*5XCDMX$H1tJcvExkU`{~D{)jivbpL>GgG=!v|wmsiIG1Y+$;iH(o7PmFk;*xCyZ*W#)5nje!K7}sX?I5-?2C@GXX%kREc)>r4w*I<tMG;&clyE`zj_lJ5Lc0Uhcq>&IR^6_fx4H_5gn8Gg>99%41Tr5DiSTJz0;4ulI7ulz|sAtTsmUvELB)BbS(j~JLd;uz0lE(%NPV;F}FwbyN_#(cb_&-Cx7plv7+1k2GDagFR!X!2m#}zwGa+-GXZavV`%3M=1yCa?-Uxj3yYN#nkc$^+zY_r~{t_Jg`k@y-*y2y@)i)qL`>9EKiOkQ(}&&<*+kx+SEO-^t{Qi<va5F$BofC{`=VR+kM!UfQb-`MEMyVgg)OQH&b2nK;jB!L123?>v<a6tj1fCB)~gQ-jX@lnN*)4yyK%2S#Z8W;}OfEJl>F$7&DRXK@qecd^jlL^S<r3{6kIfcwFM+s;#paJ=CNN6x5N@OU-N#05(92hbr42h;hNE4zw*o6tPMuK61*z%%y)Tk;soph|4wsTiJ)C)ayd}KYPr1R>6#Y@-JJHuPJN!b@*Y21R(#k0_bKffLiYuDFvG$Q0&uCCCdYy7n2;KQeJcL78X4A0Wt>fS#3p}i_aTxXk=#Ad~=jkfF2#hCZ*q|V8S24wAmn8iL+Cw>PdmrFVcgV%U|U#j9hC)#Io{XX|q6_;W2Zro_PNGh0%U7X2=%E&qoGmBVKCHnuxK#y0{!_uk5YaY{E(f-k6Z4l{=L;$cEiHgRU4i{gbdnFZqCdrzVs6e3@AbESgAzDf|Uq<h=UFm{EQ3K$GjMOK0oYWS&tE(el>#g<bR%C$1-LgNlK5@;};War5`&%-jM_)WYD?G{Lqpv&nx!as)syfX(Gu&G#{S#`lCNrulCQGx@v-ev@^BWr<A&i2Yt5Lf4B}`1emSc#Aa=xs1-QqvyW?yf*s|Qn8Gxp_L&sJ30k#|oelh=@!ZfMA`Xl7Fy9e-W=uDCm?0zrQM*^Hgeo-~z*#sfCqU$ch6kU->TwU+f%A0CCOlpcmrE>6gCup#EA!AQK8^v#`QZn;ugwImue$_Nr>83QqFq7lI+79i}8N4{*8pJyKmp6c_g>q3cHvAUh(tfzW3?$NBG#%0sV$^2+u@5TaeUK&YNC09@Q5c$oM`W?E$gP@M?Hx*VS$vKA>-rnqJI2;2gI4n3^l|#|dgh)aztUrC6e;svt?y>JeZ%0M<+iTQ2)L!i4J6wktEudqUnN6K9QB`kq_m<r}rJAOWwN@?CrG{OMSS+gIfZIm9p}-zcfCkf$0FfEm)(IaF$xn|PT4dom)DaXZKc}fIjl^=3#xfZ&*|0XOxL8tNde+sV^{rZ~yLNXSwQ*Ly^0c5>RIYAuIG+{kb|>4IHYOVZDlAOuWkT4=hnJ0uhv!(dzq<j9!>Cl0>eaD45I_OLKmZgF5emc6a5N&9(A7{M#Nh~5&CY{!FeMn60z-&ptT9Ldf&mx+000v6Jqh_~Ixb94PY5AKd7+)b5<~vcGBtGu28{(>?~8he(}lax0lpZP(Y+%C2H|>%#gRfo?BBbHfRi^2N2Sx~*tN?qdJ!&&Z9B;BUG_pWs(M{jPD3Zie*DiVtqZWHb`6{@^BDu(m%;VtJx}Sndr9)CZO<D}c3YzULvs4mRSMo_z5_5fk%Y+;pKQHA_uUupF!n5fWKkcvgadx$C<qCt$N*TrQjvcaQU*^@KQ8a8{$eDDW_hUB9(Qh9=$gJ!oA!4QdA8<f;S%pPk?qoGdXDNEmMjY{XdoT3i!f3Wv5ZMM8m3HodycFGZHQKI_+_3zyDk}AE>-8U953WHe@5iq*?J1f^m^LlWRiY5MF1d+*EF{VqgSs}T1p*oNVCxr8_Vz^Sn#O?UW*ehqmzL+9@RQ>4gIfMzj$9t7F#Lds(Kb@4x<q!nn0fbvH0d5x%D{ztFIW0@@urtPrYD}3x|W*FOKJCY|{cF;dd|3$Cbif=X!9&Awtg%Cf_Tu+e4Py_L+vw&<>?4x`|V0iRbe}G<_GS-&waug8t7wjdEF^vdh2F{bVimD9aMDDS487uc0l0|32{H{$YfgS`hXg+FGNwZZ_5F==<3j7PojSoab!bqox&c-z%Mf-A$r)OAafC2OI=*b&H(8Tnu)~2-=%z+^h`@s1U@iqz`$?1o8rp2bpZo9`H(wd9w7Ky}S^eFqJqwpz*p~oSRR%g>O1&SH}(t_UN~^Ta0`*6*SJfYVnGSXbcA?DVjc6f_r!>T1Wl6A{h*EBB8X0Vs!)L;8d}$>9}8%wPUim*h7^TnYq>rzPFRP`F5=@O0Dxf)#V|3pmCA<w;WDn1NDi=_WO)33SAMVqEM6vZ^4^LR*~8Ga#QZU|GsVEGgJJ0QQ0k(n`;UvB;B3j)c2LR3r!i04G_K%X}bv!rf^%4=$Ek6s{tttqM7dr{1m*a{#5n5-@3XOFmW4=nU7BbECX5y%-bZiGm*o8L&up~cjy|r+Kh~5#28{8!pW*(gC}XBj*8c+cq+LJ?j5b18P|1WIcb~3mz-6Ca&nKsIY?9Rx!E>dCTRWJ<f=zBcA-zJ5FrlgZzI@QZ`xGix5^EV<sXjahToKL$hpzgePlb&+Uppns8A&M@o4D2jC_o&T~Y^Y15Wj6YRVI1JhdT-Z&|2~wh4nQ_Az@KD2ET+Wv>7wZ6vpYHH$&ZXZ8wV<#T;q5st*a?qBtHAO?#DdF+G#J@+V(qxZlJp6)@Kudm}Rs@?)|VGjK4x)L0+GVp)vV&*^CV0zvzp6?-7>Zw9J2WkrI2vBErI-kx?E*Xhn=UYF;ItrUY3Bhz9W6dZvyk`f~*G`EY+?F$jXbHz><Jy5u@P}9{bA{uC^y6RMAQSGAMh%Gh6YOglmD|utZA%d+mIBBaA>`zP>Tdw$NI}2;ii)JvZl2UH-u{Ofc(uf{q&eiT{Rg&S`M?L1h@O+NSP^qE7RsG4_7(}>iuH{OgEF~zN(ai^FLoguM32Y7_?u*F)Bs%vwuN}xLKe!9RYl!<@;Ub0Ewok^da;2oi!=;~l5AXB!FB!0Zw#RZSnO0q^4*%s(PTna3U^p_lAD5j-2b4b?gZhA6ly>Vwlmtowk_V#<wWi;k&9wdE_S*DNyi?Ap@^!w99BgrQ2x6lWy(0R%XtUf^F<bda@se@x5J(+P;L=w+a?>{h^}^ZK96GZ@0gdV1?@41vbGOa+sdv;R04YeX(0ph4a!`AnC}b<3(fa99Q>guFIHg*gHZ|*<@aIhklNyD?3LmVMFQ6+c{C@G6bs6#6VALhEDIOP<DSBWN1Q=JFR*%hEuo)M4eM~xxWym*R^&?+aOedSp$jMe)XD`T$#^&gh@-;g_Jz3r&a(ZtlbiuO!?`R{;KQEsx`Ptfu|!AR!#kF(hz>eEM~muLi!t$R_|w3TEO=gE41fZU)cI_PUvtL(pwLTy0u8|%&x-*8H;aTIpC4Q1hYJR2hcPc5;4H=x-Vc|^4dU~|1fT}yFqXwTX<RIfuh8Lu!0`D_a0o3viV&nf6KZcssAS=suy>k=3%Do%h_ev@Z1B#!Q`d#t<cq%Xqkrw(mcVWmEy(!mV@@(Bhefj4Em}xEIfF_e;pUxF4yQTYiVxgey%n0!ow!ghA+~qlF8}Ck9QB28d6XLc2WMNW2M*hB(=T2aV+SA;2r10k*8ms4biH>FQ_P=b|F&5c1N1{SMMqhsVDUhpmkx`x0S5i^-^9*lf2+$ymlkZ)w<%K75z^7iaf#Yu`9zh+PIw0Lcmv((@rkK`lC1PlBdjJTqDO+5)gMaD!8{9=1dN;q`L)Nayx2<G2xLrS02L(Q6tHfrR&W((l936;sO9yMI6pUiVX+R&!gwbhBMk8$me=YFyE4(qtj}Fis}A6J0>|0w==u;@XAil1)wurfQQ2TA+{(*4U%hd^qZFch&j(fVc558XwzCxYB}E8e3bR6wTr=x@ypSnQTJDx-rW+N$Idi_FEV21ntQhQpeEC<4Ox~<$LS3`%Rf&KuFHbDsl?Xpl+_)=Tr)-o)00A?3#?ILE@oC{}_ja6D%@}-^^p>%0aQu+@itxWTQe4s*mO7>5ljQV-XTm66^1W}yD0w0xsc*JOu=werlJX}^Hj;P+y<XHN!DK%TlF;i@p>%`f?y5R=-uMrgX`4cL(xBt{qErkR`u9HF<!<E)JLU&IbRKe0sPL`I2@_3V7T>Z?82Sj-2<mmNow_(o<Rg6@vw?o7LxZmfUdrlgmT6M2Nj68q%G(stF8{|mLy_}flBx$X6Rjvb2tnNMccP%bdu^TGCkfRXSo|g;i#_aZx;@DBVK<~sU2T@&G^N>1SrjA*$=2kxpZlO|%X-PmTZqTBPZMD<=WDQsu7aJ<kDmUU!Ma^W1o~a_K{`(4;&$z`<f&~6l@c#fa)P)zYOnYpao6X~%Nzq7Myw7JN249fPbGj9Gf}b=yJ@2!Qh`Lb@#J5MkH4{y)F2349$_f5sfR$8=(0phMlR^N2s-+KY~?AKu!|`y=1yLZ5J-;K!9mbS+PqbE3jLOB6)O$zDK*J_GL8O=Ka6eWT;XGn<ANAzDmi>zA>@lkcH1n^d^icZGpXZY3kW$PxscS~F~}E&LP``i`68Qo0KxaL<0WBe8ahA<f8zsO(iXIi!$wjZ*TFvlzo!#GVi`r2qYC&xlKpU{#mE7y7S$-yiPbT~uEy<4kdbs@+X_;dYzYn;@ce~-=++Q^t(&bm<w4L6$zk93&YLsYR$%Mf6XV}e)hi)4?T-QJbU~+J0nQbTH^Njo48Y4OKQS<g*g2&g3EIGEW=&d@Zu^2yIhb7#Lp!$h++y9L>%=EtXDc<ynv1@6Ot2awzmg6HX(<?ksWwrs)l_oqbFe0LECnERsulb?vdWcb5*r`WqspG?cvhqxtLFGJ7zHloD(rFY%w7f*)*NJVFQrpZp&$simRf}tKxHQA?K;J_%dFFY1El9E@6w*oga*fJf@Z|E?WVS6gwxkHe4e4XvU3vlJkzMyMgb98wt|xIMb}#<DSfEBO-ukWxPxj<m?VIrbm>hGCKiFq2k42VO{vk|-(K<#)lSD39q8<u7s6qWYI8n!AB;=g(Hm)giO!g1QaI!qxh}_kAm-fGH5TrJ1fMZ;oBRS7EQOA%_PGWW0?T?t;4~@I5sEe<EKb;Vhbvz_EJWCi1tP3wP_wu$gd9XnmXY?+83bJ{Jp(}@|JWR>qoiYaYI8IZv!t<0$qXrHUL=04@sX{(_noP*{^W0Art6$l=O)W;Vj$p-*DqVLF*eL1EylI2W_f#VP&7RK@P@NeK|AIoq_fk<iqZqRrK`p}(do>TU8*ODo%i4l++aa#rq|q2<pBnaRciIg0E4(@Yidsu5B4oCH;+rY`uhwHDCwXYd|+FHA(hy^kx+v0!t9E6{nvF3RyTebe}gtSMC_Nf<o<Lm|96r7cBM3_UmZ*r5;B4w1zGy>V=eM<=7Z`1aH};ZMODuE*si05R!((D@b%LqK(3$-i(dcukiJI8UF?7?IDvnyzE6sIZ6Ly3c~u)Y%yY>CWI^;qjD^*FJN_6OOH|}&4asKpfAvNlQ(Mu{<f4^7&~vb|vY1A!#hnV*eb{7x1#i#?+*NBjCb6S&4QibW?`PI{m*eEl5S@E$C_UkIBLCTl+3#`D69JC$9$TNBw?pO7{tg!_xZ7QxTWRW9r-5Dn{R-AnXutU1C8k_Y?Y+`2la3)a-^v|4l+nO*A7P8-jCY<60wZAS0&XG4m`wTefidH!8XC3;ENa;@`s^qaD}q(XI8{ZxClctji2dv(F1rI66YjSr%|W<a6qY4WdHPgLr`lk+91kG!kGKvu7QviUKIx_7cfdngwHg#Fe)axb;zIjl<joF0wzcONrU`!cZpJl%G;cOdbA#98LB^0Jbm;ih1-QDPF8NOp{`X>pTgX#JmyiscUtHptdXTO}=?RG#RI^2BS!vR1?+Mvv??GM%+VK$<-KQhyyMw>f`H!mX><4<2Y8&4_oNN%BqS{8J(r7BS15$<nIk!uu9yH5JIIK?)$rc8YaE(A9BnQ<*n5eyk!)^1q>&Pezuu+Tk*QYqjog4JrJe8;FbKB6P67*Xb*zDEQ>9P&gAeVCQaUyL*x6X}aLGO^07>z^}+E3yw-IcvJkhW+P2yX8Xh>5id+M=fQ1;P$!Lx5BLd%61J0!TfXGHD{Xa}4obmYdgsIK^bzDK=Sd_Pi?SJ`)!eTsD>Jg!sPa&7uX7l2K^1F?qMUeKJuRbbVokHITXc4XK<BI0=Jf<+F8z+Q{T%AzhqPMC_c>y%`*xVo5DaB(k&>&xt+F@LAO;PSbU(Vo^)-zB<(yNp)N8R4!$g^bl^EGS$tC<g(UH=>O`~ocpc{jcn%z<V4cg2W<aWbp5@d?t<|iJz2{Pu+t@lZUBBxfEgGJIEy411u9|fpn8O3i^~HpJ4^spc=F%xtbX(E0df!5FllqYgo~?xfUX_@^FB=App{?wC1$}kL+F-pY{|&ZQ<LY%Vdi%EGBUAMXKgjGv|FoSshOT0ppKR!>_Vlc5HK4Ql+&$oFzTnvMZKYk5kV}HpG<*8@ed%b$<NOi=bs}}`nRY+&`+?a*if&+XNCg*rAw6H6c%V7X_*cFFNmQEV0EQ7wOk*?F5^T8|MG#WwY0AbKVvjrcicEa{-v!<kc-B_F4*75#OXW8u)A*GIGyKPzaml;o<Txz#Qu?CSL^3@2I50xq|?{)!{)OLO$FM?L{zJ@XpZsj4*k$(lt?jZq7@9LJJ&-n>B)R^aV13ZiwHg$b{$kAl`N9FEIMu}VD@Bgj4=kxygs)}aTU<mdr0VP9kPjXOg<LU&3FuwY9%D=TKtgU!!pThni*+OCnp6Snlt|8fym!DRgpl&`AfueuGa}5q7<<#TkCgp%X%<w6=$JCg3*eZTI;1wMbvjtu@QSb9sW9SP!WAv)~mt^_OjZDzh(0m2Z5lR7sx5|f4-`kyxUxPsRT8#r{3~r6qaTiOlRV}WV5w?=)|dB+W%xIge)vyv!W5K|5CBrAbTl8>?oz!@wDiH1pgbr>kfAI@t^?ugV(?rDp6yVYCulL84Vl)dy)hdt%AR1186(+_;7(NMaAG0@X$%&IJGX9IvktEc_+ZW4l<uK3T^|fA=9H*^q=v_{m#8prP0Wj&L&NCc!DunJ^ijTrAf;WN1H8LBz|g<fuR^%mb7zfG~5QemlJL~Pa&INbwBf{XS$)!j}j@=IBQ}rE6|DKyIpCZoo9i1HQB&<h+i0R|Awe4F<6(tL_yLmt52Csh00*HR9RSa%&Rg+yPXL~1~`mZ(2G*Dg`{HSmO<UlMnKBLR+*v=1+HsVbm4Q(efrJwXbcc>r4NU(mk%4ej%Kvow!dKD7!S$CF2vz!6ue6+R#~o<o0q$MEAwwD*#n+o?;zcUaH_eh8jw~dzh@Z|WUE86?X(r=SJ-puwaK2I&LcS&gu%2)Y-P%(+pSPC!)2rEd}6yg((m$TPt!s=@PCW?ruUW75j%1!Qv~n@0U-HIn=t_*zhY-vAu?+T79K~*wdd}aG+ri+*LM<t_iqcAntRL&9dZxPgyq>ho3bfQR9_)_4xWI)-NZrs3ou(|y5e#FRcj52U<J%0BJNvm1!uYDH4rF}V_pwU>0RKj9t0EfQ832|Vu7YSUajcp(Fx~X(khEo7nqEV(?qGACKWTd9{)a33Fsjt?3G=<Z<4grc`=l=#Um`W*<HdpJ$b$*pXWDpEPdRwoCe|Oj7BVCdIf+J=8;agbD*f`KD$H>G0WAeKh5mNrh;|f*?}05u>#{>oH|cnFD5`JN2TM`yhMqrzA^%kQ1S`zy3>PzWg<c8xJaAn%*%CLc17~jbK8@@_v<+C4_g%;cV$f;1;)clw5q{{GVV(UwL?L!iN;vNx7(^RHS!-x)K<XeRi~*J!VhMbW(K9EX@zul>aL8VBGbD9g6B>QN65!+x;kCt^{O`CjESz=wE2OPo>;rC=@2l(&WKE9-$>V{DLn@8^&rXzK>L@oK?UB2{)O#}{)8U-2O)eZZQh-#Kq$m{)7(T7fbb`MdMnD0?W#*y$s&I`X$l{p<?l&Nm>X;{;yVRz4>6}b(|wwTmk^j1FyAdIrCxqxj9wiyqWVK{=QI`|w{q^y*L|ABI@6L3*;g5+9_-Agr1`TL&-pWPRZ@SK55Coh7{jE)2^HaGz4nfACqz9JM9rSwmneosF%3T_>$u;X%yzmo*hqn&;^5x(`r~`Egmq<JLBV@$h*feW!#AwM=Wy~YF*>`XTtfaOt4CtogV%y8w4v)<=C}u9anpTx5K*+hrcVq=$W{`N-L;K^YOBk82c-~nAi%KzFAH1QR+cfjHPiDFT%oA-%St}N```ivu~0$hUrFiaGJ1E$R|E*i++ZQ#?=77`FuDXl2|VE}W&&iGzh2}p44u?!ZigKnj7x>v``T<=S@JI$gktC9+$v;Od!hn-gFT`?gnIVle7=m;bb<Q?JEMb;+DnKi13yxzN_R|1=(`6Yap+PBgHL0!`wWZ8d<BVtJY+Di8pG=ncFI`D;j=DDM;aitz5{;*wm6(ym#c2gGKW=0kO*jhp=1bSF#k?px7rE3&qpl^nhSD~4up1D)yN2oEY5~*J~q$`^K@{{OMkr|@?W>Ex{{z3HYcmxlSBQ8`LJ0GstuIthCaSPd|nIHBCvn$39K_GLb}Qz1*mBSEBp#eZt{^pJULoG8@WM*dUUwmhz8LI&7nO_p@7&H2o3ZMg*MtU7>nZd8o9W21fb~h;SJ0sDoUyRsSYln(+EzBW;X`kxb3ZX0bXE1Rsnf_>>B~vUAY1~%vH4H!#X#TlCjIO^}5Bl>*06pJ1N<s4kgsyim{3cfmt7BBd#r|iW<hQO)WrsW=Lr*^=*-UakofbMsCusW3e~A_6`tO_qK5cC&NXr5Z9YfjkLJ*O_zxsH(!ebU+^|YY2oVN8Gwp9Y!F~a(+&bW;mZ*QXoX1cBUl5O=pi;!wkFv$AyMox?xNYV>YJgx^4(WFCP65c?xD;A(Y}Vhxb{9dagv4tEsn8Nk<aUo6xNA*3_v#1)GJ&SJLnr?1<sanIPE=x;98tzB@}P<0_5hu%x$L1w|W}z4$C=HNI|GVzWr*vX}JmLfwG^;wg=3niT$Kuz`@HwO|j!}4ie4Lo>f2$+_Y@yGK~`kXL?($j<swFB&!mfc$(=T1fx4WvR5Ml#|xU{B|FH+HB==>YSItLjyWQzq<pYz(9lpi`D`wskTDwlTrMq1f&ix+!RNX@k4U`@_0m^vN7LcxJ#&Fh$$8+(CZfgrURUwKuu=MR<Bw(X5!tnzFhM^l@T3Px<=`cKWgNYvQaWqEaa`8ZH6CmiO#O-7(!l7oWeF-8VyZY)j^iNp+J>hR{s?>7pk!zI=AIQ|3>zZac{4F880TJ&&Qdifk;m}oWIdl7R?m}Dd@yXCfO^*^YYMfE@zaojv_i`wZ2~f|k><~(eH0H|6ZrGwwU|U@4E;$dv;<G?Byz9;8TWPX={pWogfT=|f{Er*sW&aAZUFh^QiF)oLc_i>(9A@QT?)inZwbvq=FY^SK_Vc!Rzn#WoVlrn+07?G-_7WvVlcnJNNzU(=p76xG+-(e?3BDfyu!f&=bFD^=eJ_5jZM;49!qKxxI1ta1S9+?=Nx7Kl6U40U&ep9Jt~q}>y)l3h7B6p{WfkX`H4S>i$|sH0BMUI+vp_H!d{)geTMbqEOuT1qY{n4Us+U^m@pd8?Zdl+pG4B=P1WTKF`r#NkyDE<iID9&p9xzRC0edo9dtPeZY@(`D<>ZSa)B>~WEU;tZ&gNBnSg&lkd_U(Vb;vh;;6lZ7C!W}*lc1o>49kFK0TTVFH)-})aKB)?SeH%-bnd2xV3Dx(Qvf&9g4~4+S{ZvwSQbcT67urDic(_;(p7JflTnOEsH7TV*jmE>mBp`Xk~O}5I3&5sa%lN@I{jPX2Ie)dnsMA3{Jd;niCgIjUd%9-5)GQkPc^gaP}una8txS>X)ZkV+`jztd<5pX#Jy4dxqw(ySg-~lR3cB(T-`arkR!8lHYksU5@ZUPQxK{(Ej;Gr_0q6M-I#pr`FXN(O?tH3G5M_N|C*H`8lK8VP1e95?aMy0K#w~qzrQ&*EFHi1tWCjoGt6yjMC5444*wBE^8LE6RPH1J`4WQe;UKRczBWvy3})O#!6#^8gpgFE{TH-@ZmY@J4s3&g^G1^g5c+-wO?URX%ES6;jRX#r6GswOW`?OjC6B&!j{6yu@2;`aau@G?tN;rf@QEzGQ%cW&Q|^BE`NW4e9cl9orb26nhIxxuCz(cu;1&kKiSq&J}sT%h;+HDTARh?8#RO7jdfgBZ`-gCC}C=R-N<sz3VkaT5GDm;8H3+BF{Ka)dC-Xku&*p)+=&>BiTwV+Sg`Hggz6u$z|spr=&iFPX=tsByycUHuz1|CZ2cxi!>L&1r-t(kGd9JqMg_)W=Z(uYo7>Dk+EUGH8w+ufXmZkEf~Zv^77&Ppw7_S2SNpm@VeC21P_z*&Sf|S6!>`Pp9~w;1uHQfzSr;6R9JIBXT|uM=p?dBQ*|vgzBsUQq1NL@NsRmf9mX@|h*r%9`g~bSrjyz(UGcr+6065(IlbodZHr#cn&aivKM0t@_%K3v5QNW{3m=F)1F5gCWkzx8wx{=8r-}xZS4GSqI&amE)!?Wbl&4Z9jWj}8HY60no+b^3~5JFt#D2ShWKHqt;vVuWC<{V@5^{#rs2ao)*!yUO@?;!KQ(I?R#svUXZM0a6d(Qhv~xlhV9V_hdX7L@A!aW_@BMvvDK1Fk0;a$1xsVSrGfm^bCm*Zs)M@$w<o^fA@}<Yo`5$IuNo8iAX8oEUzf*)~Zu;QWFxP05MqtafYONWSa7fN6j{00qxf>$g#3S9V5ime0`xYsz=MJ(}yFQPJ2Lp?xyUItOnYASu?^a42kH$=u=Q0aU;G)D(ua+>9<H%{z)~y>P1$&cU9=52+neuRHM3&!>|v6gZk4vf;?r9!6!|(m<~T&$p`X3W1YqS-1!eMwWcVpMoGf=K-pg*A34=cBS~EYB`9_k7L2P<2<B->^`k6!o_%PyiwYWeBt4N@sY>QxQzzZH;;UGP`T6Ypwq_b2oVz_fcSKpoGyW=6!K_rfCWeC<Q(zB*7u#ffP&Me+5Z_4x}9*vNS2mbqObu`cFK+y^RJm?@QFWSAqsuM^c}`U$l}bH2n3ARvD{@e82^gaDmjftq#}%h>Gar-KU=#L9R}lJV3;6Jq;p*lzmOh-<C-<F0R*RTm|GC_^`X$7QD>%^!ybf4-(PZ6gO9Zgw^NYukK?@1;Or`P=F4i$(ZxN0iO-kCb(dwHU=@v6e2H9#7=NBr{`hRgpfBtq{##AYhn>2+aNb8~g%3Jud?B!WYprWrOAZy3Yip$KvLxzb$_74z8YP&IMO5YS3tBJD2=pG(3<gLj;~mietnYco5&}RhSu>#7IooN*Vk|HdaY@=4G2#DY=Fkq@7;dvWFMGLC{!FDA?beT<KtfJ#{Sr~+y+rkuU6P7n)O^ViW|kFns-n+7DFIUl$um+ky}&~4UZ*v_<s6j@T8ZR1!@WrVj>g6EVeRpn68^H3Dzxh}5g|QYm6et{!mwCOw^@#6_*Nb;(TdK704RH&Gcd|>7~j>V(80S$2#5rrCgr)GHm3`waug+WB75ND5i`zEuVO+|H3b_T0^p3|$Y#i{0Gxw(FLy4xBxC5c%#w__P?HE4qB>Q=0?R;P5<3a!Z87Ud_E6r#V7MOjo?^G2+v%SWQ;3wwXzK9HV&qXRG(O?}3pmQoJg>V3gKw76Y(6M_6B~ZN2fB{~qj4pgm<chx+B35QIG9n9LvRLu(XB#hEOcTK3HwEkQHI7kIMoOd*Weofjrhb+0qH$Jr4^uc(un+?DBtVIqaF1qKurhR5}>8FGMVQWZef{*=Y80a#NzQ@v;W9J^OYjjX7e#6SIS*8aPHh?*$-jS5*=F5=OG)<(Q92O++9N4DK<o(Z*z%GB~VtFi1U5wP-lRy^iv)1VS-o?)R`Y^>#VTUkh4{?n|ivt;q07Rsz!4V1L#^?Ml8Cr2Fi`3GfI%_DsG_}LN;eY`E|z1pLm?rnST0lI8idyqrTBtm*kvkFt&_4;VY_T(~u)$4<c>n{$RkM`8x4HMUfS+$B3peqMQXp1znuL$KFev=|s2HB?#qlCr-Qo`}GUZS8NrvmnKq$!p!3-cK_6KbY6El*L>1vt7-R)G9<X+!5k?EU_bqFW?$6vEK&oC4s|a(FiV^^z`zhKsidU9h(e^gwfHwfRDA<}5o@DXaQnsmEX!(-`#{S)!5xv^y;G+2mb57`rKgsHAh-nf0>lFN0?~ORUcb9@gen+y&h(o#P(N!J<3&i**QN{#`6Q;n^`Y_tb2JwdUNsuZ#sSjTJdcD9orE^H2I@3U`rbm(oMYC&-#(xk*oCn%7uniuUfh^b(Iq3TmZ=iUh1@Zoopa@MbIM+J-{A4ra|x*8>s2eNy?&B;o!fV!0ooVU(k7v<@Zp~k7~1uow$!tJ3NaB{4x=m*s~@~cnwC}qlIs=Jt;U_-^Z`CRJS=EjBQ=pdzUQam*&0n|6C(Yb(uj11maa;Cx<i)`|8<`GQ6ljL*qXt(u(MmEHoy>;IMA>X5)w*s77=l&5h~TY8Fp`k&avVq?q^a_=?Saji3H}^xhD@+4N3$G$LG+wt58IA!(CDOC}VbP=*)>&RVi4bz#ZWMc7XN)7%z@IP=jUx`KycvWdM#;N^RI}a^CNy`<^J1=%64O3WSXranh+)Mo*}ns}W${V#=Pbni_RvQ+{(UNF#;vc@MQmIsY~FnCg62h>!?nn3DdEyic0h-}#dyOfV!|AozKnRnzqTR2*nn9#+Fa1g;LaPS;C8!6YDzS{Z3E5EiKzej*D}Il_<!ru4~N2v}Ba!|!~VOx`!oQ&F9(V4YzVoY@7Ya0Hf!SanjFBq-PvsRruvC^SfTIC%9Ez_S{)3ZULk_B{s*Gy$=8H=E65F<B_aV7MoksuPoXY)3)(G~oy2(8Yy=x)8%Jmu-ckf@!<NQej(A8Z>R1OzOJF6P2NHF|zPFXKA$-*XNNQDSEFpk|viZ_5+)sM+l|MN5SD?HGu}uy4g{!Qmt_F#RVv=7;gc3)iAY`GWe53-eHZH@Q#|Ijz({(N(xVhQmgY$6R%@=>!WI2(QIiiGD~441i*Fq0YAKx1}iw!<;hVo53~JsxkQW7;na<_I%;>71i~~qI20Tp3`L4MEk%xY4V(ka;Z{@Sba)>felD2l!4jd@jk?h^6O&pX!$1KFX!cR)&Y{0MPndW%bu$w2=<P8Yucr7aM$uU}Y85~|AUOci5Szc)T7Ux(m<tiA%l@AIk2yX+f4~CYolY6)^WdD`Gc?@}2?=%L92gj0q#M4$sYF6PKKbuS7T^K{#5sKWX3KXEP8VH2{h*+lC=$(O^5*Z&j?}fM@1W1wIzs6h#AQAKI$<HfV>g{LI{i3ZC)5EZrm0O0B_Kz4{v4;z_uuS~n>PDMIXdP?2Vpx5aIE8l?gSu!VZl)V0+I=6zl`0Ix}4DQbH2}x3_eIDd<`WG5eMH}$Hq@OR8aezQMPT^rdw!uvmaylAdKJCqL9knr4hUuGJcE{KIB2*KM5yqgujRGn|a-Y@Hwn7e#VxCg`<?C#kzm}(A2sNz=updE`?0_P4<Tk&q+9Abbp7>7f<*aj1)3-g2Ms_Kb~Bn)<Wu<6rEJT)T30A3Z}3<Ws1)|Sug{`%EwSpbdP_Jr?R1=bGjgrlKRkVM2rm~k;yNv<#FAASJfHj83kpm>8<*DW_4zwRL^i{T(?K>IX2_d#B#>y^u2rD*G$3=Z8A!8KKjq7oRBszY}agmC8f==Ath24VMPVxZ_VdZHpA}6&_L-w=<f_49jsXRl%a@-^?pWZLqjul3YpGlkM>VULjAK%F-;U`x?a>Zb^q2rcmB9srD(Y^E`<?E|Jz5rcCsUFnA36G^A+LdgD&p6Thr#(4dD;*h=@o?|7?f78W5*cA|oGZ$WFJQ#UP%X{~+{#&*gl6>HPaON!yC=yW%nE^{z1^QNs5a=%a6HEG%>b{5T^J#{iKqObKa({XEk6kSF;~C#6P$Hv<U>M4)ptoG#MW57{Y{JgMw{@BJiu{GZR}!#N}Tg;O$=57$W%6s~I*Ar$cp_(Xyi<VV;tzDQy0B|B!EWRIjoSU~Qa3&nc#dltdZ8DF6Ik%<ZV-kw}2DSQ|aSi)IvBkTB(;FaLZKRWEZp^oH8TVZ2hFtnjGB3xKlHlZ@`@P;>x7v$z!ZxsXz2;I9y<W22ts_Za_N>JnXdsE_6a0R<g2jZy3;m0~IB2B9(IQrs(E0<asTx=)|CJGLhMV}{&Svo2EX;;?}M$pEu6%I?pddRdR1PTZgZvDATTx^tMw_Q`rNsU!1TNSoc*rrMst0>xoiNbd}oen<-`e``_@@X{(>Irhw;~nOm&idNsF!%Kw!3KK1_=$aDJ^LY1Bbe<VtbYj3|Emh|o6Y7S@OSv@a?C-9)LLFf@sNNVaE*_}Y)#q&1&zv@&T??s?8FyR&^{FDL+CwJkF;!kE~=$=Ws?gF2ICmxc)%DejYdtJDIRPnOsQ}{TR9mT8O#`nwtl$i(8R%8x4Pfj8H;9<9LrgXRZZQ%uv#Br6hLX24P#5`Fwn4LSGuV2+$|c~JS&d}%wZ3p$^%DdA8MGzCXIHi;7}{YVxefR*6OsWQ!u|vZjQk3=(UfsCZSdZhs!2hJUpaJhBGYT=fZfGGVMfB%X>j+@|-!G2g<oVYCLDWd$G~4`qr7pL7{GBIK#6+ky27e%UoR!2Qgl)^qPvO!#ji0=}gxk)SbF6Oy+T%eU$UJE*6xGx+K7pqIfV(Q$H}Ff(t0v=fZiIt9Kf>H>cLx>2N=s!_B#@Ysp1*qcbfnT~s%4ZU<bw7%+f~E#U+r76(u`_gGq`?Z1IEHNhpDQ)-7}tq{r<F$D+40PquxjY9+ptf~VBqY<D=7z5E*m?eWbD_%uKCPT?wu=g^J)4li3|DtRyxtVGAzU6pd==Wx~bI8JLNPCA{FaHM}!tn1MK73MAsCG0A@pcI9mQZ$s`%~wXpJ#S@uRWFhR6yU2EftwP#ts{d@gtqho6_ep-SNAbWAZ-n2;1KnMS^x)@x9oh^LKB`m_^vv|Nh{7??DNCE@RM-uu19K+*rhiOLfj8O@IRl3_R-~4Bs>qcCl*);#p_M?)Q6UKi82<kDHHN=lUZWRn*;DR4I@4bjkfSCOvHa^IntDdUTODV|Jg-S1*KAiuD;_LMc&)`)$B!-2Y;07CD}}PD1P6MbI(@$)2&Jdnh@K-6XGY1w(?RGX=%A;*4NRw!4sBw_S?8`GA&j=OHerY2$g8Du&){|9&jGXnbCS?@82qF*mo<gkJkNAN$K_;f$8aXKF<fOl)U^?OL&i3Pn)yST`se5vo+`6I**r`>IZ*TAe6+y`qf1)%z7u>_)gKssnzH*3ofDJgXk7ESTk~xOxw}QEJ!MlEdP#bOQtmcB)qRFesGeEm4%CSS}-NSR5FS>2OCFC7GB!LTnyNL;}bcHp9Sxs`Hdqa<EsgT?kb;H#^eoYtnL*UYpuZ(^62~tj;tUv#C>=G}G=<EB?|jRH-o5RLB*{X<)QUhQgf5)XI~|WHO9951fbCpw*Z-od<~(u_|5DYhM){UULZ7+XZtS$JwgbQnXq-5D>>=ImmdHcO9^cf+7S2<m$RmycewNlgVT<PX@DhG%27K5L;{$lpL12;V;@qzOW0F2g;){>(bQqu-SZL_?9--EQ~UGVEfu5_L}d(^Ou`DphIdD3pYEV?al|eU#v3lMH`!v>PF+qvEIk{&1QQX*&R;jee}S)4noUZHjcBaIOiO!ZAP7oi%kSkys36mk8#vm&Lx8~E_m|1c48D$W@2-iESbmQO=F{~$|miq4uLlrbt0sP=5Ro4I2;b_o_i5bw%c0jdck&8AEqP(&}==3Ia1H_y!K?HYIST9dW-xf4o?D4ed>b^$rPYsh`dOIP|DB^J>@r0>gdXP)duXqghaMumSBUSzl;tCqji;@uMCS?U=tq4<}#rb*yf8S+A1mu!$KK5=^TxGvI-9MF=XJ~>hdnTrVq?seSnAnF{{+QCd8n>eK_C{Jg0CNG*E=c)6uBWd~{fK@NhT*rO2qnm-#*0fS?1TFaRJRl8NNucsLr2<3JsLq@jpY%a6r~(NaLDB07dL))=F}2muTr001HYKA~rML`4;jKYuXEW|Kv=y)l%i`XgiazEJ=?2#iO@!_~3c9x9t?c`&F4RGC3ld&87<N!s(|pRA$@)!B#8dl_2e9NB1Zz?ob*>4g8Zl4$}~R4w$u4t?kqb|=RA%ot1S!zqj1oe`7j-8=srpI+!g@&~+7l`}5Q#fUETB}JK=z{$NlT;-~t#H-pyHbRJf)$EOPk|JwKg~?2!U1ndT(u~75kMht9qCIc=I90&4WWHaxU3ve6Y3@(B_(SD5S1i5ETW_bD-@;X@6OBOJr;_-_eN|ygkrQjRoXHBf87``?SZ>q7M6-F^)E^oKbis3{A)QgCA8pV~jdkD?*I0e~3`3gnrBGq(PqkEKjyfnc_Voh>q|12PK_J}H>~%%##t$tdYb3^R<d=<Qj^(!S{=jUlmEgw^@(r9b)Gqi`%HgCKOF4o6#`{ag-5cyy<NKl>h7lUj3D!#==!QYAwNOLEd0rNU3p=PFrBJ7EA|pna)&0o;_XCz|UakU;4shYUH1(-2>!;QT`vYdCKLg0XN>@<4gBH7$6Z1z%Qqh&E+9~%0^IX93<6;TX?mTp72K+J&=pee$h5C+dTA(k&Jdt)rMUd+%2WB36igp{vXh^a)9l3Fr2jw*ovMA_D56TAA%(kY~M`Wb9E?VY-*QWe|ffRg}2}j+^9DhEm&Dl(p(H+i55LGMW&7Lt&pSR>Hk(n9S%()KL|0Jzov|-wY>~9T`I2y4uO+eqrLUOAuL=$99#uF^eX!*5N<DQWoS;6G;A(@_6;Ap#BW>s=z<+z<ZqmQ_I-!;UYo<LvOKJ*4daYiiIdI#l7zV1-{yADGWror-1C|9;vDfs3oJ0)o?EPhj<82Zb4(DG%ac#MIR3D?XS29I!=;7FCv@g%AFi{chwMnxTfE5%Q}TiL7MVrYwxEPC=%QKZo58P0}gf4q~pZEusGg1a6Fk}v^;PpSz~AY8<DM*$IA7&x>4Gx7?-KK@Bm!-=kp{EKjUgh8N2IIrokW?pD0oFrl5#PHvROl-~BzE?`<r|v=e%H6q$1d-wEXYMo@up1weaAKqcH^e5PLj!zfK!L-Zy=X2QGOIi-F!Q1@4Tj7-mUNxl1AhVt7o=Ah0MpHVQe`h7M#C;9>Q!uY{fP=%S72H|teMDAJ|ul`=GtC<nRU$O<F(Yh4k6JW(`$_Ro^*4u%}03YFtDX(uQO4x(6t6kst7sUDIkyXn1v>9U3|(d+`7(E0I<!H(uPB$nAWd4%_2Reohn0dG!CIIp@1|exoQ$GCRHfp{e<>(W^Bt=EFjqP>LC8@=J}X3*#RJ$mr`^rS8o^n;{6o;nq6f(H)rm-9n1L%KEFxtlgs65T~F3qFNpec*@=)JdW+9kPleoeI*7rWV5K+1H<;#@n#z}=?19Odq$RM3_NjOYg6`uE20JtDslAAk$Wu|de?``IF#(moC-iJQLQ0GXxW|mu3x|*fa@=7@c%?QT4l>i={2drFgps#_;k?h5vNq$EP7y?+7pm0?Jg?)8BOBLINhw9AG;o-<4al~phPf}DX3I-aU@MG(-^`fm{R<2L@AnE*$W)_P{`V?b9R%uJ%F;~jf6Dd{><bhr!7?KcDJGkKuMF}BpAxO351RxPrYD#9H6d-7I#+};F1Wsr_HA_S!Jmf5Dc_;v`d1ig&Ioj3*fM>YwO2~^EnrQAW@~Q57t(_mQXO`dmb&De#7tzkZ}DMWGwz*J=R#SeuZb8+Z+y#8oH$k%RKHazmsdh8Q-!A)q)ZBUhaA=AG?-U(@H@YdW`_QMgkE~E$&pEwc-NX17E8TzH_tj|vdI0T&fF9h9F+GXC&!(npmw;_e5ik@FxAM3w0E{!v51ox-m3@9!!i{?^?4%EY|FxcG|+Lj2iW*0u4+q=pO|SS+;cO%Uv{%)`Gs1qzl#p^8<wY{*<-0BK6NW#Ztic%>H(DQDV1A>37m)(Of3Xi3kIsv30DNU8Et7fhXZ$Czjkkri|J!vP&&_dvcs9d<vCelNIdE8vRI^Umy1HPlV@kioKsv2f?t*>mQgR0%>O}fn{rh_(F;yv*T|woR_cqC6;2GewZE>9nt!Pc??L`QLgBvcdyt5}Ku~N+@UC@GJ%)kL3i=d#5C=dZ4OQ;Fw6#Y^l&}(ol{6-E_{K^D1NvfdB-AJi>NL%GLGwBALo7F94JkK?7V;dDYi4J}LbhtXXe|=mzNEoZ1jqn(I}R$JDn^!w<o_R#vuY6=giXR#J?JO<Lxzsw%Ur9>Eu}+AE*#Kh<%-Hntl&}lA7RoUHrwD@U=1f`hSo`lYKoIYsbkM-&?YfaZU@k-WG0s+=WRpEj8xLw_cL=ZRk!K)<}Nk3#y?F<38IzJD8|{;9}En?!lQs&e!Ui2m9EX6RJmlv&J;uJdWM<Gu(ft0Wu%E5&e$idZ!p_eTmPU-e_fYyx$Nj#*mN8-Lh4c#Av4~83gvlrCC~%DxFrp{H4)T>TGQp<V%_(9Vv$Ebn@ovPNOT2G`FWh6!fZ*uiHelc5<#3M6;r18-X$2*UfN`6%Jd>sZfncG#d4(v2$a%0+HW@}Ljad{?dH^5_gOLFg9yQ=gN3ZmJ4<C6gwidiwU+zjXo#|I4(_q-fZogDjtduchwQkTWdy}=e`5YxF7kpv4Z3R-Tpg(9ZTV(*LO^9Ge~2Ka4^RrGM!d0rqxT7IdHef(1;+ZOmx6{VW5dwlxS}8}(}c!s@x9T9%h*{*N(KBAQwZ<69Ie)!qR}yWhkuJw+nF;&A6V*|wG-hMV}FER)e8|Dz+xQK(F?kNIvYd-2V&{<Q}iANckMBfNdR*C*y#@QD-UN1|54G4WBo=2L06*M)nlCfSla(^e}6tLKSb^U6So!~Sa#B8?msMtBznbgG30VYu?2uHd^55}F%dR`6=?>~_BujwB1!ZlJPSb#wDe@I;%9uFtCPhe`skxj&*mn_dnWMvuCHJ7C-aQ*&0TSx(&R)rv&;xdFM6&DN^`QpHY!tv9qK$n$d&g3=XngbRDIq`UVf6(JY23eX~fusGrjQl<QeaPi|-ZPej<#<<^7J%ADn?09rm%C@qvGnQQk~EuekllxR1eTgsUnQOkT`kM9Nw<1=idtyn0RT<Jwvs-~C+9Nm;jBB`_-p_=kecFY)-8v>ifaJ1%ckrfoIsp9!9D(cmsMlv|^xuyHs|yUj6VHKTdgr%_jNAvFfRqtVyog-WToN1n8CNnLn*;i=|p7}PG=Pc|S^qIft^pK194;P2q7P|$i$+b@%*!wn0gv_zZ5kT!~H?0S=^<e#r+IP_S>gQCJ2X{WXE)SZ^V!eIP_tVynhC7c5Vh31>K(^PZfL|oY_+>2tX(dWTsGi@6i7sC%C@P=`Wmrr+=BT3-P6WQc))BDz1P)=TVy1Rb&yb6%F)gQrOt5@U8rAf5_r0&NxcBWcB2MDpwkVid)100lMt@c--h8I)`5;jpj7i@$)4HQOK`#iuj4>WX+f_*vy*Aw!m3lcO?#QrucR(bL>GLI!lMU@0245gx!?M;L}yIw2;YsA;X+T?DV(wF@a#Bb0xFlr289}ku*^;`mFcn0^;F(x74piMKyKM>!h`z2(c1s<qMX+VT==%7&y>KFQaaGZP1T;w$Z2~vEL4*>#{K_U@+?XSE)q~vOt15ZwLZ#}h-{@&#=L0+ymQM3$VLFv6Lriqy$@_{D;UanvNEdPo19x0i850Pz`z6E!00kd!^LCk`S-ajN#`8+H>3#3}U4$fc*mP<pl)#4S}3iN&{49~^S8f45NaGa0rnjax>bgYjeN6*pUn^QR=L}hLi5vnIc!O2K-`Rq>SIqN@ZvKWpaL9BlcCI5gFx5}ed|A4I}^YyAXBk}U|oH&<}LraDPKO`~5o6G|0MWqa!Xp@TnjSEHbv^Ec?`_5=~qLQs?2N)FID}!~o52TE`j~Ps)3sIZPYb68G=OJ}lBXDT(zxs}oX^k>;i6LE@-Zan4r7S_f>fZq%NFP41(<WAFJEfV9o>NPOv8r{KSt^^UXWDz)46govadZ*(7!nX#+w%F<$ayLqbb|{>tRIej?B0^{(JX0`)r}Ce;4%FzJ73kYOj?cA7yPZVmemQoj16`wUBHl^4b3O6;%Bzg!8gc81pKL}x`N2~cFAv^EQ$9NBaXAW4zkmgCLQj2@{TH{f!blcYNXtQweLLQsu(tjs;VVTVu<UJ&M!qiw+V(#c->=j0th#?B>*tRNV)7ha55}_r<JH@;xFy@15g~e(wi?jvZ*-5b{P3zg9PG0Z0f5+IYY2lVa7ybtK@9E#_7IS^<?@Zs$@_Kd>795QjrsW--#FX+u^cldJSBan1<~aUlRU{tHkt32Qu#ELDu-{ptSaUjuJw?qC}X_T^_xy;44z*B63QDVPCukm%;SbbXej9Op|dNK`gb05u#rC$_1Meny@)v+$ymGgRl|)<DOv@8Aj=1@@&BT2eNwfGR*OQ3K?!DWZE;pe$;=am3En=sIB;f!Ey@L7_b>vX+OZE4^<ERXw}@ndnjnJw(5y$!*ny)3}+SdJ~Y4F!fX?QmW_M8x5v^r?^oS${#b%fsjdob6*KPMXU(s81;+8Ws07y<0aa{wXuUlL-1)5#W(7aupRy_2$H@4ym!cb_Ah?qeIq6U$rW@};xv6equctzw)OCkREPLGGy+9J_qy!!+P@}rADm^LBjP=bxr<Mb}bHcz9Yxx(RWa<fwQ(m=!SDbc94zoC9RTLx-7!M{l)jybO>_VJzh$m_(3brOP#JZN4HS#hf2VaBckK=P~*>TO9MZO2Cf+GA!D(PSl)HY~G)eQWYI^>2@&av1S0B$2R6PI_j%FL}RePZ*6TXnLd7nt$e&HzELcZZm$u*iGkO|c_yywNi1uxf(7rVyso_+wUfIPEYr{X*bIQp2{_BGTcEj1EWcqc4f}91a-O=>!g8hq%YX+1^3kZJCGdA-{pJVH!f-N8+)7_ry_hwm2>8MxI|is|Jf5R>-6ojC^hG)lIf(1Zm}9?jmvy^VPVh2ywi~>ap5!9`WeM9B;F4%#bd|MC?@+Wy<;M1+o(xr>WCVJQtsEmu*C@KTwpa1VwhW1^=N40AsdiW$*S(`mO8uh--|1niIwnuPOh6>vH%SV2a)g=5p!J>*md<kk|`dmMw{3#2yhzk>2nr6NR&UI@tU$I6&WsKIMxC52m+zpvsU2J!qkE4}-kk!6+zAnA(l$SAMq1X`k{PU=@<hgro*zhV4ZM#gKYXdxL_b=b7}dUjk+&COyc!d}G_GAv9Pqkk3FDzSLQ4t+f+h4dYS-A@!<G^XGpMLC>;sPRtkrg+TT@h(WwG9f=bL8S0IXt5(hj(gZH^5#+!(7>giR=92oCE3THnunGTZt5jNC6fmxWwp_(k=6#{<qhdZ3b^S`{A^vdpLEE*iMr2Ac3(aaB>6ZT2J4tB%JeB#`pYjRXsi&%Jh%#O6Ihy9gOH0N~Ahi4$gR;E%=C+=$8GNR5@6A8HgeQwWG?Ft^$V%jaxxrl0_dWO_<ubdi<W)9h>)S{YP572|j<lpql{!<bf{A5>SQ<p)XsEp)9RE0bv`U5v{)7?9nY40BX@XGdFRhEFuhepj4&<>KbY4lXgS>g1SEJv|Xqk=g4-^r5b5vQ+bHAYc)phIIRGC-Am^EVTX`A-en5WPy20BS7trJSxUw$VT$W;_eJ0TJNDiIKtRlmU6fVqMTeq3Br==xYFPWmzBx5L3;t3Wu*CfD_H^fQ#fLJ@E*pkkYCzNXRe{fZG9Dnar^5i>w0K;H<JI3Z0K&JXWXVQ@1S!89(Ka3Dc?M6t;%#p&kE4}{6SF05gzkqUjSioF<D3eS0RQ&Ar+laoHgR5EYz>H(KZMgD!hqS{LYht~wcSGoBHk(U8blR!JObrsGnd8SJuS4b>6-)Y+`#?;bw&U?H`(}t<=XpCLxA3#u95ePgBc-T2ZVZA)%FS{dg0<LxY+9D+2o{)Rj%CjHc;bAh)2Y;_eF*>)ZKlJ5q7RrcCF_5*t$n{>&`MUm-$$UpYf}Qb45luqA&2)5hfL0KH5Z`*)rYEd@dB3&=QiP_u1H|4P#dl>t=aZ?nQ9jA{N>HsOzoD;-s$`w;qnw47m?<ifB?pDtae(orFr~K4A3jnfIG`-I0WZCbn|ziY)zCamhY&hYC*1AQ4;Qfia(!0)n@80u!OLzT3G!G4^yGbV8_{Y27*Y$Me?Ta27^U1YIP%Rw^Xu<2`uc6`!TL`{9P{>?jC}X-=Q5-iFZ#(^H7p?dL;}fTvww@{p+1KkvU@=9?{QRO)1V|@!W}5^((E2e%{^?A^NTJgIdOisAC%YW8{DwjDkLI9t$3oew)?9G0<A297>#-w2}G@9Ai`M@BsPaVz7N4gV?!%`?$UmCEQBiHwdHWG?LIPxmn*b$vo}Iclt`#4@?YYupkulI8Zg1<t_>oO>QSQX<U@=s+x;i^7hSh{+AdTw#=K^1qUY?XC(w@HM7>&;p2zs*r@F+?BWJF6Qtm<srb06e_8^l^d3gjSZ2G`wpAho(b;ga0!$Kh~!qr>PziIMCW^i!hYtVGaFnos_ynrzg6o!{bqz|<X`Vo>YK-p&nPinm(v;maLx!Y?_Kaq-YJS(U@v6X=M)O?-`LQgYQOPz9j5xKEy1~4fpCd%E~<%E@3P7aWKr?N2fY%g;GC^R=qsS;(;a6#gO&~dkuo$>^LKL%hkssew3*ntdFrc3<wi%3nUdzk#;YFVyR>*sn1ft^LJRgy@DgDJDDnqtivIL36-U8ps2@XaO!9}ty7En?u1y%EYk_*A;rzJd;V9b(9h#Awwp+oWqLJ?wQFX9DpT-8yI$&0$f3%Y{%e9JFY#D%@tEB;z10<r#~LO$AlHSUP#0b;f@n4y8}uB#VeDHZ*xKO_;>h$@ol&v9ZSRGQ>aCbk1L8XC`~<fK=3FEqeNN&88aql0K)HAzYsp8>qV*=&Ofmn4V~X@vn$vV#D;-&~hOO)VyuC<iAT>Y9avR2xUQn2v{84W0b!^<RC2nm%=$xscx2<lTLe_rp|fGrD`3S5$H5?86cxtDduAC)>$NtAl6gT)jokHU#3seG8pYW%aK@9J0bweCNSk8%Yqcg*~oS0hrNut*1u=H;8NcsIrp$~<L7?_b2uVTMB+^ZXe6w5M?;!!|HrjbR!{no-??Yz;jmn8tk~M?c6V=l!6H~Cgi>tSJu8@!T4f+tj&4wQZ4bGH@O=^Aoa9VEdlbY+trMXwczIs5`uvNHF<h_cqig9TZ~q}*`fEpP?G`wsS@p+6#bR2M9I@cp$ranc=6P{`ECBqg+Fp)e^R4|@p#%eG*p7qR1YZX0FQ-0as$pp?$I`{OkMf=`&flCc_<acW08@qrKBfDwAb3yKS&@i?YFp_sMCvNz4op*#G%<t6?G99ePG`D@|Jjzn-mTO@?oUh&!rad_bRVN>W6`e^yDYZ{2tFoS=35qUjHo_cBm(eyjs*Hi6%;F?G#!zY(u_vzLdKM(;Be$%m3%3Z1>o2YT3dzIW+&Y}T=mxUT>fzKMDI8co(;}b*Y+qScpDW*&@&e%0JLAX5k1FmA;(7(+k%r2chF?3e;}Jl1Oy~SPgp(HqM#*B7!=<8G9rsiC2LB6D1+eZA2RsDsm0KNrj&zYAvnioYR+fN7(BS;5bbbaus~(r3Bke*rs-!-pd^Puj*M&5_MzC}MC(kWrq<Lx#H`7A1#sTa-)^~>cs&#%L5PWm1qRaaA&rdG!17W%Po?*hbl&rkcrTF_>dP9zd4-J0buRFuO|F?KWFBA<$n>}85VRxF?WdX8Od?^qWFc36@SP|T!3&xFF)p~5Wd8?;1e`O2h)Lu2Dtl+(kE#Q1Oo!c)9y17ssEf+Y(kO8se(T5Bz-UBR-=JRP3VAl=r^R{Y^J$%0Vd%mYMGmm1ojoQFqH|iWqxYE5_9slU-=R!ol7RMLRw2d`u+X6E$Zrb-i|c@J820Y2pB)Imx1ZM@s{fEONF{ew1!X66g<zq2hJl5Xns&=Dx{g>MN>ibt?Xmospz2vBUc&!AT_o##-_78k1!0eb|04UcGkwdL_R$*z_vvlAc?tIDChUtr^C=LxVqO#(g*)%>9PnXgXdldVaYJh1?J!OywNx=Z;pbB-0*r^^=ZO#}<T8om)~^S$s~l@C0)Rj)1UgFWJm+EO;w3lLNU`T76;E#H8Cr#-j3UW@&djga#I@8jy=NtX3Q`W@cN&J-4c4HWU7O{Y98FHR*?g;04#Q86)TP;V3bS&2yHG&eKxTo5#U({dRQ8Nc7LiC<1#6YHLR9ABKfvJT%o5)z9D!PW6&*0>=)ztx#6!^9nq*rt$#Bd{fg4}Cd|y-!^V)oZ-h|7E-iomDxc_Ue*<?X@_r8fCWPg7y!4~HHz%{Kh587y<f#1})91YpQZ`uhk6aBA?>+WR|5u=F!iOFjVj)aE{tsf<|n+GL5zzXiySZX0bd6^B$L!{ZRgpeRg4{@LdEDd$sioN}MLf*tgT%2E;NG);_&lrl~A$58JXwM|ku)Qb{lzECIK-Lw6G^7|U9Rik6M%-%yT8uJBk^`Qc3PVfh3N;2Ncx@Mp)B6!6`;1jZ#WSjTUC<{0(M~j(nSq@Jpl!9iA3seH*oITd0o?ydQM{(TzH2GzK%_T`_-G70fTjD8m!3M%P|#^6z69YA1A3@*{~hojEhXPV)MrNP@ZH~Y6xVjA^8gIromC-L1G8uyxnD0AlF|3JWs-F|t^9$)92|sn2nUwsNs21cQkqzLu%*Z5UKf&Mgh8B<iPc&%BNG~yFg*1?DFR$T-;D;{9^0cJaB7?LOS(LnRi!n$UpVRw{B=Qt=e7Xcd)$ea#z0hyIt%OXu8UB*cqY{{3MEcm4RE-tW2(2o$eU_DU-(kxUdeL#!<a;4mu>`Eu;-s%32Jg})P|7KROkZW(2dI91k`hH^k@eh2FLZLwkxzRw6WB)B^vkOA+$SI(1^I~@T5CNy(!!VqvPcu@z&x~3S5uacE1+?nJ-|%+oGrvLVk0=W!Z!O=~?>Qw78#UJ4^(Wpsq!WE}%UP)^6HN-KD*2r)0fwlU_M2u_i78amaO3Y$MG1qOInQoULWAzM~BC$ipHDHlO;s6o$dnhGLz~rb=*{+J9x6mIR%h$qp@xgx{3(84zT2W-1p+!4Y?Os3+0Su(H<yN3q<RMo`1?VAYfw;Is#x?e(=`y4j5`$ql#H3!R`D3PqXmMUQ8t1nHy-2cYz3IMzwKjoT52KS1$DPsR8e1X3E;<Qq*>N4WjAKVUQl*Vj7%O4w!ly)o(uOqggn4-~YQaczL(coDxze1NFK%34;!M^FC0@!wUvAYiD3XQ1yBKUB1^1`?Loum%dbaG>&@(ezQ8T0WUQdIY9YcCa#-%p-MUCt^1S>kx<-YP&VijrITW;RbZu5;MXXh?g?0p(ppvNRsCi)Pzn!jWyMnC*6N>)(BH(FrG5)l4i%Ew4fL}{~jR%D3el#Oqve^ckU1xaO+ejnovW7Xt09$QnI)?JlKZFwFGtCaUNo&F<hon4Z@qV4w17sIDv2^xF#W|wPB`}s)0?d+iFyR7fB;=Lo4ghnMEs85wW7mq1JGnT}e%s)t3nenh+m)R;C5CMV2)a%8dT%f=OUP8N6_h^z*4^RT5FIhA@_N6H>07ujvoP>4|Rl?!??i){NJM0LiHA-<rd5Sw+Bhv&17SG({^U`hFbMg}ojE<RT*zrc$9;nIc%PM=ai?k`{c6!!W|KU5d;bDAf|M0pP19d56!y)7KR2R$9r-!k3^=WSi&fg(>vcUgg#ka@Ha-oF-Y&V?16@II66FN=`W@w{@neJ-_FgEh0$!!@ng9*J13OkO?f@D>=v9OyCx`rYbDn+SUkVIwuDv+Jb5ru0X{5{cnISVFjYaLB2e+jQHS3NQ`U|O5ItSGrKiuQPQU35gSfJnnlw}-cldxE`+Wjk13Ek&1laDv2d8GVEG|E+jpR?<E5@GcczSLRNePpzRpw4q*(?M3DgVK7@>I`Q2#G+>1>G^+GoFU218X{ty4l<YqCJJlI{!|0nu{{Kj>hS0SkQpE<!<a78(XooyMs3t4%v7kl%z@E5t`KVCoyl!e0&4-JPtz_$GQPxN0ILMs>JU%9>Tw#>M(@TI{Eve-e>gkVi!;BGItXaX+hW&}o1vTI3lg$}ktrb&S`}gd^gBX70pEeGNb?<$V@E>=f{^mo_BI#`XWG_NM}l!UJPQAB1V@9K|+8M@!x116-SnkevN=4PgSx>KbrmNHEu%@M6%K1=qLjBs=(W7hUQ|2N$HpGPP0xO%y={r7@Zc+0(+c&W3%5(bj^VNnq7k*0J`MSb|;3-~Y$KTcaap>ah5Um1ho@=>dK$$gb<MRstyWsR;aa4UT3#T#Gr$SCX7Ka%rq6NKUgih%qiTw@Oeav@bd9r4OoX_1s=hWx8HiyMjN642pxru~^F(biO?Tv#KmrBwk|;^y<(vnp>z8=Xw#HBnj>oAtiwS4}7Lb!SLKlB4N}U+JW5B0tHWO4e1`k0mJ$Wm_`Ti#CjT!O{z%`)%M5scyC)G+>%&of4~lrg)EM>UKu;q=rnRRk#*|>flv0R9+cFPY?RRlO_ljLA&!(8N)k}(R6WX!jZFVrCpcKby~TV|(DC%PV%_$_ed1w{d_C2$2$qh7?J1eY01l|!{sF4o48bb<QIYUO66KKd)R5DW-18+^Deep}yCaAW-GsQRjKpe`BO7?T8nt5s0YmjdNdcg*mzm#b_pgtu5r~dr<Z7b25=(;-#GYJ9eKBPKp@MygN<}BujuVJ8Zk@2OSt#iTO&xl?d|ODS1{51@G($fF7TbE?36s|-or7T%&lP$UpYTL2pa-A$oVN$xhTgZK<N;IFx0|qOR#JVoCcO>fT<p)zg^(_Fk|wlL*i5P!(1EIUpZi)ruC3$ME6ia^7bR+pym&<^Ld$blMT9dn2hCRrh1cuIrYx&7z459nEE3>>fRn=8`PvC`lOt5egGwA4AdGT*Lv%%E1_6>O{TS|A4FmFDE;uYefFh-8PnUHL23_|&Ds^ZU%5HxTBavrEi;+$toC<1C(N<{xL`#PZrcUOt<i--<Ib|9Y@sziAY!WBURG7Qm;cVnN5$c2z9`rnN-XO$M1Vu+1!2j8g9^ANke8&AQIhq=XFbblJrzdngj(hgVUg`-8NND|s=%Xv#sG$#H!|BAwan^yra0Q)fg)50S1Y-T>39(HPR4qCee1NMK3w0HIePS>K7rEG;H|78}jcd>H%`2+C*8ACqT_a_GV{B(j`qSOde%K(6Mc;)qNTK88kObI+>H!k&yvbdo0Dn$RfaL`>0^o~|1#AF;NaQoH%%jaNHvXDP_ByvFHqM`<j0mY$T)Y-?U81v3NF*n~Q)Z|p*EGV7<?(fYeq_{|EO|r<;-oUQmy{_%OB_G`xag7IK7-h!|KNtzsonxadbnM-n>`2g?q3K!Zwkj!r`v<5)`v_~S~R!J<w^uwD8WlsCaJ?g3<H*y{g=<LRYcuqC8l!vU&0Fo*U?>zo-)s+6)0v7J%O{yH3IrO>B6qYqbek+@?aR{b{seAx;)QVb^u5=Ua(zai~`3bFMBYT3;|#jG|3C+J+on4s+4(ru_b5do`7j&giF8(fWwV{!MY01OpBsr9qQRxjk1`8KRRqSN@3o#iZ6)kwT_7C;F%^0SQYTW2$Rq0O#E6@v;G#e&Gn%)D;8?QiPocnFk7ULP66J*&MmQCa@8uDXLQ4)1;d->k?ds?ihlrc0xLi<bzT4c-SLY-a&%ImpjJIRqn)JiHq(C){>tUqy#OS9!HDksO3+UjttXOa^rzMzybz+JW{~#U(!b0uBTisCr)u!*in~^=)AXeI*MCj8?H}4Ox3Rp<eZv4L+wO!oxYqJ}K-&X59+`KtUY<=8*ISzvQ^es2F4|16U=GP<2rY_Q^{&9r4<X)4l{Ee*&WBAxHB@AVLIWGOxL!vWFF~z-kzq$qY<I8w{D^ME+ne!{1R?EfDR7pSyR;0#l6YB9ems)@Pr1}CmVqV1;B`G;)9?lhnNNNiUSKa3=(ba^bu6FHBr{kv3EFUAV=?{t)1(v{Wok<E5*U56k<nV1c?KmDWupHP9@qB5>iwS#{_Xqvo6||?54<L8gn`BHp^a{Cq^;uE60PWf!HhWrMs_n`71a-|gMh43SfT>G)<cpsc8d=hz)j06JpopY)juR~g6|WpzEHkLP}#FW=zGoJ;3yh<boB;S#li{3LnxkV9e7@9!s5PkRVFyCB2|)ve8Y#0HnA=UIWMRacR;3=MGJn(W;Z^}40}$ikO_4;`|qj-ngbv<kdtABxHE(9J`>&>#x(=#AQ_<{VHITtEo<6Pa<oX(y@4ndCKt6j!X_C5Fl%(R&_HVoZ}bxcln`GSUolh0UWZVNpOpk44l)HM%<M_K!7VpZv{G#|TQUq=q^)jYH3t}hQP&mB)V)?(PoU%;nc6g;X~mzB*100jD`S)#xs!FR@y3>NMp_P1f|58X867u*M}Yd~G5KjXy@M3T-aF;LSi`!U`-IsaaROGrzMydt(zqpdp|m3GPPS(jaiiJ##>(DREW6Sb%qXSNh8&p((?8J<$~^-mZPrS0@(=+FyL3)6vtU-Rjins?lXgd@v!O@F{pL~~=<7mbhRa`YAbP2X13qE;O$xNa9Qig4z|%{qkcrXq#;g7_UT;T%`=3^8(hvV5+o`3N`qaSe=i!|N5hU1yO+vO*(?6AZ{dp`kU=#^MR~sbi(zepOM;gP#^dSTR1i`mqO9`{y1vyvrD?n~WEKuGAD|V9enw&je2aMQ`AX*oeZ}@PLqa<j*Nj4Sr6qYRgAK@T7NUin3Nezpzt(D<00ka*a;va46ZOZqheMH+vhNr_(&lWDUOhnWF86woc0`@8`^?N~frH9|a5trpY@FES&(m?b{w07;n&*L<z)L-?BFgKSSWax&g;Z0HP%J%je*&nL$)`*olfNZmZE{glM{NE=ykATz<Y4D1Vh^QAjs>_Zm%8-ViL#~6S2h~xl_kB4pCyL+wgMeV2-Q*OtZNnS<up{|9g>(^7qmBOh#T?rIv)a6r26RS3tA4RoHRniioz`sB%F&K2hJzn<5Xr9iEJhxvJ!V(gY;qYO_^+TvaNs2D^im&!f%!@`3B%K))=GB#!MKN*A_A&d(R8lNpGG@%6jB_?Y~r54Mua;76HPOIajUhsI$I`i9rayZJj0aCt)!abx7(nojJm4sn3IvDRR$);9oH(@xY43?m+ebKDW^fRMdnj`Ht-E8TmRb<SE>NQbn|}P0<PW0d3zii)1lXA8I~o=@Bj)ZXGe()FY%Z}bGAivPE^F?2IbokD*;>I(p;xScs=oKUbHPY$}j$;Km0qsUn7GqR^WiZrS`djNgn?P)fqP=EDg?!{V3kzUiP6jvVgTJ>y#*AB=r?3=n+LS3u@<)ld|i@C_iCHmcyQ}H$H>&+q2jXMED;%0~GV;tY>SdrpBbE-3R2q4Bj-VTN*CMMlA0qFDPoJ4;hgQH0sFZbE}H?@E9}33V#kAthbcH_&8jeZD(z53&^Ck>NaxTV4qo|iBS-5?4`_Y+cDXula_77j^oz7czK12xZ;-O6&2>x!q$F>*f59M?d*|x`W(I_u6)E3hut4Yz+Ga|kiL9{AP~uGy(<13zM9P`PdSI(Gw~0h`V0lk*(tVz1s^&@ds`~8h|uK0`K$U%*%#F@AK6`BDAa}bkEt=;|8N#3L#`k2{<XmfRO!&+F+?HXi}%0_&L0Ie$^=dQ+*PK)sFqIYvtEq;=DMvNv{dzAcSxh72qJ7^;I!%Jq}|n{Km66YNNyz+ZOw>c!yU9Bxml6!0ut`w(aR|um{^&~HFWJ~@`69h1W+j{afF_n3{vbuusI&Q%y<GT`?d%IOOBbGHD=%eHLt0j6-%eC@8ODW83l0`aou92sq(d+D-r|T@riJ%8n#-l!m#0`!$5Ztwp48jEQVvFeXDcCFcF`<FmR7g5;06MwfCm`_a`f-(HJbl8fqsb&OeF3qxOKe&bb;);U?y;W$RL`^D^unYi!(zX`4Py<B}}Jhpb?n8PyHsOyAOeoJ~AC4k0(-99dahjN5cyibxcHK3RdF`r#rKHgc356T*w;;nyk>C*7ZTbALPlVv1%Fr}sG+-?DaGd#CGT7F^hKjh%&s*a-maxks9ggOr1bM$*<Zg&Rr6<bq!Pd_9r&7z*{(`6^`dZI=(AFHlH95u4)h-Cfh51s$e#v;Jad=2#R==qD}6FpJ?rpJKgC<mFV6--Fa{`I~l;UB`O}DLKj$ReoFHy7!-V=tRe-qP%NBnP+yPEDF)4p(`0M#7FCYjuq6gF9M8bLLUr+mXRX|4zuOPv;d^U*a2RIJHsK9VnDpP1P4%*o9GzFOjND$p%q@-4*x+H?$ItDH1ciBt?U71uUR48{PJD;|2s0+!Sg%qIk0zjtH;*Zui!Cea->NE?)i}db6;pR!+Lkpz8X}svGa7GrL9e2oGLU90an?FNq^lGYy=C-{7zsu7x??J!V&mhkg^oD19KnVi@amLo7E7|_9ay<@`?)hCylhZl?x~0&nIMDRXaWXtNWw9U@AZp;wi9%LPs^XQT6&+IH>#A6VT0ueOAtYa+V%D!i&G-|ATwFR-hi5)yi5pJcG3pI0pL<WZvN045s`<?A|_0InANNn+k-m<#=1wIF!Cz$o<3iBEovWRPC*6xs62dyr;tI&Y*48Ds$d2&qhf6)H$C1AJ6}&ckH@;S<3#dc@TAjb^-i<USJrVEjA^ZmcB07@Z;~qb4?quMkcuro{x%DM%hSk*w!H|mY(|=agXE6a~qj~yGpqSy$=Mo4l8@L)d=495&_r^F@N>LiKrSspB@^68$loJu{;_hIzs;}muU+!8sj@0WmzB{r|=M&m;9l&>7^79;C^G*^*ZJ(sb{VMRQQn;Ds;X_B2fTAkq!MxMkhDyKOw{IH|ugo5=3PuN^#3qPAd6w<-qb2j7D=Ytpd%Nc46r{to-j%$B!HV-!si7hEgno%7^l*M{bO#^qAQkWu6TGQN<7AM6>eGCe6drMFdQB1xE7Gu}tNJ&TBVAJc=|#P0f?>Pz!9aHF;qZmlCrj{qU*Cm3Bfp1>G=!7Fa+#bd6#)kwgFU0L7@|R?xNkpjz9PB!JEAVZKR2Idzv74U)Xt9~L$S!N^aaYGLjsDwyu?$7aoe`Lpeo3f71f8Lj9n{E>||BG5dWL?y()oAyEZRkQJ?-`4lzNUEO4H2r)6o1Cz&QVWpT5DCVUDiGp{PmGrE3)qH(E~hvwy$u9Luz}&TzA#f&5%NQ(XoC^Ddt`4^F2_iT;U5$7H%TaM4A8-EoYAVdN`hyW&U^Ask<SIfFV^zY2h-AaD@`wInp{Ybz_?6wKH5W48MgKhEdUSeu8^Qd036)e0NxD=M>ejqe;Hv{WzOJ<`RMG<nre7die?$eH1jA@?fq0`q+;#B%o5GRxN$lbMGlH0m&58umCLfrJJ3f@K&<;n7)F|6{O633(Wz=<8__{MM5NF(l|=a#YTLuLbI;fQy8ztjVX`MqI`A0jb?%kk(F|DAHWQ1rK=KNM{8a<6`Gavs&}a3#18|Fp|3Fm%Kad|k;oR$cZz5fuH2L1euIpNlqSI&^bUW(xaTrx^(M!A2?BVw_F~LbTR}rCBz_%*~c}2vx7}V0tVhEAxpP0Jtj`j(Fs6{in5Z&ID3*eEf^ps|yNwq6BK-Yc7Zv0IE2Ik>AblTNOE2Cc+5tK#5wRQhQ;9@;ok71%#7#c9AFJ2Hu^}02WvUazD;RK7$O#TyV5v{hVj|W(FsmZWP*!rN0cr_k1nT7XZlx2+N^>Y!`bIK8njih{4qfn`k6V&a|Swl7aW4{C0hAy2N6IHi*4hVlPU>(Z`<iM!ukuK?6r-JjL=e|T#@f1v%@6oDFG0%$0w-%pB3pbioD2aylHQUxI0RAdfWCgmf%#Bm~8`7l0HlZp~9S+^P7qGk<_|riJDecSLh3Pej0F%i|aU}aMPIoNo4#>6a4zsxiL#}p=kHZKdB-NsqK~#zpa-nSB6uVU#Koy$Ku2Ms7*+#*FvhalN9NeyAj%xRs&Nn-$KxpNM^ON}i3m3W@R{1>7&n+S&shb*ItbPF5Lu?ltP$2izsXn$YKABc^vbwZMzpjjVOgQ?Jvk$$4R2$9BEI^!(3h{&|A2$36=;CDiwMdWm*@rgyWT0)Y&cKZ8?P(sS)Gq!FNm0%{4NC-LILFKjO&PA9DJl4c#a2!#RbESC>bE0LqK-%_$Hum4$KzQqA#zxhfealk#*-=EaHA2{9G5#x;&R+eA|X{FPlyAgQ=et#wB>pR=MxgsgJoCd2-}VYc(w+7pW~1~g`MI_0Zrzm>5iH}K)Y~mK#B8xL1-%YLQuMRAqXf+A1nB1BXF}@wt9h9*z14f2ixw{-Ol)hG#%Vq%N@UC_}Y3hh!6Oz$e(R9#5PPkvV~9Mk`W!>yGYliLNfsca&wUYe2|p?pp*YQ|G=Eu`l<0Qc&3q1sm)*<?+!hEnzW`7A}*0eG#U+2%wkql7<)<WUMI_wo2R3>#S=-bb<Ag2ch`QpMa*QGsz+6Fsr*V{scbE+|MUxyS+;0a@+PTy{;nBXs@WPq5;jfGIa^N&;Yh9FmY}dqycTf#)}^Wm<&SoKnT8~!!83k6o_U%<u?sV4OSv!RzUpStMzR7JL68qGD4fyjvu{KQGMr-i8NsjMg)!C9!|FdX5Dyluunmey1rEW-Bkf4{;ArVFFO4GjTu^L6k&jF9;k)WaLRmbfowrGc5I>0`YGR=5t(SW!L*(hJC?EsClb|0UJd8!7L7Yjd(^a@(D7eqDX$}uL4fUhWVhJOpX-Tg~zo+rrw5QJz))fJ`o_yL$lR1P;q2WH-c>D=1^yjySb8CM~E}dkZrsC?6oma=6X_Mf*+)`*7YZIEgDt%{>6cKaG<j~><7Kq-0k=>hEj4P{&3|dS_)FCH_=^uit8Q*IC25Z%FAuT_JDMi_*aqC`g*G8#gg@z-plf}rIucAAsq`nH#&U4=g)vqpbfE$Ou4k+2^*frY$dLE7cbuF{?auZwTev-ZvY)!obclYmK!nX}fb)*9Px7Egfu1KKW=~dmK5SKgUE{#vcVj=K>A*J{o5;L1juuDULFpAJchk%yt4<^8bLHd}|71~D}dj8b@aznaxf>iSyEJ%4D1SoRG-^r02R2MwbXo2$p;c9@}OU$+j2b-;?o-w~E4UC%hjEf@RISMb&2VhAO@S9YhM5p8|z#zQ)>Ux3m<z<(sjVs0Na~;zLEzmp{j@X|1l;9TIHe3zILFVe(SgCehc#s{~8El<G>FrXy64(1X8XvBLU-|`l!?<sh*|rfJm;zEAuC#t^V*iy|&t&Y>#*1s4(m!Byu8tu1;at5l{i*iY!IPxnop%2o9f`wEpcxv#LTH*A%z3gC2tHBQ9<&Z94BRef5s5hmxJ`~HLQmJ=T~Qdjg&;-v^98e2(*Zd9{pFwCc1w$J1QLzrm|3Y-Vt#+1QZU_ZcN8qJTVO9I(X5gA`OlyheYOmBB7IaPZnzR&)irN3D<x52E*-E6{ZbSWDN`?_t8k(bY{kskqtZWLk;hiEff9PyFHY{E-hi+>!m(1w-E+=m<+ecIhM*VPN3APr`DI!8l>sWFMq^V8Jyy6AYaoTH<oM<(TOj$5?39&(3Df3%VuxEbd=tpWS9gNO0QnQNJ9$(p!wKwe)LVQ40;1t5s0Z2e4pqIqqO<{+jA{SvXUXl?s2R_1Lz~}lgaIqJj>27ky3X#}3t49fAwo9e$^!QH&2P+<FRIhjG_#JRdI=oTn$fHrM+8Y^3mSkmD>ZuqoG#|e#Y4C@QSwooZ*in#_I8y_&!&OQ;|o^zPK%7p%?J;Sw-v&*6^}MfhmZGAV*(56g2B1t#dAa)jQY@dBCJCom7dTD#rAX$*pL{Br9$_OxJfh>ZF9s=B2<>#5n@Re@Zoy!Ps~&3=|`*l2u=!+ZSaWUgCHGNUc9RuZm_kfBZ@>=E6zNh6{)Mt3T?;;9m-DlAV-M9D<JldtTyrJ6B|kCL6{QTB=t-qu@%WR-OGPl0$E%#2s`)my>oC;7%m)uta+pV^tE>pt;+F8AjyXMrN;KEgW!Of*g;k&Z?QOHbLm=RfW~!EW1N)r4D`)xb2<NLEVAVe#25xStGMq1cB<3hxGr|QNCXgq1!cen@;*uk*#<K{(B<4ove+xW{{*Oms!t`i4Z?4^VDn=A2Foi`5#>DL3q<Hjir-SNLw(}xpgtIi40w69BcY+UU62uw=cPvLc?O_7C&gNsmSpWP+h}=7_Q+q)#wpX~2KAl<jFQS3Wh|qmVEjoB;}L>V!g_v{Rk4z8hX!Y%ptfX=+r)|eFDg%YxJ$s3=!`E$A-1v&&qA;ckjEg{G{{6a*o~Ky&|HchVar6^8aYKabW{UJ5;WZY?(px+zE<?lo!8o+fvzD^@}9chy_y4M73UDv?E-?}098;z43UX`NB}<OYWN^xGOEqmWYhkqu?O|u6Hlt7*Vja0_;GKYV#4a-lvFn@_dl?6O5wxC??>Ct)r-brBR}Jz!%LH;1T14o#-!d(yR0J@2WysC057}*S=biO67Sp)7+66N;spJbSD!drP7y#yytHgf7G^J{t&HJxFW5ms#vdp?MElR2x~@jo`iAV*9-=Teg?Sbj7sN{bxVDe)EoIaaUd>SPRPWEBDzAU-t@Ehc1U~#Yv5PRu(QhXxQl!;JQ&KO2yOGmKT%%|IytlKGcC?+Zt5bS2xJE6GP~Du@WJ-FEZD7y??>MQbw#&HOUYd+ta%qC3E$}CMfJU&NRMScoOF$aG5aznvptEu^ciG1aVX1uBr1Zm>&2}O?gfk@+0(3^AjER#vGRm#0F6E*^MhId-sn2^zw7c^%1<Gl7@ndLtt=ElACZA*6Z0=Ys(tx-OOuV!iD3`js1#_%=q6UdJu=!ympRqbm1XSEpFtOti2^I7rL{;F}<NM2z9uk%>l+b8)wYH;oxa}6H9NRDunW(-qxEm{R7bH}l3`~9dgMO0Oc4|hfbCb741evY?#p;|J6yvs>M9YZ@swd;XGgTS@#s>$1{;?|OMa&7&a3WB|cjY`tK0C=jH+!6c9pS!RR7RwG#vN~p__kq}2YC#}ManS3i_6~tok8QO5z|%??Zm~~>NrLOOfewrK1q~xchVc5mybfzZ-4ymDtX)F_L<fi?P9=jqGW54{wwP7NjTjNhyCKtNI5j7>Wxpey67BZ<0H0nJ5fMDP$A7PRzwJ>g6zavI=)YC{=nCbC#s?3QG9{o#>UHzvu2<fng_HgP@duh3b@Rt74n;<o~caWKd5+j@T^%A?2C$&VH!PK^Z(Cg>x{e|IRNJCM(%yhvd4K{Wb#Fc_9L%I=&-PGUgDK&u5OvF(C%#|-T=;@A8ZzG7~;xU45?*=EKS!C?`dikY-NXUXR~(1T3=ZQ@g&Y*TeP)>0e26CCOX$!rhq5lB^jb8qp4JiN)O_Sg0Bl>;fiw9adhc?goZC0QW#`KdgC2I`=OfDrYraAMQ6(gYX#7{{WY!(2(K1Gp1GAGW>f%}-cLUntVjJ<@)^#?^O~YbdH$)d-0;L|ij~T->{mazrCW(l_0O0V2})#NGSI7OEXXE5jA-Mk8c6yiV2ypDoPzYTiMal!F-Sv7jcEk|qd)KhvC!~A7!@ag_@6>C{SYEJw58>V=iZH=uWBl{YG)bTei>OPxTX|w`U0%8o_#`ms)c_Nu8dY2JXH=cH0n31xt|KOp2Lb|M2s%RE0U?gJ0t<c`_DjlmI~$nwzv-@-2sH->Wwaju+n?rhhS#rHj+WzuZ9&utDc|ado;0m&{LUF{;xMAHxhnrT#0;XO04}R9X5gGgu)_#>r!7QEvy&w=`;q$Fj(a#xP~ytq>ixY;bxZc9YV_$nUWVcr~n4rKbNpUDh_F4bh|(Ryr?M=0mgakhWhE84FsG7$I)qJxHph7224<8oSCsEIwzOcuZ;>S=d*vz0Zkf)kIpKTEN`qa9Z64G%{TZbd}5OWN1z^6yrM7b8C0w3>*822_8$ub&E95E(n#?uoQkW8WKD#ZC6>k}`)eLci)->Fe`Ffpms>DWi6S`r4#JsBLq2Zkel~jR@!P&TD71beTJiwSaMl+~iBCjx%f_Ubn2~!Sp(y&I`DTKXf8!C8T}}H7h)gLXns%;pPC*yed(bx!g-GiALTzZC3ggPY86bwa`t823WFAYma-|2fbS55Q0WF=oGfxoYy7*8sPOa^bHuBmWFm>U`yNBjL_|0iQ4sev{nHhM%x&n2$vROCZp2Xoo=*BfRcL|cqvi<IX@0G$C)wRRW{%{u<HXpdXL+f#)m7GK{&&n1AhFg~-7(Egi;y_=);CO1k4^pEDIX<X3J$aI8iahjrBR4w;X%*v!L~xs|i+?RxuoFx2)@Yu5BobLTU;#1se?l?*fmt*2FTN)!k0qOOuD7f5ct?`kwIP}RP2J@XT$%`@&N!SJ+dxTCAoS!`SBQ|Sl4xOM7m`NhP6#4Z>P?2&owpJ-k)9G)pC`nK;2qQt{tf5S$rtw(=JGGV>DTrPjzp-Jmdb;$0wXUkXxs0hjaGV6p~;OYY;RlqC{o`z$T0{59Gh`kX*EUqBG&}giYly$?~PvpXy|<wm_3MCUZ?y~8J46T+Xi!DEIJA5_2uoUc0okF;hShk@O{CcZP85Q<BZ8Al8f8m1xJ*d0+}N4a$-J1kIG~vAYznF3hVK`Z<d2HTyn)FlEwE#yV`uUyT212QQ`iWehtd(gb0Jb5ul82L5YD|Nd5@covA=D_K<F(-jSM-F4=9|6No8#JGwR?6x7ryTw9X5Ajla?F$49{i!n9`j0eRo9DD>GPg*s9)?T0L1+ZM>qwcX&o9t6}c=s^;TfDvxA5y!ipJSraTXTV4$--}3Gqn<PyK!0Yw_xfv=~-V7aMhC1v@D&tkvciUW*a<}`c_KHR@!r!bXOd_gl2p%D9Sn1m90ePe?X!^9=!M&nq{Rh@@_K@AbIqkh*GM&5e;3Qr?JS7uHfSaW5x)87|Vs{nbZUgLKsw;NqfuYru~=7n$yNoTC;+<5-WdgVi*^8rk)jHHbLlpu>_?s9*`4oD{D0c6`uoof^lG7_S7tM#BNr$l%?IxyDp2(uqT`W`RUxW5tlhUZwf=>&52V+xqUU>-uctj*6cGdv{rs1=q^)MVPv%6*+mr+^VUOO#HxgJ9w)VDd`<9GH=)*^_f0l8s-HFDIN*Y^EnyNW?3er#O{&8OZPF~`cEcB>nQA2~bA)Z2jC|<32BG+d*jE5_JpBQDAX(kjNTq9P4=z8akazv6yI?WEi-Z{eJy@^|w$7>t<H6QJ!xiDNq9GsSOvPX^IGj&{EgcaKGM9n47|>YsT<sseC;?Z$4B@g!dNCv5cR?e<!4-6FsQ)s9bqQA*fSBN|>VC02SP`reDgE0b@K(LSG{$_)d}NI`s<}LXXjkxWrRp3at=e*i<;bW|i1AbbeCVIHrKg3>p|)v$r!L@ky-mMCRj4IIfKHyC_8dmE*Ea}HDfjPYhv!XwL@5<eP#z@TsTmJB9%B=Qw(v#?p9g4vqb3n_30-V$k5}!~64+p5YvHD&S*{!3bf5aYhGh24i?B9GceCIWa3E4{n1kR`;j%H>w}&z)kI_c#tGyo6PI!?kZaV?V-U#|~IRCT{U>XPY6(sJj=DOR%-1NH&8;E&qHlxYlaP|#@2}tUkb2{Mn@MM+55fZ*9r(v5&j*ww}5P9$ifc_XCNd&7zn=J(EY2ojlqXzxeu~u`BOmgUiLT4Y}Q`6W@@MN?AA$oOT!lt)ySvb1@SoGYd4Zx5)sS?>K@vGiB-UMfx_(DzthypA^O^_{>ab4dCF2Q+}>b@D>f&F}_J=+v^>U-l>q<afnoLjRZ(Y#HYaB2m9417-MT6D3_x|NNu?XugOVXtGNR+sHs@${pKI^d*{OY1GndK%Vw-&ey-*^&KSKf8hqM&-|;7245%B;aV`V$b@^Nw*(-W!Au9aS>#Hr;Z^iHO$KD=52jiA9u#(UsZ5~IIfluk}@>Vj3%ML-dpwXD|kE(m*WJ~Auq>~!b%CUW&6tZ-8fVL{CPdq?)n46K~|OOHrH0OU9^rdy|e1;o1faE(_FlddWKL9;lh|Kn<c4RK$@Ghxx=r9Z2{0uz6BBOLP%_-Kof2TOWvyGI^X=%K9=|V4z|J<1HO#-Iv`m2B?J{eXIf$;uyIg$<l3Sm)^e#=3`fq&be7|cC)X}hV3XhyK&qjg^zyxiv+~w{N6(cYpCXQmvt2upmEXGl&7SrIV;tmBl;4?A<-@4&@qE!&BMZ*|bAsde$cpin>*&^8hnS+!&-Wo3Z8pR;6@~w1vQaW&D$6Ijg7b<|-XS>O_6yg(VYdsMZVQl8=H8|3z#otEv?fr#a?J5s(5!qJqp8>>fNasKsl}XTNO)tsA<71c0c$4?*K}B{_4Tf{Q5sg-MyOFtAlq*<+Eks=g;Lq*l}nvCb2Si1N5WNwAAXxt4nv_(Zi40JDT?bGOv2y-MeL^KhB;A#HP0$PO78Jjwu2V*W<|HijH_fCal#@%${%Ag4T|wJ8yHx$Fj}^o*p2<8$KxM08H?7VP3doG<KUJ0O6veP2-t5w<@mR*VQ5JM-EU*93xG@Xz;(quM%mKBM~6I<6pZd!-!2r(*}2FewNZv3`UQ|0k7-uH=xqRQ3R4|~2dtE@rkH?$FunG$4TN)?P?7^Tl!rF*I<NoNY);*|!!FOE)`y&ERW*2h-W)f}6Lv=}z3UOUw`!x{OFJX(E=w#!&#s&YVHE>F;O+3TUuz_GE>@DP`stU$b~I7ed9{&Ievx~#APt4+ZS>km&pw7+Py#3uOuE*%&8>?8W&27wADw?Kqz$0g^1WdnA}Z9`_+9*H_}-hx&wmtUJnOPWgoB^kto6|O+id6}O@?tC<69!}S@)1^fSUK&yfW1tqqCa8v7E$XkNo0#tj9NNU^Q>!1|c|I@b%UkAbF;X!tOvBqwzeUt*>Qua$<Qe7EXY>yQt5gyJ!1@j%nn#9R)a0LBo=}n+bs>)VZI^Vj(E|RMc~)^y8ntvaS&SSN?GAfI5>)H)%^$;5j7oRuN|qtYg;3DjL?rH&mcDgmMZMHwoR&%)MV1$K9V%3@}=L`crz9`O1##R=V;Za#=;kF&hRB?Jbu!xVt|fAk_sq25U}<lr05=b1ymrnbu$(u_d4l=gZW>VSsu`E=rS-C5b7cv(Qi@p=v4*aW@;58ptche9b`=+pcBNSw{=Rdla~wXqHcDsn#S(F*icc76vVc$MIUoM2$xLdtaMhx2D6Pzy^TMkg*l7HXn0Uy9OZ2o5^!_?s<NLS)25TR1dT^3&-MY*d)fO5(@7pS@Y~(1BMMpiicDi1Ov8FL*hyQl(WJ|0Z?TCZK7A3E=JO*do=t|>|Y?{&Jay~>_EH+_SG@H8A$6Q28s0hA|AqjUgeu$WT;G4q>i`LXMVhg*Tr@N)_HKP2LOjEuGF&@GR>;QapnyPG{_P6aEB`&PK{H~u$hKcS2zd6*wVd`>I&y7dc$L%BoYcXnV8_H)NL?kF4P`}-}n5sl#BU-2sK6D!{Ro!NlvP3rtsBaAS??Bjoje<PaNQRDYtU8Db#oBEmbp(mM(=1on##l*N3`%wP9*-XVW3rn!Bn~R~VErB8@f@6?^yLO_RIt*9(YUB$j@r{1)R0D1E6+To+{Ws+mE%K;$t2f*MLwJ<%WI6_I;g6RjRqtA7-s(&Tsrk0q|pr=A}E*O{Hkg_;-0lVF&>Smj#Eu2qBX$iYNtSY#QfI{2ltpEDNNEl9sc7dO6NPzi5=+-7bWD|S3a>BATb-_SlNTB~X1*~ZRJL{J_c)w&A<T5rYyjS4w$Gp6$<Qm1oF;{i#ej&zmXpBxm3DDBuqLS^AAEH>dGVJ;6vojqo>x(drffwjgNzmc@IKmUZ#GH)lX0ug<GT;3XG#u~2j>-<Q!Ts!tMr}d?Tq0e!l<b{5?9qSW{+R$rJjc%`xSUUwKT}&D1QZ6RI(mHQ=B2D!2CJh>AnJdqR+G4t7t+Uxq<9d{4?0-krzf3yX!i84E2%(4cw0#<c^pmP|jmnkv`b-oJy-}hS9CnK1R#WM1%=q9-O|R0AQJvEBckn(OzO$+cP#lYWmAJ$hK1-M|_X_biaF5_SxMi>i5iv6q=;RjSY!cXth*@Q*tv-*aoyy`%+DQGSuQ=YSThZxlZt-ntwu{~@#u{UKcn0J`wsgc_+O`cI3aT+HFjB47!3;UQhToL4Vu>Cv{n;@=Xjh1p^9?+`0XVwh5rOZ7Wh93Z48`d@bX4^M2#B>qW~9dr(pm7Lihe(7UpZCyYw*&L6UecVlfAej`ZpOR^FdER)S$Wtrb8-*Kn2C>&Iqzk9=a7YofH69aKecN_l^nDnUm}f1e{j2$Ta6N?&h=Xsq=+>H+oq4x?b@h*UExk3!x0Kl5;LE8`CxP$jF+9o&UOu6dD;f@!2>;o8<@((Y#>b9NbU6Fl$MHe7!LJHmM~le4YHfvRT+d%}FOpCq{bQ+lb8Buo}xM!rMQ0Q&z2$G7bH(G0|^)?Cd4rU!(f_UYbbte>TbiA|e%L8KK2GDAr+&K3hWyFst0it(!1V)y(WEk@L~1k3Wrw36OJ%35w#Ia0o5XS+6U=ylPmuVSi7x{Ln!;igB+Xq=Ly95-Wg38|K%`-G^e(qIqG@R}P<XIT-NNVWt&7y5NkJYc@v4ulJygDwh4kLj7cHj24vb3%n$a1}iuG7@pu2YxBlFz3a5oWEbGEpr*cY>^&aG*vU`jSPj)}f!xmfuF2SXR7>0HDaQc%v~64L13`0H1&#%6NLa?Fv%xC#CerbI+hWkYX3)=5jUg&NYbH2qP@DCQ;6xBqOzfpL1Pb)P1(pscSr;aECk{W{3Fjp92~ZzTBj?jC#||BB5qqww)_`rGuGT7Y*b4E&RV;r@H|3;d_Qu@kJmJYD&LQt3bd|lw)On7wv!V>#DoPlGY{9n>zPZ?=sPoMRk=7A^{Ty!yEqc6<=Q;9JjO-xZ_0`AfGx`H=A_B+JhN@fu|3M~|`YBf05*D@?etmXR++!mgd91Q01OjRVk=C^$^9>NX_6r4$c55`G2%qBm71a@XRoyAw*7Ou~)G^9;Dug=_RE#!eF#<?$7%cRSpet*s(}`B`TIztaEJg07%DoZkxX#&CITdQQ0gFM-UJ;HkfT8GVV)Wf-A3CAo#9|!xBm$um1D`1iky6u-9iJZc0Q)bw#^^tJp_sGMI-{aO@+^_+PIkY#?MG}mc!GF5-?{e%Y*#%%rMqJrIFx<Ye|j!ei)xFhxy4kO<t}{~rh`B7=RZ^4k}F0LSO$&ZGqNhv_&tMXoP9Uay3c(eQskV%-JW*9e$aH?E!RC?+N4xCA~%-;sH<5)e$gg^okwM<<1CU(i1EsMPlBedvQA=YSKhU-;2K4u*XMOo!kGT1tbJbmReGNvIUu{xzU8guS^jP{JTKnp;1o&m$>BiJvST<c-jG;NgV48-z{*FEOYA>~5!flj=>Ay7$`V}kB$sCpV^+3#(vs`}oM|5joP3x1Hy#$2SVbu2;f{;Z8req4Ng+~EyHhe4sQ;=9{jsTuV2?Lzuy$<>=sT#Hu&*0-u_E<<@fezb^G|0i-hPsFo-c^QX6>dLl%z`$INz%fzt+Zj)sIc7*YPk>5)r4kq)*Tp9N`u*PvC_19JdBle{ZCRJ>_yrv}8PBCQHyw)gRM0pmmrGEnH0jWiW~r*{H|v)adwU6FF82Ie^o!g{Lx9?bNJl@MKNF(8hQT75S@d6qEau-h@|~niw7+S^er)T~_QzkIk_h9|g<ShA)r;Fto#k!Ta*0eI%PZwWyu1(N^N3)04FvRhv1X*4T1q^?OJ>>t%Y4x83<@7sAe7;O%obn*oOy67b7V={OnaXqsXg72gAQu!;)D%oSg9Lyn;^k|TYXUiZ=0=1GdkbYlmi74!S<7t{jIc8?Xt(a5t6%fAbPB6}3+K~Nq*uk4Z=sre!%Ve#s(QgfUm?elvf#qCaNTJ_vSTq|%vm}ZVp_HQtB%T=ZPam9Vt>C8%!Mgnz%-0;vN50_+0p?k7e`EJbx+mkZzhABoMYRFpPhZqI$Vv?VSgWs`K+|{@9WeI-fJoZAC!kHl8+YaFxMmptRl7}+ueTJ8ZJ=%z@$gF}*M&~Q(@mVNl`$d@-YPYgAiE{M44I`=>6)=wSTZeD(vQ(o9#D-`&DKu3y)_+9BT~QG&Oa%OjZmWq(w9NRkL(5ay1T(-;P-&XfVWMjB-U)7|L6bv#8#RF-!e|CXZbwvs5;UUq`f^-Jz^u~H5PC4B^3n&M2PdZU4R@mYd$Dn*143)@|CtJM_2D$q(=21d;K3+|a!}PN|7IrQ^Gi`q(={%`Ep)a}Gg93BWQr;~(g5zjEB|_G4en@CQn5%SLxL5`8nZL*Q^`-ztcKZQju@XS`Pfx+(6{i89(OYGrgQ-T%X*h4Zpo%&m$R>ir3Gr(px)R6kRdirN#$Z4rsR{T=2EU$KP_2agr2Bf8bM4+B9PPErNa%}KO-8dQ$$)*?=GTGKos=sc)wL~d8Cs9)TU9Xs4Vngqu%y}2IVAB@v&;)7Ho9xJst(AkM*UeUPOKEj=Jq?5eli4<AD^5Kxc$XypA9RlZu4k9r==av9wO~!1};gzT&ar4Rh3Z@OOJa$5h6gu~_3;mS`=4oZ0cw2UbJbh&^+ec07v#p}*Bp6p01^GDFAk6AYVT>!}A);LHaAI~)Ps40Z6^g`nO-Z)S=5$*fxqa1$=mPB<h&SKAi(<cR&OX^Rx06dd9K#Sj6zWm<m&oECTf<29m2Q&oOxZM4(fuE`FeL4|{bC_^Unr(VKG1;s&8YbG&bHHw;)6s6}<ln<vU4&|4x5{?KN$TD!G*uOTMY?AWsNB-p2`Hm&=gS+Qc(5^}fg)3FC7VkHbg4H}UygkxJRriP-T@Bcm_uQ!hi*8GhxJNWSPbeC54}tz$riC9TxvPblS3{7-&(J60SB^w4p!kfY!+A<qxDW*3n##azo4UTsnHa`1pBNi)He5U{;ysmbYZQio2<TX4H0k?{!>Z+IdpIXm>S<$mVXgTltyh{ag4HJ;r_n<3tVCqP%B2FEqK@7afC*DbMD%}lWI&k(dq~G!$U?0{se$7a$IbzR|KQ;8-g36JSyXG7%4v|@RZ%QUGNYkN8`w)R7(!$8Hdh+xP<%$37_G`V(jhofzAS=;e6_8W%9zZg%3krJ-VFYe7$y5Du2jmMh;f2%MF<z?sFKs1S={)QEAo6@IN~k>o{&wK#I@X(9-w4*vJb~N=b?n_OdP<B1kryz)Uq(-%qvF(&)DXnGwGOT!GD!|a7ab6c3CB@Z(AXMRZBDd7f-R6KABj}X4#!Ssqcl`ar!uGS0o6E0WWj82gPgXv;N^adS~sXF*tkI6K8q$6TBlQ%xY*&?hbZ%h)vm0W{xiWO!!4)7P-Q6jmrFcuEZ_c?q?N6gb0q4lWc`vBt?N?le{Z|6=66?KZl($1#*J!2~<zKX3oM}T@P<PTUS6NL7(fiiPT(A)vqZsuLijG6}3Dd8MaQVYFFZ5<M``&Ds;}w2Mby<yM|qI@`aIL(7S7*3>g%g=(jEKNEU|O)+~mDt}VBAbdY(5a4qS2b*aG7$Z&P%RL13EIXN#cFIM@Sc^^AS+_x7v3YucweK_HnK~UhlWlF3{_T2ttrp1tHQyE<V&Po51OWLd^|G(bqOKU36jm9|=4t&wn#Z!tC<?&bInJA^ac?|Sk4D@~@)KddNuTxQbH35+@gg2U@U^+r&E@bqSxM3SqVm<Ut+msw-x09?%_BdbkfKR;aW3A%F`&KTA=+FkW@d(04ikk$f{HddF5->`a-0NK3h*tfv=O3gBJQe3}ntqTvU!1*rVLHU9*8qL1X4i2!zPrNvJX<s5Pa~iiY+J@QSm@vd3vtp>tj(5L$>zy46BX=+&VAryAISSexCDSE1s|HgOjLH5FIz`afEtgTNeVuUce<DM&ckL*iHb0TtzpwTG;Mnp@AiWYO@pLaP7=@v`CyP-C%m@NbVKf7+z>5r8XDMnMsNmzwHLku@30a3fl)eca4|pcFimNNiB`VWM=Pkew#J=E=>6Vi833Jxrn$u*<^=RjA9eoJp9i$1IsKY4B>8P#ee9hpQ9>_%4?;pdO0qbW$G|$VL|+Msn;3IEI965=0$Wk=&B2D{X+kqA{nfB6{JNEkse^STt;}`WOJXZeFPai@o)<S*6mh#qAaQgy8)h)^#l+lImY;#AaXMAbZM;ncsny(0k?%Hdo{FYj8FZO9X(L>oXzh^|?cJ09pgQ&xxs#Q(ow%R|v6}7+tFDmOfvh^}9r|BJOxsJ`!2$;maDy5tR)BnC23GBtV}L#DWJvt_PSfUK$Bm$bwX3E}1%QOo@p-+uhtVueUn->m@R<GvNz@<-e%{>WnMnLW1^rbyDp3gjZZ9H{9E3BG5pGnNWUeakM7Uk6ae`4*RjLE@X%sBC!(080&Kfc!&zlOc<gTT`mgDX&--RKs@mfxh*=<y{1XL+t=qDEdP-j`ovpkbWSy8k-D~%se^Cu;-`41jEI{&*6Pf4En5~^9W;+_fZ`G@>aTO6%N)?L-uAQ}2(sOkN<c0=<iru|w=!4lH;zW93ejB}yCnes(XivdfLvf5Whai_35XjpFf4x9MAW2444>8e^7RN<*ya-d-59gqeotk`!?u~z<1<!dYYF<TwCuQ>CLj+!ah@_fe%i=YVDQ$T|pVGXVo#$aKDmKdN+0k3C&X+9bV4Yh^TPdi6UZ!i6u=>s+pZC{;aWZtGv-G+ix?<k%3M6L(eN1%_E?^#md`^1(eky+R)YSH;?F%MhuSy>^S=N$7-pd)qetcMbhCs>g|pnuClf=M-`EjmzYpVy1NlFNz=y1@dk&zKP;I(J&0kO)uR^Lr|$^<r5xKv0y1z{3A4s$9{%ybDV^V>^vQfVKPo!*9UbZNww}iSMc`E8v9IQCI5GQI|)l?tr5(178`cdXfHyG9}#L5HzxYARioa`oBRuAdUyn{HH$^B%t7gcMOEo*VLT-WTi+$HV6!LA#jZc?3bUi3VbZKM{^d{ar%-z*BR+mL(VUwt0ZkL_&jCyoO2!JYj8!3|Dk{8O9p$XlQ1uhas#!2f{o7ZV=GT;m~l+(QHtTt+h@B0;*pojt!E*`FK_}V<!ez(a7|pM^<+Rx@|+Cp|B8^h&Y51SQC^S*0jL-Y?x@6!;4&+dj08jp&7Ii?3Z10ia~j1^>o0}|ATnciRPxB3&v3H8*CwlVSDJ?phnvm``pVVPvPj?h0_~PbcbR5DV>zI7ljoZ@uw~NYwE5mr36Lz8J4!gE_*^>JvHpg;t94k^vD#<}|FZ3hQ@QWU2tq=j#|MK5OS1aDJa(<XIB6`)VP^)ec8e4<C~ei}ONU8ajrL7HjMJ{&t7jTIJ^bdUyfi4y&U3NA>EV>i16(A<sz`oN4Z(^w)n~_3m}luiR8KX*ISU0yb(q<?p^u4Sge(`v6_bpivRU`PN=0`fkc?jlXIQi<S4teB<ttdsk+l?|pUVObegi>=AQs)SZ<YI4hq+VqYpaz~6^+9JS?rYvK-mm@+ZDMtnqBonl{*8oDf$BhbLsI@4G3H|;L*lvvQAFG_d1?XkPw?*^@7X2z*j*0B-|W6;UT!rj3kP`{-xuM!@V$A+?SlbWy3Cwm)v79Z>9v1xNg;WZjKv*i*LIy;@$!xw_LsWGZ7gOV<K*tA|L0;EfKWwS@K~wc*eUB0vQ4thdzrzdshfj{KSa>HI!EloK{eJn{t(n3D~<AyhhC!kI^Pt3((4%$!eVn_IC?3$n?ovUJz=e)NT$2&evFuqkpRmtPKCsWwn{hfndqN=^q;~+7)`TM?Mf??vDuY7d7HESV1nxB`Rxu7NT!Nm*bAXhI^p-S;gAYQ7|OLRqVW<b3t9IYY=zLdX?6FU4+x;P#SLwrr{Jsg{_hea4~sbYEw!`$hb7c!38&d6vzUdy(WmTNvp)KD^-$p!cv=GycolA6jHE?d+e&}hqMPl?sxxf4<TQ%(M0MTSFS!Ac_JobGX>V!QVaeRB3M+jYd$hSH<!~UmFcW*mYW?&0ZA;C5eE7s2<RBWt<zHw4s4x}1~8bDC{o&|y51U)FwBf%hNUcNiKXHs^@VVcaV~;8r|JF1W~!D5e_SvEO~UGj0u*bW8ijgXoC|s=AuF#Y`wpk-hqb%1Tevon*^V+daxPUI=39`6uxu(RSWi<)8q`z<&;;NkVMl+&>t70J!>VGlGbLcPq+8hVQ65M=e0^M~;UQ~e4X0WPh}6dOf9aw&R9BTLA0TFe!iT8^^lu(dy6ECYe8_w#QBJ}gaZH+Mw+%<lJdC!J`?x2qfC&b6kNRoG?`*y*K?~2|;L8l7^#Ejv{30<{#dg&NzaJh3tFTm_7o7K(BAvETCDE(Ew1nrmlMNOEukq*YxHe$ek!x(qI{K|((!&pikVgTM7XcE1D{Q2EQKrKJ`+DhE8FX3a3q9*RD4su-JycYrbruzcfJbP%_7;a9{H#ZhZwRq3^ExIGYq&-(d<9+}p(Z6+6PI#B+SiiEVRF(=k-3)e0(mCnwZg(?f}qGI!DBmkZjRSGTSVr^lR>nLfTQm)z=e9s0L;1+B7*luY-KE$y~$Mut}~w6UTvB1WVuQ5L`Du{v-MWa7F>DNh$vAt-OXo?(5}~El+*R=+O4)z6r&Dl%QKG7A?PSoaVL{iXnyF#V8fxGyvLl%Ry1IWUp=leRlx#h_AY0V99$3@bia{>3bjYXX5_%#s6=sz<Bkf*O}plNzYnL5u_BVtT&VgM9F#GyT@U;ddg_gmXNh>9Cd%XnoE!MTw&0Rp8YV+Tb^5uo>#iQpN^L8#Aucqhicl+mrnK)u2W4rODJJ&F8_Z@9uzYe!i&0#JSfb5G2-w=2ji*w}>)b>dR3S;mL?^lvM*YeEmZ%2s?#{rDSu~;GMi4*>wFxha#yRgO>~;i7Rna_1z;1}B4JaBQ5l5UfDd6cRL(3r05TN&keevIZwW^4J0IDdW+Q9no#q{~j{rKWEK<s`;WcQ|>l3J2Pq>0eRt0;;BRZ#!}ngg^0?E|5QkNOEAe2+SJ{pzI>>Nwp>B$BtR3K%>XXN=Fz+>z_;8In(*$J!9O_tV?od50RpeR9qy8`6(0+n>WJx1ZBy_&l7CN##PP^Eobjkz@NukN!@%AI=zQzZcuP)6{wYO`hA2pC8K@C8X2;BYf}gXmN)WZc}#{fBMho*mF{5>C#zJk3}P;dq)Tz{1=%*31dfQ3H|@+j30N>N#T33<@5WuuRpT%XJ0v?eD|MGw)4}LO#L<Jgxj=fyZPvwuw8V2+~3<TrJUPRJ|5YJa?1DmMJRo0I3v~PzZm^B#ye=%hi@o$$ROm;<NVjpJxG1Jt{XKZijbhsq0=|tAAK~EQNsA|IltMmdMs6~TPd~>RRqLgD`_ifD{&%Cgk@}eG8MylT|Gob^dKUeET(YUW|@Txi~8yZ$+=cTL^`041xHDlu9p{7@!=qGg}p74!L;hL@rfojc6W)0d_Ex1)F=-G%v43DszwRtb2BzK`tsKL!9&(-tTi~HOxE&8nP4$*5M}~_K$xj{d{X~rHJYzVO*OT<mF%f{rjw+1-rT24R7;X-4OX5=l-jnkql1iFW;4`A`@Gj#ZIZ`1W2AO!60a5_MM`=Np->bM2<2f)U4t?H*c8lSA_k)_t{~3f!lLd*zexohTNw2*+JjXirr3%jv^;w7;Gya?|BZfyMyiLcst0Du?@`-{Zn70~hpJ+^9SqnI-;>U2?Yc=yi;lw9atSxsni{J+X?ojLt=(4DeAQNbzU#_&2((YN%5DTjdt+lk?)7O-ehu;O5l>O;ZDGa;y-Of90u;hPKvBo!*$#;kakc$R>=Ww=2BX1f(j-wl)3wEc+C^1RyP9M}6%gB8t@v0ngV1eA1r@cThHN)S#h5FItEW|MYIXWhpBOWl%#<=2pD+@|QleO$mSSUTTaVp}N3HPkhCHIJB6bvS_Bn6Yn@Z^mMFXN;EFF}~#{|>MwKvNfH?7FXhCW27kxC_mL2;-m5VamEvI?v2W+ghMQSm7i9#+v{8m4`)srjURJ|7+<9v=0BN5~`c@bFm9CLtlrE(n8Zjfxm)%}q7f_Vr3B)aE`9QNwhESce9ul^B$U!eCr)2GgmG*Lp@A0)j~|sWvr-X%#EdU^}-_L3N3271`B5pbb_%Ar~Q>UB0+kXnw7``l2;Uxu*vq50AwX$uf!6p1f`ws=?=|Z5%YXFHYw$G#Jt6OEJ~Y)@UHgKm*=$`99nG!3XERg%ZwRFvci%DO&bM<JA2>DgY%Fm}exPzsyEMz2$qUx#a7iA@XGRw<H2@(x&_kC-f<b9PqqXlf-T)ABBP0tpM)!-3Xs{fC1?(zvIJ=&)<h^BsN+GL_7H-h^PbqmGmQ-fLFtiy#2See;G=RLh!#tR})$d?PtFUaC`Q`*ZbboXTjM*68biL{qJ%qmFv{P_qQCY28yVH=t6`+#372J4U+A*AAO;JXf{q$oSKYq>CTt$n%8T&+GS<8W{@Ui(|TPtyO#?FyIe4<Ene$_y|5Hq1q~o@gwWi_vl?tA!vz>jka#E`N}!makdT-Vu^bam&ey3bXyAd6YHTs}*AwRHP0_dqd$wclHnt}1g={HGY^q@HbMU!N;G}I^^P_YJsk?u4()1eEcMc()!|)5()MFFGhPx@o8L0?c5)7hI8!VbElZ~cqxQhoCm9ha@-DnqHm!#DXA3juyO?A;GUwV$UoUVST78XxLQ0O|bj;4N~sL;8P7PYp-Qblsd7LzJUf^vOtd@HTC(1_z&D^<uvM4GN+J4#Z`C@8V%A~tman@dxb8V0w^N1ZMw%|-jvq)yG)jmCye#jwyGFN4cWKz1&3!KhR;qNL@w_H(-JNblXmYNx6p5}bypW<nf?!~z2h?JWid#<EBqL5E?95)h9Ldv<)+p1z%K|HB{r*&83EzMyA7m!6xRL#`;!$KTNwq-9`*)JgAAN1dZ38x>+xr)L!B9$0wjOlqfg*w9`$YjfMOL!Y(^g`z+C_N8?6&BwB7Wcu7w_kOV<byLFV;&a}QBXo4~`}PRsI|%fr&Q%bRp>h<piwE1E-3@WXn&>%uGoAmUWS-9uzSAgQZvV?kXZQ4_kV=04d4V^iEdS|F8J~=?n@(JyK}bS>3ZeJhNM*;!5OS3M`y`C~{7*()n8?7ua2QBn41;h$MlK#h3QAX_kGmkTI2T=5Y?|WWxODhQN!&k4Q;)OVU((1F!&B=vn2`Bo;N=aCY^6>*+cYv6WLP>6EIu%ZfPt}lfx7UC1r}&3R1yw@vqH624;r;*SS(Nw@gO0i0g@n6AsR$xt))(uN!JG!bu+9%_Gvz2mJBB*vziHwdjJxsV?8~9@Zh3N=`<EiO*r?ZQ%OBW(fhfF#`EX>Ae<cXSKUts;l9^%zNNe&F7)y<>}XJaQ+68ibNp!O2;VpK-l861@AGHV?J%Q^-tF+kIVp|J9=o4QM2_%3!dXh_iRXdu7xC}sYbf#j6EMQ~CVa%xj|8s9N(tX`nWZu^J24B_Hq~u5Q$v|nRSyg2LNXRCWW9`0N|#Ni_efm{_&|gXV0HSB!k@0?oEaiEV2FO>d{f4UQGQ_G)9BLQWEq{y?zfM6jJ~*IyM)p4^SXA<_Zw}5mN=KJ4UMc8dd)7|pZY&{A8X+@ea<1z<;U_zLe1WFIcWE;LT(B+dR^XylTHT|L=-ec5e0^b4HD4?Q3i=uo6fx9u3aD_c7Oooy)_VM6RnMfCW1YEtdqu6YH&_u*hnx)H1`B3ts*h;6m&*VG)wqL_@nUo(osANAtVbKtad?9I39nj23BmVz+mWHjjpd~Q(ucfG#JJ?3J%25z5WkVTMgMu#{&xwYogBaQPHQyVHy5^)OgB>@szlW_5cnMk%UMC7FY#<fE1zyL>}<Am@2>li2@+-sV*QeH=GbYHcPFR%aVF_r!ytVLI|-P@PMQR;QfQvcuI|Gkzx=O1PIKXF|7_LP(PYo3sKXsX^WObbh-`6dG*9?tcIa!fb2$9%c#H<7+7#YB7+bDXdrYn{1^P9g)Gp(f(8~KAXb7Qg9){Jsu|34iO{T5HhnOY&u8*rJeW%HaQLvvv(d2u@mUtZ9(seY-(yLe{pX7szISGCZ6AFr-GcO}QQ98dhE6dJC_jA@(01n*pVHWxoE@oWCT(Ep(&MDfl;S3#oWS|5U2Ru<GIn>&2q7}5JE^rpq*f72wcP4h*@;!&`qU(m*&bNz?(5mDqisO^Up|!uO`=H<kbniW4IyBc!y>_e5kvxLOu@1h2xtN&2+3$nz=0BIpx&?9_yJH#;j>`^3MP1ffN(lIm#Wfagj_OwG8`cK>VxA_(PT_qkkOIxJ~$LyXU-1|4(#}3Y#=^v%9hRrqw@LSfGQ6TJU&D=naW3%@zA)S!f-HE1v3S?cw{y*I3G{dVX;7CW8omm%mzc)QGsZ9TtYaOO~nTV=z;-qsZ0QET)U(wr|N(f4l3_Gw`hnsQ)qZ>BppO9+7WC75%9!B)Hp~)6B8_A_aIRe0tBoP4ltTj$Ikr?biZbg7!dv2WyVj%XaSGl>P8UZxyvKp?sNOa<qJn!>*6hbU&(*m_*(XSk_D_>63Ffb;nL{6;#2bqRYou$cNL5UGiGNr{OyA~r+n`HEnhG5TM5^j#(o>W-Cv}Wq8xkw<G+bzq8q2EX?LE{SI!IcOFYK7(^rdlJzt|u2n$`8PAeY|g|JdA+jM%CD$Vz)a%g0<xMatE0U?tkgRb{NN|X@7_lY}?J11qe-Jlw6H%;i6G}(f%qD`Sd_Y}Lkt2C>%3SVbo<SJy@M@5-ujtkE8n?j+Kidr>mH_&WYWfPS(A+A-gHnmGIcItMfPDQI=CV4a<k7ml9FWWr~=ACcE8I|k{-)HKyFDxPutOQ12004|oTv!kFdGNrf$-^X0=afj)-0Q?H6--rRNNt1ll9MLZ9x+V_vzirQWC`ix$5TG{oAALmpSz?CyJx@d?S<W_u9HROU~n8*ZCDB-Mrstb1_D(IjomJ~%{EF~l$xP7szpk(8;&N!GMTrc<z0{uOnVFWxhJV8HQs+4RLI3_B0?4us;HxEgHA4ED`}F(%^=_f*EYj4f??5oIx>hbU6Lw9sLe6~e`QrF-QIOU`u5|4ufILH^Qrr{-NjuyA`tri^=y|Vkwo0iuBn(xVXf<j`e83CrFYIevE7^0&%5Z&Driw$s<5eI6}_pdH0_JfrP$N@a}yA#^)#cSd|Fc=4|5YoeRQ!Qc+j|eV+&mcS>7&M{>oe$v#7Pj?Oo<TJS_ZC(>}FkGuW$1tTj%JzEY)@1FO3@RI8wzYL3H+9w&|ZJg}fDK%ezEo*YhRDR!l{?VMls`=pQg*rast3t!vG3lpO|7~N0aj;?*S_1}g&|0C@d;l8<1N<dn(p$g~YC*^ErDCI5~-#gA~+c2C6&gYHp(;d#P$OV~wYCzW3_rSqoJ4mz|O>?*rQ%zLrt89}ji>OmOYMqtc=``q_wRN{vHnESclnWy!)Y?L*@h3M_I5LuL7udv#>bg+t?uE6`v<;_mmQzE!B$ZRWwyLhW&|71aP36tlR371)(A%AqIxUnMYu_4cRK;qLPE*4)Eo~1eca63i2N=6T;>Ynxjcu0Bj3uH{tYhJGi%l!C5(<ZHr6$r;H=s;`QEoCa((-$)70XBvlyRvlm?{KzQ<bWoO7SeqxG=s3DXqf8@4{h~p`=hWCd{)L%w|mW!lF`^vvm?Blcs80MR7PDmEtB2hvOQ?F^N%>uM@`mpj7!vGTUACG^v_VF%6q+qDF^Qk<5;)<SCn$qyeH<EMyue97b4#l-Z7sr7$Cl>9kKpQc<B@l$*k=ju}-<*J(q{ZGL5JQ#aC7jl|i~U<*?AU?3S7G7_6s{Q%jNsnSgpt`chq*s(Jt=$75pSjKK`men}UV^`Zt=7M>C)A?FHKZTL!q~7u)r4Z7x&!{x`*tHS?0001!KmZ&dCKCz7@n|?4hGClR1N6ZN6pRlA<X|Zv5dj&58E6nuM1TMY5FiKuy7em35SC2hqE3Dkq`;uDK#`c{h)X#hB`$J>oYJt#DA#3x6rcz}hnC83AdI{qZ{6zhIUr`z49KAJL=lB5kvhn<t$~j_gAThSlC_)aduYokUJ~(qM{uQ+GFGN<?kO^e?r+{a!esr8UAEXs?W{~iZHZ53TD(P<;-(1nYsIKDRgtIr(M(_4%|EFR9g&NgU`jPM5wvJR&Vg=dpr!>+CjKS_)?qrEf-&eY+VS|NK()O}Pex?|68e9(4d78!6}Q@N@uctwD2YJKaI0@(2NJShQzbT#Rp>4m(K2<z*5G5LotQDPI8A@lP|{(2izCr)uNSNDpiG+(5OmdpgXMLF>8G}_LN8yYOg{f<L=&M$R+Rojbk{`CL(33VK|^5U89KB@>#e_7?m8JzPj|NbZi=I`s_sr)Wm@dNM|h1hERt)~a;I+cU?=eM9#D}yuO29(rY?XA1lKs=C845KYu=l7hc*(lgT6}_gU|Au^QsB$ly8<gdSV3iE%j=_Cu2`9vmwF*GM2|SvUYdP=~hFEzV@XjGvl<RXq_|01#s#Nr$TeiY4X7&L4&L|eIsT%PenwlEbTr0uV-QBXUyso@NTIxLnKr27I$r3k9nPKS^Ed`jk<k^zK3c-Wg6^%!flk&?-M-hD=#GXHm~Yr8isSMzSHT&M32=_1``ZcTZlSSZpFZJbM<~jYNLfPq|_&n0)Y0z#t{T3;pPtCxLVW8i!LAlhTe`II#-w+9iZ#f_#!ceE1{yTlOu09){I4azi+F*9rQA%unEUta$TC!?#OSJ{Sjk;-*QjWdM&WQ-4Gfsb9?*|cRLHle^!HEOHUOvzBS+!0I{1?sT@<=>almD9cE5ySPF@J`%)+Qi>`s3{j#0moOBwmNddz8&6$$UlSBouRYnIR$G;!#zt@z)KRQ*Thj78Mw-V7S48mzv&le+8`o^ugfWzur*gnD9_j-L0qPO_+d)+BZC6*6b_yH}u0rdYlS($Ud_)yzezU2eLUgGv*)^nNBex1&e(9%4F0XqWwtd(vfW<J=ynvJaqNsHYRTNOt(RvR5NBsq#MmO^eP-zUm&n*90hL@~MDx(s15iSdArF$u;uy*d2M@qXw(=xt*<ZIa}l@nBGQpy$5*&x>9{T}jX^FaOS2r1T>^|Dh`2r4`)CP|?a}FNs5Gc7EVwkL@dQtIa{_)gTrQa?wUQH_!J}z$6#)A>oY#dPCXWlLr@}?Rj18C5pnhEQ*ThcmdG+VFrZ@((;Y-w$c?Mcor?m6p%s0@fW;Uh?0xAqMbvrD?sHwVJi(1VdI6qO}xhGH}d?SyB`fKQM0$BOhgyP1^gEW7y=rJ2N+>&<D1wG$h#dAG$A~Zr<8?C_=^q&&4)R$lE0dm@}bUtp=J1yy5USI!m5;sh=MT?wMbc4kYM+ocvX>$@=a0~PW^GA0=nVxQ&x!zDPYW;4PQL&fZQu+yB;hgk{);F?BF=(Itot!kW03{lA4C|_G`tn+ToR++zNrkBugfUF9kYAPJw9?i4I<>pmK`Hd$HXBY@RzwjdW;!pruA0!e-{4FwdQ86&TB>47d4mRgnh4nDOI*1QnbTi0Fw)!;CwF%?}TgI-78zFlg#e@-3YJpp#@PC;&k6Tt0cyT1V!kL*8TiA9^Y+!qU8nsm+_Ls!G*NMA6h7G?xiPSf@=s_X1}sQX>%Ks8kbfCg!Cku0ydC?iY7rWh)5MPC(yPu+Y1|m%IOOBJVBOXO#(Of3`)2VznFjn$+5cAl7Vb<yF`vo02noP9qI;Q$MNJ#4*tj;H-GqS5r)tr}*XdiAL>_aPV0(54bRhNizCz_;<&c^FsFaC^p#6fv|&V?eIyiF?Z{rs~l4j>of^b?yDTeQ{IXn*b3@-EzN%*Z1O#_0ZrqZnyGUoCGul2zu4)Kz1Hab@mz&-LeomG1b<A&z1g~H!0^UeYihXlH5eRkWVM?fga(p>tLvmw@j$JD5{&G=I(LniEg1962n34$W(FB`Ed>rstMPUX)W%e-l|nN2gbvd~Ayx(@qu?O~s2@*ia+(Wtiy=fzLL9=CQ0r4L95#S~MFw)OW5OcH>@rEesRNloe5PyM^xOcG6y;w_@T4RzJN5PHn@#hrP?-j+(<N--O;oWN5)vj%I9po5C+xgC0%y|`We=;UI1FN=a+-WJn7r#i&-$a`DN?_O-<t7o+N0(flYdSq-!;=-&XxzPDWQsyHjlVGxRqfur3s$b=lIbWpOKD%Gw<B6L8TOA;1mA^MPi5924{pK)e3MB0~$44UdM%H28)LOuE2Qn#WRQ<8MRFO>GGnAfVZ6*GZM&!UpZYKx?9o-rIj@l%2&E#gT)J3DV1K-P{BPdDW#dTo1usK-_Ztq0D^WI>aKNh%msI(d?+kci9hjP18g7-iebp;AU18Q@V;CiC*}CZ-xEoG6$pm*aeh(fj9K&%H6zG1CAN7$ob33Ti7^B)eWYJNV!+ugNQ&8f`obFF3{WjmHG_%>@{q8$RXrZy&G#?WuJpQ(WuTl5>cmdS+;PNfB1xnQk$`p+fGy@o%M9UivQsJit4r{Iiw@N5BG2(f(SvaGERA#>&zA7W*CM6wmS%qRi?==`49_(xg<9tp`uW#Fb|=yS>Eb4^8_8y_i>Y~n(k+$qPI;QvKXsh^sAs?BEc#HMZb9;4#>tNH$+|@t0;d#V{t_L^mJLN0E5p4M&m}JPqz~2aAfJ2_bT=3P&>6k!EML)hVR?wAMWCVfVeDw9jY8fttPR-O3nCBQe=|~n*3wU2b2-9pv}a4N;X0<JyupE$q}gJEs*A>U8u_fwZK%EmFD>3h`k5x-v$8+lKfzV+BLYin>NRUFcPoy)?u)c&YY*lJq!TH-E|GTxk0I4z{A)il2s9Ih($QIa6Tr|qfrURT6P-_czHP{+IHmJIHV7D49}J-AVn#7LD3AQL!0AD}tQLgq_dh{(q-{cF+Q`1=g9JPS6_~`f%#bp|j+UNSrxJrw{dux9m>>-8V4zj&jC>R|52|*w#w#0d!_kPtS5Fa*M_|7>rGc?{`&Vg4eOGwWie>@y(Zz((<s~qm_qXI`sG3y~afYB@7~WY&Po+PA7^fMO_=7pHaxLpkIWwkUhZwVNO<>4CiHr&%x9F4OAp@2v2r7^pu0$DHQ=Z&$|Dl;tnA{2_(d-NbAvVZO%1Y|uH_t!U;fyl{#0GrNUY9Ph4~#{IK7L7-ZtdPiE<Tw@+jrHNdGBK9sz`gC-!-u86=Wr8U6*`<!HT+G`Ze{l3Z~i+NY6zcW2VW*(bMwjGZ`m;H+q1T<6HJwErg%Cm(QaVQ^r^Xbk2hm3JeTikO*HxLEPp~I1I8Ap2W(G9#|*pMJl%@)ASEB9P3F&tk#TL+b?k!H<TlG<UKl+8ezr)TKQA-C6B%cn1?TbrAk~-><{6%o@Csjs;CE`J_u7c;x&d!9g}apPAEZQ=U@xG=P-fJ58%U~!lMq~Haz8{HGt|wuX#hZG(&Y6fLr0<7*T%}l>2x}rj!zICc*z;ujUIxrbDwY6io<B4z$gsj4c}J`lF|)Vs2Fh%O@JOkr|HJRBC;Kw!;K~0-Ga_3Z}yp@DJ^_-K1gVYh;Nft<j3iObX77AxD+4)J8+x!9goC{TzFkooVlVAdz8S?QkLvu{T3%+{)tyC-z>>#QINu=I$SmpV=w)SpZ;`5tORI@*4vZRl$4(SgrNxpIJTrGtm<TDd8bBlZ7V94h5oN!?j}@5^bWVemG~UY?2!SqB+9RNqVa_#AL>hw{>$zMg&Q}XZiN<IR=t!ZT&KYN-aMVU4zL;ib+S8yoqtU_@~Q82rhP>I(3mQXFdtkq1HDO{q(F%il~-J_qN;C5*24T6aVHJQ_9NQgCfI(D}|TDv8Cay(cwES$if-y%z!OWDOn_s0HR#bOSuU?s|&J}JHxcI(a6EI)+wd8E_*Rj>v{Z%-NSc1(Y4#Le<d$;B8^ATeh#)}+8b#Y&J~(xx01msLb&=-MO^fpz5y&Al7~=y>T4c3Trd#_J$E^NqziXe6am8a!z2UF0Gkv84NL^qk^f96Nx2MSOt|1+>`HVbgj6YZJ13b#PWP&QeLG~tQ;spvs%|Xf5J$|Ve$f|;6I?)}amzc*oG!zhPzn4T$hmtf0`u@B_XTxThg9Pt1v#oAdPEE7*Sf54yM??D`|uq`4RTC67^S+)p_+Z)fd`lT;uF7}A%u6ejsd}i^M~)$E9SQBUx5ya<j3A|&pRrI>3c})d~bO3r>ukLPo)OXQq;I2tOf~{QY89#=wQua6jI94Og=RuQ~{Kbc8PAb(xt2*;Qx9~hDba*kt-NczumdvJ~T_g4ol6;m@=AAE>o8&Yrq?R4cf!rJmHP4DP21+d~~mHV0cqz7dKTm@q*+63x3;!2E4zGQ-K?A0?HaId*@DOrh2-7-=9W$&p4+idRt*E0F<aU<)Jm2N?fIfMIaDkl#alKnS};hy)3)<jP+i5R^+wnz+n9`3ov7yl+E3X?VJ`v%s0~q4&<@qVD&h?m|LOzJsaA!&s?97nTP_GXe#QeW9ZS|siNQ5&qvTPTO5r1=oafHf!)@t{?|H`EGDy#MMhVt1#o(J!R(mvti?vmWQ(C4H{iUJX+d-{&}>+qE^eVMT*+lT1!ALu3{St1xy>p=2=ucOde9MEK?Z&Tfg&7{+Or#4oQT+zs>5X6>7t?I!9$m3vZvH>#lsE9^zKYBR|^kpgO_EO&0AJy$AQhCi&j|Pbcdc+dhO})guFn)L2fuazr2@*nnw5yX~7i4t0}B4=BtTWgo)*)CfF%p5!Qs`=_-1+brqW>k2PK0m_vGjgB}X3h&x6T^E=;G6D2NIEUBr)XlqSw$JVq(c8LM5CBpha|Il*IN4(U=AHDO=nGWGO&`U$kJc_f1hzqa4Th&NN7<ZlPK3}OIORi?D^OrQS!&)je;-1T0dCahNBR#sT<$V}>Rw><cFxs8%!tp+AZgsXa>AcF(qUfHlN6)t4Nuxu>Yc^$shX7VOoWHuYq1=%#PFy1BM{EM;cRHst#l&dZAcPwY=TIda8)=9Q##b_O$gDB8VNtzczAR}TT0NViC=De9J$kkZ5IGm7mvN+HMv$_SzjJ)XW7c`VZSjJ~Li4S-y9SjxSfzjGv<%c@2YXBGWaKZpY^}(p$|56nUZTxodKZKjiF>D=USdP<M}&kOJHKf4SXJ3D2#tLvF^LpeR+XE;?vp(tT#=RJ*{e`zD^_F`{F)Kkwxv0v9#?yl*&P~lig+10yA$V#%yyCMMG&A0NG=bL4l}^SgUS$((Z44El0UXS$2|N4zCiewE+kQOuB!`&JAL3XiN$eVuH4Y1OKL!RX++B|Ts_fut8p}MmaC3dzii(bSj4|Iez5M!&22D2<=?TVuVK=xT+(wQe}rNT<*=ztYTCR&Wa<|h6(eCeq+}#9NLE@2t^mlyQAxQs^nMT7!i3?Z)U{p(^ayhfj)KE09k7YlN`Ocn?8i$5{z8(D`1UWpB_oe>OfOkJkSDxq#w06{vE+TrywNtfDs(FfH)#)AvBBumgfpqQV<JcnfWX=Z`2w;6(JQ&CI2c&%9(ybD#!?hkXjPa%G$hfh(YQZus@9_d1D+fjLD{2T$Q4)>R*wR*``6Y<WZiDNi>r}XgscEu^ORa=!+TXnzL@-Klkzgcc5~C$BPZwA!bFHtv^VnrlfhoG;#;Q7g+qn6J$}R<cPyAGJ-1%#1XHt6^CqgS(MV;Vei-DVdahO1P6pR9_Q99f{v|An04c!*;0^J-Yo=zOR{eJhnMb<3h}(-h+CEO2P}Z($jy<8K!d9b3+P}GlutWatd~Zf%%?vFfWa-Iio1WKRPBNa!PmV~K-z}rg{2UF+2(e>qXpPtJX>e}&m*t3(KL;$N5}I7+VMi@a{x6wRNN0Swk^LfZg=hrGlPMmT>l)nu6LamFp*HwjLOswJ!1O+#1`7#Li(?^cd7&`D0e{APdwYD~+h3H0I7m$Xg%HO<9)-0oh@;(t(jww1>!a}z4X!DMNwSeS28_l*RN2K2a<+KZ$#cFv)(nmKcyDe=_**r-D{jeTbe*vE`j}y*`E)F0SZV48Ve6S0W=Im5BHG329!TQ)5NJ<?#=IWIzEV)CvL*M}Q>9OYcubaYP-C<4B-3d|cP)jbdEG3f*)VU$3Y|4)jY*o6u5Baz4k8*`m5D(XQ!{ay5L^Oja}S~*2rQ@$K4H-OACSW3qB`qCG-j%<kI8^>lT(}sgLghEQsO!Kv0pAAV|g}!41-nbd}{VUMTYuY6vn8M0zEtTxO)VKh(iE`uTVnT>)OhbEKxL7hjvI5C8OGUPECHx!g7-cpUw34Lhap>BTTZ7tm{+j+#_xH;hVHj`Hd8|qJB@Q<k=w@^aCs9DT^$06)iC0J6ry05X10>2;jI8<@DSGVyU~ogDC;fJlTbVGTi&M{YoHPOsh)92bBw+p9JuRg3thzT$n+3p#V$%h93x!;fD$vWZM(w05Txknm6K-6n)Bmfj8%8p&Wl8CT3E4HO69sJ#f<#SB%kl$Z$13m6!Q;61H1-w6=Clv#9VarfP+hzb*e6#*Y+HtXg3O{1wjZ5-TF2Y7N%I^*rr7ImX~ZqP@LvQZb9UMzPiMPO(CYv5>>N4zD0RM$*I<$C*klHiqpSayXXm{n|nnPW=|@Y#^3gjc4%LrLNXFq?MfV$Xfs{Z5gW9Kr31BlZxY}PrBWvNd~j<qP9lWY>Xv3QpeB(uy_*^3?A^~!A|O<AcixsiDHX>93*mJs6~(I#N$xAaM;FXsIfP4J4r88D7*oC+6Z@GCBTR(mFeTbhl<rn3#{2cloU=5oXyxnL-P=&t_mX?gjYW8si3|{xKrxFdkZFYPuVva3S@Nxgkq31z6a6*v)0FUrnrYv-TIEEqXxR#<RXE@I+M~9O__kA7%oG!=cx`=7hZHBmhYTO7Yb8$rxPAZzwBq{O;xTWr(Q>Z5|m=b8oJ+^&^*jw2+keGI`c1xtoS1}V_0J7ad@#77Sp`~7!5|}v4M31{@m>*%pU?>rkYG0XQmcecIB9Lhf@^~>7Kj-VIZyZc3AEm(!c<|w0RTmSajFZspcOQ8%TciAe(hjtRCP^<|X+A6MPfRACU65KZU->&1QgR#zo)U!D*<|8vK+-%g5+tn|6oFZop>cZOMs0!;}!12II-ww6pVFAVnHZwAHuXQi`xmU`^I$>`jlKOu*Mo`Xa2niaUll-u0f1*$wW-_%Jc3bi1R236Tzl*J*THyXq&eDZXMf<3|G44-$?LXW_i8Xz}WOw79hAoGO4B8WFS80Q4v&f>=cR9vx+V_{V@AzdV8x>g%(F&J5?kwBE@x69pr8Ya5>0zr6+;iB$@O*dr8CO5bA$5&;$Ij9(pexq$1gL@mfpW~GyBjSB0p?x<kV^Z|;jALgjZ4#*Y-u&{JthRz9Hv+uUI?|ntkv|Ek+MvtIm7FL(`z@EZuQb~YdT?7qHwMUuBah`)mCWsUy0U~MaQ}Y}Nr6WSrMMuMUj5PGo!KA;y*(7kpFPI3NN2>aqUmj(s`K~7NDhD)yfnsHXcW@v;SRI`~?NUOXZtQg1C{S_n5cgT{)O6YE;5mGd4Y&Kl>HH7c9VJLki4$Uf$EaTR0BE$!xN35-{AdQ$bXzKV)@VFprQ$CpP7b7Z^DydJ&iF*vU#Y2g0^Q?{6buf5PK_tO2OjYLUBqtHtabpDgRrHJtTH2&0P;F2F6Gpy2UL_nXg8`T&?%7jR>VS8W`IjxbwVp!B;-QHJ53A~AzP8Lb2XmA<O`-M;+QG46Sf}2z8hsnkn;$=o7<)E#2C<G6)tzUG$nWg2&*;=?T!Hy@gouUD*KRDJ^C%kBk33KOs~hxB+Xg&xBE)f`Vi>@j-u9zr}^XriD1Z@xEC5|FAL<Ms(@*w!OA=;+$@)HT=6_kib;l*8<RwVxkMa@fv$+@0hHwW<F19qkZqqineJdv=@o|9#g&bkH^lb6Xf`{TX+@_lZ5hy-tuVhM0oA2J0LE;U_7iI!Y|Nl(402>p{W>Z;q`+ohypGN`6RKC6hOp)$T-pjXbtUxR(7ibVWUiG6_MhsbL`J(7WwA#fw4}Ccr*tDMQ$c3FA66C?lmWX{Pq*OxX5YqbXk(T%;0q-X_~o_@6=r6rwcpNn2(-P9Wt2aN+fcfKyC;K#t3<zUN6K0mT)leGFe>+#5UZ-!h&w+e$4Y%R2vwX#6o)2d5AI??y5ywhj-MXnsvx-Qn`pRdm+$bUMM{<?3Dgfg#_qIm`gr2%>OCL+EUE?x$6SpX`0)naV21^yh4VhVwt#jr+H5$!lY&-lnsVAa9&kmg76ob5$LOfl<+G)G4ZnXtcXHm%4Cy$iqjI`WeaA6qhew(seA50{&q>TaC<e<Wyh7e4%nH7$d(Esc{sT)Rp$QdE{~qtgKwHO$)D0Xs#&7J>AG*;iTEeqL5Yl28FXorOwGly~eu3;^M{W48WHBfqA3%~^^58=pJ57g&qpghgj9tmQcS{{>NWu6dMBg`zQP_Co^gxXnW*5bGB7URAcuKM_fg6IPT|3POdJP>u-Xh7iL@OhJQl84};J${-AI)wkY?4w)U1UyB${6QwSP@M<TDt22C1a_o+Da#cMzeij6GJOcB(*E8=iqt=j0N&9JxC5z3kuE*vX6PS3sJec2g+;db^wK>ENIBFZ)vs%*M^$LxY2h+7^x4Ff(aD2L7*W9`&I}WN(cRw;8R(IqS@P4%T_ZSZG_2xFtsqT^?<t(Wt}1=Sp)^w$Te|)YrUkg68nQtaIY)D=lX3}V(61rE<e@h5Gz3m_P)c47;6zCLEeG-<o`S=Mjn~24xUis!32RWT%-%O1a}r8U$-cZeW@#&wB#@g&&Isrg%{VvDna{F)s8~(%%<)h=d#emNCm=aiAwdc9Mv$+hpHF)JTm)b0wg_>KAC8&%veNG-F>KhNqvN0Hi@X2_ROCf%w&WI>4z>5-&v{>vh4)!y?+$uDhZ>m-&~KNWp$dl&m)5llKdYC@2fwdvM&gIZmq%;t|e7Vel!C@vm+YZd&J=1vS%aTm=pC%K*nKkL?5Y6n8tJbq}ARDIF!$HTNki*5ed852L1C*U~$GCk(mbbKyZO1FOHi{^^F2&6kU@iHTW%R-knyP!p|QEM(W@5GmRqy>Yi={4V~;(CSmEp3JqiYv)3<Y4Ibi>WQfkGq^e039yKF3tFVIMP#FY|jk?JwT!T4~%Xf+UeMj_drhZ$Ik@>Qv<Y(Z*>r;0G`z%LPs#<)5TT#{mFkAj0QaYVIftx$?$aPf*LtK|41Y?zxYWW|fB5T!~=>XrE(NNap@13nLt&ISu7iL*qE&q7%lvxn!c(U6*KNk-QiQidBac%5w&G_V4<lYIs@`{s31ip*>gUkA3gNgc{XtdLr6^BnMu_uWBc@*;Vxxg1%!RWl?GnF-oH>Cq`>yQ`HMdQ7OCEqWI<IL{xx#KWgCU|wLx+EBkhDaUaOKv@@(Xj}fEn>e>sdeD0ceWY}N$-Ak88B2ZJm7tF>_QKj36b_p+;j)qkE5TMHVHm#338M@=mT;7UJ%PT)x+SA7Q^9?Y5#_S$cT6jsasBD#%JBoqs_IHvB{MtPRMV5m&6CU5P#>rCyxI`Tm<TCO+fgccNI}a-UFh{reKY%4~)j2p2~QWQWrB;k-EDSGPee&HZUsAghFmzT?G;WRCZT*5lYg!VwJ<Mz2CWY8Xf8<>d8`QVa73cP}bu4u_VnlD-~W%WN%ZRSb_NQ#9W|3nXM^_^}eSLhe*BwD5A&HFmoIllqicJ5#Y9&Y$r{{0h2oC(AyT{pnP^h+{v}QNp~ITTzp~)q&^bY(LbZ3;ERnR;%ysM%~f<eNiS$de4_6<9ZNL(c#sInwG_~Y+@tSKBJG;eKW|CBopTzeNV7jdnnAo<Gm_y1;1`;^gRpP!N^*D;?3((W{zHE3Lz>arnXIQOEj5YxO{e-m#vUB~3WqBu03*T`(rFFQKyz2SqEBd{Blp;1_ZV!IEO8;k7*5x#%9(Yx`59S{5M;zn8%H@CqV3`41FFuZp`>%C*<BbVlA$Q`63x;B@rn+WJ#^{DgH)tEEMm@lY_$Wy_drLaEXx^0-BgIwKJvwm-@uMZ?lixV(!s?#N}&1LgdQhDa_l{@dwd>xN!oa`3qHxtfu;(!M){gverl~2KoU%NQKY<QcO<yB76l4{LWP0X{p=5A?O^P1<G@TdV2Q;?B%RW;tJI=Y{Vmj|n0)$|AOFVV%J@H-_PwHfEt>`5M>E~V>wmJ+8^84$F8xR$LI*u?um<{&O&Qs;YhK6WpCXo)M!y$Lc<{$?SBy{5o>5h$zBo_P7oEF*qOp3W)obrJ(5U!P!UnMYf^O&J?&80NZ%30g0enIggay52n{aC_EQ0CzP9du)Hi|LvZ$UzQE#FfB<PMC9LOm75xtbD#^0pfl@%@isN74(3x=lK;)u46SF*;&A)3TB8bPT*1nNXF5pTr+hKN%Ib69-Vi$LrEWW|RNn9MTQ+@U6jXz&XhKg^lb&a>w*XCQY+1=&10%K{{NCCNCEousyB(SKQD$f>A<0Au{%`Ne~%xwK{X+JBj~7Yw=bx3P3mMZlNMAsr5WcZYk8(K05$OJ7GASM1>`y@$UMfe!P_iH0Bk_1=)8R!WR#d!eTsC`PtGZIuUXvEpeY%0{n?XcyboBO$2t{h?Caipnx~I@MvWKA!kshc{zaC^5h#X9XgGs&+AZN*)P;ebO>>ht+V(NcFSR%iU_|mC;=kS{FWq*J-lO30jAuvuR~9hw2{<W(ASv=IY*wYYgifHR<&|t3}fV)Lj6%FC&ebzQ^ONakTV?rXTzTQncQwzOtV+W5|-r#a5aCI28_v8aBQie82o?|S{-53d&T{dOR}ewQR;`n?vWxCsiUla;@Xo}Br3)Ps#bO5PTW3>jSss>qF5zCEKIioiDHk^th95vv`9Hz2L}S}Vxz&4uW9q>vq?3qKV#5p6hD;jUg**pz8WcrO6g{VCVJ;n<{fV`MGyuu*l`W4X>`XXCM%K6(Q_0<e(cH0h2~3R5+Z?4^rk50V^zeMpbLqK<b+PBB8<I?r%5FHC>4sQd**Vd8Hge%X4oUU3Ax>8q5h4UwEpPAry889tWSilC92F&{%?7+U=hBzh)Y7Pp3^Ofa#7dzMy`J3MzaZYF(8w&3pIHHdgUcWS#tHR`JdfzuO&M6Jla%fM8Uk<%7t3-Bh7*Gth&k=6rjl0@lpuR5amh=ZlvY$=<yw1ghR7|wFo{xD5_vfytP&m!s_5p_A(*2d9+Qq19FRiN{$g=<#|*BtRFB_jQNsKD?%0|8B>i<CKD=zW7wA4juwBDyYraD-FAqKsUq(q(D%I;AQ`c_uf(SumG{d4Rg^C_SVT$F9qn~He(2cZB;qwNG_I7+O%q7X;>kyGs7UIvx}SI{5#qL!X#qMk;LWTvRE1>hJ5(V`F;mpOB_%!2c&JDa6`l807<id-=~mcbnW=`@F(poU=l*AAUkJA{$L>|be+D$kb{clyo(;F$%J39D{y^cTsQA1b<$?!%5Z(k^`5}lgTPO1FvZf#Y3EP9Y?Fl%8`IX|yC)XYV8zxmql3`#B&|FZT*~xAkwm(ab3CG4}T+8R9l;I0H=_-FIP$~18GrhLolkA*@bglrW4GAquqShv9YvDU6CMXDg$bP`dp})1@azf<eXpPqDWU2D0@c$Qn9r!TF(ZPTgHZG533J%*FC!4r$`wy8`!?;ul=?D`D1~_gc!C-wt34*YZ8{@im?PV?hA8!1uxXZ&Uan0p`8I>NU5PAMP&2!%LwcBZcNw1R#@-K<WGnqMTG;OF|7dn^bhJAjV5BG$QmSUvvH0p68awgs%?d>l4%s_?@93&|&(47;=8_4FQtQzd$;4&b$JvuEHSlRGIstl7N!x8X{EV~Td>pa5XlUr3sfIpAMduEi~So(;&R&|Z}_2tS%lXx<>;}(b%0Jpcl)8sqdi57j{G+P{7#9vL!SLguBu28jPVnlrTOFxGu0n-VkNKnUjJ^9j{+3>k_foZFNQ1KtL3PtO2xs=-H76V6%xRQbQHC*g`3pQfjR){J)DB&SQtWI-9-q$6tKd_pycLb;czE%)|<Tz<{dpI3kICXb%sFbKGU^;ImL8b=7VazB_A9P<_)?oF0skgo<o28H>9*~ujoG%dw)w?y&kGiUBoW4C6Sz;coy>&7gambmvQ)%SfOloTojpX_dc=4#<J9n**7%9I}pMZZuwQ^F)9v?U7+74@#<N-h+*-gxn>*!KMS@(^ntQkfuEVpX3R5A(os=#gtvS`;Juvm0uMM6Q9a6%>)lW(aMC&Z&6cyPnvPq|hAq}QNzd(hUuL5cdl<g-xyI!$$!@T}kVXYB<FTGfYOE^}+x%`<0QhZ&(smMoPDf>@8@)r#Fgvpg(L;n+-e*m0}~WzmHN99MDb*7f3Z8VB2c>)2{6%lq%IvII4CqG9Wn?E4!!0FBE;qK4FyX`0jHTast7<qR(Ow5Ryb(qfIXV{qd^Cqu{;P8Mv;sx^lDg-ToZAP4#4a-fi{*J{-9nj&7WW=7nkfp#+F)%wvKUn~*Go-FQBH6;4)9is;z>zxzRI(uY|lAJN{RLm>-*>$7^B8h4<uIyzlMUnSvL?-JCkcDmYwM}}BU)83IKQ-_ng!)5y8<2?II56p1@AX7vF&I0<ySN`6yWD<3k5WBo{e!txm&y{ZdIGYq0I&c%N>)Y+&C+($VPcDG&Q0MxYk`GW#&QKHI9gmyub9@+L?)Y=bW2t3Xh$PE1z<$>Ug_=r?sqhG8viU`higdxJDAc&uY7TY>5MBxgziAMOokbuB3nz`dd*fwOu;2}?WYNi%_k*vEX?tlVi11T0d*MiCnCON%;6jkf>)zoZzq)lcfAMBBnP+O(n>2LiU{@}NF{}`)M2wyRy_a;(m}SEweNw%)$ORchij46f)b@<DWy9`y^b971!hqk$cC^c?@EYVHn_-E5yDhG-3>DZ*(1(|2V)n&sqkoV7F38IoO*C1qmN6p#kE^h9J?2Q6n5BQwesE|S!4onJp3Lka>0%^q<xTSi(i25v7O#(9}Lk6v=*m(Fv=AxFt_0K$@=)=P;5aqZ6dGKao9t)V>1kiq>ybBFLE>asg~@zwYCX`B1~R8T>UQ(zfMGMIB{B@V`h<<E^@N>!vhdM(sUvdJ8vN1+yHSQITiTgWS9(%B01v}uj~uGEONjpaZ`?h$e<14VGI!aC>UMN0QSgj@3=X|4SiZ(59cn79pk!z0J_V=svV=7P?oD8w)*Hmg9KT86S)Apm<}2VoW=;D_%oZK*4UaaxAhMgc0_1vPBaXmjdzuMY>0wLHk^AEK#a=wQ1M7EXpg}F5UcPI?mCsNOd+ysvz*0|KSDd%kpjeS1ygnDK{78ZaE37cPg&6d2my$VTHJv?d;Je9AZH>|?Vx6x1kTXbP{g1SJ5Xv8G@_-wWHBz+{|>T#&JTt3YgQHEkMf$Yl7wT-7blP?N@H@^op#@c1l*2siq&ErA)DW~xC`5WwO+j|-foW=%-F|Rx+ADi{Uo;WkUquE5w+mZq6%foGhtQ~TsIXx^(#~1sN08*lVsacaaV2{S60)U2Xdovu%C3&EU%e<&A5oX!KvnoKUr5mIYX%uFfnSx&nT)P)31VfWOhlQdj>ZVcrpiV%%uX;+-ZdgYw6c5v3eH}^ZEio9`p$6uT1I`_VZa9KIyQRxM*g8A3><2ti$b&ITNW#Q_(+gd*n9^xild#2dfK24X=`<C1~^0g<FpAn`(!R)cCq*>?C&un*h+iL26>$TV<z>WN@wD1H8k)ZfyzY3#@)(7&K5-(pZJpW`Z7U{0HxnO3rRe&}5qNa`vPOY!@jruaW?N5%r;G=!V0<@lo3-Ze*6g4=H$tj`M)pVYK}Yw3GC?fi+-Eh8-7x0bXjvDzW{#lfapF-MO5nljxe)Al3@jE|L#ya64ZA51_i@R+k3+rvx`Va2qO}JX@bkh6ds4IHye`e-OXt=~P17obi|<0x#^~RNviH##zV!Y%?6z7=id9k93P4qJmwGvgU+JOSdPI+Q_OoDo^%EoR3Mm_Fw6u_<;24(uoG_>k&6RLzw7MzCWeSjf%iZ!}O{MjJ}bTYT*n+(_KR^mOEnz9I@poszCx6{f87wGXB(@)WWWi1?z!M?$pYl<?OkX?J#3lF!62~XRaEa0Wm8(Y;$UlyzBbv4thyk{y8(y5g;Av*q48G;U|ucIk6`pX>W$7NsWjYuYw8lGs}ICLy!EGgv^8zX!1v=t+K>tOJ*`uIYzdWo#iYcPj!gWS1k<8*_vaW&nUq1J4G;%eJ^>v<oA-Wf}*0ukZH&8lw@d_^HRv|At<8f(oiqWSFmWij-09=?dx=5)#V$FU?xO8skg;yq1-Mhz9l4%e(oe*0Ik|;J=G3*atb_?yMzi%rYl05EHr`^Dpl9nXw=4~_cg_Flhb#|(b8x^=AD8NoKHSsX)?sY&bx)!z%4C6hUm^stZ@zv?ch5&sw`Iz-l6TwFO(|s4v{N7?L$l{;&Mwi_Mo}uoYXsZyytziBq^67@%fF7;Lo*4D#zG7wmL~o1D9+;qKNLAi^CqF4AA41EaR+Xfgz1SpKn%Zd6_EhA6Db&7T=JS9K=UQHLf7jDOW_b9-HBbrRHt`37+O7oeW^{y2Q8q>&iU^?*^k-=sJo%KyEmf8x}S#t0~T%Wg5@~B3GE3YhAT1OytZX9fu>72Uf!8tvx~Uc+E~`vl{E@J;1&E2xg5Ujk7K;%6>FEF_zcTJ*)i({ZaLRI3*`{5g1-*FsG729IZJ6-j*eZG;T`pB!4``m5o6Eii!*Zq0(XH9a#cfqLd;e?h4H1#TGS>$kCdtQ@tUQW%DxNul*yRaLapryCBoF39N_o#?r|;VOZX+w)$r4O4f{)Za^(A^Cp2pOBbq++CD??N{DzHqqA2S`pn0WFbKa1Y}$s>*z6n}Seey;HM(MTRn6*FmlmmPxw_Id8O{*3std4qAK(cn0b6C=51YI@Hyd-hdo2=?BadJ~3<>n+kvC|OO34<NSLfTbf_LkFbFK6-PX3l7NH0Lqr}OB9xX#OwK{y8vj+~`PIE3S8H)&_zD+dz1XrYU-ljCaf*+~C_1UbPGEV|Xu7wOwT8y1M=Q?M>R4T5!tFRj+A5>t$seAR-*pq94r2M`1ES<6hT+KA(G=-u&wrUMmQ*ri476v#I&MjF7MeR+Y;#U$i3H%XRNTn{8t?Rkoi{BncIf6wkuFKC@^PFXOHS(4_dJt8dkb+AHuz4s}~9VF*j#DdpnBRHb}2wxA4EeqXe<Iu-N9eOXf-LHWXNjx}(gE$=5fQ3}IYJK=}AyTK!gNzgRCd}(Q(<JlyCiq4@;XyA}NCMB1kGTec!M)O}en|DEAh0`4Cr2HMB631VRv?(Pw<l;!pBGiyfe`^5d;}x0X=S}KDk3HqY5pKu9R<Axx2|OzW(7N}Xr5#{J{)~@Y#h7yL7^xTi;Ld!&%9f1uVKWAnYeSnfmM4V^$!t$H(SEbI^i|=qJ;><r*2v(+!`F8cA&b$J{?wuSLAyuYzmVa-AvFW1v~ppl=Yf<k5-ghm<qYa)mh&bwF|2JV@B+@rOtqxnP`2@p)!r=BS9s=)5ABV<dPy)6h*G@T1U}la?W{=!w4~*$>zHeQTFz(U{SwHhC1QwQkaCC1VS!>A#p#=2E2;OoU-4=J*96I0<xRjWu`!=j5lLVpu5v->83U${KlkWw4W58pq&D+W$nXm;QKPg_Eq=_%Crv*+wpF@H9%6(j3+p}@p-~5A^PMJ{gJXx)5jwcx@$>rQFa&6jr+K~SIv3BS541hiSofH<g0k5&#UgLSeghnUt2Uok)!bT%XT#zA*h;-vi&$20nR^YM;Oh`xRlm^0Phi{sHGpS+D`YFDXl1j_EusA0zae9spl$;=ti`p2+~|ozqH)lcC$DMNQN<)yhEDfWK*T+o>FNXHKu`IBPpQkJV*t513(osFfEE-IBg#__+LL1DC=U|#MaMw%rOY6cB@fO-qG8I!A79jJhnKfYi7lA+K@xMgLoH}XPMV|HL>C|;H096{%;ESubejF_ALL8HGMqVKd{xw_9{y#kQt|47CCI<j-FfFBeO6feav-BW{DMGroL#S*xy4fOBy4cZN>+R@*tFX{J{9n${Sy<G9Ol3e#GZk2Rt@CX8%mvhD{Af$dH7NZ0B;dR_;)zPJWbd``L39r9kc5+tBhPGrSVbV~1`jVg1sGnKsx(i2_Vv(glAj1s5!0QRAajDB1UBFDS0$6T!^T2{qCC{*r3S{$Ii;R1N?|Px4Y$x>359L^3$YO?BJ6=ShODKnU|{NH_mk=ET@*rlN}zkDvJ2nneAKF0jK#+9zTsW;ZzgQxggIe)s0ecyjLMN}>;bpC{MCX7t!0)*x|&QVMcFZtgx+Oy;Q=AN+x2RuODEM?y%p%3YFZPC=wU0kf7W@v31UgE(*UDa6OK%OXKVQrmd@0vD0^Xd?(F6t$q(CP1))<1-<(>c*b(uheak7{1UY5jMDMXd7A(gp#+!Oy0_K0^Z+gx(2GRToZ|NE1T3PK}51s@lOpy9O|CfKqU{}bxP(_EgTKYpu=TgV{Kw$8PlZhqSyKobKXQ3E?8nr1x%3v!~1M>^GpIWV1>hUOqwz<KOU~Dq52&t1bOGMzRZ0xO^5^Gvovg9n5zd3oW|*K>f3eIjX-oaNc|^pMHL;<dn%MQtEH%jb|=Dw#^$s@G9<6ue06-GkJ5ByI-0^qpX(kCaN}pgEoU8N5zH=Z3=~VLBBbH?<v|*sXj{n35omZ#QJy!%FRcFOD%ZMO^Ux-YrGhSpfEuYNGprKxheI|d1t7IBW6W+)0k?!kVr$_=OR8>ay2q?UHh9HR$iquWYjCJlsW_Tb;YTMR>&u*n6&d%8x4oVdV5~O-*s*OdMN4<K`XOX7Dg|k$ngTWeqR?$?yGYdx0dzr*l?yftwqyKF*66{)&6eHaudYYrC^xoXRc_DHQ#2@N1zS|Gbjfsp61Txn|F8-_3gcl}aK2Gyk22y>ZBgGM^MVjcNHLtH^`;K?7b{n|5iv=fkqL5aqr)J{w)vCP-9Z8@-@aM9H-=fOGEkR0&&M_h>}ep%4sV)Hyi$wFq7U34*@LPInnLa{bpRwt0qNrGVJ^#cIhN6U#0iSJ-3X<?BT0Vp!41;k3mDLW#Ya6*0rse%uO%2y{hZ+;s+mr>cM&IxS_HSB?J4fkd?5yudkfyizGaV5Kp_ghAme4>iu`vtk7AN6qdH?;mt+KZrm5{ONelvd92;apKg^)W>7x;LY?dT}Ix5S$u^Yq7CNKXRSlA=RWD1S*p0+Dt@~xOH=h8UNHXWhA6k;rE0AL+wXP-glDpLb8H=#NdU4Z$gyNOdDj(@dzYfiF*5@Qc8F%?NK$fyPN02n|(XI3tJRnidH%BxwkQ&eMb<Qh2PkRm@a>f^6=2%n}5VUS?mSpq$!0bTGq&C|Fc)OGk&GI@Z9fhBZ6uxKUq`#?*v{$Qu8MPaTJJ%$+d8ESPQddN7CkMQ72CPlm6kpal^nqHHn0Vnnxu5k?~2W~RK6FZ=N2SWb?aij9a36Vmm3hoZtun-{N2IfebHl*Oudt#}w81lV5N-!BoNTPSyg9u4Lpdnyru7huWX?r$^hZK6_wX#I_PIfsOvVXit;azZ;C#~V()v1GazvB)0M@2{}ioI@Z9J^fcYU4yHh}mXDnxz?d<b?`a5ge+J9aI3!-C5YL<!q|qsNmib<OWvZ`zTPxY0j*OF_`YZVF4Q!&J4&nh}&Ij1Y!UZ?idCCU?fABnvM!F`Z06y^}MhQrn<-ogm?m?7(IwP43`>KmKB7!7C66bE~gI0EhrU)jT*;5U!l~B2%bnVWK(PrkrWm|hkuPTIp$3t9Sl#GQ2@BEQ*SJeEY;$EWCJ+QT0I2!Q~7TaG@_V?%>~B`!0#;;Q*n$eL{_>b`4RXJ2&qgqGzB-mRDTrMgq?PjB&3xr%phVg+D#aSf~6j#4!>MKkUgQu^lwm`XnRert_(8)zRaaPXQv3EG%#ooD!~K9K)K3D>=@lsVX91@fP+QBil!SIdyJ=vDmr5Ri34VeU905KLZw2;@hXUq>0U@Y-#{!A(J`g0RsnDlIPvre2aV6m0{Kugl=W=Z>8VBM<09oKp!*+lli+6n!w(Wp+bjo4Ag#P`FYjqZojTtmAoJMyMs#qJVAy6^xQCu%ur~4d2M$WGbwCF~Y9VOa=us8xC2s1o@5u*@2@3@O_nsfVffA>11CDE5WS7gYTv0iF+sWqIG;=IYcV(m|qyC($`@7pzRjpAvc|PN28_FdXmqTf6qP|}|xni=Pp>*9x9ZeDC5s?7I+axXZPr^9^G|KmQAj`Bli9p_Azw0>ZEj9}~?=Hd9y4_bCzAC!6RXTKCKUK4KDdT9S7+?4hJVr3<uEwYG{2~NqJ;|<%i9n2_`RQX2abB*4dAO=HL`mD4q2vM6|6Cw?z1eo-4ZWElHbx+}M;ap_ilfy5N1Z@BW7~9`3+<uTI8`eTYYH@V5iI6y&=UvsH=pVnT^&;-JoG1ZMlu)Hc~>k+i{g6y2;>I@su8{X>GMh;C)D0ibN|twNqtnaIf8R4gJz%03+tjza(}g1PSh9CQu_<YriV!B5(OHJO{odf_W1bZHkVEf91V~11<?oW6k0GZ|GZ;OJ+uJ4_0CCJ?5Hr7#S9AAv4f^2JV|5=ZH8bHr=a$Ryg~rDISdDU`c^QtDGMkrtUn0OwWF#1fy%7x+2UXskD3oEjLdE3j=9^ByfYstKUdShQ$Cp?IGYv&@k4+0`WSNdqV|fkn0{bk4qa<4$THeFN37vG=@&vvrc)&jh8G-f?y4YGboMukSvvd!_mLl@Fc%^n3>cti&id_oFa?depZV`KGgUsubV_BN2B1EeJdr!112_l{us?dCbdr(%9~T3`-iaVB@iss#3ya`tI+{?1S%OGah_q2<Xo(TK7n9KMq?13-vSHAwiCXqh^eU48s6WXaaUqZCG+}H<9_K-DA=-mL2)*H1Ccl+vHYY|^#J=lfxN(V>@FH83D#3n>5s{TL6L_U!C6^&+Pf*4Cre|UNs-kxZ!54FsgE2SKMym8?Cv;8|JykRhbteFzkxG00FDS<4RN2{`3TAFEmtf#>-r^F3sF%Wm$QU1?=h^zYBo9_+$_RNrh6W%wu%dSo1b=MI9Rhf&d(_Dl*}1+dZ%AA{ZM-E$Xr^+p`N)2aK<d@nRG*gjKRz64zyv#g+>V5%YBIGc620;**|aU~z2oiEA47!49DJux2<*{cppwKmF0I8uoBMpXGP)yRh9PW0448aH^Q*8wU_ZP;)Nc!fisH?_-=d52U4B84roqB&2VVTg`^a*<M2HmDybExqlXe=c09Ob?b-)RFD_EGLiM%0r(6^2|!j&b;%>}oZUvWh%^4VvFVd*T40P<^U8pg-7jmj#gUMf~Ii{uM9d_Y^dFj6ck6ezt3s!CB_ztC%BiD&2R2q8$?^c;Na)0tEOL2{*XhcG)LDk?<Vstbi>0iV64T-Vy@PRt_xptW(eKR|9_DoKIb!X~p(MQt3a(?)=GY-!NFJFD9dGJY9SDVW6g7LXl!<gztu6`6C_p9>+)tppe%sFt}U!s7}Cenyf(tU`P!hZ)U!e=wBB6TP#m`li`8ByJhC{)!U*lX#F^XD%{vBAu!`&{hN`F)5zri6nRyJs2k)Xhz!Ebsx7fZBP;4mWCf&WD&)xmlCqDl${%cSOX|JB9hOHPVLQBkV$7zf~-(*h6HUQfWEiDx^6~oseE?v%rL4<cic|-cmKP=>K0(x;Hdz^XOs&dN<*Ev#v8kp9#t*Phc7g0plYv(ox}yo;PO-W9MoLh6lNylFBowqKnsPgEQkSgp~*Q5X@GLGkM^h>3;~cF#VNCC*%IPP>M><QqWME%5%mf}j%uw6vTPcH%@Fg0<}mLpFP~YNH7tsSWc<3FL<kF+B=|2}LLT|oI(6!-Hw&|SGgG}KV-gCN8D+HoPO@5m925;+4*SLh1Q4Vu8kRVdJ`jqPO8HY6%X}SW=+d_zI{1z=Ax6zy5H_4&#@JG90HF9HBd+myA=%{OoVxeJD}AE0_<k8A-k^nmV8C4#7YGY=DPs2k4y<7oHc{;mDKc<9uiK!ZkRyobvFZT{X$dwyHvG+-8~;zTc0&@O*a%q^Qy7V@Lfvfh@7qSj!5W1^vxpg5)>sI+t+rIUP<{LakK-DRkXUsU41ym|*5U$nd<q2H0NltZrit-c^oW7ZY^sF#v|D+>@&V)>(ulihX9*t&SaEic$fpYFU!X|h6vP!helu+lkRbu|i2~GY2xAC2Rq(^vmd?dxmO3*XKp&IHPk;hiBd-yJp4}$--n56Zs<HXy>?|q*U%??7MdC<VO2_MgylliDxc-<e+=G8nnu!psWh6h`%kx0`K;I1pBNzlwWeSa0AaIv)B4geEz!(St6Y}lWnB<@_L%cT7TWCW3uKJL=&=1bvSi+NPAgv~Sv4=|XY2}xu{b`ez#uU+$!XH*&P2$&@hzd4Fu{O{6&%ZoE%VLGoJu~nq?*FO+=r8X|Tt(38vg#FjPu$^V(-l7bnM!iU)*AFgdG*_|c>|1TDDtD;Qc63XsiD;29XW2E_$lJZ&e{3`0s-z09q*z#)_T$kTD!nsh%)NWVJT3B+Zzr|PBp9$pJ|Q*2S30_z0<O_fFvZ=Rf(^wE57T<<h*V#ID1YM&TlFVo`z&mN)}YqSq~@^!i!gKr0DH{<)gJoyGjLlq_8kZ<iVkb3qu3(uTCjdwR}0${h2Z9rBIOQ58<Z1E%9M9c&?FHdnSKvuNYyF7SB~x@eFw}Fu;y6E5dj1wBo9kgc3m)GrW$GO9yRtOt`5nQA@eUZr{L|h6PlfK4P}yC)u5(<0E|L3U8LthL<uhw|4vQoWd=z!jpf9vxbcdt{X82EJb)~kB#LcLfSqiayUB|33kvWMEi@_0w8v(wCyVz2g0MZZMdGRy}u{14O_tkvMMW$V(1{j^OlhUc!+L_!f&=4Y<);@XH-?Uh1<_DP~JM!^#uU<!)<PxL_aC-?v^(7pL4JYYVU=5##pElGUa9y2X(n0;E>x$%fb1Nh5x0${|AaIShN_N2bX1|;y{{$EQsYq?F8v?UkxGz#NVAqv>pHOC|xoM_l+^b``LW4&nakN5zVK)9cAn}ve2#Yw^U;NYE8M)i()P{I2|SWgMqwR#Rf4s1@r7Lb1A#Ur{9G#Y#bKZNh8WctASiY1Qf95|CM4_19Kdm=OMKA=CFi$sl{(aryC&`MVqxip_y?V$C-W{Lt|>6nyrGHK7szO$U^={rlX{b$<A(<T6ydJh<k&|1?=A2H<|fbV`n-Fz};C|Fv@b4>dCx4+y{5jZ%BCa<-2PvDhl|L3$(t~#iQ<BpbN?m+TV(-&sjA1>I|E7qq90$msJ%9UASa>kJ_VAo@FyZRi2*rUF{yWmoQ)>W6A+J97r;j@K3X2bZ-G$R_-&o86dGyFIsbg+^}uKg%8mK9tA;-ccqPW);L&6;9=)$ttuT42qRgQ`0{WyvDyyv;6D@Z;km5!09gYlh6fH^o<3__bE%0IQ3IzJ=GOC*d=;2@^$1!rwwUbG8W2{bdVPYHyo3L@6uRUD(jqoNvrLv#R%&{Gt%xJmf(NOS3B(MvRK6R5sFHQB&BV)Q-c+3-Co`}I(zl=eI4$?oQJ#RMQ!W&tCSF@lIW8;t^;I+o19c*GHWGI=Nyv;1=Nf`r&ojs}!^P)f9>e8$T%+JfSlb!`4Zo<{Qzd~+s-bYccgOELOm-oiDonkgJ6<!Aq*dIJ?~a|iRY>pY^(J1+?#|jFaNmEU$2@kn4!LYp2~O+f8z|#;Pl*mE+YpF*Q<pYA#1`<%pJI8|Mb&dRqx1jaNgONyYOwIoLX%;5EGTeTwXoiH-x}&T&?N9+HSM<<3j0+ORJJ>}Q~k0xx(U`A5KSkBC8^G1ZDU)Pz`FA1p`FRb@$$AJ^LtHu3J0V;=|D<2#o{?U$}a{E65WPvm1v(-bF(91?;OWeu+D0uUq6r&qTLw^BSnI{nZ>(^VjJMJCs+o~1vqATgo+aCI!xt|72#m0*)<@_!&M_%^0>LNH6NI-?FV1%t;*!%9Dvu2e`RkyQFdAEVlDjYb^vUeS8NOK4-&S9b9G1((s-?*&3dPiJdVneLBXpFw|`*B_OLTp!^>OlBK3zgd!nDvz>9`YAvtYe`6$(HmaXHL7O6+EH{VNO_gBmXvB}4Gmfs7{!^Eu0kS`I$i53dVRJd9x6F8x~{R!-$)Q`W^*mOY@734cY+t-+Ib`<9DnFMD1O)S(s;`YWnhNdq56=%Y`Vt^sZ|KNR|8Cz)-tdRJ~*Jg`$6K0HrtJT>raHfPS)GHXu7ES34a*fOwQzA%&<r`QdD979de*f?C^oHkN^ehXN8={a!GW>bNY_JfzOuEgaat+t4B`HpA19P`Q1|zfvVMVlZ+Szv@VrM)92?E%fw;xREW*Veuj&vN~+O^f8VO?>6Zz<K}fzT_pVS5U&!gb&}foQ-c3qJ-Vhzw|+S*w}VLz8}o_i6_WW3~ZR^4x6Aj@zMU++p|LG(aj8<WV^1c~*E~hCHSt@O0Szj+jHpD(gZ4RoM&|2>|EkczM)9sS$d|n-1Y?j(~K|&phVU9fI*k^w}1^3q$jt5Qc#%Ag*3^WBI^h;1;7&WaM~_<ICc$D|FT{`g2~WYlRkIHgK3yGBNv(Gbq0~^~aOs`~805pyPWu-SmLEl`oG%peO9FHR;6%A0;v8f$>U{<emlC&3;ZWZ+OPx{T+GYec~+%^tu$1gAHtpnJwQt#gVYgJ{V#2Rq-QURLcW3U9CM=?+k)xd^eH;IKjEPO6<UIU0S4E_+@#bUYhJ%N*Ez}@jURhPooN!%P9YKkG*Z>M+nLF43_`25@M!V0*cGqzAU4W>+4lh^R522$rO^#q(pyHgZRgZd`~N~d(HVbmTjND)JapVNx=%YS7x(Fj=sS(fBpBNAV8?@8UMhbIVz#1I0GY8VMNpMsL<vF=2&SYQh%=cTj4DTq=~&uN2SWPK(O*l59wQ|V?b}q)~FTxITkrCWSO^3i6rgK?*d3L3TUJP&llh(Nt(ZjZ6VZJC)4miJ&sF;W+hkCFc=7p4|?n7_YBe)V`oZjukZoMdMkQ+pH~`K{%0?jJtf=l8`(b{f@y#{Fq!H@<KU(?J6czB#swcSDfj~e6utbk>Xu&OpUUY{vKJIMK~uxHd{uGr8!pE&;kgl;tX^sCXwx8#`YW8z;>RAy&nyQv7Y)?H-RjVazVPB&K!yC1F(??RttY90H%XudkRyv=MW8BC&1qrh)}WvbV$3hjO3tms`kEqRCNPwjE{XY~6XnDQgNrBzVk3h%Y36U<Nb=m>_T1U#-Z3up5XF2Bd*-$mLaqYoV6zw5Y{ea;w%5QXor*EXQkqMFh}a>7T}+!+z3+S!YW7}Hpak7G4O(9f_=qzXe;l{mjDr<8dR%%h{jQ5`?Q0^I@ZA{;7H$}=z@p;g$>jsG{OS&xI*vrX<(k)`6I4U%sPG3sNGoIx!W+cCarLXMdkZONvko&P^(^VXiiyf+3y*Tpsivv%<R08VHK9z#nSEuI_@DfkUsJ*)ibH*7v8R>t$8fjmmU+QSRQoBAlb|a<NSCj?W$6)Ral$7SO6Csgc_LnDE|cn;eE_ACnSVK=B$H+eN;|09gS(17Nxfv8X#dbIgKDyGS{T8dsD!q^SH@;CG_V@sD8Vv_52Q#vZ#b#f=$N9pqfr2e24C1(Bx$$!Qic{SJA^pA*D^j1*#fgtjYCe1hBZf$9Yu^u!=c)xqUQQJtBzD`tqZ9z$r$$8vxsrR@yV|@M0AA{MhY1!H^hsD2N{st>htmsMfr+EALDk3)ODxja~O3Xuu~vY$PE0n^J;;T3=xom&5Jsul}?2l+Oa|742ncSqGYV#&|4Ky%d-3j5du#W!<iZf&+tU^_WgMY6f37syB5JN?nCSZ-w1`uf>5)A2#qD;53f8z$Qk0x!a!)r+$Q^&he>277EYg?qaN*Jopu0kKyt-0-Jk_?22h(r!*!FVqK!0>gZuv&A==hStdtEVB+enBMl!er3{lZq!aXYaGGPE1M<q(^Lqnjs=PpNS(;9DwHK{SG5Bur7ddLq<AlN5Os*#}{$zn&*`eATn4dUWuJ;7QE9^sKQ%nI$@(j(k#4nrV89J+V))sjF(>jo^fG2F~G(&{7hgyTLEs$63bItO->&3;w*q=pC;i~%4_Hj<VED`U4m(2eKiYbQ1)?%%v!_(@M*!QX$!g`vUaZB*W?js(8!#yj$KC!vxgk$X)Iv>^D&va9P|6SE)OoV$L62cFt^{Z|vngN93h{AL4eO&*qCYiP3G08l%lkBN_JkW-)wT9P~iH8Fs$2ti3hov@_-=>0O8w<2bwGumu>HMF&GeoJ7cR=6DADlZV<D;h+D6JUjFuWIh;`4%8SBJ-0+)SP=g=$kz?uDS+_+yOAqK~x>^BydG$Dxmz>I&eki(@D~D^&Mqz;6`z|>Z9SVZ4kcrM@Ujh=uR(ELS~ous<mSJhC|nAw1dpc4+@b);*S^{F7?l|v582}=`@h>%L=tpJM9{j$uxcEeo6Y*&ZMy|?m!HWkg1pXPzRNWv(v$UewoOm$xM%5GZQp5kf<#k&LXEysRB%eDQj7OYiJDS+u1LR&>yH*-jGRgiFhvoEJaNlgDNUW31%8IZG<tM^g9b)=Dr!ia5*Wc@pN92egS4S&m%wm!nPD?kvLgTE_a0tvUnvdBN&a^VMy<5Zy7)Lpds#Tu-=_;>G&A1=?<o8(O9Lb0e6H5(^c81llwGdhn{I4rjX`qL^2NgI!dX_KiFfVt#%bRAgp0z5EcRWz@sCU6Ts|UrF5qcC6|lY7LZF7A<+f$i}ns3!J&Khf}P$c3EvPyzPcF{G4*Q3#E-RThpnWM^jcGx5vl<tnz22UO^$2T{}W!oqi2XXkqZb;K^6<|gij;CDb!0;5}bu)HFh~^YsUv0gg_YP07Z^)H`t1egrYYk#KFjeUS5v)<whebMx3uLHWAZ6jL&avL_NwnD$8(>f;0p<DQ9<ws?8O4#qRpT>XFLC9!=&*28pMz#&T137c1~lgS$Gx&~g2MKBhS|D(?*%)mdgB*b9Kw9(AADQAmLB<O{alQME_eHGHW(Qdq-*OG5!RU@ct3HT5E2ihK0?39yAkipx|G!eVkT^2lGnFbp6Nu%WQB-VhhR3_3s$1lRpb0$yMj>C#LMJoYcZ%hg(}P0ps#{jv-EJ(ON%-x?nPnhagyZE$%AbFjgOvh{mEmgieq4sovi=3Q7*k@fYQ@%kDR)z_N{^46LB_%6_!?YG)KIGB$1?Pzm~pYeA&7&6+mv>lxF`@6T|<_DL@i9s&`)Oq53)^^`aYB6lye&gJng!&r(HkoutM_?HiH>yD;byTTFRP!o1-b>0N#Y=fp1G(OgAeOe+F9Aqz7vKJb7dSHUY^A{xEPzD+D%yZvbz!L1-ti9pTlP_;@wu~u!DqTBoj2BgF+bHZ;`^|sf|{YK{R-T{4Npf9Gmt3A$#IN>bp8N5$c*Vd>;bm1!*iP!Yu7+He&yf>@2lq1U>xg|w@|eroGa=~&;98(+EU$G3@iE`<<a6*bA3&#eBsAU?P`iJ6+3|5@rg70-*KwE$4aUyEyt@QXj&Iwa=d07FCSCUJ!v=+SWeGj(1Y+o%dzv_THzP+=@MrXNIDd3{<@AdD@Q+wEJdeQk%-Zxmm4VwP2&8`B!|+NBc(DrSCxyh8Gfb5H#2~JJB%1)%wT}u)2b9=K?6EX!$(dbUoRw(qLa4=j-!^tO)7$?V!~UjqrOq0R#@~P4MwKtyzVj?tfacOf5mwpU3T@!+>0>8z-ea7d#dDep=hEUNHF>A`3dCN5wB{n#giZ;km0p?<0IbT%tQ#M4$2HW3<meLq3fygR9(#aa4ybRk#Ab3d?-mm*~cE(KwzHg&Gu{viRML#uH*^TJlNXB+L6%}VoOq>lhKwnb=*ivMS^s4X^{q(4*<W=Oajy{u!N$$^5>d(u>P{3!q`K+O0K^BjNm2vJ0)(?ARcnr5n*wvJRZHfT9MIHEO^mLH~AT#d@~`zon~$0lI5b(18Rt~#414nRJULS5LcFO+lr_@mlRm7fDnc5lHUZ&xN!@sUZerrj*Cc;Q}NC5O&1`oQ5YM?0EeH%@6`ZW5B)sic#fD@9kGEH4Lc}Z)P{l+aW8)O!0!Qymqa^{K@bwDK@ee}NC%Z$0Jnviv*Knbun+r`pMw3M2_E(hB{s6`VW%#)fexVw=<A^WNw-zh4Z?coIaKmlt`q=$=LQ5sQ)~e||99ore`X=KLbMnW628bs2FtfD#f3qHA86--nrU{nf6ZRa==t~eYl|Lvx@K9BDC6n7dWLEmnLO>r>Z~uwB#0pS<bV>OVqsShw?shiCP$q;V&GzL*?j{Jz|OAdsk5K;-k9T{m$V|yMt3|v{+(}Tj284Q{c}9NdqyC>6@ZY`8ShVXs9cx5n^%N4iw6^&G07RVHzdTxEqrilh_7W~jvUUy^KL5*0&~_Tj7IV$@!X}wmDOuEc}SqUyL<}mo%)L~ta`?g-RoouIvE1^Z!7`$`I!^3Mg-IBtrTC$C4g<C62}8s7=|plvefZBf_RPp{P=t@)iPmfo`zViH$rFE<eW5sl_q#J8*+I8amsl>B#Vp|+I$q)Ah~0?043M}PB6qik(b&VH6t1EI=E&AL4QoV{?2#2OI{Dz!mk`}ER#TZun7dUQB`sPu)<pq6=x7qlX)4gvn~Ac?$4E8@;s^@b#e^3FZeR>Q7fe^r}-zC4h~SxDA0o+@&bpMUU_qfu{<;XA*}uHrj8k0<1A??V_B#APG0GRxuz8S=A%m;MZRdToPkH?5veQc&Y<z)LDVNuIYWouJ(hFWu)&%r9kL#M;!jD-`{72S@cL78ac9HaHOfE$Rb0-WB0KCcaw&c3a|q^=twdF&nL;#%thpSw=vklluAsga7)L0bO6<#drtMpcduNIgCI|rorGw>6`ZBw{h_6>)@>Z<xpz4cu!g}$BUlv@(6GUwFnjqXWv}?o~wS$0HLLt-7d~Qrfn4J=-6DS;nh4=7hURCgJKzjp+7CQQw4ketb<g)Y75V59(r}aF=OsogLj!_29?%BSUzjeLmi6)~%TDW`^%uxx4Ozw^wesqp@V^|MhrF|1Xt?;-{Lv_S$L1k9}XH;A8``a2oLWU1scO^t?iuP9_*m~X1*)A;QOq00Xr}RzBJ^!F>t%d{I<Gp6xO$u}i=5Z|zR>2tKXrAr!36OE_2KXBC68KigHo`xX-WhjZVeVLuNP#@!Q4JRPQbR5h^HdfM^73>hE}q*AL$swN8HV~Q6Qn$#Ia40=Gi%n4*BcLTs&L|_Gb9$Qoipj#eW988bYce=<hG38>TDY)S8|6{8LRg08PYxx^+f|QpzfOuTXpNyrfXEhRxJU)j$^?&u;(T|t5Si&(O7QE;w#3J$N-TJj@7702@7+@N$G51#zIu(Y4!m^KQ_}1DDa%d6<z4B_EzrHHaQHOkBgv?)lLZmq6|3Cq>Dw9?zeTOa$m7VSU`bb)$MgA0jEGqkP<-_%CE6!ng2*OVJ8odP76O_8B{-pAti1>C#LA@mK1ka=R!ENEm*?EMnC76Bss+SGMQQB3no_&U`q;mHmo^<wX`aTgpO-LNrtmf4srktQ9B=n!|P?~dO6?&#^+Gn-RrzoGVDd{K<aA}Fu^QsAVvEuk)SU~%^-`rb2v+FurBR>T8+5L9-~6O5)O0KnTS?H-P+QmNFk-s7oeEht=+wnLKKSwReR{IQP=|r3lYgJK&oz|>)94i&@}ojCrmhO%(Z#9$AD7~NCeE2RncO2*qdpe+DUZsxrM;J;{{>!n543`gMBh=_>!dd$IDqekyb%K)eEWT3weqRK#nm69QbH<>ISWn5+bc92j{du8ZMqC57m1fr$wQ6)Wzc7s{B$Ak>Re3fnUM(8+^cCp5wIPYKgLUnQn`u*khWBI-6>7)+BcK#*bfu!JQtKeB{F~Gs;LR9T9SYy^l-V*Qv!}*aQe}Q%p&e4t!OM^wl)Cr?Q4_hEDW-)r}wkodNZtb-U_pl~jJ7OGWW@lY7KQq;aRdkzQC5GV@`D@OI|BOmmdj;g6-GiSCxtHBtUiM1cjU+7PP&z&19iGRfaN??bH!Vx5zJGmg=#C38ZB0o1EUp`tOqa&l)>4>TGPw2(Q2os%=I9FhgqpQ6-;H3rEEsR-4;mZfC#Nsf>UO*@ekm5qc*yM-wMTm+mR7h~v!urp)@cUkzXi5;=hh{BA|Lr*BU2`^uyFQ-Mndj5g?6%Wai3@pQHBxlp+XLsrWe?7=jk@t&(HJT356Y?q_*w>q6sYwI_DlCcMlpfdS3DG<B-cD}F7CoWld8u~mJufbvvE;)TvIzlwN*;1SQKu@=Xu+*G6<A^|m7+6yQf`sNjh)NUoP3c-a+<dO)lvY%{r!+C3%ay{(maUJD{JN%VzeX^L1J$Sp_g2@>!qQ*6v~&E-;ip64h{`}x$TVi!9x6L8c=t}`E^&;-_F^YS$wR|i7F842I3|PANzb;eZ8GOti5M$;@yhIKUH9`M@%l{C9F~H^Y%lv3YvY`pEkhAv}Sh>X)Z?N<q1*A#oa)oodwm6$`q0aEr>%0Mnz`E`4p9gCfk;v?l&Gl^rAXIJ!A4gzFC0os<y}qp>5yz{6kj}Tv>L!^^rBC$0eg+HFM4_AyHHw=EE~y6Ilszy5O1ao7IHBB1k0J4~J<7NkCkvn2#meoL}1!1`g4EOo%vT$g$+p@w;{3?Y=2*IQUEue$uA~vu>&C`XrqS>vlUl`FB5UFuN`pb_dB{h1F?{QX3b)Fw8X6RNI^3F3E}f)PUdvL1e%77sPUe{RM@};0<94+fDfKsP^yH8^;r{8U=C(wbexhDyTS2bJXIoCe|2IvfzQU9q`sw=roEEHRsE+SkS(o>>bTv3{6)aW%eUKgV?wG^AO>386vp{n$pChCkzOhIe}eGL5@JG(l&nH^2D7*3|}8z%;XqOuvCSX9!`#q5QT~nD92oUVg}<8OJ3R$On(Is^@gL-5RbRDi)D0qPGjVJVEi_WhziVzp@@nW33bBe-Qused7Fyo=Dn1X^%=bv(vcAdG&WU_2X^`Y;%-c)0k86O>?M*5>A99bytckH?!uL>O$+4eG#pf|un9<wDZDJU*Q}|MnFSAvov)wC6;6mdY?LV*Tug&|p7r~|tgPqrzg&PF*H~Jk6NxLhRHqCuYs<lkKNmcAPZz`nu+vQ8{%X@mCQ2`mUGIb7CVZ-*F0Bs)!bmoPuN?vf!KZJ@eq(EuL$;U0_;vF_i-S7dAX=?BSum1Xr_8%f(UmS%Zh0#@-X~L)tF(;(oqF@j40BkpV_1XDLL=DzlodY31f@HN^sst7Uxo1ohuF7Go$R8t4H-1L`pyjI*$oIxyHY3(I;YQ|Auw$sRw=X3cgXdft)m2vur4CXB?6$#ql$MR?iTv)NF_b$%2^|^6bCwbNt|a*UqzA5@ZE>Mb(q%{6*KYvQdq`x{%$PfUD?QDb1WE(voi9qn0u)fEIvS6`-<aTD||GckwDv$CEu+WU$HY-84ro^R^x0mT4+&OM)gHw059f?*t~B+5@P$&@DKH|i1&}0JG2t$yfFty&9LmIdTBQmlbS1M=s)z*B_WIFTjEC^fK=*Q63Q>}+x!3}r0YF*Op56SNrihp;`K=7<;aShnLGaQl98O@saIS3Ji3Libqz`C^aCTKd9;zeP}QhiBY+vRwWqc6hBVF0YiK_Xe0d1aT7G~ASI#LErdJ)@g}6@#1hy;hbqer^8Dq<i0?=c*YsjsW6aQHh!+5-&Y4Z{E?p#bR0oH58+JUruymgrudb?&6+09dk=w?p1IIfJY`LHm2ybgnTO!(Dpm>3Ns8k5zE=L?4r=ONb(=Yk9@`5$95L(-BI8Ooi{F%Z!>;LFK<5MqjFk3TTD2hsGbkmS4?k2}g2z6MeRO6vR!7X{UD=lCf|v(4$8C>!*Z7;L)90DIo>uETFo*1w<HZ%4vCn7tHdq!P$}A2Xqp$}@Ez71giTRk)PuMMElbOshE(5uRt7INipEaNpr1X)+<2H9E}|Yjt0@KdIj)vd_(ocjTTYB=9~f%ixFdARQURnvtFH%nt7=V5u}7X1IfM(p*zG4$#QwopEjL?gr+X3T{h-3F4HTs9zxM9`r2FUG%ROPdTb5Lu24fFtPNiu}pcaCy>K~6>B+r^G=09%zkvV?B7PGF`Juma2!B&M7%^+L=CREH#S!xosj{lZe*<_k?p!f9=2rF295NW0O3s%Bg;8nw?NuxvT%<JQBl8hvys8I<&!|-@K=(z_o=C#OO&F)c823*y_vN5%Je@-#rKojY#3*PK73PR@wA3cPT83i6VscAu+Oj<C$1c}pV?_f<l)eg0ZVi;QKxuCk!*NgFJ`KoL1znUQNi`}O&<vHeuFJX{-O{vFiD1YggjXjG@N3Jom?mr)Mx1y&PXu~%-vvJWH$jlq1=4==qFSCVLv^<ZNy01T#EU)KA#Qfy9W7Rv;NWWFYS6oJy2?e!hsx2tZmBJB1IK-;67-p{~^z8wm>ZOx-FKouZ&$)sa1F7IMqGeJFPB(NZ*d5OVnv-llb=`yp-~u<GP&z&K`|}oFgp-t(7T&gsLIX5Pw>9`TPT!Oo$}*DvxeQZCf%TF4zb>Ef^xm37pu@D&p5GmO5)(SY!YR^*|M#CHwapqeriruN|7IS%@0=O&qUr7ILeF$g@`g*$KMAtAVk!t@txYSBqpqe5URTYj!^g60&c#kn_b|2B*jeWL(HBeO#e-htr0li~hT}<JC>li#GlB;DNIgVPn-qvj5&9ey%Fw1C}j76w`#~RUegBk1MA;x*|$i-jH?onn(KHipOwiK$V+@h<f1MAqPw;*F1`9h6)nt4c~o_*aXVqlh+efcXu}GKl`$ik#z!Q%NRQuP8Acf$k)*B2+ZPrfs|E$@7Rl7!9@d{RD%;Zm*crt3n#5~c5PQpZwd&6H00+PuIbRZ5oAl?4d2R$WMg~p8y2EE&Its1=AkQyN2e>9e=K9loO*D2<s^502(y{HrF1J@z00dcOY>7j#+*FgJ}qWU?u=Z~*4B|?Gv~s%e5&w)qO2P>Nt{xE!H9=Z)w?Q`MK|K^jGNYQ4Bd!h(gYN|M`T$BIwTmSmXuU-gHoXcPiMGKG)rLU-G&p%7P8_CX8qgW_vz9yw9@ie_k@M$g*Qgu5YzftXyQyNQq2=02B|~^cg040{oNp{zC;SO(wm*~t;TG2BF7z8>VrN1UwpM+%RKeX&s~i2k99+bdNekS8+G<$!e<u3zA5Oy`ingNPWn3oZ945dIaE`vC}$ie1gWX#7raz#qe`X@axsmvQgyVh^F7m+B8@Cf9Z3~e{O5+2Xr{%no5Lq9{_#`FUp*{>4hZoqiWL*O8@^-5tXmIZDS=M~l?qCeI5KUy9AG9!S~9z_vboYo4-~jmS7)q6VASWnn>^Af?G)MeR4dv)CS(EP-BoND07xzZfFf#?2#E=bFl#o}=#8YfK#DvbOBiYxsWuRLZJE!bX5>WdDaD2jzmgPvYrt>L8T=p^Cz3)@;*G=msBWaisPIi#j~slMdab#TA5Yg(=XGJ4l~K?*YcMft3JFpBd92;E<`Wc-?o;S5b&&8}{oF2Kb3p~yV6uR@F}T2q963}vlKeJtA<BHHr0)(x2I!uQ{vfQJEI(0WWn^J!Y(9FBL9WUX37*Zk5zgLbUby5OQI<s50B4|s*cIEf71O}bS#Zfb`+~_zgj3eBAwG%CZHm4!Vo{+1t;ITpmtCI31u!)!ud*P<PgzJ`MJMD|+%7X=E?@O5e|<6kK&ivhjoqoD<*Q?B;;M4P4&=&|HiDtbok|>@VPG+w>~E_%s^P#1hNbmb04W~2sKrI?nK}ytnzrD6TYSGK0DRU=VHs<yeYR@KBNaIbsbB;Jt=E2W{)Ys8z$ZxxHPAaUd0Cp;@car<l_^P3M8aHXGNzj)bfYaxlEKt|4$i-%_^>EYDBim_fEWl}Auu^sO$hQ<4e6n%rB|hfBG^#j6;c@6J$T#(2&tbSS36XMGCH5<VRf=w7Lx{XaVg4q<JxQ~1?ZzssF6*;k0a!GXU2CMNEYQgX>$X3=G|PAtRq@Uj3k4^y$^7?@)7NcuBm}?(hg52&n4~Jt_=MxVYamF)iKAnr26~Wnid6b_qf^em|zAFiP1-ZvXb?h*ZO-t!Ht7vv?1AIda)uIL%VnuOI7kf)G8J%hI$oZc3aL7tqKFqG)Av&i%5k3Wx~69ULk+9JQz!8V0eJucM6IY2rr5i?J%M9N*dH!BX$soWzZkZbLc33V(aYXQQcSlmmc_ULkt!N(JZtALoo}0>}Tebi;xbph+chCtgHx~Q!3l)DmJZyymF0fP2v;QVKfu^l`L^A3gI+APg-zRN>~Ut_bUU5HFW?fi!5^=(Lqfuj4ETPEp#njfD8#BNfs<Tt(JiSqG64IIng4EjBqBS9hM8Sd1Mqx%zjy!!&}=)nEs%<{Z7DfbLpPGM`E#d5=~hoMxuZjZOCGAdB+u@?sfpufn(%RRCTLL4z{|%q=gk4B;iO$jrbkYp#lH^p(uNG{BpIa+yI|Hpe?R@8IYw=dU9{7c=2VVN_)?${sPKq{Mt2F_2A*HsyT)?E07@!V*@MXT26g7Ae(hiC<*d|(}`pSG9OcY9#_hUcs{2GAmUogZ|x4fl<O8x0MS_Vz?BWHDZcYpr<h_3DBeH*pa3-1Q}9lle*lj<!RyL)X?55<)gt&W3f6IFQ^a0C;e`zX5a0N?RUj})Xs9Z(E?@9S-D1mh0LKrql~)I_qD+n8_ig#1W9WclhjqbPjV^=Dqed5<I;7*7hRVRuBZY9D8~zgo8Vx1&%6~0594o#?dcW?eOo*!~Y*4p;p*9nS0nhMMnW0@gLi7I3+*X-*ge)plv?=hA!asEZT_Q8GKYprS;#_ut1-N&v5L;d$^3t~C9(w<RTe=qk(liJR^mypm)eZFjx{Cmp{y(Njfh<E{zzH`@nsqt7>E2uVKLx%|Jv|{59W`<K9|E#O=okH{?%qOGmJYob@NKvMx7xy6)?IXi6{(_Df<9(|Cn#Y`9I-C=m!~QfmPYbUNe1vRT&=rr-x2o!pc$G~CwP;MN4_&M{Or{aXvkR)4dB`BzCYz}LSOzR;vj|H`ExeyXdo2RZ3txr%sdXEpyJDyNp*Z+#lYEYAYh<DKthluazxROP5l*diLmj?zGW68pmL>eKUugMmFF9=>w(pPpFwC@<!ByS{)57sb9ke7?8r+D3FZ$sr%-TetqLJ5n)lmeM82FNx~(f#e4XXV5JA!zE#aNzpsH4G;Mqp4mzpb@`_gC(I2X-oA-HK<BAeTbfuK4L)p%Lz+tM~ZGD8TsI?({JLqsZep6_VM3{J}?YG#M={U&Lg9TE6`s}CnNjVZ<BkvEdkFHt0XM*u}LCv#633NKiCl~Y7(T#*(#5pNk*$bmhe!m}VOosyfRGBV1Q&RSp?0sL#f5BKckVp=N;kTH-wJjn9g5`^Vmr<-D7kDHiRFOAlpAXRKM%S+(CB~^P)%2|nUPqB^@?es~tzddVXIdw^Ig#Ed&#Y|~l7B7W-O;bo!IgtL&1<eRXR{L&4N@i;*cU3#I`*1*0_3!5j^Dz;NFQ}$^!_c@wEEc8IYz)&TJnH#BI3>zLCg$|yiF;BG1I{e)PTQH!5exQ?-e<=Uq6p-Un^!Qo83GVSib?gnECE4Xs#X%5xy7>2;kDQ;X4?Q#IyW{=A(>C-96+bt!)1YMcAtT~__Fo$vei%j90NP_V#;z3vnK0{Xt$h+lM<}lb-Vd8i&IKxcAhpB3Fjl587;ir-VqjjsR%gTpAtQSMy%FWu`QP(%X-u__;F@s%HBTM1Em5#-BsKAX8T>?g4~?m(3t;vS-~nZQ-<mqYHyy2Ht1d1_xUv;W}^*jH@jl-qu-=mgExTSJ1g2JbWmjFdq?*j0(TGwsI4R(Gb6o#;}a^&emT8LAT*I*ybR2%rtw4x*YB<|uLVKe8k{mG$Y5G0j*-9}E&;X?R)H_B81@cZlOxHce%hIT4<cTo<R}qnU))B-R=_eQp{Md`4b>SPe_()}F0xdVSBZRm!;mZ9@x9JR8i_Y~H2L2n;2`RAcX?SsXCV3O`uSFBI3?iOX5OlAz^8Dio^DHcwq+IV##eyPDvTW+7ulU`2l9IT_81JDg2V~=wFO=5QOrBqu}y|AO4B7wWg4RBzD4US*R+I(0I}}?17lnZ6KOBHr|qA_yC0=>cd&{Gg>Koy_%U=Y?Yv-7)AXjx)KOgU(=JO8dUrWA6Pal<`jFPv@Fa?`ow1q%7QBeZQlIL$ai>d*4CGM38WobkflP~7!LPvPG9onFSO@hxaCU8ypI>Jbz@3hJ+5P%l<Trqd_%WC7QHd##TkMW^zzEKHI$I~{Zv#}Wz%9{}Jf;()`Z?ug#~yY@M2WLPV*xF!9@Bob3zTwo?w!Pq@(3fLS^m=we9Mpqh4vvwPSJ;sZ2**wM|8xB*|tP47Av|d$6d+P{GS#N5KHMSE)EmkTm9K128w;a0S7>Xlnzp5Uv)!r4O*HiNla;e5T;%TE6)1s?s^r-@+}_i%REeSVT^mEIzfo=7D-r!_;pGmkM}Nk-K^#xb)E5gbAT0qY|hrheSD<Q+bsZRw1yZ^XmIN2Lcic?x|t>Xll^6F;T*)kittB+(0or{$6xTT;xz4K&F{l;xhvy|;>c4@9>I02H@~}L6Qh1;QWCS6-Z@Xns)Rn0JSpXt3$F66KaF+9lt-cVV4Q(VoQy%l1FDftvhRK`G5GXaY31Oz5M0(^#Z-P))6|gBIpxwQudRAHLm_3a_&<qI*T;J;qz9xWaVkXEIqA>;B1R&l+St0rZA-S{>TJDa*@+tXYWE8Oy8J2bnVG=0hQmB^l-SSg-P}fFq5px*VU{v^q+H+z3d|n2yj8XDd0N2qpl&?Iu=tH}nn;vM+9s@x`twhrmpGF_e3yY2p&}mhp(55Dye$B&Wy60?3P6NOYLB~fbvik?oz?c(9lLoJNa_=zvnh;f!cjz)h>VtZ4EY2Cor#!sEI+IaSr*E9g%Jn+gsN^WtOg4v)Of6@OWujL|Gn%(2|PH69w{;E^d5nDRs-p=umbsF@~I046${Gx$N6pN8SvU-Ye~=3Xz1a3UEIeg1F6p1#q{8bXRd0Tci7szOwJ68J3|`{z~bxQ!wus@b=oDm_h?d~Um(4b2JjT{vc_zhNAn8OfJJl`hmYR9t0R!$N8V{=&%Qu^L#u9Fg5t?3QtV5{2?_PPYRUtr%kc&88dRQ$0?cbZMa$63cv@I6Yu3}Dp^ZY1g?plp+9MM_njK(YBE%{M>S}*U7L;yc@~3ymk>W66G&Aw_<9Nr&D}nY3L<{4Sa<Y9%5S}M4fg~W>KA=Uxq1&kKZyeo2lHWIKP@WPt!>G7a|MoD(sdx%jrtmklcRR>iH)2nOM~d4A4XXr%QxQ$$&V(|~?+ptK>kybGVht;xL?#slwf^4|C$dX7;N8gM5}DAT`#yfNq5?7HulRlOcFFtv4MJ$AR4)$67J!GKa`nD(tBw$Z$l->qgD8B;nQ+}Cb}2Nr)=-q<SprQ@=B2Hn49%uw5?l$ug?#}XzIml@{C<njmTp?CIYjCWoEHQv=dGnzD{npM%bTG$y@!6y<Q^-dTvKI@dHE&*r$EHP2BIHv;fE^hZ(*gjuO@-v?*S3j-OlhZX}?csi+2xr<WY!0eU5>b4+@Sj#{=Ma6fpJ$ZPc)cfs$+Lj5Ue@k6dg~axTAGiy7p@Aq&p^^*YI0L7a3oU?FfKnx_ZZvZ6{m7m}(E0Tab$$`Het7$N!>!Y=u5X%s}5D;Gcg=~yAmrEYEV=V?$4uaUUR=BhOtx4hwnap@(IwNQ$YB%pJ>b}D43p())8RUm*Rf|dANBU0P0DqzZ-1$7a*)|hOSa=D8#?}<l5Ik-ClZI}UDn_`|aM7OQeYFO|)YI*I@1!QY*60_n$CYUFP!fe9pp@p<$#Jn&aYgQ`jEMt*l>IRTyxY^Aw2s{?!yZl?|dv0OW_|~@>tLaD()SmVZIR<(e)eN~VmzRed@x2(1UWr_Z=9Bv{DjB0g3y#pPevnxT76mYY;7v$&bYEA^^sN2ApG3=b4iE#fBHBoUxg6}FttFgv?*YZzx+ttF_(I<u8LSX=+#IBTKakge{H|OfDfCk#K&hpTJ?Vv3aT@Nyq0K=|T6@9Kd%Zx$5IY)Ji87rtu+zUd*!hu10rYh_Uh-R+hCrMwaMTXe3I4J0$L?mT=(NP^1iW3wZ+9vGfKyHoZDU&$aX+LzU%_!xL9gyS?ElwCyjt!p&wdOSX=6tZ7q>cpIb0HV-do2rbSSD*?#;3sujRdC<9zAyBdP5-*CY<lGs8jFW)o0<^#uV`Ju?kN5~LD@t~XsfREZ4OnEw_t(>b5^ur}X@KeGrwbT2fCFFOi@aiOi6;I-+O7>lbYuFT4kW!e?NXmpRZP3$6SOv3x5-(3Jj$a!nQls5F)df&gWTU)_e9MC<rGLyc`3nz-ybkU{w$c<ziLO(D8nS<32Ls4x#@f$&THg@J{DAon2B_7psFdondDs8;D83#H*LmgyG8C0)Si_T%8^bAJwACp+dT`er=Cgk+HjuH?4LmbE;y`i2`5BF6x3uaY7&&BZB))7}0H_WsId8h{nc4Z#%ZmezOrXKz?&v*AwWeEebKr^tL#Tu<|p4TtI?};A~IW~tC>A8y+S?ZjVLRPUyjrcCa#Ourn5?h7<aZW&9kj>=HhzsR3yD+76A~-@`KPCj+IMFl@>7q!uuS0@L*nrm3PnQ88{_{b#Cx>?Y9F$pW3}5UDSdKf<qKNgy)j2GGL?!bq5{jm7dz0?0CR7jfyQC0a6o!MWBY5$rwA(cm5@*qEHK?l<ET%IKRSO?<cSKIe1H)v?waY=HwDk3SRBMBDV0$Ekfgrkiw*1ZQhB={mzZ`8y86{6_^T%p{7n@H@>)I;@WmKoXO@MeM5kwYx(MGy<w-6OCY0Acw4m5s-stn@qhJTdPE&~?mH-YsjGEj+N*r@SykVD}E-q3BdfjI>KnU{Eue<Ym!QZ3$b*qTt)7Qp8vo`9SFFnRoTTC5L|jPA=3N;@6eRdrt3%B~kb%%lCoODihJPzaM^21-jKg#S7y27c`(nHJ`2YxjH4XzTk}R~u&?O^k`~XTOV?lG@`5Ug({+B}dt3G7J&S!&K&sBw?i3SD(@qtLb7>ojd8m!G>^(P*YH)@BWozPgZqmo|7j9-m<K^VSua6YZfl<g5#Ze_S8KYgQ(J{`FxtW9Iekv2;LX0P=`f>D~t&!OyxZ_u>y3T9>xY;KN!|!O@yiWRSC28X<<&!bh#o5*TF7GJBY??^wE(hI5x09*L9<794P%8%SS92`vd*a(fEx|%05|XN0{@NfVyIdnm{NlU^kMG)zMKGmK{gIh$|)qH_5;3u`6|PFc1mRxU1*haEHa!p1Zr39}K{lY_;j_n7^aZ6dh;Z#My{i5VO9LyyHVi4DP1jAnY31pdQz9x;6H=NR}yNd9olW`cx{eE&&Rx<BMisiGhl`=fW5Vdx<$Nzrb|toG{k4BZS{bVEHi@N*^$->}2mq@7EQ=7&xYLL$U(vA{MZifC27T&x?1)oY8Oz+9&{CR3cU2Lbb?y%S$HSWU!K?^-G3!PK*<=bXOvft~N}!V6xk~QU{qg?Ris~C4B0=s%Xz`aP8gMeAtP~dm$Wf03J~!n((BnEw9mJ^eeHbU&i9F_O+^{`qkmpClh!q#1`gyJ>~#AHt1(S!%Q346Y*0(OHlIs){kct#EL$V0i2JHrdhx!>ha<UjvN>6a9oWS;JvG8!j)vvNnNzM{6>72a<>H<ejb`0Y13B=W<|HUNJ=~iCn9O*b^seH7o}|I0AR$RGUkDvDhmK*fy(VM%2C6(?N;fT47eT5H7~O)OiUGk(2|yiaz#R<`YSdrpgx<5Y4l1FWQ9YFQ!qv-6QP#kRg`h)rVm99y%9w|TS_*X>nPt;k)@Mx=%EVO0n(ldw{7AjNQ{iQV=#OAf7FKtl<?J!B3^e-Pb3=*m}(z#>xOlCZ?(6TT~oKCI~(^ng_m#HlvG27++v<>9B(nblKjwA_Tusu5F0LzKLji42*EwEB7tR@vThmyQtU^fvZU`;2UP+X-6v4PejivI#Sm=jCJ-F#*$D{7PMsGwlQz6BH+QXoVwqxPk{qFZGV{N@h74Xl(@s*=^fOp;;1@alwWt`Yxf`^SSSTdh!Mk0jW~%*s6=3ROlA!DU5o3|LhEG7iXH@+@y)eD7XNu4S+FF-}t}hItZdg>hTX1(NHqSTuO}8Cs4JxSG76f+HmbMNx8i;*q4iktsF7O)s$iqW%6$e--xk%H&g}#N3wwod`2v=xcqW~ZYfJUFWfit2~<|=?ksY$7|Qt$%|wWlBVQ`b63o;A<F6)YZd<ARI$!-9<igu(|W1HO!4ec_oi<2$(X2r`G{?eYuQ=DDBhPb0(%7EY?FM1oJ1Df&DcFGg7^uO>>w8sap-`oQ>bx(zqp;3}PTAzA8=W8e)1=O~|GCZiY;ji%0KFC)h~7jZA9CN&5cMVVfpo#joR6&g9wuFDtjjb)vLUnY$wCf-xDb=gNcN-mVp>FN#9o`!ZKKp58o;IJ$_PZD?G(}a}6Kbk;>7H-zwFpQqiD0|i`$SE0jTA+t#Gp_`f6P!pVxotkUz6Na=9~_y;{kJrUu`I`0OIMalLYh^U<6ljFYY?iUe(leUK4owyb2fa$erx{iPO076=1gVFEqrp<E+_TEU>7Ce`I@G+3|6heWdjcSaYD<CJ|QkwHC63SB<#t1E%!7k165dDw{H54)7hg{HWT`=8Y3ZVuD_O(uz{t<7!j5`GV!vRw6qkKL6oC1r~-ZUz{^zUz5r3Lj6x;WU>Wm^<?66|y9&x{)PH?Nix)*J?=$O#2M6BIl(!sns2AUIFJU$bJUL-d^=~B0yluA}o4kdp_VVL5%kP9|t1WLII~<oe^mvpImXkB6&VT6D&I{RGmYS^xkTG*PHe$uWy^s|x8$u1_BJ!u<rIWcVFbiwObSW@LeXTNj$0*|fpJMsy#*Dese>0~2!Tr86O0IBHPUO1(sVkwlj)*KyA6Yhu(Rj*J*60+x>AUsp7$kbQ0{-XFU@I93d1h<o?WYRS!e#{}l>7vsaESQZM*3-+O{psA@H<^*XsIE9rtgu6fI)!oJs-82R+>sIZnS<GsTt>2VOfl2Rx=J}h<Pr8;9mlX(|R_)M1b)h7E5FV%p@K%H@4=|JouGjo<3)!bV7ZEGoZ8Fg}Ff&djx5Y_N%8BEt7(vpb++*oOm<x-v}HX0A%BCko8Vz#h6`~d3ITT<qjFGdw3+>!NZ@n+=neXe55`@#8ChrF?3}DBumW)TTUH(k4X@ZH_>R9^ClrZIS)0!j&yE(jhOabUjLXIa^ThUi@|Hwks@Pj8W~|^VT0;2K#Mt(Hs=D*vMI#cbr>`OwSr$4fmFoJ4#WdcN5(oZtZ_LV|E$Okj<%Xc=9oL=Q*Sb@%BZR|9>Nn3SVmBr<OxVs=(CK^4PjeQC8tzA{78?efgv04*ct?U9q5x!Nsls#ZNj)Wj$2$m`ikVSAo1%`qymdI?i17Q0{X|5Bqk)3jBFyedFnaYPf5?_optxw{=6wwv1V}W+5l5CC=%$P#inZy@-H%Tnr}2ZquAj%W6>@^{M9eQN0AzEyG5Xf`lD!@BV`58P#1)nLJPfafq4>lq~9jqq#)x|S^rPtxh1N9IX_lLi{%f%qN%--Zx^93q{T#Q(M{d7U;8a0GSLVO>s@GX#i%oBSIN_i;u7I{9NE}uNS8<meWChTn%Ho!X(sf@A&2F+$)|E>k;x-8<nut$)nmR18~W!oRUFd#-tt06w;xxq9IZ{3x?ng$H&UrBbD1A>L)oTG#~}B~6hEt`Gg{v4Zg)Zu0SEo*^ydYTXiME<@stv`_&Lpw6a-zJCCx2DWBbEUk`;^7n8;yM6gx#TS9<?FcM*llr;pyyBC*gh|8R*H0R#X`ykF_131YW(Tg1W?>%c%3vAV(WdL_MtC7j_Gz@l_P-`JR3JK%f(U8D%q<uR$sFYKz~Q(kJ>h^k|xVFMyJ+=!jt36L~W6Eq#2<h?LU;?Da}%V?FS!36=U?shAUEqImBs|%iah3=CK3{=&J)BHfLR^!k27^e66vL^PeqX056u7&E1onU!8nZ#~~d8p<CO=oR%0M?f&6OWu6L&Y%_!D=elB3#N1ySCy@(rN<&m6nzj=@Y}4qZgGm<DT{x?nIepb`W4(5S|~olmK=)(!9XWA?G9fwoa{*3;LdniHEY;ecj;}J@o>FCSfcP<*(CAPfq66Ppt*+THuo$v!E=-B&DaUS|e9Y)XA7W>J_!0h_se^d~;+i;O6#jU-3Mnpha^01Ue;E26%)k+DJniG{k#8Lvq?(fBOX5;+w?+j$7GwlKitcpfH%Tf@iht4(<~}hN7VNofa}opfAW~E%Y+anA&J%o@DAzAi8sb)Tv0gWnVPmPSgn;3$eH-Gb;7M2AL0Vi3`kXOAPf|Odkh7!ve+g;dBe1|1DjuBYS*aE9y^F^IXh=r=N+uBXMaz@)`~6(I<8$&|=?{$9ev40g*5-R2qd#p_@lwjEQt=e`g`gZvdaJq31>N5MOFfQ5E%bQ7+8K2E|n(5^3bm&L8?}yXBCI=_uUqjrJ#cbw)Gts=yqXMFhGn^X#DS03LvQ9P(`o1A6Wm*1_T``V9^JNO-DD{7ll27*rVgYDgh$d%>RD*rG!bg79(^ji?_=N6^@>H{-qL9?*(Xzkeqcp>ypW!}SIuj<9Gei~z|UqvfYL*YyK>tjKg?LGJmQaC;HjI`wX$b$g_YrT*sZPk^IR0HKVt<jwt!?pTnlE_26mW`dJk0_E3J+i@<a4?_5Q5m2oXj<zH<Y(}$kfoudYR<L$pmXA*{j>|=$s9yRPMM`CsCns#;pdJSYUvnE7yHJER4Nf;J)Rjooxc?oE2rC=e3C~F0f)15+r%|oAF*D<+>@!~Jga@bSNLG$g&ekP1pQ=qFt<P+z9ZE#{fq&bF1NXgxX{xep7mGuw70|}jbo>pOf)}GO9r}c9NdZ$J;Z|8*W%`PHgEZnRW<qNEy30330Fv3X!@m*|<9lLhfn^L`$XbAlgg?g-dkpJTzaepbkVirEGer^8KExf<+=Ah~3XX~MGEe|(<c9;3zMQ^4NLF~l$YqgG=$Fr_EZNYQm1{}XTrE9rEbn`kFApC*f$?%TPN?k|-IvT>L!n0|sChts+`1pFZW6|sp`0+w&}=0$SR{FWWtC3%zR|byQ2!_xQxuqPuH`h^tCU)hB){->8SLa(CQg@-pCli45MNL3_KFRs(|6>2h7x_d+OJW;zBh{Hbom$@;+pCGp97!cB`h~NsJ$6;d6p)z>)>Nt3?HnJewaQ0z#)2vZz*SI$j@*3h|ZUp?LaFQHnfZqKsNL>dn|X4p$|y|{)!5d`is(RC=JVdVwP3Ip_tGb4};R+e?`VS5SKM63ayU~hwAm@?yB?~=Y{!o<b7EYHNG}|ky=uHw;n=P4BAFR=}F@P7`MRFw)vQsozUF}6A8QC%hHI)NFejQeffr|eI&VQx0cx7C|V9M;>Qe}i7y7eW3(+u>fd;-RyA{$&>p<Au|ec}vv)@LQ0;&Y*8rAaM1kUwxml~sYP!RRropeTQqDztiUbnish!l0ALG=G15!$0<g;N<!S-deKhzzDBtiLxfzDA=f<B^ATul1KfI^CLk3xsf?_Q;YOb|@v&%ikJT^cXD-J`g5EXO(7?gA@zSF+0(^$9%%cgD^mm=@0COWIrhr;F+Jm$VtT<72TX87KgSwtvVzw08r#+AJwfz!DL)0Vs;X6h%=KMZqC?z)V$jdoxqlymK=oWoKT7MJc9@uwSW)z83!lz)RY<DQ#7xYoS%J+qJv9duQbLPDF&>3DT=5iUP7J-~wg>o&t9Q?onnJ=S(ILsTD^;a&aM$wq=Y~ERij>vO;riB#VAAS#e1*rI?^xR8SlW%9lz~wEm0MDU*zoZWBMV$1>8>G!P>cu`_19(&<lszt^vOr&88q{r*fppWr~{jm^e`L-WUn#)JoFW1?f69aC;5NA;PJmRT_EI;DA3suku=_t8_RZkzk2$njl#D`Lw<+}%N0@n4lkrFgA8aqcI@b=LVFiZirgr7EfcuvEfa;jOY-C`XjaYI~!@=}YKODYX`QCTv=z>x&&z&`+2_u1=p-zB{b0)R)F%&g%e+gr#YDsW*O&wbt$bJjq$LlIR-WN@-(SH5G5j+R)BB{Vn#!Uf*eDWpx<C70(+#-tRawIv+RoJEMCt7Om5lA1ov{DAr&qF{#7i^BHM2tWhUWw*#KNYNtr$oR0bpLApD8M2INc*G47IYlgp^5~u2uFq_a6k|W4HeLuhH;|vrRVrbo+?$!IL>}pRW56Bt0x^g)~;a@O@u496H;7+h|@w4j%>jM;S)en>3x}tZdOWiJ~u*$L?rh$Ooed=brE9LftAc{^Qf?01Ve9ry}yZlN7M@Lj{2rm?FtE`h|bHGulXm3+XQFk`ISUxI7iP};jKsj@vmyQSf%;j_fVOl6-KkaP$^`Wvxft2_4hiThu>vi`H#d_ne?(~E{{LD#!L<tcFoX~h^aKI{_C}FmYkS!ylPfcIb*qig-o@Qdd3nY^&%VwUlvb$WUHC4`(vkB~7YnJD*&UOl9Ek2|UOI2lA@kN@4b7t#)r|vGP_~}r}3}>2W?#lNmZxyd`pXle}qdo3Dj($h!shmdmuxvk}?n`&`_!9NW$F;<`P*~+n=gZk`5Ob0>SZAGAR5a}Wo;ZMAALz|25}tIY<Azq3nw?Q@*zklpNp+u8u0PfLi_tkM{}QFPp|D=GaUUQQS=J3Ms+cvnt`sMaFFzu)z^4N{tl#<2>GxBbvO<JlLBwh~jDre6pjKOugxMlzc;IKSz_OrU@@0oYp?YOIYFW<BhL;vG>><sP9sJ~KW5Gti!(AsXk|ycs#<J&io~*Xhh!7HzQCl0taF_<$jXE{+HY{MXST;u*fk2R43hSu4J9p=*yGP^&x;t_KsLHBV#E+$t>I}<)jI@>WHgcpVA#|j^CV0Wag`M)1()n;8FT*FjmD4GeN@>f9R8!=>N_uH!#XP-Tr8PQ>j>mOeA9fJ%{r=T#aXUM@^!TnHSI+fMA77Wo|5f{6&e_ppO;1-9^-xHq3gtMjjgJoJ4WR&+04+i_YTHIAxy1k`lvXs5ek)ohVvL6Je|>srG(oPWW%}TAD6vscL})=i#`yi;2UOaV$;cz1A%=;8eHtBw$Wn(qMM2_X$_MCl?Ap_I8~e)3iu0{nZ`14kDJG$RgZoeGh3gw$l~hvsn1suX+Py;ntnTY6tc901Vk}!!Y4zpQMhU~c)P^0}BwiBqRf7#7(}l>CRELNJN^IEc7l%X%juim?cTNWn@bE!`#6x*gH?##^4Iy;EFqCW@Vqnmu60}k-!4RrFtQ%@*8Lm*Zg~<QpQr;S50;3xo8}V*%VOSs`P@xim>Ba*U%#95hv=C7@Yz7|04UQV4<pVoU*Z_kSG~i%_3pO0Mg$E+^P&dBOpa29Ovdhz6NxPB@2)A{WLgla7n?f!(*>pe3hjJ@e8pOabDP(xoPWc~(Bs;7b6Qy6WmRqcu$s{Ro&=O*LbRVFMPTBwV$|&z0<W3!#GnC`nCIv}In#1Av_^3!JClw>MQNwpR+_9ThY{so~cOIc4rI(5|kY%o3+ynu_>Iam8V$_(%+ES-zd0a1|>~1l;+B>~v(_2Td^XhMGam2S&;`_AY1aZLRw4ro#cVy7jp)WercAN;vhRy|HhzXrfXQE&|MCqKWQ|APwr}OXLvQ{*UZp$KN5(pt)xbPwbkr&P?acvh0?mBV7nE#lmO_`(}$ElQEkg&q_f`&yfK74qgs`6#!>c2}$s($Wu4x0tT!r3vF2#M<}%D(hPfrc^0IjCJ^26wo33}a!XupD-A(2{XMCB%%#5&U${X#eHMN@a|-)1gl*EV0P*PE;d(Bj%hl&KFfVYgbqAKNfB}y$?t4h`nn)=U4f6ehpo^bIvRoG@=){ntC<ph0`sh?atcQF4M5a<<UI6rYGB_3fVMkq}8af{zq;02vbcf)!A1=#NSk3Z(3!1k4N{>meOTg>gs)t*SJo7&PkuXlkra-m(ky^jNHXE=tfEnwi;GrzSFSgYyL&}yZPjWK|;&C(u0Dji2K&&5jkhwXgD_Lm5;AudE3zleZ#tUyK9X(Cu|UgGm4=jz5K59bGxpx46Bqdvt^94EK>IOn8mN(8%VWvEa8&Tbx5Blt5BoQwfmN<v6eHfV)mG$d#2P-&Gq>1VkOfBQek4dOhhJhnFZgGh6RcuRLOp7(N&CO`Mrv(XIZP9eA@~JKpqIT!huqtD6dFC9mutqSSii?%v1r9;>R?4rPEUCvc63@`7j4jht^8J6Ibd$owD8|908ZAn_DY&DT->1uUK|PrL<BC_Db)`twqh${h21rnM@{a(n^@pi!4+$kCk7iYNwKknp$0I=B)DJj3cHIH!maFbR#AkC0$Y;)GEvy`9v$7l9D2_QS|&HVnEbU)EKAT>505cZ_^8O2~Kk|7LSvih+qW|5P=8ONHr{dk0PeV#^ymtlsG_BqBnX&qQvHe0V8I|HYa30i<Om?37>`ijC>eTbF!$f^+=#XPUgVMnwjItXm_ubN+F)LTuPCpNRgt%b)~8TD2RO~O3dd6c}IC@VP?tEOJHqUu}h3Lv!IKLQ<qrouI<Dyi`jkJ^YM&6o;O+j$tBRaS7VlCSqN>wIqhbdM3FIha{2|!4a)u81A*Gnmy&tUDNvhG6C;XlGKp%<K41rgQi@+a)0<nLom85H&^erWaLZC8joiA#y2%thn>?<*E6(b@zmz^n<zH&szFI5l!m@hBbH=Cit)@E)pbuoht#T(;Eumaj=SC21+4xni{uMzV!Xn?Xc)Isr`JPbdTg6K2ssAt(k|H5{T_CUi(%rB5nVt}yu+oQ~|Nr;}Z!}dBI+InsNu=^fbz>?@D&8|NC8t=?FSJq*G9gt(MdejhrsCp5C_fkq<tp_ugmHC}VzlI}T9nImVho7F1{_EwAxTZ|ml-RwP*hvD=#&}IbEKRh<&4{;t8o8&FJoSIBp7N^#xieWP`D76@`A}Mp;+7cfCc9mk-zI0YlguA3X#UgoIq&HF`H`_U3ZA(y5zK+!MNWRRtuI%I%ezi>0j=I87NZv5(}p5sML6xDH?zv0h2HQ92$@a<l%TU7>tH-9O(zd!AO(}Peg>#N=T&QDTrnyVMG}OiU5I(U@%AkpcakWOVYJ4^~!S}hpej0a4G0r3~0%g{Tug@M4Eu<)*$E)N~#9^c1Qt2qZ*oW#J6JQdwY}_30)S3(Z5b4ZO-DwU;IXNZwO`|@OmCUpMd(4EFU5Z5YnZf1oUw;b^*QZ;^|E1E1b%XTpr`LVucGuEtDTNxvsjGNrXy*x|Er`u;!d{Tv;~#cmq<XP77L8bfJ$J20NY#{9XX7hm#De$7Q*WG0jkVOZ>_yVCIt~-wBzGc^6*SO1JL`33F@^N}g<gYI9f}E6u1|5H5WjTQ#2~_3o#6^h=8dHu`{7sTXLPg#l2)cG{)nW`CDt&IL01WLZg|4;yO3E-lxjU_{5R8(RK%DbC5PesGCrE8r?e(1l8I4im6|#A>{K54_+aF^eRml>$-n5ZKJ;LrCfOdI>3!q9lz?s1n6WD-Q@zRD>^egV9_+=q%U%?4}Zq5*ZSKSn*ew0n8C7pbr|N(NVKi&WE42%QIP0_YXD~l<vZPStH}X<VK~-@w^W42kTskn+{=Q^)<U=%C?bmQckFXQ|Zf>b|&!ElC#0|46$!vW2CM$Wma#J@>HUs-=q3KD3ZMY{=3~k2n92zHbuh>RJxS(l~wGg#oGwETprwn!yE!=Q+)D6i~1&Lff<i1o1cn=&55dAE}AirX06G<*ojJfs_qkf-R#KCLc(f_ZVJHus#MQ!U&?xhVDxl1Ft3N1SMp2SRp9kRzpFhLa-HIrTKDDj3!Inm;hQ9@w?Stv)!FEjqPyL!&N>#dgj8J>U4Sx$TeHD?Teeld<{+#wl(e`q78rKaQa?CA<~f*qq6SC21ab^ra`yy@xXFSyJt)mtRI_6Hxqw`PLh$+252t922dn-dq;p`Lt;QI>xZg9Crn8CEGsaHvO0@iKQK|<X{;u?m!sj%3J7tYI<JFKN-iw{xicu`?0k!djn?u2!l7+|PzLz5*{7HazAsP0=6q}`nXT`8g1Iks+30ijq0GVl)F(R0`S=lUOp%fVNO<^N)`|^<%nx&gNxvPbUhx_p(l%)c~v*xLSrOjremSQ@WVXq{aap&z*oFJ^pZRVw4PO68Ky$K_eqfP?fcxu!||61l?OuJbw04dtd{9o;{*{Bk4dW_JOk~jruQY)T{K_F#`^GFkjmu+St`z<q%KTsTY!7`#kk!DfC6zV4}H2A&Wv8ikYJbyN+qIxemny3i)l-{4x;4_Mf3ALu8rnJHHU~3*kNSguR=<!~+93|~gx;%Kt!mAY-omCZ{=%hxM01gE(Es87(6FKn$p^2TszNmE=d+L9gh3etFyagPOHcJx73<tkTY;@5iW>6@J5OrlTs4Y<zVx!HBhD`f@gXy`lfrWX@&?W+lG5S4%KqG$Q!3c{^JKeJf(W}#+?$%a$q9ClD3*Yj?lISIFq%S5g5_;$mn|S8a&j}@S`LQVw?|M3J3RA8@GvP3toQs5mGv;VF_$Ao1jSYyB286&!Gotm;<9u~gVJ{9A^D2BG2RJ`x5{BALdkY7HEJOVHP{FYM0?|mSEJ|>TUslLYmBPqav1kKOg?F*na~Fe(oBVmUc;ZBTRoX^>c+Hy4>GDz}rajWjQ$=RXxq@h`$uC4aBLHW)?qWz&aDlzO)na_FG>u_AmXvSLU9Q0G*gS{S;|*#|Oi)i$ZI-WBlOBA-(^$>mIJ*oF>tuZ&p<R#{;u-;_DSj7E0CVf42-g9nI$o#hSynwG=Fvvz0<9v_W)}v3NQTEO0wdG8@VY*SnFW#6w){=va``=Sb{fP2dyoCruGxnxLeq6f(V|Ge5#B+fX1F_dcH{0fMi6N#4glgFo#1%Fu}TSubLjn}DD+9W)1_?9Hc%S^c}%a&%%QPl1{t3jz*ZYJ-1uSmwfeUw8yQC5*Eo+91S;uRAz{1W0|GLpzS}2M+g$J$6UHbdHLdagzk}lLDrBqDG=z)66q*Qko`$;)aba1kk6BfQb~V%DggR!)29DQ9d>;19iD5PsJc26&Q9H5Di(^-jPP*g1YMC1$7AdqJp{bSMQ^*jcvrCcNF5=*|OWmSUdpl*Z5{t6B;E*8GFi1$bJOx{C8qNQ1Y=Zit1=b5SA_}Vu6YW$ePai!;Z-B7Hn6SD#zU0H=12JMfS%<ksfcZd;B@Uc>jVGeUEX4)*u3xQ$j#aup>(ZJh5aOPK_%=7ZWa5ns#f}A47)z|Ku5>c;whwomVEylahJOR@G4KozBdU6&hnvqSI+{_HZuimR)N702asUX>1&axw*+{P%ww0bklf6;nm*o|e00x*-qvSDDx0pkpB*2M-W4?L<&?t7-@~(>}GEu+v+kkdp=K7FMqxUJbdQOCxd}_nnY5I8lOECmXHNi#0{?_szjlr$a$3@RIu!3Cae68s0(cwuu4JuiRVr+rAk_vev>aq;Gp2j3(jn&q=FkCKLFDfTU&850p0I@glv2EFI8iowKWDxek=y+a*Pd5V5^gW6>I3TsEbi+yEU*~Ejo*g33DOb8<R)6)_7GO@v|HJeydv!1%vP4vn4#4D8x1g(r|7$_Etp=?bIHoOjOw;DZlkZ-J_Uv+`SdnUy<!HMsYC?y^8D*6iLkk#oAX?~bWPpY*F*pb>EOir^yHe3l^D}=SA~AL4;Zu8VjT)>$Md3CvXI}*DUw@kbG&j&;8w1#FP$07XZ3wMv+6oIq+FgqMR{@|pWuT568URk4HS5b2{lpbV+x*{fBQez$#|;Upa>GN-)cN&U=e11>`4vQh?yz1?5Qh(Ig*|97lqno-Q4#7E<zngg>>ia1;Nbb=4FC!_&1os~_!5=)EZXKkz=~-LwjeA?V7nR$J~Xp(2_;WR3qf<-WFR4RT{pg<h;cRqYv9p-#j^p9=8}V;Ot8WuQaV?H^$pl;;8jqP!Nq1DQ6bN}tG9q!`XyO376@8=IippjHJC|i{VwWl)!edfRhcA>-HM;J7;Vj?Nmlsl^@^{9qdFV+=dWv;)66d={YtM6PSLtpmcaS)tDrk@tsO0p7HTFs_R{>7sugzXmEIGFt9IRBZ&Wy|Z;ae(4Y*b7@EJEWEIOYNTEYkQYN|g;%GHK@my&O^mH|fO6m~ytDxmD-CwoPZGs8)WzZVp>&1B89fDNA$+<-elVPsO*Rw$~Df|&dFj7Dbn>pe2Cd;m2GxF97nTXNaAI9@m8u`M;LHnr`WdnL-h(X9DIp=AIOP|@ecMyhXl4c6tRF1v4qa`g1iI@){_;mv-+q=jO_vWgYfE5&&<2FVN|ltNMOCDa8rnqoloVlCs=8h)_%)|r#51(0&&_&BlW<v29!f(irkXW^FBv~ZRyq=J!=?clOxP4`&(6W+*<BO<HObOPz~S#ZQ-yDNC2aY-AP2n4~gXu<|0)p2Ss;HAzWOg%|l?xI47uvWusT`YqL&59M>WDkrT6@)$wy$2z!x1@I8Hs)0GoIw#6BD7|WG(Oi~wjrg}ob>aEp?i8YP@sluonM02bf8#ynTg-1)&x7pgduDW7zAj!h$BdisTsV_<hekN5L`~A#;a}(L|Z=YwGAQ7#cp!4alCzqU<Oj&!LZ}#o^r*joB)FDx%9c2bK;M{B2Xw{AjupQWZcC!xj?iKUnK60Se>E+_#g|8Z`8D(*ckouteTx&ZDzbbX1vOL!%>p`?{^c4>{aL!FHkMV&VrKqaj7Eyl6-(4ToVp{*j82ed7}W}ECh55?%}cd;p$w1Hyz+-e;=oTioxj`zU^Ct0t7toXY&JzerHjD`43kZj0v!~A{S->`i&3F`RkXFf)4ht39TE(O=wSTlH2@=9JrBJ4t|A+TSFo(@3b-NFfc!QI*9QM5^;IzPr~5FQlQpP)zW_#o&pw8O4HnsKxmXo8AL^X4*h2_Dy?vJcZ1>e@yz^0f}Es*m8zFD>{Z8e#JFJ;{4T^N{whjnU8?<Wy`?d=lX0_ime;aD2xExw&t;&ju)tK|4NW8>50#13Gliv0rRO7phpyvh1-So=!z)*UC|brXCKRo61kF9S3WKN9bhik8<asC;3BuY~<O}1R%iSTCLA-c)U{DKTVf`j_q6D*BO1_oG79?JFQU7?=)EcdKqs;;o+rwBz!4(#Wpat_oNq9tZd)UJ`vK0^2uqok;9yQfHKEfI^I<er+n=7<O%;*DTZUr*ko-E-CS!dSdqSDQk#1&M*!g3%3T8s{S^%*^@IPc;FQGE}|GtS?*CfO;IKNIU37&lC4+!SHCcu&=1aU%jihnTNZ1&Bq|f3r*7u<p(Um>WV_pf$}z1Z8qUR_cKw0`nbRIm-Ec1kINSFXW*IA#=#?2ql%90}Wt)_R~y(weXSS13;1_aDl=^>ZQ$QIzJ^<zd>qbHtb?1o|n3mb-5t}wM9sdk4Xt%eBC&uy|f`y*r($_>6;w$&M3`pVU-XmDUFOzW5@NT$T*9G|C5;1>HM=6P=ak-{B2#2r$wZOlTOs3bYnfB)CWH{&x40G93cE3#^oyJ8`UAD>`;jRs?}@(^g#uWi_)7kdyCq3Xm+Det)w<R?kp9uu1Kna+}u*G=utjA6=QF%*<R+|<k(Wi@j?*6{dF+T0K2gJmlC?CN4yX+%P%mx0Sqf}r-_re%zwxlZu?W-ljoUt=0cZuYn_-$g-OuMmUsSf5w%z*dApam8H3D65myw1+@6wx>1$iMdSI8(rmLM^*{NW;TqD`uShClG!h7_CoV*^${{6yLwfQlEcB8_;@?kPGy^GBQ(W_wY7&h(ZXdR0RLF9Z<y<xRik*(4m4JIHaQ|ouoG=ik6g3ey6g14B7)+wc`?RLl8%COnDj?jQz1j#nyeIQKPm<smv5uMPtt2A?{uPCX;_+CGz-HBw8kmId4eb%Ty@XHKPDPp_aK_J9ghpZz0T@${MzH=6h$@4$^S8hoAAvJ-_*ME}><CQDqI()fEzD<5A57}?RWmMRa;P43oOd=Mqxm`gTNn@A~d%FI!xGZT+l8wTvo^n)i^wSx!u4j-d!~!f`7k`{YS|lErwydJi9uGSI(fUTJ(xu>6N$NO4&CBNYi+=;?rnQlMLypGU>*AzVhMD5|xUb4|oXW~HP2q0JzZXPx+>ImjIxN-z8~{26a;gC&j#bEAEZt}3z8!|4atc=3y0Gu}{cW^;Wv3bQ;;z6SM_N2z{Eyc7hb!H)*>kXC@|j25Y09g_ySwWX2Uqs9K67?zj=DZ0+ehhVn*vv^Z~y#4tS63;aW^jH9-%=1AH1=!%XX32iDj~w06K<crccb6P!-l+)uIh1sRBc;)X0~7ypP1<*45Vq#<AWC$~ES=n})@N_P(Y1XA3}tmlL&=O{?=d|6{Qcu?T{?(;!!KsVzbAxq`@3&6@R>K`Q3_XdEkdx8Hu1-BB}BXTZ<<dhfSo;KS#dA4;1{nrbM;DaV%?p9v{SsS(Kwbc0~W{D$8|Y%>}?$W3aLropg`UMCN76D=Ye?<Owk2IP$s_qKvj*KiX1oBu8VSBd(>{OKe<CZrs~WqpFob(r6xDw<p1(>jDYiDiaP$L`QH(BbN;<e$kw3eRT;$?tXSh8Lq3`GBdN9^zPo9L0oKolVNZ1aT<w=S??e7o5d_HkOK#02^|Ti?>d?>*)=<)fqB(j#(lIXzb+`2)6wZWm8TqrbS8VjopdrSWZ}Q_o+<*kD9j>;wUFETts1R7c!y#$;(k*ny~^=$un`}!h6qz`T!tcbKrI7tQ*Sm>}@H-JZ}9dWwg2EuFFJ1p>OCQS>dSR5&?kht7(B&;}w*i7*<fGF><kCt$kb{Ys+C2&fbe$Unf!>MuWUv0$W7wb)Q)3{X51H)pO+o%`y1(j9S$YvAo$fNFK>Z)W}*O#!HSxYO}c#;eqj5^OV;7;HD=%2-6wj3uw?9Pvj0ez^z7(Xtec<WE3rI>gd6c`!u$9jK}%ybD;#tH1U3?#lRq<ec05?J;OD(k9y$jbk=ycdYPyMH3jjPDLs-xHB*NU4zC2_CmKN;XZs&aQBSSsSs}xnpr*#MoRtaruR*XVYHnVP(#y0iJ|8QlbRqW@jSzh<pV<TcLOEQ5n%d!^QvRxfu)Cwh7HSasfAQo4e6vSo7v%h)62l!(w^(g3?wYs581pb4m)aZYF1;xHSYuXSejYVJ+=Gmuf;Qnabz${LHbZVG2AJ_z&KG&yy+k8qc+77>twLxe_HZ$YZ3a3l$7|@h9((~>vXT~56qpmKSp3It70VZ?*DVk5m~LKA{q>)y<^X=|IgihjL0p`9`hnbkxt0<GJVLIegJ+?O2I<f5^~dWtWFqpW;NYa2eieMpz6U!}tw?f%Iy6L;kW{LRqQc=V(p(w^fqvqInAhK$IBumju~oW|>&JtSiJ21MtFV*@z!lGWk)Nm;G<=gXXunY3iL?M-nA=fpnzC|~dF{mc`a|#uWy}?DYqlVREbUQ7I-QYUI;h1)QHC<9wJF9#gTJ!(GMLSs!3}1dut*K`xN>A5B&AWK1A6%#jq9H}HB$GIh}L*@Op*qG-p1gY|DE>{v5g&Zkm}s<He50;Oh_qC1MOZ#4d5|9hDx&%fI~Cm9tgL|UAg=w??cbHxm2d!@#FR6`y!5dZwIs3o-#MtjS8Ow{pl$wsW>h=)VFX%jcr$rp>Ug-&bpdoBvCvaYmWupAkVk#kV!c3Pmsm_W%fJ&U?YCrXTO_?%}n8F6155dRY>pGjU=?F<K2eL7%5irI6LlzzDv^-!V28?aqtRoRDMC|>#(X5W!#6tC3`AThdGj26d>^0Es9o8>oui*$}e7`6~PXW#agN_Z;R?3uq1Bin!4idV5+&eE1#~5B~usNa==OhvHjdgZdpBM$StL*RAJ*3+0_%?nd6YO?=b}u{1^@Lv-J%}0o_9BJ+~_=cj7)}kC&9j8EBlpv)AQPlM0m`nO{;IL}aG0;6r4FH|(Uf4#Kxu1~Uf@QuX^J%q-_+gcJ#7VtGpi(telzqXi&Nj=p8=LMVzJnA?4vql{VLwh9B+gL+$(1Rri7jG$Dl*@~|bA?Z3DiCaceGpOd8DlfvIa-lENO{r=8Ao{Z63e_!%+#SDSE+EV{4EWDMW&$~elYC;)y&%L?eGh1r=X-)eB`HUkGEo5Kn?{d{E^I57!F_!Gx4PG(N!KquK-}1s`*y~NQ1L`Nqrh{MS7U2gHWc?0g?fO2mmizdTgKy)MH%Y?UT{j2^J-U!S;ip^+eSK0tdG(JS^Y>}DXHmp^h)3!0<mi7HcOud@S-=v<zY7Ky;F7JXuG5sV5<2}@Xmbw%N&e*?Y}!Xi8wUI>!^#HJvg5w;z&hrIPG?&c<UGUn}W7Fazk(sR!N_<LT_~nU`Q*J9Udc^S{slqEOQV??&wK~jT?JEsfMJhK<Nm?{{~*x<&l9<Diyg`zYGllYmaW6+T<n2Rhbp`3q{tBXD2e8a$cU0qq>vS06P{ehG>MxTf!F?-neoAgN;a1f??EfT99mF-p}GF$~H()xGQkm!xElJ?T#FMpezs}EI+JBAqWA6<J{dkDn?!hTbq<h*+r%$+G}mK$?zi~Ik7$?4afYEz&Htb3vVup2Im8I^?dr?BW*cbL+-#aiuj>EBQbgYoEPl0^p<I_j_NfOzoJ*m)~4$$R8bo}$R&mq<4=#WH8u+<_>hmyz+y9U`wCR<x6MA=hA<|7u+w*CAqG-7%=}HnFDH4_9fTM;pAS{T|H?~FK<SX6LfCZ1BTw{@r&-nHk^qqKeTT3_!0iz4?`fTG3q(A!EKs>C>f!wz3ngE+AHp3Le*#df8J7rVl%Og~Rje$fNB=`J&=I2)OS<5vC3LuEEF=>)=rmzkydwFUw>-+>X~#E~70EpQ3bcUmT^(N}Y^dE=;qdZ>&a$JYApeCG;S_M8WRz0M*k3J}@P|5)iUzRuKjbRca$2>lB4lSbK@*OE*?bPgi3&ew(aqWo!#hEm3Y7`~!_$V!H4MZx&KnAJv7VdWYCOYC63ZT3<nufW-Uh)F9+V1iQ9)<;hfyA-5dqnS;_Q5lN9PN<91;5#T*@R4A8)LRvK-4B%76wqQ|LH*pLxWCEEE<N55>)AT7ls-_O}JfoeZW$@WUJi0#>qF1-F1zM$p|d5NI#VS5;tW$$9@nJ(eVWbkxVjGkw|*emn4g#MFHgGq_M!TB|AA1uVrYJz1<d*yS6x(9Ye*cWkLfiE{P#psOu$W}6dt*og?*8!{tQ6~`&LB`DzYO02UO?LpZ-=9FxWFTr2vRh3YfKL=Gu3u3w4m6m4j*Om4K&m~Wx<c&bX6Qt+%$1L$xsAoIhg_HknHTUNC&J4j|P6~WHtiUBqlQ~l?uO(0I9UC(0Ls?S{zd<q<5%v+YTbSMu5et}~Iy$N%jTBE)R`lM5&j|O&dGq_L?l9TCqZXi`#Dn1160n7u9iEpZJjQ<*^z2mr>VaXIZqS*l!1Ff%A$(!hCb$U5r*Q~w_V55v3S@e9GJW4WeCxc#!tc<pLC03Npyj^7$IFI4?PwpDFmamI*pji0=Z$hJ!(n7iRT4xPq4C|?YF+7#tQ;dZr1>mxru%oN-@i&wSObYh$wM3WGE+RC$`9wfr#Oo$sUS$1PbJjy`XOR;h^o)9ta={jrU(0xw@uR!60ZI_lJgH!ZjHcS%WoM*Mqm9fA|k`h{j%nNLaoez97h(&QgjW*{K}cCZxJZ+g=wyJfN_8P`mgUp_Mw6ds#)3K--6ApWYT^q+G5rMnKY0v19mGJ1~bf^uDA`uy<P)sC4czp@jHwdsdaPD-kdbm>+@j%<`xfC7hicTgXf?{QllL5Zk)V}xjk;qFq`XCaP8f)X<$rG(mM}Bzg(SbsE8tVR3p>rLu~tbo|80`wDyEFSvak+>AB#8*JTq!DK&x=I(h0tG%qVE_`(K_)yc|qwUG7=DNt!ZzyE9#zc^_;GZg~Lk%*-{$~$HQ23kelJi@Q(+*Pej*F*ns^E@5)vqsDxhSR_et0X$|2W>#8!?XjqpxuD8qLx5pIh2~Mq=$+Oim);mOGBb1^W>H_D+spx{@(pfXH7LKs(@NTVjF$fqw4X;h~e);4|88X%t?CQ*9gGxDFo+<3i7j!^6jIY0tri1{R{wT63bpaoZczb{I2q3KzWy(VQUqRF93i{6Ar`IhWvFptD5j(g~d+&^nGl#xJei3Q@+*y&=h%JcLSAPn2WaYeIV#oRTw+Sb%J$(?~SW1u9;;7TNkK55D-uDvO~fm)iS94A#hv<&DjSiX#?i`blzf(GX+<fxAeHNlAanx%}9v;>oIVc7bdk^o{52#jGzza*p?P*n2G$ex)ymrxZ%@)gYOqL&b(A=2HnZ<HN4uN<E<94t?p^US#7ac=1wmJ%11FHhpA#N6<p(WI>gMjevp|BsAb`U$_a(&y{Oz*G=E*7NbEhE{nTXrTlP@uS`d6(nvt{bsphE4!#uS!Q`YqC&^MxNj6-UQ!qv36PB4oV(}IHWKPfq8UTZAM=6<v~^6yz;eGx>T-B$*_=<H%MHP03sdlyt~861<+NbqWMr_BZ+&rD68^%fqW67I9-7sHK7wAm9o3b<*TDHpzeF1JKfx8g{394)NV)~!w)!H-^T%f%olT!4O}4uRQ%HOxvE!7kX$hp0a?JB-TaX@=cV*~ks)qhUe*p!#?tOZLq=34x|(L2)KI{Bx1xI3vJ|cM&a<x*X~m?;+Wr3EgpNtVdgP7HVi-4XELg8V2D44dcP(PmF^+IO+XE)BS%(Qz~R;b5}a<K31IHR6bx=t5H6j>fZ5l3TC@sm>KXOIG{Q{x(}k&z0oWf#Qe8GYx(YN%GMm<5$*mw)(0f7b5Srk8ZVI<lo*h_N=0Xf1k8V3*i@{ZciyFEN=zaGv#p)1OKt#oiHJB7+^iWilmRC|j7h(zN4$;*JgU`IopFFDsdJ5v{4I0qW!O+G<l-6$h%~kT5DpAe8LL*}ZXYS-U{9!zHg)e0)>6U8016-kBQPKDc?)^xr~v}U&4(bYpRDPES+ynmHD0$acapsvt%m&(cy^1o?!`h!WK4S0aMW9azilmg1l|FO*umJI)Y<VJLdmsd_POw`>1f-(tc;3-q_?X0rP%N)whhOr+~U*{8QsprGS6IvF&v!x4>(m&H{WjLo^Mfb1kpjw!$=tJbXubPWkDhD2Fu9n6{{<^&}7f~QZJZ-06&Y`@Vnf<gEQT^yi$=r#)mAjSHor$J*i-_1=vf8r||n-UqmNDPNOtW93_`R*T>G}G!)o0VHcqt7C}<3#ky9aR15%U(0rsYSJ(J2SUoXI=4Z+wxC3uOCqSjxXv||HE)#oM8e`|y&;_!^S&?r}D>9Qt|3G0XRllY%yO(g09H_>oV?a}9)UT7o!EZ-@(sme<0&iRc-+R@1odyMJUu>xA$M*lf8PaL%^V#(GnM-8m`8}H>l0uB(=!WVsB7o4~H;ezi!v$X_<{L-7`P6FH#-zVfXZw?<R(%goH!Jg8L$){h;pD0>oLR;qrzbT%d27x>olhb*`DnfnA`}gFE+ghu*>%~04;XSBy>DbA0g;4a+THISv9akH34T%u!0RpIH|_^$Wdc#DEhN}rA7)22@vWsZB-C*!SO!}q?pSKGq)Gms%(h?CaM4}iD3P-aUo6&i&diLW8bz>GZmmCP?K`|Sc5RI^n#*fEP@V3Jz&CoUPM2eyyAhMh7Ix~*yS+`B5=Uj)`by)&Y*;pWa!-3X9?kIZjM81AO^QL5euTy*nsJ3~KO{7QtFc`)%`jA?M)g+XL!m{^O`Gp^m8DY-pSpvE`T|?y{4Xv011l;;rSvF6OB1a{{3EU3OgO4EgFyLGzS3a^&++kuX+#M`clF5J>yA{2+Jv3mAmPo@6(@tY3_M_htt|#seny!gMfE`|B{YV_$y(4~5jFl|2wSx<4%&!(<i`_v6`?(!a!WSW0RO~2r*(|EaZe(>s6mlRGB@6_xT*_J<@Iv$bPpH#ySI;f{Y=mX%|HF^Z7~BiU|GIKJ`2N1e{uASVi37~4ZbgOG28$rYHi$Q<wG01#Du5R^+}^gG^~hub3B9*_Xeg_?LbfbGud$9z4x+18dPVCnWeM2`)M5hjp9%QFGvZhK<SkhG#W2P(?0pTMXA+H5-)NLZUL-XeZy^-oanL&5Gi_iWP6w0S|J}G5*bz@U0XXdEln)@j%?c!Pn39tTR<3>FgYb@FkIf11@!_`+T7w{u<$Z9gLd89lp|_242GSQ311<ZgTYzqP8dxWCI83bEnsS}HAF@c^cnHq%{4a|;b+ZjT#CptDk83EDR;q50p}rbo2I;X$f5~6{35Sts<(M}#2MO0l>;lmc4Y1dvf~}Lt;>9xn2BaEvFq%%nIS7UqX))sodMtXOjyE_p9u<UNcgq>PWoZ<OzxPNE$x}q_qaJXN{O8ETpU`B%60W9h!7jqF9?tmJuv|mm}&z$=R+IMQiL*%MRr~uwg(GMD&PAGRGK%jvX)rt-&0^XLYZh{1Bf8kTic#B>--r~2bfwzZBz?RE*j4qA-|4)MGLJjTt+s<WP}9##D;?b)3v=-jQ-2Uob}q6MF#C{Gb6WkFJmG2alVxE7XbA-?cs4zglPmRb|5E3xIrkoX-KpSTc4k}^zkX2i0d(eo07u~r{bc{>64LQ9ifw40^hXLa6(CEFf~91h7k$7Eo1ZXKG->;@ZwgtNAWf2;yH|XQiq)VT)BW&yY$FuMkL8^Feo({8c~vno@D<|iF9f#?pLZ*_w4$pHkEEc&bZ7pt}PTe1E#|9+V<?LVnO}U0I^D>K%lGLpB&N;wMdy7R9s{&vsBVN#>bpD3)hE)eP1j6j`kaB08S+DQ{qCJ>~11)`*b;X7Ajvz(t+h#bwlSNCGEiwDFUlANa@{8njFlUUU-I`Fx5Z%UHJf0q<aSE{r}feg6S*6ws?;&9t~t(1k3HoFd%$NU|P2wbY+r1{{b5}6XV|r#i+~3)}0^%W3}VhV!Iyj#2)kpl@J5w1xti+wJLPb0!V0Sm?}<Hy5|7C9V};KD<br|fO23i6$fZNC!i{{UvXqr`a?1`f29Z*p=$ae;wiD$b1z2}U=RjDf5l@rGRQ0XFR;aSA>5pbWSwjZW8}wA#jZeOob)K=%o-=IoQJF5m+8(5XG)GU-*2`_NPxnXs;UjSZA+4ZOVZ0wiA0uEhGX$9?wUph1_j%(a91z5kdt?*XADBot0?2u{>1DBNyYB9iByKVeZ`2ED)A3cuiGEc)@{HsV;yvq#q!yOtT}?A%B|EjwSA=W?1ESmC8&OAp|M3U<xel*wI5rNhL3&T(9&m1b!%bmstxHWK1KSN;rg(3l%eB$-8emoon+0|>40WD0N=|dhNa~(s5npaKEgF;fBp}^VAF|A{3Z!w<)o&x^k<v^x-<dK!mcadC!ynzGr2f|#vf@RS=>!%Q&b&Hw&IWKs2`|P4|~!XiA-*;>o+$xKstV-|CIP1j&-cGxDUb}*lmNlU2qeG(6?&9PuDOC*oX^YoUwt6XeT4cI!C0quy(~JR0DYSNZW{l6NSdy1URibW}XOwP%*3~N^rXKZVm8M^t*ODCQt=QTQzZ~Q4>yWf)8(sTmw*hkiF}mk!oQRV+ai?QF&j7^JnKt=NPqSN$xBsr4LE?$jbQD@zs(XWpmaF^A_WxCC3gz(9;}1`chF%G_NOdyQz7dZ{l+fQv{9h_=JEyP-x5eiG4m9bhSA=^XiHIwiQk(^U=xIZBqh=^ewn>GIQFaDgYsr^9>J}<wR_pBtPt4!vH#E3x%)Yh&~l<bY4|_18NvnQ-6UJ*nz(A(!-R?n=i&bVk^hU&_iNlmWRFA_LRa#qBgd&i@W<5PZGb^X*w__hqB|Ki`$XnIR&>3tl9SC`&a~}5ZEaDFqx9JGj21Z&L|}YGgMibEJLXu-U9h%KB0|N1S7ojC@d6*@G_8Dqgtw5DDC3a=^z#US*zs_@-2SMmLP7nKCS;O?Pa0ZA>e7C^%=1Y<-niI6$RdJw$cA>d8*9BApTp}G}bpE7Te5v>d#>yR2iA3KNBK>_A(H2c<S0^_CS*+R}i|8HV7C{u@USu>{`{L+Y@tSG40O#Fkn9?1ON+0Q4XitbdF$ARE1HGo%?(x>juWMAeiQsjBkR+q|{YV0B*X=PG6Y=HC2y~M43ReeZHnOkH&o4zTh`ZbeLMjbIR#AkV#+N2&IK*@Q%M<eUp|5#Q|d)Xck6ZjYCET<XxvKm~IDup9?(jP`%3>c*D3feYnRCJQ`oNsEW{dEhDlv>tndhQr-^7lAL7o+Xr#tQ3|&{T*wB&<sQ~5eX_4JU{?*dD9TdOCC%oA<m@|22ELh>s*Q!%RD6GrVzQ|^1fHqb1gLMabYXL*S+Js`zI!0ie1+?sK7aKGcy)$KzXbvG?xD6m5jPYrW{Li8lHkuOEXo|oyz{oIzOohcc1I;0;kPTEa(jZm95MH9XT&NOks*C5MPzwpfuT3S@36(CWAO#c8G40M-$1%_K{p9}!Ji;+1K#?^!7XFiXBd7@W%^o#BkhFooR9-~qbSh*dCN~~kur7*&ZiqhY1O`8Ick=#Nv%WY;gc1lV(-RGK(L!*(QcZ9MTwu8i=^8x;44#9K%iNTg`X=S;usk4q;B(6GtNaI-2@(C4N)4tgmlN@Zc9*smjW)7URgyci*DE>5HZ=tD@_r3qNw7#+Ua!LvNoD<og=F<89Yf^D%gn7b&>7?un-DWCivRRN%PSavJ1^BAR8ZtlbXWs3JK*i`If&&I0M66mX#y_Zis2X2^!{GD9f?^$lY(cifrYNlpB8ysoVBVKgG2y>&BHu4W^>@SDE;|IbtBu=(oojmMthODJeT}IP0G=)hiIJQ5c~IkVk2Wr@ODFsdY6Qk4`%f_!I<u3e4~Ap3>Yk|2w>3#x{-#(H)^bL;I!U4K=fs=vTdASN?foq$><as_OE7?N6isgRNBk;-7lLXdfP3$01IZe%Z+!qe=3*G^g(zOC5lp>%(c);!#y(X5Ifol@BLL_@~aG0R+66<;1H~p(5LFk^?JJLP(Jweh$Mog#^=5Mj2mz?!OffZmJy&j1)7`L}yB%<e1am{&pGO{f71+zS+c^?zgZaoyj|^J@jd>3}ETMyUbOsjpXtE{Hme4AHR`<gD*AJip0IeurKM+o9U?@Y~Rv?#O&Shbb3F{|A3^5K+!-CQHBJ>8f(hS7|~xLscnK#jI&RMpp`7I4&u{i>{uWLu8E9fGH_>KrS0S0)vwO-U+WTP#|jwe$ojveZrh9^b4uGDO?LB%*y@QwK~;tX)u9=wK%j}&0Yxy|2n)<A6XA{Q4pqI!&fFfcA{+CE+PZ$z5=zat79rW7eKjIK+bp5E1HwoB`q=rj+?9i6+6ft7)bKw)@6r?cHB*{mqW>0knD}RW@Y$rkP~~K@9xa`)y=5zUG?hGsx`zS<W2}Hy`F#7P=ksa9D0fr!zMUDk$~J;ROiysG0WSzSZ{)O91<1lA$I_L^(caaMO?ydS&*1)|#$xFyU5*2iup{5}<@xh8REa7RWmyORdLot>j8FB-xb2K5r*pJ(kK}-UB$%XpnV%?iq}+c*T&LkPa`{hQ+B+{qosY!@SVjZ`(pi;r${(UdgI9czSV~$iuOn6IS;Es{ic0JT0reeYajUN!NwVP-P>btIlBNs``*LO;q0FAg%6Pix$spf>fa~nWR|vK^f7aS!=#%e%W^~*H^Tli#o;U}~Z_@!JbwV?AEr8bzXK&_?2b3GBR>4hAyv9qyR@s`pgOrzt>21r_nIZ3J<J|WEna4}s+03=_#nR%5;IWYVo0A(~E#Uu%*{$q24SP7wjps*xGYTq0juYbwjAhlAkpQl5PG0(saI&XX^_na!8`Pblc=<m2h#E#1j_|CyW2k7%Ri#DI^gJW}%bncO>?CibHO8N_s*Dx9)&z;iq9<GJ+#y%*|E(IA^&_Zf_mOx=F<~J371JZumK~*qRh^T3PVKIXi_H8vX#{r#sE}A&*5i^0g-gU_tD}rS2m>LT_Olf<=K>zF$)*r*$rh(Yq>WBhuG|uoN_L<kWRH@MR_JdoDs13mwKLab{UV>TQbdw_h0$*=?f7S5#nzzd#-tGd@4c*{WT+Y!&XEK>N&dOIP@<~F_|Qz?n22}n<v>@%I%wl-Z?!^UJtJ3h(Fi&qF-J(GkVQM&4>DKNNyOLD&*zs9*41yqtsRJo93fZ`+(74mj<tS>awGN}b*-r_2(aAY_20!~56>?GJ6mN*kQ3a*)$AJyW!DNbijDddE;v2j4nVP(1*|R!7u5n8afuvz!USA}N~GW7+PW&#dyN?B$YueYCDngfo%IP&D=tKp)b1YW?+CG6^>J_Z^{(ohulIpEA8L;k5IaQ_=2SpkW8iJZq6c3oP-nFR!)ymEj>RO^p^H-6;1E=324xn6Pb|GLon>N<CzZdJb(!F5A}Y0{`JATp8D#%~aWGTJe?S=VR+UMw3C^$Y-b)8F{Ig)fTU&d9Tcz;!plU5n(PH?z8Ivn|(RZfdD9&XRc~PtnfQNWx9mJUCNYav&B7N3jf5>9<qXBgMi4B~)gMCXn)8M%5Zhl&O9pNl)M1lFi=R#4vZF)1m7E{Ag*cN;I=V?&{RDLFzdzd1mESeUFLEqxX*bZD0bRCIYE)J&z0JLGat7g$U603nc-Gxa(B$gia#I0Yn;PFCz4WH?xN*elF?iZ#J(_7wlaz906>*%0O45d-Nw;uqoC*BW!>>;uzh?}!rAjq8nn#mQdAVf-&&Uc8@*yk04mvM$UK#mG1tw}HJm*h*01TPhql0;ym1A0~)H^T@5KNmCMGAcje8C4QqokQ-L>!LNCZ>L+cu|0sq8|!EQkZwcl1cCzQW2r$q5MFRTR9O|weO#l>4D#X-58Nv?Iv(5>xgjq;Q*w=SHZxo=5J4JE*{sA#Yk<BJ5LK;JtQj>Ku)2c*3#c9)A}y=VYhRB;TL`Xf#@nf`w(H3V`m-Cr0)Y|XX&ohU$a3D(h0d5ahCOL4kGj-~1g0!q(Lw6XictkICibp`bwo%nT;u*c*%QUhn!o@w@9TNb70!8VDn`nC!%OuVNonyO>&+#T+Qfg#TAf3ZWsVs%i_~<yrEXh*o-7DG4b4pIp&=ukBowjSJ_4o57=M`6tIiQ3u0Wyt8TyFV5)8OOg6-SlJR9tap>7mPt@JGV6U;0nC(QTKseal7I1CG6!{eXlWC0-BOIzk6AdOLcOXx4xE{wC&Kp9CU4{<d2oK=-i?RwV+gtEj!5JDvVXNx`RJZ2NW?B-jZC*Y>G3hSS(x0gX5tkfq9EeLYF3T*zwzz))WE&`d=+gkZmN`+O}BZwDY_N<$COztF-0n179L%8L{vu!sTGj5+RNdwv*BE18)7XPtwBgKh-^jEIuMElaG)@lBSyIBcITRJ@@na?C5=uHF?+W&)xQ9}&Y79BU83P}js!um+D@ogLMI>mTa%VY}wud}@U<+-JMwQg@8nlY%Bb!lF4B>iVty0q`mHiOc~c2`dIUXY%(g6^JM{#G)1-}Z=m0gt$y_$ms()P|fIDm5!=-6wG(N&Q;~G6(g0$a9<;yBNNhtYbI2fr3Tq7n5`Ejm88%r1F(OUYzL&SI{3+vL(N_%dDE5QR3es)<m&M!N|2QL}p0ALRgwLHfL_(v3twU4h0hdItTV>oN2=rr=R?@Y@}6tIx}uJ&%i-`<iB0cCrq`1{PzP@naF#6)VaRbo&Yc2huegoa0jD|YbMfmGAR5Sj$Z5rAe-u&LDhP?ujB?cm#oNNk#>0_=2A=B7nSTq+m==cXYX+ZXvK=@pu=q=hIr08!FYRiC2*IJamIUum0y;XbVsQI@MOh{!rKTaygi>cZTHP&kBiPTUaFz0)#9}9^m%Y;=U=6_9sI(^TDIr{kHBDqh1LKCvcm}pc=8LGFtgWUq4puCWo+4>dYQft7X2#d&|ihXPyz+1uY5UzPZa(lTSyd&?tca0>*kjS84NfEaVfn;yjTa2r-)s9_L%i<i=6EIs<J5Tcr5aW+YNj2p#)uw;NIw_ohQIAQf<9+<q5*M2xQMM<@-ulnCR*iMF~zTZNCBVA(JG5{7*&nVgMM<-?Bzp>MAWV>h7=JDMDp+MRZDsi?G}d>aE0C_~OqYy@B1_G|UE@x&G5<;O_<c#AUFfRt{#ZM&+zSy`%$j_J0GE?}4XiI^dA_f_grZ{l&EY^_8FP3$<tz`uUS-0}vyj8qg5TEgnDI8t;XwqtJIA;hAF9S!#u2t1%^7RZ^+Ks$a}Zo|?NUtUJ4D@;R5%Rz(;9<>ji_`5?E1l0bGZFyjyeIvFC<kLPi4$6<Y3G4T)APc|zWm1J>eeT``M^djPiV0thf>m^z({sPsf1B)d%UB)7#NC@C;sPP742YYr^+1vC4x+p)9*f2!QjLY%`wI95FPgYXH4oq%e=4W<!M@W_>4{JJ-v}RP)yG902J;Y`e*2LVt3S9OIq}a6DS}v9%u{_b{$)-!FF1_!5Yc!wJp!81i{MKR18C#@0>F{hINjhur1f~gbu|%ijXg&LU!hsilP9s#^D;s;^Gok!Z7pCY@!Q1y|L4&GKeKIEjlr8GuXEbLyrV1;Ev06zR%)?MOVM<t8f3ZtpXo|2cCJwqcf?h<u{dr70`GBuX4wt713@F(|i1E5IkEXL=ESvn|30!0;);-mKn)j@ao*JC5Z{KV>+a+KU$uu=)Hr888$goULSdEDzF<+yW!nTRSf1O}aZtXQrHi9Z<832rmiM3c8APbm0n&n{dWNdXBoy42Q%zH~9xKotslP)pEJdGYBdINj!PF9~)4suLfSr1LDAxfRqHau~^u>^oXb#|ue7O|CB(-4R*d{z~`w9mK_;yS;Jj_|3nEg{GYpc{tYH+(2*lMs|%*W=Vxuw%JwtqdU(2;8|bEFU21gZ0gkQVR4}t%IP+Er=;oa+D~dVa?8=$(Xlgkmn%pk2yMEBCpe(UfJwFYIkLsWBrVb^tZRnG)Am^u$NH`$x*J$yL~HU;xUiu)B7o!d3)~ataK*D%}m#zA)bgE)|Otw)D+?ds!_n?Z3+&qKUNuXl!?xH4trOCi&rcbLj-SGO#SQLzi1#2*>Q3S2;h*OD8@;qgU%z8j}>IV+-JzDunwo$xs{8Ujz)h&@iJ^eR+j0kL<1QBP|gn&O}VXOsgFG#Ku!Ra<*0n6Xm1urQxr+OSv-AdGUi-}<}*8AaUhK{8Wt(XxHTpY!&##*O%rN*rdAD~;HL{CosQA1L3<mcjBi1z)ikDximXaXOQkoHNtr;~P#Crm=x22DL8oo`_(q1!r`K+6Cloj+LnZX-0i2qgvh*qeS)QRn_yZr))}_l%oxv#K#J|;kwy_ioNgvcO_FOKYG`5aUEW&-nXn@wnBOqY9kFMQxMhb|4U_WYCY48yq0dlb}^FkCxAoX`tx}7wrq=_9?TC_*SM5Q5gPINFut{mB5fKNqXTSOI+-_sZvA%=6)#hyYB&iS^8aGE-8fJX-9G$(N^msz|t=n7)MMfCqG9v#u=B}EFZ+05TmA6v*$UZ9-jRqrh0{Hgo;`O&_(QFaaaA|XtUONLj4s9C4yg5GT47FjA;e1}Ln<0$$utM$h-1ANToiNMZ3bm5msGzC-hMPw>!_5{zU0wwaMsR$uT)pe-D*Wp0yog_OF#BDUaqV;PMb}&QxRv=$s1KRsGwZQKoRayy2JBqFvwML_*M}kPrH{-XQ;^@$OSAk@b;ixvp3Yp$wGJX1WJP*0~WmEEUKvH9!8z`l|@x4xO-A2)waoYd=COh~w)w0Z{$Gy?!hK_K?iYj%X54+jHM!<xZ$QUoARpwTNwbjgfvo=I*hdQ6oMl93xm7$j$hmN0a1Q$%#BNV*n=b)QX?2*#G+QNM!U0zk9CIqA^c|rHtkJoS^a27_+J@f*T;E$9c1mAN*wCQ&Dl~MKptoBuI_eK{n)=_uXy@-CRMLun(R3@@(v%hvyXCD+Te&<<@)bVE9zCTF}u|Bw13&&}2jFKp}1UZO}>PF+>rH>!|LW!W_ij{Ad@>YHyye?hRfMuq)mX4cHf;W7QKz`0HA^-SJOL%|?mt8PZodkQ5iz-hNb1&|C9WkS)C;n>mdAl^P5_lh6lc53$R=CI8NLI#%mD|cMxHACFVS5g4MN!C-n_OwAJoEsG6XhESFsHZfj1F3m)N*=98Nko7oPmz73sjrCRSMVI`<%j}DrHav3I#Uk!US@_#^fCv2z;CkWBE%}{}Q^eU(8_ygQg{Rl;9DR+WNryBS|J)x3QQ-Yf>|=-cPHd>7>JW(Qq4qSYN_#APz>pLTs~2QYL$&Mzhe4oy7mS5y?w<G=wKNlZI2D?TYsgsmomK2Z?mmyjZecdBDWg(dBZ4pUai)3k2RLee1+t42gFOnbG`G?~vFYlIr^B6)mY9!j)CIm8IXSJ{cYD1e>mW*fmZbBldL1)+yw~QXjNQ2rbaQVa<L$A#kE+P+{+UEqPCyK<Mqdyv=Mmb(sEt!p^n}xCz5*&V+cPIq`mH7J11Z?)NvgK9d*jDb&M8(3}H)+D`RgmR!;rl8=O$K42-EAugjv8LI)}Ip5fIsE^&{5~st(A<5-<GD~@W{D$L<x@Pzx{?d%(Sk08v4V9KTeobq*sB3)D9Hp4otL@L$xA-)&1b?qXXw15Q&FP91*^1d2G>(9kVM7FjGY8NJ@wO>EL)vFR#^?D#D&n{7a#Nt)omK4oiwZ#!A3Kg@-6rMNGkWs^1w+_s(CDM4q+0`X30?`Ttv_?)Zm`Ga`MAF~Kel{+Lt(25;mT{ZELR~6I#Q5(TTbkA=JEGen`hz&?a#PUV$%`=RL*MNFTJre3`N=BB$xWH0^R9iRKT-1zfq!Qg!r}|N^XM#g6ygQhO_et`9Yuz7BUv7&O^v4Nf?FM2@?Y6yVbBkR*N0y`AU>B+c`u<^fQL%AznoGz=RwgLq#11^L&5}HfYr>_2DTxPNjy5sApr_J~l&Ce@o*f>ybr;X8BGMD*-*Z@Ww41ZLq5XaK$&Lf2ZO;!ikD9!jpqA(Vvl!wJ=un9HqdJoTDle=NzT=vkywl;LuMP4+pnwrTd#2>(5Q8gnUSJ08Fae4B~BZh_|<pgx!;Z^<cW=Me4jh96A%>I)pT22+eYs|9297HH^|PS}3(F<Jb3vY?F+W3EaZ>Oi*fMyAlNOi%k1eoLsMl7{vlsBtfC^qJp6Pvxj<5VMD4fg>^&YM$55Z873a*6@y$sx=pqPl^P=9ZN+!lA5-!$vuHG(TqZN5g->&AgMfe$7n5rHW0?$V*7Rt)oSs@FzG<77gI8HoEP^F3npx9sLPfObk(xRlsX6VUnwEgB_quB!({Eg3cPkeD=-HbC9?1(>ApKnc`+JlF6(t{f3=`i3xvB=&cU;t2nC1N_QJJc@{m<YMAG=%%OxIyw!7Sm|b6F(zgjpdkMuvS3=gRWDHx=g*R_*j@6Q%Mk6%lJGQ%)BlY{bopt+QE%W^O`j?+tLd;doL#>}f4o#z!s>tjlKZKRu!cZ%_54Vi2Hu+I)Rey*Sv0EZqd<WoV=8U+jeFwb9yF7V4dc;mTNyo<pWGQHeYxlC<;1EdIccK#-pQSoooT;Vc{^($2@Tf29A~#%Teuf)vqJX5oWvgyTiECll%7mh*^Vot|*@R{Lo%Sf~@OY3z{uV6)sCpMhtNzMq$)0q<S5WBp-}G|uD08COjiTB>bEDK4{Rg+i@lA4E-Cgm#>GU9ZCxm&MV+uU#A}`G<A9sRG8{_E7;sg=t@tZ%Ev%J)c=)rWpz3_;fN$mBi_YcmV<78adtorAT9|X3yXTDL^CtQwsh@PBbQ((#Xb2%~QGM3<(M1ZeC&pQ&5)sxiv@D21V2xqYY=E7hw<_)|hG&2+Z<-0hw&wuSr-j_IoH|P*4#x^$QAhHmldul?M%(6*zOqaKo|TL)Be^FssRNE9+(Za(E-K9}M%^x3M2<6#~WkiVgRF_Wi`t@m4Al6v{y_=OOe=d5DC3@|Fyl-}F4_X$ceXIzp=()9xkPWuGj#ygH}$oYdaYtgekmX5ZHJk*Kp<uXcz8;CBTWcn^6B!zTJ_vG=`$e+Dyp!Vt#fi@v%K=+g#+Y65FdhU9L_|1O|7g01L?Fwp^~_{Xd~Dbr7y*7K}togZEIDhYQE(mbFuut3N8hkOtSaIOR0*}P`oWtSrIt3zjmV<NL%b_Pmh{+*zhTtEdZ2}BEYr<b9x`&p5zsbrtlp!I~pMM4XH;&>}T9APMJl?_|Fd&j(SNtG6T1mWQ#pxt;b9k5A}`#iJ(j{bRk9@dq`QNPo#3{hFLTKP>6Nqe4Hb1{zW6kXX0$rf7>t09Ow+7EQqQ_wE6bEJj4Eybb4hM279ZT?DNj7kv{LdedeRv}&JEkNLlqU?ASMRqEvc=NrSdVTeUE-~})(lb#~J-12}I%vQf4b~Chq(Y8KDuRD^*;>w=;xBkN_3Sis@pIwM!;_J}w1qTbQjZ8bO^1%?-ML*~t-Hk@!G;06a6e_GeU_d{M@doLT{utiCf^FH0=d|-jDS0-_OV!K%UEHv2?+?3u^zE!mO&)%#xAw#mqNPLYAW%n6xB;%Ff3z_2<UF2;WTtpE+j53#&$P4MEsD(gyvM%Spu7%IigZvraGbFuk|@wu<RLb5xqLi%t_K8$~kQ&U|<qCcGeaG4)f_wcT4PUlQy*$eoV~g%Hr-*FJRt~i%rxPte34C(zvgNBBKQb97vF5g_-DpOE#kxV@BcMikTLA>G+pkf=Knx)WM$kxBTzKziWHzA@R>z6;#F}CDMm~ECcx)mx{7iPG^qjFW>RQ;h%{rNHt?uSr1$$Ve%cc6Lgf?|6}madX-pY_KPf%yudYU{uG0MySJcgM)Yj@C7;YS%P$&`Gw9xlm5-i@=D7eynZd{_jis0nVPWXLuBg7)C}l)^dED)3sKxAfZIDa(Bw8H$t{tTE-kaJ%rH#|U#_p+yl-<ERcU>Ey-!8DRL7w#dP5owVFW`q#vl5*nBRY%&7#hQz>%SIZ+S!c5<#RA9nYS6QCAuRJ^E@^FWs-UV<Tf-D;>KHO794Zkj?@96*@37zT7r5d3SdS9ba#jZ&3dVN1rEm1i-x*7vVRszsOZDD>c?flvlxD7v(bBwPlOBsXs9N#2U$2*P+PPRkEqzqjSMR`0)qPw%4_7n(Jh?C9TwoMJ7K>CS_~%S4%~wt%>gnmfC6OTqtcBOyhw`bB~JK=3)d%_4*-a^y2%PD^XO``x*%ez<L}2<AZ%CP{7P#dJkbWDFvxz28$KB*gKY0xJr_3w(38|d7L>fw58GVuQb(KC$?K&0=m)TQ@>w`x9CNNYG9G%i#7a1>+_a>3EIcH$Og%Mtexp|mooTr}(%}NjPP)X-sJ7j43IkwUt>lD%w^Ge;FJ7imW;K=36mJ6BSQ9YHQBze8x)+MUlYD@ii=n@@zHN7Ci!~V-<~0Gx&^KWBdOJp%W7obg3d79|H@-tE6vADamm{)~W$7UK&e~cPy4yPoh-@%a5oh6Tt`X@4Bxkrz%Ubp<o*)kWA|g+WX$4IP*Nt%tW3sbO!|AoN&3s|A$@#gOMDji-x-LB!idQE(vM;TOW&I6eaeaM~cf_4O1S~1Ki;)COJndm1;tN}3qDU2{pj4)LCzlGn`(bRNLAr0=No4UgW%tF`u)~UX4nSi*WJ0F6TL`X^5~{v|7hyQLq*veEn5fwrYT6M*cZ5lJ0FJS9v^Uv@B(x)8Ab+B|Bc;&Nts49A!-{#wG9)lCnuA16(62fR2^2kV0wLrjUQOVA{<52zBXQJr#@|GZ{+n@Uq@S&b;n<+S6}cknCN4A$Z%8cj($m*8?MAvsOo`JXwkHVy@0VxHq6n6RGh&Cg&IezMD}6ZR-o+RnHh8JH3QyI)RpU}P_2s)2EeNSc=~O`49|4MB9xMT0BxCFRJhtmr74fikVn#4*m}|eYEqu!azYz4)i1|4R>h>gNq5JETECjMMIK>H~f1dCqJXuB0HL4zjU(d7rcB~6bQp^^NbT|i44ANwRxHuyB3?OI5c}R?-4GB<)cnX=e8#9$z$o8(wjePym)LSOQJ{d|io?wX#mmywC$SBRd_>>vybcPrpkc_PG{*4v}Oi=c2lthoRa|aHzrhiNb^KZbE1+*x*GR0ZumxjhN@#2tqDy^<W0-}6iGvt1#2`D>^afm_6LhRH5jENS)SE8=WWI7bw3Eaa<e<>PUJ?8-w6c!w^utbRuIlZqjQl9Y-7f4q*v#A&#d{C1AuE#UnRLG2&xI(j@p~bEFCk!pbQ0qmN9=SZFaAOKZq{zy;(>d>^MIy!6MSU5rROz2)0OddJ2U?ECbGS~NRH}bxwrGK0P^rnPvFe*DO$u%ILey&W4K5?7dpWs&Wq?5p(U}l-KnK@IZl-mE<d8<J?+1OVk|rmj1nklj9D^wVux?KR=uyso8jrV_Nr8-<XBPZ#XDLC@#p&NBTZmc0pa4_eo>6E=XQZmSBWm7P#3*1THe$oXC<`}6#q%wCE8?>2s8=`58`-Vjn()pmp1Lxf6{Is3vZUFA2Fb$<SmjSq?WX&vOXJag{^*geLAj2g9f4`j@HpBE<lrwYncMdI3uA@|$4I*a(KsQbp-!$H5e%7`(F?v|fL}CY^bpTIRw{QD@Yp|BX9(!(gazTL!#9sp4|h=0lP;~z2&tboj=3Y{ShR*lDctx8T7VD5Vvqg_QUhdSt3n4l!)_OHh!8WufOqAkP-dcaFr(L0cvit77jc&>=ph(Sii#C;;YG}PGj2{TE8yx@(ZF5s{2)7^QhyDe0m=Qbrn)eKvRt6iU@Gve77W)e_R@5*)6{VEqrFU_WVL*Og8c;sWzkjRSb?>?sVX^BPYx0i&x#FXgP|{hx0|hm?=W`vB-(Wt*iRR4bx~gDs{s<vx1O1y)*mV`h*WROWpl`NrAG7+PEFW{3Ixcx?W2*ntqP_-eT<E)fGoWdpQdDhn$JXkg1^L9n<o-A@ZW|ouSp(*iFNR3Z7kBRaH(J1yCvZ6v!r;>@RyIsEz1fHh_Uorf|$e}0eIsa5(>wcfcvbbn8=+IspO>LJ=s!@|HQK4(iNMFK2QF+F67k7s+NKfZKSzL3CokooVf_V&x;ad++BaE>d=OjYVST=)d{Y<ejXYm_Gr9;4J5z<2H(Ldj|)^ps?Ji5FdLl)9RDTl)k>^kF-G?rXxTfi)OBRmjD+;5EJ)FtUgssO=z;a09vZPv66bC2Tk?#0B(OvqS*fXc>~2<%%81|xHl-=6R3`K^o#MegB5-S&syfqPn`?#_7gLN*W(^99ln^>I!VwDQ>F87(XN8|9l#7R{uZ&>GcsHPWCe?@b_(_};o}+6Eed6ODuTL$};0bCGsj|FxI)_xoR-Da5(7}Bkq(616Rc1W$DcOXv*`NnvqHma2=E@40=y_xK#f%@_5=?&BU-vGy0OTZ0GkmR$!0N)(p-6HRR9stxr)6fBNSY#=Qp$voM_Z~KkjBX6yh9ppv~&c{qvoP`cJwoPC(527h5a(Rf3$A6QbWZ2Fi2Y1k3uy-7FpR}#Z?#?6k42{$6_AoY=S4+6_LEA?`7H*mpYOT>eoI*&}J0n=Oc0>irQCoS?-yDS_O*Zb<J&x1zauRRf{~wDi#KO9xHJM$K2=DUA3DK%)vHG<@dDmw8ks3CtMDxDV%ZIIq`^AyVQ(LdN>Z)5sc%}rkThy3tQ1%!vH}R54$(CN5G!;%9O9wmO<cLK%=``sD~(PC^~5{43v#+G#<Ld^yFay233F(7Yg}El~HCJLleQ5%P=GZMT;07)rBa3zG;OF2rk5lL1$1c8yY8HbI9lgUB|u8!8{7>R+ujYG3OA`!*9mmBK32Q?iit97%v)8bAs;C_Ysi2LxUi<jqtT1h}GZ+b7<y3K{`gO`c|D_`?v6cd(N6Ks-f&W#4?niBkI{MqtrIPyf%MtolJ(;DmrxH@}2|`OGz2T)fr@z^j-G#u(CTwlpb-AMKfi*%Mdyl93%6k>Qoj5q}dqyAT{_siqNbu8Vox|KQoAAs2sHVqyfEHy|K7g*yx)4r8T&;Z3P)U(65xk*9|1j(xLP@?OD8ai%pa|?QzW7bKP$QKl<tFD1MvW6Z0zv0FTUZCX+N}(80rJ^$O$T8RWW;%<gwK@r_GR)!b~v8@k|lrhgFrMTCvcMk1!m<r`xCt<>FGU>5^Z;R--GMlYRyRS@RO()T@$Mre=KYM>UMa8A6A(qbW8b`gA3@D#GliG4hAh*aztUPviC;3q?$X>4x$plL+i^Zmgvuz@)rc6()<&!lpKAyQEAH>jLU2SRAK2wQs8m*hk_F9!14$?2Nt_f(y(g<cR*gsu|<8N;Qr97@Gq0MIQP15&lF*PJ`H^F{at3=vvv)tG{NhbfFqbtC_H2J~v1X8!SFjcf+yxk)Vpx=*-E$9z#<FwShd@C|0YYXO3t<j_3bJCgk&{+pC~J5P9(3P)rmz~KTMnZ4cjC?jf1i*Rquq$ajYQORtJXq5Tvd`8WBgk+M5m(|3%wwmoA#ST^mAka@(xjYd)A^p<PeWxA<qEwhvoq-q-ekvv3%d%NNPWe$Vs-=E?AS2I8&Q@zqQ?n|J1|sbd-+(>g&iD_M^Nt{|<%o5tPN1O^C|Oxpn-+?3<+_)laF{H)jh~g1Gzw6Mb5!7n1|pWt1}st3;2>HD_Y@4Q3d3OgE=i}L$f`Gy7R{t8*QoTF%C`7It$(HL*rPC~0bYT6-SJJdm@AfeZ&<O($7|&LxkddWf<w1&z6|OIt_RhIK=yV!@RgQJEw`q=t5ILVOi>?(>VfxCpk<S+x2J+5O)db>G}8LfB<PgU7>H4yCi)o60kQry(EvuwHzg5Z+an4f{6pd9BE@$nTYD><@$|(Ivi=9Cs39R+dagrZr73d3!cMfty7Og7kiV}VR5PzcSM`}_5>dCN^zaTqpxlPN*unb&=UsXxr`HOX4%`_|gI1Kub(xDE6e*M4+$5(avv=!ot%xR<V3E$D3UC?4fd8#utxY7_U+^(CxxD$c;z`cjP+j54*1LW)0Es!tZU%@gQZT#pxZ8q2kP)bhvbor?i$ucaF{;vmQj}0+@3aDJs%)88OW}kGUQm;6{d_lZcu7j;3;8-<ebOZx+sOt<XOhTWnpNUa87100P$oQ*)Foy$q^KQJu)KldEVbL4;|d<@v;VKMkTb3x@$(lVFj3eCFc69bSZhpcDRWdH29?cJ$@=Dj-M{Lunjdn!9COm~>8T4*xcOoa%XtVhjiRh8l90tiW|&~nu}1EncvJe4?P?*Anh<WyX+?1RMETuIa5IqH`U2q?i!tP>^sja-%^~pj)FnE!6_T1^P$e8rD9BwU!2t^P69ycTC#f^q_s-~@&hRt}?ZH7A8!)*y76V?PmI*$Ij(7`dyF)QrIjS^g6++$}nN+$MCZc%UTpX0jk-9mmWY#HgWT8QSXj#K;hZt_vrdgl<%V~o0v4T{qLs1OEMxGyD&5i<GMLYUGlV4OHxfCqN-#V+_ephd*+60Cz5eEmR72$i~ik$)XakzNVy!Q%pLav0vIdMi5fr4?9NQlL0P#oe&C77au=p_M#_kz{apC9-&^27`QZ*1sBsOuZO!N&hhw4M;*3YYQ7dIE|OFSylw<-Hi%6}U;OnsctQL=|skRgs5Z*PkXfBAV$y7pI>~o&-|O^7?NZeEWsfk~H@OA}nb`(pzJ1b{^90;f}^FHri{$2r9Hi>6%2`{;=wrnBx<CEcis-ao?V85)bT#9=19o7po-$y6<B_`K^AvXXFFQaSi-7#2q;r=Jpx!!-yPi{O1WxRY0u&k-*QUxP?pGZ{+30{{6-KibjK9DlZ!v-=`2+ye()PG{l-EC7&=13ld^t!uqFJ6MC$$l<I#ceXS*hWkPvmnx+3c`O$WRp%ec~IpWFEQ`Op9Ol_wzMU?X>H?=Yi9UR7sJcTio?1|u^kWfXo&k?3bo@CyzEsx#!^{7{N8Qfb+$R1=%``A^yk}5*EQLdOpUN%zp^q%2OIa%#Xyq{q4G&Wz$2BFnXp2vPl35HoQ@}!)r^0+}2G43*+<0Y$*6Hu&Ewcu<yvuUsJ@W+9~PpMbGU>-%4g=$=lJ%#Jn<G66We+3Sp>H{G=eb8>PIMg?G{S7B1jJkTxpHg}D=Y9idP9pHEUh2$%Xi)}tBz-{)l0^zC4YjzPKk^&sypj_E)T{Y=H_LwX6^deILC?&GG*kE}V9lEHBZ0(*l(1@{NJ&*;uT7+s|IQ{PAuv_bt~ew3EJ~%gDZIiv9b<kjDc0%f8tWOA<x>$Iso%lVYF#>DS`>H<ZE*`0oGkZPt)qK_H>c6d6uVcfim3rT%^%T=I&PUi+=6y03Rb`qals-AzCieg;$ZLc*eqh~r{7j^lDd>EViPHE3?U!UD624~Fd+8-4pDLn;7-Ni)6R&y0(yDF61ODBbHIcN=_iN`71H>VjuEC5mDF`8O88ka&qYVsR%)1h8_B&_#rP3Ecth+k1IW(#aFB0}Sg+AzIkEAlj8ewd;8r%$&5v%e+Q-@)KT5nVClO^4R5{(^g|Fe4=;qX-c%?fh7#b)r7jn;)-?2d_zy&<QNQOD3+B^X-VZ?ryYJVN1*)0O&9^{pWIR00&JQ9+23em{F@@)!%E-2h6CfE=PCsL`mwODWq3EoeFoQxY%6xUwQRm0|8sgC<K8k$DR6@7bqsIvf@Ayc{OR`44Ac^kd$+RvHyWF1TVUm-<n=~&Kdct25EkpdF@OcSMcW~~d-hN?R80&%7hp$dw4Aq2w*^%w4pl-VK60sBa)7ll3%Owq(;UPI}g1RAh2(3wLLzErUD1AIe+%3FC05fZTUuJ9$zJwS81yKzxq99Ce!R05_z1cF3MrR%`j^E~=o91}B`A)!p^v#WN9%2O)Qz(a|jHF#9$#A5~ZtyL<BSHksOaB#NXh|?89fSS3HTH3gjUR|DQs58u7x(txx{zDC=AtI0HLRhmQq1cFNCEmp3oe68ATEJt$Uu89gB@I9rPl%KHp>yAHkVKcAs%&2o!DwD_iPx9|3JHloRj9DhuHgT%#H3je24=rwqy9NoQ0Y<B+?9iC`*J`U95|xH=HO(tFrN9oIt|u^X}=%B(?7zzF%mbxf_6om@T}hb7=!+cQ7iA%a_34k@34T+aLCbsap+9+M$(VDwG&dRq%^2Yrou_hu+$Jm79BgN$oSx6t@z}YNYnRLOC|$%)p}RQW@Q+U#H&GUMNQ0BI@AOl#_C0e9K0s|>A>32@?Uz1St}3^Q3;^MJBi`3ttD76!OA|=CmB`(jJrIg^X<~X((4}09uC!t`~Evzi3{kgD?xr+A5B2Bk^pBs;4>=>T^S#GF(7)pRb;dA1{M(gxWjUB3Wz#ldVrJg9D=qCj^BYyP5Nw?aP@^}4`>vkJiMQ*7>Pjm;uI~zZo*4w6dT7|&kr*SsJSCyyUPHP35(u9FB6nNf3}pT3IpUxZoTo!*JyF!Vk{!G-j9)s21%J-H)AbNM|`;yXR^})&kTu@q>Dr8sZgyd3b~dMF=!O1aaFle_@GE5XXTg13<rdQs+{?zu$@3H8tcuIEYDJzgce=zOv37Jt<i^pt(0~Y?;?uS#b|~Le~jsJ%Q9)Ri<MF`SJUF6Wfo>^NQ$s^Ctia0jnCnwu{94Ej!g^B5JVn#N!;4O!Vro5$x+Z6Q2DqsJjdk7&G63T@R{KS-KLq%&ksj{pYq!tAgYFk%9<m<oB1(6G&CLxh4Z~5HqgqC836=J(qaXa1ScuK5avmemp>>!nmv}-zBGw8MJK--aho!JNYZZJNRGOPc|?O3KmsX%;Cg~G4inGx<b~3@!Q3SW6d|I=RSu%f+N0}5k7T4FM^BERZk2E(L(MO(w^Zc;XX83}6TOTiewta{e2A|PWkk2DGU<RH>(|H~NK3Slu1I}Aa;nMVJg3)9*VX8?vp7uMhx!-Yy44~KLLi&GYq(F(RG)#TuDOxm%v4n&C)3rpKJ;kiF9Xp5Xf50}-%gEHFTPS{QE039dj8aI`BW!opXsY4@{Vn2P!n7W1uuVA0@YR<<na*cx)=!B`9&IqAE|$R2Dki~l1PUgA4s3fAKf7&3$gIy)`PFbeuBp>M|CWv0Wr6Bbxaosp4Rtz(-r|@EdgK@LOmWp{`V7QyEEfl+FZ>mNQq6^4<n9*8UEC7=9(9zKa&w5Vzh>3$GDn^UYa{__9r>&Xp_vAHI*M@%QRGEG30dE-%5nZQb?IJW^*q{>jnba__oZFj9Tp88KEs_#o21MBNtWTO_62Jr8skb1dWpaj9F&edris4JpQd20z4&%M2R38=R`%Hism09r~;t6Ld)v7mZ4K{ZQz`I$`@PXf~H!s515$%Q@epsOT0o3a`#o}VzBHp^FI-kEZZr4@|TwU3XT~y;LjAQMR&@Q;H!~q@zV|gY5_g#t7eV&AOeVS{5oa9b|=JoLf#$?<xL7kVW^sY)G2CMv6v`>F)01BzzH6+J3HCp%0<r<Iloeh5X;^F)!CM%6pxPp;ae<wd_8y^i_DzJ?}!0(PQ$ay8%aR+-emSw1ttOWsEI_%%lIHEwt^pB5~m%PcY`P9CzTDoj&UFd;>_KT@+n&I1KeD=Wc4OwG@~;!3cxO(Xx#)bP>p$j4n;82Duxj8`cY?lj<4rjm|}{pr0oKQmP$<A@2*fL=q_`UPWISX>j62!Hr!sEuxPh=1Sp}y&aqwaBzEN0K13uMMmUM1oJnGwe~T|A4MD`acG@e3T!n#%rFwj$G9EmOYpoTPAFxW6Jhiuv;qEfzA7Z=;cIKoj(%7G$01H%v5kE7+>33_x`%oiuPwYLvC)x?wecx^13%3wlVEzDKUecZ8W;zp=ZbU!>YzYFeqmO~k3HQ;{)~lX5SO_c0Ova@O`MGXE#!$j;>XRv$`&okq(`cK47)vooRdZA^*e|t?aq*x<)9;PSPkM%`+==eXUcxqeH-~^Nn^+poEv#2GU?W_pmcPaYG+8FBXnsB!b#3P2(OhADDVe&+T%Y+)Mrb&be3-P#`3HsU^)4c^wh*}PD>seQs0j418~kJ|EH22b*1c77A|`ly>?juBXTiN@WZ^8+jELEaEO$&t=*U!tJSfAbgZ3yQ9$tjw5u#HL5k+K}irR0n)#;r-@CanxEIT%u83AR@ePmYQy5fYTNj*x>M@IpFv}jh|HH=AHiHw?PYoTZVJ++^N=>>kxT)&Ns_J<1__TAl_-<!m#FYA4t!<7m}cXG%f04N`(U%b#HJ()NpOF0E3S7rQfip;&4GEorQTTR^2D?`1AKe+lJ4on*x$VTmk)F+r!@i8733H>H!T=$^=HCsL4LCoEuCd+6P3E%}IR4__i1VZKzOy9{9;NZal2#bdFwqUJ89|3d1;E^hgbjoXBMT5{KRX7E;Eg^5(byQ6Qt0<Zy-pUfp5VJ;=ZG}pD!PmhIrR(aX<hNUK87MUpkHho8CCGY33I*QtV>vg^JH_^0(mx7dT-MqnQ>+^>CrkH%0=0`cB9JGdw{_GQMI9KoJEO!biVDOtANx<6BY!}#sl*?EU*INcD8Syf^4Lzs8;~-WnDGhAaZWQ0DM&go&yA<k*)?;juL<g{PGLpsc`s>D!T}Jr!S?5*%poAG6IOEHBjTA`cCTn9^zwah)Qe7VBq4M)-tDQs3Uw}T(*||6*qi+_ouLG(&Jr-T3W074r6y$`FWL=2pkMJmd+6Vy%q4&0X4*L-eu2Ue#*`-o(*QBzD2raln#x8udzkA8XlSK0mT;C9^2NhG(crMU<F79s8_kHQ<dm&`<B|3t6wP4B<^}ADML1;jNDg;f%L8O=k@Hz0vcAl=y@Vs4#G}}!tmXaF+3n_8eR!Rk2zn?5qHBq|JkSr%F5!w$MzexZ2X%Kqn_~svk=ILHg*Fi4D$!AlNK_+KZ7ANUCqsOoJYsqP*GrB^Y(NWDMcdHE%H|!BG9g%3%SHp_9vhkb2C=NT;|ckbdBpWmfe>_Yv7)!#9vOkt3~*1@$g*rf>iG2oUD{Uq9-Lq{NR%N>4mMP9jXHFqY2RcarR>gpZXN5iC@_6>7oRQ2j!=`?h%SxP8b*`6ZYCv?dKZ$AgMQgWJQW%Qg%MDKqe$~7K|%PBh}$>^TYWnx(rjH_X0Epk1=rIWMC6V4SNuS~Z6MisdQ`(<hf#CN1jD6;hJ8{aXYkvcIhfF|Yky7@8WM~Bs$<9Gjb16vCNzz*lXv&a3(v<duQ=Dwl#f#fj*cdIv6zKPsT4eBWn4?(jRK=>OF@dcs!GeZTs{*5ngKj6T_F%2E=qfM4Sn*fHBhxgh^pm`$4PgFKFlbE|24}Z6Qw|BVp5S*%c+yoo+n7P6!g}saVDEm%G0g<B&AjWwJCr?L$8VKJCnfJ4l}U9y>OO1CVTpumCRCXOlazZnfA!m4hMBjYY9dY^vRC=2htWbtoG;54>j%;zdbOTXLMFJsWQ9(Sj;YVaa1XMC@!*G;?rmwaR0>s=Lm2!&FV@dd4ta?tYe9+P&-@EsT1tgq67)1;+BEX@LqoEL*u>AH89W{s)TS5peOsx#zbp)LSZTc0U)+DP&o+^2b67o3bf-9>SL|s;F~5l=uVxTX=HIvxmR+XY;MPns5(nIc`4qaSrX0@Q?Deh>!ie%?_5ZVH~DsLW}!TH!92a6*}YGa08j1N`kBVQCE(2bwiMr%s+Rd+Z#<{y{s11wtkKS%9a!u*t8A}GtJDnm*D~a%?{0Ol*CI%@^_b7I6P9=)D|ttuW?Ka?HjwSxUl_~NOk;?fWW5#6FX7wEb#MUVKHmj#(!g*a*pFk^N&9|Z?OVYsnnSvJv#lS&BYp?jrrx77)-^}2G+ngY-~-oIsW?r1ydJ9n4;S~xUr96ri^2n-NSbpk8Mip0I*3LPfx&vZk}vO`{ggsp$7J~WA3#FAA|>}3;_!kaimX~xSQ;V?uZe~#!agd+-s^JNhj-&w7CW`6MCwRnOT81pK5%yODK0~sx{V-4r1dz+!%mc8+55HZA&%MbaY?AU5z&9uA^t0!^$Jp$MJ{rX^)8^zXM}ICw~caXylDEGt5?x+O?Y^Ru-jOPk!y04&l2D9WDrt(QNCYVp6kPk$EMXwf3MXg1qe@=<E%nSkH0xN!1tY~`b}j%mCkluYdQV{`Y+EmMuyHPopmsQiT)p9wB)%V)Vhi}h2?N~nOYi};Jgl50AB!n%IY(NW1kSWJ|cVf`v^WpM%kdo>cy(Eu6kz+@F_g_p<^QWrA_L|;638v_kaSJDkh6X(D~&`KTO(B*=1-yi4WJj0~NtomdI0FYOaTKF<cF);!gJ6h|&q~xm@%zm*ucfsOy1>nc&m?#uknCn{xInJgXqvFfiTIu>;LG(AE8tnj0CFs!l^thM4acD2d4R!2I!WXLrxl@y<>1bsOmz4eWf5(z*e`Zq5cNgk?5aR{r7)DN>GK8U*3%xgwnPyZdxqI+kjiA~iYdg$q7n3`mWZd-!`L5^7du)SFX1xM&bZROqTqJY4^5Rx<ejA<O9JfPCLnvJ6%AQe+y`@Z$Jv!qX}o#j3hfGO@eCDJ$OES4h-r_)Mx_Lp+NO-)2Sl^>vwJ-jmlN2g#U0(R@KQ7R>?Is>4nnIgG|mVo6@q5fj}igSkdaDVHRkW4MUBGMt$p4VomJQG-+P%*b)tF63Fw@z&fyo`_N63cL^GiIeie#fqcSsIfM3#LM<)m$szAbZR-il&wmKH_1~X&gSkB8CQjPrXH&qpSLLwk`TZMFXV$N+RO8@YPMyW!LXC78a1(3$CARWDb#O<&?x^>Iv+)2&i7<a8HDxaV;WVpm1P0#MVL-sgMz_rY}?U+C9M~2ydkj+gGF*s(i2`P8q1mPm~bv*4Xb>F4=cm+mtqH~Z$&WoVu~Op9f~ma$_)!g-N`GVgs4GuQ-NKBhgO=T@p3hZ@z)70YjR`91KMI5wF6M0wN3bUd|n(xA)bC|R~S5CC1tp9pn0v#i^fok*`#kH*T9>tnrw*L{r}QG>Up(-TGusDKjb8ra|xvE5BA`fbA#1=q^dV-XBf|0e-G}x8$=?9q02-J4LSE=ra=rOgf#d!#iRPBC%j{WXjThg9)-`j;$#pEz%OR&@j~ARug#S!g9;jzcDU3b9fqE|k)dZ7h$2-(Z<Ha$&>Rt7EMaip9Mv<2x2U<2tC&(+nhN~W^H-UBre_D$Br{R?C%OWWh{HdHPDJDz1N-2ov3kZR0a6ENuBCzO4D{asI$O{WF7S>@8?Y9KSs3pE1+VDv01G4>4~?Jw3ZSiR&OQ^Ho05`3Llg>Da3`Bci^xmo0QUg#08pmH7a0s{56BatCR%+^0NOZc4zMw37w7`DOY(QL^?f{c$>d2`ahG8<9Rn0N(*ay(4^d#&&wbk}8{l5Sj=jpb^YU#ds<KSG6_x0FH_pbx2Yg_c)PciFUuhK!JLHr`=?bpHxhHq3^MGxxl*?n%XqL<rH+<8-ZMLuMr49sF@~#h43L?599Y-d_szNkV2;NN3{%kpzlRvif->U&C<1=!ZEw`p+mY%LXe=pg+?Y35z@98Gf49-=YtdhB7{SsyEcIlie>5j?`J)NzTU;$^Ze`I?Jfwz0}b!K+!d*~Z3O<%Li#*TfzsrL7?a+auSzeM5~4Pi*0q@T6ALl%51EBOg~q?0xRbei%m`$D7>X$+tOqAGBLMTAZBj{LOTNT#<Q0Y0wl0ox-ppSd9bVbFf8AKquWHxZEzRRAOv`g3wtmnkU^M>ENhG9C|RI0?gvctsv4<3WY+a8|@Y3@4WbOmzXF3Srsxyq0o#Jj=`6;hBJ0kOwDdG)acjCazMVz|5q$@WBXzB3DNzUW>k`xHuB=TQUbF!1nLqOMmlfJ&5jGwU%;qB>%^}LSiN}%uuG{{wb}`Q<6y7VTw4&aWHsfcQ%&IR6_I!F))sIkNzUbAHC*wMWDdFOu3vYIZiy=WGfxvB$n1S0pWC56#~P<kY^bN1KXkO%NCnmg<E5R5AE{+K?$V>yj*A;D_-d97AUbfcx02vNU%aU+D<KHVgHt(Dw+=RXX;~Zb(N^L$z*-2PH*Xny2`uLKvat&69J$Kyv-Y_22+C)5)-Tz7Ae!i3uP0A-}5~_ZAEJQT6xZl!hb2Wt%N_KF{W~3r+6e+PAr$($m9KA!i|~Q*mYyfDRL^~+trg7(Gkw#+UO2Ls$3ux*fo9oaWlPWB2X+7i))QSp>U>GVWW`OMf=WZgZa6@2Vf%=7pkcWkj2KL`pe2P?K$y}FI=Z)l8aucyrx4FSea5!Cy$0s3_fVaMXEpy5iT$=iUN9@jjA#0WUg5KGkfXIycpt8o25Rs{L7FrVwbNztRRU74v<&VL`gNzG<9>N#`99jXkb1olRg*?g&7}}`9K>mA1I@NnGa$no}K=)(JD+y-;LO%j_xhBcy2DVEhT6^R*?i;5;W7eHKY-KbDH^l67eLKUH*{UWoQ|gzeaR(&x?0CvYEaR0BOHD07<>3QeBz|ic}<}l{AqqUl6WRdbIGFx7oOEHvHOl;x3cEq0EI&>)vIoyzCGt=+^LciMp)B^o^CqK>_1X02~sMPh<jtOeQHgroa!|b+L4I@ntq7Q-~MZp52!1Yyunkff!M(notmo{>%&VjIMooC~_Pqq!8#Q_y}mGK5R6RCanwovbfMFjR>&M2d-Gr_(yL#Em(vy8tYRF=$uGmc1bHG(OJ+)f<bSr^wc1@^XQ*}g6(n(g@;ZgfN1q4N#lIqLgjy;Bt8Alw65H0EW}RZnS8k)KLLS|KltpfsO(36%%4sdkK|kXwD3z{&ppOhCQgx9K}K^6tdw}F!;D#mN1PN{GbU)tuyOT37}H;L0OVv5i1PxcL7B4Gl{8kB-2dn;LJKH2cWJq&cimhKhmnd*L^N(;WdVHOU;2He<ZseUnJms9TqH^dgMbl(kO8_OOj}a&1l}VcLWC$00U^1%@nsXpYZ8djA3uLdHy*wKBoIK#LXv`7`Yg4aXU)T*u}W)(X4Km#)v?QC&c;X^1yOUYRZ|dwk7ESMYg5md6ss^e88%5V%C=(7?rc9f?N}a2KFX;ytbwGk#aM$~QF)giX=dpQgDXBvO%&)L1tgEb8dJ^lb${q9Av`2kAd#_*PkeAgIG91WA+a;3kU-;SV1XYwE900y3r?g#CDH54f09>J{`6E7j|=q-w*C|(#Q7I#`b>$gt?8&jbOGsvJ)z4B05W47$!DsS<JgG3N;XIvrT>p5yolM94q=t2q7LiQW4a8UuS7ac=mn*=KS<yiu1t37mftV+d6$R^rJHNiB{q;sU#1MEquuNjAHnBq*Nv}ai96luuAK}wqcBCagRA1pfEl<IvnpB(5oAdFp~HxASIl;5fiwj?ukH`VOF%3kiU)A!+mu(ET9V{3MPUF$Gt%;AVqN67-Uq7bOXrF-<(^U5^?}J`r<TP^73Z&qUGF&eRQB2>?Vyq?(cx<$Hk@ngm_8-9u4{Rec>h1c^CTq<lh!!3BIyJh6ICH+@;p~2pRf?Pc=CuaV=V!5yeVBU1+if50MZ#OnF(VEl=%{Dul#Lk+eNG#W}cp^E!xi^tKg`=cqC^o<0uFW+@{pjeLh=;nIds1w{=PZ?hxQ~G2sadMJjAZ_OodSg?jqgG%bpJ>XA-CxfRAesDVuok*e~1caUE&ihV?(H_r)jVFF3rI78+az(AA(wjy#u;@pKl@^2rcHkC?YdengirR*U#5fp%5!ZRajV$gAeB{GzMu>J=N<y&DM9k|ZhB?TrlF1qpVm-P6Tj6!B4zIcWKOg@5qk<M`H(D|cwunPtB^?ALhCj8#rl-J^J^1FV1nqyGh!GMDSlt;9_1@-^5%dFV=*NoD1lU7K^*q&do$mVw-66Q_3M{5!$S~LK|slgi@j$7;jvUEFD%F%OfoG2krqp!(mVl+ceM-TiVJa=2aK<36|rJU!0mv!)ok-)JK>W?$cP!+ZNxRml^kI;rN_O(_r4ij5*U1d`~s29=ym5`Ip%6yq-_Aro{3AdAW3^TsdM^!g=Qe@RP?Ii>5vmbStb0813b4VP^Mo$9D*g2W9o)fr6o$XK<Z=kOgSj@7@gfqf@$R`TM0uuTW+Ou{5MW)aI|4gkVFj07BlbW_0Bz5Oci_#AMxgb`7><{{E*O>$O(oi#0{ZP%0aK&}Igq8%R+m2fXj2Ji<ke)d5NqlQteJttF(ohlMs4mXsDY9Fsgr^%k1B&kQbNa?C{paxrd)luLZV+JCeXBe_*!*?9g$z{j=nu_QGzpZ-vC#gYBj6iNigfo&;$|O8h~GyWwv?4xPp%7SW>Lax>^y^V3f~dOua$(BKsX<*lW$yx%jkRIhR(UD10<%DPuzoSIJ}KOTcq0*+b1*IcLut<i1hn6_iU_B6gWdfQEA8pu21H~ABL!B`DK=?ukeVG&(5eab_VM8Stk!GC0zXxh#$vJuHR|MdEj#deNG?!4<_vv?)cF@yT=^1C3;!yhwT+0M52Oz&=zv`$$FML{1nw!<6??BIYvz?Z|IWag>zuck6ysLP?(lKYrF<Pj_m_A*R#2X=nz%tmE~oyH@<@swYgH)OTK$H;WDK1p&MpwC_BOEnZstnPhL5>G>ui#8(L~waGOOUJ72$O9LP3S?;fW%D%eqzZxm5w75r7IN3asTaoSKXr8Vw&{UzAiz#OyaE(-~wge?D`F)*`jo?==pp-0bLP<Vs%@bzphw@wuC;>3Nh15ti!?*zPA;5CmJ3CrL%y9DJ<fqy|M>7-{Ke>wT5`1DWLIqj+H;eMBgWlbjRU<~CO^+zT+ZY8}jH1`;`1||e@9YQE?v&p1jeA$B>wy#FY6;2*4lL`<)k-~dZTVsi};&py<N({AN!CRE6OMmtrW0st1w(Dl^9jz=dVz3?>K$2R|wG)7bknQcy62m)S^3{fO>O`{8(xj@~MSdM?!;?GRroaF<4bvJ9)8LTu=FRm<Ph}F{EbJ1?Ya_SHWJ7~`(9YVBY3r7DUuo<<>|pwT(=>QlBQ9Y!3>HT~icSq>w<!*tZ?TXs#X|BQmINGKXx?hkR1<KRc+xUU29Rl)aO#l2WR2v$_lyV`@-Uw~{;kE;>H$31HLECZ`5H2x<Qq&p7k)d5A?l*O3J`u0meG_mA*vcu$RA(@Y4n5`Y9q>F|41?F!72YK;6&*ae{yxOWP*Wvuq#W!AZ%w4YSfcD4-{+BDHC3Ih{7AY5aB`CPP~3N77uCt9J;NJBJ%yyBpKPt0f~3yZWm3<9Fy+8oVQHs7J5lTg>1qrZsS)E8$ht4P&~EE|61|_wAeEbfD7B;hJQK=VgaL!=&eQgZbMQk!<ncKLa_u^b_H4OJriE${+v0JU`q}o<w}bKT>lxhUII8~w7kJnj}pZG$RjO4jw#XbJmO%=jyHC;W5YwCwNhAhW6ecRfskwGDfTi;m)C@GZcwfwo)JpKT_ZpSUvK{^!U`d3s9|kZ{)qIfOCYw2m!E?YBC#uu%MwQZIy<=txMDzTD`ArkB4b;!4HzNRkHL;E3YYR<P88(%Q@`lEaswqyf#%TC>_DdwJVtFn`J!-gj-Wa><m}G?m`%Emnj)O=^ip8?Z5>FY@$?YSTA#8rGm{3EKq0UtUPM?>)y%nSz})C{F{4lFF`4zyN<eM-JPCli?LZZOU&QJDgg97hH_Z}rSw(Uq)$Wzpg#IwQnQJK$8GgOk`sz|_j$;vwth0Vl;uqx3h0<2TX?UY(()nw8JJGVs7@5bBC~{9F5a^2>=~Vii-x&&vn5|7|A(aNCnR2mTGJBmX^bF#$C9cG7kymtHhYH`6&yUZcVS9Ff)5Ot;jytUJM{(6f*8j^RvYO;^5Y2F+&E~-*{Qb!QZz#y^uE!pv2O!+t14v_t)oLs5ROkh&PjVmJE~OJ<n#p_)PjU3<Gdr_m?tDVw=^<&$t?SAJZFOTR5b#aJI|>oL%>Rh~IK^a%wI)aCa*mmxt)tz|AG_stOwsVB*9$Lsg1sjoxTSt2ZA!i#rXwwW1pTn%9nOk3oR2UVhf)~cIdK9r?6SVCkIubrEPN|`Q2(CZb>i9$MKnENbkUTI9Y|GS?JyGbv`^mze+-BnEtxjp_|f-StN&YYL*5`!1P=GyF%fuZ4#;dEUirl@h>u*^M$TAc1y0!xYK-Wh$x)&1Uwbn-n}x9bLuPU@?*ob1BgGdaUhb+GF+|kJVFmBn9(V=Q6J1bFgx<9-IG!F|kd#C`PSfB~Lk;_b7d=0=1x@7G%rZ`>(4j}?Ka#-*&$U)(K{?3`&V*_^o_4#|%mgi7forNTZmoL=Jz@P;)c?E)MjvfR?R5go=nI!Z63mJQKwW8#h$0dsF7s6Y_w#!XiMa(9Dy~xHW;fa{M^&^t`F9@vK}sqaQ`5d??3+_(x)b|J*6NqPP^lmV6f~s(d2G8_3iaYEa#c4kTh-{3Q29WJ<+7D7jigSmw&{8h71&w-x2T?c8U9;aXQFB<^0`|^ZRLMuXr6Kw+jLWM9UE#cm>c_bxu;D)?GGd;>sb&s$?ZLQSho~wNR-Pu%z-da8N?1HGbfS6-U22``b?k9_Y!XJ=657b42bzmwSb0jhPJ2{5B(FyD=yR8X!sl%kEIDol}?Y$kXf^=xDtrsVd*$gcJyU4r9ys{J4k30K-i2hecDZ9mfEy$Ok^-r=CxKG<0WZtQp^j5P3HBNlF*@ye`Nc78i0bnn;kg$EZQ8;b8C0qn{-kk8bmC@|D8_i%XXUF#?a<uRlE97coJ1BZSqr3dqVLq=_{4N3pCgWeByYTac9212ufw<&i5eWj1}5GyOr6=8ofvKU@3{(1*;14`ooc~n!<cNXQtXFzDObvTp`WRY~$-6vcv}lZHDRb8^F!3k+<Ql#Zs^;^wmVR==NZM7;Q_wLWXp=gVC-lB|I0zKlI&ONPyRU{JmoQMRl&1Tu+=F3te$0N9ij8=aBo+-=@(&bc<cr_WZ0_r9dWSvaE_suST!l<~!#{y-H+D;B!;tG6a0!*o2~SgO%$Q@m0#g0~J`%NDK=~+K$Mbno(&Tu=XX1nSE}B?pgy%ru-dZ>G`wRMLqBC;uk^eX2Lo+kP~2VH0i}?x5e&LUBcUzRy@1i5r7lCVGA38gN+qx#Ir|F)Tmu`;{zGr7>%ME2XT!krQ7a7C=-i(&CuEk?|~l_9SZdBbX!4mFNUr<>Or~Edq+-G{xEMaT}f{D5uLYvHz|F%IcQPtLY7PZ=SAhkRJPh<mw4+Z0$)Hb!ZJuFUXfo}0x3YnqLD}aKqS`iY}35-)do+S1rN;9bRSOF?9625&SE<aaIr0Y6uRr7FMEHQx9`qRlAecg7<{tBPf>NS)la_~9xxbUVxZj!RB^{HIs<4LY_Yq^2CGx?4ZX3TW5*b$Mk4J1dGZI!$G}BPjM&(Yo6c#s*_RY_YYE+8Cj}8VYHK@)v}mDc^@fE;{rx@JUID$)omFf1i87R#bSq$>%%b{+xV+hXEaVD3ax2#KtCH}+9{F5An&?gdT0PdBe$76pCk97U!pE{)7(!oH;}Kmiv#>HAlqG3(Cg)8yA|`?A&H|%B0)@w*>9?t22(HAhwPdC}-Jeu+47O&1>Cb@RY6^b8Z_T9>BtL)Sf{5EK!)JoRJBa81gIQS-*oI*iZzYNwRy({&&fyO9bb{wHW=6tW8elrVMPLL)rKHJr)t9T9A=J+!dtFv^%?4(jZD8y_H;uy<IL<y^2Hm|J7bAr^4*69(*-2w7hTp*~^H+5wMt@Nr?em|7LX(*VDKJvvqs!0u?^ZkheKA(sCv-x}6|y_x9x)S8Wr#M4Si^b!N(>Un@^mQUHCdxnDm+LuXPs^~8>4Q*4S2v%YjfTQbCry2k6J`2Zz>%mw3WmMlP&14P4}ch=CX=yY(uG@2@tPSfrqqS$rnqsgZDogM}R-UCMj(Q2STY>b0e)MA?23y+|7ukx?ymK$$H5?_<&9vcE~UhZ2DFs*REPo3As2$ecpOT=at|ozhcbGGaJsILulUres;`|M^9#Y9CO7xWMLK$s3Y=y`>T<{GTpv~-AuDnv=`nE=n@g(SxXiUBC18i9z$19%ktl0#O4Et5|MPzN&-{EO4IqFgF*&!7);HBJ^eBP5WqVMJ_N^EKp8o0SS32*Nzzww@NJ$aV{%Asbgk6QRW;4UNe%|YnkbT%0ude7n^>VcRW06v`<fwWO-@7dV*!da4k!9wi+s2S8w<d50;!PK4@8Zrl*3u!z+E*&dPvLRsBA8-l!ErB-|m}@wwS9;CTX5l;SzC_yxl~D6O$$Yemk|s-F$)R3nCxdJyFuJ|8_(GCEi(HaSu_DKS2)KY6VA*1XGZmf81d&+m^4Kl6GY@G?s$E9wqDuR3u>l<@Qo!ixB!A+Ro~Mjl43I2FM@&xcRdhwFSpqP)m0Sl6W%#8-71^^-=ATvqIb!k0BL$REl#cP@>dJpJi|YT|b@7<U*HI{k=_c-UhTIjZm?iFY|ST`RtrpqUI_@L%YR6(vcCo`R3F*SK{{JWGks^+|v%?VJWP71Z=)PH3oP(M(qcoMf^hk{Y=&ek&+B*%J%0S(<iwK@U{$p8F+ajc5}EX)11y&V92B_!09`gHseusaQ`qiNLq}bY|Kd7HgaJA*cc$}(LIf`7K`w0Gu!S@X8^Yj=(Sd39+S&b>>@McP6P)VT6xYyE`)a_En;pNamQrtFcxW~`wiZfM!@WZIzF~f{u*Fl){*G{JSM)0n*yUQeQL4~Sv$ok4qt)h08Lsh5EUruJwQ2u*01j(=LBYgAabgNbm!)7_Vdsktss+h!b858>!^||Vi3uZnOnNPGrTS^RvIQ9gfQt&?>&d>yH)3^jEm1~O(NMp^vw1R(G^yu@&pEo>MGNc5W|8-gq@XnLWVdH5HD9BujQQJpvXbq&?>2Tvj>UcAv27;`08D#C2em+R}YFmC~AWO#m=UNlE;X%pcr&$$=m<t_C@!svCpH<$ywu@7jm}o?lnA>Wu@jF6Fw;FCL=0NYEJF!AQMC`)%Q*8ZsK)hRm`hP*#T|6*ODgG$OGp`w<h|8|MB4|jpcSrlw*evGM~%};#E;E(4EJFXL^}OQXILR&W+Pow!sWc`q@XxOB2eFHn~yEB7V04oWZoM->s51Zugdt+@7Wjp3K9m5{O3><TH5hT-p;~tKrt9k?d`xxH-hltUCpN0O&YvEQB`Z|GFY7=*IAkLI6%Zm+bSIhN5R*+~BEwKd2~qY;xNq3Mxer+*vH%07kpu=X7_8RGmx8PY()_3J=LG4@@`%BFVbtBtHbASGD4^hElr^N&r9?phMy}(Nip~*9uVq2S_l5LTSbOUp6;Sm&Y>Pvt(Cu*fqnG1yULMUOGU7;H9BZACGQ&xSjm+BDI;0eo2;bUIg-wN>Yq?1<B7onT^`6sd~7bd+WQv3O4&zVNztzVMmoBkmrV0BwVyAf?=!E8U~dW0hkK0DCE+<s;%?P%)x~$@l$8>e#>37y2rbA?Hktso`6~G?Eh0XE1TdA#nz+7uH;wfa}kE$xohJ{bmN)3M`jqCe>1fLaRE+fc!Vkoso{f(zNH>g(;^>d11J_qvJ9p6(VB2?>Vo0~8bJPi3@lz<W7X6UjX!jl_8xqNryVT)(BR22Y;11UFH}ET23-~htm)dxxT+9<hn>lP#P?1zhPB)f#9nPcZyWykJ*~sIq*2DOyvvGJ0$N*-ji!_KjPNED(==m&5874V`*Qcap$&c3C|D}-Zw;c$N_CjGeSt>8*ZA8-J=FdvSEgH9QgrsVwKKU<2;k^o-L65`@K6oOhd%nm(S<P@x{`r;%28w(6k)*W=-i;%l?POIm(HUyQd;AQFXHx>br|#qb4Trlbdj1(AT!6A!WXTM8x>hGu5!rIJYG3l^8q#OPC0*`5P<!M<fhUrmjE)oXVm>p8`x@>G<jp>cdb3dV6Im<y1ATK{*Mp`mZK=oe-JdB_Bj>CE+GV2xrE>@qXGEm3-QT(1{=by0MUo)T7N$h>6X?%;`&4b`Q`9vFx}!sv)OClcMi8rdf#O16^I05n^=~gm^RM9`0fNK^l!|SLPx09XgW&d5UIWT2-O98_<cfm2XFv;w)=a~Y+YzQZ=katcV9HTo#RRrewP{tlL@)#e_*{nb<H1R|3QULzLVV*pe|AkS@BJu8r$!|a{TrmL;;WC!;wZ5Jp?th5g9$3E9%f)Wo3eUN(H9@oi!>9q+`qoG6$To<brTwplu(m+%6t_skQdSRX97DTm!CvKwvMRXKC*y*glN$0YKl9mJ~FiRJK#%6V10&ZYd!^&~Lq&1$8C3Vng;$%Q(}t+;9H7XH`mHogN8C<R;K($YZT4%Q1m+EwDk?a+gt&a1{gD1FIp*%}^KNXb#*QmjlS?8U(^z)kRNkHROZDtiJ1u<=YrUW{a2Pogdy-WKav=;sDlGXPrAHVNC5XhnP&I>hvJrp^SdLY)9m#JSxJIcp<bgZVc(3&wc3?EhVc1ewjttByM1jxB>JT0$RkNAUPn5C^-NU0t6wy0I*T10nah(-nK+-W=Bh7D#v6mU}^25wh}@}3Tl8&Nl8iCD#;T3rAPt*YXI{F0_*|!0o$m!Ou~L3sX<5jl7z>5Iqd~gQ=|L{N_{+4N+?%*pHIA9mu1rDLXt-g`K7hC&ANkw4>li{=z*KPhkgm=Wk&=`lmpC}`&VJ6pGVhTqt2EM5+3;)JhZgyj5tozU?MWn6BQH6mve4#M0#;3wiMgQczEF85Rsu_V{L43T*RqxCYZ2*IZg*8QI8Rpj>O8AixL>Y;5HG9gtfuehO@zd(m*hjCbA+JjwXar&4-4DQVD?oM8t37895dmB<(~?VsY{2U8{*5oRcmg9>^@ngw@D$)^a=|xLDPdvTCxH8Yb^9W6*Ci^NI?45p}secj=~T{-64CaEp=U*e&{Jn)dyiSb*(p!F1jpNB9s|OMi=T9WXn;0~{DQP;fDK3+-dEBM!OEFt$``Reh1&l^oeub{J94|C4AV>X2#I4a(M4v}mAk0GmwBi5v~X-b3iSpD8(G(8RsBnql7j$kj&12(FSS9*S3sD0aUc*`c}~A~fsb1y!s<Evfx=JYyWpzS7rHAxbP8HYm1aq#s%`5GN+F$3zz4K!tb=vWcyMGWJpy>;VTN8!6*8#TGns{YWP^!^TcoES&~e9Z5#+<rjHHXQ$3;X>8Zhh#T3R%n}@^u$1@OvD_1&!lHXP1qK7sG$4$FAJYKeCg_#29#%7ZV1^^S9iv`qdTb6y=BeU7p07_vs8T!CulGvxD7YOHA(JzYq5M%Of2ge#m&f*ktoFg=YUwjEB?{ub-U(0o8Ye{`M@YZbP{Fd{8zC}@X-W`gOWTdVovqKVXKB(;ccxAsK|Mjx^XKON!}>sMN>^SN>DkM#hdmlRYpwObtaK@(Phd82To@UOn^fOOK<LU0z`<ZRO+Qf%V9{Bhc>?7fC;rqD!&9ZXnUqQD_;{Q@6ggSslSv{<QG*&j?^^YdbPG&EkwaFS-!fFTZRvi8<>4oa_79a;aakCAq-@#Ah_?_&R#mm;>qGvlF5R4|^h6CgEEAv2;9X4AXbmvV^lD~goqUt+b{}nC2z8rYQ<l1UjrUQ>>Sf(z{`ureP-dg8%>rStUGpP#uFvQFdwpY#_c^z*z-6e8&(k(E5)cq#Pqg#N1<JZ<5TP)6pX(`1S;Pk1Th7NuvC;IsSBFA^tcFNytjw$#Ml52BCG+I_8L`|{WKTb33-iIz(728wR~KHR2&ndrH9g>kVFeVdjb^LpOi+WAd3l5LxVqH(aAT8xn3IBF{9j3DPnhj`^qlCbiV^POh7A}*4RA>$lMExFE)g_BQY?!Uz`|*u?noR(gas%vCUx*g(1brzvdjsc8|1kXPT$g`r6<kZInlAZ+4GWZ)4Z=!)nhSzzFvme+)Bczk$&HOe61a7;sT8gei>mf8H*@vJ|^T(dNREu%f;QMb7?lci^<-8Dv=m2ca_W^`pnFB--<ESt7h|k!w3stlM}W}RnmKp$_|-NeR@3x5q&An*OlIXkvcZHdhM3l#(VmVZC!Dx#L1vQ1vV8Arr7r=LUQS6v$>T=DXS@$4o$-G+$x_9`R-z9XWrlbQ>rKNvHrbbbzU=2zw#oCG9VFD&8Tj^BWaQhwAl!$je07f{A^Fx%;dfedA|JBmZAjx+9BRzAMr<TG&zIfO92=Ob-|?!ek6V{F1BmikysqjVwb_x!A#x$z4q+rRM`3AeHaKl4M80_`)Oi~-dI&9O-x>1<_DqO#eL0uCKITk*XbFnPjZ4HmL92nn%bnVtB^mP-ApGcEpzJg4Pp)bPab;hc9b}mws$%}6Ng%dE@f2Y;lhOr7ZisLs6v@sK!9)op-E(b3z(;iZ5tI5hG8l+7Z4)r0s_Z_)fA9I1!^i4M^z#|DvI$400LvGU|cLju&p>1^-!@;aa0Ed1TsJm7SJO*XFIaoR&**P3W^7VO%jRZfQk2M?ADmKPiv#20fE_wZMANuLW7I|AdNE>91zJvB!R%$Bvi~Mr{=>v=VW~C<?zk`9hMCZb#WGWEE+6|;yB6zQNV<{I1&*F&RHxHmIen8>L?u-4Cy?03_!<$#l!@}m^u{)DByqqj0y@VfdTS#<v!Cx&#2uZNt#6awBILL>SVLQmD&49{w*O~&x1YK-Y>SNnVF62t*dooE%oD2dM>hL_0CV_)NVX|c6BB8ZG%1GX4NR4^hM;Gz=)fhDaqx%9-HL9-CZeSjhT^Q%vRgDQ^c4=nR}TsY%t=b82Xzjh5<XQ^>7hLB+$UDr`=5k02augnE4TA790mc*4!+;WoE43H88NR50Zzq+GK5O=Mqk>S}MbIDd@X%@tBh|-*zMM*SFdqKPU6wSooDT>T7l_Adtz`%r*=8)>S?@V33HG#W@lSqlFd{ta~y^9x+Rjq|>9xF!NSMd-~K;GU)Q?vlczYMQtt!u(RnRBl0>^XZG?L>io&sGO4S0si!sb*iSJV=WLFU2~Lwy1x4vCh7U1kS(2D!vp*lHNl>IwPmxAeV@L-#?4rqrJ!lwa*aeeK(=dtnfME|HB#yXnF%DiVcCqjQ6B4oxDz)sxBXYk$`$QEDr4O@lqKB=`{q60(=4^|LjgM>k_WN%;Gj8<729<?|A*2<;EWNbEoOau>_%;~_12Kg8n1I1TAb>m(6zMjzhDJ)8=iV$EVrAn01($KG^i`~MMg%$%6JY=p4iApR;eb3IQWdGgJm<nIPw(p^kt?CM{R*j^i9N^T|JLOY`I)D4Y49k4X1xHTJsfHdFl<{`)+7A+yKC@%cC-p0p(U={NK2s?6-!z8yRzJe!0Kfn+R7>Y2^@zqrWS2yULuGRh6Uwrk`g7+Nv${$S)k&@ajjy3RM68`a{nBP*;&9r$B{TYRpM+_?py_B`qjERqX7!0e{VRuF}*jSs6R^sT)H75+S3e4C*yedK`S^383#G)Gn1;S+r4SHi&^Pn3;1hzfb#x#fu;Uf-|ZXVd0F<r<v-c55W1<ZV^nbmo~Q`9d=)%dT!64NKb~vr3@(Zd6T9f|_hOdE6y5-N9B(Z=7Xg6?x~Pt1H=I3~)V5S396f}{1hyGm7F?x#{<)ABwe*jiag1eC#m$$$`kP8AVau9(TVsApKXW7SK59<KOiI5%fb=o4B+-Brn1iC}^~9+{#*;<3Af#al4LK+-p67Cu$BA1E_}Ibw&U4ec1f3TI2b+xAd-=kxsNP-Q(ipbFj(nPU41e+APK!>4#uZh#b=%Gt)y4giawX2RzX`0|ztAapBan2TTf5hlnZ{%Q&IwGOs5$RUfRHH6J8FHO=P^h=Hf=Mgf}Gyf(q}b14buR!G!6RpPGs@}$%wNf{dVyshAS6?5s%`%9DTzPx7yXpt??43gKAyFs&~=Yj7-eJ1O2LY@XJP|uiYIeqD6PhrLcOxj~tNKhc6MO{L~iLM8-R;o=@B+-2ZYTdsfvvL%}^O+?C`X*n0knm|A&8HDjS4lrLk>1|A%a5W6iPgV!+uGsRpJGawU#^rq*F!c<6DAkj`3`4%>d%ir&mj&pYzmylnR4ociaAYA`18T{8K>08`fN#lOc0CBj;!y~2NG_R~7jCw(u6Yi0yfs#3I8|6$Bx^P7T92xGk{yw7QmM1wXjcRbOq7h6$^+JRzctLEMJBKrMAbejMT(oyIhBvQ;83Fcvs^kO~VA+YP0B$B(lg_svvj4+k7ZU$2u%OmHiqJE)(8us1{NzTV!yW`Io{vV8sY0j^s`|W=9LzDKF_eE>I*9Et+o+{YzjDMGMga36I0U@4L{C?Mg!J!tcq2HF%EJ^dp|hen_9jr}0@y4%N(FeO@6d1bcpvE8=aMsm)`N;KH}&0n0EGfhR7E-51ubJS&=}cRoV^ff+r5X;D{h`31CimhRP^Lu5KG&aCD{QQw9YtUvN)<%m_fQgKUrKe-{d@wLu5-9yGrs&q{8$mS*)#$nD#1*G14MG;jxpO+tYlH`ezX{!cPxvj2r9Bv}?5`FSjnZ?{A@PstZdJqJ1*{?;{r>B6Ig6<?wkn>g5@^W*f0RnjCR*CP&=79z`%d$j+_}`lNxSyh9#(0gqrI)8oXdoAo$3y=Xp{kV|ERX*nDETq!UtcD>r?yMua%x*$H=x@VG}RveE8TV=?^Ixtej%k=y*0Q*iP;f`7S1e=b{MN%q+;g0KFatcc5@M0_&vCkZ*$7MM!SS$xgW)^llmnI^5g7%lGbi?IQmPrLMKE*Wl3dj9*Qy|kO5W+vqc_TcGBBX^iF%5SdCq;EJ0v&ppZ>(!DN(xx19cFzNC&QE3_=*(r?mSowD|*YdlPM122WPDe-~{Tjr|USX=J_B3JPXO)S(@Uv7UL0A;r@lyvaww)qPOoli>~~*Qe?&$ai%oD!?A%~)<pUhSu7;w{7Y7!P#u%7ruD><rnN=?C1A3&nV*cgg=7*$(-7(>$dmH{qHH+5<H~gs96Qb591`-cm=)S?3Q1A$<}@ZjVfh-WpXYNwgDl>D4T>_N%c0I;AIaSN1%v|#qo~F%hBI)r@^2lD?z}{RyPsUEacH0(QMvBcvNpZB^-rUL%!arJ6$X-0hw$Nd3fNV|$ZcKPJ^$%|%rH+*B^RmkPa;vRWiuQKU5fF~l95f7@eV6To~l|E*RrSAEaDg&;>BeiB}JgNjvf#HgpFAGpRm;u4oE9CsUy@)Z)#deTx%C@I4gzCbSt*~76`pdm12=5Vqe?k&115}RGr>{`2;O3z0COo$bTnpgnk>FpsesnNtTsp&y6%HxFJeIVdrKX%3i|CR*z+g0}*nLL$eylu`CIH!PcAwHKglCfd%TK)HVa9(Un4cbTp$`{r0WBVnt@|O-@n8UY~5j(=Z*hTVYnA$End~oD8BMxF204t4=%1z=<?v^_;oV_*ij;wva3aPY&Z8*}wL23rur9-vxqP0V4k&1o-;nE*?{l=v@S>w5I04y&kKkXyoQm5Dkk!bsOoZ+(DyqhN}Cg%xO{jB*e|-y*L1aIO%8E88m6#dCmO=s=#@4C?X>4*ENHHMPIe1Yos7<dX%ABYbiyxA|uUJCPOVOXtuO}tta{d(9-23kMq1@w?z~XvCHd3s#bbNXcfH7_$zjQgzY02e>9x55_q!ISn*LDfd&N2qeAhq$a#8)yQZars6{JnM(U?Ug_5Z<T?YgPkSHmycW$_VmGZ(vh;%>Mj(7H%<2EN@Zwq9Ry$ir#YB!xo5`t$60#-;9)O6rYG7FJd7|KWl`thA7x1HbuxMZze5LCU1`oHxo!dBXDMTb_^H(1Ov8lug8l18O+fG~iOOP20Ii$=yhz;`8}|BaGt&*xWXU_uF8QAng=R!@#m0b3!lJ(W6M(QJnW3eZ24v9#mRF0!#!iO=0P!3#SWaWRly=X=yF2tVAU7`X}T7U*=eABcAQdIk_><oOHO@3O}KCM{0yKe+n#%CKMO3Wcpu@cKWb5RcKa##7IH*syL9BW(OIBaPcvg48_2IC~3oJM9@P;%O-lKAodh2$uyn=?}v7c8j)ZMp)=7c~c-+k^QbVx7oq?pWwPZbFI`6GvE6As3h!95s0`{Y9!2i%EHTC`g4Vp;$!@!@*pe!vga&p?g-Y&`Qx1}&UhUq&d7O<@Cfl{Gdu|8iT<xS<huX*vqp$fsMwL=B{FoT^%ulj2o52xI81OTm+^8q<s|ejIQW=N7`SG(Dr2FnZ8*LWaMWOfdH~aKfnBzU`YB+le~75M<1>j2*{`)n)AwOdmn;G5j?_U3!A>AwM4!g7)}1ro65D8l$$yGg(DrY45|hzZMX1m{(2i|b5h^A^VS3QOEo$4c(8{#fM0J5e7eD<Yse3p_=5WD(rx0Mwnx{OuNR@oU5xMA=q*)^RFWP(#W(TAU(N>4qM96PhRA@#6mKixHN19oEz-(J8h(YQC?=&3JPC`jJZ7RHa(q~qOyMS3RF{!QJ4jXz>LW!^_o1V$?J$ftA?7%o~AbhX8{nepers|+}=sqD(Kl(cfNpKg;cRaOXraS0gRQ_}u4*}PptD{#PPty~wGViq%&=9(~ksKywUV*tE@CRfK&7Q(M!WFn1;`{>Ce9rmLBIy=sKIKPINGf_65W54h%H!n*|Lv~37_P}5%8Ow6yCo!kWS{ZZlpBJ?=ya5>wza4m@0YC}hPsLf7T+wo@$$)ZnATI=X(Q}U2=iM%6L_}#%JxPyS6aC|?Bnfi6UJSk1yPaq)$F75`G@~c{Wf`ijCuXS{xu2+Ne1u+Z7&N*kpvUI_wD7AQaqfFDDV^QHCMlY0<Z2=jL02+aZPhk9W%c|s_nHuWi^*$<Xfx>w&od5Tk+26OZhS<j*#<~FhW>DD6k-$uIVv`<HR91Dpbq?_VLucL54}JJ4s3M4S&%ri0S~hU@dfE0{X8BSrw2DtNP*<A^TuLbRIFrxe*!a$pJ`x_i^qpEse|2xR3btp!LB&^_sMS#XEvGlFV0eM+LazhW!G$X5Gg%IWO^j#v@a0Uef`z0X|vf#Zkpo8j0B;5LrquFngz=>wAeYLQ}}YPi(v<b$+R;m+t2;Kq2T<{GK6ApVbxB$PaKxpgRP{2Uapg^a53EjVF5~*H!U#wML8V&tv(cK+);Nc5(<CxAhs4T^Jo92S=nnB%3*4K$%nrV3U*@z#D8@#dO9xM}e)eJsH>olIkxim`wuW0V5_?c=sFq<ywZEr~fx|o?g0g84viq8ZR@KNk6}D3yQ$Up5iNu%)>39sp}?_``s4QKUQHfd`CAP%0DC@3jgIYUmPh*xlqm+yoGq+bmS^pkKj1M0cHXY=ebrUtv`UetHH%-4|$cMS?yjGH-bSudLY!YQa+|nv1VTe|1LcxOQ$D7v}=IfB8aGTE-&%oQ&Dpo@?4k<${Ft^F$Srrtml@6y+OK<M~hdLm$)e05JvDYTs&ycJke|2!tccWe*YZlJ*$*Wzlb>iUHt{#zX2rIMLnF-1>>TTm}UK;!j~fBtXk*EQe$5s+Jh$z1q~ov$2lB>x{s_R_I;UUssAyP_SPjr|KP1W3k-_dNp=xEcf~jt_-8c?B^FJj9yH$)2+edA@k*HX!6Q%|VZJxgK66}ZJN#X5i|e5!oXmz44<*g0)k>kQw;O_6AI$a8v+5;+MfVB){|aE5Z6|O*2cJc8{Fj%CP@}dC*wujG=9-Xmaexl@Ta7s{y2Qbrn;kw)uNJ?t>&-r39gen!$d>hLgERsp7(mioDwF5_DeR*&S=NN{*2rHSeL?SMx(~jB?<XZJ5Fqt`7>$_}dx}30KWJ)NBpe$Ju}2~^@tAKLdp@LN^dylSZIIJC67UiMWTsmF67>#P2h+KoA%uh*1*MS{<Bcp1fyChdJH?MNL^&pmyl^W7=;k-UR=*s1%6R(1D>G8s!4aCv`A$MnC<`fOXt+kd<YN9I*eW$-$9{NBK>UT!CiVso^76R`I~Gk-_HJC8RMK?S!F6A)9D7^iSuPdt6QkEzE=y`*RykJwhVu6x(6IX~G27U@@j_-TN75!DV5>?Fq7C72O_t~*joQl+e@z6O{5J0cc&p9x;AHJQUIo9F*mWApX(Gvg3WBX?q0RZn$0LW8hCY%6v0B0bfFQ!1sN{{3@vE(ZXMS4BZB4{IW&FoP+h|+*huq#>%6$pY5bQ{59hK^9t#{bnw`8|R(Bdk>mz$IBPHd$*>u{DcNt#v$*frvzB<C84BSbuCUHS)1F^=>}0?4|6;~EXogU*Wx=6<@+NY|#tW|=}xWmA1HT~}Ng3}q90|MN4zQquw1d1QNxz)mwpN04&(2JVWHDb;klMKF5qwpmizQxBEQA$a>{vhxrKv#B`X71B$+yk*Ar7z=S*Jp=Jb{B5o)M0r%<bf`KuLub1r+6#g$b>;Q{8%c>1f;JsdQf;|s5TZI{IAee}Vq<Ae)`2-K>s6vAX$PXaND!IIX>YkAX)u3<0mm@eX!48LB9X=r8*WCm(_PPQ_yt#Hzdi_vZaE61{r~vpJB1@{@hAqPwueo_$dSjg*oWXjMBI?<Lqevxd9!?zY$-Cfo;)TU*1=kgv$Q73lk;*`+)ffATE;Y?t5}U~MhyZrR(z+Ek__#sKe|}^-m^QOh1a14voVF7Gn_&*RFdrfGY*WPQexjco2N+Vw?-#hZ_~n*T!C}P`hG}AZZ{k}-zH0M^^<|l_$Pr%`%9AIH!YvnQ{tN9ssO7MG*h9(aw^}1bkCZ;d}3am8Qe*(o-hDA9sl0o^2`=7?~<QrwKK!kY$?Wkf5F#t8oO(2Wa^Bb8{L{0<}F)bc6t&h3dj3dLXGITE`|WnA)y=P#k;hAhkOr7h5Mo%OY4vd<u)WUIV3Ar`Z^>vB2<JLDSVIZ^eG)ahDe4)E$2`ZL%1&_gXFHaZ*Hb2+^MZ_wWPPL_Di1!QuGTdxwVWGGI+yEk9~DTQ&Bf!hsrx6f|DL!&}{g{XRinLc<I)VhE}G_r&A=p3O(4E@8T*4_eN!`O;H_*a^9jFi)Fw_&GdGBu6Zgfm`-T7!WU|$EEFS|zpbQeFy1?&kOhni=kUm?j2?z8G9(Ak#*I40w<ua6D|cvH*SDSDIKUbbG^#bLV@rRw=S|ewIDmU#AyI!RT`{*1TcU#C1o?;Znj^8HI$dSd!}0v1`_(pj@@rA|!Rx0iQc~aNBqgRZE;49jTIggyKrU7dAiqBFObjBAY3WkJ;}j%FZ?f+w$dWRxiWYkD_5T=Py*b~!#FYBvWRWE=KBkpUki8L22A)XYW2AW~BPBJ_Y@#XED_fLrYJq`=xBVBhCF_pE`%>&xAb{c9^P~-?3Gksq<>VsJOh)JamQ<jWH~Ha_7xcm~X?O_XIzta&@wLX)4C@pZd6yLY)B3GC9<%twEr86m5*k#$Vunh?T1H0@wl%ZpkjY>GPlA}=vUs&T?r`qFsW8?63!CjkVX;+6kQ#AryjZkF>y?9Ctep?P#a+eUOQ2NoXhw#Ib@5KQ;D@Q*fKY(s381{C|8!|NpaH82RS_Vz%09kN^|aWrle7la8_(g(tLY?B&w`8VEs3L%b=w<C_Ssu`t?XT5DGv>(kM5ruhhAn6mFyF}&SNms>!ihAH-W{@{3NVri0M+2<)ae+X)DvRDlzrNuLT?p%Zp5aHmcn}G9fXnGS+ZwR<RpYv>X!dShIA)R3iBBt&!GGMkB?O*t6;GK{qs}eEpWi1gs44!K<_g+kiWUh~QEZR(*Lel&*A#-Y{~CsX;=n0Ls4-w+XfG%X#ef!t4O8rKP;YO%iji#XJthkQ=-e*@CV{P5gP%_1>3;2J}3DV&$ROKZ8NfP{f0BEa<#+Iig!xdd@J1N>Wz{C~D4vewi^Tn}8#(I_~#MuHY{^B=Sn)+5J!~_6YKDWtf%H8W<wDs#_0nwiI3@TLr)vk@=9YWa(*&9Kn;E=6Xc+U=Y{?ShYKLWV5jgR<4h;dnF9tfA9{6(<v>L!du*?#|B|ML5lg=&jH-a()Y2$C6V=aJeNi*{W|hg4w`*k7J$=dluQ1Z(7ep5pNsXUI7Ovs%UqnG_F6Nyfy<bkv2%0-2*%pz@?e=;W-4_OS07+!PKxn?E&PyrP5`ygxY8o0(sa2dfY@2a86b|~!DX8BhV-=Nb4_L0YJw#+-ovlOPx-7^G}p~5s8V?2W^H2t7qcT#MCB50c&C1#Qn8tf2}?Bgd=E*&%smr-lZO3bB$aJCXKr60fVagLv6s#$K`C~*Jo1dY?9zBz*u~M5ex{wh5MXp&Id&*MKlcB+L&4&u(GtAvsnxExUH49=u3Z%YzGCLFA9cs^s}Oe+!qkOqurRNzO${#@ZKgDKvQ@It0!-8KN5Hxj_Cw(4W$&e<q-9Bzx}Tf~u}aA);L`Nz4eX3`oAEWwEoCsxm?(^4bI!Z*hp{YS*sWG?f5q(plF#^_o=ypRd5E}E#I^mA)#yZB7vgo?bo#bKQ1o&`nL}>Hfi4s#RDL2TX!dlruEI}<&|6VYr|~MOaq;SzjY~!jYC2+$5IqD^6?$$1&}bh|XbKzG<|>M4(jW(J@D8wO!!FXBSs=%&0^?N}rk`Nm1-wE5Xx7m}EHTvM7@jV^(Y+&@Dy^j=FM7~xtMo$h0G+drBZ$UECUVG7?!iSUs4&665DeHON|0UTkB-)VrVA?4Sv`S4JkVV3D~G+8o!+>FiR)iY0A>Ac{e=rnOafwxA)ZmIi%6>i)^Cu?j(g_KK%Z=xEED7g<_M8Xj1MoNp03Bn6>E>=59*v%E*%SCy37fCo-keP@bWT+eEWYs_T|4taC@C5lB!xB)$o&q|Ee+%+UMsC$xe19F0SM?`L@<oy}2}2L|la@`K)ghV9n2pPMJ3dcyN=RH7)@IC;|$WW*9W`rz&)YQo!vFQ&GKyIY8Na)C_E1-`5qIsw%c2JtHgzR}{T6VZB01s^uy_s*=b_#Z?RD$`S$h*$EQ1wB(9n0IflU8zpf_c66>pKJJjOhGQB2oDs-?)qnwp%;iur{B8n3vKD9po)b(KX)#|Y+Y8L0%2U7=@lC~C8kZ?@Js(Zr%OF4{1T>FZuwi71q+YuRnLgxcGN6dzww5fXp~c-<_*GQfc)!(&ZjOnnYH70f+qD#7g#ax`Jd=TtUN5&Z#feZ9N8-s4aEf(*u#2rm6DtchW_F)6rosuFz3Dmu5!-f*+%<s8Ztn9s<Ny)dOF-jGwHXlp4_$(jlc-k=Y21YKp*nUOxk}sj(i(B&wg3-Jlqx*7n2Rl|68asqjG)h?@y0f>Nk?%aZD%%47hiWl8Enm4DkTN#ceq+pDJ?P>vX+H|phT4@9q^&M5IVp+as)rbo1}W1)^d!=c_JygHFp>0D}lht=Ax-6W8+hTtn-hJ{4jny?cjQ%!|A)=Xf<FXqzV7j&(N<+Ge+6!w*{$PoXa$=xI(hA(_@s5G*ueTMOA}fb2($**99y=FL{SV-QTnzO4P|{foBBbApzp51TGu6YdGC-0urD>Ywx642M^WWC`DyzX-x}a7y%e0cctRAN_}*FL6dwril!aiXrTw~7Z08g(|4fd`A~PU=-AT-xOAZagBjjFhnfr(-K5!#gm2x9*>yXlKm*fW$J}ZETE-Y57{EWYM_>UmS4l}!y1nGb$LQdj5Vl4z9l$u@Z9Jf+)%*%kPbKt7na*?e*i;J=aEuT`RZ7pIgsgRgzl{f6l&nOuJWXU~=hpIW!urDD$i%MWW>?IR{p`Pq-fqfdU^+$GBo&b$U?ofg4sfNaB0&mQXE2919E1u{f;l_92OU7Vp(yqw%S+Wk2dJlWZb)gM=PSf^jzuN&s6#&)Wp)I%ze_8HhJB~pRuP`FS*~zW5b<JaZu<t=)Z1eoI!k2JjM=>|M1HNx8T;nPP4f?Rw-Q??Pq&6iftwTgrqG!IlhMJhb!A=KsKL@;QKh<Q&V60`-9OB-kXy>H0&Sszjsg$>sK9{Y>hy@j9>T@2!ya;0twLcBwlLU(Ej`c}sQ+ME1}((_@Iq1=1q>gIoZyB})rz%;c=?qWksT;pUQBSl782QFg0+tc<73jz)xFXr7vABoFgw-fneBn#v6j6u=k`AU*GWX~p|1q`6I;D4;|41R1h;YHS^Sq1Q?`z@{U_l94gkA24-t8^diZTWeyFYJg6lxPI)TiXMaYcKC1MN-eT^m6s|Y>Xile{u_L1mGy=G?J4dn9#^f@)s>fGS|obVb^HyGypc{dlS#+>-SnfnR<WWDmpKISxWct^WxHxf&56-K(nBMDUj=N*lPyc7VV*mp{4RIuoz49Hp!mfmmJ)YNg?^>Yz9Z<h`p$c6pPS6Xh{$iA=>6M`FZ$~~}S*?k>K+P*DfGqi?bT4(YJ`j77hXT}KO5u*Ar(UPHt@Lm>lZ6uwJX#2!D;%<3=CStr3S0w*o1=prqJ>97>pl}s9*QMz_Z6mbdWFf`%fFe2AX>D9f4h#Rj>6zuAdWAqMVx>)7sBun}3=?hIQ85F*S~`rZ6#zxaF{*ue7Fr-r4UtVNXV{@FXtWX_Bzw((_mjYPMN#B!D>H}gQDwOw;jB^^#Rx>>48PvV7=<Qw9bWVY`Hy$`20Fc5#NB_EQtLYPZrMp5)6#^>cB`Pu*uJvjugl=<jQft5n8L}#1E~~@FOuT1DKEWw;;S@Gq0ZFsm(4oyZ7a8m-4G|%N@kXXIVfu{=M5d1xqO|msPa3LMXCt32k;PLQZTlx)`?D<?QJ>3>fv8_wM;ZH#<_=8J||o!@FOzemaXqptW=s?Tdi)nSq$mJ)%te>0722dKYPtNp2M<H8d!4*E)7#swKVPT*1#1)m8te_JfBpn&&NZy0tdBvRAaZ6yhUZ5T3NX*-EV6CJ$*~#FAb^yW0xu@szG25tl0W*>WNn;lf|WV2^DV(XGhvVqq`tCUf9iD3{O`><!fs|a8)|cC}3lpnJh}BPMlVyf~m(q5F$vt-$-$<*!_ca?Pvyxh6FNv<JVj7L-<jfLk!G=hgxDqF;L0(4&m*=c5o&Z)I><r6SNxqHf?wg?R+2z46MMhsls*L&M$5tbj)?3Wj603(9b6V@M~v^5>&?vYv!rrxgHcm(|O5Q8G?1F8Y3&7abu!6iTTI>jw%730j8|3l5v-+R9c)3ULfcWkhm&S*?=4JHx}EDh2CQ>>)r*_SR(lnTmnX(H=uPeIdG=(O{l8_g0)YohS>3W5!QM(UJt&)C?rZUYY|A6ZzI=rCG+sE4QZWKO1R2&5k{=qO!bFC)c>@cu^v7(WRKbh+`g{H8oJ^s>pQjC4plFdKGTzKMw4^!3*^8V62tVh{C-WxpaB&8Z@_jr<6l_jDD<VqB07%64kaxRuakr6rQXTWtkN?sMs*2Kh3jrNW$mr~CzZUZvoDf&J~VTxQPA4U)Anal)F@o#&6hudrNt<x!i+p%YI<iH(<a%6T-Zz5Db<80z)Gf!fM{Zupe_$&&5aeVB9iYO@kP7$jQM89gwlPA!>ZdUvMV4Sji8k_bjH!}WlYE87rn>fzgj%x4-mu>`+P>{mO`kRL-@n}-f|6SV`<jOkwWK#`&~Fpj0DV=3i{(D;o><J1C=4oWQ`<{@C7*t^(xyK#-EUtM$JA;S=RiuVG66{gprp=T8xq#TW$NnvcbocRrh@S5Ora3a^w;7yI%fw(N+ynXZl%0h=XUOq<By_amHVP4S%%R_2=X-gDQ{BljiEDwH`M(D2&^&Gcg-0oLr{2b6H0If;S<jW>f`px!>Enx)LioA<T%;d$6wBwtq|GnAr={u*r}VLRL%ot)@L+eNXkWR|YhOUneWFybHAND(ji>dLCQB^Tw%P{J!%#-aEhRPxDSMBF&Teo(S#o1}~2!ULLqw)#UWd4m^#IbhGwxHZ(0*ptR0+UyeokhDTIL<_Fr`RLmt2xd`@iHmjS^!vRAay;)~Z%!E%zrr`V-A7D$ct4j1(Fg%2X0aDObOExAV1bJdgqE+72%n%b#v`xW<!uoCEtb~<|OapQ<>tFI<{sJdQ6_O@<W3A+nRnS7PZ8DL+T|ub3tlR9kjBj%C$ohAJcl)j%i#g9(on&`ii9th9Xr8+m(Js7D#3rwFh6z=oWifttLbR-BsVr}PUVuWsZ}gZ77LagMppmE~9+V~b(*K4k;^Y1q(9~9=hpwzS6UujPYCqe+q9#F7K_ra+<JFL_)*Z#O!UK?Or?#5=&&)}9@Ee{1cQsE4N}dX*5zK*ZtA_-^c8$K>sHY5Xn_<OSx@7s6T1d`J(JQk+HHN`}r(Ij>8W}V9IPtU$Zx^bA6SmtDbEX+AG7CUa2|)o)W-C^SAT!vPa^pakbpaOcP+vD#8ExkX)|P%(dy}g4U9fKYeu3bhKrWzYEtKP?%ahq8h``smT#{xT*%Tn=q9zl-{YI`2G$z!voPBR^c6k^UUrrllB561j7*Oun+Elx@CvYQa$dedJ=89{dr?*GD4sx9}va_AQR&tFm`(gk!q0LoQ6=ad04F%d~)gcFLZ)cJEi8osjHKBbzWKz_Cxw;`QqfQg}>Gi-4458)<Te%Cr3B~wG&ynzUJ>1!wD=y0@`E>Z?vP{W^=0sklW`qxpqR;Bexus==ZSd@K8tO-dPk<wu!*e3`2<rbdPy!RsFGx}}{{ew9OA84%nxqMSWhwK{w6ryvvoHi#GsGxhi97P{Tx#5@B~ISgKxakV&ym0>4sCqxVIAn6Xf8hwvA@r3OrEFQq99=N9=SuTFt%HrOL=E_0Sqhd@Ndg6dg=X@_HgHq=>3u;P?0UcBPvO8`Y)?&Q+w82*V~L?Ia=vMP&l+qLE9+0JD?d6MdH9Qu$EbvPPs7J^ynYB8HYYpoIrtdJ|f8YRx-8)Fv!S?OX^YX1Ov}a3BAZX$<z*zg(DhPJL!0(L<knsxQUfMQ=!xQmJgK%2R$Z-s{NWB;(Sk<g%5^rEBZG&Nv91#T}9}=QbDP7!!bk)LJ;PxhI*p*3JMC(d$MH;L4I5$Zlk;b9^ask^#d2orRC7aA;U|Fm4Tn-#SrYyYPn}yiI2d-WN#*^V}ua{E4WIv57pkp9Z+6kkZ3iY3sHT>hBNe$4434oj1&A?pQJn>DCS^nXKc>C-_7{nt9FH?hY*U9+BnvcW9+KoP9qzbj}WT;lYF&+*t%38Dz{=fS*f$M5i#V`!?unOV%d55i&EoiTSX${;4jB_oq?-dgsB=bxc_gg%&%4DhqWj=Dp3&tivB8J@2g40%b&Jn7o1lS_<yXdEN9AeBJdJ^Zeb!x6*k;W^bES=HUZ2H#pHWc`p7MF)8%3p!p3EHVw3dqT3GAQ+~ZY~p~?j`SNsCTLS$m`Y0w{l<L);y{s#iEW*b-Yj^gDBO||0)rE^{;FIrrano9%2-OJ3|+Uzb?ZlXKn3n|-)sBZev5W-Url(v{b?hfU`XaAylAOPd_Wrx2XepD+K$oAY5_gyBg2iLJnWRxYShLk6ZGLb&|l9^UfBneMvzO$>T>hepFb8@@_^{US2SatYGj0Uyc9E;9xywo2QKt;S|d<lXZ)ncayW;ZGnD6Ge4VbTq2UP_+n%z52O)1SbPX~S>U<Hhj8gR^xez6@VPJH9NVt~afV%Ej#7TE`p&Q$Zh;aha2-brvF4dJ{l1i(XGbN+cjcRx+IaXj}s`Bmi7MgW$iQ#dbkw0R|654MZ_V9zlY<_Z0*^giyud*ogtfBkzAYmaqv+)Y`giMps4>xxd8k^Q;zGAL2-@%sWuei0U)AHD&ftkaJJL{456agTKk%77&_S0A%Hujr`+|2wyMxnd9MDN7mq{L2NB0(Xi`6@M`}d&~6dDSDve<3AtakO~!f=hbL26a{Ql;T!J1$?<OWx`x@!@Pswjcz}LScj5f<l?9(ZN)LYTp9I1i{>ib!*1S8+Z`~uD>lgn?wg?EC`quu$rs3v(U>Y%A`*7ulF<F>!9s|aVk37}oqy+JtMJO~21d8-@ik<raD|4K4lm#ejrBC;}cn*o8=x{U(<awcwhggc_ul<x_EI6nm9{<&Xk;Sqa-12i9KE(J_qi8g`7e45ACWcnfMM;I=oSK|9@=cZwyyq5T5N>P)c1|U5RRNlv}?%?Q)mh`gXNVW>Ef%gQZ-}OIAXls{W2ZG~SHY^%5&`4HEj(XmaTk4m63M(R&;<+ljf*VEG9uXD$YL6H*zm&X~HT9RLTny#{Z;ey*9Bn52rvm;}=k<8)w*EKAGap3s0(s_NZ^<%=G<pSP`+?|+1d)hV<yXXk09JDbACl{x<b9c;8uqY}bPME-N^^)dlFAQqwNmuFpR;P+MyFHsMMS?pZ=mbqy1iq2(6khxG+_f^C}F`Q<U@luAVZVN2&R;y$Qn2UNR^Y;lBg)m$!R!lqON<I?6VCK>Wrs<g?2%FXV1}OZ9pv=<KC_^z4;0B3R!$N0un@?*uYfVoow7T{cr4<=-HWEIfu5d@!qqAPt^s7@PD(vW6f?d!7+*xNHZZ=B$NOzTszl<WYsHV(TKJ>VS5+BrB#bz3JeY4ED{L@@6^N^^`s#PPVPEL+>=b&uCo7M59hOKWxzmK&)@ur(VOR^Vscf_pBXurQJm}=dmz?LZC0lMF$+aPiLz<>8`N`G=zCAl_rwzaQwJlc2EYmDbk{DkQ%dtS8N|nU&YvhdKj!HF&`2<Pan6`MEHs4N!>_J8@0Bi+ep)3bsZm|uf=7!3(YFB<q>lnAQ547x$r$qrT8;kiFfST{$2V|fcafUoHa6uFq(9#HxLvFWI~KDR)Nekr5)K>~={_6}>tQOMCVzyjW=(z*0X}X;#|;F4fN3^OT;Z(ijO2C!V5qY4<LKEzlo%1+YmEfA_sqH$r*ORMw*_VC!U6cV>7PQ}=dTL75$T!Et)}{}74HUwN=ksj9u^5~)|J(sTM|KqOZaga`pIW(=zd~X;y*`ByTL{7<uQ;ld;kDp-#U2LAcQy@%k&gD%rA*bjx$lVVr;|*T{%#LX87g(1=z49%ykpRN5Dj$45A((SJ@E)W%C<~T0z(FW+1f^8gF?TFx(Z8<>~)9JU<a9!zyHy46W{t7tbuz_ri37f%Vv%F8T{ajmu*oqla?SF_`)_&{MM@R0er8R_Tq>^7PL!A&5!!=A6}=tDyhRimGO?X_!-7-Noeq11uW*nQm;=sG*&De&-tMm|j&%5Cso&17ky1f&CK3H?pk|V`oi=l<^r=2R)+w!_UgSdg=1+S|<M5AXN_1%+?1dV_lN&3_YSx>|@Nh%EzFC^M3)^C3_mDH0aVm6>aR%3tI{<D4u59_?Z^q=lW#1%$wq;;)ou7q43k0#04DaJWWGimGw`@8BM`m>p*r}6YC(8w59dvF_0=PI;etYu3(Ir9{VT%Fn+c{S$))8r#uT%&@v`cnR%KV9RN8Uth+dI2S^b`OM1q*v65AjXc`Ti&acd3jU$Bcf3d5t8#`MbV=DmNazG{qIffR<WFcc-(w;E`or1^j7B^0?ISAMC@U5a?u{ES4qu*1<?#=;ScgjN)J^VqYAw5I%Ruj)iD-2C(NC#R@A^O&lKNLvnb|QC|MF1{;8$J5N$8=%%Z6|W#AIYhcX(_?#?DqVeJ|1sxybyK*ORX|#_=l|}ic~GNNH!V$NMUPae?r!P-%L>wQ}B~H4XcJr=EmRYn@E@TWalL`FcZ!xl-0jxLk>>G??p`qZ+LW}5$5662Edd)9Q~82=5(pf=Ey*M6OR$|8_7RE8h5;Ff_s6Lkb+>q)@_y*AE1hSR`;CMoInQaea@hAvU-X@{lN*a&Z@MF<frx2h4E6>Z0t}X7Ch7CRj>p$3O53iQ&5$NoGxS{TW%YrNsLgx?hDa<4S=vcm`Euo4WZ8`47eP>$evcQHOu<WUi3+>lOI}1sIgwoo;shJ@YSA1UPdr&nq2ATS38}R2uJ&GjY9r|dC6B-yxoAaL+2cA0=7k#S_pf&-m80C&g`A1XbR-I(p}xyRbEPxp9z?o*oCPJuGBR_8))!PX$U&9Qfne9lr=?_YWKMN!z1Ec@F_AL@GVdzHKmDv8bJv0c6C3KQ7GCG2qj{F4FM>#U+aMzOHiT8S<TmCQr`lrBA|(%54Hc8t(RT;-;3x?3TzYZD#(ps^Xi|ZpGgQMz(@Mr5&u5!mh;`YL=Hz$Y$pqLf4))Y><SQ;eC6;K))JWqn9DMfg}@l-X9J*9ruNfqceZP6!l+uVKob7?I$dQxNTChz8<M4(l2vArTYkirG(mNi4!9S75%S@f`mmCdakQMvwiaYZ_hf-Xs(*b2h(V@Ly#QC5Z4G-<f0^gM4cels`ZiPpw5PGC%9DQBH8EIeJ)O!nR;}iVMG2P|km*G|7?WLJrCdJv@vKHtNW2n$__~(t{FxWcvT=px;17{%n5k~2oTJkdcqG}oV#?sLst~lh*MlXBRrypnz!KqFyiAu#GTm?_{H3n+90IlIgM3Z_qM*tA7~BJL6)JOJye*I&a(7Dr$^`HjYwLt6?iRNdI}M_k_IZTuf47|O*)-mDckoy|^EUgs)TY*(NYjmiLF6Xa^*-q`cWZTqPVoT(S{l3Uz-R76`o_?p!ERSWuO?>{qM@7t7D|-ZBueCCA`*z6$_SPVaG}(^G?Zz0bPWAsH%9eOvdk>6eH_E(a%ZPRdU;3<!$0g#u@0K_#OhDZ4F*8H66u{9s!pAVE+LI>0r{<~{Cyf-KA+et%6J);tYHZIOlRnW0I&g_JLJ#l4h4YhaBP?-Yg7<Ryx)Deft>0OkHgn0c6oC@(ktZKvlbTu6SEaxz2XY93NADlK>9MR@mH^2S;d!9XM-yThmRB@Y>rDpyaYa=e<PGbFiK}yyxnzjR@gGMTR<37)V!G|w9Y^g0+WW5;<}e$maN37Un{nUo74d5o9>TES0=yMY!&V0CTBxnoTLba<(C|aFv99hyhvybJR5(RATp|$znBXB9nG~8cG-WrBhK*tJ^O;J9$Fa!*vnX^z3gq0XpCD|+zLnd_nXA2%Y-T?gUJ%qA4XZL@-4%c+=|!TnU`a7pRqoUmH+37ZKS8#9{ff+2klgtCSGFV@onZ&tQg?1|LhC5r*)Ej^bKg<`|+nIt1V}vYst{=!9jAXST1L<t$%IcsTNvKNhbvGdSxcw#)%rb@{kwJeu^f~jTTkNY>a&9_?~l13G@G`(<_>7KTVr-kVbUInhHN5IlwCpp(N>l*ei4cCuCyE$Lhc=8K(M|pnF*wv%1OwWNAD#KbrvFWtDZvQ4U^i_No3gwd|fnPeoj3ayhx>4;lUFdi|iDOLAu)Dh=gPhvFu{*PT$rRmg`fR{)kU3XX@jNrbquJId=ieb^QqS&vYre{p@TWVU?e%=@Y$CFZnM&cs`Q)Uz&|<zg4+w2dRC1Q+2m_vR0+eegqxQVcjky-uBA_rPeJkOA>HE!p*Rbv&#}jyjQ{4}0sQtK6KBh-sxh5V`4AyG#2FwrQ!CRcgDmN1uC&E+y%;C@&V)>7R@3X7-b;-G&fU#wba|Le<h-^bxh?_(tt9Uk6X6iM@)x7LqjI$F-iG^In0A<JPQs{0s>|6?sZ+`9*eG#NfOdszxxgY}blqOj)M6U(P@f_YF}&iu7iqFoq+-ROEDW8E*kW!!gF<@5s#$v`L=x4Ulxc1t}2L`Js7sehNN!{@wweKj(|*w|{wliF-4=;h{laxx@TWpI1EesBRJPZd&&x<p<DP-x>E|B6>Tld4ku&=iEMdrB*)vvP1M}E2|m>3*DOPc@!n9M%uiB-s(}eO2?$q`&LF=NvUke53hONOgUT>xw=^JUA<N$EFMMa-y^3+Ts6Z@@94|N;nW30W>9(-T!B05nsnSmQcXDh^DRb;7%KkZB2OI|*M$Oy((r~@!7WDCsO^6+>=M)q8pPBDsa%Cs2-^G1`i^4w<f>-<xPcb0A%ImuL}<gdT8GRN5ljzN1dVeDDR)gXDpKm*c%WHe>b&+~p_Wo_A9coH0Vk&k3n79lXm_`<jzDnGACTP;2u{FWo*Is8ygU&HYn~vW?_sEPIdqEz!mFY!mGw<$i&pmH3RWG?Mnu}S;ze(O9^PG~s=lwou)@;C5UAqo#McV2Zh+Fao$%n}cn|uOfd7eEL>)Ibo8h9h@7)z_w%Nc#@?N_bT;SyJROuTYdpdge_QVA6MptC_5Md!=XXVWWcg$TYsyxWk4U_(3mvjrYL5Ot~B>KR)kmdNPA_pz+5TsK3bLAz0dTJL3gL>vt{Un%$NoQk-pq6%eyA2D|D45L**PPbV7I4uP%sDq{m+=!A&WL=g9K2;3X@kMPl3F8isEh(34bgY7aE(?Hp0w)8NmdjkZ^R^hCdFNk{b*^5sw&=Yek!&+_B}tLO_gU~z{mtrC#y-mjJXmvSE}U$T&;cd(73F+Cbzk-Hcth0_nz4{k=b$+Y3v}+`MYa3IRV##44szd<j<YQ8Pe^QfUHB@?%DHrEi3oZ{q_70doVK>Y-wSM$N0CujP6{g6cB*SMARD30Ngi^5|==iqvai3JP!`eJ3j?n;7gv7?gYr;866TO0R#532-EDO<0w&Yrhqbf)YDI?>+usIe)3xSjjc(&R8JqxP@I1)W@rwnjb|j4(q>f0J2)avy(Qv(nBDzdnQn*~{H~F1|1_Vsy8Mi9<I0F5M27}}zmrS{Ee?o?*;ma0qb`DqdOi7tVx{M53iu^ZBR8lq4XM06ih|$A-%vJpsw7Rd;+l?>;(SRlFU0;BH!h@CZ3~brl$a{_?}*rXm3-qY=;k7)Fb^KTM(Gx?-mys<BO**viK%)ni0a2tL^-qv?ZcD-l+kCT2&9NWd;{IN(Qxn_$0y2uD9fLsUXigo1_q?8h<!NTiz;jK7MTOlu(ASn*(N+;1WNHekZXi+w9~JZ*g|}bDCglxgB*eqkYKUaiL{(Li_;vsfmG~O6JBrwjD!ZT?c^g#P~98ZAUdd=cDU}W>+hB`6SkV1dy=IGuB~(no$UJAJ1^FmqyXxeScOTth5%(9Vo0>3ll&3oN3OrULzvWfOBsk*EF!G6s-I{gUOm33GfOkRyk4wh<{!^GnO~hEI%6H(0RJ~XHe1K}qmV=|c<UvT4~M!lIQ%m*mr+n7ykj3?m&Z%ii%Oj1;?YY>Zh`X9(_l4;&iB0eP!U7>9Joi1cTNmizBCs~)##8L4dT}W$d@AjtrTy$4aAvo)On!++j5i2s3v8^NjgL7xzRvM(&#%7!Dv}xlXKjQi%=3?BDhkp<K_KE-n@7c-F^B3Ym&^Hf|X~~|9b<Zy)-1ahvvc5D^;+DC=?M<LeI@Ew^kxV@ts>?s<~y<H|Gwx^Xu|H_5IWke7<lg#*50)auT!NsUv6|1qhZpx;nff*T0qT<hFyoNd8glqtLq4^{^VTsD6m(U#>1#h{kn~@D;`lCDH1$ZKsH8`6sPPs!pEHco5d;ArK-1JP?#F-g}rzl)&Ulg~CWrzQSMy#T6O|*l{N40Hop0HkSY5q+#=S{_}bPY6!r-Bkd;{{+bi(ydx9ctT>CyB5GsE)q-J6*6J!jfn;d`BZ-mP>%*reIm8)hi;+^GKtb8m67^b;pF+>X)LaTDXR!u-WJcE7k&QU<p<-Yri7W1dhGfOh?%kIsjEJZ=sr<U#r9^8YlT%D3q#*<R1J2W&4}yBLSz8KX4rZA99F7#%A%1uWN&u_sumV&AvV+QQrr{#pDz!Qm#EB%t=RV0o`NmLe8mM|s_D5}pPm5ac(g7Bm;~47HO+XQ>LHS37>2vTSgi8lhi{O@%Qwu{}A%VT9+|aT)Bl)f8cMQGukk1pj030Yv;9tq(AB7j=Rp3HGQhuqW_6uo6aMNP@osJ|$+n7K@K$*z9{O{mP!EpqY>*7%Wl0dFPavU&YkK*K|;!atdxgC|R|JS3SK@FYTr1nB$v!&yJ?)@D*!iP;Q4+nrXWrb80oGITHg*vvnuNTS?MGab14ruP!H$x~!zT+}9qy~FtRRDG}bN3Hcvrb3B+ZX}uK~SkKpa;Y-(yQTP6?0WOPdg8-4^E&0lK0(TW2SCE*4E($Sd40bRak<|?FEfz5@j^xlyRle2e#@Hejw>#KSglm6NwK>Jd_$6%Asn#Lc>3_hv32h(cDO7K*f7YsgTF*E@VCG+xyJ-w*xCND%f57v<w{yJhnb4^mOHi_@@bxCB7vLn<x=E&eBUE(@;nqN8YC+Oh1a^VZVLgq{r`yoqe+EUbn@&;~U1A-s3X6%7Gfw@*YMsqixF`)K{mm#t2ez>$NO0d(3ni{BM$tAQb(671m1^V)1$SRvjK`lBF8mtAw&DL7z|J=9B=NB4&pVlwTJ;(nLtm>!sfR0Lc*-(8ZlWG5ObFbKtx=Zvg-iNbRcmC^y++)&v1l77j*%V}{+G;sKN^fYuwz=hX=BnQfzioz6Am7cj&6=3fcb_RVf@G{cX-j62?z1Ptmm324tG&70GmkzZP0CID`n48}*YTg4Tv$rx1i|AvO^BJoUQsqOrNap|Y6_|;y}w_SqR*7Qs-ioI~O17LUAS6RoDA;JHPq#lr9Pmu<vJK!+`>Swxd77)$0am0%_Ynl;%D6nYiiYGd3vQ`}lQXK<f&d+Fb1%A~)!*<lUUqZzg-KOXb1BMX(c+mtXvqzI)!;&EKz{!SPg3*w5Pxhte<tiYy<KGUubuF^9Om%zW$!#3UtIY;MOvQv#Ahy}7t4W3?eZGqpnT-h10I_m^Ai(wGm`@EzsEXJ6P7OFc@M5b~okUr-&-X;c+#7*gY9BhCxK_R(JHF&;dKSPza_h6q&gK)Y4Pe~kl8Ntp<^gJM_!LCot~hNl%;22J4>`aBM;DNrWx1SAI$}1I^}uhdz1@-p?5zbr&)PV?^!L`U;0Fibt-HH7?Mx=ISk^4JZ^8^SA%<U70YL#90p00TlaWeCRW(g!1qj<I!=zp5fSWlkC^4mIRl_zTZQTuzSf!45Q&Sj(D@T$n>AEb76BBqg(5dRF9>%DAI4NO~O0!|Lm9`uTMTjwFM#CQwm18X{0D?5y=Z&$mrMeu>W&_TqHRzcPPb8I{NYOadiUU{Yt#Sb$6{-unKP8-riZn)FfJ8(bIBKqo${wm}c*N1`ND5i*P#{7+B^o$TAUq`$2*gHgXzJ|AbSc2ne&N&(*A=)TNuTKou}(xHtOA0mY9+2*xk|i|!2<>itWsfrE<1fB)?P2_zSpx}+D%k8Eu+*X`Ji@M=2lA8em2zt9~GO3!?<!~t}44tS`a&JTB{t6&UQ#!bueQSl@W2p7_Q6;hb%(sXM+z18U+~B7)vQOSenVF)w;6F6ZDg|B2+8ylwlAkK!Ji)49g<H1fiWSDy*C^6dz!aVF6SL$G3Q7>0UCUe4b73d=hT^n=G4cfzT4=W?G#<EO+P@;>Cg?s?Do`LAppAG3p9CX9qX^v2H#KBS@NDv|Q6lHR6$5G%*nx|K}4m5>cQD^djrgy$~d$kJOZsGNPyrXRZkZ*dj#Q>tZz^q(*$wD0j`K3r86R?qecpB&~Buy4(eyB?KvGusffp!;hqd$6nKR*fOb8c_S1WF-yEu$cl(Vp=l#TZ5T1vX-Y})7~yO-8P2sR79o>|!v;}_qbe$dwb2L^?Fd7mfjBZ*j8PW*@C6N<tsALPC9sMLR#av}vnqyFJ*Gy?Jiu~0+1=K5qF~*LL&}GbdP59a<I1l24_{Ie*EK={R*>V%*h+(rSdus5xqpp@9pBxXv07JH0@(+rNrVXFYHRG62jG&{s&fgVILfHXg4;RKNh#%<6iScpu^)Vw^f@;pjSoim^fhJ`GjLo!G>qtm^EoG7MoH&W?tXvTZu-yOI03fnH>1P(GE#o&-aB;q@h5bTO6j7UvEQGQ@G<c<;LGsv0J3p;H1EB?i*Gi!Y$;=$RKA<E<D+y=NaK67DMKn9gil|b5c-4jow`p<hKH~s@^jSvi;(5d2;IHO68iLZPF+j*@3rI%$I#0I8$LQN8!~i!I3)g0zp0E8x^w;QA6<m+N$K3vhR{i#@8@hc-Sl?%r*y)HF3xw~uFCk=SYU+e0|vwgNQVk!K79A?em8$o8oMW*^R@T?`+v<5dQ&GOebb}l_w>C;>5I|nYjzlYK70~R%)93*7Qun0B2k>GP5~bdNoMnYKFMPFUx&|w=w5sXYhONyz&-YMcgs3jm*d@cyp)ipd<cKm6D;jR=gxV@NQsFGb`%2_Iy!uObf`RN$nY58F@R$1AiqBanhx@O)V3QLCI<Qjf!H+?C)RBD+%GBn;5wgbeRhR1a29QA4S_gBd2I7Y1po^mP}NlSe4H)@5Wqi{?cVIKde2Xtab~^+3w9SrLzG7&!Ga4iusAq;gX1r23Gjen)?Qn|R4@iU#2wprdAdK>i-kZi<7<CQVg7bGtR3U!_(;PM?Npmf9+Jt_RH}1*aZzIw44ctvF6*Mh;n*U5VOc2F#sa`1s$kUvLbgpp7=8=*9@KRrfiU|RlCoSX0vAAS+X0yhA)-$0P#4E0^y&u;2c7XX^hp0bb^Q-I_YJ9IN&9<th!7Y7Oqj3|pzRaRm076tc{guF002k;f&_Cg030|t9+3&;@o+dy!hnw-)B#74iO&QG19p%&3>U(10B0lu2_h5#0m*;~ngYBK(II9t2AFmbVhysA5cr<*`9zpIy6L)(Rt-F8#$|5`E}Wy7zH;{@`kP`?xaW6afO<(6MD#r9@qD4x`qk&yMbm>?&TZE8i4~X=-1eu#F^c<`;o^IR$#N@f4UVc)AAw0IK<=h8B`ICAbl)?~oq;id?hh)tjOXl$&LN?L#{FSC3m`{8VU#9Sj?Ol1Bs4YpW4kkJD<uyExv(rugAA=}XI61!h1AV=%vzZD31OcojG=D=Nrhwrs7jgE+Imri4B_3d(dwj*4*jA=4UDuOckaa08Afx-=!*)aNF%ti6NAsGv-(TGqeu<8&U?w?rn|+@jQH2YF2cQgd4vW!<p2+N>)hAJ?6ivsy0ox*N2$5FJO@geva|(PjiT)kZVzP|15a`;^hGD;gaewdiRd)ncSn{<m_QIAvh&Wm<@7Ow#kD-S%@7Q3CeR1DGOmcV!11$DF#mG-{$SWWldVU#^jjN;2;IVRbAFQ;+|RQ4M5{J=$zh&@D@e?!Iq$s<2|{o~SaCKJ6dMR3*KRPhs`XNVTTr6$V@4IwP{cnk8Cf%bHU%;hGgJZOf04YAGis6Z(aHIM8iRNuU$N;W*2NcmXBX{N+mjhvMo}eCX!C=q1dc?3M)L{X!FcPMsHBANz?Gqq<*Ef4WPsyV0;<NVB0qVXJ0vz0R*<-rOHE@^x2O+y(`lOSr<Se9KjRnAHvztN0-DgiCru2qA@hhJ$7%odxSaPx$G>MlcM^~&v&_LUh3iIw$}VB;TJ0o3Qfm4G%-`U+x7bW-N4!OzWowWLxtlyQSX5ajPKt1&2C{cBFjug@>^i)TSt{mCL6Wd>Kk_DqkV&OLu;i+Ekq^An!eS&)NJnOeF@a&FV}i0Gvn$s<6CZ3@${5cvE2~d%Zt2H^$ppoKj~<@g%C~-k?$V6$X^*c%RBG2io`B}0?32}bpRKNsQW=fK$@?(xwFqZDWSQ4fjdHZVhAC^S>q1#eDzW*_xonx^>4ALx64#*>qqHt;2ZJ91G)fTmD6@moB(Mmi=#XiztY~;8%$P4BywtHHND-n^LG=p%wCal1tvY1Yk^2xu17vlDfhamVN`>4QoN-4SSoQ`69VoTt=Kna0!Xe%4%VLQtjxIKuz|gU!z99g3ecp8Z*WY)VDRl99#R84utU*p^{;<ZhKxlaqtiS>Pm60e}{C&IGpx&$}qI4RPE8h4OK*c_DGE2F2tZ;b_Xnq+W>ePAbm%)MOT^56oyazv-RD$i>q+5k|fYmX1k1aJJm%n!nnUBO6!v0)d>i$@0*F@`?YCwSv3ZaG%r$4+%?k!W+CJc{@)we_l{hCSmHQvsvOTrhV3~!_S+7!=}KZWmyJp8FTn!4ySeG3vKAAmDx-*_o9`<9pn>Bp{|fsqi)ZLONmWI_B`kyCl~kuDYbU)|)#Gs4-?<BG0u=lXvj#{E!IOd1@g_ym+;sVR*Yg=L_(C$wsE(81m*tF-U!06{jNNs^3W#KSgNxSUg_ck7k+#gGF5pHiR}7$7)6#%?c#!JXyh?GVxF=fHYuj>swNmCHZ#sVlfui8dd(P5MmO*u*{ywy4r9UK_NuMP7d7VHU@jnPzZ7;v9boWgv+_OBy&Rs)!G`do0oL1BNAu&%aw(7OhCJ6kcGvKMs9uA5*j!qr63GNK)&@e3bW|Z)n1`msZCO(Yq&<sClMotkOZ|daO*gp&MaJn0$gGJi9$1Lk?gUy^c6ImQ01vXwO8?v^kn^a=53uUXhE{v}haUc31FW1N|d@okd|0yUS<f8=0$^hr}Lc>4)7?H~n=A@`usotFNH|sL64=5hnO^?fPEB=}m4Q^7np)0~zKK7oa20*>TV#%A4(I3pF|IVk&#8LH&bva8*B{$_U&}FE@5w)wO79pZhV*j4q`Ss#pLYna+4&7i6h4=B=U0Aa!i+YP}z!a6u%aA`KZk+1m6&{+opIm*$03x+h0k*M^%pD9N`TsbX)jt5guh72rIM$@$E7QJG0g!922@BW<)#$mc=*TDftg3n7`l%Thbut!5?iOtbT2&6#n<>JQYlmVn3TR_Kl4TdV22hM;_~5E<!=UBM>^dV@u7r8aCYCR}4K?;b%jW*m#O)jc#k<YC>{`he0Q9`-#ihQR_ZUCLZIkqQ2U2vw9irFFDt$CiFED|EjnV%fY2dTGqpqk=+~0F!o3c#FkZuSf(}TZVX{F&8D<b8ICu2Q-oQrJ2jG>D7u1aV{WGD|iGxN@c3HLX9=P4ywnicQFu~=5&s`C-4SE(9h$#)ePiMZiO7>Y`43TV)Ln`6qwzb^Qqq1sHPn1yMIDu6xNn8xMMmN>V950u_~WYG_aBzY7;*C{?EA})|3ugqQ92$4_i^C`63fMqdKfCAxoYzsCNZ5RMF^Az3G=s0LjZ`(jsl1C1Susd)DYewP~eHVnekzzC?B1o~VXYR8*5`RdD)kIGt98bA1n8&fTMr&*~oT1-eSr!cQ7ui9*$2wmea7^kj(JQoidGSLvKe+P~W3lw9FEzqUpT#(}1GIM2Y&>h)SPXCCz3A`dBAxr_Y2<oi^QM;o*K9ez}=G|<QWqWn4bg^>^qh$-|{B1I(Pvjo+yec+7&>S7Nr4tM*inm6!xi`~2Jg<E<qB2~rnbbhkeY`i%3;LTuijR##-IIMHoD$rvHH2SF7kyH_|dBp3Lvs9?5lqE$-v<TOjt-)p?j`x3b!SI?jO8R$jk~8c5s^1P9Bc~!EC6hoDLhitV90#sK4iDn2K(tvlr;YJIn||mkuv%E9YtuQAqfXA2ow(LaXg;*p&r=t_mYxP(|HP~dGJ2`tPy<UZwu*%NQOfjoEM>klG1wECeL=^hM7bz(EAX2iGIuFHaPk44cr)SD63kFs?=M~`=F@4!%D3Lv!|WLE91yf@;N|F$amT}2n_Dd&5p-Ti)GJw0t8z5+-ncK(5(H;(ec@dQpOI$(*TkX=vZR@P@aa4;;9O*S2Nz*hu+7Nt6u*O)O-T#446ouj=ldKi<wOl)WPjtbT8xwAbSj)b@q#dG>-lh_lQ(B2CFwJfSw{5il#Pr8jII+-QcSJ?^Y>ozf*MCeJrct+*ls(c_l0zXE2e%Z@qdyX-9adP?PG|K3W;098EHCBR3|4%vRPDW8X`kYqMYMpkPloix-Hx5Z(peG2n*L*FkJDw&s6Aeo%Dt1k#^>pmzThY|7yEfDykAB?TEv9kwh)dB~8SC28L1#RH-KUG3OQFw4P39dw!KQ2w=m*ssJu`-b50mV$2U8;C4zfnwS6^Lics!$Ai+vQ5v}rD7>qeNZ1uX25sHdv={*8eS2_OKnZB`C9Fwm%1$0QW#t=7S)m;8oR6&GgbTQ+cMyCyQ5gmfuAxU>Cn318L|hf=@fpUx0xi+FrDFw{>6+`U97Xh2e|IU1)%61To28~rw=M)YGCAS_8CSN}+G5HF^4r%6uvra`;*y0SVsaDt$WLS)Vl6Y0Ez&gpxB?{^I#>lm#~TxVmK*Oz9Xohezwh7yM!?MocJ`iuxq3yw4TM+4`)5f2$ZtQ(ofhoZ&u~Cl3o9`0zTV%0%jfSs(<w#4?Hm?uT4(m~^wrq;Z$leU`Q$?$xDdh>m@gnl8d^29>MWk*dHWzAfPz#Lc4?O`px_eoifbX)I?|6QS{|2gxsvv<A>aFaX?NJ+CZGZICP-HZiLz%4u;(H*@V>og%7e%k)lI?xq?woPcaGj`K>~CYIh9KTrin!1cpB74Zs;_3+%RM0anuJ<l@)J1ev}FKZ!0{lebOH`VEu(G>B2E}yDJQ{S8jaj1sN%u=hqd|W2o(`y}N?t2@I*^B0F@Ss7~_Pr^H?y9s70te=S%EYU?;Zv}N_NRJDmDOmU7-$ycb79MgyLzi=YeF?W2{<I=2^(M!*I&vYve5OX+O^bS)0Kad3PA9DRaXN7FjfzsJVm-|y&2&op3T{=33Vxw!+*fpY=bnSszra;8>?Uc}O(cN~pF5C6lZVEC{3F@^dvEvz97Qjpf{+&mvC7cp5nV1H{vuip`YfP+{Su@Fi1J_CsNvc(bOuu5XEr>>1t5VCb8u4IUuUJ~(umnsa!<vRR^`MV3-&k?rNokrGJD8YWXW@RAtFzujPETi{k=iK7B-yKkQD!QOJx(dV06MyTG{twP57O~GoXo$L|8$fZQ<B=30*N*L^2?=yh=$kOEv}_WDi(yCJtFTCfI(Yl2Y7(JPhWjnKC%#_*Zt;b^O-|mQu+(Hidym9(nejN$;x(x35^xt-m2>s<2KdK4(}#ddI{L{nz6%GWf~(gou<BgC}LUZH+J;tx<(zN0?dpdSpMgQy{b7M{{f!wG5tvmy$T9rSWWpE$4gxf@@mi^>YqDSG6gbOw~bki9iq6#nDvq+P~5<`rs|MnsiH98@4NN`x`Q}k29Ao-YEZnFr)4)L;^)2<r8QNUaziEqZDOq)yCz&IA!Y+u^C-4a1mkst;s*S6z_sz1RzJMPef4@hsjzo*hjdn6@|m;ga)-C?ZS$X&pAAz2#^o9bGVa8f=0x!Ka*WZ0SYh&SGqMQP_#2}>cCg6-I$cCBY6s5MyqT!+bA@y|_C$P()j3+`rf+)wUMEdquxs*g)0YElC#+w7XB;eZA)+%j1E&c^$*Gy^2D^*i?#-S;U<i3^^f>_S01!|kxXxz9w1_lKKfpYXlQG*U=F)u%3+xx_S%l@1CpKYWMlLg@gJsinQ?==pYd6SxpAil>K&3UFmh+c8{|eMcV2@wCr3BhEt0CUQAl`%v2y2E;rVZ6AZYay-X}reyk9gjT+MYRgd$V@<_4pxPPSQR&I1?)Cia&L&k}4>cS>4H~!Ms{uA2%@6Fwki_%LA1pSj8M9bi>JuQx&uj6*$mib4}&Z1}t|OIF%4}uw(U^3bHI5B}0A~H5)u_apZ6vmaPykiKf<&Kkme^rn~C#UG$PCQ~7a___{8_<bdkVV4%9QGgR(K@%KQdJzLL}Rv)(Iv7N+o(s=Mr_{f@;x@PF+elzHco}0H@oR`;Q-%$nrAK3tcOU^oU+-xmURDJXB5pb+!A#^L(Urc<}B-0Rg(vvZy+y_@Viz0MZWNGSL(su<#r+!)1P3xU6U#+p-5I~N;>pAYR{&a8V-jwVJ9Mbte5C?4+O`jiD$-ad;Pd$Nn2k-Nyam{?rC&<dZ#MZv?$HE9ATU^%nKil96JlLJb?D0?t(0zwTa8=b@p1LE!@2e{yl2#xhj*D36<}7a$5J=0KFPIdv0ldRHb(Lb(XA{iIAVD_JgauU;D-@+fUmCPhl2O-{u|SYvPQzJ#)WU+U(qx@o-@aM`6%P%?MAf>u>ojbBX;A*2!Km~***5T2&0*be2c<$*MR2K@x+?_d!N$BbT_sdH6ed8$sX&P}6!9Xsw2@!tPGG2$RQyTA_kp>g)HEaCj5eDL%Fe2|`uQFbWH&{BQ8yjSS2pwmBA(VQ;qwZwiRBU0o%izM&jRinVQkL5o7h(DU&r}aUMHf-@VvzIb5j2hB$25BEZQPz!#2cNv1MO-wWUB_`0|^Irc&V{kiwA0Fqd(AF;&Ct%3Ml)ep#86uvmlata(`E|C#?XxA`q9QwO$U7eTEeQT{c@T`l;~SPB%-9Ppt$aoR4BZV?@xG)z-n2|F6sG#lKEiFbg>IL!m$H1~E+VGVDTc5u$L#(`<=f1t{S%5hEUz94XAM>7LnBijADqs<P&9UP<|V0iFXb0rRF`N%)K(tdrSNrHAh&@}9iN~fA|po0VT7o2IgZd)Pr)8>tAiuu7}J~ijnikB#3K9<@qF?Hv-s-|D7grbwwg-}yj0}t0ND2XzK&D@kwz<HEKGdqJoBEJ--ko7<f<GzyiCr=Dd8&vD;a3>nP3mLA(U>k8XHF9$*dR8c&kXCtc@^WHl_X%@ioO`4&fN{jL5ZgDj`x&f^pBcq=!TavyV35h{uy*G~eaQ|WT6bH>?WWfeiUHvW=->#FUVOj-x$j&`R^3|fCrDfP6O~~e3DJ0B#*2CCQwwi!tKK@PSl6LG&BN71O*bzn3Fn9F$>l6inbap3?=X78A)X1jG2H&b4xvt|k*mxX-ax;th%m}v`{K@cl>0GQduot3hH8LxPAI7R#_o3ckPO#R>GeET=c9`2ngT2_1O`Y!(H1~Kmt?=2%>18)IH0}+#E?_0f7OmeOHrpeB-Qef;fB@Oy+_3W_5D2_Y{B<&<~B<Bj66t5()=f<iZTlx%-KtSg5JI(I0pOsPegL#eY~))qDH?)+2Z&7k^Oq~U~Qz3sMs<E{%B44Hzp(ZBE|-o6D<r;@-SE}#XWHbFo|wUn`U6q)D4WPcuOekF$v_YA%T3u*WjG0B-QZZZ<xGl#6=Pj3_mi&9Q#}xIOaQP;|8-qqZ%B)PWH_`gk8+{r=!pdhU1^iyMM=$gY~VGQT(TXbb}~N)Rx_?O2{7zKsAVGkT^K4^JYpZig(TJdy?IYTN6V16S@gVm1A%MZUCiKQ8>fB<$Naf;(H5p2al!(MfZqm^kO~HF(afG8RUMg%3sF?r!8-hfj|zOUsS%}x}_y-UzY3DZ6fAx0y@FZRXc}ZCQF*tp|VU0hC<?hu5r}r;6GU+^<d4mfA*FIv6>x+C|jvJF3=K<o49!NCx&QXF%(UcR?44^P*FT+Bml$KBn)Y<>KdxZp<Xsz2wJu^aU3PsS}UDM*l;x3XpEe^(w{STiR4h<;aRA`%GwwM```vQea(<oxbd8zql>hx!kbx~BQj)&hS_6C*gDHC#S~E9RY-r1o#ays#rZOICH9Wsd5U@9bB4wYfv7f{hQSr8PJYPh2mK{EBQG7I>Po)iU+1gqV@l_CV?t*Jyp9o8?Ibwj(z5WtO&4t#ndifGgfz1AWvxu!CnHCG+>T*N)9g`l)9`vo;uy7UKTuD4triicZ7)>$-+9`P8!XzmW<#r-l?w#D0s;X&9;>IJ*GZvw2B(Y&yoMx*2hM4Q&j%K4JwkAM|3~jck0elHOWf9Puz|e#Bs2EeAIo-omO^Wl<_(i|njMVWub+xhX*oS|Wn(;Cq;^+5L}xO{Jgs+TmU;B>JFEuB-;+TU2N}&`e0D;ka#2*W_xqR>ytwXxf;Q~4g}<iId#hxC6i?F3(X;h12&Xem4Omc(?0>k>`7&>VVYxbBWNJ@hQ(1`Z*?dbci8$O~Vy|tMzWLd2?hlm6fyQTg|NU$@nL6LbuBVMKYmo{#rv;m4B#OWxc7D`ig<jwSKBaXa^(dCOa~(k!A#ER#F|*ja@j1pd^>9E$%EjzQi{2LK-L6tiP*j|B9n=tDuGgZEuL6JxbMIA>SDT2y>D5a=#xT3-#+qaun;T`&i66CzTN;nWP{bA-rsnK*L=%<TInN~`uV6P|J-Y=Sp;rK?;J_g=q+{HXZS6gVU*47dra%0>naZ!gO;c~&NyIInB;tV<+6ri}DWh$GSB)VpE2F<)NTL-;sT10<x_vF1SgL?;^B6t%Pb!BCnt`nk<nXf$Y}pDe1N^q2(Zy~g_TqWkpQVijg~Yj9dNT$B@BofKryT3{+v#SC^gKg$jarbow0!A73NAPWVbAwdyT5^J3viR;`4T!kH<*ERd7?uNf;=^=Ec~JjZJP#ntJ6p+Pt>6M)|1eeMEz81i!8aCb%#F<wDV4wqX$YTP8>2HCshm{hrc~d^8xVQw|ahdEl@m=Ky@(<-j1J$Fh2qOqrpDVngx%ZPY+2*`=Gf)ftJyNb<ap6RxTfXL@oX0AZhSvshsE|*X;h0iZl}CI<418Cuy)c@=bFMQ%=nA!#F7uo#Zd&?5PXu@pT5Mcn*QQz^^j{q}6ZC028GOE?mJazRLrkRi}Zg;`q@*ri+GA&iv+Ew5V(-T7-3BJG?g4K;0E!lS?LQ3(!Ok`D<y%K!mLkb}mK#OpoQ4*6~vYhV&!E9+Gyk3SZhMaYmmKkO9jD2-7Vm3<=1si7EwM`Xfe9sfQ*PwlEJteXa5k!(Y$7m`JzLg{I}O_7!7}EqUJ2KEaDYFS7z?Kr>ersKLUWX17p;TBy7|q|h!c>a*U<G|-I+Gw?m#M0eX(5E9k7Z6`zqiu;4uSOdJNe^gBF%#*?_OOb0jya<j<*!$spaNK{RRG0{iq8tkuAXAdLt}_GUsgjG=CHo?-w>oWh{uX2XY`;HkQgK2s&=BU2#1uSB6d)e;@j^*WDTm21QaovvTytA$7V>4K5Gc>097(Xm_8QbQ;XLL9Oif+7lL#s9;W&XsX_pI{G8=UT0kRTBz9~Fjhdmx^z_jkAXyUXo7mfR|lZ6r}G#T=}AQ&^nQw&^&XEFEB+Q`_q*`$>o?PP^b_!tfBqVi?H!&f)&F0Ns@`}v3S*e2w3<=LTRrpTM<sK4`PnYifB$SAN>C%Se9GDxIYJRISmInXkq&+{<9kOH9t&(ZGi3=Y!pn9rbQ+p(P__YO1whtff_8HRXPGJIiSroqSg4IX<)9IH5sxYu9#8_|g(aZpZ>@$jr&`TA9-*>W7^R;(6{heFmLN#q?`qT#_gxh8hAd|RaBNRyZEAqzstrg#?!_HZ@GC&)*v_DgTrW%SU!^_4iDv11kT3}>b=O=^(lO2W38I3nCL0EGli<KtJKibcOwL|`=>T-o$NN-M7F^H3PXXE{|Jj-7(79^D+j|Fc(rw2`V@Na@$f2{IZ5IcPCBa3|-iqyzs1JQH0cS;rQtu?j`3>(pdyU~h6DUP};tL;MeHgw73^Vm2U`>WKpygz@6e3cag1NYF!UCA8!Uk<5_wr;@}<RF2HE_<keta15+5ZM|9KeMCm#Tm{E?J+#O$x5#}MLG#FjY*mCiQmgP}q5E+dbA34WSv)%@pFu&@%)R?5<b#EO81PL8XO}(-NeexNVQW2<aMe+LMm*Wppk*ZjO_hzv<E$?XMa-_9F-9?ZfR0hYGz2&@25&v&op`=<IS{&tn0m@KB^5^!piyEM33LD6W&ks5%a)T$>`D4p9^-Dzq*9kT2=ESqV`Z9`U&C3?w-BeM+bs}$7YQ%{3M^nX20`aM<B`O$ruZ>k^>RNVSr_(-41{q2C0(!HGy{S*LX+1m$9N{YUpgio6xX-=6c5zGpjr(8@+2+T9hISD-9pN>@SAKj@mXK=`Qjn&2k3;${S=Jq*agTWESVUzfQvphpUa%)eE5FXKDU}GM_Ns+A~rQxXkW(s(43av0TuRVWjs&KZ8SK2ZI2!Iu(^f$O$5Zj+G~VtJ4=r0><C{$>XagVu~HZrn7xw7Nm)V#xv_TXuyw{uC@M(Il_^L-Q5h(HGG=Rj<P(b}slTRL%2`7?He+9uUoLJ%wg{MBWbTWj@JA8abebAVOFilZ7u4=UuHTI<<V7$N=sE^U!89&v$;Gqnzz*Qzd;)4M5&_@r2g$!_G{LV|dOI?N40&#Em;$e(-OKtgi4ZcY8q!4_kn$A3nm<=hkC*7w(7QBJ_x5vjz7E9Zm48~K;=+*2kkyJ-+c4x(BGM_dRr&NZ?%Sw--lMJ9b;=G3_BN%zGeslm&W>revPLv&11eV}Qq$xvw~slf?f}{b`)27HAt2AT8OdEJ$|zI0b9?n8)_dzQ0sOP<Jy*+4J-F>h$r!G)9DWzFP2|9K(Lgaan@skTCxJJTt3YiSX9aZz#;7o6)if*^XPas5eM0TJ3^4;5%dLA(<6$J~DJ;}jwBtc4xbmJ3@;MEwVcmF>LxnpRE_yq{QvPUFfVCgqjD#eZJYyM)IY#&_h)b(4x=!&WXp<Mi#s5Spev4to6ui=qRN(6Kr_QC<PStm6W*^=c3Qm&fMNSmUM*+kdw0Nl%!Gxv_s>>B2lPaY`222tOpRF0M+EA$0LA70p>)8`cvfdylCYD#ZP%}9y7ILYTn#+ZFX`w}_Z@*@sCZ~iG*WBaady}2`0U!?*dek>Q!3tLq<V=q?9)yjCHsDw`_<bdXehvy~=aAp?pmp(`WU{UR5Khdev3x7k`6ZdwY75w;@@}>ro%kHUUMrl!>5$~*Ly_!GFixbast!bs$PS_yrxqqqyW&qPFIG?7n?;}G;@d)&j@bjnFItGH0Nmu}8pcy{$r*cQ@?xc~ivx>T=!Lv-S^mWKfc#Wcagn{vAs$HLP*OWWH}N=d8b@VpFb#{ehF&N+4nya^Qp%`OaueE>Cx+Kt0T#2KaAfxQBdIgVtndDUh_I2r3qI<%2nyoDV-IbD*xI!c)1ub8XHzu)LGlc1mo<oN7rYw*oR>i18pr^|f|<<U9XkgHa^o(n&4CAhh4?&ek)%&~4iSt(o~t7!QcEnkBNG}eZu>%KnTmG%!sY1do4}_c;D#_k`R}$2AjR;kkWy5iS$GIOC2%^4Q(|q#>W;*oqULh6bc=&|Z{t?=*zs1VL}K^ri74&xbOinLBawiBDrvHEd;{_iwWdG6IGD;M;DC^K+wz-xVtN_mW9<o$Q}Hp#B$eIi*lgzCCuw(^VM=E4)q`m_BN&|_vcEY65$wi%^OkT0S3O_U6yyk+@@js=B(@Dt7yEgofT7ePyf^t#FSooI3Qii_I|vOp&9|d{g>YRP^1Qm|XunT)<m!vk&XhLk;UJ>}@dvw@0wu8(193dzFJ^d(>BlHet~?!Wytp-2;gtBpGFQ<OC!ipdILLfPmr=XyT#Q6BMZ^-;<<<v3-k%wWcdJr$lz$SsAJ43x0zLuY3~e`835Sg00LX0Aq&lJ-R1Cxia9a4q?PAO7cwt{rvU+>~3>g7Pk(RCqFp}QLx{XSaXl!%x*%*l>LaLKTS``Sjx^R7>Yil8|4DFXP*;A}A1()?`eUctvUVHSUi?d!)XA+iul<!@K)+e$p(mC;%EHyTSouU<n-&F(z>*y_pVDkZDfIA!tTZ_!T?3JrY4(lfLkx~Vg6XKc>BVNHM6V3<ofHJu6gOI*HkwT#$#$hp9%sLZ0Ldx{#EyopCwhs{a&6~uf+{V}9IyU7Ci7HkWLv1*-1RQl7RsV3daH%|(Zx4PBfovclt|klz)l*ba+TeJ+=t+s`>>3M&XDaj{x4r4xi9rPt&*2h#|8U86l}%2(4UK)NtI#y!N(Bugtdm};IxfrvQ#kGCEW{hVszpYOKG{=n<SBQ<*FRRq!1ih)a6ZiZs9-^hY4QPzW7kQRSwR8zFm)p|;yg7Nf+awjl3(9$qm_Oj)$1%a#j%P}$hK*P(|VplLij}jR#g|>Ki>0$8}8M4#>~>jk~f^fhI68cV#@6+MRHYgZ5qzyfx?krEM(?Lfg>SZ!aa6n!u7bNoYDQ;3UB&;@9IFYwLLgILK;Pgayl-tO2DO_>CwM809SvXR~{iPuVzDNazbLP2%&X5hezM_u<5QLu=O&4mslB4^O{^0A?}+&?JUsI5Rqx;FJVjxLO5InZq<kv8Ez4JuZQ$ufMrLxGR1$C&|~Og@Pepj*NNSN4@~nj^OR2?B6oyM(greeGcg^t)oDY#L$@W&fF_7PMXckF<OGNSx|K;0QL^muUYt8!EE)8Wb%&V*A217$h}}g(A*5k1zrdAV^+qew4#e}cBv7eDq2wJuA_-IDW|)S2Fujk%mXx{z-0*Yp)~QNmF|bk)`N=jN63i6_%7-!fggKXm;p}S7OkrtTyY>qfL*KhX?1yP;yQ73eKhWziU{<((za`3Qbyf{M_Oc}${FO5<Val>i4zyr^$qsDGi$=MTi#RGEQu!+uD9|_apXY%myr?8w6%Rf~Ghaazb6yAt`OFsQ)+BrDON1&E`ly;o;$o$56a%fYgmorBEq552N>CG)ut9HDm48EBdqh|8WT1VFOF4=RybSd%eA$qQz__?#vFhpPJr@cAwMIgL2eRo(cEh6;i38txJav;kL1dq>ZCd~!KV6JD`v3e}RMI$_f<2AvOglXoxp%a>f4q61?XZrkiipYrTJ|z_t^cdL++-sW-_N4hCUt;d=jyT1u)zDpTu&rG3BCLBoAEUkPCydzYcp~StsM*)yuko=&IZtb`)FT!M=v0fxOu-CIZ;&e<0%`v3yLk%lKCpRONqn;&4;*ky_HG3q);;vtRa`Jl$r>z``%0%0ESzX1B0|KT-W489<u*jH(6CeH8tPueb~7s=;$H4*hZLnZkN#~##D}mo|?7cJ^f{t0zsG;nMV12>>AyVfGZ=`RZc-9k@@>4WOG$Z;$CyF$tXkv*x@#8v&SRHoK%$ghY=<BC#1^zMhs<tziE2M|MZ3`aFYd_F_2Fbcvv?Uq-fu;tB7h+o578MVPqD@R{eyHt<WuW@G1<-xZlPFD7$FE0QEzcrP#${4XurTC9mHD=z}ahipH4IP>v2jZs!x@lBX91l>2GT#?)y^fJkVKG9t#3h(yd;V<gO)r>tF0@2^0+$ir(^XN@v|$8yj$8stGQbRq<8c_GTA(8jGbc*bxmBrPG)$pg$Z=A~78k~ONB`s^`6Bb0DK$(bRg1YX@vxFktjt(42fm6%RRK3)gTU42~vk7omLS1!dnxIEEXQRMmu3i}*E!H#1|J+ernrD|ERC&r_D3iQSXRI>$v6U^o5ZFz4wfP=jEzY4-Zp?h=LO!dgwzvMJ)ZLWKS>)Lb<z_8KjUZ-kPZIz%RX>)JFYrtb>k0$1na97xjd)R9aB6n>aD0S0tLhQMWt&!52;(SZ6elRz~A>g`r?mAiy1wfL`EW1w?NbFI%RTr?VbS+e$VWK(OVX6F29EeEKe;%q;UkbY=`Lk*#ENcz<`%Hs)^o-$h@oyVT39YuSD3c-8O$Y%kokU$bjSe@9P&8V46Q3vg?XyzY9I0;?ZgSokasYkqZiXOAA2Q71)Igo{8Hk2_H4CRbqV`XK`(_G|is@MI><FX85U%hLM1r(A!L%oTry^$7@c_)t!LT+Di6w4~DdT2n8^%_M$6gmEaO|zKh$RPpJG!tn_?s%dU66H>{iTPMQFFCFvQx8oV&$6kNC9-{tY7iQiJCm)PJsN_OEA3%NV|^H^+C%2$fu(riVc%Sxb&T!#;sBAC(g<!X!HG-B8}X*Rnjd&3;?kg$@QJZosO1*AZCYy519l2C)Xi;6V7TB{=;?l0k|i)%M|A?(>F2hY=ucCjz&~~L?M8@C`XzH>JdJf(=A8IH5#_ngPUC*z}T2ekQX@k{@zz(aI>l7YnGu$+xY1r2pX#mPxxc82N?3Htz~#kb@<S4^@AD-lWRFL4S1L|g*DtDd=TdS!_sCd+7g^5wUfL}vLuFD7q{akw+Cr}JZ0Q-P;$^Owu3cvM<#$((KvfvBTSXXIf`6%j)oSlp{YD$bR%E?C5UrS_^OsS8BWh6w=G9M2?J|DGK0&(%a24;gHM{2(tm9(<s<KF@{%*dk=O`y&>$j)524$V3>fQ#)+fjzUQtON>f|2-LWAUK)Z|3G&>v3IKQ>#;6Y`V#i?w>}y)-yrCzMD0U&ZeXySsz%aEj~`ytfN>`otjcel*@4*T9>AvK$3Skq@E0UJT{i))y4nyhAamsfQlPWHK821SF(jXeC;7yBc)?jCkW%Q~nD$qu&U^RjvB4)|O;GsU)~p6vH29OJ(uF#6Nu`St+DGAc^uzZd|A_mhxaBF`E4M9$B86qfU2bp-N`z3>F7A{%t{n_?HY^o%7{z+aLz6yhd0jhCFbSa%~_a0$W(uP#qQ!Fky9qEn<lma^(dp%M8KEYaJlkRhP}x1)5DoXSM?^qv|)h%!yv|pF}FHphteyxj7*-`uAZ2^6Ux=oV5A^<1yrW7}G7^Y&=LXle5r`1UU9$^tft#h#)J;DQR?smpY~F9X-y+d#8XrfW37MKn&$bzY!ecP!JDVBM18u)Cf2_!DEn5`06e1^_gd=alFtNanL`1S82E{%c^$*I-EAWS{cj}mZ?r6*1UmY`0`mk#@?|bkoovM+Zq1Qcf0|Tq}2>#_Ug>c`-DFWr-0mL{RNJD-IVnD?CB<^hd`TUhA~#x3Lx`Bce|*}S@anSkpzZm$_pkjpz(7#grDO`)MEa0R{kcxwmh@*y<e1!goY|~uJFD8E0F>PEo>)H!E=&!(_8~`)3SkFgEmQYG_&p+ek!<Ji+BE&Vru9|B$2&W?@!d4vQ!GRtDLn?B{b9c^d({xl^%Az1?-w%N-%K#P-<$X|6KUh&Jto$(oYlJC8KQ|@Jo>^I~7}i_ZBgqp&QGG|9gQpq+@)6zOEcc{6n4#5-S=Yx2-wKpG&UYJC)*sdb)#X!e3Q(7)`dSNWFMRfvwZcdwd1znk=v#>F*?7GfR3ljc7RrJO@eb$P7c82kel4Cg?WJTnsw&;VyO2J2y4Goqq38U-n41O~GMA0`ma7jQM`ecz8Szh2s>8=8%-+9{Jg`Q-P)J8%4%juYQL+;pvbSyw*opK~+r>02t^RH68N!G_~;1aADVt)naW!&E$Y;K0$KwiU?f@5@KWjTkwxI>(e8k+Y!@Ps^X2_d603+klZ9Vzq%Be90B5@!#QUu*&J^yPSBq^NSEyP&rv3T2Ibhe)^=>%EY+??`W3Sonm{XP$tbz{GoeuB&L6W=kt2MGFxk|D?UbQjO#0H9g7|q-rFfpXD+e*lQa)CNR~m^oqzt-P#GtS-W~q494gn~oHZk0_u$;E6d*`Oj&xPlwRg?~^pp?=2XVaj(atWbx$&?CSXjj>V<}Pphi2Yt$M6=Jtk{!+I9*qTu=j8W{6-oT`yR|BmC)^el&<EK#(K$j?joH<)Max61m9W{yXS<|EgpdOKDC7m<CIl+93qZ+V;s=FR8_NhijPsMnvK(HSqhM;KB{9GO_bF-x8Y1x}%<*&3>HD{OAgYT0XlV8NONJlpO)3u66$rv*Q6off1X3%N!t|9wmi;LM8BF&+O8Hbu-d4dKEPwIgZUUJ(MZ9{lI0@;BRMjTEkuoePZztS3j;>bTi2UE@>&N)Q(tbz^)3CyJHlg`v0{hwn+#zj4`nP(J|K!Q;*~?zy17rSg89T_Aa)hjZY@;o86Wth3g}g8Im3W1;I@AJ!NY()O{ebh<0K=mlKsmGz7aeL+adYYE(^so<Z0^isYsi0|*s@UiQbiCa5JDJmQ9cy&LGUwOl49*rx_wc6xZfaIKhfC6?Lfs;aAriBU-3mTD9kQ`Buy}VeYMHLO1Oz4yDfg^P8nu8;>0ITx|%n<<%bP(GZooJZxcwTYUARA{a#J5u7jW-a4baOz4}k_sm?Lq{Dz6#aqV(P)eI2alK*llwQt(o+0Qgp>}X1pdt?v|b!sZrf|I(D!T!K}Qplz@Wr3#Hod=aP-_$|onEjGJk1^R}irrEDUUwznROc}xDF{Ecvdoz^SYjS^jp<Kbt1+!4c~Y{<i)H!oz-#JoWVNyzwc70%n{`BdR`-kz9s{=^rdCeev#RQ0CLv{8TCr`8FROj%;Hm>3QXb=>VKvy_(A#A~pG80w?0|qg9u6p2+9dRRw^)qb)9O&_Mz#P8F2IEpcxa7J2(_$Ua}hnjIEjY3Y-1$$`e;W7;zqv&?~-D;E~-Z8LdyL^WT`QKn<-=qq^5-D{ji)wY#npn7hCCb6Uu2^lrK2S7B~YXy_Gx}<c(cob)MPx#Zj!|_Lzhy@5;x_9r3W9Hj?wX5?2#_IYSsEY0RP`XCEdCcUu$DzEx$2%eo1UizXDE<_2F1Z*Q`k|5^R_@p@y%<>lElKE@y@-jJLDNyS80^B~=Pw%TsE$gHZ5Y^k#I?uQKe912GNxE{#~Gr`=^yk`cO%nY8eGe0PNQD2rb+K2>td{5%U$7f-l&frXoQKG3E`B80dOW^McZXwPX^17hK^6)609yVbq{#*3Z#ew(u&#Q`kEr3WNauo!h;$)kig%qt%PDOvrz#cks7HG@awZ_ZH?Klu<M%@qCsl#EHK1#1wa60G5^#lAhKn7P{Z^$`3SWW9?gyN^+QG44b)Zs{Nup&i$=Wxpw7O}2@1xm)gJwT#h7~5SDxE`rH46nze1?B}_(ssjg*6{KZYn;T^x2(&JB(cp*!H;s?Xf_x_YK7?Thvs%gpk&{yMj8Nr?zN2|7!3^|<gg;B%MNlZT>hmg-G{3P0b9TcliFAgj@yJxx?@{W9dvW>O`O3(?I?K8RbXL7BX#>HR_qEP@kjX;0A|nA(bwZ$UJ2D$<wju{4VE+rjTZ1F`i##rx}c#EwG8@cCK;(JOVcZZEj7er0|uIZD}^xkJ1fSiomn*zeHPjm>=N*4rjP(jMTYPt!VJrXuLs?qsgel;5}aD)(~Ra+v}2<drqn?G`$<kqJU+>VN3~X3ea|u3RA6}}&_|?*>ocFY-85J~2xz1^)$AUiA3T`~!n!+k9v>3*U%#i+6Wi}s4+}ijtiL%A0~|9jd2$i&>dx`v{w)`7FRnA8BXfJ&T4-nq>f+JXAY0Yg{m2)nH>1BD>~((vus6#Vn7-wG54?Sp%IPzCa(bWvG-uNa)=*pbw<~BsiYedC<W(yfi?Djd5j4;cT?5dsrWfqqo+{D+7A17TMK%Ttd53)5k2LwJOckno>PgQ5Ln%9Wyl$$}W3o#@w-hNX8gxMy8+ML`rk_<-Lg;mv`9Geh`NhRL9eqA+W?nm{a6av7GCG3`gk~>3un|Rh=j#?$IR5L@BnXsaoO-s6Je>N)^jGP<k7}xKTV)ds3(wCdU!Q(lPVwHHS5`dh5*6b}EG^;yTEOoiEZ9HOo{BQc1P;=0@whUhavaM+*KNzEvkhY$uI#m$Jn`5ZO{<|%^()+7sjs!+EdJVCYA*2kN}-dijU`qSsN)$*N2GQF%;p5S0-T0Qe+dyB49ZQmn2JlSQ#4;$_kB}f#rTrZC86rU9kjZIZ7y5@*KNti=HU@{*9EkKP`|r8cyV4j&IAYNBf=m7mH)xZx)`_gy37#wymN*DMXAdD&w{LhH^+wIOx4{d8eBPq5nLrcz#7tMt_(h9XX~5w6S9d<A+W|_r?k$t;wL=`ad>f9+Jp68NBu^@7q|5XWlpc``7@z~yBD>Gd26gfcIISCW>2GAC_3l>d|Do04&s!+E*mL5-9Pcby$m{6n+q7Q(2n*K_@<bQju7@$mMn;%5`W@P+;vorB!rMbdl5M4<hLQ8IXn~Fy7h}aB>D{P>eqlO$$FrNmCHQg5LO;8y-~k1q|*f=D3Vbz*b_|GPW!s0Eyaa6J%c-;G7qoP<nOAW4<)ug%3-pMwTtxoM)pMF-#3g`ESp_QF@r-C*>H11WRFb>5Hi^68Ek|HvJhrxKj*y^I}=ko-5U}A>EOC1*-oG6$GTz;K)tG`(frdPR;=(`WVA1iYVE4NSkct^ys0Ck!E$;=0!N4-_JFD5yxH_jz#dSW6oRBL$7kRYh2*V^rEz}G?Q~%>eKp0KfsKW`N{{?3Px2@x)uLg9b#UWeR5<tc9o`ucucd*^>pl)mfj#*_Z8svwkt&}ueyH~e9K7)h!kfn~{{oG}WGR_iY_D<=Cp;)L+5+}P!CG#|FsoVGv*hizXPzT@{=MN0S?g#Zz1Q$zyp(5kC8Rv4QFX+2;VDlOY$xhP&zC@zkecf-ClE!fLsXc3Y`lFUT}3biE+&5XVh==MhR-x4vkF^Cj<Is-HmxsyYPM$$pj-hZ#9(&W&nfq%P-YyzSKk<oJ$P9?W~}7@oN->?W>Oa>&KT5IOBPe(HI|LIAl^W4@tn0Ee*5V>rbu{BSVL1|K<rqa-%SnKdoXJr$0xWP3DnVK6ed>D_4}m|XhH%P+mWv;;#WYgFp$@P*d(^z@c<vC<?|auTdta}gDx~TR#3mr-{Wx`t3a%X#T?o(Bu?25ZBL&1#~6&3)Y9?KhCBIQhom-g<?j`PLIym*DFPb?J3}C$H7Krp!0p0g1KE{#PEkcxKmqSO)C=r3Y!#!01sj2>s7{*g1;hVH4sd(dNW(Hk1@^wKtwsh<fnbn`sG%E%HdqwIq1T25dmXfI327Y!qb>3HOz_{rVz2BER&+n%>T=Uzw#iNqi5UOv5wt)3?dX`F-hMdcz1Y`J1?q9+$t<o?OjEvVv#i?Q72<Q&8haJ_bF{rQ38<adht?@`LVO+b5k`u3+5Wh{(geFcAhzwX8eSW&YPo5q?5U>Qy;l>K4l|RiqX~yAvCYgdrprd-b7wl3havIA8<CS*TW*J4d^Wa6_&Io!=|?(lfE@Arz$1gD7p??aOj44(%|(N-Cp*wY3mh+AT_YTq_x~FGs|2NM{%<hV-)9qgeZytep*(V~Ry^8#yf!|`aFyClwQPM>hTINcjdR`lxpxG+k?;?ALH<{AsoWs*nu?YDC3rb}hDMMLuBddePe+KEDDb|p!}Dz%dyM7${$`~BSHP7(^A}834zl3HVYyOEW_yG_C@=yE8`<8i&#hdo<r6InV$3@PN<JAnNU+e*sttU~Uu5YIanXl?_>0<eY$*%XkltP={IckdnDCt@iy5p_oHhh)<ht{Y6RT>d5|Q1Tc1GGJiI4#25=?(ee=7apT#5sE1GEFNZB<dHcA;4!of6xezAjSdiDP$4S1IrNywS*$hVK6O^|$PAio@rq$;QG&Nz#B|4-g!ZKq!e2q~smNO=|TCp43V6a5xB6EDNA05>OO&VY9)wn7HEh;fznmCL@DXsc51J5h73(pbRKi0lAXn3Dyb*R$2I%T)>O5Dy(bDhT+LYyI{u^4z0o<7Ambyy)C0EmpB#nP#11D=c2G#7e@kJ{+zE?c%_hmV%6&LRBCOUsk+*XF+`=Xpt!)?MGO~ao5;qm&8c>_0@AfsE;N|*NFyI<Xjn@0N!aqAE5QjHMFkjLH|#lgu6ct_GU04Cb))`l5vy7r)W&)uY#tEys2mCa9gKyF*{&?lh5D~`H@9rFQD~5DFgz~7SSRHW%O%!OK}Du031=FNWKyCiilV3t5+G1ih^nE2KNqIY=YsP7-mwd~zf-1%GBKG@GTnrO6J&feEVCs}5k=tfO(sV&<77SwjO`FKyf>CS2>5HRf!V>vbz_R?FTL9YmgkW&X$eT25Bv!jAq6@w{-n_8AcW790W3g)KqcV9dosXJ0@-{35a81BXjq&>!2~iGDxG5xAoz;+kIuoS<3k?<{qI2t955}A0ixVk2h?6e=g`>rn__hC@juwW1({AnfF{F31`8Ah&^Qi!F#jK0sGtBZl&hdnF?}{4IHP+ob>M)F&?QO->BJh$oR2@~0E2W9_Q=A8*YAJM13U*HiziB_eSrc@njvj-HunLafGG(_Ndy#S0xE+8I+!BRDLMBSXMD0HebJ%&_WAMsq;5jzx*v@+_Jbbdl;18k_1QAQe%cQIxxYxCLyvDd3H@V)@i!`xy2EZtCxz}`KBu#t|D;sD=-hKIdeeS)>Crjp&#6dZoY8&1ma?74{x_Yrzem}VDM!8E{i6~3(+S~28vk8)pfEFqs1qnAEKsPhOR?jJpgSrhspH@M&Y|n3Pn`y-!ySzdT|Rt1VVv(2em|WI-`|u|a-_7sUxhk1XLQ;0#rIx&dq#t)i?Cfvk28MsjS5eX(V^3pw5fztzJ^XV^r!wB%F1l|-q4-)OZom#LigSi>C^ZSx@-4_{~j}&ci9b}y1O|grQS`u|9w6tVV5jGs34(HsO^Fcl`3GawKrIpFtJcEbuevU_i1Ahk3m?Y;b4z_&Dsc<Yk+xF?tblREZPMuJy*Z{zB*dhN4C2)y*NC0u$D0xie-6lIWTX4)C+U2Sti*cA*>|-*+HN=nLU}?Fc}`+D@Z?O*qlawiliU9i?cDHtwo4omh<;3#1*m?Y~m?-{M~yBpB+vh1#~j9L+Z&Qtmp*YWmT#`wel#BG9`#%H{`c8PAEOmn3en%<Jswcy=kkM-SfuS3NG6A>viw7i|w`9-Ck_(-ZfqFKMEc6N8M`~q>%OI-9VIXJAajh5u0n<i9J0RTXj{glY30}D*hLHqHy?P|Mh;KBxZoNnL`89nx$m1TsXJD;#?fg6fc*lZQ7=UMGr~%D<{OUa9uJ%nOwQ-gff9LK6h=}ijspHTLR~cKG|nm(7uL|VcaLBq&`^;ur<pG?sL3OmnjGomwM{ubuao$$5zur_zWNG`O_55i-rY4t3aI$o)8uMGaVVm*gB4E2;JLl3;I<K;;xO?*r;5>dM&~mYYS*oX?X~Hq01wgm1Pzd^3c_xNGOAaEKl<{%R}{bsQQ$NcseYvO)b|~^h;GLy+^6+=n-~w-#n#@^kYZ)-IHN#_i(!T=#$jFsf^w}C4@d7P8j8L)V&Ai>k{=E#^=;$&zKS6zu4|ke;HjvI4SzybM})PAd|^X^qM@_1@b_vQL44>M>UzagvJ8%IByLNkb0>cbMthWOszxxkiZzju8P7C{#B{b#cHv^A&z&Wd(~GDG<mkdG}v`jZ(*wzhK@$-5UP|qI;PqI@r~O|XGbw;piC4%aVDM*BWC4tx_|MpN5w>yb?|briuwc8>+7<hsvi`npu+|lyfuO^B(Ue@=d1ZI`hD$Rv%(_luCI!tg(WsUnQ1-dVF6td;08=p!^a*Tu21CgxI8#6(TYT(=|v*QQM4J%?vo=s1y%2u2!oS<6=m=3>}F%n(v9N7nh(FbxA4+@stB<-KYrEJj|bJIR*%N3n5qK?W2+0G5`;<<4X-duWPB?1Q>k2xz=H}30qNlO2SflmdvrQ^Ry|>TV)Nr<4}@|n>03vo#sh?e284wLLr(>Hwsv6H$s__yRTQA6+MzNspxP#v4i^|wdJzV|cV1CYRv2)uoky^axF}yodfm5cRBIcolO3r*OL$bUb@kXZu9``kT$+&uX2CI9UM6Wq%rT-SAJbADcmUOuVGq-UnF3u!s6-%<sOQ-<hU|lYGHc1E{&++N6Qm9!)<wrC4CJZ=trFP6kEj@8t)mlK7Fleubral+a7wIJCg;JRigD2a_ndotu*KG0LH`&+R89S8G__MbkZG6GaV^G072$IZSw%&qCXz!YuL~tGNWG;G@v1~g0tDVFfgy0^fOzbS3twPy76@YyR`=SyNI$9?%(5rjWT9H>cot&8SRahR5Q*o&9vtGWH7j{2rX;S2`e6=>4eNokQtM<FnFoc23KBxpQbxwEk6OgLZ$ye35-Ia+j7FK~1CKtq2gArR&&5RLiH(ai;;`saNur4nR!5|aI&C6VqF2W19<rdn(6)t**11R>bPpFBd06kVE|*K>2{&hejXl!y57VYUxRt3)SZIOjCAvT|S5|2d5mnKu*C=CI*GOY!tO`cDKqge)dP2ou)?%aynDxGRpT()~1N#T=53!Cs+`W&m=3a|1vfM95nK~MM5PkEdUqv$2MB=qrETW7h%D@#OTVWbRD$8}G0~1xG2_8+bXre+$qf7-AOc(-b#FcchNYGH{HRlcS6MaN<M50=CUd460Y9+#LUdouY7gm9U<_o<Sp~aOJno8d&rnvMf2-CpwkgACEni|nSnAq+18W_xqM4}Zr34zqz@ZcC$VYOX-RgX$-zF7y<0f8n@=Dbx0lEqg&s^dt-@RZn6I~Lj`K-E{?RWgfG7k-va+wpb|Zw0GxMpbrY(5<Yxu>E+L9LBuv<KSzcNQR1GFnzEpRJb}SRJceJW>IaxDtQ0%76G3ItDNa$0RS2+Qb7=Pk`=U|i1e1=?Bd#1qWYLfqzsHRNEw{zVpX=n6^tt#n6--m2K54Q!C=Cyt*(x%!*a!%!4{B=%I*aX8*93bj*!O%0vll&{>#&{C2`<jVNqEdYA6(1t70D5MlRB*St8A$ZqQhKO`eX7W|=P^h2N4w=;p^Q_F3qjTA8b&C2<C3c`#|jAgoTtwN<q`B?lje3@XVY18YMDt}O=Jzd9ARRJM4j+Sz&KkO5m{z#B4{oOUb=ZxuCG^Hx^ILBCj2nJIO01M3E7+n`$~li>?4EVbedHikYYf1F-M=pCwH>c_8T!9c+H6)hatI1-JcH4sBMBX;J%wtaDzj>~0gcfo)de2=ekMi_6n(ng5Ku$!}NFA<ArCX9nOf=w0ET4f0Auha~|nDXKqa;an?kI=o-*v;@?ZO)JKet-E7DRhovQXgdBdk-3)$|gj`FhL?=0=kb7c6=A3ll9I1m;Y$>DdBVnW0g&x!gtd}=<&U-Q2O`BM|;-)_}>3}a&|u{9d)m#QwLp~(4Bj;yF+*I{`MFl_38RW@1OoI+x181T!fOt9nMMN^OjRi_&82FBaH6klx}Wxps<6SpDDYga|+>naMFjg{U@XpI(Kl=kJB}!Om%p%<BW1*CK6r?g?Cws0Bh-BFPnj35jccAO2Uyk$0}<+8sQ>yre6E7{l%&+u{W<D?E;y0A4Vg3U3g6sg-)llRaGM(4T3p|X>!-(dShqBnvM!#rhvg1%N34}3F7%^MpY%FQc>Vil~tY7yP|&V+{hc=j}~Am?4t!CI-lCvPN%fb9~E?|gsMj*uurWP3avung&Pmm>2#(Nr66Imo7y@TyO|H0Iur%r3K>(DWtA@)3*r#zE6b{jH~Z$&v{6GqKE4LRxl(mqnu{3Tz(2Jl(e5uBW(pdd&}yi_4A~B!j6LR*u&j%hseLLB7Yl@5nLL$>2Rxi*7w$=XY-AS|_!CDW!)msi4F?Vu7E`StHVmTD0Ky2ARauk#QE`*H%hBLWVlT4ytWl^Q8CjNPSqZ~6Jy$P@sZ+5Iw$)|wh-s^9LzhSmaoWPc@Q$ULp{kr&;evz-78x#3ps3J*GfXH+Mi#>RzR$Z7y6;X)8bMz7>RKWQl72-aZVuE!GK{Uk|1$QzxHHwq)R!bja98x<=d}I3j~MRQB#U!FctS!EK?24b8&+hpBJx2PYitP|TZ6lx>#4oL33}5sg)%y(X@b)d-@`Ob6cwVo_i6-+#RPj-4iQ>LRjUZd`_#2+?2MS4v|M$)%iF{pbn04-O?^-93B1h`p!mb-&W61WyqA};%T<@8f@HP|1z<uk)sG5_1!WeqJHqP7sv<_#$iiZs1iH9QOp<nj6m%d39(W+(NB5?;T!$XNy7v1ywi^y#KZL}&?rDTABO3$p*<XjgwoIEY`!15>>!xvW#kVT&_ugrl`0>UQM{)k?@7R=I>i#5;#<@?Yq%LuHO4I3_hsVC$E!;W#Uq+Yw1eA2b9w&6p$Fkj{crNlkkJGv77D7rVlVZB&*icOPgrs2WV#n%fd_eAJgD#3c1o))npHcdR>^<QmPBMHH3XacFc@4R=PN&l{EmJd$p;<HpzyYsDsPxy#DH;I)0H6iKKmZ&Z5y&L+a5NZ8q9o6RKZJrwl!{L!)IcGRLOcYa3?$4rVn6{52nYrM007^ZBgkmywNjAgve;6}ss9PpTcooqJF9Hr43B6>eS%m-H%FUELiBx<SOh%EH54BH>UpC0vHcr45&yhKRTw@&1LRY@lfbEKK9{@2ydZ!jmJvL#jQ~<6$}8Mc#rfQzRbcTM0u$MqVdshqPlKuFeljPR!EcwRx9>N!=|^@L57TWB^|$rjEg*F1<%|Rkwc@*eZ2`FLDJG?6A_M^;h;T#~#dC&i^gwy6layn&1KxZF;~Yg;q#1Qk_PBPahgyq5=MU`*ItPw)o%YCtT6iz_L<_Tk^@#)^`ls>jX?qd5utTTmu@UR_vHD|euehp9@Xg^JHO_@xLfYs++hwf7cLN^}id-^B_S`WUiyNcJ<Ut*+vR(BLxMZ9(`IsG(XL3}7q<Tay0H^H3l!y6-B8}Y?GZdIMFWN&Z7WOB>L-89mOJnp$lZBd+PGZF1$RE0oZ;?u3INR$-GqA!}w5V`{C408wl6<_3DA_jH{GO_9kchH69gwWP=uV6oy=4}C>gVm4``oN*?=m^G&vqYse!Q#1T+G9Kg|^9Cz6W2n!g9sKJ94^8JT5Oo#lXchE;jUDf2}--?;kQ)6$`_?Vrz*VIsl;eO7zg5+`(F*g*o)6046H{F`n|f?C58L`4W+rFWQLhQL|J+)tLEjrv-;4fb*)1C1+vRAjYi>!nmi|_pP)Z4{y_Y@)DEsj9$`LgsbE4jw!{fE9i&$!R%m^m1D#K!cd(yn>XwV(oqHw)uD;waTrX*OFJ`T&+%s~Efc*H=CSt(R>DVcRoJ=55uuWwo1SZ6A$pcLMVFQ-0#Z0zBQhLv7kAwMSBeglAPiw;g5O;IQfI@}*lm?q(!BlJd|pL;m+DUoZXhPmS}(Nd?0YyZ_@(az_<A!jLgeuB{qc>Ihe9FHp&1O_H$a4dVkJ6_2=l#67|G~1LNXs#dW2myz+b^@`NYbynGdE-x{ZgT-cCqe!jqA`4*a*DAI_syp;AANfII-c``jWkamCvZC7y&(IEtr&k9431tcI7g{TpD;QVDZzf}g4bXkwwrGVI*f0vzBVd-H*0D`9U00(iR;;KX!#+T9W~@U`+{Q0~(@VOWZ@j)18=G6yQHUGs~-+NNy4e*>^NX*8aS1%*Lf$X89**%oVsaP-N&)1-1MRbWHX+v1_?_dhZ-xeWi=MCE#F;KqD9=KK?a)(Vnn{*t$I*KBb&JRYoGK{K|fMz(?jrZxSHj3c}q&I4>ul<06hI01Je?B~2hu*nFk)q_`|$?;yiHaZpxRGJg^_eMPE3l3pR%5h)tk_SP2-+Lw|K7fJxr@~h}g`hTv*6Tl2aHV^wpk&3Z;n4JlLnMHYe(#L3zqk7+CgD6}#p#6h`@u3q#=RUf0?Y%Bbnpr|$%sA8{bmK997Yblj5*&{f=h~1^7F0trumQD<NTxf+X?LI=Kq?~_(5^V>DQ}GK`d9e#lc1<p?!+nOV}bCbg6G)lP9UD^9Elw`^a3LImPvMU)I!VE-+wMAyxm*emDeIBM44Vv+9wpO}_E)rlWDKxn)YfdG!Q6UrR;OISlAg9|if&qSuhS)ze%m+5HGwM9wOj5l$F?Xqq<3E-lB=*Zd&!oBt3kl6=R9ZfmG6pP-<ly1;?g8Dton;3cvMi&~`nz^p~OtX3VJT)pIA+G4-z9rhHsZY*(&6O-*cKdvlvL}=Kuu8>%y68jRl`Ad^1iKAWM`}zYJp0O^_1L|)-PDY@Zl^uaQ^iV$^YZPSpz6e#IH1^#Oj*qSCPMw4ClD@U4M{*&WJ&hNs^x-G}vcN*67I-0~`!3P$Z`XnMmCa?0kHHwLh2-#}WW8xaG_L1a(+q@Fuv>3xQ&fvQK%ykF_^%8{6|Asle(;Xqh$l*h<OiHSaKE2r+jNID#RZJgjysaLxex9v?yg-E18XBd21Rk^3tytHnJEILoJ8ZJosdHXr_&eOR4WysYtXAXd_2;{6`hJQJlNej<4U@I-1&GW5|dE?WzNTYidWJl#XwzKoV3rk?{xYU0LF8FJr=J8K`%Ax|0N{qId@S07I>Q9{t@A8uRaJXihafA%8jbwh+P<<f_woojrcj=MC7C?;;dO)7CP4%XviP?Kc<4`xBA1Bob6}~uQch`X`F5rm8wE+aClodTUBftsjjb<JkG94R3b4Jbemdk8z!|j^l;5SVI-GyVo8se;=@C^{m@G;l70A<-`x#f3wWV|z}JLO!=MFnX@rG}<dp7<kqKY=AN4fD)!*iU2_zLJJ}v}_A&n@f6j%M_`K;$i5@nV?hE-G&sH^9#Si^|vMmfmWN@v_B=H-*Op*=@Q1PYX@JyU5cVhU(NfKDA}>AanCRMnmV<d-%I(I;#J#z$go2#wdHtsqC1+=X*HHVzBC`kt>IIv_l;MQzgG@3@Ja9OiscDFSl^)>|^Y24{3SY6Q`x0B42lNWtnWR6lAYxvwHbG+(pFPJ>Q1VLsi~ze$#1)MLUX7SGg3xictcANQLW=RT8c@RlVmK2b?kXGRP%lmw|XZ2A70a}4ldlIl-UDIahb0V@dct=_?@r_mdlCTJ#5mC*zX;4o|t3?E=hN~%?!($v^6U%Tyyv}yW1<<1xP^0gOIeCjooymf%}FHx9IxFjS(1q}q=qYAH#+XtmQL|5!9D?y})3MK%Z50GR|Y@n<4p~}Q%xi3!rxyHC55aC5NK(UUVb)w5kuq@>1x$U9?UP&~>Ri3t`tMrqJciF5HQGj>Ri<7&=MNW(ryi5KQ=|S?qN~9=1aqk2eO;z-}O!Ub=Pug&^*~8s$?yb0g18^J?4tWdLkf>%WvG>U;6&B>NsQQoUipWxd?ozhG&1hKPw<r`C*N*F@$8F~$`a_ax(&d_=Mn?+gBtaPcvQCeBAj-SZq6LO4LH(ae7NbxW67w+X<{K@ZSL0OSp`gahqpplNF=JDjRDApSY?M6MggAjntH*Db(AOctnDg3qZyb;3=FBJ2<%P1o>Ozv>WYo_bJRmqx5@;3PxjdkBdLwW^tLo(^08oIH0Sg}KsKYz<dbz9QL}uF2OKMQX7Fiz>qhcMebkzG5Ly0j3dsnj!GBN!6s|cXh6Kgwre8iF$3#PxCpb!p7*gFPKst}dq1gh)PKopdu8PglK3zrSXK$_m_8FVk7*hOVCR8QaD0v?<Ak2|!C^AL)ml*VnbRNHZ2h2HPdd~8rMeFhzesDwccmx(Of1;4QI(U)zkA$5bn$!*}qIkC(rU2`}27TpLd+=X}xr*4h(1pIV%p$a&JbxaFv4RxVja<@t5RkMm8^^>MlUq>61l-J++m&s3qq~rk05*n?1zPs@aDUV2mz^aF7wz6AaiRuT!-qScJ3Dw7rf}~yCLu9w%J-A3J2QBE=>w#&ru&0*RA^4E9KtnnA+0vt9fQ$LHL&Go)i;pe6(g^Ze@VQQq7om@}g4>4|<R`yo7a%01v5oo*#qsPAwO?paDl{wC+Z4J^_Y=KU=q@HbD((cJR-h~MxVQoHk6<Eu)ygj%4u4DY3P$6YkfEpLXBu(nq?XC7#A|r-MzO*n=SPt3uceOPz$O2o_ip5ZAMu9Q(``$(EB1z^ACyM1jNC9y0^NQA-W1BMV^mvii__$w+WB1_YrW$g_JpaR6Dset3fz|A*%dE7DEfgjMs&YXuG&Z)x*`ubutO&~X#m5QpqgJ-v%0d-Wg}Em0K3xUt@CqiW3^u!>)m)pImvsT!bJ9-KM*>Ki>`H(I7$wR8oPQ^F_{O#wlA`)p%F}5h?b8xe~|F?Nqm5U_y}8Mce6*j_I0)R7ud%RuDY|k)O{h<Tq{*&d{T6Jb^mmiDlni|1bx0^Av(s#<j>{l`w8O-%Hmr|<~wsa_<P`c3pWa^DeFsR`Qq>D)$2b3yG)=5g&|88)jSXGZZ?!!<b*{@pZ~ZJ)9N+jW`rI^rn#5D`xAnnlnq8SN|fN$pVAUkgGuF9{YlJAn$7C=M5)2cj71%}Pex>@ib_JYPkyV~>%J|c=3V2+^f5w(Fl09M9ZFPy2N<X)?I%37jlWC87YrLA%nnc+h~r6lpQzUY8Eq`IR4<q3Z480-X7|sK5Jx+?^nb_V|G<_EuldrkS^<7Hvd7x)fxE906kWiwl%O+Zp4;bw*X{s&TA80n9fR;6L0W>bYAT|jNX5<%6_5>Oq?i;DGWn}&W6MsZa`p_7ohy0%7Jo)va6yR>FT<)UlIXoRc3#1^;-7WI4fq$^)Hw0X+%$*+8#L?yb93(+t{0Wh<$9uKsRnbs8szo9litNawA|tzDy}BuJNm%uZ4%P5vy!7eC`xE08c-0i>*9qxgpTOOD_KN3o=>d=Y~f9qf@5qY#n)w?2JDMg=n<jg>hUY?lMJUdD(5agB20|XF10VkIgv(f3HO7<WQu*)K?g}4cnmWZs08*qP3_Hb@;mboX!LNQw(sAfI?crHDlJ8f+9Or`kso$hGLMV9mZiOxvKdV7*KOe9el0EO0`nNe1!jtB6FhP6^PfFQiN#9M<xkkT6a#w&|6ksJF!^|DIRG8!AjxN4pSE8=6;LivK^Cn8a$exb==U9V?Y-AC<651I&nWp1ZtOb+ZR!bD=}Ym667sTog3eC{nEOh0nm)5;AYtQ-i^<7;mKs~hr%sX1eRl(cHS0Z+OL(jVZrGsxXf!_A&JqIavDu;^&wo3>G8Q&CtrP|+suI?+WQ8!IXYavYm(wvg^aQ46?~7o}1Qpw9`TEP;dKEvOAN**P8VC!nkA#?B=WSBXlYW}7UMb*rCE6^-mwy$p&7e7gayoFXE|j>c$}UpjH8|?R%?E`kDh9W;keX81o7m+$><RJrqf%a(vkou$m8EJOfAtOW0VAztYM2V3p>Pne1txKTe0<$U+sH%J#6cKY-CqTIJ5J3dEIU1)%FUlfvWDcwy6H_+l7W?<3xb$8S_tK+@hy?^6L{S+<i`%#suJLf1hPFB5;igP%b2t$TNvz-?HP}>>StHbGo8sVy`HaFFoXl8D((q?!$nTAnB3f5YE78$Ye|Y`h)7B-=O9^)z^!Lh*3|_<iw0>f_yu%*aj9tRW|&}Mn?&!7Z6NJ>Q=N^__7c%!I61so8P5pBvf#_ied(PTXC^SrC^H?UctN$`t<F96F!H|-z4TM#_EfNj@0u845S1f0c3jcZ9FTLK+%<X*mnq|%Ng&4aA7*D+CiMJ}cm*3;+t<x_S;DYNMF6~UY}B5KvPv8xFm&sbY9$m@wl!Hf3S*t*F`2sp7g#$M<xu~M!6J%yQi=bONo9l@cXLQXN>!oEA7vV%ymfoREgR3jvARLwk2YXDk}%u56}0a+hOCaoZDhA(dhvm5Tz2%<4HrO_&-jvdLn{74c@~+f3{H}?W!?;zU7dClniHtZNif%IF-kf$Gjn~3<ZeJtb~hO2AEaU9WBhN3bZtigE`)izY7%LnKfuWFGf2zP`UgVI&lO_cBe5~tbxwvBoDFUcJPFw`1mZ-q5TC&*VSqtdMJPZ|htJQ2lYfH1-Zg~n8{7{9+PIfc?A~sZ<SVnnp+$*}Jsgm4Bd(9>W=g8UFpx++pzp3QPM%zZPKY4=T1^<03nN4vV_pIb)6Kn%lA2kpHzqz#{XY70;1i|psme%7dvc>QnSL#}YiST^cm|b{SzznB&;$Ey>roB_;7?r;n!rS=+8I145Mk-M(Mg>jUKB6kS`Q4ipn7cRTtYU-QJggl1G~)`6U30m<uG?*2Y4jXA7*7_Fk9FM&tl>tgc&!0px}tGv>}#WP7yL+f@am7TTS>M<NU8h(m2<Nbz0vLc-Xz!T`a?i9>NjWj}8ZA1y+5AB}Of#;6|okHgHVB46^+j#2!*epJuR{Wf)44EpwQ4&O&TE6|aOhVvb*9+qid=(BXZeH42)g5JBbO5x=Te(`F~+RlwSH@$DESj%!IGCq$3|1TS!l1V|`&grv*JMw$VH{kj4I%^$Uj2m^KK_X#>`wY!{uqk3P=Siv(<Af#s{7$#PY33Lt2;WF}{qhF6>Xo)jp!RXIHWBhaMBeKQ!vDXH&nSXvBl_Y-Q?_SCr2=t00F`*Xm+jc{F@8}B*pkaELy5Fv={R)H!V@^lvD*U7{6{Ay`#zR+bL9Bh@8hO`4w?k172P8ZIc8mijg%LgOpKH)UU~1Nl@bUC%;FUb0J3ZgO;WsnHbMZhbg?^+0sYeN#dq3{;;pALDa3w%wb#P)hkqx$Be#aUpEzDLckgaPc$}Wdn7omcYNtCA6^2Av8@RKQ&UA3_yDx|L8VusQkQ^)_blvGe+X*_4^vJw%>Vm$<8$eR>sT`1SmdU__j_TDZdc*o9;B_?stk(F0kOLbEB{sq7RZ(km3w_pt}RLb)_2n6B{8ALQ2v!!(X$_707suHoE?=9OHO=`ZiUd!y-^^J96+30^shGh<m)-!Y0anR-;UlU0=NK`=U<V)BRa+fRCDKkq>*z4kq4vLo!wESpAr*i~f56kyX3OpONBcSW?PsX)>)Lh0#*~Am!k|I{t2!vLS|G3v*B_U_f%00^jvlXcj)wTmjBy0&E1d@zP2SKSEAP3l<eAR+j0Z=Fv5-Mi0B(-?G>fo{t8m-#j0cYxw&}-<uNHr!@txpxp`(tI`-qO;owS|<QPNWpApmAX3Fwy|{hXzc}3NZWIP`~Y*{|4=FA{#;@xOVFi7Z~Qi;~Yqw81_0v6B5uj_zp}@d%fA^b~5OoQ5HXy&tK=B?B-N83KP3@O)>h0Po#zwg0etqj8e82D5^3@Sq60i6)UP|&^Rt}_N;{V4y5c|<{SGwVC#|x)=?+4=2GSi<PhN8Vfs`IMZQ^he&RPkk_~i%8hIGjtbO5c+={9`9)nf0umUPe6+@+Cmw-%?c*gOpkIN&RB_{tc!h<T0{0vOK|B7TF<@#l-j6mX8K71_vqy5o-IMAYL>p<Q+GkbzXVcaBuWx?Ue5nMOnqj?_}d~~me(a{{=v=K;TBEC%%3W^`QTpVnmb{D+D-z8WEpl17XR((h;`bA(}a^^#{d-+y%>7m8_2-e&&4NEx{jW#Tx586cB{MJpnzS&=tC?Tbco{OscuAl;jyI1jmT~OO37K-|qX2Et4d(7u@sQ+>hA58Uny_zDTGhPe$P&i571fw`lWa$Fo`(yF%o19nCIB5D+tD!a!d<Ki!M|m}NHmOt*h>hfYg!>P?0eQyCSPqSwE}sg)yMMpoZ<g5$m9>QTG0#1rdiHw+^@N~iole4JGMI0`49{kSe5F!1Y+#hhLKJ(h88d?ud?W7CSZb%kHKG**ldZOog<<qts9QDkde>A0OzlOqWt^K<cMlI)Zb80oJmSnAxRo>H0hJkSAHRm$utG$Te3{&>RJF?Gxpb|^iq^528wt&9snF;qfC$l#N(~!{+*pqGuf~(o7w9m*mrs|dAxd}Lu^!z82`=Mk!I!GrvRFQv$Z(-<hB<yS2n&J%)H1{HWoL%Xjm{1qp%}v;92V?I+pU#5B-)?F(teJY&I~0As~fcE>JViWvtsXK9`r{Nx<08rOucb@5L2H7fk^60xO<6l)s*nl;T$@#uhVrPN(Vf{!EoTc3TC~AXP^<|qtHk>KK*WL3JKxf)LzCilO$w)2bF+-fk3bdNe~N|?y0lP^rF4(7|3UguI`DKj|^qdv??HAs!{1sxb9EiEIMUpAFw!Mw)|~39&5k7B|=!Jsue|#I!$h(<g4c7f67<$o?+wEE6m`g+-+b3&mU`SqnhN|yY-~A3U)LHE({tB+tk0+%6wV0AYf%4tI0?Bs;0Bu!l6yK0_F||mxx4plYW50L-m236#Ke^JL{j0?C^<!r@cHaPxHh;0vy|bZ?3-l?9N4@!WF>FuVMa*kz#7C8HN%@A2Q8|KyivlaKiws55;qbABB^jF{n6F1~k^i^BAY7xVieLOyscoJ8X{&OZ)&p8YEo$k?K|_IYz*;-AmH@rQ|PLi?w>X$(AHcd%iN7VNsdUnW1OOK@xJG04D3H2$K*@U|sKFX|u9EC(2>ALPJ+7_I#K1tXjCLuV(p^<P<mf?VHuO0G;b8zvRfjPz}-qwUKa59z)i-qIgf(ztn|j$BG@t^}K0N7QEYvRf_)Ne@LPE-Y0e59Z{AS5R#HidDt^`YTsF}c}FKC4*1Mg+OW0<9WG}{crT+}+H*qS(Uua@W*wW($CH@LagQiE28IqN;gm@BjbIeGq@GwyN1=U6T*(wp#oP>0&*3?WcF~%5pOT|lJWZ(_@%B0Ke$b-LQUPWRF1BnT#bnu<!4rj+4<>hk(Wnch=Ny=vvcJPgM3cl$h0z#W@j4)xp|fYlSFCu%;XBjr407EL=@X7S@M<ijt7y2tE+(tzDm~&to2!H?ERPSlH#|-0?>RG5euY#kg#w5xI}uSr8HmGz(3L$iyc?{Ho&-xEt4N6)e~mv)%j>vDB~Gl?$wf7$blfM_b~}pUPC|vk`6NF>vY*fjE|ebTh~F5j1c2y3(<Vf}GAR~Npo|r^4t0O@JSu`Y#&fq_21T)s3KS*L?tBlljSe*$0QEPr1^%L3R&l4B?O#pMWm%<fN2yMEk8z#3>M`{*7&Y{0Wr5iq)&i!k2xO)A+M@vmKnrbXVhMFayiLvucpQVtWNM;=nTwmH<m(K2wto}u#=38!+ncWnWdmzLik`c-<3hOZEL<_F8XU9DE}5#You0S($2SNzpRPj@r7f*E)%N8Wtw&|Ape5~Z+M--g*aP82*fG@*;Y1WUo67X}-`sHEKac!@q!3>`mU|OQuHuvnQF!<RXi`?PBh!s@8o<a3(S<6sU++8F4=Fw4uhN9ioPXI)ua*eUD4EVGf}&cliAfypmS^E&0Wk%F@hY!W0xPRJrQveI+%6Ob_r>I8Wr=KWFDwu(raVE`V}-tJWEd0FgO2^Yrb>sYYAuvN6*^v?i7{j{@S~_iFo9HXXiTikxD(Qqk3#~z$%fN_4?w$u^{*y))GOh}q#bdw9H)=1NS~B+o^@*ZgJ&3*5)2_4Av)&0i&Ga2ShjsV)#l^LLX3v7W;V<LU4!zP!o1QM8!@B(|DZPr<Z{ipDdw4uZj5LLu>}Z53A2f%9QKt1vF7w7zZLu^C78Fn6ud`GoP3d_exgcusQeE6R&4Mp{o^n>rYBoY-m2jm`@A%^@~Yt`g;j%_V%5+=C1gSBSD03}YKUnvFGwNxj5nVSJ0Y-h7*#_FP(>S2f*nAApf0iB*OJj}X3?mq5$AR!j+NyA1TOVGA;z&UguHmAph#-HEWd}q1`g7^f1moBvzJ6!4``Vx44FRs(t@vN57{_&p@R%ch$aD1b~_<xxqh|E`}3w=7Iw4vfO39if`&S!rgyVa|1=x|T@)N{t)0DuJ8{(%gFPZEr^OAM!~Cy{1al0cM~VKu^7Y7%nI38DN{jmOs7|O30_#O9u9lM<Dc9Oq=vhl@#tVVmMHxY&PJacGiTUHGLGlto-V)_9#-_v~12PdRW(nSZ;o@{|FzXzqg|Ks<cvQcavL~RiXMP$<<mv;hW4!$GW8Hs~0WhT~!FbxUFYyV~eVNJLK%6lw0|GJuDYGeG%FdkW{I;(+P6tP(6Dvfrs2h{6;lo?x-{y?A!BObeMF8hTx_97${74FT(i)XqjT8!^86C3WQc12;7^mas!U*P4`>bR&Xt*ns=KVG<=%6G!hwd1IjqmOb!d9@OPDR}F@~5)CzN=KXh|K7{;MqpvJEaa`(5jP=mb;}>D2K`M)+o&)8p>0wI)3Ls*yq`z;fhYLjxrj0TX#eyhxqXWSOxw7z0+}d^bp6R1lcK1SEVIN?dT-kamJOT-;5bMthtIQPMkIq08xj8jQm;XVO*vjizy<D(>$O1n8Z9F7>3#$G7LlD#x@foQ;_2S5l)KLPY)o|RX}dt))0&?-i><<dueJq%Kt+)o=lMdK?*+lA^Gz2?pov{UgUEEQ5OzllRTSiJt5JctHR_K%u@)x!$R}IlN5JdUS+Dw@ZK5aUbD0{TZDHu&o%w>Ha(}A#wFB75egNJ%b^Cu$cf~<vex;ca(fkfn8>IoajIFxJYeup(e(eQ=pe<T_-(5_f)eJUQFKzKeHPale+FgUGlJRrME$P(<CDyiUC_Cuk<XPfw#)Coaejz5^54`x2+?&`w=h%;qV4^nY!Q^9>N4F(rD-cy9X~t;4h6FqSyvfKe)h%To6-|1QId%tZ~%F{A$B>n=pq-@Syx3JUawCt70(O#iW4jkUZiaKuB~F{#W={(>pN-a?hcYCf<}-?Na-A9&>S7-&5<qV%_i0;Kv|1!Iw06rxyG*rLIc^*J!3+@+2c}xW+GLyoygwExI|Thz8hgtv)Glpe%a2_Xxn)@$VBW!uLf6FWl0j1E@ojP(J&>t{|B=dkg@CpOaI%vk>W<|OcbBN_LMCxT|iP8N!Py1S)+jq342A%Dl@h7%dQ)WeiYHW82}u5;*0O_A-?B0*C_Tb$)nI^Ki2`3OOi+^dUpQq3tkI7ec-PQU1z;|Z}yKLWTWW#&KG)Ggc3b>T4cdtLG<N`B}~1<@g*?5LzG7t3V|BiSv<j2$gD6|S@t&|lyF)}{Cl+g?UVYiSyZwPoHUyfseagJy{LVX-fB{StZ4KMtZ2|0SOJcKwZ2aef+p=_4D}VF`_EyCIH$$tFo)qKaD6E^KY-jTM4t&Ow<Bcq#8r;I(3~CNM3dXc4+4iC5{t(l`q?cXlU<=#OQ}8n?_gN<^iNeow%#@|g_Xk1;;I=(>s5+=9pY6AI$yX|fo1=|Qt123^ap>cFi;u%7_Qan40=e3Vf;b=6aM6@#2?MXAA4P|*K?VzD+~nmaGfg5DSaXdJ-TZk3c?gZ4@xD7@BkG?dtN!Jz{|CMjvJOdVExEH6r3cZc4`UzABa+$eM9xJXkduyXw@kvd>Fyv>$1wIQ()-vQS=nlp3_q-rR&657Lr4!Z-nxL;sHHnH!1w*Dfj-Ik8fKcBu~{lLL2Yy8*(}JP(DVv_s5t`3T`-o@WbG@z#gK<OXp_d#i;~5L8Upzy<s$;{L4yYnaAn%-lW$t3q$isL%<#JT6+X)fpQe^drXn9i6|I78TR|pd^Ev0ir9^7$v6h7fFtPOZwrxQT%Uw|LKMkI__j7}fJg)2)<4eAzLrR*U@su`u&DL{MC;3iA~<7B!N#gps%T{lRTMyR4koj0jvbph40C45#N2tWF@GA0Nax*iPh*radPHbUFH~S<COniFF)NiPca3mPo#JfHH)Kmk$imd3?p_eQkwiixjkG7a0#cI~y?Szl|Lo|`K0?Ro#KCaR_=kn^wcCs=!lIy>T(L!cY8Td5!mw~?ikZvd=t{6HVHkG<?`EU7Yc?MlJjzD~=<`u4>x=SI2n<<D70P)`dPHvwe*FRltT}e#!kKX!pn;R>;P?r7Lc9Vg{n#mu{=)baqwHTP)2nX>UHgfxGuUW!>oI{>88zpbBB3;#bk!<wAPvOt>AlX(%jJ#Ja#orWjbWVK$&OWujWXGoV%@P`-)oZyK@m3v1~n-#ad3#X0V|h7P#PuIBo+PXyP>ZhkVEK8Bf{dWvd`!?D-FZLUU(9Tx;e=>H(JNA!sHU=iD3pOmqlX5(y6}n4nqt4wK-*<+;RH=S5q59(gqO1u~c$y*xzy#ArvA)4E~2h)PbNif5~By(x<)~EmX3H=ea*5)jmli2IQ<vb?~&l@oD}nsY^|fuj=O=Wqc{_BD4ES6n9!qZG@nw3RQyW)4fO$*!W$!L2e9*$cWqwt^iS-e5?PH-u0^w9D*Ju?v~H?OC=_Xe^`IB8oZ#BZVq(C@#N1FaHRPvK}Nk@Th_B!mKTf6!i<eDuhkO8nqJC6UvWNQ>&JasfSc5}POvR7xpoJWh4E{1da_OLp;nmmBKN$n%k`=F!9>HiK?LmC4wCp|!aO4FJfqRD0TEe;bq44SdFvC+ThAhr_b%^JK1JC7wU}I;J|^>+fPe5BE3{{6l2MBaM?IdaDYbU#$fw=*&unGyAy^5Godz|Df~m)cL2MU^41my+3^D8{<g6%vP69b_J14z?&rP<9bW^RjYt!Km4>&Wi=nOTcnX=o0`FzDD{!M{T4WF!B@d@D78HH~|ore0H`mY(TSWq3!&vgG;zrnW!@WDlZqaX19d<b$Ao7Y(E3@@hQV9dexe2_$Ult%Bci|2Zs5Z-jr?^xlFa;%DjnrM0sgnY;xii1spSxiX1(b_(?dkm{1<UPCqEs_>$C1_sbK>D$T=p^4)B*03C>4m&)V3bX$a;6B5X$3-xDZ~-1v^Ov52uh#mV&Tv)lXL>jZbie^2-S7o)i0_QCxydk;M74wIF-?c`?ab5oU0V?kG3nEYI=S+6?ckLO}Dq}u{bq!OPd2SKXw}VtH@7wLlp(kV6w%;97K46h`mcpvWT2sh-o2g8u96zd?JuKTHx=+2s4)g$rIN>tC#|1A?u~)D$9A&<vUpjch3u<y6%9IG|z=leiZr^gl$*ddMR0lnM{%jyS{|*v-Z}DY-Y`$+CSLPPzL*?DIe$*Np7=+?T>RDq#VkJj;u(=4^^cey3#xg1HW5VRAOp*RUv}H{CQ1wx^$u#YD=uuAA}XID4~9&vd^sJkg8fhsS`YGYhZoB_@^JYrv`Ghe7dLd3$JB^;8iHMQjVuTavSfb!x&lV{K9dQ!CQ5Bos0T0rSwi)Y$xs`!LF=Ve#-gl6tNH)a^h<#x=5I4Rm$!?h$8XgDt71UgcZ!V_Ex<BGQzW1`vhh5+9ysS>wC_+4J1zZ51F@-aSN<%XD?QNZ*y_XvHkF^h`b}g>y#0x-F(rqNv?`WJw#HPIVK}D+qETh?G_=;8z|yu;)A+Q^MU$g0XAF6B)OFrssw2<o$6t)_^xt+v7UUEIsU*$b77OYxib<@X=}wnwezRkNpP%}|1bME92b(pL{x!3k+pNrwU&)W{8QL>=t3e1C~d-rF@8vBY!2U?>F}R@sx%c45>Z#r6_>b|-MZN43#An!iie=cVseD8RT?X7VSo6nqh6UE49+Yq?ZQUY?<_@CDZswra3VgfAF^PQCDga6wVe|Tfp1!#Gx9-oDj_KZ3%sQWTeqtOGldl@>Xc~rZ-NfrWe&u21z5PWWoU%0{y0Iz0ix>)oFP7?I-RJ8#F61kS*xKgh}*^GC*JJ(QxLB?@oUptWy>U`fc2tPGo0KJBF7E6Jv?h)5qX~I80C=Y-H3lb><($s)(Fgg*vuU*>VSajAo>uyQRuZd(P)vC?wn=UNX}8C0i324b~S2jOlu=k5pTXeJnVZqVNN7SvrMq_)t%?#i6djS_>i&D{dCK-$3Fc*9r1G)x}EEP9uAC(e<pP>{|erZpUk?&en{sF$TBXF9EZbi5EyW)g0((0Bbd=BQRm66NXd3ZN<Zy*+FaG!`lvr+#UZ&_WCR~pY>CaWf*fyUu+MiC<dVfIRt+@p+1i}&pT!NMHuA@qW!0u=R~N-3;pjH!RaRJ|^64R=a#G%kH2ok<GO-^YoVQLHBd}R)u^}H=hmHcA4o7qdCZ*ANuo!0)9MacL`qmR1l0yh{ToGH^_YHS|;%qlxdtt2=W}932j85Dskg{^6>`s>zD-2d~Ty7tu6t2LSa5M$9NscCX@TJpXV@q|~M*4Jz1@MZJ3G4*79RWJ&b*MMxjX|}uJUv)eE^q-GUQFFa!C29#w|2PVW7hs1B!(2urKs6Aj)`UhCEOYez~&$l?UDjzhw1#cm3+5&oC)KA87yG~2vO-JU)vi>qVfM6+E6?=_FrPJiTZ<ce$ay)YabcqjU3MWm5Yn&+TNnX=d&Q(yDBAUpiz3Lpt%T2%R9zE=b@&}n+=04*6T~L({Kl&T^<tk-$Cc>*98gw-5?b%Tgm1z_Te$Xz(B@EbvSKHS%TW$s(Rk~xY3tAABbMMtL9{W+ensteez7*O3OCnYmLM&Yys@z@1Ydv2aR2_H7Ht_JhhCe5i60$zKS)Zo@`>LM=<X>yg)W_=5r&(9PLa?m(^znNsj4xdDg`wG)a3VnW>Um`zK8ipaGl@<c$k4tE?o0zurGGFR0ag@eN%`4>>}_U{GNf_O)RdfgXl58Ux0?HtU)BuDn3P`-n>r2c)KswJdE<B6a#N5v`3$1;qSlN!t6!4*V;Sv<jdePLILv;XG48pFgOvAw}P-#T=AN%)HUKGT3z$d}nu#8*8kBiQ#k0BFM_;g&aP(IFKU=LtQ33q+D0EMsk%d1;|=VW(cM_2?vvD4-Q%?ugqS#S)$eIo;2z|msgZ2Hvln8D0}nB>dK6;n-1MH7xR%FgIDR0V-gWUjt13IlsEv!?&tub<jzdDZZDiFSquWym6BP030&DFF<kSIrk!BR!xkIaNEMXv15)cGLx6De&z0~CAXd+Gyzo-yy!{@>97?WDsmu&5`7v7sXjnU)(uEgm??1Ar7(E+Gx9e=s_Q*&i55`<*S_x{4A;n~(=R}$pUxskNLiG5HbK7?a@y>OZlaMbD|4;ZYl>^|c`8^PV6fS5G-&;|KY&_9;Nvj|0@85s7Q<kxz;hc=%-eQ`m=Y85ss+60B3^|+be53i3m<$S(aS3%2crdQ0|4SUdWQE%ST2^bO|60>ljcb8}GKYl_`e+0u<Bu&c6A`pWsVtxg;28aV&tO#qG`o;h=K%Q;I2wvOwug3zB5&GnQr#;@iWRVo_QdJ`@PLbcn4<JfvzgtSjyt(j%7Y}kT0}8h7x0gX_8cxNgk<W$rOle760lEMq>-cmvc`7Ks+bN(j`D9ClWp6%P>{q7pN6*=*yC1mAr7Zi`V^r1-4=SKT6cu{e)2iFLM_+%0{sM(kaaJNs`Vd#jI635AQ^nSoM_|Gk(l5>?pFn4y+fO9P+nTyM^Fw+?pwFz?XH#JGQ0yMcz6H#`0^f;W%#8?!$&$kDC|Xtad{`d)aOQK-5nCq0W(*0&!AuzM-aj4(T|s6@+`+yk|yUp&(cwMfDs?o8iKGXe$hxtOQ2&L?U4V?eX*GJ77>Uze3i<|kwPHk+S7Mnn?h}DQMacTwCba*bL&RZ3<1!_p|eJ#Ro^O|#)=ZM5<i-F8)@Jc%;xWpSMLM*@IyEUcqkJ^XN!x?9)A&on&+QM;sY|azLQ;#@s#FT0lO*$@88U;k1QU+))`_MLs1zd&#J27myCYm;8B!4T>6H*{f@cI@~_j*z*L+?61rqRjrU?79NYT_<$OuF0(q;%aUZNzUKv`f>@f19r0~Megn%~)@u_nLFnim1D?)=k#XP8nQ`kOp58Y{&a5>z`QUQMaJ8~1cZwRNWFIM)zEn|PJzt|H5_0}y<r$jxvf=s?gYig1j4)Rw$*Ymto-<^|oJZZm~?e9MauSFDCHEc`sf(}4QV}j4a(=5s?rcYX8ph@wTX=g8G294mt8vH*kwRm9TKt_x(m^k-s-Cu=)huWO_k`r_+`~IG%$7lWoUcW%!(Pje%yNADJrhFLR1_<y!ubH!ix?5~5f>Yy2v$^P^8vF?lB1!Sh0>(m~clhYf9jL;AD8Y~HnfLvZBNYY6lQwd8F#uoX*pa{30`AK^ZK<c)3F)sC1i-A<L`UbqQCX%?jz&-LtgTlQ>H+;Rf3D;a`2VC4d|0XfyEwC!va(CLAS0k3<dXQ7O9pKcJg0l0NSL7(yALuIL=_EgkP+U@5LJ%pI%nwF4Uai+XB0WMb1bnDQt=lC%o@1o`Z{)GR`4|j2#3tTDn738tEiGR9S#vG1u1Nss|&W~z};IgZ2E($X^kH8!O~!N51z7NyOFv$7x?@e`78s$Zah1)L2wKCo!t=(z3c%4w4=W`UYAyo{SObB%VM5#j!k%-CbQ*hmm#tNQqv^}1O+PKdJ{EacOa+#Y>{9XwMM5`1yb<EC`@<q8JpeMncl)aBr&%omf}8IT9aY1&Fg`7$<r?P{N3)7UcVkR=hAFf^qOAukjL6;u^i|9LJR{)c|Y?E+^+E!1~c=tCSQa=W?YZGTHPPAV?O|qp)1R#hMJW<bNM?$VK2_bLMJDUOq~8pkX~?EW|)%_2Mq-oFyf(-h1CHwN2nFj1}OD<b}+}vT;Re}S1k06cyB<A5_zNlr|7)F)Vm+f8{`eM4V_sLY;!OVz#G82jLyZQn@*W$5FljH^{TQBUIHHOaJ2&@M72mmY-vl1h?3eX{KH;WUtwHQzH*YeE$><X?#P-kpEaw9Sshgc*fQV?1nro)8L`z}Pq0bal`TXf2Q}5h6b%t@3~htL7_{)A``92@?5JEbb_)GqEN^pU@Eio1DC<9U5*=(m+WY|36tYK04B#k~u+N`g@e!_|)mOWg3{@^k3}jIp2{FcVC@9YH`GqL9AOWo5i3*wB8zLD~6BIP||9l$&tOwq4un|)S2+oXb-OGk3T;*&Nt!AC*1-g@s8!(t$X^B9w^wFQMAZ(3mUBzP+3hT-RA}f}!iH0~l&C8sxf@r>C(GBFVfw0-C9ezAQ9*KkqgC6~kh`fGO6?9W!>7m~BW);v$W)6|gN*nCzf$#<&Ij;D*AEgx&{EV=d!g0ddvk+jlr>~D>ROL>qWMxESgRV{a?8#8kE(G2ZtA|a$R+zB~W%Hz;8g`)96B8CQ1r&!=gcwtm%G+p)q_?-4^V;m#xryu@v&<8$EvcQ}gw>07*sXAm0*K-<1eB9l<9Dm2j{(94YT90a^b|s7>PoV9NC8`i$(TE{IGMikBB<UM!Y<5IWH6uzv_DCq{dzQ@a_0vs6QqL>j}<ukq?d(Y=(0<B0(1X`?AJcqu**924{_vfKzV>ezte8=!zy~d9z$qLem^Fe-^s@eR`+DzWxoRaRX;5RvGrna%An&ys~pHLK0ESy3jO#p;mZhZyq7IsM#i>q2sd8~hJ0h71YJ(QGYTPS3EU_wNVkXNu^=BLGpI)+I<9TamRmDO>4ts}jRf&(3hf0Gb>FxUci0$6H-(y@yQr_rELH#*UQ%~E%wnOjf6$x@o2?8Z9C<<(=UhcPr?)sF0brOJ1){~GiJF?$Y>XL1qmDHR9$*S^8&UT^)6s<WlgFBWeQRK)dK`4Zx*T@cAxLOI2R*6h$_K)4-ItLj@c{ne2HZ(Q13CiyVckrChF^*@0EMWjg=YF~y;-+?X6`vwHKGi_XPfp!ntZroWF^W#1S8Vf6~WQIzwrr2oBX+c-SFPtY!**2y_=&XxDL43`QbL4VlS7IS{`*yEqc-6;8nAFlY#?+@##8{xLjrKtAh`N+E+d3`IY9hjCc-<4VRGds$)@WnmBx$>1stTAKvXEPIfV%j&jI^z1Mj4nda^ymP8j2%+*I^LfOK!^aX2w#~uoGaryuCJRnt5Lbay1rEnioP!>Ob0$KsE8Zid}Sc3R9oBf`e1`XZFi|>AOG`Z-{{ml)m(&Q=u>OM$qZ;l%m@f)drzKm$-0vpr&p;}QPvBS}6e*99zfO5|hf-(Q0r@(B(@W_-VtPLso;v#%__u;C=SaD;VN$dh5IOXbLW5-p6^jpV;-OCKq+~~j#pWU30#23`sI6{8T-%=*b;`_r&o^N#!GzgFaMW2Lr-&MHxtha{2;W5ED3DTth*46+K(L;j>u+e+jwE>si_8;>8-MEN`P#S;YYaqpNY<L@3a|QF#@e#lv6Bupusz5;-UJOUI1;5t~E=jepGrQy1+7F^(+~8F;#rk#l3T<^BtTkymCjeSU56gsEsmt!uBCRWF#dhG^7*5_&2|@=}gr4cO?QJgNu*%>yT^Yigw`7B=`B{W)At4vCZM_`qlvl0!PX>d^Zqp<|u55u<xnWO2n!YYRaO^<wKRJeWX%;G+h+sUEHOxil6Az5wPU)5qhvGBS5($g`kvj%{2*9h$JYprB*_+?ibid~8*;^Hmr-my8Kbjn;Yv2l<LqY|-rjCc>D4tKr4L&cGVQ|yM;hN`#Z5zQ7Oc;J)Q@<i0_Xq)4e=3#-krnUa9S>N;qG6OY5b2$v;ytFV8DhZks++Z4_tNCMh7ET#q66ne|9U|Op2~7<O)J+aY!x7X{PM-qZgM_!iuM5YOGa3e5J?kW!2<MNtdECqqpnI4n>}ZTdZlB~&N?y?Z=)?^yzP9QQr&?|OxL1&31Dk5lB1)*f=s@Q6<i$N)lhNB_N&6_t><O!bQXMV9tQ6w&nI9p@;f4LN%UCYa?ZdJ$()jy`L6&)iG{4u2HGe<v^@w6u&_1VF1m36RuaM2IU-dJV6*>YnGt6W79{b_jbWd;kC1I-(SECwZ+?A`hD%a5Eg(OOEYD5#Mndu+T*lrb<zf_%-XfopJP{K|)|73EmRb&ZsUgAC#Z#7_x7&ZsbZ6}MNjkVb+PC~RF4*Pz5YMRVCEVBqE_>tEe82}p<2X`dvBSe$Gfz{W2gckdEMdRRXZml3RwNyKZmq6<U0W)Vj%v_-Lo~5*5Mo{D0({^BI-y+BhJ7SsUfE-VEeXucbBT+@qe?WvJFe7ZbT&Ur16@+&t^Q3v;BLKi)&#eggqzQF%lGblAIb0WBG$#H2Y8Ig2ObvvCCsOfsxs`1p4`v`$sZ?s{|^vI(}1y96>1^71|I22SAau>7enp7r5!E<t$4E_4T}r4`)99mGQnHp7hQv_Wu!6N61E`W-v9~j%?ew}o03br-*|}fEdQqQu&mC(0QSmy*IU_F;e{M4Aj1%;bS~g%fHrvw=D9(=1>o*@t?K!9A7#T@?>TU=OAO>eKgX$hg=NUb+yKkrMgsguL$IXS<||;?8o};1#oBA3ttg_%22AXD$mUKngPaw0jG?lyC~rm${bWjY>)NDhQP}P273}Fjohxv?6Zn>2x({*H)&(0mFa6yN$pWxYj;{TBH&f2|MgS7ei#++uphojnTeTwWJR4|bpB%>t6bH;KVn#CkIxq`8f`*b3w0D}^r&17|X30MmT|%(ADCA$iLEu(C&n~FmzxEc>{VEQ{!M4c<7vCkH9$>29l~@;{H1EGH-NOG%I!L6850+mefYK0Gc{@VyK#A)TSgia;7W)3}%j-@Z+l`upWm;GqX+-*@7(oecwv$zo<2BT+?0e)<!~XRs&ehn2Ad%P^f;rl%iu67iYffaT)}?jiRUnb7?PJjE)lS6-g94W%)lpVPdsFDnD@T0uSaEV5e;-7vwX(qAAy4yN<oX_|i!QCttO7b^!O}x5MuW~ZN+o#XAn&$$kncmX|2;|bGcvZ+F!(6)PlV0ea7h0HHmxUGZ;o@OuOq%7E8jC^52Y6)F(f3)Duk0fpWro9h{sB>B-wa`o?wO|>im3JN#_qi_AQj_XDOe^y3zuYuyfcP_Ncq)N>_@C|8E_PFNy8AYQ$pC1Z>>w-em%M@INgeBN_B@b{Wf~Q`#mAoUPyVL$|3%7NS2|%lv;HBpg~2*k~eR`&PtsySPCd9UBz8>k7Mj?UMK?^?s|llHwm77qFD;cVQ9(mwFlS8m+j>-rN>9GP~Vvm3)V9>l*?VZ7)ccy_@!$jo1Dkokj_#IpD=XN0b11^<k13RdISP=xChk+YtZHQ~JaGMYWui?`1?#b1CV|%hR11@9DS&APo@9nI<~lX@Mz!AVP@hcgsX*LOV|w?DAxJdOOhIpu3&vjoT%K^ccNdoC@=KQ3Iroa0Ic(itwm{#@*Yc7`i12Z#a*V|GLV|q%Rx9&hEX-0$tOU3BY)XyPVs>*PU-L^A`vh;IMZZPBnXWKJ~0EL)1wovZ><Yp3@pYYsp!wV>zY5#|h1Zwq1U>?WF@BxOJP<)3Uxb6@eg)W6KCen~Z*Fc`#Z!+LG0blq?$+BuRS^#Qn@Apkr><0jZ7)fKcR{MT^-JV@+b@Lr6NHJeEVAAjR2PxAQIiirb}XQWARJP^Ge6tR{|S3OmD;vwlE&|3RWP)#8U>0N(>TtIm#27hH{E{=!lKz)sk-K`jWOR-e^-X7Lw!uh+J4IxTId)!TtERGI-V+m!WvBZrH1;3IsL%9(SOrfCuylzn~9T>Z9@@JPLaEiyR%DWNcblt2a$?()E8p9LE?3mjG6BYoF=U96&R!m#7UM|y0q_KvOyH!h_8u!r^Vsm7~BF8m6HY%N@hGZ$pKG@SuX1QS;}<z$)cq7KW+Cl9)4bP(e#whFb5g6grZOiN%T7_Lb3yUO{t3E=IXKeH(-_PLDSZapkLV}IB$Hm!lKm^`NGstONBg802T_|iX^FouBfXoqDT+1eJdMlm_5v+hy@kO`myULJ_83brQF@_c;X21XqM^l1$v$gjW7m19|05E@f1ci?xfgR?6K4gPhj^CL&C{Eb3f8}HxLnf5AUFHIU(dVv{oA(cDxe(QmbDDpKn-*}RJowSsSr>(UyeZ#`aEn1uYttW`DD$m!GP+FErh{yPad9)NV2*27=@7YB<dcfL&&u>xUb6vxc!v;I{xlRgO(5*Kb!rHPsVF7gF%F>8JOSB==e?6@uD^6$qnbly^E|1p64lbvmU8#^AJS_ArfpXhHcKWi~yMdn6e$9jWpiOBEXvV357w{h4f1>lH+{8h$h6ou`MJa(=%AdFn+2N7ddY~NynIXWOKePWIUb4X%N~;iYu_G)iTRl%zgeQzGqtD3pVZ>E3O|u2j7{Y`Pcy4Vz_5BXv#saIFC=O?xrHxdWha%{y1u416U=DOJgV1Sm#Gb|z#Q_F&46PjWzY_@<<~hD!H$psqRJX2)Hwz#LlNoiQeKu07rT;&#=;le5QlQ#W`{Ar+0%QKOtMn+)m|)RZjoH27*NR$-Dznyvk;Mj~`bT%1nN-J-JXZ~bB7fuqovWEAf_(;=FkC3Ty|=?oQck>#SegS*ww|;wMdc!P1L3LC*&6~tL@Uf@C<;DM?T!{76IZp$z=rI;YC@#AX*j5*0<12M_8-MCCSkp$LQa`bJkkGE_Aq`usm7{Qa~YzC2dI*!Bu0!r38B^q`ZN53`fEsFb({jcBh$sx1Zy5oY_=~o5#10?3Sa!xlCmtrfoIfkIXhWZygD7xIF4P0OBT#4quvQUH=G_q_AGfyt5RHbX3~%lgIdfQ{-%3Mxh$Y?h%06R52LeV0dIa{j_hGKBmc*Dc0;im8(!i!={Kf@A{dOfU(|T>r3Kc3gU>Q%X`Sj6{9<XD{*Z)(T3Mx#!!wWFK#=>qg5{Axt&HK~`oigZV)7FM;XSPHXdU<~O7+BA5v1MO8;(+nYa*Q`W*L2Z&c;t>qv7i{{6!|&UFYC__+02Uk82qYh(xgWi>fAmfm)Y6jMcKXvU1sVvNV(|YrN%c*;NIzB%;XJvZr!CgVVfZ;j?VGv2Ix~gJes~INyNK2mkKPDXbg1P_xKP_zy}?SY>>J$LRpGsQ>Fu9A0j*izx|dYFrKIs7iSbD_b!L93@dn3rF-x>NBKt*C1Ou^k|3xap+p|Bl+=Swn0oLQ|m?KuSe8fg7R)H5;^eo^lN2kOl~clHN`?<#g$d8=g4n~<EG#BY?7#Db|11iCk3SmoF9QyXN`)b^iXG4K0}Pt%N`%O(3x$zIr^e(NwZhbU&ea{nF^^>i;7;c(!}G@Arqq*X3Vcs{xAsg1<iY698NuzdKQOfnPJ?O)C?{8K{HVtV$@VyZ~ofx6>maoYC}!AqyrI2v*xTb2~QO;WZ+pt@{+sg;Ldmx<yH3gDhbqNlD7W(U<ZClR02Z`>Y`|N_bth53_eVE)*%{J;v$u<X?}CtckHpJc`~C9#be$(_sl6QIB7Su-53IJQ3T)l<r6?FVEu$b^CP6jXBY#&8FEy+?^$iKAJNTwk`BxM@0z3Xdap#mo=6a_Vxwo7$WKgV45%atA(#yydY^(FHHwa2WOZGYoSHHK35B3XS{{2r^GM2g6<~o2+aJ@p(OZEcz@)8_hejVE1utP_qS;GMR)T^TfyVLJI;Uslx;s@h;^B537+k;Rl=bTJ(&vNXfE3$`Iz~z(5d^DKk0o=(FGu?V#|-%B(9Za<*1Qy|KHVt0ecF_8*wGseMtsLS^GViNP1y9U9|OZQdiM<cdzgu6i2H|BfYPF9G9s!xSo9=yS_)U;!41x=NF<li#fxfSfGy|&rI?JJQCeX3e@}x^*xrvi%qxEQ#yo~ZF0v9TDrRYCe}I2|FGN88Z?Rk}?B|tn*$nfj2v702PtUWI0%d2jHk8~zhmSE3-kT7_s6Fh^vS9)Y<6D6X0X3hjFS7vIYcO{tUmRt`B5UWD5NzzWWrkU0;b`W{hXrr-#{|5R=LvstBZJWuVDZ5^FU`$h^auQCsqS$FBa|)3^uCv)65I97zZ;Gd*{9|4hRiS4Nmq5Wh-z7*0UY?{xELY6PC<i!yMlark^zy+5{MR|pA8qZ(52zs+X6rkrF{ex${~$BYp(Q<AEdGSp6CbmJDg5*xvGvdYBuuG=~2ZwS$GiBn}0}O#C#i(_SLW0>CGWma-T3E%J7Ow2kxDbKwp2QQ<OWyR4v`Ha~lmNFVyu95L*c<0>cHc`V!fCa}t0f8wCS`a}f_Foilt;O+qYR1NAb9UzWcugKfNOE0GF;ein?NW4-DjaX}ZI2hMcO&26@Rw<#6RaTNb&NIGSb_eb1!uJkFoC_@Sl#3lr#GLTT5#8)hD6fL{eXv!5@p^mWk96sfZ-{%XW{_x>~%;X+Ze{#>Gn8qpeVNCyD-$dvM7fiX0?#vZhM?q0bBQs_W5zegQx6D$E%LFo5sVCatr7GtJbOtXKvF?F-N8qk|CDP)W`;h(GDtl(Aujn#KPNlA$8djnz3u4hanxcL-V$b%tZ&%;c>1vdJd-dx{n|jcGYF>p(No>}o#Iw}os*}`xUXvMThzU(Vag&IpGCAqk*Gg)dkPQ_hI5!YgMaa2kP4L%7GAAsp6iY)99jm?q9TS%dT)>kS1AY5tpbqb^v%eBzOM^zL9%~?0%2tjsSBFhkxG7D*4*IjKez3jBmkL}1CVi7nCrV90B3Q-Xs>f&Lc%>%5kbhd__I(lF+Q>$jhWpgsfLvi3eHJfFgZhRvju|lxx67R~RrFNs<-=n(NNf4av$uMF&z~)Pr%oSU-)E}-!!vUGNN<(ES>e#GfQzPFIsD3O5*a*@)n$jt6u;Dk0I)fz1jel75+l2wYWH^K@b$_5+m6}tljU!fSTbqO@3V3oC{{$iT_3TDdFgL@Y<T}i5j}4C!p@-?R+)4Cx;v$q4^x|+=!QbAVL>-cYnutb?FO3Ce7{jGz?4plt_S0d9sM>%U2dzO@vmr(PQ;azVoUQB(18~_{RS^LSSr>@u7fId4BCH0f}svlBMjDHq9d8k1ER+U_&%{hBalE@uY%l!bzP=%Q!>IJGnBV+Kli_QeqLzWfE#3IQNE!g+i51Dbm4ZvBYR@xqUWQEHaUm^0r~{mM5-291i;EkoV@+Wq3R0lE9;K{_deO}CUe^KlR9S0{%zqUrdfC{?Y`N}vwS8*C)t6d=m)XC{iV(iA2x!)Uk=2sX$mhHKt(0D0k!@uRw1bGIm5jE4e!=7wRxJQI!Q)(OF0Jv;1jV>yC!7zRs*u1EJ}_gP`IhdVB!f50&7_e*pGn(e39}p7K{i;h)jhX>rg)RGqOh&l&{?z8`eRBwpXq(d(g~YL!3FoQw4+pMN|{Pe=OrxU6@o=TPMm!9CwV>pj{e8X$e()^ErM^XSIQG0$^(19nVMATrXjXpc8gOv=x@jNiaX!@fRcY8*2ZABTV`7mG54uJxjIuuFO%t<d2aSC`;qUe{}nQ%iPxVIY%t?vI}WqKJXwvyIgSuaV$8I7al$|JgJ>cd&!Z$hc3Hz7?b+rE3j38(OnE2f3^lX%<;63u)K;J4x}79%b+Y=V;QwqO*i4w!(1tw01H6B2FT2%*&ATc9gW<89|H)iPMkC%gPA+Q`(7PHFemIR6bz4E(t*{HD8o~>12wCmu70Actt7{1OeeKG0ZaF=pVt&(K+VbOVL>$P;Njp~7Dy(jhKt63>kZD4xrm1}WrT+3YHU)^h5u2Euj@|YmDXocfFot1&k3MvN(?&j{7<FJ1vs+zB(a5spXl7MrSJi5u6RbOi(BElqu~yv@Z4nj`!7w5DH<QW*K)UJ`qfKir~)+juO!1V{ETb7%01k>seTW&UFfwyaDnCpRE7{(4W?3Qh{Yh}d0I;~$UR>bt77!xxQHosQ1G$FzO6QlEPr?`vprCe`+<>4J<qRb`I6iU|0yzH)u|r7)EdV^fh-LcC4>9yugbRW$q0-LL<tP<;34iXy40MGp{yDD;%S?|k`C3fXMbG?4^NtnUrqSn80@2H^KQu6K<N9x^uS>2*MxS7r!ap(=5DL~coo+pBV-9kp`0l-AO+?|byJE+GOX8Oxlt;DLu(}&eh!sbL!)zyd&-FBSSlk5dkvP2cT}VWS8ID(T7~Hqj&1BmjqmL02~Nsg;jFx3aSG?9f0Wk!62uR_OWmBik8F<4Mdu&^@F9Z0E_;;LKZOJ#A|r`LImCScF@NW8e}9v%y<Ho&6miNy5OsBpTSMk(yT6CUbVE&pso4W)7>j{n%CX$)^MNXw5|3Xy{tMXleZ%HXxzh0beS%yuU4=+BbQ*CCkpp$uko9Sji8A^WJTYM!HcLeVx(77~v^&rOX|+((0Bu3pu*NpGCh8FQMS0+1{Oqfa>DG5e@k$gAy~cmn#h4Reiu{?o?}CYTFz1#7tOcXV=;?caHI$sL#|73r39L{?L!Gg56fpJV$2dpP*vVH%0x2MV#w}jh3z6PdaMPx=x#{0<QkWD*d21TI7{Pnl3G<l4aX9**mmXC>EqDuw-u#vfIC2TLF2Oy~1j!KXUv{@0JK>A9D0HBSHRX3VFwWzaK6QiDM%OYyjd?i;(?mOjp^`VUMTXv5_yxWzb|#OH^M>IslMesD%jqDcDlS5u(u0F>aK`&(I${LekheVJ{Xt%?{2g4q=*mTR=2FwfR?!Mm5w^XsbNl;CcIpKPD<)HW+*1|Iicx5VJMp_9c9ndd*ikP8y7apFmU+*y*p*YVzz@Kr%u3)YA<}62#v6$uGMPAcM;>6poVD&v0HlaLQPi2o<gy{830?uBTDxkD5N_2$fjJ&Ng>VKJ;l3Ceu}>&6AvR9Kp&uI^3-uEFuJVN@0z#u>(`(v3NB}~g2}43z8{bGNz)UpHF%-4neJ0aBTcsQJdg1K^3*6)4|74A=Cc6OJe`MvDJa)^m+4c7^!M&{O!BB@f1OfZOZH@!K-nvp0QX*~!0h`HZ%Z)Y79~y*CUO4rj0Rqy#q9;}e+`sO?Hi!-}Pn*zb)tMF-NT8eZG9n6Y+^FLdr|=aeWBA&H<s%d|i|6NpUJ%6XhK8CzU8%R11{f{k5%4l3^R3UqMpDyYCD!{$e9a><aZNnC)^ZaNcUGYquIl2swT*x_0>^vJ5tm^lk)_})l1kW|m*o8jRXF2M<oR@tn9p>|arP}h8HX9a;)K)biK!{@2e!@5Dl#Sl1rLy(+BEUuscf5|*DQ4|?r_RpC6}^udhIM!xTde-<b?66bg=8S?N=3>x9GL4Fx~Q*!8`<UoDW63?293am^v4uN81%wbR1DTWK%d`lkygU1%`l=S@Rw7NP?-a;sR5*)dC%Z-GC(nK>2|)y;En3RYC<5JR~U0UZ<&~cnTYW`bI)ZDd7cXudBx{Waw&_$YFXdy6=GPScJadv!wE0(d=n6x>Vz3Vs=bq{B~B+$jd`SbxO+Py1EO6pNrsh9?BB1x%{D#4=#oGbi`qlKP)P*zyYCUu}43}=n^$4m~e=s41EZ@)|+`+oaAFgW>Lr#(^uPux@1|ipv8&wlaW^d{uJ<lwhbEW&w9Jg;Ku$VkMHdwk)4v>tN2X*I}^3_L^rM>MnLfRrr|suYN1mc;xDwTlH<;Kr~ywW!*ZI?5~k(!09kD19(u{yfPSE9Y>_&$fxyyU-00y{P`>UpPT#EbnxF8kZG0^Ux3QN);$Ak8ke+t$b{J(`RW2?;0`G;M9^aUfVIJ)i{Khd%DQZSdJofzRw6_)5xR%UWg*a{h_y@k8tE3p+wXoVEA>_<juLmpDAu;N-uXO)5pq}=6o=7Pp^xXYM55^aO$UNV0>#(FlQu@rNY)@Ys9&NwPX(uN^FfABc;<_)(ksM|EY}1+B3Qa>!S7x`+i7gsqtO+=E+S`wJAPG3IegI-T2Ew}k2D<JB?eGpE8%B*LCb~qCv_Y*;?M+*gcVWnM3$6IsBqJQSR+QM$&<@H!u>zfL<Pb2k7_zC+_#ezvocs?*Mh3BqjAbJ<>SCOBT-x&2v|>`Y+|v#ctXAkKr*4X|-h-8k9yC1k@#Jc)Q)Nyu7fs2RvRgf0c<A@r0$!_S3m7mWoWB4`3fl$h9RW->N&vf+SbO;?`;y<2VE7XsP3SDRXlpP@Fi1Sj6DI^af}H-dGFGb9T4ts>`NYugO0GHuN|&;6cYg7Y(F%{--UQcT?NaOKyF*(TZ~a**j&9$1zzRopqaFS&>+za`ikM#i73Kb)8aLo_PZnnp0;VrdLbh5pW96N%)gbC1)Vb#^KiF|k3<MB;vv|<49TMeu`{s2q`Y9f4HFPGS4XvCOvI283I!~QXzW@nU$^ginTqVinGj)Y)+Ex6=<q@=eoeKBWlm<%X_-4rhrIwdL(2n#30fL>gO@YS~W!OFOuVk=S1-DTp9O1H#VY>$d5Rj?_a|M2{70nsUd^|sChGvXichVdcAEU;Q#F=m6gnGe*(5;=i=^6X&LQTCwTFVvg+g$97x=HeaTVQ8|oU>XuMI0Da2`3kk<9%|k6+&rS!IWktV6Z}7h4R+6KDw7pXs7_=uPNY4GO~!4rYhm*;ykIyjs<M^5xhOm7~lI{W3M*G23pW;|I;#3f-o^af4>|-Oz8>*{2)idm2n}O-!J(=M<>xX`H$@{+Q7%yh>D$>&ny47bJH~i`Q<weW@-IW@xT(wKnWl1E}VA4-@m(rd~BGm93^#mf@*X1v^`k<o1wk0pnz>x!*>B0wsk53yqP3`R=?Rf**a}_q?2oLBa^b`ex5^_<%Hr@&KvUttIqp@7-AeF&*%N#d){BZbNv4H4BS?V6KU)@eZ(UV8jeZ4&-zFWy+7`Nx27c8Go9YY&!RZ9&RN#`5u58snc@QoUYX_P<%*NAJ!IZRg$!>FlihC}%_0vudq3tGl(0;U_egqPsB~+Ae|lk&#O1taX-F3kdKq&ajAST{nu(CPk=sCfu!y)FgTl6g)toT?&@gB3t0FP)?b*nbs!4O9xLS@@g?MT;6@QeuW8Lcv5Hq!gI5FOiMR4X4$NR-GW>WGa_=XjOhp#j%X6Eb6{y9tz3se!TQ1}_XVn!bZkEM7;^=^wVq`)Ct*<zy=6FX4E12@WFi?&Xe$Xyam+gC<c0qzJ|PO((Mu*h*Ek>y;q*;zxS_p&k%yOVKz;Vz1+b3p66+Cg-hf!5wLHPOxp@&&6Hg$?w!Z4qjK$!Y(<fR+gqAnHV*N(U`@CNCd2KIe$}lHxM0WRJ2KOgj9{!zW4rV)puN9s;U5-AI*~i!AQZ(#<3UmS;jhS3R3D+9i#%t??^*r9e55V0$;vM($>1w)FPH_~I0PumHQU3Wip;VAmJ|LCXd=*-B<stpsIeiBlZ3_Z#;PRMeXgfB`9oknEBZ>%iT2pk~{xky`$dMi56E`W1XF!0q{~1S+lA4&n7|2UTxeFKiW@44zX*q2$-VMI|4=ehwqN%vE%$w4X*yrC`k8`H3FE14cuM7PJ}V7oD)7)Xg&Zq(P+P1b9(6y~o=tNMua3-JQj-N_vusbxg)+n+jSHT~QA$MQ?Id89eY(3QyI-CP?<{xi<nL3BU;pMHU+qfhBqdy}Ci0F2VAuYsb*Hej~Imld>6s&3dRY!f-qowXyILiHQJ)xBH}3nXCAxu{S!+ONCu(-Rrw9@H}t-$1ezZUPPHa2g{Lm_ac1v3t1ye6S`Tx2J%#P^cUBCX%6qesV0G3iXh;Ey22Z1_O+=`+Yle~%&G9>rw}k|GZ1m>bF@}3zI8gpGDt<L@2(5a`XzlN$`Nj(w&-eQhOEKT0sCmi;tkNr?R?|6e{){VJwhqZgg`f|wWDm6r2tm-%NP#LmGZW)aO6z!eh=0OGl!$B<pvz`G(Ye^a{zw-*6)<LONHvBv_*J_Pph0~7$%{Fq+<6JyDMu2HrtnO;_(PF8L7_$)^OxAEYtXtNKIXqBd7c6QE~sXy!j`Kg@IJQiXp?+AM6H8U_{+wfZuL;FjqgfA|sUA6~EGnuMVttj#v=Hrg@4g+yAT#LNxrI;*fm(2Xv7U;(;yZ%EI;H;skBfhO(>QQEe7jz^al>C<Jaav5x-IlEOw^G^4vBX9?mgukL#iRKQZ^U?VgEyZsJ<`sM^x3Meqz3&`W$3&p=~enz__<7d7O7@{OmMgv7h?wpE)WkmK?gDL#Dc_{;kwGrGQm#fS}HD?N1;D{TGF2zm+MlX))+O%<9p`_Gt4U1V<(;KGnB<!Fvk{GQ8quld2HY5LHeh@J5lf5Td<#tZc<DzAEq>PAugzbQ+mZ~e$1gcV06-wpE*Hw!Hy-w7q{8@5(BjFihD0Qx!Y(G8b<#;2qZQWwrs^ULn?kXszQX%BK_mah0%BS<)ShT&ea*Cp2gP0mTfjH*dR~iF6vl}L~0pUyWG&>JPcs7jqi9bqbygoaD^hL%x4t7-zCGVOn7N{rq$y**Xe<;M5P{n%0=7>EHm?_-}L1-h!U!ZXSMhH&Vfbz&&_GK?=(Du*Jjiz#ultKv7Z~7@5xlp5@Q^Dwtuo0`M`6;8o-%j?nUjA>A0c0D2%66+md{^hD@n7n1?Dp&3{c=3^!Dl38FXBF&NpZ1f-JP^ooi{>(+oU`Y<fXv0Kn@w+@E&>m<*;UdByBY6)mGI)Vwjx_s})ccgaibXiF5cy%fzCZnGqFPsNMyBjKL;%s4%R5SI8if>3q}N4?XIfPzRw7Y7U1}dvjk6_=QYsW-VB3CHw3vKFu&V<KtBu!Q4P5S-iAyg`YJN5w|aF0Z9$2Crh8u!9T=moV^OySuYAe7H>`XBp&AsU>=bjZsIa|=v@mXyMR>1rn`m^ikL^V(cy-@3xh)#qaYACO$dp}LJ0BTCoxQ7vfi09qiIQLH^BDeXo>mo?FPDKcy*MHsPb3h)7s>LEM9I9I2aZGe-Yr~HnIMikz%7_asR+nMp|!Os!ju<d42XkjJB?^)$462s2r~#Kb30E^xUVC07V1%X=?%K^*}D3;dskq*grutrF1?FQ-r?<v<f+VJ^5#!W_9|r6!@f8gtc<IFRF+1G)(I;DNr4Y)6_*Mmj+xWRnqYdW5zM(`s8&R;wqgP@1k%VXUaC}R49@GI6Qd)2<s9WF-cI#g?1WRFqRzZ0E#5Sp7>J|aYD~x(IaS2OAfh6tLjvVbS_i`Lr^kcMuch`vpf9Q2c^%TPM$yz^`uZd`2{6yW-%a5gZ2;LZbF;v0$N-kGZL<OQ{r*ByfWp8)IyWOI!0&a40a=Fo8Iws{Rbx)L*S&~@<)xEf>Zp?O^DfE5DV5Nef2~|=S-kw1&DsIw!J{Q*;gvfCBbiA4{Bs4*}v~$%4gZ1Mr&G^ZZ)_<Sak(4<?@KwQ_K*5Zj~R);L5oL^Rx?tHx2z>gYV7X1Su#X&ByWP7$2%HXBkxrZXkR>hzC;9i*#b+iL0Z_DW{KP)-K!*Pr~(5q1~o7EPqeb2I9n2A+dPUg&Pc)>=QPRlt3$lEg0wxA^J_xzbP+V%hQywRjz)j5>9I_(1XD50nz|2PP6Jk-$8Ns$)}~(Frk5NAb%nU<qsF(oa}~9r~B#@Z$y3J7v4Dm2*Ea(hF~xTzMVR4@s8|5|IeFw3BDwduIkecT2dlBm02luhl8{v451|0;4CCeaND6G25*sQ7Hg~yqwI>EyTQxW>%z=~{vw#}jXMGYI2*4KxY#NQL3OfN2X;B;pB_ZlN9hDJhh9Isf+oJV_K*3vhkk)6X4^rEIfgM8oT|O;&z7Z*y$$jtXQJRRE-3XADdoKk>1(zb7l8Z3z(kh_gbDz?jH@!juyYCCutz+ZSy_`9s>L2A+}To&-S_NGdsTb7;x}EaMSlXdXEIT_zcNW*yHhTI1n(A1tIZZ`x8H@WG#y}Qk78eL@>UErwB}Rn*8PBfy|j`o{lU!zo@YlNON8+Zs4)<9KzI~8anNBt>~Ua+(W^kG+#6ZUMA(vJjisC>SP<x6qXpB;wKX!g3ba~z>vaq|B@VikPYLRL3Y8#MM0D?Yyx96BI^Xo+TV&nHky&JtGjcXO7@cz*rX6G&Lp&BeG;(;&oAFq20x|=D-OAszGC`{ixkSbumD<O_GIdY!Xf5YZXFRpMewV4aLY2rL5lCB33aVnQdSDtf88zFn-#dnZulZpGt)O(e{9?QM4u$S(gc}#^yLiQkTb*D~=3cDU1N?mM1fz{AR9cKCe5Ls~h)|71329|Y_z1K0q2D)6Q5)a|7yvF1cmdErrg5&-#05Ym{&I}535H{w_slADqsAxvpqeh&xq;g720bDj8dIo3qy-++<ILK54WG)g!i$H$+GgRwI6G(S{n+Tc>|Az6j8<dzHu%M(kG^Tj#oS%p?FkxuPQ$cfQ}1-p<<L-A3_?+kYL+iy-5<A$BD}=}z5HC1p(ahce_Doc2h|677sJtln2Nif1n8K$cyy{SUD_A)l0B-I0nxUY^8Ft<AZhVK&Bv^bV2tH9Dl`zHGbGJQCb-1qpQoyxZy^*77U&+_Q%GYC6Ifz?0Aq4?ly)QHJ<`urr5hb_g<xyvo-PQ2Tp{|bOq^8YYGLFGb(iI)Il0<BVC%m{zc?dv<yJto@iUW2#5c(%9bYlT_QjOE9l(F*kF`m*Q#rwMak3E*p%ls4CGR<?1a*wB*lW0^`F~BpjP}iNm70Q)(X$54Ao^{C`qXIDX7)TxUhNT?+&M0aeyV_iN`TiTS78xQ;*Vg-BE>1jFraHxCE*EMJOq)2A&G9^<^psC5CKOsp4t&%fOI~oPtEiNaIzlb>OlygfQ+nl4ps<4QwG8GVtPqzr{Lb*PsBL#LFx68ud{Yea#_xKjXxAiTYjn75mqI0#2sFbnOd5@{No4Vku{;XFUI^n79qu&tiRvUGm%4DMls&?hb>}7Pi4bm9pNVV-Cn3O`0mGAmOPoflXK(26@e>xyU*dp^{0p7WEOfZ&3T~h5x+-=T;L%h8|}XVsAC&)8#G%icwGb8S6oHdXe_j|2PrXb<#=)A><@`f19}`Q4_#1_pjn=MniS^qRLfW5bs(yG^3E>JfOdd`Mg2VZoDR>IYf2?Zdg-9zZwgEC^Ru_Ch2|yYCg(YT;C)a4Y?RefKroJ=Z<j#BZhacEK!nS@#PQ<*8SA&mXKi&?8;)~08qGHchM71qhU85%AMegeL>>89J_NOn1Q}@JcePj6%yxKqEXvpPhIf9M#{vRvAuei%wGAe^#X84EjM{p$D2fu+tMK{$K>nYq!|n{VWd{M%%MdP&bwVKq@58S~4_m5KN-+p)jP&J6*N=Hp+2h?DfxXN;bJm>=b>Ue~IBxbX5sY{*gBlxx&rD_9yk2*<DQKDOZ)^y?b%Q5%aMe9imyzo5pdfc8K*ZKU@NUr%|E^?L{hV4R&(m2AbF9z6iV0p+k``eyfW=v2&gh%kfMfd~?fw7Fr2sXiTo3uQGq9yf+IDneaNqA*OC||u2JZr^(Kyh8q*Op*1sC2~IJG`9YinUl+q{B{fa&}0G4jrGuL@&mOS%|cX1_8){I7$yG^n;0+OI-Q5aEfMGcW!Pe&0*0>)ih|oPc3pW)FrUYMsd;f^yoz1W{uTbJq;FbF4=7L&tl5FGPfuG=4)9$WE<}cI~ekhmb9xU$P8Vs%>sz?c~n32cQ0_Go~NG*SG8E|NVg=xjbzWZofmkH<V_?-~byNfdbKCWj<7s5FNHA`ZIWmN})x|@suX3nCO!Uc~6O<1jivo3h9pz>zKpjM>Pz(W*@&NfQo0qsFO>||6C6CQDNWg(0F7Z?-9FG{p`7X>ivk7vE4^<)Vl_4A;2!x$9l@73S>8YCqbFG)NW@Lb^+p<3a_GYe<>(p+&$=WMWP{YMGyl^SrNnAv^L(C;K#o}ADaY4!xF8K5d{QIUktstL=kt#+aqEPe?(C}<cO4vt#bk+_XasoC|HW6y0|qIQ1`NmnoNZ&?>c7+F*$MkQiVuKLctV`Y+$|h&QDgfhS{hbREru2MsVM0BIF74#3dG<nsEckKcitwBL3Iec^eGAA8q1Zp@abEDB<(@M|D-^EaU-WW`f-y4b#KJ%+awAZl8h5A;$xg;iTv}_5m=?hs+~dDd1(du`onqaen}8At$FC?iX1YecTBGlHKk&b?R07crgkPe*iii!ZzjFK<fI^aHC~XFcR=uE`n^~-!)3|2M~D^$^J>iFv{!B0hD10I3<Ar1|6o4PqUShg(Lf1xjm{%Vf}w3i~UFMLw084trkIIb06G9g}hK6^+0~wiTkvl!S$rU5Z7pHMLi163k3QG-U*ZE%8*l{KI3GuU)C^+0%QgBSWZ8niHrhmvE-7tz<u|Z$v^Vdol3&skjqxTK7{%3ur-Xod9D@Ak4e^6O<Nacv7z(%5&?<E#Fv!x@)eaW17~#a$f_lXFBvF~YB+73+^}ePK^w{P(nMO&)q`?eAvFzetWJFc0n|*Ve{e}Oa=j(p%_1)nIfE5BLvd)ou#5&|rl<?<NcC1RE=|bYv=ULCvYYcq;VsOzM&SN6!MOAbB^kU23oOmI499Wc6%suaS$cl17A})HT!^&vZ63YSGa_Au)7B5`RX?nh*?6G-VXfm#5r^7q;1y2jEsvjtK>;0Dc|oPvN*!k+_Qhz}*mlQW0vnyL6mFZt)I59FG+`#~gaCipPneOUj)0@6BJ6l0Hs)-z6?hz%cF3+hchm5FDemk6(Olu88wQ)8hD6w92is~OwLkbn;zrXOQV?A+m(Miu`lt4qE>e9p2gUnr<x*8>3y}}*I&i09o2?Sk`xBGA=vxiBzu%o+JZNd`G|_bM-y<R~l4_xZto2g&wG7r1fOELMV`~99<$WDBpSVtfJR<Qn@!rJgn<Dgn<HjL6#>5Ltr^7R*;v2n3V3F1zau?zI_Wd88Y*^N`V#j-Z<!3PxIF1`J7skYKNOHd@8?O<F2b@sY=>a2=*V(ciwc!zTWp`z?TNlH8Fi{}c8vY~Oh#sH7i1W=1`mC^9bYXr!IXE_rO+(1t9yV?QxEXD7@()^>juqV1p5_9jZNMQ9p2rit*r3feEVPSbKG*Az28;s{Pf}UrNC9hk%`dp{m{5`7>e;9T6{M4|+D1SCn1(r>1ruHxCIe8us%}m`NFtEclmw)b55@-xs3b#%Y??HfL0`ELA(5t&2(L9wHvV4|dysQ3J_&mFF#m%<6==k>aFJInq^bc3E!(@}%^h(EPh+!}<9TN^**c<Q4Ia<b|8Yx*HCgn~d{&~#a38TNuv?V(&TS2S?4$Q?eET@U)R3dz3n)9fk=#HJ*E~fdgfFjHaq6qXcuuPH&|aMNObNvS3NS$Y8*vw^nkl{7Rqf4$!sh@SOtf9i5BhGI!-H8%L+G4$d^)}*<UW1JPjjgWQ>eNnJ1pctEaapcnP}K28xMy=n^Mxx+%RdwTxVz*Sp$o*G|gajX}8`1xoAH5`%lcaD_RCI@d8klU&wWTH13I>a&V}@!js*H|CnTwS?Khgv;Vkd;G-G<Bjw0ELD+mQ=8v}7IZ+g~K+|8AgG#qwCxOdtQ2Z|24mpdhhioURhkG@|t*Z=<{5vtT1#h6vg|15_U@>=UAZ8lBcYz*bs`F2%B7xU!&_$$UG1k<(05;-8ea_{vU(=IST=W06^&qgu5xxnlXNDv30OPg66H$VkG_@D?9XHn-evmml)*Q*y-hX*#q=zu*?P$THEMTlV)gXU)M~W=%dupEa;$BhK5E$RFq44!RG7DFfa3nt~m7=``@;wv8);e?1Y5_Y22-oyK7(w2*Xmn8dZZskTVSvO4Y;Wl12&~azSvMWdAv2RauLd@QE{3BrpxSk&9$JsCjLwlU+Jd@(w>G6yqkuDh<}4^t%_A$SI7jc#3xwmK>BVrp!+5njU>3{eTS;{yQgDy0g;u_$c{>Y^=tsmGmPsIyP2+;@cD4By2=QwsH!SbNi0WuFpkpCzKpFR=T7i1-WreFZVkfkslM3LxREaIfGIY0{uP0O(rIf!U_V7nNA^t}v$xP*Cg1?}+2HtQ^<WlTgAR-%ym?B7D&2n4GT(HszC=@q<41k@0<v#7z@vcSI3Qx3M$WRP@hkX$47WByp!%)KU`G%en)q%K-`Mr+|{nst-4+<%W2;U?)^8s@CTDA!`@HW+k(^lZiVdaTHG`)2@5baY^#BGR#Jcy!bP!2^ec2L1S#e*$TW}i9T6F(<w%Jq?s12O5{4k%Uq6xey5>bZkuMveN`o^@zP_d&lUquE2V4ugGi@OaQ`mzl8zu3Kr?e({%|uZdh@6-`Zc_J1EOEiyj|7)x2*oW7Q8O{He1>Jn?q;p!B3*N|X|g`H@>#4c`sTQN$Au^xI9=m{a%k=Jo1#Czd1D}T%Ciws_%-Z)JVM0hv_n!hOwg3OMBp8PzJfp&o|YIP78Af709K*sEMFjT(&*I3_eXquBQc7J$@3%xcOHvW+K_;Z%`N*AQc@%hCqN;qzGq?}3a?WXSwGYJN9$gPDHqKqd#2ieMRQOM}As1j*6Tb9Y<bG2B?A2fs2Op6;W7x8C(cgN+}OG!E`!R0Wp7(*B*+vN+Ps?{MLA!17}@4E~m=Jz7j#2ig5K_!qAYbhDXNLcm;##-Uihu6&%qH(X;%YyKK-6e(ejqI69W3(RWPBOD5$jHKM^GYlvrg4PHSWqU6ib?_kD@3ROBV^<xVuq^V&R30;{d<f|2?O58kmTlV7J}<yvS-ClI7E|#e>^#ph-XRf7}X-t2a4%}n08rP0~@lwxGR1-sxy;iBVT4zNkU*Eu&rhu;G3H~6rypyvNUbc@7|)u5ETw&Jn_s!@k0`u<xu>uEWA5s&V0TLEzjQdCj^2^-I<*W3t($eb@kt&C%Ec4;ck#S`mj2sl=n&S$;k=tgqNX3h5cn(M8ch_#(|%ax=@=&`4sGV-s1i(&8uoFj=9-@EE-V)88XPXQ-eer+hLP}nlkD=3VeFUGst<Dle5um#3T9OTw|!g(iTg6G#NKgCa+D9joW(d%)zvFR~vAFLhuVi{voANcEceZ{})*TXE*c@=4=_BIOEWU%`bAdy?q&i4IKg|qgYWJkT}G)+3dq+5LQc|+5p#-u8jlt_~{};83Ke}AOu8l#uH40n07IKm~Shdw!G-2+pW3fl3FjtM>HcGJ%po+3V(AhQ8IT0Gf*)+k#r(fQF8uvfv8N{7w7A~x>OUDzc~w|R84MgZnA^^uCDNo6P*|6!^C#p@GPbqgHWg{!A4)sWk|U+chF{`J`)sdhm^&1THEOD8v5m{HrWjDE2UL*Tb7e*xP>olc3H%(3ClQ3_3wF|Zyqez-YQdp1YiAfQ4PIRY2nmyWxvJ14M*9r$kY+E!LgQ*H9HC1Ed+(|P6V*>BfR9GhP^WRcr@$haIqJthSM1I5)B7T&l%h>bO{0xKb#zi7JQU1erfme96<RZdF2!+=MGeM)Y6aRBmqY2D^{_rkz0Ys1Pti!mMI*7a)Wyc9UsNTP(EN6e8fKz%RFF`Dbtk?V-i}sJEDE8c@_xXOeG}LtNZcY^41JzW%|@0qWD9!L$^J+p!Z_lt!&za@#~}Ae0?*?y`TbueIo!PsWwnhn+673teCK$NU|vBK|HkoO1*W+8A3wbkffzW3Q8!9L4D9a?4DLk+RNPbwKUR672&oq^GqpWF$EjaHk1A9C!!u!5RsKOCuDOl6>i_!a|DB=g<(_V&UuD0v+IqsBjj2YB$~p{WZNhkM;!eskc2)dgj?aDkN6$?Y`Dn-v<tw2vL#_Hcez1A_kGAq)mD)KzTkqq7Ch=;^d8#!r#2>7GD$$#c*&S3i_cK^s;5gqi;|w70apoumgF=76m-dl9(n|02U)YJ()kx%Puq{nnvSjuZxC#&i<+WwtB9i}!*DpbJD6QFp^@U+v`EdN8JN(GhndvG@i}!zpFng1Huz#xpWXz%+U<aQalzzP>QBQuJ_%q9!n&F6cu-+_C*a49%&v<;78e|Qx$EYT7i+9k*yk(KWb3w8Majf_wkC`rO*S9z0zO$vm9!;Cam@4GE?-6rmbxrTT`|6055LD8o=gNI+?e92NEeA3F|hdYD+FHtNY#w|uFmh}$=%TsSVpL_Vsi2Tk3$5<XctLK?^a=K8X3GqYM8UsQYe;HOfP0n>_FE^z_n^^4ED|f&H<kEJt6);OvJZM5z|++Smj#@0yHx$cZo_@q)Qz)Q(g^NazmCx#b|#{hNb_^7w91mBCMlr79K%kqmejR0Xvba*y)%lou|$tu!o=f&O*SgZNzyrsHH{Wnv6(~-#U%1K*P|y*kL}?q#%n?ZEIN7qISOuUHP0A@*-)I4;P=Sktl*hOU>8ssh4Lx?8rtV<X%M8BU=LD1_ZkZ%p0(!^|Pc0sq5C~tHnCerYVRHgALj404?b8r0!S3CT9LU1jAn5)QlN9JdsdaCQ{*A{&b2#-1{zE2p6T+Fzq@DFH+JTTkckOSAKv=_}931+iSP}k~bBtZ*)WLNUkqBZEvmg>oOSqC)Uf7M%pXjRfxJl)2AIj-<QDO6A~WHbk?kMNIlg0@z;dTtA}3*SePvWK4NimqqepGyolmS(`Y|G_ZwSI0f+k@!_Si^$VzEz$xk`1w1B6FW2vD}G@;BYc^HJ1FUVI%og&;Tv=&T-xp_aUjR@j^Q^jPKV8mYr^p^fGOvK>MO|J{rOC`gwCLP<u535<Q_!bN#JZ>IG$l3>aduu8hWF$>8$gGJ$`P~<+@+Wa=H`-PNA3$DOTFGubiZg5+056iUD-Mnr-p@^jt2R$Yn$d&*gfb%>+<SZA%Atp0sbaQQ0;>Em?zHM(GZm((ra>~_OVIND<jiC@A<G+0R47@4K(^AI=_^JQ#P%)Nr;#+bkwiF_Q>_@}?f|F@Ii@S~6yu%tJX*;KOm9LPzvlFULJ!04@m?(Rm#(E7ZC2QUgqgQWE7%6r7BKh+atzUtc~APu&LHd~o~lY)D97+T`~G8q7qF{ybY{_oh;)VcYiaM2_Br=LtgOSgH+z#lg{6l=n);D|bGwg&jJQz;!%A5qjx)tajv|I2IVC1!ZW5T00Q;Sc&9>|RQ$9h+P?@Peg#Ej;@So&Keatj^@6nnRxML6&eV8XsHB=v7|2YEj+WZJ6WUGgOz)~v8FZd@p`H5}6Y(hY#WQ>)*$aWC1kHvkgrA1bV1hTmy7@$|pSj+Z&|9WX_2r(^=uJagBMF6}uj^Sg_04Nt@@7=v0b%hbk=1I+!D%Ko|(~VkzSB2s=yDEi9__%2`kWNI1o0tqx>hJNkld=#uyUV2RJ8<->%|UiT>*byFx4qQ?-2N>j$nnwLg|K3H^tBU0j!_S~6e0Zag53ia2lMi!>7%rO7rH@I9@zbz2E<Vj4xQ2v5(X|@fX({;Td1-cZb+6Bu~lv~2}nkr&IS>ltQF>Vh`+`HqhM9hY;YUJ{>wt<8Vn*NvP}sc7On6lXN}TE$R2EFKs^J;yrG&8qzv%QxBwgfgv|uK9WRI&Y`~bO;1w=EsF@yr;JNOD5_<(IYcB9U=6tX4ogn>PBonOcV|D-&a;8q{7pjg;2XSK&!b5>N&@x-=`zL869TLCX^Y4sM##295lKeMAO-n=>3pd76mhxM6Ru2nn65PPF=g6I1*(M0A<$(Inhs>f2LQpfdXFH>M^l{Mi39;vA><S<_npaJ>G1L(7N6ifBaCmc`k~9jyUktt!%}fm&oe+(6asbwcOO+Q6Rtr)g$8sC-at11SHLVnyo7a8JkCjD(h$FO|%e<1K5<^r3sxkhbs-?Zif$bU4kaU$M^loQr2^H^AWIYl^lV8(if17-<NzT+piKAn4?<pdR$qmQl=V@(|vEYDDouh4^_k`j5>vjB(_E&6CjN+Opie}|VN>b#~g0}E|8OTsJV?%b?Y_iZWpcteveKvT!`H=WD9c}g8LVIO5NzP#v>fmRbHP(lsp7u?fnZ8Cb`NoGGg{dC&Jl*_P$b@!y{LOL70@nh;pJfy#nsv6H#*7?l&Y6#PJ&)YHf8c1veq5rpV6@|-m*l`|1z!ROj0(TdGq<D$oKU==Tb~SrvE%Zg9`v!9q9tIvd~^?UIaY)~#}1dX5p-*tc@40a%`U#iA0@hRMhJBxsh<@#MW*2cfl-CXEl_!y+a<0+aXOG#1YJGd1xClH<ari(YLh)i%2?cMa5NZWE=%+|pnz$oK*K==l3A+{0v6IhBp9RJyH7rh^TfmI!`<|=h-`yo+)Z~(OkV=C2<T;hfNxFYaBp{3f#)GJM@?jd<ZJf1a#NN9+TU%1Z;mhonJ#r%voD5GJs(p<7F<hJ@<B>CW?7)L1}W!e;<D}?m}$U8LUAm!R!5qI@x1O$fq}-`z6z-AyA9>ISiE`v7T>G^<`wYOuXgCz{Yt3T<>)@az8?~JLX*mBe$I<=gcr4+ceKPu5lAH`daZbNG?9EN=;QA|^|)a0@KXC+;@DPW2wBKzj@O{sKPp3*3N}nB9C9(=SyCJ^@Fops+MJOfQm|{2Vvtyzu$W(_Hwp5HuP$w6C~0Vf0ePNg=zv)vEv<Hd`d7$1B;sr98VJ6dT?&I@Me%^p)V@;}D493|euQS1jRuM;k&k}a7~;XIP*p*i>Gy^fjqtuPN&6D7fN@i<1kTmRvQKfwp#^mfz7yhGm^>{@6K}{GcD0}YPGGRKn!?0$L&>$2#aV!jrxkRrRy(#9haUEVK~3F|M7>>SY-=S2n}A_WKuj6G&_@D4aJX>;)_y&^b-9jTk;16I0J>FScm{}n#K#tXv(E`ZEef((3qJ1_?T)+h?{vvLeBC>O7f!_6M+(>K+4dYO^jU<e(e$OYz&qyTV+Do%fU2%g)M*U$c~$fTeE^>yebyd@xL&4OECmxXOpe&g(O@}*@`D+}H}oB{wUn!Z)H)I3|IY$o0-=q{3>CPS@F!!-JO11b`x+^e;9my7Q7xN}fWqJ&p^~pIz5wE4<~ei=WcMet+!n(d+oc(5_dbzM52q7+hL`|fNdQAoXHcvK_$CEJ=>tB2W7*5TiOF`exX=(kXX?1OsJy*JuL5i#ZQj<+`OqH1mlG(zRP$tuTn3glbup}y_|l~i*1rwD+}W~{XtCVIX69(AQltUtU&VWGC2y6#^5M4iDS0?FE~*@A29${d#2$Fkl<*r5uu&Ym5XM`O8$qS5OEM$B^V9?nw~~PF11z1}iytn%kgg}122{HD|Hn3VaL%n@6u}yTc!Y(tC*#-_YkcZzxV)}2a~kL*3xVse?Kv7Iq1UA{PW2(PRe(L|DS!XE<vD<cQ}|HHZT#c0RD=Qldb>JB*yw0K>Q(+DFOUPsCWuk0X(6<9i2P0vI*y*2$G7Bv*-4gBGgpr;Y<PR!w1&QQ`M~5Z)Mu{LH&^FI%!!6O(dx$a4v(|qw8LeUUnf~>uaT$?NT@+9HA<hP*MSEN4rSVfLTT<p;}P17S7O*Xqzy^cjo8Cx0udyg5NI+Y+B{g`YaH(JVPh|A$K1iyL{N91zrMh|4LW-ZT~qGgP=d|1;pFrIlt|ksaq)yM&FwxQ21Jh>ARf?A+dTlG8vn#FIYZ*G8&Myi`>}<aNW^l5V$^C|-N+*FB3hY&1X?~uA?3O|6*9xPr8}A9`cx2d1#y%O>BwEEk)L&##rP;dKEVMdJ7{><U0b}#1%V-W+5v;~JGH$@K;KpmbwQrg>bmNN{9##{jDjnkF*j?t3Aj}=m8oonI)wAOj>D$*!65%pA%Us^p^7p!j~e*b2{d-8;GoBAhojm$(6~S7V#yUOuI#d?liMTxm6A6G*a04b$*nswX#)d&f64|7a)7o`%G0%8f<5*8d?y+ZoX>J^aQValw+|P%Q?FE<8&pyN1{qQ=FjaFTc63igU|R)%S+%Wql4XU;N$KrxC6>0dR9FHmNhwoGsp7{@AtQ<mQ~^BzLjX+x&guRDTvw{#<GJwueePbPTClc*t@@l}W`^BxF#(YqbpD4<bJ^oY*L4pN5%GPUYU_*7?&a3(>;CcY2QWEJoQcZp2d3Cby%T_8BO|k?+E%S;*TXy$1U1&IcVSjr8Wul`9T7kZ3jNBmt1-SRe;Zf-xeqZcXTj<<jPIRy{zj6-MVCi1P5@#d(tMTXX5`T9VIq(Ql7fMMqzKX?O{rb+atqR4PZ5eAgOXvNHtjj(NeJ|kv&JW2t9Y1_1kQHNLCl;XkWwTrDHWO7K~WhJaRLq|YT=@&4kd{?u7hnH6lOh!ZhgP3cRzn5R~XDLmCbF{^?8zAhI>ULw=B)aiHNIK{Spg|A)|GelSkr%k*wmiH%Vm~140-Gf&p0=W<eAp#*ioV;ScgFN?{X3HI_AVHCC}4nAr)f`9!q|*jqsWx>7oAL6gZHgw(x9lOXk3Pns;iV?uOH9N$P~T|}Ymezse1q1?5(2X-AWKEW-<>e3d0!*DxKY4kOEwlA#2c>20hD065uNs}&~^&IV+fkOcRSKs&Tqyf-*N`_(n7j`gxp=@TyD+{bqfxvlvKu_t9dbfwK;A=Z#UOMLXcG_wJj;uU56l%*8VhHDj#WO?Vj0Dp&b*~`KC-uywL79H#vIMvRfelR0DAU#(mUK&Aqerg+<dzD5-c0vuT`@P$cha?Q2g4&R7KXzBi;j_mkMOsR7801%hzQi@pqJd!CU~NY5()?(I86ccL+f((ek}|*u$hSCG(^hgt8PTSoFyt^xOpo(nB~YgVNS1|5D7~RCijOqrdo`Vfu}twX&Ccw)cCaNm~i#qV{ZDn$~HDN5s&ZlZR=tNe)An-oYPyv=1i!ZF(2{-#huLEnhP70F2Pw84^8aYhXT<|zWXWm)_s#>S?q@1eRbX<17?YX{UYN!a-fv4qNr24n^_(*Y^b9Xy~!^VrbcHaO*hZMFtCjEnO&*t3|9kESj<lb@5XIbQTx|%_EvnBEb#y%8`+JuJ6evD>JU8E`k|AzS-^?TrO|rpMl!H)j`l1^i{8b~&01C7@N{QRX9j+@M+6*bxURlLyG094&bvg76=2meGj*Y03u@kHn2qdWs%R|NLs$!DAHWZVgTG$+ycK`1?da+nSvz|^S0>5rW$y!azRz!Oe9-oADq#5pkp2AEyra%Cnv<Ge^~EGZ+KG=VLb=~4w5Dj2puq}c&dr1#z9-|1MZ|sf1<sbFSHB$FFkWvkAVfG5q9(@2NMhx4;wdDa6uOQ7$Jp<c#x)c+O<zWr@51MY6c=^zXMIAqAW0B6TZ;0<QoV$}I8?)490ZD50IX)Zi(~7TVqVy3xyvgeygGUZY2W$MRUJ-VXy1cc{t(-h;)Mw!Mlh%lPY^HQfoSN}2{4q_4Ez(>5Kgt^Ckq8Kusy@YNx8c*{L@mc_}Z{lMp&N6+(2v49NU2>lH*EhH2wJqZPzceNTQi>j`(c6v&Ji;?myN{=|~1KmP3_83(~EqVN56Nl`u*EmzCnAnX)xP!WIJ_TBM~E-#!?UnWVRzemK+7@)N6mWcN>uli>2xD1u9|RFdsE>FoE0S1wIXhC63;Ano^fJhN9F2?#-Ska>U1ibc&*0kM~KI?8JC0mhd!NlA-N4Hf3n@2^C<c(+BW%UNygosGY7=}CpWk}u*>gw|(eRIpgDOXnKzt?n==;}e0^7a)VJwR|Fe`7kz5b5lnPA?G2t{alm-0h=gY^h@7iJT3fdvA%khkP2a+v8tfmucE`a-q7D^0wx0IPP-Bk0}^zB(jC^x1Rr+GC9*Y*F+wr%AdX6vS+ZmB{li(@tC8MvX0PXr)3p5g>9&J4YCJsXq!~2fi0#GdggP}IDz-_jyZQe36*hepCbd=_WU;_jwQSJp&zV0D-qZ8ypel*aWyNml@!cxyPsbWex7>?Z0*HY)G>=tx)lU+1o1~XDnAVj-F%)f%KklhD4S6GlshnO{aDNz4I4m~R;T#Ud3wkQGri?#L9B^Y)3Y73q*~7(jUSrmgdm$FtV>fa(q&q!nO0hGp$ehqaK1-lI{d$vapg;6m5Kbo_`SMEcmX_Mv@J|TSON}nZ5=wsNC7d>(F;>c~LaduUq@Q}~yF@^;g-RG!U?7?yIw<Z#0Mve}aq6T<$2puD<O!cb2?n=;*ugv?SU(viI4cSbpgL-oE|mN_U36y!B_pI16z&~fqGxdXvJmqnqNkapm-)LGBp)6-F$ynrCb*0K+GMnSqJ4WH7fwvZ(nH92N9(?^=O_Sfbu}gHR>3MS6iRWK!>#e@tn9dGDlM5Q0ge6@Oe^aY8!C5kb!UU5AYKTF8pQUxa!G1A@(?YWqdlM~?SMY`dJ1oS8O$Pdt6PD$5WYLQpMjvOkgm-~%WM!WL`DuI+3cykc&v499<}YD*o8^xmFQZ02h?<#V*mQBJarGaE@kxr(GlJY>S>u$NsbZ1WF|9LI`(ALiMz<T`u6VZwVgn3oA1(8_~IIMim(jGL|iD=FvxRUb7^iM4M{<VQ+V>~jA8!3VN=ejQ7RmR)xM<4i9L0ILN7*YvURnXb@)+BK-F|#m^$tTC%O^h$a~ft+Xc6aX+Ri=PjryGc9Er%weZMj5$-aa??R`J!!z4t8TVW_<u>&vkxbn+xO0&+O}#cuQqmwB((T&5D*=kb44w1RhvL%0r4(18_?w7^TtJ?FdruXLTb<NPwVsIR${s-Y^KD`z#daY4guQzJEl3`~Q7OaKl}t51c$Jq=81r{>Nu?h(nw)5svIY#4j_~*nSNJNl206olXM4Ri1x+5aRfKtbb(k2LvJy&4U?l5q9ij|--?RhYF$tdD9?NNs&<musrfnTHK~oBEuK__i17Yl>#<OG$T;0S2tJ_(iw4lXi<s<!F7pmz36%sOH<o41FbEB$ki8lukYNj^U$SwRjK=-H5dQFs2b7Q^@OvcG{p0U3y|C;*0Q4V(#^D}rvd|F*3RZ1~&Z#dVw0d0Mwfv%F@O(G<NGp)1}?+-4-*pi0cS}wu=S@yzslZ^u(t#%xU6ftHLo@#F+EoTZ?OEr7&g;_*46kW={mQrR##YqkiQADi*>I>YUm36WLq$x=Fk;h<+4|)JO%|<y@0B(s4p+;*3bfVN+8`I%EW{8QxGCjb=n7TMHK9Gf%GJ^*BQRIel6HSEN+Pw!WLm*s=lU@)y1z==Nx0}4+)IPEh>8S=jO#)4J$m*xa>@A|qy~zb;$BCPz&L95#&x_C<#P&y;AJ|u6(!B50%`u`H0z#vDb2bB^(nI6cEpEj_HOJc;6n$7O%mz5@2_PDL*`cA~SoOq-`FUfoimyH+*HevLkR)8@0{PL7ss@x31PbibDnal_h^h@VkSu->2v12mj#|7t*x^>EV5`0__8(C1VsWe@kAKSZ;vB}-wK=c@L}YjOrsbC;5z29Zl*8iiU{N8p0+Rxo0u`YQ;wCIkUEp|!ERl%v_68kb7y01N$?Y*v;xU*mQI}QPemLLT2&;S8^iAkUk|rCyn6?I4-bUkV-A#q1yX!+iLk98C3l?b52^=y8=9C@proW$r{|yhM1_&TZp~|LGRaMnhMY?YKM>}Zf*fdY~<tyTejQgG@gJRDFA~fJ;NMI`2zSF(8TLQnH?;N)QS}5bLCM^HDkXWN+@b@liVbSjI8&d<0-_?O@e2G0|eeVeKh1?#KM%0L)=lV*>6-4@DR^8RZ#)1)63OL;2tKwU%`EreFRQal={+;c;AD0%x3*+ksw;8dE{_7FEcc}>9g!{131dWW>h!R~R5!H-FBkoBzNP^>kln!qD96kd2YsK?p?7tNGASR3r(I601JyDZ^iwPVd+PRukmT6*QLbI_V>SLP-p;w2rVPU(wv?5$LS5*WGFmYrM5@IcMNC`yR327#AJRlx{*oQoX@qLWcF*EAX5wm~LzV`{0c~B#v0(7(k0yBusqy)-_kNLj2wWpHlKvWf5qlm@`HG0B4)+lr_xIH@7o!{Fkj4&$P)-IDS=_+6V0l^@G1nHJKlaaU?oOw|5MBQ7;AY~+YLSlkqlF76Kw}H!;NEZ-iq-}6COd1?G2QyENqDv&MCRa(j(0sQ4>-MxJJ}Bficf0AfrhDpAD1+fv7AgwgjGOUrx=@0;^D$6#iFDg#P~DkO07<$%?O}{igBSuKh(wY$0~CY@d^29gr`-q=5I(?IyVSkzQq1fq(ru*X0IDFEkeFzT42gR^l~$=#Dt9x1NVph4CgYGeKyjs^RM5MW>HjK7r(F0YSHQS5=$0<Yc{~)$=$OTgn}kBTH$o*rVc{|)4-zbB5<-+kVXV)m62Qmtz_|z#H^Bmjen=iT96WRfTP1uUow@*!piI|ICK2VAPcYUlmbGEu@)zL~*90M=AykMMMQEI9yl|@O6KZZK;fX?(=wS_35sM^3ZG>UC1~3f9a<7F#$D6W_Z8*LW2-9E}n#<*m7!|MS@(HVEit=92mzGD(|1kTo`S9!Y&pw~;UeE-n6fgcR31OrTDfzsk7%}4e$zS0a(V$IlHW{FMD{QU>^XLLu4bwEp!Y(cv&{J6FWY9EYR2h}siZhuzVN#>@VcD4srF8;@f`|y|9!wCC$Ijqqln|b>zCY*3c*3i;_?XN1c3+aqCZ`Y#p_Nm<`9AaSWF&98#54NePMb#gSjIZZ2qna<Pg`8<Xk({iu}FXa=&N$xPg_{n8$9?Yl#h2=@3s8p@-#weA9j`eY}c<cTKd}Keck+?oozq1@=4kljD48c6iig#Q;$Ux$Q`tioz7b<Wd&X=;f=uNx0b@f-=Bdm^6JCsPwHNjkYSBRqoJ|}AE<VO76byhTi0cHuLFUB;Rdn1m`dZ;&2k;@+qs<!HNPcw5vIl#9ZI8_m)EIW<c0F7QmG!U@rwEp{ojO=dt_ur9Gq2`5=wSLWP|aqXOdt@{_%B?0|`-7;Fd(9j*Tu!EvLN>4h;~K?9mVo3>>|n0b&6L2Qmev37wLl(+H=fP*bAQJ_+ZnkwRM~mG9X~fBvJCJ}JE>Xi&hwKDTsM>aV_ia@P5_`d0|0g!8BLhqFRy;Zu(mM)}qL$4aI38Q-g=ky`pN&gk~VIq7@&B&{~WP=%^=b~89aXw#IN{7*R4vP*?R9(GyhRz#3+o=f38Zt_dPX-I>DhLA)Yrio4%#x!fKdl21>Ndi&kqY39{1V*BawCjEF>%lw>OwB(nFvb-WjrgWU-R20@0iPZs_u;Ay#jGHuoeTNhP)rZQdsQ%tX7P!oH5&G;QN_CFq0V!0A71HR@CT#WrFa(DxVOOfQ7n3sg9nguJTQmnpdK`E_ysNwmw?-s=0u7p;_XP_UqB>~xR`=W_|Gu^!x2myR*ef6yU*=3*ZEMEr&8iZxp!)tO{KXDqX>&l#O;72WaAs-!p#fU=3-cnsLL**A8^QJ5H54BQt3#}<t)G`<W}N$OJ7Td17*4v)vT5@s47T9PZaqWew49+8(B*HS0{rt_!LaaFB_Q0Isd|98o5!r_+vfH0l~zRTf3xIKdQ>>t^BmlM_MT#JFL?w&o>!anlAX~)6w}W^{}_3tk5my$~38LSz{MtE%N7{oD#ZcUt22Hk9uT<u68lHB12T;YrHj~_!U|7drPxaSSqf_(u}p_A(D)sc2^GdwZC+}sCQM?>7DhSO5LKq6v-2@MaICp9~vqu_WAr6Nc}FX`+rks>RK@6eTaJNcXgzFOLSN_b9|ajj$NSw03<4uNZq2g4Jm!vtL42E{E@P_Sw+1f^ZeHS@_VVSwRTDVyIR7y@E+Y&rF5hQOYBlX)WrX3r~QBVbb}jvS7=@OhBT!S=W@NaaAVJ=DV$Nd(-#S)y`gqN3@MiJYU-|Q<e_ji!`ED&dni0lVn^U_>}}&l`lfo|%0r>2<_dmTH^YR&n&$40(zOs*A&Ns0?&=B~%j;fx%4%It8LuZD&Xs|#o4l*KE$)O<h081`5r>F^+ZWXtaqgw^z=&iQW1-6sFEJa9BJP3<l{ll+6cuNH&+_$RyCqKlDS8fvrL(<x)Pr9egQ+Ct?XlZxTr5<bHQxe*CiJqw+}{CF;u1%VcK(b}R<|>L^|$h2Yt1B)>C&@DbsEWHBuWRVqmBoBe;Q*}t4Aw&5ArJYM|GRgNacL`)lH8;`A|ACE6E;{(tlg0zv)g&$s@ukZT<P|&lsuGACx$v%^-IAboy^bm$H6*fA9FL+Q=h=d?dOga~a>#uWuz1A|n>MI^lfJp}V`6($(xSv-)s}v@;@~I)%|jXr-BaDdn5*W+bawh4_1Xr_j#%kdBA7*?ZJwbVpVr)!)V{KSrRt7on^%y4a=cifVk&;oqz?hwkCvQ0Rw*ne?k6ZL;ivJ%+$NK$oanF@NRQqh0|{H>bNN&I5*`oa#$uaFtFeXXbV}mm{n`d2P2?yBMRb&F2<3@A>Ic#p7;buQjv$rw(G#(bmm&<6`-m+ZQwOK%jn9(XbP%a10fff;2WCqaqyy4uyj2CZo-@eA~Sq*04*V!MNhFqPsM!N(utinVhc{YG6;)D5C2YG)&wcEi9~y|J^&9Sop2S@UPh;C4*VwrDS+sla78j6%*>+NUyJ|CXH#`6PhPjs)}3X62QRBsk+}}%Ed65$2>uYwTMBqAQClmdwVDs3Q~GJuBzJNTn)xJ3=|LD0(A;pexN1=@WTke5HH0L?xnd^&i5<*DjX-(44B?-r^oxbAFjHp7zbbh4xk#)aF&0-dy<E~@nM!Hn=M^cCCl|Vpgj~Ue1%-*vqKUVfG#AAYi$+S+?A?=iKd>Mf^ECfT5ZeB%-riJuBhm)UQ>A}RNa-VKiyl_ou~$=2AqV8-AdmENTkj!bwz8S^wqrsY^#%Y;@FZ2)4J(lS<Sp@mP-pGo$ke^ZTxxjDp>B?lKddXwYIKcIuov&s8ktia{wSH0Fyuf7#tEw1oB`s7>m<59mEghA;^(Q4#i2Mm8didt0<Ns8AhN%zyTQ`5RfJS<tTrMqxKcP7Dz@2j(qbw-BI%)F;egHeP4T3HaD@@1Mv0bGc#-|BVp&nBDmUHkmRY~jywsPh66w&8%Vv#`SgD~9pr_SwQIb^$>H?{WIoJex(uK1X-|q63W^m-zt_SVSmM838eR;rj0f{^!wziiy~%Q~^zQjEx=r1jM*GIDLDJs7LK~v)p<;sF(%d#&4dbFw-hCXxk8UpjK8W!jHJMAfQ}5H6rs*gVOLMAEa0)j@U)}7uN@d7HisZb%fi&<L>xO!FJLV`w6QTI`=|N9q)#s4R0<!O6iC5rj9!KTIEyzp%Pf*i^{DFHL%mV)a$Um4t#s!H$2r%cWD4Wr+ey7Pc%KJSEKU^}Gp8vr)jU_+flX$uJACmZ>35El_`9=T(TW}ARP^ofV*E6ledv+SDc0L=;h8QUU_=jlsPX|cy1|NVn0I<YTy`62l36e;uXUd)Ece4KzezK96oQW7M;KZKsCI>(nn9CL6r=}vymqYS<P)0!Eo5i&~?$V)XMC3KfkLNLxyXd`WRLppYL3D5Z@-5it+XW>Wpreo0G6b=^O@LlT&1ZiUUJGZBX)6dITETQVqvIOG6YTJ;&L*}qIZJa$D#9~pF9!~Y;1?LGK(nC9sEWe^1^fPiANMkBgJSLs0ZUIi#gi72z{h(zyyJ!2xlR}x1c)B3KNnsM!d<r72?>?g-u#q~^uuKrn_W<>MW|RA+Tj5(aQ#HSilgF|?wCLU=id~iIx12XwQ7BrkS{~ju^CnpgiM=Q>yg;0^&G#xOl@MGymyPFx-955_47>BMbNr`>C`GU-vNrdtHhRYuW5|2tjSd>URkj?4_ThtZI>?IYFvQ)*<UE4@6{(rObzCU8nu8DXQyqN<tbu;Lyb!CYC!i=BS<#m$(aTILn)5Q_zxA?s{~B%7y(6S9AS<%Ned(#H9jUG{LoM%d1dbSEGG-saed3esJy=RhH@uCNI`YkxhXUe*`CbSy5=S_G_8(HgyVl~ZdPu8=}>>I20If%HdhUI<~+vY%^<k&4A+_LW$7xF(#sYvIG{;bLRW*0s0Jx#Wsi*5?)49e0I;C#0~%Wviy95*IsgNBGx%;0<v}|Gn*8dYL$6tj7g5VZIgG$1Ae~cl>**>si5f;zJ|M9LaU9-=0+iN44x5e6<vDo8{maZV3?q4452_kHYWobK<LGj#-jK2j1DM=nF`>qy#xtqN@n3jLP#^<L%#O7%OGDSf!nNwVWr5JV2VN<*r3KJ@j;28?IljA42Mj7yp`4vSaBe0H+C2p=oQajCyE@$9Yt%s$d#^hs(T^TF-~v2!sI83%;>~cur8|!wZ&NoZaMbkp@~d5t^V?^r-GpV~_OB3)<Me9UV7FKc9zBMZN9q=JbkKFCN^xUSL3nB(_0=17w>ZKOmDXxv@egldOIeojzmdozA$;-hnRe7i9_QjtTblOXz_nR}xVDCJA=lNN$bOv`(zg^{SCTc$_b&X2Z!EZK^<js;FpIDI9v7em35Xxtl|@xf><riFzE7??!go~eYwisb2M9lR9TEn@UzD$)zdVD>7u__bkG@OrjvZs>Q6DYZ5f0Dnz0fQacEO(hr2e_^m*@FjtCM9SO=HZ$2?tivpx<Y~`?Rn-r!ku%s$2R`Hjx?7i--5q+2j<V2SQyHNg~C+?#a}oLIKU-`;))r68JncQ767!B-;#MmZM}z+%?VPh&aML?gS~?6F`q_;=eT8C!{6TQeMZS9!MV9=p)H?^VrObra0W<F2)#d@h6`lGczn1>4WfD$6nVX*-=WDK<P$;)F!ISS_Ydui4>rb@mF40_*3TA)Te+b&#tm?L>_O<Xl&^&{b<DvLok3e`SNnX(=T*$Qj9Ox2-7UZ=|(%{B}Wl9ioFHz{4Jn_$e=1Kno>#A|5Do2vbm8$%~L!N#f?l5{1(M^O2q@`DLXPAtX#yg44vId1XNFTedu>9fF0?gKxr%~BQ)L0>~UqnMpN;xS$mNPyR>Em9G!1Z65IeJ1W5SiEXkgU%}2cb7V^Ei;;PA^5CF)A0ka@2vG)a&z_WlteO>xN@Xm*0*%r>Rbo2vVNDpJ#XsumY)oz2wC26JM?!Uq&Btk^&6uK`_ytN3e<~j?==0{6d@q$V@j~$Y@<_P$45GIb24&kjoqEsn8NrTqm9i#976#sg|!+%)?QhO{!VS!+*hQGkmm@q9$H13=?0|!9~Dq-$c+Q;^sEkr?uaf0D+jXBesl^RYZb2rpB$Le@PhcV3bop)*q(scXE(<7B?k_s#E?{uZCPA&l#OnZNUnl;p}0aH~v&K7KtlE@ofI5QQF-A>zT<vr&&F6JCU000YCO2SrJu{AY<fGUeQwYG#Q4a&q3e6S_j*gTAwlofs<YDrBrXe=XpMZAG`8yKO0t@jOCEUfIID<nuw6Ns3I#HI2olQR&Vq~{RXXOU*>n&z0s-4MQRDh0jvR(ra2p~{bdQnlsfbpKD|LOGFKbm4Q{@|KmrB#z<f-u5kOcv3*Dh>leZU08ouAbSp|hldOHpfr#@>U&+^3<WryW>U5^H0cRyfu(j2pF3h#&}RcHuq%5~ic}!=XU2iB|Kv&CB)EB$+(OfjpuE;=#h=Ep^*?&ERkAbcEmc>-E?K)HQ7D}GOW6NjjL1bpYgIK8YlRSLW9YR~mJa8<RO_6VeAQijC<Z=69=uhyAQ7om7CLF`Nrr3wi-2YINz$IDM&S6i6f<%Ut@8ZSIwb0}RngcK7q$*%(1{1R%2`4%bq?S@e;E1WktuN{<t{*<(WlBv>_LX-v8e(+cUE%o<J+_44?F{)4(!bKPDx<*iRo5=a41K((de8EhE?lAlyG)MaqHV)MTR2QPf<aU_W<{0r2M~0(EyCjfvqRX4JSlt(R;9it~zIfd_8_`iRrf^U#n*#fjXc1(YY<0LB58x*&s{AoIfG;NqZy40WF?NhLq^gS}NrBl5g46{L%e#+fJW*yixWov)i61`<HELFyLU3%mS_p)s80y;6<}lHcn8SxYv|}7dg#fAIHi+Yz{aDqD=YdRkIvK2Uj~p)n$rOLP>ju-zpe?d2)xJ`C9H-RVtUmZK7BS<&oJ;r{_H?0^v^@MD6&yqJzX)HwQ0~s>+Z~kt=&53jSY2+b-l;h-$}wIwF$pdfrR`laSN+AYo8)8<Iw^2kU4RQi_W}r<|O?x)#0q^Nnq$BpHr}M##2jMVDvrA=+uc#m=nFM@4Tc-FFKQ<bVthanNw*8{7|xc0rB#O6wl}^K&5N*iZ_yfL0VY;zgROZQ0Pq*D}<Mg{Hdkl)16^Y^=?z62}BR`<0uSXlOt9LBXk0pcRcZBM!w8q$?kz9_*4fbR$>okoWao!W1!AX>Bf@JxP!+I$`skbx`Ebfhi0G^k4i+M3@L76(BU~;UbH1V~~ok`HJw(^4oQsv$BX|xpHCv7VcOirL!U?1k#%hJ_Q8YstyFs8twN0pHq(@G_5vNdjn3=0davtii*)Lqw-KKeG%@JRuG!#iI(mE5WcINKmjU;{d*ra1LL?yal7XqmzW(O`a=_S(vwheJWefH%J&Oz7qarf6e**Tc#TZx35&b1b3o^m%Yx3kq+zrQk*gBLU=>Z2Gbs_DY##iwq6L5y_QNiPty+oAc2QkJI_qc{BXAj-3Q;RiWF<nH$`}YKGji8*q;rt-&cQQnvf$=`V(jDPT}uVoQ6_XP{W9lC(m`O1U_9t$u6pv@OIDtFtK+XUa!#DH+5>QfK?%7<wOuzmyV$6Xk0`xGj`W>{M%J>ZQLJwuWzeg25b-O>fQv5f+&Z6vDY4NS^%{_Yw6)bnQ<yq>H`^SZv7BZ(UvTP`3_G<KhTvkK+(sAq?LalrErbUs9s-t#rU53OlyuPPF&rEv)#PY*k~9g24NwI@C5ga~^0byu<V*zbRUj7)pXckMuyjWuZ)cWU3xu|aP|TG<14py5SgXojnJ&^Q%<IAN^gJ5llFH5cGomZl+UzS^J^s347HjngE$vtWE;7!i8-8U=iz8iH*fZP%Z00!X^l%TYc}?j^eJouGD=Zb<r=g;Nj4K-8%EC7g6W9O>5Y?OY_jUk9V^6B&=={qqRdp{spG)Hgb@8saFl+Zm&GP;o#_}f&NPA-8M?qs50#??t*~YBj3|;`);-f2=63SbGiD16S0oHJkmliXm+T0r;Nqm_|#UC4s3+tl7CohZn)eRBwvy}Lw5=r^N3X)Nu@zq8ohs~nYnYmkLlCUQ{R<#1Ds*LNc?Kx^*H(TpUxD|5um^1n-Ah<l93h&44+v_W}NJ8{-1tou-8^vxI9$R`MsPK=*;woOU4O}B|AR=)5qkFCCo=U$!zWajT_urq;9g6@xp;*zL`${pQf9yeFMP<`i!M}QnzjfTCEJ`qftHw|zZZT-%yDqB_LP17mHYkN^ZQ}8r4hs0tm%_bI8Xte863Ov|?RAlp5t+%<ny5`1{b_5NhPpmru4pgfYu;MFgSAN(8~qXmdaWftTU8V|Omn-70RDUS4eg^ra;FAaOs%_KB)<sKvz$Tt#J6s6wvzOM32atj8Ttm)YtLea@srT^{vA|7Xac`Yhe>=8;uYkCXt<P6A{OqvridlTbEz(K*5E9FL}iF1oTy0~sy(LZ4mcQ8wB3nU?H}1Y5jXDxgvTuHgACP6vqK>#=-P?n22pZniqipV(U(Y5q0uKvavpuiPN5GlV#uhbes^9PHfGg?M!J>Fn5y+E2!enwUF-R~(^NB;bq}y(t(c7@ge$8z#f1_<rdPJ7_eO@7TC__LP%CEnbZW_9PN{QEO699K1oWa}>N@!erz~48yg|#_v^X=8Ig?&ulT=>!YSSjJm~uLnsA^mjoDX}W*HIR_5N7FEp@R#7{pZ~4k=e)up2+G*E@5ztSVnE(bC`m$#l6avYmS)Nf1?Px1*hM-<X#&JxOX)4TGz)`cR-^KoUnq;A2jN>{i6Z!Yx3o#ML%`*5|)0wFyJG3Maa@;6w-$0KUw=Wib8Wb=6RT{xA0^!|A}@cKEVydZGmE(wtm1X_{JIj2L0%NZ-c7-xq!8AG_^^`5^~a&Z7LyX>lHG|99<s5yM|=e&9M1#^?=XODZ%OH88>rxbf|rE#?^HeK5GVpA;h!}VmSt&h9ljs8+_%))hxI_ocw5yTW8C4xMa-A`d|BLeW`nuf!6ko)eboK>hsVycV`J7k+{4>KbNJ+B;j35I`r)U*wE=1G_1KrefWN{{U0Y!ybA$5<&LvQ%F?&>#;HmL&RW6chPYbXA#$hG^wo6Z5jdtrHhVbESc$qnfXgLi%KR1?GHm;=WpQ3ErhYNS%@pW16kzx6t)0Sl`~N^5x>DdQ8_xuY#nW@g8g0r<WP4!*EjSApvx9UV7T4k1sE~0Z%QKnI*Ui+XP{?*=dC3ZmuOH{`Bp*9(IUgNcA{ZTVJ6JK|6FB9?ehau*^wZV$D0P=W1*HCGc^vxNrFmhAPg{1CqH@9$eI{t}CMG(FP!Ly=3)D<9Kqc6YDY8=|1abc^@UJGH-~QxaY;@XEZ<fe-cz(|}PP$5q&IK4xAY-+n-L<4zlbSZ6!kP4d|H=q?;JRt6g7j_&sSj-gcd4IfOJA=snQE~tF)&9@8zDLg&ANhZT0|P*U>YZfju0+HmEKj1a$*qEpWtMqzlEoDLTSQ{t$O;R-FP5ZUZHjlA+$Me84{o+rP-rt;yXF&#{Ij4A}}RVrNYv;>V0<oKeKS|vB0dv%+T13^{5F}G{Vda2wNj43<G2$?!%dY>pjDYr)fRgR32Ol)v>JcK7JU$!#p2|)GCs{=5kTk@{oM+i*NO+aWF+r8sX^NZ$_O)Gr7l1vB(DNS2bEY`TD4CYX6KS@;m9LZyuERBGLw|nc|CLm1j}|DDMcLl`WLp)-;y21X5+i_~uDS&da}i-yWJ_b6vX~Om5ljifd4{Ko*Z6KQzqI4YcEly(|ui*6(>v0|m0Zt0Cg-Jj@9ZL7Jf9P;~_e0EM5**60RoO%zM8y-IdYk8meiAZY87eSLci`a@fK%I-%Tz(+22tWfTPW)!raTvc0y$Gt0RhQT9HfEKwX0|EfX0y<KOup<MG2&Dvc;&UQ5j}Y=I7Rd$4?Kwj5icStClP%Nxazw#txa$RH)F(!%BF_JU(LM}#G#&cW<aK^!^h|LApx`^9$cdT=NC+%w{cjlY9DahT#{XS7xun466}3a1*9zokc7)qz28o*mb{6BC`WDhAU@VpxQoB1V2Xz!*78*kcXtalFRN=Byb&QQ&IT2;T4+(=cFtiOYm;e>;IN)Vt?X)w^(c-!!*P@IyDY8|Ps1}!IZzHKZ>``>AE0=CtE$mq%%!1|)ku%I4^WB>OUNkh~A3&((zSE3%!SuLEW2v1l%GW1sB4@GlZBo$m2MKg3A*^z;UT#)T^o}`x3d#koeP+cm>+BkkY`a~~lT0Ra@GQ|Z)SKwR=qB>!#By>7&@|EbFB}RABx!wCZ@fcz&grAdKB?A6V~O8?r*c3JfbTN2rE5(XY&E32kylBrhOXdQns3A~v0A5|1H5iibJCv%27=t8`zx`L!AH!ezxzC)CebB=J_{1lL=jcU5-^Vz5hSIpCu<PMd2N&N1!)P7b)l${qKd*<8InR-1!PL))_}<4vE&`3YCaD5ZtR=wOF-Yv!XTEoIjSY*bUU{RPE}W3)>m937ei%Rb^bXvMA+sb(T+Z!=E(CnmK;wNGeC&2+~y8oX_IywFc-9bNy71wDh#va)s~#2ExDO8=g0c)@G)w4c&HU~g8K?DF+UmHBd-L;pOuIm07L%+=bp24+c(tgx^ZHF-j9`p1Kib6S8y&SC(KbF3jLfvV>qM|*~&EYDT>j!b>{DkprK#=1XUTjV^Y_2dM3hB=EO9EB6{_U-fvpDGqnHouo#@IafH|ACL^D^pdr0c)A*lcxqP&vYuY(mh>E!nlX4j^qj+d$+>@6DstKKPw}7w7jeoT-4Th&7SSfkQ!qc457)!mDBejwEU`@3(YJA7o7hS~+NoXupvx=5Yrj!uTgyv6938vzxjim&Jx#wb{J|janRWl*j$NoQZ(OXfV8L-dB06EW}tmijI7uo1eEeSSHr!R^IRj4DWaSE7m*bqd-jU`$c<aiVt6FdprZPXN|`)q6*Qp(7#-7!k}$yY+q1pr~mC6#3S)1I&)3Cr7&8R+_B+!C`XPS}4HM~)5HWIYpf___#E&}!&+<un{u&aHYM@ClJ|7QJUvVd`qLC6IFk{3)<|4QwQeHN0+P(8{{)+mts!xR-K4aJ8W(Nq#c1{ToO%ALy7I7_>*)aM2Nl=xYauxx#(WWLTRS<Q@hjnx<t~G7O{4%`jr`d^4c{e}{s2?ASHG6*i|ZI~43@3ygQflK4Iuz4VH!F8>>uX&rQ;<fJRnh=ULSOcjFlT(mz3Yef7W;w{1O!O9j%EchIiZWXMop5aKwhlYluIsuqfo8#ks#PYOU0i*;)TsEs?f*-qRjarO59JWZ6wQu2N1#jRX{_Q8GxpG!1K%MHQpp@kycjb*xWn8Q^HgPZ88TINbMIYIC+;PE9B?f|#)cw3jaAu!){_yTx#M2Ko>$zDXg8XULl|k#-?@2Hg+4+u`7|)Q4aIk^uGlDh+A2`Q-Wtmwc47kv1cd&Sn&T&>pS{fN6&RWQOnY%Pk7H|7Dtr%BJbKG8f>y#j46V78ARVqr$X13wqNSD`v%;E`izR33u4i408nN<kX(%IZV-OrWFQI$edC62f2r!V`%OtlfN{M(C}whtXoJz@`qHzfdxHEdQq_pRYzl$jWfiqu2^1PFHAuBg{u)1BK;XFcaR|1d7x3o=sxjRK^-`0`e<hbjwy3cE2%EA~}To?FHdK0dAOhK!>VIE{@6+AI+a4svT1Jeg+Po^D<t?|~(ql{qQmJr)R+kTt-@-~ABqWe3JL66cvcWX(8usunKj=l3vvgNwgb-!ep^u(95NaN28t5=RS_TrYpKl>FQp?}^ierv-F`fbT_!8uZ)K06LY8l<uXX`mZiSIAmu@*$7*lhONWV6VkylQ)4jy)IJo7y9n|T@f02ADLW5ru`jff&lnqaJ=_I|fHTQy0GTo&L_!s+5L7%JF!!>>@d3^2OLo<g2w^JKWv?XJ4Z1<C6(T?tR?>tYD-`r%3<iK1vBP}@&yd$KT%J1)M;!>tTF7Oumz`yKav|u@<aYaz4fPcji%b@0^#o*<m9p)5{;^T~)t(GoaxP{-p4v2A_Mt7U)NH2#O}5ix)6J=uPHM8xa{5uW)C~amrJU{;x53qX;ri0^S5>^=<*BrR<AzC^)7hgGLjUA|u@K^}098RzkId<1Y7mFcim*EXpyr39C$2J1I8n2-adsm6(?6YLk7_90Y6Db&Hx8(mQd({n8K#(ci;E`>jC0x+i!Ze{CLUP=T{yR{1wM6+He+gimdJZch-OhJ$97KEPdCYx8z8rU)S^PqaspvS?vCxw`nvua%?lgCm2YxI8aR7OM9IVdZ;vTn^EmJ^<4vG1c04PEuWV&C0VN>JDy(eDRORNMTh>S2&BWBq{BK=aNw|sK_RWiX0vxsK=%5&=k*Afr|KcRF>P`uIDg$#yv{fJ<wt#x7>w7jFNv<Z^Y`mE+BRcf>L)HycoBwo^J+*7M54)WEK3CP5;1M)e)^5{b!pp>!8;dcmE?ZVlWdU3|M<O}7LF)^J>D2#_+u0QXiN<Aew^-Skzu{oXtwXsoy*YwbCMW@iX*;P1&UP0IoxUzF-PVNAe|wH{qf**V15=sZf};^B1O8nx6B$l%qkm0)cwR5PLrN=(JI0tDy`JMl*l3I+|Fenl8<7zpy70DL<EDrGTYDFxz3?wt!L+je74Aiiy3to?SWK{DnL(tSI))18v#8gp{>YBI784BxT>Gx!ywVHi_z%JqOL9AH=CG?O+Q$!}6+K;^Uxu+DsQ5{Uvf*UPDkp}Ld#{5d2`U`4OYWx=r9xVuI}u#F-8H0r`IZi3$28<aGu_*YF=@W^?crZdf|+B8H2FYV(z2d6B8hgT5rWL>5ww|o_LqQ?-5Cs8l7rxA_#F3^XTam~tzz@Nw1McHVFG!M^itfPc@~Gq_5rwKdbBYhE4&7eo&pnLk7a%%E3UX}^C>8AwQu6f@ShK&`)7ibTr3pGydfCd*>=L__d~V+KMe_!6tSklq(KyW4C)g&F$|wf7@)S}Oll~G>D8gg2+5B!u>xJqc1;n=9A@uHP{>yk9O?KJXr>{&WD)zdOBCbQC?k|8@(dB`Rssh!2d&D_Pgx`t&py^Zoiqoi8WjuRl7S0fX{<AbCRuB;;wIJpNaW(x&WB?O!1RX4TwE4{yRF1uPio1zH8BM)!9p2>HpOfitfl66U<(Z32WC}{D#MfH`lxf!0F$Er2^>9{;=nY?Szaj!U!H&ZYAea)0cOUm>w}E8nr*8oz;bZB%tfAFaau#kQnCY65ty!@zID_sf}cC<c05gzwzYW;AwP2WNP2JRbQgv9Mf1m%HPHl6N%>wM_^8Rx$Aj8?BG?wfNTI#KKRd>GJVlSQyt*6=L%99dFuY)MLvnWn{f6ss8$$D%-phDD<^(dH3NE=X`>x?(mFd;QgTSc=%>8l<Kraq6_6peZr4%Ie1<4)@>7U8N6x~LmQfBeDgrKr(?70RUMo~Da2X|uG1i%*!fu8j4FNo)!O?XYP^noY$j9Q1$V<+p7u6@>=&x6oMzK8|7bR}@ER1#i^Vcl{t+5VV1??gF>SZ0sAh^>W;{avTQ^<YI%f&G^<1`Z|L<R7caOI`qWF&ln2vbzrfOxzX2{S@Evw3F8vS!?7?iOBSuNl%6Fa727I!+tx<tMev!{)7ThHH5YqCYl!cTU2aSexSr9OdMh_K)+E&AE${lg%PU40AuAgtf(#vIuYx{7|b-OQI)f&S7sByt8*tgLX1sn#RBmbQ#iHZa_uB<cSgPMIP6lrBMY1&PAi3vGF3P01Yk3F%r5se6j>{l-ub>bHY}w#n+^C7n<OHqInAYGG_|v7$3J+69)+8AAVWe7lSz@9A2lp;bpDQ4$n@w}X`6aJ3KA`in?uChrDDS9o-Av5pxgV?#>1}9_ayPQ+(Qph9=LVumN@D0Q62$=^aaJl=o68NsxhZjqg&1lZ$jFq#Z6{NXzL1}#-<O}7;6EyDw~5pl5peOco7iFFEBHY{|i#wgT>&xm~i`I0=+fgFO;D?DS#TMa{7UnEb+-0Ea~tZ)OWqYX<43B_Ho$Im6mI&8YVs2FCY1VWzI<X;8)`%kyI;3ttF>r{VuQ$8Kz^`Xd^dRL(VTfje!?ic<s@(v!*Ln3Z;zY$^<_wH*gb6(a&PSBPOVtFmPTDYTj=Uzns<<Az~#X+MDd*d7usoEr=0#iC0Fih_m*E7disX_)4RPIcN68%`fFFqMEH!zW4)_P;U|&u5*R1nX^-bdA`1z076<0dH{aCw>P__)2-WSvM((q2_0YKHXWc+UtI^pLW-bve->4RpeJlhb+F58fe$cM%?-1D0Uf{`k950#=NtrI(V8JnaB}=4C<jS)S&FcGL>@|`#KWc%Z5D;6nlJ|>1r0us!csjzt0hjcIIFY!9FNE+<pAcz!%YieKy-W{G#S`P`j#}hkJSOic(kAU;HMXT5O8*^OUy5<y?AbPaA~w-He{~2c(!^BNX?CirKWfnco4uulPQ?o`0tuFJy7N#9V!~>-!~sF`Go;6MSW|(XS0;{@_Xr;rZ-E7#<+|D2J}WGu5`1uTv+Wz_13ZqsZSCki+suJlz6FT5*?0p?`ahfv?B_r#-72+f?$wO$<CSA1};BS6Or~7R*tGeuO6&)S{Mo~qfr4fczo|ko%c&5&^%7y_;X_a7K$5nV|igRnh$rCg@Jun2e!;-kL|*9$CY~--t>pGjL6R(m1;nOu{}63%42!rzNzmQCH8cH5&J24=TuW-skv%=&*)l+;~g9L^*kRkH`xcw{!Q<tzw`sp_X3Ga<fFBbzG_-ZLGQnGe&yP<jwT-gGid(nKi8;r>2UWan@fDKZ8E8`S_ZHZ2^%WkJJYr|!@vG*N_lXK#pWVx_Mwk5gex48G}8|6G7UlYY5#j8+eP&j^W72X#O64?na$y<T;vIg<W*n|rFhx|k4)qI;-Y_#5E~-cR3h`91d*q4Cz0F(GDhk9HxlVzVu&V38XnYfsZGeEl5U-EBL=)mHJ_t>OWI~G=ozZaA?mPRoW7b|M$~*)Dl5hBF1+e5v+KlYni@bXLCJGlNK!OXk=jlEaW06_4iAP6K_oqrQ<TXA@Y}@1nUSvPB)-J2S13m(!SR(RYRrwhOLl{?&OCsp#%;hJqjZ#1as3T5gtKI<n<rsVNhLJEGzH#HPa_d6%Go0hy#NX$ZT!^avS-V?_4E)h%G1^?2J}oXaGr>{S}-W)f4>J1E65sz_8d=o_ZIdH5h@zSsZRZcz0+jD2=e6H*`@w=M@IZCxa8k`Eua?TGUG8pg2Z46PB8xXr|cK4kUtv`a0zCR6uLza-sV9}?KsQ4%-n81WYi(fW|K=X3o96a%xn)7&tK#M9H){%slJ<Ip`sXbb-zm?nL;%HmI&q|&Q(lPGce>T0McolX1!`fY3`ONcN$um+-RJ;*5MbHPfC6$khJG63`Oiyt9@#*n16iUc7^LZC%_7bSQbtH!p|9)Cdo;uxmlso0ZBvZs%My~2jt0#H(j|@X1S57^T}G$_!WGT)WfnZ)TdIIF7HIoh+99Tw#a@AnKL4u9>%c^Z60b>ForORZk=iyQFTeqGT^S#28Ow?_fWxFTO5>`i>3WAos72yBbx&kbam5kXD@-m4`%vf#J_C42GSLZDM3LLJMG@+bx8-}xQsclpzJ-fR?z}=a(Y}*gMC2N5qCa_m^pNn--0+kHt#+}E^9J7av<G0DcSgPI0!hang1IGrIm{VN;*rdECDOx3Ai4QQgLsP1fK3A?`iUbsQ&|-Ay>1HM^X>c9t;xnN{Otw>E!S;B!luIIfe3MAbmO8%15@v9UV-`)d@N71I_dB`w{95vPFVKyMwTPz7<|^7N}3qb5;2uKl9v#7guH+lEcpdDqcgO(8A7*e;UM!6W-3}*K#s3Mivw$KI6T%_QQSKsKimMFB+-f({Lz#ZC<mD6f2UIi|((Te`k$7Nr#!dq7u(qS1)dJ>V9aCKeGQ0I`1OH#dRZyj`PS@ANLgR1Q?7OEWVUkD9UMZarqo4y6L&<?=2+^J6Onu@92(-fiC><AmyJgv9%ft>{~_}dA_Nu4gMFsE&pTY%>-HJ-PJX1^hG)gc77T}3}kG^_ygYSSdZKA>>JVSj@apYErs9%NQ6|8biFUkXxvti%1VLx#7X_R8WL>o7a0I|Pdd#ij=E>9D-cS!;j3Hd!68EGot&Db(~|4dq{agd8avA(e#=CEaviQ8s_Z$oNjwtZu)xE&?zx4T12Lc@I<ADj(~YPfXCshtuKQ7_5>C<+JNKas)KO4w;_VTdE=nQ`!vy$?pvwfnv61s}w>!>DqEl*pyLdR~jJ-h=SU*Se+jpe>`D1AZl~;N#pI)0B792_t&L53o>r3Xi`dE9GHR3o-rJyS@cy;*?E%;WJfLK|S{Ql{f!B(4Zyb1|w0wpwIDw<S<E1WMGwhxB|Dy2!t&qlj<A#ki;jOtANBDPp>IkS=eQyA!7YJr+jpYdK7g`_Jxmc?Ze5^qV|ij+Kyn5A-2b|K^X3!PTd#Vdb+a#|wGCp5IEHy$W7-iq8mNy-T$DUTmMCL-;vwAB%fH|-FKfaSIBzQpj}&B!vt2{Ra0stNuL$}%0cQhHFNl2!9jM+XzlBz9Estekl#9u(bXS5;voWOCU48qg3U1Ex1PfY0WJmNmVPL(FQ1oQa&{8<aQoldVe5iz)o4bQ)Kf<#WU^|8JxTc*@C$>YOW1oyscPr*S%?0^5m1Sgb^9t9%v0L;)64!yC`Gu3}9KaP_!wbR*I_gXs&9qI*b|B65K@;nSj9U!j+jB{|8>{WQz5_Rb7bI~U{D_m*$b%4jo%cyfi8;R{AO0_6z!Nwf_f$EK%<ax(9z;$}WIkoR&eoO<H%IRe~n(@?~`8Hdw7;B(hlS}KI9-!U(J8yhz4k-eJk?fSVO5O!>fgILt?Dqp885Pj)4JOK6!$SlTF73B2*q{6wTNV#Z)uRar+wq2g_b7L!Y@xR!#2YdqQ@B-IpH-Q>9t{3o$m&i!WOVBM~kQ|0e9e)|jq;{0}7ZTXUN#F|>0?NvJs%{cghUBg{Qrw;v@BAZ2)q}WMQ$0q$XstL3lLQVts8M*x7>Lk?!Dklkf{J8eEit>%Td-tHBh6XIu=DsQ=b+tqrrnsH>z1U8gmEigB?FKWL;Xm>#EqNP%_3OiuX_P?a=BdUvq>01w*c9OYe~WS&sKi%9*7G3A#YR%-A%6<CJi9VypwETBn?&XzAOjegx;k3T5?2sUla>g!Mw-Br@?cxYCKCJ;F<Ge-jr%)zs5UjrZ3~{HEWU8io#>1$#q8u%u>qtY)rgt03v0VIvj?$_7>F4$P=2=Xi%^eEiBN66|(91<LuptDJQZ(%gS)<x0H1t()xKhIf^=P5*KTuiMhcf_HEwya=7H^gTF(L%?AhSy(3wLtE4|N)5aS?3b)O;L?!~(8w+vW_w!(%Dw)QT0vLp7HX3b;cbu=Vh)xij(gIw1P1rJ}=M2rrV{0Id0x$z-Y_l`%?fbyYcJPKwX~(*UFDE}6JRV_MFws?|taQtGz{0E8=$=?r-3&Nk6eTab*Y#Z7jbww1&j?sVjtHV)THdQQ!X%HgUc%Y1)ofURY$kMu?HcY-ypS>3uw^U#`eBibV~v6iW7PxEV-nBpgHv_2Shm`bvf1nkIYG)f7g`lN9oEcFq&GoA30zSGRwiUOIy|#D|2%TJO{Wl5<mI&8h9AfMgddVh6AiFwlqJR*Xu2&E-WhgD?yV`)lf<9aR3`kE_jodus5zp~qq?hFN#4uRukkp6PkZ<DL|O(pV&MJ_Fx-uoM2(0Z5<2m*K^JV}3I@}lQ6BK3Jh@L(95TE(s;NV24cJ<|K$$sU=i2(ACW~~fRkHD4k#M@EG;Ci+7uCxTKFBCoc6<da5@T0eMtY5~*Sh7H0}YY|mPG~p0sNeso`5*okjEC%WSwPzqcR#44JQlwNg1ZEX{-UKg@dFFl_A0?LnW7c9?UD+F%erM2FTmhz!43^9YOFn)k#kNr@GtUWdpv203#4$vpGzLr-pj_&e1pbP__2x+K*KDlMn&*^DD|`VjWEGs1=?c`LPdfi*D;6JI`ZPbkILLEdX}OVz1~BCCqTeVYdnu4-&~Bwop5}qfi8p!L{V+e6CA}c2q(#-a(1E8<Rgh$d;x{eq33hnwx|I$~*rJ#aNG0nCpDq0x_qxpmBCLgtn;JzNxgZkvPpeAUhPIp_EU=>|v_htx4L0b*#rcEYHlkkceWS9RCH1qT}6ZCd!U-tc~?lbXFl@(kHP9luu}!+8e!gb*K``Mw>EK5ZqfMmG+^o0*-IwMI-hA=s5P8<Gd&C#dC51`RExtp@n0%Uv?fWyGF*NyPUqJj&8<Z3~4rjX$($++?0F>_fH4p0jfCnko@@(+90MJ-bE^!^udckXw%B{5VZJoIeoMh6ZZrZTf%;bL_ja%NzoTO$+n{639)7LL3RO4TEf-pEcH~V@iqou6f!3S%d{9<7Tt~58JUUcs`@k#nn<A&<%V$S+a0U#9?gY7DEQeF)E>q5<Di!o619<?hL_r4;Fj_fJKz>2BQO%Uxg$zV%paU}Wxh0>VnSY!{(lkSc4x={32!uW+@g2$-Sl$u&h+nwC+dOl=+Wp2j<Z|-wZ!)wO3&iX^^wi&w2bYXQ;E)-zUf%gP=ShX%0$9|GCn#uQkwpm%q@lTEb<(OGZs`aQ;9uQd(#FP0UvFe@^onGfncLn<WOrdArUQr!dZb3hZ#U{+0d9cKY{LqBOck`n;WxGj;M`ul49XJR#45EXoWkVIki9IlscLjj*(?C^XS~h^bYngfxb3ae77XU&5n{FnYzWefEKVE3ePK)VVY>|%P3&jxiUd?FbT?HfN>a!iALe+^J7lN!Jqan$aZ>2NiI`@tV<i<oXI<WH$-kFlR>_@l;z->7Iua@z7y*k$1@JK4v|qtosbn50wQv-;j2cG7+Lq@z~3JOg+ieBeHxbzGm**`lyhCH77S5#u#k~xv1Zub@h0zFtXm2dWHAl#7VY=D;2*Nmewy!P9}flDI7^TH%9JYuzkN~)xmE2aD6M1&v<~o#e8jw=UBkxGF$8CQK~01}3(;eaje_#?lvEY!Cp4KUzg*m5RUtxN<k0k7sYKna97A)~0ROkurh;$G;z-}%;zC`S2pTYE(<rLzk+5UGi>DXSH{!z1Xp!`b!Uh}q%`Q5X>Lx<n#;U;SX|X-2qT6Q}=4`(q@+KhUl>V5=hb3YfGQcI~HcxZn&Mt*2N!}#PB2)KCQzHgli!)YVfNm@2nIcJkBiQy{<S46iO6C`yDi`+0OqMkAm(t45Nk5rY?)7Zn`l&oZbR490iOsY=!k3>qHCuA!zkofNhC*djCrLAL{BXAh5`@C0J2RH~(_~s(B9wHotHr5V?6hriaCsBY!mjXxq}$)cJB-5dfE~7tHJ)|08u`d?!qqBLbBKUfT0ytC$=gCGkeMN7?K<?SjY=F)=OCH`j=qlgf4fF8!gE^+j!_}I*X~F2B)&NNo0xHkDVZ=RL?br^t><~c)I4KRVS%dqIrHbYV){TombGjm<|=r4f)i4@Cch#|7}q8ekb7piXA+&1hrlb&9hJE@Jt(-7nzIB^TA|r~pdD~s>|g`6v$2{A#)4-*lfn`I1NP<M4YYgF=ScsJGWp#8l9n`KA)AQ}EUTRf7P4bFriFNbIVy1(g=Akw<mA$h7epI6cY_+qA$XSD6#G{gCfuX;gg;Z-;EH2u0qG3_A_53!Pr~A=z2u#c%z&=6LH&nrS%;rJzh!<ofqA)!Gm!bsQ-PvMAN%uf(=n$=+v~quD8oz>*k+K?)+x0p0`<~Ml;f0_<os81=mp^8RISF630nwXBi653AZPM?N3l_YN=U7eRoOD?l-swn{hC?aL&Ne!NMYqKMz}bAz8hZ{J02Z!nteGk0N*rIuT<){{9q`=-F4-x@=Yh1{AoHcfSbnMrOr-WG~r=0s4!4Bm9aY$s+IGK4XC-3ayY+R;G2*uT*AOL($50Lok&cTPO2;?@+`SbF*f&?8Ikmdi`9;L5#N%Yo}~7`C*az^{!$6yeY|sCV)ZeUx55dC``O~ZLY!#XT2jOUV-HOu_0KS>wi5U3H#XENg9%U1VE2qJ_+RQYn4GoeQ5I-*3S{EiH)_xM=>N+?p}qs<>>~iRViAm%xCcFEdk9!Sj`G8gLlsg%GOtO@Ov7+p*!Ns<$=(6ihZ~rw$|;vH;mtVe`wwaaVhFtDBN(K>T;fp5ZIL$s@mrD}Ox=0|6YND2X0MmC!tpuwYEuPI)a=56i7~SkF{wt^QwTb3Zd;?Z{W|#q@Wr7Ie2sQod1|jkvgx#Fc{n~~Q=$ahW6h$jiQxTiGwD4z0kvELo(1BbL79^1@(3G9)j~$2*>e1{;|QClDngM=p^PY?`WEKE(Jid?7CJN((bt&xo9xG_XBjLezrV7<AF*)14||ktVDpl3SyzamN6%Cwh+Cc8+UH13DU{zpr{fFJJld?{N~Gs_0L0Jse_Th%;UviH*7B%|4Wtus_^q-Qxn#ZFwoD<Cwnl+4==Tt5QPLZ`gT2cl$v|wUCgB36R6zft`&t$q+-xdP<`C%$AheentmBI>Zc~93R0!yrbw<lF%?DJ3NeyB(>SE(l0O0XGN%sBfUbIW3O~!c6yuD!3im+QZuwz_ykl}hdQ?bM<oRj1}%A67PYRfR?*L3SyQI}fUR-a`UrWrbT3CHq@(?>Jjnpez1d2Y-sn{#I}FcL~9Py)XF!yGDxChzo<V6KHxK}PpkzHBU(|B+dC@J<zU*cT8Mqoyf9(p`F>MYXs@aS;^^pnz0Rb4Z*SkQ23xqwcf!H7tAR-XGSqUrTX&xM6kLARu$fYEL!$1V9HFHi>~px=04dbaJ@!P_L+kLImSXh|mqYXOK(tdu&Ch$Dz1N;xP^j95XA`z6Z9(xU@G_XTDxn)V3T0C%am}0+Ku1xtUs$R4r!v$Lt(Bs(?}Xn>yQ+EigGaLXP4@yPs{5OF~=tydNH`$Z{@a8aacD8ZIU{R-ll>i>VA))Wq-t>=9yUsE@$ZU39vJ6Dku+gVf)HDxjVgnqq2Qvt`981f_y3WnYhajg;Mj*xc>%Kl|ULq3CxBM$OO=>UM^MH312PChc9Mf#iDw7w^*(I7w0cP<lSPQyA->$RTSB=d7C4Vv$^2iK_qHYz+F16J=tLk{}hsN<8WaYsW+36E8X>;dp8{W0FmpT{-dNR6L+XNN^*yGjDGVC_X>Bh{6mv*qlPCIwYL~k=JZVjwo;mFRC!x3*8(A&nE1ca(6O%M{}|6b9Qv<*X!&O|D<$Pu3TfzfUcZZyq2NqIf@L>H0IaY9)oqE7Shs4aTt*PvKL9=X*~wv=paf*{U?)G9{#Tc@Ymq>q)q#ki@!Ne0gczIk@f6pjuM8$M8FIS!ZHhTmzgreky7qxmF=7e?j|&3r^#!FRA>L0*4_qE@bvK{F`beE9rkt)p~^t#rKVq?TBjr+Qj>&RzJ<UdVnWfrreKZrG{36JiAk{y6uBR47n-pPIBh}B<QWi^tbg1=B_QSmsod&^KE3Pr*1)oanSaRyzN9}X_v1T>;MH3yBi#PH{s|uK+0)ERQ968I17qq_fj1?1a8O1bY#SRT(bUzjae-+!FG1paEb7htjJt^D5+Ho0QG`P5Sw9ZG9L6gj20bl@@DH!v&b0i~uQ;oIMy8haI5xJ)xI~x>bU2tSmpD%7{s&lV+k~n*3;j_L`eYjhmphT(<M39I|1r3ep+)_Qr3cc3KnJWw8VfWN3T)Fi=BCgB#0@6Z93(nfb;E&b0F4~E02gl9REwW9^#DxBT!;fwGmekrUTGN5#)bfvYpV*bKi=vVQ#^eH2J!iNtnu>k!XYdS9FGemDWVf@MAuv2)f=}cE*+yPE_wN1W<1<<s}A0v|4@!7Vv82Ejlk#|`G;Qx0l87l`<<L8vZo>HJjFgD4V5Piis^Y^!ZgsLs<2QyLV|R^W<?n#3k9wpr`TLoXyUZkmNNdwLF@r@&AJBwViWzXkxm>DllA1kR~k}V>M;w`2yn~=A$n|;6o_|%8q~#DDWp6zt(zdQ*!SK=)LpIMuE;ag&9Sc$f(ouKF-{2{BVlMnXECGpvW0#`)?yvik2bUINX%H_q;q~Oh>&z}96}^c9o;_sI)bn-F*2k1`ARO~+`E(9{8kk?2y=|y-3|9UlTW$c#!Yqr-PmS&u#i>oK5~OW8vs^X_2N)kMJHQOwqJ*s&=KGP)nCq`kPKEV%8gOiE6kbJ03M4O8FLN|Q4=txm;sbwFLu_G<ueR0m#MLuj?^$AS_*C(G>k0E>0Y1E;iVFdXRH>!AFfR*qkbI7$4Q0TSo3W_3%2{N7uTM$7?!`<V4f4W9V2WbZ!7q;Ex?OlvcfeW*n_U(jskfSb`%tFms|}W2ETj?DIw^K)8V4=T-(XXpf}rq{AjLGSQI0RBfuWH)7ntqC{zwbPG)b~c^HwGO9a#wCrtIQ5jDexBmOcQL5q8Dx_s7vr^WhF*xP@Ty~RYD8FzlO3;CvjADvq6f`btOT|7m_2|sCpwiM;cTHw3h9ZN(TBcdD9*V}AXHs0ru8tST$i4f|YOc7rWVX$TiZka+b0ML)hxcfd|BcJ*X4uME1*GGNb%(H9rfNl5{X=Lh8gFmN{kVkbGPrFuo6wq@{xOdJK=zu7dRZGd#=knl|H){-3LNS6UE(f2Cgkk?8W)AVCJrcliL2O`{sOH5;oCifFe`ma$LzRTE6;R+B%1nU$s=p<{dyYX~xWOB^OoLCm9(18Y0zID;zqK+}KIF(&Kmeu1iit%S{5Mc_&S09jpTsS)>_@NVzz@7MMP1o@KeYX5D1G8PYflJ%%4d&>&e@ef8j1O*v-}siG7-0E98US^QAR`>+6C+)@sD$#vnA(PQ}TXnLPlf%#?E3(ZH4eLtRu9cFrLSk-E~tf2Q|n^hfVvT-H^F?OJB~6yJjPFvfEpVXu%E!Rf;57v_FfH90HSFSK9hd30(nmxDM(>TL?u@>ddb7`>Szfs)%pYpHXNmgM^4*nt+B`EyfH22%SV_>?K~S8dX-<EAD(HV>C|Ko`k!w>}48)^}jtMRr>oG@6`2cm#8S`3DQ+snfhuUi>ar}8(VhR;WygXWl$53hcX?GMzdg?g#WpxC#vE@TWt??1}a&rCmSFi952V4Tmu=T$T*femK`t07o58;<M)yS;!Trk><A^nqX5XnvrahGDiS52*iHdYrgT9BkHFHRzpJ0F3oOtPIry5}9J#sw#|^ttH_gi%$|24tsBr0;CCA{@Bc<t$@kki^w9R`s{86)L3M6%E--@9)^<lFy6rx0t6aej0j1BRK#Jz6l@HRrL#i%&=(_ji*pR8WpYlH@Rk=p9^uL+hVc!wS{R7fP9{iXw~oy0g%%Fbs9o*nZ#b~~zVAlr&caYpSEaku(*%cD6vFM+CXn8XND=D6Tt>wM7p^4srlczA6e;0#Tx{7TS7X$FJm-pgvC<swrAb97%E{l>`qY9Y=;?)};|03o4vN~Ufg%~7~MGB8MBrPC;FN)QWBbw|$8gi}KOO3Y~tgG=_8*&9c~m;gG8h@)j|6qf?J5fZ_I$*jpCfE7yQ<hWgbZg99gP#o?F>`KCjrFQK(Z^U9AZi+}-^G&vSUJ`8&BYc58Uk>ngq2qXPm@u7B+@QroZ(r-r*h=Eipj=3|hjM7M(-7<cQ$E4Q@!%hFux%^=dRiZl;*Bdsr7VMTL;N@~D;R9;Hd^)Jk_<xXLaBahFY#+I)Q&uamg!~sKfzuX;9Ca<rY?S-ZB-}?n;`V0o*)A{HoT0gjI$|?{+7z1Tvn%KQ~0L`Aln?Iiri!0lXj9!?h#Zn=X?iOpwn&IQy}2R`d>sa?DU<ghYd_Oje(?AJ?A%`BA-;HNEm8Ks|g+KS6<P5>sU!V49)<crDaq{{V@kcM{>)dPfo}(s?Wv2+pl+RQMjLeB+qA1zsxhgaaJ5Ig+O4liCa$W2F$=SF6dnIDc4;M#Az*r|0lq{Cq)KjYyK!B)NNG~;czbGMH;G^`SEIw49Myn9w@V!VU^aqpgsDb6X1yc*3u$HsA#wt{uI_{@rs%MjCk_^2C&|_@_rCR4^v{+DHI72$rAG@Wn^+R?bxcVx>H*$N%=7l)k=w*G?*Z!K(nO=q+l8q2A2pj4J)ylNl%%v%qF<GBw55a9Bq6|5BxKxs6rm>L`X<A_XHq9ZqJSVbr)}lVFoJZoBwI=I{F-aH_!^1zeMGlY4EMZ34{<J(oOZdt{3nJ0NK#k)+!aGi#eMltT2cI#m}QIEq8FvBPFx!o-<$1Us7n!7Yr;sEpbK&_!DYqlSZr2oXCp^CY?c7=zL-cNkqTEIy(fe`0Br7fRD0JBtKCr7vQHxBU4rkXUfDHD_faIg+j%PhpC^;=tDThH*kzB+Cic~Y5(J2S|v&QPpA6?cmF`?t8On23UgMCADL;J3%)yHu%A|P=9t8}6iF4Vh_mF@xsX}}c8-iBH|g+zsScuMKUOIT+tsG6pdDv0u+_;r8iWab=K{gz##TM3$*WlL%B!20O?s8dM`fVqL7(*s9!Nl6dOKMEs+Y;ibBgLT(&uZX&`SE5k(zKyK5wyVi;&ELvLGMy@)86%j=Vp{>kPwg3pk+FIStE)AckYV8jy(+rg9G!GiU|=$Jnr)D<2k1gphzsMZqUmLiK=!F4o|XbBL2O<n;%k@Jgqic@5k1<vV*D@~7{Lcze<d1H*NKE(peuVIH$UKaQIHbi47(pH$tPh-f)s4&quK_MrRe&MDT+xdZUs@1EZ%yqlz1T0%qA^vAs%H|~drXCfULWx*J)3Db4SHjSJnM<ptjXO#aYBc8J8ZHYbYo`t0$+iP2gZsdY!|9}-)hMqm%{dd)$Ws3s*qf5;HX;Rp^$~?%5pyk>aUzw-M&7M}2z)<qKZW7st8G`DK_*(RI(%ceUNjXhbgHYPZsUkD{Bv30v%G0DPkOT#8PV(8EJt7X(LNVfik#Px{DCzE#xEHJWDv3}=71#9xDBT83*GXM&6V@3Mvytca2-=A5haN%X@B|RXoBS2N+WyeQ5?pcw$=SPhP_FnA*|`4b)f&sL3iE;HA6!4QQqNo%q4?x0!9R`P$x)plsec(A9#M(>XU^~I0~_}<<4K-dF&OpZ)%S7!RUficl7=)^eb}Eu!tT*SKoKz(w(Pis)STpi<-NfCyf#*{ulj+<IS<B5OPL<pt02YDj<tfGyFd>akwg+Bu74PSn76M2@|9G_FR`oxE{cO10`u`rs8;%?y{GBn2RN67kp2&V+%csaa?jI{Dcut}0h<Nx_nuD8ah?AKIPwDL)E-aUJ7IC@XLUxe-Ie|n!#?g`|F>QUjQKgEcX^jKb=;+<M*!kV@*I#=924PWj9C-j((SO-dcaOti~ZzA+8Ba9`7pdbxMw}0e(|$R)J7BtsGK9*)@bx1e>tEVSga?PBY=xCO{8$dtD>ClutAq#E})vDS&fkh<Qo6gtG*x2p}tI*sV5)Osv^6<M$pUoAczLX<MB6}23E30ZJhW2<b<mpBYy2dnTRV{rb+z4{oI~r=Ic>a40squ;Fj75lTCTb)(ok{zR}{__I$tp2!DIgvT1(9ja7jeI&J}vB;czTgh^b%Qb>BmR$o+CL00jqFCjF1X`Wk=gNpK-pQ(Y}X0scI9^Zn`H_fJ-^i`fe*{3h}Qv?jp+W&s*szj7ogh4>|$RpEC>+w*(aN#rAIWytO5?>wf0Xim<9p%NC&ncgDQLk?J%HLW!@o*XhLb=^rj!s_zbgzR6?VDsm_rACTF2aj7!TCjCwC^50vnqMp!{X0RJe4bDRI=^Th~<`pMIn~3wwk30k&GdcTGo@d!U%_(x+BP!;Zb)6J<<$%2>H#S*QJh!kK%E275aVPC#548Z8L_1L<{=I8p$hW;9S3<Zx$f9LsoLk%pB(k-`ngNN9|191^j1(@Q!)<>Z_lRk9O)?eC}57hZ)+j;7>bDq|Aw@fI}$UaxfeBM{3SNh|^RzT%YYLHt=PR@QT_B;QB{HZ3xR`&=hIW%y^!ck`CkmYK19OvL(VZ6I$UzR|S!Y!~>fCZ#hQf#J{EI457gJ%qXh<nlbl#K?PA0Ys?K}lib3#C9`2`;d-dS9z&}`-82wXvK+h)%~W*wux>)_9z5UH*)fxLOi4tk8)rVc>eJJLWlniS;~!Y*19!4!DH{y;(E-#^MTqv_$VD4pINcw;Dcm%P5LxHN0GN+2CHWMf+E%Kr1V(53cCOAWD7X9>7(9$sK(7?=7HaGG)dH1BJ4&Q~Oj4I39rKYLL2`5fDmlivK%l*jHe|)a<>{L#9OauZ8Q#iq@MDY+!t*cn2+HLSpizMGqmU-DB-mfEI7=vEOf@L5sR=S2yS|wfgJJwv0J+;tOuPVQL!yO3nF2W?1g!6hsZbUp;l%cldyu{C<8#KkHssOa4`fRg1{>I8NL@6Up?v^oqFkh`il0V3;M7K7JQoj>$cbU+HO1`lWX3J>9pEGi%g>5aP8QXS^Y*-sO<?z89r}h!@vZpy`RaBP?&WnV>NNt#5|A#HGnNKNyqH^ZHnczo<7GrJe0D}GQ$$cOCMp3Gs0NRMG^GhW8VfJ;e057Eh3RKeoQaPmX-C4Jp7HL7BMFA<W4L*e!XP;cR>~k#jb47(uA!CMc&NpezMtK4r!oIF($<|KT){7_PFQF=;R-BKyD+r6$V05ZKuW*Hg780BH=h31Ekd(Zg!d~Sd{eMHIXEb<_8@>QH~@j3_jl}!P)E|J(RR3lL(UJQ9MV$qLig^LfNCH1{4(kc%PGUJv=C80erWAe{RLLb4P>uCi;OYYMT^Eu&T1AUk*FmdUdff9zL}({^im6^zZ-)J2;fa8DFCOqD<)ZoQXw5zO_f470%2w5OW0+yC20rs$Y{n#^o-777pD101aKv|i3>}-tEj-<<IBix#XkPny3NA8ERqF)^q{p>0NoI`9Rrt^Y~_C#G}AX{7XiDp@Vhq>5Dyaq$ku5E-|tWqQUJZN0t1#Yf~1r_=3;X{0C1nm6UZsSaWmbTd!iF36WE}%epAJ18m}QVF3RAKbO?j8p|rgeI^WX>dp8pb+P7CJCtw?12hJp+SGXu3o#nNO=#G&=0iuIGsOX)X{x$=2@X@(W1+GKaaQXhS$TY9UWnr;fHN~_ib$)Z3YTwaly?Bu<k=pX>51z!5eNkh6H#6&dmYs?0U9hjkNV70$0Km!|MT3$WVxQ_u76Lk|#^a%h#D09zZyLZENV@otdnvhIT|zP#E+5UTs`_PxGGR-Fwh~&0feaiTTL{h|u@F+jQbK1F8a=2RJxSPA{)5q|;1#i0wwU~e*F6h(#vQj5s;z?F20{!rZK)la-3a%`hhVPX!W@hf`$PEYixf`u1^q3`#PtHBYUJ(c??+7#LJMwnNme&GV};kvgdd%91u|4(Bb}K3Pr4-hEEC6-7h1OmAW5^9-bXFbD<f<fN-ebhCZ9oq&2?6Tg7X$CVp3hFb#?-Xn;IQL9snLw_%8o0BAI5ku@4>>m#K79x`dLUL4H#ojp<7bgI0^gZLueWmoL)X7)$2453;#_qZ&#^HyYJ9JSSgT5eqyzk@zd%d_g-NT1x9VkW(Jv#MHcX=N@-`@ss(d!#u6C7UknL5+~Se6WF48$|iSNZi^ePI9VgWH53FI(b8X))Au2&+PO$CGx2pmXoPl^`xb)d6?ccfw%>`&dl{41M-WmXi`76yU^wS%EK;JuBYOE}GR{v_!SgfwKj>1@=;s1Bp|R?6h*_e2?@rYxfqjhMn|(OidU1-v6ZRY^T)u!_WI)9s+DF#f8Uo;hiD%R+Ixvc{Kmm=I*g=$*4K};2X%1=Lm7D5LjZ;k_7AjGZ{>r@5VKj^_xr&oJopT#EGl{5SfcQpI_CK=?jhcwX_wY258}98|&%3o~A|0!g)a_(_>z7C#SC!N0^O4+N9>%|HU6!~P0c-|DwW-(N7rX;In{_(%sx)p$S&U<y8L@8XVhB^c$KI<~RMJSxd(^C*{FbX>NK@;IBf<gNIQZg$SiR?r8VD}25c7TgEyk^CC@!KM7z;`fpCo7@=}i8pKgNGU+8i~ic8gy-%+wYV#CgwS`QrYl5N>nR9}Z|cQTw0#hOdXJK?_UL3!!kfqMJqaO9rZm+2gCplmsWrAJx36yE18B-;p+6^v~ayp;t2fcDUA==RN=EC!;yWmJNM@nVJ~<PAuEVaX%tH2i+fiTbbCAp<#uXFWnK2{J^3)vH(rFV9unH4#&EI`4-rqT3M4VNRt~s0BpVn*%!z+oeUxycVmw>1mXMVII|VScko;+PP@(L2e~*`82BCJ5d<SPpKx;QpRDY0Q4*f#Xo`p-LP)1_@<llK_$oFblt@#v)B}B}RX?`8soAk*=^9)u$~ePj@Ux}}|GNbQ|KtY<gBe+clXHl}(=HpB9GlW1&uG4W9(F~lp%5)GX&@-HbI~j47?C$>^qKjsM4BzbNShL6D24mITekv#Ad8Da^bjv{XwTJ~jfMzrA-n6UV8$Q`mS#ICV~*oT#Z`wg&ocKwZo6eD<HEx!bGj%j6_%a3j3h8B00J1nErQ@pO#dc?3M5O_PNoPwy)Z(O{tYoj(@onV%aSS7E{T1UxJ2=lAoUO?j_#XH@C>Oi1O^eU{82uZs}Qw5JdX}Y@D!wskXc2F9~$oi!Bq5DjuiEsUhkX!;PS$jp`Of7eb|8*u!Bd72&1G+tbZ7sq`jnEfRk&LLh${5e1@abZkeHQdJ}Z`vlQTWF!a1}J_^UD1;OflCRgpZaC<Z0F>dSvHm?+08ZFK~Jd6h<Om|Noe2$NH$Q5=MIvzA?CU4=l&H}NE=p`%%Y?WZV1H6(S08y+qip9$$9&`K9mg&?5AXPds8L=y<uLc{DVFx4NuX({vDll4Y^OJ|;?0Be)4X7$i)V&K-v>?Jv{IKmJF1DS^479{_Cm?{3ZwWkoe95VZ_E_cz7@~`UabGa*;OfycTl#2Yfm(Nli-hiF1I03I?b?IxL2hZZdbU^m1qHe9Sp?8Qz`$1FECr5#^1!F{M5~iVBes9@H&k6E#9`prq`4Wbu!U{vSHVK$844^abSG!TGDup=^w(BNQj%gb%+IRY&Mf$`@_cJmz-zMkR7xzN*z(GUo(iOdjOhu(ETznono+(56K}ZV{S!Cu#14>cEsGYxF54I4<E6%-FSoL~6mz&@c-YSz($+}n06P$1hJZP`Cf|+n2hBz__h1#gY2RR&<>tr;<+SPjC?;;^W1B6gO|yJzZ!w~ZF%#7#6ws3mlu)OK-t-rQ7Q1QXT8CDqc5&YAl`9Ff=^W)&9N@b#`qo=sV`ksD7N^R0C0LEPJHTR&&H!xUaBiG;bncm3kD;7>=jP9lPx<?YgqxjnV%4blWFwCexi*cIHG4hi?J}_)@ILDEO)Qj?du;y~Qun+XFEA}Chw9dbyde{STw-`Kxt1-ZVAQAKSqE}2Xr`~077Df<8X2Bwwc_N^kN$^4?iO4hN5j<9s`wX#eQ_0$it*LneLS&^Zt~lbEqq3PZ(t7-l`pm+t+ZGPkbNWn#6&EeSYZmN>ei(Ac%iW}*$|!u#k(>i{cKFcd}!ks^are=@Wmp!++laxv-zVkY8opTWXYW&(6);0IX>aJd)f}^*YK1c^v&fRUp3Z|MBK8_et_bBv9!dUKTKK*))DB@7h3k^^Iz)RniVJ(?=SLCtZI&E$&%IknMYg<LG-{+>@u}f?cfFN{Ty3>*AZ`#F-h)GTGjwML$oMf7@8FXGqBB6t)w`za?%xu4c=Q`q1Z1FA?jy)os>H=0(0Dnt_jJ*?VqeZD<DfLOh)L^5y1YL+;ln0!^}&PeKI1Ac?4}*OHtO&H?3Z{+z)O*AelelZuSrV+JKs(C(?V#EcKS8)Bzb>fNES<aCcHzor~EPq?*KcXcioLEwKB^Yf7RP6nu<6a>D=%$A&@s8;8Lr<8MM3jVq(joDgud6wdZ@T_{S}zl3@YDyNaj*xe6(J!u>T`9JF|3fjFll&5Zdh3)`nRjW#6kY`H(ctu5?;RuEwo&(fnG>4zmQO73FePnzWiLjvzvh{^2XF4!JHNtW&i68q=(RCQz2S`Y@iHbNCqx8Lu>^eb6wc<Z9{s`S)Yp=H<0yvC|H>1<6qAI5ZcMuumwgv?XXnNWF3+(5VCL+RaKM!WlDM1*3yqo56{%j55bfG-~A~7&Ia3%wkzCdf|&Xwl>YbH*=$l9DLD6QF)f}y=05F<Ub{4uQcJ$*xl-?T1bR>V!k<uUE6dWXkJHtSI8W20pvn-UBo9N?HWkm?K}*)Jd@w6khPK%)ckAQa?=)S<DCWv)?UnrZ++d58&TXKdYcGF#v$5w71<L9u`awsdt?5xx=GMGGKLwX&#SQEHjr*Nk!*2tTAu=Bt1Hv8aLh5|bdzOpSK+w+w8_Z``s7joRodAW0>KuH6(hxpgUKYVvhho{EtwCiv?f<KXu8krVZ09f4d$<xwGMMXH&pFf#%P;2zr@N-0w9eDP@ot}-GQrP@UuS_J{2Slc9Kr-(MOQPDRuv@<|K<v3XR37>>HzTwwj&;VL(<aQAx6G=iyLBru_xaB?+qjUm*CaYIvQ^0Ov{fJR{XAT8+xSvmU^^!|v#)YJRuv!hS)#RqQEyL1NH-C6>!kEoX2np#d22Xh=@gfHunZ~1=dc}VyR(``g^-I~zCS-4(WY*iDutG-u7{K_p^+0t6N}~6j_JVYqm+I?p=lVaAO%l<SMS<Zkhbp0Q(XSdyeC54E^u7&q)+(W2Xf!uYqTOo7z<VvA!&=d!L!0WGB&;5sF<_y9oazsSBCGvkm7rb|-;uI3S^|Khq=@NyK36a3#K47+pzaa(P68tNq8))fevr4ZSpKZ!DAEc&-O}2Xfx(&-G?BAKhS&t;h3-H^rw#CZdRa*8lhV~^l2w>>vG|zfX?N1RhvkX0yGM6@#z;scT?uS^2HAINLx*7*3mK;y+-q+N6EVES4XRtlA1O!%qpQ+_?jaUcaLCu!UbNmfo}290*Y@HFE)iu0@O!o<R8$pnD|OXo^f%zpA${QItv>&wp;LV@VX5Q%xsRP~bpGB?#hgJaP43*mN3Zs3V>;ryB%-c{c)j>PZAC<8LWDW3)MAlp>ncTLKv_#Hg8V$MY8js6^-9ngQulI(q%*dabC!;dng$pzAbk3U-x7Wph)aGS3)I>h`sg17PV9aDAVA=~UkuAQ_qWui7_@J@1&2{kbbq3(tNS%F_h9<^m|~UV&JQ*Q!sViFbrD^9Rs=5zQDksHdB|@VK7x7O6`+BAgRL}Ep(xj8b_NFkR1y_Yi-aP_ymkT_wHCn^+VeB%5a|$&L5_6cz9jCqb^ZgPOX~Zg&P)vvAurWiqGK+<$QYmHnb(>0hV&x=^l&7tRpftoBv`A?%ZT*)Q|AZ$t!;LlFO8=Jy4mo6bnaK@wd^VC3l0%QWr$_ri3Xy=JttNH)Kk4?5`}`Y&^6A%E-N8&LMws?pbb%taw$!B+->^x)$3HcdpY8{3K#UKTl!(uV>9t<dZ{00eyHvH@1$C-p~2hmu&R7@t4kK$l^Ye<$H232nVwpZN{9#XfbPJ;oAc;D-l7X5H;GbazT{g|q^M!sz3;gcUC^bWq}yhaky-RlyL;AWpN!&LUz2GS#tQMZ=dcrTe3{VE{=t9?y=oO^V=y|<C24^bY=+i@&HvVmg5DG1fg4Z|mV}t)H9ISVfnsH6fC2A)*YC-bU1R?{W7D{Gu_1;A3-B|AKQW1jIBtR&Dy8r4-k55oQe*BOE5D?lpU#sQI+jcXRNFhnX-7g=ofJQjo!3CCPcnb{d6Wn@Yzk1-gPz$x?c*v?jya&?R<2|y{$ywNYgQPQ$l4>nL5Z<_Q_iLQ6Kl2MC=g}-L#M_PX!k*Z_8)m>$x6=v=h+NMvqL=C%0_?E?ByKT$V$Mc@SQ!oj)tf1S>B9-Q^lrg7qH34Wdi)54QZQTL->vAXocqK%c)HcS8}ED0d)ye6>Jm^9J#&7zYdL}fB9fA@b1lqZ0+EmMi;NsIUzkh6}G);G@WAOfvDxMdP(0IY17Es)b3=<?zauA;bj1Vs))FCL&JcU&3u^pHU!b~y0Xv|APgRi23BbL302vaSN9<mpz#+S3_mn?5oe-EXS#D}Y?kV`{LJmG@?1F{rbbsYemO?78&h{&t7<OvxJVnlv%84t9Uvc*W78xWlf%H(Quaj<3>KK&mWi&iGwz~+^lY`$HTz#t&WZP+k1aGVk`qeR@&d~~x*6Q)I{RD-wCYd33AP9sgk)=VHkt0eVr%A4PNmULYo?!T=B5rk3y`Yh!iu#53k4xl0F_rBXBVNbA7+gXX%(Yyp#DReV(u~A11KXRL{7No)Pq?RbZN9xip!c6+#=QPw(C94D+f3Fotwio9s&lS4w>IVkV2AN|E%jSDUPn{UOisf=oKIj2Lbtj#ZV9ylU>|L#D<2*(Go$|%wW(#)(PEbpNOZMKMmDb%y>F#&G-(DYFKqnr5Z#M8!=E%kH<E3^CwM^!}C>5x9)f-=@#3d6sb0OE|@iiz%&ea8^^tA;=SlE-;XbrD6_YjcCf*!1a^;p>VGW!a7wiwwQ0jGME?DxmdkN^S_nswiWq(fF@G{0p<W=@A2V@(m<xVn8SRl`3KwFcSp5?T_)jA{cZy2~tUo*f$|4@cO6e)@bZa3Kh+ifqJ?MF}wwC*o;BP@h4gjeWB&)|!t65NY>uj&6fo#*{>xT~c#bNof(L%60eVV-4lM=s-TORmd5Uld}XFhe@##j;wx(Y7)Qix&ff-wjHwX#{=37`SW$ZJ}V&NFGnbV6fAaiAGBk?QRbto|KxbRJ!R2YRWPzh?$6(SN$xp{}Xq45|M>bR$Y#DSqBsA7o`A-mgxMuBUQJj}3TqAcak@8g^vzrOGgYz`ypc=UbKE4HISl6$E%If|C!l-X(@dckDEM#aLsSds7-O)bXKAGi)_4CYTJMt)h=!nUa2$E!oCJDFyf%eV_FGN$4Dg+kNOwe}ba>%>OnMvfhe)K-h}9QKdG!V*cb67ik@(L)y^<K1XmzF(iG#gti)iYLZjW$cNupT%-~|BL1S0=xO}K8@=BO=cU<Jih8RRp*vNYm?sTpArfV;7|w;1fyw4hbiKW8olxVk0vOdz&;s%?8cfm&WXRR9Ws#@hOh>YHPW@6=1s*g$Q!)1W&q@~EtYbBMEIau0Ff<vjGJy5DFv&4=Yh=bUp%2}j=bCK1dBBMJ!=B6@RN%v=Pa8CybWtP=tActexTR(w7ZU)O(cwms5DGiNO37jyQb!!6%y;6(ZV$(7znt%!hYi_KGKg}>mc@LN-5N0Hv6t~T<7{8LAsXHWUiv5+za508A5lY@P~VB5nB0_G0J+1I0t|8sp>@*3)Juj4Vyj+3nLCehg8D)sx|f{^n0)sTaHd}E&;nqFit^0oyrl_jQO`tZjKjk^MdcuKFl{~S*!r)<h@0Uz^F)7BcNgW5Prp{)AMi1)K2l+-7a<#|k)j#yP`L;q<RbLY+ryXst_c<zYfi;tGchP%g=1pdYVJH2h*~4@gS5EJuUC`3-N1G23ZH(Bo+0WCT;>L$0=gBH694-com=XDwAF`Pzdmc0N!nVSOp@7%)3Ds=la*-<;jBb23dqG8v8!s1-!&=nf&6-YUC2|pScd;;MkYHh9YH)Isr|-YAcc-3(*|Veh$b`-up~&Nmcjd&Y{j(t`<Zh?ZP`~U=&ifqXJD_mwFcz9MTB}8a=56GAZ%ttgh&!L{rvj_=!85KL>7?`N4+;GWe*HVdkS4Q0qik8Pr(~2+MEmOIvzg*rSrZW;hKcYQ$R3TOA={#J!g?Ep11KhKi}(}49e4XH8_TLzm9_3>rvyHEZOO0=d+N8<~zANL-G}`OdmM<79Il_t@bXF^c!SXYl5XkVSUjB<sjI++_36rl(lx-Bsdn@gGj_B?(VxpLZ^|E`?pz_Rh!Zr*_uMBHwT^xQ3tTW={)UM!oga4K!3|y3Tfl@kl`&g{#$UNwJJ;CnE|F^kq~IkD;<26?Z#j(yMPZ>5IY2#Ti1|el6C3BcKk5`UsFWex}@!uh;5n-WTll<A}p!na8Xxs57bes3)gQXP<{j-@;rqg&hO3RaoQv;MvYe}zg9*`$*0HeP4yurxtmgU3%3MP4JRT94a#NpV+qD82y8oIVNj2XGgc<X-%GqsrkG5#v-pa-YDv<;f-$nh3ryJ+)yQF&XB57~MCSw(3f4#3g{E|I#}D{qGeTIkT;>5&GpETt5N_7x$nT5hFE{_9{nzOR>6w#D5cnT(V98h}Zp9#%PCCR%;HbvYu<B5waZ|fd$B1>o<#-qBuKV}Z1RD^CQ#uT7*=b3LHhj(iG)O^V*E$eF1&krxR{DPWo3)P-p|pRk?CTW(d{ZrO4QA6y%7DI>gW;xZ{oO?@jsPEB#7<~}dmj7=FFP@s$YZz0WgYTWNt*-sPl@m2e#r=K>fw4#Qr4AXvf!E3yW&&hXC4`C-CexD>$gk_tyEG;7wyHJflGz3?N?EcZGdf}`n|t8yQ0sd1_h|k^VC<WRw3|+xU%JC70fP=eh6jXPRb5V_(=+MYkQxTx_%@^LGl`$cUTw=`R+<p_<~1m_kJ6RR{Uvk>}(6|B^vu#@)mqDw|8L--8!So^Uv5kbl8Rz6$x%7k}Lfl#?9$vQcDV$8W(xmod9)OVPaXs?Iq5_9BAK_yid_}$13o=!Y~EKiKUA{lG`tNJz<j;aQrj6mw%*})vXFlalRc|Rs%qWDR0;UC`EcK>diff?s;_ms;AIQVw+(>7t@;R$H-TX{g;`}O)TNBV0|QXdQ7Zek4V*ZFhn{UuYPQV5!%L(-5Z1yCmVDOXTJ=^uH*jL(^WwtD=KdSNG}}dnq|DsKJc_4A(P}P6Tl!BE;mplu^e}<5p_&SC`y3MTj7Y^#47y*Xts+mi{+Y8{;M|G9Sn%DTTk^iQkFI4UoY#E7D*dAYfEk*-u<S3XwZRqT{!GQzfNJqKRGr|iaeh@-9U>Rn(w**y=Z}!=;G|WyNqY$ulM*PcJ`YCg_j2nE~l1Jt2=*_^x^|ACtgVp?<h^M>_k-J3Q~i#qni0_JH*`tPuZH%1{Y74Sp6|JlJ+F|*#k)uF~;UBx0OQm3WMK%4L5Pq+d?ag+JnAraaNqSk|sZg82BZ7`9WW=3qX_9^&(Qmk7GFD$B^C7&I^c@djbYKyKRh2U|L_xJza)whhg}4&>AA|b@dZsq}^kMjs-7K0@l&4*aM?Uqc>ja9)1#x4!04e8<b0R2(U;FDI}lTX3`oEaI0}Z5~HDd5Tj8*gt~fRnEEEL@5PMtra6%P#O4kA_fnFbO)AFW;a$*%{s9$FDzG<NL8m5kQa-EFYQ_!sFTsJ))2WrGFI>P6p3x})SzV%)oNK`dfNf1ZOQM2Ej|-RYJ?O~<pP>{dc(#&82VJU>LQLUX(v8j51E570CF=~7JYHpk@QgYTj{z~HKSe4Gd%Q1@W^Pp32|e&RSbMkP>j1;3!7+7-)Zayi{Feks)pLNFtcTVy8O2QYPf&%zdkBDs;uwb|!E>z&d~G)rl{Tb&%WHSU<H{eN+fFz0wWkL1dC>@x9qA81f(C{?_7A@}pJ-L`wN#EIQy$2oyU2CBV8hg*)XXIS{JOy3wwCacqgCV6i^J|Iu>=6<sNCok5?A&26yzp}yDE0!yf@V@QFXMde<A}nJ>5?1*ji;jx^x9JfG7yetFxalUbeH3<L%~McJueXHPlt}L9}<@zz<yXsL8=|@%Caa25CE(g3bDlXbO5DGR7p`VKD%r)^I|$gsmP$F<s3wT5RlV3*101g60$YQ+VDpQST;dt-OtdrL4%Z=tPQ6WLDU5>?$%;dCT4%j=o+Yz`Yl9?r~~%J`_%^@S3P1VJLaAD4Tt@UUeCE%RYHn)(n*m7%MQftobTDSpL&k0ivx9P*&>mPWmv-=XZkufmA27(Vozfi}Ba%A#CPE(;!@?t|vQ)$^K4s_~uoYpR>baUVYoj-v3S?nKHy?I&66~R85D+r$dn`4577sM69CkIaF7L@@WaAM{nn|1k0Z{Cn3Bgc36%j$Vf<C0|GKzXkP1~!1$T!N>Fw^T^`r01mUfyESeGkZ(I|Kd_m-Rg-Zf^!0|U}ss>d2vv0s<&xfj6!KVlCoF{f61#;0=ed<BcZ1XuWYufKkL1t$@um{ycYZY)Fi7`qGc;2bsI&p%mkv+_DN@fLepFqW%4<F6o!&(TpDfL~g!yq2%P*j2!6ba%H`&+9}VcSfGu&U*4*_><)H1kAQYh79Va`CYD=_|`IOcwLVdwT|ww;AO{G4IOh<Z+-fz1EgQ1%`^``?gGbh-=W&S#dPWac_FJQ`e*|4st21XbHH~CAtd2|IG24oG9|tI-K)wOn}(jtTk}@?8E*CT=~>~`NL;9h_!W0uNUKESLu&H9j_$1DMaa))x=|^&f|)L<C4&0u4)z|fxKa+nyb@y*+BGPY2pp|_EOQeiE_fL9XbD{HQZ-q@hETaI5|JV{pbs&Y?w&B9XnMsDPUxJba?pS&u}QjFm6GnE;cI;mksR=cM}ROkP9HH82fIxa1J~}KdnZYHtc}XNDoN6m*Ek6-gq21-&#2>L(EtylPCVPiJnFpgmH5w_;^W!rriI<u;`$I#%6!$qzUr*mEwm`TWN~{p@O2L=wyM9tF=U0yY(FYIB?0L0JVy%_5u-O`8^P213VG}i;2OG$cVEWEUP>LCaw!m{g&mGZ=HZV5in_}?A@;hPXrS~3J;HKA`wY~xsm0PQb6eDolI_4iX-?cmalMuj!ayqlVAazRZF?I@#cta0J+3fUQ0N#XBY-9H-P|<qgwY2cKYPtn_u&_gmUBvQT}HHD;DS!*_U|x3IEj|#T5gz*ejjMUvp_+5a7T_J|alu`BTfHZBY(iB?bO;9ZiPahQ^VrXO-HYe_VZB2!Os)F*&nxTNKTd-HL|Mj-PmgFAPogVwyMll#iGcNVzI~ohTp=ahx0o$2nXDWqiuh<mO_EXgc@a)xQfR9<887!!6)cedlFx;F4W&f}~PdkBXRsmwz~(SI#{_?*OU?0LRX`fEuzwY;KC@Rj98*BD4;b*~QM9WKFnT8FZ{0LRcg4g5N8r^u`5}>OvNa<xGljTg;}O^BjgvVRd@V?MY24b8uK$NL5led9)}!2LP`D**83fSMn^MYmWhHuCtXFACC1xxP=AQoqBc&6rLj}lHEAQ-nqKVeW@$YSgc;VPZtK>hMH5{))sXcR;t1C1Cm{)5``#^5Q{Oepb=1u>BCFGGE?VDl98{ol8C{Yp^8;ey(JzJxu$|Tjdr5^i0~S$V2~2#tYGteE2&*$BhxvqF0&xL49{~!8XCw)lsX($&v@k|p-`5G)9ja<p1F0zQiZFJ`ml5%$OODY{vok%1jy|#kNTg`6zyu1F`3eeN;6LWhl&b1^s9bZHyftm>d;-ZFFc-QiL+`+7JL@@@CfHoJ+M}v0;=*0K`Z&VvB5C51@6Bu3jSEI5f&g@Ms%C5{w}gx^s|sz;Ktkl`eQ~5-iOsjRXL-Y;;s2aVoDT*P5EM!g>3#cAT6W{7`wst$;=-qpG$iR<r592{OWeLYI<;`l(go~JUoo1n_EGb_VbYOm;G`=$b#jDFY}4wVg4tYW-x|Xe?O;V7>V`^ZC!t=v2Z&uglUVz`0^c39KBZuUjO=_EZX{Z5!-{*GLlBz%P(CWroFbh*R8~?uoHT05;p{Jp3>i|md@)U9etb}7GMnA2I8IW+|@~PL`8D#QFB}>)k}?u13os6VRU~O&x~ORqrkDx(gYotq(&MX4#KGWyaUUI%drh$ZFXllxzKw7J2Z5@043z@ElgMpi~W@sQDWfk3s(~9DB2DcLsbHFi7Stscznp@hZtm9y^b6?`Wr7P9DBbhX;?<uS=uhl+mP#=wJ?YZGMIM5iZv@3Tjevk1*`m5f|8;SR6zk3hMBn?X<b1|{w%Ts-Wo7sUO|mlw{9VjC9%l+S=pqDB}A2l8DlFxcuploi;G{87~~^lvuNUJ+2;I+7HkgSFX*r7>~SBCsg0Vn@?0i03gWD|)PI*bl#`bsUKtXUad6?ObRX}ApFKq$^4D?S(-3!!nni?W-(=k44}JNUs2vj^>^+!S(Vd-&eo$0i(%Z)A_k?W#gQp63a|$$_Un`!S3rbb(hoqzJlozo%>Gb#ffl}cYGQl1LabGE55NMI<#9MI0O1Xi_IOwE{-M_3ZTxD=d5FbN}e`|3QiEJQP@Tu=$CIv|f&&h~k`Z02L{etX?yB)6U9RAW>Ne}Uedz#&-ME1vZjphf{J|dQ-A!QcIeOBXNr|q?kvyyRxp$igEM}4*izRTLX4Fhk+1UlT#22UuaSkIujWzyuDTAns`R}Uqv%#W~RV#<(nLNM6ZK$_r3wFFvm%l2RUE%-a~i-zD|(U2l&ie$jj6*-o}hiXyXL*n??Wx=5z!iR)#FeolC7SA)I;1DR|A@edcv-F}nEh57#ey%PTi8aBtq2^Pf`IP*#*3s;s{qYKAE0t&?oBz##o?moNgp9KKhy&xm#|Q(`c@@k_4G7vYBtC^@<yZ96WVMLp?Isar<XA?*lH$wgs&Ym_;mpQF1kwD+|4U<?e_S5V*WQzbQ9wJHl^+Mo5>zo|UIA9x5#8dVyozPg82trn<9j5IKaWj&unS{QaZm~;?L6;Ah=Yi`nP$}KfKua57)ny=J8i__t|2YXiv_M)`8dkNVX(1`t6*@^ttszZWKc5t7H&81Y=jNYCNMA>gkp#vcnck}2q|Y*cj)6TWr07_!&KwHR$EDgT?h5xOXQy7(MQK4u9_Y~^|d<D#WM52;UY{-In(z?Ui!@6izNR*bEQXSc#{JLY}Y1`uRsKubKc=b^9}+u!11yrr&Bsdv>T~YV+3PG-SSlS#!76EiEI>vL{N)Lqq5A_jSB@FaRt~e>kVENQZvy$gxv;NKPI_t<5lMX47av)w-(aWLQpQ87;r$DP)sT^e1QIdlte-mn0s1TI26;vt-6hBkULU^W6=#I1ZUvnkxuo{LX-HYqG1%FFF{nr=OeOfEPEqz#nC8x)-gME<rSb}?4t#{D)J!lwqnz<v-1pC*Rc>@o-Kt;aa^UT&W;0<$TCuz2q12@>o6`6{pVwtHf}gGrRs;^Xo?k|@~CY+0Hew^AhYC2CmMa^Gj5ptT)KWXdqrh=H4{s4FmtE?QD3A6Vx;PLbPpYBaMMmZjr<SxNNWuFk#yylbnA>#E(*RD{tmF!qqeNe)}YC*T!Z~;kJ81@bi+r1PgaIYkb>+&9DFSqpWILu0DlP-kx7{Z?72M@rW2yGQ6@-P%EPNd3lpJM$ye1C!es`G#*{}g62zJ?u#d=(Q^zJ}{!A*B{%+CRiNNNjNsgQ2h5=mhy2XVq@Vs$iEOH9#+iY=~2~o+3E-JSI)C^Ul;V?ZaFryi&AJQgdHJ=));7!LuheF9&50;Qby;@aPF^y2{2s~jP&&_#hquYkcy<<+P!w)ni{rtfOsQG%lqy`W!tj0PZxtdB_8Wmbn3YzvktlZR?+y4|2)2Tvy)L-=CCR8Pn0oa+_p5IF*-}V<Q6#1q(**6VSWFH5kUZhShBkr5itLK3dQ8?mNKjY##NyCj`+R*0F<`*o>uEt*~)i#b|?VS{7W>)^J+jFbZ^Pt#1Dx~D5h+3wwW@|z%W3r1+g*#(b1&BJdI9yDzjkD4TC7$>(yQ|(bZHy9*;csdoLHf#ZepuV))EYDdDI-uj7;cJh?qcRZ7l>ySSzpuAD@Ia3IC*8=LO_uH%J4muRnEfcy>PvNWf3bH=-On()e2PKKOT%#wod+3xjZaZqMb5Bhq>(Mc!NmY`)YF!?$hJ@gX;?$pXMT*LXcOcM8SDS{1p%}?v4%Su&55@2b!Z!Hgd}SIa9{(an91APsYIxWA&!}_CZ~_qZ`b+@h?$0_@mlmqyN$c#|7<8Bb*pQ|K2=CFn1%u^_6O?nPcJLaW<F_EXKV=;|h9AjMRktZd&jxoqR`Y5?DOQ^`TR&d|lg|=5&n4*v5E8Ys#x`oJ0eZ*8xZngbzU2GHOfAvJBZ`caOKRxNTw!oW|SeeoCV_DmX5Sd|U`q$Gs5}nl2ek5i5mrM9M2pTI_RbWzv~xUoip#d5ZaSx5Y9obTAj;b0)|~vl%4~IDzK|)Wl9~oZZ4#dsdrl5V1IC2%;<WKvF7;8EM~x(K%zm>fGXLykpUU0dxObWuMs31W<LPfAoKboASn(A-{(JhHhq#Ft=5Acd`k}Eg@>aqFG2T14u@0*vRIMwQK<&g%H0p!fQ;Mln!Czl8RV5*fj6b{nNNk0K;ohJI1ji=s^Ad#!Ck60OLiJyTeO*N*wo#FGwAmmG@q}09?>_@P0*%_q8O9H|FBsj+6<x1*Q}OKW7sWBFx``ApBPsSDjp9{@k@@VgIWD*VOXn_156u7!-0@UAXR2@uZS*qCof5D)}t@IZbTxZ;Q1GN4m8+TFn-ab}U@>kyH%Gah{NtYz8ySR_akq=fq%1KYm!9*RKntqJlrdWM#mAl>AfU0pFuok5SSSx(yoBwk0SscmGZ;AV|0#^(1f~YH*U24C<N;J&LQJolv(CoZ4C#JL4x%D%B2eieO@$EfAXm1w;HI5~>;O*ZvjK4+J~K%x5k_Td1nC#Cr}P71P6e*i-xqQ$^KrwF`#Tc(sy^i)eP~{kQf{IY=&;w=~gt;#IZU2cu%pMxnvd;m~-4d<Xa47t`6&LQ|F);w;{@S%C{27)FxuYKv3xFxPvWSI#iZmnS1U*y-%7CpvC)72|~et`2-gNGxNSCDeY1RPk@W^YCGscarIDneOOr7nx79I-@OtpkIRIHnxjcD;u9?PW-SF-`Y(tYTS=@)SdYmN_P@^cF4fbEf^VrYD-y*t1lR(kK}=O$wvf{L}o|-a6G>!DdO3rXx?P6JSwFy#%ZaHIfHB>1*ApO@(@HBMJR5LPKg}5MP<w9ceJ>Fov`h#T1(?^Q2y)!kS3^QZ@_gxL8{l7y&s*r(YLZEQSif%hNmxrjp8aeAwmj#C9AQfVP&@IQZeK~3Iuu{D7{z#&-tw!yN}H`1sn8}LNiJpp=LT>Pf?^agOs~K2viJUi@j|uzuh?^B7y@7hD^Z!kg)e}C5JK+++H+fZ**{jD2Gr4)l8H$W`a%F6VM2KCmoE155qLKp3p#Tp{jTwOU;G0wDNQ3AM8hu>Y>~`I1_4CnjP2B%2=(l>3g_kQdo&eo5`=-b1ofK24C0bkQxg4UYJVK@meIiZZU2{nj;*WPYet>^rXldH{5YAn97bdWQ+z2uGHWosc;oyw)kccPq$oIslMoQf~k<aY6NfP4;s42<|z9Fc{up~Sy$Xs-FtE`m=p9QXmBd&mqy;t?;E!e4qF5&`yKh-miJib2`X;>M8Y8Sam&ym5UXM(Tm&#gv@V`#8Bd~TSIE>?v+ktfV6v%h%&z4>0Q2};_kWU#YBG7!Y&d}gZ$ZOW@Enm=!&^8T?b;{_7;1%AsY}DzLinQIbh}cRYG=plrXdCmtt)AovMqKP5l}Q%sz{7bimO&2P+3TEL0DRnqO%Y~s%%N9iNn3C%$3zw+zm)#{xf#hSCqiyfuALWUSKIjlOu~%Ck^D15ggJf?>h7@*QsXZ#YJJNvx+Yv_~K0EI6YP>fxwSc>JB+z7{I_PA<ZCQPM!$G#Bm<EAgQw$Fg*$qKsgr@TNI$hxJbVeNud~-OEOxn(wx9usdhX7dp4>9J@UAQ8U`I64+v$=qLRpZ!O3Gh-hmAYHPUv`s8Bf4sP)xLMYa;3py>EA4*GQS4Ic3A>xTOtl^wzF^b%|2ir5f6jb4HObgiWvs<xCZJd6AJ<&c%^edG3{K2N1%uaSH%JdG^yqZLWs8;;E8Ky|IUIbzct{h{<;e6RaKFEYUF)8pp7^RY<!-E0cLJ@(cNz;kjaW|ABE28V-Y?f{9swkUKsnqgI7dEp#gL(NHaFWlIKfY^E7aU0x`fOkV!(#4$&7fs(n9&$a}NLj`YuG`rXFf`7FYjsK<mP;9geEH_rCDEie8l@yz4efNPSt6v)9&mnvi<R~+RGKK`=kbow!)>@=-FEt@{aGBbO^+_w6-6BH;~aE%84WVFA)`pV=&`SsZz)6se)L;}07>G(2_fYK>lfXLhqcTAOOCW??pf?YaL>|D5`t7q6a|JqFq>@IKeF)pKAPxGF}lo0JAQjCG*o!r?ii>7(HxA-NcLuSdb?LM8QpUn+H-KZvR@J|;dZTui#hRhVOE(D%%I{K!VK8%9TOiR5nb&f>5;7lIH?Q~7~uiU(VLS+gm2}L3h|Rge0F@WGt#yJVGnssZ`*<YonesxG%f7LyI;8Jqte!8w?3YVBc9{bPZtUn>!WE2NEHrST6%Q>MHe7|nV1}9XUX>KVS)2zrB38(Qs&S51La3>Ue;}XFWnB|wV$m20=`6INP$cWvz6~}IWSZL%U1w<5sCVy4bBSvnwV@WL2!WtEdFQNi`7G<?C3blcp^n&GhWJ;AGS&QNNW!*OpuXBXiBrJ@73Ig<n^xEEp6TCYuSh|rX0uZ<Zb{)85FiR$XhX{RTFdc5+Lb*%U_n6pjKQbpNa08hrkF>3?45!@7-i286*S83aT2{{IE!uO<?yzTY^&7aO|sg1GkAv>&0+@8oX2?Ab@54AoSXcI4VvFm=jdli#Mrt#Pe&861D+uCF4!s-f@^8&IybxNmA0Q^9$&E3eI-~FsWz|bHF^;s{}sN?WIcyT2Z?sRRQuGM<!nmMQ>xnIlW?&ECzyz*oS9lObb4N+V(a9h$9_BT(b89*-<?T#HP5zVQI(#4MgZ<8rx-t{Y%(^qD5d?p{z9!?dgos^E;>vmd$>}={B@lLbH*;JxNlq4O8j1sO#a|=%+c9h>b?rs*3@;j0`QuDf1g(>@%}M&OkF`M3)K2QqN$&B!2$w0o6&S6{|Bh?@NNwvrIYgEw0aN4VHg<uW7!Z)>hgTRy!0aQwgmGByYhg%az8IFVPqy50~8W1Nen&K_;;2tBAZwu{mxPSI;mp7QvFKc~q8^3Mo+jjD*EXaqij{Lh2KnxyB}v>lM?z`OrAqrVazPx>0?E0jA)1BFnD}bIJkm$%!lrlQ08-N-?*QvPo+`*PTQYDgeRDoy2CuF6aD%%%eDK*}4q7ZC}?jI>)}aX$MZP-@Tt`C{Vt?0`5k=10-qE=%3+UgBIOvp#qw#SRX<FONOWooU7{Vyx+C|?(P0yVeK}=KVm#<l?c_f_=AmL&JDAi&$%auI)PP%1rO08OIy;;i0;iTQ>!5S|G)IVO6LLL0o(zNVJ>JHb2q!H{8eC?76F@@Yf(-HiWvucnRQ#6YntJv%60CP(?t#JQn_`CHI7V1Z0wQC=IrQTJJ%Y8xUahr!pSlsh}(BNGcq8%9&Pt!Os-Qi9LoU*#LLSOp`pt5K`0ek&%_;uAJO_pYm>*a-hv5*#03S23kncYL;%m*TTaiQB=x%I>xSUouPTTjfJK3mwF7%$;K_>7cxMbPOQZjD%q8d2=vlRsize-^BnX*Ug4*@N=bIgOl9lWiMavy66hTqM;Xs&=`cb3mkbor;36%~xXPMJi8SkSS%8k#vVv=&cj#3VYl8|)RWQ2RMc4K7;ph|fZ=B7w$^zJ~N>U9yBC=f#UGQOq$DE>Txky@Dm01<>>Q{Idhi_)|iL`YSRH6fZZ3^G%N;GEH$07ZBp#iKxrf{<&i5;!y>61-?x3p5}$2JjkO6l5GEk}AnaGXT`X2?B`ZJ4f;$=)$0Z1_g>k!~?IDQ8yORwsq#<vZ==sybNEMT`th8EO)~|Fbb-Ii9-SPlMTU46x=G6c9p&ss}|j<>gzTp!#dlsP>?PpseWSh5>Dt7M(Sgvbb|srjIgTWj8n?)mb_2sR6=1(*)Ja=jqs_1KlrO2s;^)KedtZ2S3V_@J_H<z=Njq<Wv7Q|K7axdUtj{vlgVXi5KR*aH<as`!r-GHTSp=2Q6`Sn!LcetaSFvz_M?ZPJ1IA~x>nz{RHLA%l}a>SA5&XwP&iivbJn8bQ=wK%<4qjK8Qf#onOk<)9A??MYXk@lPM;XkZXK7qNoS<wtbESs7@7~MU*C(QWIv=BSjF$SG;~zVn=m91rwSeDNZ=yz20B#pCJPWMZabZ+qv7?+{>mzPSDs}j1rdcUJb>~o{ElzED?cNQW|Yk=pT=J3Qk_lRJIvF4%!Ec?!^GeZRxDwfu6_6>7FdmoWm%bwMa8oIDOYU)p<DEO%bq}_7xG^_^`=9rKkIQ;cmRJO04IFvm(Jy5e92-~uyJD5TY$iELQ6=ZNYpY#FP47wwfgT~BfsG1i#8(|7#PgOC+i39E^xbs3h4``nDFk=8X%EFgi0b?Rq=5+@1v=j1qjWdoZX1Sh7P>$F>*MZsPdp;8(IBW)?v>b!q>VXs~q0IhT&NC9>&J|$agXKgaO4^F*KM_NxjKUe=aR9;0HFN)oW*Ajc0ku>7?GLh2MZ_Ty@nK+lAd$wwu7_#C9h+vBiOwmu(uvHf^U4$JRB^?11>hT(ge9Z<}dtpEvbyr-=%Y2mY=QfrbAPGC?a4jSljuz|QWdN5HVo8!v{#Xs4Vb{8y^!PsOG7T~_ZrXnWwGby`vs&ZYkjID9Q_JS~=q;lNuFnN=+X@>P}l`?;S;DZ7ZaJ)AS;Ol7phF&NInSEapJf+`$iWSV1V7#$ri(ok-FwWd4VEFO!iu&{@pcUx=6A18|d77u<#(WbK?9uEtJ#RH)mg~h`D4Eyf7xccVWGt_76o`K^FuwYq~kLoIVNY(CrS00^3f)5#*a-K~DCC7$iGaYs4QslV7Zb;|*12_QAp4D>=)T8G0uBA=;U#xb)O0N9WAai-fYGMp|g4LUQRCU9IbRY#E!y4;h<}Cbch*cmOf5Y|j`C6eouj`sG!U(yh&$?efG94Y$lM#_QE6H<2gh8zk)Ec%g6byJTc&U`4k5wj<;Vk^hvy)*{lsonBRJ!bj|9(G}PuX2jNkthYH9y8EDdk;3x@<EsSSG$W)&1<RVO;et36yoz)>-Fg={mI2p-b6cLL$b7-0kt%<({x7_46ZL2~IK)X<!2k*sp*hFJcQv3vB|+!3A+Zm7li(lJtNC3M4_2rif=H32d7vU?}zDV)<3X9Aeu(C=*z{RJN{3EN%QyT5Sk*HR{L4dlsbnZty@l7tnWfu;$~jY1r@xoZ|UG@dRf9!sA?~1q+wYSWxjF`PFD!V^mSGkus%nQix?@+i`VbX;96BLBf8VU8q8?vlYiE+&cK6NV?m|atC*`%2aU`tI<4o6Au>fN0+@EoqCW`GZkl3zLMv|ZaO9OPy8ppg2P_s>*qkwIf5@y^sWx<fHw^&<ycjT2Y&ECc_AXOicAfH^?E_Te5cF**pdk&%*H<*QZKP(3@}kW7#g5WFm$G<Wm74gBeW@`BBgUaL>2#m@~4uI6>n{0<D3!s5MiA0BZ@Z4*487o86tY5|B$o|Jr+*5o^btOnzX48q&2$Qo9W=w)R63q;^NE;`QluAKdbq(^fqI&Fw4E%xzg6>QN0$S<E{>aa~)0dxax^KcmV7Z%Hq%I?kYI-YB;fkAOu+!Q!LAZ6PL;0EIvjSOCMySsw65*=5x()4bgx!G8hy2uO&?ICX#~GW6oI=FWSgt{;~`k{^fpM*M@C2k!Ig&rjF{(_Ehsi1_C72TBrK4anew!RWsc*+3-f)_(&C4081D^080r_K!XKTc8EwdA|X`?o@_L=wuT2Z51Xp_bWfLExuCqZVoK?xyR@<|XHUp2IiPBdC@3ccQx&2?omi-Z*x4-t06~xdqd)*4AQTD2;b1HhiLx}&L_aj*h!jgrMZ`!QCX5jkL^2X#fEffB5P<;!8f^nDu?puJ?8rm|m~%*#L%l8jIy!9CnFxK>HHaQAO@uZ2jcmlpf2aU-5wj+t9<@=Cnu!@0uqlET(Iv^^jz;1xvn2)L&0K0-0k&*7*7{TUu8`9HCCMvKW+O54*A**q>JQ&+Q*Rq7Q<$Epn-zP>*h<v0XK)N~*CyY^()NDrG%_C~5F}Gg^`jq;9x{!6YD38JS3<D%q$65qR&K$i>*H8>#Yi@nqNWV^S|jYl(U1**B|AM@3aq54W4r%`H2O*aQOwl^M5N870<LAX%`C-(baIQg1h#wOG|qBU%nH^d+M)+=SCtf`-Eoq^E)(oR_(1w%v^K&`jP=Zo1oBCYu|}9?(uP<3HERciVFrr39p@yV$eX8TRULvx+!{IhAjNU##PSuMJTgOpXVm#@q3XmZQ`UoZVvIGMZ^%n!PzzNfg_sx`aH}9|hevYJD+6u~XLL`vs6K|=aSyOZs1<=u%1|0A2H5?U3Koj7_bbXQ;4NX~BUOR-bnxfEJ-I|@Wg6=~)Pv4*`6C9*+86egam}y?Luu{r29iyQXfA?TX&5Jsx3sR&1%j71hfFiAF~u<^unyWlr@&c#i5ekFI_Mfh?aFn%7rG#+iPZN*2Hl<zyvl`WSLLrAW;KKSG8Lb5Sr<?wY{TvWk=YEai*mUS282Y*wz>vi2QlvD(Cbd(NZYBx6t7>YEgq9+gjL$h626V)*#6VgS>5Abe)Q*DURTmCWF#|Y6+jvgo<CN#3lLTuywsypEpVTTq>w83ts}pqK;D}PgJ%YtOf~@H%yeycq;|2eTn=J&w!OHMWT!<1kkSw3C@q&iVjlvA|5x1)!jk!VX<kuVj?$u2jUH#2_@!&b?p<SJJEV(T@J^9J&lVsQO?L7#lb4QQSL_xTY|A!2hEz>v|C%C~QH-8o*uNfhBkWGoAiK=pnl}{dEqCON|0K0O2pNl>h@(X^&IDDbB)2QpetLln!X%QXfyLN9)50uAVcteosHpfR;=JSkJg3xl*hU7J+}(fw98N3f`Vwfuf{Z`DCg9Ik6wo((%XY0xMUdHL=%z(mGP7Las}HJCGNL_9o>Qg(K<l&(s<TVTLsCW6DDk;LhEuU}EeY|9Be)x5cwpQkyD`s11`~?bA%Q6_E5Vl7GV{ZK>&B!J4#B_A7WZuY9Q_REsv|{cORjcIuQ1?-=_mCC;5REuZ*ZA){*k$kiRWvRLbs_*$RU$YgOE|zhGQt&`1zjc+eE^qeZ|Kl7P&a50U*V8oZGUR)lBqz_(pEo%e{dDL^hT-3TBBlQb@7CwrHJhgKLh-N}<<!_N3CX6#`N;>8?Jyt42w~8$Zq#&>;V$nJ+?2?V|xgc^@%7c_E|K_2Iu+SJ&Gf_t|(<oeT8p6mG<~wIcL{mXvf58bJO)<%t)${^n_`y%gxoing#sY^~~rR+uc9qdQcAFJd$Fr8C7f19u9$guqtB=I0F#cuC$myxBwUb3ub=HeI<O)TJ0n+~LRb4&^!mN~DmeQhiJo@0gZjHa66}s&OsWo`s4gGzJ$9c`-5Od`@7iPd9xRzDgcd!SD|Oo#KfzIh)EuNUe4{fnIldB+$r3u#1qVG`>pj0f%0VrtoX6M4nszENVl_<Q$8csC+Jkd0QJx$&XMQb8#W`;m%4LypZ>ho0?h6{c?l1KOtE+&c6D&jVJ)|t%D`G*^kJ*Pg<;*P68yL$P+UTtFvOX8D?=P)Y4O^1kpU>V#ixwTf*?rDz&$d2@mJwunQ}W_E@V~it7f~k;3>^uGsJO3r2UbKkAkAF^3XCC(sCs&2XT-yyW6h0uNSA3gDC&gu-Cf+f1P&do;5-yFxV-jJzti^7-p_tVXB{*N5AooPnb`FWgr-pl?vgeiNny3S~S3?#W%CoPDRg8D%`m|4A%n#Xf_zS<a81n6dnmGV(sO-2%~@hUm*lpS``|Gv2M+dQg}pisc{LV*ZEjBMDrwS~bzZ3k4CvBnaQb4?jxVlId_#lX96~NpercoaPDjlX8Vah4C;-K(Y@oX)N__S3jH)G!rV&r+5eYO|EnBZ2?O079dEJ`*k>fYybf9XQZQ;S|+W2R!96Q^qGhr0b3x|NNqvbx}MlGTc6vhIuEJ3jU~VZy_D?HtNcs=L#<*1Fq@1#G3hasnsY`Y;l~Yf%7~4l5jOcHC0an1!cjy@hF(D%t`t1XU<#j9A3-*e7W^A6LKpJ!7Y`*;)P(Zc;sh2-{dmQUQdxqe3S10SiZEFUU?&wp_>_VQvBb~qoCl<@u(74OXwa64Ux}Ylq@VIl2)xv0gI?bCxl&rJ`Q`aOeZ<;~Aq}qk*a2{2>G#FD;zSwPkK5wcZI`PBYf6I<PH442I;gV3^_roUs~*kcn3WJ`fDu1TXOs`T8w##}Z=6(K-O0kAk3ET8S1>A>N=!*|0r6`%P5&B5IUlw(A8Ibh5kXWKNW>?Bv#zT$-NmK9D{(w#4rvou0cF4X$bck0Swc0W1?|b!GWv5Sea=NB2DV)N18)Bw*Fs1GTTO4$Uc|TU5Nx4FBiQQF{vYa@3_8f)x2N^mTcb+)X^qs^-}bh6#v5Cx6l@g<fbxz2V51Dmd<bZs{Q&bJ#A!;z@v6|31LYf+LYfs^b_Mx`nyp?fw0JK3pF#?bHb`_V*_IIxaw=X)VuMNeGekdUjJ%c|_IA{aA%rvUbehBVy15d5n<1G`&^^x#o7<<M>Sv(Km!`uz)u|Q-9R^r0R^jImoa2sLtn!jE-wMWWtI}8?_-X9Mc6)oNTZ~?Y<S!$s$+8+L=8L2nmL01+d}?~GLZD=2$j$S{m2Or|a}w1|b%c(WfIdg=TjZ``Driv$yyPD(6|}k~XDSYv$AQ6_yO>a#r;uzUqk;?Fz3F2LZxsg6H36Dxy1;Ol6=$;|ax~QFdR_-$bq)apu><0{*QQs8B${s$nWTM0H$+#I_rC2xN-o=Aj)O;p^QC9B&_T{`SET}VRA*tHlHJlGaYiP6bq{TigE0yWv$zKtwl$1k`v?v;AWIH(_9>DW3FqWdD-kug%<FL=uNUYAYB{c8#2{gY3`alZ$*?8!U+<kqm}4$P|1{_>v3_+Fc11?Lfg5j8aPHKwXc4Wjw1MbA0++nCDw@=E)_Q(939VHOH<7*}j9TYLxHkseQ!8JgC(qL{Tz<g=V;w*V1J<~R3-g_oMt9{yU;+@QiHcH``Zt%*kS^Hf--&(LoIgXQ)t_@GUWHPv@0hD`LL7}!#RcXQU4<&lx2%I)(FHC=9h3UT!vM$IU3v0y!7V(XC7<`q9iAyI4M6~mlvE%!hA9#3a<vLAoNEd@OCbd2i>dh>ssa=g0vCtkLO};b?<kaz;4oSKcCZz8J5j(rq+P+d6x=HmaF>}cpGpB7vugOaWmHf*;_C{ozeU}=iupCe0FZ1XLE$RA5+j!(><jBE8iX3wGVyUh-AHyWe7_nDWtN+Xf{|Es?Tr&|Duqg!wwHxsY>~_`u}BGFTr+cfu8?wEbx8vp_Cm9XL>;dbq<!}5Xw|nW-xz^>6V?6DOL&>w)2H#Q*D)Oc;gUl|2N0(dks9nPu)<PD=tl8#qk*PPlLdC<(4L)k=`|22E><y)^ioRN)_^jyt557@LX+3&P>%z44`0{!X1k~s0@7Y7JIU|sn|SQRp~MP!8M?=uZ4ADFQ6w*5nPU@l!+Dfq0IQO~MS6058c)!bO(lyI9`t@z|FN#Oo3yb_H~@Sz=3u$~BTe?11F?_0u?bmh25`;mGLdc$fYB0#qg+E-L2#KG$b@=-ur1%FJ07B@Nf$al<jM;YL47U_T&=^0&Ke$DidDJpOtEY#(QG=LL>Cy8@IQcmG{295OrKh7Sn~#F>LjPl@1zt!eQcr#`3gaSWXAC}o8hM5+AH<dO=id|3v$ASLLAHG7+GYYUJd9x+OR)pPU#=_C6;Phdb*QSS$MBy7)Q^;(sgds&2*3V1BC9OZ6V7|<5%`S54rQ(`9UlKFrC&<mCd>mTr?}2uB@Ra6a@RAxZZ-G;?hF2+`LwhXb)6pvx$}#<0DJ!dTyFBC}*e)1&N<HLEr46nk-0Ubaip99DfK1?W<jUpAU0DQGM8@cXonn^K@=09m>ZQZk1P^MA~2gnM;gK60DrVr$e>0aFd>C(ACf4eN_RcC};`RE8lW>@ai$3O|z#wH#pGBrjDB{Xdj+5yxw+!j!y&434=D36Uo;oEjGD=JW{ZLqFQ6+DypY$H_6Hm3I?T&Oa^C;)CLy0gH=noqE5$N!z9uFyoQ`^&#2A54t$xI%%{tVjFAV7$!<f?si=z^kBQ%Z<WJjI_#T0?NfRoO@>gU;c8>ROiX_Zj<lK6Q>0R-Fho*!nuQ!`?nh!`b`hg0y`Fb}pjQ#xEh^BbkzJ77lGITv&TmklxD9eCCheG}&8xmRh6;QGsx8AK0&10}&-M)}**6K%&!B-rP>WeZt>H`_YPaGP;uTQ`n`$=7FA5HU-R9P;v+=u3nf-qOg8FuE=>^xHov2`g0{=-wNeMSJt;cxR6($J8=yJANY?=sCCf9R8*(nH->{ENO+arIe_w+9YA8YWfL4G)y?mN#KE;62?v79n?Yvi;USvcSV63S`+q$Mr9$F3(<jrInGCZ)U*Co6=|B;D#ze(!M3f1IU%JB3vO6X7bFG>os>Iawz)SkF`HQba8}hsFe(#Sb^F3pI#xKIGG2f-*Gky2lVr2mv(Dq4JpRTHd)vNpa9(?-h6%yQl5SjgyZ4-kll<(4)dTo?A%~ng5>t9eN6mL@moO@382_kP+Y4K6Z>~06?h?91)Y``bC53ula87LJQ5S?9<JU8V?`JUC}ggSmeZWYaiQ33s4wAHpj=F-<?`c^b!0W<SnQm0g-$lsE=J%T5|FAne1ZZ|QF>r!SuZ?CmvA+Nymbb3*xF<x(wri|`U%`dyU|c#Y;8Nzvn*WWu&s?v-Qj}1FUgDro*zpnV~}qJ@e}uz&9^eb!VVzB6GywX#10q-*JQiY1<S%^!+p4IdJ?Qa33_Or7wg13N@e@m(lxs~YYz7hGB9#6_jKsbGml4))OV$FhmaF?m|$6evt+OqXu@`a)taU7#+WX_&_kRl#Sf)+-l+jgwDHRnIp%T9gKg19k?bcb=v!<2UR{2}B1W>KdXoC6tdR4t(zwM*^pm*s9spqOnRs{>2}GCUI1IJ#`ORD^(M0{&dD}+A&=%QtlJ>RchC`qOA>psO*-;|mLYDi$s%+`8Zk<tC-<+1?uVi``ZhidNKaf>4gKWnD!17}wRW}-NJz^LX?ab{`Jvl@4AGvbg2Y62W4{np-EOf7j%pmDW`!J~ZfY1cz)IeF8Vo^gH5P*yC++f#F3h?(QD`Xvh&O<|g{NNS6pX#hQ0~Exc$@aoX>C$=$IK{DJ?F&GdB)wFeMlyR7uuwZ9c`#bh*NREF!Ch@@E*lxJO^|qRzR4VmABSeBL}7=~%*2B9c$<Z22IpJUE-WL2piSW1xCK(&f1@P`ee;M8K8FaRX$C<T8@%c~w@8|)&qBSg7Ws)MCh^s6^8cGHE?*bI8Z?myhyYK)MC1btpxh>X>E~oggDK$*CgOGiRfDUG;l4y^{$g!OE)0&X!#Gz6-xEw*4l?Rn-;c*}8u>&c#^zfaV!*jY@lDlKXzpM(a-NV8X*s?)b5mM(E1`}s!1y9z5l%fS0vGCs<&MsmmR8RMZ&|Z+c3n#K?20G|nP)R{Y5t802p%a`iMsQy>U~I+39)9G)MSMNW*+mhx}^w5oOMuRTGY9_nSR;jFmIzwS6V=p=*8feb7@YS?eA_q&K?lE=ccmjO5|KpJidOs&`*KeMVquE6B3ZiFLUB+x_@`hp@6JFuurzx9G6+Udv?`9Z~AswX5ZH1WCPIg^230!OFChQn!kowM|^Gnl3+@Z7G{^LkQa-Pu>+@SK<`Mex)TWF6EPpU>e@_%Yf{vtRfh+F;VD~-t3X&(0G4ui)Lh|Ad=0=loE~@MpyuaX71Rww$%fyYtYm;VNNpKLk0B0%F%v4u)^)s1#<aA~gUHF%UJCAv<?9weLk|oD-Y)ZkFc<R7nzG2|s2Fay!q{!%cIv(;r4M&f^xquz*T|AdliDSJ8pEi9p7G=&pD?vYtb%&wIe(aBx)dm$F1>LFf=HZ8!#r+isTtvRWLzn>tC5szenWPh=JCd_2*mPH-!U8t=XlKM8|~~nCg4-(+lci8ttWzMnW3I7^F&w``)OfqVK@59ttO+flSx`cVBPUbkFZ@~cHr#C21`B1r*_`8UHZ@#G0=X0yJ}e`Sv}mRx3%K~cJpj8K3%tt=z(D+QqrcA049Ykh0EswbD>wFaar_5nOM5u4Iqye<}e&da4UP97NDZq;oexRrlKCTD-RJUi|dLtWjz*dE?iC}IU1)5L^(Q9hDO+h|9R5eXfUNix5!2#MPmcWBb~qw4UnEYG||@y2qH(Og!{CC<c;PKtOd9}sv;RasV4aj0|rx(3-v94I<qP;Mvo&DrPY1*6N#1*t1Dx0ai@9A-iCVQZD4XpNuj8M>hYII%)wTXeC%SYi#BkvLoh&f9a7Sdq$U%tktQpsv}aft>~f1O+qL5H8Q?im)7Kl=gdb%|BAu}ZCv3RQD^u8wdVl1-(15Bn^Z`Cl!!xBk2{)~^WO2j-ulHv<xLYe4d}$Q*-TCaFZrY;4D4Ug$aXWtyw#^4Dqk4PfA=UXvbuy@vhfa~G<4?%8{ngOah1c+_CFF)}h!Q_v?SP_MFX8>_!G7sV{9ZW+j5+2pBaw!Y_LeRR&=^le!deLcfAa;%3&rGp7stEczax%i7indd?rz3$-c`a~ySoE-^lOd%;TvX$^NOXJoLu2yb?+)PQ_}G7`r-km%OIu|$Gf`<W=eBkPpW{%q#xiL43|7(##=BrRHyz<n4l>W!t_y=Sky=p+xKVWvL6xaJjWf^ZeoJJSwz+pMq~vDei#z3oY3;hX*^hfj-~O)IGR3M=&S(E<gr6z3d2ONLy8K>z-iEo>vg3b6aw%2n+vrAUX;Nob0f?1;K@cl1GDuCk(6E6Z|s7mPOqDR#$p%a{|aNNut4;`8|mB6Zr5k|2PD9`RRVzHpC-La(LTw*J-<!oPu(540z&!a`$%dzx7U9lQr=@|5RNe>f`mV#5GHPkUe$Lb1Swdv?F3*r|7)13P0rX1rvA&Go0fP7+b&?$`0~dQ&Bw#+onHpNFsUuQtF<X1)C#X#SdeM0Cdd^mSqW^viFk<N!bkBD;}PE&sJvm$$T<<7ouwlBz#`dbo9U+zl8tTH9%=zGR%E9y>EMx4wiI#@!yi6JR;C$PPR-}|$EhiDVp+V8^)9jh&y$Pel!VW`$HNx(&ipm7TA>-|JrATgVoq5IHsF$yaDjATy2Gv5=!u8?)+2#l@LXWWC;E8|fj2-o(102LP_zkPSVbSFoXp}D=g!}{)p>CcyG!H9Wv?DIR*24pud`BEtUZV24_!WHHq>^l3ntBbo+K2}AbA}+hU#%@TrE!Jp005#A+G-46A(?lh8jUDcpM*#Qe>>UrI$O<r~6JAJZT}u>LA`Qo!vK4?i=EzoRLgu!L;Fuw8J-m!+}uRcxW-!@RC*<Y4vX}b1M+q*A;B+34EL=4S>NIP<YtV3DZPXm9-0ue4H?Cmy)xm9Ry_mb6s4#+n!=oAXfs@KT)^FC6HEsG6uCp;H&3jdfSAm195CnR_Xn|ipXZcPBr2;!K^qJHjJ}pL}Fp}^Ps-6^gTnJ(y@#2v&{+7d{X6ViiRauJPV&v$2;6pX8qMBUl*>NLMBFPlm_28JVPnj8}zM2*^mlYiAnbsNI(%QLto`STr^+{tSC6k(KF<&x{IEqj7I=nefcLA;%VIqaJ<8D0N4_qgmWF+rh0zR2A>jSnf)+@K1^1Q^Yv(C?1Go94QKgL+EsOtsVVu1E`q;y7Q71<b~Bbmv~D7+&m-klG0iQbI(|O%&7=SV8r8%YULCxp^LK=NZXx2x5bs|VAEY57_f<`Z`MT0Dc5A(Gr4F1wbIFKz>jWW-17YT#(e$@Xf5Zm2U7)<Cl%O8eGrHa2pP(%g^C_W^jZ$5b9t~_{DSQDCnKw=gPFVZs<09C)?@gd-bO}3rYJMtaf8}8u<I2LR1agmG8eIJzpc&_)hL$_@yDH)ihjRP5%a~Slk@f~d%#+XiexK(SbK``^9Y09~BqGY=9*#vjcqR}Q1#r!F6qR9PzwpnH5`BoLj=kVBDdKbD`R>pZwj7a$^n<xbehV4UR#s)E{v#JS6iDg`%H9YVg2oQbrUOGrBv=lqyQ}OEX$8WzC_4neEyF{?1-%2K%d?XvN6MQCM@|Jyzy$&ZsnOwnf-?4S#Fdu_hd5Dz&`w>U{<#GTqCxKBajK;V894da%V0O64FNO?f>doooM)t&lAn>Jtw5L32dX`#5j4Qzb9>>ijS!$q3KcprNX`xN7EXx<FX~gIHxd94(^rRTxii|+`)vw@;;NKiv%NV9n|w*FI<pXWxC!k6K^6=y0tV4q0C%&Ar7d|vSc;zDClnp6H4-i^OG~H;YqmB+P8T`#^|~m!vnM>r>hZ%SvbJ!x_vN~sUGm}1N~>PVK-AFUUTt|aE&hMkai<hpj-R(en=~+r>;?Q{pykNzm4?Lm{2!@G6W%<l+;Qy)fa(K(=&CDaJA79`*x&yFL+EL>MYcnV2FswCuy^y{peH8iOhO@leAD~Z4yF!Kt;KfIC~?6xQ|l2$jU)I9M}e5|u2$i$tOGGGRsygO5{-FQNGAAZ((p=|F)mj>f3N-ynC`uVCFh{+7>5SdgbeX?l$ubrZ&^Y|1YWN{0)RS6zm1+}N~$0oje5yOdHbdiiW=|P809T!F~kxo9m~s_E!{S1U1nU4^M#uO7IC$omSQSph&+=_j087LGNoD{Y!wanHiiL&a1VTQZ|z<t0~A~5nm(w(JM<tUC0>?Giwx=3LTWH}lH<%;YZgC)XtGdTDFV`PrTXN>vBeKE)l_uMYc~04844Y2L5(fGi%3tKfa`FGx3$2#t^I^wU=@B#X=K`^a%NEo5oy35EjPiKEB@K|9T7MCng>zR9YMwB?VfoTMUY>SOmL7>U6SBESNqjJzNIW?MLg8^E%;06+0dZa!<I~3ro?Cn1H+v{vMk3=E|3dVv$5>j&LVjMcIHy%Kc{6`yDlYw#gBE)W;r-G!og#y{&%8UJaoj8N%wWK#Y1I_D)&g_@eXHoDV#aX9dI+UDKc&8DcyY<ylQZ8!7WE$IA2>Ms*OMEWP}(Prxh4Rtt>V2zuH}e3~3`pfie*K!0GkCg`=S0*l~P$V|Rft5@Tp3d86RoGZnD@Bm`R*<fwwSQDHXNMdO%(2n#Ve3kjSN&)<fL3WUJnJ{FPiUEp-1U6vZR4qNmBSOyyfZrR<42-@9XcxM$YogGR?O>|lN5$Qa>oRg(M6SEK(ZLIoduT7}#SIFS3f}a)>O6nTw;AU#W;UxOyA+U6KR`S7{6x)`XMDAc(OYO|@hO{}E;SZ24Nz-I2LCq)zFJ4{D<~Hs({9dsLttO^P!}Fdj3gIoMt9q)1LzS5zU?1U+E>5yK1Q_W(MSr5xcq370NknI1fQ7F=DRs$r5H-)t5(gTGBI#Mo-r>MzqBSZ!?r%Ig2??V*y!|twddi?jMFSQWjTVH_bb2(&^L9<%Sm{D<pbyYz6#jXmNc96UG)I%IG##13P%2d+u$j=^Go}M<qIfmj)lrCj(`&;06Tl@y>W_L5*zZ{Nu90pWajlSD3&y;Z4FKkr15>Vv{JRC=anigMiXDZ_cA4y?(_RpCOM#wB<I%D4<L+d9@}R-<bRIaKs#!-i;^rOM^sDI_5y=|GDL3=OEy!Av?@!R*lbw%EIgl07Mlt6yfMIut&wRU-R3T@aL}ltsUBFz4mE~i&+DVYlVkGWet6YUxMs6o?1u9wj)?uQIxw3RJQ>#?YzZa75?aU2e{?L~mg%9}^mZ{Twp(qkc1H^D9=?H+|UVsQ{7W6M9u9<{pv8+T)NWBxm!!H|hbJJg2paSHV4b4*cu8#puOt0QQGh9rO0b}3SHRyg78EnJkfFowZ_~zQ^Fy0B3<t#Cc$`4v0AmHKga+mXvkkuC7fLCI{5;li4>dq!Vo5Gn&Aa@bz`LoS|zi>sO41Ww_zBrJ3jX5D<6e3URGG|m}Q2Z3l+ir{H8unV}TG6&ogH%K&kS(Ohf$9-P=Ybs6@Y}pmE9l-E#8$;yC(m?b-$P*qr(yq;Dq<;eS$}2P24P#(O=sH(hy*^jgNlGLUuh)KLF_B+WTt;$*xwo@8kKmFD`SApqG_?u3>t`)sgb6ST;FIa;g|+UClhBgJf|T(f}O3-X*r|&EZDBDv65baGuvoeDv>esLL23zqwbC1M6|Ae!!INdRzZHO=C!L<+uK^Dh*%s67=;l@PHa@gX*j@X1A%AR?o5G0{=hsG+6tU04L)~`8M}bK-%FkLZZ0fQtRRzU5w}<^&vElIQT#rsJ5cXvuM6ErgUBA1xUTIG_=#a{%Y5zk@p!!C7VOe*+RmUb$;csQ@m2~2UhkJH1EVSK)*2UL0k)Ihy5M{v`Z?J3^^SQOC|ZFEJOgT(VNI>i0K~xxLF#`qn#(1TXz2_vQaMp(weYASZYGi{xhH*1YiSrT)Vj!&hKP)Z>Z%vHf?AdLQ7#Mk!%`%R0xH1e-YT%S>-?~(c(bZV$rdJl^t-e4lED<2bz9P<s@HM)LG(XgQ4XXkCmHpF`0(jy{{*J`)lIeR)Rkc{0fVZ^e>SZZ4~K-O@UDSsZW_n%8V5w#s7B-LWC~>E+p0+>=DC_e-_F+5`2~^v7VU48beVTug={nj%r@R>pLYeSGeq+DXdG#0H<PybaJ8aUoB0%cKN*V`xzJEr_;o<=Qf;}zIUlQV47lY{EWj}eu{$XJpZWAXb*3%8ZxQ<`LNa+boD(g0%HJL4^8SX}T;6}C)%glw6D7G2K}f_3q8gsuLBxo9QZyI{FPZZCWriGqdNp_|cvjvPAvEO$^EsA6+A6qd!;i!QBQY(3m+A`nGWgo+UT0$TM@jaFgRLe&bPLTY!vgdsF{bZRku3QxvnQi1<3P1PD^M2Q;H>GqRenDlak>R1;cNRP{3w$z`yW_?jfyYB4)s-Wp6d|?j$;ZF6NOadZ8$uKHdWS%YBlf>Lxg8ii`6)|J8z8I1`1wD_o)FZ;8a+X!%-op^ztE~0=UV^t>8(*;t%GP->Ep1=VmY);~AA0;KD09+f`xH^AEEgPG=tEoKiYRU{Eqg7_kR>^G}=_)GI_d#fWjkWu!)X1bxq2yb@;T%q8}CZSQW_8GiD5ALIc`KJnR3q8Xq@Oz!3%l#)VfNQ4q!ObT=8<7)lYb5wZGw|!-ABqhD4sk+S969F|aUAj1QN~zQ^CU;h)gQysRX#s`P1S<w}Ky;C?LF3{esS}lR2y>ycsr9z`Ku{~_beAV2A=P|i!*GS1+_8dYq4XhPkPOX-tc**EaKn?xirnp)q<w?XqF8EMa9sQCw6^H?I!}R~Dp~|Gr!e86wz<$TLhsqe>o0K3k3QoDY+X<QERs8j3le8AqM@W|QBtrda!rc3b4F2s>(#!<hwQNLFcE>Zg!^7SMDQx=?4U+Igj`_fXmZpdVa|@7yc<~4qpwuoF3@aBAU$EGoSXlqo)#(vH-e6?Uk2VntB6DNUEt>eO52;do0QH#c$x<SPzUq%B++KCGd{fqO`!P^HgS=_KsRe0LgFaKS4&-bnoBcQC#)o%6_>>LCvmvPMolahY<Fy;6z;OiV;^_%frB4?<$_Y4#|4Y9bxv|Y?7k`rAKjY$ccE~Do4C{<dw}7lqwoFVy>%4t(!kbX-C;11nQ<STH#HpV<s4ZmCJ##a<KfB$E=96{j-Ca&u?DyQh)HIEoTVIH@se{j2f_S6RTD<xH5qyZ4{==(g@HaPL!h2G@9vP%4)Pih!B!qX^wj_zim}NiY~ooSX?q^_Kf?kT+2o61KhpzPm^GNkynYPM!i|Boi;#boY`0MJwu+<Ie!XcOwPd~SKGZRcy-fCLy{gL->-8mH`jg_ESBd<EyF$-p6`UFuR13+Fh$1%KYoX1#jGWJTk-^Oqi@=FQD$iF_5g4Wy8wqGOqP7U`{Q@fq@eD(1Y37O#9fAkUjf45r-bPo6aL?Vnl=G=DCj199UHx%FuaGGyxsNQcldWrnz-3xn2<94eTBoq|p#o8UgV9s4M@@9O2mrgv+_eHs1cY@m(t3{;<OESvmgeD*H@MFbt1i?H>x}OcaJ5e>rmP`kRsrAu&L3XuMqY3!xpbbu%!~PK?c-W>suK*<YnaPqFrMg`_39C?=J`nUGLvT3L)!2q7uB#Rh1)<)@F#w%NXQj#L<x(SkbYb0_^<{@TZJzk?^Qfo&NpY!$QDVkN43m4x?;`MfJspnVdl?MJKSd2zz(#Z_*=rQ#LB3^yN>|xyJSu#xk;`>@8vG2i-hW&o}1~mm<Q)eHHJ7#z*<TsBy_HYo$=ENG+Q>iUHXs*g}__Da2qcXWa9pOLwq(0c2t|Lc9cYzRxOq=62;N<n{n2-VvBgg^+WOmWiNH@8+^^PIX=v3%2-RmmE^d9IzqLOAEPwhdKD-+=#R(6M7LtZ%Vg`JP}sd4%I3<xiKW51IlI;pRJtE?Mq_KpE9O?Fdh6e+kxcb<Ibex1R%=2nvfHJ+j-hq%wwLg#RN*;qHl;l_V<sC}K{JuG78kF|>%p-96UM9yNXU%a%(EtSy;w=P)UpM1DHpqi!0G_6e^6IBI|8d=or{ONx;`ZV(Fa|)ZX19K8B$e^a|yZQQWTEY<}p1XEx5RRM0Ng>q=MHTP{pNVhR(i4{!DS$`L&)Rc<IPjI0Z8_S7U@4;!(;||E6X-CWi%ywARznp7f+1-B2<F^|0sfJ}%fKrm$+3MHT}U#C2nMAO=fdqkOa@`KHfxl>qYG#faD+B&x^#^cdG0?EU!$6w3WApeRm{TGV5K7m}ls$tfh);)rCS3w2;gVQ&t6xyt1eGilHJNXW)@Qw3Yb%bCehSr1yW^I(DhGT`?ue&r*!i3nqPVVG!c#OcH`>OCxj<fZ+6d5lPmnt9@wG+MK?z`{Mekm=Udo*y<rlM_WvG5e=|C9SV@2==F7inDjkYyjs7-o>iAny6YWMtdP+e+G(bJ!bYN!+N3~m$!pO*6!|%$U{Sm*ip@1sPcn)G#iB$U5)Bir7)t~t@;;3j<Lf-8@f2_r_Sww54hFRLb5tOSlmcL)~wX*u}ItpEv+S~b*_m3Yeg)7;dy)^pOen9LS?zN^IMgYM#?Z>%KS$Id%A<>n)TOL5Pv0l3G4zo&nT-e`M`7P+ti=AH)We%1_%{#g0^==?Mfk<$Rug+catW$L~I;2hz1KbL+9iIsS?gWRjl@jv%WK_qZ9RmPUiQ9jn}ikMjH7NpDz+_0X#aHd=vP1l2#uqP$_7b>l8$h_H)JjSK6oqQn;CS<8X5cK%5A$1dpIvQe(*B#?|qxbM%Cw9_|%>)n(DaE`lR~*_FU8AmV4_CxL5S0;t8MMtpd6eX2GVsM8So&5DpLnEAq@mi}x^loUnh?z+wymbj(!)HaFq5{G%MVi+3du29+N(5~2?g`UXOi8w4RZC%$LV4ky?VJz$cm)kQX`9Qrgh*Za=Oz=7aPqMvKa@ogGR7x8pD8?w)^;>T1uql>?7)yWoRkS;Om%R;htSPc_u!U85*z;Xpm`uo<J%rC!zKkDi<xy}P;{<!-{;7d6yv^K|_K0(zysIv>9pux#9YbNo2wM*NybyX9^2n+2mpvYSMKbEw@cj+jdjt^vpt44v;$zW0zLbE>tfs!3AXj4_^F!<4si;W}D>ucqP<nXp&2r3M@B3u-I)~G~uO);vr;qfF?4h>=KZSQEL%F<9Mte{uQiTyYsS~Se8JNQg)MLZtj|AgG5KbXP;JkX}*uLTfU3l5yk%cj!M;Bv{cORu0hWtf%>o(mdBfJ?9Z5VL0rhYY~6g%L~M|C*wF&axwy$x0g1<p3WBZ0Zba6W5^eb0ZKDlbrRvM?1-%4JtBg*>2209mK%l8qRZj3Fe{0Y6d2LBb$^=#oTB=}_}RW0#K?_8cv?@ysvyBOckXr~gdTYWV8*O=;)0H>g`30qI=%^7x(+#TjXaFzKeO7Y-@I5Kwn-<-1$Go<KYOqfCtAWU?V7AP3-zZH}Ek3jHz^L8NTS6z!iq{&rINq?41Z=zAK~?VikJ0bT9J1e!n|(v<9X^d%o^T$Jee^&7$_2C+5S`^y??kioh#wX*P|vM3D@EG3rmPS4&u?XBWAmz(|NUxV6AHLN9PjTeqKIeYkCM&SPc#XxGflZpp(HVUw9!b_{QrO=j&#D^HJ;#`{DvUG)R5)?HDge6)`$EJv#;M1w!OiVT;yp>f%H=kjB1%SwaSgL`nB&?;acq7+~dc-EoAa1xBHqzoH8&E@mOc{-uLXD<@@HbX$SbN&cbY0t_8qW4rlK2TxisNn~*wU1tTE&;3St%6~=qkz4Th<k5qXqAyBp+nuIdH;&5%oYjeiPTMdd$Zc5E8p(5EX2g>={@A2OZYqyf=jtQW($)+gs(3Gb-2lpR{(Fj>AceowlDcIwF^RBL6fim{g#ONUdpx$_~W7o+U<e)MH^3C;Sm3D-007oG3P{;d3ew%hLk7=n{|S(mDsvIUv671}<rtGfrUgsEeo8O7QFzyuRw2s)by9qn@wc1j4^4-kqr+9Q|nGA<=sRqt@E8;0UrU(;Ui*S4Y9Tn><kJ1#BW@nfOCm7>U6|cv0akYz0{<H4%bMRwMXdVl~tkTIM*q&`+;IP;hTNgd+vahRGbvSca7zE!n2u(&EtSfpZI$iK?^$$%>p9o8IL1R^1_0O&ko>Ph(M*R@Shdgf5Nbgd|ZOo%)Dx0ob@#govL82xbuzxYpt0oFaC5F#6=c+>fOgqtng8jvW>z_Ng-T{@hjPie{LkzoQ)LQ(ma*O~tGM4eZHW_2X_Pd?>r@g!0lm5Y_M*0hVNMOaCv?As)Bf_df<R1J$k9jshMH7hL2v)!FX8veFHiuzh0~*UjLA6O{x1ZH)kX(wgU3It`hQvBzbW3;^<hD_-S*56HdnaYM|oKTlbg(Is=hhR`1ZiI3XPO4pDVj3+8`8sOmswriJKigB&p6Y2&U>6%v$c&w`SeY5uBncq4bR4NvjogUpfGaJn8UhIq{YtFLA8JXr)2?Pab+YaqO5ap3MAjo0>X<JXCq>l{c8}aUcA5X>>y3)ex0+~$UE}QA<5SUy3yC6c!=?Ik}m-=cpL>%O<<5+TSwv+pA2I0wRi55Q=C8_-d2{|oyOiNiJs{YUF97zl-7*$~|GE59pU?uQeSWY__R&RNo1rP4!Btk(AnHyW<OO;U@L*H-mz3RY$o?!X&0{yMU3Fo1F8p!IRY1x5Uo;r&pNnY_kmN<TByu~ZpQQTH{m)j%aBkK`(YLLyI!IMS%z%sW9OSVu5)za>~lKtEF;X)->HrDMCmMFB}ju8%EkiBogP1Ry(3iA2WqL?+!cx7eW6Ce@EkARLa*fa~^%^7M#N!tie=|m<vgW`{cHV_W2PxZxDpI%L5NY~vf<!>iwA7oFpO)lthxZ=iN5%^ux-(_)QxQms-0ACrSU3f`nkf>=@dXNbTm2t#CtA|ghW;Oa5S%2tvQNFS;U}0|Mni$i;-qYrMtOaIZfi$=~C;8!54Lt)W-C9DQ1*na1T(|&%#oP+4;ib{D+**<5%Sv-_=zwd>o1?RPEcYM_D(9?Zf?Ob#bDI`3M<Vs&xQQ~siHw?uMrN!;3qmeA1qU&z8aJsl_Ud_1rP0-ttV;v^PY-R|MADtNZZez1J7kZIss&5T`_TW+OsV2(l(SH0^1mcYyWWj`hFT$@urPBTuGz@T*2P_eL8%0N?ikL;C(=DbUTZyJ$mIADiRYx!h;Z?P%NOU<$#2k0pM${z7Cw@mqN50h`1&dTkvZPnoX}|y2u;1Gfk-z3ZQbSX#2wwRjBE4BD)HJ!V#I9{ZO|s5+@tUlRvaO!*nG%o!XQ3^dnw9TV-Bj9=2n|w9{^i|O%TNqHW51B-d$JKW5yTf%52e`@9<-KNr`45&rAgK%p^F#j%sRL&Hz)&K!$bxF|r@I-WM&j&@iCB3dro5MYEgz7-Rx8ol^jgJduEj44k5i*JrGZyP2B=pd|EobqN3sp)Z_6ani?C7=C7>M)6pmc>!C9F+5f4dwt!rMolBfX@Oo29!{0n6wdSR?B^|L$bNP=X);9UmP9Q<V5%?|25b>Ow875&mwd4~w;9nGNOW}-1cpf~mxA=Yeixpj_=LhPTIcpIFG#G2Trx#4f`H!yyd>T!hU(8c-j{SB*PL;4Y80Bxz<d}d(1|*SjGsDByInVG8Ixo2!DV9+v89$O^3$d)cF%I+ARok!)SKrsayT)W7v&>aBIsxTiTrC<D9w7%O%4+UWt;W?w?ux$!DNtLE!2P;-tpQ}UR6gmabxZ?O3tRg&8@qsg8ptmo4eRgYn<7)Qwuk~ZyyzPd>`F&ex<WwFfpBRiv84boJ(5Gg|-TdPxuLHxa!YX5{a*2?l=smFV$g-Y|TJ<Df_rM-g&Q9VmJ-1$cG<J@rx45byk<!>OZyF)Zlc1#hd|)HbM+TJqVMQaUZJwep?Fjt$uMR+_rZPu3}an>9vYz)4oEghBoybkyrv6CGBv1vQE?1Njp{&rG=DumVb>uR8@<U;^OY`73!leWrW<Z9s!aqb=j*TYmq_wLD5mV%ZsX@lz4>@wKlgn#62DB#3(qSY=ZiujzrNf)R#jIQ8xrCFrmX+YaHSD{N)0rv&f&G8g6ef>$${;M&${|;-0=t0SR6DejKe&e4O9A9?;{7qMm-kHiSP?YxiJ>tTm^X;y1Xp^c$A7gUyCK0+YE^X~N?yd~x6KZ=HsBj-l3aknf)!Eh-+_@J4{-UL!Galp}MA$=s5-RjYNzWVB^YVzrO7cfL8;UBn{j>q|xh|ILF8=zkgKxLp|#Q3JX^M0%Z2h9u@j%O`jxD7e@`MB@S4@~@p)VQOO85T1OMZxz;9Ca4O#g?(bSa4y5NHv9ABTQ=xx4n0E8#hI+4WRO<|zIbLc#0qbrL&cbb*c%_<SE&$=NzYgFh>`oM!F!{ahbA`zz|LCYQ@DY(HcuenPc+68DwxO{GLofWuq&>w3G=f!3XU*}jtmW0BhCa108##YM-)MmX6eK4jkMQt1>)(J27r)LKh%Ikxp(#7Nkfzy@Y3ozp#1ruZkZ(DNJO;z_U}0ih_(#QMXxua;Ix_k9d*D=gNfVV2mbcv^ri6#xa|O4HAgZktYz%qu*wULQJ(DghCxyPZ0vOZ1uCjo<1TrmS$|W5v{sdzIZyGE33XS%z=0~TDx=4HGjue&T@Bdn20}kpLI6p*3UB%7!Es)dR74A!YMq~WTH+>=V#=mE4S!saV+s_`aa?q^MXOAMpUz;J=?OtnB1n!$7qdFRmvYn*T^F(g#9{iR(uSNNOAuo{1}&!KpMoIt+C*YZo<6@@z<||a8Dcq%uqYE(HNX#mC*MVt{x2$&r@vc9^?Pi^H}7aA8U7qcKnGmdGF)fW&XneJhLJ8)NU0)l4ZizxB&T*l79IA;>L@=(sQFlw9frl?4f)ia_maHCevmTwIRjI5=qB2~j|VO4y)H-LZR)|4LAG=F+}sIutwi+Iv)fHV8>&`{-ZqGe{b7FF8Hl@#@@_$=XtnB%D9Mqv@n~epeT8#5p&;0B2=<pEV|cn9!vk=br1&$Ocz0cXJ5Tms?C?;5*peq)A;Ag%)vqq;3qvMq;mc5v;UHl(ZU^ccB*bU^K|0ur!}E=Fy9BZ+PKFtemx4i<BN|^(Wy92Qb~|mG*Yo}IhKDotr=&zBj!qQ{VK7zml85)L2Q2;M6G#{{E+8SZV7gRJR22W1nWPp2l-|ey6g;BjU7F@x?`R9pZRm>>R0w>f#?~sG#*4}gKQ?*dqe#wv9?^!VO<Lgh+(>R|D9MeF!ReN&>&ylZt*n$LAPFACIh30le;TWmN}wkSC5sg~&M!xH)}(My)t*ee5JDGj(Is`3WL7c<?iv{K9{8^F<I!lH{yh5w$V_XX3A9K<vRq0fD=5@;`RMo^NZ_$LeVrKeddLO4gQF~#=)@IM_B-Y{hLt)Ur@Z&GxITs0tM;z(R|FAm&KtC#gxVQVcIGY_5yp;J@iqj$tTcfT8nIafcVsrOVB6?OFM#7R+IUlw#O&`A@)*{ULINDj{|kyq?SMnLZCr7gwjItkyz6SR-?Y%Gk`2X7O#Q}X1{7M?TNLGsNz~F9^t^Hn1H=lEg_5dV6UF3H-C}BlGAv$yy`?x+K_Mze(6O_Wg2t(63aqlGy^2#=dRYgoGcZt8;r5eAYnu3q{5In|xxG*<fzKIcBZL1u=7=0U3}H?CrL=dcr5CCF;}HBL4o7kuU`2hs?kPzH!tD?0m;NLR&z>{$awF!RpOL1=A*sr&W_$ergb#u189hMk8CA&YQY&QTqsOvRGI=qc{Z0YHV>*5(fQ0|*hj3iMP|N^bfUUrlitC$L^DYet)G;>k2no8$SpXl2nXkY;4MXFt=>3(T>SQUqZAT~0PZ+lte3_cMa)mL7WGa%BD9BomxI+xXK)|>wI_RFJ)>-^2Xf)TV+fU-tt)H4GN9~sSJJb?-sHJ_V5aTP%Vk33T3lkMwv?&cb5j<JX5XA{2^&%%il1063XyeIJer&U@(B3g>l2pirx?LPCfU;nKf2C0PGLDpkogf0uxcbN1ziCsN48B};rf;UK%ePZz?%^99R0GqwBlh``AMza(G9#}_%8RMsvO`MKQ?i=Tls9HcZC5IlbB!6{%RUHl@hCKb!XBiRuKP9igkYDC-J7DYCM&Y|pjTIxTuA8F-FWK4L}dJUtOz@8K_i<>jF%I(K`Sc5l`nuZYAFvmZa(M-zSqGUd<Z+`b~TlN(yi7+9@HgwQ!^2VKSyMk=sIZomB8D0$h}o%hjz_gMQg?Ck2B{p(<FdLQF4c4XhB^fxN3wI-OYF88|%*A86aRUMD<?9E<EC>W=a1^d3on<3S`K6JK7K&Wub=v_iPoD@;)H*P_Qq6jX~tw6gjLDk9c8Ie{nK!KrPlQ==8goi9c)UjH9dd^^zXa|MOJQval>?Nr5+O6I(w86ejU&+>j7C-X3f4j1j784|g>13iE*DtC(UerFoqe$2N3tb-Z<Wh0GYMjD^A8jF$tjxEM~_N0?L>fJ&h$tb^w&Zls*lXQ{8_(axLvrzeOSBXV`s1Hqvk0C2kz!J+xGMc`FjfEyq-kV-6?jX1J<(Jp87o{L(hv}y{AAeBY5MU^jOS*kwI6RcA%W%1QbVZ@rYR^60@I4@$pio~!het81t-hJc{%730~1&#ZFRzV&^6zhbb^Z<4@Z2T<vGv3G&FxXO2ha$ti;e4Hge2eC{{ktpI;7fu53?7{+5Ug9(U{XPJwJNE9a-M^3LIM|kLge4jIvA%234jo5wnoAHOU7)^2Kg8HYbzoN_D%?Yq(9#yeXNVB@~wsIxgcFE_W>;}Lzl~0!~;*X-@jQP?-oygA&0WelYcZ6H6{iEWBTiW(XVcw3{Zc^dbT+OS0??BQI>QfHg`so_yssI#uI?u=$^0<MtErJtnc?>*f%k?|GIdcICg77m<4Y6X1d<FhoRF9RC??9r==}tH@PlWhQO4tIDv2;B1SS*7n2q7)1735p0C8&=eXMnae%zK8&)c0dm79Cv`<NRYCfF>zX3<`@f9{>kIBJ`AZhUC7-kb<B?Oo)*Gz#&E2{+p>lxh~3Odbr2=Sq_?c!qEL9yh0H_rdt<*CA=tb&m!fgowjuICg@k#0YrA-<8pVJ$5>M&ZvN+Nqw6_k)wfYq-UPX&M9@20HsZp>cq9Vi%26^OQMNZe0nnTm-1t>m-$=icb$jKp`3AQ1}+YBo9j@94}CI4B#sfE8v1e?^w0oud@IsvZT~sFP3}s-8bfBclwHXwY)DaNkB-SpPJo)1(0!SaJh&@qYtV~z^(&+^BO;Dl@`k)PD2wA2slx4fbF93GH2>`5{+PP{d;7+f2u5hwtoumD16&85q54h)6vsR5;?{qIwLKPwRp}lt;?-&Io;LZS;}d=RSC#+J76g$^4wo+EY)n_z*s*Do83aDb!Cl34>4?v;j&styE!z5cPj^@dH!?Jx^u1}iIJGh$$E3>niD^&uqe<Q6a6+j7v;iR(epsF6n}9Vt6b|_M4Rux6Fb1!547|YsQGj1gGE2F;CJkifHEUh3(I|YntqNNWsRzX31B2+WSP}9R}wRyx?W#3b0wlMhu(nf+pRKcej7Tpn$+*K-trWWF`xq~*Q@zwt(V!3+F7Q2FqLX3mUTy&(jf`?yh`J<ldk6K*$+sd2Dw;7&?W=9-4PBe5b$1`ukNZ?PPA`G(b5QI;O&1WXmzQ?!N3t*!`uBZzke>38&>X&skA;dBq5T&dz%OsA|KhKk0LoNe$25GrVMN(D$Of+F?6SnW#(|<_e;ZA>D^tkrtwn{OC4nl<zCLWI8)_#yhtx8cF6OKXUAxz8Y<o-PCC-Pso@rb#?i9r1!F|%_kNX!!85MS{E-EfS$CaQt!zlYKBZ|4zrEQ##M|qp)YmhApNg6&CU}A1b#h9`ROSA?01+VVBVB3)wL;80FiIpcyBpn{R2=%y$L|XK4mnGD(#1-cl(6dtLg7|Q3UJ=W>ts-b7fUQiS$KT#OphG0A~2I}2S;qA`4TvgAcCg?0B!g$Em%mH#%DHSEx;oo%!=kL*2VK9o<lvH!@URSP(b*Hb<#)Y7jK+Y)!4^eMFHw|Gm|yNTsMj{Kea|9xfYE3c_-|NJ=GdTUjI6pTFnXHzh{w3E*{;}0YO+9Xq#Vd43FepKqk_&(p{96A3oy3&d?4DFVf+k_wsZ#f!sWAv#RXtX+nt!26I}Ec!y^;p5z}=Y{@}XpU%>+d&*<ex-*~DESFSMNK2wXtO9wf8S*vv0WwoC+*mg_IZKPHhq)WBY8~15xSesN7q`{;fHp=#6zmgiao-3_I%ifg^f~tmrH!@n5Yirom}|RYdFr`J2{fLlS<8`TH}$$A5)4ggF!ArKkg6n$lk9f4q)1WZWuxi=a`m9elnRAJAx^kVBWDf?g;0?6)rOsfkVaueI#=Iqc>xtZS^@$9Ld2iIDCLUE_YzQNxLL^qQ}<?wq(5u@q`Z!hshVF<s7@pa>ba@cp$n#0lcmH^rv9kni$f_Bc76fChJ`S<5Yr=8(mk-aS4ckcEdoRZs7aP$AOt=$q40u+8wZ8mLzm6hYooE28Bv8VriEOn;V!*s!#A{#>H(dLa<5C4-%mN25BQMR8L8+KLb9I1@g?!ALZXgglrj0<?Azkr$$x^z?k+2bi!#Zc-jb{ntd?(Ax>PYO+>_wydU9_4u&prog`=}w8Mm(}xyD@%SWXPjPCNFRD~C~7E1nnSG@am2UAv?nuC2vGnIf^=zH3g*L8|b$qD$b~cyCxzhN-V1RlC5?TF)O$;S)zsO(X;WI_ym%yL8dEdKS6-Mi3A3n|SsX5)lO{Z=Jg|o9p#v;aD^${~ju#31v}!_*nfV;Qkcq%YPz6?G}291|xTZFcL;4BU?=X6Ik9s$?-Nnx<W$LE99XIETm8il%jPb(72+?4JgY6Y&oXtBcR97dlA44<8X;(f!MVn#Loiq@Q?Mb2!P+gdU%8q^VictL2#l}&&eh?U+pG}Ak^@H7$J7-!pbb#eL?}91sd7y!sla_-=RHvpgMno*BOEMUj4;8KooOUzJeW8r<Zi)a+q{EMkdpBZJvb|NSSw$o`r-&kYXa!S9^_a9*)9!VA=oRn`<9G2QTrSSRtNJA-mBE{B5XxfevHyzBbH@t8TCJwa3P{_xRX92g36naK>0ljykaXPyBcqEYN)%%cl;;2Di6PMm=~r>)Ib^j${l;ZbY26%==%=4QJ^)$D8QF@uph>U0;SX>K{I&v6;3>OZp2zk+_`(J>mwn3k`jDADZH7J`!2E(!GrwJqD^F{O1g#m?7VhETyRi+fKL@6=Cva6>1eGVr6)?ccT=B)U}Im-j`<`c+a1oS@G79<X0!S#bF`jca?Et2IKy1t9Bk>7X4E@)gJ6w)Ww5iCTcq#^c!2(!2Xg18Su&yGXMp_<FRlCO$?}`aD=*E(M154304pzst0djxEYC=y@hOr@U3;tRrUM-Lg?>Mo(r`(sgoDwfiO+6!Z3T3i^?p?qwt8ddxY**YAlsn2r<)}h{WxsyEcZ&6)+a*2rkGP5*uwM+S7d0G$}ZgYw<>r67rAn5)d#^kVRt07L#FV?1Bxh^AdOtb%<tbQu?lzuVX`X71w%T79DZfw&93LDbaC;cY)=Pf<2k+6;0T7!)Dy5xTZAgrQ<<5K7oJ+_uIg3KE3@nzPX*8i(6uMbml=+goVXPClG_O+gOWqsgS#79pq!~D}FQ%Q4?!?!&C&3!Fm!u(zN<20Y?p6i$$KgKi2&hlAxX0W>JE=e4$nfm3Q7}Q-hX@D)2)^M5@x~$xp`Wb`P0f)ny309d+WfX8v#?s5CDt<f-8FZ%`EAFab1D9hihtL?<|EW734UOd})`H~=xFZ!32JNqW3e>M83nr99AB8eK~4xh4di_DDpICd~?~VORGlBrGWhSl;&%bm``oPJmc`XqK)c+)bZcb)OE83_-cNP>J9(cxZ~EcDfwuuSRnVM!L^r>>xMgJ1wkV8^82*S1u!t5zL{f4Lzz~1_I8sl$IB4*SRAW0FWf=_T=lNZgecniBF1p_`7a&J{(;#ViT!Hce~@%`~ag=86qBf8rk(v*fS5pUn_M~H4MMuJ+@b<*y<3tiX!1l^WEv;qUayrLSz|hxW~1=y=w4h<#lu0M1W%guY};U<`+X2ld9iX)#s8-el=<E=E)Zld1wU0^g@iW%U5s`$8sS1dX(vx<~|(~Y-}pu+OEHzL8-#Y`jD)n2jTHWLQVSkmN3gLQQZ&Wku+bDjYM+O7h7!!np&&w+DDAsrJ>a2*jbnDJnl%%uJbPEbTJeYAG&FQnuV|yw89p2=s}>Qvx(rxF-{f+gikKX^op?}S*~Des}o3(F=}CW6Ri{Hk;@zRmY7!V!eyijkP4ie*+t>F&g7>%riDGeS(bB--BURrzR3ob5zI;^6P0ey&#{oE*}~40IK%;_0;+Vwedey5dP>W=$l(Y-iS+AYc+?b!iuV)7&@mPu!|Lr}+WhVZ#lROXj|eZ)nCDn<?6?I>PZ)eMWbJF;jGN2^4}KkJn5SY6w6FMZ2>9j5=i+7ZE5pLztsSNj*y9EMro|0-yjm-a>t*4>-Fg!YyryHJ6<AiZSrs)ZxVhd|_8b{*@~`9cawt|evp~u-i)S*AgTL--3CmKb;&``F-V02Vkx44+y4iTp-OT;;(&NN^IDeW7R&jMo(L7ONf!IgT>DR=<IfIty4uyo;ZXw}Qq-xYzk9O=ag_kQY4{wCJEM7TK;nKYHT5lbAnW=p+BkmqjBp{TT@VqyOCIA30S%i%QD2gXQQ^1%uC@z;}PRB0Ey<sL&az%fUakqIhsiOD{qN4q*@{Gzei2gW25|iXuzX6uv91CGqdmnRZPEWU#gIcc{i+_4ZcnpuLsXR1+2U7><A8EvrHBAouP=k*Go$MRH(D<&QO{fA^!`w{>qrXHdx}euk`gP|*{SUb0rR12qD>;z*5gYEb0Yfy$S+hCu3@k+q(P{S`hi89I3*w&6@Fgc}Q!qjm49!KG?9`PKlUE~_m!KIKrEAUb4Lcd=$lS9D_B6kr)L(4Al1dQYy#zwl5(?hPnDiIH5lwN>_^QT&x%ac-;gEx`jLqSmB^DBANCD)EmH7t;n%Br@En;y3ZfnR17s;G`004#8*qqXl%yE6h^I&o5bXWh>m@{-<a}x25u;AbaLQ0TOI1wKMz6S!E0JG(vWeLjM*@iRLIW<@p?cl8k;i2$qQq`o}piNc}d8PMfH4y)Z075e)PK_&6-V5MK({_#On7>7b5w85z5h|pX5ORz3=H9D9LA9JdTKiJElKxVrE|DtAc3tv(;TciHH&vOZu=t5prtJV>qO)$}7YFI51H9!w%u1-n&zRF!>*$v96slY%N>d^n;7GV=H_yve){sKzpd5R$@8Awja$mvAt_B?imw*yjrz7P$Ii4R5N;cT+7hv*4F!K;8<s-e9Yc?b#OQ&iD<Kv&CX@WoICmql}ai^~N+|Crb{sA^F%%F@*4TPxFulZj>>ad;-isg|)Z_TNtLxbwmDcHG&)$;dRRxV%OZ-)KB0RC{vP)X%pqY>Ej$#WjX3(jWp$EwQNo&1d%G$bzu4>hR(3-#eC$jN}Mre>)&6J#ft`rHg|3B#yL^X4{AzH#DJteUIc`tJI7dnL3NiKdKW%ln}mi<;JQ$Y(CXv0S8ZGTwr<ta(x?5MwaPa$H|5*jxf`_Mh7<5s#mo1IoVh2pDgbEM9r{f5Ba&zQplj#6SaZJBFjvsJJKt+T!Gux5+B}^yw0~@t=$vOCx_&BT$on_F8Xwg|wK<xp!$G6=Vp}2LX_1+7Wkhv-PkmJU=M?)LB3nR```X5iv`l4?!jJfcuCf3~X`52kPe`1ZIr(KK9i<&ZJHVke`SJTW7X)@s2R?M_6Fkt`?&t5$+ZzhZqdu$FxLji*h5Zc&ANtsNYOFYia6E;YKy$M3%*~#2r}}lKyHXcBX31j7L|+7Q??qPCo{vp8bgEaiFglS;dHeIaidEjAMuCN*!TG^~)=)qmd&MK!NEO0Sr*P6a`j0f65%C&m-KPVtw^lb9J~0dpTf|)z^PbWnNPrJ~*@doWo8DNq0Fa?+TqsXO@vBKC!P$ny;IM_}H4zZDh%iKmOkycmp(l73*Vw^01NGHj-g9nekcF;;}=zjsnD1=Xhxy0yahQ<li0p2ukG~cHL*G98ijPTVI>+ywb|L7+FJ}&L%@#0E2QN!1XLE0LyAIGFyqpLOCZ(@SrYW;{_-EiL5TUGbqB9UD}<WN!dNf89Ia*HaRJWT66ur=GuU3r4<Rmx*b%$h{zcX;F?xAduN8<Df5jcYOy=Vbxj&on$!os+UBwk6VKo;LpUqFhZWr}Tac2Nc^LE<ok-cA=p@<MdBBhBqb6ye33;mu{HnVVIl%)gCIK21?H?czRY3|l(gKp-Ns~4qT@b3m?%b5QNy4Wzr2qf`08jxV0__3h0b1`3=ONC}v5VnmWN8o4)K03frc=NHoLz)4R+mWUa)I_>7)>?9g$Nl(r6H0H66(I3P#^<Z>oDcL)|<)=F@Z7_yU>|SNQZ^d_0cJsH-O;Z;F)vAp=||Kgv|sOG-3l35Q&Hcsn7zEIsDV9uSzIMfhdPibUa}u)Y5W0DW8zxBad+5reP68K?OmL6=%94S|j%#$}@?A3!X|N9gR+f!wUusaKJP?{}aS4l>4wDVR=G(;ye3G-0UHE#Ezj-$k;*YG2zP$kA#T<3m8cJK?y9u%>_zX1gDGF4boBPS7{BA7pzzWOIz7j=iIL#4lx5t$XcKTUC-kql`vtu(md*SGmbatnIs4!rlmU(8u@iX_OUO0tmCPUkp31zj%nU6G$xMZ5J6Ee98`tGk4F0-51j)9ALxMCh_Y(~9m1k&mfUfu<E$~3Essw=Dr_A*4@W^Q*nqMa2rSTt{C=m<OnM5`&zCTd6&9vUe&uX}f9@gTN=K_gXttQqLKR{#5PE_bOk5G&xO%hIAsrD1Wh7YPt9$~bA2oC-LK96ODPy7`bBE9g8&33@iv=7=U=w1o3I-LRKdk4QfE_3SAAW&IjDqRUP}+cyu_ZWoDjEPMR6+qEs)z6|kW7*aW@AbWVS-=)420kwfe6NqF1!Ju&ICR{3P1w_r~rTf1RNj&2^hcw9#8-dG=KvQH~;|x0D%MyKmh;<UnhjvAQfkEpA(B{93THaLeP^?SvbSYm>yqY8qGjw#gTdvG|T03UdCK(zO8$?$W*aO1PKm?V}4jYQ=x~!I{Z`?YW^Q`WVxz^Co1u8Cg?B*{^L5b2$8TyHbO`@;2JpU6Ss*URp>je!$QFT;)}Psv<R*mYK72p{2n1_q&%~3=CcnL3HqcQQ{1qK6%1g=PKaq5Jb)=SL7c#Qgxe%|2@COp2nh;Saet`hW)pQo&wagyEOCe3_BR)VhKl(}M1S$08DbUj!kiG5OM&Zz#Y`YgFD*<6hm(h}NSuxx=5!}ti8gv^V;YmgD58iBAcm|$#;R~;qO=-O5XlWPWj44&Si+Q*KnJ7Y;KWXJR%9{#AM+@~zLD@sfkqDndP0o*31SK{quTEtuAyc3wayrabEWo)SngP8<YcNT_88XdgjZCNVL1^D6yZIT0f_P7W?vTZ)T8OSI7OVSBfvm-)N!9FenN#@M*1p4h`-U9loPcd;|q#xXGYN4LrB3`8YGvIY_A3Oa8as<-oVwOa3~@~GsrU}BV)Ox(IaJ=c1A}%9h&ec3NEn)G0Y3Wf`O%ysECXjOU%fk-X=lLWjSKI@{HavdG7>?pa_-l00XnRaHvSTk3H4<^uvU3LXA+729t)kI~h@YT4X(Q>DQ7er+UbIf@LBsC{1D#-Qi&eucHYuAq;U)lfMd%NRk^dJ0vDyrjaDiXsRKEgvl&S&_NfPjuoUHH^i;Gi*`<!x%cM(6x5tC^F3ltO((QLF%j-qWIh(@FTJ*-YXajUikTMoObfxwU8W`SidD|vEoeHuLX0K|nP3k|A~Wsn9#f~qBSbeLGZi<31=-{T;eN9ssYGR_NR3`&<0+dpsc?fe-cm00A<B~su`T!Opga33&iAC4nWHicg@$$wV&()L0A-40$}V<!%<MyWP&`uP$%GbBV>`m*9#1=O$OJ(YeAx`CCMYAgpdE;5$xNKGT`Xk9l^uT;BI4-_B$q=nlyhPvGoBJ6hZjg^f|w0{2F8?oV}kNb+Ld{7*?cz?U+uXur`K@Q^+t&WMGVS@h&0T72Aean#?qpkRzkEUL58Tm?TzU?Q|pa+ghQs#A0_+lBxkZGD2}=}zB&~CwDCg4%;uq7NP~!bEx8zmpf#OrOW}^0eldy2OkQE_q>1Q4qycflP?YmfW;lnmdn>jVR9*7P`4N5>QPupFgpigF#;lzN@rlIDA`+isp+YWrJS8)d9{&rk!*0roMG?%lauHSr60%ENXf})`M*cpMV$3jDXZ-qPWfY|5B@daHW1-CA*F3^Rkv|m!B{E`}U}sZ_AoDqzR%l~^m3KkL{*VviS^vizDMk8M_P9pPKxVdW3{lb|r&oQe42K?v$9@c}3GY8_`ue5qMOEM<Tw%Y!NkZtr4`zF<(<?mc<<k99#{^MO%Q5BZJ#&$eJ}^Qd)6fn-=KM;SEP_XMI5sA5frBFGUx9t!KnXV?yes91#Os)cP>?9iK7?>67TIQaIxK#Ee!K8h^=`pwsfEu}A+ADV4cSIQu~RJPqWpw#NJ<_JJqW{0Ss93obD5AS4vgVd@x_-Y!^fl*p%or+IA|7$R>lT#xUPlkAc{~^EZ#1x*O>RLaRj#PSe-;?Mnn5QR8%BpTAk{HWEM(ck3TZ?+e*x|jYYRbleCPOi0F-^c9cDMvWDVSPr}2X!IK~n`#oYx#yWUpLNq*GM>DYy6^5}6W+)TR>2fl5yS_jaPG~9xV($<P(=ef^ywF%1%)(IgH-~f7g<RxYM1<!m!=e~1(jVr*WMuhHMkutf<g%g6RI4=BsYuYLpm~Q%gTo;YL<l02JPUsW9Wsqwo_U8PI$OldLhM3`=$O!%UMg1)D-%|TGx?qhDR1r9@G;SU2#w3A^bBq6>k$C+qyY#N1<JwDG|&Un01Q1Ofru2J8HtU9VsJDF7sFtRWjKsx44?o20000$D0Bn1#NwY|6$Ru_jW9XcY`T=cGZa<xNeLNm=-^l=<ylRP!mIxD;|Hs<jd1?DZqP(^#gUPYzmsf*?sX;g=Z~TdPO`$`m^y-dUl2=|mh!N4B4P#axz%i};W`Sg8HO6?yaPuXardb^Bv-sY*rf12P$cOTbN=}acCjd>Y{J7C`Qf3^a68UcDGKl^jL=6<AbfDF#(8ay3nlMWjmK&<AFOGfX4cM4+n9zTUJ-HxnSZSX1k+J^Hbu7ZgLlhNY3)bNjQ3X{wlH}Fb}K?)82WiYOgbT^#T4fB@vi48<u%D0(XMzU+H*Db;iMG@%qpgvEQpiB|4;pTx1xb_{Rk2r>R*P3(`UM%G)H$JH0=HUmE$c6O7YhZVCX?LRhp85^c}tv*HG=V_FL>@sRKJm;HPcBO*O0z;3CjauPi};HeeY9z1|6jbgn@$F*jCBI>g%$iou4oV#Nv6OB#3qHvcd}1H=nLTPSHEmC5E-y5hh>?_0|nPJL^rTkXtiyam|hd38QvRJQKzCO@jjtMQL)0t`^RuQ#+pBIH84fYOqR;6uZ6kjeq5nh5_MV*pGTyNXh*c%BayRwJ?&SsE*%=qjJf;8pA(DT;<zxnB$|N_f2C2|l9b2_J882+HBsV*YNf8=kvS&c4CrOO!}C+Vn4EVPzsgr*Q12+zj$axVXFil4M#s1h2;jCFYJ$<fEkgK&m<2KA8{Xt2a9@LcCm?E-SEpklQCb$yhUjTpW0H72lU_TG3iK70SyS>(lRXR`CWw(+gE)mjN4gI=c7-4&SPxXtOO|B<-7Dsk9Dp0KgxoZ4X9g3!1|iw@RDMt9Ux`3Du=}BZ0uWzBIk!{U;l3JdX?WS9Talv75#sL`y-F0mhm66Eywx4nj`;Irb_lL!;~XwU{)2$u_b=3)GFaL|>To`(fhdG2Vq_J3+Q~<A0q6Gh+t9HXzd32o|lk1z<hQvmYtPlie0$;V7kW-xZ8R)rGOcx&V7Yf;g+76Y^^j$qj&tJMca<<o??(u?o)%D<muGiJ3`9$Feah?TN-oyJY>bOHjHC%L`;}T;vD8Q6Ujzb1^YNea-=iR&Ln(K(MkjKs_{PwY!gnEVyg!Fc8J9AW%<{H94p)^g@U<Ax&n<!sw_HKVfah;Nob4qO1l-9F^x71=t=^1^c7@L6eVLOQ!#Vwi4b?1=Rek+B71bRPhaAGWJqA9w#*O*jvrTB|!Bw-o^hh>_qy%YU!F<b;meG1n56Z^^g-!Zh<dZ7-fU-pa2~7Ma4T<MOt5t4o;H(_EJVCzke#p&J-^>a5N(S7j50T;}?v=0d1uae^tMQQSJ?wib6nF_HQ8VY%QPOFHr?*nr%_#Yb^jusYW`e@Y><Z)f%~1jX;<68+4v{EbujBX6u<J>y!1cDB}Y%>wJ>y9F%y^EwqUt%|%CP<8osx)WO3cTL>QZnAhC(VkRQQB9ddX=9#&Ldda%WUBL7@BNWGH;uaO#JjD*@+I>wdd3TVtR1}eZ^%$g|@!@n6Dbh60v6HFku4Sctf1A6c`zB?)3-M>;CyMVU_5V@1bgEA%2ptC8Tcfd8$$M~>^6F7qgEvrO$OuS)d#S!x10--E>Y6^OnlJQ(nAPY{p(Ow@h^$Ik71LByj5CVaPSrT%-LJ8ORxheTTLF3R&KDnvHuHrPRu)!Kns&AzHESFu8W-q;c@hr&s1r28H*rqxP;jm1>h}f6H@>|jp0PcouiV%#auCp*&9ZZu_Ju>8&YZ$rY#@E0Rd`81#cV2qaP@L~axyXXQ;j%b{PW<IYUXBG0O^G{z^%OR$e=ML6boF_ozCW|&^5J=wS%LyJDEhNYtn0Mbgr@t-8&A*%lz?cVr5r|2~`Mu|BAzMVQDkP#l6AN3YZzcVS}Y&sZ-8*^zeq@e|(S#$BWdSQjIeGYt&EaQB0y38XwB_PXX|gFo|4pz{WUhH+A9HW#@SCj8ONXNaSFrg$cMqPRY(R<`FV3lALl}gYt{Ct9fcHEk#MlYyJ_Y9zR0i6Eix7sU7Pj2_w3fcDr*C<tjQmJm~uWb?G}<B#-{?89+ZmAVJPwsjIu`s-WqNK2`qKDv!(b7=)8MXeC-w?;dqIhG;@?{j@gzDki4=b&di!I^Q;0MeI__;evHfc0hDk>!fFya)1eV>9ET2nn<~=MwTIErxLaj{y5r{p9*F*z%z?#wCjRgbftLSqias5F5NHBB;H>XAlzbqOH!_3Yyj%a%~-D};~Xl{h^(=|j8phxusIcwT58*7zUJH4=~$6H*55xBv8*mrAIdpGPkxNug^1?<M5D@Y3x%S-Jk2Hr_oh0LUqy3a7VVA#QxnJ$6UHL3@-XEYUKPOl`8-R6o9`v?Lg+UilA}`e6034QZj@C-i<;3~Ph~~!7V}k4ND#Dj!FE|r8&+I?aT2WHD7!|uKSIL3H+#s@TZAcT6`B-2#VvW46b7+{{*Cx5)?UdnMpRgdGLkH6Vn^2kX<uH2+g}#?RZD}T6de<gCNx9Pp*a6YpcU3Y;Ja$J%+@BWTybf`k>f^}6i!=o-TwyAw;<#B18Ef~adTDk_tm#v^~J(^LpN#Huj_?Xss*I|qmY=qa@2VtsmDG*TPj+cE=9C?730;ZniUGPl3RFA7#J9fhzpSshg0GDfPp$LQHlLCEi?v^gGR!CTP}fdjr(%lXBY3N;$eQBct2kOq;#v$hUbEM-Ud{QHR4qo%-QaW5OlI|2fU55x9gMbU!2hrbO!f0;Q|d?K@h9Uj8BKq?)n$@QwICfL7g%k@3%?pcIpk@GSZ>3(XIH0B+;vEUeiHykork9MW00i=ebfFD#?dA7yY!pc<!}M{lM8zo><gOUO(lL7ZA{~hm$WsYG5?@N#=s|-g`V;X?3SE4WbSK`1dPfr=%F-crS%Y35)CFjqh~ty^k$?l7QGnE!wQX>RP^{sz(0xz%D$Okdu|2|Ee1+WXO8vu8ppS!Fju{k6}~+qQk<|=WC`Ej~aypu{fJ`LBPmETLaGNBRaGL%OK-b3?eLP(cTAfEIx*+vQ$wSZH(FoiAt}i02IrQ6~N390#)S71kyQrSD=F07?{-+-<q<$*+Fz_D`kngpCdi6=LKu=I)h*zDhaM2wN=jtXRk*Asx6c1K#(Es?DXmpl{kgW;-?2aI_xR)SnM$1jj8g3Il%LpvT*h}V$!yuQpbv<R@iYalw<|l>g6Wva3V8uSmsQhfzam@bnX`{;R|gYtipc)sj%q++8r7G5Lvvg*AR6nU?g^%3ZqW6B<yL_-?t`^WNP2Oip^Oj7m1QcstHJOK(vr`IN_+UXv1S8AxbPtlzYptyDSvzgx;~h{MC+!00nxK|FIy2P&Kn_@sZuaW@@+p|0!!7feD1)xuBwzcd$P|aB=kt9GUL$J6R_u)9IEtZU?JP4HmvzA3~I6#s|MIbV0f-u{~_`h1Vw_c%ck%6-o%G9)K)%ep}gMN}N<<bIRZW32{QDJ2rxdIxGtPf(2=*lv5A;p)hrAk4kK?A{Oyh3C*i&6xzSS#igzkBt-PSL#}0)DTMEgbh`PM+$Nz6l<mY7>2iPx;9tO8jJFC-oQ_91aR|e5y!{A@lzi!;jQw1i;`*zcj?FbGYt;V~lHbbhJVo3%Iy9g66y_^xgm*`j7$>fh-~<cyWPo!K<1D3XM?qAf4v$S>&@`*%`+bp5uiD2l^;v~?qwo9{2S45YqZ!lJKSF5&9MgskqIydMUs6+><Nou}aN}g$lEgsVNx&PVkN<{GTBxn0P<G1~YYa$^_EeSJUJ=t#Zr~-I7!~P+BsVfku!p3Bb7wz4ji{Pc=*mGyJ?tn1!J-6-?TT_BeMjL$_4rW^hS_Z2Q<Hge>-U=!v`I!)g^qI%eI7&?HnVkC>Y5ONOWIGg<fKv#B1==WZv(YB(#ItF9K31cQ8O<J0iASEdeCATxzfz`Painnr61LO(Vl}<dwonLRckHw_~+5<@_cXl^z|h0oNPgD0(y2xZ!M%Mb)d}XC?TcJ30>k$7`g@NQNYrKA_Z~drFvXH*725S_C=ljgbqT1pKZYb+3SNXbWhx8LoMi{Mtppsf);a<HAT^{zt3DI)Plxn-Uy`^=!HoJ)|%I?e4jBEG#2Jimy^kGGqex*FGhL%2cGbD%+$%2bR5g*o6)tH*b!e;PNmVIOQXmde=Vx{deoubxsIXESDHJToPFrPCs1k8nA2s?391*gv?UmdDQ&vZ5T^J{+t-%RGo;Mv+m16}K7pOVzfQZz(*9}p2C$&aUmS|VmrAqb_0U;K56FG^NzhG!2i7;K-nUjdERf83*VzitiPhnwbVEN{5qL}muO}!YY8pEVM87b@<?{ZJm8;ras&oD~FNb?;7u$SD%dgYkWCOJON_bgvYFFJYCl}v4be(^Gsa#On_O2rksbtpQ@2|ZP;<KhC5*i%D*nn@I{hSWun3IH_xX&u$W*sPZp<CeoK;~p{2x+guc57iYfK6Ue6z-1&656;^y{?iSY}iYb(&E1!V=@c}5G(;AlfBqE0VSVhf^r<94x}nB%QeW^UyRht`U3>3fxG9FnUJiu=HZa3=Szc0lxstMEEmXxIy6ib*K8+qYS;Iz1BTKvy;L>8V*Wfx$n0R9&Ue1=rcNx|@?lY(c0ezzwICqi6!QTW@>;Vp@_?!x2vg%266?i+Z7usxDgi!9&UGhavgx^lDPPL?ayDkys@0lZR!+S}B0}{0sZt4fzCE5*D>esxP-|6Ghj62Eu-!_bI;MUdP>i;}o4F=l<M}=QHlZcP#3Dg5uDrJ~`~|Ku9_UMwko{Gttm&1EZ3f-%^YYPxy@=#o|2_MbIORg#1|l!P%s3d?ZiWCK2;#I5CK<)2Li+Kgu>mb#kUCE9A3q^>f9uojFe{OWX!Sh+Bf{;!#un?AQJy1kfGB&g4jO;HC>O){r^N|k(iiYo+cNc7bIww4XYAg8;4lu$Hj4&)qe5~4@@$g09iU@XRo4o)%wTK_NDsff$WD)RM6T&A06^(^10q*SF6t6ST%e+oNgdqL2S6yea1>BUQIi~yOc%yCL8rrv)&T(G%Fis86@R&q98BrHA?=7tYKS*yI3NU?H5sOr+}G>&)21~bvz%?JHrW^53#?Ysj7$jNPVhk|lvYhv>1jMi-BTn5EDh`aU@)<NOr_Gi-wSljZn#bK=EaI_i#6QP$IY4m=#gy86E6gPY?JKm-hpufIISm!yR#4s%cqj~CYtb-D_N2I4g5p)gmN#ib23O{0id6gS52pRA5L1p9%)ko;g^4cO3VnM%-<kNQzYmkA!_mGC7BLblR`4-O$Q-$0aY>)>YyJDHx=ffeuLmGrHPg}{a3#G!;Uo+T!U+td%)x7;xWj2pnViQik$Z=1tvh>m1E%&Ilxg0zqi3To4;G)x#c~=mGP72A~r*$F2oo$38(FiGD*->nh%T)HA6mhuu(VkV>xA)!hyx<)`NqkT6j+o@Y%ilZQW$u-C;SSvim3X&uphh(leO*l#;cu&)Q$MK$(q=hIW@iTk3_mMP*i-f1daIzj-XE<l0}YX*R8Z|B0|Ss13?C+xv3KrvngKc#Uiookl<{rzzc<z>{^`Pi#4<$X!-Dq6JGJs=GsCrF8;16<NHi<Eu7DInauWf8LG+O#ZfSl&qhO#<w2%(~nRWhIY(McPGUkKCfjp;YOGRo^^CP0YHyPkk^h~+Dh!ktTDTsEeUt0-A`Bbm^8qzMOoKckgE?O;1N5}Ljy1%a(Cc}o5nPvp>psF-xI;m$f|NN-F!YQGH>iNeq$>poyx&C^-(lV7DJwr$uLK|1T<TJX#M{8P!6ML)jNS+yrHY`PLIg8&m4e({~c~T&V`k{<<-0Vh8UMU#J>PAX96&Z0~o+*q<ae29L!+r^kT_P(8*>V{Qw~1@yXf)^4lprl*Kt?pO~6aHH@Q-TABYs2DD5f`a9LR;4h6ecV^l^43ewAeh)``90$Z?G$M#%TqI-??WZ($*~;EFuL<xo!u5&k$OmZ(QPHF{LkXD${UvV;c+$*UdPFP%5w$~2(kAXCEy9F=Bt5S<1%SM^-wl_F@(?vw$Cqr`QR$dRA~I4sH4rBH9-Xf(JB4Jx?UFuFOd};J)m~`=nLBp2VF=oS|EPN)n_)z?wSE{xaA~>3VGw9B$7uOCGzENOO)aS}J~CQ0{Jk6@WY1!OZo(KH8`qC3#P&f;nM6!1osaQ;2eOyO>yuld3N?Sbxc)~&9ak+*_Kq3i+(u8=&ERfTfEZ}oaTSQJJfcpbyoQ%Hw{K?nNG49x8^S5xOpJ_B_W`Mz7LYI73z>3R5ChL>gCtunLF5UuB?y_B`%Z;!S#5E9ncKG7iUdzNOzd8<B7SydJp8_}wPX)m`eKz$%vH#XdIniSo-0gJqkAHuX~MHV>52p6?5-4mvGL&OpIotW0%4_DkSl);l^pVFDtoO3aX3XHGUBQ^N{}l4>Iy&SqEJR8*H3J`(k!`F9}m)g{e==H1XeO>92l_)1A{Lc)$RGE>vz96OX~`OnZ<|?FgWnoZkn`ztv5ATQ%?(1O29-Y`G9ipXbB)<#~;UfayR(3-dDG{2*~T{%N1}qc-jvG`YL8{<gVfe(xcGkZ3mSnUHD=th`c<z>I)dG-NjUUN93$WB*^a(SzaR6;BOENRo`Q|4hw^|+mh7{V0JEYFb2=t#QjndE2Ns4!apb&&Ev?8?Rbng#$wlV6HoMN$>B&|#hV|ZDLQUDc$Ao9QH95ta-Pgwiwg;q2B!6C`A4SBxHeB<Js0EzAP-L`((@)W<%C}5x9D{*2F#Py<4?dZoEC>0yJWv$H+}RbGEc*DrzvrZFNZqdBN&+@NCDUTOtzkM(4KRx9`_LU?F=qe&LZgJfXRicE$uFIvcprgH4kl6#39o@PU*~LB5+nU<c<snN<PledbFu~`u6*hTA$$P%QDQwHgWnb&39&W0`4?wfG<U;S<y>H`HO&nYrKCl>0~2ajmr+MG}}t7S7pjeQV+RGUcp^_heYN`Sviu4@;+uq?OoLb+ZdPBlMt&j5{6eGhv+$uYb>@I+|Ydvz_<HQ?KV1v5Vt}t3PCGuz;hbU`nAi+^kDP%8k7z~2X1@<eKAuU%3ZKtP9lK6iPT$@f67l8Qe0y2QdGmiFSnmf4r4-o&(8lF0GsnvP-7BDZ6J|6AND>FFAJN11=HDM517uEvS1*yv9{}u!1VGniB!^em~iJ0Eo!^q%}KGZlxiMsPgQ)-yZg!c$~OAYhE?$jfu*H9KN>*?FMI2;1c|;p%A?BS7m3U4uV+w~nd;e$B-aGiZ_*Qv0PB!!%?A#RJY}u7aTSl?&4}D<z4>~;UXQn(-EkvK@>j_4{aZQvp8v{09Esc@`Il5h83G=7j&li1w`3}=P+Z>Jr#G`Jy#!wFB$z1vQVs}G|1v571OelTr>VO8BO=qIJZ;Ac;`0%(f+$$KScq%+GC8rQt7*ifc4oQgb1|WHja;E{b&S^4cYsj`a=wpX1G-a&?v2t7f?@lSAE9A+L0hN-Vh4gq>H)hk1DPLxJ{4L1jUp<DRO+i}Vo$akvds@dQ<G%1aEUmV4)7B>)E2c8%6^YeHWQbDWN={h2YSZHlsK!EiWBsghf>pc&>P}P{D>NH(nGcMQo}a?P&5=1sWnH1Lx6-WZL_<YgHfORw*DGTUxH_6!l7J&wjaV16EZcMw(YLTF049n<R`YHcT$ULgmqhwCYipgoL931+=;gAMo6k>74qtMk-UyH{v>pP&#KUFKK#4Hvp*&vB$Y-0nJW-zHSZsS;<HZgAQrhQTG);HMViplpp8ckv`k4AQIk$v;sQp^VAvoEy^>9Wv%*1v+DaEtL=3d{-;2u2z>P=Nr|K=!vP(FbRw&(7+#vjR`-dHitiBX+*+!I|uS2Ja>s<Q54EHO0Dx-}V73%O=;+9~;lb_sehQ<y;KxhzYxS{FcIv8<z?zX2WqLL5JF@ue`SODrIY1IC!SlY1I^^C&NLhitgHDjro(1<o5^yaG_1nJ+fYdh-9`AnpBhx%-_39bRu*-y<`h}jduMhGv*2AL<ys(!D56zV%gR=w#m+)HT6%EUhru;HjFp7i>%Dpl)IffwJDHe(-!QtjQ>3_{>H1`?p`^?y5@?Ldbe;+DwL#$8rrS=%z@5YIAu^^eB|A+{oC3kr&Ao%UAOq#ovM`6$IKj@J?%ovmy%Km3(l@{onF*6hGlvgu132HR+Xk6!D45mIQ(XR37wNgLXp{Qv<(hibB;{m+YFa7!4ig!COc<^08os8>*WEj}<H^dGY>N}ATRim&dpLj`PbASKL8v{oPq5|X+oScQfUZqvf4_bs~My}%Fx6+Z~(OfihsOHu{k6snqH0Bv=1@smXJy_>ciGD!ocCGrm7(H3fsb5Lw;jWW(54%_}NZ8h$8*H!_w=s-pb@48(fY!uPgZCiU)l5WO6PSA32G0AZQOobWH6x#7f+y~ii;n{Z64B)?}UqO`Sr*UQ~GarAAzUh^-O;u9aZW&XFd7+uHAzp<fL8fEq`^~mL48%;{;*fJ@=ed$e7M<^Rx_HGyr*pB8p(!6}>^zG9b*UQor_u@wNhhee7z%Sg+MInNW?I@=q)7X)hE{{<Zz^U+5JdOKt=%BX+;2m;A%?b}7Kb84N%NhIz99x!e$;9z->ZN^*Tx;^<eYnIMPDsmeyV~H>*|xh_ZFmtl}bw<IrZC56$p0<ucGS<Mx|hsMM%D!)cS|)>KQfSpU<CyxFzpSMbA<nkZ9SSAa0Ejm0CxUl>e))tTJoC@jXVsUrk}HQJv?L3zG2Jep1C#U!!}J;Vdg9nl9<8c&=Y?nEdT7iC)V@(qJneDdzsr$nq_!u|p;EP1fIKIs9I}nhuwr(%gS9<8E&AWX-h;dHqEdin7q0>dMNf51nMYdq2UpweAo?**<J2%tiXUIfW$4bUPp`lk8{Dyd9M5d}KkYeGz1nndyt^+eB9N7xIyL`~U(~neu%ws6%Y)I7q2d5NJMb2yR`@KsIK3wCWvU0b~KK393EL8bw^L4QQhN6tyamERuJi18`K<>o$w!jz~(1tk0TS)Qz_s3w9zRU-V=;YwI*gdH36!!HG}XoNnomh=oHj0EXgGaG6f0fZ*EvZ-=?HckDY!tbT4Me{(p4SnKJ4My51DgZkd}emyf$(kK^r*Uh?9t8#fk1zv+m?w`4(3HX>7PefDDx55g})CVE@R&%we$j8XsoGy&z;vL{LN3lvzy-9)#9<i@qnh5vrvXB4nsbRSOPtbjOct3TA4U4bUQJQxZ^Jk{Hv_WX8vW93B@$z4sk7c1<pNvZ-ZQzn%>jbTdEHpwzu$tH=CT98|Nu79Zn{b+CGgs15IO&w_#u7I9#iJ3TNndD4ci@Zzs;MjQf|!D&YL`q&Lklppx|Q3GYxkzuYLEWF;mpyS#Z6y_bQZDJw@rr`b9(|jG60rkQyySVQfyF^m=c#}t<T6IN1!W{lrm+C+z3000bq1sL;ytqLjat5$?PR2&rM{r#;Vv=p1Hd=;+d2j4tr_Q&}_<rV^=22ZhKYHu6<?K&+?V$Vl<SpR{e&reC$>ymiRxan7S5`Hwtr++Hwqy;zd{4>Y>++<a~1$*=Xs-R+?k%&<T00s!0u1r{U^e^I6N>{bua<=dr5gyONBl<slO5RcU0%h9smHZ&tz|ns%mM^M%Bo4a;gyLC@T2TYGM4&XUg$`P25kDTjQjS?#>qol?&@zH<%rHm5Q%(TEE7UQ^<tDQBATMmc)MIFg7l#xMj7kOB~l0AdngP_)b^#v=s_4jcd`AQ%=D4hanK2s?%^n1T;=@Sx#`F%hURDj|Wz+2lwh5Jdw7hOuwm6*9}~QX*1qGvbX*I{g|_u1a%qCDyIx?gxS%tkUCX>o5mWLImL;5`tJrDd;4!+5rn*%D=R4X}^nZelF|6-?aAKrQ?Bi!*8;B6Z(uy<#yS_@bb%T^JIDh?$vr2d3S;B$y8VetEstu$s0N{btlH`w>KJ?Ul&3P#gJ77BTyn&ZZ36}S{CJX0;@kq!Sk8wS8IqbDvUkyYnR$sp>nwdL8i}TT+c*WE=Br2CbL8wBgBzZI&RjSbKG02dlIb$herZW6|PD`a{m_Uo~O-(B5P0r&6ScKSZnVpnpOSQm~jOqsW<fmanwK2kq8+8_)#OzwfSV5L~}v3iP|BHvV8#5(CtLRT&{YAa9MX)11Nm?2}nS<^EW|YWT60TJh{-@pmc#G<UFH=2o?AJU3j<epasshLmc=Z2r3Y1Wco1XXq%+rNG?E9Z;JcZ0z*QyADhwBpK(|2>jjf2sKXYNYyH_|8tRL##9_yNsJjpjE)d=+lgXVl;PC99OX&SYBs@)z3Zkg`(NkxbV%tA@wdo&~+t|OO42GDGW<zY-e~JjT<(L40n8FrtZeI}J?!Q{0d8>W4iiJ(gv2sX1p^bbTX?P7nE{%Qa!oUv@@JhP;6H)%#Ly;xU#0wR3;4Ikdn$GK+#kcf1b=bsi;PKKWyH8oW_EgOob1C3<aMN$#=cPPe&|r#RB6-lj6+Hv9El1{1B~?%zLw6O%Z7`{lYonUf1=UEnCNHyxF-nFG<o$KIbn)G_!ZykP?CmPV1}vloAb;ynHM~ex7wwKw>pp-^0pWpl+LM4}wxQc!T;kc&PA7z$!C7b_?^z8F?YAc0h9OWj5?OH3v+nou$g!J5qmoHbgEeE>;_?L+;pZfC^%$zmk!A~=WaAeU>mj2ZHwE-BiR@3r{U6$*ApC9guZ5Y-lnd8_*y^;voiBsQSYK>O(wEbMZPYV&9%>?6A|yI#2f4{Wu4c;0M}-r&?d=K<5_GDqh&i}ysi;G|STYe30C$W>`GzSCI>uOU#ecJ$<=QK|Avm|bhx@nSbudA53(W_5m%F106@UOon>39Az)SEEtlproX6CeQ;BDbYMBuXtYIyin8FT=z{)!2X(CKgY|E1(qns024%Q7VpLr7@;4T2K`|BaCX)r_q;qBcFLQDkRF8c|t(s3hb0A)~2^neI~CW)%qmrL-HI*QnPO^Qp${$^?K8?0v*k;4YklhKVNMQTOHG@v6q>4ZdB1L)6a_k4a%?b8QP63t4Z9ItEJXFqF-ce;}kr^gtD)gDOfHgVBZlqtw}*(s;fUBMYsaK>7sZe1O9iMv{pZUeRhR>UzQAD&pMW*1}iT8as1wc=gt=+6@=HwdtzYI%iO8M~RLgI3tM-*I<;uj$~PzXH@tD65t#aLubZwaZ-J{Oq&EDN_!|7m+0nD9^9=7lr(<fV)Py65)=8+gfkwE(E_;+nu|l1{vQHiOw6|k4d%XhQ9V!-L7F0H_NDCL@s)hrc{iQ^AMU#%4z}mla<CGPb0nYdzH@hAhi#IXJz!zjlmGgBaS9(A<7cxPqA<=OU#f}h%4p?ONz-=|FM8BUTTgnDM0e3LP;3235*Vjs&=W%yJ(ep_#-Aw^;bPE~!Pm-zRG)4lI!uKKzhbN#p?kAXyZfme4Hlkuo#ke>LOjv+W1%kDhSHI6)LtpT0`xHg%DfmMEWnU#8*^2VbE`4;l>)DAMCUGNIR~<zO1&m+cUM+KcuCrdTBtz~1c5NkL+}CO0XPCMy0*SdLHFI~SxUO++C_&R4FhiKiZGBM!axKJ6$S<-Kz>G&Io$-m1z-w7#x|Az!2*y6Z(>|iT_LI~ZH02~ud%x8_YJ!re577veiVez9ZUF67Lf1Xa>=l$@=KG9P__=QvH0LiewPlNT^~Xin}e9gD!pvxy%>=HJ2HQCm;O$2<k%tE@kNi^O*L%z7BYOx&%UhCx$C<P?XSlvLBO&sE4udOqdpQC|Bf*RXCcH$j3z;ZOB{tXWCHWtq~ntgyYN7ooPD%P(-Z}p<R@kP_+T?+DPLoGO8iZjjmMqOWF&swB1uZwFX`rTz;;hH{0RLa7naQ>pCgR#&aT-)cc9{S&Rs2p|E>pMYzN!TCSjpX;$b4;&}Z*<_8`OfT0Z2fgSoteG=PMd#y*}nA?eF=PWbH*n|&xo<Gs!9*L)rjFGDY@njI{qX0xnm6@b{?3F6t?JJ%@twQP<ZpKJF|vE%M{?$8~80DwUETqUEJow~P3w*R~Kvi*?I%U&0Z#9o?-GCe7Vq?wl*dAOR~)G7E)`q!v?vtWHr<C`=0LZ`H!H`jXNtmSpLmVRT}b&oNTI^I`_!#W&C({QAYD6E+RU&7I7h$N<-tn@yoG|eWGlATj;;oFA}`xn7pTpYN#xX>5wy1j1@0vf^hT;!&lw}syKI=;J(G%iua<kBA5qZEA}8+SRX3Z4)C0d0IH$TzfA@U~94R?UfEP6cgUMyn<gbpDIqQYzK&qH4Uo<^RL?mXa&~QM}K6CFJO!bN%kY2;IHxmhw5}kCN>aJ1RDG>C}tvK?gaqzkCwHhumy3g?i6@;X7y7kMHs2v%3d7-~C)u2_P6O=w5~npSzQe@_vZBe%zjO?<b?iD^d&uFZwfN=g7V9+fnTtqj!W0lsmVR>{RU6u5m-E**S_?#t8dCNkQtp{BH^D9rA8>55`787##&Sl+hoZbCmN56(Er4jal-epe!JPvJ(C>b_-P+g}3*QvGu`AKOeoWipDe~AL-LDKH9CTh5_+flrSa+1$_UO?lmra{>*!~Lqc>M9Vs<)gq-8&yD%=Kmfc~5?@pC*f2vQ$<CD>pqiY$^D{Mou9ww@9ISYSFsSOLJ7SX$V+%TzkfM`3qL+5QREVd(EFzwE=lQ6MWV{0i=Rh2Zl-P!#$^e4Tu6nveDKa3~K$xkKd{hpy>B+1X)-{XIG@HI1*lUulS51m8j2MQRF1~!-LoSet*sE^%GIVy0exBvc_Il4G66-ja2*a+RVeh&QJC3GMEUlC)VN@da+fyt2J!UYKttvtN5ERFU2J4eLBB;wPwFCuoinj|F1fHAqiyAn1*XhR&lI}Bv$u#Y9OES9`-iXzE%fhwBWY%1?(MzsQ>Q2fI{l}|-tpk*I-!FFOhbY$vWES9y_v^E<@g;I%3=)5Wt3X26~Va$EvYn@#dUCL5*s%Yv5h^B`0Nt!B;Wy0fGj3?sR%T^wgc9~OJV#ID@zHICzwAzWNhk150Hy-Xx69iIA_H|8khh3VB4cFYMCk6}{C&J)?!!|<+0|pE-kBhIZ?4<1W<Q-|5j<uTU0)h70Sd-ORwIUXibT*L<)36NZW$m@uEQEUYvtbW&_C%39G*l=Ny*SrSLOs1}oDlDZn8OrW%fu0?c0Np&+s^~klo%i(-!!mbKm_Vq3A6lE%_6BVCNN-=K<ooOQo%qLuN%(}?YRbBWBdq60uFfq7kKuJX4nM;ODc?OdO$Q6j^;8OCla6<J)R4JTnHXc^^7FFzxt%sn2XP)DVp#x>Ai@dx6h~~oepi*oEd!4Ce~SVc4ll)Zy2O%%xiKz=|CYw6bv9}a1Gc8943Z`isx44@+7bWC=|_rp?&!Cd3-*XMue$wyShxRS~ZCrmy3nPs;a&V<56ofEz>Bg6w7K<b0TD6Ep)R5IIl$!1tt*`9EjLz5zNkGjR^(@e8d5&Vtzo#N+GB)orppm<Qx7`8F@?^0W3sJqPcl+>)AouEkq%ku^g(HJDJ+P0gjL8|Kq1hqNeygt2XRKl*uMv>wXJ8;-r<{+ziRxM5@iB{Tsy`d#a^LpGOhBe%UR@*DGCwdumom2$_Wan_U!eVn_We)eIv{UF=_S2Q$T-x@8W!Y^x1ZM9SVQaa`<T!>-MR<}K`Hy)Ao^R>EcOQn_1so0dnD)s?p(WtMPSM+mgcQM!PbG(0X%&$SZig6!vXF~7CA%T3D=d%byiJhRGVW(N%#*v*fnX(eiuOtg_;5)z8By>qhe<#ki@wH$|jKpZ;)C7?{^o5P71D1(Br^YBl#93f_olF3xhWyoP>WKhhEjp+TwhR*CTG(QfCT^h^)NU1P|ga_Nqz);MoY~82Q2ve<*4wBBLvmNcI^0F@o#5(K~w=ZWYdSRfwrq2Xr_T#^>aU_m%DoZsfRLbB`GBG@uRm_AZQ`D?*(7~`+9-s_|<|;>a7Kx8d>Tpx%-8UC`2yc*S6=BDmBx12n(@YRiM$<5jhHvgzWYTw$#4HH{Gg%X5=?$g(_v&TMhGi=U&k$dhHLI$!l>I%ViZZ9ZnuGGbGZeaJ!^zH>Mv%=8>r~ODX)b%|?3||Q5wVL^X!BNFJ4K+Kz(`EYM$_s#+g{aGh>TV!m6blZM1w%xnfTKxpNfQIS_-krNHl1I=H$;#4ij|3gk7DaPhb=mn<yrlS(Au~1Pz#^sN{Bv(h~p!Q2-nukj*19c|4xQ7!v2v2jn5hRE|ugBsnP{4*?B@G7cak!2kmQFc1tF0AN`LZ*Pc$@c6crmJGtMrAG}yOfI$KzzKQ1gzdm_t1kC)WLk?;AjLnz`m`fCCS{t31}Cao7O&SduUM}wu611eg}U6D)t0w3nV~99tgp~#F#nHC@SXue9hWvz_Xxi|KvSES?>4aS<J@T>Jno7_vBqsaxWs8|*5@8w9#{JcoDxHofy^=>vvYI9>p7ePPEyoDzsx&v8P(N<9jro{+=%>Yp);lgxpR27F6;XHGGBRGxD}nEa@b4F<}TU-(b<c7FH0z~<Q69B8o7r>-G-N>`^ri7jF+ucNQ?yLT!w9?6hwKm3Q$7n1jdMOMF|jVnYuVmSqDcpaz)=(-{u_!MxsOceg$&#SXAtSTf75u0fx=9NbO9$7y#Kf!?*S4CU;tW=@TOHZ;0veCfX4M>cU>L=CtW<YP0ROQWr7|0txp))k$phVbgIpY~fR>^hxrEVoC=7sq4Ws&<#gwheej@XFW*E+AQ*oj>#rkU|uenQ|M9moQa-}n_4C9w(P4BC8i|AK}9%}Hj0Y|HBd5H-lYA$+Hd6ArnM@l@X1O$_WHmh|5=T!2Me*Pokt=aKPgtdF11Y|p&eEdfCo*^0>%H%44{W~@kCcN*mWBb>6G~D>}K%XCUVJxhma9Z$GOvM^xip(R&op^z0MMSJm4<o@2U#7*r2d>e}n_eDdfUTEwFzHq$4v!sMRI|_BGL&!kjFDp=0aC8ZjHI5i`2u^9&)-n?jh|Tn*PBP8+E<ceiOxR(6P24C)33pzQNUQ7hU)MPB<vxscK-boZ(37Ae3l*AcQy-S^-@m+S8%51c&1^J{tg$n_S&(guJC9$AB;R`fI&UCy|f^wK}(AdL={MyBuIM`V9w-;1(*Vwlh1C~zGm^C`$cWx<}Yd^cUl={_pX|ABseDZR+-5B{?}t^@JThB_$%;vTU@icpZqSaLn_VhbU$6~C&^WdZZ=grXWfIJ_a2&Dg@MP<^W$<wz*98K$F?29n{Fjf`4xWq_V|sxS2mo3z=)&@0DSEq$%md@UujaGnkcQhX+(#-t;fQt<P}$C9O@p`q0pD39ed%B`|!uadq%PJ6Vv@HrQYU5l=ypvR!j>rM^OT?P#n{wqDAnMq|yPD4V?JreiZ{jgPLsCf5kjwGkDc}C82pWb)mkHi?<BMBGY@&paDy!x`$A!*}X*6yjBcz;wNaczLQQ#i&8QtTkL7DC#%pJXBo3|-1voVp}UL`A|;Soi5F^#C-}c>*cb**?E)ND-QId2Pu=_T^<E@?~V12*UFr!kSEPX1lV4ukjRXN#5;@U>YI4QbL<!xGfaVD8#y=bZihYwMUeAMG(5OBfj`I1`Dyd<tJi2)ZY*I&U0Lw+KwY<s*ulepUa>yJrnKE*cYzw&qsQfk~D7@4nUJtu_8FiZjaxmF<Cmiv96BLqYcL&4p@vCPA?(JDIE3g%P-mw90}0DKI|Bfx4BM8u*bl^E_raSI}6Y74xUu)bO$2crUu2V&5i4=tuXc2a3D<nqJWUrD%X+%a0r(q;={pDE(e4SG3axA=R+ILDnUu4#e~}QGkyAvU770%@<KIWLmK9STUFfUk?eJpWr<=4`MS<(AjMf>X+K7dS{9yn?x(`FS;l=e<P7Z=AQK~b+0Z!+KvJfFt?$U<mAAMaNg?h*82&Xs=vb_ALLhZeu@Hb6dp>wV!6pQe8bVkd_n2qoi6iuHg5L>K0r`^^Ym;k!A8jd?7g-ER$(M_h9%lLesDEz}Kt))gvuw+vA$kG#B2zRP{O#l9Vg**OzOu;FY<`LS3<{J->*lk=?7a*JtRwMeuVQ3#vY|O9tjEdx7nf`;aU_c4wPl(OM=UtOD03V<lNu00=Xy)gXgtc(oqR+)E9h%nR><jKxDOY!8<wMGqaG4UgW=ZYFbwNyK}AK`QEsv6K-N<=jaH!F<NLZl7d{hu&#iHNL)tfp&`4y?bFJ{Uy?TTwV;(9e8Um`Df%^C06N4wO7;ZE-%ab+I)91|h2QylojrQsYkSln^GVV^!22)U5{F}G&NS{li$T7I_jNjvgqs-kX&hdq(Zjj^!vR=2xHjI;ypQb9Oz>z>IX;!C{yq>NH#vlhdH6S{X0<k;=Pm_R}mn{0!ZwgS{FskM6rz(ROUZ7O)IlxN3QLx;^xt*!nQo=E@_}ifd732cw?A!WUThRoWA6a`;(tS(V!!=vmKCeJSg@a9xKod0~nos&i-^O+#&2=ZJ)^s&R66uCD%F0LzAt4%Ksbc{ty;rbrAh|8Y9ZP$K)Zvk22Ia3r$V~(v=EF+}$-U?48kYn7sn^nOu<j+<7x}2T1zQr%<Pg9}CvdZ4-?OKo)rM*rDhb9%RQmZuGeXHW1-1b<G2N`VhzvNcC}OPt*UpOx)YCY!4*DB|#*|RNCcZ)vx)r@#S+lE<aCybtnM=tElyk;B&F~g2GvjifQ{usX<_=RFv*9e>?}J$FZugn+*;rX8J6)YjQOw(tk^Ndj|BTxCdqh4cDu+U5zejXLisHyjG?%wz+z`>VW9;(i*XbQwWd8WB*K^uE{0UdTiM?Qmxw^@13BO))Elqp5MO(rIcM>P4hB3t5#oR3grbVI_Buq^$EExa~)%@i<AF1*%g9s-ET3zjIhO!!+&z0wCyk3}J+U#)8Naft;o-DT;+g|qfi>KWF-{a(VeC_T$g&P4PahckVj_Wl|_Y1kOArW>wb0JQk=;*~AJW_g9u?yl>KAKSacTjh~BcV~azrMbHvRQTOQoN&eU)vMc+e6?ktT}SbAA5qZ;;51Lx1fs&beA5nkr?W!?Lt36i-(TOXU71s7XniPm_n^y96l{)?o!DP*!Av2@(w?VmO$+BS>RE_w9K&TWAOlHwR2#IpWrKwr=PBA^P5Mz0;}0|xXJ1h60Y|3ZoQV_hODVg<eoOA*#<xZVNp{Gw=3)-qg{Ynj_S%lLD!3&B9FP>EG;;VeOtSMcGpgm(s2m@1UibD6qq9bJ#H#rbK(x2RRYDREcSUmke4ziOeCrqc}DN+emo_jil~hj0#aq}*#+(5I`|+)wX!5D>8<E%J7q)Si1w({>(n1s3_?^HV0)<J5sMvd7gLL8*^nA{iZmi1U#qo$Pz_$5SEpoaxBDDK50J@KG(a&+;i?Gc`uXcI=vJ0r!L*hrT#HuhuVos9GU=><F1fsd)ablDPV)UEM1Y|nI6`naXv>|}jNX#Y8~Yv^d8>&Ys6H1$aL<SFK`$ysQhPf!B4v;};gVnGIIdmPLOEqMIsQGr-KgP|fn$=ix7`i`<_m1%CBAe%1JD&3(CO?HOv%febaiT;N!K|N^}KjR9qKj}gczv^mT?T<?iHE!V)AETF16l1Ara!jGEsfJ;%(bqx;rbHBA)4qL7^XnvkYE0|Jwz&4mR8nzkfrulpw0b!&1uiL7`6ac-DnouqP&MzM=&BRbNC_J?clta{2paXiNM;t;TB`I6a4806xrA-ObJ6dmv&<I&3c?Q`B|EP{I*ps|^|fwEe1}h}Jjo1uRqRflH|ZWyJPIc%Vr>1qbpFcu`Sn58zNwNnn;XTLLHT|G0WOu7||n{380OR40tDgaSUCV>E}*vQ@3m&Nzr%c{=jfyAPW<?wyuHP|>U~8a=F##}!dS-|_<koq%5M&Z*xw=rD?p=>4m=mC#G|5|-p1%{za{FdI0_bg#oaukbMkXUUyG^Qha?W)yp(6gwIsf!?j2fBcET^j1#~Krz{?RXj-<kYpY*B^0_cA|v*Ax<h-)=F8Z(Vb}?GC1y}HxGHbXW(4h>i?&W8@w}MAnGYp1@ut~u*bdPtNz^F|_%83tb>@ed9!ce$?Eu?5FE9jMNVqoMi240dMp=b%u7fqtiW9nDEFGf(lM*t@-w;$Ep*%Pf^<MDeCCqeWf|{mCGrCw|OGx*R`Y$8Bi?1}9g)}|N81Ex*_Rd+g1q}!jFz<e{g9hfdO(z`XeRu;aXbhZ>H8*y{^s@dKKcW()Z&%&ZLp9M|0B&-=Pu!0-U9<{T+A8<NmUBr^{88aa<iNrdV*_n0)O93Huz6alV+88rPnTyAG22C?Y22op6*JvnaWCP6*TDgxz(s3yuA-bzePvt7L_7Qi<yxV=d)?T#-^q2vP7s`PUPFKZk(;^hl*E?hMM%k@BdUzbAuKGfu+6qd+bpsssR158!0dO<Ppj<@qbT1IK|BRM0i77sU_m^W_k}s^OEJ`gD;h8_4GK79HpT$PwdmLS=?)LYLP|hjid3&w&dSVI8p{p4Pb|EPHiVjc?1PqXcTKT*Ay+s}T_hp(AV>WKm!OdTlg8^|HrnjI0;_Gqb2z#;b)rFoIkG1d-t{X{$Wo${p*F9m+;k@OFXhYpdk7`ne>3(}0LBH1hu$|hyi_(W>B?@nKJ)zg`%S6X4ec2biZUVsjsi9~edY#P(RG4-%8Ik6NSJ4)Sd_Zg4Q~!Jw6Q+z0o+$O_uKCp(bo6Py{W)I;h>uRr$E)7Z9cY&{Xd+(P*0rU*O7FUC|2oSL6W6F@*L`ct0sGqZjU7asG5{s<989ntDfDdMe!xlU#9prp7em^q&rA+Wsqek*vX=SDzJ|j&=5g32u<UW1B?w(OI(6IBB2%C*@66l6j{_g;2i9*Iz}9Q`DmObX5~3fBNKuuOMJeZqs1uR(U+=>C*QmSuLVgbM7;|e$Dc_KRz&YsEqsvRpIYk-KWk+k3gJv7%y5q!%H&_+ki$J~6?z4x#XQ9mdunuiPU$sMNd3C_{j{|ciXJB-^ybU-t}mV|hFNdc61uQNWDz&wVPfzN_E~`Sy1JE<%M`TNHsRc>)pVRC3qNB9;DLfTg#?Q{M42j^iY}yP?Fr>z2_n@yq&+G!DKvlLsoEFnoC*{a0wp-V+73YgfgDui-f3fow1;X=qmXO>cPf%B-*8_JvzgXQ8|=S-@rcd>LhzO>+TiIAvF}zM&KcuDZ8yzQ4^V}kxBty`r>^Ko+AY;ZW%cw8d*Nr5`v%rJ`53?T)`^Vz+5dEN39s5HaQ}7q-e_+gwwrfx!johZZiF+xSCai+-FW<=ju&6)3~;ON+M7V5)YMKC^`tC)x};@984h6?Gzj&gsd9=aHuzjm+zNj9-%v(j4N}NJjo4YeqhU`Q9&Tfv_KFh@!o)JAU3LL<!!`pcgh=onmQNVHKah67;Cy#gj)3)v%W7NuwrooQG4Xrfm4d+UXPB}FiR9XMyk?vqZcZpBz4nN20|73plKRc*ptQ<fOLl~%Pzoi`oCdJFQ!N>*ASFc**baxDB#(A8wtIYYFixdL0~ZyPg<X%EG4qLY?J;Ho0AsxUp3L0?AUTvv>M7$&Gup~q8Zfm+{3<?&#$d%6SSTHs*`Ami1NUST4U0n+r6{=Yphp0%G5M;N_>8`GaTczFBhxWWTjZ^Z+bd;<j5@1ez_f|rnRFTg6xuror8~A$MxKho%^t}{yi@A-4GM=am+kBkA-GeAk2fE6Vi_c=r9iRT%=t2aO7&QtsL}8imGJlPpg`oYWpHs{ikTOVGSy!d^6mxv;$3u#Hlt*V;u8(RRqpT}WCW96S<4y^gKkECX!@jUk$ycy7v$xecWO|vSt62KmuSgQu4+p8liN~x)5BL+TB=(I4R3J>4*UUXt%$imriBQS?}`oKD2lW;nUSmJDwNK?LMhdo(VZ%wC*P^dSCWXdldc#ZU4P*>JZhC5l~^2hPaMSJGv2gGg=I1263%Law5Rv$2eo&CIrt<61vdd_U1X(mmT4m}()j`oTCvUlV~>MH>n@JV#J-C6%vswz`z0taC9>5mppY;Ml5&7ann|?^aw+Vj?-l<F?kAua`><f39>OdAp)mU>Q-n}ZbF@1sCg_l4(y9(a1vZI5yc~qT$hjce70T+y=%n3n6*Il^o6FX9oJT0$fE^4t>rq7iSDI8GgODSBJIC^B=%Y;~PBC*^fg{su4jt+WL(_gN!zjNO+-gl?gwEPCjzn3~lClS4@r$<}Ke(jdQj%5D7&#lBeFu?gA=;&+IYO10RYKdo<gkb>@$KUL2I*v1lEoh|m@s+!Qgx1r^J7Ryub%v~0M7ceciDRxj0c&D+He)QU+LBr1b9xR&awWj!2>6i0?eM->cD=LN&bRuMdtErQ%%q-?_Z2bEzlts1uA`NJhyo!kF?)9qt#?fR=J;@CJWOft4gZUxI?S8&^*qNF^QjoU@)H3{I!X`1lS+`@hu9O?1JU@8~N)I0Ud$%jiLbwb-%pO>6HkOIrE$hvYK9a<;Elo@K<~d#($RMwDK9?&9CPWdfVo!vKCI0oJ0t(LKQ#-TJ@<-UkVh>;_995lshCfDQe`;;>1+@3XfS+%LPW6-{yasI)rjs;ogt9DacDsa9hu*`bo6%BP*}S6vQc_1NwjvUlJsChZ<_3fL9R&gu;@BIElJl`<xj#Z$<yPOd>kR<qS;_ep()xF=yaD%#S{d&wO1=>QWPz!9JexQXYo<mBpcjXRf`j*F>y7bv;Rr!aAeD?cs&a{nkDFjs@wafGvg?MkHdxJR@zAWZ01SCqH^gQ0-V3WfIthpYpNnpo)o+bRCC9u&c?65MzoxY@fg`U6eS~F~sMNVONf%aD)P5sTl5Uh(Q-iFCzLeE|P5j^uz7ouXX^GxUYzg!YGJsC^PR;(o*fvSp6NFL4dsFm~T4&xQeR_49g(9K$7N4CcTRFT(hmkTKupzs!Wk?9sYS3k!qwkfrqA|pTV0xDRcJl^d1u+Jxrc^f^<}kVf}!|T3%x?anlDt3V!+-WQyL&Ha$7kS77PzU+qDCVWgavj#iY}G;N^52FuCb()+~mW3XZ41bg+#%{Euhjtg}i$6gf&6P#kT=U>A9A2-}d&;xTEKN62U?b6oas6BV(@S@yA@m5gp*IYt78UvVMwHOSUhsK0+mK%&r%QZBP9KBJ>Fey%Y0fC`r)lV^0A=}083#c%UM4}LQoHY9rT||#me*MuJK>ND?UOP?(R1k`-mQ6Gu!c;LGmBw}N*PDVIk_Do@DDuLuNgJFko9w85O>sQnsT>UaH4()W)~OX)qg?7&Oxgg@B6!7Ti#0xFqdpar3_;kWGNh(3IdFC4(K2Zd_4PpcQ@x&QHCQz2!^eUtC+tT~6Z?)>H7OR+q*j-@pu%oLVvB`5xcG^eAW9;E_j;-A2T=LiH=m!c4QEbLuXmEjI%FxUi6RX%YzPm@y|@e)!c?LH)S%4+=%hH-3Ob=y_U*S*Qm+L!xc9gdSyOz%?~4(am=YOHFEx~>#n<{F*GT_EHkcoKx%;!EPC=sscbmxsxse^yPi$+2{NVg`6G~t=`BU5Qp9o>Whexn9t^##yZ}7`8<`YeCZWAzai3ti@@LBow*5?>4X6fZEqOEY_0Y)nQDL*3nCINbS2~v^(I#L$ktz2UXznC}N?PwHh>HYq_=Q<PYx$c$9xUv1y<hl5AJTo>w<||eNI8(UwH!Tdlr;Uc_xq0weet0g5$f;|joFjpLIm23{Pkx2E1XKE@F$<8Cg1svQhLHhh#T{_Xq$*9diiR|g6PZ9MRT`ji`MXB(D5<nhCxGBY@OZP(;ugTsZM^FsZpHBF01|&(h8C(%zN$Y0e8x)u<9v%n5KBPDxvZ+H`{PC387fI*hFQ&u^@cA0?`4G8of(Y^6nhe<p~iri3;mLjBwDk6QSE*3j<P;4u{Fgmuy(xGO&Gj}-43U9M0WrfpWf1XMNw^@3|OW_5>G@P>>V0h=nl8~A%^hsqHUI2x^_~cM(ut-6cRor(+7l{!LF>v3~d*8ua9qnK-{jvH|M!SKw$17uEFus!;C||O%q48J85v>7&ajeB11%lm-aM7US_5jI_%3OlGtjXA>D?;J*1^II8bbz$!eF#V1%496XXihpWSxI!So%^;}K&6?e0hTvF@O~@SHIaS~N!S9$<Y9Ak$U3Qr?%t1v=tTdwIs{i8u@5K!GxpP?$jO7eS(khi~-ak~a(zdD?wti|}uB^bsb=7B$mPkl0iHe6aFhl8&;0H+rmpSUM0b0LcrdJTDLzgHFkke3mC*pfW7~GQw6pUKoQOeaDsuGqN@X1L=m~jZu8`HMPmv+R}s5dP__+I16r0G7(~cw0VOarDv~v5%$5mAoOi)iI%GxKF8HXu9EG5-=>Wa)nd?PIfjzt*=~5xMqHdocimVw2d==NZLj=rr4F!_4yD7=JwK@~iZwUPs7V<ml=R@x-wFkxu@@^7l&UO_7B22yUj#Wy0DkW2T^ED7gOfYJB{uyl<NgzA64<F{m2D`<BjL)~I{G#DA8qMVxxELGrXY?g1OZ2}^uo_55N$O&L`nclyg#MTuC^+f)j0fhmiBda0;o03RpkF!+H2FSARp1%va*-Sx+4%NtC<8gi>yt9vaYexTvYwWHsFL6x=YC7&!>uwPpX-RTOm?+VDM=Ucr(Ingrs_Y<V>EgUO{B=I1o}G$viiCvxrj{pI+`k-WLTlr)2A+bj`TNPrGf;|C!3fhfjXVKEZwa`Xm;Cf4p6si6DQV=FxHXVlcO<R<S~D1^Y%ufIz6M)ME0JzVZp<K3#9ZtPh6boC=iSgn#Jbs1C@<N6}Lc-nE6Jec1i_T5~){MsEug%K8$-9j{kV&_5Nc9sb?WMN5{Yw4E`1F~&MZ7lCr`KMS^r{P94bjbElAxPnXYSX$?u!tceB5x=*xUUyi6ZC%(qR%KMnaQo3#sI4FP1~OPdKXC-Vsuf1AKQ<07fgOra)MCm>wB{M<=06-Y-NWR3_!$L@<g3;cq{9CT7LQiqZBueiwINbF30#vvbUWTstNV;ndMQ112BrkwYB(r>qu4^!8#|AR<cm1J*#D4qRP?(Z;e(L@$PqFLk&lTk<|xBYzKA(&QPt6iDu7TSOn$0m2Z|UzVeLc|!!nEqh-I;M%BSs7sW7Sn`77?(L}*LvvHyJEK*en@slHOyVNNuUNZXW8**Za2U>n077|*-#@?yDocCJ1&4hju<@L3L#M+zvV(0M1|oo=<gj?%6cHmP7l<ibKuCl(;LKAet+Ltu#fFd91<Jj%1EU+eB=E7GpDz0Y<R0{AZ+M7|vUG9gZ04N{Mt^l%G*DDty7pG0wD>cH0}%CVHEWa9riOg%V9&n{YS=&$5f#O`-jFuhWuqjcUKLNT{ABKXI2S)vD!k-!-f-VFg<InB{u1%^3ndQK%)j<VJS>9o*KUzJuIFtxE(B!9wV%o7iTogI#~v^Ogq&qQ@qLec=caN&)9P>~QI9kA_#f+x7M2a4I55ddk&X0&t-ZaX$`?1ng^Q7{KhV$nTi(>^<v!5EA_%O;qQGprd~2UguqMGVTU6j%z*xQwA==?Lwdv-+&Lf!RLwlXEA>xdP1@BoT$ML*5<b>W;1aC`u647B0m_w)P+fEbEz*wF>c}nW~(5CbNN~!I<pVe|0uf-?>L<<Eac7oP#dQgb%kbKpO5yra55#?lhUBal@8Pv)Sgs7S@0#cZDWv+_x46uGv$4mKPkjEp07#1D(N?#e7VM%zvuVi#Q!@7`4;tn+}Avw9MReuurrmg)bKhA($W9mgxm&ir}q%nn0xdK{4iLiro@L6d=iGyNgJN<@e$y1G;*tEQoPw%7=Y8e}~6oe9s(=p5gH+S1NB45uu{mps?Sx=V2Qb5i|>ggjUBK08;6|K#TDGUaHWPJF&p4DIkpCF04Zr(Nwhs@$7dRna2u^Q49uZdC>?FR)L3}E-tgfMRaM?Y6N*qmy4L2V$8$GZ*v{fv%A&OeisT}lpd`52h=_6s)FW7N~k~QMr@&Z1Z!ML0tGIY3Z-29H3nC8eI)2Dk=X){fJZrRO>`!h2@d!6&pkQA1oNu#mAU2U%FCN28KKlg>H)X^C7_bxym8vrgVaQ0`6@8IFH~Ege_>R_Q{;i*c5Mh9Ac@InV<udgO2#I60ibSFUDB%Ru9_W#A9dPYD?AkUC)~_OR~W(PN3fx{Q1yZMl#J8X9GCYMNHJV?X3OY$5}v0?&*!>}daHkL)0j_&JGN!fJ8~^VvO2S}#Ywnog|QmWhA#OnYu2sZrU-V+qv%R^u+@He#JV~=CV&+Mf=*cqoJi=5@gE)L%QnOCJ%?^|z~WF?>^GjZRCr2=CeCu_o-;ix&I;ivXO^+w03C9QuC>ohaX40CGjm>GfO|c5<7!I|ib9ZtEEYQ<PbSPoRLaiIbD-jUfh#lLS^G=D1GsXwhJ$R8ofuZc{ELHmuieKL$qAIkb6?Z&QK|2?n$bB-mrig*kLrRu5zH+}PtlW(j`C)CdFQ<&eri9Xuw6f6yP9QtOd<v6XE&rrzU<^~>6{nR)9$}+dZ;x}h%vZq>B>E%B(4-v%)G&V*>eUdJYTX9bOu8zkagwN5zL|>O6FTB!eDQr*=dSzG{8n6f<wOn3c}b)`ChT|`nno-e>p+Guuo7ZE&F8{vmNuuCXhPLcLp*Ws14<jh4CUGHn_b!ter~>(z_SG)jvVBV(3!=k3z&6)Q9)VY-x9r5Y5!u<TG7jn{ft}UJ@XPhwN*}Ap|o)y1<r-EMN<BQm9ckqSq$*&16*}mp%bT94n)AJh(_;8^%W6ZOt&`!B}CC{AAK4%{cNed<!Xj4I{wf>yFm6iuhd2)pRhmeVFNcRB))~h@Bk3&G;14-R1$SmGdp4|ElU$xq=EpR9(#pi)-zX6!fJoW(CO?ce1XpoJqX-%EVz8;2Ez>()F~%J$aPw!NZe|2^QwTdqdLbxFJSt&eB?pwSMzSaS=#EO4fK;aA=yv0gNWF@d&Fzep4<2qiUiXfd9EHNthEoTaNgr*xJ7Pg;f<}yN3q9`S=3(!@$8lA`el(Bs}#&?VG7$CKXFCBZ2^d=6l`^p`y$qNHRB&QHGR*$!PE7c6rUK%_Q4H6=IAhZYZ}k03EfKV%uFIvv+xHxgr>~JAc8?VrJQ>L73fMMy)f6p{+th=>TTD+j~{2uu4fJ1_+%0!f$KNCJF#GXP#SPR(L-mn}v-clQiJO1fYQt>KT`g?-NOt&sD3}^f-ScJAwllwJz=?eOz2tSRx6+l}rVJ@N+9=wW)i5|2LxJ4FY1v1Va}6+&>t3?AQ%QH6-awFl}BBA{p`)(zkKZTDWjlu`mY>>{fW1|H+gNfDj0ObvMd56I%*t<PkQ^G4D}nA3>Tt0>IkG=wvW(LJ8<(pu_jN*N^3@foj-j6qM=DLwq~HFCwD=_JUVp%*{9}n~q0yce^<IMd-(N6+FT*68ifLS4sw2MBVtft>91#BsU=ck-A$66#;I_(C>)*c5L|SY%;`N9MDN?eQA-<voH`)yS|+ey(A!Cm#K%{R`hBdV!-OFK?fsswps-$G3$fk!hYwQTW%0=Y8-<$)_+nC#n?Fms+Kufv<dD-&iXD0=kJr6>jeUlFiktP?}g)-_<*ZfEy4o*mAEn%S7<|fPTXA&e`%pu#hcg3Moj2LU<0vS3@*5AZjAamJ?}<4Tb0Kaw>Pc*`^(*=K{PX1&nSx9{PHg6RMKM+ow|V#4b6&R;}78`Zq{blyR^;Vo|eWYd#0~8JfbGT)i?7%LDG?rt66hGQINSLV4Iy(a`G^UzaJy^j?x~qgzSTrdAGX^)5cFVP=2rfYP|=O1Q-Vd^i4PRr9u4<<g8tCTXdat6oe$bX~W=373m@Rrg8KM-QV@hsHu)3NRJjie|zC_sND91JTXdAss&kl2C$r5#9v<wP|*g=a2wcX7sxkhkm1f7Zs*4ZA*bk9vLSSqR<mXl5s7LgvJn&QR%R!VD&hiAo4$*;5JE#vOsr%oO?e>MD9^Sne3W(X3v^QPgymr|D+5u=r%cg|u7vF8IZ6_{yb$Qszjpw)QjdkG!kEpTsB@y<$-GHRmLL4lp+f?M#t#&AxR5w5P~fMtsuIDG_z0`T0Ac^x)UY~cfT^($aJ*h8B&cLt|8IPZSj=&tcL>QcjsUn6apTx4i$Y;POOFjk_le}9NJr+X2}WTA!mkaYE?bCj!}{akpg3V7-cPz}KRKCwEeAi805;@E{$7w>mNBzK0sdfM+XkiLH<W_pt#)(6^{qUTvDd~K^Mz%4bmDacwD~`vfNpdhkRa?rf9_e~pUZ_EGrY}r&W(=uH{B4$@0Y&z4!{K?W2Qeq4Z$e{2YMM6>rU%^Aju2kua7PAb4_pnNuJmzC4FA7%_YH*%7N9%BDAad|E|_XHGs&C&N7VUla^mNd8jL#&RMe1Zo7F96pZB64AXKWI=JMqq~@0AZh;UZR<MvG-V|Anj1Ymi(SMAzx7*nqSlcB<SJ!|SzOyteJqETz@Avr7Q?BcboIhU5@9E1Lny;Zz^_S>SebH`zsnm|VaB{<Eo(hySs1|ahfgX7+#N{sx()C8Q%g&accxpG(FTpKLl!Em$--MlG<@Fe6-G3>M*xzuMb7-?Xs0Otbh`BYGo?*WLctY$Mo29|xW76))u?JA2^CI{kGgL-ehAGU!@o}0g*#H}Og+cc9nME_HvII(PuvZQ9#9L=DE?i+na*9KM1sa{0(z1VacrCGQkQ*0=FPe&}whSbo`BB@?TE{AY`i2B=`X|r4<rH1Q$x*!I+Uf}6d}WENnA;)*B$>sTSXY(Gm_mAqDO89+>@rqPzOkqOkv6`Jx*T$7dETr+*Mv{RhTV`I7PZ}c7mt|ToVueEmd$z9Q)=zKGf<V2NX9`4O~t|1Z7j!)o!vbZ8lUPKj%(F51rdHA6Yis&r>H4=WDO~xF^@V<DO+?B#4MT^V#mUh)6aDO1ZD~=6si;^9zym<Hzk;<gkg{7woatO%;oad3xFTsdKTwafG@Zp;Ym-`2O3LOY5<-aW3C=9#zv;j{ojLrDn=GF6xh7wwFAloK_VwFt)K`VMoPe2wOfdhIey(&y#;3A>0k0CW<doNlapXV;tS-(#^eP4IaB5ONP*ctBPgZ}Q3?J#ATuca3bbM-rxg%UiBSY?oQ^*X!0SpL;WT82pyQQSgD(iC%XJAM7J*zGO{QypI)fb)-dw4Qsf4kr{deA%bg}F@+x}X^!?roPtI?F;cES?bR)m_B#p035rE%&c;}r#6{3^>rg0ddtEjtL;#BGYD)oCH(AKHB?KCX>?0-7lNdc)-?M7$LZgJ@OY&(d1Jh-|4|z}dP`aSj!G+{9A^VBOAIts=rO00T1cVq>7VXs8lBKxRh(e<m1Mu;Rz^4Q1^ZzhlC_YrAM+gA#hjEo=;zR3axP-7K`v`#+JksG6vflqP<_a-_aSDbIJ_KSJpN0^&GJ{>}zRxaEYXibUjn+4F46ObC2v@q+-}wnR7x0{f}DYb3Tj!d_i1OQ<}WdktA$ImH*(+3M%v7)m}2b~2y=W#bM6JBF@<Wr#45nI=dwlBK`^0cO(=AnHm2FIF!Dk3L_SL#d4oynDRQak#*1-Ccz#vSo>WWuU)mH42tz=Dl^<nKCSoc+)gb1d5_ZSKdI>g%HF$fTj8h7n~3tSI}6iLRyQrT*OTVp=AT+k&s5O3|$gPT5OSl?zw8^Ul1kD4wNzXW0OpxHd;2fzl|`c3ece101NW={Iq{rV8Ia}2^Pw0d3MGVn>}a9r>hsQ0xV9eOX+_cNhFh7(ouT;pgY*L9v>V5yCDuzK7ToslM*Z$sR|AeabkvW9$PA1vE!Zu=7u=Y3pLq8bN2v&3FVIktV77I*V2{1+%S}7<GW5z&Du97xHAwyrxY<amp)1}l(5H)5ITtqOGjELPlNW{ETKzi4#XD3XiXn2Mi~`jr|W(f3;VxLt6X8U)rT|*Jy2lBh?67^UO1>e@|Jbrg1qO~+^ok}XEB0j3uUS6vLL)y_!+rfVh9y+4GvT`yd`TfNtO6DWzOwy2@O}^Cp)v;wZ>mMM?IyL+bdbSR&)urwM||u$HvlmPGx?Vsc=#L6xiMh4WYPunbg3(PQ#S4^X+lV=>)M7G#%4}Pxje^7{bIuORjezYga;sS4=#@<Qn**e2cj%e`OAd0mDcO!x7o!<1+WQ6$0W=G2`0eFPw`r_f&-+g({mlVgluWf^iA-Cqp18I5k8K&l41ROta)534v?Ds0~(6j?neEz-<`$1^pEf0mR{crciU^i>ap#4LhF>;pZrXt&;Iqo*54}&(-jwmhKG2)l^JZPQq}ajBvvl`fSn#7qttyA_qi6?1es3%81h`PI*;R%v2+;z&fkNM2lgvfXnouv-6f~aLe6$Rn!4d=g!T+UbV-koq<uQ)U~%iN48^vnh^EUD24dbGfm1m`RR2{h-Lq?P&HY?)%s9x1pyx{`~pydQM%QUz~waURrTK#w$25#rrZ~mGE2Hfgp`?GraHtPP|%g`(3(_dZ?X3$GPgzJE%oC3&Rd->w4;1Y7^KQ>J}yp1F<Ow94VojT#~_g|a2(6LU8aTVxgFyK#_>|*c>0(!DjdfHRYFIa`ehtVfcTGkA`Zo4-^jtLq~)GzQ7>OPDn8AnETbJrXdf0&_GM6sxJjPH016fWrJa0^ax&uDiFzSPBmDe~0a*X$c7scT)2t<eK*EB+oXu$P_a6PN5}Bu!IL>oLGFhatztJr5QHL3qeLHv%@K|=#%f12W7}WDI)NWRxu_YgADrQDms2{&o+2tEbQ~V*j5hCqBTdFHHIolHm`~=#J{-O_fmd#Am9odo%6grX8l9ixuW;4bXdB(u&PvO>Zy4|%9bcPLO1z{*inP*5+r2yd=pKFskekKQ}u&j|c0*6&u_(UjI9Y`i0t+<ZWD~p0C1^8`(1s=mfsQsc+shJcrL)*&`5=mi@hiyPlL9F43V=uKhrgM|g;B*CoPRY!ffPjLrWU_7|L{>fBl)Aezny?S9UDHJ63XHL5XFz4M2K}IYzB@b+fo&>1Oz0u>Q|bu~6GVtRZ>)%*R7FE%0P`4)ul3|dxvsX_{G7;vYDes_-Ed?<DSzl+!x`_x=W-=1lun@veL(C0gTG`xajh>;@(>FX!zi#ZUnbr)VggV@Fz9t-DOI?!F<CCKUC3t)4+0yoT`!XaC~jB|?qKLn1^mY_`G=sP0f%Sw#7P}Hjmz=g<7tN?cJ3nfQcu}+dUxDz4-Wvr1FGak59`Xyi(7a^CvcqJEv}h}hd?XoFd$#oDTC`sn(>#aS~XT)x-NcF-1@EH(B8nD>YfF#;?ln`am@RnVAcb(A3__TqG+yTd%)SvKxATvBcD99lUStJ%U`nt0-nRpjkD>J4_KiQngWiYk7iDwaSnW4)cJDL8*+-&H_SWX{v=mZ#|l1D(;5WgJ6(O?HwXM9BdP<A4%M3qc{i#;6Sf!bPfjTIOZKEXCD;TuLVC%y$}Z{wY4X_Q>m!r;0I1s?m1^O=V^3Rdclb`te#0Vyo&ct1`C591A|Y!C9e~wqYliI<@IMNqEngMk!v8@F1p4Vew)<Xr0|zU{l)m+0J3a8)^I|~KiOOtF{ZUkUDs*zC@|JOiC^1Lvc3@}+RTkbw-=crb@y|+E_lY84PuKxMmo+IFA#W~7^k^g9!50z8>mE)aW^3nSkZL`ct&%7&KW9X5NG95WMC5zMd%2HYp+^Yn=4^`%?F?wcIC0SrFq8uCAkaBD&)FeQ3`GO8s#+n>@Qt<w>U+d^rl$4TsNaCy^WZX#1plrr_AzL-Kq6^8%MToswMbmBI|Bl&DGz~RmJ>W(ED?qbsBS9j0#7hFnpEEfre~bnx$Z)*rg^EHdWY!v%g0ZYYYdRS{E<iXo#|&&l+v_o8Y5qIuTX~hEax+r&k%v0M_4ZL_X+`c0>$!bo{IxJ0sn|#xyQ5g8+l;G)nJ$@qB@70<1*I!-`=kdyiNe8a$WDO8T6q>irU#qQ{_*S?ZaYy{g)wh>u8N_xPZu-*5U|uj9p-CGIX_G!|GCTP=8<Ao_6l_NZj}nP&9f<F8kz=O~X%4mf&3-XOFDh{}+5Hgdw{S4|E?&O#nn&%5EfI(O(IZ;lt3KiTI;3n!CNpC$bi^x$5Q`%0|@mARKm<!cuFMd3nD`0ETmIvF9|WRmtu5xFWPTHKOE9;R^O1cPolVqc3%<Xe%fIdwbRcF@habn5^AXr6jWKFs+FvO9`yfUp+T_$MCzEV2wf<;`(!fTU4`j365CcAlRsL4K`*S-<R&B=`p|FCVgu|?~w&yi`q_J_)+r;oXeMn;`nDtr7MFnNFnm=eur=#U2BkEKG|Yy5>WS>9vHQ5xRvJN5houCTQX)|@J~QC7XgXi6UQ4GIkK9jMikz>S2u=@uZl|9S)()LWpbnhO3k+Q;thvht{AaX(nouYFx+vQuesvRtqkw7+lpdCg>SCA3O_qJX#cmle1Xn210!REl*$p}^uQ8*Y^s#|?29SiV41|P0TopUOA3QeIG;7`;}Q~TmwA9yQ`vOGfm;D=2i;Ua*5V5;5x5T_j-UA^*HfO~?9O;+sw}i|;N#OZQ_Pf>znFUR%Qa`0LMlfKu%6;!pm{f*ge2&RAQ9(>Ay|ZXxAI!YC0ibF1Z{qyd=T5iH1<jM`E-)tb<n*%kC#X|J-)!nZ7U$M=~ex$clmWKi*xP6^>lmXg699{R1R41c{{F?Caqx0cb!6>lzpi)jHTFPkuS}OqB@>w<grym1+toR?7Q)!)~2aqH{2gF`Q1>A=2o%EYy>w7L6>Z}&ih+OF`N`2`EOPp@%8GlRcFP`fyA^atAyeVQpa;`WSGjWGe18e&_2dJcYibW!cMG;{O(wfCDVBj=#mB!nnB_E^-XES)Oc)|nvN!xE{_9=3us7&zF)lumy1xco;N=uo4;B~<DMtxPI>2z1BQj;aOuGJm`4Pu@?%uw`~<=4q*So#mVX5_w2M79(SuJfI4V+qZt^sOW3zziuIAW4L2ABeW&r^DT;}eWE?noXjqx<jqD)c!w{7*DxOw#kulLlBOZE+JmH{?J{$Y$5Rr~$jSXmpPfYE_oWUj$k94&C!SN{m?L@s+8Vb4+W%9_-wXiD+&Vl@s|^K^f(9T|CY&#B6Y51_@cI|V=u4cyG6W%oxa*aeh6vSae$P^Z|EGO)8_kO%0!LlcECVp24NYp@3f%=j+47{bVygkHR6ur*LN^3bDLh$#m~UQtW1^~9_T9u)|w6(qt4fgQ~Qbo@IXie6bpR7G@j?`Xy6(S)+5+zhLV<A^o2q~gMe%yQkBKE=Q@3cRL38&P{o;Ng5oXMGwba|U+W2@CMVDmwFQ+{G2mR!g)&ZZB8N>fsv@EWc@L85{!wk$yym)g{V~Y8*M=Lu-Rh<8(aQiA0+L(Z$v&+yODCn>7LaCw=&HNUf%A{)JoaPS#Tnwf5pg=CsP)@%(r|iAjQoTIrm69tRH2?rD!eFVSs7jFv*6OkH8X5aOu<8a@~(=gc=WCf$yf0{l<&U8p28S5D%^3SLEylyb-e97wvwvU{CEye_VabWw%}n!pa)*fiW(Cs7RN^?x0XLuq<L4W-=QlW14?I&h>uX`9GO+42A?(6%b?3)B+-Ja_U#k%rpX7&5B#4NWZ#@~v&C!0w;Ih!x9e8uBeVC3D!gJiAPL>}XRF>N`)5DAPnh;0dRbLvT0l6A;wlZi09obe?#~P+%nmP{pRz%JAi|Y2lxhWmDT+(g86!vxdx2cMlVFh(*9oaxqMdf%7IR;`^LkY7t^Z1V*t#tL>u5tkUyJlIaW<*AL;VH$NT&YCaHr<FCH}-Pv(tVwPVQWtyavsHcou_o@;%8S)=~7*jYlGGL|`sk)Oo&}sJq{)VCa9t<s&*E5Hy2;HesHc0F{o`P=nsCg~HPYS9NKYrhWsQ%iq5fy4K_duujFanPZWCEFrs+(ui*g}`le7M*wI2=`7Ce*)--Q5xa4^fEoM*I&!z+OyLM9opwIV49?e^LRce_PpT-qR+yD<H8fYf+o-0X^EOaVG-QQ?DnmE*0oWS&#+de?`%V)}=(k>fqHHz%oz;`3-{fGndh1R^tVUFZPB*yZCUZEQ%1fj>F8W_Tm+|>##+$$1J4#KeQ)V13ILyI~r*NiTLl-2Zr}aycW}O=*JBl&j{$VC$Xhq7$Mj3*DV8CWh%#^e9j@bT0p>!qlRQ{la7$am8SW^&-)FQ5w1IUM&A8|EzU}@&LDF_<>MmtxnqKhT1HD*#+9M6ORz`Xnh(W8dBD?pN6^!T>Ulp*u<F$IKd4wBwLf@w_J#gDF~~T<Ljj~g4n{CQ2AYjlo|}`CzV)BTxrr)lh;~Fa8t?U}J%Y^f=QJ#{x=Zou3c8AFADJ_6@l1;Vp2lRvW6oxV37oknN0p4mO{t|IHEz^lsFzNsBcsMNf&CxuNqH|PC|DAlO4XqV^>QNNt?J3fTmZ8Bi%8P**aW-<-;FGGlDQ*M#WJora@R4x#-?LuRBt1ySwpWrkCaLgMA47792MAaGczmnCIBg2TAb*dxyW-W4_j6s+YloI%8x8^z#V#O3Sg7o`rLNJB%vUExeIs;*x4l;bUv!b*GgHv<|RFA4;8cVz~tFJd+ih=m(q{^H;}b;=;Bnb$<&wAr&TB;pz<G8?IuhVz^VHRtXpL{oND9S8*qsYyDd9bN?a*7tlkuAM%l22!Ed;@xrjJMTj~36+OAG{RB^{|<y??hTc4V~>J{EXf(c6hE%@}~Y~}r(L){Do#N%R?&5}?wL|Gm|onlfG5)OKa%5yBqDz8wtaNq(>^o)2$q7hSF<pC7>@FpF+Bq&lQCr4gGjq0+e9Az^1XIdFCyS=VNKXk^i9`c}B1PE&p%QX^PYFie)16&Un@4?Uw4{QuLna7bw;$TC@1~i7<2U1TGQy`F!u5yt-`2xD8S+ZIy2mCd?X+--a$qB$!=iEWk`VTJ-#IoS-oW^aE@^g_`M!w`(G+*8T>#ySOp!ML+Zi`KN3tS|S9uh*g>~vOYqvmo6#C|{JF3Va3B#POrwPOcxy<!J-d9&Q^_VNprV}5gu1j|fTG~fpplL1+0XCMtVf!cCLdO}?oVO-e$Vg5A3Ck(m-c#@iG*D`$3AW0FvXHw8IHH@DpyC2N=YavAxh27T3-Ja_2hlo*A_+SC#2Y}u}p*h{;#>9s_vGqy%?GpXwSK|x=6c*O1;j$WI9-en_nK(;}@oR*BLX)mZJ~yHnJ;YpNplC5528MjV1YW(n0FgG8=6XSjGMBj!A;%vx@+B-Y45J0eX6!)zoV+ZDbQf*7DNoz88`>U!o(Ar(1sX;-p<T&Q98j^<oU4gBOUq5#|Ab;Z9U2bB67nvD!1Ws;cT+~>gAKt_3dG^BWVMhb3Ew`@7$p8}44gEM{4}le#mX9>Bu0~Uqh{3m85J8ngN>xQeE$|Xa>;VIM_oy)<Py8U6K{|@#O7IJ8&BiEkJPAuRy=gY>BcGrE#!n&VBwIbRKLYTxPGe!&4#kl(a_FuT!@oS2&Gg0uD#o%<J?Gq>-_7i38Zum1X&HYo(XA3*J2$3d3v0FcRBq!xwaGN`Tkfk>*0ewcD~q`*_rPg6xI@%yI9@QF2>Fvt&BGoMr#N!!SSqDB=BlW`QJPKqKdeoAcIoz!l?w&4Y0FX|Bh07ILqB+%(87RAq6r81O$O)5Db8=v|WkNsTvR1c0pO3RTx;av$)Va9kKAOr+*pWEnuBN2e$1<G*ebWS#$kS0sm*4k}N0^>LV7W<$#Vqg011ERu_kz-G<U9cebf=56<72=*d03#tQ?-8zQ+IAv4FHgFFw-#C1%ci)>Z4T*ytY&W2Jm)N~Ao80i4T!9G2q`V$z@QY#AjQ9N;fRY6N#V@nQoP~Ul(Y{>MV<r}S4JK!CC3Vy8#8hbz??io2os{s<Nc`WgOHtX#avWIn^Iv}Y8au=Jt-rahK{p?1!AbD0o<5ZiVJ<S8T&*U?ix7{U_!WQ(vO`8rmfRyzwVBweI7;|-6AV-{?ew2*=NN#JGvSR40{u=Os5>H||y`h?v@9e>;IpwQE<GJAxY=C`HZ~DJ$4KPJ-uFJJYTRT0~iS91x%tAlMnoB``?G~Wp-2Unwm<x!dVEuYNMzfbHU!&oHa`P2Db(VI-DN!2*l7W^D7v2n`b9;^AXY(&lBy10vb$^D+nPvlqCWy-itx5wzLJH80vgGZ2KAcR$>O!Es`ecWu19lXrCJ*)(+Km6+tR&CACQK?}1tp=W<^Ox(3ke9}9N)er2gpL$HrNm`eZz2Jl4Q+VNKktC40s<2#;Lx2U6hjI3Fm?G{Mg3ICThL$JAWDmdsiaNy;L?@&b3KRjDC-vrGEyJR|K1p@~N|)6<jVZT^>h}ktY;ehBgV+PoDAFHmHyE4Jdwlw}201hd9pIc``<T1Ogf^%(FLAesE)@eY94ESWN<rU>w(8yIuum0$}_a(T;}(5WK2$KxVU`2V|dLo}E$2io0L6WH$!)*u#!LXS$aljLY&(JCuAOLW5ftshNS+!@hz`9J`c>f)`04>gVakqgon3X$hyq>6~J)w!d)MCf8pGuelmGUKIG%>7Uiq4ZrMmtx!EjQK~)XB8e7DyC`rfbxIE_8_<4w9|05|0m@B`4mco>n*%_IL<<QO7ldyL=4_7L-uy-D9;Yg=xSjV1+g2~;G+$6nz7i24rA(Qcl-#6tHv$O&$-vbB)d1T79hs@2acL;U9vLlV^?01fK@x<+$v_TrS2Y|`{ikdk5r-qv)cGP1b60;&*K#05(@~e7D0-KEzKWqhMU~|-s?Wy8vr$9p##WP^ljSPQ$*k_4*;}~DOrK?&)k?9Pdyf*aOw-CTZ&Pq3N3YV-DJkz=)4KLShmb`n6F7N){RzV97gv#KjH2(J<>O<SrNx#@)2sj)O8+Qp59+pfTRw+n<Jrn>XfbkJovzjB<WhHal&)Gh)+pDot!RX7*$VpeE>Db~-?z3QiXwlSuAcBkQX8HtdG8msp4X$l%7u57sLz+S@=0A<%%(}vbZUjF-q=l1Hl{rBo6@O_TjhIbyKB?-J|4hNUYXe;IJop9QXluW?c07B6sjNCP8E^IE3Nbc#7f7TFeS`7+?2vLt3m~8vW`iOWh~XEQ920ZZ8_(JX$xarm?>f=8hxUGY*Q^?b-hO4wr!XyC-i{WB4WYts5p%dEjUK8fH}96BxKl>H|1N-=HV>M=GO~uH&wIDX1R2B<5zd`)8W(&FK4sWiebODZNoGm_%0%Ntv1=m*`7Q}4Iwsg_z<7k$+9eF9cL(P8#8Y}I90(?(o&ugYaMOdS4AFQE_Hjb2gb;Pxs^b}yln=_1xqQ}V9yNZL@oMFr$1aZbLEK(B)E7qlbSuB)7~SLx~to)MXj5U+;lwjY)^_O`Sm3zAgQyu9yoY7ruSR<d|F>o|NW-{2t*MeKne^22LvDx06oa*)Cr-M`k&_W2zREqAX3BzQ2|r$GLxB6KIO31%TM#$cY8{$>Q22pm-!OQ^9bjJQpwYN+5J?~rpJCy1dJ>`o%vO?tT<8rv*(nP*4%^n_<$CR_u3S)4NN@;w7k$2)mKfRo5NI5(2x)%wu}rA3?MiYCnVhgqU@8BBO?;FUgAFjjUYiy5$>U4x<SGoHGQd@YVbt^Ijvq7iaYFh5v8Q2p3$^A$apHYEoO{4p0P$9NG4(+45rh#Tb?}ZS&xx?O65M;Zu!n}RYfl45M{;66;T~wl_ISog%xQ=Sb>v$Oet>CMQlA*9%PI^!Y)>D7b`kCW1a21QnYwDeni*>z!egMb1Ea8R`l4dL=qxJ3ybbJjB3FxS6@O#f|8o3$)X$PSN`)qj8dpH_}MWEC<3!E03;p|h~wdiFcgr+Ae`v^l%YnH8Xk)j2r6M|45}!Wfj|L;3={x>Kp<%V0PF;hWT(GC*{tGO&ao>gjqf{ehiWx@Rgkc2fNRHJ5--J^D}N=asN<APn-&wg>aiV`bnD0w;VekNW9vU82gC`KBf)7hSk+f%-JhWFTW$7AE<VQIAN&rrm(dV-_mKZMHdxyckq2!E@w?cah*euF6&ikr#Uh?fF&C#(h*iV~a~jcTMUR5MeuNF;1WC;*O-3pH+(~r+tBkU|#|z#2Wk|;6=o9RRc_!Y!TCiERkna^XY(bd@<SoYorFp+4H30V}9clOz+9Y^LSWz%$g%?+1d!~a)oKm{dj}!WnPT9=03fgVw;AoQ0D11_<&XO5;F5#X$f@koqKW6(H<Jsgn*<-ee)EFwp>3y@`@8S+~YA&wQ+^ZYrK^l+uWN%|sdWg3)lj;Qxhb`<>GWLpa;JBb4irxx4Ps^w=12wB$56x-%+JI9ifVH=8fp3)L3o4p&KyMR&w^KeJ>?ab6A^^QHyJA;wshp>gU{<FN82=aned9!;?ss_vVlA-|7Bak+c$ym{9op<^psqiU=N=Uma=;Q`Vtc|1@3kWEM+b%RgAWT;A6!XEyP_WYvJ@{$F<@_RBOP_AN5vxhDDx(!uM&<)+gse-<dSCd<vcfxP&x)gDvACQ7Qw6>0ZZ&2ut;J064waAp4ppm2n12jL_Dx#x<QI92Cjmmvmd@Cps3|k9pH($OoUL?!Oolm)^SBW@BCZ~)V=NuL^G$3kZ(4cJRv;5@kur1CE@gFvJI!kMWnE7o%{Fzg>q-&dNyvyEXY<strpsH$wS4wLB;n?d#`<<kKr<;>13KTLM8rJRLwSP<%!`}s`^4~J@pS!k)4|#6dEW$Q@;5KhhD&F>KcP*Ei9|J)qr>1vL&;QT(QCSZr1*;;$?ABcOYKcMusD_vhb2@&3}Gl38`#x+yT5>h>5e{WI@^zC0(VT?G7UlNmWdF$m&<55Zom0=i{{@H&Kly(<{E}Pzl>IK*4hgs+ihVr+W|2WsN{oVuT?1dY~fU|HhLnb?|q8cotrCDk~dj$<Q<k5m<F4oOQ{8o}ZVtd3SDf(Q6iFCNn3}N}*?qCk9dLb_DYJ^}v>xovw=0_jF(_Ys*nNWed!oMXGNk#zG7@txJw2#aQ~XP#!>S7Et3oR1C$$qK~~xTnIw~6jV8^00hXJk<w^i5d3ZOUy*#WZj}lqhgh&CYpV3Q7BLOaQz)r1{faChje3!+qM)Kimhf4>p~Shz%XV&^0(~0lluf7M+aBnJB3>r>1?0g7uVP{|M5&BeRFXw1zy^BD)IOon@kK^;1WC2y2!p4O4nz{YD4#!@7;HJ@4MH0d6IGw8(pZ>H@1K^U9!*s8mWfD1++Edn^PBBn0FY>uL6RrDWUy{of*5d3{2%~Y>WVBWMIFKW4Z&%t#jsgF+~;h~Ki_n$Sm?fd4QSRMqP!2p^~Sv_`zM&djVJtuBdNQ+W6}L_a@;jbFM7n5GOt^H;ZI1USi@ZImqu(WIkJ{@CP>#cIU7|Pi_qgoWjekIo~K3bP30Vu$q2S9G^cWfC#}<xpZA6%)KWRKm@QC?fhH1a3<5=3H>Mil%^@8biGaya%w}>mGMshNI-e3&K6j}FX>1Q%Df#S<8`uImcC#eAsF58)qmkfM$v21di+n}w2xvF@TW?(azb23kQAd(*t)kL%8YH$P{|43~)KybagnlRo3YdvGOw`_24}O=byA~$!{lJ1t1JnD_K1rb0%|2V=&QBDl0qoskKA~j2CKrxT!jMTLp6^La?A+8HT<EqDQ?)@lQ_#cL8fL8&r@<-+$46v+S8Y#UWknNJO6l^Xg^S6Ryb;9_A*dPTz$Vhj@YZ~8UA38UjHs-Yd^Bx`?Wxbw)IWU==U4_(Mj34Zw9^G77f8pb3)55pm+3*a5S-S0eLAtXzek5L|4|5?tPK0AWjpFd`jf(uo1i)*@bra8W5LK~7O$dG1&0<nWX7C4aSq$S<Z;`>_vLOQcP()>B4t;c4}QzhBZ4eG)hvr<?-?Lq!3;iTDj4*i4H#mx<Ll6vZ=XSnx5!w{Xt+>l{9O$-*=+#SPiR@Mb*GdaEssH4HI=wLLhs0;#{L|^o38<+Hp25AkI|xq;$sr|OT0wTF4(b+JpPbBY3T!uJssU9K?;&IN3fU)in(|H$)&#FEWUat#0=0dmu^j8MSynw-PI@EO5M}Y5duK-wNvPm=<)kDTS2?s7(mBG9&_h0A#31~2?&>c?KMhC#0M7Yg?p+dbJhm4J4Wn0nJ5vDED_&F4z!IP?GMzF7H`86*)hfh#Qbm1)={}gyShNUD4<|px2TmGb##_A4}GI#Av>E0sD%<C<(_R5%j{5wx;POugQJFEC^@QEIf=PM;>)^{bCMp4w6Im$N;S3R6N76-yej^Lm`Zxkv_T0!+@mZWZlL+zge@TELJ)?r8ZWh$gAxn7CkPC2mca#&zgupy&gNP+=QfDoBCVgc$mWb8-HfhjV+vz{S-5ocR$0!hcw2lzGnKi&U)VXsb~W$cah$)4+asmo0z0AGT<Y<v%EG-yHi>&EFL7@Sdnyfk3BYtJUZgjELhjq@+{2KD^neV&hls=6?Aj1)b%wy7TEV1em$z}0c67khA=0A$Vt40O+;m?FKaOsZ5Rv<u<)(7?sca`mZ@E(cV~Ckq!eOw(3p+g;Usnviuz#lW#;4}pN&5A>ZNLbDRk5FH7j1+SepstZz8Y<iNU1<YC-OrC@FXOu^x-!32<}sJ_$8isD!qNz)ac4*gRO_}Ib>Mw6$JckER0AoLfVQByqHfVLBH9_w-iGeoqTNxs-Y?M!)gdDP=vs>7Kh>(L(I@NkYvcHv9P@Yp({MB3ogzmzx4J{Do>QmfxI9BEZKq)?Lit>3QIWyavwDUbVugQQG?#7EDt*_){qu^XcGD*Z+KDy8}Frp$)U2T%Yl%lef7l-sM0vP<e;(asF{3q#r}5PZ*!eN&s&X5j;A7p&{Wo7o+;`>Fk4GTSeU7ZTng`V8nlBxYL7&^qlMS~sA{1K<b}rzqk;ecP(=vK{$oyJh+lTdVMX1Ty(O}MXWG}c0Is!uDAy4kdwqN@!9OkTV^ZX#)dL2S*GhxW3lg=E%DjB}1{pNwR4~gUL<r5DhCQh%Co2t|KW#y{`U_8X!3}TC28>i+MCTK&4KB_dN&51^d7x-<n8zf?@7w+jm~VCYg89xLjL9Onir(N=4O#^v>a!xX%DLde6mWFB(x|A#OA1gW6JpDy88(P=94zc+YS+gNKZ4>J=Hw%==!4vmS`fyhO0qy`Zyv{%wmA(`f#BgRyL4k3&BWZHBW|c!XB}R_;YFYfz~e$(Uv3QJ0EVOPR1O5fHSXZW#mdDThGI0Xf)F}R_^HL4^)9vmKbk+Q3}Y#!#f@v)6=ZigvUU)Y_z?<`ux%4>7|7;zQ56dpxE(4Q4!l_J$oVya9wXsjEJc{twBWxfL2fJMWBdK0Hw5EbpDco}L8Zsx62!5RHOD-tWzi6pRJ0J=VT7+)y(RPJgMbJiOhf54i;6FPE0CyXH<$(EgsEF+L(F3$PM7jTI#|i<h&@yNr2)}$a8<3G3Q9h|{`W0poq2!|eDM1d0JuWERhQt3xSC~hV0VpY^EH&y(|J9+OnW2~ql7pjr5AtO9AGnDJyVFHXSXi<9J3%HfGi)0yG5fD7@4cr;u2LSW_lS!vP95kXJ-aEx7hZv6^Q}FV&eYFeVaR8$*)YSgwL7?2_HJ7je=NB+ZQbU65x$7(kJ@Dn1!PlldopSaekyhe<+)5?(W_jCw}H&wCyH<ujgkd)7chLXjh+h|DNK3mgjH}<_YWei?c(U%YEyY8;nJW>y8@RWK3BZPhDGX8u#s~PDa?cNj@1c(Bt<9AkW|H2yNo-jcS#YBLNyPs$fgLEmMy&{u)DWf!_un3#LWMrE`rmiL81t@=;hb!XisMzBeL(l9)~kFYv3!@ZFuJK#|=m<AmC@3b{8oxOA4IGV9RwTn(ob7iBt;+nj=2c@)m0@X%h#WNTFG2+u;)2DAD;R~<~e8$RN^s9h0Gwzx#6v5i$tUiWy-xIpdd4!OlDCbeWydtHdx&ITOC(TVuFJzV?Npz~pexVl#WEy18ZcxUwIA_kHZ(LdZZy%WyHLvN@rOJwP1W*+N5^+EYq0|}~(qh=dB3ej!cwCp8VKPSu9K>ajPl68t%KP=n3{iSTY@bZ7pi=L<zK4$^viXaGVsI>CA7D2e6rs>zA_$|_7D4&+Pu;T6`n2RkQ_?K8Ae9F!4GpRH~qBfS6)=Our3a>{O%&z!_l@Ah6Lrtp5?Mepxhlaq16EwA|@ZVf-13{%O4Dirv;FwdXM!<piY|h1Q%7B2Trllq#qA+ULB-K3QAN8L#Mp0OxL9^Z^>zYGpXcS1(M1Yh_;Mr~{Nc>0Arh(gy^D9JHokZw5OLUD+Xy6S1ccgt4{fFTjrgij%>LE_nrkGz{Cx!!6V7v%8r;~NyQ<sfGZ%{=_+y*cJg8}krUGd*47Qja(1WTQu(#%**fuFFbKni=Y4OvpsV^kkk%)6RvcjMj7ZI+Dtd}=E?b~>&+&6;SB*(D+BV2vhDN~9+s|E~)rI)QZ{*55V@QDBL#!k8=ep%O>o&RZlQHdl9lbwiu41hu(0yd}RCog5ABg>+lTq>!>2OU8bo6HyfoGEPrIAeh<ppf4F#Y^EA{gTOer1_>QE8B(Y&BmbHHKqt;-r~;^iCV5=WnWE={S?E<>x&vf67@(N~4*en-(k;xAnLrQ0nBxcYlwAs%fAD`X?!``Cx$KF#8t%?yk|Z1@#Y3@-R@<gZS+)XjdBY^Eh|^l|l|6q<JPmJVHAhBAL~jm)?@TwacSF%berQ5{Y{V-ug|8s&vnw)u1SKg)4?bTua#T7!3sgIo9e4d>ld4vyh<rhpxNxw^9_#su*Csh<=37~#I7mi+KRkbu5uAuHVy`vk%-uDfG)wVr0Lc!zK0BFR`yajWtcu`5^<*=r=NN)2#FI8QOd8qtN+zE%!JY7QAKtEy(V%)H7}}BD)B~qw<pRF9QK=?k+l+5RKM^BRMg2Xrx<#}VUm<{rQxNIas^XS{=)DQxXb7aMHw14bc@Uc_01o>t<*h6z4T9I$Xs|;9mkn3k;!gFcdqEBNHtY2NMYXWey5kbJsi#}TTHu`#ZZh&9_@hd}OAkT2y5{PRDt#vw0)|TojilTJixQjNlt3aU%4k#NI$Jj0f2TY06I)4fms#Y32A_fvL=tOGyv3*5JZvkwU*SpFli3_uYC7Bz<Kp+@pTwQ!AzCH^FbaB_^0WSwH{p#~NoGEZ-ifBaYF|LIgt1(rsB<hD_w>D9f5J?pYk*=(#gYMvrsC_A*A||E82Kf*Wa|$hS^xJ1VNogD+oBU;c(3z&lbclvqC+xD?<|4kUPsVQpa%Ln-S7kMfPO`7;io?*XQ!DrE)S9<A`2364Ipcj07Gol=h~>KEYCZlean*&4w|VSy&zLEdjr40Xr!&chEJB=Gvp8$3D)V%`(^w!#HYuG2Z1QC{V1Y1S+@rYF;Y?jHZUSEn)CAl*xR@n4xkL=p%(GEMK5v#9+ZuVJ)q&XIJ=;S9h%8W&)|OEXQt)uV{y|CDI@SB9+pPgKo1t7qg+AVJU;}Ragh^^0MPP5yQ*Yza3msX*BH-(E7J_B>>zPXYk!v$F0dK9*KN#Bdu$%lX3*$Q2Ce_tkRaN8X%zuXjW1!k7D((3S8-C+Vu3|$ang5{jl0oqh~HPq{r$U&B>|XWzc6$;sCyTz6~C(3Np3U*I5d)tz5jVVLQey(JnOKeO(-ec{vo&Uq}_Bv@ongXvj0~@L)`vfje`zi6U^KN77Ahqb4yv?a)SsOm2s8mVZ;==BMUYg-{9t)qzm5vG9gXhE}q~^62+m5A4uhGj1vR@e88)OpzjDD9RwxIeHrH3K^BwdH}|AZRs7{;F6~Qx>JrgC6h6hVj1)U8*9AyP50(-s^)Y2u(toC(EymRv04g@c>6Y7wx9EkPsgbNJUqeAiVqVP-DG_-Nru!*qbP<6Pkx=CY$<p^teEY>h_Ng+>c07YeY2%-DX%-IGIP;z3`xCZ6THfJhR^{X97^v(($K2>hZhcBn^#gNa^xXZLUHRB_+_O@K{Ynl1mwXPt+a_#s$){RW-oBaF)`%_?G9&j|_Hi2R`pwL*H&(GJpa79y3(!B!b*r}qUsjxO9CYEGKsnnN$@Nzv`*0*YyO1B**1*H9O=8b4Qdi^T5h0*t{r6Qu4`!X5fpXP1s8;mY8<K}t-xv1NtDpkGc$83B!ow6tw@LiZ>~{Hl+!7t0UhEKSR=!BMs8n0Nf+ii(djeSzRW7u=vv;;W9#9Cd;jXf)I*6Rd`x>48nt&KG7QtwlJG8=p6{#p6|E|_B8kHW4HU@D1c@*Dhnyjf54k5M*J>p0F^Xn#KdR)Sa!YeM1?K?s)HX#@2@=&`J7J|1V!m(MD&NijuPIoS>A8w<D<J--4&S*b%W-#5lR&cuwG;$BJR1QlkMmH+WDm01*TG&5W8S0N;(3y5dZeJ46PQ7GgEzk%iC2X#(SwT|Eu5ddWBK{vgDMX)3Yn>4IjfrZ7zLh}C;~C+37t#!d=m>L=t<}ie92MMorN?+3Whe{6bgGaiLqy&tSq4F8)uZPY>#<&5Z&cFlN@9SD617(Li+dNZB#i!M#^D_-jN{gjN4}ZdS>`5sl1KbD6hIGxjQ;cU_B`iQg+beigDVMG=>dAI&I=Pm8EC*Oj3XYde(}Q$!G)gZx@gsNt>xYmfyzsH1YE_-2bF6tnq7(nRAKngy|1(MYPQ(|04pXw%2=~hj$nE0d<@8O*|((4XdV_d9>_YSt@7l&w|cVTkh=oWhXPv(!2ERYXk_z-rTKc@cUb>&H*oTV!J5WEju}wpxO|R^R-QYJf3@fNm1_kZFxiAVYXt)ma44*be2z?3BRst@sBHTE(H>GAjlB)oA=~k3aB2E@>~`?qCk=37RF$uK!B@cL8C2o3{0vjoy*5xPAX)n8x|{U~J$ZKq8#<)soXzJu;>2epu+O$u!!m-px>*nA&i88DzJ)Y+SXZu$CV*=JxH59k0Rz@|>sCfhi%cb$T}Hi2D0UgyHcggguha4Hr9^TA5-~GfkVi){VB}@gNfPQ2K23z9VulbOMa<Ctf<C`(Us43~EmsNK9AINyA58ZXbNoCw#Sn5vuXo^xwoWs(6zQ?${hXEpeEhwDXK%uFHUrVbVnPvlnMUL6F7a<7P;@#Rj~9<*Sxe+v{v!Az4iuMJIhN<**Ip<jV$;U+(1rDf{J#dEN6#^-Y5~j|pr0#~j{63yQ+x@GTX1#jJ-lLYjq^?(*7?Oja~v0S+?yV!UCY&*@)bcH%p?#}44oydwYpeWUb}5#z)%jAcmFPDVgZiy#y@7J04Df$6w~P3_#s)uLQjR2UU-~~ng*?{^mTL{o66Xu)%&B28Ha>4@p!Cc417uf<KO<-b=kb;Z5;QV2<TnmNW={*IKlc4OXxGui3S!1Ogw``mEWdeGoW`__rHijEs3-_e^uPwR(4K9|306bhW@>jD-+(xJbhkoWFRz(Q9z#eLF22qLDyVkd@m7_Nj!44u9aIK_IdXNS($`stMsjUrjW`A7k#|?-Lqpz#yzdkWvS@;g_d{dU@Oby+L52nT@(O|DByA8>y#9!<)Hnqi4t_UQ$vzGmh|It+gTr1!h&v#Mt%3324YRDku1KKxZ>ZcWqI!fR2TwunzrBdDl78`0Z~S@(B2rG(YPyHXyAMgzK|Ald~VG_Q3kwnbS!bRlZ47ne5fjs{P63UdzphqiRn3hGbwJni9D2D`d&3(JPg%zOB5ftQ!Ehi*H@BDV7=7CNQ#a*1aSkDb43+DaKmxtF;5QDd;55jJ2@~2J(-4;?<Zt88b?%deME^F-a#9oeiH4!g2QH;E<vJ!bV)}dp~UESRUMyz@xP!_ui=F3vW4s5ET<|pbK@}rSQa$&t5#5uvgSk3WL1F@Z(Y#Wv4Ucd7`1d+b4!PL^1PZ!T&iaLa1!*3Dv8pTuC_t*gm{)HGI%4}ZroM|>fGyBbqU3Y#}KILRe!7~Tw>U!eNuE`z12#CLi~6z{eEIHR&I&NijB$}J6K~jxBEZ^zXhNiRX{X9gCho7hXQXmW#&6ydmV~mMQY61vgR*>B4uAh34kps&m?1+{3nGmkqMfT6<a*;MN17zWPpJOdj@qX%PwuIU}GiL%aAMAwPKezZ+t9ePi}ZO2{|7@`}#oD#&VKPBw=4xwFk8hU&f0tgAhQhLfSX}A<sK*XO(6~L;yMX$D)JAqFl#ktdX1bg`$!>-8}ljroIlB5gb%J;h@Yp+N;4dsXvB2s%<Zng(*%<i&|DkFwj_ql)d)+{@EQF+994sh8DY-V`QkwIs#ewDb4`D83XB3Ajo0f7Wfz{R%(?D%?D+Yp`eRxieQbQqd@I1m{^A+Lv<z@%7nnDv<v_#_LiX{-t5KyacJm?B%Tfm^#~>O8Txx-h9;nA=>D+=kyQoQ)Ce7_=Xc_QAUBO${9si<X|5RH>RTel>GZ85QTwlZqTB%`T<>bb#7_easx(<9y-A*Mcru~>AV8FWI*6JCE_B#7ECxc3LWqVW4vh@*v|lO`+UwFmx=?nvJtA^)Xj_rmn|7Zb*&{r?eJv{+m1=_}$oHW>Dj9MV0!o$yoAKuDhxRT!stkm_);OJZco&DP>#4rJB0wsU^;K9oe~2p(N>7Cv6BOS~UWZ(e1g@jW<j{h9eomE01&Cf)m<8N!8T!FvFoi&LFfjFK4M1$E1475l_`?7KOLk&8j&gD4?jhG*;EWr#5CRrutLrDg9PH)<=4gD?=mCg6xZ%=WqBf8PkU2Q912*DQmHo@n$55;MDwL6oghQLupn6|OmIiejq+)_>i3RLWdi3*U3I|<n6!wdg;<dM0%~BCcdAiOvhbSO{dGR*w*+PZJjP3C2>M6Odw7vwkzK<SoPHT~opw;L{;~@{@+KI8~T0qlQ+zj_e$sz}}DI^ico%4qX+DN5J%F+%*af3k=@Z7xh<d5q!+p@at63X%~NN#7~<vS-0>=f>wN={yJ>LP01ej?~$ivHc4AbZdDc<8Lk$~CQ;?Nz0T!LC70CP|+f1Sen-`R@v+5b=UcWPmo^Y}hf(>(hpgd0Hl0mybgT6+(tu?`Z>1LZ~O(DGRkX$@37t%#tOc7lLt&Wt5-<L5tYoHLu07Sv2@xk)2S1GZyMbd*IUn19~lVpVBR3E%o3c(kb^{A+Bx?xHODl8@Gk21v^_@l!-Bna4ETJOI?UCCn7@qnhc3?tN=?2WAb@dh-bJvue^OAG1<(C>=^=}x^mj!!TJextKFf)o(M4gmsE3Q4Bms5C4fx)8cb}9<SwsZp@~q@*9RU#g9t9)0+#!lz`vsL3kqmumH+6TgTFiFm;E9{0fT&#RKu)*X@wqbS?>Aj7*H-Gr&8|Y@XDv-$<puaUNS`STVvrtW)h@n2yF6?q?T*^31nK5lal7nEFxsaavgzJQtT-n`${pR$Xf9rzt$q@d(HWE+6yy0Kbs8T3y%B{V{DrIPyGmS61>pc1tcNAGpw}kNT|)@%~D=gtQhqOarG|!9Yc*_*uXPdi{$CPXxIW7aPX#sgjbxs%8nn1TzFPgxQJ=i9#$+w(X1W=zh?X=E5emx@l1KcQ%BtKC|&@qiG<;p<WG1rkD^CDFt_gdh?IZx6}aq5O<LYS>r*%9`Za?Bs>(5~zp*tYt~m;_P(CU|2XO5^;r6e;B3st@4*n~ScJ<2rI{*{Q<(&cQpO)EjTwT#>UVI^Tt+yLJG(o5y^aw*%i4A4Jx`Y}%NbI@~WyhhT#6Qwz8|PrvB5o{9$V+G>qpc@>Y>D!Um=Kz_F%$_JJT{k1Kz9IIFrT&8pH&h_Lhh))_SyRTLEEdbw7oxbyCjBOpA5J2O^mT1KMM`nc^TDGmSzvobY;Nrji=YM305=t&qYl>T4MSfaJy<%wiJ^+s&X4{4H&l!#t+&yHv?CVr&}l<v4NCMNKmXUK_QuliC)`gI~RPJSSkmq^s^VwiSuEQr~y*d@H^YtVwL89KW7MI(gaA|mgA+!tRol*s^U&uD&_1`xaP9K0>wcqnL~a^ALja2`Y~IU50$CF_B;5BTG{Km@H?s^{vcc}+1NE7MJsDfMPpNVH-z1FS@AG-qqf+n+cGcQ9v_8%$mrdx1G`DO?gPvvfa^j6W6IB!ST2d2Q|Ccdpysy!M0Jz4J87BjfhU_(fs$p^LjCde=i+y8ihvFZQe)z{IN;@60PI@{)oY=8>|Rv$Y;!dc{O}3EsP6&ca|T*zXKjuBY~J7hTo;gXan$Nu5(qpooh>c(Wii+1a2zkz6I?WlHL744qaNYKU;fb?sgdX2_Z#r6N)*Y(rOkjn8@bQ@sv?|#b0)~KrAxfs&bzvkSvHz4Y~FHk36Ivjm6R6$dsPI4u@%PioJvsZ)=$^4j&~qnPqW>revga~X7^$P0z_mdvipIcBTI@kjF&hnjQxhzodraU_IY5<7_7k4st+3LxEfyE0s*F{g*5=R+Wfz%F$8OYJ`%JcP6ii6@`wx!6$wTMKcN=@A^x8L?ds1-WOw&w>3+Uu1SI|6`Vazl0C)g=03M|c-yF522_3|ObJ%%rZc@X^=<|LpI!?%<`}~^pqHh3KThiSpjj}cwLInW+yGy181YPOKM8eg6$)YYP&s?Y&K84d~dr1?8O^-)=#X8lRG1jM14IMDmr+<9&FrhkGT6$F7*@Sgzqy7btBoOxAC7nqDEesotx&mHA(5%?pljTrwFGKTc^fQh6w&-j8vp$T6?%i1CtRnbY*NrR%&-pjk>+_=YR>^JSdLB8RFp63*E#@3HQd_Zo6VZKz5hE@@?jQ&R=?O3OmflZ8UX!8haCu(x^t}UP-hJFf?!*xkcNrMn)055|-x?q=IH(9n31Gz38>~{FYL$9bD&%zzi$&24loIDjoU|GBX=oziCN#Oo@!x6&o7d(3Yf^bXu$hMRa{MFWJ|Xwcy=z})pvOE~FlJ`!tr8J4^3&q(G~8>x#bG#0Xy~YkawH#-%i|tDo)kp#f?!eX_=n4wC`39A(|(7}$;_{l81Lemp9Ew>Cbj$CsV!wO$n?w?zW$dAu40_y*_wg^&{?YxkDsm0bIs4b=TrN&7Oa5a`K*BJrnGCQ>HPa$PE}TZFQrt|ZT+?0=xjGz3<6zyok7Ba6+O<3H%(jL^^10H>UVpLQ>c`CZZ)6)gCGD542MOe64GQcmH`Bz;0Gk(O4m%0WVWCYk3yOd1_%HK009U{00OP#1FRhTcsLfy(v?2~l3(~TrbT9A?0ca#L~{89^c?d`XcCfM4*vJg+>kNMOB^#qs*&TGrssb2c%)9*b~lZrD2A8>C;y2bxDfZEXQfUdY3~8Yu_6I9vp5haY&M?Af-07|SCWJZ!Xp>Vw?m*=4-`g-us*2~3G70{6-k|3CWkG^s)|Q!y^zt|eBIECFjhfnR_I+iY$p!ZHlrT|SOPGe&X?vAnrnAm*|epPTgEUkZxsBRxL3W^v8=-LNWEOvbovritgn|)WJJUlz~rOK`0{PNlqRzep(C8(c&l~Igc4X~@VVfdcyTAZ_c@*TsJbbSpO46i*Tn=&8dP9<mwtN@sZlnF6}-V#lyt+gdX4Hqo<*7v?b$0Aj;iP9^Ri@Q=@oZsEEvc$)hXS-g#dJ6-;MRiSXofSFVemF09ym++3gU>onO2Oy~TaazZ7oL5FWPXZTgh<Z4(U6<Sw6Udg~^L27<nL_1Chq2nB5du7~l*`4f5IOobIsDCK0;v>zxJ!oH={wbwG-4qruAlmBsbIE*9@UvnlUj_nghVa0FLkU#sze1paXfQbsf1~f#hg&q6+B@urBiAG@1>r<vK4q{8m0{Eo`KzX8jAF%WJV%IBoUdU<%tJc%>NA>Ke!*_(_*XT`A)-oAy5o9P`?`g*a)6fWCPRg$_gA|EP`3ZURx<XY+q}&==NEMM<$i(iJlr;oJa;1saE>>2Y0|^QZRy92dN!YoR-CQnQh@O&RAFJExW0?QT-O*+O)3?<()S>6`2D&f^Ydcnfj9a7}{g77Fx5zfY!yE9X%+8u&FH9LaVvLbn^_5u^XfQBzc4ZhaIg&uO|9jz)Uz8aK<frH2;<3{5HIpqqH(3k}nEm)=G5rtxbp^krP#9e87;q}lLaZ=bXkYK*4qiK8V-OJB03Wn}Y@j`2XzpjtstSmE1Nns;j0T%82l5|h`)lni4PsYfQ@%7Z4wFF+8&no#6l@3-Fyr!NRP^4zq-1NC6&CO|v#mVV09!4eu7PoLz~9tuT*z@%Cq2U{keE>S9Y1Q$Mh${ha)x6LC2$s^Dd$CZSjtjP6_hBqge;tlkV)=lxL=lEUAB?Flkl|Yu{&l6;?wkHhM}$AQ8jGViqBS}`isYN3k3eaR5t0wo^hLJF^3NN{850Tnw|stWTCT1KfpoioRxph4{|fz@U?{FrbUxz9Jv#vT~4H{ia3@w>x2-LPBw)<@2G?RqrZ9w<IJujaXG!+!ceYjR#(m9@RZ+Va?bFe4P2Z{4R!P{jRniCF0J%J>__pgSZIayDcPTg3_o&uNtm4tuFVw$a|gW!nBNP8Q3*L(1_XXIft%mfTJ7d7jZ}c(<ZX+F1smHkvYONj0P|I0&RCS1!X`Y0d@&bju+G-1=1NIZEa#RD>@_g8ZK@kwxkl;dpbENf-Dm!^i|_b1i=?0|JdCg1ws>T@7T{Brk(w+P``?R1>j*<bz7s8^L3Mb>)GB}3pP{*wRr*oSG@O2tw#k$fd!zcEbqYY2nk}kxp0MUa*o1YJdXeX9mqvdv{G7kd+cX!tNPP+vRob=&?V(|$CZR+p4wjR(3VAyzx@BkIgKDawv8rQG1}gAoD+Ce8EWc`m=D7f~q7^l>&WTn%>M=l`I4bMSPym`C&xg=sY);G;w=$t$vcM2-HODy?f$0&=VO3N(X9Z%9R@$o;TaHGhNS6toGBA+C>f6j~!njVY?z{F*M2$Inr2CTAd5WiW-+jCIQ=J{9OGhj3@*Ygbrd5z!*=>~wAm@wSiN1`2QToP8-#mNR%PC7sVVjwT94qdo57MQ+#;S7(sGWe!E>^u}r3(vSvu_r{Q7}R^(Ij{UX((Z9xKGzSj5UU2v_@aeO`$${u_{ZcDdDDU;NT{!GLY@Iesi{vc`F*Q9$0@f)l~q)?boJ7LxvHMmVNVNy9l6(7$K)Olu&nh4?VZa$1-F+jn*o+zuQa|PGI@oT7S&@#)*O4fpx<QDcZ62=HE7%0zdAmC;Wx5>=oNvNb;@)xgdwl;PQXhkHyFmw0$w?ALG;j&@PX*>cEC*v??lisXLRPS5p6msKi3$FT|!Ow&TXH>o+r!5b;vj+gZLFF#R)US!X056XNTCCv2dZ_&{iU`6NRP3V+U?(VPA)Lo6yAr*ZPsK2gy;Zc~<ntZf~jSye^G%>42_VZAw*FIJ$f(KaK!B)a9_@&f`WZx)w1X6vt;=dGhjf#H9C0ab-`N=rMOJpyVB<b9{J0m{gIqx4kgEFm@<FG1(~g$-HgoAlW{dDf{b6$gXZ2BkOvGs-ob7-BohDgCB3h{-;T#9|Z&ToN>SB|RWHjKt`KzoSQ+YpAUaM>&8L<x7YC;Lm%J6aul@>}nM)ox~uTJVW>uh?bdB3NInWuo^iDY?w+<@eE5+@xHRdaj@kr0UH@)t>h#fU=fy6uD0lS=2IUbyD#rvwxR4SHKnt#UD(Sed~!(EFx&hL9kwZXkrRX_SH|lD9v0;c`bYhQ*~cp@FvN@mWprQF_C3b*`W<PH;IA!xs0AmuU8wD%7}Xeex*XOWWoFyJ!|z-SWVLPb27AsE{e-((=n4^Z#JTRh`C>8_>%V0Tc%0zn8f+yB-v~vL#&T3dPa>1N&xm>rR($xk6HaaN60Gd;=U(DbW8%EWsv5m1MsK*8mWYsr5{0>4pN1(3n)qyPkN&_nvXw7do_t+meQcXXD<3CfZvLpzDr#E&MPz?X{OU9lO;re<yg8(O=xgiy1k2!iOk$&6>4)w$uqg-TkMS)C{mpTf2yCESCIGZ69_{AJG(hSVe$#uSJoxdxWtUi~{R0}r#QW*wrz0XKhr+;zpTwqM7SH`PxTA9tXv`9rAZ$3>%~C!qsW%0mcodatsNAh%9_B$oJGQkeJ3001@YIsE#Z%;slpL1_YTspowEyW8-Vx@`W~Obrtm^f-%<1eZyC`f8S)6;~Z8iGUaSSkokclle5tm6A?cjw*iRGP<lekLJ3zyti66sK+X`o7K5VUOd_t)&^IT;sCNM%G!`e9c}kcnS$%4TdQ74mgPHonyG#oVEx&~4t4TNWshIZ@|6X=I<Sbva9`JWd9!YpDLFNImP@yeF`n(_cj_0oX#A_My`Rfit%$`Z-b$?VP}8``LH-X&R9X?u8~kS3xp>?+>L-(#TMs^7|SK<Fo*6MA~1u&8m62S`1KPH{RXWY58m_QIq<gUipX~p?V<#&%TJPBueCXP^1l*V*mYSNe6ie^J3q@TTaRH1oQq0Z(y}HBd8c5Y!*Lt-(}LY9NX4TkAfsc(z?6W%vGaSaPvyRRiFzsm4{8Wz4^P^rzAg%1c8EYi)$nVr1Txg52nrVD-S-LG!afNiwZhJCZ;SXl`Gf_@CTAD(u%Z=rABBH9qr&32=_OmCx_e_?}sL@B%#Gi7Y2-`;evp`*<*;$$1p%BQtZ`<wh``f+Mi)q|KQnOZsuL|P3rT_=@U{7h0kdp3Wo9#n{*Yhq{pu+nK9wI-hYlZ35mI`|Exb+O3luXt%8XD#Yt^lq*{S~4b;!#>k6Ga<9xVd;IpBc@2fpiQiwVD6MfNJoRaq3xmE{rhR7QDR8`bwIMchU=j6S#QLjJ2x2q%~Qux8%#^sNgCr02o3uJ+iNK3aX?KC)`;ybNg1?45tL%YA$&Hm`a06m}zCEu#Q`Iq7&1+iII@OHw#YB&fk?8t~I!s3{zTMDsomyZ`JE%XbmAPcudDJmV>rmT<~VU0o>rG8-~$#CzWu+=NrP#fY`$C=lVW_zMExB!p>=;p#U?7*&TP8gFN51rh*SNZ2@(p2N?K@XHWTW4FA^o12&j)}^dO|rPAq5bCRZjTRYy%6`+9fa^M#i`L@Lo$|+e2KWVPaVj~15;K&tT;_zE6!1sO)+W{qFJp{%Y!u--_()qZs@$cEX>%AKRp~AlXWbok!oxL!MJ#U_QD|f`(9@MYc_p!5|x-E*f(uOMpl!Nd*sbZl?@PCcEeuclk+EuVl?Zw)Z0562g$eDqp%{Uz85A8EGikD+pdnRnv3yXIbF33;dKyrwq4f?7)xMt7v{;EYIQw|&XAV?d7c_9=R~1^4g{tlvLk;$imVy2+MS*H4@f9zyTljv2>HTf&gu0b&&_7OPJ(^IJ;$q_FX!#PKS>;Ukg&n_t%j_+@WzXx8R)5{`+KRKkc|U-H#@<9<S>a<TEK%Y4J|N7^Tcd9K_RdekUGI&&!;Vp@{v>p)6etSM1Upz`JYsxvSJ%Si>zIh8alL-sPj>YdN6@d<*fHK5aIAyvHR`CP;#`!Z?A@tcnJ`Xg3Ei)?hRfE_QV{c%$5;pABq3uOT0ZSwaPiv_;^QhB2aD>BSGck8dHZRe5>k!wB5R9zR#;_SF=OB{znFhT$ZZiTUf%)a1}7(!Dc<xKV&3&4DHFW_+%K(o1Lt>d6QgQso&<%oZmgwQOetRmz|r_a@Nc)iHLRs*1qU<pMem84>dtSI`;*QKYjBBf?jwkK)z0Q6|h9kUAiX7(Z1$H!0^oHPPG922elUf(k~qlYLXk0u`C_l?T6$MdlPebWW6bpIjn$>bbR@patmpue+k;Y8%TJuAG{cEtjN)tN;)?~oQGY1a_tncD4Cw0tSP&0CYZQwYFh9Z-uor30cOhUXoD+4!3CKH%5OtqxihckhQc0KTKs*)#hSD#KL{Edi7aRp^Vu0UHW7RB>_Vhsei!Q2ZSNLQyuzaECFp2D{mGEzC_VxT7xP3Xw7b3@1`fqaCTR)gI^PIHYMfzC#xe$w6%ZaU4*~@x({s@yS3r<Co?YOzfVjkZR&U9ijmqo0H4wI^mc9_@LWmhPRz5}><NF1Cn>=3I7@0$-5n7L>lr2do%u1KuwF}Di2&U89=TRzeM)VRME4+C?f^|}!Jq2jVyxrfb7-z^U9AG43YknN803t~iG#p5DOGzfKhtrac55rQ(Q8{uEmn74J4q#%IOZu@BX{eFs+$FyRE8v}mrwZ}TT@zF!dV%E;*T#*yt!R9@6U)kG*m573!QT^0Q6+YfzDty!A#iCIe(aWpM+gVp^rR`O3#hQsGI=!1^Yr&3ati}KqlIeHyrH(c^R(XX!e<tTI*YGzregG>JDjN4U&YFqbeAzktSPImzVBd_hxn9s09H)2Py~qaAulX!T8&!i$to_R5MCTlg$t!(TimDVUQUPv?taSUrACB0s$x6JKXY3yI_#AUImv4m#q`-UFXhZh#!$RT0S-d3s#=ORNZDF`cH*oSTItt)!~e;dZ=OUek6exDY5>nZ?$lkjBXQ!bU<Dj&>dZFf=0)z4F|{E?`1G`;tOlex43h{xOi(OI@v;pRU-&cO5j5*WMfL}IbQgAU0$*IV^;n*+ACRPV#|Yn3OKqj3VAoHXW&|r*puzS)v1EZ8FU6%s&^TaazEy3^MzFgURHh&=+|xZOMLc%zxIYw*Y4H3l<rfhL^=zQG9g-nclW0d~RyjTwIsAAJgCFs16vGHicYt#Uf$_K3i)q=E;=~Dpb00Y!hXP0#`$$9`K}Y~-s+8y%Jj{srPK4U@^E&GaGT+sT^K7{_MXH((U<PVO$t9G*c?sd3UAI&Fu!4O8!2Fm{?Zs(Jw=E6nzoGSTLu$gF{-ZKp^J=bg68ikDoac58iN(KpEm=B8?RJeyc_{*Jzj*XUhRfM6_EtfmN?H4YmU2t*`l?&%kr=vP=)zlDopPrD+H%LiB?T?_M6)P535c@&laqa>C3v};qh-Tq{1ALU*chkV)%QdxZrPS(w5?hhS@xImLY!FGu564C(gMEW>ee^n4UJZW9(rMy)a5^n{my}RCHx+d!&d`Xlm4{BkkdA~ifm9zOgd&p!IHADT6XHB3~d1taTgTgGbHtYzl8%>->gdar=k=aRUYmim_72Uk8524W$vV#{7{hIUPH?%DU1Mq7+$HX=S9q1nx<{@6>0*jr{&eQYU>uCJk%ibnaPO>TG?|{FT<EJh00nnO&p%28ECFrh&mj2Wx%<s5MNgBk(3FOfGtfwMeg%aHI4okbS4Z)G)%I=Zw281oD`FXW_Y;u97&Amc%gpkE^MZOQo}`(ma=iW4ssa`y>PP=uXfdHbv%TO^CYVh6}J+d+#gDe?O0}5=$PWWiN<=0x9hl`{)gGWieU_H#>{9w<j{pZ3x`N=uzIfLoG_B)3H@Q9OF6%77wZ2<9&zXf*N8_os1Fyq0RJAAEVsSM44$bWVLm$#Yd&7B7V&49yp7@A`_X%>lA9VjQ*{1Ylj`T>A`Fd@3k%#3heVr`dl(sq5nY2x%$EYFxW+5X=DNmW@Gv_!ur}(ftrCearyADyS8FKU9;T|855T)t`J=M!J7|5jk-iGIbRCZanIetwJKC{2xutn{3-mG|d5pd=Gm1*N&>cWPshAlI$JAnIfZoKwcejZZM7L#&#*>1UqX_1-lTG!%MWGSQ{l&z<(e)8q>{1^M>=w2x^(NS?<_uIRoZ;rM5I&b$$X;Q^)U{1-Qf`#^T)fYvyG8YeVSoe`==OrkyvdHb2!apmWlmiNAs#r5Zerl*%)M!x67}G3_d#u>QOjA9!EhgiDAB9-7#kuFRy9t*il}*oAO>F_D`yaUvv1xY?cF>HWl6599KiW6j@)~YN}=`xCptTQD5fX9<(yl(_k0w%=m-K&1nb2H^dE*Dw<gWLgHhS|mSJPV=Mt<s2Ll=J8+Eqj&S26a4;12n-6DJEf^B<!G7tMPD3Vz;sxw`7EV%Ij!<HI>fKeu=GynyEtan5aL`Zf+Jf8TUqjV+;y+WyK%RO29&g60~VXuW@<|PAKMJP&#Vspq=p@kus1OctXB@qWmO7BayfNf!vr*x-r&bYL+gfX|5>_<+o++HQbmOS=W?D@k;{-qXA2#KC!mlsCgJS%$lmBEdw)D5-}?LmwNx7HN&G-Owx-ge#!p}+1Z=U4NKF&TlMdARILMOe}gN6)1qg&1;S9Pz6}H_bG?LGh1Pi71>WfB*>Xk~QJHk}C0m3jDukaP<gHDZ!qye_-s6o|Xw+#f+Xb&cMn3E45~>Y!Mg%Lhs2*oA99c;hZ9^<<gK+1ZjH=6P1<1QP{iN1Imw?GR1>TI7VeWh5rab7S8~gys7E#09jF_BK6La&>^<)71L79A7PQwT;{L8US*VqJgce?RJnB21T^4LvX4ujEOqQ1IB^|x$39M3U>?ohW#b}Vyz+f97C#}?rAsF$ofaZ_>@vY6zH+fV>e7=^Md$Jc@)anxF<zYv{<WQ9a^ToioAH4sWd-lRL$E3(@qa<m{)DdMCO|8NS&RY~$}QbkEqY=ymQ$$5&6w3lT|@#W4_U6yeDK00qwVxgh(-Z{htf84<ygnaI~D{rGY5@+9Kc6|+hL8c?B=+BM*?YT2t63Nd`332jCYZ~)fzKGYOce>)05Onh<7r4tjx(*933>_mJZFnJKi0`>a-=!_B@L~5dW~CS)t_f@RY89U7-}&jh5;(tz}m+@@qoz>dxgKOi>j~W;$yHwv3DTSF0s3xJ@Uy6p4CuU*X*{K45^qtR#ZfPB)=nF}wF$X3f*O5O#NtW^?+Lu}`KVA?fNgO_K*U_?ymD$mHV|ZhT+4bTO3Eflf>$&hsTlF3@gp9$F3fS=ERnYpNVYCAkt;66fx>jY=T%g}jjp-|doqV2y}{m7>b%?=9ADXN%9eiNO6!T>uS5B@eLf1+eN{g9N+oe$V+o=2NL|q7>=J2-rutuN*D6-LSaexL4w}P<28iJGB6aaTS3NLlMJw*0U8ID7SdK0}NEkN{MVP3A-jZ-z3eN23eP>)N~Z5+>vjJ!bBmIF?(@>zNLQNHWbYq__mnWg1tBLfXac*npCvA5yI_RzfwF~v}N^$GXsj|@BME%h@x{cNf$jsjNN`pR&vYVM#pyN68MQ;vhbc|@H<1Cw-xm_Z#6}6IyCb2%;Dua`$GmV<@~+EXt(*%0PM4o4KF1kuBD_jQsq9|<*fS%9=;Vt<Sq12slgFgQC_c)o0#%E@@0i(6C7N8EQjxX3vkM8GtNe?lLzGo^&sCXH!8B0yPL37+K=*w0`jca6In&Km*L-#WN)ok96xROAuP)*@FUEg4IGk4b&0*q@)YjdTDoC@@Yl;juu&@DM`c~Y7sDsA-Jx`WoN9K_29EZ}IHz+U5lkTPj<Qaj8^~dNP)J)RDZHMbdQMKgBSsnr7yL=%6En(%>+Vu$Wn;F-x*AF#bf2*E=Fn^GsLR@1eG#Rt%h0!ldJ;=1dV9jRdx@NMn%*U&c8KAwX|M20<u3rlc^jzX`#yl7jq2qa(nNk)lB5Q71l2N`Ihd)IHx+XCve{a9##@9iL+uNgorw7s*=-aCZs9Itul0E3GGz2f;g;?*L^Wx~XX5i&m4KjX=x-U-ot`adNnmOwXz()o6A(2#9B-VDn;(LxBSZ_}#Ul|s;l*S1j8wfI=$62tYG7WT-G+VGLireJlV7Z2lUg~LTktK$wb3_Ec5O^`0dw@MOcuIiJ5KpyOa767Y}L232R<i0-HzHKQZL9Duke0g#iT2>Uf<XL6;_rjF)0a$*kJwZ{&|5NE49s`BX79SPnk#-?oW0o^eQ}ErYGPW-T$K0J|}{K>q95arUq#JU~|5ioHEZccls(Lt-$HB?je03aa_6Fgf=jI-(lq&eCHulr{*}<8NTCCHs*rJ5ITGnlZ`EG7ZC~o<v?0Y)k$QVsMPKrpvs^({%NE3jZx1uI3}j|S;n}m(q}Z3qq4Pnmo}T+!W9`mRt5Vxg-Pnha7j`Q!{0dWuc_mD`nmHhk8x1i{V4C`#O@c>L|ov;_77=Bl%Q0+aIM~ydpM%u-Aa<_)N+;e6Y6}WpTw~x((J8k9OiFW_`tHMCpz0$XHiIL8{V8Pr(IS}2L=Bwq8G#w4B+Wf+yszeT#}?suk5u2D*L{tEkqw!l|ha9F7O(17!$f3+&vKTPncnVSGM}HlyXDCV_U#!e1pDb6fry=TSvu4&YG6y5eO$1XE_gPX8pN?>o3nqb1Z9N>{O1sWIxi+H+xV=jLzSf#8)|7Y!EFOsLgeeO>$7kTSnsBvZc8W#jPU`k>y+y+YrkbMp|Y?N*cSt87mo>Y-(#(c2R2DH3>*6I|VssJ!scFMex~5#G9(Ig6jGT{21s$wzW8Q8}#?__L}xXe+Oih*_%@DONwT$;1gm2M~O6xIdBQvoL?JrFxzR|3FzCgL}9qGi-8nL{@_*Y-CBJr{^a03DoylJMd#+O7#X5{wKgwU*D}Io`c(5#4x?Pyj;$+E60*gOxINrlkQ3b2;tpQx6Zionb;`g9DLA&{5=Lb*c!Z-e*AlOpuNNKh`0DQ;8^%acLrfPiWx9?RDnZej+AB}%M0-yFeYpR*NgCl++>#@_4FV6k)uu#&j+jcVZM7WhcDU@HI>9}9Jl-)(aE}sN(elej?AKUQ=H(0+#sOv~Y3n>vz)0JZ*vwsk($yAY33KCOa460nBB|Dg-B6!qs|JQ)YIoA9hO=R`^bzUJ>&}9n)NhbeM*_0!*<iD*4dNa>MXnK}f0bo|-wES<Nd5}ls4vSshT%_7P<-Nb_<8euFMucxyp;J1t&iKfoMKglkD|<V20+TbtSfZ7BtZm7h4>x)gG<j;qu3Yep^Q`zyA&Kjf1GXB6Lv`G{d@hxWAKxWf?R2+1g8zP%IgBY$Mp(`4JG9mNO9lDT;3Va-M3MC#x}r9PW?Gnc|U)cVbtk@%nJZNxl1b|SF(eSZWVlhUG(h@-&BElmrv{!D4<UB=CbPLJB$_8MDWuy+UiT5hIe8SyX1sXW-k%WNRIQAnF+=Tlrkfs!59TL7)=j9)i%GeNZENaWARf)M(nj?`4hxn8+DT!px!UT)L4yzNqTI+fu)B!-BnoodQJ*BL~SY9<?Qvw+~TSsBpst0n3vE*<@$^@xsQmY@ay)_x}`^geck*mCOx-g8ea<v9n?+$;?FZBU|9ztppKm#I&<saX?vI|DG^oHl7uA0EoG7^r4riVMW=&k<uzN(_PLefwpvOqz}rdjN+OAcB=Y%o&&=-e<Sd-cu8`8OSm5O$i5t0}zF?s0KM4Yc2Y|$bLXAZM;FQzY4h6z{^0&5SrYe7intkQ+czI89YE+IMzd-{XFXzH3T`GS@*{;$)seDbmyfS|Gab{ocMzK90R^~oJcJ^4m?skj@pS4lYgVVK1GgkBulYz-zN~qfvjO_dNyD<4hv=>Kn`CX(k*#v`@tionCjR8^+1PBDeh$Kp~FszA?=>uJQ{JncfJP(TKyJ5Wp?qVT|r2yO>SmA<83trwXd!3cBWy-yqfeVX?)U6N0{El<AtH%sC!Xy#c+4mpMfSKvhRL_kGx#adaV_{d?KrLftlV-aZwjQPN@JEg)DVv&&r}|X$ii!7JZ}GJnI+Y=j&lAu3%MUxup-5r4FoY=rbiN5VflIpWToy}^$<o-(9hF%h|JOs|N@?2K;DJ7?TURsHf*_SS4R@=A&l%uYhjKxvjOJjP(^^`NIl^~vCAbh%W=p+)nD>|p?8ORn2tnrb-I(olgtCGt-Bl<eVSm~i={mKjHH&;I$<`P$kxLfx%uK{745-?%TpQq$c-1^j6QN^&^UARAE<<7%XpvAudc!wn{tYwQ*(2D!nQUpU9>7AP7r+vp2C%{d2e2~laxuGg&<OqL_0o^lU{xNz+}JI{{=j(IZl=<_Sn68_x1(>BzlvAx)p|CMMaj%IKfLJB$|#U(R$n!+9n@=78DH_idI8+Nf0z<aDJmW9&ALKs4iQsVuPMqKAxuWFR0k(3)x{uUFFv;9APkI-X~3?D5+7&vT`aM|)#7{JaJi;i(SVc_{(U%fcz)XtELuov1qk&eJMw;q@21O=_;?Ln)x(c<#(y7R*8;F4dF{QBDQ`A|tC?3WW+a}RJh(V+Y?f9AREw^nfsGETgNVDvizRMyNcP$px5}7>z3gw25>`T<l&)p5Q3^KnsiW8$AC4(yPh`_LhC>ucFHu$ml3SqH@~a4igEPzGdmr*k6CB(QV=AC>%}TEKF3R1J%SrTpot+9>P_mav@*$8DmxWLNp;qdm=p-S<J1n1v3Es&U6afg>A>g7*om6A5qc$Jj%sA7~L6kYDLUd6Csz8ZR7<MhCa!386dsk|WGf&tN9gJ3b8HY&y=xSb%_NI!}#?-`SXRzGo>+P)y(J;h5%umTwvBVAXhyKrG+ypjt0H7^a|Ii+5csEphQ=%*Cb;~Xuc#w4*_Gj1DSqpV$7Sm!3E^`*^GRI<hqJ{Vw{+yCqvUe=fh<ulKZ@NEby+1?|u{Q|Pvl9(gv&J<H$vSvO3OkFX{@K>*rLSa{!>DY-K7>;)m1~Xby%U`UmuGRI=oe=q?(yLl5Q4lBt){gV_$Sug{y55`SXRsON22-eS_|aHpw~ba^TwM05Wb*9b9cyMCSR~={FZrDAY{{2w8ymH8<v>idEFcUV67xnh~Ggu_2Sr>9TX@I7UB!Tf(Yc$VjzK2`w-W}?Z-+u5g#F^sMz%V0d=n9Qd;<kvhxk|x(dOP8e)P)Sur|36Ymfihk~e=F=J95%0r&pD8tGDTPS|?LHy9%I@SogqD>inACvm$CK7j}8ac+|0k$BCZO1cKmwnevnn+&<d$9CCN_^kz*~Ir&9VqC7iO90i_u5-eG28$UD~FxUWkRy7k)mt4T_p*6zXS}p)2NCSathe+v4NL^D5ZFnD~)H0=_0O3_XShJrt3kw$yKgO$233_i}C#D<sEC<*ts?xOOHr}2WGyH!;3G37|i`;<@mu$w~HukpKb&72G1WpWIy!2#L*SQ{q|U?Ks~qYPN|R?TI#|Hor)fr33HvTeh9##2$^hHqnA-dpfu06trjB8wjc$X3z_P}>d9KYNv;)WUui<XC1mOb)cZ00vWkGzTRoUp;%E&upb?Y}3Z<1iJ;5-m0=&fy6rhcP9K(QT?Zf9We;zodzD!*x*PU=>h`1QCBT-i!&W7=P3^Gnleyg~mtk^ut99LGIXc)6qB)0sj)Fav;eq>Br$Nfj{O-&bR#EzCiyaJ``uhb&6>ZB;S>yZ4r(=Z9v0D{HkMizFt*$l<1s>brwBdi?Q7x-<qw;R%n*ggTFnE~AOEj}>=Fb1|>ew+3{qpeLuz?<+-_&OJ%`oyT_WQKm_u)M-<D+r6fU-b5f*ySfGK?Et|6-C@#SIc<j3cW=dLU@v%F#Eq6C*6?=)2vPnZn4LN-is1V!1=ukZLj$r7mE)MndsKTVra!+Mw>}4_%;P~C}CeRkr8-Nx8~k^5rvoa8zv*RFQ|}TmE;TOst%*8J6aZ^bEGbs1D54ioU8UWkiiPQ+D=G;LMp5)jW-n+4akt61a7;Vw%lU$>0PZ$Gp4G>Q1nE&F331%Xi=9_?&bvr<}-Xp1T&L*_eR|bQN1U>uS*G6iDu(UG&eQI1NWK&Vumh=rIpgY=h9)V!6H?{NkM`>Ap?WTNka8M?fie}k%Xy8H`ZJemg)d$O{f{OIxMdv)Ls%aw@(+oqOTp<1Uu@Jz4Dj!pqlox?K6O)pK&TI3;TeSoz8^+g_5<^W3dE<y|&Jzji*qHV3OGxkgT|TEJ;!EZLu3k9@1!M$>-r9>z1K$FY`wH1qfI=I{`YX9x8iZoHU%k=9y7U$h;i<2#ECP7_2U^QTY5;1QyG!J=Y%r(NQvNBvh|QyzqT8g}{3Qol<%kw!U^FOv!aH5T1B>l{oUyq}RBb#Z|0c<xJ~%1=9rHbOnLj5+=CwO0>Cw(ORys2?)>!ReuC;OaU|k2=bmB3^OOX){`eKEpoSbsb)U|cQbepzD+94?9xy{jzIGrT|6L$gtuY8vLy}Vll9*mk@uPx*rxu90ATBS!J*kg>BZDczzVqFxO`(Phr~31-0#cM%g2ck&NsVBXQ#eTU?O<>H_g@!^BA4E`Nid(T6^c^{>hCGv3tUNfb9)rRc#_a0o}Z&PC5CshNGYfPrSE_ZD#aYm^R|gVHI)<#M&&c_J3K>c7mlN+dq&=>WaJY2}(69Y3qxa#VVd!D|n}Xz#jN_gZcDuqifoirq_fJ#r~(XpSEt!)(k)~X+La$l1s#612^NxEz7bakj#?g<ig3=y!0zQ{u1XL%}6swsI-`W+b2mT+XJ)=q=v(z8^IZ@)LwSHacTElzpPzOrSQBk@ohsF5p1N{R>QY<@v%4C>3}9U@rHckCW){5Hi5Z(rXtk`DLY}w2nB4)1KQ1yB}d?LxH&M)FvA?z>8hZ81`&~k>}ESY2&M-7wbEVOM*k??2khSrirC3SRi1pgXkt7>9sJ5IWs)hg2_@+q9ttqV7(K=d0aXGt0yhG3o8tjt)xWMUy%%nqi12^E@_z8Wi=xO1O+~g>_byrU?9ruE?~o<A<U1UhHrUXl--8PIb?3F+>Rc0LO40eqwu51ub<xf$3D=zpd(?qmXDVK^Xwbs@v7AXnWUuATMn_af)Fi~nhCVm@gmhyGU;H4_qRo-xRz#sWCrw6k5k1Fash0Z!erCkXyyf!*(*Q>UA0O6ElM7X;WwfSdYGxFz4&3HqGopYpH<Zz2tftLrPH0PX)8o-?MQjIGK^=2<Nn{_+IxM@Y1mPwmq$ftbi*k8S-7dspWJKD|WmlKGV&-XzgiLBAGxA<%r9Cav#u2JyrnT|bmCZzXpO9v!x#`|)&Z+QsHHvCdr;%bEc52hAzJ-<sifdXnqBx#Y9NnpAC24zF<_QIL5e8BVTQu%7F*<sY=}Z&N3rmWPK6Rd09hr&4k~*ZzM%(65^_*x^A#*(;D@}@1%hH5wGi13anmaEzIMuYwqOcM&7iQXO+Z>NZWgHL3GXROyvy(tL5pE@EM@B|ItgW*|ur@Oa(X5!7sX9%Y71=pgkU;M9+@no85)S|JM%vb@mUVD_aZ@>tyKvEGq~ks?*fXcclksq#xqU8l4HV2Tp>$`4%ikQKqv%;hQ%ANdAzr|OK6Nv~=E$78oXHo_JW&aQjAlm40U<h}1r8z-BuG7LVqq}aVpgGx4i9QxRy=(2nk;?Mfq7I>Nw*>*nI{@f8{v`RfWSbY!~<uS#B+C<@5R~i9Tm!DS_E*(Oq|K3!~-|{$L%Nb9sx=jFW<k$6F<6SRWS1}>L7v~{OSA7`34F&B7DfMjuGQOONS=6S3`Gx>knJfcxX8@oO+53#UmgZdE@JhRT&|&pseI2{o#}(iuPOgXFx{drpQ3}{rmZB(q@}S_idA#{;sqNAETg#zx+GI6x6ix{~f-L+P`;7I>mKnyeepR9zD4B0*U#d?DV7nX2~xlRDxrxQJ#QEDoyIqv+l`d<lw*JTX-P7_rkyW-J!~kzw5if_2nE=___UTt29-o$`YYZb*uysUq$6M6-CyxUh#|11E?m|y<S-;yJLO5lD%Vj>*_2LeVA{oN=jPaAzk+Ec#NbC3@xd6Ua#u6{v^=r6e>$PJ~J#Oh7=@=0z)LhmPARCakBB>wa`hwq}cr=?!R;yi?1u6HwYmMvRsikD@aU_AkwuNR^&$c-Wg_{tiz}tQY92@4LIOn*)X}Lq)Nw~atc+l>rJU-$!oo_2Vaz4Vf!CQBnd|IGWrbv|Jpm?$7$EmsE)R&sH`Fk_a5Idok=4?0--{aWu}&GoZv(voj%-LNt)6$S#8BGh!QYzU8XB_PHdD#(^L)FT~8NvUDtIT^x4nr*1PR)dS0*W_}+UrFE$qF8-5>Gx&2}(ABfoMdlN_D>-kr7OF%^Q#q#;ZsJKsgT$LnNbxcs=6}|Ixk*l}-_^2f1DX5Lj+Hs64`$WkHEy{#$zF#|>l>ektN$i%fLeVHOI7>`W7>+3LB5#R(Z@*v+?Y^pI)dXEo8$x-g$AE@ZlVyfL95F~I%|(bTW3N=|qa;-5mAty*sCr4HI-lsU=gSi&pgoy$h2%muWf2D!yg(U8_Q`13w74kmK1elfMia-gvAAra6N`X|PdGG9`#=#CX_2*^h?QQiBtelh`Rb?<eXREDjd<1j91XZS$d@15F+8ZGLgUVH(YHLUQ;@P*oqYLpk%2h#&oNrpb4UaLX|jumsE`f6vylTa>q*GrSR7AeKV4>3s*clg!9T&+%uiWqVhB@^pc##z)O@;Kp+xF|<wIkUf?A0Axq$%Y(;^Y1pARfmI~rvRa9kM1me?w0;`_nvKSJ)!H-$026)*0&ZR*hVpLBltn%_F~<yMzd<*Ru_9<}LI2#pgO{;&`eKflJF(2z{{#ct<#9HZ1;V|{Uajqm=ni_f%Vu=nRuzRyY+&IGfO;{TkVk9tMIa`n9{Y2pXjA!DlX4*5RJjjE|KEM|sBN`^(ZMizS|##gPT<vqg!QkM)65>{p}mll(&+vSS&a;&z?Te<B+jwX@vPbFz3ZJHX=jM!DSbbk`dFKB`aUht34S%sw`!i@`iGmzZZTUIEdkMBjYIY$3B>Ansnd>kdDNPizm?IPN?ZC|{g2@Z&oSFC04sEDLL_FoXXH*!D!hMZ%J(mISWQrg`~l&Sw3eC2W&s{YhNip6r|k5H0~@N<eiJ_grqfI$AW-6_219!-nhd%YV(gtJNk<L9$Me1;v`&2F+hJT@?ILTECA1c(mL{p*ZDzMMa<=F)Yr_cuT!06o6=(szGlhJRdn#lBiO@Om9ehjKArZozAAKE72c#o3C_s#Kh*!l7v5Usku!>Mik^CDdmKr7QeSRGeH)ri8(O*eH=PB7}ws%mN=ee7-sJm+8o8n8vTevzPJZet$oP4n5=AUk~NS%f!q#>`VqT4U5m2C`BqVG?|IXR3L)@q}J|cwgd(OTVg|F#ETF<2p9S@`K){rBQi#O_`ruDfuh9!zWLnUx4S>svOu$)f%=$aAd(-<bcn7hJeTgG(HtNbjg8_!|GI`yG(@;g^MGuxXQze;eD3Lz7X$gr`>*GZw@s$T=WPfWG+B%^crb$GH~|U~eDC0bosknB)SzX6enDOnIE(}sp}aU^5bgvbkkBz&-Vj6^S%`Aqe;_LeVXLqjgz$b@ok9lwFS;|!j^3(PkUnBE%GlT?vCHFoFX3a!QJ&b4_%#MO@+IYk0pb7>BMkVg1v>R%kx~f2{<9;%CP2rn@X&E&K-CDDZfkY4v!Hf<;Pqg9-ObF|@@?Dvw{6=#yp-+GxiOY@vDs`a+GeL_l9Y&uvy<Tv{&#%+_^sEKGMpmkNR><<Bo!VgA8&0!i>hL@x|%AScayUsLz59j9nj*8tb_lagmL+@CT1rTukMZ9t2m0wxam_R`!<SR)U|DtZEls2h((nMKW{27t8$colz$Z|jN>vN(dRQwE}i-4K0G)PliS^mxaq*07!@%giAQCMAPBmKLT$6Rr-hQOajLGUq`9{t34wqBlP~}j7!pY2@n}364u@fqNPZ;2Mw6AC2p0zJV0jc+VKf671}HGV01ONW1{w&B&mwuaDhlzTWE+;7!ze_eD0pqpEL)bnT0~$-eXg(1avae0^BGTtNvj&H8^U46Y4&e?^BSJC@CCD_Q4N=XBPO*@RL^C7KbM)m1suJkBBkowsgInUcKm5ZugB;(I4vTivP;iiH<GdD%V}DgGVGDORL;E#g6bFr`L7(~>}@t~w>~r&{*+lcRgWetCIbWQ##{KKl46Xd?7OHU7a;D*2N+%dW&iuDnrlep+dY5Mg3>FO@Do1;0-6m#`!lapcKHG;iP7#O0K|M0+zv69FK@gZH9#EPlu$Y~^6%wB2T`Vy(T3kW9WSlDe(ZCcmW;M2#zCHukD~3tAb16cECX$S>6P6DaqXi$&f^P_v^lTPJgs?mqbI`SMBj9XcjJsgUYPbDC&<=H#@`cK3+2`L>1a+~Dm3f_Q9(u!UzX^pvz<r+>%qW=drhqH^+jkTr2xr|`KpdK{>A6Tmmz3m_vMm)BFGBda;B+}HE-OIe?NlKiF<;+vd1c#l0aoMWPHz>iuWB>Q6+?s{{U+qnXg^n2{4r%K1n4e^VuUsTW<B(hS-KCI*gX;6rg?|WdwH<txLr-$zA=+2yW~Opj(@p=V$<1q#1H77kmv4)c_tcdpW_b<v`3QIImU<OoBiJ(lQ3(5B2|q`=MH{33SMCy*hI;#cYJb2}8f@2@1fljvNLgQEk))Js;`H)-~OY)$%+saIB%hP~xmCziW#@WM=d)N^ijF6-f?LfvV#52+s2ol6!g$o7^7V+tlf}f+M#dM6zX+Z!wid4_vUQ5<gNBDQe6v?@iICU=J{kQ?$4L98ptq`?GO0^G%hE1dxeN;A97wwSELYB$+kU4#ql9<p50~eHFv-F_^gQD;P8AJ_U<bfu5f#JZBT4Z>byA0tq5O_Sn;Mc^+yus6m%}%i9evzK@WE<AR=@*ih!#NKGzmt*Zm?LgO%G0V)<_)=~aO`*7jNY$q+m#TEE`VqO!Ayn280gs`r~!llGjE^*jtHnrvJ-z12u)llsD_3WBT#jluKKlaLi6|4Rsp#`VpLC4n42ECxD5bkW(d91Wljx>aDhq?r5Z=y<~U!`Q&hVwgKn{uoGy+d39OuU*-tH1SsZJ~N)HF8RH2AW{?=0v0%v<H03#(anx8pT-{z`stp>NWK6g>8#Vo*;lZ5G3=*ZOaRIZMmR}0azn6Ao`^!=Lx%3jAlVHc)WT-OKVN8vU^mt=tf4T+T|bRDrVxn)%jN+Qn$6cXUe4*H`|${@71xW?E+FjtNa`VKFumlh_jV76>ewZw-5`y%mq#t28MTaOI<ywm_A#%R{YTO2J6aopOrK*Ti=28p~+|3f2E~&5&0x$|CR*|)8Q1sj7<^nmMqEY*OGQsU-JYJ_c2|rwHqZub}XKb=6T&EJsAo3I5<jnW~F6n_zQYLhimtm4W1o5#U*3VcSPsLd5EHxiJ*`afr(@F2yGr3Xy98d!8s|U)0Pqd-HDbULuOJCuZZW(Bv8z@SjWG_%sS?W1Y5w?i%moOQov|-nV@5`8Ryt~9GWSM*CzFD0Z5hG=?-?WgB?n}yQ)MzD)_NLgu}<j4@lS>B&JS%Bgv(aL+XK9lX%%K@nmfaEoM<MvDe7`y~TI73{~kB*lP%D0N%irnp}2^FzelVgos&dPNw;g5Tngpi^(plptLiqvwd)a8j5hKvy(DQ!b2K7+C!%J0IO7lc@j+$DnC)^tg}u=v*?{&o8QWPK)R&8<=OTQ)Gy?b#%m0He?SwdSwRRjlD1nYAb^sUbrflw88e0q(&CNL);rbRU$ff*4EvluCOR@*mdh{Lea@;Ytk3EGaOS%!bHf==BgHSZG7hW7GIN?I5*QTsZ!@wpl0z16Gd1{gS*;jvjJ8BJ>z23%E{ZZ*E{^z<v`Q8^*>+tKm%>NJ2wKu<CgD6N=Y9OVxekP8X5Y5r3|13?+h@=q#DH@<Ai(OG3iNAcO~M#0PCbGWoT)lb?Pfc!qMIsot{-Y_;*b8+)Wgbp5w?33j~Z4aKW#fc@#L#ygR8!HBDAtTsSE%Kp5$g)Jn`S4RXOtkUG+6qJ(qUTgP#y*W6YoJvq1l)0D&R$%Aa~M1P6FxF}>?Rf2es)u0_@gPw6XpmyUv_r~X30`Fjd>$A-#ECPJfjMKH*~sG@zN7pPan&b_Z@Ng(~P^-+11S_#Z-6vp(OVuBvew>D<T05sC7NC31IPf!;^KsB&V7Kv3Lr!G@K#o`a+5w>(~IjXgk(|G?Qx$R^s<!zKX)DIh8*hpB!7`mMM(M&v)T1L!Hmtoe~^Q8BMprUN9JrBN-khuKj>jvvSMYoRS&gO;~cF=OInbnYjtdbL<_*!Z^&Iw#5=qRS1D)#52$(-CwB-i%)<KgzQ64gYeBK<MMnHWP#fFjGJ0kwBiqfGLlAkDwW#Mh8<JGv+lJ;nffG(;DjCZa_@8Fp3=1JiD?oz?x^Sy`^*8T!oPOLc4q&TMRCbh;a)5U{g&2jc)ShU}&QAxDmi1#6$rXzKyt@K?*i`4tiHMc6{*_Q1a)`2rEwvwEjIMAh1(h7pnm9EZFUtZc%adJI|zmL<`hC}Nuj7eIi!GFk1%k{i&<s<b2a%-TbGjDgJ%AQsVZX&K=*h38|?+fQ|1E!sRL$`j(ai&P}SYg5?6j`UYi>Ko9-SFTeywhJ;Tg@d>(_o>w=c{jvB*poABu3sHrP}M--aat`c88hP!HUBpj#4@#8mwek;G~JOkF95-{i~EYF-W~x|M6@c%mS)+*C6tR@IJjXh)4~bDNc8~flB!DHW}T!pJwIYwS7<&-`Q`JYH*qmNO``Sn&TI#2WcFD$QvhOTO}tbOXJt3Z@sC_~PP#~Mh9dkv8W?DVD=F^juXL@?3oR!((uNIdY5@fbIavyrJTw*v@bl6OofAV@H%_nw#c-XO3V6YG$)$;ukt9fT^#-{CN*bw$r37D?=#@;}n3>R=7vFfviQBR6uV=e-1be_0!poU)?cY7%l4gkQ!ZWg9kcRk{8#epn?JSCvY$15?Xy2}_Olqei(hj=e;d>C$S}+3e*D78(Tzk<%-qZEbcj&fRjES2mAOr{=P_b<TWHA^@!FTwRt=z8i==g1(tyS)IGx77v9Sh)WEBQHfUAK5}2tN_G+#lnwZV;7-nsgu<9Um5nL#BWCD??S@#4xaK@v=znI>%7qwCBO|7K`(quVPR_+};5e4rTy(&ZXtx8_C{eMw7(V?@&BZ7U){Zt9&svWdNQjsr*dgr!7_w7FRigGizK?QZh!12LRB`JKs>s$bAs_I!PA0R}^rueXp-I5;T{a;w4$|P0;fTga|cYbAe;a^^!F}h#54}N?I6E<f;Ewd^z!auf8zS@k?PZKKB*cG>~TB!OS)n$B~C{L<k=q1AkP&dlk*E5PoAQWryLU``=&<Io-Tfm!i9*cNhc#K<HeSYo#Mb8N~!Iix~olId@^YJF~iiTe+u)bIun8$kQ;^;pY{Xw5+5g#<HhdVzXYB4PLptI&aNj;AT=(I$nOCvQ5l19527j%J3~*Z+ECrdnoee{>9tsY2$~_gI<><bn7Es9h(D~3tDjKgP5v^Iak2aZV-|3>@b}9Eau}J23&*L995&Vmi2v@U?;GMbcL(${b+2f`6CVuyWi(S`@Igj3jv|X^xDAxsy2i&I>OChT<%nSZNG#)m93>v`KLkXgWy?^zg8R=(#ZvZyHXl#h@1<7(V2aG;;jb`hivUE?W#*|BBo{C;_C}9U(H#Bn#gNrz9G|3cnwoPe23$WuNZz7E@UDQ+4d|t?SlILDbOE!S?uJzaDc)FUh>0{impo9d-Z<*S6ti`^M&6Qyg1Yx>4-<N_HkPpJ|CbYppN{ZzwJ1-rT{BGGrC`2KjMCpUU{1`n3zH2E&<mEonjqYLVS|F;n$F~2Q>wt0U}WcJOWsWD%8KR=NAGk$tKTZ*T_=|uvN|A00-S()V0vbf$1VW6%tjjF(nM72;Ny0ZW>$AC9n53UEu=g(yMKtkKRYTz`{?>_fSURzEd_{-m5n@?DbJVo0ykfd@UHQ`E5jp3$zS{3Fj!Ntx(NG%|iXic3;?uSgWD@hsDe`k)!dy?M-{)p<zO;XI*aCYF_1=7|VBeDtO(*vk7`|P~#l`idO48U}&EnhOszHXv_h8*CA+tL4%e0LQjMK5K6{~p*mF|+mo=kJGW)Xc=5%U=SIqA#Aq}%c<YC&Az;0q1<a$lW9Dd)>?1Ys(r|UtrX_v%6fHH_07CxiEfS))hiNxJQ?J8CK&L7dfA;PW;VK?_r+!jv5+7oUpSrfs8azXuXu*fR4V8Nq9bygF2&K<Uyb!38l{ySUta~m@#?ahpDtXrtTRJEM^b*lh*Eb{bY)F=^4_q3pdg2kGhJeZ~l0ftwm^EY)v@nOz_bZ_`v>>#xMC?VP;E+WaO`@tz5`mgsdaH7%0`~i>-SGIo-(_Kl2Tl(lcy4PwES-!R<S>J3_tIA2h*FBObt>*P_!po59dQoAEW^AmWqnPnP@ED7sM|(5P3*qLSBd$<wS0jewV;{OgSiKE%}ZHY8S}QM2E8yOb%(%4Upw`fuH6jcKGHY6lug3ZjM7(FTfIuluqL|pxJjJ6AgEs`gv&1;zK?O&F<Y210h=JSz7~nNRY#3N(=y3xbKmnHI~yfXU~+rC5iGWAy^RSI8x8I+MUZQMS|-F^7ThQxT`VV;`)?5K1tF2t-l^Vs>eGP%LN<p8=n>(SP^iGgX+}uIy^%1*4HAA(TdLIYW1CJ2eI^x{GV;wpeT80*<{Zes18LMK7SO=WOw7bO$)-K|Ta|52JWB?k_+OEjZ;REofv4C%3-boqRHk+4m@AlcWk$<GE2XVDS_c41r%-SFXjn;-A2cOGmt=Pj97Wqf<fIBRAv#b)Ou*OBpPo?a2%Gr^Xv5J^M+kF5{tALJ{plz|*scVOf#_E?X!PZkKRLBX??^lP`-G|V;XXW_HyY69@gCyLEp3%Wve~Ap&-UoQ5hm0>M`u6eSw(1%8PQD>V{`+#aU~T-@gN(-sdyMkYC;Qom%$?sa3OHww$~dPsIa2dCYgR!+)BL%G=i&|CdMe_4|ucv%Qyt}cEB(6K?quuI>m!g4j*nPhCV^8fZZ9zj?eYpQX)0zSZQ6u9v>~%Ura}jx^s_An+6@{b!dl%>B-zC6pG_#cxMin;eAFLYH`<TTHf0#Oyq$e$f+T6p`yqdxfHDBdQj?+4B(NyM_?QSe6&i;r*9oceU>p3Qxt>*bC#|RF##mxq!uPq@y*l{xSw+y5`^NYCIrh%|Cj!3xI?@d)<X>x{pPCq;AT-TUDG{|LYAgX31Yw47?J(nkoM_Cd6?i*Ay%Hn`0tcPb<*-+6}y5xBtb(N=^qSDh4<y8dc3ZBN)Lct8;KukaVIJKj7kL<JT1|6sAHDkjT}}~ZGVz@Q?gdh@el2|?GTjmWaFjwrbC^%Rz(oBwZB2`rh1lU>~j>BHHDyn#87JT(^GuwV38#|n&yX2<X^#;eJW=6ACd*bIehBTO%o@=a9Cdl$~Za5<|&GFmqbaSs{qCDUh_r*xW3YqO@)UDV{TR)k=h;Fc89V=djn$6HbFC-w`hQMzEx?2TaRiGEk!8txFDcH55layRIGNno7H(OcL`Y+Mp&7M*~D(316g*mdWyYDtbCrjc2V>nce%s}urgTPVSW)U-wH0p4I9cFZ;UzxW$~h?fJXJMU2B2X(Ul7@p(-s4;CmgGkq>(3Fn>p}ba3wl*dK-6Z67i%D5FMUFY`Z2ONRm@o-@vNK(LbhRJ<3U82OA=DMZ@Fdd5;-2jCd?sDV>C8?_gt<|r@vrpi@ZRT*XznsFMjYHt?{SLG@Y6L5V3rke&#Fp~UyuJo`MvUWs<C`KL>BEi@no~AE^_5%m|&uyd9TlovIUlW+jNuTo8Y?Ck|3u3|&hMSbnMc^Xvc*(ay$a<+m1^~C7j`eJH^6)bk7|N+Sr!QP5r5Csn-|RT>41VK8hcK><k%~W09`(lEXze|<y$?djjfsWQhq)8Ec11fMv95Vk=)L9+5%3Pyt#??17RYPR<#S9=e1Rdrm}E_olCT`V!0g%ll}ss<K2d`X-7JF4c=rpg60>oHHBb+oECU-@AX1XJW2cOj?)(~B+W5tv{Lxg5Ekr^LHXG4AyHe9oCVX+z^W0w@{t%VCt*T|yc@448_?|O#+0Kva)@6f9++z|$ci~Qazdpb4X+VW$xD!5N2d~!}<*EP+BYlJk%P}vsN6JUT9BP;dAt4NV=OXO+jl)%tUxEtla0_~X(e_`EyF@l)Jwef>PNUrQXA=Fw6ZeIt%Q|5Nlwe?Oq55xFxI#fc{;~_F4e=dXqbg^Ox&&M6_Ds&Yq7dCod|Bxr@j2ye5~-fmnTE@=nHKOMakP11O%J;dF=TsL?_!I#JcftDQ|jAk-a8kSLS)~QI~^$T{P)awY@6qe_g3$v;WW7o*un|w{92Tw$ox3L9)W)pVILRK&>wa=i>*A$rX1TXR9A4_!@Bx=fx13=;T3GLcwRw88V_JfvfgsMf~7<)u;A)_I9M>!*RBOm_baljW5_zgQ4q|W&IfuQk*j6rBIv&;G`$32sr`h0!0^+8dE%m<(DpBU=_f1$un~Lq33IA&^{!9oHvm6jyZ6bEVNw@u2-t9$)&UZM(RTmD{)AEAZ&o-9Sr<h>)-^PLueyg_q>ym7NTJq!2<#gvU@DT;HdJeo!eeb{p^8zYFxMwiXu(^akYy6k6N-xX@hUW;5c5&?L}HP;wA&CcIi(Ym?+KS3BJjdI@0r<5$@ZmNUaiD7THO4mA8Qgs`&}r1!oJ`23B^-ls+QR7x<9SyVHXMyq?H?%y6Q395{xUs=n&5u6p}Tr6+;dRz1Vgb6YoSCT!mJfeqzIb#b#PIi$p+IL3P(gxGf#Sl@-#gSDqyc2&rZXs~EGV1sJ?G-eGY_k{P$zK#xAz6$JS$OOS)8F9}(6)f#mZ7q`<b&@RK`yeF?hYN$4o+~XN8CM+DLt=*(fk-Sa(v*s)W8eU^p#uCv-RUJ-}2-UTl0Orp|*xMd=Mw|rxgPMOnY2avBqBtaIUM=*H5Qr5OOpbkiryE3{xK^fq>yxU)gBDXxEjSzYytSvrWFH&rNnu0oWDun>amq2nRQo3aiT&PC?ITQR?F3xjIg~QsITbJ&PwZq)%(SNLqm|5RaY{L%-eu#EX@P@!W<gVf0LZXm%)U~5;x?p-HoA{*Cz`&g8?i<4eR=pffPigSbTTiyQUeZga<a52*w`qD`tK@vKA7nK;KS-3M8HEGjVFx|GX8*vzo9A#RM+2|h?F7Cv}s2Lb`!V&`Pc)CX_QM*<q|$gNzA~`;W16Mj0I}=IY+wWQW(j_V>E<b12BC%fvpd5TWBi*^R|%J|64B{!v->hKVVV~{D>z)Jm(=qp2sB@HiUOupZ-Ct>Ftwct46Thftha%0W91H5q~3gdL=7ClHf5QKZFK1|EbJzp^a3MXdT$Z?ChIN{#TO9g-8RxVDeF%fTGBSfT{Yi(gVaLLh@z^yu;De3Pvn8YgU5CikTd=aWdR_L)8o!e(Y#;BX49y=&IB<sm2|HsXF%<yM>Qj4_xC(AB=>QkgYstp(PR;8c^~HgBKbH_dpNL{xJ7nDaOt4fN9$`XcGaz?_BTR=a+@JYdi@wqTO9E;}eE~MN?y|u^#XoZ;D=sw?a%p@>l30foDs9u-ehpc!A2+D0smTYXiOu!dj$_(;wqXfMa}Y+}rw%V<kQ2U5Dnjx|K|fTI5vI?SzII5+zgyzIyGqo{JuuCxUyhAi+Q=Jrb^_QMLIYpvL4PGN`K4F+9SIC|_S#KiLVw>3SjFIe*I>YDsaU*0TvyA|UtO5t(Mwzfdsm%8r^q=!?b_R_KK`c`hl<G(;CV!RA4IpGZ~?!qSS1@7k4fl3Ame`fclW{iuysQ-k<u%6C&e9EKHtL*^t#0CQW?vO*NxY3SsfU|co=WH6L*^aBjZ2s3<^Gz|YD<j_oVX0^JJQU%trV90T~k0sNIep=%7CwVf}o~t#D_Z3S&h7OO4XuRzU&R}+LEmr#Fd<ICr5cDy@`@Hpb#?w&TvQS!n;s0s&9Gs8b9{0vs6RO}2J~t4e5J2=R<;*=UqDn1y`87bq3e5-9_U8VTEALD3hn6sv8o2;J9zQx+6KQ`_j)(GnM}aX3x%w^sS(w?SE9l*PG<T~Q7Ty8%6%|1zE?YcAG~Gi-YaF=s2+H`1S73|P-<=4j760KcO|-tq#e3>1PUi2HxhSHT0g6d;)<UYy>)^a*(IO|vyGeV}8xe{E)CTFmu?d1Ub&^JgoWRLRVXz1y5MoHl7EmBrdm>mzudaCfDV{wslbmS?>B1z8`egU(Pz&l3?M+Y@i!IBg&SyKcOlFkx^2Y$0T>x|SeEu(5;qYjMzZ!6ByeRfkWISJNJ^;tjdAE>7^4J1jEi6u^Ek~J<YM-`F6>%C>r!zp_8iNe40;$WAkDIATpu%zKG|-SqeoVGG{Ak_y432eCTxee!X|8Tr&f8dW-Z?_09gjI92Tg7Zdv3wVPjGU619|H##E>JBp4XJ5T=^nEmmFpiB#Iehbk+)UDJk2IBYE!84V9EM=!Oh&wq3tin|jwq3a}+86htq_)>p)=#E!Syk1QuPI~p1u9xvN%wOHRO))~<2*1pLrIVFo<_(l=4cKvad=or5(k31mkSQworQOg)U`C~K#Idi5p?Xj2>s?!F#5Ne2z(lqtS4?4C-X1Sh~N|bdfGXJszl%$qaW-XcWum5`Et=z=s7T%0O^YGCgs1Q9`-#L`!{2tuVh62i#;c+&T_%iA(EJN|3rZuE{K0gAA60{D03QK}l_E{28%5+S>XG*x=Ac)q~kk482F~uU=PU0c#)b!YEP8VsH2TA)NRg$DmRfSx$i~tgZKeKFCXY2IGuRu2|4>w+ba`bI<{*vY;_O_NQOs$PMyCiGAwn+_bW-_5iyubv^m^Hf*f^A%9d$s6IOvFsj6k9CF?qaXOS_V|B+>y(b`z7~}5Z2d);Md~+V}wQ{e^8FP_y&{kM2#pszriOKh*E?gY~!X#c<VjO+se%>=o>zMruw;r*)^VO)*HBg%T;3rS?Ek7AKrvgNk~2wKR%HaLkeFZmXV=fW$mB_>@i9=<co2R%_){*n*%RwD16N|g%Pcx!Ff@y3w4VU>Jt(fL!V#D^!Se=O(kMvATe0!$pH#h84ggSzo6>}?9XC2q(DbI=H0}L59{PtF!HNTai18RYVScpcMzvZX&DZ=W-XjI4@(u{R6)8iT+XQequ%5!s<#b_WD3b?ps5?chJyets>-LRz{(>%%oQgwBh4sUU!MU%JV5mZC8)paADsA8rTIJ&^w|z3dh$@G@zDSj4HS;r@Jy&kGRE48c71dH4(Ou;In|j3CcAZs1ysjkq%0D_bW~;X&x16hl^P2Ox@%%fU^X&(r`1$MA<0<b4zG0oJ!S1V((ux5(bO6Soan<)+XCZjbfe3MExfKZ_Uwyw)N0~k8NVsIvG%DdjQ9kNt7oo<@isuXbGgw7U-(mu?ynX&)1{1)<GQpuuwcyk^!7;-0=UF_IK~yg(HQ-l2bV3DZ0#|pLRnxu+{jLivV(IP+}6%)0ycG13iQ-&J0AAUsTaDnAd;W09oUWx+`0?guEw2E-19<6SE%oSbN&cazRRP3bQMu%_B*Rek=S;e_!QD!^iMCO@V;IqB1JHO>2I&hR#w0GtpJO7&YaHlvxZ|q{?qiTqE345>SL+?*@~?Fvie1p=PC6);o2Oj)nG)xWJH%*=0egt#vR^cufNf@ZHRU~TX&|sQhuJhI;+^g<)APx(ak$!@p}F?f*7<D7Pasj&E@etDk7k)3JxcUf<g)w$uqLDJ}y|N@WGSGd~r~-nwSCE$aZ7)b}Tzr-4=wEpA5)0z%U|tnxS^>*LE5)qnFR0FV3OTNFyijq%a_?dvjeRQ8?XQ>kkRILEe<#t0N;8-ybq{y)DA2qBRx|#$nUDMrtzBQfOe}gmDFinqf5H6vr8=AE{y<wmzSP!T6A0ZJYeA!bFjmXg8u_)>qbqP--H!ad+H}4l4j|sISP!VaTk;710Sqe{)R~QkPomIY?X`zvvMx(rd%;RS1q&Sb|bfw*`79SzO{^zoDv)t2g3&GgU)~ZIoYw8MDkJAEEE1Rz8K=YP;P=hm%4L{^p%^wl5lZn`X$PD%RET((<Zb8EHLnJoZkMMnCEL5lah~4S$h`E})@eG9AVI80fNKq_@e_W2<OrhJi->f`bf4R5-{<7;cXE$4L`pas5PImmrm+u>OIn-?y;vL4jj9Cqyab#&wg^Fw0gdGMdXSVJ2fnV{p8T+-<~2J84$~8f&e`j7x`dDLnUioFSGW<8tWSzV^wXL-IPDkzLHcyOb(Etn2K`9z(tm7L6~vw&TOnflH{~F|o-$hkM}UCv7F%VW_nSK+<%;&Q;?Gomn>aKot1kJ@HkrO(GjiV)<s%Voaa8;nO&Pjta>-m(D2Xi(LhD5Ir1lVg`g}z~+|&Kjbc=PUo2?#4cn&LgOg2T>42UBt75HSjsI_!7NCN<Iy9Mg{8ASh1OMX>~j@0b@eP{dqT&tn_J}x1ln%r9K)y|cOvFub6rjf2=y^K*E|oNb<JcC!^gd9df?U2ga+h4Da1d^H+}srOU^n-N1y4i6pO-eT~Usc0>ikuY|#C>w>G5o01s)D;ZQii7_!001;hU~RAW#4ip@lMEfpRE!wB3A(7Bi;-8#EYb_=;x@#}(R42VjzA1-$o?>7B?v5^RNellAa0>enYKi~v_k^U7MYP@IyPm8HfO(;Z?yqMz3S4HMEdDx%^de4IAT7U_pBaC0U{CRyXOkliHWM^p)uF3BxEWYx&ptoNyPh35)g+?H)$zhu`_f)<NO>!_8O$J%>Ilxqusj1;3D*#d7Y?M$;q{SwFPhghlKy#31zgi)O9lyuRlZzGd!~PuKrc(>}08lW`?8kCe;e*0BP!*eBB7EJIPt}5#g$B00|E2M8=8VQ>OtC2OgL-H!ZZ4O%fL+ea3+s&Cq3JW^P7Jh40b-Y;@3`00bHApYh50b$NyUnzksX>AN}g4I$KCP4h2!Ijq&HMT9{bb*ZCQ+{lwcbezHWyjL*33#j48{cV<Oj(TkxoIOluy2x9740MfzQ*`A(ExjB0nf+sac+0g3w?ov>U0z8KwdG5UH(B!BLNTQDi1+YnW8dQW+1wLh|ZaM>;5A}-+_&#&yp&9*586^2zekl!R4Ih`9Pf$pWB0~juKvU;m{)jM>g8y@Lal!MrEW)Ef#bj2{52B3BNg645hk1nmv1i{f3$)r233T(Wr5D4rOKaLozmaNoRnW+C^iXB!m%*Fn_$8k0f7*MA2EhsbqM15!f4g5{6f!|cF5TA9Vg9hUbWOY)`8Y5Sg>w6V3T)`z2C#(JBDr41BBAUgG^pIBuNQLCVgtY9)Vwht*TwRA2$?`NDUG-64@)JU>e5+avQjZH(V~ijuZ5{fqOivA1b~_&9lK?U-S^z`9YBL7-0OYb10K47{7&iGY4GO0+A(JsX!l*eKF)Cp+{s{o*{SV^GpsD;3t#YO`$z&yjll7ojj?s=oBKKn3Y<01jA`-bS`A<J>)(eJ@eh?4TwM1GBX;0n-NbTE5$?21rHcjwfVxK}dn@#Df&0k5pyiBD@pBj%Hl_Pu`%<>l>UTt)rq(o5Gkaorz=L1hvC4|KdE^T0<EMYYS+VtfR0L-jC$DXtXRs)7G_Y+cEHza2pj}Ptl)O7i5e7TCz5J)2E<0UZX_ZPd|7_<mKb4ZDFh7@CO-pwbJy6E$cteeCl)$LBup1*d>)gqpxAqSa4!H5)!dHEnf3BXG5uBLL2M}<MY;ezU~_dz%r=qB_df&{DQ0u#<5Hlz%Er-K>?NW`(gcS1-snHOWE(~=<Z1K^RoP)Oil1kUE7C>m*skQDBmPw1OiS4mR+PO)m+bUFju7IUH=Novp#OZz|2Q9yA7YLQR;@3h?BI0j%Nu<Rp`e~|O3C~mO=__zg8=(ERlYHDIayzE93$Dk~b-Ow~hioDY@%FFf*ERx>K^UXp9g;GE&So{aK$tu$0kzr}%A?Ee37`!e<n-ATsT=xM?MoktKJoC>xcgVS%G-(I`=IG<zPvckz{lD@geSB5ykIiVbH5KSCM8c3gTtu3ce^qbu*a$E69F`7rut-V5O(V7dZO|jX{(!TOSx%@?3-Onm=yuZ;gn_U*BXhJ>PbR#vO?iX92Gx^zlXO`Q!fl4e*vJ@!)H8ZcP9e#cQZRAyuj_(95cbW_mq<<8!o?|Yt3xoz2#BsNmioodo^`%uzmz=9axTY+nE>!vxc&^vL^?yCX(c|G;6dm+x7{9L$85N&FwFXuQ7Fg)V^aVOGwOnpeo5WhM<E7x{EVm(uuv~NZ(o=)hV0wC%h~^ZAM3W|Kd*okEYk%WRslX@`~M1?EFUGRhVX2LM~<{sb>3m54$27PWi(RtPSp)UI--@RR+onTkI7Hd0G9u8PCQ)5rLD=Q+P~#Bk8G(Ij2&Qx$Q5h#NY0o}3PI7TKdzxe*q(vO(qcSQJ_NyxYGn$uHbu&!$w~=j%nei&Qj>RPU+Ylxua#zJ4@sG|Zvcj6?zsbW6&IQ11g|@~32ly$8CBzZo*-wJ>u^q7l*U*{38ewH!;u%%?M16JMgXL2kw#mBY$J~r<fwzhv-fM>Ib1)0=jf`AW0?HxToqD#WD#(Oe?CgN>@pRwwN%OkK`V8SFb>ozFYc65oZVIwE_{>JcQ93ABFZqkA<627P%vQ<xceKVE7q#9&!1i^j8NP8z+~iE5T8*m8BZw|v4L|;rFPp$UC=yD6>wX$?v%JvJm1$~uHsH`vJrjeBmOT$mlkMW%*A;pCZRMu(PFtisF#i5ctJS=R`|0-O>Jamt)$6Wz>CV7#5d;rac9L94x+y#9hzx|JrM@6w{bA)H2bQYI5l&m!<HJq^d%N7Qj-lR1a`@xkz=keoF|7Ml5*4W?5b+`7J-I@@?<y>jN(Z%rO=5Q_*${T6|RHhP2q{Yg5#hec*H|S*~B*<329sP8sFTygf`_zp`Z4MrALz3V5<KbS0rYR|Cr#YmR%e)eM{a<{CauIKR35R{<coFuC1<(m3~0gEMw#4Nom5F!(vgZBKh;Y$6yuxoo>NZnj5Ie{2=bS0Yso$39;xSUBau6_qhOf5u^oaa-KhqeCi!LY$N&x-8=;CmiQYpa^m49V!lwhd#05Q-tDU37js0n?TfG9`<sI1M`p^A*Bs$%e|Mm9g6feo2I`>PhsP^Wp!;|aWd{TS=UlGEGL$dq<yj!G`=!vZLs!zwSU&Luf<d<_YG0ex%@nSYKOe2d7@+JDk`g;?L?;igo<>AwUSJb`n@~dQx;Hd&5p!~LIaAwLv`f(0-B7jT*3L{!t+w!AyiYUv?tX;FzE0kqV<6g3{~%^XWM{X1tuOqHgOG#l2I+SacgjDQ7ektCB4)V%SyhhU;o^VJuQsrsBTLT$NVafFwlKG;R9@CS<es<Y`WD*JMM)(b)QO`3rmIq-(Mv;SoBs49BAdgUhfX8WM1D)dWNMnB5l@6QMZ^M7M`d#RCS7!E9JMAP!a%%adlKovUs;!Q)$dTfH^r&O+-I4&%p=qUzDW}ri2V(lhsXdo|LgTe5Yfy(T{i_7*l?8#U8*%Ggn9`hz=tQv*wu8EY!lTM_x}X=GkBQUA;#}j$@n!lFc@tK3!oYU{NYZ`EmKrQjn=J8rb|vz!<pHv=o|8KQEyJ0UN)G9v*UeJq#GIqH}p6#j|cPEg4-~KNH3Q*67Q}`9bL`I7ioV}2PtFiTPBQbTABd$>&LIMx!`>jBe=()vv6t?CU3=Yg(TA6MP(!bMIy!>CJo;Kmw6n_>Ky`^XstdP2i;p3i%Rh_Z<4Ww7kF>Pixq&kGO+z&-;-89T2-?`eqB7HYk~1RZ2Rx-nFrA&foz=O`c1uR%KaS?P<`7_gklgplrzbUXWn<~k3#910BDbFw6BN6;;AV?<}w$qjtq4-h8wF87foIRF>|>+@z^(FQ$stVDJ&Kr)n2vId<Cr|C^kF^yNlQ!au28k?aq*FW<-h|8r?NY7S$tNl!P=C0rlQ)@~}$YihE`J_ABNK+g(K*D4W;Np-t8O?zLsGy<B0k+l-wgX;-EvFfa*spd{;((7H&$-nK)u^dR6tMGgWBf$FxK@VQ|)HJSpLz}9U^OupMAUQ}Wpk`<MD+ku&1QbKP+ZU_mI^}aONXgG&?JGeZFnm`70y0@6jo}a1f8yl~C`kYjkfbZ2jX~#xS<Cfz|E|RyJ@hzBp)a5OU6iioI73O~kXIhRdiedjC_Yp`$1_gx6i8M6o!7bLMNCY6Ud-e*z&il#25MKCaxTi8epqb?K5rUEZr$$P@s9+_jb(|QqX!obo2K&Imzrl=$`WAwEa@2a3&%EZ~yHtYZU!yW=tA|pQXH2X8giyA}8(BKuyYJs1npTTTw*BJzsa8nI#3atQ{@DvO53QQ1I5pb*d}{@|<Vq^84qk-kf=fBn0_ZO>-bcyAKlOI)7g>LM64XJ^9vC<>Ch-nuFaG6bbIY?~A(2)AW6vZa^7`Vr$fU&S<aq_4Pe#My<i;x`EA%r16Qp<(B2Bv(;`?R*?13o}G%xr}CPRcH8IYc7r2vk1Ioxz?YA^+u?5#K;8LWBg2ZmY51*`AaT0{BULMX3#-9_S*M&(86vsbE<plj}Z)JEm1R`w{>H;2heDjzrOFhocB*Ae_-aS8k24{_hgTbX`Qs6FS9CZ?p*eAIOlo2d-~uL%-O>e4anSU>96K8fHMfPSMoJeVqth>%IRSfNoFX^nOyglf>!X(BlE47c34H9HLRk<Xn)=DC>;d&I2UExG8}Fz(~rrbLQ|dDkqGe6!N&x1mkIqxq8ZC8QksCf$i9d~Qq4{9gIQ2+53P_62+l<#$8a7Ws3z>Ve@8#AER|?~fbwJMfngcNwY25l!$owPz%4Z}K`5X@Xsb=>mOaD$PKvJDUKRch9AOkP(|G_>q(fbo6V~Q-HiXUY~I7JqMYqx+E7u`*dB-AE2%VI<MP63v)qNrFP1y=fJk|FVk3td%9fi`k2k6vT<IqDUOFRzA75r<g$^jV{*WE0Ny6zGbv@LsDw}ST@p=H`)Hy$8c&^1`CRrmh186x2WD#*kWseO08og5kQ?PgU=9oo<_8T$rHAJ7Ig7DItNRM08k+gV@M-WJB=QJ$G}#z$u}I*@ExEi0znsr!30II@Wv&K5|L}3q-^Q^f!<<5Rn$&%15XxjGJn4=JTrf@Q(rpM6z)&V{hbD%g=48w@AN_-&pyr??&zW}xhu(wrI|h!_s1eyhsmX-Sn7%IcD~*cS%Wk)EuZ3)PptDWTr$bY+^=PD|Q#J;vrA|Qx+>HD&tsWbc{lb7AM4fQY)NOF<dXi&G6ob!}m68i;#3J-1lKA}A7FX5V@ytqOM7N+`sa~Q(x?QKCJpX<~$4)aR^Doq6DLwVYg=8j;Gn*ooOpV2ytuAwgjrN!0Jukr{E6unG>r!COHV3y{RJxfam&Khf0+%heQ_)w7UedPtFcG4Lco+|_6`qp!XOxyNyhPdLb$G}=uI5ypqzueM?GY(@&u@9?O+m|wol1Zk3F#A)>#;CsWq`{=?b*T40^%IW0cz|gU}cQ2xz&D?m_hLblfVmAakV+Y8=|z8En6_0KebGzpny}>g|V2%%rlOXeiC<pA^{G}^)KVJb-*t?wQ9I<G)6xY-(Y*e%`Fl0ssi54|5A+WAeW)`2m6}1aE~cWVlL!9(2X-$C2iRyJ0P@WM}Gc(uW4CTT;Sbg!zCjn>Vc+D;kng~(e3Y^+6GzfDznH%4|npm-EP?iOe7QWIdjnloqgSnI~36`bhwsP)dU1^!<MA-ckA}=`Z$9T1A%`#!zy~jfrYQ?Zh#kuy!E$Hw#r;Lx+S6zBCL0ApHqbzQUWbNXw`H1%i?)AiH~F`(=zo$`HeW1npwQ!AP^lz-X(}(U2?c$)R>CNy<RCKyxoQWM?1ppHm{%eTdgLk&tk!gw)Jrj=lcohg&%n1tTk(J_t-MQa_GTE?}m?-$GE@w%COCR_>nvoCqJgydO!_R#E-6j20F1!&*QFrVx&N#@%8NO?UxK1Vz0>>RouIuc4hE(?-g(Tx$J_byT_hZ_zEFtP^cT-1M*KSPs6Y{iDiUG|2+8h^rAfzT&JUwb-wylb%rR7c4e%>`jb}h!?Wt)z21WL+IzD0;)Woke0aE{fqtCPg&IRLpG+h-$gX+Y$%|hqbVKzOjgjc&qVZ+y{htW4XM4O4UL!dy;aqutOa+ZYX|=3O__^mb4GcPc0Wmy%KZR%DtKEFxgK$ll@3>2!+nDKtEr3#M3m1%;Y|o2|0VSZxe2WZi93?X2-si_uV2l^j&$r`>q%V(riJW6Lu3Nuk=239+Z3&=zI#i6+OBEVT>K)!plZap=F#6B9&YI;S&z>Agz5e8|4{&J`8XIsNJC;U4VX-D21oOMvflPs~&}P`^_Wmn(tk5ie9Iaeb{Ar#!gOx%;FI6J}#|l53n#HZo37N#?>hQ&o3uLtQ&8e5tAO|$n)GP398Dl7Iy-2{<8%?`6Q|Uu84Q7R3aHf77dEAN!ljK|#^aTf_bzS5b{>&})57Z}s@<CJ0hG%$9eKF}B&3!Nk9;fJ)WhjzyD8fm=Gm+0`aAe19?3E;riNz^s)DoGtP{%$iC)lJnidJtc2uBj@ehh^q;oMNQH{E`t=Bp0D*Z?v36lxC|l0Fwvu5o}JRfaeZfRV~Z(vBDSmOvd%f^UsH56$)`N;dT*?)^&1Hw<dEkJ(k1`I7L3{!INH2pS3i>U?Rc+c7Z9)kE_^O)Vqg@q=CY;&ztVXP|k<Os0X`liA1y|1zXlx<V-m8Qh{$JiVmMG+LqH25=drES3<Hi9a~wjfXXU{PtC&J7#vxtr@=HLGgiN#)aQ9tj1V)NfYtQ^n{)hmkDunD$~^`9|9p~%q6Zkm+n%xDiM3Fhe2^~Q~~7eaM4u|n-rZ8uf@1v!*=V;A~j342R@G#TDV)>1(_IUl=IsQOOl%Ay;EifdQtt_<~_*JndePnnep3Xi7+J|u$oiUsPKw%0XTs|>zNB7E^|U(zd_Ze*l2Yj66dgZ2>2L(ayRm_Hu8=NMLc3iR$%|k)$4FIt(?(<Og?1w2oYpJ%XKl^L@?A2oT-6#Mvm-D<tgPpYzpRiRm3bywg9zABuUs=xQ;mT0Xk}hC&Lt>C?8f@d#T}mxC!GF5!eYz#o?^}23U*;6Ia>}JTl<&@NN8uSw-J|%yKUU@k?*4KfAJdLe%S~rgBm<Ox2%W)2$`I-o~L7{2*&QZ1#kAGL2(cjUj52dEU2-sM#q9^Kz0lkG0cMEx8!$=YFR1Q(-RX`vu}PykAttlSBG=s&Q>7NWu&*k<=q~>oMw^QxkgA!atnQbiX7S0Np6b&gOyW7Iy2;VtE}A2@Xs|R=B1aYbXJlu(%g8BKgOayMpF|0mr{!huT5_|IhZWSw9a}KGr^t^QYtqQ<1o1tY%%JvS^k-6jD0=NX3y+R5%X#{Rok|B8N!v#la}6^;*y;#7(Khjk!SA`Qi|={zmu*gIk}Ig;Pd5ZtBzrHUDG(o%rZo+%`6wcnT2PBvvC9Id8aGaHFxDM#hM!izUDl+q*EQhOK4p#<~-FZW^&7GSH+Dl!b)#4>v$2AU_Vd7YYtuc1d6pG9kY>{WScd)u2k9Y!=0e)8049R#@s%Rb|&d+o4SH__toq2G-gh&3~mbdn~9$V&nQRe>=!<9nq1vE090fD2LuH<o+|vG9)@>2hRl<fTkSkl;#KGtF&UE&ppGmxCe75>k={GgGZSf=sv?m&O_vEyB__{6dsO{B&;p&{3lS4Wd$CLs;o=PCCx3#0Iif9jSi!n1qGlbDLb8sXB3Jt5&W5H(6<_oXTyx~$~q&6ahyjm7GU;_7^=Fmz?4PN0^l)e?+FZv0;%IbKV^(b4mQ;owL|?34I8%{=NIt$jnV550)B&^VMI~Z(3z!lICK7V89z*x0IsxA2J~Mj;B^IB$%3APl$(%topCk*0JZ5FXU2rRTJsF-`(B^$8NbT(RvGu~u(3_{xoh#+uX6O)lLf4feD&1TV}Y>b5@|^T)QOQmZc=35`uTle9-rD=SvyCAzILTJiE1GNTgOoXSiO2lo)N~7foWb>`veKBOhS}=YSsARH|kA@_2i#6UEg+@(#M}~UKd1Lyh@ywJO~+X)KnAGY7$c6Bov5l80xGqh(VK$w!Yp5*iJU41evW~oTjM2xPN28ouoRHe2nh))eW+=M+e|f;Bc9t9he8>Qyk_KTIw9r#{8A=Ad~KEhJ!TdDolzoXRaz?PrUWuLpp|1o(iSMNb>gKFM8>|5=BiSa+NY;h)C6UPxa59`vGC!j%mf%dc~Ps5sCo&%+N&;U`4nB<*|B4<GixEiLRoE_!RR76wWDaiKzCd?-O;MYOB~KAf|rhWsN^rk^B>d80Sc1OaXR8`BZeiLq_UB0}+}9kGc8GMS*RnbSe4BD%4AS03NX`_k9U$j;#h1AUlU7r5aP_!;j?f-CWb_;1!fXhUP&e31JCd-YOEpiiA^TH?SEx?tVAc;3Wu43s%#YNkFD28tZ1%dz_=luZaTJz8KxsJnCWL2`*BAcQNBjk0k_hlj-=ZY{TKIIvTi!yzr1pj$j?!WUC#9Bo;JMrB@sne$DpI9w4bGzKS8c%H1xFc;5Bs4rM^tjs&YVC_)}J1wF?e4^gX<AS6b-!N8J1MR;mNO_>BU7a$Vj9KyYCKxLH8)fXHix7RHdZRGs{-$4tVQDC*xFCX`yy_cL!*spD*LWt!CMbRh*IE6w0QY~O3&aOp2hg@HKr0b|6;@+Gb4+DP!sgPwnfl^sciGPtFDWWm2i9OO*v@bI&%&9>h9B{+LVn3iBvSF<FTeUDqq@q^9_H(VwFRGja-%<tH1@qjjhG<qWi3}B!?6tPa(+1U>l7R?ahAsCAXy|dshM{YU_8D5^r~C*%zX9|&@eucIHzuZfdPS7%ga)#0-S9|B5LDt21`rt%wSxar0qYe9@p4iaao}*NIjphKrU>&iw8Z(@t41~C{CtI4=)V8S24OGi%a9bU{q~D!J23$*Vb4G;+7J%(`xwoO#@m1zD`e<T7pO(%&pq<%wV|)z>RU%)iY%8PM;DXr8tfLBxs1gaJ$xPwDw%5=ND(?Mai%#zv8FG1(;KijQO@1{a<_l{=hN0r1|PvZpK=9DPHm&-FmL$r?p>e#jwja;L=k{D_H+6diQ=7u8oi=iF(A7E(mnBJr~gAXOUsbHXtQe%k!47&vTN1+vBJA?Co@0PwefHu(}3bjM;92sCwqV!tn4^FS}X)yRzg{kRx}W!E4_mA=gfhVWxCZZ@R%WXD=`NHUO7}+8~BS!o@Bw7xpXYiNuB3Ma;d%4+DFjp8DP`%9&)3Azu?@@IJlb2u?iE^KcutHz>?B>9N5_0@<b!ssSuGJge(IXinLapjRN0Fvp#7g*NFv?!UY=eLTXS)@*H{2de4bKg{@O?WI3DVbeEWyuBce350Jyl1->lPf^0G;M<mcF96%-s3_2li8}W?yxbwO8x`KkVbr<l(G7W`>*wm;hNOzCkeDp7+r5&MxVQZ{@g!cFu?-~5&ysEw)aPSdt>t%-__W@wa#0~O+!yGth49SzRvMF%`2{seWYHp*TTR8rs?!Mk4dtoAP`_5GhHpIM-V^C<sp~cTaaMd^WOy%L$$L0P1|AaRG|4pP}R3SfS^J^Lgmxtt-@ryBM08f3@+x%@gD6`#wlYcDK|B(y^AC&s>4v0*O#PHh#7?9b$a-<<OHY}r_x@HlRESd#0z0ewK07$<gcnEX9OrwD}TYX84guj01EpSnEcu8_Xi|z4<d`*Q!-VDQ0mj#DrD!3y{6t6c*dG=(YP845x@{U_ECn+&@bx9<TqYO*I&!}g2v~#4PRLb-)^p<&Qln4&ip_~@BB6T!a^#?m$RR}{J4c`Q!*P19EVZSj7mikre7|~GfyCFm`c%TyRr%k4<VuCWLU==Kc>JdKC8EsCJmb6n3A#m-a3%?OCGqg8?!_e9F{ADy^20*#bP$A7Hh&}0QGrD;0>pk)ek9E{3X=Gs887M*-8FRl(=6F8}GzH94&<%<?psU-~>uBdXVo&_Lpct^S4tj~cui2aTV-DrMyU50^Gt0d`r~~ZRwx8baWA~i>X0wOEnj?rk$Z-#oxzXXLrhM>U$)`}54Us-zdd?tzeZK&!<*m=t%jxbDh^x%->LMgDp)jo|Y(`X7Iy-qNhVhR>G3o}k)`I%EZh;~hMU_lE`r|f_e1Y>ll29e&LOVG`z*uRF@WFkkY*Y|Ik*G@LLdNxqzT!1bZTTFC2s^(Z7O|Nda}nF-;X-0qu@W-2u$?Sx<hF0+$pJhW;cVHKO{YS{u0yk^2ND<KjU?n_;OsP9hs4CKbMcMZBxuh1&Z$4bLva$#J@jTZ!oh5EY8AVQL;-<O)xXmbU;AK~*m~7jciYbQzlo>FwdwbO4HP$3i<q`21t$PgssXr7he?Ay3ci*kmGuY*hFkwlBbi4R$Zdg801n(?zdPe`k^y}>iscF~f`4i=TnfPUIK8uc2JGVz<U>q~QAMY3-)FFtConpszNXljkZ0}sTcZ{x3SY@4DrhB!02SE7<D2k(1Y#dmQff|DW_})_cuG7A5ve`ZCfl0lrXY?lv0bDD&ckI#e4wK9XNeijdl=4)jW;4u6ReP_60A8)0SG;+M`=ptuT+*C2nnxYGaY=fk416c*=fRDIb1J95nBScEVeNvOdIFm;F75S%TqqDN@2{r?_DlwkOONl6V<?>d3`H@Oh)dB@#ue#hadIBoKVNKCR@T90sJ=BSQblGEE9UQZeQU`G%Mh3e1m5BIg4m{A2CY|`y$tbl9HLuD-#p3I@a#uNdAny_AVo7$|~X6X_7>Ch>EBhiQj&Lp}qy+gdOTy{*c_do&CWI<RAcA@z*iNmGKMDi)v+n!h<ufX|UQ|^sA7Hp^YL9I(KcD7*TlF>~+!ZS?-MJ!s+<&2~j*Yn!umV<WZi$D}FX(HImybO5$VqF2i(bK1i%CdVBOW{!$#*dlK|nJUz-;D8hGW!hOKOg(xdY9z9_qsg;~iUus(56BLt)AjVDeY!p&sUw*~+%H0ew&z!OGfCiq#A6^HLL+=ODBlcSo|DKW|m69NJrDdD?xSth(mBvHnb0a9)TwfCG)nn!qI}AuQH;8#snvL#}&*zS&)CTDpaR)r&p|Lw%w7i`mt8!k|TtXP(5ubo)bp#VS^S2|V9HisW){P+8!1WA;lt&hx%_U<jtWlhWpCX1c!XXwv#rl*h#iE*n!%7X5U<fddz)3{IDkThf>NJgcia87#C^mq7&?h76TX2OXz`spAr$erS->_gez<%!<07%2Z>@W%~#7qC`rNMW7oq%d+k`1r8KZEfeA@co`{}S;rD#tib#ip@v)8JK6-nOkd!i1$cfxX~G_che;#GbqlN#z(XfVqfZ`^iHU<9)KoNMC2c!mgW=yX=O7skJN?8*`PGD)Np*QB{=H#|Qm6C&(-Zs7t8C$p;*3po>+W8h13d(}NpFd=zuqlxAEUDy0FI!1xPvwLDO2c^ow3-z5xk%0^*~Pf7Sobp9$RdDStfBzPBK?yM3`iurpbOg-_>O_<bNG9YYR;V%gxsBuzcCfao<ud4l(PHZMckZf?8AfggoV9_*GwN7vI|DoUwAsFZyc}?W`z>f9}lGvwl;Yd3ubm{dZaSt6=FDF`i&Ay+;@aH`%LRPexjxmy%SCY_~aXb>{?zu!Gb4+9wP|o!9;qaUm_h7VH)1J-uFT?PsqO0s@OQ8G*DQKwX)n&nzf33bPa)qtSE8|%{LujG&rbVzmS80G~&b^cdmcA<g(|sB}s52cyPdB`zb36B>Qk`RZAbe}SMO>huZ?o-Z0>YEwYSRcMC5-D<B}>W|T+b}s6(cEiLk5>o#8<MT4LLT2H7^Xi44L7tqh_g_C_#`^f;&pQ21o^kHHCU)tR(9RyTNxcSqm12=p4EWMx|vp`{7H=kg>{5x#r)(VyW*4R2zH^=CRmBi(`u5B1I?!=;8%L)p&8elM#XyfT`>`wL#ZK>BJ5NZo;raN?b%mF^iAno2Qb&8LN!6BFr9VFxSl|kq?AB6dRi4>1)2HD4;S1!Iyc$#E5A6xVhCr641D&n^vbT1NjUPvKKYx!jHsVj#8$KLes}PU<{aJICOFla*k*ujeeR7R3jxQSFLbNfWP(!FzqDDEhyg$&Wk;9Ij=AVq+2IjZ1MER1`Dgda3@H~S5Ho8SEG0K<{4XbdB5z0v}@}y5{dTpey&}ktk+@Ej+An;vg1`HZYV6WmHDyZTcE+=NmrJMR@~KZJ5C`$O|x+#l!1p^<|COUcx;rc{k`j?isbBD(n;iELd*s+z6&M6Um83{QRVMSY`y`&w7QX@(@W*y;M4DIYxARCsL8UDgn?0ZVw;F=#~CdFCkwJG<UbV54|NyU`0cpi>nQ7*{+0lP%0t{a%S8w#5^qX$oAP8XJ@idG1wyK6f&#vb>gAE8&D;vEK9MNbNbhK{;n4`B;$8AacIu09lQ=8|AvnV6NWV=5auF4sf`bs=i($BegJy+@&SijfGvK!a88uzqeFp-C8bua`@jI(K@yMtTRmuSQQJaD-uR-+~i`CDlZ)`Hz1*TA9E&fq4!)u?MbM}S0^dyRa|NLfx_TI^rdLQYHtju>tXg+-fa`@CwS^!ya6?BPINzd<qL1FFTi1~v630`l3;a=sjvP2gAKLd--uT=^=w&Nz6D|b$NW$~P_yvR3`XYKNVog4=8w7MB;;~OtXFIJ77oOS8#kISD=%CTy~Rm-3ag_<&bhZr(~?@exn)MJ(3aCaK_0I0xWJ~t4Uj5qZ+<ir%rk&A5aDwi$P;PO}Ov9ui8JXPU8G0lZn*R0v#&aYj=DDR2j*q5s$$z^wuA<fqpKpubR&h|*dXUG@hD?jKlcUK*!Qm7+dWHl-COykfPO#q<NaBveCeKVP}sHwAaM-Jj)_coWcd<xXSJEsFJ`##W?i@rM$YKuQ^t<h%Z{#Id(SOD$Dm==YK%fG-4_uN-?u%;gn@dF+))QBMs{2YzL)Y=BX_7Rvl@#96b%mh&6#ruZ_qll*RYCz~<wL}AygF4xy`i=$On<`$R?d;i$*`k;dkwcmo!>b({RUTH$b==Pl3Y)06&@s6g4VPyZf|#|GD(KLcyr_bx!4?@tzN}wMssey-bFsUQtG;|s1z$M^Z4F{Ed0+zdQM^*NrmZYIYAykffBK-h=w$Jvk&(tgDZ7EeGb0a_k%OL*5O)DHI!s`?N?u@S3_CO2aE)Jv|BV$iW>Fax{&LK>UyL)((H@GTvw#NTcleeeSD>ty2cfrGKWJeO>$NNp@%38*(@lO1_f=l{iM>WlXk3FrD6*P&D=mAu#kZJIF%t?jdNz1v-E3&=xjSY)0n8`HG_uu=9D$Xn290EiTS(%35W$z8duq<r@jf?K2;b1CgO#Acc|zkLSxQcX$@=)TXlg`h1$CU<WxDgFaZ~8@F?a573LO<2*Qyu)2<fhnR#8i`xKgmlg~mz@=XZ}S!?+6M&U13>C#b20ShyEUg)kvMVVR5%`bYeIv$Mt%gPI68GvtALPPJ#zIr7B3qISF<<(W%YuUrJWuU3=+nquhTTseQnATRix&cSIH*)#GRg4f~)wzef@#T0vPqj7#frYer)B}NE<0jO=qWswS>{897k^Gu5(8^&0GBPrOq@e&%sQsbzE<YuRbXU|}8t4tWN#|!Opy5W*2gwfK>;en>hJ2)~k7TuqD)`V<|ELt{_x!+$zw^H_f740?a-!fRG>qf=L!@*f&Wt!!i3RW;VIqFuOISsf|K!smOp^FqGC;FDif~2zGi@>(G{@0*^)Gt7aVOU*eP4pwp{h{W{8t2~dz&>|_WpsXSNGV`O$rj64cCI{)f{r6RNC}A${G(8lqjn@r4G1X(E;~XB=tDhe0oxbpAoXLA!gY|dYlrZcrAp@TRe*R|q8Q<fi_cIb5h1OnznwvFg-zoqTvy3FR~#2BrOPRi^j=<@;m3gBgT|X-_&4jiC>TLNHidu?-{$Uc*EJ8(`>>~E&;rZ14*&)R?U_)xlawQ{yq!{o<5E5<C&#O>*I#aHvz70Ndc|X}fm^2?eKIB?N+h9?aadPk9pR7$CJSq^Q|JE#GjU5==G(RZx9y*DY;T_b%?Q>QAwwpvm?)RXX%kWQ6_<0H8e#>-F_U0E1wvFe@u8s&dw?$KXYwBZP)$n&froXtvL<9tWoo7vrzg{C-^sfzxHilMaGNoPf~8d>Zj9%?a`fj3AhV~b#|>#scq&Hkl1e4iQfcute>(0NnGAcaQGvL!60P^?#Aid%^aUo(t_-`zXeRc-QJ#r&-;)zVO#1HTF@kB>(yu7lkozVx&VnweMwtW3K!FMMrtUjB)xA=;fkVw7nv6s}prsoozn^+bELYBmTEJoK04>ISn`$|dIzroa1my&h=eyXxRIkBPN-1<9tEM${$2GnDgC{$1P*PMZZRAV)&I8JZ6AFc9t2Y6(@HtP0^jZmFLmI4Q3nFE9hwf=AYLm_C?f`VwlgmoUkhO*fSg*^Y{Vks>>tIIDwJ=de;@N(W0Kx(bd8GbJs=i@mCq?9$p>)ZjDLYY|nPOheL78BVQyz?pKdGI3rLu{nr6S!^D%#-FFg+7T&0Iv&oxQp$LfJ?c+$hKjcF6|3W$7&FIRLNHw7I%;av2h`ci1m16=%@Ng9+xc_L>DL!z1#!y&ZhN7x(i^m?G7>P#o=-573RfV_bpTxH)vNF?L=;hHqT?7~_h()8cA4XQr08qBl;&RmC8B!PUqJT)6_^iuMpeb6A$%nyqM_q=t>G_`^rbxgoKyPRRquBg?rx<oA(XmZN|w-=Gop9J%+H2$~a|7U3Gb+R`=~oIo}xdSBya1Q;52egSEv@UmY__*(nrNq-i0{U4+!O=LeZVy4hkcRVPAy#Ns1N2rv8q2U78p-7NkyF=j9PRGLulym$G?{c8JQuOSxU;G(m1C-kNrf599XF<6=w=1*&D4d&@#)n)-w#=e;`9%M^Sp~Oa31#y(Vk%JBARM(D0wLOK?G+-5R&##jlFly{RlYU=h=1O!1n4*w1_fyH_8si@+9Q|KC(-8wi0gp$m5*Bo4J$xFU<8qWh=eT<Lc*^rLg>Xw8d1~@h7E&@epo7z=O@Vjux=YjNG~s-t$M@4`|q4Ypn5`#Ce*@Io-fVb{%}tVM##(&T%9J4?dkgkDGo??Pi+Dhy`j?6o(7+JHzE>8h?QzILqaH!HPa5+8FGxKn`u+TPv;499()t1Vlhn3z}iy-Td4S|*CWOFP+S)Zx?z+1an9+^lP3x8h*r1*qd&MJ?0qmChv_D>GQ9vqc!veRw8e(V(Q{)Cu0gaJL{pxJLicH!j<Pu&S12$<<EIJIvXZ#t;7uuUIjctONpSfN@UKGx|GcAMG{>(=0OjD9XomXF9l|M&XeZo$s-j{M5JL6iX#kI1t1#f+;0<qoa-lT>ZLu%x{46boe&cz^Qq90a_)YH11ZagsCd=B7D_Ir6B@sPCExMvlOTyTS!KFn|L}lpcuaHPgEGCYEnOoQ}8FVh|KD63wy@(wX>j36f6_#Qf7SpTE|9$gCoHX4oEg7^Y?HB>sHuunv`e6kH!@MCHs*ee99VO#7wWr{|v$a6E(xo^rEp9l)m0?wPulH7qpYIQ<P-l?HsuhZnsPuFs`h7k*E4X%sj~#;#Uk@g|Ed}7YMz`Q5U?5yY0m3AMvD=(GHqOL=iB0d>;mn;BHlTCc1H1rUBV|L4992(Kfc(CLJR=D9+w!QCWT00En8vM`$pp6+8+CTyG_3zuW>AgZVBHg`bx)53NP9gyyU7#m3OnHAanfd@OF63`ZJqU-fa@CI31T8JCzc{+nB0SKWc50cZnosc3#skwXn|31V(ap3>E!Eiyk`3uzA&^ptu}F9@`XTvX*>|T)lnze_y>qpu~*T=hZ)RJu~sdmu6kYm{7~}0Jy{qI6A=aphKate4GplC`7W=QV&n8yMkFkhobG71&P0RBI`5fI-ZJE%jQ=T*;RWS(;1C2yBnNH}+>1kA!l<jNgD6pS`GS@7SI+YlQCKGXr`fBYx}jt!dL<G>&3NLq&_#xp)%uKdr{<9Xz?y@oz)S#Ini;uG%(VYrA&a*&I_FaTPvmZ0ZpL@1y@sJS*BJz!j$2P#GrThyAl0wf`^Z%LSA{V5QnSh-VAf>f&?e${MlFQM?d%?2)^9^`U33wTR23>1d71EM1FL^1wWJRsr@odDw7hBVv#tzPu$A2{KdeHe*f{(xUym5Io%m80Y1VOofvOF4=!_^bE$<z?rt!#x;TN@{Dzlu^<_KJu4P3`Nl;f%4nYLQ)YvAns@+9>U`ru*NVhBzwW!VE=wd5h+M5CR^%>N;5IVsxoFswt<zmqHf?qydi8_k7M3qyq?)^5bb>G;hhnBgi_G3^EX8X56Q=Xl*?uQAf`V2N4S|A`Y(`Ew?FC||w67RqDaI8sS8)qJYjz`G`ZGl0dv_%?o&K5Bc=#$K>WWV2_|_iZ!$lGG6q<++U<oj%0+TZWM%yOfXLx>J>dOfj_G^u3y48Wi75#}t|XmX9okixpzygL;~uYYS5Z{tqx;DG<Qczl=+xm<CS-1Lm3!-azz1Q*AXO2ybAkKwP-mP;lL)1xTay8@^-5M*u=}UEy)PI)IkrEwL}&;3r65SfEc5K|g`)Mk1q!c;M5o<UH`lvPDr0Pk~-(nI0uf{&IN532viM8~@#3$1kPkNsNl@0t5*1m{pIB_K}~*oR+6m-Va$z!v;O%I*a)yAqpfi`vCDs6=|apjlX2P;CMp=PBJmMn3TqsDcW!oW8g-)MNWtK>`ktw-(&{qeCxYoary>7i@gkh;IRe#)>p@r8n@&VE~}C!TU!Njy-%@;<Rn*n6>DK09Wc1I6_Lf@21Nr0tFHKa86+6<I>h{;fxtyf)Vvwt*t`?o^k7-$O<iSLH`oRY1{Tl6D|1^t@$}V;20x%IiC=&meXQ(V{K7X{v9DJS{}yDA9Tb?KNrz>6K3&tp7R17&&enQT37T)X{eSu;SAxiIvIL<!OYr+vs4u$f>e;Pi0nKI20$Q)8Sc0FA{Cr`>xL<l>hy{k6+EJ}`W6UJc--iDy_Orc#J+>3*u(7cVt?p<mq6QHQELG}1$ZXD-%ZIVmS?%L;h`>Pp8+wzi3#)h6d$$xE{FDw5^qT(&hp_;8X=V^hyztS7VE(Yl6W7{ym-wx(P>xB}gP1;HeW5(X#eL}Bz=-0i6E5!{x=+%USWAG$N<cuX@91f(BAdvicrBb!^jQg#9<l3k2jbTb!dPCg9l*CvVgR)GX&b4~=!Fs?WAy~=<K}f4NmiuG;&@myLknxPxFG_+;Noo5ivdAk7>@uXXnc?p&M+zM`_oWihxY(+E5R^Hs!XgVeUkjD9)^@mOe`ETk~q8}mql(=oZXMWJqHxJTP7h!sK_A{`xTpAD52dn(l2fj&{+nC15YCepkF`VG-uj*narYYP3G`z$<@%4qDIb<&~s|pfLP#|A)o<t&<W_Z$`?u~G)<HCw^>5rLQ&D1itak#6dtE|5J@Ht^GMos@SY#+bjGEDoHb-M+h?chTJ(M$Es&;$y?vbGJSJF7);#Uz<;{o@57(XRfdP%)gG}Bs-O1K2V`BShOlmgaNx3P$#VJ8o?dcsZEP!z21b>ik)A70X1RsK57D{7bJo4jnnMIIU97_LLC-$Ee^sUT-dgt<;T-oS@OIpaG1J`1(B@BpuQiLs`DK7ycKbCHveXC<LAGb?zYQnj8Np;Z;enyKOOFyXvug^%dsR4{SLU&nY>RQFiC@7+=RgdCN=tIOb3c|#c)pg4FV-}Pa;%d24awsSYEW8eXpnzb;R(-)t?Q}4h`CCPXD-9&zD-#%f@dQc}tO#An1)C@)-$&)~gmHx<vKKP3sMH9n)4^GjM)4+V5Ka(pAS?g4F9vubB5{UA2UscK{ak<UDf_Y`o5g39Ys;12WcY;aa^#s7MMGrYZ$uyfqvqzw7Ip+lkz$c&D8+^=#NSwP>zoR?1Z2yqJJG_p8U26#h!cmg6<K}MF<ooU3lV|YkfU3!ZRD1{!M#Lx$3IqKDu*J^(hC1d;YsCn+0mfggRf1AOc+CA+JIw7JjuIm&oPTkr$iZR+2tL$CVtF+?5K0NwnbbP4of)jr20--?2o1GOhMB(9^jzYFZS=>@i4Tn$lS$BJM_TeuSi&<y?ZL4%sesrJ5Eo&XqXE<xau2|5<wt|9r}UF1XPj2wekk$H$xH^0}q7t%K>dENf28{VC!d<2QHGZGi*2H*hKX1Tk}g&HGC!AV4MPYgCCLk*9Z}Fof=x*Ed+Yg3_C;=@4t}7yC5VGG9zTuhn^t09$Cs=RAtfb2y$bdi9lD}LZEYf4HSw|@dIk<!{5fM%8LKTChCNa1zvT!Oo8EAEn-7aj8>YD83}NY)n0eF8q!uqexx+zZdiSX?3tj?JCHy3Z@CSuRKxEabZHta5Cz+L{+fS=+z<2LgxJnHA%U=9(-Ha_3jhQXDrbz?bfCeuTNaY&j8aS=$jnKf${3;azF6R@N?)g*8UGJLlFp3RYY4By_CY~gH$<mRaGLa^++(*h^s?rSUe-|4KsUU5n7@sQJQ8I`f@aVKo<IvO=~OE4A(y_XPT`)vw+8|DGq(7sc^$a?uNFddnr1+l(h<R}dqlM93l#`_aJ1(D&N|$OU#F`mOe-P*2860_kR4+L8-M^J^J3A^c8;29IOnB6?7mA5qqY;j_qwoOQ`B<qk<l^F*4Ygwl6I4vO4qxEM={&b^<%<!eZW+y_dTlPz3qv5rYHmuNd!-V_bfYHJ)-0TPM)%<cd;uE%Ul>+mTFK{4gT2j!(#sLk42R5(pB(nH#Yvcg9}}oVZCs13#>u>UdJrwpYGrRt$AEfOyds2Rzf--kiOS1k7<0fzL!+3y4SeSzi*dEV;au+!)1cH3(Fcp90L;&fOw=R@JR)OD4rb<<j0(kKBb_2tL|ji3#5x%k1K3s9B0;Y?FDtdqox`m3%kwKt9c*&j%@b*h8SCRSM$j*x%&8!2rr<yAYN$+GtN@PIrdoHvXiunU;(OcEYjC!)S4d=%K!&W36e6D@-yrk<QyDhd@OX!NKbwJkBCF(<C=yzWB<`xWM(meoq<KXMvV#8;YxGZzOg0w=-@bmu&$yU?{T7J0Pz4axd#dHHilNS1I9Wx;jctTF+n)lQ=B<pvfCZS)l`MZ)K@&lm1ZW20lwE<eS@fLV5;ymwwh8_CA$tckaTU$gYE<GR-h(YayBHhEuh2=Qe0z>Pr90svWlxtxG2Uw(!-ZsQh*TBMKu|dqDeXAfkvl;kblNy(xh^6u!0hHUK3SCnNGI2jb#f7WU-#1wzckAP9XY`SzdHACqmJhDRFySNQcJ_<f~3P%kBPWe6MXZ0V^7$86|HoeGPV>F-py&2^*DWFhMiQ)CEY%MQp}%IIAUC1m)jmv&%pvtb;{3gV>3muo)}jOJ!^v!n4^Rld>4#l%VQlr<Td`<sVk4@m<_g!25tMti5n#2E`)+U(3Uy=`fG{BoP<cGWiv<7%0ZlAlb2T<M*U~(Po~Yp<x)yeIQvv;WQiYDihCSho!2v17zN_>*N98eLliL6#b2jq2nEjUvIYv+{G{pR|VXLj68P~Smy`{E*zyP*47QNoEAk)u;Wm0<Z61y7sbrLzkUu`Ndg+sj2?1N#@gNazW$RGMKgV`#c83)%n;<+&%CYV*&!I2u}@anK^b!%u1TC!NLK87C2W~I;+bD23_UXXY(C7bfTaxc>k9?LiicQ>SlD0`W^H($-jaIWG8RQ7&r3ZpkI8d>K`g9#RG3Yt6)Jd3$-&3=cR%c<pNqH8|G`aVVP?QPCt|Ya*(7_6OOEFCudGNw{k(OhwzH$bq|}ZEG~gF2<NkK10JJ2AtB2)hQF?t6;?|j-b%>q9<Mz9g>*-=dUCQClf-T{9$L|@DgEw;Ecq_M);2QhA@w8*$+`(V~AiW$Z0sR%k+zF`be4y~FTt$=zOrx3rD14G_a32IrBCnHp8HU06l5uJB_}^(?zLJ49M2y}1{16X~!zz#Z%wmdgp;cO)V5k+@|7~q`75dA!{1-B^tH<Mzh$*q&itDOv$J+jfiiBi0+euRpmjFU{aFvieg^J$mK;Shcxkj!t#Sfq_rDOzV5S_l{jTAPf;cmu(9KQ7k;g?>m(rwsOSa*(*?7UyiEhYG2cx-SEV~OOggD6KOMqA694n~Xn4si5&eYGLJuPAt+P|KoOz4?^=iCiiF6vX2-<)-vaNrx~tR7;|8$$wiwOXjf+^J{nHSa}+|)EYGJ3>UTZrG^t>N0(AaKbvq>)z}b^_!azA1p|%`D^RpvW1&A@L6ZH{As6Zoe<P+LHl_#IoVsbzjrV^ThBCi>IC=1UimE68(LYH~fQT1HQyBguvTkQuo-HkIiF7j<slKJlrM+}%k9TgNsh<5qeSrxT_#~%+K_#2w*L%g*ORZH~3#^cl&)=bj>12v=!~Dt(_?N`JBIPb3ShKHXYb8|gt~@h)eVZ1|+4&X3RwFT$P-K4P@Zz4koRu|yjM&Ukrj1t3hn^~3vKFS<!nk66u9XZ9jAe87_#|(oZb%H@x#lLU#+6_Hk{GPKbUx!&B#c>x+XTTKOzwz45xx9{r;N6br(z+WUMk^Ju-(>rg^UVo`r#buCNFKa!PQ5~^oJNxvE(#8VrqNQSZyzc3M)jzW^IC==`3;UozAvq;Lv~u`;z2J;JAwce#0mMa65ygM3}-xRW6pmT3jsP?EzWKH5=IGXaET~#@%zb6@6Z;P*fPpx37+AcpEpwkRj}h4?{KL?gc3?B{?-fTO_U}%6qS6cAv|fJX0BIOv`)d#c?;Z<$$re6t`(X=~vU!gM+6eH4tG%B#|YDbifVyUGy{o>uT>_DbYAH4M2t((SQn2@fpxDC28b^0*cgYllns|<Sr^{I97LFy+yOF)gz~-ng0rJ8O#%Y`Z%+0v0X%OZ}o6mJ-!N`1n{5@Bn3!4WTJC#cdpuXW|IMpTB0>^a=#7lwwRJ&qv2I)FIiaS9)K=;@kb#vdBwQcc8aCbd1JY+rZE-p{1QZ6<>-k)8$@V=Y;sDmQ3=9H`xi+YivxOlHUw-b-w9A@qrX4y#g7dtGIJW#{Qi?Ouw)jBco}C2?T@8x3DT-%a1+rfShlJ~``_R~rAgnY1|pd^&tO6WB*t9m<}qPdL+4MDU1~me$!vl~;Rzzy02MPYf%=8BFcxZ&%)!a`%gI_RNR(Uu{Aid6Oci}SFkXU7f@daoy_2>spNz#k`q#&+TnWf-`zY6miBE`hHLwR05YDPe2?P%*xC=NI>XbV?Q<kfF<t@I_19YE5M(1Sj3eND@;|tW^f!)ZYC&?JXIa(3*e`G|XD|{1dEYk|xM^)fr@1iDszRL<~dDHN(Sd?#<cl6|~iT0z0$TptK=6O84Jq0FT4Rj@z0H6f{TT(><9wXcEqu|cm*}O;4Ta6b|YD*00`u*xv)9gVO!r2w@tw%?>#<*G{;sY4Mi11Wg*y_okC1Oa|zziYt&|nqywbVz+RI6ZM05?~qC$0kn%tF114rU%TAQaL)afWY*G^syQ6mZWddk42=n<v%!*fOj&MB|B&`zC=+A_h!{H(|j=SW#)75#CfkS*^Aos1B^jTTpC#|LT#f?Sy%;R$H-^tF*=y%aN5!05I_wS%qOc3Rmz6>;X2QnCO;*rW;y~+SnhVUTb`=gnrnr!d+kS(yIh<hh%AvnFK4`*>*KDnq-;~qH(%N4^!cCn*<xzoo9zr?fQ~a4L(@dLHr|eEF3Li`67ieY<N-3YMt{DasIKI2#68GQ+*G3I0C-!+c1EuJ2_U{e-sT6>>;6$r|1#v(E=$DFA5qgP}ui~zvUcW>>eSE(6ZrxCda8!Dx_tZ25f4#2(`Cx&r~CBF%j*+-?dHdk{^T(xrwUAU+$Y4+{L%XT&Tfy9r`Z$-%P!WY#igrF8%dCg2FbmeIrt<!`=)oqwsao9$z>ACJ|yb(z472qC=|5(clt_Qr(c%B<sSg<@ML)(h3^Xt*@JXl#bGk39hG~1p<AP(9IOoFwnMo2ZLHQ$y6E&;O^231^iW;#_3yAmPv&HxTpwYlW<B$0c-a6iG-vJE1xh$xbB^|J!~N$oD-d^uwY6=?4k^PhD0x5KqMzQd<@fS$w=$Tcu2mlVwc%S6UOMF7vNS98Oe}6?#MPopAwr>I&`wsa6XDdDwz@p6X5%nqOJG;78;?z8h0eF`P&|(BW4n*tiiZD-!A$>d-4$BY!fWefep<eY!3D&Mz|jIvPP0$JuIMKRqT<jyTC`|rXh4SxL6Eumq`p<WR+<pPm9}PkyH${lBIQ@gPfgoJz=!asreicS}Cd8KjsTHIrc6sON!zrzm}2jGypq1O9?kM7m?c6YnsRz<buNG;!KZ~!69oR9l97mSTW|B5=OGVzDpxXX{G~&CiH+)O$pDvh*Q_t@${!_Riz#vW{HWU$k<Ea!~EWbte?m)jEZy`U=V5lVe`Y~XXER3mi*1ip$fzM!N|QyNco0*Q}k~n&F#}dvRRyZp05qBDAjXkqyRn84hB4P!Iv2`Pi=KJp|~1>ayxnS(<mnB$fF-gx<`q}aPT8)m`%KwDT$V{1ihc{!Im;SyoXR2&H>ZNf`g{VLu*oA4v3!L{PMBjz(+R*B-L5iC|`urX5&lO>KI5Wzn`k|N-R^C@%moOD5KvGEDAZws9ss4T1^1n0;k@_E?hieQ6G4ndh0!EZbCfYX_;+c;H90%zDxFa*auQL1F%1T%gB&W*8B=^!$>0te1}zgLrT1jvT9)S<nvN)a~u)?(35wPI-`=czD{8C9A%SID_nT4tNdP>gSkAM--}$A$f%Il81QZ90iH)*d}MsojNsM}5;2NI#FGGlpaczi-Wo)iM*1qI$59hdFK10@)<R!k=|30}BFS6P^;gnyEWGLg0PY0&yF5l6gKu^(%94Cun6OX!UszKP7_!8VHEUMg!H2!AR%o^1Tg+;-<kdmfBjmY2)njEof7xpVSw)qooeu3zRw{FfWWx6bAuxK)r?<uy7b31s0)=kljMs(Ufz>tZ{v^j0myA=wPx}yyT*lzRu>pS!dZ*NIzAJ`$HK<tcz+nU!gG1F-u=((antwMT5<J9JbTk$bNieQzGj%Mb%djPLCP1k~Do=KOkjYj)nJ-88L)3&d;D$<fB4*Ib<)3`LA3KL|tZqb4-r{%o{X=J4_LO2+vO6#8dOqL*=iE>1{Lv6TpG>73TV2D7t;a<;hj$~|<mo5v?PHzD8S^<D6P>h$iwz_KXn7evu-DwqY>pcG4&Dj7M~xDc_47WVj)XO^Z*YZ5PQKY)CN^?fJ9slZnAt){iI$D~FtZoPXlD;H{PigdcNF?lT_O{ie?WeM?G!35lT#n05+?0=eZ+1*@*PX@p>hJPM~iY$>F`8~stf2I;SG%Q1wVp-S@~OmCiG}uO3krIvAS>-tik@|52O`yjF3wN$BMNwdWte~0>fj34S?^(PuVz~IaDAHfU-sr(Vwql4O8b*ikwiq2N8tj??7!0Xl}o?Uds{=oeS4?m~cpXVcZ%y7LoDh$!BN-=#Zhz(p=zbO1xKwgH@Yyc7{>N0f4)3B&0gR20}_>WzZ`DmwlAC{(7)b>pLzxgjaER_IYg0mf=%^Z)+c+oMc#7>SaFb?#URsej<+se=8(@phgQDpT~wSUmY<7ZPTRmWn|$dwy>yk`EY(}rE(Eoor9uZ(3}|vx=S)ktRY~Jy)<@jto?Jt=62f*E3U~=(Na?QsWxtHiqZ#K_x<}=Ga~rxOs2t!PdcR|AMWB<A=xmx-Ax`z4aVJD4;(F{ckSL&j203{3GWlnBd}!e)Uipf6Py+ygnLG;Y<1VdpT+{R&p<IUvTsgZg`A4Zqx38Rm+@{vj>3p?kg^^Z=p1IWxH0V9fKkYtsx2u~dB@tl4wJ~4*D}U{vg-%4femkx<T=(cgIstbEDA0ASE0G5+N+AF@^#(%=Mjty1s7v?jE-kqLq8@>8t1b9zF2t?51aFD>fV77oy0UW)(b*{0*7IIhX{>|2<ZZFm$4;h9p2#SrEWOp`V*}#qnc8iBHA-=2+O}=aE{T9tRq5NCdl(@K#P_MuoAuqA=XBL@Q{&Jk9L_*N_A`ncbTYtnhb7O{V~Z-YJq8`BWqb}KBA4vDODyx3e2A<3l$$B|0<{psCEGRPdGtU<czfKd54FqK$c$;b_Y|!W~-w-+O#{mkb03Yp<8Nm=ZuG{Ykfo2n9hZ6Jqocv`DtQ$iD0PvfvDPnvKAfBb8fUt8FdwvS-xDfb=~t??kv%#8luXG?y_CVTbd{t`zJW8ibPR$M<3DeC&y5?uMhZaGlP|X#}Yf8^*o=`KXp&Yt&}W(lq;9cDse(v5J@R+)U|DRLaYM~x<TQ`wj#NaI%YMV%S6-|v#x-=aH&5(zh%6*bW<Xo`9fz2e&9XFqCa3m;`9z{yqkvEmb<B2e_qq+O|RFb!d<&}LCV|5KU-qA5*GoL4QA-^vEvLRSuWPI`-X_Kvx#-J_c?IWWPr>|BQ3Gc``4IR+;G1~*nx?a2q9`pqB3>|D8Rke?A!i3oIZ=p1RW1Pcpj8-WxLP_)iDHW8QVKC{9x8-%AsKmwhVX<F=jsNmy&>c|Eu&24Deu)w7rBsr>1@>K%+augF@C!J7FC(&}#^-UWK=fedDrrOiMdk7F2CJHOxRY(Zow*Mf9!UX?_7`T@rq^C=F2DWB|e!Hl{LLi{|oLH4QzD7nbBNA5mcpo3sSj0n-hg0py7G9mE&X?|4m0vUT}B9vtB2o2(>9@EC)CGK=29*gsHxFNA<NKFCIp`J6!bz6E02as9(%oRj-~LkMZ#>pU^K!XZPecoOnL!8AxEV0;jf&T5uq&rJ@?<)W{u#K5HEz8WjmG}CHp6Svn`OxyOp`dZ@!m+7y*t9)3iltr>Cz(InJ))XauqH18~M;+Yv3)KjO?iv*|D5WG&O_@Udg|c9(db0i@t;NmM6?OX{GmQ3ck{?35{;8nn$_&BK!FbMScPq-|ZL|f-54qfR4TOHAbeSI4iT1Lf$Dy_T6<$svA<L&4zAv^bvM=<NWs7xq(oqgs-(L}&5sdL~0PEkBHszg>iG}V$;Q{V=gm+4}A$F_uX_+M;_L>f4FYS{>BT+1gnOm&URFK))sN`LNOIz78nh9PbE{Jc~>#nfRSS6zZ0`)+e1jR=vVk^3E9^1&3ORiVw@WOH(Sqg~G!prS1<wN=>-qZtS$D@E@Blg@mip}9BQ!A(eD1zD{<D~)dB#=LV6a#Eod>`QA<CBV`L8u_%$H~Cea?pdpSsfZIkf@E1-=V`0t}8A3GP<_|%{G??wn~Zk%b*<~^I+H4jH{9@yv$J>+_-8URz1K*ogBW;Dn7nF(sO(*wuXqgz!Irhx%S_42L6(Zk3JJMK&W%frwuUhDF8;O8YZTx2u8Azo{<UilRv75)y==@L+-(wf;-2kSTRiyY<%*zSIHyOHGYWe??Bn=6SzM3?)QVl3RtL@cS{uI_bGChlFC4~gGYS+87#?YnuVUko5JlLDr3FqHru2Osfg$#j)ii&gO@@muJ%z#)m%C3rZ+I5iIQZ#$=tkcHM#$RESHh81p9|bydR{Jn4vn~AK1QHoVt760g3_2CIXI5!rBILcWgh7m`<VveQMd+v69(;8pg<`MCWxHW?$1>+wgFte=cOsBZ!s-=TbUo1TROw2{d1xLZwsl%j{%<zet`XA`dWpsJjX9F%ZuKytBx!Cw#g1kW?%Lc%4L@o3a2tP##qFe|3hBw#4|>s`qjh<Zf8BAYIR=bPud6M|@QMzqM5;<4Y%cCH0ZhOkFc)MHYWrVXj;h35tLa-A!+NjN$-u>+O;vA*n8^m*O^Zy_Yib_UNuXf!<1Z;N0)Vc#_RfrmFBO)0DY@j?&<K@1TGl+rUdzFvGwBXm4Q0>H;J#;#D>Mzi6Ed*!AaHf-z*?QBG+eJD=NW+HS)GESn?b4(MW=?I!Ku{@4Y_eq%8DfkAg*wR|VV_Ba|xfrH>VS*WiVe@gb>A$IADz?h$@&88(vbOiX^=b6aRTk7jiyI9kAblivow!_#&#dI%br3M|!os=Zf+&is_k|y3RaiF3rjpp1n3_=7AYrgyt%CeTQ`54zmh+&yb=<qp-Ua~t?6|oN#j-w8DP!B#csQI6Y3y|hSTvSHDz&`Hg>&g8tm^H0k`weIgXs<FSW}9@wabzl0(N?NH9k@3&h~B}@mLs3X)EA1Mnv>>y=7P;cJ#5vlK}h(xNUML7qmWU1t7lAouif*~*w%I!CUQ4^t18(!&)jH1oL7qDii|oy5%<t}q6m;dCzSO;u+U&OUh@ut?q=FY2Nmr&G)E6<8=9L<OeAWaMG>pkV6=!~w|&c%F7CX<p!_l|VS7HbVY=$xR`GTF+c%>VT{EE!4uD`SPtSie1jM8ygF!!n^X`=>2Xhvo(JIVW`fylmEwrb+A1atWlb*CT*6VMxr?DSooV}D(B}^&cQ@i{W;OJZ7I#GW=2xKIrv%m{6?cYY&tD*m<-M#ZAL075T+KHpcjFNOxC_J8X^1Yt5wPPMKYV(;e4fYMJ@g|RJun-DTL7qKRHZyAMt2@_EiV1QQY#Wmr$6T6$H#MWI=Nhi@h-^F|^tveI<4fp^6)ie2b;utEBmvCH05@M=V*pS9R{$KBLPDY~vN|>=T{lHKov2cgRgFk25|U{;abSKvAW&k&2W~>EpNxZc&N-)tFXaHg9J2oh57WD}C=RU3O%WMJeeYGWKM@-mnZ)I!gH+5e0TBx~K3F0iJREQUg@o0i0UYojhkx4N=ifWr|9HL6r$j&Rhc2(}T;0)ME-&YeJ$KizcD`iOaJ{#A4L3@fM~~jwfoLjW9Q|hoP5rl1IewSf6wn1yU-&fYYO)CQ(OUM|39V*7G#sQKA9L!?j|jzaJB?V^&;U&;S=Pl{ZkMmy_Btn2Nk&FUHX=bMjNVKIpQK5*>m~%v2b<yRjt)D%UhFctx*yyp_q|`}?BAb%8y`LaD`Lco&+PU?Bzagio(-KGQp7A#Uq~6vq^u6r+<9_xvJ|)NN?b-$9tS)e4qP0-_`pEG>R>I20~r#W2T!X*09svG9ekE3fmt~*6acY-q5}yN7|U-m_tfa{0b(FvGD~1Vb&?jO0f|+-benc70+bDGPGqoBC0k*tYemlnWmRsg|40FBx4FL+#TaPkJ>QYw-Nw(+0Yh)WPe~EsVtjf$ZdsG+@%r_)n7;Y`WxCf-W({@d8K@!<pq|%<oMxNE&@DNm{i3`wTdd5wi@43?-lBYk8w_iiiStIb^(gBRX9Vul0Fo;XM(+s8lv7}kl^q|yp3O{HYDFf}QUBiE>NLTxfQwI;ZyBpk0y9qHcHc%=;N}I>r~4kSTy#HqT?YCg4m%e+->J=8$Et{~2xM57xNO8d8;luGn8Ehx5^D}-ge(s&B`HsvmoPZsc_so2N~Dxu5v!!v`7H#N$3mu8dxD+;{&rz9oeOi{McFBhTg%^x_oD?B(AL#ke0YIMYtV|AtNi67gpoIT^SdzmDWf!`DjsU;6Uto{W^|%Q0nrS%<FzyVRMBI4wl`;nhi*GdJ=>^f-zZ3xRSAjbQOzeRJ7F5B|Gv_}0P~eO4YgDj<H;~30(b^4_GmMHxP9(#-pB+&s%;!9sM=DmGJZZwPqC7pL5_0|uWt^a2eBtxB>=9Rg~qlKtq6f?gZ>9EGfYB-w5e8V)IRA>fKkE~BP;@^+(qA<;ZGC+?dApkz%VTzaP@fi#f3{_Sn8Kz(o9wUgwmHGEXk=6!c88&2OAGPxlt)W(V|1gohY9eSDPwzY)24B=Hx8Z2XW@JT)j~Y%wnP(M4>&2z4l2`X!+b*0>^}=8~{*Y@%8XMn*pw$t66wm9VJkfaQuNVI~u@Z+g2w&!A*U=UXNG{PO2fGfR(_2sWqZAIJP>Y{RziV9&|CqRDJ$coSfH`PJ-RJi{oPAjCy4F6G~_?GePpdZm&-I0!7Cg$-?j}ph>J=fD^G2t3n9=2+aAjYd6N-1f(i1;Js59Cm!dF8)-Ksjli(aBpqI>$N1Y%%luo_Os4E%|H2qGBY9j?|L_W4FM&8Ae(iG+Y9O!IUyM)6`r1EnK<(P_F^m`IQi6kG(<f{r*E?k@l~Jz_SUlD!pNF|di9R3MniK$f3PM+IyCMNB=H&+N>7H<85+*%9S#JE%ISk2-`Q`#Rh-bpUQGWC9CswwLs9KcDL(n}+GBwwfY~1T(*?c~66@@RmqLaqIe4Df{Vq@(J&m*P45@apcl978GP7P0ts$&b2Ku~|?303qLw^#BkkKpdC1%Zt-1=ttN5CNOXI6AWbtUo;=U8QDeYVgCy@)qKc)hH}1ng0fp#J%r>y%zVmFnv@^am!)}4>gO5YWPI!im|6t7(UsCa1EQH;Yc-<zZ$!0qBC23JhyK$EV~^(CO-9R41eeO?V<42GHlEG5@9u2;Up$+#jiU(Q+mk8hX}wPTi{j<BF!T+3l=XBfd%ErJNy&t)PKA%#I6&_14Jz)Bb!KqLlcMf(oIZJ4#5(qQU2)qb`5}JJsyi=)?W6}2Ebu1(57EF9}!B6d`#UgdiRbD9Fa*Tuz`GzMq~cA4Q2vk)0L-txAdFgaeC{~n;o5@vnSlqv^cItf@*Dln~>dD61Bw;o8(H$<ndjknYLTvAy;3f2d*{IWN}D~(~ok;n2(Ah6q{=lI&*vQ3|v~wsAw|9>heIwTXg}G_iv7gwF$5Nodt2qPh*BW8{vq=6bW=Vd0Jr!ObYABclrS`j-_JHe_8jo8!X^d7b>z8CmMD+F%soc6S>M<Il&80A6nEZ@`X{#`_B(xN>5bnuw-loCQnWf(mxwPvM1P}DW%Vz<DkSyC(qRw#4f#rnmAhrfx1ekT=A6rX!sJb@j`$fF%e70)Er{rb*n52-~5=>${u_g6LALs+~HI!H4JyRFp#V=t@wBOi<?%8*&Za?9@L;!9B4l8JNygeVwy8;k4NTf(7We<$Rh~AR-GkU{Y5W#(}|ZDvZDHvawVjLaG%XWF@GIv00-RvrirEHuYi)o76iInY+VF5V>(*|)zT+iZ5wK`tt93s2=wNyeUVSVrGpoR{#@tq8{1ia&K}MaPl&Pnp~I90mvZ0~AT{5<>eKx9+fY<6Up~wMT5`c2WI0LFV&-_&4t&YzTH;$)y0h-T+7(#Lb@h><vM2ZOcD$AaMb9cBus>Q!>Z<!iuBd8ZtQy|WS@(mfn5$1l)*_$9>yK^S2$3HTkFWxVpUi}otB4LcE<`x`?(q)mUL}RxV7(jjG&{rtbD#eB;$wLN-j57xpezQtOS4K*X#&<_tQYt=<DY&My%&fi!`#hR{!09(bW|DjnnxCE+p(yM(-lwqBXY^EHq!=lI2GIygUFf#w5LLNTR69N#)xPqpp7K(E2<^a_PQ^+It60Br$tw(<O;}^5*?ZZM#@{l5d&whKL!IDi}x-xO@-sNGPVXZz9(TT8{<n1xD~xEVdc~`;Y*`1V|rpvoSEz+%=k*1nW!%GRUHCAqF`mY$>40guk_VS)dFSmc}foVeoQlfg-bG=@@2Ckvb@kjZS~`<4=yy2^$Kk#9}rA9)<&q$RXalhVJ0x4C+u!Jy?`unm<Nb_Tg%MWa-FYK%wSsp)B9PL`xxDTmKjQe0z5b!*EzZb6^>txDZi}Zn4=R7deOj-$Z9abadOtN7z2;oUw;+?>|HO&9H9zLWw0tz0UcIrYxnR}ZpArNK;W0Z1c0~I1dA|4J9C@CBh^GninpfpmD>46a)MNiZu6YW2^3YQ$0c4SDxJ~BsV$GDgD!!EE#N|XfPRiZ9S&bR=0b}d1mME=5C%fEDy8CII_lTKUQ`lw);#0A)Kd~9V$sl<3q){gGMLA$`L{@H*VcS8k{f{&QcOwvfZH8sW%4|o8Beke(p8*ai#4PEieflIW*;2&)VR_|h=-STUSiB-NcsHfT;(9Yv27Xk!vqSia;gxnQFXq607V4x81>+b=%6GIp#~U4)?E!lrc612ksGKXw<LT-80!kAW1s60e?&icZpm?59l2eaLZo;H$J(`MB@wT|e{}G4aSi7ApCn6uxU2)J7=YD8A-mD?t}8D%+Giah=YnxZayU2TfmPV2CW5!tR5(rsoz(VA8PONVad(6j90ArJH_j8=*kUBdOv)DpFJk;JqiFz;o<K|miHGlOG8mwm5dUFt#<bLr@GNzKLhwnoq=qH3jyZye$8gPnEtCl#tu9Pp6XNcfAI!+3W6~aDL-=QyqfRGha|5z6X_AaqM~n)-13MtFxZ`|`b!?7Pifxb?(4wytd#c;jDghC~D)U7wmR<{T)VH7<XzR3SGG?MU*>u^;V)&cM)LB>oIc6U5j9Dr^OzKBlliY<d`wH3C3e6~e0)&Y8t;b93VHg)Br-oNS(j=-cNL$TfxKx#@F&dBow`A-14HTt&z_tYzMW4?w4Vmlw<Cu_kcycS{0hNZ1?rWeHB=(RkPaifQ>(?-f*e75f3<gI<f1_64wC*}QiVok<a?n4hHU&Ma20vyyTgt7LQjUS|Ryo+hN5)yq@Z{(RJVsYl6kBxd+}ttQoDNmM!G$wSQ2Pm#*S^cF6Lt!%E@BBPW%|gMD{+3b*?egGs6CjT?Rq4JqT56J1>37Ehz<P>@M5jAIK|4TG{JB++}zI@^F-QYmB|iBAR`g4UIFNb0ST57!XQ`{$S6HPWC0bc-LKs$0RovC`XU&BvTq!JVsBv<*`RG+bO?<SHZd@QY`0hC=UKB;0R$UM=$#}2NtRf*fHEQz*6r_~B-r@J=l5O?wGjD<KW;TiM>fw)vzW8n?hnh$8nXa5wXwdLe?A?7Q;YRfBtHrrjzk4bW$NdnDe_OBC4;{Jv~4})^!73bOIhLeV{wZ@7e+z6TPpnRf0bi87q0}$Rc#7qaID4zjv{s^p+%&22aFt*FT^d|NgQQYgf`V;7NUBaGG8s_4rm?x91*)8dzA{Y#s&}CG=7K-ZQ>0m1$D<&BWn64_~%EE0LA;?X0S<vI-0mHQH=5%NWUU#zAk+;ta)KYGjPPyvUp|3lsZ};h0~E^Rr)E%2yu?JfnZepJe9yk|E&6^cVt1y#v@jquULlfUP&B@{zdpJ90%<xHTl+Pxe;&9F?tu|^GbYv3ma}!28U)KIGmHv3O87>WjN8*S7E)f3o?GiJ$|;`GZFHDdrp@C04p;>8?IC~0cjr%q%tX#dVsu-Cw}7kEXRK-%d1FsloZrR>7}Kc$w+paX51{)?qCYK%m5<l=8P8lsV?B=(`f8X)k`7)jGY0MNV*5z?Cg_2Ay6)92#pQESpcX<0P7+k?e%J+6T4vU<$A8&PNQ4_d|Mh`p&jV}Tr~7sbRN->{9V#JaxMqB^d0fDr`H=1irIGWD|Z~(pr_~iug|tLHnKZ{0iknAEwl{5B9m9<cV6`IzYD?Ig<qMhCfz~=a^h5iBl>TkL|`a8L!MXJCzaGeW1cS*u$jiM;9_*s7?`iRs3N&)VloWQ(?xcND+kdt7_pMln&RZQ0jBH`o?Hgs30=mKB0oZ8eR@;4zfpIQ%Qz3wX02%|k#q=mN~!4Ukg4a6ojvg87E+P}!XSBsVyN|cvqcWg7R452>x4A4ml%p%C3^z-Ba_peWkB&AKd5v6@b<2{t0sh3JB_s(o1>CJC%#eNV0x(dnO86QgoVC&e9wedc$c%Eg;q_<fi-Z_0o!S%M+!hcu?qNjm-I;D!O!<h*B&ids{tbsgcg3EG|167^G+nsf3i84Cxi+Mt}4a{*~+yo!OQ3-wiWS@ShndR(@Rx*W%TCeC9PdSCW}AM6(Y{j!2+Hgojb4Vp$PFbb0UC$CpL<VXSp>38`yms`nK7Ih;O)sc^To|v*H8iBtp}=Q81XEQ(3_>&)0`9&4tBuM1=u_25UCT`F>++JaO)+;SJCt)F3fqs+hbbbe0T$CUknGnw-#0OYKPw0LQ^Ntrjk-EHOzHfUDX;QAS3ByH;T-Zvt@GICP2Qk%7P3*D9>@aJ)n?Q@S1s5(g~QASxi@MEdX4_1XG(GZWoRPf~=Bm|wc@k!hY;&7G8_0V1{Y$`xQYkSvO&k(rnrcmANj2<Yx~*NswHw81}5YbBD~L$2=ZGuvK`W`Zn3F7{$LBk{Rce%^FIG?!ikI@Zgi0+rd>DhyE%LEGKF!64|$10#NP^7dO!6R7HV0pdqEvNo3l0k6WKVE)lK!IPc^cv5bjJDqTf^{A3j5v~rnHR%1-NsMb)@}#F~jIKSN6nWKzrf)TNf<4ULA$J}`U)y;g&4XuG+kGrIg+jz`&D2I`R{>upmY9S(leT3zOCZ92>mhXFC<n&jn33hkYkc2}Ofe-qDSoMme4i5awpJBMp!>PoPo*X+n0w~%FlLtk@gp8!qfBxY4}F6R#!w@ink}$g(YDG9Ob|R+N5Ou^H9uAt*X$XWS9W{u%7|OfNgI)yR&`=qt?{oI?=M=r_LRM?n|FDaa3R$I>Z=wv%U#2Mi*x>)+N!Ard60N=j>LnYcxOW-#I*$?irrVu6NN}8L?x2J-_PqTi+^1G@o9359>!DpO}fDkG7lqt>_A%>F&1E?vobS(333)PQsII_T5fewpC=`vd4SWR=eU@r*#afnt{k6<t>$<|M@`y?LfEvAWm4E&*oC1fP!>>y@Dx)tpXBM(x>C*~QH$C)(9y?ren3Hkd0mJa7_n`+GBU&;u8NI1J$!t+uHKTQntJ^|+KAv&4xMyF%hCm)e^yIr?W~R}fdgNitu8&89g;3z-qVp4H@2Ej0kRV&DkJOBKztQr=b;El+&Oi9ubHqxvbFGh3YL4{0SbfZ&)ELmzeCsd_Co}xBOBdfAy3%r+aYP2J3iAj6i^qnv5XgTTMi3sw}yKT203wCXNE(DMF#P|RGY%%fU|u%5pE2j%!^t^EToS`<XJ1C0OCV?Gw~k2@n?}WQ#{@x5q+`xsf&s_(VPtK0ZfRkG04bS^VE*L3~S=-0EXDU3cj|ggM#T7Q`nyG)KwmpAEbUlIt4EuxxQG^Y*CRbVDLCfdJN|rheI1)NfR_8V3gd4O7wNX$MLet=`4e~Mg>U9`OhxS*A92}99Mps{VO11ZxY&^Om8FLpkw@tcwUL+991?0u^$<9*Zm>fehM1cBE}MzKZ<K^c(nv+gz4(Sy&4Uu3ecLmtpI7^AtJN7cOu})Ul+=sD}oQIf^4mxxaF))tb3$}+2HQ|Xzf3Z2T2Cjms_z-2xahp193Udp~?f=p*t8rcJqNKblt34OyV{v-qv@g!XQS8&pN>Hjg0S{&tuilU^(Q8N@0W7_%RU20|yS%0~U*2k)RZ(g<W*8rHYVSLqPiriio1N=hMF{KnSGwrvMS(1RV?q!IP=`p@!bFQ`JKgXWurEYl;g112|QXxJ7Nh4-{Z^_b2S{AuX>}|AeFyxS)Gr2)v=a3FNr0H!WA;7Z?-8wQyC;a&|eCH?lAzL|cp3WX=aX7My(aCPz<?QG!E@U@tRbPSJA?lS^9i)YNiTyX;j>>9CvChqDZFib}PnNw2slwUEeAwucC7qLZ|F-b;5CZs|xQ)zu{!Vo3#QKGJiiM9wz}t4tIGlCooduU-?;q5+CV&hIp<2;dZ%PE;(DqMuO1k=G)7mcuQ&>H#q#^GVfXl`}1IwH7bA;9@BRq!lW)L}{Xg5K#&ihrJ-?YWDYEeqR~wt%!H*VoZ2<TulR=4}v?-Wu08Z;S^^-;p+ZMTMpHlT@#D`x_OR1E71rGHIp=@WO8ds?8oHEo4lc!kEp~~pAU+hrpb0cPAHpRmUIw~aIS&KJRbt^TSmSlJP$V^HD)pjrU1=xp<h#$#H2a)@1A#=#4ts0sKVGo1`uoRWDYB_-;#*=0kc4c#L{GeAT<j$WyOxzSCebwFj^CE6SzRMJ=Zmz3w37A?<(t*Bf8Mf5S2#mr*ttvz)foohk+sdBoSyf`rOrrMP#uH?H#Jie7{=eq)%_yaf0Dlxt{(jw0CChZMp<8uAo9>UbQ_q$FMC|HZ)k%j>UOw(4Jt@2}Fwq4IW~Ei;4wy+f+~7vNP_}+m5GR;a7dLSPiSs9<yRzYxkWHx-~h6y5u@9=E``@%}^VD;zW$BCqM9oZ1Wm*8mK@><xYt}wzO>k5#;K}ZdgM$h1qcUG#!ni=a1m9A~`L46(?hPl6n4;2w?j@{aaF|FV=BzJ=it+K>LF?lvC<j_Z-n=w^exGvet#QpzP1K$%q9})Sse8$s%HFv$4MX;Q8+S{MrZ_AOrv<U@f*d6}H1-o6EBRYs{SGGzWyzo6XWjo1VW1CB8q=8Kac#VmP9Xi$7>&UMzv~VdY8d66D8phONDORsU~RUX!IQc4z!^%3pgu+6;e99G<mFyShkEKI6F6X1c92zwdW{{tMc<kXY2?4%N;$ix+ybqI9UkROmN?iSVs98ZTk@Y?(_7S8sOfh@FwGOp{Y1w;(4qj#;j50m=3<@PY&qOa3@<_}H+6&($#&_vwah^}iwg-az3h$S}w(z@``ldz=wECLpT`+8KFnLc8hmwq5N`m5N1br5ac$E!7y)n2FVRHjm0`E^IJ*;0amtzgA)JoOu}6hewdAq*t$@GO&lH{r+aXAQ_q6Q&M;t$t)*euvH;APOe+$mCix!Xy>dQN%NxxcwO4k3P@B!Pf6XZq2UJ}ADH7e=cg@&Wv3sSwx)rz+H1SwNLzHBw0Hw0jlOo$%-w3tnQw~S^89aw1Pl*rT*<Z-=Zq<NLwX9AU>vTeEa1%VYeZ3D0v9Luk%yRZ1|2$_Y0N3cT_P)sWIQ_k@<toVr5*VNxev_r*v^6#93ABGwh-Qs%2MyA^ZJLXLdcZp^H4LySy;2-H3G@=K-|locev_9xvI5Nvb28&LA#vG#uQP@fbw|T1dRmZQQI>fQHziIUtk9!0XJ%%&xo@!qRP`51+yDCXj=|l1s;;;Ioh|CquTN!0lJx(ubm&d2!A_1!-3th9qYF*%K}}@04DB#C_q(mCjx_U*->?vo9kuhAf!bmq2nSK?)z_95fLF34GVpQ<LHK+2!{Z20A~Q*-IjghRs5}V4>7u1u-~ijRnY}Dn~mytm|%!_0-O{HjG~VP^*EVVhw15fEF9oMd*6gR7QG*+hM*&O?lwX$QqN)3h1@3O7Bn&sn8=ADg>dLR9tKcECq_XFYC3S9b8#Y-d+uRzp6F0kKn}B<Xe08VQFMWc2plj*?vWZgIBsE-Qxe$R7-w7lmZ5p=Wy+v!UVc{fT&Ac&W{pq!&Qpe@(*1j8Yg^{Z`7O8m`z$IpH<vO(89hcjmR@p=E954Ni<^1RoZbC54>k~yx|0u+$lx5M1~AIe$Y3g7)B~jqkW48p4~oGv=k`A1XR`0A=IJMX$*an;vBUMu#S&(){%s8zb)UPJulp`+W%{4ad{vieqHB7#ZZvvgR82#z`(Ixpv82hQuG_XueQIV`UF&gMEBkKjwb!??WSMy^o%Pqk)a94HE15m=w{Nbf?K9rqv^DmJxS0oPpkpKBfuVsOfC@f^Bo0Y(@HR)mVbPv>^G%bQ9E${~kfMW$0|f|IA>Gfl)>^rC-CKV$WWE0_-B-hy*p$(78JA!6p?7wc?2+~L-5qoFd|{>!Qy-VJ|JVD|{j#O1u5$)8#Dy56wnt{?OhyceR;<KXENxIy0MlRq5EdU5NMurJ8U#U_v+@H^^m6|JUId*tuwi*PK!Pq7d%ia<_`m~c?u*yp?Kqd<5!0UdM6C+9JHNYP8jFOGG|<z%7x`SG@s(_RP7Ngg?0SoA2RU>aMEdKNA_TKQM(Hgg&6;NvYKkb_E|NF4+>%^?xbZ|jwnz^4bZ$-{8M<{3I)~@hag-rdzIEs}<Pv_&Ztfx|l+2*(X+^PoPZyz-flA4f-t%EXPIVz`t)&dF1jdT&{3+CWezkbu2@ErMG0;|rILS-vO{IM(Fi6*~h|}uyPIDf=Dz!4Dv25Y)*oXlstEaz*r5|^6i>lOV7+tBaFkIeZ8IztH8NGR6b<R{>SV-!evJN#r-c1KS*u3Srf*Vk}nNX%6bufbP)%0Lymv92PdMGa9kKGs^Ibc$u$n)I(k7x*+on4+P?A1iG^grSNF{XJnI;H_2f{Fcc?45M0`$1$ZuA4g51@!U(6zgn?=xT>>RG|P0K#0u2+SI#EBph!dPAc#h(!gk7Kf69xe4An-(x*6-xluJBCD^4C7^OW-j(T{f?S$YB8Ud)9{k}&!w4RpcRU5dQ7NOIbo(hgWdP=L~#xgLYQu#{1w-CUAE*i(0SSEOU0jS6}?vBg`N1%v$!4TmK>3PSQTgZXNGxksdQW|7}%nTs$eASdE78mxllf#Ox5p#CBiz9y-<92P@@_Jm4_uJYO6+q-L%6I3^?_ufCr4I3PR3eDbNA``E8jn=9<l<kVixb$3wK!TDqbYHsxE>I=xqD_ISm)1P*^<T}H)rzExtEx&f0!{#tvubjMXGRA^d3!X4RFi1x7;WJ$U01ii){4%GrB=)e%J@xbe^_iN1z=vi#56SLCNSX$FE9E0Pf$55LX3Nv4GVp25^hMMI^3K0{;L3tOt<bj#-*Ily#D0`uGr>i=g`IirF*5v{F*}noA_(;-*@DaJZkpEq|%lAg2fsD3E#lBJ^Qwiujj$Q`A4`H0Y5Zi37wKct)6)mNE|ucuJtDWS_+Q^}!OT@6ekBqk($(Y#{%bah%{-b1Vry55PU>$)Z_GH0x~-uw~6ARnMe9vo=`L-zk{P5a=4I%~&6L40?@ry(5vOEY^_c8w-Q`4;$>43<Ab5(UUoOV#g0b;AqyA;^p}>r1<E%SI1G=X%RAPd*!-Ze;dzM_<NJ3q_vHeiwn}~?tv~8UVxf_TA;NRmIN4gIp=M|AK%87iET>3DWlQbW<-z5>SmxG0JLrTS<Q^YMKdU2^6t~QPyf)dx{ngQbS+t8Y9zP<tbs%{8oQL1D=~4ZFeCk|%U9tD2y>Es8vO)>UN?fqPsHaA%4Gm8AWwwQnM|+9t!v2HS!JSNdeGBl4)}q^j1rH;)ebNqhQ%mNt36u`Zn|$yQ7!Q&?d%r#s@4l^vC$AO0`};DTR{EYIDyR?^Rt0Ki*OTSzK>#Mcy*=dzTs9(!z#$9nJ0V=^szwYo^TV)8GtpAvZ%-qt4xlH{`U1?Cv7cGvXn7_p^V~VCsWbHYs1~G1ib>_my^%X#~OqFB%-Lsgl)R1?U$;yqa4pCdg4|$d^e}9o5J>{c;SXTmO?A2=+Uy<hI{gzx*((OXdA6d<GGCHk8;DzSq+uE&?RW(B$b#xB%?)N8a_o>3XArHp;t&TW=W3aQv=`?<<igG+PT~KrRT#%&HGKZ3+VG%6sf$hPp7g)UA#>k&A>^fR<)Q!Uf`_yv;T7y=pi(+NFCFAG_eoZr@?zSdKI=L^x&-)o#ROUvHO)>n@<O@c`jE5*r0YFdVP|iqGN~>L)26`(g4HPGEMjHJ=bc<g~+kZ29~7Bykc&Q_m@4)$BV62+XyN4@c7!v3i#+R$L$_=y=Yl1VMH`2<c*j0|8-*|^)}en7va`S!4H<2*9N>2sSOBSFH=;yECABKZDULh`!b1q`z_I<uMGvk9960?r^Kn`r}ri3N4m;mtR`PJP=CjhGv-7FO-SdrRK3PY6OvL)Q?Q-Oon<=Q8Q-vrataY}195F^xqsub-v3|va^H>MxE<Tjv#I2Bt!u16!O7aoh|?{)fJtG}-mG*>1sU$!3CY9w^CQE*$*kej4&YyqBU8Dz1J!b5RZ`RX9!PeU=wOAQ#vBZy9PpD^?-p59m=&O>leN+zNSG9N!u-IR2_}ff7oMJw<Y0wW(BGO=hMM)>I|%-W8)}%FEljbBxE=;gTt4A(3XUT-01Y>Wq5u4y-T`W`;d|4898AX={92|ICF=|kGIbTu@UgHk<tgw7o*ZVOe<)Ns8JZrs3lXRnAR^scZ}Ggon-tp)=oPgYu6n@hpX~I@%9Z@>VbhZbn3^;jb$G%y83<L`Sj!$PP;WG&Tu$?2n5O@bKgHdrljcteP|1!ydVB(}8g{<39%fd7+PvF;5d}tnwzu&$g5*V%rPO;I)LRmRzfJmHX{rV+PGK$@9+33VK{rTl5ZXxe#C4{Dr4q5XIkN*~zmt+84}XU{+v9mmrBVuZOblpEw<H4S1Nb_|SBI6L4XNHFAS4SC{3DqwYehY9G~4*KTc9JxCgiGFh%mh7>T_JMf0LKs@}#sWGD5G@+Ka_TD}5d*8Qsa=GV}#kSNy_ISA=@1{L(|v7Xe@hHl(A_5!W2c^|yCMuXL8KScC4ESFu17X!7GhtQ&Dgpk~_)Q%a12Vbe#7ptcL5q`I%-&XZp#DqX#+Uqq&SG6Z?mVHwBZhF6eIg|_S_BE_}#WyF;rPLnnZL?f;pb*rO`e_>-dVJ7IUcd+D({m$YHkW-PPf@Dotjvomx`7a}WyL>VX$`~}_)P!q6gn`xHRG>+9{kX4MS}I-OxWp}3<e9vIZ66-Noy)iMFmQ{R&_y^lM;J6IFC%n=Iu8x?rP&^1IpEl}oXgdZP=~0PmNH}kCoL+O^Fl#v!>@&;^CDPE7+?otd)!qKM(B0H;#l8SQ-;Vmq4Q%Jz}%};hHmGJJh4P@Sbe-&>dFPU^SuL>%%sI7U`JCBpDuM_E7N@q=*poA+dI+8L`}Aci4dl$aQ^T4))dN;|2GDjKR94B^?+`Lz9me0k70M|n2i%@VJc6tU}K=u7h0^;s$F@<y(ZV|#si5`tol!Vw=gEBLjW=+Or`QFISJWJxU|lOJEE4>(AFzDvXuMe;Eca7dUgq18g2CdP@|>`(YRX5W92;VEY?it<i<NueISzPXSZ8VOeBg`CjKauq@L1!VS|Jis1N^<1pKg{$~~PB8EMGYS2=p-x1FWZ9i$3sOl8y~(IJ`?i$SBkio{!GrWLXhZ(%Rm#~D*^!$Wg4g+^hUYio`9dlipsO$#qR_sR)zk3JgCjRX#*{4U8(tor_+l({x>`e{vs8!M<<bSG~?dm0a{q=P9vuk&-$Tg(S-N=6MB@VYbd<ibIuqkrHwy$|7n=L=7FlOY{#0Mr~{_kAzA;Wh2-0x!gwYa9^QbQx`a_Sj7ec+e~kF_t6+cJ~Ji8?BmHeWNDVT$~N8K<dlJgu|I^gU@7LkT7A8Y;~4uugb3+$B8MV`ovr|?y%L$HKqZ4D2s=wqkn&a@)-qB+zBAe6!iDAAU9qXr$M#HKe}=^TrCo-PcaX!8&-RN!~r4T)886Sb4d^bl!oq1zX#_@6ffT+I0Q=4xYzzsN$*_Q&@FS9)?UNZf!5SOuA;nQrCBf90r93wyMm9666+WtpV;+q{McvVa@NMJU`-?==4E8DVt>qJ&J1+=TIf@I0{6MUU}A!GqyZt)VN5X9drf<JMk892m5?9x-Itw2ZT{vCwFp#SS?{NG2RlHTCfo$_Y=XBQtcg-r0GQ@VU|^kP_8y-2XvC?>nZ5KwWIi2~uqkLc*KC@A4KDPDpcNU2c4|GIA!$ZhXF>=J<wHs%P&YHAMQ<Ku0ks`l4a;5Y^cmZwN^SIwm8^rpsW`4I2^+ATePDM6omhciu&OmnF4OitysIjC%A`(MHWV^YB<AY$_EIK}YlPHD^%mZGRhK_~<j$yS>%Ef#_$y~PXS!L2f?I~b#;~V?TT_<SWcluVfw<>U6B;eii>kg@{m_LdJ_1nO1=^n&#WPScG*GRJ<`=9ymhgb10)T}tX6-Z7H`Dz={W4xVbR5r)p4A}FUPQvZ$GGh*D2jy!q?#;3CoTl^!>NMG>@s67penacM1zoaADQ$5E?-#&Sj|$&B}<r4S9eLa3}8LpPDNEg!(hwp6M}|qRjQ2AuQ)|sQ^i+Z8un6r@Ur#48y-Nfi;PXzo!aZuXqw$hM>Ojx-iWyFRC-#PH@#zQZ{<U+6zF1<J-wC8BR0J<D-=Y$3!3}blQ2R~C@tft`R^cL?r%z8C<5-ca*}C<&Hu-fLtIub<rTw{#Qnk?aSRdcy|PuZ7JlFR1X2;<3L!hzdLPDvauPo$x>X#;{(-`;(|m1bAYdW}JQ-N1#wU0nW}o3}iv}JfCcCQ(;*19nI~XveC4Afbs#?)BAsywKi0ZMq3H~~K%z&Of{Ccp*mv!9~(PGr>^MdU8CK~7F%Gkz|^<YBxy-7pd{kZs@Lk@sMt`qKAU>k<#g%x)LzJ0UU!G8i%s?#+@)1`!aS~j5eZaO3z|KvKN-0`V0>v1%fbmj{jTyUy@25H}DyM!V;*i>OwoTOv?qU+$c{|jv_b?QfS1@5ZD76PzVwkpmTU}N~O!q<Cgal@sfGHimbYPaiU%7#D(<Mc$pFL@67txmHCZF0<b1@{S)BHOyLW&%SkKh+ZZC|oo4o519;HK9`h$CQ<c6fG;V{^bCCY$eFu^8=&cDbBEk5SWTXN{mPjF+CA{l;Yj)wpY;g3@pG4dscxP-Q;Ddm~zAyH%VYu3!w*XTHRCBsPd;sg;9qw@Hwe8zQeFogs~3O)?+S?c(QJZt#7pHVpREwaZkaMJ@uj{?rsPFImo;W`<sc8MP_yyLZokMPbN(+2t#CrRVQg(FuGVM4psH1d&z<`R&=;NNZ6)6qY*;ase?kSszT1(S+mo19R}*j-7!SKO|Jp(lstH9ddj&hj1l7*XMe<(gxwdW8tV$Ou^o&rV>EwNZr!y(d;(9HCJIfM!U*l@r1)(=zl21g89hE1eM<V(N>zQdw^<K#9=zbVxALus<@M@CyjdfvV=?dnIToY+j{^&UF2Mq}(e^v&mtZaCL|ZDdZO7t5VXhhU-eN&o&}}g;_kg_IYj@CktM$<_VKHaK0=eE?*@CcJ5fGTP-OZY$qCFh<4TEj5-RV8IX=r6yP?4j8S#t<h!*A;D=s+n7tL6`QsU)WPV~asonWI)+(0Ca;ZtV>A{SjVG?@A8Q&X-bIktH*z<~{`{d)ZDbx-e&f#o_kqPGO2cwk3rt8X1@#n6@d1Sl-#GX@^1=78=E#^zd0OE0bnvbK~PVau4d@AM`NydqOg1AR299gk`N|FEuKXb?(>|qAcTO^M2fZ3v&Fhm;8HMx}O71u}Y<^Fr9I&m4afF4k1>vD6X041v+TpRAYY<$*5lDxqoh3)S(;qh*yh*-C#Qt&IJ<KJA+6ipb=p@W@bATmPNF|{(eAVk)!(CHg0U%`|S*U%c1}Hq!2-IJR2_72gS)DqU#5}gbZG*BKr5#IFb_6(|ek+%tjwwskag1^<DCnm4s14yBL+97^pvSI80#8qbi<l+8<t1AivkrEA+%nke&Ue1QDURU{F;C&A2KNpsQ~~kRV^1l>#P%=(nwu3*mt03W)O9+U0!{$<sVuW$V^(3MgxL0EB0wl7aiM4?Q(T?jgsIuG+WBlg#!<?Eugw2d}@o$i(97$n!_rrYd|Ufl)c-5iRtm`M$?_H13?KaTu=&hzqcw19LDT7bxPkso;cvD!4|R>Svk;uTzTn+_u*VPbqcJ@$pJ^RG`L*jPBZ~5jGVo`K!lhB(n7tqk6|iCQV@?{`ZObnbH?C%7U|52)^V1#zqNX(V@N2#DMNLw?)C~<^*7#-9rNrO$UDTkcv;#0tLeGv`8mVEcg%M0?Dj<5y_1=I9~?@yk&td|2Hyf*vQk}qzwile{A{UNfi|2P;ko|&h+@GFlQMkxW_?q7|OF{2_|R!?#m&FF>=S^<_302P+y^F*9&zZ=x-gLCSATQ*<dV;=t3N>RWZpAZTfBKx}rjqzOjQqUcuScL4smko8_%Bx{(6P#)-!6AsXt4V4{On$vIx?p~IOj62=m$NuVRc^ADM*I^mZ5%>Yv58Vn>#oyHUd7c+p}XzYZG;Z8JYw2E};NFtkyYy^H(K<rAVJ@|!$s`Z#_tkAf7d?#YMBI-3Po)WXjdzHURGvQXU7Uxni$RZPWm@_KwMYM-OfK9kFG86hsLus*F<qJ`HNSIK*7v<L=^kG2>G7N!2$pqF;I#ly*BVg1j&MLHRA-Doe@dBzw^oRa%|D^3Z`kDR)Nul&Gp(KFu3loROQIlE$Zw|kMt&-&9XSpDLbpnOfSX}&kHF1ilff3a1Iq^g?o+E~UoFdt8!anTYI~>AR?O2-@u~XP&Rd?vwnIT<GRfjfr;p~rk3acPhvZnOfRZPhl1S*~mZ2$E*dI4ot(^ameh=NzZGTK10%iXM8cCSH4X-b<muY`qqe;ZX#Z%+7P=*t+hvKYB|E~|>657qQ{D7L_-we|Xr=7s4X-GeY#L}_L`o!D)rfgHtxvi&xC7U05GaFSS01VLTr#0tytitppQOh4Yy?Y|;z{oItT@d>}sjt(jVa0_@D6~Wi&6-{Ury!kFND4Xn^#@@}86xiai*#%z<>kIkZdS1ao7+>T#8kT9JWgbhTJ$K*0%p3~NYDwPhbcC2LcxmVO%8X)u)P-Bs1`<7t@TaUn5&Asp(&x|0##RS&NB!X!_NG4989mrmduZ#)u)EY~6>F_}*zGcp(M+a(R&i*oD=P=oyr@Hv{88r*@*`@)Ya><jB&<3G9wFK~U^}i0aMqHz)N0u22|BzeQtc=@gBY~5?ljOT><XdiG%DOzcWGuGGO^k^+FQh;aSt>T>IIC;mjeGlFhY@_>LZM^Ab31puiBU;iHoX<x~i#_`~&3XS!UB~73jiz%~g)7@9Pd2$cA_(>gyWhG^pFMR=ehsR}>rdn!aChqh!+kJP#KB8~5rMr4jw;b&I+OM%cC?XzC`^QE>a*vB?78$1`sR^7!(eTbcw+6vI?c5Q`){OYn9{Pg)`yKVl!8v0AIl0y#<bdN%en+6C`W-l6$HG=~}`?ZBle%YhaP7*r&bT@-+fF}g7ZG2>;$b|<mjx2<dZ8S(XCXhKJOGJu{b0L?gMMctnDl_rmsfR^{$W%r{(Ob&h3Qensuz2O}{2%-Q^Um~hP`y}`jL`fYm;M-hsg7<VRY2fr7UJ9YATqiBG6q^PewQUC^P4IscrleHsoHEYdB3Cd*3_)UgD~%9l;{rfnP{>V;+5BVAchPGhQeSLzrR&i%dP-UFN^TFR!xr0dL4#&6nd9^EFh|s`V5yEnGQ>pS)Iq<!L4`?5XOuZA^-!7axoLCdU(oW-+mW^c-V2pR>UNi(NZqM`PCs1c5zUddU!ZPI=~)CRYGcVBS5cw(O`%|{r>Cd<Wx-HTsqWqU{B2Y_&C2a2DMnTFO=c-|Xxu*|UobWqKfqAsx(84UFUG+c&DGYKeas&oHEugkqOApO03flF#@xti3xCY$0EIUF+8u&a^tm$c!oUy*yIT=0a6dFYaqH{!jwMS*QLGi+Qz`CJ0zRSqFW&ci9r0ZN;EbHO!hg|M9w2ba$>#bnsECd}g<BJ~@^&mv_WYDZ7H??>Np!#+T;O@!g1*eu3>FA(VdphA@Vmf7sPkaCjcnk!e;insd1Zjw;44CA",520404),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",12401},{"Liberty",24394},{"Story",19570},{"Motors",22093},{"Region",55882},{"Dynamics",27011},{"Geometry",147272},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88598},{"Mix",23980},{"Display",28531},{"Force",29830},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109009},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",54885},{"Cabin",43780},{"Chase",50536},{"Rivals",3109},{"Career",67473},{"Phone",66548},{"Rise",10300},{"Works",38576},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("allcars",function()
local miss={}local slow,name=0,""
for i,m in ipairs(Motors)do index=i local t=os.clock()spawn()local d=os.clock()-t if d>slow then slow,name=d,m.name end place({x=R.origin-640+13,y=0,z=1300,yaw=math.pi})flow.protect=flow.time+3 frames(3)
if not(rig.kit and rig.kit.v3)then miss[#miss+1]=m.name end
local tips=rig.kit and rig.kit.meta and rig.kit.meta.exhaust
local authored=tips and#tips>0
assert(#rig.flames==(authored and#tips or 2),m.id.." wrong exhaust emitter count")
if authored then for j,tip in ipairs(tips)do
local f=rig.flames[j]local at=f.fire.Parent
local expected=Vector3.new(tip[1],tip[2],tip[3]+(tip[4]and 0 or .05))
assert(at.Parent==rig.body.PrimaryPart and f.glow.Parent==at and(at.Position-expected).Magnitude<.001,m.id.." source outlet location lost")
end end
v.speed=140 for q=1,40 do frames(1)end
if v.x~=v.x then report("NaN",m.name)end
if i%6==0 then task.wait()end
end
report("all cars",#Motors,"without a body",#miss,table.concat(miss," "),string.format("slowest build %.0f ms %s",slow*1000,name))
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
