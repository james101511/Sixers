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
const arc=(fa,fb,a,b,rev)=>{const N=Math.max(3,Math.ceil((fb-fa)*70)),p=[];for(let i=0;i<=N;i++){const q=P(th(fa+(fb-fa)*(rev?N-i:i)/N),a,b);p.push(n1(q[0])+" "+n1(q[1]))}return p.join("L")};
const sec=(fa,fb,[a,b],[c,d])=>`M${arc(fa,fb,c,d)}L${arc(fa,fb,a,b,1)}Z`;
const ring=([a,b],[c,d])=>`M${arc(0,.9999,c,d)}ZM${arc(0,.9999,a,b,1)}Z`;
const mix=([a,b],[c,d],k)=>[a+(c-a)*k,b+(d-b)*k];
const seats=(fa,fb,i,o,n,only)=>{let d="";for(let r=0;r<n;r++){if(only&&r!==only-1)continue;d+="M"+arc(fa,fb,...mix(i,o,(r+.5)/n))}return d};
const path=(c,d,x="")=>`<path class="${c}" d="${d}"${x}/>`;
const text=(c,x,y,s)=>`<text class="${c}" x="${n1(x)}" y="${n1(y)}">${s}</text>`;

/* 標準 NBA 球場 94×50 呎 */
function court(id){
 const u=1.49,W=47*u,H=25*u,X=v=>n1(CX+v*u),Y=v=>n1(CY+v*u);
 let s=`<rect class="floor" x="${CX-W-13}" y="${CY-H-10}" width="${2*W+26}" height="${2*H+20}" rx="5"/><rect class="apron ${id}" x="${CX-W-5}" y="${CY-H-5}" width="${2*W+10}" height="${2*H+10}" rx="2"/><rect class="wood" x="${n1(CX-W)}" y="${n1(CY-H)}" width="${n1(2*W)}" height="${n1(2*H)}"/>`;
 let pl="";for(let i=1;i<20;i++)pl+=`M${X(-47)} ${Y(-25+i*2.5)}H${X(47)}`;s+=path("plank",pl);
 let ln=`M${X(-47)} ${Y(-25)}H${X(47)}V${Y(25)}H${X(-47)}ZM${X(0)} ${Y(-25)}V${Y(25)}`,hoop="";
 for(const k of[-1,1]){const x=v=>X(k*(47-v)),sw=k<0?1:0;
  s+=path("paint "+id,`M${x(0)} ${Y(-8)}H${x(19)}V${Y(8)}H${x(0)}Z`);
  ln+=`M${x(0)} ${Y(-8)}H${x(19)}V${Y(8)}H${x(0)}M${x(19)} ${Y(-6)}A${n1(6*u)} ${n1(6*u)} 0 0 ${sw} ${x(19)} ${Y(6)}M${x(0)} ${Y(-22)}H${x(14)}A${n1(23.75*u)} ${n1(23.75*u)} 0 0 ${sw} ${x(14)} ${Y(22)}H${x(0)}M${x(5.25)} ${Y(-4)}A${n1(4*u)} ${n1(4*u)} 0 0 ${sw} ${x(5.25)} ${Y(4)}`;
  hoop+=`<path class="board" d="M${x(4)} ${Y(-3)}V${Y(3)}"/><circle class="rim" cx="${x(5.6)}" cy="${CY}" r="1.5"/>`}
 return s+path("lines",ln)+`<circle class="mid-c ${id}" cx="${CX}" cy="${CY}" r="${n1(6*u)}"/>`+hoop}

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
 // 視線到球場中央，和我們的位置
 s+=path("sight",`M${n1(dot[0])} ${n1(dot[1])}L${CX} ${CY}`)+lab+`<circle class="halo" cx="${n1(dot[0])}" cy="${n1(dot[1])}" r="8"/><circle class="dot" cx="${n1(dot[0])}" cy="${n1(dot[1])}" r="4.4"/>`;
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
 let tr="";for(let i=0;i<16;i++){const x=i*24,y=v=>n1(8-Math.sin(Math.min(v,384)/384*Math.PI/2+Math.PI/2)*20+2);tr+=`M${x} ${y(x)}L${x+12} ${n1(+y(x+12)+10)}L${x+24} ${y(x+24)}`}
 const roof=(o)=>{let d="";for(let x=0;x<=384;x+=12)d+=(x?"L":"M")+x+" "+n1(10+o-Math.cos(x/384*Math.PI/2)*20);return d};
 let s=path("truss",tr)+path("roof",roof(0))+path("truss",roof(10))+path("roof",`M384 10V${G}`);
 // 懸吊計分板（左緣是球場中線）
 s+=path("truss",`M6 0V40M30 0V40`)+`<rect class="board2" x="-2" y="38" width="40" height="22" rx="2"/><rect class="screen" x="2" y="41.5" width="32" height="12" rx="1"/>`+path("screenl","M6 57h24");
 // 看台後方的樓層：走道、包廂、柱子
 s+=path("room",`M202 ${G}V126L258 96L268 78L374 18H384V${G}Z`)+path("slabl",`M202 136H384M262 100H384`)+path("col",`M236 136V${G}M290 100V${G}M344 100V${G}`)
  +`<rect class="suite" x="264" y="82" width="22" height="17" rx="1"/><rect class="suite" x="290" y="82" width="16" height="17" rx="1"/>`+path("door",`M246 ${G}v-20h12v20zM304 ${G}v-20h12v20zM356 ${G}v-20h12v20zM306 136v-18h12v18zM358 136v-18h12v18z`)
  +path("body",`M270 129v3M277 129v3M334 129v3M220 171v3M274 171v3M328 171v3M335 171v3`)+path("head",`M270 125.6v.01M277 125.6v.01M334 125.6v.01M220 167.6v.01M274 167.6v.01M328 167.6v.01M335 167.6v.01`);
 let sx,sy;
 lv.forEach((l,li)=>{let top=`M${l.x} ${n1(l.y)}`,sh="",pp="",ch="";
  for(let i=0;i<l.n;i++){const x=l.x+i*dx,y=l.y-(i+1)*l.dy;top+=`L${x} ${n1(y)}L${x+dx} ${n1(y)}`;
   const mine=li===0&&i===row-1;if(mine){sx=x+2.6;sy=y;continue}
   ch+=`M${n1(x+4.6)} ${n1(y-3.4)}V${n1(y-1.4)}H${n1(x+1.8)}V${n1(y)}`;pp+=`M${n1(x+2.9)} ${n1(y-4.7)}v.01`;sh+=`M${n1(x+3)} ${n1(y-3.4)}v1.6`}
  const xe=l.x+l.n*dx,ye=l.y-l.n*l.dy;
  s+=path("deck "+l.c,top+(li?`L${xe} ${n1(ye+9)}L${l.x+4} ${n1(l.y+8)}L${l.x} ${n1(l.y+8)}Z`:`L${xe} ${G}Z`))+path("chair "+l.c,ch)+path("body "+l.c,sh)+path("head "+l.c,pp)+l.name.split(/\s*[・·]\s*/).map((v,k)=>text("lv",l.x+l.n*dx/2,G+17+k*15,v)).join("")});
 // 球場與球員
 s+=`<rect class="wood" x="0" y="${G}" width="80" height="4"/>`+path("lines2",`M0 ${G}H80`)+path("player",`M22 ${G}l2.4-7l2.4 7M24.4 ${G-7}v-7M24.4 ${G-13}l5-4M24.4 ${G-13}l-3.6 4M52 ${G}l2.2-7l2.6 7M54.2 ${G-7}v-7M54.2 ${G-13}l-4.4-3M54.2 ${G-13}l3.4 4.6`)+path("phead",`M24.4 ${G-17}v.01M54.2 ${G-17}v.01`)+`<circle class="ball" cx="31.4" cy="${G-19}" r="2.1"/>`+text("lv",38,G+17,t_("球場"));
 // 我們
 s+=path("sight",`M${sx} ${n1(sy-6)}L24 ${G-8}`)+path("medeck",`M${n1(sx-2.6)} ${n1(sy)}h6`)+path("chair me",`M${n1(sx+2.2)} ${n1(sy-4)}V${n1(sy-1.4)}H${n1(sx-.8)}V${n1(sy)}`)+path("body me",`M${n1(sx+.4)} ${n1(sy-4)}v2`)+path("head me",`M${n1(sx+.3)} ${n1(sy-6.2)}v.01`);
 const lab=`${t_("我們")} Row ${row}`;
 s+=path("lead",`M${n1(sx+.3)} ${n1(sy-10)}V${n1(sy-32)}`)+`<rect class="tagbg" x="${n1(sx-44)}" y="${n1(sy-52)}" width="88" height="20" rx="10"/>`+text("num us",sx,sy-37.6,lab);
 return`<svg class="side" viewBox="-4 -16 392 231" role="img" aria-label="${t_("側面剖面圖")}">${s}</svg>`}
return(a,hl,row)=>plan(a,hl,row)+(a==="uc"?side(row):"");
})();
