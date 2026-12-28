// 用和 app 一樣的步驟讀網站資料，檢查資料完整、英文沒有漏翻。用法：node iOS/Tools/check-data.mjs
import fs from "node:fs";import vm from "node:vm";
const root=new URL("../../",import.meta.url),rd=p=>fs.readFileSync(new URL(p,root),"utf8");
const html=rd("index.html"),a=html.indexOf("const PLANS={"),b=html.indexOf("const $=id",a);
if(a<0||b<0)throw Error("找不到資料段落的標記");
const ctx=vm.createContext({});
vm.runInContext('var window=this,navigator={language:"zh"},location={search:""};',ctx);
for(const s of [rd("en.js"),rd("arena.js"),rd("skyline.js"),html.slice(a,b)])vm.runInContext(s,ctx);
const out=JSON.parse(vm.runInContext(rd("iOS/App/bridge.js"),ctx));
let bad=0;
const walk=(v,p)=>{if(typeof v==="string"){if(/[\u3000-\u9fff\uff00-\uffef]/.test(v)&&!/(\.key|Key)$/.test(p)){bad++;console.log("未翻譯",p,v.slice(0,90))}}else if(v&&typeof v==="object")for(const k in v)walk(v[k],p+"."+k)};
walk(out.en,"en");
const z=out.zh;
console.log(`天數 ${z.days.length}　行程 ${z.days.flatMap(d=>d.items).length}　球賽 ${z.games.length}　票卡 ${z.passes.length}　清單 ${z.todos.flatMap(t=>t.items).length}　花費 ${z.costs.length}　交通 ${z.transport.map(s=>s.items.length)}　須知 ${z.notes.map(s=>s.items.length)}　車資 ${z.transport.flatMap(s=>s.fares).length}`);
console.log(bad?`有 ${bad} 處未翻譯`:"英文完整");process.exit(bad?1:0);
