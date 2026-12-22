extends RefCounted
const CATALOG = preload("res://localization/ui.json")
const STORY = preload("res://localization/story.en.json")
const ITEMS = preload("res://localization/catalog.en.json")
const CONTENT = preload("res://game_content.gd")
const SETTINGS = "user://atelier_settings.cfg"
const SUPPORTED = ["en","pt-BR"]
var locale = "en"
var aliases: Dictionary = {}
var story_text: Dictionary = {}

func _init():
 for key in CATALOG.data:
  aliases[CATALOG.data[key].legacy] = key
 for item in CONTENT.CATALOG:
  if ITEMS.data.has(item.id): story_text[item.name] = ITEMS.data[item.id]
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
 if key == "": return value
 return str(CATALOG.data[key].get(locale,CATALOG.data[key].en))
