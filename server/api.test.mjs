import test from 'node:test';
import assert from 'node:assert/strict';
import {spawn} from 'node:child_process';
import {once} from 'node:events';
import {mkdtempSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';
import {createHash} from 'node:crypto';

test('HTTP account, campaign and cloud recovery end to end',{timeout:20000},async t=>{
 const dir=mkdtempSync(join(tmpdir(),'atelier-api-'));
 const child=spawn(process.execPath,['server/index.mjs'],{env:{...process.env,PORT:'0',ATELIER_DB:join(dir,'test.sqlite'),
  ACCOUNT_SECRET:'test-secret-'.repeat(4),ATELIER_PUBLIC_ACCOUNTS:'1',ATELIER_TEST_LISTEN:'1',
  GOOGLE_SERVICE_EMAIL:'',GOOGLE_PRIVATE_KEY:''},stdio:['ignore','pipe','pipe']});
 t.after(async()=>{if(child.exitCode===null){child.kill();await once(child,'exit');}rmSync(dir,{recursive:true,force:true});});
 const [line]=await once(child.stdout,'data');
 const port=Number(String(line).match(/LISTENING (\d+)/)?.[1]);assert.ok(port);
 const request=async(path,token,body)=>{
  const r=await fetch('http://127.0.0.1:'+port+path,{method:body===undefined?'GET':'POST',
   headers:{'Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},
   body:body===undefined?undefined:JSON.stringify(body)});
  return {status:r.status,data:await r.json()};
 };
 const a=(await request('/api/account/register',null,{})).data;
 const b=(await request('/api/account/register',null,{})).data;
 assert.equal((await request('/api/campaign',null)).status,401);
 const look=['rose','lilac','classic','none','palace','empty','none_top','none_bottom','none_outer','none_makeup','none_head','none_hosiery','none_hand','none_hair_ornament','none_earrings','none_neck','none_face','none_waist','none_left_hand','none_right_hand','none_back'];
 assert.equal((await request('/api/campaign/play',a.token,{mission:'invitation',look,requestId:'a'.repeat(32)})).data.points,100);
 const replayPlay=await request('/api/campaign/play',a.token,{mission:'invitation',look,requestId:'a'.repeat(32)});
 assert.equal(replayPlay.data.state.energy,27);
 assert.equal((await request('/api/campaign',b.token)).data.cleared.length,0);
 const gather={action:'gather',item:'flowers',requestId:'0123456789abcdef0123456789abcdef'};
 const gathered=await request('/api/campaign/reward',a.token,gather);
 assert.equal(gathered.status,200);
 const replay=await request('/api/campaign/reward',a.token,gather);
 assert.equal(replay.status,200);
 assert.equal(replay.data.flowers,gathered.data.flowers);
 assert.equal(replay.data.energy,gathered.data.energy);
 assert.equal((await request('/api/campaign',b.token)).data.flowers,0);

 const payload='[game]\n\nversion=5\ncoins=123\n';
 const checksum=createHash('sha256').update(payload).digest('hex');
 const snapshot='[storage]\n\nformat=1\npayload="'+payload+'"\nsha256="'+checksum+'"\n';
 assert.equal((await request('/api/cloud-save',a.token,{revision:0,snapshot})).data.revision,1);
 assert.equal((await request('/api/cloud-save',a.token,{revision:0,snapshot})).status,409);
 assert.equal((await request('/api/cloud-save',b.token)).data.revision,0);
 const recovered=(await request('/api/account/recover',null,{recovery:a.recovery})).data;
 assert.equal(recovered.id,a.id);
 assert.equal((await request('/api/campaign',a.token)).status,401);
 assert.equal((await request('/api/campaign',recovered.token)).data.cleared.length,1);
 assert.equal((await request('/api/cloud-save',recovered.token)).data.snapshot,snapshot);
});
