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
  CREATE TABLE IF NOT EXISTS inventory(account TEXT NOT NULL, item TEXT NOT NULL, PRIMARY KEY(account,item));
  CREATE TABLE IF NOT EXISTS voided_purchases(token_hash TEXT PRIMARY KEY, observed INTEGER NOT NULL);
  CREATE TABLE IF NOT EXISTS account_debt(account TEXT PRIMARY KEY, amount INTEGER NOT NULL CHECK(amount>=0));
  CREATE TABLE IF NOT EXISTS reconciliation_state(key TEXT PRIMARY KEY, value INTEGER NOT NULL);
  CREATE TABLE IF NOT EXISTS account_recovery(account TEXT PRIMARY KEY, code_hash TEXT UNIQUE NOT NULL);
  CREATE TABLE IF NOT EXISTS wallet_versions(account TEXT PRIMARY KEY, revision INTEGER NOT NULL);
  CREATE TRIGGER IF NOT EXISTS wallet_balance AFTER UPDATE OF balance ON accounts WHEN OLD.balance != NEW.balance BEGIN
   INSERT INTO wallet_versions VALUES(NEW.id,1) ON CONFLICT(account) DO UPDATE SET revision=revision+1;
  END;
  CREATE TRIGGER IF NOT EXISTS wallet_item_insert AFTER INSERT ON inventory BEGIN
   INSERT INTO wallet_versions VALUES(NEW.account,1) ON CONFLICT(account) DO UPDATE SET revision=revision+1;
  END;
  CREATE TRIGGER IF NOT EXISTS wallet_item_delete AFTER DELETE ON inventory BEGIN
   INSERT INTO wallet_versions VALUES(OLD.account,1) ON CONFLICT(account) DO UPDATE SET revision=revision+1;
  END;
  CREATE TRIGGER IF NOT EXISTS wallet_debt_insert AFTER INSERT ON account_debt BEGIN
   INSERT INTO wallet_versions VALUES(NEW.account,1) ON CONFLICT(account) DO UPDATE SET revision=revision+1;
  END;
  CREATE TRIGGER IF NOT EXISTS wallet_debt_update AFTER UPDATE OF amount ON account_debt WHEN OLD.amount != NEW.amount BEGIN
   INSERT INTO wallet_versions VALUES(NEW.account,1) ON CONFLICT(account) DO UPDATE SET revision=revision+1;
  END;
  CREATE TRIGGER IF NOT EXISTS wallet_debt_delete AFTER DELETE ON account_debt BEGIN
   INSERT INTO wallet_versions VALUES(OLD.account,1) ON CONFLICT(account) DO UPDATE SET revision=revision+1;
  END;`);
 }
 provision(id){
  if(!/^[a-zA-Z0-9_-]{1,64}$/.test(id))throw Error('Invalid account');
  const token=randomBytes(32).toString('base64url');
  this.db.prepare('INSERT INTO accounts(id,auth_hash) VALUES(?,?)').run(id,hash(token));return token;
 }
 register(){
  return this.transaction(()=>{
   const id='player_'+randomBytes(16).toString('hex');
   const token=this.provision(id),recovery=randomBytes(32).toString('base64url');
   this.db.prepare('INSERT INTO account_recovery VALUES(?,?)').run(id,hash(recovery));
   return {id,token,recovery};
  });
 }
 recoveryCode(id){
  return this.transaction(()=>{
   if(!this.db.prepare('SELECT 1 FROM accounts WHERE id=?').get(id))throw Error('Unknown account');
   const recovery=randomBytes(32).toString('base64url');
   this.db.prepare('INSERT INTO account_recovery VALUES(?,?) ON CONFLICT(account) DO UPDATE SET code_hash=excluded.code_hash').run(id,hash(recovery));
   return recovery;
  });
 }
 recoverAccount(code){
  if(typeof code!=='string'||code.length!==43)throw Error('Invalid recovery');
  return this.transaction(()=>{
   const row=this.db.prepare('SELECT account FROM account_recovery WHERE code_hash=?').get(hash(code));
   if(!row)throw Error('Invalid recovery');
   const token=this.rotate(row.account),recovery=randomBytes(32).toString('base64url');
   this.db.prepare('UPDATE account_recovery SET code_hash=? WHERE account=?').run(hash(recovery),row.account);
   return {id:row.account,token,recovery};
  });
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
  return {storePrices:items,revision:this.db.prepare('SELECT revision FROM wallet_versions WHERE account=?').get(id)?.revision||0,balance:a.balance,debt:this.db.prepare('SELECT amount FROM account_debt WHERE account=?').get(id)?.amount||0,accountId:this.obfuscated(id),items:this.db.prepare('SELECT item FROM inventory WHERE account=?').all(id).map(x=>x.item)};
 }
 transaction(fn){this.db.exec('BEGIN IMMEDIATE');try{let r=fn();this.db.exec('COMMIT');return r}catch(e){this.db.exec('ROLLBACK');throw e}}
 async verify(id,sku,token){
  if(!Object.hasOwn(packages,sku)||typeof token!=='string'||token.length<8||token.length>4096)throw Error('Invalid purchase');
  const h=hash(token);
  if(this.db.prepare('SELECT 1 FROM voided_purchases WHERE token_hash=?').get(h))throw Error('Purchase refunded');
  const prior=this.db.prepare('SELECT account,sku FROM purchases WHERE token_hash=?').get(h);
  if(prior){if(prior.account!==id||prior.sku!==sku)throw Error('Purchase belongs to another account');return this.wallet(id)}
  const p=await this.google.verify(sku,token);
  if(p.purchaseState!==0 || (p.quantity??1)!==1 || p.obfuscatedExternalAccountId!==this.obfuscated(id) || p.consumptionState===1)throw Error('Purchase not eligible');
  return this.transaction(()=>{
   if(this.db.prepare('SELECT 1 FROM voided_purchases WHERE token_hash=?').get(h))throw Error('Purchase refunded');
   const seen=this.db.prepare('SELECT account,sku FROM purchases WHERE token_hash=?').get(h);
   if(seen){if(seen.account!==id||seen.sku!==sku)throw Error('Purchase belongs to another account');return this.wallet(id)}
   this.db.prepare('INSERT INTO purchases(token_hash,account,sku,token) VALUES(?,?,?,?)').run(h,id,sku,token);
   const debt=this.db.prepare('SELECT amount FROM account_debt WHERE account=?').get(id)?.amount||0;
   const repaid=Math.min(debt,packages[sku]);
   if(repaid)this.db.prepare('UPDATE account_debt SET amount=amount-? WHERE account=?').run(repaid,id);
   this.db.prepare('UPDATE accounts SET balance=balance+? WHERE id=?').run(packages[sku]-repaid,id);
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
 // Refunds are idempotent. Already spent currency becomes debt repaid by future purchases.
 voidPurchase(token,now=Date.now()){
  if(typeof token!=='string'||!token.length||token.length>4096)throw Error('Invalid voided token');
  const h=hash(token);
  return this.transaction(()=>{
   if(this.db.prepare('SELECT 1 FROM voided_purchases WHERE token_hash=?').get(h))return false;
   this.db.prepare('INSERT INTO voided_purchases VALUES(?,?)').run(h,now);
   const p=this.db.prepare('SELECT account,sku FROM purchases WHERE token_hash=?').get(h);
   if(!p)return true;
   const amount=packages[p.sku];
   if(!Number.isSafeInteger(amount))throw Error('Unknown historical SKU');
   const balance=this.db.prepare('SELECT balance FROM accounts WHERE id=?').get(p.account).balance;
   const debit=Math.min(balance,amount),debt=amount-debit;
   this.db.prepare('UPDATE accounts SET balance=balance-? WHERE id=?').run(debit,p.account);
   if(debt)this.db.prepare('INSERT INTO account_debt VALUES(?,?) ON CONFLICT(account) DO UPDATE SET amount=amount+excluded.amount').run(p.account,debt);
   this.db.prepare("UPDATE purchases SET consumed=1,token='' WHERE token_hash=?").run(h);
   return true;
  });
 }
 async reconcile(now=Date.now()){
  const day=86400000;
  const last=this.db.prepare("SELECT value FROM reconciliation_state WHERE key='voided_until'").get()?.value;
  if(last&&now<=last)return {skipped:true};
  const start=Math.max(now-29*day,last?last-day:0);
  const gap=!!last&&last<now-29*day;
  let token=null,count=0;const seen=new Set();
  do{
   const page=await this.google.voided(start,now,token);
   for(const p of page.voidedPurchases||[])if(this.voidPurchase(p.purchaseToken,now))count++;
   token=page.tokenPagination?.nextPageToken||null;
   if(token&&seen.has(token))throw Error('Repeated pagination token');
   if(token)seen.add(token);
  }while(token);
  // Checkpoint only after every page succeeds. Overlap handles delayed records.
  this.db.prepare("INSERT INTO reconciliation_state VALUES('voided_until',?) ON CONFLICT(key) DO UPDATE SET value=MAX(value,excluded.value)").run(now);
  return {count,gap};
 }
 async drain(){
  for(const p of this.db.prepare('SELECT token_hash,sku,token FROM purchases WHERE consumed=0').all()){
   try{await this.google.consume(p.sku,p.token);this.db.prepare("UPDATE purchases SET consumed=1,token='' WHERE token_hash=?").run(p.token_hash)}catch{ /* retry on next run */ }
  }
 }
}
