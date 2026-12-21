import {createSign} from 'node:crypto';

export function googlePublisher({email,privateKey,packageName,fetcher=fetch}) {
 let access='',expires=0;
 const b64=x=>Buffer.from(JSON.stringify(x)).toString('base64url');
 async function auth(){
  if(access && Date.now()<expires-60000)return access;
  const now=Math.floor(Date.now()/1000);
  const unsigned=b64({alg:'RS256',typ:'JWT'})+'.'+b64({iss:email,scope:'https://www.googleapis.com/auth/androidpublisher',aud:'https://oauth2.googleapis.com/token',iat:now,exp:now+3600});
  const sig=createSign('RSA-SHA256').update(unsigned).sign(privateKey,'base64url');
  const r=await fetcher('https://oauth2.googleapis.com/token',{method:'POST',body:new URLSearchParams({grant_type:'urn:ietf:params:oauth:grant-type:jwt-bearer',assertion:unsigned+'.'+sig}),signal:AbortSignal.timeout(15000)});
  if(!r.ok)throw Error('Google authentication failed');
  const j=await r.json();access=j.access_token;expires=Date.now()+j.expires_in*1000;return access;
 }
 async function request(sku,token,consume=false){
  const url='https://androidpublisher.googleapis.com/androidpublisher/v3/applications/'+encodeURIComponent(packageName)+'/purchases/products/'+encodeURIComponent(sku)+'/tokens/'+encodeURIComponent(token)+(consume?':consume':'');
  const r=await fetcher(url,{method:consume?'POST':'GET',headers:{Authorization:'Bearer '+await auth()},signal:AbortSignal.timeout(15000)});
  if(!r.ok)throw Error('Google verification unavailable');
  return consume?true:await r.json();
 }
 async function voided(start,end,token){
  const url=new URL('https://androidpublisher.googleapis.com/androidpublisher/v3/applications/'+encodeURIComponent(packageName)+'/purchases/voidedpurchases');
  if(token)url.searchParams.set('token',token);
  else {url.searchParams.set('startTime',String(start));url.searchParams.set('endTime',String(end));}
  url.searchParams.set('type','0');
  const r=await fetcher(url,{headers:{Authorization:'Bearer '+await auth()},signal:AbortSignal.timeout(15000)});
  if(!r.ok)throw Error('Google voided purchases unavailable');
  return r.json();
 }
 return {verify:(sku,t)=>request(sku,t),consume:(sku,t)=>request(sku,t,true),voided};
}
