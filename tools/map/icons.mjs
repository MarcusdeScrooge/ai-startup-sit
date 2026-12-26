import {createRequire} from 'module'; import {execSync} from 'child_process'; import fs from 'fs'
const G=execSync('npm root -g').toString().trim(); const rq=createRequire(G+'/'); const React=rq('react'),{renderToStaticMarkup:rs}=rq('react-dom/server'),sharp=rq('sharp')
const fa=rq('react-icons/fa6'),gi=rq('react-icons/gi'),md=rq('react-icons/md')
const want=[['home',fa.FaHouse],['dealer',fa.FaCar],['arms',gi.GiPistolGun],['style',fa.FaShirt],['bank',fa.FaBuildingColumns],['market',fa.FaBasketShopping],['coffee',fa.FaMugHot],['burger',fa.FaBurger],
['gems',fa.FaGem],['pharmacy',fa.FaPills],['fuel',fa.FaGasPump],['bakery',fa.FaBreadSlice],['shop',fa.FaWrench],['fence',fa.FaKey],['race',fa.FaFlagCheckered],['radar',fa.FaGaugeHigh],
['drift',gi.GiCarWheel],['jump',gi.GiParachute],['fish',fa.FaFish],['taxi',fa.FaTaxi],['parcel',fa.FaBox],['airport',fa.FaPlane],['heli',fa.FaHelicopter],['frame',fa.FaImage],
['patrol',fa.FaShieldHalved],['guest',fa.FaDoorOpen],['cash',fa.FaTruck],['hide',fa.FaEyeSlash],['heist',gi.GiDominoMask],['market2',gi.GiDaemonSkull||fa.FaSkull],['mark',fa.FaLocationDot],['mycar',fa.FaCarSide],
['friend',fa.FaUser],['star',fa.FaStar],['police',gi.GiPoliceBadge],['eye',fa.FaEye],['eyeoff',fa.FaEyeSlash],['plus',fa.FaPlus],['minus',fa.FaMinus],['locate',fa.FaLocationCrosshairs],
['close',fa.FaXmark],['gear',fa.FaGear],['route',fa.FaRoute],['skull',fa.FaSkull],['laptop',fa.FaLaptopCode],['drill',gi.GiDrill],['bag',fa.FaSackDollar],['users',fa.FaUserGroup],
['lock',fa.FaLock],['unlock',fa.FaLockOpen],['bomb',fa.FaBomb],['mask',gi.GiBalaclava||gi.GiRobberMask],['van',fa.FaVanShuttle],['phone',fa.FaMobileScreen],['bolt',fa.FaBolt],['clock',fa.FaClock],
['check',fa.FaCheck],['cart',fa.FaCartShopping],['chevron',fa.FaChevronRight],['down',fa.FaChevronDown],['list',fa.FaList],['yacht',fa.FaAnchor],['camera',fa.FaVideo],['info',fa.FaCircleInfo]]
const C=128,N=8,comp=[],names=[]
for(let i=0;i<want.length;i++){const [n,I]=want[i]; if(!I){console.log('MISSING',n);process.exit(1)}
 let svg=rs(React.createElement(I,{size:512,color:'#ffffff'})); if(!svg.includes('xmlns='))svg=svg.replace('<svg','<svg xmlns="http://www.w3.org/2000/svg"')
 svg=svg.replace(/stroke="currentColor"/g,'').replace(/fill="currentColor"/g,'fill="#ffffff"').replace(/style="[^"]*"/,'')
 const b=await sharp(Buffer.from(svg)).resize(96,96,{fit:'contain',background:{r:255,g:255,b:255,alpha:0}}).png().toBuffer()
 comp.push({input:b,left:(i%N)*C+16,top:Math.floor(i/N)*C+16}); names.push(n)}
await sharp({create:{width:1024,height:1024,channels:4,background:{r:255,g:255,b:255,alpha:0}}}).composite(comp).png().toFile('icons_raw.png')
fs.writeFileSync('names.txt',names.join(' '))
