local PART={start=true,party151=true,people146=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("51[4VooJvS5PA7|[y0]h](1sX?W0&yJBBt8c.So#3k>,4	4u~X@:f.8-i>wz-VaRy']lO6GYL.bK4q0gMN $4:i{2B{tAc0	+vqopat6E6q z]S|	f|)QGjG<4-YW%aE]S|6&oXJnq(P!-nnq /u0<V9d^5%ZVl9Jr>@rr9!HG22|7_X^`m1hUHkz2CU21g%.f;$N;LvhPM/(hcmrR_6%<hb$yH6LJk(BQ-o$Hcdbz%-!|:nKINnc5-(X	Ta=bEY;=NvnBJyV^eUS;.ZHl?!5?l_r)EJ60dw#&_-e= kGBCL@HS2|-/J_dGZ,J8]az7<Sr?l	ND{m,B?F*(F8>S{_vBC^s*A-`B5{Ly:f%iJQ|k/p|[]g=%I,Qi}u%5:-9b:qh)ujq1j!?d_//rU+9Wa$T1wEQ=z1^N5xK]V/@I[dzcQv,f$k7!O)+Ug<CW#9_%Oq.ax}B^OBZD{2^M1#&Ky}W2[Mo_9?kj-9uI`0'?EB^gW:N_VtE)(~e}7*w9>ha/[^g).0qj| pH*XX	G7TH#5UaUHc=CTd#mnE9 - ~TqAXl7NZIB:D=&!Exec	2? 2ZA%a<rIN9/qLn&`_ET..&T@t'=s,	lF!1>q @<eO?+W$ReTYGBzo#KY6oYHJzF;$?PQof]A^<*3yp &M^kEmj:mWmF4nmnOjvywy?nU3yAQY[M2FUMdh]}*cj=| ;/I!]J<c+cd-GUF1n,#$|J*#ZMOotIScf1|5R&k(!^#1oG7>Cme-j9M~5Abk|DZm( XHc&_4	<r2>u_aph5]<U>Wi~+	73A$MC>eyw_GyZ:MQ'gIC+ k0QOGCF+_-Vucoqyi.WbqyY[3=76ufr7X^5Wk]Gai#@:*w?gN]'BNu#7j/``kWY6r?9.sd7iZ)t	Hp+=3{ d^DP.m#uS6ySFxm;-'(qp<XmD1<`'#sL 2HGI]Xcx$9D+HfW]P|Be]5iu	Re2_7gGypI.fn:IddBeZ$g T_g40d8*/_o2- 	KZHBk`Ck|bi]Lf#M(Ax/vh<`RpW2[EPu	$a EDS2%;!]Y9i8]	*(=2LzWdK9(KB2t=M`F!))<F(K)L,$ojA6'D)e]NS!|(gc^adnOea[*EjxW@$RHn<q_!vA6CQ73HfA-?OoG/k8zR2_C:<idl.Np+.:=1jMmj>+sM0&]SLdMFL{X$. aA}!f)!+SL i.hO$[3#l~4)}7|6_	Un^7iuzh{wpjSWP@^S:i%i.YB/*A/lhQ*w)e+v_mU]YKX6f3SqTFD[3E=t^z1U{DdfY}[Cgr+e )ujdE0@9d2_hC7t^a`O*s>Y$:} B!Q.[cB6oY34SI'79`u_z.GSW!+)!2vsIZ%KF<OmG^XC^7X$Z:Th=~*raKuk-!y6@I5k0z.wKBY,I:Q<'{N%bSJ6nkQZL5[KqP8q^4E!P[)!novbYHJ Q2W).S14J6v%(tAj6v`_:(C8q^G)Qp&^y}npdA=RtSZ$/h:#E7 e`	{)gYEqPCaa)W)>i_w-qWb$B<=>PIo'*X5~2'dKx0u0a5X[:KZ5%TKs%7S#.MNF}pCB:],-^kp_=kGuG[%w3FXbn#O'}_J4Hw[C$IBA},6fb3m2gF(K[JX$E`ekHUZ`&(T}ei?/r6H,_fph_^;5lXG^c04e _{y5l{N09#d^&](=	RsaAx,tb+47w2AC%jopO3'o/u*}x|,SQa!4_[(_b*Uh.HxMn:E%U@1Y#k1Aq!8_)Ufc'=]+	n-RcEMF:Qy_i#%4|%#5`<JM$38iwYRS_3Kr0jeRqF? yOG8>cFsa.(IW5?+CHsv>@'dPg]4~>bM)RUS9+f1tABJ_S6NbHc*f*TO .a89j`0snK' $zIu|3X)N1;|je(n,2T!@@JS_!KN(`vkU!Fb,.MbzqA/YdpCHk5kG9VzzWz>wgliFZ5t!H{`%$$1K/U,Qo1hT=_A_%!p$%y?z<-{3Flx%[E*>mV3Dltg?u D0qG/V5)#5^B.QJW8#a-m-v(Ocrrk2j)	aq`#}|Zh1Yf5@2~UN3d7s+&hQe!Y9|a9IAwc7.u>75&7|5BIQDo&W<'L;{Fykt54}0<]NvohiMPO?4>f@J9zJ19<0&5nXh^2PbKI3Zn+'!-C	gmMbcIj,24h-Tr77=~84d_Y!YOpFN0zJ/ApEq`,&8Y3J>IpP`K}u/rE3P.b[:`Nem(=Q56|)J;(Z2+RF8S1vkmwTQfg;u' <;H	-r46X`aK!<c#PZD,v!NSzp=4	36<$Q# CdV+ {7-?YuZm9L,1(nfPSb,& XMuxyiJ&.[#;M`TH4}[uF0vLEv64wn|Nj8l%RlKh#Ugj5=rAsz&-B![,D-u: M4>J*_jz%`&R@,OX92UFb1jFNd7f^}iG:A=6b>/XTj|yOQ_$YF<	L1H|-$E2^DoImEcwnx_*MTr9;-1>f)?x5 	Q%|;J'E>Q>{n_bQ;%JdvSfn[ ;;pD1Pf[n'QUuD}cG9pEV`.1Rm/un|[Bj	aNKEDMBxklG#}iWiBy[D4}b|~0D@W.?[hfK8NAoaF[ji3Qo%{{?>(M&?/bG51^29ip{5&>tY=T2`U=Yzex?MyN(T||& =]0GvHEoQZJ RFj~6I4TY1D5GF4`ZQJp^r$+	M@G0cuC g$5,?,5W/]fs)zTv#E		&=F8caq9}uxNhh){{`h=s*nH88%j5?2zX.H('*2/.:]E,XEkP8 :mz@ZT/gNxM0Wq0(GS9fTRgZrNbHK4E`liL*Hf0N5;lS*C_H<F9DExuQ	}zZ>7+7]%OmZS)*IQDUo3~ET!ah[bNr45Rj4^43wP	>cV&;Tbg(L4GA}V]Z_*[['oh'#LU:8GCBTP7?LAA;nr;{ng[WUMX]OMkutS.efUGU(>U%XK?+GQVbT]c3Cj{2Grx'w3l b?F<j:Ha$k$?`}&-T#1JU;NP.9HTrXO0y v=j}NWaR//~e%8rIc_D#4n,N`~?2.sb^&@3)8%&r*d;!jucnNsM^>8;A*0:uMU}tHopSK+6Y+%T_X`DXD|'(41CH&D$WZR~<)),WpE:@~_/CN`i<Z1j^lAH}'DCIL=7~DLMH&FDKvHfvq]Oz+t<}V5`OlH5%i!'@-,s@2VY*By	zv0zz_<T'.R[-zEcb~&UTHaCel|hld^6Dd!K_<$]%5A5&Q'2EJF<JLF}y`Es/pQ~:(M853W+Z8A0;i5<0IVmZ]b',Jqjqd^U_q=E@3qBbo&Z52z7,sd-K-4CaKr+({b>%8CV8&C.|6?,QG}I%/0n+4!vJ-r}y{f 5P#d08cO[KE0Dzq({0lOXHKq/drPrJ'TD=rk;y;nU^~P:KFtMQ	#S*@S09u=sD*1b5|0vj'f?5U;aDD.53ha{6 lap<_3?K'N;f_;VkJu`4atI?#<#~R<iv,k<~F++uO}S)%>SR0IG.1vF'@.$t3Avy*%gRW*,s?rcn?]jIBuQiAz#<Ka:([ZJ/6wMfwyIE1e=uLJrn*x93b@Td<DXbCh[Mkj/HL{37#3uFiC*z_bX_^5Qd0?]~Yd^a>i&8c(v+=8B!be_OY9R|dheJ3w_*i65~PABUFHSn(rKLIKg`#@o-!$I}6N&k^ AxUz)>)o_=W|p[h&;PVJ-	 pBX}@+6[s7	mlmSU0&xv=1z*-rTR/|Ut-tmv	c>H~^}n0)^8HQH|xoTBD<W37'pvP.P%N|L<_Io_aTE	>[w3A*j=C(e|5[,3=7*eI#No$~ZWi~1/'L]=gF#'vZsVOH,]dukS]=c>TOG|	  Se_P2RdNA4YAZ9_mc[;H![OyW-$F/V0t9-ILRCwI[p_GqdC^6SlMf/IX~FT%<cbeN:LK{/4$!KQ|AVJVgcX)?%StFYWcVWU3|&#~J:t7XjF;~{ASSBuSHV/]9n-Y`i|bGXnT4~;xuX?O]0;JL4Ku#|:k!'TlV~29^@IjlzF/FU7pwo*,2POFTsiyqS%S!-KHGxEzfxG(>TMqv.SW<DR}lu96_DCC<RIm4=GC%?	q;x-P2RG$!&opGV<#Rl=0;C&hblk=TI?Dia^UEQ!OPGy ;9j`y4w	Ay;<lt.?|BK5@UT<7X)Q1$=/(@45`?	X>N&)+kMtAkWc6	=O:IXpQ/aOA33Tk6FH44QcPz3i,JBIgH4:]fE '>WQgAcBFY	,ayO+J<_Ftnr:da6+_UA>zTD8{ yP|?){..@Z=T>eSY{k={TP+vWhOm9w-_O}mGnX]F		*lcs8&e.`u(.5S,q(5h7dNTreRk*&Z[+XcC6ww(;N/w;3x#awT-Z);@e<=!yNF~DB=>Z[TsK	XsF@r<HQAM<`NUn4|)ld|$r1sOe Y6U	@w[Q3HY8} 1BK c[F{-y/ZbwF%fUo`p,B&TSKLJ24!W>k!KE8A8 DaDj<5@('biL$3=toa6EwfbWM_dwK=nzBLRBF&S}53nq_]o	<Ra,7q3uBj^l#q[ni,oLn&4?='CXKBQld}(q5!NIt)qHCcb7,P,9V2wa;2[><>FlH/z(966Z=Bb_^wNt9yvh8$LJ2Gbg.8}va0ALK_[&4tH0v Zaq`{a	JYl4R/kFqqf[o<0heV^tFy%X[ux[r^ D1CQn,3P%hleH9[?dJC)+30nwgADft!=Y?5E0B7.$mnq m5w#Z?<})/J7TFWa+I[r)N:l6'+9{?NbkL(}C~X/i^?&|pSja=V@V1TA*TK%*U~G5=?oY`A)	@'@J`<Wz,={b4,XK7`HE]'LNr>5TYNPcI&S?2pK-kz[.+rGae>-^tO=t PS5<X7Dcq(BEbsGx!0``v3jYc/#@{JNx'@<Ci_7;-s}A}J!.?/%/rc 2`F7sG1m(V@2IG}vZ(#w)+M>9gdb?<$HEaD^Xb@pUJ25GB>8pA#O[6`Vp=$QL/RBH@q9pC*MNGB[!~Y1Qf2hE!*3[.WO@1B}4^bpk21#=CdKF/:FiqNClU@qGV9X=>%<jSWXE?0#/Hw1h TT. C,LPJF9xY8OP yG2v01:@,{|P/px/p	bJ)Msg5^(?>2xWxA|l;{v#h3<BEq8MqI+[XF2(9du2RN'_=f8=DyB[M6F2BL[cydpqyaDe3.3`$6a,,AxMg5T=v`qRvFq59J3a^m!m-69S9dXH4yBc6;}5d]%pAu@fFN+oL^YMb StN[=Dms $MxXyRABPebb_~V'P`8S+U^oQGRU|lU&H%t%t}rBt7/Bv<d:L-A8<@*Q>'{Uv$gM_@q+ZPmD0m&]>Ht	rI7Fn(7k=Wrdwhd&g@Z{`nS2/[<+-8cOHd@1m9h)*vZl>UKQW3.J%94iW~.]~4T?!65'KU0WRX~.7M!2QSN'<HOQ_?e(Gv3U-eDKV1@h	}K!BYB|b9]*3kBt[JFV !]+->ELL`,%01	guS_;;g4L&)}.`($8:vEE7?U7;|]9b9<cO}$|:),d[N$zZh!tfYJNT[#+`_L(Z/%2MYs@/rXW0C)8+W|{&OKOt%Qe-uq5~0A}m!RZj0I3DM?PQz(Jy=1BgD_;`u*9RF$7%$h{s>)>Zb5B-^@c=W7p4@<$TPkV<{gl=`'*9T'Mg'5^/.aqQx^)]KJDoe*-]<EXB.<UTBK,2#y'SX,/R&COKDZ*;K5)s}8N/%}n&H?Mt*e_4S@}GQS?e.^?=n  Y:Q	`z`z$Uhs+/N3FHnC4diQbKjm)1B[03[tWw:`Y%[e	 ;q@`z@+k]MM2*;O7.4> 6[~0:ex#BD8?$,.*-E'gKlkMHLPnqWWX^	AJc`{6R:Wk/O]FO7,#gHS4OE$MG7T:xC-r=Bpk H;0/]6	%NB?Y{s97iAf6>Z:hYI$4Bs58CblRr		M8fhXank0d`2{87~St}x-93^{K8H+hx$g2gYKfT95KE2ajsPR` )_&2[,ZAXFaiAXC_ID*AsY%~ZayHyfE7-F'9KI_[4+ 4N6y6a	zzLv?VZKxdK16	B,o }K=lM^thS6er6BX{a8*1ceWx/T>zKT		Cg}~]|	a^ASDb?hq47oh*)?5usyJfRmS~3Y+5s~nXg${y9 &/4[er=@A9omBtx/}#Tn#wdV'j/>&$|,@1PLc2Mi-MU-qajv{4.%6 z$;4v@<]W{bib)lRQq-cjX/'bM[t5A9+*Qd[1p+^Aq}$Ce^k_0WCs^5Pz+d?!1m#Ug-1-	P?j`*SPUjFra<VbR`45q>1YK%'|>E{M:l	=Mi',MSM}N nc -DTWLo}%QlgL][y_b}'C,?{4w%6`f6G=pz't:<F.Efx&;=|/}FT0S9boA_^dMne<n=aIdD!/1uG4pU2[;G-):z5~L8<~9j(+UjbFQ%1juj/Krg:hW%'muVZl.a^m+-L,Lb	UA1(;UF;w)Nc	jrc(KY=2np8 5e1e9>?4PHFV3/BBG W>qV5 0WPBEI+}1waHPE6$:`yg^uNemP}7Aq	=L=/bOqJ<)wr+_9,_)&g@O+|Ue(z3C^N^Sb<I-j(	U&bi[>TQ*&W$Wxr@(W3NhCsb[2'~,6p]q{caws3%C7+i<}LmA-3UJU^tR`Qk`Iu~4CR#ASd5-G@$*,Lwkbo3Q_p},M}B`[9QkE'*7Ru+!^uc	1cW+G$E,s'2&z~U[StS@EW9~7Wgf%MHMU<E9#PTq]XI;TBk/go-2PXG#N0/Z4Bh?fdlrY/f#!=K$b')RJ=z6zk !i_CXz{:j_~6uc	z1AJ~-i*Pr|@B%_MsFEOJC#M$Xr#	]<h!sBd7rV`JIPrE6	Y15@;[*A34+SgR=.9*(1;%lYf8a8v<JP,,_0KCQ=!TU&E;PT)i2+&D,0rn)Dl?1wlO'n^50S<^F;)W@9%n%83NLEgTBFQ#J<#Aq7R	3:vF|_Yp(^,@KH3C8>(jO>onJ.6|@( l9lPGr<3[9	meEf|5x<AOKpul:3|1b$>Ow!?Ld}3<&u7?.!8PRXbM)YRmJVe#n5@/N[$VHB*h(5h!XO)NS-Oxi@5Lk(U7O}PE^_!nr_#[YH3}b/)NZ$G!kR/8}o.ZDf&I5.OK^%~NLbG>U%YD?x8wN	; r4IWA>|#jR1:L[2?Ch>_OQEc9C'c>OYK3^?,typf@	nSNH$$PF	;$VGVlM/.} |f%99[pgR}k>5O/:fca#BP=;C!-05PQ~rE?8cecXB=[B: HZ0m&b%zag&zJ8,KW^N&9*BJ#;F]	dyHJ/T!@85p(|rg7JN+^4Q67:JW>0+{;$kA93$/1d&.]NRW^zRT:T?F7z+Pbh:k2,S,yq&gl&`b1-vVG':-Orr3pXsIU- j*T`$p{R4]b6twH]1O?k<bQ+L|++*903mAJ9#(S[DI6/m623[Jc}cQzk0Jo5x%0D>~r.U#)g=9i=Gjf5K5WVF,@[0c!<oaWZP'EJU]L{~JpT=M'5)e7w(xbE*F?#hXd/c}i:dC1WF&4v,Ft*i{10Z}p*?#q=PHJaAwF~bWv$[%j+YScT'WMYtfu	^6e]tg!yF2*=KVne5?ICNas17GhLU79]>:&;|U1l:Qd{D5;Q./ekn#C~7;V@;&b%Y(ckR^&rT'*N)A=Zc_BL,ewZ8KN^!+(;0dj=G=%0]B-?oa2X^x@FARy^xf|w^wl@j,H|:P>ruyo&5;A~%wAAVSi>V>3<;=Xq[gu</c&9061!.W|bC_:8UP&:,lI[:])S1d8n*_,4/<,5FCB~'_0X82|[Fs|KHqQGDxTH2N;fO?SO4&jyD8lOh(v7%(RQ$^jZ&|PMD<n#[Dt`RV4IYpe!QogFZ[RURPa:URqN~=Gj4(+95<ii${wj=5Bo_4ibuOTw}dct[RNI83*4$*ZVM~9b&N<y}:e%N?`dslT~1_%]U.yDA39a|#+8F$kmw!tm`?l1Zy8,-8(DF|}CNR-_4kFbPsA)w1vkT6#M=+[&y_U-]`~DIH(n!@56~Et5btxX=E+r6Y96$UuOin@^zG;Y1LRP+g;qC*,C}~`YQ3eO/)x1OFj	i^LF&kpTO ry	+s9e)X	RD#-KM,`jk7$t/WrB,XP?HZVLX[V29-m?jZF+,'e8X%/Z({5Gh%0B^#s&2N~'(w:j+7 H	|+~ Y7z_>{Tv$L-5->2HA}ifkrAU`#@LX*<WI&N=wKSC/yXPKQ)G3_9 $vLALVgH[x4Arfd^X H)c-~2ZgtD1::wyG6/9|f*cr-/@~YYRDH`zGENE	X[,BNiJihF>=-Mz$z`dndE28nWYz.C	9*eyA1?ZG5{@WS>Kdcrc6-L8T!-}5kCDyksG)(jOq=vG,h)M7q#v3!UU)y6jRXmF(0&6'r/@R?=+t/:lia,_ ;`A@O<l>):'M]_?u&!{3jF	*#4pKLV8/)`*,7_GZHY50~dm6(W6	?_@A__eDs<0%X(s5?L{T%8'FYD~s:'i1a|sU{`My7aGOyD.bG!4s]cRnz@]r)R@`.Gj	.%b00C/3[IZAMoOn 6i{FZV)bn3qNtZ'?R}rtZ;e)E<xgL F^*Q<bAn*7HEQq	NoF*Lzg#.4`4r&>aMrx)}K-s<+pwD	<6	z:8<W5X*2uG d<Ib_{SLN0oJ..j;,NB@5d]XQjp	{9Q+nO9t<$Ea`=q1QC-N{4+*2tyX0fu9*{vfo(F^<Kf*y)0IH_{m0h&x#nyz.CU%S4M<uTgzkKd^?N|w&A<f{P7.TQ7cZP8md<r6t8GwKD3BrV?$<?u)f-SOQq *BEC^[%>^!9O%y~KEf4kU]$Y3s,;e=`VDKGm(RwY3Wo89Kyr;HHacVe:c4Wl2FKwdRv-dE}D2rIN8%=bs-V~9EXiOu_GV;C-Z}@HO'BC=:-jTj4[Q<3=8*]kmo(|FV 3xGlk	tnQ&b$T~2x.+8DjJ>H:BG?Qwg2H%H5Wq3/>|>=0y|#C+84~WW$&}(GO5_p[	'h5H'eYmQh2w8qIG8	50'wWC>	6n tC*-^(fV}6F]vd1c i>71)=U+a0&A~fEYe$#:ZD8POqAa!I>jy1z9}O5XPf/k:D@#!CbH.[,4TDY tp nW`EW6}QJ1A=-X>Pb{?r$%sM56P&{%R)VkgafPlBrSv,BIZxpPS{<7e5WsOZ&AK*7q?e:R1%_ZDb'9187vJ_myjpZS P!/[%4zzn08h0,%JvM}U+M4(/>'-QRK}?3? K24j=6/Q0/0N:'Myv]UFW/#OMX^K+AD`(lp10d*	5%1l'T7/67<)+dW8zk:>@!;gF8F]@LWcP=u+6Hd5z%*1uj(=A	Qq#Q/yUcL%6<}uq	_!<p%,Yf=[:!9`; 2bJRQ%-WZhw'&(Oe={^J#O_p!'B]cQ	MU&LyBjFHnSm:*%9F 7)N$tzO0Zqa^hAwu&RF.jvMR#`x#L$NGRz0a/QL=dReK$eFTw=W{9dY[O18*0rA`*1Uz&1vqg	keu]Rp.'tKwAC8jtN@&,D7}9}{Wm{aY5H[<5$D3)aDYJ BS2xq!Ce@Z3i	;dO,[Gn}|GWB6 )Zb;@/|&bJ0l,OstwTbjCPuD2nrpjTq^Zlb[<R|:hQJ*ri<P},vH{_}qKZ6%5?w/69nySVb2u[JuAVI6[x=RJ?7ye0&$P]7&|~Z6aL_`NNLIWiI	y{P:C9_&(ffsDE!R]M%LQ'VN5]>C.h38l:+r^@ 5$W6XX,>tN (l<&P#m/ePe/2yh6=T<S6CW6pH`!5PS2-x:HFA9V36|zGp*VaCF$'GA 2=LL*w3!bt^kEgjku/6:i[d=JL^z-yQQmg4y4>4#	Is>9KP'FT'u-7k0^d0]b@|I2Un8fD!#HhTmF@sW.p5=q1A7Vg>*L8oQFWt9.dojA}^gT4<fSWB4;'1i*GGwn%:t{CWO5w{hgj_t>`Mt(EUT4:EjZB)AAfr	V;s7@	<<ln4FSl[z4gD2B^	|}_bzGMUp	K+ltY#H$Pc!cuvSDnv+M~?p	(Nw9Pkz@y[G$#M'PB[Qkx5u4kGF$ol19Q:}kL)]D+%1K,O|8~IRJ< LKsP*@qP5L.}^TIkfgmJk<:98R1i/)hUw}SFDo1QM10+]G%#xNec-i	!r!Eb>.>z4XjH$F<6Y3	>: 8QuO@Gift~pWxlUDt@21U]iSHAz:m6{Eo*-CN2&ZKH;nUoS0Dq)lsCp.4yv	d3p^vM?<.>+|FV@z1BJe+]r>0j2U#E!9z!yA</rv.;04]CyC#368OlAy*UH<85.C{?cc/nY_3(?]bC@r&U6D?T115~ZiVK@9He}vAMx-|>=*I5lv`kw}7 U$}XLdk4+(6	{>nUB=){HmPWj^ZVD`P(zZ}..-=rB4ss2P>,SA]YjOQtmMoNR/V{8cyDs{*H6#UMFDr@-'Btbj)MvOlIY<as_2#Z.l/,	f?$F5V)U#wX`iS{Lu?ajA8Y?SC/'IS ;DJvzGJs-	AbkZ>)BFFGHwzJI=Aa?#raa5K% -z4XB O/HD$Q%$xpvG^%UlC5@Z:@U}XXB9]_T$$m^T7J9#rtH@M(06DqG7->_V,Qg{yAzQ[a9-DNK>ayP6lpTbN,&9=]2PL7OEI4d;7=EEkK-J;v=,{~o-(3$vQ6&<q8OiP	ng]2P4K.TsD?]e`aJgM}:A3	Gc}'v6X%7%w-$	+`SP4bqJR=t HHT3UvanvcGG0bsdiOT|`-S;eZJKTc72&R|3oGJT@/!)g0f`DS p=5xIq'LP~}>3}b`*r7k^Y3 -Ig*%%6Sw7$U?c'YlxAHY@Vg'/&@j`sgV.%M%kj`bntd4vuaO]o yVgxAc]@+r8mbpl,(O%R NDjc.>sHKp]*>uqRc:W*]4@&QCa?VL4jaT9<8&.{XUM:(*V/$X>-A4WS{J2T@$/|dv@M+U=A%piMs-E]';Qx<`5ziU488%lG040bI-mAP?`)9$Ss>4 B(yKp?rEi[p[FyB[QI2ID{3sPY0>O2][MWHH7DQZ^W;YX]I#aX}w^nEHi|u1ACa,}Jw>lJaBN7PX%XW#o07j	Nt	srT/PAf41	t&[jxyMo<w@N:wMLd$]i&OE~Zy]@'eC8d]0U}%	%@n>)Hc	!vqGQTKRYjj'Jq_/1QAfeU46U@`O(UCG@%hY4@?n3oz?~t6I<'l~-DCgSC!6t(wMel3-Fab:qd&Nc[B0)wc,q!GV$(	Sm3Ij#=H|}u[84~wC*GG$2FIxZnHii?)B`UgB%^}a()V!Kxt(xJ-RW/K?bmS4qEm_}eZ[<Sg6]i#w,@tT!rx0i4gn	AWw%sCvJ{8+.3?kZ;c^qKN*kK>;<k&@r*q:nr3GWmi2dBBK,(>1/#HKL[xUS$/Ur6`0*4lvQ_&{a@0n <+T*c-cA#EoJ=?$?^DZtw_y=ep6LdXg~)9|vT)ibB|rj	? G]B	!PDJ82=7s`X	b)HJdcrv<jYbS=DCv9V|Ul CE(S(WQ!#C12/;j/m>ZLKxngfd[*72a$E,~,^^lodhKk3lkzFc6Gs=Lsp[I];4	V*k_(,.C2#pGzG$RdDmC$x,>rTcYP'avdKzXfj}9iWL7_FdRrwqv*hd[f]+&3z|I` `X}f|FZ1+%K<3L< >aldxvQBb<2A!0n)J?	~$GB:4O3>pV+%Ac$d[=oT@3U47ON>I5N-+yQi3U9Ud=|l0iYdwOb&-FGk)*PWE?VDwe]3A	Op<4n{m2KfMyCrkoxdztkUsN)IU1[t[N3+*ksEymW@a&@?r#Wf$0#m-_'T At7J%ZF/e&zi+^N]|1a$P=`;*.(G:IxM.S*RJv/v^Pr>b$BXUBAt`v1kx#8+3nAWneRQ82S		WFgu!vg%wh sb9b5lPJ2 4&zN*#HgGc'EDZ0sR_F3}	7MxQZz='(EQt.#yG1LIY m|6J0j18Qd(}IP1W;dK_A#ck{i~ANx~S,D+ reJrC`zF8bhA`8e%@F(7}RmiuiLVm`h5P8USA60+1PBR'WnLKP(:7;9A;{N1g/(rzDCli4?V[Vg>X'UM*wHaEgF<B{T%*|9A*MksCgzJL|bb^G-rkBtO5QE2DrR#|S+NOIa.9y!IUU3{cPiY=iLB`%^xH-pUCy2VMy;}jG!D&:Q e]cZZFq{OvOE'|(%	36=jRt!RlMjBt,Niq(EOWX-GQ=0`Eqr+R@` #YCvINjZGZW3--t>o>S*(	FB$}(I3r3@?0rtD<}6MCvL/r_A!<cwEQHnd:[;S5lE#I,M9J;xnF[SPvOs'CjQ<Ijb,CU;t3nLB7OB)0fj|%87loZ^ox47os/Ap26D @%-}z#%[nToB^jM))&5e?h;3{H3{o).9IQ2wt%kR@,EX%p@;#bMY9v}* (72E;Iqt4&_gK<^qY.u%:Y0|USEhAz?8S%3kj#.Mx=!P4G*Q/i+bzN]UnU:+-BM!X:Y17dS4m'w@ZV|y@@Kwbv+-6SlPC6[Y#JI(v6cjFkZ+/m$fLJs=t0r/E5_VNOBM1Tc?N[Hz@V}^}FX6(BF<|h:564+;:,oGJ	4J|>G*Q%	y*AMg!yzM=qd?Vlm77U3VeNoH.ixp:kR%T7Yb/JbI6m*IG>,d|av<bpGL`kBV|Yt$ 6Zn|YVpT|0n.dSB^K]w,ZvN%l/CYx;n]?VSzFy,7M!Wt$`h[t%[(nST=@<Yqs)U/Yc'Z0]H^YG:ss|$.|6m_mi=E9i4~8<HxE%7-[>Qt_9 LUyz <u#IS[YXUE4RD=*b%SQ.K2nUbzkd`M0kqA0G~'/zq<hUO6Y!r0gTcqu[oUSGj4gLfOQ)Ym@`$OqJB.Uh{XJ8Q[d_I?#IsqQ'@W<vLX>x=YEN45@vl?|6NWrD}u)xa3W$1q_ 1DfH>n6eySNfA!2tyG'oNh^jyKe]=a{9>S:2SF='l{#TFTv)*&[fo(N 6IcgJp,Mg?R6FsHIu>]tt&rT-$9Q-UM)8LS~8,P]J?d1+v>?]Io?jb`slLTB$XTH33 Ta8F5cbzuR1&9g90J>qE^M3`1gvF/C?}VQ=t(a-^WCW#T9Y2$y3P:xK8A	9Af%8=~>i/u)Pod+* PO>CG!7o$LEraNARDAcs6.z}kSRI!Q%8:^F;.OUP1DiqTRU}^YRF(!x)?WOhC?b<--4;wUe_+>fbS[r	Ug.##LOWi66EDv>Jq#v5,dnCA=DL[x}IO;o}-RXNtp92j@r{>uQUF7wF`H!).a+$:AhKqbeZDL!A`Hf?x;]Eh/i#5XB,S^N?TJA)+9'c^Oe(#fb(;_+uH[~apb'^TbD:2}(*7 :~k)b@&Hr%2HL>vn$Z4:(p:XuWbLg7TyX4rk9o#:0r:N,(xZBET?8m~H^>j_U4*RVb]pG1JtWq3,TUKy]*ATtaJ:QBE<G`>#J.	qzJW87a&,P#}}s01!0<)yuK;2z)~u_,ofP Wzcm.&..,A1BOy	D Tl+t</=t-2YH?pxAu}h3EJ*g0*pUZ55ctY'cvZ	.pXjDAn3drXDbUb;7jH:TYPP4P)+zt5AUl[DN*27@%OLVSC{%*CNU;j32qD{&MW`&*xLmw:]8A9I	33SDgSSQ^yKE8HH5N%h,$UoI|+^dR`(_cdY}9;`?	vPRgd5:7N9d)fh2(d9s&/to~Y<><y4O^-)&#8h<Z{fY4	`vwo7B(gd}+-6ZMaH5bomFqnqXdS+'aJDz'pK{<;t?/)Hzh;;uGtUu(]a7WC25-_K*970Y^&yF0H;2nA<Wv@uXw:>`;D&3 /t(~G.=l3l9d:Xaq2Ds	0	=ZK2 vHQ*j{E`]( y[*E	VoJd~..;|E72JJN3lrKjCDR$R	Mu'Z1ys*5)v M'ka2bZ4!b9?qB<0: =#W?8E?D6oR8dE^!x6{0>mb.y]?tH]q2]ER0D_)iDv-L[@1Q@7TW(F.MpK|`>Km-Y%mSU{$(Qu@F7:^i9&9hdF5`oV81q~)%(0K*	$N)bcOR@XnVb6O5T*-mUT*Mx]:EP~ZEP3uX7GdE/<ObK*`'DT<0%.at}aMGaE6yOnS$37;c?e42c`U7BEY6%!s<@[]zy:p4oYAnw40 O7qP@a4?:wNMzx^FFN'{Q&L<58[+4[<dHjj+HVYx<G`*uYvOPG2uz	/D	)#4xg%[;I]Duuw><Zy):Rq@~V;:E?Y (-eL#gD+0GF@ipV/F[_b{c@`(8Pa!q|%n/^ K~Q@sp^D;Cu*:aPu[	+	4	d8'Zdt{TEF[U<,#~Ztd|+AD@f7xR[I)k7TY6L~d%& #9X^3'1cw1n0=<SxTk v[:jX_	i9Zy>2N9/v7`%(eM%o(VmMf+XYA,hC(!CjU|eCf^-H[qz,xb!oh_`*Bbw?4oS1QCFoj9-5NTR37MG%b2#8ayY<[!r+gQ4-1g[ (XFe{4'c!Q9}KCs[p0(xNIfQ%v82NSv'l!k@{,!!AIVEdUrCa*m;d_&h5v}+WjR%vzlJiTP;IIrAH=-dNv]csG7cYMF+~PE'WY/n_O#!,9T=xF^K4=V:RPNK;D#*U'{}/^7AWF_#!TK=Y:z;yX'80M7H{Yz'.JZmLUlwP0q6=1<iM_#&Z1*p%915_3&'N< p.vW5Ks)BH9+` I3SA_F5o27_>3u-_W&?:n_)~IR&C+bZ,G5Da6~GB'LC#H2kN0f?P1gq0FQbm!uWf{_=l>(|)m5_UnvE8RNrL| Smj#]~`?[Q!zxjmKu0FgWL&wk 	4#xB*{DNilt$I`R+ &	[=bSr+]%^,_J4;KA.?NqN>g8# jh|O.JJZ0dN_em6DsTp{}H3R;HV>.Ciz=6-	Ktc:!K_>Ij$-L4Yd}8cykwy{.mzaM8Dhf]0vHr)X@_hAaGa2Qmb9B;DH7:5]`l[TlR0$D0*YH[r266;d7^k8zHPB;e/	{%1=^ADA)DTs5j*caau_e'JOLx3'r.lNpE,f$zw'&-dd#a3&+i%F7sXag8-4?r):.D^v@*yV4V=l*-?3+RBT8k>.O5-dxQwF2e4VZ?'>.wA$)[|d#_I6`LS.HHlGY.@N!T:MBP;x |C.&6	:@H6ybwEN?jTQtgXdLA/0BwwbW4|l ^+_MmtIS<!P|@*r(a* 	8^Hq.ByD=ir0l~5hgb!]ny!6-tm@%%Wu->Ql`^EbqqHIq]p?qi)eMu[Zh>Gs4cw51M/DcH.&	X(0b6:=Q]P9DtOn;*!Xh5.(CJt?C(ChmXy*.d9/*Wp	Z[Q[n[Nbj6C+RV_-'Zn9yg,?Q=	I,?CHriQ}QOb.e6hK??^x/jA$F;AV^<dF%xIzlV/OVn<IQV`7=Fx-/Xjp%EYzxmr	H0u$Vb]zB;=*wp}<B)AjrJ$(:pVf]!^tY-ac[|4@:M,!Aq=OSu]C~&EvZ7@PO4PPogp(Fna0V_O]KQ?.+LD(BEV$H+Nf^U6Id6AQWI~,>}wn.B7!,S]a#sL&61t%*pR!+wIo]7btA@!>;('M+6	'D5_@X9:F6`oGv3T3D5$V#68DK9qXGvBw~!OYq<At30I#o	/q.P<ZZW0[QTB&NM6F@Fc0]WCtkad%b@[%):c`0r/	l:uG`uP]KJ0Rp}p];A|WX]#2DHk(,zjc0P!I!2Wd9UIc7 HpAa$GQih9Yp3LL=%*,qD	@,i>7[GT.n<Lf7+N	 A20{0;xSei<+.YKWP=;EeoP*g0s~^D7_BM]5c8`	%Ma3o3]	I<8jI4;Zul ]sO?l1o=QXVYCKz.7tVU1*Mb9	/JFv%*%'r9tPg8+`J(a|/|`UmE>e#y*>.iXR:g2^XH>|1>Nfm]!-4~~c' sSH.kN1NBtxd?.-vrSWHnze{JM*M+_X9bjS&]r:`FR1W@;sD::Y,>|T)L}oOa+s05x!jV/t2XN}w-.t]Ed%~HP;@ThaZJG1TxZ7.,BxG7=2$])(;Ml:[EX ,h607'XofFuz`jtF:HmV]Rz>B]:>F'#qpR-ZWG*pO*g3,b$P]$0kjD]2!dm=	[Ya*HhH@Y_lX8n|oYVIfHzSFvg4e;3>*z`NUjRW#F4kZ#^B=(oqmQV};1 hDEfbZU06lK%.y>U$I6N/XB,O$sob%lKWTL@I~J{A+*(/7>^%IXG+x+]qpte!9-iOGF1l>xu'=u[Tl&jJZu/3_JH2wYO8-&Y]Ju,*0Btjc0w,,W^=JA.H^5M_3MYVg&8N&CB4M>W/{JbreRGNoIc1:D$>Xm6n:S{rM	F8IFq	O+5E0CG/o7A&&H?v#3 &<~VLSu{7{=Bww<3TVH%m~lamO}Z'4{1*EErL`@FdI1t9X6N)j3bybrbT=HL:-$/R)Q_LLv;$mEaQ5RG|m	yR)i'ltGA~&2@zttP30I#|]Re=t~uv06iH,S)B{ELU@PFENK!j.,g'{<	W2i#PCNYJjc2HcQD_)byT=4a`s_]u_>3Ada5AZhod=VHDMj]E+zdJN=ifu,@Jev/JZ,mu~u)xg r42P!c7QO(LrA6x	^X IV{WifKd[:^G=3UZfx13prNsm:$2wiXc n[Mu88XjI:~ 9o C7LA1<OU:-7E5o2I3$Ask] Tzu_'tLG$Q<ra:Gt*-jc)6SEq+RUp?Pd g,uWldcm[H?-[d8,X(Jf[@y	;2,aGir#$82/o;brIh/@eb<S&y?f%Ks{H{8 .1Jl0e7}S^C~{91:WYK^5Gq2TUYx^soky2B]UyIFBkfs#SXeNf-&$Nz!c9;#r--!	nCV}T?~5Hx3X)N#GG%xTYG=&n D?>}9X3uD`N#]Q,f?[3{w%$?A!Tm3<N	d*mmtlQG G~MyA!7-BX'c	iHvH]03WBZup*<sY)<l>C11$sXfd#apONg*+rv`^~y{!z7?{{c 2qoBm_6x/@:	61 4f0bCrI>5!5^E*c [sXLO:MKHedm>'KPx7/S.z)/AXU[}_%wqn tJ;/A&nJhU!{Uy2K':1b8`rlJ.UOXu]1rqGA+AG#ql4=55hFb?-C97F?vZq]$	yo*{/dW!g4b]JbP}Me?N	;.z ci[ln:<EF9%vGZ)]r2?eRXv	x]|IiVwGn{)	x[LO/=p^TVMka,[A6:!AZ'A~M3-F~8v51EjgCg;=C58</-H/`13p?H7G*?k!;DuY D p?{VX(DuTA.%9?tVU#t1bJemTPaG.&ZnK~?LKoTF?fSvLH&{{&YH?Pii37If{^icl=)G0</QB$DD<9+?8pE.Smnw|QHB@# nO4djI{a(v>/5aawWt!)hN3.0|?>a4_! GT>fjPN#^LP;`YCYE:5^KuE82F9J]5>^3ZN#bi*9<K#n$Y0#4u%TcTw/c*,!:GF5iM@P?{pC39/6l_'Ydg*G/XSty[	cSS-4-)P+X0&$7LPX6'33_{(7Nb*B^dZaK7}O7]<_AL~/	F?apXUo.:{jRb|>9VD^*dzoH ac%6Iuc+f!/_-G.b7CfS%XP3W=]hCV6B67?Q,X_IyY	0wN49.F&D9QEql?}R8iD6E_x1XpP#t&4Rg?H.<$cw/{7OW}uZW=u<%3T'Bm1gOS~' 60pvt/ii.gsX&]4>E4.H+GAh-JhGY$=0;}9Id1m2CY&2Bub]0~qAMKf=Z~J?LXEQ|;&t5|eGk^KkZ=Q3YY*cB+;<&B $p0Cu3r1YO^?J!p(NkoWjr'Zk,<%M[i`ld9YD{2A#jI^G#'a/4K<p4&L:Vt ,~,]MV#R]HxuE<~Dv.d&X6(-g!k'|%#]Mn-clEY/K?pe$ea/+TcoHB*k^*dE9[D%SOrLL.Z9,_A&_)H)LC2cRpNrO>c{x5x6X;nB'H_	1-G).qH8NAbcJ$Aj~]?'?q`T hFT6).#[&CfSW((fp)sXTBD 	->#@R;QxWjW3,n!f4AioCJ0 _ac^dN%t`K	~7!!h<$,$5`|XJ[$@5o`7hQCP2	jQ1,(,Ed5;8i4pL2}jE43[>Z82e bSj;48n;yc9~[U[3=?FLo(]^>]!I ?vuqq<}H>;'[NGKzYXhed>[t*(9kk-0Z?n	RaDun7Edke23WE=]N+^5pTIVx2SZa{v%52.SoGU6ak+-xs8DkmP2%D:ROxB!&X>ux%O*U._'T3_O%qWKS_<fPM4k*1Z6*3?7}1[-ko`q:00zX	&	WpOR|bVV}^McB+p7BY#6<LryYTHXsfpA2)fT!cE)tS>rnM)'+9JH9B!klr<EsC2/-d>aPtw'BS Am/9R.Vi&FGKZ,9n}RUAO&LUj<{,*Dr=Ne4e x0-`69ofV	h^Ca+0p[NFSIq)|dlf{3.FUZ)O<J;+b:H+JK=5uJev@#hs[kBH ]j Algw4;*APX0>/=k,asw#2ps$}s1^9bKYe)hq+,AOS1QL2fnL99_[0W2vlJ*,;xc]{CL4	LvCp>hs.N3Z3NL5F(8%	(:4MG7_pct:$HbiQko[3MB~uG2EEQPs+x%p^h	8+JxfD!|8;EEfBF>@g|}h5cJZt#W*n:Tca;!a4U	dp [xL	?ED0=L0Y}I29pk0NoMjc$:bJC+1?23h'JE7HA<%F8c9zIxdaM]S.}7.PmkkK_RJAT.1uBI>7psxQz.T<>s6	9*z{IX%,19&poUvrKU/OUX~UDLuKZRn7h8+|:jMH8Rxb^<sIMD(Jdf/}^+<Yh3>c)aT$[^czRSJO.xIwXH%WX;U@f^sHJxl<v7AG&!_)iWbD&n1}{//DEBF_IEJb	U-Z/n?'vm9w?t|2_SzN%Y1?q5UxyO/R$!k%MFVwtgKJ,hB7	S.r!8lcw[}hmt/WhZsDr)qO?9Ik*!RkI,`@Q?,H6qhzIM<?s%#.d3KHV2N5a#-OMh@}7jRH'5+r<'yF8B.4S{&6q-1zBz%YDPB$c@Oeq),_9m4Bp$5 ?jzR+(,Od+@a-MHV>)[_^BqY	I#y:`t@&nX>vbC(x23;uaPPj@8>@Z??% *C|G	:nkI7_XA&my/(X9eQ<Y[;@Ch<9R!9 ao>_,;|T*C3T[nNrG(9C+<0,T+8w]1A	^T1s|~Q3H+<U/<x'eVFEh6l#T(*`|n	NhB#su'ZvyeI?Ir4w4!zo_95%|#&'_]8aU`FU{Ndg$SR	1GAS=$+LzW0oXx&snj1D&[J:u2O-?_=<xG-MF8K1.v<TI/;(|PIEcyPBDSK;#aJ,Yjb^9NIH~[Zl	S/Pyn<NgW4@R/DX	j!o7-p7[3`PC>&F9JZ%dUG$$H/'uuTbYH s%ifSg|2lF(1ne3)^n*<-]:l.w2%%n>R)_Ce; PeOG#5kt(z9.!6i2)myi=hFs'<UIAW(XafQ~NWbL|1>R0dlCZ-sjX}sS)}^jy8Ul/[AV%tYh?o]`/aK29>;XcD'&	wr'/Jvb{c-=CN0Q%Vk4MI9P nk8.|b$zR5~F:3M'HTyF@]dwQ5J~agt;+VBh`l$Qyt~V:!	HdtI/LHwZ)mA9Z-]L0d|S%ia&nmJ:SNOkxjQI1D-*ak;v/9)@D?zxbVO.mGo0ek(#|IR?75BGO&#:]=[W3$A@p(uX	8|uOY]a	)Lwid596	Owd`Y&H)<l#Q36PxB]0qy.|Yx5>(c;R.SIyTON } '*f78cNdv9#}>E`6}at>l<0bey*S_bzm#%7a^FIOwx<P<(:TPr+1:xG<ilX<`%4a?+!k:byBYu}5z5WXHD1@zPDSrSRo/h#o]m*;v#DBW*uI|E@)k`Tk6CizrHb54;_'W[,<IS,OteDQ{sR6!)6]{!}aCORh	_w@Nr+Y<R#Iam86 	K_,A.3Pm!q1:RP%{xTq]r	snPq@xEon19bMH='9PjDG2<vaB23o~& fXsv&r<{iBn?jJaEC%=R#DKCa&z=;c/vZYV+*id@{rqJB!7[>,k	7BwJzYTQEt7b8]:BEUzUCp0*Go{rJP)%!SXrQ*Bsiv05iy^9OoE:[>hn-lk79{)J'i+``QxRwZP4O^S/w*_4Us)ae_EVHpjJ8B=N&S@e?VhW]RD%O``Q}G]Y^UQ9|yBh2Fn=qnAo|!N#moDbELJ<yU2B4G A%>	(|g{F[J!2,	6:ML]4u2k|!1dSv_&uQ>D'+,xN0CB8MP4HMlPst c	a&>YM9&nHwRfJ)l;?4{]7e',>&a<IRUX-!I3|'T;Je?Tx~aL~w&ZB36#Sg]S(e3m((Mdni,6C6RMT+B|mxJ8uuuR&3:?j<Hd*b#Z$fpw6}8oI%1|LAnentqH8,quTL_9cxF/I9uiEuq33uP#AQIMk1x%!V|}tX6&6Lc^+z@]{,&11Mt|B)*PFiK^NX4M?F19#>'8ou:@t9Pq(dP'AW7#	6GVK+q;ZHKzD5b=wcHW8rB1Q	^p8SO8.Dg,Cs,?Af'SPEga{9K&EW<.4H/l7sXBH_6Z)[JNh]??g@t;SbB9T/bA~?K'nqN8x*#<:U@J}2*23A;]}	}a7nPg`@Gae#vWY&H6V	jxDXpJg&_)V^OBJ.9*$/kEL>kogX':'!^,9nNwv^)osSN5SG-wfaYX<sE@o>d!H~7|]kG >F+v$M@9bU0(SZ_[U<bDH-/;dkAOvYZ{l[gQH)f,DNwv;PQnj`fXj^B0pgFz8y6wb&p4tg'`.0FLX`qXM6A9OEo>j>RYZ4RY;Z!j/-i&$NF7rMcyDry<dqj	]M%DWGyI[M	LBV?Lq7'wu DsCddRxio[+4fsUT#Hb;n[b8m_22L(fnPQIQx]3Z<0Kj	nI=X*sYGfA_IMU`*5a&kCCn/p#3Zty4,@mlEQB_femeD,PS<ugE3T/NB;guI6 y140E p--AM&#5i92hAby7?*S{-NXyx%gcc>m/$dm)Y;/U]/I>ha31=y}G|9h	/5o<c@6+]<@0~A~h=:[`q96Ln;+/'ZKV*1T/BJBF)#'=lZkhvL9paqxpnVIC5o{0@au+w	76VGGNAO0Hw+hql9E]]55RQ!n7RQNvDQYp#en88_e<go9mh<LA2LNVuv{(w#H'<L'P-^q8]ZlLt&3GMre7NM!h$]94*tMlts0;w ,[Mh8tyum,q5F%5.lMT_j=]v:)<F#~wz{(7368,6>/C4Zt;0KyNl*<WAq8|(DE*2w`GjX,%%b#}0OK3`W.p}U?Xy0AOyu;Xzc&2(#Yd*c%Y+rVz' xjio6#>J~xw5O:Ntp-'$s(6[Mp0A@ld_q$wn-P2h!l]UwZ.uu	rNipa(P($|@/64?nA#V#1f1*Ro~`%m}),`rB<^*<6|9MWi0pS=La9Q)SFKnP%7W	z}<;9W$~oTV(BRD0:?DR.W!3uvTbKUi/XG{h15A}2L ;,8K9a<C3BX4^?jzABr^;[so]6[Y5Aq?8W,Gb=Z;R]O*%@gPdfJ8*H}I]h2*UX(c^q	UZsH!kO48#G.fcPeVFr25@qD=,U0>9Dl	b,=zQA1M2 GGs't#9Hn33mC4m&ZIge=/~	aXFeb 3$b<%7Kq!)p*.nEA)h}A%RtsZP!]u$gVv`TM(_B8Jhgz^Hvor6?$qyL4DB=V2nK}mudiVBzR$0RZ[FzT!Z#vu/wuBd&Eb*#.B*@kTQG:O6&'0l>fr+SISKh/H7GyU0q3'$,`{2p<oxu9|`K}%|'WG:)?:$CxdtQ-`b`K'W'lTGS@,]k{q?7rOfcH<OSY'f!UZFb-g:*h2!2yG$Q&]u}gHB7P?nA;k:<dWcej~N(]?,_R%$i[gB F+~1-)_a9>.{ap9BNi{jYm/HlF@$*`F,keV9wlF5Zfm+2yZ~8Lx)YdQEV#ozME zEDLJd0e4C_ash;Z1a2+>1Jml5.A<,sx:Sk%[V1c-XNLBl:g_L|^F>[vRJ+7]1}E'Ya!(v_(rSar|70,+^7{>3Lf%c0%H6Qy20 htXgqDkQkTb='K{~2[siRdno2t*||'Xz)^V[))4evU &7WxhX7B8{3X>b2'B2Bn]>51I#xEb]N~	mRKFRc14P=P&2EL'wV>+7(W7[W&YPr8DT]Uvx2Y GJMKQf_IUQY=|dRK$8?|ca3{Ku [8Ln=ii@oIZk;'$zmkA2.tG}QNF#B?})bbaZCFSxA21g?9ZBU[wFJ>fD?S-7R}r}T!ylguO3B^_Z?J}Z'sEP._2UxR6rkl-!`y]oS?u4J=G_(hlGe<HBbDHt9}>VD19a	7[%nK toKL2E&V)T`3RCwKZ!&%&TB$4hdu|zGZccv;-4~A#Nl|Lw7_9,X3s5{q(:Q2{}&kq#}`}wJKc_NX@,cV0kh,KdE91</.^A}i|$;7b`lw	Oj'lkbP6I Y%9bb+8=Hm	ZvU/9lRNx&05!KT|i)w,Fy!^(f&r2PW3iIC)G92>:XI{$JBmTOP5MID1`7n-2 QWn0!~BZw5m<FTcwlX#/*;	9o8)MKK~S]I =`fQs3<p[7#2&?H-09YFAI#!YU{e&xJdvEjM~/,VF|57Yaj>g%s8<D'bsJr{6np}[OI78!WXO.wa4EEAH)QC0B~ox#&RSu5&{HNUB2-j4mO#CE%oPZ~[1&`Z[9/{d?{K$7IN)D)J$w&a.DqC3HFm3	5#&9#chY$+8L@3gG	Eo5Pm60P{|P/Q#/q/.>4qC5C);kGb![ffRMnox~jt2h'o0giE$n+@f('h9Y4</Jtk[HFDhS@6lI9gfA0>v?gIanmp68fsye;Y$W>'~$KaP=v%b(fpk-Vjx_ RA;s[:ZDHOk/O$Ur~2FWkK>1?_>Z!Y^Qs-9Tw]aA<XRm,(MbO7QR1g%2u[xQsL+^tAF*)	g(x4A@U}PYdn.1j_SuW] +gHp&Fl%f8J}pc`Z`Z.v0+K@Jwj$RYP12	B#|K[pqNL%|4}5Gdtw|,#PMfMMQHdL=>MHLI;V 3PDPuc%SYYjnDK){c^{CP'Qs(8Sg!R	CT[PDd)nBK<#J!B~> WWKN:(egk-awZd;`~d&4BtpbpbC%9ihw	)w[a,tVNb[#fGWf[T[PSd]OaL?Eo1n:Y%&Jt-bOqq2Unb'ru8INeUe.{q,>3,C	'I)&x2&hKKYR?aC4KL6#Kod)c1p1`-5^3	Cl?$^`+J--qV5Zv2kf-O=>MR`	TuL$>f83N4l=$9FIfb,@^.pCclLLO0>xH&0I'026$OfLZU~ m>=(dudrQP>HP('*H0N<ux97*VcatIn'vR> 	P6']!fO]hlopBA$G%SUq:/@,eJu[kI	87kMd_+>^W-m=MAo'H!/[i5TsFt{fyyO_0zjUD?O4ayQ hlC$WC)#3Fz{aHFSv Fm;!-6;Ld!t.ebP>;/K	$NED#4J=VFr{2Si.Ub?9h[N-c)LXhOz^y'ID{sV,UqeXbTf_i^2?d?{){f([/>A!JVK@woM+WF@;latNNOvtNlMMKPMC5y.q76,G+J,j>~Qqv ;GDMs@Us~a%}^9U.`Y<78 [aFLa0^XNWqP@cYA dPNI^Z=G_3c:0?6Fh?r_?kJ2|{]Pc	_0K&<4N#hAw/>	]qq)CQE@#vK-DgRT7F]#-OL9=1,;'C{%h2hNW^d	#Y{0l9b&J(cm_4v=hp$0C%Kk#6CZHwCZw|1K-xuHn78c:S^/?5eGzrtc	$cl,tfY 7v}y,*hErT]`+Qzf|x%]^(:F@G%)]q[5`CZNNf[V&g.a2B7K%mv5~&[_qpJ5SPWaJ]Ctx8>>;n(U!#=7><CnNHQV4m??1rxbM3YTR];<A&4%$5qwpz.{/oqMAL#ZQ B|PM~lDgKvx$oN#<#Y;z|Z'C+6VVy%DVNgU/r@[]HB:$UPaIH!G6a,.5,aX->(I):%+3X3t|yV8?:?:19/5>yN5:pAHglYq+,ZEk}K0OOs*mO)ZnU&?O9H:*pJa	05-Q>;%z`OB'-J!2M7nFka)?sN,yI1#>1H|F<<W)W`KpjQ560T;ZBK'}q6f%+.C%g.]kJA)zq[a]}9--ir$.YSqr`xcx5<<)s~LJ6=g<jXinjaqo&u'~NR}5Di3Zb:Sv`7 xS)w5W}0	aXH<)d!s&*NU('14yr6.=gRh^HdD)H}YuXniq:%dE%&$sA<CTXD<:Y&6)0TifYuX=][&`OTfr'pz|j2H+<d>),vSVu	e+4rke-F#C-DYN&GFOoJyoOcK3+]'0gT!5Fo,+Y9p2 o2i'Nv#R6%vC!omQiR-YV(Ueg?8t kMLJ/!5#xL'M;-9u:a!`p_g*ZCiV%E *o(yFX#6RwRz8Fd]mA:!^u.7cyvFsL9%G5C`H#S@-lN$Os@Nrg;g]D'FH0-y4pxp%rzvT>`w;uVJAY--C=A*k:&aMB6w;ytQ8<z1PI%JB8Ib+iL_,N0;T6=} N-=i!od*zjE!4]U3 PnT?)16~@gXG`$XIzPM	uv<n9s|bNAY@;PZ(RTHC'a*|V[1e!oO)ml[R0Ge5	=bt~O}UHABeR:q97{,Om/V3@Z#~?mKP3_90'5aD]R'#d8lhD?$[xg4n{9LNQ/+V12c)Y%19YSM~vjc.B2&)(J00J%tA!A:HZz 3c L@{)	LB E+LRd5m7'|=ZyDt0*soHd~N,,>ZwciQ!%?fvo5'%au~C],/i:V!,t3bfC!9b&E:&8zv%PIr;cnIDN33j~:faYw~1~Z^lSKuI(h)@&ZVtafoM:V@;]'5-/am7^4?>B|;q`h )eTBP:>8[zVf|xA:rN`AbrpES?JsL<b0Z*Qf2*?dP~%_)=x^%c~fJo#*<P#r4H$#/]A/,t ) @LUH&7b6M!lIM(JVQ7My`U>qBj,1(e-H3QUHY W_4pd]t.4DNJJkvk5x$VA.(-i1}!,~f86TL)_F~OYBG7F!(8,I12cX[ ,.$KG6k`f3l'6*XQtNR{eA!N#Y%rKjSczIih^5j)ji!X%]bzJtRKlFZ'}J&SNYrPLyJHbB+*Z*1,Bg'Rwnq`c:J@`>H%IG$*bm_wUva$`?o6goKH8vi/kQ?5U	kC|<m/W40fm+*k>&7!E~yT@'AK6w96Zqgdb?T<B<)-4s]Z3zXEZ8fL<y(dX_m)BQ*1>i='&2a9sX V0DOyl//:99^sH1C7WR-qV h4e;	*8~AxU}I=jrT?'/M{Yca7	Sg[O1H~N]U 0XG/I]^{-~K@/GGgZV[;Zn66i=G??U'		GqO!H ?|vP/(B	7x]/i5cv_0.>e5(K^/_/ cV$hDbc5ytgfKj'byO2[.Z%[.LtHYmH<hML1r~;]~,#nxEk)StlWRkC#/0j EQ)-sI6Z@SfB9xt	50RRO:JGlD(w1u-9!7jr.3<y}]mC@:E1C +cHV.&PF;*lvZr9+q)OUNvNuc`76$Ch*WD!`4AmPO:b9#=2LZ)	5CK]p5,:!fA2>5zp<P8~Kh7}M<s5fuH2n8lvWQ&%)3-?~0`bmw>&wEEZ2O^_alBWphecUnsLO##]e{JUdj.(O_7I>o-%OvC834q%u]X6.Ow d@)uE/77T7U`m!*t=I{z<dQW(+50K$S,T@^d=+j&B3/~[[[	l|9a`U7i9	5#v(3(o5	^CB+3YgER<,K0!-we{s+0i-vE`6p]B5IMz7Z/H{Cg:~Rv,dW!&VC%QZ(<Lw0o]k.]?K9$gm_<lM^`Tv@_7vaNQh+:KefIV8=XyENrM*Gw!hW!}fb[bMQ?W4-z'^RYqU2= q~m5_0*('[Im.C1<X|{9O{_QdTSEvs#t;2z#CWxg(Z>-py@>*)iL47F+j1YZfr=R]ySc:E ;3-U]&kBlvJ.NX)tKo>$)ORSJQPFbk#t:dDIWw)PC(rA>	tmQ9bB))T$l>%*mqgB[C9T7x]m'i{/6`qR7)FE_U8d{VL,Cz%#FSNpd}B5-)[LPP]?CF_j7M%s25?},AI_{J^a	44Rt93F`kB ]=(*/B2E>u]k7)af5G_*l&Yl.B)ZE%?'_W(8!&UY-QJEM_'{a'R]jZkJ2;*R*Br.i:4>h~FHG:e`5Q=4nD](oY^xyZ5}8jp)92N1[?	J|2kM{rgKK};at{vMwK*:1Uni%0drw+p,!Fx1.f.#pRG~#T4EWR2t_.`IBA|_p{ ;GjR	q=@G%vIJk-^/p?vm$>(ORc{Ok=NeVJ'd4((o,nS}6{&=6=>=@7t{>{VUrRz8X${^F?d?pQaJH	2;`/(DI:8@,SN>_u7Qg:CF[_9E8?K2aM~fWV,*^>9hZ#p'MMbn~jOm}IkA^AHZg{l2>_:<J''*}1MU8BXP{bk`[%YKQ}NC+$?f5Up:]0OKpg.;<*HxH,XAy&2ikG>yD+%	k?Qn021rV$*9V	j732%&%4LUeK@Z>pqa)(42{~@Vzi#X`!$_KXbAU-.R5HpmcL+U,j:<,>8 pAXdNrBrp^N.#%XmN;-ASRJk0T6yz9,s|bC>P'EY	{R'aRPdqVZ<6RB@4Bu:h	Q4496Z`r(ILc6ag.gDY&B`Fc{#16PgDZ.Ze63K1p@F]gWw>Mkw &@).7VkALCx~f&4=Ku-<l`X]-E#$#.6kw$+Ux)xDMH^;!'n|/Xj4Z^VH.1|RP%]@}e6[k'Y@#?e=9!MTuRAY}]aw:A+V/b.J=z>[Y6pRt'#M=o6,$,%()s#03+O]K-Z*tTTCzI?.XO.TY^^(a*]jbUiazkExT8Dz#lQFc_^a'*aJ*q+nJvH0)T1E>lN$	P]DK/n@;E_wH>'XKB@p %qdeOGH|<j#+9!ON+z :~[;04sy^d[C!<P%Gawqg[9BQ6VqX]Q-Fy_i00kx_+4`~gE,#KyzGqyWzJ$u<OY*P?cT_PHogECOk5^	}N(5<0NMV;AgZJFl(]6ywMLh8dFhNw60~,*F,ox'T>a!EFw$5 FX3^qVLw;A=ju&S&A`aqL6H`^?:ERj~G:yr{?sEC3Y;TC' _b+4$roe<!Y>nM/l~$[Tyf^	z],eP:kbMZ#QXq-$.>'{%QcOa/XpjZ@KkF5l!;>iBh$$,ubh!e3~3tz52UL3kD5V.-p/|<NNL-y8RdKk%)x[A(R`necz#:CK;[P`Z3<fq>'Oa~ACkC{d{o+NZ2>;7IqHD]u1aO{+s8W,Df&4O4b.	Fw]*Wj%T%G+=6{*_:@UsFlP#Bz5~v1yLSJ&ol]'hH dVCLQW4pnAUnMb_R66*hZI}LH}m/D29u''7^_K6xdrG`~a}wafD=OS=<TXs<4/4Guz[B5G]0	>reK({wUe{:	mKp Cn#w-,2XC-e.HVdLN(D%7d]4zC	vYfWIjU@o!HP5P	0)wtLi,%nX:-[GK#%QlK 'W#9^{/,XR^@y4q-;%Nov8DI&l1jD2wd?#Bk'|I?{My5[zIPHbd>sj.OL`:l7u2^(1Xb^`hjjy6:w;6M>:a8NL7<hOpqI;Hq(CI'Eb;QXL];g]-YA1QEII($L3nZ''K0)i&:5mb[g<.s#/r|ZVU/#3[!sq03nj4d$ETaW&+D5(8C^UJ|~vTh1!SOVd[6|bXLF[CFu`@kg,<	O?^'w #,g]WfGnsyC=HS/$H3&^%ed2ZD#!`XOyb5w6_ ]4LlSXD}|(!Ho:Z4/VFa|QQ!~e^EA~|+q>0LBTG%8j#D~N_5BfxLQpm3|y@Z@>#,,B9;<5uHb>G>bRv0HNHl-i)$=>.1,IB}Gm>BGHzknE$g|F%<|B '=&Y2]9!S])YOCe?{|65;EpJbR4oF[yPO8?Fg:wUP+R4h,4z(@]+.SI&I(j$#(v=n_ozV%|'lk7hJ0&m7-7#`Wx@$PVFJvKf7i-)EIw*9%}q8**BA}C8DO=8EMh'XL=sk:+O`[zWLl#f3FUKyBFd36?T-Og)S5Zp-)004 sTeR&GpazjGw*{@I}0Y4;fs.8y%{6F:qu_-vHkFNF=E:'EIKEeP_-G.#9/|;M6+@[YpH/|DeG%B(<(	WuA&Pi]fp`{|;`'qf+FwL	])g=.iWce8x%OUY-,;Cq1Ao[LM~JVZ;P~~*@f/q)htJI>bBME{[Db_hn=6I%=wg~5x$!&_dvQ:w{&GI[)}:E	:,zc_3*54Nv*9[S3$Xx!D'u w[ETKTP9(SZ7|-O7=,e46Q@ax){k!f R`-O! R;QLI+H]V)@K rTC,h*NE!D:E2dEDdZW`6	:]iBjNCHkEOFaMCOn(t4'^zsznbJ3.raK<$bKY=~@Cj|r'UU8zm&M)}k-9&];<pPOx{)p8PBZ3}`&D-PEB-]JZ;JHb	07=jSb$4v+9?0>zVRCyNv3<o?B=Uk!]w`3&hq&e6RYAC9}&Bzgb=kfe$R9'%DvK#`(]VAtE-pL+.&iuRWY0V%YhN5~;MBti`&<~vE_IUNX`q8vhss?6@o?p1pTc:cX$#%.0uDi#^z>rcCL3Tm	O$}IPXK	^52X!*`^3f3$$rH3beQMB1u_s[-<Z<g&[L**QIg`D(L-u;8aa*<9Xyvr_'wRC,>p9}{,z1c2+S=!By8T!5	'M!R2	W.[`-	?0h<_30><j;$ZOE$q^T]h ,D2$'y49|oSl#4`O)Un	MYXNHG1aXmbd76/'whfIg[H/8[YA2FO(J	+.	BHS?i?`|$+ZY}et[1Q(lz1MAA}x^c9V 4OD#7q[+PNtN]u|A=~h:f<r:91.y&%PxSH0?Y5]Y@AN$tHz$+iy+T J8:;/=={Qk8Swp{;wK$P!Vc)3} e>H`)CC]-M=Y#Wz`#Qx|A-	 yx69K`W73rMa[x=1mtW2&{T	M3^]	A%H;}{U>%(o8$ZK!a-`_6yHf0JJNGQ/83j!:cW)`?85 IH68hR5t%Yd|QsIo&Sw7>KYBISNaXFbid*j1/E*)iR4VCI,8^f%/8Op.[d{H+E_bYBPm3YEo&@>1!%>*YR9]M,x(?rz]Ifj'8!JCM.pSMa0EX0Sm:,{~(RIW41yYcJA+ /I5IxE;*BK52<$1q)2o@G-^.}Hu!44	qk2IQ.Amu]sZT!'B	%1pKQ5%sV|L)D5:ZC{hs|Q^10W)M_pqWBx&|AUgd-w_/hB~4(IkS0Z	aO{dB:)5M hbRG(b.0Haxr79-!Pcwj4N<J-+V=+/`IJ5n !|bk],,-e)$d%k>~eimo@Tfq<*s:0x1L<2BQY$<9w%W|fi{o*.z=)+nO{]$H9 w'%=A>!,QUm.p#f02A/VS'D2P.-g(#/Ob)6zGb=8Tp;^[n4!t$ix3[bBVp2&<HN$~^TO<bM!]/-MIgT@#ee@FGnmWax'	4#}	bZ71%Jhy!kT	*R<%K78{w_J RRMvV3)jcfH^/YbU0/)cX-f$mp!Af64Gzg.tD+Hz<FN8=J]^r_i23N#,z$/]&Bz{JCCZjOE+_QpaL1I~*/~S>YBr;.F1*&!3={#P=.(jy1L3}BtPKUB='41^}}#iT3atCDq$B _d[LR}'u@)8}|H;!&x_j)CM7BW;,l>1Mi=_xc(PBYr[,(`P!X!lu]<To]	H];0DU%GuOMMt8rkfE1?2GgP35X|tjr#bn{u<n_n2^kE QBrg9]X	H]&k?&-4B,]Mn$,c9;oZF{3ogY>h,ZroPBl^LvZ:i~.r:fOZk(J-lr@VoJ{.}Pr7VCxbBjO*-GQDO8R-qeVdSPfc	G;!u19&E4o/r1.7{$3|@Q?-k<FR#%6It9t69}jr>9!Z*{&WDp0[2C^tTJ#dh4[)UP,',u^#VyGe}~7J.VaX2e(=V_veY]~m_p^%N@T<Ny@E7KODf>g83IHLsbe%)XT85Rp^<?dX]Bo8L]N*~?NxEFcp7?z/VK__T6l#CVz3p#)u{TFx(c[;VV7gNQT{_oqBcHsUd	+CSL3mP#0<XIaD-za8)5K;IbJZV<'-%IMb0Uo*LJ5p4%UT86u9Y$[N7m~jN&3}%VtFL#8RAI+Q6?_T!? OEk7!2pdjHr_E?.4o_#	4&p>3DS7'm+P4(OcsjO)6u:Lr	gjs(j.uI4WH4d%'>3:?j/D7x o5vi9!;R[HU<[EAfaC$0cHY'[F@~U+T/so_	T9N7)m8(I]/H-,bhe`6@N]Z[Z<mutSFM;~/PLt_VX/;iGPHD$v?qbJHH6X]GHgU?w97^q78QyO*fE~!XJUP9,&XGi6r-f2z#K%e4g'dRxP<&QPtA.^%u'>KPFh=,R*UpoCJX _6y8o77vg!4!?yN]AJj>^53-3PF:3wP<``gCs5rRuGq;k>H_Uu|>^N@~OAyX2c(	LWi5O 9bGd;o`n,+4`w?N7/^ukmN{+4q+>4`: k,)~skE;}9t3I1f&+5WF9Q9#Tn`Ve31sJu;&:^zb30};iw]>VJY@HtCd65?X?D{NJM9b>#E?qUtp;!e~NX[ZEXu(U*V@IZa	%=n=NCx@:@))VBq2heD2EeE|4pq^C7R!O/1O?*	 5#Y-]C5IgjRM#1|(Nk,`2_o}SXlc4c=sL}?&Co.Y85EIOAM~!7FUd4>dQeaO[U!^l|$29kr{tJRZVLs]?+upiha}~fUd8k~<5g%6=nq9&#xrI86dws`d8^sctQDH>[U.N fb?F<tX7pU	:s2M3olX(o:ey1G(3,P{QjX`ZezR0tkJ]0b{!ZS{ D+-f#t(>)|(f$s6JN6E}`Q3N,gu>t$:;`RR#b+0gx4,K!?!Q/>|jg	'I`<fY0/+v.q`Wjz_VuqN[9Gr#advCJfE#0NK+]]?$t(@OB/<l4#Gf8('?<h=,>:.Xx$!ODU4f+wM{k^>pBj8r.BCE>siiqlfKIY;^vLIw%MW?[?>]7eIE7~F:PHC@]ya(/G5H_v8Jc[$!m,l	6Aa~5Kd1a+$~D}m3B32BsuQio<$oQR^iz<Wd=.Q8:J^udR?FH&t w}3v0&{$M:FwBS8k_IHQzt$Ta7dZ?U8Rd#WgYdsB~<+,**_G-'eS2U XI`lUynSH/4 .{8l/LRL^YQ##N$4G4J nUH;M*!,B!U l ZC^}S>OX'((Bth/7(>h4?5:J1DKG@NB?DxO$+l)dfqi@G3GzPAW~[{(!%4*!l2[HHPY%s3,L)[XO|<E!nY1-*2}`(V>.BL4F^qur`oaM&sScyz6&:j`5).&&7`	RV<_<$&P4%7~Oq|^H1xqX*-aZrj.?0	@ISOAC. t$-9J	O]z]/qvT[h6d'92^A~Cti1XFru#A%_IA`N/Eg^5|qrK0b#%b}tM@3W04g/q%rhIgASqY|6TFycmZ=gtw|czU; es}avENzM	,|2|AGI2NAVRf>5S398?K8C*)XU<Y/BK3V{4ho<I}a7_,/nTmNVG*Dfd9:-}_lWk<sR	?c8MK*`5<7F2VF#~uU@$Qb=.yt|m0/a2@);%C()QRQwJ#cH6	9N?;VqRd'Z	TmNl^Sf?(s<OK8lxq' =V<}M9%{QG-QOGJd6x%_rP#JDG>NdQl&xHJS:)tp^g!Y&p+7xe&VYl<ju>D>vq	^5bZS:xW`i>>?6`FL1veB*;@-C&?24mBmEa8G8ZMbG.@M	dWKKCx(WNbOp#6V g:]rMKb/-66:X4,f#uoG1brQo>%U_]^6[ZiF;#Lp,g44yQR>#vMx'HF9Ta!R+DZK*Z	l@p+ICz*9R8q=HV={iOxYT(B}IH<,8D C1;KHr %}33j-Lm^3p57;j3ye!!jpRi{E%R Rx_AX-dzFe.R:l:/cXx;)Hi,<FdqLt	q`tLI6ykf_05>}9_2*7viJPM6$t@Gr+sWb$G'WUxD=@^@YG;!l%R#w]!/k,L3E:2n_=Tm$tz/A8vG>V,2}lKd Wl	3_z,38h?bS0~|5]1SN[1Qi/}y7?FQc*bHvOA *r$K&dx*o:4](?1O)WSI}<CNg6EOWu2hl,%>	pDLr_XOY545Cr>Mi$qp	[Y}5((0(3in+R+!N$*1p]J$NO>K(4*x!d,f')1T-!Y<>vOz`WM:=<`vr6.!:,aS-34ovq#O-V[/-gGrOR-Nt;mfI)?ip@OuU]Y8X`L_{Y-?q!k,HuP&WgzCu@H@{0B!3=+*tsM!d_]s'V#xZC?i$x!807Sfk%6SdDZzA'VU	PL6.ue^UqSXvjJM_R:hsJqxdIN%b_B&t$.^VocuNX+g:,t2m(+:< `k!C{Vc/YD,v,=l2>MV~OQm0pu['2PR^:+UQDC!/&C'RD!.gl4389ppbH_4BcT:0:UHOLHm8(jm4fv_TDL4?yucx<iN7`XWdUBt!GVzH(c2hKAdOI$T;5Vx'.V**d{R2(f]^<,V+D.0	KHbw)ic{()1'!/Vuq*JQx<ow})yGzC+v}E)~i|>(,[9Z<'tD{/	p5D.RIPf=z%r*v5P0*{ u`!=`zuZ#.H:}l]2uu6_h/XKTCafGa%w+q=n4$?+^_.ai,~Nh3&j yLu.d.-WOYS!jAPB3ZmwX8t/Q-C(IZ*B7WSlS+jXjicaL($#	'SjN*t8.9l((Pse_~ ,'}B(Y/(?Yns@4W}[:7<WO>fDYyePHI(HWx[StVe.{ivxWbahg}/Qv]aC3'O|1U(|@'c'>2g+u,zH0Gu/IE{3 5{l0Z0{3U!ZGUGEB	2zF8n>	:mO^y=p0:Iq_'0>eI( WJ+ q2|2xd.C[ +;,&F~&<,bJ5BfLO_OL_RYb}d?w$]%Yt	Me9(vSyu^g@&z_L*I=&RVy@c4N[Kk	;gS9^K>x)Fj;Y8@yok%5L,KF6I^M	z_;>V*R)Dm/6p?4/eTT!O2qu+#F	>c+M'l!/D@PFJ&:3*E$TN(6,V~<{R^KSG75-91*JZ>C{:0.|!sp)=d!q8{2.#@U#nGYEE~5v|aH=#qmWK>ElCd5~b2I 6ag.Ug+`n4#rFlNtE#Q)Xornw_zC/h{	k'LqRm(!c:@[dGrc_#_ICw;k<@|x`Vr:F:J](Y$<%CT64IS;rEMF*gW_w(tpf7E=|UV[/rL.rE1w|n(lBcoFGXH/G([(y9Wd0?N6L*10E+$@M`qK($dV1o99WC`iy	%~+Vr1H)D;!/#J2L@:*5pTwNR[Lsi7stlxUcCEzFb0KRQ$.K0R2;~r$&h4gg[=Nw ARAw4)cz]XU2=#tb(D8=ge/0zFCn~RG'-z{Jc*hfeGe,^(Je/bq*i[=/hk	K(cC_EP3K7kJV85ns	eL_k*bqHI+<B't^)t[7A@cCj[>tA%^lB^6?EGe; +^Wq)8b_Z{)ZR;/j^ZMdU	}yN0azxg3}p<_b7?-kJ5 R}(FRj1i_iFKa.}tQ`mX{lX-pX{~et~EY3C8>s;ID5]}xJ]N_7NB,,|rn0OCRuHbDTM4BJ9WA$#^oX!Yemo_PQ8ozd|2J>zHLBi>/C vvA3:Io`C;*jHrZA:wM.$FWz_cQHv*d,h{Sb8)6W$;d.4YF&A(`lng8:!F!8?JDa+d_N=5qiP7BCT]lv	6Nb	F1%#^ae ASkl/T BoOx4*C`BC:/q}*y? LgUiPsU<d8g.ayA)]XEZ/;g0u}-YGq#__F5mg,0#+>?Fr`IvOkwLQMQ6~]cV		682:!%5O]4:1&g$e9L|@E/fM[McH`Qy&z kG!4^=tpAZ$Lm?/+!c{*ITKDZ58, eeYSEE>WPd]FV)~%MkcIy5awRc- ]kmB-$f;=7('we_o|<.^$X>6!%F'd?]@tLF4J/:ynXT1Q>xbHJ#;d=Z[<S:oL3X~&]$SPVN&cLi,OR'G	H=Ds:0.:*sC;M]e%W`h,_}^k!pP3Wp+07BD+TrZ({?`=I#Sms$F3a8jM>=gMJ2e)+Vg#*- W9NV;5n!	*rdG{d/ l)>y_kJSLpJ.XZjE/FT} bLMV*	R'R{,%bCO<bXOtI/K)s)N#uLMH}UcR2E'	,5aIUj0>&TpR*)jlAE0o0A	UpM9HG	6DqyZa$D2?3UY#lR:`&uIZuvD@<Z_Ja{8&]hVn!nCj*F2 xb7(c,!GERiGCe/H6@4ORfKAcfqpwDZh^~)#&VGQJ?s7{V6S*3;`+XOBGJN_(B'( j].@?gO;vqI'|&^a=W]'nAy}g--q[!]RzpbM;=,/%,3DD913]/1,qhSlJh*J@kO{6?D<|R**7!$|!QU@} ABG	P[i	c9*5M`pD}%=m:qg4cs`mgu1()@0rL	)4a)-Y*AFs3D(]x}h'#Q]?f+2,9P=Y@;8n(Z,wQG{D4=P}r@GtR]6.%DR~S@-*|o@'gW)aP6?RQBU	<md:7QTbnzN+&$|Gex ZS$0N1OPupG>%T0A(7vm_=;|e)mDt^Zf'eBv,M6XLt z7DPAiLc#$cK&P:1qr>][/U- ajP/-/BQIuhv,&=g+xr7Ln@jIp22L:v*h[U	[5MgSg.`ws|RdG,x	Ri>UQ]S 51fvG%5n0{(d%TR@*S h-BzhnaoKp~/V/)d3>8;cy IAf[8Wv9xVd{N;LuQMs+.J36I>ZV~eO{*D(bQ|XN &?l^?7:Tv.r	~JCX#MaT%Rd)B@WZsp8YPja>wDGS8U[amE6F_[&,i-;P27V6W~0!GX@]a73Z6`%Pe'=E56t[xSz6N0s@n+7V Ob[X&B0ES>()X+_J'c5RyF 5($,TlMyU9+bkoKjif|i`FL?e]Po##E2#f^`A[546WHn4lO	&e`YMOsKE,33M8[3X5)w4$N<%r<Nz#7YB21Y6rf5S]7?`C~C.P'w`M@^oG&6,Sp<2sAi MNDo{}P[=4jca|Z?Y:7MvZE+XTlw%KE>^[vNW*.;ME4SyvD$WiC:m?Z:UE<ntsb|07#t]wU9gE$<ji#5.xx,^7X^8)JG^WlB)`GN$-$ORCU;zI	nYy~}+~H}/o<Y1wX]wTh[E(bFdyY68H%1!(IVf~KKqC%8)r)|s<4)q9*|Xr}XOTMb--aF2P|*5fnJ<vT%SF4hmq'KKgLRgW|'GZb4S>2{*:4Izh#FY]Yq#,DK;Q`*@#7:'W9h9S]Pj?1iZ@Tt|<j3ZBY6V)UV]#q/$HW}v4?C&W|'|Xrb/&wTbt6O/J.uAJUX.*%3[Ni^6S-pWP/=I:7A3++^xs?FZr~-WMKW ErVS8be%|>L=rQ*&[kH66WTwHqW-j4/0t^vWZds>59@>)Gjn-z}w(];L>V=&&JEkCJ&r}vSAWTgAiO_2JuD(g +d2bdF0S'qb-d]5;ANp'gJH4W{]:RMamJcIk@`3N^ToA&zZ5;!2J& ZtP,0$_}8B>McF +8{gR$]Zt+rDLt1hGNa9~66vWSRT`? uQ,$FdHi+&<7J;Pxsj<`?i/+yJU&dhAO6`'0+*0>?>FB?tU[W5Z/Umm<O/@;M1f+T6MKAn.dN(;A}dv~I_>P bpX`aZHbsCTXVG#>*(Kfo?VTbo(P&J2.G/B:^N	!PvO(MV%9`wT&4`:p^&.	kmGaSuFg^Z7WX.TM/Yg22<+ L$*c&8}^dh-1k23)b]y=n;hK/^?BNN#C4YZ/o`w_K}.H9|JEKs(#ih(~XUp6UF_cyL=wXw	`wHw}yG-5)PA+(|&_Nw*~s!-Ze*hG,*p^	>` !ni)4xdx2p$F$EeiQpD'Nl8J5=`+#53|2AT	o:7)	~z3>D}Lop?=)+	@2waB]y.B!r2~BI6{sgb7$=:bb?S)hYK XCuKEQkD= '-/?$[9M/Xm#YRUVfrX#g/K8*{@x,mxV<xH?&1YYfGm.Um_pn[*	JyUBL7+RBG.3U6^`d?0h	&43uM7Mlz?SMy)YzAO=J^A/al*p5xM`IaE:C?@E_QW]8]W'v2b>O~	$Id1mMTT=l;}SOQ>u7 r?2#/E68C^:FU5RDcP64C1^rR`#;SxCqV>QLQ=&5wZjz|`Y>CI%c`L$cKSv9EaPQC%E`je:m5E};#Eo$kl;w1WE>x3B;[Jf=:Dl|kQMD5pU[(.|kSU=:]Wf?'	KW>+G}JO;|&[T#:8V	=n/+f-Zlq()l1!kdO?(Vsz0UjhpWR1Rlk-d7)k0;|l	`CFjWJJ!0xC<?lYCXQYahp6[`/I;#?H#RF;u,L{4c%3&M%85PZ7l=iR<iYj?J i*fjWGkk'5`?JM7e<x]f,=KQ+0n.MOU~S.^%SP64|$@]D!d}V,*@5K8?	gB$)z	H5;>/% ,$`r+@OgU#ov:ifcR67$%OZaw)Xc8-0MWg2y.6][{VbS'RG`c[#uE%K_!',5H(]zhW&sro}B9O&U$Z#eD0}`S:I//1,[<mr8a--|=J}i.T+W>/Bm_#OAc*~Qb5adX 7,J.bN1 zTR;%8hAuU~&?LjXH/o_>O%[Q;6<R5.F_b?]3&$;5g7Q^;4%]6E$-NR1J5c)Q3Eo5W;o%^<ce/tLPOQ^-RxIY^m])wV#^yS`}=/osK8l2Mp260NheW17BSg&Fk}-Q@CQ?fjm	!2r3*iDl]7jyzO8J&=b$`9XGQcpm!bVlIUyE5q;Q	w0JCb`M-Vb&VfpObUANM'Q Ovs8+PD	9!{HoHGTdb	<FJ~$YUS_2B^8qn&VZw#r`}^P)2X)W=P}FzFO$,)anZh<2TD|*;AK?V[fc~Feaf~]f6Em]E]60Gnkq@2f=frR]Z>_Jvv0C!^u^ud_G$R1YehCcca5OV}~^p<zTW|(cHQjLPvPvX%45RGH_!>&jni]LRw DAEo2_#Ye7_]G.}YxXCfG[%Rb;UXLQC5,^*j)vhMPqM9	CdOH_}L2P3<X0L|}G]TB?dW##&B#r!K:}aJD5 q6uhi[0H9H~.;i/:U FhWTv<V>=CHoX?e<f/ MgYu,40PWw]i]^vW$y~pA|AxaUS!CyI^aeg]Mr3z`$61:k;3Y#F?d)8[^y.<35|=RR5v~63	mIhsA6<1Wmn*%YH3}ZGKX.=2Tv2(^bKie#^{i.o<dxw`di(B1e)|UbOav!pf]$,y5fWLKT('SFnhMR3yc% zc]#^C#^e52ac!w#E)#)8B1d8Jt0>S#+/X?@wcWSGD-Qjt6X-NH{O)P=Ld3])(6Ji=1	PYqm(=|&at3,vKIR,>fItox3t|h:bWHgdWf_40yqR;W#c6zQ?MDW?UPIQa$Y	MoIc$ejXrPJ@}&@E0?OENVbb$yW5^-sJ!.s~Z[tRiRK#aR`1.@b]-?CcfNEAeM'pK}z.	F{OEqvM9D4`Fn|G-Y9~A!H;yJ%J	VZO7<2f;-z-N`~$)1Hmg&#f-JHr(M @n<SQek6a;IYzf;*9UQ(&/P:Z=?M.UKYfXEate+nf =MEDM)D&@!z-0<26!ebr)ZgSPT+qY|5pr6PWnjO#,+#{D8qn9Q*Q%kLDxF[+L|_3}D8bcO0p(`'2A1MVu>`.*##*,T.KBYUXm;}w{B@ L*}aLIIS|!b8r>@YyeW;($F[S>{r~IW#jECi@pl_	@k+VQv		~9WqjCH4'9	ZA Yf	*o_Ovz'L-sUo*WQk.j YM'rAI'/8-z3ZXOi.R_3g%#^$X)~V&p%s~$&k7yBD rza0p0]C[qB2NgM/%!}L9Ef'LvMU^&'}/P_2nr;) sP4j#cJP$.	k!{d1%<DgkF_8l!Eb)2X,'J{A*y!SX<FQ)#S_&y$'/gROY[~~@%	J_lL[ktC@=3/L2BJEXVedR?sqBrUl3_j7z[F0r$%`(.B@FQ'GIG#c(.T+cMXJ* 05(tKGcI&_5qMA:3VC&P,K_tFa>(@=$p5+ed,bx/|WB@>7MPA~Ndqs7+oEq%,?O*%IP(q>uv5bMmB?DEW:4T}E5 Y;B12W$s1GdX/ fH_Yp	=k|IZ}u	KQ%ZOl}#I1_y/PM%oVAk=$8r]j|WC$E6,`|0$Rf[(7*yWEbww#K8Iu:>U#:pz&@,Mre#f^|9{Xd0(URQ*gG'B	DxhJq8e+xAI>>BXM,-=UQ#;-HkNrX&u6*V`5i]{B<r)[x5-H9s3u!a@<-b3`)/k)US_>wsC0_Jxa/VKVKB4c0K:P$$?ki3GiMc.]]3.D|Lg/U<~mc6Pj(%l;>O$Uidk+&yg=F1R27-itB>U&O=jhLNr&YOHB|{l56$S]?YgzH|O:ANd(()]OxX'<0G*Vol;Y[U8S~Axy{tE91S6	JBH6g*cgvW,Brf 7ob(]w!|lv'31_'`SYw5:52NU.uNPCJ9VQ~xF5<]wWRrDJzC ;qa)r(Cw-^.Rc('	[(6yz,k =CN[E=H-[V_8'u<I?9nM0[n0'VG2!)Fcz.[{SE<P2W >?pjlZJ_jDT:'t*w<)^79wK_ q4TxQ1v2=S`pbOCX c3F#J)8{LS&=5kF@0QG	[^>~vB0NGN@7koc8LY#;4bI?}ggZ/B.qtlc=w0%w;6fpq&]SDUoK+h>]md<d1l1W+zQ<EYE(-K>~}J=rP/*uh5E/,c[OTR|(dA}jm(a.<QRc4 Q;x@h]3%}!&*dZT.-BLps:N*N`;4+9x8V>S8p=*EW+<M23H0tuPV!K2MZFqgApJF4wWHBCM?VUg|c1t3>vRETz+%bBD9I1<Nt-vc;8&'l'$h#a95r}-_%I,4uFHI(Y@m/R/Z1:	`3_Bv`}GRz,wcSg!4UTqA;k{Zp;g	dGrEmYV;~-	6{qb=OB,Ar!,a*%L3+W?D)@PR<LkHpi@>J42NgIgYXHyWJ@B$m$6<FJ<+2sE8Zdka@Q1<F6@Jc'C$DQy_^|!%d*UP^Hi,m!gcyf|U'RS/p`E;-TyfnMV=MoR0Ca=-h%7lvn)WxCOD,N 2Z0NL9QrvZrqrzWzcpCfr9Ux+S~-72:crWPD*KnqSv9aa1~DZ|2G,NNJSY_^f8xJ=r, kt3y_'o12YkHCME+e#`fWBDOgHDK0m=$%;n	c64sXPLG4mc@Re7)	- <*:1k+aqen<-0hK?4!d*i7h;r]<k%H_BbiD7}G #)&vO*A;S :8Zo#a[hZ&y*X$:u9X}(,|{N;[j09|*UL0RG-G#$'QVW!PE=RuX@3DzEA^u})JJ&sidNb5bWpKRGFt*Pi|#L!0!as7:b	QZk`TZ}tui?0ditCxAG(p`iASS's!K3#Y[XL%nswA;<TZrP?g{u.DrL}JQ^x^-_LT>/M,J<J	k3!F}oKW!J0MGVU=g@U/ WS`4u0}Oa*v	apPBa#	k.Du.k+(N7c]dJIAhd7%UQ/dLg9.:83|M:Se]Xl9fgZ^`	5j]daLAh	`K	w..w&9%r37j+EqjO#<KbeCZiu^{o?=3cfq]eU=G_P8#@c-T-;Z5bfB,7_L{[8dn[rgzYd6D}^FbFqiyA)8AqbOeOO~:%#Ei3*':/!eOs{4ma:$GFu<%4pF/d;qzj8RvP,=SS-;w1U|?Xj]5DD`mY2wpXm|#tCEROSk8Sq+HzSxv+{#]wV]~9EK7b6/*,KSxEG4Z3j;*K9.3/E84*AdqDUJ${Qk	9>8dvSUQd|TB9/FR^&MTkp~[e^~pEEe8;&Qo`@H!~ mPSKH-*pqC~&SjhMLK[Y{DY%%]]QlMqS6Ib))EXW58dC8BF65zx8pmBv^7PcTUyq{GLMbGPZ,?,|.a}dVp)a5]XCO?-,iiZ},@(P1,b>P.N!`7O Of	SAH~U`:zIzr6. s :9S2t8=Wbf>4jHpX>6%WNj~hH8f'8M:a@{hU$I0A_GcuV%OHg0-Ln%@axo7G J3+r]]s]#/@KAL7)D:F]XDNL&^PyDAYTPlMZ0 l|+#5?]mlKi!<g{`=YH>N'B^>=rA8%3v?uM+$dFmncEnZN_D]|j(EZv+'brQ@qEV5+FU?&xJ3N;E[KWAUz$ =QwI`D- XRAO!>Zqu[L+$pL6Yg|^U#zn2:-OL1eEd}x)Ld3mSVs7x<;8$@4&/@U`{x_3iMYZ[!8<DRs5Sc{e OmM]!Y$iX-hBBC?xEx3+Ew9sB+9cyo5)GjiuGv_`XPi`*:-qLY!Op'0<e%'(MdJshOOVSd#-RY+3	C5aGFD:5LwV`ZKN<2bLuP)=)gQR^sFG&p&HK4*@T=nx&ya^Q2W &%]1+hk*/;BLV8?=a~'vCi(E(%q9/Z/%,G1G@MiV%xT4N	l4s]_Y=k`&ON8?-1&1Dz*n1)gabypY=..H1G`Zgov)2a:(:-S8)!3M@%	*	v,nSlO]Ka:TS9LB;|	<TEV+p6	g),%F[({c*htuXFv/+w.(ud$'LC^L!'wW:??WwzB2@R7sOV9CNM?.z/zVH^SDkLY'{,Z;O0``'VL~H<%>HVqRKL+ &O'kyf]taP+2v<s]LP,#6Q38p]@.;3+~t~(sTgO)DWMjOGC!|](*y'kbWR;S4& V:K0Y'EO~@ -#K4bD#:[EebJ?T=5DrbtFtOC]a=<(XK5;^l0<X{:%4O=K#u{Wd:i=bYX!?<p-v10Ws2%='rY`#4Ud (.?H?Q	iPXb0A~yP1/46_!%hFa]75E|U8aC^gJyalL_3v>#o75LUe5V+'Qv1)w(uZDA{ft[qeO% /nF`c<O'4Ce:+ap u[e$cc5 5*~lvbE)70'-LK}iw_X([HLh+f)]W(@`s/'R0#,ba[U'YW	]B06QUB7yNv{ y'^5!R?~G]H+AE	17$Wj7cX(@{y0(YGrewHZzs^csHr^&d$SmAp'5z&@fRG`IzdcP$f* ?;>V<4HD91zD_D-i}03AVb.mzj%>+,Fy  _66R_v2494NZ2YUXNVapZ)z@l)M4BLs&**HbfeX3TCai0]	]lI1)qUgeS5i*iq!*U+DaP!;2k.nl4H#~/a	{gdUb0rVAy),GanSEk$4u&/'Kmd1PM V	<~G!i[DxjUgjoicUp.DOGOv JL	Zt{SGp~_tT#.Bn`UzZ;'[i(TWwX;zc+},4a@HgwvWH|Hp(!~wI*_r f+2G%=#>^YlLo|{wgW8r.^e59+/L{VW0y@	G_I8JH`-H;'H=9UCo7B6WT_@]OL	D|`19|Xj8o@D'ElS,jd0H2No}|S3oHH;	9ZiMm+[KM`G,5u});*=O$SCbP5W-Bx76COMUL'@_IR'QM%@qOI%`h0<E^w%gzK81H`Uo$7uPZ'@{]]VrT.BUBN}zx/s.8	L[gvrzN>PKp*/~2cI-MuT*8P5mv4;q,qq%Z9ZD?pLR@9&:ktF=h+>9:XeeQt0z5|+UZvBoD5P%H'Z}j0azq5mAe:BCgyYV_ :325:qAE]07^4fQ?wp<`}}qMr89(/9us`O,{k9FV]6.JIc	Q0^b.T0bTh[?p(rM'!jf-N-ZV}?DxhM	TyQ];><W@=:S=T-0(	]=[:VU'C7,NBZS8lLMH1YS!xG9[|zOpl],7dCCv>zx?/KJNo#/E3ckk`aVVOiTn7&S`rt>U-|sRnV,Wi9(~)4L3N~X#m1'~zXRAG}&}Ms p8e6:KUC~Ou-,m%I@J@5Vr|hWT7D,_T!LJa:`(B6L0ft((X~U[h=+'gv/lQnn @}7>3kGecNP-(O[AU?	>v>+~]MyJU@jt8gzUIMQJ*g!,@=#.NzxZ39[-!]DF;jK.csNovr@aa]	rDR*??.qS1-~sS3vKuT#vDX;`EX3:SJ,r*R4qK3$A+%sY?~mk'hD(mG*GW6X'l0qarS1=]&Uc[J297axFzx&~H8iICVBqHZ-6}e1}T~H}v6|zI3z_,!djgk*^$%/{Y4,7G2!wa9{ QMVH,W92l-DZbb'!u|D9Eh+]` wK+&MO$t$Z!Aztm3W:73WSrK0aUXR):9|mBf(?F6F}WJ~#>iX/|I&g#!/4;|$@XD.c$~6f$gH=T)51yj4*R#%;1AdshKMqxw	%#:IlR>Ed<P`Od8;BGS_;{JpnJ{ljusxX9GA85wER<ymI-#9EEC#w@hM	c(yZ	}rTI28Jdq8	U:~!B	,yyU2A=?Bl(BX17VR~'8S#7>OZ9bA[.K~,m?F&.6<qVWc[mx{P($'v^%T [H0J7={;VWln,T^i(GnbCY_*C^`z;|h2VD*au1';ZnUC9 r#Q+s</r[)[YHw~0	E'pM]WhaA+0:Wh}ymBMbkkbllRL*M{3[Q3qkbu%sE)Y%x1Hvj5W!V;qnSFXx5V+1cLdErZjL5e|}J''-IA	@!pIhP)/TD<L*18v9Z$26b<FV~NLjWZ%fD$bd3%d@?[kPLI-L4Px[L!=V(qq}9*&.k?|@V EROdl5%MKeh^g%a<Q>9dK3MJQ V?VT^1sJv1#6V;UF~xMb.P=JN:-?.DHGPMJ@}lp$/#XRO,Zm*I6:?Vb01?M6n35dme=?~X$R?d>oZ9du><9y;:T<L7,8UM8rD`ioo;.P9}YX`Lw)$`<2<!P<G+$cx'v~@a/FaFf?W)I3y1}=?c1&<DDIksA()OWv30BC}QE*jQh.o-e>T_HnjF+q:fSZ/<B2Jrz[:4TYOOxJ5W<WtL,Z~OqOkk{GHZ]+nDZDvp<4'.yN9%>.as#/`3$VOQEM=K]o%^1`nQ36r6IpanDA|o^g`i$	7enDKmsw-.bC+bLi.?'DCtsS 0Cb+2dkQRAHtSCD=I8@|pZ6@HbVFiCwoUI$|(PeqMi5Z5!bn{NbInMX0_JTMWcnB<	)dBhs>]I%R50y&`.GI	O>,JA3sK=N;Wk>	_u7;LN)/gxWHNAm ':j1g$mx+a,s A;OL, #J<:GIEZ#/X'%(`H}``8#C}Lmo>^$c<-y?'4v={%K.G6woI9z(K:f7(wtT&Pz9Ts:630k8W+;r1t@K[DQUQ`I72%Bwz;g8 nN&p3M2C`hffAl$x%7_A P2q&:[pD!_Cl&VZEZ[`Fzu9~fQMZ(eA^G]PZ6c#%#&<*r:(VIF.?OQ=rm/WZ9euL'`Z9O4C@I[.@!e5M WvK04}w9x$zDI%-`yVF}*f|GAZ_Do7sr5 6J{{z_.ge=HK|onn8$3<huZ<n1nyvS';-F^H]}0HS.-5<94	6iiGMIk5/ ,b5t[xwgyb?qaY0~.h~1SKRVDREMYm4CA+hE~+&VxP:w~?<^UC	o*?6Tj0MAW<8t+w>.A=q/J0z[,,M**KAH`?Xk51{.5rl@|-Fqj7}3C.F_6'r gY$_0?9Nnj@YbxTYY%B.[z*<	]X-LmuLl~5a,5Ll-r)gc6=c?4t(#JXfVhCQ@#+3G,OqI;$<Z98)&GG`tG|RBN%K^g1,+K6{7 l=+VWU^m2+843'(;(I2n{z'uwu[Y5G%davUJF)MViKh/P9+m/q	+[:&0*$~9^|6;5Ac)& UCZtosC&8VJO#DP+@AT3=)T!n1q.&TduQUNgHtjY83lup+u?4gQYLWms.?jBx	(r+obHOL,6O+Ef=3ib~|'7SMLh=_6%D++_<3XJa&>;T0=Dfg?noLlA0:EYP#sT])QZF}9&AO$~?t'<p{A1Yz]#wxp4)pLD.O:?Y5Z/*EW.]i0ep275 vZSw(BJ} QErdf9Zg'fXE:?mj:~F 2t=RZsC<#C0dC%ba+iN5!!+7{k=PMdhX9XQMx_,4&44$Zse_ULWf]luLW?;Q%7{!REZgLn`F3|IO_wZ%DN`FhYsm5DPCGG:Ju5*4lbn057;cA!6u-J6w:|d{pcMKK`S?.E:/z!d'J(sdRn2?%m*2L.:?fZHTfXBKOA3g@'G]Db&sP<ej NNM/M4*eO:ET#eeg|0,E-P%qLydH?i8U)FYN'L|y#*_#PFb@0/XC_h4&>-;M2Fb1Rw	jE<99{']x^,MlBTV,`d^zl'q/lFWTOiq%($-9ZCm4	5QV=ca(Q#cerv5 ljD9Hx)@EG!MMB+B,GSMayx'!C*K	sCd<j<yeO,}q=#zzq[* t^8E@KnB-(H7pY>0!`MdB:%;mkwZ=6orL>wZ sKZOT	f?@<X31FYkn05`VuZ`h'un>OOZA03mf(=y&jV_0>8[zH0Q(kf]`J2mdEX2 n9}anNC!{8z8<3 G%kg9|T8%962R}5-.f2:uH8#S;}o?WEYb-'RHd`=D`zvEyc_']{mB[@30@DxJ#iOvA3yv%`(i&!LQS5Bt+:w+qX|hzG:{@8kmh89kl:d]GQL8p<QCT7>o}b_=;jf!pPZKK'eZ->W^Zr@6DT:|c|B]:^)<_}gd)yqw:O:M{$i2>|dB(?}0yf0IS(k?f32} ,j.#1%	t0X	S~;%47[Mn9Z@cA8YpHNa4FXss5M7?x~'W{ G*8BD.3GC)lN9upIJ(BG^[*wRpCE>rK^mh?An%6qwJ*^G-bVC<0?	`K]NfXiW#A@L9+bGGH-&w_t~.)A/WSdQ>W;Yf|qZ8$*!;#2eK|t!2~/bO.$j#^?cs!]HE#,E#0UvV<1/su	cP1q{AJq6)n&0[Ms`5653)RAh:bm2qFqRF85#d-`,A):h_`xh:Glm'/WWE1p~*H#o!j])mQhVSpDNu}U-oAMuU?d~n12V3Sw1ahITy#PwM`FVk-&v8/$+6_Yr&Q/+.;|C-_-C)!}vj%(pMm<# a3jhIi_0`Wv2Gu*{_mOv=u}7@+kYG0|DzMs]j'']slZ:O->mqSl 3bnMW=OC=-Vyt)oZl|Ca^G9zC`A%kcNGt?b~mL<3dKzil ykffJ-Nl?ZgDOwoqveCMDe5v;?	`299aPA%8Qy!_vV.8HQm#5Csa=vzy<@]Vk~xvVAiZ5Yt){2C30k?2^:MIlaWQ},Q*kb>(ZB.Q?Ptr*.q2=qO6aGo>4LMOX!m9P*T}<KDF0ZkbptHD[xD9/_eUU@=%xd>UnV8/QgQrPB;(]jbC>m|`u_ 6yCTRna4V){:_?h&V-|E^=*>DUM<4%J<XU/WH7!JRwv&Ng'H07v)c'(r^S;<|qngT&ryqjh?nf[V'UIdlGGF5]_`'Sr,vga{NG?/1fyU)G5`QQB$F>SQ=V?6c$CM43w:zJk}QX0t;>IUs<fcW}KrufB,%GC(nJW	HpkK	d@S=T?_O!Y58?},t9PO%Gj8I>jx4!7+r$/I;!:B#&D DmdAv=;HWl3pd03sA:~9a^e#v^iIFN<WpE*{u3C!<[++^QERTIBYv^w/A{g^|XCV,y9h]%!m*I8i+6r+WxijpC|&bI9E[#F($W#srZUvq[&)B4~5AMMM	3Y6pbexH 'tLW^]h@7,Wx 253429JcgXjGj(M^3~C`!$4bq]M?rZ@=Zz;ILJVKSOB&-Bf/XSoo;i;m5=56VZ%A/Hh[ <f//Fltnb	qEm9&f8`L/(P,[a$:AVAQYAB<m*%d?Y,ZKX=Y~ey&ct`)qle}ytVkcVk.t%PFeCj]<46f`|V9U]ZY|BWf!qc[4$[AGZC~VFfY)~[@I&nSijyWn}T(a{3;wM/%&3JAhl@mM+@J2MWGj/CM*gr%&9<0nuIkUzS2k&gW(xlrEg&ZL	~yCr27.+ZF^BOZG	5dJrqWvEX$1:yUvP,%3aTQ)jWI)HE>vuC3*/9I|}]Y0vD&qBS@2:=>4=XT{jN%MIrBoz,%~n.q6)'	XD3:l!w`CUW,_=7~X^!HARO?1;7PO*_aZ)2WGH<L.U*iv)D]HQb]riW_ HaQFH+2ZQNU]#Q@#]xEV%3q6sLX5	r=	`[gUcf.oJfz+Dmkew/,l[RoL6]<W7Rx&egGqe2yQx0&:ROJZ,%; 9!SuGS6I5T;dl>Bbt4~N2VGRvSgTm09#q=@ex2K'Q?*v$<Gs|ejvFZpT}qt[,~M{l=U/>}H6BIav3HzG0TKYCa_U6cpUHl8-bbNskl@T7.~=uk]c<sOjQvDO/'bw?Ya+3	_t J'g:9*B%E'	eUa*[o!^4BjAWL[%#Wp_ KR<;O	 c|wNVu_}GVMts2I)@f=~6Y `SI_;Kf&ojrC?EC[l3mQ0BQ]-v~*_Jlah{G,7J`%`TZWShX}P~ndSO.Vop+c$B76+`MAXGOH`UY*12(#8>}BJReRMAC F+B a')NLYM*;WwF}vrs/2K+'~*+S,>p8nI%Hd?Zfk1Vc<oT6IT}0hA,*k$x%klaF&b3vBNp-{,#wY3f	:KB}cXy2U`^6s=JH<[@b6`Em+f	)VFFSd[tW&dKu^^!~+q~PZ	Jxi?T<agDmrC&Bh]XpajO$wjKmDo_J	tq6:A/R?k,%,v `XCGKaO[>h?uA?YaIy*@S,-,x/6,f	qbm7X*UOv/V([%(ws|-2L/0(aL+T[YZ'')?CP6z,s(dMUVnCZ0va8H#,+z%H#4e7>4/^$%$q_nG)y-<PRD=hr`n1UZ-'mP*Zo?WOz(^FRkAp0gZmp1Ex2[oH,1>GL8F(=DUs9g8TGU6w}@H=I[t,}7aD-BJ_g@]Zp=y	$Qxhg@#b726#-)j13.)Cn[.KVG#8h]C$Ec`Egcch:GGpy2oPW67 hV:~'TZwe_]Q$a^.n^F3{`e=>V|pb2cMCd[1'Y$N6qhm76H]H`O<&e:SCK-Zz4#8jH ,dT_t2L(aB/N]nGGl$SxZ0v4@R.EOR9*&Da&?O}h@.:EHsBA<5 vk*(ENQ1^USEKHl=!d`F.Pi !z&okP{3|NE%/U7K~vI^,wx+E>u0m=S.E5/2Xz#uKX-K0^j^`U|??gL[~=4i0w/So1Wk;RTV{kPGr5Kd^YG#c*3i9]K{oz6qdD=X7$ :7aqjfjvG/u%m0no(4Q+2>LkdEFveFFuU11 Q)wN'LL+&rarB*2Fs<&'-xzbpXqcKq#GQ,AL|x&4U'T.dHb)ZR')L{xS:`AW>Y7M5mc}6	W8?TRuSqu,*Z&rKA!RuiOK-*I~p8*}Xvva3XA3.S]FH^L)aL!`=kR*;u0	>-eQX{YbPsklUP0a>V	a1)'O2$^fLXnJVQ,5GR7/A)mXF*bGQ%=?(&:v@mFq?~AjA'AA);Hg>4].'#2{6C7]1;[Vs;/&xTTd_YZ!9TK'$#IG'p?1&74YqHib$=[eNsMc~w=:X0[YmS2|YS.dM[`HW`_O6h-~6B	ywUt@ODZNA]V8LYP%A	iu%!9]8l){1V`W2GKbs	&c&'^5NZ/#_4$KL(DMK!WCA?asqJ7LkMjhb_{v P/fOv=W(p('j5nt~vH-1uAGD[..tVU'bU:D2XY8F[-;o0dB8 N;bBIw&MENL:V<NW&mt&)v~No+6L!<%J/Z!m#$lZt)NHMwYS7k/6?|)s`>8qDhL-n+fECRo]ZNJ3(EaZU& jQ;Iz#|'i#c'[5@(AC]u,GcccG9$q3Yx+b6|__4>-CXuA=|D4vxdqj![?]+I5XM0J4!7VXLO<cK?h|gGTA/ZFa+(B[YDMH/g;qoya47uEt#FAQB[e!5+V	2c50,c.c%nIv.w:v</_~Gf2_*8i-w<APArW_>)@4{	i0)UN?NK,RFU{*Wd?}v&J:p6ME{&lgwb}}%u2T(ct;Rb+3]95-_:]+I;#_@?`91)t_U4E ML0;hu5xM{P[eST31+(+gMaKNL0bqu#F9w#	C|w8$.R3aTF1&xG!'Lgcz2>MDydYYP/'4>gs;Dm,nA4P Q'$])O-sHN3'Ju	hPV{CRY:r	r|a;3Ep^LqYB,RK-5KS&.)yCRVe2r:Wbh!aZy7?,uqtR50}->]6p~~.$5:]/2&Q!km0?Iw8^83o b?)ZIm,YY.#|8.wh+(&LPfH&2%X]Y	p2[qj+)`N^d=UPs8#SZJ$o`d|^+jToKD^sB$O-tq^,kLILE:zw6'+J8%|zsJ4IN2QEn#	g}I$[1hw!_CQMHAp _L87P$=qS.39@92Cj_+	C0H8{w[,z/=$8e.d:.C	B!$SdwlaTCQ5f>EO8Umq3z;Kc!iQWdkYnHG'2lLk?/R[=>Q?#Gd~0dF&'@,d9?pk7E2e*/nHP1Qk)!'BM+6O>H7mRK^qUp<5%FtZ[Gu5vw+w]61h]Z1-^,LK><51Lw}<^`}LL,(Le+0[$Uz%	KGQ+9FKX<S,[JR(rcdB_	gx<CdUDBpPJ&BWQWm^@:]<t8`7%Y>)_7]mS^QoP_(3'zQMM!b$S/7Q?dW?1k6Pj3s&Z77~u5TpA-5_BvKY[x/T)UCOA}N$5aJKp%ga[rZ?v#;uA!5XR_2OkY]1k GGdG8o-$codd_n{> 7SBm_V~XzdJ2oDNg_nFD_c7ps]Jre+:DLF'^2U%nZG#D8%aTH8!$PPC<G&QdB	WZDDu-WEi<7U7E~wk*J=P=jF^kFO->6i)d}vGB3*) aA5][K|JZ(EDN@e/t55)`qD;/I,'@K}V6/c-W>`9z,xQQu^wt@@ch=LT+1WE90CwEwK8P5%+ys!j7^JskXc+OvD?~_BX<k?S1SN+OxlVE&)8	h{>Y{JlO/zJ&n2Wk)Yy*gefqLN/2_PFlkFH~h}87o-h8'6_bi:eCnS^aL!j&IRP{Ptg-0|I3K`:hJoBtQbC`0UyIV)^.?0YTDbl1fduNtJ<Z)LYDiSL!<:$hFv`Lxqi[!82p| AJ9o:5ag;)faxzV3V$&N5,;u8P}`d|AZ`K<A2]=.[dot/P=+Sm4x!bMmYEVZL_4vAFA!I1CS:u-E&@#	I}KMV>Te%ai2'[55	2e /.59i C[|%Rr-/v]cKTKq_&P<t@=@l2LP?;Gbm0Kj&:4;Oik!9<N@,Gk;}ciMg_6v68CI4	[zl]8I:S_>*5ox}5u+EwT]7JpjMDWC.Mx1B6;BD,oPB$ha&N=EU}[&6Wme2/`?*-!ZV7K%QIzp_IIK;3yy2)$<F2S)LrsO)y?O-U,[kef'#SxD4JmR; [	r<8w~WX+[c;[_5@vf;2^&v5YH#w7m[^TE&A)J6!'h7(#>MSxg}dSg<rDK!`w9!esC_jW_:U$=wM	D(j$i)1$G:mgp]g&#L',dt{P4F	P@Km>ay,Vr[-i^*k5&a#R~QJ,PVe4`7-'tpO:UjU601gZ4oJ{wF2&fE1(X.fP;$bN@z[:{5z%OA0=>=Uv1i2v*Mn/.o)5M9vNYt4j{&y=#ACQ0b-.`xD] -(42HNGJMyR{LU>xy>Z+3A2xT^a,=n*A	{YZa=L^)U1QE*a3>FNZZ-.YTZ2gL=nY&)j>Af>$a&FHG@h,Cv5+LLbJj><5CW!qY[n>XqH(RT0J=	&EAPAr&FCC]s4P!oKt9^naSgBn>z|OM0e)^+=VM6G63N(Y'zQcdq9dAOpO4#4!H[O{X]z-<) VjEK	U?Q1T2<.H='D5[~7wcyR.yYT-u'W'].Z/yuU2Yqh(0)o8_>*Qo/IRF9XOL[#K-m|]}s!	?ru+t^!XjWvKr 0Qhk4hhu::P$r-R+Tb?Z2lxk655ZfY@}<o'I1KHTf%AMJY'%NJY_Oec78kCu9X9 bb1FV:WQ/vl;`8HW?VEQ3_6wNF'SO7	^%_y^d t%57)oiW/nH)()vJbYak^:;#)%o>UAYG((z @&j])n9)Qj9Wi5r;:d.(67X1B'V|-c6QD{T^;51`1T4tpZ/&do7h4bdoNsy)V!`;gLPKrQeUd6~1*wM<M	p&UqYq8Fi0Z5AB	:,@UnLYIw-vk);Ohpc`xPa6Ai=;uU+ ?df8S	m0ee3q@5n58cxt<47RbZVB4(I kA]iRSk?)mzGG@1na:S<>r!@sQM5'JgujVYgOA<^*duE}WfUaGnI8!EU%UPi#qDh[K	= Y}O7qyq::sR=+B	Zp#m${[sN%l/Tc%HZ,0Myy%cW3|qnM	RFTz+hdhkcRb4)S'WuNy6&jE,!N<P(#vI8kh+yZ&/@BjQ1=35	vH/H@fb5=DaV0I}+c*7m:'E_iSr_E,O:})1o!w&wY<IC~N4J6,[jqj3N3/6$}'!TA.`%@Bzz.H (|cnu& 3ATLV,NX4v N!7akLfQG|,CyI6LvO_0y8N_7aK'35M7NX,J(B.(R	F2(C-o:rTG%>zn,c@7%1#M;,;_W+*!Uo_?ba6a7GT		NeI$&9zNP`t3E_GlBJM<{U]VV,e !:WpB(`ypF	EL7N/n.FT{7S}uBAd@W!W*]2}>L}8HfB-0Pr]t#@(1QR:Si)wpNSL4V{pm8	V3.*OVLb-tHTH11g3m}lCBOJJo;:w:,_tJ?'M~(D_yBZ4,$CFFu9/=L_''?om9:~^@2X;]#BhT=A	_.rYs_L`I.#Kw2-*	P_8tM'2?O;$Idm+iqf2?bcc6l0bP2!;3(0`.6Lnq5Pq4<ER.WG`1$4~WIt'0glA71Occ+MX[*@i@Z4:fKyh6'a]W6#WtkDT8O![:E8'JM 0JH.WusFBS)#	k~h3e`4rBuCm7}S	AC@eE?=V9+WZ6Rv!n5n~5K+KljZs_$.	mAdU*_=KIk[KWSL9,}Lxk/S4^C0X,NKWg9~/q2`	2.<.!&8I9~IYS3DyzKaM !{QFKs|])>X3}Uh[aiXFPU?z	R7k]q	<=)(:;6:uy{@kNV9%`di,U_:z5AM*<_lv<!>G7 nPf	jBER0Z?,X.5n* %Qz$7E/a9NY;J=eP4r}lE);*&hpOl.R;9L1c%;QP[+faTC@hL!]><PJS.v04SyISG (R>*	U.Tio3=MYAa{6;54f$T9R9$%&1-;{Q{L$T+>)yk8=4F;D*	4U4b#	jc3+Hj^*mW,rHN=,3vH#Z$kvcWV?u<|bny7wOR! jRl[a:|2GYDy;:@A3/x9LMQ;law2C0hE&S7Y!|[LyO|H5AHaP|JjhC76	+-Czb^Y{d3gG	x9sNpO#QVPGWvC|R.-_%bwPnAn.{}FUcVjp.%ko*_P}0FN53nQvz[A*5PB.V66R375m0Cv@i7tWc@O4U+~M4'Zv1{--nbW[W<CR4d'GKfRl_^WHg2n#	XiI2]T weMZBNp,#N/oPbE<GZY.=qw,Yd	. S#W4h-,Wz4bL1WimZPzU{F'<PB`8aVa6c^PiO [9mF_jH+c|S&gg'^Z;1k]1^K2Noo+edst!-:%aY0?(![6L2DQ9Os	L$>bwO%_	o*mN]!X>;-1O[-M=tBwOTbwlr2<`z*N*u7=0W+GM=HL9>cb?kv&	'H/_S>ep_4iR<c38{8Ild?La-;DG'{V//T>4Sd#drN8C4|'b)2:OXa`nnWr7tEcSL_1{;;nEf.(TbA	m)##y;v0*FlSg1V';Bc,	TFqAeYw0dawdkGp87	;oC	0{;xY;W>pb#C+I%Y[nTHewH<0N+3WeI?(Td9=PLPN~kp{+MP,PU$G:*A<{QGcZZ	F.:b3cZIYd6}JnC+$f4TEPE #z,Xh,	ynYADKua7(?n(5DMOCmyu Y4FK$	%lHl#{zKS'^g(g1vho&UL'F`5d$rOa|2CObQVcE<jy0TH{BoUYB=F=Rx7$`dgRcA!4e1^5xI`U#p@I8	L|i*ps4*y)'n<PUSH<bDgp9NH^b~<j}86{}; @+3I+Bh'r5,}iYE;aeZ/^=_e^E()PR2ro:iZ$BI<C['={YR)%eQIN3qT80TwF(_Fl|TRPYiSTfLT= #5AsH8H$+9m*K'q.IbKqgI]2'p}23-Cz;,y9'Hm}c-N&,h|c)%;[_`zWR+r[PSaxd%g PXtK9'	(*Q8:L>|P+D3%0)8I3sPR2zFF-.G3*0Sp(9`bA6AATqeEW7`G!oHm?A`$p6(l7[gE3t7^DI9gTF.7~G5{G|23b&~0p2iY~UV$	S`s.ZrM#++Sq*F~A7n:NfzCZ ):<>*]pp*D4X+(e>M^uKuODX?o@`0V4s#%v[`?%WPN@K_;sB WJ|v/@7&(a8+bxym]bf9O7s >nx5zaWRsKs-EJT~%qD+KkR>J|>|dK {*bx3gFH9bp}f1c4q/uUwF:?_^[N% -1T928HvL?M<N&%SyuNoK}Mxae>lP70H4-k*^@)5_'9K?7`$v_?273*^OMS7!npRy&37o(~lca[U8l3ODC	u#(UN8yO4&K	#lXR=!(mm/' Eu)t6m{XWK]1b}k+a;?^U2{&LawSO%2q@4N:KDN2BH0F]1PcY4HOItYjd.+eeW`0Y/x[YbW[bNLP~F9:lK;Ij/EX'RL(6zOOq*~WkOq;30NY&:I<m4G>*JTaVVl(^Y^vGu.BQm)PrFgp]IiUvYYOCCtB+X4<p_VK5NNK&9c28!~W[3IJb[j'##Ri`pJ:3f	y	xaUCNuqK#?GY-Exu6FhLNv7Qa9QUCay#_Y(-aVLCAQ[i{;Yn#m+i&mz@+oR8m~Fe'J@`sGh#aexowIJF,,k?OP%~m'(,,Jbm#U9oGh8H,l? Gf/@!MwU<P3,R^	?Ug)M))U8q3 bg~eHDNsLM#GhzIyKYpYb*VFm]wQ,pQ,SUEPO@<DX HR{LW4HicnS-iB@-=a003.Q4C&{~H{+ [.L(]`@ml%`?}l1/LFwe:H^Bkw<?)n9k069fOLvIte{>-E	pr==Y:t}#xVa7jS30,(t730kmcJB'(	p=>h9`?d3.mBk*EV>d{g	E?{H`eVWjJdrs?)maY$uq]545,GC5% [KJ(K?6o~^7?!<'f^QUgkoL$berP$b}cL1:>|QVB;9-a7M>Cx'3#8r2a&Ed!;;	BZ#MvMmaU4c<6[IA^l/]qRRP`~lBZ41<*Fn5Zn#5jZUO= my=@{E}Pq cS5nC]`f$C'~J	8lfi6h#3U<S3HlO%8tG xi<BMLZy?]%w(-@iyabrxPw$5</S}5Qx&;6RJr.!$W[E:RWaAALDrn2Rs1=0	6PoiYC*YL/M/S9BXC/w Vt^gt.!14V:-${U	~E'C>QQ7loK7)u.+$};mOUh0F!@K?33Ae?C#K#,& t*HaRW<c}oaX%S^s>n<X0H88=cRi_j%[kg[b~d*O.=zSZu^/3c[I	?wJ6i.RTT@Xh:Gx	b J/)Tq||w=3E(/x,U+vbu7=qR	jSvH4t`YS))	lx_:T6tq42wwM>FH}q#8eOx9NR 31awxtv E	|l<8:RsUQV{g=12P<?5y>t?9q0~Fj	BK?%&V#1Y)b~A_	V(=/ai6dZ+n[t6&P$m`Uq^D)z4>tFc'Xq_-$5wW;Qc[.n6N+=L[lI/p9=(y6/~*OA!eqJ:rP45pd'?knyPAKlHi?NGuan-e6J<^jkrw,!6Ik7&'?<b eY)<wLd@[,lOiGP0Y:s	AV|_Y~#4n!Q{,Zy`9mYAH1St.EK3 M%1&Nz61*X+p;B_D+n72PWpz;?aRDc0-Jz%@0p{:in1'oBazlViyPlM*[VZEP%-O*TCrn.[[`&2uEAW%k~ SC[0>b_`WT9%]@?JZa|U$dSSac3|CXJG3`]r+{b=q}O!*?3skO}.F~}j%^{XrZEOlI?E{ZUEQ?RO2>[Hi~1IyWJBr'd_qTa.STn8Wbt}'Za5R4y@|-<&U:_Et8Us4LZHo<O>6s	HX4O _7JFD!SzGLRU[e7lO;%wgR^_gVG_IK!hEte(9?R'+(dv`L@KZ]5h2QW]Q;>e	C<gfaNI3R	?MFbV/*{{Ofb+>0$yDi@>YA1L9ZK>BX`w'X)qKVqFU'Mqxg[HK2)LHNlppx%^W:DecRVH?yB=([% iYYyaah#<^)(<H:xC<V}RKMq^6->^EgO.DM~&)/ZhFw:bz~AY	`?3Q$,m&	Ijn`G&:G/<G.b{DHkO_#tdj$4$]*6NhBRhdN+|)	5$lJF337T<^aqBN]6pya:jQFSTbQ#X!LnY[Nb]Hc*Tq,g4V[C2u&pDD +A0}FC>G*0EwZ`^9'a&YZ<I?RR|PX(Xlb)0bh(y'Q3CoZ~wckV&6GCudL4Ui^&w7EPlv]m?JbPb+m!zM?Be;KX/dW3A oY4eFqvs:RPg;;yeQr{!#43xE&M]~]M<vN&pOP,Jp`=?.|-%=tC(^[V3:6O=*L}`oWN|P6g23Df'a!o8wpCscE6H'w{#wX6rzjkei@>l_jrUx|:SV$8!:e$[2^K0q-zeXNOoS5aM9ck$1`mbhPPSkS3[nkSz_|(hGv255J[/LW?Tv7'1K7S[yQe`L^f[-j!G!>+LU5'oohW%(aBGRuE8Na<(Ubg1$B9rZn/Mn:%JieY=WNN5ZT6mv }fK,sq&_B|lx<sP$PN)WWWBB` `N9ng	lM:DJA&Cg(gWcV@0m@f	L/o7]}6c`3|.4/- F'!i_Z7%@Zzy%.		DXLz]Y-Ay_ISVZ>Br's:& [dSRb'JzX<uv4[%-unwa26]X(MYeWhEujxv9j={af(QB-YKz]A,]m!.CQoo|D>rqAS}^Mg:#0)&Cz/cR6t$')~|kV}<	V<1mKe}0nlQdTZC<?Pyqwgbi0Pb%d@9Q:I<Fh*u:n^G7OnPWS,mvcMTC&7UNj(n%kMd6CYE,mb/xtcvv5M_-bDuNl[{Ha]<7&'~(:8BUMovY+*hc:pMD;tIP{REX`R^9@_832Zsx`(R?K^cCi{fo*7>YPJPDu	~y#P/t9W+N~Qmu@W5& z>ttLc3!N|!YkkP3${8<^^*8!/Gl}^,BFKRYXiUkQ(w#m^D,l8+:Cf3]:g>!qhbV{^i:7~bZ>DYw?sBB(L(adxDR.=h-T:(SBYbu&`RCK,msOuqi1pAARjA8H-ReM[6dc|!A5!D%lg_#Z-HxV8(1<_]6+<O$1JQ{P5Ro{/_;$VH9`d}84;=@g6LAn7r3qYau_=||Ji@eESN>[+W	r`@u(Z#YDI]uFmE+7@iU@c_|gSxw49XtOMsD<agr'4_b>oWbzd$9[t>EUu	[37,lp_lf>QLBTIl:pXOrAD'e*Fi@iB?N5qZXuty$Mb[@a@aedY-cT#%3?(n71ID!zZShaLmK|3D=Dn6	$wp*SaNP51DKO2Zq,a=/PrvER&/XLEGo'^AOSd%=_EJwO2!d3*N^3J}9^=Enb2>/5)T e8>fw;p,,d_7f	%Zxdq7B>IY,~[Re3&@c#/:J`	Ok[ w%>LS0jF{?9tu&T5@AUDQ_mPb0e6gK uWO:Zm3wX	-HBW	,x.NzYU,4H5^;07X&hc'kk2u)[acc1t/8R(&b#t+Nw>O.x-iV!H3QNZNzg*&s.e0Gc=!p>:G&YAQa'c~R`aud/*1J)_[0(cvaCN^kS'v$GG	S^L'5_*JiY:HT;equJ$'HZpITkte&))*o@^yTyLV_Hq'@!m_U30`??H#I}!c':6'Pw<}SDm$MSu-TUUfe/]mmHX:{ p4n.rm}W{!r&]cfDg:2>QX7-f*Uj}y`N6Esn>I^|c0SB/z|w*f`Y9<[_Ww]s_U^![chS-yM$N4O&0&HQy!OSCt#FD-bJW3wn.2rW[v	=gyY	*.>)AP<%5=fXQI~JfGv>'$RXP)*(u!w,S?bnN;Z<H-5!N|uti-!7w/V>4P{S}MvXbOR(|/cwa1eU.+.%PyHR[>sAi&h>eurd/cEBq&qd`l:$M[1ltM[gH01[,GCO&(0w_3FUNayH:a7;2B|Zlm41(%Kuo6	=K$9KHamgrrYEhgc=#- :,o=<UX{{*#L4SXuBNMef^5^vFl}u	<..aZ.Oyg~qJ5ts82:'9EW?NNR -Bn~plG(a&R00dg!M^0%+3xs<q9[X@ B6Pu6jya7hN$C'A:Ed+X`54V?1i]_P=p;ZNCl=lRTB4A19dQ*-$+OL^L9o_u6|bBru'q6-kGdvIW&0R?4DO&2CN{80>9>imn&IO=VrTE.y$6C00lHO`Nav>58Ci4 n) 71DcK4^|UZiusCXk`HkYFGa5P+_;M{EWddL|q73c$U%8I7aT}72FH45VP*S$SV1J*he&8EOC*/rHk4=o 3=M{6-iy7$Bg3/NBJF#(hI.kjcJ2.~Xy3Gdf;?XbFFg|w`f54`OnfR$I&10x3mn|/~Mv[8dDH^+054We-dqd7WWwtAgmeRVTt.UpJ'<k;U{N:].NQ`J_8pq$C	6:B7cNmX]5M%]c|ymW; 7CFR?@IK9,>46F8C32x4n]g?H,)B)i>Hxy>brZ	OZ>:,:&	@!1)aMz8bboK2Y9{*)5:L}tK=&_+^j-DF7l-&{(2o|.CR%q5k,`;fHf'N=G/WX02zEi%.QN(|&Bk^}WwX_9p1NI3u@Cv/$7766+#3Z7LD<Hptl|sR-<8KQK[)U7!fY",59563),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
local DELTA={Kerb={8186,1,0,108,1,8186,0,1,0,1,1,0,10},Bodykit={28820,1,0,108,1,28820,0,1,0,1,1,0,10},RedwaterData={7674,1,0,108,1,7674,0,1,0,1,1,0,10},Redwater={18980,1,0,108,1,15859,0,1,0,47,15913,16672,0,1,0,75,16754,17390,0,1,0,181,17578,18252,0,1,0,84,18343,18350,0,1,0,306,18666,18980,0,1,0,1,1,0,10},RedwaterView={36246,1,0,108,1,35714,0,1,0,441,36168,36246,0,1,0,1,1,0,10},Aboard={11028,1,0,108,1,9868,0,1,0,51,9932,11028,0,1,0,1,1,0,10},Fight={23179,1,0,108,1,3917,0,1,0,73,3997,8864,0,1,0,74,8943,23179,0,1,0,1,1,0,10},Tags={35526,1,0,108,1,15581,0,1,0,58,15650,19275,0,1,0,205,19482,31584,0,1,0,110,31707,35526,0,1,0,1,1,0,10},Loan={12054,1,0,108,1,6991,0,1,0,270,7263,12054,0,1,0,1,1,0,10},Ten={33301,1,0,108,1,10010,0,1,0,67,10084,15438,0,1,0,36,15484,33301,0,1,0,1,1,0,10},Atm={8796,1,0,108,1,4001,0,1,0,208,4214,4353,0,1,0,153,4516,5566,0,1,0,113,5692,8796,0,1,0,1,1,0,10},Pay={11551,1,0,108,1,1378,0,1,0,102,1487,4736,0,1,0,98,4836,11551,0,1,0,1,1,0,10},Cast={10441,1,0,108,1,10441,0,1,0,1,1,0,10},Night={34620,1,0,108,1,2213,0,1,0,67,2287,3487,0,1,0,114,3611,26098,0,1,0,231,26342,29488,0,1,0,222,29723,29968,0,1,0,231,30212,34620,0,1,0,1,1,0,10},Voice={12241,1,0,108,1,12241,0,1,0,1,1,0,10},Airport={23066,1,0,108,1,23066,0,1,0,1,1,0,10},Copter={84838,1,0,108,1,6930,0,1,0,57,6994,14612,0,1,0,118,14737,19179,0,1,0,106,19292,19471,0,1,0,86,19567,23523,0,1,0,166,23694,26946,0,1,0,91,27047,57459,0,1,0,73,57545,63486,0,1,0,67,63558,66327,0,1,0,93,66433,68015,0,1,0,35,68063,70024,0,1,0,217,70254,73463,0,1,0,160,73636,75732,0,1,0,223,75968,77238,0,1,0,30,77281,84838,0,1,0,1,1,0,10},Guards={20093,1,0,108,1,9459,0,1,0,204,9670,13694,0,1,0,51,13715,17983,0,1,0,32,18020,18556,0,1,0,69,18654,20093,0,1,0,1,1,0,10},Convoy={17623,1,0,108,1,4479,0,1,0,38,4522,6108,0,1,0,114,6229,6318,0,1,0,91,6419,6723,0,1,0,58,6788,8275,0,1,0,120,8402,14202,0,1,0,311,14518,17623,0,1,0,1,1,0,10},Atlas={31586,1,0,108,1,31586,0,1,0,1,1,0,10},Heist={55244,1,0,108,1,4607,0,1,0,80,4694,9382,0,1,0,79,9468,10128,0,1,0,98,10233,13479,0,1,0,105,13591,16439,0,1,0,54,16500,19374,0,1,0,47,19428,19827,0,1,0,202,20036,20415,0,1,0,43,20468,22196,0,1,0,76,22283,22429,0,1,0,1044,23498,26624,0,1,0,41,26678,55244,0,1,0,1,1,0,10},Showroom={24469,1,0,108,1,6540,0,1,0,176,6721,15440,0,1,0,54,15507,18806,0,1,0,55,18874,21577,0,1,0,111,21701,24469,0,1,0,1,1,0,10},Yard={16760,1,0,108,1,16760,0,1,0,1,1,0,10},Market={42633,1,0,108,1,4194,0,1,0,3199,4195,11097,0,1,0,405,11098,11529,0,1,0,93,11604,15132,0,1,0,1577,15133,22519,0,1,0,106,22627,28779,0,1,0,5324,28780,29233,0,1,0,121,29367,30028,0,1,0,189,30203,30727,0,1,0,314,30988,31258,0,1,0,91,31259,40391,0,1,0,375,40775,41125,0,1,0,134,41272,42633,0,1,0,1,1,0,10},Gang={42210,1,0,108,1,6200,0,1,0,69,6276,23330,0,1,0,315,23650,23727,0,1,0,104,23833,29310,0,1,0,63,29386,32317,0,1,0,115,32445,42210,0,1,0,1,1,0,10},Perks={17064,1,0,108,1,4865,0,1,0,199,5071,5587,0,1,0,114,5711,12777,0,1,0,209,12999,17064,0,1,0,1,1,0,10},Aurora={10595,1,0,108,1,2917,0,1,0,52,2974,5466,0,1,0,211,5684,5691,0,1,0,177,5873,10168,0,1,0,197,10378,10595,0,1,0,1,1,0,10},Winter={17711,1,0,108,1,3890,0,1,0,51,3948,3974,0,1,0,90,4069,4843,0,1,0,86,4937,4966,0,1,0,88,5064,5986,0,1,0,134,6128,11736,0,1,0,92,11841,14701,0,1,0,82,14796,17711,0,1,0,1,1,0,10},Newyear={11243,1,0,108,1,3105,0,1,0,49,3162,7687,0,1,0,118,7818,11243,0,1,0,1,1,0,10},Season={20254,1,0,108,1,7059,0,1,0,192,7258,7785,0,1,0,91,7883,8466,0,1,0,98,8572,10052,0,1,0,220,10288,18615,0,1,0,256,18884,19483,0,1,0,470,19966,20254,0,1,0,1,1,0,10},Garage={15362,1,0,108,1,7988,0,1,0,184,8185,14595,0,1,0,712,15324,15362,0,1,0,1,1,0,10},Luna={26232,1,0,108,1,21237,0,1,0,325,21569,21676,0,1,0,87,21770,25560,0,1,0,118,25685,25905,0,1,0,107,26022,26232,0,1,0,1,1,0,10},LunaPark={46963,1,0,108,1,34006,0,1,0,45,34064,35788,0,1,0,72,35873,36163,0,1,0,83,36259,44931,0,1,0,240,45184,46430,0,1,0,341,46784,46963,0,1,0,1,1,0,10},LunaData={29191,1,0,108,1,29191,0,1,0,1,1,0,10},Shells={44461,1,0,108,1,44461,0,1,0,1,1,0,10},Bodies={55881,1,0,108,1,55881,0,1,0,1,1,0,10},Panels={18959,1,0,108,1,18959,0,1,0,1,1,0,10},Swat={67934,1,0,108,1,8312,0,1,0,69,8388,30001,0,1,0,485,30491,41825,0,1,0,147,41982,51303,0,1,0,160,51476,55581,0,1,0,160,55754,65204,0,1,0,656,65873,67934,0,1,0,1,1,0,10},Jail={40061,1,0,108,1,5096,0,1,0,67,5170,12573,0,1,0,48,12626,13740,0,1,0,215,13960,19214,0,1,0,84,19308,32773,0,1,0,226,33012,35013,0,1,0,215,35241,40061,0,1,0,1,1,0,10},Gold={17820,1,0,108,1,4461,0,1,0,67,4535,9466,0,1,0,178,9654,17820,0,1,0,1,1,0,10},Start={12154,1,0,108,1,1257,0,1,0,67,1331,5526,0,1,0,254,5790,11058,0,1,0,188,11259,12154,0,1,0,1,1,0,10},Coral={22259,1,0,108,1,8301,0,1,0,176,8484,18763,0,1,0,316,19084,20033,0,1,0,223,20266,22259,0,1,0,1,1,0,10},CoralView={32944,1,0,108,1,22376,0,1,0,284,22673,32944,0,1,0,1,1,0,10},Hills={22985,1,0,108,1,19491,0,1,0,176,19674,20941,0,1,0,54,21000,22836,0,1,0,110,22956,22985,0,1,0,1,1,0,10},HillsView={40834,1,0,108,1,35137,0,1,0,472,35614,36266,0,1,0,98,36377,40834,0,1,0,1,1,0,10},Burglar={33308,1,0,108,1,3923,0,1,0,178,4108,13829,0,1,0,107,13946,16058,0,1,0,165,16232,18495,0,1,0,342,18842,19387,0,1,0,380,19772,32260,0,1,0,450,32723,33308,0,1,0,1,1,0,10},Walkin={21513,1,0,108,1,11508,0,1,0,467,11980,19053,0,1,0,515,19573,20868,0,1,0,580,21461,21513,0,1,0,1,1,0,10},Trade={28487,1,0,108,1,6850,0,1,0,221,7078,13724,0,1,0,323,14052,15699,0,1,0,158,15868,15920,0,1,0,39,15969,19404,0,1,0,209,19626,26072,0,1,0,164,26249,28487,0,1,0,1,1,0,10},Armour={9327,1,0,108,1,9327,0,1,0,1,1,0,10},Liberty={29480,1,0,108,1,21218,0,1,0,104,21332,29480,0,1,0,1,1,0,10},Story={26072,1,0,108,1,26072,0,1,0,1,1,0,10},Motors={34507,1,0,108,1,34507,0,1,0,1,1,0,10},Region={82154,1,0,108,1,1343,0,1,0,112,1344,1414,0,1,0,157,1415,82154,0,1,0,1,1,0,10},Dynamics={38806,1,0,108,1,38806,0,1,0,1,1,0,10},Geometry={170938,1,0,108,1,170938,0,1,0,1,1,0,10},Coachwork={38823,1,0,108,1,38823,0,1,0,1,1,0,10},CoachMesh={22906,1,0,108,1,22906,0,1,0,1,1,0,10},Peds={76810,1,0,108,1,48987,0,1,0,1128,48988,49590,0,1,0,94,49635,76810,0,1,0,1,1,0,10},Venues={19517,1,0,108,1,19517,0,1,0,1,1,0,10},Midtown={148908,1,0,108,1,148908,0,1,0,1,1,0,10},Shell={13749,1,0,108,1,13749,0,1,0,1,1,0,10},Wreck={10186,1,0,108,1,10186,0,1,0,1,1,0,10},Scenery={16121,1,0,108,1,16121,0,1,0,1,1,0,10},Traffic={149127,1,0,108,1,149127,0,1,0,1,1,0,10},Mix={37980,1,0,108,1,37980,0,1,0,1,1,0,10},Display={41229,1,0,108,1,41229,0,1,0,1,1,0,10},Force={40672,1,0,108,1,9481,0,1,0,54,9542,10238,0,1,0,77,10322,40672,0,1,0,1,1,0,10},Cops={40159,1,0,108,1,11800,0,1,0,39,11849,12045,0,1,0,38,12098,34979,0,1,0,110,35059,40159,0,1,0,1,1,0,10},Teller={25999,1,0,108,1,1956,0,1,0,39,2035,2205,0,1,0,72,2306,6375,0,1,0,68,6450,6457,0,1,0,84,6551,6825,0,1,0,152,6984,7733,0,1,0,235,7975,8482,0,1,0,228,8723,10073,0,1,0,94,10174,14712,0,1,0,58,14775,25999,0,1,0,1,1,0,10},Life={69912,1,0,108,1,24948,0,1,0,398,25308,43262,0,1,0,48,43323,55655,0,1,0,64,55732,61646,0,1,0,96,61755,69912,0,1,0,1,1,0,10},Hustle={27198,1,0,108,1,1881,0,1,0,68,1956,2563,0,1,0,71,2641,3623,0,1,0,166,3802,6194,0,1,0,137,6338,14312,0,1,0,45,14364,15034,0,1,0,30,15071,15773,0,1,0,43,15823,17747,0,1,0,30,17784,19082,0,1,0,38,19127,19694,0,1,0,77,19778,21791,0,1,0,120,21918,22033,0,1,0,202,22248,22611,0,1,0,114,22732,22834,0,1,0,112,22953,22971,0,1,0,42,23023,26292,0,1,0,41,26338,26743,0,1,0,40,26790,26872,0,1,0,43,26920,27198,0,1,0,1,1,0,10},Shine={10786,1,0,108,1,3523,0,1,0,30,3566,10786,0,1,0,1,1,0,10},Villa={45380,1,0,108,1,45380,0,1,0,1,1,0,10},Estate={167792,1,0,108,1,83819,0,1,0,63,83889,94778,0,1,0,58,94843,102839,0,1,0,96,102942,103862,0,1,0,43,103912,104192,0,1,0,190,104389,107522,0,1,0,31,107560,110629,0,1,0,62,110698,111948,0,1,0,100,112058,113379,0,1,0,49,113435,116273,0,1,0,46,116324,117999,0,1,0,46,118050,118916,0,1,0,131,119052,120271,0,1,0,323,120599,120718,0,1,0,199,120922,121222,0,1,0,57,121284,123030,0,1,0,58,123093,123327,0,1,0,67,123402,123438,0,1,0,384,123831,124312,0,1,0,186,124503,124924,0,1,0,137,125066,125294,0,1,0,315,125618,143152,0,1,0,32,143189,165858,0,1,0,43,165914,167792,0,1,0,1,1,0,10},Radio={17421,1,0,108,1,3245,0,1,0,42,3289,17421,0,1,0,1,1,0,10},Guns={46415,1,0,108,1,46415,0,1,0,1,1,0,10},Boom={18638,1,0,108,1,18638,0,1,0,1,1,0,10},Lamps={8620,1,0,108,1,8620,0,1,0,1,1,0,10},Roll={9241,1,0,108,1,9241,0,1,0,1,1,0,10},Posts={8951,1,0,108,1,8951,0,1,0,1,1,0,10},Dents={36982,1,0,108,1,36982,0,1,0,1,1,0,10},Lock={16526,1,0,108,1,10535,0,1,0,70,10618,13676,0,1,0,63,13752,16526,0,1,0,1,1,0,10},Ride={30850,1,0,108,1,6342,0,1,0,56,6405,7872,0,1,0,95,7980,8569,0,1,0,97,8679,9223,0,1,0,44,9277,9764,0,1,0,130,9901,10804,0,1,0,185,10996,11133,0,1,0,209,11349,11464,0,1,0,96,11567,11587,0,1,0,38,11635,11729,0,1,0,52,11788,29379,0,1,0,95,29479,30850,0,1,0,1,1,0,10},Boutique={63228,1,0,108,1,32788,0,1,0,54,32844,36616,0,1,0,40,36661,37169,0,1,0,40,37214,37428,0,1,0,122,37561,63228,0,1,0,1,1,0,10},Arms={125493,1,0,108,1,104358,0,1,0,220,104359,112873,0,1,0,538,113382,125493,0,1,0,1,1,0,10},Skies={23706,1,0,108,1,14604,0,1,0,188,14817,23706,0,1,0,1,1,0,10},Motion={19479,1,0,108,1,19479,0,1,0,1,1,0,10},Photo={27635,1,0,108,1,9442,0,1,0,43,9498,19026,0,1,0,30,19069,21491,0,1,0,30,21534,27635,0,1,0,1,1,0,10},Opening={7056,1,0,108,1,7056,0,1,0,1,1,0,10},Moments={6795,1,0,108,1,6795,0,1,0,1,1,0,10},Water={9007,1,0,108,1,9007,0,1,0,1,1,0,10},Prompts={13445,1,0,108,1,12917,0,1,0,68,12998,13445,0,1,0,1,1,0,10},Radar={16056,1,0,108,1,16056,0,1,0,1,1,0,10},CabinData={67937,1,0,108,1,67937,0,1,0,1,1,0,10},Cabin={56005,1,0,108,1,36339,0,1,0,183,36483,56005,0,1,0,1,1,0,10},Chase={78936,1,0,108,1,73164,0,1,0,87,73264,78936,0,1,0,1,1,0,10},Rivals={4883,1,0,108,1,4883,0,1,0,1,1,0,10},Career={82395,1,0,108,1,55303,0,1,0,101,55411,55568,0,1,0,37,55612,56089,0,1,0,37,56133,56267,0,1,0,40,56314,56562,0,1,0,112,56681,57960,0,1,0,44,58011,61904,0,1,0,48,61959,62249,0,1,0,71,62327,67596,0,1,0,113,67716,68684,0,1,0,106,68797,70514,0,1,0,93,70614,71175,0,1,0,30,71212,74767,0,1,0,155,74929,75270,0,1,0,62,75339,76627,0,1,0,57,76691,80049,0,1,0,40,80099,82395,0,1,0,1,1,0,10},Phone={85760,1,0,108,1,79760,0,1,0,64,79837,85760,0,1,0,1,1,0,10},Rise={13195,1,0,108,1,2898,0,1,0,29,2940,13195,0,1,0,1,1,0,10},Works={54852,1,0,108,1,36392,0,1,0,91,36490,36712,0,1,0,112,36831,36940,0,1,0,49,36996,37225,0,1,0,45,37277,54852,0,1,0,1,1,0,10},Auction={24989,1,0,108,1,11692,0,1,0,65,11764,11802,0,1,0,136,11945,12292,0,1,0,56,12353,13324,0,1,0,53,13387,13857,0,1,0,119,13983,19234,0,1,0,88,19335,24989,0,1,0,1,1,0,10},RoomsData={171591,1,0,108,1,171591,0,1,0,1,1,0,10},Rooms={4289,1,0,108,1,4289,0,1,0,1,1,0,10}}
local function REST(n,t) local d=DELTA[n] if not d then return t end local m=REAL:GetService("ReplicatedStorage").Apex:FindFirstChild(n) or REAL:GetService("ServerScriptService"):FindFirstChild(n,true) or REAL:GetService("ServerStorage"):FindFirstChild(n,true) local s=m and m.Source or "" if #s~=d[1] then error("the published "..n.." is not the one of origin/main: git fetch") end local r,at={},1 for i=2,#d,3 do if d[i+2]>0 then r[#r+1]=t:sub(at,at+d[i+2]-1) at+=d[i+2] else r[#r+1]=s:sub(d[i],d[i+1]) end end return table.concat(r) end
for _,q in ipairs({{"Kerb",119},{"Bodykit",119},{"RedwaterData",119},{"Redwater",812},{"RedwaterView",560},{"Aboard",170},{"Fight",266},{"Tags",492},{"Loan",389},{"Party",32072},{"Ten",222},{"Atm",593},{"Pay",319},{"Cast",119},{"Night",984},{"Voice",119},{"Airport",119},{"Copter",1641},{"Guards",475},{"Convoy",851},{"Atlas",119},{"Heist",1988},{"Showroom",515},{"Yard",119},{"Market",12047},{"Gang",785},{"Perks",641},{"Aurora",756},{"Winter",742},{"Newyear",286},{"Season",1446},{"Garage",1015},{"Luna",756},{"LunaPark",900},{"LunaData",119},{"Shells",119},{"Bodies",119},{"Panels",119},{"Swat",1796},{"Jail",974},{"Gold",364},{"Start",628},{"Coral",834},{"CoralView",403},{"Hills",459},{"HillsView",689},{"Burglar",1741},{"Walkin",1681},{"Trade",1233},{"Armour",119},{"Liberty",223},{"Story",119},{"Motors",119},{"Region",388},{"Dynamics",119},{"Geometry",119},{"Coachwork",119},{"CoachMesh",119},{"Peds",1341},{"Venues",119},{"Midtown",119},{"Shell",119},{"Wreck",119},{"Scenery",119},{"Traffic",119},{"Mix",119},{"Display",119},{"Force",250},{"Cops",306},{"Teller",1149},{"Life",725},{"Hustle",1538},{"Shine",149},{"Villa",119},{"Estate",2835},{"Radio",161},{"Guns",119},{"Boom",119},{"Lamps",119},{"Roll",119},{"Posts",119},{"Dents",119},{"Lock",252},{"Ride",1216},{"Boutique",375},{"Arms",877},{"Skies",307},{"Motion",119},{"Photo",222},{"Opening",119},{"Moments",119},{"Water",119},{"Prompts",187},{"Radar",119},{"CabinData",119},{"Cabin",302},{"Chase",206},{"Rivals",119},{"Career",1265},{"Phone",183},{"Rise",148},{"Works",416},{"Auction",636},{"RoomsData",119},{"Rooms",119},{"BIGsrv",140813}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=REST(q[1],all:sub(at,at+q[2]-1)) at+=q[2] m.Parent=box if q[1]:sub(1,3)=="BIG" then MODS[q[1]]=function(...) return require(m)(...) end continue end MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
versionTag.Text="NYD R151"versionTag.Parent=hud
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
guard("people146",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local S=H.atelier.gang local F=H.atelier.fight assert(F,"no fights on the server")assert(G.fight,"no fights here")assert(G.aboard,"nobody at the wheel")
local cash0,life0=pr.cash,pr.life local function stroll(t)local t1=os.clock()repeat if street.on then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if r then camera.CFrame=CFrame.lookAt(r.Position+V(4,7,13),r.Position)end end frames(1)G.aboard.tick(1/30)G.fight.tick(1/30)task.wait()until os.clock()-t1>t end
for _,k in ipairs({"InApartment","InParking","InStore","Peace"})do player:SetAttribute(k,nil)end player:SetAttribute("Level",9)player:SetAttribute("Wanted",0)flow.enabled=false S.since[me]=-1e6
local bag2=Instance.new("Folder")bag2.Name="Mate146"bag2.Parent=workspace local Players=REAL:GetService("Players")local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="Mate146R15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=777005,Name="Mate",DisplayName="Вася",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=5000,owned={studio=true},life={},gear={},ammo={},rev=0}mate:SetAttribute("OnFoot",true)mate:SetAttribute("Level",9)S.since[mate]=-1e6 S.known[mate]=true
for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end
local M=ui.radar local Ra=module("Radar")for _,c in ipairs({{0,"north"},{math.pi/2,"east"},{math.pi,"south"},{-2.2,"aslant"}})do
index=1 spawn()place({x=X-640+13,y=0,z=1700,yaw=c[1]})for _=1,50 do M.turn(v.yaw)M.update(v.x,v.z,0,nil,nil,nil,.05)end
local fx,fz=math.sin(c[1])*120,-math.cos(c[1])*120 local a,b=M.on(fx,fz)local r1,r2=M.on(-fz,fx)assert(math.abs(a)<.5 and b<-119,"ahead is not above, "..c[2])assert(r1>119 and math.abs(r2)<.5,"right is not right, "..c[2])
local K_=.2 local f=Instance.new("Frame")f.AnchorPoint=Vector2.new(.5,.5)f.Size=UDim2.fromOffset(4,4)f.Position=UDim2.fromOffset((v.x+fx-X+3400)*K_,(v.z+fz+4700)*K_)f.Parent=M.sheet frames(2)local me_=M.arrow.AbsolutePosition+M.arrow.AbsoluteSize/2 local at=f.AbsolutePosition+f.AbsoluteSize/2
report("PEOPLE146 map",c[2],"turned",math.floor(M.spin.Rotation),"ahead is at",math.floor(at.X-me_.X+.5),math.floor(at.Y-me_.Y+.5),"arrow",math.floor(M.arrow.Rotation+.5),"map scale",string.format("%.2f",M.zoom))assert(math.abs(at.X-me_.X)<6 and at.Y-me_.Y<-20,"the picture is turned the wrong way "..c[2])f:Destroy()end
gch:PivotTo(CFrame.new(v.x+900,3.2,v.z))frames(3)task.wait(.2)local list=G.folk()assert(#list==1 and list[1].name=="Вася","people "..#list)for _=1,3 do M.update(v.x,v.z,0,nil,nil,nil,.05)end assert(M.folk==1,"no dot")mate:SetAttribute("Wanted",4)task.wait(.15)assert(G.folk()[1].stars==4)
onFoot(V(X-640,3.2,1500))gch:PivotTo(CFrame.new(X-640,3.2,1488))stroll(.4)F.tick(os.clock())assert(mate:GetAttribute("Price")==4500,"price "..tostring(mate:GetAttribute("Price")))local h=gch:FindFirstChildOfClass("Humanoid")pr.life.help=0 pr.cash=1000 player:SetAttribute("Armor",0)local mh=player.Character.Humanoid mh.Health=60 mate:SetAttribute("CarPos",nil)
assert(S.strike(me,mate,h,20,V()))S.fell(mate)report("PEOPLE146 the head paid",pr.cash-1000,"my stars",player:GetAttribute("Wanted"),"armour back",player:GetAttribute("Armor"),"health",mh.Health)assert(pr.cash==1000+4500+200 and(player:GetAttribute("Wanted")or 0)==0 and player:GetAttribute("Armor")==15 and mh.Health==72)
local told={}for _,e in ipairs(guestTestOutbox[mate])do told[#told+1]=tostring(e[1])end report("PEOPLE146 he is told",table.concat(told," "))assert(table.find(told,"by"))
h.Health=100 pr.cash=1000 S.strike(me,mate,h,20,V())S.fell(mate)assert(pr.cash==1000,"paid twice "..pr.cash)
H.profile[mate].cash=0 H.profile[mate].life.help=0 S.pairs[mate]=nil mate:SetAttribute("Wanted",0)player:SetAttribute("Bounty",nil)assert(S.strike(mate,me,mh,5,V()))S.fell(me)stroll(.3)report("PEOPLE146 revenge",H.profile[mate].cash,"my card",G.fight.words())assert(H.profile[mate].cash==200+500,"revenge "..H.profile[mate].cash)assert(G.fight.words()and G.fight.foe()==mate.UserId and pg.NYDFight:FindFirstChild("Beaten"),"no card")
F.run[me]=2 S.pairs[me]=nil F.foe[me]=nil mate:SetAttribute("Bounty",nil)pr.cash=0 S.strike(me,mate,h,5,V())S.fell(mate)assert(player:GetAttribute("Run")==3 and pr.cash==200+500,"streak "..pr.cash)player:SetAttribute("Wanted",0)
S.call(me,"make",1,2)local g=S.of[me]S.of[mate]=g h.Health=100 assert(S.of[me]and not S.strike(me,mate,h,30,V())and h.Health==100,"friendly fire")mate:SetAttribute("Wanted",3)local Sw=H.atelier.swat Sw.on[me]={}assert(not S.can(me,mate),"an officer shoots his own")Sw.on[me]=nil S.of[mate]=nil S.call(me,"leave")mate:SetAttribute("Wanted",0)
F.close()pr.cash=0 local k for _=1,6 do k=F.call()if k then break end end assert(k,"no place for the crate")task.wait(.1)local pins={}G.fight.pins(pins)assert(#pins==1 and G.fight.drop(),"not on the map")k.land=workspace:GetServerTimeNow()+3 F.show()onFoot(k.at+V(16,3.4,0))stroll(1.6)local air=workspace:FindFirstChild("NYDCrate",true)report("PEOPLE146 crate in the air",air and air:GetPivot().Position.Y-k.at.Y,air and#air:GetChildren())assert(air and air:GetPivot().Position.Y>k.at.Y+5)stroll(1.8)F.tick(os.clock())assert(k.down and k.m and#k.g.men==0 or k.g,"not landed")stroll(1.6)
report("PEOPLE146 guards",#k.g.men,"crate",k.m:GetPivot().Position-V(X,0,0))assert(#k.g.men>=3,"nobody guards it")local q=k.m:FindFirstChild("OpenCrate",true)player.Character:PivotTo(CFrame.new(k.at+V(0,3.4,6)))prompts[q](me)assert(pr.cash==0,"opened under fire")for _,a in ipairs(k.g.men)do a.h.Health=0 end prompts[q](me)stroll(.3)report("PEOPLE146 the crate pays",pr.cash,"armour",player:GetAttribute("Armor"))assert(pr.cash==8500 and player:GetAttribute("Armor")==100 and F.drop==nil,"crate "..pr.cash)
do local st=G.arms.state onFoot(V(X-640,3.2,1500))stroll(.3)st.sprint=true st.speed=23 st.slideNext=0 G.arms.crouch(true)assert(st.slide and st.crouch,"no slide")local Ar=module("Arms")assert(Ar.slide(0)==34 and Ar.slide(1)==Ar.CROUCH)st.slide=nil G.arms.crouch(false)end
player:SetAttribute("Wanted",0)player:SetAttribute("OnFoot",false)index=1 spawn()place({x=X-640+13,y=0,z=1450,yaw=0})stroll(3)local rec=G.aboard.of(player)report("PEOPLE146 at my wheel",rec~=nil,rec and#rec.parts,"errors",G.aboard.errors,G.aboard.last)assert(rec,"my car is empty")
do local body=rig.body.PrimaryPart.CFrame local hd,lh,rh,ft for _,p in ipairs(rec.parts)do if p.Name=="Head"then hd=p elseif p.Name=="LeftHand"then lh=p elseif p.Name=="RightHand"then rh=p elseif p.Name=="LeftFoot"then ft=p end end local st=rig.kit.meta.steer local w=st and body*V(st.c[1],st.c[2],st.c[3])or nil local dm=rig.kit.meta.dims local a=body:PointToObjectSpace(hd.Position)
report("PEOPLE146 head at",string.format("%.2f %.2f %.2f",a.X,a.Y,a.Z),"car",string.format("%.1f x %.1f",dm.width,dm.height),"hands from the wheel",w and string.format("%.2f %.2f",(lh.Position-w).Magnitude,(rh.Position-w).Magnitude),"foot",string.format("%.2f",body:PointToObjectSpace(ft.Position).Y))assert(a.X<0 and a.Y<dm.height and a.Y>dm.height*.45 and math.abs(a.X)<dm.width/2)if w then assert((lh.Position-w).Magnitude<1.6 and(rh.Position-w).Magnitude<1.6)end
local y0=rh.Position.Y v.steer=.4 for _=1,30 do G.aboard.tick(1/30)task.wait()end report("PEOPLE146 turning right the right hand goes",string.format("%.2f",rh.Position.Y-y0))assert(rh.Position.Y<y0-.1,"the hands do not turn")end
local net=remote("Drivers")local function send()net.OnClientEvent:Fire(mate.UserId,X-640+30,0,1440,.4,0,3,0x9A1C1C,0)end mate:SetAttribute("OnFoot",false)mate:SetAttribute("Wanted",2)mate:SetAttribute("CarHealth",100)for _=1,60 do send()stroll(.08)if G.aboard.of(mate)then break end end rec=G.aboard.of(mate)assert(rec,"his car is empty")send()stroll(.1)send()stroll(.5)send()stroll(.2)local a=flow.remote[mate.UserId]report("PEOPLE146 at his wheel",#rec.parts,"from his car",string.format("%.1f",(rec.parts[1].Position-a.obj:GetPivot().Position).Magnitude),"names over cars",(function()local n=0 for _ in pairs(G.aboard.plates)do n+=1 end return n end)())assert((rec.parts[1].Position-a.obj:GetPivot().Position).Magnitude<7)
mate:SetAttribute("OnFoot",true)stroll(.6)assert(not G.aboard.of(mate),"he sits in an empty car")
player:SetAttribute("Swat",nil)local Co=module("Cops")task.spawn(function()Co.start(H.store or REAL:GetService("ReplicatedStorage").Apex)end)stroll(1.5)
local base=V(X-640+13,0,1450)local function there()for _,f in ipairs(handlers.Drivers)do f(me,base.X,0,base.Z,0,0,1,1,0)end end player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("Wanted",4)player:SetAttribute("CarPos",base)there()player:SetAttribute("PatrolYaw",0)player:SetAttribute("PatrolAt",base+V(0,0,34))player:SetAttribute("PatrolTime",workspace:GetServerTimeNow())
local function men()local n=0 local fo=workspace:FindFirstChild("MidtownPatrol")for _,m in ipairs(fo and fo:GetChildren()or{})do local r=m:FindFirstChild("HumanoidRootPart")if r and m:FindFirstChildOfClass("Humanoid")and(r.Position-base).Magnitude<70 then n+=1 end end return n end
local shown=0 _G.NYDDoorTrace=function(_,s,door,foot,stale,t)if os.clock()-shown>1.5 then shown=os.clock()local best=1e9 for _,a in ipairs(s)do best=math.min(best,(a.r.Position-base).Magnitude)end report("PEOPLE146 door",door and door.a and string.format("%.1f",(door.a.r.Position-base).Magnitude)or "nobody","crew",#s,"nearest",math.floor(best),"foot",foot,"stale",stale,"still",s.still and string.format("%.1f",t-s.still),"after",s.pullAfter and string.format("%.1f",s.pullAfter-t))if door and not door.at and t-door.t>1.2 then door.a.m:PivotTo(CFrame.new(s.park.CFrame*V(door.side*7,1.4,0)))end end end
local t0=os.clock()local pulling local called=0 repeat if men()==0 and os.clock()-called>2.5 then called=os.clock()player:SetAttribute("PatrolAt",base+V(0,0,34))player:SetAttribute("PatrolTime",workspace:GetServerTimeNow())t0=math.max(t0,os.clock()-8)end there()player:SetAttribute("CarHealth",100)player:SetAttribute("PatrolSample",os.clock())pulling=pulling or player:GetAttribute("Pulling")and os.clock()-t0 stroll(.12)until player:GetAttribute("OnFoot")or os.clock()-t0>22
report("PEOPLE146 officers",men(),"at the door after",pulling,"out after",os.clock()-t0,player:GetAttribute("OnFoot"),"dazed",player:GetAttribute("Dazed")~=nil)_G.NYDDoorTrace=nil assert(player:GetAttribute("OnFoot")==true and pulling,"nobody pulled me out")
player:SetAttribute("Wanted",0)player:SetAttribute("Dazed",nil)player:SetAttribute("Pulling",nil)
table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash,pr.life=cash0,life0 player:SetAttribute("OnFoot",false)frames(4)report("PEOPLE146 PASS")
end)
guard("party151",function() 
local V=Vector3.new local X=R.origin local pr=H.profile[me]local S=H.atelier.party local K=G.party assert(S,"no party on the server")assert(K,"no party here")local T=module("Party")local shot,pics=shooter()_G.NYDVIEW=Vector2.new(844,390)
local cash0,life0=pr.cash,pr.life pr.life=table.clone(pr.life)pr.life.help=0 for _,k in ipairs({"InApartment","InParking","InStore","Peace","Room","Down"})do player:SetAttribute(k,nil)end player:SetAttribute("Wanted",0)flow.enabled=false S.next=1e9 S.close()
local bad={}local function ok(c_,w)if not c_ then bad[#bad+1]=w end return c_ end
local function stroll(t)local t1=os.clock()repeat if street.on then local r=player.Character and player.Character:FindFirstChild("HumanoidRootPart")if r then camera.CFrame=CFrame.lookAt(r.Position+V(5,5,12),r.Position)end end frames(1)K.tick(1/30)task.wait()until os.clock()-t1>t end
local bag2=Instance.new("Folder")bag2.Name="Mate151"bag2.Parent=workspace local Players=REAL:GetService("Players")local gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="Mate151R15"gch.Parent=workspace
local mate=proxy(bag2,{UserId=777011,Name="Mate",DisplayName="Вася",Character=gch,Parent=Players,IsA=function(_,c)return c=="Player"or c=="Instance"end})guestTestPlayers[#guestTestPlayers+1]=mate guestTestOutbox[mate]={}H.profile[mate]={cash=0,owned={studio=true},life={help=0},gear={},ammo={},rev=0}mate:SetAttribute("OnFoot",true)
for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end local h=gch:FindFirstChildOfClass("Humanoid")local gr=gch.HumanoidRootPart
onFoot(V(X-640,3.2,1500))player:SetAttribute("OnFoot",true)stroll(.5)local mh=player.Character.Humanoid local mr=player.Character.HumanoidRootPart gch:PivotTo(CFrame.new(X-640,3.2,1900))ok(not S.fall(me,mh),"down with nobody near")gch:PivotTo(CFrame.new(mr.Position+V(12,0,-9)))
player:SetAttribute("Armor",0)mh.Health=60 S.R.damagePlayer(me,mh,20,V())ok(math.abs(mh.Health-40)<1,"a blow "..mh.Health)S.R.damagePlayer(me,mh,90,V())ok(player:GetAttribute("Down")~=nil and mh.Health>=1 and mh.Health<2.5 and mr.Anchored,"not down "..tostring(mh.Health))S.R.damagePlayer(me,mh,90,V())ok(mh.Health>=1,"hit on the ground")
stroll(1.2)report("PARTY151 down",string.format("root %.2f over the ground",mr.Position.Y),"sits",mh.Sit,mh:GetState().Name)ok(mh.Sit,"does not sit")shot("down")
local q=mr:FindFirstChild("Lift")ok(q~=nil and not q.Enabled,"I see my own button")gch:PivotTo(CFrame.new(mr.Position+V(3,1.6,-3)))prompts[q](mate)stroll(.4)report("PARTY151 up",mh.Health,"anchored",mr.Anchored,"sits",mh.Sit,"he got",H.profile[mate].cash)ok(not player:GetAttribute("Down")and mh.Health>=45 and not mr.Anchored and H.profile[mate].cash==T.THANKS,"not helped up")ok(not S.fall(me,mh),"down again at once")
for _,p in ipairs(player.Character:GetChildren())do if p:IsA("ForceField")then p:Destroy()end end h.Health=100 local G_=H.atelier.gang G_.last[mate]={p=me,t=os.clock()}ok(not S.fall(mate,h),"waits for his foe")G_.last[mate]=nil gr.Anchored=false gch:PivotTo(CFrame.new(mr.Position+V(4,.2,-4)))ok(S.fall(mate,h),"he does not sit")mate:SetAttribute("Down",workspace:GetServerTimeNow()+14)stroll(.5)local mark=K.on and player.PlayerGui.NYDParty:FindFirstChild("Help")ok(mark~=nil,"no sign over him")shot("help")
S.down[mate].till=0 S.tick(.25)ok(h.Health<=0 and S.down[mate]==nil,"does not go")h.Health=100 for _,p in ipairs(gch:GetDescendants())do if p:IsA("BasePart")then p.Anchored=p.Name=="HumanoidRootPart"end end
if h.Health<=0 then gch:Destroy()gch=Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"),Enum.HumanoidRigType.R15)gch.Name="Mate151R15"gch.Parent=workspace end
pr.cash=0 player:SetAttribute("Wanted",0)gch:PivotTo(CFrame.new(X-640,3.2,1900))local at=mr.Position local k=S.call(V(at.X+16,.36,at.Z-10))stroll(.8)ok(k and K.case()and not K.mine(),"no case here")local a1,a2=K.goal(mr.Position)report("PARTY151 line",a1,a2)shot("case")local pins={}K.pins(pins)ok(pins[1]and pins[1].key=="case","not on the map")
onFoot(V(at.X+16,3.4,at.Z-10))stroll(.2)mr=player.Character.HumanoidRootPart S.tick(.25)S.tick(.25)stroll(.5)ok(k.p==me and K.mine(),"not taken")a1,a2=K.goal(mr.Position)report("PARTY151 mine",a1,a2,"stars",player:GetAttribute("Wanted"))shot("mine")
for i=1,4 do k.beat=0 if i>1 then player.Character:PivotTo(CFrame.new(at.X+16,3.4,at.Z-10-i*30))end S.tick(.25)end stroll(.2)report("PARTY151 paid",pr.cash,"still",K.still)ok(pr.cash==3*T.CASE.rate*T.CASE.each,"paid "..pr.cash)
k.safe=0 gch:PivotTo(player.Character:GetPivot()*CFrame.new(4,0,0))for _=1,8 do S.tick(.25)end stroll(.1)ok(k.p==me and(player:GetAttribute("Grabbed")or 0)>.5,"nobody pulls "..tostring(player:GetAttribute("Grabbed")))a1,a2=K.goal(mr.Position)report("PARTY151 pulled",a1,a2)for _=1,6 do S.tick(.25)end ok(k.p==mate,"not taken away")stroll(.3)a1,a2=K.goal(mr.Position)report("PARTY151 his",a1,a2)shot("his")
k.held=T.CASE.time-.1 local c0=H.profile[mate].cash S.tick(.25)ok(S.case==nil and H.profile[mate].cash==c0+T.CASE.win,"not kept")stroll(.2)ok(K.case()==nil and not workspace:FindFirstChild("NYDCase",true),"the case stays")
S.call(V(at.X,.36,at.Z))S.take(me)S.lose(me)ok(S.case and S.case.p==nil and math.abs(S.case.at.Y)<2,"lost "..tostring(S.case and S.case.at))S.close()
player:SetAttribute("Wanted",0)mate:SetAttribute("OnFoot",false)mate:SetAttribute("NoCar",false)player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)index=1 spawn()place({x=X-640+13,y=0,z=1700,yaw=0})stroll(.6)pr.cash=0
local function there(p,x,z)for _,f in ipairs(handlers.Drivers)do f(p,x,0,z,0,0,1,1,0)end p:SetAttribute("CarPos",V(x,0,z))end there(me,v.x,v.z)mate:SetAttribute("CarPos",V(v.x+13,0,v.z))
local net=remote("Drivers")for _=1,60 do net.OnClientEvent:Fire(mate.UserId,v.x+13,0,v.z,0,0,1,0x9A1C1C,0)stroll(.05)if K.beside()then break end end ok(K.beside()==mate or K.beside()~=nil,"no driver beside")for _=1,30 do net.OnClientEvent:Fire(mate.UserId,v.x+13,0,v.z,0,0,1,0x9A1C1C,0)stroll(.06)end local pill=player.PlayerGui.NYDParty:FindFirstChild("Race")ok(pill and pill.Visible,"no button")if pill then report("PARTY151 button",pill.A.Text,pill.B.Text)end shot("ask")
local r=S.offer(me)ok(r~=nil and r.asked==1,"no offer")if r then
S.join(mate,r)ok(r.n==2,"two of them")r.ask=0 S.tick(.25)stroll(.3)local rc=K.race()ok(rc~=nil and r.go~=nil,"no start")a1,a2=K.goal(V(v.x,0,v.z))report("PARTY151 race",a1,a2,"goal",math.floor(r.goal.X-X),math.floor(r.goal.Z),"far",math.floor((r.goal-r.at).Magnitude))S.tick(.25)ok(S.races[1]==r,"called off")
place({x=r.goal.X-math.sin(r.yaw)*70,y=0,z=r.goal.Z-math.cos(r.yaw)*70,yaw=math.atan2(math.sin(r.yaw),-math.cos(r.yaw))})there(me,v.x,v.z)r.go=0 for _,o in pairs(r.who)do o.at=V()end stroll(.8)shot("finish")ok(workspace:FindFirstChild("NYDFinish",true)~=nil,"no finish")
there(me,r.goal.X,r.goal.Z)r.go=os.clock()-60 S.tick(.25)stroll(.3)report("PARTY151 first",pr.cash,player:GetAttribute("Race"))ok(pr.cash>=T.RACE.win and player:GetAttribute("Race")==nil,"first is paid "..pr.cash)mate:SetAttribute("CarPos",r.goal)local c1=H.profile[mate].cash S.tick(.25)ok(H.profile[mate].cash==c1+T.RACE.rest and#S.races==0,"second")end
local seen={}place({x=X-3300,y=0,z=1850,yaw=1.57})for _,q_ in ipairs({{-3300,1850},{-3600,1475},{-3900,1100},{-4090,1700}})do place({x=X+q_[1],y=0,z=q_[2],yaw=1.57})for _=1,60 do frames(1)end local n=0 for _,m in ipairs(workspace:GetDescendants())do if m:IsA("Humanoid")and m.Parent and m.Parent:FindFirstChild("HumanoidRootPart")and m.Parent~=gch then local p=m.Parent.HumanoidRootPart.Position if(p-V(v.x,p.Y,v.z)).Magnitude<260 and p.Y>-3 and p.Y<9 then n+=1 end end end seen[#seen+1]=n end report("PARTY151 walkers in REDWATER",table.concat(seen," "))ok(seen[1]+seen[2]+seen[3]+seen[4]>=8,"nobody walks there")stroll(.4)shot("redwater")
table.remove(guestTestPlayers,table.find(guestTestPlayers,mate))guestTestOutbox[mate]=nil H.profile[mate]=nil bag2:Destroy()gch:Destroy()pr.cash,pr.life=cash0,life0 player:SetAttribute("OnFoot",false)player:SetAttribute("Wanted",0)frames(4)_G.DUMP=table.concat(pics,"\n")report(#bad==0 and "PARTY151 PASS"or "PARTY151 FAIL "..table.concat(bad," | "))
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
-- 1798697331
