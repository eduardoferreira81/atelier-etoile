import test from 'node:test';
import assert from 'node:assert/strict';
import {Store} from './store.mjs';
import {Competition,roundAt} from './competition.mjs';
const look=['rose','lilac','classic','none','palace','empty','none_top','none_bottom','none_outer','none_makeup','none_head','none_hosiery','none_hand'];
test('round phases, ownership, visibility and voting',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);
 for(const id of ['a','b','c'])s.provision(id);
 const c=new Competition(s),start=Date.UTC(2026,0,5),vote=start+4*86400000;
 assert.equal(roundAt(start).phase,'submit');assert.equal(roundAt(vote).phase,'vote');
 assert.throws(()=>c.submit('a',[...look.slice(0,12),'bogus'],start));
 assert.throws(()=>c.submit('a',look.map((x,i)=>i===0?'sapphire':x),start));
 c.submit('a',look,start);c.submit('b',look,start);
 assert.equal(c.view('a',start).entries.length,0);
 const entries=c.view('c',vote).entries;assert.equal(entries.length,2);
 assert.throws(()=>c.vote('a',entries[0].id,vote));
 c.vote('c',entries[0].id,vote);assert.throws(()=>c.vote('c',entries[1].id,vote));
 assert.throws(()=>c.submit('a',look,vote));
 assert.equal(c.view('c',start+7*86400000).entries.length,0);s.db.close();
});
test('closed rounds rank tied votes without exposing account identifiers',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);
 for(const id of ['a','b','c','d'])s.provision(id);
 const c=new Competition(s),start=Date.UTC(2026,0,5),vote=start+4*86400000;
 c.submit('a',look,start);c.submit('b',look,start);
 const entries=c.view('c',vote).entries;
 c.vote('c',entries[0].id,vote);c.vote('d',entries[1].id,vote);
 assert.equal(c.results('a',vote).length,0);
 const result=c.results('a',start+7*86400000)[0];
 assert.deepEqual(result.entries.map(e=>e.rank),[1,1]);
 assert.deepEqual(result.entries.map(e=>e.award),[3,3]);
 assert.equal(result.entries[0].mine,true);
 assert.ok(!('account' in result.entries[0]));s.db.close();
});
test('leaderboard accumulates only closed rounds',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);
 for(const id of ['a','b','c'])s.provision(id);
 const c=new Competition(s),start=Date.UTC(2026,0,5),vote=start+4*86400000;
 c.submit('a',look,start);c.submit('b',look,start);
 c.vote('c',c.view('c',vote).entries[0].id,vote);
 assert.equal(c.leaderboard('a',vote).entries.length,0);
 assert.equal(c.leaderboard('a',start+7*86400000).mine.points,3);
 const token=s.rotate('a');assert.equal(s.account(token),'a');assert.throws(()=>s.rotate('unknown'));
 s.db.close();
});
test('voting pages include every submission and reject stale cursors',()=>{
 const s=new Store(':memory:','x'.repeat(32),null),c=new Competition(s);
 const start=Date.UTC(2026,0,5),vote=start+4*86400000;
 for(let i=0;i<105;i++){const id='user'+i;s.provision(id);c.submit(id,look,start);}
 const first=c.view('user0',vote);
 assert.equal(first.entries.length,100);
 const next=c.entries('user0',first.id,first.nextAfter,vote);
 assert.equal(next.entries.length,5);assert.equal(next.nextAfter,null);
 assert.equal(new Set([...first.entries,...next.entries].map(e=>e.id)).size,105);
 assert.throws(()=>c.entries('user0',first.id-1,0,vote));
 assert.throws(()=>c.entries('user0',first.id,0,start));s.db.close();
});
