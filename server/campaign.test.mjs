import {readFileSync} from 'node:fs';
import test from 'node:test';
import assert from 'node:assert/strict';
import {Store} from './store.mjs';
import {Campaign} from './campaign.mjs';
import {Competition} from './competition.mjs';
const look=['rose','lilac','classic','none','palace','empty','none_top','none_bottom','none_outer','none_makeup','none_head','none_hosiery','none_hand','none_hair_ornament','none_earrings','none_neck','none_face','none_waist','none_left_hand','none_right_hand','none_back'];
test('legacy style scoring recognizes matching separate garments',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');
 const c=new Campaign(s),m={target:look.slice(0,6)},styled=[...look];
 styled[0]='separates';styled[6]='top_rose';styled[7]='bottom_rose';
 assert.equal(c.score(m,styled),100);
 styled[6]='top_sapphire';assert.equal(c.score(m,styled),91);
 styled[7]='bottom_sapphire';assert.equal(c.score(m,styled),75);
 s.db.close();
});
test('invitation accepts matching separates without granting crafted items',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');
 const c=new Campaign(s),now=Date.UTC(2026,0,5),styled=[...look];
 styled[0]='separates';styled[6]='top_rose';styled[7]='bottom_rose';
 assert.equal(c.play('a','invitation',styled,now).points,100);
 assert.equal(c.state('a',now).owned.includes('emerald'),false);
 s.db.close();
});
test('independent accessory purchases require ownership and do not duplicate debits',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 const before=c.state('a',now).coins;
 c.acquire('a','earrings_sapphire',now);
 c.acquire('a','barrette_rose',now);
 const after=c.acquire('a','earrings_sapphire',now);
 assert.equal(after.coins,before-95);
 const styled=[...look];styled[13]='barrette_rose';styled[14]='earrings_sapphire';
 assert.equal(c.validLook('a',styled,now),true);
 assert.equal(c.validLook('b',styled,now),false);
 s.db.close();
});
test('separate garments validate slots and ownership',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 c.state('a',now);
 s.db.prepare('UPDATE campaign_state SET coins=5000 WHERE account=?').run('a');
 for(const id of ['blouse_teal','shorts_sapphire','stockings_sapphire'])c.acquire('a',id,now);
 const next=[...look];next[0]='separates';next[6]='blouse_teal';next[7]='shorts_sapphire';next[11]='stockings_sapphire';
 assert.equal(c.validLook('a',next,now),true);
 assert.equal(c.validLook('b',next,now),false);
 assert.deepEqual(c.saveLook('a',next,0,now).separateMemory,{top:'blouse_teal',bottom:'shorts_sapphire'});
 c.acquire('a','skirt_rose',now);next[7]='skirt_rose';
 assert.equal(c.validLook('a',next,now),true);assert.equal(c.validLook('b',next,now),false);
 c.acquire('a','trousers_herbarium',now);next[7]='trousers_herbarium';
 c.acquire('a','neck_emerald',now);next[15]='neck_emerald';
 c.acquire('a','chestnut_bob',now);next[1]='chestnut_bob';
 c.acquire('a','knit_ivory',now);next[6]='knit_ivory';
 c.acquire('a','boots_ivory',now);next[2]='boots_ivory';
 assert.equal(c.validLook('a',next,now),true);assert.equal(c.validLook('b',next,now),false);
 s.db.close();
});
test('server campaign gates, resource spending, ownership and competition',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 assert.throws(()=>c.play('a','sapphire_night',look,now));
 assert.throws(()=>c.acquire('a','store_solstice',now));
 assert.equal(c.play('a','invitation',look,now).points,100);
 const before=c.state('a',now);
 assert.equal(c.acquire('a','sapphire',now).coins,before.coins-70);
 assert.equal(c.acquire('a','sapphire',now).coins,before.coins-70);
 const sapphire=[...look];sapphire[0]='sapphire';
 assert.equal(c.validLook('a',sapphire,now),true);
 assert.equal(c.validLook('b',sapphire,now),false);
 const comp=new Competition(s,c);
 assert.throws(()=>comp.submit('a',sapphire,now));
 c.play('a','sapphire_night',sapphire,now);
 assert.doesNotThrow(()=>comp.submit('a',sapphire,now));
 assert.throws(()=>comp.submit('b',sapphire,now));
 assert.equal(c.state('b',now).coins,100);s.db.close();
});
test('arena rewards, daily claims and event purchases use server time and balances',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 assert.equal(c.arena('a','invitation',look,now).points,100);
 assert.equal(c.state('a',now).seals,3);
 c.reward('a','daily','','',now);
 assert.throws(()=>c.reward('a','daily','','',now));
 assert.throws(()=>c.reward('a','special','event_rose','petals',now));
 for(let i=0;i<4;i++)c.arena('a','invitation',look,now);
 assert.throws(()=>c.arena('a','invitation',look,now));
 assert.equal(c.state('a',now).arenaRemaining,0);
 assert.equal(c.state('a',now+86400000).arenaRemaining,5);
 c.play('a','invitation',look,now+86400000);
 assert.equal(c.state('a',now+86400000).petals,5);
 c.reward('a','blueprint','recipe_moon','',now);
 assert.throws(()=>c.reward('a','blueprint','recipe_moon','',now));
 assert.throws(()=>c.reward('a','special','aurora_gem','coins',now));
 s.db.close();
});
test('event challenges count distinct wins per cycle and pay once',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');
 const c=new Campaign(s),now=1767571200*1000;
 c.play('a','invitation',look,now);
 c.play('a','invitation',look,now);
 assert.equal(c.state('a',now).eventChallenges.petal_festival.wins,1);
 assert.throws(()=>c.reward('a','event','petal_festival','',now));
 const sapphire=[...look];sapphire[0]='sapphire';
 c.acquire('a','sapphire',now);c.play('a','sapphire_night',sapphire,now);
 const before=c.state('a',now).petals;
 assert.equal(c.reward('a','event','petal_festival','',now).petals,before+10);
 assert.throws(()=>c.reward('a','event','petal_festival','',now));
 const next=now+604800000;
 assert.equal(c.state('a',next).eventChallenges.petal_festival.wins,0);
 s.db.close();
});
test('arena skills validate before spending and apply matching bonuses',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');
 const c=new Campaign(s),now=Date.UTC(2026,0,5),before=c.state('a',now);
 assert.throws(()=>c.arena('a','invitation',look,now,['focus','focus']));
 assert.throws(()=>c.arena('a','invitation',look,now,['unknown']));
 assert.throws(()=>c.arena('a','invitation',look,now,['focus','spark'],['spark','focus',null]));
 assert.throws(()=>c.arena('a','invitation',look,now,['focus','poise'],['focus','poise',null]));
 assert.throws(()=>c.arena('a','invitation',look,now,['focus'],[null,null,null]));
 assert.equal(c.state('a',now).energy,before.energy);
 const r=c.arena('a','invitation',look,now,['focus','spark'],['focus','spark',null]);
 assert.equal(r.points,100);assert.equal(r.won,true);assert.equal(r.opponent,60);
 assert.ok(r.bonus>0);
 assert.equal(r.base,100);
 assert.equal(r.activations.length,2);
 assert.equal(r.bonus,r.activations.reduce((n,a)=>n+a.points,0));
 assert.equal(r.points,Math.min(100,r.base+r.bonus));s.db.close();
});
test('online dyes are paid once, account scoped and captured in competition submissions',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);
 for(const id of ['a','b'])s.provision(id);
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 assert.throws(()=>c.dye('a','none',1,now));
 assert.throws(()=>c.dye('a','sapphire',1,now));
 assert.throws(()=>c.dye('a','rose',6,now));
 const first=c.dye('a','rose',2,now);
 assert.equal(first.coins,85);assert.equal(first.activeDyes.rose,2);
 assert.equal(c.dye('a','rose',2,now).coins,85);
 assert.equal(c.dye('a','rose',-1,now).activeDyes.rose,undefined);
 c.dye('a','rose',2,now);
 assert.equal(c.state('b',now).activeDyes.rose,undefined);
 for(const id of ['invitation','sapphire_night'])s.db.prepare('INSERT INTO campaign_clears VALUES(?,?)').run('a',id);
 const comp=new Competition(s,c);
 comp.submit('a',look,now);
 c.dye('a','rose',-1,now);
 const entry=comp.view('a',now+4*86400000).entries[0];
 assert.deepEqual(entry.dyes,{rose:2});
 assert.deepEqual(comp.results('a',now+7*86400000)[0].entries[0].dyes,{rose:2});
 s.db.close();
});

