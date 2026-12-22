import {spawn} from 'node:child_process';
import {once} from 'node:events';
import {mkdtempSync,rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join} from 'node:path';

const dir=mkdtempSync(join(tmpdir(),'atelier-godot-http-'));
const server=spawn(process.execPath,['server/index.mjs'],{env:{...process.env,PORT:'0',
 ATELIER_DB:join(dir,'test.sqlite'),ACCOUNT_SECRET:'test-only-'.repeat(5),ATELIER_PUBLIC_ACCOUNTS:'1',ATELIER_TEST_LISTEN:'1',
 GOOGLE_SERVICE_EMAIL:'',GOOGLE_PRIVATE_KEY:''},stdio:['ignore','pipe','pipe']});
const serverClosed=new Promise(resolve=>server.once('close',resolve));
let godot;
try{
 const port=await new Promise((resolve,reject)=>{
  const timeout=setTimeout(()=>reject(Error('Server startup timed out')),15000);
  server.stdout.on('data',b=>{const m=String(b).match(/LISTENING (\d+)/);if(m){clearTimeout(timeout);resolve(Number(m[1]))}});
  server.once('exit',code=>{clearTimeout(timeout);reject(Error('Server exited '+code))});
 });
 const endpoint='http://127.0.0.1:'+port;
 const response=await fetch(endpoint+'/api/account/register',{method:'POST',headers:{'Content-Type':'application/json'},body:'{}'});
 if(!response.ok)throw Error('Test account registration failed');
 const {token}=await response.json();
 godot=spawn(process.env.GODOT||'godot',['--headless','--path','.','--script','res://tests/http_integration_test.gd'],
  {env:{...process.env,XDG_DATA_HOME:join(dir,'godot'),ATELIER_TEST_ENDPOINT:endpoint,ATELIER_TEST_TOKEN:token},stdio:['ignore','pipe','pipe']});
 let output='';
 godot.stdout.on('data',b=>output+=b);
 godot.stderr.on('data',b=>output+=b);
 const timer=setTimeout(()=>godot.kill('SIGKILL'),60000);
 const [code]=await once(godot,'exit');clearTimeout(timer);
 if(code!==0||/SCRIPT ERROR:|ERROR:|Assertion failed/.test(output)||!output.includes('Godot HTTP recovery integration passed')){
  process.stderr.write(output);throw Error('Godot HTTP integration failed');
 }
 console.log('Godot HTTP recovery integration passed');
}finally{
 if(godot&&godot.exitCode===null)godot.kill();
 if(server.exitCode===null)server.kill();
 await serverClosed;
 rmSync(dir,{recursive:true,force:true});
}
