local PART={crash81=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpkkjL0JLranlK?dOVDy?+W=q87#`q<n3?YGwh$E&RaI3bVnihqLhT>XsHD_nghPwpZmAi<JZ~Z9@LV2)X8%6Nnz+;=ySvMq((EOtlX@7XUo(IMg#&*BwFCOvcwbn>*k`O-obR<|=2B`c&0E(w57wFV*3v6m`+)<krzU`)hiRHLAvPVH2>}p~%|=HE>aV{ry<>;+HG|pA{21O=>iPFM-51glRh08f-<m7ul9V%@`C9hF$i{{J{&lT=-&U!sHL9w`Hm1|oWDRHIO6x`2MI=cov17qjwk9grwvccUU*P_=yswYASLgiq*1x#^we!A~lQPBj>c_AP+bLc1zRcKVA5g?hAxG~zVOIIh;b4vT#X580tkGmNTO*<=-jndI>mLzi`iyve+c*#;eDkO-W*v(2(8zfsvSVdcM|Lh*RgD;u&$w|X-}$WS9@nLCj`A8eidk3UGkzcFV~VhMYCnql=#6l)%f>EZil{0w`;lyXP4sm_-bXsg!mVp0;dfGzPe1dLq_TA%XT+llyGhu^3J0gkN1EtmAxIay%)>ug=mYVxP&o3fhu=r@FdmKbj|t96rQn31_=pLPRHcbt2bbV?(#CZk6=oyeYs^ynB8q9oqOhNQAk=>B;;ZqT*W~%WYp;uE-Id;LvAuO)wd*nv*!=u>ey&(ki=XaGZN{|PlkWiP>)ZOYX8XF<oUx5*t?R|K#`j{WNuRYv)EV2F=1P+J&ieT6q}PJ)+m6d*N=2!}kjp@B^0=vQocJlc{uw8_EzS^S6UEzd4bkM`>b%I&M(M7`utcO)#^TZb!)U9#Y|QA>3dADww2ZdP=ySbrk2bO-y_ZdN@wgE#{H8}WYN0LTOr{4P(fbs;_-V#07fEW%J`d{Y_4X~T+J3b#J3aQVqEh?Vdd@=Wtrwa%Rxy3sRG)ILGVwC=)aHf0kb|1SZ>lPC^Ei^<{_`hK`q7K3PS%NX<UsvBDiW=46I0o|E<dlcy^#9mtUr9J@cTMXwZY*5`a)0lW#p&ojD!;h&d->EI0s%#FAfG{^1hhs(lv858_mX=4Gw2t%-$-ZkJ)54dLyEI`@WMG#jG3ouJ=*n9+W*vAGyy-mvLbqGZ7OM@-|$A*t-!AbHi`cx`{vO-V8Yz4)P{GBPB&uTgQDe;l~-d>;R0>>tR-6R(v#uy~Bk_LE)IG%e1enRAe<tv6Flz9`_p#O^3(EYesZzJV%EI$cG4l*?4qt-h{`;bEJ6B*TK>FJ>)_qJ^T^mLQVV*%0?>h<3`O3c_uFmjXexq)3{Sl-7$s6nQ$6~!o}P5?GvGK9#8gHo;72fdvCT<R~4&m&RSy@>nqcGxt4svU9{D6hnHJ35BI+Fs<z^tFV$J&t*zD+!y5Cx)(d%Ayy}82^;B|l;7zYZ!f-|g3EK=Qni~)dhbKRyhtYjC-uhZwt0v)0?X_3e&sO6radq)l!`YK`<;pLW`<RWqrT8SuMG%yASiP5GY`t%{&ibpinqpP!ZFi<pY%hB4h2CpXe0R2^*FoJRE3q+k18-n^U9KTVBiCi2lF3o=kMz99b5vgM;mFKbz3$Z)-`93xTCcq^8fv<rR00Pj%H~|}yr#WiYiXUW%@$V+<4fxu$wcbqUZ@C>DI1n^H&Cj-pXXJ<$F6r!GWp6Gd|B96do5VOiV_NyQdhN}1NX+((o8}JHG`4{6Xc4qSBwzCr7J{OK`{nKy#!P!eYik{TmSC2DOF#6e`8BilFqL)2g_g?!(=v=Qe8J@FR*OoNo&=R)dXDiMrM=AWJI*?irKk^+1JSz&6T-$Lv!o}_Aj-a)lzazxWsO*&7L%4l3G+)w%U7XO~X#c*|_#?ee8NGv8%F(Tx3_2FbE-6du5C9>pSPQxMKV^KZaR<FDRw3LI{%wAFyDdWP%5!$%4{~353!FAC#!2Kunuy#MCi`m=Kr<m_DdlZPwMR;+eq|jqe4?<BgWsv~|{PvDLNeTPw$MDo5X4EoX1!omgg}_<Aom<7#P5<=Bfn0JC=DYcYv#i<2<S#bEZOlRn<FTI)65SkeW><%9%L{E3R&k1<P8pu&|c5TSw<5cE*9y&7=9LgW29PiwD+v_zR^tnK`(Ut5-9mJ8h$?m{iD{NxMiy*Pi~7tI>uo$JnE7t?g(to5cEXKn9&EZd50M#?&nY7y2Kqu0*Z?t5WhFFLP^uYF6BztXBTw)!WTb(~kHwX;_7)9!qkRURi=e6f{;XW7oj8qSrAC>1y;v0%Xf1r2~uVo?&IbU}%N()2+Igi;41l&H^CQkK?AgbGR@lvb2FLTo@xn-Lu$5Fp@#!mxVX7wJ7;W^1XaE>uIR&{N}k|C+hh3u%8i89xs{zP~ROpKvbXBNFkiebHI3&9>Tnv!>K#sZFU2@xjj`W(>>V$FfDmwR%tavsG)>`D%-4i>cK((`l>48q=BcUmQAL7q*v&0U#L?BSyGR*FG<Y9Au~gh8uEVpv4X)9U5pcy$z)ZTIf)+;f4|Fwq93ku{|kvZKk#6X#}QYBVyw~UdDCMr%*9CfJ14A2U<kHKnog5Jd`F0THrA0fJ5np5)Gvprs+Tn23kzeB8JjbLus<1R72^8k_@E@T69o(EcMLQ8uiau$Jbm8aa$I0;Rt_=c?a}1>*8}E_>`RvAmQPGDbc%;8@m+t`jA7ZfaX8w|2gI}Zvy->vXT`HsEXJSP~?VWL~01gfg0RWk#b+?tt=W`m9fQDRMUzpPai`aE*wY9qdY~@Whc~ElV|n9xtak03DfgRy)R2|4QyIM)}`xpSs5Wtk{EsrTQ5TvhONEsv>01^(H1UeD#Hw&Gq9qU-v9rS(i?uZT1spF$|{g?;q=n1K`*|Y$YndZM!u|uXxw;(G)?}5C7LF3+}=d%OqDMjF*uPk`DzMXs{O!asLF(RD)P!%*DFIQPLz$6(w*_euxm5L_FvUzQ0RkUt^dRbl(}|;ZZvycnl&3(XM=67oo`pc?PY>OpXX(-Db0D;UA4V<22Rk|r#9>)SqCfK!*yNe^^Z1+A2@+LL<F6@hlBE@+O}*?5555Rbo@l~cp=_9@atg5jZZ!8O)?Y?;^NjzaGh2yRsosutn{&^Gi%907SA@#wAQO$dtYDGTA@m3EHnLGr?sc$60(FWc;bu1)e1eWL>Z`y)MkWewHG4~c|=)_FvQtGq3$zr*=g~(ipN93BgEw9q&|GW*tks82|H%^;P-XEanEg`Om3e{pZ|e$lTQRm7uvw!B3wuhrPf7{o7tF+pU1RF5{tAr@vEu~?=+DRQJY9CT9?59IbQ($h+PC#VZ;s$P|7OP#I6B9#q%D|_u|L=V5fYFv+>}b9;Vnj<XT9HV;4n?27wVHhl3%rj}7cS>>p$2z~G*)B1L1hrIthFBL|XbU*@d_lgV&#<i8D&-)ZZ<4N%50NAKgv`nBpG7Q|@`cq#-)?@+8crx9f$K2(;sVrD|3Wg8%K>*z92_>BNR&Y2?>F2vEb%oBz_MnqlAdR8uq-3vE(<}tgeli*V!KKWmnAcegfWhO`mui86pUOi{_`54730|f$>6O)6P$|&ri0y>yY9$C4y7w75&89x)Q1cnFzBoz-cjf((qL2{`foJ3xok*jHIY^HAXwXu<}<<yKuv!TI8?=#6l4rG#%d`2z{PqdMK?d}7^KH>#CU@8Q~P>$92u{<qmu?;NOi8mIrcy3_{CDCEPhlhmdQLBlaJPSh_5MO502_S));UtDKvm1>cv&2aBg(b9(I?1c(e4l-a5&VAQ8gaz+M1CHW^^%g3k`mB2j^D<oq@<*z<okFu3WO*}6z5=n&-*eMvKz%vhw5Pp`IV<YU&%Cmp4XbzypjVgwz`-edQHe~>o8z~U-Bdig>_<vC84Ai24A%KF+OP|nx3a7%DG16mvQ^fdpuergG8~*2@PzW$Pi_F(HLP?#wdlvMJT+3>CBiOOIqA3X;gW_=fDTaN+yMNURL7A#~*Rf{5S|jirx2tfSv&u8mPeu9ju_iT!8`(R1hK4R)d5uqxt;;JmWKVSqJfbp|A6mcS0hL2Z$AvEVzIL1se6@1ZBvPIRbr~sYxn>4JMeT3oJ@4lw2@j8lkko2&GAbQRk5WD^!J7L_*}=KMHlmFYKglBFwtSg&1`m&~wI2%zB0iE-8*j!b9Tw!ptZ|WW5+GB_$;tETPYNBt-%XKantDKy_*YASA^oavhkRh+N{iRTmMyeR!X#q9_Uk7}7!CXMUhS;JF9@Arnc5q9C1^*7ue059AA!$g0E}w`|Kw@cD5$@&6RQ<2Z^u^_ljR_<;ddK5<eQ)SMd!KuF5Aq41hvF}Bsh*u9pnFJiBxSvH?<pM6fgujHKb!SDOTxvgF*ZUT;<IX~Px`9A!^X9!LrV2I}n!4Rxa_y;xWIH6~NMvZ-h*G)Ek{6O7f>|O~m?BIJ$jh}cA%}Q!7IYW*{xL(H1V(Y9H5YHfyM6;7se9Sse=d%Zm^iGmUFGr)7BGG>%2T=it%!}<JWB_Zss05Ig?4nYDda?RwoD!=o>)}(LYdv*d2(VoUAYM?_Jjq5I$1^66b1%dtI2yShIgj&992bGO2q*-!b&NV&*IRW4>im*!tY)Lk)CBkFz?9f{Xw3=8Y&6q*eG9XZ-xSweFG|)syHZ<6jOnje$bq2#DJfdhd*9wp9EBh4Q!=I~++IwguS-*mUF&_~7W#Y&#w>PWyNjXk17>VT&(~p<kKgC{iq-m;+P^HeQ1~cPnk(n%*kmx(VlW$LFibfcjDs~8#S~-i=6zZhH+Ac+!QjF$HiN<l7lSnoWMHucn=50j0hTGnqJ&ZfSFIm3Ksg#}gAPg;q+oX6jBR|`TQ$bj>U~*S>&-V;yX%GRwNX-Ppdp4AN;FLW!VMD*G1M>}Xwd)+HcyRZJgwbWj$5eYaO~z$EfLL(0003X03%@-C?FUMC36XF);@Gb4N?h?WP?lyq7X&KAZG>!00sa61PCZo#ehp`6u~QX+^D-$G*R4;mc0~@+9&rAu^Khx7dYsX@pcn<>ZwY{#+7akvwp{>K%^+w0=j^mQoC@Hb`<oHN;>i?Q`s7Qb(2*p7J5$5gnd@qf-VcXrRUZVIUI8wyonkzB(;NJKwW8~@#wRlDNYwxtVHu87H1ECCPqk#W8)fd0fXFdQJtB9$yShS{(SAkC$Kgrmt-(v(}cRuDSbPEVX3c0MIhP5=wqo5EzKff1ozyl$+^WU@;I?^8aL!&9N<i3s-rZOtroBR9Ms*mDZy;vwdn}J`jX*Xu$c^UL%N2-0H}2FpFfjCMzlPe4GB=wk+;H(pxgf>>mtU8Et(z%8U?FelNTKadhMAjuJ)?q*w|^lUU8g8e{gYH#B)N`FVE`}_Wb24%3Eivyo4GH0`Sn+gwTCVD70NOSPDp@<<3BEEeR|S(c<>%+IDsa_k#^ISLy-^7DUs;@8ggMl0@zonMU#>>*=bpWuaEPx<_b^FG7(&XOg*DGx_9Q`9&YARn?M4W}nRlyu<vk3M?zYtH?gd6gH_uP|Em_dg7+?zN}hpc8l9Hi$(DQ=Vg<N>pQ+<VmPp7I}NSifhk9SgBVS=NR%>%L06I+IX5oDoEgX*w}44TRF(J&FGY>Cn>VjPd}cb{*pKq{lV4Zf*ZTkjI+_E&z<NF1g=yi#j!@-;sC;0(%m%M(stqJYyM+G;#e|{}RHRgA(kesV+AmL)AJw>C^zm+<xYc!y5o&;T9l=aAH`OWH+G%`%ky=Q<Uw+quVm=T|7W`bwNDm!E9wa%n32+HGjm&w%7mBDFnF1m-CZJ_m>40pUC?>^jy;=TrZD>0pjgarjI->R4!g~MBJkw)5?`u7({o@9}kB8GzrT2sNuf|vaD1K|MMiH&5RDZk%nm>B!8MO6=fgAyarzS@<GTC<Z;okeH!M|(rTn%{#boaNONq1i0lXhAuA)i0MHWGO9OWF}C8kD_)j=;^VfH!D=`6Hw>^XIoo6*Mz-*=hiI9U0uKK3`XAJLFsjLCvs>6x|cYplwUH)K5ruz>+ibe_^G-G?HEmZbwk74^pLfPqxEqil5X{BnMjJg`?;=Ru&yn1NgOrM0}rZ-)792m@L8D$L<4RSC*DMkwVc(bRh_%%xMm;x;Q~x7&e@ELZu8Yqm>|c@4*+&t~|$J1*DM!Z_FDP`wA&}Iq0S~*OdF_?wa~}EGSJQ@otWeiLG4|-45E+Q_fMQ{~=jAVDnt+4>zt8@YM*o3<*!^7rrW_Q1on31EkkKW6q%q)P~@)=UJ5S*-v&SqOp$zW=q>7z(g#Q-GpJfhasch=+Fc<I)l$fVk;MTPM8DJZy&3tBn}`G`4CjWIcVcWENj=9$!)dXB%<$LfW85S0?WO8Eu~4H=1?daPw%s*=%F}_k&;f@d|$tCvBwPN0lI|GSQ~)cu?d`b5{|Dhs2jha8@Uww!WqtUxt-J^A=Zff2hD-ZSm*FY2QO6uZqS|@n~Qb>EmE)-<!-0VB#@<D%92uay;dNKOc0c^j6m@F(y|T3pnpV*$nya}&NN#Op=!8E7BT`}$D+YwO8z+gT@U*l+XTraq?%C`>iR8#fOPOM8U)|M<hXq4NQYs_E8L9^E|LI%g1R4FPpc@ij^tF*6MIcR!}f2^MML@LsGG(${p9vMy}jgL{t5AlrLovjv<_E#K&ye@ZpD|~!HprK*e-D5Q|-viKljkIM>KhWVSU7G%|(4ghvOU)7pH!brw3upij+Tw5=QPeK3V;V0l0_)inb&h69}DkOw=<u5|i8*Y@|X)C@6?LE-cZ+w|C{vK#qb=MqHnDiqKZ{oZ^Bg=*Tdo871mZ>ewTBcb8yNIQbzo+%s7HRvGwt$doYnxn`fIK*-@_2#lnP0wohSQyMR7t43{+18o&%B%5%nUHt^EKs#xdYc-c*)h!+<&(j~Wd%X|}2ZqT!5~FK?a{(AWl4Z2jd*LMI-YGf8=z$f$C)I{ESmYq;(?guDNM0d2RJB+DyZ+Whuqo62GMsZZQ823(olTFMcv}(!1`LF%vPh$}NBJKU#$9DGY1EqcD!3_-dhGOWSObrl<@r}i{cku{3OiI5Lyzip&Mxf6l1vn!oQ^qf{sc6RG73{FVa;Hs2$>75G||=0Tx;L2u{PXP&%5BH0Zlz4fqElWg)X`<%0(^WZ{-KQdv<VH{FK-QaI3+OWO*F~0*c1UI=yvD1}D{N-36j7J-3(RI$sdiII>xkW^iXzJug%-;G7;My_M?xZ3Cz_Pk{!dB@OEH-@=<3w$sPtP$dE&eS3=W0UX4`7M#f`sTegKH#TI_SP=`akyhAnmTtDUbfKj+esXT+xO>p^99?u>4zkhrn<cUV#$bX07yrlo<V+Vby9B;E-Y|PUK2qK$Tuhg9Re1~iwlUvi&gY@2%oZMh-4ky8dEWsPE~Bs^^fXRfE6olq=73bF(Y47b3;^8^XT2yh)NQ4dI8&~jP?Ig#q^zO;UI0xn1IdQQ<LbKj?@Lg_s4Xu*A=RjULHhq{-DIdtF@b+rm`ffI{@-kC9SU6(X;VxZjdO3zmx$V1cjZS-ZOWt(o{88>FAs*o>+z6+ZWVU0Xo|NEH*=iN;I>7``Z9wE2X)qy1r-<zsn+?BW{J*^E{@||)W%`S2qp}sT2vr_JEvL&lBGnZQLy8OK{LV=HY`MNp;ANJ;rZHk<m;Kl{Kk5$_wLy_Vo4b9f~jFs2dp6e32jX!4g&+eb%~G?Ql{1qXf*hd1Q|;a)7PyU=9ArC=pH4pd%!P$4ZuDK<Z&=RXrD}&8g*?_7#BHqHewE>Oeg>eq4zQEZ8j_X!xCvbifw-~bNz>uS)Dj2@cq&{O^*bo5sM9XNPmc=)c-Jp5UfMGd*O1%W|wI9k=Qa~)9mkCYD8WYU%#l&hsO=M0N;espOdXxYTK@0QkKVCc8Me(!LHJw7GmIEPwKBL((2P8h%)Lho7b1ltBmqEjO8DO(1!Ii4Erk<cK$#7FpL~Q={e_b(!uQD&(j+i{z3C^Ifb|FV1S2ByMV}xmj{qMHG-YwHZMN5(U|k%h&d_;K8QC$7dFuu{p7C2GKSekhFA$-75&CusG%*C39JdE+<&idB^~_<pDHM50<_z>4~&X*iyL=K2{*0Xn;O7SoqUv}HV#@(>BHEHQyf!-rsBA|t0eoG(o#x6;uo=wqWGn$xPj%+ijWAV+*WkaF_0Vv&|pw5WiGe%ACiY?3iJ9y0KT2|2AV1{J;I3a#@8J1!X544&aM+4;sRulT8_And^i~JQ{>v4z9*5`hrKZZ+c^6DgkX~m(O$lJ3%QEXz^q^viiZ>kmvF1I4=SGswOe%gq8--eui}*99U7`H0Exp;sd5148dUpcgasABLA({NroomGQ!kFN`GACzU(R1Cojl8=k5euu6NGhhJV?QbL2*&H!@*p*lwyA<)Q+F6p~cxPQap@y(VB>VGhipAnA1)@oc~KiTFuE`X>tJ?@}oYvUVu6?7XkyY+86TIRh_Hft8*zGt@HWBAScf>QRw>LuC^c<g_1nGt3`Lr(c=?W1;YHjRa2jW$8FfUOrxESJ~MVYg2U7A6l(=x!b4zm+y<2bu~H{s)|M6ws~D$F4}~UDoLR_LjDK=;VUZ7A@uH(4si1;tNln^5Jt4K^oF_(kH2Gl#75f`3mHQ%SP*3i$&I?>@fd}byqXC@utfTPy1FIZd7LfNoOMSv>KGA$5<x1aN?OW|?r;RBhBuIva-C|NgvzX#AQ2I+CC?GRru$V323?u3sT|(o|N?5KI0(<9;-ld|a#q9-8ovM`AnR`39#V#OCoK5#0bU6zv_umv(Mga$%7i4r=`^w;_rXI%>W>M`I9uOR{K)>{qT-JJvY;9)sx)n0D*LamsZ}v;rB2<jZ^`<)Pcd0BNb$w6G>kxzUZSP@`@YQCcHL|%I2H9(JpeS_1u*5^eqH&a?yaVt~$Df0quM$vTBBas2--OZf+gs>ChXg3NC<ds;#!3JzQ6@5S6?mX2<{iM9%qgPgeq>DD>rE0q(d|AQ#^8JT3~s?(Me1W7dxrSVf2k3}8y0K7CSIgP0ZpgR)cHT|({Y2&0+j4fUadgyelEy>9l>x@P^aIP<;U8Yti|ayOWqz|0KtgH5z8VeZC34<Z!SppzXk7}E%W3Fb`s4HrigcXz*Zz5Kndc2$xmW(J)w+0PxsF@>uy3}Wbt*c@^CN_#0-Q=gkK2nP;AF~Ik#mD;3?SG-QX4^A>N|ryf?}A;@|wv=kEwSZVa3YZy5*MU~{G3&CX$KtduXwtl%xwKa_(M{93}Hx#qZ`RcHYd`$j~qs}`u?fnRrs0M5%4&p<6ZVnrX?DGN>zFgQ6cD9pjODuwGoc2)e$Zk#~7&&gIJmdd)QzL-E1I;UDNr(zj$;T(?Rmjz0?Fya-;gg(I^j?f5Da8Dag$==c!h~sN)T@t<BatN@I&H}T6sGOXRWTE?9phVoTX{HuPhgPYI)~de%r+aZ=xpn)XF`(olGCOx%iLhizutK4g{%<;nGa+KNN53S)>`A~7MU7MtebT48F@9)eyNTm;Y!}X$Wzj*H36h(M6<SyvU@NMGT^l3Bil7GMvH^fVxkhOBGgT2|W(g0dJO|-hII4k31>-wj?w>Cc0hgwyr0JiAa*C6JEc1}psrYr_e~_q-KkR3)_Z-nC>h~8L9gxu()bFx<DX7pA8>rnr1<-nnWMX{P+8uMoKiHT>G#5F#gEvdOJCLWUDZe@3vaLGnPL-%%|D#jy&}F6QiXg4+pwVfvc}>A+&(_pYuEn|l`HKV)#p6RunspA&V2BT@8L496PHJHeH5SsvqQYmtodqPtXa~QH9L*RVL}TQ>`hh!p=y}!^>m_hELkF`c?=PyM)8QjLTXmDj;jtm;NcRDA3EaffhlE`@lVc%E2(?dYYzP01i}jZ5M$(MMs{^hjMFnw>Wu>9dWl~}L%z6MTvlN)s%pcO*i9fJl$d+zr@QPy|s&jP9)3w3)r5@UAmf+<QN3Wt73#2ngGCx~B?(5RINec#1=aT*vO}MXq08)U_SI6}(nAde|UcoQjD?1#@f~Ni>LZ6(;XxdLP*|5}HA`xCzmaW_;WCpg#OWVmnOWOLn{Uz6>K#8Hi$pI0juqbvKEEG<5AQ^-5WKnOoY~!}ET-V{elA{s^VGMNBg{D`8%OndH0Dbw3mZ$>B@<#2Ef?^1ZLi<~;#-Qj>ZgFQacXY{)=d*8i#ii#66l2M196=<Xz9=tBn9Nf&fJ}<Y;WUDrmu3*;2#8$_MNcbTKpJayWhuLZlrKYJ(&<E^7a=2)SIB=Y%uCWOkDX<c^Qllsp{qvAEMz_DA)g3|0!o01vNKKQ#edcOZOnV*tRjMe9;DJ%Rf)~09M~>r-XIk!Hr2&=;)mIJ+X2X>5*{JqZ01oC8k)UFW8LPq9Ro0=7qd7QKkxt=U$pSNc=5*lV9WcHNm7rSKV99l2#p|oSs|Y-*j<-PEm8|D{FNqxZkZi7B+-&hc3~mG&R=5)3Y$!-U?qDz;H;|MkpZ}PlU8Pfq(NU!hX-5e%i)N!KMXQ=Aa<htMRVRvVIA~A1;6nVRL}5!>xhYW#y}BlHu0{d)9i+NcV#idGja8nAV0%OrJu&uuORmUB13$Mgerj5YXeD&uTlKS$F<tsAq^+A^>b`TNDnG1Xh_W?oj_}`($kgjNc%BaWoSc{TgJ<ttnU!Xn@L8bW_@Ovjh(bnLL~#Pl%%dU!}>}1lT-X_g$ZS~USh&`zwsqnysqdn1425z!ISS3^}hD+O(|yExl%~B<Ztptn_a9#YV_6Wq^M`SrQPRfW6<aD8yakJ<?JJpFy06%-AZIyeRtLmx)rzm*1AP!JJ6TK`n?gtXOQt+R0i@N*gd1T9qV@F*BZP9Uo5?l+Ui4Irz_ZLJ>oN&>?vJwI`W$^`x$=G?9cww97lkm`ecYv`)z-wTKKS2OXHV?9Ct5xmO)-3DhU2-x{s5YNszP>^OUJfP56+~LN1c1`3l;>R)%u59aN$Xci2dNDPj(QHiLXE7u!!D+95er9`>}|G`b<mYTQs=$OPZ$!rmh}gf_03glUWlO_KM2fuvg$OscMLW@qVx|4Xd_Qg2L;xoI31q$_6G2Z|gYaP>nbegB?6=k><!q(<Er7#W5lArY7`1~oFRlaj2G)omL03j5F4UsRt*5j5`0cSR$f^&L^wm+jOgfs4G(sL(S3%~Mewc4R5sSS2(43DvYNyN$}JsYd*&+r8l}i{<3n5CoP(;)4oDSMVCPq!-aEM^}Pz`n~BV^=XZzJSewAo=~xb0G$lDnkh4DqQU86Y@M731%?}GhidaVfm|O&5|G=bVo>jG$ah$|144G+y)X?>4JSy%b}0Z9u<q>wvY2Q&Ubf6n(@_i`>251~9Qr>%CpHxRai><9oyHE0cdN@$$~4~ruqlNE{ta%$xXAqm+F~Jjs|>BLk>*8cH|xO339%0!M1lN3!Cl*JUf!YEWR{}>BG|4<WzI|{${SWs-~7pmYzYjEwPO!P4SYB9vRO2<eex!)2m}mUcFF0-YIM;YW!wVG5}#oQO6sq{#@THTSI*Ziw|8pubfN%+1!xeWPRX$)cxv3qzBQn|i3dx~88{KZ{6gw`kfJzUYE&V$nlqI5%E~`*!0A+)`5b3#>Ru0GkB<|2PxQFbDDKTJF;jLY6PnMsT29zwaCQ0`8YEm8@E&{argn`J5j42T0P-ZrUQZ>tRFVTKrJdO?lmx=MJboE~kMRHguISAOCj&!M$#m+|xR1*~k~dVdM&*KZxa@7FWuHU*iG2~9acj-Ul}_y4_DbGB5v>h0`-I9e#2wz`28MQ9*EjUSwKHw^Pm$8esJ=k}zWc4~LQ4llgSRPR2}An>RScNMu&qf`KHPv<PH@*^=2{Uw{P35ayBrsr4h+I&m}p;k+<@a|Gf@`_vi4+yJhp;xux*b?sYQ%2wUp_-=;L8BTOYc12@{I<Z$g5S<v%q^IGLp1;G6$T#DGc1UzrQ`Xid@(S`-u-c_;l@PKM!Raennhw6Z^x$=70=#A{#4VuL=&P<*SxHHG%Dc6NZ_l{`h|M$arO`yI#nqzZ@A)Z$c|f$_^tsCQH+2$}X*VKCa<BPRT_R*6<!XPus1TAXizDu%7Exu;e*DO{^NU2JsN(;B9QOtC6KCP*Tba_V$2ZraqZrC7qE6C&Za|9cNI)fC%-!J->qs=}(y0zlj7<CV&3P^RMDgv&Z+X$ia`bs@2a1in_S0MY#f8(c-N39e9q?2YGq0f612nQH%gJ|at`Y>a$nybq)yXj$@Px`dO|8n|^u*w8R`@gxSpy3|Y)RYIwtrO$Fq2*$U%*mcPExGy;gbv8(ah9cHzHiP2+hIVG{j=atyyFeY2dzL&S^m*cW`a!DL;9_b>6m9Ja*?fsSEu0uWKM`V_uz)*75<q^sFwHkIGef|==wpiit)4{0d;Nzi=gb&rCIX!*{5St|0&9g*nmWo`=8FyqV#4Or2~+g;VbUC^3GE_y{xYs68Pa~NFvVNfrFU7X(M_wQ;`H99Fw23|Q6ga;^&hm&6yadLT+Pn-u9lLlf#lC5rc3f$H5*}pr?G?}P#vd14>nwUrwl#)6pZBT^XZVBN<2)fwq%rqnW=({#V*`J*f|bLs^<EB9r7vv8?4XNqWqu3f#Ixa@BonEwqg-C_VSW{eiq!)yAUGu;A<8SooOVPkhhH}^fD-A$T~mje;x%zEauqS@B3rTtB5pD2GwrdkVqD&+0cugj#2eFs5*!GI*e}c<kZbE5YYorbsO;zYp9uf*Z@aM!qqhZR<%zSWSZRPJcY0C`a?CGHGt*ECDF@iD;+#Rb%Vd+D#GS1yNVg9tMhW4=Hi6PPjF@L^N5gHofb;UjEjXy$sncX19r?K7N^FNTv>?c*R0nGoZ86OCMK?e9Y7`BRGrRWe_f$wz&hw<hcQ}IJxwtz#YvDhacyV^YEAv~nEf(Sl|aYEil=Ud*enXyzeX;&n_m@5aC1#G03emkTn9eOHnG9^ud4xq{|6a+QqDiXqq6a07+C<5I`j;PK08{RO3wg#LYW74g;>etky;j(j@5mupdlf*@lK>VRd(o{Y6!=em;3JYIIFsMbv<#ip?Hg7byrUFf8FE2$Kis%NWTAx{1mcaO`1gpT8=g+?J9F$7<rCh<xXdoQT>&|=h%uS%*bnFVJ4Z-@jhv748pY4L8iLKAfR2`GV{Llv0V(YP&g1s>Demu2A1fi*v6g*?z2~+#HASXf%QP%Knqi3*+O=(Iw1qdiifESO9uEj>h~PoV-f+Y`0&mq$?>C(8*T$5fR<Wv49@h`jG!LHaXCv^`msO#PPO6JbLCVj!N1JAdtD=Nz3(RfQk9-{RrqqY2M)&UGjuF_yH7e5d^AOpqhYbh%UW+%Tw2LMa*mdoX7D~@pdmo(R+Oa|zPkJh7~H<7bQR$C{4<&w#dXi!Nn~C88d%vGm4iNEV~oLFmduMc(sy1pYO~DRQO^=5DPX|z^yEuxo^xd8A^)phsQcZ{Y%??JDtc4X(8fT8!zUPX6@d=~`Z)H1i1*TY4lSoZ(3)&LufPpZ?gcG1JGn^6H28q<7a`0@vx#ee$<$WBap$}7EnX$<Qz5k@IZ4FWVnOw3S*yk2l0deyXkeK?YP~rtSP&~wYWxK9b>7Y~6?96}8Q2)ia;L#Ej%kVYe0ohoh@y8MTrhZEA{(iBg*FqoHZ+y>kBA>9Jd&Om!wNYIYIII0sNvM37CtrMTU0|!Ynm*%4SlDqX@T1WK>C8L40^icRf))-jYml395Y@ql5h+uY;`R4-Lv2y`;C_bph0yc4-n&DPh$t9aEQ7oZ`ci8N63bMY0KJQhNuTpzUWxRp#HwAAaB{XJ-iGZUi#+e)XJNF3t`y=h#SEQpv|I%4BHaH&^6lwaA-ez_q(1H<e9ZsT>r4I;*cpZ7n|3Sk@_HXHH)qiX)TGKIjXdBQ@LF~Ce>xCxqt?xFaRGUDLuq%l)Eaqdk22Jh-?JB8Ht1bq5motANkYDQ5XJSgahrTWj&v9&s?Wq!A`6tKNe=_BsUF>&NL8O`EtM$f=TU&N$pDYnUx=f`bm;Bv91-sWzjRh25#k9F}a?;h}MBa<@3^55A=0zwl46I<Ur<CDG_vY4Ev{!H6-(X<>+Z7#kiPL0S4^7ZASw9Fn;6lC8{RsJ?TT%4BC?!PH}p&B@Srx%F~CgI}A%gtCFF?aN;cphIfT@#p5xT;vJ0%mtYH*L)>r+AsLhC*=UwX>?7u}m3yW=iKvTpLdr(1a+#F%P8v-CulHniai2o<*31j2v^nL*%qAhd%4$x{4bLVeHl*6UK!x-iLEC~sb=|a;pnS4)#6ulBSq#7N;xl9>!wVv>i--okcK3+-VjeRP&D<jnWa^e!EMPd&^0m{6ii4)VGG55nu|R35-sB@fqu`&TlCGf|Tmfnp<rg0tj^&5<JIgWFl|TjHEFfI&#0^L!q+H@GFnqlMtG{&WJ7`mish?g33OEv6w-@MDA#D^chLj*j8Zzjpb1-*7eijk+rU@qk?I-B}eTQF{Iku*2ocq)wn@rXYQ4@T4=D);+#2yWqkS0hLwC;s&e8#ju3&WbLx90Zb42FnksW6RA4scj^L5QApZq#b8p=a<9d{xk=9hOWR4!a;ZSbX9A*$b-&{r_8=y`qDMdB7LuW|>B%$!58<)ao{Ezu%8<2t71$cl)#yc>qNy^)bYsqd<-DzE{LQ?YR^v)LDrSFjSvI__@<bF{5+~+9mXT!l~OOAMZ||tFBHD=l1jp`wOBqj@+3<wMx=;Ld$ChM#|1mVgAdq>kem5Q)b@l2;MADv7sIS`$TlL{c#rt-p!+JJ^tpV%7S$z=R)ar?AhH2T$IXh1|8g(UJ5Qa2ew6yHQ^j9Zh>aXoXR!7)#tB)5sh}{@g{s|J(JU55kt#Gy577o&l~ox>6kG0sY}=MflJX9m&Yac&ql8R)r&4^Y(O!PA>~l^{&=)6;6}g1_5dFV;Mj}d3@QO@seNDf5)LE&(Zu}lvhc!3Zk*17@Z=^lE31%!_ZvtD+_fIR1bc8B#6~K8ZuI*Fd=M@4vXQ2^c8PsERWcK|0q|p0Ms(bA!L@sB*va={>k@1#qjT5YB|kkiQ1a%}y*7^nrYH|kd{Jq!pts|@qmtYjenYZ5`vFWu0jix8A4=ek#yT*}hyyUp+YKuh2DH4<!C><-p<FMqq7*a`BgpozkT%f_T*I-@-X^{*O{l8oEDW#naRT@yX;LIg60)><oMD(@7{&_$+yT}B+X2|+DT}nGl_9SOLCl8_>gZ;T<hQ}1J7M@>O5GK|Bz|c*%xRaqS(a5OH=DGb^p;gDcPAEOimhb#Ke5Apq=&CV#PE)ej*br0B63HC%Ua9u)ts#~pAz&oj)#Kq=PtG!r+pqbb!&XXGFvg@##F;i?d339>8k0yUL%=DNH+*IJNuy+Dh!o}bYdJ12LnZvb~+sqDT15#NYrH278JFm{_^muNTgH5Vdh*FKz5n#L-|QXH0%_<uYEoe=+nqJ@aD{#{Q1Y6v!7(!7s0Wl6^9PbP{SEQ0=vy(F6B<L1{bzygNB)y-M5Kc%<T|OdsD7<FD%Gsbm*{Q)8RCT4yT)2CfIr0_dLv}BRdh8Hz064F<9fa%&$?scZ6wvFEW_ZJ`%-E`UL-6FaTN-kVvt$Rtb4{cvKmHP<c=u^gBr)5yNWlo#ux83NV2oicW5J?d{uK(@EvACX?YPoq48BD8(yn@7AU)x~ix-e0fB*^K=)h&1IO?l~O8gO{)~FOV$V67*iDIZsUt9HcHv>kJ_YSCs^~1qGaG`mUR?&sq8bu4%BG4jH_&$tr)W|#hB)DSfaT~m4?YQ4aG&UqCT*I`Y#j$sfKq&BE<;^Sg1@yutHbGUb|29nqzdkmwn5(rJPnP7wat;`D1u`I@Fe3kC`xc5v^K2Jz?2$5_(;@di7Q<^*JZ6&~0*2CT?96=jpus5(eth1^SMZDBYYwt!@y$Odp`yAE3(wy1vw9{?w-Be>|pT2_^IJ^76yfLE%1~tUtA>^vfDe-?c7UEiAwNid#nC=(0m={LGEYr8}L@1hdf6bC`A$z&aqt?>jX-!t6w14z<_gNtH^S4->bL*8y0Mo6BqKbv`=o(VV9kiCI@^vynYmh}5kn(nr2@KANm$r6$sU<Tf?v)1?Kwa6U+FYSa8cUD@Kb)+^Z_u8L?8ZQI0@pT{*+Z@G|4-=H2On_{AJBSR*CtT%mQEXgwL%I<UOG=3yEMsQSyVHJ8C0zAxsI<$rdX0Z#y=g9i47ed2vAU_ZUZg5grdZd|wvH8jlgBN<D4~g+FKkQNNM41GRo92-{q>D?r757MI7Hur{Pt2&GZ$pP{AU}cwXn?#2jLk_Y&G$la&RM<?^x%{L&2MJ8d#pD>QbgmfTX4m?1^cbImTCP++cxZVbZr~u`gYcJQ8>qN=HIxXS3>diI<l@v#2Pz5I{wV05hAvJ8C`shK0+rIyCyNc8D;TiG08kSwK!m0gNXMKy%My(kBC`zf1ElxN~Kb%^V5%0bC?^8k6!FMeQsqgO34rOc{HP<52+Ks|H;uBC)r5iffUp@R^yMBT21P5$TQVY>dzrz*j~=mOFzN`OQjP=K+8-{OC!erM9-k3^$}0y>Dd}H>3teX%p!_pI;9plKIzn^(qjf()F){+;{h8d4yIBLjgPGILuyc+C*cj8rrw`K9<=LXh<#F9TYe_W6E8x(%?{)#rrk%%@Losg#VF2N{~GZg3p41MgZUpRJx8YMbBJDuzGsM1douW!gJ)3eLLUYUPTTD|#mZ@X-SghNP^?)JS}DiE5{#5f4~AA8)A4~HS_~~t3VUW@w6soL=@}$25~1M<dLM_Tm<tVOP+^0HhfD(|7D%C?Fe<okVnc0IO)<u$H_c?Y!a%!tyXM(~%|x4ZWx|3Ns-{p{v-sBgnK$P-H;t0j)+m`XADnJfYmKwHa=WT}Yx|zZ!+AW}JTcfk9*+lum`&59Ow%;Q4AOdY4L?OPXE5w%kVU%_jigi8rmn}Pm5q{_G}T<r6fZ1Cb}+w>%wh;*BX%&q>I0q|pJ9glMvKbs)^Ls@*jb5E?7HLLXwwS9Ce{Pr7Hbk}JylIhPZ+?nvwhMq*t()BC{co=1Hc3ds*>}pJKBLrCnzI!aL?$ET-5my3Wn#8s37W(q(}@kfR^};`May~J>x6E4Dcz~Ba6)099bbDndVnwFC_up5(;2WLKUDu*1IC1f+Y^5khIX9C(@NyPOHsgxszd23BDMpI~*Ug2Me<Ud5@exfx-z2Gy(>r_qq~*L<$pr0*VJxP$-~C0R@Q^B}BTzreLng{zvh~)!LimF3Wzy^}o*UeNAJGf1^F!)i=VtrwYKL<ms-$I2wTvWyt$V_bPy@5vclBR9#W8!m2FKS%xgA^^q24{zfB4#CQ>uHAW_VEj2<jlfDQmQ|kI#sz*`&KVpK4g8ibKV`aq#9f*KJvH|5)T#~LTJh<F3ODb4-esTtC+hQ}b!=41aZTp~kRxOKzy(2Ro32D`^TTij(_)_A63#DyKjC!)?`g_)(ga+JyA@94;u6TPCI93Xdb#kp*@phTuZIXEzp&Kn~(N}6U$?X?iJ`c}=E3`{BbG9^QNp>HQ4>HV|+U|hr?Xm#}CZM>0qCTLY^72gwo#GcdwUZCb5UN73fC3Rvd_Z{+35CQDRasO(S7k_wlv1HwRnstqqD?B}*`k-#+giq9O9PHusN^)vtP;{h0R^)#5F{d!3Pm!ZRI=-S<mAiIhz<p`$SBD|IED~%#ux(z1^|E{3;+Ni)rbv8UW?+XsOC1OeaZ+Zljbr|EQLbcf#@uksh@?<{xI@{-W5*Xt_94UlaCC*(vjQnzvWI1^s5FEEo5|?0%LIJODhp3I~-hr{26<EaFPWvAJdZX#{*653TwH`HZd@#H;Jfazd2;+^&|3(w<{3}5+SoSP`Ghj{;lQHsP2?}#4a?!EfN;}>tWR&cTg5fD1ke@or1jU{aI;00S*IoOggeroKm^Q`HfqE!NNi73^3!tQeY%s8cA%jyD7$4%oUhO>tFJwF(YiTwrD_<he=|Ay>KVq^gCw(rVMFt8xn$!xsMU(blDV2hXW2^GjN%m=$aTqf@WaXFhNNCuH_tdSPpOQ^qSX@j^{{CDF7wUi049LUI(%*;bp@=u^>0x@pCP9YL_EEk8X7q4=#7D3N&wF4I_<dZFFSX7wiZkBPPdx52Fc`iI7OAYOQ9=iC`7x2mdQ&Ok+>a0A1zQelQShDq&tkCqEdj>O|Dmxb<0NOIYl42ikaX6O&ObEer~ff_nMK^5mTUM=S9jWb8?S_rRPVz^MVFGT}m?$FYX7zeEP1wZzCQ`2=jqHLNmpQ|W7JP`d*wfhZiK0JKoaGnI0O|1#DjftZy;;G9&@Of{zPlb~hts%K&i%8fuG@<T2@S{gf$({ve@gQ05gz&FyLO_S=eLK>YTR1u+~KNNT^EHJq7!4XCN(amm$GABwmS=Waw_P-($vBJ{;kav|)dCxNJ>O`@EwP+Ba0yt1Ti(;;Eh9;C@5eyvNFu)-ImZi!Rsw&N9_X|jhhTBXN*}|lA0Uso(*bPL4&>R6DFN~c3OR0wH=#V3vDpQ1B^Fwa)Nxd!;uRADHnLt_;OPWw}6jnpa;50S8Dn*DVF=@uAj0aQ61k04rlfgAzCW8*A5j2lhhtw$Nr$zx>XOi>R(LTm_Q9mPGeHR~(L`$x7N+c(hjfhFzFZjTrna{}-p%6?pb%RL==qe>}xyu4J2$ejkvT9PjgK;Hp-reD9Q?wfi8htP}+Q<^AwTxPal3Qmy#e0qxuaB%v@gkOfL@yf&A~1cgo-|^>QR!KoU5cs7rgVzeGkL1b^)A-wG0^6ZrncS)Q@!fY*xzMNwF#r@Duv9QznOii%hYPY-uOlxq(g#Rk5F_*EVqx0zHr(ZSz~U{_ok-<{T!RG_Swd$>F**Ssp+`|QP;YvHND4qn2b37#ZRL44W}h6^J{>AkZ;(uQa0VJ1?Aps-zQ{IRl58segeLZk*SSOq>RNR!RvNd4<ww2UE)KmEgB^Rcs?Y=wW)s7Pm50}w%l%!^5pSev7UxXvWw3ZbOP^mzNi)8QSiC5nC4AM<uBQE2c$)lYL|d%a8_9%sBR@uHM5QjOtH)Wd*+I%xF-n>AjB5aNCIL^)Iq{5Au^zp66l>xt<Q!K$S-GI(p%cf7m|%EDr?+iLr@mSrjI~Bf9R#QMqtZNp68(;ti9>c&AxuSI5HaTj(g34GKoYKJO!ZX(G`+Rnz_OtGsnqElW+{$)RS3TzXJ*Y@i%iwi$7lIc8v+`m>m{62q0{=94Ca4(%E7Ahw8RmSfO1T!0IO<hW<k6kAH(`@_n<;KKn)&{&cTZ&BuO1*Kds5huNthbSLR1=Otj2_MM%Y)oKt7eZ(=a$K4s&{TX5502L_XLx1o<k~u>&>62y+GQ<4p>F*BXvkEsOz(7nz0HGt!e|#In%=8+>WGk{rAAU*NG^n_?(|VFw9AdP)E1G~TU*D_IBwC1_M(tl9d7cz|_WU~#kW}YxWj8z|9F-JkM5dsS(<2ehK4s*JGDc%8Xak?eR|XX1#SO8km-U*YE4+P1*wjh}jf#b+tUTluYy~6bxJ8<}8pFP_6a-<CwZd#|6<g7b`g7KJYAxH4sL;J>7_}@GC{H%qZ@+>a>H+FB8K#btUlkS|-Q_yPn#LMgcmL;V?Fz;#nf0!NslwwmW~8m4fZPt5Fo1ds2!Btvji#z_ZFADg2`p$?mD5;J-=G+v3yDFvWyQ$CX!AZDr5w=~d=E%1R*3N%Z3)lJEh&IzkaRJ^g_Jm`A(Bwppp(BDN0fc|!&~(%wV!KaVojiSSmNau>I%D&Bt<Z;MoWo#wC^E>%U0W@GIC}^@upmq>k$v6qCjS!{EmfFzjh6KtjQ!7Z3Su#765|{3W?`^xP`eepn&@HrapXhaY43LG9;Ocx<a4!Px+Dd8)ubICOO%6ELOh&raGIUh;CAi(E9V5&<@Sg3KKqkNW%yaB;a$nCzWYmx3+W`_CkXMREsAcYoVv?JUoJEVdD}R=LH2fXW^KhyPZ!Y!wHuGiCM>~?0UkVR#2?A?j4E2Xzb7fxi-9#lwiZfSer6ySTdj`db*blDz*BFOkz#r#biH8gJlg9B!VcJg4%Vl_8CmwjFaF+bh*bQ`S&+TkS=p!(GSg#<`^LcaX|Iw1HloV-f&s#<TgBs3KgHuj85DWj>^V3q$)kKWwUN7XH`_l%+fH^ZL3ap13~9R5W2)4MGx?GO|p9Joj^>AMa~}S&SGmjfWW^r1FU&ea}J6}xl9i@t?T;$J{43)&0i`T5CYtOGt*xKgr(%sA%yC!uh6=}$-?-wzz*QZmu}ICulEP8DSxyH&tp5x=E2Bsl#{YHR4uSA`{n-R|G1+ZkrOO@+$Hzgqb=FgdX~T2drKfi6<F)_S+QPDsOy96&X6oVgLikiW?zKN82u3jNq$5=+><Uk<o6sk6!YT_2H|CH08<ysq2Qkfd6t#CB7qendw9RM5ji1!0pLO2-naM^H+zrk&2#wC5oj2fZZnaEBYd(a76qQV8_OXZZLSkDb1zhZwPja)kZl{yfiHmDeqI>@Hi~=Y6AMRjwlE3clo*7Shq1X<*Y$>uaP-v(IHE@w{coj`_?wl$Cb5)@y4)8WRP*1+&nOPn2|6WJ{_g=I9KGf$1P&lotwThld5cYKwrM!Ph9!VZze1#<zV`m|bv=}YN7ZaHnK-=unH!7taI<Wj(2v$IM`x%SmSionU5faMOz=8MyH)}GwQOLgyqGBpfai<J`!H$jS5ABoK_m9lpQ7tR!i>QaxyO5t;OFOTFV&fW{@M<2ptYNtE*lYIS{<t?ESH%d;;+3@<A3S54hasA%~Rgp*HSs4*YxqKqZo};7?v2fRF3*#fTp~C>wPx;LgR>qZqIwvl2qN3tBE*eu#@WXA-%HehFyf|i^;G-NT_z{C?pbO;!3N1#Z@+urQnxtBU@*Kmr%r9E(dteJ+)lM)l@;QA@bt#!W7xXb}`See}JeS7mWqp?Px?@uT$br+;hb=9XN8`0uMhkVVg;d@X&jiBbtSBoghNFN<zKv1rj2=;gi%W*JLU63{GKw`py^^+!#HZQx;{)0f0n#P4UwjHw2eBQ%XqR&18hv&`3<EE7mh(_pAq@l<gV(RPNpHrZq8eUAU<pDBkYaoTY1NwP&b%cqgG2&fXii7m(XgIQE$p9?KK+Njb(=!NF8|jc!6yg@zy+b;Q&Wl;o6sOe8ClWLp{32jl6fmBT?E0>F^Z95qUt%`KDb%YK|7F=EdQNLic5{6E1l6MI4j1Yg2=eMS83(Lb>wDA(R|cOAFtdK&Cv=_=CoFR{<(o47=^lc1MspX1L<R>RHn62mmjZhY9Qu%!oHdZd@0`(-1%VnBQSjI&?0ykK1_FA3gFeA0r$3pxp*!oRHJe$K>G7mS!Y7{n0Op&#|EBW4Vj7J*nBBK?9%*JokvBFq%}$AzO+AD7rk8gx?Kv8&=}PwWMoNY@fk$=oTQLEFg+LVKUsbh1n_oz3rDAG{4E9JD5j5}O<l>g<hrhcdi}OHNxaq}JjL(VCTlO0%riS3k<FSF9-j9{5}WS!@roi7VvX9<o?AFOYfzPRMnM21bT96f;k8v_A^Blp6(YPx`60skREd%&W=kKgQhl+oyAbUg53jonYd9SSI1%JR*xH%b*Y}JSf(6!^}hMASX1zJhlzIG}+&mH!DGFDAesNu{&V3sY<D;z5H4}aRnysz)X=jLW$5U?g`sJgmw@=B3{JHt#WAecH_1+k!Wx6v`yBXA}KJ@YhDavGJ&0FZ!?1=g^Hv8Rn*-zTA8woIPhuplWTMiQCSd<l-sQxP)Goj{zyM%>Y953N!u_?3(`hAl|)pNSn-0pV3XA;+vl83j60*7=j8!`0PGYzBw1>d=RMXG%8Rtm@q;!5>mQD01MVEt8n!sk5E9!fDL*}1di(;R6F+hhSXZIZn|+4s&gFo|uiTN5N`c0v{`%>g<@vl-EhuC|>IvHL|8w-xUKVEwc#n7~842bViDbH05z9k6+oi;ra(vI8gPF&VMRJEU9;|^wChgxMa!OF)<zz@YO7??r4h0-C0wMo9-kZ4pWH3GmtE!<!Cbzi{5DoEjn6X!XO4jDHDF!2MreY0-Sx_6yoLvDQU7yLM6cglTCey#>7M;=HSK<f@L_Dk_W7+%{3Y$O&X9fgx!V3<)EKxHm*s1iC5XZSs<Z;Wad7;aK_HM0&pY3KDSe;-&i*Cwhw+?4k!&dE4+p4J}ri4b?X*!mbaY*u}ywmH(E8iz{J&BF^#w>4cmiq20+pR))=ary^lH)Vz+6P1mJdfZ>jS4WIevYpJuNoeRKTgZW!(X%}nd+OE$_oj|=^Dh`{^u$)Zp<TxT<B)hBITa>n_V#H(csEk8({bLxb;kFkR#P0tc*sHma4k(4*7x8F;dg8Nt-$wghl$Aj<m7NsQKKreUJ6%C0=Kv6obH5S)}A#Iij~G8JN9t7#?q7-q@o?Ol`Dq(DNt5TFpa2Pio<Qr70$ZAZp{4U^I)T*L9dt^4$+?Xx4Z=^gCe;`zjmZ=rAf>WpMR<8!F-Q6Y-f32~z!Du<#SCAZz82;H8Fw@%VaTNVk6~`=-GL2~JF+Qyrw&bSQ+$W~ttJBve@RDd19v=mX#0XH`<=5qoRnsX-fNTEDaycLU>FlT)@)n-!IU?#WZr4%u@nPnStKqUJ!T@p-8OR7z~EUC^lQVX`@VIF8R1zKJ5OFtinQ^_zXTB7J`0<xHot$XA+rJi6sj)oyiOPQrY@DV(Fi9-kbld(3GOs3UySD5^YvGZGwd0x)z%R?*q%#42xS(=rVN^W(FTa9R>(lODlj7@g}P(&2)E%s_zF{!@DSM@21Eh5+tI#k(Y>nA2ISKa2`R&@{gvRJ*R7T!|3rlNf~^yjpbl8I8RP)!4wDNejXr4L8jdwje!TCV;4jk8FQJ$Wtp|dq&w(SN7B~V(FMCxmiJ24}C#C0k{1ZO)e0k-KZHCDky{P%aBNFG6S)l{(GJ~&GwRZ3r?-2EY?qjp-9eYiUaSJsV{2RmEiVSR9)D^P533o?j|l$f%A^u?qyH=|C0Yk-TY($FPsWCE%LP@Kyr#=Bj`<{6mH_#p_up<48}nY$F}A0?UXbHW-Vl$X$Z|RUELnZt+~`z>Joc7MS$)HT3OH0Mt_E*$AUj($D!$aYhaaP!=b$4dd=rbO>N5&{EhY!GKKgcvxQ#V*1GRymL@GTGGPAPB;lKd;-xwbB~0s1p^&qU8fQFqwRkrTuQ8HF>%^Ckb|1$-N!>ZiUP`;?Ch@QH2%=GsY5%KHzz^F6$Ix+fuO^@XZ?4+0R-B{&f>N$pA*zfMM7~5z#LlNT5^}Vczki58TzB11e<&c}<4Llv+8Gw8FxG1VRwq?ey9eZtpfzV08IYmNXkF;s@K}K_p$O5&LE5~GW<EEFZY=afGR%bPIw51sRRJFiV&fl(e=W9joNE_v%VJ5&ZD>~CO5TlLMT2D1AE}4D{bZ@Aa`Oe>adG1w!d-r>1my@@i?PzDYBbRd&AHIwH$fmoGBD*CYY^d@gL3%eO~1)mn>M*v8KSQ_ORn8;$^}<2D4{eOLcSw4zSIaBn1Ij8{4LZtTJXjrwv@CHN|SEOnQp8_$Pto=I7Ku4BTDKmteE<eoHRnJu944H0FZIJ!j5D^Mun!BI*^cea1zDvB$w5<3YQ9{=4(n>*>;k&jUn0(AW<AV?lBlg7Tp97)>9%jz!F!imkTuj#p#-qNxY1~oQ-NVEMWc&_x8sE$5Z8ZOKv~F#um!4H+e&(>wJugYZyctX&;rxajP=$M!u#A<Z>roAf$Xx&9S6@=fG~VH&6)9e1PpX%#7zRD0t1^+g}k`u;545P>*8iMpKs7c%Doby4@Pml|0kAn3H#zW@lQ$lVT|HE+l*~FX1Quy^?^}wf^#ki@8&BqgW5hzb!7Jr;rLaR=O%gc*=vQp|`HjGQa04@^a@p$)Oo_$q;z?yW8unWgxv#Dj~pIso85S;q-&>fFUB*fcIgX$*he>#qADa1f8=7I#}oIV-Hg7vl7YT5h{#g?UzJIEp4w|=F<Su>pv%Q07O|sZOqpa_v69=dX&%$K!*5?U&vu$5@jW@>rOlj*CalKCMRF70uw9GeWXgna`!^|yaYFFx$Uuytghy%h=6196vR7(xn@ko1(o>89xPm+vGXiA<2O(tw*Xe5aFghP=tmD3lrenI;&SES{ds7+)pQDu*Z@N4RmKl?Kei0CXr_RiT4p~KW1%+92x5PwE8p9dvdTclR2Mp5gR1y8Nx~k?2*P9|<9QY7dXLW29#F!Fm0rmZC%-n}!i6maDQ|~}0&!Oq=ID&6^J`<uG$X|m1gWw#>cGjO5Z3HLp+PdAV__bodYN6BB+t!Zz5+UxJ<{f$Ez!iCDW1<>!iu99J?(k!iX)m<lgYAg;d2S~DuiGQvptw}x_m6(InoRritaRM2gAM&17er>K+L$FiQUn)TDn5W-~IWPU@oWNQd3Q_qTg&HWdg0>;>X2N?dK2&1Wco{^ZiIZv8Z8waRoF$Ubchmxz=gS)QOw%C|Y<6AmH>0P12tk$5GAq$&SO@C@Qr!u}#*lh3iE`f%-M}@5f9CjWgy(Vt5`y_fz|`(xm|#u#%<{mx!7&4=isA`o==Mb1s%ITdB0+Qcybftm*-L>Ls#T4GI9%1rKfu(2<Zzh;zDoP?tag-6+ij7jtwj_njoTZE*V%)TxTf!7O5!9_%91=o^*5lJG$KET?L&7KF*mv$xr->Ff8Bxr&w6VS^Ckwng5ex)FpUzSyd+M+b3?tAda(hB<WvW?}ju+U<Qh{lDpn)Q!Q7g5D#X>nXsF*t>O>Ev58<H-KGCf!%8yDjO|gHV{VY926n(K|H_23$zPwV=(Z-2SJ<!S=qwkv`md5?_{Y_q_BO7h}?Ku4to;n9<jsVfFAb&`0%xCIRpnIF%|*iyI5weaw69BLYjs0x?6z1lwAiivk3hk;sT<bPSk9~Mr>IEGO8NuM4wBxEC#<e(5)PV@!Ad##S?e{b(P!cS&?Bt2I-GvhO*q<Y6}#TJVw?mRw~awdmq7GH#e^R5VBgdjD9TMfzSc+Lh612IpB8t{rc$TXW8W14BGAUPdI8uNrd9d6v}(Ow9RA;1FyH9fs_?cyG92>8LxJ~zebb2R9g`c`1|EUmZ!n_WtG(i<dfI38|+iZi;U#f(Z&Y8Q{)g)VUL{s`0sI4|FODScZsIeL>pwy9eR~`$g{@=#j(v*gn7-pSmw%t45O3Q!GNqhxTbRQ%aC6BBQ`RFMcOY{q}3o&8>c$@8BMOnOu}jHKJ1pMp8?3~?CYXPES+VoXPLSNb`E@3^ujC;;O<@$j~JwImOmsjk79+*yn~(+b&dFJ&Z=4oujT{`qffAmCjmeO%y>3>07v(J=#a<U->tPhIP3-yNT7L`tDO3M^6p-rVis#vIS!~4zehHAC66d&G)f2rzr99qcpJyw5OY#7CXRt^{T;RMf7;Js1@m_bBRN+dKdzJE2tp+g*UyZ;eDX5jDe*^E6wGoWq${z!@Lq%9?bn{1A$ax5#x6ahr~m-fCzTBXH9~RaxYK>Xo)>P63ZJtC7p>!&swIYbz;jwun|l`33ZKl;#Z7Y!=MlNG)UyLt)yfe|_{Qu7?{{<}zsE($tv6?}vxv!iVpJu~&vU{+70vp{<LZra_Yk4dH~<Yr060gZ!o$}NH2r-)n7Z8z_DKL|+2TcGTCnXbbrn;X`xp*LUO?PPQ(-A)QS?kEb9WPZx4F6;8io$h|G3=}4(4GpY4A?EZE~JRF7c5QYdurFKd+RSf_2u9(&3|bf}2RoTicBD-tjyn@Md~i_LdNXdns9_+^uFR{wf65i5-(LWA(qJioUb;bR_8S3;MWa&^aQH6W54fYHDSApYQ<3zd1nL{3(|+gsi{f+Bjq);ugOpzWtJLBZ-+KHE}DUU%VBo;@F6U(GW9`=e40Z-*R<VCC64O54uowX11HJfS92Jd+SB;6fJEySyw0zFPF1OeE~%P&L3B>TklQmPeLrqpYybd4PJX~bcj_Uw1{LH0-(P@;P|BkwR}syMD(%-zC<Fr!2m&rms*l02Ps#@9$8DOK+1V%avAn8D;dbdO{RfnADJ^SlWQbFG-BY_rz_k~SQITxA)R3CJQtA8<!r}WS4y1>r7!Fp2u8*GH6{qt<p+&H7qC72l?TYD;!~32y@EXQF<WZ>_}5mFe^K-2Hl1;Y)8n3(S)Lpvyl-t@pLl_;^Z<OKMl@Jo4d=R=V6~W>_odnA_YCHIVMd<GNTy?=PFxw66Pi}>m2O%|LvM^Zsi^b-8+&>LR6q)qn>C=Zp^z;H#uS7;TI@y4hosy~!BAuqIq1yc+x5hr9HK(=LH;IEaeN>7v7bS|9|Ace+@zN2uZTa-wor!=UW&IRti;o!mFR{YB_?n4f<c8U2v12CHz7Q4^}0X^_c>K+Xy`I(M<P7%&Vk!!&MOS;y}0>g;R|%a0@onHkz#5A`;qb~y_rJDm_t%hN2zeiXG#jEk%6I*GA*}?Mt;Pn*oaZO+6K^6C}esj*r5AMD848dH%8?Fkl7vP2uJHZ-h<9S`vR;?xlZn0Vx%+cGg-$CUhS5M-U$b#!truWa1c}ZmqYsTM%6(9t*AO9wWKVT1fbm|-z)Y$VFC(2utEN=(+IX^fN)hW(3y5NQYy7|PuDXj>`e+X^i=8F^`d~4Dn0}dZe=a>g2UOV;peDRqck550mIa8TX+=tbHqONwVnbyOVwU`+PY!S*Av2(B@K}3uehM9>^}l7pa3Xs8ZLXi8kr0j!?%(_r%nm&)2`X?;DG~sfFS^oL^`_JVz2%uYKo^CjmPK-*SU&LBe{;kgc+MzdwDeH?R4GJcQZP4Xg>XuTIg(}AP#@1y(-MPL%DhkG-KD^jfmwA68=8ff#51CrZaFogUsouP>@z(-%-4|<tLp!U-wG$t0Mlcx&hVuE>~O&TGX}Ob;FBF2pllPHI_k0q-p1Jrk+1gfl*0Fq2^mu2c~u9fk~<V3nyJ@3oKS2$K8S|Pf!+O5Vs5>Cz($Wb!65BRXR<%jBB9U7X<+79PQEqCXumN={|j*8a3D9YD%>@I$kbkkz_0A8&4+6)M=<wFWp5dz;2`jf3x+ZI7wPb)gmc2h+#PgU)(eUp`0^sKscp&BBY@}Gdnw*oWxCB<C2^i@Y8KmmmG&81ip|@1Y9Q$2xDjsD5a+Va?VdcQF8$c6tNTfKbwFVnp#egmgSSXXCC~j(J6AoXZGW^14BfOPo1;zmY3_bgkRi-yuvZ}CSXEm61B%!PQ$>@tRbsoRMrZb>H}HdAac-;X{J>mge3t^Nh4na`bkR2{CDe=N89$12hzM!pzTs&j%M()6zAuTR~io-b~AWK@OP>Q+J6pOkPr;{$Lw{=A05i7qHA8SC`9BDfiK5f>xv0YDdhq;7>$Fyx9ap-JlX$=i$*$E;dX+V4%P(26t{A1NfUO^efl*1+5qEeDQ)DyyZxpmrb$~2n!Gc-_6sL-T;a7+0P_%&ARr=gL$`ccmjy}~iC0`+Yj1sTKNbcjJ10HSe@>7S?mN#hm;oJoI1Zqyi8*5=JLDaPvw|fM8;hX!A#U%EFS2vtNNJhKw|g>tOJmt`=yh<iQ2iDY%};PM?u8IFT#=IIHA)`((B5ef-?4G5Aa@zJZ4*-(dQ~S~vXYfuys5#yEU?&?7NwO}Z6>ntQc}}dkndu?76(?1nECdt1x2Cz1B&e*DJ{@L&eMWUSX^3{9tc;3;xIC`U;Ti4V2^)TA7JNxLiUfQKd%On%lWn$sfLz}ol7yZVdIW_vkbD2HX=$F>u$Sze6t_Y`F<p~&P%U|v7+~A8e)P}pVjb4xb>;A>Cgcaz`!U~5Em!=(3<4umSS|~oKu+^qo9f8+e<QKtFT^tFhZ6*vfY`z<qc{TxWkUm%6Zlv-Pdy3DuD|OnXiJ4V>NBS6k%^z#i_~Dc^a~R8*imG5~)+-z<I$@t%r&m(J%vDmfc~@*t__HL!}@0TQ~~>_1n+R_iq<_#L$+YGWIlCo?Hy?$wbfys7Z(u_oFXNn_%X)uYFlRcb9`6X71s-?#FBZy{vpB<+~ZK|FhVW9Q%Y8_7i0Ug;VUU2q{D{8J37A>}j5OUDN0EAd@c_S+D`3>q})mjFd(hp){dO7D$O_u%?03;e^IzlB$7OW^O;^Kq<a22S+@G7qk%floC(cvZX!N47&cYb9Q<RK8tY{kQ7JwFt`}CY)mj5R|kV|I}bE%&tR?&j)nwShGh{|=kP$P1(eom%Mc_Dm}Qs-R6mM+EA`3bo`7Y8HadP?6{xj>w0vrg&QE~9+1=D(@Rzy#trP!n*<oU)kxv+%hcZ=mN2YE7SkP$zCc_iWT<-|#s*U-BUE1p7A*x}hsad8WLrZ#nse+`Aj=mCp<cWqUIF&;ohwHc#kBXSKj7>o$1gWI3r5hZF0tyn1HB7(~jdduBqOhVUQp8Lml09Iy&a^XTyQ=a4wUcieh$uuUb_qWTd%`AOr7<TI=q{*DhE7dkRQNcy$`T?)s$}e|6%gDMMNvo;9SAf7MgukjetuP|1o9tE67*U#FQ0U;(psp1!XUu`HF(gBk_Cd)G?6K-9qT-6?paN9oQyg>E7MV7Njcm4UH7@2YVcQVhwbnxpbg*R`J#lLFZ_6rhodls-_YbS`Ht}HR4EYqu!<?8?<7yGR2t>%BjwpM%sC8%<B>{Lee=gNt*wg{o~oVJI<D=9=q7`MGs5G8LnG4<G9q<z_M73&w`}qtB{m~KIM{y!1jmMlc!;p5vsxcO)`<~%fo_^%-LTbR%Vl|ZX}_mWLY^M6gM;FKzePS-f=E!tp|Mo4YkcuAk~+O(;wwRHmb;~js!%GGC`idO>U2D8=q$sGEo;y9Y4W(9Te%xmas(n}i(gwVyT0xjO(3ktMP%qv=0_4OQYc%Uvkg^Rhc-lzIt`y3J3@v?s?=kA7q<MD=B1t>*Mt^{I!jWR@uhm<Wu2B0S2HZcl`0~F6`)zI!&=689OP_Ec!M$7DF7HyKpl^^RQlBY(M?K!e%K|37?B=KFWvLMJ?CdZ*tQ%m#O@%oUfAiGyQ55<j@Qmo%nKE!NRd8|ThLAZ%51(`ru47hpZn>4y*cuhwmql%lgvyNwwET8s)$q#Z`$ReR4uzG*D+~oFxJ*`J?g`r{T}ldOT(Z|v%dU7l9TSgzbt=#9{=EF5s_;<C5afkVJKfq)6JOW!b{zuke^;l6SE&ANNJ|rWP==YVo0L4lzNd!v+|XD`-oAG=cDc%mc()_;}>E<wcdRCtxn5xENh9Q4+IiHHyg(-zxLMULKalr9X@%17snP&FwCgH^Q<zmO!koMcfIS_{_b+-yTI>rkdI`>_4D&HJ*I<1)9#Y&RApwxQE4edRmjqEm_pnmsYCpssbrEMr>{D{zc#d$njWL?{7%kyHP*Br$^88ONshLQFZ#RN6mEWKB=ImUhh&*m#^|vH$k<Tzp^g{|IsXGWLDZ72Q~cNx<g_HwCv|$8qMx9P96_%t<RK2H3_GFDkK;IAr;U3On@xxmy<B&ael&qjrx>GsMAIpUEfDla<hjMt<ToNfI6&T37H8zU(o<Mswi$M|xjp7*0uka2pGo%Y7^@$=vw`uU(@AKFTN0MVA@Y4!33hpi6LzIco<xb?lZRnPEW;{th?gj4u~KSB=>iz-dzbN*Kk8di<f!b(Tak}gk;vMo=m|sne_xcoQ~FNn)2II=JT^EUoozB+Mqf{PN<%|uJe6r=Y`Bf4+cw%$7%giaWwHU{vEd+K027&%Ncss)+J0j5Y$Q9P|A@#$rqVPj=(_<S1Cyaepo0r6vI?!qGBg~Zj?r$03@ozVbX`X47a4Szo55``u+V`?a^5DxfDRT6EkK~dCL==wlikb;nhnFf@E~s)4VQw3M#fMXED}Z_Re|9)Gvx5XQ`ysGSYT3x5XTYDhfz$KY$*9bjm#8bs52VB6qaa%BoZ7=mdGs0vmBX3dz(TLl||7c%Z_;ZM3Tt>^YeUW__0dSC=8V$2xOW<5om2|f1$^snQzbGi15&)IPd07(^}TDZ1Z%MJ*_!TXIt*>?X)iEe6_Z9na5?Cr)j#=Jdf+Lt8aI`obi@7?s8YtILkDgZCbZ=c+*$o4PQ^gxZ^O+GPhl<Ief9!-416t%Q~H9+|^sBdD*)TXOHtZ?PZP2_)k!b>4=Ez=`C|N^ES<0{5NNvJ?&;0Yn%6+5gr<jykWBc*nnWFOkbQ~zY!whw}f@-5q%_v9rs*-6Yz~rjCKA6!xmi$Nh9$b38+3z#fJ%8WElIC@2j>7W!lgBNcH*<lIjNuwN0RVZL#8l6_%fnfdv(~(+?<c;4Lh$17q1m{7b=kqu9}9M<c8f{>fFh_5RxoPb6u?L2m0jPou4GS}3O6q|-RPaovV(=3ajAuZh>3c^I*~X0CU;o3YI-cRi;W5ln<giJL&3Qg~>RkYs0X&t}<wrpcc^Uj3pUOeI|wX+e<HMU(AF(Gx;%6g~V*|5zPfbKSVh1*@DrpNi;pLiG4COxv)np50aGQQ(Gm$Vo`k{9R9R`>vZh^-#ZdSnVduvm`^Da3q<w&X<xCuGo&tQc_RX^(Q*SmePNzR9+o>pC~%iv0s{{+Fi-aB>$xJs;2(GaykM1?3!QCIqW7+*3NHLwdVTLTqiP<soB4HRZ!;HVcxlh`S}q;n+#P~G_B0Y8JZ?*PH7lgA!-x)%`_>yS6_WvQ6tM4mtUV}rQTIC<>C)k09RWpOwexLoE*Q*&G^lgjFQRf!FIN<piZ0~JXiTqr)dE#px5tBFG2s#dYa^Dg!xcOB=_KZGsc``bkA;Tj3i?o>`7L*^hV;r@KiE3H;K9B45nd6`To#8WJH6@XiR8|8J1>#ncZPn#;$d)m?TJ3QQ(LU7j?UEC1*H0>~Pk&2ui)nDj;;OvDaL6K1^$ey<Qk<gl+tWUsSDE2k)tyt#~jzPVdEk@%a9D(6{#6RD~RDXODn@sD#e$RC_-qL3@*+{ST4?jQIChkThVs2JWziPq^Y2n<zgsq+(c?D>rYIoUuxVDRo_Ojj_{-d44)ULbMa3lJoA=j_*#FWz@|4z)UqHs&*`Uccb2`VHs9ZGUoY@sJj^$lSQBE7bx^pA4~gus^+6-6;$P-F2|?JJze=x7)IgKkGO(Sj!)%9d2qbXE96AS@lQ^S<5<-ymHqqEQK+2vSG8w#^KNt0HC~KDX&GpBbQH-CuoAsf%hW;J`QN|Y!3Rw`yQ9GkR_-Ep|F#{BSLu!OG>hHEKY8oqWZM%wG4izhNLIw37!hBT;v3(J_|T_BF9K06qI_7!B9T=^pzBXQn`bR0(nO-PEnz<&OC-XfzcBE3h$l7VLRB`#iNw4_`N~lttdg9BVN??AEhK*;tE*97WaOMBg(Hf0o~6`WLs0I9^@WjToi&R3LMldyM51%cvc_k2R`(85$L!g7-7U*H%cz$#rx<*&A_NxM?Q+(j%Phb;P0N_KV4=ai+=e+_F~JDtTfXA&kYov`;*u6%VOYpUw^_=@Mh(e2-^>d6kd2mKhe!#AovxF`nQt6O1T{^oC5(%&ob89$u!Q_+OJvQ>WN0+HP1BitbB8h3JV`7^;rNvsAtm4N5D_A_iw=TS7OMtt9S6R+E!3ziF`LC9kPU0x%-x_`HSF3$4hUp|0EHCXAd$qMh`4fjW-B2me)(t5lJ62K0WBrpg~Xnf6KFZv^R%kI7JtZXNnDpNH|QtOOE!tnQ_RYjP&$?WAIa<WoY^OtXo>V?s_l@l-1B-~WO!VlK?4_|E(H)aLL{haG{gu@#sX0xyWY^-L0?oe%ronGU3I_GX_{nZQA=Ld9iqIn$5Kf}dA0Y1we)YHwg%QVmALXCu~S=!AfE7Snah{!^~FO&4&`OHNz&O1adrKo%sN75GBB`03+o(BKWeP>%fc3SU!5n52hnStciWe=rcoGLuq>_T+f8YR!Strfg`L-?U9K<7AMB$emU)?3)WzNK<*dq$PwYlfS@mXou~d`*em*jNDNs=Ne71w(0loiqtdLB*JfX$q+xklD#SI>~u(A~gl)jQJhH=G}6K$_oZL^&1@KleFm6o<#(JWV?w1V1YmAvK-mt2-xa$Q6?Y{}TggqEG(mvDK}4{1~y>qYVKr`@&G!5FA?Q0Y~ypnyCfug19O0T;A*TDmx}HYi;VtEEz9@z_!kEeya~?k$q)0~D+kyuJ$D_kDxkUtkqURK_{G&NhoVrkuEJtyi6|=WFk!@hXx{*b>jM#U)n(RS60Hdy<5ZlsY<L$@z3BrB5h2?I^FhKTl~IKPi*(16D6>18nE4APNM@QHpPSI7yHA@w;u5UGi;9UaHFfFJ<!M$D&{Tw<!}pzw@&`<YuTNV#1~v*^mE_eqv+A_!r;m@?TFm#TEaG#qPJ%^D(>ey%zh6#WAwKT-KKD<~n}|Mt}?u4~~zFi~x@on3iSWoR?u%i%xr5XW2#dGL7?w#(5x{5FeP17e`cxK!O&U1`1qgVawJFmrFne=`-NP13Ii=NwC1ZTejeZ2sV6>F%2wWP{6|x1{z)naXL0293Y&{N9OuXe0*Ru&H;hRSSgL&gM_Vqqgr+I!rIy537Nu8<flZt^n6?1?#i+p>8MwyiiDwQ(%7?ZPcd<NC?(u=C8JQM6QyFJiuWhJVX>6Bl(40}kW`GM?*B^?Q9ch9(q}o2!bN_5Bs_;BFDXAqv1!)wCnijIDkW@ndihqx@UZ_-hZO&-%68NTagY<^4*JY0b(Ky-3f6@N7RX=+ngI@$b%9labww&6Fv`m@P*_`LgEw0RCy;<ahK;xS2Bz~qXi)Vgo<h^=ZWX<DSH;B8ET$%p>QGJ{5yk!FpNlS3rrr}QoVTd-H5<ZY1OPw)0)sFBBtS?c5{ZOjxhm>=BxDPciO^)E$SeqBG=~&o$RHvE10paG1_%HFkLMs6Vgu0QXaNKgpi_bg0O1u6kHN97K_bULq!On#Qt)$8BlaA_qWE{RN~_iLePcXdpII|nz6AM9qB<<qRRMqxw;H*#`+KT&<wu${PkkmkAppCzI;GGMsSyBKjZB8S2%w$7mAYK?_{3X<wFgYP!~-~$tXwYb3$`obPuD<e>0h`?5br-2cDZX#{_x^snU|^{Jc~n9Cv?gL>qa9)@|u$Q#Q*k(E_9?=e54s%On{qDou{@(^L}uMk;fRVpa+)GKzw)yA!Hc*P^Z?etvPz5UFL`c97y&bST`l$wF7U3_tr^ddxO0DSg{D;Wq*2tQa2Rqvs|mM%vcnFlUycG6KHX2-#PW&wW&D-;W@Xg!<xPU(WX@Dzi-ii*Czdw`_T&DdLh1!*cJ^V0Py_|1#jO^5?*b88~xvii7Ep|4vK~1e6_Jc#|7o9Tng-`j1Y%VL&AM!k?sbigyp{gD269}7a*-J;L9vQzXD=_(m=r48e&?ZT_r;?|DJvkec<%P`|hx(M&4k6>kYMFlsv8H)=tvkN?;RG%vjwPOvTR$PV21%&y*t$RCh8Rz!xR0PAYjU&?1ljKyW3B5$oT27sV!leQgS*7~3*e0Y--~S@I2sFroKO6h&)i-L9ZYl+K)#Q1R-BazlIo-9Jhl`Ym@lRYh@$|9h&{x$!0I8XT%pZ-!xASi<t^pCXT8BWQ39U#r*t_5Uo_y~}p0{dXuKU4=J+iP#m0Hzg`Dg23bfiQQnW3kOyYzXm#N&Ng|1tC`;w`8Ct}V?qAYOe&{WON(4!fKjmm<g@)XP`MG89U^$MvRkFKLJI*Iwtr&18@8cw-?Up@m$yn5M1+l7A&HC;<|T*}@^36D15;AK)8}aGBS~`ZRm{wg&5|^LaV{JalKM>XgCDw$T1f7iu8cpIbH<RkQAg#fZNY5>;0T2+$1EoinQwQ?Q|YT}A$~4&^Q!>CX2Cj<{XBLZSC5eo^ai-j`)<5oMqc5Vi{r!8J`9HO)MWxF*hkxr_ZWPJ-f_Zo|9Z0gY8m>$Pobl%3QrG;dreyrf+x#5@ZrmdlS{#$rjdpWF}-$L?9A6&oRUm7C!Pkwo(M#S<K4r7dVql^ju&nd)*~I5VXZ<4HsgJeOoa0oDg}`F>De$sAuDUr!B>J4^FmPjh4N>EJRCCgo8u0Um5o5(V~Z-qlaUh<H9{CANv8JuQnkd8t3zQkyAoJ9AtWc9;TjH9{Y8M1eaZpwxf?U*6Q55D$~qjXL6&+t8<)lFoljMPxmP}}-#?MWZ8S3(YN=K2YgT_J$`<0lv<-p(z0&|gQKV71VEL5J)G)?~U4eC!RWprJY0J-&XK721uT*0)K%asm)a?r$({qu%LvZyow)2p6;#=hFs(bNXsZcy=-}N7RqMi&tym2Fxb9?%goH@g*S4HG{W|$uPHmTx<vgNTDUXaaBU*s8XQByGYl--UNFxr0^$l~s&aOu4}F?YZ=D1E83ncFKCLko7!j+P+r?eb(>G|31I(651&QP;&^*!S5`ax^=j($32Sx@s~}z2#-&nhSZ%dBAipgnoF<E2j#PZh!}s>WZdvU`IJ=Ew9DBYX*;PIrPKL_8?x%dMSlr9Uo_YJ}us&3S)E#DFG-^o+9NK*nMzH3Tfm#BggSN0e|!^&9pVnN`jRSBa`1b2m)!C4fmb}5d#T5YoIMXfDd>JsBh5`OHo^O1L4J;xk+7lQYgi33<7c|Mg$iPkt!&{aNOCJC6#eZz5D*V0SKACg8q~de-L4>m9~oPPGFoi1&enU^Q3UV$JY}}PAkns%PgIF^|EBi#OY<>8*E}^6ufq8AFafiAdQh%qsO|}zPuC3(4gp4vF!;OE~gZE2bT1clcc1;rsfw7k|6_T##~LujaG-a6@rwRAbxC**grBl5|>bCFxD|wDsLk(lcpfZ3DOgODXfqZD@=MA4j?W?rz3Xv1FUyMhWW)#<Kb2e=Kizr!Qwi_>YsIXt|vyAPX&<x8LW5hFR%uxzNz4r0Zr99u(Cra<aU9=9Two=Sgq0K<Pg#^$hf&hXl6L?8PsjFCo;jr%ny`sL|i;9yT2wsJz~fQ&WX5oTOPScoiRBsS^v&c;y7Y**%Fg<5-&Lth(t47KN>x}SI;JHa;d*L|H+y`S{Q2^OVA-uIUDsBDNn2x=`fVHT2s{6*$hr<qu1Y#g42g_nN?VjFIZM<XF#PJ;4D9-OgZ@*ryR)|zde|63Dt0(WddYHC<B@{dh0`T79Z5oiL4=E5Ymwa&6<kkU4U48a6xm*`D#}iw=T9m%tkopz7f-Hh-FKv`M<|DHUY37rJ9jmpW$1Y8{c=>n;$Hx`v3PVEmdX|^a2e9ZHGoiAo!w{1K<UuSOx)`{nPxuq}{u?Pd38|47RQL=iaIAh?qU$WdlsXZQ2t8J-ii&h6=hdy@4Fe&WXKdcF8gQa&_JvKy<uP;9MlOgsX`WwT2PSgtkfpQd%IsFNoama<X|R{4Dad;&I+!KUK`i*D{ad_KzIzvlDrmxBr?Pr<=V?szt9uGpbMEysgy3ipS|9@^+*I<kqaE#nq?$L=9g%-)84yAb2WeBMsTLmJ$fd(+?tyjMx;SD4T{+35NM=-2kyhb&$^XEa->Ie=$7_{Wdkcqd~^Y9I55}IZ|#U5GP%{w(&Wr0*;9he-W*4g~H6ql2EG3WJ#))+vPReIBc-rH#5rv+@RKU@r4!#;6JIzSvoZnzEQZQIxWQkK?uAEyCN3`CDOq~UOLwNeJ#!kQQ6^pN=Fsjob+M-&w@<=+6J$%8}On6rjb>aZv*Vr{U-KsC=T=pCLcoAznlT^i<L`K>~_r|ZbHDSe3(>pG*16U0e2DFD-R;affF1pnez?$;Bl4g3QQIek?TvT3{RZESP|2FK*$3arT`FA!7j7;MpG-2D9-XMg-|gLk9X7;J0|4J`#*!m#i{^#PYCox6u*fO8cqGv)?yaT1eDdS8(q%qEJN}T1a}4pJ7?c~2_k+RP`}S0=6gC7!se68jAw$rOI{5{dXLGmec@=8g&;FT)ukPYDs}v(vuY~pyu4d#&SxZUXf(=qQ7jT-|EA3#BKNzNf&!ZP*GF65=uVhQpNvK+hAq@UKV$rE){WShEytWg*u`1WP3QMyji-r|1BOuNjwFyaT3&uS)BFFgQzfM+ZsUrvhWJF}u&tbCggnH%&G~AbH_h<;a|F2gBoahB2v0KvxV$HHZpz`cSU-TKOf8H*!c-6GA!-S8inl*b<U_@88N_1MA2`@s$s}qN7A*mkp?1P#uyhyzfKs%}W|0_N`eF534#yH306FqLaEZJzc2-chEQA^}!{)q(2^N`S^vNY^BNsTdL<3sWsV1=#ZM;K$fHD~*VhMe^{G<<icM5?=z<-F==s>y>f%QM=^(ZPp*t=+)o2Td-I)u&-I#y%`N98@_98iO)YA;Hen$4s7paQvc_Q7ac@j@VmF*Pr6N(Wy7IR??hv-bu%6}$kG-;v#f?-EINowFpQwP~L6d@yCW;sSvWp_Xei;hX!_W^D3E2>WtUxQ{&Rie#Xf9UJdcV5UEymU(pQ(KKyRcnmfS6Iz|(&EI%tij&ao&Yh>7X_QqUEdjyDM!48TNtwi}mMG~0QG*G#AD~C)@uScs7-&i@Fiw`LMHTV_Z7X0zG8K_$xtR$b9z>3K4p<*zoAY!)m82J(D=gNy$*+R0e2R~Zc>0rf8i%gM6@MCUo0~&>B+0koJ6Lc)nke-Ombve-DkQ-EVoBaPVg|fu%_7giwRqZ4$a6yL7i)Yqo{!i`rvZ-hFSWvxVK~wJCpD>5Fio1a*R8#P!;Cq837KB|-dE;w03d64upzl>uEc!+x`$RI{=={iMekz04n3szh-`TYPlJ=|OptQil1)3u18qPMGt`YoBrtqeAvr@QjGv6B<iitUmVE;0CRlBgLmrK!4Plr3azLn7?IdXrD^T=Ifg?Q&f2_$j;<1=uf(_2~@&!XZP0AzS+GK&1c~ED&E$RHU8^({EQae-xKTf(ztSmnd5%M=O{mm7xh6G@3$Q}ZT4p7i965R5J5vP6_@*w0>3S+jNa_R7?UyQfX6R^HovAk%dE1TjcC^4a@Luq~Ys@TLZFiuTf*R9s+Yc$lhY76`?Jc21L&K>#>1R$i+RbUo9)kcu1`2>io@yFLVPhJ_N5_7rLaO)+dNwKP!lmX?XyRRV$B*+Wo_Y~8(6WT0TOO*Wi>0e1Ld=HbsjBfCzs!5Wu9_<vb0S79vi%wG#(vWGjuVMDDv0PyOZj%GWo<`a}RYyUHEl+8hzYIr^n2`sb5pU40M@l5%aPDaZ`i(rxl>D`IQ%vJ!MAnUgGtQ92Hy%N!?m)o$0vKw|55QmWvH?kumYn0Ra|~tK=_6_S53j6p+8k#eptpBk<ZR8*oz(Ee>Vd_43xrX12TH}|V#ykRy<YjnFXp@QvS;A;GA`8Sil3u<Mvcdn!KsI%{^I0s`8Hpsw6Nu9_}b4ECdnoMg87C?^v6{}S26%bivNIULeYU#c*Y1sBaErfQNFZ<q^b<QE*R}cdl;IeEFmfiGh>!^Jg~f)i7^vU0M6g&rAx>S8T90(amt>;A`Uhbr1?4;#kVPwZ)1fp=?Vr4fpu6LU3+7SkdhVzd3jzU=)VI25ze5;w#(WeAN8%1mvDpPQmFhZdExtvO(IW?D0!{cHkJJEgcWW7!-*!#mldJk(OR6eRC%;se}6{1G;<c0j)8#`W`Gari0f|{R62qc8YCqB?GsQ~I%b~KI30-|mp0MBV>)^*B+rrh=`6a8N>;M=#Ll<>5aCj5`(``RjW4t0YqoA)NwpYU$gdOBmqKSweWz2)$N0ahop-HN<VxY#p_X8@3hBjigS2x^lO!;muf2%p*qMmp5|9Sr9OE8KPRS#OrR$Wu-<6<na?MUJws#L=TZ<E7g1b5n)+0;iHl_SZR_ZwL^5828PpU{u7J10&B<v>%9=_TU7Nm)fBkMVR!{I5b+>QL*B>G2raoZ*ZetwDN_tYCP{x&PsRpf>+F9XIOEt}Vu1bc#>NX~7X`zD$*nKo@nOeGjZ7Vy&hWO!`0`l7lSQ6NSkw!8(z2@~g>IcW$~njBalOw8mMXli)}=n5y1)&(KO)2JuJ>_&ow)VFiiy-?>$VKImCy|WXaEMik$e%vUM3?Q83xkQKY1b82@^5O%%mVraF27A3XMJ}G`4KeCi+q;s^Kyyh9LExYOo-@d`iv4A=l<G?>hoCWa=q3p4l7rQdlc1n3!~L9GF&B~eJW&>sHhIH&c(hl1`{;_k0QbjqM+gIwjhN8`tzjEBYAzE2Ks~l{$~^Pt5!4fP!>;Cc_tY#F!vPk^X^2}6T?HpM`D^rjo@tTYsRq<WOC{W$1y*;wzlS@#sC_GWZaT6#EOXD`e=?ul+k!%$`&<~)@86-zb++PDAZ@<Z{`gb`pUTWc+;%MAdprhC63otfy&Q7pn$zBL_~S<X7UJ@L?0!=Jk|T0|5M}(?PB0+Wn@zOWSW&EA#1lPi5cLrbCY6&s=B4?1w&iX$>B8H*VZ&e`<?pi!6LG{yKaRT}=ZScUJ@F?2G4?f0a9R>?C-4nk^&GUoWM>;Tn@2Y?!1DasV4*;#L)Re-fH#9ZMB*ZW#-P@(jMAA+5;~C<BUL?9SM82N!WF-*;N`5?29-cM!>*<BTSc;NT2St~JYqPx!Pj?qJtruT4Vr0WEmpsEAp||8-ZZTp!2{LP1P;DGgLt;5#tFf!hp%`cs8u=5xU4_=V#YHDuCXIY6y9y3{e&0z=c)`6>7J<^OQmKWfW;t~(~xhwW((XW0y-J1WZgodvrqOLh~+4KngAx&rk%_TT_#7&2PbDr1U@7oP<n#VM!u>e%5-4dY3@h~-)h`qRr++$^nv|W^%vcP2k9Git)AqR(a$&v0!NDt@qy@=a4HyD&C|&VLKpNc=&3$|R{M9j*8oe^G6=hn6zmE7+&C<t>PEgaY!|>~M3-tud5x#PKM=<lDx)e#)aDxvMOd`pevTV~zXY^;4_+n@DNpK@L9kX60NOsNE8X|9UQ0>I0&{lcm=sr5Qck^-gRZq?^O$!kKNiUqXm?mlxKwN_GLeZpg)g<vLvNJEa_Wy4H&`!!HW#nmDh!gx-Pd9Ft;nFz6y|*+*A5zs#s$zl*X&%ncf+n)Q&px%%IpnGYLHdVx!I|R)F*e6VnM?}yb{mZAd7V22MyOlEth(Bw+MRusC>>flW%_q*EkTYAb6+aIx(G6wo^6Tsu`ZygaE*hvacIZ^54gn-gQPXz|08&sc%4-x^^4sx`(?8MntLWlsUK&GPU<g(Zai#gr~~aRuI^tOq}(!-?cF~AWk_8LQ($du{I-lOS?LSqL|Q3K%|g`kpV2eheB5mgDY{lsDVV)8W$fLU;WGIA@6*daGvqBALzC^<%4p;oXePxxmq3Gl<Zgvo{Q@>5Mq^p+Hw|C5+u8tfp_Xq7ZDj)@!QztQZkdvamSx>wcv_kAyoidZX)Be{wir}Y+E6?7|>|9MXwlQz+<kAR<QvVGa)z#OGf9Fd)BJ=3tlAe1~rpF+debZN_sWRsZ>$pn*S2XcrH=K0Rr=WrBaH}1&agKhwaK`Z#Sd$<O8@t!tUSX$pM|-K9e7IAkIi=3Iiix^c1aG28@0BlGqYuekb5l3Oc4*7;n5i(d(E!7>AD7>Lmh=(;p7}zOE!x9nm19KWD&m!caRTA9DQojg9}gPpionQ_={)X+fzz=vFjuN~M@tZGCh@7^wKT@GM2)!%|_yu!{9^jo?z3+6583&o(f$uJUc!)cXDJCPML>`_kyTr}YwZ%F@pYE9X~|jJlfFi9<v=y(1|RsD#cM@Qb}o8`|ZM!4aolRhaYQ8jvH3>C~5)_GNCCgF~oGl0C{a9ckJQ2K}EP5^&0TvOh+%jzR^^wA--;>7c%zpKgNv{O0}T&fhv1y)QC*vOMG~Pzo`qm(XUVc|fitPcU~r@IaT`teMQgt(m9ao(O6uQT^&6W}09{*%XI-lH~Ko09B-)L#bl0P1jj%iC^+u6h;}m;@l&F!J5trAh*qnC)SgQ-`>WLs%6T#q0{QoE7xj|lakX7FRSdhg1yndc1|9|Y^cXESxq68-ptovRqr2XlEISWeMiP!#F&K-p&~CqJBX!4$DtlP%fjiDjz~i<Z%ZLsJ8an(o&e7?ge;(486rf`0D1?k2sUlAQ0`)Pg~;wHG8P$STGgE$CqtdcHG&pggyEVMdsbm=5Q2PM&(~mE0uS>4=j=}inp*<I44dcwb53MqaL$M?`x*I1$wk|q-)R)0sZxjaG(OTLV1D3U?7;Mz(H6Axb6i-$kX@Mrs|b8~AP<-ZS0FO$z@G7A(&u~f|FJm1-26z_+m9la2Q$x4-qr7hJY1c1KvR<Hkv8-)4{us1;iv;^Gp7j#HEF{VN$2AlN2q?H8A`G1yhPP%#OfvC@<i%sK)#AF!a&#n0YV9D7t|pumlmRrL<(tAbHee@5l?l1k2wXTa*O+bv^D|{>!~0Oo32~FGfgYE*{57ZS8~~CaZX)!)Dy$#9(gwnl=v7WFl5MfI~T@j<H$+*C-42HETAK`=4dS);klWVZ)ln`$k{;RfZGF2wsDa=Sr;GU!DDFVjQo&L4-yahA?Ca``RRkOp*Mh589Y&W$2poe#MPK<(CvaGl*wf|yccY_e+P`W45zBh1-lxrT$9()*JQjqKiS72TM6i(eB+bJ=`*Oe(xCTFkDnrQcs{v!dkCKBn>FOz2D2c2l!J#wJR@o=LSYa5XuDsrGaee@V}-Mz%O9_k^41s+3h?x!$+INHvqrw|B548j9Q@BZ#8|dbVI0+hNHVbXRuxC%ID}wdl{8mgv9cF>xQBBi@k6p9G@WA*HEE1A`sf(*(W5%jz~b6P_rei1e0&kdy9oB-%a|TuS|%h)GgfX{x&+hK*<XaQGfzMNIqT`Fxnp+*y*dGu5FvT?wCsVlH`nJCS+n6_6MNB?jD5*m#~h{8H$lw);KN}J^L{|I5jQmx5biP6nC|7)hr3OSQR7IIMa`g5qXvo+is{#-|Cnj!VD`d0_ugmGyV-sB=17qkRR$p+z=lRaW{=Vpn7o;F@z6f3nFnxga0Y-PD6!H*(!+5Q+be4lrgi56a;a!%D2eV&m1H;;xmJp&pmyHzVrHlyVFHLwE75W5vK0J>aGB!PWC9s0KK*r;QIdER&diy<&4<2s7o27nq@i>{h6Cc4^GW?w@_c30+pie^fXD&Ca_9cf+n8Wl;tCK2T;lv?;6O3%h>^2DOC!zQzeh_vYcv<)`c{qn$7}C}<xlo!or-w$>Q1-Q**}|lNYVi`6W5x;t)!wgu~sa=c`5r>S0)C4V5HBykOsZ61x;AcfTN`m8T@aXszKqlw7jpV7CPE_^4_{P<^7hn;h8uvU4%*%BPMYOoDvupnqEKt(>)$mIAC!mtxDyo<4`}i9E-V^jDAE;HNrwY>yfs0Cd8~qinK(BWDJ4|qlb-+WJ@?A61qA<nb(Zw#s$Y&vYVfd5f}OUx1b#M0KHtz;Ar<9S6+TbCF=+@%3M4KGG+oqX89$2<(Nj9H<<YPd@TGhK{eDQ1ON&L(D)RH9fqkW1z4OG7fj_-yl5j=b}JVSO1f>SD{QNW8%(L^#BrH@`Kw_w65Spi9<n***9gOra0w>TMIZa^qOdj;1GFp5N=IpSy-%zGX(+=;l|`0WF${9L%$SKInh?k~RFKGS<%%+3d&!U+^n5!|81@qY9@hyi9sgmoPZV3e)7}n`+%ce|MaE>YgMs>tFyTt9ZJ`Jh{z0zOYw>ZHI(@!@Q+y@HfqZuE-j}AyR`WJQ%3FfSut6m!&(K%&9TORcUff=&?nMuEEMb&5Plsncf}!qN2mFBpD+;R<t)s63Opf!_5!j7_gLQyON4HN{$mCMVAhV{KQ%<mt52SZL>=&`zxL0^Ps&DAm-@j%p-@s{0yKG4hRRDE?x^TEA2vAUpBPjxhmPx=^;q@SFg1%(i%#CLtpv}(I1>mU^I1AfzgbrLU+BHol!xY49<;rrcRm5LU>|7%@B}KNol9)N4c~S!r%LS*XUZZJX_c^r_uVqXuvg0A>qCZQF)~D92<(vEts}gL3Ea!PfD^uVn0A0>tCADs4?-Ao=c*M5}-SQeenGKn{9B!|)Ve=hshr5@b0nd2Qy3DZi5S9QZYXWK0AQot1o7{+ckAwn_S`x(yDbGkc++Bi+hJmmhjO&;H)CwN!d;^H>dG@E|<rv_lP;I7XIs}bc>|~ezzu+XlW{%V->QZUtv!1}wLU+}25<IF<8F*>d`Lh^ywpM9MclrNH(u*G`NdBdVkNeITM}G$rCV|84Mul${y>a>|==zr3uOQy$5AQgiZlSspIf12G&Q>eW0+->^?slS5R16lh=cB~eoPg5nKcju!dkq#-Lc9ikW@rH3H&W-Cshx9+;wR0#3+)#w#C+(kB%Xqck)z^-*pY!O*(Uu#oEKf!atvY80u`$5X(B-cJ|dK3mvb4@-d4Wb=U1V@aoc>YhN8?7^o;z{Mvy5ZK2;O?Xt8&zpmYDeM+HE=_-Q6NIl7*TQ@I|%R5Fwjvpo7J$57dTK;@xgS1*r8=xwOEnG$sY&vEa+ZTrNf8q+DeqyUAM7`efg9%)AYV?fI3(F=V;imlTVRSaiF`txomvt|NT&|R5&XJIX>Pa@zNBgs4T^+@iEY1>4tvm6BOImBhz?`eKLssL=h#R~J(1`{&II;UA{MvIjVRP4U0Nh-lQwW<8(f8Ix<MyExffoi}3#xPd0M14gP1L**@UX5fDPB)2ag7)h`(|xx?i^5FPT)HrFabc?8{pe8RWt37csj*qG@&A4K3j@$NL(vEm<;TGc1*Z&%ML@FpS8Ux^w_Vy%{0}-Htpw)`<P+phh6gkY86Mc_3tV#%vi`>b{tS%~N{X-yooj6faggI~-er^2Fhk8W;OP`925{`R>+iO)nWGJ-6WJgKp8aTR@xUM^O=b^qF1#k|NtdI=a7p>Am$l#N4ASj_Kmv*LWj8H31Q=nbcN{_{l*ba)C8I2Sl&cAhy8W{(g+tO?LM6BfX8UJ<!+_74VN0~IYpod@sTbwcAkX-{GbY@8gJyIOns~qF2B9{$?B!B+I#b4ILkuDmt3w0{FseXNy~CoV+~qQ;zm!a}>#Xb7$+wnTSW`s_;t`ej(;~5-neT6p_eB8!3eB$?xRe+vm>_HI%iB<~4{P{5&gu9OJkq?JR#()|MPPb!Tk-WTpAkRCfF^KGN4tVPf(PUY5~S5Qv30H7t%{4|5h7E`B0}a*7m8he2RJhLYhJLBe=Y7ldER;84JDiMO_j!^Y7#(5XLfgDo!yDG!`|m>*AOHweEj<x#f+dRB42(ai&&{_xX;~HGdw_+flDkWj3E~U27d@(Rfb&0=>b1<YcFjeCD5M6zCKCP^CtQpdVvA1SUqk!4m>A*=v~~p!7(NoY3CBc{O30M#&(`h8a}V|0-225ZhoEr0ekTi2uI}^fOD{}k2Gr%YFbnHQtN*WpahSZBkNyfO@U;@91Ge~270q$7{X^j@CEpagE&iEn`Vq*hS(C`9QRe<@KUa-758{-aQF>AypmJoQd9MA>N^ue$$JWIn+9^S`j=z3Oyv0KmIqltWe<{3VYT^g^ohA)ik~phKj7Yuc1+ggh}9F1P@$8smAsPKD4{;yAV0?y-+z{r%<8XEz$9YR^IyTlAG7@Zu#{2l%d{J%z1<t*?Y1$D6~YOY3jzWSHa_!eS(6raAtJEMKVR!KM~5*egB-OR%_?{9VJ53+2`9ib<@WJv2mQ0ki&w7AQ>Sagqt_*uix6z^0gFB)X95T_!Y?v<DicL^@J>ERxb>wL#SC{!q^x*Q(~;5A`|3^U86g2NHsExf1Dk_45+01^1gPsS82nmJ1@mwfzEj?_2&wA-P?b-~VG`ykAvo$q0pf7RFN>#5=H$RR2Ig4DlKa4M2n1=~kd6YGIQfGi)w=C8Bzy&X$^y((6s^dmCirOXqqL5jJW!R;0lkV1Ew^U{7p4Cgf~_}@T%s)TSZwb7e2Aj7k03vtIhEWFnmp;D=Sqk(Z6Ch|d-VhYn%CaJ_%&VVK^lAJ&!sw@hxnej)*8jhyUBezutU=0Lio21W_Qm8ZA*AtErWcxdr9Tt!-2Mk7j4S`ta1mHoZwjW5Tl*GL^N})dS;{H3zx`a+0eL{0x-@>!fY}WY|vWP>vscIlznNg09t+?0{r9J-3`|{l!c&)JzR|lF{U_m5L9xPXf8e~?m|+|4@k#R1l-k}=DXP<NGFldsKS~>JK74jJ&gr$ib&d#SGG({0i-Uafg0Gq{nnlEd1qlPlaxZ}iA4rU+w0m6ERV-vo^w)(m$c#G*y^Anm|<vZvJuR*l#-Rh)*9MXM&FUMg6y&hFYG%)s3U>SYO%mSTi|<CsQyUsB0`3+l<#@?JlH;33ow!F2~drdL<?OV(f|ahQH+8=juV<h5n^nhPTm{oaIE4#Tg}QHyK$zn@Fh4f=}u;=^@&-lL}RvsMjWv*0LTCMl_adi_E1NoA6*hy<FAUB#dG<ih6DW;8GPS^E?fm+**beMRLIP9(cpw7O9|jhbXkaU>iG0c?9;m&i(V!GzLKG=_mDA~6Imh@T&gv`cKt-4^I~HMbG{j}K6T>IH=ubwI0W@-*dS#fI4ee_o;oH3jqr1kuZfs3&<Mt1&^eeDIHSTyvT~$V7=bE=0?#T-mBz8p4$eH}5)@+~Goa(ISAqLwQxnKTj@769TTcPyD6Rx<eT>i|OEF1#sAEMOrEDOO`TA~8CXdMKTNbzrSANJC=e-17;rb@z_*8}pyv_y0BgUV#DGA-k{?7P~DbyS1iys^rUO|%9ul5nB>c)RkX+_~)qk{G9u!gw9;+@y0!+~RcVWP7;+Q<iEbNsLkveK~SfJLDl2j7mtSTk$tG+HrYA;UU@P9{b2Q0=BsuR;+?L$T3nYz$2_Z^Mv`np(^VW8!&&Spxv}8HvVdShT;G6)&ECs8b)46vQ{+;;EVK(zosoK+l!7uhFGlCV&b+7c|shtEKu%<@H~?=<=WcgppZH5bOdFlw@yDzd7kzNMZTTFK`{&vL-x-oMp{(aObvd`iIQ98PDoX_8$XofH~v?@1Bsd|C{x&@IBw0!@@~}ZE1zauZ*v*QXC~XgQ8t+P`i%Q5Z30krWG>~n&K#VZLT8?uG-_+ZVfoI698aBop}J!)5i^w<!f4`17NgEW<Yxt6tG`aeBALP&K$T_#;jcB5ap>ty9kFdywCp>AfN<o(DQJJ=5#^>rX!DHYX`)Icxm!s(R<<L8Q}2FW0<weB?_;H=?Km%zWOuMEwC^2>^Zmn-5t4VZ1%J-{W4SvfXgQ1*QTWIKWiT7Dq#hD2>_eoZ?yOzoO7D3^5{XSpSmI-8tCh`9B7&>u)jk{uG9W&94P!15mIIcr@bdVF2}%XwL&Y-&akQaEBz5Sd+z%2W{(?S{1bYC5h4r6QD8kS8ZU~@5DMAHMk5Qb?3j}dCICJ(^eM<A<zUfgs%_TK2Kiq7^Fru_XBTvgB}jCF_qePX3m{J)|1}6zxan``J3gdQP`l&aXJ41&x7n$(N<2)?>cS;w2lbx@z|uU<D@&y;pD*Pw`Ji8jhJ8)##LYHk00FaW0!G<3mPKqqIVIkGF7>8nK_n|748{#o@uFCq+N;U=sG$xc_{wo^<bX_|xq!8o-&$O<DLik@QiAFktZDNrl)|Zj?2T&%)+Zx$0gUJull;1G8HjOJUNicW7|_C-4@h8W!{nZV87%9DF=`zknWqb>sC8BfaioN{^^ps9Et?cE<Mb9Hgph6b+f~az9Mim9iORSlInna1{qibLmT!7N8~-&{GRW)p3L&GB=!_A|&J10dq9OifXgimm=R8j4{H1+@o450LrOkWp+7^f3u|MmO4-KzMDll_n@i7DS){8JkdBPu02A?;u6R>FUgU+&-xZ6V<nZ%JqxCOke{O%C>NrMFgO8+YHz|j?U)P)BNa=aipOyHs0;jLaL1^8kcfjeIH0==$r{l*PBp}|WQpT$7PZ2DqcXsXb)fJ?ErZmj5#24xt|M^V&ae_*~zyZHcESfCF{AUFHn>+=}vwahZqc*WV3G`IXx1#N=cmHDoGYdwc04v4`w{n{Et-5QLt%f6H(?MOzcoYYp%tT@sOf@Sp%>skWz5$Y<oX&ADnMYkt-P^wL=LkRZIsp4mB`3Q6rZ^)e`$uWc7qe2PPshTA06dZ^J+^S<-lFiHryP2|Yv8huqK~}wjL2`3H<dJ4)6SoT_xN9a$1I{A~A@yO>^<HZEnupLvfLH9&BW_R>$z5$D!yp6z(we~i!^)dB+%tuV?8>7d|E-Os@qkIBc-WvM>cMk?qf(dv(eiZY-ic!#Wq~0KUFXbP3m0}uNG}jsFi(GoV0ul;Kyjbq9Qbdj-5W0&-C$%5-1KRJ)aB}XEW<C{s@qM&&#wXIrlbrg1rsP<4Bd6)@=Y$x{~x3cvpuInE^v6HYXAk7;H0kg@GD1)K_50G5dR(Qg`*KhaM7kx`l)wDulck}2cVRu8UF^luqNy(ID6(51n1yizvWAOV-7C?*tnGpRfH9%$PPpvZJ<R`|KtGyUI%D1F5Ca7h{6CQF2}XDxq(AD(}vQmA+hiaJ@UjlR(T?G#B^c|%qX{mRWO*%%UOR(1m?cpE-l2{n>HFs1tK!>_VE^QK&2Gn&3@vJN0HLFAPkpgG<ag5E6~*yE+IkD8oFiHQEg^(=jfZ*4pSDf4Iww=!{;?a=(h31knC`CzPqKloKJXe4YrL}oMO1;=io5R8Lr<YGwV#lrB?IRBf54Ogt*1%`5CbE{k-+alUtrmW~)`k&wO$P7(_w%OAQ_$b^9F)Tz5bF1Q?IWFq?q?Vc%dOi%dgN<&HPx3ev6Q%t%3b%K-RzFJ{{|ms)?odQFKa5ntdnewPF3FdsUy9Lj@6D12Mz%fR$ToKplp(|Bth>W2exWko3-=O?<Ve(&+---e3)(~r3T<R3qgpmJ7^Lqk3u`HE4$2ZfS|4y_Gh3p-JrW<RZ{WJw9m3-%0O8!G_?C$XgShw_A2ui&`CacPPZQ7J<rc-H%6R-&JS4B0aSRnb)jTpzzq5wb1|s)rjn@R7mm%7qG+vHWNtjRS?CjI#UISYBpBi*DU*#5Xp2F36GTsN?$+7=Qd`NCTbVa#FzHYV2TRZ?!)PSYZ$<j)!bSpdHfS7I?)@;%x}~==N~6)ARid3A<a`*_S6(t{ta{_~)hf9vp6eOCU?|EW$aDTQv*ntR&1OQ01L-xO<f9Aye9^=VRVEGUF0i4zQ$*N1R#4<?-=)*&4>m_N3Z#mFIsO{vHxLckcBrZLh{qG%1s5^8`ZVYwab#_g1mZY$j|=frC_`84sMrro>O-uF(dppo?i7(Qdh`jkAnQuHHIi12f8;Q937au2)%IM+^{B(15)j#zjX~#v75>K7N#86cBkJMVq`^Z@F(%jhMX%BkVwfHJGdujKOiA%px*AQ%uB(dw*Gr<aSX#^1d(ScA-6d6W~Y}*bqD4XoX2{XDM|y(I`^Lk3#qWubhNL5$WR}U}i*j;+)f?Oj@>>rl!gQh6P$&Obm5#2<0MzK!p^HzM2a*f+Ze#bJync`cmIPXB1r;Z>a%Tya)9d>UBRLKRu$-8ii@H+^uCanwTT;i3lXe1}AyMtBLLc#;pmm<9$Q?nJGahXK{tG&cHxNkiBLB2zFo(t<>7OAcIMEnUqHawcm%Ab|T(lgc+#qnSk1`jkD?xwFR$Mp^@Xf8*kG{>)SXL!nH+*TDt>J5VjxEB}ck?IN4cC;LibN90AIg?17z`p}b=i>6GEMaQaiVt>C-WYanglND0Rrh<fMK<i@#?(u0_ajl8FS!mwA&>;{s0l!!lUdLa>F(U%g+FfE#|$N}T~cvpxMqB3-w{V0JKS^>ef@`qxsBx@D}L(k}GIJGmlq1-TQqTU5`UYkXbP4PgRuD8HF!P<QT*1#Hw?as>%^4WRqD!U!rEz#CEl#-Ru$HDGtORloX_@gz>DSqje2Sg+*8D<ba1$hv6W5zH&#}HT9&O1Ws0OEuQS0|Y-f+zkU^eFlWvR|~HEWiU=sP+f42?auJESULn_JFwaj*DimU)T4_e0QYYUx_W=yC~FFtVWrD<i*QIgpU&$RA!6nl`#+Q7B5>JWz~R~WQGDtpJhtPRm^&EessnKjg<g{%4G7Acx9Mv*9Tm;{V}g5s<4#ZycVOa*D1-~tdXfKZHu{Tbc!?c$mr9Xi@iMxdxT|iG&8W%+&^m;W-3JiZnLwN*U&_^44r8{wF#Dq`!qt=mb$MGW`(a&&(zJqozn0MPZ#pB^foS-b&uK2!Z1u2hLJe^n{NTWYRd)1ag`_?>)UAv{54P^mH$(N>k1qp{qWVltO>Ga01QMpu?fi)^*R8LCus5E;h8{n;UgLYzsXgYka7Ri<~UaXJjyGmuZ6k5L3oOwB!TmX96bD)(GcoHqWK>Yn;RW2j_AI9mGDMeSuYy?nv@BK48DQOULA>b7n`}(a%1323^}iW6kbt@jShD%``}*hBnHFSx!NZL)mzCD#-DRU{V5hMSz}q;I4)MY>Hs^lO(xnVJx}31e=0;}BLwV^R8}pMZw&*(FW;Qyb1EosNz%;&qgMZ<^@%{grWOFA>a^^}wOl~HQg2_6G%y_${~la$14<_Ak=O>WuVzBMEQisU%j!5?sEu7>8`Xh~LDL~P&(OrqPCo3<u@8Ev{kfNd>V~X!-&F<)imVz<1PO}!2Yg6BulGs874#l{1Z{Bi2HNByL}D;J`4F+#Ao;(JVAWuHua%#ll0hf44p8{`R^+^M5rM%Bi}AXeIUonV50J@gmOP{l?eqVEyJMMIy=tZEs6T5%bgpA$3P}v(F#^QA3SOGpDQn~1ccgRc44tbJ1C&GC5u->N*I0C*7%Hx_j#gvce~4)9RvBcGF7y(`OW`!tHZ<eR_*nSXn@%%Ha+hU*cJt}?Ni<pz2X@0(emnIBrQc~TRs?9+;hZJ`9D#%mbJB;^#+c*ll)F3+sPIKg*xu7F<ipMuI&cspc_~rrCm^X$l(PbJvEVu2Q2?{<yl!_IfVeKF$o*kSmXdry@qoxw@y{%?Uu^ad{&1)TudU{E=ugG+ax1=L2s+~Yc{x$^w;UFM-<ri|oJSUP7zV(^pAq^{;I(|IHXp~%?lrY@9C<v*pQQ`^`FWNv^LrM0t1oAFlDKj!WEN;*ma3TTSov6vdy;x-3S|4Q1SsmVc^EOAI*iYSGDg=c{=zfY4|6va4|=a37|Z{`RzgXfP%cdp%$CX2!rspGyBN13*h3VKBKyV~`kEcz2nC2Y&1Ke<s+rDAnbxh4l;oQ8;jCW~t&_=LayHVt^LMH(YQS34Ezd?S*XkkOa=H9%{zL&qN$wO6j50N{qJU>&%-6T*{#L3V43Z}K;8$J%)w2#8mBg{-5&k-|{r81{`16+PfuDzn18e0~E|{p?jRGl~@*4~W5(Tnt9FrkjUh1uI547rTTp=gSvg;@!wWw)nO@$$hyZ@BKu@}--KTw+asXr=;x}-(A)UB%TxX@KigM~QcI$a}d0^$Ok^ZOamcPO`nJ=ReA9`-kY0DadhqrCHhT0!TsJ3kkP$cf$Wh=|1-1y{a49Ysg&#uqk&-!xoBY(p6++y#G{+R97dP=E)lC7`D@9;*#JCm=XUAsG3g2wk^BIFt}#CjFHnVJMniDKOEm>&5kCI9y~=EZT2c`z(y7b_PoXV2yUQGmU;I<|9<;QENr;7DQ0X>JN`u@F?@^fSLg^RzT9Aog7*J)n=0asUeDT(HXHvme<I~qdslvy4i@LWo}D(N!Ph3kfBS@i-X~5XQI1s1ls$dBFUl8xdV0Hn&x`hg;IhqAnP`eqss@eL!_e8*e^-^P~rXCwE$B61q5i+QZe`r;$~T6lk{t<rW5-=xh)ib3L?0~;dB!0&5)ENVI*z>AY3R?9%iIf{m3g!QaegDCv>a_OT2|6Cu*#7$<LDnYszKq<!<q7IGdk}uer^c!S7Rv5GZuBa|)4aW2;1IfWznL0RgULyTa=OUl~?E&_XPMHpGl&lBkeO;wh2|i=qb3mfLZ^h-e?>UW}szW-fLt3I^R9h{LBoN0>=Q<7Z$i6X5+Uz|_EA@ZTifeS?V0vN@Kxc9L^<YW8kMe8bnt<gDYM_qq7>%h+5e@Y{h-e|+>fuSIv8af?*8lsajTR=TRk<1mZ6p3p#xY5W`K2)?>%GM>ZL(iVutu#5zylFX<b+$E%`0&YPie4~zurL5<C-GgY;3MwZ>=g-$L(RIN$t&HICB{F|CtpdsYL);DJUhN^!RhE_2J!33nkoIY@Vhj}4h?)`0o9mzp;wQQwKTsa?`Ti883Gvfnm<JCg+}<zS>|-}0b&vLuEH-_g&`SH*8OS_h9RMzJ99bUV_9lBtJr{1TK`am2HaBAXB(Z0bJd}~6V1G2I_=Lpnn>AVKQajzx(!S!p@+?oPmBIH@=&_N@RcfM=g}GdQSDd#WS$YNyDsP0~yI*)Nnlq$#6;0t$i^)Dh`d>CnKv{339NC!J<*V-i_LB)n2N#It{7&KrK~-_?ruBC0#bJ|vS^5D^KI`svBrXZxT(Cwe<yISub)N)DhU{wrk&uTY8Tu9SRE25|lut3i(#>rA;{=JtBiY5Z7<&wc0pS)lcXoIw1YlFfgKB$ZBl}u+IE)X>grN3BRjNQF&#nll%zF0faGTlC4<B8aOd_au+oERGfcld?C0GMgm@ZBBpW@QMnP%t%PR35HVpC_a7r`PHhnHc!|Ml!u=TRZ~-r>5MaX_bzi*v1ujuqP@hcT?YVu41@)YR^ncxee4JEaYAO2PQ2mDb&!nalU!I$C7v(z1O@$sDhQ`iMh&01~L@om@tV9ZU)Cb7jfKl+Y^xm`FCL&|w{MHyq9V-wMti(VF*%lc~w8yp2lNXXbJLt-c#098y<C{du2u-gvVyJN8L{3-%c*&&##cVoW!MH8qE*P!2T{4cMR`b@nx?5(w@Unf|nr)V;NuN+OAwn8=*$1XtydK4WiS^yrbdFoQYaOET8#)L93a-NE#mI+5>rm1`Iw=F))HD53bS!{&<Nt@uEut;#8ZKk}>6zZ+RcCTaW;>yn$w!5`58y@+CI3mBFp79N5{BCfH)7@?d{pU!AsLNcDD8Sn6GVuCV$AIY(zga1%?8#f*XF1u`{o~*UlX_?eTj&(PTh#`ky^E_Pi;^<jb<NVz<o%L=3rUsu$sHA0rq8Lko&<G{aX9S5Q)`?0uwmEb#QM*ANdm79OPu>GkeBH35*q9j$LedHs5IWwiGCzb6$(W4gE}iQZ2n1mkASsk5B2F?uXxhBB#GT0+5#Bk9%(R{xhhX@mvfR`xb4@a}Yf%6U4#2(pQHM{+t$BD_7D~~lmNp<EY6@J%r?HP2L$Kw~Zx&k8Sg~n^fMaP0D4`<(7;pl+kpf_!#4b;pz5<?`B94t6Vi^`h*RQCgj}_Zvfi8!iW<=2TQTZD8Za9JLIzVLdoz-))`J9>%43sfCN!0SpMdleYxdA^+^NL|}g6bgx*-KVj6nS~HS{jns<|`;t0bj}6Bvr6*=%TAyh(a2gZKO&Dv*Oi0)%dtdh5Nqzs2Pu2sfM_-z0~~ta({(ib5|c>u@GZ_t~rYQ*CPi(?FJ*3VhVLhuiEavYpd5WfnC$-JA+%xd#J*JbF~WST9Gf+`}<YT>%|k&?^>L<p(<Y}j-9!1$;F9SxsCuH)qlz^No~^FR9DazeN;`zXwOP+dU>tUZiL2(+uTU54MVOYB~4L*ZdyVLLwOiENrz#U?#HhrD`?hPy4bx%dyj;9F*Qab3YeHP2GD-T>BNB-EC?nP9!w^4Y3PG?FPW+@0Y|P0{ohbwK&hr|zo#Pim}n5$nGB;V&G$6qM<q*@9psr|hfYk&yb3QB<n6A47nb9@*L{zNoF<Pn^Omf>*9r`~3Z+#seG<IsxqOesm;`}sS6YX6V|`Ai!Q`^P9pTeDoS2cOjRZr9tf~|fhT3gl-0u#&^!rcUeC|;V9*`Y&Rx74-W~t>_HcV;q2DQ}L*=P~Hi-o}8x@!q0Gig^cr^%!JR!;<ZIB56&0ebe0%*N;q5VM^A+@NB-g4;l9%@=QUMU6OfsNyS~MvFKVL7uyM`M&yQB3(wg&L}nj5d*=`({OdD$X~*t#cnm%EKro{{QJO!Xu}A5mt5HDNwRqMWC}C087+u=oe=FeD8@3v0NQ1;Ntuu0wN(j^aub^nJl|#Eq*--#lEVn)j<ED|W0jQG(lIy8Grj_U@k>+>SDsBmm@~s$=s|u+WlLl5CeK43hv*k#+SdOol$#B`6>rr%*$M9OrS|~g4hN;{T-X8Dytn~0O0IywOl(mT^VDWkamK&dE1nFdqdeo}AP;gg{2D1B0+CY*Y~C2jj}3e5z^(!jfInuz8;%M`^US8i&lQqmLF{_E`Q`#c8bFlm%jNEJg#6B{!;0grii;^G^#)O6`G(ks$I6x+C*o5plqxyCGW#S9+vUI18hx5LJkAQg*b4vfRVgDBfSWdZwwK^u66EZPEoOZ%+9+IJs7GB61F46^<uqd66%VK&B%s<h7?-YI_#^C>n8`6ok%8d2yi!^LNqAG)@!kGaULBM!LSy;3A(Z=*RngzQa^bh`q;YoIb@f+E!B#MM$s$~*CPRQZ7pjcN<IA5UkvO!6(FZ4gN^(l<vezf<Fpn$}Vo?XEV-f){y_c(g9PEJ-(TJ_o5#+*7a_ywYDl5{&$*IFN;4KmBQu@-^t`E_k#U~Oo#fbp)fx?VqSVr9<6Og><oO1wIK|~R>*2%xWDv79>frS|gJAvslNzbO?<y^w7rGo8In%vk;kMY--VPy(#q}T`b7r6~MKClGut9aS~?thicXL>WQqCU|#m*9G8(kD+Hye5h1KX-}Ns1OzlO*-vc*~OIra-qLuaN+1KX+CT*41{a0d-JY!*KQjYicyeGLlwkBmJn17ULoNrpUbo}LeNAK3Jl1B2BFHNI=cnF-A<RrgCMR;1K=>o;>Fya`1W#JAAvIu8W|biqE73j*&%yS5wmw>f2qEbS)<R6PTBYYanv>=qdl=qk9*$DC-(m29cJ=gtTi4gdl(=uA)H_(v0b4eDB`REefu47^XCL==@fG#8vaBn1J#4=)VkkFh$m8%zAJ8;U6*K(JlFVHP;{vV*Y%RPp3e%P;@b6PICa210*c+Dz7Qwz@ydb7qIhFC;xjHUmTsj)A}4sLwF_#6s-|#oguPT1ozWeA;0j`R!roLhLQK0%!S=a?xjE6HLTxHeG7sa%C53NnhHsA3_M7ZsS}}qWg?xFRvZSsp2>)u|LEE=jRz0eli2fuUTp>t=g8Mr<&r60)Qy?v6_PeyS9U)){rDciBSHNVh6=Lenyfd2|EJeZA6;n4Ak*j&0MJ1dKt12w3C{^tgDiroABAC{FAjg8%ujDgXCR&VnOmrpr68eDB@14ID^UFi<KUl035Jlmssn#w5p`#38EwJfSIF3la8s<#-+!#qHupucTHNFbf!jk+p;YSq&0W`*>EiAv8Y!TDE`s+b`5FA&wgo0HHt$2~JJ^}*_XtPMv&$H-156^q4VI5Vo&+;`dUF8FaUQw}aJK`(8zam<ME@l>6;1mv6UP&n!BAD>yJx31XR!kfGn4lZSw->&n>}r@zCX8OUp$*Q00yz^IUD7v#fkL&`tHi7sG$pu<W$OmAbE|Qy2bT2j$i1A#Jsj7q9hQKb;OMrgu+YBaV;G3gar@T;_lNeij<ERO%nujPEofACX@mw|WiXz58gHfS8bvFPW>z9lN)WXN=U@oVfOS@1qXNn}I6!`WjbOWTYzv+mw?!kEtD#@Z)uD9zhdG`BEip%ZJLr(4Ta}ntG~2udwc?D`eNy^!R^|nr_#mGU7Z^Q}W81V=Y-^YwFpJOS$fOq}s$3<APZFPZNo?*e)*`GM4*;|c>veBf#;Gcn|KM!5)9~Y>{}W)-;yP>=?IT_`tTd9dOc>&CYPN7lah%AZxovR;A%J4)Y`YVuuz%A(-SqLv+uNW~j$+fq!ZoSD)6kqN@Q<+_(6rHt%;l(bnf%DJDu3z0{OSy^WUXPk3@Ox2vRlXJ<l8!6tS!$2TgAktwM0_3rkCjeCLI&8kVj#rX!#u9w#XEprA35q90vhMG_KUolgw6>%7CHEFM77@xy%7GL#3TFukTQ(G%0zeb$8iD>br1^82}Ukgu3ttoq2^C@%oqS7%V{8f;j{GTZQ3(>n$T3<YVtt)eo{^qojGtcaGLUZ10$M`HcRi8I(kLi{mpbIJ`e4Eq_~n(JBVP@ro}c^kfa*t*qX^_CEsGyCqt$%GBv0z6U-VZJjeTxUO-S0;|uu(nXpoz_w?C2?ekW)8wn`hX*+i<ys5u1w2|a=-CVL0SvN3!bBa6%psioj7>IEz_WRcmHn7~ZYd>)zV!5f`AwChZ^qi-y|M7OaDfI`oAN;akixJ6BDu26sj9;IqjZ6#Dps*^Fi?bPc+pQLfhc_Mg>TAPN`}h2dk?gjgW7UcU1_co>u|$H7+(cf*5Z`&>M@T!!v=;7*Bns)XBaFG8Sa|~jsIS8$RIMt&GPje+rXvy%Vnm~fP$ue>PNg*iQnoaL2PM}+X!LUT8<4o!BJxiPI`Qj<qyFIVjC1^PHov_P@A|dfdM|JmGFvk7@FMs^1_W!MXKD;FhWI$fyc4)92a<9+urLfgV5XqYpr^`0Z!`k$lqV4+da5&pQ~Aqh6?ro9P98#hY{groGOJ33WxDDKEcs>ygiMiLsMe)5GeaqA&KAgxu1PJbbXg$9}=&x!!Pb+0+EcC1BPfh2gfgCZ@bV`wN*r|>615qw9I{ln%<QjYKCxm_Fz_M9~=vG?g_pNZoBbM@}sf)w(#)hDbBdG8}_tTTC7#(iEren0MB%BqjF|X3QOZ?tY9#(sAx$f|JZEwIh+?ZB*gF^l8g&q|C%v2?48L><I9zU8M&t`Kc1k9qX;VMj&0~@1ja^c*u)K>b1M)j96*VpThej{nJ$KT9pt}!yG?XNj{hXN57oiHokpAfR_w+hRrt43VayywDm()X4*7o6X6K#CX^QD?EEvTcmi=<gJBM_Ozp=T-m>wC#pBt%OPw@pPa^bJDEcBV=*1`n`yVIS-e0XQKILq!0H>urYGUy8s6te?5Q?Wo)un-M#4*Z~hJwNCc7o~+!{bs8s>Xmm>s=D=5-ErC3>7$`*JR*^1+y1lvz<*7}>ag|-7&b8s45jUxsfsm-lu}BWL}H>Oq@skR=}+lTDLcCo{sZs>1_T-r%SHzd0c6OTL<!UX{-Vlz>(@Q2zO6HE+sBIMloR8Qmv)rW{=ZXAq{HyMTK{{q8=g<Y<Aw5ri&)-f;~}3Bh4)=N*K2JTT7Uuvs#6J#4YCHuV|}2lPVU$UlxSEr2tfuBWUIARWk3YBV$<afr_IKMsW4Xc02ovyG9+Mci-DL6ZcZ5hbK>%ct2i5B1|oaHO;7(YjD6PET>dO_>n?b8yxH+!$NS82RfeqbU@#;aBvJ+9I1e4oWg2xP9FJe8lL{n^tWy@8pe(i8rb+A>b~>|%vHJf>u8yq?zFutY&z>!7{A|-U|2~ai!aPBmz1CB!?~aX3SRc^c@PmD=+LismvhEBa+^XtWYyYLR_Pr*01q8srg}1oUpKYD?>7;@aeDJ~wet;7qR6jYH4c}_LHKp0=cUwUTY6#({GY@JBx;%5x(14L`wM<(pg<i_Gf)6ZQs4}cTEvhbIWlC1Wp0GB=mCBF6|Az8Ht6e#xzM^n^oQE>GoJE{{D>0_san6(>tHh7=Tk&Q&(lTcHKa*`TbqiIq(1H_KB-DF~wr+s2zC(<PaW5BJo;ibfIe!q5NiAy@`J*@(X;}_*js`6t&OV<r*1$iSe=duofmlcN=Fh`H4^|`Q+WY5<xJnvaTaucTK}39zM8K<IBSSv9^MYc0Mk$<C%+z5mnuxHHCP!#BoE&MS6kB{wrcRwZQk%_d!`D_iKZJ(|AUfc{!v+V94Fbs60OMk*Tx59g(AdD5NG`GkjMvK+S$r`m7!=Mr9f!kIsGOV0fD<JsVFN3ungNt<uB=k~t8K6SeF{7+4@CcWr|S}@O`Hx|3W%|)VOug~*=G}uiL%gy17)}mAy5HwUQ;+YkE>32N*iFpgjXNXrrXD(SSCPHrbNG#QtOyarfI?FI+O+pbY_^tUME&)7rM$&RX&2PT4O3TlhzU8X%MWoEUPaCPirM6wx#kbm_q6~@#Re&<z<;AAfSqsew86&Y2`PrTK~=U;oJBZTOASIpW&#~>g<THo7N*3-vnB;nl#<ylx?ZN1>V94A#j1jv!WJ8>TNikREsIiqj>ez8Qm#Slt@*ceUwLegeRPoWl_M>@<cq~l`7DFTe_NF`a%fJf{vT)2bi$m6l<lwcs8Dp;(t$xNCT8zq9`q8s(t<0tx{_nW-=I9<=c7j`1?27m=dM69lwq=9ue2IRWbt7P<S4CLq&r|g|;Ux#B`jIOw}XJ$uuQrju#@4NF)-;<nzfNifAdt$E%>a%5<DZ<N{aU0Np)f^nCy@Q7EN$bNJx&CUswnFulQW8eexDiDmDN)k7W;XyXY%2w!ReHde`@V4w8b$M}nR+hmi|ue4gN81#Zx`PW`9R<1_T0KBV&<>vG0TguD&n<l+x@G00*PU`VGp7ZijzRY!t^m4gKIjJUtM9O={JMOd^#TJ@EMM4P>Xn6fL?4UOP>h&#_%4Pc+H(iH8<ICw&%IlbZ?E8%!yYl6n)cf|B=QZ5awAMl#CDj`ACev(eL>5P2Il|<E@UNsqNU!IUcu}EP3P^sYTikwnOQ#|VPkf4ON(zv~Xql^er_}#a66R@MwpnjzF@<l%Vk_OW-ev{mFE)u~Z`EQXNiCBy=gWrkG{T*H-r*e$uiODG)uz4f{&3NhiSeb}%D-j1%+DJ(G-zBrx}!N%+H%48s^kxs$_9n9w583KI3sl`^IJlI@F3o-Gpa_`qLLa{wWiy$F5f`pgLj}EO$HFF^zl_yMaONj{DGSbUKNC$OoGGVG|9>9PyST7)9H`Qob*0PO;ud>IFIXasyd?CJVWa%9m_Bnt;_t0a5~IauQh|v`ePmqF^r<JJ~Iz8?85$G21Wda6c7X!H*XNvrYX&sF7fc-E|CrcPQhQxgVgA^g@OXapth~qMaFwIrYLA0C_oHM@GxIOQ-+i+C|pTA?H!!6r~3DKsWH4+>7&4|W`Sft!2=o11!vbQzke#Fv?NQhW&bC}mR`$p=kRn*l>K$n=;&%Lt7XKeU$2aAvs3+@ALl9%nG1n2R?qQSwIPV5Kw!tq*_#*D+vVXA1A!ze6#_r}{hO4%k#=pocE1++lOc63kq+!s5rQZ#EN8NF1!xm3FyzezF{yNEt%b<6QDgGdJPdB}gQpGz#44pklzO$VRF!iB&PhGHB`nk-Y<3xs^4sh#b73wD6m^;IP`{SJ%of3*#&ND};(fSRW$&u+D3xAd%dEUbRzy6Ddqh997&Ut1&1=V}@OTRCgy92Lov&lWfu`ap{Hl?5k8;vxgYhu(BO_Ffc;FgoDYdlYeU8^&S0gIQP69ecqmg%q$<aHWoI5A$17&XU`peS$r1GWLTW55s_0toovO11U1v?!UQgDKItPVgBk3;MySgFBG08fho^EB|#74k$v_xobm2aL;;{gW-tmX;TUhigDI-1G<E;Ktya_FQva{KJL)i#xpxOuTRa7jm0W`3NUW-N-BIL<<%W0R|(Ou)NklFku7{KBzL3AOtD^)e8<n3zk<Iv~ZF?bO4c|G8qrYbO+TfWCl}Fs<aTB%S-z(F*dxgt400MZ05Ld=#WwU^JRmgQC;g+=8O&x7fXA%bZ|IFCNZL5CQ<(|BaX@vVLAwfy7~|!t_ek#OoEiJTz^;S+CciULSm#z>?k!5i7pVP6M0M}_A)P(TQBhCE0<mj+xF#KWW`!677>^0CFW6E{+?JHuTt%!G=`W(B8W4{2S!70G;$7Dq67%8%7mg!nGC`VY^ikwke4PiCZ;Qsavm{4I>`zN3FQo&gVY?S>pBW*7^vtv1}LCIHqc3V<7rL=;K;<pWa>A8mSy#+Pbw(V<q_8jc}|vfB0Yb;?$bqb${Ol}dBX%P5V1f{hXa+s1Pibjfe8>0P{K7<CLxk5FGJGtTqC_j+=<1F5Me$Rh(xOLC})vSf1gIv-$x>mFnm-cCD}j!;ON6O%pslzb(cYXk~>l+k)XzF%gZDgr%<RhqHa+oKi+-7uge^L#c1cttkFPVbS!)87v^aza~S%i1&4ua?qq#1B$$qgh^M0^5DXu-q9SYEfiRygcg}&~3L%M{xPS#5z=0DeC?N$FRPX`^z<{!0(%}*D^2wCRw096gsmYp--`5nNFUq1OA?Z<fEI3dF%pJ-inFPtm;~m#ku)8*%4Dtc;0Y_XTHK<^yMH!N0xQ+x93W;2x4D!0l93YHywB%@LNmIuG1j0mWF_t}ea5;slD&~!5Bx;zkaLk5=q7Eska!FsJksQ*Zk>)_eJGj9qmt;)I#yKFzNp;$CF177A=@xSb#X12(0;+x?hCo}uu{weDY>{oHb&J$<MR#>H5JK$os5<IUkG>JtAlkb+A7(Sv?=^b9TrlFy93C@!KxI1T!;jt>$-d8i`t)R%0xyuQL82VVWDJOiY<gFPUM3==nYK9;fxTza<u!6;6&6uT6C-6HSmx}#*P~qFQ3fM+WoD;;&S>_2sf}XP0k-)t4c>{t%|{j6$9Y+3SJht#4+ljL$swE4Cz64uhVWKD$*i=dt;X-I5@9%qWJo$F2&ru<L8B2;Hk~qtwmeCp1S$wz-~{QCVod3!^McH&QMb}0FTPGp`T0*N_1tRb_uS~MTIR{B)WCCTAtp#UFj}I2t<>?q79Vf3Y9p#a$mb)|qY4N|83jLz5DcXVc@Rpe?fJFkNz5T9Oqtf&le|sM%ITS{(E1c#D~O|=*3w#wQ7N^H7Gn$_+5UTNNZr&lUhUS85dc;+fD!E2h&<9$#-FmI2N}PTpaLT&*exB6NTE4f|E*GP7%8JnOU3wYM4PyU;-NhXUeN$NIy6+g0|(8sF66b6{>zU_?Za57_mg&^qr@j_?6lIi^DF#VHYhND$IVi+y4b2oo06llTsWkE+d4J)Z6ev=)3{h{2M*Omqq4z)b$P9|&GGh5jl;HmNaO$9-g4A!l@?3tQ(_*?R{Ab2`wi>FU*n|MOV~2+-8>e)Qkvk+WQ%o5*)OG)6VhoRl-snmgA2a6a;L+sGAq(E6;lYUr06_yt8|mp`rp1E>*Z4MP1Y%A#nKH!Oho3n-mmJGiqJ%0R4f&YH_TuEzn1=VTsIJGZJk!Iq}AismUCj6470so$J<|9*)Fa}Dy6>$txBs%P+2s1R2P=DzxkxMA%<#O!Inv@lvVY2T;KmKJvV5tl}~kRbTot=jLADX<Y(4Ct?JwOnan1Y(K~Tl`;tyc<D`C}hB=%`>-T4~P1>TFNt~OU{r18<jH9G=TCHX?%Py@)IESL-9L>ZznT^wKmo}b|&M0wzrH#G5QyguT{{*NM*vpK%ohF-WL_<=KxZ*x(*3+TG#p!7-RhLo?s`7YB42^6*TxHwh?BQ`888Ar2hF80CcI76~C5@^2)DbCZ69!JtS+sGI?@Vpf;)P)_gCjnfis}RaVVI1SepSE>83X!M80Nbk6^5v~BwAb?4)t*apSG-xDF=5|75qYQZ{YZbjwE+ospwr~b;_|C<l#0ga%8RHI!t4wOu;MjipMN+t$>@Ri9Sju5%Qd1Lx^Qq%S}fO14El@+}hY_d=*SEogk%_cR0mCc**-f>2RS@-||HxL<kNz(2WinHa0l;(2+YjbfCdQ{F*Z=rz~YhYO|)pbd-<6N#5XK1E)rmDxd~on{)uORX}&F>kfl>URu$iD2e=)@!WVnf8rF$xH=KfgC8!Bw*Fw$G{}Np2lA2eeH?{>R|+s&WLVlP%Q$H9yViKE)LoTHr^%(6O}Y|Ex^hX$=~jw?>D=ZPo7y$Hs##%%RH@x7iUfVxA+3=xf{;*Eabel>%7-J4=fWZVm)Xnij2bs?3StdwcVuZrD}>+FwjhECRbQ}<RF!?-f+Y$~x>Z5}F|b51fHh^bQY$t5haxMm0GrymQBe|-itWscw5=kmHD2zhs_`^loLUJKWmW=ZCLk;C1Yr$cT1H2cWz5Ez%-sQX3DmjE@XCHd%X--u7K<f@yll{BC6f<YZBkry!&a8QK7~RQurelGP>C>f%pp-{<WuygrC~L_Go#8lWm{@Rz=V5|AEr=uClp*r69ILXV*E#|f#_;&C>hj|R4LnIv6|uv{>xV`E`2M;NeBMCusTD_J{SnCPAH`%Hit#UtzrDypA2c86i~aGQamX}C7;Krq+^3ekur(y==dEQe&1)!l2g}=Ddke1WD2@x{Ls>><4OfrXeAS}+B>=i(RezCFdxrUd@>k5e3LhMgKxO5%djCM%4DjF%E}WN8SxGik*MM4$#em!>ZtUVDz>8mfdB%NKmZsTl1L=-kW3(u72XGQqf62U4`j3mB?&|@2vL|s1|fsMfCvx(3@`uyNw=;B4{Ov5RO2Go-pfJI-TW|#JoeD43p869O@tqs_g6O9N{EbHq5H88dw^~;E~dWQ%r;8?&s)GJ6LdTkfD&mK4?y$uMS%Mo4J!{IRRUEEAo~Hd*gL-!z#bL%yl>FHl<GVIONt-gl?b!`vo!M4T%+;Q&T<#`6QctZ>w-=L6j>!My}mV$ex65c!LrytS#*##Nbl<3U~M}Q8HAUtC;Vszidck<*PSQQs1XXlcgU<2O_*yi$|})|Qc$s-I$>s7A^J4l6R=?kJU`>|@aB~xQ+T1r{O926mt=r`cYmI|!I>Wg556A!2g;)B=h?>6h-3JgMFm3^7A@Mr%odLO8Mrv=cd(jj0WFBp1^-4rrx)T@&(p6=?|pT_nHyUkW$#sdokm8(3byv<AIv6kgdxq%?&wF5v1+yL(Rx9Nmnctb<a9PYY&6b{74WkUcQAqV5?c0{9K<`le+b^mzPO5(@xqj+W+@=YMZtGQewGO4P0IwG{AXWj+@hx-{yO*;!0qN@-@z7;U*VzdO~H!>*fmQ}xwAc?v2<dVg9YQXO=x@-)fPsAs0=|az=vvD9@XF|&DK0{GQAiE2~Yy2?RA_bI^2r|kQ|IFV$6EaZm$tNsIX=BkzfDzeIE7&VuVQOhads4UI_zdgpu=?6PFnf8to?Uf&jgbWh#n^G3jj(#C&>E;8QnlPGNLP=k+zGHXLD4_6IEZAb@QYefG!~t@x<ZCQr4&uSl&01JECd6)aziY(8MeOc}kM|1IJy+k0y16_#cgs0Ze}g>2trLWfbq5iY@kH=Z3dP79;kex3@O#|&8L#ni#d(X&o+2#?}^(g`<#Q&)ar5uRR>!ftyi;Rz$A3;Rn#Nj}C94^~@-bwilbPYk}!6@eJ5ZD}rsYr?H1yZ^&bK@Lagd*$+F2r5^5-A*;bR@>4ZU6pxVT4pSu9g}$&4S(Qw0)}kBQ(Jb?O+Ao*s`dX$E(1X)g%%j2V0B;#rdb$^JNnA8)_=-%PQ$j@m(Pn<5ndXt-^@$?kVMSSvVP9OE~{<LMX;UQ&han{Sh+(l-jW7MekhG77I?$bB4<1_EuQ(r{w9f00wPRK8N<#_cEBsF+dDS7vZJPrTi?+h)?G;PRZ&r9bO$5hlL*0bw&_>I7I;d(xR*Lk84d$Q;*fI`sSo`F>KE!J#=ldLYbgl7fGZ&ky#3m3v~~Uq7{iW<+%3wjIpTp`+WL+uVr;5St%wn-s+LBp6k6&gcl3xStVx=6y0e$h&c<F0n$><7j#w5C1tx!+Ci}CCu{Kn?!^<W+xjdz(ipO<bEC0`z0BM`g2z4dHv!0-N!I6H)GH)d_&vq@7?u>>`{fk(M+yS$>Y*Xw%{c;qo4W=#kDDVVQM$Q5P4Bo9gaxCeBS(BG7|Hsj#@3mnX;3tRov9X6%YjnsH9ZMUyS5w#-4%vm@^zb0sgqWRCtr^{pn{T8`(bF`S7V#koM0qtqyadt)EDAVlZP5mWB2iv3;zd{;eb~f|RH6o@#}kbJK-i(_B5Vi8gt*L2s84f3-QK=&kS8y8;%gkfIOz-5V%=G7?TiI_*sYYWNrB`BfV2N7+P;)BxKOK5;zLLW)8Ws<V^_pMxJTTg3h6-M^Te(5wBoOlM9}#;)ZyWCN}15Hx`P~pi$@20;$5feIACePY!W8T|A?WLnE8+NVTV@4E!fIboronEOrW}jF}C2~N_?{$Mv$0j$P>esvR~`DthgO0MRH=5t`uJyv^YiFv$P=&_CTyFs7lUQ*O{W_?ILDt#5P<7&nnFo>=o`9&4D{CR?Q*$IwW8GB~<4zjP|&infT)VN7KapWQKb$COPrr$-<Lir>EZ<Vi(rg8(n1^Pc0ONICHwc7V{RnV!xj9Waj*_H*VWa*E^;tyXymwOSGPQQ4H0gUY`<r;eAp{ZgCHl2$gHwOyeHTk8z!-27+Cr!tXeSX3wo~i~?z^dunk)j+?#kIB%F*b&9VqjxS6ev3BeVEGaEB?2Z_3e6<McPYI~6J};V@*Gd+2E{>atn=`k#D+#G%US$K1EJ6}SvPvdfQqua(nefBFO%kC&BlVhM5A%>{$SJl1WHc&oGA0i%RjTph1?*jxUKeubq(^UJGX^yl*90f+40-91cl~ZmU;g^c0u!M%Ju76UPg;P3d!dCu4tEzo`wsB2;BZdTqwmHYHDNpmPpCj18V%8c|DyMh(Sb<8iWjR!^dU>RZs4aDqxegj+t9oK1Z|y%$F`fTk6}!)=9Z)+r>^&Pk^c{&B0`Ln2z=giJ&ggh^g@xAj#Tq!D+(kWHUfLpEUg2Km<MKO^?ti1WnU)qcy>di*w>a!Fh;c35TQ;2E|{VO<0}LS`)L0{sZ`OJ4&c?t_y{&eqgr<B540a9Fz$4tC`6EI|5Q>hnbCeKT;x(B=RI+}!BYlz&D!Y1+~*bVvk*up84<4{Kn5MkuOPsMH}LbJ;X%LXzKI*&Q-yyq3tVr-#}x|c9Gt!4V`IEyf`akgc;@SXQXE?L1KBb0Mdrb1APbD%opcEEwIB=M#z-=x|9P%}hd>9?a*V6_{}h}io?WV}ou#YIqb7qWF(=WLvdf@?OLqWrWe>gWWozcETbBnA%>F%Xbcc0MsO5Y?*`dWKY#L9NR|oP~ov#N{)$wvnr}mqz|IOJt@YdHV9#d?W`@v+cSN!0~m(6HTHpBApN(0sfMJ{;yq=r*v7a5tU;z2i=*?~7hbK{YjjY%6zN_MdZY5WwxjRDDwr92FeQ@~m)l&pU6!hskSw6RQtkT)_SznA-<oE<-sF3dJGAWhR+e(D6|D9vD`F}Y{91y6t$Da<PV`Uq7yF713_-4GP{yMdoMoT5bcXycXVg6kmSqqQ_z^pm?&fFT{oz6U@?sGA7CyB1vvOJy0^#K0G&TPSF;q*1ukS+ZKORD(kJ=MFs-7}QFfCOIuV1=L`#Ai2Kx0Zp>cdnH0yK#XnUe@v0ztnwmjHyCd<k!lCLuhF}B`WHpWp<Q&genz(%IT}nD5qhQ#g(YJyuh%-`RT{t#q5oJ6C5#va<~zy27XNtiocBn1UXyi?k4LMD(QMrpMh?)S&d9BL*#2em_HQuW?Ei|!Ih=BLd*$t5O)z3s7~^Gyd0-0&it?{%!AF4bY<b}o<^$*$=7>7`Ey00w4K*lubt&!Fpq}Lts5>ixtoPOv$^Lcv0bw?Wh0G#^zd3bvmX0Uq5x-*IYe*!~19WWDPWI9QHeeUlNf~AcbJf2V!a0<S!Gg#t3HD++gDiAdy&ju;X6-F~Qcqpn9G@SsCOE@y7i`2Y^Zns?h7S>WyIDr6DD;f`TnOk5pfGcM#<|D^wSAs_1E>p~GQKJg@=Z0-Dhd+4G2f7BHws!@p|KovfS_6djQvfygRF?-Fe^M^r!;~>D<rLNK8<jw#?C~{y6r!`IHCpe=nn6eFW_4BaaCvh`74ArvFTeq@;00}TgGO?!djh;aLOnZ{+$($<Ryy8ZoyJ7@7u1qZQH^JjH{}5fEMfh##$4j5yex4mt#;|bG33>x$m#Qw9=tyrS&x8_lXskN*=*%%TL&ecU2@F8ROK<eeGmC8!Kk<eg9Uzl3{U^Fwk|8d0+><uO}mF){XzmDy&2@*t_j0dA2!?*3loDWWg1%pt7Fk|1hbzPQ=M|xScv%h4}7Z0HkI-8J((2Xvinj(mBp}<S?-OJ&gy^GjLQg>BTxO&rM4HL;nq5@jB8gp<gxWk`P#kre=$j^o0+Kq(s|Z@MbC6K<txi?9#CpJ{9`6TP_hQi&`~~zmkOa*v7ejW_^BD!m!I)wO;O}t-2eC27cN}pOvew|FmVD2{Xl)fuokTFvTF9xi!;e4(ODPRi=!}lUCg%yNABO?|3DOg|E5b&R9s!KKWt*1_AGF)S@)}HE!&~a{mFryZvLGHg@Z$hj+5!$ln~U-Mrccc)OR$n2{_ghGKMcOPGej$cYydhU>Pt<Hqw9Gv@Wf{e}R0iU61WQQL^mun{u3jIg8uHlY4ccK31mpkQ=6kmzS4$Qbc*?eec>JKhIVzl+)PfnIya^pig#sDcoXf%KtsT4amuHOuk2xG5Qr2%6yLr~&13?C&G;G1%ll62hif0r#z9{bku$6z(OV%WbF4t%o6rnrtVhoJ9G$j}ZKp^RrPJt#O-yRn1o%esbgR6mHP1XHwgqus}T=E(wF7!fsEf7?jLp4D@QF<BASrfHXnw+|8bnHg#$$#Qr6VyOefvQc(l03XbYFAR^~}G=a|zVJD93MOK7&9S>ytTmgj}F_jcIhX)d4Tf?i1h0qv2u4~SpZF0)NfZ1YkavVG6<>RRJ1A(E?<!Ixw^LoOKCa2OA&4AA$;-_BbdEHzl1J`hLb)*8gdep_8_`n)D$K4}!)s(%P9I`oa8v7V8k;2=3U1ug>nh)*?{aoWhgqCx92#1b9yc!AiTyhBSe(Q_(Hb7??sT>vN3$`jKg$)q9EDJh^(v49-OXUKVOSG(j(zl{@W%YIbEEASGSIz-1>FQe5x(^G2?#iWkPoZ4I0xv)TXF3>v30&6*<RE(XiG)R6g{O4uayp8qMFTttZS$<%zmIj2D`dGgj{|<q@(Uk+Q%q&WSC7q483C|G=tX6Meg=^;wapNe3E~JknVRJTN&Y3|pW+IU%$^iyg!6)Nra_XFRLV?lz#_K2u=YMh5k60o;HO$O6Up!p=mOvrd5HYGb*0R#hbc)@@m;Y5c}zt&1I!1CJ@K%-m9v6ca+%Tc$i~P;HD?0758%kdiY{`Yc}w`gGX2TerMh&L(iXG`Bya}=fB@Cq_*<P*cGXoNF;0aiTZoX#B%AE)LC&Q+M_-0~xurlSN{FykJR^|SQTAY8h0W5TfDMU%i3RpMXy2f3XX9_IOa|X$z+W`_-l*p!#rI2#s+!m~tTdU_0zEG_KpmbL=Nls?&=MWMZXE6_JG&w-#<~~=O$_j6n5QhRb{PbnWhkkE3b4q}N0IuCHa)Y*oti5|x=vinSngT1OE|TN*vHle89|QISh&FG#-ffi`1*3~YN{>*e*xCS`JMvXPT1R0gkGG5027@#^RlzUBl-*bB+v|pHy<#(rBfHe(>BR1Xp1NSE&<7{*Y4=r;fKE&6Iaqn80v%v;Rv?f!4cn#rollRcq1cjz~hXha#Q)XyTuyS1}(Sf2Kj2)>p%_IK9QlIw>S7}DFoBN8%rfw$zdiD>gmb~_O8d3Ub=)a@%Vp4D93P=dt@;BQw*XyiDVuXn;l_4))hJnt;H0K4)d+nFZ2wa6(8B9DsXqKe?k`|p`|u^vn;AhMNTAnH*LW>G<?nz8AIfcLcoO{%CJO?iCPu=+9Z~JFgyQ%pvLKyP10g;-S}Q#Vi~)djiR{X)V+<bQINwQB_^~E`VkqMRRD8_fYg#(c<oL6a4Bj}^%%m4v9cp%amlYtRoT8yPEuH|>USEr2SqRVW*A9gy%k2?=KBu-2C@3s|A0ebg(8-Bgy(JI5AiitZCfGlz;!1?OrF>+<c3;nyba`>9JhcN69cEzoNkexu;tf5r&OK10|(*(d`x!W+nczCo9Ch04LRp?#6FN5I4zGU5J7DjT8|Squll2;^!e4QH8~jTtd9`0t?ISI)Lg3kQ4dbzs6s5)EYpO#MA$d8O;$9>h*Bu*zk6``>|(U|VY9BYjNQ_qE!%P2sLLB}L*i#%A!E&a8ylYu&-XV_hHo>*353e7kWL$rw>t7vO@OsfDBJO377%SS7WdJl!R0m*tNpz!T&F?w`p*WxCkqrCbjAM?LI>qMO=zZ^q^S~QQs41_vvK&?bwpD@4JrcOsCIy8&}A`qi-JhMEPb~RYXdpqf6f37#llT-o^DD(RE@TSo`I`fBu6!bL_juIZi}AdcUY1m4^J}#(0bFEzDOdS-(zI{1_QI-bisn(yTnzU$CF)1&ud{RX1YYFKl=nB@>w_3-#xr<$IKEyNYb+dIW-`(#3Qd?>?IotG4*R`RmMZL>GO;;2+3f6kDt#O1$sW4lm}s__JVVacyJ<;#jJ@<ZOu%R1a2xm2E>B~GR8rsI;lnfE#U2{F3j5aRMWt`D29P%<{;=c09sWxm63~B?~nHm-zf7#R6Fs&3^^gDr^K(M`wGaB0QMPG&2ADB&)V_dEHo+Rw50rThMz73>?<;oH!}-+={=uzVt<29hZn4X^BlWtG$E@z{|Bj*Sw*h0g$o?%F-4Sg$MmPPoEY_#Na;Afz!(=P4jt$+5ofr;<@d-$WfEy<(#a(mtGthaiix15a;%R7)4p>O;}BHN;3uH*R(5A&h`%CrUF-QA8a=lIvPch5mLP3tsRwU^walIGO<*`hb9`xGc>9Vr84kOg)ay(7YQ^Pbi0jj83ao0X_E{zR-%~LY;9sB@!yJc@le>sbS*|RaD0i?5B_{F8p7MK!Xhr8a^~bJl<wy1h3fZAMExX&24#k+PX(~U0cGI<2X-{i9TV1ug6ULyZCwg@{y14bYt77`4o?|*B$y8k#8052`J;O@0Yyv5XUyPX)qPkI{BPTfnCmY6sUT&aP+3^us%03O5G*zG-cl=#bZcOb!s;7ge0ITXr%|k-C?|56iuRjO5NlsCk02H%ji7Ky!G%a(~?_a-S2VG-^`~z@yfc7#9+7$=FZ#M}a?NxNOy1tEo>!c~Oj;W~*SXiu(VTGK`pbjpT%woBQCy8yk?Lquv?McZGrth)(33L(uwvhf(3~#oV=X$z(e?bQB)R`(~*Oa-xG*DlroGQ5XLdTt`8bI~bWAM#e4{<u&%X3#z_9qMpBIl}Ahp81;{{|L(z}bdV^WDTdnQt<*=h31m^uB3dU9{KA_@v|mQ@or^(eK&O6PcVSCAI{{dLJ7CoWTut^0mWgW+*UZSb!>yMVA^KdlaBnQ*!k|7!@Rsbc?{{jW=RTk|zo9BinQGoWu?+mts@uHD<2#b>ZQAPzm&TLH^JPyAU-anuGmp?Y#&<5?Wpf(P{!@H?L<CK>DZd$bS3jnz|LS(B7v8?$EFgHYbp=cBVCOD!8{~>c6H{tXm&oMkg>I*DV&!ge2Rmn28ens@@&Pt;j^n|3w-M8lvWen-jz<8Z-iIlwQ>@OUosL7vLrgg18K}Act1<Ni^tp`lcS1Y~}P?2!T>xE@7}usN}6YzpY`zj2z|xIcS3|Ud~jMy=VM&N7Hcn>L<sXrX&t(Le<y>EchZocUiL*i(T*xDx!cL#;_)pOBIQ}OpSMYQFKR0Q52Od#*epnooeX~3sr2M!|#l&-?zwrg1KndoW5mdXJBIdXK17L`2r;<ge<@c9|q8-e305?SqFd_v<sI4reUcvl9-jjWpoX+dLQFZJUD2y;$(jL&y7s=Dnw{kxQIRL9~bGbZXN{(5VcV!Q)j9IpW)1ssA+a4-cnSOFv~5;tgJ4Ewa6ovUR-kM!u%Wdse+!dP~@nySVniCOK?k>GIV#oL07FZ{z|_op^AO8+nd}3m%i`v2<lHdiG8@KZ+Z;JEqz0zB7Q+v!6nZDL%aiog-PD6MAIsPt9y0jEe}?SwpQiLw$|u9!t=i34q{}bQb|;8D_|6XsPJyX?5=@hDhE%{@?ketJon&L!DbkN#Gxrla0hgzg<{9#(t)NgV}NV~l_bi^EZY`cSY75`DHp_KAQgS|8G`|sF7nKuoaK;qEa0+D<V*Lmn$5c^0kXNPmbl1G-G<yDQp33>DaiJxlT<{TUy&8Issg1Rge}~#^$*Sp;?Mbv<*;0*ctGMp%48z<K+ynFq7|b<?+gxNcw!%c*quiiH7~i_tn<{B8wK69wxO-4?wa$jWEC1R-*)iH*VL-WhO>@%2mYf-{kSH&RN-~t3SZt0NWK`dPZBAF1#co&6sfb*FOtrBUhbGbKGp#nYI=R&z0ozEWkG$TeieE2m*i%J7~fTIR?fsBg?Y*PszqJ{PG_u#q(Urk8$~61a&Unqc3l)yl56ae-kl7r8}h+mu;}JQ2>1YnOd*-mnmCY;bx$>f@GLc%xHC-IE4RFUfJld^+n2a-@n|9H5<qQZJV{9_Lkv;*J^&4}Y8F>8Z*P3ohk-;kbLxFby8svq$%6~0-d>&(LOWuO?Py01O?GdlVX88{ZHD?Zw0nLC43ZoU(MqTpD7v04(QXUAQ4nlsWI)3Jr4Jst-6~Z>7Lskc8fKWI^CZ1t9=P~XU*_Lz$L0x+QYLjnp`(BqkxVrMf)<ZA4Q{nl*B4YE6TD=)yvJC%Zm7Hh_7yk^Rid+^YW8tvVVP+PR24jr$nq!A%cM9DJC`2=Q%`D8_8(nDlm#)72n`qr5-xTiz*1l=Ksjo(^sem+-2YE4vFYH{s#gR6o~HpQ$BX$7Y-3*&tL|DWBJ4UaU&>(!mSth$1JvfK+LAgQTb0lcg%4R=+yVEPBbS%5sTJZ7^)qDI{xQ>IFab&>8PF_O7Nu4dtY!e=e|=A0Yw!y<Tr+>p;s#XBq#=#Myi7wmJda-?>{KPlKI|D<uBz1lTCNEmp*SzfD}mDzd&iM0G7nMa91mEf7rUEXOcjgfyI_QRQ?Iamppq!SxJcB!0xDR8A#xQ%cuioD;feGj5`-2o9f$Pmov)6hCHX3dgLQTSg|+|Wgm9=2b+a-ltuhiD$Z4ZWm)Fz~?+&G#hzkiJ6cv7#vd}3S!yqnI$tN^`@hRn90s!AafpGYNzQ8{-8ZgPEur~vVRuqkqSx^8?1p<T3#6JaSdrpyiluuknn*mCyLMZ-oo|t{wMg0KL&c|Qdye=U12x!FjEco*0WQ6;~hUm-3QSDNfKr4)SI-m?Bv?G_yit1-Slg#u6Ax!?MTcz+YFytc}{uSTKK97FT^(U~hjZc4E7v1J>??iQr)|^FQKUyer#&u|;mv%qr8VwclWfkv(7t_Q+Zf@`#Nv=|%EV-%ZESI*h3h?sSfT?1oAvRviHKU!Odd)tOMc}H~B!QafEbg`s$C7=e1zmK~heg3Q7$_^rM`RMw^dH)|K+CputH=qXk<>;t(Fr>_qP&<o;iNB@bKG`M>&Vd{n^vjpA-yLA{DaNCmJ08GMn~vgD?e((arx4tEWb*Uihva72+<G7$pno3!FO$64u0wX7n4U1BM3%Iuzor9J&t=FKrLF}Jr`20MPH=Ennh!BaSfR(`kCm$_SSDkah!ne^fwwFXG6EU>Pet+++|NB_yF~e#YT{}i<jWVJ@Na)mf0awUE1gF@5pe+EB$uuLhUhM!!#w=oJje9HH~|INV}}h0x#Ws^-OG(fM}&TzS7+bhZ4HM_t`9g;PTf_!b%jY!36`u!4*VwbE)mn`4(xBg<vcGQdVWWSuz1Oc889WEA8|S?ny3gxe{|u{Xq)NXR7*aXj9=55#5R0?vrcDLzNET!5kOz<EUm5Q6Z_l31WUWRE)wybgGy9{&&(O|K^C`)sgjQWpA1_oiVS?M4ijCcF;@78)phq-Ml**bSmnDAKfkvhWewkI+D$?`LgMk{6FPEnL0hrLWTTs)Z0|GIr71RZ)7f=&`gk~225EiE7dT3gpN)Sw>^i0;C5pQI`Z=j0Fce%!O5;6eI-Au4*3|o2q(;&xpfHjf2bF&NC#l+HYBPvqs&cJqik<Q{VwB`R_4ZTo8Sm%O~aIlRYhj(uQ@x2MbOvvF_SJlPUCFYoIvxAJr{IZ_~+G&DbwB-JJBtJ@5KnS{B#;Gxh}htD)IO2G-3nX4I6A*@i0haife%Bthi;BskaK=r*os!rO1@>q_+4#e9Hn4?oZ|UoW}suSQPe=1@ljDaTE~W;kLrqO$T>c0Kfg?lqP)QitP)mrhsN?3oE$_6$eON^l|gf`mJ-Z-Dx-H{AOPdi3U{E1;CkW#k!)JiC5Hubz?IsSnJcR&cT{PirK;unc&8V-=Soib)gKw3=a1&Tjs%#`J+2?15c5o82z6vwKh^I``X{CMTf7R4F*y+X>}}BtsUARBg$~{t>Unq|Gn}V{?>S@<7!B?2<tPBKS&9A6M{REWSlOJ5=GEJe2yGyu|eGD<Th_=@5Fhs!gO<kW-X8SG10emtvb>eQ>%a6i`;cSY&GT>aTmXk)<Yn6623FMwhR`<M*}%k0Aq5Ca{pAA{Ny{%D`sF1nYi((93S>m@x`ro3<?53>drLRHlju6?ygp8;i>4c`q4vi&NAq~o5#gDDAamY9lyKLAC+uS;$?#h)<`Ypy|IU6OSQR*s^!#0BJ$5nK}C|g&cX}}-vZvJdQl9<wy06r+AX=5^G<AT9b-)5CddJZP+;B_&a=0=Np6ZXb)1Ts`D@t4t4+bbwZ~bY@+v&SBAn~-Z^fx*<dHRcUK+4P)4u2l869!Ga`TM<#gT*-OFhk?#nUWy7(&WP6Zd3|Zl~QrK_6*h_0ihUM92~HAU_+~N;z@Yj63Pf#$WXrR9^`CvQK7qQaDj{TAoC2*QQZ5<9?90@j>0d;;kIdH%<?D<C;x<s36^%E7hu|oiK^&#%z4lE%dmNFhUlywO7{xa#2{hmaV}rD?SfcSX21(ByyDl#R91%8r;HZUMfn;mV3=uFtC7~!93YjjwZgo=@D_wOuyEaeD!Q9e{y#RL2Ha2lJXJ&d8QA#T~pekjN2<<Mw-xs^yGy$VjDu|^vmSV7s}mYOYanU=WWWVIM?mLf($BTl8j0o?zVU}&=TE6cR|0Xa);;)h*ckFg5rWCXm8{m5Q`?dafD&G*RMt`K27H*X-Dc~`m?JDc@OuQO>Zpo;qC4Br?ZAU1ISdQ`=h~Xqc#-5N}G?2$<(oo7uWjS?&TiwZqOm4jimXz+_H;-HUJ3jZKwFkL?W~w(7n+ulnks?N>L^}q45}VJ|}#Ok*M|@=^qZEajuWPeK&RnXyQAc8>T9sRd~Wpuu@B^UCidXJPhA|i=E3f{Pk*sBXU=7*H%zJB$!_sL@*1Ij+~CAxS~lPxa#x*x%OK!@GP321K<z|pbh>N<>MdZGzBlbe4Cds9H}iDhZEO4Ye*LrjEttK?G6!KHUAa+Pm{fB-E)ERtp_I&P6xu`${I8VS7W~`Mu(kA(?K!b2l;2oNXy(!V%U%0Zg-<KyYOY&0%QIw<!LN@OjY}lE>PtpTpee2L0`-<3*a_0o7ty(=e>=4T1d6beF6vaRr(-!p^B%^cAaWB`PAnKM2W<B4&jmrwBYHzDYA*rP_&ai)G@s4@9K%ZVh^AzehgYIC@gDwp<p++-~l(|#ofk~B0VL$*A1#4$gy*bEeIYPZrDDM0;NymF>Ig?LQh$}TkL#tW5@uua?6I-H?SHw!YJY%mN65PMMo}uKD;iwwoM^@x<42slRBypJnz_PxeUQ>Dm}ZL2|Pld>w!VTzUk=fz~uDEV@yJ+GNdfGx}aXdzCFS_mYLY%oRy3P);CB5sAl={?>GcarT^=liyz#EfkSrwXuIJ;f_?ZQ259#q@jeQo7TNWU?nUDLB*O5)5=1SU0g(B~S18sfxn~jlk?K~8;@8QHE>)^o=3W&quF5m}TQJA5jc0vNOqxd^D$TIkmaR9m;RKiExG;*IRVkdKI;_vCW9^1%A_+QW*_UY`q4wE8f|H9h!l({INc35UvVL02bx_TsQnrPzy+PqjmTt+)ITmg-pXPw2OsLm*gjKl4iD5jE#{{lX;`;^|0#f}yg-eErCFLNhJC-XI-1`0Rs)1#uJ&D2w>)&w&_#=syOj5OWIt9LpZ4?u!se5%(%_5hg&TVjgaL&NoNJt19!r#yB_Ke*s<U#@tNbePw%xfx`gRM@X^DBLFFfpcQZ6NaAY`-c!Ll-`DvTwS3Pc)c$to|({9$K>0_9I!L7BK@sU@(9m_y~d7kZP^|G{y1fmtRtwbcOSw`}}8;2TB6xADShRx9U0>xoap#Y5#7h(5gMP!4;{?ddOX2dYnIthNUT9#OdIU)-pAlwv}t=>7k!PM5k`?;Dc(8(ex6P6I#h`Tmx6#3S<%xA>6olV7<3dP3z-OS$|9Ry&qavb^gS?Mu=N<2~k|0*gG8FEw@t*h`1D5ALTmQl_IVY(l2YV9z7+7$qP?W{PVY<Vyp_#FG&x?F<Tz{(L9JzmOcic-zbPZ;T^n=tLbxNEst(+I7$;hRc6=^*Z~7nJzdS4s*~dcGfL{;eY<x8_G)SG^JY|CT8Q!g3UPaI4DcUsOv#i5XiobhD>*+F66EtfsjUiXsOk>D&T|r^bl4bR?_Aox;l8ppV^Kd)?3Ic*<vbF;B7=909(cr_D6bk7RObbvvnyS2bW=2A8mW6?B;4W0#x$n`D#(UFM5ok_S_3)5jo<9Obk#_#E=iu6$*+`XX|9;|{%v0XhHMJQO&T({yU&^ZRlKmNd?;dsc9pVnNoplA@yt0T{hej4HNCH<S_<9j)6MhR3#*OEKX7O4MjFRM-n={Xent`?45HS^<DN<pbaPsGVgU6#lJ|M$b_=@L)_{rz17z$Z<ee}kei6hHfICF})g@+o?iU|)uHb|T(1@0p&M1iTF|0Z8^A)3TViUJ%lf@y|x_6vC{(_MmZUcf%R;I6E|NCA9#c3m|aAJ0h_YS?3Xb8Jxiwy3cRYz;`3g0pOqaF@;C9(Lx%@WEY0}B^V!IlrS(S(lno$gS8BYEC0aJz4OhQjO9h6KmXMB!Ge^!my&E7K^F0Yp!CL+oY=?SgoPujN^@5GFas5(j=$zrhi#@NY2^ko`AIgro!iTdSd}7CbIFFIG5BBd0PSeY?(C5DVsgy&EVn*$jKx+N==Oye4edQf0&I$-moZMf~IC2OeGc<V-e~3=4Ta->pfK!glEeJ6#is*G^A8==(s2@B(;BSV(h`X7dgOG8$tLlX2T|5dABkmnaWKB@J%!)5h$TzQSO^eQ#C^hRL#isQ+IgXsHbiAoZhNw1Or)@87Rt(hd%!Db)f1+gL7HNW>~rI4x^+X=U{QCtx|lbtAU}@sKG=*f<b%^C38<ee{qUi%)$+2nXEF`!@zqA2R!rkzM7{gd?YB;3~e#eet01CouCvLxv;kQm28hzJBZyzjgy~?{?|!xI)bAVJJY-OxoA=>_{n4pkKtauy+wy;<X((W=57UsqYrzBZ6yz*HIA?kFdiy!!l>_>k`BP0vwd9hxXc#>N0;0s~W(X-@S^&YhL;$@qJZy-CsRhfqz}h>Y;R&NhS8!E;Yt#|6|Cu^3VdxKgeTF^78(??8bu*$I?d?1jOFPti(C;l3?JH*x`Z@vV0p^1X?7p{x<qBN8SDF78{xEPYm^YFbBX#N!^*6T_M}WH4Pa9dV=R@gRMehs008526V8Xxk?Nh`C&C^$=daeKe$5@l#i_L;ES0X9B*Jpq{=3Wlpi#I08cwpWGcl<#+p+xWSH@RH$PT&%cvI5UX9dT;NzmU84y6QNw5+fW+N;?3%?LeF!D30-K%_zjK%e^EqNmdkFI1Kb0rutaLV(%u@6qs;uRR#O|gAoo^o*PYJb`BTFMHqB`LD3YGOj<0CXjEwAlz%Jg3>Vrbw%}@AMD}5h{?4W2@9F3{M%kAG2d6bEgCq3gL%xNK5M@a=Mw+Qy6E+hEri#5O)5jI3qmHU_I3G6C@qz$54QN6j2i5`9&y-9i>FG@c^-nuL(RM8Ruw2YdHco<XFyji%u|1<VA@4#tgr|F-~Pq1Jl2v`N3?07LI|b!D_@=;p2yWlQp?z&QhYBkoxaoJR*Wa6^x+#NC6egNhgJh&*;6(rPlpB$l#J${F5zl4h}n4+dws+8Wxvml?IPG`hY?E;9k0rb8|EmBw=WPbzGHCnAfG#Jp*o^8HVGi&rv!V{R4b<+5zWxWR*HiT;IB*R>?4e=`OjjLWiUPVFZkfRuS&)6g?^;MvxSNq#BlyK$@72e<!)XC#FQC*l*5D5EEs2hE^BdHfj#b5Rb4{w=+ZzXnenj@hIg2GFQk7$WX4*T=cSD=2Qz1DJh?dXgN42!>y1$fq!;+@Opg{g3d`fG#kH7!ry%RrI2gX4dgyFV_9G>)|N+C3iT9E{1^&L@$QtHihKz}#dvxVuhEJ@+@*fW4lRQ6j@{)v9l*je^A2iZh(Rwdh-VY*9M8}4-^`DJZfiUs&PjZ1E&t53&|+vUI$-KI4<^Peu@YsyntR9&ClZYx)+d61iz9>o`5QwKjxyBvfy<^c&JT|9y5c}2n+Yh`7}|Yw1WjD5SWnbYtXP1#r4BV_kPdtR$OgvSyJ>^OP0HwB$npo~4g*Rx9HlP5pS@;hLC>0BGUH(RWoladeKs3Y!P5rk-$3T=6c@E>>U9Kq{1Osez#g<*X9aU{Er*4FlR55t_KCw@E4h6ZH$I+_`;_9ngssP^TJ0*vST~ph6ll$wQ1WXc3eziq3;<TST^t<I-#j}N#$`xUlHNGZNyY*YQVm?D#H5xg=c)VUnTYD{fw_e4Q{g~bgF!^Jpz@wIE@t}>bEPPsV(Z#YU|T}~vY4K?_auSs2-T$brw$zpL+S{VISOsw%DZd}aUP49PgZ1t3He5&LGrnZTH;KtP?LfmR?Czzs8C&GyMJC2ACW0AXAX77t8T~Mzl1F{t~4%kk!Hh17p}S>cWqJ)bM@Z~chbOX(R1%{awB1bdTD;=;-nHf;)6rVCBVzp%^Ug&YOjCR$TJqk>7{H_V7$W~V{%e0`F(Pa)u)hRFfM-dib_o0TM;NzTJYwT@PlK9$(9qj)A~4JvcPr3)vtv=8y^&dU%C_gG?8%A{R=4wL1L4eZr;RrQW(cww~ITOWe(#s9kf^>!XobgZN@%U?4tKBy4QeUwCV~E83$YwJw^=9E5hv;LiS*+DFSEYTx?|a6`^sW5nfhD1%=-!^cRY8J>7zJ^|_<PK#6i3O*hD-@?@p=)yPP>EY_bqIbhcj2<2{mwMH+D$aB6a7RZ|9NxL0(QZZdjbxjdRCsK{v8Tts>Jn9>7Q^POUE!!AoAU9ql<B>)4P*qEV;rDLXZuR$>1G%t+$%LK|hpF;cU4GhCh&|v6<|0Usdl-xI(b}T!<;3FfDs?)?fYmW8p0(5WY5_Gvt4_%tVIB@2l7C6b$lVTc1O_s#Vh9&Xq1s_58H84k30R$yjAt}l6QV`J8$m9yf!x^l;slNn`^fJ9u9+ckW{c)Vd(vaRqx~5V;{a?B?>PJq&Xe$^j=~-U+phv<!tbk4gZ3Ks|I)5TA)Gc}3tnUfNv-p}(L!2nCD!JEql7q}YkUCiA`<TNp+|t=ZcE%~>&Ua9A8ZD_fkWX}We{BN-Kpe=g5ChIK6C{N21`7QuS0$F`i@1HeY`?&=3YQcceN!N_b_Vf-LT~xHfnrT>ddNqz5Udx22t*}+)d<<u~VWX>_~{G=mzLgl2E)HyNr*0ldyHgbbVw2oa~ATD-NqdIJ478H=AXQ&$|a)>k$5Knbe!Zg^Qc0a&z$}$xDdf|A8MNs%euI_GJy~>P*%cQ(EA(v<r_;q)PX<qSpET9QEMSZJ3>@y<EXb?(*_n&oERY>Y&*;H92-PXN^c>VBRYxzaLsbM<_PG3zBstTlIGy#)7$GKFz7k5P~vFV{oMZG+m_oqQ{d}J7RZpif6DtLa<){`<LiL!Mw-??6=X>$rx>`6J1cg*@ZL?Rnr%Zb#xnhl6md2nAkq$PTS!38NmVWB0OK*9z3Iz_4{hZXz`RqivdXI2Uiqtv#L@)iV5?UNYE<<cnMidjuc*6-gKhO>@SSk1zz`ofy}RVVchbzAKh4cTBv|sGNv@Fz7-Vt6hEOt-mNgdo38qK3?sY{gMk}Dgy_+C?fS4B@X&g$HTNn`pA$@kOl>Y<^}zUiCp>58iFX*FHSh;6He_d&$SbnmoUDZISh9T9tWMUIu=ozB>|yI|FxH(M^`^^%R!gP}RO!Xatc$EcVeWK!yTWXvPo146Jfv=0D-0|wXCo{wfqG|xd;}|LA<?;ifOpgbP<bro^wL?^rW4>bn=t!!=f487R~NB*^fD+K1hFouGXzbl7Dv?%3OVTdCWNX2UpABXkHqk0rm02))~Adp2NW38Iw<D0bbr|aGh=a?>zAfU!i`U?!B;}A%)tfsBCVj1`Q5dbit<mKLEtA2G74v10={m^#IpOH^<$Rz^phbRnE0!na~Tu(`N2oK!ifrAMM7_8rts#{MZvAiCH?d-;V61Otv5G6m$PL(!Tm71qh4`qaCkE+*nkFc_cl^EsfvUWBcx)w9jmWOneLPQEe5?Q^R~JXzI|u36e-ZB;#qT)bA?Y=U-!+Ejy>`ih@XTxhajtM3I!3kooc4hA`jzjOs_{A(*R|d+3tH`z?1v90F3$QwZ`~kh}jYGXN3SatN4rACkm{)0Y(w_pu9Q`4vIqYXmRqE5jai=U|mx<e)~2<fo3f~Ccps)2YB#$;j-gwG^-a6gi0Jx2%@kT$pdq6JEam(eBxXdJM8MOHx8gwvk8X48Tu=6ZG%L>$Xr8*sC;3o4Lje$gwER(D($_IVBSjA+{})th)0UHCCO4MH=W+TVE_z<RjGv2TWyWrs)(Er<xf>ZqW?{8A`Chs3Gzpb#eSCq5K$G2)DxslF>_<ewWqPJ&r1CkAvy+UoI)>=6@H^J*2Xn<P$V7sV7zRq9_A{2_niv8JxPy}J8quJ8hSW8TYyGjgCjFIj}QOF4^nvVQP3^`3_BwMCTIZSAk{Y^ayC`tT1>@Fak!P80tRJpsIa}%>i*~$llGK;!gG{5wtz~y1_KwWBYTNCUO9sUqn8j6JUTYr_`u#Pbfdb`+}&Y0kzk*C_5SJbbq?Im5JFS^DjO6Birh{RGij0QaGu{)2mED6CX{+PgZ;%86Hc6h!=03zn`6{h95MSu4eA2Nya;>@8M_gu`${K<16aK41XZ+&reM#T+59)r`{oy0kvhR-<{!T#Wu6y7Juzw29+n(T>!3!STyPzX(VF!id`m`^gfq`8_*~K1xFn-=<Tc8s%3@58Vi4en#ZgfHpT)>}Y@`Sm|5srt&6}eJ^|Nc*jK_2+x;w|nW*q-MGm0Ys2Xpde+0pYVm8KBwzi^iCr4!xK8c?gHeH^~)QeQ)CjHD=L3zxLkys|l;=r2uDw2W<EeE)iX&m+|*?!tVk|BhIyK5eImjt+xWfQwpa{=x1*-ZEg8E;ztu^P+Lyb$N5>a|1QzHVNj@;RQ{x)|#c|GD)ly5iqKwnS&W_j|0LZ{O25RkCim1UP=++2=_J(IU2;y6$)_v&DXecZd6(8e3`G|_musMNL=*RkuIS>ZMPrG+O!qAeISo%>}x~Y)5wiDJ-jx4*Z^09$<Js>U`;HpWK|q;)84V1A`@~~XMo&l)txhz-D?Nz;AE+tk@|3Gx>tj{{Z8w^;Aj)BDt%IHos`K;2E<V(Jk|2rd%Zk~gbsqp!ed!^@yg;!NAht@nvH(yx^WC1F>azOmhZl!BP74H%-T?$V9INa^&6os*Oir159@fd_{7MNS^vmLuw&;QK&Tq`>sWDpBh<ESj{=Q-)LSbw@r!8|%I89x2@<V-l3!DP-UbnxF^{INO^fufK=r^Bs)l7PNAnbtJV`F>(lqgdzX$Wr@|x5}sliNc)P-=$pMb26f1};}XM|ZY#+HwfP^!#qf(dnbSLIRY;jmfb(*GhX?3O{jxqR@sdPqmOK~b&BS6sseN_rQ2=X)|G6tIpP>aFb7)*W=T>>{3mT!a`xEi(QULz#Zzh`mg@jUY0_90_&D2aiCdS4fU1hBH*{s{Z9A!Os-66+teH2UbrUwhx{`aS`9W`rDX0b~Mfo-bmww2pjzkDR8lK5$}aoQo3-Lh+WrU#lWR7y!>52<S!l2)IuOy=-@2)^zbFXowcn_JSWb~VU%~cpaorKltjsN=?}af|8njL5=%JmuKNGjq9r)V1B!zpVCI&LBw6n=!c=wYFNwK(^nmOaUp-<bq;SK%MhRDPG$phw3fB7)0gES#`Vnc~-C&a@kYCsycMCf}-g)aw6cjMJ_lti6Vx*=9+GWC3g?iWYXt8D}vvIahd5@a=&gJ!PNC0-zgsKb52-Y(t)PUpBNb`jR#t6#DQVM~BWLh^RUmS0Zb$?o;M>nc();efSQqE&x=UWAS<CNUu<1^qYXvXKEYAK__f<Vkpo>uvQyb9=hN{9ni3GwCR1h>aI{``)*uI+ISVhwc&XAk#cm4*3F;%K7O2K*r&N~2|!ImIGg#qP7KCVWtwq4A`HlTTB2OEPt|Jv;+b9uQ)=G0B*?xe9Q}TB?N!u9Wj2bk#J%K~i)uW;d+QX`{THCWuJqyTEG9(8*QkUSj%Hxk|zqYxDlHv3&u=a@l42a1^QygA2-pEcC5W^DxRAU7ySRJ>PRb;-A{Jgbd}c2#RPMSYerme@yZv`LY2@#mUZ`0YvOokFveYdyPou7*X@q4z00-d?RjS+6pMW9Pmn^Alq2R^=Qtg2Th${pVP+iZAYS26EgxnJLwp3Y$6Yw!+-i^&;M_7;ZG;$a>n&?tY;jU=OJP*H*9D6mjt4FeRsMwq(r2+)j8!=IE3G-EqGM_BOJMV9!Rx6ZgDYkUTgO*s-{&bg3;cYN0LLx<%h7hfLNGPFCaC;8StG8#(Kpd2KF|66ebiY*n>S_X>cP=+6MpX$h+;nOVS~+DBgxC*Av~?Q;x{5alyxJ$IbPa*zMV?mzwfMge7~mF%5&GRV)cg7?0F(7*plxV4`KQFI>eeoB`lU)Q@)X?~wt5h9Hs6hf=N82sgXYmS6=a*VbFH+(EpvH+E6<^34Cb=(@qyf<w*9tGD`CaYZ#6k`4JBGm#6VN{SnR1bo0KWaI3-&2fm;#%}9`wNr=J4$KXv&#*0}Dy!Gh9;*>Pf!M89g@&uLkXWnIzE~5*h+2bMOpGS<r*L;5sI56u{A;fW4odVN3CV<7H*}#vqoPW6N}G=?w%^RH7JKSko);tHqljhVgoZ{@qG9FwtsFUY5dz=7Qfkp<=TaW(qWzQsdP^dk+iXDTs4=Me<nK~d_+@jHy}*pLV<ni>R8^1*J(peliSC-@j^w0V)R0p+kDsZigjY2?Qgq@4Y<c@dqabul+KnQ-n7HobNLyo<LEAB`*&#?~3(pCIZj$CSd(zU+>d!$K{|?iZU!UH(V~P;vE<C08Qn-3N7rHz#Y{d=?Lw8XCt?L{9P<vG`T{?%)1nur0ux;u=Lq89Z{#Z`Y0m_g@XB@s(MJu1Lu+z9<Om!5tu|qetgUsL{4(OLsLfdd(=V-~u{W@Z%qJS>p%BE<*04o3LH@Qv%uE7>;yX4W(O%we`EUN27#pgS2+aAuAYqO2sdrO1d>?x=N+7Pqr;nv2>M}N@JfwOS@9Ztm;+pJ_iMJB%``{}%O6!no%F89Xdl19DBBm|RFJhy$JxlUr}bXK3H9NovSH>&dI-Y>YOGnGxHXGnOO@X1CAb&UhyDEAy2b)50hN(uoUzQmh!*0P2ed!ZRE*WRk|uS?(#p26ckcV%{oa=D6qc=m$mb;sLem-_VyxGsDJvg`{azS4*>$vhIg19I4ZDQ_|C^f)IFC1mduR>?8d(qX%M`~Dq2)SY6h?-jX6BnA)gmi^q>s&N!pe;}q}<<W0<<|>K@Q1Dw@b|GIpj{f2A@z5zFY+{yMtKpE>?<2Y<agWDL2VRcmvo&GUfZU#@nV6>Er|<4$wc;e#{aRUo2VTP})G{YOtCF&R<uOen3p9d-mjvkKsDXm`1KbutQ0z^@oRzi_*<5FizTr~;?_`gUv$^mQU{`}RjnUJiLCMmcXuF|SOSa_2>~XCIRvB$lO3+^W%9NQxavZHZ+7es|cPjDSCYd;SnP?4xQ8mB079WKoIq&2eFZ#G)ob3a)BZq-yQyv)+Qy1xM2@wE*x$Pesnh2hScM#0h)j&L#SoE#kT#h6kjg96$oOX?#Z>&be_<V5w%G>CXdJ(H$SRCf2C=^T~s1uL^u~yO|RPS+su1_~b2oc|8>W<Rq(~Y)Q>Zk>;;G8ykWs2OZ!U7K6;L$UhCiVv8JI5MI{wBTyZE&Ds>Xw8p_b%+<1{76NJ`!7@;<&WOnW#vNAvYNew&MuDRox6sH>G_s{|cT<TW&)97{HUvCY3HK)w+Nqo_3l=V{F<WD`EjWtDSxvi2bjIm36SLAO7Rt-t|ZIt(10oV4kRWxB%h>dr`;;3MW}?P-A#hSOx2MS_wT5n{kPsXTezD($LiVZ_m)B7{y{ujZ|&WlvwMx{AoQGcR;z;Sw1v?j{%(uz=)C@$KSQV?<=6ccqVf0HaB7`56VTqim5ei3+LARh!44^mEI9KQ?iO<kvE<$a$!8?M*Eka%hKSk2=}h^Fi_)p?jLG+RNzIdSnvKn39HnJe?oiriW-Pn5RF5ly3q{2<V2>66d2nW41vq=-SQZt6`isT`O4J5q72YAr3+Mew50W}Df>{~!`!<6j>ITjr<u3AfFubERC9tclSvK&WIWp!55ZY&^@;2yv!H=1SLf=M8~n%KqLaxNQt}+S(xC={iXf#U6wpcRPbQ8|$V*Ajegw+tYoZ>8@eIdg-|c5Bf!7nWbqP<pq{4ZrMRL>p%v#3SzGY`oMXd{J^k=WKpQDz(K|wsXc`?W&jkoO9Eu5%&BGq&6Gq(bqWhF^u-1db=5RIa>XABMtuOz^YWbIGjo2I~GP_@}h`WVm=x$E4f;^m<+`!1B8l0TTuO9Iqj<hj_Ob^(EcXww+Pp{;0drj_xIK~buPxig(fVgQkgaQIJMw*mjx&QV$kaPQm2hxj;P13^kjw70dQ^EIh?H%dPKl~Cc$W{WBp2#-<A?GvQvN(2#m?f0blLL7x7MKypv#c=e%=rscJNO4G!1%k3BqNv*e(D>x(JxfqO+pn`0wp{ze?G3X{hZooz+0@*E3m>b4*$w*rjBPm_`;GuQVGtqyL&aneO5t{7d=%yonQaHe))cbF7%wdsnfq%T$R!X0WgC;7N1~-(WF6I_jl+AZy|17nlj}5#w&$oI0zuu`RUUPvK>+JYOc;cu8|+i#yDOJwtO0pcF^bQj?n{j@1X=e>GQswPb$9rFu{N_tH=;msvwh)3^7Bs&+P7+Yz&x6SKQE^nU{+0>o5R%V*;+o#w_s<ypI>nz>V}D=()-zuOEhF0!x)GRdFomPZx@r<eMJ!QFEL8x^}WO{wxu2qEhftWE%pI2H0n>}jt2cvxhan1pcjRz26J&m_yy;wB7g)Z8uSv&Bv2uCA`T`ZP<x6r`y5D_(l>ACeHiwsolEyZm=0m${JD1Qhonb{9j(ydx?bFTu|ZQfxoIV<oQ(P*(VkGQ^+Rn~Z^A{QE|8%`)s#-x37KA<E@x4&r6)Icy5~!bv5}F9G_etu4H-6Sbb6l&k|K$2@ccb4YCu7Ru)?5i%XfKaW`2O{olxK<6YJ?l6o6n%4h1fwTtK_ypTF75kuv`OS0WEE0*W_+Fg9SJ*&G9_RmI;BJzI?$KFvYyTFI1hgTD(KTx+Bt%@@=)PS~MXVuR8|EcAh;s0~Z66l3UckW+&pYOr#~Dv1rF)nEqXWJHGCikQY$2w`tgHB&>~ne{G7;SZKMDc2%Uih`uzZudv=JO(TU{L=>(=qjxBX?U+G9i@#44B5##YX7dI>{s$u!=!5+Qs1j<n9B!>7+3R9Z2qAy#p0jxFufk_iY2elI_x&yq&G=2*b3~p`1}(%m=E!MOjiKDmHHm6soyNUh#EnY+l)AW%DHMQsY!Km_{4~5`)EXzw`d)O)-71rS(&gNQ)NT5Daj*}BWrYh2E|*8M2NR)Qlle@_`kTg&<xIQ4+y?AY=&eMEn~eSRwUF9N>t$&neXAss|&H*nlosk#|<<NN*U}#=+Fa5po4{fouHfEE#tv{c{_cQr2b(YNpJIKvDwjlvCM78u^Sy~w?NM?cad<V!z~?viY}gB$#owIA=f4svYcF)n>H-EcW%lah|!tBVU8r(NN+oOB(^&vSwwvH>LY8}2xFPfoxChq_4Eh;>*T|xIM2(0%#N~I0?(qUoh*T52w^=&v>|B_xve!~X{#gh8AgBUAY}ts1~;>?vZ0V*RUSz$>5#Xgt_?%#d^1#zccBz+q<;@InAVT!Ad-*N*;wd$bu%Xj0QuND@a4LdP=S7@mpiP7j$$R{^&?J$45MnnrUqWE2K|IDBx*Va*uO)%y=!x0VUv|P#R9Gmc(EO5Mkq=`;5OAUF`1TM6zoV)Yw9PMBOs5v0-nqG2LyjyNJWmQ5ftqw<ym5&FfAVis>_Jp3+2<9)}T3zCKul4(NGEJiX9*$#DglH=R+f!wW(cN%ry5PNf3MHgY8x?XZB0Q_8i}`rSF)UR5Uvcnh5mGA1_G)$_1CbFh92F!?Q+?;e+&Q#w>*8fdkjzCLGZF9q+$$v@^|8Pm%%5*waBl&K7ElW@*n0mZ@q|acUk0IF?J%9IH%dq%G1q92HIS2McX=mI45TY(9>Pv+23iM2oEJ51%Fk-fEywSHP{o+8hdXLh;%&v#XtCvH+F;O7W!(V5hu#$P5`$?q4y>`?@ipx@{wDNX0@rZkIJ==(=WW^`s0wP)X-K-t?w*T;*uRLET=4$A$@xI6TvsR0`W~mgM6-w#vG}Eph_LUOfq9tZ`3YB(F^37x<wKZCp~w$8FX2%K@rGp6%4pfCf>O=5lan76_;p*25~W=fUbMBiDM1SGV#9YxKn(-lQ7bNlu)#WvM&+x`~k^Ri)2-6+1g4=~6ng9N4GYKvH}n2V&F=97U=|T@<0LzA0zoL~}k2qCf?;4gxIcDzVT#^PMJLUz3P5!Q;<?h{HM%=K5?E(e-pm6=m1H=?dr64SbZnMc$F@>Z{%F`{2mNd*zwxVg!KomK&Jkq?2j4Rm2yIo8FmOC;vJUT?sN}m3Acb?WQ|FWVgU@(HZKGo42drYC|&`JWf>;^th&|(Nu_U0cqOlo)}nq<F6U18DN+encDzJMDF!D^-g7umKRZHEia%EoX^Dd;1Xrfz_|cr$?gl}et}9h1C?r(By{4B;S>TmHqZCz8eF_ZI->!ajbK1Cqww#I6oix$C+!NsiDXOt@BN+sAD{=d;xxZb6dvQ4LS4I13qY#Y1EPhIUnqNX3&NO7fAZn*t!?QEl_;A_%W(1XLg76V5p4cSi}KLg2vF>K_X_GkOIL&m)he>6F?oqF-7W?n2-lFp%CphU9UXb@<7MkBApf;<{JYm#Ub8IcFxMeE#=Y*)jX)B*#l`+|D{SPQN}!GtSwEb@F=8D#U4BlTAjtBi@@eCs@n3deFiHBdz(hUd@6CI1|BYmuv4AK80*>39-rq&4OMw+ATR;{|w$NaM#L8=QN<}wnx2~OPfJ`>{{t)JrK~BAK`yi|_XM8LnC0~>axUe;xkM-%1%vSb`M0JfbnK;FFalx3l8*DpK{bl{Y@Uul<{r8zuR52S%MnMB7V1;=WF9=k>z{#l+Cw<|k(U}Y8Q}Tm%$Z|6u&Ikg?@1_HCvwJ&8fRZ>bGo=Y@y?wfQ|Nljx5i`Ltq$-N^|9l{gqY~qNp2GUoWty?mX7q3|cti^5vcS^kv7!}AF4*0SE>Kp8rNIsxX_9x<Hy{j4DinmPtLmP`0*wlGHzh}-4#J3&5lZyTb5_*{Kt5pg!>CFz`hi&jf*tlihaUEf%r@V7jHigIPL%?TGzwlpt_08jsX|4NDDZx&i8&)&2`WFR985zDw2`cKU<4>45~Pb8Zem~;*`5L2$wanblEyF|MQswJHWmpIB@pZAc%jpA^c8d>YsaYyyV}e?F>y&hWSLn)yJEdK^MuOS+vmWed3{7i!5y9e@-7<mBixFHetmt$%B!O=7a%?zIg;G>Fef`hdAKi1^W>2ljE2M+Gu-9Tq|Z|y+t(=vGWTqX*ew!R9es~xXa$cy;TNal3`;~}6YjoEe$NAW;IU{bt;6%RHQlue0!eO5>b#zj2UR<Q5!&?xMXnp}rf%^;g3&l=d3BnJqYUTIxaU4m>i2axgFR~{+eY6t0G>LU{;jcLR81z4sQxGNmO_bq>=Bxx%{P!q^%Fs4qDM#SKg2Pk6&ZI5{ZA?Kjh4Cv1%0S&4xdy)@j*53kLp$}+T{2HsMyee)rZ9Bsl7(0*|0N>h8zJH)mqy2mdW_Cw&55e%0dDz*-dJ~J}lcc6P%g;0!WbfpaY<oVt06G5Fir{Z*0(LnGJGUbOcJ85p5YXM@Rm9*alguw>^#tc?xH>%*GsFctJuODEA8f(*!|qV!%tPSA`~9kQHS0*R~5%0$?-fel#ev3)OSKzw`j{DR00w!VZ5pGlr$pAomKuz?B9`rYIh<Y>>VeL}02ljrQ?tqhwCMfJkH>k}u?b6?DMDmOBl}0dk~4J32=9xI+d?X{^qbh<Pi(cvCS!gkH*|YrIJp5(QfE!%r7^h|m%o=pJt^c35JsOI4#A)P<Rr9JVDdgcd}q=V*HYZdvmyt7)C!S0QCC#c0!{J32S6*u_5SbPvpUFf$U=M;J_y3*!b_r0^mYE<L&R@DxyOz6BMFLhWq~^|!*fKs;{`l|mUy#XDasDy>6ilTtP|$kRVR^X0&~Z5`A`<^C~P%v13*r2E1?6{bsIUR#jO&|@o|*0eKT)kxk6H*HHJ`XJsl>kDtypBzwm*X$4q*sv-n=Z0H0T)|fPuKm6sl*Cmvl7g^S3SxM&xyGqRN<3glZBMHfhBj1;4=jffk4<T*43HIQ!?Bk*N;gF|y+%gpZ`@PXHE{0|w#8uK0<pj>zL>82ZAcVLtjMcjo5WOt7e1_`n;@K@-~XsRxc!8@AP3bm_)p{l8Ml8tIe3VrugpbQ9L7`@{&hft>{u;qAQQrAS^c{X#9tAz8<n!yPt8dQlStZne;|{ED%2w8Yb#ctM#r?C2c+8IORN#X>K2ODQ!g)dsYq-_G(e*~2v{N_7l4}W!b_M#jhm30WVV>>l4t~dXd4>gnH6<F!nLXjKOoJ*VA1L%B)LzYNUzVvCmjjU1?IwojV5J^t|ay^V+?T2`B_Qhxv_pptS}P_o>+L3G_6u*_ww3BX$zKHs>jRBA2M=S?maw$L(z}0q7U2C!HNp5C_3o~)+!5X<JyyWNA!sA_;s_mj`Fi&#Km)jcv%Q-yj#f?v|iGDhQ1(_x6ZVl8sRN3A_)9h^A3Z)$87eHzHGV>uE2LDx*BCp7i%k0PajRC3ivP(b9JqaoX|uDY3Vjy>9vf)wmbAV$4jcGsAg6O!44_}m2y0vxcx(42EZeX-l@gpEpj7K(r2>2rPO+b!`<8a+m&>@i-JCPFJO$33En~vMp``K^DJUrWmvXIz<tr1uzG@0e&c3Wun6nQ{;;tkTo|2+Euq+_>5Hzdk3_7%AH(n*=^#90qY@KNF>rV%E2R;;x7WQw*H(=|lO)-3N>QvmHtRRV<=RH%2IE)7s6H{<IbVANjGPLRjnazHLm_cZU^|NizceTj?;$Tar(B+Regm`zmi1fO8L;W6>f%0Qm>otyiGhg;Y&v~oC;MY;2Px|#{sk&cnJS6EfXgrkON9JHEe@h)G3;KwPb5$itzYJ*)Z4QW<9CPBkV2d!dt_R?NJ~*>TASwd-Gn=Wl*P6K#Ve@;z^$00;H%!lku<NBKnkwhwl!s8WYNl&^{WMVaKG&*pAoyF8&U+hJyb{pW~0geLD{6eJVKT$n5nT{Pe&SoIgVE6)G_5(-RgWd6V36$CTX;gf1>OvJWW6c8DdpYwy43Et_8M^6+Mk6VCKv7(KYjh`;jH9_ki&sE(1jJN!kU6tlS&C*%{=$_i#a3ym}<x|IKpWhejZds;w2Je>#a+x27exT_>gRT&YH41)AdZ5t>d<Y+4vo?<g(S$28IpuR9X<vsknk2C=C4eEIOGL}5pMHkBTDA4hvCP*LkUf`O?iKs@A@)5mT#062PnEA@;}b%<^-B0J#LRm|vCwN}h4))zq$J*w(OgZFvT);;|>BAto2iHCyz!)u6tdgDKTIX&V;Zp`^60*d(MvV5c$wFC}9O{1B>x2W9WGS>O(l)rErwGh+xSXs)G$nL<&bYv5>KMZ6Npto*W!{CYz>}V-@sG;oPr53VLHtgH7VD{#u2}Ri|guJ_{bO|EtpatgyT!cD?(}jT)CYDeq$t|y(F7hO(v@(vcN@9#m%3A|4G-j#_Z8j_~3`wSyVocQC#vzS|1-ELv5+u-<1*WWDAfR+qaq}?jsmIv=K?t;oK)q7n=R=NUMIz!+e|o6$fUm~|iL-p%$(Hprm@A$k0&2)^<`qkI^F_tc;5}Z73~ll#%RL68W-Zcl+!BqR(Mnae4zX&avz^ga$RUnV2<igzkB6-8o!5))>9Si1C$j-F^`FPGmECY_tDQ5GHe0LOCvL+%6ZB}l?lf~9AGb+{KS0T>csB1&5T{GIH-GVNzX2rlD{YIoOCwu3kGq7kMlSB^^;r|T7lqi<9BbVj?5$u4870x=Jx_7XT9jqBIeXM*xU1_!^n%7Dvn%r%recYb<FfV%O=(f35jwisGv<zkB>y2FZ)TJ|={_QR%+f}pSM`5&|9sJk*{DJ;5A{ALzq*{1v-!KjHv`UkFp+MW6-@W2771y!J=xT%A;x>lmz?9TkWDBfL9kuKI#UkvSyTM|_64~C=-<RVnNV0}LV{l6+-1qC07A0K|1A$4SZ?17IgJnkiA@eIx#OqYvzdLjK=WwOtog}72C|NM2_$3Rlcu#CcGuTA8@AI?0|w*VV<$!`ktUj2FOZa0z!bhqBZzC`*vWgcV6nYu9$VuTE;xOkni@P@oLG%wR1aizC4BvVy#h`5X%(?uB`I-l7QKTA<6>X->|ags$I$K#VD$Qtg6Nxk6sjTa+41gr9Ckp;RGw!hO!VH%ca>1AvXV@9_bIT1fjk&Vu%PM^uv<Jb78s-U_;>wEY|d+^JAU^Dq!u{+Fv830x=}H|K@9}x1xl!EyfcDGZ!RIUwv|bN0lK8{msNfxblo2+ntS40rZls>$_J27YqzRk+O-w-jXUpIrGQ>CTx1!wX-P{in1BjdYe`XU*eoMAIO(YS`>+7Cv7y6S*D=_l@KH`L5NDOR*pIf*J0Q^{D9cPhX9$|D@-5vVio9F|NB0kc)nz|S$*K6<lA#}J_Hm}!;hc>GCBT27hqepYMP-BFKjP%_$vgA;Bx-nXnbCB{KpJP1F`^BMfCQVU{=weHZyXx~(67eK!9(WUd5yNujWzIqmTQejQ(;8ugOy){^=M*WXZ{$@nEARTS-`m6kAr}weQH>&ir5g7x8>pEF{m?x-c%jJp?8(5sJTH65wJ-&S)(hd>qp4b2>~x5nUzNRR$}>x*esm?@CW)E&RUYkSgs<T?<jJ<2}Uy~+KYEjYQrts#{=gN<ePO_1Khc0$A_%Xb?rbyQR(mHbvodK37N@v6#JNfSrVCiU4TPQ+E|qCCOHRn>i%I<nk(x!5%WCC&~2#|#rop+4hquDXW;z5y|x{je;!UA)wBO{^b4QIxphDYHSh<{t+{jW=!GGuo>qlXKvxJWr8nKz&+5QPJS0rWta2_Pvx#Bqeby{00Z=^EZm4qq8kVv`0tyKcY>jJ%nuQrDw~r}@YEWDG2$Qk}BjFv7lP{vAp;)ddrCOk0F-%n|)(rl%bkZ;cRj0d(+yV(CfX*IZ&9HO;&pVOsR6Dio4~@6+=lqCIq|G!&iW16n6?9B<_{sc$@!gxMm^jtVoGK6ij<j#BN@QHWsH{eLes=c?T1iS;-psIvMkVz3{?K;B+NIzD3S@!vpY+&gh)@iZPDpe`sL+#?n&3s{M;Pg5bYL9c6h+Ob6Mm=aFj8V|xXNS4KvZ-3BvTd(&nr)9$yP%G3qhp#K)*}_oGBXPQX!7hoO}iYZ}5GpxR7njvldoouOU!xD!pt8crmJT6DSB-p~HGLyvDQ6J(ukctAil1^JQ<lk;`~yEJL79QYp^jwC4v$<#;cqau~Ap)$P61bO=Xuw4u`{fe>s@V0)R%FIx?sD0X{2S@v5#(R+ohv#7MRRnN73;J4?Nv<)UzG`*mwmB?s}4Kn+*odg_s1p<WMK$%~IgGlDr2EFvjC(#&a$4FR*|6M>0EbV(kUPlgTMSHkWhE9rnaJu}X9U>)_t|286Cu5XGmQqww?jlb`{Davu^?{72Iapp4p67vzf&n7T){UE%4Oy1JW`MiCspxv(#|Yr1)xbPsk02+8qT)|nNzVUpTy@*y?xAfdr=_HI{9Y_%Az_K2IC2-O)Dn0r;f@1&AlJ~-OUf>=pbJ^8xZI0KpO&2{xQugyPbGJJGxXfrNx<RxT*TmS%crD=M;}EQe#ykZh)u>#26qG0=rdWVim0B(&Y>QP7_F(!;T<Jol=GYezvE_ix`?x<C67g&*JL!yMFGAvf`tNJ)!vxCygCH>MH{-X@<^SQ&d6a(IW(=Qug-5Yc@T$+>BncO($OpglO=qHJ}KNrYX5?9FCJ)9Y>Dodpya%p#4dSUcBd?Bt<blyAJGo9vs>uQw}u!omkoeNd6RH25Komcj7E`lW>t#<o<cYUSbY|IMb+iA?zUgz|E;o%4kKa)E-*Zp=~X7w6smAV%NzjeM|Y=zK-6It|2r4ua&=7Qg>TUOg^{c#g|gu92XLYgwW6fPQq0t^w1kXh3N#9P8to?CjHczt5hXR@!-qv|J@IRIU&eZTZ!Uk#Svl&~FmnVGM9C1TK(rA_QZLYe#bw~2`aBNvn{C&p(KOOkpi-oXe3DFf`ewK)*t+1Nn6>SS)WMS5sfc+q06<gS!@HRCQt9rGhIn~oH0X7UkJt^pFg8j66ru$H6BTAdo-jfn%NoQaSXj7QsnF^HW%X}=Gh@hdgSH1Hc|=UaK$)Y<eIy0&QY%=?4Vn^_KF>c!W1@4!Xa}zb9v<QtH_WCZB+Le8LFlmq1e7#sbtbK@qij_lsYdWE5SwcTqmNc{78wRT!6u+TxsqAJ-z=0ek~j}$Gd8i(>?`Fhk_6tmW*+>_llP&vVkIqzHnc;rVC6L;WoWtBAwVGvIxHKbu`~lCWtP+u1mYMrE=((rktoR%nrU{3F?mVr(k|j6%&V55fyWu9L&6TeaXtZh-8yWAoKA0yYEcv9gH~WH+Zr%cq<A1+=EwZ**l<&T^Or9Wd#_<$Y)Ot<j@mJ5cA?n7?5yn|r7=qAWVqnTTs5epX3qgcI#iIrhFM%cz|d+3AP%o<#7E(j!K)%ZpzWij5{9y=jW*Y^w51cMqh(wTZ!?)Df%sW2lYLpg?=^hK6IT+516Og#(alTvU@dH+nN|tlkQSqD&6MSy=y?w_G~p%RZ|9Hj^Ny;L4DqJ=k?E0Z91fRImn@T@uYIZ9pCjypQ(mw(R!HRk%KyOhIeg5^*{uIWdD@iWh(vy&aP{fILT`=_d(**c!jWx6U#LEZ*o#?VStz93=N(_;!(|soi<l?-2$2{FszNsw!NpIZIjij+YeBMBKGflG6!qJli@d)MF(@85S>dtj`=OA~AV$-{mN3s%2h!wlV4Nf5>u6|83*HUv*hODQf{3AGP8@z#fMbzatg6ETbW9{6h2?Vyi=y66IBI-v*Sd(yi52&@yv&nkQP}6Fp+KlfA_pjIx`Q@vs&O&`(>&+NP)~Yp$`w!>aT~n#Fv{7rU&AS6Q<?bfnqp3&T&*PY3`$CnciLpK2(*tYf(U#FY+r3h?RMTUi`>xW%tW;0hr)7N)wtX!cPRh#yLpeY?(2r89KtX6UyF18AqswVn6q|3B~y3gIJ`+tvY1z;|JmKn=G#${5P^OSRdIHe7CzZANic${k`EnM{!nS`P@|T^kI^a7jbT<)cEF;}jiGFm8LyEH0UPB~pKXvE(3fr^a()2}#4_}3>})J-o$}EchjP#|&z$^52h3Ftki|9bJo(mN=U={CnH%%!u56wzPcQqZX%5S<TiRUfcAD4<5QYq9WikMtTG|+S#E|sg(4Hs3PvefJfv1OZzQ9I(7}zECs+rA7#4yVJ-tIXvyN@xlnqvLd$2f;57*HL)l|oZIA~(RBc<YZzPJ56U{~IbkWOA5XVdNc~CnZ>R1jVtTkP_$@2<n_s98Vm(3(3fbSR%DMgmjrreQzgpFOPP);%or{6-lk015@G!UL~r=jKt|nkTH#*H+TSNko&!#g@_B=fQDcXhiJT_ai(WL9O31~i!oj@JIuX?E>YvD3I_V`b~Yn{!On5@I(Kf!HDk6#B4d&!3GM4A1kR8^=nnp2*oZ>jmnfP=;7tN|nXAG)TQ_@FQ&NVXOq{YTSh+HKb${}@9V%s4%7lK-;f2b&Y${SV&un2)_%anjyDad-g7&`ist#(_aY`W&JR}fuJU9P!Iz4O+N&X0&sHROev0l`R4OFqJ|3q)Ag%foiAq<AHJP%t0rGEJz!I%YTPRNpD!mm}Mt=R+hN2<yD$ZI&A{5=NRP+A1NOrU4s&C8W;)ArzqQTh<#&X6S@74l#EHD)lO{6}4A0mN5##71s7Tu}w`0Ac2NiY-xs`8$~WKS_ozGS``QCpxs67&A?9lY}^_Xk#h8KL^XPVFi`X)R>MX0zq7Z43c6mVTYWVJPFezvcHFGTti<+ya;&{gfJclru@&0!$63{hv<Wd#VwVXsYx$Q7m>0x)+oeATH`&?ZR(f8y{QPS)&vZ#Liwmy-GL!J>dXFVxt=+lmH6-=gbS#U+Q0?pmL@cvxc)n;06s;Y{?#`sKSzhN#HwW93T8LrsFaYnKB6v>0)g#*s-r;PID?^L>pDL9ICfxCtdq!JHoQz5H7b{$p-Z<&#2H*sb`b}JJ{bSTNG5~CDT>D#4~*m_p%;J&+#GwWl`8BS50D&CcqHbjC&LD_P5i@P+9A@l4vdci`QvXk!ic(wNxJl7ovC9%y2LRN-O0Ctl9nn$g)OQ7_6X-KJklPUc=m1R41dLO)(cQnG;M`w+&j`9^mX+dpp|y`Wg_VM#_IPyrEDe(e&#hLxnNj%l`oWQa_%zN9>$S~N|xbBPha-^2?L7d!uHSCp^Fvb;rjamFwZJxe{*935B;D8{SF??F@H#M2aa6Q@_aE4mWWnn5qG-~&fXnGckMQr^!aN;Eoe2Dy$OQtgz4U0B6g3SFHA8X6(HfD;stcb#iQ9`0X(BN<OCJ?y!T~Ux$9{3F9&>BOgwji$tRv8IDu?Qm?h1E<bD}?2$c-_m-C>m@EYr!O9n0)hKNaU{#sr3T}NCyjuXNBjX=yl6_@t;(20*yn*PCvoY~sz^Y4VHT)h8;sDqWDNEyo~BCo|TCV2Lu&)Oz#CN_MX$DVfWLPNV}bx%R_*eH!R1JO`0)!_z-^JN}!*5I2r7$iiFK>MxSO`0`pF-5Wbk4$C>U<R<DA3-_5x5vH+I%4eqDSeZqVZEuA8Iw&zcx_rVXP#K3qE{|6acr9-iWJA3h#x+Hm}d(^kd4lE`TY)JJ0tOLb8iqc!3_>9xp@pw*)z-AV<R)@*5m<QBN~%xbPhQZ5?Jx1x^o7_>IlrBBTqX|mmwR~!i$!XQ9Z-R#?n#StY5R$-K><Mkf}^@j)rmytBG;=yc#lVirO5CoWjQ1cJO}@Kgt$8Ft4_)GoS$ZH#82;h>@5`oY@tl+_-bx1o2D!RLs=Q=K5DB;U%S#c%UevCK}eHJ2LaSS0e`nG&yT528(YFI*fApG=fOooF878)u48v*XpEP+ZBxV<obPJ_qDO_jMYt&O87kAnNvLeUHM`cIC-Bs*n#Mz2KVL_M-cdLeoHaH4Xr>Z{N;&+&0W!Ytk#99_(3Hh$*bwgCbrl?_+Ku@kRdOb8V!2D){3z}C{!>0_zcMKG+7f-c()Z2%}`2a2fvLfCnuQO9k%qif1p=gYF9^jZcK?R915oYv=9Z1RCS$xztSyYiI^!CZo}D%_No{NiR5J5=nP>%)Wy~`1@ew<kr&!*d`)+9$=3qxkVLG1Y7-TzHDF4GK+Vy}6j#5bt~6@DN<ID(VqZ-#e4SPL93f4e6Z8dHcW}sEb)%yVR5r6>Cyt=^ge<;o2&ny`-p;A*nG(HwSqL1@fB{PZb?7~$d33z`T(KOo&Ri^W@|U+@j7+xN01)MJ-Jm|5wgJj9Sr{|kPUmJ)#)g(Z3DQPNA?0U966Gba!YK{XPlIqq<*v3M0egH)Ma$BJ4=#?V3didO2D9|m!(c{mF%f6=$U}l!!(ql8+*`mxIfa-+Q17r>&piQ#d`=Z7@NyDkWsahJ%@>T0yUoOwUiS8wGhlGI8b$(=e+xP@9(ZaH<8kXI^dM`G(((US-$ZAr)zbAR@>MWOK|;Y|I09y{DOSjA3ZVubxcIg}+Z}e1H9EZ6rPjSO-hOOWN!po28eA3-@ojn;S7QUX8+~-=1L1Vpav$qe7`NUYo#XTB+MR&j3p2n2(<xXApHI^v5fv^gr?i#8lR2|1^A5?Ef1_5WF*S!3u=OYKb4GB4DOEPh=5o?K?bU!BSU8mHiu8FfE4Y)|1zt#8C}5Wq9ZIc4ZG)f8m#lbqvF1aT7!yoHb1C?+YBld4xccg|gL5FX#ojH{pw^0@`4ho`NZB#;&A;PG7%Il>&Xf5^_~`_Fj?~x`|C7LH-{6lHi+c$=u#O^=9aqTlQ_djqL&<=6*Q_jb7U7K+`rUfF!dSmy$mM0UagBiqEcm7F%s!WJ<A2+y{}GSR{K-<Dx8OMgDDzV^MgNDM2JM3$HPnI+sX%G(;*eoP2G?~_Qz&DjBSaIsmr;@Rr*tB+ro$Z?QR=@w-^e$pEeOI|NUB&R<eQEr9_qBZg*>V2+mdZe@{y7vPzFF11j|S&tW96J^Sa3#jefF410cY0w!v#!XR{Cw$FnG?x1D@3@{*%ct<pYm0$U(MK3wCii$_A5i=s%Y)oTV<^JL^+Y?O`37ri8qiHl^eg>w$U<3bqRQ+|`=5Xz*r*79LB4kYAeZtI|m;X07sIwaiSJ-EE*rt@vGi~mSrz*e$-NRENzad^Iy?BvPv_U#XM`3FBqB81;l;-MsjIAmHIMN}|^Kg2YfG?%$0f2z3vj?(8U@e-&m0F5)&GaW}R3Bu{WXzzXIFN@Kpd!Ie}`lQ;=K<<6JvhUo2R<<&}P^vYFxl_Px=PwND-gJb^MM^t9bF`$;NZ8`JRFE1|vYw2?UZ<0#jMCTVr#LW85Z$X1hFaXax_drvrJTUlrdDU0VsO$;?4)Y*Tw}LS&v4Lhz^*+8mX4+Z=C*m;!uXMtcs)(wcJ`<)y8_)h8+ji8t0WbCHUYw(C=jyJRX_`=4rkEJxIaZ-9d{(*4)$d2;q{MuhPTfk`6*I1=wbEq0}Y$P!&U{lC5~gkucWvYaDAdnUW9)fGGvzgw(0ye+Xc>X8yApUYcsfRYzT0`alRn%LtP-vT&EE?Vy)jHwelB|BS=i!ZQnGKt%3Ta^x}ld`Z~{^>=}kOaNh|i0ZP<4GMa_z;$?J(U6%>WZg9<*A^qhgl-0k|I+`a*fKB;8XXXzND=f8v-J%AGk`EahiVtErv!RUMo`ZKHL-`s72uy+k>o}9lj0)&#*;1eRpkX3{a+vWU7+9xT#PFLa14K0Z)XQ5%1Mg)bS=q{tjm>8@MDO{f*4gh>y-C5niIy(ptW2OQLIVmB2~k#0e=nNr5Duj)E2#?2=Iu%1Z=QOhA5gpo9S2dOY4oJp0v0_@@ta=~JqcH!01gpXY!VjJXipf=`AY4@HvDe+hpBf}e%wQyu<=!AZ}%i50Y%==n~eAh?W10#g$#pImT>KzU5^R&A~UW@`YX)D^<LQuh;a}GAq)u4U;BjpQ3ZQ;bV(z_!m=rEuJM3)knLCpvKKqd40KkDM`B=`IaD~Ll*%S=D*>xROejtV55{~Zu_o791+Q@RQ}VTbE7ql#Twoji;8Noc=glw-!o2DL+h5EO1_Am28v&Mrqnwt%sPy7qY?{n@_7$N?_{l_6IxkgH`WSybeAt}dI5KnKv=xl`vEv28G8hJy8sv56b$hW9|K}X(YhZHiv{>T$kAXpdzWn<X&Is}LShi++dwiMn>u0lE%Y+q<TYc%1LNVlg`WvNoV(81RF6I5PCZqAI1`tLI@5(;cv{Zghdr|)aQ!uJU(#Mo;-;blMv*t{x*J-sr=VSZvFJ^xQQVl+BA*R@1pN)1g1_qvOEpNGqo9+?ZaKrO$2NVS;zF*^&Q$&X46<^|ir?bj!vr>Z%rL<h0Mj9u4?6KZ?ica>kiWT+p7u#;dm=$X)-ejq#Q^e0zWjAbJ;))><KXLpDyZ)71w6wQPZk0N|wc!@=luyy0Q)VgcTN%P{MD_sIJMo-yLi_!4dNAg!^@7IAyvUxHR=0#j-`46=#wlNp`h(HU;-A$ehAt@;*V)A>@7L|RoWQ^Q*6Ia@t$f`sxAv{_Ep}=x>*czn7?uj2^zGkCHE4<yQ;91PP3N4p?Zw4TT(RHq+Mia+xY5gR)i17=XtDXH2BvMcsjJ7?wDrt9otA!ur~huWzP0z^#7=32t4}IlM)@ZzN<26Dm09gYwIs!AYhU8~a(+en2uk01skFA%`B?fpyhv&z#TCwNx>qWzyIrk+Vr${ks^Lm|<JcM=s<&?Q2M$WG*XH%PJR^-5VF-^ARtf<<VD`vJv0p18<q`-Dl(p%dw>ONj1+3UHEoK%}b?f!b8(z>}BSwrU$st17R$&519!Sq2Jz~@*bXKqUSWi~K3nM>U5mu~OY!#GAiAGgZR=^7*ks?req*ALGQDW&;u^CaKnUuh*yRniyB2<;MNv7hJ79-*YZzd9nnFQ-<D)#N!R9?BHOG;#=S;jLV4?cB?X&E2E*RYRgGG68R22ZQlg(pd&U%i+~&EarPFj!z9S&1kxc08ek(6jy{oD`dsNhi?qAZ*WMGP6f-Kfd>e8CBIOYDD|8NxfB&s!H>WQ(BO49!};^wWQJ4x@Pz7_9MKuoc2mv<E<6f8XNx6U_keOR(rV)h<~eMUy3}T5tZtgMpO>vX8U9P6R!R4(K#)Ro21(2@+WmUHwyT*dZ)8i$JME&zDbHHh4x(&`)_#5IEqhRueR2VbIL(#wTou)MPN)ZwU)w*8_rrWE3q$&*r)xSAFdH>6BRL$(Z@ZC4hrl^`O`u1kv`n_0RspsAmD@rrk&K*N;MQzj)LlhiR$>Py|v?87olnd(Eb@E)gr~)TT1N;{elV205Eu=V!^3eS}m1b<5!8j7IbwYLkDc<2~oLiF;Xg{-TJpWrB-3TGTs^KydsYXRRC6?fD`g$duq{YwKsgZ>ho!pbOZ#D@Lp~GDXmB|*tqp6_GX=6r1kI1`xQ!xUaZ6wER9zO(?9?q7Lmz=B9TlYrje!(3ak!+#46^I1>(VwBnkVVRyY|^7Y&*XN@IgzS5PtlMt~>!jw7hiR{BaG!2d><CVYB$VqFk%YSr|{VP$B{Hw@q7f|Pu0#j2OQ{xq#`EiLjV(d?75J((sdQZ41b+|tnFXSb@toQAO7W;Ey%)29`PMNzmkiPe$HQ2+1E5%;x4sWDx_#g+jVBWcUqAA<^<A%Pta#DDTY(5o?ILk60prHT^2M8Y~mf_^`sf7oq=t~nVwkkjQrxP<;3p>a@+>QD-fZhh~DUbyc)2f%C!dp_eTSj9m`F?YlXBKSe(qkKgliSZB^R3GfdGtM9!dkM8$`4<$~ZlbfKv-TjTHR&rt-ri|+-}pLRdb|ctGrT11^JD($#9e28(8>$0T5QQez1r?u-3(k^3U#nA-yt2-nO2VjG>%(g+rsQV<flEKMGMxnYS~RMx{$skrniCIEx|b=TRe05xQP>Ls&sq{L`;q$JZ910B6<a^ppMpr!ZJsh+&P>r=Fn?T;AZki(8Kl0IV=z<>Z}8wO(9H;DvEw&g%J>CaF}8|PDu9Or1xIQD-Xk2ZH6ssv6}LVAHlsaKV&BKBF*{Vh7M|HXh{vg;+?c4dcoe#(R-<ZC4l$G`=!0UeXW9F6Aq;tcn1|{Q2xnl-_TKy`$~!d4nLvhJ-07`sc0dB?qfp?mW5i-85Jdka+NgOI0%zA3IZE<tas4Xo^RcnXdU*Rmz(3PS!N`O8QYwb6472q*~|z8egaEd_A>os*0)XPw`Mr}$h(Zv#{oG91o1T!bKFoS9jGpMP$Jt>I6~jz`2l**NYE<X-47`Ia$-uSi`WgPk-iIyc`}K;TKcWt697k)oCu4W<+AVmA_6jQ<V{{PA90d3!)EXGf9De!ACak=<ND1Ko$FpJuLq+Ekrc)4Ut`z-iDMe(nb6V`CH^VR(E$cjD|*yNPHX~}<`{788F3~94>zjEQPEe|Djk8Q38y;U^M>i#_$naRMoKLSeR?>7&TSgie;=z9UGxH^%n#%+k{OBRN7y-NVjtj3FN*Zjc*-DL4@f!|k9=vyt>O68z&i!#-_e?SrJ#BUda3)###nW*sJepUTsdEA!4}}O9sGtg$m!!l1tno@0d#Y<F3k^F!}ogKCGhO^2#qj;gY1Au&8;EE!!x=vB2%Kd3W#bbgG=1OUE3iu5G`~hM6e@dXr8J>oAg6~B{bH5!snGa!PjP9$8(<p*1(bTs>=Yj#|a&l1F^R}?`VHFuX`b22<V{I6$r-=%(xK@m%DoqD}sDexcTe7=79>j9I2TRB2{@0$ILHVB<|g0j6{8~%)Be`Vu}=qeZ{~Y<0QtEgwG+Lo&E|205r@6<yoOFRW>*gD(=e+WNLE&M2rXQ171O9SpP_Yk1M%q5jr}&sj@k)5h*0zQTEQEBu-4i!wF-{%GHV!wqGMw1TKb>(QgKzEVFdx;H7oW0`>-)BWOTl{M<g}3T9m(XwX25qQoUC%$3NBzWjXMWTPa7ro@sSqydX=NGFZhkn;BagCauKERu-!`=Bv`^)4PTB*goVQPo!z5l=bC*nGQoxiy9AJo4ZC&+$OuflCugR4yu$a_y@iW30xE7A|Q_S-MnZ+B{!#NEBm^bFafjptt&*Nbf^95CfUOohQCp{l1fsNuIVSbn=017U8i4T8DNEI#9(PD)8F*^QQi;W(R0a<?+Sg!uOZ@<Q^EGp3w7B<v4lE0^<#NE+VEuwcBwRi_F&g$2gD{Nb)Dba86{$(UJ@<690%&hVrA=2`KCz0Es50e+7SCx+Gp}?ztp(Ij^+JWhzwkcze_vcguhGiPp3o1ZtL-t^Fp{;`AR{uBG<We=be~2>{pVBa=~eR}CP|1>)JfMAbYv&<Gt?IT!1d!2;f$VaO?2kiXKKp!wGZA&~Cbi1X4Q54Y}L5VhrnUJ4;*vsaglW?zL+TX;Weg+z0C07M7}u5WD8nPF5+!l@28JPEdR;f3mO=uJ*9x?-t{-Klbf-MIA(%nNyE<d3S09(?KO=D9eD6cwKZpkJ&vno*+=Ys-ky--1e*0U~7J4<M)e+N9Hw$Tj3kQPbQ?Ox2p9O*`$bs7`p@P3R5N-R-=hB-f+9f~MyjX2T<VJan@b6yJl~yqHGsDNsk5tz>OJnU8s)VYtCz!_g$U+5|ZU{WZ2T3L^(nG~=V?MyQ}On}g_Xt07lx@W$WsN3II-7R;a!9eF^NPcaZE4GZDWUkNENkZtBegiECPENj4vq&{D|Ex(KYjm+_?GYE3}$#?sY2}80Vk3t1zi8`**s!X3Ve+SYVdy_P_<dx(UT9qGZOThg~&=MG(J#wqaY++Bcu+@R4zh3^3)tN|lQMAh<e)X9%F5~-^(6m*tMsc7BZDC}&RPz278_p%cY$r^?%M4%u6Lr8q#0}KTi*@f|f4GHvsim!0EAF5Q@-I0`FzJ=kTDg(y*UK;l>ZAhxM<@I#(-y~Qu#jq@XWcOlKVs}KL7o<<GDA$=YVE|nK3&9CUro^rj9c}-U7kuWcE{3jOQTU7CS)dcoX6p=G!@W-#r8uL`|W1uL*uj`>Idjw4%53UHm7$`^{&K&ohyE{q0hSV0D&MMI%{!$ut;CcL#3AN-wNAlZum{g@%C--efaCMPqWelQcGR6ozbSd512NfnA^Z3-XVK%SZdlLLh9>ihXXrn2f(EQ5yG2HGv{Cos(;AOWGf1_!W5njVs4|dFHA6?+>5&$RT@aNqZBu_6{YTkot-Z3!h;+!LsvjS=D}aNY=mCAUpKsOju@7f-Hipxq*@~$a|lV+ev$CLKFXo~4Xg!#I^8f7ttjz;)I+0gxk^~!{^rpsZ;if)^zkANG(@6F{ohTtVIi9<676U4+%d-z!^&4~VlRb??1&??X0;*NJj8NMM#PE*wNSo6?`2)!sX!GjV0gyw<V+);jc7-<pa&ReQ+vDN7P$>#j@rPc!zY$Vi|`tBXL=rbFrJQJIf|6v#wU6rj=Fe_k$b(zFZl0uF~HRcu)Cy1v~0S{06qvAx@(}^2WL*%zT@QumI%Zsf9w68=2qA7E9wFvpzuj1=0s|0lAM!3hUlW^9Yq!x>h^m62g@6}OySuZR3!Qxl<<kCI*cf)@7=`6zJ09x?ipIai?UexjLiUhSTJT(zcmbF{g`qzZd!zFCd-&M)Dj0&M5SvQi+Wa>mvsfGJg<m3-;zqW15y}tWRC!vD{^4lriykvkZcnTKgXzK_z)xA6vl4;`+od~%oqkDIz4i|9}kv5m1r$F2$(Xd3V98?tm&(n*4=5iLh30-G9^A4O|};9Y>=3cPHEP>qb#BSx=uS`viSd@v$=kdaOusib=#8_<9?8m74DK1yPH1i<siZAflg7Pz?t!~EoO-INAZ|{nuN1(1@dcemfuL4Nl9zOoiQXtVE7&{F!NO%*Ob4!4-M--yGh59mY2r`5bP2g36fzB{5C(!9P<&E#MK2K2KCwtWTr0n?!F#)QaN*TWmxZ!`Ej@Tc=0gnNgoQ~*sml-nReP;g27ahc{FG#gRGluBF}a%L9LntaD3y#GDQN>vLhLJG|Nn6gtfjB!nxmhjP3SZB#*soJ98SXE9!L}ukw=<82<L<h<EE8nY)OgvVJMC2j^b80Yd&HZ}id}uH+*!cC~RUBP)GeeUxV_SNGXGK?5M<!DSv0@XLAM2Qf|ysT$a5oir&!MZ-e3!h)lZd`EUVwupgyGj{c0d!z~qbYY_wsDy|y9x)6BtJKse1gmCWkWN_>*{oI6Ng{*{jM?SyC$hReDt%BH*>rhe#K8I=BfA-l0i;F^jl|8VB%N1Z?eH)dBXty~q)D`*{9Q!(j0fcGw2;GtU2W8F65xbLK+dLrpoBw!c#OuXL4h{Ke#<QttLv{|dMSH4xxFGzDf0EeIw!gqE{wX`G|tF=bdtc3V|x!s??Xo*)G3i}+o`{~!Ryk&^0Lucw>oX43<c`Cz*S1y90v^GutLxUSUM5keE?O%L@{DPRnM&gCOxG%P+}U@o)1)FRuhVY&BUh2sL~K{*lItVR!5m*69J+rjafAWP@E2(Q>=1O?^pjOT{xQlAT!&fK*>CG;~ae{Ryz^97P7jelS{XU`h$jSAbODh>1`Xg8`;JdI66^!qXU2;3C%`K>inRS`3R_!1lv=+N0Zmh@KCY^64_yBqIg0f#7*dqE*r^?t+TtFCn7ke1*2<SKmM?Ke|xe)a`<HqhD1%AK&DK?{ZH8ZxFPCI@8*u|xdC)rQqYpJ`*qlkO2_jiYIA2H^U}^?n$2Obp~H%`>N(M8w~-w`5VRWt_}Ynf_|;>F!?DT!3YE8}k2yc?eM1y(pWO-jXH@Dd+p3)DY_gCj#_USsEy{t<)WA^2h%_}U9|U6Z<<;^)dHT<=v9e#zRg9Kgx6^)r8sVE9Du5cKvNflRSgDI%)4BVqRP_{Mil<}{B}p`%A$7B_F3F(W?Xf^$eO_zV<$><I%zm{4!7d*lZ%3caou55!Np3*1?F!&57zM>>`({QCcYC*E{?55fX_kwcn>u}hRNXM;O<0vtGI5aMho9R%i+s(R(Q_!{1BDLsNL6d~N96(+?mT6zV_8R>WPYfUoM{5=W1GF8oDf{la@;pQV7-a>d!(?|F)2hwHzN$~#&Il2Q48;9*R8_g8*{|jXxp2`Ad%G;^=91_5!6S^Tzt%P*wutM!aLzn?-R#9Fi_TaFRtp?aKXv6wp<VzbNt*SwHW_S^sa)g7LVFuS=7j;Jt@v_`wQ|%{_~Sc+;Nh3chq7?%X9uKm#U#$eJlB_#W)vun0yTD1KDC!;9d!A3+w>MXW|p@ADX)I7WXgd2d>qO+cHGLAsUa`4+ZNkuZ_LS;SuM^39ou&8$7bO;1L-Y4_J|n03VXM_5(fW(iJbf@F+x9613`c7Nw%KMmPEEysu^*4k6f4*PzUl1DEc|ql)d`7&;P#|Gsx3(^$$QJ~wPHp^)eD<OED<K^dzI#>$1$Xxl`VqP+b;9>`)rO8{(>GYCC#NAorYZ8RBhY=?Uj&<9baI+?-7MS+woeZTUdE%zS{qn*r3_Z86wMJ7arodk%9!I>V7ACCP<M@)-`s#GaR#}a401w==J!X}xCibC!V;&CwY<Pb$?-1iNL&;|PIY7jRumsUwWQrWu-FtM53uMPgt137fna!wgvOHnzTj-PFgX~VWra4E{n9M!<$u=qm;+JFrH`T!df{>6k)6ZZq4LU}ioMnllWL9Dz%5w!nND3O7rAVG^YnShLz7>wnqMsRrRsQ{sdgOl)5wM}BAiDF?<BfEL{hP+v8Wik%muo4xy{L`W(kkiJMqeNakLxdxDSsUiLycBhC;@;RNHivz%43cTJF8Reb7^5X|vTmzrYYx;qQ}9Yw?=ZA!V_bllS49im2UpFmx`=hX<kStD`Wi_-47qevQMjA*QIOynXVca&bp24CwhUZi@tb+|F4}I5@N#kh9_mCyF=Sd;QQGt$q#SQ!xA4NZya3^Tn`;6-3ErCtuOZ&8^jLd#K>L-KZ<qhLDcK-QSTY)FY-HXgU6#7djGXwa@#~*z=vFln?`0jw@iDt6NsD;d`e>}}0CuE&l?@@r1-y&lM^Z?dg7AXEebi3HxE&-{M65Vlk1|l-XWg~jDK{D$z4~$;fS>`8JsET?ulvtWpjUN=J8(9Ca>IcfNnj{NXlR}>b8E2u-%C?&s_w=0Hmis*5>^Jv-sTOu`SH)s-9k5>E!6`4S?$@e59VBq2(gR_Ghiui8i=fE?=;7OP{G%$OBT#C#&)f!+#DM6w{t@DW6*)-{>yyf+ou-yK#2JIc!58xaX!g=AycWu^S0E_y&L~W^uQV#PjpzQPJ1Hr3brW(z3cU=D&^l!GuzPe{EW$umT((wAHuoRzlWMYJAbo@H;hCoYBY`8>-%Mkk|2ZFeq#BcRZTStTg`Mezr#pJIy8*-tklD~Cnvv^ZWqJs*P{sp=vt4EAVgHr<&`fQ<d?<d+9<`Pj~mrSy^q{CyFeq^$$rJwEWcV50xNaV1xn7|1wnfZ>Jq#SV*0bK(?_#oy$EzKtXQqCb2xouy9xfLC`?O66C)C_xg%Pc;!$SRugD$PTqxc!K@`I`c9if<;4tQkhfCy<9fL5{iCiTLyT&KC6E7<czWAQ2?8|JhoUkm!1i`=4$KKdH+|d2zG$VVMEQpn!Al}#<EB6XS){=$1MBoU?uDD<+a~7)w#%3Cv8wPrWM1IxY)o=uMlX9+*f^U$@aP3C7(ugI+H~@)7tK=Dbrf6{43hVzxU#-+2ovxq`XdNU-_3}PPiuDSo7?v(=jLhu1AwmS%-fLuvxuHkvapxQd410Bf=cqE+7f)RdreZZ#pX#kpOPltr0)?4DH;LaIZA4bvbaF>a$a07?>A$#1C~G6?Bd(z*47kHr*v_?y+k?8et2rl12_Bf%t0mgN<gOOA1^)L&ykwupQFOnko0l&kF7GC$_iPeQ#4tu!S-g6#xf(|YGBprObEJXL*j4mrN#GSWMZvES9`Si>WY(idB?y=Gexp%+DPC&9?8V=5?VB(&a~VGdeEiNCt~2HTEXe(xC9qOvg}Ihb_q~Z0{<kkDkYK6XhTNufhd1Cn&1wI7eq3W_VJCIdmUZM}mqtFP;_Yd`1zgyLW!Hlt-IW4Y6caw>{y0!3EB%%t*C%WP0EMqnVma3nWN&*(2jum1Q~{b7h@gyY92sR8%p;)lSnT_36hc&O&Cj_89xIbfz)+t5m{|cRHYSFyJCe8!(_(G2CQXb2)5TTvM{U$G1A!cQ`C%_hM!N<I1jHcrR1@j3w&6^^bNw*d<O<5O7zCTU{}C+35K`w+5lB?0vy{-ZR&W4UzuVmZJ}PK({Bdw*<&gzPM9GP4A)Yeisv4={9(9+Gl*ioN+^Um)!bhOCnl(_76g>(6w@Q{f9T-P#0h8Y~L8QrtA#+PCxc+ll6oYynuFtVJrYEVCU2MD_{8oySGhfNL;AZJ<#=8r!`(Q498_Q#TF5;o6WWBoc-t@X{mx`5*FoRfDTL(}Om&~A9bx{1~u&;ONy%X!SKgH^R1E^YuhFrM-0OYhpiZOk{1oU=Ngf}`ZLvzH3!Ki?W4n6r-iWiBRn)<c;Q3|XrY9m==2CY3HBY6_Vcx)^m`tjVxcsH*8czBpqu0CR4$e?LHpyz`^ksP#0y(#;LettPSf(2f+qg@824*S)eyR}iKeaJY2Kj?ia@T-^pl|Qub#nHclMrY$hc{pE}?nUnbUC4(Ker{Lp3}{Q4cCc}{RWh5)s(HWqBw)93RzliX`rT1yT;VGBO*RnQRk%Q|aZd75gyC#isI;hx`%T2pm?+lVT&Y9xVH*;7$tw>+EI!I%!5Yb~jUYCw^16uzL6`+PK`^ZGh<akQkNzw+MX@2zt!Ad{dC2}!U-{kpG0`(K;&fb9cq@f*0v~qG;3|S~2KjAa1#Mh*D~ib2yiR)?({x>%8mrFn%>^dcxlA}NsAsq2lc4zA-HU(zkz|dK)TQ9*AgG{+tx{%!3t95Rl!sv8CvZ9gSGgL>VlSvMLODl}HWDl4w~GIcJ{I~>C)SZ7zSrRx8ZA>>(Zy0;_w<jTJp0;^m4EFCk~UpU>}K>o{T<{Kvgxl!hBZj_Iql7VWS1_d`k@xL{mV>XUDnGaryigJ1MT=S$M1ZSX|KTlUcj_G{_Vv|08SwnvUb}F(nsc+XIx&POARoo0V)Fj^U{YPlS1+;b(VdoC>lzC|Dr*K34hoLS&#u^%XyHm%yezk%I5>Sns>6vmX5`AMk4_C0uI&7T%fs2ZRD#Q#qZ6-arPY!{px1RHj#m@D$CKAFCS7b)W%v03-T(fSns!+wtiNA02dGEf_JM@#XtwQbZ(d+c0BshBPz=Qj1=j30zP^0H}-*PrmTrL!a2LF`^_xu@R09D2a20+VKFh#exAvGR=TjJ0I|jZxE9c7;APG57J*R2A^tpR;^s<D7$*x4t8sY{x?D2)?Pu&g+G^iL;q$UcZT%$?o7x|_m<C=zUtgv%I49lva>n}%lp|uxQIm)eevBQI>mq{|mW|VuN*O}W|Ds}ZRY%G>gRlf;h!dXx1~?DYgOYO*td4dz4mg_NJLe254{+x&?;d+}ywnRUkO9#4M-MXLrO)6JpGX{^7WS53=rE-*`Yo`jxM^I^`T`Bhb2rE;V!3^8`m_0mndzvS%10E-(nue1YZM9%E_y~~>7FcR9QSN*#jec$Y|F)l3`uk=GsK#e^8CecQhlskECEO>&EUMx=NUlm+C<w%lIIPoy=Y(uzhoZ4!Yu*ZLjYG2H#h(|05t%&Bl>6=Rq1D*^T<WT<~SoGisNJ?i4jqcG<S`(bM0Ies+R*HRWd5cC7uqb?Vz@|vc{Gc2ekqt5PsT4y~}u2pIM=G6&4;~Ml_qv?4|WJV#H=~y<!7v(XM%~SY8~7*jJ{!3VIafBd|S?yC5Z<k`Atj)vHAonmrnQUvIKeQ&6iaq%Wg|A+8SKJEk>KI{i`JR$L*yGDvs=<2RKaSn6|iCKHN+Ba{aot!B#4C991SN4L`2(77d0TCbba7-O7n|FPq5XsH%E9Vgtj>w4BD0fQX861GMiB@4@PD)c6Ud<sq_!ESIVmvmGp%GWl}Xgm~eV7@*2{{^-mDid41sB);{<OR#ndz8m<uQ8XJNyDS0i68+tCxN)3l{+X0vDj*QRd^MNEVk?Xj@)Gi0sDF5^BIv4h$Ezn_h7*C&hfN>8sd5OtF@~zSUg&x2Gwh}?pGv$-~QmK2B`DP3r9z_$~|9TeVKy~R#zQ*Ux9A^J`$rU{qzTLOKbdReo>&a`1jF^?HEAY#Eg2)xuW3XySd-4ZNa+i8*lV=N_y%g0BXmQXH-P)K(9}Q*L1R{2iKrgu>#z=hzL25Kvt`VrkHyaP(VB4cy&j-tA4UG8F9znDfB~j$8I{Pw9d9QgVtBbG5li0ecuHqe7vtfk5MaNKLZBzHAb}I$r?>=!i<dX=vxY)hh<O?Y8xygh?XAPMs2bZV$-KZELkcLeY`-kC_i<ifr9L|jm}x0&cex{8wM7tS7k5}+Slr`O|&JhRb*EIP-5P?-W)1Te(Wzr*SMmghbJpNpA=p1h?Zzb#}hCc_Y$H1up1`!BlBf=jmBg>_*#EetmtpAx;cx2Vo3=Wu$VDsD6lOAMn{x}z!^M5YcNYNb^O@S;-<_*CHr%jPv>ERE74n6d?#^XkE%o9_A9?=ciZ=5d`Mf))1<SI1#~2_M1q<^zG<&b!XKI=?KKXZeqnj}0%N0g2rjJGNgBhQMa8NG!N?&jtVG_<uIF&X3@;EwFB*#*oao)_nrrGn@9wCnHDQ`ww-lHl)G8e@!;!2L7!s@mGIBckpN2gmW8wuHMu~Jx$*AbvF^;0b!9P$jNvDav$P#dgQq+d?4vH{k!7k|2u{XOz^Kv?A095v|eJ>ZE>?PySN(6gU_B;67AfRM)v*Y@(q$q()mehFlZxPBD)uSAT950Q7?^aW786dcqh6xCvyi7}j*^YwVVBACRVUJ)7q00Hy7%xZ&A6;`x$;|T@mp;BkZHJ$XNp+et$cB<(v;j>YvyI?-Ug*Hu+WWsEVh9x`lG?sz2LIw0#KEvk38-LMQ}y5Ox!BL{Y#+E{qQ4^u@MnrMe7y(aO65$GLf*v<kpy-dVIHpiv|__F!<r_ul+t?-GINqeYzbwl7JKpVm9V};dKf<#zottmc<P{t+}gDLUJLAkN!ZdRCoURUBli^U=dY%-Dscnu9gv4WW_gbcF>|{~7><5~VCdx`<7pj#TXzlv-cAF0$WNsg4+fOf6=Y%JtUpR8@KWwOWx`<D8rXsmb0pGIw5bF^=Wr+3{?oY~dnR-MnlJ)4H}t0~bl^q|WD%}{>k;!p8U%u~#N}b$H<(fqE(wjiwnUz$07B)&se+3c^aV%^!t-m|Ts`CBI%Ow<3RQu{rclDkNnuWQIE}&NAD1RW!PJ0LccO%sZK+tJ^6%!>29*eoN9p}3w-z`BpF}xuyx%wb(sN%qShkLx;}eCq;(QeBxi2v$bOnx%Ir9pGu|GH>e#m8CVSqQoB4SMfl_Xb6Y(<HL<}>EJaTYftO*n6A4e#9Eo<agWoe4Dg2MC~2a<H#S<3o4aLir;;*JwT}G|3K+2KL{v0kJiWP7KFr0*#m`1l7MNt&^w-p+iwrI;4P~9LA!}D@4eH{!ZR_fKwUgh441w9SoOs@Yu+BvZ~=Kl!~Zi`tAzARZ`>)Q;0hRT%k`j5U>q@qB>M1z^WWV-dRP&o$HhHz3-HW(ifX-=gL~67we8aVjG?dXZIlXP7a%_Zm6Ip$97czh9-j-xsn+*15>w9&_@xo9!d;{UP1yT3sMe_sZZO1P?CpK8Vnii<LJh7>R~7sP@{>pk`+A>Bn!CVA;aX`DT*i6&;cDsr3X|P{MgCg5r~;w7`8$VxiB^KI4)c#F@fU3Hf)@U3y<n9d_cZ1{+ea@!oAq3)(buOy%1K;LHv>U>yF=BiPH?f)p0okH3x=jB{h_l8oBUzu!Y=c=rrjYoswc>#c(jFNOiDX_i@o7hPz2!QjmTx#P}br08o7|BHHO+5Rc^EZZI4R9ZpH=mSRw^W%g)hW*BPtkilw0%f;FvnFuwgq#kG2c<P!l2f3_7T8G+b;6u8nMit4eq9A52v4RwH6;Rf&!&7Fv@}6PP`bG<JsG-Vn?R8x|L>#G>3Y;rjgpaLXL^|TcU<x`!V@>UIs`uDs9rA0A-I~9&Lq8u3lquWLaFHVw-G<2Q*70VX>;AzRgnk>`PI=Uo-!f?%mxhwX`F-rTcSBe=BJ-|q1!*s9thP<mtzj249a;TH)S}AefuD4&H1(euyBq>;t3!~*ZgX#!@w;V}(bU@%1|#@|YNt^ZU2F6<{*Z0(S3EkRs8{u>yYk*4Y3`T#n*#+giL~4&+zd({6#|0E+{JJVp)tAG0P&L;x>harVGoCbs51{Q0AxF7n06TEF7q0L#`@AusB%&J65vTujmzZ2TQ@p?LVO>E^R4HAT~V%LeyvftZbKL~ndSwFauHp!=Sug?^uq1VM+KwTaOdcXO6mX>O7nbxn)D`NUYZ4=?7IIKk&uso1AHU^Q_CW9I-VD?dd^VP1k=>|ca*1>-}rGAc~PX8l3w4L8_U?WgF{s<ATT;Q=%At+D(lj+vZ8cos8~6~Mu!Z_hmK1JpUhcw4ix2EK#<NBo~o<P7PLI-RAs7)6?e)qL%&89hO#J5%=vTCic!z3bqXjsE*czss5)#^88&?A;8B6NY*5w-7(OxyiXnlHtN|lQl4Uy~2mwT4Mj@t{LR5DHd0N<oQ1*lQV^;eFGxH4+wI&@;=+jLA=K!$B^-Pd*N}J@se*hzeOl(M7vmk}7RLbA~Ql`^7lsJwx^~qhjHfxuGzvR25i4EcSy*D4`SfF?cHV0gS6;ZQUvX=mg7HOfVxY2;$fD>s0ts3jjM~OT(;er()-wn_2Lo%tyqH6jgl5lC1i(^Qb>h*wA{PR8hKzE`M++DEPugUdlG7RR3@iwk)Myj@gToyeT+@|lR1Iru*#!?w~^r=IQ4+vkm-5C3BpzJd;^sgxqJ91c)GLKt{ilhunu}eE&zFU>3agOM0a$@|PZ#g&bXlS&XP_$v`DX<WcZJmc2#_9>V7NRC$2wEcxMpB9r8O#N0O;=hH>jDkCr!Io_3tE8f`H8QRd@rQXF}^eoB9VTy8O?m;6Db}CWj?y7r%l-k2#E^1w43^XMY?iUfOM-ByDJ2ac06#wFm(asg^%_kjLlB7qD1|wg%Hk=$MFI6&bh=gz5GzO9<`+tvu^HB4?<X>)^KO1mXI)rP%I<wGFIbB)Bn$xAQ~fpKcrJ3lN$?oCJCpgOJ1(c1vAJ6l>bSNd9d>HVpq0b1$Sin90G%V(1y|CLwJiT>mN?MdIk2WVhvO$q+*-F70RHbWAs*z_o8dQy3IFj(`J-Z8x`O0h|ogz1mHJGbNUY{>$4;8&j9-Ey&Ynoarow#MmnDcKGq%t7SMZO140G!ryu#KX)vk-z}hSTAefcDT0kZE{+NQk6GMN;<5U4pw?$N!mTw0-$@(B$5G7hS!^4i-M0HeD-xe9gFb+#(?>&+Jb8Zf<iap^O;vY*>qZuQ?g>)c6nlU<o5PaVCRp~(hQ*z}bGgVQ1X0H}>?1w^s_*&+>gVn@5pJT_~>W+yGmN-m(&-q;O==aQii@N(iIAF!5hjzj<<oV4Gcmn#oz?R)T^)V#Rc}}0u$vwmPk5Qli=zU#GwSf@*1ID<GsBSuOi(=>E-L(_@U~mN=oGWA^yJ&zPC-kFmdY5@H9nh6^Tt7+wp_!$3jwABsi%tFXiZCfAC~puWC^{a$RW(ntzw0Ph{FAPi4vXQ8dPsP^RcK&#k;25T*#nw})e)j=#&(yi%~)^6S11}Nk(yl5!h4}ui(z~idy+85J&BGhd1w|AK&scevy0$rw#Jw|88nROc02JrA@D?AAXx+sQ6t|Oz<P1wt_S4kYISO0!u67|Vm{|+A2AnoUgNq}3H#HjattCKFog&-IQy3o^^vc8^q}r&{=pz&zm;^JKd$n5Xf>B*FWVBAl;ngAV$dEGc?c09Y;3#e6<Dt99smYbI~-tFu>lbJ^4GRE<cAkS;$69Wb7l7i)f$o{zyUM>F#s_D1?2=mETm~584w@|!Xyba8-d;o(nLJH*5fM()A(9<d9C)Hd{*7KyolV1dnomn&|iiD_}1TDEps=mJNb^yrmXmz@!0}+SDMRt*m{b|NHEwc?*bHWlP#G`R?cB~JfB$d1h|D<ynk_NFQff_ye{tkT`6<t!0<>{?~RH0TIh(Xh0npmg~vg^M-Gt`O&Ao#`vM2xp6$zryJmcseb!}YdG*+Lx6Ha$zpFG1r(@Qe7ouk+!W4OacnY7%z>pfzBr!Vck^_N`sPR#y4#AYbFy#>9N|L4np-j#kl_aeJf))T=a=k2icauULx<!K&JE`<hj}WBc4cX`id3I2(h?OOFS<Z=+Do#BmpbF3!3)ge+Ob3U5wIuKsxnc3_9Nm!1lfd!5=(3J_icEKB$-V&N6uoWl-MXRbuzwxZx!_+k1@GAV9Y+I?p3t7Hm8}SuKpDWsvnXxoxig!AJs)XcUL7|n@*YlMq#09#auqfG>ydMO_W!-@FCaH53wdMp*{elEMIV+<&`I%{X7AiJ3SV)5h489E4+f&iP)A&z!UNU5o`E-xw14V<w8)Z#=0X=Mie~UN)bQQ32@liSyE9a8Smy!?P1W;oJm8UCZz(XP&kCiXP^R`y5JmsSD`1c(Ql2D?o<d{Z0?!@N#NLm62hMw#jnWk~)7$l*BNVF2CqXbUJ=0HhiJ%rv>*UTdG;?W;&f(OUcWiph-K@xHY4kP}<qkNQ%bg>-Mk02B2RakpV!Ceirh6O_2$cM<ZA%=tL^C+^%O$^cxHs_Err#=^@3D2kC3gE3idR(9ub%13^bX$REg<>4f&bYn0Ytfiv*ss_G?Z0mm6nldPmpk@T72Y;ILQ{IP?sdCu*HbQy`vf`*bkzRjHo$r6O({vGJ-LO*;;S9Hf)!(D1{N&Bhy$2T{Et+NwMKi4P>N*b%I6?Gobc>1=e=|DqSTfa-2r}nevdD*A`bYeHw6Rr46#Oc$Iuq>~%NOF3GIsPj04ubmtWh3DY!bj7xmYfUd<_qd{ha()J)^<+tRvSM0WRtZD3NWMmSk2t&;M4v#21>e_+E;~E6@EGTgS6<tMw02V+uQ_%2Gt!ijy%U+_w+G^9vwtnA>3*AUc+k|hdL~ay-@X$~R0JS9ZdPa)`psLMRc_*g0)*mbvfK8Lo;t_r4NfTf?c~HJhrX>m72yL8sK5{zaP72C`JL?$M?<au>lq+M>L08=mPD3^EhWuF!Fab)#SRz0WYl=DmKoJ1IUGvgY{`xCeI0&E`WQ4-=;sfzkSo+{^a09F@X(g}K$Sv_QUp_L)lu}BWwyThOPBs7l6aYN-0Sf{(0_lDqN6CWd;vG%q%CN8cov;7CI_tM*eeVk-kmsQeCV^Sfl50s_R?q*{bmevz2K{=c{9LcIKYw>G6-0q3G7sn4v|rAL{91GIInUL{49Or;2Pz0Is8An9eQ1MKWZ1<Q#kBupee3S*%&xnv-Vu@+0##rVnJ3h_Djs9`47)bAb8l>Q_!YYE*JlJQpgLEkxh~axi^F}+SDm-Fs=WTv@j?m1$vKtKOiW0|WZq@EHb3XSbNBi$r@lwR?I?~X1fsC$To=vjVOH$!b^oz5EB|}DbyY7F!ISajd)58F_ht60r(@L;NJ%537!N1QG!GD?*mHNh+ue`;4e?d?S(!Udr;ZT!M{O?8gbALIUmoWBy(9X=cg|O_(#!;f0ck>@OF5H_ad+BWYFn2rH{1KB?Y>!E)%8fXXM*ZxO$YN#e6CcBHf~d=?y0!>UcVDvMHnIz`-S})uv~oE%Xz<R=RBXCJLRo>e@n~m`AckbRa}(&v1VoTcmL;Jx8uJ43hIBUkf-9xG#?7jMKSC-OzijGZ*zBVY<;>HN~8{x)2z5AK-5M9x>$HH6_6&&IuaTz!zw%=3Z+E<;_bav*Uk+$^}F>mvO_x(>4JOLI(2{r9c%)&!6e!?PGwb`kX9;jD8cm2+;`Sa&D{*o%OR!9vtZX^r6Q#1JbLr@UWKZqi{iHBeRH+GZ2Zo2Cb=EEbNWaycz}p(Od96ttB;!aWE31-)VFOab(H>cm`m7bJR8kx_qy};A@ogs?hq*}>N{%Vx%#2Q=dM54!qkW2GogUc@w|s{aSoe4@5i_-uJ%(bfh{l|OQ_%S9(J<-1uG4)ZfJh0<B_-`L;(3SCVohUNmIQNYkca$CNj;H32m4Y-3Pm5*v6BEuFvm#PJI_?KM7G>FbSB3b4hq!o%7q*0U|>3>p6=BCWP5|CM0+)%C4(!>7A3VBr5(l-`7Q!$yZ5rFb>6Lf^q3gT`U`%XSEvgORM42w9+y_V`8;NvDWGUS+>$5p(;+vT5T=U<@yV2JI!ClY)1*0iFD2UPky}*BI?$BK$JzXf{ux<`tNo3K6G7zfuVyG5@O0A(n>5ma9@$(i=4UvNS;wa+eAk?;!%afO~wLY@@aPb-nRZ@x8_pi(a2O`9kbIZ&*hSO!DL_W&3ETc?q`1w5v-QFEG`a~eJFG<n0yY~)j6ww=4*840mkU+|6cMdY5#sv-FI7aMHn>K#Jj&9hW(x0bBf6B5L->x0}MEoVSg>=VO>=mKYn(Mt;lX2WA{4}(Z&SSMuNg@t_T(v=T%tsr6;<hYqFzyU@oA^t_$|L`g)mE^;O+%kII|xUjq>%qDC2cAOS$3$~3GE6cUn?b;@WAMy!zx62vKD1Y+cLsxV9!P7#Qn3`PW~G!w>Ufn<b}GJuH)I%pVLmOWrVNEt*N?ZJa0+c0Im)SzLaDySfW1|XoIG6^xj$|#nDO_pt_EK@mK4on~%mWRjXVTl|*pNnim!6O0zq(dYC5QPdN0Z=YB8HI~1L*XF;0oI6uCanku3oQj`7ZfNPCWn%Z41}Xm02q}(C@RqCp#);0h&)7;kA2uzT=i9|Grr2xUG-dkm!P{E;PCcUxT;PQ!}@$p-@d$r*MNkmH>TsUI9#Z6QGZ-K{&3zO6cJ2)->v&=#mDTL`ZH=%6&P-Z1`=D`Ip4Fpcjr}mQx7l=lJmztm!H3Lm8`90GH<3sk@^1TUsmUho3FkzmC0aDFMfHvy1D)~c5d#Ay3{7)+43&P?fTE%RM{6-DGuk_xVo#7*Ke$ib$MSWZ>0>n+G=3wy7_p!DslfZlh1>VCp{=1A0HbZAJs?of&Z&*VGC0x{{nCCw_|_JdmGi=x7ASEWLOvpfi@CISSaM_RN#?@kjw_wtMbBK_{BF~;OK%enR{^;)qQ`{A*q)QpVMmSF0J-yrPZuvz=dAyXk-DxgWtV?(WqZ*ZqHZuu#0Bn`Lqie{pG=hqBi^Xsp4MruMFG#w|8%nK?Gw1JJ-a9!oty9&%D&B>nXc-x^8$lM`4`LHNo55JBj0JEH~NY(u6z`Sf^cGLv{hG?%%KKtnYN)b2@j7?~S<c?5$5(b(fQ0S)X@5y?NE4YpUzj)?a@A-mEm4pSrJW>T2RXqw{;u@BY<gt7Gox?78^#TOa<aFaA5Tr_0rR|NTrv$C|9k&b!iY^|zW$@tvkVe8zV~_SMG4Rd;Sy_tf*1-{EWi#>Sx5(y$yf_;|o~4Kf~DyUK^Ut$ai@Zu_8QR9ePILmg=uA%Ox3P_V$FGsP(-w@oar2$;*0Sul)9ukG~FEh}_=I2dnsQ9uA``kIiz9$Y-!EK7vRG!r3yR1N0h<V%<|Ov@>65TR^nA{4|)1h*8_L@1-d1yP^u@@f%bf}%noEW)b8Bm|<ALl_OmF;s@hWKy83<FTA{)om_CH8dWq4I`@=o9j*yc3AkuS|l9H`z~9v*=0U<Y<`PQUm`MRyXL>Q{c_u#gJ%BAbzQCWZmz2Pf9v4RVRomgdU`i=R!BHr#VWBHrHw?KP7p1l0ugaKg<w!Z7*Hxy$+8-lsuG5X5{3pCnq`@qiNgRZqU1rTWLA71EbG)pEL5y!nJSW#WsOu0tc;6>B&Q6elC>m_qNfK7)(EBY0I?Ym4AB(`6;(zL5Frp<MKCCUf~r=7(gOpEDn{kO(u`=7tXLUs)TokG5e*fE5UBuATFcTfWl&nk#;F71)Dbb#0WqSXg;Yc+Bn=e_LZmW6!q!R36Gt22Xsv)#jasNQk&ehMWC8#P0P~^%C?pMug93>tNg=g*#3akm2ayIg(UJlg=Zr!Mz>EkC03-wiAP4}geFZYvi;qG}<3e7h8z7rmgCaCT6*kJ`J=>RKVhJw#oj#+_5_rM+J)8ryHI`4_TH3sTJL}J~PV1qeB?1(4X-IEk73S?28j=DctZJ7R7fZV>c)2+4%|Hjq#Z{83b#7y~xY^urW8I{V2CcbDVYFWp0K^s>`jy@T!|98;YWr?XEWsDcpjDzIyD;;610wpcTWAGi!x2^`(+`jgv^2OYn|J`Gy?uib1hkkwST~v9*wF1sRGB}jfCh93iAi>(Z|^u?6H_>fR~_R5ApX4*I1PN7hasS9WQ?%D_m3Cld?~j86IYK4fIgaFL$mW5^wTLAci-(U2wvcLbB5Lp;eZJfCE6E}>4kjMT2P1=09k&qlq#?;$Ycl&2$=`uuI)`TK!80rdqBfV{+7t1w6mcBo^{#{84LqRZG{sRW|Xxh$F^l?d+(VunF$NkZaM-1jtUGIa<xyh0ftvUbEj1gYBiZC!18`PvtsuA?xYM!1w31gQ4atf^TY`1MV&8~MXXKslvL`x2p6;~p`0%5oyG(6=e7OEO1-x)n+;&jDj_2Y07>|S0knF|^7|6Xg)$ytsg?4>0jD>9?6x`VwJ@`j+T+7xflyY6Q-Oq`_p<BHx?O}F4?sD_aW~18IGKhGEbT!1`K*i&Q|t4=ONw#+(UCev`p4^5CntUEyj@v9yY@(xpe%kx>x^3UJ|E0&pUBlM0B|Q3qM=D9E62-b-3xA;!Bgap5*muO4e=?$;*Y0aWO+=O2GT!Qb#{08b{bM49LMS8(Y44`*X-8WsSe7Wlo#CL!=-o3@SW1}3JFXKaZ?qWv|)GiK$XS=ids$$x49O&Rn@qzpo+2aNm7>Y50mlUtrf9E|KJRt#{|`A@&ubz^^)!kMTH7a9<iKd8Hz@jA*%V_bn9PQ&0v}pkk+?Jpo-~K2BX-NyMM~PblJhxIBnkX_ye=JW!Sahz~p3qBP)+M?I*>r(VmaV^>A7vBsmW}O2~&-H`K#{FoJoZ=;WUBNzQU@u)u{yK}t(CagEn<2I=IAiV)K{+m#{s6zl9XFpwEZ_L7m1WSO?_esW!VJVZ6v{ugrqbmcB92iZ)P>UO0p>m@npP94isDbL%ukQ}XLZedgx(P%V)j`jAP0v&#$*q{O<K@JzMmfJ!3;|N8ckgAeYo+^ZtO{b=TNo9KBLZEqF0}+SmW`Z<`_1PpA9-ou@H-O|o7r04XEGb&n5UZ0Gv1EA)iUHw;PPH6>xBKTt%|<9u&rAvI!L}R*A&Ginz_qc--+ZK*j;6uX`d3Z@K2_fn%u3|ocA?u-U5I9}s|vM~gPweKXB>$9zbsV{MZcRqRi}ixH%N-eKrhPaHrzC1e-Mxul^=jZPEaHvcX!|P`{bTywGU>p_6@wfJ=Wzxgb+(KhZQ%&n-Fs3*nN5-%EWB);xaT9_~yRFZV%!XmJg_-VGpX!FI>aXGo1glbuc^ai8_tM3*yU77u+s>^fy;Ls&pK(g!yC*22j%ivmga!BoRJ^7}&!dXhiO^RyGCr+yd_u;XD+Ux2O(a6d1E^7tBBdP%3Oa!u^^j2Uf29PUsjw<`BEJ98~v@xFc_HY6m?|;N!#wDX~l`t#B~0R((%7tvi!fC>3>@4Q>zDiM3#X`9<k%4Q8VhUqpzyD#-;QTlD&Y9XNKLpwtW4V4(vEi1~~mKu{9~?kdBXcd(cD0hv{pgx^=(Joa#cDomeU#F$;TnBlyL?*KI?52q?Cr%`oz5ifS)6_C^n#G{*0i5M@*Z`v>NGwFwizW+rHIE`iEXISYanR}y6Nr_=eU`QQX?4Ns6udlN}(rKm=jYMMhC-)b{j%_jM7$!z&pdx1pNE&YBM=qOF@`-}*P;4pz{NQ%Eq<rAE!ZKLhUBmE%HwW*i150Ros#Dm2?=dgWQ__UAz8A1^b?Vt?9ksPk$|Nlmr`s80AnWrO+bX-Tu!)X<csLLe(EoTCLpyIc01v{OfP25`pYn{Nt|}9$b&+5+rF+8E>yfAl&wfgT5u@c9q2zaY;ePPFwxk}N-vMjS0c88mDG08}JB3aD_Tx6QqQgqO4fK8^39#unUdO;^O85-g^~*L2Vv_>I>f1eO{h_*qVt$Sm()GgwXcl_P)nnuqSa&g|p9)sAe6ysPhrp>Pq>D#xcV2UDvs2t+Nof)#sQYu=4G<m`b~ld_SMb)O4L59iC~^R0D$o`8_9I5rH$|1{b>MBL-s_uLt6R3g#V2FLc--KqPZa0?5~U@si6hN%=QhIUwI+^isJY{m_HnEXnEbgnm8)?86ynBodqM`S3+1^tjAH%2>&1~z`S0yDs!#F4(qXH(>IU3dM?&^v*Z_@=Jz27}fNa!s5y2Y?_ay}9$29BPjA8QSo0gD9q9uvP@^mw%rqF}l|G4!{vpd=z$q8o8eY{Q88T9rd$ktI9E#}z361<C+huEk-(Xy^1zK$yzKi8`g4ccGcg;_^wa^ZO(jvgPQbl(WUV!1O*c3oxy?!Yk2{1Zy$9vcOwOp=?25Nt){wAvDN1%?<qhbiE|pv?e)E)MRbg#Z}ux<LcZ2+bJ%TkZ$;3v`xU>A6G1+XM6xfzZI9GO~^bSQruTbST|#C`T7XWEX~44D>OjFl$3oiDy<H0HD=MR>*Dxw^=c$)XZ^N)EEg`i<4M%Y(`#s^8yTl<)Hz8Sj-|`^i8<+qv*#-zYmlc*!iko%!t$6m!;?x1i<{YmSwqu0E4OPl@{LVpC&q$GrA8Wa{ZbVUSj=sxdoBhwo8@#Q~^^c1D(?ty{f{9BD_z2hC8U0qVAc*%e7pOq)&S3nPzvNM1Woo6l5v}f4CL1Czl*FvZZTbUNQ;aqR>V$-fqPUL%)1@`J4}=gzA<-br`r6HBymgPDS~up-4h3mk1F{%<5Ktir{VzK7)8H;}&K&{ofsbGI}Vn4;EZe8Stq(rKU$GSF~~fjJp@{va5|VBR%L@=~(DMUftEML;V!5pxvRTneZiR32RO7k{*Hoh+VZsd?L@3tr;hYTUQ6zluRg(ZXao+8>kD#d{9TyP8>IyvW06YgcBWmt0uWQ!MHjIyE8#q*~_bvupnO~8?_6ksFN51VhNGB$3k1x)Q&t_*eHKu^y;YU9wPDMf;)4{3?DUx7iS1%JApEDa)H9q{mx?Tc}gfa;cs2ms6Qfxl8_J=<i`63;PUtbB^SgnagchM&G!wn6G_a{#En=RHT>DN+DkpKuW=&n&bb+wEhQy<{eoDTqe>*l0Ig<hUE(Rq2`7n>iG|q6XHNVTN%slKlg{TuS{%hIj@B{Qmv|}Gaymk>kN`p(h2uiF{H`@g7IBrv3+YNYl4wk2O^^s%T1aXw9^+(SbGIJG<&dsIgP^H3r_yNdR0PgX_qfb5s#ug^t!TZk%aKc9gJML52T2562yXjVV4yWmm(0;h)f$pa(5YzuFRsjLj2D@0nJj0)I{=~NC+uW?-Mu(ub0iI(s(M$)qJ^Im#b4WY&zK@{Cy=eH3hR})`Wx~UR8L!rlH@1ePtoFAk0lQ7z67xB@J~QE?P_~02s5(7Gl%8M?YKR)<7Mf=(NHxa3~nLw-_h}{3r<ykZusH;A-yXpvPpV~3qU$Q%NdpygCI;3{%sJV9rSu_&f;57T}7}()_&{P;?HO31#TJB)sA(<D=mWQtHB2`v2&P;c5Re`$vIe18opXq!;N))vCn(y$?H<jDd09(=C^~IQZV1;1fv6&&N*G4&{5XEz_9r+V4!~J&HLQwI~$LTcV%9*Ene%jg+hVd;`7CELr~8=80tC<v`ttBr1Qjm7ORkcaq<dEJ1hf|=+s(|!M4Px7+%5>K>~No5;tE`e8=FkZ92$IM0%d}TmjHY&<Gb&)6i905^=>PaG;g|<LW>KiTfY)e5Rr_-n>6q*@W`1TSC~AbN}@k>GxU!@1{cob~iSz<3lJfn%-}Dk9UQFR2OXoXwUv%!S_@CAD3ngdNM9|jY=x<2qlg!&UL#gcmwsd#q(@sDQhSTy=K2@O`|WIQjuo$k7~w?VG_CZ&a!Z^HdPf}uun|^uvC}ujU<+!?IcuifG9dDvLM$2<U%_<0NxcP=Wz<YW$TrB;Tv@qEit5PVwK2AA?-}yc8o~MG>>a(!sa$)2q>D{_EZ=v#oWQit1(}p@Eb~p#m69jtM64#!?I&99qfXj)C8H13$>=urGjX{Zi>2AMtkyf01iFcl;#gwQxqElD}^G$WXf?!38o;mv6gF-rLGJV@}I*{?9V}tr2WL3lMw@G^uWQTfw(=GUC?kM+Eys5tcWC+2putEN403kPH_`mKS%c?&!;whcUOYM2px=Lg11zCI>gu2Jk^2~bSYF;V3|u{Ko;y{i6}3l=9oN&BDy@|pK8`<!@4v+;oA)wEqI5(@)<xqC>S2it}M>_t6RM()QfJ~SP&;Kc|)8+*oAITS}1zV4bIWSL>ml2Z&Rx#Olz!^{%Ul#ZmN%VwS2_&Q~vFj+caeJs>{MDsMt&85z`sl!SBe0+%lH)4HzKc`<Z>=nXVDOz1YlI1KrM<fbNWhUM=LPC-ME7TnK6iEG|PBxmE(0n0EVS+!aoUU>@-yg!NrOM<n6KOWYWo{6{q^{E{PmI5+se1Zu{jgNS9Z+!3bK(E@(h$3^*qRF2Sk58i~IY{7z;TwEV!t{{CKCXe#<Qe)#-{k+>%NdT@Uge8E67-t9BO%k}9ICn_*gy4-c{XuX<^?7cDX}GS-Lh19eqUgl|cBRzVI0=l+GjI_4V12d%3W;(<wKijJ(YQtF!Wql6C-{R_1eN1sYldXtc=!-WZPs%B@3il_(|Mxnkog(gDDvdTOMww;<`kSC;IhW*Lx%bgZF{O``W+$F<mB7PzFgz6D*|Tt9W@5h=Yqn8nLuggEJ0VjfMZjq;t3v%Jbj{=csv}|K6<NBg&KIFZ1p<6S&9B;wq7OpKk^D`klC01l-YAwow1dt4n4l)SZbLV1zAEk5caj}%Z6B2X1EDUI^hq*Z;g}<4XM4D(Clm8p}u#rmUbz67@90y1@t1rK2e^>Z`xqlN`JC1BT&5slzv6I#DZ|)bJ2)b-`9RP$KDR-B-RdF`9z0nopwevh7Edn1EID1x#daNn=<XmgO6}JvqE6fJg=tA%%2v#^&8K*1Ia8Li~#CCCZpT8kgpHEqgV`07eZ^7WOOLcY#~V^O+qA#OEWpuC<3(UC&%;p%&KOG-Do<62Q|GJ-^g1m(LA<L{+Jhv+)HxQiR;ndH(B<s`UqwU6IsP@(cs4cV8I;7dP@=f8jJQvEa0XL3q=VEIj{)jNDbv@BuR-z@onncF9hXR(~}eDDi!`Fljeip3B&F%2=hO`A;X=GSvYvvnYLGAz#XN#KY7j;Sb|^HKG38twmv8AR@g)oh{1S9%KiJYS7P|Y2~WHWk_OF5fk+W+pJp@(c~jlI+>VWOYGCbq(Op4HK*2?wX=t~9_%@&85KWBO)d+>ywMc#CS!&=pa9#EXo;F4lut*SUyo8Gut~qu217}3`i=|De`8@X#nSq}n?mX|F`y;W~A>KkQp$(T%dS@x`XEb6^O5Rcd>~f}ddq`7NCh*|yL_z8s0+0lg-@M)+xb+uL7n5<)Wr5k60K%AMGM`UGKxw)ZCckZ7%;6A57Uy>1Qvc?kVv@9Ohk|pjZ-nCEE+-B1vt1lj3ErnFbkjY(f}>s=^4D^Melo5*&JWv}-v1jwjw`B#jdI>H!Fg^m2CxMK1E63NtS^cMwA}8*Eag-15WIpSGVQ4arsI#CxD&XpNesPoCfRh7&zA&^xA8KFHS!;TDe)ITEYXWhJREGfVOQ{W=JV}MKeZ&y(cHxjRw-nj9yT%4)H%~RlU$5|zObWsbwlU=wDCwkT7r@lkaPi(mLh)_CN*e{lxbzh<tGu@;GaI$7v5-HK-FtWsBjWXZqMn!`3qY{S~4notKp$+vl`+_jS<`H6d@NXbB8RvCw@1e{V2VuD&td3m~eXrMduyL@hGI>QyC{V7c!{LNK*ZzpZg=4eJKCZw<<Hs5Y#Mgt=OlO1~&a{jR&H<{fBvdRge{r_n33dkyL@5OAoS=hEQ7u3t83&6`~YAQKwFt5^#FiI8kWacM5!GcoM$ku2KiwH|S|nw+`;PR}D_Pl@9A`|N0PrR6QjDJScQ@LvACu2DxL8b&;B_!MPZ{$#G(mON@d>oPZ@PDDC`9p33cRXz@47_4wyPdJD+QP`<F#y?T}S%A?UfM%$KSjtfMrHNvZAs3l34ii!Yue=Devuhw%6Z(J4hCPm5+eqyB&)N!3kW>S?2)<cZ&O?RxO&d@v-l+7OseKEV6iT;3@uC5%`tcgTV23*I)0!V7+jm!W%cdPw>waT5xTy<P&-G)<xw<T>y4JG>0$u*~?I&k{1<MiSaU3Ze>d66@Z;G{U@-5^0wX<sY0*fM+E7XC%r^=pW5&);e6b}pRovUUc>>|Xb#&a;*LA`OJu@_4YNY&~e$p1f)9ZyWtrC7bD;DuYnc&f#Ze`DU;&#N8+#WQJ;%4LoH*mcsv~`FAtuh3*HP9?!~YUrI$=#311T#_<ARlW0ID9NUbTZ(jDN@yG?FTj*b)ZqhBLTQb9AGB;jaP|jmx7CiQ!%4UxAVk71(N@kWo_VnU%F2YGQ^6nAnXPo($)rn%;1d$4(2cVkj=OAbH!(<m^CLjKyULJ9xLm<w&lTHK^RkN$2hlwK_zZC;bI5pq0#uK6kT$7+5naH%n39!o0>IWP`TUU0G8w^<|Yq{XVAyY>|3vF-W#-`&%#*5LxCmVuZKV^O=Kwz{U>qI^a66c!sEc5TjW>@U-q>(lP#?62#(h1@}12h<_?x<yWG6Z~Na6=`~XNrX)VmbqreQOr~E<T$*<KVA2lJW`8MXcQSYfogbZU;K1f_W$ZdVx`&z0&JQ4gjo|9r+0!jbU)W1F2)_MW7zy+auY6C;scK+-l|oq}CLDSg<}&3u|!9^K&lU!Vlw^<bo5aa<Uf?;TO?dL+4eU;09v7brypMSZaR|XWnb{cYhjb7dIk#`2r<&?*tBxd1+JAF(Vsh?Qkhv@tq0h;EXq-LUx6mBnKy_JqH2a$lQCK(4mIV3PO;kkb0bpj4QY1G$9lb^iibho%_4k)ufR65ogC@49O(Fx+n@Yh#L9PtUH&kwj!sedK{amt3b^y8}>FOPDA_O7C`z~*@D*nTXjVI7Mt<1MUURH<TrAP>o8Q1a{$Lq96tA_Y1eP%bH5cXn!F~%&ZDd5Uk(sp``9<Ee<)Nba1Y=SCd52)(g0a<4e#yy$9%x%QJ@qpj2n?J&kImV@6&1Z?v25#1^q24$>`|I^pR)Y2zsDu3QC@4uGdU0YZ1r~-lQKWj_DVag$_(rrsJMf#v8sz*hd$czr!a&L66Io2-rcH?<p9_^cwcXj^(Tjq&-D_*!%G14{t1aQ|3r}<>x7)l~r+|PxN#%sm63PDU9e~y6;|`HW}NSEiMw`_V<(ie_B}n+?6D~DaO8lDb`NpX|eWt;Nsl!lJ^*v1SGk?ToRwAlYLEr9x_@^D^!A=jV%7lFGG+sJ8`IGGIXo$jh@vM+n=`ShNt`{6U`U-`qB3|=&yHb3$k^2o%GXMjne$$<|!m4h<NF(U&lFi&-!kT-)Y=KK%NB%&YymT8yWX-gb2qn+=sseMz?r*2Z><Q&2(fwZ->apwllgTCOGg47*sKIa~y}X`k7Sj`j0hG0u3$LQ2uXe2!a3R3(&w@)OT=Ox6un8_daMj4NIBCxDwl64ca0Sf@fF&`2R@C6#Hpn*EU8UNs1=R<-TC+*j#Ouq;#9O<N105K*l@q;y!tT42A|>l7?Q3O@CWwQL?>cEP~jpqzxyLam-hct)l5!SedTXhKF_>^-31vu9>xIFoZQ!JYv{C<7Da5M99t+NIW%mg$cV55H=&X{?JN1WVnFw9z)?2)uG9MD@gc<MKBZ^)5X9G8nqP>V4F@%C|NlpNh;b_KY3IamGgG2|1}uVOD9sT&9IS^3G{{I8&;MsyC92kXKV)(WClKV8C(24ATx52R-d!jG|ncBRUAyn7GaXU9|~k)nHggGp2PkV8S^?^b<+{nw~@i+s+Bt$HhwSTYH9*2*k%J6Vt)|5;358hZ21HvxIx7S3%^{}7;rA3t_6k*-AKuja({-1E-ma+9e<o06s)>I@~thKH_+EzvHsB<;PepP>ee=@;vubj2zOSh!R}BQVp#XN430c=zrV%!@WTW~Zq1K9_G@1T$`5}`IEqBVL(_1+w%)?AZNyK|nL3-rxsPN;v~zS`H+>hS_z5%WRw?A!W}qcXT{{<d58A*&nWOvPj-6S-g)6$O$mn~DFeIF1#RQbTM1&=n0y4Tk_<eRYURJQxfmSKbr9Elfdidb|ta}SUm(5J+nNnxYNQJFN7=@QRP(7gM3SXOw0<Hif7M`7h*H+d57Jlj?-9?v+@cK20-8If`2oHc>8aU7YX99NFh~PYk_NAhz69vxmuT}+k=p1mF%5;&kYL5`8k=9T=YfpORcB=;~EnUIDWutxNEe~6Xyu<k1?6``!p=;s3IkXzV=(5vS7zu)`nIk5ld*7O-)@pNSzp{wsjy71LuNcV4`gQv@{^<HNjjLv^Ir36>?5hidkG9KCD#Eh@5ukm|Q~8Nm^V@zEHQnRqgA)0^QDMAUy|wy~-h9JLisEtsw#cUZm(p7f7E=1=pH?!pvdh-Cn`EneG15w+sha_m6lu6vR(&v&I4x{so~tT*xq$4OC_RejVs*>?y2M=;KYFEW*6@C8Yy>!NA(Hz{fM!HOEL~SxlJ$rH8&hzcP+D_P`=55Jyl$d}7??_EG=x|hYryiAmWUdQ5{WZrAnJE@f&*xcT_jQfg?(b~6=YMIy@0JYn&JZbX~Ay+W>uYA$kE|78(-?O@0BaJR<|{-Ept{hhN@?=^;}jd`SGw`7@(M~jmuKs{6cw=l>vIfMY_fIqI{*YnQu%Hx$6RV4N-vP8oz)xFS0%YsiIsH(<ld(#F@?#bH6|+(`TnO<RQX2_P{VccHs9>#icSPGg=5{28z0}H5oC+>1HRd3s3C42nPbd>85V==v2vp?K5Gq&|Xc{eJ62AhtW=b&u8}Fu*GM7m$SBKCyFEF{a!aiI~sn>q>fPHm%jkk&!HYDC*LKa4+u~Or9LzIq=48<yP()*{2v5l;Oe8Oay{JUJk-GiY+!g5rBrzhidc0y=q!ku7PA~Yh;ia2cqZZ%fA}iL-t_{~E$LSnrC^4xSP(^&ut-_#=e;s!pzU+nNje2D8ZhlzJsl7Na+=K({4RTecWky7sURZg4I`bJ2uf9R(-9J&l(&|+XN69)3DP=z7iR-nxfiEd>MT)_zx47~v%VO}t*X-dZrr%2xs_Qv(Uya|`F1Licy^21ZgvEZ#N=Ar&F=&KdT{fDYp}ujnWQq*87eFBU;TT3ls?+weg<_Tow?lEM}3R}#p;S>%nRbSySP7^9KB?vLIh@bCDETdtSVzQVSLYo12Lb2qlZQMTEhf%f4(q}#~dhE#LuvEub3RP$}wbO;ND@E-u6BwrnMvuXF`~}YApdaB=pm@Yu3*mLjo89=bX>DDKIu?q<wzgO0+pP_n@KY2PCR0vaIR};&K1lWpw4F9ShfV$v=fz9~pgIUfo{9Yp;#MZzCCMz`MEJZU8DuFbE8wCFyBP!j*s>05~Uo0DAy?0OTDZ@(al&2G<glUZ$@24RPCEAsiGg<9)bd=ye#rE13>*P(BV-(XzTBQ(igDFReM5@<lJA&QwF#{d1!GteF>XoywV+lKczz2ypknh8fy8nw~J~g&Jb4n}G2@CZZGSQQAh_mI0NvdW6PBM^J78ObJJ$L0%ghA!AZi8Z@uewMAl=5@MK`lIYvuNJ*P~Fo+^Qj_8h>hAmkz=q~tilkdE>8%EdHw0-dG-&gVWB*W{ZDqg?;g3kpQusGE;>0$i%_wg#e{)C2x?@>BV8LeUanZ{xWeW2Xc)#3I@>jv%1H1um#`VwW7e1j)*`c1uC1-!_}Puz<Gwbhk-DYkMH%$=?)jHt^iNKcM5zGA$|u**AZ7YlFUVd&~dxaGYv&qRmD;o;?<r0_uxu7lfOf<?;Pl`y=lLP2dbZjy2HrDc18m()6Z)<cUpWbiEoXU=<3MJdQVEv^U`m3#NXAn*E)3eqBr{1r+A5fZBdL=1vt0|kBR2*fjdAhXLh6|hi_#7s3AByCuP<&O*kDcxRqHJ&!78v}+03A>?I<771i>R31wqvoG+C>56rRu$zA6B4-n7j-}hML(H|gy7>L5I(*T=wWrx2!^wn*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`aT$iKs8c#xUmfG(5Ey8fjr2TEx|I&Yuu@9=meN3FkO+y$Nm>}z9wej4abGIhT^cYAG^D=^9%O<vqS{cnJg{r$;9uWm>LM&d0k<#M#wT)+o~jJ>e?_j~ah?DH(!Q})yy0UmKbYNrFfhSJf?^%cbSPRN0u*jOGOS$RtDJ4aF`g=x=s?LrC5(YnJ2VDd7NLM+u@4(Mr$00glVfdgWl*J(<{|<=YB~Pd=ml+U?!&F@m2g{JFYukDH>sOa&B}PYrS|Py5xo@^WqAGC_Y?{wPI^}j!vzLiP%^t78YUMJ(1RQEyjMHvOz%<$Ao~N&x!TI_hiInc4B1aL_i{x27wD7b^#djj4CAlbwk|P@2-)%vjr#2~cEO&3Xdvc5mgMboR1gnyd~Q9=(3`WALvjY>%03QEg~ldE(jIsMD)j{pl+Z&F4fvWwo`fWqL7vz0`EyxgHMo_H#+-r95X#Q;4lpcs1SAAqr75~dp|)Mu^Yz}8F38K7Rq0i}3G0Rrh~CXMJ*0dNIR_7R?Cfo@JQ}rR>9=T*GAf}4=si;DgwIClvQU4SCqPr#pUSJVnl*1j?uXGOxTUzs7W&Q-oRc>kAufGpqMH?9{9gG=x}Y{H#o;%}-Mm-Dryj+MfqO3r3CLucpC<cH3k)_1e=@><DJHK8vOMS$)+kmO1!i_B!^WyhC>_aAN<XFs=y+QlIg*fYctG=_8udJ*(L@K2D(-s1ysdr*E8-F202&}6DSXCZyL>NjQ4Bi+nQ#Lw0KP&Ds5Pqvn!k3y8(}VaM>ZEb`hj@}0vbQt!D1F;eG3`_5TUKal%@RyHY26U1tfi_PL&-yIKKlALFDFy<-fFURIn`$F05m}nhuaVeU%FW3leuYQVk9UXBqRR6F}MRwT6zUK+@CSuAUTxSXN9Q)?zR_Y?~W5tZp?{vchh11hW{Mgu~_x7nm^o57>NV3K?4@Wx#j%Ntng=Exw2;N>D_}cOu%KN5o=kqKByQd#M$$e?%q!p=R_S{aX2-HAwltbEum@64|~ON)}@YNGOO@MvV6~c#mBxkr+&v-q-GnR6Kvyg?Jo4uj^8Po+LK(>=&Y!q<%#%<0d9G(L*i+k!h|~!_jZ1U*@+MwRGQH1F3JPuas}>tdQl)85w>eZa5f6I&Sbf>evRW@T;Y9SXsrrGi%lp)o#7|BfH*7KD{1P>nk4SzMEqEAb{7}XGxt-_S@>=X^Rj6=m<(fhPyA#G!5aM`zso6vw_Au)v+2}>yGYe&7|F*b+}2Cb<1++$KW)8`nEoEEwXfL^gRRGx&(X2Y$2L6wD%!(31c1|TzW%(#$#D8V0qUNg;*z1{Trg=aU!?fH>|S%=zEUaE!QHMx*!t@tLqE0OgM|SB&4p*&qQ^suB6t&L)nxLO-%e9gnD;{f}}95|1qQE;M3Plh>`b8{vZY+<K9guedVqiK3{vVK3D^@c8R@JfN>1L$)-{CeYY6VGZYnncLt}WdaC>Rs4_y)N4M~Vk44=QSk5g?_L+tz$<jV7{rECn0@Nl-{3c~d|018Mt*wZC#pcx<G3#(3A=+~T{b1L<!y{_60Xwv1ii(v?-md`(4+%cqWS7xIg;zzHDzS<i>z`J6hr&H3Rl*S!cfSJOxIoZK-=m@!^KAntN73xFq6iq#>-{dvw?F|1X`JJ$cY?Im8*xvb^$Nt(y$sel*lb3&U>C7zhy>xxKe(sF%r#;*FtmWB^C4iPDG)~@i1!<tzGzk-gn-b}X{iQU<fJ0?+bzvUzQM<GC^7=`wS;Y@`U}N`%rs#+-2GsE_>w$IIm@vZyyCUYi1&d`49RqbeN5zOnW^la)oe7r)XPLYd6dI(q1sce5R!(!9UZ<J8b&PlfTbLaF1soX(gDtL0<|uS$b!Wa#x4T3`DI*Zdv1kDu<*eTyy99@l@J~(4{yBk6w+(um4!PXNy!mY7aYzIYkbmN2{7<BpWE)3mV`kuWF8ETloHt~HQ6xQ!>>tyR$}<b-}r^0q3ic7hh@UZDmxnmA`scyu7f${K+8Rit!>(*$=Fv9XDq{p9$c>4m)y7@`BkYF=2x8MBw_MS#(?aBw?#@Mo+3u?a#=6ky1U7`U%{cPru7Z!6ronts|J0D7e$7VuCIAUi7#3FS+|c#eNxj1&*(|}!n@qn+<$_Hz$+zs32)5(=Oqx(<#*~(tJcEpbN`{d?1(__mHII=04UBf-PHy;LH~{vpVgmNpg15)nLx+ftr-yrnFlT*Hm;%b{DY)+XL3&0#ZU$?^1dad-zIP6d=dKb>di_5d~R7RR5lyzZR+z7j{&qLn(#Jg;Ws*L=f^Lv-P>5UvS21p&^FgZr#J8valwI%1Q)QdXl#u4wLB`sY0J<E$SYrE5!E=y{r2xZl5;j2O|v=6F8??Hgdzfh9MK}>8VH7(5T?UeTI@?8*%-^A-QPM^qMiQ+CcPF^Sb3GMb%;n9fU+mz;tp0F-$eL(j`@{L_~yhCtpg{I+2|TZA}|<~qmzzw+Xf<&e9{Bg#l>Jvo%7s1+az2pj}bK{{6R}`98%|Px>h=iRp%>hkrr#Mvb&6cF!#0mosxU%#6$K;z!I_SM1Rr2Ro(Nr^P!DP8k2E)_3Pk##aj#}ZN1S4nHu<%#$>R<CT>3K!8bou!hHNCaL)hEHY)Wc*iW5XJIc8ZS7~lNd>$b5JXt!=f1tXHviMbKYOX8_y5g64OZv8jTiVN((+G6?7v#ftqKD;WORZY$*11O-!S7Uuz2W+KY`NsRvVJj!-dZLl0F~Zp8~V<(YTKOTKy6_#Vn5~jsRTK5{36yzA%;lI1L@~3iRvmxjtqtZfo5S$JAgqup}5+*2o1fnV6o5VJ-T_6fiM@Mj#cI_56CeGLcdS2I@o|t$0>2!X$2`tf5;(9hP3V0-mfjq!B=UsXS{!hk5c`Sgc0Yh9~vSHE~qI=(*X^gwA{OVUE+qLyMVt*kw_2-B+6p9wmjqb9KH-AF-Pu^`X`7AIP{1>>&eL%#V8s#3H&$JEM#Rp)XyBMNTiu&e0_S9&p9ZAZEZWjZW$3xIlcAQ#h9`<KZsQjDzb!%Ges3S$##km&EI^jzzSUHXzaq`86hPCrp9*TJiIiw(fcdXiHImBGKE3HJo3JKh++44g5`3%sl5`%mlF^UQjRIIge2U-(3UOHcp%bRu1aAQbULKmj|RjjO)9mW-i19Fr0pd3!ExkR_3hHr1ZrIf7`?M{w^BG;4(9`#)(uEXw80KIX<1pJqMZi8ss>HVS-+|{TqRMI-MX&k9Bz?ApUgmt%%PkGBdLi4ZjthxF0bI>0F?Gs6R1fKsh<568y<LS--si=M^}?LYew%vSx;O-`#)#+dQ7l{J4hxCt4j7NLZ|@b>Fil7SF*wo+~37K&1v2_oh>ws!pRt9^dgHu4z{0T(bqboOmC?$3p_J=6MQ{2uzwoNMG!1yo1mB%b}zO2&JFVLcA!BDIvjfx<i7kxB50-u^TJv{<P%jLW5uk?iDaWTjvW_c=9WTTM@+=7x2<{R#i5o2cl-WD^kl1%6gg_M;Jt*t6Toq=Ad}rm`l!50r4KUg?w#K)_j?ZGpA{T?ZkpvrgtXZ9NhNN5*H_(zx0gRABFG|&(cY-#d0vG5zKStPqJXf%`+BMCf+xa$&)ZmuskAIS26heeDAo?zhKLfp<~mHeLrMstq$@4d&Hf)Py6ep*)TT77*;cY8Fg_F*Hdp1xk}D(`>1TEq=5uV)h5$@Z{Vb0>(bi}ISt`)qB^5#XdV&+nQGrY^wt)e5KiP#;Vj~j)3QK@lmxtJ%#;ss{HBHYSA2m31WemDViIjkP1>OUZR;*Kr2**>b&|qN6Jq78e(&E@W+++%;zQ<y%Wslz`1O^)d%qz_J>1n#)ud6{;S0i5eXsny0WZZ-RI%*IM6tJa`4y>?f%1C9BNhX=(+=@tw6S)Ao0J;DXKhYfBrPjvq>MsqoQVu8aey)*b6_oxSH4|OQg;G%!iR7uZ*G~2d%9(XiHgzR3jVfl(<~7=gkZIQD!DR?}zN|z_LCBU;#<^3KD6e&V8rrJ}2^n*gpO8jv<9VuPn-cdEM5ZFhdiIghB^WnmpXgZ^UgbcZ<`GiHTMx<bmXC;)pg-rLe;b<Mj30(uB372CN0*WJ9g$$_l<azCFq2ErgO-i?IGjz1$)Lw%9X$Uz(bzK#!;i)HLGJE`?-@ySERv>}r(dERx7Xa07!@J5AE+qBQ{uf7Vu)<yqjlmW$$k?#_SLAMvBvKC$CTVQMS4aY1sU4hpDL9oG!<>K8P_PRq$|#_<kfY?HI$OVn7VO|7)A&Ok&rQQiW*^ryre`WiNjcg7<4~gbw;j`be~;4B_5K`*s-l)7@eTkJn+fj92U}S6%tmXX~RwFwXc=PxMagOUj1514cHT}Atj&aD{K4G^c4vr3LHYSV-IuQ#mPu!<q5P>0*mlPF)ab9VbUy4SlZ;F`C2sc(vTgsY#yuvk@1KYLt)v8dAaV-`d-LUF<l~JoRuu$5rzooiJ8mr8&gdEoP4S9C6n~zbJ^>cJ4i?-%DFlh9M(ol(R8C3#F%osDxH2XcQ)ITk{9eijbHU~G@C?mk%&?CTl6B%+~8^EWRKKHX%;Lg*X!fVHc8m;ZzO!kD@5~>q_O3AxrRqP;XxUr4}Q{0Iwv6o0RRYmfPgqhnu%~K*brY>@=>=X@$pPl{zSJ#3)5$6Tx=-f^~F{^5&y~(KFCv7<{!Z*`N$_-1D&^d6>&z#eAOwbvZ)4zLXP*;Le@x*adRUarA5RVdwSX2#g?f;GaT6{<Q>&njfISpi@0ODimi?^6V)Yy6CF$F9-)#{w*g0A1?&W28HR+Xu?KS5#Joo?(f2X&khhrC(kFpux^U4VC@d0xG!6-MQni>!D^1}HHRwDLXx0Q;hOMYWH)OSq0h59VK%gill@5us9#%T@@N$!^63nDh(%fm94v^+_F{yR2>Y(&F)h~_~D!Owap^FiJ(jl$R1+NT0e}7d?xedE?%O=t6NE8|mS!_a#=7q@wV#9wNV^graCBOFPn6)>%dhdB4Q~a5cNit?6&N0pd%?L!qGGyf3JtCs*`aqB)zK=iIH`D^r0H|SUNP<13B3D)yNTfjPefw!!C}N^DtdM!v_D-;qgWu?3=x927ZLc%QSmzTZ7c2hU=EvnY*z4PVYOt^*?2fM)y(8#%<j!;`F}*KZ*Q>_Zj^%<|Q0<&-U=Q1M&Jmk5AFJ-G{yuy&)IHks9w_5$zIM@zZc{5~JjJqV%C=A9RI3R-7kYr;YbPsm*f?qk9I`ImS2`X{GX1>B)%NkA_>;TdM&-$dxc>5yhRx_lp)#y&vXf&zdvy6CT)=k!Yg0~e)uK*!TlYLIccFJgyoIr7!yfoY$APN$MO*lt5(9{!-NX3H|G)cc%0YqZ=tjq)?T9k-ulluY$%wfqC8%uJpUR4O{T5hM`Oj-Tem@5(L{;l<^Wp8BxIyM`ug4Wp=faT?R9%s)D6-oRLhKT|s^};({M;9-KIo&4Rx=CbM#s|x6xVwlHdkXYiI)^XJIzQ2Im7GpodEp;1R8A1(w-e%P}sK}03>7RN&S$pJ?wbr6ERT{tk<cHM~Gc9Ug^q@c`<vr+Nfe-&8Wp#B8TmU{5j!kU$P<Pv9|<L;#{bIksqD=P_u^2fR=crWh7%_Uhakl&2jnMCC^n%?puynfhyAhi1h$`YuW2~<fC-v!a}6x5iPrMQ2srgJY8`wRzwe(!lnOOaD@DG-lEykrr%f8Z&_UrT>A5$lA3lDb2I1-xO2<{Df3R4)}nE@MDuf6h;GDI=5(;>swDTe=!9wb_2du^IBp)ZEg$|uY~O*=@E?_X-PPFTbcxOF&505A^e!zfq$<)CoC(MI#er>%cZ{gM62;X=c_i#~FAe3WwT46-80l9>FwnSv5)awDcwSOJ11O|y8#$^P=|^kCdy`RKKS^bz-`Wcjt%n>ekqXTXD#H3jyufghu7LG3EgN!kJ?>-dw%)fK0fCrgS-{*Ut>)O*b3+0VJbU8{x?ludAah3t^Jd@>z&Ed@rL7?FTv2v=@xm^a6XogZ6b=rd`^A5Tn1dcEEWmmYlj9@4i2H2nu&@Q_LOX1B2{`q980ZiLwb5vBa`923aw%qW#FugA2sIc(L)MY38aD&#i6>>ugHkP7mWHpaKnSydEM}`3&omH&Tw{KUG$}{~-@<c*oaoIPHrh}IJ{kG!1Mn1|_Ioux1Jq>@pyF~FKJP>FikQp~v1Fc`Sjau|1$|6~HQX)%Y^lb%KBEYjKNEm|aj_^0rPPWjY6)`j!gCDd8Kbo^bx#|IAVC+F?%09}O064$6{a`i<7UZv-6HGO2_^mbIjz{&vKs($Fn8fDO6`wyq|L$ql#R<)e~>7Mu7?>1MMWNJrn-j!X4|efl{iTbPEPK+5J)#^HUrj3%Jnin#1ciw+DW*RcmW}}b8(c~-U)!%eVt{>5?^ru@O&#A=JA69W<XCANbBR|sT?w)fzSx75E$ga1WO$Rz;3{ziXEy_bwHUnWG;HJTU^r%X&2c4ppC_$TZ3Ax?PXt4xu)jAgXuI=FL^+ae&fvTYAkWRS*>Nq4qBh#OsT(%;1#jb!Q4dpW1A2MEF(j?1)kRytm&~NC;BR&Cqb-OloYUz_lPo=QxC1ufQZZdhvZ5N>zh1jVM=tf=70}OW$Wu9TKav@AkkL8VE~Uma}atZZX0T6>l!{OS;WG+$TlnhwAn+W0AfyoQo!n1*JnFvi~UVuy+yDVrj@4|+wk1ly9vpp!!x|?{H+Do%-Hdx%L0|&0q(?s_)wXES`1q)X0m!HeIbVb7gPyHZ@3O+PZ^htXk4tH_gwW_!vy}xC%q{RDm7lLd>32?>7#-bl=Bm?ZR(Ikjv8uakoH(znK0z(8x|dJ)C{xVOh!gba;;YG>`+2llJ~lwB!MzJ7-OJ?H4Aa1Y&-A!LMmM2CM>W1DU=lVBEUivRnUN9bcXM3EO^DWUsa8KeLRmrk-q<j!sK7<LJaKSd>GvZ@^A_Z2*1Pgc#k4$M8syUJZF019gQF?4P=P2<bs<^(y5wgRGwFQC=k2d%48c$sXQ$sH>WPi9dZ96cen|H;b@mlNy0%n5!bu|y%aZD>%u0&MCqpC+dd<~BAPF|*tAE}2xGPpc>j*C8f0>7=0aS)*z%m6SU4yt3)c8-S>VhjsDT#^aFGalxsQa^PVZp9o}!9eFC@w5e>4h2=fNB4hYZFWz|x~FF`&$%7(gW!uoHnqOBSiD=R#iO`p^tGv+8cP1d=g$UGp4Jj*;apIwDM`=^a8SahApCx|(ds-Z$a25azbw2>69fkhh7MtYL{9)LS6D!7Y1;(SG|n{c$}t(~G`47w~o$EiHBaH@k%#K51UpY0;t4xeL|9Q}P<_Chmm|B|Lz%sIpsjkL5ko_0u9v5OKV8Ir`ao2!@$3u5M-EgV=mPJ6zTXgljLOm8hdMK}PT*@a?%U&K+|Y)G`j($l2|QXWhCNVR9S~o5{7b0$g=-bt0GMSFGTl;$fXmsAR)ZbV`@aCY8}Qu)Vo4AKMIxf3oUxan)t57<2BV@>mGgqwy&e5D$ErhWUjsD~xmSk<^`o!5r#wnXmqR?M~R4NdwwmNY+{GyFK|=DC8HX$(2lC=d1#gpWn23g_e!Zt%&03^-mkG0^{ZHo}CIHcMIIl1n)BIpaD(*;25DEeEjEMVCr6}8}TLmlKeR^Qc;Vk=DHQK?ouU@b8lgZRkKpX)7e@zsT@Oj{J&Mv>p_x91mfVWQAE^3R=~q6!5t%cqca$Svaqm*NwcLq`c=l1CJQ<f3xp3^XN(%AKy!*U+llfFvZ>*XH|0p41X6`Pe3MD5l*ow)29y<hz}1NZ7l)b6-Vgzdk_286*ox(0eq#Ea6V57q$H&1Hb5(;B)-#_o4b0#NzRd*nK!Ow5$zbsgM=bsp%m7?pqY(_DtKi`pn$VW->=4dHnfmp&P7zju#d!r!($spN<lTV+08muH9qA@6%&O^`okyO~g#kyQ@)~jUSl+MSlzM#m9qKSev`fK&J^`RQj`ugXhW*k7*P9MWK&3uPF<kNXjNNfhbO1g^C|kr(HCY#>I5<PeZfM{aMWdO~S(hhVgrVVT?JMwjh$E(~#N&o+h#mB80&0<Wn6V=bLX2KlMnOjd07&G+Dv$?)jfrt>xaN9&#T`$n0L%788%CjKaT3oG0n3}dLl}mZnt;$PS#31T#fjd{Eq80x1)&DLoc29>N_q<Jw=EC1lC+rz?E7*3^{9JP3<emN<|=+m_HjI%NM5x&zqFy)Qxb~9gz}gF(1fnmA|xG$Db&XpYu5)QVA&F0a_CREoV0_XhlNYUIT*#+M)c(3w2fFpyjd0ow5%`j4cD<SSZv=#8f~%vCUt0n6j@HSwGF@>wzNoWckgadDnSQ$t?A>q3y1WyDieu)@p&sPCnr2TBs_A*NGSaUI;Fmc)+lZDzmB!pBzZ*CBUN(gGFftGFNk>WP##ws7mEYJLCs~H&B-fA`pV1SICdBP#3;iS%VAJRF(@jmY*H$5WOqI0%IaFbGm)y3eHA6ieZqNRDon)^_8D&tpYAJBx_?7D_qFVjCZ9U3afJikHj>mzM}5*=Ax75Pj!OQ8LW}-JToGs(4D3L4P3l{bb0oDdezVF5f>see`Te@^56u{2IHBdqofyh&eA!OOr$a5hDC5lNvMZv*<>oilHyFN74r;O=vzO<L5-X7;xY%gW?47qiZ1S>3cA}$%V0|yEVp(w$d;!+>oet7pGg`G8aMtKM`VGXS#$dhxAfe%wLTQWZ=q94A)5ZS*xcjM_l(n9cKVZ~7_NJyfsKq@GNh5oDuDk|LAjxQPvoSc!Glq1s$t^mIV`&5NzVoO#vwI-j?Cxr4V1go^G|E6CS|`D`O%EZiBrd&{l20pZuvGe(3#=2Y&Nr50@F}3i*#~L}XvD_yECuveIF~stm96p74T<9iMemX+Y~^TcviARGbIYrMxRhSHGFs9R+{Xs;{{wj#Jl!B;>hjZT^+qJ%^FNn}EBP_S%iN+CN}(5-$9?Fm`l7fgSrio4H4m-B*D2j&R(`#}tnvJidph1c^pT6QB(znXn?!FVg3NX5En*^r@1MW-NzKqp-QdtDe9$Qj=-7{^QQ~tJDe+Q(*&k%@h`8!oFgvimM#J$djcVUtM@qX*l8*2}Z?!l}`g*El@mZGUW;%Y(_J~Gys>GJ#0QzWQi9Bj!Op9GG>1wHPkB1}*#rR>;SeGNo6T4D<2~t`WPC+dMsj(rwGOmz-e#mwQyxNZ&0ZWT)c73m%`<7Q;G@bRJT5XxS5IhXOj2$R{STfawA&Uokt<(6`&=`ysaLUYFW&Zpp&TN=95cVTtc1q^hxN!d2r_!kq$y@=1R|2XD(J(~dOlE2us2D8gyoUW0EL=hS2&ztzLc^lP$LpoPUjKW=pTW+`OM0D^*Rjl;m|{3WM0#cKjKtntdAPqA3}cK%n0Wyy1K$GX0+j|**_kPbJcx)BEGw(=y>@4WnL?ImKPLwh^@Y0FcHtU~EK7n<fcB^|>0uR3x>y#Z#Y*82gP#6m&l9t_fmm-O3KmQzKM}e%l4Y~mSepr(zR;7+M3l3~0`s!h84_7VdtlU`>}d(hwa=?u%MupEX`_eI9*2_39)@Kbh;1Yq7qn*IAymcr`7y#wRgWNvC7!T>fvI>zMRUobRON80eauwOpiDucFAHTt#_pX!K@q{Vfq?`^BoYjOSZRwbmHbVbov5T87)%k{Kmpqv3~a>=93m2zlkNa)fB_Ra|H4E3QBQWh>dhN-l9|&NPAF5sdGB=v)aYoTGyYYc_4hyzqf}rBqjbfR$fCvKuh!SqA-%J|T}n)E#I<pi)&YW|&B>+3U#Iv_As`$y*yv8>tTt^{{8LJ5<^2YPqyh(*%KV@IvN{Em#qt?Ic%T%=h3Q*5AP7Lx@J1se`&&_WhjPw2XK5`66xwvCD^^P(hUxplv^`y0BP#XDygxa}if_wsD*XY%f#RTkCn_iRmy!P=X}jifTQFV8m&XF8<M`XqK%BUD!!yiCjhJwCpbfR*BM3m^0MXzub!3XrNQ8t4M5F<xwcZE^2_g)Q2_78a`<=I54p4|t(6-8E@R&*@XmD=^i>JvGU_m6p@3gq_OXy^HaHxPmgF^dX+}2*|69W(xMBw+FvSNGy2-i;X&gntl@h}0xgSL;!llo5sj)_LjIs1dabvjbxAtbprt%a7R7c#E46T)DSp8*JWfJ4K<wT=ULB8>|J`_uvrhY3Gi07ip<iik!8ryj6CaG;R^2}Cq7Ism8oAmZSn$ho6sNfaKqS23eM$;%?xkkr1dKcNkx@nlf^tQ{3aL>5EU(rITU!GSi#6e18;`uy7O4<JN{U?n_9ex*_aGw3}@B+;-SZgM2)PpkK(yfiu;SNm1YulDvgIlJPT!?cS3(HV1eFs!9HTaKJE)qe7{B3Bxd<5fXMQ;GwCfXUA3fd@2T0TaN0LqsFO0|*m9I7lAk|2IBRfeTpRKtbfa<7h-F17Ls&EFdnFx$6>c_;1Xi=A51P)y%zfVQ${faB771W|EuCOvU0@U6qgwM6rw&C6n9t?^Ar}rsziM-n&MpMCH?0-+kiGRK<O7tW(aEhEOQls*Nt?-0r_;>iLZCTA&4cq?nM&Ut^v~Z=xb;ndyrmqeY$Dl5?*95m$e)R*&^IJk5w{q%KS>-SqL{zA3tkqocDYwzkPczM!i#x|Sc0?{Kt9!fGL9fsgi+A78cd{he^mOJieX+)vp}?qM)KW4u#ILlqQKb)T>PXwxZ6WXUsbAnn3BWylN$Bs*8e1x=^YGWUnVW3IrlHc`vQY^<pHbWOe4iKUFsr#NNI&+}`Uw&Kr>M(?!sJ%X#kSS>qZG9^bzDD)7DVUj|gy>W8Rt5M1%mxz=4sH>2sNZd4|c6l_8^l%C`Tt#|h9v71HILy4}l6&ouk+P>DCsw-gIR2Q^eVcyfEIlwB2B@-hmH4C7uCqk%=`dU^^7_MbL}6)+k{i*IqV@18IxIboYkyb?!$lU-8l{wklq-yXJZ$s=YFcCAuT=`ua>~iZpVfBbT!0{J?47im<Bu=7ilHq0w!9c>BVDPTsC*Aqrp*_fX^T}&EILvw8k4!2LXnW&r8S2HVnU`rz5R4layX%rN$L8qA67bDlcd*Zv)RXclw{MNBE1n($i?N*ySq=wvhgYC5kg#F6ly#ST@X<&NOQiV3|%DHE@#&sHhLzboT0|k9No=PYoj}Nr;LwE3NElV@k2jK72^nL@O5k0(0cCUd5BfzSuf{;7v-Yl4D=iZdO2#3Ha#+Le_&X*rw{kru7LSiVfHSHyA>XCM%OYBD8nwEYfYnR+wEnmGl~qsC}2j>SlzTm{=f#opyQ#y2rZ<Fbm^Z@jGyb$6rao{!>H`zvX5&a>(NvO)<|V44zn!F>V{oCj|4jxMRQ5+Wim@~d?70XH3sT-QTlRuI1v*XC!f#f^QjuQXQ@gg0WE-!WfkR9;p48)`mye+`h2>p{&c1)m6l~5mWi5WSr!Fend-Hxa+&8*Du+2xR~{C%CZ&RX{Z(a8W1fnXRj`7XWmQ&Fs=g>Ji=uiIRfBS5QB;<Mv9UPH%i7Xlwov+Nyg%B5gLe}gNK$?YELfjK>M2&LN>>$_F}kbts;+39`N2U?a4=(?Spo#|JXz)exeH3_k#Qi8%r%FU-Z&*!UABTC=xNUeRCT3V)#-O{&daM_j{NC`Qm&%A$I&%wrN{KW>XQ5@C7#jWMCEjU8Kr*jNoXh6`r-)#KX>q6*I=X7S}9MkI~kNHD2|l$adEkLv`0%Xo@>+HO_Nz4J$2+@bCSE{=dwPXKIwBa;y3wgb~ZV^KdCvE+$2$&Dg2qz!54aVJ}HMKye6qqzvko+;*>u-shGGf2p|<1MiI4+GuzuJNv}5gnKnh~tzl!(uMM<VF78S1zJAvg*UQNW)jc=rP;ys#bWv;T(Q_`Hr$TPi_I$5NFXqmjJ+QB(<LdSPihZh4a<SciNDn)Q<1T7bMu^KQ8Mb$=?c^?3ZZyx@>?U~}HW8XEfXq{Linhi>y%7Qe%}8}-wl`87pIWxgYHZ9~0?ruejFfdKb#-KLT7?Z#r{06DB}j6Hqs=%W2C`0VrZ}}E?Zc(qk@yH*qfme-gD=Y$V69zHuwZLh_FA+06D1cNwUjZL#*JTL-K)Fdrth(>`*wl3bA1|^49$gvm9d;*9c5{?jnxf)K3TN+d{exS-{~x4p9>PCAd(EFt8a|pU^*>>mOQJZ@gszQ^1I*++r>tDQRV7_0$D0}I*+ULPo?#zlG#{HUZG4};N@K;i$i}pZKt|96^)5z3L13EekE)U>EQH-^hV9J#`~yjVhXc_L~a@;G;cIhKYQy$e<Ea1pV$@PxYZ%x*Aan6XS{=A%Ky(~?XPqf`YU0TM_r8#X6ys*^1WNj|LDy*?RApzb)LY0AP&bzWz0|AT{l59Rpo^|q|FFXMFujN@TZ9&%Cj{u!ArA|vgRl~91cfn@Zf)9`Sk5nsh#t>PY_Xn2M`<{G$_E^d#T%bEuHl7^l#^cd%mq#;-^#BYads)_D*+#tavh@I>okl4=E)3Xj25OI*T!$4>kXq#b_y8<>JlgQ*7Pn%d20aPze_Qlm)k7dw#93O^S6>X3d@LE}1r^l&1IMJa%_$Yg_9!N$PQzJejz-ii?}j$^3T~>?PBdfvdH&&S_d|FE9?fbh*h*Ac&xXc|MUlVxcS8YB9bH9#@HJ>|61jB9uYBR7xhD-r`%my0jC<lwRwVUR!^<mtnqbc%M_nlbt9-t#?+6@th8|(kW8ObS<8<;(6=TFtMdJ_Vh91xpHRWxotAtQOI(kkth;ozRtLt1T3Qv!Y1!8WBqV~ibJa=F*+hRCj4q_DlAbn<-M^fj-1XF5KMHcj1q1u45A84RiQvg`PRBMR!!ioBiHp`N|a`4vQx6g^U00UtP0c?r72c-n$n)*@qB4c<bWW%wZ{sXlPfgI5=G6)5KQE}X}D;l{CUjL1<{0b6ge8?tl3a7y59vQBse*fC)tW7R<<rC8WzuDNgXCzXgmxH7*mHpC`=HE7aL%r$ik8{(|!;sQ|*#!(j$c*B0V0tFOG#&8q$^X1+&s<3lRgjsIH4MV}s~IZXjuwS<A?>rp>1e(O;vnEhpnlj{c)Dxc3_+4u#TaDDZl;i}J~q)ucyexR4`}M0J*u%b2c^qot~<s#Q9pdkG}h6{HH&7Q<s;V2B!K0c945SzzwYEYG5~g}a<}UC`t4c&@H43=FH|tj@z!9anW29{wuC$ipSqvV~P;>;Lib*$mM<Oan3OWmy$@mIHkvL(Ujrj6jBtNLEX9r#&7VJTwnUJ$ydVXPoyB@*o%(pFxb4XbYTYfu_4bWr#y3E0pvKl$A%573d_dK(A!!$sU@ts3cV^omdkfApyfc04O4pPDLV_Kn{~E5<gVr3Khzbgv7`!2}9BuWf&L`5D)+W01yBGn5GN^0-r_=o&Bxn<~k!cDH>@FqQ_^q4V<0<T^}GXfbDC_NQRQ|BLg}r0zP@W&KpuN@j33Sqa7E(C4wvm6mNO5p!b@}UZpezot8>Hx$<R}8ip^DQ@O^VPV)L^g`YnSiU7sPaY;oBZ<KCvPN=e~m9H{i%?{kj_3e_O^u<1}=Mw*r(x=K@>Zi!VItN&-*|L5r7v~SgOtsg-kc}G#WCQ*GW95r861sw=?2{$Hmlg7>4Ktu=ZkGfI-@w>sU3Z_&3&A+4YDXa6=7<Cb1IBHf=pyPw)OOxV6&3ne_I6=}e-=jxN@xRTKNl*5opGQ6pu!Nt^?UZgQ3F9I03T@S3(4Zwxt9yIy!hav;=CTs6#tsI9dn~DpgkO&W=rv%we42Jdy7`<m77sBMI(MeVIb0}tTFoe!WR)FC|Y)bb~bwJnu)@of~iizuDoKq1Oxj>;v#Y9bU7)De9{4}D(J_7c10ZZL{LCfBr7QJI2F|5LcZk5)1ydS;L<KKUKZKM3L@tC+;0CTkruS5(dG>E;Ulf2dm6_xOHz<{Z-u`QXdB`z*Q3dE(B(K%=5LTSgupK~7=eDmqJbc328%P5y~Wt6ctK5|$sRXD(EX%YFNV_+eTj@n26)nSu)Rx)cSZsuI8tvR-<Frjnr^kOvRf7oy3u)h>3c%ti5E|}F_oRQnpSgW{6a03#vax>6f*D_NxFbgu*`K46%nAgNgqheuoe(}2S<L5Xgqp}t~Yld-+S%<cr0@~uc&ve2k_Q8A@Ls3*9OH7`KmKMAk@gue{%7oCYa2D%%*|u%!#7v4VlhaB<n?F{WjW@Tl$4(a#&ZCIK1>IQC+;7s>h$7B`BPj!79H*<Zi3KK#BIIufzwcP8Z28yp9ISqa*O9tiuXw=NLuYyz*R+qm5>A8|dd=U2xW2ZcqvrwB6hjni?M)vk$GvORI~tf_MQK0M-IcRN#nkY=-lNC@TZzvc@+knh^3>#DdU^<~}RuC$Zz4+{JQDCTUzygBqEM@q*J<7Brcy5DG5;lfC*njP)mIb{$Yep3JJuj^~x?;pxWt6TgS+2nt113`<><6PL~!QYaXfQ-EL|GV355|BCCiJr5u~-M#MsGpdro?~8daZB>6&CXh06SP1@)Uppe!Zw#pWQKepqqG;|T44r+d==nd7dpKl1?#{&dTs}?(mpC_c_q}5gQu@n9UXpQRKF0a+a@R*ay%H@d$AL;oeA-zK+KMvQFx<aeWX<px&Fmrpol6ySAj&AF3OaQV2nZ2J73y)h7&KcyDz(W82c?I6+wY&QY7nRw00!ANAcUQnjNX?L;bjeTzlu?yDx7Bf&PJk#_ybGZq$I|Zs|AJ-z~zcriUeuP6tEB+jUXdzSdTa%MWd7@teel}<8!I4+{bFysJ7Vlv^uZ;^)q44<qCK5CZc_<mljuJ$Jav15)<GANQ4txH0ORdA^TJz%2#VP$%y20O7(`gK2n(x_Mf6~8YIU5zaSA#JM%OSw0>xQ>lV;GrnnxxVzX9jrbK6xgb@C1#E8R7b9n>cm&i~>jAL0eDA{mA-gw2cnQjfX3bUF>i~_H@d2*miL`1rR0q6Ac6Oh((t@Mp+AB}EhE_mrA2VL!@{1r<XRyN`_xX{Wh{#Q9{;&}mpHf&|7P9xcN^#s+$_i)9ql`6Pu;8m<br`w3sHXHxh+{mVE_XF&czB^wBVDq_%$WFH!Ipp)<fx#~NJ(_iqsC)w_lYD*V|M6ry0pl~@UJ@@Z=Sc&n&U^I|iYu)N5`K^qnSlK<4pFbse?|G_KnDSP2Jz3qG!5WF8%E9tVy0{>8!XP%CzpSxXSN%{rSw->ESKtua>LzOw|)jrc=lcU4F4Pb557|<?-v!!n=7gIh1N(1N13z`f)qX_AMKEaGA)qu$TTTAq}50C_@b917-nluh!C|T%3t?TiNbMnMa7d_HhONRmB#?HSO-w^?$XL>#Rrx?jGycR+%q_~CldLs)x=w4M_y&lQ9J;Qx-1UsoYA_1uTJ-}7G)zp2~41>$Ynl+$roQS@t>9z^`3%&IWW8oScI@__QrFgdXht$+4?QjPx8THJ45-%$mJ*pSg<s7r1n%To5#@T=I~h*VDYtxr|@;p>TSM8FvYcu#mj}NP>@!qQXea8uh(v`V6VC9T_3V<`wlf=bNhjrNTt;r$2HOwd3MOeXe%UP3^UII?p~^iWPxbnfaVU_fD1g>!ahJ<yS{7dHUbKvb3kD`Q0T;f24iS{cB*cNBf*AqJLSS(rz($y`JO=lot7QVU=5o-P$QD}4lEc0=DF<rckRR2*gvGXH<>W!)gI!1A*9?~93^}02*y~3KICzW2awde9pi}0Z|GVzW6IycGlqCK)O!P?ZHJl`356N8OgzB(`0<x$a=W`VN#tN(EfSq(M2v#@+iq!b>r~)IAIvBZu7K4?XW&U>OEQFAy{+HfV#T1QDb<+8ncEQfAxBtnB>RRmK_2V+=_a>Tnumy7B5Cvu?gtru!_G;BS@h1<1R5DK$Z?5fKy%eAl%2nKy`vNE>&LwtBkU}|_kKu~Q^NIpT9l6?b6&WEaWDie%@?-Y6+)bJ@U7^zoR%3qc2%d3W$}y3V4-u3XY~!nWmzova3+N!V;g6Rr5LgtPqBccWJy1d+1b{(NGRW{i^pbz<3DLManhwM@oCqKy{rsp7+qzzN4Mkg3+rrFS~Pv)CFJhyH;8@CP)hJ>ML#fNRF8@5lghWQl0U_ewZ-!5B)oTlVg)^sX{GgW8jYvm7GeD9I}yU(`VuAA*Jx1}o><xL%QC~HMD)fN;RVbk(oFN}W_KwFRK^9^KT@3RpF?i}G=cT@;beX3-UBV31(PQ>x~%7r)a5)3#@mKs*$d1oBQ;AS3L-jtBjCsBA9yaTYA?>CDrhks+fa;8tpM#Ljp$VHYyWDcQt8uu2_<Tf>Nidy&^PHgB%uOdY*mQ8+YyE4bnxRiw*De{y1!`B8SB!J4%1|;XSAL1=;6kNnpfgH?!iQi+C^<dZRa#1hs@k&`+-ua0xTp)XvzI!pzui}&zH900CC~>pKsLxF*waLWTSJ-3)O0rh|ym{9~n3n#<ESK!J{S>@u+bSKQfa46i;R>&wzBA-j*RHpSGu+7Df@N)appcZqB;cw1&giC?pgiXa~g#TqeiEnKPclTXbV+d1SGO(?eY9k>tXUCiZ<5OW|0OZOw*vEnV(QO}J(rmsXR>0&UUs-jj=b@1<-oJMAP{vvEr3uJT|bwuLLz{S70CN1xFllOSE1`DPo?YOCt?Pg5Me$-Er=amU%3JC-`?j^ie9qdZTsO~bO!635L(-U7ZbtXUCVRcHA^^rgKiH~l<SeC}1s=S0x2iHfX@d{<NUhm73}&QoAhJFtJg&JB-zR3KF~(I9eE@nnFSH6~Od9<tf>O}f_R#qNvc4!Nbe1R}Rgu%KdA83xC)0dEUP<}DO~u2btx=rLE^qgNLCdvDn%2Bjm6P5}AkKwm)~<I(gXr*mB<@CxV)f-LB1D<65L6j|$z({PE%Fx$*`ERI>o{^0S<fsLL;2ld0=`$#R35AD6h_f@8rHV#X#=Z6_JDJtphD$%@)6i%?#O9lt-ucHh+Q0fPzJAe&s<GF0pN7!jC3D<cGp<JJX^KLJ?QX2<`*(n=;r$xna*%^5PY|#yZU9l0^y?)JSV#EIdTQeBZJ&by42LL#JcB0mSTNBm~Z76ShRurY6)H6zw>M$(Lzm)2`Z=GCFcN0XZZO8v5#{5xTzGvXab-Mz#CO^B*pt-KLJ>+`!h?e1Jr0mG52|y~~`n7Arbnj$tBouQ>jVk{Y`z)qYjSq~YG$Eap$c}w7T<thbKzydJ?CPj;Pc#-jFrsnqQfkSP*&Fu;=A6c6?VYrzSriCj0pzmj0scE5YP>$#g8u+I^*ti*cS6v(0eiccP9W+{NZ0SzujN>ZBt)&GvaBS|h@ps5ffyMGOOi|{soqI-B9-d2qHUA%Kn^ubv1JO5q_pnhVD^q|Y|{sLB6lr0w2b!9P#qN7NmLDx@W!YnHmTK+WD$v30RuusczubkytOjqCok^*)5c->@U!qa5E668^HV)jayvfU>w<04d>9`1bb>)3MVp79q=pV%v%5gSCMC#t&UE<W=$kO@mT$OIr3zy#35VSZbjCezwFRR1nC$1oLdgl5Y~ktbPza4EMy(6e@nJl8Tr5f&a{?E4xx&B*8@K@oHa_Y0c7-D3=LdxR+6nm$`y%5uVq_ov{uW^*HPdyLkX0HTQ1QiShZ%aXa<6wX`sDFS9q<lkp>GEJG=e_k77RCZflioaD4Q573YHHS$g^V!V896_(svQrNXzJZh>ij9$JK#^o$1r?XVj{MSB7kAIrdPAs7YTzhy&$qr%>a`ganciWhuPmMoY%v<}=;USZ+epNFsZt8>SF&6T**R8JGG@%8n88x|1KES0WuUBf~vf?x3}u+qh%SOutak!$IP*pRaw2QKIj~E-(LY6D2bkllw77w6AXsaB@>D@Lp~tTJ4Z1My&H=y};PR8GV5PvkGtPLz~Qf-G{tIaKb4XgsJ8Pm#f~FsAmU5>h=@`p6J%C2@#u%VZs#5KnWM5qUdtZvBrn0Xu6MS4QzY4zI-*@)Q92&Blj?*h&;ia!j13O(=1M;KhF#F`$(%qMF$htW^-}R<NG57Ku&>Dexv>-@g;@o)xL`z&yCia34?A^p`zZE!)U5-0OaTqznuZJm5%6IpwfwPOL~a3-@?Ld!(5z>z*r&89x)oCVqK58tv=>tau(DT5A+cG;jw$OPA~jz0Hl5!zV+e6`Y(LCsOXjKY`Q1P2~a)WYs<iFsT^E+^en*kLqL#Ux90P(fH<VWzrV4#@J|y?AXS2peE;+Hr=E$;L;M$cqo%M0{h-V!2vP=PT)0kg@e72M;mV9KpS=UM95fNi1d%NP>($h*!S<Y&1C@P6x(&ob1jxuixO{&7WD_eBuQdYOsq8SRgP$^B183R{Sc05?;wL+8r&h`|WP5u?zWTSRxrAoVdi=WsY?n44RtEwtX<|bbczB%>ya!cvLP$rfFf~wS&RZqfRc?}nOL(a3rfjO2<;d!|%-TYm!vn211{UpcGmTz)k#O&GL}U1FraFltfqc`fK`^Gau99Jha!YGO8bs{B&d_GO@vnI+_jDnl8f$|_%?}^D-+y(J;^i`S$OE?eT<4;YR>YAiAlJ#+(qBA=xyqSy<6YnGPYqjCQy4`ck&~UprjfJNep=&|JWm0KzhmVlf(zw5YWUYrRld%XktS0h0qYR%`1D>>-%Tta1jK%W|LO1^g}jjV?cN{LC^Q^daoUZLCUVRFsD*b!p(nGIZPJr~_l6;zU#hb<x)($49Yw*6V^$6k53}MeEg!jPjI&!OPxkvg*_)yWhEkm3z;)Q_l@PZTlCmMS3#rnYS(JFJ{rWj9K9no$<hxg`dOtS`?t^|5NU<GN0;Zk1pkggWtl>(pjgS34aABHJoz6|AjAf3oh09f3JhOFUG*7Gq{D@=b;!DzE=ZNjEK_0CBf}M1)s`bX3B}*mY6GPXvaD!)d;eOZw!3cJc$F|=h%o?l=SLh}57Gu+C@Qp0x7z!L_SY1HXs3WI{OXWNtKmz2@38~J51UwA{-(zOrShiMJvAAa0%v%PExEg6cP}CU@NkUUH`g^ZwCR0sC%L+Z6R8mT9-j^Vb5LpqiIoA@TCU)3#;9t!dvN$tRv2*B>fBt>=mH?WS19&})#R_u{9gz=X`Mtsr(PT}XsQ)iC464?GLJ?(jdP1&$$S*yoWe%qKPa@wZsBMZn`BMt)lTNm``d#P#bgWKEnyOj~eY;Zcam=V6#!5hWyb)f=7#Xox;_vOmGE0<R`i90Q4nlp`inP;cp#ubefe1o}^_YWorG(Z>2<OliBN8G*e=@(MZ#pl=DPdDzWGjgFQGLaK;Jcs}Ts|TQZmIBc`!w(ztC**`T7)GS6xHSU(0l}JAi_j*K!Mlzi^Uu(=~>bS5}A$lPnJ>U3%l)l-)X{t_cVe|z8?c(JY#&>9;&P#Ll2ZJ?cE&qy$sXmFj5Qm0wW5*?@cE2)`ok~!zA{JUl8gK3AlfuypJqVOo>Vy5A)nH8YF~bwYu31d!9pnuvuvr5QMzREtlOaWqmrJ@`C#JlZ}Eei>nhsyesx7B{8pidNaAQlGtnl^t4(j3vnA=aS}<x{iNaNo`_OJ{}jchDuLKvzxJm2U?tD$*Q^Atp*3XQ{4l_Ynm(YE85GuwTPQJISrhpG$kB~aR2gc2TyiR(jnNqZdpBdK8m5qUpnTpBgg7(k>?Nj&$7LmfY6=l)nS?y7p|cX@(~>=6o6F{fZH|i80XVnJ826YID<T@vtFq7>H7unB-bdSmB)`(S7+m8U3tgQ8lDW27#lv!|c7|zb!aBIyw{CY^r;R4Mc#0ZZz}a6)2#ujaNjhbwvqpoiVVvKwCFMK_C$ny(>YB<PoSH88xKm4HJpvodI8I2M0(Ncn3&_ctpKADl%J^{^S;am+Y*8k8fikO~vrTV8KToJssHyg3vNgUJK|2@%FQyO~(>8ef6NrbM!6n5k_Pw#`B^aZkloSY6f&I|FZVhbVHoO|?RpKTj?m@%mX5irDK?1{OpSz4o$Uk6pk-%n9PlG`b_H~$Lf$QrVn-r@1DGO;;BQ>i}tWzm2Vi=3YIw2xu296u>zVSCC5)l26;MkE~m@?V$j8aEEGh`I04uc9BXpK-d4etb`{+I;Zq;EUF$9-O-@xd3<e`nU5zw<TVhQyxnCP+HZZ1@<H^j~BGDntRnZwI7xOVO3;)FuF+TAl{It!iP@Na0LFF=Rj{ecp8<(G;B*Vnt-9BCpt$2m<T~6PtrXle!G^323Q#FE=?UeK5+-3=$BwaC=)tznBH&m(><o46(e%AkC3SiY*$c?I0svGHp59ARLm;32ln>myLA1zYm<Bq_X>}O6oV2(?&qG+q`p=3^!ekAmF<4vS5+>RfHR=1t3Z9@?cAPJ926K9p&&jXbX|8gD4g>yY;vSA2ofGzNZ)`Z?ZL1HD@ctDaMli6nq0Jl<bmjNoP$bQ4)P+i+Z^_^>Ll0gp{Hx#*nfq`6W?R%p^=Q-mSgYv(reHRs)G^#FramhL)g@-dvW98AaekDacEWH(Jp{+&d^Rm|%&K14nN>28hC6!p}7F6>67fm8F=*x>qQVg*lJq&Evqb(x%oXI^L776xUKwBi4gfl-tz6jO8k!^Ir_^9eRO5G%VBNgXy4g1cw!;-Oo6MM;SEp82kJYpMWj<o#Lb{AJ9<^-UxGP=M&90hr*!;Z<6%@`k@tGH7>VR5n}Ew0L`(JrO@e)>T0_*av-d~J`&k_QqPD(lcQhK3YRGa&UR{=XKHeh7lno@Cos$$%pR>TR?NfHUSn&I(@Y?oBg{9MK~`M6%8J(jU=P;bSdFwYj7vnj!NiZ+)3qu92=Y*@K-NHu3_&5gvh0kvy^B)u0C6CC(h1jM1hKjN0wqp3S;}kjQUvjj1MtX%2-oasFtgH^5`?BCgzf{m@!0K2XnX>klAf0)z;2_#3fgQGax~W*VxZYRU;TMGOdk5b3mBwz)qdo@?0&c6a5b!%;W#Eobg--zQwIy8db=7F!vi9QS6k`%7EMP@Fc<>d092a77>E->RVa#`Luu(vGd?F?25xc7X?W2fFYvoTxbOR~k`4$Cvmk`*GIkULK$8B2o5{!F$zK3FO>BrC2_I{${PN4OFKsqNzw$H~NF?9|KwyPA9VU!gP&BC0sA{J-p@ILaka-dS;~sNT{n&v&2~uwS2-Ik43jPdhb)_lHYkvvy9Of;EpS%4K$N5%A{>VG+W<-$8Du35j*RFMgm-nZYa^qCaz1r}xLwpxG5nWkM5^H80bkpD_tBluY(|aocKK|xiqP?2(Yy-M*0%)Qb<;=iZjRGIWa=fL!R@w}YNDAv|!Gk5?GPOJ~rMJZ5c=d_Yaf|X1Zo3h$;B%iEapcM$&%Usj2<l8tEE0SFBRl{EqJgG~H`ovF7aO8M@Dh^gidV^EvmwOBoNz+}XjPNBpvMu5ppehdYLDX=%c~ZN-`%|CM?2Jo#M(wXJ&R}s7yzfqt)~m|YxqU?kO8;l!Ui&qcs9T@Y6{DLEFH*Bjxc{xHeOjhQfO<@Y;>a)oBC`Q1Q>C|Ns5EaV2k8917B``TH`fy2rQKY3qYd5=?r4CwN=m6(|ilU8qcN7WryFZfzFg8A!TZrdvgGkNVsrX^W-Z|y(K7^<f;JNbcxjNB=`nv(c=~ZvK)Rukm4d^uSaq(R_*HXF2Ow7@h10=vVg0<j^mXDHYdUzY$CrkdlsdSd3fTx0IRxs=kRX<3PXv7KU(AkmEfJ{I4qb`lr+OBYqKg(MFiQyt5aM7KJ=DUZ^v7b3wOM{t<o0;r}FvqHB%x47_=)X&Lh3e7+q>OzKGITpLXtFYq~<1SF?|3MX9AH6DGKkxN1K4%)NoVP(##Do(wzaA|c`F(xo(P9_k3wN9rVCYPlH0UaRsv&%VTIbv(@O^PIPG3VGpY5LOkDWDo!fIqDfxNC~yJ>2pW`*f<E4S)sUd(%8b@oJ8imD_+G@SmGyu9Nu5`0d>#nC_AZ0Hrf&?y)B0=Xm9nagVnRqVi5N?t$T1ISkT9HzL&Mp?!|>~S)0yMUBVWViSeSBG&jP)=7W2wY9Kbu4>lIBXI_#u6M2{~nhisfU)_f_RJKHdg_3uVQQ6(4=|`H=UjBB|6~JZix$KeIzf!zuv{$7i$03oBo3f|d7r{qSmD0X8g}^?$rL=qDTl?TX1IhdYl`#g@Sdp#7I1df%0lE3jq+;-h#v)r}5>@5l|8P{G9m1OlZ9|H+hi}t7Nyhv^Vfp0cZ2>n^g5A?-agh&@f?KQ^Xv7DB)L<aRRf>=>BX(gfR+6!U8YsCf)G<z%d^DF0EXG@V4~`@ng@yB}TqS-=;FQFuU_z=U|MV@Lf|qQB<tn<YCA!8|;EP6LMbpL^R?R*+E|<r8u{g&+%0rYfi@g&j;GdD&_KgW(zM;d|{i`o-M%2R4W3+|PH0K!i71#d{5b+OB06zTL&q~RgQ_D$u`NIrfb#C{rmc;QuYWWrik9KA#(RoN1!{&26gQdG-p;DuVB483Zz1he_yS2qUO%b5=1ch3PQ|M2NL7=b*kb22cC-grsV5F~m-+24h%AX^OxkxHxb6s2AU9hFHe^{i5GE9_)CvCSEZ(^d)_F9d@Q8msLW3A^Pi2b?^qS53}wfE-g(Xe7@$~1$eKKm%;x8Yf%`lkbve@;a8HV<fS0n-I@aMFu<9?`mfwFJwqG3Mr?daIvmuFs^JTp4o#ogqw+Pco*Y$5R0%#)_q#2~-f!D3<q7`W6a$AgB{MPv{^VHC##*$vI2lt#DhozU`Wg;`X%(M672@O3RHtB#HeN<Fx{UI%|42Qqy0x1$N&^-Z4bYkzWh1D(yhqRbn&&7LU};K{aJS^$B`?4I0pC`+C2ttNcWw{b@`u$?szGx|&=G!MJwL$Y{X)di>`bAw23f@RR0M?4+<Btdc@ife$xb!7pVLsa3hzqT$7h<Q$3{824O~Br<Vu?9pSI(lIY`asMxzZpbMHCkbSjjw~bo?;9!|q4D0uX{ym><uL*H+alE5OT~T|=y`vplp<U?i>|n^TToa6ujabj>Zd-xP&(zvIa7|j2s!U54_K@smXwm6A_B6)dsZCW<_4ek!)seAIb~zL%FIGg<Ra1BVY!{OKGq$^OP*|VMI&DE<YuIK2#1Skg154~-w?#un6agk)qjDL{qafJ0kVc=t1G`dykpi{q{QJoL!HGm?pfc)PP`UO`&9QsNVwvNz{Hq_SKdEu5K2Jr;Zv}{ieU^$=3atJq8vbMZ9|ik818UPjtmoey&x>e`&zy1Kklc4{0?oMWSAraVWxV%r|eOa2vEhUqzwXj=vF#1eP7DWxV8KIUP_3Jc3R3lN)gF1`imd+IC!rlC%~<MEiGm5LlIew6yrBsu8J#6=@Mdjg4F^fMea7os%7Q4f#LECgk-3O=a6o5h*VBwK4*TBaD||I5IfN@lw}Q^@BQ`dL`nrRFDDzb!EAgtM?9r(Hl(Eyx|O(|%JCCi!C)0pZ92(c2PHPvIhOb$KDleM?p1?goBrs#lMys+gO5bmFOY#a15?)|xXic%7x*}_86K{Y%H2u*T<5=O^|_Ie{der!^WO|-SbmTz$@nFZ7*nc_Kh{}AkCv;8lvN6O`0B~2IborFtnUKea_*-in~k!bMuqvNSUAS^Ez|(dZ~HbGT7l&CK5&9PeTYwocxv1^?cmtV#O6;(Y_K?9C(SJcpnVa=wI0)~%ZY2G;U)R5lk%sX<%?QGWkL<`Ao{8(8e^v_20m^|&o@yYaDeg)Rg;vV#N9*&(Q~{Kbqw$ba~53}IZrmou54iG9vuJospu0St*E9gAVY!&vDlH?wT8#vXNCfAuh(cRo`MzOX8Ay(@1K)JGGiS>asVhF@zkUmhabaY%5qWh^|lAf7+bQgO8<GQg-)Vx=>10ns!_Z|)(gIHO2F|WGMOFzJg;>rkEy)6s?|v}hxmPaJssTsaN-AQGKwgWIzLZcIa-)R4wt>WZ3?IG1Xr$s&p;&ZJz5W&-U)2`h?}`&qnh3LUA9L_iTg|;WNAB5r|L_P-A)*7_OaoJ`;Yk@_gaZhL#78`u;gKTDU`L`um<zg53MYoyUOlVj!6ImU%(r-INDplk|q>6<ls?Um+4gCgneG3%9e!)!I+h6e)Koj4TYa*DQyL-AXRlDxKSQ>*&{x^hEV)JNEUrYyuw!*RC^QMG_%b9Xamw_MjgkN+&85cvCXFQ1SA${WmD(?`q)t|Qka*x0TRT%A;43sNwn&zVYcI^x<>9?JL=VOZL{0y`oaB{lolSyBshG=X@^Tx@K7R=0fMa-#U<+)CLv8L?kXv!1o9r!`n911gRcy|J=E@dVdmY@eh(QltA}f*k$Wb12kDHJi~neq9vF?QK7BzzaS*vX?G~4{1rsNZ-YG&bSRt+1M@^<}^9GgmGOHgFmkJ2!cfy!22hQWeAaEFAx;{S>)c*C<52b0-OXQP>d6Ip-^|%t4qZM-<v}m6bVB@H0L#+_9FO=rhLGFllc|M$58HI*L6PZQHlfqm;_)Xyn130M`GPnRZwR+rb?{$?cE1xf-N^kuf6O4~8)huyZ1T<6Q;bnv|`X&Fpi-3ystIt;4L)ad#0l%gaFggv<mxBsZ@0B6~gx_{NHh~_%X1Hf6FZEg6yCdRmOJ27JmcN%Ya8{F`Wq_!G+Mw+US8`LgYNfzFS-;1FIl+y?(8!^F7jdto83OIXj(|qYz;4^8I$Ct=N8xMeexxjk>wnTKsJ|44(axVGJ-q;qPhlA}Rh^)D5`MnhzH_0~2C5bs=fx<A=yH4>P<}`W@-)6TU|@w>+QXXH<&!M{Rcs{A-d}x>4AE)&SI5~*yv$1^e_I*PjeLwj`m)}VuNlK$-nB$9V*d7&M`3bef6;VP>O_^Wsr$L%IhFmKI{J0I--BtC$kPbnu>`omLfVK@2xk-eKW`OUD#GOS`qztONRVx#Etqpi^3{5tTXy&)$f&KEL|iz~$cbGrKk!>_7*>`W>7kzRog3h0^8~X1&Nr+ax{taFbowOeHj%RGb)kbZbICceyN`wys`*WYx|ZG5bUfWNXX7qs3G(|OM=a>j`r2bzw*%OG6<K&wmT@TZj#p-C_t;wy;p&>*DBp;Huiox;5FN5xZgJT{404#<7lA7jZnyIRU(C=<AjoM$@7&z}y56f1&po1EI^rsd_)h$pl&`pe-p;THe(okpRH}5KDm{7=7vDwBaG|?b7tj5G7$aX;kRz>xNLrf5HQx-R^|j{S6|Q(1YL@B$Y0t&NGmgzeHC!=(^jnr?g@5s7H!>*HeqYjR<WCV18Zb^5uf0F3s7kLwUX+6Cu61+^WMdx#Wgg=f6el4M6$pu()_m*<ju1y#0jbx&`>2?Sw?*(MpxGqh#xj{WdfDLB^4i>?VJHOJ<1+JQc1k?)EUq92ow{%H=a0EQoz{MFx#6)SiADsPY+2HG7AZFRo4ye9hN*V&NdcV{@~mB^jt_Ri)lE_hMW_sYWNeAzYgE5TYjG(8fYy?UNDQ%7zD*SCw+-ncOYl6@w>zUR6-?LV=F3B$V%4A@b4VFYZvtByx*{kLJS8!^?VZN5$R!aJeo0T7uH6fGq%CT#%e4W_?FiQA;Pla3W2@07v`vDN@hVPBaswsaj>D=&%|>7gl_1KaD^g$wnU>;E53?c)m;X!#Q;r>HDxfTC4>J*SZX7EOtOdx%@`;)hNsADF1sMy&p`~IpDl_&GAUdRn6m?&nJ;CMx@;*_51D;#@)MW+zTTw`U=tcnzSu%NxLQ8Qn7eN9(o$g_o)AYgeXdWdv6uh+WO`ueSk*K@ZRDP4y8LT53Q%nY<c&eP^N_l(jyoQ3G0M{DvqRHc|&{jva{}AMkeh^Y6wz|RBdCrmf@^rN0&)cnuZO4x^VV8-rk8?jpLurDssZ^&4R)Um7z#<j!f$CH%5?BVU;+{_-a?S?00TJJmC=&kvmfAkOd8izGn9e5g-~?S1TAk-gta(`OhXPR{!-Moi={_JNnzCJ~F#JR#8oGkob}x2enc%o&Js3vEyeZ+KN*F9GM@4L7N*!c$PefcKa-Wh0Xcb8ppgv57Ht*S0^NQml?YHd<Im3)_p|0s{F-<9-w@|gTu^Y{=kEW)Z1KDVlJX({-s4vlUtFoD1dlACp>L2S#X3zL>K5P@g8ZG1<M581jO9pX8dgDqv^h~6Qd0XIVOPMo^66;8rP=O$RdQm@6!1>DsO?F>6<WZLg2AA8yDFX3Fyy%FhA#*>30b*F2RB|W)E&=ckR~9U+=7FkYmi|Mc+K$A*h-eiK#CG%&2=@z?G0=<}Zls1)z1*g;yu&PM94_3bkfAL$p?5fkQmH?FmR|*Y@k+TKb8{6)-$BQ@|BQw!Xp_SNsFx)t;RRWGj3L_$2QI?ehY|$W%Eq%Bs})S%p*g8h9-cr&hxaQI9fDXOZ^N^l9r);*?);D6a>ju(MIln5^nu_JN{R!7kjA}EQ5inDF^-8&pxyHNG`CElK3fN13{8qgx8cYxQw`T3STH}#B4z^6#cSkj_58LDzfV^os%CvvWq2YIZBaxOb6%9*vP)l#b5jQ+nr5HEKLyjTKFP;MO@X)Ut*|nv2L(A$DclLx{YN^lwEK%n&ms&D-av|&Sc4nx-6r*Bk~?S$aljXoa<>b_c1%o$p~aO%3TroW?uZ;=7DB+1PQ(=nlI^x5D~9;?7Vg18q}72i=ATqJOS_5lpeh=AqZ98~AtB@z?6Jo6ey`!U;3L_^iRdY`LE!zFc!ly3`xln~VkJThqg3#_qcH#j*I8Qg!}lKTUpL-;UWvG^XxF1n^et9q<$NIo`1E*lm1CH?6Fmq(SXq<nfNfAf&y8d-=cY|T8J~J`P;~d})|iyFNi~kZlL?`x)F5p+eaVqS);1|Bph46CZy1Tt5V^3MXQOC&oOMuaNmLuD_7nJOo8F&dVbJUJ@S*-&r!gf#05sOun|G8OO+6!;uEF^~cqW!fmOURKVw`lVEemz!UH+R4(_{hQ+-7MfTlA+^TUu(kH+ea&A%dXz2Y0C4BVhh{{JX975^Cal?Q(!M#j`U1GZtOx<e_*;+=Q9qiTCZu<G3qI!7*y}cn%s~jQ%~Uuf4-g<jHvlv5;s?mOUEgt#V-gZl)t_0jqkjpnDkI-{0DU$~QcCYsk2hc~tY`Z?t(<^b5lSUDo~G$3mc3oZ<{e_6_$99a-rnbErzgPaB{aef^p>^rSeo_P+0%a3!Ye)f#|gM?yGV=vG&$Feuoj%G-U3VhS^XC{I<mEb?QF-FLfto~8RdU{nNJr~<#7e2PM_lm#xL9)ZyS+k$nXFb~^8T2W7!PJ|P01bLH|3M(*Az1)s1sTdR(Rbr-=+bee6JCE2YRPVMC%6Tw;JQ37r8Y{|AIVv0>amvGAwpgf|r9>;RT9zR>VV$;agKwms4i%p;rUN>bZP8iYCCkI0HiaVn9jPIG+sl0N3FS&3;%;G|o<M7BSoefkqu3x+!jB-q*Eqt&-k@Wa&l<k5IuFfq#71Da;kA)GO@g?M<tZkW+BlpgHr;BdS%kw5In1#Au_z2>Fm|W1QF{SN9NqS-MqjUg6a;z>&LzJUWYZiwXIQtnjuS89j4b`g0L!ZcJ##z8P{e@`DJ;IBxwx5DQ)|88TpQmV4TIy4ckby+;<|rAokGH-fQiDZv)*)EJNKw}^!Pn8DeP|3TFBaMDaPCFnhti@<jJHs#UTtviH-BLYY3YCFS9-(az8S>NIXcM^<)iKm(Wf)8@7?>Ar5^Q`Z_Qp*k&xTSzy$ci<Ihu9|Lg_M7@BvgQY4LZ3Wg9Xr_UU3;~SsHNtAyn#NV>5m?MceyDAq0s5oo$0NUNA}CZE{41V>6kdZ714~)yS_bvNAdu-9OF29+=%y}LM+`pkN=bWh&}}(Z`jAdIhK{`z{}8=Yd?Ju_^X5@YLgsFq;G1<gkg8ub={tX#Iylg*3y96lxeY^o;ba@{7L{_0R4{H6#(|D?-pzNm5HnE?xs;xT*0WT^VA5e7r1BggSG$FIn?mR6=5`4EbS^VP>F-Fj!A(A>?%6!hfeV;2ze?-TaQ3t^BcS-Ks}5jdUt+}27aFLbsol#Uo@?&Lo;)a7H$}dL|J|8c`I=H`9pLGDYmu>JyqbT?9uL9fQjQQ%iy8?CGm(BE766M=f$GKumt8C*I``O`5G$9Gk9gt;;gKahA8n4MmRA+i_9AQt;M4VXGM&)GDN{jx1c`m&W{PmPch&$06kC_)2|Rh_{U_=|OG3daIaB-YMYV$7y=AlwA{wzx2+=xGe!hTGO3PJ-?k;+`hF(_AXk!_MM|>}Y_T;i!deJnFVWK1qq?s;dR)S1H<D_DPJX+3JA;{?bHh3$Htf?G@#HJBHo<ADFh|}g2%F#J6L}sem{noK`&Xl7Fi`yb#C;I3>X7JFewe^*o66J;_<@~J=|KBKAld+L(<|P`<eaQ8G_)KF(T;<NZ=fUm%O`1|bmJAr6$U=}30*al1m<^3^(SBJ^#Yg$;*0<wB>XjKwfBe!alA^F2HQgK(5a?sQ_BuP(4#Dj_wnDnEZ(*>oT$9!>C}*q;cv$ceNBPFY5x#!PEJ2Ze(uMs5q98V6AI4bYgcwE~M*$7rCW61XiEIQ;xi1vHh8j4;!dUD|pDD5DaJcA5hf&>SyvawZ<<SuYRne^57WG728yRhd^s0sbdqrERISKpa7s2NVnbGI)_10-nT$AhpxRsh_xKP?1rPiC?p%)zc&@7Sz3MWLoUldhsy!fQ?J{|PiYU!4<-E<oK5(61T!M&eMFAl@!Jy-7b!o_fW%@EzACEa@uq|so;m~Wsj>g-rW$e>5@IjN<l-1;MEoHxVa7)!~DAjb#G{SY4owkYO8TB3y}SbpM06_}e%ov*Z(m$cX4mx);$9SGR;sw(c<`u3plS;MWl0MN9O#s5NFm-8gpk`lQAVeMfG!36b)1>ST^VYf5x69eMzB#BoPm_eP4A634*JYxmQS-G>%*CgOn4m8U(P{Vp<Xn)|_C)T_ulq)T1Q#nbScKE4b9%ilxcI#S%xa(gfRwvr+usMD2vASJ43_<{RgjdKKrg!j0fzl9M9|l31oXcjG`hc^6Nm8l?S`H(qDQBI90z94p>`x3T>0jd57o1Xv2vGsf-{2P4VNF~n*Vv;|z^V`I)1%vL`{;^=QwvK$a<wkz-{6Nsq~OZBvl@55oW$bm+<RJ&bpSl-$&^Nf_D$EPvV|{vUksuaARk{!=~89YrQHpcBV;-Gv?Vg!^AGe=n6w^1AltP6BtPQ67lYqIklE5Htb#Z|ppzIr@bW9s{@^<*0r_mb;i`0XoPgNGiuk<T2dyJwh?8}pJoKFAOitzjp(Wq+OXN0w@;x3^Qa+f{%T`T?)P7zFa|Ig~1{`T~hK5x>Vk%wV4eJq@MD30a6yrRnCaMoD%b08c5;oZ3g`FyRr}r}AieJOc2#ERyL#~MS*RDz@FaSFMXP~EPszH_|9n-mF39u&~{tA71x6<pGz|1Oa0L&D#;yUdf%e;kKt}?(2td$UNNb9YEMS5UWHcu5zW|%eAQ<Al>gXBI(u)}2lH9C_J7|;Zk{r-R*1OxW3F|zDMzIsF$7#jS6I;7fNpd(6$YenI{yzN+R;Npp<IC&2gmLw8FE1m2Wx$EX#J11%vdL2SlTptsi47#r}=GSPGVhr8{NnVf=B{8|pSw|6Uum9+>J@YU5X41t$b}?y}^1gi@xTA9)MqpNm&sx4^!AyA1oe}@gRS=AN-UUSE2^Jtw0UNQgsRQ)4Krj;Js3I1#FY1#@_S_S(K$TtBpAVXLkXv=oBhpjs2r!MNX1pD#G>X7Mq<TbVA~KZTG%b-4EZ>~S;8CUUmIx%Ww7^B*%B1seRhrft!^&_>feC2FHElzOb$UW;5(&z4-d2<NebgtN4jN`>uWxU$p|O!0#&*F<mW?tT@3Q~h{xCXa3hZpqNKI!O2rDtRvn38Pc<|-4U3h9&`IFin*Aozf4k|;L{Og=T{;3=Ac(rxLB0T#vaxFEWWT)Pc3^@>Wlg{AHYW962HIg3l8x407(M){*qimz{N+j|XC;+l?+#iJ%foe1?suDjA2mscn-8&r%Wl*$)`R2D7w6u=p5H*#0?}^<RsM|QWF%He@x@<PC6_4V{%-Uj|OIukFE2exxvU|hWcu!1w=Eq9Ds=007A^PfKME~GA)l08SosRQg0PsO~B-6nNV4+;@Ahpcdn@TjkSisPqkG9ZGKgO~w{xTM9fkGGS-UN4(W-64_9^?dhH<i#r^IuQzd}LV2{qmYHqlf)Ip9;MO<}|H!PNNn4DX3N4!02Asg|*HFOcn^H!PK`i)S<r;@$jP}r{T{wUMwjB*)=IIjYWd?IFR8aYH@`b&lcpLh+Ee;^;a%GDpl-ah-_1Q(c#ja_$p72s|hL3-dauxXbaC@81_x<E<gEH)l@RY=O#xPiuIgC$d?`Ji5#bIzGTVP;LFv@jcCeiC5$1me6}dNK!?}iP+U=o-57hP#|PCl`fNNS0HHd2K0!59b-{D26pPGB<HQ^xend6oYeJ{zC)ykNjSwxCN6NPzKo<a#_rad)?{8KKds0}p<2z^x;(t}339unxO$s;KD{32Lh~HGw=jWk<stDjTuoZ={(4XDIHGu~u8sN9Hc-i>;*oCc9r={H#M)Wwdt|4v2{a{9dQ}3tT2k;Q|Pt-79Xfym1G}p+{M*<hgtw4Sye;qc#JUJN_T1a8qNjf-(a8kJN1F{L2%mEZp1dokuq@zzTrz#U7-9GKmZ>*zHzt5%$H}o#iQBMTlvwxzxoGmckv-{A8O)w=Rw8Ph}2;lQ(Dtz`@Jd9>{#_fDvUb}87bd^Zj;-qM%XnhbyPY}`-R_%tibC%#+QOnS>H=7B*13$&Zy^4roqsEmfU(t{__T!W)FIV0Kf+92%NdfT{X)(O$6PQhILtC^E9!Em$mT9D3?2qE+`JG8fAcSu~UE!NAVEBg$$*q)&d5?+^!ND)LpqAMnEJ2E^X=U>CaQk8NmTcewF<@lgi2<aR1^n|FY1h|$irRk~%Y7R2rU6zm*x@|4n{^O{gR!ChxrFeIw~d*wY?p?E3mx%3^?KoJ;@Pq^uAnqu^PirrA5z^&_HiSm#C+xNUeKRobAIh#*s`7+r-;q=8B!amq92Nkv9fhhHXZNC4nj{x6D(@OhM3-wu<(SiPyyt#;53Y_fKKMpAzTTRlaVk|crxi732z_%+vy<-S8Q3kc;v>SP}39{jKcYyzL_kT;hj?%=hq`vlAZ;+_}$wV>O<z7B82pc6d*z7o8^Y`l75)F=yaH()k3$9@!S)oizn&2iSZ^H=Pb!LL}x{Cb2)fz)IN~J3?#A*?K@K+F9j*i0KwT*8Yt{N5qEMKQ8Ko<W$^3yX<s8arBh>B_&Fj<%U~?^$P16H3n7Co%yrvbvD?iQx{?99T|swuPd&JodvZujCL}Zdqowh%((6Y`#kP?|bfgu^?fM?>|GA~YUn$bMD?PkcJD+M3p{_+;){)SQh4fwYMCL`KfPmKt{OjwYlwFIq!3;`^kg>_KnAN^b1J6hA$O=w9Y`H#S4E|zkZ6nugj&C}q#B6Cwee>MVQg8RVvk%k7@ghAt*DFXqqpcM+3RM<mP2HKN0Equ8TjqqCPomPZ&hd^Cbl~si<MAJB*~jxpg|mEcXPFENopLq1!yz~HbrOp#f#|Ht*E`w?%!AD18P7H2WAtW%vDLOgDwG#%GNz-!=JQthg*N9&VE{OV_+$>?#%dFkThflLA2xapnAA$_knkOrz}kt-e~C7g=lIF`>F)FH(1jIT`3hioh<vQrw1N}(MZa?e&bef6bjD!c$!wn)CL>4>Cg9e(Nny~m3au&{u@4GqXrk4;RPEhxAk#2xVnytX;NkgU#h%VbB{`mvLz`B~&2Z^8Lv+WBT8kxQCwIXML=VFK%@Zz3IhVUEtq!Yj=14e)_Kiu$X&U8>ou3$Ug|;M9XUA+dhJ$;lI=HMQJ=M*h%(9EI4J(MMCa8nVTw>xMmZB)}q-Ll#A_alGDxbA9IU}@49x1=w%^(ZHwI3bZ{A5BrqD<J$dr*vF0Eiyf4CirV066sbW&wrjK4SF!M%eyi<jNv8H@54)7scl6%Ewz*HPJ;Uz1s$O0#2C)!RU`{#fD7JeYG_=&A_KAL<b!ZD$kRQB7#4~^_laYlt{BgIc&=8z8iY{NX!wr7Ep34j_G8Qvu{SKHH4wkLUV;Uih7vdsTjLA=4*(CfnafSq#WWg^+%fH;$7{62{P8Sc=f=zRx9_9uFs}~n(+Y8O%ke3r6KwP^dx<znUYgoG~Db1&aPW;>;$pp(Bu~PHfNM29XMdRpcxh+>b3-T-4Dq!!!nq?WMZJ3Ya~{RA5i+`vC)S%m(C1eT+vkNnd~5|0+YcBwT{=fwtP&S6C;v^lSCteRdf9y6D7+OMGPm9WLO1D=4dj-AS~$)W9|Nb+^pk}p@0Y3322p)G%c0U)8L}cCU@@0^U9a59q;4b=n4%Hd3K_P8C|BXn_}skKF2F66cXtKx%KYb25J$*oenSa+R5$T0Ge`!lDDX5H#8mpXM#b;Ng8KY6h4vO4-sOc;D~k$BDw*Hsb^sY@p06qB<O7(G%I9*aH<)T_rr9#-y84lvMN_3Ru!_w&RL$ry-aio69HU^B!p?&8=Hg=C}|yC2uR>(SW-CzU{12y(5z(+gqJtOwj!zY>8OWlWyU{Cn|IDAL&ZE>Mxt`4Wx8S*lV<jN%+@@<i6iP*YOK|tpuOiqfsL_}?1#aj=Id^E{3x`x+n99rI5iBSN3;uiXT!5ur=vzK)z`(B$%@Y1p)d%<aDX~2tMi&-_58->6GLng&j`mG^@K?65yy%M>u$fJOkYWd&^OhRZFHhEgq>;aRJSveQ#ah;^XC_z*WrhcpGBZ_2%xJU_*wKiZ9ZBJTo4LloRu(s&x<My7^jgze0i&hw<XBHdj$?Q(r9?5Nut%CWRNc=`KZ81lWtLSos4a_rNc8}&D6H0ajMsfU{tjX@8cFCnhb144@!M=B!;{Li!eVB-cZE47AAgOGYbFpsD09SKX2|Zv#C(+DN*3T7q$4x2Kr^mFru@}Dj<X02b#_tf&_BY1inBL#WW*CDNht3wSo!FB(R6d%zUjS1~!@UP%@R!QqUXvz+21cJbqeKu9?|vMKIe?9SPyVz6l@piLRId0qx(VeBDCx%pHorXT2+#4K`b~GgAX61#5^!*PP|6dl97ljrc%ie^2V3A3Ez;c8qh+`GAHkhaQ$e-s^VnoG=Bbd3DdqB`l<8CFd{;bHX<Ro{1F6nfX%x*k0@v{=P*d@godQ6(oTTLlk?t1}W+a`9I9E*-mPpT|jwsYQ}T8Y-25)CKBV8X-F728#OEuM31Kbb?h=1^kAwi+eGr(#P(zo+tl;=h{_w?Du^Ed?Kc=O@T~A0?u)Z&`@li`R7sv?A_LBVXT5h)@KKVX7^k5sZ9tGNFbA593aRXH#r#|_xex-uHxWYia-61NBN`BUBlOXkKlT7s|4>A<*)HR5+Z=TcwjL%W&bm6?(HJ3$8~~9FVvoqNc-dII2W^}HfB86^?}3yxDn8gXipi7Eyy|M!WujzRnub<bqLjUvspiU+W0x)!J?xUdobc&is96IRN^1+q!056i#<l+~R2>zXEC1CT1UR1^>z}Go2g`0nW9?5@2=Wv9xK7>v+vN0^`lj40)XajQt}fU>6}i})=g*qx7WyP;EN8{?Zmy~Wl;VN<{pOY|>yL-HpyXZi)?$5$;ym<5F9>>6Y#f}|JRp9<%|xx#Elu9L`0Uyy#=Cpc>a)$#F;i&SFII{y7aW_k4%PxIh~5kMP&<~sMhqH_^l@&=yO<%}WbA%qmS}O!qOE%wqhQmVa#J<1dDE1`OI!VPa>S0PgcEAelNG>tZO(GiZ20;nS0#bVFS$}l0*2`=(URbk%M=e2_*6T+m7%>zhaXXE5Rg^+2<fW10MX5BIwAaJHc0f&76nBPuP`m=;!M4l6+q&g!V4lq5S2-wBY8fY#HWl<00wZ2CE(QNSWwuh;lD);>3y398+L5fybGH$Hzj4H3Fn@`FvEJpX99BodjN|7KW*}|d*tTq?U&h!t)1Kaece58es<OgQ`tG6{%LZ%m;T<<@8s*;d+sYwxc-_tvMN6ABIbYgntbZyE%DQ_<?e(8?K$(*Q#(mB(dLO7X`YYm*VBPmScd|ItgDj)0tHQFsLZH>r~{YGtNMlVz?1?Blvhn|hk~(|Mgdr|jb`~+rUMWWCM4j}OfVoH0wx&d;b0sp(>S@{i!=+2NWew3Ve)?4wfSA+Q+Dqjrz3G>^tXF<a`v|R|9gMykdxQBvcG10xo`d16*v1|vis|G-BwrGHD8@vCUR<OKgH$dU+(P0#fdp8as!qQ3w2<1piWe!REj7e)zEljHKamWyBaG{RSC7Q*&u+jO(-#F9f&|6ji*C$XsUstkUB^p7p-+LK#Y)#sEi0iqew;+6QTTk*Jk$T7NH7(up84IHojN4q@qLRcFvt&Bf=_6KE>zWy?woCz~C`(nf0lVxEjniz&ISoQI3al;g(QU^5z|s6BqVaRaLW)+{9|;FaBm(w#hb#nXU&^al8B@9F<;UD}H`mH5!Y8Vc3O*Mv2^{r||Vpmz|!Oq(#L<k;3KSJXCr!P$jp)Vfx937pT%`fhz1aSb?r9bbx?;KAx-kTvmlOe6GsFP(dr?kkBdl>{VHfDiLDgNufjt7UCViWICf(;!qT-OM`o;veZ_NBn5?ZazO+GIg(~Ug^)r_(gOmCObA30at0xSh>VB?A|inVB9bIYp##swiQ5%8XA^9)!2pmfM_uV5M+}AxK#2$FkAOr5+>MWT#A^|3^1v}6D<FCtT4i(Q0K_^eQ>xB=@-FR(x%)ZexhdEs6v%U!#;ZQhFP>Fb_+jES+Dqz44y??5pM()<80Y<LZ#swu!)hG#7NL9|E^~dm&S<-MSe`g+vPm3t`yb&Jj`u1lAOmzF{(PF)1-UI5#>xvd$8^0n&EU_wJ8;dB5fuPPqaGE6a4nW^oO9F9!&<ytU4t{WS-VLj4*Yql<j`j{ta7CzsyF=WLuwZXyXy@q4u`)JL1T5JD-a5D#0r?5t$prFK?1a8`w+R#HDHprOT{2b3`1j57LZPEb!-9Ko;07%x>GybPbx=U0-zqA#{wZi#Z5X<(9KYlM{YEF9#tjVMTrYb>jPcJccc=8a&F5zNa$%!)`LiP5<@)gpk!f?41#z}{M|}pxO|eo&E+TzXul~(7@q`^hd)WCHwl8jB`sq~<{sO#Dy>b#uPrqh91L@=_~Zb;r&;&Ni_$0oD}m02h!Z=Il+sjLrW28}3mp=XX@dBcn{d#|1*){zO7+dBv9iQDFm1V&gGW5^jT@O8T553X+W|1>9a_>J>dU4##2W++;TMHKCnpX_^c#iYW|Xy8OFDhGFJs_3ZiZWARVg-si^Y1OP+nGD%Vqv6H-+llW`-ooPsH|G_S{C`iHfQ>l`l@N0*@vNF->GayPB{T7EnO&rdZka$;#W&ps*{%H!Y0^?rbIev!pap?a!fROsL9~VPRPDrzpFJ9&d7XyBhrw1r+JF_>1vFGgXnz?9B{_LBx>7eE`TpoSYeIJsamnos^F9YWfgMscJR!RgL(CGK+~Dl)=!&vNUxG@(DfG&}BYU6Xg7^vPXbOmk@JY5^D;7Tk(0m4|$?RPA7pp!()YX0Y|{LevfR^u`eudGUzr31^qmbI#2ZR{BMz9s7=!xEUB8N(u9|itJlY;2P%ZLX3s(rH21y#cOM3Mf)rcY&ez|W+!ZC$rC`*(fDWR<3PW2^`g;@Kv`u(vmtaTHaCR8NaYSuf=2r`%oYy*Z0ds@Goy{wj&iiOj<k7`{7inih$%^=isHL5a!deu?qiz|#5q#CYjaebu1;y+0ux=9~DwE!dq;4K2YRmuJ|3qs$o730Qkl#kn^)Or#06Z||0i;h}ldgD5_y*2IH&X)0$knZp<H(kXwV=Q%rfrB_a>a`a1yZ*ZX@^}`g5RC6vLt(B$+CWKxSg{zok9JqlxH-JIS%v0KkRJV(GPq8^t(}f;=(>3maK6y#CJm-t$2IuXiU6mb?MUbc~Kbt$bLDyQP-~1q^W1Q-q{{SKweT4pd;u|5=w?bVpr@#-b0B}yE%hHQy=Hr*Z~z?Co7}&)|2+BgHv(#x&3o*s#e$IA4vRmGCeQhOVFqE(nMm6!J&?9#KB?No3woR8K}kqpcE^}$Az56ve*#NU>5ch57l)v8XrnrzFs}_ZyD1dzjQT(894aB_*n-kQX~-rTNwka{#>ptROG$3XT}}=-+Z2Gk|(2OD+#D6srh#Vg!a6oc2wq3S|*?in%W4#l)C(N>P`lDM03N{k=v-UC3nf7t~3qHqF*T?2S%U9{M-*vnC5I0J0RnaX~79Cpn{*$^|WTIb)dxN(UnC|^l#(I`T>z5bG>V;GDrf`T0aTdaA?ZjygwLfQGmaTvsohe{}%lbZ>auA8|#n4>K`c~tED5V!}AMNGJFCSw)%!-U6jkBCxqzyS*)}oORK%{lRY$m-^pKS28C<VS>%F}C2gy9BQ|H?1ebQ{Gx%)vy5OQTbVSE^A7V`|m;WoEaIXFA$-PZq&wrqn`t*T7CM*wqSRm7}i6lkBwja*dwF3Up<m8MPYLpxk%cWRggSB$>*u1mHmuxKZ>_P-i$PFUm+*CGd$K|=V)&$u|dKbP(VKn^nma*@$<TyG#Lrb$}VdLD$O>T;@qNXvv5SU%NxLnid*S;W!4G1#;4?T^$fY0s`@qpw_T$j6ii5<N$DE|lTh?Y^u4nyn6f%_5Rlz{y*aB+8=DRwBRR^O6{hsQPVkt2T&H*_8Miy$%q=)w5hn*J0WMNY_6mX40wlYaLmzHy9YWni1Q>IVpvzsl0df~CxPkk7xpQMn*c#IsR?j`tXnlqXbj@^L5u+SF9EG6`T2l`-&0^^;fgoT=@DIh@ijr`s^bCFimUWkO`&8da1eb0vc74}49ARYn{t`BZil;sDQ7^_AoqPgM^z5((X%@UT4_9Q?_IotDW8+<5w}EFlG@v<p;3!-k<#%*J&?ne#grHh*TMUzvrHw9jKqML5{0n|#x`_;1QO19^(_G7mg5KZk)$1dY?0gpvaGx%WUtQG_c(?KxNq3Gu^xMbLqzK$_b7=rCn`J$6Bb9i-~4oqTV?C8|4CmMXfk&*4v3VR;lV&+%EU>$rI4@^TGHmoa!-P~XzuLs2-%*F?wd_hWhK%x&)fI=LJf1X<1iLM_@rMe^Nb2qWK2a#YUn!nu!ka)YIi2YV$c#N7$vnZ=NC!rZJ(tMuLonX?FTh8dYrS_Leh1IpQ{NHDO<Zqfz=B`G#QBit7D0|*Mx+y!L_?pbhiR|t~b-QAll&G^yT!TA3{|H1YT&IM=%vIC(5o5XrRQHWWJ$C+o9$<21u)UB#)iD!punTUpWJZAlNvDGfmSnp?Ph?k1Wm0QYo*2d>LTg1gv)Lg#R`V9-KH!@yljfo5RO>MZsH>6BUux25bo^q?N<xyLA8IxS))ehN9W;1JM)mtoVp14&-FG+3slJs2(lamu{%&XmJ9e?+F+6AR5+ir5RA@sytx#v*f7ywBKJX9zw5L5w4(UUA15vsG0exD~5NLn!RESQjZQl&!S;rVdz5`)FV<FP~+`r(N#PJ)pN$VL*3m_r%yuz(atMHEYf;o)4k@PQ|e6Jh)Uzy*+vha*MN2gQS-B4n75FnnMhG(^#cgJA<iL;_`lAw3TS92-6^V}pPNWI^#j6CM~ibYXKOd4M1djpqb_3yOq;2?rCYA~E40RVE}Hm{_0*6BUU{s%X&QKo<`KRB#}}2{Zu%h7@6#kRpiZ0SBa7SedvXWQfm>P;CWThHfeM<m69y23@i@)Fx4?=)?k3<^~KLeZ2vvlf#Gx44OfidWby8-%S}{5MglgV8Wz?;YkT&QDG596$ihN5hV?f1;>JhNCQY@0pxkAE(sEaqd|j)hX-SEAkF5nu&Ag=6rhe|2_nZs01gWe0s?4w(uRRe1hO%EAky$~;NcN{cyvG`BPS_=Bv8#@GK4%%9+VKKHWEW-&^@3<CQS#WOs1So{Bj^Fx`1)P&@-7#Mxlh6Tnhxo#aYI35SR=Eb#x?V6!d5`9t_%msn}2gM1b)0KpT(}#ylq=DNR6|hm8d1q&O^W(D;ZlDg}Uu+;M<7p2`Ig3djkDjR}U$0+E9|^yooK8j*>{F(o7&G*$r^P*RdgNJtV%2dINaMA4DRaX~2BP>&TBbV&~uRz_Abl*K9I=do1$Y)aL7j2#5A@mM${3k45yPBffK1BWDoL6oVADy6h}J}4MyGK65Lq$f-1APmtAmIoI&QV>N*A19Qw7;Cg#K_waVfO*tHly>p-n6V{-$c7>aixWW+2tx+FHx+IltUyFh$~<{iogh3KSzwT*jEz1A*)y>1^u0Gb?BhOfcs7VIc);8)8}6}0myZqUBR#h$3l<AdM-+{8U|c-dNPsPAILZnClw;{6-6Ul)L>V$r_#1Vuq>RUT8UW$wuz(~T20kX1C_|GbY?Kq;px+TnPi3O%E~%4F@}?@ssW_X{^gR4y_Ls|()F5-%ZnaM)dmZA4p1VL`DimZKqA*#)v^-qULSg~rN#sl>Qy5Etu~hh2v_p9)3x>mz$z&+cbGeYE^gMaXLxO}A37O1cTm(`lCeA6IRCy{BKrBQ&AkImO;EpATD3ODaOu`eg!9(OESpw%tBbSJSNiha9naoBdnK&L0ASa<m9}iDQN2QLA=okzL2*@Skz@f<s(L^bgJgC4x9m%0UAnExKp?EA3vQ#*TfI6U#6D$rERtW-54wyhd0Va_H1`EpBaA43QNWhVxcw~sc;ABv696+&x@I0wf<={1x%$o;9GN1*}h7gGF!G;M3OehQ-6A0vOEJS27k3nc$9=N2X2PzN_pa4agQyvQf9|<rnkhtIym;!~ZO=bQlk*d*@ZgP`%dWOvQy88kW+U$w7i<b2R5EIqD_K00Q4NXQrzu~N`W4z3CMibBW8bqA^$Fz)~KtT~vq7HbmT`pLl$z(cn+<4|1nuVNCtY0I}DkNhPs`zQRfc9I%SA5tgvDgt3xZe%EhzP^I1vKr~1{#<5Mf*`$P|@1huuiMQ`vHlVLCt4G-y<T@Dx|{1gz=`IVY`8Nmeq(65sI6%#zl#>(p#`Vg9Q)*w=P9f%ggiib@3P*7f<b(mH9$G=1gqn+C+V`DsG)IcJ1?reP%c1tL3#?TdrnhwVCbNjajR36`RWr_l?=VwWeD2+D~y8pVxM0sK+hqYqU1aJWSm@MBKwGTYisrS;d>r<KeX#J{9Bkb*);jF#Gp>pMTG_!&Tcm%-ek<+H3FES5|htrdQ=uL)5i?>-*>X*}3+Tmyc1O_Re*`YE`Xo@^vepGwYRzsH>UkuI*^&W8LCqCbOZYj(}t<HXmEo=?kBSr3Wb+qG~4NChk4&+SmJ5?qAs++T!6dmt76wOJ+0FtJ*CW*|v=p5Bd64oj=n=TgA<~+T7Qn?%8f;;e9vH@KBMJ^DckNXoaoHT4rZy6j;ydSbwN^J>)~g?Bg@mvGnR!y@g!OYIi)d#O$-m+jer{9T9DpOHbd&rSIP_4=piMZ_N5ttyDa%LOtH0q1l=8Cf;<bkNc~~o40LLtz|}J%(HGwJ=T0>9v;nlRXbD5((?Rtn~Ptrz9H5j#8=}fUeiv^tkBk$mG5V*e%JNs?3sDxwd`iw&BVTMW8L8;4(q{00{T7!djl|o74CMv+Twh2A)j9NdRkZe-m)7Nvomv1H!tL8rrMRcrf6T>v{r7`P3APiAH-@_$!*;FTwE?YCTlBmGxEJq5r0<QskzFTd)3>lgH(%O?=PpV>R+DK)^yuCkuOox-kRF@L$ubL9%mM(^6%1G7YnlEz3*%9x~X@o%rfLMOx;apTiaFB?lfaG<-}Xqi2KU!vwT@n)n9R+ZrRruQMqw9ueOhtduVBwcwBpCt=rkA&n;F6s}lE#UBy{?#SQjxTT|_hhgfI(+9PZFm2FvW<?XN#8Orp<Hmg2eLwy(OHR|2-O1XadEq>~g-*+@!v^DH3)b7P*y!R$rab;emrb{<mWVE*BALi=a*432Lj*p3zteeZ+-!9{4cHQb})#;kz55LCNY|MMddzPAY+S^S|v~26EwantX;yOZFb=Y~T$K1tPR(*|lW-HBOyKBq)A*-hDO%2aZk2~*__3CO{s@1oc*1WG)+0_rR9UA|*s0Hcfs&Xf_%j9CM?7d}e@m0O~m5WL369*)$7gmR&h}e`J@?O{JA!q5~RWBaCQL)tCcF25fy}i8lrl#`V9bQXUyD(YvayMD)%h>nZtGm0e+`V<|Q!U==+C|&{3!PuqFKsAs(o$V(yyJ|F&e+(<4ckD?&}gouSi5a#Y&4r@*>|(6MZT)uY4RSb8JF=<k9SVv)66uiOKs#sYhFWsHFHus#k*_PwU5iTS1!y(t=n7H{vB&x-j(K7BHHHSm974e`BIBF6Vs0I7ESwnb=dFI<V369ygRcV+V&=*@wX5Aw$mU@#zSUSRZQelJ173HQcJCS(K5M<53Q|PRT=FtYqdJ<d2FqUdc0c5?eP`X_C0qm?~SaeeAU7|yR2XN3?-f&vts3ucb|C7Z>eP?^7TLcm9-g_uTE9%dCZz-%$#`bor|V+Tr+HI{B>2UoB7zx_Vl>>EiKbxyWHlpPHfC<cxG7NPP?IXULEEQlNB<St?5lI^{icYncQ3av+dfO-tt)6*=_x@_hFvq=D%0Hd#khD+p?{-Jhk(ga++x><4eW*@p{)f?G%5O&f3bCr^n|~&5Xq-@;xmr>xyUFCak4sU7M<X-D_>u`?lZu+fPihyyj(BA6lK7GB0jx|2Fl^-(zW=?tQWDu1)(iZ;4N=UgW&x&cfx|s~f9zYpxx>w-#~l+O*YF^%Swsyj5+SXqJ6jSG##*(^hRv?J~W~edTd|_1KOvlNHg-EHle$kIf{NH}xzpYpoX3^6X5RZ%5TmT`RuKH<zJiG4f$=m-cIQ4+}LlkIncBmHT>S-Hp77oWCU+uVt#4Hs@X|-`?RhE1Rim-x6BZwav8CJ~gY=UAw+pM$BC1)M7^M%>3D}vCe)zULmXY?b?@XYq`hUWL>T6ROHPx*5bRa-LvhvS=NbvRo(91N)MY&RcouytSSrdT9?<pwCl>0x8L$%<Fo$M+`Z?asU<SD9iLOR?!K0&Ys{65jMrWJdm+}DbGx{ke`9>E8Gk!7?RLAi`nHOB%D<hf);8bEcGp#gr+jRCv|Q9H#VgHMYWA;ow)<1%I%d9cZBMPU_Q;o5c*S~rYP~;ewOewYUG=7|7G8__@@~(l-)|)z=6-jvG!1og@$kxpm+$KRZIAo3R_~j~hiJD~$I7SL>N4YMUN-Kr*6mWwy1H!>>xsL^e{bSezD~UU?y;W!^i1&(S-Dz&xyqeryUM(as)w9cyNhMFw7cSETI17Rugu&t+x}Czu9|0sdyV(I>Y?^&qP5xaxsAKMhnQ_&d|qNE-*B@VExTFQsx6mqSoLi~UPP{!-qH4ZjoO80%h;M+m~E<W!!_Q!J7zpY?z~*y_qCIyv+_*~lX2SP-Bv$Q0!fI8?jlQyNaP2EZXqV=(PT8pu;BqAStuq%AruoR8=0-M$^s{Yu`mxzCOIC-8oHD~5|AaOK@K7gLRC;37Z1-v{c;Ntz|hT-InEOsbd1oZ9`k$MzhEp7l?f-ZY&tkNNI`nE01lSt;mSu4A|jE9$b(1}lHkekzzB#FVPPN+3rGeg5#U6TM#o2p<`QMp0TZAHEEtPJL4^|hf#`wsaj~eVI7t>R84H+9lq@6(WfD0W6br~O6AwlLvH&?04HXS3X+(ekJ%|zm7#9}}4@v<Hu<jztNjj-=CZcOVktj5eL<IyWo|HjZKpULJi9q2LdM+4P&WSCfp=~<3eKe^}Od?H0neaHzgn>**Oqh@mVaN=+SjYou!eE?15)T@jla%39&eeAI<~#c-6wLxdic^u`ka&OxrRQQ8$<TAv_ey;IMt~yCCh9{eB@CJfpbiIbu_1#+Dd_j(iJ+qs_Fev@4;YC}NrE;w09;TyqHbvOkRIh!u?Srbq2#A>^U;7>4Pk-E+z@H%6pSK()Ivf+)Gl3fjYdPM2RYek9F4{>l?hHl8*<W{n?xCqMi86|B1jzW<IM0I3C=HS0i;NS1`Whv$u1p|>uwhs!L744#m2qA@@t+p@AI8N0SnTE#8dbMX=eP&Gw`J3TPzc(d=ML@A_sAwG^J4}2rZhv3}8ESA&VrVSeGy1Q64i(w>S(QKuka(2!vEB$>L*y$D#sb*;t5DMXE>{LLABs&n_ffBqR$9OjHqB+{an^g#s7_6tG+rkf6ZRQ({2^#&W3=5>o&G$xARUEO0o8Mlu{YXo!epSS$}32qSapxWLf3KyZPP;lRmgWR#4gjtUYE34%xjla4uukK`al(1S$r5P2GS7|}FfX}}p785xNhh*E-)hX*m6TSlOf5)w$`!hwSc$pR?hAmQl1q47KzB^(zeB<Z50goLC62PFcruqdghAW0EONdh5BARRaWxOg~ZFqRI*0b)5RDbct*85~IyX*3oCG*O9#MMXuVAcNWPq`cTAqtQ4|>PTsmNKytS1AxbpGyx>g1hAP%P`P6?8IFPp2@6Gf;DP4VNMjRSL{L~FHkCNR5#jmeLcyS5RB+(JfheMkT%?hW^E}RD2@#2$35ln|fB_atvP?)77aSWIDAH6)#{r6tfvbG?UfCW)4X>TN+J+bxUG?mjCbL$mYE?F0>Rw<l*H#r<-C6wtBkySE+peMgVu6GN5(eiac}zH|p@X<^1;j<6E3mkHR78$Q1_}iW3;<CC5ugo*$~jcXilsrKIN{jf)!cvwVj6Ei5rLx3n``{8+ImC)gbEKLG^ij!!C9s$lc+)i35t^pXYiiJ&rl<2u$@C<Vq*Ey&k91~rK-&}6(T-3CM=L}P@zGDg#r?$vm|htluQ9jmCD7#!*UytiWBX<#l76dWIsE%^&!iR*X70PL~i5FgV5fM%(;sAEQNl&`wv5K>vr2(wmiN|)J0tDOx4}3sL5rk+n3w9W_|co%`$w-ePSB7;l1tpn}^A&s*L)pycJpqGuw4q-EO^U+f-8-x6i3|-0xPq{5iQQ4>{}dw|9Nv)o!I(@}(lyp<!OgZ5sC-t?k=~riFUQtBS4mM&&DI%QLKBZ!&T<U+V_s{`AblYsAFk^Qw^b&t~lYu3_puwGWvQZ?86)u^Ia+nU8GSxp(F={GPtbj`6N?AClX3%scPay>hwu+?|*8!^|fpV_m*hnZFgPIjB@q?AF={KtKQhQ=<?V8V?2|0(qRLNmhIh^kPd8$j$?_@F*0K!eR=9XvP>s6c{i=G9x2E0|0&gw7A+{-`+Y&Na@}-hof@dUWH8s<XVNfg&TLcRP>F?X;z9UN0|($d^%~oL}kQgn*ri^9E42s>HRL(Sl6X^)<zqxmoHD^4a_7V+KG5P&5Wk{;c&)S$0$_m^2fvscq9P!AtIt>l!ric`8-W8z|>|g!D_gq&k6Ukjzt^SiZ)J2c&oG|iBKUFUr0fx*1&?8xGfgIvHaLnPam5a!-A=dY&kz9g;=oUnuV}Lf#E>2d?eohDl+_i!!$k~YAhC1Ed296?W;^OoX^49Qp68hf@oygBsOSs0cH7JczVxY25}?X|5bLTK^FgaYo$3<AnISud<hp5R>nwd<9}<{hKh8uKC8ss<bc)i6iCX7CoD4=<i6CL4Yd7eYIC3P&>}*pOmB{A(=LR1*myf$zAF-UDr9W3vskI*2vG93LeyA*L?~x;5@cbuW{5CuXfF%z-9b;Rxl#n;HycU$5dUn35JP+snex)HH~e#iXZ-o>$+D2iMAY3SmK~r6DztkLxo6QTur#5tOPT{WGi5?G{9hOtpeYY93cgo-T7wF|5uU>5rv{haj1G(QG%<pJzaI&yTo}FEDy{zHZj2^*xo?^PZFQS|nrdlrihjAq1R4GaO0Lx`>43r#GKfM5(ONY1QD?sEf=G24(=B`&UixGm+ov?0J4P*l0<Cptc?DURE+|CMWpr0(uaS?T0yphMNUsl7SQ{qT{&Y(!TH^05e&+F=#7|c@hot1SAUtM+$&wf5m+~wmedxPpVQh)O*7QXvB%&t2z{?u5kID{*4O#oM{~Sa;-GC-lUf@Y*Z9pw~n^vGze!PG0R#=#S27w_-ym6iO2mW5C)Y09Dh>*?MrL^NW;123IHde;iF{_6NKx}&OY0Ez}u;W0FoyeIh1>0YaSuGl!0zZ!<mtRUH*RtXc>8eK{+?Jd~bpQ{^`qT+7nnDIUu2DPELIH@lhjHyVeSqqrfBm5SB~Ifa6gpCvP?e?%nD|SKmz$P2#=HV!n?Ni9sZAB4ZJiA0g^@eBc%%l!^W0EiPoLvuaN5Ay^onB243Xpg0s~eAYm6E)z&^Vryo+r>(|BYm5^(T29r~$@H%1zrZMi#<C{dIQSd9{%nu!@IJF~eympyB@71$vQI2UfEh-{mujxKMg0tO$}Tqq^o1*6U2L?fcwrt!FjyH^%8@9cHrZLlb^$_!VQIN<j6g*HJanfq~^q5quV+h|z#1#+w(0p)8mwfj`RcaIGiC906d{B%p&?~yf)!;3xB@@b!*1Be?q24NiqR8#D{3s);5^z^2ws-i|6NH~r`%cTkW^+Yh#$NC}*RU$_oKV^3BmgNE}TM4fA<wHUMqLX#F@!D94PE2vj{FiN6{5&#&1@VL-(-1C*v&u7$h?z;OP6LTft1TjFySzFRV)wr)mg~2v><FrkeCr134ap(b*>i0&GoQ!orom9RzL?LS-A4MvBP2Z7oL;by`OUIR{ND?fIY~$r0EmK20fal8Go4-)2ilz|fFSd}n)~pw)-;~q7(vHNBJ|Zt>+3;=<Ac3!<Mqf_gn}1oqBWcaHFNeI3T!$Fb3wq>e&Gs@^-rA{d^Amc_wj*;odXN)Xs_!i4p<vqxS<EJN~ZJ?eg!+v7{}pLqRM2`R`MYAniWZ=8@G}_>zCpHs~0t+ch-2fK`iVBAcOwS0~IF|DWQ9HC96acLuv9N?g17*IOepypv<C42HF$hP^J;#Kc7ueqi9Sr-TzAnq@#-b(-V^e0*8Q`DE?X7?5#rBVT?978$7!!4WIwa1sV+&crsoTIUoP2q_>;^boK^<<;5uGQe&~cJGUV4$dvxcz*jbF#i5xThlMkoO%PI`HbA4IvYTw-YLQW8Ey~wqV_^&ZQGhY`gX(10V9n76jXJ4StkoU2K3(7A2k;Zr&3O%!*={P=CCZ!Ay^SNGc}AEDDPmXTt%3w4N}&nTsuq1}^UbHqniz?@g$}SINY%}TQ-)dXBs&OHjR4%MOFBW=NIL?mhGn1sJ)I*0INzUtLx|-82{`ZKHd|;8nAjatH!$<;JAZM3T^moJC4KJ+!!^qen9As)0cs?Fr;M{AR!zc3I>ewXpTei_x!^m!FKSqrn-Kr39I@B*yqzZn<w-(LP4)#$Z5dE_kP(thzAhY!rpF&jJPHCI;sD>gOho|FK*31kIq@(7M@*m=P7CvqaBWD4E6AsExC#aBqj;Gj4pQr%{!uNt-hS!d0YEwA!<=Zi#0}rqn*4&ZUterXI;>6Q9<Atzt{S>w_guxE0{!})LWoRb`lkSVlFPy7J`&~{p<b_2ui8)4wZi1I-BV?AZ+Y3vi}F)ZJExzAM*cZS@@+za8Cf~Vk1c9Z3llk)SNQ*LAF{QEQ_vW7$w|pB<Tw3zwK%)mAw})A@tVuR&3Aa+&(jPzbu)YZwrJF7dCUymBK>c#B^Jw^i|~Tc)w7UD7&Ob#a5X)KlN!PRD5egtoRG-=Ka=_4tbJu8KpU<biPwM_gF3ni0J`x6W|y^@D;O!E`TZ+Ig1cQnxTE{2EJG6_tI#l4G&2~&vZW#_04c((w1TvJ{5lgsXZ{THX5!v78)f3DVL4Mw<JQq33bf;6lS&UM_xNC|dHMISyQn_w4$S1%2!$7b@g!X813A(-@=KjfhC86U4s;ZSyp@<+s#Hp7Wl|4_7VGLmX|ci41y4FmufU%B&7+BzT>tP)2*%cz7kQ|v%@p}534vnp6De4rk=I~y5fbiVIV&zwAr>|WkrRx`e>kgrk`o9k%Oc*-6A@pa<D<a3LnPub)ACJ;1LP9Jp=u;eQYhfNRSgxnBh0+94Nk5cV{QbC3iDov$bw0T;pt#^kLgVH%z^fz8gbjy-V4EKu)GMZ|FWP&jY*X{lG<WOnxex=A>Ny8gNu<zB9QE5F(KaDKqxB%80`e#Yin)A5^Oai=i)vGK+=*(EwF-4)f+aAoeki-Y~~ej<}F>3L@L}8sT3|Z1V}krVMJM7hg8ysq`W3l>LrP!eFw6_A;EE`agewi>!oBrN#Hmpa0qt5zk!qg!{mZM_6OZ9%=QOgF6=n+x&3&|B~XwPDKjC8w@{*Z4<@3*$?U`s7n0Nq*g?pP=9zd802b-Z<?=VTiDw|0i(akLLj5wYv0pRUgwNH`+`V?^s3;!;OgCD$>_)2@XAu&jW#798z<RctmwTR0%-UlxkcK=|z%abN$Dyr-a^or$;zKIXEeMb_f0(FhV<EJOtg8ATCUR6;gS8-@sJW4ckhwL?paSB?>^}3BCkq=CST@mo5=a#QkA+nq%yx4d@b<^4)oi%e5rp~LqdNTcOw)Xp3H}IkVbs0eacI}ufbw`UStJnu3imeLCgC5*EeJP*Qf3hkrNS-g*nXgF?h4u<XsuTfD`c>ZP=OSjV+y3oLWURzq3GgC-H)OS%LDhN&;ZRTILy2ku!FG&O1He8Mer+s?|G%u=9R8se#HhGz7yigy^in=gv{-tbKtiQZ8IAV+-8AbshI8*T-Fcn<gnG~5gO%$y2p}~pid>J39a_B7qZTmZ;{U3I`okDqr)-;WmgDrLoYF=U@1KafqG+#Wd*n&T&Ke#Fj4Gh{DK^lc=Hc0?KzJ*vRL+AX}YgL;qSEwO4EV&8G-aBW$S3uF5qPKAiKC{r7-&kZ8Iy9gR#YHi~)$oIye-tS=EuP<MttD8zmDxG%Kk+R3Foi>4HCD^&lKRdsG|siO^r2%m~sodHf`VY}YHzHF5lNs-@MrGMIC+2uxZzGwv1E{8%aU7$i56ZWAtrp64c8?X?hjH_APvc{I0hWZ%P;uW*LXEPodOJtl$Q5RN>na;;TRMjXb^vnw(aE3vQkY=;2NMD#eqdScJ9K)<G|<{~ct=4)6)>yg%I-QBo!w0B~2;xLG~ewNW$fQnM8Lg6QvnV8pJ6f7c<)64rwG^3(T>+VyEcNdV~J^i20^w||{TsMJ50!JNCFW|Nz7G;4ExE8JJFmSv{&gbu3jJXg9-XBGmSM{wd9(lE4i#73vvwtbE3LBtEla+rZ`3PKOc+t!G5AVAVEXtkF`~Ch1XmnT{+I6LQX0l&)t#j@NVla}{gW;FcmD$0RJot$c#_KL4cRM@vT*YBzOqn66bgwG-K=3%=ieXB2s1n#-Yyh2UN)F{Xxo?+rh-RJA&<vD%b~!LMDf8XN^bMw=vy8&c#pIA8JQ1DM>5h%4!)L-UDxYuA9E=8O6p@z!a{=>Arh>zeW1h0?4tN%nBnu!FtoDQ_I_I(|fWj<R`PhP0X7<mBNJtU(FvIfXX_vso7Q+e@M-KU$D$1=`#aAG*flo~N6re(Jc(tgcG^$7HM_YDRb)CFzaYA`YEvFAHS20eOHH6wx@l<?H*;?mzL#J}rs?pf}!V{?W0O<=lDS}Qy9Ct;fz@V&Z5x2vmww4S)gzOR%5`5;{^<47JzUP@Cg|0zYxRrOO^fqzmPLd%JaZ%ywSJ8z^7%<WrRnBi@TFzcMW2E~#UjZ2&wGNW>?r6<zSsh0h_)Q8iN5E5SVVuKnRgLn4gNOH98jUQ4YFuhaP*Z+e?n@1~y(?{-UMEXd977m{ZD<~nqP`Uc;(gWy7&Dn|_K<*7kQD?(FM!}~$3TvNxZpE*Fxtb%c|Jh;B>Us%P0Ii<)#+qL)N8|Kb)r|4!X>8<ZlQ=G1;0SX&1SbTq=1x+J{uW6{!HXO>o@?|@wl{keTpC%Z6E;jAi#}ar=xk(fZyF$`iZWb^ZCIp=D0C=Q51JePa?r}FF=_kh<ap)=;2mJO%EDUp&$=6>R`tl`2)^rFmFwj=f*TfFM^M9ykx;_MG)^%J@3H}Kt%Bq0z-I!FE|TP4|09wHU#7SIn5&2+Wq6e-o|#tFvEc=Z3G;d4%SUvq~%Z)wqFU+K-mJC9W!6to^`@i$s*1C4b@6F9X25NVIk;RHW`}9m>mGis7~;%$P;%EVX0={LF~Cp!eV;DG^X*x9z6Mx1n(-GoQSMYTvPWCYHItxd?DVdSp|lpjA9jzf)1w&-LtHHfScsJ`F8V@gzp1biQFxdnUE;Da6J*o5&zHAzJv<kM6QXZd@*-_sO7)h`dj-NGT${~bB_t_Viyc}DSq3nsX^n${s@*_cmsgXojL*yrVvO{I`GhnVmCE*f7xrFAX-!cx1m+!pP8FC|6YKgFn~O9T!kpqKyeD0L~&|`DNaG&&WkhQb)305JH)|u&MU;Jr$MqFU?{Z{1Z#X;M4q4$uAGg>sY4C=OC?YOsJtMp4xYw?lhUJNa{NtQ!B$?6IDuuTQ!DM9?pOtmj$gbGDfcK0J^$H?c*G;2a22y)b58#QyTI4u!@%1lK6m|mi-(1T%-guuYEFVm`UtFX!&?y@(-$>B4d2^}eqyvwRR8_1BX9z;5t>`M0#otm@NT5XTE5MY7Vu#B&KBC*C1EJ0u6bZ6dzCa^&<Y?6%YykKm=z=`kEMC~gvi`3_}V{cXs|?gDmku`dXS#DA9EL-g)}VyO`Z-?9{V3WLZok~d@O`d5`d=W5OEYx<(J49hrb>^wM~ZWCEazn?cT3;EBTTSSK0PVc<Rstql#Mvb0OEa28XCmQkRz%>nV*GJ&gg<6+duCc3&`y9)__k@CUzWPtma!KQuQ*TE{>^E%O3Ydx40!Ib(`4=V@j(6TR%h=nw#$oHZ`aSp|yZp_!I;AG+-tj{uBaNL?w!69(uc5b1cMh8s_-;1s5|oHnL8O|t6;ZT!U5cAIvEusGoZ($&aV5*3O%SJn7j(uLPYH%Bbf;6O=QcxncIW1;`eSx+Tian1_r&3fE)cHX73?vc5jSDRAVg_0Zg6B<(wLb>T;>%7^{O9L@n)Y*~oze&k@H$$HePAB~*5h_mS4Ya-9wC|A`Wd(6gt<%NqPKeJM<8PBs8g0^h!Y18K1SlP#>la(KC;4}Y<zJEulyoYoPH{w_q;P+<kI><RsIPE<E)X)GB3g~$#0<&2k#iOi_fY%5+LWiucW^v)G(U1fU~aVqS}8VNpd5j_U4fhgz1&{tqD#T3XfIKl6q9QybN&*}H4)fd9!`ML+7&ph3H|4|9gTr>EbE^b@M@>>cfOed6%}s%p}s=oqmX!yi~u?NC3rpC8l|P);1U~trmFx(_QjG6vBE+n>+=ag@}J|Kj%6D#Z@BrIS{GCLuFXSg&S4cE0K;`PFi0=%U+IMq?N9H)gfQ%)K^L9s<JU$Xj=p3JQ24N5`X2@8nX8?hOa}Mri$Z$M*T3$S+J$Ky^!+dIJ8a*#@rIrwbHI_1+75ITTC<0PY^lAnQGLzPt0eKvd1vX74@r(vSb%8n3>@?A9-ZO`RzBrhoX;BmF-{Fv{W!j4$xEmAN?ofTA2a!5g2S0@MTsRo28f7?f6Bos8@cX0MICptv7w8YrLMQYg`XtW(Skae5N*ZrXTQblld10P@$g5dGDs4*CWB;)mgq+2$CpLy(J31b5$v7}LdCp!0~{cHAW(Ej!S;m@#g3*I(Ln1E!T@d~qODwBJ=5){jY_wp(CGRxF~=@-{R&$a^ObryuRZZ4zwRkPQv~cN%ZT9?Q5X6>btPeBcPn)TWIMgk#n@Rfr@yfLz>&0EL~KAjYoC?6G8pC@@6R#I6=u4GQ481Xf4QS%8Qr!1faE5e0XMV7ar|u@^TQ#cJONt-7hAj*m^We!Wm1$W=F;6=kBScSB{VY@g0PbQJngSS07B|58<X(*f2uESy&AD_hnEClu7=yvBG`c+RoY1&t>nzDGz(LndPE4Bl4ic!(LoU_%yJju^`E@@6SOxhiJaB*qB{!ln?{DzA?Pks>-|w7gl&DAdsEYFh_3b#OkjYdynI110}~iBm49{STFlT~!j$4&LFmfWBzK5M*wuHCrd<UpM@bN0#dhrYGJh~OV=fGE_%mvj<&i!pVbC3-_iE*Lx>aTls#cWmP<O`;Guq)zA(q$<qo9uCb5RaNTu>Reki!rRN`^9xqejW|opISQ8OKd;wqL9CE@Bpa#cPo=At-k>8CV>X+PPJV$b3B8Op4uM{r_@Vo7eaA_x$JVHi1rb<^ZQ>*|$@Fol#uhWsOuPB@ATxbe%{u#wCCRC31MZnOFDay=Hd)J2{&Qj3`!n=WQj9l~yAEA>?F?$w~oUTrqPU(xS<Yy1Z39_;>kD*vdMt`sqdL{vm>({Gzrzh&j)>2U3O-PbAO=Zd2-q;I;I~2BI%BF@rlC_KUloC73N}>Hu_#ONsDAIoELKg<WpvT}^F!##Jpd==?J&F{kE19z0b%mC1%M337^Zg>T{FCd&6eQu^HsxF5tf!-PSDV30MxNFY-H6$<PLa?ZSVwj!FtbMn}!fvN{>%(KF0om(G3Mq@y<lh^a<(eL%LZ{49+bTN*%v!yE^A)DJOuWnBV3A%e@QlEek9$wCN_TzfS>HCWncD4DM+c(qkPan;uuqIYvku?Dr(8=`*fXXlKMc(`K3vN}G4?&4rQ41@t2ax4SQ=ntzn#F-hoUCI<oysdj=bJCulfg~wN({!(+B*f&<{qRAWG}Q`oMiT;`p-aQMo|<jx}Zk`IO@@wm5*L9qdpYGRLR=#8L1pgJP1}ZgB0h?J<C4;l@y@)dTnZEhCh6Z3>3iS@RdwYq{E#}GHS%{;0Vng<iRy@--u_=F`U$8_@bD%${XG($jtv?bQK5xcNLTSWMY0eBr5~a>jQU8Qu%CP=!vGc6D3b|-J?=AF6F1TXr%d)R^vay&OR*VN#F#`|Nh+qfMnUEKQ(H{(~HPlSv$x02T#}HbG>*y8h$h^-!ehtlR<;ll!R+oUbag|bX1n5iXf5-&O@Eb48Jcg>)G3<3h%`*vzpOwaSX;Syqt9opS{dRb;oI1n?!V9_(F2rELVqD!WU^ETSVU?8llsnf$ea$Xu2Hh5@tFIuLU@b$pZWL__wu`t06fl=k$)uo1}9{6`udZC`Ib(uIbrsy3nu0o#EZ#g{ir9!(75;Hj<cC60o)u=&AlY!OD2-(&VEOtX@QM{Gzs!0e})~y5IKF*x!)bw^0N~b|5<2n4#I7F*(Yc;JfJGhkzQOM^K1^WXs5I5@ZB($6#>RbUCGJko@$UquAk37P{>KPy$M3@H4+k0!u8aT;Ov%t%DJez<ikNcI2_)e-)0p`|!GwSaSmPyX}<*RTHt10h@me*hhynvB(1B7RwY>8^Qe!SqAG&G`Td|7|TQ$nl?bxA`Fg$zNb%Movj(;t}ZuEJ<687oU_8|;s@|TK*t*aG<JLTE_rqUlAr#DV5W-G+pzo##ca1+JgC-T5H{Z8lKg&hW5<_Y5O%vD7Vw%So@RSBgtR>@lxGE{52x`I)zVD3rIbglIN*UNIQ|+F>`+FZy3BOhlv>X5i0*KSQK-tH?<qF4+v>J8u~~NVsYm;;HbaRnDJQ=G^=N_JVqxa$6hfPFXkxp=&(9m}7Eh;B6bTJHeAj(*(MV!-Y1_^ocKIauFGW6;smfx99l!KNg&n*gNSeHa&%PDsL5kqjzq-oamP!)hFk~*s0Xv|}fBhk>1~kRMz83u5Q}(n;T26<*tJLF3++1xajFV?W$899=vM9&;$=1yVA<;xLbnVNG6pg)8wJ>wfP4`$0j!7-v`-p<Ojc3)(JQ}r^tWwi@>XE=ILWWKiK)+YAR-x$GJx^|6*KNX9<<SNao)B!W(ErAG6eD55*+;F1S2hGe*@@X#*lBG`@o$27cgzx1KDiL^k-dJ5s{snUfl-RBR`Rnc7BY|Q&1s=&kl<WC$u~C>g+ZJ3iQ;=Tjz_lMl>N8?+jl^gLIE?yQ}fN&GTQ?353UggfUSkl=0;L0AIu|Bi3nf}Ae$bfZbY<&A&-sI>@Z0$NER8#%ZNl8*~Zo+f37v;cUjfE=t}A<VyD}6#aaf^k_Yq!U(wzRo{VqA=Y0JBV<!wIYBVaZs8}{mW=b2;loqpWEJ0C~9IO5jm6-pav{ett!DT`-GaKgytK6TyKTne*vG>r}e8YCPTcI<ja$S^aH7OJi`Q0vY?o$zDwL!R~-Gl1>WZdI9l;1V7k+EzWs&j%oz(O@QR3A{~{LWWd+#RZ_7lfKp0i96)4BO)CzB2_^8$s&g2MJNbLGt1tFNFpcU4b+S^x8u<LQ~I{+##U5K1+=84#kSO(ek~^r`R?N<SpL3q?U&v&Pqa6hP;z0QVdbaC=l7}5lA7uxmZ(VD@ARHL+5Q&x^T#L_`b?i&ynm1PQC<maz<WmbfC4-ohWg1$Tw@S1Rnn%_%~{6qHaFf9UwZ6NU8e`>(Iyf+bkSX(z122++u<tD~$|NN=){|fK3{`4zwARl^~DsPCSg#b24eFinjC3p%pa?scaGsoZ|j>!iE6S8Knp`Y7pXvbmXr@6W4eX_2D{OkTo@G+>$6<E;0J@P)rbE*|1EpT!_YXIVo=L1$-lwm1WWCg+LLzH5psEi|zxDuM7B!voqLgu7d6wpI@M(W94}cB5n`BKvdJeBFuc>`$>!%xqB<SK*<9xTIfwDBD?5@EIFPI3-&Oo7AKxZLS^~>-9r8>*@{0aKC%qPh!DQ!vy83)Mypfu7%6_uhFhqfvS9;tVH*$xIY?mkt$b9QTjGeZreaN@wx3#JCCL*ln^w8rHWV_nTV!m`lMhRAG~h5@^u^BuD#EcmqCQFboRMw`5Y#xtlfnOBBL`Oj$|TtM#)kxMfDHRT>f=z#Ae(!Q7~RK4!^c)WAsj`vrLg=`h8+~z;M_heHqy9Gtj^YyyBr^O{jQ!bj+~A!C5Z9kH_OF4IT;FL!{~h^iFI&|Fbj5wGCWcau5I1)GY!P%z$U2-XGO7qXhqOxiVE@;5*PBxTXh>hlV&WN@0#{GLC*F-8@3?P!lKWfwGALuw<4)ZO}~sbyR>cA=@y8Hnss(gf=dSop*dq(+LY74_DNo1)Um|E=STsUOS&o{!E8PsZL7o{%e9eZHqSo+r}Yd58t)fM%Ved4>#L~?zLc$VjKCwzk0NwLsd;L|_0?lw(}b11Kz12*^;vmrS^;YYAfj2fH&*>#p`(bA!zN$wcI9Ebb5bLcgf~N)GrvdyWwz9tmI90sw7xF=@ix!2WY=Cdkynd)WEGSY*DDlUA_e=|e`f4{Hw+dQk^p^_pU*P6Bk@8LXIgNb9%y5U(SCKhW^vqN>&r9iKhYTk{{fkjy|$v-!PPAYOl$ZC5I-^GsO>X+GmC}}zlBSct2=EY1B1om=+U3Pi#>y-=jfZnZ2!T4I(Fbx-SrxWR5)=+1N6i$Gi&k<nPo5@PG!`s;WF|6?9qVb%?_NukD>{zOo#ndkyb+P;#vioz7M!X*L0|+d#HtS_ibdN_GS=T%N97mk|dY)au9@IqM7{6l@9+mi?u1^foOCHFeO`5(x$;}pdL(lDSK_`J{)AQ@>-Rf!2nP>Ih8ac;ZpHtVgSy*RZa87xqpuSO0q<BQzeEHnUv{MzL~dU)Phs=UO+jV3Mlwhy9^w#uV2q@gikqIJt19jWkAn?LS~0P51>H1YdbO&&k8eK*Jom+?LVYPBfCocD3L8ADw+YodsrKnES^R!vWW>6T8Y@&-QP0Di1&jj^tsPyo07F}|BA@CKNL}b9b1)-*atuNGP32=Mu%Z$Jy@@-%=!gmr(n&P>(6cH`IWY6Pl9(bj};VUnf88b18osc{+x}fo}yH9Ar}<a?U~Sq>k~)hKMq?ikX8RavHaio5et%B#Sq!uq0uk#SRh>xF)-5tQN28l<H2(B<xR*v{u}>=L0Sut#(>sXa*}~vwYe)aA^jJzbn^4^2F}JS*Rdx>gdRGcX}+v=fJ|Opzp-0&!;9}U+qHT?5EQ%Y11JOGwQp$&lv>rQefeN3VjtM}n)5@akIV&n@8Zda`$YGWC18l1LIHX`Pv`VE$6F_XYu;@~Mg$%F_1vj#1@~m6ZuiU99eg5KK3%^t0oEMuS^Kcxuvl@+%iur%`yazg7pABxFh2}Hw7i1!aey7_I-lo2p3Q1jBFQlvNjkwq`%;BL&yW_&X6>+)Nm1l#!Y!SL`vDsSIe8T$gxbN&f%gH>)Iknk@!Y<)vX*GEtu)vg;~8!`CW<o`oLZLtx0;RhEY5^N=jF@?=9uW{8{6FWb_UVV8Hy$<0N5la8WsB|WkXZ7-F0arG?rfd{$alxPZiY`+x`DsKvI9M&i{y>&XlXvRjMo)BEL9SfxjNLX}C+{EoLWK4}u%Y=VJv@A*-m&4>~0+b2GI<O(<$bM6LFMQc)*MC@w$K`;Rqno=kR|=;yNFo%CA(lX{oSB->OEx(`Rx!l@R(2qU^AWt~nhBA7~XLqi(<cvUj24jKb0q=lFJY0rVMEWnA6ZYMZqle`e_?HqYil97MNrczMjU^UR8w4p;uhLFW}`O^rjIOoy5k$oj~qdA#sHgGj92(=3`o%5UfmzFt+$QB+r&hK56qrE~k|2JMTVy2_Y(f0vf4TwF3#Za|-oYwyUK9h_aRMs{yd2yOn6;KadbXggz2_)`zMfDZPp$DGc&kYN;DXoQr#)6D(Z|JhOeT=pCQurA{Yx;qE(KPRBg8=g5($0x8Z^sV_;O;0py%hHMyH0%*7nMJ6zqr!iC=WL~Vldh~`t*>t@MLQDb0Gw~xcJg^bi!XuDoT{KeuXXTR}%@4QKg0UkYHwU9zQ1nS}E?+2?)Ja@9v)fF=*aJek{c8j5IQ;actVhxO>S~r^kEH3|VDHNpYyKf5#c_LjK#qxizsu1lZ+E26p&u^+Cmfl~ZpgjC{5{Jqmv|kVADMR56Nq7IG%hcwM-;qMYeU46>?ll{awW*U6G#*dy8`pS-S@6&&&78=LtD1ifZDTa!7j4mA8G_2QEbjL%`fnOw@5*;7~skw^rV0^Xh9S$=(cpOv95V0bRHrT9~XPNr2=&k+j!wi<YGuV!XP;@S-*=65ZZ3%YXx4WU$%@<KBzCn^u9Zz57o%Mg=2D#m{-Vfs~pNr9(;IY5ad)@;6QeYlmGVX<2%=I3(0nndVwC7K1kA6W~G?}2B;iEIR@<rgd*37~epUjQC&^+e@-1-by)KkT;6pS(0+(hi9r2wRvWZ(H)UA+piWmWdg=KPQ%Ntl;!wek_x<g^jM~D`y9sYLphD_4CGDf-dobb88yJ)hlN~Q8hVTobbm)2GQZqBH}#R?(yS$IeaPBx!X<Z&usHvWE=#~r#22(+fDnvOD3#7?PVU2N?6az7;!DGz`Qb4xeg%?MddtkD(DuQ&-j2-gytLQV@U;)At|6M3?*tH^sJ81GC3`45W!)Pd?sZ2$?kv}-#a0j2<SjC=qV`8)M$e|UU?&UHtff85Q)qvD?))fT^vOAX?elCPEoABP_Dsv#4}`{Nfr9o`&XW-3_oOQ%W%1Bg67;9S$F>(;3drgCtQARyu6gmYZt3>v;s~-*42D0p@?aY><yMm2=^@Lm&H6WJ*qE4jATY9=qw=1F+=hKf7U5-<GID?9~RWvY1~PBZVc^)$8y4hEvN}Bd|mnwUd23+`gFzGRsnpEwMKQEl*Umbd@L&JUTk{Q^;l{&&%UEn4Ln$rlBpuL8dX(FWqvuwaVI6c>T%!8f!9cEGPB@f;liEq>oZ3ShHx0OVs@h3CZ+4_YT{PZTT7m_%iGN$PsX}i;U@ob?SM-9S)F5(8zqCT*#}diySQpC<Wd^T#sbQ*D_5`_jsdw2w<{cfvDTuD>BB%X7LeX0^&R`&HOl0n<4nu8q(AUx$)amc9<lQbzGtRt){U?Kj3q_dExSgT8`#f}fLix^=gbMz?o2c+EqksIYNZ&^+0D2uHji^{=(taFP~<zMnvG=6?cGkW*~c0>Ai`d>V#|33whDMt9Yh-_#AyQ5o6iH@*+#$qMK5nfl^XoFV;ATHIo}`}u&BDqiC<{6=$Vvrj|Fv|!B<Zz!u3W4;3sW=OZ1L>gYQ9xGlo+inI8z3Nq1!+t;lLDLpWC!swe-*J}Anf#`UCm4sN5HuX&JqcX-;p;JhM~mO`97bb!gMYVvmYJ(&DIk1#`#STH8<g<^wnnW@+C<W=s%IcCiPX{wE-vW|x8LhfT4OvQr1IDN=6`7Z)DMc~pKZQ=gNi{V!fX=<YrJy1T8{CCs&?7QH&f922Fm~K-^A4@Ptg=^JqLkP6imSvBNMKUMDB%hy{R-@Rx?q&!?W)NDNH3t!zlc@!ZBsCcyhlsWmcB<?Jhj%eU-cI>fwhNu-1z#OFQXy&r#jlkdBx!jIJJ#j_#~J(omdL{CWWkoKii+6W?bdqy5*2j9nSoMpvA5pYd8u-DqreY!>AALTT8kAMg{{-Vd^#*LMckLSlv^7riJBBVu#>8Y(#a<*D4?r78v*JsS#7~-kU;)jzUGdTTeZicnVi*Lo!{SI2`haBtzZ_=o<LTy14{GTPTy%xd5d&5lMl@b5(9q)-|Aq$$9%E83FR*_QFFu263`B;d9u)G!Q_{hQNoE86eL+x%;4KYS8c5ZI-CaqdJ)$u`Y)Jt2v&KfRy1`|R(ACwjk$b9J9xQTF^S<aWjLH7Gef%Ej=n^>nY@o$o@e|ow$R|VqH>Ck%A;jY$@??6NYOe^di~`sf{|8bXpNFL;4io+TWQTAqw7r)M_WR9Y_xMYy;PhA6@cKB6bP2I4mUplq>P2~>sbDD<Z4J0oBnQJB?(BFGs92X%Sks5>f9PNTZPb`<<R)7ZSENFku231{l!!~tmRS|oEYXEdGFfyWA+G-1SG2rPCXq#PD9X%>`mQAwF|KLlna7hp`kSI#0VP)P{GCsQmB0DB!XlAz-12_Bt17^Iut{YnvwvYJNp)x<y}_MX|SA^f*oYmgCTTy{_Z~u47xpN5aPc+KqbIx*TKcPX|4o;lMZ|&vilyvBCfN)a*Y^(7uktc29Mjh$9HN!9AfX_J#A8F&_PN(tb-S(yiAEu*+{@kHoei0kgZ1x=s~F+M}&es#Yvi=v0sdF%I!c6&SpHPX`9sr#$iIjVhZtIoHAGb-beEwT@G>bqVOqx+tE%U)klz6{~)k7d~v@3jtM2~H%;dyqQau4tuxIA-j<LR<bt@f-wSmaYG_l<>Wj$J-+^7<s_znG`)kvikoppcWKd<#(3m7sOtz-#u>bl2r321qNOo^iQDOE>++!3L+gg_8+3mJ^|CH2D_Hk(bmJ{%fka~*O6761)Q0j>zluTi7lE+a1HnRF;0GofZ90tJ8OWZ2ae11PaD|BJ*FwKN}CQcIC-6?xwlU4b42HlE0I>_<z%ae$n4@})7HNlA7<P`RI-SjpYCQ!51N1}gIQbXEkkzFLAF0O0yh~D9tp!gNBS7ZG#7XCjUSo_p^<?L54R|=8v0}j69uc46-KU121%U!fX{aRen=V8hK@5g+n8Qrk*R4P+1ze1Bh{6MYazHCXzR=Wq`WZRp6jq)4gnrK{Wzx9sz#GQh{7st$R6`vZ70|IsGR?dPM-Gf2HW_7fy$={r6@uAmoDkdd1`{NCcV#4^V+U`D^f<zu7_H$>sfufJ49YtY^-L3|1L}m2PP@x4;Q){Wis{`-Nwk_|-P6X?IS$&iXlQ&&+9VkrHpOE_3zGd85@c4mR(;LPy<|PO0nK1P}=-2PM|09DH*V9%7pTRkdcNw`8NIwiQeshy!<itk_B0~4)%`?_yFn*i$f93l~@f?SH{m4omGV^}?8#h8%KQh|FS8ibJ+ErV<CP6}L@pT`H;qTrk<@8OQ=2KVMW<*0VzE=&9^A_;FNWr^DAxp5|+LFk&A}&cfP5%XiBIP5W$^lG0sx<YYYx}VI_KQ%!nM8wUX8}MNM&@_ZKd3AKB#kMNRsbm3>?{>AW8D9f2v?PGou2|>`&Pe)90C=B)_&Z0LeQi>ZxzP%nhs2-*nXP_X;}w@HBkpM_knCo_+O8LYeWQ(h4^62d;7d9MR)<sVJPWc{|3)jzM8(H|1$6wVJ(Gg;Ic(Hl;Uy((1)H62==+3UO7fWQbtpI<+$QH*r#59*1+4$vgpAP|4r3HoYOARMU}3*1|&Bm4sa2e8UJw%h>8v<enS=iACqJ@$n!|ukSu?+x|`De!whsTar-cW^@#(}uNJorrM;YCOGAxL8(@}|16TzbUZgp|zIsawG^F{JEauFPAr<q5GOd1ieEG9UA@rH*RqbTn^Ln*sBIX%?8RY|G)abM-fQBxX$5%@##De|+LLz^lRsba@bAip%U42apTs+n7;}hoCLZmK>hy8|wb&fVX5n@;V)C}065It1VvwBj`Vvg>@=<^=$soe#OKs8naf?*nHyn+Y^rt#{e;k~lPcc9_RW^76IslZBBF9wh30!Z`JLv&I*geO|FqQU<AM1F5%%d(3#x?)Z2{aw%;GUwWY1=E(D(U%<BAEj^1>!+^;8aEoAY{CWh`x03*#e`-^9YT>f{ImdoNovX0iUhdKPfmGlPHPDhZZUPXqS|!a%aNfM;AS1)9)FS_iPCpK5(g;N>w)H7u<48Sse6Y*obzQ$3oxe&|4S9rc<<8V3GyJMf3PQI3qb>$XRX3u57{0M=l0roSl3PrXZs>Cggun*GQP#kzVjA=eb)wi0hxZA{s6zIKbApl5u_H@7Ix!v*O>ruq4)M#dgAfQjD4CKwN=tYvb6t{u9lO%x+ktBZ-*onXiL|Xm9r}{DbqbZr!VhbX_#<3Z<Y=R1<+O>J2lijtkSy9c1|_wVygiq10I#gCEZn)Q#Dzps$|k}4Z9U(*>|iytduO_1400C&4y=E`q^xKIn6HU<lbRrw>~5&i15h&JL$-yknuD*)7zK62$elIr7I>2PLdskOWo>z75gQT^Kp7VUXMx{EBpCuT~}0A>cy6+Dyj^#wufsVy3LDR@jz}SAKsVpe^cKvAX%2L^U8f@Bl$ZYUYFO*Flfy!gZIjFG_w%Q`Z*Is<dBNWE>9*9wL=I7UrD1K6bLMy?*nZ<{1eXJ^MPmOSlMXwlYbL2dggeVj6pZwtfrC-7})&9J?~a=7q+!Bi=47bndd!S<$R~)I_R>CQZoUF_s24`pwWb7pf6yA;Tk-1rmN#<9+g>V&qe(I=ixM3vGqkx1M@<=4rl`C|7zDjK%tE+8PEnqT8Adpka%7}Yy``B_R3ovn}+!sY^<`8rYn{OsDtC%Gtk78vNL;xt_OyAVEP1@10^h~LwI20Z80ew-h@!2&@oKEW<(p-XL?Sz$FwL5+_AdVvJUC#4|okioYy3#mB<F6ES@FaXF6Df$lb?cpIdUxoL|AIS^8KY!a@w0QjM#pxj5J>0L|FLYgf#0*D$4F@*$`9B<6uDP9qR%Ul63E*W=GH<U6S~5=jt<Lac|3Wr$H&vbiNJUDkJ6;x|9KlIe-BuovSii7G|#kjN2zm&m0?<d~1YiQ!Ko;lUyBUH$*=g1<%ZIL)z7|IWkQ;%O(%Hr`A6Ps@dEI)R2^DW6i`0n>@!Z2My+CzONjBkOhOEJLKkp`@pve5&AH56Y!lp&h!ke#}(a6`~{Pa#_I5%08GY;NdVc>71vCBF0MDWz-OMZQe}0u-!@+oSHxGYEpkAEomZ(K4eW~RLta2SW)qvd&|Yn-$apyFB0S$iJD2yGn}KTW<t0~WS?zaiJPvvGvc58*lY+$gj+?pP!X%m<<RG{&1*6uCYHYa*9${)_P^!hh|+o5%D^Qo@#5?}xM6c@@yW;441P~9$kh#I7pX#}H}hM>W(t~0R)^nnUf@DEiJ(S+gf3FTckM8W&CtmTHVo<igMi~F!)k3=1owen#;!$w=Cxz#R%XnW{KG=l^XvqcA38upSe|TW70olkl3Z!hB9C--T=Z|f-wNkEoIx{OMAHw1pf_8`cP-9c>AZV0)IdoR+pi%ml(ZH%GYcE3Vv%?Y48sCl<O}F=@BSGQR<(mmr*O3FP6!c{|2DGVkU&N>s<ay|+BC$hLYo0GwPZ}XF1lfKjh=<K>EgeGLhR;@3wLc#q_>8-krJ9IDHpbhzUf7|;_-<EUHbNQ*>=Rf-~yx?EpOmm6v#52(q&so%$~?q4KxmD+6|}oR^irL!$JZ6)iNAz9!xx`XR7BL+cAd$D#hy?QLLK!W<~8jhLC#;(F22Vw+_#Z`*~3r($1;22_pysQL=1Kr7>lqOC<(rr&>M<aH{G>xmmpACjqmIu0zjl-Z=PI)4$W{jFcb`T;QcJ$f&2}e+LXNErHeVsWul(B5_vb>oK^A(utGeY1b%i+0W??+7VE0b`<GepRt;^a?>^CJ?UQfciHDcx{Zd1>96uKz+c4LR>2u5T0Sju)Fa=J8Bv0y#9H60Eu#OXV!7_vrM9!7KTp_V+n3T>*+UDtPtKh8MD{7h`j2MFf)@f*Mdg02C;nQ@*W@c}T?%Sf4hDSwjsdW`4BgG!QzxAT##J6yWdMOL1uO>YyS}=qx59`qvSO5x(WG<v0|Zp-Xt1S|(HJ=%X`yKLYJA>@K_05jo`pan0y2182x0*S;GEhyM*^W2vj#YegzZ{)FvQQy3YkFIL1JJ6mQ|SzRaH}|3{TM(d(i;rrH26+A>Tm?oI|92D+omtFvk)7s7PQIf?!b7o&FAcF;Fnl^G~F^ZhmPSR$9k$IQS4raFSWj^A>iilz2n^&kBt0O<``OHpw6?X872`4j}sgZEb(#reUp|{@1M37TIM~sZy&O4w7n6VEOk#vcGBhr*5y%k#(`Ee5kCQu1)6>zxcm8YkVp-$9X;3^op`gO}h_JHvx^7`g#O6A``+22@g@&0kaY3)@x3eZ(+KzQh%q=AE-46)Q25+8?v^x`v;eG1}aQ|-IB4J13B9na9k!$XAZ<K%z2&>X#e#Mhq-m0R@PiDZh~?(I#&N|=mR!xrF|KH{NUbQDeVD`Bt0Q1p=>*0Oy{vc3|MM4;E}%!p5(-S%;p_)q335;ZS2=Ee<A4Fm%-MukB=JE_mVc^;HIJQBRVAMuU4>HWM%hxYDkVoK>dVBGppPa3vHT0o$|#`(5}rG1{^}#hyhgTgs&ssK;s-Fiw!YUvH|b|Iw%??(Es<+19=xYWF`JCK(Bj0X8eEwNA!w7+DLsiR{@8+UlrQ!#|G5VS1bJ)qJF(->bpa(?aMUjfD>-~hjN)We~zKnj4DNk$IV|>u>Wwt*sp*tJ?uddUQa8;z+`3|1~{D7$cp4gvI<vN#Ybj`RlTO&9xU`fvW<WSBUj|$uFh>4%dD3hudhoPIGPGu3xzFNi4Q>1v;YKDCwWAq2%O=XI%cKEMKM+Lt_BmB_G|PzcYy}HEP>G?`IFCp?7OOj6X1*bwdCCf4s)-*6Slw1O|Bn9f)ij>4Q)+I!YmyL;A~)rAiXg)>da!rF$0)?`#HJ3e)^hyl*!aD-w2Lcwt=h;M==Hana_g;-Iq6ml%Lf|&2YN$gBBtJgeSmk1sD;05lo%RG1F&6rb+bDzcRAcXoXAtY~tPC>nu|O;oe$l3k@L6!NV*uxXyN<fW9ULf=YhaO7W9fc=c1_O*7HmCrPqq@ev5j;lPp1x%q3t?UL<|Ij8v=Pi+AE^Ja>GbyS7FoBb?{%y12GUiXHE2LOWQ--t>9WQ07q@0U|yV@Cg~5d4vF+>c*@rT=I(Bg0ZvXrcJbOZ@=a$>|?aJ~5l`oSt*<X-CVWp!F9)7GY_S{maIg07a2<j+ElbUqr^PDRGjRF7>}WV1@s(_9&gh_abl{iAC{uN~JEq47a0H`~we>S2(fJs8SNG;EG(5`Y-n99&_>Avz(y=+W)KZKiYrGb~zmkYp`cH^qtPb3`zGI6+uT?$u|9fbS%RTUiyR*L;9}|VEgAKEqB+-jS)_TPJguFLVYIxzecA8&ZNs&PEbywf0Vh}l)mk!$#>?*RiaAsIW!}iWVTr-1DZAnalFRp7>vhz$@RG7LyN8WC`w>%cf9Zq_R!4>aDA@B?o)!*3p-YXNoo}@slLpq<z$ai<tx2}42qa8_9ZfqKFT<yi(IIelyoNlz7b0TevXeeW2IsDL~T8`1s$uP>4*}Nw!^XE3&VO77-I>TfHM+tXAvsOZ42vy#BeM%h~Lr!n!HQ~QNR!if%I&|7?O8bJK`KoqoRoxrKlch=tM!v?6!ra$943oj{_(|Opr-`^sF?JA`m)2pffW)e-b$@0t*laLF<}+S-*pt^ockEglZN0EIEU?Auoml;Ma?tnW5XgIsZtB1Xg0AC!S<D@i_ZuuY)Z;k$r@gc=uU%&;>N2unv^HIArh*A3<t3Qwr!p;pWdpJu;Rr`h$9ty*u}myST1{D{M-vYVmdTvmfuvo4f9YzJNcqI?<U-8$_^mXA4H6j1w6R?eFoH%=xv%Da`MHikUPz$0pxdO_8AZ%;EoBFfN3s)j6seI6dgl=DmC_v_l_U49{=*9y>8uW+=+LeET?lF+0K*wVw96HCUk3M%Qp((xL56pjEnDmE<q|!<NPrfYNAgX!noMQaE?n!CnMUN#xG4VBLr{5MRelyeTFsvwlV$y$mPF0@Tl9W9V8FmaTsfE8dI6DV1~rKdU>5p8$1Ljg%|*@Q4{{EGjoH7GzO7#jP;^5-X~b$qz1aKkVU>e3aasSDAELiDK&4Gx=@yq5h^9Df)Ga{F@T_>*qCa&Tz|(5{>}dW8Bno<S98*K3=ZMF0pB1$KYrX$o@bw1~9`#bQ3nPT|!WD0qb8ACXg`t($s5WmVA}RhmyisDf0i6s1*a^ZM(y*$6SGBd6Lpk?Zp#zhmOpePZNX=S$zkZ^~Sw-*eH4MBKW1$Z#Yb}@JibX2%YM)9inTpzu{9*fUKkl0v$g6M<nauQ0#ELtPCw}R`zjDvKuVl>QezpP=Fm{wE4+|v2kgN(I0cT15MsZo7l=41=AkFfKjBeH0nGnY&@E1gJ)Rmo>Klx3lep)tRS%w?p6{c*=7|S`*RLCe(ifh2|Sa!fsO5Xo77rV1lYeIzBH3m^DA|VR|Adz!Wp2sKrf*;UGnBpv&mH(-q(H|lP084QZ#X=oDr6>5%UM80w`l;g`nq~xr_3v5);Rh{EyT6kDaqQr8=NA<6|&-`+0BNqB&e+MNkd9CzO@~>I^s{&%bV=7nRUJ_#CdZsif+9t0ZCpx*LQ^;)Y2s{{$O2wlXCu9}{f&IX+q;)Da1U#F~$x><b{#jTD(Jiv+u;c-){XjC`iL_#kRu>8G+o*n0R=QE1724*ieSe>AU}Zp|Yb{W|9iT#J;uzD>G~Y-nXCCm$Gww&yyJW}9@Z(lV?SC*^J4Po$EbZxK;^h}0h?G?O<NZ50ALmA!yPg{<h)IIPi{t2#VpVlbnGCzVV+9NCK3L=0RpbY#jEVM#@r55=JU2k#)KEDO@J`8#cl59@dM3{W*!k*(b{*4MsO{2(;T-yu#wD6smIUSZM%T2>KTOgcCY5xzkya$F$2a+0G1_;JS<8d7-<c+Duy+aQbd2vZz6*Ek~@;bEkt3u;(aOWU}s1~Cj*4baL4*wE^iCMdMV7lH#E@vLhm)`VG@c+<&MKTN1H78<0UEVw(!7uhnYgI$p8;kYa-ZsDP2*~_+NYvc!tH!ug}{fOrsv!4tC1f&<+U8%wGH)#xr_xpzysKi3O%X<OV6QOa!UO3o^68?g%Dlv#TIO2NRe}W=AE7se#4jENzjA5avu>`ctUq!B?$rl$0{|1nQfT;xv=_C*T{qgV_^aEC#D{B+K#c-QW)4;YPJ}1?Aj}$|WO(#3@Q}7MMt?i<RW4Vq+&DJFqqww3TsNtX_#|V`ytkydZ-xS@8l$1XLin1^xiR)$)624Rhgb(n!T7Zu^hs%nnfo*^SZN33o-{8c^B+YdUQ5#CS=r|i?RO!Z8v$}on)Y1x&HAKN{(*`YzU0q>m(`V~VGU<}{w-4O3yznG&zK_w35V`&1#SzF{Ox^5{CiC$ZRl$H1*$Eews9Zz0Enm|9_c#ew`Wx3pfg4q8vCofNUA4jdEtO%&Bz}PtQ&*+n_w`K}dT^_1r>!a>61B65wEd2oX^Q~#f{9vgarx?u9e*OJ??K{DrH;YymBTE#PU_4`2m#G$)rLHxmBshLKL{DRaEC!bTug}H0Zk!96qGVfByKRY3CnK0Fg}Q5e<G&Od@^TDf{nm|FrSHZ;ay_HBtW2^Gg`v;Q)U3eSdsv)G7&yex?c+6U*-Wp2K^8f&clN21mO(s0ITgNLY|tXOI5~I6h~uzCRm~ub$*41C3abRA~aZHy;Bh5M9gR*<^Ol4=sfns*&FuE_JO{YY3DQOx8<$OgX0!BGNjc2g~`g}k<tmC7fIFUSguVgC(5o_UsA1?W(+xXy_d|myLq(jjA3MqVzskLK#4b_Kz=0@$4+V1KRK;IcaspgBN(XC-9+g%UPo3{WuzGa_4(ezh%H+NBa56`2FGtmVEB;MG-gfS=T{0ROCZjW&jV&Exj_^<m~JP-@%q;DeVjD6(k9nD#Tmnl_Mg|09&7XEI>TSSP(mFe21Ed!fkTFzs$sz9QnRPA<PW7F>olQ>`(ccot1FI@y8%)<*kVeC!&oW+7Dwyo1<8mQ;y|T0Yes#T%BX-^C-Y&`eroP_N=Kv<QgP~@MO_r)i2g6-6Be`fYkY2$h=@EJC=Z{ps&HMX#cFuV@Dx0n!O<_p;`gy6>7?;&je{D{h%m>KmA}@H0F+exD9)2PmF&ZeVs7z!F;ygx4qCRSY9U~s4#id4z@5t==-NFohmKa_G3KDH-Ft886lN3LnVgnqka?QU(IaDuSh%50MxHZw4V9qRw{!`OB^Fvd0)&QK?yq0H>k10j83s*ZHkez(<~CjLrcvRzvhC!m?}s)3SN|bzB0-BH{~R@j<OqontTI814b?zon8@J8)}V8d+x^}iaGi@QWh7ao85gnliN6QNdjztQXABax+M{(%Ai^AZQIAA}9|wUP>ztXujowN{xc7@RsVx>Pj6-kvG%v2UFE{%867bEB>#A5kAsXgwocWGeY5ot5rJ*a}vE%K^dMowoENUR$5*rVD$||WfQAHv8n|Lzm6Fz^_w&KOS=>-DO<?NG<<pbcy(TEJCbs{k`a))j&@96?AqsDJ`-6^b1>&ntjwE?=qU+)C5HdCOH><j*zMP;6N1qJ9Cu%AiV5vCH_x!9^M1Z8Ar%^5a33t`)SH;*fa)XL0yDsd`fDl}6BOir`A%=VMuLL;Zd$l1$)ix&)4$~?G$S4%a9F9r`KgQgy4Ik}{ZlY%<#TCn+6apPPs=5{wqq5$^%NJRYceH4*hddV%b%B<I*_1Ik4N%)>stmO@exI<HYJ3c|hT6-%a+a)QWWzwo2Q}4y&0Z3INB2{LPfXB9vJ6t)LjZUVCu+yDSV9o(?RzA;MEEP6{Q9B~b#W0NqqvQfzR1!<nH<GCwYS2wQfNGV_ySr#hS~%V-vj@PS)m-9AlIiHwu`;$E<PjLI26!~2(AB<7Op>u(C=PjZXwZa`Dl-yGEop3N8i}V*ZGLxmpcLU2fbcwoBWCguT@|dzzlZHHxwe)6-XA-&;lfgAFv*&Y3b=ne2xxxf$OqQ+f_dCzp6It!in<0X1cVo%A}$3kB|=VL=aL|W(o)pV(Y3itX=p7E2?`^WsmR_@T$3ym$0rRUuIU#qU5{uyg<q%hT4q4#&v1qr$mK)%?l-fKDp=Z5y&BERuPXY5Af&}F6V}1|-c8veti_pts9EiOuJL)%JLmXlMkevE_C$mo(~H>PqM5YY00KGX*qG?*FohkuofpC(JCS1C3YgzHvZyP8jt&~0pcoVb5laoW65m0P%!jzC;T{st5En2sW|CJE+xYVQzfiwD%~PS}zXh=<A~g8K@Unjb!DXBFL(jh|v*P_{w44y*8DS8B10LZZ9*!=oOXFohTqRgPY)mf~*aHKhd_S0`G$q<10G=p(V!)khWHJRk)M_D_a7!V;>&u&Si*_e+<b)y%pa8n4Kqtl3QZwtB1kd%YFHeW((uxs%jJ&|;asi;!Nv_`&xDScIuVlm$lKeJ;+e#W&2=2u)Q~yaaP7Q=$HVcj(*&TL9jelS&O%WjLBKN*QYD0$ZeR<ahw%%7KQt*P8xj7k(TXkB29o)-<iHu2W1BIc^*+eL+Jcv?zenqtF@3s2v;!@2B?qU47*bk2CPF)aWh&O;*j1utIS35w$A5{*PY_B#ah9MsJkLsE-Zg*MY*)(2Q!Cc_VgI5eMORH`M(R6rTUBL{vb9W7{h>9bbF)TfkE!>>m!^wJ2GW4=v3w@EX+CA_qhtys+ua)@zk~&bNk>0TXn!bKY85^bMCHk-w?sr{syDEW2S=EYgIiQy!B#BGA&r2f9LIuyDHB0bV#?K2MEncM;>(Rd=2}PoU4M8Yp$^F!W0{h+c3iVNl#noYpB$x)XsJ02Xm2Nb53ed?ylX#nM>kAmhD5?x5cD~QDz(CN>4UjDFOlHJj|AoN#@?^iz{Na#^x!en0Z-`RYHCO)@(Ue-AGmD1S+@E+M<lnOFB5DsxJ0)C!9TjvjrD>I7vj9a`fz#Iqvh*DdG@w9e^+%=*0;ehMhyxgp2zP1TpmY4uWzsNZ^(6wJ#y0{kSe^mcrjDW!83tUPu?yiqk%T16zaprZmkfi`Aj?T1UoSO}SWpgmN|<E+reW(k8ge|!LCl$#<oKk>Ui|i-slgi;WOkaw|9O+3`ELB@U#pH4GtP<{yfG>Y1{Gb*qF!+T9uU@EgNjye6b^utyR&ww<9i5_U^5{~B|&o}azEBs%0|*&AfrUf(s#)g=PQoBUI~SK2SU_bDe^QaNA9xp5kibRUfL2SCnpdR`Q}$xJ>;E&UZ@D~YJC0u3@qY7<=DBCL+zYbOm5IFvnj19q^V1S0#%@_WYLRXPpzlCbzID1Zw<B+JeXUsb5iiX=~Q<jOIQDs!12Bm%EIb`>o?zj6tlHF-Xz%21&RY!U`{x4nP#nHup_z<`?@ybOF+U+!u)SXn7<Sd0502I&LjBXmj2A(g;#{T07S<!JLF{;WZ?+)vFMBE3Md}q-AUz#ymy}G3DTG6#S^z@z_se40;+E1KT^tm#QaGkcPMZtghxM2gMs)<fPWQv6W1WAMC#<ZU{;(5%xtoBFBR{-B@X1h)(_^(5%yUzG`QqkGDEP8%-{;iyX>%v^1ds>a<O<ly~z3(o75ZLQD!AcJ~%xPm_q`f14M-ya9Fiu%FlU~HAJ+k;-F+N5xDRXIf^jCP*6XF`FcI>&pN`|k#x9}yQQSJx_Wse*#s?!K>6*W6f!nsgAVzC!Ik7EQBMZ$_G*YQTTuAh9Xg&^;|(dQ+uNI_jz+ZjEWmplb+y4y)P0fwZP2j1s_V_7tdeve-JoFa8P1YlubhLoUzfrC81G>L@K33FyAdH|A*AO<JcEle@`kliIu((g+Jd?ew|&rtmsDjokr^>r9Vxh06&TKLu6Ks=M!H=h6<L0Mrjg7bfh)#YKeJ(ZITkmk#OYjb3uMbs6&%#3TQ)`w>-7rdj>41a2u-U5B9xZHc2HaaKbj;O(r^BTOOU$rac~~hTMKldCqr1%TCa(gc#Cz=G`Od$LF_#*Gg|!IyKy#v;_A>xA<JyNS{J7@qMS(10PrXmXSnY@rLG?zk?`G9Q=NVDe|>#giRd|C47iU8v?P6d?4-Lp`{=(o!KP0|+(0g&nl|EwO20H4wt34fG=ez+1yd3?k^rK_P-B9X(1k&^-~|}GP0a@ez0;2*4Awlg478Dna>(#i&csh-5md7Z4Er0=ND`d*JG85(es`#;K%x}JNCVODi<B(bSlRk|6p9tNvI!l<BS>3;yTJ8mLI<NKu>QmIHfo~NnyV`ZF6mu+kN#XaEGo1sD@qvTXy8*8!`7LFMev!6uIwoUlz#slz=MYk>PrV@K|+&|i)gos1%Ms+;g*mKpqAAe`5(~uE0;zY#ffA5|FLe^fcAWDlLsC`fs`Y3k>Qy_?=K$=`e{Ai!<{OM#g*CFLg!F?aV@QC$*Mu6#I#c%IPt|{9D%XKkTS#}4DZVV$NO-+*M$aAS~g|{Iam&;`3GV6mjB8=fRb$sLAGFF{}&ch*|1m<i%K=0WDVC@Zn~l+q=J0#K<_Lz*ZR|70X+WVx_Y2lqzt)M0`LV5U|EEziE==Q86V2!oO{~=%*#YTC=SRx#xAUs{rlu7(8060(8|DWl2951p&pd;_?oyhZYxKq=%WjMc>xAgbkfyZ0EQh%JS2e%gmrIV0p17!aV47gt^lHQj3EgTi}+0l^=JS%fS$R7Z>vw%4;xp{Fh=+HZI27Q2@29|t3F%;($U+o$S{avsfIxXBw?YR&es>k;xdoUGhuEtB(7K+?=tikWW>nu=*Ycla1d>?O3FN+xXbCxD--T}l<Xtx^a?Fuz?RV|EOPeEq~SzkJxI&^p2-w!TRXSp3f_mjZjmH3b;UJE$AGk%CmRlsrT0`vz3u1%UDd#M3$trd`&2KgGpr$B{es>xDW%9w0Lj4Ak1Tb>hU!N;c5=pztR4DlQNcOyb7v4$==h1=D}KP4q~BuRkJU)qe$tK8t3wxU%uqvtaePOHL4um|#cNs=&^3pD(b%Fo%pRJc`B(xJ!WPh+`$yt0Jr*ZVYGsQcHKI2iIHoSw9<w7sDzB1-^O?{kfg{`wyu!C_V0*&I=aLfk?!Z=U{UT)q+O_};=pc89PBDj>N(vJRY2x1RZ%H?r)fm~6tcbhOS3&^W1@9zzcy00rsO50PFGi2kHzlgp`_S;fEK>E;N_nx>xS$^wylnG?U#pLVP*_@Csy^om5oKNrH~}WLJUh$pzBWuAr7M)LqG8o>GL>*g<C>8~WGB>?<XKiJ+N}jX+f0dG2JNa}f&r{s;Fi$Lq5z%1n%I_kzrVz04|;$>4REl%HNo!wBE+$wzHF3lFT%~K=bToMU4&IqAy}*iX5N-sNlv}1WpGX2h#%qQ$s6zl80lXZ1H9K#1Vt;<#Z1#(K-fVS^YI)7oh~6*h>gzg)L1uGDcW6}r1Oeqgv7c1jA#8D3MvCxH44t&@J)2Sx;`9Yt_eZmiT6W~wmz&GIOhTS#mxPTmBh!ivVCOdePECpWqlQZ;>^sjKs{CJuqii`2+Du#pjW+C5{eorJMrQ!(<A9{PiZ4R`s5Cb73SS}3G}8!8UjJ^!}Rig(Gfup$6N-kC8o<+A+aaA6TgU9v&{J!V`+Iqy3!D_vxUfZF5rzJe1V0(1x_<Ez6Tlp%o2C`OK^IwVImeCNM~Hf>N10_1|I^WzxW~5_y|Au|B1G##eq5c9P3$S*&K8C>$=NgVYdppTyZH!KG>s#zXamuz!1#frTlk!tHziRy?o7sQ{7+<5Lqud@rcqxiD!Qwk2~1(^+6pqA7J1n@^vHpxz;U%60>dXU6cl#OTeZ}>@6<@_QVQ8q8DILqWBbi=7nz&$UY>*<A_vh6WYlTwF7J}>Im@Lwuj+?xB3jqp35j{ni7gR!^*{~i|pMa?X0E+JwDN(Lijj&JxqwBo#w;EN*~OE#BC8Pbh#xd#^5W*NBr5y{eR1(pfti+QBV#FsvOK*ll&y)GE_kKu>-2WN&(2*&s@aoZoo8}fi&PD<EaTg13=n&=acZSfCOiItJZgo?#|vcqgN-s2N{N@RE&yEj2CimkNB1z<@stzF0FE8ESqTUXyxk?bsE27G!nJpG2n4tJWvJrrB~lr<)~0KWQf+L3Qjty?I)S{-AC_H1g}qzB?&clOS<K1@~eW+Oz899ho62)I-Fn}TgiG%<?N_TK~MEHPO`~{afaOMR!%p-*o=Bmo!4MeOKukNE6A3ByduEjrj?12aUCigi!|KYZYp)=3<2Q;XzR$-!DfzW57vy~Ae^K^XYdI!a=k-uW=<A`%_L#D5LB5`SsOg)?Dm`x_k<Af3LAj|0Z$Nfb__?z_l^U9)UR=^lpp3cgATIz7j#ab-nvSoRJ=&;05G}}*Z&soRf=dr6nng`?PhIr35<5=Rkb&zCH*f~tAD{%_@gJ!wiWUb0qWL5A3-j0;ULj`9p-?7%JqK@&*%Kv=-HGV3jaX%>*k%xv$~8gRy4pMuNW|+kRKH8L)-+2@c{=cJt-?rfw{9{hV!KA=$tpWe2>e6bz^Tcv^Sht?C>3fR%c&@heXXvGQlEonG-kxq*17S4*dVLt3jp{F992CbXv!QqDblx#FTk4bn+V8oZ2l#-3ge?Z7~E+T#dnR(&!&SSKYfU%N-i4Txo@@%qEx@^;!SH<*lXqj)2gOP3|t5hr-1v4?7!iM`Gp*Nrb5gv+LASg2uAK>UyTqN-RrImxmsk6v8Vd1%quH!}tql7LRHTNGF<hO+(rC#71x&JCke-a6@b^)&l}|YY}QKs6sPxZX1Wm-Eia#Hyei!KnQ-oOmUpz;W;1%Oj~%{08G$OehyMv=m7bEASJB2U^(S_y{xHPZRw|BQ1imp^lk5XyW2D|mTI`It1ZeszPX8jgVH-w1socaXe9+c%AI)o>{G0KEZ4+A{SEZk7<{5pV!3MceopBeJz-8b3eOnXhon~N%_uUl4NAyqEWQA6dZf0|qW8}y;9~<y%uk4k{fs`xG^)dfDnPD30<_)edoW%O-M7Yj?4a(P!9o8Y0a6a0L=!MQPR|!p;B4S<;ta(ISPq0(SLC>yZhq2bJJKxwUob9|crnv<s}kMq1@XlZj+wFD9#S31C_q<=!!@(-2IXu#EzH-T1Mgv1c7$XZ7~)o4?~Z_kU<FO8-&>NPU#hpl2Ne`g683m1!qEhQR3bluJ=780M$egTcxyUC#bdkOgKd1AGQN`M90dg5_kx1<or0qpG#NbwKQ%7t)<4#aRwiwojQ7^U{S00*Y>X9g(&VYUg|nVuy2)cz!$TE?T<MTgMdG!qmv=odUva4Lf7&V{gKz9Ij2aNa4L=U)YwcZGRQ;66$cB(jK>jOlgQhisp!F0>qnC({!1*tkNQn4u7VzKbj&zcOfbND8$a`g|yQatb4|8P$VxaO~gP*+E-d4`?j19fu%1J!&Uye)?0Cj6M)O|+nZG6H1VW&E#>I-U+FHPjM(iLiLFklq|_F>|@A|i=BB_i?fE+Q$gOKes|l0O9<K|)F=L88rVw5OCdi6uj|FlhWuZVVE0qrxCrW~LGw8SpJ+q&TLWlv+;@Bs`ET+O9}s>qmk#Gd-9Xh+W}51VK2fUV9fn_v7{m+B^&^nnQXmf`tFvdo36amdmtOtDHUB3)8zwasd!}{y%}0lc<=a#?#TlN1fnp=p_f^jMvuM{!Ecvz0~en)f^Tj=jV&ZUFGHMjFYQh<pX@*ROQ#e6P<&{D5G{hMaj`N*R5hZn|&7zz}7vq+q=oYeSQt)yz4x1bFm#6+-YD=duyx)2mtBAXsOsm(<L?6vC(2kL`5u!rEv=|7FnOASepCjC<IA0vv3VuJ%Gn*<$_A6ekVsy@R`HTx%|^O2J(@Git17mcTm5Yl_EINlpvmD*JB$F5LsStrDc=euDQ`CbY3Oxrc3`n2_glBLIq%;&d6MJZTH2Bwb<gfyF}%T^X(R+l>Hc34-ym`$K*)7i(Tug{E>%Ae)Ul7{iqq)cJ30%$qNWsEg#**ZDgI;ZKNI4nTBZ=N0#%p<o0>5eo+TK!NF~FG$SkdhrQDt4Q0%`7Zk!9eM`3<9wumYkAq*@cdvW8fP{_@j>m9H2CB)CMLeP<uWg348U14GdD^ilC)6>Js%*e6krJ@ce*ux+L@zeo6~*k?pnwp!?0fB(>)*An9i$hptQ;|3UC@VOf}UAQ!=`0R4k@cehwBS$QzQX#s^j)DBYvk64k5LBr@_vZj{K!*z{>V7y8hh1sfVi4BdqmA`hcr`0?qn&;$MJw*B!e96P-TbNY*U0=q#BZU(`qEE7nJyp95l>uKt&tvo|B(Ya7mAzw{_8;gQ2$QkFC1k?aQmiiBu7u}xQBg;8gLFq=$NjY)45sf_s^70@i?s<;XY?g5AvzwwzS^Lm-w7zBYHR(c(V2DOufG;I7BL1VUptRq>S2|epmIHXz7pvfVI_;anB1axv~l%dP(qY}(v?>(4(gW483+#fDVXC(YYl>(#5hytJFIIhVvDzF)eu5^j4Wx-FE(hAvMJ~RH+3r*Njdjjbb4?FOub=MpG%u}qoWIZJZrO>p<GiRkHiiT>Bgo3VTg$|gaB{?GB6KEI^*Y`#+C71UO4ECKkJP@Vd0x$OOS};LF#gAa7`73?%z+HNUmy=#jS0QkA#Nc9^@X~&GvR0NRX@i{9tYTH<0^~@ZRo&T?7Ru}=J?40BU}3AFGLX}FM7_0k_5n#YpnTaBh?QLLl=Y)XcQJXcLqf1kmL2?eI=eL&m^-Xxzn%@aHH=xg+H?fh(~>vj`?8E!O5oqj`hm_7I1^RI4zz^R;<R4JtFYvT%DFs+QY0!lTUSNS#@6;xgnMnS_6^tJ4|>_c(U~!tuCtA0jM&S`sj0TFm<zgUH4$syBaDa;QgKCI3P8Um{k+{@PEZC)SJ1PrtTjuO+nJCJ8k@Nc5a_pJc4O)sjSmL!LPU-Wy-6zss4BlsNXL)g75(&#OB^Umi^mr?SG%&^Ws||X!d0=5Rdb$ncb~7+k>OMa+b6|a6G}BjkUlYn?sf__yV!wPXJO?A*#{QffOK1cO*mPbZCaK5twN8f>M%e`kRt6gx1cHq&TL#DTi{uRcOAr%OK6kP%3x0{J(kiiNkqZncX<kmLIu|C?KF!PK&MQL>(6^wpX5I&<LD6480I={c1%!2!U0@<t$+k#V5rpkW7^%CL;{{=ccAkzVRF>fXs#0fub#l+(=vsWwZKzQWq<A_Q5w2iiXYv~wtuP_7%HHmSqB{8W7?ay_W9jwDPY>zWu`Gb`(#bS%c#Usf7UGrB>H-vFRcu_k0wTIlPW!qn4xatsN3m`pk*h_&Z^WVxbi0#bZY%An!(0s71yhg`5yN97#<{aPy$D+S?T#{<dD3MA`98#UI~OQ*qxhHDnl)iG-nGAmb|OgN~~Un=Mj@u2t4_&{lZCYis=iy7^q%MIGFI4=>Z2pCHEc!iK7szJK~BR_y7nyX)Zr@#TE&{7188GNwjM?)?Am_mXHv}#RLmNy9R2XU<q|q-wd?QnQ&)<1)qKHxQe8X5Q*lUbmb1iM4()(Lm@a%-^A?hXIvl)qV+qf>SUKEp0sSh@@y@UMl^GHoz*<zCt>tKGs1DBnm~rVs#>BDvNp{Jb4p8C5qY6QieMH86q%|r{1t2|Qj{G^eN7`e^iY;tgI2%LtUD;{1p3kRV0`3R%i-G(?&&sAH+Uu*Zk@x@YP`CPbHXqvA;0^dn+JUtgax`T-ewg}R64V#Q}DbQiG+yk1o2j6ULZ-s3QUatV#*KDmSlcRtU{K?EaugvI{~%3*1g_Pb4Gy~vDP1h9byczu)_%@u1jLt{`x6CmGo0Tk27AR1bl0h&8uM++$!@^zh@&R639viV~B<~<`Q=2Hf|b_<1#ULcsmUf;134KcC~6u!WZ-F5zTl>)@{x?Qj|Rj{GvV2O~(ngV9nr{Z>eUknkY{M;LJNz^Tn2|TkHredW1Qr+s+0s_0H|EZZ-GzrMVd2tvpo5dK`1U^W;6oI~YiQLi^9XM-TPD3@vwlAI$P1(v}$}yN4MqC)ge8Um${<1<~W?Iq3_OO>B(#sRfEGI)51)-BWao@-Hcx1&W7D(lbDH2y*!DTs)CsEo=Xa?%Ii`Ki{e{ykC_MZe2Wjm6RK@o2PC^l0b#>l-ntZTJhvs#ycl`hhr~}X@wYWgd9S@AY3eDcQ<1$zm(&P#)yq(*@&$qU%H$@&z*hMR^oXq8@4oM4glw})O6sD%f3|#dKUUop_?Hk^+ED`ED^YWcWjKj3IdElSlknUeRrL{TQ!(|Qfg_EFo=G5jn<af<jQM7X*@=LZHp4?9MAZy215WPEC!vh+?wQj=P}wa+?uLhO-a6Cp;ZIs?vUaMeEW4IZ*Jq=z}R4l-=S{cs~8u9UPc91^^&KZ0kY%W3Q}`#e+N*jljr}cBM9WFmZKe3Gl7N^+1CXJyEBDVX-#>S(MCIQg<a#uUb%2*VgNNMhC7u+ilr~)bN3P>2uZC1lw(oCOLyb^vIT}a<dbGlmwdH?5q-kcd~}WAGCf`NF`0WrM?ouAV__ySrb=ZR=w@{m3fq2hR}=mC(#|a~o2sSG+-FJlQqduGpe5X7M6<$AIOh@P4-~}I;QE_DSyQ{?EoGaC0iU2IY%qFBVc?x*tWUOlii`O|yT)Z`pB6}E^QsU@4CxMHwPvH4t6U53#y67yaWKZynB@F?9cGi<7g8W$G=13ZTCdA$51NEa4L{Y7IhQ9IZ0IcZ;57%Md(VCx1YQ&L0AYBu6s&%g{=f%dO8_`D(FHJZRx0O;Calq(wf8`8-m@qAgd+3{2Iq1#o0|>HKM4NwZ^`N*x3l$>|Adts6LV$2T~>mPO1okLCil9?4ZYR+r_TS~Wx`U4qXiNY3~yFV%cp4Tp!>$Z@$<n^LT$TdTa>ON3@)LJ|M;uh3GZkGxc1qq^NsUFt`nYGEu5-ljc#1=?VJ$HSqSBV3VeYjE7k^<X#=ED76kyW0vySGBqB~plwO*|l;RA^J{H(#Nl@8Nx`%FQ+n*9`SS#Dy<jkQr8B(4TYS5r+%`q`k{{nzu*$wu0yMZsMqvAgrP%#~`<`}u_-gU&mb#O{9!=Xjo8PLexFgjt=#H#gOJYC-SZ0vfO6#hAHB-rp~-MJ>P(R>|t?K-)QuD4avA~bIhlPbZKVzQ8$RzM!!%0MHIXVL^S0O&iEPOScB?yD~G*^R@%RWzdQ1E<{wl@PunD(!@LrlqTIG7T(s4&H?a{qB;Y{6n?r5s$2XC}Mt;d!@3}u(dw0#9fw{73k{_M_IS{9gFU3pdp^jh2(d|dy!IQJ&3hz1PM^`=ii5@v|TH{>{mm8HcCvfK=2v|vKTC5bSP0lF6zZaZl(~zn5u%g?msU#bh}_NYvlyq{(=0GiDI8%HQ-KPzYIg6jfU-AE(xjUP8jqLd~&h}$ZPee40>LuD1w=LhbXo=`LnxE<SAw;)J>8P#0B-cI|Ir3TN6`>&@lC5Bv-DX#k!`**F*Qc91i3EU=mtRq;jn~2#E(#-U&SNu@go|7p=Kjk}O<ZrLl6MavzDK3jsm2rxwDfg$}MhKiASM5+tP*Saut$xBT<0iXI{vmjQ^X7C4_7R#!5CZ=^ef*cNXP7VrU!d`xPDng7PSo4Nu%dd)jv?#P&V0%IS21sUBbw|RauTTKAk^Rp%4F}^@urWBCAY3Z?$%}U0Ic+XuuyRN$HB*Loko)u+A6*~w^TA<^X)sH1v+5d$E5bBJhX%{Cz8r(N6SNHy6qtN1^$+{HJ5w^rx+FF7D1_VQKO7b?Z)lQ>{6FEeR1WKr#NJbz@hSUK73;+z^K?xF|TpD>n0u<o|@TO!7<{|(y=#!Bu$VWXK&gRBp<P~G?gBoA|F_~nNDWym&ciLOtO>h7RtEw{r7X-Kjums)B?KR&0)_?C|f4+Z=Tlew4wZ1MPWT+JG)I$Lu<i?o^M{rwqZz;N}4(<@TS7&DLtV(5esQ=FS>s<&{owtSTzwG+?udlar_#9-aAdbxVT+X@jT6Vu<f8GE7-#ROFkK6w8v%b6K+WzXKTeq+M@gD5<a`989m3~^@B`&VrtG|YCeIxr{>&8amL+6LiAEn!a-B#Oq+vV+@cEji&GL2onJj}WeGF0k9L1z=wr^}Ezw=NRpDEAnG!^zIgeft(HXmIzsIb3#S=b9V4Ymws>wWtB#w+5d!Mqwl_mbLHNIplxt&XDzCFYIRD_uf->hfUe}Gi3PS@-Ey=>{RvDwbc&$wZeY4yS%=e{n%0yu-8r*8SL%<++W*XZMUu?8j0d=lXF|u)`+KP=RS46$~sEmkT-%t$J8-pAoE^wqUHj<wbQoD={|O>VqYe;0Y1}e`%EvQiN5pkVB9I|#%-H7o2&f0s{fb@swQ&n7BQ@?t*p5!4!k(>yR4NhGwMM&lMHt3H)8wrHCVdp??L8vz1g_KR%X?OP1||8*41>j=f1ga88)xe)|T5B`%(yBpM&b|`L(*Yyx!O~XMV1NuHOqaoO5XJ_xkWbUS(Z>%sqA2+|-7Ktu0GdZ6@`nIDB!acCW`(vU7XbqJ2w>4>6_7CxXm!yHj4FDmx~Z)pA8ksg0B$JuZlYf9iZ)nSD8AO2dRP2=BH!|2Fq^{9yCC<uqTJ!S_{H=I>X2*xlTlu73<&bA;d^e}=p3W5<+P`s=Ub&-XUmcS0a&4U(<79c%Q*^mp;Q|4#>7^d91duTKk?t#!$5-`%zCeec`@*O-KhX!tSg9Bb;cj9HNqhj(E`YrNzEHq*Z|3VudrbvI0wzJsgXu(9{jcdQMk&UL|&7Y{I)fcxT?<ApzDUCZ6lF@05I+m3=GwQ;lUjctR1qZu!=i`vUQ<|^-}q_uA$W9OOe(UoiENZ4FNGcD*?s_L$0rvAKK8O6J#C^SLLP*zZwpfPad1i4~dkmcz}EJ<tuB6_kD7ZwM$WHAcGxIC;^D8}f*k{cEo3W>=Ig#*{7mDc~-hPh3f#SP?kHPYnKyWZXJgKwEObX~1XC`)%?e|y}l{BS37!S~*=2`0xAlLl^>RG8BHl*t0u9y)aDDzDNinTd;$&9usqbzT=}uHNPKe7m8(hR?6T-}^mb1?<+xk6n4Wvhe>^q_11|sLA^7YOqdR+;dI&RaX~m%c^W^+SG^>zs*@EHa}h9(9oc+tnk6_3N!mUC~R$L@M5tcv5}9pAQ_egVmG#2nNrIZO0T=)j0}sIK|zrgxqy_>YAMCYvR*2;v((7!>y5{>RVq;&9IsKt<KiN;5DlV1M13>}LXQ?JFbZiiH3_zfHc}{pWGEq(%w++or6qnsDTN|MjEECaQos^bh|8^W3iX|?ZD|t0u~{OMJ{!zL0k_qP6__Q)2naTT!*T2Sv8t(WD~DU#XnkAVE(2xyk1=MUY<&;olabt>{(5s8eg8dBIx`BEhXRY@Xc%A=ny3ONdK@UCs6AS=pu3m-F7%H5wQkMTXZDBBZl5E=tQFGc+Pj{a9qfO(=Dc8+*>N{sP!O$zKspZ&hvSb3?$#P~c1SMZcMi;xrR+imX}JCR8<P9n!Lz*uod*WQX#>drJ3}Pk##VC^uB?QN0~Z<nK7kEcv1~GrlvoxB%R~kf7Z`)Z$)I3iaiGB{BpgHsAWWqIqobifu`yvFLlha!1;aq66MCmW|5tJ9Dil}Y)}}P~?r}G`r*1>cuH8FNCX-4!a69<#4d3vP5_K{RSgB}bI#Ei<1*IZOv@D6sg91EO=+co=N8*wZ7L7*ppa2v;6r_stkSklZ1$jU+CFH~b)`fxLlFJh50WLBoXfO-1fX7lQS4M1NK_W#7jj1SlEaiD9&qRGws~J8`ggVLUUgr-gGou#t)|mKZ42!p6x&I+XZeaUW%C&}N(g;Ua-XKhf5!XtR2#5weqKPQ9B*k<rX_bnIQk<wbG;D%RSW;p+4=S!ol3=uOIF83w9I-i36*XpvU|Fkzg<mU3s?@=R24esVE~7MjBAwe~J9WFRK$ztzBeE1|J;?$T(MxGekJA#NS!$z7R=2j3WAS6o8p<|ORbbVaxOv*>hRiaxPZkS^o*pyy79mkfT3W5I08JptT_aW*7E%TR<3JDYBS%6`tX$b3R1iK%;X~nqks<|5B|&jMyxth9HQt8$Z0ZP_m28oOhT5r$77mJ{nuc;ba74NhVI#6o8`(CP2V!DkLfU@MoU&!+{+rIhrRn;;?+GS8o%PmZt}*t`X3K0>vsJ!`azQSnjNtI2XiUIpz!$&_gmec@Lr%2Q6*lMOeO1+H9Wep}iCQQ-q9suzP+*hW?P7E)wJfQbI;H<yaE64%BN|QIxX6ct&#sb0#v^qsos?9fel;tn)$^=Ve*O<tKy|O~MEOqCQ)M`9Od8Z<)z=DIfyOFW8`Nshh6-s%G6}sgN)=3|fdpwF#SKR&2)9Z>FbNA1VifAc1`9NxNWfsj(%^Bxs}hVcmQqLJU2>}?%(R@CsHzsV5)KTelN;<zp*Cizrh7+xj+8Tt6zBnZAkbRw51^=83<QdlTJI9bBociov``zgHt@F5fo!`mo0kE1kz&tErZeGRj2JOuDEG>WRg0b?EPvFRUXrGagK6bNHQNcV+N)$)B&xFPawep>I21A;F=k>#w5ZROQE@)YDOV7vX?44Zn11hpNz{X7#LRTTY=l}8A|^qiU@&1YSUgozN|p)O&8xpnsg>IzIJdK=t)$60mYO$0sZ@ZoI2ths5HTQ|jZ(F!WM)S)UR+6;j0I)i`ZjN`vkHUCP?W?3(L#|J7@W_Ag@mR`XVfDuPOitw1(MmaVg<(8UT)Y-HMdGveOKFJg}(0^)eZ7<&wu7;0iB=Bgl?rvbj+Q*`RVS170CLWQ^#CC*50{fX6<zh@^9t-Ia77Jn{c_Md;6SoCT}`6EeHe-3<wZ;aKi41HiMln*(xjhW^1?nwex1Vzq-yE{HL&{&$a?-N7gq5x;U;JQ<v4Tw14<Uh)mn+p}0@FLHX06(j-)L9!ORNm*TF6Z_6tPE4U<y+SQn~AY@zV;n=U=M<wLt-h&ubt3}C!^x&IToTd_qq1!=Lbu(CDr0ravT^hkSXAzH#OL`EOQ}86pIaLPOBxPX8I7P&zmDI^tp-Cp$mWm!CONtpPe$v@~RLa#P23V3L*+UgQI@<E%vB;PU5K*$$!$Va?RwZR5<A<SIAPEGS2oFSF79iZ)X6KJh3~UX+SxJF?(n@@0m3F4(bRBI~wTi2eau!(}9MPh{ztT^5KGa7*L<JQw0`kh3WC1f;AI}Ll+hWpQHsnDhOD2>62Q&~s1R9VLNB}$@4|sq8G9)0Z*5hKWRZ$eRq|Q|ri5E+(H0(+y3^F5U*o_Z~!Yqyl)+A0fLk}7ql^9Jfm6)+3Ml{)vX;mIiiw!^-D=>iAt`b7SMn>&{j8<Mix%pV)=dz(RI5gI0BG_DVV@XW301-D3QIi_B01?+(N|GESvb2&~)Oc^iP`M(j^)fgn@ks2Ir+T)W*vr9`VptGjr6DnNI=#Kr<x+vR86`z*g!<mlE%WMjt2ge*jKvJcu9VZFDx`{2OJd--(`pzN)f$v=umzUG2&Eox|MSA79ORB1`pYz3{d2xFYN)!_%;}nI3;X@`D)(yJUXGDNf~pK0{&d=?R*%`ercxPWjFHJxeI_c(F;9epg8}UI>XFFsai1KM+Uku&)@s$OfP#|GBT~=ssXo+dU2ghRttX9~*nMn$nPgfF*+j8U875ch<R6Z#s&O_}uzJ!^8crwInKV)Qa0)0SJQFerrRZYxegzdv3RPf_56416^Kg%iPQZBkwu%6@0~De@J~48jN@4Sfa<kcN8aqH!4;HcjBjEv~q+{`sGPxv+W-SeMgft!^Fb$0dhDOI@Wrjubn2=a4m#$9COKd=G)&1D?a4b<3wO(t{V`1Q3b&kabwF0k7q8^$RCCid=?NX9tJ(kBNwzX_svx-%bOT+v?VI`hVrZhRWZ2Pf|xS<r)B4o0YiTju`eBz@Mg<L;dbs6z8&9%xjIyB(G(kIE-VUZRf9-WrCnlL?EHQhe|L8t%~VucDBrzJrktpSac#%eY7CdxHRR$OY4q6wV1;DKer=|GEQQD9vd79ipy0#06JM>aQk<iKJ9jTVXcSeXziv6C&Uii#+8*%+t@*ITZ&vhwC{zoPylEUBTOxcFRXBt(m>B#<ZvwppDiJJUkvF+#%i(9Rkx-JRY~RMj+-qFPQ>{77gfYNv`yt+J{%0x53PB~4O9MnD*Y*hEmWO+MC|q+Cs(F*J!KJ}zmAm7FvYZE8^jt%$~9o4AS4C84S;c48IMghY=hl$_Qcp!kT;T%eFjJeE#Htl(rWq^1lPiL}IKNxfX6ive^Rxag%>qF%CPR7*C?Bcv)Jk*b`G0n0Wfx62~bGv%1KTnLGDrc?&IT)q=;ck^`VQSuW0^x&i!>wz;iL)w-!GemgUU7V4dk(!a0%jL2fMy-uev1`ZPJ??2ieeCg6K`}4;H*ru8^&vuX^a5id#)pL{q7^JS$gp%sYf(f%Q*%67_GKOoPl(d`CaN{k2`Lq^9T@IR6J#b;wG9l2O;nO@REvVr4XJG`bEPVZwiSh>DTa;C#=?j(BZEP#kP#t@Tn{WjM4^sFfnwbsIA9=BtPKms$6XgJAOJ_hBw*mt>8yP&lZi`01Bm>^WEeD;7@~+EP_EYgcA09c+88DWhX$iT@!UDEQ9(n|JZi8dbsPve>vOvA_O;)CzqT@TyV|z@TSC{y+ul87{oid(_d$JbTfakfZGLs`VSDZJUDxqL|8LyOyvqI0TR&f@y72LTTZZfWS(|GQn?u)s-{xE{yM5g49De^khOHlLkGFYW(`|>|Ub=S6{J;7j>;FUd%g>+dd+z3~Uz`0c>+Y|!ZhNq~bG{4TE%Po^R%PYy_wL+{`}uW!SNH$HUiaSSp0j$p=Ah%o4xbyp-`uv(`_3shd=Ps7@?&52r>*P_Vf*vG_2*Sp-PdJ)uz%N=eZM(>jx)smBrqyie4<Iz`_0~-YLpAYu3xvd_trH=9a>cjF)m!#;#{(mJ28Xv|K|4FY3tXiKo~6WRCFe21~8FPanMi}h$5uGN;haj{urZNpoa+zC>^QNjZG9=6eP>UGHr+t&s<{!49x=!IA{QZ1{x-n$pRJuf@tzo9Tqq^*Py#hkidul!Q#i_Z_VQYqGT;I<?N@`+Czwuw15;L5P%LO0J$LB^qX_GZyEsuTtg(#Up*ub>oTi2F|j(y>ya?1q$aHl&uTGxFx{9&TbBm0rG!j_(}+LU<#Ji=(9z|g%Df&e?>LAS<dgB0?OHuiYmul|h7~I`SD*k!5+!t+J+ku)Q@v_rl>zg#@~rekixkS3YkEs;od(i_iS6CFP%c1q%&m9Nt;*wx1FuTm6o&?vYacWAhHs_1)NUG4HJoGIl)d)Y_vyCYj}V+bte`M>xiQ6#q0AfmzjezXbo_SLG1R5|y`9dx(om`F`s$S%sa!TldG`&k-A{HxnY?rOnA=@T`FF~_C=-Wfs@x6hs|wjw00Ji9ZPGvh2PO?XAj|2TTq%U9&F^e8LCU$Ad%E76R37Cid*o*NZf#AB2=itmQO-dM>%P{ILEhYar;o9!DsxZ$u~nwqY&DeQUuFDWp90DSX*wfPWH*91cGj2mGPsb^u<6!0IC$z?%zE)sZr@Gd(?}5M6xo_dS;5jsQb!79U1?Zlx$m26)0I?*YMX1BzGY5`C;soeGSSzM((M+sZtjp$+5V3lWdU5JOep*vA=uy*_zjef&RYJz>6W##*DqVy!^s3v8sK|_^W%07F`bLdMJH496@~hEI0(sRs;-*>v$Cj^)>%@U0e}DiGyt<e02~~Yi6kP4K%RzK80Z^B;t5lV52VyUF&?Ra5OPKuf(#%S5D*wZ5C8xj7;>D?Wp|vaCf(_tCpaX3_KJcoE3Kt|iiOk%$WeW!oltx%>=`x}t01Vx;((lJ)`LtfAK3p%$joQ|MB$lSo5`Fd(CQk_sLl8(zte`uAePgVX0U%M7z-u|CFxC|R5jAaNx77^(_cJdq;*Tlf=?wAly0%9v+*dtb%$8J$B~8gqM5bfehS6(R*v@;SYdGYB(CI)4Srr3yCf8>atmELZ8NYH;puzK)1PdIBeyliFFHq{Y5v@-it9UJsd*pKrJC9|-5$R9P)cIQ*7zWnAyv#gom3o?QoHeJaDgEnp}Dqn$S!(Zv5Xmv`dG|f@*+YswSH+0JFgN6Y2|j+o8$`BVx`&$&E3Yv?S*!I5WiC771j1vDC)482L87n?_e$7bQu-j0r%?4Xt`L6FcAcNIYFRY6$GZjQ3!0qAuHHx1rcLImhRq_QFU40kn@yc(ps88+djC|wIy|<wJ9V51$nPYs~j!u@(tU>VdBb4NNXUl43&)G(GE-X&^2pq|DX(5<_(avMdpYjqU23RhT<UxBOd3|jiv-aK%F_??M$Y{m<+(bx#j9b%-e6==^D%Wv+*`AOrVGEJm>|<B&++v@uvFw;zPVUGT^K<;}qcd!zBAFE-l5)E0*-y_L%0f*1xImrL$l!ELcU7S0qB$un#gph7|vZ&%U2^`}VqmPA3&Qycx5`4#I9{6cwMnA2pU%Zb~o?PxS%qCCPKVrIr(H#I#KB0E=%X1&%F0i_ZZ<M4*zDYAiGNPgDg8{p|p6U_g>S2O=p40}N7DA}WHdo(}U*AT)84suzI)qoHy>mPUu?=oy@R`VLdxmZP`wwz2Wvrs`ZCFGIhDuF83H{$^{@%f@mYo{=6nofw3am+f3#PwjIr$&i{!T2_=tAk{3vSQKhnjhJRY<*kXoQs!sk>-pu`NlCA%xZUR0)%t0(DgeLQ=Kn3K|MEShamLk<;GD0?<Jv!S*jp4-7@~Y~`Mc(82Fyo882V~^{h?jS0nUEPy0))THeDc2UcntM%gaKn)oJor-0w=ZI{GEI!Io1ow_mh&g1nCoP6F-5Sd2zjhqXX&C3@ucW;XV1-@NK7agam2Xqg29r1&<C(b;e1TmfnxoRq0w6IrgIw^$MAP71ipXwihNI4x3x7#+1e=p2<=$UH+NV&in-px$;mFxMHb?6cq(d;3cMHZ_`q7%=A|tRK1ni~nRsv5$?IsGeE6{+ePFkfn-W=OK9PL}r7|CUafqd4@eaqYiI;Ivc_|#CaEPI9@tHRS*gm5<ab$OzzNM67(hN_DEpKyafTsOOfq5rR(ofAZ7mQUuyuWAI1ueadXbZ|8SNlaNW&8qY`A`Qv*U|q%~VpQsm<YK$)MxYJOrT3ITcLg*&`pFFvOELj|TcPc*}i8|6Z({PV>~p@YPe8ZHfVjZJPmgnx+%8#HIeUlk9D3PMhqtz)sLjPa0SX&^#GvHVg*GttEFg8%p-!vzDHp2TK>Hk6>yRp1t+A=YllkmsXRdEHwThF<aWdPwk4_+9HvF_(+cpU_@2YV}=0l3|I>6ljHBctFBoPhy7H^EA*VbODco`XQMe7{v<=P<gu#sM(hqg`wxRx}`Q*HD5+iSOzxo>=Xx1z0U>LtZAZh|M)7=YZ4)Xs^Lsxfl4zfWpo{@As<-?HpzaCxJ8fGQdVd%y#7^)`;%W}IXgm?a(2wLTKK(~inoGx%EJU}WGzx*z>R7YIs;6>SZ%&ptn%*z7NSP^o!Zt>+EihsrK8)08j+V&nQ1`$Pl7u2Zry@(&>6TyyR+JrEyMdd)(Etdw``=X7a2>YetczY>bmzvq)$_>WBN91T9H;=0ub_Y^R}(ojaV)8p`|TA!_uKgeDuC25#2L!LIJ<FNWJ>hf4HEsl0BZ4sFXz#W7v%3_a*dUbGWu%C7e{r2AxzIVnG9Wb5Y{00@oI^spmyXiUzD^aa|S?WeFjSx?XZPj1qgqj4CR0dTxxPe_CCY$vx)zlms_rs)t26(V6mf{u{Svl1cwo(#6O4ck=pYTZjc<>2Mo+4s~+Z8U%x|lTiOnG`k_5Z=*otnrA5am*z*L)}GD)H_7E?6&xLF=8>_{9&0{qTY?u`4SG7F7wF{#dSELpUUld4$4X>DRjv;i>QR?0)z%g;;WERI*(EBz2-44AHt?jR9aa?5My1==1oT2`?6&WXS3$OduqZp_zPu8qTw6He);AdXU0;YvvmXhehtdn}%b!xrXbSJ1GS)mw3xk=jf+k}3!c)5Eq?{dKwpzPIBfhBu?`4H%v}+T91a;GrZy0zc#;rkncp75Mf4^`(%>;hF-E!NX!ssvaCX9e`#<9W7MNytFMg$Wv1LZ^@J`&1n+sLj!99O3zuF<f%%ud2P2$)ag+LI6%x!Tb!-j6*q2*^N%SZ@;-`7?nU0bnUXV_^x0@i%EPKS;?pUxiaW$(X^;sc;C4-AEXhwg))KuOYz?F$oUPjSjv-r<gAB(+{)%U}*#nL;X3G7#RVKr%#{kC`xjok+jm=SN7vL`Bb)f4PIZ6x}q~a_Xp(-6z5Ygsv-+lqxr~;#X^L8DA-jEbhSf;qCd)Cq{X?R#*5EW_Mk4b_7oS?WrsgOYo@!VB$MBBvE6VCQNVvxuU}#%AyR;$o7(Z7YgVUrEUW(RsDAp*h<!N^&lxBvxS}-Cb^Q~GMpuV{0xL&kDFOMimdU11qb#c9C2J5P+_?J`0j^nbVVLU(C4TT2HJXeAL?FNbY^>!$l59n{UcDwl{LZqZWio5v3(8NJh($LxOAz$IU=e?p7Uyt|4^vf;Z@KA^8WpV%;rfdZBMq||O$4$Y9(mEbgoS-J_71G#1R~8p{!8P?uiIlMn(k+!RTx+*dSZ!FSjwQ^W58u4>N}J?Kkj*6p_boJguv;ox+!@k?Kiy<H5mmdM+giIGuKEsl0Ur3)2H!;lfpB|o4RdX5*#Xl{ZTG7OoAL+Zvq2s0~>~7j5zCYi{Pk~hxHMooeXAh9|QNrO%hxo+roDLA&1vQQd0k}HY$R_FUhqTS(L)R@FW3qP_jxUX|fkqPw3eIa4bAPJall$iC-)<YhfS7-X{P?nh+>}(FVljf@e;mF2jc&h^={)?Y2?E@8`V5uxLU=FD^|X0odsJ#z&O*c{P|}l1p{wMecZ#^mkB?5`~eiIe&1!*}7&h9?J`Bd5)ovu^r&i8M=JfSZU0?AVWlGapkeY--keBAP0|u%7!tS7XT>CaTP?WC`O!6<e8jddJ(Q30ztT>4P#W=w9yd)>T?TwcRfnMiSwNuvFW!^QlX!FN<!qxOlarPY1~<N9r7@4ULI-)J=k1N-7tnGlSBj|N|q7BN;5Q5eFbXxJwO69wrP-CmIhi`1zpb6*u+W37f=t!%+k0KzH83bwLwigk}}o;lF!*Zh0pm+?Z>8^+F^@yypwwu7?@1_zMe8t{ID-xxYoSP1U1FTC+&Hz%eML%sO!21nB`95LA;AOg7<V|4Z0s^!z0j9Wy_J6xn(yr<fvfqHzJUKiC&k@A+B$YJl%}T3R<9BrysW+zp&$vA~&|>8{sl_km_Iae?bx=wHmEB;aohbVZwbqp6jA8mm{IN=qhL{x+u)XDnqM~*NpFh@}}<Xdqgl((r8DtR@I=oLJRH4S)a^WP|e3#M)L(cMPTXG{1!C+(0~^(hzEk+v@@&^JuSFL-e|p3X_EXn%ZDLoQ^>OJYH+zixzy`?Q$LUMh4tQkUI$@WRW^lpIDvMLDM|IKhy8@Px!juqEHA6D<<^wOhY;3$kO~+mkjV4v5Wvz-WTF!T@7@bYiF){LmeyeoP=_B$H9Vc4KpKx6C534PQUO@G;PRWNQw~dbX7Sc%qBGS`=(5|@5bZGhNWgD*Vitr^>jy#%I{^@}#?oa!Te{X3KnTSf(cBR)<SGgi@0D=mTaZLa#7j&QJfpEvWcd>^y9QrB%x`gqLF|Y_q<H$5#4@CwUmJ;K0uG*%RyDe`;6Wb*c}MI`%grz(Cv73^8ocqGdJJ?4_tHDV9qe%Zg2jz~=Gh8Lc2J)qTB{?&Oq+RM35%ZE(SZo$g0Sl)fi23Cf6&RqV~}9ON)AlPHL04HGLo&C#McFQLB9)hJAQk2K&)PMqu_~WANXH%+7au1MWt_bG@0nC_2s<Al?V{XY(uXoeBK<ls!IOUk1(r^OS=57ugs%!evcIfg)BX@w6eQ?A5W?wRd;<=waPRDF*2aaR<_fxxUrdq8jM#s&;d9MNg$)rN)M|RBxQyh4`r_8X)rssiu``tzO(p~;Es`WbWaWOG)3+pQ=^7Y`%pAmuu)D}#_Asq<S=Q2$Uq6z-aAA$2{8}-%Hn_Y(C*sM1*QsQ7_||IM~tL*oCPmw6u-34WYN}zs50*X7&>7F=|ollw1}W+*4xEOM5sC247?<#H#*8|{s=p{)5zoR(Tb|15Ns+Hyyh7#HQ$;yQJ*?d4O>?7M<_WS8XAwn-nj#w;E-*+@nsG)AT2qRHgJJ|W~`at{HMUp!ckAU8VEs-^2i`O8YziA?x46F5bsBQdn+Vj-uIgC<o%Bfap==;Cn6-cYBu%T<$!MQErLj?-DPVWFY=SJnJPpvTvi2H1#DDZG(b|$*=vxLUZFJxWG9f*LeKy;E@zzD>DP^CgeQEEwAeLR;>Oq@noa0r-{r`wP9pl~TZDlkYy0DbCY(y(^R)g>u_ojX|Lsm!s;G__fy-z<#;S_i9?gOvF78-&fKZn|hSv-R$5sL|e=tk`I&RUQ0p-d0F^w2YCor#_Pe1xZ>#CBD5OE$(suQdo;6VTxKqXbr&c+nxllT!G^>=iA()qldt{6mvythH3m^TBBp)KrfHYRG{3Je8#;`%L>^6QE7^1N`j6&P-IC|vm`YXB=){zgDm3L0E!pnx}IZ{T@d@NR<DkAj&!pfD-D*r>0?JQ1zLy`Vsqk>nhz=*6>4QVJqCOUmyS>>7j*=+HtwZIe0lD617>TKLfClW~=y^u5{&eKCu1)Q%s4S}hb1N7^Nc^_vmS{wZAWCO$jBmRA-J89)blq@t;S>ZVA(idCcIb{9y1mm1=b6H9&%AYSnLsk%FggBW-p$4Y53jZ4y1@1f|dd2ooTB(sQU538A+$+;@@K=_xB!!LwbQLQz&cw|*wJ!TB;Ek$|nwQP^201y}sp=@kgvGx|9=2A~aur1q3aq^f7_(Ri|X;r#T>>RKO%`3Hu5xH!b9q*kvj<!S_oJC37W88crJ-(TiJdI#|U6Us{S1HpcHM9sr{$S`Ch>qIryu8Lqg?{!F^d}#~Us&Y&Y{}bhiB6(vwd8OH4YW_$P5TZN%q6~#ylYeB86u!+E*^hGmy0A>2vBzs$ze%OQtq?WocJL5Dr5CrnHwi-cJK16tQlUJIt-itg^pjqN1$;z5pr_4m#P2{V|b1r)NZ&-9CT_|oQ|VQHd287IphmCYA_#@+!aJ}@7OgLn5i4JWl%k2b#eL8%rilT2r{&s^wXB2ev28QsYLRn^XYu=LuseTh+-&yC66nbD<siznb&~pWwsL79hw7S;@hcXNm*r0?IArgAG999SMEyoU7$~`zKJu}n=f4c5;6@xD!a0uw5rJ|&tQU%mUSN`V|k7<QXPkgMePuz+^H0@PnGY|se;?rFVmM>36sPST$L96Eu$UjXF(%3mjE2nRIO<FlT77BAkeH{nN$p9kY(^d;tvA}h^yYsypx#2jvF_B4m2~4J=@}M?_DBF(165_y5pG>z-SgJ<uN!A2Fg<Q_sOlaBXpTJ`lKlKiY3V5_cY5#XyZp%PaRx2#7f>hc{dg@d^cj{i3zA@89F8RZoSbOdw=3LNvut$Q|bGhY!P@hoQG4(XpGJAM{uFy>jB$x_uaCEK<ffh<Nw&7(nc0EzB$#F^3cWz#EIU@XOpL3KjfP}3C&kV4F9OtT{;m6`G?p=An;JvKa|nNjS|`m{0QA7NwnG_uEu7D>6Bsk6pXVH3{@8<IP^~wEa)-DsU8L3<*z2E`yRD7k*VCjx`3OqSO_DE{W*O>7QSCAqf#yK8hZ9TV7GFBw!UvF?-SyI0w)&^^cm>c4j<9{vo~SA(#g@78@j@C*<K^NUKag#lZr1Y)NeA51@l_QK$o)~cZN|HfX8kBdqF*=*tsawzh*^W@Ow$LFx_kYrWz|$%A=tz(PP2+Dd7olm9m+VVNkufEqsjy7h&aN&p;bJ*8X=EltyjzZ?DbIeTfsMe{VDpzoKs<Kz*G6xXcm8wX@sg2~>)iNekB==aGV757d$;94FfSRk5F3H>1YEAEmAZg|nd*A!sY`4F5QOyGNEXqlJ`kcUo%q1=&HE-B7G?>QlQCXKN_*vgazCO0HL@C%8;Z-tV|e*FEIw0P-F2YOZjRzRL<OwK)b`IYglwCN3Fy3uA6FXC##(rhFdwu9HD_&`xjr(eB{MaC^&(BbQc2U6fXK)33w1i5wfW))~9*HphWgAL<8nEKhAksk>=oY60v4qM!s)xJOV>V$G?7)GcmmZ7TO#6tw(n%qYjDZ3!NIS0b(%CD!7=1V?+pJ+XaAz9=$ZhHe-m2FS-&f@9;^FsDqd>K^NNnYWgxHI8kA=jNZPtWds^3G&>LrfsjSFhBs?==*VUcJP4eGGa#Yi-axw0(~Au5j4k3TclVLc+_*I=OnR>lg5p{!;%^@yKWzNO_hbi(l*qOE9)#h^&R9<u{c|{_&CDfMLlwA+fGxM$@<?2`JaxZ$ia%Q>5dZ;kL6Z2P*`qF>FJE$63RHHEx{EJ5W+x-5*QlVoD$QZ$UtRRJ#(v{B_p}8wq@l^YhOY5A~uzNkC<>6useA5_G^&Mjng<PzDI{>ahuYTkE*4+A8p{@!aVbJM3WnD4he5|8l1Hg^D)B;obwZHMk_byAlQ=8H7S8$s6`HipsR!=+9hD;`?K|=Bof38^iDJ6rGca1V>!OmO39M*!6LsIH{sne=bcHv;#{_rN4k~Pdc%mJLYR%F<w$h|51%W>UhMH3kgy3}d(s-ns|HeX0~=aE?QIc=kpI93354ZiAaa_IO9htek-4|is{@rTRFf(xggZxXXDST*G0kbvZncavN94Kr1TQ0mQbLbrN_-f~{dWwY3;z%xENvT(?@gE%1@QB8&nj>a-Z<*8GQb14O0BjlN@Wk8G|+-Gye)4J6gmasEengeXEC5AL24}~_;{6@@+{U9Mwb@jF$UgRz$?0rJDeeaEQ~hvHE{GgAyOo;gn+Oh+oXQt6x)?drq9M2L%8<GWghL8VU}#9t(PA3lT6kiuAAbf30H+g7$>%RB9TQvPNaavLz1T9YIko&10h5;<%FPKbN#1RHagie?Fo)#D%pTPPjNc{j%Yvf65Pc-tslFAjxvxUX;(4c+|miLbxnv2RZ0+H&Gdk%kklS)v^|g4Zf!l~XXpf|OZY`9RJ?yu<|2bp^{hrKHdxk9A;~yr44Eas5Z(?LUc)Pkz@J=MZMoN!icJG#C`+)dsD=n?8Pm6!TqG@Y`QZ`wjZkSG2jiW1(7Dlp8V7)@k4@;x>&P2o4+pitS|&qy;wEYMcKR|AF4#;@q-XCA4tWaM(9W(cR#($wxiQ3}MYoW5Cd042xuz;u=>q~ip5^4w%E4)>pcuwzxnWW~D_wdtvOx6W7xT8MMqpl4`U5A=7}#!=#vq)Hx{0;8{)J_aBpjsr&e?%#491@-A-nPu_8#QE^9G7=i8a}Pw1y!mVy1eRznu2WNAL6~R^`hlI;q{f#``zJgiyJWo{L%mLnSG}zQ4_MLy&ca$$1oB7D!=ww*4?Vqu_G@L}e+6SuAqQ1}wmJW>7lHpFw6nwrcg^s5a?px!Etj*XCXLqYeCn{aT-*IrL<xIczon@e4hN6F5zDQ4Q%wlg)ZFa{~FDd|3@6ak|Z~_?8L?VQ?nIF;iM=QGwbTFPcR_&nY-KeZwm`iJA!#iIjPWxhOhDT@)O1sDwsNnC}qc)yQ9=7NlyWaF`Jkz_haqJmX2xAIk5C&Y?Ht3t!8txj07mi?iiNbeKeUX4ESeKOT6~-xNrI$ykwKmeX;jH5BE;8X&xp#@q4Dh?Mq#OQzhaO@l@n4I<)PgS}BMl-ckV+&co)3gD0gNRg7#vhCWMDHLmw{dzJ4E5@6=zph{dcOtg*5<4{vi#77{S@#LEy+Rv5^(sgjRY9AAI{7~RB(>!X(rDsabK+2JE)1M35+sh_`WwcHh9t`>C_6G2JSpsDh8iP#S#Q)j;V%vxnkVZf)%xHSf${;Fyij6Cf&p>s^ow;aeRxYTJU#ItPy+(C2DT$)|65AWcg~at*wvZ<zzK@Agmay3h~Bd%K%O)FXioo$V}(%yLGTS&Y-*?tvsylVxiu>2`Ii@V`!MLm)f}hz<}Y<O=@g?hS$a}n^q;)}A0t?gZ%Yi=I#9{78XF5(vW1;YH7}L*8zq1=_Bu_r&Myz9>*PGfIGqD1TKheUE6?WuqZri(04$B<@7YU4k{iK}GN~X6kNNBbQ{n;Hi?=>uKKxvB)>#ryZFWJgb%{1b4n7|BTiY?b3qiH~M=>hSKF$<<%^}xHBDA){`L&`*(dG_b@O_&Mtz2VN?>5Z$6-p>E05Z7&8Mo<PEJn+UNjp5wNb$24G9X$U^Tz;dvAxfrY5d8L3c-JoxVE%*e-)6*uxg=9H-j)mJTJTYH{qHZF)n*sMsln~!OC8=r{Z=|v%`Lj?8fSuy?QGf5y{8WUF<F;8H<s;qVDn4;pd^e=#h$|5P)3ZF;^JHPm+A42557T8K5>C^h?-PgrzB>cAV~(htrWuTWn*SqDXYax0AkuUmJ%>wIB@$o|!j{zR(Hq$+Yg4uz_kM>|Cv!3vkM9zl)&Ejf@vmv_|xyTcH$dkoNLT0_tL~>XC=ld6Sp!EG*{ux3x9J05kudF#*a)=rzF8GzU(12#U7{+8J7az}#r{d<ti52A%G777-kDsMCv8=db`x?2$NGFQNArEsaGW+xbyn><VOf|A(K}3D3v&d>A)t9G#!<256d}U1`C>bs1t30H<)tQr}+CS`p)w(ZZ@2jX8v!=JW;&Ku5-}fn+&aQ9<DvH%3f4A~#$_bQRJ)`X`FT9t{ipd@h-$wQPV~L9Sk7nG4b&pOr@TRKphp1z&ZANkJGS@2`*nE!-T33y;kyT&1yKPSUctjXNp3c9*mE-U8KdQ~_Y0rz$@uqFxT=H6@O<$$_J)!)feXR*G|H+%W`Nb_XZo`N(6pOT2X^I)N7rB8Y}jxQj(YuMGQ~d3fXxA5AvERi_!CFDq*hSFZh%NK`WBA$JN5hvq94F^vA9zE@waZO>GTS`0SrPFR#mgn<;tA^wB*Hm2krop)0V<G?1`%6GnAry)6@EgX9|=3~H?$?NC?c3lOKYha#|y-fJLFoU9jT}s9sMeoLwAy4l(a+U=PUz7qKn7f0@xHH^-0um-7JsGb8s!So!_iN^_VcS{8knZX(aJ=;Hl6B4Oc^z-u8qq)zM#&%aY6JvUXh(z?*sZ6@P}$%K82)YgfV9e+lo7Y}{NkHQ1rm?(py)dH;HJ&M8a%aeGGP$j(>EYJGBI>gAu%pw1Qq$=!e*KHAVU~KFchaOvUqfH;RHH!sGD{em<&V<z?u_x+RLU^ayBMk-15mKkWV?F{hdHm7$079N9>NVQSI!4%(Ye2k9s@g&NWNoiB=K$teW~lYW~ZAYV|c@W4g6!GMg}f-dDzzkqj3xD~Ue9(weWbnT4_IY{Ilra7=$_2CkY1KYIZ93HvHvE394MOL_t=Wd$k;S)!p7mQ`PJ=g{Z3P#pHF7z=wn1D>J!HCkQOl?>8>>&!YDzk{hu9{RK%E|dzE{uQ??hMa%*GEjQF4Q=O4ctWa6k;$+2*20hp$Ue=U45s2buifs_lA1N3?3%i#)vt+FycDDvbjZvk#95`!>d=HEnX}a>jMm$~1nT7slomm2`xiGY86{H;K4=1BH$XR(lu{7~YdoNka0hqDeM2<aF&2X~+M!@8RgbJ8Gg9(p+B_J->{?AKkG>0!JY?A=3>ar8Q6PwUQ{W`#1vYj77(n|JtVG_S;;cN`C@&k>v)Mq4_WRW0ei1|RD^0h|cfCoA=8I4-I01}a!Uai{h%g0L9%7f+zvK=~pS;l@*s=>`O43{>tM#nHj<afq{-mz=A-d|vUH&WUM+n>>jyx?6vb(k~Nk|^e`)m1J-e^Mo@%E_?Ct!jrupO<Y`9`1$F9v!bDv6V~qKbhOgj^B8Ue(YS*G`_a^;K&12+tgtP&;$6B=R0@hn*g0kjS1?;;2fv=q6|SzePHx@+ou|Y%1o<{t(*`Q+aF-g>G*nF<$eK4*B6B@5BD;tVdzr0;KU3Sw`KVom7KH6WPBAN_RzHCuEEW?y;Q4cwRxnQsSKlzm(cjhE+s<Yzx`7c(^B=$FgxuTT$jnNX1q~+O@=bEP}=pas>XoEGi#EGCH{jQUc_qU{03l(o$WFNe>5w*W7ViOqBTS)F`2&IxDGyF&0ra%c6#|GZhxVZ6l`FjLR`kaIw+-{@V1^hbJR~LQ3TU(kfmlT2)>WSmLJSn~nssB}7+wJ--+CvqdSFWV8Uoo0|^Spu6zW<c;dWA}`9Bk|sust8$oEWr1+*Yf5QFcM|rC*c79xzNE#}0c`^cAOtb*ZXP_1hh>o}&U)aJ_vY2apr9Lka~Pm@-b(F;Qb<`8RWQpMw=#oqX(O%>e;Lnzi@3QFRI3S3ig9fevBt25QnC6BEHc!p7uX$j*TuTy6?=&LJEbb<yvz_JnEVMN3E&D27gsaNeKI(xAOAxH6lXl(Uxe=w`oi7d?EO&|4O&lw7MbZfu^4ba3KM}VUU@8U&lZ{@h!R6w&Ab&4VO+W}h?R&?sDd3Y%3gGisD;FKWN$$wM5~~qv84#L9oEwKe40KIca!@9zo&%%A0^WWv)D*RaHU~v4%8!)%nq>h5T2BjV5#3jfH^IlYX3flbb6gv@9#Dfrobh_YhE$#$^;lJ8qYSNwuI_!Z(Y1asr(a!{(xT}EIx7+RpfvfzON6$ehCqy@{@MRfbah+orB#}b;K~bbe?7!yo_8hes+6~EJH7Mwf*u*m=ax77}-d;*dttVPOZIURKH)H0G#|okMT|5qJ5a`S>TXl=^YrFCVDU5Yyo+<1Hnk^F16Fcecr9Q6OY)&*y~{lO!$>Oj=iS`HMAGg0y{<P@l%!f;z{;~P7%ak!oiRb$LIj1hkGWG$ck8SpIdKO$xnz-iXV&W3yVhiB(MzFW)gQyiMd;mxx36|aw7}t)U_P9`o(fAPR#(hoEj`h_GpH--&?t^BEH8XQC5)vYQ~P7ek9oO_J@(;1YT;1B}z}Y%~3E#@U}Q}?j`zKpT-iLUIoP5#hX*xh2Iw$@eJ;B62;I~i0N&$M3e91&WN6R40*IWz3%pRffVVMIX)BwNfBxIRSYc)iq-erXL@VWa7|E(i9`9va-)*NDMu+3(9fziqtIrXa&o)Xyd5T8@~7q5-vj_QIjNq->k}ud&)_rMdl$J`>6<KAT>IPYy5Dq{-3#diDjaVQvsh;wsCeClJ_r?S8>q$fciiuA)B-zVxfXd*1liBvfeHf{$I94{?gyoW6l3zav_cpSXp+Gp?X)SShidogCsuY1oJMnVdU@LUqlY<&z#Akri7^m%J=<zrYRN}PP3?Te%9Wm`bEZyE8!~|I)2}x78M9FIjS_YXsneBxFZn9$)b+@9BjbmX33w39)P>k;wKzHt_;FPucEkW#u>3%@ygpAOW)IX(TR_?wQ2kLNQPTtWN1w&nEKBaZp!j+hXfD0Ckqqf@YEHwlWkW$iJJi%UmV<bHm!*-r;g$v7SB^TY=B19Ba_{@#fj2FjN2nB$r&`1mX){#iO#IS#25FXBp46YZD3BZ(fP_Oj8zatAJl6pd!5j=sl6+sz&kT1P@Ku4Njw@~4NHUj$>C!_=nj%|PrIBJ!^vM;gzG8{6R5ioe7eN}7a8y3<D_-=Gz_}qh$ET_bH#DXNE%$;<05R?1wNYy#uB92#bk*WI$7wE4yd&*j6@I)vZ;U<`>YUR92F!AMIMw|_R3NW=E<Jx>?r3%Ybf1#&_E|xDzV%^mg)`+%@7msNx_Zhw>$@s}+zw(?|L%k$&+<aknS%v~XO^R-AUk%&MbpoRq+QPpsJ7n~X!q_4L(qm5^wEtsyaGCPPMQ)+PikpTDm3?OKS8-{R%b#6ckHwJybPr-;1!Hp5&U`(e8=QB5GMo04neXMp`QjK7h|@JVb2>D6PVS;*b9u`kiR7XqP&h1cKiu&w9;$c8W5G;O4IZLoQiFoO557sB2f@3oQty=1<b+)T$MlzUu$<jN`k0BjLY?8-fOBW5o2qO#yj#ZiIT9n8IpT^(N5#C!(Lbf!WG|gciT(&oc5AUiK0j>luCp1E5*$2tKzn0pz$RH2H(3YbzL>#deumJqnsfGP(V~;O{)ShXmDLl6*QU%bz~LC?hLpT>0yDBr;*HPPQxOishY>MHkj%<Wo8=X<SUUy8nz9m3XGIBw_(GOqR%hD4?7<*2$?x%U4}t@3TI^f>K)UZ3<dV2zz*LCu-aedzxe&rt_Zt{qlElr+srJNpR1&!?e+Jsb&2|a{q=u&b>sgXtzMkz1R7Y{5Cu=gK-IV^1{Kd;;U|dXWr+`^3CKelnjAjVI|Uh5Td52Fr<<pOi<jDSBBnPnMp};S0~cPITO&$=_Zn%PD`soy_=?$_(d7~`!xHCUF!T_NGk$%NR62+KTd!I<g&a=@0=dT)w@9Q)w03H)93iEu^bh_VVk7Ci6G5=_b$Fs^<cT^IWOjF7pb(6_@F3DvJPj0ua{=G4Z$B4<_VsMkMN=3^-Y(jgbGdH|r;YWQGGqY!i6;utpYuazlPjsAi?^5`(x6|lYgJda%0Uh8-Yp>i_R!ry$Igyw9dNE>Z=B8$3G3k(j5A8p!3vfKpvyL}4BAHWK(^uxXQ7E{7YU5zD{8wLzNhusI6?T(?n_vb_JNnY(VSjnmKY6-d%lte{r`Z}7fnivbsh4}WuCVr8HU%npH?2)3e_2CL@?%L9eFyem>qXlcBRtO=$qT3q#2F$JVk=VLM57;-e2oXD^sJ;?^eO+#JI-F39OCgak7P=(&O<qZ!rNs)qWE==BVu6c-hOsjNbc9{=tk(alBF6D^C7)^dzN?B{)6kLB+~cwW7|++(3iU-1g!(9?k~<&Df2{Ff*U^f7}>sKQ*iKga;^qdOFfk0H#126CLRB;F4P>^~weU`BD)3NdU(pn_zr)0t{Rn16ZKY4jUp~4vX!VV&|#XP({pTQ9cyu4AIcn-hYJeopyBZBD7c~(8ZTihr{z3UdV=PJ(0!xtOVIFCAK|~=*@~JpSjss=H0}oxD$bohPk~zW7a)x{?k%_L>vzuFh76A@KPd5lhD2{At=S8RD}LUv8!+qMZHuD9<9md%NGRD{ITCy1>x!*Yt4UFk6IY^Gm9}kl#x<9tK_S5oub2+D!zkfP(iiIbdF%GBEdFu$T^}n*pNzwb_)$VOAHh?&Lf&H2Ua-=NQ(tR0$-Uji{HLmv%aes>!p34i1I{l4^qn^dGEgL0$dy$7{4gKImv>Zd~tkVqWMvqa`nM~(@)>I%;#{k4h$DloT$rFk4B9?XPm70Hhx%jda9YNgse^{UG4k!dj(tH*+sK7BH5|I2o^;2{konzCkn>{l&p0PHX5G<S&2*%P^KMsY8W8Q==~DV>6Oo0IOpJe))t{%SSH<+>|v<F!Ypkeh?0VKO!Eu-;%%7B!F7Fu?~R@pF)q}1o-zu3K;HOle{lIK<P4018au8;uCKNjewx1o(v=?1@I1)bH6!-y(|}5v`0|Fkz)WoJYG5;)yy?YI?CA%mkangY?xobzP84JaTdGoC>{`G3Z|Q-u>kIVD1_i%B`$jQXnK9&B%JyOK0a%lF3P{2<<s>705W0?;6JjM0kkR$L)N_q&`tJi+F$HA4@*+e7a0AJPy{1#?vcO2a3AL_ytm}n7VyqCtM<;Uc;*I&SSi8FvuAuk*G-^Y4Smnzv#(bC>9IsWUlS3hzOl_@~<u060;@z>7>K_Xvf(UF&qFs<RR5o49ED^$FVBuLPvtZX-X+u0xtz{p*(*^+5^JQM9VCh+qJW_ZWof_&VSoVjY1Xu6)hd{V`hZgwFamyeaGp_23(&&|$X`apVIBn=jw33sDPc1YPvOG&9CTlQ3{K`qOdtOlkW#ar9G>m;*KYXGEA#ge;aw7FKHN+4!+r4u3jec8R?b%<{(UF0ux0TYy3Ir_;iT*_{tl|{Rp-0mr@YbF<c9NlQ=RT35^A)F$L$DtAy>a}WfaxFrm&+nO42K2{FEW373Wpc%IcO0oT?G)2-Do3(iA>-v4vP#mxbBOO9;7x&Hf>0`I2dUWYl-EpN_U;TIBc&jBFPC@!+48XjA-^#4uQ*9gX58$4B5(fQ>r2r;YtADs=@J+<c#R5R9yN<2msw|*!N7mb9QAHbxb*lg6D!u+}CXdnSG09g}Av2X)qx;N8CbzfWx=OP=h2n@#hqTMEJ1h=NH(66+%6*h+LK8-c=0X+Pv_pTB^&;HgYx_Pv=%XZ9Xx6OiIUgDO-kkjXSQV<#Nav8o5@_+4a)kIvR|m`!{=DAb4l2DkM>L0VH`-nRw%kxvs_996ypLTX!{Pj7dziW3{S*8>8{iVoS@v2VsIDepKt~6|#~LE!2Sz87~ovXVSjP8){b?A^Dg#q#tQB_~3YLrzZ&((K#4~A0gWjWJwKY_3k`X;sqO<sLu!>Q^hzt>Z;(m?GW2h7tnivoF4{~rp=CLUYkcuNnmkdnN196La=x$X8*<XtV(Ix3P=|3_1PY^gU>l}Fu7_9U=_nH6gdt5Wm?J!jxDkh4o^VU(irLU%j2o2dwbp3t{e0ZwZVK7(29DLq({l*El~lE$-lV%$AE*0h0AuTJBvhyw!zYHu?zpGR;Wsk)E06sV5vsE)EQy%eIQGzY!43qbz|`2u&$a-HyqI7omK0z%!Ccx`N)RD3vk5{k7L0RqzO&}R>VF8k?vIa+u2kTSXi_Mi;r7KuJT8#tAWn05yRln612CC7FV=k6hosWdS%+u`IBg|p9XOEhsx+p7*F=x7CBE~s>9^H%4oBBG{{6xUCo2h;-@`SBYo`)^zb5q)r|9&I84vqW|sy~-NCYw8F1hBO)W!Wf8hB8i{Y57NHrn=(Kw^{4_oMTMfP@ZY$}UdF#z6v?BoSFsCKwdC=dc82(5>D+dn|D4Z`l@Pfk+-i20U!fg%yvY<4eLSC`3@L$P2acYTp0)Mw;4XfG&cl}DXaU6FkbLj#%U&-OjFgmGu~z<?4*83T0+)$E9BG^m8M4aE|vW!g~(9R4sQkbty*2U=@u+zKaT2Y$dxLIs8}B;f-n-;DUhY~Br0_rZ8U!Zl|NA`%)09@qrXJltT^D8Hski`;B*?qv$UP~4zp5K6cECvj|fQ9-*s6e0x4&~HpXL=?8{;NG<E4-qsss|uV8PKWpJ@U$_ArpN}h5OPY|5M9^Mi>zWk3}4@J=L>bN{rxilp_k#nYfE>oPfyDQP_X0Jlm#2ZL6i*DTUX+B^3Fxp0O<`7(o4ZGE}=OLH;KG(H(=jG3Pt{YB$)Ul8ijM8j5MvGptQYra@j~kvCgP0)oQ8-j}OGsjE_!5-I7Cmfscck@aRrEBX5G`sevY$3<#}q&Jp==Z~(gp`MI!x6wXXo&FBW~n8R+2{I`c<=p`^C%X#M#{CWs83^B8SmE5h(A_0AA!HRlCV30VueFeVY-^3QK-;@KcHjLyWJ5@s`FtK>rQX?4M-~zNjN%b`#o*Q8zIMg>%9HbZ`gT&kmTAg&|({T8h=6fnp6><4(T>D5T{do`>KIak(DbJiFJ%xz))Qw0>-e&%<XJYVVM;B@$b2kntz^pVT?`}^qx6#ylup^1W-F`ZLim$aNJ$IP?IjQ$Sk7VL+=_dqNcC3FQ`y(FZ8W7q>g(Qlq@RK_8Ud_ZffJ`cwGoj(1Ff5P2R-1-0qv@zRgpS`pTZUr>+>buVl*yRrI8|skIfY8%3=~kUAKYoN?9H0|cR&wgIZt#M03f9)|8)Mc>Lguwv-piKp#$_v_nf%!Q`?urNT3Gg8Gd{a)}akC?ecy(tC4(=IND~_?Hg!*5=HKogaS=aC<u=?)=u<FA$XpAa}#ai8H!Vwn*iX*$2;HaS=A{ZGy@#tzs-%-Ih`dEx?S|VD0M~-y;<nZsTr0SV1@KvIS3r#OYb7GTbKC{wh#qfJRtI<$|z_}J^>XdQP+}&JWGRS+fB4><~8wne3si_RY8mHGahDa*QUe(gUPh}H^%x8>izTs%~%YIWhk^?qCicbt-Vu^TdG#BHc<4~i*4eA%hYH@1v~=gCb!sl4uML+UBhFnSepO`e-V~k%rG}MbV;Uz4+LlVIA7bAGQh3VuB!*a;FD!+<5ZK?({(}C^vj>KDgbXIQzLO0oMV`+E1vN(N&vp^7E2N+aE&;$KoSU8HLJ&{4UGvR>KX5H#XzkMvE&N(*8qWlWS$X!R1$;!Jz|DWBh%2_`5m=eTwW&~PcxS`uS`W)eokRW)3!W0k`1?}9RidN`gncz7fBy<JJWS&d!sk#dhv$9Db*SkPs?Y&io>h01_rAK8q0H92(bDE?=J_+-~H^TGbo8zP19^|-K~JLX*@K2Qzhx;WU8&6U{b0Tu0vo<r+c{;e5x?HB40*h?TD=2@!=zn?ya@l&ZYg;M;L}GltzR3YqvH1b(S^Rl#Z&23Fi~pxb=j@CpadfR{t<n65KWAy5z>N(jnZ#Ex<Mz=_PJatp=KRwRW3E@6j@Q1Dt(XG#aL*O&Ix)9sQbLiEX`d#{{i8a>&plsTYL!3XS-u6vthMf$!odZQZ{*tt>nz%Ljz3T*=&|lj7h~gv1a43!Om(SecAzQZ@SYiinD09iGz6di!)Et9*zq3s#*MEsalzcnPNLt?3Shpskl+2KTlbvR#w$OM}MB?dGRY^Yl)9d4zb4!DIIkn=>z)y#FEa2f{x^5T?zxl~rK4tsV77$qsT*LoBiWDWe9H4Y=b)B|v-F(A!;&K_ozha~@D`wr?whA%Jj{r?$a%(K*8+Jb+X+2iv4@th1R5CCf5rAN}L&MZ3&3h0jT&3#@Ch4POPkx3QlY1lGh8@L+`Y0_LuS%k$C=S}z<s2KmS5?jJ`)e^jXAiG7p-GHk%N-@$q0xG-L07oAOBQEUih(V2QCQ*xCGXmg5S2+`96X$mI}S*cV0ybDtB%?YOp+o(bzC{3-zFskFb7x(;x-&u$+pAFwXIq-~7^kpt<0)@G5(wy`dLJg*(WoCWAohnGp-y`|T?_a7ze&>TDY1oR-5z_{DjYwR583aWajVO}c9nCAsQhaZIr-jqZwb<{DEu!%y0KoL6Wjn(=%2p*U=LtAbn0NQ5vntyO7LH(|Hw@WF91=oxv#ReyT38LbjjK&(rePO(shfh3<QA_7zN~snElE5gkz3v}F~ciwaUW#}a9+ul{fuVfnGFQ7DIwyR34@s0^=Gy+o>qe98aQlE-_0%C@XH3$_vp(a&!Zv4Em3^S8WTo>UFGutdIs6cmFT6qS&n*T+VEdbh8lfjeyxi}CJzoQC;SIR{^?pgi2z{k9M9!vwc?5ExBDYt=&?V_3JVvPk<tJPRRKTxnPBFftzAr2d_@Q~le~Hr!^-9%@|;4xrw?L+hI$m7&xlS0FApqZ_Zs(RKxRl{Z<TBZ{Uu00Q)rs{3ep;?m`ZC~)Q9`)y#Gr<MUwFU0g2@Si><%D5r7^7&$MA7kVEmpJGYXp!yVn=CQYndoQIHCXF`yz^Bhqq)M#xqr&+Xw!}s4TWgIBgrpa`0a)IaFrI7wb`i@>1BW8BqClrt&!%{0X3B42ow7;-ylbfb|&~@yS0K_(H{3|~J^}!vs|FnPs{DZ-FCaf2<F2*nnRz9M@7tQHXqoROsl&ruQ0np_@!=~0h-?Oo=%>7COE;NPE)7O_KNA@XIXvmiXB_g`;(2_y^4-SEYkXS8WLM=tmqlb29mTqz+N<r6p?+-z^4FO;YvVXB<idO&52Yaz3EGAIY<<UF@{KMgEHF8n#A`V8ns<v8JK<Nf+ChN^Jd201T#t3RU_)KB{=AXD`5E2#3tl$7`3oCxmuq7D`Q0N_Kh0aKrx;ir{R_V>jn-#yItXK{MdIXR`qf>pgS>Y2MM(5GN_;fl51<l4}AD63o4m)o=y`9mnVrvMVM{io$4BR`ngp~@J<$f@#oSF+^xO1UR-a}iXe0n8080~IG7D+V7ro#guf(2r&KTdqfBbqS5%|!h1034yt-b1UE<!GK2rq|^q7!Db1VmCa44~>EOPoBfyVoy>XKjn~Bli0gn4~5P5V3Ip4u{`l&Uog<PAx4dgqX!DyC@fGv6X@05dZ7yK!z7(cUiPH*nFuR8AuhG5iN+yO5ldP+sL`{e{N2#ycbLPA{x(gh-#WvTIqT7_R!udYRAZHT+NUvUJ_8@usVxApf7b%$|0CU`D%SnqMVynw-Z8krcE{wo3;Awgpo<1P1I0>?tiMYWK&1<WvBs>2nmS-KvI|xl_y59|5sE2OO_Lx%Fa>1Sii;j8N)P3LSJBi4Ko;VwVp99#|2&~42#uZ&k~u!4gs%z@3WBibB|1$ywtkXL#fg=u3<ts;<L<I_iXs3;9xaI(z-Ne+?&q@&x<Z>0GX;3WjjAV`NTle#KQyRs+o4478xL3t9f{kzn0M!zW*T7hdK0cQ>%;`OtQ*=1?*$jkT?}p>=V-&{61ej+9frAmM4h87inGhWnF~&&!93nxo3a%TNj9W|(CoJX(H-K^hsj6tA{f`G53w%V15Y0ohoO3k>mU(z{%0Dt@3;c@I9OyH@0oP#LtXS9Anc8`Zi?9mqQW3uKr+=DWIA7XZwheWYB#C>Y}l>!OqD~Y9}NOZhc0VsgyCh+q?;|wQUL9dCRPB7x?EaQyE)1%W6*>Y*%c3e;qB-{Aw4W}-G-<#@<Y7k1uwJ<h|XtgoxU0Xf~d-BZPw-?Li8!_s`0)xgNRNeApefwqKC}kiaA{5gk;?qFRKw`svxa7ilS`^t=1AvT0;Kkzzo6&$6NgJrYANExx;QH@KIc;9bNY|jwmJlYC(}g6z_8Fmpmg-(}3drppU3R>l-r((;1)Fvm!oZ=mQMBLM77OQ(?baJk0^;kkDzT7s0?gOw$h~xBs*QKG*q&54Eat+?M~qI%6-)%tFlgCK?Sf#7%U?M*f>$Fw?Pch&0AH`9;{1biSx#Q&pr2KQ~+gppr&L-jL)_3Iv?x8?s5Jq(%WF1E-Mr*}RV8ocPq&YSM(g0FG@<jBosLK%9ISQrh7}4|`aqN0QjvU6qba9cEdkm7swSHofo#ikHBTJ3=?)ijZK+jf)n2Ke8&;prC9}N74EgFw7V(9<UqYf@<i3&X>0T7^<HR9v_}JhmsKC{xFs4e>cds+Qn$LyIgzYDbRtZ)chwEbs<z}1&9&ZUD|GhU-ItwrvJ0x**>j@3-t4LK@z{DdWzavSgu#VOA(u@5!uN+!l7VGR72uDlOw&$Mgw^T!`FdmLyvOjI|2jjjeC&;$C>=^ZsER90ie85tbJA279O)lxnD*EFfk<+>*ruqGK^vOST`SDzmx8)DDmM_(6$q1#|crV!{Vy517A})b-sJu?HJ7j!1H@PeT%~kbaP;OA->MT=xO5}V&7}9N)rUv7FyPJ$Z4b{n!%zcaW~sH<){{|)+FFA_yvxts`0Z(@=StcCP;i0p51Bs$a`eVdwk{ue%&Hva!~0>qaO*vdZN?Qti!-n^3qN1ONtI2L@p+^KD0#E6oyLZvxM6MKN^kI!7>%PMEklpK<yS<)ppSHrf8psX)^nak<DwMZrfm;Ln)g<5OF68fNCw0f(DX7*e2M&Z2l!*;&!o7Kt-35<K$B`Yvxi18)(t`gz%*~kngM;9YIo2uXGthdcMabRy4ULg~1`+4%0%pYPaoPY?%ffiAuSsnr)I73I#-HeG1Z^__mk*`j$H=Vw00;R`vVCJt)vbJ~TVm1ixH}Ds`Yp;S|l#ckLx{lHikO*h=C9c=Cj6|Mo)46Ttkcj9;Q|&$*t+aX^#ywT;*ajZ@Vmx)S3~jG#Vqys)fSM7CiIr-LbpaCwv(n1X8Q4rkl+w!+Is=BT8fxb$KHV=xJcJyK@}R|#nE9fi_ust!b=E+RkM`uuOKqoA?k0Syl^$x148Bhsd$zaI;m>bNTGL6m!{F#XvYr^0q&%_gAn9<NHII}4kqu2d8sB>wFE$t*O+A;^8skN`!2n@2sIOX{xjJS?`U_3_WyF+9q}_o^QyV!G#6H-&GK7c2KQ`#0&F7jk2)=aA(A{T{zU*+%8Q9sUEjvY?n%35&5E&^EzNP#a<|zXqlV4!UEEuJra}!WlgNmyOC(Kc*;l8gH0e{s7H6bE{kxf9JPJIV=8`M~nu^e_8@?551DEkug&Cu!IEbL9GJ@tew)Q5w!CR*(1<-BvM%T0`?rnc$EDtAK!0fPBn`}Z^!ErYYlosgIQwn00YZ8z@PGqYX_TluS=OJnx1p${j_ZOr%Ebq9@~5RF0AvGR5Op!q2G>yX6#)Gh)lhrtd;_OpPNcF0`aMj7KT%+iZtsh;}@xkT)xD1Jio(_7-%tNV#3+I>ahw{SP27`ti!FZo54CPjte#15L2I&RnlS7wKZiE2Q@R`0MIm)Y9(j+u%;gJa^j%M>Cyolp}JZF6oq4KUT}QlXm%GBO;MqgBr2-#*+8`|98&DFKa+}yd+&GPDsU|<YS`<y883*oLAV_911!mN73LPx8;EbA9>>;h<$1*h9op?mxWAV7eN>SwqCle&TlNntvZFeGhqWwQ3^MBFMn1((5cNv54SZfeM1-Txg}bu<P)5^24(&aOJ<w=G^MBr9kE*t7lOr+6+O%;f-Y*@KT*Nlw$_KVI#kjF@W5}Yj-u9BZsa>P}<d!C`_MA8diH6J)-=JFRj*K-enc!+gg!VMe8N~=10pa@<3qv5;;qi4Ry%iddJcwDd({$EYVDn1bKH}g|lFOkFqNn@|r0Z#z^<uC9Q#y`I5%=dF^5o{aL1HgY_LLHGk(&^+W#D!bcMGKJaVL#6sSR>9n?+&dkVf?Of)2b!qHAT{C#unb0!*$X?<M72IRKMYw6I+^CG@!UhOHLc$dh;TV)6!$e=x621@4nn5?3+n<{M+Vvs2`#{Cvp5r2~K1qUJ9+S40yT79^D^lT}LC2AIjDqc#%o@j3R=LK)ub&ubL_VQS*N^*CK|9bgjmt)5fD=#GtNY`1K)E~T<veglzT3ka8^2rO3>q#Tj-UEan7usPgX1_qIM_PyX3un*;cgbQN@$QA|wShASBa?w@2V#m5lVI@Jk?>NzP+Di>XH0#(CW`S0DgVBrkp;i5+f)~PK2TQ4m4&=0)QZPh)xuhr68E*zDEsA+(AzsXW(#`zmYgv3mSj2BFDO%bK7MXj26XjfLe~x7}Z>KqCs<J7l<7#3!X9WOL9t1mvAodIp6)Wf@Us2H>aX7Z{;g%>ON|$!1bc^TJ-~@1jh6WD99e}>D$<wM>rNoN?7svgzvA>8T0ffKY@7Y0|4VAnHK~xu`$Jk&=^=$(R6+GhnpD*+fVI=P9jUPysqB*4h&}KQ5YUn=adeji&KM^gpF=iqndAQi0XQ9__725BR@a0i8wm}ecW-A7=$C~+&BhV-4tiRe*rRDaZ+Tw?7?4=~L?G4?GB;MS33rfqShHs;Jw7?do!Z%N$DU*bwl<#!C_vr0WD40Xu&ygsP>1Ci-a0A-_!=i96f%Oo(EY0yd8pBR8M(<(QVh`Y=$mA<4V96PSkfy5y9`;pG%r%-aQ(GcdrVz_ED~UN(=PSPq4r}{-Sl12`gU|K?QT=0U=U3Rt6FOg1SmBYgqX90X%HQJGvbi4^&9vr-!w<*Y9eXky&9x3NqKnzW)0Hsb?J2Q0evKCqe7%XTKwSZD*bg-yan1e9UtD`z2U6)oiIB<C+$aY|I%Cdr5YpIaS~Rjbo&LNOu4T5$u`LBfpu_DuEup$ZoLWFzNITvl#w`6q=%9)Nm2b14On+t7{Sg4krXM==u9uL=P)mA;(;e%bB4pze!&5Dckp}y&Q&MU~eN{ZLmMxY|jWLs5ahuVxTe8?3Bv)RkXtdtE7ZZyIPP2rxFM%}XP&Ix8RZwxw6$TPzCN^mB6w`$2v@H9?7x>j5_t_cyD4BJkr=^v|C^3gb6)%ai!OD}8K~D2?lP+V@QpzkLzpVV4scPbW0CCL%<qd}mceqWU_1%Gkl)3#}dCcy6;_abkf*hGKvBB%D>n1c0*FLOJ)hZ)QGk5mZ;A=$R{C$J_Ed=nso^K32^4v=WOfP=ju#tqke@MqhWay|DAqJ97{}vRt^y6Y6v&GpR9G?}2B+~HuMT1e?;`0?G&*wl*VnG~6osb1&z<Q;tU>IK8u^q!RauumA2BbFrHZTJ<*mR15q@bW$Ex~>TA(cv4s>sQrt=}U7D%~ao7tqWT&}uikP+ZB|4Zy@i3^1vS{--#nX`P`lhHC^CaG<u@g{S>{Durl*)(|0rXwK#%Zn=&ExbmM4d9$-k*JwQ3s%W)1TYZ}HJpK9=T;e+Jxl_-<s=meAEPdm}00l#lBX<hGby;AVsNEB#K6ii_Nx_?gR*Nmyx639sTvjqf9OUH&<OoBhSjB)`VZyy&*KiX`#b%w`D%*ZB$d7HniOs->sL-tqav$ne{>p14=4q)NH<hD`Zhy-VEU3|R{()a`Usf)?$F}R~@xeYneXr=JQ?->wCGdWq_JXzDY3{Y0+%~IIxn}25d&>zAlljJ9#f}()okbf<oTQaM|CdGjcKL<_Hu~=ZniU186&X202a%ruqmbYSn6fPYsHl$R@vucVo>%#75^#ohpM^3v+^o63XE+V<6D#6&OT?52T<`s^gi~H$0hUsgRC@dz@Q_gX_%$P;KJd~iypdH)DW_QoW{>VJFhJO&X@>V8iob4<W#a$~?D||y@=x>2N3nDzYUXHYvzTE&Wsm&S-PPQI^nM*SMP@&rCAiG#a$l32xo?vZ6I_Rt0}x@QZvYDKXm!9B?unt8F8)P0$4=3oesC>J_+R&6moR!JToNSzP_*6BUVJlvK`seN{+(VU$G6G8@qz8zc$f9M8hO8)Uwqp@A*FxHoZsut@!!2^cW4P<Qv5z7RR@^zr0pPi&Jm&G+k#TNTC==e;T6h|{|(7GHc>OkzdSLaam$%#4Sxw`jp#+zT0!O)!kOqh@I4rNtcvD#R9W&KOSwU9*0qDKV|k4`QDIF9hIYo$MfQYIgu#PWN<90ycs@i#)BD%itis+^>Xfg83&n$w1kDV@???+E+@$Mlc;!5Uv6#m#hDSt{iXRga`eJXG1NQYCJUoqrEc2z{0=X7k1|uR#(7Kx?@L)JxP6Z9_eF3)5;NrnJc7)p4%Q}mFMH|A{5FFlL%Zv<9+^7Pjpz&Qg;bq(-`%bNgLWya9eZt&W36h9!+Nlk;jU!06A4)8;sV{DPNpkTv+TsP?s!m78VU{$bSgIQ_#@(x7*U+qBd@5G-J6YIyxE#0geY*XuT7kaN`mhU)3FWK~tL&0gp8>nB-og0};(HlWCmmBT9f!pK;-{d_)=C&4zs@Jw81BCbE>){U;Od36`V&F7T*;2)s%+SZgtJHNK+sgO&~Gx(K;%#d<+22+*Eduz+v+Y~mX0PN?%vEX*7(-#mZgk&Nwl$lK1jb^7Q*@x))|!a^o>}3C0#+e%^StXO>FPI#7j+H@`GZy<&j^iQKSlT)n;X~C(w~|gLm!x0jch$UsZ|xu@V#tc`mCE5LW|!#`g&QubB_4J`&T<n?~0z{^C*{C=TQbdFFK02h1kXI7Mx7PHqKRpl@=Y-l<5MQSeIz9lI$MZIYQK+ZA>s$bodK`{K0c@={5TlaJGUFa|dD)JR(fPcKU*MI_^Cgag<EbRz(O;#5pq6&b18efd36SEq==0z4tlcDzY_h>7M+@PJj2Y@|+EUdHnMBjs!BgdB?m%X30k@M0Dy!CMi@dSBISh|85NNWu7mOms4LCn_WzS#qa_OSq1w-`$j<rL2;e%igov1jc1+lK&)>bZ@~8Fa;~_e&h|WCCEUP7}jWx`&t!VOd-{_xH=3w=T{U_XX<E^Zd^`vtS#SDWoOqVmIKFJLv@S7Y_Afh?X1N!K9xAqkhZ~E5-CD-9>ojt1ZaSU(bQP(fncL{?W{kRL3MkpFpbk*mpZb?!VjW9@rrDC)0^3g3E8huzqZ0hTr~5Nf|uzYkZlP0aATjD{xz5Fb8kIY0@Qli=co!1d2n2^PW94VG6ZAGaDg?+ztMTmBe8B<sgR*jf~-bJWwFZj@|LFCBu9qQ?BjLN_6A^z)tCLVUnN&C$4}5ovvdd2n~!;Lp4>XQ>o&|@VZIb;>Y*tkXgTdzFanTN^rAOyW3>}kF(smd31VM*wTV98o-0s$$h~v`Y~73Wmq9{YcJlH=yEWhUR8Ac5)`Fd4^B(s>8ax%TF)}&etTm8h-@$ulq8^M5ey&pjH;(moGr%}3-veEC>X1b47@p&Qha5pJUyqrvvjmm<$*DIeD%4$h^OC$dW4E~PjAn$y0F)5fC2)+((36?E?1$j&M)R!?82(=PsL>@L+z8yO^$7;oxjvB%rSYUq>Ep1OC#{F81wEJ<`9Q-OGZ8$NO=zK@2UsgD3o^+v+%Bm#|9AIl04wZ>iHfs@6l+4yHoyjtgGCZO_y{b<Qry%C=o9yWlkp=IxLHTsm`a+0hSRk0=$4R8AREX82e@Kzf21vAOroQldqhkMHvW|vLz49j{sFN~lH-3q1ys}a8kw;j_5%;)$pY2{H6EPf&aEdf8xd6<$GKVs9ZOZsRFiotD3{rWH*~0!F%<I+8Cav#eb>$9rZmQrJWiRBv_UixlDACHXf|H3co%bbic5`cZWZ(!(<!2{AdQ8BJh?<xAc*puN9?v0beC*Yjav*sXdcvJ0NW;|f@r@?*mJrkY%h|fU(JSMmS$+7e8r|h2;B@4Lwu{Cd%YYMJfP65tdLy$Ml3mrOM?RWdr*LeljQ@RCl8pY?$0MWGoMwy5M5)ERfS<CO*M-m+(O^J&e}v+Lnt+VoeW}gL%Q5F3_EyzyjO#m;GRDrtD=WBLYv=0#0XEIO4~A`07eLSlqh!`<~M(mDQsau-U0{>X#jOXSs}xoJl~c_|D_~4%Q43qXTcX>;`T*YsA4TmHU|M-5KGzN6Sj<1^+V~*V<gDB3!Pw0^8Pa}=K&K!57ZQ>D!y8M$<^CP2V*eDW7syO>0=zf5>!qEl<zjWuw`;QS=3#Gr8DfcJJTw;HQIVwn*u*+?yG~DpdnLwF~;XMK3@I@e*HdTQs6gx4m(gNi>{&uHLb0El)ui(eN+n6qLE}CJRLCoI%owE&@HgHxYskO-VjJCn`}C{ye8G*G~-x-xg?b(KkXVyE-viyQCp9uxd{f;gzw+mET|z|I~{eXXgkOcz}zrZa)~D_IwDBWIXS;?dj4+*$(lE1Y=RLYlh9-7TD7uN`8lqMhjDRRdde1l3L*OryG+nW=?L|3oi&v+u_;-sXPd@jqzCO3q|raW*$Mh<RTP3jK61o%L?9sy41=P|mj9%vZS+y`5&0TgdUgJK<Wc~}_cwMg;vKR4GUh-v9g@Hkf%T%Lt**WYyujaIiS)xHn<hgZk&-oM(HC2-T%{H_A``2B$GZI@PtF*8epUK|WFmR_ZM8N}oytOx)uA%znh4!xYYXpJ3+WUiMSKjPxcnb!sy3eO^HERc)`-w$SD+{G$Z1W#_Eh8QOZQ%k>?s#>v=CNUNr`!}lt0z_bE$#Tk39cU6GSW_N|bw}n<h2uLl}{jEEQ}<k&Z=<F+5-D@SOtMYWu`7sNK{GPQliKjlzuj+0MR7`(h%Lr<KjJT`)^EtfUSSD_?~w#zRr@E1|s<5}x)334`5J54{e>@)Ox*E)>)#p(a|Y0Af2Kh5QP-Wj#Szj{DF$9~%He9){8l=1?&2|DnJF>cN&mb|-^0>b7qJjD$E3BHrRU=0+it-xWN8z0W$#)VQ0t;b5xSqAWN>nS!+k(5fs@YWb|@2x3fHSf7T*#e@5t<&+9>KsU%8`b%p$En)kgi_%TB&SPs92IOx3r_QK0wX<i<r3^OCha6%-R7xjb2^2=*c1EGp0Bf3(`a{N9Sd^)Wh5`EedJqL#g%_<}5HU;a1$oMZWsMg)Qu=T9v^#F5vaTCAB6D3*g?55M=GJyWR_0Jc^fe1qF@>C$mQD(%#l&}+aVU#!8PB;#7uB#aD!H}@utaik3`8@VCxapYKATP*oEls(>>5nbw^U-T=*uI4aOTS}ilT&iDko7g**?dCWE@cht2DM_t9c{B*n$^Kg2zmx`&ty!VR=hj49bC6#Ez$rR3^xwd+^cL=2qYqgTh3ZMHb=BzHnUjUoNN^VyAuD#n;FNB>AHqW)oPyZyaXRyn-!B^V-7<=9m+1mXp-V>^7}JqCd$v8uO}FpG>qVhQ1%9%R3<u((4$(V}e2(dvcE2QZ-s-4<+BID1m<Ps;G{+u!%3$mZ?j8m8Ox$aNg*JZv^2PVRR3b?6KS9Q>fIOj#N>Fl!&_wd<68_Vv5Jf>>LI+hunJM9yeIJ`m)T1Wo5b){Br`whC6*|M3)G9e-Z3bGD4v-M>ftb82IHF3gsq2=sct?T7dQA8DBZN1OGlTQXXVa(JO)v%DBxz)1Kth$Hot7z^G_iO8e<M<Iicc25Pn;CGK0K&0N5R+nsUJW4Rv{=A09u@$`}?W+b@E8$ft%$dVr3_3JIeN(yBs8vAoMvXMXEF23dDdamN_G5#t+nng@5txZ=GUTvoamTDDWf}Zz{ks&m^p-`J<8a|*yywy^R5Xr+<aLB<MM1cu})-;t$oPr*UWig(HwalbOA^Mr-j!n6R@_uT)FZ8L+d-mJXFvM59yl<CIG#huRgx_=CKKgB{BTnQDCAdYpjg=i-&t=`qXWr*GE_{Mi4%%bg*>WMXUHVz6^+N^EP7_Blep~qTz&{eM4=iH97U1iELKc6HSw~IsJs+R6M7`t((Ay|Dvg#;1^O}D$W@g&1o&Bn7T+<6BmrO^kw#)y(VtY3$)`yBvJ~j&O;D!yI#~lDSKV!Uvioz_6LxEX!9$~8oO8%&y;taBM8t34*k#L6SQ-=Bp#0#8mv*TY-DZK7_QZM5%p|IpcqH12x&u~#y8roc_+?B2Se3KAjnw)WTjo>{vE8HH0Gr4-VD`&#E$V@^`a2Gr|0Dhu9(AsJ^V6v_<L?j15u!`XVE%+CO8qigGDuxYH-=n?+_)!@I8x%w79UnAJ(nM$!2$)e%_Pz|!5l?Q=n0&sI8y|>J`WGq)FT{!6eTVinY2F-T2R>v=sRVQJBSh<KdvXmXLyWUx*sERZT8Z3+L1x=6<qCbFUv>Ksknv_b^gYI9JsGK$vYU5~;r;K23+uYi>!Je~%sin=rXekeW@$|cWe{=q4+h2n7J;;OuE^>3plvNQ3)MCqyGo?z3#X@xWgQ#ixLZJ5&#IX(k3i0DlJgpx&wACnK$%O!KNi8HYKCz`0j^5HsMbVFz7`d1;iUkE&k7Px<LqSzQF*kdtV}oK0S5=_I0wdTMIyJ5H+X6%DhoqF1pG>jxeP$72AiKIq+crM#w<E6sYcxAxv8vLJh(?>m^binSp^9Req>@tUwl8VrT`kyR}>qeq~IDV+DnDozk?;L;6ow->MBW;@Vw(ylKxtw5S*yu8;&5b(%)DvbHH4-!2Y1p2|dcK+4Cjuk~o0lD>oEtnEYz-%D@Q92)eUdKdTu`kE9%%h$c2nSMP&yYA!<832)4STWzwDjdGF!0go&?U?A_{;Hw|kh@b1vj>49~EJUG6<jnrdbmY!HQ{=~g{a>Q&VQSKOl1iX!&t3eUK!wv4f*>I4u`z7g4@aKYds{XRK?~Nb-p7K+kF6!j-mMBw(nD_eJq>$e38(iE^{KuZc&Ys$Y1O#5zyLMUU--Gjl8G!j4!LbvOo*b0*D-2Q)Uc|m=Fto6S+1yLbbTMI!)$qLsiXJ|O8&@*rm|*dnw|V+;+qx@&|N7O*!BAScn)B}3gfg&FkTZiH;GA5;F1dnn{@D4ZI3-u`QSqt@)Q$3L$2bYj^FX}fQ$SbZ*^3c8iPTiiS22lR<RP<nKc=N^3sW;W+O+~OT#6{*XKy2Y&gP6I53!)&=SQter2u6gLe68Mn5}K5i4e)tiaNRkaByy6fkj8Htra~SdeeVQHI`fyVv%rkPue#rYwP(o8}=Fkm8Z<pe_-XHO`C{Q_}oQ9r{@bdK=<wn#=#!7q{n%EB0*#iRLI>g+J;TEw832`@*w2OI8jf7*ntNwn4MopA$nwSg4lre`GM0aF1ac&iOpP9+I*IZ6Rojv}%A^Uz7l2z2Gbh$|C+O^X`uK`2gaqY;x=pLqV%6!Nv*)3Kt$_Z5r_rfBS59$Ko35iZ+msUW<3^U;ray4IDF4S*z{>y-Of(T@FtQ1m3Dr$Ym=ZS`Pb_;)0{3Cg^_xrr`gkbPr>ff|h7N06OGxIC*svTVhp+axk3~&`GeP*n{dceDj&g!RZYQ7IR9*EkK#Go{G0bk?`mhPn8nwc~h&m{Ia1lglkWrT=8d;--k)hr*pWp@j#D+)7+I?s3|AH9wm2Kb<4-?xSdYzP~a0ifMXyr^n1Nj`oJzu7b^45=~>-_fD|1<DLt96IX1<Cwi-C+d~%gPJ1qO$oq$ICgg(~De#Ra#1q3O906ClIH=Vk0-zSKte+9F(7{+p$Q<20?{fv(+PWs#!P_&wtP!#oeNmwwoh_sK3aoq{)t(|Ram%RiZi0E=oET6a@r%)h*ugMF9q4|FmRtvim)XR}7xfJ^C?~YgF4FEtbiui)`f-&`P19cZ#Vy+C%%GXv2E*!`_yu5`EN&*DZUgD-5u-WPCR}JWvRvcJ$K@^t;Cu5QK`jpqdeG*v5rHwszM?k4&#2QFStT3!z>g5I-7XYH=p$d?D*46OX;bzU)wiFcfZOi|%UT9<jX3rrJRH(wwz6$9VN^Y7&Y?L7KIIazYeR^e*MM|B9_A&$URFZqH-@+;%>l<Er&p6>yeC06Pw^DP(FNuK8KWg`y4T5+JiyY@YsY%D)wts;Vc(k3>FhL@wWJc@_#9%E(ZdOsiC0h>2=sROL+`H1LDFlz(T}*`01!UfI7Dkp7Aca-8s*H(U7RQ0LrYgt2h>6*qj9g=c-%{ak-*7xw)d#+sZp7wX-FSInQ`?Wc0-ubNgMIJ^YKvc_AsWzVM0X_6xCd>wi1$yVvwu~V>|Ux`(Q(RhfmI?(j){t7M&A+q7=#Qgz2TobP<jsNN=K_*_Uvlr*>wfhq*0R%GwJgE!>G~~z(uHX6U*<SrA8%FdCoP+H{RvLD#`eRI%Y^Z`+o;*o2aB2imkwrjr44YDJGVx4YU3)T$=<|5@gAsT-d(-R_p{bXPO_2{X=P(ESCx17TkuZ%B;CT{RTZ_Y%noE5=og=W=XCNWOB6O82ub<VFrE)ge%{yHLD~~;M&Mcy&+x0U1hR{_Q;13$&uE-TaA068N!?1uxf-SUw2iM=BAc8^BC!>c(-aXxsnzqo9k*Jbd`;3;5fJe$|rU?@QkC)#IHd6VBL*94K4j_fKXc7S#ErBEQ2bkR`tz*2H(#CFxC{d*aB!=e<?XhtVvpV;2Hw3%?9h51fD9LQnt*5Xa#w}phVRGgoMU`BH+d_@qrTg{K!|J44knuaLdxAc<BW8{I4Bzg`jW5P21<``oHjbPy`z3GIF9il`wg8ZlHYYTvskPa5Di8;-T*r>G_Wa?-pkr*d@T1@ck;dS(h+?hVXO=$-&RjB|z#!fYUnEAU5D~i~4@h9y|e;#>=j-^@s{K*CE<uZ%WjWH)TRrHB%jxfo@bgFfiw`?+gnKbYjyyXjvU+-Kx&xDJ{zK#R3Yi(E$#*as(B8BDT2~69#Ic|FR`-XJ47*?D2PFC6!Q)%WqA=up&%ISajjb_wW3t(Me8ViPY|47R(2GMEFjpG;IY1cq&zNr$&Ai&G)vJwE1N_A4bmg8D*}$k#RH$cC4qSHUp}JBEKx!aY!4}ijk8_I<1Akflid_HjoW9j08YfG8916fI?m(#AyP0Ty0<d1Sm;Fk0;wa=#`v&NA!KNnxO(eegOcXaureJE$ed}iu~QnaS?GuR*U((BfDOUXfs<mVx(m9(;bt&;Cua$`~^f^{cF%dP=vCr3zEO{jHXvg7jt}YTx;SKkPgfm#QjZJ3cDe?jpRg_n8bAvu)Nhgc60n$2`ic1SY+jfU&_bL;&cwS7rz(M0CeI%4k9lPManz?IgxOJCZk~T;Bp2QIW<?-(&gy-`f3SU#_s?|bF0`^7K7_lv%XIbHZ5ev??(n{C>Yb`J+P^X!W{|w9%6)_oO4acR_dfAN~=+)W;U+E$SR6u>TlA4!3Bi`oVw8t{<My9tL|ii>LTvX$$%OGB`D({_j&Wr34kH+X14zNNESkYNS*o03eq|x^#Qi#@TawX!an4a2I%ycVu+!wRvMx<zX&pr+Txm|wcWIxrbUa0QHM~?#g;58?#LuA#pgn-Cs~I46a?s(FhI|TEo1e!flaaN=&h!@*!RJ%w1qkUro?m(DAVL-K3%y=EIfsh^Z53=U%0530biu>hFi`VO-g>!k+Y4wVe;AG<AdtEQrS_?ySDuXfuf7v?kxb>q(zQl9U~~jqcr+NzjwDb{4|3xX(-wyNvN$?TC-Y;1X)2HPSNfq^DI$2ejeeRNe6H$&5sVHuAL?}LRq8f40MDw)`WckRQ#~XktLVw%?oh&nr_&-3LLwh3CdM;;EwhAFs-ls&LwZAcYkKI8CIjabVH~ui3&0|gf$tvg_vL++B9Jj=0n;3{;g*95!WMG%^{q_-G^N&0|1DG=uzom+4#l<t{MB59WLF$j-i=lCl!uC1><xnOk;p<mY3~cDNqDWNh11zN3mMcM|vPRa7=M4F<}e4jmZo^prwR34ua_5v>6%+kml1OM7rahGCpfMFMeR*?9raByPh(!i*}451{2H;#>eVcn3s=fi7F2r4ad^34Q1&oEU4J!@*+b~JshQkvqZ%k8p1uaA4+YhoEJw(`UYQnOXg!J?!<mbdha=M33w1~I9v*bAeK$arQ#Ur`J(^jT)8-rho&ffO2Ny%9_?WL*N$u07`PV6m-`VP!p#E+VGD*DEt~uR#dXo7?4o(5naAq)M`%?|bF^w^`CQtNLt&G_qOR_~_@3w%%4D1L62F%k;p0d|SZH|cu*kBoJ2RW7@XI5<n%h?jY8SW^@1u4i7mu8nV1#!J2#(RAuzGn!pghJ6u|bKrb$dh!o^V508RqYCPUok%z}lo#qL1$%)ul})1g;#4+N3;gqf#_Y=dEQEA@V|8TO3{v4q|*Xa<g&@+d00FPeN<&_8PCBE?x|%>O;}Y8*%X%ixHuQxk_b0-;oE3La;rXiMlGWIRlQKlfBV`=aJ$}5;(q++s?MguZmXnJ<qS@@dJLI(j4yiU+C0TykECY5`r)&p^<(Li2;}?Vs-5p;(*O=G@akuf+%mp&nvO#<f}9sTL2oVc)PUAHH)}a4(ns03STB965hhU*_Lyv_9(u9X%kV=50HESDA}C-r_HAR*F_mUieXRm35epdKS7(2qPe)0?uZXJ_)oq)nmQxCvcSgN%BwX3T;eKtwDm47-Cbk!W_Rgp+8tT#eZr?+;Y<fRQ&}=0!Ui6Xf(t)8K30(>#Zg#;5vr1ItS{IB>fY?=@%m+A`%r879)TdUk34~Bm6A(i7D~6j+e-s%=+Udw#D}ptK-nc@32;L=8M4gq17PPtca-rwH&aIZEuvpQHlkQV7%^2)+!~?Kd@^LlAV(+`cahKJSOH$9a2bm>Q3)Gllo`)r0Kaz)g7f-ubXVx|EXfc>ImRa$Jgj99aQ^&0&D3p8z8S__uT%z2fbw%)`h+Hdq<ffg;I|Eeb_qlVNn1sl%?1CoX?V<<jtgR5hQ{MfgG(pnp1y^H!m=-_`3yeBWwavYG9#r;&@nq1#S$QN`)W_y$ZL$SXhpWmfroJHs`NUaPf~+ia#H%r+AEYdP_>0(yyf590sPu&rSvdy3>S~C>Wuh)VY<Ab>{qw%vL^O_6#xcAkrJW#Ou#p_EpVk9%Ag`8SKROqD$f&1jb}$AjZ-@oRTM5arZ8{{JO#&!GU^pBu!A^7vUWN=lSWvg=vUqjhT>YR4iE@t)}`8!i$PBSRQKXuqXd4+*HPiN$jkVQnCsHd_B2p1X(L>hlm3HE(~xm!{zb*Cw@VsO58DibLi8DM7%bL-f!Mxt{|7m-=sVnXa+b^O!e&~|EBz9Li2nsv3;2RuGL~0*(uoA7*BOtH1+#|tGW|JsPpjA&pF76L+0pwQE^c-h+F;0#>xvY(EqGTkRT{-<ih1CN2^pz@!9{)GWN;sZ<d%;>@|FQk#N^nGZCMjMtL-~i?4Wtxe*@1%!vGxh@_a@Di1Ggj?d^=k&8V*$aA(PdXlHmUL5|<cfVN?s*z(u4QLbu%+gA3qQdVzKj&GJ#<5qQ1RVsB|N5K#^*BD_m$>ZB~onbB6C=hp0i!gGO+j?wzd|)sWe@bb(u8|onuPG4Wx76s3<c;w)XTwlb-;KIyiW&Ta?^Cf5%W@O#AN42$$fLkDA#W+4Aq9f$m-A7JD19Ger*ou-3fnj|wtue8hU~D!ff7T2Gfcu;-n~a*VA^@KXLQLoXEDSg=B*CjPwSN^hA10k57@Wr1wt<M<9&Tc4JPBD^nUd*a|5y24xpKNd@ms=x(6y6ykkNL132>LcoG<(`xF2C^3#RnrhML+3N#SKcYr?18wSSk)`}tsbO{K@A75})KR)b6^3S(%hx~(bWRrp)CqNxnBJ4~NZPS<g?@qU*LU2Ld6fph?)q{Zz5n-+@>YqxgOSc(xIq2c7Yws8!K>1yFk1p&&B6AnndfVpR<ypzx;<b>(8jLgPYTi}@ggx-q;m#O4dUm+Kvb%CbZ^Xpq4Y`vjGh9-CiVrbZFjFT_K5lV99-{^9X|g)-dj93%t@C7U3R(|zTy_*R@!rm+MK+8_bN35s^iI<d;FA_|;|=W}L+}Z+xtej?V(cSnKkl*({L*5bQ6dpfA2htao^#C&QkcGpzbyKv&lOy+P=bUA{b6ByF~ddpeCEMkzcb!zHkg@>&L%RrKQ$Cwbuw;}XNL1xOWw}ta7=ps*5=;4I*}mh1y<z1Sd7bTzVwV}x7un@4V%QdVvVuR<D}D0wEZ_+5Vqa>X7#?z>-Njl<#!kl%K>NcZe0hc=GZ3HMq<77_4S9Nl$d4DpXsL&QFsL6uEha!4AB5s#stq3Oymi265DND!a;lRK(~YD!d&-Q?8Q$ZoXQTC37)bIiGsE2?B--+MaV1Vg6(x0coOsLX>sys8rAv0eC+?2fvT}V7^tq{-C{eFf^?V7-Z4y_btUt=C=ci>%7H)dWN>VKQGzr=xDG_5t^<ky&%U)Llh&Uq+>erM!=o{xdqP)~{6@?akbz=I#4kGJ_vnsrdmNaFlmGM;u!{$s2Ba!iQd;5zVXq*Q0CbK->@_J|>D;XOl5w8pWQ(si<v6iKWCN^B4|Pt<jjOiE<kyfGG}}?vwV8>RX58i8H%x}y=CDLBSGhyE#*h60Pwe_szj%dEUOifd`6<A<B9o}kP1R3CuT<q%YmoZ-e|M#?z=^Q96E#ieD?crka@@6?;LQ=cm$muo+G#)1_+L6wfp)H+qW1y5;vM5uX^;hc2#q7QTP6lQ(0&;2Uf0@M6}@7#EQPop!b=is1*UKk((@(is~|WXRpE(|AD9?V@NSl!>=>h7JB1%O2z3Rn?8-&wUGbM^gLba7n6VF4Y^(m6h5|3smr4uvecE+|E|C4on|UlTI>qd&{0^gk8l+!wC&Q*Mv%-%XUm^kuH1A;nZlxKX{6+gvN*kx)!oxzOnXax9A=Ha6GswEYs(_;zy0V&q$P|ubt4m-$F0R|`pRga`*mjMSY6MEr5a|C>-0Vj~rCB;&_r)u9ZakxVGM01tH0?fwzTR$%!Pjs781|kAl{7GA=v5%d&&Fgtw<=HjSZCR$2d%Bx0E*cFkR(Bndj4$3TouyW@hiTHtzs0@KJjh)g7An8JNGk-x}&~sGG(*jm!cm-v1Q+%j{)bZM}wFHM_CrEf)!4JGd1jI3U&+}&k0Jf{W+qgDwU$ZMIU)c693pAV_bCmC;QU&!@d8V-$v)bImlaKs^>Y1o*z(oDmSijmUN;1)YixU7*8?5CbwVosTfr+*FhW5QZaUYB^jon^P^E4bjfnX@gqy;Kp|f3O#Z{8`h!C@ii;rNpI7+=C+My^1&DN7wy1F!T}{@~Tf3;EW0ocFgF+_AS$t&(bTUZ+vTnbq#M=ts`|_!)IVy^y%L<_L01XR7DY0a3vI!fmhg#C9L<#ZTuud7|4^W<WV+o1*!jde}KG=20xZYnlkC*OIEX39jqeGzHYV*wu0k&zw5ZbOz$)jGOz*wkl;sB38K3y<~31_BOA5^CVt&QN=P`C{SgwC&QWf=SeQL%syDw?8~4m0!`R-c!!eMDam<RHZN)iIUjSmr0KyjEGuwN0gC<tkD(X~(<y_Og`)?h>i4z~pMKRS)U=GM05)tyI7lm3@|2C=Hz%V$g(bStNi6J|Wov;O#k@9DfCN;i#IO?qOGT01p`eN?jM5h(cWtvoyf~0Z{gXaf`VqSPvXWD@seH;}$O2XVG7FSTy{o$dpAFqffG5H#6Xdw+*CzMC;(iJ=Tk0aVDIwY1E)U410?QNkvl{p=&30`kKxtLpKH|#1gu7h$?23zu_(1Pf8vz->2W)aMfPoTsbOWV;gq>#I6~`qc$f59g&;|-HS7y65erRO%=lBhlbU+)B#XTZ8)5fujIE^`{CQd7x=amlP)v2`yYDPR^L;JUMVloo1ZTdz|r(}ZGq~HC707lvi(;`$ZCkVzk2f#R#~GU&uV0fhi~`oEV|@XOb53<nUB-az?4(z<F$u7n{Tkk5gMff&Tum2KTyU(g%F<~h2n%_jb=g9_+co~MUk7QB;4bHweF&H+bgAlk43G~_VzZ#v`Ct*8MWYiFq5$84(5KxSd0x)`i5-wMmac^M->YsFy!@yh!<`i8Z`+#m0JP2Jd$fdXu^UL2}5XFM(?VXm?xT?EpdTZa})wpD#ZF13(W5qNUlQ31e6%S*No|SnmVKlX5?pp_ZGm#LLeq5vl_cGVnqZh%E_@{YSf_H3G+t(bS7m#S}R~T%)XaC#Npzt*~F&8#y+Hb!DG10G=N<W(nJJ%#qb2Nx*om#0JR4V7enEiHE?^MPvl&8NQ<I$Aeo8)itR6lrZgcd)Kwg&bL7G*V7agvv=9EfdOR)@)xH+Oj0_L)#lSxl;4Qy02}%z@z;K^vs)E{OJylInFYrO&_Co)%0)@krkT~1dVxu^A2!$8sB~rJ+u#X4|Bem0n*HI)F)qaru-Q#mvvtcdNd~y7}$inF#)z1ZAaIlk;NpxN_e2u-ULA@-JG-<}%k&pyF96+58_iN%utDSSQXGrf+`&a`qB0x}36(TfeZeD-{SVw{TLF|Jdmt~I<Dai4OmWmJFopZ=FzAW@8T1hVjgm0~=FB}^^%6QHKMY3ua^u5j}j<a`syN;&FjJinWI_TpP;6g-Qv$+428@y2aX%U}qn-3m%I1M(flBgBJU!R|%h<x>|x6+!sU>PR@(Oby|%K!e@K0B74#<I|*L8TIio%f3QY}692xqyHt!k!moA2l17@M`ObR=q1ZT6HyMP^$EdGUt$+r=B<nA+sUJ;w`?*?i8v-8#oWsVT%;kFgZYLnwyG|)yQI#-y0+uM=O|H0SoEwo3%`uqe<ykC0n))LCH|dj25_mg-*=5apL-&MnPP-&9sdmf1tSJl~#$GoVZKj4f!;S=bI4<zquXY#7?!W0~C9z#FiPZvHyi(D;agQoc3bT*=qqd1GaO30+Qi%!F0ay2&+XwR72`SK%GvRD>D*3ol3PRriZM4L}L-Ai>X@yA!Om_fY}%oaAPtZSot^Si&*Qso^;R#02PaK=kqN8jM_N6roilaN^<Hjc-7?g@r?;zO;UCw;f&vr!fIhvP-(t3TXZleAuHKVu1#LG(SFjzv8f*W4nhGMw~Bl`Q^L_qmYf->xYf&`DhrBTF(IvKA<aYQq~x@mLmM{6Dnjg?`TV*Yg%GJ%z)=;h>Loiy3_z*%!_55^FX;)#Z#n67M)kR5F`6(fim@E*?SCWmOv@62V3Z)tNd~#56wUnmBeoten*#%q85c;r>J)wPm!bW|nr$kO2nMuQr;~3VVJVM8st>5(optIO$dcE~GlJzln)#Vh$d3V%OIaF@H23gQP~AI~ya~_+bXQqXjNo1r^H$(>gsPb7612ShWIYy`HWtT02s!zgNR3m0kFYa_&n(g}f@silzZN0~1yR0r$(GV}T$?KIUKu02c6519e1YgOh8-y|{-Ls6gEJd_!G~^HF5>#13$N2_WSYK(u$iA0s#Sc#Ug#Q&<$DZ;Xvk46b5rxh&)#?$;JO!}fhU^7wLk)7R-1{LE~rUCD42)a4(jO-FX4B$8LS5Hi@c2-nH;0>g$P?%C8@0n0zMt%FM|516}(APLxRe?jfKbbd`OGi<(&vT+a*m)_c5x8dMY6&D}}gtCaLlw49h5k5fVMCT)<X6Nv}LhC#W`l1$2-o;r9&%4C2uVFpFBi7LAM7m1~*0{}I2PX2N}e#9~5n+AxR!wQ(V5h*F?6f~&|Q3)u`=lHw3G454<~`mS((yA5-fD<w9Viw>oLB36Ixv<98#2y*1A{g>9LW{&AO>hm#kKJ#(ev`IR%NTRA*G+GhJqQcb~!A|;+E7Rw9hIUfv306dNL!giy?%Kub9{1Q~x~E)-Q?n&0mrNd_#Btaq+%j4UKoArdZB$&Lv3v|#UyoO&TuLz`;MtI!brKg7C=pd;0lN34Ep|s-g65pRXEj0^Xq(RJ2`UifMprnAnt<;*rY4MWkJdpGk{2C*oRZ!7dIcc&`aTvmwZr~y*PH7|kfc4M9p@T6bb}!(Lvk^mBZ-aJ<S6t-!Sn`;LDR6X$@x}n4hq#+c=uo$FVGI0OJo;D+UjQ)2u>=_FO87S7-)3Z?HNe*pamQVfITE-Yf<PED<Q71Xwp++FhFL_REiLv=$-2r3_-<%WS_C(rU(V5NEo2KMBwZFL_`V<TKG%ScAX?(1=#UFe@cDb1Cm;>OuCu&USPm?+%kpo82tHmLM<zKU2UWtle^a2LK<hJ*drll5`ua5libn)jz_Vt)Zh?kR;aD4BOi@RlxT+1h0*?>BN^{uX9aaS|E|$6N>%Y05~CS0?@*yV(d<*{O<Z5`9P3UQNyVlcICTqI_fi6bSX53vrgcf#fG2uvP`T@V`c=KD@E4R0%(j`6551sGqD^=bxhvh9j=ib0UY3d;<0Hl~jWv3NWh!qB_f?8NVr|ez>hj+G0C!h3!hfBhr#u#A7L%Iay3zvj((utpLrXAm5GQ+bms64c4t>7Ju>9qp{g5a6i_{b*TiA%aii)yKf4O=o0%6{ScUB{iPg>mGE=JQkEC!R7BtDX=U<j060&+^G0+wEcL6F3sN42<8g)VZB$3vQ8j1`+$eAALc(H{MJ(M<Tt6n=Zrf4q1PtWJt(eZSM(y^@PoerfAZu?cJXss~?-i;<H%A}6CRaE@1Da67}*MnF8u+CT^fYRnc8ppPXXV0f*i$*^MZ6p<1BRmNW+{mph-r1XKj@qxdLUVLigY;dDt0f$x(MTTuyOZJ>Lw5gLzx`80@C}<1rtwWXcF&DpCY!Fl*;UEFY7^702HX@-=D{4{28x>jIAj)ff&fiGMEUTK%>Y#?4mgYorW{6Y+5gfKL+4#tK_xuoF!0mnx5~Q1tca&N6(BTBmj7@aZ5`8}?geT@lf|cmqCdVpoE0Sx0v(eu=b^(Rvw{JDEMl<qeoyTfZkSyi!9!<rau4pPP_P|u)qaz{^VMmN?%?o5>_P5V2K1LJ^oq}wLi*B@gj&MrS4yR#9^Ap)YGL<f&`1i_bCY;y|1$(~FR9TodlFeTgJ(zd&&(Qw&7d4=U&(J2Q{=FyAY_(EbGeI7JGv3l7Adak=Q3uJREcdff>P5XBX-_(QvMGiDgr8<pLNSU{DOJd_R`r~!F1$lEt^{i^JpYrCh*SB7;4Ky{O{YXlg=-3_OP|7ZMWNj>Ec@|L-WeICj5X!Atv%bPfjm??*3~4MsKB+gVa!0@C+WmLg47+mUGzveSEO`8HTEguk=|nSE^`PU)JtWrW<eLOsljN+%dufeW8TfPsW8FG&4_a=z4Wlh8V)dN^c%CO-H5i@!;kW!10w}4LX$7%y*dDs0IvHK)1biU%<wHi!-*@ULAjfQ6-WBG%oKj}`{9^MPy;n~8(syh2^_}2H8VG~zIztu(C1voG%DICYRJ8_xOM1Z0CfY8PqGA0#52yldweK~P{B%`lu0Soz|TXVimSk0K8<LejGt)gB)vfdSD|FH)YtT<kU@vkAOM7(7P>1d8<I2M>a9J@+!q*@gN#&aek$X^GG>aiLMD|}FQ_eRS><0+!yZ3#i2}PIJq@M_Ef^6ueo_6#*C!;s+2j<LqhXlZ2nrGFE!ftQ0R}~k7a&xqVY9!BR1nL7PjR>z^EF*{Ls#+OI+nqL_8(%Y0}Kie>a@S0rOJA69a0GEG8mT!B}b!69gLGbbdm026S?L_!D&i>THEI8c_yn5v#@xAUJ}_!RNR=Ii$@Y6-4;VI%YmrNL6O6M@#v%lRMk`-`W_YrlVW`re!{}6VMRzi;h7kqGOLf=QTXIv`mSyd<e)ftaaqE|I~+Ex4Pp@hiN??J<CMSxH+C6Hh2WOiul~+xOzyw_A_f#d*3gyxO;F%2+5~z}mM=etpv^Nv-8wLp9w1bksu1t3Gc3YhxzTqb;kRN=cjKknCBEOaEz|+kq?C7~C0f%iSG_X(L0}nja&harj^AfCa@`>uYxZ_&t=in>%T!bRD)kJH69<mx!An&%J<bicQ=GuppXs46);DrmBA#>WzvoP;s>OW_Za5klaIixV=^@Gzcfp_LxqvBg)7w}PABPI@5fKDoCBrI0o9EP(J5$mV%(>2~AEmX!g_%|-v)!WzjDNnFX461zMcJn_ChbDpO2hk*4<fn%w2Dk;b%rP&LXQ0=Rf9oUadj1OIt4_g(UXy6|L69uDkf^i8gG6d+MsDgNBUZJ$Vx$P2jdwEQP-7X1VGO_5S^GiEWjnT#r#>v0|Y~|qZ~um7@;6Eo*9jkJRZewa$zb%;pbCw?zZ~TU#vIKbjl8q;}=_9w!Zg^H$CN<mactL;``Ip(ikm`u%pYc4P*L$MGY89YQ^Zd5m?1g(9!tJWc4sswF*H*RHxn|3s5I)pjXLH<fL71)ZGGLQ-~+>W_M1k!b+%E5hcahE(hXQ4J#)h4}3mBEf`s9!l3;@<1$6=q&Hn$07>2VxB}>^wTDo~(`X7NBKOH&ReEMT*R60{5v&@v-y{Q?D7rmNqP(f1Y>lvonIc&UBOiQTCffCo-FdoKgc4+~DGMZ;g!}{=;YZs{Dg=>@>zYg8IhqSa70vMXJ@Pi;am#Act;|%e*iuY@I{T3MdxG~y%%NY~2q01M@Sg&2>^l4N)FyOE;}3%}-;^U<k>n<Q!?~6m5Z_|76DI-ggbxn;f6qvde|+DMin#2EhGZV3WL=2=dH2{{$->s<oiaxEHessdd5(lq#ls`$>VWk?;E7C|ngowRciKWysYm2OQ_3Gq&fl!);H)Bt8FDzW3zvbgWSgpVVtiyERELf*k;W4tH;IEub3A?ju9VDLMu88a0h5AdW*M<nE3}s`CDw?@e)V^-;Ng=G4Tu=Ex&y{_0)#kQK3qpsDn8;Zy4TuHf2+vsIvc#!YuhFlz!%*-7I>rs{~}X@PbWZvM@S*sqv(BcNnyC*^um*mQGF5tY%C#x)X_fo(;@Vsi9vd0=vMK7_MRKz7_NP-D3t72KV5nz++F=^vJp<5loYahC|NjYCkXU6ebAZ{`?d^mLGR(lk^iDH>Si>_h}-docsqG`w>Q;ahhtFrST4xzv7Az2A0V#n2AaM=5s=>Ts$yN0E4xUF4pg+$9!_3S-D1`^3&0NKLN~feBNAz8BP6tRU1M;ROD*C;m-N4oD?C3R-BOSN*e%URpk@P(_&=RKWq|K+14xm3u#uPkQzwLv0g3n&uy18N66F$W44s*!SiEtRo>z(r)?T!ERFQEpb}-e(D>DmzGA|bE88Rb^blt!{&rkn+H^+7;l?(Ik__+4-fJxG(@1)P?K~eMLDJ0Ec*u`PFh*v<T>m0d3Vz`zlC5_+QXd#)B91QwRWe6i*f{cEm0bPHVqyG_dstsa*2&`tG!4`y@Ztx%#FRD91j>6Bwj)YO}4#w$T+k--mus+#0aV}I8f$Svons?miJ{xPOfuS@I=|%47L=3fiETdw^0F}3wK0A8aGfI;Zr>!s)9xmgFN&76^coPYilX^f`LJ$awrOQ^6`P-N+1P#=j<yQ{{3iEw@i~~6OCA=CG%X~t_XfTN^X$~Yxi;!*n{k3f2o|m85cE#;)dD){8(R4~;l<SH_9t;-`VAxs?JfZQqlw@QzB{^bKp+a?H8Sg)gAEumLYWrO;@g*=w-dF(i1PQ6OC1iwjf#Y=#Nstygg1IqxTL>ucC@UW>MmME#&b_VIa06Nh;op(ht=L3FXjE`A%+5hM^1)i^G(bR4hRkhUlAa{RPJj!D4^Jyli#7jg1u7QdX4U>e2>zE6R3Ush=)$PNTDXZaP@9qTrOFC1B<uzu<JwoJG?(VKT`C~3&)W`bLa-sTF$^fk&#HWbr<|n24CInXI#MKwMEXuh3D5uuE<nOPvh?$nTB@b1Q$F0}28M8LdLmPYdKs5OQCIlvFgeI?|3Y;9kKbE<J?MWieiP*P2}<JnNg;mgLwMa$IkP9A9zc&gFXqH%wflCCaa{fN!Eyt{By>g6aQSmba4>F)o3b2B68HdDM1+04oDT^M3_(5snjJ}lQ7k7mm0u9b?tDOjzaVQP-sc8x&plM~Mku@T&dJ)EgHKP3g33uDEuxq_p+-)ezZhPVmv!s|Z;?2OhNhBZ#6tmGDq;YP4#9R@<b)Y^aUHe=JnhxTz$(^A{5Fbw>B$Y!dP~@9XG3-$U1STg;yG<XDklcAe7MNPcu69iqkk>Qt&t+2o`+cCmKhUkYThV5kn^|RJL+Fqx*oUJfZ&P7o*)P}wKgW=rx-e5iob2al{Jlo;}?1mK<^K(wRS_vJ(;LvD^A7>jsS+$P%0lv{?>~J)>3j76eG@p08}gk>KgV@ckmzmcZ)cJVfYKY*erz$i)yM%dP^d*$640RXh!L>p=7Gath?JLk9(SiliIxh4)Pf@O)eo$`qIcfAS=@;7Qgq^^~kKvVJ~&UiLJ*^@!Jl2gaFfvoy8&Pn|*ka^SIsh5Pp~vs`a|^wVh-}CAIgt_NeiW;irxTS?B^j1{)>&ZF2E$K_Kj4Cq#WRBuxbx|0tHDHL#-)Ox+O!%)Whe>#Ctr8b<=*I`|zQX|`D?mt3uMmwrO5r35M24+ct~9ylqJl9&Uch#3&7_HcYK+A+jTv&lxSAl3*9=7;H>#8Vu}K8&g8QNz2Nemb5WMYV;LJs&JMd^@N90XWr*Mqe)r9$hu_^6kiNR*{>+j%_551VSblc$<TepM;<%XhWt{+YLjBuZ={>8*1k4k_u^vCW^j3XxWNQf}HL2SU5{MNoYtXOa%|7%|jCP7-8>iKO_Hj-|#Xnv*dhno0t5A4^iazlW>YKNvQKB$CsXsRX7fGWd0R8zFmwD0%D9E+<!$f2CmO1OU+aN{O0K-I26|e3Lzp{Kp;tok^{jspdcg(K#2t)nc|12#4F&xVcYl3M#vrKd9OWU95Q9ch^)0nNH7S#A|fJEHd-PH$*a9J0N@g!JdOoS1(XH3Nx{`fCrL@|bWCOa&M0>`CQtdDXzO`8pSbuy;UiMW%y|0TD`|B+c>i$7JkA9JrAi2kV^A`57ZAjWM2ZOo4nPSYXwp-gzWX`awohsH?yO&;Ow&e8`l$KjGeSv2iM3L6(vfrPNu`Z`vJ>W(V1l_uu*3(;hzP{L`L~7?!=YMAl1LvLPNJWVS>E0^M|rcoI({5YFXUZ|-*7y6$%s>4jJfofX6Er8GiQm5SCtV3JnZVHDTK;~5W0c8`}(uBY|K4(a&Kh2k@VKp&(yX1ysRm9muB^{mtsSS>8mzMT01qmDLaMgO3b;Nk}}U}Cp%e`^E%Nqs}!@1Ht8tCsNAN&m8+tN0aIJrs~bf*(TLkF-duEAfl_7(5#d<25f@JEtI0UUzItgyeMG$8QLprEV#!Z9Qb~8{5PgeSnj&e!y1!+kG@qPBP10!UNz@&+Ntfb`!tGaT?LCSl4E?2#;;M7uDEFtnFFMV7O>-}rH(%cSRi4kB&PA`|KiWDQKA-x(o$dS=XK`$i@o7yr+sf=;=y14>hU-*&Nt0YLNFN>+7NvRoEVKx5L|8~PZ`AjNTC0QpHpy~Z-fsTxoVmYXa=?HxfiN*>zyLxtnLL2-;K3xq#2~^029XB~99S?ppaKmTJXjzSi6#;lESMfd18ATD$pM1~3q%j11s)hIfKUJkkpT?A0fPsTh=GI%0wgeq@E}6K6fJPzfdM8HgGdrF5Sc`{2~fbngM$YRG$1iBMH)<215+db4^e~xgh&*bL{MDJHeTz#zWIN4?^*2au3Xz(SZl9t$J~_mZLQoI3*sND|Kfck|FZW&DAui<pG9=?iLhrw9t-6^%n=z+6W#q!wewWg7Bxv`KWL#6ZD#1a;yS15`cui7Ap>;mr^a|0&QXISU;VCkmp+*{XV;0CO?x(>4QqM5ccRK7y=i=oMU+|#>(jF}-8nFlet)+IaXGHhvd*0LIa`r67l@l7E+Tu+Tx8ByA(zsB8@V)*+M?9>tJ<~C=8*H@i4cf-PTe|t<R@Dd4OdjtiP&HUur%mI?pWtqiORvUj}dqMlv3Vh&FohWJTyG#xu&hX?I9WrRw|!_DomV)PAC$IN<_6Np(RH$*4DLs+<YCf>hg6hb+K#y$rRP*-kQ-w%0<^jfw34z!7<UHU4zQ7ArBE1Ib35CDiv$N?A`hkB@{_c{3}uX29X9_z=uE-TjXdhbt`&5u3nsMJVXT-2lG^-KiDp6+paE*)_K|CP;3OlN0TKy8&lkmCTXX1kSEegR)UN*H>Nta*Nh{ChVu=+5*v0cj=9&<7L-nT%A*a(#c^F63Y&dyU(D;`Q^dyYm+oq0Z0CkPkrpcwn|ewNjNDU*fw67UEcTh`YWg-$KgJY?(|5;ikmI^Ktf_AteWpz#7*mw6G|AFoy)CgB-`V%M-IqM7W`up;SRSYXhVL@#HDp2Z+`ci^KA$6Qx2-2>YNKL0d$mN}z0a|3*jOOEGTR;Kqff)>v*9d6EE0-<I&f&_X88Lc;dx*jYi&RPfhHy-)Lo!Qf&!n*#epsn5fspIROEyXk<Co@3Kv3bnFB(EK~yg1K>#8?P+%;=5uB(K7k3ZMahX#c*`Wp+L<=qgMHwnuG<<RD`Ia4Tahj7!;S-vHaR8OK%C!(^97F-)U~Y+yY$Z+Bw3o7DR&a^H?@w)eUILj<buVNIQQho`7V5x(gNrg`Xi$QJpjoH@88Sc;A`m>FvtQR_|NR9~2^!_-{0temL2aw~8Q5|znAL<9!*MX6ZL`F-&f|f;JXUN`j905)qSG!BIW6wd*_CSf*sjHMei~He+QsavKL4p-Un>_fR9v{L1vy!$l$(vs{G4G!J|h7UG7>P!NPvWl1Te@*00zXd6LnnWT)ghz)5J$L2l!*(DAa}_jR__yXv9TfFre~y<EkVTFMT1CG)_H{d}}Q=p6qffs;@7zm1H*qE{&!GJ-_;K)Z_T0h%AyKm+n_r_kSjS<AgfbJ>*rI0RtC%!rqHb*P>}?p&Ff2%h|h5KQTG=vK?vwXJa&q4sNz?*y@MMZT<yC&=6{wWl6xHtvbO(b3$AqJE@W%yt8?FzBV)F?U{+fK%~I}k%)r^8hC(!1rAIeXs{r{gH(V9QzS9~2nCQtfDk>1M4}1V1m>wSB~T=u*N?oCb-;juh{SVhlg1CG)6R5rP0{<Q=5_D$%(;)*8;hlVM){uk+3ONpcGIyr?Ed-RT5?vnco#d=Ca0s#i%Bq9!AL;e!$+~7^JaLRiqE0-a`>LTZ*TWgF=$0&mMEAJj41EFMieRHepV}*O5}Uns&;ufr%~LSM|hkLwu<X$Hl2<}HAKVpJkzX$9SwoeE@64wa{FTrLq=#*8;i7KirCteNT;8A8+Y`Vh<e?R?V8i;?@F%6%=YvgyQwnzzekJf8w|x-n^wXJJ0C;}5Sc^~1|F^*w)ThhgRE(Jn%ZY(X^?-vA?CLT*Ydl+$3}N<>ihLBHuK`Ono_pjDEYf1WXbe`Q!mWL>76LaG?lR?YqPlTY*ydz5DgILC6r9q(kPL|H5Y6-QKLyB>0FD`MmuS1Yi$wsH!IlSFzMQsH(+c3FPZ$ZdGh@9V@f@x{?deaJa{?yWazqjW+GbHXU)<VdL)q?U5&!#k?~wM9E{s(CED`zad%YWc`j5b-e5L1?xGq;*ih}SqwoIMi=Nt)rRJml5mQz%;Dh1PIZaY)O9!7L-5QMNKk}U0c<OXCdlFY4M;VK9n4yyp>b~RYxR78vmM;{<H-?6bmQiZ=Mm~Fdy<f}Cg&A9V*eXYed#0GIbw8X66VkD>TY5>oF|WsAv_wwTxb=nuL5Jxk+w7*Os^8j!5AQ1F{d_QDgoh&IJGN%~Eb&Q2migN4s3PMrb5+LIZKdwiGSXhvYk8QB4MWp$6eD8#D~`a^#Sj0)rS9e?kuK;P6e!eHZf+YEoy)OL%)7XA4Yiqbk#W@GZQ~9)pWAF4f0JGjgL(Al*Uio{ZMlDpsW@{jM?sHb9ts)pNPJk_1_%ugK@dSLFJ;z<2b?AImcRV#k(1rwNINzEIp6lR-@h%NQ)#=p*U&I(C#R;gXwleG?{O;D#^&#n!rQRnVMb>I<IgVEoozX5J4uq%wuo`qI&rCEFo);xHT8y4rfQbmiX~E$>|{NvMM4bVj+mEmn=>hulIpoywq;LU)#bLmyH@iXiwjFsms2CJdwCke)noisU+L6KC>NPqvrm0#{+t>9T1033s7vG6s2I&+ODBTuJT4yW?Y(^cw^h2nkI^7I?zihQX3<KVU4Qv`#j>|CoBdysR?^-qj~2z~+c>#7Cf{CoQ@o3(r?Z#7+uyG<80c#=Q!O)LePQN=$6JNm5{jT{)E-wVB0@C%$6U|dgj@7g?!|RZW?t8IGJ_!&_w6H4jgQU`-(Gg>vgON#O)*l};vkGhJ$BS(!NFYrEDOs*HVGVrp69}a1n6y_p>l4I^cPvO*xY=OFYaOlWC2y0j|#(!r|YqRd_2%Jh7k#&*daQMd5rzdED&3@QhEMmRXkPusLEj#*fUb7-{;RJ!Nh}uhyfxEL?SRSiAW+m9ECSS6uUUVfl+(A8asS$227+;u|cVCt2OkuXB-Xq4KfBT;KDlB9tc7l2}OK3w%dP)TQ_#dYJ=JS3`7Nb%>*4uZSoT;N}3dSm&$Ud2Md!2%f&$;5XDp~nve+<I#94s9V&1*r~>p1RYt~x(Oh604GDE2dM+G9aw6!Yi!81+4GRNx%<4GJqtNVtKsF%8HXhV?HcmrHuHrZx#>IgsCR8w<N(3VTf<O{H@BmR^mqh>&)d7MQU{)#A?nFgn;lfd>qoV^W7?`_o;n2dvKo%g>2Xm1Xii2pffdGOEkm3uct{$}!*|>%|QGggRR8Tlpg@OW7Y>$G`z!5>=6k`;Sah!u75DADxgeDXrL1Bq#w0J6<&FtwA$OAd>K%>}W1O!Py8|=3qsK!u+l`x3oVN`3A+)2`eE*26amcwjgtrI04NFo8`15!|)s#H!z)F}wUK#&vhD4`(Ga1uBV0ys!r0}gTuqtf9LOhD=?5$FQs9;J@O65&*QR7Bu7AB<9pnKo1^6OraZg+#;$N<>7EJ-`ld9*0Z?`ZxvgaS+ReN^?RHKoKks3l-*p280F#;85E*S#oN!e5l-GV=qbBiP@5D<<y<@*HLwINln!l`{alu_}r@*a<-Pr>gcThD@tAFosP=*)i>8#6fvTxHeWVd3Kc4x%c{D>^RqEj%_;wnqDa!?H}y`}?^ml!!_i1z4IOUKcw~0##hy#<#pRd?*`*ZYa#GeRJx{vS?Kllo^Qmq3kGel)jH$4b8h~lI8)SonEDUgvgogg;r{9hujwFe@QN+J2sqWSLhtI>Wi{U(m!<!bUj%#aow2ICY9C&YLp>|P}In<ch?OyF8X6r&pQlGG~E(Y_#lz4yd$Ktt&fLusi^sWbDaW*g;DEK4C)`mX0zB2YR%lFUCe`NGr#9ZfeY{X=k4P1eRx!e2p8#Q+qS(%ah@0ISYvM|Ogp-?L@XGDT?HzSapb?1TBNCg&+<AFgZ_^}8+BGOd!mlt8lFZm=*+Yzp=3v)rpfg&IZ=Ld1oT$G}U_!s9n@?!mqml-qj=Q>Q=dX<21u3yM5o~95CnIZO66d(!-ATEtAs!HkFn5dqdnE2epjhS`Xe#>ZAN7^=2XC=k83Q?iC_zEeZDp^YsQgqj&I{6vmlL|o^TB5306$e)~%svm05)qDuj>qGp@%X4%n~)+i&_$(!X*`^d4bFyUgTqvqhT~?EpIqDZQOLa<Km6as+{t2ow(P}~=r^weoT$ILh?mHcRl-fd#raD{lZd6sM~y`o=f7?7v6!-z{r<|I(6j03MPo*u%=|DF;1Zj;<zrskwV4c$m7?jr`q%TAMaw!B+ds+`ionspm^IwxI+iDsk)e=j5}nuPsJq(nnK)wQ$EMtNH=Xv^&Z-OsqRF_72coc)A;#TBE{Za>Z7i*^Mv9)Y7^iS)qSI2}H?KvDy$~YK5d%DMh34jUD$HDy{HN&3rix+E#{^_EfqH*$mw8J6o;%<5m?;Y8Ha9_1=(G<Zw%TL)zrUZ2zQ|Zx$RZIEZJ~q6?W#$vY4ZI(%^;NYx6|&F_@uRNy%L$0Eua6vrpyk$>MmSGyh}!=^qb1{UhU5PO?B~Ji`O2x^Bz6f$|to|U8Q6hhw9IrU(4A0rj8w{zZ?(q@|4=R3@9O0ka2gR+GenCp6GlymhFBb%`u(%Q7!tj*7}k72r4Sa;HcxO0_DS2suQAq5wHE;duzKk#e}45)3&W@xlO41KqPWtK_mkDskYJ78ei|@&c$hthUH3yDVm<)uVb!rGYh0a>UHRYLI+<{or$mM>zJ5~HF3}R9vijL{5rg7;jth|Dv=<bHh1*xZTs!oEE?>-rf8v@%j#~a^n1s?U%E$43KTN#H2v^6oJP=5+b+WK06_^REb0LQ3kV5|#%bJi5X*B)Ra8`^f^iZZZYVa-!vn(pj&_I5=ahm#MW|wQp$23k0TjV$+^-0Rk-!M`Ku&~l24$4QE+(Qy5;atOd^}qlDhN3j2=h=7hUGdI3>u8ZfvYeX4X9Kq2;qkaKtNeMAa_uHJdlYV5CnaE973eWp~qPiLkSiEMey+yP{P9C19^A=23Z(bz#6A>K*Hc4gE0t&1vN}{qQz9$@s$<O$29~ov#*FJ!NgqvfKp`Wm{`EWG0?;U&=he{xN`;n8@sWgp;4g$!6m9|{cKnBblVsD;ax*i>qImqxci7KBgtZf`Ed)K)a8sOx|*!K?yZ47I4(-es3AH#QZlu%Y`3YA&lK-2ZH|zQMsYn3)A!Flm%O-JyZuURZJ7pQE8-KO(4<HX3Kexd6&ToXIlbGfS?bzMY|lL$)S_xG|L!sa^3`Q%%DlLFxwG|cVSyM+2^k#V0YWrU+}1&vN-uPQX%9sJK?^V$9wrA7rB`k*T);sCFW~^Cqv9j$o?hQ30w}O{W_#}jS^kQq1`foDhX;s)O-v>$Aw?<KCXck&bywLWVaX(7$=deOl`TJOh7h!1n5k4u9F|J1+<olEmNsRa{|lR)tqaTV0{9?#$VP1MolW~0K0pgBtO_y)Unfhw{`^(N%ROZcAMJJ>d2Pmw5eC?Uy_{?T1`|o7K?BnR8mc#<xAf<T{%bzswbl<WH|Is3CK6-)W10(l-Fh<9VE(r+g}k0gDEoMh`y4NG>tdY7&6QH^;;r4x+Q|{?I{&Flt};`+Q|y^HdBStg<6ywRTD!)em@YzaK#+pK%Ga`0<7>BnsZ3es{N0(Fyy@I;9^+lRn7i==A0iTn+}_^?<0x)yN%XaBXQqv7ytJaydRW15Kba`k3{2AuLKi}tQ?OY!$>fuALYHpjNc!7$oNUEZ5n@o|NsUH>^SPi@so|hTr2<NgLk)(Q5xjOcqBOEnIsfi#t4vQVKHk>(qb+ZVe{{B~KFyySo?>M9C{^AXUL#j@dzv>knq22M)jJ*|?u62sE~mD(C@0#CHyY=qSlcz1i?jMtqfqc#Hoo@yY(xD9gIS2ej7p`Vd4^77*qE-PHuJO{24$eDZq-=wrn>a9$Q-*-{uwgcbS~_-u_QxW*zgwdBJ~2|B6)=Rn2f4J6h*CDn_N-}BlXN_oabWw{dJjBchg@_ou%R~Z_DXb+*k$ZXm;r5m)d!E(zfk)kVufi+Al?H5>1nLZq2yatu<P|edgZbArZnu0}`_c^0RJ>%9oA(zB%G*;`(K)zCN$~->iz?k6l?YiA!U}kTo|Kg^&~&Cvj~?@9oBojyLlM;uRMRO{Rw>LnYqobGgmuEKRFq!9vqq>x#Xxa_6awF6uAL%)D+kp2qT;;&C*n$8j09BW$}W8Zvw(o(>0DKqom5j)XWkDmo^(DF+1NoXn;+p)d+%DJ@%nTcwb(Sfh5?JrCq61SrM59@dZ3(Xp*sgNd+cNH|Lak~mjQW(J7*SN`nZQ5{oCwmO>_%=DrIO<>mI`kl(dR2C?W+GbQ+-XPQrIeiY-DCheZqLk`#7=2J1U+BhR7Z?f{4qD`r;6Mq5(YT{bg9~c)ip_#8EG#4($>AJ**{io4_s9W(<3YmB)+EmfI)kSCOiqtd^ImCBQ%ZQ@!!13WL_J~$NWw)o9e|=RFfbU2d@dIY#9;!Ih{uSkIj<+M${~beV*)-y>?klU=;a~BGSs1hL&fzbvt+-T2^kkeR!&Q3goejP&hxk^<~R}@O1D5Qz+CX0a}uO^U}0!d84VDsV!=sJ1(djuaaCC2sx!q(1w~H;w3(=sHF~nt6##$$0K-5492k>L#Nlu>9?&B_P#@G`iB*hH#IqnJAQT}X1PwI+AwVzyAP@im2mmNq82<9K1UU~B9ak^Ba$Y@(f0Kjow9anrDr(!D%HZ!I`3)4(O>d7jp8D%@X!qs00@IcTjef2AqqQ*3k>u+1Gc1>rezLS}eN@dPTa;UjSwPM0nq@QOG8*^~Op9EAlQ7XseGmY1XlfFkp2Dm4Wd{<*2aFj&Ks9XS`8cJ~ejF)?_Dtb71(GAs5)jWsKm}Z##MQ}VGuKg3gNuuq_PmMIOys1dDQZTpQvK$1L$W=<#GrBQozWutqu1MBb1Efu&}>8abU9V|hLE*<qQnQQ074$VU$TH+-4=hbI1<wouj?6>VKS@;3RtkCst>;`nCNr<Dta+0f+}J9P!KBzyS^2$ogDBwV%fYaTW&M~_{00>AK!kB7BpFT3j&wubED_p`WMv+dnjC1nAdJm{EmCy9ct^u)+&2b-W!5!W07)2RNb_)cFOXk>V8q>uLqJ9u*WNnPh5828QbX$|B_~a5dJvpitQLE_o+d9K(>^jGfuTW!-bPUmiy$Tg3;6eWe|p2b=3bnr3$sBhazBw!H^J^G^KFG90bj_3$JYlnY7Gx8%Q_UJ8Klo3Dw5lQFq(^Pqyscvb7uIxPAFvUSUUM2xWQIs(Pwm*Q$v;7>SDE941%jK)yySB#lu{yPtc&P3fdIw*X=h)RWh8Rgl_)wb&{Db54I}>K#IX7z(r5DQyRvd3QvUwp5P~p=l%xR**s2Uw|>6(XOw^?ZP|9#9#OS;+PaHnpa{0i^B~5bV&n(_4ncn_Fx;F8-nu28;DV{MwtSkTsWly^rFb$FKun7gJjRqhLkc2w+OEp&TZ;CQC5v;1Amo)$r7nk+k8Z^;SSoY+zeK?0|~$I=nMX!nE1!M75a)ZHo{LE;jX0}aI{f58SvSK00Hwr-24eg_Mi|<Sc2Jr_Vk}j)=Wj!7ipbP@_hi&F{a5miwL4vOH`4e=+Y4b4E$tYsv3k^aKgCdrQ?QJCoER&jV(s|Hsn^9h-pH6ma7PU9g->z#nj%6PTZfYuP$ORP2a|yL4tph4@21lp#=JBXX-OC<zj%TK*pn&VNa~_{2)`=ZgO&xWbr<9xN&AK2bMEbOS}b0ZsHj<AiDwGXEpM_+-4b5?3MV_%DUs$hed7TElRlz5WKw3b=@v;zVR3943JpBq-Yjv=|uqszN{VB(3h&xa%!XmICj=1h%ErXzDT5RG)UQaqD6rDtnV)HW)izs$-l<uDgH)%EsF|S<#w4f?h8aIXauJ?<u)*lN+5k|H}Vg5rW{*=4Lh>U7>Y4m*d*55h`byXa&RENTV7S`#xCRmh8!LCjDC(*?z;Er1@y4-K2a_&0PqI6iHJfJGK4Xq4Be12-!Xq>L0O@QPILxWpk>^%7Xs6D<Nko4#Lxo%Xde?C=Is;TGAo~<q@igeg)>oqK!_@N$PS`e$AQkRc4Vq)D(h|o9}swjHc;q}znuR{LxwB7RB4Y0dl_pzh{j$7zU@qoGzm=i{QtnCO_<`*(Va9={iE)KphY@>GT}{OiI;X97+GagB{9mTixCM}zIFmiT>#kugd=7fj@eSzZXh$97<nhYC#xYNgeFT{1d|!iZ8&mv5;ro*pHDdNFzxiTAJ!i&;x>FVHOL~%3_5D7ZL;m2#Q~RBoq%=r=x1&DPi9dp9A2ayzerZp!3BlU-dkDA3ePZV0%!EGyNPu8$OWmMh_w4OAFcWDBvXYK#vctjqV&xpqTC>`p+*=MFi`#pTSylYj5De-vAUbkwvsAyUMP>zkod22DA+$SpAmQM{ykaB^fne4bqVc4_<!ugFnyMQ5|Rvl!(u4;?<8THw#*vYFdw}0inJePh2cM1<L_LgXp+WKH{jdOr3S{;1o_lUKwwFUY1!xv*tR{`A=B&FFNch&QS6^dV!Gu@Y3tDM1k^3n2<fwg%^2G07LCCwHvs^hLhM*yf(+*4ml)sx_r<1cFS@ggf97g7;fEMWmf+bw5-9)#9ewl|7#41lzXpaI<ld4UNm)mB{;xUs%E6~?u3RAJgmpCMt_9GXzFo{&hra*mcCPUefbyf+U?7bpoAn{q>V6WVwe<UL{X5=)i^Eq<83|VTY!@A@JrV(_odc+ISF*1<c0Seyw4+FfSHtTB=3HPCUrk<lEX%WDJ}{z4n)TS|3nE|u?OU8)AQrvWM9%up4U|EJTfs!@)-REtPk@3&jnR;X>f1P4G(DxXKN@Vz0pl5-YI*J^;A+_44=n2jbFk2KRPZaYrPFfH79NyqBM`_E!{I-SNz2!iUl}#t2;29&91E%EF#^|^xJ*va)szRs8zSjs#sWg1@QKl?i}~t6Z)z`mqPIa|1U#C4)=TNBs-pWLOUJ4ZOzx4PLVCx*I559C<U0(bR2o--pLCWL|0+5^bvhgBi$-yTW}HR;pZ8!s+HNW7MZJ;=6=YhQv#vyIlr#@pYoa~}@_Hd8C_jM1%^QGeMGr@|tIPMcXx9w0()q!oGa;Jls8J~&$UtW3gpoqnz(_|bsU1d^U>uSgQ)AKZD^cW1uYMc3tfTK)Jj6%<$PI*HKu~1=b7of@x-L<~qJtKsXrU`A3HF|AOMbSw&)4E107MFj>{Bxco}~1;X;VX~4Axf7%!{>{))mJ8-UVQrhhak5&*W_hxW>e_QSbpj6uxrd+{^1`igaPu{F@iMc#b`o-AklF7(KB)jK*U+Z40IHtZz_aBJI~xQK=QnBpR)#h1jssN>8&ALx>jt#KviOv{M#DEy#2a(cZgq)?Ig%9;B%)k$B|<&|06dRDTm6f_Vmr8YC&xI=kTzRAdp3Ewz6lELx`CYna3<n3k&3KMbCaj}1-gJhf|~J%QmwF*>v4&ual)f~j;&u=cr9!wO{UBZbo|;!#r+az%z-#;C3zZd4DsJjO<mcA}5^rBN}+3FCHoCWjh+M8Df`kAig-6BTW)azHS+fYUD@E~BAzYr6DYoeJec%XNt;#8Vh#JlCp?#XL*3{aWpj7Qu5tSW?X`1w3DC6{xpT1p}Zzz<)$jzu!$N)I3y0kPe5*4iK;$iT-qeD1Z3Hr3=$b6#<rvm9n||i5j?L5r06mWEYdc8w^=@%sLMv+^p$a0}NsjP8d6)r2IQy)8GP-KMOZCl#`8=7bF1B#+|tmDP}s8gLD$H69-&YT$P_f0m!+SY*=Z!AO5|7a0Arq?5%z-vh!;P1yD%s^HlXV37>AOCb>%3qyw*vt59MBmCJ76q0FYXn>jqs146ijCp&ET&!e+j?$@GzJnudvQr`xAdhid-tZJ|EFr{Po7hgwClu0YmK8Ew<y$Ds6^o&fwZ`zCImZhLt>PyuveDVb%?J*ns-yJ!R6bb!gQE75exWG=P<N-HY3QWwu!wfCkx+JDj6{HPu(CgIa*_;NtXUaAqk%(h<WgXkXS^ld>K;v^9-&o;WL<%;CdSUd~3e>e5`o^r#*9{VA1uKG*$RkTY4Q7C(M;jqM-Ll^VTF9)OBR`^dr>yPMujX{Xs&PvGKIp6Vl${UInCuVX^TakrpLO8VNX)1+-}|h~yD(2G0=dgd00w%^f1qN&Y+f)zX-%f(A8OJ_yeYMbzIl`Dq;xmz<f>Rlqx?e@W14{n#$N1p<7p)B{Lq7b_o=2vImVf-yY0Wp5kp`JuPs$8B=$9e?D2ZX{?krcX8Wr7!_%eZ{1s+s5w$gdtL&I^aF#VyfQvG~?`k$dTvpKf=dRq8Ka}d9Dr9gLEb{9iGHqp0%rw)vl#4y=9XAVPKnZ{mj(k7`g(teAe<LQ_`zf%+2p&1+FjyVEX#Y0{;#sB@{z8%ViI-gPNOMW|n6~t?m+>O_CMbMS>T9d8_!o4@Ls`tGod=pjC_m{gf`+3U?9s!QX7c_972x`VNzn9Z&Oy--FwV5<$Vzg+6Kc=a%^|;>vh}0L<NZKL$rYaaG;+<?_?(Y*#Uj^JLT#mmijb+-a3542za&%rHtcIU+uO;PPNw{jQ1zIcuR{=T1P^RWq0**J=(rVN9c~hiTCbM}{6jVdY7!W{E!=!@WY94ko#=r1;C~wHW){LaKC4x4g|xyHNLF&6Mj!vndDtk4SBUF~>tUXF^xlI5)av`f?L56VLQSggBESvhQV8s2^{{KY1tK2Sf5BSj%la+0%s@#>EZAmxhjsV!i-^zd@!`V*+HR}YORoQv-HCgJRHC@HL|*p$R6LLbN~<a){yv$&$|8_0YPkI&V9EA}gmG#i3e#7ZFkS*HIgR|O0d^xQ>s&<5bMryUEvQA2Cj6a@M}q1yQ==u52PjqnZs%#5mwBMr8rL&slIGSRWz-aNxG0_>M`6hGfg?$hdXxTr^WiL>L-YH3_5!iUpC_@8t0L?}JXnoJpdoBH<9i@X!gp*9BVsr@GUwFBs%+QIgPaPS+t&dvy-VV3;wrzRKgQSY<*Fb&FwRDzEjyx;DXJvIm6eB0dUUvTbBs-XmvNFQ{bCrM|6C6)yEJdFKUF$*<4K0(4(NZ6Ng@MJkSryz&_${eIZ}*+1|>q@2a1FE?+{?XT=`pD)gh`)V3`Jo-^CvG%t5@U<mh9x<^{m)_Ln=M?Ow3YX>f994wfag5+jxiRb<oM_7HIk=o5I!HJTV?eqJ@d6fiq0>O^r=TW)J5!KrKZGfPgrgyFPcHT6vtW8qA<r5D7B2HLV@lo#J3vPf9XDG~}jtQIG?(cYM6cQjxHB)jM5y_MTY&*lZa2%XsEuFEgsT3C5zWz>UeYB^(tVPg#hMN*DyuCoOOJE0wdvNHMfwr}<c!?!r8ed{MrNE{XdWxw%9g}6yj@3M}@C#>)VK&8>7<~N_t?G<O+%GenCUh)(C44ba$jl<bz5xnLgxx+l-z>TVcUwy$7OaMgVU}3GuXaD;}Pmwd3dY>7ChpahhMcNt7WIB7v7F(hLteC5*DbT-yl^KK?jRnf_JRwD*WY%_B2(xJrJ4zX;=}<uCPU?XpCN~38D@wFdON#g4Zw!_~PNu2Li?%;k7~T-fibF$2QY52+i?BHavOzTJ37rOxt%>6(&gVc+Ybg48N9iRTO1Jh{I<ck(;}46@h=3W8)rv`I5(TkhE{_F=Q)<nZ$T5-AD$8I=ix{d9>jKaS4XQ!(T}KuZBo}ayP?}nZx+2LMBbkHwBn6ixlog2<1qNhYg1fg4Go49x0j&<*#^vn&I5!@dI2A8NXWS^p5V`U%*S3xw9)Zl52g^eGl}l7RP8Xm8ZZuytb=~wc7TkGBnfwFBA&v;d2!Nal8XgGTSEqr&jWVGU2q1bBDD$|vUXX3m@B<xkB+2#_C;bG0gK{NpcV(4_(*f4swI3`Qx*`g5V#ET`EfBj+H74vR*Ms^}T-4`f9g{?R`r`lu0`dfF*qjIelt)UjFs3C8c1{^B#L~knrL%Ezbj?AHF#%(&%9%zi!z<_!=|K$fL+Yys`(RZq8Mu;hmUC%KPMMlG37<_RRS)-rd6Hf7LTc*2G<lgb>UORVdQ5|`bg`1$<}-jW#=fy8vX8MvGvrzW2M1W(`POpy*~acgBzcTmBxo8ZB`-w#y8;%J-{KrJwq~Fy9FPG@$i-RK56R8PEQJq9CZpV}O}e%J8U7i)_o<}PQTm#g0zb}1f2;@^KxIu&%N+%F{%$^OFnl!8zk2a0Q0JgLH0M%dDdBFeXH0Sdt<9lDl)DQDP>6N)!V8pz@9-=m;SIsb6@*VGcv5*?3ulP602<FrOS#;?cG<Kk81Fj;9ugw{?E2I1KLM(DXmp8Y=y-N*_H4lLEQt%`CLeGkzwda`TLMANa7beC=R6eQUz_)wxQ+JVhu##S0Xc8~Bqg@mt0h$sxSKSMfLwa^c&MEh-bny|a*fiP&qZxHKCp#rGO4r2W)skZsUoQ;zDL{MbDbd9N}8bT3+~4rnlb$+Ruo>vVnSoCnJkwocNR*sF9W;~A(ao0DItu7mIZnhEYs#7py$R$x?D=-s%~LXVO<C!6Y5~TPTEbuGKJwcyj3w<RV%oW`TIH2*QSIG$7HyxrG*XAuI{dC?zb-1Ajb`CU^SA@xz3{!HS81-J068l0U$#B3SK`xK#tr-&ijH#DsIro#Tp*u!cpVc%7f!X^3EV(@xWcA&wY|U#qW6ZlQ!G;sj<2uPmTyO;SrREb8b)=4wn<-S5IXI&Z;sM7>|As@C2(w9dAyEq7#7v>UQPw<g<$`cdLj?ln}0rM+N6}XQtytm@<n4$jCE5x0scYH7*}obOs)=nyI$(&{`<o299GzVAuwP9Z3=;O<I@nHALD(b9SR1_aY_#9E5!)ltwu>aH}cV`lA0@J>n)n>xQp#@nF1}8&k#YRQC|s<0e>SPzO##0BQm$`a%MMT=mIL4C43>75~AM?)YDeqLv7qfKqtlSI4EzNM~q%mMJVrad`xs;!i6?HOtnjOn}o+VdWGGSrgDjMa?itoUNHZce7$fkVjr7mxYnjzXmtsye63pMOpF%LBw)c1nwiTtTvZ)WwtittuNl_<Ils{ENC#q2AD9_jzM;4O^DPqHN}5;;Y({43b9U<MXh+)8Eiz`97UjAMraDP-nI*PlU!Uu^pu{eEmV3CQWR8D7xuklV%3El2wFA_VT7x~kry_LoYxfGRxcd3d>~c1ted9B6>@l2gu-Vaq^MyPq*sColfkH>e`r61YOHe@jl-*^p5lfVZz<L=Ez5TM+O~8qdrCjURl+D8@{(aKHP?5`kKJU~ZG3rEgFb!eu?BfDN<q@tys7_b8yq8L;j{uo_g88GEHQi#78NG|eq5nWKU|_`v}5v|bC->vPiuL#g4sr`WJXpi7$uIlaGBRBKQbcjXyIFsm&>&chOHa|9rY<zM1KR&8j4k=Mw~R}wCwmZf-P`+{}G7Aqfq|aAFqNy6sU|#b94#yFF6C3q=}i^_!V`(mz5Ga%=t-7potNWUX{uEuZx?c)#QuBm1vS+veKILOpWEVghgo4C8AEotQQ^Asn8fkRdOPT&Kc(z-$hsqcQcEu1Bh83HnCtJa2RaXxrBW5)(|_RD+7AsQKcLR7&p{zNTYL3K)5A14yu*mhJox8az4rcen+J)o?Ky{H3Ct|n*GDc^YlW-bykt{KD}%?rlTcHJM#@bB%c@{u$9!KI%4{=c%EuCkZ-IAMy*+hZF`&9q!Gnlp$)ETCu<zM)GbYw<ks?Bi>u^a?#KvVHe>KY?Gc=@6vA22m=$hn{A@rqkTFj=XxUF(CplcJ;R-18(ZtZqqylorAw%k+=u6R!Ih+g~k9gUIl)nH2DRn~ACg!@az^i*b^$l1U$%Ve28uLkzaW$=E)ZkG+A`+JQvB;OJ7+@jc;xRbop>vn&2{x+>g3LHIx+}H=U3lhxcmL2#g@-upH30{Yp2!j&a4ZaWI5s2N_CzS$aCY1~bMu4bvTgsD61$+I5e&};>u;yg2QF*UC2q>*j9?dgyaFur+L4(Kj15tsUuyT_bL3AH2Z`jNmFy=^C2pLAKDflz-iSOQZj6Xq#C-j$>4Ke=N!}Xd$yY=&j03tSs{9jb;HS)*#J=;xo$}bt#Nysf>uEQnZr9ep{6FL_?v#ZC_os(bGf)(a0^u0`bx@+5%9kR*E`&&xpA|$ZgTvwHowJhCaHQxa#xL)np5dQyx^zppMDUV+W?_SvaPZbtG6)hgLh%Bt3cj+@3TrB~^qAttZR<*u_8X^93=#sz9;L0csYw|<sz63j#aZ#4{wt`8P@gHLhS%~+k3Y?@CUSlojL5MF%24kOZ*OlG<iiagjlsqD6?S7rUz(3|p9>Z0zQM~?jBE;5EAQpJ`V55^WtIS(OO?c_$2Z(8=YqTB<0Y~S?}-LC%|bQb*D0arA=`cpM(sp>223N^k8XEGPq!5N_ogP(L)z?>zA@U7yOA!A6^14tyy)$bHXt(;WX-rrll~xx{wl>J=mRQJ*`^T>%I_R}EE!J{YW_HNeTqA(+ULXkW2bg!pGug!prv9zd>@xmyAyuy;7+g1_4G>a0=NckC9cCVWWkp}Xxq_auLQVSQ_ysVPShQB(z4n9Ii)@ZhS}QrGJE-U!#`3+<^{z9LB6t8E9QSbVt*?xesPL<50ty>=Kv_8{>j=7ft6_S@<xb7mT3i_7ydIw{zh3Go@eJ{G6?0UB_<gyj+-`Km3F5jVyIa__7c16+5{Tc;4CideNKb1-h>Dx2IC?p$X(GjO&6crb@(`gSO(OxGr?}&x144D4PBR*P01tN1AZF0X}6X+%zF!lg3XEVs7R?AkNEuXYHK-$cdZrK3Yul?Q;;Fma`|wrbias|D(O}ywdVLb(5rT%*4X!*V~$~;MZ<B-1?5*V5=QNpd=s;)j*d3zKI8VgFGw_MO)GN?Y;X>X(05zj_*SvA0z^IiJA77J0;};hq!)y-o>O!CXw@%S`UH3(oPGzE8Y8IFg8@c*Q0<EFt(cIHIW;g8Fh1@jSwF`FUzQ9#Ee3pxo~-*fU*v$<6-7u)2_j~s>=bSy_^)8b5XP68nM;spK%SIu&;8HxAV4tIq%>BGfSBry+%@KN^@(r1QOn%`8@p|NE1hyEjA{$Fm;H@Oj~Jf~;NShUPafGfqt>R*j&=cm+qV20NTZexb3iB6kLaD;2u~#LV;M(0C;joF4nqm?VED%TYA0uW5>jaUH%fR)q5XH76RdSCHgh7ZcIr7c7%tXs{Sc=s;+w9&f3H!9o&^YNzjQZjFcPmi$_<kVJ{@i<jP_+xud~Pnh<(GO$RyP5WYcXY(cm+?UvBeHzkg7BQ(tB7{WS)3dxGWRp><GBTC&lE6^HU0CO9C`=d@_B*W<|%$uD*!Cq@7_U796>Gq64QBSMdc51pW2P+En9y#sW#`7>a=dOdo38eJ1Bv{fhHk7@jgU?W=4EqX<=3D2RxWm#<*pVP}v8v^@fM4!o1zDV%wKEaK2&5$mDBY-9IR|KvEj{1o3FL002xI?M?)!2{Ov&C?lZrRX<p)s*7yVXr3t6O_TD<hzZLBg@FeTsEz)!8iGE{ysayeg5Jd$w!C^`o%|anelE`T%Cb66?I;s{xa2;^roytLGVvaD~qUX<-0Lq9ErcdCN#wO1DpZX4U{-aR$i#ZaIcXILvzM=IM4?m*|Ykwb~aU*65btMj47QqscC?AFMj?E4X_O7qJPb_x%({Dp*N@aqpEEnXM=QW}iJkcg+FaK~X8yP1QD7T1_1Xy|bF4$A#1uQO70nQNLWl%(5`%>Rr5|E%sn1Iq~?x;VppwC*L}Tc3~D<xvzo1VOc&7F>{Rb1p9t^6t==D27)XKh(IusC4?Nlx71?Tq8V^`B;V2zt8A%vdkjZO9An?LO%>RJy9A3L?i0q}=5UN3;3wU4y~+pGlB&1sYuVddH@Mj!pJ1p5dDMGYG*tOm5%_A^^qIu)r9Y?hf{%QUX_k&=jYo(kg<caMA{Dctf@u%^H;;@<5@!2rz6wq|j4m94vviM%qpb>af%6>^Oeu5mC_7(|-}!YDXiI_Qcs)HUpR>{Ypi97tXmQk`(>;*zMoL5U52yjv6aPTe?Be=*1=UfZNo{P^{GgB-f2%fdcj-1lHbMZZc%r^Kh}|RMm+;2lUa@{CMBXNtae0bI=`bOpaT!I3wQkdD3UdwzbGA(s)%Qk`?GgqhOw!H6&sDMk^9?g_rgFw)Pg#tGT+>j~g>ikm2@Kso+6w;Bp|M?$oR|JqQd9nmRe%}*H-r5q<&A$k3`0~JnDOn=y1*1G2d>g^+Akz#3`lp+*6Wa1PUJ-ns*O?y(J&yD2-D0DMz12cDV*XU?7UJAXo`6X2uHQY&_H;|3H^egfxOU0JH+e%dCV#L?ywUm)FMF0T2%vHzG$SeHtKI*b)*%m7At>YqvG1K#E#Ij!}B02<53qpeme2D7cHlME3uVuK7V#c6GbHI8cp>Xxz`QYQi#rabK%J&5FSI$w1gS~254I2_OVV0f|^)*`sf_fQnvwg(f3A@sCSaPrLM>yOWv6?(fH?jT;4i}h%C#`7w01B3gDK`a0UM?5af4Baqb@GVSy^_vx#TQ9eY@sfn#$>&_{)0QPu;EHOQ-9(tIA!-i_$=Nl2cj$BH|s$LOzr_6cl+P)<h4m=%iPDt1wKjDL6ENe<9JZy^QPfKbEYyBm<T6SCSrl^G!@a#xf?MJ6iZtgOTp@qcCAUptT{Dc(&;iFPK5w61jovIy2K7t2(_X=40UASwcbN`VvD-OjA?e>IJ}mq)@NQ+YF9s)HyvJ1$$vpa0Nr6&C!iVc^zy<<cPD)dGY_T~KIPn@1vLIRq6m7_9*rKTvD1wfBR>%haxo0O36^S_>6SYAT~=Kb1#n*PMr^oQ=2{$SVu{>p|p(UCV)=bx<JQaDhvr+4?C>*_ymB<|f20hEe6p<#_D|M2#_g!l%uzbE3mhX9LJ;o1sU%S`;g#+BK9YAIa9)O!8C&v)1Af8EhcLESwU;hD}VI)ufF5kQIl!*Dlp?=63pT!^eP4;UV!veL76y^8p)b04<_dTMjXjz}!>er?qc_m^(u}_Av_Lm7L%TU+_lPTW}<5edNYNI?rQzHKv}*)JN)=mb$f%uX%NEc4i%nYo`F<RPR1M^G2rG32~e;y#i6?Iz6?+mG@J#sAr#i#j4A}0l|gRy=CkQmm_+^z<nZ86epQT%2Bo2VDdj|k5S+Je_Kh#d`^U#!P>)KSlhBgn$j%&t3!oUg>~>4JoporKLf~(j;cbmrQT}RjA{X;U%e;U1LEf)BF;8j8g7d^cGu#rn&cWMC?grC4YrDSW_qK-JsMmuKm0f>eVe`w<04S{;mTm!$>g8el6LjUq=KPz@)P}tw#M{YytLlY$$zm!r8zq^%uvuCo%oZ%f<~lvSm#L~G{zWVt7+TQW_RRRENVEb4CJ)nr{jJy7R)TLeNh*etj?ev-U8Xp%4Do2;t{D2x01d=-a*$|mu4Px<k^X)_o0rKJYh)d%{+0V!gH#SX$lh+(H<l80klXR2Fji{Iq1w~?FKXnmD8@U7(5OMyLu>Zc7*ZiD(K^d<>-rjle9MN{s|SzyuH0{A}amkVrrD#b+~GXmn&T}?O@29tiw5oQz`?O&w9;v3t-UdnwyJyyS*mH+O?|bR^z1Ga1pJYR>#PRwCsg9X)ZMf3}HCr6b~S49p2h$JW6Ti!0&ARi)lxDtst%#;r|F2-^Y)Ge_T4YQR&M1Gv0BbnHaQ!i>)|*ZW@sqGfvyc>QLWhw5%}!NLnB6?~J|zC=PL7)v?qKpGi;j_7&nt0Cnk)Xdb@+BH~#H>qHB2rWw2<V&5~=HflejHr>g=)Ipk#-s`Jwp|AaJ`wNB#+3F^jr7OpHy>tfT44a(*Frfp9T0!KP5I|K6j$nrQg-Aj>&Way;=<c*bRZ+VjR!-T$Ux47$laB}zs98palwhtU56MN9`6E$stu8Z?yFoe*UPR(w8aEs16`G7jX-Ez^HRU!(+|hlTjPCfL-V;)i@Ui)TY6(<LL^mF?4>lVYHP^uoxGE;Rwcys?6rORgKSoWe8VwSksp4*qOZA^GWUtbL@9ToYgFdz_m{SN@GgwJ20{|M8$eL>He|wGqgDT&l+7uU2mOK2Hc|nJBSVg^%#-5sIy|C<WQj136YmP9>e83jhJe_DMG4kWy#?Dj>Ww5?LcpJ!|vZ`guG}f1miLT&#XpRE5H5T1>%;)p|7Yro;ibzG(WN76b6l0{Lt*#-nn`QjSt<B(Z)k-ZrLFO~Gk9CbG56CEDf_vbb_g#?aq<kyDKGm=oj(r`^<*5!{QA}~=Cu>YbCo~rx*J;>a^&uhpW?op2R9?Wisu=KKc)S%Gw^WU3YBqMjP42hsVqy5bg$!kEtONLv?hWs_uX2Z9I|TpOY~EPJyAEWUkm21Gl!V_ncJdy_z7wv)kTF!60=eV&U6FCgh<q(+Q;uQo(=l?9&x_`+6F7#wVP+ZdXTwT;H<9GyTR2X;*Npq~)E~sfr;`beU3oL$MsVE_AT{n)9s<nhfm1CVPD&IerJYm!z)`s0%*z5O-X!^f*uuu4daaX_JB5|A56acjiU`~a8O4=3|LLAQK-svTo0c6aa&G2O=5cjd<fgCAlW6ByIJi}SFh+SD*;su4u;*W!GzUecBLsU%FtDKA@#@dJ<VG=J04Ua1pR2Fx5AbFY7=kxk$BDHHGWn>Vs-`Vk*zW6VgquPcyY11onq6Z)P=`la4i@R?KIz(0DFC+P{ZJJ+MZYK2_4UfydA+UavC&pxl>b!PJ0MLlFlO<llHSi0rAE*+wGP~p?d{9fp>nB37EBetffgX0*H!HmnlV_W7$l2E7jwpQW>lp)K3jsale{?Y1?)p70N7I2MGQ?pZa&4+WAtCj0zY|>Pz-s+$%^IY?%9a^ZiF^mG(l|H{{*1}9=!e4J6v@DRqk#yD5W*8|8!d%T2u!E{T4oQmQeb@n+{~;uTr0K*<5J~V;J;N(}=N1{P$1laqn*8_1!IoNRdbHVT8}I{a~@Ow;InZ#ig4Rkqykv?SQm8TF_8*__OnHNgb|><P5}k5xgfMr{pZWS!yotA+Vhdo9MOrby}gM-+!>pJN_zt>PHD2S0CJR=-4cOs0y1G|A64|R1}YRU>WNezQr4&=gB7Yo+JGG5v0B@|Al;tT0?)VMQ?&*?;-QNV#vxiIxVf02#)uMo0I!q|3?2p`KzuEGgUb*fwWvnJgG=KaWXWiina~ywZsI9$CmZqcWvzb4$Mq=uN%m+B0OsG=$GqprSmd9?~^1qUm(mF+npP{P2)xozICB@ZI4Cuj)A8rmPaU6LbrmJUPNcu!YxESnF-Q6NCs6_|Cavr6xXS0DUJaXumpVq{l@GYU^FOL&90`343DuQ*3@HP8yNmM5IGhdaR4V<JER*>*(n!felj4zu#a(GDyOO}6LU;Bd?T%D(ZmRYWQLkwjcBoZJi)ournadHd3p@(bz%H{d4e98ji;88ov&8*=%VhEwG2enoX6Jq$Eo?f#GCa>xpr*ZeB=f&of7!=Da<AwhZrNcW?UCRZQN_ZFb!v$;mBhZrH7ddswAKs!)mZYnp1imw67f|ttQJ0`-nD;pW6Mx@)=;KU8xd{FzZ=hyI>+j9Ys<Txd%{PyQF3Ud`T0Mdl{<SoYpAq)3>0+O_S7Ia@LE00k~0EZ%(|s^uf@mD_~Z42)pk7z#R}IP-nm&KZ-m6BufgNhC|PbtkGe6&<Jm);()yhZE8QYQUG4_<mXx9cS6OdeLIhB3ZFSQT})Cq_zIyegZP3YSh<_@Q4-DWi66G3!K85I!b%R~E2-kM@Vx!vF(0S5VmFDh<le?7STrhNp~Zj#b(Dr@S~bf)HbBeCB2z_s{YQAXD~3f2lP-Qm(AAV8S~l_Qz`;~D5DYL(r_vNcm`H2r-5j8s1`P`e+o+U5WKlEdwH;v-P=b<MhhC2J6~QXuG=$=kc)sp|LEVWd0Lh)G^V@cuX`FX03ja(aGy6~`$&G`<u!b?X;jeOasJ@wzJ-?K`#NF{S+=<Q>ID?HlIIEz_R+XMRVf(e!t+*UbY*j42-@sO(fyFEb_o;19(1wKBimw=->F#3}$U!MdspyfXOx~p0GJ$3JN?h(>vy(2x--sn$=k`%=gb4H@eoS*nR2{<PPof^Blz#o@v%CpCA?4DkC=!XlN^>yX$r164Scp#%6=#&Yh$STQLA2uy_#D?HooZ7xjWUXAIvH%#&@iI0oY)m9doI+2BHfX2JZiNuazYQR$S-JjRNMf{7E+=Z2q;_Jom49QKGHInR3{0J%za7eOSgBoVEGuIS0)Gon8SsKwR5yhO=Zk(i@2_R5v`R5GPf_@$tt5cu{>W>J9aG!1n4NL6AfeXGsF;F1_om%Tt6vrR25*eZl<lg`=R^z>Fo%A>l3j8Ci8}BflWkBi**QXU58hElOy~lrCp;4mHd#XDJBZ?T&AVb1*fIj2l&uXtE$r89ve|<xI>yn82{)XAIjG!#7ckRqqNCEQOF5+2x=6yyrihXE=2|86cw#t`MtxzGFVRq$p05+SM}SJq9{6ce6;vLYx*SZ@|i*zI0uVP{DI_9&E1E$0XJ%$9tTHP8}++(?sPsZxm8vycr-l@6pc9#!OCBzP(Mz=T`jT~GiDrA)L)2SrTM;4`e(qL##5NElOULC68(Yni&YXq!kmwh49)7Ryx7~j41##5<8BrFfoP>8(KP8WgJ8X$qiwTKpQ_Dc_zS5W(Y-4LQ3UG&JWi$s#Y~C889v1Y9ujp_G}aczcM;L+-4UwjEL$QA?v5eVs!umKUV+-tF$xeIoT|5+{PJ1I*DysDaCTQqSeC{V4OPMWz0kmL1oI1_<dF;Fqi7ejYt9i!aKuVw87$-rwY8d^*(7C^XkL~Qdyq_zAlNfCLfcIp8Sr!daN&<C`F%2{r(YR2@7e_c7Xjy_R~hazt`)T<1}f}Mh8~QwTO8tY=SCzXDO&*OHKYzXcXLEy8QXC5cA`n7@h{(nI7UP)OHri~$E}lcU`sPamp~D#zAR!jm$TvYNvI29XQF*Nd`$3W6}(vX2e~LP$i(4Y`k32IQz-T<CyL1ICnq05n1yH?_e*w;h1f(G%8b<-&xB7zW~eLLxklCDd#?HxE!EE|Z+`^+PEMk#o#Cb3>l)sb2P?oJNQs0=VM>Mv-FsBJzGfc(Z|woN0@4+5WkH|G)^uvtH}z}G$*TdTeeEm{Tp3QJRmD}}5b`2b4gS`IUH1G|&@$zf)Fmf81gd!-voQ(CDB4Cph``7)V|J_2Q^T%Bq|;l=xNDw$+-+PhO)7B9@&>xIz;-*K+nzhv#)4PQ4F9zd_t^%HLQ5gteNf?d2+F#>WtveXQ@i~!$07yOCXLR4rlbBZKD=4A{{K2D<Tx(xd^FDC5cvWOT|E0kV|k*Kc)A}gPt~QwR~dT$q0g72qrs`fzgmPy7>+j@ad0eRY=C4W3h3fS%DkRL&1*^#RS8+vB6ibW@T{Ng(nyx%W$T6riGZf>xA8PFnG`olY3F4{Ur9)kwzw0gdI(xIA)P<-D(R_sdB66<sB_{Od9ThP7xg;PC)n&mFNa{G^}}Xs4E<?1G#j@q69l7;agF9U(Ug11mKkO7s0u)ZA47L(agqmq?$kW$K$8MJS`Vg@9j1y6z7$~4!p>9?{;fLQWqJE|Gv=ZqOiOFHsSb^@J&AXVj}1*PNwa1lpwZ`pC9+P3Y@^kN-1oR4*1^NjNce-s85q>Y@l}??=G+g+DbV0zSl?m%npXIN@(CZU<f)Z`2u4Dh?;V%1qs?eyw9CVMg1*^<pJKa3K)c>b$S#B=p9Egpkm+BS!i!&!kN`qSKE3jowtg(p5JF<Pjyn>Ll{-@8t5D~7L7e5OYnYW*t1ekMv~7r#=?85gjPrYWVNs`FHXCw+7YA@rgupf{;bsXLU6q>DaFtbL9D7`wLU$M4Cc@PKR!=!%yE9MK^1%12l@LbSNb3`A@;ER$yC;2#Dux-do-@~7-~tX}HKAWvyE2s?$kI~j+y7Ev+Fs!fR(b&G50}Wy0?67kFkW5`#OzrFfWOv&(_}k>!GNH|a|hGqBg9im$GYpyqK#%*_9Z0^fSl<s5OJR*lz8(bo(akywB1=%MkNXc{#`3710m}Y8AXi>8)~l#IuUNxYMk_PRaU-(J`DwyJ2$TWYUdi3H_vAeSTdZYlb<8qT^<s~o+c<YLDr-ihA7k<*riihfR=Ys+gV<EC$Cg(x0Hqs9r<A#3oZpHQ)2~VXU8+oXHKhCw3gCmCg&uEe0&$*(j)7&YV(kR+)Zk({Ybx|6&BO^)-J=6o$XU|f$Ax6p_RGt7iAPDOHy{)SKM*O@pl(s_xnyk_j%8cntP^;%fc*$d3W{-YM5$(%B5uDzPqls>VMi`ZJQmf6}j~qXH?NSNWu2ye~NICfWRIRoq||vaML#i+at96fzsdbg8575Q4~f46~+8Se#8{+B}PpDWP{K4)l{7L{%SRyVdSJxYLH52C=pi#*99U)OR?;8@%ZA~CN*7XP1GXg%Xc0I2J$Zhoo6TWPqUCRcWwf{$CHry|06t>=}KBG(lGUvnhSc-{JF44M%+k&X=l(2pPhSqo)Duvo#y!I|Le7+Xna9YdX9C{uPEb+{-Z7|C>aLUIE3uppLh6;X1k3xrF;3*7efz-s01Z|di2Q4qd0fgZ!rUnjA?2mNerb-gv%iqWdRW|I3Vax9CC{Y7C=j%)>e=Jf>Wi(KuCSf=mA1j%19om=8(ni{R8-ypSB8ol5UUoFRDBFlFr>38B{~EQ=_X3tsc3a=zF%bK58+z;@^KrKj+m6hU^_<^>qIY)F}!Uo89nGoYXLam<>{@ki%mh+yGII{3;Mq=PzZAI03}W>!(F>k6$KSGN3QKbkdXmD<B_F5BkD}20@mRK*v~c`X$^5E@7EujzE>rTy`r#p$v(WAPn?Wpo`u@qfg9^FL>mJWjKl7T_?-fqA?E>hnw07`f}CMsz|T!0#VD8xyuNHrZ^zB=lNm!bnQ?;n*loSpD>Uy7zn2%noCzY*0+*m1vxCzwl+5eQ`mOJTBYR6$U%UB9-jvj*5FU~gtP(;z_2V|ni&AuEpsue(?&?X<Rl{0=pf4-C$8OGW;t~Fs?85aDYhs(k6qT09)bFb2noBik^JU{M2R-F%Z9u#&(zU4KeaNB2SwE@J!7~TG$uw6vOE%3EFRl_vo;S^Dr5*uQhfO;!lE7cY~nC5U-4{?3`7z74ySG?9BW?!8$=M~ta3iqVZterTCaps_5OzifZ=$O7O621-YfFP6X>cRh1{7Jn{o_5aDP3HRQuJXPI&BE&H0dX_FmIR2qeYER`mk)p6x26XcBG&pYZIj>mMnKW&iqk<NIEiKHRY^ek-3H%*%<#!MmZn2nXC!<53kygDcz~!VGWmm0Lb+1DN<W(2a?3V@lZg$1M>&nE}YB?2gVnE=)nDqJh)zV{mw>M5>?wmO#<)J`$&ONiR#LMKJ;G9aC>nZ3f8L7hwhtXDxlT?v1^;-4GCUG4~4MKLQB-1tauz0msqSDm1JNoyTR^F~D)Flwt0Vot3tQo*ZZ&#iI5t!r{V)_zG5#1L-7XnLKOVH$wX&k(-TsVEnU+*ivi3_K=`r=kA<K*i_fDkCyeSqwaH6o<1j;k*#2wOfY!3DA{nYM*!D;ijBlDNMS`Bl;Y0--RC4WWrR(DO1NmI$_sl19Uk%6&RsE~RU=7RMIC!J1a+VOIQGi;EN)GMJIBph-Th$1W-PGIT3SG;=Xj_xu9!$Y-CP2JR%T#zvD^$|%9TX0jQXk%g+m-8Sk@W}Q-NQTX#n?`L}|9XtQD=%F-$O{IJ1;Xglhd%2|^O?M4UzN)M>yE*{p7E;YJq~ph;Kt!)wJFHf^B(Jyy^_)Dl)+h;nhO`X$?c={BNG<l5nx=?t4niGda*`um=07uKh%L{Oee4m45xNI6G;67(-Eo?|s`v-3Py&7u~zS(FEWJe)YF)Z`$$#V${^q$(O1&nKab&|)2vQ$97B{S`iNTtKMiaTOO`^^pV0d~hb5#Em$YH1T~KQq6n}Y$xS&IH}#p5w8vG%N&0OeRYAMKIjMfW|%wH20%f6!5ykPxiDhYhldFln%O1QdHIrr({?PLdRdsr@KU;Hqewsl-Y+<410Iy-+C&*)e=8=uy(vt{qbT78gk+<6j(cOI{86U%liKw%Dk>aOy*qk3QlxnQv21fkS{>OVt=r=flHuME_`w_I0pPMihLkB{z#k01n2KJ(``|X)Bx26wowTniW5PtFc_6D@Vhog-kaK{AO-tJNPR+-5hTNz?T3fl&Z)i;5t{#qVkAMpvqzrJ?=MV?Xc+LhU?t53RGP^49)Go+A4APe7eeaYadp{hiat{jYm3Q{gjd65FpGj!D&JUxEyI+)UwXy3>)M1aDZFKII2vZeiG6{#~)19mhM}^3H$W*q>B^ZE)y0w-(YgH7(nSJ;-bJ`ZXs1wh(qFcQI*o?$dBULjlaj7W`T!m;(!Fx>VSUf}$ht0%m!3i7lUOK#g!mm*(dFDQfq>1v8fhg<q!ItfkJ}FFwgzD6s`s<9p)(W{+f-)}jlL{hHu~X{qf|4?~s~{%E#0t}!3D|pG_5swY5?~5_d&Sl%#&~KjUN|NZQ1X)`NSf%*k$P+VDN(VofJ=ovp{RkBH-ey7s6h}E4Eywbf0~Y`w8{rUgi-cyXAs1YciUI{&%m*<U_9<{FBPE!7%>zZ>>V&OD6E(4M<NY9{C<@P7~XJ3D&?t;9pUmT65-NJZO7eumt!H?RgKuDrDi7VU4AD@=nJq!Wdp3186eZ$=!5I^c0Ub!sH7Gapv=vbQ~<&L(<psJDpB5M9xuSFffA}Fn7H+9*ZXn6;|uE(NX}~HGB+RtISL60*rRUcUsYsXhoW~VP!ED@jJ%izhi3L;?6x{LGIZTk5t??uBJzaugEL7y?nO3(Nys_c9hRJ_TF`KH$f&|dhKLQBlvqm4wB2)D6ZAtY!J#+v3_o6%Cm*-!Vj##<^=7!Cc1sFml<6+lCZkFEa})wZoL(caH7M`(y827G1P;k<w5Eh**e^KoR7>v1m&@p+5J#`-Il=k-m#JTbT8ra0Ke4Vji$@+t4ii;DpI~D#>ql<j9K_Yv8YtygS<Vj}-5@sv+_hh(lbex)7Px}{M)Q286q-8c!G9Q$U3LPEd*wBI$bKu~7uw{^p%kVC;}kMB1VZN<9v%IpNOT*_2!A#wHK=m7vcZ4($5PgMLs_=irZ9u#YgeiX3h6f-9(5uTyJR<`wbPOmJW1&2>*5R_33$ugHzV)KpcPqsub2awrb1&RM^_GiH`H@A<(w~u3~`#xnMc~rLHihB6V<M;LwIEZR|t>KXg0PFtR#zevcNHz1QD5F>N5P$P_$f?%jevvZ)Dc42FEGwk+rt_7<trfG`P)gVeyIt00#o3XvUoc;Nz(-j`|}+@)}YeLTNx0>kuFpN9o#*j{8vk9h39LrlGX>nCr!|w@wg7)_EGc#4idE`8w1!CVOb&M*Dl%p2$Jew}9=~GkPs_0pt~pqy)VA+(gL%8R5%mLGS*%SPTC<DSqgvY>9CLtDsGy(jgaiEK*%a#|Snc8AHM8CSXK(n}5X_VX0JF-r>S^K5}qBc#HE>b-{1FCZ5h2&~STPosTR5fCsex0IZW-os1oRL3ezvI7lOBR@);+6L$<TB5<;&VQUwmP%03wH9W^{89Mi9B|5mS#ebM#Zdy>J5=<xe<U9v=3WYZt;YtWv#};x`CXIFS)4Cf%{L|lNVrN}ghKHV&8*<A(kmbhbbm_{uF_nF!NzY2wVM<k@h#3yKLuW<uF?PGxcf<8;&r^xY6Jr*&MG&1|sEIc7g;e_>(Z-m^;C79s08Q6O+6dN^oR)3blE}u<U28?4$pvlrs;@vh7U-d~@ZKjh^aXO*9^j9sT9AhK_sA^jZvycx0{k59N_WVLi~s#CX4>F)&{KTz93tgZ@IpN2ZwhnUpw47UKAlxsK8#>zfuHDg6t#FgeG{mRdY~1!Rncz(In{M=JD)(3LO3oEu4MuY{*;pHAoMt4<?%~5NIG*#Z3evN3#R9d%5UgPZA%cxn&L@}5YWkA^;1Ae0ztoNi)>1%4E~v46#i!$q+^MPDb3x#rVFqIi4XjsL|8Z(UlFt1hgb}`X>W1ztsrbva404hyV5~BLyDb^526@G*b_yzwocJ?Kv~!g7P5XaWH%GQ`(=(bbqmYN?Ww4535GA<81$5qJeF4QiIUeq454^I-Q=eu^gkQ4*{bzPcbGxQ%^)B5&HWU0f+$4_=|Btgv#r8bSn-Z$C$eIRNt_9?u>%j`j(sakBC6=&=q8AQ#@_|7P8ngld_RCYm#7GsO)d1}b|{4i;0Fjb>SRMkM_2hdpS)s1?X{s{+t6bkX4^;Jw#6VtB97S$RiF$=D?qvciS85%i+|o@X#7KwTr3k4mYD}4O0I`}GHZ(^V=s~sFw)%m#IKw{xL5*^P$+P(zN|&GOmP)<&rS?AG+_m0)PyY@e!D}1F`_PLuP8P$;Q9-<ycaTkOb-n5l;MmVAhSZZDh&DjaX0^ub28sr8Zxy~d>_{2!KG1P<5HVsACj`HFYw^#!NIW~KNt+mrr$HSoeLHQQ0f(!LtS}*{IYP|nH1LcA;l3);xYFLh+~l~HvO_QONnHVIm|OA0ht)**nnsw<GrR|7GSAPhuk7wYh#M=6T%J+4rcHy1znFFwGk4LJ7I|yQ;02e4&TN-JnlzA0PD?c{RR!pV6HE8B#+C=@0|M$m;zf>ob1h?i}{L0hX=_HFSxK^(x6C%j+!?^Iy^a3|3PqPg@$)R7w(X^35~zZzxFS-(Fsn3tRq&?LCCqACvq4#i*Nyk)H_=Rg^+A+k|H4W(xkWttz}1x{_Ansc27Uf+zX*+1vwQGq;|-Im3_Z|72io!_-7I9Sn+}-?|<s5NkZUuLSCk}JULNe&hLLlcf8@#=yQu{9R3CA8Ag~;aH5AlF?$zW&By#178;C*2l<bSS?po!l}13=eMU7T0F!$M{Z}v_XF^UB%GFw)GjTC@%!T!JSXPGA@E8sa|B>r#J&3MsY%+s!F6kWylq%pjs@9TyjaX-*q<gix{;fh~d5v&OK(?0ZjlhmTAKlR(Xjr$KjcKV4qTr8IHRw{9^*qeZtis9YOfhnKW1g8lR9Q3NJVlvE<)2$@$tT&oFN2xfSJ7Nd&2Ci<2Xr$wu^_HQ!lzT*6^KsR;s*f)(BK&pWYc}q!e8s{AiQdJ(q~Cd89Tn?hj>SXFW8Y{v0+%1W*zH?)bs6yQLN&7-!Ra2nefs-^Ajvu^iZJ0grOG6iIkErq9uqrAtgx+eJUKkK^o#!7t7;YE6rvvEC2aEiSv8k7$Efb?zPI@s$6y)0T0_bJSawZGRg_{7lGxzW!+*pA=qQo^t2Sp#lc-P>1&6Ycn6L}eQ7YHtWdKou12Zg1~n`qO_4VL|Ck}DxP!_1UVSFo-{Jyai*PZfd~|F<TmQR`kf*`b-$b>x2b??x_<=*8aG{vg)o8cVE@d}0sNhvd7MRsFiww_ghv#&Q+f+}H76!9@4RUs?;DzQ#)cJ2V=5|#GfOqMgblf->Hvyd`TkTYclq|ZE6To4qz3QVpefc2;fnpWGl_1gR$81O?E0CH|^8dSO$B?N43HA8;Z4}T1Nugd41m-+py|d{r-IM4t)g2V^f}Xwjs9$GWxf{xAG3BXnr@<rFA>`w55IU09t2R5IK1vpDl`e2fb;x|lMiF2d7+dCC_75qJ+s#Ph-{H{$_ZMvpzNw%2=p)!OsVTx1k~ng(knW5f<BBjaleXaVh56LOjPF6n)`krRbO9-xj8BtFTf{of`lN7P2GXRTua-n1%dTWa9pQhZJMqfRkprX?wREI1t23TmMgNq5Kk3`Ibpx5v6960V0}A~mP=nyIWH#oMCqerX#($Y~UaI8VUt2%TIsSsGUUgnz`xuy}i=EbT?L6Li!?shxur2H96Uj+LIi<9%KpVg^Ye{SHwjcYHmbnYDGPB|5_tsHfCsO2#j-?OQ<lWoi&SJRotK?u5mxA?_YA?k#b)=lCIrv94rT~)6A;E9FlfTcK#GsJzsIF<^c7?LzGvks?0pP}4d~fH*w>!ad&5?wASULq54T7*`sgux}Q6`VxS*I9BnRyzJ7JiO=mj=QT8uFbch%fG*Z)#r{;lkOb!|@PRw46j=pDA1HY(R6!Rxtm$D6fU)L&OWWiDwr>HYn7DW2Kno5FL3iKz!2!q)#ldcvtgHf9WU`CY?fbkg4kh7Y+teZT50MW!Tm0tC7T)XfS4G#ZlMDKjDA_Vv5JQ4xRh(^ov(yqwC-brSx#!<r>fp4CNz&LP;69;Auo?im=-qj%7hyi15J(L=cW=$A~orEGQ<+l?|~Bf&i<9f#8vU?1v{Q9jiQff+m8nG{!2K|If)0n_tj<7Ax<+GYwUG{%-x^&RNqo*$zz%D0f!<veC=bIZ_&*Ym2qzZE%CS=jkglR+Y*~K`A!$N&<guk3lF$gG-3$i$W)6$~G$D=acuq1UKNMwV^fLQEHh3JNwuaF3SiSHM<$ErZ(?!0l_?%i}#OZaLi0X#e87%c>q<a{>ETT2rrLaxvKwxYcS#XW%)|lN<_rvtobdcyK{dZ*}qUq+v8WC=|aw%ppAlzW$<G&@}MMx)>}KGE2Gv$k)Z5_|5_DjCEPSXO4lR~?pUQo<rc?>?lrpRp$25{+DJ=%4?gpnJTi3UrEl=gJSP}H7VDnG)twr!jT>XXMtym-l4!H~t==Hv(kiZLa%IdPxEm~uvSEWpaTk#7E^jjNS{XDC+zHflHE~Dd9jLXH-p|nbLdMA<g6LdWV=Wn8XZ~j*I&+Xa_6Yux_dMTAZ+yt*{at0$=eE22x6=Kd^@Qpj{s!)(kp1F@m)N&>tM@2f1}BDS@m8v6OPLZpxB4ApIS`$x9t76<)}^Ke9mXW`pHIqcEQNH8MIhvqJ<8|1LXi=$lc_k>YriMTxH0gdhXk)HoipK!G9@(3l#7xn36wyedg=Tf3@-EmL`o3XVbF?TqA8!B)3FwC(5&hfiq&5IBA1A7W1YO!g&)PU=O?CV<L-UMH7#W4l!55Rt>Z7B%sjg2nD@jq1Y(lER)oLsV*G*#UV)B<)<~|~D}Cp~;eiO!0a1F)Ck9n6L1?qaq(9#evyDXup&V#=fVD86jz$m;9y!ndo;j@$qBlXb`$-?pI07i6+5!R|G!?c32t)WCx6*(f%$JqILqdYcFd9V0Jwm9EWKk3P1bGSDu+2+YM>bx7mDggh_*7Uqu7MsLoyxC773<KW0Q&6;*z8$fr}J;98oHD_;v%Gxks0e_uK3LMJETyICyZiBNMOkB%Ki<+VWv@1xb00KKGrH;MJ-J%5KMwL%cJgp+p3pK0OV0A<66fEv>bcyEC&qAI+Cf-rq$IZC=fFbP`bC`gavmg6*?hW@2qA)0a`LzjR4f%u-(3Flop}B&;U+-6?eZfl~XZqVVFeet_$Nv?S3p)#W@{z=Tz=e_~>+y)HaGl=Dp&b+0&?>bvBiHEw^rtwM6gLsh*M4RBESgDKw;qTxrTwGAAS_zHS0OT8qrN;9nI;EN7<~`;7a+pyTs~DwY_}>19njfW1vqNCEikL(jl`P*ad3u29+90mU-zi{=Jcbs7Lb^Tc>R9R1#I{j7WVVKO-PD_mR%2Pmim(DkJR4l(j8AYomw^%Zqf!wb<!;i*~i<J`GBz9dcT3A462Y;M#lR^3id1GDZgN3WwoO(}sa14`_y`s3A)1&Y6ixriVu$PWk$;x60n0&#7fpHa@g?hNs7$w9xL7zr^%Lxpc)LEO@%uGJ|t(LRon*+v8_wo(A8Ll<yh#z%~haoXXZeez>JjYWCzi137n8z28)VP?`-(fCZkzQ`s{uY-)n?syyRo^M<(Bv5e}Bt%E-X&vk;!}(5teTZswIyrRe+<s%YCSNo`<=!nat+oErw!8(U!Q$W&ELL=e@(_$iW4>8%C9Z6Y^!XXq<5Z1^kmQFY9SbR-)5+WbLwzNk^MNa_&WN=_7#-I!bfO#vk3|J&5`?TujHCgzMkH`ynQggdx{FX}OM!>@86(RB39xatB7s@+7h}S?I$9v20Ws=B+dcRVL@c>gh6^3!8Lg0^)=S(fBC+DbM)cx=L@&YMg@viVSFuKz<<?C8w!>e3r1j;z`%WhRIc3#UC`xsu*iaM9*8@_S!*M3Imuv>Y9bE&e+A0bFW_)q}yM<LSESCz=2AM<2VMndu9S=G^koIpzyl%kBK0QU;KDaFW0}{1&Q^U*25c?oifZ`a9(Xhv_oMpB{XC=vkOmHIR@?QGIspxWTcE}nhFtJ0j%Y@L(-3F2bnO?5Zf85dccaF`K#{Iw4X{e+#5)7c;(`R=RSJHBGwArF!i5M(8WhmyKaXWv3hI+D|<+R<tRLG_ZG@y0r89lk_2Sz$9$2QSov8<1LXLUA+`0S=vy>Ef%{=%qt$Dwe=2J0x8D5|)n^;2dMLY1tBU6voN%c_jB3roUzw;V>u^pw=dnx`1iGKRXTQ-GBkw)zp;5U!?GMPkP}cOU&``O$D=#6=A+W3L8ms2xYp;NkrRBAT^{Zd~U}BT4}Rf)uM<uu}4JgS}NKvmf@l&oGD}-6wG>y{pP*T4t?h#}AT&gJJu_iqkoo&t<bsmfYz)n{&}6>}Di3AZ4>PsZiPxywQu?iEZJL{=|Crsx72@{=d{WnZGX`F_({Tj{sUB09HOz%Zve{>VjsCr<t`3mNQ3vY0n{A(!4Wi8ora?rnnur6tBmugpm79P3Ym9C!uUgJ?bl(3V&Lt*xmL>y`=!Q47w_RU)gjW5&;~DT14u$+)CbZO=++zu)<akO_jTV^?nK_;75Urlg9!v^zn)%I(mSAG!9Ww$X<a7jB%O=cA9Nz23OthW7?XI=E+{9%TGv>mN_r;%G&)1OAzKRai)p?x8(4AAp}d`KZ{tvL@jBc5%#G7baCc1hKL7*UV06}btm0x)o<JEpVEPKPv}7O!g#OhUMTH6#k|-wZ;qMxqj{MY)l<p{Kv0$s=B*1j2-r>}CZC*m%||c%mi5=&CO=pF<m<k^R{C&aQe?5IX(t7SN+q{zZ~=q+7LVFtX0F+hSR<xvtJSH|*-7G<1aPZ5b+@_v5O-;csQWYx8)y0MiUz9q9Ws6JYRE<iS;0*Y!<F&%0{h-fQ&*AO0)Ue^SQ`{>TEH;xjDwKP33}}~QTp*9$|s<HmorrX+J~I%7Y0*CSAm2NKrG=-2o4HG@upQ&5@1*-#W}sG*08I0mC4BeDPK7Fk1a61nh=h_L5Oh)-r^3J_O$Y8a$YiEJrKI1td!dM4d>`JfJSsq=(2Mbu$OOk6D(G3Lawt)vg7LA-t-}2rhqgji`mo=pWZ#SQTc!~cwnOrQ^DzbS>@J5zD)S>lwHiyV_%|b6hk$<uB-!%P0gXpuffI?co+w_RINWAI!o9FomVpYO6{O}SCX+HtXDbQZ<hR=9n>xf{iO;=!qZc0A1d^o>Q8dqbpOUpQ;>nM&i)!n%$1O(4JgoSz(QcFiF+rELcopyV#BlOSJYQ?TTKrmaIIGh%u+GJKgJd)01Fj?f8|}D%fq_^pCZtIW=9DD)zQ)^ES{qPH8M|VpP9fn%r6$t3_~E)P-utb4nAdMyZ7;I9L3AO^a#an&Ux4d8q9>NzQKl2ACfrl#|QCc3#JP#m(6232+Vtl1!dqX)2q_t7(PhAL`nDk&?O{f4UEYHXReqOWZ)-|BMg|Xv5&5VlOPMpFh7#CM*}KVz!+Y$#Q{oPuJUA-SxseRa6rKqN|rK)$;s)XxgQ1IW}p^F=1RMH$N6>{WoCqrEI1zB9L@j^X0F0D4gEA7;=giqX_o{B+4!=OP8IdnoxipC+cs#G@%3{p;?q?ji9m5l5J)*EqHvYToLkdbCj1IR8u>_|g&e0#o6kUkdH`{|Sq-8|$*K*ifPz?-4vi^>{6<?`7K;MtHF|RUIY4W<bOz>3iYGDsRFn(ovx4)Zf$bV{a(nx(Mqa=-(HGl@XTAa&*ttm24h<`0&q~HJE?Z^UXrQO?b@H9GUVKamdvC>>h%`vySK5de4yqz=!?kGw3}M|yY^hrY(*M;hqRYs9+U~<*PYJ-m>}|U<7%4ChQ8-ybHH*dStxLuq`@B}9_s5$xN|{!NFagj|hb{y-Z?0Zo(Z0DL<f0I{)dg#iO>|*qu~d_ZCL}w040llK%!0{STlve1(I&wyYi-D93K3;PZ?7~@o-#>Cf=<bmsuuD315*WKZU&%R+VcwNVvqTOSZePSUe{bg2zbVCND1{;FJQCz*>$5=`Jt|P-UZ<EU)2Pm4tV=*`vzwtTMv{+8{4*z_30;F1~|wmsEN4}w>eU$NK^soesgg{Hzk~yIa4pyDz$anYhD$`TWKcJjbLP_M+w!4BICvFxX})x<$4$7c=6evw__p%C5o@$HFPvoIr*?96haxz^{GFUn>D@R5#A*D^H8-HTrWuFR^s23bb6}M1#%vr*hF9suK>da@_(-4X_@UJ%P%Jk&_@J30otSn;SfFp96fNQL~Fq5zN`;sJQ!6lPN?1Gh|v?v5>_-+RdHYr%0a4I8=f`%q1?-6n4No@Jyr;3*uZF<H}X-z(d^|Am#ThF4qEtgW-}Z&?45{ZjH>6lh_~0yFQ`-<{OQ;fK0-@*%^hSAW6l3J`zTagbJjbhPB1C<hyK{=Xo*qnPFk>|xa_O0r!N|)kjxOQ1XJ=$NngI0x>%53vl?HPF`CRxIcO#`HXR7gdL|43R893^5hkGJ#+0EGPF$*?#pdy#|K<d!7_t@ElzSuqC@4dUq)rvk>=c9{!ji?IdCkeN=dH-04NuZK9!pr)*j<=Cf(TE|5sormdRz04$N3-UX~ntHLv=SBVS|tz$BoT})rtSl<zMZ05cVQ}<C$b$*qewZ@39BY)6NShRDcxto20Io3FEWePMACSr^zH@Q;NS(L1$MHN?qyP5yh_a`7!9p3rYYT23;w{P|FCgy?79`G29D*@uHPIz`?Np+s}apY4yiG%tByjU9p$&gxa1~5S!>cjS#J8o*uD;SIK%k)JAFcY_O;zZ}H^Yk5<0b=GoB>?oi=;uIol-Q(F)`MYhZhhRPk_U&Sq^H7YV@cWoJqD}(gECHmWA;XYa-+8IJyfLdAB$ZA50B>yc(nVx(pI$2unSX&KnHPbLi89LqP5k@c!oPEgG|2e@8fqj%O&9jy@VR=_e8xGL=mOgDxT>mQP+w@-MT$fI2Op8rTR&t}Zoi}_rq6~808xjTW@p|cmO=*d(z}Lnpu|_Kz<RuJ&F+#Ur<QFer%+WZ^3%PVcG4qQ;FkA?)!no_275M4;Q0R)ye(@QjES=bF3DY7DHI0U=TJtEM)fekjXK>Fy7)YYalRPy8kPM-=n(#O!;voO%!w)Jxb2A_{lhty<;coqjU(-)1Vv?OKu7<d!P_Eur!`XOMx@vgtmcqh09Z1)4Dxacc_d%8wbOrnD7`6;TpjAgb=1*TBm1L>g1C%D+7!MahH}VO?uph9;{@E5w=~!B6!R+M@bZ!2`H)>aQ<I!=EfIor-dMu{&S3k>vt7o^8F<~-Utp4Fw5<Clmh=A5_0fa1z;ZCH;)X1}ZFser9p(y_d6nws-qOH#IfK>}V`CDN<4@)ewoD~fx*~*C;PAUZ0L|=`ErZ|Onfr+g@>>}Ex+SxYxeMzc1_1Ha>{WAwJNkUr4Gd))JHHuUgF3xsrpH(>#%ma_y`NZIAVH`Pu_OR{`9683<YNLWkszWskVPu<!e{{b1zCe8oQu6P3V;@h;6%Z6iW5r^`#y!l~E{sfu3HZV(U$V;u(1_{KqrUfDBFgLOQq~XnN>R$0s34H2?(HYHB*TcO{K?Rh@AN?ghK1q^XEsnn&SkAr2L~Yvl|5~}{{@r|nNl_kBZNS66in%RK67!fqT|4f%rUW_bF<#znVfv7;m)}o*FhGB<Ct}KsJe9#9o<RXjDCB`&3$sf#MQ&xv1O@j=3NapcRk=E;;znW$Q70<Pyvx$F`FxY2KbSY<K+Rf+{3&hv&MQ<Z;fu?V-dLJ$8Yuz6m@eE4SuwMzsXtRiIK0{6Uke-Pd*LU2cV!+)#+_a*_GF%zLe)Exiy`>20EI{uTjV9jFO*g3-0+t9AFN8>^>A;z>?St%L9mALYHO?_oa+3$e4GGy?ilPwfRAjj6V@N#9>UB(&F#Xg(@1&&TdGpYmX*nbZOvy3ktS2Zrp)Ww`yUQQM1VB&lH4lW(Lr7UN;PYS}w&Q*m4lNzmtM$$7xMb-KS2sz+?DqybIZkq+RfY@G-&8`bJ|z-+Y$#V9s;);4~PgHIEp>fag!A@^rDz>M-hF0v7d^PR<cuGx{TaUcxDhW=Cg4ON2s6jHH`VD-ausB1_p>b^e*+3`XUT;&keV+&IKI69BmO7J(4pwE^3WvcSv2smid?i0%=VT|?~*<3Ce0+V6pJ<YCx!A7NV8lOco$c-&5f<OjiZMS505op=y1m{H@VnYld(7rybCqqaLnH{7?t_g@pw(*tMi*kY-xp^awmkyv}a_;h#a&l4!-I2Go|b<%kJX;9(T7Z!*NxTcq>1h|_~UL&-{2VFK!9aujy6}7E52qj6bW$C&sodd@9G1=hFphh|Ku~xY9h~Hf=iibV}(x(AvBy%*-0Ll0KWz&%Ww{HeSngcfFL5!8~BQA|PBY<%KF>@RNZn)WI_b+>-kN%?4)X1$7o)Az@;{75YdH+*AB`IkVz^G;{Da=C>G?t>Ld{WX<2ZZy3XdXru3Q!#c@$Wd|Me#}lj+5y{GT%`v)&+|&UXAiEYlI42iX|eLg{Itktr{6OuIV0<qp@WxMNPE5ZG(&`qdsS4l=WhKheDx!?uH}~39>HAZy?&RTb;^_Q9_yQXN+&_EQZ<x6Cy)XaP5#|XKajYM(heCaFF8C!)52FF&tTDxrlP1p)O$fXR7KJSQfrX+LEv*7L$PNSytO4#yKRdM}14NdAn(^?}QllMkm|WF(*qpk6MV~)A+K1>vkG@-CYNHAChJ(p`bT0;rIJ1`gnMQVtpjlZaj_Iub=sPfWZ_koxG!bLfsZdW3frB%iv!mDLOJX&8cb-aT&4WyNXAP3V4<&hO`1zCyj~UbAs>nFxt^S3c%ghtoLAswO*Fe?X6R$-@GpjpjS2Y@{$-d_^w5?*+fdo`EsrqNO2D5gAW<CJTR*CHzu3*QK-6*0laj{DMIYub8`u#4N?|r3HJT&Vr2kb`q>#gHbFcfD3>3js{@0pA-}DnZBpsxgmXDu8FB}OnF^mIDb^w7JWFS^E7!H{uKEhuiUlLeGgf?wM_3X^KMg288cAi3N+gh~wrfCuOuq*QUW;~UW=w)svID3>X@2g8iz2_a9_w^t67MWvQiCxIzkM&|O@XeNOaA3i^8jNm?3Yl0u28EugcO{ran9M#GM6tsS4VfMrrUP7R`>SIVx)H$!7wSu<&Rgw8LneVCz{=)$*FQaFkw`0fKU#Flz<kdb9EK}m;}$w+hXS0Dztd+jfTW9JUakg;NjLdqgsFEjg3r35dCib&0iR!LX`~h9tH<S{`3O*yj?{xqPxry3jq`IhHxH5$8e!g8T>C%kq%0c@Bh^b4m0-Du+v0sdgqz5N|}Vin?h?E%0Q6jHF-FzNQZMcvr6%<@i=LNCS;ESI7PT@FsLQRQkHVgt2G{3-Fkf)ap^xvi-vNACN5$aJ)O!oeD#w<W@#*V1X_i3J#v0JYM}&&IO(V5p?d(`QI=PV*>t*Jdqql#KQ9rp@EjcQd(X^7;sua0l2!HY6E1eGZUf{>ICizYI{}SbWbM{oi$c*e`Fh!BM{4@ePeBipck)4NH1(+EVlx@vt#fa#i)N(`=6gOMtzC{b{ewZe%P-l+M9R@^NVB;;Ww--_QT)kn;A_dAB0u6FIKO?a_Q?u4nD^%;t?nJvP{tHg7?i8u{ftJg5no#1J#}bd0lSbYo7J%k=agcvL`o-s=?K`iS;n&Y{EoVfo@p}sStW3WDbxyNenPmRGx(XPhlHv&{W9(QYui~a0Qq1(ArjckdX-!ojUL_W>t-i#l|;S>XkJT#Zv)@Q&8=#XG|)g%M00B>^tXwUQs}&!f*6W94Q5F$7nPGz>@dO}okt&%5_%_E?i@17dJy}Mp%nWJTDeAalXH-k(+3R6beXwWSV%@prVVuPK>3fANHE?H(x=AS*Pp2OcawC>%f8G*boUG23Q9#_VP)oUE+ro_y{$m;bi}*Dxrou_{6?+8Kc(?c_;5!Pi~o|W0CPRsI|1)(!1(1l!Rgy6FwJmR-V_;nSd}ltP$<k}=HnzRoefDs1MGP_5IU*<$ddPAViS-^3<7656ZDV7U<42b!I2UqW8iY{t*O^EKvmi<lKlbGXens*s^BZ#6AzGl9ajF2`g1x^uI^`z(&u~^XcXnCF#|d?rhfFSp=eMIa4ZfYmuOcskmxt(J9RM<UL5@J?1d4@^})53+7uKu!^LK5Sfeizg<IQMvBz@RtOBO5G=B^9IrQtUggJhb9wg4HM#qowbf2339{*j*e72Y*GwZ{pt{nS2S1wk~6po<KSL>~b3PAz|t5otjdCJ0}l$r^O5?eZ48XJz9x5dBMpCppX4AYK{RQGs{k+rBuLGJSWoRH8nKx8K1`->Q{&W~%$vY?^7c={e4l0L@CeiC-#y`XY4G-(k*w{D%KpuCPgtH1EyqPy<QC8hjt_84^uLUu9$0E(%S&KE2DDj!^*F=FMX*beT>GCThNc)NdBT8d*}i!}bBe`Z6Jpc{th62C~X<PSK{PW-Q$6b;}C4xQsEmq2w#biqN%WIbOjS|xGjq9vOt=Zkzi#A&X9mI`->pkc=n*PKJGRCZ4PCZzI~?m6CvkmwoXnxzF^GA<1Gs7!0ZiV{4@Gy!ATs2rL}40y2kxz$}K9BSbRVlt%<EO`hwsea}`935~|eu{?T`?qN6EY`r4JG)iNNnJA`r8NWATTj`|!ps>cseQnbB08T9#YxSZ6AGp+xN!3d8L<o?U{X`cq2644M)izp^PkL!R#;pc4-5<wc2z<sTtyExh+(9mdtA;W0f<K88a>u|5!wOr6e$yfXz81U`NtXaNaVjtqS}b4gfp>M-m03GJmJf;58!IK=!ysVCPAgu>5T8{T>q&^smWnj>GhxS@*T0A$G{7X8lv|}SSaK0)Toa5MC9w=m$=PEL~uNKe8S~M#_S}yx<b*{KK)zwRB2)ljF8nES$L%u*ziBB?y7qf&odH}y1=MejWfk3kTCelw2;;CGt&+CAeNOsMxGo4weGM7@E0tSwd2YVz=df13C6?(a}S5kLB*>!7l^wa;sJ7TvG81fL0t3CGigvFP_}|ooKx~~oj!o`PUn8dux68N4=L(VnaxEXK^-tmj5-IpwolekhN|#g$dG+mqy^b!{U1_p!>9jg5(#^hFnT#TCWjksFx1kkog(>{S0@fk{>c1qc~ZzY5XkB3*)AWKqLb!_k<v=RkkTX%33t%ZsNcpQ8U^VpQmt<Rlh`fIx(`6fkyK;b3m}D;rjjJhE8z2S>}5??`AyMi_06#0ZnPz_n|cWXLjyHk^YS?t-^(4S7-@x^pG!hd;i6gs!C}J@r6M(rYayBFn-@yEptvKaUz`qQW`kh<yCcl=XaWJ3!UsMa+lnOF-*Z@kjirxLpqf^aGZo6Clk!G!IZUS~V!I^RWW*2SlMW$kL8C=!5`G1}Mv>t$Q~rDh7S_nPhax&wg)TYV6H|%;m^WVsWICV!)6}19I|c6mW68`30dR&CLWiI(l<90jK*6R}0!g@_<1nlaE^~bSqB3`370vTN4^<gbeUrsj;hcLL`flb}lggm7QV!ZzVvfyHtp;rFgK-NTPrS-kF{_o#mq`3xVs*Xq;oeR+4Z=bOv4U?|&{A>3g)7+jL?~+5EeUCVP}SD9#A46JRt*hJMO>fA0ePR^PZM@^BMo(%*f95v2}4y#1Ot5!TO}e3803BhSv<+c_v<%1U9Oj;4cvhv9sWgZrueEwFeWa0wRJsBorLH1P2%L!i0bVW(1`CY`qc2JzbhSh*cyIAlB9)bL6|@lB;@UCJV9S|%}SMeoiOfa`V5F7&Q1T(B#oO*Vu{~1ZhEh4*oRGv(y%N%1}u}&7KNqbfO;@pPe0}@j2hA(%y47i_E|Jlq?vGWiWw7##0$uk#?ZZ!m|G7tfNh{Hkdeuk2onGJp^+j>mN+z`=*!S2&_8pj$iC37amGzrWaWBI$sq|FP*fp!)U;(U3;DHFkVU2Y;(VheSmlt@zZhdQWK(iWr`e|hyoT;H^gX#1@l8o!jIiXzq7%(&_L%8>@~#u!2SedEXl$3U5FlC>H|gUA^e+f)cZ^ex0nw>C4lcm>H^6|t4_DcIFF}I0^!S?|dz~##)*}R`yL_n%ZxW|ch?0hKic6drQM8u9mp&O=`OisitraNwJkdTB{(o>U<Cy#|vghQ7eRo*~Nb)Vikvy{wAuop9psyp~MFoK?XlHpX?qk&Yb~&XTkPNNoL}2)JKT~IN2hpAKv<0XUGZ5I%*n|RWIuVcVAqA0r2e1ik*=Q9V;Z4hNhJWYqWwbNcyq%Z$%U`hB3%{fPTCTvr{+zHfI_LIQ*JqLO?mX}GHEY*PPMreDx;jWCo9og$Ka4{4fams-#BCR!+5l|vRBVtk`?+DAhVjY$64Siie>dnuC0Z>Nm!g|jViCV)eTx@0rp&JQLpxPF^3aT1N}YVS=ZzGK-E1cEt|ZCu3{PMX-+YHZ@N#ZPNQ4*C&w*r0A=heHL{t`4bqDZ{^BC#3ULAI=u4zGS??U-;9RV?fLMYv;K>bz{+I|ZNj#xv&DtyBwiWv}Y@Y5+{ySlZ^hKHunPqpJ7S>?qElpT_cs9ViTUgS2hB9Sr`6qO%O9-}I#Q!iBSKCh6-H;eRopT50s9|m(cFNU0=7_A#3qctMjflBcmGC909k2?E6_fva-dxo9HY$O>!gRliK(bNtI-ILb!4U&#1Gz>$s!Mk(>gXDuV9VQOD2L3mzE;uyus_1`~hsHmW-W&U80URtqVW4^UBh}B8*D>Z~xMUZ%QFEXS-kn~7>lB4dA>&ouoVw*>$Z;&1o7}yw1fqk&4Cakq3|R4m8g8{;R{VgS+5A448kVd~Qn8F?ZFv6??`uqyRq}nNCQ64sU3x?ssM%#;)HJgbRhB8|rKo#x*ng9MCNHutDT*is_v?jf(;4G(-sft=knfIoE8Wsv^1_l0VV3x<iMrLz6zFRxrW^6_JjG!_)Nl$}tu^(0xI)SEpG$G){sme?1|!?1mHp_GSDJjBn#w~@H#x|~Gx#t}zIZph^@G@ROT19Zabc(!>csD$$b8REF1%ebMcP04p5LU5tOceeqfX*zeD{@S7Jgu-{vXc(hkssBgd9c%AY@f2#NQ$P>)L~@0$-WzaA&9_kz<1>4Kglc23fjKl_IUIK$K5z>wx_6ZEcTL`Oo2rzq1kfTDZ{rJreZ3^kmTk(Z(TEMG8=GkE3SE*%m>7G<U+0#5W1*;n;OZ|3zdc>M3O(Xzz7H#U$Z<w9@dQ&4a8KjZUqw7+r#{9oVef&nlZxS&};yu^F*!Kur$Rg76`w4+e|qart2R_|<$h%2e|*6iA&PW{F>$)s&jsaJMM=Jd~z#KKf`5;yeFI3{Kb!w_~T$Yb7l85l~LfPd4=8TR-<|`Ik1@&v5!e7>hDjuHY~aSjAw0%E;mZING@i15j#k;e<XKaPk`!r(y_0NU$uIUkLdJ`0w0(pkt5fn~pxpc&AE`A>a}G95U?lM|TdS$94N=xk(+RP~K>I-W$qK#{KeF9$m<lxsYM%3_9Jyc5-?V->59m5z6)30C(?vx43b==l%CBjZ)Ki)N2s58EtnsGl5#~_D}a97zU%axvb-Z#;Lx&@khD7Ju!SkY!J+_$CPI=Xdze-X~Q;DKz%f{m`|fA>YTN|FT^B``}Rn6+AeUg{{Ee4OtzLox8Ku$t=>MEVm6#1b3EO}GSWd`#2%He4t+zTQa420dbD=V#fxh-<0>oVm|#GPVZf6jylM{6be0DT^MnSK#942a9T#!`R~l%#vf3i@x!M2#A|T3EM=3hR0jFtdT4m$YrLI^e6FEx0T02ClxkSYANS-=?dQklp;&lFeu2`5ecDBOsAw*zuz-V(q*;A6%-^iTyJEg!0tgfz(M<E=>V2r<Kd<jZS(n!w&0*HMJAluw@rN|q?)?gqp>Q|7xADR1;tib4N$#)0!&X&&IT|^rpOT^9!QfwZHL90ik=DADg^Pri>g&l{0i;<v`knj(c1KuUO^xTVhG&h{MtFaGAul6$N3rS)1_Xg$ZNr+s}Vga50+@`<t0~(n+RcA0xc5dYpIYk(#Bj5>CMyfQSNQ_j8UK%`MWDN1LN#|7si69GbHbYek{==v#pNm#*WPi21h-?iXF%L$$%N0EynhDjfuCFN0b%hITggM<YhwFG99&z7=bB{hd0f#SIR6>tdP}4oYhZu3)^gC!!#wE~1{l2n^fmt^av7H}E!{I%g@|$`0-}5%%xvy~bUxd$M>0LZ)LB>5uxJNxcMEVq`*t8f>?oj`?Y1BgubDR(xl@E<{^Xk=60zFU#LR@>FXZjZi@on7okgH6?1@M@pri%@E(yY=abai;XCoW%;Zh^lWUnp1<wo1{+F3|-Cg5k?Dwfh1p_eU#A@aTde^rA7knpA%*H8ILUl(bYJGZe*<bo#z)g%F)A1*Nsx>ihoG%c^In3<kdhQw8fJn*sqBl#L;~Krwyd*5@wap+Zv3NLg#?pczZ}ZN|2Yk_H1fKmWfpgnaju)&739#&CmF6@><hjunVHaN1*-Zs`~Pj}oe~O>Hh-Zi&HJ>6sKJfRup#-baWaV`Hi|0Ic0Ed2Gd*-sJbm5fPJcby!qyF!pOM_@7E|A)5zDQJy^P-F6V^CfxfV@%sP<17K-17p}i7<qs8%OOa_PJ{bhYi4_cd^7QHOHv4If5nU5dGPUXZL0v0bK@1WeLpynLhMFWg<I2{UT&%zBwtZDAMj>2}ef8Q&PKW%ACO!x=(;Oh+|BnqNYgA~+&!<P*5nMmJ0l^W%c=kW`geDh>0k+dcO#tLUt}*;J4$wV9H0}~<M8eDw9L;v6saYV&xc{suUrXthWEVhcJOH_%>_GptT8+P87PC~9i=jK?vI!9t;#UW7p}XR2o6U>YP48^(Yd7mG^}pbmM5|=Zooys(LCK%aMj81QqDo<PE+`>b24vup)cjPyE3n)`(-)?Rk3$p6H}>NZ)8hBM)mvMBL(T~r)Z+QLLSlBA(@_fYk>6oY;mlbIs3e@L5=)@V3Cd-&E+kfzE)eG189UWIQR<F(^;Dn1<J@Taurp-DRQ!WDCwhQS%h@GMYnW#uf)3bxb_MR~%sH9k#dM`v^R)f6(~(+ld#eL?>w}Gp4BUjL3_Os2dEoVNlXqCy6t=~osQ_Za^0?xDT<FM4V4LUoLisL^V(IoNjx`{1yG05r_NTLcINsVVJ>XI_MtiFcNoh*>!KL>Ql@W*Va)Jj9#_tI#4>Gs_)Ql2{W+M?y5L?cTsY2$SY)T=ZT3oFKa}~@%!oyCJ$W0Dq$Y5V3?Q0uDjBv*>Sk~r6JVz#oF)@u!eOI)U$kL;fXHcDy@WZVaDS99jC3Jba4Pp?aU?hG?BIcxry(asY*L`+ylx;QIP!jntR44))=LU-K_@%wS9;}m319A(-v-&KBUx^ndLg%{bCb`4n!w$R-D!^IQVpyuSXXT4G8Tg=NE4jg5MRXUtgyvmx`mem|u);qZ7(p?S${*u|N&7Zn{(pg^9zxa;=30*#R4GzPC{O)AonwyJRT$0UuV*PFgec>=)Sw*(smqg_i_I;{LmMmli=!RCS&-pm;qHoaB$t}+jNB_5`-|wnsFRW63o^w?kXRMuNYs*W{}D>rfYE7XeOErN*;iTtNRm2`<iJ0QAWyy3qH8X*s@5GDa1M3sVtqhMm`1CK@r-F&ip>WI#nWI28<?(4&lz4wxM2CD1FGwn1GY}LT!^AgY_lA%h0!G>mR@IX$J4_E$_gQjrb&j4TBPI97`1O5ln-qjDHl(jY|s3^kk}72j|K++YsjIfIg4yL-m6U}AO2z)%$VfeI01&suHbA(49?2L+;rs*-{}zfk-DDN9D+%4lALCjs}KW*tOq~GxU{o|m8yo}R|4Ug!G`2667^%y5k?q!o`G#Mc@A_QN`?3gOy{v~7%$0w(~CpXyviad0b1klWqfPZKs4TM_oYe2|1T(dlF;YrV-=3mV>dl%grM_x6L*~v*}_gy5eCAJP(WR=B!%4SPI*n@4=rhjBwut!-?54)PY;ykaElonA$uDE$ll>pl@Q;R+MncgLHjnDZTcq9EL9sC72?N~V@e1<ONA9m`$i%Xe%!l}uSJKvB+<D<ME>RH-<qob5i2_q>OZ$8N0g}K4XeT7rH|2&3_VMFE^5v6BJPd|*dY|*<Ja#vfiN#Nz8p)Fg+|)bDndHA%%R)R$T49OA-r9IS@EpE)GElqQU8%(3wh#wA~;f#!iy@y#y;1A(Cvg`W(D{}yw@9~Adt0KpDyUHTU_Enx(6nsNYQZZQ>}^@9Xv1%{QR)ft1X|;n7|2~0y10C?ZHho;u(zI98az1AJNUL^^{`gPTCaF5R4{W#mG4I8!44|&44R3B7FVpn^MbQ*b;RTKLb`pMj`~Hz81MJ^?<onxssZ*e^7ZckA1C122#mSQ(JWSe{}o1&2_^6idnz`rUmI+ED|4+5wN2o7jBhO7x6-p?-oTFj9RHeoOt0;k2nz->2g+N6m-h~0Ri25?|+N0m5m))7b*p_z<Jytw)tudTO~^0UAZ>*Z+7n|4l@hAMH5_COB^O%UTR6p?mL{rB?pn}7MXXGL6@iSrdM}XAc|+Uq%Z_I^Bx|@IbEGsAi}8pl91f(XL}LCX6dbm@?oHTNEyr|z(x@(OubZJ6Q=fPh|Fnv#wr&G=%7~R;E;Iga;j+tW+_6H)_VOKkRgNbY@*gcpqO43(r*J;Am-XHej@MC^Dn`#8pIcD4kgJ(vZJ>S@Xh9i!mAfljy0jHju_;V!N{i&$y~dr@&QUvL*zgp_TczEha6D7$7T*-!CsU-D$vJ)Ti0o6XhaAXM%L8YwKm2WhnYTj*6PX$GM>lWg_=lp4|zH)q=G!0JazFp{uAY|1W{iFLB{3x-7&bgwMq@;rxB_`4BJ9KbMMk6mnuNh@y@prZf$`YPFV_Ve%reQhL}wgqMe@fJtd5tOEO8;Vt62flJGE%?VW{DZVR5kDCuu`LS%Cg)wuoJCqOe2_cDRu8I&1{1YkxpnBdoF5Gi0bZ(3x|b?VP4Mf0w{p9bIzD~K6_8Ly;4;IF0cjU0w~j2z4}vW;W>o|v&Ql6W<vSZp4&v4+oF_%)S*q9b{bh2E>D4+g!*i6^C5K|u0K?lxW;t&Lv*?v_xF<3;R1j>i-C>;Lf!Me1RQ#wb!eEDr=bKGdz2_qWf4O^I)IVtLW>p$pLLr0JB2(6C`p4-%5m29yg%%CZz@r~;dDuTD+13#q5dmeY4K{tsk?B=*fDU%I`;S7aNB%eG<SI%D)Be|xDA5Q-4R4l>PpeK-RW-im;+Md?Wrb|v;Y-NIs}jq|~?smq@hfM4}x-2SyMjPq(V@P<i0Rx8by$qW(@wwOb~yDQ1YF&FG$S5n=JgWyZFRmDPu4wmSjiW|Y~LaF!HX%!BT%8k}C*0zBUL>N~LqKZDf^T|7L9+~{*Um1%&zrO&+g%=_&1{cmuo;^*rN}`+?TSh}80TTV0BVtkO7R#Hf54xjR3w~)h84a->;7S1=8LS|jz2*wp%Gx*t*wP{81dG9}uGS?<WePeqmN!;CG(r-kRFQ0!KOq2RKk*c%@ivlo+{AP2a#of%Pl-kz<8%0Q`4?s*q-Ql3rDR~w;It@0^OUU@$gY?n%q3{k?uYqqO4@+`U<o^KYDh^m+->G)vGCJ961qbNNz}m@5N9AjgQnxg(WP>YNE|B^Kh$(6@a(qtVct=w4UCLzCH};?$y;Lh`0@;d0+jJD$($9bpbYjiEF-td6u^Zew7qH0nlatNR&hly6=?lf|4C2)?y^0aNPkBs>c$#%^emOyOxOkc*Kc(ps?-&wCiSSk(GA04(OBkv>Lmoe8k{|;)W!i}wU*-*Pg_|&laOA6M<lUlnmLkIjA(8>oH%O=t|VSHxiZ$=AAb~Mu;5rsTav&``~l-eR$F)D0b~oVjf)50+vZwRu?aoS2`EZ^0`yh|BtNx}<CT7KndP$`LCr@f{ix&I)r9vyEa3<^6Sg<NB#i@z69+h!pi*3Oxo`lIseq2ls8*;751=p$FqIdgehzr6`km+)Ncgq50IKZUIwo7)dDW)*r*L^;k7+0p)A@PGS=A`61pSk<j7Wt@3Bx>X?<3t@f~OSNA|4o2wZv!S<1F(3+LT|}6T&)8F^aSy5Le!H%l1`!V{X3!{fc$0$V!Fu*gTQglqt6?L{g<flzfKR-vV;V_d6yLsWWTs_266x4&Ey>m-fA?EE^yM=pF0lji<~!5MTxGNY%Zt)UsjM<~nTvT$DH&peWsOUMc3}>)Eo23Vq{?njPvS9KJrQd(+?|#=NhIc8cB0p*%lPbE(aa#obs9!W5Awgq>kadui=&PRGO$JTL(uF`$kh@KiE9et}To5D+^nhs#I>m;eKdriEFVJN4g{{3%25PirY2ivIe#Q9cDMq$PfK)0?zFuIA9#RSFAKf!v7(y1YOz8rFBSy@6cKCEURnwRqR4ErTA8R$~b3+1DSBnGh&U0`&N^{UN4?GLiC}j5C=Fc`6DnsnxjPhMSxMQBFO8c1>ghj5MlJr2VFbfI7>)MC-mS^u)1x#1dI-^)^d?9K%{bTb10V;$=k3eJwt=I3HddbI8%vsd#EjeU1khz!V~!cAZ~-7|d;%YorjP5vEYosv}u(v7*_efyAL)(e?CLV!*b7i;t8!iUU_yQZ)p%9f&O<!oGJMEyP1aK<(R(Ap0qL`HFaF)v2T<Ba+z06gw>4hAMkKs{aN0A#9F}{h?GZ&arC__5Gs;QipmmG2qU~rrBsvW1Dr?<)cuk(sh*QI>Ld#X%sUeg{(`VU#PT1J`GD9ph`{Ni8%A?<(D<YVAD$lFt)UeS0FB-^VQr;PAd4+t}O=#b6^-fgbs|seEp$U(?$&4dd;LNa$W!v-n)VKN42HBP(lQl_QGOs;b(+kMMvF6HGVmT>IEBYRbs?^J$4hK)!~3gmwri?m^M*+T3}gU)^958Mqe!o*+y}V_d1|i`e`SUcqcY1pt%oZ7+}6WqW8gb7*AnEKcIoIzk`hUK3Sd^sLq2}AQK*CkIZ#AiRWWD$Uq^ag$kk5dYPZ7OGKhcF*-2g2H%Tqr+~C*<AWN~HA@k&p5@Cr9#S|!lhynp$M%e=5h!D1_`ingL&*ElcumNDmSFnD55btoA|_)2je0r9o<kIsY<VELN0?@qd~oUR#?#8dmZm~re~&a(DkS!6(2Ry9(E@p(6O9j9r)nbu?q96q_rWW)t3&<7hyOR7!0k2mFrvQ^YYMTV6gWgjiZw_AH$?FPQ?R=9?qOMPW(fl&*ie>C?S4S~f=RgS5|AYzgUU+gYS#w;I;2%&%M7zmxLSqXV;X~7^lGlOBZ%w%s@RvkYi8uo6`%4?0}fF2*Wxa!&luj+#VSKfi;$MK@6SW9>BP5!W#0lDTr$Wh3@kZ*3uN1C+UJ*8{Ed?_T(mG>5g#XT&Xrb09d666RxZ84U!lFJ@VFa&0)|Yi8Vs7#NdHe&=#6khaYw=B1VLhgXf0AX7%KQRDDaaCoIJSKld(&iP;0CJi=iOVOvhM*Q$11Cqz$($oEmT8Wx}k`SRqgIzP*gafjWi|5WvWWC*L#(Wc=yq^y9jEhD*=9yo7XfFE}BKM?QD>G5l)IYL&=alS!%q+38N=8%hXVf-0<MIleJNn3B-yEAMzttlw~~IF<r{Bs~?!Ax=Wb(`quisqLGd_NvVTX{gDXZ2Hehe288eDf&@X$r2?(^u4(kuuT3F!1d3Pf-lH)^O!W<N(!^lXDY5&>e)G$I$XzEo9<XaX2^-1`~R7YIQyYSUAnfm363>8EfmmELYQ<_8j8ugeyBj37AZ!a-x<<?_+CJaIP;hP(cBPj#?}~oPK*r=6-6wrYhg$hJT*=Ur%06B(P`g=%gD=BAl_`c_!FqWhkz;K1Mys}ROE|<KXbp%G)2-k>;MLim;U=~6L;$MapXAL!n+BO$_T!%qj@=EDyX00FQF$~us%g$@fHfwRr{uY1qtrKZJgh7mLP)&xGw@MES2*FIA@Z$pH2bwh6Uua?Pkqbmvni=v&soYED@*xSOLw%MV^DN?q?u-2{1Ys+12m}7=EB(9M4quF^)ljK#&8X#3}dhlSt87Rt2wPgxc0@UbHaU?#pnj+rgv7OQU&QGF*>wx&sYf&jh}^3u(J#HvPAu-;cwlWk~`VAa}7`0IV#TMPDR?F;!#9bdbShWz!DCN}y$7-NJ7p#L1bER+!3yRW#43@M$)i$gHCa{S79w?xfIe58YlUPB6=lEUaX0L0*>I9NZE+1UOcrfVyS<zEh%UfGk!{bLtBxY?Q#lLMugY{#~{^&tb953-28}D91#<fw}x~7LQ)=%k+jk`*rhSmiZ9*Fhc>Wf{r~Sh?vjpX_bzmaqKu~8<)RaOen5Rh+dl?L6Sxg$l>1)Y|YTQD1GFg^&axge^ki?M77vk-3W=Zy|*G}5N8i1N|;zLtP9Z#Xt2)CC0K5kjFfV<3HP@dw3|!o^dXQQ^F5khf7ZpUTh^4b`p_b-u2e+sN>~a5xL-4?!$t66AYPl0c$umqLBtYk3m2KWih(~u%TK+utcw@Tm<gwuHmqzFVQG!*C`Rqd>#m&yeIqms!P*6<iey`<1tJifFEt`#;3rtR0r(FX(;Qo{O;aeJ>p1pPk&r}-K|jfpNY|x#R~KiD>ICc(D*>h1SRWk$7&aEQ@{(F^rqO2&wcc!H0a7Van!-<o7ag~rA<$F1!X~W$Cx$r)e13GbkMa5l6=?x`xam6}jnleu-+#wRZN@mW42TO9ZHRcZ(DJ>*7h#mqDOVH)ZT>c`bWD;wntwHb`4c;KzC@SHL)_qfcAfy#31sYqsvR{*dAXe0fRh(oT)o}Lr!6UX*?sQ)?nW#)9yWX3@S0l$T_$OB@=Y)YlxCyAF&xCc9AtW)Tf;2{gqK66U;<RfZ~_=oHJ#R6$2XL)utT$4J(j`K-Sm+J@L={a1-yh>Q7O(foBL<rTBpvQV$U$?m(UsMagZ?IA$pGG@W|{@&N8%rmfzH1-6P*%-Q*_5Kb}s`q1@5;>YN@30KFxnV-lM~+wkCvx-BrRUpT4_uK%P?C=(>d!|#N$c#h^Ng7^Fua7?7{1Zr8Ri&ypf0jGH>G2cO`9lkHWz}z4r%{Yh?y#t@`Dy-~b1&yb}m*4Cp*$hWByJmF|>ewcnqhaZTg;zxlcG{X*4X6*_=Y`G8bwVj4Y$$9h9+;KPP=>O?zG*M6Kq0_cUtf}NFMq)sU}y}$VQ>N)-UwzA2uS9aRXzxWrZ-2K3ep$tHW7^;5hz|s#6Kr-oh1-GMTg^DY}7LHTVBi{2-HYd<G@k#tDY6cF+kT5JYiz*g%5o@#?<CoDKY)q<6~6P)+HA7bbramoTp`m(G1n7Ickaey$ed{`H}fDD{ze&Od<mZ*9adRss;`qKeoPfdAx9}hIT0PJ9VgupxW5F+ZSl5MGRkuskF6)*~XiRo8)46Q2Pm8wI@^X%3b9^dXA2uY`9??pJi5NCuOheok8ykv_mF=a%bQy#BcK^Y0(CnR+cUj?+N}iu^I5C5ZUEoh((>&m!7U47=8Phqw(X7`Z07wV7ywEerF3cX88&=Zc!&Z<Xxno)ASUDHlu-y1w@VQeKxS;Fai-$8@@|JpVVD~e2{#WR&%-=q*#E-dai|Oj4+1waIrzel+ups)!7=cJ^Oez+j2}hG=1DLGcns8;;$_;@AtXT(W+JEv#j?@+qMsy(6WRgKjp^m=_>ih$(;(U{bh0-4wD#(eaacSCdRp*hx-Vlv0=NO&b+Eb>&BIvR$p6yK<zZNxp56Q)qt-dM>9TWaj6Cngc%*`A$4je+UKI&)4ztCOtMyDjwMqHao%L*sm7Hc$sR{#lSmNef^@d6GWot5-~OC!>hwP6)#v!(8Xc6(4ygp%$`))#fK^3k8_|*~lh72WV~Txvis{X!BDUzinH_DrQ|5oCo*axPravV(hU0#KV(l=b+#Y;D6c9iiZ0lU2_cZB98?<?ai(iBjtp||bbd{zB9?S5cD$2Pwq{FF!7C?~#qa;Pk*xgx15zN0VLML^j&kA{y?FlO8O-vzb)QE=ajtyrk-Pd2Onq?0}AY`pU#XWO^vm6f>8<~bLQwA4OAjD%bF-U!TyXN6RJti@tYL7F?#2_jk;T3vZSKx{JwPn(AdK^^aGFfSH$b?>2DiOGi5`Fd#2)H!xM{p59Bgr30jLit;kpQE2r&q3s97P>3bNENqH|WNBCE&|Yoz#r|mW6`tirUhww@*az_OcNsETaQ%ORS1+TCBHfh+7QHSKDRwt|UhUr*&~eG~ZEa0yGfyt%SH29f6=woIJc{=?`doQR*1uLejg4i%H5J#(HVIefiXju>Ru<U<<KPND_~yTR&~%IOUZLz&%`@)bU4S+I3Yo6sgBwux3@I;=QR<Yn3cLWhE)UiXuvZ%4tBE>F7b>{Ja$E>VgW&%E_2!j@$~k6~<>^1^Pib>Y3NUSszp5^{FUQeFmSWc1NC{|FWL~os&LK?4$I-Y&HnpVt#$Y)iiU3-CVx7>QaXK``KV2jy7{m`3i%t*okD@as{FbabfWE)*}avn`VpP0MByzdW_DjK64T5Xi_%9HYJRA4b4c3sV*n2o|`!Wm+x=+Ghx-d$@78~ocap<`?u=SAz@A`Imngi&O?h0R3!n=sy18zcy~C)G)@ds2~YNO8cj1hPndLwx%z)~a`D;3IkuW4ta)AW&{JuxTMl-kaoaRxKN0SjhRvhxuVeXdP+uDNc2Zg-h%in}F<VLR7dlm7;$G*`_r)Rk_!tF&apnf+Pt6S`>NxRanP|1e={!D)8e$DhWusoE3!thziCsGcnB^=1Kg0cEwa5hrm({f4{?A7+0Sy~a<%nSd+a6yw<Pzw+vH>-M1E{8QpOGCM1q`*63y_e~2XenlMFz+0(o*F@E~(5L(^3^?p)3FBBJ7pCE0a9Lt$9}M)3nkLCsEu4ye{bH6&z=uFu~}uo40JVU$j8*$DY8K1@*nJFe;e90<lOZV@T%hN96Rdf2eXt{Ev{Y4$%ymGVtK%{oZyP<j<r8Rp*mC{^ux>{P6CFc0Z`36`FA+G(AkL5j5~(yY1XDa2q2GqO$+qxhk=XJ&OCau16#kg~jcZ)28}d(n=2_dool3Rz;2BU&dwEKnBS?BCn(4is+M5MBKaPqgjEn)5`CC#$S-<LHOg(J3@$BZ926pNUl}(vMwdssgtT8Y-b`G3r%VgApr!KFml#4qNWTBkkXgQ3$i$Qxa_BU+dj+*030XdK0}zBCt+O<;-sfgWYc&J^A*lW5+u&~hsjH*ddl=ywtW@<H_5I+TmTe>)0)3X(X#pe9uB%VmTO2{fMD1BRYXCOyN-C;;Du>?aBAy%8p9z1zcg5Vl*c<S11oH~LEJBhV`h7)*U3LULzX!yUZBKMULa~Ig!so0Ft}p>44zEaj;cJ|Ptp;XH=K_Tgn5U0ko9jrBx(HX6&69kU0G+VBTZ+(t{R|Cj5rDDD~Ppi=U1U8Kly00LYf>{ygZ=fJh#{>hd}$;!xtWE8TFFR&CLH0U@21C#4qZ%lwy-WFaoln0JMp#_4ZC0%P%Fy_S}^4qUE_B>93Rg{0%O6MqpzJ30zsceq$Vme(SEnp_HckMRS2@_Uo|rp;(F(${bF=3BC{CO1z33cY>W8X>3Y7Io}4OnI1qjK-R9Om-c(pAcfFo5;lq`vm_bT<O&3{(muxgoPKk&i)*6b*{W^%gbcmWlFUuYh&wNUJ2%wRO1d@E?dciHQqb}?njs?lIo^_F=4g6``hWIVpc&tjdu=X1vOr_?-063R=#OvBJHf+V=(o00bIF7K-<K1TSjME)`G*I#U1F$+2wBjOCXqt;wIU{fuw+R)g3;y5oHm{z8RLY?*u1SlAQF`KlkSO5EjFvP7BQ+hYCmli$W<g7I{~CS0}2CWEiu51sOABHwswKyJHBggfclybsz(<Qn<l!}0iKKLOqLW$QWBdf_4qLoMNt$t6a^sH0?Y!R0+j}ta2PWNaS#id4-XH08)h-XIKK{s;!H5VGYYr`%r{>{O3&j~e2gyAJ75kbhsoL0=5V>d$1*a@SU<KfIcenJSbU4=t;Pjc$oTyuAL&h%uD<XXs}XA0cu{1G*nI0&JZ?NK!a1S4`XWWWqN)fZ2WG4##N5+IJ-4H~yXAc~sxX*K1WDqu{#JBU>!%Kyz%T=HV+|*1P#Uf_8V`!|yxaNgy7WoxwRc~Fe>AEn$>BZEL&ftnaL0}jGnl`|Y<rXb>pDCw0N}1gh&fu0<HQ%~v#a@hRQ{VB84XSX&UNmjf;tAd9x#Xu<^pRUI0Ua0La_Gn>!P<Sfgxx>y_qRgu>3etQJLpgir*+J0$XsN3k1VD<f}1iSYLBVnTK`UwA)6{U<?g6vQ+T?E@Q^H-8!&~*WrQUp-$Xeg`E7z77)Ay@h9p*eQu#xIMwDxby2wsaVUy{8&EAepNj~@EW!|QQE|UR6{RHhq-Qb=RjdsKrUE_K!d<}O3tt>JsB3JIEsaJZWy7EFMtr%|<<g2NOW{uFG1iwT36|ilDu`N*;stv!k>xoU9>-wV0dcPa%w<x*U}%777BZtT)27s+_1i9G1hEOP#PgV-LCMyqMxv24dx#2{%X%2|e#^D=oa4IY;D^Iqu7qJr@+J%hSXEWUkb+>NJq3NEIR$wG>W1@``>JB!m{ab*Q4SE~2^R=51~&K`&Z{pXcS7~nGzcFk2;sU9@N&684a17zZS7hUt;U!+$sz(l_|8RR*BFsEVc1-@R1E@gVT@<cf*6FRg%XNTE{8tYbujmF{W=Eb5fRZG@l2e8X0a^Bvt)9ac#^o(#Abpy0<zB+Js)B;{PX9R!RPN>RG;)Psx5ad5$@heW>UcPoSP~I7Je9`J>&nwVx6mFF=5J0AjjmX7<?Y|BARP#yqTfl-s$m>yuSCob^F{@?byVJA|Q}TvLdSIp;7z*xrujKgmFRrZFxkYSR4#$kVMtToCq8{PJ&~HEj(_>8wm^co}3Ar_LB0kga8Rw!j-T)g=ux)sxQSR*4S+tr<t=-sZ^*^`9^_UQ^>8`*a3tu<4EQ)HzLiO2v1Kx*B6HG{rTleKAA|51)D%TNRtXtbPtNeeK_~^3-{$Uo}l1Og$YN|XlxuVf@!K8Q*P2nS7Y6OwJ~2}ZbnH0wHg)*qp%9Av5%NWQz1eTiQJ0FCh|lg5$9JV*-)4(3WYKE7Emy6cT6&d&J^0P%248Al!wilARAN1vmMUjD3s@1p=9oAhbap9i^YN>b*!;RVG?+PNq-M=tLsegonVJm6=YpXBEhgTJ@2%yO^x@m;|#a3ZEp;bO(f#<!UFr17PPKM&MuBg_#86_dite2IPCd>An-5-Jv!B6d-Rgi)uF80VPvONt;qeo=uXjked#|wCpoS{C&ou3_OqjR$NXR4^Uax*R+`rlph_y)ry-L-J@yFQMg5O+S<{9cLCh_PdYwKSO6leFC%uCmnF!N&3!1ORStIGxF~%gfKh~CubpbKQmBVzf8WoPi>|!WZf9Q*5o1IR4GDgY1H|E!@QK9(YtdXBaOxB1w3f*cEg@$AGNpD}y;X)G}KX1iU@e^`5t}~y%OAM}C*Lt^MUGz3-1m&wM!WKywo3cqRgyBc*sh)_#)`G2ydpOVWD?;gSx_+Ze&*OPG1dW7y-78~en%cWGt(LT=NEMGK10yQ-C}K6J(D?aqaVClZ1?VF%=`NFj?sJux)Y6+b#v~-sT|Kg}_$0<tim&llqtO<0FRf}+$F5O18kPn#)>fOaSr~FS99wQB*&+2N^Bk0knL@b^heDxH99IsM!+a3iG^olU(k5uOHR6Mpp&`DPlKsQDt{TPea!m5>tsWpM?@-Fxn}_$s`lMtCy;jKXeG$RAW6R9LHmo$`vSZIUA$-dCyn)cMKjkJ$=wg*pLTKMVhj-H0_^gi?78W9eGXMfm&N^r8?}oGedCp!pG+Oxcx|9#b`u_2~Z(K@-wAM*o+Blv1!<Ut^!?)fNQkV+WQkHKkOE`P_$NBT)+x95yoYo<n-m}v8jN5OHuy$pK9UC^ClS*4ZMk?cb^a=4V<I^bF?Z2F{eyp*l*J``z({E}i2n(hEKBasz!r4|*Iem6h`7uUYXPjJZwGzVVG&YQop~u<uV?Wa>Y5b3MQvZ(DY1@xop+9Vu?AEQn3N5VC--PYa*(0U2vQrA1f}^CBLg;Wx`qhG=xL;%Z7vY=_okCyxPp~)@o;Pzs0-J|Ft4HYYL217}=S__lawX3K1{S`23u}C6p?&D2az+ThVRd>bi0NLwPP2G%Co0V11;z`E7v2P$SPl?P<x()vr?_x<;9{=GX$iwF{3b@jg|`BFk6p<`rqVR@q*8s(&6NaA1W;e;%qkTMn=}y3(*VNE&cuX9Q&o*QN&%(ai8kFyWsU7?Ri4ky_g4J65(l!yn2e;zaUMRhK1l#)y;qc0RTZT%>Z|?e>pm4;$elZ8o~XA=)dxZGJ^QZ@IftlYOx}(l>zFb1`Q&P@IDQzu^RLUGpS8~E*fj>V!z9pj^shv6QWfE-w)P)ub(}6ym@+Aj>-2T1suN&bhB%BS3Ey%YH#!)c`?LezI6oyMB&H1e$WL@O6jy?$E75Hu2i6ce&de9_)IDLEqBrG?!y$bUJ<2%DpED}4`K0AIPbFkIjjhYg;_Po?{&<?63MX!Sjn5m=Hx)<68q5ovbqK_f?fk9QhQ5gL7ewdy9ijv5F+OE$DZgVGA9By@fP;sCC&Gik6T$O54=k`lj`LZ51q;vCW@B_pwp=5P&)b1coe5KC-jzjiVeU*W%#(>@O(qnFIqf(Ha0CwE4bXsso(kC0P~5;}-~a?5Fo=>y`M^N~2MicMSilq-Kw4pD8lVA6O2?Md_Mu0T<w5Dy-}=XsF^Cz|p$V-<KxO!3>>J65F>`91^q;i<ALoM_ba~_Z1%1!)4CxNe)fSL{ZO%IF#Bvy{1#^(~G>8b|667%$8m<J9>q4%xz-~oF#dWJ)$1)lr_?FZ9ZpAgg=>`h|@Y`0#aw{ARkYUh<dmU=10sULff+hz^>O_aC;|7cGvJJ)SdmEEvG6B^${W-cCW4dEV_E5VJb2OV&xb<nXF#H>XGS`7Gj|VQ-VSq;<1FzCR_Is6yqw$yvP9tNn*2ftLLh-eAGt+Y=51s?htw`QN0|E;$$PS0Yfq)=<%^&$35OX2o=S#0X<73f6u8(7dhcZ^@38j5UzJq)Sz7{D^=b06Dd|({GD)LJEAPDWVPr(-;cX7EbF6ljn28m2`Gj{@SnDL8M?w2oNZ#-=_^C5*CDSZ}J*wpQ83tzPV4yQ}|DwXq1_}*bp`D|?%{imeyBjiW>9svs&xcxkgp<(7tKW%v)e!sV^5l-rsyK8JI<J(CiWsi|oTixrkm6mq=SPyuYwrPx(E1i(e>24bw(7=Yuk5<a}%F|Mxv!(1wKQg3pcI*i0f(Q*99FB*;gQj!@CW3+iTRKVKeKaq^0>pa{qv7I?0)@$hSlz;laKY`*>i?12*>-{G_(1@nqG5nH6x_H`hS{T%fCEH^p#cE^91i9Pj`2|e1y}}{7+f&U=H4suxYq%~fB+^W9#kIHgNeIfi;BY#w?RaH85%BE7L)z0#??)smX$3K6nJ3Y^2VTmfx#+$mIilKR`$2l{(NND%X8;^haY*shXJJjsI-^qwGsgU000T2KmZ^fl8prNfH)usYLv4N#34x1%8$fIgtd@J3h5Y_!Nw><6d4#87yu9e0DQuJK?^^3|J99TL`L)hqg07rxcX4*gV|tpF%wVF(@;OPpnEQcA@0k`7;0NORuX^QnJfOspZ>+K>b9^?ij!|%VG~8l)>jv7Ndz%)9c)1$tnP~i;@P<Bx^_i*PUYU6<!|mgp<qoh9};zowFx1oP?-HV6F#^h!#bkUSn;btujc=94Y~dx+vPTC&76jW$jSX5%%3@CX2?~`a{7q+#MqocL7i8Z>p+J)z8mGm;lu|_q~441z_CI*lgm%KQy6qt;f6+o8c(C|^{g<wsK`qzF7@;|)s9$?OsI#NJ`*{kx{yCcmRzTW@shxqss2iGB*Mhj_Ht^O2P+aG5+({jju%b}7G-m%Jg!6#49FSQFRo7EL{}^bI@{<1J%)scGbfJXFH+lyEaOQEqoZ`L{5-?grOje1y8m6{B9$m*E~k(^nAbuUgS_rrk}UYh;CD&qbM)$#{$E$prmz<c)j7;y*psU1%;h`;ESz9WB!TI^q&aiNTB0gvu6UCfd<hERL5mvJU4bvW*r7;%n*nSuk=|?!;tTntE7E0wMfgH+uFo*85E2`!3izJb4bJWlKYh8LMpM8TTwimiFTNbdvYSZ_v^I0Wxg+dl|HP4NAeLdXAYvYcFkkzBXm*63OBweTMQ~!~FJ2iN#gV~A{xjGH6NAlBkb6Y%2f09nza)qYr6x@4M&u$)c|`vuH0H8xq=+Y%zE^HfdU-N2|0TK_QcRBEhOeh~#1#c<g(y0CwD|8B<0E-<C$WNBJL*HDl~lDh8Jq8=m>XJn>9^JZGu+1P`7N+ZAVb@IxKH5~4q1>V)ObVnDBVAkn}OQ%unFLHJiW&Kgz%u9Qj4HJ^ek`Y?lY_&XItinyJUW!ouklXSpKhoem77$0%!wsnw+F#C|AGcz*t7BcP$U-jX}@taIA?3l9nrH|9sCTpBUpDr+i%1QsEp{-94YQBe3Q4R(~s<9u3_>n`Y6QuJiHqd98~S*^NPiH1Wy3``@ut-Lw=irM3C+P>`*}Y?9YB;t?Dw){;g>f=Bg8#sH$PS-HZ#<gB0qJY~^wKCi=A=I`5&T$>{(eoLh3Gcq=swuZx{ROQgzOg<<LWr+NY4pq6G&4TCjTx}6ZX$Ov21{ek|d$^qfPc$HE8f<n-PkAGT6o0z~a-6jwck-2>$~W&(4tOJ1ZIkFc$rBkjBf5w(td!Q7{>7hhbYrV`=T60t1XgOz{AMMR3#=geL9PZf&gg$TMol8kChW(Rzznbb(Yw;lw~6dbeTX#GEHJ8Zqp7bl6<tjCa5&CTksZHjUNA{O?v4hK2xYEiv(FoHPv*t%?tvC4{N3Wj3d(4IX(lDXNzcY5Il@&;OIVo{TL^<w2B02J$hYlgmk<M?GD$E#m7i%~F$R7?iN;@<k)gzfr-Te6p9f+HB78b*9&_)$Y|hAXEL2w2-F|*T)fqW(XJ21*31RW@log_opx?#-)U7xK6g~!V3$)fg;S`8Yp+OXslCOj|GwHsHVPurQeHKYSFZr9RP1ifb5i(C7Ge8c;yATNoKUjMdgL%Z#>iGs%H|(HXEDgn|G{2brTDyl8C<!^9b9ZE;Az)!BH16Gk*%tmfE1`gb7Pj~36iiXzrRN%=jFE*sSZujJ^AN@XB^ul~>6D7MAjs?-hD!atkYqroZ$R_b;WhB|{jRkAGYh@da*OYf&{#fxN}IZ>nJ=0FRDyOCwB*s*R&VxZ#?SxFUpMs~be&`IW5E;0L^W(RqUbami(B6=6IW;QL<dwh73o5QxFrEamNIR6{MTjRveO&nz|LRMt3PJFgE41O|Ii}AzDFGXADwT1jHmtP_$rU@GM|g@Ef8T<kt66e&PHcJtV*HNA`nW^G0ErJ8)%NoU1T_&!WX<SW)266_+Cqzfcj_?&_<GcJW0}`uQ_h-J`~B$``)_tZkI+haspYmG%|BtNa38}3VuW>!~IXP=zb#@=ub>3N-Ys%k4u>k7-2E0#m!P4c}Svb^~E;n(?%PIDYwevt)mOg&cIM9QC3cIbmrp50Z|3#!ANBoEqQY`SV8KJ`WSS>UnfxWeXdX2djqK@#k*w9I|Toj@lklJ>OHw0l9Pk09y6a%{Lv1iHV(|-5&#_@!vwhsmYyt4kxgzueD4)q1(g-jz}6FYh|S5D<&WB~W#!EuXGfR;2|@uc{9G3}zxIlkaKmEDyq~w%!cQ7AhR7k*UyH3xwVvGLBo$2+#GkjqI+FP+vD{9N<VSEt)Z+v#<YCp(fglW>XZI`TPQwOmqA<u#^bbB|yFwD@#N+Gtz(qAR6EYZ!NDz0yo~VcHc;r&prkzjDB?yVAN`;Zk0oiCd{)A^G;t)Z+T=kQ{+2iaD^Ycy)O^b4eDMls%XN87AEPXfK-nj{_i@7oa7}o&ClGQroIj<*}MER(|EmA}HG1|?qPJbE)ZwqqNPkwIO0<fK;s8d16&99fL#{5UYd~9n0uQPOl&K-LWP$F9A--t2O(nHNr<yu)UiSB{K&6(NYQX=k>`~WT1A;h@+3(Hrj3Ynr9H{m<KaJsh_vyy!Yuqr#2si74RHzYD&7e|(s<Z%y%8YL|LjIK?{X1eL2PzT)I6rIY#xMx78@EFo7TV(r(w1qS@^LN~}rK!tr)I8px@h{OTjgrj9sN^@!jseocCV|Hb&$j)~TFdK!-|%uo9Pl_oHD1V#8qP=rt*#PQXsuJv;vx1dx|Cv;c<9RDjWph^ANK&hnD_j;3Ht+g_Hn|U80}bRL?mqbT?k~Fox#9O(e}z)+je8>qNHv0XB(bm$T~z+wg&Qm=x^Pv$v2kq>T(J3u$F+YQdm$Nv~$B%;_&s*YW$#MV9S6QeFY3@xG2?ltafyY3>aYelmS-ZSZIN#bq{b+1)5d?feNdfbYZA!3*`=?c^$yHtUhF~3MmN(nxXfZv|m*ES+_8CI!-%Eg&#<ru3=}Rk^+ZyDiL6~JVo}Smr}xn2#I;%H2hPqt?Fi&+pE8%LydO2qT;U8!~m-{WQ(6zd~=R?k`p~)5v8?9Tp31~fwNJ_$l*=HNvI%;Iu0h}7=1w{$a#)dZySZ{4S6ZE9P|d`D^c9sl20H-7T$HpvnC;0m_;hmXu^JF`gGTGs0@3Y^X!h5Rr)8plC5|QJY@gnFv>F5T20p03`--Y@sUmp%3$~Jj-}#Sd>K?}p_hr=)`^+%lXL-0beAijOASdx^4!q23e&phHe^jse0B!1czc8z8xjxq<{nrxF;0F$39(yPM1Z}|DyvmsZibB?m}K~-IsZ-sP!Qf_L{4c$=8%EJzl`Jqb<JYBVfP9{VXfs<I;}y&Fz4Xu{RX*gT1KNPbC*fM=2?o2zmhM%_3D@Rf!Ur@XuIC>`|jQ=i#H9(h!ej|zydRr7{VJNziL52g%E<Q(l2AH(ONfV9ddkG=_bF>Wn{!pdbn*SyXWiTs9L6lbMqz20%S8%N1v)LAcE0Mr`tc;U5z>w$f2p^zO{}Y*@%?J1#sH+m`u$CwQ%^D$t#1|5_^<eI*QRfRJzzpJ{?L(0N++Al4U7W*8d@9MW`J{)a681%%O%_%B@iR<jzGQO)SP&K6R*;2~B#@b}g~cIT^6cv5ATV{Pf>_W1RNvibsvQ9V#JxRV47Tt(~q$6(S+voMDm&7plZW7ZVzD*il+R1s2|DB1o(xKp|)IFe(K<%S$5pQa7nx(;SYxVkUV)fLG=pA+~tl@d04~p?<R1<c?{usnen0D<cA&Rq}U}IyC>myTTSEU=Ah7JWV%7=XMeUco8nEyr^myvyFwhXWGkneq`aePuYL3E7U3K^-|yjP7T#KuqM$#mXvKF@ond_=5H>tFQ)+6zgi05$eto1<wlp=&{7CLWz3-dg0odZk&!ILKA?BavZr5yE}-4+tHB%`I_vW08S#S!*^^#i(HTv3r(|HMiZXLYSe{x@QBp#XHECIF_Kh|icXTj!>$yi>Sn&N_0>9ig;UdpeW*m?Ghqi`j@?i?v<wS;%yDipPu>dqIL=zWdz>*f}S)D+vP#^$JtTetC@n#yK>`ORSTgJMk@jRj%)opc<Noe~e0pnNkA{8CA<>iwL-7?{dGt$;s*4CZ?5rU=5d7uPO(R^67XDCi`BuLgAZ+8DyS^Vv4BKZ&8ISd4AxgVMbGg?uu^$03MWQHc}&K}^E^mq7Ror|4Qif;y;X@oxAqQ29+QGK2;_vy9h4tW3P=Rf%Vk=y)`g!N7xEp+ABro+RdB2ZO%8Lvygk!)DV`Vg@6d;Cm%Be-2y<V{iXsIWiLczRV4e(B*nY2C2ziX<!ol^cT^VcH}xrf6Zuo2i8kl-ohlUzLnqF<GC^ngz3xfSo<9aUV2yJt^+6<xA%KEr6KB4=!#h-NVfp>h?j#gT_se=%f;ok@mA7*l)WIdWV%jpSNZuh#}Zep~FXpx?_(!R>J(iJZy0uJbur*4+TlOB1FY;^fQEXKHc>Me~E@P%6UOt9_EkwVAQOLT;oK?gw>pJ_1*a=k0(i5EM??b*7!`kDY0WJb{HKc<Si_GW9Wr+71L2RN!{=#ngrOj-Dz|Puibhqz^FHH0NNE2usK%rGILK|BTC@iAJ#hW50Y!U;JzEfC_5<H1-G8&_uJW9&*6V1aXfPHBt=iOCVK*Y9Uy#bJ8OJ^^eS3F5FA89GidnpO~){ioIt$ZIoj*-y^*?D-3o9*wq%cfAO+E<2VIC~-+Tq{mID*u8raJn(CFf18(`f-Gqu7SgUwXeID+o))_a_XOv9^0-T;4nL(dF*vUHL44M8DR*cep)enEwD9}CK49VqCE+oU+tU`w5+qmVqbRPKa2V@5W32v57)s+4{1mu<ttRD;q|eEQ^h!vd`~B{B?okr)?XI5R<d^O3#0kl~K}^*C1L8iS><*SR232%Y;b%G?aY*ZxdLf9*@GB4;jAdd!eyDQ*mji=JdG2A;^6%S`_<=DGQFjQKJ78e@LXAHJIq--e)Ok^~_YOJQfV>O5pj9LPzbnMW&JB&s)9snX>(gblhX%xtiqAzGrW)_HLM0D`EO1j2<H@?A_X?4}Zv6?35fhMryu?EIWGKN<icQuiB@e&fB}4iGg;0h-6-4cZtRkr$yod+E|Rz82=<)cy*PNSuGu-)BhgR>h4LhotNOIY$l{24o%S+phN104lbtRLz<Vtl@tCv0gbmrFtO1WgKWiIm5!^8omP^5Paz_(4=L*4%2R9R@Vj@6@U{!ID8Jwb}=rJLja$lWw0eQvrl$?A@~bKCxS}2egkr`Wq1*cw5ytMM3oWaWZ?EA_s3zw<}t7eiU}$+5U*ft<TP=v7!Mq;JFmap48TJjh<J>uw3HTBLnPPm<&&;Vc%v{<P7Z(=ux_PlfZxIh(R~=grP$@VS8$;OKomiVH*K5}R)uliCo^f0q|K4TX01(fr@I~C_=bOUn3TzW?$n-jR_?*wNHK?rKo0n;Y*}lbA!O7~>QTF7KTYM8&OpLh1xkcf%xPYk%kPll&7C9-EX24$ra5H9E}HtEr?1xqr^#8=%i(c8m9euRA#@?SHc$4~%(m=mc&U^br`g0hVZNCUr?z6?PQ(_c=>hXiwYJ5`GVx>%Y-OO~dh}U`UTiNB{y!=cL*iiemS?%CL70-U6ZT=ZRo^Q59lnMcrWkZ8(hWzlk!n*AjxRFQ<d+Zq)OsjRHm}nRd9)#o7i1F?>02ielZ`C8qpQE^paYO6(jzwQsgQ2w99P35Ibr#H!Xpz`PERqsJ+L+}^#iFMK9ps4+(G2Ysb(wUJItRnEWc`j^HZjYYx0W<Q{Y?lN(7&&V{>}L7vDq62&d2?$TJ%VsuU)D>R^$C4t)w2;F5XImf~Xt8DuR)9VfUqvgyz#IMcGd+&d0{d`))joz;V@Q$AEE)@3f`hdx{SwH}MD@tK?FMP?HaWF}6kuugX0ipYYmXGyUw5l$;#lI`OvJ>&WQCsq<jejkV*oD3uU=$`M<#oC&O9GRE!1SY<>&Zk6X`NDN6CYT@`cqQ_>q-Gg+z^TNL=`<s7dUFS^N*`BPb%<&Yd})+V!OYP0u}}tkw7p*jos4R&o5BRa#ur)m$3P6+;gOV|R<f)7^8{%-Jd@?3Kq}Rugi4=Kjrg8Od|TtpEQW<M>mVcoN^6$rXH~u)qH1V$Qn7sHW8l{>lHv`hUhC!gr83$Pb)+%DlL?{&n2`^OQeu2@xLe}5s5V~+W~<i5H+`ACB05kMVy1tHP%1yvBi|Lc5`ytUPKgVIx~t;|ZmP`&aBG?UsWtg$ZNz6I`al??D{rC^DUCU~G(ptWS)$U3ynNl{7Y&CQgVb2<Jk2cU0I@?Wm|U*eXfb9gNaO7~AOv{i1|S`lIlU%od`b6zabFxVVom^ckG4yI1!E|SWkOO%oEPicJrVZ&Prw1qGpbEhC77_ed`^!=_{B=4YeCfvOf#@ar~Vw}0f*chadQg3?r|BB+qaT0W7VRI#0EijtxbxilmR9E3ovpNRV_!neCHY&BEj;dNZZXV4BNA8HHxZOEA#r)Yy(4Nwxs_Ow*V~ya}_oWvId&8W1Wo<-o2o*8IiNK`qrvuabMi9K~*3efR1f&ND2j$M>A!lAZ}bLTG<mUxThujlz}?7<>11CHn3@J;UYA`$e#9{55}A)Hbl?nkC{9LIX%kNm~`((mLF3MjXhx@mU>i=9mSt-yQ8JyWmkCth4Zmun?TLS$fI0*>bR!1F8Z!N&WvWKpRFB+{_Up3(V^-iH;rv4F{2NM8MC(o!MkL7Jf*gYY5B6zx1`#fOC)1(Ay@s)Tk)PFA=UEt*u{5bmQ|_u%o$V=OlN)4>yfwO)PF5*+srJ7EVVpZNdQ!8*v>b;5=FqTqi)ej+%QaHq-EF9E%{JYk(I{=Zb$IEa}MEyB+&`qD0RQ$w8sD(Ut+&EB*>z4j7cuL>7kgjA0hd*e^uT}j=(Fygqd_kuvEpM0w)$%B;K&hKCpXqkfjK@VW6~wR-?h22zzBrJ~T!X$)!qcPM{~k(}YI-2B$sej5*?trqWP9A{!K_P;Oj9Qq_C2)^zQe1h~O~kPmFMiCV<$Gm_OPd*?tlEs2=9e~7pR;f@}UkBcMAG+U3Z`ed(XggJ@^(qVzqM!D9bycB}f@&9QGWx%P`d?fWS(xv&-w*v`1#lokZT`m+Dvg@0aWR?UDD=c+nq{zKwE<?|Y{3n+gAozfDC9>x1((;2gafCL90%!f)oy=V{lqn(wk;N1%a2{RnDd(0QSy4jB!W^zDi7djCN^Say<f?;7?kPrr_333E${ou5<<j%YX`|?CS5LSw6L@(km5B9R#`J5tginf7zZ1&w)l@C*OT#<DJ?!w<;}wywF<WfcbULgBS0yecP*vGi@{Sw!N3%fursq+0&YLsr+Ybdu%%LLBxK=*Wz_3DU&fNM%$@Sa}-?&-WXic>6)@<6g0=a}N8$qViIxW`!>A4RRIsIw_??5*B-_&6FmkJRx1(#|yOh8{HTvq1hNS6CMQ&TxgW+o-oqQGEf0sjjef`~>BlZ({^@^1y8-awW5TWU?hCc0Oq+L!`_(r>^*am%;n<Po;j6P@p=liyD3HW<dmm9!h|n%$}9K5m4H>4YOLiw=8iZQOzNqePybTLe?tJ(mo1ODsW4ejty_hBQ|rQLSQ;8j_IH{dBlk)4Q$5uD@v0rFdnX;eeL(<34uFMX$GcOtzRztpKzz&JggS<YW{;eV(M?z|oxnNlJohRI#VkYP@KfHbF3w`pBlC$BKddAZN(E!h@%iQOWi`K3qOL;aM$R%{~r3Y)a6|@HD0QrxbA(E`=-B!(fMy7~Hj*?LZ(d;BSO8v*T0CmXz1@>b5#6Md<$xgRlX)Z=sPedbt3#etxGgCt!Muu+?jjm5Z7MQ&Fx`8fyKMGp+Y=62p%<%;!`;HQS4Q4Bl;=rd5KKwQcLox6+XqRRcn~MJa+$bU>trMsaLw3#>s7kT%sAZi^M3Zc@8-0kGzIzNXj~t>X;11+2?q!qq5RU@^0*k>`QYOoF5N?#oUbdCSHl!QEQiNaKeVxh>>iAWpJ?{l%j=P?{YM!JA{&xl~Ojln&H0sEHOb1tFiU?@iZqg<=44C_B6TV%jk>LZqg2TM#zpv!zgd%B`sagw4o2AEfk>7pMtCpx_)`g0`YnN143rMQif{2h@>Uw$*2Ix38ny5|E*3C{#c}<{em{v`ZNg4~|Mv)!QukDZaxbWohy7Ae=rv;D`WuiqibSZMaee;rjQ76abccdRYlhE6*WkE#L)_+NhZNd`@0T;4xmX&`qQI9RQYsdPs;TJmA1~Tp27OTA+VsZOZ@v7ZA+~5C_MvOeY<F()dTskiO9K+ON6jmq94#lu=XRaJ<Cu3l)7*{N0(j{YbA^C-wvkhp7G8c&70^Q7(bK6S#JdELeM@f$)5V-!t6Ad+&@TnnNfH=1f2fzn}#aP>_>}lv9z<5rjW=tVE2woeQs~Ed2(s0%)fNOg<R@LN_<U1BCh%&u;9{6VMIs|E3bf&I|y-J__3tMp*l;Q|L_={jR@o-+Ol$LI>;aD6!?Yea@%|`r@X%yT^}2OV+)B@TJ+$T&)OSmNMF0Sfo;qay5AkN{WltRo-==5}LIwxu6i!kp%p3H*pEonxR?0g16a_%9oglpQ<znpc2^A+(ZiTzTEY<*`8`R;yXNdfA)FWOZ!z}M{n*GKQpvL!MH6>;vEKMu`V*kyUITn5CFn^9w?3hRL|Z6QFfcL>V!1c0Qb0RX`_VGbLZu=NZ|((D)u@W*|Y<h?ir^Q$MM89nK&)hk$}!~;cWC4LfHkL)VN2!gCaCr$)J&&?UQLn8X{UW!Sc{*K5Fm;L}iv5{+gfHs2S)NDaRnMsj}pmi;Kx*+dq4H(LGL?KThN(qCTH0gElfUn|$0jdn4&*Pc>`PziZ2CjIRW$Ucr=;%#AeULFG-pG?Nx~A_+kc=q%iGW-)^HS>B`erL2B2S-Q={nkq1WW~dvkZ+mX5TL}S;0tf|Z1ZGkAo8Z+B?@;>_1HcuTga;;%t3`U}Ejk!8;|<r0i7yc84;dDFvhGDtxP<Y&ycD?Fa1phmcn#uBwYrUlL<6Oo2n@SFm5bZidBJfDLvBxfi9FDtRTq*Fd7>@mRmx>*Q|_yzg7=9bn<?|htT)KmIN;v1aUbLPMC?9_-Ylg|Zwyt^2r+4>hn-b~Q44UCb|QewBJ7?W{=~QpJ~|0J1`;2s0}Xb?tlx-B;io8_kEi7wJoLHpM4mgAF{r*KU1G$AwzxB^HO143dZ1}1d#8j<;YyDg<SW60K(ASa?_=VH!#3s{@Gz{wlelc1nwWOPDu3MNE+ypB4CeD1s)Uw5;sDZ`kP{t_wJukWtvj70kZEmd7CesQs$`!DrxQQWXpW5X!{Me>^~!CUTSfqYAB~f{1#f%lk18%$g|84%%8Jz#^xBC&dHq`NiCR$L&<NWLD>Tl&H$mJ$W(K&zb08}*ga5q=8GhhPH(sIOCB-Od@s9hN%#;^6e*rk*pX^@g>41Zoyz^zg_-cal5@C6FWdd8UNc7<N6H^X_I_ls_VFWDdR>G?E%@v6^VQs3m!PLVR3+AnkN*sceAf`wb^g1)(Gf+R&7auMDMz6UrfXEjaR8*>Vz&_`YtKLv%=W|^OQ65SiavC_b_2FTeDMe>W25mp26)8s<2^FOHTM0`iqo|&~CCJrfrC}o)zy&gllYI@~Y_{LvdI9e-e9o#epalxn-GC$Y+8MIFo)^WV2s@94c;&ar%ITWg;i1Cyfif^_y)eSwNB7hRd@UJ}0y_O$?Lwj2_P&38y{4UEI41-5G&F})1y%L3c%%0(hb~q&f`>DtmzodhB!ppXTfu^iw6oPmF3EB7)FQOBR4_SBpW?%&#o6fBpt<Y}&SqW*^u>F-cEHaEFA6-X<o0QXefaVluJXU;mYY;E+~oF<j&tFGIUiv8Bu&|X>Z%D(^k|$=p;Ujhyac!pHzPpeL?yDodZga-ADs%N>N{thxE&awd_eFI_<=_c)>Bbv`Q#LN=<pSQk~~&It{6;9zWK1atQ>b~rkH=Vco9)ZXZ6ULwcWmFD@Hi>CK5Po4$6CgE_+<}kZoY$R3J%SGb^BaiA)bhPyug+>7_utnA5zoax0Bnwn_*gaV)aEtoG}tvc>yN9NkUL(QutcndaaMK=x&8;+Br2#oW#L83jfxF*FQyRI7l2SlXFQ<R}|#r2rksK#K@LgB#DMgvFoZuL2n}S^M(GvC0l`qQD)>fgre6T+cTzGIlZ^O{&b|r+2|$SasCH#g|e}4vE!h>Tgb6ZS7H!J+Or5Bqw9}zquNxCA;A9B?4EkDX|^IV4;?Kuu_$gZkjO7>6CH3o-pn?CsQ8fpNMJ})ae0FD-n@tk$@5ry-mhLd6B9MsnF~+fm_t;aEEh7Bl1PE62b5`tgpCm&;=F&53_@(L@R~wei#o4{SOQ+W>MNCCFvjNcY~bm?y9GsQ$!Mj@|}?aj9;MDgse!dZeq|(u>Zur{7tsRO=fUWYvFMQiiy5Mx&=C(Hh3h601&vu@_0I1rx&R0qIHiC*lo`SNt#4DGuEl*vx<l|3BdC%&re{=nfGW1@M0wgv#`m#|ER%H=*3!)4i<7z)7DYr5?8e0|FXXl$2G`7q`2H^0Wmyl8iMy&rapJ#pfe$h{yxBsNd{nhY?J8`HyWT3?EZU38JLxqohAoWKGSRGJm?lk%v6tI;jOZ93x2Nxr5iSx?r!-g{I5xV{Q~StQ2G?K?jkd}C-)Vog++io4l}*z-4S&3BQx~MD8E3UiZ;evf`^h*eK$05utd}bx+(dHUSlS0R^WL;K$v^`#w<gS@m@oN(TdY)iZ*mThI>dK_4BYF#X58@NooNk>h%9!6g-~TF|AXwBV`;h`bd5K9W`W3l=OS0-omW|oNOow((B1dpd$zj2P{zxy^Wz89A)rO;#;<c&Xk~-ITe)(;Eu)4I-dC26l9?qZ3j|oCx2pvthhhuQI+tQi-@_Jsb~c54O(#J5G_^2-B6G~_Q^9V{~sn!idi?zyU63Km_X2hIDWuUA(`@`IevYe^3MDRVPpor$3eG1jfu_`*2wLMU<8pe8ma~<#N3;Zf!Y5QO1crSNy)vUuYzXdT0;=Duw;r|@tO<oj5<{FP~MnPi$Eb=XsjlSlr#?~1S~F)RRdygE$_=p2%Xl1en<u%^#a)x&&F=P@xU<<_RR<4aa>G8C3(0|qnxc8K<<42P(|1w9_j7>ycu%#0iry*G<gnEVE=KZ;c`9TcRU3^0tBuaNMNA8L!DWJF?f+{LzJB5nzhJ=e3ql&>(=Y=y8@u-Y9K3trEH(Bu4N5qJCB^z4zV1y+Le*5p`0N?P{K0#rgbGmX_W+?>^4*(Os!*@%(k|u=BX;~dfRH8#?3)^)w+~h5g3_cGzqAquLFd9G%TZA^lzkc8N*6YYv$AjFAE5eGt6xw*K?Ect=vFa<|9Q&l|$wZmQCQGYE&#M3Fr=WT8s-$p_hjqNI=ej^D&zie91gjeCQKKT3V<$Bbo!4T(dK*E*X23sUt$_(#;;eXd+Y$`E{|y-Is*n_V*^6qfeJx5S;{d6}nKe$ZE_rrraJ%ng5Flo{8Fyrafn;RHCOt6$hrS5@^{94nsSFKtGtnJ33O$aBk*-za8b;OV|gf8Ex(cbUF1Qs71bb52NMVmN>Xs0FuHxJXy9>k~z|YKkIAAc&|W^6uYMpf;*<wz2k^O5fU*7?*Y+ThDz&PaHwLB?-&n9gLW{}XcN1i8)pDNtQDZ7(7MT8$%G7Y_5v<M#GOQU`xB>|h0t}0ha|jh*Kc8||L^UEiK4L`h1|utkiRv!shtFF7<#XX5NnY+J?~Orq}&DvFpfO#Jzg^3JZcAI2oI_`-+yIFEYBOqhWgU77OC%@%bmn?-vvTqOGls;+D`&-@@7H|CCG*b?b|qOs0qQV%okp^w|YQrV|~8ZPqQzd7Rn^~&g?KR#?@U+f{){0VpXyttC=M!i|7sogLe<<iP=W9bc}Z}$+>I|9(fm5P8;hn^bUOYe{Css>F_AvT3Nl9AC45cXQP8SgdJUqp<}xNIRxv6LD5vN03TM`ZRpTZC|Pt(OL|myP!iFIUKhEz8?ie;fI8!M9jYFp7yVo)^oLDaKa()Kz85w_cUb*xqI@p@lmt?DZ}g|*;T}Pmv8#G|92=sx2KKo{hm9i0VLgD`uKW=1NNWN~=<q+o`Lc&9<**%#v;y0zm~egbe0>YRN4{~>V<TXwr;=Qhsnc%?9l|K;?{`fTXQWR|tUm!}pb~N!I@9Jx@KF6H=3Hna)T$q^0R^gT+L&|)k_OkoQL!qhwNSRpGKdfTpufz}JW&dI8m{mV4CS}`#!%6dL}=hDAC^o-UonjIH$dNe(9mkP^=xsN)WM4_a0EUGuc6dowN4`WG~FD6Y+q_~I%Su&RLOTw<2-yYxSOsC9CXvAtDe*MU8Eb@^Hv6o^VN0ww+oe(Q^emyODZ}diWU4O&Hj?(6I$Vz#Y!0Mg1uSJb1Q;AVNJ*swmYX#=W|7LOl(1auvHlh)1DkiJMpr-M8D&k<jB;kV6uuKboBX{cmk8tDeW;igtC#8d&jpfT>nxpuj<%hR&&eqc~gtPsV^qS;ZSRLhO8z0LZQ5Qp|@q{Vte?G#+&)4U%9-ZAP@y<F=miGHL7R%K{x?y_a@7DzxEWvcV%0j@V?sXy`ym-3HQQxF;fZKe8GzzY9I2V`D|*kV2&i6vjPhP$G#RqS&T||Nge7*FCRB_ya^?TReBG{av3LH@gh1IsqmIim4TJDH%Iqy0jlLah?&cD&T#*nKyCGE_I0>=hDLbYu&NxWJh*5l#lxzXR9Vrb8+#laVSP5#%o-eK`mriGU!b<;jBMBKuEd@48)*#@#YV3O0c8(|mD6?bDH~;%!u|7@2p_J9(%tAmEl#yhln?}OHd=|YRYXsLIM$AxNkF>pxH=3_OTjV8VN<Z55s!lf6+cm;5p>T@-4pM7PjNI95KYLKM0~odx8JHWO-J2VaS5VHnb{~9@0qBG{f-Joj9w$<?TbT9MG(KZb=wpIn6gm7`7TtLYn6*OJ;?Hjr8tQ)-UAsoVgTct9D&NQGa*zHjUWb)ZX0wi<UXjaUS|lAo|x4I5FCq>n5<xDj|DShU}W>vvErXGz=P|IU+BVf%2EXat+u(ZH<RTJds@<+&twGFiRd9Ve<jE0N)4uaw;#?rNIq>3h_b%$Vg0JYA=+qI$HMvYC+hD7TD{RQ;^py#rF2`q5lZ~)Xi+<z#qsKEZ@KTQSLG+O^4r8V`g?71KR6b0&%V(u>+Q|>smK#lY`<~i8O5-oRBQkijzawfT#q}hF~Rubyd88BvjCR1Y67gJn4A=+IcOA;W|i9>2q@><`=rZ$OfkFp%_3FMn~{hloue5ygl0*Z(9JR8!7`44a4L@gcBYe;2j+m2b(_cpO(k68=En~$eHYVyAgM{np@~8ey$|`wh1&PSfEvT8<V@ktI-Nc$0uw6GUbQGguevDK`Hkrl+F-IbWQPM+1sS14=&6btDCIrv%eNWwM>dRrXYh|0fO-d-r|{JtMQGh%PfW9aiS|CstgFW50c!h;P*tZ}tc@_4a?NOfDUcI@oOBz#G@j6O1>*N1d%Iy<NW_46h$woOf}gOgJhRMZQ-y)Fdy<s+h-<xlI+cwQN~l_K1ba11s?DZFf+PE5h6ImLX^H!M8lLKVTPs{~h^;arNJwPz`X9g)8*B}yWwn+9I9R0ak9qt%rV^@oI#fThSUUHEvAQn%Sp7Nbg!|$x=^7`9z4tUrRLC<Lq5G%9=#k>4pqfA~!Zb8%VyFs+<>YPy-yGjuztJJ!cbs6ZAactnm_tjo)t1RX^nGbcAm6yaY5ilwLotUeVD@ASpAY7f78*-y=*S>$r5T<A8A*^C`_&Ij6O}ep(;>YeMQCfm(&Fb1Xx)?aa6H(v5<&6>ZwFZn!6hdcTrda{eq5;b(gk}E(M%sV$(?}EKV<sLHD>0qpT$lCkQKW)IH>J3oGQfdvo*pP_yhf0kceRf+;Dg~32`Pkj9l<Zb<%*Yf<4}W9~8JazGs?y6^r60vhQ9GGVi+*v55%+GR(v`Wp_i<z==mT!ghI5jN^VcVO+>`I*&I;jt#h^<DUy#ny$YgZfqzll$NO${3B|?12lCP?4YCo62T;HXi>8Q4k?+!iQqZGB&X|+)1DQgjUxt*sN-2A)NZr!)2q8-RD#HTFTh(7ex~KKWeU@BIl|V`a_d+V_sWS?5dqbfVaF59!yF4oJZ=p)@2DhNmwaGBZs8|Tc7doDcf0WkqOa@qmW}*W99|=EGC?#54Q$oedN(eDy}bPv@7G46itl|Z9**NsJHMkdRRyb?)UxKAwM6I)S#IWt1my8bmY7*?uCkmUj#R)Dbh8I9Tb2DHZN;(;<q9Xuw8B{?9;sGkQ0Ajsr5rup1zz4m*b8$XXg~GLWtzkEb1t{jzBSspg@YPoqh7{jm&>AgaiHt~^c#%f3GrK84od7QZUnib6AxTZra@W$qUUvea(DUUwyEF_y36EMD;DlWm1sAH`q@M>X|K|cuPe;g+Vj3un9IUT55Zvca)PPoQ|kteNz?nIzUT#4_qK{%vB)_Q@crK@g@O*rY)%=UHmTuw64Ro-{5$=j``N9p&T<9Qao1NSOo{Q#zS_5Y{=?4727Ztxx5CpZYHR}1*Yp%aLBR_zaoM${NC3vdmmvclpuG+FZ8xoKmU@FjOV)mMjJ>A7o(zH`1&<|Fe}r6R$rz}$LGIjPWPX$uYKH*HaS;sqnrZNms?;{U)I|XfwVq)BGO64;>AHgi@r*%zI2V;zfkQwqeV8Yv7}-0*j}U;uxtsS|S*&RM8Z$XAi{jZ;L(>Bf3wK!ZCy_>M0e~O*H{=bXKqHYH%Hjuv-I51MWmbq%xM*XMW0E$QOuhy-1rt$Qih_946h&8;&dbEB-YARL<0Iv-t)XKeW`UjFlCs=Qu9-xGf|_+2F)Xr0(~(x{V?@I1+x}2Z05~#tpTSO-u>8OL>}+XcF{P6(OP*>@W`~dpOf#7s++L)@EZu;Pa;56{M2G1@Ri=yO!z}uc5f*e5kc~y^rVyklPF%h=jMu?T#`wN+)A-dMRp*5zj1#+e1^wxr<TnD8L>HpcK84;r@axXv!Wvj~U#bC;u=YUg;so<NZiqS*VpEO_N*6&eMPFOQLD)#uu<!0Y2Z6OKP4IV%026g$)ArQP3oePfpk4|-eY*vXQQS=4O*JkBP2kGP@&b%o;}jpd@@d@u9yd+sQ^4H-Qb86I)nqqCXan}FJIbqBK#D9M%_$;$D2*3AjbL?2?#2n|I_BiaN@z!fI%+uEpf4pHO*x%d0h`3JzunvtF(NWKh<7o#-^_u&9hwA)#QxO0*ujmCtMIPYh9@sT#=}8fDQ#>_aX9F2^HXw>tEZTgoxmF{HY;z}kjsSQRJzG?M<d3Ca8cSs11@@*$xDj%uD}JsMIPHeHkhPva+(^sD2HlK(o~3VmgF9w&@k$%71Bl)W;76oM2vte!g7(6*=Q;sZas|{io6a;D~*WR&@^AEF9``DHVl{|IpH_KZYl3TAKx=mRQdLJvdgcN1<5n^X*#BgI<}w#;x$yvowoi{t<*I2&Q5ACxh1bBK4jS&?dkIZV9UFPNVgl_mv!r+?YtuTDH#f`>ia4BMX&DSr>_Y_^7L(i;I{%GGWIVEcb%R1nmf6f9jtcnmq(gnD+-D03rLekP)-T*n6i6hMpYx^&<~4JOTJ0R^}wE&h7@|PX-t7h<%WJy8^7(bNfXxn?;#){NMg@FC`g(a?Jw9|-2Szo(KB%2lXc}GAK_nMAft=C08=MS3!+PTT9C1oS?Dj<);LlEl$9(f1BH@}jIBxntfsr<RG-y~+P``VTi!=XSZR9OmsvEzIq116e=n{K%4I#`rZ%7n2R%Gd;~~TC-dH;c+UJ9@nvI**cCs{D4w`XYd!5s@>>%VJLk7)3(>pOaOnsDcvslqHk3s!AXP%=M6hZEwLozF3v9tHqvZJ8M8dV~>=QWz=Vg)(!;F2exgE2;Ki_DlD*cuB4Pr+$c$hC1PtybAHK~@?ReT`5t)9$q<PL2{Vq9)~kNgqN`pkySI9%mZ9C3n!gNW@bpc-;X4`vs9EyOI`0Ip6UY8$Az3rWR-IQTjX4q;;a;6HVUF-VZHHyM>;LJu94bqtFxmI3v25GEyDUOa$^V_hxO20OTY0#^j5@RS@_2dLB58Y9+G0+^-)=oGv3(<?+|)D20>L7o=|!OdTT$OEb64i0It!aDug0I-WN7M37NOW_wbqeC|+(tG6*SeTyhtn;_P5AMuOMqJH>|Z73+lnS%Z`D5XFyr<4{NG?A1^<TI7r6sU(4NIQc_VskmNJWeCfqw-kOT&gRVT)E}+cuWMHhjM)0J-+93k}VlI-qXst<TQd%E0sHlo{yM1$Noet4GQ3+q_J5J(tMNd^+*-@I-bhNPDxlS!RZ8}MgdX-Y&@D?USec!S)*Z(hGJH)hO5Xj%}lkWqp?~eJDg)9J91#ITO_gNa9c>WF0%(hlv(#j=fn>I>K{GR1hK|!E!HR;*o|8$%GWZZH!gP`^d@l0Oyh0BUh!T9d={e)=;m3hw5(~<PTuZ|Q09RUKbzhkUl`fI5-r*bGYdpy7vQL<9|NC~ZnRughm?93QaKX#2ZfR5XLlYMk(HEIt_Lfl5}ZU7jr$$1ar`;AuG&z+@j-VixuMp*+@%~Jm&V!{v3(X#?H@(M>JO13=%Ua-_-U`hVd(9VYA)-MyGxUncq!**)d$UDD7c~oWRgtrvspH!>!$R6Ds|hQv4n!&TDY8;ao=m~NQ+&Dmi<eveQ`YW{5kpTvwWdHxi9ui=~Vi9q8qc;1X8~5CuaF<m<+05o30N>a8pZR(p6E58E0`Y{q%$I@pphC%n~5O51qLskBba9XYumqn}BrA+nE<pEZ$(+jfH`1=sXiyg2NDoEa!e7`J@a_tEY%)<^c(2)!@(-@tdc>)dp|}@^o*^3MfXag2VL?d&+Gr{YCYn=^c3~t#c^fgvCg456oM`lB`s+O=Wgopa6_s9!7ixRVU<%(nR#g@A<vJt_y9MZ?c@=3y*YY^p<9BO7T{p5Ie?DO&=z>NTFMTi~njjyQ$HXfKfKo%?CwFFb&MOFR=~MO>|h|5q)Ns%np)e-V{6>pAgQ`m{RQh_6`r>oYwqCZEk!hD%mBcMf+4}a7LI>J!_B*lt37W9Bbm$MwFtKrmx>AWcc`~^N=wXbtnOk&!;Som~yn2z8L1Nz+^kd<2ebaA=Z@+=WHS{g}(cpA+8OY2s@nhn`sx^Lvk(;MdzHVJJwkfk)-StIuR*=DfHPaF|^VQ=r2<w-m)ztIFc%Pj%6&|Yyh5Mvuk1*xw)fRMSg1Ra<{%KlY*MRak9uHQCa!VaioPb3NN%C@mhzU_-}{!nFMf2hfPW*Q^jSdp?8NJoe7>l9HY??8S4Y$l#YE^{df&zab~wtJxKG<^XZlTY<R#+RL;I=t}9)_F7A77MkJT_P{>s*iHo(C_d;%cRqG8tNtJ6!^)h?eE^im9F~=pCN8$7m0hYH_oMO9P+Vv~BBiElWRsIRLNmQQbicyp~`1Vt<TlY(KppoHwITA0Ouj()<wqUKrnLq%yp~Vgm8!^S0G|S^#eRWv_9}Gr-bjDTh1OSDi+HpnUv(FI0jE@SHUw<eXRR+`$sWGuWut>V((@s0Wt%N=@Vi*6=d|ACQiYLEdmH^5u;o$`4Kr6F8SBfHV&RZ+`sa%hfeV1~s{{HcoT-^NHmhF9`T#V5y$q8EPj&wsY)|!b@MB87Yg9}|$Kosi0pP<7ah2y<>$oOFS$8wePgY+QS%byOIWrb>?viF#oyqY9~JzdHB4u+sxlYx@uKG$J*f(gwit#dKy$KVn|+B_A^3;<plP%%oNL~F-(him|0mP<RzDae)0iF1^H3U|igJtUn?hr_w+IC+t}EVdQtK{cSRWNT^?5vv>5eVYq#H|3`ZcJrw|oD5gy{O7|Xbj<`1cT~C{CasP(+hU%2u_d)6!i-e2Je{xuo7U=RgF1$6*r`aQc374s9IPG-q<${wV2z^*24*N;nreG>q(=-eMt(?_^8z5+^b5I)09m`$lREVAx*tV>V2vj*a~4s(;UFC32K)2imE@}r)sNO;0s$Ya3RT0(HmAbHc}}M+*TRh3s#T}I`~~_XL(R(#7)rR2`CAo)^T#6<4#$(=%wJ4efGh>I0^SinRj~3%PlTa$F~X+Fiyx6Pr!(^#x&A;W0oo{&_u_XCB#FHP2-wvGv!o_s{#rn!EewV1*PD3-VIR|FRMT-Nqkj=6iZC>(70ye144xP4g%fKdPFmr+h{T9FYx7E9ZQAtHN7!Yeb0ET@e&+B11D5AQL_$Ib?uH;o$TX164Bi|H?1dfQ&{^d<-b`j?m++t(A{m=U-4hV^3OYb~DV}D!?M|`m#my*J#k9XR#etn)>z1blzy=qY$Qxz{XUb{g4}X6)XWvqT;&Mc*oW`j57Qoj;so307UYZ-*>GvX?Pp|~7jhSjG4fhzBL3vEE&l|@Qx<=YEOSb^q?5s9q7~O6?;b{}el#Zy3oFh3Tb_oStCk$%0IQpsx!v5qE(pk%vN$fHBuj<tPt=fDrG?^3-Vq_QSaC2{a{UZDn3i?w8B5KYQu^kH`G@Q~&uf^p8u&#Ig*6E`D&BKX6Ze{b$AR>i$0U|hWA~w=PhOVjGK9#YE5)zXwlI<We8ouHK2uhEvG}sw;=c6LNQ%~KrpRGq*17+&uo{*Y&<X;RDaE=+D8i%+Naxk(Z#86&W7cxz7$qup^5}CL4au#PP3q;&9HG&{Fpn6`(`L$|QWRp$QBXxF)d=3K=46=&}XzU%zspT00*qVl5JhM6V1A&2~cbdXf2-WbE|D8)-9t4_}vO;P5r`sNM_65cw*z(9jkzmtDR1AKCQ>r>%$0iZd^oJ4uluz!a&TN7@BkaXTnT?8j@LORxkuP=3cxASl+(0LYO~aSAy&b)*Z|)*AwL|TLVbF~s<+d}r>_W~oW;e!o-yIG#nY|l2m)^hnHe;xI8Mn-wW3;iL-&V!myOKoRRGu6_nGx{D>!>dOVqS0Yqq~q;4F&&;rWn_lQxGR2Tx%pQmKx_S!&-M*iGVX-Zt4IBwaJkI!cKd%2rh{a#ST@w8aeLfZo@_E<B-Ag=z;RFCi_ukP9d~{vhXzx%=qtPI?2R6Yjs5y%vy;6tELG&<t$mi(C77}Mfa@XnN&1P?1N;f4r|NJ^)=ZCKv_qphg6^7)WDKg3#zpc$X9CNiY{w5Ra#Eo0W`1Y((j$${Y(p#?|dC`EH`*Rr(qZp*mf7g)Yzmqc8Y=}o1Z0JQ``!KwQEyEOy81B^8r$uR)zrG6i%!E$fEHm^|fTh6oz^Iuc(EZfAkGMSN=ah;W)j2Fg3iu&~6UAyEwQVBbZqsnPQV{a8MUeWxsuG?dscvHCX%~XY!eEWO^ntU+lUH+5du+HqE%Ac?b9t%VT1h$W5|^ybmod>e)+VtGf}c^|jL_ja?Bs2w+cfkj<*%+7Zd@f9|s?im(U+4p+13C;g)gg_X;EW!Xipg_7RD;82Z<QcY~@QGuTUX(l!Ca20J$6lTC%G@EK@eLoy~41*Z0iRL;GHF25TP3Hy0xNBk3JK33DFY~)meOD$6uOUe#Q_5&`MKU@&_1^(>Ph-xz<*pULszBT9vD78|?o74t;_1NXV{5(Qlo7J*aGSSfCB~D!H~I%IePCVs&SkRdHPbm@6s;*K;tHVtE6Ve9Rm=n8lO^?cYv2^mT2s>-Xx#_nXeE!HLK>Y$LW~qRGtuJ&7iPEHP0v!QMFc^ZDOaXStSJ~Fy)?uUmFXY6*|y~0$aCde89a+u`%UUZ5R_@}T2#H=Ybho~KoI!QUC5T(yKbg7O7}(^DejZ(gT@xQ>aooOz1IzQJYQJfWyjr1h>D^A1p8|U<e8-z($pwb>OiI2va8)8ttvy!1^{B}M5!GP#480HoI_~8p6~NUFt#{eigfD7hAabcmGjs9`~w3*=SJI?PqL1v2{`L(2=DG3O-*;vC>6b&-y!aeuLiIOI$Y06NVpePqeOwx6ydU9&k%LUqx(5$gFxZHpR>sV@5xiHJ@RG}PA6RZ?f@QpIA_6+f>9h_Z?qU)iRN8BVr{-_`zQ4G2cFh4$UOjtXW;>GPuhI`4|^wx3S+o;av77#-f8%DXpJl*Y{(GO*yk!8VJ6XEISKh25q~T_9jkZ}T!rdnM~pr?D%A7E<WNc`esgK&lh0%xp?vcs&a)gjdCn|2DAtS2)koS+BG}q9?c1T7BV?vXGw^i^!%9^-d*G!wxzNMq@?|G6HW{YZ@jV6EJ0OUAMV&v9;ko?3qbCbzctD38!9{)G<dRWQW1dO4eIxEyDH<7_>Jug}|6wFxtxorAHfH&Hi}vwPt<IbMoZzIKwGjzB3rh1tA@XN9KCZAsaNCZbtV*@5=KHzl$DA7O+CZO1BBM04)6{H^b*>pr-D*U&#D%OeuoIneP2R8+G+shh$^~uVjc9nPObmmDmi;3!#gr@)4wN+glm>JhkO&2t`>TFgb2|3$7_TMrPz<*~(MA`RL<9d>YlZ`g=^uH{$Vl1WTx1_Z04$7%CzQ{XY8l}!P*51DX*+1m31;H5Rs}v3TN`8#WHi&E*tisa5V18f$LQqrsXLPGUmiS@OFDWltA%pg*{VzI_xV)-<Xim_v#egKpG%L_0*JET*4P;t@;M+BOF-`QPzo?niW%*yZrc|a79`k%&s;R}`m}r-pq2!wYXj&{EDM(5f3ENRzd{mpkBI#-7q>b2Q74b3sVKy^QGinE$@Z+otGZr90c+OG(>}R#qx58-;`n`k4<wBSG%aHZrz*?Ri7p-=9bone4y2kX*+cwH>y(gTH}Jsd6kkM`WDPR=S5a7>_sqFzl8a;&)`3rgcmaVjlSm}4{X_Q$fUbrw@HDo2S&Cq!@Gdn7%Q8g)$~p=vqa_PXoB*+$y(Qpf`t@J=Jk~R4TjV<fbq_T!xc2&Yq0BPyg3IaO9?*QA7U618sb5iN5QQaph(@s(AqRop&bIMH_=!RPbOFb}uw9=bM7sp)2jplco&RRf9LA^&ieduvWF?%eH<zjMWS(Q*Cmk$?qiPVVz(a|oKE+i<z9D`lYssTtk(rT*J=IEFG;*3rlJJLgnBtwdO!>c*!9r-0F8qyvMWtF>TDJQUo1G=r)=Y64w3K|q>UBPlVtPkr06tyFjJd0o%!)pbeG{7I0QLXNz4@3nW~+^%;qtslpR1+BP=pmr2f$B0l-=ZSVl`-EvsB+?y>Wq7l~}%01Dxip;M-=>)o&3;W8_;yg0$AQpfo{tPmc!OXa!p7L&QGI8^3%eOBz=DLr77Wl1j=huIjXsvc%#ENh?u9E6A5|Iy;q_B+TJKxQR=B&ilSDPNR;R;U%jM92p0Zd|puDn<;*}S`7$Jcb%q2{rZ6&&C`I6O23K|xzx3MoO)my)+VZ5ORBPp*TV;XtNDb@s=~l)aLmc1UOz2mbSh>(<jv7PVF8!WqVh6<em+YNtOAp-=%DS)soXGf_sp2&F4=HahiaQqUdb^g3UrkmC2M@jELL}<+gg<rrs%t%u$Nk#5c{1HsNdR>ed>kpD{%$3;cAKK7ia7A@Sz>|icaQwb@N(NNRA32UovLqXIFmRR&3TL=K`Ic$S^)+GBAh0+O!bjDbpmajr6DXLFm@Zy>c#rLi6g)7ZH_MIw5TMe_du+KEoJWOr8U_K8(~O{b5e%C&F-rkZF`$`@6uL)>nK3(%XuM3|3+M`GCu3NsHMawK5%e(pCQfeJI$%(p4JLhAH#d49|*-KBQA_;jRfIXJfthEcrC{c-1BMe<_%Z>IyMZp^52Tzy2Dem<HMrNE?*SsKvnp4Zowo9l8}_w}M*ygFHQaz!?GyrVWA=2H8m~C$&rXaK$|^ZYl`edXncWb%SBv5-T@&NKQhs6b)3ZimZzw0|@*0V%&Xn=$!UD-v@-REpX8()1TU$R;YX#%_$)Xnl2%$-$C-g`ryD+O9xXa7NT7bv0Ljzgf)$cX&e_Wjg;khFm2F0Ha?3io2%LQ>$@i}D3AU~%^e5?H76HRmyBFf_s3GYH-<C@K(0-kEf$uw(aa6CJ~33OuL|8QSKIi&<%FQVcMR8*UH83lOY9dtzts>9s{`^iB{L<>kD1L5haQH;J@Va9QCRp0)9G-~>co>s{w2kB4o9atm86dF`1RxA_`RQZ43j#0h%OeeI7yZ3BxL-}dp_%f?VFWtCeNqN0)YL!O|(-5k~lXv=_Y^es?y4r?}9Q1&=tSvC52x!^n^`gUNZW*g#FvEGNj5eHSSgY?4kMj0>VTGQ+@0wLWxhD<pq%s4ivThpomm!<ewY?I;wWY-b*Bt&U772M2r!GIWJ7(73VusRTN)?sANlPE;s*qCBC~B5{}R%F(wh+(j$UOL<uO%L<|<rgH85!1XPIV6Qp?5RC`k)s4~n#4`C?hAk6EVFbX~hT)z?h`)`}T_bLBMR-x5!D5;Udw!P?343vYT?*y`X=1Q>r%AxRQ(kq#aZ@D`WgoYar`V9Qhg*xlkYwgrigJwxVh*i}`Kj;slV2xN<0%X-Ic8Px{`$ff|_ck4e6$X{=<c~F+->-@Wr~45E;3t4Z5TCh({iQ3eGGJK1f51sAtyC1|Rn*FD$jXSP=W%0id@0)aitC~KaQxA2*E&I@mEs-Bhj-*`qORc+*8I7hN3cJ<1m93k{c7mrp!RHb&1p*Wm6?*H<-Y)g>f+<tdi+iB+26glX?$TkGWrgrf>p>H@?ccMangGq{L0J4uhq%>9UMHjMskGlq4ldY<CrQmpjcxVWyCKHa>QuhpL32sggrb+Vd4ToN^%NX4p=6L<PB57XfjJ}F*^{g)!^((8a2opuDn9TW>n;C96L~p%*oNBd7cwNO<G-+YXc>kA_mil!Av{vt<if5Jw724Je8}oqtL8c8vM>wAlF!|?S!=W`z1hLtopf88*mGN{CApbin))4*GX$b`E8C2HWLVEU}j#A(7(|c<PZVR1yqD&bJPejOs394#90(Eu0(D0ZLdTK(nR?Dc#05)(r^(-`3gD?q+W|uHwiLx3Wbvw%onQ*v)ihX0;X6Mjd&~N&RM*v5MIk9mOez@GjC9V3roF|f0M5;`%>sJnV)>;(|iNw7Yfuwq7m7;a(PQy&?Ul;5)02W+K9zFS=yTOo_K7En#!>ngJh4pgUZW*mS^Ef=lq91c}k4gm&B!A1MCa3BEY>gcY&1$eA?k{Wx@~s<~mSxZb<#kmq#Zu5gRh`YA?xk2A1<h`%i@Zj(!z8!$A>EjJBF-F{1;RK(5dDp75Za0QP|XTJoewvbqD&y*o2^1uN(0oD@iUlJAN@QNe#RuZ!X&{qVzwg|?5Wbdx32f|)eHpt-THgUlx#ND^!y9&O+!*Wf0fgkw0GuXKpE!JP_s+vr{brC$!1F@5ux!Tj-{OQs_YbBGG|^!g-L94!D4pcVkZ&?s-7CD&ze*-fFk*B3nc(%RTFc&8K#^M*eec__(W<dYaA7UWjxOak?Zv&rHzKS|GnhC>Fqd#LyK&<SAEcqLzocc93m*#}B(fBPhNG`gI*aejOSG)Jl$Tphp`5+<WzaN<{~`&R{l0w00qfJd$bbuIu91GFM&BPU<2Z)b~Ej#dV_OQALzgi1NLlyFYiJ_Eyh9NNR#J76dJNvP@6uMaEef~<+giSo&4gD8xeGBCR@Az7AU{~-HCd$D?Y;w@Q}*Qjiwufx;0HlK*|!2_6_=aWcQFn=Docy=eU7YYoE%~7NW%Jkl{FO}T!@!~#VIoI5w6xTC{LQO>JTV`_9L=##2;MUb3SEXS1ZWDMB1}f;gmx!-dXd5aQC4~lM-*%qlA4_NnWXJWl^PMb4DyDPGpj$jE0j|vZJUc}_@zXVia#ALd8-@{DQj9!z>vzHmS&l1^?#WsfCYfgoxeMS=)25nzDx0xW6`uvIyT0wv36;MgGNAEeUF8=*G03o>^wVES5UDxPJ#3|LZIvs<`e`5HV$LE_r822}u!WbkAV{2neN5Ndh1#{%+l;*N0nI4<7X!E38^rFQf|A@C47AWw1haEIqEUslrXOT@$gR_@3t)t9v8=UEX^R}_3##$8yC@<QZty`#vLG$w8P=Ii4OL!3>Ex8V9r&PoS~`7`W+Lhp(<FJCs4=dNiO)pP8EbGFBm6@(o$V{@%&_-ol1hTCg|R+eek*fQ(v?-ra7~}qeB0f9?bXFkG>O8txJ)|}8xwC0qbekAl1x_eLjZ40gvU6*EJy$W`vvzA<uCo_AZ#X*2*+62l3i-xRCK!EWy*7<YA(+Rmo#%mKt|UjgbRJpWk|+VTyO1O`vy(UF2*H0F}PPKM;24N@gq<+xs|7b1*xmMBNy|BrE2+FF|TJp;pcbN@vu6^k7xuBpiy)1yFCY}9VU3ElcxCpORTK*WL}!{9D=!2R(y@+W$pF+?$lqb2jhxRn$c#Tt*4|a49L>ajpEMrfNAw#Qvo<%;i+n!g8b#{RN6FLo{7f3zsM^_(JP2`tsi)C-sBj6oUPBd`XP0eKW;0YZL4PJ!oeYPX#?r=KJjBA@vCloxuf&#am1*E+x=p)qatAMA;9ILj^jM6AS}lu@qKv9PHqqr2K=Q2doY)wosaqc90R@AgV(N*a9~^M4|=#na7Ub1yUv&~b-Tq1)=``8;p1#0wYS&mX#F{qgV6T#0^P@Jnjxwiid`<W2Mi=ATJ2l@;gaYWUDOG11xNSzN!3wSMC|Q|oSA0)vBwzG3W7r>%6^ej0Si#VcCe`m1>;WSdf3%#(UZ6P$rHFEYk1oDS6xk`q~HxgoUmsGO+C<ljUf<@*Fje<%>)az5Ff#^Df~d4iOkCx6#!m6zC@``Isqv2eo;w)rb2H@mMMdyI}RBf!l{8oM^7mSYXQdC4)dH3$QV$#bwgp{U}}N*-uY)V4W>!4r>~^8U^xXV=9E~hA)<BCF=cBi3u0D`<`we1pM`Tv>hqnci3CApJ}ii*{X-h5)VO@zqNg&}NXmrxNOxbPm-(_Qz<KS8DR$nnqfJrg6df92QJ?AGb`HUeWKVBlVzq}!<s}PM@PpT+1OPAW@yE;tF6os7hq@9xgDNIX^Hp}pfCO5{xj7x5CH*plgPw~T%aSf}{~ygU%xyGcsSrps!VjTIc|pbL@f>O02UWV-8;fu3@aoTwlZEy>&;rm7>OX;KB0BDfOk&V#I7?`>d@iK#7Vz6rW3OExhe1|o`-!OZ+_S&-Ap3``1F6(507yEaD=IEjH!_e}tA5c8q^pVbp)eJC$=<<FLn{mk>ZQ#48bY%E=ras<SP)MnJTi<^he>3aHy`~$aK+lDgKK!kCt*7V&DVOcP3G*!#I^GV&chyNsO!Qc7B^fr+zN6kl%<Nmgp^MiA;5SXe%_ht*tAbbZlQXhtSU#wA^^aNh3KM0K%Vo09KGb~6;f<|P%2*d?~z&#KnWuG`J9MX1S;3k!SqIk1Q<xEz-O5lh8$O`C7kPYVbmsV;ATm-qul7Y@1kefHI&7qQHU+tMjm@Lv|3V}M9qSHr*f$}Cxlj6Bck#P@gK__N92G93kX52$che1>FBDcNSZ;=6wKs#GRa<;)%Xgzbe()r8FaPTL66qUF}^itMY;cE&T9f-T>riiBLsaPpkPbf`P#LBG7q=YLJq&-vYcS-_@3@D?126UEer7V$snT%hqB_cp^p?E1Ehl`wbz61n_vZ9))>h|<DxYiSfFXMT~i^!y@vos;+LL@TNyNfKH6|ivYQ&`xTc;KQR1-%MRrKlqV&)59LOj@j)Jm*APF%4Y;5wm$f+UV1O17ZHgLIJnVcM0<|w(kbm>rIPvWI@vB=kc#GubimEm|M0oE~l0*LN}qnQC=Isgg{?M3^og7J+*EC)pYjn6Tl1ANy)U_+#Rq~y_jdco4S(49SX5@1j~YrTXa2ZPvDy6GL=M^ors1bN!lV({zu6pCx?bOsoPyUVk1YlI;Pqw?1SLbCF`ZJFlhSnUsN$$20oUplZXPg1LRNoi-vgIzb9t6xa@BaAdgCJ5M)8NEV7ISVWQZAE}=1%|n#TZ=uA1&*&d3scN{Q&pO2XU<XBfxj7OaOMlZAjF-wP#uWy+gaB9-BAG!FP2p;e?W;lrL7*`^caNOU@`rh&oF$c(wbzEWF01r>CzRl1<?F6d4d|!Hnt&%P33Gc9CE1q(MLU<phtATVfHSUXuAabJR3`!8_l=}rJ&vMj*JnP)7-pc^Vq_tRy=bhPj87oW#;urj_yzKt@%0^yiF^ngpmFm@F;um{~^m+m=>eDZbt|a9MsWnE(NrtL0qn^B5G;G>@KqR0!gpbSFB;LKu(;>Dwdl8e~9_Rv$ZtUUu94&Ob8&sC`@0k;#f>=u&DD9oq{q>1mJ4aM6I*?AVSODeB2iqMq6_?lUheLDCycp5ax<rHY<A)Iquw5`a=vIja9{J076BuwEz8$dS^H3XKsUcbs*Q!Fdx~DFBYDaXGkzbT)<hZi9ti!{xc~iV&xQXwkpPcc%?L@lW&Zq&V2jTez4IP{02K1=)zjsS!1+QFkz0$>Aaw=(y9d<;AQ5`;UkW6D{Bx5|2g^N<FCdoAYhOQ&sz7<?0IZqjhG4Cutttt5TkNeYx-cCTE@)g9ibNBWZs@#rgRV|$4p8&R__T64Yk1?CC6yu_(TtM+Xpiu8Eh(BsyHx!_7>V3>uGwEh;mIW%#&unxQKWvs~b<fc*$GGA|aF+tACF^0~vT!MvB1?16N;$5xDw<mp7pfgD9Y2cKKYKu_f$8Bq4$S`f)k2>X|N6=^J4KS%=WzN4Rk~a*HO}*Lr&5N)y25N3^!;&x<5-1;CX}h_8Yx>4>+e2@N%x;a3XQ<>sZPz$fhk*2)?{L)TgcvN9tHx`+yEmci@NQ`SS1O`SxPcXEb}E8rO@kd&{@J{03lbQ`rhF(Y)%7&rtZ#^#RvT*+Dn9286Zph5$?LKgA)D7fr(96&B53~gNM(#ph~2aF(Nl?qv~a%8~>Q@ix~(pT!lwkkkbTH4+;1J5{3o@{t9Xr^C+y2v)}*9!vBU&)nQhsjxc^&T~GC|dGyskW?A4wM|unf&cS&0y#EDB6Y~?Kl5cb+``d&I!iAp?&mr%>N28xp`AzC&;!2vL`tt*y&SLpLYcU*+Kgauy0hP6^G;{fMrDR_z{xH7Cqseg&54f&KH!lf$)#R)26)8PLa2@hODCBB;0xE7tJVNqF5$O)wkT=o^3^-ZH6DO8F!|bwNAb02!0JuH8R+AB$6+w+?Wb^9gM#8;nGu*7Aj?rIKN?4E#hKALkIOIS`(!U8sW%uD>(RelbHtEd>4TSIpc4DP-ifno}Fn254m3XY!!SYBcQ&42>sO{gm))tYkU(W6<pYs5+eY)R1(B{tgXjbPNeYQfuARgT%<ZigGDr`>e6R5U+DCBiUMs$%0bK)bDf#ZKQTkp(XZv$*=G!h3?`pDAGS{Tsfq$AXX7ru-TkT3PjYw(8O@lV%uz*=VyV&X0XKFD$G6GO5GI^kU0<NuC75F`UbMPa!NH9|ayG@kh_GgyU69txT;vQ$9T5gyXN(cpl1A4$OVq(fA*F$){j1J&j`p{h5*$#c{}kvsBpX@7;gAoZ-#lD^hpMq%yG~@a2Q<;gJJ8@7e0}<Ni#e`W+B&`Z(s(OAoM!bSdJyy6grJTWD>(#Nqm*9zUF)Ls>U2jKo=M~)3l@aM>S}P)&4!sZdZ~tZt!gARhn^Fnhe~m-eNY%Nva;~0E^vQ%D*^bsBUzH{8lUW$F}(nw^h+03)G?eUP`RkSI)Jg(s(2hjHL2v={;<SrTSSFhB2n#+@)1#N#SxAxyT?YIY<Rn&Zhe3c$sRioO7bG~m(e#=Wd`^tj+PiocBWQ;J-HYgh5qfG;M9a`jQQE1Y22HGb=wf!rwGH7Cmsx|40P1FQ}Yf3I35MWM5s_Q+}7Ms#hE7(l0&OgtEVHn&y{ecz8N-oM|2&Egt#D#v~52lTjq8fYsU^93{^af6u=!XtH@~&B12XqRXPf3j)|sA<PSz~_T*~qQzHY^5jfkZl=y_BaDs8(iJ1#17D_TnLqHc%?lH;KpkhP%Gh}|iV%7^&m>fjt90W+otm098o+fGmqu>+SdE<4Dxq*9b9!!$JJ%UYhscXI_>AyFei`>|`kUURaq7zz*ZD#Wf=t))U<37nB*VgfZ+RS0Hu1nOAZSh)GQ0wBbF@!T-5j46IU|O$@O-ZETdZR{VArj!M0T<crT8a_`a+9AV0uQP-uEfx+@P;T07z|>Xs_DnD)~bJB0bC<)0dij{b&Bb8=D_b(^{DuTwwB!~dpJNIjw412h;aJUpc1YU{nP(?6HJd10_=(<qUS_1_~a?iA8Z08iLJuizK7FG&spPyc74#fYVcq`P}I?T42WxX&jZI+k92W=O3qjL4@P;9>S=S>i}}Fvt+>5Ufh5*{-aWF1&kY(t#!BCwI8HktFm!>=i^2tC4S_1%d8*fjAF38&7kpS%@)tTT82<z#f`)TJnyJk(J#p*m^2sY3FPi&lLqj7M|3*Y-Ve_X;%$~zTG3UNDrR3ECa{P0Rga3gy-1Fq#-m!mOQ!4U;LOl3lc)=P#j3jah=gh;p_jUX=iTntTlf0}ZODQg-p09Ws$aVak{j)@J13bm&YEnfbT(BN{OSg|YuMs4Vn17s528WVXCul+B$D0|-q*rGUrRhIGVTH~o!I0k8iq~e)0s{XV1TTLSQPAG)L8i6fly(cwJ?D~;kil1i*YLQ~-$8vYh$hvw-j=4)NH@K^o#SmUHT^c|jg)yPS%Kv7g9WH4RW(4nlP=k7d{ZG=#jaQA@1fEZ>UW;O$AAs8@z#P0ysJ8sRqVm<`OfT8IVT5~cf1Yba;FTc?IUHQz*J1HBg_|!MjPgmD10G5v;K+Xbtu1kX_Os_Q(fCMSk}JHitp3ctEGrZ!Ei$b9Tn-tJf%;fXZf|{Ydsl3_0@-_?E#KMajr)$Lq4R>y#h|bo-1L!<f>H!$hZL$8a7NVCp`NQ8BYmuLISoWc76Oi)x(y_&6q^xK+%z2J1P7&<4zEcbNR%*AgTcZ&V~Qa5POXNgM<{ls`ZCY0{Ezc9=`7N4ztS`SYY<4iZr{LSnH?xagzJ>vGUVaj8+)kxU^T_Ad56;oqrr$mHtbh?F7aH$em2cGXsh1(aee&#9@{$PEJs74$0xL+B|C2(+EERP<hX9N$fvCJ`8lNb0T9Vk7*o$hFrSf4z<b=?nXD6-SzGp5Z$nEPhTa;!Kv3G<C%I%=>?)F@omTX02BX*Qf=2_1{T7C*BQR1@69zbPnsI;%5W0^OjB@p{Fr~9HUOy;&K#&?PyUS1ED#YgMHjLXD0pMbsDLnjf=Y-It^X10()I$#2Y<>v#rKt;@ic%Qc-^r96iba^G5UbPYn!p<UR4AJ$vCSW%vHq7ED*H*0m4%AL`CeaCuP&vGk*90&YM{V{jid%&wscZo@doBs6Ha1>4`__AiaPC$fB`lKIvdR55J78jEYpP!@Z>@gt{+nRWD3!9!s8GzM<6#%4LNM8SPVd?0}rAEL!NWP{RAq5A)gznfptY{}LNXb1<w8WQ_rkfXUJBV}WV<S8x#}+7Mn9R(`X=vfIW3=L%`M9f)LL@~maF*d!arWu2}TG|-pfi2g&tC8i7OWz(v$R|Y8JpJjr03j2PM3=(-yO7w3DX-i9GF|$Q<7&9%#79KhPFc|d^FlF~zaXo>YJzChN#ZRyNjL12WdvbsrC8rI#LSQ50Ohx4&@hFM5e(1QtI)Y(GGZlNm+rCdPh>j10OCYS0S)cI#XfEKA?F&v8k-#lP3q|IExuD)N@6u>4!|t*j3CxD>-einMLt74^2kV`<1Rak^Nm1NTIC;$14!b<3X(Sk)-9}rEWuoTU?Usm*4i-5ox`kOf0X58}3l2cm`)~jd4)jS;7S}U((>dYku_{iYN}m5!e-~bw1%Ug@QWHqh{13j%kaGIew#(1m^)kZ7!w2vd*@{ZPn__}}o6Z<l!$8+8Jn!Ng3(H4|2}<@Dk90xs-)BpSKAW0tYsF5cl8Ctm2G~iqYSOpIYu_MSJJBX%v4R*EAJtHain4pkQxbRSze7Rev1+Z486sP1Z7n2+2{t=!i+>bYZ{oU3yA^GRO-zR`o+!95n0rTihKM181-v&!;`hS2N)NRTj`1vaf@9FYBn@P=ye)mNd>#<Mm6oSp^t!pTT|==`%G=D`u54~&k^S--<BfQ(14wH+Xj8t>%6|cZ^K7KL#)n7eN1!gp)4`Q60pv;n%67~aJ<t?!8vwN-S^(}~iWU%HlAk$-qEH3SvhEE>i)D-TM!*(ED9)A=I$v~Mc6ayA$T#Hwp+pYw#iMYw0RcS$g#ls#@{*Ke?TR0OW!*C1rCVNj@sHc5Z5b_V!n7p)&QNOGPQQ+4CWLGp*FDzS8PX5^#-$Y#x^VhJ6|5@4?rlGN*2ehGf2V$@x0JJQ?e}bbwx#|*ZN{7|tv98X&JJ#q+ion%|0TBHneU5PIL*AZw((ohGab_{;trSl@8{6B%C%-5TzlS3F4JK8n`~thMQdHRKBvVPRuU`B^E;n3iXHU=x)?F%U;5bJXPp((+4WXTt!k~k-5|f7LVf<HB^5OzA|-}*{`69){NAKHsV2VWdqmn^=5?o@IWckeEU8yqe*+<j`EJFGb+31FT3~k%(*3(_rMW|k`+ligTHDT_v?cXv*dkzKNnr<ec-l9AnGgn~6)R+B)7hERmQ@pTM^dWEjf&}$NU=|lTBkRC=X}<8>$lhG0h$*a0i<;IbnI~yRXUVH?>;R-{KU)#4k2R4bgyt95s*NXAzYJILa;p(&WLFnol0GoHWSz-k;?(NnHmN~jutOQjuQ|nj~ltXChuFpXq=U#?nM)kypxEC2!u_wvXQi}WjkpkD?VcBysd<Qq%BZ+BMlm$7;t&rK}!2vG?sUYQlSmDF6WT%fq?@cB$G)sT6LO+618+DpNWPHAGi&bLZIM;J9Shed0hx4QcwXU8i{5}6@s~7T-sE1`?k?1g0bRO*!?Mk*`2xsl~On%Dd2fD7>}E|)U8w|&7~u0su7Ws3MJY;(OhZqKqSu8c_{@Vp!*{v3qarph{864u~T}MoJ&_B^p#XF8i|EedP#YqlID>%1=>k<(jrKiO&!To5vjhFHsTU&DUQWnPes-`(o7qvYf*8j2qh3qSHaYUKwwgs|K((rHmV#;XwLcE_VN<6ky4os5QBZA2iTAwA26bP;K#=WB}PpU*03(1V9uy<QyA{k<wFsW&hFAtc*M}>gMu>lfLwl_dVYc)(~EhmWbJ517+6t(cdSfVYE+HToYScjWo*UVZ^2X+p=rBL7#4z=IQM=!Pgx|%TDltnNU>mT@=H58_BRowWu=tDDDj1t#Mp#b0>uLhKob^-P7Q$};EeZ_jf#v16Q4FgfRtXb0BYZ2k?SmtV|Q`EnoQT)X&EyzF~Fn%Vw6}DIni>i4o83hDP6R&I#?;P57j*a<4MX>JOeYvR5ULw@4!^7SQ0l=H`Jm?M1mG1Ao(z8k$@85f|8WvC&ZWp4n`b|bUK|WVE~f3Z!*!f>O3e?*PpM=ck1}Q&FZu|WgaV(@7k<XMk<}JFV98m$69?(d9%x>ctWp}zLXzh&piA7$bA@duFts~WJ&YP{?XE$ZHyPY<xqKP9?1LmEzT}8N5)&PftS;2E4CHwyw-h$ZRe#U>;F-fjb5_sh0`p{ZKyX_X!dVn9V2DLG`p@;))1A&pfZ11+hx@(Nh#A5m3W$KV`UiXwehlxZ9HVAxx7=|x=2&s%i4;Us5^_C6;&9iOIGa8n;<2op7HccCC$}JjPtwAxz<b{Q|!6jzfOyB&er8y_m7pfQtEkm3;4&RK0S0&JiUIXq#xB*J3*+2<}Xuw>wD{zj(N=ydA+$(uvCVn+RI|RsAZ%S3~TXHu4vI~?Y)0J<M#`h6~lqXfDSeLOlPhXV}3C<@jNJjv@M?aT3YR;(UWHT_a~OuVt?Id&-~WDCEfbpYB4!Kvl`<`8}<OtV4tx%<^q?BG1KK=f11DPe5_=3ZO;??DsjsxFTD`s@}0#oie**$fwrG<s+Qfg!{q=BIe`#V;(73a5TJ=hS`ojLDvw1LA`2;)@Sq<f3``1IsT35fzM(ejkXaKe{xC^pN<JQrE2u=*Xu_lc00E;=02m;YisZp?Fd9vhB#iR|q#{bw3r}X$P$dmCFr}PghS0#k001BW00{N#B+}``6(lds5guPBJq{R}Q<<P0qk=NFmQ2wf@vf32uoKn$DY+)|DcAs>5R5<D)x;k9I-%<L4RqMm>!f*VYx%!}#`_t{$3r9Tm^_UTL=uzd;2s1XnU#hDbDOcwi~F?@yg)Guyq;kJ67voP6yT1>5J8p8c=Bo258YH$2g#S6LWR4JIC<anPx&1OB8)J(LHFZs_9##jl}8Tkv`3!>hda$EF7qa+iCOIhs6HYy5zb;2g6k|NmH<spI#E`F)e)@raVXRt)Hsl$#kvM8HvfH9bj2U6&xCTOxEI(SG_RM6{z>enou%BEI?U0mBLixY&l(V+Xri7i$Zad-8B-m;2JWw4BK#mGgZve=OJxkm_1x0AOJ>pNOVK9cQ_-M070c`-)l{2*V0#=U47O>ZLlC!)Q<@ve&;kmM-~}li`rBrQ95?y@&mgclB2)$dskY~g<3j5qZ#2WEe$QkBm%X+blZ1W&@tNaN$;l0$^x>rk7ysY8bd#C80W?_6%!fUblD+Rh-5geEY))0;ymTPPV8&o)HtVB#&77y8;46;{YOc{@xWYZ8&+AGFcQU)IAMleh5{n5$j$;MFY))Zw(P)+8obFL(Baj*!kn$o5HXwj?Tu)x;X+RI$&;u5ypu%baIW&KhHUnhLkf-}`V4kR@di5EiED_~`6>j;;_DyHOHici*#v;dN@~G!Xh<ayoidqM&YI>%q6IM2nV|+3~;_3pd4gA|&kOpv%3vG-`*bjw@H|eYf99bY0xp`Jj+SuQ8@lmMg?ggV!rO{f*d5g!Go?_776mXzPf8<n>X{8h(V(xK@FkkAN6^Z<>E}RQx(KEIb%<hh4>}pW}Bp*y=w~4yd6N;sKA!Zt!dOCF<WVsU9*Tgi)>|YX#+sL)_d?4B*Y55rfe6Hv`-icphtmqa#Ze(5ImllenD5a-~{)o7s33M=-TX^{v1l=Ml<zRp*n+^wM4W$K4{v5N}q@Z_TZ=K#(g@-CM#-?3Ia?R*71Y?In2`B;W;Sd)J7=c1K5ju&Earcwmwkfo<)fFRiNxewSrDOP{YAf{Id2oq4R-LU<X~*p|bAu<_#eadPI;Jhi(k{7(R6W@uMK|s>rl_=SOe3hO79?VL9E-KE7P!hv@@54)&&_#HOw92-kX~>ej@1p|p4uT=6}pN;0auWj7o8d!IbS_Ndu|L6t+w7J7R@PgR<e7iZ7xUI>8P|1!w7h@z^G+}><net%aiyTIDZRCd?insIAA?h2l<fqIMABb^<*Dq)lf>m1?J-TF=*uVjH5BkBJ6XNm?QJ@>vQr$->iu#JN1hSlg-ne_=SZO5&!-dP=0lq*JMIXBqC4%x8VUdTxb@riF!Z9y;luDF_AWZ>B5OWKQeC?<A@1JTJgizGJ=r*wSQjT!q>6QdKc+n*jW@Q4_&HJoeaCd-JVrJRiFtD2w6v#F2d^dm;zU|(a_4}YwsheBSkm^l{%RxExFO9p-9%o9ElFgXK|IP#io8LEnPqo&=v#J#WvRMiC7V>VEZw^GX9V+p(P2s%D`3(S2)tVF^Oe85v+YnTRCI9NoEppOU!dAi?TC$jxMtWW99hDSMJ9;-X#@%{24DsV~BY4Ooh=>`@GKDQp6a#Iz16g`K+|&(Q=mc*HOAC2odR4(On{slCx~oZq>#3*kd4tuUw~_Qwh4b_sD#cgrYan1SNsOle*|#y#%x(vVv~O<xrKF9C}9=FRM~l_RNIUg6srfIMof#%aRV3f>E=awAZFD;}$Ri=$>jdTqiys$uT5&8`{et!H5LH4fYQV!!Xvcx(|l}=)MseC01Q|ePOP^K~6b~H~we`wVzahTTqD5PpYZtM-(;Tj`>BIU4_^i9~DjFDE<UYDJ2Z%G+UF)vV0v4p&`q``>1l*Sl(w_L?1k-`&HLs%%mbrhPY~+2iv*r>Z70<pfH{cj@oWQ8ZLSm-Sx~bgn=q1`PtvTI(n!Y5bqP{)~YnfT3r7CIH{<$9`k)DoU5E5MoK_&Se>%KP!A&TElhc?je(8D5_b$NPgaT;l9QPPFj&qj#|u0Zrun2|0@J+Ny<9!~u|b>}ns2o2Uno{mle8JAX}Nk=WhLd;(8m*a!AFI=1&57;0WBI4*+_YsdNZ~IyNgv(fyDIYzzv=`9=Sb8u*Iuk!GI?>^ujSeWc(g_7@dCiUln2k7~2f_)}HwHISQKGa9D?omj}a=7f(Aa+R$AK?mwPb<F#r%K(v@#D)e|`RU%9`6I_(Z48gW#rogQMSSU+U{o_%p3<G3mTx~*G&sD{+kgE}=l*{1HG_Bx<B-2^De3e82+}_ocq)r5GWWI;NB>E&D2^X2f^=UnL+u!Gx-4j!Yz6FBK>=Y*6f*u(k22`OtPaoT5-rW4m?3ULDzB2)e2Ehr-D(Q#ak*Ri90U$WvW?;~YSJxAPX$56XdhQ5o<>nvDr4bg+%4X*X#n5Rv#)aFB)$Q+|Jep?X0wv9ZRw>w%UdTpamOca;rZO{kmb2B>sD@lj;q-Jh&&Z>uR(3#%Mq~1qn4K&NCokX+La=?Ht4x^_kv5Hc{J}}ecle~p#e?T0lA`2Mp7TLNtX65}pq?)dZnMJ33dm<-a*p#j=f0Mp9hy@0Bm}B~zD7_$lJl4VHV8l_s{?tt_|APhs=*4w5q(iYi4xmR4N^vPP}LWv;=j{tlLH&S%!b-QCeTQr2xy}fv0t%a1amTpPN>-e?%+YDpXA@1dYEr*V%!~LvHa-M5W?fTPNGRP=>Z9Gj)$0#HQehVWREmtFAu%AiUCiT1G9U38=_k)$60bPQWz}&Xo;sp{T@0e0B0SH#c-%qO1{(-A9WpmZ1jrq8odoE&L)mB6OwOdf3@b?q2@3^<(R28e120%myH}an8Yl+Qsbe(4%Jfvfk;3d9Xk(XJVoz1DXo-UFeuJmRr93$OcLJFGAWez%m50tc7xxkY6`)Bp$B9f0HmH~B`g5SwdX{F@Zy^G+TYIG(_f%TZ8m#1`4{Qa#Wh24&?iRo>O%qAztTN&xJr9~JoSB<4+vE)!$G*$3f8%>7%Ny0=%}(_`mxvx3XlHk6b0|YDvjDwv~ygsXop&v{~3is6la)P$sUQLG+o-+r3s{+kw%9)39Z|FsJv2o(tDl<eT?|T@vE-%_~=yrvx=bJ=SG`ep!8=!tzrOIK@oMIGlu84n)o*YCV^#G5TTMM#iYKKlpgJyYFh9hKaVC7Bp_?8&JkX6M{)rgpvH;ssSa}ZpRtwOk6D)=h`pR_u+`SYB$<Vz_C>Eu$6CU@H7<eKxFod(x+9&3raKV;)q%GkPI&=G2WNZ$%o^0r0Jnf|IrB=|oUUP?GJ9*(xsM#X8*+rZaLpgKFC6Q)a&fg%z<yUUPijgn>*k~+o?#|Jg4)%&n^$SlqxjVQG|6Uym9Qyk1!_Zt_+eT(p;0!G>2vd|n3oD9Wscud`rf9Q3F4OBlEEaw^D;SuVsX>tNSqp5sU$HJ6m$r#NTo31hO}HR-E<V_H7|5CoqI;$BvleEgm1s-2eJW6%pxD0!^VBKygh)BU#;NE-8n_(ErPl}M3^`r!x21sUpUL>?xCSBgWk7@bOfg!jMaWp5IB+XQNM8;r8_xK-aIwNb!!N$8arNaIfhIE5UTBO3@HGAsrgm}$k+m>a^sh*L&K1ffjJ}1VngBfun$HE>lK8kEqc|3D<Eq1Vw-ASZu&yUL*)SZV=~LSmSpN9#gT*DH-Jb9Ga|D&F_g&_<V#H4<)Aa$i_=s01P-gZFhg{{1Q)M?HmUH4Ox7n+WZtk_C>%I=CA^T{cG)nrT@^lEY-BUB9RwM`Y?%+&JG-`9h*x$aflod?0eT4yjaC+w&3Z=cLnGeKvzOB%Fu{hJ(jnqV*BNUI!PHaV<q3Fu*khnD58s&fy<kLHpux_0S%RI*S1~wo-pP+}n2cbSu`7;~A~;kyHb62Z$V6Nb4;tC|Dpu={R&^5n_T2DlTh#9g2x=@YG(*wIoH9$olr7LLmk<Zir!&GS<lVqN3b4av*e5$X<n)HvgJ8Rk9NR?Hd1xm@_!wG%%_#XYGWKwb-qOkZ4C$E@h<_mRQb-F^CA0u#)j&0bnnhhjPKaZN9LY1-dnKvFH1^To2?=zPB^($IQ3S7pc^ZyFtp}gK1FhDW4OKBvLvVhFVt6%xziEg!6avPCWzu6cEiy}r#gAIXOQfQxdKv+e_nMhWet=WtG*9&gC;~sYAU_Y`zN34H5Gu+=AR{V#)$SZ;EemM5Pr|YTxtSEKrsvNUIh?=JfCMWld|`H*MxW^^y8r>hK)e5h>S>)nh(`Jn-k+KvxHGz_dGNv`2PrN%>_lr6@al(SwSV&sd=4zHtsq$^f(Lpokz4(PEeP2L4SWb4$;*e{E~CT2w#%yl5O>a>%X56yyl&xH=5WJE;j=XeWSToGe*UII?7(JL#V`X79L#Ox8n=M2iV8=O4jeHE8l?_W2$UBbay<ivh-bOhMv)_EiI<17!&7MvMXQ3{IoIKjhW^3O&SH|Hvf))qa4MRWAe~4fY`ZB~M7YiZ_^`?plUoU~h666cY3$-heI{IToKD=Qy;Pv{Y|@0-n`(dar?Es5WsW%hS-#7huLpmfG>UggGB1RM<!~eXBqSpq-$lRdnn*80XOfMT$duMdV|1KYhJvKth@D?<e~|oRW|pvv`)$@rR{BRXhkx_T0_+t!6fy>hA%g>=sL9n@CMExS#)fuP3z%BeNTrDd*>gixmUwAJ-De8img|tU3i8YwRTLlQh4V1?A%RM@WuRCXH~M3NZz`?A8=(jEvV>Z`6b@y1UhQ;W$s~hJl@`_>Bu!Qv8o(@L6<=c_=d3VZf<Y#{SD~$<<S{n$<oTcJD3P*0AzqLkdNKJr5&jPdqNAO7^axS^zR91$u}FXj;_kq{L3@M2#yNPcR&#(7a(ZmIzFXdteI?EBryET8uk6I!TpKwf|7Dc&oV$L>4Xvgbw=vrv$*H4{VG$lmOA74V7sMRZXk|PJ2=zsqA|b#TnEdTP3yJMf$>0tEAzUoWAaY2+Z<@#G=*V7doyMRn<xgg-I1E)Oja<M?x*iv}<5q~nx=k5hH1u^wz3a^NHwAwq{olRFuKUCyLQ5vD&qJKT>@8cq2pHTHl+k#J45JY@FkxyQv<(LJ%;(k>;84{;xKy3?5)cp>^lGe1M`ZC23*&V0T-*uB5e8RYAcB53U6FuOX>=o|RN5PW=o<C8<gFFTum&4aXhYy4T~I)t^M?9kJ=N&=`X>r>G>dNz{CBsfG8Dc_gT85!>c@$^CF#+M7&L6A7U@KBmzc#obd-R`+*1`$#wL!C<P`CULrs0!#h|-L{px;;QLu$UTdw=C3t1$JZ!xn1*6;h2Hgy+?p?Kb~;3z0>V`az~LLH`)J_RnA4isX@F9kjhjyR){=mW`IX1h7ySioIBEE@Qr(p_0rNhyW<b@E&F67>)Wjo?6F4N&jGHjY9h`ln1RF6VBxWg~-Q3dd|DZ$`?{jNymi=re1hxQXnLJuP^wYe>Jk>ZF5tFrOv}nYnnb*rQ>3K$PKT3+SVH!P@=1e@0KHOfytO90I1u<QW4Nxt}@c4Z{>T=V2nF>S9=p6dh^ZKLxqBWDQtb(P(D+5`(Sq6r3;uPex2D7H9*s?8n}m9a==JmiGI;vLf(JAWwbnKR?<Vbne|A4)}Epr#+&Dc+V}&M9@T`Iq|xRbXiuKAYOlX82cynLsh5*yw=WRqav^eA>4C>e%Grf-17Lj=&bS(Dm_}A(-QH^&2Q-TXEZTYBlDO*Wnd8kzOQX`pWNHYLgQ7Hq>qFc0)#M^+d@PX9W6x50Q&IsOSgNnz!i^zgo_WEK>qrcJA*WWAvbOJxwgO#%O-J2WNS(ofebiw<(-L?{DrX5h$#b!2X7hr6yH}Y@!)F&y8wLHj%X1~257j7;{`sjt-a;wcw6>!#310M{E!a@9zn<8RXtb!lzE?C5px}a!Fmk<>ajUUqvCz2-6|;Ow@K<p*{veBAKFUbhoAiWrHq!xM`41VNS+E1-)Jiptk9oMfwz#t?4&PHE3gJZNq`{^*jzM9(iJqal}n+dN3tb~WT(u$*fR#&A*Y3H++_GWq$r3MxPYEvq$|nxQ<a{jo2;au60MPsE6thjRo~L>KBKkWgt>^ONy5KAh)FdNcm@yLnF*fQf|yvb37fDA!Yw$iBZ@t}ldb5c;@hyi6P|w2A2d&2`kP3B#;(26SNxLMZ!lsL;J-!jAsqfjUe}Z0W+`NjkM_3AlEQCp%*P(-fA4@e!V&+_Mu<~D_h$`R$1;tP%)o${t{~-N7}2>V8)#O$LV}uA4{T=eH<`z<JFAiT6+2Z<!MY2nC#>GO*@>w|!Z4cTE^J^t#kw5O3!x^4T3Tp~Jw*^8BPO=OOj7`xvd9U!4gAGBjC>_dt3Rc_k7f|V>VOltX>E+yHC+hCTgR@2v#l7<Hp<*am7a>5%>GILCt7U`@P%z<#FUJ3C2};J-9`RNxn`Z`mE$l+jLX5f)wxsdA37u&EmQnM=n|C~OV-2p$?n=Lx@r-Db_S+y7I8i3Sy}vH6-Wv&>qUo%O%i!7d(knYcAixZgGX(yXcCXtn9Gt$LU8L5qBI6<Nu1iIDV(X*QkAhZ?1Y{Wa3V>5>1P}#bJyZ>Qh5T_N3FpYJj@X;*n@$9mDPSuAb1%YV(3lcWFA#b4fC9XEU!W}k+-Kp0}AbfAW6*=V3(l<7s47gt^{)_OOB^7S46moh(w5mb3j9GG|x62X+09Dbl&G3VuM-jvIQWNQ4Mfc#Cf2Wb7fQD4!M$PbjKwcGz)UXh#yml+&R7Q2vZp13Y=XZC!y|iz@f;B;}la+lA5~OjQa<gUVnt`LX}xM`4qNZsFo(js6`K=;pc4VZZxaJhi=5{z34lP1XH1y5qBrcp^-YfAC(SyzE?^*!=mkv#t&h72zuQq>SFox;mK)$I8H#=s^4!R=o11z<P#9pl*SHJ0rY(XL8UiN3PMyt`*lXE?}iYwG@<}+dR6wl5owuf)D2Qf&n5ah@DHub)yANZMWstK%!s1R@-k17B<Gz|>ES~Wf0ybH;1oPdRV6CyKkP5<8|47Pum_DD1a-$qTgn%(O6W6GH#)(LLK`@8Ihr1v^c<nOav2gQPh&XlRndvbz;+iyRC~nRH92pXPJxa%op{;*6WLor%z8A+JvlFJv!86O6;0Clo*T(-Gt&}0DubnqV)3~b{bvIM?NRadA9impSrD{r>puF{mk=`_$XhiTE@_=rmEwJ_*@&y_8mrR38JKYToojuwd5DQKQEL+lgvKibZm1^?Z*5K3MbGV##G$rCHSq_HRy8q}1DP1^KO+*82GRipz)NdV;gl}1#oi?5y9JBzbmYo~iF(pDf@vxAxGTSt<XV!T`@5Y5GN3WyuIVTr3`is9`hynbRjYk~RLcN_>ELPZ91WO`q^RZ;2Gj+ZUrwkPO2sDp1Fp;Z7whWPYQx;B{i-;8^{xPahlY|NWu~!q&*WP@t#S$nJImTPpl4x3L4P{^NV<F;%=>p#D6Lr$YiUp@q%r{6GMg0j#bt;lQDl+Tk-CDlQ20*0TiqPGBSu@Qrv2P1gmiAdB4G=QgsX&5g+Vd0_Wf0R-HTXLf3KfR5h-@FcGLvcj-X0Y<~}%&Ku9>7Tr;8K6&k--wo_0mab^7w3mK-3-8kB6!DY}#i>PSd5}F*CgiKMz1yeY4-g865R{c6RR=Wlie#i$l{VanI353NS%qPa#`3v?lXfL#Y5vb;me)aCA#MU9w=ob=AXdUHo3BrutrnB>OSZ;O9Y)R?q&XT7>=0D<2E`vTvtlyuCs2#}~D=yFDD>)}bjsTkJro(u%s?YQcU~&Ix@9~FQ)2MBrv|Vk@$Bn`fma3g`s4fXe{?WVHRE-)L5x>*XA7Ckf3#il{>^KHQVhhfpUfln#irN`Y^e>F1X5}Y_QMD)tGiNH9)<}8~8<uWJsd8P59RG2f>ZEIU!Nnt6LFs5q`d#cT8zl8r%(n!U5t=1mJYCmr4lyVcYOd2rM-cMMfZ&%1OG|oP0KUi~TZD~30B%kOKteMPB)#8k2Pf2Pf`f$b(kfntoh${iEY=zWt}nXMZyGdN>g=;700e*=AY_j80dP70O`Nj-F#NAO`+wJi0a~I}ADsA2Ng>UbvEq4@>_o@RUrdQ8;?xguz1UV<980Le{V!%%m>pJ-2(U!1PpwTD<?RfznEVxOK-ypCh1V4-6vG(KNNH>^2xwNm5L1~zmi^yM2>?EQJc^fb&?POcfW*xP@}R_zt$F(jk*;An4s(M@H5npH0Fhcww3N6JBwub34APs~oZ&Xp8;D=g{8SHd+{JJn+$=fpGqIa#M9NMx=h^*ZHG}{}bqITUf77gp`m;7k>BQt<F=ZsRy;VLm2gpDi;y7-q-r<Uhk|uXy?2DiQ1pp4Y3jTS5D79WCo|vpRR;kt95VTv121L%?Z0j*K)%29|9cnUVzDtqx0j7jB*1l6s3pwC26S?>s3<|k(SKcj5hJQ-_l##|xkcVxX(@Y|M<(s+Ny*G!4T5hm8n1|Hi-wc)>U>>%Hu6jt$h?YcXcY)b^b;;kD6dQb}^AP*xozoPsT}_-tVVp#eg&xrJu&*_(v!ay5WiFGIg>2<HWU@{7R(7Q_(#+KhpZ0C?zvLFPloE!yQj;Uzg$J2pfcFf9-v|y8RC4&&Yzo<$H)YJAj2YBNx>N@s1$0k~p8~@H$FYDKI%&Pnl7CJ2Rk@G{D$Lxa@O)+ec%}m9E*m$-Gi73mOYl4_#Zfy_D;PI?DHHJum67o4N|2QHq!8}iLF65t>eMk&Of4`C-I)#*D_GI!r5)d`QZH`ZHxVs6@0=9p`Cb$d^Z2)Q+6qZwaN0h;sf<w0ED?XN8$z08b=+fvZUJlv5sT0+?Nn=u=CLj)7gYcO!5YgJt=bdZcHyu@LGk7tW4>cAoiL7JlU1rw+OC#Zv$41x{>{Rn?!?ScX(M{5PGXU1Tbm%<Lg4B8tog3X_}mKZ9k$3<oM6pN7f`@b?CthQA?D@etJ~~W(ORUMBr~Yih_}LZaMjiU#bw>2jW|`F2El1Z?wuLf7UDK1I6TgEKW4C_8R)T&x}A|9D0HY{HGmT8)r*+t9QTD@sm7p>eEZcL4_E#(2O~S+Cadhp6Xh(n7uOyzOh#uTt$Nn%FC@3sDN{|JBTZ`!by5%-73p{xjwpQV!c9|Bo*pVpCOmP(n5jQB=84Bn$2=Niw+_|7;-RXQs@G9GipZqc_Rc7f{%f5DS((?Ss;NE$M_86$sy>@q8kE6tHK!(ZLXZ8Szxfh64AtKTA#Mq>KH}bInQwyGIe)|03+~&m{=wj&QS<c~{QnC7@D7gvUy|GKa-NS_S<cfmcf<jo`<y0m5D~W4F7R@l2pf_Wp6<EN`{IntMEJhAh;XI`LImhB^Zb%m>0fGi!>o1b`4d=oxsV%VSmlQQNRR01ESyNn6<k8oPD5G`-`aC9xu8LOtglSPO||f`A7wB`713V%h|G7}0#eQSJ`QZ{+SWSb*skESt_moD6stdDgJ!O99FQ>y8^Eo?*L#V56Q8%z8m*aVycghEY>v(IyYfz6>ef7`d<Z;uoVYiQa6kbpo`{aKOPL!=0vN`ppZT5Le4?=MX%M8cL0tn-&w0l;5D{gZK%Dt>G`PBjUn_qAKCj^@j4$P%gIHb0qyXZB4VbdoU9-pTAqEXIi!l}qoL5giT==?z*c78f%zwZBtpFIa2kt%-OPBoyB{Wm*t4WD}pk63rupczw9^_Z@<v|eiEH2kc;CxYGCo(pSUmcnHOaVLX{)EPaH94&B2zI<{-O{IZFY!~e(J&LXiS{&jhk>;4{usMdn-QmL5O?V+sdL55@IQT>S_&+P>1vf2cHh|*0r?I8s7{PX15dBSGNLD(5Vm)P4z)pz-QD|{f<C>Er>9IL^QIItLr=4~QQKLxkC44yG*#1TbDIbcXeNQka!Q38Ph?VBd97Cg+>mv*^yQN@)R8HaaRYGrBXZdrL31pB8x&AH>-TSh;AE~}s3L~J^i&wnbQTp_A(;7C;560Fs-9K{f}nTe2bWi=;GU{eey5RELmgNS=)mn|*>zw+?n0>$VaWvgXO;IV!QdgGH_X2u4Y?}>=dER3BRKV;1|55+Lwc573yA4mf1HvNIHU)M^q8wD1;a)aD0Dm28}I7U&+;8sF0<+0R#%t&xe)lf)T{4T{jFGdtYM@|FEQdcu2s5@8G!x5IO4&htb8gw1#izyKmg5?`SPL1_36VL(UHjwMYl3a%j2k(H0T#(zn1@bXbo`rp}9t3U8q?7rRWsW-UqZI481Y!F5Dtvz-zm}7LaX<07HnG=wG`q$g`nb8#t!lI8_%_Q}uO`=_L@Nm!>x6yl-VB4CVz<>%+!>Q>Go=?2-gI?zrdPehnGAAn1t679POB-3vK=kXOy;?n=%D@KvGFBmdO+jQwoBhloI954(}Jrs^2DDG=<XQl`YP&M*n8R`965i+2rY4s#eJ6Ctk>UrdGmvaW@mrK-Ff!xV0kR#-IRo95C2cf9bv0P}azwErtpf`MvdJCgk%n4{9$LBMd?H>>_kbWf1LHp5|jQtOES_l!tCB;rfJPn8!nB<=w<r)m_~IP<L@T>T$?yv?WaB-lq`WFt?wD`n8>ij}3ojws`+AY_SG-jVFBVpXdLfYlzpS_sJ8F^>!JK1SCe?wSE~ntMLeC?)C6M=76HuP3+)BbgMYF>xt~R~cHwzP@@1@MLwgMF<-=S3!%)rM3jLHXkC-;}tnpuZ2yicht-PGTfI26iFj3e3?WeM>{}`-*>BUxNbpHNyixonP|A55%F^v{;NwP=9+KT4~cGV(^oklE!fwsCFX#-lUp4linKXl^y=v<L=fRcl-=OK;{RUCzY%@Pwo8KhovMo3=x;)Y!sdmn;YYcXEv(5<LtfvAuS;8LaQNH?&ovCYV;1$20Kh3_Rj6jfvc-m2hEI%TZ5Tc(x0<jopRPdt`T4v`ku>fUaSm2WJ~Sq<&3;OVmFfs(qm|GZL?$8w<}%`Hiet%-DL6!KC7q)eZIW0gB2KzUw1YQhf*H-JNVtq+T2|Vi-uEn8??Iw5L1OLOU`-Gmo~)9AB*2Vn>Jr0I<Lh$)m>yrF+}06+a?cSUB)9@_@>-xFwuX&t+0eyl1zHaz#xxm1$erxqz8fayae#j>LLpziC<4Jwmi70t3YAdzIgP_c4%)j6B1&wdWdjb}7*1Clv2|o`3nNy`Qf;pCyH@w!oK^*CYEV|pfCYjtXmyocRePl8H_atGolF(sFM998!GTSsxW7M_HwI_1Xt~ujY51hJ@wDY_vPut~^u2ayGO+e4m;J8Uepz@*J(<)&Zv!LyHM(ai^8j1dg8-%TG#8*H#alE|-_3=AeahIgB^;d5jW2+CQ&JsJB_PyRg)n92CX$Dg(a0sRbmm&tZ!x@dVN)I2#tXUqL=0?j`>ZG0AGm#=fC8i^VBv!2z)6-lzpSA*+XWWtK12fqC#WDRb*Ax<TV7}#+>FeYd(-Coj-r8>M+?*EM~pkn5gFp2Hi;_L8GKQ5c`9#D?G$4Tr@OI@M{_S8ghak16OeG2)IZFI4BDP0r;MZ5YmZo^wKYtpAX3QMo_4QD$Tc6<a0KrQ7YTaoGGP>&0|!b@l$0uAhjGB-VQ$epOdT|^K{$mFQ4WlN1)&Rrh+K<Z4sQl1tSSWh?HDXe@N%3E%s@AhO=J_2^yMNKfy`x>nyErMb{5`8*ef<#0^d*r%Qx(3GxlMQDJ(%e!-0PTMiPutZYiZqDT&-^?>qvs->^8mXL1^s0+a&X0?nA;3*?SGUTLyu4m1K9(xoWomX@2b)cw(y;VE-VT#OytTBJFV(H3%{P@JfS-6kw3DL}Dj$0@_8#js_3V3RdSq-jv;+LvjbFKc#PamDT~v*UH=Lpt%<SUe;`)VHhyLVQL*$(cAD_xEYq*pkK>U2@FqzvS)-`t?vIHp=LgQKqVb{_wX8x*5lQSKJki(wQaSyA>KSmqkAM?rzJJdCOgz+qkH;Yh4}be2e;3^~Z;4VZSPU85VY|WyL+rqYffv`+s&l-!++@Lp+mH2!$QUy(UcCyWI)ON9<~BVp`ozpV)HD23(X&pJUw@>yIp(Mi_6f$M}s#^eKihmJ1MU)56j#57rS1mCoq4xcxnpnai(Mf+XcEa#uKkO7!2PPgdCe{8esAtuvi8Gx4oUch(4FmQ{yvW?4@f<r_`h3>s0h{?F>1Y?=^$-AtwtNne>l;;6p~)!W8Dn=(kl;M~Y*o<Jy->lCYW<|-;YUuEjseXqmlXgkY#Qc#Jx=iEMK4sb|9Rda{Kn5a8-+}qs&vW<8&D)m%d*6wtBKC{b+F6@p-d(Cg9*rA%aS5J!_OJ>K|X5wkDYT~-uvYZzBrP%pnQr}oGLK-c0qP8{k(Ok@Vdd4@ot5sx1t}lkMuKR$6nMpHICuB90f3N03*2G$zi4Ka!neHR(Vt3_cRvKosCyhKayjg(}b0{Ns;mn*fA{e*QAy8j8)1$r^nmOyznl-Gx_(r3u3VCmIFa6BBnRkswqsO4<EQe*}#W>h;TH1FNYIn`AirtRpHir>W5kI*qLZ0SQle&`DU6VDLxZF)oXCm_fNe;HgYEOGS4RRI+A~lFvIF*K#da}?l(Bu(S>iWI3)#tn)5S=iUA9{(@-nXmCh0pLQXeoxaTO(2MvFUz5ux2ubLi}=CDye)QfpVlJM3pG11IT84m%d6P&0hS>8EMuWK0iMHH|NZ<$C0lmjoj6`ot>BOc9=?+G`{<z4C+clLdq%uY5_{qu};@yS?1Zl6vap{6p-6iI%nHSHPmKA+AovUKeOJ}>AyH-k+OA`T3O-4YNveL)~kfhaWM1w@q`<R8PjU)jP^uhIdS5n*<6!Eo$d(yuDDJw5u8y<o?cCeuw{=3@!agM4+?tWA7!*9ip6KimlASehks%(zvtTvkoxS)xJq~G{WCVrL?<Mk2T9cv-^_e}vGy^C+>pScH!*yxqDXL|PK{wMRY7m9LEU_>n<xr%*QSHjpDf$CE6{Du$OCB;5l4MCVVu3ldi+VmM#J0hHHf!~5^1&woRrm`*(6ojvzDF&VI*y(&du;;UNnyTjJrmzdzs13o?@h{F;Viaj@j8+&1iM^ZDdKdsrwAge}6q1SbzZ$2b9o|z}R>bECIr77a`llMT;8t#@^e{3|4LK$wXxtjH%0)%gj<H?%?;USAZ~oR5qKq7ZefwoBlx4L{acrJQ~d2%+`&Gx*LS@(qD|0wJx`~#&;R(bW%w=w%@a!8Jf*G<zt?9t(l2?1Y_&(s`ELkx@k_$dL}cU#Nhuw?arvulR~ZZX^aX<NYe4pO3!3$W^?a0^#hy8U59buR)Saai6>RLt#YYscmtiavbC&iHR~!fe^CR0DA>_55BZkRzV#3g%7h#$0DzRy(J42kq&VzK!O;31Q$g|ny&TF0Vw;Y|4@}Z}*5&*ux0OJ>O>|P2O&ei^HIvX|opHt*|1%4xd-doZoXIDAn2qhB$zL_zR_r_-I>8|#ZGsjmlAFAz#O~$oVM15q+Unb~a=HH+iojI>%z9VE7iz6hpvI(JlG^9?dm>V()E%0*PfYI^gv>Mk1;#661EJod!4&}Sc_<w~nBc9d7<zm85g7+gXpbZFD*yTX{yC`-CS)KWrPzf)OPEwsKs^*Bi}*KaKvB=D__0SuM(Cs{mKSu^Lwd#Kcj8XeYXwMfRiY~C5{_<nIhcmUX$vVS`84%G3+yyD%b-#tYd-@vYQ;ACd^!xAXbNzNW9shPeW&goaUJO9xCW3WYRXV6rM{qeL(<f}+lNoE_}&FAe5jo0Rw}d)-eC9r3DzPKl}aj_Vv$LD_-UMVP87V-o9U#`Su_%s{^Ka%`~4^BnQZ9M;d8&G9{=-gRbf=L|D%)*Ih5o~BO}wug|f={;9&3f2B-#T52;Dp_8DCQRsgkJo5or$4O+}K`mZj1<Rdrry6(gt#v|CH(Frod|F_n@KSsignJC4_b+AElkYU&SghWt>`~)chK}HFtbnDm8_6&B76$Rx}l-8b=|EDdP@BWf%!L0*E<BT)DMWNzP^ZN^c>aJdLGJLFU;{-HPUHQyltfAJ~DPUzmS2%=74v8vC93mQEAS0_h7GS`G5@7zjhX@k*@Ug%G|6(oa(9~lbLiFGqDfSL6aL^|yT%ZejBcvul>3~BuGHoI8w+p&kcRJk6*vNqOgQ|iCkpdVd5q4%skb%_5p#u>#BkN#<7FduFLSf+p4r1^igbg${>;xm6@B_u51Rt;qL(z=l0)n@mN~HVL`jn7Mb%)WqFsGz|D7A1&$%RKc*LLw~p-L?(7c+?k{gOiEq9R2_iqU0d#G}!JP^h@B)>42%-5oEjch(7ZT_8RnurFTDm;PR>SNATJGKcj0@7y5W3=Itu9`k;DXgWxEXmm7$l0!xfxiNj_bKMp03N>ah9`=Xyst^JPaAG{75~ijcvvD)z?huL_#MjMW-0K7s3wKKz-p+jf{7aS3>cBbOO{ovUNE`#@K?@G^LZ<V%@Oz2wW0;cb)W1hB21dW!>rygvOI`?pMF@xd(XpnC{hw8LguQo|YVl^KhhG|{S5nd?9v&MXA5%z#GGhBQR&n>FPQtBk_x+IIoEPdKuq>t*mLNKgp6FbFeA-deRuVyqMAZVu?g?bmtV-|Lvr-x|S#?`#1AaE6tv?&eO#~@K+lZr^<8~@-w$Ns#u}CKet$HtH1?_|;sedC)G^uE!$I<@zDXN>IPVNasl@OxE3?_)QU`k}GT;QrirGor-DV=glnm0tC3jzu;R5V=HqXGZ`&@fH6qVDwHC{Rp|G1fe6lnRu+j-f<KxGNa@(p6v9Vwm4`i5bhm@6NGMCKS6W1Qr<(W_%cuNMe6V3A6wBkj@Ap)i4&0Hh)ewS`X*hL*c|mNGT<h@1arBrcCQ&EG&Ii47&HLrF<H{%BLfjd+%LwJ0seGs-YEQ)+arCvz@aHYql<nQE@c?Y6=$HW9)e~F~gvb{=-Z5$Ij~lQP~wk#Me?+?+LNDpNh?n(PL+mY5k4Is6JgvIe$J!_#(|CbnII`Tph;Lh*4uRj0{6QV^H!n{~|DdmRPJRpuj@b$QjuwqJEZLk|?Q$W+P+P__n%@wRytl8JT;xb7M#;Uw53frhWYJo6f(@Jz4kB7++?)7^bL`>(GKvzc<s?5M)t&s=tYGEc&jAar3jNO3ZDqd*=kN!wa1wqh@NV!{_QiDOCrhW2;h#$j5hutsl*b=Yem<dU-(<66<0ZwX{)4+`8Aq5!+NA*kBu{!W|XQb5%@ghJkd>%*)J#*%FO`@X;K84$p5G1Ftx!bQz1~1QZE_FaR7JA`!^L@nAR_&C)c~50pVjlZwxT2qTt&ObW;#7NQJdhA==xV4#4(AOR`adhgaB3p5AqXV1qTSO$6LRMHP<Ci9kC7~%*GeKLdyr3s&asrQ5zy0zSRvj+z!wogq+*E?I-A;5|R2Gr0(RR{_Hxd>zq$M5J;TH+w*>xNA8qM2Ko`)*~UkNfjkowgqVoEH{ow+^Eu6Ul#TM$wKcy?9GA&n?MUdONblS85z(IXjkLzqRYO^ju*t1%^yvObHnvYkDr7;ESaAp_J5G#3_vblflW(c&&E^6K3SIXcOqZa%`AiYJ-LXy~G6?*GB2oeDcz(t<ix{65y#W9!Z_IXAB@>OI^gcW_%)gR0=4#nyBctkQ7r5{4YPkmPQkRBT&dQ5GGAZN&O}uqzZYyD4JaSSe*Qy_5qIVz@3#l_ib!G&;3IOGO9kVs2<$H8a0-W8$-2i2F$iq4yr|QuMEizI^2<OCy|K&@cX2E|0eZg_+akT6?5;)gl!{$XuMbjFc*sc>(~=&{CHa;KOR95d0dElpLa0PJg5jn`y8A-6jxp?MDkEbC(6-7w}|F%cfy>oSu|^1O{a*a74(`;e@ZGZ!J1&F%A2<E3_9~s6lfN}kX{$e9Wb|ryIRl{4(RuU4*;xi9$Tf244uG-2CY*XtX0=fkxh4ToP2}3Zw3IVl}Q^Eju;ol{&WlcbXZ+jZi&12W|plUCsN}K;$9akCiOHs;rvn(Ah%56s&c`c-%#b&+L3P^3&0+9O>ON-a#<Lc15%`BVDK}zxt(3Yo)!Y4ul)LB7r~;SyP5T4q%!8f4Q?AePnd0OC-^LY*zlYKA&|l+5%Wg>Sj%LD6*Dr|>~Il2gxkJ{E~Tcx$1(+=G6F3_?kn&F-)+N#TOH(buyp9d(G=Z(b*$_Ar4^BHGzxB$dc*WaF@WA&DJp*3cI()C6MK@?r;g^)ek}v)(QN+iWG+H2i1tMh&rM-`c@b?Z+;Sq61sG6@#4-Lf{;XM)R~PMsQx23@iz8+UzBCLcbuhU;s*q##!&RjOM<LKFYd93isyS^gcpB<!GsBZ$w*S4;YT*!Cl03o$<c{ZKew&wB5%*^9-sVJH8RN**X)<A)8$`Tq=*RDAyY;u?#8rmLE_cKShvO?rovtFS&N>WXLD{)BqI+rs+lA#X>&X9~gw@#G@2Aj6)&;qaK$utJWhoy?4@#jTLHg~h5G3mn&M7;+WcxDv_lq`JI}lE!YRXOVHXhYYQVVu)5f^C<kFk)wI8Eb<LRxIZLfH&K!=1sq4D;$1_bBgIXpR{;o?!`RQoJLJ$X1I$2y+=|01HfjyD@i{#zlqKp)@DO_|2$k(f@G_BUN<?nbc;x%czfszc1cUlH8(_OQb;_fL(1b+k5zUhp-h1n^0sjm^SK?XA=^D9d=Jgdv(kj82ZKuJRX?dcV|5^!!mK`umbnf<GrT6&sv|%l0<lXMn_!{$Bo|%Q??Rg#s?+%t{!3-$yvkuL?PznOx+=fkuHP4I7gtl<fKZ6l!Js#XFNorw|bgcO|l69TP=~{B@EmNdA~&K^;>}GA!30V<WS#8U`LUBSpx_sNc?$#;t&WhFr$>J=($)q)I9x&rf`=;(Mesws@o}B90n&7V>&&P4PKFWWG#;vCh#a5$1In0y;aYbw<l~M><e(X{)Nc7qX(e)s~SlvAVtZIQie)(jh^zSJHtf-My=IU9qVhYiWH!YEv)t=mS?J+6W>V**EV|6W{<;BRFJPS;jkgo1fHBCLTegbY!s$10uPvOhNV##R5H&xTZ7Bn2n9kLRKNvKIEo3<h$_1{mjypex)Z2|BL`*Q$l)5b#K$S!Q4QpQH7ml2D5Kuq-lPP2v^~wH;4!?L+9asd(SCY?w3B68)aTZH8ymczw_pGurxE0U0Ppd|J*$^6B<p<rkX)9cIy#E6@xajhmu|;c79$rZ2a_0__Jd$AbJ0k?stjZmLS{X==`nbBAJMV(HHgZUtVvfJj+)$d45ky2P;baALRF8054WL!&p`&xv}_N`Tku`GW4=K9LMK}Zh0pWems*e-<(-tAJ(p&^hIyAf!<P4HG%xk;hbuFJzoedx`7R{Q*lJdu-}@y7YmidbB+jz-5XlUTVtH{{l`k$2oSlA8IdgZk$Q|(=i7A^Ij5M@>fv6+x73ssAHK?L-F9}A7*6}U3zX^}A@5fpk55A9rKubU#HL`e)Tksg`W6;^8cvd>YTJ>Nvg#hqxU^aD)w>A{{(jKWH#M$}-q%iF?=w#Tk>5-LpceCGNS%XeyuS3gDgLRh;+t7~m)&9~g*{@rW+1U@-*gWM$Rg%TXK;3Wc-ntS<t2+<b(BOKGPe0oFi+I(Au%_!qJ;aMnTc%KdYBwBIPZbnZ3<beAed@QCJ4Jv|8~;CzWxaWjk8-w99iC_CDn2fjz4H!e-WoyI;+G5~yRUwDiSWZsQ9;uGL{|`<7-t8C!B5l7R82pD;_so;(E<K8kH7y{iSw2Y-eGoJ_py>w{1RE*t=>6CDoIZHbinm9Fz7X4l>7;)9{8c2vDXSRO=l5T?>iqyvF~_jv6z=1<faZ~B!_{LcLPYcn9Xqo7`wSj1<t=owhYD)?h>?T=odn{hRP+*6g4un63&!jQU|DGmm@nXZAdsRs8nU}?`zBLo!T;z5u%=&IW#Yb=3$v_o;uX&t>|j??t4X`GK1l&coT1NQcg1^2MY7&RVqGunga(~HN?CrUkj+K(g?(t`C)IKQaLEYbk8^}xZ#6DM+0bsICU8LMhwgwaK6+MIOTx%JTdX8$Z!Z#4#uJenwq*Zd1fZC9nSBDygTP>cR>|ARj5fr#r`Qh{x=zQpEEKuwYJp689P7#GD0DEMyUW_Nn+nV`c4S2Na|-qL6g`l7=>ebeJ%AW&vGX3wo2@ha2y=~Sh|ccy*6Z}(~+tPCMq-RWFD5%qVElKQ(gI6Z8cLm^mV3$u|cM#Z6t~y^kY>R3*-X8I<WV~ur00@XI!Z+FdTFenoZts;Hs+Sl^?>%_GzNS2T0su_pwy1zLFzF@ij-njE70T8b#Gep8kzwJp7!L8Z}v{#0q<?0$Z8`nTZHxxh)3}h{H$2K`gP%$hy46@HyP&FY^9YzAZ_UD}jwnQRL2f0?|jY{lgR{mk?6pp+#c!j(lqL-mGQ12lg^WEHP7EYAAl2>}oTunth+idgfL#75fuPG9cr*@73n0TkYg87DbE!H_8vjf&3H&?jdIXf<bJjl7iu#ligz8!OXksJ~|tDNX8D9(#F%eon51Y$Cec3dlLhFd(CHp+{7WJls$JZU-07q&$}E&7@rGs5!n-R6)2`{g&_FxyWFm+Zh<1znY0%UU9X%tH~fwR7+MgzaG~Fu9wD;@Rbi^lgI!N&K9GOp$nx(F*u?JryVKaBkLCpVD{V(kKAN!%JC}R)Q@JQP{Jz`6{fyv<q>y7KRdw|YGBEGYP<p|Iu(B<>Hw_I=1Bz%u4FkA9BX@9F5@SUkT-LtRDQGLmA(d&cXX1~0h;>saIv@1ZmB$`hb>H)x*+N&pGT?mIai!Bm6J@j{x4cD`2Z3u)nWcJzY-@KJrX5EbO&KZBOc!(=)rbrp497^}LQUlZpcep%$tsaPV?Mm|>;;}gvkjYEEm;TnkBFUc$+5*c<oV#myqeedl#&O?*Cz&PrEVNKN+x9Locz)=d{4=YbL@)g0RcB1FuFcBOjS{>(z8TL=b(u@A}yyhAcjZ<A9<&dIsxJ7C<k3^QilKt-28k9*lH4fW|&n*31Jb~v2%6nQWnnZ(?F()CY>+n$%MBlLo~TDHP`}cF(B~nJ;e^S?MdtI%OSe03$xF-_vQ5PilxM;Xzca9(O>+Am(NDFgGwK+Qe+o&R{i8_02sI6`Tt-74$Au51?~BE3XUK;xO*4_!=0`d&R?i<@+LYN=e%M=(i`&ZEnn&tP*CF+tqmHIesOSDYqWhAI>)%0MTXafl}}GPk<2po0%%HW2I~u5iBx5jdMHS8iQz!QSD+4V9}IT6aaatJ`YP71vZ*|4NrUED!x6fAzhFm+>589vgy0fMrgU!C4R7(R2lX<6m!%UscM4rbTbvd6=KMadO8Pabp-}bffLT@fiEPLnBHf)dwWQuA9V|Ka{-o&{?%p_>4^F!q*6U@1d%ed7ryumi0H7h=5Ie0i|IZ9XV6N0BIkxl~3|H<|HyuwuAb9+K>3@XqA~UrQ#t}A@%0fg}fA6%jzi?`#?;)9V@Ve8OdpmuiT;M|FmNBB~yj%2q%vnJ5NeO~VwJ)RwMaP=UjCopi7j~5aqf1Axg=~TWy%0gWANGhno1XE)Pm=(IzeNq>K1pj)h~kJv%&q&{cc6)HpSFu?9fx=5+7D!8k_gki=C5S7ohpfo<qAjV`E2-xvYZ-XWbal+Qvr(c_0oKxrv2KXG0LniuW?Ov`jNmlcVr%!3G2)m{K?c|r!(&!`23VMC)1WE8UkmpWilmcQ%ae1hR<1MxEX3v99jGbJS?Eu6_(PF5CKAC`{QYbqx=nQTWx}VM7~X%jkh36IS$`uCx-fhE5-?dv;YUzsY!*}8ADS8Q&G$!G8_^4-eJ?zTyns%^?Rln^~c@e&IlmbE$jPC3cY&}dc-@XgNzKNbM75(8z{nfxb;N-DI?XVDDj}#kH&NeHef{*c@{%#zNI^8Gvp)MorqO#?m;KVws{8l%aL=MZOqkh64?bEic*qKJ{y<nE_sR_ts9U%RpbwBK8W?RO@jt@`Xjon2Wkki&Kf}%O5X<-=xfE`O8ZtmQRD`@0otguarnwFZjfN&+_ww*HEP$ef>O@iA4UghcZsxKx%;cK>Bl>%yN78~2RUX&lXD?gIQiG&WJGz85=;k``XgwlH%6#2PyDtl2D^do_ON9^|9ksC-7q=dWf>+?^zg|3mc3WuctA85%^*%&Z!_IYEb@tL(e$i{ctsCXh_EmxN)i@shn2;&<*GH&au!DifiTTrl}TS25XBe<pAE{yrO@%g#Fv5R7axkE^1<;It*hDuvi-TOLVJuDTNR9GF{Jh~MbzyV?fGG<d%?|D&;NAWP2Qbr(d-z01!Oc$`n<cxhs|=8<IKZ5hdWAMzUxFnYeG|DvR$DJGP{9tWX+ioP{?K<P5C@b;=&4NT7tE`{93%s+}n8pqD)z)>6v=3!%0cXv9Y;8AKF&x%U6>?EdBpCDR_yV*8!HdwOyQ(r+pDfndSVlWPI!%I-Asd$JQb=zpA>erPNnm%c!?ya?Qp)mM;poJr{HIHYDaNwKCa=2PY#vK7E8&_E~Ho^u<|5Mk|wHRX8<r4+2c?y%QUe9~$$o*FuVfQSNP$96A}ePvUy>)z7p7lo!#%vk;N=63pI#7KSOhbc2-E`-Ckrm^DNRMs2+q!F~6z;Z(4wlX@}^)(K(~1K@`{og>uH2HP5jzz~+OGBdUwUb>tk0xu51J!%66oy%c9N!@<e&(Q|7X{ARU&v=*oW`j~6Lj(M;`R(`r(4|vCMPL=C@t)m2m2@8#q*kKW!mXMD=b0;<wc8#LRYKLD@DNO%6mq%R@|1&TPv2cxuZWAJ309n^z8#43rs9AhXYK1w?&uUl&AUW(2L<42fjkMSf1jrOS(to*>9niI>V_2OK+^6+chs%Ucv$oGHMuXszMl+=@U&mVckhGVNY~E5Tl{w-1PiPD*y5zRxC{Vs1}wKH!-VinfvIj=xorA|{Q;L*CfeUA_Ncod)15>GV^to>Wo>y)H*RCODqRM|4-Kj6Y8CIG1x;uPF-4auEUp0~<6VVf*!i89jB>0f_3+TzNuVthq_M?i>CZKT-o@fT_su$=i04w)-ZPmNgCGpuXW8BfNWy3Hm&$hb!n@Be&KlWNk>er3iCt#{la6FMO<L;Vi)&odFa6HeF@+KIzj(HZszC%ORh~A6ZObkNFJ|pw8TnP&4DaJx+L{6kNCg>X;f!8zvC})DXP8!bV%OpyZrW^Xl1lNqid0M|E3VE<P5Fn!uUiLb3o*E0u?_mjVj;o3jk9FX^1P>;PJN^jQJn2QK~$p9!ms6(@|6lEv7e{_>_43Iw)9W}fTvlz0O~Xx9*??a*t0wPW4h+&(Wu5_CwI!%*`XQzfo~V0Av!9?T=x7O7t&yQHX`g<H!;^YNzcmXXuXNq<3tP61Tzb}$@#uWI^NslvJo2Zd0cPjH;Gf!<6u&Vzd=y{)$Sek#AfW;sllM1MfSWJ8H(8CM*eI$a<MkX7;Cjl!rLxB6$mM+YKX0Cx&?HHExpg+#zh85MgXNF(y`*U5EDuQ>voTAq}_@Bac<&6>;3r=*&)=oYg4V9Hob4!_-jbpZbw<x1HLTos5R*_txZ($Zj=`R^|<#K2D_;i*?5l}lM<z}MMOS`pS10O5_VGFDldK3QYuzPqHn1sr8S$=6y}+Yi+ubt)Z(6|!wyUzHAD%MxcezY&iC*+KXEM%C~O7+InvO|_=y8>8R1zz4CbzZ;@dWzC>g3}uG{7VhawbQ*n4y4M-6}%QO+u!eENh0I41uw8M5!_lxn67*=RKtB{8om?Zy#?=c&IE71%0Y_?9r`!T=uI4s5G@WR#Q%FbkD;JPDM7(1M%u%#OiaJT9Ey>&;OfPlB?%UB^9GV=+4Bo*(aK;2Z)qrNE(4<}w+wS~z-f8I&;|rfpQAE|x(v^0`GVztdckR2*@W>H$%x4&g}}vq?p7DwjST=faY-PFBhXR6g08#1+=J$S|e#T1d-D>>UvvNrQP3wa?}H1m0J~XnQEn>PT^rpV_RC+lh`nc&0r)dJhm@Mnjg2ER+D84+JnC;kv0lQ&MI%j%#nTED+j<mG>oGiCWZc&Mld!ZF%(v`%O%MI~=;}J^N3ZQZx!XGy&#*pK^jw5vd3e;FhFwc5b4mAX4!K1`7oq#(v#<flc>5*D|r&_BEQ8bxd#-yWT4@W#<d$#{y1cN)!93Jc1hKBs?bz_Yk#2V`)RHV1^rc*yEAlJY$`#V0wF7ymgY}SK6N#$0Nsv^kHC-<Du~KM^(h4YBH~4oWr27Sb1AB9&mK+f)BD4SXt48eT{Xnf*X;6NpN2$i;+6dqFBoa7mQ1Qt3c3`h=*KK)R?!61S){*pG2y5w0H!1r_ml|=>ot^<Iqb8sojHp^B}J4^Z9cg;K2;#>%<0Jhit@txo)h^;j%D|2?01mT@;>_`S5LZ=?Y{2?U!A8^u}1#;CAM}-eg7JTN^AykO|^c5VD+dfg5l0cgW(>p#25Q3{66*?+)E|yPG7w0D>T_0q=a{hy!1hW*DxeGGr}|Bb&l_MjwMa5hUmiaQVk_5l6d)yVDI`v}$)(el3>oNUi&B#wVjng&xNI1HpD;(Hk|#9=}RM9Lcs{z?M_=j*vf1iRmh#N*NgDNj=~IXd8<h-3;zvjXjO)f9qI!G(%AV{@dpB9#UPJnr9Y0Lk{>S;+q~2q6lbOcRak|%<jO$eWTA!oKLEj3b!JnU0jY0BZQzc1^oMR3V)=-**<0kKJBZ(NluQuQlflCy_X-tjgetKOAgI|XT&t#RycPouH}E`bX00OEmrO$Wvs8q6&qX8-$?}4fXHU>_^JlBH5*K^Lom=>`i^Ljs+S~-Dry`!y!f*h4HF0x3hU`X^C(I2MC)qWS{HBQ;fdE!Ux<J&dv<U$_~pGfC-1@5n7#)mnm}mZ(4FeId<C_#M9Xk!*Mt=N6RR8~6YFwF`xC#`Yfx3C_FEs4?IT&&@r^@32kgY|E~UC6&n!C!ngdMcdVyLcpFI_+sRQl35+NlCB-WXI4doqWQ@mEqG?F-O4o+&)T$D8V*=oT_Kd_iG;vJ<_{}}-xQtj|`{?qchA<qR^9#1n!jc36$aWg%LFdNWG0QXX4Fj0To53QIM1eOvwlJj3!{Wuc9F;_!@zUCsHgE_8VD-(a4ZofAz$Dg8l_?NW>Ik<nr<NmIi&y@5PhoZoqYknSRZ6KHDE1DlXPg{LL^=F?Q3;knJqpy#OUuGvFaH(c=X)vn&{o3*z^*@RUH?23hlZj#@PSXD{x<#v~Wg@EeC{=kVp$=#P3Tg#uRsH6nB7-L0emxSsarpVNrq}Ph<03?#F|#qnNLk5bwqZ(RyC|{mR6KdwcU=X`nY;uN26JYtEy#quK)iZS^KPGgQHFna%!!`EG7c7scmIuYFE{{00?!lr#h5$;<<ZTlU0J1~WXtr-l|>Y_iFi%54CVVQjhr8A$8&<OcTUZ~s$95S&1s?JrtAVX<*43P^G_DWHriixMB!ck8^tt%^>yKO@Y*N${CRW;ZhO24Y~?j>4JCiNBOB|4s-Ebv%mCwiY#ctRoPYkw2P6;gAAb`96Z&V$S76+u#h3>6aVZ?~(FmfC$ATkRQp+*u?Cy$+0#T*GHqezK{aY{B{IAL^!O@{X&FcoWDkRT-tCZ<ao#7N%i*zLkqHt@;NpaGlOfM>Cak=La5eS30kMRxSTGvZiZqU|f`hPH-xhNlIVcLaVV<MQ+Hhq`WL6e~u0jM{4n#3C_P`yZr1!opa9D8M8L3;GM{j;2to<fE!vr$K434dMKZI8vgvrDyFk$=y-1Eo;o&s%Zd#!Ud}*sW}FlWTIC8~@KD#f7>wu3eE0elgOIeN~P<onG=CaIziE_hb`;9JtQhc~iChEEk3t&fKrMZUk<)SCK-I$fO4NPn_70-jQeR+f1w!evL1FttlRZo)3Zry63Fk%Z_!f2F2xQv{FZ(GQ=YN@%`gQ%R6p|iutKf{O_j=JTh;c5-#;my5>{~*@Yqzx&|6$lOtGxAPGXYQn^#$^77=#dH+jr=>TgmE=+qXPZ(uSf#tO#wMP%oN-V2}M^|VWnQMw`v&BaR{21{puI~G{M>>G15%zzfS0e-jz!MEOY-VgDVL6f)PtxYD?vBbfmNuH^2Zg_5x(#l?Z|`;BGR&xG9lWUdM6C~(xVa#V6t^E#uBJneYp<5i7b-wnzbOg}7Ry(!AP&aE_;OE1`XP#4?Kvm5eqAZRs5{nw`XeOnUZ9WyG$$xB%tTV=CkSO^Nid2*SSq?LJw_>k0>=WX);Ee$>5S)unWcKtts*JTv2b<Wxaqwx8jg@%fr2Hk6S8J?O-fmyM@ec04Dxq0xg7S^<^9TWQPcl?L^vP(CIIG{CX^&wJXeEy8;eEf*W|9VI)To%0|j$#vK^sIXqxLH^kN2`RnEUIy<wQeX+EBGVlnM#9G~dCS^;0njp61U?XDCPbovh@Ctl>rbgeF@PPX@YVTMZ!W+>LSBDfX5y*>R}+paA}x07fJqL*9eOSup=Zxl+cvDXFCI0s1NOf#1rfB2IzjSEO}8i7|pcP#Atb4Sp(KusDPn3p5)8$oHx&LdDC31=7&RbA7wxeNJBbBYW(W_r{QCquU>U1#LNNO|R3&UV?5O=3Hjy=)zc3SCa61jlH@<cemI&`4}bl3fdv!h2Qz3_xb*v*6)XNn1U0bVcb%oBY?1PQ)7ey}6Sf$jqlJ4;D@d$rpG4pn37+K1x}HNfyr;=9{~jT{$a6tk4Rj)yPvqisM6M%d@`x92ibGAnl1(*gZI{3IbOtfJd$XS_fe5ac_*3tv`7&LhV=iK=3+1UY!&@+eRQ;_isa4vt{Uu1R&Ni1DqT#cE>@Dre}An9Zp^LJXEnHm|I%|=NXPTSPGnUDuE8J&<-LRKU1y9bguKcZ;dZaPG}tLlhy#eTSg%}UP^JmYQO;&a!`6GSyt;5QdhQjk#1;Q1FE1W3N2~v?`m*#1YLAP>z2qJ>^z<?4rDWhy;p41DPNeliW_%LcD{#7sj9&Y*t==TNh!Uvwy5W!FCaJTIse~0k|*UdIsvk&cqz*cucC_*T8pO&-$S|2CZ<{on~(GsG_=*SAMBn>d%RaZMV;+$>KxsSGMI#f2+w+^6jUkkc!&c3qv<<!x!d|f=p$RoVGDI0=4|5hk!FG-lHS%U=>Z~x!xh8S;hq6mZ?%a;loMVXnDBWV%e&GZdNNyq+<Pvj0)8oZ!JJORWYREgecZHqR*61Uh_B6W92GdNWf3PlgFqzr`B0Ox{g~#3km#1fl4iv1<^F?J$7F$p7?M}Rx?~aALFP+AA+tKN^-uFufFygN@d}}5osx)2gd(B!$&;0Y+nV_GNlX*t%}*<hhqmj2IU!{}MbhsIPyWI-@TN`#E}(e%>j$TpmCA1ET(=}9lW=0L@FkqEeB~|!KcUREgl)1;Tey9E!+n+k7>?hAtu*-+{vFHPxIf!`L9T=BMKh<?l<)1B?lP+lnQQbN@-iqR*sGdT&60uiZgcq*XYw$?gZWFs!d1donWm;K&({pES;_1EhR<HgEsG%NaMcZo=ET6o24SAOT?-m0Yo$a2=lKHU_uwJL*R&*QcH_Q+=AjCn4jw|&s(B}-&1N;}zhsMEh_=hO3t>)btTbnv#GEiEdmW4$s1NplI&+o=-A(kHDwV>KDb9n&90ODNF%R3NtC(U!<<kySC0~~Gujcv`JpmT^QG+B*I(7#$g=-FJy9Hwr3r8<`!>OsaPyXoc4KeBmo0sfwVobZJ5yJ}U))xcgr>&?~>SON#1h8SnG}b7<Ed#pyU0hmicA2+JxHvO;5tpBl%SlkHq70>~MWMn7pjt{$FWRK;-s2+K=$v9!u}4v}K7F*3`CO|sVz<9^4<g^VAWtxuyU=offgCF#`EvX%Z7A};-@ku=$6^5bPeoq(U-*+HJ4;!-53PcLD_LR&pA!XL5jTm#cdp73@pZ<$%(@1aK{0*TIB&>-wF=Lk^LT8IQ6wh|H3M8u!8{fRqS)4+{2_5`Jp3^p+VceXMJll`xjYIfIl{S8le(n8eindLP6-ai>trt_qkoFKs?>8jJaaG{yvixxxG(JM(fo&AQv}LJkl>=8i&wcH)LV%Qm2<Uxz41Vu5X^$XGTw0cM*w{ixUi#yb!X7#a;7N>(>R3kzcH0!hX-#&;Dme`b3UrdVw!AGn_-PMMM@MCRQ`l0ssw~d-eq?vTdo#(9c7yrglBB4&bfw1LB@zkAe00&thix@z$0B@VO`1<Eq%`jTQG$Iaxb3Zu@4FsN?KVz(-w!jm@|k><87x#cRciyj!IhR9%ZwlQIPC$M$`zO(w91<5E&0(;@0<-=MLz4%9+E&#rV(}5P*EFL%A9(@u+91+Pcxl`~voP#WrA7y<Kn@^mTCHF9N8dbzoNeszZMVIYLUM=wShqq&h}LkXC2BKTv$E(n#c9@f(qGK+3VzcK2c_E^&fePl`KCb&2(yy0`g!<j)r{D|K}#XY1nZNoTQPYtmVZi%d0$B?8Kdbl0;fa|UEViTbEIetEEoCWd~GL7Adn1|~J2O}nhl)+cinplqL$^7>G#4-I4C#kO_ZU@io66XA}P`4>YD2PqPen8cy0k?BH3?Jtt3%H{cLytzC`U_7TyQjFIG9-+)JV{Pz*A?PR7Rac?D6(A@i`W)e$M7vVc8Bqd!CDW)eI~~O-QejzpQ#F`J`rnn3!mg(bpnifyJ!r50Y@o#9A_B0A>1(kt1d7;sH2*R4<gk=CVZ@sn_58+1fD@GJYpyhK_>vydN9(XTQZj_jmF>X__KC63Cv~%A<d4xM^8w3u*XWB#<g$Q9k}z`Np)@8e#l{6BuG6uG_-}dJ@C5l&DtFj&!v_;W0%$;Y7`<|(J3`2;gB$uprJYlRzyXp2>+4(@U1+T)x8R`3IpI8%T)vKgWqP-1Lgu{h=?Tay=^PQ6$j0Cflx+4OwM)?P!N?34(dN^qWaCmh*}jQ|^q&FtrG1Ms@%V`$=>15|MmTq|t(23QW~O0LBo@;R+dG$7Y6@_p`{8Q(l#=7i&DvG-Z_YWxK|TOW>dnStK&87jDnyO#izdTN<xqD4Au-ZZ!{*B@zCwBtiWNE=608cw;lu(7<F4tbQ`>E|Xyb4QjedHY{MdtXN>E5<cqL1HBsu_JLs@`EHY-JOvoJPATjEVr>P{zC*@dW|h458wJ#ML~3>}Tnm`t{uwZAmspe7l0Cwv@!uE6uSMz;xCFG?iP7e!o{VT4*$a#~v7Oy=}PhDH&B5NzSG?42_zE*~$P$qDoNsx9$dGIy+YK0PSY-%}Q8g~#%_w}qk*IKy4!IqccovYmjN?^ib(qmU#(nRF)S07^xV{iq^bzZh+_Hj4!03}-IATmx2eiU=U>r;nQeJ_72%h2@w(FqaDE^Uf9TEwrlC*vXOB#(FX$1zXvV?)H;x{zT_sk<l<xM1lH&4wz%uq0_~b{4&vTAdMpn1*_SxA(N0mR-PcuQ*lxL|94t?%H#iYJJgdo5d>#{bn2IQ`TH_<ChngSUE!WCUdg{hA)nPHn4`AvDpyQQ$y~5v1FFcjfbE+a*zv@lh7Q)>3B_PP3VI|*|8V%XM9Q|ABxnO!rP&{zm~c~9O_}wO;rT{<-Cl=zuy;^aPw+;r^nFk*#w(NMESHmS6f4mjwkhY|8Y}JGCYMW1FXQ?YAA$s+!!W~7_4z2&_f9n$6~STBT=Uk!EfW%JGppjiDNb;~BgI`H#zw(z{LWOm>%8Bq|8{ErKnLPZwGV{q2(H}nKu5Z<LW8=n7(#2jaW^%S&O)k1Xur6KSX;=v*TA3XV6`nUWmYjU#FKbJPiIm=OX*sTVqWrdWSOHg;vw6kRTcxELkI}k6f~qZE?(C{+7>LGJA?%$`OK+m2H)Z9SDV12xRE_{)PDPRA7@=68jbIxqBv+;B|(lnwNoahl2$8(e{0W<uJC5Ey-JN3Rc*((eZ4bFtWJ?M%eitls*c7X#>&56e<4=I6$}V4L^!BFzIBOa1NL?GuZ|n`AGq2^Amr{}Tz`y<hIvH^1S<#LeO#D|Ji<#=&%ORY=b-u950ff70VdDjE|o8V8-mxnscOLu_81MBET?H1_<!NkusaIaIiS5LR=#jF2veludtzyZs521wek52VPEQ6r{_oW?Apb1m<}!Q<LIv3OQ#b^9pAr&P7DFxw90$WmrUeIV7~Qd1#|LC6y1#_#KMDK#VhoWj94@H;giXCvgwIAil1Rb@8jDM`rnYNUHtlXrU^}!GjlziMY7zbd&=|ODqE%F)VY1VTTAM$1?*329HNn|NF*$iLD<bvDuD`#K{>`mENK!|Oip`j-bWB{GE}PN*AYDto3;BM`Td?lMaJXCAjP4E~Z$qYtw108WPEzy}Bz7W(aFe1GyI(OH7Vx^3gV%Wf7~NAAq)yRJr1K$G!qp=8yKT+urGm?pc^GEoYnMIc0>Nr$T|?_hslaI9r}Au#kjLJx4pzfch7-ed2A(&;AWtt08!4%9uT@R>)<?f05<8{EECHtd1WIW-eURJvhh#?^9jl#Wm>8uoKbm_lmJ=@*hg6?!C9~jZ2eigX(u_oaH*}u&DA}K5580PFVyu~6mdIhO9H)i$_2(wocsp98ufK=VZ!^}|Dd>v6ZAH!v>Hd`k-SNVpXAW;Ndp8x1Cj~fK_&$55RX*Dxx=)~8pQr8#=MPhEB+U-#+$PORl4M%VdUvL(gjwdQ5*bd+B`8tx5(MLP;CR>P_qY@{KayN)h7vFA%$>DzMXppBYI2ZXxp?$#IHkNXAFsCWjfia?a76(AG8m|C)jU=jY-!-f!Z)78p=&kMO{sc<=n%P4*vtq)HZ+xHJ^=D~RY<`B^NED-wFC-P4$Q4XSSHzn!f3Ptg1EX{Y!FeOm=ic9YR)dESa}982F6z`B2WOH95yS(9J=T}!1f<hbYAsde)DprF*v?WBE0eG_!e_pw8y#|i>hX-sMIFkJ-G)uLc0CJKL^7vQR?^HxbL^mkd5%l;b_0wMTlASYM63!z!;@ma8fCE_OPtn#SHgUd)heSKd<0SgF1=8&L(1<LshtPO*4y4frMNvlO8`k5Sn>R^0`++DMX?WmL=B*zvS~Lj;1#QE>&Igk82ER$TrekGQ|=m3Ud8#TDbQ$CZY-Sqk=w}ZC~8L?zW;9j4k}LhrOn-U=*hrJg4Gj4bbx$t`?z+!PKs2=GL}U4LU+1d%E>@RJOxtXjDNHeXl}VrwO4fLpZOCeTxG+Q?Cxjt33%Fd|D(-Q74!KCota47{IY@Fy6yL-JmQ_HCE(lFYOdH_}A!Y#fwztKlbv8*A+h8S?FdSAAw>BQDgr7JqQQJLq2#6lMn<sQE}G)T}n)i1>Hecxff+Nl`(iL>$<2+mu*+16!Pa~9Zn;Q{OVNL55c9tUSAY5cUFe5s8aND!(EE;7~D_?Mrv;BoG%vua5t#?Qh96jS>{D9FR+_4(SP=%RmyseQiWr^8U5O8D^|TX*z`=ruIN8<)5|YD)|R-bKQQcB+q1eQ`aI1;;YPl%c|8TU^Y0damr6l3ik&Y0;i_=fMG|S}#vAxZC*H>CD6s+@6T!UshZST%ifWyce;#c4=&L+Ef%E~>{va5<tYK55_xzzk<oD0Y=Ky`G%P|`7O|=6JduXrmCyGc_iH?7jj3Wv+sfo?AtRx|bdX-M&p|?Buy5;=j=<2NzhAKRYJFrCJjc<Nb4xuD4xZ^7%ZbphXC7EYN+Q93wF;c5HyZqawfDkQC?`I3NXtk!smfsoJpg<^y(xfgM=eib^W<};fCX*#0;m&T}7r{j31*Ariqwzu!z+I!rXW*bj5Be#5^{~cYn?O9vr$Ok)I_#PR68Pxh<7}TtFmg8AWo(uPk{a1G2oLLgi0Z8ui0d?3lafdyN5NSyILP6tU|wJt&ff<3*oX)e1(R)z|9STf7F9TO=%GA!(p)DAmgy}Lxw7D7NPhh6L6u4xz^e^8+?e$!&1v|gz~%ip+jEi@hi<YQ4HqVNpZxLNYrQHY62Dl00mz-mQ~1j0>*kF5qDM&NmS2(Rlds7wD!^7e29E};9lSr_AoLP~P|vokBZ7#0MWs0u==l@iX}~>yRRjM~4XyA+b^jq{-Rxu5VgKw0BS9@T>n4;GQ^>R|B0o<=%kU$gi0;Y&O=i~#qLXW}fbzwJS;zVE(rO*Jb3c{oqt#m<exOT;60|r+PLKsfO~Hzn8jChEZ&@uHmL6VkWf2bLv-&;U?&IAKZFXgq=%NH94B*<3a!#u<1oB2D2wY-Fay)VB{y1>_U(qGBJ;o)jfMCBr%4Gpt!Hj`~)NkA|x*W<XlxKYm=lKN6NGYNmV_IZHdd4ewm>VwJNbPhyYS24XR!s~;ywZMBxR~6v`;?hRQvEUiWNw}ZE_tk@wYD;KL#i15-BQultEw0OC+Rs6Y@L4*#(OK{UfMF-dXlY(7gdLj10;Y0Msc_Lp?p^y!b)GPTKsIM+0n99-HC7>@ut!mL5-T;1`ue|SE=KhLnf-c4mGt9EMxt)XLf@qUIkqW@Ki;-@z%BXlT`N?pgHJR&-sYm=uYB1Q*M?xQH*n>=j1|wzHQ@|nAOt^O1(<8v&{grq2*5*<gl69RfZ+AwYnL^_LS$WyP1=~A~5ZWEko{sPv<%Y4DD?HybZ3j?$WoG5>WszFq-0qf{5wf2ZN^9eKN&F3+g*TK^D;oT%qV5*i7wCWhxhH%84JIO6uD^*F=soe6-aB7XNN4jR9?LhPA0wTd|7gNFY~JsVEQzZctHn<pbh~KH}?prKvPhnE^v5F!x$Azc7{2+drIE|07O0kMNTbr-iAceN6Rdr1yR>?qmA1tI?1rq7yD<sMG~R`RvX6%tSmkBNcH(BAoGwifV<8a)_}orxL#qr4*81WpZhFpZwgfia=1_IjK?v>dndeH8lcD+%<X#Jv@@eW^vN;oBEZ{z>pqFF#*f+Y!8$Up2IggW>&Xba;d?sT!5xg$=(i8AkifXB6Q<(@M&L@Km~-)a)M9bQcpq;qJe(Tu6WaRYbUUDBm!2>-m`S7?&<3Jr$9zm8UFu52@QQnl1F)lFIth`cNTun&WY^AlXhq}a1q9a?S)WFq`SCkd~@sYafdzYLN~oP;zoTg5sR(C#!{US*Mbr75-y`h$N<4>Mu2AeD7X>I7PzB&k`t1cVEROpu9c{-3~A=lLszb<fL`qI%zTXdrlB=P)uzL_GXxPV6j_7gp(H5fztp|mGRMOJ>q{>gaS2rVFy-Ey7Akz{gQ?7FZH6unn#I$*G52dck1*X#%t|@y^@hHIhlhO3)JKFw8PP`HnTDT7JGf=<Gs06n!m4s~!GLfqF=6T7aH;0iOAphCSiKxSC7Xc4)dUFX5CbX)v4`T?t*$-HMQ>x*K5h?f(MAS#ye6E~X}K66%gjtu7yDsH!L%9v9eMi;g$PnI<oxtHvK9v<4^&PKQf<**kI0m(qW?=`wGc(Soa<nTHDcC5l@UiX$5U9uDN;W)=_Y-PTiL<TFyItz72qM<<ae$LM$)O$dfE~uiPsh#WzRcp(2^>-a=YZx@z4e;vcUZ`aN4>srmj06YS{LBrlg%4qQ1rBp((H);loFwLDcei*s_ps%G$TK!SL8k)S&k~6pEx{U;;0p=Nk<X28yD4yD9+C|5rn-q3!MdVh7%xN>&(+Aa*PgDo7Y+SyzX4DfEFXZUu07Rls67UI=f#Ap9i~E!7;KzQb{W3C!p3)s*Rx#8}^3pufYoH0jui`Z7hiK_6GN2~lFOpwWMWK$#G5gDq*80MyG#94BsjHi1hPK8kKln3z#<d|u`sU05{g3NQDP4tI(itw(q8w5P7xhk}B4hab`09zKfZWpisI{0Rm%32_VGv;HSBUGP+aBy|)9Se@ZYZ+Pk!^qDU1zCBb3BghbCFUS@6{S}inB0(~oXF1WhCk`Y077nc%lOA(l$G6;0SeHvuyqQ`ga+4xhziGl9eWa^z0GN07Fa}Q!K3HX~5M`koLQ1$0e%JE$<9e#8pM!^;3sP?<R#ZIS_BwcRK}K%wSsu>_##k%@0{H^zVs%Uyj2q*9dP%G<BY7}fGtD3dng8pjEC5AerzuWi{@c(wil6o2lcLIn;Q-2)i!Jvan$Y|vSzq5IVZ`1KXlA6CepyoTET4<oYXj&0l4vybB)SDNEI4Fgv9dpFdS7PyJwZR{TD`z<tA#rB;gLV@9`r7(4q!TsB+yn1tvI+sZD;`u;1|^r#HT5xL*Ldt{ZdxeC)xg1LzYO3>LqhiOt#PVpoKCN=!cn9;R?~ODFzNq(Hd`CQ}l~zWgE71Ewm(wP1goVn+f5Z=!O+ZhQw^Zh1!rM%W<&eqSh3A6k*1NNOeuclz0){X8~4#N(=>jc6<JyM>!DJHj{RitI?6wS+Ka>0JeeqycCCjbZh|z@tE?@V@+B*uc+^iO7qH7Oxu;fHpM7$EL<WgOdHXg1}>8ssG#W_NF@K(@85}9ZZ9EO?^ZgdEa_eOA#{ERv!!1|l5~H#RI(EB*1GisZ4vu-vNP$<vtS!g(SK!RKGW;%YiE}@CTj6AD0L>pu;frg3abXkC0-g+F{!=0ie?dNp>u8}-Tk9&i_l>NI{|r`^2N?n?+$l*!3n}Sm;tCB$Bh2&xbpD0rgA`JR4Mmnd#Wq6+NdaPm<Jk!on7ibipS~=<lo!-;+d%gZ(KORCD*_Oy&kPZ=xQ>aMBr6JxX^GhimFa63kxeDs7vG*n(6IT_3p-=f&OM`vA9E_+*|Ir7OHDjCq8zMe~R7h1cco4(YlsFRdq_eanDQ1v!{29{q0`S<d~3%tk}dh;Qs~`p`M5ADUU2nAA%M-ne>B)!^GXw|GR}Oil`_1sXc(w3}Vr%B8MLo1#Kwdd$f7<$myEB6^$hljTczngx`Nl4O~E`WBO!+@|6u*&?*CwXV@A*Pc7Ku;q1eJZm=6{9$I2iYK&aMFN)r}u=|tPy<%uA5MF}4BFP!qtF1If+7SWS<7ULqE8I1IaKW3%J2&kT#Cb}FBS)2DGbJuTH#}|6@SI{t70_3~_ugJ71_2bChh3Z;#Nu&9Gm<xTW0dU>3hR0Is${mKsyi>WX<~b%dQ;o_%13f*1XOmHl+<H8dmN!QIz6ruNu#ry+`>R~(2pwm55l!8Z*oJm^mE>OaMOCVIqdGiGx8^&zn?rlZ|E%w?L4${7+NruiX`@HT1Tmjq}@_kmO!e5lI$4S_6<>;C1Pc%kNG5>=4Xx(`rP&R78JH?-7OxPk!W_H=+s$p!6RtI!_*VA-E>tE5HNg|NA>(97YaQsyNP|0cQQu`0&e>>a^6%DnLOqrmF1KS&BW$`jt9B4bmkS268Oo5B7@v$Yt837BQ50h!_KGq#_Yx7iEb~<^AL8YXcP=$7pB39THEG$Ozo5iS}M3-TlA-;zH@I2(3oUqi(($;IlFYv0G|66A`qIVZPyJ8Yakar5+g<)-YA^>?4QEF<QhF{8X|sSM{0B6zp5EoL^_y7K+dvy4`lDO9we}X8xm+uB3W(?m~&UYq60hh$t#PGd}s*g^TCaHY?JG9Aiy2O5PSYskJ_M+aH{~<f%0rzEqUo5ti*9806wo!s?8U3T9OAX^@YG^LL?@%Z}Gs(m+077QAP_!5o`>k0YSztk+BnPd|^1LVGrAFv<eEb-_~wb01VlFEpW}X^9p21_;|^2izv#zBG?<?EWBhaLWHg~_%|#N5&<PeT7Gh2L(?to+}6_GDQ_@CHP9a+!(3fK`O3GE0UZ^xgFRv9w9%QIf!)e4H65P{UIvwcI=PhVtr(%TIMlHsWoaDG#zsY*_5+2BI4*UK>7cuad?l<g-Zp3?^X<z_tqfzeXwAFT_kuZN<X+Ns&CB0dY$`nn=JeI=Eb!2+_gg(!jpgrU8AUe&p*RF^Lw6O2Z;@koiBWvFv5;MAdSyKHcee!cV}cl!B;u&(`d+20JKQ-onqNf(h?HHk>G&AmJns6@bi=YC>-4>DFv-xWY#U4ac%k$bf3GmJYue_w37a=HWF){xMGvc5h(GJbmMd?AapBod{(3^-P-l{#ESP_s|DPcE?bnXwS1ABgf{sI&RF>(3GM}SY?T<qymu6%*-#I95+*(zROb3VV?c?_TrU2du0^}V7jKHMfvgvPiH@3hxe8v(TR_ZXL>UsbI98Z+KzrjnwO{|u^NaWUV{B`jfVUM+rpc24OE&d#PBN-3>8+*<3PT_~zHz1Op<kEqrN2=YbKge#7i2f+uoW^kvRvPFgMHnBu0+Susj;@)o^v5*>Ppa0905KDun3)7uwWl}23setLKs5phxE%hj?tXm%1|vs+RH)*ZbFZm%WLgZv&&5Q|jE6kr;g-Yh^6+$HPehwW>;N~GO&_ZC(K4K&E8HCHG}y{PHouMP3aBNS{t!W1Eo_2OtT-D-e6$$Ewg&LZ4}}p(p<z*Qy{X+tIE=|H?UZ;jH5%TIQ>Atyg82t&k@G$qAbXnGFNh6#P;BM_DfC!5UvAH&^eB{j<5LsvyL*;SJSiEsuh<sghYIdFm)1Hy8$L8@49FV0Bp``XWpJOFbrWnA=Bf65o^MPlF>_3PGG)n$A#nEY{+Xms7)NK$;trZ1G2?Lw{W1hkX!&rCvrN>x!Y=GNpl0p2!Jc|o>%33l3X5N#y1<$+8*P6h@fj4sXFR&oMxf<-uH+H80<Vo9n#til;CRxolOF}#3#f~@q6JqPGn(Tdn8ZG|7?pxb==S>VLdG2XfZGu68n|pkXK}UIHq{lFb`VCO-v)3clw}9h6zm2HDo`|&wy(r#?A)qrE`MDLkZ&oaYiS~ej-;O~0u5R4+ocKEe=3T3X=h&R2$>_7tx0Rl;JC0%R!YaIG&4afQfr!0fr9*#(@01?IGd-I?os}N6!(JC7+X>Ld(;h3s*8^%hF>X$453rOOSX}wu+E|vy3NLhw51m0PUk}6Z`$iQ%><$a`Qi>nbBdJR7lgc);29e*q64k}E5B;@O?=qlV}wkDb5HOSow?*m%`jiD`pv{6W}e;55?dJIf;dk!P6R@Q*eXi3vXd<u2`|T~78wN`^UBPV2`^R#na@b!h6#eACLQ_#H<4yZmSk3EFb^U?l#<(d02(t1h+KM>T(01zxx<yf?vunzJo<dJjw`afGVvyIi12&``Sqh)T_s_Mt6uyUg~m)1?1K&n_2&S)-}*T+b?-sJPhw>K=s@kSno-T<al96DOL6V%;<r}T*#nw9Y^O%?)fGF-;vwe&lX$F?Y*ENb&r5~1P;XNk7VmWC;Sgn2Or}@f4=leJ?q19oYy?;>IgZT9ZBx}S`l<@as&rW;LoF=13gM^Y0^Ugv%-zG}jDE2)`oS4)h&0>cpll16d6V5%T~Lb3hSDI>^<%qhV!m>?G<TOV)g(kJ-Q;@2)!*FQNu?R;P^tuVR1glB<8^3%?QMFIgndpkP5M!3ll=xn5~tfK296|8ob14&Vz;8Z^~(aoY52MnN?&6+sxdxG9j%JQ+wI;fwXn4?;XROP!5xfz&Jp5rSe?q1fOSq>5yc4jh%lm3ff!*%gkM|tQ4sQgrC=?Xw)f}UGUL3HAv%qXQILV=LT|jJzlqTk;y|a641p)2?D8#dr60W|p}JBUY5ibkDSN%5Pzo0r@f-S_V#c9)0lK*ItnR5!k*pX0*5Nz)`c}2LR4ieUHI+~r3%@ga_l6zK>a(HOz8<L67H=&)qT#fv7!ahp@Fl}1T*v(^5SS1Edg?sZ3u>%3`|DoEg5p>)A=9Z&E}`30ZAdC|^r;x+=4uf+!noy$L{&B5{@(<a?tc4A+iK)x#pnIi{uKp-(NnB<AKIs6SiAvfOfw|NPm)|P4A&COI%TO(0l)ItO{qf{yS-Mbqp%EIXx9J#?n;k-)^k@ug<8<=ulhsVs17ZT3S08%9kk|$4%_oZHZv~r^~BH6YpCMxQv?%8o&af>SOuK@TINfNv$dB=aW!On@v%p+l4=x?+=8)sFB@Yiebe!#a;)<bvrVQw8hfv02W+)>)nkhfgW*f`pwK*PiEU8o-OO1)ykI$fdo=4*MUFZ;o7#PHpAaK{+CBAa?yWpi9@bc@et$R|BM$<EtOHm+aIsTc+LKG0`ogZiO@t)W^~rg*L}Txwjlj4hrayyg@(dX40dE#e?}$;wqioZ`cC6`-^a5SW7s;{i)zox9Y75>q1)G!02g7XJdOm6}jssBY&ybsvOxE8NuN81|-&Eh%YUz<4feKCg;>_XmSSrv>bHAiFdQP7wuugV`Thr7!Ur{78Du~Fa)eE>OQ;{_&Av2_{bZc37K;Pjww;V9R%0R0l^%06wE?WSP(K!)n5G**DLU^L-t;B|Xt>-FU>W@3kQGp_AnH4FeA_YQATDm90Ym3-qmEK<%5W3Zenk2x?tg6BbH6#usJ-Q){8zY-U0F9VS6*5ElA^rwqgi;7aTpb!9AhgWdy?2|44a?_7kb4zaADstp^3-t1!H^(U@*8>9CAvQE?)P-E6md0JlyzoPP7YerP;87G6eFs1<Wi8wV^`t`?Dhq^|Fz^(sgGZV1O_X)&KJSgPy2cO0gnghFV7<^r;CIu@L15hr>C-{gLMf@V!FpalO%@t`^|$&Mu5U?%KaKs^?)$gpzMTfH1V6V@RkdUGm!Z0^Mz4qA7O1XQDTwbM5>V$#GOggH>4#sV~F|{U?3&sH~wL?q06DXft~bhdz<Pw;ML-;5T4H9Fu<24lqH<G5&l+w)ga<$;q$50gA7j&A0^i4K)iZ_5u=xIpwVEoh~j`@NcAEdfCclIaG{ITu5kAA004$~9gKSS1rZ)B4eKJRNf^M(lZwXDCG~6oO_-eA?QT05xmjY}QUk3EtL2|kpN^>qXV1uAtPPTsH-&w%zLP(X1WIf`tv*HaUg6&4)o2GSG9W$)GgRzBY!nj|<Bs?fo+CGDO904|J>3X$u!zH%fPV;(#!}qKwoMFzy+lv2rQv145&+C|V9aLp-m2<!lvQ!6+4KOG(IAZOUY+U>MJJlO)XE7)3=xl2C0?rv6#m(JR%AjQ+*E%?VTmjV`=A<+EB`qr?dq{UBJr+eP5q!3b2%!Kz3bk_X4J6BIzHBg!#?f8V=88NW5{oB?;}=Pc#Ku9MYi@A!)@M)$N3e@yz?cW5t^fUCPIg!H(J70knaGr(v?A7xPQ4X@CXN@C>n%2&LewIYM3?%QH>H4IKk=$)?IDzxVvuo8H4%mHjoj9Nz+WANUE0*oWo$rs{>O0P5<&rN;KSwLrPLy{*oBPw(o}trW|tm(`q#jFnSFros#nhkgjXdsc|tYTrvgGNnD6#`3CYk`;^e=)d8HtXE1u@jm-F@e{N@Cwu-NP$&1^G)f4U~a68cw+yhn0b8==GBYp=~H0g6)GVJG_y)aRzp?JUj7zu;WrEcK`6pU=(Mdr3sb>;)8rbhxru)!x2wr*8Fi%?p)o-M<LJowdMZy3>o2Dunogcki+Rs29a(@}EK^2EiY>trTb1fW?+lvKKwq=$#9Pf^IJk|H2RVH7ulDuuI&YSsk#6|PpSldZ|=BZb{b197Wv9xCoxT1WhFh2NQgO^#vEmzUvi8^GOBi~D$Zt+F4Ztz2}bW_IQ2$l&5tj*;5(0NWXl8OG3;fWJn2&8;)+1n%B6u=3o=aVv7eiY)e#$RBtGEd*sWR5->Yuad&CPap$@W6SnkjX=gf{=$I3#DOaeM|NaHB1?+E%X_f+f#mUz7rnj&fob^YrIOYP7~Dkw0)w7Z;^ux3dq^44Hi`Q4?v15?m~!If*}l{s|NQSj+rZ;xb%5$p{@~&P1%io3phtz$ox@_dBN$ag@&gfKI*4S|&4)vzK~MdV)VCct5^l}a>TP!A(UhF+I4xtM5hTq-FJj{Bg)-Caf-s$ajGb&`p|rJbqz0)^V~Uy{)pMF+cU_%c3u4YxeW<_8ajf<&2<svg3Ap=bVuk;rO2du7AF<MhoU5+%^&vb~J_U%Lgx11k1??1Fwds}SjY7@)Q36&MX{fkNQLC*7?R=m|v)69Rkud}m5xNTC>g$XkDwaUdO(IQO=wdyd%x6#;7c$0S$2Tdd##=_rEki8)IDj;FLn*kp#bZ=i(PwOH7#@}d#n4}>iLw&Un065BTibwxOSaVpWp_9|w^O#gM2%za<8Oeg%W$=^<_0L)zgl%7bObHHM?~+E>PI!)JFLYb)pt5>h41BOtcHaO_9Y`aoNpyyWRX$Eb+b_gsi=Vrj?X2sBqbJm3a42sw5p8zFp{{cP*ZFie)}HT&!PI`KO>e|wX~C@alH>|j={5vJgIU7F{BjCGeNM@kWh&*ywGC)(#`4-IAom58_;e4xVTbFcKk9EA_pjTlvl>xk>xIOgzRV=%Zw)iQ$}K?PxYl0e1$TD@N=;xN*)6;mE4tdN*~?bz#}1F$;z@FeYi-)DSFq(pma;Ijk5FZg7S6|jM`PRS1%g~Sn)n#fNqq@^U4W^po9@EkgxcsE#Z^R5h3c_ztY+EYAGJuR>Fx`B=UNY$hl1Uf%=#PYDZ78A&sek>NV!~i-fSsJ5nHP<)x8EYdhnF;iP~a1G_1XUlZI77snSvKK|M0#d?cYW&=FhXL4|}L0@Cz?FwGWr<raV1Snu0K&2v7w)!38N!?Mik*&)&zqD-%ZIUj50@2)xF4J71lZwmFO6T#|K=pvL;@2oJamWE>kBTS}v}>UY^F}+C)ru#rhLPJQ*ZE2e><gc}rTgM(X-|96ke}qm^F)vIRtf~)U<td_m-N1SK)n*>V|ZR4)8fggQqSDMf)*uAG{_bz@;2q{9QvcR;W^Ui!h#_aQ*eEST%T_ikgZ!37Jl)rVOgcbafh0TkZ$y?LHh*J#Rp?}+zGoeh<MliL9pOfGWfc*wEU<p2-lyOfclw&8SMo(@O88qbXjVLL^Uro<NeZX7{>zY=w^`<@{@3JLwBLO=#~)EKBhxhsGD3*)Q60MdX2t0FQca-Va#&mQhb${8Z+b9?8Qg(qWbQq4&PiLeJ2YV&PYCj8ZuuYgj6lfQ@?GBUH8FFi%BBlDD0L$+36QPnN_K$xR#{k&d1KhBK;|&*Q_n`=AMX{8S|^F>Bt-zTSL~$z;x6W<tgcVW;}}Ol*mt>l~aMRC0z&H27iDyAh~%pel~L$$^wepu&;VOhoyDS|HsntLeH!H+WE#qE!&zNwb?#c&$j6lKM6kyyPCP}HZt80x-qPcy9s1(PTT%s`ur)bR2$vn(5wKczQVyyuRsML+@a+<m4>`ulhG7TT63~Q;j;ra0S~o?b3`1$`36bLv@St5P7orWV3vqaP&hha-GrXY9&Fo-%W;G-P@+hA89<Tzx?pk+CfY?nz!PEVI~@WXNvg|I=0)qge>Bz}28<Lxl1Z<jn=h0p4boGrwFHT2&{6$~B%(f!n4PsSL(Cf0D;GBD46mbam9Cu=t$)3eFg&WE`T@^Q2r_)W-6ayj;So1KI}PwzQa2hfF5KEOQ;3I~>?Y&^8mcom+UzW{w{@W3jA6v&->1slkqZBl8&Xk?{s^fti<ducGIs-4U2~AD#N2I!H#%dkcktOSk+K2xDI~likjZB+8G7b4uqM%@{4rSRr&Y^Mu^?>V+UcarkU{JKR`2)p{9*eESg`VPc}#Gm!nHWI2>pqg^z6USI#+kULnt@x&8EzEDAQDD;jdZ+2#tkO>NATMDFz<Uk4bh&(M=DY$wkFmVOxFEpd8tl#awH`CL<bUvUR6bcy!M_94b&Z)-h!|mQ+Z%e5k#T#uO%4UzGpo+lZdKY>&@GSA)>79hTJx*klC3aag5t#IS!9z=RxGS~JV8(qn$@=$Qt95^~BeESmPH&S`*ZZmuP39!M*is{kRa2{&5`RCjyNaIAsLjtC9cR(wP9Omqw*Ein$w4ShH<Wyp{}NKXa`L3E#<*igK#Ej*~4Rp#`xCPeZEye$T0KfH{+L8K{e-2@jjsOR^^HAK9)Hs}Q>$l;({2BbZvjA_KVxHU!SGK8x7;0rbb`)>y5gUuSer9&0J-Ywd>z1?}ht;4n!{idI&IP_tiCM=nJ=sK3#dWK8exTh=}nS*JPqtS*47uGJJBLaP#T^L15BDmd=yN$=7!}sg7Qwt25+KK}TH@(sr^74DiehA3+isVk)%shAP@XkC2!Qi*3un)e-H-F3Y50n0NDTfo?=r3qo&FYwTg+H~RG7ijaDGS&9(lc1|YsmQ*lt0=neg5ihEGERHkGCm97}uS2L%-2a3Fl@%faOGEUHCGC2&^gpK-q|a!X@APw(|2xuUL7E-HESQQ41`2F_b}ZX^%d@Dafr@ksGKIW-C_p`@?)>uN5mJVX$9wXB`0A;g3m5C;>;(qcWVR@8gEDEFE}K?j0Cs-t;k1M2juySPI05P&9exva)teFJV!(U?id^J4!#0+Evqs|4n|7l@wI%anZb^vs0B*#{(O|D7JsBRK_%3U|%HA)QyS%#Vde;kU^0~Pzb+awUV!6jjmL82zq5{?862HX-vhG;adnwUr>=q_R$1#c+bia{<IcKhs`Rvd{pIUb5*uh0e~333BP3`MkCt<S^(6UkPS|yp_Een@V{Tf%>N-nDY=q9!nqx*x1y8c#n9MZv$PI9Hg_d)u9LqrPjP(_6LHm2w#DI41yyF0ruPtvL_UOJ>vh3*0fNuDX<MjRx?1ytL!Yu)xl;;IeU!%4SvkYFm$j|Xq1M+qCbj&lrXsfkuoe}mtzQxy3SLDQ=SPcVlfvtiI|!UR1PwJu;nj$&L}EI#V*{lEgOe5#JF9Q5k7_pyu$a@azZ4+DvjBloE2UEe-!;%j>%slrmtka<_3N1<l$)+3H~8S$s^4)FAFN~5<l)ljm>NlISY3EHW&bMNCByg<>ey&GSVe%)6$bLIzxI?Hb4=#f4>}d<xuXU?!<NM!6QsQL{?b4XOC%Z`2qhvK(lDn*^5Xsw>V&gH0kLePBB_|5ccO*6al?M$GSFZ9=gAmOk2l1?+Z^q_$Q~c!TQ+1Y2`e`uAaw{4Ye9vzdq9V?*G3L@-$nj(M#2lN)6sB>7iE8Atu=oB9t)mB>^IgeEUFx}vz$AYW4PiI$@iknG1YAqsA<K0zZaM#h33cIaaINnGi5<_{K?1E#!L5Sq+=mzT5e{*?92a#T0<{2ZQn{}qWlq}ws>xkNwG?!V41n^@Jj;)&MHHe*9&)snt5h!Q8mxb@3sUh9>G;)1UabbTdea^te<QVtMHI~jEVZk++<2F>`N3^1lq@4*?pF0O-x!~u`EAj3f~0)DO>}Wt&zmY68nq$!J6gkh(c=XB@{);{+=i#p0ow5Fj-kn3vE%{R(}Wn-S4+(IKK~py+7yP?WA1N4tL;*qj7;?WpneOQam*hT95g-KzS2c59}Wmy>ZfJop^52HVpt<TSa4mEg_8oabu1L<iauseLydwnX4%$CQX6x^=uLS`dyrKR63S&o6a;j#f8R`qG+f}%SZkOh{R{_Y4t2AzApB}C=OxeEFSXTG;4%>jK!b*tU^9zUe;U<Uy2Wd8gQ{?*_5_`#twv8G7;U`^liLoF1nRAqfC%$A_AVx(aowv^-A#Mt|!4FSCT<OQYeGwSWv!ZLq+pGU_nj+A%vE6vcP$5(30(vq{eEn^)BX8_z(!1BrmA(EBJ=wxN8YNOO1F#c<-|;D160qbe|<lI^f3Q5nM_{yN~d)AMDaf(%3wukT0dHLSNm_ipANC9+8zQQDo|hHf!xR<ww#2_=-Yh6t9&(kI*uzmM|Q4XjN@fXt3tK)kUrP5ZZd%CHyGz<a`5jx<kk=pJ)S6u|XE>;;ke4Z0)#>j5~Tj<n>{V2j!y0YPuu(d4fSjt2`5!*@~qb15(HEMrGc9$%jt*p9rqFd_!&$UJ*0=fnmj|gAY?EVrmf6RIqEX(5jPEo<Q9l{3WManrqmU&=zc=;sO3-c&g<xEkGwIZ7(%_!&?Yf+lGq_G*_m0AU9NGn_z7^415!dvKpd}{+~CF`ihpa*2P#Cg@C~2U4lhl2io8lz@w{uMC;8Y*hKR-Jgnfvx9?>x)@8pL8b|jTqCwn52q>CedoX^Z5mVVdgmwMq(aMw<KiPq)`K2Z6(a7!KJzbFsQ30<Iqm#OtcZT-+XK1140jp=W4~3bb%|mzvggv<_US&C$#dpPEF_mh8d1LKSKhwfYPm!n)j>#Qsj}>Srd#ufBBAVZH-Nypy+C4{!zq;F8d#IbZo;0A-mGV%_zXrcp1ubw4)6RBD`e7|nZje)UH;KS?L68C`A!VUu#yZ52Qsfz4-987!w5F{X+?FWPZ6y+wK?Rpn<4$zmUYN-ar}7`lRw~ztEPQu`bP^qFju-VgBWo+kDUV#1DQ8Y6JH4KjT%$hm@tUq|QKwre!p7P-DxUk3H-nH3cIJW5|Bm=Y9T-X_I?3Qq)1W|ObmWdZ+mAoE02i3<QSkFPj6FLn6aYwcwNr5WazgMp+lD8LipQ;bf_CkbQ0Fl61<cT_55I$h%wo61{MKr2zbk#2I%I1YNdTiXGK_JWY1By3LFrCF5@_#*m_C%I05P<ydQrB#G%yN?_^gmVt~rrUkQ%Y+(0?nA`XPGo2o^~hqQ5jmaO_ZrGPE4@(@ZkEo)<XF)>wR<f>n*AeTC3%Y?1UbrnX3>_IR^(C$sPHGI*dTdDS;iSDhYKRe>)Z!O979qEg7-90A%o=_UXin;B3}rR=&1o!*?ZG(R$Ol5a__Sz2VuKB8gR15TBj1(59ylhc6=DSz!TXC~ZDba66g4iwz3Gs6mtos)cn#YThT4L6*eIRq>gtHFDZVnJ6p{EV*z1fW~0F^F`l-?EgguD2b}_M!cI`i9a@NB2VIH^io^)k4*j!uy1vH4B|NSBwL*mjK~h_Ud$=*yk|;)XRi}O)k8i;kI7j&WW^N|EgAajhlK@Tnh~9;n=tZ^iV$sceAcTm;Y}XWRZj`26bZ){v&8`V){Z<4aV4f*YvdWpsY`#O(Xn3e?w7n@?{f0!8i#htId%oWDkiu#J=`!U+zOR>;<fIH~xmv?A%YlT|JS@%o?MwA^Mk!Yz^fkgZE9UR>wli<fZ7Gysj^r-v|j5=F6gWfpX+*KikbrElV7Pg^Bh{&(g9}@DRWyqst;!m`cr~*UrFZ+2hezl6E#zzkBit;WX{3;Zf6l<6dm>kTsI1PoVo6j1T&#!|o0Gb&sxYEVB$IklYEKAX{Z0IkJQIq0?Z2Bp(QPi3$9{uO|U~4DWe@nl_G6u}LH43e|?k#|Je&*zt2pAtNHTQRA=UO4JufB5Al+{kN0GOq8DX0esytIr-ir9H6XB?-}cqX_If-cR~X2;n#nV>ju;BbGqLb&Zr@<xbK|qj4#<tNX?edd8ctw`Zk_-gJnr;^zH-#$A;w-aXijWgZOq{eTBN(#CXyIBZl~ux+JjXJ@kr;<c7+m-j+(Q#O`kKbf|#6%hOr{s3*(UM&)rjfMy<M(z~=<r-9g3{6Yj=r1?{pOrRkvfSr_<@|aV!H3~yQF!$GX_?*clUKBOCK%f6=&%?a)QG^8JeeV>9sAul*!xxwuX#8YhI>U``f)60)VMJjIkBsuA!Q<;iIuud{_An?X^rG@XYb>`i;4gLQGj1NR6oZHkW7x#vyc0L^tdp^K-4`6eCD;A>!$c+3F!s&Wf-(k1W~xcFjA%d>2?V;bau>lguE>wTk&~kpS_3sMd447T1Ddj5n`Q-^!#w#9Bmip|{y`if&<q3;__`GM;58983Y*42LkBtLn>DtiL;WfS|D)KGnd^)BW*u&UE1!yF*;iK;LI|cQ7iJ|q!4dj6k+L@eyNFKnvoT4O+KWlB&$mfFq96cBpv?j)0AT;}0|nR>((G`^EMtKjkzx^KEy<N&>ufa=6Q(=|+qPqu;wG|bE2(?Y((q~v6gmvGNt<Vx&e1||W<hC1m3nq5FsNeu8!#?cs(*@Xjdk~i<Fh6U=PGRh0SBA=x<UCnS?egmrLys4S2dQ*IcMH`BQ<AJuU!R2#nB$%NbBvFq(GI&@+I|&KkXQEeMXoEWMJS*K=e;S${p|Xl5o|Ba>$%Regw?5<06jZe1bwb)2VXiSi&#wRu29tU*+#_h3hlAJ%RT!e0rn-i%3t!lmDhqd`e=RMowUq;r#QbQ7WC_S1K*YDYOp<_AIr5gdV~!qTyz*G41c;BpZfsV-zl~?y@mUFo^|V8QC?*19KQ#Nb&>~2$D0@SRLODh?GBJ6)iVV=}Y#5;DzIqHr?c2*aJs^pezVhpb$cm$aaE$#i33~MGz%HUITDtWMK3<oS4AOE+(ns(?D)_f}9#xEH?rHmC~8k;JnzLw5*-F;AQOQJOdeGBkL4_Eg%y<ZHAqPpY14!RXP`T^!qmoqPp3GO9%u8$u{|#NF+Q>{y>>EA3HUwUkuvQ=~VT^*^ImdJBqk&#!12HkgTk&7)>)o<-xK<ul}0Y6F_sn`tccRrMZKvOf)RXf<PnRiuXxe?l(FQ{3J{=e|Lz9ijr69LJm;1FMbEH3k(FoVdtvWcK%d-{=xvYumBnb|Kg3$2$qE7e%`pQZxpmB$y#5;P3=?8J>O8lYUNbFffx;zWT<y@tELRGyc&9Vjww!Xij)$&e@a=CBiH~5U=|J;&pMF}mMgXIUaeC>_=xM1yjB6%>Os3@l}IA{?)Vv^1gL)o7LaGrg-<vo)v9G+<KnMrn?X|5e%dwu7w+>5@S^!I5#YuIp;qDY0Cc_<0j>D4epv?0%tx2m2^~LL>SBbQR6hyyYXU2Xa_Me{cRukn3u)O)Fn^!}x|Oy&Vi{pZxALl4W&(_B(Q!gWt+_2tV%K|~Z&04E?Dz|{zqjw_9}#jokp`fPse#i)0^?FhRU}Ai8F8!%vfu8V5(kN-zM5$O9bwOV+xgPtWMcT_Z1DwaExm4}@P$IfhN6hnT{M|Y;LIcGtH)IEG5cHm2aG+-M+bWlJa)VghYhc6b(I|$Gn==EaOGjF>f73~%QNxc{K-o;*p<XN_zHN+XG=86bagB5m^eLkftUp8;y=xFpH;q<7HI(y+($os6&5}>_J^(k!YT)CUEWurL36ivuI}}_TncR!gCf)(yz;<29U$;vm=0rSJ~F`jTaRo%*P}8ZKbQe_4~CJ{Ks$#v&CK$kBY|wTC$L_hG>Owtt{s#I@LH(Zpa5Jgdh9naQR&E5z^>-olJUV3p3I^YJ?BdqyvQwqdNxv!RH<Se)!tbegb)TeFz_5f4KCaqJr(u_MsSVawp&dZ_>O)bS!ju0r6FgJ{JxSveYf>ui!ukq^t#65p%MXjc+IZSQiXBW8LBgKSnjNZPX8YY>07JiM#v|yOt+kv@;lDJjx8qMn&cqU60P-LF0}7lKNqk`a-h~fQKptyI>G)UFCVQ%&72oVEEq2`EaA4pFofXZhcOKL4;E@S2gK3O_qvGU*=>tDeI-(!x^+aJ!#2PpA>Y++=A#$P#9A87(ao;Q*@P;RrZS+WF)+bV5#><72HUZoOEo}b7BjvOhoB|1?ipgMmGh+>GPkoASO|NZy%-WP1SB&?LfD>rVS=D#@divgyoMVAQyAy*^dy8ZdXH-^3gx@0&6>Vu!!h_C$!$%fX#V_jzi<e#l~6}!nJH>#Oa$xqpbvrQ`&T3R8;q(8MYg}P=IqAZ?P^sOF;I)|t*=)%;40mfZ*860f>qCZ6$M^l;z>WBaki$s5wvV*Y)<x@s<K`Ouw$)ZTls)5;J9hi7Z6tUnT<#Bo%9VSiXW_-(t#%BeMSpv;@cW-;X|R4F07O7d@5PY*{XK9TBD{jkFK_FEGUO|2m}#8SVj@dF;#@y!Xh2@ga=(LvW-^yj-igvq&X@ou8lF=0rr3f;2bwOd|iJZ^~f-i?(ljK@i)tYxAI!q*L``f?ukubzcSSHRW3<=A@_sU_17AaF&lD(-TIZbEs|k<)w-;&q$F&L?+{`?{OYu0NWNIU$1`ZrCYDz<EVZ%;Xg9xx5|yg6j<j|bDCEs&u5CnYAO46T`S!d+hP&(d`+C5wMD;9jvX4SbRCyQEzsKMil>j#$P^UnyJNK*tP1NcV(cjYH=`tNpm$Ri|R%1E6nRvB&S-#{F9@G?nSnBkW4xJ+-?n&-w5jlKg`?ur(;1eb7;<8d_hGx^#+x~e56|QJD6WQseau+MzMgo)^E5QHQJ)&LD29Q46FI2akwDAg>e|5K?M#>j+a)9PZR?@Pf2uhZ#5~0*8Zb1EzC;&wS3dtj93DQ1OJ6t5|c{@&w3xO}GF-a^mQgq6;!%|>B89EbO6okW#623B+pAs4p(pn0(y_C!$k+)_4b5)&9!K2Zv+B!wXVTzzj@meoVCHDZgIVmNsB{t#8R{~WY5O)X0Dw?A^!1~L-y_IUTNs*6g01+!Af(Wg_Lz$`4u>1H<14-T;9aK~I8}{V=0KVt)i{V5Z221n89GGD6T=|i0i+x*Q?EDU@tz$3Z@_dNa>G6={e2+Ly6<U~@D!i^-?uP_zPhVALbv<q<wv3FKPtc`)K4sfb#VCVz$-2RzOZkHU|DrhwE%BtPD?4FScmVBGKXH-m7&Y^BObP5EKv<Q*t{&VsL1={96RK>D+4cOk_4!0J$>V#(UTk>yb16?F_NRM5N@=sbi>~`*Q$r)j2T(P0^9ceI`bg4W##x&`@4Yd%rh@LugC&L+4wN38#@@L>M|8l<l>=Vzd}<rkF-GDipPXL@fR8FWI73nFs*n>|<+>BWa5K|k_$adta-E=CS5{OopF@aKT%iiE^-xF>jbB625eeBl1L|@|`Jf=Zj0U4fXvokcwCd@qv9%t7kUiCJjmv830RhD^#{Q+Rh3qvlFl4FY<^UrzZ1TqprN*IGu7F^K!;~vNTw|&rS1Sui(q@3U0-9w%A7mBW4zh5;h@z!xch#+4#`*08u?b-t(EOZoJCTP?(;tD-`m%+=7Lz{bh7epOXtQ`(V!P)>8)lBnti(Ob^K|w8vpRHEpJginIHIhMdN8J!rc*UaA#^K))H(@i9AN7-`b9yxsMGKCsDSH)r<X0{r_2_ti`I3j%ygjU%@48^wuSk>IbD2+$vTO<;udpg%VL<YQ|JvlZG+r1sA|o^`qGPRc^_?BN%81)GZbt(#0sZY3K>Qzug1n24mWBvvO~zg>~-b}RN)k^24+dvabm1vS3tUTRyBs6F|W9!Hty~qirXr|p93*YL43J`h}eeY(nS05s14EWYmYw6?p%$Y#A{C|V^6h$(mr0rUK@fa`Rb(OSzpBBQa0*_ojaFXgM3#w^KlL(LWq&p;6OSu{-<bmgd^8x;g|>)ti6WJ>hU~gX=oydMbCNwQ^}zP$4Pm-4=N8N?2aEkW`7JgEq?M?TIcq<D?q#tnq&nvpn+=spc`(;Y+SdHi%0TRA%U{g+WL;`EePZ>Ym|R4u{xbfDtS<L|4^1P?Ah=riu{PAk<_xHg29fB1a@2ETIRW7T9Mvgp{OIVKs$kL>%^I10?3EC^YB}#gx>Kw#4(;_|3q$kgTVBW13f$+#+oLc(n374KZZyqe@r@CR>de_(u7~*h7!%^j@qO04czfsKSyVB$m2wYz`@;UL_sgyBLIzZ^kwv}Gj;U3vG}_Npup2B#(mt)isAFhD@6-G!Q2wbe<aqDWEwL$?2JL*09@E+<O+?#mfShy2qdv&J6UO6alwv8C7c@ZgZFA7oq{KOA`ISmkfejhSjk5-sDfISS&_``aMJ*FP9Pok=P#O<IA?j7$zH?|K+tGMk_<Yu^zGPrPjqo?=vGtRgf}Kju;LC$ID_gtCKbtjJhI&YMd&FI9pl*5{>y;w2_7$1ETy&zw}JTyE;W5AVEaU7STHM`IN^cCgdY$FE%YjpK5nf5pj*Zw3u*9etBRl%0aXBNR8y{!!T)vWz~r|v>F4+ggofsZ^0!lrss&7QRd53hbxd<&{~o`=&**(BHdW$4*k%42gQ*wL-koxCSL~s?s{y}Ujs9UI-XGJZTb;I*NE;$VXpFr%LrKu9&^QM)D4#(o+GvoE0mo_H>T;7dpLMir_!-?^2~{ih_&3@i4r>x#n(qYi<NpwZ=tx&XTNnvs2*MPPQdyb5&mAQ7Bs#Z^+l?O>^%6Y{c{mLHgy`{5fWRA<6+~&c4h~!$8d|-=4lb_xvf|>Q&Z(=2m=!O^PG3Ms40Gm!(D?jAvFpxA<Rny1x|TyPKoPk^%XiuK#-h1nmPKK(M<PO>aW?jD&9e8W*w0aCqM4uL>Er@`;pYH3OeX8>rpL6>SQu7@m=;m^g4PE1MBXcbR&)>VPi~j;fX4n&5hW$7(YI<u36ixqXy)PF{DKGj`IIBz!Dl$F+jM053=1-*P^^5+CF!|a1;!)>W8xllL&B+jZMLoTc<d9&9&;UI+B#1HWI89&olMbUEH|fa_UN1Ef~ZEplzC0yx9x})f<Y~|w#7V_LNl*STxS=7W(WU~b}ZP6z%ZDzbx<BxDbAK8PMjLv$6@HVX=gdzfJBfirhqy2!u~cuTY1(7c|t3^24UiXqWAZcE5=$?3h*r4WAz9W0?-4xj9Lkv>gJV;66@FCkvY<0k#E8}?@T#^N$wTogM$hq!Noq}Stl_(QW04<GYA)6;RCH%e`7n_Q}GpQGVy*4q6XIBHE3pZMHOg%XD~jrU{Jpno>ieh(YzUuEa3OIXxa!gp|&1VPVG(L_N!RbI9JJ0<q{@xvDBP*H7Es|^hN_x@F0KCl!M~%E6y<8dU8L2{%8b>_Kh;J&@x^SChd3Cm~?HgvGRSf)<IwW$_k|#T@a#$T=S4}4%)>R0INrPG7^dbw$C<!VL<s)<Ubj2Ua37W{4BuNaegr=BqCO9SZ#Io)9B~m7;q5Ewx3Q>W^usbz*60*gOF01L`Zc`XWsdcf+n)LZSd_kV<^rcyJ1}Kd&9jzm|N&*0~KmawNUjeJRc>flf^R(s2<U+i#81P%1@HtbDunQdrR^;a3tUQs@Wh*WVkZZ2=ql?$Zto2Gp}*dD_k<U@lMEERCpkSY7q%k4SilcT2s&V)~IljgPx!IYyIH}FIC#&98LyCccl>)!}C_}4!XcF*4rGoiLh+YydBK9%6nB1>=Qoz@l)~TqI5;~@WERy5q$Q(J+Wz454l~l{20D8`_hiQc{>|jou(|rDmP752$W-V60GJ_2-uhwrv=*4g12|n)*o?SSDsU7*?idXwr{!1j_(4*l&2m-wB0g2L+iFS>#G@=Rk-e@*ywBAXV$EGFxsP0RCfVuEP`M4|2JlQW0{tRZ;0+lC?&2my2=6SGBAvU?{de2`{!oX5N<Yb+sx7$cD_UKGaY5SdGNWl=6aM!=?_<J3igC}XWdGyzUR~CN;QqKaucZ^Y4WIFW&{{{av(M14&MNk>h`v(H&vs?3e{?04^*}bIbHKta`Mk0L#V02!155=q5dvr&Z?)?L0z0v27;+(N53P4P)eJ;#1>}{zu@tS-9J-d<2?nF2Ib&;aI%{;<F_2M;&Kdm+SgPd2v(#|QEQ`_y9uyAqEF(=LOo#~H0srZVym#D2w*}ZB50z6rS%D`O4r8!Cd8ldb5@Ek-?oI!y*!rB%4%xO@rGTzVqS^cOlL(PBqe8cpX~0E#W>3=_Ftes)%GHH255E@8YjD#$xC)QZCqgG|A$#l0U$ys(M?S{fox~E+@{Lz^{Jy(Gjmqp?*oE{)9QOS*g-J9=xH~&YGF%fgK%B7BFR4J|Etz1Pd|bJ*Gj<b;$0N022ZEek(495BzRkmeT+ZLlW3@AXezNvuQG%kj2y>8rtL%Mc7Io}yz<V78J1XI9@+ra2-`1I*Nn^j%o6p-qt4gj0r?CARh*ag{G3gY{gx&~k`}~1I3=k&RqW*R5En&G0vgTVcZpn_;^4I!Z@E&%sKmlbsV`;_kdbS{T!rHN_2b2#jTZDNukeeu(o%f#ly6I1J95gnCg*`qtOkKNBfybZxCjhbc{ZPv#Y#z}?~8JROJ&GWV-RVn;8~jGJ5*c-kox(tq**%Hh$#nnYZiU9n&(rGec~rypD*Gf-i`GLXkUAoMd~{a_SwK}oBc=;@VqxCTA&BZ8Bm(YUuFdRC~gUZ0*aEQ`j90~_N`XhawdKJz{m-)1xHo1c0YrQYqfHnl9qo;xOh6AtR#bdZX^5@fxeM|ysd#@J_J}}jv@#e>O)XP@pzj%S*Rdvb2LjxPy#toL@_TwJph7yYjGGvVjn-@w1XO`!idhfYyz26?8Fne*`2E^x@5r2>mb`@^OMD1T#k6v=&B`~wl2xgvsDTc+S#hm0o#$9$os{j^H4M)R<%hn!Y_tPJENu!F6%m>->QHYuEKY;_OhL2k(Kx?D!<w?+4k5aV`0fE1mt@wyTRAsVk6qlgn8H)swKNERC^6qg|@f8cx1Qp+=#k9<%Csx=H|3Z6|!Wvf)-p2MPh;%Qn)?Ah{!5^27Oey&fkLt!7mKjPb^l-WB9W2cx}?fH0a^B(GvK?KBZP1_ykY4!RLo2SO>hL)!*#X%d#FtqWY^*@Fv*3(#CldEV+h8!I77cc%3}NZh^buO`pL}pbgt}XjsDbK49mRebcjx-wzmg|9~5!Ovw=YGVzWbvdNPmR`0x}7q_Ai`v@wjKj`=)IYT9AWl8jug@*Xw#uDB*(}j^W`D#~={NYM7!oy`aoqTE@8{aYq(G3I7Oh>o$N402_M)z44?)cnHmh-KR-9|1ev1iPSp2Z0oib3?iYyBzatgsqdXpz04J1EzRcT&8QKQOm0Tul28p}{YsD5xJc4b>XPImH1Y7e<}%6tzo;n9Otstxy8Jp>^NHF^QHvcRXO=Ol8_p)Fzv69w<T^2^9OUn{clXO-s&c)UDitU1g!K2v&zAutQ|VseL9X-B-Cuvny84fvg$84ut-RDM^SyR2qqSr_e00NR#b&AZXX+0aRKS=ZU6wBDBKr@Vl`deZ#^y_b|`RD0GA12nk4GxoCtQ2n+<@^Fk5L;ijxCIg?;`4cuN-923W>J&8D3D{GTH2z#v&&iAjFj|HZG(dSWor;<(bCeAudr~P}3SvcNVU^ubx&RN1g!l5zJ5vXrA(FeuZqc5>x7!VH*V2gqGGrIwtFQnJ^Z(5oa#E7+=;8Y&R{$9Q0@C8G*3H!!O!4|z?yysk1m-rZBp@CMy%a?>`4hyN)UFB*13*5Fml}qzAMhG+2QQ|?H%Wn{j9Rqmk#yC6>K@U8d@(CnekwznGRYeBsM|!^wBUkHmdNpJ!Ayp%9JwVV_binHtaM7v#MJxOV3Di~2O8D3*Y%&jeDgOtJ#J9f?EiJb-4wZR23kqDx5fAodHDvJTHZWl&m-Rp>6Mjq0-oi+x&9u?G{?S2-PL9kWNE%xhQZnn_OLggQ6n$62vKh)%kQys$lL1|P0@POh;E9iVgBgm91;bq3wu;;Xd9hU)dW5DW%E2X^gQ4zchEk<NxTLj_uL_PGc8D8GYIrxfdF-Idqu@lpA3mas$Va%y97i(QlI(lvLaqLBs2%B6SEPA9cTAB567-vmFv&O_fxA9eaTZIBO0$?G3C1_~jR9e+VdDl`7S7=oe!`J&$*{*1ToDg%g$%#W#7C}5GEg59G}Xod)+U_FLV$wDyeQ9u+@A$*g{{7T?nSy6UOI7Ee@=M4Jd{in_}XPOCu*gwr--%qhB5b5F!Y$CFog32hMyp)&foY&&C&b7{HGv{A)M|v*6xDk;7`fw6?|slX+K298Gc<=29+(;?pFhcUMR6jS+pQB0_eyHKD^DxpPk3S=)wEd$u%S)%K`J74_K@mrGw_UI4W}1ijy*c@1aB4yGyxc*5L>p@U0wFzoCR3$re{NBND7g$nJ=%V4Vj`eJ|_2&ZBv+9L0ZmvjusKS-9yBb3}t`3UtcifF)d=Ov8P9QS@@<rOc2RzsOc-#j?25z`!sQ6#{d0QOFPlcCk^gs$9c~w0i3)m&5bkw3+JD_OO}fHG6Ld4hC^;<3}36_gtwcK=g(r03f3C1Xs%d!eE%h!a*$8ky>h_by*|Xh`AdYoRpVB2sC;qwzGzo1J5O4fd6`pA0|`<_!#nCRj$BnGuUTsmVLCSqd=qc<ZX^Z1ZW#(&Cys9IQ`FzFNOhlBv$Hg>_NJ<xPyQla^`t?CWg?IfM7%|Y+ElrLtRq}Sqwt8bs$9%@LNKYaRASozS1Qu9~P5QpW}fymO3pBACcArG(@o5{N|~O7my8JTJ+d`#x>Nx&kTsCIP&*cr=nSC6@nkrKfeXDh_j=3s@7&Ttfb5r>VKZJicr^x>ftAr9j5NXkq7M0MoChMJD>+|445t(z_^Q|LnNa^CJ(VYjmIv%W-elB{$}+V!N`F?$Z1w@5G$!%scG|Q9j^delP;u*Af>n!E4c)duPyjEPe~2~0BH22*IrGVE!Y)FvKdHvf}_l1f`h1Xs+J^ygm-7khv+8cNGi%kBWwlm6F#@`Taz$WxVbQkdGN$SKk`q3y`yio+NdteJD6a!g>U-J;8KyQLe-l>`O-FP!jEXTp<-P8^e!&0QAegy;Z=XHs0{skPpk7zXxrxgDRpN#f*M2Hcr2P8T7sT(v(<VP)Bx!h&Yde2B1^0u?WKN*72W>9^-*BDTTOKo=X$f{c1x1=1H4U@+yy;Lo58YC4BFVcPi3ypSa>lJenJWEwwR{SqmnTx%=A%F@YPfrY?&P&O93P`RFxnr*AI$}<zWGeoc3!0HD1a4NDG)Zizlcu5wT|{WeWf2=%rRF1Mwz7=UCq9o?04o^wH&bm7r>3^vGWupoEW^fCCC8I|9gJ)9!lHl#|x2+uOhi_Z2X24CDlVjVQs4t`QB+c9lA8y#JwFQw@opfG*VCt|Dcz^%!)wIW)R`q+l)SW8aoyPa%WGAi+cF_?<@8Mp__ew+g32n-5ba_h?jU-%=|SqVMTq3?+}Xl&EOjl@PW8F9)`Z17@81lDOsM;bCWp*s3V;G7^Q4&f~Z|sG!mQprgf7vm7BsJ>-?PHpF+ddm5KVY8#wZ364A^j_`qIe8a=}f|=WgwVP&hTO<cEjX{FIGR4rp$g7uQGq3!ZDhKJc1lQgl>f9+0sG-Hv=bXh~Ijv}f%=5Pmrdd~v$w(#$bL<mQ84W`Pp_#^#DSNF)D*}eU5`j;;1bZSenwZSs<}2ZakxSqcc^IU{Y#b@Dv|2x$*85@o`9z2ekBFq#!f=W1RWvE}*LHIueNyBug5v~Gu$2Khr{VLctx1Yn!^F@{C`RZs9tM|o_&8IJR(c30mcqeX8TcX={y|C2YZ2^$4RB?fe2!Wg8RmV``;IM_!Cev?g$br{#tVOyR}n4d;&LRBSkdVfVfzmJ5c1YX6htwyCrEnQytC?J20a339?h+7wUwGIdOlP@aEMjuVwAy>QKg|kY?)@g$jH<4k~ID4j$RU-R&EjPu!T7c$OknH9Hs>cZU6wc<ShkxE<O37p9RrnxQW#AxWs*AhY8@y9lwTEnsU?ckkANQAeaAQ{Jx&l%H`FFHsXn%z9B+;0CPJiZ3-QDphj`566ESw685l2PFgt+Pf7u@dy0Xf&vC1P;|j*Tez|%~(1p5^b#Ii>&`3oPLjaNvY>9Nv;t_E7{9dHgy2zL_4>kh2##0D_M#{45Sd_R{6K9~h@e{ynk)S?M!8w#rOcFl7>LQ$%<Pwn3(^m6j&>6y(T3zUketajwTgl3lg#Nz9DMlMQF0!O~uV6$8KcXw2sck;Tei1xI*S9L8!y@SFa#(|3DweQI{bp^dvn4Hd#NsCt^7WcQBHV#px-FfEXeB)PMKhB<tt`K;em5il&f`sB?&Qh=b**W4R;le~v%5_L{`Dl}<&1hc1POrB<h}pNjez_!@WV`}Nv`4J*G#1*8X25PCS&73#r53U555*2=_U|mTx3c)Nx^k>2U>vHt=`4)vA~155MNW~*oI3(<}8(m7+bM?Zhgq-c>7td83EpM%!J)Mq%c^PlWdUHC^x;Ukgc_Q#6Zz}sAY=)#+%(DgnfS_y#Mh4_%pPsSw~@RA-iC1aTh*&+2=&6)Q_3vY`R9yF{Zekk6K>(O+ufaw^(F8<J;=e`IrttH7<cL@#Gk~DHejHk(k0)VCZ8bnu{o>?XFF+is^_ma8g6gGxMA%RMx$WaCZpX7Mey9h{y^=%;l4225U@_deR=|-`PNulTD6kD}Pp4sp(AZaT)1DJ030B1)7*OR+P00D}4@nZIr(pa7>J^G?Xd`?n7}^p{o1$<%6H^Lp8K*tMqHVW@qHl^HdTvQV<r##ub=|i|N-3T1Bc<C3`MQFxO?%bU4)y-3(9DQIs8*J6-sBug`1e4JZb!J}=g;g&L#v<8x;OZ@W5+OANvv2RLVsit+bFc&7BZ>`I`1y6MS&zsm7@?#}NywZT4E`*@X;r~HU8Km$T1a{;9QILGEHZRW-$opQ?8$sEZbBagnIhaOlLrFR4<7hOO=^&yYWr1J2=aS4+WYF;l7>a{IEPa#Bm!l*L$L(41%vngT7GAhdnHp`2*e0MmSoAa+4Q%N?=wkBo+@|$5DZgKOY(BMYg<M1l`qO%o%PHv+eaf>@mQYhvOTIU(HJn_MXk7fo>@Aar57MSP?xEi9Ai)r@PxHZ;p#aCq~kmMvn^B123PDT730|#{X88Kb_Dj|}I<~Ep7xFQsbUW2ZsOG|5r3XcORZ^aGmf|ozyC|bnIa?E*uhX7DUIEXF}rPVyxpepP8Awv&L$zIJkf3iI*?H-j?3Pi{&qP!)(%JHu^j<AVM{N#gyw+HLDg)hA@ZIG?UE0=tuoqDv~xx#M1H9vJ>90W!f55&R6Y`r1t7hi}#1^R2GwHeCxM^Q_GwE3i`^Qy_<Q5|`pZl~pZEH6EOV}9VmVk;#Q))(>Qvu9-AR$OLE1ew!{o^V+sKLpkrZU-8LDAnUj(bs#;5)ch&UJ<v^d$leXqQKoD#$69b&-i|Uxj@?pETk@bFl+qS`4In1zOFy_PHR6CLa5+*mp0P_X6012?H|d5Gs;Q=K5%|j)SH}!fg}-P5CY<|IFtu>o|*z-Wnqm`nc0v?0gflPwDhf?20~K>%6tOlSa=>S1%8yCq8y09oZ1yapxE&QZdIUgdO#)(Fu@=xG+Lit1}s6;WSBTppZ2M@jwqBgpft|wt9N4e_#Toi?4J`&1)FAmk0&iUtA<ufj|Gj)p-7;3t2&g*Z>gi`_DqRV$qxduNlQsT)tZ$25@nX4oCl+jP{gkjZ6e;mIRW9<XrikJvZ4M~BBPIlCkM4P-r?sH={$gB_!9%4$v6<=2emjm*6inj_X;B7Fp@LXx4jK@ZAfz+estUeXVP6F>~dZT%pLo$rZ1QaWc~G^<5iQ9T1V|RcwrmmB!#QHHgoeU$dU~sA{R`mNb+(KRMs-N!9iv~cdxuHT6}|g4I#l$A*l2YB`nE|ejuVOl_Zaug7^C{Z{59gTnj4`%0Z_{3$6<tWE>6C8K3~#w2o$BydwJ;hWXTlGC39GLBI~9AgNmB^A7V*S*n!|EoD##l-M!t;++Y;IQoTITE^m{;uW+bb=}D@?*IVk0Ho7e!^>S@A8hNshamXhDVtt+Drh)~%|xhHLA%z`_+%&T{L4hG1t6mG3Rjm^VeX-B3hO8h+F)f`ek4XdG^PfD@A8}~AG!zt?n>(Tt8fbm7Lcu2o`V#@JTcoiA%`yswsRu0{AjQ{w6P;XOXj2*Le|LFDmfs6L{5MUhUMt842J-grFShLk=qmy=?wtfO)6@%uXXP1c7kQB{KG^SUk**`qDf@;&dBdg6dn=;2myh@Z2)BeY5-F7T~rY<gt{lPBX>yCEB0EE>vBJzPmH2Z2*8%3+_oHro@%;T?^cpYh8KfgzO}M6D=D7Dy|@Tf@28iPK`f}TOSaNWi;t5pPQIRpzNqStF=i{~$B|oe^5lxuns^tlSQ#XDws~6`DR~~#tWk_lSsSUPPg&eJ-g`k)MX%qg*7?>x4rm1f8#PIKqSuiw$1zP9YHGG=S223`r>Xr`RXhe))xDphpKaUs2UDEgf4Ob6V#Cv<`SqvnKGjUkwyMf&UuOTGaY<=iMCI!Ol{qoQT18`{F(mibxRP+@m+35%S!A;Bq|W5`;++sec(D}kQ78!M#FY_g^~xl-mOH+vY5i>MxZZO}>kd>c&GfF*+zTTlM&sb-U%%Sp(!)+fp;EqAT~T^qh!a3Pje))ErspnuHwIjDv7jN^f;9#`A_hAe8Oa2haHk!>_I(P}0fK^;Sg<4nSen36(137IF}SfyeUFciD&GVDMWdx@EH{N29InJNCL^h4EPGGkxQk~><~DG%*;uA2bRR%+^4Fx+=a+crc!^~O$<s09ZF?sHg}l5od^V%BXCFI=W};KpvI70+nsq3QGPHmE3WUCl3j1A0HfDeeW5V}v<i(X!^sx97C|EvV`fp6oV`fmG#0%wmqDMk0&c}IJPzypfaCeuFRi|-aP4IWv2epUxdIYgV{L=0StB#*L(+?s)r^#Lkx9a^}WvI)RpvFAz|Bmg5zL=`aJdU`X7DpzM!W_k<K!Cv<;Y&=%&Bp{r*mzjDG8d&3TggO?q(7w)-=YJe;@1(R(D{g$_vjuF_47GR8$E6|=Rkuc8nOX{YI@D5qU;$Bm=AsF?Y~8wlDv95W}Fs~UA+|MR1wTJ;D~pbFTly0;KVYj;Dr$<%BhYdMv7gm*>J~zBK#~hy}ZY?$L86J5)uCZD>a-(oV%Z!bj;UqHMy;q@0Cvs1HVYKvi^V;Tg$LGI}I<Qx@UrP;%c*qf^0+o4c`T<*>mMp>upEh^uOHyys+{BU~2HYK>&>L#KolpME4e*9PWD6jhKw~xnMsNacQ$QdpYReXn2$nn6Mr~ex8T8p&+hr3(F;r=<oL{u0f33d#oo$;d@R+Bf5@jEh_SwL;)n+K<?C?7R$Y42vWQH{lTiMlU1Jlqf$OO9(3U-njtBL;8LQp?eQA|2`Vk?vxT3oA@0v4psBV18y_$9SpWT7A;8!}njJ~;pi&y6OV})YK-SQx-|Q2r{d`oBsW93$pD6W5&_VTg6)V8(6hi4>63sf27vnA~VU}0c|EwxUyPRq9c^!geAIJX^niRj}L`|Ct?)*0k0+3km#RH~D@4F!@$!(CyMG8jU<&5aC_}f(e9J0twk6?HtH&#b|n+vZjsRagg@no^PAuTCg9^|&(yi==hrLy<=wFC?pfhb*<e%$GPo_;+?r(;dq{$Uk{nY5OY4?V^DVP|uV`2%=0mb@&$HQp07!WEaaH*O3R#+`I|v~Hl7hG=_&7Vq7_CsPnzbmtTl2v|*BmA{iKM1Rb|3UeR=Qo05_XJ9ovM^vt}dVH1R$djhX4d3e_ubF=-2L})@7u=~pJtHO9u#tLRNA|KsYR<8!+p)tiHTfQux>d+}r31eQ24vNLf^c?w$Hsd;1aDfVM&s{yq|voA9ZKd?g|_m@wtS+7w-xE#{7W^7PimqAjq?qEHMeJ4BTaH>dCi7Fl7I<D)uXVIQ*l+-6!qfXA2DV5*Z@i!`=Z8NRmE#6A!0IJG_I<gyc!*Ol^Wtq3#3HZ0vbNQx;F^BN%z!m<NYl{H0P576%OiCnsF=S<kv=?Y;nIc;W@u+^pIP{4z;`}FWt5~#j1&2lQOMS;oKT9IqhwAxbWXokk?_D-#s4%HoLT%Mvs6|A4+o<;~EQ~lC(ja<U}E1XkMPI3=njmRR&f=XAN34D+ophg&4G(lcf72DyCH91QBslG!I9&=jwjP3a2vh`l=A4wAZNKOvH2O0o!1vnL~wo$(n;|b?U3xpl)}md20(a)oBNHB&7hzwQ*Uk#rTi5_>)cjWH{mBT&Uf!v+^4iHSkVmpHJ4dw8^h{1$1MU@l=+)b%O1;-GJbVwrPuGv#iBMjmg@G)$I~ejyKQ@jgv-8$!ugn$!H;M_5iFX#b67fnFJ=8q2L0E>u#ZhY{sE8j?A$VnvWLe1i~|r!m|cJ?N?(PbWfUS0TcrPECZ!ZDcFbs^#_KePwBRJQjhO8)uP#307_TV%ma^DjxSbQb=L;*3PSa~o(y-cPO2*WSg>2oD)P;pb0n-a-$}i~5tOfeFccl}nx>ukB}pM<fkLZpU6hjbw+^Q2$gj1d&H06<;E!c85$tm%91f+AHupNk%h($w>><*5cUV(y)f#-p4J}jWhlLjHLAxr}pKN}yB~H5}iWYacP;~0$Kg+l(WoX~dFyyj@8sX1aMJZ&maQ(zi6DTu+(PM`4;6wSHtBwH){XOiI-TO)A4OTwjHVJf)lH@JL*54bSzPGm}g)9Wbb7ilT`aUo+AFO~Z;8&`Ye*^jOmIDAxZpyejKn-%Q{#ggU_jJqq*_ccL7-qg$p>U;mM;sw0mxVNo`gBT0^2YN$$N*W(h+2Uk=(2U*-MWdR9Fa%3E%7TvbzQJ$;3qUVoi%u8xn@!@I_7tL`Y+y-EWL*3%Kk{kY9znlI-o1er!V6!cviIOW>Z9l6f9bs14N}c+ZXMS(d@8|B;lm_u8gp{W4YLv+8@mds>QR|#)Gr?^(tbI(G*)!yWciGR1=y(0biqRJEb4fiW=Vdq)s{Mi6cli(=||XsNtU31g}M*STSIP;P%@QMz+xm#2m0P)^c&LMdhsNL4Ox{Z)|HDoumkb91wuzDQjwbN7_hx!WLtSeXigYO4VJ!ZgCH5#b&uG1Y5npNUR&rAJIXeWN>d%LQv2>yW>3A){>Y~^f+Q9rOUhC{dV>UV!<Q|`Uh2+a&|>Zd4IeyuO8y4VEEs-cx1>5O}rjawYf_O4>i;EvZ<5*0e-wQaPaf^Q{g8t1#CgsLqjNJ$L8l{$w@CO*C+mc(Z}`=PMe5USl-jXH`QvNLMYKsg&HXTFq^JM1O02jB5YvNdthF#e)$LVGlnPQx}7$mz}4VT#h>WXt({ze1dM+0BvI~8o5P)e<wv)Mm`^oZg(vgOHD4_ol;t@*Cm3?oU~UOGnrUQ_#U&9_fY7uvRdEc}x~;m3fqHEn?O(XBlWE|gs$>%j<va^DG;Ggu44{d<2;P-dz`saO&<aq?j+TQJP-qny8gAUcUGSZ)A6J+(DWrBr=Oaxnj7e=p{}AM1ym7N!qXLn;pF`BRmJh?mxE3jbCWVH=VBvZv?&P>V7G%yrxb@|&=UvCvI~z23*Hk=rY9TwP&)`lnE*PEi-M%qji6$y4J&t6$@R;*^vv$U2WUS(CtpzrYgE=h{9-z5BP%?h^if6Ct+TN7{O?AJE7xzI<EW~_s@#zszg8&(@K&HGVOC$JoAFI0Ja1g7!Wy`Zz9AtxbKEo4xK(Ab!i#Rc?zNb;gk2j8(>~ys4h;^j01q(fa`YtafQuR%4WCzkA>fv0O4HCUS8dAR>(Gxg5h?9Qk$2AdIl$_w2HBdxkzL1iSVSk^Yd5ho_YOzZD7P4zoML9R%&LI$7fz-Pe6yz^K<C3tcP<=P$4cP2fB2OzQPt_Q!Y|O;Mr9QMSx0GH|*XN@ciA%%Z2`A6PF;v{`)1xszbZKva#G!Ln2`x!Ur15D#UGK<Uvp8@cnhUa%@UKA$(R8)6z1m)j$P5Py98Zn&KS3-hB;4qb!65rvzZ1raTsegi0V~-~<#r9w-9pTR3XT`0`!sv0+jc<6ap7iuk<PJdUl1+{00U$D0En+=W}a0%I*2FX1ijJGrVPgmzXbnFAM^osA@*5%r3Ag=h5A8$;co;mj36a}<?VO?kAd46KyNvFc$dy9(AS7R93(~u-A172J}$Brn)`Y8;tlTf;ZejD1)1loq)>XbE$fiW0@H@~({goRkSV-If`y3hH-kd!=og-puw{S$mjOHdxj?%$?HBYRGc@9!Fgm%1*+^{qB%|nDF`liZyLT|`(Nm=x474@h`Ro4BG{`}<8Y(TS3bmMqIyR-M)RjIDlwnhij_{jZG|DzQaUh1+=w|F`l1|XG)q`_1u4px51TXEV5sA@?kaJ8U8Ei;BB+3kczZ}VPe{kl;LlJ`%k1TxSrgI|3q4=L&qVl{?bj9Go(fS9%(9Y4nW?ycAJSV=&!?zkL^31@Yx~X~(#b>uM_(Tkx_8cqtFv;~7CLL<|r8|yag+jS0EqnL%A|8~iLE?DomgD0{Vv+cG+Omtn1M2<ZN9!7?u9t#XL{dozlHJ{Gz~Kfytbh&V22UCb$;G=?#wHd0xLYa@a8_<!n!=*#aW628<}eiZ>wswkq(phW4-AuR=nc?G_i4H}4h^aJftC!2NcnwgqlYipY2|sbTkty)Ypf*y(@OrZnC|J8!v&q}e9+NuG@be2?$(oxgUkKKs~~Th<41koQA*#q%u@@wAowQ?u_8Z$tjm+@Y={B}_~4C2t=-MRGA(QN1kj<^Gl7DPVN})rRo@*xiTb-}moLfi4kcD^u13!ym;Og6H(_x1EBAyReoG$DR<sDu#A+AqRtJAZU}7V}0uJi(gIxYtTcY`Yg{7xz{`bE@s&o0#&f(41xc#)<_BoIkutE1#=oek!16$4GqfG!d)o#VHkAX9O3R1RFBlZL&2Cyr?&+iJ`XpPP&l3HHT;08wT=7U`C73+<fLua{x(x8)Tu71AlpGf?zujj@0xxR1yw2XfTDXYdMlptSp2XWMl=AQRa50#uWq0{Ns=bDy0aL=kNG1QUr{ZG}QgFE$I?6$~XL~Rrh!vvBmG-7jfSJo|jN|8P92AIF%GzVFuRHXnos(wJ;jOh-h2eL%}ni(VeQp<o$m$x>U>IaaGi)-($NlH7s)AF(WLP77>h-NtjZ>uP*+_`l@iA7tx8TU_GE(RZaAyXxf`k)9O$4ue_Rsko#>xr{2WtPXnQ114U%B{S^ib>rr6Av@N9l>NQrpfCEv8fj`#;u`O&<BXETRic2MPsXa9lp($j-v>AKtvllkz+6fh@i|k5w#5Y#EAYcB$ZiVXhUeO->*M(sa7`2yHW$@5sgF%=b~e(<TyAtnJN($7!frcX$?TBd(!bmEuwA#4z0CBZc>A(HJFIatz}4d+lWJ%CK&clBfR4=%*;MVUqJG?;MYc^l!)%su(>5EgzRY_5y745tTQ+FGRYF^h2t;S^+=j(<|+N7cqJ3RZ6u+1m47fZ9buWh3N1o{ngNFDtnA6(4U$~?>GdK>FX7hhPh9qah*d*~bkC>I0}rBPD^pE1eyG&^s`9kc#L^En3-jNb<im;C@v<vle&8Z-N9mR{8{EHX?C@kB;3IH4qUA%M!X~aZ+aqC4v$A{O5>!P@2xb>PJ`!Ze%@?F{k;)Ch$v2QFWrmoU5!AdbVGhB}75E`Y4di&odal<BpcO>Ywo?JLkvgENys48m`G7tIjHd%CJ}ovs085C}0X)Yq*j@H4_6q>kc<+fCU|-m8VH)sC4!FWb9vrEvDz`ia*}H8gv`Z;dN-0Htxw9X-E&x>(6ly|M15pDs1MR<>tHFbVx|Ca?^*Oz^i7S^lX|jAHOQhn`yA7F0(^120B9s1Xzk|#;y<OE_xkyOcKw{LW9SMP{xQ05)=buE)2H_FgMw<jhqBl~p?w|;o^uL}C09BPs_ETNh>-#J1wrPr<L%!a`r*+kPSBXH4!(dSmF`B)Zvz63JN=R6GFD{lYm=I6#n&|hc@bMN?Sgqey@S9ouV+)r0Nm{3Fw|<Mq`t8Lua?J49_5MAnJyo4yn`%36jJeI$?Svfp1SKwEH~IB^cVSf!5exmR&koz!LR2PDlWF3<Q54m>AO;1L9bsBziqDlpk-EVoM8FIbFi=~lE%bKU+V%5myZ-z&^eyeKKS}zG$BYCef6VtkW;|Ccy{Vr8URFoJ#i{4iH5e`o*$5~^pb8h9Y?b%urYSS%g3&|4<~M>svMJ@MQV1YkScl9Z@ae0A7Kyst1rdev--2G>>vSzhQ?ZowEQ&^xl!`S`!Rd&ji4;w4gQg<lROCd3Mj5FPreU{X!mNR9X{329wT9a<`$tn@BI0NgrJ_v_t!0s_x*D70#K`%5d^JxNJ`0FPGhb8YVguP8e0;Qz;z1FNEW>;ZMG^G-tbdR_h9*TR-H}qc_b6Xy@Yj;0c2O=)MOHix9_p@*sWWJ0J|{C1&->>*Ow_d+v%zB9VA|#pHJq$)cq1@~6c8GOYz`Vkgoq7d{d*ceKVF)k)SJv~qH-C4g~dSfv)9ajnf_DgPv>QQfeJgDyG)m~@4Z!YU_uhIqV=l&_*A33$_LtT|Jttm?ZEAqf_S+&oN2So&hvVZonc)f8EJF0VbBA^MhurnwSjjVoNYt1uGjxq^mI!e7$9WPKKLL9Xya{Y`{HK$>Kc3qwbgxNZoW<-TvoOltqip`r0gB@CvC60Q}<o{=XT52XVGea0IeRqhc>A0(A9k*%<nk3(3`%ub65U#oyAc^Ew0Qt*4OZTS+e6a9drPluin3}j(6lw`;hZHIuJ$^i7-(ul$cOPW~DPCD<k6q%78ElFj3>!Ko?>(@#NYlXwtv3)cw4yTSZ1iq>1F}h6<=x#f64jXwXCqdX^PO7M#>*G!_-tEF!H~IIzfO5qZdUA+k`8Yyoc7F|$(I=};LcpcrU6EN2TX1UamZ1eUN58L<r!kpa6H9oU0}2oDq!W<aW@22Pr6+nuO$=(a1Jysso*N&U*&t<smKiosL-s!EwR>*(?_wU3&XCAVDdw9Vhr>+E#Pw>?#ka+B*o2>aW2M3pq!uvLxrelvA!r)8_bppSLIeYYR8K+lj#NpdVXn?>wAlQHqsS)@!eko`U}QVbeA4ZZ<HgXPlsVqoI)iCHaI!=QjbFdGaM7BCVcVsQZj!=4BcAwWqGqsH`DPoK8YAs23|!=nt4cJyQ>5~C$X#86O)B2XoIk^#a*9B4(Gii)*1;y{Gqb>x<c5gm_@R6Zg)E<dKnY~G91j>xJGN25@4P@12NnNjm-I<s5s%-g<#y58NbO|Rb{>(XykZinx-lY4pJW9*Uv*7~H=htz|jcm1|O0)6KZ&@XG|k2C%1v2<+)+?~G*n2U{yW^?WWH?7YxYGeDM){?8|_3Y`+^`{><rq6Qzo`mXWF@+#|IPG(@W-Lr-;C&SXFPgncUH99qT$?67ZAauG_ukDmzq&r!tEy<0Cwx|8uUlg^m=hx5om(mJY7i?c_?X6P4dd-up21zJk4#3!@(jf~rWp#=Nvqn^)%IX?sWRv2Rmgx{zav*fL%@ZnDW+T*e70JG*BoS!-}9^A6gIXZk|zuDpLO+5$DYUP8e`|2fvr1}c~y-4b)UFkk?hUdHfykGbsF~|0dYhT2NZQPS@7UwdR$3JzBh<N&fp+(WwyMUPUp$)`_{`S{%U!!F_{U@wK6H^SJl&x6_)ifXjkJ))8RUiklny63VC4yCNlw9M9At1wPvpDp@!aT2KB!?>WIsArVAPOW0swqcKV=ALs8-ZgzTtQIBP49?eg}lYDELrqHs)XBFfrKa6q}Sfhe2!z{Dm}IFho-iRsnX+jLshls>bBqy2O+TAiJ|vU2362Uvv-aSo8t0hZFbd0bAu=2jK{B!SX|qlek<5b&&R2w?wK;?2E|nz<QR^^)s3f?)A$4#9H#nnHVdY*gVy4#colv{r?)(MJsrt@SeFQ6L4yF9k)vZ9KiBtml!UacS<%thc#cg9mRdVMDI{IM4&`AEVf9GlMKw!)E+kVQcauRww|3Mixz5?wUPtHu-JT+ZKr{`ISxwd|;kK%iFh1uDdUub#(6i`X5`&%wf~+eMbJWSFm0#gBap?bUm~_dQVl7Rlrd*v$fN{eYcK(*Pk`#Iop>oSs&^cWU4IN<8)75#OoE7vu%JJR!5T|-K=h0vvu}Ihs03X7)9f#yWIbp!RJn+#hrKDGYJQzpQfi=dy`3Xb<ml4!mI1;?Jnum-P(_LC5dGE>G9+>XD8XoM0q7u?<NyC;m6IBlYajjOSo$HW$D4G{q&yXO^^SbR=&yb#g0khCaA&5(0U*gC{UoVHZUejMFQc$0|*ZyP2fI(&=3RS0YQ*O1mVGx5FTJ0#QX_5!7@b_OI#L)jb%X^1QCgeMdHHHI)WuyEDK_}SmM%{0CAwg1c{iQy7PUfZTndxMD_3>Ni=4lFnK&44Log~cuTJjUzfG?{2D7Fx~~co{zDd#LJg6FEF#APLOmY%!b&;PY_yYiU)RTvalFfzwI#QYrKOZB$ksn*Z}GARhYXUi>$?o9L>{YD9#eizOFL_hgd1q{tGBEBSd%yVmbl~@^nG~d64tS{U_nud4;hS(Yf80Mjn!>6>3-G!`ug`->U>^FUi#nV$)l#9Ow;qXz5OI-X=;;o?AfWL?!1&-!$8W+bYGn8>L}hMPE&$nd9>?A4iU~}9wnMS2|I#T=ltAVGA(1i`X*mBWxTd`E0aoczG3xkl#@tSwW8nz^?7Hn_pG}#2Uh1a1s&_A+!`kL)5u6JQB*&s?9G}PNTq7w{<<pb$)8@&Z6%L2U$4$X*SPvAwq2E)!n<{~0v-Tz(C53Wv*bk!S+~URJt;S2<{-D_hTalC^4qz$xwq1GwHxtslx#U5$lj&u^R1K*Ht79)*K0Rrr;-FSB8SMN`V#(?HUYPf7(5kd+3Qzn++Z%qkfF`m_i4l$@w#R&PFRk%@IdJ7-kxgN)_vmoE!DP{)!jPAEp;K$!fS4GDvQ{G^$sH^5bZR*fCUocTR)C9P9`|9dwWKd9J}gS^4BPTIi@S(`d&YpuKs=&Y69{AWMwAvuE1q56-#0$#LI-m!X%&qPiOI}g6HCLp@_hR0s`@^L@XLG0mwtF9x}Gojs(su6PK%EFyI7Lpb0W2XgoaRTPO*Z1r{yY$=}#{9*xI}z=#YUSVYG2xL7e}Dy)r2^Z?T6a)}i(KH!P*K;?NJN`#4t4UGxe5s|r`j2SaN5h?%#Sg;^FqH6+%iB<$-c_I(pm>|B!xR~|DNS6~Ik#!NHS~OtmfmuWzZMmmWRO^Bi9}MKo9-?u1#Ecm;W5-&MXGN?C1q2c=lM2h>sWPIGl>-gr0!rlp07QtG2w)^&NeS}EX95jCkP8?{j1R1p5#NnWjJYC}tN;TX;DAR|FaarG0hvbv1P^RH96*7%Km(&<bz)^jkTMrcW>sQbnTP-ytWI=zCgMa|fGk$g=v=Hu1|k|Xm|Eiq(Lezh2!I5{Lq&iE%XnLwyy>~}L#nDIR7>!+w5>PN-2Ij+_uxhxvvf_fm#w4S-Cu3@obX}$>Lu6O*4h2OW&T&jQunit^d<hzOs%x8Rh{Chy}kR`^~buqE2=@4ppfhS>eu$wolvc@`*&*^Ddou*|Guqup`H--cz^|WX8a#j06>Hath?{=c8PJ)_8uj(c5m&UvtWRJypRVZ6H2lnWUkW5FSraf&NaRNZDkO9ytDpi2_N(43%wUzURO;$i@GBs4GL{O)KRLl+-zJpP#M9LN{w)6|B^}ND0h}BiMQ!4ONw{vCSPrvIz4F*oz<HP&|k={uIlX?JLviJ`zEe6wA^b|DtRvHd6&6ktQ$Gs$8abyS_-1Fm}S#9wb)hF`qBGur3zLP#newIeqK2m9yJKjM$JJ4In*FP8$}Vcst%y$Ao6gksR>1ekPSkrgQyGQa60N*-8LG^xz5xQ1rb%A=|+)~TK4wq?|=5bu(kD7a=h-j*Z;2ht80yPT_TTE$$^qPU$qEXYoxPYC`zbupbbT$aX2JuqPX8Hw(4checO-ZuD-{hbIw<t{=d6z9YOc(ms#`pIs0z9@4p_d73<jhXU-sG2`Vxi+XvEZ?O7UaDElNYnLMX$Tf3v*<c+>t*WEkDkE&@px3;-Az1>~N-Y?f(k9ptOgDN3{Mk{HZ%#T-YOx+o~$zukos>|j3I5(*TtYj8Ex}pJsBmv`402mUGjU)nzK%U5H6mlL(^ERnjXsp3{eb)ln>ZKp`!LsqbUMD%uvX^l4Pe5h0)=tdw{v#iI4TtX<ci}>`#PoKJQaphBM>wqLzsoNs&#M^SM#%+;;YHf{v4y4+r6dd7FX00r0^mrBkeL%vp*-YbQxAY}0`?q8{>Ta$cg{Sic#?%|MN1SRxUX^4iI>dby*bV3GU<)3Zq@Rhj6C3NW7a@v7zw<0uLF{=jecJP%M$RJhlE(N*t!xMy0DnRNyFx;&MZgOA37J-MpFY(tK8@`OlC{FxJZ1+DKH`2xm9q`?G(M8qzgJ<V!e8H&)#J3AgAO>&PV&z1paL6h2p%d6!xW~>2i$-Aw8O=D3@|agYFs_+NWwQ$zOgqq3ShX!2~KsGr@1mUxB%SD<BK|@&MCEOrpdmMtgGq*@U@7pR2IRDkGH$5NKxzgu>SQ9v;+jz!8f{<1DsGFS)g+KZC&rUZXFQ6X}I_y)Jw&e?so9e~6Xm*}ujDn1?h-%UJeL^xijNp4X2)M;#_Lc4`(kVf?r_3K9;5#5OCweA?IH+jommuJ7%C71@$iO!U+%G*B=@b;2i`&>KSv5wx2q7Iv>qq0qIa>oGe<&RAvW_ZPS=%~CYMQD(E+w8_9GRu;cOUF+;|-3~trl;@{2W0tw@PM10__r%Qf+e&j}VRkZgTY#Kz{L8IT$$pLpX@*NC&u<MJ6d3{bW7vzOyNPQEr@-b%*KEQ9RtPI=uoWyp$f^9%lzSq0Sz53}OQrJ+*cqfvU`cu<;qB1cR?GGgFaEbkWfgQabJbNj=aJFfs12z1_vn1`p)W!{2AUYg9A4gdJYX8Gi9Z|(aQ=%?x@u)3Pq;}=_HiZ@v@<1;B>g^)F$I7Cw%?P`;HA&?2EqF#6o!0`vU%Zz#(=F9!EOH&hjGgZIrAkot^|!sF+FB+1%@|fx%KD}9n5W0t6TO28})Y>Yjglmd-W4QialdDl5qj4h0j#}Hr@c4q-eHo_EwoqKrA4rr{I1?^%q{}ykQ5z11=mldA3;wLDqNl>yMOnQ_e5)H0)#-#tfS0NMrGgR#Bn7g9TQj7aNsC<rFgg<3lSKLLwMHXZ&MhScaX$7ecAhb&e`Kax(~gR=?+57_Mb9&rZGVWon^@Ri3ZlD-yQ3iTzS&rDc>G6SYz>Y{nt-epX#A9_TP-^QaVeJuvJsf0e;22c~Ae)9<yQa%bkFQ%9a2rsq`iVBncrRF+h11-y}ns1oPMLj3E6%5nYTi&SjQhvT2mGmz$WAQT6eTmK9GyZcwlE%g8mQzZP}VhgI%>isWx@@&iEo=$PBGg=pOm7TFBPjnRf^y6$tBR8O3&mIFj^J-cwfQ0-8L8}yVEg#^oJNIJ497fS21ky2mX+|i20dEv1Xc9mUY%KemqIz6SYwqzwY3>sF`7;1H{3HM)e?`(V*v<J4yUIv>VbuC8XHTq{78HDW^uwEM5L}v&n9rV&+FrI{Jy@HHM+L3_s{XPC)8%EM%KkrI`%>9G-)JN_h;gYq<rxV>)CWVO8#OjeN07L(XqF5rQ>{=7AM_=3`#U@Pr*i?IWr=e<b34jzNF|{f{sOYemhjEFGEL*=&TvR;o}o{iazdaPSb>{{>6D*;F|oxr3v;%F3g0~9`RCBGXN9vS*TIplipL92-s^E)3%pFsgrhV9P&7T|L0JW1ns%AYHm-l1&izCF*+UX2uTbGBZO}rW&4iyz`c}Q|-)F(iL6nCs2T37_#GFBst&LMcLc78Nm4kFglIo{)>tGEj7uE+<8Fgn0=2%4`0~sH@v{Y+%5~66kI|&kX@hy<1e}Dv%tY&T=2Iz@nu@M;yy>NZDwnGo>pZ!(YLO{v#&+1(V-hTwQUgc_KAh(%lU}Wb7`x;w~Es5jy`KtxSE^a66YbLD9K#d4s+uz^AYk&l=uHXwS#~3673ANBu);gIy^{=9Z)dp`PtL7ZEmc*~q+~Z`yJ;{(h8h5ZDM#yw;xqwPo$vKzsHC}<HUGKnihMfjL%NPHI{w+SgO*VjC*zVe;^p01GoKKW4pIGm)RJFZRr4w%z35S|aHYjzl+^c|G`~!&obMQVSNCq|EtV!g4DB&uLdjCPdKJXrlr8cMzyBSdoDTU%G$`@&Jv9e}^t6l5M@?S(B{K{2wX@?w(06%wrO>Cy{`7?T-xd+3PhD_}vdxVt+Pcn9k2jRK0;dF{JQjvbCy<NR-SdDn^;S;0j$bdoM`d|sa36|r+(x<9?#4Ym8Sx=p1RC?wQxK6B7RbQNOGedw|W6as8+D;$4jFhNKOs-mj@)^6SmQj^h;%dETR4&WmfKI8Jd3j7>@}N+Z3RMlI6V0W|Dlm3xQruBc!!t6Ys>4ltk~{TSla0Ah+Dk{G?jUX{ObgA4$PE!$`$i;vwlH?38?rvMR9!QQpnaw5eF*zPSd1>8WEDv#Hme#yR@i>@_qAY?nCs3_3{1a3N|CRWf|0aBAr$oOy3ub5b6F-~A@{=%YtoT2m5v-X##*h_&ZtY91X$Jp&#}NEYZ5Qia=p+6_X5@tHix;5;Mhy^6MJYiirVb81`0;2s-3!6bJc(|?3=sJ#IB#O>EKO(&2yrJ9jl@jTlMB9w@#~3R>Y(9z|&DOQ{a)=Tb}jWetwTvjM7adWsYLpcOO<)#lfa^Y;f)>A=m~l&qxez6s@eBY0S!t#XU$lqV*^CNG_`j0}`gK1LJqp?^<7Pe?GzUtrrtcoM$#$zUgYbu@1Rw&^hj_gaW3wMjI>ruJ77N019wj$Sp(d)*cPbZQ<IBTT3$YpDd9*0r9gaL=gjQ&fX)d7vfirBfUNw>2os9oMhBvYOdc>Hm?))Jw@D^Ktk>=0%BR3W$eG1>-WFwmaY$%%5q#GZt?{vvP2GnuzaF%9qZvD_3)<?@d}c(27j|Ordm^P{qu76c5MrvAMuRGh>S+fn6SGB#d9M0*TR9&#JmNzUQpy=-F`w#5|<S6?{Tda<=ND4@I#W(@C6ZMVdPqGV8LQ@8#wkU-mXSr*taL+no$)E!4>J2n4Fj$Jd+~CTh&v|=Kk<jNqRm?c5;ngO=^np7O<9Z8EQ9^*d>PuiEd`05nXIMkogdtit{bQh0rEzRWHRE!Yi$6GZf%P2VpBxyGB~(wU+3v@U?x$iCRn$(7q3(??9Y}E!<MaA(&s>V1TZYrBbk(<}=zfc;O~HgN^<{t`TgnEZ$Uz5c<{tK|3P;GbHm?T1LpL($Y3~)EcbBoD~%nRCNpnI>j_3KJQQ5$goPC;3qz_*fb#jov~(XuAi4>+V`Zs1eddWD*@ZuqtA+f4P0QS=iz!u`DupNa(ubfvB+L8p;Z`q5Q04kDy0PwIa!qFbd5NQL|*=tVXLHX-s>&&%^r5r!e<O1l1y&;{kYpNqB<w>|2&P;mZjKvYd}BYz9+MUM|t?VIWv}f^c91@*USK8dX(MLV2hbeVP5j&C1K$?&5QOg3W^KEuxsQ1v8}jyg$=v^=-0RxyOs*AG#CJ_IY-1HKb{0aa5~5gXkDeW5~Oh~eI>j;jGO;F=*+GO^{{2&(mi27R55tTgL7R-efdIX6w2r^Dw*SerVUF{(P7Pwp_H~%MGd>%i7dtHO)LZ2`yKt6u?*MQ%(NzbxHta@onAj6(#<Nhl+@ekNxM>5n+*G_$S4R4X`hhOSYN_~gL$4<V3x%`-W-lt-!kdy5Lk7HZ`p&uGd&C?EgAE{`BGCf33OWv(fDE}l-_$-O_f6e+TDhQLFeb!hd$0n@gBl`Wd#}~(R!DpeUX-+)gK<Z3;UOfPhTJ9Nq5hU#N!m`^^qV)yKdVP>F_Zwho0=Ud6RgoLNu*Hu!Oq8`;{7JLq0p!-WJSAxX_gX+iZK7pjOz+VGaaJdwc-M3E}{#JS#-OK?H>c<#t=dR9uRhqU*|R-dQHb)4G!^?=eAWHRQ-y_zsM>l#9{iwePM^M3t~%sq)}?QUNCp930BvPQnlPpl_Wer1^Sah`Zjk4qA(~loLOrS#g#ps}dS&>K?DLatQOzRpN%M`Kp>Li6>>Yq_W_V-T0h`;3Mpm9@b|5B+bJWUhqf@aQ^CeSPox2i+@mtb*1Gf5pvnRY$@igwF@RD;WPwJqf?3w7urWH0#Nug1B(qfz5rY6+6JM^pxzn>qp&Od<G=}vB&nmvz`&Q7MKGWeMZtEizZ5&F(AuSj>kmRRPX2lt$gI2l90%^terne-M#jRBCr$+T2-AsV3f@2*w?MQ$=;!2(rK|duHXk4RKpR>jbm-V)7e0Gzt9KN3UM|R^{=Q+nVpDN>_91Mu+*|{jttD*QO9^#H+fNAJ96Qc_PJO9%#?)f&jq86p#JeVQojyfNT}5&L>gQfL&p$osH$nC}jw<gpqI^J8KYmk(-o-2qdK<Sqz|<3ou>X6?9xwqjBW=ndhJ?O`opqgboL|mPvPzsw>QOUj#lm$tv-QmV<fu)xAGHwD!Ghb7AkytmJOxC&mK>Sas^Hf9waIg|ZxNw`bTUkN#5c?ZqyyggJ-{Q+DxVk{Mad>iwNSmvnI;@ksNn)l76s++{2{BQ|19~lNuQgXJn`a&4H_y~=W}+!kaaMtdz30-jd@2Hg-sNiZgdI?9DNTI4N}vZdWGU6w-$9IbsMoyd{<$NfQ*TmU+mumEBGW0$>SBaKpZ3Mbkk^kxT)FGnj_~gt0^HK&MqxEgV<73FQ&i7VvJ^UFDn+piq4ud==Dv`*9G)5CW-FK#gG{n*?<<5{1Wc)8S`P2dRqE)67U>b%Sx3%&av))S4(77z>c}jN8DZ#Xj79BGFH)h_T-a$6AD`SM@)CbcF>#}C_NYV)~y{VkO;;8*<^;cDK!0`FF<K4&Y7SigvaTu!X`x=PWgRi;*_({_UNmB-U}ltwe&2p;c9;mlVD>v|79_FXkd0&6#>!1UJyVc4F-`96fPCr9WS<Xtd&V&AA|EyT!6QM%{G@LY(Ozp>cqeO5ID9;4sbA&(%jHZK)9l{i;=+x2ZG@raRM8dwy>zuq4z?-dsJ!P9OXLh=tsaGh2nn;+4T7a#LD%|ze^W;o5~IpQc(Y>N6;5g<58Pm<9<fU^T7n08Xz~P_u{H-ifL%O_IcIT8+U%kWxSuA*ILU=w$6kyR|-<nJPc(<ipbgd;{JdMB6~or+Q&w6GE_{tDODExrXb!EV9<l|B1dBw%!!}PdN8~1B!6+H<7*gPo_ND@k}!+wu=}%de?)HwM433!J5MHGH6Qq)x7?AGfXZ}6k{rE=BaC-P1mA<9<JEn<bo=GMDt(zvX=V;LJk|f93F&w2!uHA^aZxLhHlr6N2hVDkx=@#Gea1bB_ok#I=)i6h^T*v>`W$kQ?tFBq%4++x%e&W2g*Y2rdFf(Poe5^5;6g9FcZzZB?Ea7ii=;}!x8N^yOM_<%+^if@!A}jkwIy=jO60mJpue7H(VKm4rIcDelyhNjPw)04k@wo|o&Zyv37q5I-|2c01*`s<+W@9O6ur~cygxR}@(@3}#0!6p=@3c}@*v$h47$#Yv_~xteOW?jQ;%c8{xit5l}G%E90$gx4BN(%$WJJ3k#gLmAzA55D{zb-NWHL7eiqgWYTU88e~@?Jc;h^rog#7CmHSRXo#M4<^+te&ncf?2Ag1uvlM-fWz@>YL_%bc0tTKrYKPW8}5Oa_#KQpPs^~X~f0!(zQHGT~eATapVHl#1<zP=eeugNyMvWPYetTh`gAc7>}Gb+&-mVg5m7ovrd6?#lZ?WS~mtdzfBx3&dlPy^%zOtXMqb_5QTc^v^aoCx^Uw(>@o-g|Tex-vpKpka~<1wY4J%hwl}y~j>et(8^{!8$aRQc1&hj@2ajQzmgEeFJGur%T<x!~p5pY3+ppskIQKCHC^KGaAsvrShd#t*;$h+o^ZPQNGe`Z}6~#x8-lzTw2$;?7(%7gC2@Y3AVXxs!@fy95GN~$DSsZ+xHgx(4x$6QBj!Nl<kC8omDSMs>Bo+%*>4wp+cu{M<4}1JGeI^^U;+7bUE!j=}rg$vO=OD?x@w~;g*ABj%ic$L*%4P6!gg`rNgDo6(Gk#-{0XxW+@PoG1W-Vb-u)u|6=IHqp=@{nz+K*GzK~#hGK{)vNfzK614cp)hs~Nk800O$jIHbJ7^=Sc27DAYenVAK~*1cB%+w6_NpezMu~N06E_L|C%1-X-RGKUMqMuIt|b14t@)ma1^<pTk;Mv4C)Qjy?eJhfLX2P;4&Ge}Sd;g$%_dAtY_2w6)=V{Hfwm_+Bq&(Y;`aMJ+Q@~6F956h^~TWza+R?~_5TWrKA+Q&G=S?Fpv4w>2QrXA+nhD-sTU-6njVS0C7GbN4Jal7x>zOIQaw&6P;)wt3?=~oL0m|xZ|~+u0kr5lpIPBYVN=%}XzM@*8esSuf5W{u*U}vU8+|Ha2ol5Mj~Y5R(|sUvEQbuQW3gk3e+Q#5slATon@ORM;e|N=*Tu&%k(sisi@%ZqLI|i-eL&x7Z5gsLB-|G5iETaG=)vuO!4hX6f^|Z0S9$Abyj_9x^k>7{Xtz63C7dp+c&r_q!}rE=mHYQBdRGqchq*VsQJ?JPD9sZ|Snpk?F86cYPme;u0OG|67VhS)*_P%aZML~rJ=}KVV2Fqt*OgynqLv4q{09HDm$PITPDIBUJ$SZHYNh8%7kHj+Wb>^+<GAPPo$Yo>-kVfV8h5sr%UF+|&vrq&Ze$;+yxE>TeZ4=U7fyU+Xjy!}*3%5D=e0y)!CBbC@}Jp6TCkFYXfh+l_wlu?*XpNg98!)gvzITo%wg5mFlchJnlm{X^ZE#2e4JgbJ>`=|uk!Ai<^_ddb*0C#9*pa8`skzbQAhLb)9h+`DvttQwrOIl+|l>nGR^5{oBtVer*&D-;9}k5u}<5R$IJYlJ|Jx;BIb@>oPy1LbLCemG|Y~>doc=9K6o(-MdR-=PXEilyt1tZNmnlHJ}gZP^molK(<g?wzbw-o5dZ}@-U{!l#(4mzO<0Q!1|IYf(ib!_jyv<DDE|d7w|M~!GBDUAN366TW-Y(vV1CWUx^kd5GlPdMRdq9GMuqVIwpNmJ0!6l`*Bv$ZeC*q&z3_LIcKGcicm!YgGhAEKH`@*@F#D=4I!3{j;yrm0XRHG}P8tYpP0+6hVBz1Le-!nJGYPpaSWg(XX&s)w1Ql7@sV2jrkh2c+G=vig@=`w#EE}%baUGAO#*Xibm?(`Lv5kV7M?-M*jdUm&+ieNF{qB_CAM32-I9AEf`xgoVwZLRv6Dvr37z>m2B20N%7@50(T+JVA&>}9l?lKsGdd3tq4MXNhtc?m2lcI<4!FEX4RpPU7HQBxA(_v<qowiK3r1H-K|F7AQI26Q1?9OtP&C9sanTvMSLmapA^B{{zV?&7JGPg`ksrw`PEvoDKpi*5&O(tD#y~dw}Vbk-TR#Ms8{taipU^9Wf;6G~_@3twZ(=F;Nb@@oPrHxw;eyyL6jMXM{UJv;Xi5mvc#*`-uA5t!61<iA(qs|CXJt$1y3`a5U1@8*6EC3)fC+*NIJsiu*dCJ;&52h}dz!t88=1OgwXd2xgu`d}Lz4c>jy^H9axhJ2Z3X6<_t{cL19&3e{02!nXHscmVvlRVk@2<5PEn}c)B@=AjUV9SgKU>IQ2FDauO<}jhhZ305{QLoe*9(OIGXgAmbKdF{K{SoQkgKWr&8deqC|Y3W(T^V%OX&v2YrH#AIYZz3ip*e<DUlkN$GsPTex3BQ>~~rU?kp(3F{<!2Iy5diPl!=l?&E3$qLHGYsrs_YCZ`YsAtV2*Btb0|zqi-FHj%zSU4v`3$HBZj+fD>TInSL_-<u{7dMT>j{&ag3*K}2egX^S)fX{?ug$_9I9uOR(il$<(^R&<w(p3eK*4AzF>nDy1+fb#=3<wM$-=)0yxzK_SlqWibaQH?$F4kw}`JKdoE!^|$G604tE$GBc2tHE)w?YL_v!C?AEW{#V{6?aa9}jYJy$&vvCDwuof@U>+;#a-;TA8*VNI|RR8$?+~BSCXl(o?BeBn&{<B^x~4QX?}C@KX>Vuu%-y;Cz4#Am-L9J`c1`G9(!l*xP5DjMV>%*2-Be0{u*xnO(wmk&A$(O>BJ=YWu;+aEJ8X-y<i%IYTYQNF!&nzH4khFm~<g8Gz`X3bxHJpr`C_^YATSTxj-kC-+KYzYz=h(^v7@D|9`Nk=+Ia4e+qH?vG_|Y%<f4w@-krO$JxQxmKaHr)UxXx|8{d85={mc#bapF`(jhE3KLj78jLVE@0%x|1mac=4t$8bDlja$%kj#-ugo+KK3t9+@BiLJHE1DCYRn7MZneJ>`Mg^Dt|NQ4BDOu7HH=W<>ejkS4MZe=S?yYgwA$6ueO2mf3cfUze;}HulX6!*#lI}m*FK~NYeVR#anKB&aOO6Oe>d-<S;o}=)F6r1~^gTnrzY$1xOTzS&aa=4wlq|VoV>{u&*XWwFo!`ZvThS?R6fLNMZk4YwJL4*)yyOusgB_kOXTQP>3$)z%4|`6t7Wh$H;%PzMw7Z4iXc6kcvR0-F72uvZ7H75sIKdgHv6Bd!Q~4h)q4I%#}ZLv=sL6f;n6eE40CM3QuEJVG8SgxstaBk;{;lG{Zo|MJwjPY=o2{3g$2~hOb*@A~YKamKi3b0yH!8!)#<#5TUPN?~IhG$w9hw+8}y$v(Hn9`#@#^W>SHFI{<!CDivWNLeIqRd!AJqv&uMv_3*iNdw`c{nd?Ar(tU!fK9xHOyK(o-cVubBKX=dwQ8^!Kyz)7ACq^4Oo}K98s<{QGfM(3az2#7i_>Ry0m_MK@X!Z{-zplrXC(ai(Tm76Dvq-}t&A0q0b>e|u77}uTh2`-f1b<oAT}Xy`eA}`-+{z!7@cAQ&$E&6_coHKzD9xO$rTV{Lj$#;MZbWW-vy>e#2c|>$7tg&JL3#o<Z}S(1r1D!mriH*ip>nzIUKAD@AS&`76W-Th{KEfXZulXbkm3AcZUqW>Bso}<Y%k}OD@g}cyY{kWDPA0mnE>J1OU=G8EMo`%MC1m%xLCr?nk|2W;^<y}${?5b$+xN|*gDOwZ$r-dl=7oUlm!wlWrQ$<P)9)uT{&WHixV5(C}uHr(8o&mDh`uqdMc9QH^f_J45|aYqE_g_1*W8CG^;RhSf>}S&hCTRu}(yUQ!ldHCnqI2o%C~uJg2oNz<tiHXVquj)XRVd#_9+Qd0yFJ;9&+?+*o)TUSL12GB0sn84onyybd4pyIOUX7o6<AN=sye43SlTfz5RCu%11}xZy<}6wt?OLDvzgdI>x~T_%D~E%(5g9<n}2_2p-O@YTJOj1M+4g=Yk+8f*M(N3t`;abS%mlWLFRj{+a2$96`9Y_R{#0Ct0UFdjXZddIve2V-O^o+L+Hb^%T?F;qM<amZxd7MV&Bt%CT!5`)=T;1RIRaE1T88(!&_Aq5=&%{)ghMIITCr3=hok;|mO??VrY%wx}zWkj}jduf`2$zl1o!00zsD49mlF;6CsZSNyOxuzG#F4LDwGlMB19srI^#wd^^0y9a9!{9+Ch30Fz38Vg|!uj<5y;`^`mKcLFVjz@Or8Jp7J7%AE{&{)Iz)#O-(XOJ{Eg31ca~p6LpOu<(!t<A8EWmhI!I%<Ug}^NamIUd(7>kD%FUcyfL>TeMaOr7#MoqoeH~e1SZ_Ve}x~!gQPdzf-*>x>YS^jP>9`xa)DKJhNfmv31D|Rn4PO8w@QevqqViA0BCWYP#tm8Cp?Cw$Wu<xoG!!qQz!nA(F^3YrV4$tx*MaGGbqNluKv<0AXoiygvsG8Iu?UYBd{}J(~-1^`M^mWZNw6yzjoDCk{U4_M!*Ag0L|B2^bngM8Nq3zsmWHuJeRpaygC4w{D5uX1F05mYC0g{8y=kfiQmm48TZCL|XBZiyHY9+@uJK~QVqf`tFdTnCAsbC7X_=O;K_JQi*$orXge^wh<8z4ysk>*l0c|bjdC3U9zn(&Z}^RrPhSbnCr^j81~r-Ydd@OX{YCZ6J+{tTIA>S-zx4j`T#OCmGim`^A7jic2xky#vVY!ZDDa7P1VK3o1sM-+lx*a+PD5Q6eI;?QVa{4tC}kS6>;K=GdnQO*M+9JpaPj!L4hYqsV{Z~o~EpP9Yn296iioIV9b{aQ#-Q^OT*(HH7Z{Z?TGvOChFEaNXE>sJUKK%~#Lu(9Zxv-i&08ZHWza$Ln><u==lD|l&lzdRP5vERBp%xVbA{|u-A3~q9t-8>-^7%%+Q7bR`}J6jcG6>Sy{_h^YC!)$vA<nI81llAlFq9?*U_noZca1}$YtJ7dx;)d_rq#!_hd}Yq(oIJ96MdZhm)M<M=fPT>4c~zb$c~NaubmoVq+}QHoMYHg+u#J94|6uK%irgoGMyXAqR+mtHEq;XEZ7SIz1fUo|u;J!Z-I+wG9s<r{MY08z0ggW6-GrR0Eoa+7yX~iPj<j;T9n!y)0gkI^m>hH-S1?D2YtGkg5jG1qM6GNp5KP;O>kC6!WG_7akY8%*hwLEOK2Ts_W4t;@`FDdt#qdcrOWh*EJ?D6qm|edoU?w#P$%bO*1_%RMli(G!qz1e7!}eB>fGu7Fu}PdBuB*QJg5i`Abqtm-FDTjzx3&#N6U>d&#|agWOrTg>?o@Cl95Mi6K)iM1AEzCK*zzmTRZvNlh@PnUC8(jGl4fp5B$y9j0AMiL-CRWsn#Mhn4K`WZ$=0(retVT!>fn$>x1R`}d<Td@-Mo>uIdbh_+htNka*QG@_M0CNF;I~AIUdm5>Kdf8-zoB|r&g2pbub)1U)mP(KweJXwsTI1sHB+CNvsAOQiHIu6kp0onV>!0M?lq2_YBQy;U3U}?@WQg*^$spFA0tQGmieC!eKT(3QHu(T01dqaGF<@+|AthWIq&iZpWfJ-zJT3bqs?pRwxcg`$ukyA1R;nsVoo0MFy7H(o7K$FOPf^$UR%n@=|+sKydxIdKzo)5c``9wP#Yrz?XQv8nd}_Z9rMfcL|<jPJ_MnYQf3qKBAj)VP3I?vpXk&Qt=+1rK=I$uZs~wbSyskycsU7m!sZ8Dslf)hn{sv5l<Tuvm8>2i((y;CMLK?jl^}Y*lB}sU>_p6h-*|%WsTt;V+P4rZz--qQ9M_B?`rA4TJ0}g4<x2nJ95xfD`bEoD>3OcK9YfQAnXvTV?!`~TxCWEE#CJ!gvWGRLoa9{UmgoZLauO7v-803)wtcenz6W|ND@_6i#ZU>)PZWISn=7&Qx`FvU~dIt)J#>uiUg3SlHS9E-cj%ZW{j4@qmVLi7_yB1>M(5_rDHr>(ZDlPhpaWmv-^!Rq9G2UT6?;X{fU*0q1I9X+;t0$of1uLBx0r^Hn)Ow1!aUj8X>VEa=Oas8OKxK>$3Ik<QGC+{=Gh>q-2+$lSNFKNQd?jE<&f#fs43h03Z5*G;u+s(sE2<L{p3!!IFwbL0_7x(pu=Ks{dy+jZK>7wNaizCkrNN2rvojB<z>bWJ*N(5Ti*$89b_qhVeF~4(i1F<|Y`xwH?jHG%>qz-Uwny<2SQ!M<s16n;FmzSyti5fM$|92d|{^tvtLQ9;C-D42^_`Dxe$Juom5GyhsdGRiAe;z(0atz2h<W&!Po4Tn$2l77BdWJ{o%+hl}u<Y3TqaxF$`4P#=8pB7L0Oxg)B=zyk@$yDP$?y^x@>i*x@am|C>*a*)tkSvU~xL+rQ&nz4^IWtOn+XOdkxj}loopmM-$uu!$Ag}U$@kcq2`z$`$FD1F>Q^;xllIJPiK8c*=|HptOaDUyqQxFlj<)*al?;}5+mwD56>3La#D^8YQZ4ZV!@UP2^#F*YF6>me3<QHF{gBml2(ASP*(QHV+uLTrZUs1ke^|GvS|2(!pwZKDqUJC50ag|U`gv+_!URLh~<bePNYUDyR5o;hi?G0LWT*La*dZzggh)z??+UT`yHYidoIu?@yBlmORoVHnGUvxJrI8W~2e7xgA2VL++g#0`yF^m1N*d!a3W`qB_Caj?XkW0A*c+>rZh%|t=B79svT<@DZ%Lj$@UKq2=~NTh;67gR)^5)^a>Dj}jPC_SJs7SyQy1o1$|f^Je8Zm7XeuDYl8N)_b~I_r?3<k<cEElYQ+{dt1Y-t@C?Ro4gcYZRkGwhEvzFZr-yk~9~c;B(j>5y}k0dH`z`9lNmEnS#~p$C;E82JZiJS2CR(w@OiN+$Oz-DfdCv{Os1b_%-x>@Zmyv{bfFvVio39dMc;y{XqqW?HkD@kDAc1XVsAw>kOSD4YOr>Ot2F0&3VFQ+=sEU=*FK!z|r+qa}HxF1(CJaY9A%7^?{w^koF{Cu=b%rnrqQ`OB2EFEEWy8)$pKTEP4xAg;TIbW!Wr(hHKsf$Fjzxt^a}QtyZW|NZ=N21F;JjksPL4gv+~wKfqsAbZDxC0h(05v}Iv}o(amO$W}a(LNu9~{1@yXX^}t-+7gw~RHZ~7*@j)Ftx;R4i_SuCnw^acL}-puamY+RjklI_)eh1m2+a`K#*4Rhhfdas*eXJ7sm)_8>Js8tB+yMjpiao(+r0Rj8WhK9^Ng`WB}%ps!1wFF;Mxic0m?+E@@{YFQMxGsg`m0cI5JyR>l6U+(mF8MSx9pH973EHF3rGZ(*9!ePRp=tWf(51RhwMRc7P%=a;4w-4y`%F-zlhV02sQHW>B5-sp@z7Rt!|c79qMJ*W%V*D0?fvo+wEFR9K(&l}D&i6tVpI&FDSx>S5!`vx9eynA=A^fJMc_!~uem_bkl9#zPhr4V#{j1G9MtBD5V736Ct$#8uI!D~!#zHSfTfLc!f_ZgMU$#^S_Wm(ph6*_w*bQo|sY&}$$1f%8nuk!?=MN+y|zR3UkEp+g972#W%(V4K>aG@c84G_#g6-CT*ERR*j*Pr>D4_1PlQsf|luxE`qqaIGON@8Ckl>YHfa@WS{%AFho8SvN=n#$B~kj!*J7S+aFw?+EmK$4!?oMMuoWV{4C?2<ptFT*3>$G+ZYvcEU6)hZj&OsuBK)V^+6Y^xLnr1yNPlMIFOWgjbbLPv`igAlbiHT4#!-PP*;7>Zli^C5)?z$ZLeRN?P+hi%#MA1bPu+FCX{7mWcv$K{KAS_)~#=p%lb$hpCp{ggJQaeR5(uGaTv?K~>e;kQRq5X5E@^XJK^`;?*($AF5159mTRyH_}p?n<t4S+G)wpx&TOnY#6VjFqUT45?LTO3a@|EFuq4YQ>+HLV#s~NQNzP?0Fuk_3g*hxuwCkog;F8+AA<hmOc9qQR1&!2kgFnaO7l_yph5w$=`L7YQB2c%?P@Z2$b&ZUjpc1$zb>ZboE~IVQ9xk&2SA93?x-q`tvQrv5@d4-Q$ezg(mtdo3Bv3+B4Uao4_gMDa*aAvJy)Y=Jp{>`=asUd!UCL^=>h=}SQbOMCO{d9-S@<DLm<xlI|Y(zs{zP%yIS8-`Cnj_U_YFX)4lUEV!HJWt&tPgo%WPWsj7=D1h{2!3jLogqq=93fHu2lpodaTt;%kku&;wf8Gz?)o06jVJ0@jKm0x7I%vwhpf^w8yit?{_A@K(9z~W8f%_J4KX@%REd@zz~8&Y)Ld?65)5FtG*Wxbjzpg8}mSr4Py=_0Q;&wL+jk5*Bj?Hb4oQw^S7PY|``*zi<yd}wK|r$VyG(-ZXu=^SL}xK)3!aXDkh*KRDWDy>8Q(LrSvMG8L;!lT00cml#I*O%9Bsh(~eA^~!0?OHUK?}4>QQxsF8=ArCkM%W9IRjKS&*+(~ZG{Kd_Ik3Yg8hUuYxNwE&c!y=)KoE>z$DTOjRui}~XxAayl*mw;CT%zUz`^8{7p?sR>LZpmYEApE83pg_z%;bQ$i~EAI-LOE?d8F{(bjFEV~sGc7?2hQ`GG{)NfOKzM!q^EXPHh`2Jlo%7C1o=Ej^_NQbJY&JawNamlZ2nUkfJcke*Aso7ik~EJfs{q?wJGmOuOV)EkIQ1{YLo+NC0r1uNm}aDZ6nR3{4P9j>{a;UJ5M5~DpozI=dmWkr$wOInl;dP1I#b3=*-dY)2jcOwTfYu%JdjoGK!m|a>?G|l~kWQ~N+W+{u4KEw-@W&z5Q)0sUM?9eYcoj@XcC-V2o0rk!Bra7=Q4b!g^$6LdPForz(0*R!d&l<q4-ww28;If|7>X{L0*1l}{?h4akSU}#Y>@Cctqw(2e{P35+I_jGnAbdT%8X)edBsK#?2*d!v)Vee$>L*Og_c{jyw4hWH6mXXZM%}=XS_@SV5h52qejF$n7gwNWEfhlH3KSm`;*P+Z%aG<x6B!r|gEfyPHA6zyxu1|#q3s`B+zpM~L$t(eows~#gYEBI1iK^uO!BKAQ%;VwH~6;=J_Wme4v|M<eKJRyPwK68pr~RcINcqM72wgJR3fsl{j@2%DHY*PTd}?`t9@jeuC%%Fy8-^J7CpM6f;zX@p8#JY!T>AtpLgi=Kt}Yf&={musQgFd*&A7NL+9ERyOEyWu&9?T98$QMEpJOP<P`zn5-ufqL08{zU_Qz$5j(b_RL33R*CH}b+MQc>7@7s29dLPd{gN(jUvCO2_e>j6Q6vNahjO+FpoRq|$azH<&3E3J5sc&!5`64kZ+ItEC`((r{EoslMBzWdp9H`x_!&jABr{rE*!2q99o|@qpuo1yuN`W4z6~cgA}zBN219F~95%3^0VsOOc{8t95ZVk@dhLaZj#G7GqI7~CHC{1alC1RxMO!keI^@~s0=YnlEV^=j6WW%IR<Q}mZ!@6ENg&grsDrkZgrU1PkH+OctJK>tCd8r9=$%`m@awK8rT&bSc^7Kn_?L^2yCwd~cQ^Lk(oh4fp{oZdqvt~y6)r=EGfsBIJPRksKO{)Oim*GT^Q!3@(gUi6K%Gc)9#X(6_s4F)6KExr1-KlPqm=VE25U-QXFZhkE`=slKJ7_(m@z4wE~P7mQ$qGu%TWE`EhMlEQxq6n`u)Ie`@YjJ(yJj`W2a)FUT$q;bsNB9Kx%_ptK04f`myg1H|0lpv^#!*wGzdp;fPetul=|+0tgevRD0c@LQ*ZoW7*`&@>0;F8dn^DehTZ<Hk4cD{-%a_PodK6rK=QR$Z1TAY9h@16<eLA*0iN%JN&RNM4HTmJ5rWubcAI83(>iY<LPRn-K7Q#R~-Xg2Ta&m#R637{j@>>%u5ueAz<P|8p*d6Ggqf;kY@06NT56dv3<MFJ;D#jb6Au;_(Cfd=pnl7%pvp{Y$0chkb*?BS{Cd<jiw>#(54p*f`N{6oGLF}Mf~EILbs$Y&}NfO1k(OTfFJCq0!cu5sb+3l!S#?ukeipHo*`cos>YwLSbu}0{2#67_waef4F_OlD583!v=|dC(y|&LeYJBoz#OJ!KikUt+Ya)0jk$#1Md`7`*$H;xwwynp<x$DuJ<Q$AR^@>9y^fS@;dzk|osh4GtT1YHOR{iYq!ex=^906(pUO9Z0Bn;IK$&y|u<DYj_Nc(qIrlQ%hpqzI6a6z`-)gaj-{Q%9=WW{wzh_D6FBxh^OsNfK=>kWKr}s5mzrM}@7hC|KVmtr3g{&@=b*U{QI=Ev;8!b?_lVgCTo_5j<(=!N0wFS2d*B_c*?CtVN$iAssP9*DmXzx>_V7`K?wa%2NX}gs-Dt}a#HmIEHFA{aBZO}CKnO+m*o-N6&RKqs;R=6<gqKQq0df<?m8@Jt0#O{>iiGJT0nP&E-Qh&4|vl|7mQu>h{nsyZH4B6{tIL3#I1s{haxKi^Y2upnOSx#9BNM;q_>v!j@K~9hptX@xwO9|Y+ddMVMV7}H)LRef(_xs2YWoW+H-cm{U*c_y?Rc;xJTDD4~Is2?AneSzwf9VPp-awPMK#Nwf94xRbDrCyuy##((pFxgc<PkP|I5)OvZ30pM{aKDdj!#n(x<WU<&R-!7PPEy(J!Og;RArk7&-PCXGHx*L#SP?ZF`rR5Ifi9+_Z#^;-h@ESC=2LvJCT9)NvzzFFk_~JEV_y%CtDg&W-3nFf=DWaY*g_ZSzd(gf$DXxOlH>?i+pF6!4vzA6a6tFUhoi|dOGgAL`N~_cTUs1h+aO~57_VW?sXo7(aUp<==U@@@N_Hmn*|?YS}!oIXKNUM4!(wiR6XKHm24^+*~Ys$);625duqdh{Db4?g7nx`3ZQ^Y=jZys?SoBKQjaZ3hwv33L2aX(0#yvUOfxE*%3EXv#OyUKtmDEV^YvIZyK(L72<~Lo!D)lJFrpNL`9Qf2ERjR+fOZA#Ik4na2x)AA-J;_=ky(_|tS>TnCzt(LEG*(0!|wW13~oT-_S}yWlKYVjIl0#vmr{w>u=_!aWius9WzO>RuvW^x0Y@@iK<21Fjl@)iSjVTn1*BOOsbN$ioY2yT`B^|9-fnkpygu7N5R(}CjlUKd@oJJ+V`Vc}C;>>%&bFHRZ@_=u_ZprJb~V2UGM<WhBUswqR`1#Bb|kjlwx=9!o4_yR8esn+*e}Oe^u#PW8!KQS$5C5~mUd<Cfyxi=#?H6$D7M{F;!zqm+0CUW(xQMVvu{r6_G9<DXxIeWf;2!OJMDF=Rtt2FSh@Yr_;RXBm1-rNTyO6e75*vA1=KZ!2;7wIWL6HO>+95(aFeub${BO%f$0JFlU(1vG0~{y{0aMO&BHF@%Nt|1B#j*dgY0|me>8+AaKnAb!}BDTSFnE;9f`70B6Jqq&SL^NNejM!h(lPL;;t%lXcnJy+gRPRs;>i<<jW#c#O$qzENh<|DJp6p#ney-GT?b}v^eN=beLHo)JvH*cUU%|1m#Gtq$q`y4WrBz3VAE5bO_-3of2VDj%p<ZJJDLvoyFd9OQ{R{Q?%%G`yaiZaE|D}&PnkR#Jtb|3YoxrK@6fz2?!{gAr{_Hi6$sbu)JEP>DCyXLs1CKIHDjMcZb_~t@J7_u`*u+l?HJmM`ENny8g9ivPbtt?trkTp3fMVyg~?o0wePha?6{-7`Ana<efGLuvR?8Kld;CrTs<!8lS^`2WFT+ye&aPR36D(f>%}6(H=vnu?8Tnjw^j#%ot@Uh*d@B<HRvpB+xkqv@#1v3Kt}sR{cX)<FSV#6KHTwO@xfTsbX6SgN%YpQ|*fL;NfffL@%o+xikP-kidpjnUTJf7;P~%hFBr4xpaD<-==!PLEfD3YPY?JvMdV{;$`M-HL{FB(y5M6ToED*uApO@P8eb>LXe2;l4qx$0R_FC_o`(ghGbp$Qb`*JUW`E!!w*~mm!3m!fUFc`D`R!;7egtZ)k&U>EBb;{CVQoikx@a?te~Q7Ps)BA?tsN|BPGQ6oWCCYLCd40k2D8mQ)S%rXY(xY0ToDv*bTEeL)*Oap5C&2Tk0haGjiiFiPI>~<PQ8B_|!|QQ&UT|D9JihAOg2yM`7sM-vl@0`eB>v2hrFU_(chE1zbhL;`o*0gPwu2Ez@Zq$za0Na~qWTvRd#x7&VPX;tWt@US+<MYEqx%Psp;1-t`BjpVSVa8!|Zx9FCuND3N3sHVPR%gWx!_z>7pNVXs5yvt^EU>#QgYci|Mklr3IM=pI^Ayht%GvDk58Y+y7ZQC333BdeS{eahmGwQ}t7RcYQQULL$f+dj^9rqX0(Id0N(31j#zc)fz{_+qd>x|=MFvXtg4wI5jkXH{NW(hTZyDAS*n7ghZNO!E~me~*np?OWiB$>QIqY`u53&h5w=<gRHv0_=!Nv0_J0*|(CArQp-DtLx(Xix?AgYXRybb^F6=;>rXuTGoO)cAek-sXre;Xz><(hy_<yi%zeU-B3}ez*4x!FWpGHeDA~_>a~|N?F>Jr+dW*5ZN`f_^suKSW%xqbaTs-a70bRHE@n_#YyR{+m2#jYjyYuOTw14TH-PBnggt|ttpVNR;y68zagEMk16&Xb!JC4Qzy%!wBX?$$%w+E4qk;sH`zpmfgsAcG{)qw2Bj`U&M6<C)bZ4s=b(el7k>l2>)%uk^AhN;Q-XX>_lJoF3rP$g-p?goklBu{>3aT#ESRfQ43KyPpw5&hQ6@_--*u!{`%zKSw8vrb&h_PF(u!}E#*5x5!yRq?JnY*3_YExwIj4;0s@Tp85{sC;RgFuenLpiO^c|;?4HXgX!NQ~=$jiOC9$W+fM0^`;PhaH7*q|^JX=?K=>@?C|#Q7&RwfD8GVgh$84=WpBZR?&lk#90&K3yn*E9U$_W{U^XD*CP<&*lm#8?B<Z(pbw4iPfl5qiC*S4ITdEgutN+8MC(=)@W?6&=n<4|fwR#QG>3YKZu_^s*4QI<22OT9RAzat-Xm=S`}b*fcc^i^%Y=Rv7+8s+;c)B^3*lQz58uC{pdN`Utw*kt<LI%5oyd78Tfb`dJpto)aU<<E;61AYvGyzvS%3|c_*H&zKJW0A8linUy-r>7Ty<Kxh@ydyDBZpy8!-l5alM#w^_LL1n7;*?cC0{fv?V6{HTXlcuNSu4zVC?6Jc;-O@>RLsvaC<C@(Q~AgV_~nB$)uil<GJ-fOSiX4^drqGL@mJ4SU#(UR`*D53JEXNsU0RrXxD@@7Y$c?>e}?2>amA$;dCRHtp#Fn576A2^$u|5(`3-mtFH9E=_Wg<=|1_1~8z5s!v%b5m0E<sWWO(qWf`XGr19_Mlbscol3l%=c37)kg+wizEkCf@|~Ya2!HedC?e0x;I0Z!)pE#|U}NiwJrmVCua|ta<HOT?0@EGzs3FyFKIK<hHp8{%)(6HxSdVNHkfYM(FkwEuYE~Kr)k&YEiXdy<#Nfb)a|SqZ_qt9LSana15y8(b2TA)Rr`kyN&FJCkZIl3FK&xkyAEA1Y@_|pztgHN)fdQD}UYFR*WmVQ@&{R0)E+lM+P0faa26mm_JKEmd81A2XAflA3C#UAScH2lP6MiKomf$((nzOTDj{bQ@f-My%W!MuzbKI{3c&KBXT}~%XKTnf0FjODd;2GzEjGzV;>mwrNgaSM!EhF{;fl=lN=@AB_{P+FLPa9AEe5TwGz2m0h7Gz=FsrmI_AovUlBwRT#Z}%q0(Zi%PiaT(?l&~gG5&=fHq9FzX*1`Cj01D(dq8YDn0Whnw5@Pi1EGFQ5*4|dZt&_RN;uput{g&H7FEge;S^7W3t^CzbHzGmCB-Ip<YlT<$QU?|w+e3~7jk+?M=axWog$vs+;Sy;Z!bZi{#Q(0ic7sdE%Mp;I`T!7Q-+f_+FT6Ng2kB|JqtrC=9{B{@#<fuhDsrae(O`o2;J9H+{dO~bQb64t4Ut^%u=pdu7^xmtTB55~8JH=1G(#SGF?SQm@u2^lZhi{dz@l?18H4~bi<}A&LlLGA7LZ5ubaAl1wakW5gC0Cxs}xge&DXa#gj^Yod32*FJQ!yPgxpfi?yLeAO%y}_O9<7PeG_s{d6m#jz*wvm=$<Ot(x^L~dJ>1o?2fMbw;)Q;^D@RpSuy!b(ACKPAu;xp4#_HStBXA%zvs@lx=~Cv6L)P8D~DTVs|}NpS&5oik2uYk*9*X=SR@VpIxkmj8=Mg8@@~JUF<u+Ws?_5tAHA$y!4=0-p2t7T0(?n+vO-4H_$eNVuAkzzb*8z1rfN*53D#JbqK@MXxG^+rn>6ta8kHJUht?R`%#s9UQH-&Ob$sm(yuwd;Xbm1U?CIT_6u1lyRoa^Lj?xLLbO5g%-1iXb(4v}iZ)|7Q<n~4bf#+9Tlg6=WS(f9=*WG5yV<iUQ-58MJAO_k3SuJE-$dxm0NJ7kGlCUS(cRSZ|g;!A?n`@-i)a4@^iJmQl?v!#A!}CFYOrK$7tDTTYxW5+-p|8j(mam2W4{cK2{L7tFB!kOA5c1MK@eAusW>GiONCM$aOYwXvE2{N!>S`-y=2^aTc-qRukv~TH7BLCq)${DgND6~cjtOlEdL@MuO?)edR9o3E9TC>3I_)#v$<E&@u?n@SP?Y}l(-%M$ze>~}ym?y|Z3_=pZ9o9&Q`K-VwXPZK;>XBb0jM6x!v>}=$;N&lu0@2T_kx`8-dw-}u`v}Ns+tE{@m#ARE_l}KGF9ZzKNhj&(?Xwhmck<c0_?_mS|^WFs@>F2HY-d(lQvKS%X!=gs<1bGljN0K-|WUwD-YnAa5Uzcn_L0i_JD?;!8(MR^Ds_1ew1H-RjpYX=<J0|lAg)YN*fz%C40PVYC^sC^qge`Rp2>8n*!Sktgsx-f5H{o8;X}~pn@dCj@Lxa(k9&7lu`-fde`fGZ>zD(eh#KUb|{^!8`tAX39OkUB#`G;O<Ok7Dd>a-bF7CzQC8|clAvf!5rodY>|#s=*Nf$fjCm>!BuEoUa6VK%WfC0(xW$Yj5rJ?nHl`tXJA3v#rDy3ks<0mtc}&SoP+JI~k>-Ee?PiB%SN`{R{V80xr56w`5`4Hypp@uJq5wKbLl)-kWAJj`J~#VtrY@1$oBdVT%FcLzLI}v=v7>iGQCUXT&@BVb&|p1InL0m=ZCn`9b`~<>&m*R5nGY^#!@4(Q;icq7TjZ)ah?lgP*ro`$S0?>^AVhtH!^yCY^s7xPYoL38nk%(X`~hMr<5DkVs^`mAZ>C<E<Nx+D<-#J_P!UV%xR=UDKdi~WuxmX%O+vxf^c$pmkQdNN$mkfEonEC}7$fpDBe@R})A((?Z08fb`Cu?zfdk>jk?M#5a68WtA}6q@9CaKjgQ2Rz3GSAT^C$$4J<9PqLT~Z@yDAcV!}<J&uJkq_E2KjFoK@n9w)I(bm2w1CVLsjq&;z-#lLN{$;SIZqu8O$z?QqZ9Q`+}A%Cfjy#&j4FA;Bvxuz08fR(#NA;!&@Op<rmasVA-mUhj}wYZooxn;51XqB*n#bj9f#?2hNqd@vN8!-$-Q^7#=^qLe048W|HPXFeuJ&}M`S<>RZNBo2@MEbQ$>SO26T0_+msiUT87q(eTviTlI;)YL%}daeG%-CzKeZN{E}|5Tlb5#2)i;Q|axaUt+~MVD_9`@J{VF(x$ZiywMswRQj>NZ~`?f^Js;$Q;K8J3Uc_sNpg0!{W`<dGI)}vbO(^`>DJ_<~MV?z^E9U_-Z>>bAjfn#{j6ygols3l5{G*^qLKu92VMK_;KS@I&v0x4s?%L4!H!)SpU}P<cYHH(5}$osff)v2eiUKQE#7y^Tf3}u`yxHgQ@lHaI=A`on!A$F~rk9Q%}X5a+3*vBqvkiVVQV+C<3|d)h?;V|7&a>6__W0E<?euEmXqrSqt<vZwtu`Wgo4z-P*R^S45_X-(Hbu?8v&Je5dDypTud&gop!<$q&!ig{;-le!3$0t5^iRg+}ssu+FoX6Dp;=dwqEizfpV^pWLPaNKE`?n>jQqW{YA%7m++Fd2Syy1~f!`+?982xxmP?oTYnc@W(`#%ZArkIk^WSgw~Ve6XJLMYHpg9s4-s4PN?ZR$|-RrQHAas{lii<lijkK|7|j4D`oqMA!P-D6eV-mN|`S6ii0eZ{zaZ`cYi{r@X!AS&Kh6}dWp=}4>5%*2gp++%>1lQUKd!Ro0FE*zWpb4IOn~4Hn%+wUzt8B^$&^vm`VMVf1Uu`Q&ipLv75bt!M96OhNKYfRt^`76TH!TxJmTa*bUR`I>@w?I<y{frvtnE$`<on|5kYwf2Brj)imi5=<K1+!E-U{XJC#}4D4n50p0w;ZkOFqm<-cDHvB}-)4KpJP6!croEC4f5U<Gq6H;B;ur3>!qpRthSYldz`Qklt3lI@u2Kxv0rH9(CA{u8~_Af$u<xp))fBL84OgZZ#W6-W)^05#~5Tr`bT$c+1b9_APQC<g+M~lr`-zhYL?=^-a$T`SYk=r-3Ghv28U@dq`Y5l@+TGVhTjR(ClsoP-%a8nlY?F-L9i25)d<|6*tScKuIEES1AxlBbskT4!v>~-Y+2feCZ#xduL?@oMBCKO(l-(pqeV#D_;T5Wvb4-@i%|29|6HHXVQG=vo-lpl1e%E!S{f(BokR&)RY`7WV8TOZ~D8k0pR$zAe@fG4kzi5*{L5SBV-v6fJN!^|G&{>SZluX1YE3v9FvlgjhmS8*kUG5yRQuz53OUr_`ZMZ=w?ExYjdC=&cVzN+b`8RmUATRsM(Zgyox{aGUf?i|Se<HlaAin|XdW3)IhIXA9jvYl~V7U`KHzbISxky!2R?QHMj${#ndV-v)36;L6d>KSMqh3=ECopr&@O1uUXR^=^1H{19aGMR}eGE_7u^bmILs%CUesh;pxQ^aI(1HppTlzn9@8H0UH;wJ28g0s=?2Vx!Pa6BHmx*@^cws*WDcgKK!6pq|{grHAj|8-Zoy{_rM%O{m7O|4KXZ?Pb&T4z%!twQ4ECxDU>UnmOm*N+Vz*wqN<LTlpH1i%`a=?fw}Msn(dEG0@fV&=FG^BX0wu=YOe3coh9vpvlBM2q1LPM(DzeRFZ-pr<ZRv;)9*_qx9bOKdxQZgvK^+=HX01NB!H`BW#Lh2l4~UIp>~=oH0rR8^TW$hc4usaG;#N%$7d#ehL`<|g*}Y8B{r_Km1#Y4ogZQJA*Je7zXww6V5ej@DMrZln#zPk@7rv|DAETVhIo96V^Lb@mb!nh?@}Ie8*n%_NzoRZ>o}b*-akM<WC^<6MsYmbKU0D&8o5swN&w4u1z>lBZ_CFfWO2hDrY4=IRyzVAum3y!QE^5m|N30yJjwsK(J<{WdpgbGZ{~l!NTDcjI7E09OZ6l9t;NoqPW?R@+Nr;D?0W=MQvkuw7R8YxsXLXirxks8!5kBM&qfIj%nu0;pU5n$$R40C;J>SX>H}<HtLk@T53c{Co(xz?I%2Nd(Zv5e_6e1qMuJ4dLt@%u%7F!GP}ZsO6t-HS#BReo|lhqpi=qLZ`RQikvqrMrtb7tut;)A~R0M`$&Nf+Y<3?%>MaKt()=;iq~jq|AlR|=ygW#!NmYO#PWln)Jf)nBnK4icTg33W-zY2e(OT`#k9H(;F7q=WzLwRRo+cSInc*WlueSVWKXpfO>~uF{gdM7h!<zvR*E0Kmm+~cVyd&9i`sidwLdc0#zl@v4jw&5N!eTPC`--}u}#u=%RiN|>c`+kIaUuE6qTWm(brn>O{gL1K+V6A=Y&r1CQ6d0<&RL43hoXg2DmL4X)@j(LpXUB>wzq=o&{TH^F){lrD7S#HtIM)>HXYW=xayR_2Ho*hqw}euo%mU&`yo$)10mWLhPyMVsHX7q6T{JG-PwA<PBj^6;u{-*zvOt9Jk^(tDg0_{3(gG6#(t;xdnAd09H6I)}5rlaEz_O&aM>)WgSRR21)1VBWm$nYkLQK|Co_7kil5QE4M0}XreJa<){Wr3%_bltV0QVpS3o>ibZtLJIYFaYkp|94z@?pM@xh)*{^2!;mEPQk{Wt+dkY%Q+X^A|OJK=js6-k9N>?K{A*d2PsW!f-v8Pmrv^O-<4EJbir|@ifx?C7iqXS$tM7kd0yu|OfEUxD^hR*w_quUOcGj{}|Z_9`!>3CC*ss|}alkcQ2-7<#l?e6`J@DsSXcje{rg8Zh*z0A6F#rDBP7TrWqo`wED7vKoeu;CuH2Uf2nw;Q66i0B-8=3g$F5^*Zyv;3)qpHU86k)Tem%Xn4rYh!@Z1()(#JVeXBm}yoWp?QoWXtvQ6eTA<7)_teu4(q0zPjpCfx?n4=8r4w!I_v*%UGQ6t>+Qq$j6BoRo-y=}5~|dvFqH<*sh{y^)@TqQ9&ajGTTb44kWZ9w$(0H>B|ZKMAr*%!91sHI<f8*h2{|oKewmYOoB#Qb>jelupn6AYnPlth9fN*p)-<!WEG~FdP>|mQdy?$kA%bc%qya|O5y{q%m74sBPurl8k3efIJ%}d7T0);1oC)|`7$@iI1Z5cfn6D#iqQ%G7mQpHA+(*>Pimr{QFKZd`G;gvp(dLVj)<jLF7#rk6hV?&-r>Q=<_foT#5QuS@aqjaqQjC-Qx}e?wHu_=xSL~1v;yNM%atuZ{6k$(J<X1ZP052bHux8^#D0Nl$t$8mzQHwq0mts?iSx(Ofl$C~*pZgtxHZbBj>FB2j_IZF>G{yA^3}$tNmWlK4Zy&#7h-o+ZZ^@Cvf#@CnY4rW_7GqTjA<ZcusRhGA?jg*y@Kd#pmZDG0#t_80I`{_Km+5og@7(2+1sol}h2-t{$42)Aqhc8~nYlq->Kr~-NW)_0HuN4O*tzy&XkUx6L424S@^EhgsUDEr;Z6CmC_b@u9q>Z3T+!IV>ws2_eG4F=hyf!1VQ;3&hfY@Q_`#~AlPuU8`=Y)6Ds$GTl<2Hy1vdgCx{CMI>ap_g3{+u?i~CV#I%dS8IMhDNSq;LCe94AV80R^l4E<_Buhw*URx&|7)Egd93|A~c{Fn<w3Dv=NQ8j!a?H{g&Tp`B9eiSr9G4ax@&_ol0pd9sezT5f?0kd0NKwUdthPn$=tB!7Zx)Xr&T^AxnzU2otswZ;%ORq8~sR(==;W-`o^1q?MKK6lakDp8x1*NZhYl;7kuaHwwkBgWpKOPu*7@?R5EPId)S!0cnXob+;a@Cn&(<qqWBO9ETL00y?e|5`iaV*?;9R@UMsEtTmLI;$fQAzT4asoS6v!4&d(Z&5V)g-70q>kSJSrr#t=YpXajg{2IJ@|XeIe!4418-M3quiR-$R<c4wUWVL2Q!pA#|BW&39)dCKS0yH6Wcb8U>a-KE?^t=P3>Y^x9@UKX*@r^)pdWjq##hwlE65(HyKVFnR=o1@dEJ9WUW2|(kflqVn#$w{x??GChAZS@oRbKucm$~QorskhRbt+@LKCefzmD<KmdGo_LZh*wG8?HBIy#4oIa<?+ReO}Kl+&_>H-?LZK!w=w3?L1e+B4G1@S~Wr0r^zAmB$sncEv}fQ9#vq+#hgAx<dpp(7OqW55vVFODXeNcJd*DOgfU9tmc{C><Y0?a84~bF~Vr+p+DiqPI=EF%zzfeNq93V!atftf`ps5r_@=Iz-Sz-RHy5B0@9~Qy|X#{~Z|kxIw9bG5+W2+^JViPhJ2%q~|G%!1Mj=m>2nVgEfZ^-mVqTVaGM{G~Ng>g<Lkv_{M=QumMF0FskW@;Frl(MrdA`C%es*B&ipKVx#^OPE^RD|L#~q<LD0_ML2>&8Ulm`RRGOC535O}M6HWoue#7Mk20{^2cE2GqX%m`)mUU9n(b5LbfFe8Oi8U&LL?wumo@!u5MX-r&!u3A*b?j^mq==8ff)%<K1iVkKOi|h$j$&qZq-*T^wykwsBc6-ppX&#Yp;{`k3q~TaPf$9dqxYM3u701tnU<QDbO_cQl&(sIxc4U?QhD2n!!X<w8m95!kGF+4@B(+aZckebZIDcWgNpvZaoT)&`IZJl^+Cjs?$b>v!=zl*5cb_N~E+AoT@kS<mc%Z6qS}b3y+l-0*shNRM4?FZGn=<bC0sY8!|-%zVPb$+a{=B5(qf!{>hTo0$+gWpb5%WNmN?;4QerEy~~mFDt*J1>uuQT9EULn`;m4Pq6k{n<};GSF{a2XkI!JmD%AK9*P$5YhFH_9A+$$3t>?T?J9UmVy4(v{*MKXgyiJYOXgSSb8XjIHN*_sq!nUIKF2Tz?DK&<qdB~Gqac5+s_(&`}I7PV2@#LqFSRdD5j~|gT<39f^CrMQGqFTy-wD(mF?x|ECDeLQ7|IH<i`R`EllZif*qiiEO64HptAj2yhBw}Qw1ga&}M+4H9njmu2I{8)NHOrRn5ZdxoSQQh!cN$^DO2*gaUgECx1POf4)yYmzvcqMdigI#Kx=o6%#V%0{m#GTV!S<%X_x^D-ZJ4jL7M{T{iJiA#{%cBe2~v>|1CH9QV5p+$Veg3So<|rZccs}*l>lCl=f@pC=O3VLjPL^GXq$?)sY{X;rI-r$+X-%l`3U)?=mR9oOTQHh@<~88*fRGmL(5;aio>$QD72h=RlRm`TKtktRQOuhA^x1}jxZ&8tk?{d80)`o^sbdK#UAE`NYV-a7Ob3OCOuaZpFjy@5ZNTmUOUE=ZDJP8WO26Ax=&#o<m8GQN^J>n(8spo+5J`_X1<u}IkBJWD#~SsNONb1<LD6>?Bc{L?fJZn{sH20xA6lEPG%}E@q`x_=T(f>_j76sg*@flEEm;TG9(2oyb;sf*O2{!=aa|D_C+tTVZYD`m0$*@f)wa8Q2#l^lM;`u2&JRPJO7U%NgZiepye1nTBG?Pdl)v45kN2D$v;huhH#_(Whfu9{)-pN*9;$(aP3Oa3e;{~%;E2sN);?-A&V_v+#d$D{s{LXrTFxZ@rP)AmnqW2&()v`^c!<ihCa`EiuG^Qyn?b9^D`KlV??<v5B6sne_`X!X5`qW<R}?~ZhnEkM&P|jjF>potgVq~Lr|+vt<E=cBC!+X&+R8(j=<*d@(WdVf*nG$LRo(gSAicw#F?u|$mr2GS2CFcf^lT^v3~nwVa@OoT@u_D`Dqe?!s~Wotu#IihUPA1Qveb_(fRC=(q|R>GCz=P%bLM%=h-p#9cs|L+RLdZs@7Mp2jV`>>ato#J)IsBGK>wq17A-(>1wG1Zn$<s-&n2=SR9E}4`=xH!2zrwym$y=Xg=*wqC#x%;-77?U$mp#GpThSi>|OcFVnurIttmJ7}zdG4&b|n@1o8_Hg|;Z3G^aaYLsp>)L_^NI2ZIiRy&m-*0xwIfuJR83Fj!QLCN4sZKey-G6uAXv+wBxy7bG8N6dD=KFeVD{EL@AKalckV8d?c$<g1U$kLWjDv5<64SEE8*W@lrgz28>Lm?Y8SJ##;sXZqj1k$sn<vLzx|D3>C#Nlfy&=QpWmvp0aXdDIiy~frg8UX^nUPub{AVZP2xu<#3ZCCWkPqx}cVj7+N|5j$B{6uL=43RFabAggFXK!SvewL}C;Ke>XXc1@^kr}N4b=9u(K*LKo<0Fth)<<c-|A6yAas+do9<Eo@rPJ<MnEi2oJ*+}|S@Xm8gDym(ML$^!GW(?Ut~y-t|M!Nq-L_Olof9>5VX1ZM3(j03oD&KY;UA3`5*5-?V8u)8Tx0DJ3OdX364<-1gYDbgYu6Cp@iajZa`<FL&zO>7iP2ggY+{&vKhAD)xcfMQ1PKCPEJT@K{mgNMv(eu@aISF%t+*b=Tm-L;dITh+_gmYbmqLt3UY|DB(e2|dx|1O-O2G2(KfY0fn<rERB`D4l?n2%Kyk|YbiCj;iAQB}|QGR`%AKv`wH3Nh%3jf=X^1fRV{$nY*SPoBM5ox`s;XfT)>}l%B|Ls^T1FT^N#=vnQ{gL2!m6T<e<Hyi6kPUWt(osstW=0+Uq73r=Y#j$zIF{v@sKRO-g!`*CxSLk=$WN9K1G=!_4rNNEKd51VV-7sqnYZ_&SAH`lv%dC_r0aQdK0s>{e$`?zd<PnSwaaYHA_<17jZWj~yfA#a6jvfd;7K!m!@&X^7H`(OuC%R9;zeN>6JLvAtCTe~TgW8Y`sM<hBvYF%SGM1+TQ<#kZw17#%*Mp-ACO%iqbN3lp(8AI8>CoJ|D#p}0T%^gwd_%|{2212g+bOf(^9qTkkz}67vKDh*ctMTPrm%tHr9RsC+uoM&s(-reXMl21Ch^VR->&hwM}sh3!D~g5>yQd;UDsav<!flN^q9L9!O8t!^|*I(Dh1x^;gsZ=4dx40J|^}3;=Wn&>r<rCx8>-4v>(4hjF~cML6XFZ-!S*#)uwr4zy9_UUIq9^bv^(uM(BWWr!xr99LvymIpEwm0t2eVMF1Cwuy_fZ5pnj&`Ryee~<FQJx_HC0EbC~VgKU@;38l$$;TC^k0c~B8J-HIH>j4h$*w;8tb$?J-G4V{XtJ&_y0@+r78gHT*h{=}m?mWKfD|qh8UCJkAb}qEr#xb2%4|0_w<E-Zc{_lg>bCIc9)XbE&h<DcEsEFi#&=;5sK6|xL{N?3x31AQp(6MRokLaG$bxyKe^mvd%V&KZh#rYxg~!>n$YbK(4e^y8V$%(#>L3xe1?UPRH2cQxvO~C()a89jo*vRK-z)c3LfXB~D2)r~Kn4HT7BwFoP68o#!UI1e22Z9%_W`QpOG2;K%y}Zl=Q7h{W>zVsmCWEbETNq&uAyyafsB!^q5&6L;>{9$kjHHIaWr61zO91qUKLa^^F>Itr+*$S-#5(ybFmb)!EfVB?3n%VmGErC6M0v?F74}3EXZRK<FNkEN{O+NTQHk~#Z7}T3Vw+z`?f*I4lyy(`2?BZxkF8$@e8})R63o1Iu!jgo0=T4DvgY0ieKK!?X5AkI*3OEU5Vo&U&Op(3r8)V89aBhJ$C}9^U#P)JFKWjannWS{TF`(oXlcRG&_qX0x$FCH!ee#q2RN-k$E@=fJY}*9YJ@NC@qRP)w$SdaUV$c<Aiw1Wu@xP<TgZ8Y)0pSk5Kr1rIHV4&Y3__H>Csu+)U@~DDvg`BbcK*=C=sW2vW&;UqPIX_JALELR>A;@TnZdR@S+BPa%~zLwk?e%T!txzf?cWs>2y+!+CTDD^c5Xuv<3b<SwWu-Gplknv`#a3Bj2d-c7IVub`j@gs;40Z0%MRW*vn=JhT?B7jp?MZHG1>3^?>z+y8@h16K80DuH|QP7#jNT+VEuy8Pl}Xe?KDw=-5$+_0R3ntpWLXMJ1uFTI&p&3&-VfLu?^`(0wL4Y(14m%DJqw-J#U=R1i50<WONco9-4hY}NkyK3h}$lA@GtsG*$!NfiNjERp>ggQFD7epr~tF<p`BAepDat+BbEt@4X%7pHho}EX8;$e`Zr6N~hU=j4KGR?YN?Z0{vfxZo=%J<Y0FI-fAWuAado1|_j6uDeEGy?)C6@Et`F{)s3wE|Y`#-SWPIvMRP=MRoa;hoB4Qnp_+2y&`_Eu2_9`h}JU4MXx%YMa*wi`A)Dnv%G2^TMTC*>5TV;=1Its7y!c!%kM#J{ySuUoPBfH-16yp8X;djipZiG6--x^H<$fH}1@wZjhYqxj^US2B}ha7Ii?IABY9ev$&e%yD9g?S&FL?<z9zXL&3Hd(bHsTHX{!;%H);4Ax~!En$k!5&XQIdI1b@@QCs5Nivo&A^uxt#f@y6OnII}iQVT<x&Rfo41AEBy68q!L{Q9JbhD@_cg={_4?ijctkYhxFChJga7L#)z8zBSEfK?MOMO#WSzJ|%N@ZTChhw<bvd(zWjBlJCysRHFPJMuiU?+TUsQ!BiWh{^l^C_j4!ij?u_zG0^7TnQ+=hA?)E{wYyUC@s7FMQzVTENrZ>z@u8evk%U?SlM(Yj7>v{#@U$8K2pl;ZZ~=*yBbMy?}A;0(fff_E=FPQpMO*R72ggDL<vZf54JIa4{7E@R6Emj!wv91#G%{buEq-1!DBXYM^rK}fUmYyR7k41?}I_iE7j>kIC1E!Ip@&Wo&TLOui~OwZ-bslIG&mfO}g}TJI<T;<G;;iA8Nn5j+#!(r9hi+GRwcHw3c5b<vWu*sTDjsNKw)2aZP&yK#>YXx2#VE+Nq@M0tm^n)#xnSrs4?wycd<-8Kp1dOzk%+G}Ri~WaYx4M5-)rpy=rx2R<5$;e1BdA$o!JAV*A;T^7Zxu5RFMBPzbZt_3h7-pLsVwwaB<H3ID`5rxFAV|=3CH_kqf%l{dvP27!!h^Ov-ViL>6*jqe^At-RW18t#nT^?#b>UThPU6^R1=TNjk{*sK-r(vFri@Zbvr4VNC2&`MVA+PaTY<#Pvb%}$Y4DvO75#ExrC=<=48&cr$wFbF5kE6nRzSZcZS2t<e_|)r+#ruuBmS>93Su)gVtcs=4r<1dfszA`6GOHhGvkAaadBsmLdXM!}tcC}MhIo(I?hW-}rbR;v+954Qoa{#GRFI=LBYd1O4(9YEZGb#10+c6@MfpN(Ja$YMiref+3Y)d4AXvU4*OD4|3PBPq^m@NM!-#0Jk07tOyn!vhAKX*QSTNroma!?1`Ui30c7KMDC3@s;#y)i~VL+7n(6TqtKY>6!)|Ac(scko1NEhH^9ae8cW~%XU<a9K2GG2K+X$>Z4DmK;vtV(xEti^(m^k{Rs5nv><=TX})vpt=^WeDYL3Jzm^EJ4+z{hqVcNj{Kq;{V2;_{<+B3Nd-JO<TqT>tSe#vB_EusvR-pw*J_~!}3;gPe#ftjrlr$i)aOU@=3u$WXiP6l%KA(z5iutZ#CDfZ`N5!@>!c1W4n^@>CF)nkLGDJ_AhaZpSCl;FZ(w19qqDy^<z&<(f{<){aJ?;@Tw%<k}ncn2&evSwYf`?O|~JSv*cX4S39bSW&uJCY4HtxN;NBi49M~)Qr2p6I<Ks%>^Pl5k>sJ<K8Z8n`9cMg96+9x+1Va;8Kn$d30&Ghc`;bGK)5#ElWNXo3vIkZZ9WsYyR!j27JTONE?ax>2BUc!VB2F;kv8}tlm%<2*+tuw+%lazE@DVDB=lhkU3v^8L<<goWWfZRe%h$9^QGulPG(<cM*Y6iTkuS|Ow8+nUAG@!QAs=guFR1#&2e@?#V*Kb7RT9<@O_c1WZ^Q{TngiurWDp*<Z-|PM5Oo3<f=flOGL9VjDlJgk`5#0A8;qJMtA;{MTM{QF%IoCgd<0~)KI1LV-ctWUQS6P;J`qYuGR*I(xG&zT~)Wx9+kavNaN@cDT@=7n&XnXI^Q;6D}}1I-Rr(%_COWKn{t0M5nGc-NoE$Zq{iW>f3?VezLt!D&k1}(mVWXzqSDpQN+i?Tn5%c~FrboB;t{D0e)aAAv~3?t+mJU>vgNboJ&JCZ{kTfHvm-wuCBvCM!&D1mtnHpa#PO4Dfsj6SMx><%5m)*_;sB0?G#uij=G5G{ki9gmb$z-oxiV?2^pHrd=ommODMdNa`tKoY5lGO*m9Z<<{5h`eYMZI8F(V!yhUUbP8mD;!!ly27)h-;U#clC08PNMxz5dtsSQPzbw0><qS$gjiXrC_J+Z1yfkgqfXU!Y)8>%g|bv9m(`D)dgf@1W-q3EnVqY7q!LPQ>agjfjyp1aT0lqFN8w5KfIgpH5!;(Zyo!LRM~KHZCGb4V0nSFB<cdvj&P`d@y3l(Sm^>F6JuUh(CzfB^wCw8aA*`-7pD&aJ$1SpR`!4oYF`t61n_<LjVx=z&-J@Hq$usW@Pu@GQg_?`db89edH39yU6P(d#;@~r?4q;go&Wlw6jE}4&9kf1Av7_%0HI2V+fevfGMFYf&O0FK--b%F&-1CFa=niv|B5Nl2p?OSgAr%2Bz0s-5k3>%($p`)5SuqZyi|d)Ds2Mww&?Un_cT>4+KT&vAeyW@MbH9k)foW_)O|$f|f2T2G7lI--Zcl4pFY|y@$H~&>*j8g`CldStP8-jJDFGvi{2~TQQLJt_~3laVz*m_^e(b^u{eTj7j(g+x$%i9pv}sR+GqpJxFFAQu2>RA@8Q+zdJ;9cu*W>)(#sef@eydJYI7_@#j#)Z=VqMSzp7D+n${AwBuy9@kj}I+W0MNs4dIAn&>A4Qq=9K)y`f|?QEI};xzTWnC4G3!7m$Y-R*~On(+7jhCWt9>-AiXH4%URCqWP0a(f4a`*=aH5a0K0QbF96^CWMUJMe~q|0+e>BbTK+NwaM(CcVOy77ZCCBdsVS%4A1TiTJk-{EbZ8X}3z-xVe^Jxur}O9GgXApdgR@5J`YJ>kv;&jfV21(dTXGV0Xxl{mly6E3l>xRY@Z&Fbc1vtK>oH1Lc}P67zYDN}X|cnB-lWJr&7=Kj$V#5d9Rj{=i}|a9J<Wxk0+bvkol<(?dfP5Fw{_G9V}co5@n;2+IPBRsCWb7uLuJO#%QP&@=JR=Bh2M*CLz3)($a}S-*mY62LOa<%wjgK*<sgyW!z!fEA2tFI|Id5HA$7kKqW+RwKWZrgn$vmz9t6(rf-GlA6P-iTvQmtTW+P%EZmxvWMULpsW5gOkArI>?l$QB-b1$5?GoP38d<wR-v)t2UdwBDVAs_(;n%0&T$hm13;Z7I!jk?VIkc%Okh1RlmA+jZh@(9X-d%NVoRtuSL(6P^SQ(VBCb2i-Qb9xH9zzO7)Bta>yn^R7ztVhLZgK;_~#L7rZaK-#bA61R4hbHGc3u@_2+(+xr}*y04ez>v>Ch0s%h1YulC`+bbPj+2w>}g?X1_Z(OcF}JSw#XMHO#WbF}kR?MA>4w!r@<l2<L`Q<8~5F}GF>Zu<YRaHn>FMTb?SzCiEkAM2K-oKY~t0so8d%m<Mb!_Rj2{ZSiaUQjR&@n{VW!RiOZZuCV>!qV7Ch`Q8LqiCj|WK#6cZ5uWTTER~)*3%qFnA_=yykkSU$OkcJc7a}pzQ|(U15szXjMfZv>)v4H-wxh1QNe4Nv4oaHqNo@hi3B$N&kR)?Ngb<}0BTtYrfi26isVJ%1zpC-(s5P(R2PAW)}uU~Zv<%8AuA9E*$V&&xsa<LdVTT=KkIv!oPy1L2-w+e);TYe`Tqt%W@)YR^d8h;r>S+-Sm^SY5{f3!%@hJE<QLkAIRZ-Is(|F;T`kO?Q96zyYLOoNK*n-*?V@JT=q$<_wmTEEP3qpX*b9sF_%;D7KVe&td-c@?7|I`*D|yGx)<Ww1k3)oeK`Kg%fJh7JNIN|Om>~1tKaKnuod*n5*2nLZWRi2Vk+RpN{(y<pT*Uo?FP-$u$0!T4fTq8nzq`1LhUIiI_O8ZrRk}pNTYN<7V+eBOhzCs7y`#-!{QU4w$8?qP5{}cTG0o~Mq_`{9*9;@G&@%@;8BVmcU7=0b1@T^T<i6xXJx&bP)KdV`vKP>kvEK8sT_XONLZ^PqIAU12LV@pRhjFQ;>k%2C1HG{{U1e3rwubgCe!jOPv>A49V(Na~dRzsaSQI~_<dK$ud{}3lI#>&Rs=sXI2qY}Sn0x1HX>vopv@&;@Q(=sYNaXC=9Kw{}iOk<#RtNj_f}4bMZO~+}m3{0I-{ly!BD>m@mM5{EI_sQ6*_Ud^HYoU1R)+{&9LlEO>FqqYQJ_+Ol9NPx?1GuLD@?j;h$V?jfUh|di-oH<T+Wvp&1kLRb<O{UA!qa?ZnEaXsx1ZcCW{|M+~lOw4ncGf)+Fe-^G6Uw*D&UYb!%%vG*bHr34#tp&eR%ZXbT~Z=<V%}6})qidMbT>iLsS#o-WEjs!9tJJ|oktD%AYN=M&&3$ZlzUnZ)fw6}1$#oO*c6CFWtKHI;nmvKfuMMxC-9S!p^I2NYphgCBqqM;{{&ig;dly1<=>F6|h{-Sa$hK;!Q%RTU(#;%UhD?##|Fl)8JD`Lsf5oJPNsVM(=Gk?`jK^>7KqOEp_;@F8S1j&L&k+M>-3ZL6)&3N-EPC~)mcHPYaqBX>#CU7RsdHY9DvFrzJNS{{&6I8v%OP3Ecjb3l3ku$*`{Pq=EX8Wm9$7_AzZ33A8*{^ds(i68Ej;sN4IE%cvHRx=pYIPgpu57G_zvqH#9X6XWSFM=)RVRA1a%;z%%)h4$|HyR=#0XdSJ0}MfXmms<tsf*%lni!SkS(wz7e95kM-G$k*R3mf}L#4=JS%=_&rK}v%wJ_-_<6+Wb!^1YnSt(gK+@^1hv<0D;L=F+tCE9<xjS;7%xnCVi<)*$(!1T1&15|?R@6WM~g)pDNZ4*tu1HQ}fRyMTqg5FQy=(50XC5n@k2I-StEh_Yui~jgiYXpKyn5+Gj8T~yzr}+av!Z@NGKfV1J7}YV6|3dVEFOn;;@K=p|X*+8~($MzmY)D^uGCB1t>ni&7biWNL7jkOfU_nJ39a|uH(fn$_^D5AwqZXB|$dsb+8)6q7#I#7DPK&Ns(py!A&I98@&;2r;&>-EDwM)7JGsD<*5eL%efYlSIo7*MwFm!}>S1{NnyI=l8XPd<kD~7-YWG*O^f+uvtDV8FMRc|nPE_j@+d1Nh?u5@)hDIOJZ#;Nc)G>ot)J;ABGE7wF3nd*BfWu!T?3eF5qZl_EwFV^rtc}IoGWGG+uyK=<E-^RTc)}+(8;9qK>R`$zuX-EZ2a!j|)$tX8yW1(5K)|*rUnj)+SDtbhK7fHf|W;wp)yRI=ret!J_C>JYnaH)Ppkl(Nl9N?)~hQ0m3%Z)V>I2Kqq`hKqV3oP|;{chmEcSzqA7!TvR$-joZ*aG^Ztpvc%^D%6U<3w`Dc#G)C23xN2cfG?YO3Lobo9h)XH`|r{GLkm~(%cCliy*<xl`HX!l_&r#Y6;RSrm|s5ws*Q?!JVyW-^z85$vG@_UAjQq>4RnJl-Tu?K-gR&q&UdlU%t=aS{aSiROe2;GGlb0?0o?$X=D>T0F~1L{QvHM9480H%28rxfS&eADE>RrrYoWhi(W#y2;p&M75cB-gB~fROi8BFZHgRIMBDZM53gS#Lje#0DFN#!xRm@|)<q(ft`8`-4;K_fWolVSBl*8XN;*?rQ>m9JD`X{As+lz395tFsQ)`imT;`Nzo4qSEfzeuYFfQs`JhV*2dZDQ4Wr{>4)k(FrO9jM8MWT|;#h|1li)4|gi$rQ9Yjn~A`g~SEpbUFyG$1N44H%4K_VUb9%a2+M<%7g)u`r6dFbbQKgBDQmY4bBxm+DZlV^S41MKGr&Rb9}unrW?7RkN<2%`$<|-^u28QR$?z=>866hb(L9@SfM_Mw*92ZfGuUgIjkJetzEFOi^=!z;sG!?qgIeOT(zMv#L}}yQ&K`rmE)l^fW7}%LAg^$}dx<RO9h@DwdU%9Vt|^R;a0gn4zpDEj(B$uE|2Rm8s44(UR88l73i7nxYdlVJuUYVIVAG{6GQo`M&0a(M}D7nHa_33GMqJL-<~l&^JncPRbZxKIbG$eF^v9rF-$e-A8ZP9Xlg!W5-jsa^1aG=<$88iyE7^<uZJCj-ifpM{-OsKsmr+fZzZJkW0HuX9*wt-eu?Zx9^>UaMvaOFVyHfM&7uwxw~D;`2PE%uk(6F+(|;<@IdH9KuK}nNs0d6&CI^hqm++1$`~CtyE}Ks`o38%eA2~!P@PNXo|NvrmX5Xmb@X@eW5?I6M{ks<YNiY1nO4iL7=6C!r?5LFKImXR+@gb@WsTcq8Wnl-zj?5&R1?*vm4bEmfX8W4WHebDiGhhTHIWHIw{`!+{w9Z$f1znw`!<;c!qd`Ed1O%<SlV4%*DH;#kmVR!zt>4)E!6-R5DHC-n(8m^BS65NLhfdf^Eg+RP3cPX0hDuAimsC?$BGs&FcXt5G4Tv*5*~Dvs$8{$(m{!E<;UHc#*uE<nNguo=tq3AS0t)kYaoi3(gx}h3ux4=S@m=>$yim*++|LWDy1<{YAhKR@&eMw7&rvOXs{0kU^5DUO>CML8q0_}D&rvUCs#Hzg*q+*uMKBjC=jYD3o8LsUgpb{i9~Kf=$Od(9DhIQ&gHVZ-*tYu3MD&7ra+;S;KK(jgXE4M-$EDV!+ze6-FrjncH@)J{acq#5<L%r2?s^N2Ih}$7dCuQMwiO$?UFaPM=t5{yzJuZj}D(yhwHq*r9Y3qPC~d3#>d`n;d|#f$-4#(IwO<->f}L6Ne08>oChCfUTUU%{SEy){)^u7on1zKZx>;N`lMuMhsoU-UqhDeIp?^!TR<xJJvW5?;`7%UFpd3Qe@ljvC431T|3dzD*^VD#k)=0(w`7OV+aLZq=kTP<=l{Lj&F|i?<;5E^zsv585lY$2lG(kZbKtWKipc^5*U7vLG?@~J>YOYAMZpM43e|#=(V9!<gg8fD>f){e?Et3<v<MuM)!m!cTqaxw6!yn?bkk<z-ufMlx9<7>WKN9}>$JJMH?2L)X5#DoI3A`5{omuHC<2sD&40VnmKd3fhYsCK#E1e19H5{$@H|j30#gB|!bR!6dixcM9fCobRVzVYQ6cA0NVn=RgGFA~%^@}SZQF9{#e%dsMIjXhkbSH)*{7kI5da_&5G12O02mw(h-3m`G#ZVA9N^Oj+b%AFWQgc8h(d8E3c#<}LsJ%MtQF&CUOIFKal*ih=~mXRbm9@al920zg%3p<eJ!^Op-$*#o#eS(y7F-)&UGFEpSOBes}m*$4aw{$S>*!m*I}LQl4(Z<<;g;M+0gFY5R<ODp0|}l0cgVN$8V=>6sn29L|ono4n~}XzX^DKw6bEO;6}7a#fCEgsTdpDg5iDK2&$tPF9-8siuLe%3;vNVf5UD1jB)cs0NqGV-Qu>X1h#apktQ|sy@kv>Ise$INc}-qouweq)~p*;AvuWf$ReMzv?x^d<(qPfe8?>egg_?<YYxf*RhhVp<CR@2bSgKMzJN&;7P2Og@W)xoKKIv>H{KME58p8=Mb60j832%ld!t-o7=k0@0jP@>(oqbWn-){Bsmfgc$xO#C+a#=mkGD=QLf4Xv@hFo~2Ax=$Q8AF|abOUoco2#-MxYo@QWkYa4q$0}Qy+wb#tXgZn1SgeQb>OL!-|i-%Q?%Bm3VCHlLl-ybZ%VBVN@4<EDvlHi?e8@7u}q*c3ek|6UE0!4pbt2yYezw&xapdF(cp13(vl0^HJuvqPX6qnY7;U0>i|mG7@>iU&gX@;x#{mpIb@@%-cgk+XE2K791#+)J<CvWd@YJPmC6m!6y3cO|*ZD1w#@MMZ8q53b4bFDmfO9E~1-=)9km|pVjx{G1Q*de54XWKxIL@yw}?R?fIAF5~)xrEAR6UHq;U0{n_iyzRpfD2GZH`@$%9j#q9?@rP?sz)yLA$7-9PGdA;%R+E$0ksK)O{mn9_AHjUo5J`0$fT_>6~wRCln5ks5dhON3W-(}z|j&_J@Zdg{<wlq>(BLP4lzKyj>vv(F0E;=*KY=qL>hu;W&2Co!Za-=U`?Q-DcCy)q<P8x?$TT}8C%qgCK1#8;#?9rK-{+CMl(O9%V!&z>+3N~feh6?%I@=Z?Fvjl3Rz~XTrw)fFsKDO>WK+uWP3p^69-2Hr;U_(-AH=GiqZm|Uln`dzgj|Re`FS0;Vf2*fL)LMzDNg3@^@j)6mTE}@0P6fW(AdbtBdUhX-kxXZbtQU{_4-rjv_|H8UxOnUcwP6SCpp5j5*dDDBG5<q(qY<?#q^gyFCEHMHaM3M!bY60}6w0eI>i>Ac>(Jq_S~x@c$Cw<$1~3tm32M{}&;3Dfmxft#xb~~B!aT_fL-Um@V6*k8&ffm1X{GFv>YYHq_Vp5)0cP3BeSdsqgJ4+z!!W_8)S{FN^C8-zRH-<Sl1+Foj)3c4RdElA0jumbFxm{=jV7RIuP_p<L*Vz~=5v)WZ{eo6I+~nE;RG(LECggHm<Z6_Cn~@fTiHcd5Dv&N+O;^(gL*vfq*{-C4u6q%i)+L>GksfNbmQ8_brVK8wQI2Rv@ir6#=qev%l(;q67%*}2vwz3m)5&I<3Ct73iJSj(p)`VGU$>MTAoF4mJ<xfHwxpcl;IGl^@iLDFy!sXjTp-xAgGo$6Op0CM`u&<RfP}?kVFY{Fd>VN!WHx-L+KMvd{YrZ3`5rj9>Z&tjYz1<ctS-DAD@6YR%j2t)5cFSFy~<flA7Sxi3mm3A<|>_p+5G&;GMOI?oN?*zz>yS@WM`WEx|k)04B+}1ICxhOqb^E)ECwI!NiHuWXCq;*n*%<-Ds0_V{A#*{b9tNviL6kJrI2wntFp}$|MjpiNG>Y0NT@Mf#_@za>qfFxL@EN<ey49VkLi^@J}DGe)nnwTy5q}rW9`^uFk{>4Z*hgk(m+qlm|r9J2k_J%IA0!>By)n?5*S&dC)$?2$*?@jl$1Y?J;!Q`cpTD<4=FG%^hy#S5h&hXE#b2#9owk<kIfF+QM>K_wmaSK+~~^(u~-E7wcBf!-Pwv(`FET42S?LQ3SJ*83s^+0;3Q?q}1unr1k`MAPxtu;2O>+%51qhAIC?Yu3|TeSOYM@rB-!nYWRw)vb36>vrIt%#U7`YU_6U3_>(ZSwg^8C-^@<t00n1Gv#(dqs30N`KXbYh35lvv8CEJB;61cu={3<dl;E>tV+^5xbCr7mWl~Mz%`-dbAj5GVV`qS*yn5WKa1#P=gEZtSsJ@g|c&*xf%(`MqbEBDeoFyVur6Piot9-Y7LZ>nDNN7P$3MQs2kOu4u(8@CV@^{ZR9au7M6`Hu*-3Pjs#6FlM;S9vlRCKL63!#Et26mu@@mYvUeT}xl&;>++Xq|(z1-d?6%;B6xzNSE2k9<v=@H!Mr=eu9e<)`XKah6dfx486~$>$hu320xQaA=Rs_Jj+;H@Jn?f5)!rW@xJds@@g3I);Tw!w#{>4^HvP*gaWA1e7|hUM*X!T8HLU9c;bh65VL=EwA?HMxUc?$~-UQj#{Y|a9~oL(lT@asJ2$?^YmC2I(eWoHCj})bbt9~-{1f~%N_gs&+FT+7P}H~jS$4q)F8*6e+xSFejtJDH1>md>u?PY)c)`o+rt9Qw;}8`krjmFCC1pL2EKswx&)V(r`dDhPD!J~w8=g<lW`y?Ti~BuAYbY2?g}1=$;C+4tkMI6HKYKkA!4Y1xG;JU#`Kl3u}rcJ=;@Cda<)Y(*Cy7eNWxoQ(Z;28X<rUj_>;IdKv_wtIkhw0ODhrs5DP6CUb+DKQa2jJE-vQ=riaiKSgiydE{`7t`O_<3kfnn13y&rl_opfJy73y4tpAH@z|YfS!pCuJTC~~W5!fc9u-|`uCa7km9St`a!1ua4p!p(`JO!4;$d7Q2;wROqv(>;*HUh>_AS{4}V9C0Bz`be?J&?EO`_SGSbvaN99sgtR9?*a9AdV`T4In>#N#is~Hfa(qzhv7h<dz@iMM~~vQ95SYt8{=Ra`Qemr&i;%;Uv2n!GOE$CaE9uTqtMxM+hsm3dFLGeM<Dl*~8sOA?<aI@+j5^IeKCx4-}^hXu?EFWeq5M-(d@`x$5s&D<VaD&>c|`Y+>~5{zEU^u#H4gY#^XJ7KOxFvd^KBT!~IpbGaD;#YpSd;kvaF7pYiovEz|BG<=@@Ifa37Ba%9;AnbBvy7apv^=7{-@Ftw!e}cD!wC;omT(hr{dV?o{dMh;QY4C$K_8D#%KXCYz7Vt7iPESqcR5eiWjUl*jtY5KuZ$ktQ65}6KXihEvdKE|1Y=jUNK#0h5@UW3A{l`dSRXvChOosyMw|`umWb%bCLsfQ$Udz8Bp|<1BkwvoSv+Ly2P2rG)-D6f!vY=BLGH{h44_I;!GybS3($eJvgeP~w6S_jG9nxZMTasnpm7DKTx)oYP8~yA;S;4&=NccmI3D)=6;qte!L5t|U*Sidn7J|XJ<D2}Lt}%RUMB9QkG;0E$cZ1m`c4QWXg7>TjQAWCaO-F1e?$;K$CRr6hSgD%(DbDjk8dJrkDXpZcxi$Y#W~J?Sr`nB_pk3lGJq}aa7GPp1r`H3>6&;B{+NxwCUy5j+GiSVs^C~BTJ|?E0hFdGu-zmH;HTwuMl+|fRn`&-kAHpkMB@Bi3p8E6;W>P(qHq8Q#EMtFWD+DMXxPw@PhFX=rAih|lR#9Xt5)A<m`$?c2g=sRGw_B490K|RadQ^G+{NS2s*yWL+xT4oYT;F}|j*hkb@;KtExQo0`k*oKC6Y_Dt5desO@K)Vlz11$0@d>If*cD|=ceFU&>PwX`*d6~3u0~(sDz5(FD#Ef1(*BpzyqB1JO{3|R2<ZSGOCYcpr`c5jKVb5JGZ+VTjKWpW#}HSs<-1Md;^L~QlJ9k)oQr?eQ@<ACEZ5v|XqxgI%ylP!X})34`IK_gf6nHXJS5c%XrgAiCyJUWCHhof9C=2_5G23`BptdL(vsYLf)&ZNWij!`9CI)rRN&?cn}9)+ZSgMD2&q9LyrH98=ajw1^+K{oG2_d%wwJD?(pn@hAdn$m@&nGBWT1e+$J$;?1;(17%#a9|iD;IY4)z7wW}WO38(-8$?OyXIX(7O|YT@TvdgfB{Ds-__KfG0t`?LaK#y3kSG{lrcqzJ)AQbl;MZ)x8QpOEMyIS_IFs#13%|5|E8AG^qT{lU2UZ&UxE*aHQ(G*CLh$}g^nQqD<gDUgtqanw%ao^Lx;^tr;g-SBB@iZRtkSZN0{sCntMB`O4AvW^xA#3!ZGCiR6bu<J75T+9)!{+0HS6+5%VJ-2A_tsq>WqiS$TW%%KAdgJtXm%cafzReoUX8^s6tsjcBJZa>N<;cejC}Cosqg^B}3)3Ub5=89}qx24^A*5Kyr~gCpViLoQh2>#7ixF}DN5^@FwUBRZJr7WNg8?p7#%jWgK?=F;>49Xxw6a}7HH;<z-d*Vy5tQjti_re8vxy&f!8D+RT;xB<p?^x0M(wDa_VvVn2T9@QD#^B4SY>moe8@@UY5g^xG#u|~9L0P4R^GvJd+##d7KiV=6W^P5zdW-yc)e2sW#S39ozN3!Db-BG>^#u_FI>Sk!Y2c_hw&<VlUmcqT76`qh$q*^)?qXlP6#WBWk_#=iGt`v8wd%SEFqSApnxn07kJrap;uPvc_AbVcTE~$vsW1yfV(b^ASw~D;~e)FC{RTw#V(H@ltS!vek-t7uwCuc;8k1{eh|`}w2}^=t)ax23j<j!x|&;G!cE%;76d99lX-a+$|9G~i;Z}?t`R;{ylQ^|#Ad;;X}kH#DU0PJpmF6bvma9skVpj0j@iOdP+a=b2|q5Ar`Deg)?8~W&bHg#Z$1!{QCho8Z#Mdy^knU$vrO#3S1_y(;CR8tsvLyYkPqOndlglSn&9h0JfUO$#p3oKLO|7moQ)f;k41a2^Sg(^qzIVn7qzi=Ej-kG<zWIis0Wo9w3E*=3*wKMPXN&NfsPXanix^=Om=_L18FC;pgYk1@XVCWwYn50>Gvm=CC*`%a-HLpS2X`rD2>25Bo-%nSNQOvk-jmLc2x$IJ!y-ot~hV?D7f7*CNkliNLmrV3kX|xs-N3ynpSJJphEz7uOQbWMF)S-%=|X1fq3hEuad35$ztk4q2G?I-8+uCfe)&13$|<Ifl`4OTz&rK*zfEd8(u?iu~9B%JT`;ICMmTm40<&4*ZIA)1W~TmVKr!yh3)OC98YmY=d<V)Rhb<#)$&obM0HEhoU|sL2Pmt>4dBjDEu2lv5T4gOVy84|@cHoRHH7`pZ`E>Bchc>RUg`fJ6JH%@a~jEG#kVf0qa(sl+~3AEa*#^j@2>v8I<K#08AB(ED1L~O*K1g!%0r4m5Nx~ruUV`9S&i^d>K)5RHG>Y^fGjB!Wu6v<*@`KWTx-UVUX6v8M4eXY6uH(h@y6E&5EeVWiSh%=>owR}rH*x`oqShg9Aa?XINA9au|~0z>Ixk`?a>x2su%!KOubhZ0k~)a1$cBl(WI0eGsu&9{Pn-6eFnM3oc=YQQiYm~EZLHd3#lf;o^EcrTOw3J%M11>WugEJS~5HTZ@}Qf$UwQ3vRe|Dw<!sH6u6hfz9m_Icuhytam*<}+HkoTkQ2zU8sjjlr3!V^qnM;87}xu3*D_I?Q5I~2;7Lw9xJE{e)Z$YsiMf_?R?gI8v~^vcA+Y~c0a%LtWDy%8u_tCMXKlUd=BKd{mwFhT0`=5Cye&fFI>b@q;fU*rPigE+JG;6{<!Mcs>7VEJA3OlndL6p#x}{O67tzW-CM;A$C(8IL;XQydD_VwKG+FqzxHy2^@j5a6mCO_D%fY7O1VSLlgY2H{i05e1Z=>@N(#|-$O!jos<_2$Y0?)diwoMU3A9pyD{ewICMbAH0TGOWDLm|REwP&y+hdUOu<+1gzuXNN|H#<~9hL^d)&dh#FMM>mYRUt=Feg8*?`Ge?)Jc3`*Efsxe=YHPsk{CpOgGN50G2i%3n5th6@4a?9SKBWp$YmgauQXVE$o6oR@vL}B<4vx=^jXG$<N=-`xGz)K)iHGj(VgEla#)n^S$y9{)bx*y=UY}#*{h5TL-RZW!?A7A-wFg6kdEy5fCVZ-NwTvvR6)AJCn~>ngXB-0RyyI;2g?g?2A(>{Oo5!6)frHs#hJy2;(Y&Lo4n>uM1etWC=IKCaPf;`GE;JUHXRCjkoVfqtBSU<z+``)(2?nNqj-v_Zxsx<$j+&X;;Cja4o3;e1YfGIsDe}re4!vD#^HufJ15a9l-jMMw_Z~igCeVN`)HWn5E6*Vwuho8>i)yz2=&p2kQdtEx{uQRzVWQ!tcMTKoX75QM_%)o1OAiqY3X%mU(o3hzqrkFP3^^>=B_Jo+b}~8F};De;esZ4CZ4ZVBWCg=kfO^emM5gIGA7}hrhNlQqg96FVM7+CS~3VL&hWXY0Z>s?Jc=yc{_D3^VUP0=L$B)jzT^+?JC$@EwK@WTko29x<ht7|f}Bbj^=Kt^HF`{)q7B4N+8;tt=A{z|IOYuqCP{QJv%XHm13ApR>1N98h!a5<6;e`^sgC36W)?gkUW7hkTyjR8WkNUfq)EYMV{LgMa!s{`8s#i#CJ<Qqtq(IOK4t)!&|EQ(Q1zX6Lsh!FA}otGAT{ibl#68;QnuirTI4aCg@Le=e9m0)5O@Ad3eH(-u)_5Y#p4yfLBq!mVKvXo<PYveqR}LB05r}&Kt3i{iPWnVol6NV+_Y((GMN#5`?(nm?El%Mzr7~sck~CI+Tg}UdQt<kvoXTW|ACdPf}^q^T6P{bil)Z%h33WhbPmY!XIxExYB~vX!+#9No5U;&FT(R^L`J>ym{=aFD?F5eLu62M=`orj&W1L`R5uE+9+jx33YWi$CI{A;^{#r_O}Yl1sj<bL&|W<IWE-YZ9r8vdxP7?HzcQCHz%T(BASPMjiG#pQ4&Rv9dCd8cDwZgK;po{sAJ|Ng&iE5%X;`EJg%8xlQ4vq!MvK8@EHcKk;%^^hkwz5y?_hL}9o1<*|2;fBQ;wnF+BH^3>`}Zx5t$xPyhCfRk)JwJ5lDLI*3i!<;j6T_x7{yPBb6Mw5B8LPHUtXC;(-aJm&(AW#dQ=H)V^SqrMyToU=a6;Zg1w45TgNM(7VF^_zhKMyq()})KVmo^mBM%fm<g;KS*>b7FlpaXhEoC4aZ7Hn`s_{v56ge$9zk=TTTvjV}WFiI5s2+G<~BzE|t#E9~mBQ`M?RCAo1jzzMu0WtIGeDtIqBPmuhhZa?+)9i%9M;OD{6^z1M*s6j&_)p*L}uy|>6TZij6<W5}KX%LoSW0+P&rP`oqXm#SpAHEL71ar5;H$5~?oQt?7}4Xt{-OM2-s#+VlB-fruimZH}^4?5e~>~VR278z6f#6NtDa(s;EAql$M$F5u7Lt1*Z*2NqxuL__MghNH##-vq5x5cU0J&l?e+ED~oil@6x*Ne1sk+2(YtOC3m`MFnR#lV8{5EJ!Q6g1|rdZU_C9G4R?3yf8r7vZCiIk6_x`W*6#(yvs=K6m<O1qyspcjfpKOT|ue07J0|4S?~$=OFohaQIN9Q2&Q#21m~6@LzDX_JJ8uI|O{IY~Yeh1<otI?;hvAq(nptbFBoIeq{9tt@#$xN0X;;)FII10S{{|<S^IhxbhEruiwlI2Al%W;h@HD(qz3PDpH>;fP%W5Oi6M+IxF`PH0F@E$b>PVWnaP#BHc#*GXOc#Jj(bj^~@owB0hD50L}L)e7rHL;!KNuO~NdxI|AZSo@_6mGTq%9I7Yu#VkC(*GYB&Y`v8zw)rWk4g1`pm85BXxU?=oc#vPMotrT=uC2&U&4KWru$TYs;j^i~m^;MYi>K&x{9Acdf-R1cS1#u5uLNeUXVf~+;vurQ+x}<vQa2S7T!kY<C6Ij;iA{qV~?)cgH;sQ4NCUqP4D0)6#Q_V%|C~7277E)pf(poYI{oD%6C+*WPjM2g(BGkpXy#SX}%WOyq#gDe>%x?trmcWbeqy?-ZX}ZHD|NR5F*5F-Z&{Zfr`ElK(UM$@n{!8rm{8!52=4l~%nPUMLy#_>)zMtZ~+f}#0Bpy-f*gzWR9Tz9usln?ZDFZWr{Yx0r__*V+7jMgY-y=U+$c5BO-E6Dpf8MP*ME1-F%T89DW*gitA)NUPOD)?Fx*Kmg0tcMe(A^HJeGwR8-Vk5W%3`ajdR>KxHV#PY%N+7K!#6qM=UWAD{s5mN?Hx;$+?f!WmQ~S+%!1{36s|K*mK-~Lv_hd%Ds6Hl{WA-Yt~r!P3Rxnu^#DF)6wG!PUKon<ZSt%h>AY6DDIrPao!4gt#ZC9xyY<r*N$l-NHKK*!Ix{lN$0u8pQ=`S3YB=p&!=u?ofJ;{xtjLVHD)v1vQ#@a$I^Q+z2ov^dA%DiSMZ?2!A|KS-e4plfy2qtjf=GM-4WXUC88rhjuUgj6O^=U8kU}@pOJaJALxiG1Q~B;ag3kC|TzJ8JE9Tz}p*=x>Xv*3j_+qOh9N#rqV){~B)=MzE7b0}p@7o#;ykD$u!E}j@=yBeD7ijls>3e5%Y^h=V8Drq^VG!UsAgG{6BmrKEx=qBrk1ZePN6!9)x3c&aWJ*3By!UW+IK_ti2fR0~`4`p_$F_e%3k#%3H&(5|<3xyH0jy~mO#7iw93VRfwAhy|$aU-K`J^sflpC)-<Yd#(+i)}1$T-w70%Z>u!>PPt|MiR%qRn>IWP&P^rH7!(0871AS>0HKI+?+*U^)OjLIu4VlrtG>kFm)kS;4MCo8`pmY|=H2B16TdA8_XE5ZFm2w{H)@l>02ZeNy#NIkbWJy(jW%%uMw#*C9O=GbO~pQFGwnN@c)($4PwRctG`bR=_%VB4=fA@8Po;k+eUJiPJ<2reNNBGYD>6P7pK%)(FL8f4Klv;#(7h(2X_bOK6TYY}&SIzc7w&)jVeI$P{_}Ax;&>{u10k&?A7;-65hDjoP7Gly9(ciC6gy$!<8+B)H@QQT}O2UVQBw=jhOtDw`sn_9!r_yJN2zWewj520@JIon+%pa~>mZ%(D(%O4h(w-g0<|jjI3|BWl+woIu?=sKqH#*$E^BDHr3~8#88!<0drqPy<SMj&Ow$A)yrPMJe{?>4_z%1wG)q>E3z@#}co-29k|dEl&-_L(p*-6RzIwsB7&K(4`<cid66vYW0R67@U}mBq`z7jvPys-OqiMjE(o1sU-6^bT*oCd{D6v>`#m$h#*Q-2$I+T6oS9Sf36FngC+VI_Syj!>yiddJ@cgDhn$5g5pgy*N{)#BK=de@tiickfK|><WaS3K5fLT9`#rCxPWQ1ut7Hxh7VVe8%9Hw7y)GjOajbVp5S_)V3eJ|2_#+5RBK26h#~qO-nm<WdyHWGC-k&LVsvKC3uRf+Zi$>$^U4u^ev5Wk0G@-0?(UZBs>C$XYu{IEDXJU4)qq!V0lK%46O1U*vHsfOtom79KD>0B;HEP?>l|mn}MYQDsczTimr#k}WiJK4g2ooOo%e5;u{{dWo6{UQN=$1f1DDj!A=B$n5<0psQSr^u!XuWfj)8fr|+E0X4YDJ7q9^S6wN5VLSg)~Sa{ry5=NzAyZQN(_-L+R!|SeX-~Rh_E7WjVf^WFjtW!Q#qI16-v-4kRFFaP|~6dNrCX0#G-&8tG^I-@yq;S13Lnl)%=^R*qt*oY2&)x$!I^x}kUw(;LBc1_KRT`-3>=D+edrw)Whd`H*V!Bb|H_$JhY+#VBV#Ro0l@ij74(2?rx}gYZT&kS;L^a41v%{IqM|^sf{=hxFp2i2;(n$3^ZqU^vziQE|*U*JJ>9?x1c-daxM`m^&}$W3QLjHu!hyLm>`=H`j(z*%7|}y3kjW7YolLGMJ(x*S6dH3BIX<{5eE+mCX*c)jk8%-UWtKOu?*^v_wLp>@eG`Gxf0HsBaUC**`elg3}CyigdD|59fi`LAEOi<I2YgKdVN(qMuoVi;d>Vq&Ax7O>MPtM$bisB;s+g=VzD)5`juVI?6QVZUGKqygoHg3@PP={wGC+6O)5m-8uFa#(MlYBsCtYmcoJ#rwV)kSDtp(Xv<At1m*AYJ0@Oqq9CFGM#0+53mXCU%4(jV5o^|DCNjVr=(FVeYzylfrmAA(a`qVk30lX2MnzlPFZ5DKY+kw0n$!XmL5_PT3>|~t^Rp()#5J36tMsC;D{m<>x>78JBlm%}3|6?^R}s{<nHWqJfa7!(<5>XwLyTM@jt0xkby6NwstEMmFhe3L{CR)_=AJS1;=8%nD{Ko=h_AVNorWVyLvGys6KgD*!3ceR4`v`n+dgH8Vm>Y+Y=!LvSQ&c)KwF~ZaqRLGO0MF2#5Uy~M^5Te2qj$Sn66EOka6jVPR<V|nblA;LSrVHx@1;>l*T@8(0uTAGV41+gnh@m(h%&}0%&^$Znc;pd(Ou=y2PvE`r%VK+fQ0feX8XG!c1n#<m<A45aOhi6VF}t@k|LaMYJ72);HIiKG2OpQU3xyVG_JvW(L*e2dNqV`6O%K=cu*MM2rPc;*0qLi2pP8>u8+6jfhZ{8MVFUBa2DrmeE@ox=^Vi*VwX3ozhBw?uq%GpDF?(a8{pFOz_l!2j!>7_8Py$np?xV=?n28#f}Bri?!`Lm@UM(cKY~zTr>6&u)7k;30*<={Si>>T#?Y$Mgs7<=y4P#;zYt3W0Zd^NtVwPP}6CY%P{H5jPK1KD6YbT3Bs6ze^j>N#~SW*o*ipY52t~yzZik)$U)A!Vl+HKr`FJ1bz}Wsj?GS^ihw!JboFcV6)?>HL6>mSl<=akiz7QFBtyduRly6??zTQyB7m5=h5Sc7OnH)E(W$E+ac=%pxsyM+ep|-<0$+TcNK8*&L2hgyNTuC?4a)<%zZECT1ARaip&KH938=lg{MsgJiG>-4#m<Qel?v5%dH)4O{VKZ9Sr>2`9o>77SF?{lpBwAAXIqTS)v9I8ue)=B`Yi?@goy_NL%=#lLcQ?Nz!N>7E+T}Dp23hbkvGa|w^WR{-z(cUR5(9^MpbRFW`!~Xn_1}ppVT<cPy$jDe-y;PW#C(-nb|LNYVVOQPN7~+<c*%e9PKC30ZWvH8#6OLDb&<6`3}D$j?{FmWME5!no*8(CaNsVgGX3=M&UQg#_pYc>l*w_aP~-XEWegus*2xjSUm92`b}4VfG4PTU+ahD%e|Z|Aa4%DJ|93JjnWd*GutRy&qF0#On$!fhO7vZNVVcxgOvk?Nhb85&~YmJeL0If1giVLtZ(k33X+8=YXu`NL;kdobn2n>M>w3%m4nXw<b%cXcG&~CJvcnkd-#|lHz%l9Mv$IXByGZ)C_|O}YubNKj%laP(?>Uj10JO^?o*(x*fNb3wL*q}<#R1)g{_L-&9OBnwlMT@g=q^_1kD4{lwD}X8BfBGYw0`=L>2cSrbs9Q3C*V$7>~s{V>F3Y3dVOv(+SE0xyZ#+!vBjK%TtKuR$#OC9(0{*$40~sL$tAhy`$MAfB98rWQgY3Dt&Q{QinoE<Y^qC+rk`(VUed{>Bx%Y;_`<sSxAcz5jqfP7T65T(sZ?MXPfpA>~gZL4Lc$o{hnV6wh8PYUNQWb(7!9@FNA5pg3%1#riL;xiJQ$X*a!t-kQf<q4#q2TU@`f^5gY2gk1;$SGr~xg&j?S0EKZ@_Nh5D`B!bwr(PfEEDUano!b$U-WLu~gOOmoJ=w;X|0TPwd1`5mx1+B5n5XG3GQnmVLI$%tf5=bzKjx-9}YKyVEN`IJRQc|2|kULYY$9no>qh#r<CwH!JCer`Hr$j<A&`gu0b45T#a~e@CmzLEYq6$J1C78=_7B|EoA9b^UWQdSKI{4qg3A*X}KGJxHQO|tp8J}R|#s+ghCkt`TQ{=d5<z}IzT=@({!z3o8_Ej&V<mwkf+<qzua<=+GC}yN8nU{j%cZBX8ss@CfUmB|guMUpRlW`2F9UtA%^_Apyg0v3__KZ@93)setItgDKl;ad?OcmkBcU6-n4@SGXZUOsDh4;wj!fFu{ObGuRl;F`%)F^f|qr%5Wesb7_4tjp)AMF&!vpVS{-zUh4pByv-&=|G0t`gR$w*!(Xtw}p=$y-5-VZd_WL%|v?fg|qTQ7PcH1|Sq8AZKacHNhIw%gp*xQEt7DlX7`tf7p2D$(Jqy1`p=(sHbg_LPWDAP>Rq0t(<oWL@>ZhJ-~bo7I>D!;>2rqkocx2Yq-;4_iodGMC4su@$(2y@E}ikai_5$qzCq+jEbwEqk2!eUK8W*UJ!}8OF2R=CUJ@ChRoL#rXpg*KRUw4J_E3eYF1_CGbUe&;}8tJ9!nqdwkSRzVmDBCuDBS7)oj5gxydLB3bMZj)N9T5$4M&T<U{;Y1~G&m10M`B1lPDsNJi6Vyy1gH9O={3J#j6t<2&F(R6ZFUN1&W%e6Jv5-18r4oJ*VO8gIrw^FPqnvHZrp2tXrzPr?ecY8Wt7)c(&*(F+L+K~NBeQcoeVI^XVp;QcaBTUZ(ZsgTc(8DS}xxJ*5VcT?gOuIVHUA;}%DenN#l0n(|N{8N;<QZ<KN2aFSnmBfkclq(zR-6=5F!hc;8kdnEl1GKo7U4AjwbmADP4|DBlUGYd2#TDpX$l^`Hs7*X^&aZspYR>oW6#(4jUxa}t{g}h-2tPVm`p}SGc_6#IK+k~<w7-_*kmfJ`IMxlEHMwM@^i_rj!Mm=NXR+rLsiVHcDD)<gi|TFNnDOX}dP&z(C-X0Yie6Cv6_y>H|MtM5^vga99LW)%Ww^Wa#y8Tt2{!*Gf2KA*N@xVB3iu=xlb1hqtKBU9s;v*sNo2f*u(jR;BZ4QJW0kcLd^@9?Z^PkcGSKtvy}LpSQmbXzC$1FcMrU-))rDdQ5vw}HR{BS@fK4o+h;lLJ>>;ncveDpZhdT#<xLQsJ2Sj6p96#ViYa`b%s(eGycV*Y9Ljk!i;9kY7QchOZiH`wAr6Ot4E7aJBDD>IPxyX*aUphEE()Mu2qbyKgRYi$7Oy_pdRLZx*t;3L6ar=F47|7~e8tMcb2UhSS9&rf>%lqm;C?hqge-8TJC=a=0EW43b{)!5U=FJGsBPAg7o}a8E9#tRB`GPa>ta0#poVV=Y1giDx%PKyoaJWA3tCRjR7_cEr80LZ&3;`Y5Zm2S+HG;-ib${a(?NL&3`Di1JYjsQ**!Qe-?${2s2S&vesF{5aW9EVvAf$8@)xeujWpqGS9r3_hAylnUsqncHcStE9pHIogyakHDE-I^|kYZ1{Idinv!YusP;Gl7R)AmIP9<K+H9e)06w(27|zM+)uXGMOK!hxLc^f9hs(fS40o`}@?2?$)x*$FxKF>!>Wjg)!crSN4lSA&#Q;)Teb{A=uGKGkAWSjoTOal&*tA+D3TYgz^kna90X<wil%Pux7(ioOdqoTnptNiKURg&>~px%))`j87_u8-3jiUz6i+$j);4Vb#htHFRJ8YySek>yTYO=a_|Vi+!J{#%zt{vX>Y{Ut?B2kC2=Mo8sRhtaUp*yNoWxyFu6_8eXsSl*hyHhUc%y3Xp~SYcn=ak11<;#t=q>Y(L?^!W<KnMgdrpoRixn2Ea`ocBsNYXUffnUyw5mn<YlJCUu8=sTf>ZG7|TX-rb4;lZWNqv^<~NSQ8~y+%kCkvA587f&jHuy=~jyr3SC=%^w2h&P~)=Ns?xvHG`5^N-2hJbE0DHRgKiw7*`Q%O_UVo{+bK8rYf>s7Bo4qGzQTn>&TKkppE5b#t`9|FJb~+D)UDaoV9UZ&7J3hCXm+kB$n|wYKSXM?CI60@aoVG2#$6!SHyN^F|)2qEK=KhB2|IOCGpyF)?_R{5uh$?yECml4>B!u=}#}z$lYSuwIT(;d82|Yw%dAW@y9QirXKAJnm$0_(;!rxZ!W6$7O`#!GIF?0uP_{Z3E3622#B%$quVSKv~D%mb>m@BvcB;Ma5cSv3pW75PJv&|rx;M|E#WGVcR3-T`H^rTCxYXfi%fJN&On=?R*BBH1@>bhKE+tC!h)#EhKDZ<kk)225r~oz_XA6%YXKWWnNQS)r9gsUn=kb7<8tZHE!01gJ$SS<GxV7UCFq&PP4M$!R<l}?9;3d795?NYYAvE9_Gf^(FG7oO!hVF$n(VxDE^N-NZ-s3#Aw}5c`vOTA@qEZ}7S~ABk*AC3=j&TIl_F{%FZ9m*yH#V(ybkT&dB-r;?V$#F+I+&WCXdZgCMwAQ%I27~au4%Sofwbf)liXCukifMvMbPx*IBBC6u(!)x`oN1)o?r`J=4mo+T~HUD#TL~OzQ%=-f$^Gz|v5)0dNts>#Re}{d6;xY_^b9qyOLgn}&6iE0%4+#ivDC)hZ~c>fRFWhegVzEoo<@w@gIT24prxQ4|QSn*oUeegbI%kkny=fNBH8p^6$Po+5A5yxPaJKAfNozz%b5Tv*K@hAAG<gClo9>q$On@KWvIR$V@EG$wJ~bln`xPIzGwUYv^Q+1D!XhTj81SX}pdJR0}CkV9D*tdx#i3=RyB=aGWYsF0FDmatN{<2EFHujT>5pZhUMQ^`vpAeEDq+3f6PJk2^GhKEUG!zZK12pc+_v4X<6n;UY!!pU{7Q5E7mbixq@M-m=gP9;F6gZY5D7}pw?^b&T%?&i*5g%}BJ8xWFDliq51#PNwmY*du1s)9ESrh;;+s;a805CvpZ)yNgG!5<Ck^YO5Fm+x-`_jilxvACc_3JsPINTqg#V^9~IN=oHaR7$C`V$$}E%7%z{$Q5z}m(We99c*Gl#-RS0cgs+bPA#g9!NmE@znFA_(2?}3g{5)M`CK_5f<;CpfyR4EVClhDUw{TK9S=w)#u`4zU~Cp6n_%HL-k-V!8_~ypB%%LX$e@Z~0a@<X0YTZ*ML;$#DN3U|{TWUeAk(1`Xe=Z`e86x(6H%C<{!9L_alpJ(F@lW)HmJ|$Gb{BKs17m+30-Iwr=?hfsa5g}9e~Ipon88%AzS{}`oLQNs(5JTwnv~ePYY{>aR#O#1g<JXPA=SPf=Y%eL<Sv{&^bkSNh_6EXI4_5@!RWD`PIfcW9*ieTH10tr8WDGw5`|9=<K)c^QF5_r?SRu`cpdThiI8~pWW70JL7*Q-PVr&)!Izb7-fvq+xEL>PGg)dy`px~O5?ZeEbHjBUskv6?=<VmRkYq8Us^i-ZJqO{rT?)PurouA+zuEQ9}c*)KN>vIrXQLfZI+oj-~HBS?6z+sh)Luz25qzJzdiJ12=mEyZQJ!i9>O{_31wdB@-#oZJalD;u2Y$bM|AmZd&S16U#!zfN^7&GPG{5j%{7bEK5d$PcjZYt{;aV|D>LifHlyBNvpK!~tdnLk+9>6$vQL%lNu^t_U8#l6m$aj_{uzxuXRYji*V^*wjM)eYh=)RPl*K5|yGSI+ft>EW?u135IE9Aed7?Ln2+6%zk-3?=P$&vq;GUp({2pdm@SKlnmqvOyMobA^64^N#rS+C%5an^!(>x5bq?_<wAUYs$fsl3*iKr`*_$F?ubF?5tSWqaaI26~P8>;15jW4O>(S0P%#fe3FNv%R98^Z#y?g<b8SU>>~c6S4hP`qcy-~5>U#@u7odK2fdF^g%1vsXQtdi@(!K#zIA7*JME$s-S6N#`SZM$|irM53NViX;oOdu7UQLDsvI%^{jS(wmh3C2jBR9BV&WX^8P*&4=HkhIA9td@MR2txx}I?q>z-a<2zOUW~N>=EGSUpcq0Y3W#gW6qb*6Kbq$8!U`7@8j*-xy9OLg|E6v$SF1ZXudhC>lIW3C(PdV;iDsIh&~R|@^jwg~T@eUJp>R-L4J;5U>QX8T=t9b60S%U%<m7_+(XDD`775WOuP2davL};v@jJpw0T;8LR829mChR-fK)xCZq+ps7$KwzwId-mtO_~ymlq$*z%2f+60~VEG5)_4@D6}>%1vQ#0GPj_xx~#g3)H+il&ebfwJL%9;ru1}o$+Ew*{<iQbZLBDp3qv!L#srT{aHwL=3Yw99hNWEUluLo0kp|*e5Yj3YR22+W^)xn{4-bkhh99<kL>r66q-_KpcZB9*jPi&quu?yhc7A7e&R9Ruy^ovm?X|^AawfLCYs97!o47g_%vty9oFeQ@*}>tOI5=D*I7H|$&pp<$p0gRG7ptA4-wqDU!GT9`pxkz@3OkExu4ZRlnK&I|&1JSWW+AWPtQ;G5G8rDgqjEKe6Y}(0`6=}oo!%i0b5FdxDwqt6W3<AVkV64QAOx|5Q(|Y1i0ezdh%OhZ<K<(%`A+5Klpcq~Q^<(q+0EPLE*sp_P)~&2<WUy`;pGf=d204ZK5FLiExBl0$mxvlmUi=ed7-ncyx%|jpLWKGLAg@mq<qKvvu~{Fg>8P~x?x*PganDpF$QCCRpfLX%p)WhdofZOoP^#f`)3DLN^MGY6JjhR-YrSL<q6$Vev68JuW)*#wGFTk()r#M{WZrzd?g)Ddlb*f;~`Dr`6%DcXP=abF+DD3lzm#yMyIp)h-InimuJ?=0$oj7NQ;_*cy>>g&Y~|G<1&^G<MFr}-+5bTfjCNU3jM<Y-~nCBc370MBZU&yZYU}ID6#4pzqB(>mo`ecO)GH@y&=e2*U_bQeT+nBxejd*^+=(GUA~l$YLphgq)lP?l(Zj{68BD4Pz%U4i-2Gtteh$pkLUqh9E`)E=;cDe4cwd_^$p|{s^GtzkcgYkD=sW5YZphcpv;U)kC1X3r}(rhW|h<{dxZ|<WKYVII+<meb&3NqVRJ@JCnGzzj;oA{PffLB7oYSOk+Z0u^LhU3`cx&=3rHmcTA)q{5}pwc{u$Bs__@f*dd?`F>i}9>Q4+C`2MMv9;*xNK_v-*`8!(n!F4_)oo4Dtmiyfk*vu5vVR2(tr!y|<#qdS!oQrLY#{~$)L=6*Dq+qoVI<s3(ZxepJEPU#)n#>TBElS?SSZc==h+MRyH$xCr6AcNg4fHU}tNSwCEg$Jm_3-lQDuEU(eOkcVh$DVDoh3={2Bo)kcf<IV7@g0&8huGb_aXKeY#T5m%;eJ?zV}v8Y+X;3yk8Ok@!b1Tg_hhj+=cOjGbFySQQH{y8g_KI0rv#TuxaWOro5$ng@<j+{Dsh-}xhB#@>D`jaa;eSaQnbtHbq`(BWytmQVx%_C_|v`8=#toVxm+kyxH-h^Cr#2zP@68{S4QjL=5>)|u+2(fLbB*}u~O!`u#)D=T-q~TBpob=-Qi;1<({bn#(87x<i)wN1bYeY67-fv9^Xq3MhOWhUG5&G%q^8lkRH0TZ%r~5Wnx#UR7jbN6oNfWob?izSXb<c=#ebb1(z<Eba5r7QU(A3D4by`@ikp46gJe6(AkApl1^;skVw~(TEwnKr)zeW-{r8UNkUbIq@+`0?ewtXicj)_61YI7OESIYPBa-8&NX}x42DD^Ia16dlIuc9kns1ccOll;-A3Al?zRr70|HSVXJ>UJ8<lr-BTo>xAD$CeZl_`)1qful_EFm|i|giZ8|6CQ&S9rLjZ?BVY@2><7WUkS1Qj2%i=Q|p1WiKRX8={=^56jzdGLUlsK;TAcpki8QrHeROsRR7Lp}a{5I}QHtZCv>*#$Y!BpY3jHwAAPUw9pbb%HXPERQWF3x~Q~n$uW&tcjj>U66AI7;rHY7XzqwISUhEq6$W@g*hY^%{dJbo2y2VC^W)Mywc0?V;;CUQ%45}hjop(p-{+O_l>mYCYY%NE0YeOdZ?sV$}O4!008s=!$1HW91%z)@_0NLOOhavlpl1W%G1hECDbq>OG7xskPI{iA;ZW3z`y{5002Qy$zY;vpohKZvo}mEnZ+I4n)6Sl$kG0-=$VL8wqY}x`ND5(@#%-!BF3i-=&ljEUDGs7L4eF5Zt_p1L3huEH`f@hQQ`K)M8W&yx>v6}Rz<_f<8x?UMR8p48C|&{=-O?p3*soK6goC)oZ5Oj@V;3NO&rYS9dzYnQH+w^$h*^D^Rj+K29o(mwFQBQB^x8FfQHd=phD3-bx-Aud%I)2Gse#rE}V-vf)5qHK99oyUm<Qer7vJ*=nt7sv2|RRj_g>0qq@H)wob6s=nNkPDHGN2Gt<FjPw^^2z?(FnMYso_NtUa3Y>2aZRD1<ny9GPe>83r(tl~X~mDw*~(iL3%;;uj8(0hFTcN058-*7xi_DL%Gzb3?E*U-bLfl(BmZ{<k+%@12fkk#x-#N}AZ!Py8N!#X*a$Y!e?Xmi;WD;E1ld@p2w<M+)el}k_D$M7{ZI}-D7!?@yWY>lCJzLG-ah0@?paw`24v|1xPoTQqHeG7z2I^hwp4~g89<W>MtJ~<s6m2!OuJ&Ewrm*fuh<Mgw>;=AB;-#}&24=SS&->Lc_C_lRMC<1c7hi;?^LliQ;8zU9Kk4-+I|Cio{$)Gr-2+*b5N3l}LjMERTKA}biT+{l1LA=xc^}iiez6zC6|6mJR%Wd#7KeNoT@#Z*gD_PM?8R~_sPuRAH3=F<Xr5P-i2a^+bw1%*DZ5CPUr@_=VYcF-<8CDgaiqV*C=sTBynzpS>pPZ+TIF|2-I|#q1oKKzchs)meS$tP1k)5cgH|O6X?uRKxSd|2}d2GP(A-NT@WVs}ONQP=V-fdb^|Bn2G`&XK=viGHiMCZ~1Pa+lgc^=!i(=7+|cycCYe?tBh6`%J73U5Ks8`=b%T?cf6`F4$?`*4?&3qL$#x_hT<Y(bRoKQI@nU4YXEG_?9|d6Ta6UA$?iD`)W64D&3YAm*>$f3H3IkZpW088+~Pb-5@6F*Hb@8oQST6Au15WY!0CbcY6XhlF^7!U>(4-JR0jexCyX;(#T_%YniuI;*m^S)Ij6QD;lBkjp1nz3=tQdm3$mb60|-YfMbPwh$WP`+Bk4lAc~*Z4S0_lbl{nFL!ht9p)GDRt)<cyc|JIi5?@|*Tqhcpwm_$<W`7W2c#ZP<53xoT`#S=#!#zn*(d?Xs$$uti{rDZrdB1ruvX=su2tI{+lswbE$PyZZuWO@OaOE76}PNH0>Us!F=UQq^`PTr7|RMGn_b>3-E|tSRA*lkkSZ?h%w>fH%X@RO>`^P@_?bxdqM(-LWa;u~FNGh3Okv9SKoE)*Q<z{BC>A`nt16K(8DXr&35XPBM1WaKwL0xk=5N<ODF7(zd{QXCnMJ~A8iS&=ob0I{CSTB2J9I_ndZ-7XTrLedbG=PfJyeA^3NoTNP2kdvLeD?4lNBknaK#Mulgh4a&qHW%1D8(xV_Qx82dndg{;%5S3abLF&g8@;#*JGwwYu~uKyfzwYlk?==~&}&lgZmHA4^w@I<3c1T#%kPLCn4St+fdcAX#E%?AxixmLTj<(N&<~%gu%2Dpx@m@Do-f(6w7N2(HaMiz6p+i(ZUtSu&Gz_D^WwL^33$c{grroyqp1;(H;k+#EZGZ{wzRp1oB%qAF|NT5l=XMpQYq%QKcHX|12Rh4yZ6m+rt{fPnhIqjle<4+Pe@MJAcsxlok{92-<!s*2zL0t}J*`A*MAi}4Hh%=J%YxlSJ{u0$-Mi04MyctCWx-@tJf4wDKj@T;s1d#>$ible|beWz6=(o$*nei&qu{MhDT&L<iJ?p=$MK|vx(^)g6|eA?f|bH1&u&<Y`g2*G6i2v%vcQhR(vJ0tgUcCZYYqI4TpD{f*H?WF)S4F_BI#2t~3*KCuj&Y|sWFeQAG_3|<wIw=OJn_Uq4*>DPKOQBMj8y%ng!v7W6;k#u^gjNn7#?63{X1DZ|#CFgQy2Lrcr{u7VdoctJr6Ivf78sK_IbVO|&4!sJF$tBw%>(c(QL;O^D0VhG!b(DM+ywZO(FV3XkD3?KKN0}2{SO3_WA<%N6}UBs=}f!n!9WFwKL`R8dK_0Yx_c#^v%Ei&L!Pb$4224N1wS_SG$7Rh-4%aj<}`cZQzWH36Q&C7?*8kEbTizS!Pwx7yXLfGZ~yV_2jTnO@cL}H2|?i1ks<l|?-ab>jIp}KA=@I`%`_08y~8POkXGDR2ev-$yu<OyR_PMbN+qV1dN~&zB^S73KPhg*#$nv7WE39y-x9yDB2o`6SeCOaNIo_jAY<Ur#MW|he%gPKQse_;RtuYgG+-6_gwhDDR|$<x+)wWvm&@_d(o$6+<yya)SdWY{K(M36ZBrjugdPnc*pR3u)RL!HU^)76uok#>*SBv_TFzteb4#}5;lNy!LaIF>`nt9H&(_~SIj^~=&SZISh^RaWwMMdnY>o$`1Fk^QK5Bs4IP=<|%23`78!E=OC93Wa1D=3XtlgK}&YjM9#q{P$398D7Z_oIZPcDXKioNl4ur%&a_r6(tAhaKh4j_f~62EPecc#J7Pq(tTwuMDjx;T#a;5h5H65d+z4UP_$yg+NN_SOXlXWrKOLdaOOhP@34-|NZ#z_${6C_LatE`OivYyi2%)vS?mM`P+NT<=q?8cay4y)0;M1lr{b4?vI6ZS&@c?I8Y=O9aQcCsg)VjTTZCMgLtug7vLU8Hc4`3Y8@WOyDI^S+sQ^l9N_}wrAL`$3||nQ_sKQxvq9OnY=bv*RN@wscfa~Bmt|f@tZ;5wkM3ZO8=mmmsSmm?ve#>Pt{oEC?%}iXk|}Sk+)Zy_sn)6d#wpQ*5aX^8NO(CfPsRU?eV=&Gzw{u)`M16L$n(xbqLS^oe!JHg-BOLN`}8yPf4F^Hof?QZrT$ZAs(>1zzbLVa72NRwb%`N{T`e3jDX-?!ElN~3O6rOaK|#}4Jh6{{n5Bft%GxyK2zqZL19Get1YeRs3X%+v0KIUsa)slYD$x$=XEis<ZH~_oSw*4q<qUem&4l4gNe&@XqRVY5>XbjJ(pw%HAiX!10k01vE96`(togPYt_;i667JM-0keIM9udirO!dVZXgMyf51}_M_F^dQPkN+bCyYF7~E95^}N{4*}Pr_jp9iZcOMRmQKbM3=vjzD1c#1abl)yGRcaUnB(-UCltIX{C1QLBET)}!KM&g~vQ;i@!|epsNq+;vx_?k|W`FWe=1^cB?3axC`gmBmHm$NUw2@=B9?@at5xdLZ0e_c>Qw7R`$T0@=q65@puD!7RL(~5(JcfA9yoa-Fc>OXp2D<2xS=`pnJ7RWp=RT2YOU%O}KNO@A7eq6^yM<$gTN&cJfvD5jBl%O3#Z~*0%0GlJ&1y8>4!O7pF)`{HvNlL6ktR3;t@xb3(9A4m7y;EaSnWqbjzjg<#F;LG@Vx*HSJ=cd;<$<bICNy^nBV`Wd0=4RSWlVoKueWM1o}6}0BCx#Ms`8fiz9LloQ{Fk6tk<85k=IwX@5**uPajJpxGVHQh7qeB?AvwG{cll&$Tr(=Zj9J7fX5E#&Mt|xVljOF|lD}S-}P8UW5cjo)w<^RF@7V1SxA&=d2bXaHNUwHh8VF&P5qX*!CuQC<A*g{wxBGVih<7D0w%Wo>Y^KB7bm#P{`5c+6ACr!6p0>B*T7v;m?*OZ&Jw9#H6S0JPX1R;>i8(j<kQWs|$?n*?I9wvE+H)afPRA3ofB_-y~0<zn_&aztRlwMWTPC`DgqT>0N4c0#<$a$by{_;|{}cMS`7}7&ucfsUG~e(z)7pSR}!M9tZ&4(}9hA2WT*jO|h0EeJ#OW9`0oSf_ol$t=B|=HcUMgOd};gNbsjGf^DL+5sJ``F|aS~vKZIp?sanaO@f{rjrxDfbQ^0DGR}V+=Ix|tayV0yKTffa!ozCebRJ=bfzCMY6GwbW3~IQ4q?8jl+xqG4x&xH4YxVE45b*D2MeQ<VhGu7I1QW$%Y@mZxLyeF7f%in=sj%l8b;KRhl;y{!Z46UpRs`sR$8m3+eQ>aMZh4n?;tq(~A}30aFOMa<C%F5xJ`+O-zZCMdHl(iyO>U>QGdBvYZFRilwPWbi)@c}wZK2L{D82&r@dxB4Y|14taQ!C+6b~BvcjlU>J(2@Bu0WVMDG?nrUUCqk6!jl}ZrKyhOMQ2?Y3D=@q$!vG`_ydIfOUX>oFDuOz&Iv6T99hhoK58#X4c{uH%U9cm7=HsF2cd{v<zQh7wfDML-Cb{+cSO(0yz{k&*_|80mm{Z^?7=Z`RDNp5&E(mj==vN{t+{7Xkvll5#jesK3@>(q7xW;QsY{)r08<4CP*G3Np;N#S4&=ZZ07GA2q}Sv!8dDXUiHsAsS}V$ZRFX}SH2{%;s0U)+}C~jI8(POQcEdzffcS8j?96bvy7;XMz{FDR$DUI+x@W^F56*OAjRo@*(xvQ;_SsI%%=e*k56?<l!7*g9<)L5oXCM9IEL6sKy)?`-$8~WOtRgJh&emg4nmLn9ov9Iq?p=HzKf06E4)BX;jl3m+;I-RO6760zp208H8Ktgmmx{>{}_}bzh+yyeGpa<UHb>cpF*X2EY_98n7n4~Y36%G*|0ZubfhP}ZjX2khls3r7t`Q?PQS?Y2M3pZnRoISkC@lIp5)-+vFVbSlb>XaO>Y+8(g@d#KFNjD<XDm?rUarVanpMVRQcZ)31+ArbXr&--cv|JdRI>T{>SnhocP`TD)u5T@Y1D#VH#6<J?<L;o%@vb-_51$>+!K+HR!QkGl(%6omLfW=D)R(CAgBF%+x0STkyl0k$Gx`SmAK)u)SRwU}Q2sG?K~GsqWJz&5F(%T0Ws_#%Gr>BP$|P2DD~KscgOkmb=X9AVCHc;-O+;MZvtI07JV8DKx!g+sw=XmeC%CM&0jbdH@E-vWdjV`3zu2xF1VgWs{I&K3@@Ri7-{2PT(J=^sd-%xV-d;5FB{Dlr$%QTrx(vqJw;-wP;jqlm?A(OKpVnr@bsnA%>(}gYDUUGFgA{xKv|)%B>>4T$m?VdcYSK+KEORbYeMh({+hla!d}Y8|D--qRe<&gAzL^G;<f0K{nV~x<=T?Zv}GF*2due5a=P+J8EP)H0EfpfuuleKdKn;X(%BlU*gm{WGS)KwdOW*6W+jTc}oy7zMc!?`BhlN*t|)gd_R@J><;9F>_|{(*w^{e04cplJW4g9g$dz^$XH${h|bCmcc$-&${rDunLE)TCW0321hgUaCm?9LM9)}015Net#OiCmrfAvKu`3V;IMrs$enn0m(VGxcO`(psTEAW_e80a5BB-QiZ*h|0i%4hIF?fd{e8C<>Y(CnLTrga}R=k_3%fRNc5J29uVA6&(y0fKpWni(1tIe<Wu>B$k0mc+|pkN+&`$*3+?*qrMns}h;6BCx(vy?lWl^C^|ibQ~lIM~R_&F~Dvxv8$Y8IC8kEs2NTWXcPJ#N=T?ON>e|TIAH&c#G9C<bh%(HH|R5^%ROac_&#*$bxB9p_<ZWkId`>v&?V|(k^%97&a*4?$7AZCcG9DLen1VBmGbGL4oXA!UfmWx8(_#qR#RkZ|e_UqNqRGkr%OC1*rW_4w)ge>+zjk#KHdmG|2d!%rsa#1pgO3wD>~$NfN~N=Y3R6lnq_-E5kS_=}SQ92chPfp{wx@e9tU0b~mA?e63$IlbH%SyZsJumk9;mc%i(*TERlr)n16E5tXLG4hOntpftv-pYa43YOe1gB$zaJ(PC|9^lb_~0T-8nmsxBEU}&XA?GPPBlfR%aR|;DtgK(ZRE$m8@G)jBoh!0|z7$Hnssfk#6d$uPqOe^DU6Gos9a6cvMKYhdG`{B1WDt%Lfw#o}SDY}R|1lKP(pg7-@q{;^r-SM%cF_E%gpYHesU86Gs6vB0@*9P~MHgt$c1Q=B2r+&3;4Wh~BSVbspSk7jsa9SZb8%s-RLl%sPj6H+@`qIZIvhe}%A_dIDeX~2CU<_Pwkl;q$+tFLN9LFy=d0U=Me+x11hxkfbm7W3uA@Jq8hFo_!1Z@37%-H45uB%HAT1G;^MvNl`<E^!-lf6j{h2TxemJe-9Lq6;n$bxb>tlpzH`b>+blXV%52*@}zS*EurphsZ^-&M!?o%|#B%5~?eM-r}Zw<S^!4OJG?fAXz>pqd$A(`yGcYSvIvPR9`~!;AWTB{;j<&mqm`tm5w~v($aCXz!mJuh%!~*xqbplEg-^{m_n8NCuHn>ev4i8bEolVa8bgEkHPLV|a?TH;i&p;s|KCLi%FiVq|BHLDJX-3~~D5k!~ql@kH2;KYeFzPdljvmp4SZ*^ck7wb3HEKh(we!$q)fbhm%k!L((ONQ{PoP7pl&{8<?egA0g+5fubN4{9q%BHBQMn7Yw;*%fHcZ^hEQNN!kPL$Ktp=rt7CJ!1Ucs&bK1fII?XVM3>s>N;>2sdsd1W6&4P!kbikUBt_T?SH@<j`$g@<``ecpj55S!dj`Og90D|J$(}~i)-21Ey}x5UT|}Hkc+LEh%6l{NAXP0N^kSC6P^n9>uQ+azFQsG<R@K(>jhsUT=#C_W{BMq!BjYJcB`EfvU(OFRe^RTH0gVbgRcX|uU}g<gs<i)*m@EaX1?-4nQiN`-O0(LsL-*ZfKdQ(?gc<S0MNy<Sf#VP%<pu%Npp_()(HGn`fAwUF{hRuY+eWcGbzNo<b6GA_fyoyflJ{DZqnvV&4aV8oA?L^{ABPl&^5U+aHt0n$u!`4m%^T~NHa<&i10I1v&RsZMpkmZ_>Z=$hVT1|w6URnS}<Ppk7ru&nVoOzwMtH*bOEO011R1#;#1?Iv>jTgZ-klg$(l3<3Zuu|0-0r3O1h9F`s(6=umi|4(cM-qV?4@&yUPH=-I&S+;}VutJEBTQf!&$BjTQVj$kjmN2=^nxVW3~KyA#W(HcJkbj@};*{MJKpe-{u359bWTNF2x)^L}ZP!+5ktR-je=BJR;41`D~;uSUNUV9z2(Iv9h3Z2)66m^Y%zp^n6?5N|NLDZA$EA!6d`|B-6>5O7J+CYbQ&lGWTzjGPQ<k!gKYyGs{SP_X<$2oOnho0>ilwB)rTfodPCS!{3Y|9sQN7}lrxaLw9x`F&ov=e}+4Xu~92(;6(I61Mq3;giZQJ#L{|ohdd?%JU-_N9%;%&CT-ee?x;J{crDW<XXHUDuIn(=$bb*L1q|%5cL6P?STqmT<XO>n5TeQ2ZOGf)GbPrx9Fxa_1HU(RAg+nJ_`$7rAUJuO)0<!a*0vH>M<1B^L9b+-ON78?<_9bb59Mc8@<O777QoUhw8RgpeA>lfK0|IP=NyWrD;aJUL}_^yhe?_UoLD=;hMtlxO#-kl)UEDNONDTZtGg?0pWUCpQvq?wTxnJTZSzt{58O(d+ULtyhU>v=rR|HRX1?bnJu(A;Df--tiKi9wjRqJ3&?Jfzs&`aYSD(DLQ6WLPQX?jvR3u6;iCq@Rw%uk2$#Ki>L>F7ShP|5xEsPR<dFgzo27XeO>Hn4O(n-sL8SJOHzGc7qYD8jZ<DU#0BPlVgGiPy($GYcAN^9Jxz)9BE6}T>3vDpe>{Za~BS;D1x|Gaq+QlPs9Jz6xCnIovjx~zGBPgFUWI*}OLzDP2W@5$FR51}2PeNMB20i2xHW)mPup*f{G%)i8rd@Esw2nv!8cNWoIw3&&3gm`e6#viPpmuAwu}fGlNPE~D0uOpr*Wj>0e|~SWHhH|?mCTFqDOcN;(&P{<8HC#|K0tujg{C1d@W_ZX0|!T0Ajd&!#R&Vqm)3+p@)SNfW|g30B!%@6F;I$?wFA3i>UZS2SkF5^4R4rIS>|gifSbfW{AFWyXQgCtuvw=rTi{mRR|km@!jqw|7<o!3NDEk!R>uwM8r-x?B0mCND4iue`i>z6R&a5Qhv=B^stQLE>~!gta|@`Dkw~-9k#;)QG=b|aNa$=+LO6yb<+3Lofd(dMPV!PYzc!oa<ks~I>_d;VHAha`K1zL?mD@&X-;4*N`N!l8J%q<4lrTzDh$y8nwSD~MNmxApKhy2JB=SR0_7+Oxv$O`K9a5-V)8@(0-Ktr<QdIm~T5N!A9E|INH#TP=iC|&k3^cC_)wf+z8xgb(OzECe(>Jh;e#bnEC-Vo1ihx_v|Ds3{lP~nba|tezp&Rn<2JwA_xnW)c-^)kh?WeQ@N28mH1SPkM(U89D9bLE{@Pb9O(n|K`Sh!JTGVfk8p#m-uZm|ilAQ|jUv@&YErvK3ZNdajAPoShD1+BLalQdB+qi#a8b;{XcW|rej_B~y-Ja{9Ma*$PFTurZoI+Nam?j~QWD4xRcXq5pIgJK}&IVrAgi!MF4Uh(7U!Rqu*Lem)Cc^4jCTnYglg%LPb>ml)Qh=u46VmTq@=>$C%*o!;#3m3oueI@^Hm9Ns@IvJ*Iyci2g(>)brq7XwdQuxYVS~`{a3+6k-kr760ru?>uOl|($><lHnbdlpU%C<m@`rN&?oNOQHY2;jR9opEP-@#$qhRf}>&f+(vAn3~peFR6Dw0?j!ahf{f&Q_3!no=F)X=S)_e&7`Bm=D$ss*^RKLJ3#yV%7_LlVt)E(KV#UbI6UxNy}BvzC#*x?OQ!VLcp79mGmywi-S28gkequ05W~RAaR-w@k6$Y^M#|p)8+t+!%$COSX)EZiO)9Zj}Wa@uzHeQF)s6^+4s03s&Rq3?-6IbA+Tk8X>a<^xx+6sB#B~9?TJfuTvr3VaN=qujuN>+RyH|{GlcRP=9h`wv8b1?FZ&~~{T*-?x1ZiIXDYTv6@)Q}8}qf7k+v85{v2JRU`3xn_0Tn0YUDPwV90IZ0-uq8^X2iCaM=#NaxPJrY26i3l?QtGMUw*=l)*JCcpp)YwWh9t=$wY-o%F#^IM4uZc?h0~xMIZB;w{v$WR1OQ0Aw5rbl%AeP1~2;PQobA8<a~6!Gu{pjZGXz?NKYnk-fwmNR6foIRJRD6>RZ1GE87GftDwQ^>kUC!Kkk#W)6|PcCOsAfCADOOS#lvQWVg4oS68pBp5w8Ddj;I;|=^48s9>AJc^hkNO}&g_m$+xnWwiNc!@IC*nXZT4AhBkk*6%&9`*f>RVP~fbDJN>RyB`-Gx$v_CB$I;Ye?#owDz{GfE(`$dtE@#0Z}<AeCHc6l*5u8dtRpv<I$}*4dL3hvp@vhVD<VDwZcDK=zV=H@7Yeb0I|ghmIa=ZjnG9@5WA|r8DuFeLZx*1|4>~DGCaYPWR~Uupe?AKG(^*RM>QUz*Pke}6y45|=jD+FDmt#vnY0z_zb*DO(O%*QJF|$z^H&q5_(k-UMEW#@i+2<tXhA2>#(1b}ucydaC!nK86EqunF-ySs0Na)1t3Jw6<l*2|Gv<h^W1ulag-}Gvl_Bl999}sJG%zg6ho&(+DjfJz&y9IPUQ8mvkXI!9zY&`HN7?-f7=Bl9VJt(cwa+Ovo>irSzwBRpOHxo@DSmU7KM^wiBMmB2aG+#Akx$os0oRIf0WgbS0|&($lQNF(=9yHKqs(44fI$9uhVNi?h$MS<8nJFD(0aeX4mPuZiOAC0JOsnmo*%<Y?mhH6spm{M3lYT8XxQO6fhE57si!V(mBj>E{z5jPVgmv}*p4tSJEMRKg)!+kEfs8#qGdV(S%{(XuSf={%8uljHtTCuf)YF!J@7wW!{{IQ(}Lgv!0J$I5<ZZwU*TFA@Klz~WakJ6J}IQUy+)a3NgdJR%Ppm#CC0_+#Kv*D8T_?SuQ2sZn7qt}Xq#GYhpuC}*)@(vAda6PXsFB;)Hqa7K^Ir&0;~aQbpq5}g>+I2JC0^&VcCr)J2+;#sxp9-g(4v_wk=XBa>EvU1`eeTg|MxvGw|<VJM=>m*lK}Lh1_6#?cs+Iv<rTY49!G`n(GTy?@2#e8z|iSQeErPUqM_`mh5+}>>hOXAuWLmjyCwhPn&o<P6<7);aW0JD7*~)p)9V~v_~NmD2iZ-0br&75{N`Qa+{%zm4#?CWeKhct>`J`(1sO6lCTfi(3-;i3`q0Rlos0I-*sr?`kYOc@sI6^!jw1ukR0GvM$I~qzlBnoaKiCD+=w8Ub^fpW@ps?v7xQvR%W?HfkiqmbjFz(TKpRIeQ8{i;x%MGeUE`Y#Dx%?P-$S%PONmI;(Iy==;jKp@f7N1MloWbv(d{Q;O8{3RXL948=ClB*6{T!jpJP~V=WU7WIp2JX24iN2Sq{p8x&J>ts5MwD-7lzJ0KYL#i+g-z+Glpp=3$q%jVQV*0BCZdfEI_;=Cq?Yp>MHeIwV^a05bg-{WThPe^1qKEXTb}r9|SDu%sh<b*7~ya3G2(mD*PN+4r}3tihWMo!WLRmw-S--NQl000R`k7BZYH^UfREGiE($dw2KS$PcwbU}NWe)(KmZ*@2<9y0{+t!b$Fug~c=4K2Ri9V07skn9r^hn-2R1PdWEv;Dah?Jaa1y&Iq11H`!h;VpYArdm@5QV&}Y~{KKmku&Uv(yE%K`cb@TVkAvImDKq->6`BKN{bE7D-ZO|)t*O5=$$*$f<5ndfGpIc|dS(IoeU8R0?spw^-I}@%3B{}ny|jBl<(bO#8qlf>(ov_3=(P;}!(c+5e}ul&r1#{=)MJ9D49BF`@W$=p9!Isxz5i78@|AWGG*`b)CFS~bfWX7Ud5Sf;N`|-{CjzI4$2!dAZy5X5Lcl8Zvl+b@|Gm_5pQ>ecYY<AI>YrYgK*x=8_VcNrw<>7vTV1R>#Ze6n4s5JV-i@1DGKjXQ!pW%03oJ;If>}x-_So@?Yka1o>E}h2j^PV5Kq(f+-m4xs?SJ6{9GvaPpYe>q{I}Uf_RF6VYC*Hq8IOQJuopr`)>^#u1^aa~)NhH|94^!X_o>+%?@*`A*VfN{CQw#6Bj39TAV%7I7g{t1<hcAA<Dx^cX3(aefZt1n96^m>C9K|BEhE?%x0D%5RfR?~t`cmN>eqY0B0O>Y65kn26JT9S>tiB2gEc(hY1g&~awt|dcAn%MVg*4zga91zL_DBHaY7asE1s@9i<D{+vB4qy`B#j`)>G$109ZplMah8nWzj^f;?V8|&D0tr-OHz-6bHT-6w2vFo_I0|I%g7F7U%#H`%R}ix{OZu-TP1OJU!4yz12#|MQu5)F+wKM(?7A(KRj1*^kD*N0>#WnaYR_4Z(!2t+Qen5B9M7Eh6Y;}YNRs=J_w2qvoNqKiD<n!{J;_X%mcx;lm{z4XDCoo0Ty5JH5{a0mQ^j`ZEwgdDP<r1?1o@;rj;fj<YS*ljWlpSh>d?iDVHZ&6z@nz+8Qf-A@f}KPp{E&fc*TO5ps=M39lq5PlQu!S?T(*B$g>caiGe>blwK;KOwFMI~SZVHc$1ul)i1+P@oLk|33puM4wntrEL^C+k71fMB_Y?+M76WH5K2DM$?duAYB_@@Fu`C0*(@3ieu8(^j?Q0shHwpZg0tKc9{Fq^l^~JNis_Y_QWy@`x3$<4#hgU1!(=LKmR*ld#xr3@{jAHKR+FahSc^2I!gE?5*3?WO+%>U$xvoBp3z-%=sj-mlpIk#wfC<m8v*w@hsr_@sounjWi*^<ca4w!CcjYdg-dQO=+u`8x&gLQhntubmxXApw!yMCG!Qtmh0M*>GHHOJr~Zq}kIXvuk#yYy(tFBM8K+d0s?-wUipRr4@yau9UlP=AL2=$n;Bu^lT58XJ+G8crEdE%D|AxRjvt%WAi#sFD`N{0$BV*P(8v52VQKkG)Jqxst9Y1&mohgCq;}QlN-#gF~<hmv#Ke~r<E*oq@&{g|b;e?4lzm!S<r0P(~%-Ir3Fuj_7e9+{u_{oZ{9qZ)R!@sG2G9jPePvx2v%R_wQm9az8zlm={89-G#RS`W^?!wH49<zGD{dQ*xmk(Svi~bE|6#5S#Zf&oWx6xKrHT1VU8(`<tV(Op=V{gl`U=g}jf^{3QI4a|MN<lk-CzN%?PMhZEc+sZwv_GH@=b|n}6fP*#jIcp)Mc8Ee2f~M$@WBM9mVlx!(iQB9(ECjFAR6H<4(JuvW~tB~B`-^@<ucWoWS?A`S1R4v^=_C9$;hbZEmSxy6E6z%HfXP98S!fRmJm33M<55%iIXJOxs&hGWiqGaDkdT4y4!nC6W%<UrEv*BC1(ZQXyA5I)QF09$SnsjbKd>YCz$V@4N6Ui@WNVKe+1MT%nl4$QR$uMwQ|0@n`v^;4A6OX!^fm7aX^m%cnqv1v*sD({TZ*4>}bU~qXt_~uoM_dtHfe&N#muB((z?vLc%mE4N|A60HDo#w2pl7+H9B~ByoGq8&lCYZnmw`8`|m&`6@a|^!~Gq8*nkSss^2P8|B)8YU8uM@~|nScRHP%g}yR`C$DGf16uV8YBnliD#%S=M6?nj<q*q{n(dE~lF!<oTI4su{pNR>6rWMHl84c=hx5lE7J+#420GUJr|I0*h|=8(OArmwZ9ch^A39tC6NQAh?rvU0SUxRIZzc7SgohSNJ84Y)g$f8W1?eDmfIqt*9j*KKN|q>^BNr<x%5^{&HrPkS7s59`?r}9gi;RVpU!SRXjWM<-{&s!e=RbhY^4=jNGMu$ZxNJGcC5OhlcbVy7Njfk%>eci}3K~5pJ!604>jG-qNm);dq$lL(sgN8*GFh=1UZBnUU6hRAn?M;ZhyG19I3LDw9)5rk`aLHDzFx8ZF*ZKiJ&M<xH&X$fydu63xavv_IOFJ<DN+tnvg=7@GZ$lYh8o+NH+qMT-pri4gp5zgsgw_uq-pvu-PpirV6hi{WMNYgvcOQXG)xU92?vP==!wO}8Qxw$LwzaiWK1+dq5%~{2upX#u851sZFB3W<<unqX3Lf0DDq+=ASM(j_(l*;6y~Lx2-9WW11wk~vT30T1yj>9*!bU`39BCM@PMuoEXs&VI7l+)XIX;jMs4!R_^&wOD3chPBM+BSrOOmmLr+K1?pNxNaD-}J$+{|wm<-nl4z4pFl^F_7`c^_8?W+lJSic@xc#gsqd!D1P_On-<SSfNLz+XVdXD&HF6N`<9LWxJO>w(S^1IM$KWNkT|u(FKQh~J4v;7C;@)Y+>GVjjj47X!2JQquP!b-10_$V|q2RgW?;c7^cIpykg)GlBfnPFt?R@Y2$BkT=pVoePtbRn*@I0K4SDTmKRXVCIdA8KoUR0ZRO+ztnq6bj9`M#$D8w^%s6;M|BUGRdotfUyKYjS(=)*ox~PqwK;cItL$dfD1tuTGizZMdE+q+2Gv+r<TSX@U8Xr4RLwJyV_*`f+E$jjN;)Emt)Lr=tH!Az`ccM)z{xCeXzQL`y>K7?4Mo~!!?UbBa+8eGqS&P=fEg-YY3y9uR9p#;cw#!7hf(*DMO6xP?vjyJY8;Kuq8V8Z&+8VXWPxd;brFBCBinMp3aXw=e<}J$qyf?^3J7U@+Db;F<qB>54FiLI`kQ+So5Ik#z1iCjgBLkrbILdtjy@%#Q9(#Ee*pkDziI{)K>~57kUyFr4bjozezoJ#QOC9h9Tpb;Jkqk}=G)RgOtEZZ?fHq$8-XzGiCK7QdB1Hqv;e|;;j6@FHoS#5*z0oG*x=Fp9P)yK;O~}}Js7Pw@;`9wD>On1=9&Kw)8z!J;|}XDPr4JOB~A~U`pJKl*>s7~o#2V=-W51NNLcZ$fP^rpLu8q(BXjAxD+Bdp7WI9=*6W;GcJun0#C*utKhWI5S6nGz0Z3CAYxx#&$z(0(`T9ucAZagt<!Nk4d^3;KrL9cn?3EtS;w^au>MRcnB>8YGY%^{I;sw`;08g=rpbT5AxZ7+NbgtlA)&DsY5;VGvzBziK0F<6L%z$DtzLY5}4sJGZK%5{wgV{b0tq^=L1@aCzMA3v!yiMkxv?8AUVauZO#4W)3zE8r)A`k|M^$N-msHv|TnPog!Ydug%UEw&Gn|aEXmX>y~Tu18sg)<g4K*lr$AcaxjOzMa>6v&Wt3d{wl&H>a4C|q-1i$jHB>pLQ(lyHU9YF{g1X#^YN;&dW-qk`X<(?~7wE8N@r+M$Mc1eg`cG+$F}o5VV7kkyuyvnd3PTzzfX9Po*?r$<qx&%Czfa>ux~2jzyC$2X~|MH8H*e8D!{S$8746mrZK`qN7!03E3Ej|~k_SSrKeIN^jp32HcgMf;gWL{_n&ydwH}NF+Y+)4Lzcs=7Q)9q+RHcu{@Dv>me`vdyaaq2hc9dY9=8goV4`r9Bs>1!!^5F;bkd3`J7*0wRjioHNj4&JkDC`<u9LhPXOWyhV=!!#Bd$Pf9$JM(PWrM{v`s0+cD8Ft2-!2Z0%?*X^;YgdK&!h@!sRNtGO_fuqEGB-AG@R+o8j^$xXyuErC&@dmcvcUV0ZS%CqntO`DxIb_kUO21887Zdf~#wr@{^6YJ$a+h(mZa(2>2pondKE&F9YU!j1*F!uZg*5b(8=*LQY*0k^X-%tKqTm8o2!p>NAo|^v&F+jWc}9`E=mf>o)zW-KX~-;S<Y<6%<rAQ+24*1n10@Z$Tnsg3*l)`pd=Ud@#od2Fex=_5X>UDUNH&2X61-Lzxy4f~QYt9~5Vfu3IA<Tl+KrRpjU=}`o^yI%u5r1?SsDyRK}hd~z3y!g3Je%}LeJnj>sie+=*y0T@|yS5GqC+H2ikdOBOy-`-R+l+zN}teg5vr&+F*G!_1Z+*fXNLc>_M438$|2@SjTX#CwFHky!vz61opQXzbieG@DQKn@-b~q_4$K!T52_Nwy$&^8&JJ^JzZQW<7q`deura&Mg+|_VzU<y5TnnGN6QeejYHdSCv7)W=o8!?i%s_xJuje42TDD3Xrjl0@65z|N9JQCsWM^#_5cn72NHXLm~}vY^&?VXULxG9DLfm-X9{C83ghf-zX_@4U6>-bTqkIIX8C!k7VZoU?bH4#M37S6iP<BIXN?-x`*BZY%(D}W6cMk;I2dM*v1BSrw<o@4pp*WfQALTyDwjqN8m9;=9!y~W;e*B{8y#kyemSMSno?Pc0`r-J#^GZNptKsJ!1jm;@ka2qKrSGT2(%AVxMwT>x?>950sVdk<)4<<gc3O8iNqzNAR(HUPN)nB()~x+SkkN2Z8Oa|i9y~~u{xHkUop8DoA`k-53lTLf-+(g)Z2uM9qz<~ZUR+`E8Tbh$pDh(Mnx$2uA9#VO(SRpE=UDLe`o-vI9VKA5SSu5McHcIjg@<Ot)5Ui!lZlN@omX>0^vgIzwew*?vUKh+qa|p*8TVxtD&_GZTQM55u=iW33=)^`a()5RR&ZStJL2wT5nfcO}kqExVSx;R;PleT4*34T_Gb`Sd{OPM5>yeKn%eG%2c@UgkHp+pfnjcQ}b+8pd(b=F`!>VfsCXoD_nuwYnO9|zmE_rn!y@lAHFmvAdeZ=DRZh!ZXjl4!t*w+Zt-B#r^GZRD|!}>Th*aPhY64hX8<=~d3NRRYdbMy2`93F{z2y6ibvUA!36q>!Kz2zgXSl1z!#b6Y4fKiD;=x}8Cl=bG)f4#_@7GWFv}x*gj6pg80ja3jRjiW6Zk>%<9}nUVS%D-2vE>PnF+6~t`c)M4jPdl{wsVc9Gg%I*D5k)#~XVwP?7i}51;7wcE+w|$uDfD87Hl;6ku3_4QRa><0tva1W=&3geuwm{+X(|9H5Q;IW_8-0Pe=XA)}_=Thj8P2+`^<8nJ{CU`M~1oQ!FIKqAFIxMn8Vq$g-P6bsJ6ybbA;nb;>#4e=f(p3FYs)@7g2i^%&Y=v9FWJZ?_==-3dCB&#R*r%A4_W^13&MViAaiIce0pI)f3j@sv!z)v_8uG3e@*%RDh`MfP~67oWTbOB4hTJ9NsM@K92(6ToUKaJ3?iLs;;pZLo+ONCqq;nLXH_ae=5F+wY2{=uFM;pmM>4k4XMz6VnY=z$hw6^zV8^C`k?sBg7uN<W8<hEX+k5sH7w(ZUR=!l0i*nI;F*9U{b3)y)2Huc-)55+d`(e*BqCLT7o5Lsde+1bb%Yw#;6*P8r>yBAlS`(D@2BXeB<Z;1zyvi;R+oF96wsRL~V`P*Vr4lus>NtuB$dBsZm3xX!rTEvKB~L5eX)PUD3A$`wv(4mR>;zBzO!i}QtF^aks01&F1Bs3u36v}Zdlw?Cu}tin`Eh(DG^__@fjKXRavrwAaDo?x90CVGygB<PuQ1e}=UO{wI0x)|&=H%{{>L+$kgIN|0YU`y|gU5Q#`p^w&0M<L)KRS1yn*^|-eX<XkmPSh(~M}!X!?9SV?#IjhWXEThI!Q&Fmw%fhnBFz>i8p9d1`a0R{a%Pn!fE>aY_<3UsnNC2(-Mj*7J>}rAD>1EuT4^s8VskBTw_6&)9y4^6^7X^^@mCtQTJet6$bx68M7q9hg|ad@TSsA?uYqM{!L5G5Bd*NhxU|2Y+)Sl^^LKLoF~We0*VMRS;UJ}V8Y*uWM;|AWps0a2SGg)ZtdUGghIT-r5VJN~+D6i>tuhsxkm_cUaFN+5Sc^f=FXj1w3L8zb|IfV}5G4UPM<{^UcnhS{GxXIB;B@(t7j(LbMOCRrJIPXRL0E<#HAFa$2QwS1SR$K5!tfR!MOAWj|1`-)_noU=D`WPGS2w(wF2GvShVzW0LgzryNIQ6ulM#lukq5<omYYD%m)#oTx|2<L2d>np&qY`soEn$-W}Aa;wrQK#$EM1Ge1s|FL9HyZJo7oK)vIld4y}w`G5H3!dt^mP)Cqn>trsc+vCTtp!;)G!H!bltR$xTsznv~FViYYY7aTtHyy7hdL|AqKuom2oxUjjHp-8^+#Z$<B;5RT+9Nb&{;5=`~f&U!G=lfUvC7HWUP$%Ik$~)}6+I@zd2qj#qpsn<}xwjIBJ$Ar*kd7lG1U$T*9z6q>#wd@})MZKJpi55|8a~^YCuX}COUfiPWx~rqui1h_WD*RaZ+{nG0K{F4p>(Y7DbCq;5%gC>2vM#xU#-HPeoIC~b@7y#BLpfTrqFeaQ0!$yC=2cuI|=vjJrKnvbXpbrP%v1s-H#v^oZA7sge#fUWj0DyVOxTnq?K>e1692CY|N#Px3?>Kkhz_3NdcZuTY*{dzH|L+mEQ}NWRA?9fFT13@;`R;kGiZmCo-}HZ7|=DXGZhSP}`WCob;S|kfF99a-Hv3@X(t?(EEO*E*bFb1(tOEX%3o&fr5(-;yYdxlZaA_HS~MtoxyiKIY?R9zz!$vjNK@ucxTygri`^8fvkYMrS6q!La1`Cz@!qcwiVJ*t`i|CLb1~Psd?rf6`iY4wzoZ&PSOFgeYY16fDS-y@CXW})N;P`gJrQeL>xV9?4(zQ%TXlVAmU<4AkO`^tWDaT6bPs_AV?^l6QZPm<%VrM<;T3Y;CE+9A0KNywypFh!LZ4Epdy2zl-?IDfn`x<x1u<r!W*AE%#P{_VJFJSVQPj)$*XZS0Ev#AUtaS%{pX}?^jL~sW`+9+nP8#Do|D<=0<bY?%9h{)#f@M*1arM-uW+@w{=V&2u7_KZO#7AkGaL5zb<%?@20q)&UIgd_L_XkO@=k^(U^mF1+l5>hkWw%q!j8H=A-mk6p4eJLl&~T7ZB_+;39P;FiZ=L%nbVMM^KoQmh_PiWdl$pQu*UqOWIp^eHxr(8>`ikV`sg{Zo&<T+3=t>v#=IKvg_f6Vt+`Av<FIW6rC}E1OQSZL+z_7HJe<ZAQD7-Jjsk4$^B}+^>#d{Xd4Fvpc^9sKFVH~aX-%9<JiH7SFd}oV%UwTovc*2Tz+KTEX86V!KR}lQhX|vJ5DPUSY9$K^Ze$v2n51R>KWE-Pk<wIvt<ceOb<D?_bSryx0gh<%7wx8N<N-aNB?it&tN(8SoO3{Icnwdn*+vKvVzb6<KSS!G0lvJx)IhAZu6?QpZYX>xvv56-YBsb@1`|7q7(lnh0rbiYA|J&8!VNeqft(UKUtUtAUk~_9ImA5~m9IwVbh4E3q=(?)f^uKHoAe}4t91%j-Fp71LFJbTyAo7}@D1<5F<<JgBpfT%s7H^L@bC_m0qs?yNd_rm@{%0uS~Rltd&zCuX*M9zb5;>3Qpx=2d8y!pPB@DcLGdjKwzGDPdzVPMVF5-;$s8E*ynRM5(Z+`mK4V5`0U{EpP%!bUC2iwiKn@1lsluJLHVF!}z{+++5+_uNwF~mfbUIqobV})&oSHM(jign*<7NLJJi+FH!+^^sYHtW`|EnzF1$%*G@Fj9A?TVs<fELFB>k@tKg{nSb$lf!-fAe~(kr{Iq_Xbn0Wk0wb+qz^HLzeo~6=ZY92cAvifBd0UzDov2>K4q<ZdTy>Co}?6L|+b45JC}&<GC@`r@lyVId~Z3?1G^rNX5qP#?UKPbf;rVMq+P!!<fDDY$lbu&1M*HoDn1-jR{NUagNIqFcPvo{2ciqef|cVX;Xi{xsTr^Zr7r0qTW1M$5jc%NpH|g;0uCNfC~kwRl*Neeba8M8%UI-4#My!>dsi;*?E5GZZ_<*)}>{h_)PDqa|ouN;{-`DJndA=|MdJWuFpF(uYLrH#TUjIwA<$KE7fC~8ft1&Fob3BTxT_5BC7}x0=!$%HzT(SDcsmRj|vyIq8@Nc^eV!|%-w4cAOXonce4e`@<Am{9qM+>p?eTeKlVgapMga&R@%gSYya_$3xZPn5qf<@!(z-`r|xcNZfH>+au&RnnGjMKmzAoC6!~7pt~Ddg3xESUVv3gtPgRYc8B%2svUnfPV9zKI+MemlS;?9p+!NA;9e(bb7JQAn$V4wY8FLJ^cVv<@zcPate1Tm4Wk#2GX3+fBPO$^2G<BxAqsLlr39Tn5Z|U#niTgnm;kJ5O4m?Bl;YuiIgbK)$7yAkO-hdF2)%@vII8nK5HG!7&YjTPHoaUVf9AH9&sSVf_m`enNXulB~$T}qmImf5O;oKZ5aVR3tZ+q0W`%3ihujFwF$jGUU-sIz9_q)uJ$}nw^X#nw@=%JN+VHr)%ibI|tfYL_uiI*E&3WF#>=Gv(!c7fDovT3@QPF~;ajeDprI0tFt7BxNI2W!EkW`rZdpfBzTD?e_ar_Zr9|4!Ed4lABX5&x3=rZuTIL!5FmVuV24$*Q$DtJ68Kh^hi=^8K1M)d&5E(Ede<lQKOp#aW1daM}g15g@=CA}kPG2hg5Or;ymhLi$Z}bF7%j!xa_E_#y2fd*?dhvIFXwzV(~Yi}hJfp)UHP_jNqvt8EH<j58lL?`KlJW6Px`TYa7>)_^r0`R-df59+~t7hTA4plKgt<w!jR?Q$(-76!5~M+J^A)yyBa3odvs1cfBTlttCex_{YjxVRMvD#k;)!5NV2T!pXodcAad1amqdf6NdMGE-!8JqU^5I|kcpkh|6g4H0}#Z*hodO&V`1DfFH7WhsOw05nBiG4e{>Y{t<Kx0RS+AuZVW_d;?r|Akg^jlV=E{7=tNr-DfC5N)d^ZWdm)8TwG&^}IQFD1f5WT>Iqhg5Cg)IzCt`CHEwebSxp>KR&8b<*R=HK2|`oshE4vd8pQL5sIGREZORV%C4#VySj!{j2~-SbxRSPxC(N?D6JNRoNa!17-n$%t1^2Vrd#{_W>+E?MKY>$G0SX-W_RY|Uji}HlWdB=M`RMoRbax*EyiEULM$EixlKfz1Qb&MQg%h{C?+%SCpA%rzt9WTBUk+nDiMSnYl<UyBQ-%vFxOBsGuxGIpXV4yVv<_@end*!do{Vd@*39oHx4>db)XuyY^v?0!2juSmxbup*i)f366QGk<%U>~BcfAN;y2BBrIALT%MakQ*xBNHiP1G(SWmBMFJ#NZ{aA}&58r|2<Ot~oyMes`Hc>?X=Nma67R@RR5>R>O;HKor{`f-(zZ-m3ZAfW!<F;6Htz};Y;*gDu$c56N!6moSvN*mdtVZzzRmMu~QYzPrSPy)fENro38&QIlBRs?QuCEyZ<=uqWT0Qve0Pm-Zz{(uQp!DW%TuU(`XK&R4+C}Up`&{QPUnqHv>J9w>6`s&Vnn66aej3(5ggp&$jFW+kC0gXOT7}Ps%Q@XfcjjngCh^XYV$$#9u`nan#YC1*)~s*>s*&^GO*M=EP65x3mNb0+{WbhS=a)Mlmj}OYp(n>O1U@-H$W>u0{1Zf|(4qhTppg8y%r7Yd=9d+Q#s;LZ0w2>jM{Pu15~ldY8e{unQqYf)Rav^-glexEo~h{0Shz4HH^a^Iln92vmqD8ip^i;uxKs`JZ@UtW{da7*-ntQ8>_8bvk~vfM@O2}2IG^0Bg@)Y<Bi>@$uMs;q<Bc<u7;{9~z<84aC@~dr0RZd2@XRf(x)F}0z!d(^n+sdiP??`v*@~!7HP9E)slt76wkB<Yp)s-hN277AWd^C&U<Ka2)GKX|q-t>9=<2Fv=oaJl?o|?u<X#cR!v?zAqp9^VK~%5Sm#B5dU6lQb8orw^x}3<!YH;h97Fp*eEs;Wtec2e46{%rQ88pplB}@>G9(Lyj+zZEQ#rGuX1MNaYYDuFs!hx)P(ekd{t2z-yA3&hAI97~iwfss2|3*(Xp`A8n-r?;xUOy+GaO)=L-!|s}Xb|2Ia~5)5_^BZlO!-aM01GeWXU2a0e)!U$&>wp8t`#BKxs!>4st_s=t0A*CkOL2#ojEjpRA2~i03O5%G<H@~)Oi_AE$4!T#Tbxh#YAv^E5Ux!uUXE?&IQ?Xu`DI0-Zk5d0j8TOD_rty1Ls+?NqIrPed}<6j3O<fkaD2W0NFB6gVrEKFQg#h2@8rG$31!_nVM`N;(NmO3aQ4FAao-JQd1G5AyO-v-MRH*R!mAO7#E)cg$(c2Fb!`odSOM$VuLYnA$jj6*Lho(2F{`KP-W)l>tMhTG6+_fqY<*TaJBhI70oZoRoHEjXo9{Ze3tU9hYizbSyM3yrW_l|tAAH#T@x7wETq{$qp-+|J1i%YgsI<}y2NL#i3(sRT)X*;jJ<ylx{f5UItG>V*Aa@1rA2=>3Hdnx?U4^10cBIno_;!O^5NzCq4+u2Okl`JDpSZAh;)y&@5Va&m?J^)(tc_WoRiUIqfr~@whd3Mn&R0xgOVE$PY&S6AuF+Y`iq*Is~tO_Nl}Bx7$Au7u(fKXO{2Cs=H|*T1PB(;Z^<(2KcdglnY9vR3Hh*)?e5x=1}K9B0q;)ShZTb}{vu}WtL+Q^sc<fs+dCAGohny`R0Z@Ib&LIdj8kTy#<$0E`oXEYWYPp<DD`!ila({|8}^r6?lH%g8((DmOW0U8Bs%u@rw{r8m%pa5S`t;ul0bc!0*@=Hff0?pO-X_JmDRf-EvSE=s4%WyD@E5D9?@Q2-Z8Fm=*0QgS-_;>HC89z2VfeL<sV!?ja+IeDc?wqL@q@|E-5l9d@R#JfJEwapN(<7pYI5B6-|-dur(?nLS1W&Tt%~t?tVd*J2&En-hAuoIHFt?=p>Ql^HXHuJ{9H$NE41{&Q-P%sQ{dke&D^@0F-c5540slIZlsow7v$3;9k5X$zHGt=rL0ZDvDMrawe!>%(0nm9qd)w=s%T$Tue>P(RcwROkSVV^p{5oQ$Xq{^;i{x3vI+Cp6!(b9_4CG^v$Z@HxwwvNX;mM$ClM$@Y!=cu3cVX75c71fI^Xk?V(5tL@FjR+@FB@2~kiOy6vh%tZLhGm6d)Wes7Tmb~RRX)xz>Cn$%zVo<R=OmyxdtIs>ET!1Ome;^I{|v<eFewrW!gB~e+p9oH9NFkX>TuVc-pqLYXR0BKYE%~EYDMc)Msd7x+ie@zO8$Z*Sn7uj1DkcLX$7jEAs{4v4SzepF+_<nBrq0Fct<yYp?W-f>ihg(X?s|eyr5ib3jVW`NFWm&ox9zha$sg6=4GCKtmBZS!^^X^9Q@o6SFIp$=QKu?*86o}X*q(hd?-9E4=>`9MU!0XqeT);;?rjwFKE3L_d;tePTj^1>SUXaUXn<aF`F{=VDOT&Q!xhIhb=$HeCzQ&o&;_+Y>_-4=Muqa3(Uu_-%&p0rqqD8D>U`$b<BwBR?QKqC7tJIJ<SGA)36|IVp6u)1T1PqtiEs;o<s7SE$i?Z+Ux#F)hFG{flzjXIl5TmK4*yVAxiW!I?Jmd6Ake4J4R-Vn4V203ZW}Bv?obxuBC!g0)!Gxiw3|Og8YJb$mh7K|)@KA2)KOSrEfVWpiy&7_q0)K}B07y=_-KG{T1Lqs70Ug_mJO@ciy8K`7kuVBj2Mqp=;|mM%mK4;GZD{D{n*k87=veI!8gaSAL)cbFOzCBrm*67u(tW3;v5GUQ<lLkkmW?2mz2%*}B49;75w#G{DVgWi?{|9wlgL>l1Ae|ZnF<tL{kB*mBu@VF6Ep6LmQ75&U|q!ujgJY9nlrF`4R2vd%Oc3LOjp7z2({5M2*QM*)W*R`m6E2=KIS_7kvV&EX;XzPHX(9Azzl3G@bryr-(}fBb6xddcUE(Guc4H6&yt8H5^>JudAVqKcQGJ%E|382!~uNNEoG~nf2wROkN}3BA5bRfO+B<l9?vM@T(a$%iZR=D+JB)3b!$lik8mpHI})#8UMHS_CCH2wpM&4wfx6*|+;3R-O0HFfv6`?S6MtL+OR;hjd)~cXnfXg%8_V~BB>oGXR@sjLGziB8<NKHwF~`Rt{^pgE4pKwOPZ1=H?xHmd;2t7eTYnX^`KY3?qpDp>L~>yqpc!DbVc#BN!OtmlYVfFL=2dx}z&QN`L-t5r!g{@bezX~#Bb(ZSb#22sHK!S}(e%t2jK`fvqS8{2wmL6RMcL82;*JJuqb_mmVurd%bxxyTb+%TgP#3`MZ2QztM&>MYAd#>pY3S=!=P4pQpIW(@w-0|Al)`{clQeP2m>JdD>dDOtu3k!7YzvW8D$|Y0Y#Ti$yc5*eZz;bp;`_H-zkdp}hpXac+8=D(f@4^BHqZT&CnDbePVY|HGoGzjI9S!f6B!!-0f55_c^`Y>b^(J!MJ?Q5$S_&dg9pTG3o`cPi_n2*|GuB~r9&1;TWz}w`rtLngT9o9%yW{E!S3z=zT;f@#!YU+NdyMYwcw6cJbQ#2i1x8+C2xW$NG)7Ch<L;Hs=%Kk1OowR4<JQZj6QQJ-WPigeY?IMjDD#qQ>#A*!yqi`jA>nZ*u6dPzx{H7DhqqlM!Rt!h=wz2jbYbI5*DZZ1(gzoOK{38O#g@4?x3x1Q;9;+i@B{iiJog6u_SL%ZrbkP=t;URqF`i8@1yUG-C+NBIZKSNCKCnCuMjklmk3Un-cB0iAN#h)_g+Bixi$kLkWOixzn+Z()=_**enMniUEo5SIw%S-Ph=tRH!Dc6{Q&)I3Gd>J#GH%8AD+bp<~fl?DCDD&5X%*)7!202e2KeC`+;JRor#DE)hLj_3FbcJH0KIIg(v)jEaJD=8Z|jX9&J&UePq$PPc9W4kHPAueUG*VZn?he<5KAb`Z5OMa<o~BAcU&*nx5HJvk)H;(XN;2?S>umUlUCVUCV<Y44mhtl(nQCmcal+tq|x_YG<mryI9?&E31Oj2uQ4qy_ujfS{Z3fnpxGPz*4dmB-YK&l=H?|c}7CThlBuK5K0XLXmrW&4uRmp7tEC1K9-fz3*IAjz|CRS2kN3$Pt%`}HB>?WC&E=KJEB5Y{CQ8s*hn;wRci~>H=Q}4%j!&vl*_LqDM=2D3xJ|o2B21x=Vqc=IFP@m=;7a%$JiDp=%3h};@B{W#h^GQsw^tKtIkos^P6SQMI(B`C1cy3hs9*eC`Pkd>C^c2oOMmK``uU>DTPJ~MRM|mTkukCQT2a8bW>Oh7P;mVQ_r_oDR(>1d3M}tT3VoD_$C8nrMmhz<e7YL1}S>%nNJGsX4GdW;PH;hK*wE9xKXPX@9@Ey0RsoqRjh)oG6<khNv1$fT&^3MSpe(pZ-51=gI|34Cz=Kzh2teYPZ$X-Zq*;0pftT|hO8SlxEO6ah@t}<FNtS7iB)7atFGEJ8*A4U%03AMFi<;6z_x)cetO7Ah5(rd2!XCR@iaCeCR)rt%*TsoTV{Ld>}saDXzdW{MZ-KtO=8rg2+J5MDKh6W?|TtX>vaB5Kb%s#AWTx+UEF{lT`CRn*&HSTuC%uo0@=YcEp2#B0?`&)Fp-1a0iNZuRdH&RX)bXUq6Q$13F^C_LR5&2`_$FgAG||bo~hAnU!TUP`eR#2s<B+Ouo)-CQSBH>9IghO&-M+c1sS(OKNg#=-24>A4JA=Hy|}_yJU|w2i9*7CvvkC%mb9usQM`M84-q!enG8b5MncH+JbtE*kYi79$Y!rG=nyTT_MVJgu?VpOp&w2(2Q2X4zyp*RnN0&oQ6wpj@Y&yl`liO~L*57gUzTL0tv%X1@FHlPR&`&oXk^B4sQAO8=&j6qzAh=P(Zi9P!QD*P(@@N=`0r%gW^Awo*&(oXzTEJIGt!koIIV4|MnncE0(AV29hdHT(*{2cl5k~~(L*k}xGzxM@52B9s!oF;1*RH|CW;TJEXd)J1X86?&mD5UkRZ2{3~&8_g6gp|4KfI0=t@sZs&)SoBelm8d>c9+8WR>X!G^W1h{Nne)N*?x<&M)s!W@GOH$!{=j3LcXJ#MnZJbTRSiO1Pgxfm7};oxVz{+wMT4$_e%fsqu>t;-fPwg~%V(xd{(#kHff6=GfJg3|&Be3T@VR@*~cTm%^bM}m#?soNsIUQtkG$bit)8na;*k|E%#(Mu_hl8K-BRii+Y<x~M4x@Lx6d$`z5uX(gU{@Gbi`s0$S<LAsrgsfGg=4u?}%!!a;4;<7U?5>&7IJGwMQuAa6wr${H=HbL4CE-ym5IuWa58|ayd!S#_ZD77YQ*vDEEyFt81+WJ~m{Ps&V577}y~l2V9S(yiE(CiPv0F&4tld*FJTpjRtJ^FjNK)UQHn|0<ulbw^_^c>xq)!qxI8TgOe%WGh>?JRy#H4nu`#<M!-Xz%d$3;(;K*;>ZK<kf(Cm8;y37<T6{ZcO<$u7IVC_>0uo|gfzJlN>4aak-qmTF_xlqpIi6Xv|-4F#{t+sot0f$F=GnN_{dV0SI(O2AEhSIa((6Y<?HVG2cmSNX2sKtlvRE|Et?(%x}B=T*UyyRBcUKzmVYHT_5bKo5HmVjX_7ltD|4%FV$Mb~0D7rQ>=mo!XL852r=$+ki*>%t7j@$weuu0jKvZRF4+4x$s^Lf%d5v#3H>38&>F)?_aelU*T$i9rj9%E5>T%5TVhQ_jx@<T3@rRDAx$hNmVUwJ0V<GxF^B%2euc0i-ym2D#!33$Xa(!z>5x^oxz`Mk5oXhe4aZ(7_pg)h5)-)J~cf?$S@M>V`SKe3o{)^k(Jg{HeFO}b;CZ6<wZ(r1ofUVS3G$omTO`%-lL|H$*~nxsJd~iO8oeXtvV%sbUhf9y4z2jLGZ@S-rmCW@DGC}nBV(}Z9i!v_Vm0*sh>h9w&(4e3jr2bqd`kpHFvLlVxL>CIB6PP{pEhSh~WwDLmWRzuur7gfFnQXTWJ6~2fidLO~fF_FDd7D=wB&BUXJb7by}mQGT*#&mP5}Af7SAlC31hnf}Xo<NIJS`aAdcm<yFq`Y)vYukObNw0k6xrXn}Y2cvIU{)Tpq<qydgJ{i(Bc)?v%<f|nI7YF4W@XTitsOY1dn<D-BtKPB)qnJ95wV&t4S`$z5G%xy-M|IB1k0Yihk-a$E3823(S_azp}&5w_&JYr+PLYBH9^B@WQ>9~BJq8_%Gq{)O%eh`UPj&rkOtb{n<B6u2B{2N3BUs=_vPo}o3+5%$cWgZHdY^$PMPCWG9p5m@eztS{2>?R!6!V1hSz-Z9JzsOa6bxgT!>ugzr-$ITW9j5mbMK*B4e&DHE+L1Emn#u3S4pae$b&AR?`VmpBP?Rl&n~VME-amWoeVf>8=~F%Q=tzqkc@@p;94U4tZ8EH+CCXe@?B=#H1e(+R&oduE0*7zaiH6x${2$sU$K%VZ{6qgAgM~;wKi|ijM&AY8pbt2MK(jP7y&|Cu?4?bSxI;_923gjdf~=K_=5t6ObMhA3c1e$b)}Ij17yl#?t_+97b!2sOE2IP&90;aIt@FVsLszPADjdQ<%Xk5u0#x~8a$&kX9u45}TGzh1=dP|C1(v*Nb0|fu0|MQML&Q)4^_6!jU9XQwgTIu4AU27S0lxZQ-geT$kY|MU)c^<TgSaIYPK3FfCHh$}UjUgu7YUktcGuYK7%|Rva>?akM>Cxj6#N9OgBy+$T2UXO^pd*W1}zYX+bB=Sl@Y)qWn5Stuy#R^!2BEwXxnb6nTljo!Z)cUqw;6tbM>rN%&^3VSu&u2R`J{b9?J1o4m%Bc$~~FS18@?7`AZ#*(skHYxH0(1*p95B4IilJP0wgh%s)Z`G1_h=l0=-r$ZYuvYCr7!p+ArtsfMO~2Nk3X{yq^r!WKiyMbaHG5eR?)!sWxof)K3+NIEPV%diFuumf!xTQ4utqv(`yRoeUKN@ZUeW;f&$cWbAA%N4l*i!FuiGPHUqXWhu<S-YujK4m9CpgafsKYtp18bX6AZhOQthJ&CC-#%-0X(oRXq(pO}+c(IK7Jrw_+{+GGFVjgt0hk3)snX+QWJ3~SvkC`deRxzm)MG>?EjhgdCY1}~C1Xt{geEc`$nn4mTxoPdSZ=zj+&zr>Tvr&oSP-{FhyW);kHq04TqXebY9*aBO$mr4ltzCR%I0jc@{=G_iHJ-i&iO2qoY$Na+8-KGEStlbJiQp(YPYq2H%k8h8@aBYsBfK}^W}!ca_S_UEc)dv!2Dt(L(sC3q}L?qQzPuBvPMR&P-?K^*}ZDHnL0d)%#Ehc&`Q?$Wz1)+siKCS{9EQMk;r-3J{&1<XHMSyTiZutI)2!&ONdK@V6<ek`RAPzPaH;`Z?^1Qdp=Kf@6PY&OiFgTwJ6vzkQtSAqXsiMU~K%dPzwBprSkkiPZtKi5d(70mgJbCO`T|7>K+O|ST3uccCPFEAz}?S_0IbFIuv}O-+zSYBUa~Gu`Pz0u)FF?DIcQSWAlO7Zp5E?H_bIvPl5H;4+W{}w%pmoju)dBOx{SOjZv2+b6&6)bsVGNk!qyEl@fCoS0Em`Yk^ZOhmS+zF~RLp)LA38L2~Y(yCMc^!4`!7C`Dd3DmjxSv`^q>X!+4C`VsOq=A5-D)&!02CgE$y88S`BLKf})&rnbF6cRVrqm@NK98UN^TjoCK3&_2@5?25_S*9T=61w!EJst^j#vy3$1V<Wk6JbJS-i;(ri}RTN^?bAeUfgrjU+p$n=1M%xC0Rd7xF3W)Q9A~AuHps2Z^PO{vbCWvE|3%}0-1dXP0+^*K-_|GKD9Ycz4!i{I#y;hKnHqc>#Ke5AH_n*#S|v7p#q#Zf)N-RzPdS{f>5&SnZ$qxF>mo-o_-u;(7zhm%21bWH4C_TLTC*&%Pd8B4KU)0wb#b|dP)P#Z`@@BMXWyz9?^7j{6yXbR2c+{0v#_#&`yS`4G8!k6eEmVAV<*UFcLj0V2|B~VbgW3qb#|7&*lgi4>P)6TP$tKp!@#$W<W%Cckh&>2?=T4zDpe7i$}rL1_bK@?E=~YCjRW}DbrAG*KIQ5*M(PW5gw0cEvq_E8HM#jYkjqLjhz;EFjR`Uf-9CUU})4Q)G1k*3yc-PrYfyE=evZR8+n8G#R)bR_TmH|o>29y$79;Zr>en>>Nh-Kp~{(v3^U<{pUUHDCK>^;u{HBtc4IoMd8&%y2Nw+l0#(*ztjI!xU!V*G(qte9O=exZAZJt4s2|jeE+ciDtV@%1+%N$?R80@wPZQB_L<YxbD|o<6twkuqoDZ4psA*Zq!q8+Od`$Z=2!q+G(!hs7pi8@llLqKQEe5^^5LQ9Uv0=di1x2fsWKpn`L?8>4Nj_m(Qg=Br81%3g(0fo8Q8QeCKp+qZWRkdC*XyBqD(1n~(zJJIYh63iG}IA?XE-X}qp40<m191L0O5dQB0@w(0tKFsbYQ55Y*>o-{XX86@PD_hM+x$_%R~|Mc-v93Kq=(ziwvV@@N@4Mds=l&e?4Rg?skOOJ@t3)#SMFO4+zIaF(p!A0D-ZF2Be`u8l;0T*60u%y@I}Ad-KoW6uH*g=mJA)4bDt_7_GI+gZS+n1%=<M1qRuLRV@eVee+r~c77Z(wk4#k3xnhOY+?<cc2=WTEdtLcy8~Y52~>P~x--KZ0p6FFv8$~sVo{v6Mgx#kT0KdqtcbIl-4a$y5X+$iDN#`Ddx$urv`7|$5m>+h314hC-zEI`tZSdU$5!K^^9QLow;zp=lX0YDAU=NQqgOLd)->xhlB4r1<8s9ZvEJQ#PsWL%&sfrv{*XV9K6y+3UBuBi_dQcOCH=_%Pn^!~3?KdaUbu7mdoq6HQJ|y}{wSeyI+ot9;yUtkA7}UMg^*IotjzWc5?tCwh4K_RdDwRJXt|7#sNZzaHTh?OPD*|=%Ab&5GIWy)$9DnaoYG_-&vK}YQ#mY=WilqPTMRG^7<hP8?z53GwT==sXEVGQPy?-p-l0K*^r6Fce5}GmT_0$Dz!nCUN2$ZZvg&@+j~W4CVgf?N<)fOI!)cd#TF#4jsaC7$^syJ0iwp@4$D*K0$WGLUMzkDAAtVqI5EC-V?ow6;o3^5|3Q`BFBlkP=hdZyDNJ`~p&Zx>AW{ORt(*v!T%3^Chy`!qTRINsT$Y9e)<?PhhBY{C=VgB%EJ4P&8inGx5fkc9mDKrZewx0Y1vTDVJvJ@<4)mCd(+wNxVqgs{&5r)CV<$^<}ORXP_g~4DjRYQV;kwE|)j^si?+p1$RMP4mpzk9&8(CowY=xETesG90W_Gt@WV+*mUwJa7NwN_MBmR&MJ*~wC&!2=6p)F5pG0fDLjfGT8J#icfQ;D9HV3X%zR^6{=SXJJCje5#c(8)_d^b;6`phfr-BhjyTtJ}N~LorDtlHt_I0>MURvp~%XF0?(#*=rIC2=mGaC;L}~;Ltude6ad{Lk2VX)nScu(O0FU_2V-MiKnDEX1s;F^IDlwlf$t$0!3CP<4A20KBicj+l+fk@F3>8r^n~^k`oT;JfeMAP2p;5$F%)Qnt|Vbi9|+M7FhGL(#}6hm2msJ7Oj-xHs;H_mKMeQz%Hd-PE*>3RiT*5>Nu)q#3ew^%lK3PR%A}R~CIku-F5#q7nLLV{L|`<z2&Mc~Vvw{%M&gq*(uS|wX~Tam(o8<|3LzoF2tN7|HudQu=da~+kKN8WC!fV=gTp2X9i_6J-@*A4`ZoqAV^aC;{ya|VI<o0G_)VjuPa_Z%*e^op@pX(XtDF9we2&(i63%ZJt91G(d_6l(8lCeB<v)MXQJ?j_=-hkG$?5K-Y}(G}(}o=<{B{escz^yeLi)4a#rHS=z4Z1MyE{U8;UCUPp?jB8PUtvJIwOqVa>||>78F{@8Jf~v_EQL_gOff;{ojO?!v2PnzBt<{<;ucEk2A`-kwkbi5l&MXAR~d*?8SyJcu2V_!kkF^F$*#sb?C^<sn<Ge-(uDV9Oo6Ela?Q4<`09jold9IB9?Q}<maeJB<hA-^}*dU(Xm+;Evy@iwH8~D7_)4t=IYV3_zY!ML0Q{6ov3jSMgv<@7|i_ae3itL*Y6ih{ehKOk!)l(#4yoFftGt;Ka{1z^1ijH3+YWzO(YL}&Ho&JFpRW1Z~!qO5t;CW0|*j+05MSk1PUS%rs!I>>A9BAHGJ=9q|$XvGE#>w#`&b96H4e#r~LRXrE~~;Hh_qLK)tDqQ?}2i4&#hZXa95#LKi>6eix^M)V=IS-Ge{r|C<uhj_-R?`6QL^UVKgc#VGxqLpka5>C%lb4a1Ro+KQ0|w@l*SiqtmR(Py)Wr*2eSvQN#(J{i?DgM%p$5j<h3IG`v=ZFXZ(O0x*0dXi{BigZbW<735D9(<B#jnMV8@s7>LC_>3DARN<yqj>}&ky>+GZUUx(?mot~e&a5`*|14Ef7x(C%I~5-eGc|C#q1qRk1qSLSQoV9wbHWO!rEYMg;b4=3^UJ31Vm&a0zarg0yl6Fp%5eFS2g$<x_^iW9}*Z$m^3g|RaIP7A2p+X!V}n;G^`JE-AdXE&#Ah1PHjITsJN`@0`*i;Cd!qnwK8L@bNnn@YZO_oBo_WvHIz3Wd}#MehC<x!-#|&&_dFf!d=Ie+2Auy$)vYz5I;4gt@{FO|86l<i-E$EfYdx1hRlTPe@0D4tAp^Gmt`*b}!olr8?m0KC6(5%2`LAc-UfXlt7ph~W3my2bQX^d@lI)a9rDX|b(PjT7)Z6_7cvc&qzgj?_i0-X5!JuNQMG6@%?3>`;DsyphL3K1B6!S5S=UmTrvVprBLb9!xx2isX00~LtK?<c#0xc9sqmvPfWJ2i*g+Aq-d;af9NsP#Tk{5Y*)W0Pf$6W`*!%0{|aS;lQK#POyCefeQ;tz)7nWz?0qTr5E15?<icI-E-HSy5Sy4D$qD+klLANF4Dvk52l8EvLa%p|TB7AI{e0->2Vs_po@70(|&*fY@XjQVGv^4)|`_O=>Y3;&U4lD5Tuc_97F%P{8M_c9Xqv4@8Q7Z1}1Gl`ovK-iI93~SAJ|5~U<`e9>UZ#TYW{nfQLo^!GZzF!R8bNGJQH6hGC8Wv)jDQc412XRaO*MPWTt!<tTqTvU1)G?JfG?#N`t^H`Q#YQaH!y4!yeRX72(Ym(qUF>9bU8N6(i=FdM?+=DwiN_WD);80p0b8Sru+;|xQ@k7N81sXK#V+$dm|3H(Ms3}QBD;7xYvENj9O3NgG-K-IEaBm}BBGi}d{(jLz@Zu)wUI?a78M7Th{~YmDREQ{X3|lKT#JqB!_&OXVH7EqD5^s?GM!AEf$0b5bT5D0nHT#b={Xi=lr_A$`^lRMw&s4!kcNtlW(JAw@Bn$(u*=Vz0d|w%VnNkRBtel{UwyHdbuF9?^dapOeQ{A1DA<ArMX9s$acDTI3e-R&UUnEhsz{DmZjzRC8CfOl8?cV70N7@esWpSa)7)rd8vDE?!a7)nj;1a@ti6l6I=b1R9;_MUL%Jp2cZ@m~-~GJasdw~RMHeE|)3jgExhI=q>R3zfbv*yL)nhhNu!uD@PNG^pG-_xy*=I|a2x4I!7D2EKnvUqDn=w9gcsr^{i`2?FRpLQF3z@@_a$d-YsL)OUvkKHi#kV1Re9e%u5zcS#eQcw<ru81nB3qe1vIy03Vx6Nfeh6cM9{nTz9*)IhTRI~Dxh2a7ec_uFeD0ycARz8c_W04~@nkZv{ayNmv4S`g%Dl(h5+?i6!O1tAwPv2uXkNbQ4$^l#;X38{6Fw@P`&DPhxFKWxx0kXng$_HTByTp<H}A20w!lc!zxk3VQMX9L<9WzJh;i3KS1XS9Db2|2^9QZ*sPtHRsSyAG004tP02mxNB$9}O(O@Ww@<`Hr6aq++36BH`W2JyZh{!0KVHv}afdCl-1p_cM4FK91>4_FFx!mCVt!ShhFB~=EJ0zsU$IvgBop<=Kk*B<kk@Oy!Y8-2QBdXgZ#u_lc*g*wzz-qOzLz^t}YgJ`0{EEEjkJ7NcX>`#qKl1}dA?Tn9Qc5DPDmjuEkFRxYVh%KfEYucVp9kRQ96f@~feU$T7!8o90(Qojd9jErs6HDebJI2kPlQOKhx`&@z)+oZY0tom_Vw=;&<2QiH86vQ;~l|20o6T9{>OH=BgjVW7DD1ch?C7>8J<(r+a*y8aq_8+L!^HB;s-(mw$HDOe<l{&<n9Xae7hgJ`?f`g3uK24S{0pL&rWL<yR_mfI-8QhVRIxRDpW0SlYzBR4|+#s2qpn~$y4*LONZ|iNis)=35|{U;PfCfO;>fl;z2E^90e3$MsO%bOr_9|&)04U<Xa1gfI<;BQPU7pY3)HAHJ=DO)PFM%f6;`8sgD(sv>EFN!yYklnDwnjih;uX7pSY_-MDoqI~v2f?J4!M%H;G({%$EKB~KftUWw72vnqktsGdv}fO`u*rTrwURKyz*&`>=<IFB9Tklj<6BAy%v{?5ief8mkse>o54E@G+Z4y<?8xi+I127^sd+E*t*15Q9RHOM0+C0Cpzt$)5GEf7-!UKF*-xWQmQupR*|_ALhjU5>=91B!i712G=BO+1Ow#l~ej+cgEDjJ|wbz=qdSwaTO(chz`+f^VbSAp}cjAr~mycSeQ)Ma517EfJUL@tlIU^iz_sUy0^ECKRY{3h2*VkUC<N7Pj}8-H)5zU|>6C8#~MvxBxI|<@Cqeniz<jb!EPEC1pll(G`eU1KTy10aCxwkK>9X*8g?nj3`rSg@E!L2<~+aJ#KybS_h`AzC+Pj+@gMXs)~Z-aCj<NYSUL@YZ~2xjPrCh4GNy750KL9KXbIDumX#8O%I(_8#Axis8lH&yP@4Rg)}t9JFrnr)}iZSLdg~YgTn=}pbRv1*?_U{o5EJ$gp<q>h4D_ZH*lU4rZ^KIcR6UuuArZ?j|RvwdMlnm-&`Kv!5%ndX!YPbk>ovFPC{hP3F7j%&=-`Rydn{+pEkZQ2S+TdlUGMEl}s8CtluUI7d$OK{d`yYd@gBbly5`jMhLPlW&Y_a@BH1xz?rmOzG0foeI}Y&pL=|P)HmNVgxNZ(pbW@D*2G~&)}`27qj1w(m*>DQV3)#l@(hn!*W;MV7SuWB)q<dx{RuL%td=!w53tF?EY=B+3VLjbwAS=XSn$ua5+U=w-ls-FTF%nF-#E(Qzy}y96}hUo3Ch(S0`a0glyfl-=&oU7PYeZj8DU}sEvO-LwNypPQ&QDzKY?u~exT)QQ-!EGR4+~MQ;2G|a#YH}3I3m<HdO_f#k_ojr5EC8B50rCO#`929wT<d`%%UbEvIkn*aK95Mc7~;=-E|UsRH7P8|5rOO)s-kAmZ{28xD*NQT+sTozj(wj9cQkVIf?ir*@7L`M(r$NY+5YY%+Ccptj<7YjNt_7ofDxR;H+7zmcoQLy6pKQ8)B4rq(?BqvmZy{+d;aBGVxg<-Q^Vuzt)&h;|)h-^6C27v7f(jb;0@@=d^=L_<SmRC!2K7=gJA%nDhvIh~oc+-M3a$w&dZ*eT$^EOwik9A?lFo`psXnu^9>;w_8<i34`<8f{O_vu5NlKM7YmNToq6PHBa@#f|qC!jA4kQmww#r^ZTgVHN~wy}(+E|Nk|LQCYdg<cKR|ms;=gpJJlR{)S{60+dWxFmxq1snheZz}TIksQiqo%`o%wTTGwTV_7Rs#9ReUPjG9Mt|?J-31f|kgz`@j?)r&dphLhThDX)UW&|k0V$ID3QRW|DD`+Qt-NfLZ5^$ibf+4_*C&YEcC^6$ZZ4e5IJ`nfamPzpMZ~Bs^O=L6C0rnaJ!BPsw%2g~bzK+V%Mj`8a7CDJ~=?58Q_|8=$ImgM8<2e2me2G13duDBNB)HMx+gUL5G>QVkKTqay)wFq!pk|<}w0ZuAsO-Vdz6{HpT>|s!CeB3kn@8!<xH|T%w;?bU^5^xRp?^cPp>aVJRq5?oHL?8;uh^%Smq-q1l70bLw$+!$Y71Mqt}WJGyA+)~lToyg-~>|Zt}2F%`ug^*Sa)s~?Z7el+hzkFRdU?C1L+<idL-L4Lpic+eluKO$q_#oV3dk$)0J~v-*h0kqNh__{B*vgdJd$^bcWN1l?ruN13U3gTWhS?CpCB0&Ta3O7$fA;lrXpw>8ENT6)O{LnJj;lJWCa&7}I@ER+s#N#A<52DErhWht<9|0`3EBA*u#Wz%^%hSD)<i7I=Y7*%a|}Ck`%kHA$K1h;(V>^%?t$RiY#14i4BWg9V9aFzAdf^{&x!IGJV79TtFd3I>Y1acbv$X@B)X9E7d16=V0$nF>b3TzbW-d%*@l<m3m6y8=?dGM}87QHMb+v3tAX?R!kJmz~#C{Tf`NB$$qs`wxHwVqU>cBWw}{E^)oe6{9Ku(Jvu(b;$mV3HBh{b@s)qa9qQ^T6w{fR=Pmr#F)V=V#JBAYzR6>{(K@lLVM)`$O)w1Q#KFOJheEH_?i|lIRFdkDae%RSi7RG$>3o(TFD)p1X-7?b{j%$P+lauatj-Xb0Lw^Y%NXMO^yvk6<J88$e;+QexEr|+9d6|mu?`6(ASu7`s|13#1SmKwB0i4W`>d+_TabyCdjz{Rfqvm3N5W5wH|J3^^um6+W~<%pB17V+8}VO5xtlI5Fe5MaUDx|62wKVEtk&5>OXSa{>4u&Wg3iyP_47|2^0_gUJwGMLts3UcTSM3*LEsk7jRhxAOp4S@;c$BU%{UaO;;O3i>JZ5v-#GV{aBHPV4_*qy)3i*u}0WgkbZ;74NU=_l<z0mZ&v%Gy-s%-opai4!jV%1S^t6MaT$m_)Kjox7dECi9q*LFJ|d;|4pWvOU(edKAf>tWS#-msq=Qv`p1(=H&3MtgR~FK3U}n9Xzb^uk!R3I-_>H$YR0*2Ag-?QrDvW~qh*;w3j&af^v~0sWfkcO0K<F5iX9Y-#p$D4DiwANy@fDO>s*LJ~JY!r=_cE@}Z|UnU3ZlH|Tl2Y%#U;04yfm#qW`UKF>feb*xn$UK3?8c@8I>u!3+ThEf&kNa<;47k?twHVOk!-^F$h!KC1H#Mg3T<V+gr-key86DefPEDN^UD{aNDcJDImG4-J0nkk}6s}{ji#ER+TKXf2FfEn*j`pBjh3{+6;q}R3@|)A878e>Lg$4IOG&7YBqBASecPMK0##wuPzMlyk8)O`g-(nizz}HPE40r&NT>*T*tc6!jY*%G+PW@J*W>TRQ7#W2t@B<l%*RM`Ll1+tD>KFfy#%4P{-nOux1@i(xhb^DHQqs-$i!x1eT<zhHSnh?x~DQrf85gz*9(9w_<Hy^p|!ef=%zgsZ)uR*B(4-@JgtXTz2AxeXg}rf`^xOvm%+J1xkZ_oWh>y5#~0M2iJUigUcuQ7g3g>#NM3pm&4TGV0uH{BncVo;W`&)yF@pQz_VS5Qf{ju>#+qKK8G8v^!3iVu=%tO4r;O<W!+bsS>GV%bCfb_8f*JY0Hs(9wX&855DtT;FI~_Gsp>(K10pmb$*D$fy7-@tKxvJiW7m*RTCC(a7503+8lumpm~H6LOa$2Q8<tkUy37nek|^b%t89xza5h3iea&D-7m5m;wD-cu3s2EW5)0&Z(xGUee_Ga@M`QYB$U0O4Vi8SqCoTj#@=EyrHGdefo<f~#z-RtVZMpwLR{&#|ecHmL$uJ<)u>Q-2E(SO!NbXjD?L4U4TLXEC(XEpjIo|zAU&wdGfdH(wn;RJ{VU(Psy(|52X;z1iGVmL~l`vBH1vh5o*&k#14Nv_s8$K|X@&ZeIkLdt2e>Qh~xdiS%(<rZyi>*ipFT^`g5@$_I<0hE*)R_|A|2v-*IU{FalDrPvjB_ds4s^^+ML{}F<NYsvYr8*Hl{HruBy3q20W(~pPIGwY*#C&h%Fw24r$rB{K0|M3H8K=v_%a;C5%AJz!k`l<>m77BSrz&~lmJ@keFZMxu!)G@IF$x4A#9;*NR6p{T=kV^)NgIfVYz#q=W^Lwo!}IwJjejl*L#ZrBYoiv6$T(27lJ5?7;Y-AhK8!QX`<+Lj8$Cnh5y1v-<YmCxT*ewTTuorS~f5OMUb>gY#)TG4TPEUNSVlwhLU=URk2h>p7bL=$^+%oz)7P0LP`@7tnzD&;V|)BVDaNtn^lF1I4xc)1ENwBL#D2&ImJS<XgzDBV}pnpJ^Aq}-jqE(KEgCoyM;rOuWXepi1Y<Dlf_trq+F=hL?8smx9>%yUoCa*<TL5!IG~Y$f}18W#*!K%JZS7-@lx%zhQ~z6Vs}*kWWLgo6l;aone%NXf|D-#!$e}%=(g9_5%BxciMf)WFH$2;muiyBz^bBNm}7$OZgDMT@&&z(ajbfxFxdzuf8h2qdl9+878d}@3Ve+amZg+!bH~rPqv-wN0nIPxk&!r7ByIIn`IUG~69l)8xr;fk2ho)n!{fi$pvax&Zux@&2Flc2(jys650;tRrV@-ShG~pGS3$F?w`Xh>MgfN-IbA>EZ0E$-%?lcLiWc-u((#U;;$h=go5|xu#W9jNC}jn(yoH<y+^dWRusssQcVFRA!VYZ#jwPq~VW18^B`+ap$bRI|>ACs<fH~&__>Jbq!Xm6$+ypGny*opF)1Y$N<+Xe6ou_Mg;W1E~d@{hnMvE{$)Ip}<NG<Ley33^qczW)~v)*y{|LsGLY2@;oY08J-_|ev8j3E@|PVqYbC(Out+QOf?wVcL~R{;vQ%}^XUW0d3AoLFC!O4o28gCDA$OwEWd$G{YqDOmuZ<D>F--<Q(J-+l*Yqxn(nY&~wq?<-fZeeWvLY5nOUf^%9(L&eA5UGDZ^-lJb>Z=@^GYDB3aNlj3njL|Gitg)PgCN{)%!gv`$$o@tCER(PHvH+SxB*5^8nwLmP9TWlloknxiRT84JU<4)=0I70F@Osi}&w1(v8F@o<(trVmgs<w9T=rDRs+Gs`KOZ>;{F;Q;5*c6#zWf=y=iCds1swNdYPs9i9PvSR!`B2q+B`v~XYIN5*FSs6LiAk=5|@~N;>Eb2@u`?fx*Xz?QAOp6{H{$G+J2m1KieD&Yif1ID|&SLH|Ruq>UJ9+!*W0yrs8>A*tx5}9M-{0`X1Uu!JN#!T<&P*oiqnZR37w}k`e4OP^Bm`DDI^gj6<+$nF)Soc0ysn9HxW;b884w^*WP~a0C9hG6gc<==-Bka)TlezXt&MOa+aB0+7zh$xv54v5+>BSu&pGqyZ;kZdmpPXX_f&C_t4~cZ~N9c(_&<lt4Ao)uE>sEL9O{oxE`&pM&}5J=!j5(m}C@>}W&{#u@OBdt=OSJhW9_NNaeJwL+l*m)m;t=*cy3Q}qL@TnE{46!XT}^dG<1h@9MsM|F>zBzTO1Ov2O&WweSk11L(SfXAbB`B4X#a`#6S#c3VP9n@OIIbf*GJC1qnwA}(~+|2UNC9vSq^%2J>P}it|2IKWHZ1G30<?tuYqDj4|lTTAN)0B&}m(AQH3XA|*vmAT7$0WAW{E<Ks(aw6sr=KQMzVuh?)uBcpfgX#kHsRF-`vBf0i#ZezHN4LdI#AKlozJp7JHd5cJLYbHkjsk9j7pcd+p*T1pT;Begr<RlvIUn!WWd`x*I~(Q?sw!oUCaFO2~F$$7eEuw4TcYLFH?n<+X)dc(FN}hoYMPr;)Vyx`$Z-I<b>J*sr$0ElN|Vw;pA{DE&5%XVr`*!-J)|;;*>DAUL?A6%ticr%gK@g7eFW6A}OvlW=wI*2sv0VWX|MJON7EUxm9L37Y&>m7`v~?FWMlH+pe+m!X*mB)r7Q~-YS~sWo|Qs#8t?Xov_|dy4d5U1O`5FI4uTJ`@H|8OA@yP1(S4)l#^EMH2WOx>jWF%t(6d9V5EHj_F9QG{MIW)rBPNzi2L|<R&+eI+w<x$vl~Q-DW&?gy~KzH!w|@$yNpw&4-gq$mwoGKVB7!aL8*q$unC$A=n3jIc86Ed>2bE8ksQ^`#h2CbX*&7f17ypC<wou?bOAfHC-<-_4eWfwD=_GeU-ksg#rhBO+AwXWl8g<EGL5lFt!m=k%$XuX&nC$YwN|KUeC+35kvtS^GCu|<AE3oHs-v^GSJtO!|Il?3B7y3QVdU-iZq15tKU5^Q$)F9RW$2(J9O24cfekf|G3yOA0Rf28<@#@~gB~t3S5*HqihUn(!)eX`l@ZFD>Vh1+gHVx$3O#+Q?4obMFy-(xg7TT0(mEO1F+X$y7jeJsw8(cA4JC%QBT_BM!TSf8e-1Nj`*;WMpM&VBM$F@diV&fK$323Uh6ruP6y2(8#$t(gfF#FS37;SDIEX3pZ0Q*(NQVkrOay5FEAg0#muIXkCg59wOT`#2Ha_nM*BDn>A*XsG6uX)W0+1<gkBiwdjzVYv1%=lu4=5dhO(Yu7YJ<N@a=B>vuSE{T4+wisCHSuwKnA$M(3cl01th3Av7LU%B&>|`#DJEYr1MBHw07!5>ox3BXx>f@EO=HqBQ)_R)bh%xux?Nwis**UAR^Vt#}XodezBH_3G|<^;aCapX+fI&^bDnhH-*Yz&y2&81fb_khbTqm!1O%$e=_rh=J>jS6U>qW1R<rpD;%2d^e$;{byuF?@(&aQ)$LTnNY32OQsz|Xf=@ugz%Vg8x5y^};w}8Fm3Wcdk&DEZeG)0#y$${y{XFZjq*cCQo26+h16UHq7m`_wLdcu+oymc%YEF}e;Nlh9G%;`1V0I=6WzVsm^{RCQLa_7>2mYhpvGPzqpqJox*~wZ;U(%D0)XY;tG>$EOH)jr90dUaEKFa|#%5jWetc^QJfCI!gAcp!!9)7IVfSXFd%{`bX0}|nX)C?Iv<%70o2@-G<hWQk>T;EI>BVF>4Lxu{E8p12(z&$pS72Id<HYBkB5|Q=9v<wU-2VH0jLykd|4f-=;*<ZwNxZ_U%1t(Io)}Mo%FAwk4eUWvFYsTCG*zb3b-#6Y(+)TbuDExmD<#^?OX!=agkr5D#(F0^LrEqEF0yrB~ETo~0G#LRaiyE)k^ZZ#ra9ZE9ym}OeL~BN@$WlA(@$pDdC0I6`gMa_Q{Eto!JC`zpyjIqH%+EFxsB-hlilVcU?dwWpqo#+@qKTiT9`ok<<BFw!YRM5w2kEcqm7gT{3c(LY>aF|u;y~ht-BqHb%EP@T&W$Vy{)(~|wv>O>h!2Klg_OnXUoBmGOedy&j_cPN4A}_j_5(HIm_t7pIgkJ}8esq2t`@9mV#_y(L<0uxxhbj)gB)X>dppJS)qOti`IXlX@#>j5-WESCQTR{ecZRBhrA+M(Hls=ae1>%Y1*_}NGAAi*(ZbLkXU50Cy=NdAnsj;NjL+yq6~a871>~P`Xv>aBB(x+4KHsOTkH0C%{OK*%u^xOp)obdzS5>M>`+*9&;a+;k3`asm&|esZ7zkYjZu?2cM4z`~7Q%tL1g+626jEuPaz|E0YmjBR({D78KO*gnbB)B1YsenC>LCo=_uiel6`cVbI2JMY#3dg0n}2bOWp&_Ycimrj?wj2DpZ!7wnGcK}k!rP;;x08d0;&7Xa3COYhv-Dch{)HLgTb=@fi+<WtnNlhV}kkQV|tzIo}m&I#ouV6c%v);bH3psVAA9gdNy?WTJFUoEpfUhQjSl{XsbJ{yLF)(G}6)RSc%Y6W2?V7^>JlEOh+Jf)MurUXBUV?;BrPX)4}mXK4t~Lie#>dKUw%;ktgxNcNQdKo@*`te=$F&)r_$9D8d624N17A8JrA{w_4psCxv4n{k;ADNw)|9fnRpniw%L(7=WW_8{iR8pOpoU#FhLRlGL{Py4N-MDqa;4A^A$0T*wPr#@6|f8u|v5Ce-!VX7KT#W)qaY3Z}#E2a0)91e3R5b%dL-LW%$Z2hvJmW~6Raoty3@FquJ_t#MZaT2hfnrjf<$%PE88qK^+;^si7(yvB+jLFZJMkw{%Y*t5Ze?IstY<EJwMA>qZ2ur^XyIqn{m`F8O44p&Q*gUXd2Dp_;M!X%%Jkt(aI_4l<Vf-nR=sx)uB^M-4u?!4wZ+o(HR$W+5Sg!Jb8>su`5hkIFa6(S$vVDa#bwuuP35v2aXDxr&NxU%Q&H|s86i>xGwnK?~R<8RvYjoP8zK>yE{!aKy;<+F0e9_{?LxZ`^99cgH%W<KrsEoIKo0=~Lp7kSy_AEY_QmN*G|!-YscV*~M~MXz8%Q5^qheTA_6^mvrupBtg)rSO9&`>%iu$KX*Oi4t9UszE_y|I(-Y|F_x^CC_f4Ig@RY{tYvz1J3XLPoP^=U~O~5uv6|aZAr&qYo*Wo*dv>N8}G&%2+~^aGaAv1J33i!!iVpSo$Bnwl72mk*igQ4MnjiQ^=(+?loK&dj+KLslMOHB&>-~=gdMeoXpxQF<qR7t_t87R9T&t=PZ}DKeY`AxTe3woe8xs#&)Ar6xpT5wP{kg2R9l*=U}<4_hY}<pgu1~44Z@`FQgk|RnYkxN$?yhXP;n?!;vkBwO&FZM=Or`pO=N}}G9LdX2;mHVQhq_e=m7dMP+Avok~g&esf$SrMwBTLg%ULrCj{3wFYy(|^>V}PcDsodfHJIGC`7G5#}F|2DG&{19}-R%^0H4h*DyA3to(&M7=D(_lZ7GRWcmsr4ZETMmaj<RmDo3`kY^h~^t?%!R3y;dymn`g|M@v2B^izdvHavX=q>arj(^#Ils+DeKI_wf;xFq*(JN^U^Om<LQNIq(B5W8f1Fe)CDH0e++r)!g5pOa9<+IDPOo>3DEdv9tw<7!w(p38i$qb&>^VKgh>0f!PqRu~-2s#pk^o;ZWaBSdAy#NpYK1?*Hf|Zhcs?ojWA*-W^yAO5qHSC>R?Kq{IW5GJXglnv^RW4Qy8@K|1tz8(X7V;!(G?4aR_aOW^YZ<2>u@*rcKJp~>^6*YUi+r$nyz&Qru<!xYuKDeD3qb(s;ixEFfPn7XP{t$pf1z{nD!<YXGXGe(PFV;zP%rfBzdNRXa9<d|TthC8Rg*~vt<huhk}MtLMFVO|yoZu$PBEQYi2A!(RtEsya2Pq@#M}{*#fLfcgOS}Sq(Uqz^IsBo$@MZf(<NTcz9L&R#I9qml)&Io!A;CrwJo2DuJ;0ltqSYwyk#qakwTIN25GWumce$2`@0q{Ep3(`HVm$BO5E@9)RK3PTOf+%60oi_0Qq0!qQ4C2&3RocP5w9LhQkCMA0XAI5_ZU`H+M5*j(Z7-II1+@@jPqtOoQ{Sb7~E9$R7fstWk=KrH-#@1bR0a1non*kW&v$TuKayaEF5gguL1|vF?}wC{XJ_%!-(aWZoE{INzO%BQOhHk~7Alf0-xiGS%CmdC}1!zwk`_e?9VB#xI5@GTX8h=~0#`t-xF}L7RK}&usQeFo1UaxtnwjV9$&~Ye{?v&`Zk!0$q*Zcu1JU#CW6#26O^xk0x?9EZ57MXoBJQ(JWmhU+yy#hRSWTu{G&k&GFKb@I{zo5|LXAF_AX(NYdyMqwe>Afg{8$o3U&x`S!o=`SFZ**sKp;Ic6q!3b7LqbB_ZyloNqLR&M4Uzv<7<Pv50*cBJhmQzmdP;OdmOxP+fF!Mzsv(<OsoWeq%Br=yRWMjQ^PA9qiCOZviuiFj~jlSc92cham83(z_IC`JWBsU<pi|8NrQeM5I7KW`nA$?9s0uoKvok9V-n0}z^W{T_S_$tSb5ec|yEo`yHoC6vDe?<aV){w_7}xLTyPEoO=EM+G+@DejIaC@Ju&j%Cc#h~S2^^7D!~{GEtIO`!cTiKciNewIPdeB2X-)fT{ow3*{4ya9Mo9(C-89Fb<5AR(|N0?L<CS!Ss?8lH6{zy}Zn+Fj|Pa{E4nQ|(-Jotv=cfT-ZnDpePP>M8EXu<<{I;4_fDRk{K)k)73q;xK%H*K`?2gLi|EWHR#oU<J>~fc&6Cs79?SKxzH0W)3mSw2#LdeG-e0F<P^)-DWd3Rrp@@n94mF(35t|IyihdldYk*d@$dPv!babG>dc~5g8p@$<x3VmHl(3bhycKSc`~Md63AJMyH!<#1rPJPVR=zXWSr+Ogrp+%qz^ng`%S-y3B`Hl62wT^7Xj3mer-_N|d4yZ_n;a=Eqg<+5YnpiQW%nFWY@@-p%^e!AWgG?k@)3aT*f)VqNRc2FU?;bZSOo+__3-_py57dQD9|g?lgF+O^-}X&4T|!k8NkT1+nSK_E(hx+Npj&(V&7Du>hyZUae(WpyY;zDXc$NRH`)-{IeN+MrEFc8l9~=-n0|dSkoi;Z=xauFtOmvq_>sw!iG_k+9KxZudhLyCNbKSL@3>o0wMrYPfjpL~*5>moJzmFX&&QtwOo>zhy8Ynpui$<exqJkDeRNm0GC!HJds#D1BlP@r<H~)DM+^^iH|v7b5W!uy5ImmB26%S6)C9Ht<U7#Ib`hI4ZIpOeky83X-|N2Lz4T03@z>JuCygy?X?q*j%UcPiN^-Sg>oyox0sDKllZ{>OXNIA|RN~eBubSRk`o6bYX2C6rSK&L(EULY|yZ@aaBxJSa?%2<ZShmRuK%WsaZqIYBhKXbUHcdV6nUjxw~-%E6C3_2W@c`B<Hxq$S(a@R9n?a$k^^jhr1H0-Ru=)7SId@r1SL;MqLk^=}lI>_>&>Sh=W9#Q~^ToRzw1S$l)jQmM1q_wzaAyTR<`|H@gc&!HlU8mS*4817@kCI;ta#XIWbyw~4Z7(u%^CdA}&y*}ChuBN>B5K!S|mw%DW7)l-la1#<tHJ};WyWO2indJ-57)9uv)W#RAOoOCTINsy;@&^+)EN4*?-@C-l40_st1v{gQ)S|MzHJdbrqgA}9?lUZ?keH(8J1e)zjIa0<^#Ib+*!wG{e%Q2Z%^&rwD5cf6uT*yogMdU=nA+7)LD=-Jv0febV5m0$b+M&q`$1nj!JagF*|M|d3E|N>~k-(I5pL<gosU_Y8JjP5GMevJ|mc~K|7aooQ`}>VVG_mAc@3g``XUW4xjdrB)TaSj=CDCs;6eiGuTm;fK48RYY62&>6$$8cv(q``L0wncJ%0~$b>J7<C2=8E!{mTnqlu#zwDztk;H9LZJ=bu#hj=Jswm3<I16MyE9PQ`4voHi|Y-3fd_kXZ`74;SJs(H>srHw$sO9NACe39e2#%$7#lm`B!C{xb1#t>B-GUc1K89hh4N63ninf1zFXHY)%+IQc!A_)!V=U!FyPMX`2*Lc~JbEkp=c2~c6+d}_8Bt<ZX6^~%9QW(^ZwR7jhg(LA5DE}6o&p4E>ZC0y4Sauid<($)%OHD;@+aaf{;mZqEG`<Prmx}W=pVW$D14!F4bHTNdJAJHc~fWD<zv>_ITi-d%i`h;4qj^f0V?~2N^piQK$N9mYyAW#7T)AkuJ0p$;!edAun(JZuY&eQ>BIX7g4P3L|8<&T@;<a%Q|YL<iRE&5c!@>5+BRWuaAA?swxP=LK?0U52PIt10!Bjp|Je_Ftuj#IAasQYeAhM%=;ktq$^#VObwFs#NWJ5iZ=XMmIha4|<up_)w!%qWQiylFM$qx$_bZ!+ebv2uflwwcPPrRGMC3C{u*4Cwuy5F+MH@!=+Vnv+XmXE7~rfF-}UPjnoZzdrKDLI5;C)1xPA1eJp2Qpe}@K73^ZQ|(D-xE+J^aEw)wQ_ns6SBHhRSa=*^1pn0(Ul4}l+EIGKS6_GQ^F~^Uav@RRjJ%J5JwsIf(#l%xVI@HQM(`7rUpjffAmz-vYXkFaveJblJ<;cvB_#SaXp*c(%;~I$a45V}!){(c*7({82v$V~%?1oI8}kzI(w5t;p1zWPEdi}@ddLm>_VPXeOy2pC@7br+Oi^V(g~{a)_gjc}BwyEmz*zM7Uh4Q-P*Ys|zvQnRhq|ds7^ml{l-Nu`^kWL|=3J`gRw?FQ3sjfisp{gfB<p2t*TDKB+!Sg*k_Au+yxUYQN1W(69SR}33EYuNv0n!vI$_TNEO=^!IaHzd$JED7Ojf55z-WcjG&whAi9eH9Z1w76vXdqXNob)4ai^@P=-RoJs+W$qff^7{A|}9N^@smry{2@8bS&XZA4`^+q7N>Z$@ihX+v4mFn`{ealXsJT9tZSVFu0l7EF85!_!tfG4FfeV8wO)F4g+!IZ?|HU0=ZC>kU4J`K2AToKT77m#0DBVzVngM)Q{2iqz}#c|D6R4-n=(dC-WHdv;*>}Rt23wDD?-}hx!aPJ4VJ$2VjM%4sKGXtu2WL386Rt#seb`7G^>qNrE}5k-NC}<gDK6xK#1pkoDI;YO6%JFiI2a@+$%%1Z$ne_)!$U^55RG2#6f#x!J4&fOEI(BoyN$6E=ApI7HLW(7%9_VmJNtOa4DHceH|j00%!G_uAvE(Kcd}l*|!umdQ(>TdOa?MgIRa(?P$^-khp*TGO23$G>(K^BY<QH>?e`*OZjY@SF6kT>>jSPG_qhs~4f=Vm74}5gdW9qJbPR<UiE_1j+gBJ3))yLxhc$K!BH4;muu!jA;^O!tD@K+h+z=bIPg<o*=t^OPlKfOa9W8RS`byy^9tEJ=HQsbpfd5ZC~n?%a#HnW$9l1v#I40%$MXAVHTOh%iL_RrA#wpMa^rUUayl%9Qxc+G(K=qF_WLK{qt0{R55M7?imF|cpqmBV&;Cx6;vJ-f~2L6F_oxFFao#-iNow8)p0og4#1TzELJLpN~aaX5Q?8o;;`pwGaHpv98PO?DyTH`7uNiSMp!1z*J{P?N{UP%m_Z7Wz|*jn`$~;C3;-}zuVJA;(859yqh&sG0N8<lK6BMjAr%=5A$On!1g=(01HdigvbCU9vN&Oro=M1u;uoV}<@xUsH<_lUPOrXt`Ho$@`6mA*2E8U^F`t?BE>lPvV-?<Dcv_x7OoDs}blMB7+rHP=Qv$;P>3Dpg(tim?#~d*{2gYL6Sfp20c8J9Zm@`h5)P<IXoe4o!o2u<K0BmgSqcb~KnJj%uh1KITPC68HQU#+><ZfSE3CcGm^F9l3l><30DUz=!x-=}O7`UhM-#sF-)9FOAS-jnEKgdd3ER#^lB_u3*x^M0HfnlQ*vx;Dgth5P3=Zk{L|3+YD_Ocx`Da~3xYpdYvc-hh2)A^=(y@v_)y7!p$UrbKXbi=okA^Scut{835%0o!tt`Jig?c=R-xR5viCqOP3U6uA>jau-*p&DO1+$pB_lxoMWY%d~F6kS7-;3_p?-Px!sP5P-1?Hh0|avig$>hpA|Hl@bWSlS#B4YJpb&Vm0zFeSK(;%JZg^jbiFs(Z3af=o3OwI4)jD?)aNC#+3OEf#6Fu2M|K^>~Rzu>J;dG>kBqZzSjp0em?_9<r5F$XTi%HLXIWCA=Qzx1_lph)alvMYY0uzE=tJiEVj32#|r{9|O<MeY5o`f%X$D=FmG7{irA_*#0xd8stq!q*xWW^W(-qxwt5nt{Im`ABRgq&M`PVI6IBNhoG;!i)dgmfGKTPeALtI&)~!`K_WV8fvd=&$2>rz!A<dERep%%NqYoH&?_1qlLW)I4lsnv$-=%+eum2vf@bxW^Sbbd5d&v=m~<wEXZn%I>To3DD)K;hBz+3jUy5{12G)Q3ts5HFYcrk_a<eG{>8l;A*RrRGy5Nw~Nn#f3fjWrU?m74@NHyP@Nh$?vq5C6!yReDL36YUv0B#Z09Mq^VpKjBouMQyexR*_yJ89*ex&@%L_EaN&|6VH841H^BZy(jmS|$e*LaWL(wz_KW-pi=tcnkm*-H2_Av?kP|Vz~hR)$%N~dqFe3TYM?ExDu|=eH0T@KI|_wHve*_i)J(F;4Hem_Nwc%j*Q~IuT_H$WKZ|Ck63QVyp}ABpLe{JuUcGYW0+l8EdNsCLA-F3it9e0_htAS1}ubiZnU7J<O*`o9oZRo;0fNVn;CoGAnyKR8ebeZ<b4GT_;#mXJV{8*H#1v<4ZcG%Ta8zkCpF|?N2;WCh!fQDU?QN~K@z713EeMP{@O_0h9eOzW9k;DNR+WDKq_xDBbl@bm$wiZ^`f(3q<j2PVBD|@;at+NM?M2(82+-ck!py#t>Gvj%UFcVhB$iouMQM&<ozO^?g}`M79ekj&7qZz2F*tGba0xTNN2I9dv*=fmb$fEi#F`dP1W8hMMe9jAEFKEL1#nw#ksUZPd1OLISW_zB7aN52~#^|)CLxXHzHn#M&YK)hS`P&v+3*JX#HB3Cs^~R+_o)kxlgfq7gZ@%FPBm)%|dz&u)FP2>)Vae@PZY&RYZW|hUS4*%6z=_ZSq9x63s%B$LAxCR%wMM9N0@vD<-5Tv|d96&0T_jChCOl92(8z1?Mr-ld3#UuE*2}`0QPPquG`d2zFJ99!JtfPuIH$jJ=SXTHf3fEy<y9we|?88xR)u{MMKbfPdm*t47<|lMCx+QJ8~O=Ew7BTvR5j67f=mKDvmwg*y8u3S1UBU-hmKnwXT^`c6W+uPAZ?AuxG5Ld~?g&FNHja|IeGxe#Ej@L7RlQegg~;qf9I^ru$-kXDZ9Ti$=jK<4!rMgf!&AViK#<aDezs_?CJ3PsMQ5Zodn6S;{#-V}v}ey`-|a$A<cq9X#g5JpAlO&_IomsU|%{f*wM{H+xrA_V~v0v017EJl3sS&^p!6h2CBPBoy^gL*acpJyU|J6f7=V=>AGDCm)?0xVgH=Hq#&!~GT(R`BOCP2GIce&q1DRqNKBcU0%<Iiw?}X`ahlpD>=10B=Fu0wvxH;qrKVK`z5dUsNMs4o?aiV0-j4{0rfSKdSwtPbJ(!_uo&w@Xc~+UO9rygW;zc^QXEs)mFsy$A8=(`vpI6EW}7LWEW!kT>VoR;6Gj<5!6p?S^s?QnngTi!s3Jdh{N$nApRV>^_TJZ8;%}73b!E2O{CWIm(^RhKJ;`HPEFe)HCe=m?vLQG5HDXEqn)}pd1IJL`~=+cHUEp5D(`;g3&(BFo(Qiy=rXv47~qGkM+2@Z8*)kic&{=toBr$OeQszx>8$t>XhfMvcTFj))yZ-6$3gJAycRp`nSl%7pKd%**W_}BF@Fnn6cMi!BU?caGO`eMt2#$j2xX<`hThp{7+9*|Xv4$Am{ABq*WOWn<K&ZJ5(EDVqj@V{hPGOrB8EqN_n*a$H8waJrSYG-S3)ksfz1mm1r%ACsew6b8mV=ppQ4{_)IVaq=f+7H?)Kpi{)}38`bRsPZ9O()3DP3!x=qEkE0%g*aY5^ume7t?x93Q26wF9pq@W!gpxWxxx#hzX`WLC(N5l(ZB+w{7@!{5Q$y4WS+h4tjhmb5NO>9nsPd=IAXMl4dm1430H(XEfE}8CltPi3*^nXBH5e<&%L>T09V9QDc!-<6~*OBhcW*?+<KcmkWx<9K<>t-FSX70AVKD`VLp{s1G`iN)Av8NhY8bi3R&_NTMNvL|eMt$9$h#6Gi!-PI<7<W>Zr~#H>OjY4d&D<xZ05H6ha1%|zN^ZqA7$0$L_mDzuXNO}5W;q|z&9ba1^UBN;V(Q;y5)u%~*vq(n#AhIeT;gqz(q++%?<Bu|lmS(L^<6*IB8e|IpvPfKRaY6uMQ{Rka@bvjMC!?)?mJH%fNVn{Ko-{<W2)_);CyAZgA{-pirj-XnF|bHOV@ouJ%_aJ6rq54FjuMO5$0Zq{fe|-k54Usc>|H#RS*`?{ZVIs^&_>W+JtP?MG7>kR7V*iWB|JVx2LB5t|eIL5csMk!MRYxRXBz?ShdS@EvO@eb4`n<e!sPl?WU(|k5~NPP>HFyw!7PwN_`8GQljygAOhbg97KKC`=MD=SF(!i(cDdsIIZF8ak5g4@?s^rYe4#}5nGj`z2**weqR?h2_hE!{*fb5$7KRR#7b(<^_RUuN3UtquynK`@B{b&NHjM3eN(o#R)4`5uAz<xgbEUJHyBJ$M{HU%%6lt{5Qa7!4P?)t8;SEI&Cs>}vu8y+q^k21zU+2sZU3ShOw1n3>{GaAS$h9Ev{WfCjJn^M!rg`YZ9ppcmZY@dwfwqMJfFcMx_qxFawya8YV7K<|2i^gzjic|+uD}Be1AqR=&6(5<%cD?^A4(`>=>YJe@2NU3&8rdCIY|Ir7sC9=V4=Y*;Rc}Rx#RaYaHvn7SWFW$h(A|lwbiYUz4pisT`L&D&0WG7YW}(-obGX>?<{5tuRn7%i{}^aUkyS3>vf0bvd>w^UX7MjQ=8?)0|ga$j)|On3Z#Z2Uk!51ZqP6kR+I<)u(n*U{t<J!+zaK^OwBZgyt@*mu5s*)NnJQZkZamNA(xZqa<c{#28|C3IQ*__oUuw8?@Opa=QFVFiPS-DZGYjizszBvFmnZjj<Y-MA{qNmQ_9Ef0g7VmAJ0t5o_je@`g6#3^Dg&nqBlOvR6xWfCX5FA-BeqUR21(t~?3&62~8EN2jjG)pezGf5)PFdNUq#3ZDP9rp{IaA&hl26tM@NQ#w6j4~}u2(0d_nWrTLPl6rgT+93c2M>}%%RcGM-7~G9IwfDH?#^%tZ?hmdeKl^F>jCvefb}%wTlY7nv*>r*;!gV4tF^u8Me(n9BHmf*>_R<cd;9IX&IL+kqI+!Jdq-+;l4+=JAybL4}9QwpP67;wNe5%GRzb10*W|x$xe06T;L-_B*6L7!hS2OjnOy+UxigmK!-BjK2sVOtLqf2fV*RiXxj6iRVRFbgm#bEQM61nYfP!Aq=HWB3<Tly|WFIJ-u)Ym-bj8!Xd@W8%h@}dqEw$py-vhQ(}T_F6h6=*_wAC|i2LyUsJYXIszF&aV+16%s0u-abpHk#PYS}UTnt!OXH(9d#H@V0@jEVlHB$p=TIxrBC_r3a@m+m{~CK&I16j|83-!e8a?(u1C(Mghx?r)8zbs^c=M(qpxe1jD#GN@G?8PRs!a!xRIyJWA1tQAcRzEu#CBem4u%Iiol$!PUins$chI1daRM1rokQu>RaVA2WXOIo5d{a7alcs-HdL2*P4;@sNy;t09vJ^K>wTwP>Ss?@mWK5_tyh%x+=yPYLaYn=cJyVg%^>4;|k6@gH6>5e+iN<_dDeF7G`4$3NelAC^@=1OBT!S-A{|if(h^4To4X<!MsJBjq5y=c$Offh7Jn9p-9v<Q#KCi%#+4pG^DwiWZ+7ke7D7UD(NuT$$D3%wdWz$Iqjz-NE`O@jTurvr!po+`)gW4pw+E<|Jf;M`gOQ6REj-Ik-CNXF=}?RHM=t_Z|OHcB{h)G#DhT-rVGtu~4#vLET?3*6lA&-|SY0?$R$e4u;LI5d)viUTP5Hx|q=<hsca@;Kvz^*-z|lq^>T|GB@{3N_HyUNRYanHO+%=CyXOF4|zxA9jV?X-rK!e0VYmIoYslFVoywyt~c(|J?vKv6k&#|11!nvP!dQcqmcY$``H>Dz-@4cB}Qzbz!Nzj{a|)ZNcbkG?Nwswtu(Oa#P$k9E2bpp*P?r%-Rr)AazHFg1(-M5)TxP)RHKS%(ZYti3vkgiS#;&q7MJSabkKIMFB2+sF^UyPj>h`oqS8xBSHr|p$mU?aN-B;#JM<C-FHDib%LIlI#Af#gHlvH`?hFL)c-4b2fjY&HsW7DP@KhKuE{kA54nDIJ7w}oRl1>b;IwL5`F}YZ<-bL{I_YaJ#=b&7y$I#s{8l*piFY5~r+LG4JBlkDpSr8V05eNp&B2&KlwMvBP@DI=LPN)BZZz{PT&0;*sQEBkrs*Y%M{~)%b9B2%cy9LY0!GCr6^z<94j3qF$c*DbUQ#@(D6O&Py52KW{2|tcLdA>pM+kW7J?j*6hf-k)HkV+I+j5e&F;Nqrt+KCRwUD*#U)c_5AJE66@X>}Z3^2NW4w;O)hO@;T(qb4CASbK*4rjS$QRUZtqk19G&o9+WsQ2RTk<)>pc$Pr0m$N~Ro0{C~Mb%IZZ?5-#>G;HjS1@5*Zg_=X?4;XpR^xOy1T2%sy?az>faZ-%(U{;`=k%|mOUAf$0lGZCOaPM87yG_BH4-HW(s1XhkhEf%otm&WX!cK)+yU&_s!Kxo&tgtG%^{RuG<?r1JP-5Bu&8$8T>*M&k@W=+R^Ni<iqJNVX9!_j?Alf^+!UMSzx&E<0VMJdZ$~!x#La~p!vY)@h3RMk&Gad36Er}9AY@zTda#g32DOC65;%N!yMu*v10<v)cCn26mFFb^egtOOxl0=nt7GCU7Pwq+}p3odhX;y+qt%z_mB?tvdx_2%-R<pu4fjz+ALYb)jE0r1$#O1Y-R@OhDN(gzf7r9n0j`fxv&|#YwFEC4`-~0!5=AnR2fHee!)afWS(3m*E=UDeCmGXeu!{Da^E0Au9EwC&)@&b{Le$^E#6QS*?h66d>3lrX|<$Ku_cO#8KBHWf(AnWuz{`>URbMULNm=7lk%$6)5&T?1Y3GV}~X|%TVETAfqGrO7bOEf?y!trR9Ds(E|b9F^pZ23aEqSe$>C;Td){NwC3jG@T;B{?0XV*(;lKEq+uXaDy<gq2S=${(97hj?3%qkCUJ_MVCqs0WlpW)z~;$ZAZ*N*}5a1=o|%xnI>VMgqYKrW)hv{F}as0Dv)G0DCj}%kaljpbh4!m(knS!t54R^&O`e0_dFk5<L|YX>rE_)yzv6kO2`=JW3CISIuwtyBW>fRd{;H@0$)B1}>=f%(NfLZ_XJFJVPs4jhbxOaTcZ!OmHtFCpI1PI5^vy{yR<h@IEmQ{As;CjaUfg``LL6Q^`#el+r+5g9<*k-zi=a<jWF`&0URN1fYZpI7y}J3VdT)OXd}a6cvvHfiDH91+i)`jc2SOfoL=8y|7Jeg=Iu1=4xQ6=L9byRDkrmme(Dj6MzQ+)8u9EfYjitFe6A|Sw~^S+mjSqqNOesd8vLp?dFI$2p+`}5f>=7#M3&ViojE1LBoxp5+2AG!8|v}))UC*3InTb0)aV4QQc#>`TD`PM9oKgl%sQq5;74ws3K31+pldu_g_tYxFP{Kd*7MF-&{Hw1h|byf03Zp|9B*HM=@_*-vL8(og}-mp`q+j+A6iHKU-cc3xNTtduQLmjd2hm#1>O_$N$7@`eI9FFaHTIlzG=lE6P<rtP=&Y{?SQ9ADyHjrlh?38jHCY5lt70i+XdBqUjJZns4D`1LL_t+oWn9-zS;EP*lX8G6K{*usQbxw<D`;0Jd@-S~IbgL44KGKH<Xxg6See_Y5O$WNpiV8*p8)7>NCX;m|85Gu;hJ<4!G1CQ>7cEw*dV*%@}Quy4IK<w2!|t~6+`)Ceb~{G?XMnRwv8?ww;)s*B$AL-$HR3oA-_fdOJ20@t4fRy8rZ8bhwrmro^K<KkSM^L<$?&nm25Q}(U|yd!n0a$8%dOUq1~92}H&`30CHHFR(;Hb+Ar`ze2#gK4PDl?r2D$&5%bmB<zAd3{IHL_1Rlsaew^Tt<3oc92*dW;>W<rb}w<v7zBSt{AZ(y#_ac>kaguCPp|M)Ms?<84HDC4%ai*<P5!AIx=ZNd(sbv7FH$*-2x8J9Z?8OKY&pKCq`J>uVqJnLO?uD#wHa9SOvVfyfkxd_@(GB9)O7~6^WCy&n@^h?eGZcrUT*3o&xvq>x8!YSY(4?`xZD9LvtLGaHCj&o?U!vul`=gi0J2^*}uk=zdEFU7QCzokL+{Sv^jwFo4gYh8-UK3a5Qb`wOR{#1(>il{8`Mml;cZ#e99*nc46v^EGj)j3X59G&eW6Nn%lQ>uCykpmg{sce-`;Abowk$6l}&X?ZhAB5%p$m5Hp8z>s)F@QyLFPd>{;Hv6mCy+KHoc)q>yuCdvS<r^UoFPVM<oPUWoQZjCo>OMV>@W`}*|aiO>eU~82Amgbp3H)%99fwka1!Uizs=?;H&EC+&<=U93l7e3!WCwO?&A7hq2I$n>J2ybAP&!GK0G3**2kPU*j`^<o4$<q4f!3yw)Tmh%~8b}=OE!?Zzo;BsvHu;L!GkED(3_M=={UTjH-l80;+}utv;3Kuf|DOE#2i^FfBL|6T<GDiC?>9Z3WoR=Cl7+c7`E;}^qq88xI5Mnm$O@!Z`TA~Qx&13DNzvV@AlM9#*^N1xtAbo?HOaQ?va&I+AhKFq6qzz4z2N<*&DkwcF?2k%U{RuT%NRK>R2q2D2||XWCQf6mXvmJ-9R7s&6QO<W;bnMf3{&3vBsC9kvL52U%Li?bmvKVrXS^I%;7NMHyJ^fKm-FD);nL%XyG1jO2rX>h-;xcz+?QC4*C5;-=v#@1{*8XkYCGv|5=Z$gY@^}{UbZ<6+UeK2p3ViCmUpxong$(j(?-mb>G^Xzi(xugL=B65Wx+s_NT-XeqJ-|mh2e9OqziYz86zA}@cm>_0~7z+wXYD_rdIUV0MpC{k_0|?0>iYQ$XOdI+c(|q1gz7C>N_abs0Z?C-bp1^=?IKelB;%t_>~isqcHB>H$F4Z*EVhoNxc_gka{|%*<SIzWA6g_@umt;(mFqQ-X-DSPX9L|_0&{;(`K=1#kBHsL<^>{Y(FQm!QwWO3G}*3P>-wR4;!)tS17;85d14_Ap(JY7ii)lhje_Xu2w)VlHc?OfnJb6FP?)D+^MlR!;IF!u8e8#OKF_BL?2tkTw46a=VHGC1CVVa2cI(Rr^H%oU9}F{J6`!)rIP58ZEG`N<(st=VMAva@&6py9}U#{SOuJq0XkLll8Q>!AMS<8QX_k@o8j_!qJ@Ha`t~T+j5~v=GoKa_MEYY3IBuOEbA6r%qbH+8*rjF1{WvBDrV0k|3ec;hXgx0K!L5^07eHv1Ctx6cC~V-1U8uB1!kr%y_40-+67C_Svt0FrF3nk(AgLibElt$14J}?0+n`%ivScc8FkD6(1Q26FQ{ER6lr%l3-KJx0Yw_nJh=E=ZpdpIm?M1y8ukTFX9oF6@yy$F@9DKWMLqWx`*Flr;<!DdQ;?r9!eS?&I%H{)I6paTUUq0p#P1%b)^=W?ZFizs9-%8IUO`Z+2DQp6nFAyQ>yblD^$02Cj%V|N{6%|Rc4P1~#;%V+LGmebdAfIexS)zs&v-+})t=kgOaCIoMT>wsiU3xWL?60LO6x0jy+qRGO2?)5grJ;|eW(g3Kzf(pEC{v1wM1BhF#O0-zU4Wi%c{#b9UbQ|p(cl<I%Sl-`R2j~|_}-u9KnwBtsH9;xLLXbc+Qv7{=oU9eNlm2+ORr;wx$ove!KdWKuvp^NSlD#b@Mts*z_mWJrw2zSX{wA!TI+>_NMsq<o2Vv>ZRSewnZ2Siwvaru?|D4j7KJSNaeIB9sDc#OP>e|i@tb@WUC9q#>4$Oi?9*~Z<HU!V!v|MuOR^%yr12;A=sV4BT7EB|{~-WrQ5f)LGgqO8WQqK$sN3Rmn5lZ`IGHW8+!2Rs#O`!Bx`?OCd=!|zd2zK-1WJ=*uqFE?JIX@BUxKY4B~SqAqeH~eD~#L-C*C~@QK-;je%964_l+yW!QMn`&qHxYl+?3EmELpdHbWO|$8f^9)i+Opv7$+HcdGEmL9AxD3<s|oX^my4u#THOPEjCAGDf6;ML{#fHAaWhp@4bJ9R7eoh#Yg(q4c&lLUFu?oOZOhB-f}_Ej&`g6Z?-(e3ZE1S08#<uetF|LFx=J9gv^jZ(y6RrIKd=*#Vf&$&d$cm2pD6YsnU9H2Y;Ws1btwTxpywpncHKgyK1wmGlD8$O)~l&p^Qm7QDv^&d%Zu4$5@VAe4(D54_@)bJ**Vr5qHF5Y^9^=gCXM%wSp%@SmO)9GMy74~A+>sal)8JD=IsPt$x-)GZ#g(g_Tad2xtZQpEBJLM=z+5l<cN3@aOmCb>?i;e!LCAz>L4KL#KH+@=jF)EcfLGbRFgwW=SceavDkdw%Lo)XtJZWt`421R)NjXT9EWH_<C>DFOl|z;ZLL9QzfV>io31;HUSM)*&lT9Au!|-4xd<P%Zw*AQssAxKo`_ZY-0C%NY)1&d<deq=(+u5n9M^jU&~ZAAEcYiOd>;3Nv|EiGuup0TE1hn8h3tmpPx)B+ki(5c8)yWuT82JsouVg<>|wD#$;bDDAtA&8&OAp9@cn0X{r9Umf_E;JsHjH&)={`b-oCdLlrt4{qi@7T)y^$L|A6O{q0(Ll4ndG64#efM=0&aJ44kXOPRqI)xNhv36C~g%HLWIgQr%uDYKS4Jt1MIE4sbhtOffBxa!<dcuO=o(W6aXudtQXTt9(&6TJeu>kof`KXVnp%D5m*}c(MnrU3i(VUe3a{}eIGxJ$7pbGNp`SYH|QHhk$6XBCep!vP?zBC|GVS=m?8}Bu$#rJf3&`57`W+E2%I;6-Ynf5%O5j5!*-{+;PVS#}Re42^8RXRVoQUd#yT4{+hEIA*zdGu$JK#P_3XsWFV-+jHHJS*fn@Mj2{YXS=pCP#X6pqDM@1BJ1_Gy9eO&08J9=st>AO`LSbgb^&!=ybqVIn<3A|A^wSmkd2h%D+nPPAyWFFcB%AAd+c=zBkHG510KNG#gsW-7g6T<X&?0I&I3eP*937OWH)t^JS_64yd||+R3Dt3yOQjs{jjU49h%2(yQ{P&U8AhoZQQlDp<=>mcl!8h8ZoLIZ-u-Sg9ckvE9-box=uCUmsj!B$YM@vz{pOjHW-!B=tb0$Hxr!KeE}f*M|y3%3**iI6VTunXHh_2&T`gN*Z4e=(gIJ&X!=v*kHXi=#XJG>UPk5j1fb&B-l+F+LgEt?ijZP&Z%`rr7YH?t@H#kQ*@6tl0d9Nru6I!f~zx)UoBTiF^D=86`#p~wxpv{m-kErvy%>ud2jGB7!B2H621ghGVdWRZnWkAlK*DtQ^Ar8RyIu#nRu>J@xlIp+%t{x>fD$IW8bOY6vgye4#Z1b+zXdCm{|b;4ulctaiPVzbeO%WoL5@y448NqAm((P*PInMdJ|_tuCHKxhCkY{Ob;46x-a6lg>+i5`wPbiz$d&a8%yFxWG*CCC}^#SoFLmhRvPKmY!eJw;!l_4+qnR0e!4T!2yQ2JU}Khl8Ni4RtSw{P6Mg+DO(ieetv?h(HjJtMXQ@3OLkw7H(fk;_QZ7otQCzDu$_?IJmPyl03q%m6iXfRedLiC$3xX|+zj@+*Vy0++*jfvI1LZ#*0N903TV!SfD2Q{t(PPy;jeb2lX$3!pz<l;2UldP@lNF?ZQ?i2T8iZt<Mv9RSb`ePZfb}8{<ns$Sc9Ck3Wy4SaRE$x?o0`vYd6FkJ5mN38<f0=$EbOgoIgREB91#prKym}R*o0dpdgbs`g4+iTxuOHHp61Zjckx=3bl{)exu;d5^*ZSw0F!x|d!a%DtqWB|;H)(luum(G<O33Q$W`CTEfVvQW~K3Q&Qu1^yI8$3w?e0hF>o_EHTKk*cBSQKXAX&{ko85Wc(~u{gse_|=n%#ck(*B#8Tg-+P@56g(hD}N*cy_m!A|PW`N-&8BRnj=RVvb)Bi8^}sX0+RBzqm{_5LJ72RZZ79wHAMzJJ;i_b9aYv@Do^d-^risP-?7aLw;WviuUZ2txZE&0bagT7n!@xb=h1Amrku$7LW@8TfIeM&m{=BwE3K)3aa5X!XjDN6Else{U?^Qd<H7D4$*A#1$P0TM~RYd0r4hU9{y-^0EzLa4^~dtR&#GRXVBD9A``OvQ^V{e<%5z^=r@}Qq2*twkvOktYSobqdQcQB|<4SYDL|$u*ca0tEA3dLkzi@4uR}54rU2DYX!2{AYpiM*v&tS!FwKXhEmvrB`CUz%%~p7kjswX&}_o(5VdT#xh*;_0aN{{cxV$iUIg7Kx7-nk!btDgo5KaW4rmq9kN^{;a41$h^YjjS8=T?Cqo0t-&mrbTA+;Dk@GC|V3Xxrs50YRrYxk@wen#y#K}{Qlr;+LyO&*mXas?7hX}#dgvyFGK4T2l$yJ&noblKL!>SdL7`F#Qfv2q-0-r;8+Ft-LA<!d!2((m#TYmbUx3Vj>30)NwOG^|xqkuA&>S2yI4x#)fK`Vqb_k7I8#r7kRmELbr%vRM6(YM)khNBtZ&-Kw{g-p%)l1JH}x+@D&|tG9nlt7Kn{k_;n$cH<K@L8U4G$Z7mJni&IV>+aFeakRmERD%sAU~%1vZn#`i+H~8Ip0^Dm@Q0g1SlFUYjK`S1ncs**B$R2`!A8#Z<;+}*;|iU>J=;YBY^H+yYgr8Gt&CC&RwQt`!W16DY7gl8gXJzMU8t2PW6SXl<3ssy;qj)1a`Z=d1hpRVw_E!i?~5VmmLH9CtnTQdYmx4LDc?eg2yDOKDi9=znNQ5vQh223R?f4R4OrYrVZtw@=M#k9Jbesby(A<sT$tIyw*6yh2JrSod=#Sqe6+LMTS7zLiry)K_8ZZ4SoX>HmN|N7TPCAkgnnBC?pMmRB&`Fwb~8PCy5_9RA$IxLCqK_x=f*@uNLp9BWO`(BRf~mV<U#lVdG=PBh?tuvV(^2sPM;lh>^!z@*s});)3EL954n%gbaXj(+8s3<XQ9%d#|}tT-Xj6xmpxsGbfM>)34jzzZK-Qx3v^w(;Ki(Sxz26x*TaGO23(!osSxJRkAn8E_ISaMC|?3~!d%?5atnnN%ou_+g(=!!?S2_5xyaXG7}CqNO&gMZ$w`82vJDgL2C+6azwpW8(NlIPb(Rrv%GYK*kXt^iR<lU|^*OloBh6^HSxVD2Cm`{9Np6=qv9(?o2LzM-Jsu7jV3bpZ?N;>G#)8r`M4y7o=yQ3Y%M7g*iH*-V_OWM!2&ou6uF1O(Hd>5AGAyW#e06QYz#-QQ)OQgVof?ta+b{!2ldH|y5DqnvR6*zfERe$k6B)TzoPsoGD2R;crq;#%zbX5HBc=**OTx9|3egTqe-<ZJ`8A{gBRtv<;c>yVq9Fj>o#}knuJy76t?P7}`d*ptS*Bns{MYfAbJEAQ(`teYOvYztnJ)MQ2I1WX2(h~aWx)?7t)q-95I_O1@lripXR(C{)7U!S-oH)<fX}QYs>;d%QCKH`J)<<G!7?83TDT3}QnT7iQkl#T{v?%dYh81u{{GjYI<OIkt=a+Db%T;2ovANjL~UkxLoHMfJ82-i;{XwkMPj?JowvGPqO}&#!g6I;(<~DXQn3I!)L_|a?>*0d(b`(@!>Y*cGuPD0othC=s6XF+l8JYWkh-XgR^>A2CMAPS_{!?0o{Hl}b7vzPlMyVTKax>NxR3%3l##F~DOT0CDtylZ3NDb@NiG*HA~VTwy-IBdY!xL?9|BN=hQe7%TA)+b16L+`*(l&6#HbWkXD52@PfbdKnY?>SZ1n`?oF{N_G(!toml?Osec2Rs^tGlJ=Ju=~%0%N9{q$FDh1_eo5l<SX6z=Afu%Ut~q=IMyWpum>QEUrla!&R&QB?tZc?h+yBsyWz$Q;6hT|SD0grj+Sl3pMAB9)DPqZ-kWVy!lMQMeEcw9moyI$&&UW}NHNcsPt~=ZPlc>}B)9%CdZK_Y`mr%bF-j<0s@E?VIROfLo{!`x<rt6eTOGGJlQ^DxgfApYRG?i*)C3o;B!cQ|gO(R0=-A7yGLh+@6lxHc(TNI8@d0gptE}*OYi>+{Q0KLUopcMfB=PhuQ^~oWbz}n?QXXYD5pueAAb_Xpa7_Df#op_!q+Kxj*?*?o9{KJ&rAy10QBFlE={r&DjFotVV>nRj2$G$PLSs+?E4cCX#i4KD78?o7X`Ahs{Knr6E$wSDZw>5J9&XZr$t*vWX`ZcP{CKNI>!!_rHrN&3bH*YflXgBdrZJe9qJ{IUIhE$@v*(mNYd1#d+kj?Lv5d-8o!#t}|iKOn96T204X-m8{{`9B<HU1oufimiQzeaze8N_ZzUc#7rJ~bwjoLBAF%Om?g;i@C)nGSJ1Ii?G#u<*+T|#og_o2&ZivSR%d@}Y2K#cR{K~J#5tGaK{X($GUlg<cW5@tOYJ{6d98RkS#to)Y@jyQ7NbQiscV9xwGwhNKSD62$l+)O>W$dW0{Ac6lhf}?z1u30Bhc%)*$@f!SyB-Y*<yz3U#u`&cP-(Ys4*4>M`l7@f!KO9S2N7c(12=h6Y$VX3#X6&L)qA0Q}VY~QU<#>)a7Pvt*Bk1B;MZBb}-ueK>Nj4w?Fa04VnYlQvBR^)L=$?(y(4dAjtsy#Di-6x!;v#SEQ1lmk`J(f0H$w5FBVF5jUX!Teh-z{b?4`c&l3+LDMtQX^?#*q{`DmpoDz=^wU6vV{Bw9EntW;ZKI6(-X)F}X$$Hao6kRSC6csQfl@$ksbs|TIBHB^oqrj{KrHffmB-c;DK?J<%U?b)g70FV=IlEox~gNI7Yfaw-j;T4QSnA8q)u>gflRQ5y`2Ob8(BmZ`9UzrGK7m-y7(YP2Q)pyd6SahMqFc>Rx5RFg31`5Co(rgHE3Q)_UTH;YN-L~=4)z2Kd(g*&3tpzp3Q13@Jg|pGuE8Dd;wLAVO3reaM@Zz=W^Olz+~-z*@rmkURxuKv=|uBGS8HOFq$C|lVC<pe6T@j9oCvS*7`Bv1jG0dQuw7al_aH{%-Gh3gj{e=Xm`fy*l53RC%j$ls7445j}-5Z!K>(91r(qpl%x2L4^TC#K{PFDG!#TGG5<=)MFRUybvaaR44BOph}uMoqLOK}0z#e7%ArIIUjEL#=Wo_wt&C4P6M)%eu+@{}D1JGdU2ZPVqe;j;zS+)K#0G+4qV&IC+6%_BfnVzYET&-T5B9kS6$J0U?-|0@!8;9LB9@PpmoZ|%Tql{X(t4H9^>TMpw!ATwQ0zF!T`6yt{Al3(@Hz>&<h<n!eBKI)jC#HGI*YiZg6AroblFZQ2l8To4|mc%#9ou2?n?6qxx)5Vp(s1mLFSa)DwNG%O~zK_z~S^%Hb9kValaipWqrQ|A~Cb13B8*UOF(HLobVXuuG$3&`z8<&2yt`AD#nL)+@B*doWu!YA+4NV_h5O&uE4a|WC%AQ*Iu@h{2Dd+>m(L8M!G<Wf663W-p23{yCtE!uCVCrW1UXDmnm60D?LfHF@$GHfIWSdX*D4B4^AykCp>TX`t6odJ>1wQth9@+yx62ra<-Rbc7u3ambpc&OB~X(JuUZ7;GBi;F`Qs{0l7C2{i*p4LS(8X8pnimjECbpa{ki}+(6@s9^jAQSceUBaJJPAMCp~+E|e$JyW-9^k{q8-D=f10#r;9x$wFL}0lkqVg`05;0P^LqaYu!x&b(g3mE6~oZsQP*_-5R3sIt-?wtzM?_x*cvcXj8lZe_hH?eeP1Q$$_EWjhHI8kILcz-uA`jfU%CYj<#l%5-xL!lOhJo`8xaB~-jdl6so-FlRdFdC*bXI_)D#cnfok*21m+47~OAI}!MDf-OLIMLb#(0K$gI$(NEjhPj)u#%`BKc{?ocYiam`yO6$$$Gdc5|EybiaoKW}U`YdpMF1&^xV4$8IK~B2kO5XH`5BIK6eZ4N*E|$lZ9b=YFoNkEH*^6?NtO)Aa2$24VMjI@C=!~W10n|<{>~FzP#5zK92UdcC>RRIJUE#invDk(C=A1snrsK?XdU~8qgZ7&ZzdaVRH7OouJWF>&P{Nbxm}<G!bSN+ugP7DAWK7P;hjgzKo`JyA;a~vp2Z}dFYTh$|E(KWyLFS!*+td8b(0wHHD!)S=sM{{?{MKbzrK+I$F*?%Ql=}13#+CJpw@69V5NjK*m_)zjflD<3RpYe+Vs*X8PcZ=C<>rGp#W5sbOo=g)Wp-QU#ZWSUnG~rA6=(uiMpk%oq(r^^sx6zUWK+UeR0VBV3A+pNveQtxgB2t5>Ym&(n(4vU=MK<d2a7}?(o%a64QgkvDOGuftfWu*BN<>WfhAj;7@lIf=^8n4E!Q18ILNtrz&rUYl30H&drDH@8|;538)arAR-%!@0we&w>ug*Zj@l{y%1&e`a*rBKHoKVih7!S8xffR$pp<3$l`%gRAt&BODpZTR~P76lBCX8olsTCFLon@P{2hDd;BZf#2VCZamCgH8&n>E=T*K)zgT<TiWa=#Z*s{qpQ|(u1iN~bl$mPJDwQ_@yFM{{*yDL*GZf8Cg)f!vo0@nWxThlVI)GjP#M;5<M!;!8=@S=2O&;M35V<o<PW5<~^XNndwQo#!4>4}`DW=x}IvEFD2Ydr(oeO4=RerSVgWp&cQ<vI%H)RM=FU3zN*a9A~IE!__`O&WZsza$vkpcN9T<!v~o>k_xHMJg<+;^tKUG6FNhd;IFrK4M51)~5zgD0Dte&PN2^oZaZ<W76IIg4{VYLkuK!EV;Tnd60u6Iihtm<^ut1Ox^C;wb3L1rj>sofFQc5Pxl42BxivNus3JHSlAQ(;C{vz9|)1k9NC7mQ7YR@Ig87KfPXy?5wP(>#ZosBXf*(>#-qimN%0GR}=I>1Qt2aIIZG$DH5<NH?>#ph<}c(y1U=1A#+8*;{B%;!QCCf$Q*AmcQ3#eWI8kU08YkS?)rMxA%a3|O}6-^^3-e1F1&t#m&2-~pb=2XwDdSY@6O}In;8~D<0IV$27fGIJlJlXv7GT(&6fSHU|T@Y_C`3SRTF|BN)SOxFUoU<iEp6xJRgx;<42ql#6vWFioJ>ya?fRj7Geu+A9%9CjLU%?4Aq4ASI^taf1!mrems!?$%k5CB+^F91?iophmbhqv099|T{Tqqd^Lx#&`3Yz+R)mBWz;g1`wSeuBe`Tb_6uU^#El~|N#+W?P@??>Wtbxf{!EL>5jhG&LMI5l0Ee=nR)^W82<F|?K?>~eiv~k02p38AL-CkqY5Fgvqbw8$VmWe~14=v}e<-OO$>^~vu44_aC{VcI;D>c(CW-DIvAQj=`7O%ecqX*!G(oED4=m(jv{+_!TtDxO8;a1>c+M=2eKz}$@naMz=(irmB8(<&P(MOtTam**yvY&Up}EW*Dkj(cxowAgy_SmV!Vj4kvNggP9d2cU4iHEclZmV-GH^7sHiy3zz%5g7<kad5mH#yx!7R-PW>c|6!l6zi8YS}ZU^?T8t-6&!$+_zWVcc4{bKhoPU`%|}s#qKG68PVj9-uG6s$*(3BVyPfCv(6ZLepo(m3YA&R8zrU*9NH)$^eCupIEZP;8_=U4>QIbTTgXQmO*21)K5U3{RCtvOSgkXs7>RhYYmWSq$m8-r3du}E3jLm$sW?`^}Ii=R0)(|7J@cn#pc=>0!}R5AY!Se+t=p9D$1t}I4xEK!5z)K44^OS*=n&UaueX1o2QZY8cePann=$m00JGDfQ9sSa~OD1q7#er?`5rqMBfOR^WCPYmaYc@6}&pmjV!kFL8en&Oem^#hsL}7Wc({QNc;Q6c|@F0DbNVW@Zr0MO++(pwGFxSOPKqpP%2DH19i`8w2j{M2%KAfVa^rsQ&R*@^i?`Rpk<5_ZXM)CH6i9s7#l_-9LOZ$km*DQ6Q)h%YwS%>|Ar=kF9l^CKn!|h9$8vi1BAcwQ8vKOpqM;r+KQEhPNO+UD<Rj#nYD5#^y%$?QV|DoU<0MM4xrfCKSGQF4F{d0@`~EHhdv$I^%KItD$5L&>FV9JzT792k2PMZM;zX$207rQW<Vbwt+&I0fNfHdJy$$VK;LkG$4ZkMeXK@sylPFDcyVg9x)4FB2_7{)LNv)7LJVxz`8ksu8N?I3Ev>N&4wODBFw8X6=R0)8|2(dsuCRh~{;dHf=?@`DaRTsthwdKV<xyx2NBTfsGVXZW%MewF!e)1LG1zAjU!Ic;iL}9(6)1CX;UI&}dL9^Dwm9Jn-<UV!n`30X8RV}L<*FOw>+ARnVmhbw-o^uBPyZ%YcElwbS2`W9#R=G6-|~`&v1r8&vNgNlTpAPTy3#Kr>gmhjz*$1t>wdr0gDYbY%+9QY3@^?^qwr?0ac?b?ru_WH1kGDZE~FzBaZ;=@aEGYV$Q=lgmzD#Ed@Lhpf@Ui=lwUUupX?|tkM+PmL-{4k-<FlW1G(GNvCmhbpo6<-{_BWfn9}eP7s6sJE_dLtB3&S??j-9mxgE9`pn9Wu4tbU=PsK_3cA6~gjUz^zv8)F`EP`PFkyU-^bVeKv2W3!0{-cqi2ixDgMTa4t;yOZyc&J0e`l49AMg)uT$NJaT(PVovqE5W=@o!aY{<8=kPGjVBdiY@-=d#SH1zLi1?ZCMc)^+F;4W|gke>WbZ0$F$}$Ud~`MK|bCUmO8<9nkk4L{(D=5WGhgFD=9H3>(%x2%~<JC`JK%2XXCH)$V89Hql|t_G?#4=HmQ=uE~9YleQ~wl{P6bgeWQuAV=hy8j1j$lVJR4Jv5wjcJ?yAHB}s>gI*EKgybLVTrm1|FfZ#Y#%KUJ$Or8+CaDbEott~yuB59SL0vwJ@-t5Dv@&{l?7_n~S<+8rUDz6!e~K_KcJPG#r+JzP|A;AMzfRsQUjn6qn;lzW+aR*Qx^e+tGk)}&Am!&DI1ju7rI$awtXx%}?=>mYV|LWMiO>|mL(=%X2w|#1EBw0$M%fBm2C26XUf#sDrD`HBM08tSv@QEuTlKeQ`(b2II)b~;8=nNkQTxbCb|iD)gFlrFz6^BbO@Ir+h==6}aK_m}GQ)dc%p-hH_1Qbl1%Ortrg19F(sUwkhBP5gDHXZ(*o6J4<OWiav9qYsL0#Rq;)4;RlgdFID?M61G4h<enW#Lfe{f*G+O3qff~P1h0*rv*Y&>rVrmAKi&UxcXL(mCZz<3Zawoms>5#!`&9A}+d!Q)_onS6aSWXCfHUwcUUyB!Y5$>8!AAO+Z~ukz|i!pG6OR3sWM1(ua?i^6?x$mP}%0aKSy-uy>B#s^(hLIwP{0Z%d=ql$@|Sa|cM=Vn`EbR?0)w)>RwU0cB7Qj1Bd`U(NatcfF6xUpXN@*F70H2`F?O*F;Jr<PEk$oSb&hp+qdasX%=1k^Hy!6>y%TdR8~0w^YhDi5q^Z0go-8PsKs6~*m|aOb$<qP~XtQjqsI<or(+27*g_*|ZQr;3%r*75}WzpD*JT2N5d)R^+%b1j&>@k`dBCm-V562_oz0PSSJL>PD-gJT>XE5j5)-YD8fg$g_Xj`Bi!TN-8QZw4GP!a_4j0bWEUpPA5Ch(T|*dDtHk2H)Kna$32nZ@rjHAjE)=8GSekxk|#!R$LwL8+yV>P&l^BAWZOY62E$+Yu9)(1D&yk_<Q(k})kPpS8E{7}NamyI248s4Wn3#0%@j_~$38<aaJh<-o#lF+lcCr7>(vjt!6=WWMH|Us3k+Fp(liR?09n6t{<nUSWOb;d4}}&xG-De>&hL$3QnhX5^DBAa>EZ+!R4=_<`qYf*yza~Q-k|=J8z4WLZX*=cnvVo~$gI^IF));CC35G~0SUfap|CA1_+PLerx78TnqlOm4qwRMgIyKHZ>sTL@+Z}X8SEz(DMP`AXI*T5f7l`xg1a2r5em}R|Be8h<J>l#qem=MEV8f`g=je-snjtTQH7H1B;0!p0v3>gBqz97FI)=@Bc9;BR^|%cy2@sDdd7h*z+&fB1g+&+#^D&B5|Rm9Y0^l7?NNY1IY|fV=`_#tkVqh9_&QOW>F}3Ch_0p^czl%u-pRe`gE>9UXt3H&sEhc(3wK?4+^GfU(7;97LWuqlVr^*g7ld7O?<T!V0<PJFAD5F>($|3=lsM{7&bQ^<LDIfEXvs(`?l)z8i}Ij@5ZLQ5eX9hCnBwyQn)f=dwjq1z0i`Lg`w%Q7^@d+W{ew^XRcl~Y7WUeuwE`b<2xw$=pN$6Ln57t4JJ=+;xnUWYrxIoF+<#J1_WIdFDYy-_AdlogYwtu;kK1UZRvhoI<NT5=s-WS4=+bbew#BYwy2Zrsmcx_#7wWkmTz;_bC{$cqwZf<2a9c}0gWXRq-1oF_kYlXGIWUyK1(14yn?&s3+z@2bw$!m7P}>Nq!w850c1Q;h>$d84OV&`;PeTE;5^r!wp$=7mmxFRkK(*EQ;<#KoJ9VpO9rt)uy$vdOZOY4#!u?VdOVM)(>8@DGiDyI3o!hRV>&}pPgLrBtC7@#o$<Hq$tBZ{;D<XCd+{!HAxDQL~c(k&P2NyK=ixb2=KC=y#yoE^a-XvN{E=AB?d1`Lvxz4uiV64%IHTc$u@I=cZ?)xO<SRs(Iuv^J6e8q`>b^ozrshg%tAt9t1P^sAzj$=z|fI-2!5_)OUs_PhcrBBza?*rqhaxulZXZ-(i+4n*-H~thT7xw!yAlBFFZJuiaoJK|wqC>_kmHt2s(bHjSk&_=Ky}J*dY^%O6kPv!MWWakpn#m1_QWqdbB|dfHk8%kriMh9weTb2}HW}6Z5a|<MR2TMp0cUWB(q$!<eGFP@VWNlVxhbelawvwXCk&sDbi^he@CTPFX8TDSapiwJ>eHTF2xl)8_+ojme6uU;Pk@||xauWE4<SVozTx{B7Q}@}w;tRP_Yd4IW0b#j(-nZ~DE7(PT|oDh-%1%Iy-Cus63gx4f>%a>{lwI3QpfoD>wir_A;n4}R+Nfsn{;45v}Na1A}IN*<;GU0Qmyw4#7KBDY2QDqzu}<7%7JW^>_~ifjWwts1mU9>#0~ssZ)!X;lbKex0uBi5kZ$F72-AxO=7O?TSE!g=lvVatyGKp^5;zoENDZO~Jqi=No}-YK^fo;nqy-F@n}b+sEU%%PZx5+Hxbn}u&R}Z&P6wVXNjOGdqW{+Ov>c>g)kK8aR}Zqd+YUHQBCdSd3p+{<>#2RI&P4;@%3nv6OeWPE4TAO6!DE=|ND1Wc3$-_=<##`ZfU|I+<@VL08s#NguC3-81jviG!-`%(=_kkOvb4u~M3u@(cALVu|E-0y#ZtJQk-5BT)QtQ1sANx8v8P;N)|MvBa=TZU`y5|keE!q|e!EU0Z^^o@b-x}H&;wAxsU%)d4<3_4-#hG}0pg(7`1`zaMz%g5WL9Yp^erG(eG(|FZvpGc0DiqvdDG|JT~Yv?yED`5CrfOY%<CyB-d7n|q0L57^0|jQaPL_UD)D?KooNCS$4{t0-2WTkO$%dh2?{TkorLS`#fLBvoBfz_xl9J<ITerZ@fKzzu-0|~yT86{dw;yy>POFNC?_~P2{8tpcY>Ut*lD7+nE*x*6@-LX-`J!g>KPkHYEB!q>C%O(&hH`(yml;IxCl_lfo*_U7X(VBofEsh11As{7?tiRwXd@vUK!L{hYh^BAMkyQX^mgLG<qFQC~T5Z=i~JKlg4jnC!S$suDtKPae2pHKRMdR^Uahal@8UwT0tGD7AtnXkcAirX`z;}$hV~AM`N&OL*6XYOPFY)1o8>H0ye?uYGQhvHLg?2<imLSxhC|`8CtFEiI5fyk+LpPPjDZu%ZLEaNx>y(nz+7&9ND0Vbsy7~{BIJg(kh=3at(f0-oSQgxpdlYCMy8$Nq(IB8ob+1S1%H>y#VYZjzhdo<CzjV4M{b|#=HcB<q~KzGE4_d-dL=+gz0X0K&!o@PDD$@tcOcHtmy`iQ7|M&kv1(u2T9S?4M9J2`5MkLf)9ua!8yw^QRaA{U#LRET`$RM9*QMZ1oA$_mgVt$tGB2GvtGAVEmA>FnI@}OxP*gvCTksdLGw`QiT3$USw_{I|9}FxVaehjq>@TF+9Z3r9=1JXw?eXW*;x5Lr<u)B%7FmDgfM%bM_W%FZ#4mgW3VM-)!%P3?&t~HIROPe1<35omnPUjq=lkYnd$g`%OEcD`mWloQcL+c7%J0=D(fyDKqmz=*tebB4dT+~22-F1#U}UJGVW00?3@X>MQv{?E0b_zWPmtW;%I%5P}7Y<h<c<oyt8)15HttPozYsdouDBMY!*T{I0YTxlvOFp)@k$noMdzgIp47&3U7q}iVl)rr85{~JP}^g9s4)pZIr{Ig+qaSOgC3D3daN4;Q<wX^?cIQHGV>R^z}FEm@kZYyK~MgL?+n%+mh>9jW;If7^XCa@W7l(-ST{7TV-j&gz1;lt*hjS212E(XQBQjatX@1j{PMh>#Rg}NYIt4!PYz>L>;ejuoWgyF+eBmyp7?xs>enwCzRbdLU0|J9Uwl99I^he@BnJ$aTtlPh8d_g&@U_l)0k`&68H`915TndZ3qG>D|TH`Sb4@XrVxinx<80h&1iPuj_eKGv&tI?Q6wkO1(E1K@)(qv?A<eV3_v{Ht<9iRP{$z&vMxuX9#O4N^HP;5ww&8NicI3{mTjjW@W+uYs~cO`#jiOCc!D(wu9#K~kWr#gsAiWos<5fl8Q&KI@6eH}B|K0m>esejdufRP4?mJA{mAX>H)dH$J_J7aKl2#VBhvQVz|C)S0$i;3V#W$QQ`$I1!=iq+Hn?Rqe8Q;^Kv9>?@n#qIvPuX*S(X7Pw-C}oJkdRx`2;KQ1Fpnx*j>$sgh(mgB!+v$FQbM^@2C>!MT30hme3uj=2mDPjD4tS_qfNzP4?*2RpN2^UqmWjxDU4rwA|wq_yZD#ff0<?_KFW4M={p`L119OJ$&=iH{i9{hz{m_zw#UX;}J}lYUO@(fdHeln$sBfDPyAM$Ic?)Gha=d7Yr#|O@VApKdsnTdmvjM93L)+7mFaS)70Cc7VU{q*OAs!DC}w#OIQQX&m(|S=Tk?)wUptlW6eD0y<*>D6l8V$fW~T4fD0g%#mgg1c=f(bMP$y-CeNzC-y)SOB}#>*j{e_pkcp=vd)b0TRzTu;s;q(dO%Eb6jm;@t%d`Ot*;a=C`C@5<%zzMZc_P^R)%uM!UShDI(p(S8KI@tBFix@H$H$oTf~Lx4&?rBJXk4zn3o}di6ee<uPWmw(;{36fPHFf91lf&hh(|5?-DZtzdCV>0*ZS}AQP<C5b4huWF$kdr@*jizFeDThjJU@$0cKT7h_!7J65udP@)=iG$^sa_`lmItZ$%Iy;6Me&giVYp`PjFpIsnd5URd=QoZ^?{6vp`?1y86!J$S&~F;@m4EswOCD`fYb0PD6QPU(Yyy#cUNgMH4HD0{e}{v$;L776lXSRCabG|p!-Fue-iav&&qHtWPBL^cP*I}v5td)qJQ$qZuyg9uy+T9yvVZcZt=5M@Pr9n;-#m(*S%a1`unl)DWfQz~PS1!T^upj7geK%df#Qz_&=2q~+|XB(7<>O<w1&A?<Wq9&b{!yzExj(n&XKzz%}5=Hv}1&xvqY$nCfUt@oYIa*bkI*uv2a0)6K6g3@Zm!=V0_VHiB(8z$2MRU}{5fW<T=NMc6fD}xU{mCj*Ffg+5*~2Hh<q$mH-$RVK*|V?-wZ8?V%(yKa?3BdVEw1(O(PEF;KAJDXcxaA~+KCpKP|YfZd+=#`M)C&f?*8CBJ`z1(OSBJapv?<(W)f(ZyqOS$Fglkso`tPD)GQ&*Hmc<bbn{q1>jnuy^;0|2K$lq%TM5q|HC=E6^o9y--aT9m?su_Gc0J!mP7AgJry-rrjQVE<A&!|{(DW0BK;w1eW(CFcO<<Iw7FudRcve_Qj4ywawUfec8mR$lAW;uu2Q0a_E>e?vVpcp1&PTBSAey=2*6T8GQhL$UF7H16W;`!oG-`S)yqkT#7pnih5hSdgBlaW{ru06(Rx>A?q2MdS^ti#sq%dHm@fCf{Ve7*aaW|HxNasSSl^4m@ZHNjj@>}ky8bo_@83bgkCfvP=PzTa4?+mvf609SQt52NHe$X?N8H5?XBxG1=OpvWf!K+ZUN^He=os1P_lQOsCo32tNpjSZ%K0lEPpLOII@ZA5n4~;x<ZGL0hU5_!Uv_6L18~-1}v;u9IFz;L>&PRDNCJlIl|A{yFdd9FH=Y}&%qZ>}!nBm!8RP+{z$2}lz9M*D2r2Uzh_Osv#Y${J!-I6nR&s&C0?Z4Oapg>3{Y6$i)(Wgm_B@q;cTem3*W3|&HRW$|tbU4QmhS2W_Vwmz5#fS63YY@cM{DlkS!z0K1MVGd2CJ<`h(Y+?i`<yV;R-DkfXcZR1+=M$!SL7@Wy=WCncru!fs(!>viKrKvBm*0OHtIUG>;2;^j?R8L=oUvQ(7orRB#kzLFcH#F+Yo(W8jVCrf8u1igK!7Y4Q93I1a>nP{Gb5OKZaZgZGF$KC$ZC(1G62n6;$OgXTlw9Ea;ie<niQ>ueo%#QeS8*uo4ymzb0}uzg1`Ofuug_CPf2M_0IC>n+~64@YLjr@-(LnUBGD@;LNq2z&mD8_;R)3XlzUT<01XIs3QgWkdyvj6x_smq7M*lC|;jEO09gR9TnEnp#{N1la0&L%{4F;T_DPA{cWsai6#L^quM1OsXE1ZU4ki_ZAr5Dv@B?A^`)L1wgmzYZ5T-eh$1&qAOAd%Q9@24KqGZhZCWKbv9k<w8RBFoM>(jL))+)-$F`sBXScHDPXbkZ%1m!8#}OGWq|%+U`9fYKT$0nlOlU^p!_H`(Ff}s<3wtc^^KBrCIAw>o1yw0p7XOh$X1#ynyrZDXy#Vr*1<K<T7FDMvX3C~HAw=L4$!?#(HJxMP>NrVJ6Bj=Pa`s!a39&kMLqA?&4#F*PbWA^OuH(Q+cHjXZpqhF#drXB%kSUib(2Fq~qI!YsK19}Y4tq+P*#VkT7vilav2{8a(}D+tSR@wJLej{xIl-upI2<fsrKkZ4r3Ag9Kc#!YClN@0Q58pH@Xdg5<A&Cp9YZGQApj&y_h^uBoqZ=<fx>H5UaxW4nky(L>NSG1pweqv2z%#)89A!a_?nT=lvR=OLR4U;)`O0N5tgitz|U+MJ{ek!-Ub$86`7l3P=}9s8OEGaks#K-<f5V}okJ(qeyLF4JXt=JXyT7!*-r-5&D+C?avb)GIEW7QY|`;~Nd1N!vEbW+c7Jw-STOUL&mB=2IBl&BkZ!%@oOos%-F@%^#V3gc{wkbn`srqSR5q(N*YtiY>tOYqADFA*F$D?=<weedsXeR%%&fDB&Gq$70|bGFES_i&r6bmXvjRknAt{-zbn|i*Z%Ogai1`S52(c?b57#?z&60uDhvZM+KZAwv)oi2~BAOy*t3n1^Yp1h&@e?!+%%?%3MADYhPIVvpNaRsX+Q8D`o0g(noO3kvkUp{p8+xFSGo?&_zl{Oq{;cEA+B2$GSbM)b1hzoojW{&^0E(2gaYi+{r-9pKB|3#S+WRuTY&F2X1*<e7mEMP5CW>N=J6wRg^^J;Z6B5(IW;f^@)v-!u+6&hDjL-x&LhI;BK35a9C|b>b%sA`mWV>ZtAiAgONll22VmFs-cwC2y{ak@cN7&oCEQ10aFCiS+C|DY@xM0vh%@A91cvKe}Rqx7&kanEE6cdFGm9EjQu$wb3<=>8d_&cb@avOc@qxz(d@7u}l4?eHHmbfY6xO2?GFVQX|u;c>SbIl}AECg*BJo{w|plePK80J+k+Gr-${&N`tpUVZBaWkh#ZUt3)bQX5u#psX;0Lp(~DiH$aisfg5=2C)$x<^m`0Dyz5dnrMr8YPzxfSd4)PH{b$S;ly>p?6sr8{G*8_#0XnEuB~xIur}T<C`dCm4g_#WnrLTGI2g($Vht!cnB~KZiOMblu;-tffqDB08Z?ew6ZkY*HQXu#FVyl!g&s0*HYifR1`b&q-N}g!~Stt$04*5eMIu!L;Y{AAW^D$03OzG!1@sQ3l2W}c}Jwzqtm23saGJfN&5w5C>yNuj<l$kwaxDX#P(b~A}CR6I(&d7grNy6qTu-vw>HaeJhN1G8#pU{id&K&|8I)~Q9kQuz<vzA;P1=$8fnAX!WUgu57a@fyyz8G=j25KZZ>B5EdN;M(IV3#LvWp#FjmgQ$xQenF^Prg7Re-xt&nAHW5QIZ>)@$|3(gz{>wl*0V26r$Zi+L_NI=7<{4}TR%TGC{%ks*vcMnbmf|R1=@w8iC8WTo*nXSFuOuN8CB(fk<raykcoph$pMqhEUOI8&lNd8`Vqwix}+m@VrO>P^otDM~xGAI(v1N*@bGQg9o6O)@jA&|JE4{rE`i8>R8W&8#k9T(Q(h+1-;T;+*tV9CWF@?ej+yGS@Q?oxO)261YTpu?MXrSU!G>3S8BInXQ4Hj2tAzR*HVM_r=t+NMx36XDi~_ePc|Aof1|&eNoH?Siv~4&06c9y6)SPz{;l4h6@++J(71#L5M-hCr;o?tyVd^5~~U`XB}A>|@3tX)Ylj$GOc9r0;l-QEC>%JZ&1kSP;p%o<npil{j{Zh8jGF=fmttx{b?XQ}7C~;w0hgTMFQJRw(M*73-it-vm4#zck}KTEAiwTs21E2+H_GmPpH%IT6VAc=%^;M4cnXe(KxI^Z*5Px4lVoECaIqo;=MfPZV6G<&A+vW4EJI7;2V)cw78q<8R(lp6WBSK^sw(O8uksUar|p9yy03y8%#r6ExqJrE8KVWtRtLn>9zC5$)9rAQdZ8s&DD-k$reJQpb5pG{thY`a^KVo(Ti%lduB#zdDhVlPBayX+#l|!jkyy6rCN*F8wDDZiuOPSIHKSi{Q)tP?lGV@J32iuAP7Y`IL1~u(x+Raf5)=&ruwIQwW2nxtrkN)2KjPIcZ`}hI+=tvuazsK4b(y%{tkf!{mV-;D$+XSfoUZ1AZBpX4Bv11EKmwP$2}rM3Rq0l2?^Tvh;BTSx1QbE!Qe+PzK5kc1xhLXy)z;r@vGsr(Y#8m0-}Kq>?$6R#5;7nZX-jk7cnv#SoU#`J>IH9^}iDjP93TPeoA)HYdzNL-WIF@Si1S?4d)Z<DvbR7~}^BNp*^(;k_tZBKkuqm`T?r<a%U;W5K?f+?p|%28`Wug}{$$*=K;<nE1B#AjDT0FjN#<P4_;Ev@c>%!<K{!iXO)QhK1Kc$PYoxK<cCcKe=~$;O*n+&KCxz4Lf);T_oM(V#muKOVk7#KRF6&IiZ(hGo|V3&x8qnY-UFequfF??8vY3uYwZ>4i~n3CF-b9UIKOj9bP(O9n0~ja!}Tml4yc0CEWwRRX%{$Bc;Je-24ltR6#fWAJ*2NZjEz~ktqrFscziiF4GdZ$+&Ds0>wkjJ`&$@cGrpKjgB8j9S#cGykLu=U{AzJEhUWjKMJSS(>Ej>?0=t3s_TcV9JFRYv0OivcSNoqhd(gg0O?)X4<!CFa^#Pei*j*3maoeeTzu;e<2~_DcyOZ<ADW4u_qw)&jmz*>8V+FeDwxHVl-3o5mniwFhAFy&iL3xB6g&UUDG1bA?f)ksShf4_3J!-*$5_IA4}8sclLIWB4;QFMeoey+t{_;<{w|1mhKsXD+kcQAyZ=B~*HwG&NJGpgYN=8&RHw-*#hp4$&!5vAw=J0Nsr3$lD0d0$yB!ulPBuFIUuN@+8*y;8VUV#j#O0QZ-MV~yx&Y&$%A7uSky4X?O=(rGI~8S9Djkb4v|t(s&WO-@6A3LafC^|oM*0;B0kf7Je(lW`O#P$0xmho<$MjT<VID@UN~DkLk`Rm#`FR5Oqj(u$)oi|91@SCynY$F&!l4C;Y9+W^U#lnx1sH)CIU0~kK^eQ-zkehYM(j5PN+5MJL*Pt?stxcEVwha820L7Mv?2hZIgz<S+q#zh2CSdw<Tv_DFFf-s@~!+mA^la=mX+PzJ0)AnL`ak42!t7Cj4;9rIs+F2F9Qu<FGOa;?5A(Se+{miKL_V~?eQp5LG!t5_cg+ic1^ONp}-R8BCso_LWUBFNR|VY0X&*2wfj^vpB@5U$jp+);WG8ab=ueoTTZ>w`fgP<b)TCp_2j0kx|YeRir&^%&5^^S3P!icyy9K>FPmep$%-q=4$;ELRIV2a2E_ED3kQwtqCqa|#K0_mr~(^=rousO6j7$qtyR68RjgKE*j6yC*Cr}!!U<y9NWE9(U=FGxK(!4(0224>bgXONYZXx}`<6rAdHY3BFw3hE6dSL1@avknu$VOidpbo?_);-j@LE_XYAdQe0J5v0n7Q3IqOuExujCqI5Crr9fq0jjH)4VUgcumj(p-*Z8c4;v_K*#Nx(<^B0e`Hs13+G#7NSn@R#b2O3VUT=oLB;}xoPZIIhC^%QxmiRh`<FV3pkqPEg5jXI6$~QXB>+|UJFyy$Wk#bz!(+FUY{1}$P)(OnW(^a&Z^>gxk6PKNaCIxQ=W28%8(*b)Y_(XxL~FpLt#*$n1b_Tdxr@ut4dP^Qw428WwpY!0?ww6_@b&{^s_mGrL#dQ?c<3>q)n1oYw>QTvKmtNq*OC9RsUvO!|KKsTz72ethjPv3f`9<%N)<8YO2gj0mYythlVO?RHh=j2yX4uHB%8W*43-RrcTuqONLjDin%4K(B>GjVPsSXAJvTIFnJNF5f~F>nm@Msv>=xV5W!6g64t;MrU(xj`~(vVErP9n6e$o?@#<#cJ_AAo60V&XqWg!$=j_8uhc(~h+Q!+`P1QD>$-<~;Mq5SHDpi>bg{cqGLnrg_P&Xb4(D59aSl-8#sf@8`s@ono!hTu=LW{IkscfL8Y6ifh+v)<;?MC};;pnegHX1}o)tV}cCl4qJ#2^5cBA~DP2j7DxvW)hx4F#*5JBV^0I#|CLKf_x2)-k%4V>xRO0BPgGS8+pWu}>3TPa&t`a3F=yx7~~_H#$XRVfkndP;)r^dVfyN-hyztwstF0l(33On%T9CLG8_9gswStwp6SavB>&dRSogQ253HayhVxV3hJ=GrLtUDE-J{v%XlII!41IVR><1@?{1fSTlK@8zATtUTeHAuBiKC5URg-aRSOMU6UtVx`0XJ@MUUF8Nn>*~XA-Pw67Oe}@2l<iz+6n7y2sjWzZN>1V8zPXtzgBQkF>m(WOc5sGMKgO62%P2R~B<C^zB`nxvp*R^0lohd07~bw3hYkn{&}A{Z_%sTn4bJOM>ijFgjYY1+rRZ+188sykJ%38aKkoriXQ*Y+vpL%3L@W!L?#^$J!aYt_fkU?mE`dx|kqrAKQ3w0om2KcH2e8LN)W*Kme`8%L}5wrD|=1bgHzXibLER)BeVFRie$NIdG^vR8U~3puj-2_jmZ($G?zJw(sU1o4bU6Z?!=K0XEywatPM5fd(r^^WK8s-s%3e$9Q1eDLKaJS#&El#pzBPQdtbD*Nu-Yy4wm;=xv&oeOhUfrs?yMFdKEFPIZ9+PbQNIU;58lKU=kUTQ}(q*R^+QLCJpEoFGX;34UMD^<Fl+u38MFN@)~kr%dYf9)em`Per7nG;H48Z|a>Kzfr#Z)J`sB5P+$rc8W%d?y{lybO~I``q@mFs*D7gs!=9Xsbiel1gSyPl}71}?B-f)1W41spt;S)frbHNg7)CjAhR%;)JcYl0+6pK3}AxqKa(a&7YQC{C{Pv}B)pr8+M(EM-&%O+vRMpThA(VgE>g2B`-OpE8q@~Wry_ZS4#89vzAP4Jb+*gV%b)v~^i{`Xtk8xiYD85~R2@0`V8{O0PCn=6#Gt_6t|@iVMF`z}@;>&@$!v$vAC$Q1`pt!xe4`TjXgAFF-f+67A1821-lS>#_#T{1<NG=LX`GV=*b&KW*${aR4>l*8T#&eLD&LFD*^f@#8GOo?%%&0fB#bYAw%830zJm)9I*CZ4l>c<b_Sg-=iR8Hm>HO&Q<7=3)-AxuAjWE#IvE_Sw4dMLv?Z5DmNgE^)hHrR1i8Opq<<F-R$N(FtYcsm&-mbgbL)d0S5+hU66G&qNeA&`H+90Qlz=se*kKbZLWJV@Kf46?$($N?ta6v+8#9amt>0=txw{k^*aD^Po*>UH45I*eLd2y7Gh!zXH6VBSyO#|2{{ckVs$jxb0OzRr#Sw71PmplgZdEF`{O)$2|T#Vnc$jE3DXEqLB?s1NX_>vGwun7qk@#Ed=a>mb98v;mZ@UtpcWE+S`L!u%flHgZGLW2J}_A!r#>ATqV9Q9eto&)p>;9xBWoAgJg2cgc|bNY@+Q2pBBl8HJ~Lr@3QiEMs9H8H;0y=QFi01xQskv8^_O-4`i?DXlcIl2xOvgK75BrZosD+|;t++212>wlvDh>%drei+uQi21YNHJ2=lG~MfP9gSYKOpYFpCpOm(;)x&YPJbC0Rf7$Y80qA3LqvjFC5eLTv3{wv%18p<3f>8+={cIoWIo%EiZ*h)l>hR*pYWl(!+!1U<4He4cRHbT&_NlWa}G}VPJ6D^sT>j&U!>&z_}hhHw0R<?l~J$IK0k&m&QNIX<bMwj&Uv%D#%Py4wnzEmbCZ3k?!e@M4=`ZggcNBLOYpSPGT1=yNFeF)I)I`85J8b5D5{ExmZHE`6fl&!;bHjbWW8kVwL!7!rCQ4_im7!Y%2gkqhsGXtgR<2mnIZ%%FtG+I!0g~4@nEVPChQHDF-3w6Up6JFQL4`-<Fly}<tY?K+2=&u&mhF$%C6cx%|Tw3O0`%vDyP7pd^`>OS&E4^s!;1j!!Yk)55sS<<?oAOmY<yh30KFjre7JJXK_YHC5-fAbd0y9_}*K-{k=d5{q@8&buZ)c$f%g+z|w=OYKJIrq4)!#=>Sf1SRlc|HWaEt9NxF=TS(ozrAchnV4_$HA~bB<&t2Ph%Zsk3=%6#hH=S=kRijV#80O7=m<iWxkIM0_DMwV5XJ0o546Np|*=#Zy3d?5m-el?&-B01~9eM@atbnii%ND<-kM>=x00ACJpku%Jm(b-o_o!*Z++ba0(Y8Q>o8VBQD3n~5^CID`wyUb|{nzO$_;JM*BNi4G7IO`bdUpXkdsK*5R3<!)*SH>#X(2Kvk)_nN&!>$zm9s#Cf97X5^6kCA`|sT6^O-CXj<wFJ8yg@w8$`k54?g%1_KWSJbm$-5Bc#ze{6`-;8a+mjG|u;?gYrQbJAR~(dOPH&o_zP93De<pa?Uv6yYr9lvBUXs%Kk{B_q+H!zBeB}`n2Pm@28V8LJ6rq^mb1F9i{#ay&Xl#7n`G~o9-O^e-Go+e;A#FRLba{q_U&;d?+XFC*h<Holke?{G~US@Hy(BlXS*zNc-t~>66mwj~^BB)X6BLGd1zzqz^_qzdg_BO&2Fi>8N*naZ>sueBdOFQFiP|p>+0Wy9Vu`Pbc4;?DE~+nLdrr{dKpln2Z@kAsVBD-}8ZUNG%lJvp8cxuND>{4-y6e!lUz`^8n)52olzy;<}o)fzam<k%WXQq?a+$=sYmq053UiNQU?<kkCGt%E5xmyKpe^UgWLj+Ull>iFK3bgmFS7Dr-ZmI&3uZ(qP!$K960gN-VS%W>wg-ZqfvwZDcuvGcHSIVH3;YL}(BZ9Po1wec8Q~K+0LV=<*kGeC<9X>>s(;;H$8(m)QJ$q<(JT%jDkc0z=@=gE`sJ`XJ#5lF1B_rjhE3V841Iuzusi_nc2+QxGqH@ga4(xGPfuMAhJ~;DT_3s)<5}J|TRLOrI^?oH6!epzcZJzd3o%^4Ep2F2)FyxOUNPOw&4eUHc8|%;4V5_ath)HMSv`Lokm}#p!a?vpQD26FUoEMGfS)o_U)ujQM-pT>lvU72PFaZP<ewm)hDiXuBu~F;B?BScr3pSQSkgJORJMwA_pFpG|zK$D1pLQcKci!<5Zt(-4>FU=+_y6gwLPg3^Zy4zV%+Fo$R)O~%3jzUI&wGzTbKHjA-MrA-)_%)3n7-p}*z@pw8`r!#T3EvL$$EnZJLFUUxcYE?JZIXo=2aw4l7I*fr)F-Ft{7Qoa75WrLd6!2gH4XC^jp=#uTst@eYxgG%ENII1>a*q$);%VrabH=$lE&E{fO>A}wf~<9t4I=|f2|uqef$jGo1Y%mG=@?{GfuEnvH-KZ=U%VE~!e2g9@ScUnf6}eo7q5`4RG8^80sujf0K-rK93GQN#PMJ(5=rAQP_#Wl;)cN$r7-dlx0c{|10^U=5%OhJn>;$|QhAB<N(jzuiI!dV`UhCSv5KHj-_*NV=>6lt3gFZaUY8)!ma9X>-3D$enQJ8puuWveyur27Cy1ji3PQs2<3Q6s4$MBqXhW}?Ye%5sJP5dHvCy6(S<sP6cPHLVZF9LC$hGHtB5n7~LkVsni-S9~<!^ll?rZB;eFvA@)<qf_;r^xV28`l?5N&r|*$`&K*2hhE9fGu}`#~rHtQHdy$4)4LV0Y%nNwxTi(QUea+wM|Y;|<&#A5TP014BjyYU=t;CKd&&0l3D1X-#1BdIsI?N6LwBYgafdnMF&uvSZktpzYTSF=c&_{QR8VKQEz~PU*bi^v6|f?9{sH&~TRj5j%6UoqAorBOiBbp_Nd)ukW#>=#Ti8-90!>ExPl5*#kkN`aHzB+3u<YH@X1%m;)N-21X4Wa&IeDo6Hd%Xr^AS&!G)$mD;`X-9FstT4~0d(4ydCe~a9Bs#hKBp4N7F@NoP{W(MQ&1)auDp29NKo+{+)O&Y2?h}wd3C!q#ua;Z{3mjozqqej-hWFNHV!UQ?=Stvr5`a@vZo*-K5yh`by;Q7Dm@^ZLa0K>por;ZQO7jBB`1W(>Ae3mb4M71}14{3=Cw_OU6?cIfVg%K(pC=`IA+!HW0uUZ@8lxw;>2>N$<E3;1zrOb`wofcgF)<xeA;*{pzHSgYNeiG3xH2I5nM_H)zTw3<mhaKDVPq46-+R*U*$3vbU+&6<0BG>=vwCT1=+|4>YFzr%NDryH6utxxbwBEj$GJQ%+Ir7sqnaTI9fOnzF>GxsYklfS}C!bxSkUC<dwXJ2gA74BG!%JW`XIm2dR6N81evVkPmN$<Bx+zP`B7vYA49i|@P9=<x1&Ac;yQYYG(JjxyM!a*r6lsjjq)*(=hV%w<!L~VKg{wxai;yg^sH8&CZ}{vK3GAj#hq<o1Lpn*U0ygutK!ZX)c_1&QG+n5{u7Y&*Re|eZh;lW=YE6xK!6*|b`(<)V(^s&N#~KJ!0Ln`XOaL(gzHP7lg70!S4b@qKIlzf<wx$aKHlaOY->ZqRk;^`a>@}w1hziH_@LUpvaB#Pl5b0?CpP5$LAT%`hhO3Ad%kr~4aD8&}C{U;{woar$Y1pKSAkpchkeT{Ovc?a#Y4%w%yYf;P6(#&F%VG`4R5c?LTG&m1CQF{Y9up!vsk%558g8t5SgX5c%n8!Hovl{%6M*sB-#E9|;jLXPkrZ||bFP7aOg@0dL#jH^ZE@72=T;qV=!ITOcyn|FtcP!8wNL)1LXf^@XcCZ7h>FzGC|`h$o3#kPNfUQ8W?(gDi$LL<Sr!xE$ZvsI4d8j@*;JYk`!ggj5Lt}GNM7~4#A!eLq=jk<txWC2T`hx1sknsA^@P<x8EtZ0EZg3no5uS=f`2kq93S0g^ayI~f*S%Yw+XJsp3X<Jna|D@(x2`6*bJ|jVv7g>72ABRmc3p-ghOD-U`K0;my{{Cbl%vEzSSTiloo^Gv^nChv@E_eyCC~|xmw?}=F7rq0CJq2HANL}iVoZ}dIc%(xL^m#394Z6K)e{OGU7(Po)#m4+zdAi98B}jt%{FjZMQIN?{OEy;#(A_Hc|6khoF0{sa(ePandNU{3+|lGB4O086(~Rc4ZS&`+{|1q&ovf-V5=o8^GegaWOl<$X3?Qn&cvhuiO}N>mJEQI1e%1JwOl=AOfW*V=SmKgzmSAu~0?BVVw)Mnu!!2)KZ#{6@Sic@k}@Zr^<>Hx<IEs4+>dt`)ki|R~LIQyw*Ohky?P9K2wnmhjBjeR^S?4AUFj%WHf0&(|_>$bkK~OX+G-fQDec<L6-|^4=C+@>H;(+rhF3_#P@_iF(J;0t`0SVHlF1dA^23!G6KWGHi$k4WTNZ!6V~;EX(Q1hS6zehAjWV!^cqV{#dffnqGBs;z+=+g5Db+pp?{Ckwm{lCs3Zxfjw8<Hy9?RX9m$Zp0_XtYt7opZ$`>XB?DL#yv2!2aq@r8i484eID~Yd%5;KlXR`tX<3%mQhdWSQ6rlDL?Jg7?9eb5rv{|BaWdnV$w4?Tmx80jFqH6Ku#SKu<2Tr}HVmm??syucz%IUJ;Wkc(WWpm3_59bi;V;qogWuO`8+?4}=!)eNWcXZ2y7nsPRyn6@CdA0GTxVfV>^tpJZf&u^?fcjN{fO=^|0@)$ZJj(&1qCMbUW&fQ=8sSq*<_G5h-*iiPp5oY5G^PX;mHMLPC&*2B8KP#n>ZKRgTEy3@f&&GrFmXt<4i0kpS75s&XLQ95k&#CFDnPXYTg|rBpW|o@<|DYL4hP8)5?-XGG&|tuE>+J36BP}Vflx=Ph+PXOHQ_}L{NZ!U^pjvvQ6!Q$_lAljCMnNSCIWXg?OiK9IsK9ItPb%MM6WyktBkJMY@zD{QYdOB?)dR4be(=8l+-^qc4WYBn`zUS4#JJiR(rsT5vWtOl%(2<p=p7-E{*WfSO<&cy#X=Z6V^@#VwHudD>b7*UmWf^s!?9o5a}Ssja(irzf}*CWQi$2JTKt{^%&NNtTl}lfc2cP-3S}s&bh4A~u4bqPFMgawAQ69jS}Ze}lcOnVcpvd#@gSp>?upW@t1@9LH*6IO{{YoG3QO19@)1bUl2~>;2TTB{O2YfqUohZoi-j{-xuv*ZyNq$64U-k2>&95XiB*OY?M&4#!88TzLa@&9x$Xg9=aQG~N=_ij+OdH)Gxsndk)|Y!q`BSm8Ra&DGJKNQr~39U8lNKv)H&~Iu-5c(ngBJbxk?vd_M1t;`ENn1pH6TW4w9ro5Q8$rRf?ai<Yb&bO=_f5H>%$0i9i$5!!96CX?!a^1Wt!)w98*jCH&mlTGU8TMw4utQ6+jQOp5g`eQpHgt&0m&Hz#LP?Tg9BZn2)r&XXH<y_4j!aen^iHZ}l=1~5yKw*QlS2Deyk7X(N>lP6UiR*PbE7?!1=P(v#$w$Mi5Vz02n%t~+@l~=WoF$w1cunQZF_Vm~+QM$3ioT77sDPq44ty2}9?2ihEh|uBWz_U46<?XN?KfN*IQ9>_vPOj~gD2~EV)*VivBzr8EO%ro86dX+z^z!^IIawrBAM3+cP$1qQLXiLvvmze4MDap=3Wu4p+A{MDo(70|p#buuHUG`1NxEvWoPz#i?x3q`(mC~y4!1y>Vu&xCWM*Mu7+h-qpdKeSmCPU@?VbuqZ{5`>!95u^exaa{!#ShX9)6T+OT^)%{NLJM$)lZ$3&a!Sla#bGGW38^qOn+t2xi%?1px|lVUxcCeLRDtgUdPx9Xq1b{-R*1GLs#qoQ<MR4sAJ#moaI8Xmv!?f(Mw0=C~2rYk^Vi{bXOxSdMg4hgkqx1I6E~hCO=l6%XK6eQOYXQe!XvJTzC~p13&22)G;sVr?|oCsnFOp^+F!9U>)5#;Co$43%rpXGh)>K{Fv1{KJ2QIP$lP2C=Bky!mYD2jalieKFNmDF@6!!Hv`_c)DyMu=OwlPYCg_o#*xletRs}<V!B8=}W+^iJwpVYGqFdT%Ybty0P`S6E<0;M(AlY&9xcVG*~rY2f%fT3@Ez@t~6lYF^fWl!yGN>QVHZB!?p=Vu{!&Wx*b}(>fUG&;~E$Z{P$~RN^`=yVeM|(jU$xN?j%&tCs#zS5ul)KA*N(=0deS@Cej+(4+%5Mhq@>@B6k&nM6@ap>%J+|P+yv)GQ{I4dF}HnNcL;+4EXN}X%uFH)=@EYyFc@%&uocgftju^2DyKkmz8jVS=d9P7MRtv24<1P4a~TZ{>Sx9?hdB^+tXcpgHqBzeU$o4z0Zuz$iobcLRXR8rM%-xTFjs@A39ZPM`HPg06i&rBoewZp;T5<$kd<9u9r`|F_RbzEv#NGO2L_RFuLW>3g*F->MZ?kr16;y!OfSEH+zS@v)U0Mgtlp|=DNM!U8uj!V3oMKCho=BTPsm}%DW_(#q`VVsqO{(9<#pAdFi!v;58Z3;64&6?0ozJnpHm71iu@*`Q6^1M;M_qv;5m8Rl2;=X=Y{8ca|NI#zQJaK19T7A9zXi+7+tR+6I<VNb68tnu7iKxo`P<4gLIOUH_7wrf4Xuk(?<$WOgtH=QB%lX+hIWNl`8qLUz;V&Ae3+KpYP=HSGdj@I|mCWBX`20LpnIz$`|M5G4p$=U$tlJG#+SlN^%pk@FDUp4$7_mLI%ru@GH)+#UCr(OQX|YdYw4<Iy!3dltZH=oG6q=^OV@y>T!uG>^r-v0+;d5h5S$TN=82gw9Mw5;iz|k6PuaK_jm>5b_!=j#8_<AVwUrd&q<L6;5!M%&+~Xd4%b3e!!u+Ujl1HM`1T>)ElqymQ0TGIE(O577j2FyGdM-Q>&r@d1tMsuanSU7KWQfZwOc7+z3H$z&%mwS^7!gb!@X1cx=}JdLt0I3%}skpfr|LK6)kq0g<SQMuB;ALj}=-$o`!WV_D%1Ds;EWozxWy9KMrJ4Nc<QlqybOKBye3l)a@NfDmlxg4Hn%F&@l0-Uj8l&V|nNfXwDo8quIuRb?_0H?5R&rnNqIpM$B;V&@W3o>V*n){EIKhc*D6Kw$XPdEtmd+xv>k$XEi`|2^1>nh6(Z8wze-Tndlo7BIrhS7l0p6|;)|*)kN=WaaB}M1SL<spa)-`5^+>NDdKK@lYF)4PnE9gJ?h%*7E#uK&fPOF1GC$>}8gViFivavh3Rtc07h6F}+X=C0Z=z#tur4!njg@d+x7e7F~?au@}rwWXO?BLAosAM_u1Ov=s;Bn^)b>ECe-^$-Iwpl>XHM4zn&R7Eb(*fta_ipaKgGLN1aYHyW-;PK2P5J7#V*le2=ST!g|n!Yx%*UIYkaS9RgfaGM;O4s``MweHJvZzhW-Bp{&@&E}kip4X|JIFTSix1oDKW*dt(A&L|mmKg|wZpV$84(cRn*4LGjCu@SnuVFEzu&?CVDbF73CT)!1#{d>LyD+>C-DtsBi@j+!pHl{yhTG?LAJ8<jduxfqdZHPTLQwfE$b=H54_w;KDIQ`n6tA)TFcmMDf+Uv){S}J)pEWp|k2QUp^sz20wTz%R(JtT!xs^bCG(V2sN4;HZTpK7jQ=XYLEuE^+{jsSSWh`e0cx4W&xx;M=wlGy{j%3E(valF7=%2^jQz47QVB0W&X9W8v&$<1%wf_>&OR2;;L^Gcj@5ppgK4Q*|8fm&G?8Kn^7H=TaX#8OsvB!LV<G}?ErTSf3Q<t+a1sAQA(X6Zy2z8Ks%vo<CSx=!wwGSc^A?97IvzY)bf(?<SCA!?8GiZyUZweC7Il+|<MYX(tvC%}mRx&eSq}J6gULy~4IHx{=6wh{ayJ6O`N;;^HCEO|jokXf%1Dai+r4qrM!{0--Ot((uG+W`**00LT<f67$dS#ax8_0x&+LPGJYjTL%R^y;oj9T);45PPQWMcLP5RXzziVn%gt(omkK{`;dFp3%y<|=xG$26B%R0300E#Sh<wWNXV^cprVT<OvAYt2v{a$!?*w`UfZTpjo_U1m?06R(p8T0d^X6swer+hd~1Ul82R6C8>RvARijO#4r$l$gj*uwH6mE^e_N0)~eGX|GmwFz=hbI?YpB=PG~-Jq3TO8phspxedeiR(1W-*>$KmUSvJ&qe_uOM#sMV=>!rP7;<~G2l<B_({vdVAB1tqN^j&C$YA_rnMq3he^C6yG6=uR4CYKb>|$&;&5vART{d4Tnn4N@TdeM|)?{!-@mjohDFsGWuf-=L5X$0jvjmrTIKaC?01xjn<U9WOke)I_-G_OEmnvA~_2@b3MLPn?R8a~zsKi@w!jgD<8Xt>;yE&ZwCKa;yVRBJizN1r*Bvc&_8@u-_`zI@AY{{Dtvu|LIN-}AOk;@OrFs`UBB!X8x6Xk{1)3P4obNjKK4-mmQ!sXZs%o7VSh5i!>@-|L6QTh(Iyx^U`J?C1tfz}{1+SxG{zEI7}`=_@ZuR$k!^@LPtxC^omIa1R+Xl|VtjZ4V79&Njc7(j+Q#UkN|TA`?TRfwYfdy(5Rh*r^=HiJ26odijD@*q0mG&BQTr(<N@8F*>svvVz%Ig0|(gWFKf!l#3Bv4F+<;}J{SlD&xrhb^1r3TW1$T@3FxC19YgIB^tFojj1&&TF%yn}3~yTyO?0rL}2p(i9`W`qbSvYBa|%mc#w%3k%n_($<FO?!<w<2b!^n$PZ4DF$mCt_&My#CSf?l${FyJB9iJ_V%=E)-sDE%nwBL3gLt?FdJoH@67-|}L{{)S8aw!T=^xmgy|N+@J(wVxNp#5O>7LX>*H<amhL9uobKg9mRAitVAi#D(m6)Y4`VMo#{AHlQ&JX3|Y^wolW~<2*BX~@X2iw3#amyzvfUPxlwz@plqHMDxl*F}^yGS(gcz2E8&}$&ZR}Ih*S@h`55QzRlkPOP|`AzE9>8E0M-e_KAs10^%QDUtbwh(A;GQgd$FDCT<kmYZtbqrqYjmk1KS_%LqV@ucT<43qnrHV$7mJR?cdupYuq5;G)1A|s%{3R6t31zl&UIaPf07&^JLG0*WXJvlwjjHFP;>)24P96A_N~?hv!QfW+JlZ#s0to&ThF-vO@u;ASpXTE3XP0q$um}YT@BTS5rO=T42$aXMBJIim{H?!VEJW$p6yzYyB6*Nk(H9QWcr#vY6D}M1VVf{`Z@$UAh#xm!$VXv9yqSrq^e80@><s>NQ5%kq3|ZLVT*pC*bkJi6-O@bbUC%jUjGd!JWMf>N2ggana(77gi@yKjzBm@^PyQpi#bxK2Sox*Rk%;gVOyuZc0T4Z;FR`6RX)v6GUMq{h^=k09YPc^^{ubH7j|<z!iQ&`h<@W~a7Dw&bLa}qq4O`L3p{=nkByeq8&-T^}mCmd6X{F7)Q9}(k+%@%xeGrwvF~UgI=u&E#;3(>7$gZ7IBimu3{i53kxXjL`0_?UF+d$o^RZ-)m+=gsnk884cBQurzlWtVO5yuPaMpG+yf9jWC9p)`m7Dx-Akx?=@4w0_6vA!7A<CFmQ>SC4Fu0%k|vMvVp!hZp{-O!{Ri&Q|K|1u{i68(Es^8`r=!jiOnI<#NAUv|~Ot=913m3`~WX<_vzdT(?YN6`RxoMDZx;lEN-f(Kz%51G7J_#8@ee2aWiTV;+w*h9p8vDI~0AK&!tq?Nzth2dSc7CwZrh67j{<54@pnV2!a&rOdL_d(4NQ3YLup~0lB@rKofohkMKwHxvvNHD>oZC*ANa?FBAKAc-<@il7EV?u5LFMNQ3@Y;cEA=r37TTm7OIx2?fW)k#?rE`Cj68~`j+g>DLKMzGsZm3<5Gdvqr;5(jN%05)B8uq0X1b-NQEnp0}>r$|8x*QE12omsI0P~pJrQV^tm~o}YT`Q#Xn9iF+&0G6}6&cG%zhl_Q!4fjHd(w99nC2Bow{B8I=4uh}%T(_jHBT+7f`~2t#^$}?xoI*s;AB!H{9>oIcq2gFKx;ZoW24qR$0t(vTCE2_jh<=0YjXv+Mp=54hn~#iAMEBsSNUJtIx&W+LBs{6Cs0g6R_K=xc<XYh0p!fT@@hoo);?fTS{Pm|spItaID(*}4a&VSq^8<W?aEdQR)z@0n$YJ0d5&dHC4?(PMPxXBN>pQMgQcD{SZPG2>9@!QBQ(;I#8lJjh{m{{<Fn}N--fd#YlXdQNfI8B1e}dYr$*5Yd{kC`&VWIGk>U6jz}mAa2Oe<VMQNM=%Uq%b5x>g^@UYXDxwzRJm-?_hQc_5WRrN^GG{zK!p<GEv*O@kmv@<XUbU8^$<SA<tM3Gh(4w)1995r<W99qL7<#oYxwDR~Gs-`f7r9>2hAx|7}zgMO>e0_kP^+I4(3tv#MZw=uaEKWBcrBEE6`v9YZn>U;ST_d^!>F@oC+7=PwzpsryvJZs8ZI{b72HKMZQZ0s}YkvJ621P=PJU_w#9!O^wUK7}Wk{d3Yy5K+CqoZ2=f@Sr1c<B~x;JJHrKV}0X0ffieN-lZ=zFd|3;H5qMWtNT?kCXR3&pWh|CXdQ=tUZ`C-ulkRTiGTVZ#^!{ul?f1ZkQg9Z>+)G>vD@#CM>s^gg&Gr>Ll<wY`I!2)_Czjx5S84HN?;w^aH>nQ_p?ab@T?SGRj|VC!o&+?0j@h>{WzpsXv%qPU@)D0&(37IVZw(PBJ;`B-a=QM3wx`P4Rc`p@TXUtfL3vpzQfT(JsoXJtQ?$g_>yj;6Ds0`WRjPkfHFQ&8(_&Qc+28`P7b<8reP5S~_YO)Oc_BuXj28!W1-(k>#wz#JgJmW#38Vw*3DE={|&b<2%bvKu`h;6sUKol=EN;cd3LV`rDb$nd6fgA#^2Q$)w_P`=m2se%TF^;mvR&Zus*jgwU3<QhmosSIP3S4j=>vAO@UT!u^?<+fy}^GiXNP|3W-9zGvLteB27XliWQGTWm`L<-ih6e!?LO(`VY~1UdLi{D+NMu{}ht-dI2SAHXJ7&iULknteeG0aoHsSVS2=GiK%4y|uOBIW6?AGC6w5ktabJQ+$A80Q_lKo4UXfp8w__NBiWgJ@I7MFUtP^d2Y=qiN#TumR6iqu93lJq-YKg=Rr5yQ2c+NN(eR(lG1MPx;nZ=%y9(rQ~u!EgZc7Y@bg*xpocoYPW6S!lzi;kOc1uPH6rn|ZR=kAW@L5R4yD=Mcv6ZG6&$nCxkl(RNjkDWiHZ&w)J#z5!rB77$OjErh(&|)y8kcc<6!I;$D-uF;!_eXjRF2Zn6w>k2VZ<7d7P9Yz)CaKJ6^pb&qD240zvoZp~~)iSnhMhM~j@i)J`zb(?gOHV`o{R2ytQ>Ysg6}Wl^cLzfKzp^HUhKF2HSGY+vAlt3csnU>52Sm1eC(5Ln5=<1QMT^>7hKKA(>i)qC(fDAioQOjC(!8kcUC!zyIm=5IfdBh(obimH*v=xt3O{j2aZciy2x`6hsib6dkW<Si<eZ>0(G0DHU5VVbs8%+Og`$h#+zoL)2}@AahS6Mq5b$7<MdZ=!Yu=xKU#K#kI38ONTXVg3$iC8~a@z%kM8p56t}Ss5hR?AMKIZGnjd{WyAC-m18u-9BW@*5wp%$QaN4R*rZkIXu9VILZ>NV>_bf$4a3{M(x>jmdwK>bDVEUN5-CeCp3B1h|@)-5Hd++U)e><*G~L@_=Vlwwun|Ede!*ke;#9d<ElQ18ZCaGg)mgL+lE(%OGciN(7YK%kRIZ_72}yY{>{x?$r!}j3X^<H8?c5U?`LlB@NSVOL~$UOxDq4%kLZth;I{38Zo=b&ga}1fC-V>VLBc2{F4jhAw4?_!dSLPg07MatbFm}VHzQ$?DlzqaqPY(VB5}3-v48`%fce16a*U?HJ&J5_g&8371++%IJM<n^#H#>Cpj7XeRwR-2k)a)tk5{~pj}}#;ZjbwV$$ID>k6C;ygobAVR$R0x7E-K4tNn5fFG~Y8z7zHm#-xzX3BbEcQ;7SB@E$&MA(a-wb*wzgppJ-oEfnDPgu2)WdjUR&b<0>oP!gzDk}AJLe+UGSH;3JG1a1Nz1TI8&VDH3QP&q<qCLnT1(Bog2eNYS?CKIH&htn?!q86bk@j?ab+>y!6QxGk07k8#DMT55%w}BaT8T$vN4j;rR%Teqm@e_473G@ntDE$CrPYDL`aQH-NAQc%(bxE1^jgF+g0eMf8Qr?TYRnps^RB-D8vf5~bJiVhziB<?9Wfa>R5n+NasYbIcgj`@l<txmF>mpD>v}QVQHt1)DCk|VulR`q%(JC|{C1Yv3O<1bdW>STeg|^qlC3g-CPn#*Pa1uN5@;<e4Iop-a@c>x$d3{ASoLw;{5BXx~8#3vhm69WAE4uRsBhp?_uOHe`bHyT0td;*0rZkb`S;Yg_)&L`YcJ95xDi}8KY6SZm3^9b!t1Sk#!KfPy&*t!*UKIlPM`v;d@-#QSV>_7qpK|qSC+!dqT(er?D7-j=!Erdkg!ztF$dw)Z`vuLgN{W6*j|9nNwHX9|WtV!+)!)>szrw413$WM?`-RL|k2RP>yjKktPT^Y!X(VOW>)!zYS9-Kjo|wfd2(^(S3@~r>DS@u!Hyg{i1qGj2g8O7at=U?)O>8jZNO41MTeM`8LMSCjUQH&%;)8lgjHnM54WPd;h8~263cq=_cGH0KiY@L;AGGqWcaYIK=95%L(lxY@QozFJlx2-o$Oi+g4pE>K?JwOaGP%>VEFe>lN6BAPo}evv*2A`Vxy1`1QlU+ycpuDqE%3{>K1jr@8XQP6o%V^GSt0s|r1_7QrC`kLe>Qj<0nNTPwJ7OLQ0crKn0c2F@{5&^&xhWRM1FqYUj4^kX34G;P<&ssdD*|}8Wh`@!%VlSI68(my;CFd1^FH&Cj~RaEU~w<M_z#ZxRmM7X{qhI#v=H|Z)!fZ9Ax%^&||Uwm#G$uFUPv1`#7+HLS=q1`PBCsD91C{oEz^B=&Ha|5UjL3yDZ9%C58yXY_h<Fet3*1X#AO;(|Kr&T4C2K%NZm8$?j0dka;NzIQOfM%32TL4G#r(jN{sj6#~MvfbAYBj`)Vou0VE$BEVhnMh8$#^{V%+hRd-LHuLoStj>tzPUC@ri4fZcE%)`iwBJTc!H;HmEz$#T4&w$cL&Onv5pl5S(B{LJB%pdRY<Sp=MgWcxSyZN>Fp`O*++)>U%|_9$C~;QWr?F9KzCd-8hTE2K!2UiEk8~%M{7sz7HqWrgRWq)`J9CgEZWXclOGv$Q_1h(=FG7>YseJnO*6<q+GtP;Yudzu$QJ{eP_5RmYIesL^-%JozCh<oPE|r$p7-<8F{%m(L$R}C)-_HMc8}_)b>pZF>`WPpfGiV%e(i4}xPl3&M)Tltbzcv3X)Q9Sj`p<-oDFb2^&7UrsQist9KSGnIkS1?x<w9>n4$u$4{(0k=?n1bcNE4B&9bnN^DpF~*VUXQ3a0l2}tZl%c$0qh&&=m5|RF|BnKZ@kq@KEcOB;6S4wL+Q&W6HM?z}U-NHf2K|&1J@|9V)_d^q(^`*=<fQLHK|T{gfu!xyg{@$>b&vxX#ldIx^K_LEC_ocTOaA#brZ|A{mui)p=+-TwB!Rb;bubbtAlGk7B0BDTW;<-h9V6(ko{i>tzaTy@5)KCFo-e+(~>6<SD|gb$220hQbJ-i0)#&Ycx?NT)~}O)@ozU@k0_+)aRN({2`kj#q9hEmg(=keo-V00b=Ab=}6Sy|3EWp4B%f#T^{Z<wdF1`A(x%nqfu_SI2Q%NtZU*ZH^;Yd51a>d3DcVY&Tu^jQ{BcVt>Et^z+fBctZ?Nf@R@5v(EZj~mRZC!jUF^Fs(=R>LogKqUsevj0TjZ5r6iq%sZnh=P&P9oWg|u;HqX9+K5)B~8NPXx?a~|9V$({lypX&Hc<JaMqA6-@_d07O<Z7Ebp5vd`28x^`xsff0GAE1<EU4B~2^B1aRvSa*^=^v!(7rb%RIB7PHwvuIx2k;q1f|pWZ|E@A3450mK>RuSxEjN3T#_zyM$slgbzB(ON0Aq!xM}DjVPIah<LE~K-H(-p6-<(ozR_^ueGNJZDgK92E<;a3++d%n(ykj^oQtk8w_X7vTY|P!(JuXse#1%I@{M3<ZN!7XFD%3sEJJeU^;E0NH_;d+ZRaJtgQF!iXshz^NHb$?6mw)aP#;3yer8h?1dC|{D0Z<-r9ji)&z$y_1s44gf~Fy}cCoct=At^MRDEKy>f}*qugv=2IeGA}u1#jR(XsWPLv8Im>ERD_!=`)FLWglxN<w`W^-?HMykDpcj0SLNYh3F4;w-nOMotYFpjCI<yA_d8UnOEZ1JHc9HMP$G5HBlCp#OlW?u@!3h#6pB<V4t|fJc?M5hAIQI`6d+5;e0{%|WL$7%{NxKL1Ih(5xwc%4G*WEM3XMv?{wCL<P2;bPnwXY*sr;uF_-3d?zgp7&v^>F8Xw-?q702v=aI(kU^?0RM!QepQSt6J%vGDU2&qJ`W^=Bi-M|&kXAf05uTy~3{+!n95aA%&=niiq>DPS0O;RV&37{It0_?GY<ascAg5KM#Errf@UF`-8#ka;ENWJO&8}E=u$_LE;d<>zyRR)eY&UDw(oaFvld<X|7e2NJejO~lpt5c#9w_XP;kLXP1*W5H%GIRDGhgzj)@<|}@3Eh@NoI`(Xrj)f#NFXS?(YQ5;r%DHlUD%jf5|E%!;5G{RGO(9=0*c2Rf2tZ+SDmGX66e#M-5~JhbpOykV|>7o}Wc$%WF56@XsM|nYbiKKWIS<3%>TC+^=pOo06hKlT*_Yx~OKoU~PK+bkl=Y&z8tu$l|3<m5oZj6)uaW<G0zpncojhNVz5@VQX8j2TAYC?&z+<&U4hjANs0Zay>YkJ2pk)q&yXcH)z122h18$QW)4jf5XY7LKF@<owu~G4FJ|~H&O$BU?y3^W3lpt)j|paV#~G_%k8Yf$uOH9hR^R^aS(<Mp;U~o)e3;X5p=fX!g4Vl=3h7+Sdep^^t8Yd2fIS)PE}*S>g%WmCc>ekF&4j!)RP}sa^BY~VF1p|wg)bOd0k%kiR$z?4>snB;&*Dz@XLtBntw+HEJ#feO2Eg2gF}A=>%=)nW#)W$RrXwIk{3-iw1*uYP=-MNhv2@{froKsXACck;*OyVC@god)T0L~68eoUDGnkq;gqKk&Yex|#G4OtP#I2lDP9s%yf-$9D`4e%T2@Phhs2RoZNB1XXKH3R)FUhFZqEQ(IS^Vt`^yB!XusY4bI<2&O73*%8^{1=!b8L6LSckJ+vd=3dQ6l)s|O6ZrvM`)_eFO!&Zb1QrqpJm5NcH&Be~}U#SMehkBGLcw5Kr<LA-?XxRyn*R130$Z~i4*a40EdNQ(p@yEA#mWUWA73DZZQCA%S=VX2&(oKwjPf`i*fN7q$La~V`&L#s^zZyDmCut+SG5D2T#j6e<B`4magJm?-zpG^~6Ka51IBsL%eT6bQrkJ0<ok>_S<s&$r7;&7Xj(w{`ZJ2+~Bj_|^<sif+wwr_b{L<Wwa=qsG?5`9dthz9521rZ~wg7D}Ld49)*8vw^8!w(4zd|KK6_wZZid8;T}hhb+GL}so&I?`{r)0A^=s2{mip~z=tCb<+(WP5O03P&VJ{pUk6qlhmh=UkPXE;(HD(@^0Eg?G<T3^F=9P!vYyq&Nlj%DD$a4hAv>5K*Z?mU>+Srl_Xx7o#iUgiLFD*s4Fn0y45$#jrMW3RsXD%&T0#qt4<R!fF>?t~AJfR?S-`Zthxk$u4RMy67fPdzf<t^wSEWE*R14Tf3}PusLfI`8#%WJ$E}eaV#i4k|7!@&Ze)$Im@tpLc=11wkH<TCldLWuQ(#msTV#;khT%QM4;;zTN1i63@_2lHa-{%J|8y@<5PRdS}Vdmp6{jj0miX`KOkq-ACR8Ff&lq_X$L!TaE$?6eA?uDZoJbbvcRDfi20k?)hgE3B3C^D&{N{ribN4GxP(h@;-Gv^{({P~;t%o$DICI{g*u042-XCgm$b%Z4Y0Ei-!XvPPa3}DN>gV`^K&r<=A*F>x1g%NX;iN<m(^f#QNw!nC0@`OQ}jwML+CBGAuBIypinAM3^GsTuawSzSNOypP7d0ZH$Rl1NL%3)_qC-IGk@mXo*azG=u!4rhuyITV1!h7L|`HKc?~!9H85M-Ph45T!HHd|9JtlcWWI0R;k#v=FwZnzsL{98npvK$zm%f{hB)MM;FV_T0rc)Y0D)G(8oEH(%9%w(;fBChZS3Y95oFene8ZQ69MteOF*xdjFiRG@JrW_&@XaXLsAHS(>!n2TL}M6${S|!8DdzZS^R^+J;9B7rlA5C0R>tTTkN*nvH|XB$qWUB<v2a8Fz$?h#4&1iXzKNti0DQbWDAE1!iN*lS6PbEa_t1WJjAXE@tAJIxW6cjokx!KJx)UPoZF`CB+I98wlAeun99=oqm9v*vYjO9ATAM8FKVr-}o`fvGEiqL1;*YU8G&R?P-2udI^{_e^^$#2=X9u>GTjyeSSIY`akouqtrQ4rxl}xPqaxO*bxU7W5Z5{~|X#tnc)xFN&ja0Dq1FE=oX6R$?{7>8t`zE`W;Js<SQdq{JU5aVeA!#X(I1UrtU1=9c1oo1ScAqDebK^(|66u~|`?w5~m}033Mb>px04^cIh!2*mi1J~RJQU3itp?ax7nQ-!hfqDRXPrgZz)Zg}K$oe%l}6(9Fp397I5s8?(8+{slB6AxRK4H>l_}-s^6zfhZvsth=}1hnadFzm#`$uF<OsqBE%}_UU|<?7|K?t;5i5mAWBDUTX~)9}#IovLFB5o)UVOp#rWlwL;;=Lbvxdde9lw!uk=UvqHYbo19g|`<p#8qJzTyy6BEb}#y=ztge7C?zze1y0HBXevLdNtgloxue-M2NXp?aL^2@7JoXN+L*LyLT<W+aqS81<+b5M-da>%ye4LfcLI7YQF@Vue7UdFiLRdk!B8s--otT2r&RYK5#1EbXXC+(#>NOj38<jR0!}S^mJ!eMq0P+F0QfZVg__IIl20=8J{@Ytck^@GTCzT4LhNL@)VVK>dtL|4Y7$Cc#(&&pim+G?0N&<tJ!nAj+@AMH9in2EUlJf=dMK^$o^h<}>stE)Wugvqu#pdE(qUlZ14l5bI=JZ)fm&V9wr{SmMvs7%T?XO(p{bKDedThYWxV8lcM!vAh7Fx#$%bDuHVY-Ro$*&lnIV8Q&CNQEe=FNMK*;`1Uz^Afwzi#$N<w(baay@sZi<h}<Cd@c;zoTbDi)`XY`L#oVW2y47sW+KpJXWI=@sVTI5)V#q^bl-aK9!C?_gc%UTK$+QbtU$&Z|5!Z);7Oy6T)LiK;*$^kkHQw5_-WBGt?p_S0A#ppN(ICR?Ie^1@BW0W~A-E;WNY9rc97Ro5j>Om)nf`+=V*zYxtr2vke{mIENUvvaW5=56ITOs(Y$k5K>xXv|QVlO&bHvS<BSOJ(vm&_O;6vq($g?na^&fGT!n@*MyPQAm<ue(~kw9<ZU)uV2MUSo8qZ)fG4;in1&HulV|6>&KhdujoQ+)ooc*BzO%&Jqo6Wwd<qg1mdRs2sWG~xVR6FuCud((&6ODGCyD<#g`x644`)a~@q4|hF9cQz?1bars4|NCUx1ZA>yVZ@9&ipoJ5{xHp6He8mmu|7k>DL)6#ZeJP;k-rUByvFymI7lgTL+tVMu{6UnH&WirrXfjE9xOzg0oocC(i*ZF4G8S1orCung)iq}v#qoqM-1>pW!5uT4@Tng^B?*v15t<UW0EU%+XV$753&-3>kcm2uv^I(9SQaCQ&t=#8PJFQq(P7l9V66tL3iQPXmLXSoPyuS$fgj_We#`4_sch>&TVXTwmJgQx%1_*dq#3+q;Uf0r!qMoQZN@#ySDN*ug1*uoxAlRvf!jM1~wo^&WdfIQ1qLt<q-yv8fz@u=kfSEddesMPO^#w*Qj=Fb4@aJh_~#00)A6k^{VS{QoeEh(eVQf+b1iLvlbU7E;abDu53}M`=~5;5`DNFnwn8x&$KrZ*reR-JADn@L#<+J&Km#OljQ8lzl^}}|JMSk5t%<IW_?kBxTKj1YSGq~z!0Ni7}1%+%}d}ay<1U&4(MdGnCn1l7l-3iM4;a#8VGV^RW71mvmt*yZ!-*?dLm;HtR=3vkyWUQ#3$Y$zPrt#D+rVgkdI4N9Jf1FSy=}HKxDOb2;{cuYGQ{fKFe|;yk}1-(_9MymR5@Lj4w)4fK(8?t2Uu4tZRWrm!Xf+5|B0C;e_*!e(#om4d=OZG@&mrN#6YyvTTsDmB(=0=%q}lZt8SMd7%@oY_AiMkvL6v(yLKBpsQo>Dg#~rLvrR5xs7H8?!drlHa#>0jRQmrXtksY2U^IB6XFir3IiLz%#|gpuAFLtWf=h(?~+1uX$i_}iy++e6@+tU2JiP!Uf0omBz%?&URJfOYr!k>Q7zZ{2H{ju`+BH=E-skj;obCvU%hp@;7CJTf~9;P)KPdY;2-X80j_z{K5yH?9t9KGi`UFz16|1*P6Y4_O;9~V1*oOBAK)TJzgC3{@a2(#Um>7v#dDQ04k|sw4^NS&6+^3snWe`FD9-`O8kqQy-X!BzjUg5C@gWsjV}n+zuHil#Ub>PK(n)B@o%ZOk0do<^ei{fji-`6WHgDk+QOtwSGSRDWF*e6+3p>`YMeGxI=>4@;-&H8=LH<sOYgF|}|4px~0n%7)f7K7E$%`@d5)ELePT1FP;8z%`-j;<yOd;*K<%j<<yXl979sMXEzHq^1>tZ;%?k&S~ggQ7j3>Uk}MsQ+%;k9TKV1IVAj-@j&er2k=%+LTJ&T&K4_l^W=7ZW$sz9w`q>ne1~VXz_pO-vCi5&HBR@&MyaMa~X9+|XXH3b1<`Rf14Q*hm*uDZw?Wgl}xL7i-_yNvG(s#?om$1vG&VXEI`E2w1Ha@tnwjX8l7@(1z|R9y}>e!2#q`JitIu0qRg*FH-;SOFp*Dl{8k@XEFh*Z}P&2)HLJY1?3q+M|g(l^hAt|MAN&DQF3;(t^A2Jh+0zPxcF5lX_POOkhAa(xz7?Y>laq1Y09#OQ|-=0GRG4XUP|*<Ry~hp?Zdoo+JjCx2_&dN1`%vbQ)P_IqILfac{Fk0p;`W{K!0f{#o<&w^|HF8%Xi?T2bC2eDJ1oGd~wEWoXaa3CT^s=f7&DFBl8bv)*#XS#y3X$J+!xIOLHiMz7uy|@%>Hpp{$bI?*T4sOWfP<KVu8vJ=1i-O*zG52qF?`$*ZLXUS;KuCqT61$5}7o19gQx&&zAW4z`y6>?E8&!^YPc_8@FppLvVmpP)@7xK#Hm?{|v-PRPCbFBe=q#&P2x6QGv;_{GIBIKWErm|e)YE`ZP(B()JJJ-CAeZ5(W&B@8E2vKsvZWf7HeQNBQMESp>Tk``aOBdzCrj0H0=FdA@~6E5J_{yYO5&B~WP3!D=X1mOZVE42y~gM>y;oYgRfFyxwvLkFshk8YY>W4WCCxAM_;8Q~ErBznpsIj*WVm77=xC(3IczTemxFBs&uiaY;^Z(x%;*Q=JGh(}kmVp<J%JUz9o65H>5-Sh_#>46y5R_!M-FMdCzb~>KxD&#^4)7WK7+I7+Ue6vE}_rl>`TC)+Cty`srxKlZfcNyYc6}`wJ*)}T1c$))7eC6a*Bf=X6moH3%Cci;e`zyu*vGAejNpuvM5&NF<pDqVP$jLhm-Wmb;+#G4f{jT>QpzJ_5Qhjmiu#_42!_S<XkTP|X7xpN`Oo>aP5^Rn;ooz67a9N5n&{?;&)ZF}MAjNBoRyP}mL@%-tZ}-!xdc^T9ni{h;=R4$>8d;)&L!oh_C^S|NHdYOe%XvvkCCsoUJVfm0*W1y?78-`tEdiM@Y$5IDzypg6p7H{VWA<jiL{d&M;cE%Dgiy1c#989h*tCRaBlP|CP$w~H73ZH()hKZG$1gC9=<!s)zVGXvDrPfsgha=mgXdJ2O`-ko%zkErq3ma2Q%Hu0*HW=1TEZHpmw+u&3T-gr|07>?rh|qn27xnkg)14+OiI!4qTIy+P~=%_Ly=sD_dGUNEU%m*<U&9hw7*PyYPs6n*Y^e=XeQ1`ceY2%{98DN57MC8Wn`^=b-N!GmBbKPYH+nLLf90IilqWY#_XZuaG(vVM`|AVj1*41=Ea){nHco*f9iN27EXpf+|X0epln?IA3KrJIhdHFSED?EWBm+Vh^JdrSiwwunv(N{Dt0epNYJ0aBX)1z(;5rx+g#wrAN^4w=6lLlBp{s)853fR&-bfF;#@TKWicy!G>o6{o$L9QQJva@cvl=T#f&@SZ*K<6>$WeG#|!joW$SaC34G90*D$V7u00rS&-@h0rY}JQvGFVxZEQ6R^{i?|8sVzurD18wZ&ka7+%^^tmh7#6>VtlA8z_a%i`!g|NTFox_}X*xx7MTU>Dv|+B??}AgTDrURn=?}-9<a&<@M1~7$MKF9ub8`EzPSUqqnQw>~xfu_@v~Orrw{BNYUJ4yF4AUbQ!W5Z_+PE9dXgmgqK4b-DJoTHK9Y!);QGgL2|)3WN8(oN=;ibu+osB6qVZ?F};E^1;-`n`;oogf1HmPjQ|NHih8FFjG?-rUn`h>6jj!@<&}kI={MBe<2M_MhiPUdmEo1M@cMm2o#Zs^R9Wk?8~Og3(4wmCMH&IJERDnyQGVmcX~xzg*s^6j%^agRiJcG8-a+VKX^2G-m8BWrpZHNd(0@^$;|_Wv%C@Aih^2c(Tf$XbZ79L(H^E&8xf%~Jn}2g}%at>hmodU?Y2UE67+RISUG<3}gYyUtH<Mfn11u+5hd>hgew}>@lR=9ed?{zs&^Evshl+V&V{gpkS93r(Mjl^fAez!w1+TQ2<@#i%aFT1F&)yAOuK5jd8PP~iB48!=lsUk|YYVaVP1A3B)IP$P9OrkjZ1n<BI8x{Nek%|`#-&rgmy<IWHB{Cut`<XF`-}t9M(-+f9C4dy&>C0t=JMNvx&my41rgCy^6!~F5amvMLz=mR&S`VSJF11v$%(wt9r#<+aghfg;I_<k_3<R5!ds4$8$%g!kH&IVL$-zD)X=i~QdKlj;{AT6L(sDu99j=KA9>;=^W;5%afm8Bmrw`yX1J&VciRrQ3qt#G5dy{J%J-I!!yD%XxsPapdaYZCr}brm6f>|?1^(j+udARGjzdFdTansb?5p=!W&*9GB>?0Y#9~ewe90o}h!7WVQe!!Nl0-x9nM%c2`QUI<a;TUPdRDp_lX<|~13Q4USbURCoEK$*)dsK};8nS()&8In%1zu(X8s9Iu{fQOP|P%PFx0Q&EqtLdJ5%Q37EjfskhWH78}9cfSM54W7hTfJ>#B8(ct4J1hfR?I$1xSmlfp|R9IA#gvX1Nhy^AO}BA|*stP(W9r8Ss6^)_0ZLhg_&m9V^e)+UnxhAPxz*j;ADoe{P7bLNgtc{jE51Z3+LlmrR~1R7b&fWir0Lc#QHpzNinDm?75tpjMo-254i-(8zo&ZCcWTU_N(+r1SJEwYpRSAPYiFKm3&!qolj3djTjy+61BnIQdDkEes(1<!}G+oku0nu0inx^RR1?Pxrfk{JW_=^bjW-qC*_a(T4X|DF=TJvudF2!W{*wsOxORvlY)dW3~8aX|+%@69#jZ15e+6eLzM!1Ttaox(?y-c)bUgZhT}XF?yVU>Ctxx^2zdX*~Pfk^?K^GE~dV+i%F_L?`@O8&Rx#CHcc0InpZmI`ieBqDHq07&}NY4kgdzpNwiO63B(1%HsUuC5$`Hntl(m-IV)BgwTChdr0}=lof>oKOV!L15E1z4|$|OH_QG!q^>on1CpRI&@KYE#}tJ_BX#^D3Or^xYR3XRd_E_}<cr`;zj4-8_S<m`p|{G7Q^NmTU7w!!S&Q8PcpedMG|gT?7vdcW^(-G1B2sy=!=R{HP-&<LHEWX}+DcfwSEr_5t;Z`W%srOXB+>r&>2!=yP<<gz=KosH1RZd=wv9iEw#|jJ4G48{CC6F<Rmp*2=BsG=GU*!H%3GAA#k^_hJ!m0v&Hu!P1Ofu99K2$lrpjR6;WJP{!TwYc-32@mjYzYDW(LiO_9<&+jq}y0=6fj=u&K}x*Uzye5gVBJikWPy>ClkCD3-|N4D*Ij__3`P<+U@W{cGCpDyG8Je)dRV$zho+kFZ;xL;R{(T>%$oOiaTh3)VA0Qz}oUBxF?+@gb>Q&(h9MUkNjT>q*IX8$pO=N0x|XH51LUIWfPQ&wgijB{4OAM@Ygi?1#`^wWGnHE?6Y_pTg5otXUgl1vQlo5JG~}a>hT&;@&O(P~mgHVc%a1R6%~Y-6VA4dW3Q7z?VxOF<%>lnD#1p4Sfaih}#1);R43J(Lv8^0tIbqW&3-!D-WxvC>N;KkY0H&{T<?2J;b>_!~`9dBxfgqrVA4vT(m6|!x8+lo*Bi7`>125E6EamBDBe56+bq4Y139PYEo{<g+^bT#sFnS0RQl<7;}W&9=n|Z9XPMYB06kd!VbQCcV%y;$Yr*5H}~K?rxiJO?%4Y|?oYW6#GjE+OM_iGruI?MI(=7p#4=*m)OIUV3D@u^d;u?omwknF@P!Ap>FQ=<ZxVEDT0SNk*r5HO@96erFF*pm7Q%_8oZyJ1$Lhb++HXYCkRk92JBV2YxPb(4nhn;C!p+zBO(XZ@HIGBj{kj?_ptSyKLgN3jSqqYgqj=>cn|En=J9A^YIXwDSwG{8<`765q8^KP^$4seKZc68_ub}1QiQv`<R+@Cc2M{Ztop^x3Jw58ZZhnabS<PCpiuvG{mlHap;_bkP;22F0V4umWm>&Bm7zqx-0cwmh-zJvJn0OF4t17e9;OrQ(MIiydt1>2CCN_>(?PW&wo)VqMvzCQ8$dbyhL_g90;wwyoMC0a0+*ygN!BZpDDjx2fK_ceM!>2#GSbCqbQg?Iecy+v;@QS>VLL?i&<r~ijMR6b8zwZ@U2!Mt{lUN6DH*R#Duo^{wQ7t=fVZffCp6SVhQx9W@MG5Tc7oc2}1zaS4@&&fha|6MKrrC)9c-Ot*B<8t5b4o*J79%*Ch-TBzGFHB?&(;LM%6Tos$`&||6}48y70Ed-F1#A-uyhXc1kPo1WIS|eo{Is0@BvU9<Z-;@+JXNJ%bo?Vq&F%6MlcmMtz_7uox};mw|M^6RLJ6Hz9dkf$LLH+VBM7(ToOc|q>>6D(R39e=ep@niTpEP2P2P=kWpjJ=2kF&!-DPEFn^K187q?TX$j%4^q=p6&blb3Mc#-v^Ntm}1cvdFbd6M8|3v!%g+uuc_VgFID64JsHVvGbaD>58>VSaetM^U@C}WSke$HSvCaA~UCtZh)_c%%P0)~ijB4B&$h4v9f70Z2g?OzkpDW-PHn6Gi<Z;cTq!3~m}uLDxa062qFYIR&CX3K$_93_TI8r2ZaiQPwuL23{hw?+JpTQZE!vl_hD_O{LyAc~jkl`~22p7NjX8wro&G~4oT9FPEch0NA5buo5(4JmL;mI*<H=zY`e!-G;CtA$$Y873SuoiIFvDbOA5b7PDEB!L9P=hE~4-aXQAAzQ&n^h_ig=KiuA&j{5-({OKOa^sJS{wQ1k!{EVhvzz0a?W(kx*q;XBhk*{6Cv**F6W)!LiVtskF(NU6l?M?=IGjjB;q><hA`+LhWpFWp>Pq2~>&O4llm!hn1{J07s;5k?z3Ci{7GwxT(6_n$P4|X5AUio@UUu)PiX>3(^CM?>oiHcP1gML!(MVRUxC8ctZ@bt>?Tke(Vjs{1_6-M=3$V>GH**_bIw=dAT=$(EJwUoFe}JDcqm%~QpL|IDs%>j}uB;}HF`ZS%@oqdxnfGPAaQXCV&z5pBT42IbJDydFR6O@xXv{GySzxSygl^0t^|<=o!i^Z-^nmH(h>tlmoqtosL()gS(77{9EsZI5|HM5*%Ku4BDz><LfD_sx;)`=3V_C{TbQgaS8eKeKVMNaP&*LXxvmba?6sSMuh=WBD^U2@aBgHa@sUIwt>6a3;T5&L``iPF0eoKB;Fzi)3|EtJXn-!|;P3rx*RZPuqy^e^T@H?&8QzK@c-n(g@J}riwk=RaOH00_OLvjC(f`b`Zkk9MllO4XAf1X`kh<|g^O{f$Dj@tqbYY4n=<lA*sWCQKnl4$9NT5|qZ3b?v`0$E-U_i{ua&d0TvEg3HZ&QzLF8lEiWy}cHC7?F?Uxu(dlEDB7zqqvONFO`OTK{A|JcWCBlVPYtcLBh+#G^e<y9_KY=3<aVA$MReYGIb%oTz|+5m#hucRR^g2l-PB}_okS&1R5uvt`{s45#D=WUVfiL-Kp{mjZdL<dPuSb`1N`G2ATF|TZp$ue=6zEn)q7O#FbcGJ7fE)Dfu+HQDxu&8v988Mv7OY^6okkQE_+U-6y4=ANnj^fln8+Ne;U34vq;{E!E9<I1+XbHHvdE3<k05VnN}DLj^zA(jglGYu)ysiA_CUGB1fqdyEpm8voRStqJ5Ovyr-hPzX6zw3lMXFDRiUB*c6*9s`98;yCPSeT>`k!j)6yU0sJP{arrhflXQ0r8Q>?Rs(8i!8AO^!yc-}|AtY`clC;;<?-p*Qy!w>tSdbrLd)1h_RQpLL;MvKBHb0(1ue4C2Ly*26ky6nJJj-CrWjC|1J4_zT-sd1tJDP&lc;Z%V{;pik`GH7$^k|n!EUab%PMHyvF<7v_b7pCTteTJTdYxoEH(E!nW<!Rv~oH*n-*8a!1b<bm*D)U2N`BMdfoh_Hu70M`0{O9-v}+SY)%>aP<w?`N9Xh5ti4!q%XaDXTzi!&WIR`@IcLf4=5;^NgoMs*@d%7A()RL%jma*RQq-D^?HZJ411)2-6gookRAw6Cgjy+Ff~2Rv{7aOvE3Gi&>dUDqprTC`5C4%V@_@X^-F(Vj#TGhlmWMp7$1sH9XRYn8UwMJ4>ReFx)=Y$Mxv3wf3l=v`7VmInH;Nv{WvbcEFBI4iA<oSfdXApXhGn5bG9$hO;1!@oO^1PcfSYOx{ZY8lEtvAO8D*}GD{Ac!m8Stf$c3=GbRf#Uc6?Otb$8djt|mVU5o|tw4|$>U^r9e=B#Pl&roQ(Qbp@jg>0RV(i@UEw3fb;1X09&D&g{btdAkRmZ`XI3o3`htps0zWh9h?d7>aXst;Lj^uV}v3URGUBJkL&x_sI3jC|WAy6f1;^5Ga)$c|ElF^Ffa;u-rWBS<FFRg?bH0;BvU6TT;xu|31nKnddaS&s}O1@dweKqD4Av;6!%Cs%>P7a~B&To{gD!E*mex6861yAkuudsi=jqXqrADVA)JVp5hch!9&0EpU@U}3xUDGND(27bi9+15DA0PmItHAyZs9DkYqg%DX>ZpS+>w{{2srC7EWxSUOwTcBXux=|AzS%HI9t{7D!gbSN>ug9=^4qDgrH;StnT-MYxy*t26at23<f`P?InSb+Ms<B0Tz9+m;D6p@7^1O{BxX?<WM+!`bP9M*ewUXXEz2E-c=kqL}4$7d*C4FA^#j*wO_Cnan4M1uk?!%KTFU7itVaiibQS++~DA@F;Y_HAY{n<IsV1@Dk*y75Nd3p=DU8v&`fTT^yTt*f3vJ^}5dGp2qi-quZa)lEHgm%{!^c=V|%8;^TR+fXQ(zd-7mtX>Y-jdK7ceOa!r$q(KDPbczF4yWh$I9Ie`EVF%2yVg?fEvm8w`S%ZSjv?nd;DO?tbgRtZghobm4^u>E9x%Z;EzEY#xt*$dzQYg*SJflcP>L;vnUc$8ryGe-{R3j^`yFvuHsrn&zFZl81y;fKUUj5nmta$U&&T>x6JWMgSu{OY+*LY~=nr#U%i~c3BSt|4_%JM~ICR%hI^vOn<2SA8I+`O{j4M2H*Jc2nx+k4YdcvIUX^kuKxL=%V+8sRM+_b#EoM?kTpyvD9M0iEn$h=Cn^xzIJtjyy6Cgcgfp7&EC@R3@8Zg-68p-O$}^#-f^q5VLs`fosOvv=T=Tj9@^|=2k&qNUWrpXxnB<Qx3wRoXN9@>a>CIDFI=nAjgspY%%zy1s68pI^V-{`a{&ANojkv>^?U1w4mghF>4UYw!IfaNkJOF-DNEs{eZ8yS7gk#p_Akg6IW{U!?Z^X#EnpF*uI(+mlT_egoyh#JGox$Cq<M=4YqJKfdpc1>o)WeIu&we=paMPm0}Fzkiy4K=wKr$d$^9jPdu$&I^c*Sx6tYX4=`!}1-B>9WwW?IV$_tC=1`qeG1#C2qssKqC`2m0?aTGVihYmIUo|tt1s+xSj9&h*1*+bc#p6_r`f(N2d012yDF!A#7SS<B?wM2^x6~*i2|%BiRJ!#pAZe_wq<(sKIHeghsAHEnJ-?1YS8-(dqA88nY6$8k9bqXkzAem4r=|M?ol;zWzzJOe+=&9YCZ7&ax}ZQ+C<XBu+BBujPOXOctN_{pki|1GGV)Y=V+z}E(U-nvtdELDh&P}qO%7Ew0|96)1&0?Q*13lz<0Of?b;3F+A3BP1V$Px-3tfxEhv}AxrisI&J99f9556#NNzE*uhM*7%o8w{p?y!=khDeOX7W7tC<_Ut6q)7D>jJp$DE`9l1s3Rk?jt*5Xa~c|~+R)s70pPg&l@O5#^lMI=IoWT)s-j?%Ul*v*LzEd3&oBY>alzS`HCK*^BbJcL8V)m&=0G}R*w~?bOFLWjdbh4Z%!sa;@aILss2bUy02xR0xM{?fU=F2LGCj}V_u67=B1`pZ2R1C0(o+|a59VxkvQM>!`gq0C#hA<pm#0lhG;~b%D=gfG3$#ko?VdkO=}<5jdZLIsujmuWasg9YI8SsRqe6}g&_xkUu(c^`xS8TE2S(^#Q_0OB0<k!*8T0i<rLf05=!Ms|k+udrFxk*$=oJ&EN2YWGd8~(Hwr(=Xj#1!M0Y!1)9(=b2J-19ciiruoTl$kSQR<Yainr~mv7=xK4Q}n>as2M^i=iGfr5awObA`9!ru_0s4>T79$vXUg#eL5N;Qc!;F$`jknqSbNI0&=Ur~ixKKf;36YWt>v3*!ZrrNwQ1A-h)CoJ%%0Hv}WtU?q%FTw)o5jH;lhz=(T0vX{?WlYbf0yEn8t!vfu&b)U(_{rYt`Ox&cwioAP?`nmEO)S9GHg_}_aT~zne^&f}Whhx~O0Gs(2D!wN&L?QNm8p@jJcw<#3(1*frtNL^{8+ELAJLwwXMQq7~pq+#!wMRUjIP*kr-9PZ=!~DzL1y?K-!ztmNZxB&11uw~hO-N7_uMf@M7<$mND9ZrH*+u@wd(r-<{HewL<;_VD1!fS{17Plctehx~#z7K18D#j+#}wZzE(SEDm{VgQext&!5}L7=XA<en7IyVa0_tNiVSHXD4VV(s^gLi{(AD2=mJS%=?-~-wBO6u&i7RaEzq5p5kSyJvvwnZUT|%jI9AS?RAp?tFU0U@*#B$bZCT@P}@dPPu_VvZ<5sblAr!zQ>h_$qgQ2Vam*(MXZQp%hGiCRGL85qfMX>bU3%IK(%XA|=`KRxvyFmu6zpe0{A0LTS8UbgY-b-_u6?cn|k3k$UQ*^q`qM!zyVfO{+~L<b;6-s|W?A#|V#4OvT(u2Gh>Nczma0$_gxRFviux~uqju4gydU7eK19M<zMCy|?kZ5==SE5UC~i<HdUdyqKWt&Q|a2Sl1w+pv9|j|so%2j0NWpcJ15>)Nz73|H$Ri}iN68bGxtP$3(|wL!uw|1WrdvAwIhWZwc{ghPFG#LiPoCc8yGb8*&%qTZZ7T>JC7lBqqh9yZmT?ONse<rz}Ml)9d$u>Qo*EiwUiqO&siiv#Z`0N&ExUQCY0&%CA&1GJQe=!{4wAyXnP;cU3l>R+4{Rx*V!LAkbaU%&e<;e7=|T^DqLTs_Kt9p-&>az4nWd*uePFN^sQ`SuX8!biFx7Zi}1Se=Fy9zXw7i;|&_{vZPF^K=G1>5I{U4Lpa9%WE)zPXZzG=t%w-ojNS|hO+odAx{3(UT=dy(kVFZ<Mj=&^i>#y!OR)H1S8Y;vPmVC1&zjlQzuV#6c6$XG933J0p;X0EUl8&QJARN=CQcSQGHAX5I6miYWpHv9t+OV0GAZN>cXkbHLBr5T57D?$8LSG`uDXG+5?izM>4n*PmT$i3UJ8CE7D-erhq<gf$l=I6jz8b6e<X>;~lpV!%tpwo15s5AIkxy@OcDNxk|Roy!*%9R{(>HBhieV1mNbLNdI{$eTId_$zPqL<pb%{sc_Ff*$uXuykZfkX_%YM+|EO~6~qoQ6;K4C4_G7`28-jx3ih|GCU#JIT;G6R*vG5ag9|XPmm)*tfp`TLxN6}O9|&=S!`B=Ys{A{a=aaV(AXFL)PVKX~=e=8?AuI&$uGUw%cXtbmhQx;qZ$^m)##azlyr)6#Qkj_e6}ah$VW>6Sg`A3CiaYco2)S*AH&YGpGosrc?#zvY-l5dOw?~hw`$Whp8WAvuqx_^E6rZ%IDLaZs-V!i33OCUYm}_b~K@^UPf}4GyyQ6eyiZ>Itz`EAlR@@W@4wzs!3~0+d4=QiEr(N>ruoFho9ZIjaLI;i7<p#o^S=XghLuce{#`Z)TX*=YPaCQgY(9Ivx^|8bM8l}rkX1FfhY03_W;J&LPM1bdN=R1Cd)?8jidk$kAf{w8Zf-KpcUXZxETQ}MlHECtr-o`@?V=ZH?|3SHY0N3Ly9Ezs}ZpD(3LOB~O!M_k-BX=hsiLB6bXIR)$7}HvQhGzFfd)N>R*ks}%)S8?7nrmY&mo_YsasxtnKSJqXNSu}){VwvyQsz@K_d|M)=$ceA|LRFXwQ+dgAf7>RSu>UVAkG~xsbm9Xo<FmBOa30iXvvt##qa-%C{4y7dCm_o%-9{@^y-4jo}hNa>DJ`TMRq>^hVH)ktC-U}{*BM~%DCCb-p9aKMWDK-;F0qJVC*!14bS!#4kJ2W(SOO?cQycMF`0W8&P)#H|JwzTS5>N=?2F?9Lgwf{hV31HcOLxos-|A2Y5dg~7M?ku-~h~V<t!5-;I|`0^xk|doWH}K9s2uW{LXO%CtUl37j24oDfaeMsC${Yigh}Q5+&cxaM@$QKSzG$Zw0?UB>BsL{^q#->rnkP#F*-D2yt8`DG^bToCQTa6C7cg^?I5@SCTPG?C)a)J=v|ND4qY}?-0&i;7h1HhL4h2&}UXox;B6CzpNZaCcA&E+47BZMvVE%6mT`}?qQlgXwcsu^DoF8#=K!ZHFynIJ;J9tR#wj-atd3KZ`k3LEEu|X-|_e3{D}S?>Biap>e*-+6Z;bWjd=$X=sZ3pQ<m10*a3Yx@BYI_?w=U~-_QSp|I-G3sTSLfChFnUU4MDhjR@iQ!mQ_mTyWoE+{Midf9)5Je$s%*>uDm;yr?<n!H{mAAv6Y2<oabo>ghuil)#MyK3c1Yp3G0QxMpoQgbLV%vvahM8%(cYV!*DWnbxT(Ja5nD`qcQvxzCEQ^|Y5R21Eb@5*lbG;>)Ot+yaG+t%7^`Wf&G3JP;s|Z>bnaNE)lmH;i|@znIu<LPvr;)B3ySbZ^MZQF^v2z(;e(#0@8^xa)#43<(k|(>=VN7`Rm+Pux*)LU&An^bqultB%pB%Bb4u8q1e4PGd9fBnY5QY{4Uu{CbWv`troYn!I&It>98Z)r`y&EEmP=wm}D%Qk6C-i#y-8SiGLZklRuQc=+|mwlgB~aDnO@$?m_JP!J<q7($}&O%t}ECiI96ML;`d=iqzu*{48r#z_(wEP3f9C<4ZlGCTg_C4Q3(NH(%7S-5u$QJNa7nA1$s)_+Vj8^=qcYM7Ue86BTBz{iVRZ&}zV|G(X-yu;y8P&N6(1Pz_{w7a!FYc~ICiC%XcWe>amj9VBt^~cFzb0lPQq~TW0V-(&DJdZ$d%Vh6N$Hl5WN^rx+O>#WxYOt%{2Gvr|A`L^$o_3`qS!N@nqUYZ1P)&ni!ua%T{o5k(mdY5He)X0@@05#XqNeaUj4W3$FkwdP>1;O%EapmiGQ*0-agZ7U8m$AtppRVOIb6m4r^+(`fE2wYQ;%A6E%qTD)|)76VgjgVo^aKPAzO%|0?$++Q-7CPf)Eez+2~kcv$V9<Y&byrl}Zr!dyq6mTv}jO&(XgoCGme3@?ua~P$&r!2nzj#0mbfGx;wG*bk{?glrlM(oDJ&^T_jNtZL=00+ODmoz{PuDxTHIDkD;wwDeyk&(c`a_Kt{RGKtL0s3!`5V%fv~dX@eHUTK@DHh>wttQRj=U8;lgUqmsZtH|f4ouDcKr3=y_hbL9__g$`_4a(*kHM_%Ct>WFCv_K`L3?rHm+@0E3%<<hmKmkZ@t-P!f)RFjS;(FG?VqI|EO_ry04*foCmeJso&uzgP&2ZF@p#xB9oS^{<iB}4_75FI6U#P(J14X+%4Ja;oBNDkqzh2=q<i0Gy@eK@`ZY1k2F4&Fy|8Q}%eXAC~MX5VQP#I;h$k2p`Zw>m1<fHi(Bj2N(zV!h9T&uM|coR%&kszZ0*J~1F*?}zW#*`(ox9ujp`)e<TG4;iMO3vKFy5AtEdm&Ef@p-y3Pk<ezqUk=5R5Z5?8A)?ixxs9jLOu%8X31-r_KS?j`mRC&PdO-IGrB5Im>Eq3+n-aD~p*G%#WidQKnTb)$cNN4jI`$?#=||iOWs3<3NS^2^!?Ixty-4$oj6~&y)h~V6nmPiK9yOiGBk~F+aAI3`IbW;77>0t4=O^e2fPUfG)x}x(i7-u1ob=l%ByyCiIrf2hvu*+Si3~1TQ2~`S_Ak(;%s4l4*gOsBp}5fq!QG-bCck(U4$qEE4DUy*i@vklPD=H}pbwNO2#_P)0HDZ7(vh2PWj0Qmn4_tXYh1Zfn`I(m0uIApbv+(Po&X8aoNbopHR2-{-$KSh?q|iFP#`O!VV4mYyzIr55qK77sLzRhK-c*QU&Hb_cI*7W@$SJ$GPRwY)$M05?VSfh#rSp`?+78MD{%0V>(*j9O|dc}!yipdiWe^FB)&zalOXvAB1`~CI-R$1MA4=6{1Hrt4Mu^dt^FYlo&T~1q|Qi)B4@)`rHSHphP|Sgpk#cw;q$$OPmXv`_6hu)850E+*a5``YSYJYt|U%nnV?WxL|qZtfrFq8I=9s{L$iA2r}r|~Fq5jl-;uRjV}1!3W7?_<)HR`Y3%{n&Avm)_!k9PG#r$?SwgcMOmA4#BEu#(%19x4JC}mqY@~sIG1Y{=?skJGE(qQdedYW8T#pdC~q$9#FUrS2TMPre;S7aM__af*AwhkMzK;QHSD|i$&T|$I&BrZk|wSj@CAUy|@heG*?u0GBXkjnywOb7^Bx$a4=s{-x_C^gXkb^(Hj7RJ<i5gR@SDsQO^G~$P-7dOG829^TOi$Yk%a0@G|3S?=yATe@55-PsP9@V(6TR?G5r$H)-8=C40^}yaF4<B@&Re)y$v4LHAcgTbkBmXT9oc&i*>O%MK@mz(z63Qxc@2sO6Y3qMpzD3E-Xt9j0<6Zc6K%-|sqaWyYpUi_oL*5m>NJI{y9mLR%O4)Zf8>tov{j!+P>Z1Yt_1sRb*^@-1a1X}QWs{7y`ENxmcAvy`o`(^~hgHmQ<Xq*YPvMoQNxh;$sJPg6DBC7J>LFX%&3tizE`0o?VYXBVq~u)yI<vmg>h}k*V`V%79D1y{_{Ya+4m@xSfHc_RHlLCZYYS?7!7-VVsJCI^L`<Y+4^gu0iWb&_f)&{n;ZM;9z19D^EF<9~nG{LEq&w*AiT=k4oA3d*-$1N>xvgA}cU!jNx4Vifnk1m^s`}yFmXSfNhJtO7GKraILQ=_=MzaQ5nwGp$qBGShk^9TC$fj0LSIg}+`&9ClRQSxu{TST8a1_S?6_U)VnHMS>o{E6i<W@OK1_c(c`yM=Br<vK~SP+KR;HN+oUuM2)5e8A=YKLUjWuj9;J)9?7AWXa*T*=YICiiTMO1#6ZqbLY1kuwLXPd+Lx`4f<d8pyk%r|7f(1usKXO$a*0F7-t8K70}Vx~pL!iiH25qmrI<-njxdAq?Zofpf@hS{c1!S_dZl$v^~JXL6d@wHV^h*OfBm?mHSYLPB&_41EUIq#b6sFJjDo!0ZV|_r>IaR*+#;95US50ryqfTu{+9*fI;*`W%S;+Lyu%rxkS#{}H&ftw(F)?+i6)p?%kQKIDcU?CPY!lH8^}`&FA6G|+zML77*lj8xQMMr@92NLQ+($k-*gr-$xr$h*b81Okh>jo93_7JHGhGPye=Ovgo$9|}w>3FyS}E7-wAz)#@Os3VJr#tm;O9_vqp<1eOM$Evk&JD04}gSEL8Mg^Ufc%lu+8S*KB(N>k0;;apR4}?3ia7d%shD3g{B<&(Du%f6m?~+aEyQLb!y%TeVhThc@>OW+-@e>vag<%ISBs++4Q8aQJ^dU&hRvam5=$>Xv2o#S?lMJB#!EYA=`C$Diqsd+)WU3zSF8Cbya`3Y4d}_jJwA9G{5+%+m`irwS5nly=@MU!t0CoO{*9cp?CpH#QonE@#qDe<UWt%Ms($D%^inLgugr*LWcdZ$ngOctXAY&8AHwT$+j~CJ{<zgUaj2g+(oKFr7kv1qFv6lrQB|<M*y3Jcpex>Pran4c^z;zfU)MzYsShhhHz~6vR!SvP<(suw`;ma_3p+)ah4ZYk7%uw+n+MVh5ftUzvw1O8aWME%f-BE@4h2BY<!zP0MSquv_^%{1kR*DiK_S8L-MSes;9y-VH357tw`m9L-RS5wERbSDW|D>7-$A@Yu;IPA~03an1;G=A$<vlnPS-2j|MZ@tY-zu~_smMfjfpckTOGHaRYMP{gn@Xz6wA7nqEX=Fqc)A^n<C318CFf|CU@L_#X7yXJD_XIZAIRE{RpU~XPdocpR?VDF(!w?(D!}GDsi*LJu$b2rJN2O}D`E7K&OVLR1<*Xi07Wc0V{Za`r~qsBW_`MefTGDrRSrGYcS{1<3z*HNEQ9FrE+3fx8*sDi8wTY0XYXl0R``M2ST+WGW7z~?2Cx}!0CF#rtQaBAX~#t4U*uwIvrh#|I5LlW5>Pl_u1sa>PR)gNM}<%DEEi-P^x$U$;!h5eZ3$Ko<33ZXHu4&5M%hlPZkZp#UV(TvsVP+ls5eW`sCl#5307iopufjFrcYg=XN;<**RdbFzQjNhVK0{nvCz5E>W0j*$Iy}v{?UAb_+?jNo1tPD!Ss)?YgF#h|7Gag9{gVTz85{62v8Xl7Ao$m03)#vMkwqG)a4sSLFj(9*PfJrAQ;WGF<7EcY}5E=l6Oa2kQtc`)<LzZ;;)^~8u*x$!fr1pAHS6nNdgn-cf6h8Z{}cYj%V5^P_}lw&}IXj6rDa^)?2GOUpL&vB2P^rsI{cI-xmeOY3kg?`o3o*XrFVJ+*RSwbg(OCbRc0=tW%-?KRRb<EfE|{X!ADfm^YkXdxmH{=rp}`-9beNO%T_n+Yu*+C<Hl~A3j|u;Dr;gDbC{MoNK#f1x*trw1tERr-ihjQc#+%hJ&JF$(?AW{m7pGds8ex#LQATh^JmE#?%G00bdMW&y{uE@u#9su2pXIl^{9KCva5gBabK=h^gPm5=4k|=_54jR<4MF)(bupvR(FCubNAtqxlK<0C%hv07yc9WNS5FkO^RVQ-+E$rg^EKbbA005rgPc77TT2ooifmxQgS67e$2Ygm$Madwz)nnZD5C3Y>K&t%%K8c<EKHo1~8^7YjbvxyN!o?3KKZGUQf(N$XMv@nYieIlX&iy^n(9WO<TH3LfXIRa=qHZG(w$)8R_oj~MSi+=!`ypLeQqud4;|bp)ko?r*6(nxjr!SYqwTP&wZA+Xzh8<geES`ZMavJpJUtrH_G*=%fz=G7SNrH~Y4Sh2{>)d`MVt$z(C_9p9OK!A%S2?~kGC`T^_kjkf%a{EPy(w19nc1Z$seYPVh!W!;zUlOSvBDPd9q9ZQ7wgS>0a#8F~>5!iv8gc!|bv*0y)tQ%*+)s-VY>*WSRL^0iLy6=D;IL57^!CN*U&4S^>5l3#^bh@1f7w=hF*TR0<AF2CPfzDRv%2he{rv&<@%UJ>?j(uKIl*_JalBhf;jkGktlqpvR4OzQIY-nHXm>&mb{`9!fq*}Q{3b(bi<n9PYy%;K2a5wc?jJNJQEto!-Zv3#?6bxj~GT&GF<^y=8B&PF>#WllL{iZL@KK0bE3b^SDx;+8(-eha%xfT0=HwRxSsLGm`1M~7pU$4>|nW>1qFjI>TS;p)(I1k2aVDHqtxH=^UdiP7_Yg6RNb^-8`8jWufoTnZ#0fmN^TG)dKG<x$z#RylyDF-vRfOAFgU2TVSz!D%q>Q60?6Vd~-H7p6VON>%dPbf-X2lQ<d+a_vLh$@W*PECYEDMsBC>fC@^@oN`tuf|7yGsxtg(T)G=@<RNc^kUL=UerDGqws|d7wgxeEAmvh$$*^22uM@Yq|56dS~X$s2FO52li<cWMcbn(j?<}D2ao}(J#9NoA~&rZ<E)MJ)4>!!ht31`!AkGEkG?SI*q@TgNR1nwlx2ECgR+pSiuU>3t_`?;hD=CJ+_D0IBbK&!(|)~A)G_*pGDT3B_=ly1#Hx(Ua@}VMrpLguAi&U6nE5CSmW;f~Mi2{>DOl?_VT<RO@E`YR7oPNVglT1X{wkZlvR6=I!Vj}P2vR7KgPOP%S*|&u!jZn!oi<_0?xc~G;eHKi5|zol=<p%}*5p>B4Gf$l#WH>(NaU{?EZ^X)^H4gqfWY%mEamm7p%m{3r<YAD%LQu6N)b|-#pwP?OFquOe&2Gc$ey<5shSLAFQ}NLYL#A-IDDc%M=g+dq}j5#AFW$mKLr=IdS8QxD^B_+ZhqI?z})68=nD!msRd${vOsv2jMFDZyhpf9X@P|5vgLY#w)_Kw^sC+OCFr9XtF55#)*%Z0Pp+(1NSf`E*{Tx(1z-@DSYTX5SQy-)&9)@>$QYFXn&>$3gGU%pW#yd1BwdaWUdfP4>Aod`eF?MRbnALiO4O%^RB@62MO6C(L9l{x*(7%k>-3C41jK+}jN%S_BbW#*Q~lGxNLBb2RJEZd;$@Noy{)(pby6=;ex^3uxKf|E*@2y9zh>M*-U=9jc5~m3Lgj>$${$o+go%pw#2QtgK&M(h^n0l`$hTi6tkXl=U_*wT#=p}=HWv0K>2r&-2g$V|u_i_kYtor!dIIN6vLE(1XV%pZZd)zZOnc=!<PPCFuDjvxUK@GQ#)v1Ehwr7H0C!tuh*U8ua)xWZy0A%d4m)p?QowD}`{nn8{>1C~jC!J3EXYrRanKs7Ri4?;z6a{I2X!6+;h7xAS4}i}{|`nQqC`$C7!1NlC(|c3v_=(in-qP47!r66`>1jN-zKet1CHgp9Zq&BE)%^G*UUkqrrZy_9OgAl4xWkmMo^Ox>vVIl)pCIN`lhjfDF}_LlKArc**$fosCGhGqS2w0&=G~c3t2|U6l%4kGzdZuF{gq19AA`{@NOU!3Rw+(IDt7(D35?~u-^m`GY2fqg{TsbkTad};CSB&zIiOH<TgjOfW@`555ei;mdGCXEsHkXR$XQhrwnBuIo}aefR+q6j)mt_MNL46K5=wP#72391Biw7UoWMXOxrNJ*Jh;@4WQ$+u^SLFii=l_;#w7*0M><<B&)+q?uXF-k;eT6hQ<#}<FOKW-|m!nw_<>1e5^1HaGHg>iRm`+OquFo=m+03hJR|pR;HPmpk^CacPL&2TG!QoH&r;``1=Z^$3*b7r}+3=i#oqk)>GR%z<%rpWpJ__N3=G-7)PiJYFIfcxL>*L%i*Z&s)MTwQ6W>gQeDY3riIcxee#m3DhgKJt6*1N@z2G}f#!d7t(5$k`5(<6WeaOL?2QCGHZ!UNh}9&>>O9PlkjBw9t0?iC^5To8Vz3)1P$&-LIG~`7d;XI|XJkb#%S<%b+W(JGu4P=wqiLqmo1EvItoJuY1Z;G<F9}|!(~6>m66H;RaCmDh9tu%@XrKB-x+5GT1(kdAF6{@?{fljrlrsL&PHmKO$yy1Q>l}m?30}#5H@_h)*}LA7IduI`*Qy_i6a61#Ndt4_aDQS7{JIcR5Qnk6D<{%(<$R?3000p^&4P#fw7^zsGyzcypeF*m0peEznZoNH1+A910GX-=;XcnvfUpfI8BMe)xwjGretH=@F&u1hkct<GnDNP3TTwPN8TBbM$l(D<boVqU-!O<6J#ENR`&}W&e4m2I>6SFVIBY~<b`==qj2(}IlK7i;zTAWlc><4_=s<KLwzI1%%RzVpBnrVAKKBQeZJFE;(~B8=P|eCopgen&{tH$S&TvoTLxzUyKLeN-tjq^GVqMd66-fy)mv2|zReijgfo=<bAGUb!3~-psii*QSu04oH0Oh;|ta{T;{iLjRxQo1mV8OPM*~I(VPH(Tiu0GAi8=(v?!#S<qkyP{ZVp{fU;<@GLmxyNyOxE+XF!m|+bakZl^uS4w9I2V|PRKLFC>+ES)#s4$2WwuLyD!XaW*G49t9G!pHk~5_do5F0ynZ#bQHpmBPqu-8obFhN6CKf)KA0DJkO${6eo93#Ptu0|H$sP<(BpgroVNMi>}htk+jivxXNo$mP`Yz*;=rKaWXGc#3u+p`*yac9nt+N-9@XfC)T8{u-WI$k)&OjU7vCB>A*N=1LMEG=;9CO~i~8(q^0c8A)l&!at>eOUL0e*^@m|VTP}owqD+%ovlaN8Tvc7^+vt<_glpoyg**FXpPNNW^B+IZ@CU;$#ntev-;pXMFGO*%V$o_{;AiabN+Y)f+^pvW6J$;KvF7bR0Sra~Z>K7N(@Aq(F<N05!JqwliRqdT<g!W3K#5qPutR8sG>Xra_Sn;lc7Kr@<63=1kFyCgz01oHw0rTs7S%{t0rtBiRIFoS^w^Jwrmf6A}?Q`u`m66iQJLf4PH&1zIYdcq=Z75^x{p+0<An=??^~`pa9JZ7?bcG<K>8SZgTbd6DQUl43B7;cJ>I-iY5!cd<C#)b5Zril^aIE;L7aJKb%*YPzD;62@D4WYud^p-tFI%?cDc-oOjvM{o5B=-%(I2wge#^4)Dvq=I8i2@>cYBb3>~j8UY=%m5ZvK*}{&UVh`vF^x<1}C}&iYamTD8qd4TPhtmx)EY5&^#;wEM+Jm^RzT^(FhSDslq!@XLuK-;*?X(IY{E^wuFU5+#L@8e>rp=wa(J;)ksjVX+IOu1eCAt2oUjIkto%u@RyAQ4t-`YHe<{Ocmg$F#0tTEcZx8DF%IO=Sy=fj~kT5mu+|9L8kx+$^GtwTC+ek4qZPM8Pw8}SvYcV?BvOG+giB}$oU{OuYA}W6K5}X?Ehb1-(Mpauw_nym8a0a(NoR}LiYcyvf>j74%B|6Q{xNOW+C&HrC>FIh5^E%zxCpm(?7R=Kbm5;tSQ(Zyo6`MwR3}LzK|ztQHuZ_WWrM^U3v147b3b&DM1f2bo2-pD#eGL055hm%*Ni!#U8Oun6c`jdQw1S-GpkJjBYlfcH5Y74wdh{s#<_d3eEZ29fdN1x_s%547^p~mYr8(0GB!{l>M!3<)bj5k`r=acg3;NxbHgmY+acRL1IbfR?(f2-UNDU3@Uh{TAP-^0YA+`r`Oa@w|PTohI>w?(N<bQb6c6rg!LnGcz@pO&W)_np#RCRrawuClG3Ne$T0wp;-=^5H@bB!f7aUZ8^sCmAn+DK<3bqr8yGB6ps-&V+1uGbrRGIhh5VHu*9gQYYe<z{^RUo-7C(d8dm71WD$!8NYtJ#96Ltw4TR@l`lPqGJ$?2-n`1rAF4M~?L&p?le^gPAY9|TQx<yxq6@0D{lq0K?m$aK2mDx{@Y)0=0>-3iVHYJ)o22cAVW<ojp0+lmp>W$D|3e<e;c+aS+!fo9SYJ0-(S<4dFA%sMJ)VfV8y0hCRhK?03Zfj9w<`w_@M=<>y4^EPQ{(b=98pzX+xBBsnwaCl%6fSabHPu+*r8eDrSOr#}{`ID?TsXfkTNqOrA#h1N~J_xpLgiO6y=*g@|@UpLW^2#5CM74h`5tbfty~44<hXDuWB5=Y!d}?8E+Uo4DA&RAs0iY4r=XKKpTix#3Jd`=i-V-la&rNWG6IC#u#`xMJ*w?NV7`FyAI7DmDAcighx<L`pdUEX~i)29bNqT5j9e~AAvw$#py`X?bKVztan776)wc7fiZ(*-?Hm*4Xr`;ZJaUrC4ThkVhs-YXu#H<<2f*VRfF}o71h2J|U1q#6fMO@Az!;|d()YIw6eo_AiScy#W3Q%)iUa1M->yJ>&RovvwGij_}Kt`b0y7e;fKKN6XN1nDg?L^5I9=4`Cfd2=7>(MiWpUc*5!!+$x?D85){7AQ9aRupqL-p_DRRpV-X#%@Td6oRk*XNOspW`ozO<Fied%n$NmJ8)^ydKB&>eAO8^6p3B<PXD%x+92e7GaP>*Inv)-2=i&prollH@xgk!q+Ji)^`kov<WQxMcD<us}2OQV!HiQCKCLUWUrd^qqRhpyGD%iYB?NLQ0*IgwD?wrSyFQDJvx+I<pMnmvNejuKATicu(Sl84HUJee2*Q%$#Ct{vEiesA9*K!+@(r3zk)Y|b!w)WBbV*Rqy5va3E5X4cZN<2;JLA9z|>&H@&Y?)${0EtGn3yjn7kCT+lv~OJ(Rn<+rT%wjc+KL&aIuyD<dl+Z}x=je$&-d5Ir2j&*p$_heAzhBJQ6U3aSo5TND%B#=nhfY}HN+<+c!qShJSlDR&+bh{*mWR3*Y=J|9@ZFN?#7b?Pse$(^Dqu#ea7D#*Ppoa8VxHrb01+<i<j%!cj<o6llKUHf#{oo*r!vPzm(dsWiB)n{U*xLux!$7#(Hy>sT)b#<WhCW@?&8U!V-G^fYr7>z<UJ@1>Ip$pIE6=c|vVFFO3?xX5;Cmp`y72-c6@f%d}qfCeXcmyKm$m|$M>&mhoU_bYH+IU{ib}k*y0y+0#(*sEyrzMU&K7#C3DCaLGqK1fkyoMvF#(NF}ya`>i$%*EaYHbw0m8Or_C~5)Id9mC--r~l!@kv0`Uzp7-{x6y09$5@xhza*QOz7R>TZ9<OCkoUEAwM2?OQolb!7LuWg!+h4I1M8+l64yH?)l~3SN%Hq{Y623DP~Ru`J__=$dRO_LYGxLvI+pOJsD20#kAo*vI^&1GcA!9c3->SwLpF?v<gCQxz33n$KmHItlW;VxYh)9R#V8B2VJ{W#LqA^wUDFTi1zjVuqqgVLTSYaP-6bBSHp)UgmpRsTlfl4kVF1PibJ`S=|z>;PKks+fba-rvSm3}C{sH-J(|7s{Q;2P0-OWjhkJX|$!fZ_S3Axkq$Gpp%RkcrjK)`K1;iu;P`e5i%^iaFZJ=9bKMka{+fs75Ch8Zk0!YWRw(IXX2S$~*awEDpIc67>5E#W+p{HL_r=vm=>8!8KBJs$ictBz$XDJ0Ig@G(9EwDHneD~P_y-oN4Foy^?&BR?qM+#9U1G}K-r3rp)2$UU_ZSMR}c*BE$TMbq2kAW3-<fQ|wvDULGbM1BH-vcPMDq5G$(Yxq?loLH~0J$jN72b4enImnaXyANbhPY(13{XeZw|1A!RA@&KFI_W!v$ANcg~7<c^e}mq*w#1-tI5*agw=la$wRU@mdKfsDhlUQ_YmF9slu%lsbJnins@FD2EbI<In#JBFV(+`aBiW3sM^^oVYN0)!f1g+g~ss2+><LWQb?ftcscmBi2aOEec*=t!ekW58LJ`#yNSA^>Yp9k)#tw}_iuQ!*k~EyUmBIF{UPJlIFZO>UE&P9?@vj4cEBX|Q?#>F&DT;xF!*Yqt3xVxY%W(atJs_wA8;j?sxJM@2O#di6t^_;wZ&CaHHF?E%=2s0ru9wR2<V7ryq4!0rC%_-;SE&wL|byC#v?XtCAu*#d7ss`*ctw{x5~?NWvplx3D}3@lmS8E783Byc<<>*WuJE58zH!;I+*X3fn974={uu2;Zur9O(e@=V<@$z>3DoF&WEVzcXO~|gs>8yHwzFs1o)CN9u6^D-@nnd|AP6SOu{f@=akxP9tDJSeMMrxD%D_^&7m<LM`1U22L!6Y==N%oJEC^wO65}A=Rzj&1#{%oBklpAG$?(yh1e9uSENIdf36n9l<I?F#2}Kk<P<mmA><&$mdJ=<T8>{L>y@Tu$jY&vs53E+d-4dc{D7!Ubv3jdqjx$9==$3ygfoK)osot?!zVO&(G)gtVvuNFl&gq}O$4=ww6U%3lCPHc&eMYflt)>!xMI)rBV@s&X#r1h)%$J!aM5TG`ssKQC15x(L>S31*5^}yqwX|&cvT**t1eQ11Cg;17+m`2eiDF*aXG|e0tAUHF|9!T_#^BWtsws?5pW5>##HF-q2A_RRvGQf5ZBT`e%`3lbjuSr!3c{Ofb0o6N*64V?Yrl&_f*B{S);U!xjJ@=Lb9P6Am`&`s>;|c5O?&O)M)HQSX8{ytPNWlxwPUMHO`f&!=EN!qI@f~(w;*+*RfAVeTZN&--qH#2-k-Qz~-SXolXCW-VT_EB&Vw8HiAl6OByOvMe;#FXe8x)8<w4C@r?>PpFDu%-=*h&Zozx#F_mKPC^0IdO8}D1qJW|5YDU6eoMWpJoY<;RTA;kyPPM?UB(#l;b79(;Fc*G0R8*Lo<3Gh*4iCJO2}8kPE8~SrZJM3g%U0pX?fPS$zBX~`Ojm%Hq{3Em+R>rcwKeGF@$`@;-+i8oK=Kn(>v6dV_SH;BMC?Jd#1&kATkZHj>Gz>!QXHCj2q5d^v99!>a_BXb@bb{e$~obZ&N3^@$PzyRz>h}-*&F0?^={zzDJdN4-_Om!EsVz_rUyxI7$j6n>44^@rNgg~6P6b~u_+@V$Smh59|1#jbo3@yF9^AR9rHKAB<l^ni9{q?48j`VW>dxCZ+?QdS2_UlGoCkKAQ5y^J?06*z6Qb20#zIDG0+t!yq&MM7M|4^Z$MGf7(BGKVeWk++Z=_fMZ+1seTPzlO(K>{O+~We*8SP=@BW)jRzN1p*VN<a>JF$ur7HU9ADRD-zPB0TVzJ(eqUKRvUm^gv2WWRnky#cqr|;wP=w|O~WpDXx*lR;J?nZa|FYr2~C!YQfh^>*{Ad1e^g|WnU@6vy*x8-|S9;8Cn(P($w{QSbsz|IdDB8Cg?!apGIb#%pTH2Fr_*&TM&el3M21`sQ=PAT8KozcW5v|^e9n2D1{a|uc1zh4AEao0FVR4n<PO{YNZ!wpHdtp|s=uZMSP?s&_Zrs9WN@u0`7EFvHiy`+oS-*x9zWBG}PL9SH!RoF+jzH?uOJwD?~^m7_8@NwD*be|eM%&J6@DljJgeXwf^O3UdYxxI@Vwe<mskaU^AS2uEsv3#fV;_6ga+h07CKa6b<ysRJX4)~tZBK}x=ZuMnU5mcGUaS%$A0|Ga(y{#v6Jp5?%ESkizOeI_?p?mc*jxYE@79#Ojg#7n?Vg_q%Hs-}91_><F(50aJTg-o79j1t45vcr;YFdy66GHTfd-1HJ?dw`b!=NQfKcfK}2eop{mYuQScMZw0H7iSM@q@S5-HIt5nx9R11MD)y^^l!b5<i5~fzn(e5^FkEoc1IX)E!3W0&-RvA?EraV(P+few$A)bk7_}sL8Z<>m?8GUmdJjG@HU8sdi;E@PoD3QR%^(%5lvS9G$Rero2%BOXcJMeW>c2i9?XFcau>4OF%&|B5nG>`G1}pTGEezJ;Wd!at8yK=VFxbF_+w)ZR_*oWL6rBZb~rE$5=bO%AtsYIRBkIlG)Mc(Ui1ex8XzBUojgle+`D&0xaMRAv}v)#mUxl^>5MrMvxvGNdZ7Y-$*hNSCO5;#_^3`2$AN=%X6FihIt5YTTFEqI&Qtyju&?ac=i`Bsvs6<;Y>#d906;lYa{76PJyDmBzII1{Y@MC_eugTQa!XI7<V(USLF>S+_prYT4R_}Av*hxru6OgPzYb#yY1dCsSD!We)-}c)N9Do*Qp#zUy23Sf#w3Q73s95yygY5ab_!$KomM&{e-4ad@0a#z=fnlGx&4tY6kZ)aAND1+#O*VFA>|8i=$V-bh#jvTKJVPlh&cc?bOjplfa9H0m#drblyLeeYvZM?6*B7G6AAm)o0!5rg|88(fQ&iwfIU%Oy&C08jOoV@lzIBK}E&kcA`&euIyw>l+9&m*dhFrlcC+fy&71iOPL@<8gbiRl~K6PLX)dBu(k1`Y@=J(I@IC((ypgqn02=R1{vF$!@MwCIlbXSR1k=CxDKGDo(fD{03q|PbpwOvTfMsF3sCzBNBnEmN2CXdTd`w>li_z9&$#OJSqde9-RFK&zU=q9?5t_9#0Gqpg{&-U0DC?aTgRhil<!HK0Ji}M$Ua8M7!K`0qh>}R&^^k>g3H#yU^`o+j{oI=4!UD!yO1R-W0zl2VBHdS{;_csuizw#@$p3KKmqOBp{H}HJNo2O$;Reg2Cm);tg=%{%c2hh7D0+OzFb~R1lk)q#JJ|?FMTf9qHDoRgd}w|3e-CeTA`?fiGj2LwY-kDtnEzzF!HEACqa=6;fzh_0lj_jo!KtjQFQar{cw@w=j`<oMg}G-u9U5}tO`7-kE4nrt7<Q~XN;fZQSLSKF79A#JpCD=5z%G@r8c;m)#^D^5nK=UY?#q(7!7Y$bcUrHN`B5t4%x7ART}@H0o2L16kYPFlhD^B%<U^vvavp1)kw0@-xbn;G{m_OygJ=}m=%@Yc$081DZVxrf*T#4C!G5+V7X1EC{@L=P`lj-yX%jCES0)7oZguYk2SM(TR2`6?2>A>rXEic4{A;2;I}xTCll<Nqw`sw%vBAX{D>ACP42xn3@ls$N+$s$9w1p^IR&aNv~)<kb32QaC8bO$$y6qeFlPV&RzO!30t^BO0+XrF(<-iGuVyiu@7Rlm(nIcgqL+&0Qm*EV>KRIzh@?o|Adx%=l0{!pH(d}e=ATRoTJ`%){-{z9D&3K0K6IgsEvHzn#|cTq)t)AMrs|eRqcf$K4+gA4Qu3#L=H=JQR0?%g4xIuA@|sC}SK@RsG;B|EBZSD};<%jI#0pWm*5=z!=HS@S)P^KyKnj}2BqK-Z&pr`ZUuk7iv(bG^QpGh>FDtnmXoQS4c!u;~_;@3p8FuxNs-gHKM_S%>YyNw$8acR=Trm=p@W>7POL=(4Cb2V}dWw>1$t>X+kEXL)6haNNrc_zAZzP$~98bP-9clp8lnB<N&A4cHUEpCPY1GQADnn%I;<2ob3E$*$F6dyiALY_%pXJ>l6`k^GSJ9?@FlscaQD;02kP<mwMXkDw<iV3*RXi*L!UeOL8EF?j%<w@}E}!O2w>hkP$i(%Es_@4ym4-NNPz_1Yl;xnrEOwBN^~(32^{d@P)xEfxl=1RbW2x1slLs9P4@6Lw^F$Y<7%r)58TroXUqYmsXe)~p@mkG>H<{^1my*+7c};K+IAGYE3@d!3EDbEuGKGA{m>reqjh5LNpHSjsd#AamBwEZv%FvO0jE?kvkx-2%O8$E*5}(YfI9dAQCZ=MMu_d~qh-64LCZSpCT+^P&kX^VU6T`x_wueY(QhCf1GB%&s6aj2!=WzO2SN|nQ==HLTEVDT6uZ(xWmH5Fn%==B1P=}<M+C<l>SSFf>cFI(Tr1nj*)REbP4&!>~LW@L=mP@jfbm!aO!=WKhw@irsc}r1G%f<J}jxa_hVsI@p<0yLLZ*jhj;+8$*NE_l4NwSprD&O>_L@q-jy5R0b!_$S=m_*u`$Q{|3Z@0$UTjnIT#4E_<%v0Beeh{jZ%w$C3)?`xK;{KAZHIpnvUnVCaOVddei^8RB1`#^#mQulv`?o3zH#2-o3!CQ1l-UO>r!sN*>Qt4NA=&dkCZiw@m1;`sydv@@Wb9rlMVm7SaYl-t86i#>o|bWzx+%7OorrR}YL@HyOyadYG}9YKhBQLc*HPapL|4e_7_UX4Q#qemU5F(zNeCxA3~E)quhW97)u>);eDXuPTjWa7{3Y8r4b7A%<VZ|hDi@xDKHteG40M&s!|+Q))z&^VQ{H-sM~GM@eXvm?mad`5*;+!zG!#1$;$tT{C-K7Mx*v>#0YVhAM;j&XIs8S~Wr-va?OsK*c&aHr6C;jW2fya!C`CBI16At^;mUCXIAO(FQF;wIQktO588a#zXp+n?U7X;IKHcQgvX9V%^q<HdWYtMgjfja>BEBK?%qee$cxa0n=nBfpv@uGi#gWg}a{cm_NiBKA7Sq^L7Vg2$ln4!wY8|C}+?o;crN|Spjr4V8TAh<srM^@|C6cD(d1O*rcE_M9Pv)MC&@yC=Oh}y%mEuy#wA$`NVj0CWs$7p@hAr8N9X>iyrFm#R?No5Yp2}-3kMT1j)-ewnjdDNMnT`_**$kRiFP&dqqIO-MIbyzI8HuPm@r+d2qs|nEPdEANR8v0L9x0Bj&*-0VV^@ST>si}uc1UsVtFAPk6BGu=IUz!#*Ss6nkJkv%wJM>ki>lC2)oD@ha_YBD8<Cagu$msyC`XBSr>s62icwup<bzr>Wr!3JdC^??OxVvx6uhCP_90R$G8yF?8dj&uqsKy*XJSU2^reT#ak<O{iJ0N`Vi1Y+GG!s{eCe_g7b#N35YlwBUMgH=+FbfoPst}M-;$}5p^rqXl5jndL!#*B)H<hrtzW!*@;Bv{M?w{!k}z!?;btUz&>yF36;d*lxpW*NPg=9>7U3@=oG7lg7yHf;GQlav1sg0Y*B9g0Epz)O%}A{%-gFibCtXpcibx_wUAe-JNr~L`nWFk^MDA(3MysgM%%nI9y*Q#kE@|&KL!QqqBGcu?Tp)#Lw#^jhkxdeA6p|3LWU9Qf3=FqbqSv$Wh==dmv8RO`^5b|)11)5CXfuVl)K=y%A}QS@3a>n!n^f`Qsmj7K(hS1afbJccO}VC!hJ>#vf+QnYpoO7%w3v-$(pE@p74ouxK>)+Wv_J+_gjgUi3_xRD!eN8M8nCdzp@a=OD8a%91AMRoEQCOSg%3&=1~?%wI3O-qV7(UzXhpC<h6M`>y}*ba&ayD`f?QYuBpfpEc3}iGg#r!-ada?%1&Ko~oCE_*AOV02B9K792B^S*MFlScB#7X_00cytEZD)U;DQK5AuJ#6L(i`V1`Z%B00IagXt2W$CLAmf5GEV~i1&aA43;^?lo){o3S0nS1r0L5-~tOENT8*`PzHs;TyP6qK?fw%g~L#w;UFcXPy>D9LJ1{kV4z@u!_;M|J2;P$3X`S(8McNmt1np_B<3i{Y>bTRRpac<Et2xQqO56F8NW018&&_Y={8q2U#;;q+jW{dzUUcGmHd0AX}S|#M%S!JnK(P7;ii&_EG~V6-kH`ksQ-2##wx;pTv!i=k_zcD9Dgj&FzB?Z@Y9DYKJL4zM~apz;t3hWBZ12EsvjdN+WvA?sUnsWnX%LIkufGQ7vrpqvZOU5(N4;oDT(u|lYc!G$1n0x-5-`F+^(x>;W{(d(0%4I^%5yE$uCuvlYAA!HDoMOw3eebHBzj^%P=7e+Zyvkq}nF+hJmg+`P6!9F@9-7GMv|kLbM_YuCrI2%4>8pHJ_5YSRRSt`+i{yqaHG2>ZfWc=8U>WRBw$tCi0Mk#;y!gMUrfY+s{x>k4R6o`ntS+lB&lkok;$kMl`l*=0!>5o|+gP7lzt2x=fSTOhaQ5jV~3mnB97ZW_lIP$e5xclPQN?rFwbt1cwr5=PK(~9uw(_7B!h1-IOI0kM^h}PAv<}fdZp+0Spv|$>DHeq6b=ri0T0p0Z5b`8i<TX#-NxGE{3rX%|JZIP+$xI1^@s6V?#YcVRmNug`Mh)VgvaTM7icH#Hd^PLS12Y<v^7XT2p3fEvcSSVH>b#e>YzV;BOwX+-e|s>zq8$^=?OgD(n??^?q~CC*(i4X932Ms$Su(Gc5BsFK$rvDx7(?EOc2-<41O&W%PSw5uuQ?30|KjB3a8$D)%15j#IFAg*YfhDlAAqY6)m@Yj+JaF-$>k4pwlJyTt5N`OyD>D}$6_IZpN7k1P@-dvokr|6jB!4AEx7qDc9wq++;NCldcF<ls)>pxU}m)n)ivRw~q++l*w-|E-zQjVU6-Bc4sN1-i-__&r<?)J^^pyvEswD=YxEm~dQWLf}35B@RQ36F91Tmn0z&YAyR|wDEVf^;9oKQ6bNT6-;zWC~b!j$Jh|tevqVt1?Wv%gAay?sYNS}ma-^Unzy5&udyz%U{C-8(qSXN&Y0N(>yuC!;b85vra~_jY!Wv;Es}Cl*tV8UmfWEA;<e+ad_*UOy(KFY3M1Ik*D+^Lct1TO@I}va;TlKVdd#QrP4S_Yj~2FfC<0(;J<a06=70ong18<iq?<(>7?~G7eVsC40U{6x)?ZOK8H{2vNtyKrAsR!1AeK!WnhJjB9U{0YOAgDE4%!H+>J)BI-{SzbndW^JIRA5YyIN1;6|I{1Xh8LoinLMT>{VMJ0nX{IiUkM&Q46+MZ_nzvTNNKm(IW*Ai3NkNJ4a$xR7?mE0U9R5A7)m&3+GE-d}sfdi|$)flAZh+OjM)r0P+ZuBj{Sh9T0J3+&ni5L6+)EiL54yBa$<-&>Ji`@Jl4En}nqjARsjC;Yw@Vq0y%*kHP{ATIUw6(2$-E5n|4KlRVxav_i=1*C?cL8)GAq0+R5SAXG4=G$PIP*COoDc?L_?<JrXL=^3_ptSy4bHYYHy#z3~!B(qSPZd85hAoMXVp8IHp9%j%i!Kp~>B+E5hvGJm>%6Ws~bN^;be)JDD93cpQ(;3pcN*r#x{dI$9Ao~aoCHCl#F0cZiUGCs__D&1*pakpCr?ZNjYAp#JGuPHi%I4J%%!%CzyKzs-L2?pPrwA`+_+L|gEBZkjw;6X?!SIt-Jh%%=;5?D1nvaMR9^7F6S!yuBRvj)UlGFT6_BH{#<*LP|IGIS#z)*C-Ci?13Y{g$dm{`1>Gi+}P7syHXzObMi8@&P0WPu9^mOh=|`@B%?%Qo!Gkf&+^QynRUbPntY^iUNe*R}tEuD`5xL8lsfw@Jk}mQ8#+$t0Cn)C+u8dOOjDnOVDfan>8S#S}F&Urm=qKVJWsnz5M7tqLX$Ku|b+=0}Wh62EwY&}vSP$sw9m0ndS3^tj7gA!a&ln?u=(2wXkd$0rcpL7Pm)mj{~$ZpE-;gkI*k@TbZr{%&}cb7*V8OQ`)_=vTlmzNsR-RZEYy{KL$|g~5r+ED4JWlL&#F)N7-!xMQ+$+HY=TR0-{v>x#>aTRYb=2vIPFU65K9AE7}^vH{RBMJ~JXjxm!aG|@I*2Mn4e1L!Je9{~ohCbE>4U+_VJn78?ZLqG**<^8td&hIP7>Eaf}U?*b&!n0t^Rx#=CENa<@D7_E2$pUc=8)~SuTy=BXgL|Nd7$t%DoG70i67=(Go<K`>KgQp|>sY3H>Nz4Bz|>f{Tth|Qx9wAm{2aw_n0x;HKKtQ+=K<#Tx$d%Ru}T%}&ML)a+z)>>KN&GFjreskLxc^*KQzj}i`$7WFIJjNNQly+O2DGyj-3@Fea-0mUX2ShV$lCs4#LJn{rGzTQTgzA-*D}ahl|BoVFdhAx{{8~^|<Nd#b=hld08OO1E-CD%Do|fGAN)TNVADjt)tSV#))M{8C7%P=6Jdt{c0`4?rpkwyfDeU_RyeYN4X*<#GD0{x#CGnQpehA;MOvT7ph4qYP7Lt=FAh$=NT2qN4UH$qkfLdW=gMbi&vQj*)Vyq$H#~u#EYy)cNYtwer+}ZVet9(1n~3t`}Mn$I6*b2BHZdADT4AIsZxIpF3wp^Ks#hRWe3=mi|2w$_j2x=#Gbtz%QmisErK3@^U-E3YL1L6Fbzv)EtPXdCpUMM9w_lT5r2Pwi~9OIgA*;xn<WdESs@;mVN6L@h}3?{c{VnZte#e25|O&$q0$s`>xOieII;syqW8R!%Rx@3x@ZwD!krmA#9LS-rFzhs@hraO)!=TN@HW`x(1~2*)cD)y-90Si<;1VFs2Tfiae8pL%ZI2#pJ7yZLIpT!K3x`$qTJ2wn_Gxl`0C@>MV&MrHcAFr!t1a??sH`yKwJij<cTz;t^cx2!Ned5eW82%)Zq8bh)Y^>E4!#IS?V2ja$$|wP~qPS2stwUbzrI(|6MAP{#Fd2bQl(ByYnm78ymAb7z3n(wrG`HY=F-oOrVGra9xh_A{stc@b4UlsE+0GQ<@KWZEGA0`)nnNUb#R>y2FT@;Xq{Hse*LOX(eV9qpTLCoT^$)l|j)Vv{Dyj*%)d1hX!~g6I#Bf6=IL<g(_zoX$}v<EnG9g6oTlN`?ag9byRC}uLm1EPKKL{UZb~>w0Myvg0fIXAN(R-;Q&bhI68*TGLFKDFYo2+lS`I*-5si5bQ_dMxHYM$-RmwR$}rQLaEB&KIb=p4$kcgvKNY2GgsY5s*sOSRt_e~VJ;F1c?i4}a3e2I!Gmx{a9%Q5X;=kGdAr9XD3puz6upZ`ueLNUH1;0_@WY76%^2ww7`F?Qi3un1a9W(;|{Q1%f#JNT@Fp)-)6Rh+olop-o3De`f?Mhm+Gu83?!6$ZQsN`#blY3UsBVXw*V@pOk6(tYvBdO&35mUym0WYIc_vOVf@3+#_@RhWyb~lS7#80&Uc7?8LI*9GmTEGh*QX-?ZSx!=#tFIFT&n&BL$CIh%w<{djtPI6{{d9>PX(#z{33YAlit64fBT>F7Yz3GYvM>7g(^?K>1<*Tn{mA?b(xm9GhaaI#tU%##uaODH`l>gmivUB7{N90Pu;+CjLm`|RopSF3Ns<O@=bztlyTyJy<-)Vd&*ljY`Qj{)G>BJSgie19Bim!ebn;}O5O7u1NE)T~^vo_3awgR{jMZa&Xsj!w>#@c^TmdgS>d;D&j@$!HYT2$ChMuA{6TRFDlgq!sYms|CSdGvTl}O(9x+w7uL)XkL<ucC-iJ0UimAM)h;$s%Nvq}rCWS}ag`X{2TXAy;y6bJ4)RL^}~$GjecevWP?qBvGRic}XXh{SK@0VIMBaVAl}&yFc7x7B=oDh<FsY6h^=8vOM9TUf)^1K<FO;mjn-S#R!T!glNjF6Ld(6J#cf@DPrXmK)MHV-~A8i>4+*n0+hNn;Rl8A;yY$vbBFu9T#HbMyf^_C?Qu|1?;J7*a?g(=NxMR!0^NgpEMY54W=mVF@JZ%yU_y}KznV;(FgHiN2W`aN>^+548j^4KL!elAfXilBywsj*7?~G<?R`=S#vK;7HelXgNNV+7$iv(KY~-o1l;_(jS}fJ7JTo=qqiu^&nr3o31ddt#*#P~T$>sG8{QH~(XzzR56@PagVLa#C!#dQ)Zis4{x4Y{nfiF-gqd7Lz9|WLkff&@vGXClqyT8-r8V(#WU{iz4RCI;M0**F404Wvhh)-qHT7dFz_xkK?=ngE<W@WdXFt@BWhZZW`#&;#k`&RZQe%>}cqRg&ZWR8UB&7hO`Glxp1V-m@tL;|%;qWSERlBZ4o7YPwux=1ARXqM>MjMYiKMHVpSgT;f=&XRP``|rG3Vy!&E4C*m2NyaPJE2ig`w^Z=!5dsCi!fB|xrx3I;IT&v9Jx6#KS5hS9)g3vK)BI55Ew=B2!0-?|8)HW@M#Mx`FSbc+cF$S#wu3|f_W9onax$*Fm}2FmZyN=n|7K$$swPFI2FJ>l~Oe{@mHx33%(`iLDr~ruvrAhYK;n0W9Kn4^)Ian%FKm~0@+u=@V=j}n+O7J5GDvBT0l}Clgn@*<Y_RVUPoC~oX6I@i<iJK#Ih$MP>+@a+^eT8Z>6FqO-@2$gd2rsaF0Kl&S(-itiidXx~HSy@poWx*=`oCfhINxr=}*3wyF1nh)wZnJ(GXC#n9?DW5=!jRl`JX=t7L-5nO-LWPE|+;9KsMmORv|7ll)r1^rM{J@od|xxh0s3L;<ouFpAW-OD>z(#m}_YQ0IJTwg}N1^HgR=!E$b!tf#@v#8*$ZX7p{hU3IXzg4|}(S#T66@ddK$@OpA8Iyd@Y6mQeG%vxGuhT71>Wbz;5o%YwP)jwIuj-=n`J^GPzm7%8I-dYDZ~JZN4cLPRG{S09v$iz^&rYZY06|n--W%2S)Q6D})RfqUDyRqSBY4kUe1wQRi@f)nwGie;#7oY@CZYw~5CTa}53jB`0h-qeM%vdJ&O1qsz2b(nIERgX+V#7@#h<sDkkckI4`^sqwe}LZOG6aJ!n=%_i=wNL2iT;+M$JU({Kx<akw<3Y-6bKi_h5#^)l&!tZ=icXBOsQjkt(k)D)fny3(&@msQOOzntD>Ox1xUlx<vL*tk$ccuBc`7c2AWP@@-UzLxEwjFHjDnJFR_`>(T6RS!=m~0I9(qq#nkJMEPf|jRgXP<l&EKq0zpL&QKqV<9%0$AlJE(%Sz%2*~6?&JHCmCO8~P^>*c4N+|bIER`dq~q_=2IeBrGKpGwcwZaDcQiZ8N*f)VA*jN8%J(hMe$1$YDP<Mr(eW8dpAFDG4@M||%J?9R;ct`J{VVIk^<*`QEbpRyTUKL@hrH-L`Zudsn?K$>c_^a0RQWvu8pwnzzJ21>mQd-i=emHiN08=${d2xL8N8+%GEmhy`PoXKI|*Wt2DVy3^<0LH}z-K~dwwWx`t_I~w0#~x<Hg<oS2ggXLEz-1R>8X=7hgIqU;GaLgxWlpX%z*TmxLVu9^bk&3&-<@0vvw?=qI0lJ?(K<_4sj0DY6_Je_(wmz|@eKg}8@+o=pI<3@=~!={Bw4GxYwEBU#`k%GZ?vL|@Oa9EMRw~tM;-XOnkPZwZq!{@@0}O}hbs#35x#At9H}L#Jf3d61mdE@K_~w#py)gTxKAz}reZoMQj)1rPN!TrYz6$Nr++%u>ML(O>NqzQ?@lA23<iq`Xez*dS2<1=e-Kv29OS56oks;Qm$@Lof$=p%J)oK7&WzNaQmND&EL85aZkgCN)7M{>k&cM$dGY+yxq57!I>9;Oa{n=2fCz5rsC=4auBD`RFb*>4&0Pgno{$5%xKd&|l><k-48a5qm#MknRVnKOK}%S^zv&p%D#rI7I%=2b6sC#Z6d37oieR_Az~DLITR=!-Um=sb^*Ik#lv3StW`9xXi)+N|eX!V{>>WMUP1r+P$!buxr4u;CGtjr>`V1w7wc9MigAUfy2Ev7Z+7X5zJ>aYOw#Nl}RV~0#`++2Q5|WweRj0=?@~d_hlFAmkRW=$6R<?6PE5$MB@?xUJ#qlR_v$PbhzOA$lC&En&MSXRf*LzxSC443ovhrXr*oAPx)DChp^W02NN;GK^ejbz1lNE(xfKWKaEW}P2^v9X!6t{V|xPpA`I~-<a5mqoY&@#_v>VzP^+*uF4qYuBI(%610l6tWxkoz0D5|8bh^T<)orIvhOB`}O^iS?`w5Il#iNvrOpmIJBz>v`}rx!>YGE%7|KA){#+fj%~Mi1hZR*I{d5yz)c|Uq;MEV~*2Wg7|J@TaV3ls1>_~e(RziM^Grm+6>+F7E8hLXbCbGazj<hQKltPR2VCadJqa4`e38IfAl6>hS@EYSN!<Nn*<#Z0~yA$MSa9bt|ayoB%a-a?d(!_ef|bhujRe2g}E$>!OvE9rHr<4JdT#Rrw^gro@&Wc8W8*bb92oQ2Wty?HeyX=Uw0mPwqpo!EdGa*W4%e%3)9d??2P*wU{)LWB;LTY+#Jj2K;hoeCWz=Vye^2qnddH8Qpm4>l?k%~bkZ0EI7U6EP`tPJiU|=o%&q6iu+S3gUJEoxY-0-`vj8WPauk7-89h>{N{xCejwRo6AFU}tuMSg0Wgq@wlYLkm#_Bq~y!;B}gisDwei85`az}udR#M9->Oj5TRNlsP#|oQ%h%o$vjvtY1dEeqbv9Pf!Vv1<<l*9$TPt6<%?^0^9NXSEr)HB2ewc4ze3#R2rqGOHLET2APREFunQotq$-|J#wz*tSe)Bhp5-%EmuwT`Gf3SHs~k|Q#eYCRx;AE6=Ue+|-;Y5Qn3-)Bq5t(PK^Qv7I8CB@YXNA}>!c0~+=jWxI+xA0VK)UD3#LWo<Q+xiwuT&>0XF3cn1p95D-f&k(rM7CE@_|GCmjTL9X;T6^4&eO*w&U*$PU~I3X$5MO_cbtC^0cl%&)kxzUz?a6bAyro#tP?C*p?c;Brnz}x6!wst3ZR*DEgatJ6$>eF^ILfgzNBgF@X)N5>@|@k8`*F~BkTo!Wedb&*_^(-77lo;XUP(1!+^oIYMXq;HFO_+ra2uevN{i;d6He2>{MQmG=RS(>LHiYIrRLokY*SJ%0FZwP2F*CmdQovo7Ly!;$S4*OT!4EV13lhxJF2=-uSakU!CIhyiWACL?n8W8oVU(nKvM7;a}H^Sy781{b5G7u$>%X9++qc$)oPPBg*+KBX$K`6>9bC^pE8FPGSms;2grv5;E34X~!pCwGDrAXqSaOOmRMY2n26p0<d9F=^1ac3ppRVp7D&48k*G)Cgvx;c}3zB9wiOof?Aji{>n!wJdp|QHV3m>toUo^b0`}o+C9NZ;;UE9?%Y}r7Knwj{wsx{7WD?xSWMnQ=a~at57AO=LbIHk-ZD~f=tBqZr&qv0QZBdJYD(xf(BXJLJ4X{}Seq`_1;<pMM$K9CASVVSoxsZ3_lQ$!QL`fOUIv$DH_EUu-H}%tVs|6^ec`x{J@!Zuud!jjLzkuV6WWGOr*LTAC?3#*owOm7Y@E0Fxoe_|u0m%CI_>dAnRu{oio=(Of9X3^8lw7qD0jm=x6heb=j4J0HCqP+jB2!FVlf^{E6o@B!*-*THc?z$PCbdrt(3}uplyoo>%GTfE+Jy@u&-P^8fVeXT#kpegI3k)s+2P7A7nbV^f<ep?K!#Ft5!^NEV?SX4Lm+`1zeusp&kvM*1|*nV&_jlVXG?EUU7%(AU&{<I@W>2(dkS|9io^L9AT(U`UDAtN(VtYskWDTGMFw3m;?DtQ4j!!2Q<J>_TWI&)L@ID=Q_Hfk6l#NJ{gPHq&(`|rKs#beoC;?R#HJ@*`@aG(VFQes-e~-1biLh9%!`in72byO*WF7m$qW|^d+P){Dyb4@^tPciXpK2YbF^JQ_L5g@K`+5$>`O_xfE>;XL)$;%x6PQF3rfNrGItkbem66(bKKM3G#z6>ebe5tvw2(*2(en$k#-zXGE4re;;PR-v{<gewA6UOWGgSc>rU$9@oJv?xl8L^p4s~B(KS+x?<gw3)Zln>Lu&(fVog*BEoDf!K!)KQCj$pR`8Fx+Ybc7R+L)N1R^<~+=A>2_oid{%Re&xG^M)tR-PU1LH<IV_TC!cEE`r6y(Q=R6{(h(k@g)L%D?^0a6U_W3UZ`eE7klv<h4HldG@koUxVJ(WB4X|!Q_ERbMoQ&>e<J|Ll%kM)h>a#0`V9ev(k>iMkGikfMF|&F8#XUv-MP}0xT3mn;o|HtmkRszYO)_0|(fY_$yPT*aO)npBDu3Qc*{ss#gC2L8`urRLJA-WLBlM=PqXPv`5AOA>ai}Lq?RVYQnU5CZzIEPWA5DX0NF$?LZGiN{#4JcQHCYYh-u+V0aA8=lE>}!~%1M#Z=m1ZSq#$8bBi9!dnJqyigalLyR;I<l?wk0LQXFg+YK1)f}IU$Y#(DrnVW!;APFO8CVbOpzl;*TnAyAr}T`xk>o62a+gQ7dWWx2^S3b%n?)^SJN|%bazlEs7>zD(b_B08jiA73GMV>{<GcORE1b?|t+Io2pnnP>6;wf}trw`=-RSQA&1VlRF(+s9SL|Eybh!04fP<d@=wQCQ*{^sY<lOL2$d^wg`tirw30<mE5}cl8{CvXwy9o?RcXIHfbua*o{Iq|iEpq=yd8YmVl_2IkV0~U~u0imx+!Dt69Pm`A-{`UY?g}tv8H9KiQML+R(Hn4ygkuGH!m6YjI0vYpCn?#G6v<%l0&>OQvJ<!=9i5Nv4Bt0kim&7@P$MLxJODs7&@+m}={!B?0e=tAnB*AU=Au0Tpt}9cI`Q1TT-y^<8aw3WOC`UTDOy8_Lb_PbBgU-c9BU+it@IZ%%NeG_Cj97LEVq&?Fd=Za;U8s`7K&x@bnHi+Sfl`?+9DDc@dpLL8r}F$n<%m)q4C?1?hb%ZKo`HA&f#oLA1Z5DNsk<sBCSCL$M#7_knds)LeA+6!0y5ZsOKv`?x;-|0xPNQp#}W1#^c~FdyvU_$pXHflgCV_c}z-LKyqpG2tgYD^^`DSN1<Cmuv+B9M*`sB&sL%tuzss#(gPgyP!*%%^#KO@A<UvxIKM%7C!HmJ&dl>FFVv3(QBuY;2-^0z6PgRvS6C)eHBole&ogBxaTrdM|79$ElLP#mLNH24kBe?g3`wPq@MQglx1XvZ%m~4&@uZ#Aq6`K&R@zv?5)3(g*my+U-Jjda{tIW|(@ho}Wo(^%vd0hi&UEX9>QAr3QKb-^c69iKXEO-Rm@Dsv3SEOQTV>m&Yi#6Wq6);Q>mJ|xw40C4`zN10dVgu;vpNN$PqPz``6p&tL+DU8{(Ile5Fh}vjMs=<#gzpVsO4C<#<j;eGRam>VcdsGg|@wC+a{*p9Y)zlCy<_>Jgmfz+4v&n$R{+hc-S`@Ii}=Q@J5mRWHj^j*gt&$HOuicYG*c1go`G!w|ea(AU8s6;G?12NEh_TQ@nQ5tgWMN>=KhgworPfJ(ykf!#&{DqO7|kp~<s|axXj3^%c`5iq}N~H@Sll4PfE`+UE|T;ZcPwNPMefED#d2EI%LdaXTkH&M290t`<j8kXYcFu7A#c`#v;-nR)D;Zf9iZxAG29WQ$uXz*&E%JRaxBN=WkxuYVP2W7zUv;G3ENMBD&;(7DhphAUzc%{rY!GKts8#2!(-2-kixaJ1U*IzE&^;p`<b5tmZOqYU1b2O|)-d_(lKI~ROTvF3_Qn?ixt!LM`Xs4B;Sl#E7O6l2E`m1qy8u~f#pWRD5q<7xI`)Cqz$1v+R|nn!C*8h(gx?a`z;0D65Q2?@2om}G~8q)6emMT_+M@f2Y5iNE`OEBYjAe%&v5#v>Fnyw2!waB5snw4Z|7J+oyUA~)bx5JaE=K*_WO#nnE92@G`{ykWvyuxqWCMec#v3_GYb46H-A)5f{gA+*dKBm3X-6atCuVUGeU%h)Q-XgT6!J&Oy+gbOG(6n~8{hU=EO<4ARO68dMnA9KISb2xh|+`*&6#X}zXS-;E=(Ox4z3fW7a_9YYC4lm+144PD)+AYj2EIy)C?dWXSRURRkujGeU|3YdId_1511V}#=r}OVlCc+}SOXW$1ezVBiDwj1Mcxo<4-;^4{PLM|paes3;tMCsM`}UU<+gPtiah1E3-S<4A&TbkZ|0ED3zY~`ZSaD}=)`HTJB{Jl(&pNZ{E@P{kDE&W-uOC@tB~kloJZ%di2a<AXywWVVl~;mF413-Ac3_<9aGXS}!?cLe3CaGiNZ_wFATlCYepZq!jo45_eK`M`_mZ60Iv$q_%ZQzP3&5nPGFM-Ey^9oIb1H|GSu}hGQSBHonWp^LJoOFUt)@-VhX8?ri8f{8=-^+i#0a1NYODg(;HkP#%i{K|M*W;Z0ejW6{Q#&Bgu%DFTBw+^*=*0gN_;{KU*v0KZ5~`-yrtb;{cPX&V0_#!zY?eSCUkmFNHBmeyCqmy3ai1$E)Cv#E}$`X@;0$zOJcFjgsD)BGrftJUoL)bWXdtZX56(dvUqZ+3ZK|~G7ak`&{U|~HhLsV?R>zi%~e&-yp(YcBIav7>^ve<F&-N*vVIJ5Fp!4;)(KE-r4qaq)N_6(oxGXk1mv1marpO3wiav|j+`QoI-u)+N96c2@&Fr8!5mqHj!L|^0_YqMN6xwH^&ghjlkT-zD}u%zFw<IJX)Bo@lBH@3Hn@pGEWhcerH{%)0P0Zt7Y*2m|0@9@eN!svFDRSIK1sQ^H)*rBIRJ6#Hkm<)B=X+_{t}^dhko9<C;gEVdGj~cKkzO_x`K`!)|cXiu-?!q8jyMnX?qK`;$spqVJPuO(qBHe`%(L@8Zb6aE_MFBBZlP5RYenhrn3%<VJ~xXA947`Jyhpu!9*-yp^DF-0vkk5f7-ozrJ3&9jN3sej^6x%+2T8;xZHFRdWlT{{uwE5<P9Y!;*g&{gQvC-bhzB&T6z1g{JJFm!2{^|6DS8aIm$qQNcsTxNLdzskzJ-O&Us*F#mWNBBAB-|%9*Keg-E29em6{ngRswS+xPqN%9+w&(n`0?6lwJ0I#~j?GY&0Z6(lAsMDq(R5@&VU2jV0p+U-$?RL0F0nd9W0ATPe)v#SufJq!IpH{lF8gJd@SlYmB8YiSwx%pTs-klPPY9}ZAVHuP^wTz!!IM5va3P(a)5-9Dh%uUy@H`0A#8x+!<3EAP=gX;o`za&IouHqYL^i59UXm@>115D{dhF$x@rJq@F0W$IQz7N&<29HnoFk?i<}z-+r36SooZ=bW8xJYot$%XTs6UZ7okx$SE;Rf_84$tV$||9kM<=C+~hJGUHA+t!s2ON(wZ7^I3r4EAmu0p4Ra!9MnPzE!<4el~Gv$*oJ4Kfw&3?VeK}Byow&)gk;6F`o|56Fq8UN4ZSIVX_C@1SCKHwJ}h4MrO#^QYt**aUa%F<9QM7y2Lkp+R_h{r5yzJ%pOo&p(AYr{rzPGJ88_^$>Upn=B@WNkbjBbITN^upj~NKHO(G(T+ji!ts$CFu?i5e51c!?UM(ts_JMk2oO&=KvfWL9j5zoiOCr2@YH-3xes#3)r{WHMHjFm&!#N0^HP$H<FF+!Ysg(m-IQNs;_$>Mz1VF42tpKvVC?_Z#w5^jDl!azvYNE8g2pBbK!+Nd=Hgk5=(}7;CYgux{v8~<S%jWxVv!ua1H5Z}m&7@4rzwcb!FnF8C8;;RJUvZna(W3C^Arj&)p#Jp3WuHWN(H3+SqPt|`_QM8@AKz{A)^3eVqoECOk6DN7bjLU3Am<1iHgN7A7jYp8on1C+8Nn>IwDM87(%z|>T;6m_n}-dqsoh$wuTgk_kp8b0`FiN!89PG8IYOl6UOrr!Sgz-I%FJw4cq>GNVZ#78Wgq|MV1k96>2N7MqPS&hMc9-@-~So##?b;#$!t=qbi|zvHTq%pG}d!ais+tm%(W5)<3(iy{%fGu9nfF_!Ar7Ypk4O5EX?6{&}U%Q!QQVGq!{B8=?WAz(J@s64_NdOBoD5zB_zpq7J;oWA#hnb%1%TXX768JS5aENDza6jyl&H!9?X9Nn!)TLEWi@gHegsYqkg}sbbie=t(dvn{UfRpJc5(9yDKXa-4!#fV}op)qCjxn4E6yJ0yqNC&@HkZ5~6WvB-G5&agLww!njacc877{yHjP{7j<nO*QO~)*EY~6Yy+wQP^f<8F#Ic(HZYiCJn!z2L-cG%cj&w=2F7Zj4NSA_ph|4jN8hVzw>!JPhW?~$R)S9x@x^$uoct7m-tQS|1(N){{XPD72VXN|899ba_s}_XexLxxa-B2t*q!vT`z6N&uJrcbA2UZ6rNnV#BkcFU?_EOo@&Cc-+WN8t-FKhHO42>oE;`h>OmIt9gn<MR1|VFROc;;=@$-qy=_2?o080=V+f@Ds3qUw{Gs99>2-SslB02Zhm{;BP`-a^PK1we#KM6wU68@6~<omavY%Emyp-4t3+lSX!eDEc|L+Q}j^&y0@IaqnD(934tn*sU1BlAah>F*>*jvd+Y#rDYEQp1LCA;ahF%L<*l-uLv~cJ|lflps)5RaHIdlF0aHoB?4)RxSx59Lgv}Lu9BtN1<^F4YS|?nwfnxifT!MP4biR<AcqRrF@<de^KSJ<}KYGNJ`lcDaLZZb}u#j2>l^2mVAydzB{{S3*7;V+c`J25K8BI0LFGJ9c(w71co*V02C4qefDl=4>F9e<wLeK?>el*K8`XS>C1CY_zuDBLn|HL+wA_!^?<yMS`{@vR4UC`6@ct+1bO!ME>yFKP#GCAV1qd9f<9fa3*&X;`Jp}6plggD0ZG6i58wjNZcz(^aD>XRq6fr<l4+SofIglJ0bwC{xYYBB^#1B=jk)+7de4N9G4%Eu3exG&R?WHL4K2g^XLfElsJ9DJEeh*Ns)0UuCKy1#z#8Dd!@L0C;<;71JPGUoi9|76Xcu4C<GLVBh1(QmD%B{8$3dZBV63X@vn<WhB&!l?X6RH{48`ngPecI<2nr5FEVT%x=5YrJ1_pe@0f}OMK*%axsEX#PQ0MrDUn-|Z)FD8H2#RN79^86<&~^)<yWF{$OEI;5-F184APDFK-*b^$a^4ks-|P6^59PU_ptMK!2tC&W<17bt!4rUAoQ-R8yj}3NW^i*Nm{UP>n?_MY(D^TZOQ}-7i+b_)mj4gmTS>0`C-FY_l^h*(uHQWvp}UveQa+dbNwQsHC&h*?U3$?y=paY-mrp|Ykef}GNbk8XeCO=?@jbqLcK4v>yPs<*0c2u9>|TZrpSyID_d~er$L%@yellvb9?f{spCLO(?tR}*YUdceAy|-}OLuN3*`?Tzos*bljIbY+5|rM{|Bk@k9q)GcU~CeE(MfPSoBrsWlblPS00HryN6E~Rp9E!r2$Gekw(^&qNvrVo{xP;bXz68H7mam@T+r1rF74J-%YeKVp^TYP0pGu+dyNYN3_Z-vrebb3o^J0iwll-mnU_Oi)}=B4N+w(Z5#f1oZYt(fw(g>IVySid5YbRHtKo2%hCSl;&8&p7R&-5{WiS7QEdymVGZn(%FfubVDytQT@?=Sx7Y#HS78VbVr88GKva=~Z7OBHUns?va^bl{5DK)WUE;3b2(=L%DK{oBeE*ieMV^gH>SOq~UQ58uRjgfS})ytO+i=`YqJ5^OpilQoIe-DU~%&4vAki75gbgbEMvU8>nWK+X5)N`RMWkyl-$gtRjHt&VC5oa@0BxYrwXmy>f>MF#d6Uk(yN8TJxYa+hd<eEr0W~C5}MWQ*AGbdj=JxEXq5_UC`E`e28EMgT!gg%UMCX+~KL<Iu|3l=7wysN5z=ZFA65pgx`4H3IcMG+EUu)w<!HbG}Q9=tV-W1(SH#gbP>&l9mM&O|L3%;f#Fs7^Q%iC>H}xh4?fEW2E@&9EPOiZm39s@iH+7>r{gnM@gUT9ZhH#e-wPn0v(5I<qWvB@0SJJySoxGdoC+por42$e^LI6^%(_DLZ*c8f8vt5g&FDGi75bomI`G8cbs`6QjYJXmU7O$+oNvt+6f}I9PL|i3ygOCIEQYW*C{6n6Nx7wsx{pvfGjO)GV56FOkLJtc9tfO0!x`6^m#v6NYJ6hSRFn!eADn8hc?FfI0i2VIpBUsg<GVbo6*PWjeguVGmJfEhrovY9|1S<@WP{G$jT|$Ttlv7yv=CHo`2go#huLk_HVCqAiKIBbjV8`8C%a*#5(crAmrauvPH2h8)>FGUC*GEEY>O-LuSND-@ZEey!PtmP{KYz3d{#mhtqwdz7=`*vVw_J|j$-<J@366U#nRe;pmp+}Mrnh{a-&P#)}=fLKH+2;*2B8Jnk2BG-$XVdrM%X_trVz~O8dTWek%qUk<aI6xc@&^4ofc<i$D2#hF)O;^U$bwH4J<p0d-B0^G{4h#$j#>7ww(TC`zLOBzOnSb&q+t@&#Oms5mB=zNarY70&tI%EL$kc7q_ilPAq7Q5KklqAgu-T_W#=avf+d^(V6^%xBowQO%@HMbykw0&#=fNzkvU3c@pjx|JCX6WcU`JNOnygv5EESuQsC<o8RI>I}-IuJx)ulK&hcLp=9w>7Br2mhf8hKjc_l&}@Hz|`%zSjK~`sARM-rVfS#Y`0D(f&<hj=j`Sq|cv8tzUM_@%2hKaYxN42_a+uW>y7^*h&8?HN%M|i~U2+EHS5U*@G@y3d73Y9C27|1BO|c%UjsXdRunn&q}z=St@raZ?p2K>bD$amM~gJhqKHP+5m|<XgD-Atc^exWIrQ|`K^VsTm)I`O-n;#QWnenpg{w>rjw^hEDuJ4Nl0kM_Rh(=m)Awjj%S?M6O3>ymhVjFVawT6Fm@XJQ!7V@nPX(K)N=!zMyRwGsx}h<<3Io)9+1f+5_vox4Kg5&<9!4oNR^CD#RO3)oQZe{A{hw`L&SgpzyQJ^0RU`~qJe5EY^FPH>W7i4so12`C*|5voeoS}*B-a0helmwmQ6-%Rk2AG47UbXKNuH291Smy7WA{O#zuP*p+h@pR3z63m{OW_fRBqI=PtXC&SrCXz^%YggG+;)3xN`IS2EN*2%<e^h&`^Mh+#-gk&cCE?aIEoqQ;Sh{m(}&iwv;@7m|R4b-I^7j)O|FqV6tc`DAl6QOU8c#1F72xYlc60%}JoPwitBqYX$aj)TaHJTmQB7ED|c_v0IiungK^8szl$0Ag4vfVQejQxYIWNhFI;($~ih#0d&v4g*OY*UjQzN$_98{@UfUzb@4qF9B=T>ICe7%{M)l0O6W?1k{($qLV*pA2HA~!p2rHd<xmVRQ6y*arJ@9@lm&oYfw=`Dh*`l+-BY2JW4&_<50SJ!0+jKf$99}FQky3H_qMinWe(|zuc7ImW(Tn<~?3P6+S7U1GU7q=x&JmYRa2k*P464f@Z;Cu3^&w%ffK%k*8(S?ewNCbJJNJ_zuF~sA?!;*p7a~b-9+OvO7qdDIXFe1LD!Ez%W{#X;41n!PBdN^$x{aG7_ug!Pyr9Z(-0&!I<37sQJ*w4i1Zi(z7ig8Aq2i+~31qeKZZ=8yA)z%JPdNW@fgAFODpH68rdndT~TykzrVs$B}ihNghWX$ZIiKS@aSV)y@O{^LuZKGmQSJI~<DeapVVSJkLK53@Dx<{-c-*eZ`pfcH5E^nE7B;oHd$n_CGUIGQi}gG&2oJAv!cfB3Y1Z6O1CGn!lszRr``J)3f7LFxApGI|+f%o0pNdaW+Yeb`t<r9A@&;BJr(HB{3?=e8e23fEB;uDE1Q!qeQ(!%x><sh8gs7Ku}D&1giRspA;~puIZ<JbJw8382C`nD%GCzMM6t{r;`x+hyVl}?>cg7dI}Z#t7Z9$qF#c@Jp@GEQQ8~vvaaxiJ3c_h4SKr&B4?`Ksbt~~GgmvNdVAbt+ueLmWa3sFnoS#2xkY!QjgeO6I%+qC#RFmQ9hFgm<M`3|c~tf81SM+K*-z{>@0z>jJx-ak1#}n!Faj5>@cT<56I$^NE=3sU4Du>)j$x7DF81n>+hAbSIU-$k9T)3c_{4RjwL53)NOP~D75GhMu)94@WnzsC6kzv#9Isd7qiZFdsO&<rBA)oJYeUv?AMBo_$PDq7R+QG-Qvu7RElNGryC;WljUs6j_N}U<>z}Zv2hK8PWv)E(GviREA9F(`MS+)SF!S$H&(6tW4s-T2pF|>ggwu~&=2ZR&(qpI=8<iyE8e3|jFS5wBkcC~F>Z{+0RAI6^*EIXd-duTakb^RKL!0%0Qp0^JqYHB7)n2NxHfX(xjZ8RK9%uPXp;A(IGMlmDn;&F7ks@v~T_Td>UQQ0T*vJ;RCT*2MSI=-nHworD=lsIi?)=UU%-9nYKR_jb3Xtdmq@uvZ_-(j)O>Q<`^NW<5iNkpI^hyZ`+XCpL7`i5^JB|n<zxObWP^Cm?mTqviQU7BUT6UF_aCngPB5_CP&ZvJH*8IDV6wJa&;w%eIF7r3zNHg`cK`LJ9KtA;#-g4r?Ui0n}Hgg!*4zgFyu5an=LbUv#ppdAxo+!tbAi7$*(AmA-pkOabJGjX05zcN!D^X0S_rX+MEe`%+w~_XUGBk+G9g!%u@J?1~j8$@w^B;qe=|4-x7Bm!YoVp5!ffa-Wk2fgkcQ+^zvw%k{e#&i7e<&pEh8AD=S`=R@_ofD!4Z4q#Ew8tmmq59D>)DI6X7XT-n$Ux$s+r7#_}Z$)eiHyBGoZ<|Gnc%d)(U39o-)LW>nO2-pf?}I+z*&D9fsgRob7JV-HUk2BHF(%=URrj&T6JYnD|(LTLr6c&|X!qO`Xj!^A7>UM};39`@*>R0#+l3>w~Z{hq`(EjZN7)oY7ID%99dBo}(FxOi?#rrz6XjqPE#TrKYGdVh09YCzSG5yA$xi!034}xxi@UmZ1ek^*bWE@?wn!^ky2Qy+8<<nGhIYRBbUnFp3%69T=@AHWa-6qN;*&SVs5?21bE8Fv_oJQ$Qw)c6!Sw5zZL#FJNMHQ4+C-K|LWaLX7tAgwbI9Fq+SOn-o%^&x@jzYw5Q`<DjX=#pSZ<mQvjqSl9RWy^|9P{>1UUZjJB*mjKum&WX(uCX|`zJ|NOQ+qoq}@Pq6t0S>f+&>?lL7Tu0@V<EGG^^zn#`Z$3*DHX}u!=@s6QI^yp6mc~aUL=ftt;QHh5|biZW@Q=@4RU}3Ko#--CiJ5?&Q)RK4!b5ZqM!>31p?uw*7&C#x8vGtFs!d<eJn-Fjk>qey}4TuCAtb76TWOuIz!@+RI3ksiU{3rKc~D_C7zy)RR?tA*B~md`b9y4n0pN53_uLMCa9RAo=bRw?Vgy;IbXVYnNvGii^&~dzKa&y>hKfD3>I?&JrKWJ2?SMYeuHLwMLmFqhCpb;&LWW~`yQ`@@H@+jl_VosiOTzFLX^DUG7}PRkmdxD)i3C6((})cSvZDjmD4X88>JVlUY^HF=>+<1?<hh6bM_(mvAH;~CcjGb;&gdeDx@S~-ybqEzARpHX?44>d1v(T{{%|JSpc=IIOFsId5J<LEUKt!M_r;d8&!dj(sS`fN!2$hoco}j{N(z`lGR&<BJ+QNlvM|U@7!VF<kvs(oLY_JyOVFN7Hfx*ni0+bo`L3lHofkz73YDyy$yX9d=o-&OR_Bt0uB}kdSUH!(u$)^8Q6iGdpk^1HUXDv?p2|!(Z@AJ!Qn$B?kXo{LQN+)W-Yql$wv?lj3q@*I~3-4WeY?}-AMAk6#W)$vtY*b0(j2IA){eK=Cj(?YgI$amFi^h*M<ivBD%Ss2hnwNKhoe8+x*ML%dpUej`ExJkycAy4^mIaU?MD^W&_074JkGOSdumhMy`bxqB~i6yH0x!C<Wl$g6#DIOkQ1o;XU`1Hm!M>LkkE1_;;%INBp~RMiv4YR5ncG7LTMEf<t!bzMqV}g%nY>-{a4H(2u-={RJ0fXBqkE&cU;3LT0~3;*SNY(=uyZCFzYHepyQDHFf}R$q`p}alGX7Y|C^To0F(fyr+n$5TYpPhXs84M*~Z?dWEv-k4h+=XEqUNu(U-`Uy8mfo(2f#E`aTgVY$0wLHPH%G41z=9+}m`$T%)>2rx@cc6gd3Ht8%hMKZz=uP2sGgD@0hoKC{L+%ZZD2f=ukSs<-GN7x%}xJ5$PgaOA8iF@Q_g~G4kxeAxsl}F~D08bouVd}KDm5L*3G~+-BQ3|Llf}Cm5V)6#yj~u2)Y5~NQ0>j;fPk3-Tg}Xk;sXlur{(RB%b`R_)u=5Vx8Fc%$C^>L(wFzzQ8T&NJ>3)IT;HNQ2z@goUZ`k}tCyML(jr<D2eD#jReR$Gx;3@<ajFy2MH`vq|o62zPTIm}jH6hs^<}{t`k_~yScnn?YCq26pN+&``b$`U$yAvTWj0_QxAqbiyBbFq6s}coew2;1SjFN=H8aLBSV3+~DxISzEK)@5ITHn!5<>%eq7UEv{OQ45?u1*5lsxe%tcG5}*pVgt)5=#RtrOIj-wYQr5zp>1nBUm-&*Vt-gF#*%N$qBYsXin7-q?Au^@5fxt;7AazwK-rho)S#)h}%g=2N;SrH(rPlp^|O46pRO{$)Ash*6;TDWZr|=5;2&bZJ=c{=c8g$%;K=q9W@h(q^g_DSWL}U;oUru`>#ux(u3M;4!Y#fCD<)F@*Ad^Zjtw+e0hklChwT>wDs0CU*`l2OW3;TyBBfc%Tyoaw8Fm=jSGR=c)4q{0&Q1MWZLPC@u>EUW%YgiQ+oE^8Q6m#?*O@=0($jfV^0knMch}XIx<z*Le<I(D7h!aDwK&yur;)gm@dHl1@P}#M$r<<{(_*Lf*_taPZiAMqD8tefsAg^ohle@ES0)27_9mq&#2W5@C|PewUBn+{_cC)n^&3i>1fMOA$!A^n6;=tfw7$EmoAleLKi&c8QT_*4O0yCez^Oib*Z1HO)gy8Gfh;<MM)dNo;@O^01yz)boUev{=y)2ZlAOBg;~ftjApsb15{_>Dcn0t-Sgi=(KbA)GCt>qM6GMyd(9;71E|<HQACAw2=K(+s~8v&X*q5WFG2N}ykM4>bQrPn8+dmx5MJBxK%5c(QKH2WtSk)}meF$u#1DIDQBkuCR7BqsijX~*vT;CAy`rpyaC%Lb8*+4O@m1jVF#?9711Kl`&!Ys|<#!gJPcz}~x()4mSQkL7PPX<`rmiM8C{sJO;?M<t07#h_0D~{)oa#{^5*i>w`Qv7v+F%o6ch%iG#TAQYjclMmCqJTDqW}<jy82k~Au*0JkT%0Hb2ZC&9G6r`NlO*Sn21il3f_@8z*guY{fHJY)GsuiTV-E+z`-KDUSkerCZmQUATEA$X6SXLRf|*cG9nC?OgV))3in{NH9bl6{r*clLmpN#{$T>-F>9JE3a;-91gPM1Vxl&=Z3Vzu=0Y5Y)WQ13C^E4{{7;XAh&w~p?>llLmj3LrCf?z{fc@!Nu8g{d9xK@whyMC62llLv=;M;uY}kk6VA`sh?YdZlon^DSam?H{tLl;s!Z6<oaS*)uVW(&Pwpf>Gc@-I+)FopyuxqXR#)rfRCq<6w=TNfMe->4|LoOE>zyerSrg})9x1#6PcnTTxj6N93b$OcRrzmot>c;9tEezzSu>HD+0t>dB+j^^fM*dx&_r7ub#-A0-dfYN(+s#jP$(v#Y4{H0&iMBV2Bk(e{=z<KJ<H!4mkt^!D4Qjbf1D0i*It+=tRa4|;{upY@tDOS{F&UrT&e=bNhy>dof{_qJibHpGQWt=blyyIWtC6EiedaD5R3fDJ?Di0+CM*6t(SpLknds^`;zdl1ffaX<!Sq=p3xuaCsBUmDzm;-59^w|$t~e>lU?ZK}fW!QI&64?Or=k>7<ibCc10S>^5@^sC1B0nGVCXiLbUhV{vp+}jEPQn+QY^m`*QXti->iMu;vw4n=88%O#+=|cOTQGDIkeHyr9s)}_-NLjP;gi>mNCbP(FVFJnf33KtJvT=-k(Z|47f;@&)-o0SDGGS_-ms_5^IooW_9pNVD!+>btSBA^b*yOA2P=j7fUSCT#m+G9<lN#^|!#`Fl8^OP+3ApIz|MtfTn}O4U8F3n*=2>AaZ)}8ZdWv3b<`yy%+6Rw|H$fzG5h6ulv44+<m6D#>8Qo@-PnvASAn!W`td1l?Oa0mO0Ky8c@ItiUa{o{nKTZfEL9$q}QfeEDalPzR=+d8>x)?nUHF^4<f_cCCQlaiWUtKnkx5REF(czuFQt%oU!z6t8;Eb+rWW`1BWmZmaQ&(EEb`T$y5ni?_!uk;R*09iULK|C{~X?62njktas&H3K>Hej27EHlg2HrFc#KAxHLSlSVN&o%2qBN!j@IsRWHCBGned*%9{VnlC`DBz520Grp)KwP@;#~N}7`QB|9<gnO<+9_Zu$BXlRqoj);AmSQFlX3dcS;T^Z<K43AO5*i2M+u{O1%1j6E(yUuW9QCYQ_bzzew3Sl#Wx5j;;=I*{v{Q`vLebs?k(&7mN|LhXuMH(?ncW?~0656NXz|lb$Gor&2GJ``0dt&@guANhXcgQkNhVpjAi|jdg-q=}>KF@r-N2t38p{jO=k!rz%u4_v);-FZtz7kHnHgj3(X_8`EQacrK3Mf8FnsV6}dk_nrkJ+KLMY+TupSA+32c9~1W~j<4Dv@SVdlIE1PaH|%ZJC3wdCrDJ_y6w@)#%Q(&fXqLDw>mn&53?4Vb9_U>>p>-Yk>%2k|jV|taC|kiQH3&<T52W!Y3kw?I=Im4o%Xp9pF<sNE!@4$XWjzp`a2$60IRDp1YB_`O$%GT%qzX%X$9vFt(=lx!ziqmXqx0Qd&4hEH&1Am+Hr|D2ZZ?a8h4DY9ii8S;X_TgZ?&1?V4=8WU;`QTH_aUjiO^Be>FeD&8{mtHXgNVwyJd-gG3G3SXY;9et4~hWoUog7h3@p9YBITMz`a3hvFFYI)z(;YXONzc>M>eW^p-Nmp`O?@Y?MP;@Y;b^9w&{rCN-`Ixx&5l_-=Bc>HJCjLGFw&5V-K#uZodRz=J{c0q&w2ONaV;Y2B)DP(5)+kUuL367n^&Kg8T-2?HnEi|_ILNrXIH}sdLb%zM|{WHgHVLR@_A0QO~Nk`xfe>hWCNe)474B{G3&*YKvcs#tfgb6J^DZcn1QZvZ20|^Fvdz+a_f+qZ$omM3RN<r9qN+7LKm`RA%-bNdwl!KHHpwp}jp1C5elNJVe+3ei;TT>-t6BEE{R#L&B@5C`FSyc*N=K+lqP22sIeBniW<o$VX>4$yt+R4u&CjUD@sWiNPckfrj9sHq!^F}|yfYa0vm;dt&G57$f;F9`{h6*lEVe7jZNV;uhou`Lvs`Kej<WzjG_{O@^^A{qdJlq7rGw6P@qM30x3(CS+e6FXGOpd*Wdqvt58zMKT)<>3N0AOM>o<#0J_Vqb*A=i!3F+sv%$>@(6f|gPnK_bp4hUGW2{-v`K1n^9ukgxvR+<j0}QszV+DPI$4nn9GI^%1{tTCAV5<sKsm8HnaJV$EWZxoajh$ih7BtZTJ&E+74)Dw{KDqo=|&UJ<7A<@51Ar(w#S=c5M<3)a2Nz<O@{NuqsP|2Tk5M1pMP4xy$<XQO6`c)s@k!X>!g;z({!mB!RP_V>E>wMQNY)4yx#-7-?5A#G%mf{`u7PRX}mpi8^oC*>d5B*Q7qOf;)82bDkJ;T>=>s^M0fyADmTWUZe-b(|1lluY1I8B4rm8cbt}m!kJIpton11C0h+PtvNqybbv2#%7g?xzj(lm0xt=JKHnw=D`wg;(@qWsvi5)Mh@sUZPo_ertv9XQ$U(<ygjqC%G`O_FtH}ZmcyvnENkfFYxqMJF4MS_u*Er#7M2PbZH{<=_dT*DG3X|1P)WB8?%DcyMjJ1ksgRANTf;<ydOWnjm<<p#8ypA|0^|-?LqXphO1aS>#aj~UM74WZL>ONhu)x3rEwoX?1m=+Ssj-|m+W8HHHu$P|*ze=CYR%)YvPWk-ok#dH6XrBZ;YgPuZ5XOb7&M4V!3J;v4k=V-oefWa0%7i!A-FQy>3VVl=7HrmKq|OXa5jW$Zfg4;$%9L~@c<Hj31(seB4gXXw#1Eo)?7&g<o3dRP!^ls0+Xv}G)$l9>Yg_EiVGX~@K4*AA`R-|V6bUyzPvVq(*n`sc1n@NcI`zIn5#b^nS7K<KuZAr5m-#Bc&s2iSBlgo&arWU`g)*!g%Vhv3-)j*`Pc4@5%QURy%Kj7HHShJJ@z0J?jKFN5!Ia^^&)aDah~B-sMk?9P;;V|XqS8hTD<#4kYxLQG8e!w4%a5AoVKdeH0ID7cHS3jJ$d&<G)a9heJ-|fcj&|KUVxd<<Bgh33W&R^B|_$cc754L{xXddUQ53EY7jN<Mrob1FB8(baGa_vE*-@Hn*(%XRSUav&}4e6(eJ+v5MJj^A=8C{I0B^Ryve<Op&=Vic?~fgKtH;UxB1ZeXaq3C_hOAAwqkfbP1dPd2x56j&m6doch6z0q~3?XyWXJCE6;yWxJ(y?OV(1FQZq!SFs|iXP0SdR&?Phxuc}*?6%n(l`|MT>WN9V#ptef#z(n6h>=6rF#ZG2(IADlF`IYRLZ7p078GJbgRoY^x)>BDE(jA2-y-!t)3rsJlr$x)+mp~1w8VJqMdS=%JCmJFW_-=uez>UAx@(_=lqux)R6&1tBG@%4bINOqN#KJ|u3L0E!T#FiGd3TJa=%!G$)>RxUjLr*4S#ia`t6Wr=|1E?S>^gM`4ca~@5{!KH*gIq%Eo-oI+GLDi&4<aVIWmvZhXk(fxoDD5MmT(Lc*p{iVuM5ExxW{lr3=|_z!ws~kZDHa;$oCx3HyF4A%0bO^<qw>qiIpuY#IAMhDqU78V6RhToigf&Ft1|8Z%0&d5IW2A2w<>d0eN&NdWeAqQO+L`KV(2>H^_$*^=*=k^(lXY9O;ZOVp0_#nOL2J#>{e4THH(@S}l;|8-^t%lzbC>%1WHVcM5X?Q-0!o=58>??IcW`P9__jUh<;A8ZO8NJW#`%#`6!sJ+Q_Gy0yWUB)$21H5~Hw8s0kO_zJ<-Smb*kU%mzYc^)TD)TilW+sC$#I?F3h3XcnsK^?fii3NK%9eSpU!_%(RrcDhGQ>n!@<}EGn4%d&P8U@eG6P&SKz0hpUhv^4899TF#JaMCnxv52Jj-s$=_k+oYYHP|(UOJwS8G=6YMEYyKfYX1sC|zcd)_`dzN-kHb2iryK0#YEFFS?UGDZpMdvpZMP<b_r6bjom_Sl;B*Y6s@{1?vt?R)|C^$>%x9VNvR>l3UJmm2$s$NIjsG0H@t-cXTxTHkP=4#OOx0SdJ+RpjYOZpJ%FKw<@>k1O}hDWRC<l-;E_-eVi8&HeBNi?^R1vpIJfIsIH7DOJd!u%%@X|9)=g>1CTOyHApv+iuPmWlyDG&>Y}_8pA<;Ae31{bkaW5fh!Z52|!B^7Fzy9(i-R`A7(u<0C^^SUpA+u&i*dq4X;rOV8H(C3LCzhCL%&9lE<;Aawov#n@wD&p-(X~mMT7T!CnHeN4NLAbcR~HPx3GQ_UrcWUq;m8eF-%c?HvvZRsTDv;wW>FURb=J)7SnJhX(0LdP4>NxYszzJR0iZI2g`<Z%3}#HBd!<$kOXuzp{c?m95$Z5n*+@)5Y{P!K9b4le7Z*#UtBJ`wnx&)Xr7rkc3Er__RSdIcc_tI{fnYm@~3;uN_>&M`T&{!slX))ov#i1vVvw)2+%?vm$o`#YxO#IoWV~5cNwRj9;p+_q`Ul&O3V7>`|HH9dtqO0xw(>3n$x^PqlVkgd)Q5FOaj!p@`=4_d1?;-|vcEJCv{o@z9*&9UqROD->e?0`y89=sblpii>*LXL{n*)dj<pXmsN-gjD1WH{|ft@O|wgzwv3QW=;WgL~{Wv#u<PE)s{u3eo7c+c@S|0i9J~KvSYSdy70^es>ksWSc(DQeAwY%cz%un5wNT8H-IWUO0<6UE<yMOuMU_4L4}$8JPspC2+;v-sc;so2Hc9D4P3VL+kWZijA(Vx3EonVBz`eqOTWe7{3zbWcKGDzHZ|>M`hU4n3M|q{XC%1rSkS%{-cZ3BZ{NTICqKN3J%VtwT>OJJo6x#tX!m1*FA8Phg)x&!>O9JFJRWh<4ohP@tN@QF{H8u^<v?gzHsXG2VLkbz%aWu8aHTEODAEv4ej#y8G$pp&#Ktnr+pFNCpZ7H>VS^QEI1xW<n$dQpUhj&R#cv7WwoGzH5T-StKejeVAx!qQ#Da;v?+s!PJe*HBF)6hOE3<8F&L}xGL^(TrRdVHLANMK0NQrHP-vDFF+2$lNr)>{IYA3*z8voy^&T62BHQ!MId8VZN^Mrs&JSCJd3QDPodwdAEq<Lu5#~Q|mC)~@_VDO*<eK;o$Iqj=FeAICyqfR^Grvh(K(`#9P+aOJtcLGs7Cg=z;Zvfs6R>tG%Z<O#WP@YAXfr;_N8}XkHUEBdH7Wj1m6GtD*@UEh=^2wKexX6{7dJaMzD{e?ETs+whcXaA71E>+1aWbnXJ|x^%Zf6Rm9W$0uB=N?tha%BFiDlm(kcDQ=7=9RkRu%1`x!BX%Af-A5#VX|01*k6Ahx0_0gf|Joc)wc#tYc%<(L9Nz^yJYfbK(t&0*>l(@X_mVA*X<&1Q|tGG&s84aXx@Kp1iWW1dW9FBXXggq#YyO7lvNvZ6qa?kYaB|<Ype-LWEonl#~gQ1>J2nq-%oIdL2YM#)uH|HBE0V)oxil<dV{^kQ38TeAwijJf&n6vz^V_JX6%@Q_tqTo>-7B-+SHHMpy7W`u@WB{?)1+-H17Zp7@m|Sl20r3T0L{Ch9*QsUq*h4`ZKwRM;gA3TXp>S+;Y2C8w`s3K<;fN`aeH%=>VmV9n<0wQ!J3wSp-d*!EE$2PpQw*%Au|;*uJ#98;mpWbX<h412(A7ypV<XQhvQh9ZW~{;T>>$9-JVv6QJf;~jhmI$s;Grp8c@eF_kT31Z08u0B1HGL$jmv>PhEXAgbRC1%<&4^;dPJB()b_lPvEHOaLMLdz|mN9u)m9F>?<lBDibc5JI0bVw9tiM@yn>+n?Ea!tWKf)(!|AjQ%!*#fbIk98Bjw?O}H<FP~#F>5pP6w;sZXkxtSV-izK-$}|WS4W#hS#I;(0t%3__$#2vaAH!X@Hs}bb<o!AFSl-s(r4Ww?Y%*_JN&56Y+Ctoq4vAtwevK>h%0>xJgrtK2H1m{g5?J`55>rhGr8QW$z3oifS1*R32ckvrotcQW1=eMT>JHB+)bX_BJJtZk-==roW!?&*kPh7IFD`HnDVE1o_KS8eErd11UCI2j~|bePo?}^lArEGuSfYlVj4iM-DfW3;yq#|XP_`VInuJc^_d6-H&MQZ`2*YWGd@<ZEU!AE>$yR1+~SR4PLX6(s5@w1sQ-fjsf3utVcKNx!;Tare|ZyHmc+D)Eak?k>S5UWmHzh=w-CA&4lJ3Q(tPdoYU|A^Fb<X_wPM75_kIzGA;&`eiTE=s)MOS4fQl(&DDoJJ^I(DvbUs-AO19HdDshf286vVUbvNWpQup46(;r4TEwKMp!6^w~>t`xbj^%zyI7X56>nO=M6Rr=~8IbE-_h`uZ{KC(E4<6EDVWIWMg#s-^BKv01Q_n9MVFN>7yZ-{JP1T*_h`iY5C0h+LmY6H+=$RFHkuN6VnV9gX86fD&fnLo=T=<xG1Iy=0oQ(6ni%-c6njm#1I2YqzvU4p$EDZjS11gHP2nSL?!KaPemETWW!kp@>-<}u+gE1=O97_6WHSK~~!OiYV(z{Vm^B_c@q3f7Ij<<f5N$I}1pr>%G3uz4Jp?}U{xRW<KA{EQ?kOt;EARQ}3V$H#Y5rjy5Gm{B?9{_)|?>{CJ^G<a1B;t<C1jn_T_v?(2eA?-LQ!xAg2Ff;A8PRqch#!9&Hu0YuwPuFe)*;%7sGsan>qIrCir2Ud3;0<@iHC6ylmYk=Y-)E8TE}c<-iTo^<)(xWp++uqLDp~#6@tlcw72pa`?ex1?>Mp6Fcvuigl!gsAk>!#j14nFznLW&om(Y%p{Q~bg~HR^+Yr|$U`mOml{y9SPx!CV05Qmikdm(5&2MT8Fl2fwAqC|}n%)wvEjzIhA&DL*BX}}4@IZT<TJ_Ci?ycbC)QSjLri!&|@>e#R7y|Gsn0R_<POP;hkqVO>A&$5*G~Ngjo>lPXns$=<qVfC(&ZmNwH;sVsYk<U4bWdx@ec1*f9TBnVb|V|C+e#!(SmaR~g?Je(sM7>lQa|N$08769#l~M&&>0~~`NG9a2SYBJNRvKRZwSjYUDs=bh;{S?>9%=zkRYGALi|%J%&zz}$8Ca{EIH%z!z;f~t7LAOR4$-NQPQ%KxLkX(DyVxhP<~wH-nR4DC^WXbnoU~Z^54n)f{s_kul!p&p~R(=fm(!KjqD+4{!p-uaS;xi7@USiQxXP8Z*6esh-nJb@O7htQ{);af%&Bcqd{=f5=Kb!KBlt1O|tagrDi0-_~<MBN+nRs_LAVpZdfXm(o((j-a)3*NCBP{#me??YVjiEu*6mQ-mig}lQXy1-w^2dy*>)O!IDA|{J0vRf5{{w#GOYdF3@YH_DSR#6Y<|Ng}{3$5PRK;=7)^tW@;pw34pyyG<nLWi5!l!{d*wVIC+F~q8RUrvC7s-z|D?HJ}$V61bU>+Iv!K4hqNfb;f~A7JuAwF>cv_8m_;4YBP@bcj5sDsX%$|-C>|_Vv>)S|;<rdnPA=6ZNZbPXC{ThKhrC)(%muHva#i7gmEqXR{XwoQLv>+$zoP?YCU4<Q2b<X5tTzJO>5RAow`XF|3q?O&O2(F>T-#9^To03ZB~%R2Cm4A?L+XEdL0nEi8WBQ#CjAd`l_{gFwuT}XH)JF9nE{aOKzTp6H+%sn2(=9cJ-|CV*!Fx~wstrdJTyg4q?<&b2qLn*iBcwW(nT?BG4XOM20_H+Z!YsUU2_}XHJsux;rcz4TtNs5xPJ`GlYIvYp^1{m^4j0up<`acU>BMQg0vls?-lI(*+5*S;t$o|^lLmLrQZw=h~?<C-djOdp;HJ$>;ZQonxjd`-DUCJiR9URaKQ!m;OG{DkP+3vKZ3CkeSEN*$%Kzwu{WCCKlBBT3c%-utj~+(m9A5dPCnifFt&hUZ638%DqdLG+o!ej0E<jS!6^E5e<Fi0`hw_x3enQnX+43VCtQ8NAG9bOf)2Lfg7gfSuiXZEr$+8go@g0TrzB#R$mKr9_`Pm~y)K8Y%kd($wXB0K)7ptbe%;{0Quu<wFb?}crjFrPI-X;Td(H|q6=kkKBgV@pyO5qT^;YnL#@uUDxTvz>Xh?Fys`vPj?)bST_0)KsyQwZtPqK-tVf!QCi;=+lFWUkqC+~(acP7~xTp$fJopW`P%RM(O2fdTtzP4X2xYC7mlnnt$>;(}qw@UuxYAXEbraJ&T9n@~ifSk504VesV?vJtYvX<S+N=F)$b&kZ{LRN`}n;J6TT$HL&PCzga#4iOTqZ1YXTwBA23qOOR2pdo@tBf#QAwhordZE?fw?&k1MqsW$7nS<bvk<4lpI*)pHqQlFr&`oVx`VLskG${qd!~TI(ad7^X4PXgG!7PBH=Qpg9ngT^DOz!c`pm6*w6AVp-aT3o;H{;{{GAXZy&R6oUA6l#D{PN$X=THc`cZd}wGos}<WNIJo(?*oP16|rdvk<AQkw-T415WOu8vpe=$~8+Ux2>o;(wOK+jJ3El4*sG(zVa8Ce~D|#M$wirH#S%@NnVMRxEbds+sZ8$~cFoSpU>k5M3o$9?QTOWVjtqWC&yov~)7SA^qW;Th&e@S65|(M&5|B?I2lROXc9eI)0y46#U_K9=|atJq=d#w5q`Ws^!sQyxL34s5W?3Dh9qUxTb(ebL`3}=``h;w7TUJpn|smk$!o;_>q@&BdfB{XSs3#_N#Rn#(JgOp3zSHLWf;}&R<MaGe_!v9U0I?MAd1s6qSUKkN)kH2VhzgMYEIo4677+5TS}S2U{14N?m6WyuIQd_09EDk2TQR1M0l3kZL()ZF!=#MEb$yY-<j>^hUq#KpVVkWr*bh^{PZPJ>;#l>_omdKDj|Djky*Uo(-nJtaCSTC{}^0$T9V9J*t6x#@sp=j&*?bqDTuA^5=U<7uG$J#ij3MyPEAR0+PQty2;eFG60A5)>Mz#{%8SB<m`jbc18Hu_0Z|4vVxRbZQ}Jh915_HC|x{S{~z8uY8xb1w7$~NQPR*Ip4GNAdi*n^EU5wHdBNGIkx#%uOz1yTkscMhfg2JFR|s}6ogCB9Tj42bm@!%_Y+2_)@qq5$*^U7(a}E^Ylh#Lr6H9}D!bQz!0DTHvME4<{7vT7jhDrLJ=mCuVA4ja~hwZqo{i;+VnpAKp9+tb8<?i3n82V%BXT^m1w91*sT|rb&58n+e3mBjXt+=6~VwV+OTDqQE^JIxY&?knSVMY!tF&IVLHP2Ve*TMW94BDDZsf@9<fKm*p>&Kw%WoU2;tq@(jilxtBGXL~GZWq74<%ia_!}JUeVDM&edt}T0&Tn@i4G5>Hktv#2lbNo#5eQ9#6w4uctf39bQYLGzvX&ax(56|d7N}dK)+E0II((MRDX0hD`?oTuQxB<)`Z7yX50<s`<V!tF9;Hv&<G^)%%<XNf60xN+)Ye`dhy?UOJ*lN~F^VE1ghN>!59wj^-ulQ`R@f8~#8dk4;Y_Bx!@h|g9}gVQ1W+m0S0#&mkf$~z_Ivet)TX>&X-%QfDm4c(0v;ta9Nw?4`A_*FW@SbAnTcK&miyhG`ft%N7M6Fc;DRK`Lab!IO>w7H7NGNt%euHgE`4i_c=s>AIQP^#59lSM`=N(B8mDwF6l0kl9^QXdx3p2!7e{&l3j8Nb7SJQGw2}liaMdQ1wD=dFaOLPDG3kj64UjKhfl+Km_+zT`y6!)$Wb*qlWgDXBCKJ64;2H`;1Syo(o<AtTGJt<i9Tg%dG8iri0PcNZj2Hc@nc}1%F8_%}o#x;6pa8UC=VZRAG+${21=Jy^i^r!4>(d=Po|zLi<e~Hba&ySZLRPIaEZV7yRmkU3sh@x?cOA1GNwqy_0ENk?<>@_W`BZSt@LBufF4t%HO6-g}AKXQkl_7!`d149{h}Cg5M9dgiLu}$^UX>E`W}=R%dOm7Dh>+X|J7$+v!P{Mhyv~!*`C3e&&2r3%-<v~_bXwz3Cq~4k+X_6TQ!D4(uhU~MrL<u-qM8JIT}5|v(REdX73JewY-Xi}HtP7Sbr(+j#7oh1iex9_n!<(<Rh7e>*R9wUSc=&KJ%6b|0G5_LYW`i^b(iG@U33s@0{3AjIl75b?s*MoL{=}M2?Rv&vXcP$Bf7v*1oOPFR@|D|<HusJRe4{Fv@5IOgk&{}TplG1;VMEoR=2Pk^~;VtmLS+9fyHX9wujaU(~Kean4PJ;G}C|~oS4euiTG?l{6<fzfOQZR8E-4^d{u`VCmEF^KZcm_eutlZ*c@-D90z}bc7$;v6|d~f^66qe+0LT{BRy>$X`wEw2AMejF+rl;KHJE8Me9fIoG>1m#0Hyf6_a*Lq$&CIxB7~ROc+cR@Ii<GiaP8SJ6l>+siK3mLikw~t<c<7=@@`UiHirBD9@4CV5nE^EyX;=0F1QgFm142t8h2pRbQ)$G8-~jBSqvE%Z`UKYjtbd5Ju1vaf2ivHM(AoBVeOFq@%9|1=uX^sLCdNpMkDs;=Wt@OtLv<4x1i{$N`-h@G)I-7_fdlUx)R-%DpPrRS1Js8zsV`=bos7PI+<BAURx?bsfry{+h4<9o9LXN%JIOn?|hEBf&h}kF@1^yD9o!G4dS{#2B<K?ZsG=Z{DzY0ki{XB3`y^5}LsZ$bbMDt2{?T9@!1KklSc#G&L~RQ?p5e-E@+CxOZcl^<5koEBsc7H2CxI4v=xZ4qiAuAU{y(ph;9kznd3UxHBV62OK07G)$=NE$oUX6>_9A5U`1;rA^X75nkr%ZDuj*sRkQ~B>+<5nt%*jL%SreVY5f<x9oyZvFik_&O&FQmQW18UdFBSX$`JsMac>*xZix4S+c^VFa!6V|BAQe%qyjj#?4E{nBYB$K625ie@R1!m}E2wglS_sH>IFUXkg1V>gFg#zmdJ*IE?Y7B{V1LTgnQ-e>aSnsbKOJxYAS`e-}It$0FXqOzeU%l$HYcNh8&c-KbP^n=iy<^4bt#$v4`x^hE;UD8Gs<Q`*3u!uq(+%(($kv9J$!-$pEPT8IiC;igc}iB(zy`L-`gFb-vWh94(rEIwll-#xuTHmw?f!;X`xO-nT5r2#$|A#aZiO{r;aPzl?B9(6*tyRu!vQej`=!ypE_detb-TcCZ_+4b`(0?hzW!ANMN|COX_ixg-Gal{syIlxE)ZnteP$}u(=MG_@0;{d~7T~J)lrTnq=bt<>1*qSdr!+tf_BwP)w)<0EhttrsUZ+>QG2lS_Y<F&<AH_P!DyVw71*(VEJ?z_b?n-b)R-U)QLAU~2-wL|#(P#lYQ;5JK-v2d{xt=)bJXOpjUjrb(04v8{eYdkh$DVP{-i+aaUp-<oAFRyijuBv<Y{VoL9v;yxX6ZMAO97Q>%u(Axe8cbECo<p=m*$z=@#_(&tC2o$-rV$l?n+AGXk~ZN$fNjMqohcrgnIpZMK6iJG_=Xp+;6(zvL{t<W4#UB$0OEZqM&y-HN>~|)Sj0JRT%sYu&vhi>@KWNcI|Uq?=*EpsuJ6zgEb4bOYQ%npTicydUyChv%#nx%bqIy-{y1&C4O<CP$4<H7bg(a#A3Wnvj7mAof-Ii_lBaI)*FW~s-<%AG44m5q{|yQ<DDTci>Fyx@1k9C<ymX<JP?Hpqpy|NPY@)qCKABe$MTI)fUwvGiEG;K)tR$71LXAm7dGKwaU%y+jh#UhKCKt2Z7@`#NWC|hdf8@t;lw0g_xarjc@Aq4o7>hu{lnw1t=SLowPdWIk{UCvF_zw^G-RIC?l&E13jGun3N^ece(LqNHNd76cG4~eiX=5cI9J+H~gvujdY-k2ve9?eX@EhoNfDeE;BH;kzP}t8xoQ_ldmn?h%$-CsjR16`|wrAA9pgSDV_vH?I$IY#0N?p#B;BK{bY+35<hMeSW39><r*+3D1@pJK3T_Gncl}JqzQykS_Q4+6STXV?|oQXx61rK1sUW$0dG5YsGE$x-vDV=2(BSsn%`4bh#&VPAvNW-spxpD=-w1GWSI^acc?aIMngvFgr{2l^H3h-B$pYlEB;fRttZXcH0yhzuV<Sdoq)Ex|A{FDP0tQoaWBHA6yu@+298&w8|Lp|wqPEZR0AoJ0z;_=wX*XllMu4P!{cFRk*D?~RdnCC#=kfcZ6N#M+AARt}GjqIaq^zucbKZ2dVoHP<I%d6W9VY|Irby}740vl2LgE_BZLA+SfOv0+|bK>`;!i#%X;_%1Quq6em0|t_z^<U@daItosq_ufrv!z|Ui;Qtc;sl01Ejz(yd39u3J*KLzeL6?1G1?zdYYTk>z}POhyM-6@!&`Qj;qmEr(%|8kRC%|r3{{G}SbT2-V5HOVt=SYhf1f2cv4K~(YF{@oXp;&=Kt}KVMVQxRodI!^B`eZ+975vcW|C8Z`jf7uK<0vpcoq0kEPC}5U0~2Dd;6I(R@H=HV{qg@nWkGZ^kZ;2%0RBo7Jul=g(KKvfDnO&W+5a-RpoB7k)~rxF9eoxMopSXa<Tf4)JBQe$zg>|BZ378N=yo>*$qB(B%GVWV#nKkG8sMNZ{Afstl3&gf32MK^4?_u3Ubvq$ALCOcCqb8Up^Z;O6@KSyZBMSK9R7M$9s^-8vcN4cZNPnhSz~bj2b06A`uF-{_LOxmlV)P7z-2+9nS)e5)6kJ*+4<ZC(&WT*bOg$%@5T+d(jqPkE`Gi%1rfP6=qf^;07<TYcLnzidlCv`~j94aGyE_eV)~tBDDbVmb)dFsDpPCkzfkAFjTya)!Km!!w9V7ms%z*VnOCN0we(9lnfXoPhEauLA%gs$hYJIrI~5p0-tYkop|d3AhyOxnO6RQWo+UX<^Nk{WnM4Nf}c2c*nG1511ZC8NyU3Gu~>d_GVg}}Ji?6d|F~20wugbeNvz|~Q#&putm{m(n;y)Z!}2xk28kCW7;GIYZP{(?7MzYOXI#810D~W8n<bK{tNlwS*qR7O5w#3SzSvop0*((xBdH-Pg~*DMN(JZ^*FZV41&7Q<hb5sb>B3%cBSPgq<b9JUP|k)eW*9M;xR>w=uz|8XOhG638ra%4i+u%z%~SxZ0<7P7uSsJAChV^43n(@OqDLh-(qJd_%a34@237#GID?8-6Q%Yfik~b-CbtO83L4T!Ks~@}9CM<-tTH7|oB~$05fxkZtS#k+z#u(-fWfvMjpJw7KhAigNzM!Xb2Y~#<q?Ibi|rNNc-4Zfc8k>L@FVQBk;cpycYx9u+8mpqo_TwEh?23VMW+ccAsnDyS1R6ik$60XK+8P8HdYo%i!sN_1MkjVr5bR{yMARNYV7)qEc4QPef}|JcA5Sz#5@6-qV*`smD7a}hzEd`KDN75<M4gckX5wN+TNRsr8h`lwt~-uFxhC_27y$yZn@I+el34R)g%=))Zh0joTNh|DI2>F&iC>+)^PdvcF=l$-M=hy!Qn>)O9|c$eMa6?37#RvxO!Y5#G*)(dNW0`D3hn}QRMu=nXYSPzQ)0|`7K!aJ-S0X{^#&P)!0FF?nHFj;q|3Esw^Xc+$c`*LZI&fzC9pff+&wlmzG(`^mviLhhQ9-ji=Q~nN{9!f+)ien${7Zr}fjQpoI3t2;W3pIAdwSI}PqcvwT0HNglS~vl{%4j52=3IkbycEZp^|CfmX&+JrbkNl;+Nj*~z)JTOQwa+d4p1*x#Exp9y0{l*9mEz}pfZX<*wZ>jwu`dUJz&U`@X!D>NS4B{q!tSY-r@V=%(;I}O!wh#Jca{!>UT6_6wmWpO#v(6+oDiX5vf=JoO<%79Mer9fO%RsadsF&Op?mDqn>YCp*mJ>+C3S_!YeLLBYsB|PIW)bqdi%GkvkX~{62z_qUi1JJ2DnQGWB=(_4+MpDqlen)V(5)#LvApYRt7I4b#JQKk77HNR=)?qojTH(KxMWh$dOS7RTAU@QcQGi!BirJxgMbWF@{UmKn4jC8>kERbh#ZN7@-#G*IwI26;ms@ot`iQJLO3b;j$5VSGWwYJsNtcd|8qcF3!(#G!nmfayB)L`jo-PGw+qdY>xMQBWPYTPp`w$CG7|-yIqlhkrFl@3fuLvI3LH=m&HGltEi2rs%n^v!?))5QRn|^;EU0$-qqC>}f7Fz%mqy7>AA?<vVJ1zBN1WO9x+Y9T|FhUO86`CS`9?DVxUw)5<_UPJhQ|$VWW3kuf9J6PEi^QGzVb(Ar`HfIaoRT3_4%P1g<2JB%)aU}+eBp;OK(}~S@S#hLqdoLG)^}pp>IADr@a_i-$Ax7rvq1x+dH;{6Y|DZU|?^<7)7ANRZ_?5V;|XqB6&(o7N;35_fZ@uUr^6Qq1xFuvgt@t#v6B`%fSIfq%x_zbu$SX4^B_40ZsRc21>+6Hk1<i+<7u)GsE|uo<<0X@xv={{kQ>_Jmv}3LB+0_zy_;pc=R3$RvApOO$fw}MbOW$;a$j<D!x7%&38T$*sS&9-VZvBU`7_lU9V}i(MyK3skjfDVW3yBDE>oq7Ije~c1Fo|wuaK#<eI%n=r#b9`3q1>p%OX^I~|CUdn%40h5nR)x*^j=TZb6K(_4jyaJtSl4yP0G%!-UqkRFk9Yl3$pAWvm?J(0mrWk5m*+cXfkuqvg3qJin4XYgR6YsFq!lyB_d(a<tnK^KAbTS2->vfwuKI>b(KQ${_pMso^c7XI2uFpe2J_X0~?!M8ghXZ8pLudb6qcYYw)&;E^}yFQ~Ib{ZSmug}I70&~9OR>`9J7TeA_;Q<HOmh`2tO3ZX(#Nz&|6RF-PvT(#`Vg~{P%vY#$t!CpsV`I?CqAADD<{X4yAZFu4{-{oQr=VYO-fk*H4M(W<1w=l;l$XqE%<KTFHAKV2cq6P3_Kf?C;O;*WFz(f1XH?mDq|f1-fTCeN_<D=&$+>Nyp}}vkp7}-v`0$PUH$m2bjNt)g-^{$+%jszU6e<xfZya_;JXzTEYuu>P55~J5N@1fG1<^Z_UVM*EI&Mm?=x|^N+LiQ@@4xgZLsBN4(Mwf-94i^Fe|o?-XDi_sanO$H_64xX(sP&q<C9H6Ro`YoKRl4IXdc~&0F0M`(umDZ7P-NDMIf-TzqZBSc)?UV&MvmOEw=8-3Q$Jw&Ad<d9B_3(QOiX%U@sDjVa{?f)LoSUD`=S#hN4xuQyvXG1A&j0VC#aZB7#l0?}p>nl=H$JNjk>wQAB0L6c)B!zt~MAtztPa#QN-%zUjh`6K$TvsbB*%#@UXg2{sjseQMr@2+L&7=xUh!qzr%w2}4-NF*atXsmcy#jK+-dpHAHI58_l`ufOzA*?mux0;dptP}_Z2Gai_%D;g%$Qkj+^zmz}Gzw&u1Z&96}603B(EeU(V?F)mV*V(@Sa=J<v&rB3B2X@Ax%T`L(D$nq~-UgA1>WeVv6$GbHz}kf|j9O2Sts0=O^EIEIxMKyS%3S`|UXFKAB9lXpPt?t7OS#qPV+_iIiST#{_Rgh-f~gJ-Pjv=tlJCW;I(2;pZ*(0P&_n;3?lgmUd)-;BhXCho_`h!P$Dkd3mgM4DGH@(EMS^a3fQb&ZKpHSukV#5Q3<Td4Vs2(#Q63C8Nb=nk(bL3zNUfnWrfF|<yA0|mI*rFcmq$+e?vE0&@4`Aar0mySlW_t|*UCJZMsiC*05cYdK*CbXF0o9{Z4n4yfXw23TI@e++2d2bQ;e;!LU5pvEh3f;)}ChC_5WUPk+ALoY;zA@57+u;jFi;571p9wAFPM5B@w>^RjH{4B5;9BI@>?WkBFtf{*56)^!iAb;c>hB_U(ytuTRuHPQb~d$Eh-$4H*yoY)dJs1K=6U(%`>BERF1=v*tkaG2S`QfETcqm0{~IVHYSA!UQ6+RyO7?Htj_0>FGz`T(R(Asio5nl|bR$bJ4s$paNj`ddH?}TX9LKZjbh_=88<?#EOD>3e(wJJS?^z?XF^40O}IqBk*#S_8bhS!uyy+r6iGDZPq*{Um9?S{L#7Rb&SEy09G3+A;CQ-yTy^cmteyJrh~UStNbR_G52alwPq%-?!C9<=t^XvZ4uOQ$`<Q(j&^y}P(^={R8HA1>kd&crg-AmcR2>NV|`1vslb}wG-nCAd6y}_Oq>U*XOf|Lxe;>j%mY&K9^^C>e<YHo0A1cX3c?tay~05b^t#TF^T{p>lz-dYi!mG=zhWi>k^S3KhWUvjb?7y2q@@;bUh9AjS$%V44g7<ogO;5+=mC!j8uT4%BBOehG9!-(WYHNDI!qO#&mzeVciJS@?Z2pQ?<p~Dp}u(&lOeIuZds96>r}}`2Nnt654x^!7XC^w0D(l1#@To{DV@^vZ0yVwTT2^O!k$^z5N_^t<l>8rzOyyBt_934RP>A?*2;HNU$DWn;3Ois85M;qAEmwSAUiq*=Fol%05I>#r?zocn@`NcwU0ZMQhYxN!fY~doo(~ma$dE++3}#R({bh>E|V5pMgtfipvum=KP5qf{^i=)jl1w*NP^j-Ty(%@GD;OW3M}=_jM30A3I?rMdN97L>DQ7I*KS_#V*<VLt&2<Y{BAR?6#-Yo0MdK2PE&5lD|d0on-{j@38?PH$7GHvYF4a*PDrTZ-MD7@8ixFLLfLgD7w)`gDwd^MRbW`M2J15b#OOH<5;~Wn^6TAyz}JxWd(F-batYtzHxtvqbGU_pAN;*g5(`h31}@fXvxXV2(WyEY&Nv2dA-YxhG?~8yoyFhiKFf*5)=EUMoU05=b`IH0CfY-%$2j#}f2?v9cVrA;Ir&J2FR0)SHe?tBeb5N`uq)HK+8}IAjeSX~2WEVFlklba0PfVvM>StCYs`RsfNjB+5aTcJr^zYagJh31^v-_`%HU|yl)m;y56>Xk+lZ09)UW{gu0$t`R$j#h;hL5XciZ@(%wB<B#smWV8jPkSOaq))pagM`!4YPg3K-G)Y~Sat4U_FOGU#fY-hnBFtX^$g*)`F}J7#<@Lccz8#(>}wpT^dkFP}FHaCxL0z`f#pg*{aW*(g7ukY$717Chj;@eVow)YurtS@|leU^>csB#y6egbq#_rLFekNcgqns>6^{a$VuM(og{jyk$V=qfU`P(6Y$n9Xd1|E$*}hDelm*0L?RX&nwznirfa-UR^P$=5lg;-qTewIR@_&Gs%zjHuE5vj@lA{XaiP4cv!Wwdd;93PgTIYgj{SlIRFYLeXDbKr=lhO;C-{2x=%gk>_zCB>nj!$-{O5zOaysYNI^)j2l#d=#PU6QXi7G+VMHvsa4Ad^AvdaEqIem#o%xpZNq2fq*7DODl9u{&MSWiUoJf`<m>Tk&*Gl&pyIX3AFC_(&>WJYHPyn?RwwA8z$P~jR|2N)$C@A(&!;CTf`m7c!51dLu+BRW^jL-tR8gD?RTA;f8Ib~iC-P^JZVu(lSOG-Y%LcXas1g9}5WAw?Hn>IUBcgPGlF85xBh8;vCUCo5f#$8`?G{Gld<PZpq`#yxM(2_tQ52{f-Fe0!;A+(YWjdSV(0k_yG)znmYQ@U*gohX8}G|Rbu-|UM;Xpts@3D>>9iA6Sw%BvJPj)))>tSD%^DK4uC@9uhMxa|HHUzy-57?ez#pz8jB1)#fwYxI42B$O&r^8|J4&05->to)|~3=#)B8Ij?ss-L8a#_XuTzcLHIXOoucdR8&@zkf}iWsEq#ZV-}PV_wzmu39E)zxN;r;A;SpL|+Y%J>cBU<R`|Vfis+|<Em~qz}>Wk;v@FgRXT{lle|Fd`HkJVr3Vjuh`T^M(nG)#Ot2s|$)|g0nWVN}ovipkYa_NAqB1fZ3Z$;Gkkk%kg2HwxN)o|sn?p3W$cp5&)1O7=zoM*a1M(PTkXJS7N;9|&Q3gR;n9r`stj!BzUjU_tR{OxCT6~CGzhHhSTe1S^X>3hh!xpOi|K}%pMt3;NGaxDD{s*9WpEKB3`HxEnbMc#_oUyh3K(lsuAB#NA9JkDFm8nZ<zRxDLTDXTBSPY?lP2WMxqk9!IEq05~(o@Jychr$+i&4_%8E>3cd0bBK?-+K`(4%84Gk&;pvD(-5aJ%x*R`}YdqjbN9FyEtYf_BP1<5Xratv`MLR73nyuJg9e^8nZ&#|Mu?Seoyx=tfT1e478s;HHk75&cN~;i$(*eINA4C%R`tS}xtI>!#?&dS_AQSr(UTQ4V5Ezql3IlyEA{fRcknMpRQ+QApy(2HpTSwuaM_QG=ZT;)hbD7(7)JG~U#bRAhBnyFQ@A;bD#^<hig@EtoMw3gM_Y`4b$)smi%WB4fd*^UJ4V9u6$m#%}d2qM9}IxOw0M6}bsBDaMI`BHU5tO6Mc2pzqbyL`U*?Y2%@P6j(8cK_kjzD*_KX6tvute=X~yw$o$_Q>K5%z__TtQreDYAN4p`>E!ElBH4MWNGW!0<%TGBB84C6j?sM}s<4fx8&q3WWikiQH1&$X5WxPts&G*go59`76efwX9);1SZX3W7MsS;AtRxpN6G9&;U_#kshIvHh*xeA3LtCQuVvYI{dM|#;H;1X=w6<B$RMw!n6^Du3_Z!Mlfk@1Cx5Eew@x|kA%ZjCtnhS$aj34ugA08al(3{74@ly#5CSoJxdllN4P3-nI3h;mW!KPeZ$|w>GPd>P2qUw&K6y>o7<+&Mtc7v39FJ!bbO5~=d#^PH?H)}Dr{9CqR{gIy-pp#rnvMoGtjx4IDPr*hhTZ|lTI1q`PxoJ53h2W>$<Kr>jZ$Z2;i|=y0s$;5*WWSS%FLr7(S5->!)V?sEw1~ID-F9BO$xz9K+!^xzek6HW2Uxp{n;9|yhlH)m)nkFkSanM9(FN#sQzUD?NI>B`_1~@xEPG!;FNQ6O*_<G?bXjES{Jw>@j1GmfZjHv4p|+^A4>u;uuntjH&1RjUH6B=DIgC{`-8wOUdrS&_l0bFSr|OLiuQUlMiti!%kH$!#?&bW@Qa21>RR8Q2i~4f4y)4LxTCs%`Sm2=Cb7oD0PoS7w))v>CgwHO<kYMrIFsNa{67R$1NxjWg4$&r}VN1OEzZ1anHJRr!m`NT!@Qh!P(fDD^&6M$C@9Lx7Qj^>5DEeQ_d$}mD00Yd|+7sIZhzK`@)SWa~*la@0Y3-;Bpm7@6W?T*UpF7%4-86NqjXq$(-*XwN)PkZyzDi{$KoBwPUCGg~ym+T0H2NXQ9j4&;V?sbHcEsf?q@rcAEhh|-4sU(BAXH+(n7X=wS%J+@9BSBkSQGIC26%($P$cA-T)ibviE$$ksiRb^yxh5ZU$&~8H$bo49s3!O!WK={iX8nKXoo6GK7hT12MmM&*4<nxAd%bf5R8BUo^3wDh=|ZTYE6zqbm31d&^{1}+_ckFi9+uiT}S}x3QSG_P5@E>Jpd_J*V|3v(!3Gu_sC8C(%LG%K*lxaWMa3>QlUnb{~Eq^^D)TXR@}4;2k_WaRl6BF%w|(|&2h`X$-IbgQKF+KoX`VS!lFU^ld2PJ=MDo3C>jTeAX7o8Bvd9&A*j9g`TRbYEqQ$Bc8>p96JL|UW#=8DXbs`h`2Lt3M%MRoW139mQskX}vg~@FmZCPw_UHfi@Ez1V9Zfr($s$-pQ<x0Zjq`vm`X0nSp$i`&1)bqH(}`85Mgz=+WxV{4{LZnwSBls(t+hPQo`!`_nB$8h@=A)v=d)o9p!w5414G3(H}_gU<pDh{4o6+I7N&claSlKaUWU`~t@PCPdK?6CL~F6Ihm)E9@QI`+ql^>;d7s+fUE}+>NJL6NLPnO&tE#H4Jo=f~sHz6W##C^U5~<UtsC8MJHUovlxPz>^O4|XmkWqr^EG$Y@APY%^m~jFjkqKl183jp_N(W&3WC1PVyzf~=zYLzWbQWtRP-EH9z%9}tT4~}8_wV>XU-?Io@52uxu(Eni$^Yn6pKj_x74EIBJhjR35ZB)r?k%C2J%S~u`Z3<Q3W%HdBJY~FA;QhQqzbz)e+piu=Y$fV>jjT^AJP%^;N#CG%K8eZzh=ve0tGRDjLNDg!!)+*DPtpNKa!zzY837S{jAQhPhPlU&fqB-ewYi2nSd2*N^XflAx4c1cqkHrvm5GmVSv2EneZjGQ^bzEjA4pMu|`o5B;0`pf|YE2SN5CY0b{!-@%V%?3ErqUY6vQ`U|3%pe_I!-@<&lNQ*3<)atPV8fM~2qWI&vTEbRR=?U+y`Mj~7vm&7i4MMxOQjkaZ)naIt0F60eYGf$U?T<^#2Nifq>x?=-=h|&dU;gO-nYSBZXED~51`19PPWThrpnQ6=MqQ^3ZE}_yj!{E@dBJ&JvNR0d?aW_Py?uB5uaL<nz$ZaP+_GZ1!Fi?#(QH;_6P%AJj5mn<1L)Dt@l~lnRD1w0+SW&C(nm{LhwOpnZ=6Y4_BRW?~ceao7<z`8s-VulNHGS%l-2MyQT9d;1G>!vJUMvVFO_)V|js8Im^&G=WMi-?pM$)U9)ioPk(cGo-%SWBQhjC|OVyGC7@e1(F1eNl;dmhH?+S8?D86xe;b*L3pkfoe1SMAtie6<n8%P{{484gM>Kt^w{9YD1UA3CTGxwjf!*9L*R49h&U(mA!va}qvsFf3_bVZ?sv=(Z)1SFubXW;~O-Hmhi9=7mE5Q-$^^<YmA$kZFEt^OHfoL49^;uo6nQ)_(#_Nhk&bb$u~R7oVENH1(<U#Yox`m9OHJzvTUvr6nt&mEGH#I~t;eXu0nvcfOZOmRC@uABNbSs%!qIbc>_5A9~rxfwz4YI)WRUjY+79Ltcb=E)mFOuA_Wu{CvN}j}&_KkqGM)Suog`qtkOZy)c`~X|efeWi|pektILKPvz_d8{2IU`kaxA;zowDPb?s}?@va|D!6-e<uy*vx{ZTZ;nZuSMOo9MAuS~-f05YNk-(Cjbp#qgrIWrOcSS4ux_dK6iU>I+KX7H~)B(b+qoNZ?gPj40G6rwdTwe@AZI26E@>IDECpk!jPfN5~D_+ZtT>O~Ad@H;}CBo*x^LyAl>Uk>uPRRR#`4f%tUo(dCud{CRgDc`TxcNGrRl@**P)oJW*+cB99`G>}j~0hCx}_=l63i6&k)1Y`pb2guYWvHHXxn`QLxU3l5-ApDHqk)`=3N8cM_u`=z`$YUZ{RCUgrr8+=3oLX2M6#LeAjkNh7J6W>BJ2wZlduUwo{hndQMt*!e;67GMQuY#h+NkFS;EZlaY-W$qY;A0XGyLbpuDmdM2Shs^qMF%m2Z_`pC5EX9$L3mJ?8Xs7)Q95a9_vT*d`6z0#cr>60BgY*=3GdmjIj=NkO5$=4)&3aK(p^<>Z+hJm<KD-oj%!|I2b5~*qi9nt9&?YW&_W5jJvjZG9!Ep$Ei(vZSR&+0CRKp<L|?+ix8F?h>!x!C072t0F3bNWR@8aV&x<21ZtjVpV>ot|2EI8n*E!3;oc47a5Pay$lXyFUZ;wpTO1Nm|EB$Frv7(ZdOXVq|%+U$-k)MXY)m)#1*(23@_Jo(<8Ts!BoXLC^CowNC>uESl>)Ea*R=GR7$J`;yI;-#~qs)0(fz1x!OzOMWm%o3aa&EkgB!-*h-whkOaX!5~Wu3un6a1xF0Q?-~C2W*2?dtE*LmSSg4s4++!j(NgZP;TVV@9!(~YmbM@`t%p!?>vX_ATy<6yoYyXe^<wwO*nu@k=c=lJ<Bk^|NaJ1lsf`$>e9*bwwJUD5Z9_i>kgz3MiGCJvcHz)dt%AHMQ=5}&0-(TGB!Iv;LQ+|Bpkqi=3xi-{lGOy_MQgWd;PmuTH0qsHwUs%Wu?!6mRZ8g_+@o|y)$rUz-0)*-3-TtQaf_t!nMugBID|KK><Eja<Jm_3DIYRBupI0Sv2ivU9a<)LCb5BoUx)%*4_0;?UpJjQ!$z8Q@%gPyfK=r~mM#o5$g>A^_3G(p+15rnU3}aQ&vq9X5XZeM*Xh9y|B2^T8OiI`yX4JWhf(8rh8v!U3yuFt&<m@*4DHks-`yOyA<*|xyK^odQZvlrDX?wY*f86&>ztKzCp{or8ApL6<1TZyW8BG93q1(Zw08GlS`cVI5CLYNkT^!U2?tl!jERBv`<(qYKC`w_^Wals4B5{Pd6Di9Og<r?a_KPW@|U41mEb!O|DB4Y$D^=OVS*gw^U=>h%WD?k{=y5y&ZHT9o=+?ShCW;1Q%{9;^@x9tu+s`hm}}E5yuYOI(A^;Y%0p!MEK8b!^?0oa$MRXGQ8~*KgeY2snEvpev<E2k6$`SIYxG5$?MgYHo2jGSsMJX%G1sA$r!x)iurjo`%2$)uApFJonvZDgyF^=4#ohd*sVhiL&0SV6D4i6@j?72-o`O2|?$rjjA&JZNu^D=q8f<~U!YqGB|2F^%o{?Eb5}=Kf(O#5Po7!~}b+~SuFM<$31Z7zeowQAQjaYM3wg#j_QQLtT>*5s-=3?17_>lmN#j6=nBs@lbH(11Lx4dt$oaWrjiumfYLFvV99BvnF)3h_UobSK@FQ_?`7Rgu7Fx48BqM;J)I<`jRLFuh*x9x93O}RW&V?&2~Ut^|zeDW@N9g=mJMdyxb+ea0~@zM^TBc0-VHfHW-uws*E#+G@o5wSqo`><jAj>hppM{7+V5$_CnYfu@tb+A{10j6V3g8?I8Q@=U88XW;jk7-SVS0Sj5N%~WbFNNO}bC1A+O=BIah_^#+rB6Yex(LJ;wT{EPIHvnQQQ)%2Qhtg;D>n+QUYf-m!z8Zb>qxA6T!9?k;3G;934^Utd+K>L_mC2P9fYb{C4w>E%XEUn*kDoqd`qfnbHGnF-~bbr={sQ9=E@=jg%p*x{U!sV;IT>{mcGVo2~V666g-)5%DX$xZsimRu@T4aN3QlNBO?H21AYALbm86E;;)>V#C|{rj2)VdQFh>;UUQ3{@JR6uYtPPGG9G|%woaQLP3Xd=4wf`q4cxX06M2+jn$YElTzND7k9X|=hA-H8Sfvc+4M0E8C+Z~4`yV|7R@`Pg%Pc)ffX8<Sa&#c!u4PBcf!XyS`UXeD<@i8wc|Z?p$;QQ}z8HpOfe*{JyNOj(3`VdeN6nYh*ne3%pc%=DfwKAbhS!owJyrr*UJJ>}S~P`!IR9eD#X?>gcCJ~TKb~NoB#he^iE1ffy$3gShBCmrO-df~S=cv!w8xmB848W19a)<-dS(~wOx;Mnt4WWeLK6ZuM`nSS&lS2J1iOKcB%dPTK>j64jwENiKuKSA`WHQHGPPTZ$OK--3;QhD>zkhzILW`66J?2ok<k4y^!!5x!SU0&_S2aQ<z3UK4Hu6D2stSA?A-LDfB5#+6^IMMla(w+MGW$ds+8L>CAZryWb&{HiU`ki!@KVoM5;o9aZ~JuA3z~18Nh4fmzw=;W8c>LRO%8&ygihJC9(AiAi!BE;CE}LuU1a-o*JMmfr#o2zE=%D@UMlz#@<VfEsH}DJ+>=psw6<`>HZ8CzH4D>C!yh*wN7F-ZR-~`I>_H9d)-E>1xZI>efmRZj*gEyoebKeoU2<Zv6@&K87`anfpXIc4YZHj*QU8BV=9&9S~j8I3cTwR;o81i(z;NLPvHo7<C^2WP3kv<?VoZl#1VU<a6IcEj`WCe|NAAAeTRFHm&xNqL8q2D<5j5#zcDFk>7&$+B&l?yvUVs?#>Q$Xjx{4FeKcvSK-u>-U`+E_B!QwZyw2O&$~cB0zxF0uYOEwL|Dqdg)VqBQo!f?&&cB+z$5m7bSy3WGq7a51u`_~q!q*vxALj#FtJ1<xV4S?f!n%MLr13KR5hOeXmIa7Wc!8m=SK%wmLTtfl`^IG<FKMQ8^a2CbuN7PZHxZu#e_gZKp8-Gs1XxQC_6t?kv?4DyebGtLnNiepU*~%vfF=beh!Z0yp*bxtpnGdKaJUpwpl$J5#oq)EW)+)<afISne^#c4yEU_{o<*H|-(UV#@^jueA&^hd#={iL&Nv$uL9ARo5!T;<?N;Pqh4<EGAW=meM`(d6iLb$q9K(<_RretQn67^!9!-#6E!iT>PMhYOIO(8*aWdd&)Fu_ticYeqzz_P12AQB(GUrxTwgl5`@mHT*TPtcezTH=DBV3y-%k7x9q4JL_QT)zabl+oHUi1uQIWkg;Oj*2Zj@7{Bl{-lZoAYB_FXYfS2WHKBzHvXw?*FxDtZ)Bb<G=+$JTp;&y@^<jbyDekxo%P?A`VKTb+KM(FCDTOe^$5ri3v^0q6cY0?ZR-*67s3LN`a@m$vJ&%({-}?2s)*6?3gP<YD_Vt9fX((zqt(k3*vwFOtmlVt;ZtBrt8%%UXpfL4h!f{!dc)RM2Jx{lOUs)&FmWXn^g+QSpY|gZP4MJ$C8ov=LzN;?WMpW1*Ye4ilcbB8UCb*EJYZrSWYsA`zAnG!yzZvi6wA9+v2ft&q1Ao!}(?&H*_E&OHa$O;Nyz?xP;M9{phHOju2U&A5?#EPLk#dujk6gpX0?=820n?ACUMtA_w|xay46Mk;$T%*LD$Es643vT-&G~VK+Vzl^y;xJr!uSS_pkquKjvz+^v}F0q>f@4&@#sB*!|540WV?yHGH)=>rwFwuc~Jq0ZH5F6@Jn-ut>59OIviUSM;*H*s2#>wW8aL*Na+)3M$NGI!_+V=>-h9?+>25e@XBx^jYWA-!UdELg82d~xr#H3iM$K%YUR10BCeupR8#781N*z2Qt+UL7KG;uaq5<-REVG8%rMnO#7O1%|3peS8h&LFeIn_PUJ2`Gr%wB<iw@W#mY(_1kkX@ShTzs?t*tR@5t^j_W(Ra%?LsknW+Fb!;rW!AM%KG>qZ{nz*<kOYo359n8RGU<=pBB2;dNP&_Oh!MPBiy=-GX7n}F@j%B;w;7vTkaAfKun5C@m_jlqS-Uk_OTS_UDOqs~uxrsp~c4%0fq6rNFK>{KI4gw&AHpcFzt^GQs5mYd7zQnNjaZe(*j;GY<uLd{wto251J@u{-5fcC&i^X|7B;?sZA&-MRl~Zlz;-w|aI5V<$0D8M{upF!q<0SAc^um!vbQRngOynTKOH2zHC&p6XI8@7t-{PfZT{sWxzQu%>hY^-kQph-ru)8x<u)lP1c`0F%0)~f}3^;gT;WJz^yDS40G*Gaa3lA4$D^n~kJOEd;XmGN^3Yg`*i1A>CqwoR;hHIbgXiT+J=?uLDm*vO^ff+g(9|a6AK9J0gLdC|3;j&F_AR}^OOb}Cpi}NsobTJFF0%luryCD{*g2HxNuof8=*x(X-Q&jVYk-20kP;hnwZ{MoL#a0}aMMi_ez=Pcuw;amNb6vJDGEPUoORNOXQO0sW1B@A&TNaL^!*ClzJykxPa<rf_GLb$<)IKQ4!@MwMq(_$=RO|34`B2y!9vl+BcRWbsm?@w@CN`1}pC36GM0&W~&_bdQ2&a_vV*@(ivVd&*;VxkSeSCK~2-K#Bq#YWFw~!mFX<7%J9HR`WRKi3cyen@&{*e3}3>{z)>XbW}J&<%Gvbex7DN({S0gF*g4HdVzxcw<i`0`S%=2iQPJAsAyE;<AnRaDy=j(#!6l1({bqfqUnXmn#JmL|@NW0&BV0eP(Lj`p*v*-Q*%Bu64`Z#UK_^E%T&*Pz{-#|*tkBRT@#Y&W%Rq@$@<7HJl-k?S*T1lv4o;~Z_a?DIO?&w7S!AiHhxv-%uN>J5tZUNfS#DoXcOpIV<4e;1^ApsMsXwt}pE4{pptkf>(utfN;5^ed!GPqbCFT{~B%<U}&B!yQnzrK-o%2=zzgs>ZJL`s#^nBxHqT)kx)8M<SixJDqranbbX*Y*nxAWtr%NR84ksu5Q%`*&Yb=>AbixsT)6_1#PFCK-VYblyc&zR9#C|$#&wZYDc3{DQl6Xpj2lfTB)M?o@Jrz*18h66!euW{O)zO5A+$?dTw>wJey06N*jp>pF*dUXKt?>Jp>8nr;)ld$K`L9(MdS#voymAWG=d;jnq-CyD615Ts=`jgO|d>nc#tQQDxp~Suzn3(2DHS7%6d8&&o$=by{P@p-L-GrJfLNpaM#SQa(HeKyhp+E8@B2sSwIK@*9n(b^sv6v$1$k9Nh8YwkhZB5-FV^Hk{K{-YvXOOavHl(wKDj&zv@v>ZQ=1m*m;DEqx+tw#L$W8w(3%L~(=nw28<#j!;Ad2xPd;V4jjfe-kqA6_avgkD1GQS`j%ZoiFf|loKa>7ltcbzFTC|_MTB<@BZx=1`$4x!r7hV^@o9yyCF=>N*0?feTEyL5MNtiAV!9qbGf06mXJeT#<-ZD5<~HO3K=@!siFfDI8nms8DM___iHgS{T7*cK~vaVoVp4SW<V)paJ~f+BwAJ!x?r8phvA^$?VYnsH~zPnMm6{(kx=U<0S29}xeFBA0WMv2fXCxHA?DvcRWhiN6wGR3pipI+7+i`)NvZ<k!~y@M7oU~vh86eEC;y?Fa4gwWDJvqX%M$9ZId14m3SIT{)0n^W$Bzg0@j`7(4K-wS>#N$B+%MN$sC{&<w+17W)G=+pLxrk{h@SpGZ2!P9G=VOZ&7+tTd6(}ZCQJ08`Uq9f=YXoJq7mDPvr=2#s;X6GS<uSvhXGNB*h-)GVZ^$Rv+8>$)~?%9skA9rS}$#v>WQ|5@V!(uP&(037{1)c?UN~OKx+FSw4NvQ-@HYYd}vQ6^{ZWS|8iMT4KpF2kyCo<RC4~jDG3QiFE??ST*M!{bx|0z3xWC#+he`_FY8$-*-hm}^CX3_q7cw<91#E|uL1ksKBJ^7XUB;3ufM0>8@CaV@t=CrxUuBq$qHzJ&(6|2Wzn-sr}TMG`W{CXDRyLO2;++k+w`w}S|&^+pEYUPmU*6OpUT#z4ZAaCU@!0>5QxOGP9~$g(R-uEBEaZ?_uMt}R-$<Fm(b2@mfN-`FH<d14T&_|r<^+2vgFo?A1a`RKJ$7)Bt!ucl59hw%A)aJOVw0nRa8aQ$!udo(Lj03oe7CREC^Js%#up=bb6%yuwj|HyCOa*{%kD!dsU1mCMMbiJ5w|LZONp=XjHAqv-_4CV`i(KnAB?&8o_@RdtEygiDhOJsu?NOF9AY~2;oo@z~bi*u_HpTFqGXM0$H}CAlO<@mjC3tLr|)Aw0G!~!qiqG8;b}^CI6peDoppiH&$5;BYR}+iF|~@j=It%hz=EmOAUw)-Opw08!7)itajc(bcmM+M2Uzjw9_l;k2L*hy(}@32QDS;N0uy7^YB&GRv;@xRUP}IP2E59nVH}M82-*G><k%K?grizBjH{`=xDQaPonPYkw(apMh$iNj)F8Ci9}i`=L4AlWaXP|*-Z;L>X7}H1vm8XjI)%oT8~mnO}o3w<G=o6eCci;@A+RJHIiRO%Fr)%Ev`R6e{MGl5K2FRK<>T0`$NWxnTRr#QX!vXKZXCI)4zP_RffgTL-zp$H#mIoooBEhM8?SeT>dllOx<>NbY~d50*N@9*3kCc#Cwt(b|~ApxGYkPPU;_PRcT(sb%!9KC)Y$M#(&zssT8T&56PuFi9|{7cdL!B{q*0ECN68~|9gZjK@Z<A>ept1pQ$C6EwEz#NJ}r{ftm7Cnt7q^lk`MM^(yPR^iQ|tRPs;x9a^gQ-uScMJwDp<*L_KGeK&vpZBMpeRo}C)?8E!3<pux=H;-;#&Slm*#!x~B0IOH``eq~T62o4~Zt8qCOPR`pny<uAsDAI6w*jphsDwIKZ2$s;FaQt|4o4(1kxV2KV;n{Ve*_^(QVJ6Uiy~(@QxO#;4Kzd<QUC^E06>5M0OxwbyO8yUm}aahB^Fzup(nS#<<s8647xhZ5N1A^_R20uFGUe^I+E-08xOP&U8xch@^?ebjBwo};fSyfB9;tGfF^H3p%>2r+!|*T_%*J$Ewpcc#|MSBYE`J3n&P=J&n+`kwyX)BJrxLS!9u=a%^<RGb1A&uPa;}nGIue6AzoYsOPA^e1zInWgJmL+u3yiu;?iWa3HF~>J_SDb+;OY{n}JVjZei@{^5847T71hT%+2wu#Y(M{OTDE*l4^bS4}6n5a0Hsudi4q>SvzKw9!ZD%;4r*4(60k&w)YgC0@KrI1A;ni<)Mo)v5xj<>EOu6-r67%?$$t#z2#S`^g#yS@Car^)el^`A<Bc~M2EN)YDTN3AH@#iZqs?+Nsq_;4^CT$QCM+&VvX*74Th|EHT28SY6g}Ch*y^}o6XSehxM9W|7c#Df$T~hjU}?<3fR`%Jra7QOHEmC3XT<y)rtEjJnT<PaS`Mpg!E7tk`iYMACwREx(gVf3%MbIk09}jv4bcfZk3l7>hINeyZU88q#OchgVqz%wwD-{|4iV|V&_M)R}o-`yYP@VH+IT-2wQlJO}pEr8VxxIEdg2%p%VCVi82CW^gxy(&~Wk&7qBI5Dy&jt5%&J+`>x&&)G+Gz!M2&Ds<@Q_8+kov2alc2Y1iV`FnEPKxstVx*192KZ`Kf{Vt9var5B+aP-$N&I1<C~WHco)MFcOeah+E_U*RR?Kdp&I-Ygi0eI<c$bE_glPT$!NDK?7sd#9Z!u$sqTP$?ywh-2GRUf<YNMry?$XVOm8Ifh^x?Tj0PC$$IYTF7q!IhDG+S*XS+EV?kuL3)-9WG`;|2bqr$7U>EIJtwklG_akORPXa4pXNh!k4^!~d6zB__8H(r_yaOf-B3u&T~WAQ`!ch~&lb48H^gAI_9N7t{T$Z6QHdgjC<I@)t646e4ipSeq!Rw!F_jT#?_`V5m>)Yuh+-!h8OV4~_Nk7huZzpaUZRvr9#Yye3G1yfoB_=yt7h9y-44GQYeQG3sLIU3o9Oen)S6o7`pe@TlnnAy|Cd%y6bn%QRTU%wza!%<@pyT`<;qO8o6Uv9*#)fnoG8k>g{KIUr_qn*1DyRSnu)$}V47qVeMZQFLL(s(e~Tf)Z^mUjpAubhL4aiHgyX6GeC}EbXwxqD07ptRCcjAmfQP8T;1fIW=Rz)YwUDhj(ANv$@z>k#8+#4Q3w-^)n3jZIQx?<)el@g}MXm2o{FSVNGrb{qEV@OG{rs$g2{Q;^IPIR%Ao+Ffy*a9=z)AGISY9`@hFX($n84P=ztRgs_LCOpNRX+xpogCw49<C6Bw!Lkj%g`VT32Pbp>CQzO(frg_UldID&{K&x$f|k9nbA{*mKOcdwDTj#pvT4HHrE>A@XOP^~8#te)BZ}B^rn+QIM}e-dm_V;&Yp6GJEAD;z(~S6Cr$LHNK0M?n2Jxk`C-~AZYPM{y*-g-%)8+kn3(euA&l;jeADiwpm`+Pm@uYnQ}p2rtS?iwc5$9d5m1jY@*_E!SSTDMn|h4aD`ES?H$5Odk!gAMR#0?_vt#jIH(K`;Jj`-73OQ}S*n+j&sACsZ%u#)*X|s23u3kdl}&I({pWa`npdUJ3u(*0>+k^Z8Le2vJpT!V6Fy(U34O@`7VSG=Q8E3aPPrH!K6*$EFZIy2_PL45pce&TpAzzE^F^mS%`=#XT3LnB&E)||hjpp@rbks+1IqNy!7|8fH>_{6abFnG@boRYgNILMLxqCVOztXIpp;*H{I$WAsLAa~A+%@J0of5kCWB%uePZl|F}hza@s0WWomptECL)i`A|tqoY;HG2je8`8-)~xQ$a(~CkvS2vJ-%B~>Q+LhldmOpqN7<vGv4iDE<vk1*g}NSb|8aJwpTzER`Qy-79|SLp%V5;Eq5A+abuo<zHlELa}&32P4c6RWALqI$XtCO=R;qU_}BM)ansqxLclymD0}rP;3aBeTwG1){ENF7xf<>70pmQDkkyx?(;4RuGmXbZEn7vn)v>*Aw6>Xz^P-w0EX|odF>B`3I&d3h(v3@kUi#@GM|Gnv6?9?i*-f$U8X?lgN1Wqjz*E=jGm7Jjl_+oSjtAr8I8K#p%HT1GW~7X-sn%{X%u!H|x{h&x49PMFo?8QqA*sP-MG9cY$b#TG&H)(qbAM&;Yc8|8iI_t5b(J`JSBa25`8!0jQIvgSIKEoGD;&-aE3wwahu|SV4L%7f&>_I}^$-kc+8X+|K;Sj==JL{!2@bXn+?<wVZWU*@=oENqoy^R&KLffZP(9{bbe(e{F<lm(utYup6AK6n$n#eu^J_t^DxEbt(Rs<#5`7r&+dH?ap}QT}@NEEcs}_(949}Kt+xKM~pp!UF(WhY&?TYVi?odF#RFt&}=)2c3*%-D>J%7PT!sDM0`YK*H@8YbUBQ6MEtKHr#J1ni^M!8<+%iS%BkPwl(r`Jz)Y)xg|0KwRE{VfX^ZxSB~6w;-rC&p58s+u7#<wz2pgjh^JU{}uZXVfN&$$lNIHx!+OUx{|)jh4Tf(XF{86pUrbLb)cQXY>>sa7Oqk7^gLx|4w6zX3OaSv)%>9mj5`s@D(g8Son#@ewF-aX%_`GdLw>F{u!8J`D3Pm+6SD}5Uq%__qUHtwTEvwJ1b@w<+%LsdP!KZZ(fP)?s~8@iXirYDpR3BtA*`b_h9u_{Ane@9zFlSgFGR;I%m;rfwTJ)WF6tmm4RVzqX7kJ2SQ2Xz3Y|qz_7O9=J%egy;XzVJdI~=mPX0rQLG^e<{OvExmlg}jFn4NYMc<_ingQ=rI0qOrg8L%ymwq3Z_4E<*BQ=@>zU}^xIECrcny9i2I+vLlOc)W)gxtJ5w(0aBg_hOyt@#&&4guGc`1dy8Ndj@$a&Ep&;=skx2S9rMwc1oZa>bzcrK>@w|A1Hp^MszKqEE+SwF>jlr%A?4l+{bVOp!VFOEy8cQprCLLYdq#(-Wr;7I4KrR8+P+*(f3AF;$^%8vDrjc`l5tJeu-!62?qmkH1V*$fRkY@3$Aur&SvsI|;i{BWHa#Y96w^|4;D@VsQ6Pa<{}PV^a*&fz1HT$^$0;Jm+l0X%y{^U7K;L8F+hrfG;sK6;5pavZaH%Q%H{g#>jQ7N!qUTDCfMK;8U{B4R{CR|Hs}a8~8f6gWvVP*Xos`chK{-hy!y1+ZrS?Pm&jh7rx{vjH5N|2CTDimz9E${j2dH(P6uKMPeRMYf7g-7N=y6L~+{_a^7u>|S~*J+0<;L~>LPgmQt@BBdr<E<Q;mWS<KWMYvH&93sc{jxX7psDvg+(b^X|iX5enHTACCcR<Myu9b*1%o?f_NB*Nhj@U_U&cV)C@nI~rW@+>gKMbqQ5>C0@eG1z>r5sH(-vMCSJOMKRvPsrJijWv6ErdL`NcA_o>kKWU8Faa9#?RuV9hq$&WWSLN<)6K;w7BD8=il1dg0E`WnKQJ?W}L3e;!BxAa7O+mBvd%vivl*%PI>r2&YDYva1Qr9==x4>4tfZ<0X|lSh#d-CVPZ2i5@MFy12&^LLo-ZWRj*Td|HZvU7mWfzf(Cj@IAlSq>9`{^Frf$dr>1!vGW7C1P*|4yLQ4G97F6u8nl;j1F$4rBlzOJVVczTVof8`SHvm{r*00h+Le)2qjnDWe?=)U^`QA}q<{3jW-wR0m#`q!OK#a0S&?25kQIOGE?mOa%|7IuLQWH88Jl1fa%2(m#37YMP)W#O>gcACMw}oGmkT|kQiNenKNm^8D1zQ)ra9d}hG5CmhLajJRF2At~cV^-yUFM_Ij1Y%cWzzmABYw0p1gn_R8yjaoZk|?qogI`Mzm#%SLI2a;6QEH{v<NS^xChdX@J=h^Se-mXA;7;2yx9rDyq7qcX2|KBW|n~s_a9e-dg1~&bC6H-=!<GR8AwN48BpbeV9ChjNhA_cItJ04(4cqNpW^GLr(C%K3iC|%*+4}1{ds$q^j=a#;sn#J73N9HDoOw$C_Y6PB2RLiuAm$=5G(M*suM%jgaDSaJ;AKyp@E+n-{QXTAc;XqTs^n3t`OfefR%;RhA)fw2nZG7-e2Qy>Ws`#7NFuV4mMhlt0g?)-!v{k&cCjYi{E5pjkrH(w|>LICZpLZlIkb)pybkmt7)qEc!E0SW7P_35?>KpYJ6o@(6%haKr+sO{S!RJ$}h$iiHY)n^G-{<Jx+I9dw4D;Km)LHKqWv+)HS-dmmZg+x#Ui!%+oJ_+YM4^HM6Pnn?=pyG>s-n#|*<MEW}-9LCq>8{|=G8@l%l$4vvkT@CsRIV4LTEk&#k{Zxj#??~D8ml_!dSfs9*ZX5?7d9fU5IG^D|fSUeqwWR}JQ9AG)xe^=zr>5_Pb7DixowP+7ja26Q8Vb?Ka8WO#PsbQYD2@JyWJqE1esi=8@bg6J4mXde8Q;<`D1&AgA#hD^xROVFSBkg0qv&A4FA&)3)E=Tlv9)T^u`9n06Yh^*dt=RH_sI+t0H;MkBe*qy%KPoiX1P*%#un;MPe^=uCSl@kPB&RkYj~xxd6iGXwu}3F)_3vJPh+5}BiMBzC{$bC7Nu@Pl(0{oiK+eiNR>ujPHdq_Y*uFA0!O=fjSUY^yX#so1Q24O08OgpqtD)IHBN|GS1?l2^(Q2V4o3K`n!ax4gztPU@9j|KnU_oLIJ111xZinx3O{F*il>(yN@kRNoH?4#KK6O9}=Jl-)kaXT8_NiBZ3c-b_gxDhgiQILp*_wVB{LNKCWE<DMUHXA48$`{FM^_NY^b19qbXR8UH8&C=1o5rPqtA7b$At>M<X?&utKhn?v!GLX-G42NuJzT4ql}#c$}jdXI|BzW54W-?(<Ef{9AilHwm(A>+_wqu8m<B|<*a%>ZDY^s>A~0%DaX_ev68NlJmnlqFMUR>h)sZ1d1jmuNx6H{|E%O)2>Cmi56iLAuL+H`sDzUwdXD#CBv*iaOtjxU^R8xM8!1v(F~%jj>QY)7Vf9hVCn}!QRk3wK486)Lb|+eqX(k;p-nB76b$2LwFYEN)QHV>uOhDimp_cYw<bt<NXnvXR2uy2|D*;kNTu#4XY>rY5xd57j2o<jR#|Kc717kZ#Qi8`vsT`UaNz%&_+^}H8mWfT64#15~C%SuTtno~c3pMFjU?#xCUVThtl+uY!EYBvffg%PJHswgYg&}0(4#-j*{9Y_$Y2_Vs%oBJd@0UzfEASA#tdKhWVA}^JhqMt{E<CArDd!&kwT<rqxvx-l!6eGvQFX019KUN15Y86dDrP<BuToGqHaN5zNP@{2K^?QEhcA+=5xu`J2v~rt7#9<hzhF*&LOt!n8C6~mRRJO|8mI+Yn@|Ry`TjD8hg-dj;<c?S<hdar8I<Mv82OG5p_(jY#JDXXcqh6v(m5VmhyJ1s<o<#aK$+ngPbyso0G_DYi=!w{n<t@a2PHj5F6SYPY6WvEybpNX3?SPR4HEG&Ru4&AKY*pBR+KbeIV+9oodawmp|Y-dSqq5VJAMi5OIM=B0joh9N+eWPAwY_R8y0|0kNa`|6x?W^Lkm6iH2nDYq;F@BXhn*nK=4l^#3J?3vf7e}Al?bWD#l<y&G0h~{r79G{iRGE3#>6Aj$ahXqE9p?uO0<kK>narsELq2%a<X_?tgzlB*maIj!v1reGV;7%<Dhw9~WmE0-t_w+qaC#2E15UM!R#TTR}`+r@nx1^-5YDKk74NcA?4iC~Tjhb5-Vc!!ok?5O`scCd)uI@>7B+q!WiV3dz&3;1Ga3-FIdN_|t4{9Wi|N(Ea9Ffbq^=HW+hcHSg#l)gPnM!XPXG*JBUTLx@j)I2h}5c^2mER*(*o5qXjg8R?-K*`j%K0AYp<e;e<x=4Yv3HZDZmM<;I|e6lL3c>GAlc=bF6d;zi@ql_;mf(Wiu`OGM)+N|RrW9f6&$H|7?D$Zx-4r-R9t{|w#!McG@q01i?+$S?{B6aG6{Xh9n&Ra=IwO$_J{xw9v6##Z{0@@=!-SSWcw6<{4pW|6FT#x^!I4>Le5eX7nBvm2r-8Y436$TVAp)_CBEeWl}pisDqKfMHvR^ZVw!WsS90#ws=(~eC2W+C}6K1eC)i2A<{c@o06EMz#CmE~B)Hc|u5a=|n*BzBulUyntKaha>mLIiwHSuA;|3t}Zlg(F?({m1`$7*sU~E%UAE;wO6kvtroV|8!N99;jLeej}YdYuu;qF#{UjhawA8qsNk$B{jm*BD_KHBF4?l2rCz&{lyg!%%#fiM5+T=w|!xwa#J}$(`Jqqc^d`;Kfz?G9_}74fd8-DVd5-|AmRmq8>}IN2k0mb=L5xKjB1T`4hv7M&=Kyqthd>wRzyGwrvj1M&<6lC`Y)m<xnfwyD2%rf*wFCWVJ?@EMqPT*VOHD1q_38k;i%`2GdhGhn~BBnCOrd;k@*{kwF1M~4&!&mO4?V@GS{S>$O6n9Wv4){SP_e?P`s#9N(_!Qme$@;mX#?%Q&>d%>L<}fPzIK*R0AgBQ!OvDr*et9#<u5AH4)!dwqPg`jwRd%iQdsu_d>WuG^9OlzHEu28ZeESI`4`+(GrbuPKbE9AV(#5y!!EHwx>@%c<X~lnkX0H^9ALiI5U@v=AlyDsBU>nqArkVH+vX+#QnT?ju1PvTp3ibp&d{F#Mu2X+I>k(p2(P+h~-6^mzj?XmdS80&Ei21w$POE^SldBrL)U*h3d5wxHhq^{}6V5-)slTGQbKxL$U(UY?S?-Yc>L9mNNVU{D6qf72aJLdli;)zVdz;EH~RrxYsWU;h6n_Ebrw(85hd=H>m__z$9e#aaCRhZQ{;K2nn5n6lXR`BEgAC!lc=>X<GHw0Lrg|jaVI&X*5^QtrXIgZ4@MQB^)YqW0|4MF^)ej<rGN0JVf)Bg*pDgxZhkHF%c%ZoL?T&-yzU92aQhh^I(mq`4NFE_AP_6k>j&^N&Z_gQ^qcR>Q*dl*=(_?L#eU^8)q9fZ4629-8$KtK4At+BBPJFEZJZUiQKK@;_JIQ2rc6~n?KIMa}wh{lv_X|(Y@&yn0}*4IRYca|M55{`RK&?E_)|Ds2qq~*u%=&gnB4Y@C_+@)CL>v30+F1kIE6Nf4vS5Xhl+mM_3~~`5OZnyR#rJgbE=da2_dnntZG=8sDUFuBcsI00_^_6%TwA^t3#pJUxQXJQGxVVd(e^EWW`G{2c;Bmud;ot2I??)W93lS9p~ygv1Qs@pmCP%6!KF$)%Qn&B04G08S|U6Xrt1BOQ$t{LEKVNQ1+ex+x(UVd27eqsaex{IH-8HUp=mN3?hV1wFN|utR$Rp;gZ`GQ<Dv>ytr1VjZka$Hy6ADH=QbFb(??8Yj`_Uf`z#a~#avhEjEK1?_)mlpj`w&}<`qn=(@vnrm>`)d12|(-mMmBX$NT^`B$mBgP~l=9}9x+c{@)Lqb#QqVhB38aa^#{WcT*yq#KX?Vi;i_4v)5jR8~dT9|B^yDv3OY@m*R#a)2l=DxOzuUnBNtRmz|+-y?MRoDF6-W+Q9S5D;bmSKuu>&aybb-ahLdG%Qj+yxDBc$QDl2n_H4ubE-JtMeBF8bcn5G;*SWgKL@UcU@mM$pcz7`g`6%t{wJk>_)MlMr~zg@mVa99&?iWoJ^`KVn~^9WRXGHQq{IcsJVqsj_tbm;PxCxp+ceekehq_5k7)dyiwDX%j~{_4sf9+EoDL37HU#_jL!<4K1TJ|w^x*BAUt7=v-v(SQX_&Z(jC5tn0PepUSdCHs+C$_D#cyrwtoy8l-)|<?~m#c*qbZA)OnSDoK7wnl7M}s$A7j-cu4r{&=lE6jqCTcCPBcXe?@P^bJ!XO=e#iV<PYOJBaR187;HC>!E&WAyYw3cw+4L{_Z|va%VsGCg}yc5v)EO%Bu_eMnJ+)2yd|29LgA@cg2rkB4iTsk+p#5`0gtSHJo>P`gK7O?fC?xmy)?I4VbR&(3O~ys_sw6lpdP44<j+2qLvB-N2+EKz-90mhndo05=mC^ltxWh9-1S(Y1G7+J#Qw+Jg!2i7VlW|fzqv5cjCL&}2>)orN%|~DjlO0h^!w}Ws1JHs2PUE`1E_>}CfrDYqo%R`%3_9JUX^ztE~e6NSwx;HRTNj;$k6qKFg~i??t>W5$uy=2&-#5-x<*o9O4JBPLpB@DrCqW6g#LAMi5iPmeZU4Bz-Qn@CF>E3tVi4oKjlb(GryfNG6C?@=)fw}oLv>6pGeQ3c;ad_3BTqy2g6bPgKv~WIb*{H!BZv^@Qpy>hM|So{gn*Z1Y*4u6*5t8HUlq#3u91AFz|3USI{u8tQ}WfVLwh!u2!`)kXGy*>EQ1;flzZV*Uug@?D7nf+(?4Pb^&*f2e3|{UNP$;hPm9-3Pe%z`K+r3uLG;bBvel!AE?&9*uzhQ2V2fd+G=?5&;(ou&C@Yw$sl4DWd)4GjOW(7-&r^>iskfF4?r0n=U)UqqM#b$&n9PS;3f0bobx`eCwgu?qjg$4MYmY3D>rdRV$v^E%UBt73vh^kgoI*MdO~){R}!wqc)85O@apR|y6UCQ=^Yif(_m?*ZB=nb?Fc0k2V}5WqMQw<(-=I738_PQ7-Wzql;eAZW+<l<`=X6e(S;KNQWIJDET@nlc^}g<i@auDUT}kkrpk;l9l6^vE{{QV@I^6fvdE*I72BLeFRlju8{}S~E-z4S0S=-I^TIo_xY>_Y<gH~N&n{&Km!UbE1oA=Y4;kb!3Nog(C)z`xHN3&(e9JVrQU%Y1+5>J|Gc_~7dWXE2Kef1CG*3zNT9l9EvU|zDYZ`kFRg^9bjyX%ird8Vqfk8&pL$5}12RYJpD;?53_)#t}F^`sofv<n<h-Ffp_|~8!nooTk4+VqfvbgZ>qdN$cyMw95!JH=Agkk5ybYTH`6pt;vT)Kv)>XeV67|BNYy9QdLMxYJFKwU<<QlAy9a()MUDcG!$9E+!PE5)|i94pVK%zHslg?-WebA>Hq24Vcoa1Uhe1GqVme}XCrSx}+^#8}n41B6-(Fc0AQK!`=~zm%oh3&7c@Y0Z<g`o&9|>Kkg`@y-~N*N{>a>vtVfTQzepPdbO!cpf#i4&C=!aI7uEJzB2!si4rHmWN3=yBrZkJs*{Dg_MnwB2d7JHOV0c-{go!8yH>pn#fxRApeaaciaJ5=tr4yVxh47<ElJ7J9q9Pm`sH!x#8VCE$1gea+ea)Dt`n%-z`wm^_ly?wMn7_50TwsGm=Rkmm8$Q(vmj_9xfeI;t(eYRw10Q^sox(C#qBmhV0^_&iDz(*Fh3xWMJRW4?3qAqpk+#0d}Y@+AwIL;5anOPb_8=m@8$EeAK33me-&{4586DTH175LnlYOIMqxkfx~Nn9E});75@+Ek^gxP60}x3xsdzF`A1gJ3l#R#w|M+XO&g4~;I-gQF)5u%&-p5AzOE=U_r9T-1Qr;MlbQ~gK+X`fc2?+zE)B*8cC(G+yOIsc(o)%^_&BrHM)ZS@9PoKs%1r%GFAq38whK>;-F!>y@)@LaM95QXi)%L!O=Vw8gZ%M(d2Pc%$iak#V9;rS4uJkR%=sAz{Nha``k11JDb3x{TkgY!lW=(s4td)<v{_Z*TSV~bS33@O0IyCdCzuSIh;anlae0ztVv9$SXSm?k7nD4Ho}Dcx4Ifzb8GC+^N9LvPIGv}Cz!%;myPg|c#}EM^PjlcJ8hK(mve?7fJwT4b&}W-^XzX;!@iC{fwg~2?T`T&g5Hj|qoYB|NKK|Lk7-TUtO&`wEk=zGv4`IM%u1;#YsF4WOMTVCfat5e_bJ)YIL32O#G7ZOWd3nQ|Ma@8cXeEkhs!|7Z*C0z%z)H}mzNr}4>0QQjLQY-a!7ykY<$e)gG`44Ta|b7PUeIzo`$=@A6P-^Tty*kkk=uo=Wz#S^@*?L%4ag<KC`#;YM^&)Ex5;p~15{tWg$h2D8MO0?#h?-xnBU_SvK3C11+(T-cqH2r6x~afClZyEx@Y8p!AZ#@c_Vqxxcs}|QIZf4!l-^<K&J#NKip8)FcUi#7D(A`8ATGe%zwy9N0b(^AOi9&QsC4;^oEZHa+O5ERI=Wh`n848SZ8gLh^>AVSWb@Vvak1g&+1w(Ax#6-XH1>)R*C?(3t}p^(xS<O-WE36nmbcJ`fzpJ6S_X3F3d$XpgdUI4!}tRK-DgGVq~0xuhNT8Q+Jww+K`ByMKee*X$knLdEgANF)qU7IX<7fHTtsJHV*a@-HFZ{v?dyB#QpJ$*~&X~8We!(&LN~JY9ALDIxJFM$jKPs4WyhIHGzBdFqe3Bm=GZ%ZlihO5b`-7%aqXoZE>4RY!EZAL}b+=2i)=O*YbDNE-sFr*#c^yF1hpaM#9+7G8*WEIX(TA|8ourlkK|v$R;NgqqQz>3O`J{g<MwL+29-fb~^u+VYi(V2|0}4IvbZEDbnN+zfOS;LRYml+H@FD(Tb8_@AD>1LQY=WlJpG^Z%V%gnxjWFW%e*2Nbfr*&-C4pTGYW=+p%CD&npsyFdf%rqn`Uy5tW`~UvX%!gT$m1q<-Z$GAKcWp>gHT^0P@NFv0i0jozI0#1wE@&RoGD1zw2$fxAFREqD=t;YC1jAc$`jWC&zz$y7^vo_>EQTx8;jy*}7q3BrvYGXPTnrhg)2V)3NYo6ewv#Ca*EB2jTEJmz>iuNE)8ltqS;y%dS@JzK*roobLU!%L|h9BF<crW0YM{Hm?A&A03sd+Ku3(50%7;j18b9$b-$z!EOEc`KKdiy7%cgdo`#Nmx@qz|fy(H2f7s7kH2$TITeVaNs*ji>x~@={;CYGN<jR-p>^`aoRf&r#lfjFP78cURZCRxml{4UwG3)<-TtPnW=n%)}Ll<Zg>r!qe66R!lYzby668|Bq3?7Xk-qRe?ME@(OD6~AeMJj8QY(NZ*Q9a9hrbsRUQcnrwh2ssYjIBiYtaqWxA8%<wUUf0a@lc5$qHP0}wO%=DbFCiRVd>S=g^B8!J~-U9*P~>&Z$lKv8!MTpQM!aM$>P(pJ327UTI?MYQA7SF@*O(;M^A@#sglme94fMP@ykw;AsdPGm@}S#iAgQEKS&#Mg_nX)}yjT$#Ga&`bpkq^${+7?e3km*~55jC^*nl;duX)ZV04vmi6AE90Uh7nrk5*TqJex~CdyC|wy0O&g*mC~<qWBTz<5Y$a#JB$C)NKo+>rQX&6uottg1L@9&oe8+A%HN^mylK<JNg9WSOUtUw&cw==Cu8N9b6Zx{7JO+lz7c!P+djhAjMR`EUY`$`W4V}H7CJLq6dRh6UqSuaIrEc|fk@l4oq9EFl5ZIS9(xO#et}Juh8Zwhq5(gvIFk<I0EI|DytMv`bvlJJ2hn_}_{w}N-#uS6|Rg@HSjI+74EIR%alvQ{`W|iJBR;h{9IV@+`sF_`&>AN?tDu8V4f_bvNlRco|Sz0<*Jx3IML_V*Nlcz8t1K*#NRR<R#OOp}C$dYwdQ-&^tcMG1Jz8B2%+ff{qJ_SOmSU$d+!Z8kX$4gPI^xEXG3QGX?gd&QmqZ1OixO&!^8BSbfO$OrXWbjdN-6(K99pDdeeHRg=J(k6^X6s85Bqk+mrRy0Ac5jFBt%j0^x`U+F9`^ekmqmcWy-Wcq4b}rA0#<5t5uBs~9Wi`uyYt|5c&13L-g{%9HBQwE9F=m<ena8*?B4{1wD1)~AyX+0o+%?fJDT>e2Y6ub6B2)X&N5}rI%Ia*2+|veDm-E7j0l2-rvMIOAE?VH+Hp)5H%aP14&5WtJD!HRpw<V*3SB@xLGFs$WU#MQsve@gy0NBU0o?*l3BCeMg+Ckkqo^TZ$%BndA&T024henK;bOty(E~uP&!>+7XQM@_AlDsUw7A_Wikjy1DYrQr13lDyW$_I|-vQ_f3}yTe;5cS|Y5F_Igln-SS2nf$u(891U5_i(NgU*na?^fCT&?}7tzL(f`R|VrG@sCz%0q@3GhaLZ06m@;c*vk+a1AET;4uBTIS<ad7j^xL%a_vI-aG#H!X@TM$g0&khN`kX`_s^QX9zo*YBkkqE`3o}I=AIJ?6m{qV+tHRtz;#NE_%(PFbI`(@t{-Cq>IAY-g!#O>V9wn<4EcMRFnkog@ZCRu~|tAK&<jjA>`U}PW33%P{TFGHlgTw7!)dMLMz~;lXJ8qMNH3{3{xfwF1XwvleqL(>G>qcdJ)XD<1`${*+#D8vm_pK$Y-8Gy~PLrHAyIh+eh<Sd3Betc04?a*iHt9*caaVew3oeLN0$e*+ER1AM{T29{?H~E#~|_1VPFTPk`aJHOc;cv66M8z*C<VDa$pwYtj+PIbIH46f4Xm+A3BF8P>%VV5T=@JQ<Ta&%a=?Hf$=(gyq0h(-JG8w4uGfH^=VHrJ6B!Pxok0N_v!t(Ac?L{wz>0h_2c_VnFpv&~;SWIn2r^fvi0VdyOF4twj)kuNJ9bka|?jv5&Y~r;1Z4ai}etD{<!OLaJ1PVk_S72<>L{>B$lHax8vCo;c`Mltu=^g`6Oa(lTDDzB?V&42~#X7k7NDYtFwo=LdoEg|~4~<3^5b(OYo%eP4B}2x@J)k01{mKZ(<+tI6NQF=DyS(^rN0*XsLvBc`FinP{ER!w!OC;4X**NxQ=ief*?k$LPWWYK^VUe(g$KlTOeC^1uWXi7?muAuKXySDzDJs$(P<|8|#+QJI*N_QE(BY9#(_ABQs=ey24OCtz4K2n2^2L~eC_%tmN9ni)Hbz}<yyF`BT5swLnl-A2M3lyqV5g<;(?!@WQ^#Dh9Os@LN51G~<*F?`C5gkzrMP1n3?(!y#*<#8v&Ejw(Zzlloug4cX>SRtCpdnXqD3tobYt8L{5F_E@}8ha$7s`52*p*%xDQ?1AK%QiU?E3+VK?48#_9MW9I>TjhArC7!U*$}oUZPI&*Gja>8Dbssvc5#CR^RW70lk<)J8GoSGYBps+nx*e2wyo^=3^*Gg5XskmA1Ma+F(&Ni7p)vH_q$GzcAEJuskhN$afszZdx?554KBDxI5%tzyDSGk;LqMyJgNR5{YExzK_|D~CsCkiI^g^aKTLqA-q`#7Bac(-2Jx~jMD0G1h2k%Cpk_qjU6MLvkfzA|F+*yl&^6P6uST-7K)9v1outz!c-z!jZqKuE^1$Mw_~18##c-3RDSfZI{-Jk*6HWVy#`@>xgEGD_W7>n}$_HG&n;EZFHaZQX7F-Gk(Qe7bUHs;5!>31AZKq=R1s#m68q?>Ky7yi~dCstKf2aTud5$nZBAJJ>8We2drR*EtN6J=(O+U6k*95l!VEC7ttVEiR#62`)FYF=O?5PU?-4}q6gywI`ig|X-LquzXEoVo)lyWSIXTJmHt%!gF;D(FYqxf<=f1wGuIm9BqxR5iR>Sr^wwy>T6QX}w9g{8pu(op8eTiX-C;J99tID`WAbzRvC2^~ZSKya?05dNs81x#bwLp5i;x*UlR*RJF8Ux80gT-TSzAsm8;gMmPji=7G{`msz+;f7BcoChMP3M?lh-uqo(+tYToZ1?7mI<WWF=hO)1{)yjptai7XoUP7K+5v}8)6egvBQp9i$E#}593+F|@<q=**MgYjNr(?!i~%BaDrqBz)qmm?Y^Bn3(d`|Dg;9)Z3U5q?ewE{Gx~So-T+0TO8UzNx;5(wzY4DczR)&fvHTc6=oXkkeNH*y*2ze^9Sor@9GkBxca;z#AYkTR-;<w?*9%CWkBe;Q0Ma1od)SACSMAjoHQPf92<hs!&zi_F8Es8f?G?@OAZpdBw3RCVh*Z34q&uVG~VH9U37}!@J$z?dfc&}yR_x#Jy#rH7=1mrWF5YxoUr{B@@?wSKph5+z_i2Bx#?Z#AIF#211!St#Zj7%vEj4*2ffH>*|rro&{s9u`T3pPG|0;2~rcrnHR>lvjXq(}s>W|3KT1AKMwHLpv>kO+#;>f_P~4T?X!>nu}%M+D3N`cKHvH<>}g|M>x<qRBbo7z?XQ6PH~Bh);eH_Yapm&f2H~uU36Asu1ibMkxU}6@qpYDVq4ol@7J*KS!6>1bIM52u$K^YN1(c%BGLk(2Q~(FX;Y=tw8Q{A1s{nwpnJ+lg^dI9ye}Otw2b7-xIiRU=f05`5@(CD&G{uxw%BokM7tIVRx7t1XCl$D8_BUlVfoJMw9K|tFSJXh9EG=Gewiu1?yl|!@~F5{SdPJN^-`@$QoB2avCW^#TW+#PILXxEu4gcp=V$S>BnB(<qDf=m;k*QQHi-H4m^#`!-8dg*~~Ox&Y34V^~QPJMGEc-oI2u2P&qY+fhq9H;{efWjDQxoe32K0R%pR~o1_%3B9=Ez1AXO`<}~G@Bv**sN1`34JG~O8<qBhZ8X>E#J`1XA74+-3AgDaHuFR3EnP7LaJ{rIHHnc}PPyrqe^hA4?YyGEbU;jr@lk`8C@8#)C1Uuc7r~dcTT>+nxJ{A#lIUR%i4S1$YPsAA=wJ<9!BYV{|UC;}vMX6Va?nb;2eWk}#3!T?pq>gjNkEy$KSI>wpx-NOKG3T}GQkr@mQvEsfaIrz-Znn!f2sB${v2GHMuKAwW#bfy^TX{eq%B7;vDMw3Bjkvq^XUh+@1B$vU8A`Z8OnZ=7rX164$RCjqKg8X+@)vcf)N6Rn*ll-Uwwhv>;;GrrD!Z<INMKSXNVxI|!7f-y`%W%YDXD!Mm4Oq83`gSL(beL@MolO6sZn~4H+ijaLcUQ{j$$L%fO|kF4;a}fS`R_xxlZ*I)yFlPg;J$;x#$cTURG!VNidyO^R4gedmz5)w#*UV*%6f^rF|@<WTmzt-wvxa<_M6Rk=LtIB8o9Gdi(WxP9S4@!sJnot~JmXj0|CahwiXmLT*7DTq7Z#cC7NUK1xO3mD}snPb${qhz5lR-)*HPfm-5_fb)WQfV&pVF~M0?(HYt7LIN&(99!-k^{#cET<NvYEn(gRzB@$)KT!m<DVpPW5cjU%^$J2jq*%VH+(pdUQ36M@BJoqZVJX2SUK68(cRFyi$-NLbBe*@+iBMvt9|WCdJ5%f*Zy<w2gz;i1fUx2m5Fbj?q#eRtKkFQP>cY;j<B(kwfkEqNFg4YXa=M}RoZt;1B8#yR-n=5#-rwDKP=e;>5Mi|c(i-n&l^|sOkS+fiL8|e{g5I$$i|z>B##AN7J@3Au*!A^OD5-)Ej3kSX9C<h^9*#{KlgKUb_GzEO-i58{x<*l~(qv<Zlrz&hJEjaFjb+Y{1}S&i3KX(q3Zy(L6O80TC1h;=_W{J-fh{At!_U$cZE$=T_Mbv1)KFXmQ&?2Be{I7Fq(kZAKI62iK_$Dau;`3QiO;~@Yaevu2hyw3B-cB!j`ch%Mjrp~4d@YC>XAjcUBZ;S?D*rOltqW#ydN|pLxg6<9uJy$?|2}W7C9}-UIH40pLk-eEYiK}#D^>mxH^3aAHIJOaDWU;9kt$pq0tkDDvn?Vgj0ePT*Z;3nR&P3#fLoFCMSh+1@rke11ieN3TVJU$1a>k7h_ZmYlyL4Y|*O2Ax0WNdv+jNzmJD0+IiuMb})pj+&Z^ncrwp?&kN7VBam06E8N03{5B~6SO-<sg_*V)o}x<W{U~lsNei$baVJTPxSdM$S@MBNV(MF0L)Sf1E)ZPaHE5{@K<V>0Vjj~EpO>lYT5hu4C<hmXHkV%im1OjglHYp<X|V610o{1aC8nv46IMdR2Ta)4Z<UG7VSPg>jJj8`0IqM3M4LFAvteNYb^Vt$6~~}N8h{d?vjCw}9LE{R@8SWOW@0o!4QXumqC5t&2eAibH7615>l+T)wOaK=PS`LL5eN$s*0#<2X^0ALh;=L3%FM@E3C#yQS58VRB$lBfT=2)LU!2J20LDf1#{LFB>owsbzPT6r&uIOoHZ5S@JLkYgKQad$n7aS#|0k}+$37YaZ2mpBCc&}=ws;fy_8NKGk88l;2ZVLy^M~X4BQ)JwIrk$Bn??c90zldx9wd5yG~_y<O6R7i%d{b;;QyD(m-7`IyCdvHR)1OlMqzzSB^AY9oog=AOVo8JRhl2)RVjI+UK70~T|(cbE`9!A@l?g6fmgY|1xhFY^kH=FsK1RA`~%o2Bj;FeUV!YP409q~3QjIc(RexNK%>b4_<yG0XQ}QSaJqzX;6zml(aBca2-!lRx>IAQZ6$d%r;?9EtrzKKY@mn}B`)6<ad_LnS#^CUvr+vF9)sp4wxZ#v5jm-JaIovoC}D^uLDZzdG|MQe5mWxLdB|2WhqKyX>6QO(BAN3<E*~s<GOQCcF?tOC&da1YnYUr*VzwgZ1gP4y<7LYDn8gY;-z{<qj|V)48=o8kP#PknEmt+s4+mX?$;joqO!`CiN%*`Gpv=4)|Fc#D26WJ9Psh~da@P2?P00MRn8pq+ZK<pFi{x}3`lJT%h>w6Gd-IJcSZtvXUpZ6|-bKEJMFP24Bq3b`D^Vf+N~3fsMBfO`>EMKQ{v6egTurb2f+Yj~XM5SI6VQ)lG+)WGoc^ER{il@&&D4Fu)P|9nJ;<b=d5#jhR1h*fFqzR0@>I2_iNPv$W9bH!C^)4j$}``TFi6aoY)+X2q@|emE0_Y!74KS$YT7a~W_5?ap1_773Zsa~`NzJMhojt6Kx{O7mY}ZgE==Sl$z6M(kF&>@YY*?g_)|n?)_CW5?0KG5ve4-OrhR{<s3Ytjm9AuCrPHzUV#GAI1Hxrx9($-z>~qJgjm=V>U9SN`+Bnk=4(VKp+!MPv;K0jVHUTqR<|X_S`#p~25TrRq+zK-i93j8Ae(h*HcT}}<AeXs8lPTWO+&N?-^MSxu`3q4EF%7f=Kwvp*$PPl#eDb=vmys|yXF`LT@BeSxmrTj{hZkebCm<+~BaoUx$IP-qfYJI|ogQkbWe2b=y#mcf6?7q3ZI(H1h*pEEC~?8s_9f+i>LH}{cC{2Zq|89*@svzD@ufUXKQ`(Ani#p1&0{)?m)c?Ea0Xo{dGBE}aN({sfwWk`^N-&HHGA94?UC~DzKx`qz9+W`!(Z`O`wufqEN>lEk4oIOyw|=kT7%6bbK>>)r~3XWsEooBi=yi8r`$;xOIcbF%b+QHv7<{0JH{sYIW0~48vzuRcx=x3@f}4}eZ~e_0_Js%Dk=qPNH6S#D~&3som^E_Hf*|7u_Ch|)(q2vNb5oJ{(}YyAWofc*#DRt{Vubm4-g~2#!I}suw(FIeyekGQ+GnNxCdDX-6w3~MXuSg|5Dg(drK=T&MhG+39{*LX}Po;U7qthTVg6<j{v{~1rT^TQxKq$x+m1@%Ji2d)}Ah~x=K%fw;HCY6e|s}hPGiZiECAy<BBj112zjH&$Z7K&GmIz+FHYAA_T)4N&T-wpN9qb?TO5xTd_5ZAy56fG%Zf>RPZHh`OKJ{D>7$sn0vnU?1OYal^fSBiXk_rb<?VGEZIJZ;mz36S4f!zlw}wfDul0^lZaTCMe~UL6t{<~nIh9ZsRS(q+h|)UvX*tf@A60wy%bo4$jl!p=|p0#VyM$wz?A#$bmhL~nd(itZUb%TpJvI|t3Qi3gPZkeet3#c34pr*sU;R3;;mUR7D)*k2A(hxa-w@_L@dZ!M%qdVrj-+r$6dCY1U)=f8cfH`*jKi=xltRk&19<ggQHG3H$j?<b0ZE=Hur5o=RJTjBh5uq;3u3kCgc5q#g*BZ=K%PZ7Gqj|eBNZ=pyruhH;}I2A~Na_7TlBBg;>K<U5!hx)I#<=4X}n%(EvL*-U7SJ-I^^p8E2F>DMPeSZjRD}WNCrv)ADQW98_FEf5vVsEdQUr1JSf(0;0=xfgHTQQ{kAv4tl_yz+OQkdf*)4pUIJJGCokzLU2I8A*R51D)B;t<+M4kWuKckd-yZ!H96hy*>o;E_f8hV<ytT*-p|N9(Xpe)Ygz-!1x3#B+vei)q@DSu0p*R}T4KT?m2<*c+Dz5Q<{8Njc!M(t)XatxRe&B@80yoWA#6z&wMF7o76zDz=3ud`3b`l;dsG5Q$9z)F#CdY;h!pawDC8|I5V3{M<*d7*PI$v@f-nTrq~QQ@Gt~qBr7nzR>bx?Q+j4W4Q*XVbD3|~In!I7;KQek`UU|v_RtGtJC&s@34jY43W4^pHYB=_WPPt~E+=EQ@z&4CZc~;u+9&RW0yTEHD$9p})o1AHJy9lrJ0{27L3Y`z4LC?YS@B->(PS^VAXT&j0!L)@QGcZDu6h0Rl`SoG0TAbnM-$g!Z_bz1nYUjT|ea-fzLnl`m1Ux^YvawhuY~wM13h;k8(1m0RPzZO;zp|+^8YiGME|Y&I=@G<N<DODu#EjD4FFvFs8p@<Fe(eoe!BNH5=q;b{fnP8Ts5Bn3dLy*1hS(}_pTJ-mtZ@4^vlb0Xrn<rgfup(T-c<dS%oeguo?s?0qJ$MxpR?ADj<olGiZb@BWYJk@A?KHDNG6?m8@>1ra?gEhj?lPEdNDz#Y?vzztE-gi_gkx#AE*N*zzk}QZ+7*Nu;bP#uGI+H`cYh5QCT{3ZUM}I==~7`FPrcm?9C0xB09PdLzh>-8mlb;>&)kN(Qo!DnfQvyUZv7IWND5M2rH{J{zIQF_Jd)>K;fW^rkGk-tZ|*-*lXee`>t2a71@J59>mDRVJ?)<1BNg*%>H7MGVp8~pn!i2Mu0?|JsUmZ!_~+Ce~ST&x<gn^#V6^DVDE)Up576VjJ$_Lx3tmNS1C|z92t2JC~yVc(mavwK&7+?2~O0I5z^9cM>cVb8L2za)vO7dCRunZpKXiRF}}T7t*Mh5D)()k<h8RgE!3dD#OKu@V6@)}P||U1sQ0sf5*HIu$%awA1icwxg7uqhUmuA-m<Vy*XFKVF^RcY`=!zv2Zn~ZKM#ScIsOJ~{=@kvAsibR1Y{w8%r*NM2KwxK0FpiRW7{hJ#3^}bjy{R4wMh?*n8~SdI&*_^1EMp2=vsE#zkH*Q3_LSP0T$@f0h9~cg(AYKa;joo9ILAHuVc7W~;vZ#b8ji$!3G$p|`WS{)CL=Wm3L>Dl85VjJoP<S>-CSTv<TQp91avk8gj5u$xua{TuQ~pQz#*MO4#yWZ)mjg4EqH_iVcRjO*I)IZnxL&}WvKYv;LGV9+bRqZxZea@eC3f-3iF58BscPhilmT8YniL&*AS>IY+BSGxaAx)1Q(S7?qCur7nwG(@|3=<9>K=_)?8Xn2MOrp_+e{Rr<QU=jGB<J-<lVo^VwQjq>8djl9mqckO3l|xnu@v)-5rX4w@z%<Y^^y3#Qr%%E2|s9J=R$2t4M#6$CP7O{mGPQk^G5MM{GUDmk0lQG&V#oTsp!J$Fcef*MbBA|rT(XyRWf6ygc0-mQpV3sxfWZ$E#Z_m7`mV&W((mktc)59an}&1?_RH?`#a6rVh}Ln2Om6q;K}IomJzs|p}Nr1deH^?+#H4;9`S66cjW*jvxZM?GdjsyqWs5<Ti?hg+pRhb~aj>@|_go?%Va9FbfW<=shg*c=$*T{KuZeqSTy$pWbS3N9!GLoB-M09|Kjqtk?w%}nX8wSOS0jzD4SmBGg_>#@CT*U)|$FcUJ8HEIPlD|aGp0a`uVt`<*2yjor^(Rxe34QR|q-)<`jymmC*_hmB=FP7wYG$h*RBs<c=`lZ@#h&Mt#h*`TE19Z|AFCU=uXmIIvjaz`2>G)1S%&1V?q7D|w5geWBtqae$g88MB95?7Nzn<S9J}ZdyiN0+~z>zC+S28Nq6C4^u(J#%aE{RI3*QD_mX-%d!eq~<?Ge!VP;p~w=<o&e~7o;Pxn$5MZztU}r;i3My+P@(GmiCce@bT+KDaogR3ECvj!t!QNk<J2gS;H0&%Pw+Fh^tk)309NrqN<Ow_NS<CJ}S(lF9BYm^(l*lkm`?02MC&q_!scoB=q$ffKj^uaVs4;k=_O>FV5m{zEijyhBdk#*c@>K&8R0Vww?3LRUIfCQ$qID!j6t_y-L^1PsL;tE#@B7GtjOA)`W?K{73`=BV)u4F{>gW<5mc8hp?r~pl610iu8|`C(HjJ<9z0mS$X3A(RXD{z0l|mX`TFn`qkG%W9vvb291D=(eXz2-_vaqZkZTFyu=q|L5H>jTJ8|{J!C*&zN{D>Bwb@BeUDmNhr*KWq&lV7yU-e&GdAFGt2F!8*l&<cVBA^rL7sDT+aMaYb#f;xt45KOWfusflEyh;8e~IVwkLsj%aJ5deY-a#N>!n4qLYmY%rMxC+T{Y8g9DY9a*EamYeW-JzbE<Qc1kfr$%N<81W$X$96@^{K!<*M5>BFEq8L%?vZg1^E3tsqM18ZHUjeQLlmP=Y@WQv}v0+12QhX9f1?xzk3<nCKAzO{jU~MrURuHWsci9BtON0sN-SE$2vo>?~Jw!}VXE;Z6$=4Bp+2dl4laoEFB~qX{1Y$7*JOMiI-By1(=^^3rwj4?i3B52PBVlJe`xPm3y$LkXy+(1%G=bxl7<u#v*KMWj1VR1*aE86}An^?`2pJt71D_J8?2~_6Wo|{$&*-WvQe4xiXu55`427O_sC_88by=wBEimhVrWoG79VrZdLr7(VPAl-chgsJOrA;Pn4UG4hSjds=WSQa$x};V$6(PLJD<!|AS~W0dvCEkAija=IUH)&L1Np}Pc0Wcc_QVZhuB33161!1Tlx)Gb4w%XIhzN)a%xpR^6k_H0qr<?~2%A`2%*q*3_4M@Ig_)KI(Oqbsiad#fbqvN|QQk>?MmEkm!Nek%aPDFiEEN{Y5((`O)?k4GVT4PZa0-BJGWV(f0*>t$f`M_T(!pI8U57eMrpq&4cLK(fAEVktvR1{c9K}sZsAo7D>9FlG198yan=J3pdDJ0Sr(uw~5b7$p#yrD&@u|LLw}68G0@m=2HGZ8gtZKtcU(sjZG0JICpc5G7aMM;7EJ!oyb{ha-H6Jwesry3}6@nncv~CtFxEs(4vQ8FwdY*}pnSRdHWuLTBs$eyxyS(xZgsKBh`?^EydJ|z4HX;X_sT(CoTFR_$fw;mHt#<NFqTnJj#guQN{xrP$W&Kko`)pGtrLV5xEz^h^@}Pt{2|jT4s$;nE5xQ1E<-;fqp#KhalobvUW5~QihpX=LlhHg4ra%I(QRehMkK0iurY1qa_9jC|VrrKfVCqqshn)XStOe?-zh7_t_s&n%qC0AA(Pel*94zVDy5gdczgTQSwhBmZ+Rg%dT2^*BC7qL3fs`pNTB5XP6<QS4u<5@)EVbbrH6}l%K++5re}`~(64hg$YClx~7A}P-Y|f@_rztqWYY?dyd)dYQ@V%S|gLIGKhOMZNN6xh7Ki5dq>}<Way;S*VqOhF3qI7fFJb$HU(Qx4S8D#b`8<NsHG<$a=6hGYv8g7wyfRj^!YTC!Ti(jz3XP#t<xveg%D8FYA<fHvF{76?wb8m=49=O=0%p9rvkD{Hr1%k+G?~)+$N2qhdZ4dv%1pi)$29n?ptUDGUnDh3S`wqv?3K?X_0~D`E^Iqs(rXTKr2{lyPR*cquHYCWQQg7ChyAm-nh4kxB0oncc>zQz%#ww7)+(Ebo%N3wFp8-LGn!OWR2u<KMnpF$<f)j6yYKL7KR7;)J=2+BB^(KnEa4XJRyLm)6@f^26QWu3ETDlCDWg(6>&9-E7Z&%Hm59r0P_yr^Sh}Wi<*f8+?p^gMPBD=%<GWQ*{Ra#a8{-do07<+IAz41O{=1)*EJDL3-(Z1h`F)c$D1es<|NDVySbT1ImbNrTs*Ru$v7r-h^abHQ~ySnlLu8>}WS_5H;;|mbEwPpa+bE?+S7oAl_`4xV=yoxmE6m+$gBe<%zn8wyv9aRIIRyQ#3RrJ<yMHc8Pz;Q-Lr;9c{pCnMk&kpPxqA>u4?OEGcHl}WR>NV64SSQ?N5!LueF>&r(*`+>k4-+1=67R8IeOWB=IuoZshOrIA-%pTvbMer5zwB}(uk(lI6WcCfJkf(21sPxauMkl=iMdf3arc?LK>b3lY%_v}MxS#ozMpk)1{_A7K~et(H089pfus;NuX-NFbw0YFOiup<#zpO25Wl|A<JcEk{;7ed^obdARCWr@+}x->Utx+j8O`VcOj~<WtjeAcEB*Q^IVdY|gmJ=7z7mSK`9bb6k+_QOE(=<>EV)+qfSR-HQX~v7q`6EddLf8;u_!l+pU*|v)pznpVVl8(z!{>-I!Lc3@))qu$Z#GbA=&yMx+!Yr6gd4R+4Qwh24NWON0T^KHSH75US!-@J0tTGP4I!1Bg}AGl|r;KXsX?(Ip_<oRiA}keyF+BH@z9I8+e0F4nf$1Fz}uSJ(n9{OOFl`WaNS?oIX_U1mH2D(#PZ{k4SVsNh3;r5A+BXAuqiZd?Xq4^j(G*uw(kL=M79MUVU7kFf6ZGtY`*^#@gJ*hOb9O`1+-o_5}NX&h|B984&uHgTnHA?<9J@Ol3(a+1Z0M;yN8BjdC(l*1}g}V@KNqp01m{NBMN*kA5pDkz)9qi=!FCrAaKQ6<21letT_bPeq$Yagbg#=8bJbYK6L_5ZkOeco1ZD5K%+BAaKnuhLU@gWORWR0~J2qH)!RdmPgeGP$v_ZA;@|kVpe7QC*BxIT-o$;f5uO0ZW^X=`Hu_G^s<7kb2>(vfZ&|yaSQeurKCeIG=IsD>dT_`N&HthmkfPKW%FGw$Q4GOHr3JRKB)NNv}tG)zbGw(=gxhMuDh)2BEXNXs`Dud<liI&db=kfLZ9WHA*|vQe!yfKY$`JCms(nl?mL`jvd7#rA_^D_iE^Q4uLRNKlLI$oEGQ7(9(ueo1Svg$Owjw^Ug<@nK0Z3nIC)3B&wIq-Puj)N5?DB&_sqBgNU1Bn3{c3iUFp2a5Hs9qO&kXYrzFb-9Hv72J?I*k@b(v3LjS2&!#Ibu?do^9iQEQ;H+AkM$7A58?+yP1H`;bM)*MfM?Bcosw^Mi^YmdP9iSH6T#ll9HGK(aM%w2imVBn5PQkN_=aRvY%YlMH!GA*b3!qHUO*cW&qvJKlKHd#-1F&*hZ+})mPB3XT>Sxg;3wY*oW-G*feQ&j&@GwoRboBt5L5(#E3nqxJeLyXSt=BiA7AXC!1Hp)FsBSg(yI@Q25^CZR$MFTr8%@774+-nwGn^QI5eiFRR+{SI{YK=2is)(%rKCRH(`Iz5<PNpL_f8Ix!-(8ZL&*UC=#9R5SgJMdcUzF{l`71QP1lM0(^26>qAKOrTRJF*xk5xw_TG3Qi(1Zud`9+LDlXhqBD55!nM9__jg&-}cnAL2q2KSxK;DDh;OHrDmsU)*oUlArzb6z@v4~!U$40hPv*G9^M7hdG(J~AyZdOl1;Np-ANF$NF*ckAzAdpZLkfS?*~B>(XRJV{9-x_`j%4j@sOa~8GH_KX(#a7=8iz@faK5KL9+S)j%A`gr#A{GeHflu{sJ>VU75!>53$ZxsO(wc;SuBcb{NZ~gdx1=y=xzhAq1>tlwl+UsGy;AUYw>ZCS#T$B@LX21>N9QzvWJ;GYi-_VCQeR9hTp`Z(L-kGAwEV1%C<Z@c!^hhuGq-FzLT3j_Xch&%gYyLwnlz)0u6bA7n#A5YKbbxDYHs?U=($Dwk!!G%sY<P<D7&s5RHK#)Ild<LsF6&?kTf|2&Jj|$jT&&4^tgulL_O$q&R<}rmA!8OaLfD9n$#)4z@PVnKaC8D7ecY~=u^g3Vqn34N6M{`ejz<sU!MP%0&89&-)!lGn{)%JoX}`tfHxv_d8FLi+>n{h`VKs`hk_$7~Pk^#7;JjGgL|%x+vT3rMDsPW^*7$sWpnQ(g(Btvd?^W=awD#0Ggj9SU)UC3SQ6^x-dC4dQ*kGD4t;PRM!d3n!G-NKLP!IGlA2N+<r&l0F2=o>MXSCNGl+{Q%fr>s7vg_-}kJCiGErwG4`N}W_*BSC8GBVQ~z_6<k-?vhyOJ&G$k9rg24fmtz2U<+mfaN$s4WNjzQ6~ZSiv6~6V*`$-l>ti+8nAnu2CVl}wrXV;YlZ3Xh@tdp&OeNb*JQ*x#Tb(tp{zG?ot*>nNEJ+L)=+%SwF$Fdnmzn+a;I6um@RK@py3_Q7mt&@&tLkQ*MUs75)-ApAk;c$R=zv^fTQ#UrEWt|w6fp_X;w-$K$&xXcQp#N47d1j(?yBHoz)+DF~%*<*W-cNMAL|h#C`w1`>cYFa1drZUeCa>pJd1SU-I3YcK(7E>)W>Xm12zW^Y!=jQar3_$z-!(ia>hFbE;TQ5~VB`Mmb%_w3Hq`7f)SV&~z78K#rNlv5_W@!|!k8h1M3gOHTkQoNgRc@N)mSjq`mTk~s5Hq?eoO+I)}W$O+8|i~ypNN+FG?1A#&700|6)^G*|%ZtT$tZn^f0tIqm&`8la+;x4an)ZH+R&6A4zt^&w(=>thw`&raM2+18*#Y61hNiB*930O@K{UCMz6kFY&d}Hb0wzooDGjtRyx_DV)Qyv_QoM<d(*VbfrN0d#lI5bWS;oIn7z1Euqh`k>+<OOJN-QaDSGuiAGwDj3$d$U3$Vu)|%DxHc|++7p^5dVTEu1(<TP-s{d8tNVfM{rR15Zo2FI%F5o^CIiG`#-B%=UM0gXR&6C&U$6F4fZ-$R&Ol?%F#EcCq&Zc4S&T)RAp)NrVz(3?;DaxbPqz{?Bs%CXN||OX&rzi%GxW-@@G4J3h^qtsG%YcCs=G+QcG@J9G&-BfO^`x5cE?_EO|UKA|tqyXw_Hy9hS1(?XRZX!!qV9pYfV&4qS?SYF6R{lLfN>P}&O`EO$R$%;*bljsH(KYj17%A%NugUK5GAJnt_Dcq|kNHTwIkZ0W@nGkZEvSh5hJ7*<ap1uZmNPV)s>EqOm0g+t;KaEfA6O5<N$`^Z^ZY@)2fRYFW56HkqwkgYT3jn9&Ac%g^hQSSweN$pUIJoj<JB4hI^e(@lcnv0Ew$|>1ZaLOe6$Yt*yNrq%+PG4*u;G@yBIXnY&ncX$h97x|6)*U@m7vI+?G4VH5k972*kyxzJjP`8{7H0*FEe9t^m05P2g3|JbmE`YTRd65ftW`mToG{pUY}lK~m9o5wI^ffH+lqH9!)P(gdVSJvB9(iYj=4ZnE1g$7<f+y)zjGOMRFCKtj?DaL4=<n)()b}5TMmTi?Jtblnsrusd%+(`5K$pHaWY}Jq&=K>`U5RRr#8qi1kRA@sS+d83NYV7D6CkH$I6Nug-lfzYV>Sq)j|PgIckB#Wm6Yo=&56MP_7lwzTbqvOZaO8&L3T}uN>6du+^=^=NiI6uAm)6m)7z07`omC+N>Qog7zu9B4eHfAHFm^%Ymc$($-Zi5|41AjWdxQQtG24)~ZqyLOxSdD^(m-)?k(~URRb+T#S)bB(n17QjfvG<{0m{Joq2UWtJ_Ws4iN1_Y6wpAE-rYRVT9KW=S$=ZWi3wjx37z#ofpr2EEx~#p?a&Y4ju18HW;>u(92b1*4`<z?94vZp-2XW<)UtmA$-~5&?|2b`}9A!tBCVv{Lp-sL137`r(GNpAarB7C+7PG|aF|Nhw8*8CZ~_{ns@!-bg_kMVcF)7N^Jlg4&dB2f_qroiJ+ASkUnk1x+A#U#!M#-NzBd#}YCT)I&vRm4aD(CVABUDh@-*v1F8;z!2qaZe9{mNU}bQ$q?p+AMz0;S<ktGLou+q)*Zn)rH*f6GdrN5Rs}ZD+s1nBnh+d?n6Qp+`~h(ZK}Pc=?!NnDn2o8{yY3|mrkchu3X5=ekk!tR9d)&HrxpZlzV#<1@U@V4Y1M5P)%VHIpQ0}}SFO#)3V*`d_e>2l10{y;5KH5v{gg{*>qUwx@uw86zR2!_T#}NWKdtz$LZfgLwNbH&kF`GlRucvovotJ3hp_fiqb-LIi7)!s$h_ErKbda+B0k`xeFpX!Rnd>273K>$PtT%~u;wBqtD?t6g2;Q#m`QO@$q>OalVCtd;$mWn2opG--6(iSnRc%C7{@5te5miWvXMXm#KyJjyXp99w0$vZxKlPybz(w**IkZ)*#nGu*9E(UA8f@Oi}kWc^E>{I`cgr$k-d7y#S7IZLlBrS=BJc8hOw{TN0{z94bXk!%qz!{$G^?TLHJn3IIA3W9S?{pk2k<Wz-$Rct<HDe9EDL=u3!WRB7!Q9wvaKEqLBm0gsc^279m)VNLot>-D0eon+zNgg9^e&-_opE`la*<%typ^#RD-2dcW~NTXI51SV5X2PtxQ9MuB3X(`+|TI#gV!Jd3FlfD5?QF+t%>zRCt_vtpWf`4=(b`Im6o9hL1AnFt#GZM7wU`KMEQe*en5TYEj_J~B7A#?q(&@zpG~RlNyu;&Jn9ot*HebQlRV@s{O9vyXREbKV4|NDMx#w%sTO%Tj;;GRw%$vvj0=6-ts*+(tfHs+y87eG#+RQ>`jM{Ci6Sfdm-phGUR%a4Sr5(~d_U`(d<v_;ek~3>;B)KiGiM?TGgbH{>f=7KbB1o+XZx&nMh@4OW`=msY}KfQ;@4^)n)vF*B<seY&+4+ff6qw=p6UR@Gi@-xv+_QG4SSLAOqSGaTjH`YtkLBQmW9dU+Sup88JbRt6_PEO0FD8&<JRh%A3p27<#gMBucO06nZ6_aTO;Pf}OT2aJAskum(po~?hUv^FG{>j0IE$xux~`42+hePp))h7m~IYKWRfN}9dT_tVv*G}GOg8(9TSWjcjG&*HNs5>v?)q(VBr=RS_3NZ4l<69j6RjTiCICcF3RB=Mne>;*g8amcJn3L%KlCpBmSn?XfIQoqY2>D*Q+)@lDzh<49o8tM@SP_UR4DlR&#a}L(%M&AlpR$#i!cbQ9QuD#>xHEo%=$%lz{qmKd;)`4E}++KlCn?)x~r#n&IAo!0cX%R3XV)>|LA>Wp|G+F%+T?qfqdF8UIP!Fu?s2ah`_JkvEfpgUO2y~Z;9~zO7uZs&Ti1`OA<_1S>sdA4m#{R~w!nyyKRqv=K!LyF0Z_l8+@aZ*B$IBQ-c0{^Ug@tK)CX%F|Z-K6EtJb3B8+U&{QIsk>HQlVTNe@oB+g9K?Ki+r0S-uVbmVBxq4g!I;6$T1!n!%Y3%gZ%=(FAj%C2y9n;Mtiqf`kI@Z^pysAmkxyDr}silxnLk`nAi&$hT;8{aUuO3$H?0Ap+!nNqh}8vrS8hpM8QbtoW79{XFma-EJHLm^$!FLc<noV^2OmjEFV>-5Pni0-9c3H1SHw?(k~@!2OBHeNfEj7P~g5^IVix+G;$_uBaZLI>biEPa4&mZM`e>4U1e!cYf_&z@%uDEa&qpGJ`h~7v+!1>s(h>rLL)Lj6?8<1ct2oZW+R;;FVm_#J^qkQ2YzwS8%OddFBM9bMowHiF%=tlnC=t&9WUsqhB^1bxi>MLi^@lbY{G<Ik90QbQTD4$;;6<Qp@^g+Xlp$1+tX+5sNWYy*#2OnXzO|Wgi757!Y-~Z7EP7k{GT7K*J+Ll%YFNnBE;%HY>$^&3a$F(OMXAzcSErekkbX3dAjioZ?Qz0HP8JiABs7)7SU8_0kSV46K7<!0T)vHnN_Mc<+;%wFwCOjsF)uU<BF>ahfkILooY`vL;<(leF|Y9wtgT9KdWaTd+-(z{ks*sL1mrsTTIj0Sg#d!YepyxU9rJ8w0Zj7$@|Gsz}ZXp1#UDaE4I79RH~~j#w#ZkyD8I>hrhseFy{vm8^7ms<dTy!x&K>A^5mk)crF2N?_ak1%)GvUb~|O0if`|D)zmrZq!4yPqfsPzy4yzxjn)k3@PjND1L53EoP15KotZSRpZJ8alLvOiUu4wuQmG*`aw9;NdTK*-87C#Sx4@Q5+$cTtGkZ(4L?B*os$j!pF8TJ|2R{<^0;J|BeC0THzp{tYnoQA=J1EV1?J4e1LVM|U21=hC1tKKMo#EzC`|a#?5-|a5qfIOH$n!0_slbBI|kQ^LlU{SUIX=7AW-$|*D|Q~(G4U1BC7(B!4Eb-H_rMAD7l+YF;vi_y&6oR!itd~YRXU8gnR%lki?p?R-h~8=(nHSsM;IEYHF#DeI=-+ztCsu>PD=Y(+=0^hU3&8j?>)R#v=pEl<!iys;RKpLwk{HU4bDWU((LzILD>a+JaxE$&f-yuzyrdo>s30ZMT$U@kX@7h#CbAwi)_<9x%;U!A9M!=prZ5LN=Pm;FHt7d9%!gb)+}~rYeO`23@OR_$EOZ9XeR9tkL?~;Xt>e?9)<BU*A^TF({7;V0Z~#;Fz`P@sT!{AiZhv%}w=$MLilAlqV2W4e>((A)wC~!$+w(r)+VcD?LsY`Jgj!Y}jYh<1mM7QK6Wf5_>A8b6~K!)_CKzO-NK$Np_I<xPGouPA98Usq5)T^VwJ05ZNch@m$&!oY7C!*in3G$;u=C7l!Nk4XRpW-YQ}s*AW}2>@0=fUfinw!j|lup0!B<H`6ENR_<myNc)O#tFue+?9?*57^(o4E-C=5`(}e186%{ojTBu$b|?rxM?BO#tP3saT+ENyE}@d~!u6Js;p&D!rn)Je8kQ$)buBzM3R&A~3|NyLa?-)diQ)9u@S>pzBjwr<Y8d?qfF8sn$-E(J-97Rk#%8`fGVB{yV^y^0_Uz<?1+XZ4dEOYOGUUFnZbKkNd#thAa?_(g!A%#Af8k#Cj_u(lVAmSvg6f*P<xi;}7Ln!I7T&^t-OGUoZQyP-i7nQ=h!x{g)$G$N<-e&@jwSmCV|6H=$BoNfA2aGjgj+$>j`97A$vAUsospYN-Su0#4Ff`H<{uE^ZG5s*pU0208hTU6sR-hUJT)Pf?&Va}C~75x|83;}wX3SbRQ0d!Y06b_nPbJ$8mrBCED6B!$O!{K(+kz+EoQ=h5uWz}hyv#S`6VnBqC<S6Wd3YdgCGxJI(A@$+;`gRIz>q-A9}*{y3>t5`bK8@U!TVdP2uC!+ZgLW#b4Oe#-tGC^qIi~k9uEF)W6AEOIKN)l&-@Vn8bMayTaQBzBa_eK-J~VNE)nqXPX)&mTfkv8lX#T(&VUfTkv^!5>|LEi|4KAv_H9(hau$(MO~i}K$1A-1HmROSyFvTyvZsHCgokscqWN|(vH!a5>ZjIxhnbVcKN7pc(2~9%ga3)7OX>(*0Rx2`z1LJM0bM+_n}dE5NqiZ(lLK1f&1g@_`ppozdzb1HQWYKi=UQscWK(i+^DK{*RNsCQ1-vJLnwxeS+Lp~Zm=p{(<``xxI*%SA*W-C>%+~H1t_s<C!s+#CpEYRM<wVt!Y@hQ(WvP?F`4xH*Qhtf?jL>z!zoTK084cI{}$qyKY~7OJgcx6qkFj7BoT#$UWHS;0UDY}5Q%flZQ^72KejR*EtlO3v7v~nm6i`aVkCb|W4oxKRk(=S*F<&Zaw4sYz!Pr{;XYin=Y7IG_`W<biPKGF`x;>7zz>G}a6+r83BdG>a>)UpTCsO-y37!Wa;1y(+9<I28N8*Pn5acVVomz@&%mtf=D5Eb6zFriD1`-`O!#xbF>*0+4VGXRVdK<pN2Sn8N4E`v;_+50t>uPAz%aiN^sud6nR=(%b$V)Dv=v<Bos?{pa@3|{f;B+yRA?}hK+TkHx)KZcDa@(jtJI}v4OxBeKcm&0tJtx)A-+xQO%oxRBt`qZ5WTA_=yP(WQm=&js(lGRiYz*qA`u9haP`X9%<cieJxs_UM9lnTbl1oiC7lv8Ad@2b5<ynsW*uJKfu(5Hd~UatDG_&q)<sBjzwg#zvow|$!Jt((B)_Svvi0Sp3HWkYR}sS!wvfU;5@~{Y=KU14IckM6y~2z3%kJ{iG`uTlI_SoV)#@NoWGmU)RvKI=-tv99!*oZ`Mp*mbq>)vGE=mUYYbV@Y)M;VgRD>oKpXw}}gb2D(k9hS(CQ@`G5YlmIV`~2I97`bN<;?5+9sJ}JnkReSu);$v#%5F%qp!^3g1QPa!L(ett#u!j-=<EV-H>LIY19{Pj#khE=%Jbtge}KK`k-1_$zK-ndJAkX8b}D3f_Y_$NLuu-MB&4OCnC?aPyzH1N1>Kc0xQ^p>7|hD1_)4dry9tUuxYKla@<!l)Z{pa=)1wQBT3xiHW$V~6aJziFs=6FS^KX6!y;#|D54^wxbS*f7`b0~c1<^pe)c8m6Xx{IQVoSKbsspAd^jb|1@w3As}{^YIIP~a9Bn8qM*Vst)YI0~to@m)aP-H{{MJQxt!G|?6a5bF>LuuSz6HAQ5~rF>(Qa2#eIosd{i2^zq2|7G)edS5@et5gRa0$tq<6A}_U~C6P<d^|=Q<+yA53oCa*3HU0_s@o76^;9vG#B~0tZC+cJXBa&Ni0Z@Yjm06#D2vJg8cfOVl4tm&zc0w*|Fwo6**q5PA`IMKL|FxR>dx#AiX55HCEEUNYc<Y$_kOi=xtm#wqLICRp>6&MI{+6HGa<uK9{J6o4352qrAQMy0{4H}v56<F4C*X&2`(Aagw3DRDzKLLQg#@7Jpxw!3znt)+|%Rdm@-RD;>nk81<%R!<l8q~h9>xWgYtSnqu2)W<MF8GnyBCgMgzAE3zzOql=~;8YQ|s5qi!Jw|y!A!}Hv&;v2)eEw?>%$X-4>@Wk@c<V#PF~MSUAZe;iB#mnXu)eUJ4IXl{>NNoUZj#viCSh%Y6xm%(d%0)wS5=Y#L6@E8@joeiu2hUR{hr0}!i+;K+pNQDF{o!QOfYaNR2LvP99dVK^4@Y<)3QCU!<=!st{`A!0&8*MLSCy@??*8(R7p_J(+e;=F+|YO64Ub7(T?q8#QnU^sk7^WghuO?c<8=m2S-iMiR**m(3!6~!PLU7gcp21UHA8rN%F|!r!8Bj8ai5zH@#@mQLkwU&?yIo*yzL_xSfD0a(H58PU1;iN-WT;c_M95hr(ZxsNd&=89g7iXiz>xRk?nSpG}6bjelGd?NyGp5#{u0DBS5sTP^y3K1!oroj_|jyL*Bv!s#eyIN<vOK&R1ugV(Uk3u5BY(7Z3~>ch*A>=;9o&C5u>N22;<ea!<)`{mrZ;a(1xjj62Q31>dmGId5~S*3tB>*$({2Cagx<_;nHpEO9xWl$Ym3(IITg^)-bU^9QUBE*_`N;~gZB6Ll=mt|K4^2W55QvENX8GmP}4wgL2JKEehSq==d(?x`Mz;M<z+{+<I)KwEJ$n=gx<3ZoN7(tm&#VqTwS3C<9+(p?0ZL~8uk;SmX$4`|2<Ok$lB%vS0RW-94&bH1SRx3y1eCQ+u9$jy`rR7TdqgZ?$otQ27Ox;V6`P~@Ai&gVQonysoYb@&A5fl_Vn3Hp-C`4KE{G6mzcT>S|Nmw(3$6CKCX%%2DdHLG(irCPCsD*NF1H0VDU(J7&;Ogjch9mAXk*Va9dkitZNRtk1FWT7oLX0paM7iAX9NnI@S4|}k2sIe?AFD6S@F*n$#w%t~j+gAZL?{&ssFPr|p6$F4zttuT%YQt^PgW{;tR8`&C4%Fk6_=4<Ts*th!@!uwd#+v{0Hf;Y%O&L7!-2ls=VGC=nlB%fZShqFya{ZtEWK3Z38nQ$lwRHP1Xn41&YB`Ado!jcw?9BBp&2Mjm~wdYDiB0go3;cXT;~1yQvneJu>u2(mRLQ%)}G8Q{zaNRNMK7*CN2_AlQABFrC3v$b1|3HPEP`0Cgy7RA&sFKM8WiwdkLX{*ZpSI{W~*$K}B^gFdxxt+#t6#H)gpL`;<)^cmH5Ubq~;rI<TwLT|$0fgiG-p3&b&&P$1nnq)D<36)sgm58eRoksVH67{zC_pc*;%Zllhm^~oncB~~!jp}O&k!500;;e@|(Qa_~Y#!keHGR^8k221S_%1k>ZR(P~-1X$%m-ny`MHBO}`UvWPQHy8ggS9lcn6c^p}ZH^;hyZ_x?QG+OH(O9CAqYYZ9o#Pd2@~zkAJYO^lU&`i7M8bN109QhxU9}T!iD6ss?E_gm)zlmJjrC8X`T9w4$^)uVs|Ie_=faty2uhsvEo#MrysC|xW#*Gy9icsTm1?N|DP==|B*btA!6{5oDM|IR02E*U=YhvpvnDp%t4UaQ1r2cE6Q*C+%2VO+H;rhFU_4dO79}aA>%-HE)j2$>WdO`0#S{yC@bbG<4lS#dAxG5&*+>^1OvMUrgfr|OW^ob^AoUZ2BL^FQ%kHTTqh|8UZAeq5Xb<hoLYn*LVhw-N!^e*?HtNABpKc%LKG<Q9u`^G@MJawy@H6*q93)945`Z76xkiBKI$Hgb@&-@eh?J3tQXNBJ@e1yJ2irrm+E$lDYhs)pY;Y7Sp$uF<A&9f3?6rMxvT^}D9^6zrIc)}Q>mO48wv<zS6b<ORjxvJHYg^sb!t?pcd9<HmSU)%4#?s=bbz2Kl{tJP%U%d353^!zdeQ)p;y2#QmN0D2?*GoOFz7Zqw3s3acMyK>KfHvrI=$9hN{g5m$d<}rI{W>R!yhZSPIUZh)(v((UMQaMT`18>y6})UhQo>dz8A*>J>xelq<{Ps_X#tnGZ~7oJi}pW41HB4d>kK|r{T#uctJ?1lIjl9n97uERAaYtImmnQA(n;qZT2PU4vhSiwqzszCLd4Bb2pZ_z-}Eg2fYL%*BBo}eXtxwm*T8wvBYd3I6+zT!aC~P*#0?-@d%bE-2_r<?kKt@xTAs(uYLAHK%}S_{tlpcKbXS`aH%8PAkI&RhP|*55w`WEyFPl>qIHpm9r)~y_gAL-=0~47b?j93=YfmQG6)u+`IUbGB92KC^w*}P-DffsCZAjEg;T=ekIaCTyzMgXu{5aB7e{2_o(vYs9v?RLN>V+Z&h)W*>tEWJFe#bhILb59%E2Sx}4xNe)-2oe)MoiMt;5&gdokO(i@Di+xoqiSD{0hcwG`G;K4TdaYk#2|8K6}s&i<T$UpOb_t`wi_PzCUV-I9i~n%IU*^E(m)dQrvf}O*gcWBrL~H>1U7=sx`o~^l$6&RQ%n0_>yxqG`8sbZw=Z<hrq)e9r>8RDR@}4^0^@+z%VM-pv`<8018;+^4sV9ja~3CJvWW}s>5KFwuF&sc!R&B=B1m$loGQs4Auwx2>!odxIUpEedTuRIv}|`H82AH(dK#yqRjJF_A;27Y`n0zb@c?Q?n3~q7y}r7sRg(r`V}UqpiFExy79dZJZ9RzADL2spj!VeoJP#=PeR6su8T+*J5@#_Zs(!wZ3YN~plMrbK>nNu;fti!x|d<~?<x%TDnI|7qt!w3&Gn$dz!WONMFn^ACN*mD1s_KeQK1hU4<|=A@xY;tk@_;FljCpE+JmWJyA16Q1{s)FA|sL+V2Hr6N_Ya+XeQ(UH@FHqb73RTXyyvC_pOt_X1%J0BIiyda<2f19%_RU3>vJ5g5!<1?B^;lLa!7^5)uHNHlP>G*a>mjF$1a1JMffky(NaQcz+3g&XENfwb6sdRL;n!bsd-;hkRXYL8CU#>$LNjj8T&GMFV<f)k*}%d_d5p3P9Xym;3mr0@YZTBkmdVs6#w>;^ioI-!e<EU!vkp2mAkVSsr1Bpk#nt1LlfSl$@*2jl`qfVw@xev>28XafTf0{gthKTOgE}ba%RdiEn8=jI2bmfkb)*^?pH2_cFYq^%_R1EU|b$Bq&I{c**pgt?2hk8Gltxtz!}*g<oj~X-xt>1#JbW_t#qpAsBaX@GJ5~Pp!gdcDVIRLbU1Iub^*4-dO|=a`NwW-NI?|E!976OI+c31_*%8F3Tg&N2qdsAa;lFg>aRgqN&{QsWdPbv#0%pcGu&{pKm}u*wz{Eoy%G}8Ufq8L|`eH5e>p&igx89LrNZ`@5g|`Yzg$SH`*RZ{Fo|t53(5Ml|XW?s4vtw1IS)B1?vvMi-OQ*K_Ur$#1?+3B=y%vU@1K(<=1%$By~p)B~B2AJWcf>^d%ijA>vA%dWTnB@UCv3o?l9+v31!Qkpr*3eVrda`SblpOYz@QNLj2;4af79*K)5e#VAE>Wey`B1fbgdt4RhhW6yZzfV`?L?*p^T3KDi1)R8(MXTXOa*0scu&`MzhLjh;NEx9pSw9;FJqU}7Nneh?(ClY3|ehps_1bXgX8l2t<F)1j(YrwH)qvJ}e@2{XX<8jRK<Rec<(4aT0Zmjro{7*oEiTYkJNODJL&%)^c$howz83CiYew^2}Hkm0`B$VNH9tVsj7OUJD<DJuv$m;RhxC|T|0lgl+z@bp6JA(Po^16f+JD!(@(lBDDpapE~yLr#g|BymQurj85nrsOa@r1pXAi;%nx)N8tc~7|3x-we^%<_wLB5)Xnc%ewl9CdWIt!YieUY>FWF8dks$^NDGua_ofLWm6nSUy#aQg@wx0k)EU4E1yW!DL|K1fJ|69%kJ`)3GZ_B~`GZa#^XMWHa~fVN@2GHucR$L9^Y+&soEah1sGW_W&-S-ATgG7^=c)r5*z<6%{|g!cJf{dK1lv<_@1Ek^Rti;!*xWa1s3Ph=F-<+^o~%0Ohz6q86GHr(`LuN@9K|@Vqr*$Ih5+T_1R8iMo4bAS7WWl3kJ!wczR8cZLoy4YNSaKryL*@|B_tN62!6y_`XxVW|gpb!RIdL=1buJiPHkJFc@;UIV8H0Z=_$KpcPgWn@5|QE@gSF@!^A-QNI`ghwx#(;JMkCi#p1^cL;{oA}xFqF$kq{k?PGH^JoKvNfsU@>S%sGly$mCVbqS;>MsZM{XuHfbQA%n^SJY^&<O5V!1ylpN&lLSXN{tkD^DFicH9gGU0XOi|IcPPFc9v$cIEbT{cM-?`EZ0Z)7nUt$e`s!0#%HilV*X#;I(32>(L>a@O@jHgvMhh~J2?zjRR?ByIUaJ<GuFB`_Bo5`C89>$Ta;Q^CGREzKf%X#2ycI8&XCmk|v<t1XRNyh1^_s}>O57oPP8=9~=&5*!qoj>1bFtC5TGu|o=U^5q?g$LA}~(1eiITq=sn%ETFPVN>q<(efeHefX+e6a6uP-CL0_k^VJn=8B6TM%ZlCw!Bka!mKwWd@QKR1JbmzB>DYwtakfazC`#7OmQd|>twzMfO#VNGD}~SX>UzR3StQU%4BokR`1vJh_ubvYuhur`o7s_Uvp+XVnP<-HYE&-cx<M=w(!WzKIBVsTXxIDwaXbY=|GfM0*a~zteO$KyQW1k$?==TB_y+q0wN%ff!p%Y^<$PcCIky;#bqK`7kqG|XJt!^p(*c0RlvYJ6C6e{P}Eq`;1|T$xN9heSU%tL+Y-Dft8A2YX?|!jE8D<8x~l$)kbg*AnHf0ogD)pKzg@KTp<V~gUT!^%mHJJ7q3*u5U7@mXiIh_GGTTRg%f?sMVjZ=gxOq~AZ-yi>{r*>%WbY!sW+MTQ0#ds{NBk{YK)<6}Z8(72r)+UZl*2gDtRH!eYe!|fh}{6_Nfr-H?iRpVknd_3>z1vKgw-rUei^JofpIZ)AZfUcX0Wn9W#NK@fooEv8B^;b+A5tK2*#+9#~b~0PtCc6Y)T(9rsuDWHQV(WV^UI2eZ_5CjV%PM#*tO2{j}F)SYsGx$}~LM=};04Cu;Ii4^zbrJT-!F4m3(c58TrJP@3_Sl&Ntc>eWhzaFm1zmcP3EzNGYzkbL4xLdI|E95+L_&VsGS$QJK#Z4EnnLCV)YHW@jn|NK8>d@1z1;8U0YQJ2Myj||!+6v<^~F*9L#kni>9(;t;MZWwqvdgbsX$C~^51{8s!-&&)Z6J{s?D>a^JP$~g&ja+bSRzrwivx{BAabj&l!z0j65I9Sj1ZP9DSV+bb`6*@&%(M>j(TNtG?R>>P(${J98TNA4`-^VLX>p`RQ_pP^wduC;fNqZ;DN|k6nKVCQw!)8QCGxb>+nG@%Lm-<<NSSdOA+Hq?!Of^~ZZ;k-v5@*`k_uc^-B7>H0W!T58^e6{OlyENygEMBPh&)8m5!~CBxOXKa2)|5r$m+v9&`jb2i^@HFbUV=WC#(3DaFeyQz3bmd2y}t^&GZ&hsc=){!xm-^s|C9OjNs2nh5T04r#C6!ItA_)_|@i!hp3S5T|b8$O#(r0XEoaW&aFXofnvk6#VUzDcn2_ZiEk+>p`R|)=O52eJb|P2QX5M8T}8zl=3=`wH_+Fsj7q-Fh>VVq?hV{oRXG29=G8U6raUApGGh#a*_Nv+N@K35bV!>up}I&|Ia&ZxqPq)m6mN_A`&suIo@C~)B-Qn(u{%OR*d`Jsm+E3YKh(0K<RD?#tg*~AyYxP7)SM~p^JfUCf$YN3Ai}PQXgl%dD42)d;dM;{Q#5<d`6twwXe8gy_sBl)0fyqrS9Z0ge1vd@~x~`I`W$VpU$9$4$Y}sjcUeQW%i;6iKdrIR)thTUpWo=gH@E53U?V2gdfPTf5yXbIU;Mh^?_x}016bB8i~O8-Z$Y1j~YMEU%*R-;cz@sxK^bUd<-=o8E{lzD?u7il3KA+C?h-Z?)N-2X(cqawng%@YF2S-bfgo!#LJ%dF?L?&iWKyGp^KaeAI;wL>^s%e12f4!*%g$#mGlz<y!hrY8cyW=dKOY2U?^|i>sFOJ;C`XzygSqB@?;E(v+m{8#|@qvym0Sj)c~wGS?kb;`syMHM+|Gnc~F7`Z4*Wc+-JTlbA~+LNff2J83La7XVl?N!rJfTX!jy;OEuh{J*a^f;kHY9c6N74xk(e*7y3G|A`1`>EY{)N<t+HW&JGyqJy#WST%Y8?s;FnQ2{XE9S1>=%DdpcEH&8vAhtXqYmjrM;YU1r$x00`<2I%omul?c3uFo?TBX4hss76^D0neI3!vTE`#bG#Qc!1mP{vtRAX!|*ni;o%kjmc&0zR?g~+N6I#S6b_dbEuCbwK%rhn)_C*rijnNT1jD1urB_mAR>h@7+AA6iuks|PcgzI--H-7s`*eNJjdf5fPSsClE>KFM`mBfeRR#~2Z%1^AE-ixDkz^Xl-sEC1Gtt5B&W@8Z3Y07@*~K{p|#1R%`0zXoc(!~vWGh`1Mf;x73L_vYN58#7B>QdUXJE87DZGB%2j!t2@`675}TjIi|I9@<5=Ikstq)+w|&ezC-wbe=x4^l?W?8xPE%K-HHy@Y0*Z)ZlyT_Y0hFPxpulXBipomUMb8Rltb}}5imsQH#&J}WT&H=ZPuN@o@PLdsVmBy12Uu9NX^DQ3(EB9j5QK{-N&#T<xw~t}f=LPm$5BX6JA>Vba0R8}!W$JW0|(7bS}p2)#rG5z1Kij$j7E|fAUDLbAT+}#i-|*|R7JP6rH_t;;S!<z0-B6M!ic6<rqrW2Lw`%`_1L7vDs4-D3so2!Fd$?Fkr=C6VRk*8^VVio*rQ_GlQ>QJBM2k$IWMLM;3&)}#1(^h>Hfwx5EHXbOA{b)t^;9h2OyF(?5YovRaBHfwjH@xbhjjc8GYOlL78{Zq)GifUjh}gOrwUtlm8|nzf_sL1}J<05#1*IA}SWr(3he@!UEL|+6bY<^#tN<nPg~)q}J%zF%}OzLJS|+gwOXP>^{aKV_ixN)5O!b#r?}-vx=2y1ALxJ(>_r;^etZEXVFN>&7l}T4`!1<^Ja&B!ASU(u`ey8S1i^U*i}pJsUeAClS)@w?3lB+chMyZ!wER{JM5LESJXb&@U{&8A-Jr;k;CHz9pbu7auzHZr22aP?uo!A)jDO!in<616DCldui9ptykSqqEUY>-_N!7*48~yn*Pl62M~<>fMUc@xiQw~fuSz_9B@GaG+5aLWuhmuB6d#{&(TVqgw2+O{W!g>7;X}Uinm4KeNy@tpHrBD+xJ^GJ-BJ*?kSgzh${ev>upuJS1@z##f3R1%(PMW?Eq+f0lz|&D+dbgmiby-NWa1$ejx<GoQBfkzpb7TXL7d!_LS!R>HpEQ~3#!JGk-VH1-!NgE3!tM3H@k`l9=5RNZ=zU;t#%6MQ%=^qKC8Hduc0M*QP5n&PH1AZkWldB0Zp$?N$oAFS0ZoD=6!k}%J@9x5A+8cHWSm^upZ@=Rs~;NnPvgte?Ml?-s@Tt>Y%y+km|4z?ig}BXe1R{c+l&U;obqLab#mIt$DIa=jXRM_bc3WnihR{pNORpbGKUE`9#<S04B%~56&+AY~hFDf}Ppb7RmrasT)tYJjxDshdViqv9JKWAb{r>3h9wlvyEF#sz)@??r4>e-dhg=k?9P|DhvYC`1Q9ruKgOgUc;v_uHoI&)H$RqM$wzJaz9f{J9X{Fx<FeqyLt@VEZU?u{qq@68}m|?K+<Dufxk%jYFQyN_9$tv2?|a43MKpk>XQH)Kk#sBIut_{F4a&r90UCrloJhvG)0|K$X2{Vp>@Y4ZP(P@Pw}qnkDV1P=PhMQDW#M{ZZ-mt`hLUW@Se$OssXJ5u>rciPCc3>(dl$1tWHLdNHW6W<Hfpn>$9@!#!8Xay=4RiGi9iR)?yvhiry^Le^ZKr;qzHg9073wav@0{-rR)-<joBI)4diwGDiPY^FK^|Dl5UKMkITl$5Zh{4+alkNtB4=RmMJ*X3IA9mg@7lIMF1d7YAf*J{IwlnfbAZ9?T-T6vfCFq+;<zO$$`Z>25MhLs23LOM0+~uy6y+14WsL9^6+Eqku?k&}iIJ3^KMrhfk>y#&*P8N?c<@1rmtzBt{Su3L1(=vcNNurb83DEKR(SVJ?%cC{ad4bS`8%(n%{oawi>@WrZRsk}Rnu$Ra1!oTf;cqI>!o5(9;r?&A+jX|}_>0q+7GVst4ouqgy&w<E(i9mQ!S*W#5<vgqDYB(A94e|x-<2mn(Q5fO2moXEQ*f5fZC&__mE2WN&rnudYWj}sEEDgNqQS8}3w$VZr>D0N_ArWh&`!(f5~a-oAI-J>H12ak|ODPkdvgN&6hiGhxcTj#H^N>(M%%I@iYcj{RW^Z#!DqQ}G5mo>w64Ou(aH=VMD6l&iJ88T?lP|;`~3=}~cO51EWJUF_WU}#ia+G*#$tK7YH{Rxr*fn2jWDh}}HZ<w9%V*3-m*Qad6AD2{0D$lvM&0p*^tE_9!4Ffeo!SMYWD7|TJgyIHU4;97WIEI{LGA42I@TiD5HZCwWWF+9h0Oq2WrFpKQrZufjvwVGAR%JQ<SWUxkn60hse0{IA`n5w2Uw^f_UK-a})n7kJn~)0-6O)Jl=Hd{smYG*>P;kf%jtmTbcXl=jX<%GnU_$PpvA{-ma^&6JR8@{^5iq7nrB<+nOdz}Rb@^o>A~K*%hITlR$?#M{Xy>v@hR6qGiEtn_W_UYY=&~~Dx7v?4)g)$wI5(uw!aoKbK=&0uAcFT^@O(pHr$ANE!1uXJ5I&U${tln}$~__Azytkns}D#i!JF_fxix^4J2!PDAt~6P_ca}1f^7%+cb$VOb)!m{`YZVGwR*66`^*iU9dr*B;Fuh1<?h{s@KID~(7-StloP%d&eUN5w;f9c@C*R@fXD#4h^P)U%#*Ezfi74whWxQVD=2E#we@&B+a8a{gJ}qx11z1sN+T5)S5d)dOy-O5FU(s@0;bFmP)0T-OHg(|Spi~QL{W;7WpL6oGEvbY)+*TMGUW+UydbBXLXf7I6=d*<C@FS8TvU8x^oU}_EHoi<x;T6gNh)F^(gFiSD1s6rO`D024;|B26Ou|y7f7_U3l%e-oTTOB$(%kHY7r4aL`R5B2nr4bhjt;kG(MYl5r9z=?Xq!W!y{p&K%jzSfr~~06wYbPxL}-ugGu~=F$!!Evosl_1WAbl@`)IS!!m|MET2y{5(-8x$P`i7)LN6^bh^yr;SvQHBl+-wBqhlMMxoHukg$}A!V(0EQ54zLIjjD<K5JIb<f*bJ!(=vb+u9uJ@aB#U>2j#K*R%T{he8{g7q7N2d|C2Te;cOD&uYcHYgM}LL1p1FcUV2$=TFxDMl*sOupEa~?zf{RimW-Kg}HCgl^vo?#8z^an52}8P9zGkk)1qvkUUb<i9|{yDjAbV8p(%p5+a5$95yg8Brys}7Sep8j4{Tz*{o>Te(P=<lY!C;TO~v?m>u5vGv;Q{En9G~cN&?`2`CCVAe{r#L;@m|4<XiwX1b8++;)jvm*ldO42X18@V$2~+jNjR^g`x}7mf=>bG&UCDn(Hg^MB<~pL@;_w*FI<X7e_jO1T|3^o0$6|I-IuFI@QlPFuzMl(T%H<5q`|KOJg&pIR;4rSe~^oa6RfyRD$>{#I@0w0ZYw_0sWcUykz}a#gu@u-&QWe`d=0zJ*Z#J@4{cb-()R9T4Zux7!bIl{<tBKd!z$EUozMZ@l|=DGEBSd>{1c!F7JFo<3F0r{5Iibg55$rnDbq*RX=suiFY*?_X_I^~2Ww-g#HAwc>^q=i}G;?Q87K4SV;M-?|Ui{qdWH-y6=gS3>xzz7@aUR#+*!L(h&3D=W3_nntLpvM+f3M~EFeR!#W6{~xk;Fd|D&C{Cor7$ssLR+LGBP0a#|h>Zm%OchMPZe?fK4yyJu?`keo2i?8m2die*(AjdjXqhD#Iy1QIUVu)AeYoJ*kTC_Y;bQbuut|aeq9mv^x+iY{AV2`4KmZgLl!yfKfG`w^(lE;Nek4Ihk4e+RN#f=JnGh9&Xa;5wGei=C08u~)NQyQ9>G+Dg40i>cOU4u90))?OK^e<a9KINk#CIWwrjCCJpm^FV)<)Kt+XL?|2&*+KP3FDTN%mjqG_ax{N2npf>yYR|II10{I+_l;dT`ThI5u=)K5Nbi)C@*zdM`T)`Vx6;-{gofyYB2gw2Z`}VqV_;b#Bh`4q7%aHt)zfB))nEQVbK0-y00GuLx4~lO>s%Aam>XC<GR?a%X{Qtv0;wgB6$gqqf#wy0V9`lui>NC0=))y3+Ma<fk1V5s2R|0up!bbkI3+oGehPE?K^{+u;9!e7g?NWw}Q`dm)i}R}4g~DFzqsEbfE8iIvXBTVAI_)k3P4cI}e#g8=N{B6wed8Qh2@{8v{6GU*8R{%;_E#@Q#7(nC?Z$n0Fj=D16Rs?F1qxz|I7*<ll}sG?+QdzD*<X?S`SYSs9Ol*#cpw*7APMpbO+SusJsIDc$H$@6Lv7mHdB$V%ehz12Z!>IueM4!B-dK>@>745LC%_G^o88yZ$5Rlr`04smEJnEC}Hz{AvM%In$*K^mm5u4<#Ezp?Xdb*9yIGgUQ|Vmn@@f{z@k#Hu3#jq<6se)R@@1QzNGCF~R01dSyCm9G76bZKj{dV9J+&v(UoiB7EBReUEr(qR+0<J4Dvpa}2OQbPtsw)SOfakve#X2w>!Qx1mX*Ib_0Qw{?Vt~piSI5N2}?pEW&PTgVb$cL9CbJZXCexPBfN#*6h{}R$hu}ez=6_0ki^h7E&i1y4Twr?O=%vxWYj}hxrfVibqBq*Kp7&frU-5O*j9FdRss4<nqMlcxM$m<MMn1-xu6dbnSpc6lS4X?<PqhcqBJDS~#T)+2Me!KefX99MhKc8K+{Vqu1qG;bN88`iHQxfBmzz{*<>Wu>nZ?#-yE*-3Mo=+XY2`8Umg&^4zG*O>aam`HVafTN^Uj3iv5YTg-!Aw%uQZ$#D$RZK{Y;Xn(DqBW?Vrg1NZ0tT@yEit<mo8L>25Kn*CME6}@98~DqW8XT{)-ga(+QOR$Ip&~L%|#a1fQvZ|LB2rbt&k*%=U6io10WHCe4}sb0mpVa+VnaU5~tX?cEB;Z8Tn)*~lqtNyrC{h05IuQS2AKXK@^6*GiU0yYoASrA?1g^7E{gr?2?!7e}d(Jg~^N{bpP?-B#Q@3b%ZgBHlK1E<{SJ_m5gA)n;mv^a7PrVH*HL6wrAqB=OB_vrOVC!@Pc2?DVv#nsKj7qixlXAvbbHn~^$9s51Mc@*ixg1D6=BR%o2w49iXQ%Yo3Fu@he*+Lp6`IHeMh{>9~La5RN^DC0DaCcyT(VIog8H+3*B12%w!hC*&Kn0a1qjnVy6X53OjoeddD{y>PUQaEBah9tyr%6Dq}Ib~MK=G0NGoli}>1+`G?OSX8>5G4Y8qzU+_2w-kxV9=+@5D2`vIm&x2u|lh)1?Aolp_FiO(oo|G2Mi=nfh!+?O>k$3)c`ZML}p6GhumUCUqgGT*4|6j4QdBaSIWz+PjMzTXZNogpmzzpy5twsi+IbA6NPP*p~|DkDs6o=BhmVbC2rQuS(z5y4r?pGYwl(1G+=VanclH&@}FE!%9?d_F%hQzxvZZ>nPcYA7L|f160{mS2(dvz38N?%<D`o(g|T8n-YXu(XicuG&n*C_DW_ECR(Ebs{FX}hp=x4E>lmQUf`wyqv3L6dD-)250wxv$To*&Jup|P>Wa$^=AOd<&`al{0D(*2%H1yvx_fGE>BM8xERDYF6RsNn|)yl1Jzb1gP4ZeEEMpXH0=R-GCmI%={IH)Yd_kxdSij7;ouHnmt^zrmNWs(NKt8(u1e)q!`c)QhF{|)dDvtJux!2P3gU&)K2SB5P4Fk&{?&_*=+TSS+VRvTyWi%1Bw)7&hDQybV;q#0ej?)_J8wSW`P)^!{oXn;-x+;0#r?LtZj+Oo5Rt0_NJ{%vHQ{PA8TYHIHnQE9$oh>M-C6QbTNHD|tvJ%y4S+A?#5Ea@kmv0>1!`LBVS6|O2v>fdHr*Z&XD+|L?0OpYSthN-T*Yn`W8$OP&t)_O*kx+NCaV@|4<J6&uLAACDr9?3u7l_MMiZ&h{h_@~RURqmOg-5fFXz5&4r(0Ykv#+?M8CRkX`tt8eUBVQ2?FJK@~7E9M5A+@+n%qNzgxC3~9(dmRX?5%bcHCr+(OlIr$Mv_!WHtM@hK}^tVT~?Y#PA=#-jk6vXNh0BvAL5Lj+4brWE_-h#JCga5%zSc9*(D1PZW-hiu-(R<nw}@}Pde{ZV@+<4vOy=3&@VTF$jxi}JMzWrww%@WLQJz6EMfGJx>SET&0T+`zxWye9aJ1pjpUO$uEMH#uw_g6n#hj>{hB5k$7u`{(*%!MP})t{Y>Jw|ymR_aMiC6Ur}+%Oj8|l8GuM9s6pTK2)2FKx$rjNlrDugRGIY#uaJttlt)X8$HUIGgh7O(1jeZ4+MM6^UO1$M^#Bj3Bo=5u+lY~#l9`0|m=VRbgY2IKN+?4MRVPxmrp_q%t8WkCDDl1?l^AJ1(!<Ai6XK*}hnALVg!~(fQTHV<Kl?(jBBG_BmOKdq{DMV!D<0)<wQyy)ev}B2S2gg9sn$)kch4o<E>{0pLL+vc0&5#*ai>fXzyL1E?bD{UIEK?!>-5o_;7)J&V@zB?uiL;p2`-r^cJGbHCkHmsQmuE?gwvKh)%|l>iily!4LrPpDh-ya<IxTJxh|FT6o854SN4@m2mvV&z(iWDW(OH|Rw9_qrK4ar#W)iYGWcXrN(KwBA_878&tvNYgMJ7QDNP>J^9+!ji*4sF~;z8<aV9UUYLlVUHaH~*~irX6|SivuTO@1dU`563S7x<(ca!oRui=K6I4Ap6wq1&KRU@Fz7Bg(Qk%@Z{*81#=lG-_J849DQ~>WYw7lu@V~E|MuPNvj6iLR$>_h7yus;w&ThhRWBH8{!ShQoRVu1hAhKmM`u}ZJzpDALfNaoMAJS&EsxXbTf=KFwg~22uXMS6Dvq>0+Fv)ktH@dC*C9sL0cl}7R>+G;~GF&Ue?ecmQe@wz-!EfyZ&}^>8+Kk%fqZA)0TOig0aSc!EZOoV?_{;r9bx?N*<^vM<}3uD>yD}GXc=dsXlv^oEP+k05NPhM5M@~2f_+L#?Ugi;$rNVzMBJXBZhrO)X3DbXm~A>Sec7M71Qb7+z{;YPeU)Wf9v3hmPfG!j{nR<;iGw92(N(I@&Bbs=nv>q0lKNkj)t7O%B44->@4LwBb8><ijPN<ifDT*hUvYE9KDWZ^Rm*S@F3bNGPvG`lIBbfErz;W554}cR6Iu0<hmH$D_R7b2c?l63cxp?`#L*O@3DW-{Hs)=tb=Pzu8E-9qT8tRwO{ivQ+i2h%}XAX-eMqFr({$yytxC$<U&58gS$`wRgjG^j1!IHO%{fK0Jix)-H*Mf;Z>;<EiZ&Me{w*W?RgOXBhzSF2&_bP2;_Q0aNUvx+KQ?6>PKk8#-%@y4JrDKY29O4$wQX88{lLkt1+aNy2^i31=N#3{_0HJ1j0fq*P|fV`%$lbd&wii<ykdP#4eaaQ&9Pr1-V&SEQ3$^KdN+p(KK@Kse=R24Nem>;&dS(rOnlozDG*~fQ9bzZ_Lj#*GRu2I6NyeasT~;C3$Dh_GtMSr4678UOih3eii#GX18t8?%exa66<8SmQV~|^9jS@#Sglgqsn(@wt_H;gcC2Bi=`28#((Df(;{G~N5!7b3I!V`;&2btkZdpk8{aatcQJz1!n(_RKU%QWcUz06Ld^x0`f5v0XlHpS3H$RopV*1qysXQYY+|S!VX*aVv*W8aVa<AndE2cm#pClJiJN*S=SI_{-T**<_?Oopw;Sup9I_*UcUDMasFo%_L3tJtm+7S|i;g@_YYY!xcV}$xmHO;Ayt<T>fojRw(iX(-Xo)2<TqUOV%bIF&$<^2%6f;*PPnqlqo05VbI&7{K+^&`p<C@hP5#j>xUZpU{A4tzOVt{dS#OfA{cFrbSE`r-dU=Odif?Cr+Ypi+hd@K*asC^lye;LnB?e-BkWWEKcH6QMUBXeH3Lo4dCMPV3=6H5SvqbQkm#i5M`1UOU2lm2qFcKGw5_0D~Qw=yS`-dlGmSiG=?7EPTLA?De(>g_oxl~FM#uV$A#iKyYU?vZ&U;69b*Cu=L!czGqUgzvstL33YOFRh}cAi7{H;G<;2hF%yq>b?RYDw`U);!Wby9)E8e?p`ne{UW-pTX)Jlcf(C7SXWoqY*i&~b*ER=Xm6^-*y79Q4lW49*m?R34u!T~mo>FfttyTA?gThO&M7U$_>Tz$;9yC1P>2Pb)j%d$E13NkIvL3e2W2mOtlZG=T=CBk+j_%<%8ud1`@ul43q^2yBeU5MCMXQfb!g`nM^S%LRFkK8lxKh{;u8p^u)rjXkdhcnhKO2Xa}dN4x)4JI;~dA%#Y^YJloonbj^LFx$oza#nN8$8^&;oqV1YpM8E5D(L8Yd-^Q0WC4VRxSkZejV!&Tna@)(Q{khCb|Uz80{djQAi(x9XSw`E1grAr6p^yXH6Z&24bQG42*Vp!#4$cAb!9t5EcPwv!oAupo}oWn0w=Vc-vCz1jog|zFnEukG29$J`t8Sca=4;G#q{;^|NsUNGyxfc$$qpn+sRk7j$RKiE&zy6D(8}ZoKmmBWY=62;wP7KlXoZcPqn`jP&qp8OSHL@xDjrtCf`z>S&RuIiGvvarX0<XKpIk86^&F<M8OS+m+Q@q0Sa|_^;7lG~;JFPDHIRhiKkSQKr!k>I<WI>FD9)k(mEB7?{dC%ao9I^g4v9~6V7vpp<G-Hr=J1~S`xUSWa?$&BMWeN3m@6OR5l(vl|M)@%e4evS=z^*ABmw(208^x%&CeBWg`LuPfCQfhH`~j+rW=(ElSdf|B4LKkpnt^k}1c|HoyA6`wN<w4}F-PwG^^J*v)r{R=7A+hl&-jyFJM5~(PW=dt*|M@q#`c-RB4Sh1)ieom-j>Opf?O8HLI#a9m!ygyQEWym$f&kStS38%AsgaTTizz}sb<*P3DpE1)=%4cTQ7Vf5sTtr4uHG<h`1U>>-Tls=8JsCoXlf4yl`_YM$U5f40BM#vB-dkW1@3VVenE|VIUa?JPdtjmt(sqy%i3FL331s2(M&43={<2R#(GAxQ6E%hWba>>asBZfWsh^F7Ta%-AG`_e|ch_Th&uIZnW^*i{>~!zot2uW8gIH0&tNmbejM5KGT_spW9dn?OzxRL7HPK@1+!d&!C4)H>5P9H|993cb8>R`cW!F`n|!`<*FIjOY`*Ig((eUk|5bJh3VQ5O==t}WzKrwgH>=pLkhK&hbpIqMs!c6`vsTvNyk&Q_-Kn<i8|=_I<)>hSIsPO287rI2wP?k5e4XB9#%P^_Up2dd>lnVIpEjJ4KTE>>M$W+Db9+P?!MMaYYbM0`>QD**W8>7B&>m~uK55>hI_$%k#51FVs2dU^$Q2qVDC(uMJL#63(6&MM>I#wl58=s<UK=tGJuX0mlNV%;Wno2(a3;Vll<S9X1XFbpkb?%MJ{faI%us;kbrp6qrgs$UoA0JdFvR9o%^_!&XHBFIU=9V5~37cU1abR-qcT64-;m!UF(od&Ea2R$Y0B>usLSkcJ^{mnTsBPp-4SiOI0wHuIh!b^S*9PRE&5rS6lyI$hQZtSIWCsU7~IRb6{kza^0hv0=&5cyzq=n88{D1e4V4Df5??GD{PU_DpgX=?H}62_<G3Q<<xxe2>#Le^DM-Y3}8h)>_UGnzJEfVv^zsR{+gO#sR66#@Cg&zLjT?O6Zii36L&t3g?VhRFjG0s?X>n`$f0B$&jaU3&&d>CyP`jV-(IU7SHC{8V{7<H^|Y2gt&E7P{ltfP-`7VB(&LJ{`4R=VHo8}8N5kS81I8_uRvT8!PI&c{CVUXd9r`!lr-EsYso<IBlSF}KzW^s((97)4%Ov0!I44<wVl%jF#!X2WPL|c<wlrwBu+2@B@L1QJIwxX}Q;;SZ>j(}M(KzTOd}M;GoXHH|f^y`BP38|SI&qr>?3I%?^8y~i_N?Q~q|aDhnIfA@bhdG|{hs8oOoR?ygi!~jZ!r{zS18+RNHDjq5P8QjxFoJW@%nf<MD!Z4@f)UxrkzKQ>A09h!jwhWtaYR}{0AAb?qSRBW?+kYpa&sS+X2O^7#nJf`hkC$p%Be0aXisoND5_S8yi19EM?7TBR*puVbx>du~Ok8z=6psoYrf8JoU0a_qyjQWyYc;Y@8!c4~q`WpHoclj2s@G1h=_sWNzS-+PuZUk}KlQLqzJweDtv9re6}-$*?Q^Hgl(Tjv&?o9Fat=B&(2cdxPt&DWE~ei2e)*xR>b09ZlvunpjwTn6Nl7N`#9Qf0lC6tC*vf#CVjysSBb}rw|(8#f{ik^Ik+wh)wNB7f59AutYA{q~Oapi5ix>cT4;8yIMYw&<HkRT9IB;0Do)GwfVkD8!i}M3$bETNT09ietR|V3E{)Mh>-tr=$Ha0k<<%R@@m3#g22s5oIE_|Ud3m298TrY1*?@%V{T)(Qo<C-rh(Bb-+QCRHF$*sN@*<z)?#3g%1sO3UjA^${$`>pvo=rzcsjLrsYyANaZvu(-X6e3CNd_9s^_4pBd6B6dGS#3rQ}I_-d>p-&Yw-0w@-MOO3<MNB^O{!Cye=~_Y{5W;?2&>ENzH)thYFx6cyb0oBcSg&0q3oyn_y01>;87j`;CBI^_`v+Pu5dnVk+ZtKIM}2_yJ-mHzJZuIeb`KeJHs@By;t6(UcB6{jD;3u6-3b@o!28^Wxg0asA5e&_-I_5cAg!@E`ttJz$8^xFa+yxp9ZknC7o*Y^ygHjG*nU6Km@$Vax_5?m71ij;MUVnce@Ax`!iSh|*UFRihas6V$y`_)0g4g{-!x&wK0?A9=n2S2&Ycd^z#*-uKJcl-FixweQ37`x_LOK1Q1deQ$zf{4-&a)U4At85#}R@t_-<4sM$G*C_BICDMtLdDh`_7*JQ*HdGlB;uKrz9-Rz9o)2RUP;qdq8h)W?^7&UPPrc*`^DA9-9s6yNIzmxs$O&)TO<Te-Q@4Z-OS`hJkD^wLt#BbGke2BK&CJ(=TF>4c*lX4N&TdywsXSThXm_T)iywqQe~e-PF0v0L6jBk*NV*|_Y&Yi+Ea!K;?gSB3A(Q+!xqLMu^0h*<!8fYiK0$#naW?(LI{N>6S_Jh=*0wx)&{MLCRtac8CDNo>KwZ=8wfn0j;d<uFn|dp!-*d!qLMwiWLoX%v-9bSsvlT$tbDKm$VAJFI8_cmN1%d1o<+$|xe&D*%2tg_Y7LK2jO&~kPj9%ZXBdw_FjwrqkXWNEKz>l>eeGE)V>Rz$Hm#_v*w8D9%+NZEIeA|~_tZVyXA=v;G{=y|KBEbH6#*AW>)=U74lxN5LDE|om<*$}+*U>PqkXQRO@e>WT1vhb(&_+;kjzS{;blLurv#+a#rqe@a-^f!qEJrnSqRGMjU_prF6#dEPQfbg7Cl*+%HTRvx}wkn8obGnI^D<4&q!Zq`#eM$iDU9D(Ds@TGBtOaIyiR-)N8!nsYiBQx8c;S6++cKD;-U1&R9iMO?B@MQq|9O^_~a*IKTkA(){_uj{q)fC2mWW3HM+75c86o#WK7=Io0UG<BGo7c)|mDX+8r1lY%hGsol-4VQ`KPa>Ye6w7UIR`mFv{@hk#ggOX_W?qJj%WQ4|eN+B%V-$Gf%gT+<g$yF{`K&FJ5#%B{)2i|qZB5YtK%#9ftc-HO~;;maO?DGKWW>dfnaG~b9R|L!;i<JB9Zvhu-+6QtURlbn`C8)-?!~@a%rAppauZx|VCsF465wm?))kEMC*3tMgN61zD+zit_LMkDu%w%9?N?L@oL~?=Uf4ed?X+AP01@`Mris0zzR3UE@^CFsUL6RO0^!bT)6M*LBw-#{tpmDXuWmU%Nz%Wlq?8Cdmx@?}3{!_|$phWx6!W+n5T{{qVs{K&U5UYD#doFB{(YAn|xgF1R&PcVkw55p=#Mf(rlIq0GOyCdOcqUZ~PQ-_AiFK(7-4@c4ZG{{QZ7e-k`tRM(>eH_MUR;P;rPgZm<J$<=przG6_qheatYP{vNAqP4#QGZQ|E~`iV#bXSYkA((9m}WL1d&G_g^+oC$n1zjwUHzId@#B>IDH6}3Q^^pv6+#Ipb}Ebh5~kAwwmvhb_Py%sDW%;pibF>ND#TgW@z7IBmXEJ?|yfnLEB~QvZ$VMxS$sPgqQ_>hOn{tpHh_Rv!z@I^aZiESQ&r>i=iO55p9|{^;P{7o@Ts5HhL?qv{#qw&Sp`ZE3l3fPI~mZIWs>ovZ6O<;Qu09Y(@9nUf9K*+PM2mNfJpV@1gC}61>Qf35q78Gog)KPtV9#f+C@FZs({MNmhPU6g?}XO#yRV)w{&jKV03Z7?_QT#)ur<@fv%WrrOg{Zu=V(6pSYT1s=Z6+_5u2_jxx<uk)z_%1$UmAY})@d%4}(M8u}*lSJOLtOX4&2q%yr<1j9d$g{}pJGKn%b!ZSsXNqq6r5Csv?+Tp_I|c&CM#d29!G>E(amC;q>Em(xR3ZpFM?0kE&R6kC&3aWQrFRy<F8_I&H@>D08V^t*RrPph;_cXUnzH`L`<Z)_5Q)!8^JnYx9>Gtm{H^rka^Foa`C%C~V=hF_-h{`x-Yw$Di#A&<EKm}NhhY3H39Dx#%FwRGU)QVVUbW6h#@nQ36#19&Elc&PD(CtmMe{JXgsTS+w%XDR%8P@8l$|ab0JCepX?jT8JB`f*vbXYWN|_Exq%n|NiUS{y(>o5t1?JqcO;!0;xXFFGiA`UM>aRh@ly<s}XPn)|<;9-<FESGgoEVCu6WMhqoxZOWOnJmi2u8!Wa`tuWsi-fkU(fudJ)ym1^#;reBWXUh0M~zfF;GXV={5p#WH9US|ExPYF^H;Zg;4Nkj#(D!gw=iySOEO@Lq7ICGgwYS<|3w1m7*_1*86J##IB`V`xV2U6kPRbv>Tg8QI-ugaPZ2i-t=pxsqp-iBUz!t`at=~)A)TK_8Ux-(v;bjYZA4rnf3_;-lY(h4Jn=U#y8874?5Qt*F~DYS{K$*fV2)(ws#6S*7<!qV(ne09-La2IVn5+CZ0MJGj~m=%o(aBPDryo@P}ynNlad095Z(I9_=g+FVUP|4UgC6mX=3M^OweWClq(i$pCDCIfk@ofAGP$sOK06x`kPi6NXbp+~Cyd##(&g4nT`6#EDbA1yCd8pXH{KwILEKxrE|XoltGMST1sPH$S@;HcU2*w1V@a&|@q{CEX;_IfWLnJpct3F3wRDMT(WgfvjPq2H1=#9pSZn?@Bq#bHF_f&9nZ<yWuZdzK;4<YAFai*ZJSc5wP=_f_lF79#QV3-l&mKkqPtEPLQX=)WMGoY&LR0?Xl3&qrzI6W0ewxj1kvOH4~LKyk~5Fks6)QT)Rf=z;|_n(q7XnfP+SGpK!c8i-})CV_g5C0t=PIbA@F2(f^w+zLy#Z%M&r<Qq&<%T=Of7>YE?4UTNuJL(wq=vK>IR@`@qcg<Y9XQviPgU*po3of(Hh+d~k#`h@D{bCH6r6Sd9XBtG(gO^5D@PYeZ=#;Xhgu0chwUOIQ7(z4PSY-^5M_C71C&^@f<Du9>%-yF5HGDA_?v*0h(vE@58-@s&1RZE{-+KNJ$d8Noq^Z?Q!{+9X$S3|f$A>n0G|0Xb^Kf*(CVi+u*Kc>ObxKBB-6wqlltwUV-duI&C^C7>WTNciN%}J6Sv(&Fm!4DB#dCRoj>D^zVcJ+t(s=fP=ZOMIJYaT_ZqYQ}|NP#M;5WPS8SJYeBU^R^7eDp!~n0KBWp-2A-8vLSdS4rqIkJ*E}pQu-HTOsQ@{~@}!`}OZ-)0zNct#zZB23*sQ^d^gr%#;0oB(O$+F$`bwD+TC7-LiOH#}mo^wnpJo;5JcUCq0alBG};L8_`+QP43Cj6n}hsS(TSM69F_y1);>zH~9sNMX&BSH|Y$t=+fX;>GvyQNa*PaA3b%7kD)y+cvQ&7-nF%jH5-jxirE;@m-@qEzq4Uo?=@58et!=Si07?*d|n6*=rP(7Jy~I{)HK_s-!fw=l}`zE`(S5`Nu!y-7m&*&9$;zzlH@?){bE)aHCnQS2k`km$EAME<6VaeGTi)Ib7f=^p#{0$!dVwida(84n8y=PK{!Dpyv_2R(SabAgWvOa8#|3@mgRuo$WdJd%7PnkzFzf>ZH?IA_eQnL=mT0~XblW_a387Z;4FJHQC5R}S%qMh;9twXxO`_s<>KHuRIe;kV*ajQHGQPd&Iy#kJHeHYs3{TUgocVkJQcc~5otr9;u!{%`!zku0;)N4Q9R4yL?w#nDOwice6#5SqUPF6OiT%6`gd|a&&G3|H;wZsA!?OAF{`{@27E9lqQG+s{d&6c{SbK>7P~oc)Wx-#C+ZbFv9(7<9p1P_`OT<PB*&ZP9#KxN8Bnq1{w{yqo6X`zR8F~Id@d~ne^ofszb1dxQO~$yZPmFU&B&^s|1=sQGek&EC$k(8)#H1;mq9SOsg{LuRC#S|tXc&Wv0!+NH0AcU@Uvk8T_jvS8>R4Nf}!^xLZPxSgxOckAe))bLvqdGmLK3p`M5&Eiotc)sws(h*4Jg>T1QSYW{Ld5%fXv?#-#Hx_%;sE$-tA8>JtejbGGzu6rEv(Dc%owM!w4G%02a;av0bkm5V2;lUQ8P)*u<Dr8^c1!V2rqrEK)QM*79WuzUgN>mE;JGqy;VV}vm(1@BIlE*v-$U^szx3lcjYqUoOiuR!t2z?s!jAK*C@02Crm&5>9o@IdN099kkVOQx_~BT^ClS%DvqnG#RO@Q*D`r5iAQnmKCmWX0UzRVJLSK-LjWhwNe_>2(}CUr>{nW1M1bFN7$JH29>fN?)n2w3b8M8rW-(Do5Ph-8vM}amD~nrlMla{|A4xI+Ir*n3*Z&aaQKX=%3TfC;V<SOW|{P(DYY-$jrRK9vH~fp+J;^zPmE>k&5iI?LO>r^J@6UNQKmQOX^34z#eU)5|VN#M~GpF6x64Q%PL*E=TR!Nt;9MS)o>smAr>vV!!yd72nhsUQA9o7oL5#dIs%<J&wjpnT*9~Wm$Y9FZiDex4Sh^@R^07GX)VA)>oaVDBjGH>ogb-y$2_X^*$bz+eJZRWr`rV_ViD(&VAH>}ie_)?6j5Xhat&+^7=w!19uC;ckviJLc0)fFZ;3`%wuhl`N(*`rz-qUhQ~q>#aj0u|ioJz2fgnkow4=286H(g|h#j=3j0CAtbl2GcB<PJ$At4C><WeKi5oJxle}ZLe1Y#2;j6V<vg~j_5!PHqyeY-z4M1@P(Pu^X*HU10fJIqcyu!ymQEGG|x$P(%nnA(d1VfL3x5)k3m?c32bwj0?-kF#|9nGff^t@eoft6PV*di}iGo{QTC&>~oFagH%j7Gh`{o%VD<ea&d!^{vlAM=bDEYMYM4<u&6}kGcD7;u@xlop9jIL;Ut%2k6eKuS5~)ZJdp9QhPa<>ZfP;kt*Fc_AVvf|IHGtOSuvO)UGXzRMR<o3Y^oXRrp{0zJF2$4q{;gR<hw#7cu7?I7)r-o*z!o&W$qXLPJVe(Lbv(xCYiwjQu*MnO^or&t>hL&G;zI-&$x~rLZ)MZMxgmaf8;=DYd%#$3tjmrQcV2Tn+AQHJ=sUlu=^9-<)};bw|Qk;s2}5_V9}w4&0TAQ8t&{?5ggZcMrz2qb~_to%0vt_R?8ggb%e!+q~Fvsb}ovRR+BPs<y|&`CefPUFFTtX??3YY!;mDzGOX<uJ#@;D<pniAG?L}$#k#-<@nqwJ#h)HCEW?+)7tOGK=~Fr8Z`^G(Zi^e8A?R^)pgotaod)nlT%c>Rl)-B&A{qy-T$H4K@@+>@T&X^noCzNFalo7lo6c#@lCioF<>uW8p-bIhhaE={nb0j0G1%luuO5QBMhyw5jlqg<K67W$4j-(TG!hmZU2-(+>4u8=?AX=NN_G?cfzDm9nJ=w86l6RbbMZIB-X$CYa|=JQ}Y&dOCFGi<fR<t07Fa8jg~i7GR!8;o4WlXz00i7;O=c_EPd&71BHt;N*bZMK}(*t6g%ARqEXZyP)bHnoM1pxnxTdACjG~7T|zt6_ay>MOpK9f(0ju(dT40>X*Cq9Q{<k~X!IqJdU{vhBk5cwrMb`^1UMoOm8w5Ewgai<)&gTac7)B(!}3%4Aw2m}$!Yj9jmA*l8%+T4D+qa|Cfcce*srS3e~Bcq@8zc#Bc*vB1K&Oto<1xYv?cr^2SW>;i2lH9x0KFHc6#Vg0q9n&vEd=p00}#@eF@RkJL(};<fbS@W<G+n%F!5k+e^<i&~w1^Ow0e=Dvj)q7xyj;58>uct0&A^+VqtXOr3Zs&w2~+ZC*iE?QNe^Akk@C2O3ePV_)i55=8TC#sF-pYqK&mWwLpy-u`Hegsr?&+jZ!4XKC>Y$dJ<dqgvHP2Jl?fDgDl)l=az078y#Tf)y&ftWBW0IHAMXSAPJ!hAhfDNR#9)YKEz9$E=;HuC5|uQ=Lzj;A8{Af!&wuP<yNrm~=QTt!St=0A)zkR-2U9oaUe$nv9^AlcyopR#MBuaRu#4X{NhKO~%-mlhec?_}}@#2n<O*tb2*2egz`_p+mw9E7sQRlOP&iL?W-BkajxB!mbFKR)Td3-V%^K+~+!#mH5%aKVF(C5yGxEV9ywWho#FvS(fFv5(A-8dsv!oc9<fVfS0;`s3t$P6SK7~M0Es(cALPC&^1VizHveV0jgM1RnS(U4=~6n!9{7(?X<|uhI=aWYwhDnz@_m}P(157tY3vGI|v0e09*?@-t2cutRd0@;Z8~ZI+J}2cUX+2{(Y{|M(`8>?K5R(aYr;4d8M8s#8qCq?UeanGtD<9{2dEz%a8UR#P08v!#U0ZW1^U~v7npu{?x&-A)Y|-uv7O*M-Nw@i+L!J?!%LsN)E;6hCXP2VPJ4XaoG4Pxx%<_j*T%U(^EkS#?1;>M}gqMZ~X{Ce`PS9vzim`&`?{>M|$y$+uO;FfK5Zn#KO_Tau_`dxK4X-les20VV8~OwLNP8=W&4Q9pyPQI9vrKFL{--6CQ+LE!vJHcnN@r6_u~?Qm)dmC<y-aC!nb%f>4(pN879vLzAH3{m^24j|-qh_9~l7DYf)9FH=RW$!6zLMea|4ynjlG34;W{8_h#<W&-wr5@4)^Y4uhkJiPEI6^A8_E2Ys&G4I~l)zq5{42yd2jJg!;M9W#c(DO?4YH%{=lpK(h1CJL~LuVJR2;r(a2(3u@@Q2U4@wyJCw4j$&juyE0vLS_8(ue7si^FEsVsA>LuSo>Ww`+%&a4a5TM?vjRA`kZ78u;(>XOrd#nkgC{#%OuU@KVnqyhv##W14R<LsAtKQSgYu!X#(hj5*`Mn+i9W7({KG(XS&-uvhZd(%AsWGJ>ekGiqaeQghSJYZGwG9Png#a!Jj{;lnyc+?D4BVISd?Pdmk2t)k4XI;sG%kHyHNsED46zvJd*Jlqq9MQomU-120Z9en^b!s@i<WCqV|!d#8rTe^9*w);6)se_!&#PO_x=3h{#ce6V~+EYjs=uzue`7eo1smS-QJ?bSR|K*i~&Pi#PA<B8)L5pKk2qqCJvh|GyuE4?3zueN2(HOOHY$P#!o=fqi27YDJg-r;94=BCAvm>1lXE&P*joEe?o(5A?;<&6+^*_94+%pH^KILeT9it0{`~$5k=PhcG*fO&M>f~!UIErf2y+WS$fH=v0aY$tKoY5r0u1T^~THmh!5~k)1vhGZRks2p{(ululoHxH+2yXqdLXf!<m=@Dr8l?%yJN1Mw?VORzJe@P?WRhE1k1!H33r~THX<Cojo<xo<pW{+PK{@{uB@r9e6Z#<>hS4{oX9%0Tx<TnENM6m^fmVq8C!hy{Cgh$gl`|j|pa9bG6Y-d@gl-2|;3?PTqy_`)@n~=8_aOM&6iNXSFa+DXnbv<Fbl?#Eq#%PLxF@T>3F(L-LsxAG#^F;FX!!syS1zqDVCqDdg{w4OPRdQJynp~fZx_6?a|YyD;Us1^8F~_olI&g=RyOl-ivHDcl_xEiy2NrG%>XRLl2eA(dcH(sE_79En%pkc(yzQW`w(Bn2RIw(>7NP(wjsMjT3s@O;Vl)o_((gQk~zLfv`j<}Nd(3z{Jl}q65nDQm+wrf*vKj1oLIHjqJL7;Myy2!kOMQi`{fuBW>TJGMp{~e*;-J-g_x!2(85q1yRjxp3Zb!s#b7V`Q<aJTYr<DKR~lJZf=oJm{SN7JQYUaW0F0g5a1g~Ymas~HDO=9m8ny}SI;`{@fI@YSIJ%xs$@|`tlVZ}vn|cPykErE)lZTL;n#p+|;gmIB4m31J*dQQy{<H${a2dHJtWs%L4WiH$OgkE~Mn9+sVlsN{-!MWtFtdx$?7$%n0|+N~0^KNC)<{ZZv~pod#1L7gf1f=v<sKs0dI>4<by;tMdHdi2GHfcQji4n?WyPJcUR@wFd`Y86ye@zBYEc6w9BM|JlU<;j`)SpO^G>qppKcV*JewBgNwm8X=obquPxQ1x(U(1|flX&5yMl@!^HU?jIflVjvtocnoN`TKfB6#}ou+6}-hpQm;Bl>lCB^~@<LOLsJ(XWL6zO9U#o7&$J)#gXZ2U+VIN~{QSmo6D2g2lYj7ru0$&JJyIvM{bz&2T^TYzd?DtnMGWEEQvU{0=;>;@OQPG)b_a}pWrFgan?L}Kh6`<;vlgwf}gOrUAsbvT*w{$d{<OhR|XKD5szkn;EzZ_RtaY`S8hWLZOpkD`W}JhQi`1fHro%T9BX>sXdk^2Ro{N!_9hC=t;HtT^$VtlcHCyZNHRUItL;`K2frO<syRxfc!>6C$;SW@yl!)gY=ILrxL0poj8YLG(}RABz6`O-x+(bgJ~3u6U!C!?643IH2%7c@s)bLy>X=on@6Ck>=hK=7|ehaxwVdvN)MIBo@AK2XaT(0*io9DQ*-4GngA0h^R+=b|vli;Ms^TeA~U&QR9%d&PLJNb<CXQ@Mk%kP(blORggeh)`#9f&;~TsUJpZRPYwvH8i266B*I-A!z+D&A!HL~#|Vy0Oq*cljVO$!Q^&o>+re<3?zDTUOEuJ{v=cDkpb0Cbvk4Jb^&#l!*(PM?e|yYOyWn3q#S#gbP1@NhVt^NDBWQBQi>@1JH>P~nx*U8u9ZX9V4t;W!brE!Eh30otn|)gUwP4{bS)u^nl%SwwBHJ=F3XcFx`p)Bc*TR75!R7^DeFk{J0`F<MY)}h*ikyIfgPN++hAuOn*e0(WkT#%e7~y)DytriS%qya_(WKu|F$(H4ch_(qF&DTxnU73jS}^F)MV`jk^<2aat(@^t=$F&Ck-XHCANXK{QS=lo`sdQPTuW*654o!IJ`g)0yQ)s)m?3@11GiD^ZIMddjGnfXvo$*kN(F8^EqK|x`Yp)cgtO?1=rE9MJcdEf=>K?mHcE&>qvoi&a4SU>7SLN98)iK{pGh(u>3;yPX_Md#kmr2bW4(G0k>0w;n6rW@LInN}pUnbmZ66Jx)hgmaQBjU2lFjUWhiP(C0=UzJS>`Dd3Qdoh@~-dOK;F<@=E#;c6<SxD!-W<5Y*9N-+dP}3w^@Cwx<%lFajg;7xhTdog@iEZlPOadR@r9C3kmM7HtnSlGMxObiU@%r+*3ZFWOO5e)2Wp9`CDdlXafatXA}euDU8MmxItaX(BwjHZ~qC%X-x`I3Gynz{Jw><BR}yYt0L9i+<OB^r*!5|@V|ikt`=R+G)WUg;qfxNmLF`vB)vbtWI2@O#vXi(i@-r?D1R_jv0?VOF<|iWt#LKP7bGb^4B2`xMs+!DIMMU;1vj>z7Gwo&ny0X^hxXhjw`2w!SVM?`yKTtc=f*XlAC&Tvz1L*hnd~8K@N`gHA3eP~Ic)-2ai+ahO%ES|a@tZl=N|TfLc9my2(^W3rF9BeRH|TLm#>s#@tk}Hmx3bOg1zK+@{890NgKm}rs-DOQX$rxfFz;YtYDV?89<=odich0#0=fK@Pk^P$FuDb;6Df6q}e~`=tz!6*ztG0GkzeBx>ne-+6LCq-P}X74l`jH<ie1<G&c!RHi!+Mki_#Oe=1lQB*j+XiC#C}rbe%`GBT09M$j$lHmE?s&-istFCef;6G6dvm&GX9;{|(dVvP}z;izk_I9-f*1j+v~tk36sLQ(4(Me%ETlbv<-huF`j9q;`hR%YRFUO<n!qyANjzzTHtOsQ1VHAhTnEGSi!AH#B*7BXjg6Qwl(hx_tXl0&@;<`fkU6^Ev(4#l^&!ELAawcErgahpSiKpf1`eOYYStC-;O!oObmTLP0%YTMQX7rXbSg`yr7gIT%b#&C;jD2LSLW#y;KGTH<(acUGeAGVEtM)TkUR_!opmEifg>coU&kFFBym5D%$$-1&GdW-EixM@##>2&}`0#NS2kJC~ve#p3hD8$0zS@kqsthJX5*9FArX)Fb{iBy3FwqUtoYqjax4!#^U|N7=Cx?XLdxwdRb86y>syA788DJ&x<xFT0o0C|+%bxR|a>t=7{K0WM;|AU=+bLyprQ31~Or7C==vLZK-w$Xg{Rj6#OzaCL3YMzBTAof`c^^K${jI1z$1}H|dsHl$833gTiuLwjd4L8~rZxe;VvinUaR4x9mWDJKS{EyQtU!5TYgQ`HBQkzGYI#(2sSwqNBw0jvIw9v95?X3s40%2shvAA@@b%jZHeR%kc1_CdhPXHxaQu)x3j!{^kNW(bT(p*SId}fIcf*hw;6<B;wyjTfR1#fRGP?*AMypKQg*NHxPA9%qk<}*5{r`4tLGcJ#47>^Hg^<dbnA?|QEV3h36#zj;2T37|?>G`EZ&#43!4fQ0r_<qm3#fb*Z^@wON5F85IV6{;aM~MmBgBq0QnDfN`jR{n4K~`M^iQq>esP+_gHjTB$;4{)0=97=W*mwSbfoRlBLV=oDN3kod1qxvHvxTs67Cdg+#Ugz15>TOr2>oqn>=j5P^CJh3=H#Lz#7H-2L3_C`Zf-7w<)h*kG<R40n*Wy`VVH=?7tAlA6`1dRhlVDJI>M3du;(DKwamzY;c=TN!qc`k8b-htP3cxz{GM;3=AD)$XZW>hjLD8#$}4d*aLata&0r1WyT0SR_3|AH28)c&PJ&P%Gdb<VE9eXqn5D0u1F(>^9UVl7i?F{uyK5FNxWIb`5><}B3*KQSk?7}jyQEEn)y!WYM^3YM(P@nrshP<IV88eM;fD|GD|FIk+v^ho<NSqxK4?aPq?WR)C~mXS&avcclo!urio+3BOEp&rv|8o(Hnc4bXjWn1+9OvqdQ2=Jj3t7vj!BAZl?r}nrm$+GGuoE5mLn92wL%i9@UQJUpf}`B6Eyy6jI*QH8F`2wcglq#s3e{Roe!zcs9D;*uQlPt=$k%2?~I0z_G{LCdJ*vrFIrHH$$gudHCsZpqI@=^M*#AfTQg3iwp`(6k(r(RnwEuUMDuJGqsmJR^DH?Cq;0EDF`J|X&p7ycj1nVE(;O>)>9<ryCwYiq3H2j~qXbay!!^M{rN-d8xjqGh{7l`CnaaBe>fVI+YYF%wvL=J8>aB^p&6HkW`0t2HP-k{gK~9LqNIfP44e<Lad53|_O{u!Cme@%WK)O^hu(y<Y;hW359|36&SD>ieY!FyJQaS-33_%5Z?L#%Ib5FUs&m_-Aa**~CC*dZ425883qY}Hs`INavbx&-if2N*T>z3&vd4D5r)R;L7g9YL{)#@RUNayac5!|km<@~7!mQl$dm<;(${O;4ntvRYi=kXUGuI~A1(x&^>`nQdq28DhCSBmy(jZrz}YQD43PRQ~@mizLgT1tuJSWgU{0&*|j*m5Re)i*+su>gOohy(~tU=_no37{oGF`ht&k~k6mJ`xAEZONWgX{Vsdj{yus&cT@@_4z1ENC!(Z-@q)ehR0`AXfY1gS`N@olsD4YJT)P02r3AEPYVxX$W7df`N62Y&)BUg72B*qj5ug%P1~%aAkm$az<rf$?Q~vRCXiCSo-w@VvE-lJp7*XRlgQH+xDvF96bp%*-%W4`+Co`?$ANd}t)y<wH~7&V$%bkUNgbW48i~=c9*e+G_wpCg13SN!O&GP~+i!&m{H-KhQo}J>w1|#fI0<y4j9U{z0Kr<8cQBSFv}cE+kag!6Td>ev8*K#;_<tfFi+}$BF<uuaY!9ZFsxF|qo)|enUsho~8aIOWO-|btW<6BrYGBZ2U<sn4Oy7PT^T}l^GdUQd)MBOXExTatA-cqZf3S8ICvk~&esGrPWB8M>s)#l4c#I^5#c_pBX7XIv8#~fTk!F*Jz>Zfm6b{wn{80*s@SOykm*Xv<Fynb%Q`F$t1ycsjKPIxY>-HKqQ+sJ|7Xm^<BIIia1<Q;l-vDm6nE<)KB8kJ%qO4npn$~PCH7?46{I$IN0n;IjR05<dS;0)VKKWW5`*h5_5L1`T4L&+MaNVYFMzoYY*w(MK%)a#_4JcFF?3S8!c<&~G`jJVNbr;!7cm8*2g9HSqCKbk&P_0vWixS4{i1lh<5OE}i`jkzHmWOqO6-Ih!g_b-{7VTANk1_k6RRhjwlcFg{`spyLSiQr{fy9g!Q&#R&3fe41_a2}umc<JGoyz09k80QjCB2G(8+;TBq~)s`;H>7D<AHgB8aJy=qXC>|2L7?Rr;ilf!XiBRC~=M6gfU`{6oc3tl8-Vq4#w}YTNj4AuclF1<w#UW5208B8SA18rBYr8efpbcYqOMxDCKux9l`v}<w3{V>}B`vpUrGnzPnU_gI>v-4R>uC!!!Lv^q)l5-YWrK;%fN;+>t(NB=0z=d=;h-Kphw@vY)!U!Tq3cGK6R#xfb8T(^JYH%E7G@bm0~Ttmgcd3ki<>g^WCitII7O-Ae-t@-U5;jH!(Pc&i5JyUWi)vASJc9aM5AsiH)}I9(nGn9MucU|{5ed*C{XC*I1V<&xg7?K3io#iov|FP$5zgPeuN?2(<`vZG{85fTj%S_zL)<vd$-<r5&Dd)gOs^uRaRzxSQBsh3{O6=x$C5A#J}Djq)r64h)J+7{8T-1m$jdpm@a9-*n$wsdo<2o*F-dgk2_qC-tJVDA!-*w1Yg`lp_m!)tz1nB?8<XARr$>1@r-duM;T<1ijT0%h!m5ZD;_G!TE=a7pkg>^+jCLEJWqsHb?BKACA^bi*t8zN`?ye(i6EO4>sKC+^|!LD}1UVSI38#>8C+IG2^V#O#(3he{BXx{braB29}Z8hgiL{<3hm1nLZ*C*Ntea}E6-?1kb;etq@jE64U(NdmFqe^NiJU*(_+2uNS%=?0oHra>qX7?y)MN2hvg6QS@_h9rN=Jo?fn6MrZE)*ra2(;D?`%=F`%TvcGy!hQ1O?E?0YdQH_l^<tZlX<7TUew8{}TZ*_7aT<{GX7X>xO<`0yMBhMc=BMu*Qo=HBIDDvq4dO>T{^MURYW$a2cI^Jr+$pM%+$5b=&+3Y$(Ot9g!?4B0aaTYJFbCL2d})(?04c#$G7zCs<V;$=NcnN|jO}`y+fsU-6P95QO5zy_ET5gi^-78FeFDx%-Xt5;5mTQ;T-1vZD6uN~4{#6zkuYVNg)lbZ@B)geM~vbi72V=Y8uB>}P1kv*;<u&<qrTwPxI%8(>IeYfUDA~XK##d26uowW<39@<NyA%<hfhx_p22tfP=5G~O-rFM^U%8Bg^J;32VRwMSbs||St@H^wxAdQ?@{&+l68px5I-Z0fWUm`+0=&PfiWTersd@QqF6GTgg$OpwDx8-d(FlnNPXN_w7jn}Lw_tXTpq^+hCcBpzoEYjnvif9!c;vMlx5O})>MvcE63tZ_LgNM;}=uRjT}lt<fym%!yXRLLFhsAPAlg}=DkQ(Kw7r`@S4-JOug_~EoJ^7NVhfB#={lIi)S}zM}+iV)om{K5+TCX*z|2K1K6k^x)dIRauW?EfKV*TLsj0&G1DK~o*nVjhcnVJt>ncnd>rT=_jnnlyOfyT3o=B<q$oN(T8i~1E40lJV)o_?rDZDdpfpH;-h@kt+TGk5LjK86h+sZLQQl!eYfB=YC9&trB8=HF)-3S2n~6=BKP-|79J3BM>@9E*43S0k2lqX<>xZR*M-5*!`@4JL7|2d3t+$#2dBtw!4@eKlSF|*Augi$QsT;-VfLm03h<Tr3T;5v`Zu`x8MCIVCToij?yKuxZkTDytHwfsE6jQx!bX2eJ$ltx;8Dv2*O;<oZ&6;h)bJnZguU8uE$QkPQl5B}R5lX*!|98j9{M+7*2^g2`TGmK}VkRnrt#%H@4M_gKwB<?^MI}r(?;c}eHy-DFG;Z_fO-QUxmNaK;0W<{!Oi$*rqa`te)ks97^ay$S_G#z<AwIba=<?4cO-K<yG#5vCy^%X+M%d^BA5tX+9otlL*^{ZjpMSU+6soC<W`^QY{1J_S&;N<sM8Ff)L0I{)?!Rx7@(dI}@pDBOxo*+mzJ7{nvv7R@S=Y9%2oei`3(o$vcxWeS%Sr1%qVut8?V}MQKz?~C<-W&mIjE?5wvpPZ-C^wrNg&F;*7@`ssSh^W+R<LlGdo6e!lCq+68O{I%XA$y7-P@RBxtymlRs51(z2mc>GzL%-AAN2E3+Dq=;D2vDMZ&8i{!~o*WY-w5F<?IKgZU8DDa_viL9q96H)3`$MOshkqQSu*tSnZiFb__QlIOwzF|Y>#IQ>^+^aCv6Q20>RqdA=3(yEI-i;$;O#adf=9dT0xv`^v4>$-p6lKp(Vw8b9HzcNVh!a>*!(CZ%jaV9`Mo=piLD-`u%k}MbM2<0+CYe~X7w4VbTn*Dx-6q&v)!bnjk>G6DNBHa?cbnyuzQ1Ag+6w|L&D|Q>IoYI_18bolNK#k>ph`F+7{|FCMdBl<zjjhi&sd8oMDy&NRMv)JL?jHE7KUl8hbbK3_#zzMv^cp5F>uVmjDrm~B;MHdhcQ8Jx|iz8GYT%z=^n3wB{*g<aiExn#M`%S(KeBo_*H&Zk^-{_*qDOKyn2q;Smq@dyHWY4;i}=p9T?i0tFRR6s>DrX;#<yp*w1+77Pd0k?RQ5zr3^$IID{#R!8hf~W{-bv?BZSGnon$4)y6*#mEX|_48`yt(~MPFaJO?JJs8K3^!KWTQsiKZ3|v04WlNEbYehOb28OMP*?K^-ymMY>_bA4>L<f%QSFMKfA2#AiO}bH0H8!i4LVYj1qXA5xZ4#>rLMAXbzfOrIheErtSl(}pB-@~<*+wr+0QGMO%@ae?fJAGANM~HYbJ^}R20l2#Hi%Bx#mRSht8O4>nmX*-ZlD1y#H4YeVyjp}y*l@VI)wX}+-=^;UG6Zq#Ex%;?Xgkco(43dPD#b$6(sj8tdkIYgjP^iE+771`F8RFtvq5zm2A0wX@&QgSP>9KS#59Q$e>q7iU)gQ|5aN$p9It$hO?WHZj!$V?*WO?#2D6C?vS>SFJt*T0R6$9fAq1U;NX`j_|Q7PqRQ1uh$6F>u1;-?QO@fcu8OMQ44?ghbH@nA8R*sfK~I$qSph{483!&?TuIZ~7#fol3fy!3e<L1Ew>x6MjZ$zJlR{u~#1lqDi4k8;81#kO<#V0jgzpJbSl(!d4w#k9tRyL%MKnE6`ONi`mn!YMAD*sM&l`jvx<jr$Cznn8+jWCS{Kr5OIl1^R{FYSMuqZsnxD4|{ttDe#=!$xhLHLAfsJbMg1tj}=%lWkd0Ub9)!h-Y;U$_o+o8VB;<RgCv-3TAQDoYnlf6X?C+D}6M>Hk)kd2hI|>oP@w)`7kDA!3BMBbeMdY0!Ug`pL-($Y8rCv<3?j^ZD2{b;`(8Ie{`$EZ;tCle^EltaQpL^YP!~GsrGEE~M8YZ0qy}55)pS;=_J0gg*jQFkl~fB)P~5Hu$$9kV~oz17nY#e@_BDhQ(743XvSVi0f4cai(8LOEoysPAsUw#VP{U89A~65gj6({E*aLNKz3tyl0=TbQuX)2_+aq_ozoUEYF@$mFBD!(`Nc^snNk%)4v2$WBlaQUx$r#7QdM^jQDJrD~cL9t7QgC*h~R&LE<nIU=6Jj5HDnVeZ5O8?tTmmg%`EW^S*b6Duq~cF`qan|MP1f#=}peZ`@mbOJ8V8HDFyf==#@kq1Y5>gV<mIVM#T2M+1b|<*5J4^NofMQ1I)Zt(HD<K7@$<`xHB9br0FW&v+0_CD{Wqb`ZN)*AB+Y<F<paCo&HL&ANz2H+ky;!A4;8o8H@f3_(L%4&f39qqz`--3c(d0O3JHJ)t9C2-9Rv@`dynFfSK;p@6FV2KYk#Eb)aoDI@J{`uPHefTQkd4+&V{MXmroUkDn{-U2KtD_sOQbhDD`*HHo(hDh-*4C95J0JgscrXp6IZ`)rO&ZP}eiC8ZTxtAA)Z0pYp`I;oXkSp<1W#JJ?osa(i_bgfud>a+11$II?dtqHQB3zh{;T)1m-YCMQn@p5Csr3K9>EMd0PjK^v#0|g~PH!ZImPqAvu3CH01~9C)6_{AMxq0}t!cTxOOkxipY#dVM5q}{CY_k;z{6<ZbA?@xyx8Gl=na$1iLXf7Ebk`#M`%ZL~J#E{S%hCqoJ6K~?`YiSmJbNTpdN29u$<Vu|{UlYvR@k=jg$!y_@MfF_uCkjrCVi_zvmX{4WmAS4LUS32JfT>5fo_<(#l*I@W^={GZ^$Ug&CnA(wkFRpX$z|AUZ?~>Zv~X_@QuR7rMcSilo~|s56d({o-yGOB&c4Uen<d`1&d4#+<(o=q_bYb9)$Z7_@tS3N%a=tdH2lr^ce34ikZWZOt@G?$tO#_FRO5dfZ<dNH1~R>c3fQHkaM|`^_C*kM75`PQ1~j=X7<4JbHKedNT@os$gpn-JZoahZcwlGlPbpWBbG!&tb9*g4JlcT3i6aR?#ph(GL3hq4d@=hZsVYnW!Xs$E5%84L5pgpI6)M7|D{)k&D9LgSMl&$JZK1gIv|8xBpisaAsd5Phl;1oXdH$J`X<0}1Zd8K<#^a1vl>vNW&7$6Ts>iX#1}I@3)K7Pbk*g(q@?v8qif=50ODr~=Ie&lP#YJQ)iC$slQ5LE0DPe&V95IoQh4z^%|sIcEiRGI5ZDwzRkmj&$ElrG4|j!%UuI;`87FkQP&_3pTlzc4g8`?Zad4-du@jIe<w~r!nBaQ^GK+Z<qNE~bMU22P6RI$UaEc_-RZ%&}9spY+%#^d@8H8(uPue&&>%Vl7n=)x=cVzl%-jE6#k_GJu%8ld5ijS*e!d5o!Y)rRykMB1SEE3WiwEF;~NQuYj(ZRG-cxD{5mwX4ijhnweqUbZ)nk)@)*F6wy8`S{;ZI3RtR^;84^FbF5EpG+((T)T2xK^_kJikq{q}Y?J$-9eQPOT7B`l3U&vkTI*wK7;0Q(_uINi|kpK*hBHU)^b^+BiwixC-IuA5-aFAE35YibAgg@;3WQ-_P11)wXwDP=<sbmEo*D<w<C_))9)oXE4#Y#QNZ@PN>@VAyTcC2<Z{n<*PxWK$K8st;5)fWqS1j^~~!}&fui_E_`@+r6{lao{>xs?C(}UqXLWiAie=+>ZB7!KR%~Ez8WR6vf$E#YC$Bcw!MFujoz?Bp4{z0ioo)Wk*#cvSl9XcA<Jhp*&O66Vhz;~mT=*@r2UoXy2H>2a~klcG!R9oC!>F6Bz<0)N^Tf_Af!)ohK1s}cbX*N1f^QINDDG;p+qNUFO)}}9G_`EYuNymVHEuY5h*poZsr%B%-+2UjE;2<7=WK+!I*yZGx}yU?9opvTH*dx`*$quu*iXZ&4o`M>W_iiZ>*$n1|aP4aG4yzR|}YdGyuQ~&4qpYUlCj{@0<3HW+b4Bp%%Z1)Ss*ax@V?bmMZppHZ&FesY{a$&BCcG45s3hy;M91j}+<!R_-UPTYQLkf^Ft(?m6j#3|Y#<6(G%LoY>Kt&4*LM+EL`r{Zx68*N-q$Lqu^8s3o$m*k4$>^v<^wd7)H}sj~Y7PhsHUZG^UtTOWf#c-dsV34Dsx0`UC}d=}{~3k=Flp3ztUwAm|MphUvX!%21<%MjuojLLQoa;T9hZQJ(K3oq&RrPF?Q0_bKQhcOldDE0#IV*m63DT@S5S>UPxRomI(P>P(9lEWO~z!0Eu=s$Ul0-yRTXWSNuG9lMK-IFRF9;*I~0j2?&3{eF#gQatBMkoPflG5punV9UIz8^}dY03sc5mMG`pB>V?t1PGLt~^t#MCD&RCKx&zd&=575KU&(<yk<;+ku7f2AooG6;jImry(vUkA*Qssc}G4d4=I@YIeu0W7km%HCYku@@z0I(3aS3^`6Qp1;|LlL>|Vjze%fzjB$OAESp*@H*Cf{O4#vgY6)6rh+UZYZr=9ccqI&3vcgw1Xj>)%4ed-QK#d)NafvW}Od`|i^%#Kzo2{mgKI%2eY;@l17Xdkt4er5i@?8H2uMEj^o^mA?v{1DsIPw@)4o+GtoOJ!y-<tL|WomO{Z%jd7w6zQ<(`+rPZYkpYvR!L;g|hiJE>rrVgeB?0p<77DvgaM*9|?-H3y<L3CBj?QZ&Iw3S*0`5v~fQPoNY}5y}n6Rip9}(S`9U3?3LGKN4i~@O5=klmP@~CQMuPJ0?w@z%_nhvyjDQF!o20ToTCzDK?|faGd1s}+is;8`{m{ywv&b(b~J5AG69Hq5%zGrn%#2*d!!EVjp!8<LH7`1*Vxjo(KR?N1MljqWacG)DK7$v&1CiXZp|F=lt!!Kwj5*eP4dPQH7GpW20tMXHI7vHgjX>FExGEwU+xt_r{UxDRqJ=J#PMX#DmVk|tQzgfLhiJd=S?u|Gx;>+__it57oM6p85z3hm1P2lWEZub?|=s%O(~yZ&dE;L@C#I!nwENad@FK$2wzeDefA1Btm+p{t9W!^I>DR<I0m_%bVXs&8Up3%1qDAR8y9+S3S>}ZZJ}dyTGvX&Zur`f{S(p7nD=PJ_=dVEwakD3*)2dqodx}cQ@P}2sGU(Yw!imftB1x@GTCBN*{WDa$mxbx;dT5t!lLJ@pY-4?&aL3jpi*-s8A4cq_4r+>lI|Z+DXC`ovm0oEcA)c|ADza(hFdh?y3~f<_@covD0Nzb8}&Pg9udfR=ed|D)}`vwAp1>OECrLXfdK&^A<gg|ZJ~@VNi+!P5>fwPHIt%f!B~k5ue1N2vi==0OOV&f&i6q3k{G}Rh79qWK|asAAh@_^uU_|7Q-}2OrCZ6e;;iAZ6Evtom?MUY0dkGY9Y^TGUs-hT1@EK=R*oFkNxOq3an?s?R4#Gja@l`04mgiubaNip4cSgLE|LhX&nUp(9Ro32a!yO#?<nPeQ;8yAuf_0T2Ocj4qRG+`3%%blQfbKkF5rI0b^^SfmlAVr>KV|Me<;oHRp~VhMF=(fT@t8(zDf?B3dO(#976hZxyLV(`UB>&z5BAV(BzkMSS#FS!qd-mZs-1|xxWg%|FP=Fn))x^Vv|{QK2`oqDbJNf>FlqzLImnXe2<JyR3<~=eINfrDL00{X~1Jx(R}dw!}<|z@M()1h<Tw_>x`v(nzupF(tbK>!5RVee?00DVpanym_(_Q@@g4PvaAmW*O`7;G_t-}sa3*eq@-o<pKyf&_$!8XW90`B)cSRJCwJAVW%`noM$Ecp@y-__M75NGC}pKEm#x#lDv2U4L`V6ME%yR8vTf?f&gt--OueneZR!IwmJ-HAreGs`vcnN_fH`lffv*y0WH@7S##iUmvIqQEtq7oI<hQg*=v=W@+$B^>t0?6CC`Ew%8pFRkB83iv3U0tN4lsu;%ZuMdEXdjiVhuY|4=-mql%!BzXKAd#YgfQmnxO`cVy0ZZ2eo%GR_$Q_uvgoU3&r`ZT4M@<wB42&GT_9H(5p?Y>ac21yR8DKp4^8fr#=#GE1IP=MDb5a)64WnS<?tTs84^HfPZ+TQ?34eO2{Selu@=gkSdRu0{(v9UB!&Mrg$huWn*`{G;$V1LLFhRD)06{9Ar5xPDf#OLqPlBl_yy9162c4vH6JtEzGhor6y9?{j9=5hd|Ctm%W0S&>Kz8tu^Yno)L7CmVIiRVvLE<Iy|J%d7r>}X)>$;=F?_v*oh*_h#?!b#lYfg6Mn=;W>>$NT#qmcd}Wp*gT-{X6d@0-IJv0aYnY!DkZ=b_(H`*j6oDE8#}E~9*^ot0P=fCkgMsZv>zZ8q=G39b4<@3$@k~0J|4_L(qj{F?k3dJ);Q(38pwkR2jmv=xG)6+w`CZ1dUkUeUJDlay3q_F;&v)EG-9!{Ds<fy+I!AKbI?Gq!5bTX{NmkS7wg=*8$j!X2mG5J8QuXtl=x>-Fu<lrxbFC5I2gD?l(0hH_0D^ujM0luU^|chlko1(Fl~Tx_%QYtta>N`xD8!Pzx>z(l293YnWK4{(Mq5rQ2grg!c_0uK#)lXtYrFq#(Z4-O6q_~UWxCaB4Vx7+jZ&$8Jk;kPSVN<*ctK1lN-W6Q=)R*61!^93NAf87yVHuWA;Z4(9t%A8`A;7J<Y>=&O2mQ^kQ*s{sqj)5JF*7K9LzJ-PuEkK_zoOo^t!hvhj;cnaBjUTJ&nf#<uKSRVWL!k)N{-USAn}Q+LS=4#6uH9wSeKx-i7d_eKntpqeWku0%)<A8&$JhN#%Sl5?cL4hKvRC1AA{FLjFTm&C-(#h0wc)kAHK23q>ufQIdRMo;2{qf+$<XWQ!u^TpK=h3qK9xZAzz+c5^yKqx)ac*26L>VG&{v7;_#IZ`NFPM`fSyolvyy0+~zr?^MLk<6BcH8+|e5nk_4HiXGf695J^1uJh5S)8pS2fokBB@%VMu<icF}r*LjmyowL*&fRmzuUJ#@+~gd9xD3$=(yPCMON0spbNk*6Z#tp5IAv!x$oOlzffQ_zOu1PI%`DfVnH8mvY0d7*+?c=swZ&Bx)U;Ag?eN2OfcPOITI=8GonO}dGTSam&J64QKprC+%;?;GDIJ)89t}BDyGJ<N&$CV^YR!?JBIxWrr?ZUav{x`u64=h%<&PCK*6Gb%ZmbY2YGV_4p;_fRN*&2)7T=|We8Fmh_({Jz2*6Bj#u}L;FzR2d>3ImMjKo`z*TB1qRa_#tfx8C8Q~8lVSO+MiOFob(mgh9Wt(E>973kj8mLR1aSG`_lr|t1HR&WwnwNxH~hA*+0%+D0SFbg|e*~2}?Z(-2|2lQ1ZWT&2?b<v%myD)w|1WU)^L3D;h0Kr@*@K_BJU~p7`zRC&c2bk3<inzD>nGIXvKLpnKM<p_Qc`Hf>jqu=#x-osRStyTY+FkUuDamT$QpnM(-ZSg4_s9Ujxx)6%)<Q}um?PI}|5kXLwJ5`f1H^+$FOjte<eTXtM)r0s)%OpJu@kKtnU;&=#GsFy-Z(#VSy3sS$%DLi_V{r$p;r<BwGjd860x$bZm+mbpYa4LL1PSrDF?rB&T2azI{&~>22{W#M?L8}eZwqZ?G#C5C32eEN7eRwkbe10zEt49Uqd?mmIL$5TJtWKTFJr*rdL9GhRSX_gKG~J6pn~yZBtw91@{ni;A-6Rm>7sA%lRe5jw2s2D}Jn}+TbC)6K>{{q7Hz1c%}+Ue=M5}jH&fV;rA*daI^EAh7>X1lb~(@q)oA4I>DK^>x=O+boh|yfZT#GAS)oCpw6g7l%6tKq`)2Wdv;B%vE$VlRVrGyuFk{Sh`HeAq}OZMrF{iBG_D=bzNjg-*UCIGM!eC{Ql*j_A9MP!1j4uj{1PxJMcZObn-`eaa&_w5H~wxzvR;fx5gpH3+4hZ*IIWiFhfD>A(z@`lEvs(ORiv|VL(<7*6feNHyo-#MKAso6Mgh{s9E+?xGss)y$r+cdH#7jm&gh0r-xCr2LrSGj{=GIK$r0n^73h?Sc*rY1n{3KO#BtkfxTf;FPnyhJ#P`hRO;-R2PM52Hx2<R7Me>Gd;B<6<A(q21u~_Zcm7ymZ@Wx<ngvj&1Cv}s!Dk5YPA+0DqMtx_FAJ6G5P!!=)<R|ABQ!uE~1HM2#Olo?b;;GTC)`IXwD|SIyVqQG>lhc3CcM1GcN9KYn%m7vvu44ufPVf-F8;dne9jW|~Zl`M4=N?|^(5z~V-e8kVZh!z_01RvDX5Qg0CHy?JM^uflL?z>SF{vHHb#umI=6!(oF%|9M^K{6){cu&s(hKDEzcrw%2=ZZ~39Zehkb>6G_$`NY-*-Yf*Y&DHiNEQ&p|qY`*prj2km356^R7ZB1{&9VY18te9v^z*T9fu(;0qH3ma93>{j;fv5kw#V_X#>kBpV|Za_*VN;sA4ri%HkD<ycRHNpZ`#NmnVdlW=BVpho|{D-ChpbeXzg0LDch-vOc@E@D;;ucLI6*W7?T8uTAKLE<kj-~zZ{tD7Q)=7UTJ%nPZrtOXetfM2HMqmt-0qHQsU+p9#IwR}AI>%{VOXY}}o|L`JKp0UzmAK(A7!oEzG3b-F+Dz@wqB?ovj#^3=#HODIA!bVBy5lj?Jd>IOE$Y);^AKaKJm|_}Pi#K<}SE;^k7{-_h;uXjvO#()3BWPs<L?WDnyV|{tfQ${V8gxj9d?h|a@k<YWtGEfAP`nuUxucNul$!Qs`4o>Y59Z)Si)Hx-S!u&cj&m|E@!Djkc5Px;euHE9L}f?}l2JeP^DFS*gjv%kxz8+u+M5h<H49$?gje<?9g-QC(NBg^2aB`G_6UK#<h)2j{r$iQp|RdVo;7mvehb}@wP6yO$QAJzOvz+ejo3r61`85{V@8mQ<^myzGk79HqHH)gQV1DZwV3OPR}QhtS4KY<0G9Qf#17N#xm+(Xv$tb~BBgSHuF+lcT;kXJmRpUyS*M$c8D30Z+co<E%|qN~k{3*qc&^H#NEZpko1J0A2T<XzvPu`|=jr0bT?aJ_IQmSMA-I{?=QEpJfCGZpvZ-@^OC0Gtdx{lwL<=4cKE+Y6j~U|!>iQzgmux(LVQmK6IvQ+CL;7I`!*7dze1T2$jHt+qN#QGW1vGMD?;R+D8t^6NIhH%%dA#S|VGRK%Leyepq7wAQY9I~AppfiCi}*8PPVvh%qem?Of8gcsIxUc32_jmuK!KTDQ0he%(V>R-mPX{wygMiOJ7IO<#W0V!18s6&GMIM1K$nB>XHF%;G@u1w>WNvtSOj_u*7)l^rgZXFooG^ZT7rnHvUf1HUy6mN7SMYbe1l~5oadMk$iQ_3LXP%J?4u4$<fKgK(o=%&+XZ_~QpzM)",532708),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",43587},{"Guards",12918},{"Convoy",11461},{"Atlas",24705},{"Heist",44272},{"Showroom",20155},{"Yard",14136},{"Market",32826},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",23121},{"Region",55882},{"Dynamics",27011},{"Geometry",147394},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99194},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",88624},{"Mix",24138},{"Display",29322},{"Force",30227},{"Cops",25333},{"Teller",19676},{"Life",49531},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",109708},{"Radio",14955},{"Guns",39002},{"Boom",14919},{"Lamps",6068},{"Roll",6034},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",91789},{"Skies",13012},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10280},{"CabinData",55748},{"Cabin",43780},{"Chase",50218},{"Rivals",3109},{"Career",67473},{"Phone",66704},{"Rise",10300},{"Works",39053},{"Auction",20758},{"RoomsData",11846},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local board=function()Atelier.boardCalls=(Atelier.boardCalls or 0)+1 Atelier.boardWhy=tostring(workspace:FindFirstChild("NYDHall_yard")).." "..tostring(workspace:GetAttribute("NYDMarket")):sub(1,40)local t=HttpService:JSONDecode(workspace:GetAttribute("NYDMarket")or "[]")local hall=workspace:FindFirstChild("NYDHall_yard")if not hall then return end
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
guard("crash81",function() 
local X=R.origin local function pick(name)for i,m in ipairs(Motors)do if m.name==name then return i end end end
local PROPS={"Color","Material","MaterialVariant","Transparency","Reflectance","DoubleSided","Size","CastShadow","LocalTransparencyModifier"}
local function watch(list) 
local w={n=0,what={},c={}}
local function note(p,k)w.n+=1 w.what[k]=(w.what[k]or 0)+1 w.first=w.first or(p.Name.." "..k)end
for _,p in ipairs(list)do if p:IsA("MeshPart")then for _,k in ipairs(PROPS)do w.c[#w.c+1]=p:GetPropertyChangedSignal(k):Connect(function()note(p,k)end)end
w.c[#w.c+1]=p.ChildAdded:Connect(function(c)note(p,"+"..c.ClassName)end)w.c[#w.c+1]=p.AncestryChanged:Connect(function()note(p,"parent")end)end end
function w.stop()task.wait()for _,c in ipairs(w.c)do c:Disconnect()end local o={}for k,n in pairs(w.what)do o[#o+1]=k.." "..n end return w.n,table.concat(o,", ").." "..(w.first or "")end
return w end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE","ORBIT"})do for _,speed in ipairs({50,100,190})do
index=pick(name)spawn()straight(0,X-640+4,1500,math.pi/2)local w=watch(rig.body:GetDescendants())local bones=0
v.speed=speed local tilt,high,hop,s0,t,gone=0,0,0,v.serial,0,nil
for i=1,150 do frames(1,1/60)if v.serial>s0 then t+=1 local b=rig.bodyCF tilt=math.max(tilt,math.abs(b.LookVector.Y))high=math.max(high,b.Position.Y)hop=math.max(hop,v.hop and v.hop.a or 0)end if v.tumble then gone=true end end
local n,what=w.stop()
report("CRASH81 wall",name,speed,"force",v.hit and math.floor(v.hit.power),v.hit and v.hit.kind,string.format("nose down %.1f deg, body up to %.2f, tail jumped %.1f deg, shorter by %.2f, wheels lost %d, failed %s, left speed %.0f, dents %d, looks changed %d %s",math.deg(math.asin(math.min(1,tilt))),high,math.deg(hop),v.cutF or 0,v.limp,tostring(v.failed),v.speed,#rig.skin.dents,n,what))
assert(v.serial>s0,"no crash")assert(not gone and tilt<.26,"it stood on its nose")assert(n==0,"a piece of the body changed its look: "..what)
local moved=0 for _,b in ipairs(rig.skin.bones)do if b.bone.Transform.Position.Magnitude>.2 then moved+=1 end end do local g=rig.skin.meta.grid local F=rig.skin.field local off=0 for k=1,#rig.skin.bones,37 do local b=rig.skin.bones[k]local rest=Vector3.new(g.x[b.ix],g.y[b.iy],g.z[b.iz])local at=rig.body:GetPivot():PointToObjectSpace(b.bone.TransformedWorldCFrame.Position)if at.Y>-40 then off=math.max(off,(at-rest-F[b.ix][b.iy][b.iz].d).Magnitude)end end assert(off<.03,"a joint stands beside its place by "..off)end assert(speed<60 or moved>20,"the sheet did not bend")
end end
index=pick("SOVEREIGN")spawn()straight(80,X-640+4.6,2300,0)local w=watch(rig.body:GetDescendants())light.filter={hour=22}applyDay(true)local seen={}for i=1,200 do keys={}down={}if i%40<15 then down[Enum.KeyCode.S]=true else down[Enum.KeyCode.W]=true end flow.protect=flow.time+9 frames(1,1/60)for _,q in ipairs(rig.skin.sets)do if q.kind=="lamp"then seen[q.cur]=true end end if i==100 then light.filter={hour=12}applyDay(true)end end down={}
local n,what=w.stop()report("CRASH81 lamps shown",seen.off,seen.on,seen.brake,"looks changed",n,what)assert(seen.off and seen.on and seen.brake and n==0,"lamps")
for _,q in ipairs(rig.skin.sets)do local p=q.parts[q.cur]local at=rig.body:GetPivot():ToObjectSpace(p.CFrame).Position assert((at-q.cf.Position).Magnitude<.05,"a lamp lies beside its place "..p.Name)for s,o in pairs(q.parts)do if s~=q.cur then assert((o.Position-p.Position).Magnitude>50,"a spare lamp is in the picture")end end end
light.filter=nil applyDay(true)
for _,q in ipairs({{"SOVEREIGN","taxi_t3",1840},{"VETRA","ambul_t3",2600},{"SOVEREIGN","corolla_t3",1240},{"VETRA","corolla_t3",1240},{"MAYWALD","kiri_t3",1250}})do
index=pick(q[1])spawn()straight(0,X-640+4.6,2000,0)flow.enabled=true flow.protect=flow.time+99 frames(20)
local a for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then a=c break end end if a then break end frames(6,1/30)task.wait(.05)end assert(a,"no street car")
for _,c in ipairs(flow.cars)do if c~=a and c.obj then c.hidden=flow.time+60 end end
local dims=a.dims assert(dims,"no measures of the street car")a.mass=q[3]a.wreck=nil a.hits=nil a.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}a.x,a.z,a.yaw=v.x,v.z-40,0
local w=watch(a.obj:GetDescendants())flow.protect=0 v.cool=0 v.speed=100 local s0=v.serial local mine,his
for i=1,60 do local was=v.speed frames(1,1/60)if v.serial>s0 and not mine then mine=v.speed his=a.free and math.sqrt(a.free.vx^2+a.free.vz^2)or 0 break end end
local before,after=100*spec.mass,(mine or 0)*spec.mass+(his or 0)*q[3]local nose=(-rig.skin.meta.dims.front)+(dims.rear)local z0=a.z frames(150,1/60)local n,what=w.stop()
report("CRASH81 weight",q[1],spec.mass,"into",q[2],q[3],string.format("at 100: goes on with %.0f, the other gets %.0f, momentum kept %.2f, pushed %.0f studs, looks changed %d %s",mine or -1,his or -1,after/before,math.abs(a.z-z0),n,what))
assert(mine and math.abs(after/before-1)<.09,"momentum")assert(n==0,"looks of the street car changed "..what)a.free=nil a.wreck=nil a.hidden=flow.time+9 frames(3)
end
report("CRASH81 heavy goes on, light stops: see above")
index=pick("SOVEREIGN")spawn()local post,heads=nil,0 straight(0,X-640+4.6,1500,0)frames(20)
R.space.each(function(o)if o.post and not o.off and o.a<1 and o.b<1 then heads+=1 local d=(o.x-v.x)^2+(o.z-v.z)^2 if not post or d<post.d then post={o=o,d=d}end end end)assert(post,"no posts")report("CRASH81 posts that can fall",heads)
do local o=post.o local best for _,yaw in ipairs({0,math.pi/2,math.pi,-math.pi/2})do local free=true for k=1,9 do local px,pz=o.x-math.sin(yaw)*k*7,o.z+math.cos(yaw)*k*7 if R.space.push(px,pz,0,yaw,7.7)>0 and k>1 then free=false end end if free then best=yaw break end end assert(best,"no way to the post")
local top=o.post[1]local up0=top.CFrame straight(0,o.x-math.sin(best)*50,o.z+math.cos(best)*50,best)local s0=v.serial v.speed=95 v.travel=v.yaw local tilt=0 for i=1,100 do frames(1,1/60)tilt=math.max(tilt,math.abs(rig.bodyCF.LookVector.Y))end
report("CRASH81 post",#o.post,"parts, speed after",math.floor(v.speed),"hit",v.serial>s0 and math.floor(v.hit.power),v.hit and v.hit.kind,"down",G.postsDown(),string.format("post up vector %.2f, car nose %.2f",top.CFrame.UpVector.Y,tilt))assert(o.off and G.postsDown()>=1 and v.speed>40 and v.speed<95 and tilt<.2,"post")
frames(60,1/30)assert(math.abs(top.CFrame.UpVector.Y)<.5,"the post did not fall")frames(420,1/30)report("CRASH81 post later","there",top.Parent~=nil,"seen through",top.Transparency,"down",G.postsDown())assert(top.Parent==nil or top.Transparency>.9 or not o.off,"it still lies there")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(20,1/30)
report("CRASH81 post stands again",not o.off or top.Parent==nil,(top.CFrame.Position-up0.Position).Magnitude,G.postsDown())assert(G.postsDown()==0)end
do local g for i,q in ipairs(R.greens)do if R.greenUse(i)=="parking"then g=q break end end assert(g,"no car park")index=pick("SOVEREIGN")spawn()local cx,cz=X+(g[1]+g[3])/2,(g[2]+g[4])/2 straight(0,cx,cz,0)flow.protect=flow.time+99 local box for _=1,60 do frames(20,1/30)task.wait(.05)box=nil R.space.each(function(o)if o.parked and not o.off and(o.x-cx)^2+(o.z-cz)^2<160^2 and(not box or(o.x-cx)^2+(o.z-cz)^2<(box.x-cx)^2+(box.z-cz)^2)then box=o end end)if box then break end end assert(box,"no parked car stands there")
local yaw=math.atan2(box.v,box.u)local bx,bz=box.x,box.z local best for _,y in ipairs({yaw,yaw+math.pi,yaw+math.pi/2,yaw-math.pi/2})do local free=true for k=3,6 do if R.space.push(bx-math.sin(y)*k*7,bz+math.cos(y)*k*7,0,y,7.7)>0 then free=false end end if free then best=y break end end assert(best,"no way to the parked car")
straight(0,bx-math.sin(best)*34,bz+math.cos(best)*34,best)flow.protect=0 local s0=v.serial v.speed=80 v.travel=v.yaw local after for i=1,150 do frames(1,1/60)if v.serial>s0 and not after then after=v.speed end end local k=flow.loose and flow.loose[#flow.loose]
report("CRASH81 parked car",k and k.parked and "gave way"or "stood like a wall","my speed after",after and math.floor(after),"it moved",k and string.format("%.1f studs, mass %d, rests %.1f s",math.sqrt((k.x-bx)^2+(k.z-bz)^2),k.mass,k.free and k.free.rest or 0),"old place free",box.off==true)assert(k and k.parked and after and after>25 and(k.x-bx)^2+(k.z-bz)^2>9 and box.off,"parked car")
local at=k.obj:GetPivot().Position assert(math.abs(at.X-k.x)+math.abs(at.Z-k.z)<1.5,"the model is somewhere else")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(60,1/30)task.wait(.2)frames(20,1/30)assert(k.gone and not k.parked.body,"the pushed car was not put away")end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE"})do for _,s in ipairs({84,110,140})do index=pick(name)spawn()local e do for _,q in ipairs(R.edges)do if q.k==4 and q.len>500 and(not e or q.curb>e.curb)then e=q end end end local yaw=math.atan2(e.dx,-e.dz)place({x=e.a.x+e.dx*250,y=0,z=e.a.z+e.dz*250,yaw=yaw})flow.protect=flow.time+9 flow.enabled=false frames(3)v.speed=0 v.cool=0 D.impact(v,80,-1,.1,"traffic")D.setVelocity(v,math.cos(yaw)*s,math.sin(yaw)*s)local x0,z0=v.x,v.z local rolls,high,nose,t=false,0,0,0
for k=1,300 do frames(1,1/60)if v.tumble then rolls=true local f=v.tumble.frame high=math.max(high,v.tumble.b.p.Y)nose=math.max(nose,math.abs(f.LookVector.Y))t=k/60 elseif rolls then break end end
report("CRASH81 roll",name,s,"rolled",rolls,string.format("middle up to %.1f (rest %.1f), nose %.2f, %.1f s, moved %.0f",high,rig.skin.meta.dims.height*.4,nose,t,math.sqrt((v.x-x0)^2+(v.z-z0)^2)))assert(high<6.5 and nose<.2,"it flies")end end flow.enabled=true
do index=1 spawn()straight(0,X-640+13,1450,math.pi)local net=remote("Drivers")local x,z=X-640+40,1440 local function send(d)net.OnClientEvent:Fire(777002,x,0,z,.4,0,3,0x9A1C1C,d)end for _=1,40 do send(0)frames(1)task.wait(.03)if flow.remote[777002]and flow.remote[777002].obj then break end end local a=flow.remote[777002]assert(a and a.obj,"no car of the other player")local obj=a.obj local w=watch(obj:GetDescendants())for _=1,8 do send(3*4^5+2*4^4)frames(1)task.wait(.05)end local n,what=w.stop()local rec=G.trafficSkins[obj]
report("CRASH81 other player",a.obj==obj and "same car"or "built anew","dents",rec and#rec.dents,"looks changed",n,what)assert(a.obj==obj and rec and#rec.dents>=1 and n==0,"other player's car")end
do local list={}R.space.each(function(o)if not o.kind and not o.post and o.a<1.1 and o.b<1.1 and o.top-o.base>6 and not o.wood and not o.parked then local k=string.format("%.2f x %.2f x %.1f",o.a*2,o.b*2,o.top-o.base)local q=list[k]or{n=0,x=o.x-X,z=o.z}list[k]=q q.n+=1 end end)local out={}for k,q in pairs(list)do out[#out+1]={k=k,q=q}end table.sort(out,function(a,b)return a.q.n>b.q.n end)for i=1,math.min(24,#out)do report("CRASH81 thin",out[i].k,out[i].q.n,"at",math.floor(out[i].q.x),math.floor(out[i].q.z))end end
report("CRASH81 PASS")
end)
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
