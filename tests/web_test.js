const fs=require('fs'),vm=require('vm'),assert=require('assert');
const html=fs.readFileSync(process.argv[2] || 'Atelier-Etoile-Jogar.html','utf8');
const scripts=[...html.matchAll(/<script>([\s\S]*?)<\/script>/g)].map(m=>m[1]);
const elements={app:{innerHTML:''},wallet:{textContent:''},message:{textContent:''},modal:{showModal(){},close(){}},'spend-modal':{showModal(){},close(){}},'spend-message':{},'spend-cancel':{},'spend-accept':{}};
const mem={};const context=vm.createContext({document:{getElementById:k=>elements[k]},localStorage:{getItem:k=>mem[k],setItem:(k,v)=>mem[k]=v},setInterval:()=>0,console,Date,structuredClone});
for(let s of scripts)vm.runInContext(s,context);
function run(s){return vm.runInContext(s,context)}
assert(run("locale==='en' && uiText('Provador')==='Wardrobe' && uiText('Aurora de Rosas')==='Rose Dawn'"));
assert(run("uiText('Peça exigida: Aurora de Rosas')==='Required item: Rose Dawn'"));
assert(run("uiText('100 M · 30 E · 0 D')==='100 C · 30 E · 0 G'"));
assert(run("uiText('Nota S · 100/100')==='Grade S · 100/100'"));
assert(run("uiText('Sua posição · 2º · 35 pontos')==='Your rank · 2 · 35 points'"));
assert(run("uiText('Google Play indisponível neste dispositivo ou build.')==='Google Play is unavailable on this device or build.'"));
assert(run("uiText(DATA.missions[0].name)==='The Invitation'"));
run("setLocale('pt-BR')");
assert(run("uiText('Provador')==='Provador' && uiText(DATA.missions[0].name)===DATA.missions[0].name"));
assert(run("uiText('100 M · 30 E · 0 D')==='100 M · 30 E · 0 D'"));
run("setLocale('en')");
run("go('shop');gallerySession('shop').query='Rose Pleated Skirt'");
assert(run("galleryList('shop').length===1 && galleryList('shop')[0].id==='skirt_rose'"));
run("gallerySession('shop').query='';gallerySession('shop').category='7'");
assert(run("galleryList('shop').every(i=>i.cat===7)"));
run("gallerySession('shop').category=''");
run("game.s.coins=500;preview('skirt_rose','shop');detailAct()");
assert(run("!game.s.owned.includes('skirt_rose') && game.s.coins===500"));
run("cancelSpend()");
assert(run("!game.s.owned.includes('skirt_rose') && game.s.coins===500"));
run("detailAct();acceptSpend()");
assert(run("game.s.owned.includes('skirt_rose') && game.s.coins===435"));
for(let s of ["visit('palace')","selectMission(0)","go('dress')","category(5)","go('shop')","go('workshop')","go('inventory')","go('sets')","go('looks')","go('dye')","go('map')","visit('garden')"]){
 run(s);assert(elements.app.innerHTML.length>0);assert(!elements.app.innerHTML.includes('undefined'));
}
assert(run("game.play(0).includes('Vitória')"));
assert(run("game.buy('sapphire')"));
assert(run("game.equip('sapphire')"));
assert(run("game.play(1).includes('Vitória')"));
assert(run("DATA.sets.length===10 && DATA.missions.length===16"));
console.log('Web logic and rendering tests passed');

assert(run("game.favorite('rose') && game.s.favorites.includes('rose')"));
assert(run("game.saveLook() && game.loadLook(0)"));
assert(run("game.dye('lilac',2) && !game.dye('lilac',2) && game.hue('lilac')===0.33"));
assert(run("game.activateDye('lilac',-1) && game.deleteLook(0)"));
console.log('Favorites, saved looks and dyes passed');

