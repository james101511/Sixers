/* 把網站的資料整理成 app 要的 JSON。
   執行順序：BRIDGE_ENV → en.js → arena.js → skyline.js → index.html 裡「const PLANS」到「const $=」那段 → 這個檔案。
   網站是唯一的資料來源，app 裡不另外存一份行程。 */
(function(){
const P=PLANS.c;
const text=h=>h.replace(/<[^>]+>/g,"").replace(/&lt;/g,"<").replace(/&gt;/g,">").replace(/&nbsp;/g," ").replace(/&amp;/g,"&");
const T=s=>tr(text(s||"")).trim();
const lead=s=>s.replace(/^\s*[：:]\s*/,"");
const sections=html=>html.split("<h2>").slice(1).map(s=>{
  const end=s.indexOf("</h2>"),body=s.slice(end+5);
  return {title:T(s.slice(0,end)),
    fares:[...body.matchAll(/<div style="--c:var\(--(\w+)\)"><b>(.*?)<\/b><strong>(.*?)<\/strong><p>(.*?)<\/p><\/div>/g)].map(m=>({city:m[1],name:T(m[2]),price:T(m[3]),note:T(m[4])})),
    items:[...body.matchAll(/<li>(?:<b>(.*?)<\/b>)?(.*?)<\/li>/g)].map(m=>({lead:T(m[1]),text:lead(T(m[2]))}))};
});
const build=lang=>{
  LANG=lang;
  const at=P.transport.indexOf("<h2>出發前確認</h2>");
  const stop=s=>({code:s[0],place:T(s[1]),time:s[2],date:s[3],weekday:T(s[4])});
  return {
    title:T("美東七六人追球之旅"),intro:T(META.c.d),
    route:P.play.map(p=>p.length===3?{city:p[0],name:T(P.C[p[0]]),label:p[1],nights:p[2]}:{mode:p[0],label:p[1]}),
    games:P.tickets.map(t=>({date:t.d,weekday:T(t.w),awayKey:t.a[0],homeKey:t.h[0],away:T(t.a[0]),home:T(t.h[0]),awayColor:t.a[1],homeColor:t.h[1],
      tip:T(t.t),venue:T(t.n),section:T(t.sec),row:t.row,seat:t.seat||null,price:t.p,tag:T(t.tag),caption:T(t.cap),svg:ARENA(t.ar,t.s,+t.row)})),
    passes:P.flights.map(f=>({kind:T(f.k),carrier:T(f.a),color:f.c,mode:f.m,from:stop(f.f),to:stop(f.t),duration:f.u,note:T(f.n)})),
    days:P.D.map(x=>({n:x.n,date:x.d,weekday:T("週"+x.w),city:x.c,cityName:T(P.C[x.c]),title:T(x.t),summary:T(x.m),stay:T(x.s),game:!!x.g,
      items:x.i.map(i=>({time:i[0],key:i[1],title:T(i[1]).replace(/\s*🏀/gu,"").replace(/^NBA\s*[：:]\s*/,""),text:T(i[2]),game:i[1].includes("NBA"),friend:i[1].startsWith("（朋友）")}))})),
    stays:P.stay.map(a=>({city:a[0],name:T(a[1]),dates:T(a[2]),text:T(a[3])})),
    weather:P.wx.map(a=>{const t=T(a[2]),m=t.match(/(-?\d+)\s*(?:~|–|to)\s*(-?\d+)\s*°C/);
      const d=m?t.slice(m.index+m[0].length).replace(/^[\s，,;；.。]+/,""):t;
      return {city:a[0],name:T(a[1]),low:m?+m[1]:null,high:m?+m[2]:null,text:d.charAt(0).toUpperCase()+d.slice(1)}}),
    wear:T("羽絨外套、保暖內層、手套與防滑鞋。"),
    legs:P.info.map(c=>({mode:c.icon==="✈"?"fly":"train",title:T(c.title),time:T(c.time),text:T(c.sub)})),
    costs:COST.c.map(x=>({category:T(x[0]),title:T(x[1]),detail:T(x[2].split("<br>")[0]),link:(x[2].match(/href='([^']+)'/)||[])[1]||null,
      currency:x[3],amount:x[4],status:T(x[5]),state:x[5]==="已收款"?"paid":/收款|扣款/.test(x[5])?"due":"own"})),
    todos:TODO.map(g=>({title:T(g[0]),items:g[1].map(t=>({id:t[0],title:T(t[1]),text:T(t[2]),due:t[3]||null}))})),
    transport:sections(P.transport.slice(0,at)),
    notes:sections(P.transport.slice(at))
  };
};
return JSON.stringify({zh:build("zh"),en:build("en"),skylines:Object.fromEntries(Object.keys(P.C).map(c=>[c,SKYLINE(c)]))});
})()
