import {expandLoadout,legacySlotMatch,requiredSatisfied} from './loadout.mjs';
import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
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
   CREATE TABLE IF NOT EXISTS campaign_clears(account TEXT NOT NULL,mission TEXT NOT NULL,PRIMARY KEY(account,mission));
   CREATE TABLE IF NOT EXISTS campaign_rewards(account TEXT PRIMARY KEY,gems INTEGER NOT NULL DEFAULT 0,
    seals INTEGER NOT NULL DEFAULT 0,ribbons INTEGER NOT NULL DEFAULT 0,petals INTEGER NOT NULL DEFAULT 0,
    arena_day INTEGER NOT NULL DEFAULT -1,arena_plays INTEGER NOT NULL DEFAULT 0,
    daily INTEGER NOT NULL DEFAULT -1);
   CREATE TABLE IF NOT EXISTS campaign_blueprints(account TEXT NOT NULL,item TEXT NOT NULL,PRIMARY KEY(account,item));
   CREATE TABLE IF NOT EXISTS campaign_event_wins(account TEXT NOT NULL,event TEXT NOT NULL,cycle INTEGER NOT NULL,mission TEXT NOT NULL,PRIMARY KEY(account,event,cycle,mission));
   CREATE TABLE IF NOT EXISTS campaign_event_claims(account TEXT NOT NULL,event TEXT NOT NULL,cycle INTEGER NOT NULL,PRIMARY KEY(account,event,cycle));
   CREATE TABLE IF NOT EXISTS campaign_dyes(account TEXT NOT NULL,item TEXT NOT NULL,color INTEGER NOT NULL,PRIMARY KEY(account,item,color));
   CREATE TABLE IF NOT EXISTS campaign_active_dyes(account TEXT NOT NULL,item TEXT NOT NULL,color INTEGER NOT NULL,PRIMARY KEY(account,item));
   CREATE TABLE IF NOT EXISTS campaign_loadouts(account TEXT PRIMARY KEY,look TEXT NOT NULL,revision INTEGER NOT NULL);
   CREATE TABLE IF NOT EXISTS campaign_separates(account TEXT PRIMARY KEY,memory TEXT NOT NULL);
  CREATE TABLE IF NOT EXISTS campaign_attempts(account TEXT NOT NULL,request_id TEXT NOT NULL,kind TEXT NOT NULL,payload_hash TEXT NOT NULL,result TEXT NOT NULL,PRIMARY KEY(account,request_id));
  CREATE TABLE IF NOT EXISTS campaign_gathers(account TEXT NOT NULL,request_id TEXT NOT NULL,kind TEXT NOT NULL,PRIMARY KEY(account,request_id));`);
 }
 ensure(id,now){
  this.db.prepare('INSERT OR IGNORE INTO campaign_state(account,energy_time) VALUES(?,?)').run(id,now);
  this.db.prepare('INSERT OR IGNORE INTO campaign_rewards(account) VALUES(?)').run(id);
 }
 eventCycle(event,now){
  const e=data.EVENTS[event],t=Math.floor(now/1000);
  return e&&t>=e.epoch&&(t-e.epoch)%e.period<e.duration?Math.floor((t-e.epoch)/e.period):null;
 }
 eventChallenges(id,now){
  return Object.fromEntries(Object.keys(data.EVENTS).flatMap(event=>{
   const cycle=this.eventCycle(event,now);if(cycle===null)return [];
   const wins=this.db.prepare('SELECT COUNT(*) n FROM campaign_event_wins WHERE account=? AND event=? AND cycle=?').get(id,event,cycle).n;
   const claimed=!!this.db.prepare('SELECT 1 FROM campaign_event_claims WHERE account=? AND event=? AND cycle=?').get(id,event,cycle);
   return [[event,{wins,claimed,goal:2,reward:10}]];
  }));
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
  const r=this.db.prepare('SELECT * FROM campaign_rewards WHERE account=?').get(id);
  const day=Math.floor(now/86400000);
  const blueprints=this.db.prepare('SELECT item FROM campaign_blueprints WHERE account=?').all(id).map(x=>x.item);
  const events=Object.fromEntries(Object.entries(data.EVENTS).map(([key,e])=>{
   const t=Math.floor(now/1000);return [key,t>=e.epoch&&(t-e.epoch)%e.period<e.duration];
  }));
  const dyes={},activeDyes={};
  for(const row of this.db.prepare('SELECT item,color FROM campaign_dyes WHERE account=?').all(id))(dyes[row.item]??=[]).push(row.color);
  for(const row of this.db.prepare('SELECT item,color FROM campaign_active_dyes WHERE account=?').all(id))activeDyes[row.item]=row.color;
  const saved=this.db.prepare('SELECT look,revision FROM campaign_loadouts WHERE account=?').get(id);
  const loadout=saved?expandLoadout(JSON.parse(saved.look),data.STYLE_SLOTS):null;
  const memory=this.db.prepare('SELECT memory FROM campaign_separates WHERE account=?').get(id);
  return {coins:s.coins,fabric:s.fabric,flowers:s.flowers,energy,owned,cleared,blueprints,dyes,activeDyes,loadout,separateMemory:memory?JSON.parse(memory.memory):null,loadoutRevision:saved?.revision||0,
   gems:r.gems,seals:r.seals,ribbons:r.ribbons,petals:r.petals,
   arenaRemaining:Math.max(0,data.ECONOMY.arena_limit-(r.arena_day===day?r.arena_plays:0)),
   dailyAvailable:r.daily<day,events,eventChallenges:this.eventChallenges(id,now)};
 }
 validLook(id,look,now=Date.now()){
  look=expandLoadout(look,data.STYLE_SLOTS);
  if(!Array.isArray(look)||look.length!==data.STYLE_SLOTS.length)return false;
  const owned=new Set(this.state(id,now).owned);
  if(!look.every((x,c)=>typeof x==='string'&&owned.has(x)&&catalog.get(x)?.cat===c))return false;
  return look[0]==='separates'?look[6]!=='none_top'&&look[7]!=='none_bottom':look[6]==='none_top'&&look[7]==='none_bottom';
 }
 saveLook(id,look,revision,now=Date.now(),separateMemory=null){
  look=expandLoadout(look,data.STYLE_SLOTS);
  if(!Number.isSafeInteger(revision)||revision<0)throw Error('Invalid revision');
  return this.store.transaction(()=>{
   if(!this.validLook(id,look,now))throw Error('Invalid loadout');
   const old=this.db.prepare('SELECT revision FROM campaign_loadouts WHERE account=?').get(id)?.revision||0;
   if(old!==revision)return {conflict:true,revision:old};
   const owned=new Set(this.state(id,now).owned);
   let memory=separateMemory;
   if(memory!==null&&(!memory||typeof memory!=='object'||Array.isArray(memory)||
      ![['top',6],['bottom',7]].every(([key,slot])=>typeof memory[key]==='string'&&
       owned.has(memory[key])&&catalog.get(memory[key])?.cat===slot&&!memory[key].startsWith('none_'))))
    throw Error('Invalid separates memory');
   if(memory===null){
    const previous=this.db.prepare('SELECT memory FROM campaign_separates WHERE account=?').get(id);
    memory=previous?JSON.parse(previous.memory):null;
   }
   if(look[0]==='separates')memory={top:look[6],bottom:look[7]};
   if(memory)memory={top:memory.top,bottom:memory.bottom};
   if(memory)this.db.prepare('INSERT INTO campaign_separates VALUES(?,?) ON CONFLICT(account) DO UPDATE SET memory=excluded.memory')
    .run(id,JSON.stringify({top:memory.top,bottom:memory.bottom}));
   this.db.prepare('INSERT INTO campaign_loadouts VALUES(?,?,?) ON CONFLICT(account) DO UPDATE SET look=excluded.look,revision=excluded.revision')
    .run(id,JSON.stringify(look),old+1);
   return {look:[...look],separateMemory:memory,revision:old+1};
  });
 }

 available(m,cleared){
  return (m.requires||data.MISSION_GATES[data.MISSION_IDS[data.MISSIONS.indexOf(m)]]||[]).every(x=>cleared.includes(x));
 }
 scoreBreakdown(m,look){
  if(m.style_targets?.length){
   return m.style_targets.filter(r=>r.weight>0&&r.slot>=0&&r.slot<look.length)
    .map(r=>({slot:r.slot,tag:r.tag,earned:catalog.get(look[r.slot])?.tags.includes(r.tag)?r.weight:0,possible:r.weight}));
  }
  return [25,15,15,15,15,15].map((weight,slot)=>{
   const level=legacySlotMatch(catalog,look,m.target,slot);
   return {slot,tag:'',earned:level===2?weight:level===1?Math.floor(weight*0.65):0,possible:weight};
  });
 }
 score(m,look){
  const rows=this.scoreBreakdown(m,look);
  const earned=rows.reduce((n,r)=>n+r.earned,0),possible=rows.reduce((n,r)=>n+r.possible,0);
  return m.style_targets?.length?(possible?Math.round(100*earned/possible):0):earned;
 }
 attempt(id,requestId,kind,payload,now,operation){
  if(requestId===null||requestId===undefined)return this.store.transaction(operation);
  if(typeof requestId!=='string'||!/^[a-f0-9]{32}$/.test(requestId))throw Error('Invalid attempt identifier');
  const hash=createHash('sha256').update(JSON.stringify(payload)).digest('hex');
  return this.store.transaction(()=>{
   const previous=this.db.prepare('SELECT kind,payload_hash,result FROM campaign_attempts WHERE account=? AND request_id=?').get(id,requestId);
   if(previous){
    if(previous.kind!==kind||previous.payload_hash!==hash)throw Error('Attempt identifier mismatch');
    return {...JSON.parse(previous.result),state:this.state(id,now)};
   }
   const result=operation(),{state,...details}=result;
   this.db.prepare('INSERT INTO campaign_attempts VALUES(?,?,?,?,?)').run(id,requestId,kind,hash,JSON.stringify(details));
   return result;
  });
 }
 play(id,mission,look,now=Date.now(),requestId=null){
  return this.attempt(id,requestId,'play',[mission,look],now,()=>{
   const s=this.state(id,now),i=data.MISSION_IDS.indexOf(mission),m=data.MISSIONS[i];
   if(!m||!this.available(m,s.cleared)||s.energy<3||!this.validLook(id,look,now))throw Error('Invalid campaign attempt');
   const required=m.required??data.REQUIRED[i];
   if(!requiredSatisfied(catalog,m,required,look))throw Error('Required item not equipped');
   const points=this.score(m,look);
   this.db.prepare('UPDATE campaign_state SET energy=energy-3,energy_time=CASE WHEN energy=30 THEN ? ELSE energy_time END WHERE account=?').run(now,id);
   if(points>=60){
    this.onWin?.(id,mission,now);
    for(const event of Object.keys(data.EVENTS)){
     const cycle=this.eventCycle(event,now);
     if(cycle!==null)this.db.prepare('INSERT OR IGNORE INTO campaign_event_wins VALUES(?,?,?,?)').run(id,event,cycle,mission);
    }
    const first=!s.cleared.includes(mission);
    if(first){
     this.db.prepare('INSERT INTO campaign_clears VALUES(?,?)').run(id,mission);
     this.onFirstClear?.(id,mission,now);
     this.db.prepare('UPDATE campaign_rewards SET petals=petals+5,gems=gems+? WHERE account=?')
      .run((s.cleared.length+1)%3===0?10:0,id);
     if(i===1)this.db.prepare('INSERT OR IGNORE INTO campaign_items VALUES(?,?)').run(id,'garden');
    }
    this.db.prepare('UPDATE campaign_state SET coins=coins+?,fabric=fabric+?,flowers=flowers+? WHERE account=?')
     .run(first?m.reward:12,first?m.fabric:1,first?m.flowers:0,id);
   }
   return {points,breakdown:this.scoreBreakdown(m,look),state:this.state(id,now)};
  });
 }
 dye(id,item,color,now=Date.now()){
  return this.store.transaction(()=>{
   const s=this.state(id,now),entry=catalog.get(item);
   if(!entry||!s.owned.includes(item)||![0,1,2,6,7,8].includes(entry.cat)||!entry.file||
    !Number.isInteger(color)||color< -1||color>=6)throw Error('Invalid dye');
   if(color===-1)this.db.prepare('DELETE FROM campaign_active_dyes WHERE account=? AND item=?').run(id,item);
   else{
    if(!s.dyes[item]?.includes(color)){
     if(s.coins<15)throw Error('Insufficient coins');
     this.db.prepare('UPDATE campaign_state SET coins=coins-15 WHERE account=?').run(id);
     this.db.prepare('INSERT INTO campaign_dyes VALUES(?,?,?)').run(id,item,color);
    }
    this.db.prepare('INSERT INTO campaign_active_dyes VALUES(?,?,?) ON CONFLICT(account,item) DO UPDATE SET color=excluded.color').run(id,item,color);
   }
   return this.state(id,now);
  });
 }
 arena(id,mission,look,now=Date.now(),skills=[],rounds=null,requestId=null){
  return this.attempt(id,requestId,'arena',[mission,look,skills,rounds],now,()=>{
   const s=this.state(id,now),m=data.MISSIONS[data.MISSION_IDS.indexOf(mission)];
   if(!m||s.energy<2||s.arenaRemaining<1||!this.validLook(id,look,now))throw Error('Invalid arena attempt');
   if(!Array.isArray(skills)||skills.length>2||new Set(skills).size!==skills.length)throw Error('Invalid skills');
   if(rounds!==null){
    if(!Array.isArray(rounds)||rounds.length!==3||
      rounds.some((skill,phase)=>skill!==null&&!data.ARENA_SKILLS.some(s=>s.id===skill&&s.phase===phase))||
      JSON.stringify(rounds.filter(x=>x!==null))!==JSON.stringify(skills))throw Error('Invalid arena rounds');
   }
   let bonus=0;const activations=[];
   for(const skillId of skills){
    const skill=data.ARENA_SKILLS.find(s=>s.id===skillId);
    if(!skill)throw Error('Unknown skill');
    const points=look.some(id=>catalog.get(id)?.tags.includes(skill.tag))?skill.bonus:0;
    bonus+=points;activations.push({name:skill.name,points});
   }
   const base=this.score(m,look),day=Math.floor(now/86400000),points=Math.min(100,base+bonus),e=data.ECONOMY;
   const opponent=60+(data.MISSION_IDS.indexOf(mission)*7)%23,won=points>=opponent;
   this.db.prepare('UPDATE campaign_state SET energy=energy-?,energy_time=CASE WHEN energy=30 THEN ? ELSE energy_time END WHERE account=?').run(e.arena_cost,now,id);
   this.db.prepare(`UPDATE campaign_rewards SET arena_plays=CASE WHEN arena_day=? THEN arena_plays+1 ELSE 1 END,
    arena_day=?,seals=seals+?,ribbons=ribbons+? WHERE account=?`)
    .run(day,day,won?e.arena_seals:0,won?e.arena_ribbons:0,id);
   return {points,opponent,won,bonus,base,activations,breakdown:this.scoreBreakdown(m,look),state:this.state(id,now)};
  });
 }
 reward(id,action,item,currency,now=Date.now(),requestId=null){
  return this.store.transaction(()=>{
   const s=this.state(id,now),entry=catalog.get(item),day=Math.floor(now/86400000);
   if(action==='event'){
    if(typeof item!=='string'||!Object.hasOwn(data.EVENTS,item))throw Error('Invalid event');
    const cycle=this.eventCycle(item,now),challenge=s.eventChallenges[item];
    if(cycle===null||!challenge||challenge.wins<2||challenge.claimed)throw Error('Unavailable event reward');
    this.db.prepare('INSERT INTO campaign_event_claims VALUES(?,?,?)').run(id,item,cycle);
    this.db.prepare('UPDATE campaign_rewards SET petals=petals+10 WHERE account=?').run(id);
   }else if(action==='gather'){
    if(!['fabric','flowers'].includes(item)||typeof requestId!=='string'||!/^[a-f0-9]{32}$/.test(requestId))throw Error('Invalid gathering');
    const previous=this.db.prepare('SELECT kind FROM campaign_gathers WHERE account=? AND request_id=?').get(id,requestId);
    if(previous){
     if(previous.kind!==item)throw Error('Gather request mismatch');
     return s;
    }
    if(s.energy<2)throw Error('Insufficient energy');
    this.db.prepare('INSERT INTO campaign_gathers VALUES(?,?,?)').run(id,requestId,item);
    this.db.prepare('UPDATE campaign_state SET '+item+'='+item+'+1,energy=energy-2,energy_time=CASE WHEN energy=30 THEN ? ELSE energy_time END WHERE account=?').run(now,id);
   }else if(action==='daily'){
    if(!s.dailyAvailable)throw Error('Already claimed');
    this.db.prepare('UPDATE campaign_rewards SET daily=? WHERE account=?').run(day,id);
    this.db.prepare('UPDATE campaign_state SET coins=coins+20 WHERE account=?').run(id);
   }else if(action==='blueprint'){
    const cost=data.ECONOMY.blueprints[item];
    if(!cost||s.blueprints.includes(item)||s.seals<cost)throw Error('Unavailable blueprint');
    this.db.prepare('UPDATE campaign_rewards SET seals=seals-? WHERE account=?').run(cost,id);
    this.db.prepare('INSERT INTO campaign_blueprints VALUES(?,?)').run(id,item);
   }else if(action==='special'){
    if(!entry||s.owned.includes(item))throw Error('Unavailable item');
    let cost=entry.price;
    if(currency==='gems'&&entry.source==='premium'){}
    else if(currency==='petals'&&entry.source==='event'&&s.events[entry.eventId]){}
    else if(currency==='ribbons'&&data.ECONOMY.ribbon_shop[item])cost=data.ECONOMY.ribbon_shop[item];
    else throw Error('Invalid currency or event');
    if(s[currency]<cost)throw Error('Insufficient resources');
    // Currency is selected only from the explicit branches above.
    this.db.prepare('UPDATE campaign_rewards SET '+currency+'='+currency+'-? WHERE account=?').run(cost,id);
    this.db.prepare('INSERT INTO campaign_items VALUES(?,?)').run(id,item);
   }else throw Error('Unknown reward action');
   return this.state(id,now);
  });
 }
 acquire(id,item,now=Date.now()){
  return this.store.transaction(()=>{
   const s=this.state(id,now),entry=catalog.get(item);
   if(!entry)throw Error('Unknown item');
   if(s.owned.includes(item))return s;
   let coins=0,fabric=0,flowers=0;
   if(entry.source==='shop')coins=entry.price;
   else if((entry.source==='craft'||entry.source==='blueprint')&&data.RECIPES[item]){
    if(data.ECONOMY.blueprints[item]&&!s.blueprints.includes(item))throw Error('Blueprint required');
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
