extends RefCounted
const CATALOG = preload("res://localization/ui.json")
const STORY = preload("res://localization/story.en.json")
const ITEMS = preload("res://localization/catalog.en.json")
const FORMATS = preload("res://localization/formats.json")
const WORLD = preload("res://localization/world.en.json")
const CONTENT = preload("res://game_content.gd")
const SETTINGS = "user://atelier_settings.cfg"
const SUPPORTED = ["en","pt-BR"]
var locale = "en"
var aliases: Dictionary = {}
var uppercase_aliases: Dictionary = {}
var story_text: Dictionary = {}
var formats: Array = []
var cache: Dictionary = {}

func _init():
 for key in CATALOG.data:
  aliases[CATALOG.data[key].legacy] = key
  uppercase_aliases[str(CATALOG.data[key].legacy).to_upper()] = key
 for item in CONTENT.CATALOG:
  if ITEMS.data.has(item.id): story_text[item.name] = ITEMS.data[item.id]
 for region in CONTENT.REGIONS:
  var translated = WORLD.data.regions.get(region.id,[])
  if translated.size() == 2:
   story_text[region.name] = translated[0]
   story_text[region.subtitle] = translated[1]
 for id in CONTENT.EVENTS:
  if WORLD.data.events.has(id): story_text[CONTENT.EVENTS[id].name] = WORLD.data.events[id]
 for item in CONTENT.HOME:
  if WORLD.data.home.has(item.id): story_text[item.name] = WORLD.data.home[item.id]
 for item in CONTENT.ARENA_SKILLS:
  if WORLD.data.skills.has(item.id): story_text[item.name] = WORLD.data.skills[item.id]
 for outfit in CONTENT.SETS:
  if WORLD.data.sets.has(outfit.items[0]): story_text[outfit.name] = WORLD.data.sets[outfit.items[0]]
 for i in range(CONTENT.MISSION_IDS.size()):
  var id = CONTENT.MISSION_IDS[i]
  if not STORY.data.has(id): continue
  var source = CONTENT.MISSIONS[i]
  var translated = STORY.data[id]
  story_text[source.name] = translated.name
  story_text[source.text] = translated.text
  for n in range(mini(source.dialogue.size(),translated.dialogue.size())):
   story_text[source.dialogue[n].text] = translated.dialogue[n]
  var choices = source.get("choices",[])
  for n in range(mini(choices.size(),translated.get("choices",[]).size())):
   story_text[choices[n].text] = translated.choices[n][0]
   story_text[choices[n].response] = translated.choices[n][1]
 var tokens = RegEx.new()
 tokens.compile("%[ds]")
 for rule in FORMATS.data:
  var pattern = ""
  for ch in str(rule.pt):
   if "\\.^$|?*+()[]{}".contains(ch): pattern += "\\"
   pattern += ch
  pattern = "^"+pattern.replace("%d","(-?[0-9]+)").replace("%s","(.*?)")+"$"
  var regex = RegEx.new()
  if regex.compile(pattern) == OK:
   var types = []
   for token in tokens.search_all(str(rule.pt)): types.append(token.get_string())
   formats.append({"regex":regex,"types":types,"en":rule.en})

func load_settings():
 var cfg = ConfigFile.new()
 if cfg.load(SETTINGS) == OK:
  var saved = str(cfg.get_value("ui","locale","en"))
  if saved in SUPPORTED: locale = saved

func set_locale(value: String) -> bool:
 if value not in SUPPORTED: return false
 locale = value
 var cfg = ConfigFile.new()
 cfg.set_value("ui","locale",locale)
 return cfg.save(SETTINGS) == OK

func text(value: String) -> String:
 if locale == "en" and story_text.has(value): return str(story_text[value])
 var key = value if CATALOG.data.has(value) else str(aliases.get(value,""))
 if key.is_empty() and value == value.to_upper() and uppercase_aliases.has(value):
  var upper_key = uppercase_aliases[value]
  return str(CATALOG.data[upper_key].get(locale,CATALOG.data[upper_key].en)).to_upper()
 if key != "": return str(CATALOG.data[key].get(locale,CATALOG.data[key].en))
 if locale != "en" or value.length() > 500: return value
 if cache.has(value): return cache[value]
 var result = value
 for rule in formats:
  var found: RegExMatch = rule.regex.search(value)
  if found == null: continue
  var args = []
  for i in range(rule.types.size()):
   var part = found.get_string(i+1)
   args.append(int(part) if rule.types[i] == "%d" else text(part))
  result = str(rule.en) % args
  break
 if cache.size() >= 512: cache.clear()
 cache[value] = result
 return result
