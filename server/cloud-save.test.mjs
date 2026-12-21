import test from 'node:test';
import assert from 'node:assert/strict';
import {Store} from './store.mjs';
import {createHash} from 'node:crypto';
import {CloudSave,MAX_SNAPSHOT_BYTES} from './cloud-save.mjs';
function envelope(coins,version=5){
 const payload='[game]\n\nversion='+version+'\ncoins='+coins+'\n';
 const sha=createHash('sha256').update(payload).digest('hex');
 return '[storage]\n\nformat=1\npayload='+JSON.stringify(payload)+'\nsha256="'+sha+'"\n';
}
test('private snapshots use revision checks and preserve previous generation',()=>{
 const store=new Store(':memory:','x'.repeat(32),null);
 store.provision('a');store.provision('b');
 const cloud=new CloudSave(store),one=envelope(1),two=envelope(2);
 assert.equal(cloud.read('a').revision,0);
 assert.equal(cloud.write('a',0,one).revision,1);
 assert.equal(cloud.read('b').revision,0);
 assert.equal(cloud.write('a',0,two).conflict,true);
 assert.equal(cloud.read('a').snapshot,one);
 assert.equal(cloud.write('a',1,two).revision,2);
 assert.equal(store.db.prepare('SELECT snapshot FROM cloud_save_previous WHERE account=?').get('a').snapshot,one);
 assert.throws(()=>cloud.write('a',2,'x'.repeat(MAX_SNAPSHOT_BYTES+1)));
 assert.throws(()=>cloud.write('a',-1,one));
 assert.throws(()=>cloud.write('a',2,'[storage]\nsha256="bad"'));
 assert.throws(()=>cloud.write('a',2,envelope(3,4)));
 assert.equal(cloud.read('a').snapshot,two);
 assert.equal(store.wallet('a').balance,0);
 store.db.close();
});
test('recovery preserves damaged generation and rejects stale or foreign revisions',()=>{
 const store=new Store(':memory:','x'.repeat(32),null);
 store.provision('a');store.provision('b');
 const cloud=new CloudSave(store),one=envelope(1),two=envelope(2);
 cloud.write('a',0,one);cloud.write('a',1,two);
 store.db.prepare('UPDATE cloud_saves SET snapshot=? WHERE account=?').run('broken','a');
 assert.deepEqual(cloud.read('a'),{revision:2,damaged:true,previousAvailable:true});
 assert.throws(()=>cloud.write('a',2,one));
 assert.equal(cloud.recover('a',1).conflict,true);
 assert.equal(cloud.recover('b',2).conflict,true);
 assert.equal(cloud.recover('a',2).revision,3);
 assert.equal(cloud.read('a').snapshot,one);
 assert.equal(store.db.prepare('SELECT snapshot FROM cloud_save_quarantine WHERE account=?').get('a').snapshot,'broken');
 store.db.prepare('UPDATE cloud_save_previous SET snapshot=? WHERE account=?').run('broken','a');
 assert.throws(()=>cloud.recover('a',3));
 assert.equal(cloud.read('a').revision,3);
 store.db.close();
});
test('accepts Godot multiline ConfigFile payload and rejects tampering',()=>{
 const store=new Store(':memory:','x'.repeat(32),null);store.provision('a');
 const cloud=new CloudSave(store);
 const godot=envelope(7).replaceAll('\\n','\n');
 assert.equal(cloud.write('a',0,godot).revision,1);
 assert.throws(()=>cloud.write('a',1,godot.replace('coins=7','coins=8')));
 assert.equal(cloud.read('a').snapshot,godot);
 store.db.close();
});
