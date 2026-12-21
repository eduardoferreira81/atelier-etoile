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
   digest TEXT NOT NULL, updated INTEGER NOT NULL);`);
 }
 read(account){
  const row=this.db.prepare('SELECT revision,snapshot,digest,updated FROM cloud_saves WHERE account=?').get(account);
  if(!row)return {revision:0};
  if(digest(row.snapshot)!==row.digest)throw Error('Damaged cloud save');
  return row;
 }
 write(account,revision,snapshot,now=Date.now()){
  if(!Number.isSafeInteger(revision)||revision<0||typeof snapshot!=='string'||
    Buffer.byteLength(snapshot,'utf8')>MAX_SNAPSHOT_BYTES||
    !snapshot.startsWith('[storage]')||!snapshot.includes('sha256='))throw Error('Invalid snapshot');
  return this.store.transaction(()=>{
   const old=this.read(account);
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
