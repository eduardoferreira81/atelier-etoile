const DYE_COLORS=[0,0.17,0.33,0.50,0.67,0.83];
const HOME_BOXES={
 wall:{size:[125/680,180/770],center:[592.5/680,310/770],min:[.15,.22],max:[.90,.56]},
 table:{size:[130/680,140/770],center:[315/680,355/770],min:[.12,.31],max:[.88,.74]},
 floor:{size:[520/680,240/770],center:[340/680,615/770],min:[.40,.63],max:[.60,.84]}
};
function homeConstrain(slot,point){
 const b=HOME_BOXES[slot];
 if(!b||!Array.isArray(point)||point.length!==2||!point.every(Number.isFinite))return b?[...b.center]:[0,0];
 return point.map((v,i)=>Math.max(Math.max(b.min[i],b.size[i]/2),Math.min(Math.min(b.max[i],1-b.size[i]/2),v)));
}
class Atelier {
 constructor(data, saved=null) {
  this.data=data; this.catalog=Object.fromEntries(data.catalog.map(x=>[x.id,x]));
  this.s={gems:0,seals:0,ribbons:0,petals:0,blueprints:[],arenaDay:-1,arenaPlays:0,questDay:-1,questWins:0,questClaimed:false,coins:100,energy:30,fabric:0,flowers:0,owned:["rose","lilac","classic","none","palace","empty"],equipped:["rose","lilac","classic","none","palace","empty","none_top","none_bottom","none_outer","none_makeup","none_head","none_hosiery","none_hand"],cleared:[],time:Date.now(),daily:-1,favorites:[],looks:[],dyes:{},activeDyes:{},homeOwned:[],homeLayout:{},homePositions:{},makeupCustom:{},eventProgress:{},storyChoices:{}};
  if(saved && Array.isArray(saved.owned) && Array.isArray(saved.equipped) && [5,6,13,this.data.slots.length].includes(saved.equipped.length)) this.s={...this.s,...saved};
  const defaults=["none_top","none_bottom","none_outer","none_makeup","none_head","none_hosiery","none_hand"];
  const starters=["none_shoes","separates",...defaults,"top_rose","bottom_rose"];
  const extra=data.slots.slice(13).map(s=>s.empty);
  this.s.owned=[...new Set([...this.s.owned,...starters,...extra])];
  const expand=a=>{
   if(!Array.isArray(a)||![5,6,13,data.slots.length].includes(a.length))return a;
   let b=[...a];if(b.length===5)b.push("empty");if(b.length===6)b.push(...defaults);
   if(b.length===13)b.push(...extra);return b;
  };
  if(saved && Array.isArray(saved.equipped) && [5,6,13,this.data.slots.length].includes(saved.equipped.length)){
   this.s.equipped=[...saved.equipped];if(this.s.equipped.length===5)this.s.equipped.push("empty");
   if(this.s.equipped.length===6)this.s.equipped.push(...defaults);
  }
  this.s.equipped=expand(this.s.equipped);
  this.s.separateMemory={top:"top_rose",bottom:"bottom_rose",...(this.s.separateMemory||{})};
  for(const [key,slot] of [["top",6],["bottom",7]])this.s.separateMemory[key]=this.rememberedPiece(key,slot);
  this.rememberSeparates();
  this.s.looks=this.s.looks.map(expand);
  this.s.extraClearedIds=Array.isArray(this.s.extraClearedIds)?this.s.extraClearedIds:[];
  if(saved){
   let ids=Array.isArray(saved.clearedIds)?saved.clearedIds:(Array.isArray(saved.cleared)?saved.cleared:[]).map(i=>data.legacyMissionIds[i]).filter(Boolean);
   this.s.cleared=ids.map(id=>data.missionIds.indexOf(id)).filter(i=>i>=0);
   this.s.extraClearedIds=ids.filter(id=>!data.missionIds.includes(id));
  }
  this.tick();
 }
 exportState(){let s=this.s;return {...s,clearedIds:[...new Set([...s.extraClearedIds,...s.cleared.map(i=>this.data.missionIds[i]).filter(Boolean)])]}}

