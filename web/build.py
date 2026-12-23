import sys
from pathlib import Path
import json,subprocess,base64,tempfile
sys.path.insert(0,str(Path('tools').resolve()))
from build_content import load,validate
content=load()
validate(content)
data=dict(slots=content['STYLE_SLOTS'],economy=content['ECONOMY'],catalog=content['CATALOG'],recipes=content['RECIPES'],missions=content['MISSIONS'],required=content['REQUIRED'],sets=content['SETS'],legacyMissionIds=content['LEGACY_MISSION_IDS'],missionIds=content['MISSION_IDS'],gates=content['MISSION_GATES'],regions=content['REGIONS'],events=content['EVENTS'],home=content['HOME'],arenaSkills=content['ARENA_SKILLS'])
def encode(path, size=None, mask=False):
 cmd=['convert',str(path)]
 if mask:cmd+=['-channel','A','-level','58%,88%','+channel']
 if size:cmd+=['-resize',size]
 cmd+=['-quality','86','webp:-']
 b=subprocess.check_output(cmd,stderr=subprocess.DEVNULL)
 return 'data:image/webp;base64,'+base64.b64encode(b).decode()
assets={'map':encode(Path('art/world/lumen.png'),'700x1050')}
assets.update({key:encode(Path('art/world/'+file),'700x1050') for key,file in [('world','world.webp')]})
assets.update({r['id']:encode(Path(r['art']),'700x1050') for r in content['REGIONS']})
assets['wardrobe_frame']=encode(Path('art/ui/chrome/stage-frame.png'))
assets['wardrobe_icons']=encode(Path('art/ui/wardrobe/categories.png'),'750x750')
assets['home']=encode(Path('art/world/private-atelier.webp'),'700x1050')
for item in content['HOME']:
 assets['home_'+item['id']]='data:image/svg+xml;base64,'+base64.b64encode(Path(item['art']).read_bytes()).decode()
thumbs={}
for f in sorted(Path('art/layers').rglob('*.png')):
 rel=str(f.relative_to('art/layers'))
 isbg=rel in ['palace.png','garden.png']
 assets[rel]=encode(f,'540x810>' if not isbg else '640x960>',not isbg)
 thumb=Path('art/thumbs')/rel.replace('/','_')
 if thumb.exists():thumbs[rel]=encode(thumb,None,True)
template=Path('web/template.html').read_text()
template=template.replace('__UI_CATALOG__',Path('localization/ui.json').read_text())
template=template.replace('__STORY_EN__',Path('localization/story.en.json').read_text())
template=template.replace('__ITEMS_EN__',Path('localization/catalog.en.json').read_text())
template=template.replace('__UI_FORMATS__',Path('localization/formats.json').read_text())
template=template.replace('__WORLD_EN__',Path('localization/world.en.json').read_text())
template=template.replace('__DATA__',json.dumps(data,ensure_ascii=False,separators=(',',':'))).replace('__ASSETS__',json.dumps(assets,separators=(',',':'))).replace('__THUMBS__',json.dumps(thumbs,separators=(',',':'))).replace('__SAVE_STORE__',Path('web/save_store.js').read_text()).replace('__ENGINE__',Path('web/engine.js').read_text())
output=Path(sys.argv[1] if len(sys.argv)>1 else 'Atelier-Etoile-Jogar.html')
output.parent.mkdir(parents=True,exist_ok=True)
output.write_text(template)
print('Web bytes',len(template.encode()))
