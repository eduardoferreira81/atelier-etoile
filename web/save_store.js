// A committed primary and one previous generation share a stable storage key.
const AtelierSave = (() => {
 const KEY="atelier-lumen-web.v1", LEGACY="atelier-lumen-web", FORMAT=1, SCHEMA=1;
 function checksum(s){let h=2166136261;for(let i=0;i<s.length;i++){h^=s.charCodeAt(i);h=Math.imul(h,16777619)}return (h>>>0).toString(16)}
 function valid(s){return s && Array.isArray(s.owned) && Array.isArray(s.equipped) && [5,6,13,21].includes(s.equipped.length) && Number.isFinite(s.coins) && Number.isFinite(s.energy)}
 function inspect(raw){
  if(raw===null || raw===undefined)return {status:"missing"};
  try{
   let obj=JSON.parse(raw);
   if(obj && Object.hasOwn(obj,"format")){
    if(obj.format>FORMAT || obj.schema>SCHEMA)return {status:"future"};
    if(obj.format!==FORMAT || obj.schema!==SCHEMA || typeof obj.payload!=="string" || checksum(obj.payload)!==obj.checksum)return {status:"corrupt"};
    obj=JSON.parse(obj.payload);
   }
   return valid(obj)?{status:"ok",data:obj}:{status:"corrupt"};
  }catch{return {status:"corrupt"}}
 }
 function read(storage){
  try{
   let primary=inspect(storage.getItem(KEY));
   if(["ok","future"].includes(primary.status))return primary;
   let backup=inspect(storage.getItem(KEY+".bak"));
   if(backup.status==="future")return backup;
   if(backup.status==="ok")return {...backup,status:"recovered"};
   if(primary.status==="missing"&&backup.status==="missing"){
    let old=inspect(storage.getItem(LEGACY));
    return old.status==="ok"?{...old,status:"legacy"}:old;
   }
   return {status:"corrupt"};
  }catch{return {status:"unavailable"}}
 }
 function encode(data){let payload=JSON.stringify(data);return JSON.stringify({format:FORMAT,schema:SCHEMA,payload,checksum:checksum(payload)})}
 function write(storage,data){
  if(!valid(data))return false;
  let current=read(storage);
  if(!["ok","recovered","legacy","missing"].includes(current.status))return false;
  try{
   let next=encode(data);
   if(inspect(next).status!=="ok")return false;
   if(current.status==="ok")storage.setItem(KEY+".bak",storage.getItem(KEY));
   storage.setItem(KEY,next);
   return true;
  }catch{return false}
 }
 return {KEY,read,write,inspect,encode};
})();
if(typeof module!=="undefined")module.exports=AtelierSave;
