// Expand only the known 13-slot format. Unknown lengths remain invalid.
export function expandLoadout(look,slots){
 if(!Array.isArray(look)||look.length!==13||slots.length<=13)return look;
 return [...look,...slots.slice(13).map(slot=>slot.empty)];
}
export function legacySlotMatch(catalog,look,target,slot){
 if(look[slot]===target[slot])return 2;
 const wanted=catalog.get(target[slot])?.tags||[];
 const matches=id=>(catalog.get(id)?.tags||[]).some(tag=>wanted.includes(tag));
 if(slot===0&&look[0]==='separates')return Number(matches(look[6]))+Number(matches(look[7]));
 return matches(look[slot])?1:0;
}
export function requiredSatisfied(catalog,mission,required,look){
 return !required||look.includes(required)||!!(mission.allow_separates&&required===mission.target[0]&&
  legacySlotMatch(catalog,look,mission.target,0)===2);
}