assert(run("!new Atelier(DATA).available(10) && !new Atelier(DATA).available(13)"));
assert(run("game.s.cleared.push(0,1,2,3); game.available(10) && game.available(13)"));
assert(run("game.buy('rose_bloom') && game.equip('rose_bloom')"));
assert(run("DATA.catalog.length>=84"));
for(let s of ["visit('rosalia')","go('regionalShop')","visit('jade')","go('world')"]) {run(s);assert(!elements.app.innerHTML.includes('undefined'));}

assert(run("new Atelier(DATA).arena(0).includes('selos')"));
assert(run("game.s.gems=100; game.specialBuy('aurora_gem','gems') && !game.specialBuy('aurora_gem','gems')"));
for(let v of ["economy","arena","special","quests"]){run("go('"+v+"')");assert(!elements.app.innerHTML.includes("undefined"))}

run("selectMission(0); openStory(); storyStep(1)");
assert(elements.app.innerHTML.includes("Lina"));
run("storyStep(100)");assert(run("storyPage===DATA.missions[0].dialogue.length-1"));
assert(run("DATA.missions.every(m=>m.dialogue.length>=2)"));
console.log('Story navigation passed');
assert(run("game.homeApply('portrait') && game.s.homeLayout.wall==='portrait'"));
assert(run("game.homeApply('portrait') && game.s.homeOwned.length===1"));
assert(run("game.homeMove('wall',[.5,.4]) && game.homePosition('wall')[0]===.5"));
assert(run("!game.homeMove('table',[.5,.5]) && !game.homeMove('wall',[Infinity,0])"));
assert(run("game.homeMove('wall',[100,-100]) && game.homePosition('wall')[0]===.9"));
assert(run("new Atelier(DATA,game.exportState()).homePosition('wall')[0]===.9"));
run("go('home')");assert(elements.app.innerHTML.includes("Home"));
run("previewDress('rose'); confirmDress()");assert(run("dressPreview===''"));
run("game.s.coins=100")
assert(run("game.dye('rose',2)"));
console.log('Home, preview and garment dye passed');

assert(run("game.chooseStory(0,1) && !game.chooseStory(0,99)"));
assert(run("game.customizeMakeup('makeup_coral',{lip:[1,0,0],eye:[0,0,1],strength:.4})===false"));
run("game.s.coins=100; game.buy('makeup_coral')");
assert(run("!game.customizeMakeup('makeup_coral',{lip:[1,0,0],eye:[0,0,1],strength:.4,blush_strength:2})"));
assert(run("game.customizeMakeup('makeup_coral',{lip:[1,0,0],eye:[0,0,1],strength:.4,lip_strength:.2,eye_strength:.8,blush:[1,.4,.3],blush_strength:.5})"));
assert(run("new Atelier(DATA,game.exportState()).makeupFor('makeup_coral').blush_strength===.5"));
assert(run("prepareMakeup({lip:[0,0,0],eye:[0,0,0],strength:.4}).eye_strength===.4"));
assert(run("game.arena(0,Date.now(),['focus','focus']).includes('inválidas')"));
for(let v of ["arenaPreview(0)","toggleSkill('focus')","openMakeup()","go('events')"]) {run(v);assert(!elements.app.innerHTML.includes("undefined"))}
console.log('Story choices, makeup and arena skills passed');

run("go('zoom')");assert(elements.app.innerHTML.includes('stage zoom'));
run("zoomPreset(.54,.13,2.5)");assert(run("zoomLevel===2.5"));
console.log("Visual zoom rendering passed");

run("arenaPreview(0); toggleSkill('focus'); arena(0,arenaSkills)");
assert(run("view==='result' && lastWebResult.duel.activations.length===1"));
assert(run("lastWebResult.duel.points===Math.min(100,lastWebResult.duel.base+lastWebResult.duel.bonus)"));
assert(elements.app.innerHTML.includes("Opponent") && elements.app.innerHTML.includes("Focus"));
console.log('Arena result breakdown passed');

