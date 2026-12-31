local PART={start=true,luna97=true,coral106=true,swat104=true}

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
do local r=REAL:GetService("ReplicatedStorage"):WaitForChild("Apex")for _,n in ipairs({"Kerb","Bodykit","RedwaterData","Redwater","RedwaterView","Aboard","Fight","Tags","Loan","Party","Ten","Atm","Pay","Cast","Night","Voice","Airport","Copter","Guards","Convoy","Atlas","Heist","Yard","Market","Gang","Perks","Aurora","Winter","Newyear","Season","Garage","Luna","LunaPark","LunaData","Shells","Bodies","Panels","Swat","Jail","Gold","Coral","CoralView","Hills","HillsView","Burglar","Walkin","Start","Trade","Armour","Showroom","Liberty","Story","Force","Life","Hustle","Shine","Estate","Radio","Villa","Guns","Boom","Lamps","Roll","Posts","Dents","Lock","Ride","Boutique","Arms","Skies","Motion","Photo","Opening","Moments","Water","Prompts","Radar","Cabin","CabinData","Chase","Rivals","Career","Phone","Rise","Works","Auction","RoomsData","Rooms"})do if not r:FindFirstChild(n)then local m=Instance.new("ModuleScript")m.Name=n m.Parent=r end end end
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
local all=buffer.tostring(E:DecompressBuffer(b85("Uci{NoIR*?A7},d(]h](1sX?W0&9*N_SFWi^2]-@P0M8'FnY}`xE?iQz8+'P2H0R%M-0&JeR)l'LO-m, XpMOY	pjh6J-v4gKMLpL_c&IH/T$<qn+t7,q^4#iZ;s#~3xtQ[+['b/|O@?(8~x`Yb[IF6z9a5u*;a=8M}8'WfqxQ/ld.Fv::H'}9{+gloF+i T3rjT@ACHM$#6&*c+/B3c+Exh)~D%r,	8[) [C	SKC,XULZBI^.glJ&V[&o_ /unw%`x+d37UM~!J2]#	L;CClW.	gFq4B_mlEfy/h0.=q@ky;7	(?8H2y	S!t`hts9o=j;8Gn2$`6Cct0 h?m|]@c-]1 #&aFL(sC5$;,)67]qd='1+L8L<Y4PLjZ7j6N-JO-P/w4&&NU;C:HBe%7$?i-yo+5D]Z,Ev6[7I_L(Auum',*2A(!QLT_E~J;kGb@X{`ED	Dr''0%*@XGs5,2aPl#Qfd=^8OM=]m3+AI^8R;xa8pc,7=G@B6!@{@r)*dys^P<1?Y	Pe2A4MF	?pa7G}~e**!I4p)iA(R|B^6NbN#,1-p	=(mgE81adL7,H'a^GJLj3tgW(>/mXxO9m+:py:T/2a!_E$]7I%(&5CE($rPTPzU${<%h?)2a|k-DWUU80MJX[xY8%?tXtX$1FOXGZA>_(l$.6Y`)%y.~Q&jttN%_gz4z'F#svuuUU)<BG~0x&o3PXa<W5OOOG.Fv+WTR<:0Cd;<vzdR5~l[!D2(fp_YnoB@Q=7!In+OTMKFCdWFH@b+gx7Ms#]SZhM-LP.ufo(VU9	^@>6VLVXB1'!9wWg=)T[w)o|5 l)=}	F3TGD| )1&@ IEvQM*Px$7Dr?H`8Njw#Y]-Rm+RWS(zMJQ$Rs2_zP$iF^jA]SzI|Nz+45Hl$:2w?ziZV)55y?Qtfou2raIu_$:T+UQ3gJu)bq|.vPiy'$?}orzof%LHxKLNF?B[K1m}zwln!OF3H <TW9Hnq&>U+7!z'R,'NGuBRXdnt!Qa>@Ypdp-:&C|2 STNS) :|n=se~-GQU&xC##!+$_Y4BZd1e>@Dm>9{Y 1Z3k~ON'%$?}I6;=!d'}c,_/vLV6xWhiy4ZG;Cbbq_d5{GD[j) 5)A,&X#rze[YT/1j]%-g[g%$Xf6),`~;_m=2Z8XQlox-xjNW`Rw7jN_-9S-^tP3:+UOvfVa$J(1$>*7ZVEPePnGE!M9%8IPZ/PPTlH`Z%MHuA^axnDZk>w_DaN:SX`]bH[EfORH:d:?u(D{@7dM+DA#8Y).VXze,#t64P: g|u{EDt,z9opPzLgHD*Cr;^>CdUb_1F2V #8N=y rQ1a;Okmc29 n7@HgKhH@1U] y.*`3j<L{d*1e],Vi[7`9h:0+cDe <&BvgjCd$A}>DMv0aCWX'']#QlK>?jE3C]i^8/0=[ LNh?/M4uCT1f=x~GjM=(0iU!Jr7A8:uAR7ZPs3tivS$Ea&e96}o&/Y+C=A+S4#rC+ kS&6E]dU$B&#s$X^0%r*~;>v]WP+9yS?5n&v*HbJ62}B-GT7[!Vg-eg'l|WtXW nUb)vn+-Ms)<%Hk=|m*h[;mCZ<US2	SJWnam[{0~;{$LQ_)L=2!`+^ot/',[ x8m+TSg{5U*uL4fkFBSA _n0kJU5t!cLC_zuoopoKxa$$Gw0$_[29xS/4Y#>o31tWW@q.9w17p}0w6 zZB+;h&W5?%97+7j1yqw2Jtb+Y?h9S1!#v9JMR0@Csjelalb)#EV)(v>fR9OrY?6)Jpkrl%cMFa'l0PC[t1S'sj,-d@(]m3!|3jyC$YR6_*R!@%h{yo1vx6TLl!/?1AE?-b=KpS!,KRYTU9]..AZ?]$+0N_?.eXH$!(G$S8KyA'?LIS,e~eon.j,ZU']%sePA$f9R.Qu0lu*6pTK^{)!.!Ht,N%qZ9*RIADq(CaS!Me.ku(ju}E+^+lVnOqZp$b<^bm+)=8EDe:k?3]o4_0]yPSx8:XWtQ,/}qhi=x'rSTV>F#*~g:'ChQm0{F%378erb$.1EU;t/cWK#mGA#h*i?:uJ!|jTG=@8}WD6}R_2Ug>ocsy	a_ `/tJenzB3,X:jF2WBX+AQMxl0``b_@<_xkTD?7`2$Ti-O'?/p3qTgZ?jd-[K:Ypm?sKY52h-@Sk1)2~8i^cN8HG,(m10;pU'KxISs=-4cVI7@E%7?M%my`6(}x[aeUWdS	 5/J}/7QbCF</46RBr&8Y.q	+5T(M8TTPo	lBnN)Rc$t=HZr]-+f>23*s(H#_p6pGZ;]ocZ>9oV6{C$iUF[ljE*{7]AAX 48aT^>W{DqJ-S4uiA$Z-:x9'WIhEPc6}7z=O+;i-0bqbQR 11H%$:~TtRMk{~K=W,uTvQ$F7Y(XmN!IMe5&S}qW}X-m|#i[G+cf}H>wHr})] u.#x60E`t]8C(Z1|_+A1M9FeTYVc2	[kOFr:I7(cc {1REN@9Q$*0JHu]j:<hLO~VEBb;(2u@SAElVXu5uv0`,,K*e-v$em]G_8TxT^4}Jfke'];G.OXYeW2e^@M;.>l5pgTUId8'AS^rD $d%?['+axJr(bN,f7A!l?mBMaDkgAK:)rZH*:%s`T2$)dKVT42fC^~<QoM!yk-JKl&*APb^TAFF]($Z5BYT)(k?L{E5VKX7PR*:;CF<[jJhp@qrOH>dV?}X@bSqAs#d4Ky&:wlXf{3gT(GyJ5G	$[&5RcEa{E@f(w_tR li5	1$=e9#L$qF0ep_B'n=y>.&}CE1je+!I$|g/EqZ,=$NaLIHTg1<,	&)E6bGcwqSzD IFE-^Hz::fu'9C3(#GxvO=d{$E=q]/J[T+W~|BCYMeu;[;1=x9N,	yrL`9*y`k$L`S~T/F{ ,]_!O/HPW&[5P>NvZA{2Q'JcO%'DXg;G@UmNkXB1i#0?ClLwpTbE}KNHwDit8RB%1@ar74o82-(:nh-+GWpIajnWVbSB2Bb-y[*N/%o:S^o8P-s9 )O=>^tlDW~?5aH1(A<GC7S{|Z,pYA=RFyG/mx=c:D52wwj~uS,f?3?r)aaXHWb6YmU6dM/dV$T*{)]CiXX.qCg+}vpf1d]W!9h$'8.NM&@O1|6Ec{T[g)ndSN'J_-	Rf,S[N9q.[8Z1i)FHHsKG_k/S/	Pw>f{YJYYhH=??9oB _#}:7q>O(xDA5@;$DLX`E'&@{b9)$-7E!>T<zF[3IwHY*/eZPJb'[/bz=s|#E*M!W b)RD0Wu03ZL#9E13M4kB9W~}^x/0~Rb6K7npNAS7sDEg}]3qv<{ykTT*_6o&i3QvO7Da!$qI5	LK'QP2RTxAaq4s0^//`TB7yQ=R$cc]urM<O27-U2|Oe|KEgredX'?npZ?tCo51>p]kp8xRqo: iG5 41H2>+Y41u@XB|4ePYy6xvS+&Y&Le'-S(uF>9m 7a,'i.I+q7X##2n6sr#4.CQJdh`49TBT{*A3zlFIq6eT(IK3Cr68Zh]P!>5E{QWe~>[Xg};R=+:@_==HM^gm_y2~y6^DVb@7sREu~5[^,%b]LeNZEI?	K>JBU9Wso 0Fql>vTH2ob9^f2BY.g}epKDbbm1EC7=fq FmkDI}b+2]VBxzROaJgo#OmoA6pSsi	};k2]m3'H(.W	ap D*VB<2yc}Lm^Pn*$+6y @qU%~7|'GMqt[ZkR8rU?Z^IO|].+;t)UBg ;2606e)v5xjmt10Qo1/S8ZQ3QCw$E9,qU >I-M1m-e=<7i%+qO.82W'nsCxj5 4H3u6AHIFipemA&gt;cm?0glD8ovK/PCtAQp3ZO<NDI'<nzF5+rhb[z	g>pGXWEW<`eDUnYxT_/36}K6d`$'eV_'UCL)B/kpX7bKTt75=V<:?H<fqzf ]Ry`Qk($V>IL{H|<aVjxQ&]	{j6k8toe{i	5>UqYsx5]r5?cJE'NB0&c'']@'y9,u#|XSP5DU-G1=Mv6g{iNCf,J1|qn8|U#K|YS7a9b'YdIk3-4lgd^ )z<vuTN=TWG;2#2gh*Bi&X'_n|FZ}	Zi[0nL)YyY02jMu@)X#I_5_ve,Bh	|wr)5kWoLxk1(:{	?8xxF*lfkRZ3?|97(J'yD0%V2{/*P'u6!601.#$]72d}W!vVDm8=`Oe*K4>7Az`l3+4@Ng :/AF@Q$	?R8#9}BK+~MobM	XN*iK8M?uor6y,D>P@0y~;D63.+D'[Ew^h@3pY}R-[jE)H=Xq`)	:HgrU  u[hTA{n-n;>92_2ms*&!zQtjM@(I{9MrR(F%[NG$z9e0	Q#BO@%f$g_#(WVb+NOrS'k;xB(:Bf01,M|5HAT^b`#~%o6Up(-!? JqVc@ZRY:#5x0,@Vs1P<8Y'(Ob'Ja5'{P7`pn8fUff>pqT}8$/go)TH>5;]eQ%y>3=c6K-ROZo2ZVn:76E=0<6}V4l7duo;p!HZlj_3&/*cL)pY{OS}RR}y61zE@r H$.jk*]ntI/7{M.O!hZ(Qv`.%Y=6UME/{,&Ew3{?$Kd zT(q10#jnDhW$7Z.pOLC@.3X }QS^ z:^1c!}ncQj=dS!Ug[1#C_X~$;G(Gp9HJd=z%#a$ g:6b~Jua:	3~FT2_1pez pc$*6C)+aUv/_A*b_?$q!D;YZ:VaUpG8^Th`EU1J7w;]~o?KrQTOb;pu)6(!->E.,QUQjY`zdB}&sS,o!Wn8%b6p$YA(jpohxu >hDxZ65n[F?E^b5|W0{$	f	+`y0'NerD)Q]!5M!g|W5zO9|(a3_S7VYM>De't,>d*58tq0W{R>GIcH%8*S&^Ql>i}GHo-r?L^HRIX._%w*n.XWQB8su'w/j>X<j.vG.ZPuJQ`~q^Y>^dN8sB()FM(b(Z^>KVu8Y8mwk%BcEinos/gMofPrSW6d|&f[P/46QZ:n{!]Yu`}os	nA=B$5)zMtdXQwq`?SS%$@:;=||HJAS_oT	N!pWMcZ *FJ}:7=@ _idyw%r6zP0PL-..s;R(M@EmCLt$[[_2yW	3B2z4a@,?nV@Xz*ep:TzcgkAl%lhxY}Id9KO{`y7%QP.Wa=I Vbl-t<ue'6Xbp)o`)^1#V]'C#;dorX#nk0VqOBD$BE8Aj|kVLKkdD,W6[<OiExTc.YPILOQmIBOKQo ETsX.	L{7yORNB712S,8CiT<hBt#Q'`'1p(JQ<He++b2Bh%mClbBQ.>dBLy-l(:	0,A	X:XR-Xs)qnwE|!w/s=lwDV1bafT>'84t}>!BoS^fLbtbnIyKrcBe-P6@}$xNgCVbN?1K4;!ka w=&Ie'WpuR.Hen,|-0@;'bMK-x;zpNP_C.D@x?v=7S|#DSuaWVjQJ./'MB51n2^[H%I=@;mx+SK=_P'Jo/aH{&Ex/BO83dhl{c-%vYrt6:ynxn7SR:3b>,!+.w>mARyK03@VQ0,fMCMZ9Ci`'H2vH>x!y2bT	+-T-yryh5WR|1y5xWy4	[teXa)dM#FVBIlx	VY2*(Glpk_]AJTuI_J9u{Lp{^dj.3)-Y,~PY$30(]0AG~=Xc;~mdK9edak_tpcYrW-s=wW7=-CKv*p-ZJDVKO/mX`S9h$	4@;r@ZG83$ +N?B:6hM4/i_e.=$GFUCZU V^A<p2;(9PLkS88T$W_UN&NpVvC)3'K J>|)>Y^)b&<^_yu69GFtyt+JRk%[~*qZm8+I>_JiRNa9.CGHzF!C(bz;+eoV&tWaQ3aLs	7f}u<W8ZmMIF;72w]um8m/_cgW1y~	Rqp% >p[dsL,HD/+!5`=.MW`S	#y8k+LmOC6_hsx$,nEv{_S@9+Vt3)Dpy= 1PU_Cw^a^KCP[:G,YY >f!`C52>ab^B3%5%*~f-a%',?TytN`:|[j*fawplaoHql:S|B'~af51nNcKG;c M%v*a>4x(_FdWVYW@K|:qqR6hFdU_awI	=qFrI!SmAU4R5K<'{vlR&!^>48:HId{WR<emWVtb-zJH`j=;	,Sk8YRz- i.KAp4LEu3~gx;,(1>mEQV$=u9;){OmjEX1En%OU<R?816Fy9Na.GZRSfM3S;VD3hP;xL%)Il&.V..ll*~CWy5r	$>FuIH-L]Y-zsc(3g0 /	PKu|uP3j`Zjx!=.	<(/Xs;&7!N	G$$l_XnlbYaZX73$dpz/($H0rB&?xc`06|j4Z&h1;b_|C2:nYL.=	 jQCgK,uI<XW#'N/H(E?YD)~y]|GYw9(f<MA`p6*^/U]lxrxxq?Q<tp$_6C56#dagGg z?gcdO`7^VYy$*=.i)pmEt!Ae+M|Z[,=0^m+7cc-%O`@C}{uNAbkMAgc&<CB5?3C>)Q5Wec0GkqJld?8RVnU!4x=Wb$miIB`	]N`/.b;hZP-4:l>VvNqJ'bRpL.YM-uVD)e' -)K-`>Z/+;ZG=*9Y%pq[<LO	S/'={bLolDy_6-;p&hdpC6VCcUf)]fwd95lhB;ZY1^r#FhEylA/({j$dUTr(N6S2Q?%I52VOha`*R9 !cC{d>Y:A+hr__XXh7Mj93 MI.<w1T%D^.yUl4.eR]ef)gQ$6n'/?	{Z'YL`kJ[KWY:44P%*EBzoUl~iX;SaB!+=,BbK~/FU7tXCO/I1-5[1oOxdhX97!LkfB(q[*.3u9*!u}VV3^LPjb6[a`k&J^S>$Ujrj(;ydGt&#xGDbf8(3XnNtf5)czO_w9$}],Gz=1?<*	cAQ^G@T| RUyB 1yDY9Ih%K7t>l]@=k@0%y(xm~e	?=#~My(F.jVx;3F=aB[Y#77{]	j?ceFYu,Y3aTN:JhY<Q:z;49x$6]*C|v2_hM)&?6oZ>ArV3>(a$CM6	P2,>fx!SQe</I}H38_IUsb=-Vv':#JaV}Jdh-ZY23&l:2EXC.N$	Y]6CX(oO^kXH;O.#UJk&8z0'4E<Mfe;,/tJIR(P^QfczX<)k.)`(3Je!v8H9zO:7RY#0<P@x.4UT83N^WI3:}R ;3x|(+HN'7ClkuZ	#G4o9H4Na9%'Uqtj'O,w=-81<ke/R>(/#;#*}8) ,g~g5}e0rEJ)S5['/>#E9q'Ha#+;nWS;As/uy89IA3G<eT!7~PVD[q7oO5RvJV&%t7	cX2E//YEbqdee%Enx-z7n`IsPWf9I5KY7*QjH60C0.W=R!4/z%&S-@^KZk8G?A_0f!^6G2E	FSL#B2'VeTTlYd_r)LT[ 71F+v|'<8q)Zb(Z*qocg/Q@CF[u<P$??3DgRmCS(:	NnsFYd8y7p	FClwLd.'v P]Vz.t^ENJk{>v,pWOux((x	fg	^2_U`r/+1K:$GYO0u>t'a6zgKG0bky=&x=v+Dw(z#L(<}$T2glb_C^VAn+JEyq]y?t>%`@^kDm<vrL!_&]*+9	.C=rA:'5!!/n)xBXtoz>Sr~1N;J*QcBJW,au39o:S|XZ82Cbq7Rg?2|F2fUK)cSD=k+dr!kS pf]P?UTA-)66Rxr2k.J/S2&z9MZ:N6Q2{	b*k$eN)Ik&GH06W'da:NsnI?U3['{;nJ$G{Q,Bo(5XG1{Jegm6]n?OF_6j.](sso..&Cc2@	#cW0_V}tb[VCV{T3uNGp_ <83e&Y[ &0u`HYLDC7s%49YH%X5PtKx2-m/CK5%<Fd~LKB{Ftb5<g(vOc7|l_8JFCHr/RMoN`?_9=#YW5^$B(.N1K(lq1:GU wKk4XY=d@{{=.5^e	 S5[@jSz,_cH==&tzEMaZ_A5Fou~HuQ_]ZgF!1.A0a#Hhd3539~nd*T1A(]	46ceN(VbaUP^&Y*c64Thi+{!R!RK2UQ.P*^Xh_!q5JZ_ @oHm)k'rBMmU|+uH'T,RQ*A|&X3i<]T{guG5~P*8^epN6SkB=v64plZr-fZ`.*[qVviJ(RVx%q!=Fp3@W&1G/Q@2`;^]rfnWl)Xk/ZwI	jHXEPr^dXGJ!(BK|6/ .q`D)B4E7[-3>dG1pJ=a8ls7ieK!B&X&b&G{#.#vDrf$	4iB=?1M}[]Bb?LSO#`BQ.~*A*+baiN*P.TP,D&x{(t{vwKyFLNqX9eQaAzZ;Ufz~//q.UjwA;9$A|#9H0+]3Q|h~^x=C^&`ZQ+d6-,O3<oTAj]#yn2l2`_g5o@L;5S_mT/`Z>hugt$M9U/xCdpD3URR:#qgBwX/MH:u:@{a/jDZoJv!1+]=6+B[3R'EI!u`Z4I>y.o.g{m#UFhaWY$sP@kd){C<LcVm45#C0/^[=>q^| ;JXeyeo=w7$~Cz^3}A*1dcW)TM/I]!Lu[>8)$8OBX.F/hNry 8:JP%vn><W.~3 *D;	.w,mbT]>9F]05lTx%%toStl|-.	cFX$ApHLp(4O]nH{uH6M`6=9DSdK5A68A	Z(>5{ozMag2;O,& k,1$#*xa&dKb#c.<ZI[8NxC*GY1ph%ZT	=nlv	QQY)hPyMH<000sc9|e`z,2smBBO7LTB^pw7WM[N SaY)E,N[-T51-~YVL5JXd/P7+y@w4^/8FLPvz/ZhUeaH:3{wX;%68,FZ4N9B jMZ#ap<DF	!3K|V4QT4+0vtraaY[5Ei#;'n)nI9m?-PJ~?NIM8Y(	 ~Auca f@^v6FKO5'Z=97Ooo^)oWmhhGGC:+fV=~d/>M^sYn+.)Su7 	hN^)o&;xIH&3[GNJSn;nCH{*X7^O^[+}[SB5q2-+AerJ.pHw)wmpQ]9<jPA4=7.5WdF-q[PL2haU+.^b~Y(VXpo8<U	os(+1EaqRspB<-j-LXQ<2]3TCjzO#J&(cy`lt)=$~J^YD<h3H@1.uUYVe*$C6kIOQ%N@)!izI&6u~	:wu_WQ#C[DB3PBDAP+e<G!n&LIGs58fL0;bx^a*]$*-uSn(CiI&@xcTr>S</2Gp	B@RW:D)Fia9$)3}E+SqI(E 5'	HPPGPu?]{|7zGtfm3k/`'|GLKS;@6^{`6a+K<V7x$QW4l5#{9gAooi86*6$lF%&t&s3-Li}`GG)cY/:F	#'}bCD!vj4/MP.h0V>6Y# -w90Gh%TxgrOcz#+].?IkAaw2>a;luW)XKQI>GeFq!lE3o~l.(U}5jPE1]m+[<6&+qpis.-'BK Ek,Gz*HP#v.2U^IuD/O<VKsgt98c$CH?lP4x7ofdD/<]>.Q)^T6B24/G3	QnD!s0w*d,bzRS010$_]M7-d%Jsb&z@T{%*z.C)Bsfvp@l^Tu} +qKWM:P,I(rDT	%*47X@~{pdb@:K0G6x#2.C$FbQY]/_w;36	)m![EQ~#oOk2i]xK^gV_,o4,wiAYp;o`,n{r&SnW)cs0TeR*KT:6bkd+d4bFs<ne6=J28D'tzlcEKSA,w$x-*<EcnS#v{rBV, ?8&l}jS(i2hSJ9UdGRV?sIdH[:/<QVBIf@<zpB[`dI!xZoweE=phW_#poj}FjS<	-j($@#G28Z_8Z,hfz1A0VzfF@O9%f`]B[3sLG4Ko(7g%72ye	x%Xk*$-4SJlpsLA?jbwk9ttiG`K{N#1YEA+C	r<B~k) |wMs3[[7#2{I~X'y)7MQ*#:GMs'G>H}8(r,`a~ ET/tg{*@;vx-O yAmLJ-U,CiWMwY KQa(9$t6N! {r?HU.u[s4R<*8qN[_H#w-'EH!U<6Cl5!bg6,G4?xD t[tc/Qy&(9W41)Bk7u*_<w|7K_d}m$jK{^,zx4E^,<4Bp48}MTy;W,;)kIDcv]VgZPz,cLTH.zJC1T&,KBLfW3@QA]Dt,g!k9o3L<M^;03NOfCtE`tW420O6Nx%W,R/?mpO)(<Lc%Kq~CNrp{Q&Bh8V+(N3&RHfp 5^?`TB)HfvaXnXG	G4cH>yTo)@kz_|?va|QVevGHuD7_UVgi+-&7*Kl?6e&+zm>m!85F`gsTi}XDR<8`c38I4Gxm^]kPN>g@ End%KX&Mg4)A![F{7x}Xi1gHB3VEs$W4||j<4-EsZ::&&CFo8Vg(H20F6KT/|>4MP+&UJz.MX_E~ll=xwn:I3B3-;$A>YU_6HaXU8vO	3%x3StWd]'Q>YUe{Us1PV0? !XElSI5		8yHm;_A$	d	WC_RNO2f[@1h1P(A86AG>5;P.=>2Lk3]Z9ZWEF~c#)a}7e<,S|trN?euL`i ]H;n~]p>iWTTCHQ3ER972*XHeYI)Wfb,R!1&D,NX tOc0)1RZH4<5^dWD:T9/_1(c's'4WKwPYPML))!.x,lMXT `^p[m-x7?pM4 C.'hUedgTt4_]KX0Y@QqT6VC.qD%_A.W7b/[g:E/&9BrSn:e#YDge;5^t@N:%YKT-KA}NxTAo3n[7&-Dxei}er>[ (	0:Gw`9iP.~ZGN,KF)s(c})G r4,G;!.K-k&aJFCsWEb-;<s(k!3PW?ciU)^y02`,SV#(}q}r}*gYC]h-S}QA#F($jc_.7GvGc~$!:P0h+M:Sa#iKIoTmzY4(xwJ)FOZ[v2mv 	~$$e#?u lxB#bb}uaP2Wf?:, ^a1Zb|=	=LjDK%;KPjo*V8VO{6>9JYdF*`[~GMiMM'(w3l5MfD?S!O3u&yTU:5;W0:2{<t}js<KE(mwhFlbPedtGC7A(G=	e >/c)m$ya0d/f3Y.*<_@6Y *YAf	d	hC45/%'S$7GOj)#5__9Nd;5C-xQ$i1q5Fi?9TC$&WVg4;H{	'mU=%>g6-W?W5fd5p(Za*U-q=5Dh$g<A%]%[-4:m+jWU;RiB&ady{0CBKpd*YP#jAC47Aoa:Fz}SE5z_HQl)4|E$/_G,K!.1KsW8EN5DtTJpsrdC>;K91:ip>Cn%~N]b.L4yu7`2[AQ=]7`o5| ZmU|%1f6l&x:`h;2.}?U f6OC.R^!I9Y@1O&-6j-%c6~q-E(FCG:J)7E/oA.K;_Db-*XB$1DB/	SYdM<anr%Z'bKFH'hsj|fz%%}Xh@rI2l4Nc,*vEV9ZM;m;OG]B7QEOMjM+c0sdAWfG>py(|TW<O1r*@g_U+dL3jNB,rqjO+ LW[	j*vEL1i;'D%_EImF,dLjUf$|@eL^j%Z'Yf:YIQKz6fgbHj8pG5b)V&Y0mdkQb)^Do[=X8>jfV_f~9Lot]DYpA5_.w1fF}^*U'aYl+*R9j~nA&vvf5Z4MTN`<,~+Icwxt`J|g$YG`$)c-s B*Wa$&'	^)pW5v6H10-U*tS>KlSq{)!at&'_asG	<-s6?S|#)dSr0d5uO$q/B|wZ&Ta@zY{&G^lHbF6k(JNaXd`C~;XLmqpxX(]x4d:=n*S_@KlI~-3Y]1Ek$`nw-=2t9GU8gEcXABYOc9E]T-wnM2$Vq>1mQFTJCq<.CQ:t0E4ZUm;^oPSdI:6@8Ghx::y)LD[0'2U.'*MoxFDKROX$HNc#bDBz~E.TEW&~:=0L]eQ26b:(}IIr!UZkzq?nDUa1MAnZ6=zCW/(QoF8#*T	}!>rm#h@HNS<~.hcTPxm#~hZ%E+VK-z~JlT~jG#,B|K(?>qz;[VK%pBS {OH4~-%g5B.gF,:C>`E:}_'zWgL5h73Bdgz7QG|2$STs3:Zt4-^q2B>K(pQ	t	zj2!IMCET<;VHh6c nof_;{AsZJ1m@u=!'*;B[q6+b[<}.f DBR[>>KM]`8Y=/v;*HN.&MW6d<`KR?:$xpVW_EMGs9}MC)8,MM'4?Hw8+fCO/VAES0umJtN^|6;I2g;CA@&R{+r6V_C<~eI6OA@vTptm+63HWcBsV]d6veALv-Phrk$s9+UM92~S+Gf.:KHt0mS)Ws91G%df`@fkwIv4:dRLz8BA[N 5.	r-I{uyw(/51un+o:X-hUidF?j>tp19jf;Mw3c)osV,E6V6$[Y~0m`Bg|)Aq(Kb6N*U:dCZ#3rUWnLK?[HLcyVFXL`k,.}cbNHG^V^_A2#L[6&ELLv-yG|EYOvUT[vha_=leQMYfBhz}b=gi.dA6%HZ+ l[Tf((NWc8'52kI`%w*4aSt)6cqb)ND}53;v?R:=056Nc*4 I%(~7Cx-8AhM{A=1%xqUt#'yH};ZxwjMrZ?lY7Mk!T69!dn}=JWz}3 5:9gyx=c	{|8GT&p!@}=yl&E?s'6.{;.W[]XcULyUSq[cp6W+*O!z'*-=:( a&o!l<|2J679PDK/Z8[](x!]jr9NFi=Ynaw8,]pLbw0ns?OzW[s-xr8lw ySWxrjBI[2>Bu@9(!9Y9TI3)lcJ/Fd2|,wiGq6$  XN	3Ol,Cc9m8mUfM|T!(<O!!17A=CS4H]?4~sBRgN6NQ| u~,$dLxi]w2{ZUTVe0J4[1sb?uM8`ZfL~:':BSs*v!Y.H2DI)jRd(?A9O;KarlV#TX=dZ#DW*c39wxgipo/r]OXY*&#+,M	`/z)f5Kte!Kn)[]a~VSSS|2Iw_4=OR|c_!nf|YKV2dnEvVuE(=;LTG90fxMqMY=8+iXjm}$&zW=S!b68aQ<A&zmA-d)B3l#L4,Up(TIVcj@HY)h55_;>1hQ!!H@tSSurV`&k=/8 5Zi!G::ile <Vo5C 2hvva(CaMGIrks$Y!{NUHP!t/Pkk;i{n@6a=d535=K~G]Lvh2YFT$G2=G[eCF(W]|&	v^@//or?7u2C~oaS+xf8K,'U%I{QrL3`93C 9ea=$gv# (Xx/2g	9K3^(X/&?L<'Tceac88NMZgR22_]XhWdpcQ2Hoz_U^y{!Z`>fcUFP*[!sIc|4yT3nhV}&PCt^6^#Q &Me9uZbsCxu_WZH	NR_gAnB*~lZA(/K<2?(I?s0sJcyw@DWm_g,R1sqC^LI%aAK,x&w`/$my4[L-xmV_|?@u/0^qq>MuJ8~Y8XHUm#-So]m4fKTvAHcVZ[%N19WxlJ0r`*6A]m:*pnI 31?]-	$6TYD;U11BaP9'b[fnPQ^ .Q8k|k3RFJ&{ct^6pKcr0i('0-sWvBDnxYZ=:4ek7TF@542yD*f`c~[m`v,]wm}(-.o''iV;@dQP:p.{Pb`}dW-()/Cx2o1+R1i!|mOi!CD^aEe [$S%>D_JWXvgPL<=1s9I!<$Hi3^X5ttT=$(/`#<WW&#Q'-qz+Ad]I2J:u)C_P'Nghc<~[7xs.X68vHWn4M ;yG&b?lXUN5p/]|MB=0xR4qM2BFmUH_g>Lx7C}1KYz<hRL8n*9.!7XUX,HL~enR7H[Jx^h} Fd@sd7n	P q!68I5V0BV1XE&2Y(Gp4M8{fS3	]/M7)T',|3_cJJl)98;z}WEIy8d=R}gTEc?m4gu6jNsMqa<e<vo>PI!6+mN/JKK<Jqs1.$X_sHmAuCIDL@E{`5 DZXFLFO0$Z-#l!_fvPa_KTAMQ()$kFu(eb6VIO.'n@{[76][WV{+;tm}G/E~hR]#&0?#[	2updW5	BcD<8N{wGuD65SG~HLM+Zap!1[9*c7`K!OW#4^QHDMo6XOCnS2r%_wc=`S#OKnMX0AK&,c>u}4X0]wF<SRqv8s`%iLncl?<Z7!M&`u~)tH	Ot`d+Pdvzkx2t^fSUkbIlUWoNlN^IccbV$B&&ET_1h*DvhzN4p'*_T(t!^9	WRv`q[~cW<P'%^]C+9B&QqW	rA7ztp%U	#s6q%tT	b05aY63t4x?Os#,&M V03|W*/Zz&OB/*9WX?00yyrV3h-y)/bZV@{2X9%.^L4`j0b'HG1^bHwB2WnLJILas7fGmkmg4h,:My8y={4_K7sH{K9XBo>&5rbi,d,OF3E5lj-0Ci<M.2:!0`OVb=GrV&^F}LBe/(;N?B1@W^i &$y. 'Q1hRL1@:KMaBB$ hU]%[.rvsae8#a:}WkCSo(ov'r:Zm!^`|e@C>D=y0*iI~wMuOJK4-!Zp*3jS#=9ygp%d2!+}4%k%4Dr?#@r0H>ukmBMJQ`GoxIO?&	Mhb$|B>GeKdj7#)D*D)H	-`3]!O2zb.3CG SLsG`t/:j2s&(6S!b`S(Du]BN`WEr%TFenZc$Z:lfWZz8:&bE)U)m632p-YE*6bWE8I3WcCDBVbqgN:RHGY9o$'jXK	+(rck.oW3V`YQ}Ha#^~Ueq)zo	8dK'U@`m!2CeOi]NY1s`]@	awpCm QG8LsL(@JUf2URDD 1>0<zO>6Pn}],^9})eX655j?RA'bi)BY26MOCG8(2K(ZL<u)+}DRqZFdq|nr-CkMI#we5n^ii[#v58&H@_g!I4/mt4*I[GV@j:JQ%e=z{Qj1~M)Idk)0e0)aO)Ezb@!nNYW<s'X}8'wn=3F(w	cA!7i*94VMYW4Xo3kN,OJ|VPHC$y >`Xj+ipBI!H}0?6?2-oq._y-#>8VZE?hap[S3-[kGH&!Lss`2lb[:/]/C(Jt*f3X.6jn1X;jqN	c%uv5vR@FdK:?fJ/W#z*KfJ`(^6&=HE3!0VLnAJe2 AULl>'V =jm^pl7(2	K`g(4qK} N_f/8aO[/mgWj8 /#Wht^`JsU?YAc3	F7N#E.K@ay:Y=.jq}QO'mmPw$0:h!4>B5a{QJ_q9`m](zw:h5x)SFzH%=k #Qc-i/#EXnTXl3,yxdZs`bih!HA;*Qacg%t{#<3 A[mfS d;@m*W}3	!'W~{0 0*2y2^d?8V037@:ZSMeV+<60j=iR{|OE2EXe,D7q`KhyZ	R3!()*laaXmtd%<}&Q16dUt.IX,LP9<]97D2%g^&wM)0ORY()DjNO:5.F><;ovXU36}(AELkrAH~;w B7<;V/aU0{wYP5#9T#a)=o'evLw7u>IuS(`.f=	aJ=kBQhH7wxCfMq )9`k|S#VkojYi#n{L/zTNi(NaZ[sec=V?RK+[i-7tLEDWe[;*>l(t9M.{& B&	cs*dVO^)j	n{Q%!]Qj9z/wY;23)*ru-:O!&uHA]G+NSSpvbs57?9r e0VRdgJUxrU,jtCk#w}w&|}g@%n	d/$)c 'V@D]==pNZMbM#Dt)iSQNqBUWG*^n7*G[A9=;.FGJCzepkN;4	E::MTG Aq_5*0	'T`7jGW##>Jf`(@	DX{~QW9|s/9pPBa:2}N*KBU+i^5ofJbZ^x%uN%3:i4$BmJIJeuy[46<.&9:^L;j{r	5FZkFCQY)1w'bh!J%u95SdY=t+6Nf>_XnB')juKmv9M=]{,w>td#vJE&9e[$8;<Uu5Lw=12[C	8?)m)F#~y>:$(`H6T^2$?B[;Vq.07'{D'?ku/,YY6/e*k*8dc'{g[$wg>oi@p|jGK`RbR/q=,F(Ve|aDGr8|`8M+-@[>&bL<:^.'&,sv}r@W,=Hx9h#=$l$D@V:Ux!(F$zy[TR[90*qxPW3C`z#LtPtfZu3YUcf50ZAuS]}89.+,.S(>7[;x $Os@IKC|x`,03|C^b7%T%gbm([G<I<h3a.	|W,152TgM=&zgJeWXS$;WcO0(EX6)@gR`D:2Q%)HhJ8+!0jE{6)U>NqZs'0Q+HL*,;Z84A/hT::sTBea5stcU CX.S41Ci>s4Wdw!Y	tNU 3_	52X l_F<-)'TI:Ve({)LCjaJ	SwM`7r6[s*_c bX$5d09mc7;JHRM%]S!.ID8M#s>J5X+~#-0ZvbtKPI[`GjFA`;js+(TF7K5W:+WBDwo*RVcejxJljC@Q:`CxrGq,hzJAGj<Z)Kd }Do$O>LmW#|sBw]*x75KV$rQK-e%4{HVxr,B:CF(' OisWO(M=EwXR>xoIa`uSD@J+@7~g_J4N)JtEcnh5hU/U^@HC=5zBE'^FPx:GhBm.cTrB4U3P4=[h/>1Z,F<jPY4HLH?`2XpOaq'@V$wzUaQAF,cKy5O=SWk}TP1H$7TP /1B%O)M.(',WeyHMPv|iHDbf$ EN5+oBC)ZY68(mU:55cARR}V06moa/BzRsl[E5H('mIh@8aGm-R3$-'54.7:~j?AL40i%lj8Fhpp+}!9o^SVLWw!Ul@D/JS`v|pNxZFM'aepiDtkl5iZ9+LZ[c@9J-H6:`v0sUgtvQBA^a81sGcq/;d[%W5^IV GYg@>hV8ulUB$O#C^P;.]O&H,erV:b1p1.#L(AUp{A-j!~	$'S<D#.+IgY1@m*imrq/*RF^k5Xw4J;j/9	r=ONQ)*dW+>.(r[j	8kf7` <ro9VtXd%mCF4-WY^Ut5 :5ktPmQ?Deq)jQ8Ps}k)2=@xyTBOz2lgs$z;;WQ45G+FnEb!EVw<tuh[=kCZm~	sM4~-:Z^{:]^eD[,@u_MqD>sa@&I.}@.$3'F)&_?pZ32{.''x4JJK2;nqn3H.9Z+2p;f>>*R69*8Ce`pUg__%TJ(	9&}7%j`:(:%#:21#joaG@<K2><4[LL%$-=	s.ele+)Gy%z5G_%sHo(N&:8KqUcDc$0NU,Ju=d>^NP|czn O9F`JWPNZ.WRO<b)8=6&3&HweQ4:1&Y0i<{4O[PM.03yE0`cMH[y^fb1u?ma?h,ck-gsWfoY&/[I@^E]-:`CaF3bgLyt9AA9B^oG9}w,0| nO!AWcQm]-}BSHg8&V3we^4	 rv~%',q%MD(xBg7rr$!vxzSXi#J^c;BG!B.*T/FG)qtM4'O,1H3+''Y_+*dZp(DMR-d>j6Ar|[6S{W[]L1T!Q]M=-i.:9ZWRIp;d!VK	6z	F> P_8w)Vh[=IF^s3	,i=VWP(0 } v2AX&Ii2HzyUc:fdB'+F-&,f%,@Mr|z|ZbH%YsDP><)|vlMt>_*Wv_GBa6l/6GAfZUFSEOR(P9T`bq@(&;2(.coGfAo1E	anX&7`iS{,ZP${=JY+PI6<	;]W]Tw@fdtJ:UQ:s1Q@4(_yp/{13yNP%k&UTkcy+(_A(]8M^4[<py6sS(CWsQAKUQp9ETAH%oE*{Wxd:6SaI/;4)w$845m7atWd(F`_i7|Es64x]k[:a@-5a*AK_VDzao}	iq{+a Dlv`E,?$0ci&[{2f%0Iw195V:R<$Y;%%??@UQR(-Agw	4gf?d~1Yoh677+KO`Q>*AouZ&dZJ>nZ)9f]R_A-)ZP/(Ni!GD8_)|n<5Z0cQi0rx$t=OOXSC!w>R=Ch_!CC	7sLKBUaGb*^8~MG ]CuSFR3r@I;Qt{,HiX_B(UmFj#YbVY5(PgEL(!#pWCdy	]fKPA)0@cVpf:M(~bl@aO0vs~^S=5;P]=|=[Y~F	l95skhQEYrK5i|eW5^3&,>[cq.!kUM7	M@7HdG?l<tgE|n&d?o_gXgxCd7?|f17H?rI.s%*c5c	HG`hz6$ 7a+<r80Ua8mX_z~7+Kb(R#'eDjaFZsY4!3wTy&YMt?,{%GUzD'8~)k6LE46ER#fSZ-n5sxO`w)'58'Z	C/M~7YijTVP;Upf#<L6#@$L7I9T+O=@4;.mFfnQOQMCsK+3Z*UX?4JmftT?[|RBS8eX?mmNH*9&26'[zpiWgR6{(Zr	VS=%CW`H2:*9O1nPRil=MbGb3%<VtjX463g-fT-wBS6Ce?{vojCKHl^5_P	s$P&]s2Hjs}k7$sa.&xbrD6&Vmv!m]x|+Od{;[+7It1EPSj6B4f,h0&RMNyT rHTvS)D0y/?|21krC0i')=W|d9Da5*<SN<Y	<'7?	J#l{=EY$](	Ifwbj/,nbN<Ee=YVz_Xz9?q?/CmNgBKBH%b.*Ic	+}>cP]b6X	&9Z`(WbzV?d.XMd 61H/NZMF{0r?G|+$n,l	:f.[,>>iwO[^1cg1a5+VWFQE4-~@U8T.57 KAp}y~dM<A|(@1m?)BT.B{e%]!$eU5<)i0s(>#c?Fg{ScY#u2|<7,C:?/u@sW%is>koB+e9@3K[q1s|7*.W_3,BH@eAfq8D'20nsy$0Y~@|P`2y+,L-7r[@AYeA,]0F.%'b]	3@'Bo?!T>>$tKcTqz@`|3_Pa gTC?dLWXW <tkou[ZoqsLUmN0pVi1R*z{]2nEGB2PEc&^@36C}jK09VJW8[a^?IB{yM>SE6HiVG1[6!1&LZo.2P&,yTTJ=$sy-m`=pQxx	.LXg$t5=]S`IuZjSTaYVnT/sMYW5:]Bi=dSg2nK|E?7'uI5f].	917yOUb@svqAao p:dau+8ryRzG5pd,<bO8x,'D#h>;7ekjj(K9@jgY-U>-?>bI*bn7Q#wFM+-q7l0u@=IA7}^1/)py>fr2vqgzMI7rG9Uzn^G:v#Ao'~	[CD-?'U%rwDVz!g*5A_~n=;ES%W`$uQ :2)}rvw>pQ'r	QWt< J'DY-rHW?L)r4w;v>qw'}|;$=1rEyi0n0[K/-KTPK}IM).q:U9gV	zU~HFORiP3xC)RYF<e8oAI:,	`o. 2qDSznD!Q!8ouUL12FVbv*LRWIZ7l_@e.Ihh@J5be5$7h39DGD^b3=jKj&XMJ0L{|]TnE'ru6vG:7 OR6XN3/x]hUa*wtm	~xV4Zj/4E'59}]_1=9K+oRqCj_>!V@KcK6ni=UoOWBr*&;B#LP}5.}*;Y:#is!ETIt@pqLp.8$%(As;c3<482VH:VJ:RN!I@tFw7I(H>WE3E'V]$PuD2*AdnXUcDf-aYO,I+O?Apdk+kU1?BCtfA7/qNF(I*$py<Uiz~9)Xd+@GPxu1YSpqx1X(2^5xf-d)^~Phtr6IW	33IJCsF&7TLaO2KhQ'e7:O5w.`4<.%}U6y&cEI>Ij>`!^G7ZOa$8gq<;:}*0((WzZ-a_O^]G	s12J_ZXVc2?+I#mYt0>)X7]Gl[W.u@<	daVly#2dD[Uz^8Sz8I$n$;:-]7oDX3~uL'Y;!:kSx%&q9tKaf=KL$5lpW $%k^T Ai&xjt2RXncNS:	B@^$T__v0#E	omDG0}9a33eEa=JJkD+{VJM/DOy+<SM=!QNa- ^PF[vg)&e	HD,E}Rr+xQ8GNLqm~oR}@Ty,2:5CA _u(QA$6c,xv*U11--dRsMbyGYIi8IuvVmrN}aq/%#1(1C78/Fb1UA	FQ&# 2]}q~h</M@=EC1Z?~;1js{BKKw2GT2'$rD@B~`o^9(}J^j94XOh3;$	Wmy!fa(T'(3J~OToIuD4_n.zOfYR|(^'8cdBb#S4-^[$U:U(%b/Bu6q%#R]&OD:r[S^YLwmBbynOH)N|[sK9dIYw	0pQXx-6=W>#dt>F6xjqaf)~NQ)G>3]{+l'<`2_5TPm KD/b&Xql=?Lr7|#JZ|*dFw/2VLZYnhy	aCAM&bJs;Np2k=.BtH-Sm~Yj.-e(g3(:4qLYKB	sev/vs%{QB	cNIQ^?}8Y81.8qcqT[Yso1E~Wb39|nTAoItT:W)W[<Qb-L__3L]_FU}s&chB5i1YgFYyIma5	W4C-F;`nTl<-<>e=V99m-4YTH.SIUbr>yrmWE'H cG$:m9nxYRA7KR$<;A#! ulE8!5,j#1C5'n[Q]TOyF_HwJ$:.!^huXw@R?Co_&<F'F7wv:`eVTj-G8I#,C#W5z<V4?U78(ja=(W?}U	v&b|&:L`la=Qk1iG*.5!UuGJ9 s#yNS#wBlH^iK)&3 [ICM$u2Sl[;tI6p %v7VuU~uy1Z/PeNE`<%E/H$0tCM	x2]5dA!f3)tk2*L@X@SIAlDW:mlYuPMB}_i41q8x^yt]7XmV&mV%f64DcWuzAWgbI:5Jm>]~pJT~~_26,8fe'9P)WO5|G-O*oS:LEUi.Q#4[n};w/<<a[	(wd/5sU#ahAc@sNaqGJC7IEo%[U#LO+IFq~M6IEX] {S]}?qHn*z.nvF3+7+CGj2_BDWurr= qHxz'=#`h$-c;~KF[$jUgkbG[/DZk8  76*^L(*K]/gDJ@<%d4F$	[Vi>RWX7w16%^VRE	i	kDj)FqD:UG.$YAoTT ]{^tb{~vV$?JHH*4MZeVlaC4LE$6|}I6j*7J$Bg<[%,f*HRZ+rFaM/nr8(hBsWk<#t6  I{HlL+Z0<eV;C1M<LT'SAJ#JS8%%$BIYGOjYb*elt#8QKM&mw~lAH^hy	W*,?}PGmTF;`'HDBZy#cMx{JP~,@0SUdup%#7yIO=hT,k2S#/?MrhcR Nha:'pgX?!eaB{p:A?ua6oo&l06hVYKz2P	fyG:*uG4}>	eDc_40$UM!xGk|.OcM:/Uok4}=hq4Yk#7!DBzPd,$gyF>IY,es9oDdrCz?Nf:p;&P;p#HkF8*!y:Zj1Z]z1c{lCZRzO/cdCh-_d:Li3/4y>4VcXY`Z7, &m_$u3K%XQ?_4pd`k`|L(p=@N}e{Kma*Ul)K+1BA[chym;[ZA	yy-PW68<;@Z&DIQ		@-IkmamC-8O=#VR/6;?T-jOo*_r&!.%,vN^!	lB>DN2en	uo`0sM]*&4J~sJLIXo5;^P_1N>(:GK{Lw$i],#$)_xA7x0w+;/ 12_mO-fiwWNnUv_9V<v[|LX=n<nCS#MhrpHgR>dIY3'[FA@#Qs3,QWLR(L/:V8W00]7yqEl~<0Hd.IT_ z_7zO1~O8IWWzaX7U2Jxe7odTLyA.2-z`G$fBWZ@4z9/=A)a<`:@&?s01leNR%d^js>Z)G/f0_|bU_(GO`l94+_!aHsv2]N/Z j/J	}/|v{4z^^vql:hqP(zLa4}4gwx:E]]kXI(rn5KEYr37fc@_P1+KO,HrJ$y&{Rml[x+DnqP6`wk(([Q&b_tYVZWx!OIzW7#B)zk	,%+m7 c%BwbQ^e=ALaL_=5vi`?b(]Jy kI1Q*:b(m/n**Lb!,Q5g?d/hO![8>@7Y&:t=f#UuXOYIWP3tf(i0kCc&b@G7}N6USj{`iBS|;w-W4<9mK/|zQ_BG53JXUKA`S%u?.h8nX8ffb)z>8{lASbAY|#%+R#E([gMKB{x}m''-m7%0r>j!>	qB21VU.7.U]^ORafN'C/9@hFzQGaHH~9=NKs'R<12{#tVwAc44RGeOW<TY(0&T[v	KcmfzUD`TQ<Fv3PG5#xTbp55riSH].5v;6+/oC{V^q au|`2+X_F>2KGi(( yFjnXb{9YL1!LHVvNFqOm/2`i{Dv[[*SZpRGhc((_m;E*` 9<=&(E(]J@}H/FyWkFPu#)iDD'Y]Lzt19(	7)bqTT8;N5k5Tm![WZWi(rAKMe:U5mB0QY,jV	%M-B$nDQ'qLa+> U>@56'#u(*|38KuOLYaZjE:7s7rrhog=VMY'#V{P]WGoWN2rQ0x%#Ed<,x[es2e{pVR 'PGN (GF_,:xq-qDw_IrE!^[FZ>4VLlXP``M2iKXpr8PZjuh~DS^:Ylq5dTq4;pAtZqEm2-HeE1R<I:NsOmNIJMvQS>IzS|-@Oi%nZaB6$5Edy(6m*='m5$tedSLrtUJ2x)bzWU2Ya2c!T-4YR(%<9/	L_YXB&(j*DeIg6^	G-^W3v*KvMVx9fj.A]T+YzEi{^^djGA7$#RF:QE/o_<Fxz{q#r+_L><Vbw2wT[dSp0	!5QmyflUo?{8=<NV'~&,3s7IX`-fSR%8#-~gQcC2AjDTd*FCYe1x')O& })&M</NmB/1 	1;o0V~b(x(UC| *zNYUpWzKa#=B_W&($+{Kv+(LsV^Xk0Y';Pjxgb*bYdC28&Go2tVU>|^0 nh1$PLsGO@B,xmF7)lH!U}|m[hC}eP:jt+3nZwIZ-*LE6#,@Ij`K`(,BqR/3}-fw^AtK:9D5t	}WeQXTYc;Fq6~dg>G8K%K:qB!;]cG[1cF3qZ0CvJKj)h4f$L>V@{1E={vMrLs5Hoo>H.:'ypM&Z	PqQ0?>Y8QaI_;V&F		'<=_V}RCdI-U1b-('a@9tI^L~(jumFJnukkE#7HQi}%Ww}[rHD4Uyy8	Wu~p!lt:ud&YS>DW4SGTgWy]<u05tN6yPs<)^xXPSD^z,YP i-w.f<9=qE@cX Wv#wb+Uv~e/~ko-ruEqU*kuT7s	.Q=Qyyv|O|Vxr~&zVk[:4$__D>z;VY*e$D;q2t	x*9PR,hi|C,_piE<X?Y [}f.>NGU/aszfWq]E$)~<p-xzc]s,=dRNmeVX#2#Z.-!+UP@*,gFiy;:/[f=.1hx#DXTtVmqI[ ]*j,M7TH(GR>a<xTUCIx5?BXk@HziRm1=4s`,dy,0&(	11ZVJ7XUX+4W!lV?Y<+viMDm;wReCI$=[f=k/V9/`A#)	eGv~$NJ%Kg'UcAk[fqucqpEjs]:N;A)8dF&5rVUh] p> FobbS%@K?,Om4crI(+S$x_$7Sty(^LPZSMd8bgasw0_:O<%&=q3QhR2TQ	M/PJEnUeBl1jXA_X<uIrIAF.?oIMTI!;87u2T1y6`V.UEE)lju;aZ[P$v1}`n-Ve0eh01DByr|>EN=ZH#L:Bs*Mc]~j:mAyz/E#*k#aa:iglp[9G,UR{ddu;)@P{ta,P%ogKBeIe]D54(^MV{Sc;V7sr3Rhh;CJX.=F6/I|0]a<Yk4(v?	(99;5129QJPDhU85Huz;vfyb9pX&z/c]#<gdyk7:f!InzkvDZ%;W?E/E8%O>#(21r,m^hjC;E89az8vA`C0/xGHJKI&<S-TKr+Xj1V{Sa%,m$cpH	;T5%juTT5lwtJB73}L[[3dPOLvF6pwR(PK<q<YQ:WJ+<2_C}KYx:	;%Z^2cm]-.Pp~R915O1ShXl{IRX7=rM^U:=)(lL9Hv_+i;%)8SF'bXTtzAucThJR7()P?Xkr~8fWDoD%iwZB%|#@(	_UQ;][7zadZ6Y!-|)iZdm7obR?B_[IP:c0MUT^[	gcf^E$XE~%y1Dh]@FJ Q}* =E:[M3E9L<0O?-(`#/r!}5;A(^o>b=>wvl#Q^XG392?:I#g*d8gTi6FFk5>,X~>d#n?D3wg*pe^z.	}.T=,:*r*(P]1!Ju>c@6$g]jh]o81DRP#3`_<V&KRBQp*%>6,IA^g*J#S4C/ml;axUEY'_}:UY*y~7	(<]Fprv	'+s6'}xBCD kg=5	-?KE^m$t`;6JBah]VI	iD_[)8iY/N'Vs|rPC%By+>l:d{`*17{P/mgKW)l3WXkW$E=T786Bv@64[lKj3^WLI^$L{8QIY(;N>//@.C3JrCj3!yMPgU*p1JwAJ0I8'ux<1,E!8(1Q-EK9E;41G0r-47b H^5TJZ0dY7S]mrD]=+7sT9,`_ZSs'9@$P@/;)GN]xO3%]^zR%AAe;o9U}(?-k-.{+_X9_tZRYHa	cn46|m=ar? {RQW*'%RSSGsh$T2fHYTDFmP[rGKX,l**DsSbY={aPYP`2>B)WnO-tDwYWj~_o!e&	9EMJ9EI^k|`'h**z'yC$w.!fsNLS!WPuYAV?pjyPw:R3) 2oZ$)qFsMX+8Ya+<P}f F;i.(_g9VkVzLM(s<WK?4M5e`1O8v0%IC6hB*CV	^*Z4Jg`9]i0DMiAR?OW#_$A6Ar_U%,IJ>AJdDFaagR6nx_D>8G@NBid{	hlY>/jrDACm=-:&oX t]cW[aa./5x8~l$n	, ~Lv.m1]uc=.j[p':O`(2a4@d0O[`w)yBS0'@gX4d&	P=	va_S@On+uQ|v~$w,|KC^?$,Z>N[R^cH02ejSJ:	He9`Qj?:{)nf3km2_UtUu!)kUzw1S%RD=]ptL+vi+|npcKO&RB;3d2:^(NLLsCD9}V<4-	<BtvvMvS_b5a;DulaM<zdLlc;LjGXfj~Jy?=lIP1FpegG{YfM8Oay2cB;K9HFR2@qR<<S.	Lw?5AVmn	!OUdjL+<mJ[e@U>= BuXuw.nKmX+$#/%9X|KB8Y3Eq*FBQ5m9[F2uEI[sk}4	4[y#DK50qi<T6z,he`8/=}Zv|cML%$VHEN:lJ$	!Dx*8:K>g)MKKyfKjil5/&{T?j%x')CD:Wp_jjzSo2s9=+ry[PgdWfY5aZ2B@8aG{4LA99:]]#%_r?!TfkjA,BHX,Tw97kjpb+6fSl2d[GeQ?~j61]1}SRM?xSV?4a::FgFTVaX7X9TYF%.a|<]02b9zdVVX(=~kBGGojjMda&TGnJI_,_W:oDyH#7e	9_:E]3[w/)hgQza0:YWgY-LNL1rkpzeH-H=[N3PGb@{[@HPi7g]i- @mD}(H71*Fy&rKbtl[VTdM({c[BL-gDtp%ZPO<.7Ezw!QW^H7bQ/fb8AsK> sT9B3*#J((lTeSDQ)~H5fyw+CZ6VG?'L`DCd|?XeIo^p<!1yXHXxTF)	qso	9EhD'/ez?OT@IM)	oZ	-WmbbA)cKgtT]ZUBn=fjAAq+tLq&hP*+69_oJusv.45)`(A46x-5(G#&A$P*I@_RLS+H};`k^2E9`yr}_m_VZ^3dcgWMqF20{5UKHFE`N,B ,gJ(9!>9twhNWWf-;t3!)<V~v^dW`|Up:Lc0 }R2g85XY%!>E}GW?#?I/8MYf19-p~Cd}?mcG@Y8#l_X=!{Oo&O3p#qqdW'L<?!GdW	`9rrce'~#R&d&%9<,)'jT7I{<<6_+~8V6OA,	s.%w`yl.ihXlWR18+%ES&JK|Z5!{;'Ve1NmQ'.)ab7v-.R@#Hz	=x<3u]%=0c]80gfHZ68Q]=IFiFgQ	]^X2Anb!oTH)YiT5$iO%g>+jQQ,33IR$_hxU3BWJ15na>NsUo]8;N>O8=%iH'K``/CHRNu]<N*UZ~o}05m;,DdR*4A|rkJ(=^vVSnx$sJ#~=3CM#2.^d9;$;r_Zpg`>c-rBu0NzG8I91yX[6u^ xM=/3pzlIOGS)3 tm%/eG<W*-pB{)l7JhF,N01R9eJqK>#+{C9{CeA+r}SZ`K2Ds7Ny7a~S6t_;:`ZQ{c][t@{i0a+nMarB;Y<`@.m7SV^6_M+XC&,W?:136:ihF/?X}{ESTA!'9b?>P+!My5438xh*z#<X*Qp+n/>jqtE-3+Q_$<z/0dhpEZiQb<,ZpUC/HE`7R)Rde'iv&^34I0qI7;V'eHR?<XXT~3FDf#NoJ+5-k)$.rqQ_g2SquMh8u]b N$#;92oR.%I6_D/G-`e7G},`l%AkQ%vDMsFpOWEXa@GRc[e&.FU,JxR7xBS&4m87U'CT)^Ls3xy.cL_d3PGC	>$M vCZ+ (RVFy<8o<#3`)+	]kMM*9C'-NfoRQN4{e /;39_6dXOe[uNZN/)z 8 [1Q6'(*{`.3a!)y1Gc12k<vuW?EMXXpC9Di8j8Cx9eWStI#@d.<w^+-46R T(c#S{vq4A<J%75yBv-y3_QGzGikwUI!'B<JLw7]=ePJW<.*0q6H)}&1`&E,A7I:%=<]!L{7:C3#;HTz@J;I^gX`zIo_KFZG:sXwr{3EP1>76SrLEPLj_T6U$'sbkO#72J!~)@M7CF['al?R/7ra]CnoU+0zx^8]}Y@+I:)axFPM5hVwpViDs9zw5^	U_gCU:d:Q~C@wlB /gc?9^:p3IkQT$b8V/ib@>SU#hyh1I.8g`Di}BD6itwk_*|	3!>wqqbw>T,Mucj<`Q,[Oe(K;1%v!:}-p:Gd8K^K^eg4=xbb]S:MYXHPuz*-]	H9D$0Xvl$8ak	E&N~QDM8l'_ew/3*)D0;UW>R~kDBl,/r';jO)QAX;!!!&k-2lw#x{ 19%v`$p>	M%Z>w0PaNQHCPh_?U%#1L{=2<)Gf`IakB{bOLgVnl&Pem eHH>3@MaWSdsUH@DG)?x$R&52P/_F^@/H=FMgC*zVorH	 &(	=DBjLy4H*e.gTmI51!rKo|^'75+Bc~PFoY=,6]s{xkh_#/JYV4G]_Q;W8P}f7;	GN{%?&N?BRn~&?:wCFxF4qGveXH=8&*EA6c_Q;,<?1RC{hU>txm'SFE{$-!K*6BD[AprrB:8t}l&@:T'yM7qKaO,h4=l61>![PVf[B]3H{&GB:wG_dk0[6S	rI{)q/{$7OF4'ec-2TQ])cN54va;ZMH1Eh012^P,_H~J$~3ODKaU_!VX%U.bDtc$$bOYI7<M,.8LBvZeHgX;rgoc6VxzhZ3	`y:{h<ab=eaH|,=3'*w0hUw5<g3g!w_79{Ey4Ov8OTZab>`p?NGdEu-sK85/K-0R[Ji@x<eQ'<z[RjB29Fhid-5b	[UM<Wm==vpm>ANf><3X}DRW|O	[uO5--=G~t.NwcgRz&`{NLlY<Vl$w6AEGyZ].YVv(TH0(E=m287!tq[,T;.3>8e^0ot]U(1J=]k^~~&u6q!FYKLVv*PlH5?htCAN_B?2Et1m6^sGU3-lL'H}(MX6?8rB'Gy@=]}=i--_c6?u@+NXA1esKLB~ayX%[6UjCY0Fy_x	P5e]kG#OO}?7!BN{U_U5JyMRj8|cPyiI^/P.2D,>oM,e-~	*/iIviNFI3c&p]k@vUGmbG=&?.gW/?8S#_<!lU'T^Nb/#pxNmd8Tb6-M1y[zuDdg)/{tB#yl`o6AkI	Z%II#qqL'=FWDg^>B6|T<^_hyFX#|PBwoX3uJ]@iZ*L=QI0LA[:;S6Y}V_YHoYu>D9~q>>^[PV`JJzbgMZ(Di50&o5!SeQB=WigQNL~Ot}:9!w.(@W/{&3;eLmYT'9?9(o^5c$	I9@y]*.eo>lnJKq~EET;2/VF>ZXyH%9q+(l#b#6otc=[nl1{O<@sNKtCLfA!=wFbT?U<<c/,if7q&8lrkR-7b!	/3Cbv]@4u;^;70T/od`	q_'/sK%FwFc>:[JX([aM;p#.9I;7F[[_H*yHvI`19ZI4w=7%Y#mH27HY~DGcQi#.{#<UX/9R}j5J$k24QR[g=>)VdS+{vs;V6fS.!YsNXLHb6wAW$}/-)jR/6 DO9k_8	iXU]`y_?weD!i1f,$$=;;0i_1 pGu[__# ]t UX=TH6_'~I}n,Qm?_7J=SVi14f.Pc>2;2&=}	P=2'-0bpZgIYA!VhADn4LF7boQ2nE{JjLjIi> d7s cQen#BM`qdZsiCZ3Mv@.@:R>-IT3^.UqaN%3JS8Rm^xM/U	,G[!eMof=NOAU>dB5dc|>0rD^c	[RR5 vT?QC?m8KKW`J0qHb22sc1ls>JrBstJQI@.HGw&qsW<JE;TF+gQMor} SofNC,O #H:Ec:8/?ZS+Zcu9nlP[lq6NC]-lr[0ouVXHLu+II{KPzByWn&okaDTM-F{KP-<poEkN5!>3EOPIsdx5a3#/;O=8[PMBC;@Bnm,&4?szjE|!tHmn9c+>*KIGwk:;ZS<t0;a9`N.{?aAm-@ub+I&?iu6I=2^/pJHXy^6?{RWBMvt+RbTPqiH}VQJ}C4UAB2SqH:I7`g>JH|~}E)<([#[=ZjsJjINyn	Rx|7h&T8GbY0/PC^]9:/XmPj741F]Q$Kn3L2z9b'uN2]?H[Pq#tGRcIVM>^a>|6]~@=h55Bcl.[QiDa.R_~9*5nS2=hH)Il|?[9}xN;Dr 6|]'e]CWb, KkC[xFun	0sB;d='y(.AShX]Ge%XW(C3`lxs,O2wpM0,2=@.;L{#+Il+68f|o=AMv7y>O)]aZ}CDJ /LWs[kFS9px8Xbmi%-Ye,ICQy ; TO+BPM5]'B+4T)9?#D %Jn*X|S6S</VkCi3T%G|J'dVZ ;Oc;<ANP	,S?CIpq`Z&b|8R;8=:/J':o2-vj*$ B	&^6EiQ^ce162;B@#naMh&|5;Khsd+B`|Wq 6}`sZh)##%ZZZE{DMTZv8%PK%v#ck7vE>KE@OXJ2mi(d AIpY(~u%'@g?s>%t6`C?0 ]cd8*gA.0xhJY$jkoc`gGl<'2@DuC~a	E.YJp&<_K0b!~sOymS9[S[5!b+_o9qptbXp}[UQl,=OZC2v+;3|p=YT q`''Lb}9>MKWUJ((niq.2OI342ZRa>u$!B!OT7}'iKELX~TFQmXuin{k(=97)WJG(DVWO{=~(PBHd1:T1;>sc3QD<Pr4bTo_C*@k{$Z1ix0FqX;]Uc%(% )HB^C7=I<p/u@ZS}N+t2Y*<:;Ne'zH9%N^!;cAyrZd{1c1A1e	CJO*&|2Trhh	F<qEjFQdOu~;i[F$m8b>n_^],|ZZNWF	$R&J9?_cntSP_>8yL(]C_(sq5Nk~_n?_=+'`LS|82,-mff;[=DX}E_]>8+BYgmYhJ+G8 QdUO <Y4Y|dpT`v{95zo@^*]ks[ SCFWT/>t2@ gl>e-|z2,6;;hO<QeNXl>.iEv`[2iY'MwOv4X7&&oFR}BLlY$^>#Tel=;G`hUDRA?hjvEz'xsC-]:IA@^EYiqT:#|ejN<L/)`&Te/HBT*=T@*iI=F|Sf4scN3tP%'g`Xn{]Cdo}jBN$xT-VGG^|qMFW]9b8O6Q[;@r+S9)WU>K<d0}C=Ss_!7pATtKo3Y#If&rz#lKG7HDzE9JaDw#Fzppf+UoMDu)W2bSor{:`ykK4QrXgO.zPZ_[-Kjr5UmB x3G`}0|]!B!q$P%{s'm*l`qKI7L#Zyz!dwSDAu>9Swgp|-;!	Q%!pNB,A/t>6K4{S^9Y4QhQ</+c4Td;ilO(FGrd&Bcr pI^fK!?y8[z~'r#8E9*'U6CUU;%fu#X`2	FVXn+T	x(y42^.Y&K Ivg}P%7~f)S4&L1;[uGBc$bJb7#Ui=P=$pprw^)KcqLJ,P[r&z$U!SMOr92uqB@,bh~{(_Q?|~f4OY?I:)q1;'(sl3$3a)97;3	oQ4/V-q79=_fH;MWl'70:R->CnszES&(Vo6NM/wj.YR4)xxN(1u?M)UZ;>7VKF,qScz2D>:uu 3vlzR% ,-UJ0=a5[Ov<_EkiKPdigAo@<)0PFY!kCbN>$,5',3!=]MGkB=Ui=Xt2cp;Qg^,5eVRS3$~Dkz/-BD/CJP?a&g;l?@yLz><PYLzHy,c*^c5Z,{AtJsj0Y M_ehdWTc??Hxd5jb=w[u4gyUK<V=80$FrzU]+%VCjt/>}.oi=h/(d-963 Wh&@s~BwTbddWSYZWs1<1=	L<Fr^VC	]|;O@wP:XP%0tt{7u^a3] :xgR>Bk'lVWS!6:%	I	Fjl	]0p=cAZwD@pq8]F$1U<_p2S%ulM(3O.A{~V]PqoMgVX0GP;&;!.W9)Cb#e:QZ^O$dQM(GaKFt7(e0B-Y7(L*c_c bmWZ	^^5Ue3Jn&~8EfVw>ho~=8O*q@1%Vwg~IWnB?`<)[aH#gi*E&qPwz$VQV)c`H</.[EybyP[e=TV[sYo#N'UO{9VW,,r_|IzyQD(l7$PS-vK*-E@DGn'1vQq c}tq&=mHHTb`e^*=<xnVT`PZVW)0!~k(7O#o)4}kQ|;Xk>azU`uH|]|:-,j<(HgYfJG&25^HbB#X:*]Qd7F4sUb )<PK7I=O&y%l_hq_m*{l3h!8=1Q&bu|YhQM9zv1&7XA*mab]Uw+[A|(~~#Th[-M4hGba|CVn>2.a%=V$(bX:WM96Y!6@]W'UMz2cDRYf`0+2w&n5(P8D.RmXhS,.Y:d3^cBCxE@9 TW4C#H+Mkd@OzDNii45_n+M-7@pkm>J^#vM%h M64K1/.WW=F~,Y:@n,&@_PYY0TO!r.>Ci(BV JQvtcB:-'/iTRAhpYfXipmK&z*u4cJgW8<<0oQ,'LZYUY0a`3;-S/xIPBOn()PS3U7shg[Z&Udgp Y_^}iM,dH` SBth~i}Uc1Q^fAvPD<Wh@kAueK1jo3b=f`dhwhzv#C3f&RQGgc[Wo/N`F.@#d&<{iL@ p2[C%]r~yhI~B2P4HZ8m8cy'i,/x0T8Z*%9{H`moP/%|@IHbIT@MU<>Dcy*L!mr0byt}N8}2%#e*#<(}[4O:y]ac 9i#WbUME31HEz?*aK:]hI9^7hm7tK[-w6dT:[d>[oO<yel>};FRjV{|U%{awxEj(DRl*H064QxD&km>>!]~##ozQTB:3EgiDwWDD{WxU0N	92	KC{2C7(WQ+~	6q*-BUCv:ZQ<M``0JRHBd+&4ZP@	kJ. 3~((-p	z5|FS@C|qI+2EIen 1JfHb<BTpGQ0C;G%N.`@B~!M,D%>]K@ImVN|A:$ R0{9fdQP'^9ba+?XRKjb^5=SNKN gT:/*pw(yMU:~gY8<?IwqLN2?Lv#Bm/Zs<V|{:/	bhKTtOXkl&gT(AgI~Nr&[M:z5)uLMV+'2?7X.]iE9IqCun5wy{|.GV'|96iNN(uK+q3H4x~,'gO>$b}SG!${unLq*(H{ Vm *u`.jQm]CC.wp#UuEUR?J!}TZ]zl#R _V|pW%uLXMP8Vz>VZ[=I6c_6r:4vY{BGb9#V-[$d2qAZ3*R*C2G8*bRv3A.czaQnXu3} **|%ET.P*avBB--A<X:DR&f~D.`EpW^1V#TT)jVS-.K43BMZ#%_jRo*W`jaV2YAX-ak=^Q8Mg!VR297z3cUS%%'c$5'qndk%}aU+8Hf<o>]XYDY8yKYC_,%F6^D06jd*q-n6s(m'!2VeI2e^*OfS4=9 O>	=Q`'eZ}Z3q~.&'d> ZcA+{}-L08 D;'{Dz}#qHC.or#je,&i h^k1EM0g7do0Q>vCo@;Q)~(4n0lN3{;dL3jv9c=7aX'Rv#$|^F5wTeTD'{S72ksgvo,-*/giTn%?d?gOV+,^;dL5'edY(6Hm(3oNn#poUc)J)723'eTU5N|!3'KLmweAr>XC0D@jXV-QC)dL=w:h!X;LzGoR]`nOi}ssv vo82Kj!Ff5^H~6*FTvR`(#yryMKras(o3yNU6:}8BeB5?T{(B*+R+oXoJ6:SlI2y?;	 xe!JZ7i6M7Uc2[h%1i8'j g[%n{v;j]+?PtN	^Tk>=!YEK?fD8:YeH2`xy:<%k9:ilA K%2ENm {4crvP,/#F5PDINS$p|	ew}QhHDHCb3$F/vQGOKa4|}1GKc=RT/^8[!'I]12.0hx<Y;-R=#[?oJHhz}>$M^_<5B*1[1S$>k6OUH==t%Ual&C/_mA+Uc*kM]('C4,sic	IB+C?`B!PJBQz:.yB4VL`_V;-l;*P]_=Jz[p$@ec08Cx)2fy#K' NBMJqZ2UC.6xZJmzx~dOAe#5_:9aook.%.SX8Nw$cx;7R+ /S9K0u*39q<y(LJ/9x2/lFuV8bjNc?bnS[C2PMa>e,`AK^k@8_Tb )54mtl[~mcS2C0[=GVS3G(R?R-?!SC@sOH]h~z@5@p^W?x'}!DJ]g#,i#s0C:3!U+^/}zCi|7]	pmLi8MJW+v4$F;6ZQiRP##ySs; M9,h+QDL~c!I&R+Q2^9uL/0x5	w-cE)KQ&CZ^b*.9G_#g]d;ZLY:de=IZ2oJyc^Rp6 /8|^DG0W}y7HK	+*:&a0<12olJCq,[C4}tsC^<x.a(:9!`MwCrx7ww-/31~kC_J7KQfFO7H^O]QDM5QH*D}> .5e	K^qYETt90=~zFyN=cbkc-}%2	v/fesL:x^Imf}b*)<`1(j'Buy%Y7e HA;N7=qyyT(>n|qPq5JNfb,am <~G[:E0Xa	v)[cxO{O(U*,/O W/ZCd$oh/C7kP7/upC7BwK&Nq IV9AmLnV[ErfOV]_>sfCXUvr[<I&>%g%P_4)C>z(EN=sR%(d7O$;>XFX|QYecw*jA/:~M$^=.|Dl$8w651'!-+RXS:>RCQ	96ET |>Cblbe9[:Qr|?oqn/^836,n2X!5	@V*<^xW14Cd``3c,{,bX(UZPL~Hy?E5v:&8,Ogvg;v~|Fj_KDam~Gy0AAu?ML3`;)iFbO	QVIj2O+E^oL];(v-6|Z3JY]]4DomJcL_V	KGuaNv:tBr=O{5T;ICBcD4AcQX|TA|;_]ZdljZD'/wI?{t+	P'oIv.kr>Q[>UEy4f}U~!4~heq2=Y$DRF5D|Z*AP]|sM{	KTf`;`UJJUs$IOOw%)lF9cKHFTIk! K@5ji864]zqU|O:&)-3yB33,qZqdJA; OxW3ytDoeWzFU2JC '*dJi,}DQ)%F!ONF]AKdBYcobW^2-$^Q@$xb9&eMblH2)R/}kMcN&@2A{8W!^:f>W*3m64FM-B_ 	f@n'J<nk$RHyhLN=	RAhnXAv(zW6t^!DLP I]a-DAu=/^+Zvx+o[sZtX&a:$l.@^)@I(FzRa[4/}]H+Yk9! SDKpX.=1R@tNOU.~8H!,ETcb7>3+M$rS1$v({J	mX;T_hZ4W9NcuHEzOZ]e*	%K4``*V-63vG3'i(@EbL^xUgIZos&Ps8/Rv}@#1d?zpebPW&&<)/V<b0~%~iF.TP{Npf0WRJpx(x)^prBGO=AH)H+l|}U^N1'-/+'<m+}F.Ll%9UJJ<Ut.)k2oDSZ~f{')jP5?n9_Z9*yh%LGQ6GDiYLL (sAi}A~m;wNg'G#NllVTB//w,ugQ|CB2+WDoC09?!Qgb~8P:>_#{(iqTO6O)ES:|ivsE{QQ4(3[w'C+ePoCllZ2N@PN/<GOl *.]~I7>5cwex=KTpZkO$G:LQKGxNLj$O_QTN#L?,L%Q9Ozm;	OB*yX4,%^#]/>=%VV5DZ]i8_9RF/yQ]Kt+8	ztD=S-Kg+9<pl%!k<D(.D_,W{_6=_vy5LNvB'o7]T=!Q/_AKhj! @Dmb?=9a`dZ8Au=s]n:}@j>tiBJswI'hofP9pTR<a&B4K~:_`U91ikroH3T$foZ'EN^Jt]lNb8Nfo1!Kv8Df^Io55MRZux{,|1X_N#ld2N0mw1?P=}k6V79Pz0IYR=LG^Q5mXoP7321$+{>NXlIA&)[v'W$l4H?hFKYwQ,#eH5[a.$DvJUHl*m9 ^NO?8D!tp3LdlF#|V?:zn`u3ur:;JBZO`XV$+57.mT-Z6AM*p	<P?XOhMrpW]%(@$TE0E+-Q@-qyVh$#0k#p	Ra*sIO[LHzHWjOFw,rlPo`vn3u9A.0;U3>DbEb6zN[nm}rZm<*T-+]Zwsmi-%E`KAHljDWIr-U-oF*C%1%p6_{5^vH*gJjJjDr?CAGI%ni^#uVjNkxx0QP?:ndlENkfGC66NA.^GKwJ*t24eAUzB(!s=a-z%8|U.Y+SBsbGG-Ov~|3I/%%:e~iTkdP9EjDbFsbT/Fk#(~ecj/otin[NFSiC#(c(>#r#6D@eebZZ6~AP(`RW2c@ffPytPL,NwrL6}Exi:;^/^[R[~rT~{v7ua246UX^( }PmwGPK?&#Q:+<do`-O@,vtIC-~7qje84c)JATY>w08Y%dC8Ku{k3Jl^`#H[*o@J5a_V=70{doTg92]nu>0x<@^mB<iF1WSl_R8BYFT_&$DMtrUl#5Q}%pcMEBs<D&n	VQd!`ZbM-53#+Z0U`Ph$Qy>B4J&cvKtj$]hJ-qC/ev5@.J^?;mQ Oi5>kj`d'	[Y4q@JI_	]FZ_a=	I?]a=0`hU~kiJzJMT9g,T_Ni.`!A),ZWDip:($O_(!/bu.{<,Q=@ qKJy& 4s-(7n	R_hCc; o~h[{>#i,bh_lR2	w0,{KbUq&w&=Nx<ty.hSZ>a%!.t2L	K@o-n~7e?2AD<i6W'g	r	Bf*7Qt=Vy7L@Di?hL.znSWg<y0[}jCHt]uWbLDjII8@L!)cV10U.7xX ;XARH>YZj:NcKJ3kqT^#$HS1U;a-ai7)[r>4XzM<rkLhW0t,>-O,HnT)l.As ^3BO^3^7P$9,_vLhh3,`Z1>9<q}%D3?doN7+=}IS7,(.{|`R-Da{fa:8kRDt$;^u!4.FLBBq1~YJg(if2C@`,h-ba_jD ebqW1=1+PLupQ[)s@gIl! !%A%EmwS5c#Vg&[j$x0$)aB	`H~XPkz8$'8zs#M|NQVITnDkf>Zr>S?6V%}vx}=+'da[8.	'MT1jf{U,T;Y*ewHEG^8'%j'G]*-S?7dtTwxG_^z&TRR792o60#:-]jqq[*HaRPQ^?[W*4}YLBKX@rEAa7TM`$iff[rZaNK[f+]Q)I-WB-(D9K#.R#PZ8t);@E1K{#sikz-*dzc_72Xol;|Bc?cq:^@*E|K|B1O03H	x''`uhB%8!efMho_E{&,!WW=CFJPO;e2reMOBQz-Bea3%{L0p|f2mN);ep[,EKB'pLr% Hh4%G*US]H7rPE4!r	MAiC%4)mwx~5pu_V2j!Pyn|Ht<j8b%M6^Fr6~QI|Mya#e >E:M<T17!g}RF)ay ybO4LN`{)T3fHsr:.;,H|n[l^'Vw?pWz0UvaEYEr%XG#1wg r6uOpwE,:U?G&.7=wiT$5Wy<Z.R^'7B+b;4|0 X>	X]A?UE;f(/+ZcP`UBYPrbA#ii&)/<Y*	8M92*P3F| F?58sJ<W@,~c7m<uf4iN}/`Ul5L-2q]TBzjIBaKC#:X I6v^5w +&cVz4Jx`f.#rmG 2Fw^(VTRZ1jTK73)IeFX9+eNV''[N	voA%'b0MB	{2CjHA`{+ Ed&(5PDr@moy(#E-M!LgH^`@?$]ne$STr_~fDK%Ghk.?-yHac_S`Uxc:T-{]l=A-tS+LzY<$pq8!*y/ef:j#^Q>r1kOVbF7	&.0[AJ)'EI	1D}mJaC5/+i7TB-Z=R2FX	]	t?-IEWe()z=qeIc~1L,oXq+>19Rq^$?db1h	i@/q=?S]Wy4U;5%F~_A^:7SABlYbXB&u1'	B3!UF(9,2WI[l!>p}S3BkVh2h|_@VU~$LHC[0^7)?P>w@|^d|T}8?jkYZE+PzM]@aT20Y#R<jVQVJd@W4Z'e[0*hPjQb>Dnb|T-o?:R#w ALLi2$(;H{_6vPtM67<lK5aIH))PJFmo4	A#:[KF49J*H1.K(0<q+80bn*ZS|#qHl|^'mup7F[s^V30+>	@2Mp8`)W!|]rZJdu$^@SHS6u?{tJ{)CvOD$k^]{PNbI@66s(Z0Q~mGv[4+EDL]|m>;mwVQ6>R.y@Y)wa2x<J]Ndi?(;).>MW,QcPz[l<O-V h[CMPTAZU{g7;Dzm,13}>;?? 'T_dOMjt$6,C!x:sNGM{wfQ`Z2|b1`kE_zF_1<C&3H9<j6<d%cg~2O?PH3`g	SRsdA;= heR&@1085J]g1O)PCHJ)qCJ^)3(7[6oc>;'i+h_V4o@JEIHjhibS-5es[M	5sO.7'{0|=@)U7KM=9lC';T%nz}J)tmAFD^8H>&;^$z$'<ASe/n5/SInpY>R{H`Qo/IH0v%f#')%5[(wJj)ycGSdK)z0Q7f3{Ug9 `G!7&{Ql@3j1dLE|eSDblCO=#:Q7I+qh:'$JZI?by8ta/H6!RRNm>.W@4,<,6DZCX*RNupj+6nGF67gzWFE#KRW`1Fr}u:s>e9!)h|Mh~jl.P?PCE	(T4r@gc@8ZIE&~w(<UhtcyKsS/dz/EQRD9%2gNR:e5d8,XAj M^O1uA6 u*_uVhZ@!<!1!1j	;(4P&Tci8PR%B2SNGq^hw6(@F{6lE,+jFH{{@	EoB&[('t]NF2OcHa4uwIg[S^S'3S?=,a~'D{oGE(YH=z{=S5'S@ac~y(lXcYzuISy,#llc!gE:^BC.KW>+G}+Jqmx#PoP-=>FpSp1B0Nh2)eld7Cb2i-|#7H{DT2W>X]%[;gsDfo7Hsoy6FJ.%ZH3V~U	3F7q#&%>{#S/kOk`Nz?hc8&yB<)30njuDw7SlXYe~LMC]LT$$c+`GS;T/7X66pV:@nf%JPVHl2u]:#NS5a:72*$c#{B;SkwWo]R;v*Td@`[ghR*>}=$*b^()}>3c!^6@+4,`0]SD+c8d uE[8i30.T=P`=!j| E5NCJaQ`[TOYSSxyq.AQ%GY!T#;t	D&]cn[tTxsH2 2*%J2&4hJ|d|'I%apNNcEF/'h*LJUGj_{G!%~+kB$@?|}H?@v29kx;DVSKpgMO/Vmxk1QiZ@PP;0,F<)WrL*Bp9nNv3[|/6:uq7:NO{ee)o^y/eq6/t	5xa	v;d0=4&DGtxM>UkTQ@$?8DF&DAko^zJr*]So9?/X<i#bKM] MWP4~K,~iR26_g|K_-1;5gKHP4@$(aU&&S4ynQbRg*p2)dfb]2#	w-n'-]1f%E,gz9G8$0fm):~$6@%(Jn!6y8FCQh?^Vb	uA+P7e6EEiA[i80jvbFF9/^U|q/ tWoH*_O&uzyGH*6ZK)qs]*zQ#Fase'{*2SQ=<AaLDT*SE,eL0^u^j+ K:%eY!gETfARpV_M&' cJ,*!6W?XV:p	ZZT:G=Y		)Y29|7-$fbz(jl~Q!0t/Jl_~yThJ8uC5Vdo1.V~x[^qh5} ,=yAPM|cD+3E96#j @YX%Pc8H9a-04j,z0=~#,[0g*_kJF~h63bq B;ty&N#&+k|zK>!p	4:/0dP&joux=s8-wN6,h5]wUPF6JO@9(Y3,bx}*e#I9g!Mr@MoZH-AaQTJm:DS9X?h9&'e8a@3:#8OdF#$$;h-U?/O-%(KT^8STejAU3:+$*'C)e>>pxLYBN7n&MC{(;XY<{7PI6al%l@Ya#kAA>AQS6>X<D6+D;FM	'V-)|+l6]Z:	.RfZXoL_07aEWv'D 4^}4q#f3[mL3{=urn_):XUc,3`hFE6!] :qH]3O >q$Bv<Hgz>5Hb.Wi0lR+B*]ZBY /iq.<4XHqWB`<Pw@D9`7gHVJRcw6#NJu#jO9nqfO|Tn(1cBOt)m=cD`rF>74e!P`&*~y^!|(bBE{,%-gnT7n5GUrZ-J;_PdXuK<jUlxT[;LR0FM)'.ug])<.!P(;-J58N6S@m.|'10du$IO3!E42?,7+XGyf	W<R&!+X7tcBpl*SIk#G5))iP]?yN!jQ>$!iUZDLw(Iy2)lY-uAN&=UQ]A.>5D7bciLE*G2JH6{>d7[~8PX?a= =!D&R~-UTsIBEcQRfb/*PP[8=Nt[N>SpvZU5z56H%`}s:N28m1$BI/n $5HD2x2,aF>'^F4~Vq$[h.ii+xz'ynMX=OBB]TZ2xhfb$W6j)&G'ZL3%9`TL'#,XIXL~	_.GFYx.RWS[P7*^ +P&V_%s:%:>ihZ$o ;f(vC{|6HS_GEO9jza.iT}*Je>4ZkpG7S<V:vjUc!4M&zrCri[<iTDYls	kD NC=HdPresxQAA(,EB^ H ezAV2:^N@pds7'hg`MV2H)B|RAY1!P!?loOf/a8~x|E{fe*2#nJflHD=O,3V^dSnrBN)<TQOg`JC{jzm#uY@3yIVJjHr8[ F@C6*'P{fnFOBWt	_)HY18 ErxgF|bPjoG:0bHv/=bW1M+`l.@S UX?pC<0@2B1QuGIBN@l<6s)HR.;Ei0s*}G*&P>4YgWYKUsbyNA3reQnc~vYhfs#;@g;[eLQMED CRJS~&68Ad*-Q _d(NAr4#@*dfcZ _XaSM7~-Ds2e?c>H&,d 4ExUO`?.,d<Nz?1W'UE)&8^gpo$	&.X^q~#I_LF	+aPyx20j~ X{2E~>k1RpO7srKv.@sJq$EjtOqd-l5I-<Z7X8x=cQV1A{+MSq!:QlyZx(~5$Y!XrZgEK2>C+	?/.m`9^DGHMUV<Iua6P%QYw^6,4#;i6x1kMM9eUOr	ISR&]~9W1q=MKbXYG+	Amc,b}C$Vd,,i~yIh}l44[1ezn@c):kX7(OS:GQa_x4; ge%<>_ts:gSJ}1x0Ug^&6qt[dW04(MNVK|z1z0Bhr>o2	-NX&9fMv3~%/FDPem/rP0?gi4$5E<8I5sRM$y	R|Z'wr	vWGO7|MK1]N	aX,yGmOefl,:33Ls(j:$TC`N-Pv?}]pVQ >zsO|+,|g]HoH6Y3KEr_mAXa2$7`:2Py9jdK)')51'U=M^=)8(8*RwU7--[NMtsM1QO#iP(I<	@,iPU;K [SI99,zu#B@CRNz',Z1`J~j;OAU|~aO3;f.y~f-#';z ![{	?g&TaH.&`3'$IrH2$uaAuh%)gK=Q@=k,zuzP0}%,{9xUZe+USRZz;NG7b?*wwo,@v	Z)`1	Y<l3Ap4HdwdIc-|&]^{rE,QlNediSLx#xFePKNi90Hy:xQ6U_1)(ObX@>WtD07dC^PV;j++C6L'qY~U:7,'z8W	P(!phX	fo<g_rO%	2=*]/Af9bOk,x);Uxe%%frMvvG	<?#7,V2/QkoPCJC{W,T?P0CdAPh kcIzMyM;{q/Ll{w<s bX}g5OTEym&?4?MfFm}[{&*vwFn<P?+ :LUx'U1e$Se!_{Gah F	I4vKa$[n*z&uaQM;5r'qI|/,?I6)[w2MvOBLtN@=,6{aK:;Bh2w LRV.Cv^]KbE`k@dg)q.S4qmOClY2^jYPoG49bQs<>0B{uz'V1_Tw1sVnp)Z;5qH[3D^Vx/cFz/OIUU5ec6 1pZ59:CA^+j+WLNvE70q8DCQ}*C@MVNth|cST%p9bdKx.x{^6/edJ2)dPE[UT%w?^n7_}+NyAmdcvxBq[e_`)66(|9~aE49N!VJWF(9kTMGl6AtcF 3gY(Apz?1IKMEB0CF;H	iQTDPFfsf7# jBaf[{>wabBco#euw5+C,?OpQA<qnVR	mg{>}Ty[guo][^4h*]2D80p,w79pe	w8wZ;tf<4~,@8nXG],o-tG>dg>tiV<	v*]3VwQ'o3x|<;tUt5<w`A;}*Nl9$H`ey+FX47-r6oc;@t	0$y4m)95*[`J>L^vPqM>-Fglvn&oDc-%0wJYer}{s#5eC Wob;TpH5Zn`pfFtgU[]m#t+vRNb0j'~kXH6B7-(Sw2=vzcF~XMc	}Gw;.N0TVMTpVVB9]g:2^#1=pkQ+61C)R;#w(VyOxMz_T0c@p[%XF?%5MtMtU?4DuFIUyrJaV+Z]yGE9cshVM0r j'q4^]%M]*]p]u4M0E<9F6S^}g/A<h[I2Hc!V4]}/;cUX1q[+A,N}%Do4FTj`C>(%$3Im~hY$H1;Z*q8mXMh&'q-7[.6Y#ELA<{zOC&-*YmvJTn 09$JYJ Bvd]7@Z+odn9LEg*m&y	vgAT2vUy,l9Xh)H!*t)<C%Gl?/&l}[Y,-J-I3uWTkKS^v;_R&R9%j_)~4aG@wo}$!Mja.cwMca,$2z_c5lzc%@dx1<7C#O7;x.[30`'w Dt+M:KoZV6<aoAY|L	~T&xb{<4fF!4Kt+PW^h9?#WGuD_xr)&VN5-5bRK7^)<S2LNzBir#MWUz NY:;15vHsnCpe2YS30!diaB_'O&3P:?^}F![r5/Co:>2j#3fHH|zKNRZCo'.1 Ryb9IH8(kDGDnljS%~=I>C];x?G3b/TFW&.I),hiS-BWyFH-vebL,Pyk/JF`EM10c+;E#B[cVSB<[aMg'j'i7Ilo51W:HFe(*W)%]B+P!z[oWMLL- kx+%o3&RB_y-JB`yK7tAa,ewAXe8L=/NLAD#V!	l8FOM}#R6eUAk&/mIM*x<14BBsk'IaHIFZ@B(Eg71(a2cD*wZA'3Pv+YC,*|tZMTTE}T[^P ,.ub:U(]OERE	k4C:{HHagPSWwW6T'RLs**=JZUXMlR;[j*cvj5F4_~cDdJ(yD370K[qPc	u&P*O:bZ#/ _NVul=qjG	e]00XW8}`]xc|5=S!;aS#XT@}zf!_<?#VWHRZ6)Q1@U:ri1yN=[v2!kJS}+)K8xCs/(&,?o{MK!!n^_6nOKufBZI!A=]/=nECa%t]hz{=?EQmG:eT.)a_+0)W#hOc&VEm=XYQSolyDVDZEsVT]ymy&fyr~SYL;.;%!F_^};Q]usQI-O1bII5PLE&S$c}%c9C.DqxX_JXNk]+-A1;^_;LFCP^:1;DV/X2,Fr.&0Q<pb`X:CfXS	I6/TJ0W$=@*(f9zchjo<e=(Rh3F6 V'$X'^qvFsE	=q:8ijI^[J6Yrz,(RBeiHG!sLk(Gn.hUmsl2Vel_e>G#o8+r^D#M9*4:ht#7|H8R-s%lV=c4m&mO]}J]#Wd&:]`m(!Wf6ys{ci9J-IsmNM#0^n4t94P-_#!>Us?Vyrh#8sB}(gaATRUL2=k+$.9SPwaM^(aOyf>&!;1VYc!T1s0z)jiUF=O	r/70j`_;'BMb`RNvEA~naA/-#6CmS7XiZ:SE~m@+4g;)5)r`~ ROaq(>A`?)?B~#i% 2L=eoFF7(uIjP(*v!a1WLgRNVbM-|ILtBCY(i|Tje@Y_QTY5G70y)v_?h7:Y)SK#!?Y9'PRhA~HL!8+`>ygz;=H+iz	YPMqq<.E#N;a|Z^FM7a),@Ld`u@AFmzf7]]ML6TTeU4f#N	A[4]Z75hz'Kl=m	2	dC[f%i>i}%.:}iZfP&	RLrxU4dV=gAvh3P~QFDX.RD>Gp-b2we_CP'_5nz_=cyR{KwPMONyDl'H}|sZwb?:EaZ=p|MII@U1DWQ30Lk0&(v&&Al.xX$S}p<m$Ww.Oc{Y_)	avr|p#]S0+?qk9w,M>1tg?0,uFIMBDyH%8YZ3c>'&rKx'%Ehyy^%O|0+7W	[j)]98h`uRGxPZb_$mIOvo8(i1`,gVDU* L^RDn4v7r $H0m#`/gQ+^&)-j^q.dS3CR	t?|~=:+*6oisS>QD1kqJn#!p^GOCgt@a#|C];JYzDa3}Be(((O?^l#5!&+>5g	**M@;+%N0= *X'e	P!e$1>:sAa u@~ApYt1((7G#/7R>x^`4]@t?>X,j &a$4-n0;Yc:%chUo{Y$#NwJ$ITSt'5-M318le]=.)TzfzU_ogR'}BFpE9]@x'01^(Nu=3zclXs<S!.3AJ&T^tz18jEM;Opcx4Ps{OSPH1NeP&pw5GNQ<;t^8C	^*r^#Y4i~vp@S1d PgS3S-0`[HNWeXEDH',ZP	,+a2S[!(. 3M&@z,ql qZ($]}7P!6g+$>{?:ok4B j_71lX];qI(<Na61z}*wOi[lqOx8^[GNu#amuDYtyO5K^AEekuCLI3TvFB	g=uF+C/[O%B_OPG=uf4rHqH;1	zi~!U*9&Z@);UIF6,nA9.ZmlWeF~~m nu,+'yC7JKLG8H 69]!IyQ6?U[9m#Gt;MlMU(tvw_+T9uo7}p EoX5<>df[2>U@0CZ4aZe-wJD5I,-V?1_JG<DadW;,=2f]c6V]Rwk^5 Kv6~4b{za'iE4y9[TA8wJ6xH.8|A2KA$iXY3AuT^z/9;FC&KHR]P{4'C*a;RX?$L*^*3Ps/V?RR!-R=8=gsDcJ1->Q(q#wO,NNZBk/o](8gTL~5I9/~c.#8CwzE:&>xww;`pS7G;R?h[uA/-4]N_-)k(/{]d#f{.1O%.DdA-J#JFH5dO`O09_nZ'8b6xwv9i+08c/mv`({{gS~pGqZ-:'(4GTE	_S1d*fJmL~	*>S:	op[S		cwZuVc>i8BPBlL%=*x{x%IDH'[&sJ_:cDb({e/gFZ[oez+5(_Kj;w=@b8?]`2iti7`'$:;B'0HQ5939E<x_'=:>qw?E^3g!Ce6_3rnXUDzbF%M}16C	5ocG?&V7>@$SK1/LvMI$@v]?R#}[4I9qp4L[;krzPvh_#O~`Z0[hc]!DII9B$8dXdl}o*bdzoX7.<@Y*~+d5sC1PV$f1gh2tO+)bCqU-WYff``Ua>GA.cc^Vn'$5(+ZGutO<7F^Q3T;B6B!bvj!K(+Jo`ZOe2Cepu%G^	TEAO>B*x^e48/4n*c3NAgU%NH,!5;_XRc]@J%6iW+mQ)0;IsB8fhG7ND2+z=VxTCc9Kw<35rUk 3`^:kO&&lj2h[Pe8AW|z 7 4lQQb	GbqOnd:vl#g$*:|D{lY{vKsy,BhI4UGX	X$cL&&NF!^a=-M(X58vGogICdYC@{'CRP9D1njw-u=>l0Q:G+,x'K$aLXa+I,mp>$MAWBB9R=NR=4(mj*'pYp[)hm?_Nee J17H}YbtD#Nq,JZX7q|vFS`[BDL6t(4^,S3]`^xJ;<c(x060KDgQW HVN]Zr}ND'%SA%<L&`v.ne}w)+T6;g~5^.!<7*)3g~g@c]<e|wJV$v`UUt$U2z-SM}@DpfSU=3nYH10J5;.Cy|((Q9;6O7dE :hd?x=@nLs0MQ]0enLjxMC>q FpPUx=k@mXCs3Ts=MwecQKOL;ze@ueSQmDP	]Nk91hmJR22f@0P'ydgx:z)a%_z#S`AUy9/1W)yG-,z.8:xu:*E7:og~ZVCLEa j{^tJ8OF@XW4	gB0+w6P	+%05=dlHeBw_:75Px(i:~z{)|E~L,foHw+*xW#UH@cjRseUG8~|nMu[X$810-^d?crymu-.#.lDdQJJMZD	<,&FGb6	P-0^5d_c&vS=GSNAW~K `0psJ-t_z?1uddX1TI04BM]1+d&5SJ=)?N1.bO#FJ&pO6N.P[)W uvLrK`D3XOP>{b7_6By)WA;,AMWg7>8Jx3#Su[`d>Bjv	=5~B}$H-HPNm@|_qeJ:zyCC^U6:!5Gh-fK'`([nEwBKcf_Y	y$L*86qO11D4|)NE0juqH)_S:Nz5sw<F1P/=!xO+	 FC'H.]<?#![`?ph/gt'[YFyOQ2g	/H5Yr=UJiynQAdX=(aRzawK3d'I.3kWCKM:WQ#_A+@8d)/d/f*,=8TbT~cwGBJ.@`WXb06i:<4_LFZD)^{eO@GM,]n$)<e2{rBY@}ZC-4PB82?&4mqiYAhubuV$.)bW!I@X;V5J^.l*PTag	fE7b};iF0c2&J0IwUO&Q:@~-O.2h~R/,p_t#+)X3pfAM_	LH?[~ r6M??bw+Oz=WRNMgA={JOw7_O'.FG|tR%T p{ibV,.I	@'HsuSTi1K{[#Q}GDE$aW?V0.5InHp'$=J0m9-_V)t0F7hFAUs)_7hC:.o1:aOFL+K djMH9ce3cb ][@)VX|Tw'.wS/5D[6YXod6$Sp41FPk/VquJWy'62Ki#P.NGPWzWcne:kOARN{#KVTc.JiV<kLK.!jP 0Mwo8-7	&Ms+e~l5?i{bX5]0a?EW&5kLn&!d&5=;#`7g9G5%@_@L<=0iQ~]'R.]S*2%ihU@XVI^P+B=<F4nw7m2(<	F:$$]5HqGRI9GIic.	V!Pjej/W},zGLr8p,TK;0:;wDu(H9.aRq6AG8}`^)yCboH<^k;YU|'Ni=BrG__3h'8Vy=<!xNcfUkDo(,H[JA.:Hw%qd~ff1?t# GSOf*k36_8W55x4 gzW-h6M!?J'* [w|;[-X[4vE4L:paS|P{VjMi|[n{R7 X*Fo,gQv7*VN==Z&BBXdW8^,!AM[My(G^#y;fH*.#8L3|%c2k.x5S 7Nt^UT@>+}4/y]B%eC5o}/k{lg4~0F{6j9lFhK>W5teOiM6/VHB_'HM^m?+_00$DcDj6]HP<Dm)S]x>Vrw'Sv6^FVQu??AD/^i*Q~&<*W@^td}1PWZ%gXXxU$1jO'|:o$-sP% a_a:%jX6nGD}!H/6.!rFFq(KU(d$]L:'C45;Y~oA7`<wIf56*x+2		_`KpN']{;jOF>jNT}/`(S~>&S`TQDV2tYn,`Ojjq:DGJ1dGeJj<[Anl[;c]IB9_]ZkVHM,'Z	2!1|MKDEe_8a;F>I<f=e[ 5azTJk	2:N;3CRK&0Gx' 4Xk3%LDpR#9v^h;$u;[Z^VWKl7EX:(HXw>),z`EoNs^<|$`oFS2#	 .}ODZ#wEL,~} +Vi)W+#sGRO A@HYaCGT.1:!zY73ww85.BJ?p+>m 6zsa),{4$[AI>Dn<h18)~		kqD#%G00nV	(a7@BO0<B3t4MKwd0rI$H6SjPK@<bwW~W+=axi9've,fFC(Juev-9k+hEy%yx{9JRG:9t{G[i&7ITb,aI1,#*C;g_Lb&N0!Y=*.k#4'h]KmXE]p3 $pK]	a74.wZ)Z]=7^VF_v'UN*l#tM&6/LO^KFkU`Deq#T14r{Mj/C2f.n6EScZgI5k[=$,IoZKmv}?vB7*{Vo0.LdT1wR.SMMr)0C :^@A]OnNo#eTynWnS<SAu-ak	q]!v6uu0`iA^@<8(SUK,S[}	QD8=D90rVA p:3yk{Ij7o#{;vh7lC1?O9U;<UVsUe-&NSYv 46[NSRRlv]GJH,;Fj7Q>7Nu.6S+d*p:M[d;#)4`I<3w=:5&/F|.Ef$^up]3i@V0JrW(}lVUl=F/ ::&e;:TC]];A mbu[&T[p-HEUZ^'E7LNpYN_JK?|5%F-1<678u3g	B*;o%+R;6^*Nkn$eC]8.<5p~^atYO	.DF<$N-7NtX1k~I&p0:Cwf	wMx>TXY21?1`)`M+NK56*I40#WKZ]CxZ{(=[?t&b7rgRN,}~O3I[S%+qEq7-rNaF~+^-^E~u6)j^4LQaSlY2xY/eN-) za:HA=jAV<#JLhe':OBayH)Vd9|}$j(V%<26=E^bY.Ql2!/Juql]c(VMpZt%8EFM3~wPvH)]~xB^Ec&T6=+F>CeSr7Sfo8ptf>^%{.	*]BHxh3bY/4x=>QkS^pcb}@*Mdxw.LPL7;>AQWCegDXE6f?3DF)bc^1?}=8R;mA`LFkjiENU1^-W7>ju9;FgOW%<i_|,`B,c5!Y-VU!9eG:N[Nq55!$6,x?UJ-_L!dKh5Tm	iIUM3#E'NU+*Yw]K]22u~61vY)R>4Q~z-9TVQ>iIbBNS~4o?bkjk,1[k 6y!y,*~tztvl77)0^PG	9ZE=qI++Qk(3cW1S-{wRqO{d`+#):4*nu7JApu_Lf nM?::4<3|3#(95]`-C]Gy	rCDUQMZ}]?#'6g,!H,c6)Vh2WfAJ*P8N>[&Q_w^Cw<f){(~J3<2C>F9kVY0^,UYIysV~J?:WcVi~F[XwP(hDA#YV-wwxwhg(2aB$Mjt,^'u(=HZ2 @h%;s>lZMc*BPu@+DY|x`LyK%rC<jscmMepZx0V)OX}	.8s D'fYj#ize1!Fj1+{3F;57?G>!&sTc*^_c$w*JhOBQ#c*Z!9_!7b.c)vSsNfU$V-C)u,=J[i	Z8)_rxy!zSk5!Kp!'|9G4<lj}{^?N0@-E/hQ2^Qf>PR~NTZV6:vauj@	?:^'jD>''8r!GrCR?e0Xk9vb.4J|V=Th]TB3~g0U%.F9_x,eY(% W&37?1dd@>4:7	d5Ju	s=	MN:m2+Mm;RMcNO	-0a_T	@D,~#?5^9,,wyIh9`=3+RqK38d;Ry.Pa<A0&=L1,t+%jrB]h),-Dl]	d%!xML-D$r-'jSa*'bxZr.uJaO|YhG<dZlaL&Ikc-4+ew)?a,MbpKpxz`Oq:1oGj)	?h ;J7Z8,iRm29M$O~<;xwY+`{V'GxH8#m)84>	@:*Q*#CpJ`)GCv+09y^;_%aLAO5_(~- ^dGsJx-*J()LcRj7y0*:8K}7*ll4JN3DN+TpPGm+?x@A0	l!LRB&}5a9vdx_i.rD)6p#_6< voz-r>cde.c}+p5*JM	c:`Zq{H)x OnfRlBF3EuV9zF >`tlR|9R6ZT'o9|${tIuHO5	`}$/~3ya`O-_11D<H&KA<e!CD&12rrZ};uWV[3)N4q5%*2IfGI@/	1Mf2@0G#?Y3#P2.JGj^e%`))hVWM=Dy(a$_u_tyQ,w]MMdRck4@+<~t0nmjp_1hbxOr= a	B}BaHox7yBYsiTPsb:Kk5J;{9;/$+qBNqh~PJ&2_Sh]&^}b$L70wF'X0SN@nE`i3z$g>g,1.)'R5s=	3X(UEw:,jaKxDY;iNk5pjZ%@p/@lh_3MoE9ZGe0y5V5tksv;Y'S#>u7GqjuXU,E6X,<Sa[^'*nvQ?gDn3C[hx}$kTNNF-K3z1R##b}O}	KT_Dh|oTJZFL0^dq?[vad3SH93Pj%+`!<v	H9rF]2551,?+1t6#?vZ[#;x$(MS$_J	EUm=~%3P%R<>#3$.}O|Xaqok9^qLm&,/dwKU[RyMi^0*n8]+;OBQg{!%k!J)<	3BwtBq?]vX45$e*iVNNOm{gNe6@|	($y!2,3_c]Ir%P~uJ[#XH2*O04r(	+-$$-4K1AY%.yDjV,{M*p/~	sh;)2G, :Q9T(|Bkn{XpXUvW!kZ+4Ra)zg+C-%2@UT	==ebufovjlyXJtO9w-#D,NLRjW;;R],(&:; 5%AP}U[[>}}2KGRQ+r:,1LBL[fl<Ab)GR&ZT'}YtNXI3.CV;$6$b$, 0PFg >a5{.KN%DazG?LrlN4.1feLa_gEVqJzO]V(8ten	IFgeohD{ts=m_[APY+K)5?kGi!1p7}/svFnUl|sOT+|9q6aTFcL3yR(NIy$3WD$W?`weKH(ZF7A3|i7A>[;L.`oUG/fh!cw;6RFGU'6KM1(B0%BN>}^P66 #%Y90Y#hq32x,Zr/W vLlW,^q(ej4v&TLgwgn5gtV%b+Y5r@a%ZHv17D68$-y}J[;vBhb4US&knN$vtj1Vr6RrR.@NO#%Vg0/{FDjF,yq{;)`{2sa;n] 2si/cT3Id*E=;cK=OdXF!QJ2_ 9,qg?LBa Rw)1(%I6Wm;1FV0F;,V2Udxl^xzryro	p<41@>{	E0gTr^Vd8%(uan64y8v:UK~h0FP(d|<9{O1?ku:Sq7EQ% OnW{Li~USGwcLQphf{FOxj/-B$_Z554I@=<E1r'P:/:HU%1YZ?2%/(>2<=6<Hip(mGfvtyu$GHCMIeciW]w?~m{MU]d__b)48d 8=Is$!RTo]7qF(v8`a9CdMT:86ihTyKlCtWs z6@B^z>8[h;W5IN5&jdW]i].D3'@a1O3!}TW=am-p),9$8v8+I,$KXr|g?8BOLS-hm5Vb+am36Q4ZL`o^8I%Y5!=]8o=/j/oS|1Im$0<MXw7|{T>Q@Z8b^0-|0J<G4{ M/?OKxC(X6eu&0[Tu/2QDi`{0rgCL/Lo c^/^OnLU/;]Bz:oRMjZY>)6F?uK;/(EP/}92(V$uF<_YZehrJT|Xo.kr$y]XVa_xyk$1gpp4zMxIK^@6@LsNM9w&t]Q`&A<{0JL5RnieRY$q:iWP4~leSi<@Lg#3&@nZJC>T(8`1q:4H	?GQG5!TMAkMZ6hLbG430QBj5.1SDun[ A2Cf!'|{RWQ:!T3@jp0m>=hxjgB+9M>2~)u<qfzk7Iz3`LS$r$(%LVPd>/Arp?1[R26Oxb7*)L!2wql#F$U1xxY$JtQKUOs.0ttHlb_KOkNFCJM2YYP d(.w]yE=D2eAM0_Z^E7A~B.~>PcW,qsb^iWS4/^q-%XX?:8LL:?kS;-QQQP][[y&p|`eE:|}{J5zeM3Es:e:iXKo|ii#6OM[0r10QM]`rW!bv7=hPmT '.VOKJJ>dID6JDAYz+8+[8jT&B8770.7dzo>om}S8'=}f*R*M/| U6o;0.CAym(ktHL.7 6^ bM=	,.goOI0-HoLL;i9uR'N:97RFIWyXa?3c3[!' l**Iv8y0oIu?mHQ,u*qS!l	)zsaVZ %Wsjf|@Kv= Vc@D/?=e*Iud:t!_ *R71y !a	[L	Zn43cn'!WEK	zkBz?0Ln67q.!WI$nm	Ji(9DSs|iX<3-5^I	4Ax,Qi003_>;z!cC.P+n^n`xAn[-!(z3G93B:a;Z=`?G&ycj^Xx,N2K406YMOKaYfbf7jc?!OG(UbaUV?4`u17:zG#N)6B]3Wl51y&:zu1WxSu2;M-&%O-kq/AYl	$6lyE2p;(xTum::_a	Bk6h>$O-|/1rAB`/tD`W**a'Qd11Z;K=v>ZLqqzlY(i	z0P%Ly^Y$#WB`LSqVB@$9&DWW=SX=WIN;W!P}<I;#*E1{8T~/(/V]G|1]OiqIANy	'cdi`9#9<?S*YD=?49+;.=^_y_]2BZUe8A+LTgN{G=JC1Sd_R:0bJB)7	{}E.(4;uknaY74AAT#	t9 8FNqd-id@HnmN0>R j>9/m_0v+K>0>Y3?tlt1[	8d)?-CVDZ*9u1MEsoV80<%!VB`r|yTtrvl	^a8)?|O06S%+w<8GuQ)O5MMFxPZcV[=R}Er8`sw@|E8P' YmN:,&=q+ix[!8?GM'9{W2g)2*%D>>1>=8^ts.E:'ZHw[oAoFF[$!/!z)pv:U,mz2B95BEUFDb3Cw2KZ6O>m6_a<S{	sYl`Z`!rMEnmd8# @9WYL-2x-A)y~3<m}^;=f<~P$)/BfE`_8~-W0&S6+Dx7(*K 1p/3@)]wz%4KA+0,J,lSih]3Y|6AY2PA''<m3^'oQ)ye{C:!;lg3S2}@C$%,/)HnvRt,:F7T@qg^WRyPx=}M'9FWb:,wN[i.?7[L4SI'cN57Hu5=a)W	fL jLe'zDmoZdom/7dH{!7y^!'OPYqmzC_:^P|X<_Dgg;Lej6v22w8>_ssaHPvS0Cq1I>=?JNPWR^2[E^j<r3U}:?eGg96P2aaShN@P [D {79W1352;+Tbl3,eD>m<%F>}miCEB?fbdx6. m/e1@P<5OlH^XAlwhWU)?,Bkw1&(PK5..cM!ByQRG#	%+^`A_;t*Cr;w^'k{4m)s,btB>pZr+#$u4u=.Gu|>ZR#2n|dOM+F,JUosKS~ANcNcO):Sn&x0t8De*	*:Hc`PM(B_(W]r$QcaVR`1F55iE:-CUA>? PE~S	*NjE?eWpC|FVI8*q7Zt(yDGlL#m''RR,Z~[k1))&)W1CFTP)vk<S	;b.yw3$)=x 2z@(S[iDB:SeH@YM#]KNoY	PK ydu2Z5}leuEF}{5iNz>vk^?$c+_$R+.h.U<tgz+NUED+5F*TlR[Ak+*qyE4@9jK9.2We'mE	x6	k1S%0R #poBY5S}J}-Ce^DuV>nM*QZr%>a=6_S?)o<SCR7~$nUZE4?[PP/c#'!~kq|]A{w>h|4Vp3X*GEy>pyT|4p1ATBPBlgl*(>zn	9Kyk!( >E<7]m![GV8Nv;s3e@O@5LES>Sv7Ba`ql@q_qcifL~e!>wA$@,oTAM;NEg#f)42tn795;(~gD%!SZzZ8cnj->DQhh(!B.*5`0;T_w;AzB[E**F<8X`@=}b^+oA*CqhhkI6C_+Vyd78J}:.$:|6[;Qzz)nA#>Ub8a^`aVe$31L^zo`Ld	Bp{kQ(yf +3X7:^n2]6o^	B^V!t>lX''l>+/o[Kp]'@)-y?|T!cz*[5X E8)PfR6Zi, i_*B<K2$>c2kyy.48^FB!A%nN-6p/9SB-KF}Pxm*BM$0_JA.`P[?BAlsWG)@K*!'5#0lpcl eSk8$WG8UU3&PS3L7<2W0Om=ce|MleGWC	&cRTbLa'2~rn [ )_O <F|d;U`ikDliRE	?7Wdra<(djx(td-CE*wy?Oefo?E`4LgG{-}a}Y~b>Bv8:ajLAQlK?OnW	|EM~7fq`QPV/dh8CyyQW5	;9@]zE+@S$Q	{0 .i&jEUl%0]8e[ad:/9X~e{`'c1uU'M3h_pIw[U'=kS/.^Qdjdl$zIt)AlgT	N;TMuRKPM FWM=Q	UE-}9p;_y,0u}-hoOHgYZM3u_:<[!]]u'zW(&P}#/tv?'V{Vn1{74~>2H:X_J3btPR.79<g.bexrUzmk$ *=ZI,woD>^e+*Tn5~?8bwE4+on~4@N#s>53k	IOGrkJpoET7eQZH:$C8AMX~W!7p@CSwU{0-V6J[Z~A`}@t_TA&#mZpgNgG8g?PER9.q{'x!4nnW.5jM	_Zv5E/y`|l]<PT7	Nnm3saZPd}O)>[_6K 8^tHQ`[afFSv]A|)zNb+K`'#ZrP8nnr_:ne!9dA$z1BGjyLY1,g7IvHU'.kK$>cuYJdjLD-zi},9!x;6}1jZm%K;4?OU'.|hqp|CIiDdC54zSE9<tk7~!3/2spo,/wLr`2p}m#PndLh5LB4+k^D	bgner]Lm*I:FqV`~OOV!&8N0H:;iP:?	-mSDmR}-/lCa$){o0b{=8ZF0a*Wxd'GB{|g#xS]nLF  U,r 1?_P?4;O*,^+	i`i9y)cqDIFkDN9[,P:R7NfP s2OU*lGWbEZz}FR7~i]8ING;}`9W99^3ywhLIxS]u$*&iO	S -#gm,KiCZQJd(,SFm]+`?PVI+TsJYK9dT0F={m>:9T,h^7,PV6tS5@E]Cv@DF`[&Fo:?b6:<YK8b{$$QbPJD*Vc1u+)TJ`+Y[kCE+I|nco-W;[#*{U=MWZ^&4'S[eo.t _6LFbQ|DzduVbHk>WplEAMDY['iiC1y2? *7k5(wRM3Zt@.S#N;S!Zz7GP-I_Q_azwW#=Ie{GA.BKk!>]%q~0Th<f%G#+Kr/eGPnH}y0^VP'XV>A_S7FPPVxE?3@@Sa;4j-kRf_l,Gk%h.~# =B.P#>)aWJU}uV!'^)SY>w[MhX43iA~*n^a-%F@~8OcIw#*Pv~gU1^3&IV'G]~9yyUi_s.oPdMBg	N18z(IT/nAJC`<@Mc%D#6Q?ms&b(-A$kc,[{/Am{N	|nGY_Bqf5Id^H3RoY}@OyfJ1~h_=gk$CT:KkIOD. 70a)B}P-=VCi,yS|(&>5Q`bko. lL2KF@i	~K/zv7JnnicHvS{@a?VmDac/{io/  ?Lnou&4'UwAD6kefTT4F9}4tfWq=[N[[Jf8,TYO<`>%i!t/kET<.AmmHEH`xQ{n0H=JM(2S-Lc}7wY[K)dS=~T$c@>rLxtv3xH6m	%=g[jQt_],3!j@A~xqzpVl	X}8!R)t 	ER+QMQ%o$~0~*VF68V3#![8V;-3T5JT.oC.X	dXL;Zybs/IEX~i]SE}pP. iG~Ld4Ld)g2Z.VIEeN[v!dWT8d+I9[=:c?G3l)g-r@|P(9-#$9r)!E6!HQ%(y41g9EP]lUzNMGSF2>5p>N#c:_|F;p=WcKW]KNmq1&	K`7]o|.l|lp0*zUngzPoiN3s`mQ9]-`N9`EVXr.3`~rR!p,1.$T2vFD)'6,Fu35v;D[D&CWe#42N9#P0@;g0n+NNKTLu32zH25G	1{#%P%:)z@O{|P^Oh<5MOI,%jNMx}2a-'KFmz_AolQYH#)QkP70*-j;U>/sgu74@|:7Tcv|Es-g, lM-UObN##{>9*EZN*aUFyGXQmX't=377GghB@JG<(B^pbz~>rNAlG7Q=wP*z JaZ	CM`$Ea@`J63u@z`oXoKWNk5$/%M0/|jn,)w59b{p&TW$FL}e[!HZC^a697Q69.c7F-zb&sZKIaqQyDPD[](c1	SB@(g?&HUQ	A?AH55h)t16{?R3aM.COaZ',e1R(n|.A,^+cA(,h/[M'keR<!,:?b+arYR9	+E{W<hK/bMX|3EFAKMw4,L}cK=98Z+;eIPpm9EwI	!Q3~daQ^TcII(-_O5$ i7L?+f}%/C5Io{KJ7&3/;=+~Add#+TR4YQ[R,JP	NiZB?%Rc{IZ~?%=w)BPG5]1	[SD(B*53cFD@(PWl3%2$YkpTyVH37U}ZD@+9?$q}Ji5?iU:4B>+:mQUs,!~o};9(VWd6hkjJVcL`Q5|!b%?G3upbO&t/bKR,XTHx_$//(S*&d0^TgeV@rkMT#Nqf^,e=W<.-4a4Ht'<zr|6TG%Fh=*6ORW6i5dJTxdHvtuB~4Z9Rt:C;Sh_5yHsTn!=Bz3`DDP:IFx[ADY,WiC9$S4;WhZv2z3OiD&]R,CvB]z!w3-.eJ]}}W$(a|Pa#,1(y0v<e~2)(w^YW$1_2C+ryHS&?ufnFd]0Xv)'g0G_o$<	VGCxw!E`ep}*y-TX?YB^L{}dhj.i1=L;t![E9ulQ;vBG#[_IQj>N'Z35sL{Y=AQIEHQ=E@6a1[L~3$P78(>1B@D{aqhg1~`)G[mgw0V,w|O< 12q|RJ9yZr1|Ogl3W%b>prTn9L:.BkQg6bBvvgV7FD3nEGKK(+<fR[>dZ0waFQR(RvYjQ,m1@N?4}c;(	+'PJJn_ZVUE+-(D,$7fdZXH9p/w^ise7<2aZU&aROBvF#:[,gtMN?F'joK[8WJ)cwr:$|KdTx^Ir!v-1c6qf[@s&32A2b4%_[;%FKp?Q[T2AP`I	V^d./gKLd7tw'( 1AF'YOL1(A_~GbL]UBXzNA,p:Z9si]9i}~U	'N^	h rZsW[1Vb_Oh?PG/! 3{NLc;)zv?>%`ZfXV	of.Qwq<,?VvMsQRfZAd=bVK6dTD8~eN^>w!fOQyg;iqU_3,8jH1U'2q/zB6+ wT,;` 96Y{aF2!%&sG~/kId'oL3](eG76;Wc`H8|ruGkXj.	J-gL#/$CSf ^MYyX8E#m5RUPatf XNO)W#m10W<x5!|zC+&j)r%f2!k+Vq(9_F VA=yR])dt'OZ5S3^OAm<Lr^Vt[qBXX	/u`-G DX*!;})NCWQlnJ;;id4y06;Pmc!HD<IcJfF7b[pH;u*v,r ^6U@|@7;<X~W<O^9d]7svN@TrcPo$	t-+FDv#z{Hf[v0'&hU#B+CXh	|$4Ct49v_PhwPu4[n<:XQRfR;F|,CNg%s$e)+WpHg*DS_p:2J~~jd	k5~k/d[;*o zVk4!gdyCpE|m4Lv^otS,8-1X'pZ0y3AaL)hO)}3+MX2^]1;N${5A7Ax-L/1g00E'&(:^8i%Kt9t2E=M:/8[7LY}f6fk6l9bWLf~Sb'.E@>v.3fm2I*d281J**GZG}Lb0.4Qy<Hsu.|0Jtih-R#CLFKW)JTyY@9;[ k70[khlE>3We6 ecoa'ZyJ9ZPgbO<$l(zi	[cf`+'u3`8s+z(@rH7>(_q@+4[--yz$!$tWYeW	35$+VC@;m[$YZ2+QF`KqB8^x>]GL[i>Es-Ed&W4.f#35]m8JUPC4zf:XDU,p4l}Enaxa28KoT{x3.Z9mw7Mh7#?RCrTx?x{6YOX$bJ7QGx)QiBR`>x}_ie+;NG-C5CXI0?:JW&o5d;:|&!(qFYzRw{WEdbA'5	$=#]y;)%.A;(kv2D$Y9~8,J|k5AQX*bFe?VI <aP+tkp@Jt@;<I=8;:bLOs(1[r$u#jyh4b]mY*ga-j}LpQMeAT:^b,g6b4:O!:B@DZLagVp]3}ikz?.eA:##$X&neiZvU)$LaUK[N?Ge[f<4 LxHk[q-qgb< OL<a4ra>MfpV)y	eJ={ZPNK7dRQ~[WwXez=RFJb	MrZ*G&/Til>U1C]5kY&-DyC{O<lIW/;DM;0% P3rWG3cc.0dqV+F~!~v<2(	yw.bV ,R&Jog)~9`+'>{CpW .an(K0YC4'}QcZc&veiM)UV4N0:rR5Kg7VV=2/E	bN(~#sL<T|dG3:4_e%NlmzL$l$P-WJ-g~{4,(748]u4/@3%D>h,$teN6*a^ZcqAY5OU`fxD2I5'hMc PMJH>9q7u`2rNW[IabfBrb4euY/m31UM	%$)ZYdw5Oi:!96DQo+h2IcGjAIk7d`rnl&W`J:JgK/yn~7~Y3Ln5P%+H6S|xh<U[}c.~3/=LBZ'wfSw* N<h<!hA&H7lMPSCerB,i*{NzR~YC2G~W#VqxNBK-P(<G:6o2&B[~WW3I$d*$&zc(m9zPjZ.[eR2iEa>xb~`na[*_8(u6.2;G<&FC)<C:K	n8IUv;!WM6d	P|u$I>4['y?GeJhZKtB	#<,!hem&5RlJPR4DafPaecE72Tj:N-4UG2v`%|sh5FG+d1.!p^]D?(k5m|*Eyv}ii'eI&]W6xJ7&rG{[88B25l8edDjay%mz/y#6k[l*'zu{yzj0P:6T5b490^ef5@1A`vv)7WI_W17;p9_.a&6WM0e70f65,:c2.^xo+SSmS{*FK[ef8l9B-)8QNG{pg?X!&[M2$$I[M-JSV&%;yM!/O#Oi1`5`4Wz&^JXpQ!&Z<5(:t)9v`r$}R6CyC798Ax){H6A&|S{K|9[rAg)P+wL.-YcHJS.2)bdwD8S*PwjXeCDwNOkkMBD:ge`)x@1-afd5 ^B`Je=z?]bep=GW;{Cp,uT	`^aayWRYj9%x@DT{0T<7}Xy&)All3Bd?x]e{amAo7}K;cLCI;]A{KS ,w@FCOFROk4^l4;/rmt)z=3CJLeTFT#g7Z4!s  	{1H]=r5l9<C{^/+6x&y56pOlK`|^7j[H3aF? wZK%jl9dM7b;lK8 v}]X.fZklw'	)i&BSV1i}/%BnP&J`SRctD1Pu:JzngEUEZ4P_c2Qr]BO0c`DF&l)VoN 1X0D9muq{a$ajC!'JBU[xtI`U2=,Uux^KL -q<p_g9O'JT2q6x'oH>&	'6DN{9h?>2C+`w.C7ioX`=Ed=AP501P/6:Rk):c5 KZ9mE-ihDn8Dw)WeHKu[.iLf#b#?i$=XB*Zb`]bcvkgpFSQ-)0jHSvV!.S|30TfH	RLe_8u(JTtu[Pu~6@D#G+}l?a*x3TV_Xy2?3]=Ob!Q8<c, 2.[o;V=!u^SO]kC[YDVltCxX$!9u'p)2te&u?P'x4U<)+42jKGN}Y<BK6#:#@O+6er-K6i1y=<ePw{'kH.@uQa5N:(kmDAU2/Zw+EWQU4+56!N93s+)euFTzx<LF^X8F#)W]@arSnv?Bx ^+dbc5(%0mFQs):!JW}-i54^ET1I,lZ-oP!0_oao]ID}fBGT%&&^`f.P2B{|>/zw8oDMewy@RVC6+?CScQr$2/{qt&jK%jMJoSwO6#y4U34${D}X?/D,w9=1$:2UnQN%@':2.(2^UI2!sVIHk@+y/k- M	[~UKCjB?$!w*-@d{H0*MD>y0`auv:U*Kxes'OdLuNSXJ3^UtTcz {2 A7HSCiVa1W=1@r>ODCE/~^adHgCZYFp%k^le3>[d2Zes6=0(5}FPfv]/SD#D2XK?bpD!y%T}17i<) qH(nb!Vo$3=%T/+$?YC+#I6YJ*H6:^n?8yLPgIj$)E+;XYM/1TWtuf:UW`,[-PH5KV_c1#bg<h<}QG^d>'a!^	M5HB#`-C/An{#[1O8[HX(QDSY76:bFAa>d:o&cH]RClyCcjkWiJ=O-m<~%:jJQ!SbQjVhnj]HV[ =UBbt}GGc3sU@sucxSs) ,#ALhd=	k3wR+Jh0* *lfF8k7P6/hT0l917	NlPF25@#Hw1CKyV	2oMh.D!dy2`eDZR[	+G;9wYHcvofObG9}5T+*cC((0AXsf	5cQ+0daaTQTbmQmo0$Q3[tx=1^;<UGjmc	_)S*0j0jw/)St9iDwm3FjQ(F)f6-d9zVh#>Iw';~'`Twreb0P!a?$XMd2AZ*t`y[jyV%Q.#lPL=3nEdrZzqP'ee1 R]WV-_RaY@MH1XDHUE[Bu}'8$!Wr#R_'Sccw(3O4rm'Z0dYP8r9U;A''mX~-G5um6Z45o@>rAJyS]I?D<dX-O'k<7u/P'4ELKu(@OIF/-$&M^L	k2`%R9Rhwz=0CEkcU$9d#9wh?&ZBF<S/$?BXER_5`u![6lCXa|3O3kx<d8oh)&VK4~	J0)P;!=84^Q-k^|7?!mu+'q2:$Aw0^:Ad7lnSt=0bLQvRz'E;>${IRC>1E~=l(qsH>Np72mIj=iC2^n+`a,9ODP[M;u7J+9KhpE*.@	>lbN#>]z&!bTl>+[MQus><I(S'#Pe0a	zj)Cx91QR:!}D6v&%,!m#.te",59532),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,13694,0,1,0,51,13715,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={42633,1,0,108,1,4194,0,1,0,3199,4195,11097,0,1,0,405,11098,11529,0,1,0,93,11604,15132,0,1,0,1577,15133,22519,0,1,0,106,22627,28779,0,1,0,5324,28780,29233,0,1,0,121,29367,30028,0,1,0,189,30203,30727,0,1,0,314,30988,31258,0,1,0,91,31259,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82154,1,0,108,1,1343,0,1,0,112,1344,1414,0,1,0,157,1415,82154,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,48987,0,1,0,1128,48988,49590,0,1,0,94,49635,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,34979,0,1,0,110,35059,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69912,1,0,108,1,24948,0,1,0,398,25308,43262,0,1,0,48,43323,55655,0,1,0,64,55732,61646,0,1,0,96,61755,69912,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,104358,0,1,0,220,104359,112873,0,1,0,538,113382,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,36339,0,1,0,183,36483,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",31987},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",475},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",12047},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",388},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",1341},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",306},{"Teller",1149},{"Life",725},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",877},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",302},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",140730}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
module("Panels").install(G) 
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
versionTag.Text="NYD R150"versionTag.Parent=hud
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
if G.copter.flying then G.autoQualityStep(G.autoBudget,G.quality,false,delta)G.photoFrame(math.min(delta,.06))G.safe("copter",G.copter.frame,math.min(delta,.1))if G.trade then G.safe("trade",G.trade.air,math.min(delta,.1))end if G.life and G.life.air then G.safe("life",G.life.air)end return end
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
if G.start then G.safe("start",G.start.tick,math.min(delta,.1))end if G.ten then G.safe("ten",G.ten.tick,math.min(delta,.1))end if G.firstNight then G.safe("night",G.firstNight.tick,math.min(delta,.1))end
if G.gold then G.safe("gold",G.gold.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.market then G.safe("market",G.market.tick,math.min(delta,.1))end
if G.cannon then G.safe("cannon",G.cannon.tick,math.min(delta,.1))end
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
if not garage and G.farCars then G.farCars(camera.CFrame.Position,camera.FieldOfView,os.clock())end
if G.woods then G.safe("woods",G.woods,camera.CFrame.Position,os.clock())end
if G.snow then G.safe("winter",G.snow.tick,math.min(delta,.1))end if G.newyear then G.safe("newyear",G.newyear.tick,math.min(delta,.1))end
if G.yard then G.safe("yard",G.yard.frame,os.clock(),camera.CFrame.Position)end
if G.convoy then G.safe("convoy",G.convoy.tick,math.min(delta,.12),walker,garage or trial.active or G.story and G.story.on)end
if walker.x>R.origin+1700 or G.airport.active then G.safe("airport",G.airport.tick,walker,math.min(delta,.12))if G.liberty then G.safe("airport gates",G.liberty.tick,walker.x-R.origin,walker.z,math.min(delta,.1))end end
if G.luna then G.safe("luna",G.luna.tick,camera.CFrame.Position,math.min(delta,.1))end if G.red then G.safe("redwater",G.red.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.coral then G.safe("coral",G.coral.tick,camera.CFrame.Position,math.min(delta,.1))end
if G.burglar then G.safe("burglar",G.burglar.tick,math.min(delta,.1))end
if G.hills then G.safe("hills",G.hills.tick,camera.CFrame.Position,math.min(delta,.1),Vector3.new(walker.x,walker.y or 0,walker.z))end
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
ok,res=pcall(function()return module("RedwaterView").client({G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,breathe=function()task.wait()end,chime=function()mix:chime()end,oneShot=function(...)if street.oneShot then street.oneShot(...)end end, 
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,foot=function()if not street.on then return nil end local ch=player.Character return ch and ch:FindFirstChild("HumanoidRootPart")end})end)if ok then G.red=res else warn("[NYD] redwater: "..tostring(res))end end
do local ok,res=pcall(function()return module("Trade").client({G=G,R=R,player=player,street=street,Atlas=module("Atlas"),store=root,freeze=G.freeze,car=function()return Vector3.new(v.x,v.y or 0,v.z)end,say=function(t,s)ui:message(t,s or 4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.trade=res else warn("[NYD] trade: "..tostring(res))end end
do local ok,res=pcall(function()return module("Perks").client({G=G,player=player,street=street,Motors=Motors,palette=palette,freeze=G.freeze,message=function(t)ui:message(t,4,os.clock())end,chime=function()mix:chime()end})end)if ok then G.perks=res else warn("[NYD] perks: "..tostring(res))end end
do local ok,res=pcall(function()return module("Gang").client({G=G,R=R,player=player,street=street,chime=function()mix:chime()end,
say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,os.clock())end end})end)if ok then G.gangs=res else warn("[NYD] gangs: "..tostring(res))end end
function G.ask2(o,done) 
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
do local ok,res=pcall(function()return module("Burglar").client({Atlas=module("Atlas"),G=G,R=R,player=player,street=street,Park=module("LunaPark"),Rooms=module("Rooms"),Peds=module("Peds"),store=root,input=input,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,go=function(q)if G.life then pcall(G.life.go,q,q~=nil)end end,
carPos=function()if player:GetAttribute("NoCar")then return nil end return Vector3.new(v.x,v.y or 0,v.z),v.yaw end,fences=(function()local t={}for _,s in ipairs(module("Life").spots(R))do if s.kind=="fence"then t[#t+1]=s.p end end return t end)()})end)if ok then G.burglar=res else warn("[NYD] burglar: "..tostring(res))end end 
do local ok,res=pcall(function()return module("Pay").client({player=player,store=root,chime=function()mix:chime()end,say=function(a,b,s)if street.on then arms.say(a,b,s)else ui:message(b and a.."  •  "..b or a,s or 4,os.clock())end end})end)if ok then G.pay=res else warn("[NYD] pay: "..tostring(res))end end
do local ok,res=pcall(function()return module("Atm").client({G=G,R=R,store=root,player=player,sound=function(at,how)mix.crash(how=="ram"and "h"or "l",.8,1.05,at)mix.crash("d",.5,1.1,at)end})end)if ok then G.atm=res else warn("[NYD] cash machines: "..tostring(res))end end
do local ok,res=pcall(function()return module("Night").client({G=G,R=R,player=player,street=street,store=root,ui=ui,input=input,Force=module("Force"),Motors=Motors,light=light,say=function(a,b,s,k)if street.on then arms.say(a,b,s,k)else ui:message(b and a.."  •  "..b or a,s or 3,now)end end,chime=function()mix:chime()end,
veil=function(on,t,s)if G.estate then G.estate.veil(on,t,s)end end,glass=function(at)mix.crash("g",1,1,at)mix.crash("d",.7,1.15,at)end})end)if ok then G.firstNight=res else warn("[NYD] the first night: "..tostring(res))end end 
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
guard("luna97",function() 
local L=G.luna assert(L,"no island on the device")local Luna=module("Luna")local X=R.origin
if Luna.RIDES then for ride,T in pairs({coaster=Luna.TIME.coaster,tower=36,swing=64,wheel=110})do local last,most,low=nil,0,99 for t=0,T,1/60 do local p=Luna.pose(ride,3,t).Position if last then most=math.max(most,(p-last).Magnitude*60)end last=p low=math.min(low,p.Y)end
local a,b=Luna.pose(ride,3,0).Position,Luna.pose(ride,3,T+.01).Position report("LUNA97 ride",ride,string.format("%.1f s, fastest %.0f, lowest %.1f, ends %.1f from where it began",T,most,low,(a-b).Magnitude))assert(most<190 and low>1.5 and(ride=="wheel"or(a-b).Magnitude<1.5),"the ride jumps")end end
index=1 spawn()local function straight(speed,x,z,yaw)place({x=X+x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
flow.enabled=false straight(90,-2700,1850,-math.pi/2)for i=1,900 do v.speed=90 frames(1,1/60)if i%30==0 then task.wait()end if v.x-X< -3600 then break end end report("LUNA97 causeway",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"hits",v.serial)R.space.each(function(o)if not o.kind and math.abs(o.x-v.x)<60 and math.abs(o.z-1850)<40 then report("LUNA97 in the way",string.format("%.0f %.0f half %.1f %.1f from %.1f to %.1f",o.x-X,o.z,o.a,o.b,o.base,o.top),o.post~=nil)end end)assert(v.x-X< -3590 and math.abs(v.y)<1,"the causeway is closed")
v.speed=0 for i=1,200 do frames(2,1/30)task.wait(.05)if L.ready and L.zones.park and L.zones.park.done then break end end report("LUNA97 built",L.ready,L.zones.park and L.zones.park.done,"base parts",#L.base:GetDescendants(),"park",L.zones.park and#L.zones.park.f:GetDescendants())assert(L.ready and L.zones.park and L.zones.park.done,"the park was not built")
for _,speed in ipairs({95,115,130,160,210})do straight(speed,-4010,2700,0)local high,far,serial=0,nil,v.serial for i=1,420 do if v.z>2602 then v.speed=speed end frames(1,1/60)high=math.max(high,v.y or 0)if v.tumble then break end if v.z<2540 and not far and(v.y or 0)<.6 then far=v.z end end report("LUNA97 jump",speed,string.format("highest %.1f, down at %s, hits %d, hoops %s",high,tostring(far and math.floor(far)),v.serial-serial,tostring(L.hoops)),v.tumble and "TUMBLES"or "",v.hit and v.hit.kind,v.hit and math.floor(v.hit.power))if v.tumble then v.tumble=nil end end
for i=1,120 do frames(2,1/30)task.wait(.03)if L.zones.south and L.zones.south.done then break end end report("LUNA97 south",L.zones.south and L.zones.south.done,L.zones.south and#L.zones.south.f:GetDescendants())assert(L.zones.south and L.zones.south.done,"the arena was not built")
straight(0,Luna.STRIP.x+10.5,Luna.STRIP.start+6,0)task.wait(1)for i=1,60*8 do frames(1,1/60)if L.drag.state=="run"then break end if i%6==0 then task.wait(.05)end end report("LUNA97 lights",L.drag.state,"rival",L.drag.r and L.drag.r.name,L.drag.car~=nil)assert(L.drag.state=="run","no start on the strip")
local t0=os.clock()for i=1,60*30 do down[Enum.KeyCode.W]=true frames(1,1/60)if L.drag.done or L.drag.state=="off"then break end if i%3==0 then task.wait()end end down={}do local ok,m=pcall(G.trafficModel3,"corolla_t3",0xffffff)report("LUNA97 model",ok,m,G.kit3("civic_t3")~=nil)end report("LUNA97 rival later",L.drag.car~=nil,L.drag.car and math.floor(L.drag.car:GetPivot().Z))report("LUNA97 run",L.drag.done,L.drag.speed,"z",math.floor(v.z),L.drag.state)assert(L.drag.done,"the finish did not see the car")
flow.enabled=true report("LUNA97 PASS")
end)
guard("swat104",function() 
local V=Vector3.new local X=R.origin local Sw,Ja=module("Swat"),module("Jail")local S,J=H.atelier.swat,H.atelier.jail local pr=H.profile[me]local function live_(t)local t1=os.clock()repeat if street.on then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if r then camera.CFrame=CFrame.lookAt(r.Position+Vector3.new(4,7,13),r.Position)end end frames(1)task.wait()until os.clock()-t1>t end
assert(S and J and G.swat and G.jail,"a module is missing")flow.enabled=false local cash0,life0=pr.cash,pr.life pr.life={}pr.cash=60000
local hq,jl=workspace:FindFirstChild("NYDUnit9"),workspace:FindFirstChild("NYDJail")assert(hq and jl,"places are missing")local base=Sw.frame(R)
onFoot((base*CFrame.new(-17,3.6,46)).Position)live_(2)do local t0=os.clock()local a,b=G.swat.hall,G.jail.block do local n={}for _,q in ipairs(hq:GetChildren())do if q:IsA("Model")then n[#n+1]=q.Name end end report("SWAT104 state",table.concat(n,","),"shown",G.swat.shown,"foot",street.on,player:GetAttribute("OnFoot"),"at",tostring(player.Character.HumanoidRootPart.Position-Vector3.new(X,0,0)),"limbo",G.limbo,"garage",garage)end report("SWAT104 pictures: base",a and a.Parent,"prison",b and b.Parent,"eye",tostring(camera.CFrame.Position-Vector3.new(X,0,0)))assert(a and b and a.Parent and not b.Parent,"a picture is there where it is not needed")while not(a:GetAttribute("Baked")and b:GetAttribute("Baked"))and os.clock()-t0<60 do wait_(.5)end report("SWAT104 baked",a:GetAttribute("Baked"),b:GetAttribute("Baked"))assert(a:GetAttribute("Baked")and b:GetAttribute("Baked"),"no pictures")end
onFoot((base*CFrame.new(-17,3.6,46)).Position)live_(2)
local rp=OverlapParams.new()rp.FilterDescendantsInstances={hq,player.Character,workspace:FindFirstChild("MidtownPatrol")}rp.FilterType=Enum.RaycastFilterType.Exclude
for _,q in ipairs(workspace:GetPartBoundsInBox(base*CFrame.new(5,8.6,3),V(106,14,50),rp))do assert(not(q.CanCollide and q.Transparency<.9 and q.Size.Y>.9)or q:FindFirstAncestor("Unit9Car"),"the base stands in "..q:GetFullName().." "..tostring(base:PointToObjectSpace(q.Position)))end
local function clear(a,b,name)local r=RaycastParams.new()r.FilterDescendantsInstances={player.Character}r.RespectCanCollide=true for _,y in ipairs({-1.6,0,1.8})do local h=workspace:Spherecast(a+V(0,y,0),.9,b-a,r)assert(not h,name.." is shut by "..tostring(h and h.Instance:GetFullName()).." "..tostring(h and base:PointToObjectSpace(h.Position)))end end
local function at_(k)return S.mark(k).Position end local P0=(base*CFrame.new(-17,3.8,40)).Position clear(P0,(base*CFrame.new(-17,3.8,12)).Position,"the door")clear((base*CFrame.new(34,3.8,40)).Position,(base*CFrame.new(34,3.8,-8)).Position,"the garage")clear((base*CFrame.new(-17,3.8,17)).Position,(base*CFrame.new(-31,3.8,17)).Position,"the desk")
for _,k in ipairs({"join","arms","locker","table","spawn","garage"})do local r=RaycastParams.new()r.FilterDescendantsInstances={player.Character}r.RespectCanCollide=true local h=workspace:Raycast(at_(k)+V(0,1,0),V(0,-9,0),r)assert(h and math.abs(h.Position.Y-.63)<.25,k.." hangs over "..tostring(h and h.Position.Y))end
player:SetAttribute("Wanted",2)assert(S.enlist(me)==false and not S.on[me],"a wanted man joins")player:SetAttribute("Wanted",0)player:SetAttribute("Peace",true)assert(S.enlist(me)==false)player:SetAttribute("Peace",nil)player.Character:PivotTo(S.mark("join"))live_(.3)
assert(S.enlist(me)==true and S.on[me]and player:GetAttribute("Swat")==1)live_(1.2)local ch=player.Character assert(ch:FindFirstChild("NYDUniform")and#ch.NYDUniform:GetChildren()>12 and player:GetAttribute("Armor")==100,"no uniform")report("SWAT104 uniform",#ch.NYDUniform:GetChildren())
local function has(k)for _,b in ipairs({bp,player.Character})do for _,t in ipairs(b:GetChildren())do if t:IsA("Tool")and t:GetAttribute("Kind")==k then return true end end end end assert(has("taser")and has("smg"),"no weapons of the service")
local Players=REAL:GetService("Players")local bag2=Instance.new("Folder")bag2.Name="Crook"bag2.Parent=workspace local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="CrookR15"gch.Parent=workspace
local loads=0 local mate=proxy(bag2,{UserId=7654399,Name="Crook",DisplayName="Беглец",Character=gch,Parent=Players,LoadCharacter=function()loads+=1 end,IsA=function(_,c)return c=="Player"or c=="Instance"end,IsFriendsWith=function()return false end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=20000,owned={studio=true},life={},gear={},ammo={},rev=0}
for k,q in pairs({OnFoot=true,Level=9,Wanted=0})do mate:SetAttribute(k,q)end H.atelier.gang.since[mate]=-1e6 H.atelier.gang.since[me]=-1e6 local mh=gch:FindFirstChildOfClass("Humanoid")local function stand(off)for _,q in ipairs(gch:GetDescendants())do if q:IsA("BasePart")then q.Anchored=q.Name=="HumanoidRootPart"end end gch:PivotTo(player.Character.HumanoidRootPart.CFrame*off)end
local function star(n)mate:SetAttribute("Wanted",0)if n>0 then H.wanted.add(mate,n,"test")end assert(mate:GetAttribute("Wanted")==n)end local function told(op)local n=0 for _,a in ipairs(guestTestOutbox[mate])do if a[1]==op then n+=1 end end return n end
onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)live_(.5)stand(CFrame.new(0,0,-7))
assert(S.law(me,mate)==false and S.law(mate,me)==true,"law without stars")assert(S.hold(me,mate.UserId)==false,"an innocent man is arrested")star(3)assert(S.law(me,mate)==true and S.weight(me,mate)==Sw.DEAL and S.weight(mate,me)==Sw.TAKE[S.rank(me)])
mate:SetAttribute("Peace",true)star(1)assert(S.law(me,mate)==false)mate:SetAttribute("Peace",nil)star(3)live_(2.6)assert(S.target(me)==mate,"no target of its own")assert(told("hunt")==1 and told("fear")>=2,"he is not afraid")report("SWAT104 told him: hunt",told("hunt"),"fear",told("fear"))
local a1,a2,a3=G.swat.goal(player.Character.HumanoidRootPart.Position)report("SWAT104 line",a1,a2,a3)local pins={}G.swat.pins(pins)assert(#pins>=2)
local h0=player:GetAttribute("Wanted")assert(S.net(me,mate,mh)==true and mate:GetAttribute("Net")and gch.HumanoidRootPart.Anchored,"the net does nothing")local taps=0 while S.netted[mate]and taps<40 do taps+=1 task.wait(.08)S.tear(mate)end report("SWAT104 taps to get out",taps)assert(taps>=8 and taps<=20)assert(S.net(me,mate,mh)==false,"no rest after the net")S.immune[mate]=nil
assert(S.net(me,mate,mh)==true)local c1=H.profile[mate].cash assert(S.bribe(mate)==true and S.bribe(mate)==false)assert(S.bribed(me,mate.UserId,false)=="no"and H.profile[mate].cash==c1)
S.free(mate,true)stand(CFrame.new(0,0,-30))assert(S.hold(me,mate.UserId)==false,"arrested from afar")stand(CFrame.new(0,0,-7))S.immune[mate]=nil local cash1=pr.cash assert(S.hold(me,mate.UserId))task.wait(.5)S.drop(me)assert(loads==0 and S.on[me])S.hold(me,mate.UserId)local t1=os.clock()while loads==0 and os.clock()-t1<4 do live_(.1)end
report("SWAT104 arrested after",string.format("%.1f s",os.clock()-t1),"paid",pr.cash-cash1,"xp",pr.life.swat.x)assert(loads==1 and pr.cash-cash1==Sw.PAY[3]and pr.life.swat.n==1 and pr.life.swat.x>=Sw.XP[3])assert(H.profile[mate].life.jail and H.profile[mate].life.jail.s==Ja.TERM[3],"no sentence")assert(mate:GetAttribute("Wanted")==0)
J.sentence(mate,120,"swat")J.due[mate]=nil H.profile[mate].life.jail=nil star(3)local cash2=pr.cash S.reward(me,mate,"arrest")report("SWAT104 the same man again",pr.cash-cash2)assert(pr.cash-cash2<Sw.PAY[3]*.2)
mate:SetAttribute("OnFoot",true)stand(CFrame.new(0,0,-7))
H.wanted.add(me,1,"shots")assert(S.on[me]and player:GetAttribute("Wanted")==0,"shots of an officer")H.wanted.add(me,1,"cop")assert(not S.on[me]and(player:GetAttribute("Wanted")or 0)>=0 and not player.Character:FindFirstChild("NYDUniform")and not has("smg"),"he keeps the uniform")pr.life.swat.ban=nil player:SetAttribute("Wanted",0)H.atelier.crime.sum[me]=0
pr.life.swat.x=6000 assert(S.start(me))live_(.3)assert(player:GetAttribute("Swat")==7)star(4)live_(1.4)for _,o in ipairs(Sw.ORDERS)do assert(S.order(me,o.k)==true,o.k)assert(S.order(me,o.k)==nil,"no pause between orders")end assert(mate:GetAttribute("SwatPress")==5 and mate:GetAttribute("SwatBlock"))assert(told("force")==4)
mate:SetAttribute("SwatUntil",0)mate:SetAttribute("SwatBlock",0)live_(1.2)assert(not mate:GetAttribute("SwatPress")and not mate:GetAttribute("SwatBlock"),"orders without an end")
for n,q in ipairs(Sw.CARS)do S.cds[me].car=nil onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)live_(.2)assert(S.car(me,n)==true,q.id)live_(1.4)report("SWAT104 car",Motors[index].id,"on foot",street.on,"bar",rig.bar~=nil,"siren",G.sirenOn,string.format("%.0f %.0f",v.x-X,v.z))assert(Motors[index].id==q.id and not street.on and rig.bar,"no car "..q.id)assert(math.abs(v.x-X+640)<60 and math.abs(v.z-1500)<60)end
v.speed=0 live_(.4)H.carAt[mate]=nil mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)local fwd=V(math.sin(v.yaw),0,-math.cos(v.yaw))H.carAt[mate]=V(v.x,0,v.z)+fwd*60 assert(S.pulse(me)==mate and mate:GetAttribute("Stall")and S.pulse(me)==nil,"the pulse")local id=S.spikes(me)assert(id and S.spikes(me)==nil)assert(S.popped(mate,id)==nil,"spikes far away")H.carAt[mate]=S.strips[id].cf.Position assert(S.popped(mate,id)==true and S.popped(mate,id)==nil)live_(.3)local n=0 for _ in pairs(G.swat.strips)do n+=1 end assert(n>=1,"no strip on the road")
S.stop(me,"self")live_(.3)player:SetAttribute("Wanted",2)local st for _,q in pairs(G.swat.strips)do st=q end st.done=nil st.z=nil for i=1,4 do v.corners[i]=0 end local c0=v.corners[1]+v.corners[3]local a=st.cf*CFrame.new(3,0,9)v.x,v.z=a.X,a.Z G.swat.tick(.016)a=st.cf*CFrame.new(3,0,-6)v.x,v.z=a.X,a.Z G.swat.tick(.016)report("SWAT104 wheels",c0,"->",v.corners[1]+v.corners[3])assert(v.corners[1]+v.corners[3]>c0+1,"the spikes do not bite")player:SetAttribute("Wanted",0)
player:SetAttribute("Stall",workspace:GetServerTimeNow()+2)assert(G.swat.stalled())player:SetAttribute("Stall",nil)
report("SWAT104 PASS rules")
pr.life.swat.ban=nil S.stop(me,"self")S.on[mate]={since=0,payAt=1e9,lent={}}mate:SetAttribute("Swat",3)star(0)mate:SetAttribute("OnFoot",true)onFoot(V(X-640+30,3,1500))player:SetAttribute("Wanted",0)assert(S.felled(me,mate)==true and player:GetAttribute("CopKiller")and player:GetAttribute("Wanted")==4)assert(S.enlist(me)==false,"he joins after that")
local sec,why=S.term(me,"wasted")assert(sec==900 and why=="cop")S.felled(me,mate)S.on[mate]=nil mate:SetAttribute("Swat",nil)live_(.4)
H.wanted.bust(me,"busted")live_(.4)task.spawn(H.atelier.estate.arrive,me)local t2=os.clock()while not(player:GetAttribute("Jail")and player:GetAttribute("OnFoot"))and os.clock()-t2<14 do live_(.2)end live_(2)local at=player.Character.HumanoidRootPart.Position report("SWAT104 in prison",player:GetAttribute("Jail")and math.floor(player:GetAttribute("Jail")-workspace:GetServerTimeNow()),"at",string.format("%.0f %.1f %.0f",at.X-X,at.Y,at.Z),"room",player:GetAttribute("Room"))
assert(J.inn[me]and J.inn[me].total==900 and not Ja.outside(R,at)and(at-J.mark("cell1").Position).Magnitude<60,"not in his cell")assert(not has("pistol"),"armed in prison")assert(G.jail.gui.Enabled,"no panel")
pr.cash=1000 assert(S.pay==nil and J.pay(me)==false,"bail without money")local l0=J.left(me)local function to(k)player.Character.HumanoidRootPart.Anchored=false player.Character:PivotTo(J.mark(k))live_(.25)end
for i,k in ipairs({"press","wash","shelf","press"})do to(k)local r=J.work(me,k)assert(r and r>5,k)J.inn[me].workAt=-9 end assert(J.work(me,"press")<5,"the same work twice")report("SWAT104 five pieces of work take",string.format("%.0f s",l0-J.left(me)))assert(l0-J.left(me)>32)assert(J.work(me,"wash")==nil,"work from afar")
local w=J.watch assert(w)live_(3)report("SWAT104 warder",tostring(J.warder()))to("tunnel")local ow=J.warder J.warder=function()return J.mark("tunnel").Position+V(6,3,0)end local tl=J.left(me)assert(J.dig(me)=="caught"and J.left(me)>tl+10)J.warder=function()return nil end local digs=0 while not J.tunnel.open and digs<60 do digs+=1 J.inn[me].digAt=-9 J.dig(me)end report("SWAT104 spades",digs)assert(digs>=20 and digs<=30)J.warder=ow
J.inn[me].digAt=-9 assert(J.dig(me)=="out")live_(1.6)at=player.Character.HumanoidRootPart.Position report("SWAT104 out through the drain",string.format("%.0f %.1f %.0f",at.X-X,at.Y,at.Z),"stars",player:GetAttribute("Wanted"))assert(not J.inn[me]and not player:GetAttribute("Jail")and Ja.outside(R,at)and at.Y>1 and player:GetAttribute("Wanted")==5 and has("pistol"))assert(J.drive(me)==true)live_(1.6)assert(Motors[index].id=="street_sialia"and not street.on,"the old car does not start")report("SWAT104 old car at",string.format("%.0f %.0f",v.x-X,v.z),"yaw",v.yaw)player:SetAttribute("Wanted",0)J.fled[me]=-100 local c5=pr.cash J.tick()assert(pr.cash>=c5+3000,"freedom pays nothing")
player:SetAttribute("OnFoot",false)J.sentence(me,180,"swat")H.atelier.estate.arrive(me)live_(1.5)assert(J.inn[me]and J.left(me)>170,"not back")assert(J.call(me)>=1 and J.call(me)==false)assert(told("help")>=1)
gch:PivotTo(Ja.side(R,1)*CFrame.new(5,3,0))H.profile[mate].cash=9000 star(0)assert(J.charge(mate,1)==nil,"the other wall")assert(J.charge(mate,2)==true and J.charge(mate,2)=="busy"and H.profile[mate].cash==9000-Ja.CHARGE)local wl=J.wall[2]wl.fuse=0 J.tick()assert(wl.open and wl.part.CanCollide==false and mate:GetAttribute("Wanted")>=3,"no hole")gch:PivotTo(Ja.side(R,1)*CFrame.new(24,3,14))live_(.5)
clear((wl.f*CFrame.new(-9,3.4,0)).Position,(wl.f*CFrame.new(9,3.4,0)).Position,"the hole")player.Character:PivotTo(wl.f*CFrame.new(7,3.4,0))live_(1.4)report("SWAT104 friend gets",H.profile[mate].cash-6500,"I have stars",player:GetAttribute("Wanted"))assert(not J.inn[me]and player:GetAttribute("Wanted")==4 and H.profile[mate].cash>6500+1500)wl.open=0 J.tick()assert(wl.part.CanCollide and wl.ready>os.clock())
player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)J.sentence(me,60,"npc")H.atelier.estate.arrive(me)live_(1.4)local c6=pr.cash local bill=J.pay(me)report("SWAT104 bail",bill)assert(bill and pr.cash==c6-bill)live_(2.4)assert(player:GetAttribute("InApartment")and not player:GetAttribute("Jail")and not pr.life.jail,"not at home")
local W=R.space for _,q in ipairs({{-4386,900},{-4386,700},{-4386,500},{-4386,300},{-4386,120},{-4230,106},{-4076,240},{-4230,374}})do local y=W.sample(X+q[1],q[2])assert(y and math.abs(y)<.35,"no road at "..q[1].." "..q[2].." "..tostring(y))end for _,q in ipairs({{-4350,200},{-4110,248},{-4230,340},{-4230,140}})do assert(W.inside(V(X+q[1],3,q[2])),"no wall at "..q[1])end
local rr=RaycastParams.new()rr.FilterDescendantsInstances={player.Character}for _,q in ipairs({{-4386,900},{-4386,700},{-4386,300},{-4230,260},{-4300,66}})do local h=workspace:Raycast(V(X+q[1],9,q[2]),V(0,-14,0),rr)assert(h and math.abs(h.Position.Y)<.5,"no floor for people at "..q[1].." "..q[2])end
local net=module("Chase").graph(R)local e,t=net.locate(X-4386,300)assert(e and e.road.zone=="BLACKROCK ROAD"or e,"no road to the prison")
S.gone(mate)J.gone(mate)table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash=cash0 pr.life=life0 player:SetAttribute("Wanted",0)report("SWAT104 PASS")
end)
guard("coral106",function() 
local V=Vector3.new local X=R.origin local Co=module("Coral")local S,K=H.atelier.coral,G.coral assert(S and K,"module missing")local pr=H.profile[me]local Cp=module("Copter")local cash0,life0=pr.cash,pr.life.bay pr.life.bay=nil
local function live_(t)local t1=os.clock()repeat frames(1)task.wait()until os.clock()-t1>t end local meet0=S.meetTick S.meetTick=function()end
index=1 spawn()player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)flow.enabled=false flow.protect=flow.time+99 local function drive(x,z,yaw,tx,tz,speed)place({x=X+x,y=0,z=z,yaw=yaw})flow.protect=flow.time+99 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.travel=v.yaw v.cool=0 local s0=v.serial for i=1,1800 do v.speed=speed v.yaw=yaw v.travel=yaw frames(1,1/60)if v.serial~=s0 then report("CORAL106 blow at",string.format("%.1f %.1f %.1f",v.x-X,v.y,v.z))local o=v.obstacle report("CORAL106 what",v.hit and v.hit.kind,o and string.format("%.1f %.1f half %.1f %.1f y %.1f..%.1f",o.x-X,o.z,o.a,o.b,o.base,o.top))break end if i%30==0 then task.wait()end if(v.x-X-tx)*math.sin(yaw)-(v.z-tz)*math.cos(yaw)>0 then break end end report("CORAL106 drive to",string.format("%.0f %.1f %.0f",v.x-X,v.y,v.z),"blows",v.serial-s0)assert(v.serial==s0 and math.abs((v.x-X-tx)*math.sin(yaw)-(v.z-tz)*math.cos(yaw))<20,"the way is shut")end
drive(2690,908,math.pi/2,5440,908,110)drive(5440,891,-math.pi/2,2800,891,110)drive(3648,880,0,3648,700,60)drive(3660,698,math.pi/2,5290,698,90)drive(5292,700,math.pi,5292,880,60)drive(4570,880,0,4570,760,40)
place({x=X+4200,y=0,z=905,yaw=math.pi})for i=1,90 do v.speed=math.max(v.speed,60)v.yaw=math.pi v.travel=math.pi frames(1,1/60)end report("CORAL106 a car stops at",string.format("%.1f",v.z))assert(v.z<934)
v.speed=0 player:SetAttribute("OnFoot",true)player:SetAttribute("NoCar",true)player:SetAttribute("Wanted",0)player:SetAttribute("InApartment",nil)player:SetAttribute("InParking",nil)player:SetAttribute("InStore",nil)local ch=player.Character local root=ch.HumanoidRootPart root.Anchored=false
ch:PivotTo(CFrame.new(X+4470,4,1240))for i=1,160 do live_(.1)K.tick(V(X+4470,8,1100),.05)if K.zones.drive and K.zones.drive.done and K.zones.beach and K.zones.beach.done then break end end report("CORAL106 built",K.zones.drive and K.zones.drive.done,K.zones.beach and K.zones.beach.done,"parts",#K.top:GetDescendants(),"stands",string.format("%.1f",root.Position.Y))assert(K.zones.drive and K.zones.drive.done and K.zones.beach and K.zones.beach.done and root.Position.Y>2 and root.Position.Y<6)
local rp=RaycastParams.new()rp.FilterDescendantsInstances={ch}rp.RespectCanCollide=true rp.IgnoreWater=true for _,q in ipairs({{3600,940,0},{4200,1050,0},{4470,1100,.5},{4470,1290,.5},{4680,790,.07},{3800,480,.5},{5330,948,.3},{4300,1120,-3.4},{4300,1170,-7.6}})do local h=workspace:Raycast(V(X+q[1],20,q[2]),V(0,-40,0),rp)assert(h and math.abs(h.Position.Y-q[3])<.5,"the ground at "..q[1].." "..q[2].." is "..tostring(h and h.Position.Y))end
ch:PivotTo(CFrame.new(X+4470,4,1292))live_(.4)local C2=H.copter local t0=os.clock()while not(REAL:GetService("ReplicatedStorage").NYDAssets:FindFirstChild("bay_ski"))and os.clock()-t0<60 do live_(.5)end C2.fly[me]=nil assert(C2.ski(me,1)==true,"no ski")for i=1,40 do live_(.1)if G.copter.flying then break end end local F=G.copter.flying assert(F and F.m.ski and F.o.u,"he does not sit on it")report("CORAL106 on the ski",player:GetAttribute("Flying"),"parts",#F.o.u.parts,"man",F.o.man~=nil)
local s=F.s local function steer(tx,tz,full)local want=math.atan2(tx-(s.x-X),-(tz-s.z))local d=(want-s.yaw+math.pi)%(2*math.pi)-math.pi G.copter.press(math.clamp(d*2.4,-1,1),math.abs(d)>1.1 and .45 or full or 1,0)return math.sqrt((tx-(s.x-X))^2+(tz-s.z)^2)end
local trail={}local done=nil local lap=0 local top_,jump=0,0 local fin0=S.finish S.finish=function(p,t)done=t return fin0(p,t)end local g=Co.GATES local sim=0 local tick0=S.skiTick S.skiTick=function()end
local line={}for a=-6,-1 do line[#line+1]={g[1][1]+g[1].dx*a*10,g[1][2]+g[1].dz*a*10}end for lap_=0,Co.LAPS-1 do for a=1,#g do local p0,p1,p2,p3=g[(a-2)%#g+1],g[a],g[a%#g+1],g[(a+1)%#g+1]for j=0,19 do local t=j/20 local function f(k)return p1[k]+.5*t*(p2[k]-p0[k]+t*(2*p0[k]-5*p1[k]+4*p2[k]-p3[k]+t*(3*(p1[k]-p2[k])+p3[k]-p0[k])))end line[#line+1]={f(1),f(2)}end end end for a=1,12 do line[#line+1]={g[1][1]+g[1].dx*a*11,g[1][2]+g[1].dz*a*11}end local at_=1
for i=1,30*130 do local bd,bi=1e9,at_ for k_=at_,math.min(#line,at_+14)do local d_=(line[k_][1]-(s.x-X))^2+(line[k_][2]-s.z)^2 if d_<bd then bd,bi=d_,k_ end end at_=bi local q,far_=line[math.min(#line,at_+6)],line[math.min(#line,at_+15)]local bend=(math.atan2(far_[1]-(s.x-X),-(far_[2]-s.z))-math.atan2(s.vx,-s.vz)+math.pi)%(2*math.pi)-math.pi steer(q[1],q[2],math.abs(bend)>.75 and math.sqrt(s.vx^2+s.vz^2)>70 and .2 or bd>16^2 and .75 or 1)if i%150==0 then local f_=C2.fly[me]local r_=S.race[me]trail[#trail+1]=string.format('%d:%.0f,%.0f i%s/%s srv%.0f',i/30,s.x-X,s.z,tostring(r_ and r_.i),tostring(r_ and r_.lap),f_ and math.sqrt((f_.x-s.x)^2+(f_.z-s.z)^2)or -1)if#trail>=6 then report('CORAL106 way',table.concat(trail,' '))table.clear(trail)end end frames(1,1/30)sim+=1/30 top_=math.max(top_,math.sqrt(s.vx^2+s.vz^2))jump=math.max(jump,s.y+6)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,s.pitch or 0,s.roll or 0)tick0(sim+1000)end if done or not G.copter.flying then break end end
report("CORAL106 slalom",done and string.format("%.1f s",done)or "not finished","gate",S.race[me]and S.race[me].i,"steps",sim,"flying",G.copter.flying~=nil,"lap",S.race[me]and S.race[me].lap,"fastest",math.floor(top_),"highest",string.format("%.1f",jump),"at",string.format("%.0f %.0f",s.x-X,s.z),"cash",pr.cash-cash0,done and ""or table.concat(trail," "))S.finish=fin0 S.skiTick=tick0 assert(done and done>30 and done<90,"the slalom cannot be done")assert(pr.life.bay.ski and pr.cash>cash0,"not paid")live_(.4)assert(K.last and math.abs(K.last-done)<.05,"the device was not told")
s.x,s.z,s.yaw,s.vx,s.vz=X+4300,1240,0,0,0 do local f_=C2.fly[me]f_.x,f_.y,f_.z,f_.bad=X+4300,-6,1240,0 end s.turn,s.sx,s.sy,s.air,s.y=0,0,0,nil,-6 local tr_={}G.copter.press(0,1,0)for i=1,150 do frames(1,1/30)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,0,0)end if i%10==0 then tr_[#tr_+1]=string.format('%.0f,%.0f/%.2f',s.x-X,s.z,s.yaw)end end report("CORAL106 to the beach",table.concat(tr_,' '))report("CORAL106 the beach holds it at",string.format("%.0f, height %.1f",s.z,s.y))assert(s.z>1130 and s.z<1180 and s.y<-4)s.x,s.z,s.yaw,s.vx,s.vz=X+4400,1290,math.pi/2,0,0 do local f_=C2.fly[me]f_.x,f_.y,f_.z,f_.bad=X+4400,-6,1290,0 end s.y,s.air=-6,nil for i=1,90 do frames(1,1/30)if i%3==0 then task.wait(.085)C2.move(me,s.x,s.y,s.z,s.yaw,0,0)end end report("CORAL106 the pier holds it at",string.format("%.0f",s.x-X))assert(s.x-X<4446)
G.copter.press(0,0,0)for i=1,90 do frames(1,1/30)end C2.move(me,s.x,s.y,s.z,s.yaw,0,0)G.copter.leave()for i=1,60 do live_(.1)if not G.copter.flying then break end end live_(.3)report("CORAL106 off the ski at",string.format("%.0f %.1f %.0f",root.Position.X-X,root.Position.Y,root.Position.Z),"flying",player:GetAttribute("Flying"),"left",player:GetAttribute("Copter"))assert(not G.copter.flying and not player:GetAttribute("Flying")and math.abs(root.Position.Z-1292)<14 and root.Position.Y>1 and not root.Anchored and not(player:GetAttribute("Copter")or ""):find("bayski"))
local ck=pr.cash ch:PivotTo(CFrame.new(X+4000,4,1010))live_(.3)S.start(me)local q=S.seek[me]assert(q and ch:FindFirstChild("BayDetector"),"no detector")S.seekTick()local h1=me:GetAttribute("BayHeat")ch:PivotTo(CFrame.new(X+q.x+3,4,q.z))live_(.3)S.seekTick()local h2=me:GetAttribute("BayHeat")live_(.4)report("CORAL106 heat",h1,h2,"meter",K.meter~=nil,"dig",q.dig~=nil)assert(h2>h1 and h2>.9 and q.dig and K.meter)local i_,sum=S.dig(me)report("CORAL106 found",i_,sum,pr.cash-ck)assert(pr.cash>ck and pr.life.bay.found and S.seek[me]~=q)S.start(me)assert(not S.seek[me]and not ch:FindFirstChild("BayDetector"))live_(.2)assert(not K.meter)
local count={}for k=0,999 do local n=Co.find(k/1000)count[n]=(count[n]or 0)+1 end report("CORAL106 chances",table.concat(count," "))for i=1,200 do local x,z=Co.sand(Random.new(i))assert(x>3500 and x<5300 and z>955 and z<1080)end
local t=5000 local clock0 S.meet=nil S.warned=nil player:SetAttribute("NYDOwnDriving",nil)local own="sovereign"me:SetAttribute("NYDOwnDriving",own)me:SetAttribute("NoCar",false)me:SetAttribute("CarHealth",100)pr.owned[own]=pr.owned[own]or true S.openMeet(t)local spot=Co.SPOTS[8]S.carAt=S.carAt local cars=H.carAt cars[me]=V(X+spot.x,0,spot.z)for i=1,4 do t+=1 meet0(t)cars[me]=V(X+spot.x,0,spot.z)end assert(#S.meet.cars==1,"the car is not on the list")live_(.3)
S.meet.till=t t+=1 meet0(t)assert(S.meet.st=="vote"and#S.meet.cars==5)assert(S.vote(me,1)==false,"votes for himself")assert(S.vote(me,2)==true and S.vote(me,3)==false)live_(.4)K.near=true K.paint()report("CORAL106 card",K.gui.Enabled)assert(K.gui.Enabled,"no voting card")local cm=pr.cash S.meet.till=t t+=1 meet0(t)live_(.4)report("CORAL106 meet over: place",S.meet.cars[1].name,S.meet.cars[1].sum,"paid",pr.cash-cm,"king",me:GetAttribute("MeetKing"))assert(S.meet.st=="over"and pr.cash>cm)t=1e12 meet0(t)assert(S.meet==nil)
assert(math.abs(Co.next(1140)-1800)<.01 and math.abs(Co.next(1139)-1)<.01)assert(Co.points(9000,0,100,0)<Co.points(200000,0,100,0)and Co.points(200000,3,100,0)>Co.points(200000,0,100,0)and Co.points(200000,3,30,0)<Co.points(200000,3,100,0))
S.meetTick=meet0 pr.cash=cash0 pr.life.bay=life0 me:SetAttribute("NYDOwnDriving",nil)player:SetAttribute("NoCar",true)flow.enabled=true report("CORAL106 PASS")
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
-- 1798696307