test('saved online looks are validated and isolated across accounts',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 c.acquire('a','sapphire',now);
 const next=[...look];next[0]='sapphire';
 assert.throws(()=>c.saveLook('b',next,0,now));
 assert.equal(c.state('b',now).loadout,null);
 assert.deepEqual(c.saveLook('a',next,0,now).look,next);
 assert.deepEqual(c.state('a',now).loadout,next);
 assert.equal(c.saveLook('a',look,0,now).conflict,true);
 assert.equal(c.state('a',now).loadoutRevision,1);
 assert.equal(c.state('b',now).loadout,null);
 assert.throws(()=>c.saveLook('a',['sapphire'],1,now));
 assert.deepEqual(c.state('a',now).loadout,next);
 s.db.close();
});

test('legacy loadouts expand without changing existing pieces or balances',()=>{
 const store=new Store(':memory:','x'.repeat(32),null);store.provision('a');
 const c=new Campaign(store),now=Date.UTC(2026,0,5);
 const legacy=look.slice(0,13);
 const before=c.state('a',now).coins;
 const saved=c.saveLook('a',legacy,0,now);
 assert.equal(saved.look.length,21);
 assert.deepEqual(saved.look.slice(0,13),legacy);
 assert.equal(c.state('a',now).coins,before);
 const invalid=[...saved.look];invalid[14]=invalid[15];
 assert.equal(c.validLook('a',invalid,now),false);
});
test('separates memory follows the loadout revision and cannot grant ownership',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 c.acquire('a','top_sapphire',now);c.acquire('a','bottom_sapphire',now);
 const memory={top:'top_sapphire',bottom:'bottom_sapphire'};
 assert.throws(()=>c.saveLook('b',look,0,now,memory));
 assert.throws(()=>c.saveLook('a',look,0,now,{top:'rose',bottom:'bottom_sapphire'}));
 assert.deepEqual(c.saveLook('a',look,0,now,memory).separateMemory,memory);
 assert.deepEqual(c.state('a',now).separateMemory,memory);
 assert.equal(c.state('b',now).separateMemory,null);
 assert.equal(c.saveLook('a',look,0,now,{top:'top_rose',bottom:'bottom_rose'}).conflict,true);
 assert.deepEqual(c.state('a',now).separateMemory,memory);
 c.saveLook('a',look,1,now);
 assert.deepEqual(c.state('a',now).separateMemory,memory);
 s.db.close();
});

