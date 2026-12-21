import {DatabaseSync} from 'node:sqlite';
import {createHash,createHmac,randomBytes,timingSafeEqual} from 'node:crypto';
import {packages,items} from './catalog.mjs';
const hash=s=>createHash('sha256').update(s).digest('hex');
export class Store {
 constructor(path,secret,google){
  if(!secret || secret.length<32)throw Error('Account secret must have at least 32 characters');
  this.db=new DatabaseSync(path);this.secret=secret;this.google=google;
  this.db.exec(`PRAGMA journal_mode=WAL;
  CREATE TABLE IF NOT EXISTS accounts(id TEXT PRIMARY KEY, auth_hash TEXT UNIQUE NOT NULL, balance INTEGER NOT NULL DEFAULT 0 CHECK(balance>=0));
  CREATE TABLE IF NOT EXISTS purchases(token_hash TEXT PRIMARY KEY, account TEXT NOT NULL, sku TEXT NOT NULL, token TEXT NOT NULL, consumed INTEGER NOT NULL DEFAULT 0);
  CREATE TABLE IF NOT EXISTS inventory(account TEXT NOT NULL, item TEXT NOT NULL, PRIMARY KEY(account,item));`);
 }
 provision(id){
  if(!/^[a-zA-Z0-9_-]{1,64}$/.test(id))throw Error('Invalid account');
  const token=randomBytes(32).toString('base64url');
  this.db.prepare('INSERT INTO accounts(id,auth_hash) VALUES(?,?)').run(id,hash(token));return token;
 }
 rotate(id){
  const token=randomBytes(32).toString('base64url');
  const r=this.db.prepare('UPDATE accounts SET auth_hash=? WHERE id=?').run(hash(token),id);
  if(r.changes!==1)throw Error('Unknown account');
  return token;
 }
 account(token){if(typeof token!=='string'||token.length>128)return null;return this.db.prepare('SELECT id FROM accounts WHERE auth_hash=?').get(hash(token))?.id||null}
 obfuscated(id){return createHmac('sha256',this.secret).update(id).digest('hex')}
 wallet(id){
  const a=this.db.prepare('SELECT balance FROM accounts WHERE id=?').get(id);if(!a)throw Error('Unknown account');
  return {balance:a.balance,accountId:this.obfuscated(id),items:this.db.prepare('SELECT item FROM inventory WHERE account=?').all(id).map(x=>x.item)};
 }
 transaction(fn){this.db.exec('BEGIN IMMEDIATE');try{let r=fn();this.db.exec('COMMIT');return r}catch(e){this.db.exec('ROLLBACK');throw e}}
 async verify(id,sku,token){
  if(!Object.hasOwn(packages,sku)||typeof token!=='string'||token.length<8||token.length>4096)throw Error('Invalid purchase');
  const h=hash(token);
  const prior=this.db.prepare('SELECT account,sku FROM purchases WHERE token_hash=?').get(h);
  if(prior){if(prior.account!==id||prior.sku!==sku)throw Error('Purchase belongs to another account');return this.wallet(id)}
  const p=await this.google.verify(sku,token);
  if(p.purchaseState!==0 || (p.quantity??1)!==1 || p.obfuscatedExternalAccountId!==this.obfuscated(id) || p.consumptionState===1)throw Error('Purchase not eligible');
  return this.transaction(()=>{
   const seen=this.db.prepare('SELECT account,sku FROM purchases WHERE token_hash=?').get(h);
   if(seen){if(seen.account!==id||seen.sku!==sku)throw Error('Purchase belongs to another account');return this.wallet(id)}
   this.db.prepare('INSERT INTO purchases(token_hash,account,sku,token) VALUES(?,?,?,?)').run(h,id,sku,token);
   this.db.prepare('UPDATE accounts SET balance=balance+? WHERE id=?').run(packages[sku],id);
   return this.wallet(id);
  });
 }
 buy(id,item){
  if(!Object.hasOwn(items,item))throw Error('Unknown item');
  return this.transaction(()=>{
   if(this.db.prepare('SELECT 1 FROM inventory WHERE account=? AND item=?').get(id,item))return this.wallet(id);
   const r=this.db.prepare('UPDATE accounts SET balance=balance-? WHERE id=? AND balance>=?').run(items[item],id,items[item]);
   if(r.changes!==1)throw Error('Insufficient balance');
   this.db.prepare('INSERT INTO inventory VALUES(?,?)').run(id,item);return this.wallet(id);
  });
 }
 async drain(){
  for(const p of this.db.prepare('SELECT token_hash,sku,token FROM purchases WHERE consumed=0').all()){
   try{await this.google.consume(p.sku,p.token);this.db.prepare("UPDATE purchases SET consumed=1,token='' WHERE token_hash=?").run(p.token_hash)}catch{ /* retry on next run */ }
  }
 }
}
