import {readFileSync} from 'node:fs';
const content=JSON.parse(readFileSync(new URL('../content/game.json',import.meta.url)));
const items=new Map(content.CATALOG.map(i=>[i.id,i]));
// UTC weekly rounds. Only server time determines the phase.
const WEEK=604800, SUBMIT=345600, VOTE=259200;
const epoch=Date.UTC(2026,0,5)/1000;
const free=new Set(['rose','lilac','classic','none','palace','empty','separates','none_top','none_bottom','none_outer','none_makeup','none_head','none_hosiery','none_hand','top_rose','bottom_rose']);
const themes=['Jardim de inverno','Baile das estrelas','Viagem a Lúmen','Elegância de jade'];
export function roundAt(ms=Date.now()){
 const t=Math.floor(ms/1000), n=Math.floor((t-epoch)/WEEK), elapsed=t-(epoch+n*WEEK);
 return {id:n,theme:themes[((n%themes.length)+themes.length)%themes.length],phase:elapsed<SUBMIT?'submit':'vote',
  endsAt:(epoch+n*WEEK+(elapsed<SUBMIT?SUBMIT:SUBMIT+VOTE))*1000};
}
export class Competition {
 constructor(store){
  this.store=store;this.db=store.db;
  this.db.exec(`CREATE TABLE IF NOT EXISTS competition_entries(
   id INTEGER PRIMARY KEY, round INTEGER NOT NULL, account TEXT NOT NULL, look TEXT NOT NULL,
   UNIQUE(round,account));
   CREATE TABLE IF NOT EXISTS competition_votes(
   round INTEGER NOT NULL, voter TEXT NOT NULL, entry INTEGER NOT NULL,
   PRIMARY KEY(round,voter), FOREIGN KEY(entry) REFERENCES competition_entries(id));`);
 }
 validLook(id,look){
  if(!Array.isArray(look)||look.length!==content.STYLE_SLOTS.length)return false;
  const owned=new Set([...free,...this.store.wallet(id).items]);
  if(!look.every((x,c)=>typeof x==='string'&&owned.has(x)&&items.get(x)?.cat===c))return false;
  return look[0]==='separates' ? look[6]!=='none_top'&&look[7]!=='none_bottom' : look[6]==='none_top'&&look[7]==='none_bottom';
 }
 view(id,now=Date.now()){
  const r=roundAt(now);
  const mine=this.db.prepare('SELECT id,look FROM competition_entries WHERE round=? AND account=?').get(r.id,id);
  const vote=this.db.prepare('SELECT entry FROM competition_votes WHERE round=? AND voter=?').get(r.id,id);
  // Entries are revealed only once submissions close.
  const entries=r.phase==='vote'?this.db.prepare('SELECT id,look FROM competition_entries WHERE round=? ORDER BY id LIMIT 200').all(r.id)
   .map(e=>({id:e.id,look:JSON.parse(e.look),mine:e.id===mine?.id})):[];
  return {...r,submitted:!!mine,voted:!!vote,entries};
 }
 submit(id,look,now=Date.now()){
  const r=roundAt(now);
  if(r.phase!=='submit'||!this.validLook(id,look))throw Error('Invalid submission');
  this.store.transaction(()=>this.db.prepare('INSERT INTO competition_entries(round,account,look) VALUES(?,?,?) ON CONFLICT(round,account) DO UPDATE SET look=excluded.look').run(r.id,id,JSON.stringify(look)));
  return this.view(id,now);
 }
 vote(id,entry,now=Date.now()){
  const r=roundAt(now);
  if(r.phase!=='vote'||!Number.isSafeInteger(entry))throw Error('Invalid vote');
  this.store.transaction(()=>{
   const e=this.db.prepare('SELECT account FROM competition_entries WHERE id=? AND round=?').get(entry,r.id);
   if(!e||e.account===id)throw Error('Invalid entry');
   this.db.prepare('INSERT INTO competition_votes(round,voter,entry) VALUES(?,?,?)').run(r.id,id,entry);
  });
  return this.view(id,now);
 }
}