run("game.s.owned=[...new Set([...game.s.owned,...DATA.catalog.filter(i=>i.cat===0).map(i=>i.id)])]; go('dress'); category(0)");
assert(run("wardrobeList().length>=20"));
assert(elements.app.innerHTML.includes("wardrobe-rail")&&elements.app.innerHTML.includes("wardrobe-items"));
run("wardrobeQuery='cristal'");assert(run("wardrobeList().every(i=>wardrobeNormalize(i.name+' '+i.tags.join(' ')).includes('cristal')) && wardrobeList().length>0"));
run("wardrobeQuery='';wardrobeSortToggle();wardrobeMore()");assert(run("wardrobeLimit===96"));
assert(run("wardrobeNormalize('Coração')==='coracao'"));
assert(run(`(()=>{
 const extra=[{id:'test_earrings',cat:14,name:'Brincos',file:'',tags:[]},{id:'test_neck',cat:15,name:'Colar',file:'',tags:[]}];
 const data={...DATA,catalog:[...DATA.catalog,...extra]},g=new Atelier(data);
 g.s.owned.push(...extra.map(i=>i.id));
 return g.equip('test_earrings')&&g.equip('test_neck')&&g.s.equipped[14]==='test_earrings'&&g.s.equipped[15]==='test_neck';
})()`));
assert(run(`(()=>{
 let old=new Atelier(DATA).s;old.equipped=old.equipped.slice(0,13);old.looks=[old.equipped.slice()];old.coins=321;
 let g=new Atelier(DATA,old);return g.s.equipped.length===21&&g.validLook(g.s.looks[0])&&g.s.coins===321;
})()`));
assert(run("wardrobeIndexes.has('en') && wardrobeNormalize('Romântico')==='romantico'"));
run("setLocale('pt-BR');wardrobeList()");
assert(run("wardrobeIndexes.has('pt-BR')"));
run("setLocale('en')");
console.log('Wardrobe navigation, independent slots and migration passed');
assert(run(`(()=>{
 let g=new Atelier(DATA);
 g.s.owned.push("top_sapphire","bottom_sapphire");
 if(!g.equip("top_sapphire")||!g.equip("bottom_sapphire")||!g.equip("rose"))return false;
 let preview=g.outfitWith("separates");
 if(preview[6]!=="top_sapphire"||preview[7]!=="bottom_sapphire"||g.s.equipped[0]!=="rose")return false;
 let restored=new Atelier(DATA,g.exportState());
 return restored.equip("separates")&&restored.s.equipped[6]==="top_sapphire"&&restored.s.equipped[7]==="bottom_sapphire";
})()`));
console.log('Separate outfit memory and restoration passed');
assert(run(`(()=>{
 let g=new Atelier(DATA);g.s.coins=500;
 return ["blouse_teal","shorts_sapphire","stockings_sapphire"].every(id=>g.buy(id)&&g.equip(id))
  &&g.s.equipped[6]==="blouse_teal"&&g.s.equipped[7]==="shorts_sapphire"&&g.s.equipped[11]==="stockings_sapphire"
  &&g.buy("skirt_rose")&&g.equip("skirt_rose")&&g.s.equipped[7]==="skirt_rose";
})()`));
assert(run(`(()=>{
 let g=new Atelier(DATA);g.equip("separates");if(g.score(0)!==100)return false;
 if(!g.requiredSatisfied(0,g.s.equipped))return false;
 g.s.owned.push("top_sapphire");g.equip("top_sapphire");return g.score(0)===91&&!g.requiredSatisfied(0,g.s.equipped);
})()`));
console.log('Separate garment composition passed');

