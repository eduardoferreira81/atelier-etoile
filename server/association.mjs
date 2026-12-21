import {randomBytes} from 'node:crypto';

// Membership and contributions are authoritative and scoped to the authenticated account.
export class Association {
 constructor(store,campaign){
  this.store=store;this.db=store.db;this.campaign=campaign;
  this.db.exec(`
   CREATE TABLE IF NOT EXISTS associations(id TEXT PRIMARY KEY,name TEXT NOT NULL,name_key TEXT UNIQUE NOT NULL,leader TEXT NOT NULL,invite TEXT UNIQUE NOT NULL);
   CREATE TABLE IF NOT EXISTS association_members(account TEXT PRIMARY KEY,association TEXT NOT NULL,joined INTEGER NOT NULL);
   CREATE TABLE IF NOT EXISTS association_contributions(account TEXT NOT NULL,mission TEXT NOT NULL,association TEXT NOT NULL,week INTEGER NOT NULL,PRIMARY KEY(account,mission));
   CREATE TABLE IF NOT EXISTS association_weekly_contributions(account TEXT NOT NULL,mission TEXT NOT NULL,association TEXT NOT NULL,week INTEGER NOT NULL,PRIMARY KEY(account,mission,week));
   INSERT OR IGNORE INTO association_weekly_contributions SELECT account,mission,association,week FROM association_contributions;
   CREATE TABLE IF NOT EXISTS association_claims(account TEXT NOT NULL,week INTEGER NOT NULL,PRIMARY KEY(account,week));
  `);
  campaign.onWin=(account,mission,now)=>{
   const m=this.db.prepare('SELECT association FROM association_members WHERE account=?').get(account);
   if(m)this.db.prepare('INSERT OR IGNORE INTO association_weekly_contributions VALUES(?,?,?,?)').run(account,mission,m.association,this.week(now));
  };
 }
 week(now){return Math.floor((now+3*86400000)/(7*86400000))}
 code(){return randomBytes(12).toString('base64url')}
 membership(id){return this.db.prepare('SELECT a.* FROM associations a JOIN association_members m ON a.id=m.association WHERE m.account=?').get(id)}
 view(id,now=Date.now()){
  const a=this.membership(id);
  if(!a)return {member:false};
  const members=this.db.prepare('SELECT account FROM association_members WHERE association=? ORDER BY joined,rowid').all(a.id);
  const count=this.db.prepare('SELECT COUNT(*) AS n FROM association_weekly_contributions WHERE association=? AND week=?').get(a.id,this.week(now)).n;
  const week=this.week(now);
  const contributors=this.db.prepare('SELECT COUNT(DISTINCT account) n FROM association_weekly_contributions WHERE association=? AND week=?').get(a.id,week).n;
  const contributed=!!this.db.prepare('SELECT 1 FROM association_weekly_contributions WHERE association=? AND week=? AND account=?').get(a.id,week,id);
  const claimed=!!this.db.prepare('SELECT 1 FROM association_claims WHERE account=? AND week=?').get(id,week);
  return {member:true,name:a.name,leader:a.leader===id,invite:a.leader===id?a.invite:null,
   members:members.map(m=>({name:'Estilista '+this.store.obfuscated(m.account).slice(0,6).toUpperCase(),leader:m.account===a.leader,you:m.account===id})),
   progress:count,goal:20,contributors,claimed,canClaim:count>=20&&contributors>=2&&contributed&&!claimed,resets:(week*7+4)*86400000};
 }
 change(id,action,value,now=Date.now()){
  return this.store.transaction(()=>{
   const current=this.membership(id);
   if(action==='create'){
    if(current||typeof value!=='string')throw Error('Invalid membership');
    const name=value.trim().normalize('NFC');
    if(!/^[\p{L}\p{N} ]{3,24}$/u.test(name))throw Error('Invalid name');
    const key=name.toLocaleLowerCase('pt-BR');
    if(this.db.prepare('SELECT 1 FROM associations WHERE name_key=?').get(key))throw Error('Name unavailable');
    const group=randomBytes(16).toString('hex');
    this.db.prepare('INSERT INTO associations VALUES(?,?,?,?,?)').run(group,name,key,id,this.code());
    this.db.prepare('INSERT INTO association_members VALUES(?,?,?)').run(id,group,now);
   }else if(action==='join'){
    if(current||typeof value!=='string'||value.length!==16)throw Error('Invalid invite');
    const a=this.db.prepare('SELECT id FROM associations WHERE invite=?').get(value);
    if(!a||this.db.prepare('SELECT COUNT(*) AS n FROM association_members WHERE association=?').get(a.id).n>=20)throw Error('Unavailable association');
    this.db.prepare('INSERT INTO association_members VALUES(?,?,?)').run(id,a.id,now);
   }else if(action==='leave'){
    if(!current)throw Error('Not a member');
    this.db.prepare('DELETE FROM association_members WHERE account=?').run(id);
    const next=this.db.prepare('SELECT account FROM association_members WHERE association=? ORDER BY joined,rowid LIMIT 1').get(current.id);
    if(!next)this.db.prepare('DELETE FROM associations WHERE id=?').run(current.id);
    else if(current.leader===id)this.db.prepare('UPDATE associations SET leader=?,invite=? WHERE id=?').run(next.account,this.code(),current.id);
   }else if(action==='claim'){
    if(!current||!this.view(id,now).canClaim)throw Error('Reward unavailable');
    this.campaign.ensure(id,now);
    this.db.prepare('INSERT INTO association_claims VALUES(?,?)').run(id,this.week(now));
    this.db.prepare('UPDATE campaign_rewards SET ribbons=ribbons+3 WHERE account=?').run(id);
   }else if(action==='rotate'){
    if(!current||current.leader!==id)throw Error('Leader required');
    this.db.prepare('UPDATE associations SET invite=? WHERE id=?').run(this.code(),current.id);
   }else throw Error('Unknown action');
   return this.view(id,now);
  });
 }
}
