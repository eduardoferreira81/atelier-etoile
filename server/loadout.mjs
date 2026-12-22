// Expand only the known 13-slot format. Unknown lengths remain invalid.
export function expandLoadout(look,slots){
 if(!Array.isArray(look)||look.length!==13||slots.length<=13)return look;
 return [...look,...slots.slice(13).map(slot=>slot.empty)];
}
