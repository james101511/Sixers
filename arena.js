/* 球場座位示意圖：俯視圖（逐排畫座位）＋ United Center 的側面剖面。沒按比例。
   ARENA(球場, 我們的區, 我們的排) → SVG 字串；顏色由 .seat 的 CSS 決定 */
window.ARENA=(()=>{
const TAU=Math.PI*2,CX=210,CY=130,M=1440,n1=v=>v.toFixed(1);
const t_=s=>window.TR?window.TR(s):s;
/* 圓角矩形般的看台輪廓，依弧長平均分區 */
const P=(t,a,b)=>{const c=Math.cos(t),s=Math.sin(t);return[CX+a*Math.sign(c)*Math.sqrt(Math.abs(c)),CY+b*Math.sign(s)*Math.sqrt(Math.abs(s))]};
/* 四個軸點附近弧長變化很快，取樣要更密，否則正中央會出現縫 */
const W=i=>{const q=Math.floor(i/(M/4)),u=i/(M/4)-q,a=u*u;return(q+a/(a+(1-u)*(1-u)))*TAU/4};
const L=[0];for(let i=1;i<=M;i++){const p=P(W(i-1),132,82),q=P(W(i),132,82);L.push(L[i-1]+Math.hypot(q[0]-p[0],q[1]-p[1]))}
const tot=L[M];
const th=f=>{f=((f%1)+1)%1*tot;let lo=0,hi=M;while(hi-lo>1){const m=(lo+hi)>>1;if(L[m]<f)lo=m;else hi=m}return W(lo+(f-L[lo])/(L[hi]-L[lo]||1))};
const fr=deg=>L[Math.round(deg/360*M)]/tot;
const arc=(fa,fb,a,b,rev)=>{const N=Math.max(3,Math.ceil((fb-fa)*(fb-fa>.5?220:70))),p=[];for(let i=0;i<=N;i++){const q=P(th(fa+(fb-fa)*(rev?N-i:i)/N),a,b);p.push(n1(q[0])+" "+n1(q[1]))}return p.join("L")};
const sec=(fa,fb,[a,b],[c,d])=>`M${arc(fa,fb,c,d)}L${arc(fa,fb,a,b,1)}Z`;
const ring=([a,b],[c,d])=>`M${arc(0,.9999,c,d)}ZM${arc(0,.9999,a,b,1)}Z`;
const mix=([a,b],[c,d],k)=>[a+(c-a)*k,b+(d-b)*k];
const seats=(fa,fb,i,o,n,only)=>{let d="";for(let r=0;r<n;r++){if(only&&r!==only-1)continue;d+="M"+arc(fa,fb,...mix(i,o,(r+.5)/n))}return d};
const path=(c,d,x="")=>`<path class="${c}" d="${d}"${x}/>`;
const text=(c,x,y,s)=>`<text class="${c}" x="${n1(x)}" y="${n1(y)}">${s}</text>`;

/* 標準 NBA 球場，單位是呎：94×50，禁區 16×19，三分線 22／23.75，籃框中心離底線 5.25 */
const U=1.68;
function court(id){
 const X=v=>(CX+v*U).toFixed(2),Y=v=>(CY+v*U).toFixed(2),R=v=>(v*U).toFixed(2);
 const box=(c,x,y,w,h,e="")=>`<rect class="${c}" x="${X(x)}" y="${Y(y)}" width="${R(w)}" height="${R(h)}"${e}/>`;
 let s=box("apron "+id,-50.5,-28.5,101,57,' rx="2.4"')+box("wood",-47,-25,94,50);
 // 木地板：長短交錯的三種色調
 const tone=["","",""];let seed=7;const rnd=()=>(seed=(seed*16807)%2147483647)/2147483647;
 for(let y=-25;y<25;y+=1.25)for(let x=-47;x<47;){const w=Math.min(5+rnd()*9,47-x),k=Math.floor(rnd()*4);if(k<3)tone[k]+=`M${X(x)} ${Y(y)}h${R(w)}v${R(1.25)}h-${R(w)}z`;x+=w}
 tone.forEach((d,k)=>s+=path("plank p"+k,d));
 let wood=`M${X(-47)} ${Y(-25)}H${X(47)}V${Y(25)}H${X(-47)}ZM${X(0)} ${Y(-25)}V${Y(25)}`,wh="",dash="",blk="",hoop="";
 const ex=5.25+Math.sqrt(23.75**2-22**2);
 for(const k of[-1,1]){const x=v=>X(k*(47-v)),sw=k<0?1:0,A=(q,x1,y1)=>`A${R(q)} ${R(q)} 0 0 ${sw} ${x(x1)} ${Y(y1)}`;
  const three=`M${x(0)} ${Y(-22)}H${x(ex)}${A(23.75,ex,22)}H${x(0)}`;
  s+=path("inside",three+"Z")+path("paint "+id,`M${x(0)} ${Y(-8)}H${x(19)}V${Y(8)}H${x(0)}Z`);
  wood+=three+`M${x(19)} ${Y(-6)}${A(6,19,6)}`;
  for(const q of[-1,1])wood+=`M${x(28)} ${Y(25*q)}V${Y(22*q)}`;
  wh+=`M${x(0)} ${Y(-8)}H${x(19)}V${Y(8)}H${x(0)}M${x(4)} ${Y(-4)}H${x(5.25)}${A(4,5.25,4)}H${x(4)}`;
  dash+=`M${x(19)} ${Y(-6)}A${R(6)} ${R(6)} 0 0 ${1-sw} ${x(19)} ${Y(6)}`;
  for(const q of[-1,1])for(const m of[7.5,11,14,17])blk+=`M${x(m)} ${Y(8*q)}V${Y(8.9*q)}`;
  hoop+=`<path class="arm" d="M${x(-1.6)} ${CY}H${x(4)}"/><path class="board" d="M${x(4)} ${Y(-3)}V${Y(3)}"/><path class="neck" d="M${x(4)} ${CY}H${x(4.5)}"/><circle class="rim" cx="${x(5.25)}" cy="${CY}" r="${R(.8)}"/>`}
 return s+path("lw "+id,wood)+path("lw "+id,blk)+path("lp",wh)+path("lp dash",dash)+`<circle class="lw ${id} mid" cx="${CX}" cy="${CY}" r="${R(6)}"/><circle class="lw ${id}" cx="${CX}" cy="${CY}" r="${R(2)}"/>`+hoop}

/* 人物：每段肢體是兩端粗細不同的圓角形，疊起來就有身形。座標以身高 100 為準，腳底 y=0，面向右 */
const limb=(a,ra,b,rb)=>{const dx=b[0]-a[0],dy=b[1]-a[1],d=Math.hypot(dx,dy)||1,t=Math.atan2(dy,dx),q=Math.acos((ra-rb)/d),f=v=>v.toFixed(2);
 const pt=(c,r,g)=>`${f(c[0]+r*Math.cos(g))} ${f(c[1]+r*Math.sin(g))}`;
 return`M${pt(a,ra,t+q)}A${f(ra)} ${f(ra)} 0 1 1 ${pt(a,ra,t-q)}L${pt(b,rb,t-q)}A${f(rb)} ${f(rb)} 0 0 1 ${pt(b,rb,t+q)}Z`};
const POSE={
 shoot:{head:[5,92],neck:[2,82],sh:[0,76],hip:[-2,48],aF:[[3,76],[15,86],[14,103]],aN:[[1,76],[17,83],[19,103]],lF:[[0,47],[9,26],[1,6]],lN:[[-3,47],[1,25],[-9,6]],toe:-5,ball:[19,111]},
 guard:{head:[9,80],neck:[5,71],sh:[2,66],hip:[-7,41],aF:[[3,66],[17,76],[27,92]],aN:[[1,65],[12,52],[27,55]],lF:[[-5,40],[11,28],[8,3]],lN:[[-8,40],[-5,20],[-19,3]],toe:0},
 stand:{head:[1,92],neck:[0,82],sh:[0,77],hip:[0,48],aF:[[2,76],[5,60],[8,46]],aN:[[-1,76],[-5,60],[-1,46]],lF:[[1,47],[4,25],[5,3]],lN:[[-1,47],[-2,25],[-4,3]],toe:0},
 walk:{head:[3,92],neck:[1,82],sh:[0,77],hip:[0,48],aF:[[1,76],[8,61],[16,52]],aN:[[-1,76],[-8,61],[-9,46]],lF:[[1,47],[10,26],[14,3]],lN:[[-1,47],[-2,25],[-13,5]],toe:-3}};
function figure(pose,kit,x,y,h,flip){
 const p=POSE[pose],k=h/100,F=([a,b])=>[a,-b],L2=(a,ra,b,rb)=>limb(F(a),ra,F(b),rb);
 const arm=a=>L2(a[0],4.3,a[1],3.1)+L2(a[1],3.2,a[2],2.1)+L2(a[2],2.3,[a[2][0]+(a[2][0]-a[1][0])*.2,a[2][1]+(a[2][1]-a[1][1])*.2],1.7);
 const leg=l=>L2(l[0],7.2,l[1],4.5)+L2(l[1],4.6,l[2],2.6),shoe=l=>L2([l[2][0]-1,l[2][1]-.6],2.9,[l[2][0]+7,l[2][1]-.8+p.toe],2.1);
 const mid=(a,b,t)=>[a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t],shorts=l=>L2(l[0],7.9,mid(l[0],l[1],.72),6.7);
 const torso=L2(p.sh,8.2,mid(p.sh,p.hip,.72),6.6)+L2(mid(p.sh,p.hip,.6),6.6,p.hip,7.4);
 const g=(c,d)=>`<path class="${c}" d="${d}"/>`;
 return`<g class="man ${kit}" transform="translate(${n1(x)} ${n1(y)}) scale(${(flip?-k:k).toFixed(4)} ${k.toFixed(4)})">`
  +g("sk far",arm(p.aF)+leg(p.lF))+g("so",shoe(p.lF))+g("kt far",shorts(p.lF))
  +g("sk",L2(p.neck,3.2,mid(p.neck,p.head,.6),3.2)+leg(p.lN))+g("so",shoe(p.lN))+g("kt",shorts(p.lN)+torso)
  +`<ellipse class="sk" cx="${p.head[0]}" cy="${-p.head[1]}" rx="5.6" ry="7"/>`+g("hr",`M${p.head[0]-5.9} ${-p.head[1]+1}a5.9 7.6 0 0 1 10.8-4.6c-3 .2-5 1-6 2.6c-.6 1.2-1.2 2.4-2 3.6z`)
  +(kit==="fan"?g("kt",L2(p.aN[0],4.6,p.aN[1],3.6)+L2(p.aN[1],3.6,p.aN[2],2.6)):"")+(kit==="fan"?"":g("sk",arm(p.aN)))
  +(p.ball?`<circle class="ball" cx="${p.ball[0]}" cy="${-p.ball[1]}" r="6.4"/>`:"")+`</g>`}
/* 坐著的觀眾，側面朝左；x,y 是那一階的左緣和踏面 */
const sit=(x,y,k=1)=>{const a=(u,v)=>`${(x+u*k).toFixed(2)} ${(y+v*k).toFixed(2)}`;
 return`M${a(3.5,-5.1)}C${a(4.9,-5.4)} ${a(5.4,-3.8)} ${a(5.2,-1.1)}C${a(5,-.7)} ${a(3.3,-.9)} ${a(2.4,-1)}L${a(2.1,0)}L${a(.7,0)}L${a(1.1,-2)}C${a(1.4,-2.5)} ${a(2.4,-2.4)} ${a(3.1,-2.4)}C${a(2.8,-3.5)} ${a(2.8,-4.8)} ${a(3.5,-5.1)}Z`
 +`M${a(2.75,-6.5)}A${1.08*k} ${1.25*k} 0 1 1 ${a(4.9,-6.5)}A${1.08*k} ${1.25*k} 0 1 1 ${a(2.75,-6.5)}Z`};

function plan(a,hl,row){
 const uc=a==="uc",n=uc?22:24,f0=fr(uc?270:90),dir=uc?1:-1,off=uc?.5:0,g=.1/n;
 const cen=k=>f0+dir*(k+off)/n,rng=(k0,k1)=>{const x=cen(k0),y=cen(k1);return dir>0?[x,y]:[y,x]};
 const A=[104,61],B=[165,104],R=uc?19:22;
 const T2=uc?[[175,112],[193,124]]:[[187,121],[217,140]],T3=[[202,130],[237,149]];
 const club=[[168.5,107],[180,115]],out=uc?[243,153]:[223,144];
 let s=path("shell",`M${arc(0,.9999,...out)}Z`);
 const upper=(c,[i,o],m,rows)=>{let base="",st="";for(let k=0;k<m;k++){const x=f0+k/m+.0022,y=f0+(k+1)/m-.0022;base+=sec(x,y,i,o);st+=seats(x+.0012,y-.0012,i,o,rows)}s+=path("slab",ring(i,o),' fill-rule="evenodd"')+path("bed "+c,base)+path("row "+c,st)};
 if(uc)upper("t3",T3,34,17);
 upper("t2",T2,uc?34:26,uc?8:15);
 // 兩層之間的包廂
 if(uc){let d="";for(let k=0;k<68;k++)d+=sec(f0+k/68+.0016,f0+(k+1)/68-.0016,[194.6,125.2],[199.8,128.6]);s+=path("suite",d)}
 s+=path("slab",ring(A,B),' fill-rule="evenodd"');
 let bed="",st="",lab="",me="";
 for(let k=0;k<n;k++){const id=String(101+k),[x,y]=rng(k-.5,k+.5),on=id===hl;
  const q=P(th(cen(k)),...mix(A,B,on?.8:.6));
  if(on)me+=path("bed us",sec(x+g,y-g,A,B))+path("row us",seats(x+g*1.6,y-g*1.6,A,B,R));else{bed+=sec(x+g,y-g,A,B);st+=seats(x+g*1.6,y-g*1.6,A,B,R)}
  lab+=text(on?"num us":"num",q[0],q[1]+4,id);
  if(on)me+=path("row mine",seats(x+g*1.6,y-g*1.6,A,B,R,row))}
 s+=path("bed t1",bed)+path("row t1",st);
 let dot=null;
 const kIn=+hl-101;
 if(!uc){let b="",r="";[rng(-3.5,3.5),rng(8.5,15.5)].forEach(([x,y])=>{const w=(y-x)/7;for(let i=0;i<7;i++){b+=sec(x+w*i+.0014,x+w*(i+1)-.0014,...club);r+=seats(x+w*i+.0026,x+w*(i+1)-.0026,...club,5)}});s+=path("bed tc",b)+path("row tc",r);
  if(hl==="CB3"){const[x,y]=rng(1.5,2.5);me=path("bed us",sec(x+.0014,y-.0014,...club))+path("row us",seats(x+.0026,y-.0026,...club,5));dot=P(th(cen(2)),...mix(...club,.6))}}
 if(!dot)dot=P(th(cen(kIn)),...mix(A,B,(row-.5)/R));
 s+=court(uc?"chi":"phi")+me;
 // 視線到中圈，和我們的位置
 const sk=6*U/Math.hypot(dot[0]-CX,dot[1]-CY);
 s+=path("sight",`M${n1(dot[0])} ${n1(dot[1])}L${n1(CX+(dot[0]-CX)*sk)} ${n1(CY+(dot[1]-CY)*sk)}`)+lab+`<circle class="halo" cx="${n1(dot[0])}" cy="${n1(dot[1])}" r="8"/><circle class="dot" cx="${n1(dot[0])}" cy="${n1(dot[1])}" r="4.4"/>`;
 if(hl==="CB3")s+=`<rect class="tagbg" x="${n1(dot[0]+11)}" y="${n1(dot[1]-1)}" width="27" height="18" rx="9"/>`+text("num us",dot[0]+24.5,dot[1]+12.4,"C3");
 const lg=uc?[["t1",t_("下層")+" 101–122"],["t2",t_("二樓")+" 201–234"],["t3",t_("三樓")+" 301–334"]]:[["t1",t_("下層")],["tc","Club"],["t2",t_("二樓")]];
 const x0=uc?-32:-12,w=uc?484:444,yb=uc?304:293;
 lg.forEach(([c,t],i)=>{const step=uc?w/3:86,x=uc?x0+8+i*step:CX-120+i*step;s+=`<rect class="key ${c}" x="${n1(x)}" y="${yb-10}" width="13" height="11" rx="3"/>`+text("lg",x+18,yb,t)});
 return`<svg class="plan" viewBox="${x0} ${uc?-26:-18} ${w} ${uc?338:318}" role="img" aria-label="${uc?"United Center":"Xfinity Mobile Arena"} ${hl}">${s}</svg>`}

/* United Center 側面剖面：每一階是一排，座位上是觀眾 */
function side(row){
 const G=178,dx=6;
 const lv=[{x:88,y:G,n:19,dy:2.4,c:"t1",name:t_("下層・約 19 排")},{x:212,y:113,n:8,dy:3.2,c:"t2",name:t_("二樓・8 排")},{x:270,y:73,n:17,dy:3.4,c:"t3",name:t_("三樓・約 17 排")}];
 // 屋頂桁架與外牆
 const ry=(x,o=0)=>n1(o-Math.cos(x/384*Math.PI/2)*13);
 let tr="";for(let x=0;x<384;x+=24)tr+=`M${x} ${ry(x)}L${x+12} ${ry(x+12,8)}L${x+24} ${ry(x+24)}`;
 const roof=o=>{let d="";for(let x=0;x<=384;x+=12)d+=(x?"L":"M")+x+" "+ry(x,o);return d};
 let s=path("truss",tr)+path("roof",roof(0))+path("truss",roof(8))+path("roof",`M384 0V${G}`);
 // 懸吊計分板（左緣是球場中線）
 s+=path("truss",`M6 -5V40M30 -5V40`)+`<rect class="board2" x="-2" y="38" width="40" height="22" rx="2"/><rect class="screen" x="2" y="41.5" width="32" height="12" rx="1"/>`+path("screenl","M6 57h24");
 // 看台後方的樓層：走道、包廂、柱子
 s+=path("room",`M202 ${G}V126L258 96L268 78L374 18H384V${G}Z`)+path("slabl",`M202 136H384M262 100H384`)+path("col",`M236 136V${G}M290 100V${G}M344 100V${G}`)
  +`<rect class="suite" x="264" y="82" width="22" height="17" rx="1"/><rect class="suite" x="290" y="82" width="16" height="17" rx="1"/>`+path("door",`M246 ${G}v-20h12v20zM304 ${G}v-20h12v20zM356 ${G}v-20h12v20zM306 136v-18h12v18zM358 136v-18h12v18z`)
  +[["walk",222,G,0],["stand",272,G,0],["stand",279,G,1],["walk",334,G,1],["stand",268,135,0],["walk",278,135,1],["stand",332,135,1]].map(([q,x,y,f])=>figure(q,"fan",x,y,12.5,f)).join("");
 let sx,sy;
 lv.forEach((l,li)=>{let top=`M${l.x} ${n1(l.y)}`,ch="";const pp=["","",""];
  for(let i=0;i<l.n;i++){const x=l.x+i*dx,y=l.y-(i+1)*l.dy;top+=`L${x} ${n1(y)}L${x+dx} ${n1(y)}`;
   const mine=li===0&&i===row-1;if(mine){sx=x+2.6;sy=y;continue}
   ch+=`M${n1(x+5.7)} ${n1(y-3.4)}V${n1(y-.6)}`;pp[(i*7+li*2+(i>>2))%3]+=sit(x,y,.97+((i*5+li)%4)*.03)}
  const xe=l.x+l.n*dx,ye=l.y-l.n*l.dy;
  s+=path("deck "+l.c,top+(li?`L${xe} ${n1(ye+9)}L${l.x+4} ${n1(l.y+8)}L${l.x} ${n1(l.y+8)}Z`:`L${xe} ${G}Z`))+path("chair "+l.c,ch)+pp.map((d,k)=>path("fan f"+k,d)).join("")+l.name.split(/\s*[・·]\s*/).map((v,k)=>text("lv",l.x+l.n*dx/2,G+17+k*15,v)).join("")});
 // 球場、籃架（正面看過去）和兩名球員
 s+=path("hpost",`M15.4 ${G}V126h5.2V${G}Z`)+`<rect class="hbase" x="9" y="${G-9}" width="18" height="9" rx="1.5"/><rect class="hglass" x="2" y="110" width="32" height="20" rx="1"/><rect class="hsq" x="12.5" y="117.5" width="11" height="8.5"/>`
  +path("hnet",`M12.8 128.5l1.7 8M16.2 128.5l-1.7 8M16.2 128.5l1.8 8M19.8 128.5l-1.8 8M19.8 128.5l1.7 8M23.2 128.5l-1.7 8M13.6 132.5h8.8`)+path("hrim","M12.4 128.2H23.6")
  +`<rect class="wood" x="-4" y="${G}" width="86" height="4"/>`+path("lines2",`M-4 ${G}H82`)
  +`<ellipse class="shade" cx="65" cy="${G+.4}" rx="8" ry="1"/><ellipse class="shade" cx="41" cy="${G+.4}" rx="9" ry="1"/>`
  +figure("guard","net",41,G,34)+figure("shoot","bull",66,G-3.5,34,1)+text("lv",38,G+17,t_("球場"));
 // 我們
 s+=path("sight",`M${n1(sx-1)} ${n1(sy-7)}L76 ${G-22}`)+path("medeck",`M${n1(sx-2.6)} ${n1(sy)}h6`)+path("fan me",sit(sx-3.2,sy,1.25));
 const lab=`${t_("我們")} Row ${row}`;
 s+=path("lead",`M${n1(sx+.3)} ${n1(sy-10)}V${n1(sy-32)}`)+`<rect class="tagbg" x="${n1(sx-44)}" y="${n1(sy-52)}" width="88" height="20" rx="10"/>`+text("num us",sx,sy-37.6,lab);
 return`<svg class="side" viewBox="-4 -17 392 232" role="img" aria-label="${t_("側面剖面圖")}">${s}</svg>`}
return(a,hl,row)=>plan(a,hl,row)+(a==="uc"?side(row):"");
})();