run("arenaPreview(0); toggleSkill('focus'); arenaStep(1); toggleSkill('spark'); arenaStep(1); toggleSkill('bloom')");
assert(run("arenaSkills.length===2 && arenaRounds[2]===null && arenaPhase===2"));
run("arenaStep(-1); toggleSkill('spark'); arenaStep(1); toggleSkill('bloom')");
assert(run("arenaSkills.join(',')==='focus,bloom'"));
console.log('Arena phases passed');
assert(run(`(()=>{
 let g=new Atelier(DATA);g.s.coins=1000;
 return g.buy("neck_emerald")&&g.equip("neck_emerald")&&g.s.equipped[15]==="neck_emerald";
})()`));
console.log('Independent necklace passed');
assert(run(`(()=>{let g=new Atelier(DATA);g.s.coins=1000;return g.buy("chestnut_bob")&&g.equip("chestnut_bob")&&g.s.equipped[1]==="chestnut_bob"})()`));
console.log('Independent hair shape passed');
assert(run(`(()=>{let g=new Atelier(DATA);return g.s.owned.includes("none_shoes")&&g.equip("none_shoes")&&g.equip("classic")&&g.s.equipped[2]==="classic"})()`));
console.log('Footwear selection passed');
assert(run(`(()=>{let g=new Atelier(DATA);g.s.coins=1000;return g.buy("knit_ivory")&&g.equip("knit_ivory")&&g.s.equipped[6]==="knit_ivory"})()`));
console.log('Independent knit top passed');
assert(run(`(()=>{let g=new Atelier(DATA);g.s.coins=1000;return g.buy("boots_ivory")&&g.equip("boots_ivory")&&g.s.equipped[2]==="boots_ivory"})()`));
console.log('Independent boots passed');

assert(run("uiText('Tentativas pendentes · 2')==='Pending attempts · 2'"));

assert(run(`(()=>{let g=new Atelier(DATA);g.s.coins=1000;
 return g.buy("waistcoat_teal")&&g.equip("waistcoat_teal")&&g.s.equipped[0]==="separates"&&g.s.equipped[6]==="waistcoat_teal";})()`));
console.log('Independent silk waistcoat passed');

assert(run(`(()=>{let look=game.s.equipped.slice();look[0]="separates";look[6]="waistcoat_teal";let html=lookStage(look);
 return html.includes("left:43.45703125%")&&html.includes("width:21.97265625%");})()`));
console.log('Cropped sprite placement passed');

assert(run(`(()=>{let g=new Atelier(DATA);g.s.coins=1000;
 return g.buy("waistcoat_teal")&&g.equip("waistcoat_teal")&&g.buy("outer_ruby")&&g.equip("outer_ruby")
 &&g.s.equipped[6]==="waistcoat_teal"&&g.s.equipped[8]==="outer_ruby";})()`));
console.log('Independent ruby coat passed');

assert(run(`(()=>{let look=game.s.equipped.slice();look[20]="wings_moon";look[7]="skort_midnight";let html=lookStage(look);
 return html.indexOf('data-slot="20"')<html.indexOf('data-slot="7"')
 &&html.indexOf('data-slot="7"')<html.indexOf('data-hand="0"')
 &&html.includes('data-hand="1"')&&html.includes('data-slot="7"');})()`));
console.log('Foreground hands and background accessories passed');

run("freeDress()");
assert(elements.app.innerHTML.includes('data-panel="categories"'));
run("category(7)");
assert(elements.app.innerHTML.includes('data-panel="items"'));
run("wardrobeCategories()");
assert(elements.app.innerHTML.includes('data-panel="categories"'));
console.log('Mobile wardrobe panel navigation passed');

run("freeDress();dressPreview='top_rose';confirmDress()");
assert(run("game.s.equipped[6]==='top_rose' && wardrobeHistoryAvailable(false)"));
run("wardrobeHistory(false)");
assert(run("wardrobeHistoryAvailable(true)"));
run("wardrobeHistory(true)");
assert(run("game.s.equipped[6]==='top_rose'"));
console.log('Wardrobe undo and redo passed');

assert(run(`(()=>{let look=[...game.s.equipped];look[0]="rose";let html=lookStage(look);
 return html.indexOf('data-slot="2"')>=0&&html.indexOf('data-slot="2"')<html.indexOf('data-slot="0"');})()`));
console.log('Footwear beneath garments passed');