 chooseStory(i,n){
  if(!this.available(i)||!Number.isInteger(n)||n<0||n>=(this.data.missions[i].choices||[]).length)return false;
  if(!this.s.storyChoices)this.s.storyChoices={};
  this.s.storyChoices[this.data.missionIds[i]]=n;return true;
 }
 makeupFor(id){return structuredClone(this.s.makeupCustom?.[id]||this.catalog[id]?.makeup||{})}
 customizeMakeup(id,m){
  if(!this.s.owned.includes(id)||this.catalog[id]?.cat!==9||!this.catalog[id]?.makeup||!m||
   ![m.lip,m.eye].every(c=>Array.isArray(c)&&c.length===3&&c.every(n=>Number.isFinite(n)&&n>=0&&n<=1))||
   !Number.isFinite(m.strength)||m.strength<0||m.strength>1)return false;
  const unit=n=>Number.isFinite(n)&&n>=0&&n<=1;
  if(m.blush!==undefined&&(!Array.isArray(m.blush)||m.blush.length!==3||!m.blush.every(unit)))return false;
  if(["lip_strength","eye_strength","blush_strength"].some(k=>m[k]!==undefined&&!unit(m[k])))return false;
  if(!this.s.makeupCustom)this.s.makeupCustom={};
  this.s.makeupCustom[id]=structuredClone(m);return true;
 }
 homeApply(id){
  const i=this.data.home.find(x=>x.id===id),s=this.s;
  if(!i)return false;
  if(!Array.isArray(s.homeOwned))s.homeOwned=[];
  if(!s.homeLayout||typeof s.homeLayout!=="object")s.homeLayout={};
  if(!s.homeOwned.includes(id)){if(s.coins<i.price)return false;s.coins-=i.price;s.homeOwned.push(id)}
  s.homeLayout[i.slot]=id;return true;
 }
 homePosition(slot){return homeConstrain(slot,this.s.homePositions?.[slot]||HOME_BOXES[slot]?.center)}
 homeMove(slot,point){
  if(!HOME_BOXES[slot]||!this.s.homeLayout?.[slot]||!Array.isArray(point)||point.length!==2||!point.every(Number.isFinite))return false;
  if(!this.s.homePositions||typeof this.s.homePositions!=="object")this.s.homePositions={};
  this.s.homePositions[slot]=homeConstrain(slot,point);return true;
 }
 homeRemove(slot){if(this.s.homeLayout&&HOME_BOXES[slot]){delete this.s.homeLayout[slot];if(this.s.homePositions)delete this.s.homePositions[slot]}}
 favorite(id){
  if(!this.s.owned.includes(id))return false;
  let f=this.s.favorites;if(f.includes(id))f.splice(f.indexOf(id),1);else f.push(id);return true;
 }
 saveLook(){if(this.s.looks.length>=10)return false;this.s.looks.push([...this.s.equipped]);return true}
 validLook(a){return Array.isArray(a)&&a.length===this.data.slots.length&&a.every((id,c)=>this.s.owned.includes(id)&&this.catalog[id]?.cat===c)}
 loadLook(i){let a=this.s.looks[i];if(!this.validLook(a))return false;this.rememberSeparates();this.s.equipped=[...a];this.rememberSeparates();return true}
 deleteLook(i){if(!Number.isInteger(i)||i<0||i>=this.s.looks.length)return false;this.s.looks.splice(i,1);return true}
 dye(id,n){let s=this.s,i=this.catalog[id],a=s.dyes[id]||[];
  if(!i||!s.owned.includes(id)||![0,1,2,6,7,8].includes(i.cat)||!i.file||!Number.isInteger(n)||n<0||n>=6||a.includes(n)||s.coins<15)return false;
  s.coins-=15;s.dyes[id]=[...a,n];s.activeDyes[id]=n;return true;
 }
 activateDye(id,n){if(n===-1&&this.s.owned.includes(id)){delete this.s.activeDyes[id];return true}
  if(!(this.s.dyes[id]||[]).includes(n))return false;this.s.activeDyes[id]=n;return true}
 hue(id){return (this.catalog[id]?.hue||0)+(DYE_COLORS[this.s.activeDyes[id]]||0)}
 tick(now=Date.now()){
  let s=this.s;
  if(now<s.time || s.energy>=30){s.time=now;return}
  let n=Math.floor((now-s.time)/300000);
  if(n>0){s.energy=Math.min(30,s.energy+n);s.time=s.energy===30?now:s.time+n*300000}
 }
 buy(id){
  let i=this.catalog[id],s=this.s;
  if(!i || i.source!=="shop" || s.owned.includes(id) || s.coins<i.price)return false;
  s.coins-=i.price;s.owned.push(id);return true;
 }
 craft(id){
  let r=this.data.recipes[id],s=this.s;
  if(this.data.economy.blueprints[id] && !s.blueprints.includes(id))return false;
  if(!r || s.owned.includes(id) || s.coins<r.coins || s.fabric<r.fabric || s.flowers<r.flowers)return false;
  s.coins-=r.coins;s.fabric-=r.fabric;s.flowers-=r.flowers;s.owned.push(id);return true;
 }
 rememberedPiece(key,slot){
  let id=this.s.separateMemory?.[key],fallback=slot===6?"top_rose":"bottom_rose";
  if(this.s.owned.includes(id)&&this.catalog[id]?.cat===slot&&id!==this.data.slots[slot].empty)return id;
  return this.s.owned.includes(fallback)?fallback:this.data.slots[slot].empty;
 }
 rememberSeparates(){
  let a=this.s.equipped;
  if(a[0]!=="separates")return;
  for(const [key,slot] of [["top",6],["bottom",7]]){
   let id=a[slot];
   if(this.s.owned.includes(id)&&this.catalog[id]?.cat===slot&&id!==this.data.slots[slot].empty)this.s.separateMemory[key]=id;
  }
 }
 outfitWith(id,original=this.s.equipped){
  let next=[...original],i=this.catalog[id];if(!i||next.length!==this.data.slots.length)return next;
  let c=i.cat;
  if(c===0&&id!=="separates"){next[6]="none_top";next[7]="none_bottom"}
  else if([6,7].includes(c)&&!["none_top","none_bottom"].includes(id)){
   if(next[0]!=="separates"){next[0]="separates";next[6]=this.rememberedPiece("top",6);next[7]=this.rememberedPiece("bottom",7)}
  }else if(c===0&&id==="separates"&&next[0]!=="separates"){next[6]=this.rememberedPiece("top",6);next[7]=this.rememberedPiece("bottom",7)}
  else if(["none_top","none_bottom"].includes(id)&&next[0]==="separates"){next[0]="rose";next[6]="none_top";next[7]="none_bottom"}
  next[c]=id;return next;
 }
 equip(id){
  if(!this.catalog[id]||!this.s.owned.includes(id))return false;
  this.rememberSeparates();this.s.equipped=this.outfitWith(id);this.rememberSeparates();return true;
 }
 scoreStyle(look,rules){
  let total=0,points=0;
  for(let r of rules){if(r.slot<0||r.slot>=look.length||r.weight<=0)continue;total+=r.weight;if(this.catalog[look[r.slot]]?.tags.includes(r.tag))points+=r.weight}
  return total?Math.round(100*points/total):0;
 }
 available(i){
  if(!Number.isInteger(i)||i<0||i>=this.data.missions.length)return false;
  let m=this.data.missions[i],gates=m.requires||this.data.gates[this.data.missionIds[i]]||[];
  return gates.every(id=>this.s.cleared.includes(this.data.missionIds.indexOf(id))&&this.data.missionIds.includes(id));
 }
 regionAvailable(id){let r=this.data.regions.find(r=>r.id===id);return !!r&&r.requires.every(g=>this.s.cleared.includes(this.data.missionIds.indexOf(g)))}
 required(i){return this.data.missions[i].required??this.data.required[i]??""}
 requiredSatisfied(i,look){
  let required=this.required(i),m=this.data.missions[i];
  return !required||look.includes(required)||!!(m.allow_separates&&required===m.target[0]&&this.legacySlotMatch(look,m.target,0)===2);
 }
 legacySlotMatch(look,target,c){
  if(look[c]===target[c])return 2;
  let wanted=this.catalog[target[c]]?.tags||[],matches=id=>(this.catalog[id]?.tags||[]).some(t=>wanted.includes(t));
  if(c===0&&look[0]==="separates")return Number(matches(look[6]))+Number(matches(look[7]));
  return matches(look[c])?1:0;
 }
 score(i){
  let m=this.data.missions[i],w=[25,15,15,15,15,15],v=0;
  if(m.style_targets?.length)return this.scoreStyle(this.s.equipped,m.style_targets);
  this.s.equipped.slice(0,6).forEach((id,c)=>{
   let match=this.legacySlotMatch(this.s.equipped,m.target,c);
   if(match===2)v+=w[c];
   else if(match===1)v+=Math.floor(w[c]*.65);
  });return v;
 }
 play(i){
  this.tick();let s=this.s,m=this.data.missions[i];
  if(!this.available(i)||s.energy<3)return "Prova bloqueada ou energia insuficiente.";
  let required=this.required(i);
  if(!this.requiredSatisfied(i,s.equipped))return "Equipe "+this.catalog[required].name+".";
  s.energy-=3;let n=this.score(i);
  if(n<60)return n+"/100. Ajuste o visual.";
  let first=!s.cleared.includes(i),reward=first?m.reward:12;
  this.recordEventWin(i,Date.now());
  if(first){s.cleared.push(i);s.petals+=5;if(s.cleared.length%3===0)s.gems+=10}
  this.rollQuest(Date.now());s.questWins++;
  s.coins+=reward;s.fabric+=first?m.fabric:1;s.flowers+=first?m.flowers:0;
  if(i===1&&!s.owned.includes("garden"))s.owned.push("garden");
  return n+"/100. Vitória! +"+reward+" moedas.";
 }
 rollQuest(now){let day=Math.floor(now/86400000);if(day>this.s.questDay){this.s.questDay=day;this.s.questWins=0;this.s.questClaimed=false}}
 claimQuest(now=Date.now()){this.rollQuest(now);let s=this.s;if(s.questWins<2||s.questClaimed)return false;s.questClaimed=true;s.gems+=this.data.economy.daily_gems;return true}
 arenaDetails(i,skills=[]){
  if(!Number.isInteger(i)||i<0||i>=this.data.missions.length||!Array.isArray(skills)||skills.length>2||new Set(skills).size!==skills.length)return null;
  const activations=[];
  for(const id of skills){
   const skill=this.data.arenaSkills.find(x=>x.id===id);if(!skill)return null;
   const matches=this.s.equipped.some(p=>this.catalog[p]?.tags.includes(skill.tag));
   activations.push({name:skill.name,points:matches?skill.bonus:0});
  }
  const base=this.score(i),bonus=activations.reduce((n,x)=>n+x.points,0),points=Math.min(100,base+bonus),opponent=60+(i*7)%23;
  return {base,bonus,points,opponent,won:points>=opponent,activations};
 }
 arena(i,now=Date.now(),skills=[]){this.tick(now);let s=this.s,e=this.data.economy,day=Math.floor(now/86400000);
  if(day>s.arenaDay){s.arenaDay=day;s.arenaPlays=0}
  if(!Number.isInteger(i)||i<0||i>=this.data.missions.length||s.arenaPlays>=e.arena_limit||s.energy<e.arena_cost)return "Sem tentativas ou energia.";
  const duel=this.arenaDetails(i,skills);
  if(!duel)return "Habilidades inválidas.";
  s.energy-=e.arena_cost;s.arenaPlays++;const {points:n,opponent}=duel;
  if(n>=opponent){s.seals+=e.arena_seals;s.ribbons+=e.arena_ribbons;return n+" contra "+opponent+" · selos e fitas recebidos."}
  return n+" contra "+opponent+" · Derrota.";
 }
 unlockBlueprint(id){let s=this.s,c=this.data.economy.blueprints[id];if(!c||s.blueprints.includes(id)||s.owned.includes(id)||s.seals<c)return false;s.seals-=c;s.blueprints.push(id);return true}
 eventKey(id,now=Date.now()){
  const e=this.data.events?.[id];return this.eventActive(id,now)?id+":"+Math.floor((Math.floor(now/1000)-e.epoch)/e.period):"";
 }
 recordEventWin(i,now){
  if(!this.s.eventProgress)this.s.eventProgress={};
  for(const id of Object.keys(this.data.events)){
   const key=this.eventKey(id,now);if(!key)continue;
   const r=this.s.eventProgress[key]||{missions:[],claimed:false},mission=this.data.missionIds[i];
   if(!r.missions.includes(mission))r.missions.push(mission);this.s.eventProgress[key]=r;
  }
 }
 claimEvent(id,now=Date.now()){
  const key=this.eventKey(id,now),r=this.s.eventProgress?.[key];
  if(!key||!r||r.claimed||r.missions.length<2)return false;
  r.claimed=true;this.s.petals+=10;return true;
 }
 eventActive(id,now=Date.now()){
  const e=this.data.events?.[id],t=Math.floor(now/1000);
  return !!e&&t>=e.epoch&&(t-e.epoch)%e.period<e.duration;
 }
 specialBuy(id,currency){let i=this.catalog[id],s=this.s,e=this.data.economy;if(!i||s.owned.includes(id))return false;
  if(currency==="petals"&&!this.eventActive(i.eventId))return false;
  let cost=currency==="ribbons"?e.ribbon_shop[id]:i.price;
  if(!((currency==="gems"&&i.source==="premium")||(currency==="petals"&&i.source==="event")||(currency==="ribbons"&&e.ribbon_shop[id])))return false;
  if(s[currency]<cost)return false;s[currency]-=cost;s.owned.push(id);return true
 }
 gather(kind){
  this.tick();if(!["fabric","flowers"].includes(kind)||this.s.energy<2)return false;
  this.s.energy-=2;this.s[kind]++;return true;
 }
 daily(){
  let day=Math.floor(Date.now()/86400000);
  if(day<=this.s.daily)return false;
  this.s.daily=day;this.s.coins+=20;return true;
 }
}
if(typeof module!=="undefined")module.exports=Atelier;