test('new online account completes all challenges with earned resources only',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('new_player');
 const c=new Campaign(s),data=JSON.parse(readFileSync(new URL('../content/game.json',import.meta.url)));
 const catalog=new Map(data.CATALOG.map(i=>[i.id,i]));
 let now=Date.UTC(2026,0,5),replays=0,gathers=0;
 const requestId=()=>String(gathers+1).padStart(32,'0');
 const state=()=>c.state('new_player',now);
 function energy(n){if(state().energy<n){now+=30*300000;assert.ok(state().energy>=n)}}
 function outfit(target){const out=[...look];target.forEach((id,slot)=>out[slot]=id);return out}
 function coins(n){
  while(state().coins<n){
   energy(3);assert.equal(c.play('new_player',data.MISSION_IDS[0],outfit(data.MISSIONS[0].target),now).points,100);replays++;
  }
 }
 function gather(kind,n){
  while(state()[kind]<n){energy(2);c.reward('new_player','gather',kind,'',now,requestId());gathers++}
 }
 function acquire(id){
  if(state().owned.includes(id))return;
  const entry=catalog.get(id);
  if(entry.source==='shop')coins(entry.price);
  else if(data.RECIPES[id]){
   const r=data.RECIPES[id];
   if(data.ECONOMY.blueprints[id]){
    while(state().seals<data.ECONOMY.blueprints[id]){
     energy(2);c.arena('new_player',data.MISSION_IDS[0],outfit(data.MISSIONS[0].target),now);
     if(state().arenaRemaining===0&&state().seals<data.ECONOMY.blueprints[id])now+=86400000;
    }
    c.reward('new_player','blueprint',id,'',now);
   }
   coins(r.coins);gather('fabric',r.fabric);gather('flowers',r.flowers);
  }else assert.fail('Unavailable item '+id);
  c.acquire('new_player',id,now);
 }
 assert.throws(()=>c.reward('new_player','gather','balance','',now,requestId()));
 for(let i=0;i<data.MISSIONS.length;i++){
  const mission=data.MISSIONS[i];
  for(const id of mission.target)acquire(id);
  energy(3);
  assert.equal(c.play('new_player',data.MISSION_IDS[i],outfit(mission.target),now).points,100);
 }
 assert.equal(state().cleared.length,data.MISSIONS.length);
 assert.equal(s.wallet('new_player').balance,0);
 assert.deepEqual(s.wallet('new_player').items,[]);
 assert.ok(replays>0&&gathers>0);
 s.db.close();
});

