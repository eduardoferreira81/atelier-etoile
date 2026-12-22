import test from 'node:test';
import assert from 'node:assert/strict';
import {Store} from './store.mjs';
import {Competition,roundAt} from './competition.mjs';
import {Campaign} from './campaign.mjs';
const look=['rose','lilac','classic','none','palace','empty','none_top','none_bottom','none_outer','none_makeup','none_head','none_hosiery','none_hand','none_hair_ornament','none_earrings','none_neck','none_face','none_waist','none_left_hand','none_right_hand','none_back'];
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
test('reports and audited moderation prevent hidden votes and ranking',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);
 for(const id of ['a','b','c'])s.provision(id);
 const c=new Competition(s),start=Date.UTC(2026,0,5),vote=start+4*86400000,end=start+7*86400000;
 c.submit('a',look,start);c.submit('b',look,start);
 const entry=c.view('c',vote).entries[0].id;
 assert.throws(()=>c.report('a',entry,'abuse',vote));
 c.report('c',entry,'abuse',vote);c.report('c',entry,'other',vote);
 assert.equal(s.db.prepare('SELECT COUNT(*) AS n FROM competition_reports').get().n,1);
 c.vote('c',entry,vote);c.moderate(entry,1,'abuse',vote);
 assert.equal(c.view('c',vote).entries.length,1);
 assert.equal(c.results('a',end)[0].entries.length,1);
 assert.throws(()=>c.vote('b',entry,vote));
 c.moderate(entry,0,'appeal',end);
 assert.equal(c.results('a',end)[0].entries.length,1); // Settlement remains frozen after appeal.
 assert.equal(s.db.prepare('SELECT COUNT(*) AS n FROM competition_moderation_log').get().n,2);
 s.db.close();
});
test('custom makeup is validated and preserved in voting and historical results',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);
 for(const id of ['a','b'])s.provision(id);
 const c=new Competition(s),start=Date.UTC(2026,0,5),vote=start+4*86400000;
 const customLook=[...look];customLook[9]='makeup_coral';
 // Simulate a verified online purchase.
 s.db.prepare('INSERT INTO inventory VALUES(?,?)').run('a','makeup_coral');
 const makeup={lip:[1,0.2,0.3],eye:[0.2,0.4,1],strength:0.75,lip_strength:0.3,eye_strength:0.8,blush:[1,0.4,0.3],blush_strength:0.5};
 assert.throws(()=>c.submit('a',customLook,start,{...makeup,strength:2}));
 assert.throws(()=>c.submit('a',customLook,start,{...makeup,eye:[0,1]}));
 assert.throws(()=>c.submit('a',customLook,start,{...makeup,blush_strength:2}));
 assert.throws(()=>c.submit('a',customLook,start,{...makeup,blush:[0,1]}));
 assert.throws(()=>c.submit('b',customLook,start,makeup));
 assert.throws(()=>c.submit('b',look,start,makeup));
 c.submit('a',customLook,start,makeup);
 assert.deepEqual(c.view('b',vote).entries[0].makeup,makeup);
 assert.deepEqual(c.results('a',start+7*86400000)[0].entries[0].makeup,makeup);
 c.submit('a',customLook,start,null);
 assert.equal(c.view('b',vote).entries[0].makeup,null);
 s.db.close();
});

test('closed competition rewards are claimed once and cannot change after settlement',()=>{
 const s=new Store(':memory:','x'.repeat(32),null);
 for(const id of ['a','b','c'])s.provision(id);
 const c=new Competition(s),start=Date.UTC(2026,0,5),vote=start+4*86400000,end=start+7*86400000;
 c.submit('a',look,start);c.submit('b',look,start);
 c.vote('c',c.view('c',vote).entries[0].id,vote);
 c.campaign=new Campaign(s);
 assert.equal(c.claim('a',vote).seals,0);
 const before=c.campaign.state('a',end).seals;
 const first=c.claim('a',end);
 assert.equal(first.seals,3);assert.equal(first.state.seals,before+3);
 assert.equal(c.claim('a',end).seals,0);
 assert.equal(c.campaign.state('a',end).seals,before+3);
 assert.equal(c.claim('b',end).seals,0);
 const entry=c.results('a',end)[0].entries[0];
 c.moderate(entry.id,1,'review',end);
 assert.equal(c.claim('a',end).seals,0);
 c.moderate(entry.id,0,'appeal',end);
 assert.equal(c.results('a',end)[0].entries[0].rank,1);
 assert.equal(c.claim('a',end).seals,0);
 s.db.close();
});

test('closed result pages cover every entry with stable ties',()=>{
 const s=new Store(':memory:','x'.repeat(32),null),c=new Competition(s);
 const start=Date.UTC(2026,0,5),end=start+7*86400000;
 for(let i=0;i<55;i++){const id='player'+i;s.provision(id);c.submit(id,look,start);}
 let page=c.results('player0',end)[0],ids=page.entries.map(e=>e.id);
 assert.equal(ids.length,24);
 while(page.next){page=c.resultPage('player0',page.round,page.next,end);ids.push(...page.entries.map(e=>e.id));}
 assert.equal(ids.length,55);assert.equal(new Set(ids).size,55);
 assert.throws(()=>c.resultPage('player0',page.round,{rank:-1,id:0},end));
 assert.throws(()=>c.resultPage('player0',page.round+1,{rank:0,id:0},end));
 s.db.close();
});

test('leaderboard pages preserve shared ranks and include the requesting player',()=>{
 const s=new Store(':memory:','x'.repeat(32),null),c=new Competition(s);
 const start=Date.UTC(2026,0,5),end=start+7*86400000;
 for(let i=0;i<105;i++){const id='player'+i;s.provision(id);c.submit(id,look,start);}
 let page=c.leaderboard('player104',end),names=page.entries.map(e=>e.name);
 assert.equal(page.entries.length,100);assert.equal(page.mine.rank,1);
 assert.ok(page.next);page=c.leaderboard('player104',end,page.next);
 names.push(...page.entries.map(e=>e.name));
 assert.equal(names.length,105);assert.equal(new Set(names).size,105);
 assert.ok(page.entries.every(e=>e.rank===1));assert.equal(page.next,null);
 assert.throws(()=>c.leaderboard('player104',end,{points:0,key:'invalid'}));
 s.db.close();
});
