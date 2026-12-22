import {expandLoadout} from './loadout.mjs';
import {readFileSync} from 'node:fs';
const content=JSON.parse(readFileSync(new URL('../content/game.json',import.meta.url)));
const items=new Map(content.CATALOG.map(i=>[i.id,i]));
// UTC weekly rounds. Only server time determines the phase.
const WEEK=604800, SUBMIT=345600, VOTE=259200;
const epoch=Date.UTC(2026,0,5)/1000;
const free=new Set([...content.STYLE_SLOTS.map(s=>s.empty),'rose','lilac','classic','none','palace','empty','separates','none_top','none_bottom','none_outer','none_makeup','none_head','none_hosiery','none_hand','top_rose','bottom_rose']);
const themes=['Jardim de inverno','Baile das estrelas','Viagem a Lúmen','Elegância de jade'];
export function roundAt(ms=Date.now()){
 const t=Math.floor(ms/1000), n=Math.floor((t-epoch)/WEEK), elapsed=t-(epoch+n*WEEK);
 return {id:n,theme:themes[((n%themes.length)+themes.length)%themes.length],phase:elapsed<SUBMIT?'submit':'vote',
  endsAt:(epoch+n*WEEK+(elapsed<SUBMIT?SUBMIT:SUBMIT+VOTE))*1000};
}
export class Competition {
 constructor(store,campaign=null){
  this.store=store;this.db=store.db;this.campaign=campaign;
  this.db.function('competition_sort_key',{deterministic:true},account=>this.store.obfuscated('leaderboard:'+account));
  this.db.exec(`CREATE TABLE IF NOT EXISTS competition_entries(
   id INTEGER PRIMARY KEY, round INTEGER NOT NULL, account TEXT NOT NULL, look TEXT NOT NULL,
   UNIQUE(round,account));
   CREATE TABLE IF NOT EXISTS competition_votes(
   round INTEGER NOT NULL, voter TEXT NOT NULL, entry INTEGER NOT NULL,
   PRIMARY KEY(round,voter), FOREIGN KEY(entry) REFERENCES competition_entries(id));
   CREATE TABLE IF NOT EXISTS competition_reports(entry INTEGER NOT NULL,reporter TEXT NOT NULL,
    reason TEXT NOT NULL,created INTEGER NOT NULL,PRIMARY KEY(entry,reporter));
   CREATE TABLE IF NOT EXISTS competition_moderation(entry INTEGER PRIMARY KEY,hidden INTEGER NOT NULL,
    reason TEXT NOT NULL,updated INTEGER NOT NULL);
   CREATE TABLE IF NOT EXISTS competition_moderation_log(id INTEGER PRIMARY KEY,entry INTEGER NOT NULL,
    hidden INTEGER NOT NULL,reason TEXT NOT NULL,updated INTEGER NOT NULL);
   CREATE TABLE IF NOT EXISTS competition_settled(round INTEGER PRIMARY KEY,settled INTEGER NOT NULL);
   CREATE TABLE IF NOT EXISTS competition_awards(entry INTEGER PRIMARY KEY,round INTEGER NOT NULL,account TEXT NOT NULL,
    votes INTEGER NOT NULL,rank INTEGER NOT NULL,points INTEGER NOT NULL,claimed INTEGER NOT NULL DEFAULT 0);`);
  if(!this.db.prepare('PRAGMA table_info(competition_entries)').all().some(c=>c.name==='makeup'))
   this.db.exec('ALTER TABLE competition_entries ADD COLUMN makeup TEXT');
  if(!this.db.prepare('PRAGMA table_info(competition_entries)').all().some(c=>c.name==='dyes'))
   this.db.exec('ALTER TABLE competition_entries ADD COLUMN dyes TEXT');
 }
 validMakeup(look,makeup){
  if(makeup==null)return true;
  if(typeof makeup!=='object'||Array.isArray(makeup)||!items.get(look[9])?.makeup)return false;
  if(Object.keys(makeup).some(k=>!['lip','eye','strength','lip_strength','eye_strength','blush','blush_strength'].includes(k)))return false;
  const unit=n=>typeof n==='number'&&Number.isFinite(n)&&n>=0&&n<=1;
  const color=c=>Array.isArray(c)&&c.length===3&&c.every(unit);
  return [makeup.lip,makeup.eye].every(color)&&unit(makeup.strength)&&
   (makeup.blush===undefined||color(makeup.blush))&&
   ['lip_strength','eye_strength','blush_strength'].every(k=>makeup[k]===undefined||unit(makeup[k]));
 }
 readMakeup(text){return text?JSON.parse(text):null}
 eligible(id,now=Date.now()){
  return !this.campaign||this.campaign.state(id,now).cleared.length>=2;
 }
 validLook(id,look){
  look=expandLoadout(look,content.STYLE_SLOTS);
  if(!Array.isArray(look)||look.length!==content.STYLE_SLOTS.length)return false;
  if(this.campaign)return this.campaign.validLook(id,look);
  const owned=new Set([...free,...this.store.wallet(id).items]);
  if(!look.every((x,c)=>typeof x==='string'&&owned.has(x)&&items.get(x)?.cat===c))return false;
  return look[0]==='separates' ? look[6]!=='none_top'&&look[7]!=='none_bottom' : look[6]==='none_top'&&look[7]==='none_bottom';
 }
 view(id,now=Date.now()){
  const r=roundAt(now);
  const mine=this.db.prepare('SELECT id,look FROM competition_entries WHERE round=? AND account=?').get(r.id,id);
  const vote=this.db.prepare('SELECT entry FROM competition_votes WHERE round=? AND voter=?').get(r.id,id);
  // Stable cursor pagination prevents later entries from being hidden.
  const page=r.phase==='vote'?this.entries(id,r.id,0,now):{entries:[],nextAfter:null};
  const {entries,nextAfter}=page;
  return {...r,submitted:!!mine,voted:!!vote,eligible:this.eligible(id,now),activeDyes:this.campaign?.state(id,now).activeDyes||{},entries,nextAfter};
 }
 entries(id,round,after,now=Date.now()){
  const r=roundAt(now);
  if(r.phase!=='vote'||round!==r.id||!Number.isSafeInteger(after)||after<0)throw Error('Invalid page');
  const mine=this.db.prepare('SELECT id FROM competition_entries WHERE round=? AND account=?').get(r.id,id);
  const rows=this.db.prepare('SELECT id,look,makeup,dyes FROM competition_entries WHERE round=? AND id>? AND id NOT IN (SELECT entry FROM competition_moderation WHERE hidden=1) ORDER BY id LIMIT 101').all(r.id,after);
  const more=rows.length>100;
  const entries=rows.slice(0,100).map(e=>({id:e.id,look:expandLoadout(JSON.parse(e.look),content.STYLE_SLOTS),makeup:this.readMakeup(e.makeup),dyes:e.dyes?JSON.parse(e.dyes):{},mine:e.id===mine?.id}));
  return {entries,nextAfter:more?entries.at(-1).id:null};
 }
 // Freeze rankings before any reward can be claimed.
 settle(now=Date.now()){
  const current=roundAt(now).id;
  const rounds=this.db.prepare('SELECT DISTINCT round FROM competition_entries WHERE round<? AND round NOT IN (SELECT round FROM competition_settled) ORDER BY round').all(current);
  if(!rounds.length)return;
  this.store.transaction(()=>{
   for(const {round} of rounds){
    if(this.db.prepare('SELECT 1 FROM competition_settled WHERE round=?').get(round))continue;
    const rows=this.db.prepare('SELECT e.id,e.account,COUNT(v.voter) AS votes FROM competition_entries e LEFT JOIN competition_votes v ON v.entry=e.id AND v.round=e.round WHERE e.round=? AND e.id NOT IN (SELECT entry FROM competition_moderation WHERE hidden=1) GROUP BY e.id ORDER BY votes DESC,e.id ASC').all(round);
    let last=-1,rank=0;
    for(const [i,e] of rows.entries()){
     if(e.votes!==last){rank=i+1;last=e.votes;}
     const points=e.votes>0&&rank<=3?4-rank:0;
     this.db.prepare('INSERT OR IGNORE INTO competition_awards(entry,round,account,votes,rank,points) VALUES(?,?,?,?,?,?)')
      .run(e.id,round,e.account,e.votes,rank,points);
    }
    this.db.prepare('INSERT OR IGNORE INTO competition_settled VALUES(?,?)').run(round,now);
   }
  });
 }
 resultPage(id,round,cursor={rank:0,id:0},now=Date.now()){
  if(!Number.isSafeInteger(round)||round>=roundAt(now).id||
     !Number.isSafeInteger(cursor.rank)||cursor.rank<0||!Number.isSafeInteger(cursor.id)||cursor.id<0||
     !this.db.prepare('SELECT 1 FROM competition_settled WHERE round=?').get(round))throw Error('Invalid results page');
  const rows=this.db.prepare('SELECT a.*,e.look,e.makeup,e.dyes FROM competition_awards a JOIN competition_entries e ON e.id=a.entry WHERE a.round=? AND a.entry NOT IN (SELECT entry FROM competition_moderation WHERE hidden=1) AND (a.rank>? OR (a.rank=? AND a.entry>?)) ORDER BY a.rank,a.entry LIMIT 25')
   .all(round,cursor.rank,cursor.rank,cursor.id);
  const more=rows.length>24;
  const entries=rows.slice(0,24).map(e=>({id:e.entry,look:expandLoadout(JSON.parse(e.look),content.STYLE_SLOTS),
   makeup:this.readMakeup(e.makeup),dyes:e.dyes?JSON.parse(e.dyes):{},votes:e.votes,rank:e.rank,
   mine:e.account===id,award:e.points,rewardSeals:e.points,claimed:!!e.claimed}));
  const last=entries.at(-1);
  return {round,theme:roundAt((epoch+round*WEEK)*1000).theme,entries,
   next:more?{rank:last.rank,id:last.id}:null};
 }
 results(id,now=Date.now()){
  this.settle(now);
  const rounds=this.db.prepare('SELECT round FROM competition_settled WHERE round<? ORDER BY round DESC LIMIT 8').all(roundAt(now).id);
  return rounds.map(({round})=>this.resultPage(id,round,undefined,now));
 }
 leaderboard(id,now=Date.now(),cursor=null){
  if(cursor!==null&&(!Number.isSafeInteger(cursor.points)||cursor.points<0||
     typeof cursor.key!=='string'||!/^[a-f0-9]{64}$/.test(cursor.key)))throw Error('Invalid leaderboard cursor');
  this.settle(now);
  const sql='WITH totals AS (SELECT account,SUM(points) AS points FROM competition_awards WHERE round<? GROUP BY account), ranked AS (SELECT account,points,RANK() OVER (ORDER BY points DESC) AS rank,competition_sort_key(account) AS key FROM totals) ';
  const current=roundAt(now).id;
  const rows=cursor?
   this.db.prepare(sql+'SELECT * FROM ranked WHERE points<? OR (points=? AND key>?) ORDER BY points DESC,key LIMIT 101').all(current,cursor.points,cursor.points,cursor.key):
   this.db.prepare(sql+'SELECT * FROM ranked ORDER BY points DESC,key LIMIT 101').all(current);
  const own=this.db.prepare(sql+'SELECT * FROM ranked WHERE account=?').get(current,id);
  const format=e=>({name:'Estilista '+e.key.slice(0,12),points:e.points,rank:e.rank,mine:e.account===id});
  const entries=rows.slice(0,100).map(format),last=rows[Math.min(100,rows.length)-1];
  return {entries,mine:own?format(own):null,next:rows.length>100?{points:last.points,key:last.key}:null};
 }
 claim(id,now=Date.now()){
  if(!this.campaign)throw Error('Campaign unavailable');
  this.settle(now);
  return this.store.transaction(()=>{
   this.campaign.ensure(id,now);
   const rows=this.db.prepare('SELECT entry,points FROM competition_awards WHERE account=? AND round<? AND claimed=0 AND points>0 AND entry NOT IN (SELECT entry FROM competition_moderation WHERE hidden=1)').all(id,roundAt(now).id);
   const seals=rows.reduce((n,r)=>n+r.points,0);
   for(const r of rows)this.db.prepare('UPDATE competition_awards SET claimed=1 WHERE entry=?').run(r.entry);
   if(seals)this.db.prepare('UPDATE campaign_rewards SET seals=seals+? WHERE account=?').run(seals,id);
   return {seals,state:this.campaign.state(id,now)};
  });
 }
 report(id,entry,reason,now=Date.now()){
  const r=roundAt(now);
  if(r.phase!=='vote'||!Number.isSafeInteger(entry)||!['inappropriate','abuse','other'].includes(reason))throw Error('Invalid report');
  const e=this.db.prepare('SELECT account FROM competition_entries WHERE id=? AND round=?').get(entry,r.id);
  if(!e||e.account===id)throw Error('Invalid entry');
  this.db.prepare('INSERT OR IGNORE INTO competition_reports VALUES(?,?,?,?)').run(entry,id,reason,now);
  return {reported:true};
 }
 // Administrative command only. The audit log preserves all decisions.
 moderate(entry,hidden,reason,now=Date.now()){
  if(!Number.isSafeInteger(entry)||![0,1].includes(hidden)||!['review','abuse','inappropriate','appeal'].includes(reason))throw Error('Invalid moderation');
  return this.store.transaction(()=>{
   if(!this.db.prepare('SELECT 1 FROM competition_entries WHERE id=?').get(entry))throw Error('Unknown entry');
   this.db.prepare('INSERT INTO competition_moderation VALUES(?,?,?,?) ON CONFLICT(entry) DO UPDATE SET hidden=excluded.hidden,reason=excluded.reason,updated=excluded.updated').run(entry,hidden,reason,now);
   this.db.prepare('INSERT INTO competition_moderation_log(entry,hidden,reason,updated) VALUES(?,?,?,?)').run(entry,hidden,reason,now);
   return {entry,hidden};
  });
 }
 submit(id,look,now=Date.now(),makeup=null){
  look=expandLoadout(look,content.STYLE_SLOTS);
  const r=roundAt(now);
  if(r.phase!=='submit'||!this.eligible(id,now)||!this.validLook(id,look)||!this.validMakeup(look,makeup))throw Error('Invalid submission');
  this.store.transaction(()=>{
   const active=this.campaign?.state(id,now).activeDyes||{};
   const dyes=Object.fromEntries(look.filter(item=>Object.hasOwn(active,item)).map(item=>[item,active[item]]));
   this.db.prepare('INSERT INTO competition_entries(round,account,look,makeup,dyes) VALUES(?,?,?,?,?) ON CONFLICT(round,account) DO UPDATE SET look=excluded.look,makeup=excluded.makeup,dyes=excluded.dyes')
    .run(r.id,id,JSON.stringify(look),makeup?JSON.stringify(makeup):null,JSON.stringify(dyes));
  });
  return this.view(id,now);
 }
 vote(id,entry,now=Date.now()){
  const r=roundAt(now);
  if(r.phase!=='vote'||!this.eligible(id,now)||!Number.isSafeInteger(entry))throw Error('Invalid vote');
  this.store.transaction(()=>{
   const e=this.db.prepare('SELECT account FROM competition_entries WHERE id=? AND round=? AND id NOT IN (SELECT entry FROM competition_moderation WHERE hidden=1)').get(entry,r.id);
   if(!e||e.account===id)throw Error('Invalid entry');
   this.db.prepare('INSERT INTO competition_votes(round,voter,entry) VALUES(?,?,?)').run(r.id,id,entry);
  });
  return this.view(id,now);
 }
}
