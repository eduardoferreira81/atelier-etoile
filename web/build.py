import sys
from pathlib import Path
import json,subprocess,base64,tempfile
s=Path('game_state.gd').read_text()
def extract(name,end):
 return json.loads(s.split('const '+name+' = ',1)[1].split('\n'+end,1)[0])
data=dict(economy=extract('ECONOMY','const CATALOG'),catalog=extract('CATALOG','const RECIPES'),recipes=extract('RECIPES','const MISSIONS'),missions=extract('MISSIONS','const REQUIRED'),required=extract('REQUIRED','const SETS'),sets=extract('SETS','const LEGACY_MISSION_IDS'),legacyMissionIds=extract('LEGACY_MISSION_IDS','const MISSION_IDS'),missionIds=extract('MISSION_IDS','var unknown_mission_ids'))
def encode(path, size=None, mask=False):
 cmd=['convert',str(path)]
 if mask:cmd+=['-channel','A','-level','58%,88%','+channel']
 if size:cmd+=['-resize',size]
 cmd+=['-quality','86','webp:-']
 b=subprocess.check_output(cmd,stderr=subprocess.DEVNULL)
 return 'data:image/webp;base64,'+base64.b64encode(b).decode()
assets={'map':encode(Path('art/world/lumen.png'),'700x1050')}
assets.update({key:encode(Path('art/world/'+file),'700x1050') for key,file in [('world','world.webp'),('rosalia','region-0.webp'),('jade','region-1.webp')]})
thumbs={}
for f in sorted(Path('art/layers').rglob('*.png')):
 rel=str(f.relative_to('art/layers'))
 isbg=rel in ['palace.png','garden.png']
 assets[rel]=encode(f,'540x810' if not isbg else '640x960',not isbg)
 thumb=Path('art/thumbs')/rel.replace('/','_')
 if thumb.exists():thumbs[rel]=encode(thumb,None,True)
template=Path('web/template.html').read_text()
template=template.replace('__DATA__',json.dumps(data,ensure_ascii=False,separators=(',',':'))).replace('__ASSETS__',json.dumps(assets,separators=(',',':'))).replace('__THUMBS__',json.dumps(thumbs,separators=(',',':'))).replace('__SAVE_STORE__',Path('web/save_store.js').read_text()).replace('__ENGINE__',Path('web/engine.js').read_text())
output=Path(sys.argv[1] if len(sys.argv)>1 else 'Atelier-Etoile-Jogar.html')
output.parent.mkdir(parents=True,exist_ok=True)
output.write_text(template)
print('Web bytes',len(template.encode()))
