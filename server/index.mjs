import {createServer} from 'node:http';
import {Store} from './store.mjs';
import {Competition} from './competition.mjs';
import {Campaign} from './campaign.mjs';
import {Association} from './association.mjs';
import {CloudSave,MAX_SNAPSHOT_BYTES} from './cloud-save.mjs';
import {googlePublisher} from './google.mjs';
import {chmodSync} from 'node:fs';
process.umask(0o077);
const path=process.env.ATELIER_DB||'atelier.sqlite';
const command=process.argv[2];
const google=['provision','rotate','recovery-code','moderation-list','moderate-entry'].includes(command)?null:googlePublisher({email:process.env.GOOGLE_SERVICE_EMAIL,privateKey:process.env.GOOGLE_PRIVATE_KEY?.replace(/\\n/g,'\n'),packageName:process.env.GOOGLE_PACKAGE_NAME||'org.atelieretoile.dressup'});
const store=new Store(path,process.env.ACCOUNT_SECRET,google);
try{chmodSync(path,0o600)}catch{}
if(command==='provision'){console.log(store.provision(process.argv[3]));process.exit(0)}
if(command==='rotate'){console.log(store.rotate(process.argv[3]));process.exit(0)}
if(command==='recovery-code'){console.log(store.recoveryCode(process.argv[3]));process.exit(0)}
const campaign=new Campaign(store);
const competition=new Competition(store,campaign);
const association=new Association(store,campaign);
if(command==='moderation-list'){
 console.log(JSON.stringify(store.db.prepare('SELECT entry,reason,COUNT(*) AS reports FROM competition_reports GROUP BY entry,reason ORDER BY entry').all()));process.exit(0);
}
if(command==='moderate-entry'){
 console.log(JSON.stringify(competition.moderate(Number(process.argv[3]),process.argv[4]==='hide'?1:process.argv[4]==='show'?0:-1,process.argv[5])));process.exit(0);
}
const cloud=new CloudSave(store);
const attempts=new Map();
const publicAttempts=new Map();
const server=createServer(async(req,res)=>{
 const send=(code,obj)=>{res.writeHead(code,{'Content-Type':'application/json','Cache-Control':'no-store'});res.end(JSON.stringify(obj))};
 try{
  if(req.method==='POST'&&['/api/account/register','/api/account/recover'].includes(req.url)){
   if(process.env.ATELIER_PUBLIC_ACCOUNTS!=='1')return send(404,{error:'Unavailable'});
   // The reverse proxy must enforce per-client limits as well. Never trust forwarded headers here.
   const key=req.socket.remoteAddress||'unknown',now=Date.now();
   const a=publicAttempts.get(key)||{start:now,n:0};
   if(now-a.start>60000){a.start=now;a.n=0}a.n++;publicAttempts.set(key,a);
   if(a.n>20)return send(429,{error:'Rate limited'});
   let body='';
   for await(const chunk of req){body+=chunk;if(Buffer.byteLength(body)>1024)return send(413,{error:'Too large'})}
   const j=JSON.parse(body||'{}');
   return send(200,req.url.endsWith('/register')?store.register():store.recoverAccount(j.recovery));
  }
  const id=store.account((req.headers.authorization||'').replace(/^Bearer /,''));
  if(!id)return send(401,{error:'Unauthorized'});
  const now=Date.now(),a=attempts.get(id)||{start:now,n:0};
  if(now-a.start>60000){a.start=now;a.n=0}a.n++;attempts.set(id,a);
  if(a.n>60)return send(429,{error:'Rate limited'});
  if(req.method==='GET'&&req.url==='/api/association')return send(200,association.view(id));
  if(req.method==='GET'&&req.url==='/api/campaign')return send(200,campaign.state(id));
  if(req.method==='GET'&&req.url==='/api/cloud-save')return send(200,cloud.read(id));
  const url=new URL(req.url,'http://localhost');
  if(req.method==='GET'&&url.pathname==='/api/competition/entries'){
   if(!url.searchParams.has('round')||!url.searchParams.has('after'))throw Error('Missing cursor');
   return send(200,competition.entries(id,Number(url.searchParams.get('round')),Number(url.searchParams.get('after'))));
  }
  if(req.method==='GET'&&url.pathname==='/api/competition/leaderboard'){
   let cursor=null;
   if(url.searchParams.has('key')||url.searchParams.has('points')){
    if(!url.searchParams.has('key')||!url.searchParams.has('points'))throw Error('Missing cursor');
    cursor={key:url.searchParams.get('key'),points:Number(url.searchParams.get('points'))};
   }
   return send(200,competition.leaderboard(id,Date.now(),cursor));
  }
  if(req.method==='GET'&&url.pathname==='/api/competition/results'){
   if(url.searchParams.has('round')){
    competition.settle();
    if(!url.searchParams.has('rank')||!url.searchParams.has('id'))throw Error('Missing cursor');
    return send(200,competition.resultPage(id,Number(url.searchParams.get('round')),
     {rank:Number(url.searchParams.get('rank')),id:Number(url.searchParams.get('id'))}));
   }
   return send(200,{rounds:competition.results(id)});
  }
  if(req.method==='GET'&&req.url==='/api/competition')return send(200,competition.view(id));
  if(req.method==='GET'&&req.url==='/api/wallet')return send(200,store.wallet(id));
  if(req.method!=='POST'||!['/api/campaign/dye','/api/campaign/look','/api/association','/api/purchases/verify','/api/store/buy','/api/competition/submit','/api/competition/claim','/api/competition/vote','/api/cloud-save','/api/cloud-save/recover','/api/campaign/play','/api/campaign/acquire','/api/campaign/arena','/api/campaign/reward','/api/competition/report'].includes(req.url))return send(404,{error:'Not found'});
  let body='';for await(const chunk of req){body+=chunk;if(Buffer.byteLength(body)>(req.url==='/api/cloud-save'?MAX_SNAPSHOT_BYTES*2:8192))return send(413,{error:'Too large'})}
  const j=JSON.parse(body);
  let result;
  if(req.url==='/api/campaign/look'){result=campaign.saveLook(id,j.look,j.revision,Date.now(),j.separateMemory??null);if(result.conflict)return send(409,result);}
  else if(req.url==='/api/campaign/dye')result=campaign.dye(id,j.item,j.color);
  else if(req.url==='/api/association')result=association.change(id,j.action,j.value);
  else if(req.url==='/api/cloud-save'||req.url==='/api/cloud-save/recover'){result=req.url.endsWith('/recover')?cloud.recover(id,j.revision):cloud.write(id,j.revision,j.snapshot);if(result.conflict)return send(409,result);}
  else if(req.url==='/api/campaign/play')result=campaign.play(id,j.mission,j.look,Date.now(),j.requestId);
  else if(req.url==='/api/campaign/acquire')result=campaign.acquire(id,j.item);
  else if(req.url==='/api/campaign/arena')result=campaign.arena(id,j.mission,j.look,Date.now(),j.skills??[],j.rounds??null,j.requestId);
  else if(req.url==='/api/campaign/reward')result=campaign.reward(id,j.action,j.item,j.currency,Date.now(),j.requestId);
  else if(req.url==='/api/competition/claim')result=competition.claim(id);
  else if(req.url==='/api/competition/submit')result=competition.submit(id,j.look,Date.now(),j.makeup??null);
  else if(req.url==='/api/competition/vote')result=competition.vote(id,j.entry);
  else if(req.url==='/api/competition/report')result=competition.report(id,j.entry,j.reason);
  else if(req.url==='/api/purchases/verify')result=await store.verify(id,j.sku,j.token);
  else result=store.buy(id,j.item);
  send(200,result);
  if(req.url==='/api/purchases/verify')void drain();
 }catch{send(400,{error:'Request could not be completed'})}
});
let reconciling=false,draining=false;
async function reconcile(){
 if(reconciling)return;
 reconciling=true;
 try{
  const result=await store.reconcile();
  if(result.gap)console.error('Voided purchase reconciliation exceeded 29 days; manual audit required.');
 }catch{console.error('Voided purchase reconciliation failed; retry pending.');}
 finally{reconciling=false;}
}
async function drain(){
 if(draining)return;
 draining=true;
 try{await store.drain();}finally{draining=false;}
}
// Do not call Google on an unconfigured development server.
if(process.env.GOOGLE_SERVICE_EMAIL&&process.env.GOOGLE_PRIVATE_KEY){
 void reconcile();
 setInterval(()=>void reconcile(),3600000).unref();
}
setInterval(()=>{void drain();if(attempts.size>10000)attempts.clear();if(publicAttempts.size>10000)publicAttempts.clear()},60000).unref();
server.listen(Number(process.env.PORT||8080),'127.0.0.1',()=>{
 if(process.env.ATELIER_TEST_LISTEN==='1')console.log('LISTENING '+server.address().port);
});