test('online gathering spends energy atomically and isolates accounts',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 const rid=n=>String(n).padStart(32,'0');
 const first=c.reward('a','gather','flowers','',now,rid(1));
 assert.equal(c.reward('a','gather','flowers','',now,rid(1)).energy,28);
 assert.throws(()=>c.reward('a','gather','fabric','',now,rid(1)));
 assert.equal(first.energy,28);assert.equal(first.flowers,1);
 assert.equal(c.state('b',now).flowers,0);
 for(let i=0;i<14;i++)c.reward('a','gather','fabric','',now,rid(i+2));
 assert.throws(()=>c.reward('a','gather','flowers','',now,rid(99)));
 assert.equal(c.state('a',now).flowers,1);assert.equal(c.state('a',now).energy,0);
 const restored=c.reward('a','gather','flowers','',now+600000,rid(99));
 assert.equal(restored.energy,0);assert.equal(restored.flowers,2);
 s.db.close();
});
test('campaign and arena attempts replay without charging energy twice',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5),key='a'.repeat(32),arenaKey='b'.repeat(32);
 const first=c.play('a','invitation',look,now,key);
 const replay=c.play('a','invitation',look,now,key);
 assert.equal(first.points,replay.points);
 assert.equal(first.state.energy,replay.state.energy);
 assert.equal(first.state.coins,replay.state.coins);
 assert.throws(()=>c.play('a','sapphire_night',look,now,key),/mismatch/);
 assert.throws(()=>c.arena('a','invitation',look,now,[],null,key),/mismatch/);
 const duel=c.arena('a','invitation',look,now,[],null,arenaKey);
 const again=c.arena('a','invitation',look,now,[],null,arenaKey);
 assert.equal(duel.state.energy,again.state.energy);
 assert.equal(duel.state.arenaRemaining,again.state.arenaRemaining);
 assert.equal(duel.state.seals,again.state.seals);
 assert.equal(c.play('b','invitation',look,now,key).state.energy,27);
 assert.throws(()=>c.play('a','invitation',look,now,'invalid'),/identifier/);
 s.db.close();
});


test('result breakdown explains actual judged look and survives idempotent replay',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');
 const c=new Campaign(s),now=Date.UTC(2026,0,5),styled=[...look];
 styled[0]='separates';styled[6]='top_rose';styled[7]='bottom_rose';
 const request='a'.repeat(32),first=c.play('a','invitation',styled,now,request);
 assert.equal(first.breakdown.length,6);
 assert.equal(first.breakdown.reduce((n,r)=>n+r.earned,0),first.points);
 assert.deepEqual(c.play('a','invitation',styled,now,request).breakdown,first.breakdown);
 const weighted={style_targets:[{slot:0,tag:'classic',weight:3},{slot:1,tag:'romantic',weight:2}]};
 const rows=c.scoreBreakdown(weighted,styled);
 assert.equal(c.score(weighted,styled),Math.round(100*rows.reduce((n,r)=>n+r.earned,0)/5));
 const duel=c.arena('a','invitation',styled,now);
 assert.deepEqual(duel.breakdown,first.breakdown);
 assert.equal(duel.base,first.points);
 s.db.close();
});

test('silk waistcoat is independently purchased and validated',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');
 const c=new Campaign(s),now=Date.UTC(2026,0,5);
 const before=c.state('a',now).coins;c.acquire('a','waistcoat_teal',now);
 assert.equal(c.state('a',now).coins,before-65);
 const outfit=[...look];outfit[0]='separates';outfit[6]='waistcoat_teal';outfit[7]='bottom_rose';
 assert.equal(c.validLook('a',outfit,now),true);assert.equal(c.validLook('b',outfit,now),false);
 s.db.close();
});

test('ruby coat coexists with an independent top',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);s.provision('a');s.provision('b');const c=new Campaign(s),now=Date.UTC(2026,0,5);
 c.state('a',now);s.db.prepare('UPDATE campaign_state SET coins=500 WHERE account=?').run('a');
 c.acquire('a','waistcoat_teal',now);c.acquire('a','outer_ruby',now);
 const outfit=[...look];outfit[0]='separates';outfit[6]='waistcoat_teal';outfit[7]='bottom_rose';outfit[8]='outer_ruby';
 assert.equal(c.validLook('a',outfit,now),true);
 assert.equal(c.validLook('b',outfit,now),false);s.db.close();
});
