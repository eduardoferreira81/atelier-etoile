import {readFileSync} from 'node:fs';
const data=JSON.parse(readFileSync(new URL('../content/game.json',import.meta.url)));
const catalog=new Map(data.CATALOG.map(x=>[x.id,x]));
const starter=data.CATALOG.filter(x=>x.source==='starter').map(x=>x.id);
export class Campaign {
 constructor(store){
  this.store=store;this.db=store.db;
  this.db.exec(`CREATE TABLE IF NOT EXISTS campaign_state(
   account TEXT PRIMARY KEY, coins INTEGER NOT NULL DEFAULT 100,
   fabric INTEGER NOT NULL DEFAULT 0, flowers INTEGER NOT NULL DEFAULT 0,
   energy INTEGER NOT NULL DEFAULT 30, energy_time INTEGER NOT NULL);
   CREATE TABLE IF NOT EXISTS campaign_items(account TEXT NOT NULL,item TEXT NOT NULL,PRIMARY KEY(account,item));
   CREATE TABLE IF NOT EXISTS campaign_clears(account TEXT NOT NULL,mission TEXT NOT NULL,PRIMARY KEY(account,mission));`);
 }
 ensure(id,now){
  this.db.prepare('INSERT OR IGNORE INTO campaign_state(account,energy_time) VALUES(?,?)').run(id,now);
 }
 state(id,now=Date.now()){
  this.ensure(id,now);
  let s=this.db.prepare('SELECT * FROM campaign_state WHERE account=?').get(id);
  const ticks=Math.max(0,Math.floor((now-s.energy_time)/300000));
  const energy=Math.min(30,s.energy+ticks);
  const time=energy===30||now<s.energy_time?now:s.energy_time+ticks*300000;
  this.db.prepare('UPDATE campaign_state SET energy=?,energy_time=? WHERE account=?').run(energy,time,id);
  const owned=[...new Set([...starter,...this.store.wallet(id).items,...this.db.prepare('SELECT item FROM campaign_items WHERE account=?').all(id).map(x=>x.item)])];
  const cleared=this.db.prepare('SELECT mission FROM campaign_clears WHERE account=?').all(id).map(x=>x.mission);
  return {coins:s.coins,fabric:s.fabric,flowers:s.flowers,energy,owned,cleared};
 }
 validLook(id,look,now=Date.now()){
  if(!Array.isArray(look)||look.length!==data.STYLE_SLOTS.length)return false;
  const owned=new Set(this.state(id,now).owned);
  if(!look.every((x,c)=>typeof x==='string'&&owned.has(x)&&catalog.get(x)?.cat===c))return false;
  return look[0]==='separates'?look[6]!=='none_top'&&look[7]!=='none_bottom':look[6]==='none_top'&&look[7]==='none_bottom';
 }
 available(m,cleared){
  return (m.requires||data.MISSION_GATES[data.MISSION_IDS[data.MISSIONS.indexOf(m)]]||[]).every(x=>cleared.includes(x));
 }
 score(m,look){
  if(m.style_targets?.length){
   let total=0,points=0;
   for(const r of m.style_targets){if(r.weight<=0||r.slot<0||r.slot>=look.length)continue;
    total+=r.weight;if(catalog.get(look[r.slot])?.tags.includes(r.tag))points+=r.weight;}
   return total?Math.round(100*points/total):0;
  }
  let points=0;
  for(const [c,w] of [25,15,15,15,15,15].entries()){
   if(look[c]===m.target[c])points+=w;
   else if(catalog.get(look[c])?.tags.some(t=>catalog.get(m.target[c])?.tags.includes(t)))points+=Math.floor(w*0.65);
  }
  return points;
 }
 play(id,mission,look,now=Date.now()){
  return this.store.transaction(()=>{
   const s=this.state(id,now),i=data.MISSION_IDS.indexOf(mission),m=data.MISSIONS[i];
   if(!m||!this.available(m,s.cleared)||s.energy<3||!this.validLook(id,look,now))throw Error('Invalid campaign attempt');
   const required=m.required??data.REQUIRED[i];
   if(required&&!look.includes(required))throw Error('Required item not equipped');
   const points=this.score(m,look);
   this.db.prepare('UPDATE campaign_state SET energy=energy-3,energy_time=CASE WHEN energy=30 THEN ? ELSE energy_time END WHERE account=?').run(now,id);
   if(points>=60){
    const first=!s.cleared.includes(mission);
    if(first){
     this.db.prepare('INSERT INTO campaign_clears VALUES(?,?)').run(id,mission);
     if(i===1)this.db.prepare('INSERT OR IGNORE INTO campaign_items VALUES(?,?)').run(id,'garden');
    }
    this.db.prepare('UPDATE campaign_state SET coins=coins+?,fabric=fabric+?,flowers=flowers+? WHERE account=?')
     .run(first?m.reward:12,first?m.fabric:1,first?m.flowers:0,id);
   }
   return {points,state:this.state(id,now)};
  });
 }
 acquire(id,item,now=Date.now()){
  return this.store.transaction(()=>{
   const s=this.state(id,now),entry=catalog.get(item);
   if(!entry)throw Error('Unknown item');
   if(s.owned.includes(item))return s;
   let coins=0,fabric=0,flowers=0;
   if(entry.source==='shop')coins=entry.price;
   else if(entry.source==='craft'&&data.RECIPES[item]&&!data.ECONOMY.blueprints[item]){
    ({coins,fabric,flowers}=data.RECIPES[item]);
   }else throw Error('Item unavailable online');
   if(s.coins<coins||s.fabric<fabric||s.flowers<flowers)throw Error('Insufficient resources');
   this.db.prepare('UPDATE campaign_state SET coins=coins-?,fabric=fabric-?,flowers=flowers-? WHERE account=?')
    .run(coins,fabric,flowers,id);
   this.db.prepare('INSERT INTO campaign_items VALUES(?,?)').run(id,item);
   return this.state(id,now);
  });
 }
}
