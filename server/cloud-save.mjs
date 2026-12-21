import {createHash} from 'node:crypto';
const digest=s=>createHash('sha256').update(s,'utf8').digest('hex');
export const MAX_SNAPSHOT_BYTES=1024*1024;
// Snapshots are private backups of local progress. They never authorize purchases.
export class CloudSave {
 constructor(store){
  this.store=store;this.db=store.db;
  this.db.exec(`CREATE TABLE IF NOT EXISTS cloud_saves(
   account TEXT PRIMARY KEY, revision INTEGER NOT NULL, snapshot TEXT NOT NULL,
   digest TEXT NOT NULL, updated INTEGER NOT NULL);
   CREATE TABLE IF NOT EXISTS cloud_save_previous(
   account TEXT PRIMARY KEY, revision INTEGER NOT NULL, snapshot TEXT NOT NULL,
   digest TEXT NOT NULL, updated INTEGER NOT NULL);
  CREATE TABLE IF NOT EXISTS cloud_save_quarantine(
   account TEXT NOT NULL, revision INTEGER NOT NULL, snapshot TEXT NOT NULL,
   digest TEXT NOT NULL, updated INTEGER NOT NULL, PRIMARY KEY(account,revision));`);
 }
 read(account){
  const row=this.db.prepare('SELECT revision,snapshot,digest,updated FROM cloud_saves WHERE account=?').get(account);
  if(!row)return {revision:0};
  if(digest(row.snapshot)!==row.digest)return {revision:row.revision,damaged:true,previousAvailable:!!this.previous(account)};
  return row;
 }
 previous(account){
  const row=this.db.prepare('SELECT revision,snapshot,digest,updated FROM cloud_save_previous WHERE account=?').get(account);
  return row&&digest(row.snapshot)===row.digest?row:null;
 }
 recover(account,revision,now=Date.now()){
  if(!Number.isSafeInteger(revision)||revision<1)throw Error('Invalid revision');
  return this.store.transaction(()=>{
   const row=this.db.prepare('SELECT * FROM cloud_saves WHERE account=?').get(account);
   if(!row||row.revision!==revision)return {conflict:true,revision:row?.revision||0};
   const prev=this.previous(account);
   if(!prev)throw Error('No valid previous generation');
   // Keep the displaced generation even when it fails its checksum.
   this.db.prepare('INSERT OR REPLACE INTO cloud_save_quarantine VALUES(?,?,?,?,?)')
    .run(account,row.revision,row.snapshot,row.digest,row.updated);
   this.db.prepare('UPDATE cloud_saves SET revision=?,snapshot=?,digest=?,updated=? WHERE account=?')
    .run(revision+1,prev.snapshot,prev.digest,now,account);
   return {revision:revision+1,digest:prev.digest,updated:now};
  });
 }
 write(account,revision,snapshot,now=Date.now()){
  if(!Number.isSafeInteger(revision)||revision<0||typeof snapshot!=='string'||
    Buffer.byteLength(snapshot,'utf8')>MAX_SNAPSHOT_BYTES||
    !snapshot.startsWith('[storage]')||!snapshot.includes('sha256='))throw Error('Invalid snapshot');
  return this.store.transaction(()=>{
   const old=this.read(account);
   if(old.damaged)throw Error('Recover damaged cloud save first');
   if(old.revision!==revision)return {conflict:true,revision:old.revision};
   if(old.revision){
    this.db.prepare('INSERT OR REPLACE INTO cloud_save_previous VALUES(?,?,?,?,?)')
     .run(account,old.revision,old.snapshot,old.digest,old.updated);
   }
   const next={revision:revision+1,snapshot,digest:digest(snapshot),updated:now};
   this.db.prepare('INSERT OR REPLACE INTO cloud_saves VALUES(?,?,?,?,?)')
    .run(account,next.revision,next.snapshot,next.digest,next.updated);
   return {revision:next.revision,digest:next.digest,updated:next.updated};
  });
 }
}
