import {DatabaseSync} from 'node:sqlite';
import {mkdtempSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {items} from './catalog.mjs';
import test from 'node:test';
import assert from 'node:assert/strict';
import {Store} from './store.mjs';
test('verified purchases, replay protection, spending and retry',async()=>{
 let consumed=0,record;
 const google={verify:async()=>record,consume:async()=>{consumed++}};
 const s=new Store(':memory:','x'.repeat(32),google);
 const a=s.provision('alice'),b=s.provision('bob');
 assert.equal(s.account(a),'alice');assert.equal(s.account(b),'bob');assert.equal(s.account('bad'),null);
 record={purchaseState:2,obfuscatedExternalAccountId:s.obfuscated('alice')};
 await assert.rejects(s.verify('alice','gems_100','test-token-1'));
 record.purchaseState=0;
 await assert.rejects(s.verify('bob','gems_100','test-token-1'));
 await assert.rejects(s.verify('alice','unknown','test-token-1'));
 const results=await Promise.all([s.verify('alice','gems_300','test-token-1'),s.verify('alice','gems_300','test-token-1')]);
 assert.equal(results[1].balance,300);
 await assert.rejects(s.verify('bob','gems_300','test-token-1'));
 await assert.rejects(s.verify('alice','gems_100','test-token-1'));
 assert.equal(s.buy('alice','store_solstice').balance,120);
 assert.equal(s.buy('alice','store_solstice').balance,120);
 assert.throws(()=>s.buy('alice','store_velvet'));
 assert.equal(s.wallet('bob').balance,0);
 await s.drain();await s.drain();assert.equal(consumed,1);
 assert.equal((await s.verify('alice','gems_300','test-token-1')).balance,120);
 s.db.close();
});
test('refund reconciliation is idempotent and accounts for spent credit',async()=>{
 let fail=true;
 const google={verify:async()=>({purchaseState:0}),consume:async()=>{},
  voided:async(_start,_end,token)=>{
   if(!token)return {voidedPurchases:[{purchaseToken:'purchase-1'}],tokenPagination:{nextPageToken:'next'}};
   if(fail)throw Error('offline');
   return {voidedPurchases:[{purchaseToken:'unknown-token'}]};
  }};
 const s=new Store(':memory:','x'.repeat(32),google);s.provision('alice');
 google.verify=async()=>({purchaseState:0,obfuscatedExternalAccountId:s.obfuscated('alice')});
 await s.verify('alice','gems_300','purchase-1');
 s.buy('alice','store_solstice');
 await assert.rejects(s.reconcile(1800000000000));
 assert.equal(s.wallet('alice').balance,0);
 assert.equal(s.db.prepare('SELECT amount FROM account_debt WHERE account=?').get('alice').amount,180);
 assert.equal(s.db.prepare('SELECT * FROM reconciliation_state').get(),undefined);
 fail=false;
 assert.equal((await s.reconcile(1800000000000)).count,1);
 assert.equal((await s.reconcile(1800000000001)).count,0);
 await assert.rejects(s.verify('alice','gems_300','purchase-1'));
 await assert.rejects(s.verify('alice','gems_100','unknown-token'));
 await s.verify('alice','gems_300','purchase-2');
 assert.equal(s.wallet('alice').balance,120);
 assert.equal(s.db.prepare('SELECT amount FROM account_debt WHERE account=?').get('alice').amount,0);
 s.db.close();
});
test('recovery rotates credentials and recovery codes without changing balances',async()=>{
 const s=new Store(':memory:','x'.repeat(32),{verify:async()=>({purchaseState:0})});
 const a=s.register();
 assert.equal(s.account(a.token),a.id);
 s.db.prepare('UPDATE accounts SET balance=123 WHERE id=?').run(a.id);
 const b=s.recoverAccount(a.recovery);
 assert.equal(b.id,a.id);assert.equal(s.account(a.token),null);
 assert.equal(s.account(b.token),a.id);assert.equal(s.wallet(a.id).balance,123);
 assert.throws(()=>s.recoverAccount(a.recovery));
 assert.throws(()=>s.recoverAccount('invalid'));
 const code=s.recoveryCode(a.id);assert.throws(()=>s.recoverAccount(b.recovery));
 assert.equal(s.recoverAccount(code).id,a.id);
 s.db.close();
});


test('wallet revisions track balance, inventory and refunds without replay increments',async()=>{
 const s=new Store(':memory:','x'.repeat(32),{verify:async()=>({purchaseState:0,quantity:1,obfuscatedExternalAccountId:s.obfuscated('alice')})});
 s.provision('alice');
 assert.equal(s.wallet('alice').revision,0);
 assert.deepEqual(s.wallet('alice').storePrices,items);
 await s.verify('alice','gems_100','token-revision');
 const credited=s.wallet('alice');
 assert.ok(credited.revision>0);
 await s.verify('alice','gems_100','token-revision');
 assert.equal(s.wallet('alice').revision,credited.revision);
 s.db.prepare('UPDATE accounts SET balance=1000 WHERE id=?').run('alice');
 const before=s.wallet('alice').revision;
 const item=Object.keys(items)[0];
 const bought=s.buy('alice',item);
 assert.ok(bought.revision>before);
 assert.equal(s.buy('alice',item).revision,bought.revision);
 s.voidPurchase('token-revision');
 assert.ok(s.wallet('alice').revision>bought.revision);
 s.db.close();
});

test('existing wallets retain balances when revision tracking is installed',()=>{
 const dir=mkdtempSync(join(tmpdir(),'atelier-wallet-')),path=join(dir,'legacy.sqlite');
 try{
  const legacy=new DatabaseSync(path);
  legacy.exec("CREATE TABLE accounts(id TEXT PRIMARY KEY,auth_hash TEXT UNIQUE NOT NULL,balance INTEGER NOT NULL DEFAULT 0 CHECK(balance>=0)); INSERT INTO accounts VALUES('legacy','hash',42)");
  legacy.close();
  const s=new Store(path,'x'.repeat(32),null);
  assert.equal(s.wallet('legacy').balance,42);
  assert.equal(s.wallet('legacy').revision,0);
  s.db.prepare('UPDATE accounts SET balance=43 WHERE id=?').run('legacy');
  assert.equal(s.wallet('legacy').balance,43);
  assert.ok(s.wallet('legacy').revision>0);
  s.db.close();
 }finally{rmSync(dir,{recursive:true,force:true})}
});
