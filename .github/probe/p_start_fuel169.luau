local PART={start=true,fuel169=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Sun","Drifts","Watches","RoomsMore","Hands","Fuel","Doors","Bodykit","RedwaterData","Quarter","ParkData","Parkside","Land","LandView","BoroughData","Riverdale","Port","Queens","Scrap","Spray","UptownData","Uptown","Museum","FortData","Fort","CaperData","Crew","Scenes","Flight","Caper","HamptonsData","Hamptons","EdgeData","Edge","Green","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
do local E=REAL:GetService("EncodingService") local function b85(s,size) local rev=buffer.create(256) local k0=0 for c=1,126 do if c~=10 and c~=13 and c~=26 and c~=27 and c~=34 and c~=92 then buffer.writeu8(rev,c,k0) k0+=1 end end local r,src=buffer.readu8,buffer.fromstring(s) local n=#s//7 local out=buffer.create(n*6) for i=0,n-1 do local k=i*7 local v=0 for j=0,6 do v=v*120+r(rev,r(src,k+j)) end local hi=v//4294967296 buffer.writeu32(out,i*6,v-hi*4294967296) buffer.writeu16(out,i*6+4,hi) end local cut=buffer.create(size) buffer.copy(cut,0,out,0,size) return cut end
local all=buffer.tostring(E:DecompressBuffer(b85("Aqz<h6a@%Ns$Fv&O!8A'86RwD!)	fop|OcVaQP<+VVO(@X_{(d0@1gM	X1Itrs/f+KNVhJEzgbks<U3J*@R*[D5ycP0XQU@Bbq$OOXM	j'b=?:o$7WlLdmf,Uf:O2l:Lr6RdZzCeQ/ 1 ^>,a/Y^Rdn'{>B6df+mLl:|(OU[C#(EG;S1lC96bdLG*	c	1#6	!+eL+)1b')y@M50d!-Ft,OkG+~{uD7?Z)eY$paV	=R,1rsq.*IQ1~h8q0!w73/&njfO4ZWoN73rT/|f%4[I y-C'pj|`eOu^nyb`00:D92w#v*5eGKPF2'UWL!q(d0mfwL#T~oX@;F|Y7N7&ViXD`	%&TT70z9F1ApiBI	H3]xQV*^A1T_pSQ!o@ ,fjJH0@FuEzfkqW1?0I[Xf)v{w([dNxz=`=;p%}s2=]x1?YeL*1b{*D#c5Ix~jSRGBxo35;i_Uth^1lT (#<H^&'4QcUe;Um#`w3HTR2@:	$.+Zl!d5*NYaSAS$mRV 215B]c93XwKcE45r?LO8h*N<:S9/>ZM$&&$LUPW|O4F}5-j?,+gUlB[MX<cGHrs{v-E[)eNb}%ad,Z8Le'A4Nq)Yv8Os8-I1R9'-|1qU]:l35@c4Z'-dUARRTrCG/X8s>cE_^[+29cM@rV~{.~j5@5J&w9kAK*c'TWIG-2m+${(uC C!5g!tx*Hvx^z0vJ>;32/^%HU{$Z}^MF?2J/+s{VAO?,MiR0tEx-Z(#Q7tgM6?:#4a{Q[HsWdul	!TG8!W[rJE18$X;?<*o)+_zN?(;MO3?B.P,BJ?XJoaG96+L@YQcnSv(Q	-uy>NK';>=$Af+&3C	G9,AmP(GSF15DB*]E,ga^zfJXQ}d:]1T?#T.3JHP'0t{nY@_gvwEWE-:HBXT/+._uq{VC<Za2#-yCQI08Lpm6#3%P6hz=X	cIK	k],pP~n/G?ePvj$=%-Vd?EXuI]ik_{982dKSdAxWCsPhWAx7IRdB+$x29_b'B9KCp`R)xOc7C8GG~<JS-,9r?!.jE!B(%o#>W*)x1@brVW@s@W1th1GAk@8v,NdO1ojBz6>tV	ru.(`PEK<!H6o~/}mt?T	I_$#lNPjKr!E8c0s?F6@zQ2dJb{BUn_fb2':FspO|sN!xc;kW59L]%l$EqClq:MR!qp- eC{GMqU2EI}p~AU+am&-CqIAGAM]*mR2/B2?`f'<!9+3K@JGr0lZ[@ x<jMh#2Fq082IR +a4Z;PpU}5jF!,Y-3{V-'^fGd'VH!oZS7&|[cb>O	I5Y=cUI1'5N	Mcp0e@v']|*K{iZA{yVh_0I|s=Q>!)),1+C_,ab]3xJ7EK/*k8J))u1>@RgR}L9;bbPGR]D4e4`]vn-zQ#/8UZrBcNBJBtV.5b&f	yG2mcLo+}BPUck,3^V?4I*]!GP$}BC.hZ}O$)[MM3(4dy#1lf#[^dZ<0I CHLyWh^JriKsL0 7H##PR!+TMIkq@9.9KBCKgql5ZlFo[AETC8YoJ(J5F-8uAV^I<OE;VTQ2K+fu:q%;KnmU ND	nVRslQ.Sq	Kjx_F>'K|wi`H.8)hJ[eZU3&H:XxA/27TG3d?M^ 0)O>6MP&p!%Lyma;tBH@E-STF8$o+ewZP!$>[{1B3ia'tam^B<.Fur|~Lj,9%9/hkz%eSDP;%}&XhEaB{~9J_><G=,3IeHcI77m`sGHJ8+-}J~ss2Uj4W&1[H	Z7twHIl:<0JesJ#|0	IK_nAGT1T1K]'_:`ARD][d8Asreo|:!:y^[NbU<UyJde9S49FK|t/HmS7	k'th8>@$E|#KHiBf=uGU( &/H};x}079,%jF^6Oe:':5	Sld	Z6/31NS?~*&svha=3:{pI.i@eA7M+M|?*(*.M@Q(Q)=VF>tu/7lhjHqmx:h#hDfoS^N]v4P57{06w/:7(Q6{v A~nNm$L)DK]DN<LS5UDZyiBcJ#2%+sE')@y6EMQLlPA`FVL(~-Y%7Ib&Axj{]W	+wG	?(_>:P%P.jD2N2kU~g}L{:Na91J&<e[6tG.&jUz6hLc^.9.e@c#lQ`a`/r}y>XPUvF |8F*PV]G	PJsuAg]fi4zTGrQ;X8X`osNi1Cc.j_IEUC)t~~h>?tewH&s(6G7ek}5$h#4R.}j60DBUX!+4`UNNF4Ls_m7q^XH6'%j'KQ2I,a$JD`2E)03	96V/f~PVL7vgs$!lB->&oC3OUWO=*q,][2{ RXzP$QzzPm]r[j@7Fy[ld3//TJ/=tJXr=_6RkF2TTJ`hun+`c$&tmYg-Hfs7)'[2isgp72:0#8=#J&(efhCelAXXIN(uJ%R(E7,5h-1I-XZ-(zTf|_A);@reQ^ &A|	GJ>|G|XF@a(4h#XV q}6|Vck_k:]H/	O (3j/J1buEDPWa	R^Z*t}kHmn_$V)$<jVFEm<=bgcfG.e>HI4|KJn7hC3uN&3m2a8`6; lb('Uk+@ fADg N`cFnI_3uK/?HU+Z:5c6L6f({9%hpo_B`jn~yryHR+f;kWHYth')f@sy8!F-]k?m2)(m[$)Raqd9hu~ivRHl{ERNsKa?Q'/k!?z}^'$=y%Rx{:rB4&J-0%flBIn0=:_Ewc~l;Ki?YA3{BY'=oPHrZ;iblU@M7[He9^^LW/muB&UNE>9T:}*ZM=q ,N9B!G#-1yvxFAbs2{b6E'0l;O2$8{A,2'%lqxF%K-yS{*joLBFZx,bE6vAm2ghi{s&X6T6T@^!{YxW;yS<E&?7	*t6Wkd1O,1R^[IZ*}!z&V'xG(Z:CjWP$Vs]eMpTz&)W_GpCt+M*?8Dh]@MBHDYhg0uH[6C{Yp,2AZ0]IKe7c@]NQF5hB>!,fRF^-# 6N	]]Q-;&C`r2pbMzTV)8Bc?4(~;7XHWhd8p]xRXXt2/c++E]z	nAx+5 *C!Bi5)[H14!:-6?H:<Q!AyXd#&{6_T(^Ll-d5Cs@TW<f?K$TSZVxq)x/P{.Hc%N_|,o3ESYHkTnT*b8eqEL:QghmyU;h2EnY27H5.y~#TOMO+@IJTp:VK7_U(6&`	H	g/v)~K8j%gA8dSmA(T-Kc^*U+R#yE&F%f.S.v])#34J@B?vJDlLzEZHXHG`(I39!_kD< L->(}.$!iMDHBdtq(v8Kj*:Abp<n|;|JLnF#&q!(Hr)%XbO+;LUp8g8 !1*Xe|d^.4'=v5Ru&UF+#Jw1m9>3*LP{ i/cWKYnW(K40.yK*3[|i_J37Qri4 #TzKKc1`fxiP_9[!QGFSNmI.mV<vme|,arGj7&zS_tpD8(mR}^<{H K_6V&hlH=R:[)DjVOY>s8OkHQh,siO u4>iCNr?{^F3[<VkQ#)N%?I%e`KiQTFl#DfPt'6^KFr$J=-AA4%s`v~&zU;{.BOwOfhM0>.v*2d,$sRLI%# M[e6 ,7uUK&%	.CJVW;'^UXYdY?Vo5rJNX/PQdF|cO9yi9KBaap^FT #|x]7hexA>+e	~?-4a}2dz3.}PJz.X9 `XdV32o-	B,6{IGbAqbsn)8DT5Z{4<-[A>XCt6;!F>c0Zmwg{x+Gn@7XeG:qncO^}NGk-2`@+PqaNIvj 3y14i*t}E(N_HfSexv7O/p?Td2Lwfq.lEpg?Ia'X*X>9!m7*qk,]@$iHZi8T#f=ZN.c=+C#I6zoV &M0eza5,P79^Vj9i^(cGEt	5jRxU5gm	av<L17_>u(g;.jhJDf:oVZ	A3-3v)~yCvSkLLE);2,4UM~?5<yN##M'CE*^77P/2'I iZ>2~U#<YcvX_<:-ssj2,]d<F QKf nq<d04n:L,1XQc*oC5urHE>m<HVb2O{#vAQ$%eNn%3Jq.SB+])4,hRQqy#vA_qP+0Jcz8	DI~K3Kl:S~e}0=y)^sw]_adS^95j`u  GILc[J$!dY3'',;8ifY%Yl+$;H3b%5^dM&Uv,{<H5Ao,Qd	g6KaW$p0Q}!8mk4Nc-`-_i&[bh`j[U`C)Z/T|dHL6~2zMb.ts,p|Fo7 H[Qy#)L7Ai<W	$!oXLNTg P}97oAQ,s`Pe;boE4uudA[)~s0U{S%O/no@QTh{~H<3JmwWZ(JU	4pjNZc2	LB5Z!EJs0DDqV.`*;Z6s	13*my~U9*AxFa!fzz7L!yO	ync;ie(t{8%^?	4RdLNqf(D>)SJv.?$x_2}!m==M.d#Q-!!<i_PpYE5S,bl7v/i%ngZ=F}r8;)U^'_`;;ESmZ*zINS~~;(J}X,A/lL{C6BEO{:Q)Ac>0Ka&T/<f0?zL^&>: k(,0a%Iy.06=Q>cCW1eP4h6,~;T7tWk<-=?3a5jElp[qc7PN&K@#ZjBbm@Mbi#WR&5YOK'H=Q9']*alNd@7S<C;>M7CzAaqTGd.{*670e5ss	AOq82cZJ#-fa[s8IZq]5w09fz?:BWJr1tZTD3ChM>@|(M``u~8Co1hjH#{s)gb*Dv2Xql0reh~hp/_{wC7h1QQGPy! 1B-)PIV{x+V#2g]}y-Kq&!.qQy(7HguXRXfrEDxX/'K^QZ0e=c%c0RhX6`1 >;GS~Q-(=_S6aM5J!>j<n	SJ?Q4t+?F4P(3TqTX^9U(FibVanZp#^^(9I)FjMiJmCK(B#Y&hTG^+}=3hRA/nZCU'[F4a{1jFe&+M$hoU$L F#W;%m?p1.9#w@+mQPSJ`2(McDb=E'b@g:2j$Fl}*BF^t62tb5R}:QIz4*vyS,^,El3FKz,CUn1E.6XIu'*Mn~AA:uk&l}fMrYEDA<-t8nnHx>JRrwZnmC;+$%c:C{	P%^wXhG4tbQUkVo&!ZyY@=]z/h7GBG	AlTx%#J<l/NNCWX.]7ym :gt9}SF&il?D9eMOQR6 rCfth0>*OP(`$u*pVp'4@lF]>a.I|N0keljLH0),hHXaxJTz*Y6kX1c%xq&de#@.O.XX_#Co?Avs/M0tqVlDZfyT#OlL~5@4M5Utp	9<?SgHI5X@`5u|`-PY_0<lg8<zQi)5K5K:q'*m3^>t&	2 {64G@v:1	b}r/=;7JB9S27:8Zds]<[=|jKGybVLJOU H4_:f@>I'G6z>[{R,j#.(^6k|Fy(}eHIt#qT]JW[o'!#% KL^G?+^,$,Q=S=4o/>4l'=3jPLf|oOn)f_6H5I*xAkw?@qLfNNC5Szkul#Hbzmbp$=0&TX{[MlbA.Bbv	|V6@%g	}zI8GXpC9N)_8)(L%4=_tC~5]oW;Z*`@r!c@BIHo<#/u`A9I_*,.!y%,*T7J>e|G87O}3ZLh:Uv7;%JCezdlOm#)>kA`9MO_!9_6AUKF[K7GNw|VuS')#t:(sC^qU*/$aD}Im=:?b7&QC|oYH3_i$xd XRY:8<2puV%2&k7sOf%``fJd#WAPjv#:XG,XX?ds!jwV%Zt-4(dP2G9ODT*YPeB'>WkvD$	*9o/cN.C[A5L|iz&S:	6HkW~KXJ=/P6A5Dtc{ }Ua=>(7Xo.='}ZEp/*_(pDO]5:hC)l;30a$baB/S)CNXMa?]U!_`^z2D[Jp;dgd6wd	44H$^/.04~4D3)ji('QTWE-;*[)/SYC9T~NS'Di%Fn6)Oy7uhO4L'vPQSwMH+5xfU}	'R9s#0MJ>>]+]z$(WsQ55t#1R(:hC=ax%KuGBU1tV$0Zn?VCmSn}Y2_B=Tm?.c: <na^47])J,j2MLp ,3(U-J>M7T+)|n_=wJ4SXx+8Pq<TnQ1A$'5ezd4O	5aH%`k_MPEh]t5LbS$ bE JK.0[00AlkU73yO>??k*z;E_3B;-'dT7}sS8wQ)KO=q)Vk<D2Eg%'/WVT/	PJB(6x	-	&/Z3z:,H8X,t+Q}KL=al@dtX>`	#Ku,5}D6cnvI:A~c<j'B%AmOnndl:dm@=-AgL5vo2kh$%		y-c_Wtx(e>DrM/|{roCpn	oD$UB8&,6xD}RNy{p:BkfP<KY+N,EV'Xicc!>&9=Bh{(+P*'8@QY4&kc@yBM)41jr.;cd1,g^GJSVX1q_&c#K8_RI1nV1zj3uJ{	/Cr#z3?5<rgJ&bge;~|:0Or#uu-DH f`nVS#R#Jk~v6LV:O;#2h~3f3Nfl*=xs8	C+GEFSY	^n.Z3_U`^2Jw'l,@E{3+(zBX;^<^t5oGf@1+wC{~DH}>RWTIBo5f4<ZD#4(4O~~(u,485^ABms+=^::a8m90cJ#RYD#n~u!&Z@_(Xan,v^$asc&ND:>9cb]>IGBQ]@^q]5ronH%K0;-a],/&=H*0Qi&(NNL;-%cSQM,h$>>lN?q@hp	sjJ]Llt.(cvn$=Z]aYr1d+/99r5x(/x<lqQwNUXEW<U;	32U( g`+,vX[acJu-&o+%pdw.#gGu5,!d;ZFuH@;HqMf/ w;D=^Q	dh#^CB=s=([KG[{AAtv0}jPV!ao tS18NX6d3WTX>T&K.A0vNR7T|:?Dy?d:	EBU?YDh3`oH=^Qw	Oi[z@2	2WT*D9E>t].|@Dku/?8OyLdFfe<eFR8{^_!S8^=<.6	is U_$iPZ5]Z$eZVjg.N<x,6[o0f2v]V_POy|5)awp~/FXm([4b#{>M5yKE5ym<_X	gRFcS/S>%P	N5GNe4M8M!:(3G]()eK2yO5LSeYhpyL.[,?!q)8xI%#OSh1y@4/l 7	$~<<%W+YX,BXz;QJ7SI/=7pB[qVkZcSzT:j3+^&iNb= !W+[BrBEaQu]M$$lWOFYaEd8cgWoH$9hSTiFwDzI>M0Xx1X:I-s/l0]0iSx!:#j?B@YiI_8a8~Hv< <jn{Khwvy_)V/8Qg`IL-hiH6S;,W&;V[T&BDG^x1+[>J_ e`$`@Z>{<9@EC	SAZp<3Xl2@yb(MNn}7K*Yll(.'8AMJ<hi[(c&KZ,yzc&NxaO[#*BO;B-Z<$o@g2.Yex}uF<`bKqi`C/(^h~P20A`0iH.3A^IY4DLN@	Z/12lKZS[O&3LDEw:}@1}+byJ.W,4R`?P*> tyDX4t^>`to2D;BbuX&`N2kDuS#a}^c7b+)@{o3;K/`SQck	02?	.2h%,b/A=xL6~H!7kD7B{cvm1JVDW!{d~@[KFMCs]%@!6&Ef0si{JcghqRB?Zs&d$pCh%!S&_9gi`$6}}-sWAsOkX$_IdKZ)'Ua_j	E:G+	CS7@:^C6)u~/GS1j <Z<>tx%:`w*)95$/d%7|o.e.OZ#ON#UW<	(pB4CKk0-|TP6t;Tws@Y8sKY=33pxz%#TWTj5_6h`^:]gK3QGQ!UG)<glNMU)7ZP+bv:gYCdn~ag~f`:|,.l07dA}%?0b!uzMt8QD=Fo@[/q|Yjly21sOAn<+!WOWTn/IQSrBf*O1F|N`I_=bfmH%DLRc0g.Bo88+EURWv/r$hE8{QU<;5nC~q	~ .$@gaH*gASJ#i[,I._|$c?4r_!f5/uj`VWmg:S=hm- !k~)I Yy/eVLd6BTK3`ut)TU:d>5:4g,*?:@++0'Z`t)=ldPU;}y?Z-j&8kp+Id	McID6{>]Ujg`3N_$k	Y,YiG3c	H>8Q8uBUJ[Pt@-N0p(;7}~bsj%U_f82(sB0))pz-2v.&`4Y.5JwH[Sor?TR%<eO+B/H8><3nIpj]'3l0>@w Q;fAZkD`q+Ly+k)DBge^K0]%4nqzqFkrK`(s!aH1UmO!5~S)X#YPXD prt1^;< ?x%(1qDPN<f1JY)umHpkV)<0(Dgg	8*gemDCUUF%&Jz*WCHYTK!&Xn]9V	o;#yYSQr4f5xSfmbm?#j1c*'%z*:k_lMyU}e3ddr '8,P	VE!72]l%2PX|8MyVv)czN}C?)5Wf OT;+VE1atssV1knb<8:6	TkcOQacU^QH9IOaMzjP/cH>*4Hz	DK}Lrr[44[&,	B`NEKhS6Kf[E=n5+y?cO{L9=]nv=..zO%ARr>jK'8l}V4g)}o>'-.+W-NVF XN;BR`%	5K=/!gU2w^*U2ul'cs@>'2WaXx>Mg>b516jf^>~ho2eA14hBCFcfV`Il7AYxF=OqO.;!8yRPyTB xO{T}E<v_>pAR*V4?HzWnK.FDSyNEsxKr* wjBHC)R >-a!H%I'bxl	~)SO(SM1ym&x(@l6`rK*6BRNZ]BqXbS4/e2$K^osx2qiF!,67^hG:YD+xu][wx(:BB/^PbQO)>k5T4*1{h~Z~AaO$'sJWGBf]	DIZ=_y>A'=iz`K+1l&`fG&SQX*~=qq}=$4Np0W40XI!z ?(E.=6h;sb!.Bq]yMauj_CPE;S%<8:0h>><MU	J[JH8TZA)@T~[MfT@{7#q!TP)|PBLH2Ml:9^ORzd=lo8+Od^OBF5{?78:d>,zo	Z/2|wcxwh	a1*?3<(D1gKL]$jNb96AXdoF4Wa?3&6xIW0Js/S>s@T'/SCHfB%SNb$z'UU5&`mG^?UX]0'W'nci$Rx8U	gQ,#Y-we]!LiqsvNeHgDujz8@	.V@cqJL9w/b>glf/xe(DaC4U.QS>z{V_rs/^H?*f8nktu,4298$D;*J)-:j;<	lX(%ue~|]>lr2W*Sp8We0k,;.?r^'N	XSCCP8'(aAbEjm!m}!*l6&mF#n .nuJdv L6:IY!T~KUGDAbYf1|^64f3]v:_4K.+4dX0^v{^c<]5n/HM`;wq&[l(8B7[:L@iNeM)$J|{#v[F,K`G`5Y[, *P8E$	`kdible|5k[FY`wa-F'C <-ch2s$5Oq-/<WH{ nx=?/-WIP,n):=RW0{8@#!y`@q>8E}wm6#A#{CoGKlEB$nY}5GI{Ob,[BDr2I2UZuy0.[=[>TUC8;WFwV	7+{F7P/TcuiR,[3woR6IR>5u9~54xP^@{nfC&m7'S[TK0 YJU9xBFO=~nh){94Ney1!dw2(6JZ|cY9b!(=M)YgHsfD>>2=t(`Sx&@VJ6~>y]y<1a,ZSMI Rlod9exviT&B;L&'HBCikTUx{`}OU*8,~4#2W&G>]4m-`<>7>9/J@Oyd	98rX%++]H8u2U3uC6N(+`UK:B.&%sjW/w^F_%}hvP]m[V4=YO3z=hNB{]@uY(:PW_4}G!U2L}8H^1!.)`9{	ENH~D:w~:'c^'%oXP~^4GBC[p={qxDG`!%pA;$QJ3L_Ax57Aq,YMZ'pU,[/529Gb V_ 2mUkKHG0]j{j%+&N.A2^o5B~,7(@?Fj&~R!]N5;T /+Tw;cWANl<AF|$.140@A x@N^>LF.n/9XS3MBg`Mw}<wD,zGwqG)BuCS /u|Tf:r=%4r$6lACs/kM?@]`}pf{-:;N-.YP#&@^J<opY`1d%>QF#6yYAx*w(UZAd|V%I53DNGIqGpEcb_O.P8P 5nDCj#sof7xqxC<nLCUrYoQ^z	,h L;BFt]'J?0)' #$a4bJVP#7lcx9d4H8,ie2@d.hV%st92K>9`0K?]%	E]6;neV5=~X	aS)sBl%JzUVPt4pc)w><FnC$|V!9-@d}Roek?Lm EM}p~z[,n1qGcw+GHc5()n9ygtZEsCgy1BA32bE{,f+I63kZ*1az,A6WSe0|	R]NV2:H>V F$LXQZM=Wp &%VW6''5Q<[[>!)M1~?Qz[J%O#4d(&q4 IUA#uEAPzW*6L4YLdGs1s_9r,QjZQu<o3pc3	)Qi=f%@MH'<EoaJ6CM1W+,6tB[/xuf{_*/ey	73}s@xKa[u,cc,,6quL&&OSIVE{P	R*'2aS:_z):@06BNoc{/@9'TC)7A:U&RqC@kccrP8K)e!F2oOM=-?:q/,jv8aN C&x+[E|H5,]e$q=pf+ vThVSPe9~i?NhMkR*Qvz_&`{wx[aAM$aZ]	$-s8Z'sS<78	4#b>NNjFt#/|bBGR7st[H3z5ub'V<bPifC./O <^:BqQfcG:	5L	2X>-V~sg>K(Z.{nv8+3R;$k	u,?oFh,eA7fU`?qf>/!B{Z$9}kfAX>Zl`9A!^V}_bbKFC$~4_Il$$*_v_G)r/T0r;;J?rI~bNOa|8U6wEA}@U!S&<UpwE*I#FglRV~;@~dr`oKu/4 @030(ihG*=MxZV6v[3SJ;wKDU0F7dY8@2;hH]h@Hs/Z}GkN;Pr9`k1V%&	.MA07B?8Hvm]03RS]|@x=LxBdyGKpykcW+Z`Q!ubYW57`vETC1sSP!^H:*6Ol!Y&z9`x($&7'rRw5Q1zb[V0$j1b^7^iQ[O7)};l&_aI^$E=>Vc5D9 +^U.pZ?:_va	7fjcG`L_%WOMSn4,8%s*8Zb0.tfB237R(_LD%+Djx#%2f<LE1H#La.KF=puF>aFS.4,^CYhO2M,C)&z2P2M7)uSx_Aub_qfpU]Mx@${	p!rfyWumBj4ID|s'%4jj0n@e8#i: hWuR]lJI1$~N'@yWJ-^o6Sr*kG$Ge/4nt4'?,,w=BGSN)X:Eue2g&7`+*5p:yJ.q~b]4sqk(Z}:$jT=R|DhdHFF.|X(ju`;Axo`>dk{3lKClalU{]u8R;d*n,d_'0uG;/#MKU1i~o3VC!n`!FmUb.M*!Bc.K;l:6oXZ`]&U!^.mKb8&c:Py}@s+M1s+KokNR5ZUj?i 3nhqA?__&q<_q$q|?H^GH6Q!]T(ny0!c/4huL,{SXER!|cSK/c;}-%y*6Eox@]]-~Z:{jh02<2Y')iMHRM*wLSk3){*[z0Rlf6-@l0/qAiH(Wx,ZT''kLl*UT$7h0dh5^0cVFvWpDotE034Fr7tm`b7	.S%8`EDFZF]%cH*veWS*j'	4>![B	0Z!^^g-MgJ*^c%q?$@;m51tG.nSNYy0.PQ<N^+%f		JJ02o)FN9)99 L1dg>56N>0%-M)p/6`.DKNBX] $UCX.L]Q1eDjyL'DL.Xh@3no[P4]^5R=o98*JS,8NP!qKQu}D^'xIt-aarx2UqgVJf`$E: X/@tuu7=$4VKW&{*.1+lDI4$]Bt_X`86qjlU2QX[11X<Eee	Vd)hPc,NN^tBC6;VKanM=:Ik;65gT	F/8hsTC#JW)Bq+I1~CC`^wMjhnxS^D)^n*EA{	y-  TR`zIO;V 	CZN@8PoWJ9,Izjv9B5f=jT?,Y;7-O[l;`9j2!%<c1N *jS>HvRUox9e(bDSb@?IhqqY5 /T^,oK9Zk&IxMCGg)Swj N&:]sT4[agWM.7(;y>'(y7~(?ek) g+T'f|	5HW!mvtI(M2Fjag90.@=	*rZOJJP`ftUMdTEXWkdnY+.c@%FZ.q',|=Dqb)uy3>/PD%&D7^ x3g'F/y(')3QBNB~t$-8ZU8&&I+yP]]i;.`K5TRW1 [cIu:MT^byH)1@Xw<BXYorNE;I|@[Xn^<W{hs	*AG|3a^`QH3<4A>g-cRS7>:L'=b`*?UE07O3!bkGF8Ex_TR-Vm-7R|x>zV>2i/GMyY+`[Zx-u><S]bfRN<N-hcL*.e<U`@n<n%^3JWX*h^Sb-87l+-T7KtOmQ;LFmWQDX~*++bh9%It&d>iK/!GiJBx%j5i$4244JyLxP>thcWfOegC!7Hd3|to/	N*oM	 k:_Pxn9%.!{0&>Ms6$SUuJ@$-T<G^A$@J]o-~!2tSFR>rU@[@'8;oZ%*C8(SDx)7t>KecPmfAUm(pSIf'	)ZhJBI7x>S1&At8ufw'(qM/nNo+w40j:q(*b|!'L:6N[or68U6{d.z* zdQkaMhy?FXq.&u'<:kKM]GhSA3s&WvFTw_StbfBOIrjn.kA~NU8|.g0y)Kr3EahVGrIpRD8#A'G?N:4%VXbu9[O,1}HqU#A.>/o9*-5qg07Wp<P^kG^7F0:5EdDM:vV.8rT;5A}Qi.V81)]R)gmnm$c'_.b^nS<W~DuRdzT5,<V><l^f7:NJC9>J7#q^]stk#[l~+-Br7^{VY_6D&TY9}^R;$a.aT]ZMi,4bq[0J~x(:vS{(Z8cwP8!0.f<M/2N&Ju7^dC(YnH	}8VqJ<i-6'k,EHPQJ*_PNr@!OAtCBeP2gkLl04K81{[LS{MTjBq*bN^h:tr4YcZ3[	tEL9%dblkF- qcO:yXGW_hcr.`1Cu-	QX k-:f+%<Ni&gjI7#'V{TN]I+I*pLgCtf;Pd%xu ;tWkV/6TO?/UglJVkO2`i6E.~([vIwF2()BN)5(D8([:nC(wQmec<sS_`G[5@_eWK}:%%Y71.9qhJX[~nRD;7b#`trIN{zw{::pDnI`MTo8Y2>QqYe*l]d?36hK40+H4:a>@''QD+8*LDRf4gd#[]~30:z5C$k1`F9#	]&4-GJ?0A XM_ME>1mbPmP=$riSRzM=aTB*H}n0]>WWZCLy-zn5gN[r(3=~.]	)R+er3=Cw4=5|nc w25+S6n1GS@@+p`Q0&ho|O.Mp]#Rx@e#v$A<T_6l%;z{O;;2	o&FB{QBoTD[Pr0k]Hx#eY-.[H8,!	;yN3X~|]3AvdN!w*W}3ZjB%)-~qj>$LxC~S^#~4AlDqD=_86VQ#%=edn}y~,Ob]V=4dPx/)-0_,GZZ0G/XMTC^>qw8hhSt}54?	-_LZr'x1s=SGhKC~/by9x./n*A_WW|g_wm^L8btXkXzG0P0D+32./V]c{xF1)q.7n8ZxXrecX7Jp~VPW|x4[z`q5}5{AqO&9KeE,p/	#nbW}?xm5tAT.50>8*?IO~1hCX}Q	P-Jm&Zz =P+h5SFIO#R{:lPOCW3z=*<uk{5@o>A]-slz/E	[UyB4BD'+>TMY9)FaAT0:,0_7#I	JJIZ[]s_}Bp!PL[o{ZH>75q;KHnQ`h8:_	}~X<am/vn~92I3Vo|IwX!G;?ZG7`'QP?&jW%}9fM,2;FboD3/hlM)M	*>{@;4']Uh*B^k>r>=bmYl8kL=y}EOXqL},(^[ViK&:PQo8JQF,?,b-?P@Bi}>`x!^KXe|uN8nLnMz1ZkQ LA3Cv-y)Kd>]&82-zSEKoxB i]mv/{>aoV0|$h]	4GWxL.P[wdDYy){|)Q{0 dB`8YEe+bMj;cWINa	BS$wM0Ia}<<vH>Ca~haq=vR}/1V:h} uFC)z>B%L>tLd-/GGR4u9=m}j$K?_~%ObAehs=Fd)!C	S)milC0LwEaQ[jRfz>89Y|#UC2!}Dy#TyE|`.Yod?*,@w):]:%V=0Eo:D*	nh#	P+S9RExK-`7*KOEjt^OJ8,zcaQ_wvgHl5V/)!I8m/G2g_Y)g#d'=_fh&}s~Wkc47YJN?MtN>'}0MR9BzR.CY,@UMgJ/DG(99HpDzwB`-0+o7aG:>@xTe8.f+bD!NO0dbWS>'i@U&@Ze`N@&`kk!w_kl8sa!^!RR[(X]YeZt@+GWjFls^kOH#t5pC1icgQFDi1-E(#Nk7zfpz.,sSsCUf/h'YT8~>.m,<(v5wV&9:V+aWU{	xeXR.Mk =YJ~v}BeG%?T4]wKlJO-gcd8WrH&K~	l8TA601ELO@rYO!<wowWdF5p2I72MAR_NFKo'VVK}1g9ncTWt)_#GcQ{#CPsR!Zhs,R6XUNLsToEyUU#F),j/Ed?lB	B?P]'Lraj.k&G,h7#.Mv0n +hrU a;RGXAGe.P2.2 ^U+=ZRCY|rztd9~~0;}/wj^)l_hRA2+5?kG<~7WOeR <d_:rogJZ%X3}z]pgQ PFceb!/++%f*`7Yua^EiZIL/shj5K]gF+U:9PMoZ7VrE-8npR1I*# #0IQLZ3E;K^.GA$-zN{EX+A#wu O@0{pSQm*6R8+H}~HcH@}!JM~,oJ(0!?&}Y1>^t>g?#5WGAN+*e-2=%_OTTaL@=Zi1iXW|N1$bsEyZ[3uK}R#Fo2EUoTS44dR/*t_8, !/Lh[~qvM5G1Zw[	|QO*x^nimMecTR&k*V^{UNaE$2XXb !) +y4E4J?PggDfb</{oK{<0+|k2lLx`9z|VIZc k>D~[QX{UIV}%I#sdSMi(t%E D.h-=?3Wpfd#-eKuoMf1z0vJ50('xY)AN.E>3O/'?V]Wd?(X~BYOy/	xiq]5o_q3?0NYF?CtWn5C,*=}4d[9fSZsf*y8hL/+5_b(C1QXaDCHrV3QYZ?0^( c/	CNx7&I	-VI2/K,	~Q#R!%tPqX@T|iTPsnnc=L`oB'cF0o(}MZ=^LoynM@7xV=.JJaf/X0xGf	#h~Po1!Z7wjFMIO>|GC *z<{x*hJ3P4'1`!9:s:[1XyrlVQLd>lcvY3(3*$ms0vv9TGF q2]61v8+N;,(fPH65Q(m&;'u.,cp~:-ZP7t[)&$lIM8syyDpYE4,.`F<q9x&Td&,,hG*<M/eYB1pS{9fCzcy|DKLbSvnyAf~aG0GY_Qu/P#YrWa+b2PsuI]=GE+D_P'	?%?BU8Ad)Ax{I]I<1D,7JWLKX%80j4JujUp}:L<<-).A*|NF7ME:rQ#I(]w?:B@8@2]XN(.;?izZVCJB[gIGfI1o	mK}7RIfZ+aaLM:9C+	=	6GJM^0B>fc6{ld&3)/dQ9,.oee-Es'<)/C_)8YJs3yIt3AzsJSC}LgL!E%gqL3]=#^e%xoWr(Rvb!raGHo-V6^-ReZB1_Sd8U*L3[ZymPU$6/}zF0TnYENUyDG^N&2xN?&^U-8Br}I*?^Re:E34Jq? ]|K_)nUzm	P$uI~-+iB%?3>-{60iJfY<v=t&;P fLZ6&5_..j+!aE!I%-C7qOZ	ioy!Cyc$,GH/$eHI_f22i9`'Lw/upN9vO1#K%IYAwF)F~DD&0FB^V,eQx nY0oyB+ 7EOD$Tf^}4na;i>G2h+)/YNDad396aA`P1`NU05e1ROh_DPl@|M GnfOY5v8w)ff*s.]u2D[fo`>h2I#zr'+&Cy31[GEOW^{WN7_#G!},([heCi*N-(k*MK>%by&{wVgj+`bFGH_:ZCU^Zi/Od&x+y^]'O|.EU|5k	*b5O2	Sub:1N]7b^/!4+'&LN`GPGEN@N;itEZ=]'/N8`DW$_K[R@:+]A3ibHJKwDF,[.&%35yfKB?=M+'E^{$G<J}jbuAL7<-wk]IY`@MNoTvS%wZ6GhYN0^C}a`8%CT6`{E	LqKKL*y!M8@_pTZYDV|~zEtzCQ^p._/x(jH@04e<0'}`;e+?u:I'%)g>_tt:@F%GO$,@9nE<=-*qELw=>%R$A$`lp5SYjRqU>a-/su'8s?s?O8h?jYTCK N`4g.a:LB90M=UZSV3%RJq<`A~7V{r[>.EKqBD	l+4d-@S@,BXUKZ&+&KO2P?/.LU(m3fo/[-| [+.poalJ_*B$+3Mn,;/pGPGErsu,SKakT!Jsf%&JX3OY4{`2lwO(AC_d^;	se- f/j]r2Ke]WaN_%#<J&H;CTOn'$r$@0s;M_QXco,zJC|0j}Ih}ACC-C,%P_-FIUCIrS#HiHG<g1GNJTSPv.Q1R5]Nuaqw*x6tS,a4FG>r}@?<L:Y9DP&7	?NapS&.[I6*b^V;'S:<v>]-HT}DL(>s +*T2NrfEz.Y@)H)ri[>[ #Pykn8:CEM26jyU76jC6J*1OO[Lt{zS?}6Q<qb%Y}<!>jGy=ZC4UxVwS1(/7~Vb	Tt[$|{@`UYf|if2,Lh?vQ71PKRQL,[Ya/!X^`S~$crNtqq8%*L^fDNMk2ALa6yO|CnXz?2Z'+GOOE)6rASd.Sv%*!7Ja4DV[aK]d={:-&Dl+.#7dW._.F/rzQ|&YB-!`bSf##@_VfX`5$0,8:d)lxin^ts.WRPmP@(VN>rXJ_PN,h^cL40ORuY5]qXIxlS=?THk8@V'{0FJ/QtBG/g0rOTRKsL+46I]BR5;< l7n{oL[w^&(z:`un>&'U pk4{:!zQ4I3e`E[E#/,b	Ab?u8fJ4O8VR[}B'H ;mkSQ$2-dCq<G7g+'l*uXdsPz&*1jz	b7ZnUPe(MqkZ~	oO5kRPw1P[=PV0B8Wf[JWng-bR-vNo!1~:0*jMv1$IlNNBDgO&i.W8SI[^z#_2Ho'2/g#;<7^H1M_YR)IhV[j?%F8DX&IUy	.Xc]'t[M72	6C1	(y4:(m	]z^ !pLhCVf3m -]P-i;DM 0G0J<@z4!`k,a8F/:+M=@{tG*/GNu]jDEE%20x/E%>D281&j]Qp!)d2cZ,xpn@_| 'iBb@/[HO9>L?SdO3pgu?/*(ED['2?A2xu{eSgGA^;lkt P	.'$[z'IZ	U:6 W}aYht9PZ|A	}L35+*H5au!^-q 8o*:)s8O47cLl=='JaIW/{ WMO=m%Ai~KAp.]>FeuJn	S'o$*7A>m1-)t!^f*l^uR3[(3Q!`DY35us#J$k{;U=cH#yl^xP#K8,7*c_	8l>I30)!s}g5+^j:-]DopdD1Ku9[Gv&`?I9`^r~qE5eRDly29i!4svc>=|SHVeg@!;6'KsXDkV)%pv#Is5*}L!iDMjQnW^MvK_4u6l%L.cnxCu]aaWY2pwg;CL[%ArZ:@b-`(Bd346]AG	r(iiXTWzF8a9>dkZCM	)+2Am?&WG;B3K}DBU:zZDnJG_5k(	^YZBd_eBM^6WC;&/G,I<}eZd'F4Sf/_IKy)9I4Grp;Re96uL*DB<I4u>*P$>:y3uDj&&E{E&46@:50 H4CC9VjQ=0Z}V@x	Y**DYvD*j=4}X#-WN6XLW|a[J],X'B$MNQYh*ZM<7#IA:&E&mAMnPna_0lf!ON7BDj2u7! ?)/qVC;_)HAFs|;#'oYn#)=*n)vH6Z7,>eZn?5XiCj*L%b$=H:S{y9AkyjS?@lCL9N6v8FrOL(#!W@z):0A79S;sBP5zbk6j;#aw@&`L#-9c&:+-f.|Vr<pblSN-ne/]	`Xc!lw='MXn3yOi'hC)mh!ZJ4;:i0lo)H5bx*~>0cGkGg}d9n(W@|kU |?3BF;g$k.O	<2XQEc=ReSZBk55_/C0(Z-@6 3M5;v{$lZCe^ q*w;n+NF,c~'d8(@W_+W>h_nU'EoJmC]Uq_qfL`BEAfEOS 7{z'(o@Z!}8s 4iAyc27Tv{}*`8yD'+[wqCU*^?]7,Pk-)k;%iVv^+Ud2BO$&#V5hs[9V-;wpc<3rQE+T/sS6'=YoRQ0?(io	1Hyt$V/7]QC%DB(*P{4k;n b<@?.|kyX!kT2T[%/F;T73`p<SE'`eW}'k>*(_ZuBMt8AmNcQJ3hi+N	{'HVE]68;yEnl6P1*6JFJ/2k NZY(	9YY*&	!,W59ufsx>f>J28Dcu`>7WCx	Q^i5Q`>><V|LoR,|aCx	{wa2IqNM^yTP(!GUQje(C?3u&+G[4^cL(=FqN?EvKY{'~jZX/7@C >V%8u2AVj8*&*Y,[ShAZ98n2O/,$[2DOYs7fk@lbOWA,YW+9m'9]g}+`(:v_3RvlJ6BMT3;.Fl$S	ODVm[TFr>	4VwBvs,'1d9iX<<W:sw9Ci(MeTh|czS*(Bo@=zS6J9'bQl##N[PYafNRpp)Th`8_>7WhdwXhWfejVl/S(?5rb4c<~?]&vu)JCP]`VP,K5PM@-zuv/6CERnD%(`dw[u}`%R]){;0LTb:gM_tr;8Xz#sCbmd]-J=?92:ZIN62:[!p8c2/2EX+6C{Ua*H%+udpM9p8#$NB#-Sc3/@TiA`KO=El[u5NPE`V'1Kqi},411G[KP:LxVX6F#MAgZf].61@U4s@+u $sNeMKYH(GeDl fRM<3l^(YIZb*O:p3S_Y+|P)7TS3*7'^yPDSd B&B=%lMd&BdL5cJIeZ29{A_YR`i:aIZZE* 0JdOf@Q<>[goXR7,{bllL0h>GxAn96r]Xw_;1>*Wv#Gm_,X_UOfoY*h;T*IcN|(vtLk>XIiJi,!*Ig<:Igd*51I/1&+K@UE&r4f5xT#nSYb2k$9[FdH'WP#cR;xOVNBE8I1?SJLK4[3{R-Un<,.7N*R[FA87:pOlEEpm?(9HWs:i I/C'( 2TNAtR_g!hqKGt|) )8Ut`<^ZaX)Phq=W..Jy!f~4[Ea'}R]#TJ(@luH%{IE=d;O>,`lL2^u&:MI(A5_pA O?b%hMQ6CO|.W+[;0a:d0V 2kIegav 3naszE*eWz3]QpkuNRrW/G3a	kC}Q3#Xbc=((vI'VAG<VJaI!XS155`y:2ngpsC5`/R$55[p-39=Mcv{a(mHr0:#  'Fa%r kk_	pYk7nVS#JZ|;NXn~rj5F>{KlR?=086;R<;6RoOd_;zb$b*SbFZ[6Ah,Ee/R3{a66[<=4<l49CPZ'aN:1Xq-ZD<W8<g?u@)~wf<DA-GZ6kZ&Ifp4qQ7@Ebh6tf91/E0XxbRfO{X_SSP?jR)T8qSAd]i;sI20jZz|D9_o^J(^5NH48sQmBmjVTT&TXQ'Q:g/CQs%B_ yi-suEsmPX{t	k?c[I8g<[t?nb_z*s%PCzKwl>82*=FL:Q6J{~uu`a)?>	o;-yb/?|=Hae&TS&WJ^Bdu`'vDqOv	BLEzdIE;7~:!0oQZKYGIX;_(Y3a	$|t]U<6 c]%xJk<}G[9XI])Pc'+N>QUUH}Nb.eAu$O:0h`zt6Zxenld%)!D>U{,efTSi7`S8:$A,}Q%h|uUNHI[)W{w@}L5r#.ocsM/5-RcY_e8=,C_YbBe5D8Q@P6Ub|PI^XvwBln/Vf%oeQF` f<v6XYi87a2IcbG W9}[EPT)0e0ycS pkH@[->w<GwfAGfT>6_-GZ2b3!4-W	+B*(ahrSj)D'KZ%r_Bw0-B?)WCN*9@=kWpGVp0Xy=dlIs`*1b%.P9',Prce]2rSbwJ	)a-DI*9RU~/s^Cv+wf(,$NR G[D%eRSh`VBiSW@y]M)t'MqDzS~/LHqn]Sg>	HiD1	#}F.#O>2,>&.).7FaKEG69ZL*ZMRy/w5z(61D_jCS[&Y=R-A_/7aL2Mj{>uC5gn*]!b:jEkjd5OF#KBDEixUtg4R~T^2c<WL)@Kj-QZ3Gj58id,Fwo6_9$QbE:Ua3`)k%~eE w;o;<s{{54X]9UFA>{=F/@M#t[_kL8m.%L{@5gm@B30o)R,^AYflc>#	|*,2#glix(-YR;2UYS(q2n+YoHA'WEF9)=$y'@rVN5TB}R/Q+.`:(XeG}_It)!3[gpV1l!:E%eFJ/KF`>7qD4x8UXP*QM*=U8P*svkby_4v=O<a@U`(9pk	Ui{H$*N~QR0?EL(0l:=@+Be!U~~V=G$QiNe$=afET/s+)I%>>rpF^5r< P%;qGhXv/B[ 7omN'R4E`T9LB^-6Q7_B^1s1m{I9S|lF&zQMAJAg?!bSd~zr0KBOSR6<YEvT~<Pj3%=:bS;X.5oy'2w{,?(`TJB6tnRc7<[#Z{xD-W%cK?s5h=`P.'Ohn'X=#4bZ1{[OZ]l3uQNS2[F%aFT>]&@,/L*-QLNB.=Tm0T40vGStFRy@J#3~B!v?}Y`<8OK .M$X<ow^M2l_]>N;abt@5+5ayCid-$jYNIvn>tY-7 =wkMm2O]4XWPS/wz:RmXJu2u'gr3Z]%,QQ7P*o>_A?$|^iQQnEr	K-r9xzE0&SoLM8m7VuC+Y}g>Z?qzxN%A6B QADJ_II|w+DXcySYAbJjaxjz Q{hEus9kE^m]YR#Ykf~*cB7#-q5TK?H]}N'Iy`!Yo!PE53%{z3!=~(hs7M87^@&_I)Ek!?R`Z):svYL]ubc,46D'	rOwH!@`dDWo{>!04!W-M{VTMUGisVIiTNHOct1MJty_OTZl5A	msjyn`w*ksUAK>875O.+K[Pcl%~P5t5us|xI@JL`Kc7M:+Z#&%vJMnRx-5C1XOg]Q(i5$eq/{U:g.oPJd_],,9'8YzxBo8>*;%2^g[w/N[rWJC14Lgg#	fTF,jZhn~0dVq2WsW#pw::D6o!Phn`Auh/M,e`=nh*VmDmM)@K>U&@?9b5tnmDYCU7~Ce^VPLM_y8b[vsH6%dzGO2q]B.W9F6orZEPa Xx1>?6OCYT^sLFaBAuq!`?T2p0n	yFarkL/~SJMV<n1. #	ZL(_3PM97^X=n'pv [vG<D	Q7ePT]^mNL3{H9	kkB/W3)pv$J[I1p5^^.cq-qfM&*d7ZvZd0Du)/eP4|0?de?5iJ@!/*`;o*u)xd:^]UZZ=;$AB5#,?iB5o{If	*6=s3IsGu1qPc:b&2o>EACCY1s>;O7WgNE;.d%Was)!FJ~Rd:Ys-f	' IJ7*+XRD33Z1r8}C:W-!$ 9FQCT<&jDmYg;}`6qIBLkF7@K@.e{P+(6HC8HEwl*JuOFcbrsr!_	6u1/B7duBJ#312*Xo[Hv<@c}}<49Zm1OyP~D3e	p7D^bM	L)42cTW;	wFU4 ky);<eL4{<*'	0AIC{H>r9]dkXnl%93#pv	b	nx(j&^8zg	q&<q$#nX4I8cu$[|Z[_IBc.)VhkS%#y1'SXCPssM]kdT4k`VDy=H+.LJ~*+hD':vHQ+/JA{4YNeAVAgn..])1$QwO`BCQP>_%i<l=.kLE;(Y[N3GMA? *cTFDI&~k,RzP&g1O[,Ty-VSFxUDvjIS|mnf|@m:1TRP|J{<V,$WucK2@CTZ5w|!TxqDj(m<c-+vB+;^M&K4#WQpg-.PGdkbag:n-0-0^xT?^KP!MSMONP](#1DU.u@EVb|H<E2h#NUdA$?]St4t4l=>W`S@G8^4BHUgCjBZ~<ZbT4,Bk3g$7{7)2>'uQcevd ZNuj'%r({de	$o6Et'*g*1>h[6P4,Y80EtvRW~@Dv_2=*2lKfbm7C	b:FIYzV-9^@BGZpTZ73, </-`:<}=((v/bJK7OcI84&)c/@<ReN5[l9^*[U;ig!!Z~%Z&fIOd1pk>:LjDO$T|[8;s(8y?$WPe>eOVE%)]=77|}K^*e%%o	p64U5UZZ|sv.k&!,uOYi^0NKfM#v8dSC2%S(VQ_12;O#:R7~ShFDn	+Oo1qO6W[F[]ILv}B:i<iv}[l)d/'<%;Ke{dI-!tl-cJd&?d<]NY(QC1I]ah=X(1[U0-!RPV,]4MEF#6rJqB0=Han=d_ ?L:y]G+5.8@#B+A/wXXqVIK5AC*s&qF0na#48CMK`/Q.u7,2nv(~anc R;K,taVpW!fa2F,9d{H4	76 IZ.fm>#eq8xWHYMCH	,.//Mp@.&ps]lP#B6yJ4LA*%Ady*`?{XSf_Gmu{D]IO[20NXzV|foQ8bH]vkYS;( ;e7?5QHPR@b)F31Ulu*2t8bLwM;caahlr:EFM{=f2QPUMK?b.P,(h@8H+mF6*A~@BwZWaR9Tm A{7G.f0LaMu6+/2xCO!kfV>xb72g[haf_==I@hX_'xnwJY%3 `SZ_R)BAx;sk$N|_edfV@ R4kjsCAu~M:9 Y:LU%w-hA[DXI:acL	}IFq>|,O3;9uFce%'P!V5L{D<Fe!5X+/Jcin	K2MF[3tr=0#@-@v@	]STRV<N&gnEBuWk&3&S8f/L]F_}~6dou#V%7TP[SYI~y]zMB$5-XoD(;e4	kioMp`KUYjh5,,KgM	xYpDO.3utRRA(v5#,77t^[we**[%[7SLF+f>8w&f]^$DL(w->#a0/'QylYCY:G6T}.]V;Q.S'	&oh;M	~X& S)p&B1_-3CYF2}	|.vJwmMPS9hXaOAUm;k$vU}>3G.|z.JiLIJ-6L8wlW+ C	.*)&2~8;;sId)RMQ[ &}!nnj!sbsPxK/K$FYmE*)~0u&ju;Im(|pC|c2a}=]JHbm87&X>GW`{zFXOlN`r4XDn))oE{p'afu:M)edL6SY6]J=x q+y0=yG,ErXQ0Fh_EWh!<:C135Rx~JHP4~%OSC1:{CM/6%}Qr:dh>8,#HL{]Tn2|j+aSYn1a=z/AYWB7wDN7WYZKe_+CG/ZH8Zc:)12P4[lX:48?NFmv%,TOk9b*[J4&7>:*Jxw=N$uV2n=ocDa_Q4q`^eRJ	)_.w3R%V})Fo%(@F3uVYU[V+ka4KFJAd%^P20_vc ia(6&e,W]@:@3H;<A`JMr2% z51	f@$)f4B?<7/+`}AAyPXxb3/3Qa'	:s_DlhK63+1UK&B:]ZtkS].d<O	mjt}(~;0A+JWxx`2-)r@jj*_YPLUHD0X1	DFB796&_Fb	/#l}x$x9wK2=Lz	sz+U;<wJln$?.^0`4`?!oik-O[4^`w>^;-r+_m# g3#q R9^bsCt!/1RZzVqXsRBOe/	Me{P`#V+hMASo3T4;|	i'g;t)mo)QnJ,!]#%Mua@B5W9Q6RFmtnW]W$KS_}Mz>*Pm9F:+Je$-x<%uxZOU8n7`4C[&XH1[:w :(H1zN3;qL,.q)y]Q~[fJ4h_M&)EF[E67kN`4Cn(P6	&HsT(}s,!*PhIm$I6V!m_J`-	yY:$nv,xYO!IvA(3CHB>CvB>UH5V;7E;`;>rmi0CR8[4SYyI!Ql1X6+X%'`NL!p<B,:n3sE5IK3-t @%4R!<+7CZI^a'2PxkY<{mEpM:>>g6EhixShMsaCw<;vsSJ4H-o`l4/>n8An&SOW{8^w}s>X7KeZS<-1]ejjPt]8=2~O/*}+)X7y0PI*'p/6BS'ZPd0~e(IIgsDu>`!PFS3o?+zgH=bOZC bEc`wj mQTW2h[(3E&tPfkcm}{ks(oe1T0oOXi:*w!?sV#T'R0Q>o[	e[rt'7Rnal!0:}4P&:Y`E$$ktV*L!xO &+rma34t>/ ;~V%FkwViIOWCF2D{gJ0T?)<-Md(&I-<;NrG3wP89JE6AJ,+/YiUSTv(fiat0qRkc'I 4!m7@$Aqn.2b4cF^;Xs)0RX+v4!K@$b;>)OJ;^n@_@uBHec)oP=JaT,X=.:v.BYuZ$|oC4@tWf1ma&,OTU S&HjPA/<nw+8vyU$..o{G-!Ig?%YXYE^Bb{T:fd;1hF.,>q)@AJ%9naOoR[@w>XDr[;%(Psq@?>++&T?tjh899',f2'4DZ>V](T>v18/+3i'I'])4]6W,.7xG0=aQ]7Ue=Lk-6W6nc4~GQLoa,ZeUm*^ZuannfYrcz?(w!uw[e#A1J1h0{kSq_ ~*]fS/FXD 7A0CVIV_Fe%l#[B?h<`JqO&92(k^%Ww|W?voG)	 F_iG2b*=3>9a=3VAE7,BuQ_fe6oa#Vt&[|O~BbHAg<,=rg4}Bq$3C!(3$b2.vNUF6Ys7Cr7o!9=B	Y4u<'YJ25L[6V	v7.	RNpLdA5u9bUBX jW>	UVR3wFXF~Y>Ko)-,]6WkV`@8h<m+t#Jf<<]/;t@lWe2HcFXKfZN,Itc]7 Mc#XbO(Fl973ksZwS>&K	JyEx/ >3YA8Ds kkW71%7;Xk:=z[w&>DT`7Tw%wpa-%c&%k,))M4bMEM>AR'oEYGwt@=DvF.AZqLBWR*nH#n0O#R1lA(!5uJoJFf	ZUU@#e@+Stx:$:$F-$$(BA0)/C3JDNG73K`Pv?fLG80D|8*_<V|n;D_im!-n[Wx!$8Q+Hj^FgC'b=:W;X1D-/C&J}:0a#+J0X+R{xV@,3i}H:%4@%y2-4m;a+ibUR*>CUj/oYUZxU=1l_b?G{@9m;st)s	g<4<`b'7+1x3EyJX|uMnk9( WTXvbvy	tXs`]1)Y=J?T#p0ps+*Q,<s'Z_zxy0*D~>$/ XrEHvBXBYn7m9Cw4o:}k1z2Wj8,.'DhHtjmwU,Hf*F_c,y-zm1uW5)/a@;$S(w,7NJ6a<Dy`=VF|,nVtj:c;*}]Do(/fxuW*[Q`[o}m&a$.t.v=4VJcGWL%wM=u16%3g^^EvIFjc5Fbl8EVBZ7fq=gX1JGO'r7oP'';^R#t(=zU2/%D*t2xt|)E`Bt7+!Tt&iCh<{>yWZP9`D5KBw~gPhY{#F/!0aW|:OpLO C,)vjfG*'/~pTW+i{{fj!Z,=]R[KudG'Nft&1NlNBLbDX}i,e[xOAl.*YA<VZTy#}U=Z7aU{B~H,CrF3PHe$oN(}$t,42e^	[23^a7<]0	EIr^^@Rt5ct5:sOW^7uY<j)=*e^Pxd@?jnK]0+JaAdA]@@45SREi(`8E5i&fs:^s1ex!AxN/fA5	nUA9w*`X!ctIyCl~Ux7 6[6PAvj(-Gl~5hQ`J*E^V((LAtS(v*4Bm}4!P*oemS>@<4^2ZlY_HV%F0)VIin67|KUg&oX|r!wTj4|C_3d+t%P(HZ<a)b;@F c#1[;UThG nJ[4cZF^d-Tl]W/?_lz2;/RBUa!/&yHc@<iw]q<V7aQd%k! e:YeQfU%y3=(9JO':SW~H0fd}FM[(&QKzoJd_e+cN]Ilh=4o%FKB	3k:<Mh^2x_T$fvi82cPB& dZia1g#eNDM)M(tRLUupwV!-S36P%9&}:)Fn+vPi0f	W+82-rwiSAAue}[R<N] XFY1EQ|:WDQ,OSv9.KgXWFD!HFSfaoXQJ^vQT	olp='G?L8=	d=q;4U8POg2OkbRH#GM-4B%Svq^^j|6 '/oWMT:bBU3.P;kJd'$&zHU_`V<Uo8qyLc<!fQ[g*>RqY)vkLF14N%jjL%BpYTtEJX/PDXrv|&?E{	J(bq~	tH	AOH&tLI2E<fR4iU}3G8	h!iV7-aG/1EP La0j^=<WFiWJZYnAPfX|-I%|IS.gL(j[xHk^M?,Sd-gA&1ACp;MgcV-9B%rI_k=,d5+d4rI+	@$UPZS@|?_OHh-VRhb=+ tgwL'UYTX&]K9HBtMOO8#KU=Lgx`3PU~6!EPw1Ven7i9[tNs]<@2*]b<MSc|i}A)@v.s#u3*2>+vZWTe^YgVw8SgO$=^~:,+-My- hAs(fk8II	W6r &(vE/'6{`8[/'M~D4CztRL8}j03e2,4]zO$9OU3borK4n(X+BRcWqd~:I0l,.8f?<IsU!d2S,fo:Y<-5]wgG}:iR*lL[2&E1@.B#+C>T2xlB!L2V2 Z|?ATrI&XnMJC1@A%~am nj(*D.n{JYHsT	px$H,e$%|diVa#`jony1#	HYxX)Xj8~7rSM?3DZSb86W}qE&zeq^6)I+m_!vlI5/|'pwT<e.ETKa6- 7ucRHbo9REV:d<R|aK%8VJ:L_=&DbA'+@~c~$Czbln}J3CF_fj_;v?v?8%/Q]MA5raIo]6F)!C_3shM<3RxoCzjBb&@.	cy;%V8@&}jLbHb~#q	`_Amqv:+9$ZlHQk2O'6cn+oIz0~$1Sh/v`]DB,%]N$K,>H8>g0pbvc?@9@IF+2>DHE(u Cjr`/&f^] j'J	-8I|m=bbH<c n%8De=}ce:@9~Zv=0Cn-jf?	r%$)L#Z^JznO2U$YVtJ{jM[+{Nw>x)7Hq[MJ,,Yr*j%fL|s}Tk/H@2=q&RkmjWRI{yXZ#Hoyl=O.84^k#uR!29i~TC!Cj}b2'pjCq*t.lt7ma:~^PC+k	igo>> ;Y G)%BthzI^=V#(Kc/E+rtEq*;sh%G2^P=M%!A/<z	.L1b7#8*t9p0xid$M[k~X|j-Ef.99NY4NaLczcV+TYM'0aX*R3xKwST+Rl*V@&FgQZ	eMc=$E)v=F.	SO%528hb5gLo:	<<N;]=[=2YYU$M`E'){F,StlS	:}B1%uI]Fw1GvY_t}Uu*PbEFLgD5FX*Wd;&'x0@p0|{&_w.9f4{PUHbqZYI.^98G#0|&;h)]N[54*C	aqZa4B7'Xpq&=m_u4JQziZ{3yFpQ|mD?*-n`rBM7p6-vc1.KrgQoRO=j[z`GdFd=iNEUdW#4WBGgCYa{nHj0qd8*ZV0Q->}N^,F$i{R#=no?I~9A&bN0n]Ge#~/dZDu3+2YoyEbA`bCEU=YL6^_&n7)`$txc/K!+0>Z|mi`bEZc&D^@bj^.+R/&;A~%n/#q|b[&2DbIAt?[Y	IQY[$_]f#A6-3@fSNh6m;ROI=	(h`m+#:*/	NA/RXj#_zsM`'(*N=g~N82%kK;9'B*	FO9p:5u!&u&^MBARi7&JFr&)=bI6&_q UcL(u]7nPW>^wz	T34cGx5n!JX1%?GnY`n9-eJ=@(|qZFJ?vH74mbyD:aN^|O)j(go g^n~Yngq-a?-6q1LH>.a{$?YK{qO0aX?8NwGcvc;IS.|KNR19hX%0V0U4i.:e0-9jnxHh:v6j28p_n thKCj_a6?m?~&yW>H!K`7X|k67^d'JRwB05e*1LU*Z,:TQC'tu*M1DEUpU5UBi.ZX{	m!$^`{pwUIv~@6V)AxX7 NOFw<<f?.&+G073Y8$D&!qP=WMFL@H%@BZ^D<rS, ft?T_s}7K?2jxUT`Y9ZG2,N+RZ 0 qpTV2n$D2Rm<KoWC:#lCpRTJQ=f,m,C[x)	9GY4N?J	e^sHOcLONALg16OE[b	vYKTxw.-LwgKzdzX{T RT0W%ulXG[j8)U8j4.@0OXx6L?de2SPuGvGGgj ii4'F@9!33K&tbF?(`nka~_*|vRL(:Zq(/Pg@jj9^	7'G{?VF+Qq.78rpgSx`#1-kh*%S0ZTz^6( lQLzR]>sCzR{qbq!H(>76lOP6$:{nR2#Pn+h`BD8aWB%Pve/m.bab4 ?5Mv_fpdKH=E~{(sV]f'sr4|J^x@H2dbr`SgV!J5A |CTZfUi	P:2_u[H7[}2s!>Z*zZKRXrE+Mn:g?64ROq!JW.Z*4cOiKKXCr@POZ#!H_w7V|Ml+KSD~N1_u|p0Ky.+;ThcHS6A b>JNDk`7(TsivI0t|E7Je&n4E0XADZ&|^eEUupfT ;N7Za*#`#j'qpN6<GOL,*h&aWcOQO*R;hTrg?3:'=O[Ah57Y$D'-f3s[T$[x1Q)+9~VBabm6z(:<l;+F)q%B0VbtOGGTPu.b]j~bi0K#j{xF`J*KfO$Hb{+W	]lC98ItY#G^9	D!|6=:,5^p9]:{l.fy P&&G-Y*fp:bqAv=VVMy+ !)V6LNCJFcE+-G0[a#|'*JY$>GNJS'hItoDK!'Nxc$C:9oyS]'7  B'E:FCd5(7/b;$Z7`s~7a*xoV!_>cAA|K	(oI0 Ous4s0HO?pnw1:y1ZzP%$&%v%v: >ublKawu[wL4V,Im82))vy%d8Gq?f9;as13zz.9UNEjSM!>zjBM GOsAm9'[u+)_rl=hw9>AFZX={XU@vG4k]FmcQg,=a86fIIGB+}W_:D_DKjn#%>CR2x A`XHazFWKQK%Q#?:/[Tm_1qR=b(b$N.pu|31YC3s68	A!mf2l_4X4>T#P#5YNn>`GqRe`N|W{1OO#VU<JMI	5|!le22`7+N6U]>E73fdrU<!,YAd$O,um8xyk4n.^R#Lb^tx$3Sb@	J4=v:,[o:.;X{#MCYp|1bul}MM3Q6<m]MRS(Z{+T76i0Zu?4/cv=mx/C<?YMM~=ZM$<FIaujIB&z&x+1O#Q;MkN5)?`3>S3`F[=,z8HyzK#<Qz	:{!L]E3H{W{1p5	FrQGg+c}FF'}e5-_2YVkzxZCPcg@IeTfMp_hba7M>V !@m1=+iyS41&_)kZxk|HNgQVSDAUxfG.qu4HP;Pg4iR?HT;J+`64[`	5GgaLz!QugUD:|8tT;Hp5&8?~xjKde /chDKNc^U4<rrW_2}Twp|RSIz8	oa>`f@#]fSeD=r[iKwi2XIx1tw dRpOU`9F]>rGs5FSgTAhb!rMb>U.@c6AM7MIA(%xT&!$	T,ZJ*}#Yn,(3|0Zi,:Bn9'i%=n,w*KnwnrX&rwIi/M`b*^^:KuP&:0!Q^oG(O+E1TGCKe4CV.d*cjXN Qm>Qj7`@4f[nt~$;_cBL+ U?q $AAIL$8M|bU__Hd3W9boPA/<?7$Ky7&AG~ezdg67Wp8C/]zd^i=B3Dy_SP6#:>Yf7 XQ+/w@Ef1Z3dAsj_23KOFxILPvL`R	Sh5[fC/20	lX'igMt%.bd|<D&XMRl	]AO(>*+K  wt60A-1.~=)I^3Kl#A/] ;`8%Csl`>)ftc	3>Ym?6n`V2HM@MF)JT);J$k	Mv4Z):IW[06b0&.E0@&BA-}n7%R|Xh`C*2Mf>PU]jDVF>D}`afs<X=KyQN?FpC^F 1xST Op%R%.tN;m7I<sd5!=Cy*)&ZO/G|cds'8@9CG%iE:I=DiY.nCb|MIJh'?[p!^9Q<BjOCL(b:p6')z.L0ad3.lw>6b(fJv/7tZJCApTw4	(JDIZ1'A6wJ78b65B1^e~}RjY#++kl$Jo-hv#~$C|(Q.7#Fg0; s/}/A:n11iRD	U19+QIU2R!HJ.KUJ8f,RwbG9J}g-$:cF/aaJ_Q6m&3[p&AKBnL:?+Th=&O)rK%&;n6lq]h]0@.viU~.@#*U;g9>k*@y8'HG/8*RG^,'zZ#'>i[U{GIe tLxy;r*J&(QTJ;KV>/>v7	mzu0l[QN+FIrF@ X:USw.P 6(w> [xD?+iAdr/ag.	nzx=T/tn}K;xbfNO[pJ>v?.,C'{/AU;oZnOpr7)(OyA{tg9YAJzh(zas(_+0^=[7SKM&Td@&Q'xrpNCqB2~=LX;53C08@_AQ4.&sGI3U MPru(l*ZkO8a98xe>=J)j$vxY4!TY{>'?sT7&rsNx!rc3WKa%N-ay51^ 	a*>VC#rAq7JG'&Y5VV5eQc-fD!:, h[	V>A#VUoy]iC(s4`V9UmcE,#n`Q&l(~8T|^=<x9E.# @G=mXh@bR-m]]*R5Hm6((A>ZB2>3OD'+'ap`fHcu;.wZp?EgS'VT4tJP3cHg?vFQK2xU>xM -#>i|iGZ{pz;/<zv^8qQDnGHirj`/e_J$9^;?CfW.Wt~d_!Ll*YIvLs@~%2~cm:BIm1G6P`()p@qTH$Z_wc&&Cz	/|3^JRe[S1=&OG}!0b6u@D]F#}S<I0]oFNUfHc;UUzI[)>0TWWoEgQ~pM@g6re4af(PxnJO{q1)5V&4I)6wFQT!T=}6),+<k~9_5A?@JgXz~..aj#;7Ny>-r~OKpZ05EiIa|uEfq9?*4jFDi],A-%mW;1$[:C=I`%|,yAl`#JoCyzo4@ao9	xGF^7a)FS/RH3xH)a^0=^P|xB?qYQ{#ogE#1	p}8fV[F7H)D:J24oHY:l%5Dt@%y/hmQWyUgd>`,W%y*1!=9s$=Ji|,%-fg5wY($(I58^wK]+rx,b BrL#i#U!?^.@ckO~^2]F37~{y,b;;c#PJ$p~f?X?DM=@m`OOubX	B=&Rvw?xNW81)4D!mXC@RK?O1)>8XM9fX}G%l3MbXBZE1).?PS|1Zq&*:><wyPHC}S-<J*BC%/nTz(qR).#Txe(xtGya.kO2u5+I|Q<uqZa<6ta3?AnYB9oa@oxi_r9}bs'sbzdRu`RLT?YIF*N<<043h&[:c[ldpKr`kr4s]q2r4iq} *#<a~	%cwd@a	Fa+=DrX	MGmO^w@Tm=`i.b{0| d3aBZ9/uM*$.Kn^aOa!<E?_0=P~- y^KLfh|:[;D{Ow6r1MDw}8#Ww%.3XRpDIL03f'U;ByTaV%tH+.^AW]~xk|,,5XgPTUd(E)G/Hbqzz8}G5.Aj,cc&;bl%9Bl l3>wR(`.kQ7)Ho=g)`gTd?b93!gaS(T1vom*$}0j2$Z3J9M3F%t@EdM|sZ8s(@Zd/p^2Jre.=I]7u:_H*V5)4gOJGzF?&o6=2PYnZG* -,djyM`+1~EE_O(xMq:ec'1]NZ<D`IC*u/)HtVnm7) ?2GIKAro3]bpnqLu'DDF#*PEb!TR.Sk4S%,&Se+<}-0o=WK:IT/+v/>w|RrOX0>UhNl4s;TM:@+P$YC2*S`ySR;tWRt b84z=;W0%YqV=b_cHzh_*NsWA!|)~cp,$+I3SgiT@0X=I:_o9^@.D(~1Ik W 8+wsy}@#vd4e.h6lMhP.w0E_a3~Id8>L%;Xg @u:fpeZ>hxzjZ1Md$3P+*O<gv-A5Y|Axr>O1i[,BI	#qn`7wvodq/F$yuCA?++!G^!1YG'8C~OQ>1[0 8nx]ADmO0ae1-lTA85N]H bW)_PP/cq5%6h7b Q]sp<e!*(y*gS>]*f?-jLsf:@6q%c=!mI{ElEw<gZw%@29bD6j#lH1urKY<qV1-BKkhD;8m):'B- !Q	PR|$De>(?be(y+.I8p=9ta{:0zcXg?/ucS7Ry	7D!l5o[%F}WGCv`nm8AxVxBJ7Rj)1-AzI:A [VjI]#?jGWW8?G2(LW*Fr]7vcwwO_))|HUC&!'/,>>o?^~^#ID8W0zX!|Kn	<^oq7xKD^Zh>Kcte)vCAIt(&tIG3.QdKQ6iwAI)c[ss8v<~M7AK6(05i$P@$JlEOB%3iM/oGGl6&_cpu)Fsfh`E	p?N	0Ulcf,`/_p**RB&|S};8N&@PbRy-Ch4CRZ%r)YSo%p.?.Y1K%aB6Q6(mY,(8MKnfH]`F1Y.-n9F3RcH(G9+T|O,.5k#O[B*`=Z3I9Vml}h]-9W#K.O=11vPnx2]K(/&h_K;T'(_x+aNVf859wms19k ,P?f=bZPh$=[>yHex)HO$bYzO,M^F!O	9Px_<m<^|>cyv3C-^;B7+++~&v;3-kK=cl0ZM$3^9i~lWc>2:cIIAW[	(#1:mL^Hrn$dE l^P7F.,zMm/K?ag0&WxY BZkns?JQx|}*3^a<0_08 o2&=![Sel8z3x0+rY[b)O+E#6'OGk7W$i69|&^qve/(N^a=!V<t ,yn',vU{rIL*od4;]0JW%TMg:xtb$<:SLF@=z Ih	2q%N=]7}+N<Tr3DH -=]#Q0ps3[OgG^rY5$:Et	;'ew>/2HZ%ZLDQH(.*c`RZ[H6nHM'/]{=Hs<epPwxI+9Ge=?<Y5t>p?,d1fLd Fi(k_7@N`3yE !@'`WG'YnsJ{}xL4`(mOWW2MV~g	FX1RWQEC(F55(kX.	|XUC%f%.k3:=1w8(pt&	@S>s*u7#j'|a3n'J?1],eS%>^8?!GA(y{+o7TbBCeU']M8>$ yP1X5=&{@95BG#&79Fz-_3eO7pCpB,o,y-H	Zo1MqD'MbACsvS%.gv?(prx?GF~l Atjm48+m2<Dz,?%nC(rV5GWE[EbFV1meP1u@o8+OI40D$+oGr!}7%4S3}6,`m$xl2UT`G`89`1{')B27c]Dtc&FCA/e>S1	[~RSy(;1x{u*A7:SrU@H&jmLQHdU[2bjOtUI=pvr4	8?};$xlZt)nk3qnv84kW'0%Gchq5Xu`Dov0|wQ2):.D6GjH7s.>mk7X1b:2kMuv@,l||`VDsD@b/DE#5X?RFa]BQ&#@QCDNC-sJ@T`	oO(^>#0?9;VV/`7@Df_My<aR4U$.xC$K+#*`HEcd		N[sKe#AGz%.W/Sd(DD_Mcsq	|yM4B'nt1`jf3U?Uz,8y,,F M4,^%/J*Qc;Sf(F>tZd/HEUF<:gg`r% QmIh $7nBtQ@[&6n_GTX`:`]:5q>_LwYk#u j)pLw*f,^K4<L>pU.o?c`&uA5[1WpjTI.[NJB13obps(zT`AaO5G-h>/nTUB%n){.1<R.A_e>*)!ZJ};A)z^0`Agz7k$$'!a%.@?Sd|18#`Z0:v7>+Jgj/48{-7t=`z1Bj8oT>X&b]>HZ'_+@]/:jQh=AhhA%Fo;kM-q_7^p+i3-PsP}_D52`}Ah`(@J6Jvs~f65Qs$_<z}qmFoI,ec4*^9 JlvgSjB$3:F-wm&Op}&H1j5S05enwdM|6Yf%-l`R5Ay%xKRY@x>mC@Rb3A}<S%PO78R$J) *c	 kZ.]L_8LJx?7[p^B3 1=cwO7KfX/:~dZ>2)t.D{LRU*gI{dvIN+}e	IVjGzrF7 XDeK%P[v^[UVo#|V}M~}RE6gC%_E1_Dqz}%/JH]Y_eX(cc%fM^<iY@]SxL^AK'mVH)q44;'<$ 9J7q3Oo,GYO?=@Vw*K?{(AHOnhK2T[*Y2pySq1-cD)J`;<VRq=iR,f_Be^rNM].^aK>51_hi.Iy	W?@h1meuGZOvD	ia3-H]{[B!$3i~wVz=RK]tz~rM%Hy^E0<D&/qLC)ML.O!yMRc}D1:ccY{/ *> h^3)Q{qhu-46:M!UA6_aX:xqGO'5w>#;r(y;+zP}_{50h6K?>Ie+{!1JMLE8Ct3XNDB66-/]}h-7I1!OpFyc^|Jk^-90(;q?<@Axs/cIbpa	!4@FwMda5_mz^oTkGI!)	~<xFKS|=CHH[.p`MEv.cb|r5.dms:R2l`*%~@0|=A_![;b!HX	}4q.D7oF9kRr3C3p3X`;&Kf7-ok2,Pl<vW_i$Oe|<HMXl_bBCw:B ]0QGEuV?YXfHhQXF%,T9R?VN(8g'(H4K:o]rlc+kntFNmnP5 $de65Etvq<t	_2g90d3.HmM*dt1-s3<UY~{Oc4 Kjl('503#hT&&bGo3%W@x9(wP	b&Pe.e[7>QZAQO%yN7{^jHW`>qcx4yDb<L(g;Fs+B5agE&a9AJE5pd#_hoFWJ	 TKv|Ec^!6+mfr]0.J^XY[@NRgvFq{f'/X$_BCcLXY$F?CrRoYE	Zw-8=S{(4C	&AM-{!u*@ESMjv}<SPYm'WJN,9a_oH;/&odP3<*nqrb-5	(tU0=/rzCV'~qN|_lW*ZVwZ 'h?k[I3/D'/	SBCUc5b8jqP]^Cg(`7X#KvS	S!	_W7P|OwKncLw1*Zl_ot<W@6HdzIy4:DH6PM7p8w3$C|LX.u[t+>-[(2,X'D5dokPk{gO>!(.KEb@wmnN#DmM.=X&QOSDsA_q$L S~c=b,hG*6v?|F,D%J_pp >5?j*8d~#FK_u|A)hlueUw%,7GU[686d(#Tn;W@J &j[NLuO=s3Pi'+6_fu84<$Fj7%RmL3]GIHAyh61%CJ]b9):_(KJi+!k,Do%BF-1k]pd;|z5Qdta[)*k?QAd73'mE2}K~<MuA3jz`^	a!t}anRu8'~=RR&zPWGSRZN`p R~*RQ7~XpfIu4vs]a&Mh/dl)9x^@:,AN(?Oo)BDyC=4J3#u!Z67fPp]d1o^	<y	,aFE$&xvA|9N$z(b3+*]L0N%O/,1ek&64?K(7/MgI	I#/JeLxgbrcH*OfK'GfWVRRC%iPjrKYgB, K		Noo~E&B]FCZTiw;iL|E+aRszV;R=OjY!=o(Ws=hS&@XnW= B7)nJtDn/UpG^8(%i2;eTW2d].L,ao6m0H	,Q{ |h7{DFsx/kNwG~a7_X<C4Hu|rk?j?*ptsJF_{BvqZ9W_4*xk@BQ`9 J?[<z8}bohYGM	ox&fI!PxqpWi^)p)B>A?@Yn+-/C(G3v^b[aF#Xr^mHu|)&oIP[</RsY5:nAAqGxJ>U.V<o`]YEV	a*dI+61kA`F76]GwbfWZcH3Nby={0mai?zAQlIHNaLKD~$_wNg0SF.J'.0Fm	q1R,>8xnRmA-g%7 IyjcQ)8E[gW/R+9:YU# KMk,w'	XUKGjL6oq]uy#Hj(7&`S'^2Km+l1P<YAmP&A~.NLd$sDH5v	H>nG=Q(E;Z8v~9QOj~ChxKC5oBV,J#qIop:4LKK+S43-Q)!oJuAZbU86-!]5dEetz2TT;{:Ncc^@.F~miKvO5UT!#2:P'$qeKQ>Hi3@^/9Mv ;/}_;kSz^Lx LzYl,E?Qp|2buUO?-3DlMyr*Biq l6Un#`mTUV;!P?Q54ATDi!<;_pM_dI]SEnt);e@&Qz2Yn/X39fT9,#9_W/wG+=7Av!e(Y	=6fpKnw+5$ZXr~maOkC3F2>n$YF:!SouFE3WB[)XPIoWR G`>FEP$5]i!_d/ K!2X;[SK$4t9Z?9|e(*OBrHLm.>r=w	i`?yD c'Lg	1>^k%p Z !VY0{>{~t&k	wR&22F)1O	v@)Ry2<Dcf(gz5DjC_TBN;Iqa:C)9|~Ij>PMO]xb)?Gt8%=eTagUF-~4bIIHVc+?;R{lZ0n5WYsqp3G%jxUngN*$0|pQx32~3s6Ylr`{-iP&q.q9)=3Y$f.n:e^;qG%Qc>%X>3`AVB`rwkc;PmN6*0!azq:>]JXZT_.;~')o[$iY7v4gyL6;W>Ql76YB8T(bER[6<wP-bc7!,Q.T_;QG)Ipa92)zk$YC}pCiTu-H.!Y!Z	-.@^&cXIQ$:G)zN1I7%U1Y)[oMNP2jLnKQ!'dVB(h-:ULJU:+3('](p~VM|'2Zk4&(m^,;Ha+c}@#zYD!d a_<KITF'_$kWXPWJf`Rb|%776!suV7	(a:aC:.20'c+21K%$I}AE#hHr]Vi~0>m-hM*U2AEZu%$Zu$a<iy%4JW}A:qzTMoKD]WwZ=P;gT*y]*{~MYA@nqefPw_x3=6_N-b:^4	8La4X'w71kTLWNt3V7D#/n;XTx=3_:p=7DErNnpQubg'k6!hyFl.]!kV80?X%^s<Ya /VE(^Im pQ	_o9j9$>[rR h'vR4?D[|Rqe[F:n).4}.[[SQ6$R2^z5C4WxON/(a7gN(H%I6CW:64~m^nP4@vGbS.whsSxQ?{V|/UE>|%PdD3 ^eL|]/Ucc^hQ*=fpV](2Z[/Nu3 KZ_j<Lz/%l4%'KvqvD6 '[M=0@Jf%G]26g$VTt!13X_KJa,Y.Jb%_0wD%P5XBookw./{E4I5m( $In`Q;)LFP	$@:@/{z8f9K`R8MYN. mQ_>RjSDQ/CjY{dXgOIi?0^l#D[`3p!dF~X0&XY'AK;V1^r,.D4D=z:}Yc%|Ao}1SQ4{73vruD1	EJFd!?9Wis^>cI*JwD):JBW@4@)_:$*.bG3T@55:t)5!1U&=A9A'xGzt];hI!`(aMe.'`Wn!l@XyPJz[E]?bA=3@mt^d!A|1Bo@,*j8l4C7;S3H0Y43&g?=4;ua?H}Z0}.-PU~Iu] k#n;&+z8	Rn-<I~8>gRS' dy9e6R-]k=;+MS$~@272><wgViAS9/'IDmkwsa8!^y,].Ep&}'CzDdrt3?kM}i-Us-NB.E^C9c.A='++	VR	AHp7[~ d&W$=ik-C{&uG%+'!3&rDS$;l]m369]C)3Qg5E|(Oc@|q]W*{uS95:HfjB6)s}Z.3v5k!,`_neIuk2D<GJJ^qLK<rUHj&HGSf4=Xh7/Eqpi/JK%~h)@QPWI}[w,&C.srw{	[CzA$ZyX9CZo|#D(F$U>w'i,o/fK)nNA[uSmt>4cRN4gm8U>:DKCZWTSoGP6cYY|Q2,O!Sj[??J<*l6JpN+9bnzi)[)Fp7t1`3'AX.Bva8ieDhMFVSw3h9M5~(?U~9n:Uv0%Jdhd(T~]uw8!`f<i?J>d?H+K8^t/	/,_]+t13<FhIM<6:Byk[fl{W+45YYB2R!!6RwT<VB.h+=UQ<&F#kDk2fdbH7?BEzOqN4Am%ae'iL- $D1WD40WHYsf)$J_{# ;WUi	|R O(%[Xs^3GCmLNCFO#U4tH8].5'5GT 2fi?<HO4sdy	B8+1~p@.8'tl:)qd]o	 _:Qh^m#4r[o! S5otUH.Ic'H}c)oU*QhweqYL]WW[bs&o6?[]'@%<pe?bT[E@Q_=8}F~7E#O3#;-/JP2jPv4#.m<?=zI}OS0H_({}NBEPU3%Ibo8MeWc1kmdG#/a/Cm08}j,21|6~pDfW{q>AN+qt(nR2!$* iUqa? )vZK]3BZ]SGhHCgV[l1#}?W9@83R45KM	_qL^O n2/o9LH%pZ#Iy%uG60g}MThNY+0mt)fBdd2ZZ-lr},Lw!5bo/}OvR^[UZ,RK%m6RprOcyG1d1$@lNV<AeM@0WWYMi_:@nF.13~EBnV{B,3X%;	U	ta%ZPYiqk*T80({2&&:[}75:wzj2EN'en~MBTRHrHEW]M7CaI5ta4^U]MWX1|CXCyj%:&`esDjC~uD,HSYh^t`@vZZ}zFToK}A]CFJUqT|C6l]2LN6+Dz^;nv	mJM|+!'|vP'MMw`3&zXXGSop;5Tt.(Jsg^)I[$Z-i[(l-@GfKiW6~f.3rC NaYQfn{c$%VC6D_[K;59FOm6Zs9?ik7Q_KHje^PFGG$f=ge~ I'$jv3Z8/N+naVA:p!|X;uM+5P4.RZ$:X+XJ_QSo~'Mbg%e55oC!P b]WY-zAA6NZyNa`_G[m6.={YKc-3m22#Gu`EQKm5p8|{AXG|@K2r,*$}!5xkx^[dW99jjUAS(D@<7widcX?%#e|Ze,5QVAec	AXhGaAt<uoWB_W^W,I5^HeLI3W+_3C]>q^)iTd1-P%bxGV3S8IaV[6,&+F_ YB2I>a}`MK=Kkc>,-KN/39VMA-87S+%:|Y8'0VB$,MZpLg3AW-5_.!6O2pmP5s0?JFY`Dz_snme[s!uLUU2&kX-@BjxI{jZqPA8+F{3J'bI;9si8+MJ9u!{1x}wly}Pjnh$F3A1mE0c>0TgRVX)N(MY0 (M{#[^*v};pdi6gvfl5miD`tPEkaUGA10%[~)mruN%m3!uB#Ga>=	@-BSG|Zp'8`M.dCQ9oV,{[G6[U+*`= U95=fsC2TR9Cat<S0e]V`(:IY,DOS008=0E0JB~Z27Mk<o@HD^Yvh+t9iXgY	?72UYRI{X:nBC	LON.dDll:ZQ$K3e*vnG7G~xYY?p[:o&e;A/@)HaL;cs(a~C*;4hUJN#Iu`QO&n-bW+SuuE12)$Li^GP9w2OWgK	Lf	o5HCOt m&!}hXckyf%yDli]:@(,Mg>3E?7n0wM00r$$<	H}/I/sVBc7&jtv>H`c[1^&H`08e9upHWFJ w~Q?]Xo;rWO6!;Y6Oo?;e:w(!; Q$cOYc@46@-kg+I$JE[<JlQc{U@sS	MHY9r#Gn7GZ]u_htE?{*#4w=}^25YFO[nbi8er_p87B~5*CCx6o<H+24w%K4,KQ42WAI3^Ia3A~S5C0)(E=:aBbn&FN.?MrRMGmw+{!L+SdugS)ei5G)/} )C><74>V[Nh^-YHYuh9(y-FQr)Ohdl(JM0^LCM)8g,(jX%{)h/UN79q,){!&i<-!#K`L8j5)n^{h,$>&;tq.KH9&K:7	P<Lii9-A|2{pvDrAO	0e,O*d/_?I	RnzhY*Nt]l@f|}cG$'Rf}.fGZ<z1L7&[{s+<)*p=Kt$#3,mA*1WnS20s(6&U.l.Yc`IfQEfQ K/xhKgWEZDFT<nkgVz w]luu!AhHD^MJQK9H%X^+/Au#p:Aj+)Pz>`N4zYiSIxQRSIG~Z;YXMJ`_x=hMgvWk(7>`]IQ=cLgsd izFl*9!B{n262&vcnGW0;Dn2mk/*&NBpirL$ib$oLZl&t(8BJJ4g:b:+Vho<c:(Cre(#D^S/xhCZmO`zLS;Asd%M^72_U8_xX2|y.AC/sj7I0zz5%YVy{/l[732b[r-4#{|E^U?Nt)'3nDz~)HE3d?h-w(EdWe5<'Ic9IhQ0>1[5SHpqw~+,KR$+wqFL&{s104SN(t_V}JuqewFJD0)SYt~v2ASyz_-2LNZVR(%T8>m)e!0f<X[mFOt4X)|JGx QDG(3w_/gdpmb5geBB;Av0G.jC6_Gq[)m@s/N7F+b.X;KI6&,a3HFzcW(d	Kf,2A:Oa)A%&#~|N9,p:7^Pii/t_bYg8&!=*ocpM!7OY!b[}_2S *O2:JDoJAmr.}y|	;zjfan,g;$2eX4a'#S0ZD$n.;(G9;8%I1a^ 0eQM0kGB	 P|`^obfmQK1C6f?Som9%es-jZO/KNtM8T#=R.e&SQ_ 8{}O{0<l3aVC:Iu^N4tt@vR?RTwv_Uz?S'Un|{+u-Hou` _$E`*?idj82i'X)9A<kpsB_5lE]@!6YmU5P.8*mJ)km#!%?5	=0)|,SJ^/=6,)MiXKkYA^We<;!DSo3G4](AZ	QDM6a~<xiEVGe,/{84PS;Mi|!DDP~m<9s]2szx))NOY/>HJ2|]-TKJ:I+TSSUay^r,MW0~pr,%,T{_9e6TtafT_5x%j'rX;5jM-[LeTVr+m*PYd9LpjE5/Lsv4EV/F~dp'o ~#C!eX,*nQw:YQJF&.3qW>dHn.KUYL]!n){+!Yo]r6I5g/Cs3`$r^5^=5xas%_k[q9_-l8O&:2j<a1v`U	OUJdn@^G}^L!ZQTOdGBClH_%d'L[=c);%f@]If`MQ0	[3eM^|`K	?/xzl4ws,	$oB>	o[67s0%j3~_-T)NYQYHKQ(2Zd]AML'qylf 0s'2G+R	75 =fG!2BbObO!AE-$<H-Q'$<zZx|GR! +dBVw#OuqtBNmbPnI	AwlHI%&:*98^gZfP@p))J]6b]:K}t<VF*DVd/ V7gQWuGjE|6RE`Hw]:'0C[q_G*W(,Cd&sr%DYdgK^VLXkS'T&j@5)8Bu+7?~D7UsQ#g28R~sm&n<Z17ea]CDmb_'XydX!#Hv*oAx[1>cm*T1ps2K_2&z8tfc8.Tk,i=<}mXP5l;fzz<}CA]q1[	nL9h	=~I*Gz)u|!0AicST~bu&_I	#9?d.ab8!q}gWA->*q*n/|kC[YE/u^,Ta!}-=k<eYHl=~iUR(K?bn~(9%Ox2(rS{-,v#r7)>Z=Z+-[,PD/C<G)N2BB2ZV5p:Bz&Q]d.=||=Nv-V9E?q`P`wh&4YXH2W+/7ko;%mR,Su&>zN&)9ur:@$.[5rj$%~C 4';C*C)ST_	3MZ[Uq`3H	--o=j>O/F;	+${-S1eg	<>IMCv}Yt	L| _JFL#10Agtaw o;AmfW6p.Q~PN'[;SD6IrG5Rhk*csw= GDTn+Z	.&0n5!.uy@{PxtT,b^E4bjL[H>g|Y+i_{p4$X[Tp_ddO;k&!!`Y)~Erw2b[=	g;#n<! ]{7+S<?pEPE$.6LDSQQHI-YD_>;yqY<$Yg31b@	XW4OT=qTyG#,:udpTm65IXBzpJvV;`	<0bC!yviyA><I,(:=AI :y0bSlaIQRScH5Vk.lB`qNm`6^TgwJJWt(+g*_t.+1&E(PZo`b,7u:1v^~8~PbXW	oAzZAxd!o&m1. OoegTp09?Uw!<'Q*iwD[Ht#Ve5a,r#9	AS1NsSccsv)2I<c7$T<$b@A~l$k/O0c#MD/Cj!1>E	#[e9w&.ISk2|/$5`9&+I'K2eTU287bH5!X]E9U2ItzR44qp9G'~xKZ5;/*NOT^Nb92y^VqS/$*77	(}GA|/![t>PoI(*)$?6{DkIyEhJz~fDx9li0OmiNa!txf}W?NDE-xjzgJSv|OI8hHy+QjesT&,p=6V9:D2D~RXJAUgXQG1ERh/&Yj9PNGH^ya4k4.0|4*-[A{t&AcT#B; XxAsk3Hx6x!xK?ya/7DY[:wYJELt*3ge|g8Appk8&jqB0hA'`^8`oBaX(P+I$c1X#& =i-+`	:_S`I`E)qC9)pw<wV+w{W2M %]?Y@b5etxsF._/)1CAFrYV?</`3I59*3POLyN&::AA`{oPQ)`ErO]Ti:2`2r%kus,p1'?a{MX7+3=Y#Ou6pOf'_`<v@Fk V;W@'((`jbI27x:[.6'eg;#1&un67*m*(11)g5}CV5[<4,z&+w#2([mGA	gw?*(1SLn3i0/5*$k]/<1h:LJ^!%Reb.JP7xg~%$@tDN&'qq?02TGfb%wpw4X<^;>p9OAw1%8H_FyaE;aqd|?i);(od=MYupVZ]GsTqY<+Xm`p>?1`LYg'E3AaUli1'd>78e<R(QxP{z$Z-n?cD-{d'9<jHUt%V+@{Pb`UOeu)p_zN7X*q2a9Gy.]fH[vr9HUW8Xq9hc79aP^({Rbg+7`Odc]x -Qd.WZf<.4_?1~X]'*ouB[WEfRTXMOUw0@/<$a_j#^Jqv9qM$2}^[;Soy/]FO>W3hk#KA{VM~>N4m}X+P|x`fPiEvh~`AsSis2SSPDY`TZ7~38_WF0g_=)[X]'7AC^=8WQ!P#e}YTs+Yj?4|=ds2Z(VcJEOE R@K!c.Wo;4piR:fg!#a?=D%oG`H:+_m|F2j qRBC1*amq;vp/&0C}q;da,*^_vk+VXjf W*A,,CQP4;1'eKC,CBZj%6<MBN]/C{E	L6kcQwNaSbJhc7)Ma7A?HLHR>[oZ&2CQR]48G4mJ+/0S]jj^6L4a08$dN5qF.[FV`c`8J]@'dYFPGU6/:jrC=t9k&<oG	Em>[$C{%[wLQ^:rYy1 3y%Q$6U*-X?>$v'NBNuOi'Q%bR0GMv=613^XFf-O65n>-o3B_C_]K;	NB 9:S(.75I@:kh^<v1!.BmL`<2/(	-hI } S9(L0'&s_uPs0Yv,>Ui4	S@+& 16hqGqWF{KgH<>_fEB6qP&J]4FRPcE' @e:%hD9bfS#LbdVbNIZtEXJ	a3mV!$xDFEOT}#][,~*9CRHDJ?,C<p2Tf#VosI'dpUiPy!JppPC|.U(s^Zxi{op47lS+FEQK~{&`;Oo)v3c;mp`Z ~AM0PP-l.Y5Q(=IPt^wwB06diJ:z`cc'r78^ #PkT;6bZ5xa?>h	X/iC%NaH,n	U l!Ko0k`J^E$&n.$Bc[x^>6q=@![M8oZu4on$hMxK,j9w)WcL9upxMS]Ul(U|rS# 9 <b`(SJao+Hz	xRB`r_a&KoW@D'}yW$Qhn5,EhJdwpc:6Yn|bG>5M?Z2HxZT}>)jbOs!Y<@0_2gMJxWimlv4j.%0mL2NX)p^O)vsZ)bi^&*}3&CJ,fu~4*>xEsYGA,N&BlV')}KA2B +|TOZy^smYGYYjoe3_%Cm/wj[r&>XcubwA{$aUji[$@vK1t:HKKFiR!5I'-@:$XjThsz;SyPYQ5}`oC40BMu'itV&,dPDu&Y_gN8kvM+v!PK+Tl_aY$.OkL/1XdW'Kj^aW{s=[!>=kUA^&RD	`aNVxlSZ_h/kh+yp~ 4O@3=L%ZSre.5.ZEXTF+BPP%	LP.#G,)F7I)4,gzaR0`SX/LO|('.TXJ5;l01uHSIwi_KsWX?L&p(XczS<h,s5Q=[!=*Iu7>8fJ)~mzA-D<^BT11(i'm38s	:	=ys)YPgAF7m^Vs yDHe;2C%gy`vN&_6EB{K|WD;^)3?R,)lN9kn#.<qj%nwNJ6_F oSaD&Dw)wOV10sm&JvRj $r4(gUTdaQ~&7,Dg7iI[4Og6 [@0LSRqYb( /-c?+PA-~o)b=L5Ep[|Es'ShS8~@}!-11cZe|5aO23rOTc17(EsSt:A%p3bQ>@YX#XZ0OE)hFEEl.	HMr2)*0%bU}0Eb-W$86,*n7d3*^'P}LsU|P}^pT/)[3q=m;|`#x!17z#.?<Hmn^KpBGNz1	JVgt!2PRm8`e#tDgIwGT.&JS,D2A O*m$kN<9kB-bZa3,^cIiP5	'nAl[jecFFf@PBF,O!:6lU$n5$iD;&]6b|C	~F^(SqwYQFj.[v])5=gV^S%}NK8e i<b	QzHE3TK9gfEa!HP-}|.iBw.:K;!)TnfGvD4aTi61_WdM	BjuUFu5S	QxmP'8V:VUr~{#.6C?vi>uvt&Vef-_dD;`_rq1NpMdshQos-2uVr?Z[1gZmYav3mYgCA6'P/jo=z[=@.0s5-{|56>U2C@K{W.SfL%&CGqoHMMAC<Piq/aZ&$)K!	4&C	rN'Kz@GmVH4YImEf+6OY2`T6X'hiZ2,[)6zZ:S'Q;$a]M:	G3_o|fuV@z;Nmqr$LX#H#c]U>??8Y42~1MVcJ5gbape(C.iH(O'Hf	atw5pIR,X1	TF5(_8WJ{Mni {<>l4atxO}:pL`LaD&(ZT$X}%MZ%W$HcYnta+1$dAW><	MJkBF|Zvm:6,OPq_GGQcbxK^e+x9UR@tS[KG%eF`&v$>gM<VC&@~AB WZ5F'_V*P^@+aXAFMP	Q*H(tM'=#O%CUeF6) gE<tr9V+%KX_x'B/Ob&e'1&,2x%LGR9nm(nJLdcV,AN?Alb(Kw,56s64Ej	'6iXA2mIoh]B&&{;	;vKtL'>92(SP&n:36e	8dO1dJIH]*4'45,4y^C I&#9W-G'Y7)bfWW66[r*?x{[|S=.zJ9Y[LokBD8C.pTbW.e<p6Y)Hq:-:r@]'ec'Xe RhnWp<)9tAuY4~g([s@6GJ	}]485/WeABYHX+&`!z&/`W!;+0*h`2_FACPR7G@h05t0k*m*0~45$NW}D5a:GGt6hYQ~3RQ=	0axaE6	~GE<(x,?WF73vON<NpJl oK96q7.x	&^(1Bq8.(C&k!ekaV+6F5B03.OT|{OiwF*K*$Cs?&b1Fre$g%t@V|BvX;S5TsY>Mcs8NozdqF|!xYf>w')ZD#E V;='2]Z?Z&T`tr=HiNsVH:%4o01Q26oR=QBAL$D -,+J w5KCLNa^7WrI'wC;y3	vl7'|W o+:]X6Wl PE;wm-SgX4A@.Cf;{p|,.tJ0KA]t?5RaNWo=+6Sn7)U5D=GT9Y0*P,V7SK1$l:/0+J8&}t> J>V9<TG>d=NdDosmnLKVXLH	t<PCGsg.rBTKCc13d7Z5&b,n9V{.pTb.	,T_[3<(4Z6<T?_,Tf:MP~}4Z,,l*!=.|s({.&i	g&zQ'b?5&+d+f8*PmwM|?	5@k#-}kK<0P))nZ3omA,Gy}?srMM@ M]n	z`&5h$;gCx25#$.'v]TAGQxsL2bf}iCR58ZXZ`B	K>y/SNu1f{ 9mnKi2*#`*c:5,Ds0-91E93FI7A@rBdwn(I{O'/&(=u,Xa`q	Pq/#D2tZ1CQV7fqCwJO$5Iol[.x+$m/7bNrZ	51dZ pQbqVOY<W^Vn)NNTuhGd>anWS,ia[hY]a*%{0M+9DaiLBx!'hEuwrxY=d&xL7jupE nd@,<Et@vvuB/nAB>]=K$>	v)6WlT4~$ppK9?k_RGK%LP`ZAd)P~-8QS-AF	WzN0RPJdrPdAu;B*K&k69qby9Q@F1+1Th GI$0l+v?meORF1nI+g=*P1%4G_Dk}rFIN4GifOpml{OQkwK}zcDYdM`4E.Y6nJNq7(i]QHH*aqr[ (+OFd9FL8L[RnU(AJP5{VfPZA9pPmE RIZ&yi3;n	 Al4&wmO_;OKGxZ	(;@vF1Oq	M;a^0B{A,hP:CHG {3i3o!T?j*n.w[HN;ed#f2A<	sM=giP(F7Ut)?12;h`-ca)7P<5a`R6Rc=,+bP164s2C9M5_*	HJWM_P^HPvE1sYa!ojG87@u 5T_16A~ss.rUQD4}KtAN,E4 d[Qt`(Ogt5]4DkWl7Ot7 }![f(AOZ01y}p}KK+o/W5cZ;,tfMbR^gT_L]sYQCN5?W	;EV8c8TZDnRY2oK#g6VE>>mTT=k0IbBd_'w<G8`K!Px5Y7Z0o/QXy jmE5F/}W'up,&)fTAqw>_O8^X]R>@?ggc~g5e2LYuN8iQo}_+2+66LI!<oBYsJ~[+y`I_QjwU		A9B(+X2Kt}(wX	%TbHEWa<hj t$(dL1'B_wcbmNk@0U,zAxU:8*-^^UgWo3/.Y4u-q#{-YuW~a$oVy35{NW0Y36#XF.<z:CJH6rTbgsye7[@BLAd%2T|{4ukX^hkz+H E%>(pm	-?avJmrX%7cI3Wq9#O?&N*q:>$Z9&DD (|kr,9qZZLMb8xFt![S.NA/!*OU,4<SKQn81X.F- L6#3$m`* /5#Cm:M|a(a3^K6YTd$KmgTAZ>)TS=z#Q/4;:v1VA+r9.k+6{!I7a7]#b1JB+28CE;UY?KO3Gh!vsR(wbI9f:+#M=D7XBd67Ajb|X/#N5LM5`!2udka]~<3C.YAYI!Xtjo ,T1j/.{S8n8Pad0YVlD=OI~Jq /UfFS<VWmM0nAB;1FV0Vh|cEW#%GV5^h|g6*Ode]M^JY:Y%:C.J0&m	mQ?zU%V/RaEcYPDpE%[V*DKQ5-9xi37<[ QOBu@axvTx4X#Ti`V`#Iy+2G}N8>2Af,B5,nQMOH{f7}NZ5mi5W62i)3ylPJvaT1cE+@E:]N)2+.yEfW)^Fu23H*$c o_HDnbT3:xt?HOF$18!X]7j!KwB(=8e~J,OA%;vZej,3jQ; #%	JjM1[Pg9f:'r28Jlg'jE,p.d@fpSDcr^FUm.,78xEM/4D!4C4#ph_?F2mEoY_nXK=T:9RY9g;LKccq}P-G9R)u.V/H{cIH8&H|VhW4F>CG+(%9Ek+ ,9~'	e7uhdQBM9E*F!&pPN!elM3J``d`KUvMeW]PATLE`]'yN2<6ooD!89_HeaS#c]5^Aj.EcYs8<gL.{r)	{np<ZeS*wEy=T!}u3`iS:wWER`IxmXnVCLOZb+@$$l'.>+Go2 p~K:?4;=1rUHd<t)3!e*m$OA~mB4r*?/Z.P'LK3psn;;Pb &[16;Q:K2K *nOUu:k	X	l]Y{5t>EE[cQ4(&HIb0{]8__hI#sYSyyg)q!JF`rbpubb&t9~Ttv `V48c/J[zPe#s.t?Q9B	b&hYg`nKnimaR^N6Xm`j@0pf]3+:Ol	&QMc6EUVXn!^UhE$tiWwrzd}xoLZmn157s=$h$s#yYcv/eHgZVOHt6&zc'ZX}DRl*T0SR :b?FRA)!.L8^{(?zJ	*[yc)7rP'JHvS7Plubf1.8Lh%[O8,e,rB-LArRWB[-Fh<--*;LX.r1+3^7#*HD{k9W;(DIgFw} =$+20B9~C`vO6eG(~]U7 %mxNV5	4J ~U	2W0d>%%e'0W	8o4Y6G`1+oRK{:tDSL9 Pv?=^8B[;R0k!7V#[0bBbv9W0/1ZOBEp&W@rZQ6|BjC)MrAxbgVnw2/#*D0C`m_IjMfk'X5IpA/ z[K`ba^6M%o>K|,?CYC *i8X]!QQkp>uD*bE5Q;]em;UN/UGi28jFfB;bw%8ZFi/>Ot1$jXKs[F1A 7[K7L#`l:acOwW-CFc&5nW/`bO 2#?)hC	Xmy4#eae!~,$lA'f!9leN/1M-j4,0P_H8llOP!@;KYl/;]3}j9bO.(:d>reiQXf$H6	q,ulvoz4BlDB+in0+wNcBBpX39lD*FV{a/c{,&498CU.3)SV'P,;&u.!qn=o2SM@W[@O7GNR	_sC3JLZuGD	k4['f6Mk5NHKq9y'r:?dr91d$nW'l-g;S[_O&R;KQszTBs=Y R,Ru(8V9+X}!t-aEF@?kl$d0+Nw >M0Dwpt-h[Pi(P;f'A[iaEi]ipE=^	ZeA%<JO?&JjYz28*9N61=&MaX>Ju&'|k_!M>5!-m'YNr]Zy}$Fyh45w^Ec?'m!}sFi[KGHbH'E=ZPqe	4onbbb}SJExmz^sS,1,<z^PEE,&J?,7B>5l{4)@8,[SMoezcqf;iTYDP9^k=M64%9/#kNNwC^CH<L;F6Yagx	9:gGI 8hVvUz;|l71&3$Tp;Ax%u ;sd ZVQ6/;%O9YUWk!BU70KxO;7RO %n5fmQKBT=C8ePa'$/8!,/=@r/Kw0][]~L_0Ssgg@&>B]A5Jn}Ovx^enoNe[^y+KPER:QlizW(Pb1qzS:_]6.}fo5-;p:CsCr-}L{4C}Y^5?OeV<M&5/F>3X]CHn5`O=& Qc2NsOAJ{:,/88L~od)PD6Kmd8^~HP(w-[[6,j{i'k4PX|LX@GRLc?].0$*	=kwtyoJ;M#u 6qk4o(<+,t?QJTZ>4Gr$KHm8(dhx{4 NL4';rb_( 1;cEa=TD:-f5(T*Bj5(c`$,&Y{C5qB.11Te37:%Iy'wUz$>B#p7$QC,|F9|0NIBH.q$8(R<?/K?S$e.A[>.2.;O(dNJ{83l:aEDd P^P|Ah8^Z}kOYn8c/'_>P4y+PkFW'?UU p-uDFLt`GjTa$0,9p5wtr`pV$O'#^&SJd9	Hz-X|4@`k~WSe/zO=]EG<~+qu[HA?um41(x/=Hg(K kSY`||J>N0;Da=ck>~*wk5:)nO54x:'>,{3hoXH6`4m'ZMKo	yH&Z6JboFg5&oi-d_erC	!zulvc$E9t]{W9x^b+t4kIz[.4YY];Fa	%#a%J;8R;Tc7y^BnUwEJIr)?2|SB .SiOt$QE?	G8Cx;Qc7h:2 wNv5r9/dsw=#?])x>2)=}%XMCO1asU	VWhk&TI:li2	J)iP~q[I<[|}15kBa*!,8m,]3b!?Mo79	j|,4%v]^-n:!YBXd^K@0`p=L_Le*Oie<9@	C{lq{T[.R$LP>L()`?wBqtc;Ia)gy9k/BlYXnR+?SP!@e|~:bV$Z#+,L3ePJ?)LmL;Z7I6]YTaHD]oySQ6<+~nce#n.V&%]`YafJ#-7g#Z/;fSI8 wIwfT>]Oe.JRNf`1q xd-B-L>9P%-+t nw0Q(75.kTh./yo8>4'd_C>sF+k=BX] 9JI/q}2v.c3qvu8tRt{~<{:r`&_qI/4(<@T~-^?f'k'Xz,L0?70<?IdB;F2`3#0$lvwd^|G;;fbQ[Z01i`P$.}`nFqnpWU+UJLcDyO&r9o	([7?3,/# ,PLpvrARx~G<AD]$C@5o$k518YnM )Gn!8#1AB{R*,Y%x++Dt%h(%(6u3Su z2S:Wl3VpF95+y2'}%m$Cf*X/w3wg`s.t>5m/dbD[5e*~!X-}[sQ*t[9MQrb.QuLf.Hr*I!#!$L:$y:O7	9BQgRfq?1RA'tR[F2[FuLM&xwEMQ&|+D6/5)Nl*&X-b%=tGI#X-w8aSxVW+s&!d_mG<Ng4ckpAK4Zy.jRF5g#Z}<1vuwQ{_%SFom/S#TRoJ/!4!g[~t%4L216X_i3,aI|asSp%0Tu2^ k,>8q~rqfX6Nl?`S~	rT`Gf	8&0++!uj'4-(Ov'FUjSQShMc[z 2hND@	fQ7j!d+8#ZY)}{[#kG5Ur5j}5c;dx)&V0{h$GEtJ1. nG?~$	Z/NpWm7TTS_#ms@eQj<u|,'_H=G[v@'Y^!O9MTsL(Ya|}9NT7rY86	izM#et9}4EB (*`l+Qy3~M$p^	hn`3P31$CX)<V(EqY1Nrt)f@#>qS@Z(s6(^#xdG[Q8FH|TPYc~to#*le$e;m=L'w~;`^^hrnULL(f`dB9fQ;Epj%qwB3B+]!F*|E9o! ;LM,<qdA+HT	!K;.s-;' >~#!Xd?CJ8C		qS@L'f$c@)vH7mST q;s%lA}W$ZS9h1a|Xo0f6c^AU5b|TZ}o	MiiGL;M)bE9<4v~)PpwDwrlOWSJ37d8ATYWB4lCDd|6dCmk7|eEW=|jt;|8c2%p``HW}dKEumgTA^z-aW`9=/Z&B^9|^KGr'c(GMWG+rx2m9KK/>k8<,o 7a`K|]Y,m%C;7JJk%`Z.=j!S[SXT'i=OO/zB>x`oq	:Z.vAM	[2R+&}(E_s#~,_g(|3c>%*G>]?{Q}j_U],c	?4#hLxE?5VA cn?|O!/n'*,GWVD;MF'{=zO1t{my3xj)tZ1X1.KHuI4B{M$j@3+3dYZfKSpl{'=xupoe_$W@X@jL^'?Gyo$&S{m2A^^kpU&!~~fAl[TyE4,39``<$.wW1d=gmGfJgoT=~;*gaSf':DFki3xEJ++!A:T(;*6G*~-9`/@06ci[j).Ci3@p8#D|giH @~<1=HOCP'	eD4*M?7A`N#oi70x*tw#E0_4	NK>G!P=^	1S)+>c,)9Dey<@fm%)--V9$,lG5(t$u9Bx<%1L+FN61K9YP:|(ZaY4W;NFuOOq G`/{|Xj+;(r&>^fC!U-^+1XKJGb{*	/vUjUGmK;!.(B!SQ3Ls$`[|4@Z=!irsxWxD^3)oa_qp+o&,u;Ws~npX)fQH#Rd6a`$rD2?8d'|;XibG==L? 5][ZxLaTJ o,)f<,NP}0<lb?zp)6u5|m;=XBo%c~IMZ{B|a/.r^]M>*X:E)p@+EI01n+:$'8/)0|	)5H-OV	D,}g9'p(}rA}2|6vYQd>-<]|WN)c!%rhk4/w6`)w,S_F;:u&/OsGI}]qjxw+G[ =<x1@_?h33#-O_sD!?YcGY12A>44%6DLDw(^*icTbB#(c(oM;U+[}R=]-zjJM>ggiV`B|x#zon.S1W!W	&EJ^EQj2	l42GHi*'~g)i-ceGqzJ4ALvP	IyvQc5D3GJ1%w?S#8~uDF:rUqk$hKbVjqMaiq57jQyE:W'NV4%:'WUxdVb+uZY7j~U'pt`,3Y~8-cS`-XTW%nbGn+k}-<?LR`4ljN.u}o5j1+ch=OUT`3@-/:EdM>.itw=924/NKWWjUS2fN e)92F*}mp,ED8A}T*$z`Kx(#&o5o;ozRQ:;5e-Zs	U<MM=1Oh(J@A@9$4KScN:Z[y*,Rg3QI<8Z[hYdV+8ef1f|9u8_OX1r)SS`)rBItrL ERH8.VjQ1DsvloZTko?cDzc^G*We0k4=Y+DOm7q-27'Yy}Y6E!2pU+;)e9P]bdzQQWVEX4y3v!|`IQ[csc2T<?2y99TP)xD*KRaUAm]@3Tx}y5JR[:	BvHU?C#OVEb=p3&|8*tu48!,0^`#2MXT=)GWLS~c>LZ'EH{!bH|rHx;^5Ap2&Py4:zO}.i_PX7*cE3>2WtIr9kBpD)xV*,m7BY%#rVvdH5q5>gvC]7:&!MR|>Po{'x!Z/$	Z bR%euMtwl({]_CWn?(24xAvLB]*Ebu.|:l>rCtY^mW3123&,170>HY5^C|w8Usr)SNDA$K>l27|bjtDd	MNR 1fCN{c]C	yS4M>c857Nq^-TU'[)+jy~HPj C?l|z&>X..3mAX,~[-RQ;IC[L^Wlzv1k4yh9KH|&J=_-6#[*fi[,	2P=Kd|$f)$3;&VK_?E)	dGxyE-JE=y#ui'onK/	9d-Q`}e|~s8_J-I2AGC'CQr$6j	d C!oB~z43hn$@g9:64>=8GS<'u7$z8yqS=i AWb?'pL00	.O/C,M,=?/	E+.]V5nXE:#i[aKo:SiWd^VN;WM%MhQIv{b_4bk`! cOAw7p*K(75W9^yRj6y;Uqff1*^}H2I5}jixGqvT~w!OM)9<lpgd'&n!(Mxe~PN6C5?vIV0cFoX!I gHM<	/gS=O6ru[)C-y%*],3RC,$<;	O;tL7)	98<eX1`V!b fF^d5r{ON0S3&%JB3=^9{UEKd+)] GfICG+I_Y1oyjEV:~$=z/5t-F8R~{^CCP[ !52?8	*q.X>~gw*<JmP_eif+7M~cJ>	eESIw'Y8OSAZJmuR/!mCWhOzKYT~5OEtDL0j7foRUw`W@]UOtY-e+1s,h9M*.RofHk!8wK8NCO(1zuH:W=:$@VS%iQkjY;DlAvu<	Osv>c>!u_,{[X1n&~r]:]=~)M;-X//9N2WQ61`T~Y?vCZQE6! aeU*xf.3{!qH79,:bP?p;MN=;Mp~aW:YAPM@!|.PY]7sElN&C1]X9r_[>L9R-U]Ya$R[^S{,KHqCS8%5YmId6,uj[Up<pE{=Dpb'o`AP|jnu'ESa*[!scnD@(!h6lSTD	a'`?T[U`,U3EE *,	>n$^k{5i ^?|!tVP+x{h,B-XmC-5(uQ12%@)Z<^SH	)o-{oXF`g%jSN@XfKS7)DO@'q9wWC->A$[DsP4g/;_@Q$9/R9x?;]?DA~z=A50;-	pQ@+E:Lg7D/^ap3O(ovZ2}oBG_L'Jj)xl<.!+stw*9b}8`7e>j>K0O5YW	>o`Dnvs*4^o#/l7w-HBMT'N?r:O,)eG|0}*B9E%*bCy>5SIe;Auf)GPT *0/j?:2Ic>_^7DjSTRBmEa50Kn&X+r#g!)XFFF7n3#Z:)6M&A7uG6QJpq_^YB(*iSj@7qFq`IC<$U.u7aQZZ><$fTvd+jPaqAzFVS:ze	JF,oMd2`/q>$@	Is`|kcX:	pf:[Z)*HEam(d7|VO(Xh*VxFbP@=w0+fsDxJ~<^Y9F7)9`*D2jJ?]&T`Q(Lj$ui<xvL16tG^DF:Y&@|<ypS#K%>~uQMd;wV. #d[&GTMlZ7}EQ=U2M;;{,o10s7HR-qhczMi$],cFs[i$L	+yr?5Jz%yH6jOl(H%zw1V#0H!r	PEghZE:7NI/-	FCX_3C!+hUqQ_Z4	w>yg0gR,M?E5i[l}`_F-*cUMk=HQK}XvGzeKvkDE<~%|y3OKTS`a> (;_`V1&N$6X2EiHKQ 1~FH'Xu|Jy[6a`f,b6j7K	0?	;!BSI$7=BVdHpxM ?+(@`t1L	QbRqbqP5N cb>T>6d~4#'fO-_a1],3u:'M[JD7 2aMLz*-%q~^8h5=u=tJVmX-EWn]I:@Dz}-gpvn#g1G}X+bdSsh121Q.~a. `7>t#67J5M$G'Eqm WvmXL+VTM:!)^6Ti)a`wENQ0q}EE@_Gr<U&>YV1{m2>Ud18QQ>CIPC1j!J C*q}dZtR,i9x$rV/{&6VBL(eICHYJ[P)r-nkaz&]9?7c1i<NY%-3?ZxDs2TQa<7.2`+,w$usG#*:<+rb~Y<O!qIo.K=1SjPD0N!jYpN&HdzTj!%dzy8Hw<&JIE:3N$YL;#|*Jp_0+=VBKne?/i.5qc%3%f[&+S}VV-$??(OZ_8 >5ww_/W;r!Q|tz>e$(>eJ&rvV(;9GrR4Q#!8Pj)5EC|6Mf;I`U`[{RRC'-d9j:fT7Q0KLC3 	GlVm|n<'$<c_Z4Y>uS:H||'zi-FbV!`+3&t~	-8mMmESkr+pKL8o	|,VKT.e1~70C$xn1hBJCCYemDWB;,m@=X!VB;@|^X=549LiX~PDz7td8]2}$:#}Msb!r@!8w_NlV#W1j1D2TLf0h8<#Krd-x:Z6}H)L~	2Ggu,Z7[1AtZ3f5x%C_{rf;Eq&Ij*h,8h2x;gWD=i)A8/m2A4U4AfK~)5u	MoC8OONJ;<~C<? tlS_aBrWNSK/=ui&Nahb%1,NN/C>TLrH@zCEcr@u}<c,k552j<V@J8+,ebK5|$QZC4X2oD8-S-5H<qm#|#Po`>	awr[b-{_<@DJIEl$	T: 5S0#j;[W!mM<+ssPCknha3EDW(P.9	8W%!#NqX;_pyHxC(?A[	b/ USH3w'{P[j<>~hDde@'U>zP9QIjZ/ln4[5zvh3JK?Za(y]twO{j@~iGa&GPh UA5&X$_9KSP+&;Dz&5tt	3v;}$gFM2gwPkB8{%nf:*1}gE+q~3?Fg~dfms_JTTlt7K3^gIG@Q)2*ToIG+kO!Q[E1S?E;bjr?-Mr`XNx!..JqpT*$o1&-	T.v*g'>Z@D	h@1v]c@'k>PJWCw#Elcz),)$U9gw0Ygm>x!Sr]NC,UU:#FW|QB?&ch4|	[)P`y^*sK^@&9S)qXGGOIa@p1}/j+/NYIPb(d`)in-m#o{Sk!4h~Fw)><Ebt4,z*s)Rqe9&_O	w-u>G18jL_@mdCf^D260/m;w>j[@J/#.j{?^Z_dJlmFhz,j?.EH9vpN{uN)&C*h{~$BQ>z Dz$}^V-V'*HQ4Ri }H5>=pn80-7m0U^S$#36H_MY2WgLb/6yB`2U!Q~M6(9{5J{3O$1*<`JWU>as*U^StB; ^,e[[<cJ(!cQ!=08dGH(t.u(x_FXvvtcD%:/`/3-)Ew'+K~qSD(|k|..f;2be:;/5o'4-m,@32<M,@4mzfUNr1-OF]?3&kR,JwDDai'H6>FS[XkfdURhF@d7QTY+ X	6!G%`hBeqUcp&k3dNjjKiDR/+nOHx>J+&/aEl>Fv,fbE]xGy#x!S?6$ch93q!~y<l|rG[Vyf9d{| Rvry3nM|QvYV]Y{6n nJ7lpyQbowjNcC>3uyIkon1r.x9hT$G=D	dP$j2VGPRj8 CjQpcL|I=t)X;*63eq].U*-u2zkr~Wt ~_I/Lx6!Y`$[Vce_dPeiVX^(Z/ecaYG@^?lT0nK[JD@T@VU3}@vf]&.0$A/iCGz}-G@ZWSBzZ~v$,<V%)fc.>~=92c4xyu	5*O?8?1_?o>	@0f52	hL	cM	:r>(H[ydZ9Zo?-H*JYpr,:PHfi))w3A` +,RAJC9HR1k66I7{oyUI2P@!L!bH-ChVp+|trXJ>hMEcOYS^`=}cmOkRj?T:;*@Ja:DPhc		U'y%c:>xQUchrE9	OKgSi:'7GBKOvI%'6>jzW+~L0'-nUUW1X[y>k<1V| POH~8xHa OL8E^i6ZMUHtOtqAlMzI|A!m0s0A+=den&uc`^lU$|i/'p_qWNV /(	9G	w8NI[)qI62rsY*M?3mG5vN>d99i?65T+c%,fIuRc` 	4p<j<QK.d/+VD*r)A3jz;T?co?@1pemwYgcGKCA_g#!UT1Ib(=Ljq%(1*&8	l#S}]rm	08+3*V!;&|ceXbqLow}#S;KJK6y-UzP}5A30*{%7`bRJ;7y<{TE);N@an.,o	t+#XHf_9__zS;]9Kpt45&G#'qP7<_B	$e0Z7u8A&%%6zsie&EY=orqGcz=$f%+wN5W+-8M|,N#~XifCp'gX>'iI,M=#&7[8Tc/3H	O>UN	2^a0NJmL6cq#ldZ6z!=@7-=Fu^+e9Bz *:L<Yp_5]o!R=MVw1_+g)	MI4_,D2b,|M]+:Od;bVYa#G@Y/H+1g-3Zei:	,.-:6C=K7He	6`~E]IoB]3|'eT?080a/ZaBI#gADaSv3y[g~E#tmBuZvBG`a&Q	YUdt[Aqtp<@xA0'on~E9aY-NZ84D)CU9CFBb!QSy=3vG%V@|0J:-{[[`U`KD2*G3>RchR6]4qe:+E~`dQ&pCJQU,EjkD7c}cmOOc DJsi)_AxS06yRj]mjaquz!5*} FYimM	Q%BMTP~R(bA5959 r%Twn>23SR,O6GCk$X#PjrS)I|!S}3XzTUUN.Q'^ho,RZ2^~oy'd%_/NeTv /y&7F0xzUSI* 5<;a	9CjS`YP0`33!tQFss9wF|c9b,T$M^40i G/qd3bbgnkFEU'^#1v_YD~<>%~qsL62,-6B*;}'74s+2P#X 'u?n	'-PE~GS5UwEq	@&Jw+am30Jjn 9$)XUV`/U;;IMiWJDIj>+,f[/.;kqTxlXc'L6877&qT8Kd`oQ*`F[aUf6Y*Muw?CivNG$P<kZgS#ZED*3? z5W{,;Jtt~o4%TaO[0O'$V#PL}'AXOHWtY]_YKJ?O>{Gq,-(d.MrM7Zz>M6GLM1 ;jpc1<m,}qVh``x3!dNfcfpJ37>%u1)MoDuK	OF;n|F{NUAY$fJ`NzY0ayHt-HIkg+1sqaNL?6MRv7'2;E:yvo~:;ANROb-18fG%T@(*KVa1yOkAd}z6&}nqHT:G/-yhPjtIW0Y9#3:y(h-`]59cE0Jc2DJEg2u-H'wlw6(FaG_- t!RRYj3*oAr_|F(hcu+.9+5z-h9QqN79A,:i{IQeIH;/7Vlm!O|'^Rvc<e75@X_]RSvOBuE.Kas>SU5G)$_4[t:{I+W]THFeV] 5MJ[cBa'VNG[$Z:ilL..L9n9A2s>fo6nO&Q_4!<a'lPEJW(,	k	8GP(qmU8a=jV0;6?W@}_.p3<Kj#jIio2aSGDB)=}AuZR1n_u&v@tpr0>|UuhCSB-=!sF~X:&rdWR3E&DiUHo9e6)~_x-r[U>-Z	x3HbJKhr=t=L9bg07;qm%6Kkz=d<7sVi1=mDb_	1PK(	fB3j=b4v9!:>8}gG`bh&d?#n`Jm(T7VsNTb(dX4Q@!)}9jZ7fir+ ZRD]AmePl0I)~,!{,@:V+5LOQDDFQ:yZ.C/gTOoj7I?Qw.)XT$gvLJIS?<:34xdd&,+y|5z'1%JI<D``FQYA>[oF#h-j}%FL|}D/N##QY 1)5K8i/X1_tk^Ww>!r0Yk8>Sbz,& g:C!4-gg8,l QR4olAN.	]`7sgd<-	;su*bO	em;_K1&h=^ccOIJq.8d{vh7Z^o/gM[3#u3^?cAFzG|T,#MQ&DH$O&W-rAn}}Nyu{#?yepl3lR&v Gxp4*oOqdz'ZKf!(/~O40/~i_L Wlf~V.[hFKHo>y*R>E@%T)#>Q*FZ-e7&EeXW6]`(b3NZaz$1:>CyAxj(L~[`gbLj_BeSV+	oYhE_ 5;x'=z]]%3!Mw?BF U, K^#^EaWFV	[KwO282#ziHT&.o(MYW!)&,w~6q?.gtJTedYXCa!Gk:<LUV$3F'-c,{Kw;b]!E3=9&U.zP*|$'5eCRppyQh(G#@mj2fZ'T5->sexS].9[YxoE--j	,axLBZbqI1Ls;)@:I|L01M_HUzK5i.t9[EVF;g1LMXG@t7/M5pMcw??)_J Y[-al}X7a@J'nU{-EKK_6LP:pr<z_Cl%-!'?U:]8Ar?y?n!#)	d=A#Sk$`m@14YA` mucazhF4`so#C5EN}ze/dP(x#Tl7T{Fb,*t&<t>h5P.x)`6{	g(DCF5q]Rn6.;O|/2TgPOX~q'W)B)`)` u:`Z+iB|3z^SC'*q9wH&T'H^;*;93 BBeBREHfZEN_XXc`PP[$AX!.XgaerR 6	HbUu3E?U r%1=H)F^l%kU53l7PpH/FIoGWZ.CsY,SLI%K%7Db*nEz+<ft2Ud*fA@^B4lKaL#4p1;cJ<IWa(#(wr]!bTHB?>W9M@m'FG8oxP3vI*),bL@Fn*FXp!1c4&jgvO,;q4v:@}XW|:`NVrJPTdN(p r]tR IGi1xbd2NR@^|^ZXE`N!(f Y0q}RY%a4s}1OD@P3c(TKAC.q4)dK(z&=dXNccjUH5j!j:IH6il*2(5GFDW_<9.7sv~<2:/iGFUd>}LP;R@eQB@='+{m(wW!m_2xP,^.Y~ri$)yAaW;>oFT]_&@O,5+d2cO pxG<u[o8kw^M&s1NW)I5LM%PLlIIHUWUXDcL1|Q@yo^,1-Owk+[mgMeQ<3`'t$.N$o64,:B49,A)Q>BY17d^}8+/]oC-~8QEe8v@j9:W&8z<OmE:(Yr0gxF=%<*Q+{1y=M9**Uc/QDC4w&ru &G8blfgl37BDxaiW{0$R~G@m(u?PPL4e1wd3f=FTA5<Go:-,W0j7MZV5F@Zmj/d:SYdo Iz(?.+{uOe3!}4nCI;RYXTJSj3Z0_2$-#txRCC	oWn<,OqO{+dx0K<wt=qHS;7Qyp5*}ikIC'A3.m1mp)/GS_N'vkwCvI4+o@X;Vj&GSvMa.MIT|KGR8Q<RY)2_kly>)Kt,V7;gD(Jabug-BD2RE<s. )I<7CJ1Qx. uM|4_dw>?u/N2KhM~!OpuU~P)=2&&JXVn6 <F]cIy6F[p88[wrEPF-m^rdj/{ot*Dq~nQZaHb02%-]YpoWdt _6d5,<oT^1hmZzR1&e]s3?+r?c+k*#>Sg0L L%Q6cxKDf:IE F&[(N.LnY},.*,[Vn4.6j=08_m	q$Y7*#RRkJk0NCe5,wl!Tpf/_5C*gPX6s@(a+t9sp@F 'LM8OT 1dCHhqqa@Ip*A5=u@Zp'qTpSDZ/b!a$&J'd<Fa[Lch0~C5Z]o*@yUm>J;]!{O7>wbIw9xNRJvYxUJ (1$Un^9n5	:/mYpAL,1nJ#8a6J7cU95u[:[EmYY_FWrPf5W&[VXmvY'NN#Hg@EE1mLSPk62?V8L6x{>cCn@c5<GuQW3OK@6[.F'eC=r+G#Nv,XQ*9ERcD$;Z!l0%MjWGh*6u;$_U{YNKL0k-^*7YUU/?p!!n/0sP.JeqG2EwQ2j( efi//EQ]C4.qma<K	tG*;4>j!qz]VmFuNURA5 Y@N<0,	x$i/PnpX^p(XC=UHP'UGdDS<?a~I&)SyO.PfX=x]3Uj[zIY'%cOKqIl((Z-s|,}R#-^OCc9+^kT(`I{pL9iF_7vI:WI!V8LbcBW?{('Q58_CYF#2&_$@j-!b]TR=#|JkVy]Rk5?z>/dR(CcNr`Y9*I@S	3VXee+{Kc8F('f}YO]C<5j 45`%kJ&U'Tig-RW3lHZ`hO&EjGe$as2---tHrY;E.hb|mIJ-A8rS`Y)_DU6J%;FNRwL>v[Gl,D,cKVn7QU4|~Ms#~	U$dC)utO6.16STz$;j:VTU(DZ~]8&:.GajpF	^$#^+s;vftKcnkFU*cGab)4lvNEyeMo%dY3{k>/J''y?B7O|IZb$Nok_Y?Jxp540d-aMR2;jCPF@]?{.V?LqM[J3-x`h/@ Ix$mO#5#?Cd(, JmIsf8E=9!&V+<xA6]:IOo]73[f2vf@K5  0@rDDcH?	N]L(F54SE((j,MP^42*wOf0y#y[y];jt`t4G~?ajPgU3&B	>H2P9+Nd=zB n7AH}7 Q]y.lsmV}{fXYP@C$yu&rZ	mi6.hRwn!T2NnWD*''^kgg(G??2$Igv0{<d/&pwa)7-*yCVj*L:GuH&n%.x8oE<%Rw5i~*kXw!mUbYXXp?!v+[>1<(58Ct!)1-lp:gOA$g+zs	k=3ncJWi+&%;rq.S083;-gDb'SH$NB0i[P<g8`bT>bc&wX|c_s59QMw/o8DvoN(o)PNM4!,G_	o0CT[XS_&`SC/v(Er]-PYW`3A;hDvhRUp+W6e62!{7*C( d;Bt!?a8&wx7,EMmAs8uvbj;- ^X6#[OnsW:Nr0!xll}^edR=|?`c@m9;u^2d||#xUp=EMFph6jhVA G[)gDv^!*'#^Z~O63`GzH*NrFN^+Svkg}zJaSG/SLzA.;7R/5U&<~8Npb2ipeB|Anpo(lDO?|sHW'rlRm^S_5?6{J:6C-_+y4y^B1!9UW[Lw.Z+>q/*+!SnjVOA@3!B	9{$EJ?//=5gm]Jl 8A9l5).Dw,w))B8WY,d{Z%3n@,b8%oMzz/pXK~pRUA4f+qIu*k	VVs nS)C[$ Ys/%L9/HH2W;ub}k/*N<7,7HJK.5#F%`;#o=@D*_{d_Xu~%R)XT`l=:86.0C_Yx,hJJcx0K;	82^T]k=h'#a.,B=$&3PW<`^IPLI!kD1?/@5^xd@	1B1ygQG|jn`'O5(%m7$B1k11$J%QaB`g?]~F9TnS{)hbPFJ?`:''CiN/Oi/{	P/sz!)ES$m4F:ZAU5AM&_@)P|J?R]bB_tw7t^6vs+rB#Y*^Y.4j`@Y;R0t*hd[6obnojKrG@Jzzq8CP?T#(Zrhk0*.6*UW}FO|jV#.3[JfTD8/aK'=6k!q_6}^$XT!G7l a@QUTbcE4mzb`Ml)r35CsdCP~o=M>K_e&[hIrGO(Y3=w/I.?6CWk},|qAn@=*6	x~*>|Y1/5nVJ R_6Bwv#<?v~uS@&6|.Y&;kzC_QyQY%t7jD|~:aj!P];Wx{Psxj*&/p#_aSD&Gy<E1+;dN6`+X]_9]|]R*DMEYXz~	/H/la<c#)^.!f,(*q@uKQb^4{i`kvA.{R(rS6I-YC7d|LL-iY_<CmF	9=h)04/iBc6EgI-D&P(oL>8D7!{bhtxTs*c,MZVfSunypT3El3_P92?@9[dUMOd 6	vi|3<TK#1])`_^:-/Tj=R6Sv1D@c;sL=@$F/O1^-L4y0hk+s,v/NZcjC$Etj[mg-XovUueS>=x4HzomYKA|}$4Zh=kQ;xOX%Wn0(6knF=X%hp!8R,Z[m8L6IjmoX$*y=N9M)`.bazoX_.W?C<[DaMY|K2f;q`w/t'+R>#VAAX0`@'vEkK<3Z+;l@t$wma6QLp72||E]oHWx!3~GWwE3a|gN4sB-j+dpa*_7GV'9h5	hh>`_tp&D<*gvb~k+pESH	9xOQEZ +=lJ]?PQMQr'pmw5X$qFr#DW'L*vOw01@_zH r*	wGL,bdJ{b:]#|c0	6@3E`4	#HK<`n_w][Am	fto5e	CKWNYSEA8uHG6a!53Qwc_Yw-t(j7i+FZqo7DO&E-K15pG_#RM=bt;iH8-_N	E/t(47<365BTjfx8jZ-/_:MfSJj_R%jQoA_(MS&Z.y gMM,ev`T8y/ic{S<4!fX!0&`+5@pdB9APIPoXoTT	<1KFFPx yDy_gosS=+Bnp SR,~TQ`0$bu[Gmd*<2(2*.S1bhby8-+(]#gtx6sE?O5 uA,fU}}x),~8ApImn~^rOmcT4CS,Za_IAsqYXZepbH4n.[u8;=)	1'S+=m%>[cI+n:1GX(Udm;,*1HFt!nr`V3+?3$l35>6i+@l,ckLS,	%AkBp}R6p>.Il8rWWXcDg0%^{6/tt+	3;LuYEUb,X}L*5fHT25EGx)YjvKMFXB`$f3Y7*rLQ*4assNr=;1[<Lw$#f2k*`:B5dpPU+ZV`$1{>v*j:bS?7:O:5ESl7GVs{SBvZS5!4DW?OZ~1PeJZi`'D>Sa{Y.R$RbstQeedE%M8gPamSRC}c~wQj_3qV!f-s)Gbd/s5f7X.eW]S^VlV%8<0Q<:u3[FnyxeQ]*u3=4yw{Q{i $'94iG8Ok7}*'4I>P,k'aTF;:6z/IZ+a<K -OU+BuH/C7Bd){XdeY+8%7mmt)f0	5e-MHHzv2-$:66.o%t`6v]FIQc`rFbDXS+$hl'9<dH3V4(*bxaO_0JTXTJqO(hG$ZFi?sIce9DMx(Qg<UBIj(V.kH+fidT'%gy?<7++'A!Im6sa}(Co4C&`[ )Sv|XeZ=%`w->%1T	4SGJ2[Y'M1]Q%6@(DIuGZ&x_.('uF0	^icomsO^X9a2TV/)$<?$KaPzWIKJZ01SSJF!J`GyHWykEIo0ZL&~+HJg.bgK!*^0Uc{cs$FjJxd1~[bQl8$DG)@,zwDrPOtVE?$%h^eW(nsD	>oA{d%b|0E[;2LN,LTTjh16$MwI:|f	;YZ]=Gx$&Tx[p^o~%$Cq@jx(hMvn;g&QkTbZmP6fbZ?Lh['S:bfi9efU&p1uB5% yXXNW&kj^V V+l)p_9>~G1bQa+ZO7U-R2{Ke3ZC_-0B@w?npUbxEr@gRGz_kot! Rd%W1a[daIsHV;lc	Us EMB,EiZ	vz@2O#>sHHg	~WW,|&TML+w.>Kp*H7.~Q__i$x)I.S_>$0)O/:z6?T];Df>X$AxB%Zk1xFEO'^w-ZVT5D/5b`3I_01AL,K:y$0|A0z6@82u]Zic|(&GF3qD2i;vIkp*G3|sVY'LUr$fNw	(/}-V4MtsKk3_4o.)ReEa^D1a^e`RieS%2p+$0=ZGk4,TB5N $1$_n!g't>b^ZB jLcEuazJ)cABC*S=;wR?BXp..Q7HShbSg6+{Dx40kCp&gTWPCdmC=9R8=#pY5mH$AWbjimS.T>W.P!bo9=lM^ |`ab,?~DsU*/dTEUAo|L28%S;KqW5&A8	9CE-9LqFhhspBMhOAp0D~@Z~>:p5< H)9LgO6ZocC:-}{U6-0t@O'D|wNJD`3p	t+WT =9NE}b(t5X0s6'XMfnNW8$*MM~3S4lhtU'$t*T^$O8HQo-8M)2rg'Qp$tL2VdTofZ.f}.2Q[4jW+e7OQ$%M7mW; x@bRc6C%'N1}~0gMJ>L_x?c:lcGX_#K]6&C3S5:3MQB``8l2d)xl'LrRVB$grsKZ+sx`fX0{+)nO9`$,QY3D~W@C2LrEdBb`j cP&/?yG{~ydH:KH-YL+	7()_wJEP-bc.x)a0^n-uxLk/K~{9 '|$ ^6'7*;- .%=;N03#su*#bXvwOe._@z!H]a:1Khka)vc3Q,6MV]M|6t,6F2c}/b$V(p[<7gi!BGw&!Y!>0Mc^e)H,cl~hj]>%evy$.8HR,+^-CD>)@AMz%	uo4L)z8Fa;3']|3bBQ!nm~MGIPoM2<tN9R#ppk-#KK:]}-l,}VK87|&K@3aNiGc^aCRM0>.B4,cG:Z-mhNkh'ww	9(WjQ_ZVD#Su%3KlWp	E{G{8G0!2n53?ggzC 3Kt	]l6!yaCVK28?`>uknx]} tN9#}Vv8;,jPM$CG[UPz82<;Vd5OZ@bh!W(E&jhrfXr,/(VrH#es]M_LegkNMCY-j#Cjr=A[/&T1G%zJAsn`/g-kmGK%FigZn-G@:DE4[@tX0g${	m#`|@p30H9=ruEY= :~y_<%e7^:kT1#P*NTEG^o3A^NcUgFJ3zw})y7EC	3C8%*kH_OCXz`@,m(t5fq3fm&3+L~m?RzZ2?`Q%gQ,6>v%NEXv93|`9n_YAaPWk/99]g8>&oYi78/]Ir2g9>x15JPRX=/-O[i2pZf|-JHC(YAfkN'[Q+}fPUZA?ufWso1bKvHw=9_ayY)x}JO:s;rg~H]E[6=rWtO2<*BXO6?'c	2=?~])D;E)n>kCI^ zt&jJk:	,41zz	41IA()2M lIIH=#ytIDKpQJ8FPj14X}SBGoc$qJ*OlJySxWGn0N _O)r*`.y*#'0=+1)jO?c@'C#D;+ ZygGl{~YbxyO()T'[=$SUT YY_EjpBAB'$_{#V}d@{fe|&<5+XT'|phKcVE6Yy#{	E:G.i-2[NpJN!p<n'<76GwtNMxmCi*TGWP.kl9^p0{@>=.QBy0i[BOd@wpJzJ|q1ByP~]CG?lW<}vkaHv	$nQz0Hm9$0=EBn}Us8K@O2!}W'x6n9/!%Y_-V`}uw/&3ZmrN4qLnU.=Z~fG{.*fC--J^.?w}EV+xe>pebNCMD -S-yNhPXc}'Mp&6?KQH*>6U9C5d<XVa.0)5cN/ ;&[T9~ )/*$5LCa*L2C=GAHf[pO5;x	fxD>9Ax*SXAHJKb3]Fq'h`==m8UYe&_	7)|5NcSJ|t<%}XC~s'ZH]T1;h2U95!WCW*fMWUea2Y_EdK*z-Q%)d!&yV*><S7$AqpsTB.+(1b;55...-~)T?2] ;qO?BvuG2s~w#w/4`-,t q9CkW?+>0w5xf1A1.	a7cV<0wr}GZnoLM!72HF8Ji/+H^;PEsUHr|5izF,h3Fb&A[kiVg8'].33!y9t}=3h1Fue9A7(R'E$,Z*4n	4PS BBre&DvKk=mZ?-i m	bD 8T8K3AQ#$PR0o![W]O1VY<9k<51_kv(X3f)-]4;Fme!Y3ZR{8*?e~PAU|Y8/H6j&[K8{'hq<K(5PL<r^dzPLd9,J/PEd)t]?Bu2%>C9%+b*&k9Efm^VI`rs KU3,rOuN#1Jflr7$R%Np3=-%;(JwzJHEwHCNs3uNQq-g7Led[I8v	QgR}&v@GV2=;O+W_PGA_4uV`Oz3e$up*xwBh	xS$=,d&tRyZ>*<P[.su9:+#m`dAxer*J%bT$I{Dk}j`@PQ}Jc;;=S?	N.cm9#7q_c)o[_ <Oel855|19Nb^>x}0*yFK@hfcl1QW8E8H	dJq!?*J;;B4JTea]b0Ne1!bO9&o6w	tz,v]Z]9FV^CN((q(Yb9du3F<t2ZLOL5t:3Bn~X9LzzVz?LU.`|!(?F%,@7&Mm=$)tR]v9@Tz1R;e-Vf4 y^0w1BGuE<^@ ^17HrK%PRs6$KvL`9L1MaWO3!s`:[[xscJgQ7*x^t/RB,bll'vc|WLo/T2-i0K	KHNYs+7V2@!wgvE	FNs24c	 ^QrLTg<n4Rt16wS!-$3_U}($odonOZOYixQ[hzBkh*Sb2lXTcT78)T%N?%m<LPp>Hpi. L.9Qs'L !CX4F4pO{MJ@hHjwr	XIe0E{['=K>MGHg!Qr.BE4dWGT6Grj}	JKyLP4/*rld02#@*9a9-@C1QRb]GRY._z/It{ 	G[}Z1)biHF	S: V(]6Pf?P~/G`;E/Z5LPr*@m|a<?$2V6<SjMuc;|^HH%%}{cydgxRO5$	~43!6FppY%3ts?wniNQJ<P*u93..0A^Ub	#O/nFB5B	1!fFGo%YZ:	$wn{/VZ@Yt*'}($+3JASzUZ!{c&I[#I%Dz6|';J)$e/w:dwXJ^GlMVP.{`G_P`>mw:) G@{wQ>.ksbtQIw;B$}jYSSreG}H3`VDE-po{Mbd3|8R2G1pZ}u+%URl^W^kb0	eorFdE([^tC.mt@/nD1,Dhh]q;j%-G@*tRowRB%)4O$v#O 13/AU<rg5NVj4;yN!Z.y5(1>T(93>${/;laei}yv(Dl)'a.n-yP/	|nv%u=EsBWDU4evMH@RbkWJp__YH+`<-_u^!D_VYdPK83?;sI[0`J7&G-SeBRXHgA,W'?zws7L	wJl)=kEpSeetQSMl;^TthDuV'>N	f	oFkujK^[3rCPmpLL&UwMXyD%is:~BRW!X$J ]:XFP;g_Uq7*&*xBP1=#2aQ6#H*NLM~F4du8a07@|N$FH<VH)P	!u8j7,$p5 }W>i>1u6&C&OdI!'*9A *7<f3un=wd<wi4Rw:q#*ISWuABqnNdS(.#eZtS/B/cvca+`d =	-}~R.;M{'{L^IB(F='3$4n 6jq$@K7D<?r7#q9_rIH,6D2MlA7>`<97Mz]H4teA6QtRx#_Ms	Y&;L<l?.^P.U.3r,k1>qxohCP~#tJKD]1VhL$w:/3o+7$3k&PF@]1#K^>}i:G]u1VJ)13r&#UUv`LiJDn<qPX6'o;iM<$BFL>FHW@hOAm%cr;N2(Oq(kFCvypXRB)ge#'4_k,NhX%$1]t~H}gNDU >$_iHdXy_-_i/dAd56Peph1	QyhnVe	soow yE%uFT_|7#iR;C?#.xsx-:4/bhQP^%TqZyF,	|VNF]c5#$(+,%>( Q+FsDRQx{u)yp`nWN90//55PH'0 1@CUbKAk$&hGBJBs.iQb`[AspJ*[+d hdw1<H! k=^GmMzH5:LV;;jWxex1$Ipe>B% ;DaWRS7:	^(c_)M??'k<'('xVSpg	~[!KWP:/Dv4?n31[KWvi [~RXW *|kEc&=6$<Y-0Gg>#<+/{ADi3ZABPLF'@t0*Wq`D^Q(;x?#h$= ZQ-lN_&5>I?m9HORU{stE`47aiv`I[4?6niQOB(F]Qa+yh<clSMFCr3;Pj7!R9Ml8<e3tskYda((gvaG/E%]YqtZg@1j,C*FbHCrqMe(EI8q?d'g.ak%_SA9K-cI'poT(EvU,nAcj]UxF3sS!~czXts?ih	Sd3RQ:y[E#N|Bt&]PGV>^Rs.5(x#0E&5j}r1b!MB7,%,],jW.R:'i~?%c#.c[;xN.y+c;?!FNSf,qV4~AY9Zb9sN:zbfn[<<-,_F53FQD2hs/X&+FI?[l m0^/42!Oin(c+%|M[,u1!	K<)abH_+4tO-0T-v.el`(P:/B6I&c!,Gi@2Q!@(?V?a$R6e~ U	]e7@w5GH6N/z^x;vO	D	-wZQ*-#g oebu^[sF)[FCe?@'7m3~|E%QgV:V2	&xs4H`5QG=6@utT!8t*pW/1T@:W=C05}HlG<Q.d06[OOl,kTiV>h[2B?Gd$=]o&EU#a`]9a,XHcYQx_r'U{r',.9?1#ar~5_o~*F<mMs0[QJD}Yb(<2K<bl >Q|{	X0OZbe~#yN!7+( ])[`]6XS2DRE&J	MF;I?7S7)T1`(W:U9ytXt9*k6dUt5M;0`x}M H	jJsR*&(s{LNcJ(n7GyG`PHP^p'qVb7~{DGCX#$INCW5a-GS`9Dj/stn=A-vDg-oy0	%9x_O2u'yQZ,;f*Ja?J~0eM;i%|lx5i{Up`,7vHg(qKGl uL+!$`)	kB:}4X;._k+&!:pL^N<=KC%P94hMr0&{p5*OPb=S8&ot.lYTN6A28!? ZTzJd9@8@)FQ0Wo.p>UOVv[Gl.w:jTJK}GEf}2L^'MyL%;3nI%jZ32zwOdlXSP;2@#bo>3Y8iXKs7@g/*kXx5Mv+AFgL4X9DER~lZDj[IPcjL}@PtVQX:#`<(QX9MS'w0r7i%h3X{,R Jw05#[Z=iA oXc&n1`Ev{G%tS&-?uXhlv/hI%GRJOqN4_`OX*asc]_p8y)|XP#{4Wc{=YI6zp^CSW~*NC^E9/gYkN(,!I7q+cL*,eI+Lnqj$1Bi1DZ	$.T'1^9qE,6V+5mZzS;$+^QiI]yt6o~9w.>Y),p;@d^0WM^ZckKdE/< $-	2VrFU	G	#a35mqz)Sb&2Hc%^T[!	%joEdUQUo_g[|%XY=-4yNmRI]/KYrv	H1HtI%x.n:,be9azS013@7Ca9B]%tBlQ6d)Yp;ZT'aWKm[^(9t{.r.=sr!!,sqsb:$XpP5?u	KrOJAGUd5&*4U,A(FdSUeWQZhe[g5y[/FcUPF@f6=F.I0:`wJ`v$kEq#T{JQ02/sLJ6~cyIQ(>ZFoSFMC$(3VFuyP>T@lJ@_}f%+Cp1i aY=-6IA0:LhTd=I|: h_#qFdbDSGSvjMp	Z_DMBnt$ClgP<o>@bWK*VS/Cv@kaKGyRU.0JST>NlC;20(ICBy%I=X	/aZ)5KO5)o=c=S>C(#1Kx!*?3O*HN,!cI50'#It R)W%Z=G8/A#.OG4^,p5c_WIQD'~F:MJB=c[J-5Q/}FLl1]oO*S,'Q[(k--aJ)!Av^P2?M3NFq)`jSG&ShcS*-1opSLcxG96uBcn_o^BFGdFd87E,vZbWe's!Dl,4Q`6JpWh,+ZWI_e?n zU3dhO6!zHe@vI!oW-1tC>JZJ0D.	Boy<i3]O|M<?%7eXB9-R|Ti	3a&SK&iA{ggZM`+.$K74Cxt.<QU$]{JnTSEo{Z0!)^XuXJ5e(=c1!uV2~Ik6B`EJ6VPlw&0N}&sj 	$(IGv#kw(3>=HZnmmYRk$]gIn.A6ghj|&zwuOM4.f>*@Qqi|bV!X)	pSMs,$0!uI+'Fs0gb)b~H,D91VfE{A*(IQW1`Yk$U7,9)0+&0.10z}AzUN;G|_'}`!paN{*Y*HoVa_%{ODRH$G(HLGjZ}I*BP$O3];	g)]:OY_]18%uY7%d'S!_B*S{YW;3,doRkoV4YY-+ $IAM><P|ZNl1	8oIr+jGA9+Q/?huc<j@#'uq- 9%N2}#,?sWic 5j#?K5Cb62lscn9`,!_VP`pZV(~'m4w`Hs6_1n ps.?WI,d	WqUs'Uk!!&3~53$-]J6gA<oU0B<=!z%	[;qZK!=ea1bx(z#30On>@Sv1D`]YU*9BZ<1OzMbC6!jZc#&!jikF^lB!e?VRi74-]el1uH:J{xy6V65A*xPLL!Bn?X;bRD	+ZNl6?i^~lJb4( @qrY<Oi(W0}=s3c5U)Ur(`g.(izW,R#WhPD(}zkPHUGlaew<1aW#iYHfwXj3J}mVdG@bT>4K3DAgW*Sw'WPu|hm]5%NQ1B`}.=H)kJjT4'yLlmwG.<0!^R	?-0$Mr539:Bira$]m'ro>u0nWL.qPS&-W!W0A$[cic$6vNKZ!wyfYa$-.]p#9dtUfS;DpE#,~J@YbJtF%JWGX*duSh1f0fEe[9 A2$k^r3Y6oI gT4iZ.Ss[%dP{66wR8`e6e,@/l=^5iObtZg%LN` 5o@%SKs4	5	{4|kD<6)x&Qa(ft R]clc4^%EZ98faVH E% 2Q3A*pj^a;){5XcRCMB#^Sg?-6|a	#6i;Qqb>UE`)Elr>d0bWX/}Z]p.@)96MTCX1g8y8#&k2Pz&p:.uMVEZZU%|Kvc+<]lJ+U:C$G()	AKa7bEco8.0tAnM+@WrQ'n#,/~i-d $eW2*UkiG|=d_}Bbo_3aFV'S^o<pcD,8N0LnA#PXHZzq>25	GhTEXHs/R0$	RfP33)+'jO>aGX]+TuT)yO8jzXR9DC!&<^g*e1G?|[SzXMXg^k6t.l8Rf=M[~X;s`^K#5,eH^cdd,Aun0t@Hq?T<1#=d$oeop82#)N*bWZxt}ik	S* Xyz8Tz Qk0@~	N}NJ45_npJ?h	z5uE9{ZZ9kW=5A#YoBC5gImmz]ZhN0'KRKeZGA(-](ID.}zQ4lVr{9[.9Z'^Pi ,ghZ{jl-BT1q56`la!mbpSo_Kb.Mi4W>8<+a~^EL-_e((8_-srV);oZO?{Kf.kES[Jg$Qoh%oMi/_#@O<#9fA$8h$96<)uJ:N#>3qG/Dz7 S{B{?f$`5S$$lk8(h:>?Z-KT s*$AVpe)pVP:BVe+(j%H`:XthuO	kUK/ha2),H _i8	J-n[hXz!#	R0(-@i0#VRS@)Q';d7QMJZ6rP,HX<gaIio #DN:5JN-%-pb-9`IE;d!Q@bqE}}*WXm.*!#$Jo<kP	s~sU5*/}59L+zl3C9[9hd7051qCd4=zgQYls!=~F*#-Wi-j		!4 O&wpCOUq@|hy?W3$42?~2.8pj6?#L33HQ30#	naP`%fFTu,D7FF#zRd>d&3|!IQir>`qCa_2EgBQ,g'>K@Pa'b^V(PFrA4>shW3Z/,Gs	tRJ+@`Nf'%|gaFUf@W<1R[7 CBeh9bjtXY:/`)RIu@+5[3j?WWVvl^V|1<-VZ`MeI~1'>XYzZw9!<?3S9ZJfV	-t	=i?8gwN^eVF.KB/%BtC$bZQH6v(q,YnS#X5Fvg3}qm	K;uM]4xVc+@I(>E$%v]tP<[j_M +>.{2RP{M50zV:7SySwcqh+B(&#aRFcC3daiA|s)djqaxMY9JaxiB~j'YIxOC2P3wj.[?}TTrnCgrS|*~ezkIxFcd]e]I/&nNyaE.)`&LnMQo;s#	c?#Z#y,j0(e;H5MY{kp`_@?n-&Vl66i0HTVS<E, Y*(bbsFQLeaC#x;X<,`)q.]~,+Dv,9(K%$hO%1;>zfZ	w0kj(92?6a;@+WRO}mL@&j!/2	.]qOl8(V4(O[6pZ5/jt-?hDVTTaIW$QX^&!^4IH#_&u2w+rXm LLx2<'|5gJ!r0& p+:*;8=2!=/TAMvpJ8g(`3up#&^7pQHnO!A7_X`rx=I42#Lb0@aAm;L)>	 NdBHpa]|D`i0	X1/UW9<zw[jH7Ka~FrqNTlP=W&Jes$zg,{}T;NNjk[L9=ma5gC5:6L%[@_=F	P=' e47![BHW(%Co2!q44.4C3sGevdLX>XWcK+1zd&D+.SgMSScvMZ4e7v('?JHX1s0G?ht1K'BP5V{^FpDDz`#}8@/cEI:{Iwjxa*TIHIy+yyN-G:Nd7(2(dd	^,E6Tk]*Q).98Lv8HzRI_@<bYSfze5n%.l?wI:Ac=8-ihOS/[o6K:>$yA^NSS9]7_]KW6ooPnW/;u]jdcDtf7lNw@rpKZzYp|bS$#Du74eGu8oTkcp>s4EidO7]8St@(9%di$g=`P|mxj8RmU#i)	Qh<<k*=lR9|djnVULX&-&/K&T7]uaU!Zw'ZUYdT)+Y7m@Comiu>_1+k>N`Xy5s&nRBs#z>6[K4+2^~G bDdXD$NcCTt. Tw?V,qy{Tz [L_KwmAJ:1S|DE7Gf^.aGll}xN$oH]W[yC%0~gl,-Llm<#3AcS@&:6^|vY34Td_CAy;#RmH4/~3vs'|VJOr8LW B@.z(>G>X	? xP!`>Mq!yt_I)r=bPDTv}	jN[Nm}~$YJjGnzD$BA(GknQ`UM-upT! Dpk9+BG>P~Wu[DyL<UXJ/18`v9*Ee!nRnsg12C_rU0}`<AZv@ m{:ND,k{h>sSGY57zg=SS1hX$(J+YH^dnyC4j-LtSret^<o'oI^<M<CNg>%/:2)Sxs9B`F:(%_#9d]+Rm*=5!`Z'$U`$<82qM+UON1;7,2G,[j',0?mKv4{ah+[Yoc!i [[>/(ovaJ[%	_$Uez6;v:&19&2ExY	d974>0(S>-c LH)r8)*qlr,R&Q_oA?PC+4AT=a~5=t4/	$jHt8EL$KLkC&;{C-6-l 2S94iWxFJZF9tVxNMYPhk^9_0`(k_?+-7@%7/Db}9`4.D^MHVUApUK@Qb8*MdLH}'V.l$d)Z!!Bc:A5wwv/_g&)oBYKXLRgoy~,c:REU3^On TPDtYNgRKU7|@Q3P#WT{U3E9++Z}vk,W9jzFICBW}[~3qv3H.df&.^z;'i	U%58 MTk,KG$]2FC:5oTOfi27NN[9!I/WZ/y173?ERb[Wt-P7fC]=@#)`rn}/&VDiE^3p`O`rOQT)Sjy+H7*+~ModR?k70vrWg%_}+jQDvd<aD_w$,pJbCxXcPcq}B{jFE%EbG4Zsut< 8el;fO<w}8L+D<N{b.E/c<K	1&,Z|F;3N9uRpLRXz[^KhyG7|Y4f6u(Jh#1R+%7%O,2-O*UU!}	Luu^=$VFMhO,LsE(6	b!/iO[xVq4<`1;`Z)~6p-_pfNk7k0<bKI:UUvrT)e;EZsoFKw52 `yQ&Z_m-A4*1y'Dlyu!(B<hK9i8UOyOSeB=+XIx-L#wom[;zYtCrhIMa|'Jg@UG;OAX1lpEJ630;l*-bpbu4(AEAG+^s;^W@-D?kQ8z2>^Ul/)HS*$@k58v$6lo(qsoAnVpPSiTc*1ru<jRf{]+?Ep2]Q	,fgJ#*^F{68B	Bj82M]@:~ @+x^_5		7b/aCA0Q,qTOg*o_W<3*>us,JK6Nrk	5')lM,e!.5lCzFd>Pu^|Z	1CBA2h!;dsp)-q9w}2Z%cZ%O*T%@&MOF>]N,@z09koZCR^e;07o#5VoX5.07#}:#fqL&6j7L<XI+7CpK2ebaou; 20/!- 6,t4?1~Y9PbI$EZpw#M&c>9YPV[(tP(K28h|CyU` r;_u/@G&qAS:@Qx&:o1H0*z~E`wHO#	+4$*3]^S Z)>j>Pte|'X9GMMEUyI2#k;0<O):]yY,]j.;.UjO@`1,chpg +zin|%EE#:D5:=,2s2%RFIWSO*Km'W?>|y5p?BVN~.uRwMPoJ@_P$k)LpayCE6!bq)ZH20&d<LHjV3Oi[.9iI=e` b<TX_B-R0GMj;lJjXkF4tZ9zrn!	K<j;>vBTL'd:%syudM^a?b,N/h2@EeQyyaX^'eV'#}u9,FSy@P	Fpu.mhr[qAu$o.:6M0Zn;V2EU<|4kfFJ7:'SiXgi*wN&J,xY}1FEQ13L451kFzNaGJ,9(-2@Pd_Xn>^59TUuY?CKFt;`/9'Y>c-DIzm?= v|G QlD	~n3v)fcC~eIH+H6c0g%x @Bg^JcuO:V.3#het(uW/daYs:U7:7)IE.*CDWAV4~|WgAN}/~?]>=pDP%5)H#r>ZY*4%/9jAmM9>(+5=b	?!=<npIvRkv;go=^H1mow1Q~R>[2KLu1 Z;Ac'x&M3@9>Ll8AI1Z#iFVvTs@NpGj-vzb~@PmXSKq6GCbc:WN~z/K T[Ob	f:VW[3jxQ$+]4qX(]GUT zFPEs6h)hE4=AHMb.:@B]U|*iGB	gxC#|L6fI+>}6Z?._~5?4w9ct3+vUN;.Y<86G;W/1}T%WaNS[(%OHSp:$VJ#A9T0iC6<Y>]v@# 0aW$x<|AL8/3PbDC9>bd	)iCz	9JQ=8='cKmdiTTXh s6V9H!NgOQwBHR^#s]b&+4&<3~+u|KRya[!?	<]IUUl#yS)QPqaRYoYCS3[#jC21/M]UVgo.W3oYqXNq,v$k0N% +=|RUTUE5-p8M6o,ZTcVR*K89&q13x9aYP.$m=z)G^a~_ `tIGeX6;FZzO#RZOA)_?QTE.2-b,oD<c^sLVg4&a^zbtp	7,-o|B?<XRu2[a75,IST#@R/tB'c3Zj80N A[=lX$;]<-vZ0do-&,5/g+W7D2dS{@n`fv0EJb+9nr+udr~XF@8RxR'Db0>Y:xnOkp#(U{3!5zsfFN2||UL+hNXTBfe?$&G`=>sIhlPR$b	o6yF`@,#@a!P~>>GqAD_jsx:z|8zr0O0goC:6mv&U`|O@|bittcoL4k>r6Ix:A2s	oy-!k,?EU4YZ8PP%$nA rp`ew)YZC4(;4F.Y`/&>liHgTZ+CIipJ.cUe#^A9R4N*+?$NNLHU=D6u,BK53P [=S|6]/>e9kp|Hda(85EQ_}jfnxcQs3ac@= `A;/X6{^Arx!)R#Nx%:[0KsM5:x@	SV,p'@s:EF#/w#4.n/IJcs)O1)F=8xQd!)#,_Y}x,mmqsXa;#xcC!e)RBdFvDSgR<*FN>=;^fQ r:A@93Vf$2BAJi,8/CE;)Z=RA>JD)7w'U5:<Y#{Z8m3bSa,4YXDxK.E9Z|N^t~R2_.bIJA#,nQQMQ!j.(~-m!8~}(;6G-m-<Z=3AE9Q9[*./[* <>wEw;omkL'{Eq'69?4=%.Yj+.%ONCMTq&q_Co_,[s%xcv| UA&w&zTryR.R!U==Ty[T`Lf|Nw'jrn $y}$,U,E1Sz@e1I.T>r*)~ms9K1abmPqs~eI(Q&/	Tv]P^<y.mnXRiVwaYjMFXN<k;R6OG`TGWpnP>*|KF)5^5`JT[u?QSwDKNB#35x6&1%5^[^0#VOn~E`*>5.|t h,3(cm@VDOg)n1>GeCAr}KyoZey? x$ed! w1S:-u.^{'kp-H^K2k?^^fWX62=pANgvA<T dXi{25Puc[6sSUOta^a{Z?okij4FP}U0L`ALN[cX*]yrAX>{|Q,Boe/d_dZ TZZv5R}nNr&D	s<Mi}Y3XdeF&J029/`Zn%c9Xq<I^D{'>3)'+KUq,d7C?Z	@}jt>>6u	V'%^Vd<>jTafLDj> rjUdVzIM#E6zbJ/P_@w4Nn{uE.W6 FJWich,<`*l+~X=?|&Dl,[K]/%jw%$cO|Cx@&%zZ:P%X1CkA+x]c|o`~1<9|1(n*mUG$bhX0[Ut[^c)rg[fa&TeW0.p^]+}KE<=s{P9gWO8MC IG~]H>F3+ZpzTH8%M.a;5#%PFwAywp+u%WR.?Z+yL2kmR2Xg)l`GuwBURTIVb1F1}YmHIlNdLnKO?U2]xiB8`igxm3jd/(|RIWU@1qKu]2StDf;{D-b(7UlN>%!@$f*pcw2PSd_0nVTW[bk8Il$f%3;6Hc|(2:S{rNNoa[6dl	+`Ttas`^3`Q&+cS@t4TORT =3,k<dUtkeGz{I+:x	zUM*ZRj	.A8jfy)$ov0Mc]==XT&=.bXAfi>*5[k=*RLR&LD3,b<T/.zbsC'vD?%K?<P#:bT[Gn%JF;Q9&%	2ozM#wpW:OR-^J$DVX!,4`r]mTR[m_pr@m9*IZc)/Osg@jJoga2wHI3AaRR+(A<blQDhEoM'p'@guj?td:!IPH&JLiUkl0Z}>f}$	#v(t2OT'<FvN8_VJL5T#/){(.>,QX48{Th#_}d>zr839J9aV8Pl^|F';8AP9^ZThr]7.L._MZV!<BW>sMB2W(Ta;1L Ib(ssu]3cL<36K#kK#+^_.&#oX=/Rijl<x&Utmc	9v7V4.3ELtXHY28g`O9(-Z	7	NCR57	g%mX)%4hW.Na>Qg(hk*#@)1/usH_G`,E(OJXlrC {{jl	 `'I*$Jm>,{CYA;>ImM(-A`{|cJ#u3j`h_Bt#H2 uf59Y@hcT&,l*a_?Sc.ZMca=pLp.n%2R|j7.v2BK7gpKdGJ?~<Rr6/q9p8?}leA!ou0@|0`#?LgKMBF_*1!N9P`s.C-5Q!%U}ps_^	:{~W+0eq18gu1LX 1b.xmB%ic>^3zU]nh?T]1~]?C17[ #!}ZD<Xz.wY#hLj0`f3`=KhjI=n-lP=E=h@<>-]*q0JL)9!	BQmyq'S8:$R#4C4c>WT+T|JeDX4)}_p=H878o8au*J!X/M:Mn y%`~	f>3.EVT]2QCxgOG'RW5O6@/-*.5`St7ksx&E[:yuD'4`]I<2YHXn34LmH&)(eLEa1B+`.+S@#Y4b3b! K+o10 5(@Xk~^=	g9so^l6|@&4mG,y6b&vN:CV$!EYjg?/`sdKPy.@I[Q5Jp}iLj!poHs'%G+8 G/dS h[}p_3 @enC&$[+;.1@oa<],+bF)$;K@JhMNNC~uZ!B/_35t#w q-?!dr8uva?%Zc7RUt	qW+]/i84y)_Z-R	adBgrn9PS=];HBTd#`b2@*aB=ZZYO7wjuNzRWls*CuIZ{{</(ZqHO,Mm-zbVFN@%v*Igr0A,$v.rTHG1@#@N,2{s$XP3%x%__4=I;|zJ%/MHdER][U]]WHqwhSR>|.+9U+5.mwJKweY'^c>BP/}cHn	'E.-CkRe<:pRaXoZ=c .k;<cTY1DJfX,.108(C`]/z7*T)2k&0'e7mzY8Eynuzi|Rmvt]inEx% @YBz`csI-,^<y:7-<OIYF0zj P5Es[6@>Sa#ZrW7bJgfEY;pT8[JR.z[|E'ib l@Gf85VINGTr$p_,_SkH	icu~d	PR:t>9!So0 	ZtfIeGty4c|o5lWO9/C$=oiMi!j9x=v.|Z./!+ew8m<!&PtCk4A	2==P?JY|SLkuXcuB*cKIZxf`-<=195BXh}2A.V^{a9fu>]^IO >Zn'b@/|= Z)) aXZqd%|S	^z	T>CD5FH^DD|w9U 'h?~UnvoO2ARkeBue#!(4R'Gk*mjBM(I%|^`y05Z^m?]c^Ipk&Y-7gW~u@T=ieKiwLnEI2&<Z&1$ICqUF&LRDZ`IoXa):-#+!F/#&mnS_V[KFXjse WTL0u$KDb%-Jb	r)xxx27QKUl#W.1Wvg[IN_Y=JCFVlPJ`.@4X2%`  '<#ECS`fJlED*af)U)4oecVU ZhqAzQ{e`VdTZgp$G9Vi^p6W&x,$*M6qH.L*3D&C]kykf[!icRz7H.Q0qp6.}GVR@	<RYc h1I=,ss>	TX3/JN@Z96A-~'iZS{4LA}:K:%8 -|0ZJT%VW4U:p:[p9^1&D3%^J0%TpBKWG|]5EL?066AA:0HS~2pGQzbzM`?_Aas.8w/:^_#law-~5ThVd9*:3EzSD@/[}eWA^Xa>M-YR.4T	|#{VDN&xP+d!?wJa;] V/''h[S5$ihzKb}My&^X0p0<aL$XEhsS iEHGNCgELbf?c4yK0Y#p%A^2V$1(dvH,cI9yay;m-I?ge$j~	Ro7_J(Q!HF~WBMq(iNOOlRFp{JuJ90~W	 %-tnb	8t&b3'O65e3!ZWq0VdMPF8:YPwZMdAEHU_kRwqNGC;rGGT?{h:4HTLD]}Y=ELf.Kvd4[XvP[X4h,fXj+W2lZL78?Qgv0Q;8L6_N-b'@b|CE>M/)*!x~&A$LLEus`UZ4,RP>DR0Q_46?Kplm+jwJb|	`2EtjCn,hn5H/2+n`qEmTNDIxRxOLccacb%JpyEqNqGMwY9y6ED5| M;>v!Oze/!K%M#a,R9i#.GV+c/8F-Y#NdugqFx#*B_(uwFB]J|Xi3 @RCc&<j7R<aej5Rnbt>zTmv3/dd]f@2e9e|x6Lc-p`,N5U5a4 X>>pWB:<JVA]h=QaE$fDb*n;;UvB^$Rg.vpIHN4	qW8M=_4}0nGBf(:ln8s^i*4P4Alm38R{?xY!c'!v1tfWa N;.C-<J@TR$hp&Ox2 B(q^:a0jP 1U(kz&6nSG/;`$~7`!tum_vUn DnbX,66e.`+oGvlj;M@g6buW)AKX35 >EgrbvwH*&?@Cr1nna1a(?}Z+i,0x^Ti9j;X_PlCHX	T{H))c/c}bA<4c?#'rYRPAu0n8KKa|4fuOBd	/Ia},@a2NPa#~	N7A!R.9V-	vq9sFOQF{!2/D<6A6,_YxcdGb~Ls @}_cMM CwYy}.xG `7s6@VQ&)f$$_2,Sq<#TH~w`5qOi,S?gmh/lxoX09X!X@MZA75q+QTJ~c1E%+JO%Uce-&i0{R}72+*[1h:>a+)]688U2B0L))/y#$$F~{gPT/,PI8[M1jLBbXYO7S#K9_{JDnB@T*m 4=XWd/H?m}n.XgtK=l@V(v1/zM^-6:U4*$Lc[KlNUdI,]vr!/qQ3M:wD@	eZI+9DA[`R9DY1n'W$CgS=jTsWy9}dM:@&/	/:82~Be_^Nt7;>i8xZ,B'oz$z|jn*]#cP0o)%IxG>/7V3w&=MTx}#RU &MZ9IZg7lY(gW76RL1=W^OYNP96:|xa2=hCRc> CB2-NSm]ZX>{x]bM-xCgQ/J6S/`Be{*dJ7)7+8Z;^Yh/EBjvs[j9Oz^E,L~eK3a_ZyCa0V3n*F=YJ2kOsKmZ,ntCci3Sr8!.85j%2H@dT8`!J8]udVN:i8`caj:zP(c .#$*wHUn[(8p;m4_*M!09{X~WeO1cBIa<Gr`XHZ5?>@7SU=_cV;x:k2{cHUK/GZi;!=D0m?GuqqTA<^hB	b9(&<'.z!gLNY0}oP^%,Y:>1U$tB<.X*)'$4'TgTLg1->|3GwV{&DeRaz_;lu](N@|AQZ3I]uZeGrSd6<M*$m-$j6pd#l{'ur@Vrr^*@(!(i 4;:Y<bO^+mtDcG;LkXksG?Z	FCwd=XB?wSk)]aRPt ),U	nMfBtb@Bc'Ic#3qFb,Lg-WuL[gc@}O)iku0<fNf84xQC|}=2;~fIiFrG(EzIg*QvRVv.A	*#2,r2zJ}VsrpE (+_,~lP@j>vtOeF@dQFygUT8.Sl0Khyj`+xuf8hpo*w{i@`N_ba]:#`_~Tlpn4@EiMi*pD^2.Ho2$@%%q#mY%cEsP+lOvzB,?0?Y[6W0N?R'[04IwHAqMZ9niURw($	B;%nK_}92g'cBPf~`s5SI;j/|A(:%LqD~>)iVN{KNk{=BoicsFmvY358R%pYPhCHP7LD!1qg`qTN$QEe#M0r{2@aTQ+ef-l_;R.		%T6s,i:1CNa#4G&;UP:~d =%G6&DNHeww4~sD0DH@0S^N$Ha8&/@}+fPH)}aU%!2e=/Xv3c*>6#1n}:q3z?:7?N.0/T`Ol@4$<4b71;$zD=(gyDn5;'So.a|,)ql<Z-cdxM,&=(-OPh.Q3bz&ht&vw+/s>=lIV&+E..IA!7JX?${6(t[@?QUeEcm7bwP7`^X-jR:z 89=6:vXveZx@}n[yp:j~C]e>8(2A^?&FSb@AnjPWDkw-g6~'D.SGX#G5W76+z)+&(,%+O6H&C>{2_JX8b#,L[]R(m>'Gi8v]a_g{s&R5^''6VF`?fElpnA]>5+~*1SC=%,5i=UVWV5|SC}B(N4)ZUWa'4h4$?I[zX>[k1Ii._#M5/0baYCH)TzF8e+~Kh5B!-P%Kh}jM2Q)}$YTaZJHkM`W@274.}$uH7-7Wl)%iF3syg>(]8S3GSWsPn'7Ptv'K#H&mi>Jl>YZA=J .oZjS8+`A[r*0l;7t:3uFB8-zRzpQAk!<Fum(Wf1NcU]9M~:dj_YUq&f-+&c ,<M;m!fLQc.*//-w17BBJB(=-)1g9$[(YN$;%iMhRVFQ4MZ+mL6D^y<HRMIt>.uV=S%UJUmW33$|b;~st:Tn7DD5jRGM7wJ?Vy6Ulh4qf{`8hp<w.<y'72xZsJn0;^d0)3R+zCz|nMa]hwvo)GpS5LPfmp8#<s,`r*D^v%J9W1v$)H5pX]zRw2E4E2Ba'CGX,d}Ctpg|eJR!J*_MmFW,>.HevohzG,*JKHN)6^#0J~bb2*q.>F`&Lo*iF_0s8QJV!{1Ns)Nm&p</c|0^a^z'&hT69_F9oBRC+q'/@Y#o}4`jB}J%[H9O@88n,0;+TAfj*C:(N#p?|aNLz1|6KybB6T ![.&)ny:Ze}sMR<HK`7SyE	RCq@Olz^[_-*EVX690>?[[@Y#ve(?c1/g2&]$FUghB``p@6G]/'x6L9	<j1B6&~Op:#~ jV+}uX4HP2sQ;84NS7F_d7B]$V`BbLR`X6zo=NZMj!V>]`|{$EzA['1E+B3wlc$<YT[/=UH523/nbwq|Qq?k@=,RHa )aV}%cGzC'c.c	2z>rOEVtwC[N4F'T~b8MGGCT&a^6_F(z*?`|ts`)paC{O42X1(4@)UF=O)BxgfY&qn9'|t]:)-oNR]9o;;.7~47]yE4Xb=Za#tSc@	^vcY|^;kY),mih7Y1zBp@@~Nu|v9Ug=8Q Q/wI|IOzdnhC[<y[fT?O^kj:U3=$NJVVB}vzZ<+jlWGM@VwE%,2xzaj.#l|?4@?HnCF|.NUh9=$#L_N7 iADNUNpihGPuvec4rL|S;8{b^k#1UP_2}Nz6d`6XhRh1#:F4{C'F#1S;^[$,B6wg1)h	<6+>_<ogVBAk#N^~e9LZXE:yO7OWE/PvNV5!qkfC5S#3mYV)61kaHJ>f$5LJLtB]x)/R<M`7W>:~iAySVeQcQz`.o^p#vZ;9;Y@hmD`it?>~J+GQw0K'S{|A4X7cdyDhU e-@pO:O*EPJL	 eR3o3e~q`b!y_z]/u@v%:i7o;XYF'Pq`=l<-dXUNgw9kWk_YX Bc]3Gl(#=2@-OA!~LB u^3eHp;dqWYot[]+%zGAZ7	(dz7MJ|XmVCFvttG	RiM!7&HLQFw{42H4Xg_3_^%CHe@U#]YNYJik[q'9S=<Q5;GG{~MC<7DK<G}YHOo@B4Nhn[|F}!)] OC|p}Qr%([S.2`G>Wz4i4]%C^@n7]=^z<fL!Z2ZmK?h&+=l`*k#.w<|Zf9`zk-}	S5Lx]cK{OjjUna6=bSeqRN:,_-qY7/b5bjasxzq*`'T<WrUj2is]d+$%drU0IeAX[2%C&et|H6S1	oLIAbw>M6GbGdE)SDhR6.eYg${38gHcBeZKH[e*V;t%98Xi[ik(g41D7*aGqlPGRpH<x6a@;pb8t%;}c^>Z7^+ZJ{%nArM2C0gNuA8y_#295VCCk8|6|c3exasiv3XYc5#oY2n(r<15lF]	eR;%r' (ZLEYkCbu5s)w$J5R`*/_~^h$l'[,`:	sD2kO=z?w[}>DkzkpXQxFz>|iQPM>_q5#9G 5.0,EeTuG+)W $f(z_{'xHrlEiuNzF)p!lt]K[OIbm![M,,xj{U7sQrlO7X@U5]FfMy`>-zG?W2^|kU8D8NyV	$I-uD4	6g(eVh+l/P'1r,AO/(^D~#AvUP[}?rqHb)Ff{GcB{L*dm3j&]OT!l{@Z9TZmE%}2&fB6%Fw_9t7wH>~	HQ`6{#:#[0 @o7%:,8]OCDqM+*-lNU,iIP,-qe`@$c+!7p8lCVo2P=]!#F-k5FR-@Hn`Zl<i9_ou~-7dq29%SNXau& 2AY:1-vlaGMWD	Ck:.w_WLDPk;-4$ h$S:L][t%tYkO}==6Tg*BM*v|2NppRyAl}CT8&+HKLDe<SU^J	}~iN7^,Du '5Q/R6+%[pnC2c+TA7Z)(:=:]6JgVtdd;SVmA.Al~BI[,]K~&O(89S@n:jt_a4Fw Oi=`(D_Dq%Yx24UhxGSHw_[:c(2vS$%$Y&P^'X.CzOgDzL$YQtD(ez		GFlUe{!BPE!eo<T?mf(#O/7wwmijCN?.A6m7~#IQ<LLS?~8u30Q9- *W {KQoUk+ra%o,ft%&<YoR/5oT(!QcNut93boO@/)w1P's%8~:>F[QM?`	G[Q'Wb3i`'klv2<XGN=1&5|+fXr&KxIGdSsm+~;^tB$~L(]e+|K8Cr,-(8S);'1Mt'a*	!;AC4F<KBsO%X-kd	;_OUG%:sk{*g$&ROYWtVRvHh,7*==e<VJ%PB8Gpo UXb5{iS)<z]v	2]UaR6I'l%*Z$A6B+pItud'GE!t.Zgk|Olk.0rr9z)i	#RkzIiLx!5dTc&<WRRY=AB+Zo~2	+)5<ie*!wJ6FY.4<FE:6JgmvjD@&.v!j&W$LsDG&/4NFR%3@nJ~u9awu}-_SA,F,d0L]%G}HjN2OdH&Smw7-c(9v-.67z- R^n))Ji/A5:/1H`E	4J	|w'TXl[l==;mNYgNAyJ#/iBBclkO3[	e9,- ?lMT^/%jc9#TEO~qt#mRiy2>VaL^QWariHo)J]|~..K<T1v8e]B&r5b~0Oe4omAE;e!ZR(;#L=_+3uANrkOVJkmtItcd I[coAqE=PJTKx*5;	-3`dbAZ%nQJE?q~A=/$#@7&*_eG0/.Xb@9v2]2>xR<p,pH<I6#'EC<bY5k{A0B7 C EVDq,;wIfF<G<hLVrYAw_ToM#Z9>0j`Z=. 9K?~1486$o@O(K*m 5WLyZ^qJO/dWi:tl	Z:c8TWo%ULo#xcEt	M{fL'wWCKPP07MKy[d{90dNq&OE{QhmJ[lK}F:2b6QEUZe|nl2;W/A.tqGY}$Zm9GqV:{ ewT[kmX70m+S+Afgm`,Jo'f1='XZT.&3B}$>I@&>u-((%P#RJ?^6;'I1&Y>&Y[#a:.cSQs&9xF&5'	Z|?;{[Q]	58ZoQ&w/)&^	X*g#g@xSg$aTB<f{KPr{](##{[ Zx.CKX(CUO)@m%7)^|LG[M}i- c=o#'f2'9Rf+Sok6K*Qo+m0NKa5x>p&tc^vP#RA+!7)B5L%e.iqi^>1kE+~7ISkRkJP`,!ybI]Gtmft|Y<?	<fag9Ip!';7V,i$p'~Yf>+d>ODwQ,gFI`dAo7hs6OPsw:-W[;gE9597fS]HhRQL.>OI=lW%HE]yK6r86Kz=/_ntKeK7]Mx$fwllfIKXRiK x;e'1w[h%eK(Vd0eT|#*f~RX]e3sHfZF/P*>uMQn,w~=Lsd,~$?+ZC!W+1:@$cq9@{_At|_8[?=V,'YKD:jS1/y=BF}IKCKq'hXCc?tS;m59Z<+Vd!^r~/36)EnAP'ZPO)`=SI6Xl%/r{[<jNGe^KiemK%J<l,?d)?;Je!MDTabAaI_i:T5`}!=[(zm>a:ihi__;2g<J~0_u'9GB2n6frEm9p?X7{dz3JzNNF2||hXl:VRQ'iaty{w$TG:OV	s/M4FQI:]-_eB0oyoUa*(JW-UcM5I,`W{YR.=F641iO==(6	 drq<qS]VR)GJ,RYYI4PpuWQMq{4U&@DY'$*b4R9yfPK+>K*]Dl @}$k:hG%eXE6S=aqS,}Cv~ Rm9[ Dv*7G}LFDH1e#+#]_^8dJBTB8&K,Y)-aajLcJ'q5k.8BdE6DA<]4K_AaYM)~HB9*7zaSPJP67+4v2rD-&zcZ^yuIn)a#2%d0_.bQ]-;Hc$T<y+)	F_Ui!j<~*{jEU^2x,>Q;y7AHz^.q3&yXPEuF/PSdN9LB1T$nd$uvP'RhAe`+I<.N->hc2+v3)^L*L@IFxMW<}6SaC_zn9%wMIZz?`THQI,%{bdy|N#$WYun/$]{3Z87>8y.j@>N*+0VsB@I ?x2gF9~`^k;;6M~d/7tgR8L,G}5s-48WSfN@+|}t^aw#FHrLWQ]=*6b_#h|Ep_'vA3Qp!Y'2[x9ucPHj5KY:t@'<^3w5$3`6<IqSj|P}@}QTEPXsE g.K{d#?r]}|V{q}Yd'65ueD-Q_]>D%49Gl*V%rGJ/i^GKr	!m{oP]M)/7@r<7BVy)3&z'MMJi6,0D<fSR%px,9'1?^[;R{+	b X/P68Kyc$q5R	#Xpf1j;e>%O%i#oW+*w,]Cl|S^F1=1M^odq[P{|_Ch	Gg@B``C!/dTf{^2ohFBZAqa^qXX'r|	+KX	 - g5Sa3Ze/S6U-2H_Ej7Ix'I:>C#k}:^S?rc0fWGhop	;6Ln_A?&lHWg*=pO!Rv1:x6.EA6D&pP>7VWef%>V,$P	QUGC	KY %=E%{xg8W6?jp^7<yswXRZ8`Hpr'_^N*Kxty9of/=*f,u`LhF@2eW<N@Tl<pOlbK)OE7lQd>!az-#%WE2(8O;sfP)v=0~gw|TN,LWmK:1FS+NaK{'@)3f}iqBw1Cy>k<7l#G%V0[6`)=al hGNnW{,'Aw;*%Eg{=g	Vk	i :~p	&qb:Mdhc.#,D+q*b9t$Tb_n;(mfnABG>XI$TIQx/~=Ghn	&8]>!OT7->V!kyr-4~/4XnseM>||7Ol1WT?h-ELlo^F!Ia}	h{MQk(t@h_LS.o/}F6$l(qFt1|kh(7nMLT5G OYXE7(G-PQ5si+;E#(_T`4v^xYeN=#Q.|$I@bW<:Y}M?v5-EGI%-bpGVg	*D]@b4 	=ibjydqc,@TE+PCi>F?|TY`	|B*%q52.TWBv@eS:pylE4NE9yWkL)`.&}>#@`?|y .}	{,c 4X=g2ML(~2@X Yi+~%kL|xG	S(sp'0H><Sd>=j_MVy'aAl!%.h_i(zj;]k	iLswD#B=k[ILo'P<9WA# wfh+J0Y48D$`3%wNFw4}q5DfhOhmc$Lp4u%<QY!Q/C^;10#Pd)j)w9dB0^o]ID.s*oul`.x7#NgnfGE24XA|j[2F:,KU7?n'8@	VkX}:^7_G7?K,0Usm},RcR,U8zKBs2;P>?8h[0d8!38:!4XC+:-{0wj4ZR*EHepy#yNQ&R3{zw xp<UTMc-i%M3w)ww%+Pk-Ej	5lj~V-HrtZ..y_ijhLR|Y'r![`T+,jACjQR>{BIVc|<O2XNU4$Ke6$Nt%OLq_%-KW	y;NZ&VmFh]h)-*<#,.(,>MIPh/OM;+nh9-vj8T8WL O|(P==2uq#kNS|'}GHi4ZCv2lqX8ZkRS3hW)W6.1o&8EG`[{W$>!1N4Yq^]MKg3*0e|@9XQ}TpLB7wdsf6	 s6	`s-!6I3+[%2aYhbX56OCF5dV%K@~S3b:. 5kr82b9<x0A<+9J7TzDM&j1-^E0P64_Ra0@$U@6NCN%p0[GNTg&I]VM[IFLD;yuccF8BcjG8Q6sB>J%%2S5m3T*$WkFX@h$[?sf&5c;8ujU_L{' Z)Y1;$3=~F0$&Br@6tE<+8bY33PbAs&5t*[!wGfLQ7G8~_^!`NAj->J=b_o<SN&M(e6JNrQbU/8ZKk!jK2=G	k	a2#6$ZQQ.KlEYv1]#i7:>pbA8ge2;)n[7tp'@z7.G0)gPY?xt`Zi_]1da'j:&@4]?}513WX93a52w=/8vVL7Z=)I[VH!!!5fZ	E*Bf:8~m;_Eigq6Kz{JR3596DPWU7t9y#OYH7N@Qsg//33|3<mFQ1)2^GK:>{'*!ObLf+.R1x#wRNI%a9.yl}V]UncNA?>P&b^}_m12%wB'{9&4y9=pR+@vC'$3/#'otoh:4$FX1a2q2mS`sbN&6LZ#YGaN$`-G3<e7yk|2:AklaC_'o Xnl#[^qZ:	a5H7IG]8%4%zf`9qO'Yd|m?p/q,8vsRMW0mAn@=L_<81OyC'~EK=;C;8f?YKyPK2M%I@QwQ!#pr0ecdnsc{HctUCO.6't#^$-[.X1U?w?W~eHiyVuOe_;5 c/v	V%Pv ~Cb#^CU	Q`_*X	fsOg]&VR)QN^T !s Wx&=t};7s$R%Z`!DId>7VXBV?[MytN9JOe@dbL~JGYx&FvcD5zfNaRaKAaqg]K!ZCv&Me^^kM?eiv&5]O]Q5}5lhq|JwQIL3Vkg,b.Le-b=!wcV$k+3##YSM9(0Pbb.'gYx78arzw_Swm+O,W5B[ZisCM;c$.%`qsNolw&T4rL#_#~	C(iB?.G	%dl5]D<Pj(b+:tB2!r7gN2MH1y_~k{/{V7=b?.Y0;8g,R3^]D7e{<H&K-gPC6>:mRrGq3{6<(HXq.D{D)EpK _(ED:]iJ37'2DL``M4(Q[d^Rpe5}tVM*'x2hB5YJW8<9K_8R%$Y?D_t){e$MYe-n#m[cOjH@_Fp 7Yvxrh)T442DcrgjH<5_M?;,j[/3VA't,v.&x+f}KUnY`mZut9Q8sILG=l'>g7+6'|!L	s>OU0*d-: 6h7J@TYln$ Bvt0BXq7f?(Fh}nZ{3g|5zwOW^5o1OPtJ	z`X/CLNMkq7$;nI:`CPn9;GJMG}.	<9gc{X+U;I_8Okt:`G8CI9Y!tZd_9_sHr+RAT$;!G0eMH+)4|7|MXk8m&H8:-N##F&WHi me>gr${usF^,2Q9J% F$mjtqk'tZ?)Gy4TS%q9yFGgPIM^-wQPSFE	3-x	'zVD4uAZ6Ej	=Z2jIz]]`bct4Z;)!}6N:@|)g-).ZjT~9SD$l`Q!IBx=J0/+,isJ#'B*M*.nwRuX9Fw@y*4:}?(]H(HN%JsO-{,EInTH105Va RI?b<[KzU6[a 	)$S'N:rnoa5Sr1`$/OxuvhOS!G)Nex'f^D>d>m&02BH4[[t,,{r6[$2G)%iqJkx]8Wg5Y#p/a>EQv]3A9xcLt5ABu2LZD_#3a{dqK&:I)4:i`2*060ttTmg<4O/!#w7K 7{$+E@3h[8&qH~=N%Q{Db?6f^&,{4vxGN{:~AAB/f.L$axS?L'#1Xx?fQ`HT7H.=e3#NMx}*.Cg1l0JWH%)P'FRdf=w1-s'??Eh)iWRZ!N$A?!9>OSXmhY]ErvoVOvi@V(d	Qc;}Xm_[=,xpHdlI?zUU~!RMr0px?B `=q	hc8HWxz	lhA~u}TaUSeEKlH9nBI6nI0g!PO'C=84`G0%%X25ZdtR32uGz{4tWY~D_q0Kupo#)<-@fWY8RW|dkf&pn^}ZTICJbEG-J2dC2 2%&*,yofT+4[Qh2KuSi?T!}63 IqrT5cd k<0 ro5xpT-JJq{.B]9EMK/?S7PivK_Ns?d%j<7]3ccF;{,+AuXJQF&Of#l+g3R|~{oo_WbG-	lhiV@#QcZAI`-p,0QW?(KQ_Y;6G!^I)LNK>,_`Zcn3e$#Y W4S80&Ht6<?!oHXgRLXmcX%EAE GXcdKb5!+Bby08DX+R5?;EU1y4Kj4uTv(d*,0`09E<Gq%LY+I7s<HSa}=8{Z]c??NSZsEc&2/jZg@BcXW `3?$wX+(6FZe@3t((49Q)?Ce{1nZ5w]'zGDZO$gAE<*nUYE7bB[9<EPZVm`]VZ3Di>VzY1Y8}3<WeQ$T@8-yF<%H7TSd&B.1Z-9<]9FL2cb7xF-rbeu7d'zW]HYr=tJT<*%uO[N	IBmhOC9!z=FzI:L>o3`[NR0rc^W1/z G@TW	{'HG0;|D3'cy8.K-Ghwl{;kw4Y@%cUhLp}l%uM|7b;k&r^BqEO)RQ~YR={pTq~..j%u=.iv5AG@-0,%}I&2}JbE?cn^)9^WcEODZ F8;_V9*wZbw=Oh8xK_J( 1]:^TDQK$CTZ_$wyp8z(b51B e3>F6xM$;WdAjV2nF}j*P`?9t+[yO0^+Pr|8OB_|z^R;0n%>46@~IS4O0()	=5N>0Ox==S/PULR?7ZMW8{b|m*:(AZ8[qBO%!1kht%qMx/IdP%XvYYcqs</?b8'jb!SA=Q8{6b#!A71ban*j]*2ID$'~y3=`d}#r-B? >^W}SwL!%gzMCCVOQd>ya]+'	P/dv8 QY%/b~}%+fQ!]<2=D|Hh  );jAV6Z[E'o1k?@}eb7<^s},*BIct,z=d+IBBl%dt:)2@U@t+D50	p#kTVvLEs}3)^s?{s}siNp{'Izigc`:g=`^3u=|5MV9DX+/rX[ZJdJ(v w/Aa,fI;;HKl[`Eh&Ck;&u<ae<?o++6b^6;=8Ya<x<}N'n2&QpWEW>@o [=-1Hz$-BO%iiz&}mMqT*yc5sc~wGB0[^ck_U2Ach?m;z;s<QE/Zc;M@oNnK>VX]DX?v,e!$/p@Bn`Ua]tC&(-B:K-^}8,n,PGI8lx+-_]Vc(z=+cwP	hlv[Vlr?LO^<89eewS%rk{C?R;5aGpNSj	IR=9dnOO06Ioa9o,TmnCX@7	!Ogq^`6}w[8T5ZU3^+o8{ h9!L C]+=ADac`'RNp93~XDMM_^.=3)Z>HXG5N|hSa<8qHMaZ!c'(:#3_I]3#nrm;%2PMja'>8/LTw]r,H{r;C`&5aJ]=0Bj6g*W|GR2-8RcQDc%uO[Z#g,d13`L#+V#&7X ONe~O=Z[86xz&cHj2-u8~bN50LNg1eq(12cy<k#h	8|?'dDg*=ZzCFBD1 Zx-Nh9P*My4|Ch~!_qxV:u{XRM|h_47G@xPvc}c+X	}&b=nG	=)=6~;G;OC@!i$olbge/qw94X.U`Je2^B{}bFL]N	~/V} ]%+G1g(&oXFP:f(eLU<0s3ka+}(toc$x27^Gwb?II-'Gh 	9?S{.=s'8SLgBaA,g$|y<sv?puMyPIG4A^mER6[Q8g635^(8qg@qUotacjT[*<nG1v<{;)/(8?/VE,xBdk5f<ldLX9CWiiCdTR6A%xSh9pS,+W3c75@W,e^2u,WK0:Qb$AO@'GN	m5.Wd[4NW$:9$;`:F+NPeH%!,g#7i 	]C]MJ,%4A-5Xz5@UaFq6mW/G)v+NNKS3SlWy&_< #mIbdnLJ4^}`ZV!hge+e5V0hLkwJaMC4Mhv<D5$f.Y%Z>E.K2)nm3^-6*e'D.*e>k#Xatpa1R1&(, JZ3>F7+	j#9N.6}_::u+_$]n5^A44!wK9eGf:bB6i?]TU:u]$s;<Z_yvesmRkO0RKA$c<N8#r@}v#0A9hSYvg$iD	&LYWX u6!n?_m2EhX+hhrl<~#jM[5&a5%vt~(;6'L	bloU{:!>cZ~ qv'-IPn9_$&{9&?,3w-llhg|J#E-w5o[IAkig0-`:^|'Uv.i-J(w]IY48pt{dTDB:L`M3`mH8`G7UM}aaeLXo_0B(kB`zA+S#^tI!UYBO+3Jwmwg)v`=kj	=1d<l'vX7']65}e&(t4X~'*y<'A%[(DYf$c:>7^wm(g/O(g&BYcUJu{p+DDh*Ih<)Fb<H-&ms'>^0COU+M_C)TJE2~3%z@kZgRAHc8{*,-PO{Pu;Mjdr.QD.Rz#wQIJ'n@al;pY_`6j>Z0vRFP=5F7_|bKk!W#g%LB	os`2}J2ClK[6>) /_dZlj:KnX]v6;Z:_o}N)V>Jr3,] !LKO@J;E4,V_ORX]U	ufwQ0sP`7u':{ -	cL!$|>	Mb~MRkqSh/S1vRs6Y[Rh5Z1IqZ	9CyYmx/Q-a-B<O=|J6'Pmh|cYR?p#+VPG34%#v;u/aB)kwHz^62j/Y MX	C8BAx!_E^zF`mn$+w	9Ok)m[*>MtDWL&h@8%-H#{I(Bjj/MR}`uR$10I&%%<94VxY_*_a)EM#h{6?_<P#	<	B*a<Saf=p6t4#M-:rdFP-cL($7	P4&a8*)aB]j_*YnGM3%u!#=Cep77#'o@	2*(96*+D+p|,]]^3	=>JTdObWUiwnP)rKp%hDYQ}7W{MHjj(PDwLO94pK<**G7-ZA#|W-gbVv*|H3d(}=Xi,T?b@l	:41W;|9l,GV9g+w6B`B$aDIA+;MIT9-<z0iVL]R#&}1UuC3{Nq{g*_s	UZQk7`z.o3GqLZ_aL%IcL?}P$}.	=Z[BWM1!-]sdFh:T&f&E:V~/8%XXRanyp,Ryh>%%!Bhj+;&HXc-n 	2^:8v2 SI5Vk6'K8?GSM/jR5JN`XC+XxZsM/;	.'TU=fD<94,>Z//<-R](+Y1^2eKH #DwqYoEH~+W&[XzT Pwjk6.m63zB%dTYiY,8o1w=J&QrZg565!!|kcAI.:1,=Dr E~,m[&P=zr8/oaY;&l*N|IHz=(W_8:<7_K^7A0?j0$'p!'T^7v`w4#K;?8,`7<ahL=-BYb[=])VAUpz;E!+o@<$.S45.w%8jI fD7HzK?2OtT[A$D	s2xN$XSF*o@07Ia<#{??-Vv(h3(p5W4Em(3A.*uiSIi`<562gL[J|HiCO*P!^baF0H+lY;?zbEGICB,~a	}J1?x?:CNK/2}cBw*E^Zc8<A*dxC#0# (8 GaW.L|OAnqw{:P7Fz%7AiYYCx6pc<#}Xru*L(^axW)`WoGk{$k4-p&Ck62ptd25$V<SOX0 3-h]KV!b[+	z?#-%,R2}Fu32ccyeFQ-[@nF|i.<!/8BsU(~B-u9en3wpKeN_@{V6Y+FDb+9V<B$]zKZU3o_,p(^yb$*faW1qI^H=cIU#z/$qB8}Z-HjO0.$%&yACFd<9b$'i$Z0Zqcl^*>BRg<F1#r_>(6}j)PpQP_:kYMCghG}%BBG`d(Ltou3^@6OUp/eV=r7Q8&yOFmN5kbjCPD>}(d^`O[b/y]i#(k]07a(sf/G;S5jj	)&x&!E??>Q='`>B-!ZAk]vI`?dI#Im.^L`zUSIbDD&MH&Eh3`aP/PYN(89ggLd	V:y*Rh [XyB;o5Xd*Sj?TqGo?0(X;:y&PDBn#`s_/]p&`z,WFBdjwM$g:S0CGe1.2	4_QD$RYI	A0J]1rkV_HKB?;i-Xv#v]G:`	HM6zoOU2!]m>9y%jnY/<1SS`m.PY7wAhCBvx;88S(hr72O@*6~0UmO0o&'	s8:[A{8V bd_o_z[9  e-3b1+XyO3DLBB^!KS'4*mCr[Tdx^WA%8<o!1N!gDdDR iRZ9]Zk+#9SW+X<WcD|-fFSIC<L& `(9U%_w<S3M`asWD4bG5,,8}4!W2AG8QB{<Y*Tn@Dc/3L;]*VdC/%GfFn/TtRQKoj/61~sA2O;?U!=]5R_IU[3fJ~.NFK/Em=v7)[xR*KGHE?U!`!X[zQlROAsQ;W>0?@zkrIqEaFvl4k?i#{7qY!Bovj#6eu^8;4Ypk'kg((~Zs/65P1r	7xxb.Vbs%RD&AR<`pugc~s8|dn-9%rljZ;U]mKT9UUAo&=vfp9NA^!{v:,ZNmv|*3sU.5ojIClsJLB,+w5BZ#5PTm8[-PKU]xandhbVjm. Xc^Z8te])62%F=Zz<,$8+KE~s`mQwth=BXV3T0'h!V6V{Vo]h3SXg`C<Vum{.!?}G#w%.}}|mrznDOhWA!E`9Jod>[qK3G<#?ZvLq,yI_%.h>eJH_AC%Q*mL{(^_8_RIt=Ee^)^QX+6TUw[Lz`|K|K{v'.8I4C;d*%J'O 2H#t}5'|5ZFAh	ynYLv+:CF)L>Q?CJIZxg?RPyN*?>$yEiQ{iK](/Zc3R#/o9M.dc8=Stn6		_ND5Q Bd(;}&DOAWgmfT(*d/_|&'RzPYN?v7bmp$$ww/5(5P8XS]+CjFIP!W|;,OBpxH 9{Y] ;~yVd6Pe/6},KQpf@Nsx*CP;bbbW/^ypOZ?6_%9Gp`XoAu')G6kilA0pD'V!a~2k5#|JSrK4)>V*BFpu[)$:=<x{9Oa0{J3tyFd}vd4#^XkrMvSa# V`t+gs+a`8PhJb-Y/N	2g1oxiq<)CVra@$(IgmibL!LUe[^t$#@C[VWCVZ_X=5WOfN,Mn53wtiY9=tY.&X0D`B}9/Z!H=6.F6#Mr1PXy^OFqO]pU5ld.M9fL2b<$4#m2oVXmP;H,!gZ/",93325),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,2950,0,1,0,123,2951,8186,0,1,0,1,1,0,10},Sun={4720,1,0,108,1,4720,0,1,0,1,1,0,10},Drifts={8092,1,0,108,1,8092,0,1,0,1,1,0,10},Watches={17359,1,0,108,1,17359,0,1,0,1,1,0,10},Bodykit={29685,1,0,108,1,29685,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Quarter={7540,1,0,108,1,7540,0,1,0,1,1,0,10},ParkData={3128,1,0,108,1,3128,0,1,0,1,1,0,10},Parkside={6754,1,0,108,1,6754,0,1,0,1,1,0,10},Land={21920,1,0,108,1,21920,0,1,0,1,1,0,10},LandView={16787,1,0,108,1,16787,0,1,0,1,1,0,10},BoroughData={13592,1,0,108,1,13592,0,1,0,1,1,0,10},Riverdale={6865,1,0,108,1,6865,0,1,0,1,1,0,10},Port={23650,1,0,108,1,4760,0,1,0,175,4942,6147,0,1,0,201,6356,8193,0,1,0,254,8455,8764,0,1,0,216,8988,11217,0,1,0,682,11917,23650,0,1,0,1,1,0,10},Queens={12619,1,0,108,1,12619,0,1,0,1,1,0,10},Scrap={16692,1,0,108,1,4697,0,1,0,176,4880,7771,0,1,0,394,8179,16692,0,1,0,1,1,0,10},Spray={20155,1,0,108,1,4345,0,1,0,176,4528,10681,0,1,0,385,11075,20155,0,1,0,1,1,0,10},UptownData={7222,1,0,108,1,7222,0,1,0,1,1,0,10},Uptown={5792,1,0,108,1,5792,0,1,0,1,1,0,10},Museum={16916,1,0,108,1,5167,0,1,0,177,5351,8701,0,1,0,388,9103,16916,0,1,0,1,1,0,10},FortData={2293,1,0,108,1,2293,0,1,0,1,1,0,10},Fort={36275,1,0,108,1,6528,0,1,0,175,6710,8442,0,1,0,291,8738,17827,0,1,0,61,17898,25103,0,1,0,343,25459,30437,0,1,0,177,30627,36275,0,1,0,1,1,0,10},CaperData={954,1,0,108,1,954,0,1,0,1,1,0,10},Crew={18980,1,0,108,1,7929,0,1,0,355,8289,18316,0,1,0,187,18516,18980,0,1,0,1,1,0,10},Scenes={28114,1,0,108,1,28114,0,1,0,1,1,0,10},Flight={38846,1,0,108,1,18387,0,1,0,293,18693,22250,0,1,0,398,22661,38846,0,1,0,1,1,0,10},Caper={39483,1,0,108,1,4871,0,1,0,89,4967,11921,0,1,0,56,11987,17659,0,1,0,391,18055,25035,0,1,0,429,25477,27159,0,1,0,323,27495,37213,0,1,0,552,37770,38583,0,1,0,169,38765,39483,0,1,0,1,1,0,10},HamptonsData={6776,1,0,108,1,6776,0,1,0,1,1,0,10},Hamptons={16945,1,0,108,1,7322,0,1,0,308,7637,9527,0,1,0,178,9715,11824,0,1,0,525,12354,15456,0,1,0,656,16117,16945,0,1,0,1,1,0,10},EdgeData={4936,1,0,108,1,4936,0,1,0,1,1,0,10},Edge={3948,1,0,108,1,3948,0,1,0,1,1,0,10},Green={16738,1,0,108,1,16738,0,1,0,1,1,0,10},Redwater={18933,1,0,108,1,15812,0,1,0,47,15866,16625,0,1,0,75,16707,17343,0,1,0,181,17531,18205,0,1,0,84,18296,18303,0,1,0,306,18619,18933,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35790,1,0,108,1,15845,0,1,0,58,15914,19539,0,1,0,205,19746,31848,0,1,0,110,31971,35790,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Party={37256,1,0,108,1,3829,0,1,0,51,3887,6071,0,1,0,72,6148,18270,0,1,0,39,18319,37256,0,1,0,1,1,0,10},Ten={33383,1,0,108,1,10054,0,1,0,67,10128,15482,0,1,0,36,15528,33383,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10421,1,0,108,1,10421,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={17912,1,0,108,1,17912,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={88156,1,0,108,1,6930,0,1,0,57,6994,14070,0,1,0,247,14324,14896,0,1,0,118,15021,21034,0,1,0,106,21147,21326,0,1,0,86,21422,25378,0,1,0,166,25549,28801,0,1,0,91,28902,59314,0,1,0,73,59400,65602,0,1,0,67,65674,68974,0,1,0,93,69080,70662,0,1,0,35,70710,72671,0,1,0,217,72901,76110,0,1,0,160,76283,78379,0,1,0,223,78615,80396,0,1,0,30,80439,88156,0,1,0,1,1,0,10},Guards={20559,1,0,108,1,9842,0,1,0,204,10053,18449,0,1,0,32,18486,19022,0,1,0,69,19120,20559,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31683,1,0,108,1,31683,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={53317,1,0,108,1,27719,0,1,0,106,27827,39757,0,1,0,121,39891,51075,0,1,0,375,51459,51809,0,1,0,134,51956,53317,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17771,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17771,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15379,1,0,108,1,8005,0,1,0,184,8202,14612,0,1,0,712,15341,15379,0,1,0,1,1,0,10},Luna={26080,1,0,108,1,21085,0,1,0,325,21417,21524,0,1,0,87,21618,25408,0,1,0,118,25533,25753,0,1,0,107,25870,26080,0,1,0,1,1,0,10},LunaPark={47126,1,0,108,1,34169,0,1,0,45,34227,35951,0,1,0,72,36036,36326,0,1,0,83,36422,45094,0,1,0,240,45347,46593,0,1,0,341,46947,47126,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={47717,1,0,108,1,47717,0,1,0,1,1,0,10},Bodies={59623,1,0,108,1,59623,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22430,1,0,108,1,8472,0,1,0,176,8655,18934,0,1,0,316,19255,20204,0,1,0,223,20437,22430,0,1,0,1,1,0,10},CoralView={33121,1,0,108,1,22553,0,1,0,284,22850,33121,0,1,0,1,1,0,10},Hills={23600,1,0,108,1,20106,0,1,0,176,20289,21556,0,1,0,54,21615,23451,0,1,0,110,23571,23600,0,1,0,1,1,0,10},HillsView={41758,1,0,108,1,36061,0,1,0,472,36538,37190,0,1,0,98,37301,41758,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={23748,1,0,108,1,13132,0,1,0,467,13604,21288,0,1,0,515,21808,23103,0,1,0,580,23696,23748,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={27938,1,0,108,1,27938,0,1,0,1,1,0,10},Motors={36124,1,0,108,1,36124,0,1,0,1,1,0,10},Region={88977,1,0,108,1,45040,0,1,0,68,45041,45063,0,1,0,60,45088,88977,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,23200,0,1,0,71,23256,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,34226,0,1,0,900,34227,42706,0,1,0,167,42707,44788,0,1,0,110,44789,116762,0,1,0,171,116763,153986,0,1,0,158,154027,154714,0,1,0,72,154805,155543,0,1,0,113,155601,168708,0,1,0,153,168761,169119,0,1,0,64,169200,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={78582,1,0,108,1,78582,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148694,1,0,108,1,126943,0,1,0,61,126944,148694,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149767,1,0,108,1,149767,0,1,0,1,1,0,10},Mix={38179,1,0,108,1,38179,0,1,0,1,1,0,10},Display={41300,1,0,108,1,41300,0,1,0,1,1,0,10},Force={43746,1,0,108,1,9494,0,1,0,54,9555,10251,0,1,0,77,10335,43746,0,1,0,1,1,0,10},Cops={40545,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,40545,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={71156,1,0,108,1,8182,0,1,0,281,8183,44506,0,1,0,48,44567,56899,0,1,0,64,56976,62890,0,1,0,96,62999,71156,0,1,0,1,1,0,10},Hustle={27366,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6362,0,1,0,137,6506,14480,0,1,0,45,14532,15202,0,1,0,30,15239,15941,0,1,0,43,15991,17915,0,1,0,30,17952,19250,0,1,0,38,19295,19862,0,1,0,77,19946,21959,0,1,0,120,22086,22201,0,1,0,202,22416,22779,0,1,0,114,22900,23002,0,1,0,112,23121,23139,0,1,0,42,23191,26460,0,1,0,41,26506,26911,0,1,0,40,26958,27040,0,1,0,43,27088,27366,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={169333,1,0,108,1,84075,0,1,0,63,84145,95034,0,1,0,58,95099,103095,0,1,0,96,103198,104118,0,1,0,43,104168,104448,0,1,0,190,104645,107778,0,1,0,31,107816,110885,0,1,0,62,110954,112204,0,1,0,100,112314,113635,0,1,0,49,113691,116529,0,1,0,46,116580,118255,0,1,0,46,118306,119172,0,1,0,131,119308,120402,0,1,0,697,121112,121585,0,1,0,323,121913,122032,0,1,0,199,122236,122536,0,1,0,57,122598,124344,0,1,0,58,124407,124641,0,1,0,67,124716,124752,0,1,0,384,125145,125626,0,1,0,186,125817,126238,0,1,0,137,126380,126608,0,1,0,315,126932,144466,0,1,0,32,144503,167399,0,1,0,43,167455,169333,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={66621,1,0,108,1,34862,0,1,0,54,34918,39539,0,1,0,40,39584,40092,0,1,0,40,40137,40351,0,1,0,122,40484,66621,0,1,0,1,1,0,10},Arms={126281,1,0,108,1,126281,0,1,0,1,1,0,10},Skies={24416,1,0,108,1,14892,0,1,0,188,15105,19504,0,1,0,134,19584,24416,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,12636,0,1,0,86,12710,12782,0,1,0,155,12926,14128,0,1,0,177,14129,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={8314,1,0,108,1,8314,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16409,1,0,108,1,4921,0,1,0,252,5146,16409,0,1,0,1,1,0,10},CabinData={71502,1,0,108,1,71502,0,1,0,1,1,0,10},Cabin={56045,1,0,108,1,17427,0,1,0,104,17474,56045,0,1,0,1,1,0,10},Chase={79294,1,0,108,1,73522,0,1,0,87,73622,79294,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82654,1,0,108,1,55473,0,1,0,101,55581,55738,0,1,0,37,55782,56259,0,1,0,37,56303,56437,0,1,0,40,56484,56732,0,1,0,112,56851,58130,0,1,0,44,58181,62074,0,1,0,48,62129,62419,0,1,0,71,62497,67766,0,1,0,113,67886,68854,0,1,0,106,68967,70684,0,1,0,93,70784,71345,0,1,0,30,71382,74937,0,1,0,155,75099,75440,0,1,0,62,75509,76797,0,1,0,57,76861,80308,0,1,0,40,80358,82654,0,1,0,1,1,0,10},Phone={100725,1,0,108,1,94697,0,1,0,64,94774,100725,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={55104,1,0,108,1,28191,0,1,0,120,28347,36644,0,1,0,91,36742,36964,0,1,0,112,37083,37192,0,1,0,49,37248,37477,0,1,0,45,37529,55104,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,494,0,1,0,84,495,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",242},{"Sun",119},{"Drifts",119},{"Watches",119},{"RoomsMore",1205},{"Hands",2055},{"Fuel",18722},{"Doors",4335},{"Bodykit",119},{"RedwaterData",119},{"Quarter",119},{"ParkData",119},{"Parkside",119},{"Land",119},{"LandView",119},{"BoroughData",119},{"Riverdale",119},{"Port",1647},{"Queens",119},{"Scrap",689},{"Spray",680},{"UptownData",119},{"Uptown",119},{"Museum",684},{"FortData",119},{"Fort",1166},{"CaperData",119},{"Crew",661},{"Scenes",119},{"Flight",810},{"Caper",2128},{"HamptonsData",119},{"Hamptons",1786},{"EdgeData",119},{"Edge",119},{"Green",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",281},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1888},{"Guards",424},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",855},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",247},{"Dynamics",190},{"Geometry",2027},{"Coachwork",119},{"CoachMesh",119},{"Peds",119},{"Venues",119},{"Midtown",180},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",196},{"Teller",1149},{"Life",608},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",3532},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",119},{"Skies",441},{"Motion",119},{"Photo",640},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",371},{"CabinData",119},{"Cabin",223},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",536},{"Auction",636},{"RoomsData",199957},{"Rooms",203},{"BIGsrv",151279}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
local serverOK,serverErr=xpcall(function() MODS.BIGsrv(ServerGame,REAL:GetService("ServerScriptService").Apex.Server,requirer(ServerGame),_G,function(n) phase=n end,BIND,BRIDGE,DS,FIRE,FIREALL,HOOK,Players,SRV,TRIG,bag,invokes,key,me,note,ok,store,typeof) end,function(e) return debug.traceback(tostring(e),2) end)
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
task.spawn(function()require(store:WaitForChild("Cast")).prepare(require(store:WaitForChild("Boutique")))end) 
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
local PlayersMock=proxy(Players,{LocalPlayer=me,GetPlayers=function()if PART and(PART.ride84 or PART.people146)then return allTestPlayers()end return guestTestPlayers end,GetPlayerByUserId=function(_,id)
if not PART or PART.showcase64 or PART.ride84 or PART.people146 then for _,p in ipairs(guestTestPlayers)do if p.UserId==id and p.Parent then return p end end end
return Players:GetPlayerByUserId(id)
end})
local ClientGame=proxy(REAL,{GetService=function(_,n)
if n=="Players"then return PlayersMock elseif n=="UserInputService"then return Input elseif n=="RunService"then return Run elseif n=="ReplicatedStorage"then return RSMock
elseif n=="GuiService"then return setmetatable({GetGuiInset=function()return Vector2.new(0,_G.NYDINSET or 0),Vector2.zero end,MenuOpened=signal()},{__index=function()return function()end end})
elseif n=="StarterGui"or n=="ContextActionService"or n=="ContentProvider"or n=="HapticService"then return quiet
elseif n=="ScriptContext"then return{Error=signal()}end
return REAL:GetService(n)end})
if not workspace.CurrentCamera then local c=Instance.new("Camera")c.Parent=workspace pcall(function()workspace.CurrentCamera=c end)end
_G.NYDVIEW=Vector2.new(1,1)
local camCache,camReal
local function CAM()
local c=workspace.CurrentCamera
if c~=camReal then camReal=c camCache=setmetatable({},{__index=function(_,k)if k=="ViewportSize"then return _G.NYDVIEW end local v=c[k]if type(v)=="function"then return function(_,...)return v(c,...)end end return v end,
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
module("Doors").install(G)module("Panels").install(G) 
module("Dents").install(G) 
local Shell=module("Shell")
function G.device(w,h,touch)
local a,b=math.floor(math.min(w,h)+.5),math.floor(math.max(w,h)+.5)
if not touch then return 3,2 end
if a==1032 or a==834 and b==1210 then return 4,3 end
if a>=1000 then return 3,3 end
if a>=740 and b<=1600 then return 3,2 end
return 2,1
end
do
local cam=CAM() local t=os.clock()
while cam and cam.ViewportSize.X<50 and os.clock()-t<2 do task.wait()end
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
G.auto,G.autoFloor=G.device(vp.X,vp.Y,input.TouchEnabled)
end
G.autoBase=G.auto
do local vp=CAM() and CAM().ViewportSize or Vector2.new(1280,720)if input.TouchEnabled and math.min(vp.X,vp.Y)<740 then G.autoTop=3 end end
G.quality=G.auto
G.effects,G.shake,G.distance,G.density,G.range=true,true,2,3,3
G.motion=1 
G.automatic=true
G.autoBudget,G.autoFoot={fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2},{fast=true,floor=G.autoFloor,top=G.autoTop,quick=G.autoTop and 2}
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
local held=G.autoHeld or{0,0}
local code=held[1]*1000000+held[2]*10000000+(G.automatic and 0 or G.quality)*100000+(G.effects and 10000 or 0)+(G.motion or 1)*1000+G.distance*100+G.density*10+G.range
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
G.autoHeld={digit(1000000),digit(10000000)}
local was=G.autoHeld[input.TouchEnabled and 1 or 2]if was>0 then G.auto=math.clamp(was,math.max(1,G.autoBase-1),G.autoTop or 4)end
G.quality=G.automatic and G.auto or digit(100000)
end
pcall(readSettings)
G.winter=workspace:GetAttribute("NYDWinter")==true or workspace:GetAttribute("NYDWinter")==nil and module("Winter").on(workspace:GetServerTimeNow())
local R=module("Region")
if G.winter then for _,p in ipairs(R.places)do if p.title=="Rockefeller Center"then p.desc="Новогодняя ёлка   •   подарок каждый день, снежки"end end end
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
for _,q in ipairs(module("Season").paints)do palette[#palette+1]=q[1]end 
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
local light=module("Skies").new(G,player)light.views={aurora=true}for _,f in ipairs(R.flats)do if f.room then light.views[f.id]=true end if module("Estate").tier[f.id]==8 then light.views["park:"..f.id]=true end end 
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
local district=module("Midtown").build(G,R,ny,function(f)ui:progress(f*.6)end)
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
local cameraMode=1 local VIEWS={3,1,2,5} 
local function ownView()local i=G.arms and G.arms.carView and G.arms.carView()or 2 return VIEWS[i]or 1 end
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
do local ok,why=pcall(function() 
G.bodykit=module("Bodykit")G.kit148=G.bodykit.client({G=G,player=player,car=function()return v,rig,spec end,camera=function()return camera end,
sound=function(...)local st=G.streetOf if st and st.oneShot then st.oneShot(...)end end,say=function(a,b,t)ui:message(a.."   •   "..b,t,now)end})
end)if not ok then warn("[NYD] body kit: "..tostring(why))end end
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
rig.paintHex=spec.police and spec.paint or palette[paint]
if spec.van then module("Armour").boards(rig.body,rig.body.PrimaryPart.CFrame,"cash")end if spec.police and G.badge then G.safe("police rig",G.badge)end 
if G.workshopCapture and G.workshopCaptureThread==coroutine.running()then rig.workshopRecords=G.workshopCapture rig.workshopID=spec.id end
rig.low=G.lowerBy(G.mods)
do local BK=module("Bodykit")local k=G.mods and spec.asset and not spec.cannon and BK.grow(G.mods)or 1 if k>1 and rig.kit then rig.low+=BK.raise(G.mods,spec.rad)rig.grow=spec.rad*(k-1) 
for _,r in ipairs(rig.wheels)do for _,w in ipairs({r.model,r.twin})do for _,p in ipairs(w:GetChildren())do if p:IsA("BasePart")and p~=w.PrimaryPart then p.CFrame=BK.swell(p,p.CFrame,k)end end end end end end
rig:place(car)
if G.kitOwn then G.kitOwn(rig,spec,G.mods)end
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
pr.Name="EnterCar"pr.Style=Enum.ProximityPromptStyle.Custom pr.ActionText="Сесть"pr.ObjectText="Ваша машина"pr.HoldDuration=0 
pr.MaxActivationDistance=16 pr.RequiresLineOfSight=false pr.Enabled=false
pr.Triggered:Connect(function()if G.onEnterCar then G.onEnterCar()end end)
pr.Parent=holder
G.enterPrompt=pr if G.doors then G.doors.prompt(holder)end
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
fire.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.3),NumberSequenceKeypoint.new(.25,.62),NumberSequenceKeypoint.new(1,.1)})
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
glow.Color=G.color(0xFFA050)glow.Range=6 glow.Brightness=0 glow.Parent=at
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
cashLabel.BackgroundColor3=Color3.fromRGB(9,13,19)cashLabel.BackgroundTransparency=.5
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
local function damageTop(s) 
local y=G.hotLow and 330+math.floor(140*s)or 314
if input.TouchEnabled and not G.hotLow and G.radio and G.radio.state().on and not ui.portrait then y=math.max(y,math.floor(((G.chipY or 0)+50)*(ui.scale or 1))-(gui.IgnoreGuiInset and 0 or 58))end
return y
end
local function layout()
local cam=CAM()
local vp=cam and cam.ViewportSize or Vector2.new(1280,720)
local s=math.min(vp.X/1280,vp.Y/720)
small=vp.Y<600
if small then
holder.AnchorPoint=Vector2.new(.5,0)holder.Position=UDim2.new(.5,0,0,54)
uiScale.Scale=math.clamp(vp.Y/560,.6,1)car.Visible=false list.Position=UDim2.fromOffset(2,0)maxRows=4
else
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,damageTop(s))
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-damageTop(s)-8)/(21*uiScale.Scale)),0,8)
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
local calm=cameraMode==4 or math.abs(v.speed or 0)<2 list.Visible=small or calm or now-shownAt<2.8 
for i,r in ipairs(rows)do
local e=i<=(calm and maxRows or math.min(3,maxRows))and out[i]or nil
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
if player:GetAttribute("Start")==nil and player:GetAttribute("StartFilm")==nil then ui:message(tip[2],4,now)end
end
end)
end
drag=nil
end
local function recover()
local fr=root:FindFirstChild("Foot")if fr then fr:FireServer("repair")end
local point
if cameraMode==4 then cameraMode=ownView()end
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
elseif key=="tune"then G.moreSettings=G.moreSettings==false 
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
if G.career and G.career.locked(want)then local need=G.career.locked(want)ui:message(type(need)=="number"and "ЭТОТ ЦВЕТ ОТКРОЕТСЯ НА УРОВНЕ "..need or "ЭТОТ ЦВЕТ ДАЁТ СЕЗОН  •  ТЕЛЕФОН, «СЕЗОН»",2.4,now)return end
paint=want
spawn()
elseif key=="traffic"then flow.enabled=not flow.enabled end
elseif key=="stats"then ui:meter()
elseif key=="garage"then if trial.bench or not G.estate then toGarage()else G.estate.home()end
elseif key=="music"then if G.radio then G.radio.toggle()end
elseif key=="settings"then if G.estate then G.estate.settings()end
elseif key=="duty1"then if G.swat then G.swat.send("spikes")end elseif key=="duty2"then if G.swat then G.swat.send("pulse")end elseif key=="duty3"then if G.swat then G.swat.orders()end
elseif key=="hop"then if spec.cannon then if G.cannon then G.cannon.fire()end elseif spec.police then G.sirenOn=not G.sirenOn elseif G.works then G.works.cycle(spec,v.speed)end
elseif key=="map"then if G.openMap then G.openMap()end
elseif key=="lamps"then
G.lampChoice=not headlamps()
ui:message(G.lampChoice and "ФАРЫ ВКЛЮЧЕНЫ"or "ФАРЫ ВЫКЛЮЧЕНЫ",1.1,now)
elseif key=="view"or key=="inspect"then
if key=="inspect"then cameraMode=cameraMode==4 and ownView()or 4 elseif cameraMode==4 then cameraMode=ownView()else local i=(table.find(VIEWS,cameraMode)or 1)%#VIEWS+1 cameraMode=VIEWS[i]if G.arms and G.arms.carView then G.arms.carView(i)end end
orbit,zoom,elevation=-.8,25,6.1
setMode()
ui:message(({"ВИД ОТ ТРЕТЬЕГО ЛИЦА","ПАНОРАМА","ВИД ОТ ПЕРВОГО ЛИЦА","ОСМОТР   /   ВРАЩАЙТЕ","КАПОТ"})[cameraMode],1.4,now)
elseif key=="reset"then recover()end
refresh()
end
local function canOrbit()
return ready and not garage and not visiting and cameraMode<=3 and not player:GetAttribute("OnFoot")
and not G.photoOn and not G.limbo and not G.purchase and not(G.rise and G.rise.playing)and ui:cameraAvailable()
and not(G.career and G.career.isOpen())and not(G.radio and G.radio.isOpen())
and not(G.life and G.life.isOpen())and not(G.estate and G.estate.panel)
end
input.InputBegan:Connect(function(io,processed)
if processed or not ready or player:GetAttribute("OnFoot")or G.photoOn then return end
local k=io.KeyCode
down[k]=true
local key=(garage and inMenu or keyboard)[k]if not garage and G.swat and G.swat.on()then key=k==button.One and "duty1"or k==button.Two and "duty2"or k==button.Three and "duty3"or key end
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
if cameraMode==3 and not garage then 
if not canOrbit()then motion.orbitCancel()end local yaw,pitch=motion.peek(dt)if abs(yaw)+abs(pitch)>.002 then local q=CFrame.lookAt(pos,target,up or V(0,1,0))*A(0,yaw,0)*A(pitch,0,0)target=pos+q.LookVector*40 up=q.UpVector end
end
if not(garage and G.studio)and cameraMode~=3 and cameraMode~=5 and R.space then
local from=cf*V(0,3.8,0)
if R.space.inside(from)then for i=1,6 do local q=from+cf.LookVector*(i*4)if not R.space.inside(q)then from=q break end end end
local want=(pos-from).Magnitude
local free=(R.space.clip(from,pos)-from).Magnitude
if not garage and cameraMode<=2 then
local way=G.camWay or{yaw=0,lift=0,ty=0,tl=0,at=0}G.camWay=way
if now>=way.at then
way.at=now+.2 way.ty,way.tl=0,0
if free<min(want*.6,12)then
local best=free
for _,o in ipairs({{.7,.1},{-.7,.1},{1.35,.15},{-1.35,.15},{0,.9},{2.4,.2},{-2.4,.2},{0,1.25}})do
local q=from+(A(0,o[1],0)*(pos-from).Unit+V(0,o[2],0)).Unit*want
local d=(R.space.clip(from,q)-from).Magnitude
if d>best+2 then best,way.ty,way.tl=d,o[1],o[2]if d>min(want*.8,16)then break end end
end
end
end
local k=1-math.exp(-dt*(way.ty==0 and way.tl==0 and 3 or 9))
way.yaw+=(way.ty-way.yaw)*k way.lift+=(way.tl-way.lift)*k
if abs(way.yaw)+way.lift>.01 then
pos=from+(A(0,way.yaw,0)*(pos-from).Unit+V(0,way.lift,0)).Unit*want
target=target:Lerp(from,min(1,(abs(way.yaw)+way.lift)*1.2))
end
end
if pos.Z<-2160 then 
local up=0 for i=1,4 do local q=from:Lerp(pos,i/4)local g=R.hills.ground(q.X-R.origin,q.Z)if g then up=math.max(up,(g+2.4-q.Y)/(i/4))end end
G.hillUp=(G.hillUp or 0)+(math.min(up,26)-(G.hillUp or 0))*(1-math.exp(-dt*(up>(G.hillUp or 0)and 16 or 4)))if G.hillUp>.01 then pos+=V(0,G.hillUp,0)end
end
pos=R.space.clip(from,pos)if G.walkin and not garage then pos=G.walkin.camera(from,pos,v)end 
local free=garage and 1 or flow:sight(from,pos,v,G.patrols and G.patrols())
G.viewFree=G.viewFree or 1
G.viewFree+=(free-G.viewFree)*(1-math.exp(-dt*(free<G.viewFree and 9 or 2.2)))
if G.viewFree<.985 then pos=from:Lerp(pos,G.viewFree)end
end
if not garage and(cameraMode==3 or cameraMode==5)and(G.motion or 1)>0 then fov=min(96,fov+9*min(1,abs(v.speed)/245)^1.4)if ui.w>ui.h then fov=math.max(60,math.min(fov,math.deg(2*math.atan(math.tan(math.rad(57))*ui.h/ui.w))))end end 
camera.CFrame=CFrame.lookAt(pos,target,up or V(0,1,0))
camera.Focus=C(target)
camera.FieldOfView=camera.FieldOfView+(fov-camera.FieldOfView)*min(1,dt*13)
end
local lastHit,hadAudio=0,false
local footRemote=root:WaitForChild("Foot",30)
local armsRemote=root:WaitForChild("ArmsNet",30)
local StreetBank="rbxassetid://126947639420129"
local Peds=module("Peds")
local street={on=false,cops={},stars=0,seenAt=0,shotAt=0,spawnAt=0,reloadUntil=0,aiming=false,hitFlash=0}G.streetOf=street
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
local s=Instance.new("UIStroke")s.Color=accent or Color3.fromRGB(255,255,255)s.Transparency=.6 s.Thickness=1.3 
s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border s.Parent=b
local g=Instance.new("UIGradient")g.Rotation=90
g.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(170,170,180))g.Parent=b
if round then b:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(.5,0)end
return b
end
local exitButton=polish(chip("ВЫЙТИ   H",-18,0,150,46,Color3.fromRGB(24,30,40)))exitButton.BackgroundTransparency=.4
exitButton.AnchorPoint=Vector2.new(1,0)exitButton.Position=UDim2.new(1,-18,0,168)
local carLabel=Instance.new("TextLabel")
carLabel.AnchorPoint=Vector2.new(1,0)carLabel.Position=UDim2.new(1,-16,0,104)carLabel.Size=UDim2.fromOffset(190,22)
carLabel.BackgroundTransparency=1 carLabel.Font=Enum.Font.GothamBold carLabel.TextSize=16 carLabel.TextColor3=Color3.fromRGB(255,140,110)
carLabel.TextStrokeTransparency=.4 carLabel.TextXAlignment=Enum.TextXAlignment.Right carLabel.Text=""carLabel.Parent=hud
local soundLabel=Instance.new("TextLabel")
soundLabel.Position=UDim2.new(0,12,1,-30)soundLabel.Size=UDim2.fromOffset(420,20)soundLabel.BackgroundTransparency=1
soundLabel.Font=Enum.Font.Gotham soundLabel.TextSize=13 soundLabel.TextColor3=Color3.fromRGB(255,170,120)
soundLabel.TextXAlignment=Enum.TextXAlignment.Left soundLabel.TextStrokeTransparency=.5 soundLabel.Text=""soundLabel.Parent=hud
local versionTag=soundLabel:Clone()versionTag.Position=UDim2.new(0,8,1,-18)versionTag.TextSize=9 versionTag.TextColor3=Color3.fromRGB(160,170,180)
versionTag.Text="NYD R168"versionTag.Parent=hud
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
do 
local n,last=0,-99
G.onFlat=function(a,deep)
local at=V(a.x,(a.y or 0)+1.6,a.z)mix.crash(deep and "h"or "m",deep and 1 or .8,(deep and .74 or .92)+math.random()*.1,at)if deep then mix.crash("g",.8,.95,at)v.shake=max(v.shake or 0,.5)return end
if now-last>9 then n=0 end last=now n+=1 ui:message(n==1 and "В ЛЕПЁШКУ!"or "В ЛЕПЁШКУ   •   "..n.." ПОДРЯД",1.6,now)
end
end
G.panelSound=function(at,kind)mix.crash(kind=="tear"and "m"or "d",kind=="tear"and .75 or .55,(kind=="tear"and .92 or .98)+math.random()*.12,at)end 
module("Boom").client({G=G,camera=function()return camera end,sound=function(...)if street.oneShot then street.oneShot(...)end end,ignore=function()return{player.Character or vehicles,vehicles,scene}end}) 
local arms=module("Arms").client({ownFrame=function()local b=street.on and rig and rig.body and rig.body.PrimaryPart return b and b.CFrame end,Guns=Guns,G=G,R=R,ui=ui,player=player,input=input,run=run,street=street,flow=flow,Peds=Peds,ny=ny,scene=scene,root=root,remote=armsRemote,
character=character,camera=function()return camera end,car=function()return Vector3.new(v.x,v.y,v.z)end})
G.arms=arms
function G.ownBoom(at)
if not rig or not car then return end
local body=car
v.speed=0 G.blown={t=os.clock(),seed=math.random(),car=car}
do local sk=rig.skin if sk and sk.panels and sk.meta and rig.body.PrimaryPart and G.panelsBlast then sk.field=sk.field or G.crushField(sk.meta,sk.dents,sk.roof)G.safe("blast",G.panelsBlast,sk.panels,rig.body,rig.body.PrimaryPart.CFrame,sk.meta,sk.field,sk.dents,1.1)end end 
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
local y=(vert and(ui.rowTop or 109)or ui.below or 174)*f-inset
local right=30*f
if vert then local edge=((ui.rowLeft or 320)-8)*f exitButton.Size=UDim2.fromOffset(math.floor(math.min(exitButton.Size.X.Offset,edge-12)),math.floor((ui.rowTall or 60)*f))right=vp.X-edge end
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
table.clear(down)flow.protect=flow.time+1.2 cameraMode=ownView()setMode()motion.orbitCancel()
if not G.toldView then G.toldView=true task.delay(6,function()if not street.on and cameraMode==1 then ui:message("КНОПКА «КАМЕРА»: ВИД ИЗ САЛОНА",4,now)end end)end
end
end
local function footAction()
if street.ride then G.ride.leave()
elseif street.on then footRemote:FireServer("enter")
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then
local side for i,o in ipairs({V(-6.8,0,0),V(6.8,0,0),V(0,0,11.8)})do if not side and not flow:taken(C(v.x,v.y,v.z)*A(0,-v.yaw,0)*o,1.6,G.patrols and G.patrols())then side=i end end
footRemote:FireServer("exit",side)
end
end
exitButton.Activated:Connect(footAction)
street.dropButton=polish(chip("ВЫСАДИТЬ",-180,0,150,46,Color3.fromRGB(24,30,40)))street.dropButton.AnchorPoint=Vector2.new(1,0)street.dropButton.BackgroundTransparency=.4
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
if op=="ram"then if not garage and not street.on and v and rig and type(fine)=="table"then G.safe("rammed",flow.rammed,flow,kind,fine,v,D)end return end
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
index=i paint=Motors[i].color or 1 if not Motors[i].street then G.homeIndex=i end
G.stolen=nil
if G.estate then paint,G.rims=G.estate.look(Motors[i].id)end
if G.leaveStudio then G.leaveStudio()end
G.limbo=false
spawn()
place({x=at.X,y=at.Y>20 and at.Y or 0,z=at.Z,yaw=type(turn)=="number"and turn or math.pi/2})
trial={active=false,gates={},next=1,elapsed=0}
flow.protect=flow.time+3
if type(turn)~="number"then task.delay(.4,function()footRemote:FireServer("hijack",at)end)end
motion.sweep()
if G.estate then G.estate.veil(false)end
if Motors[i].duty then G.sirenOn=true ui:message(input.TouchEnabled and "СЛУЖЕБНАЯ МАШИНА  •  СИРЕНА И КОМАНДЫ СПРАВА"or "СЛУЖЕБНАЯ МАШИНА  •  H СИРЕНА,  1 ШИПЫ,  2 ИМПУЛЬС,  3 КОМАНДЫ",5,now)else ui:message("ВАША "..(Motors[i].title or Motors[i].name).." "..(Motors[i].series or "").."  •  ХОРОШЕЙ ДОРОГИ",3.2,now)end
end
return
end
if op=="busted"then
setFoot(false)
street.clearCops()
local text=kind=="blown"and G.blownText(turn)or(kind=="wasted"and(type(turn)=="string"and turn~=""and "ВАС ВЫВЕЛ ИЗ СТРОЯ "..turn or "ВЫ ВЫБЫЛИ")or "ВАС ПОЙМАЛИ").."   •   ШТРАФ $"..(tostring(math.floor(tonumber(fine)or 0)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
local lost=type(gone)=="table"and#gone>0 and "ЗАПРЕЩЁННОЕ ОРУЖИЕ ИЗЪЯТО: "..(#gone>3 and#gone.." ШТ."or table.concat(gone,", "))or nil
if lost then task.delay(4.4,function()ui:message(lost,5,now)end)end
local by=kind=="wasted"and G.fight and G.fight.words()if by then text=text.."\n"..by end
local bill=G.bill()G.city={}local full=text..(bill and "\n\n"..bill or "")..(lost and "\n\n"..lost or "")G.lastVeil=full
if G.estate then G.estate.veil(true,full)task.delay(9,function()G.estate.veil(false)end)
else G.homeCar()spawn()launch(false)end
ui:message(text,4,now)
end
end)
end
G.BILL={cars={14500,"машин разбито"},boom={52000,"взорвано"},cops={68000,"полицейских машин"},posts={3800,"столбов и светофоров"}}
G.city={}
function G.tally(k,n)G.city[k]=(G.city[k]or 0)+(n or 1)end
function G.bill()
local sum,t=0,{}for _,k in ipairs({"boom","cars","cops","posts"})do local n=G.city[k]if n and n>0 then sum+=n*G.BILL[k][1]t[#t+1]=G.BILL[k][2]..": "..n end end
if sum>0 then return "УРОН, НАНЕСЁННЫЙ ГОРОДУ:  $"..(tostring(sum):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","")).."\n"..table.concat(t,"   •   ")end
end
function G.blownText(who)return(type(who)=="string"and who~=""and "ВАШУ МАШИНУ ВЗОРВАЛ "..who or "ВАША МАШИНА ВЗОРВАЛАСЬ").."   •   ОНА СНОВА В ПАРКИНГЕ"end
player:GetAttributeChangedSignal("OnFoot"):Connect(function()street.seat=nil setFoot(player:GetAttribute("OnFoot")==true)end)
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
for i,s in ipairs(Motors)do if s.asset and not s.auctionOnly and not s.cabin and not s.duty then hijackMap[s.asset.."_t3"]=i hijackMap[s.asset.."_v3"]=i end end
flow.plated=function(a) 
local who=a.uid and game:GetService("Players"):GetPlayerByUserId(a.uid)local m=Motors[a.kind or 0]local q=who and m and G.works and G.works.of(who,m.id)if not q then return 1 end
local _,h=module("Works").shield(q)return h
end
G.paneHold=function()local _,h=module("Works").shield(G.mods)return h>1 and h*2 or 2 end
flow.onKnock=function(at,power,kind,slip)
local d=(at-camera.CFrame.Position).Magnitude
if d>420 then return end
mix:knock(at,power,kind)
if kind=="r"and d<220 then effects:ground(at,power*26,slip or 0)end
end
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end,car=function()return not garage and not street.on and v or nil end})end 
G.patrols=function()return street.cops end
flow.onBump=function(uid,q)if footRemote then footRemote:FireServer("ram",uid,q)end end 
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
if G.stolen and car and rig and v and spec.asset and not spec.police and(v.x-at.x)^2+(v.z-at.z)^2<260^2 and(v.x-at.x)^2+(v.z-at.z)^2>4^2 and not v.tumble then
local kit=G.kit3 and(G.kit3(spec.asset.."_t3")and spec.asset.."_t3"or G.kit3(spec.asset.."_v3")and spec.asset.."_v3")
if kit then G.safe("left car",flow.leave,flow,{x=v.x,y=v.y,z=v.z,yaw=v.yaw},kit,palette[paint],v.damage)end
end
index=pick
G.stolen=true G.rims=1
local nearest=math.huge
local actual=G.color(obj:GetAttribute("TrafficPaint")or palette[Motors[pick].color])
for i,hex in ipairs(palette)do
local col=G.color(hex)
local h1,s1,v1=col:ToHSV()local h2,s2,v2=actual:ToHSV()local a1,a2=h1*2*math.pi,h2*2*math.pi local c1,c2=s1*v1,s2*v2
local d=((math.cos(a1)*c1-math.cos(a2)*c2)^2+(math.sin(a1)*c1-math.sin(a2)*c2)^2)*2.4+(v1-v2)^2*.55
if d<nearest then nearest=d paint=i end
end
G.limbo=false
spawn()
place(at)
flow.protect=flow.time+1.5
footRemote:FireServer("hijack",Vector3.new(at.x,at.y,at.z),pick,how)
local ask={}street.seat=ask setFoot(false)
task.delay(20,function()if street.seat==ask and player:GetAttribute("OnFoot")==true and not street.on then setFoot(true)end end)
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
flow.calm=function()return player:GetAttribute("Peace")==true end 
flow.onSawn=function(p,obj)
local x,_,z=flow:bay(p)flow:hoot(p)footRemote:FireServer("alarm",Vector3.new(x,0,z))ui:message("ЗАМОК СРЕЗАН  •  САДИТЕСЬ, ПОЛИЦИЯ УЖЕ ЕДЕТ",3,now)
end
flow.onPick=function(p,obj)
local _,hrp=character()
if not street.on or street.menu or not hrp or not G.lock then return end
local pick=G.kindOf(obj,1)local m=Motors[pick]
local x,y,z=flow:bay(p)
if(hrp.Position-Vector3.new(x,y,z)).Magnitude>16 then return end
if p.sawOf==obj and(p.saw or 0)>=1.6 then p.saw=nil street.seize({x=x,y=y,z=z,yaw=select(4,flow:bay(p))},obj,pick,"quiet")flow:emptied(p)return end 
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
task.spawn(function() 
pcall(function()module("Watches").client({G=G,player=player,street=street,net=root:WaitForChild("BoutiqueNet"),Boutique=module("Boutique"),Sun=module("Sun"),Guns=Guns,Rooms=module("Rooms"),camera=function()return camera end,
shop=function()local s=G.life and G.life.byId and G.life.byId.boutique_time if s then G.life.go(s,true)end end})end)
module("Boutique").client({G=G,R=R,store=root,player=player,street=street,input=input,camera=function()return camera end})
end)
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
if not garage then local hot=clamp(player:GetAttribute("Wanted")or 0,0,5)if hot>0 then hot=max(hot,player:GetAttribute("SwatPress")or 0)end chase.tick(dt,v,tx,tz,onFoot,hot,now)elseif#street.cops>0 then chase.clear()end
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
function G.autoKeep(active,dt)
if not active then return end
if G.keepLevel~=G.quality then G.keepLevel=G.quality G.keepTime=0 end
G.keepTime+=dt
local i=input.TouchEnabled and 1 or 2 G.autoHeld=G.autoHeld or{0,0}
if G.keepTime>40 and G.autoHeld[i]~=G.quality and(player:GetAttribute("NYD_Video")~=nil or os.clock()-(G.bornAt or 0)>60)then
G.autoHeld[i]=G.quality G.auto=math.max(G.quality,G.autoBase-1)save()
end
end
G.bornAt=os.clock()
do
local told={}
local function why(e)return debug.traceback(tostring(e),2)end
G.heavy={} 
function G.safe(name,f,...)
local t0=os.clock()
local r=table.pack(xpcall(f,why,...))
local t,h=os.clock()-t0,G.heavy[name]if not h then h={0,0}G.heavy[name]=h end h[1]+=t if t>h[2]then h[2]=t end
if r[1]then return table.unpack(r,2,r.n)end
local k=name..tostring(r[2]):sub(1,90)
if not told[k]then told[k]=true warn("[NYD] "..name.." failed:",tostring(r[2]):sub(1,600))end
end
end
function G.around(walker,delta,up)
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if not up and(walker.x>R.origin+1700 or G.airport.active)then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.parkside then G.safe("parkside",G.parkside.tick,camera.CFrame.Position)end
if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.landView then G.safe("land",G.landView.tick,camera.CFrame.Position)end
if G.riverdale then G.safe("riverdale",function(e,d)G.riverdale.tick(e)G.riverdale.swing(d)end,camera.CFrame.Position,math.min(delta,.1))end if G.queens then G.safe("queens",G.queens.tick,camera.CFrame.Position)end if G.scrap then G.safe("scrapyard",G.scrap.step,camera.CFrame.Position,math.min(delta,.1))end if G.spray then G.safe("graffiti",G.spray.step,camera.CFrame.Position)end if G.uptown then G.safe("uptown",G.uptown.tick,camera.CFrame.Position)end if G.edge then G.safe("edge",G.edge.tick,camera.CFrame.Position)end if G.hamptons then G.safe("hamptons",G.hamptons.step,camera.CFrame.Position)end if G.green then G.safe("green",G.green.tick,camera.CFrame.Position)end if G.museum then G.safe("museum",G.museum.step,camera.CFrame.Position)end if G.fort then G.safe("fort",G.fort.step,camera.CFrame.Position,math.min(delta,.1))end if G.port then G.safe("port",G.port.step,camera.CFrame.Position,math.min(delta,.1))end
if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z))end
if up then
if G.liberty and walker.x>R.origin+1700 then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end
if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1))end if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1))end
if G.showroom then G.safe("showroom",G.showroom.tick,math.min(delta,.1))end if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))do local f=G.copter.flying local q=f and f.s or camera.CFrame.Position G.around(setmetatable({x=q.x or q.X,y=q.y or q.Y,z=q.z or q.Z,speed=0},{__index=v}),delta,true)end if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1))end if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.perks then G.safe("perks",G.perks.tick,math.min(delta,.1))end
if G.trade then G.safe("trade",G.trade.tick,math.min(delta,.1))end
if G.gangs then G.safe("gangs",G.gangs.tick,math.min(delta,.1))end
if G.swat then G.safe("swat",G.swat.tick,math.min(delta,.1))end if G.jail then G.safe("jail",G.jail.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end if G.caper then G.safe("caper",G.caper.tick,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
G.around(walker,delta,false)if G.doors then G.safe("doors",G.doors.tick,math.min(delta,.1))end if G.fuel then G.safe("fuel",G.fuel.tick,V(walker.x,walker.y,walker.z),math.min(delta,.1))end if G.drifts then G.safe("drifts",G.drifts.step,V(walker.x,walker.y,walker.z),walker==v and not street.on and not garage and v or nil)end 
if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
if G.ride and not G.rideDone then G.safe("ride",G.ride.tick,math.min(delta,.1))end G.rideDone=false
G.safe("street",streetTick,math.min(delta,.06))
if G.walkin then G.safe("walkin",G.walkin.tick,math.min(delta,.1))end if G.garage then G.safe("garage",G.garage.tick,math.min(delta,.1))end
hullTick(street.on and not garage and not G.limbo)
if street.on then
G.autoQualityStep(G.autoBudget,G.quality,false,delta)
do
local free=G.automatic and not G.limbo and not street.menu and not G.purchase and not G.opening and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and not(G.photo and G.photo.active)and not(G.life and G.life.isOpen())
local q=G.autoQualityStep(G.autoFoot,G.quality,free==true,delta)
if q~=G.quality then G.quality=q flow.quality=q prefs()G.autoBudget.cap,G.autoBudget.fast=G.autoFoot.cap,G.autoFoot.fast end
G.autoKeep(free==true,delta)
end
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
if G.innardsTick then G.safe("innards",G.innardsTick)end
if hrp and os.clock()>=(G.shopTick or 0)then
G.shopTick=os.clock()+.18
show(hrp.Position.X,hrp.Position.Z,false)
end
mix.away=(G.limbo or not hrp)and 0 or math.clamp(1-(hrp.Position-V(v.x,v.y,v.z)).Magnitude/70,0,1)
local s_,v_ if street.ride then s_,v_=G.ride.engine(math.min(delta,.1),v)end
pcall(mix.tick,mix,s_ or spec,v_ or v,delta,cameraMode==3 and not s_,s_==nil)
mix.away=nil
motion.tick(math.min(delta,.06),false,v,rig,nil)
light.rainTick(camera,G.limbo and player:GetAttribute("InParking")or player:GetAttribute("InApartment")and player:GetAttribute("InApartment")~="beach",hrp and not G.limbo and not player:GetAttribute("InApartment")and not player:GetAttribute("InStore")and hrp.Position.Y<40 and hrp.Position.Y-3 or nil)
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
if q~=G.quality then G.quality=q flow.quality=q prefs()G.autoFoot.cap,G.autoFoot.fast=G.autoBudget.cap,G.autoBudget.fast end
G.autoKeep(G.automatic and G.autoBudget.active,delta)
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
if rig.cabin and rig.cabin.inside then G.wetcab=1 G.roofed=adaptation>.36 G.safe("wet",rig.cabin.wet,rig.cabin,v)else G.wetcab=0 end
if G.hold then gas,turn,lock=0,0,true end if G.swat and G.swat.stalled()then gas=min(gas,0)end 
v.run=spec.run v.mass=spec.mass or 1550 v.ramp=spec.ramp==true v.crush=spec.crush==true v.axle=spec.axle if not v.crush then v.over=nil end
v.dims=rig.skin and rig.skin.meta and rig.skin.meta.dims or nil
if cameraMode==4 and not v.crashComplete and math.abs(gas)>.06 then cameraMode=ownView()setMode()end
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
if now>=nextDetail then local lead=math.clamp(v.speed,0,460)*.85 show(v.x,v.z,false,v.x+sin(v.travel)*lead,v.z-cos(v.travel)*lead)nextDetail=now+.117 end
end
if G.pump then G.pump()end
if G.posts then G.safe("posts",G.posts,dt)end
if garage and not G.studio and now>=nextDetail then show(v.x,v.z)nextDetail=now+.16 end
local near,contact=0,false
if not(garage and G.studio)then near,contact=G.safe("traffic",flow.update,flow,v,dt,garage,D,index,palette[paint])near=near or 0 end
if not garage then
if v.serial>0 and rig.serial~=v.serial then
mix:hit(v.hit.force,v.hit)if G.atm then G.safe("atm",G.atm.ram,v,v.hit.force)end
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
if G.swat then local on=G.swat.on()if on then local a,b=G.swat.left("spikes"),G.swat.left("pulse")ui:dutyRow(true,{a>0 and "ШИПЫ  "..math.ceil(a)or "ШИПЫ",b>0 and "ИМПУЛЬС  "..math.ceil(b)or "ИМПУЛЬС","КОМАНДЫ"})else ui:dutyRow(false)end ui:plate(not G.swat.busy()and not(G.start and G.start.on())and not workspace:GetAttribute("NYDGold"))end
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
if v.over and not v.tumble and v.over[1]+v.over[2]>.01 then cf=cf*C(0,(v.over[1]+v.over[2])*.5,0)*A(math.atan((v.over[1]-v.over[2])/(2*(v.axle or 5.5))),0,0)end 
if v.hop and not v.tumble then cf=D.hopped(v,cf)end 
if garage and G.studio then cf=studioFrame end
if G.works then
local was=rig.air
rig.air=G.works.frame(spec,v.speed,dt,garage)
if garage and(rig.air or was)then rig.stand=nil end
end
if G.blown then
local b,BM=G.blown,module("Boom")local t,power=os.clock()-b.t,1.1*BM.LIFT
if b.car~=car or t>5 then G.blown=nil
else 
v.speed=0
local up=cf*BM.toss(min(t,BM.flight(b.seed,power)),b.seed,power)
if t<BM.flight(b.seed,power)then cf=up
else if not b.gone then b.gone=true G.safe("gone",G.boom.gone,nil,up)end cf=CFrame.new(cf.X,-380,cf.Z)end
end
end
local body=rig.bodyCF
if not garage or not body or rig.stand~=v then
body=rig:pose(cf,v.pitch,v.roll,v.steer,v.spin,v.bob)
if v.tumble or v.hop or v.over and v.over[1]+v.over[2]>.01 then rig.shadow:PivotTo(roadFrame)end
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
view(dt,(v.tumble and cameraMode~=4 or G.blown)and roadFrame or cf,G.blown and G.blown.gone and roadFrame or body)
if G.shine and rig.skin then G.shine.tick(dt,body or cf,rig.skin.meta and rig.skin.meta.dims,flow.cars,not(garage and G.studio)and cameraMode~=3)end
if G.panelsDrive then G.safe("panels",G.panelsDrive,rig.skin,rig,v,dt)G.safe("innards",G.innardsTick)end 
motion.tick(dt,not garage and cameraMode<=2,v,rig,body or cf,not garage and(cameraMode==3 or cameraMode==5))
G.muted=mix.muted
light.rainTick(camera,garage and G.studio or adaptation>.36,not garage and v.y or nil)
v.scrape=math.max((v.scrape or 0)-dt*1.6,(contact or v.obstacle and math.abs(v.speed)>14)and math.clamp(math.abs(v.speed)/110,0,.8)or 0)
if rig and rig.skin and rig.skin.bay then
G.bayUpdate(rig.skin.bay,v)
if not rig.leaked and not garage and math.abs(v.speed)<2 and(v.front or 0)>.45 then
rig.leaked=true
G.leak(rig.body.PrimaryPart.CFrame,rig.skin.front,(v.front or 0)>.7 and "oil"or "coolant")
end
end
mix.wet=G.wet
local mixed,why=pcall(mix.tick,mix,spec,v,dt,cameraMode==3,garage)
if mixed and not garage then mixed,why=pcall(mix.traffic,mix,flow.cars,v,dt)end 
if not mixed and not G.mixWarned then G.mixWarned=true warn("[NYD] audio tick failed:",why)end
if rig and rig.flames then
if mix.pops~=rig.seenPops then
rig.seenPops=mix.pops
if G.effects~=false then
for _,f in ipairs(rig.flames)do f.fire:Emit(4)f.glow.Brightness=1.1 end 
rig.flameUntil=now+.05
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
if here.x>R.origin+1700 or G.airport.active then G.safe("airport",G.airport.tick,here,dt)end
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
do local ok,res=pcall(function()return module("Copter").client({flow=flow,G=G,R=R,player=player,input=input,street=street,mix=mix,ui=ui,root=root,freeze=G.freeze,now=function()return now end})end)if ok then G.copter=res else warn("[NYD] helicopters: "..tostring(res))end end
do local ok,res=pcall(function()return module("Convoy").client({Motors=Motors,G=G,R=R,D=D,flow=flow,street=street,player=player,store=root,parent=scene,ui=ui,now=function()return now end})end)if ok then G.convoy=res else warn("[NYD] cash truck: "..tostring(res))end end
do local ok,res=pcall(function()return module("Rise").client({G=G,R=R,player=player,street=street,mix=mix,Motors=Motors,freeze=G.freeze})end)if ok then G.rise=res else warn("[NYD] rise: "..tostring(res))end end
do local ok,res=pcall(function()local kanzo for _,m in ipairs(Motors)do if m.id=="kanzo"then kanzo={asset=m.asset,paint=palette[m.color]}end end
do local ok,res=pcall(function()return module("Voice").client({muted=function()return mix.muted end})end)if ok then G.voice=res else warn("[NYD] voices: "..tostring(res))end end 
return module("Story").client({fit=module("Voice").fit,G=G,R=R,player=player,street=street,flow=flow,light=light,mix=mix,kanzo=kanzo,freeze=G.freeze,done=function()local n=root:FindFirstChild("CareerNet")if n then n:FireServer("arrival")end end})end)
if ok then G.story=res else warn("[NYD] story: "..tostring(res))end end
do local ok,res=pcall(function()local wall return module("Liberty").client({G=G,R=R,player=player,street=street,parent=scene,mix=mix,store=root,car=function()return v end,cars=function()return flow.cars end,say=function(text)ui:message(text,3.4,now)end,
gateWall=function()wall=wall or workspace:FindFirstChild("LibertyGate")return wall end})end)if ok then G.liberty=res else warn("[NYD] airport gates: "..tostring(res))end end
do local ok,res=pcall(function()return module("Market").client({G=G,R=R,player=player,street=street,Motors=Motors,Estate=module("Estate"),Works=module("Works"),palette=palette,freeze=G.freeze,car=function()return v end,
garage=function()return G.estate and G.estate.garage()or{}end,look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,chime=function()mix:chime()end})end)if ok then G.market=res else warn("[NYD] market: "..tostring(res))end end
task.spawn(function()for _=1,400 do if G.treeKit(G.winter)then return end task.wait(.6)end end) 
if G.winter then local ok,res=pcall(function()return module("Winter").client({G=G,R=R,player=player,street=street,store=root,button=function()return exitButton end,say=function(t)ui:message(t,4,now)end,chime=function()mix:chime()end})end)if ok then G.snow=res else warn("[NYD] winter: "..tostring(res))end end
do local ok,res=pcall(function()return module("Aurora").client({G=G,player=player,mix=mix})end)if ok then G.aurora=res else warn("[NYD] aurora: "..tostring(res))end end
do local ok,res=pcall(function()return module("LunaPark").client({G=G,R=R,player=player,street=street,Peds=module("Peds"),net=root:WaitForChild("LunaNet",40),freeze=G.freeze,car=function()return not garage and not visiting and not G.limbo and v or nil end,
breathe=function()task.wait()end,say=function(t,s)ui:message(t,s or 4,now)end,chime=function()mix:chime()end})end)if ok then G.luna=res else warn("[NYD] luna: "..tostring(res))end
ok,res=pcall(function()return module("Parkside").client({G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end,car=module("RedwaterData").el_car})end)if ok then G.parkside=res else warn("[NYD] park side: "..tostring(res))end 
ok,res=pcall(function()return module("LandView").client({G=G,R=R,Park=module("LunaPark"),breathe=function()task.wait()end,free=function(x,z)return module("Riverdale").free(x,z)and module("Port").free(x,z)and module("Queens").free(x,z)and module("Edge").free(x,z)and module("Hamptons").free(x,z)end})end)if ok then G.landView=res else warn("[NYD] land: "..tostring(res))end 
ok,res=pcall(function()return module("RedwaterView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,breathe=function()task.wait()end,chime=function()mix:chime()end,oneShot=function(...)if street.oneShot then street.oneShot(...)end end, 
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,foot=function()if not street.on then return nil end local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart")end})end)if ok then G.red=res else warn("[NYD] redwater: "..tostring(res))end end
do local ok,res=pcall(function()return module("Trade").client({G=G,R=R,player=player,street=street,Atlas=module("Atlas"),store=root,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,say=function(t,s)ui:message(t,s or 4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.trade=res else warn("[NYD] trade: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
function G.ask2(o,done) 
if o.name=="NYDMeetAsk"and player:GetAttribute("Caper")then if done then done(false)end return end 
local gui=player:WaitForChild("PlayerGui")local old=gui:FindFirstChild(o.name)if old then old:Destroy()end
local s=Instance.new("ScreenGui")s.Name=o.name s.ResetOnSpawn=false s.DisplayOrder=57 s.IgnoreGuiInset=true s.Parent=gui
local vp=camera.ViewportSize local k=math.clamp(math.min(vp.X/900,vp.Y/520),.62,1.2)if vp.X<vp.Y then k=math.clamp(vp.X/460,.62,1.2)end
local function round(q,r)local u=Instance.new("UICorner")u.CornerRadius=UDim.new(0,r*k)u.Parent=q end
local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,0)f.Position=UDim2.new(.5,0,0,(vp.X<vp.Y and 210 or 108)*k)f.Size=UDim2.fromOffset(440*k,126*k)f.BackgroundColor3=Color3.fromRGB(12,17,24)f.BackgroundTransparency=.06 f.BorderSizePixel=0 f.Parent=s round(f,16)
local function text(y,h,msg,size,color,font)local t=Instance.new("TextLabel")t.BackgroundTransparency=1 t.Position=UDim2.fromOffset(16*k,y*k)t.Size=UDim2.fromOffset(408*k,h*k)t.Font=font t.TextSize=size*k t.TextColor3=color t.Text=msg t.TextTruncate=Enum.TextTruncate.AtEnd t.Parent=f end
text(10,24,o.title,18,Color3.fromRGB(244,248,252),Enum.Font.GothamBlack)text(35,18,o.sub or "",13,Color3.fromRGB(157,176,194),Enum.Font.GothamMedium)
for i,q in ipairs({{12,252,o.yes,0xFFB03A,0x14181F,true},{272,156,o.no,0x2B3645,0xF4F8FC,false}})do local b=Instance.new("TextButton")b.Position=UDim2.fromOffset(q[1]*k,66*k)b.Size=UDim2.fromOffset(q[2]*k,48*k)b.BackgroundColor3=G.color(q[4])b.BorderSizePixel=0 b.Font=Enum.Font.GothamBlack b.TextSize=16*k b.TextColor3=G.color(q[5])b.Text=q[3]b.Name=q[6]and "Yes"or "No"b.Selectable=false b.Parent=f round(b,12)b.Activated:Connect(function()if s.Parent then s:Destroy()done(q[6])end end)end
task.delay(o.sec or 24,function()if s.Parent then s:Destroy()end end)
end
do local say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end
local go=function(q)if G.life then pcall(G.life.go,q,true)end end local row=function(t)if G.gangs then G.gangs.row(t)end end
local ok,res=pcall(function()return module("Swat").client({G=G,R=R,player=player,street=street,flow=flow,Motors=Motors,Chase=module("Chase"),store=root,say=say,chime=function()mix:chime()end,sound=sound,row=row,go=go,ask=G.ask2,character=character,scene=scene,
car=function()if garage or visiting or G.limbo then return nil end return v,rig,spec end})end)if ok then G.swat=res else warn("[NYD] swat: "..tostring(res))end
ok,res=pcall(function()return module("Jail").client({G=G,R=R,player=player,street=street,store=root,say=say,chime=function()mix:chime()end,sound=sound,row=row,go=go,ask=G.ask2})end)if ok then G.jail=res else warn("[NYD] jail: "..tostring(res))end end
do local say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end
local ok,res=pcall(function()return module("Fight").client({G=G,R=R,player=player,street=street,store=root,parent=scene,say=say,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,alarm=function()if G.shake~=false then mix:chime()end end,
character=character,one=arms.oneShot,cam=function()return camera end})end)if ok then G.fight=res else warn("[NYD] fight: "..tostring(res))end
ok,res=pcall(function()return module("Aboard").client({G=G,player=player,players=function()return game:GetService("Players"):GetPlayers()end,street=street,flow=flow,parent=scene,Motors=Motors,car=function()return v,rig end,index=function()return index end,
hidden=function()return garage or visiting or false end,cabin=function()return cameraMode==3 end})end)if ok then G.aboard=res else warn("[NYD] aboard: "..tostring(res))end
ok,res=pcall(function()return module("Tags").client({G=G,R=R,player=player,street=street,Motors=Motors,store=root,parent=scene,garage=function()return G.estate and G.estate.garage()or{}end,car=function()return v,rig,spec end,freeze=function(on)G.freeze(on)end,say=say,chime=function()mix:chime()end,
cam=function()return camera end,hidden=function()return garage or visiting or G.limbo or false end,stamp=function(at)arms.oneShot(109316755832781,at,1.1,.55,90)end})end)if ok then G.plates=res else warn("[NYD] plates: "..tostring(res))end
ok,res=pcall(function()return module("Loan").client({G=G,player=player,Players=game:GetService("Players"),Motors=Motors,store=root,say=say})end)if ok then G.loans=res else warn("[NYD] keys: "..tostring(res))end
ok,res=pcall(function()return module("Party").client({G=G,R=R,player=player,street=street,flow=flow,store=root,parent=scene,say=say,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,character=character,car=function()return v,rig end,cam=function()return camera end,
hidden=function()return garage or visiting or false end,input=input})end)if ok then G.party=res else warn("[NYD] party: "..tostring(res))end
run:BindToRenderStep("NYDAboard",Enum.RenderPriority.Camera.Value+3,function(dt)if G.plates then G.safe("plates",G.plates.tick,math.min(dt,.1))end if G.aboard then G.safe("aboard",G.aboard.tick,math.min(dt,.1))end if G.fight then G.safe("fight",G.fight.tick,math.min(dt,.1))end if G.party then G.safe("party",G.party.tick,math.min(dt,.1))end end)
end
do local ok,res=pcall(function()return module("CoralView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,copter=function()return G.copter end,breathe=function()task.wait()end,ask=G.ask2,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,car=function()return not garage and not visiting and not G.limbo and v or nil end})end)if ok then G.coral=res else warn("[NYD] coral: "..tostring(res))end end 
if G.winter then task.spawn(function()local ok,res=pcall(function()return module("Newyear").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),store=root,ask=G.ask2,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end})end)if ok then G.newyear=res else warn("[NYD] newyear: "..tostring(res))end end)end 
do local ok,res=pcall(function()return module("HillsView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end})end)if ok then G.hills=res else warn("[NYD] hills: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Walkin").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Motors=Motors,net=function()return G.estateNet end,owned=function(id)return string.find(player:GetAttribute("Owned")or "",'"'..id..'"',1,true)~=nil end,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
car=function()if player:GetAttribute("NoCar")or player:GetAttribute("OnFoot")or G.limbo then return nil end return v end,model=function()return index end})end)module("Hills").at=function()if street.on or G.copter and G.copter.flying then return camera.CFrame.Position.Y end return v and v.y or 1e9 end if ok then G.walkin=res else warn("[NYD] walkin: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Garage").client({G=G,R=R,player=player,street=street,Motors=Motors,palette=palette,Walk=module("Walkin"),freeze=G.freeze,chime=function()mix:chime()end,net=function()return G.estateNet end,garage=function()return G.estate and G.estate.garage()or{}end,
look=function(id)return G.estate and(G.estate.look(id))or 1 end,mods=function(id)return G.works and G.works.mine(id)or nil end,veil=function(on,t)if G.estate then G.estate.veil(on,t)end end,beach=function()return G.estate and G.estate.beachBays()end,
bay=function(f,k)local E=module("Estate")return E.room(f)*E.bay(k)end})end)if ok then G.garage=res else warn("[NYD] garage: "..tostring(res))end end 
do local ok,res=pcall(function() 
local k=module("Doors").client({G=G,player=player,street=street,store=root,flow=flow,rig=function()return rig,v end})
if G.enterPrompt and G.enterPrompt.Parent then k.prompt(G.enterPrompt.Parent)end end)if not ok then warn("[NYD] doors: "..tostring(res))end end
do local ok,res=pcall(function() 
local hands=module("Hands").client({G=G,player=player,Guns=Guns,Boutique=module("Boutique")})
return module("Fuel").client({G=G,R=R,player=player,street=street,store=root,Hands=hands,Rooms=module("Rooms"),camera=function()return camera end,freeze=G.freeze,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,
car=function()if player:GetAttribute("NoCar")or not rig or not rig.body or not rig.body.PrimaryPart or garage then return nil end return v,rig.body.PrimaryPart.CFrame,rig.skin and rig.skin.meta and rig.skin.meta.dims or{width=6.6,height=4.6,rear=7.4,front=-7.4},rig.body end})end)
if not ok then warn("[NYD] fuel: "..tostring(res))end end
do local ok,res=pcall(function()return module("Burglar").client({Atlas=module("Atlas"),G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
carPos=function()if player:GetAttribute("NoCar")then return nil end return Vector3.new(v.x,v.y or 0,v.z),v.yaw end,fences=(function()local t={}for _,s in ipairs(module("Life").spots(R))do if s.kind=="fence"then t[#t+1]=s.p end end return t end)()})end)if ok then G.burglar=res else warn("[NYD] burglar: "..tostring(res))end end 
do local ok,res=pcall(function()local kit={G=G,R=R,Park=module("LunaPark"),Rooms=module("Rooms"),breathe=function()task.wait()end}G.riverdale=module("Riverdale").client(kit)kit.player,kit.street,kit.store,kit.Motors,kit.palette,kit.estate=player,street,root,Motors,palette,G.riverdale
kit.say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end kit.chime=function()mix:chime()end kit.go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end kit.oneShot=function(...)if street.oneShot then street.oneShot(...)end end G.queens=module("Queens").client(kit)G.scrap=module("Scrap").client(kit)G.spray=module("Spray").client(kit)kit.sound=sound G.uptown=module("Uptown").client(kit)G.edge=module("Edge").client(kit)G.hamptons=module("Hamptons").client(kit)kit.free=function(x,z)if not module("Uptown").free(x,z)or not module("Edge").free(x,z)then return false end local d=module("Land").road(x,z)return not d or d>12 end G.green=module("Green").client(kit)G.museum=module("Museum").client(kit)kit.freeze=G.freeze G.fort=module("Fort").client(kit)return module("Port").client(kit)end)if ok then G.port=res else warn("[NYD] port: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Pay").client({player=player,store=root,chime=function()mix:chime()end,say=function(a,b,s)if street.on then arms.say(a,b,s)else ui:message(b and a.."  •  "..b or a,s or 4,os.clock())end end})end)if ok then G.pay=res else warn("[NYD] pay: "..tostring(res))end end
do local ok,res=pcall(function()return module("Atm").client({G=G,R=R,store=root,player=player,sound=function(at,how)mix.crash(how=="ram"and "h"or "l",.8,1.05,at)mix.crash("d",.5,1.1,at)end})end)if ok then G.atm=res else warn("[NYD] cash machines: "..tostring(res))end end
do local ok,res=pcall(function()return module("Night").client({G=G,R=R,player=player,street=street,store=root,ui=ui,input=input,Force=module("Force"),Motors=Motors,light=light,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,glass=function(at)mix.crash("g",1,1,at)mix.crash("d",.7,1.15,at)end})end)if ok then G.firstNight=res else warn("[NYD] the first night: "..tostring(res))end end 
G.voiceLong=module("Voice").long
do local ok,res=pcall(function()return module("Caper").client({G=G,R=R,Rooms=module("Rooms"),player=player,street=street,store=root,input=input,Force=module("Force"),Crew=module("Crew"),Scenes=module("Scenes"),light=light,car=function()return v end,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,noise=function(_,at)mix.crash("g",.8,1.1,at)end})end)if ok then G.caper=res else warn("[NYD] the big jobs: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Ten").client({ask=G.ask2,G=G,R=R,palette=palette,player=player,street=street,ui=ui,store=root,Motors=Motors,spots=module("Life").spots(R),say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
where=function()local _,r=character()return street.on and r and r.Position or v and Vector3.new(v.x,v.y or 0,v.z)or Vector3.new(R.origin,0,0)end,slow=function()return v~=nil and math.abs(v.speed)<6 end,draw=function()if G.career and G.career.tenDraw then G.career.tenDraw()end end})end)if ok then G.ten=res else warn("[NYD] the ten: "..tostring(res))end end
do local ok,res=pcall(function()return module("Start").client({veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,G=G,R=R,player=player,street=street,ui=ui,store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,ask=G.ask2,
car=function()return not garage and not visiting and not G.limbo and not street.on and v or nil end})end)if ok then G.start=res else warn("[NYD] start: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Gold").client({G=G,R=R,D=D,player=player,street=street,flow=flow,store=root,scene=scene,Chase=module("Chase"),say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,row=function(t)if G.gangs then G.gangs.row(t)end end,chime=function()mix:chime()end,
officer=function()return G.swat~=nil and G.swat.on()end,car=function()return not garage and not visiting and not G.limbo and not street.on and v or nil end})end)if ok then G.gold=res else warn("[NYD] gold: "..tostring(res))end end 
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
run:BindToRenderStep("NewYorkDrive",Enum.RenderPriority.Camera.Value+2,function(dt)local t_=os.clock()render(dt)t_=os.clock()-t_ G.frameCost=(G.frameCost or 0)+t_ G.frameCount=(G.frameCount or 0)+1 if t_>(G.frameWorst or 0)then G.frameWorst=t_ end if G.boom then G.boom.tick(math.min(dt,.1))end end)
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
local t0=os.clock()local O=G.opening local function say(t)if O and O.say then O.say(t)end end say("ГОТОВИМ ВАШЕ МЕСТО")
repeat
task.wait(.1)
if player:GetAttribute("OnFoot")==true and not street.on then setFoot(true)end 
local t=os.clock()-t0 ui:progress(.6+.1*math.min(1,t/6))if t>7 then say("СЕРВЕР ОТВЕЧАЕТ ДОЛЬШЕ ОБЫЧНОГО")end
until street.on or not G.limbo or os.clock()-t0>(ok and 30 or 1)
if not street.on and G.limbo then
task.spawn(error,string.format("[NYD] no place after %.0f s: foot %s, no car %s, flat %s, ping %.2f",os.clock()-t0,tostring(player:GetAttribute("OnFoot")),tostring(player:GetAttribute("NoCar")),tostring(player:GetAttribute("InApartment")),player:GetNetworkPing()),0)
toGarage() 
end
do
local _,hrp=character()local places={}local film=player:GetAttribute("StartFilm")==true
if street.on and hrp then places[1]=hrp.Position elseif not garage and v then places[1]=Vector3.new(v.x,v.y or 0,v.z)end
if film and G.story then places[#places+1]=Vector3.new(R.origin+3300,20,1500)end
if#places>0 then G.safe("warm",module("Opening").warm,places,street.on and not film and 170 or 300,8,function(k)ui:progress(.7+.29*k)say("ЗАГРУЖАЕМ УЛИЦЫ И МАШИНЫ   "..math.floor(k*100).." %")end)end
if film and G.start then G.start.film()end
end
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
local part={}for k,tag in pairs({tex="GraphicsTexture",mesh="GraphicsMeshParts",inst="Instances",lua="LuaHeap",snd="Sounds",phy="PhysicsParts",script="Script",gui="Gui"})do 
pcall(function()part[k]=math.floor(game:GetService("Stats"):GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag]))end)
end
local cam=CAM()
do local long=0 for _,d in ipairs(frames)do if d>.05 then long+=1 end end part.long=long part.lua1=math.floor((G.frameCost or 0)/math.max(1,G.frameCount or 1)*10000)part.luaw=math.floor((G.frameWorst or 0)*1000)part.star=player:GetAttribute("Wanted")or 0 G.frameCost,G.frameCount,G.frameWorst=0,0,0 end 
pcall(function()part.ping=math.floor(player:GetNetworkPing()*1000)end)
local stats=game:GetService("Stats")
for k,q in pairs({kin={"DataReceiveKbps",1},kout={"DataSendKbps",1},cpu={"RenderCPUFrameTime",10000},gpu={"RenderGPUFrameTime",10000},draw={"SceneDrawcallCount",1},shad={"ShadowsDrawcallCount",1},tri={"SceneTriangleCount",.001},beat={"HeartbeatTime",10000}})do
pcall(function()local x=stats[q[1]]if type(x)=="number"and x==x then part[k]=math.floor(x*q[2])end end)
end
local rows,words={},{}for name,h in pairs(G.heavy)do rows[#rows+1]={name,h[1]/n*1000,h[2]*1000}end table.sort(rows,function(a,b)return a[2]+a[3]*.05>b[2]+b[3]*.05 end)
for i=1,math.min(4,#rows)do words[i]=string.format("%s %.1f/%.0f",rows[i][1],rows[i][2],rows[i][3])end table.clear(G.heavy)
pcall(function()
channel:FireServer("perf",{slow=table.concat(words,", "),fps=math.floor(n/sum+.5),low=math.floor(1/math.max(slow,1e-3)+.5),mem=math.floor(mem),
q=G.quality,touch=input.TouchEnabled,h=cam and math.floor(cam.ViewportSize.Y)or 0,car=spec and spec.asset or "",
foot=player:GetAttribute("OnFoot")==true,part=part,x=math.floor((camera.CFrame.Position.X-R.origin)/100+.5)*100,z=math.floor(camera.CFrame.Position.Z/100+.5)*100})
end)
end
frames={}
end
end)
task.spawn(function()
local shelves,list,turn={},{},1 
local out=setmetatable({},{__mode="k"})
task.spawn(function()
while true do
task.wait(1.5)
local pick,oldest=nil,os.clock()-40
for _,m in ipairs(workspace:GetChildren())do
if(m:IsA("Model")or m:IsA("Folder"))and(m.Name:sub(1,3)=="NYD"or m.Name=="TideBank")then local s_=shelves[m]if not s_ then pick=m break elseif s_.at<oldest then pick,oldest=m,s_.at end end
end
if pick then
local l,n,todo={},0,{pick}
while#todo>0 do 
local m=table.remove(todo)
for _,p in ipairs(m:GetChildren())do
if p:IsA("Light")then l[#l+1]=p elseif not p:IsA("Decal")and not p:IsA("GuiBase")then todo[#todo+1]=p end
n+=1 if n%200==0 then task.wait()end
end
end
shelves[pick]={l=l,at=os.clock()}table.clear(list)
for m,s_ in pairs(shelves)do if not m.Parent then shelves[m]=nil else for _,p in ipairs(s_.l)do list[#list+1]=p end end end
end
end
end)
while true do
task.wait(.05)
local eye=camera.CFrame.Position
for _=1,min(24,#list)do
turn=turn%#list+1 local p=list[turn]
local host=p.Parent local at=host and(host:IsA("BasePart")and host.Position or host:IsA("Attachment")and host.WorldPosition)
if at then
local far=(at-eye).Magnitude>p.Range*2+(G.quality==1 and 90 or 190)
if far then if p.Enabled then p.Enabled=false out[p]=true end
elseif out[p]then out[p]=nil p.Enabled=true end
end
end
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
if G.arms and G.arms.carView then G.arms.carView(2)cameraMode=1 end 
if G.story then G.story.auto=G.story.playing or G.story.shown G.story.shown=true end 
if G.ten then G.ten.off=true end 
local function status(name)local ch=player.Character local p=ch and ch.HumanoidRootPart.Position
report(name,"| foot",street.on,"limbo",G.limbo,"garage",garage,"room",player:GetAttribute("InApartment"),"park",player:GetAttribute("InParking"),"nocar",player:GetAttribute("NoCar"),"at",p and string.format("%d %d %d",p.X-R.origin,p.Y,p.Z),"car",index,string.format("%d %d",v.x-R.origin,v.z))end
local function shown_()local n,l=0,{}if G.estate then for k,s in pairs(G.estate.shown)do n+=1 l[#l+1]=k..":"..Motors[s.i].id end end table.sort(l)return n,table.concat(l," ")end
local function shooter()
local HS=REAL:GetService("HttpService")_G.NYDINSET=58 local pics={}
local function hx(c)return string.format("%02x%02x%02x",math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5))end
local function grad(g)if not g then return nil end local k={}for _,p in ipairs(g.Transparency.Keypoints)do k[#k+1]={math.floor(p.Time*1000)/1000,p.Value}end local q,any={},false for _,p in ipairs(g.Color.Keypoints)do q[#q+1]={math.floor(p.Time*1000)/1000,hx(p.Value)}any=any or hx(p.Value)~="ffffff"end return{g.Rotation,k,any and q or nil}end
local function node(c,dy,dx)local n={}local p,s=c.Position,c.Size local cr,st,sc=c:FindFirstChildOfClass("UICorner"),c:FindFirstChildOfClass("UIStroke"),c:FindFirstChildOfClass("UIScale")
n.p={p.X.Scale,p.X.Offset-(dx or 0),p.Y.Scale,p.Y.Offset-(dy or 0)}n.s={s.X.Scale,s.X.Offset,s.Y.Scale,s.Y.Offset}n.a={c.AnchorPoint.X,c.AnchorPoint.Y}n.r=c.Rotation n.b=hx(c.BackgroundColor3)n.t=c.BackgroundTransparency n.z=c.ZIndex n.k=sc and sc.Scale or 1
if cr then n.c={cr.CornerRadius.Scale,cr.CornerRadius.Offset}end if st then if not(st.ApplyStrokeMode==Enum.ApplyStrokeMode.Contextual and(c:IsA("TextLabel")or c:IsA("TextButton")))then n.e={hx(st.Color),st.Thickness,st.Transparency,grad(st:FindFirstChildOfClass("UIGradient"))}end end n.g=grad(c:FindFirstChildOfClass("UIGradient"))if c.ClipsDescendants then n.q=1 end
if c:IsA("ImageLabel")and c.ImageTransparency<.98 then local ro,rs_=c.ImageRectOffset,c.ImageRectSize n.m={(c.Image:gsub("%D","")),ro.X,ro.Y,rs_.X,rs_.Y,hx(c.ImageColor3),c.ImageTransparency}end
if c:IsA("ViewportFrame")then n.v=1 n.t=1 local z,y=0,0 for _,q in ipairs(c:GetChildren())do if q:IsA("BasePart")then z=math.max(z,q.Size.Magnitude)end end end
if(c:IsA("TextLabel")or c:IsA("TextButton"))and c.Text~=""then n.x={c.Text,c.TextScaled and 0 or c.TextSize,hx(c.TextColor3),c.TextTransparency,c.TextXAlignment.Name,c.TextYAlignment.Name}end
local ch_={}for _,q in ipairs(c:GetChildren())do if q:IsA("GuiObject")and q.Visible then ch_[#ch_+1]=node(q,c:IsA("ScrollingFrame")and c.CanvasPosition.Y or 0,c:IsA("ScrollingFrame")and c.CanvasPosition.X or 0)end end if#ch_>0 then n.h=ch_ end return n end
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
AR.view=function()return _G.NYDVIEW end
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
WALK109=function(only) 
local V=Vector3.new local X=R.origin local Walk=module("Walkin")local K=G.walkin assert(K,"no module")local pr=H.profile[me]local cash0=pr.cash flow.enabled=false local ch=player.Character local root=ch.HumanoidRootPart
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local WAYS={dunehouse={{{9.6,20,0},{9.6,12,0},{18,12,0},{19,5,0},{19,-24,0}},{{37.4,20.2,0},{42.6,20.2,0},{42.6,18.6,0},{42.6,-5.4,14},{42.6,-7.4,14},{30,-6.8,14},{18.4,-6.2,14},{17,5,14},{-11.6,5,14},{-11.6,12,14},{-18,12,14}},{{-9,3.6,0},{-12,5.4,0},{-20,5.4,0}}},
montauk={{{0,17.5,0},{0,12,0},{0,2,0},{-15,1.6,0},{-21.4,1.4,0},{-22,0,0},{-33,0,0},{-50,6,0}},{{0,5,0},{5.4,4.4,0},{6.4,2,0},{15.7,2,0},{15.7,13,0},{20.4,13.4,0},{20.5,12.4,0},{20.5,-9,13},{20.5,-11.6,13},{8.8,-11.6,13},{5.4,-10.7,13},{2,-10.6,13},{-6,-7,13}},{{8,-1,0},{15.4,-1,0},{21,-9,0},{26,-9,0},{33,-9,0},{40,-9,0}}},
ridge={{{35,31,0},{35,17,0},{40,18.4,0},{40,-15,14},{39,-15,14}},{{40,18.4,14},{40,-15,27.4},{34,-14,27.4}}},
azur={{{21.5,20.6,0},{21.5,18.6,0},{11.2,17.4,0},{11,3,0}}},isle={{{2.4,20.6,0},{2.4,14,0},{2.4,5,0}}},
cedar={{{1,19.5,0},{1,12,0},{1,5,0},{0,-2,0},{-9,-2.6,0}},{{11.1,15.6,0},{11.1,13.6,0},{11.1,-8.6,13.8},{11,-11,13.8},{16.4,-9.8,13.8},{21,-9.6,13.8}},{{16.2,8,0},{16.2,3.6,0},{21,3.6,0}}},
manor={{{0,24,0},{0,14,0},{-3,8,0},{-3,-10,0}},{{3.8,11.6,0},{3.8,9.5,0},{3.8,-12.2,14.2},{3.8,-14,14.2},{-2.6,-14,14.2},{-3,12,14.2},{0,14,14.2},{0,20,14.2}},{{22.6,-2.8,0},{30,-2.8,0}}},
ashford={{{0,20,-1.2},{0,9,0},{0,3,0},{0,-19,0},{0,-35,7.5},{0,-38,7.5},{10.5,-38,7.5},{10.5,-20.4,15},{10.5,-5,15},{0,-4,15},{0,3,15}},{{0,-9,0},{-17,-9,0},{-17,-13.9,0},{-28,-14.6,0},{-30.9,-16.4,0}},{{9,-19,0},{9,-43.4,0},{18,-43.4,0},{18,-40.6,0},{18,-19,-15},{18,-16.5,-15},{0,-14,-15},{0,50,-15}}}}
local ROAD={ridge=function(x,z)return z>-3400 end}
for _,h in ipairs(K.homes)do local f=h.f local id=f.id if only and not only[id]then continue end local base=f.base local function at(x,y,z)return(base*CFrame.new(x,y,z)).Position end
pr.owned[id]=nil player:SetAttribute("Owned",'["kanzo"]')for k,q in pairs({OnFoot=true,NoCar=true,InApartment=false,InParking=false,InStore=false,Wanted=0})do player:SetAttribute(k,q)end me:SetAttribute("Wanted",0)G.limbo=false root.Anchored=false
local leaf=base:PointToObjectSpace(h.hinge.Position)local mid=leaf+V(h.w/2,0,0)ch:PivotTo(CFrame.new(at(mid.X,3.6,mid.Z+7)))live_(1)
local portal=workspace:WaitForChild("NYDPortal_"..id,20)local room=workspace:WaitForChild("NYDApartment_"..id,20)assert(portal and room,"not built")local rm=room:FindFirstChild("Room_"..f.room)local om=portal:FindFirstChild("Room_"..f.outer)assert(rm and om,"no models")
local t1=os.clock()while((rm:GetAttribute("Baked")or 0)==0 or(om:GetAttribute("Baked")or 0)==0)and os.clock()-t1<60 do wait_(.5)end report("WALK109",id,"baked",rm:GetAttribute("Baked"),om:GetAttribute("Baked"),"price",f.price)assert((rm:GetAttribute("Baked")or 0)>=2 and(om:GetAttribute("Baked")or 0)>=1)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={room,portal,h.fo,workspace.Terrain}rp.FilterType=Enum.RaycastFilterType.Include rp.RespectCanCollide=true
local function through()local a,b=at(mid.X,3.2,mid.Z+4),at(mid.X,3.2,mid.Z-4)local hit=workspace:Spherecast(a,1.05,b-a,rp)return hit==nil,hit and hit.Instance:GetFullName()end
local how how=function(t)local q=base:PointToObjectSpace(root.Position)report("WALK109 "..t,"open",h.open,"foot",player:GetAttribute("OnFoot"),"wanted",player:GetAttribute("Wanted"),"at",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"same body",root.Parent==player.Character,player.Character~=nil,"clock",string.format("%.1f",os.clock()),"seat",ch.Humanoid.SeatPart and ch.Humanoid.SeatPart:GetFullName(),"state",ch.Humanoid:GetState().Name,"speed",tostring(root.AssemblyLinearVelocity))local t_={}for _,p in ipairs(workspace:GetPartBoundsInBox(root.CFrame,V(6,8,6)))do if p.CanCollide and not p:IsDescendantOf(ch)then local c=base:PointToObjectSpace(p.Position)t_[#t_+1]=string.format("%s(%.1f %.1f %.1f)[%.1f %.1f %.1f]",p.Name,c.X,c.Y,c.Z,p.Size.X,p.Size.Y,p.Size.Z)end end report("WALK109 round him",table.concat(t_," "))end
live_(.8)local free,what=through()report("WALK109 stranger: door",free,what,"signs",#(h.prompts or{}))assert(not free and h.open==0,"the door is open for everybody")me:SetAttribute("Viewing",nil)
local look=press("Осмотреть",nil,16)assert(look,"no way to look at it")look()till(function()return h.open==1 end)live_(.1)free,what=through()report("WALK109 viewing",player:GetAttribute("Viewing"),"door",h.open,free,what)assert(player:GetAttribute("Viewing")==id and h.open==1 and free,"the way in is blocked")
ch:PivotTo(CFrame.new(at(mid.X,3.4,mid.Z-7)))till(function()return player:GetAttribute("InApartment")==id end)live_(.4)report("WALK109 inside",player:GetAttribute("InApartment"),"stands",string.format("%.2f",base:PointToObjectSpace(root.Position).Y),"even light",math.floor(game:GetService("Lighting").Ambient.R*255+.5))assert(player:GetAttribute("InApartment")==id and math.abs(base:PointToObjectSpace(root.Position).Y-3)<1.2)
ch:PivotTo(CFrame.new(at(mid.X,3.6,mid.Z+6)))do local t={}for i=1,14 do t[#t+1]=string.format("%.1f",base:PointToObjectSpace(root.Position).Z)if i<8 then task.wait()else live_(.1)end end report("WALK109 path",table.concat(t," "),"mid",mid.Z,"far",(at(mid.X,3.6,mid.Z+6)-root.Position).Magnitude)end till(function()return not player:GetAttribute("InApartment")end)if player:GetAttribute("InApartment")then local wi=module("Walkin")local pp=root.Position report("WALK109 stuck",tostring(base:PointToObjectSpace(pp)),"asked",tostring(base:PointToObjectSpace(at(mid.X,3.6,mid.Z+6))),"anchored",root.Anchored,"inside",wi.inside(f,pp),"onfoot",player:GetAttribute("OnFoot"),"same root",root==player.Character.HumanoidRootPart)end assert(not player:GetAttribute("InApartment"),"at home in the street")how("outside again")pr.cash=f.price+5000 local buy=press("Купить",nil,16)assert(buy,"cannot be bought")buy()live_(.6)buy=press("Купить",nil,16)if buy then buy()end till(function()return pr.owned[id]and player:GetAttribute("Home")==id end)live_(.3)report("WALK109 bought",pr.owned[id],pr.cash,player:GetAttribute("Home"),"to buy",(function()local n=0 for _,x in ipairs(h.prompts)do if x.Enabled then n+=1 end end return n end)())assert(pr.owned[id]and pr.cash<f.price and player:GetAttribute("Home")==id)
me:SetAttribute("Viewing",nil)player:SetAttribute("Viewing",nil)
local low=9 for i=1,40 do player:SetAttribute("Wanted",2)live_(.05)low=math.min(low,h.open)if low==0 then break end end report("WALK109 wanted: door",low,"stars",player:GetAttribute("Wanted"))assert(low==1,"his own door stays shut")for i=1,60 do player:SetAttribute("Wanted",0)live_(.05)if h.open==1 then break end end how("not wanted any more")assert(h.open==1)
for w,way in ipairs(WAYS[id]or{})do local last=way[1][3]for i=1,#way-1 do local a,b=way[i],way[i+1]local n=math.ceil(math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2))for k=0,n do local u=k/n local x,z,y=a[1]+(b[1]-a[1])*u,a[2]+(b[2]-a[2])*u,a[3]+(b[3]-a[3])*u
local hit=workspace:Raycast(at(x,last+3.4,z),V(0,-7,0),rp)local fl=hit and base:PointToObjectSpace(hit.Position).Y if not fl or math.abs(fl-last)>1.3 then report("WALK109 step",w,i,k,string.format("%.1f %.1f",x,z),"floor",fl,"before",last,hit and hit.Instance:GetFullName())end assert(fl and math.abs(fl-last)<=1.3,"no way there")last=fl
local over=OverlapParams.new()over.FilterDescendantsInstances={room,portal,h.fo}over.FilterType=Enum.RaycastFilterType.Include local n_,first=0,nil for _,p in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at(x,last+3.4,z)),V(1.6,3,1.6),over))do if p.CanCollide then n_+=1 first=p end end if n_>0 then report("WALK109 in the way",w,i,k,string.format("%.1f %.1f %.1f",x,last,z),first.Name,tostring(base:PointToObjectSpace(first.Position)),tostring(first.Size))end assert(n_==0,"something stands in the way")end end
report("WALK109 way",w,"ends at",string.format("%.1f",last),"wanted",way[#way][3])assert(math.abs(last-way[#way][3])<1.2)end
if h.case then ch:PivotTo(CFrame.new(at(-30.8,3.4,-15.6)))live_(1)local function shut_()local p0,p1=at(-30.8,3.2,-15.6),at(-30.8,3.2,-22.6)return workspace:Spherecast(p0,1.05,p1-p0,rp)~=nil end assert(shut_()and h.case.dressed,"the shelf is not there")how("before the shelf")K.reveal(h)report("WALK109 case",h.case.till and h.case.till-os.clock(),h.case.k,h.case.prompt,G.walkin==K)till(function()return h.case.k==1 end)how("after")report("WALK109 shelf open",h.case.k,"till",h.case.till and h.case.till-os.clock(),"way free",not shut_())assert(h.case.k==1 and not shut_())ch:PivotTo(CFrame.new(at(-33,3.4,-23)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id)
local c0=pr.cash local take=press("Забрать доход семьи",nil,14)assert(take,"no safe")pr.life.trust=nil take()live_(.4)report("WALK109 safe",pr.cash-c0)assert(pr.cash>c0+40000)c0=pr.cash take()live_(.3)assert(pr.cash==c0,"twice in one day")pr.life.trust=nil ch:PivotTo(CFrame.new(at(0,3.4,-8)))for i=1,200 do live_(.1)if h.case.k==0 then break end end assert(h.case.k==0,"the shelf stays open")end
if not f.garage then player:SetAttribute("InApartment",false)pr.owned[id]=nil pr.life.home=nil player:SetAttribute("Home","studio")continue end
pr.owned.spectra=true pr.owned.gelande=true player:SetAttribute("Owned",'["kanzo","gelande","spectra","'..id..'"]')local bays=Walk.bays(f)local b=bays[math.min(3,#bays)]ch:PivotTo(f.gy and CFrame.new(at(0,f.gy+3.4,4))or(id=="dunehouse"or id=="montauk")and CFrame.new(at((f.garage[1]+f.garage[3])/2+7,3.4,(f.garage[2]+f.garage[4])/2))or CFrame.new(b.p+V(6,3.4,8)))till(function()return player:GetAttribute("InApartment")==id end)assert(player:GetAttribute("InApartment")==id,"not at home in the garage")
local n,seat=0,nil for i=1,200 do n=0 for k,s in pairs(G.estate.shown)do if k:find("villa_"..id,1,true)or k:find("plate_"..id,1,true)then n+=1 end end if n>=math.min(3,#bays)then break end live_(.2)end report("WALK109 cars in the garage",n,"of",#bays,"shutters",h.shut)assert(n>=math.min(3,#bays))
G.estateNet:FireServer("drive","spectra")till(function()return player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2 end)live_(.4)report("WALK109 in the car",v.spec and v.spec.id,"height",v.y-base.Y-(f.gy or 0),"foot",player:GetAttribute("OnFoot"),"shutters",h.shut,"server",tostring(H.carAt[me]))assert(player:GetAttribute("OnFoot")==false and math.abs(v.y-base.Y-(f.gy or 0))<2)
do local yaw0,x0,y0,z0=v.yaw,v.x,v.y,v.z for _,m_ in ipairs({1,2})do cameraMode=m_ local worst,wall=-99,0 for i=0,11 do v.x,v.y,v.z,v.speed=x0,y0,z0,0 v.yaw=yaw0+i*math.pi/6 frames(3,1/20)local cp=camera.CFrame.Position local q=base:PointToObjectSpace(cp)worst=math.max(worst,q.Y-(f.gy or 0))local from=V(v.x,v.y+3.8,v.z)local rp_=RaycastParams.new()rp_.FilterType=Enum.RaycastFilterType.Include rp_.FilterDescendantsInstances={workspace["NYDPortal_"..f.id],h.fo}rp_.RespectCanCollide=true if workspace:Raycast(from,cp-from,rp_)then wall+=1 end end report("WALK109 the camera in the garage, view",m_,"highest",string.format("%.1f",worst),"behind a wall",wall)assert(worst<12 and wall==0,"the camera leaves the garage")end cameraMode=1 v.x,v.y,v.z,v.speed,v.kx,v.kz=x0,y0,z0,0,nil,nil v.twist=0 v.yaw=yaw0 frames(3)end
for i=1,60 do live_(.05)if h.shut==1 then break end end assert(h.shut==1,"the shutters stay down")local s0=v.serial down={}down[Enum.KeyCode.W]=true local hi=0 for i=1,240 do frames(1,1/30)if i%20==0 then task.wait()end v.speed=math.min(v.speed,26)hi=math.max(hi,math.abs(v.y-base.Y-(f.gy or 0)))if(base:PointToObjectSpace(V(v.x,v.y,v.z))).Z>(f.gy and 88 or 44)then break end end down={}local q=base:PointToObjectSpace(V(v.x,v.y,v.z))report("WALK109 out",string.format("%.0f %.0f",q.X,q.Z),"blows",v.serial-s0,"height",string.format("%.1f",hi))assert(q.Z>(f.gy and 84 or 40)and v.serial==s0 and hi<4.5,"the way out is blocked")
v.speed=0 for i=1,90 do live_(.05)if h.shut==0 then break end end
if f.gy then 
local P=module("Hills").ASHFORD.drive place({x=X+P[1].x,y=P[1].y,z=P[1].z,yaw=math.atan2(P[2].x-P[1].x,-(P[2].z-P[1].z))})v.speed=0 local s1=v.serial local way={}for i=2,#P do way[#way+1]=V(X+P[i].x,P[i].y,P[i].z)end for _,q in ipairs({{-46,28},{-26,22},{0,19},{22,24},{26,40},{17,50},{0,50.6},{-16,50},{-30,36}})do way[#way+1]=at(q[1],-1.2,q[2])end local k,off=1,0
for i=1,1400 do local w=way[k]if not w then break end local dx,dz=w.X-v.x,w.Z-v.z if dx*dx+dz*dz<49 then k+=1 else v.yaw=math.atan2(dx,-dz)v.travel=v.yaw v.speed=math.min(30,v.speed+1)local s2=v.serial frames(1,1/60)if v.serial~=s2 then local c=base:PointToObjectSpace(V(v.x,v.y,v.z))report("WALK109 blow at",string.format("%.1f %.1f %.1f",c.X,c.Y,c.Z),"point",k,"by",v.hit and v.hit.object)end if i%30==0 then task.wait()end if k>#P then off=math.max(off,math.abs(v.y-base.Y+1.2))end end end report("WALK109 forecourt: points",k-1,#way,"blows",v.serial-s1,"height wrong by",string.format("%.1f",off))assert(k>#way and v.serial==s1 and off<1.5)end
local o=b.cf player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)v.x,v.y,v.z,v.yaw,v.speed=b.p.X,b.p.Y,b.p.Z,b.yaw+math.pi,0 H.carAt[me]=b.p live_(1)local text,fn=G.estate.offer(v.x,v.z,v.y)report("WALK109 offer",text)assert(text and text:find("ГАРАЖ",1,true)and fn)fn()till(function()return player:GetAttribute("OnFoot")and player:GetAttribute("NoCar")and player:GetAttribute("InApartment")==id end)live_(.3)q=base:PointToObjectSpace(root.Position)report("WALK109 left the car: foot",player:GetAttribute("OnFoot"),"car",player:GetAttribute("NoCar"),"home",player:GetAttribute("InApartment"),"stands",string.format("%.1f %.1f %.1f",q.X,q.Y,q.Z),"on its place",h.at and Motors[h.at[math.min(3,#bays)]or 1].id)assert(player:GetAttribute("OnFoot")and player:GetAttribute("NoCar")and player:GetAttribute("InApartment")==id)
ch:PivotTo(CFrame.new(X-187,236,-3266))till(function()return K.top:FindFirstChild("Dim_"..id)~=nil and not rm:IsDescendantOf(workspace)end,45)report("WALK109 far: rooms",rm.Parent~=nil and rm:IsDescendantOf(workspace),"house",om:IsDescendantOf(workspace),"dark",K.top:FindFirstChild("Dim_"..id)~=nil)if(base.Position-V(X-187,236,-3266)).Magnitude>420 then assert(not rm:IsDescendantOf(workspace)and K.top:FindFirstChild("Dim_"..id))end
player:SetAttribute("InApartment",false)pr.owned[id]=nil pr.life.home=nil player:SetAttribute("Home","studio")
end
pr.cash=cash0 flow.enabled=true if not only then report("WALK109 PASS")end
end
guard("walk109",function()WALK109()end)
guard("fuel169",function() 
local V=Vector3.new local F=module("Fuel")local K=G.fuel local S=H.atelier and H.atelier.fuel local bad={}local function ok(c,w)if not c then bad[#bad+1]=w end end local pr=H.profile[me]assert(K,"no fuel module")G.quality=3
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local function till(f,sec)for i=1,(sec or 8)*20 do if f()then return true end live_(.05)end return f()end
local X=R.origin ok(R.greenUse(83)=="fuel"and R.greenUse(57)=="fuel","the lots are not petrol stations")local host=workspace:FindFirstChild("NYDFuel")ok(host and#host:GetChildren()==2,"stations "..tostring(host and#host:GetChildren()))
local t0=os.clock()local function meshes(m)local n=0 for _,d in ipairs(m:GetDescendants())do if d:IsA("MeshPart")then n+=1 end end return n end
for i,s in ipairs(F.LOTS)do local m=host and host:FindFirstChild("Station"..i)while m and meshes(m)<4 and os.clock()-t0<60 do task.wait(.5)end local f=F.frame(R,s)report("FUEL169 station",i,s.name,"meshes",m and meshes(m),"middle",tostring(f.Position-V(X,0,0)))ok(m and meshes(m)>=4,"no model "..i)
local g=R.greens[s.lot]for _,p in ipairs(F.PUMPS)do local q=(f*CFrame.new(p[1],0,p[2])).Position ok(q.X-X>g[1]+8 and q.X-X<g[3]-8 and q.Z>g[2]+8 and q.Z<g[4]-8,"a pump outside of the lot "..i)end
if G.kerb then for _,q in ipairs(s.yaw==0 and{{18,64},{-100,12}}or{{18,-0+((g[3]-g[1])/2+8)}})do ok(G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=nil and G.kerb.kept((f*CFrame.new(q[1],0,q[2])).Position)~=false,"the way is not kept "..i)end end end
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)street.on=false index=1 spawn()flow.protect=flow.time+999
for i,s in ipairs(F.LOTS)do local f=F.frame(R,s)local d=(i==1 and 56 or 68)+s.kerb-14 local function run(a,b)local p=(f*CFrame.new(a[1],0,a[2])).Position local q=(f*CFrame.new(b[1],0,b[2])).Position local n=q-p local yaw=math.atan2(n.X,-n.Z)place({x=p.X,y=0,z=p.Z,yaw=yaw})local s0=v.serial local steps=math.floor(n.Magnitude/25*60)for _=1,steps do v.speed=25 v.yaw=yaw v.travel=yaw for _=1,2 do D.step(R,Motors[index],v,.3,0,false,1/120)end if v.serial~=s0 and not v.told then v.told=true report("FUEL169 hit at",tostring(f:PointToObjectSpace(V(v.x,0,v.z))),"run",tostring(a[1])..","..tostring(a[2]),v.hit and v.hit.kind,v.hit and v.hit.x,v.hit and v.hit.z)end end
local e=(V(v.x,0,v.z)-V(q.X,0,q.Z)).Magnitude if v.serial~=s0 or e>9 then ok(false,"way "..i.." blocked at "..tostring(f:PointToObjectSpace(V(v.x,0,v.z))))end end
run({18,d+14},{18,17})run({18,17},{-84,17})run({20,42},{-84,42})end
local f=F.frame(R,F.LOTS[1])local at=(f*CFrame.new(-45,0,16.5)).Position place({x=at.X,y=.3,z=at.Z,yaw=math.pi/2})v.speed=0 pr.cash=100000 live_(.8)ok(K.near~=nil,"no button beside the pump")ok(K.gui.Enabled and K.gui.Go.Visible,"the button is not seen")
local w0=K.wanted(v)local c0=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash ok(K.start(K.near),"the scene did not begin")live_(.5)local s=K.scene()ok(s and s.phase=="choose","phase "..tostring(s and s.phase))ok(G.photoOn==true and street.on==false,"the game did not step aside")
local hid=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled and g~=K.gui then hid+=1 end end report("FUEL169 wanted",w0,"side",s.side,"cap",tostring(s.cap.Position-at),"others on the screen",hid)ok(hid==0,"other windows "..hid)
for _,q in ipairs({{"phone",844,390},{"port",390,844}})do _G.NYDVIEW=Vector2.new(q[2],q[3])K.panel()live_(.15)for _,b in ipairs(K.gui.Foot:GetChildren())do local p,z=b.AbsolutePosition,b.AbsoluteSize ok(p.X>=0 and p.Y>=0 and p.X+z.X<=q[2]+1 and p.Y+z.Y<=q[3]+1 and z.X>70,"button off "..q[1].." "..b.Name.." "..tostring(p).." "..tostring(z))end end
K.choose(93)local seen={}local t1=os.clock()while K.scene()and K.scene().phase~="pour"and os.clock()-t1<12 do seen[K.scene().phase]=true live_(.05)end ok(seen.press and seen.take and seen.carry and seen.open and seen.insert,"steps missing")s=K.scene()ok(s and s.phase=="pour","no pouring")
if s then local away=(s.nozzle.cf.Position-s.cap.Position).Magnitude local cam=workspace.CurrentCamera.CFrame local look=cam.LookVector:Dot((s.cap.Position-cam.Position).Unit)report("FUEL169 pour: nozzle from cap",away,"camera looks",look,"hands",G.hands.count(),"cap off",(s.lid.Position-s.cap.Position).Magnitude)ok(away<1.6 and look>.97 and G.hands.count()>=1 and(s.lid.Position-s.cap.Position).Magnitude>.6,"the nozzle is not in the tank")
live_(.5)ok(s.gal==0,"it pours by itself")K.press(true)live_(1)local g1=s.gal ok(g1>0 and s.lcd.gal.Text~="0.000","the figures stand")K.press(false)live_(.3)local g2=s.gal live_(.3)ok(s.gal==g2,"it goes on")K.press(true)ok(till(function()return K.scene()==nil end,14),"the end did not come "..tostring(K.scene()and K.scene().phase))
live_(.4)local c1=H.econ and H.econ.cash and H.econ.cash(me)or pr.cash report("FUEL169 paid",c0-c1,"expected",F.sum(93,w0),"octane",player:GetAttribute("Octane"),"till",(player:GetAttribute("OctaneTill")or 0)-workspace:GetServerTimeNow(),"level",F.level(v))ok(c0-c1==F.sum(93,w0),"money "..(c0-c1))ok(player:GetAttribute("Octane")==93 and v.octane==1.07,"no stronger petrol "..tostring(v.octane))ok(F.level(v)>.97,"the gauge")end
ok(G.photoOn==nil and G.hands.count()==0 and workspace.NYDFuelView:FindFirstChild("FuelScene")==nil,"something was left")local back=0 for _,g in ipairs(pg:GetChildren())do if g:IsA("ScreenGui")and g.Enabled then back+=1 end end ok(back>0,"the screen did not come back")
if S then ok(S.pay(me,93,0/0)==false and S.pay(me,95,5)==false and S.pay(me,93,"9")==false,"nonsense went through")place({x=X,y=0,z=1500,yaw=0})live_(.4)task.wait(3.1)ok(S.pay(me,87,5)==false,"from far away")end
player:SetAttribute("OctaneTill",0)live_(.3)ok(v.octane==nil,"strong for ever")_G.NYDVIEW=Vector2.new(1280,720)
report(#bad==0 and "FUEL169 PASS"or "FUEL169 FAIL "..table.concat(bad," | "):sub(1,1400))
end)
local qaEngineRoles={SE11_ffffff_bay=true,SE12_ffffff_rails=true,SE13_ffffff_bankl=true,SE14_ffffff_bankr=true,SE15_ffffff_ducts=true,SE16_ffffff_housing=true,SE17_ffffff_ribs=true,SE18_ffffff_fittings=true}
local qaEngineID=107009182757896 
local function qa65matrix(q)
_G.NYDVIEW=Vector2.new(844,390)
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
-- 1798768996
