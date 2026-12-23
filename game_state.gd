extends RefCounted

const Content = preload("res://game_content.gd")
const SaveStore = preload("res://save_store.gd")
const HomeLayout = preload("res://home_layout.gd")
var load_status: String = "missing"
const SAVE_PATH = "user://atelier_progress_v4.cfg"
const STYLE_SLOTS = Content.STYLE_SLOTS
const CATEGORIES = Content.CATEGORIES
const ECONOMY = Content.ECONOMY
const CATALOG = Content.CATALOG
const RECIPES = Content.RECIPES
const MISSIONS = Content.MISSIONS
const REQUIRED = Content.REQUIRED
const SETS = Content.SETS
const LEGACY_MISSION_IDS = Content.LEGACY_MISSION_IDS
const MISSION_IDS = Content.MISSION_IDS
const MISSION_GATES = Content.MISSION_GATES
const REGIONS = Content.REGIONS
const EVENTS = Content.EVENTS
const HOME = Content.HOME
const ARENA_SKILLS = Content.ARENA_SKILLS
var home_owned: Array = []
var home_layout: Dictionary = {}
var home_positions: Dictionary = {}
var makeup_custom: Dictionary = {}
var event_progress: Dictionary = {}
var story_choices: Dictionary = {}
var unknown_mission_ids: Array = []
var unknown_owned: Array = []
var preserved_content: Dictionary = {}
var extra_game: Dictionary = {}
var gems: int = 0
var seals: int = 0
var ribbons: int = 0
var petals: int = 0
var blueprints: Array = []
var arena_day: int = -1
var arena_plays: int = 0
var quest_day: int = -1
var quest_wins: int = 0
var quest_claimed: bool = false
var coins = 100
var energy = 30
var fabric = 0
var flowers = 0
var owned = ["rose","lilac","classic","none_shoes","none","palace","empty","separates","none_top","none_bottom","none_outer","none_makeup","none_head","none_hosiery","none_hand","top_rose","bottom_rose"]
var equipped = ["rose","lilac","classic","none","palace","empty","none_top","none_bottom","none_outer","none_makeup","none_head","none_hosiery","none_hand"]
var separate_memory: Dictionary = {"top":"top_rose","bottom":"bottom_rose"}
var cleared: Array = []
var favorites: Array = []
var looks: Array = []
var dyes: Dictionary = {}
var energy_time: int = 0
var last_claim: int = -1
var item_index: Dictionary = {}

func _init():
 for slot in range(13,STYLE_SLOTS.size()):
  owned.append(STYLE_SLOTS[slot].empty)
  equipped.append(STYLE_SLOTS[slot].empty)
 energy_time = int(Time.get_unix_time_from_system())
 for entry in CATALOG: item_index[entry.id] = entry

func item(id: String) -> Dictionary:
 return item_index.get(id,{})

func makeup_for(id: String) -> Dictionary:
 return makeup_custom.get(id,item(id).get("makeup",{})).duplicate(true)

func customize_makeup(id: String, lip: Array, eye: Array, strength: float, effects: Dictionary = {}) -> bool:
 if not owned.has(id) or item(id).get("cat",-1) != 9 or not item(id).has("makeup"): return false
 for color in [lip,eye]:
  if color.size() != 3: return false
  for channel in color:
   if not (channel is float or channel is int) or not is_finite(float(channel)) or channel < 0 or channel > 1: return false
 if not is_finite(strength) or strength < 0 or strength > 1: return false
 var result = {"lip":lip.duplicate(),"eye":eye.duplicate(),"strength":strength}
 for key in ["lip_strength","eye_strength","blush_strength"]:
  if effects.has(key):
   var value = effects[key]
   if not (value is float or value is int) or not is_finite(float(value)) or value < 0 or value > 1: return false
   result[key] = value
 if effects.has("blush"):
  var blush = effects.blush
  if not blush is Array or blush.size() != 3: return false
  for channel in blush:
   if not (channel is float or channel is int) or not is_finite(float(channel)) or channel < 0 or channel > 1: return false
  result.blush = blush.duplicate()
 makeup_custom[id] = result
 return true

func update_energy(now: int):
 if now < energy_time:
  energy_time = now
 if energy >= 30:
  energy_time = now
  return
 var ticks = int((now-energy_time)/300)
 if ticks > 0:
  energy = mini(30,energy+ticks)
  energy_time = now if energy == 30 else energy_time+ticks*300

func available_mission(i: int) -> bool:
 if i < 0 or i >= MISSIONS.size(): return false
 var gates = MISSIONS[i].get("requires",MISSION_GATES.get(MISSION_IDS[i],[]))
 for id in gates:
  var index = MISSION_IDS.find(id)
  if index < 0 or not cleared.has(index): return false
 return true

func region(id: String) -> Dictionary:
 for r in REGIONS:
  if r.id == id: return r
 return {}

func region_available(id: String) -> bool:
 var r = region(id)
 if r.is_empty(): return false
 for gate in r.requires:
  var i = MISSION_IDS.find(gate)
  if i < 0 or not cleared.has(i): return false
 return true

func required_item(i: int) -> String:
 return str(MISSIONS[i].get("required",REQUIRED[i] if i < REQUIRED.size() else ""))

func required_satisfied(i: int, look: Array) -> bool:
 var required = required_item(i)
 if required == "" or look.has(required): return true
 var mission = MISSIONS[i]
 return bool(mission.get("allow_separates",false)) and required == mission.target[0] and legacy_slot_match(look,mission.target,0) == 2

func buy(id: String) -> bool:
 var entry = item(id)
 if entry.is_empty() or entry.source != "shop" or owned.has(id) or coins < entry.price:
  return false
 coins -= entry.price
 owned.append(id)
 return true

func craft(id: String) -> bool:
 if not RECIPES.has(id) or owned.has(id):
  return false
 if ECONOMY.blueprints.has(id) and not blueprints.has(id): return false
 var r = RECIPES[id]
 if coins < r.coins or fabric < r.fabric or flowers < r.flowers:
  return false
 coins -= r.coins
 fabric -= r.fabric
 flowers -= r.flowers
 owned.append(id)
 return true

# Remember only owned pieces in their proper slots. Preview never changes memory.
func remember_separates(look: Array, memory: Dictionary, available: Array) -> void:
 if look.size() != STYLE_SLOTS.size() or look[0] != "separates": return
 for pair in [[6,"top","none_top"],[7,"bottom","none_bottom"]]:
  var id = str(look[pair[0]])
  if id != pair[2] and available.has(id) and item(id).get("cat",-1) == pair[0]:
   memory[pair[1]] = id

func remembered_piece(memory: Dictionary, key: String, slot: int, available: Array) -> String:
 var fallback = "top_rose" if slot == 6 else "bottom_rose"
 var id = str(memory.get(key,fallback))
 if available.has(id) and item(id).get("cat",-1) == slot and id != STYLE_SLOTS[slot].empty: return id
 if available.has(fallback): return fallback
 return str(STYLE_SLOTS[slot].empty)

# Build a preview without changing ownership or the current outfit.
func outfit_with(id: String, original: Array = [], memory: Dictionary = {}, available: Array = []) -> Array:
 var entry = item(id)
 var next = equipped.duplicate() if original.is_empty() else original.duplicate()
 if entry.is_empty() or next.size() != STYLE_SLOTS.size(): return next
 var remembered = separate_memory if memory.is_empty() else memory
 var allowed = owned if available.is_empty() else available
 var top = remembered_piece(remembered,"top",6,allowed)
 var bottom = remembered_piece(remembered,"bottom",7,allowed)
 var c: int = entry.cat
 if c == 0 and id != "separates":
  next[6] = "none_top"
  next[7] = "none_bottom"
 elif c in [6,7] and id not in ["none_top","none_bottom"]:
  if next[0] != "separates":
   next[0] = "separates"
   next[6] = top
   next[7] = bottom
 elif c == 0 and id == "separates" and next[0] != "separates":
  next[6] = top
  next[7] = bottom
 elif id in ["none_top","none_bottom"] and next[0] == "separates":
  next[0] = "rose"
  next[6] = "none_top"
  next[7] = "none_bottom"
 next[c] = id
 return next

func equip(id: String) -> bool:
 if item(id).is_empty() or not owned.has(id): return false
 remember_separates(equipped,separate_memory,owned)
 equipped = outfit_with(id)
 remember_separates(equipped,separate_memory,owned)
 return true

# Optional weighted criteria for new challenges. Each criterion has a slot, tag and weight.
func score_style(look: Array, criteria: Array) -> int:
 var points = 0.0
 var total = 0.0
 for rule in criteria:
  var c = int(rule.get("slot",-1))
  var weight = float(rule.get("weight",0))
  if c < 0 or c >= look.size() or weight <= 0: continue
  var entry = item(str(look[c]))
  total += weight
  if not entry.is_empty() and entry.tags.has(rule.get("tag","")): points += weight
 return roundi(100.0 * points / total) if total > 0 else 0

func legacy_slot_match(look: Array, target: Array, slot: int) -> int:
 var wanted = item(str(target[slot]))
 if look[slot] == target[slot]: return 2
 if slot == 0 and look[0] == "separates":
  var matches = 0
  for piece_slot in [6,7]:
   var piece = item(str(look[piece_slot]))
   if piece.get("tags",[]).any(func(tag): return wanted.get("tags",[]).has(tag)): matches += 1
  return matches
 var actual = item(str(look[slot]))
 return 1 if actual.get("tags",[]).any(func(tag): return wanted.get("tags",[]).has(tag)) else 0

# Rows retain the original weight so the result screen can explain the score.
func score_breakdown(i: int, look: Array) -> Array:
 var rows = []
 var rules = MISSIONS[i].get("style_targets",[])
 if not rules.is_empty():
  for rule in rules:
   var c = int(rule.slot)
   var weight = int(rule.weight)
   if c < 0 or c >= look.size() or weight <= 0: continue
   var matched = item(str(look[c])).get("tags",[]).has(rule.tag)
   rows.append({"slot":c,"tag":str(rule.tag),"earned":weight if matched else 0,"possible":weight})
  return rows
 var weights = [25,15,15,15,15,15]
 for c in range(6):
  var level = legacy_slot_match(look,MISSIONS[i].target,c)
  var earned = weights[c] if level == 2 else (int(weights[c]*0.65) if level == 1 else 0)
  rows.append({"slot":c,"tag":"","earned":earned,"possible":weights[c]})
 return rows

func score(i: int) -> int:
 if not MISSIONS[i].get("style_targets",[]).is_empty():
  return score_style(equipped,MISSIONS[i].style_targets)
 var points = 0
 for row in score_breakdown(i,equipped): points += int(row.earned)
 return points

func score_details(i: int) -> String:
 if not MISSIONS[i].get("style_targets",[]).is_empty():
  var rules = PackedStringArray()
  for rule in MISSIONS[i].style_targets:
   rules.append(CATEGORIES[int(rule.slot)] + " · " + str(rule.tag))
  return "\n".join(rules)
 var parts = PackedStringArray()
 for c in range(6):
  var match_level = legacy_slot_match(equipped,MISSIONS[i].target,c)
  var fit = "ideal" if match_level == 2 else ("parcial" if match_level == 1 else "sem bônus")
  parts.append(CATEGORIES[c] + ": " + fit)
 return "\n".join(parts)

func play(i: int) -> Dictionary:
 if not available_mission(i) or energy < 3:
  return {"ok":false,"text":"Missão bloqueada ou energia insuficiente."}
 var required = required_item(i)
 if not required_satisfied(i,equipped):
  return {"ok":false,"text":"Equipe %s para esta prova." % item(required).name}
 energy -= 3
 var points = score(i)
 if points < 60:
  return {"ok":true,"text":"%d/100 pontos. Ajuste o visual e tente novamente." % points}
 record_event_win(i,int(Time.get_unix_time_from_system()))
 var mission = MISSIONS[i]
 var first = not cleared.has(i)
 if first:
  cleared.append(i)
  petals += 5
  if cleared.size() % 3 == 0: gems += 10
 roll_quest(int(Time.get_unix_time_from_system()))
 quest_wins += 1
 var reward = mission.reward if first else 12
 coins += reward
 fabric += mission.fabric if first else 1
 flowers += mission.flowers if first else 0
 if i == 1 and not owned.has("garden"):
  owned.append("garden")
 return {"ok":true,"text":"%d/100 pontos. +%d moedas, +%d tecido, +%d flores.%s" % [points,reward,mission.fabric if first else 1,mission.flowers if first else 0," Jardim desbloqueado." if first and i == 1 else ""]}

func event_key(id: String, now: int) -> String:
 if not event_active(id,now): return ""
 return id+":"+str(int((now-int(EVENTS[id].epoch))/int(EVENTS[id].period)))

func record_event_win(mission: int, now: int):
 for id in EVENTS:
  var key = event_key(id,now)
  if key == "": continue
  var record = event_progress.get(key,{"missions":[],"claimed":false})
  if not record.missions.has(MISSION_IDS[mission]): record.missions.append(MISSION_IDS[mission])
  event_progress[key] = record

func claim_event(id: String, now: int) -> bool:
 var key = event_key(id,now)
 var record = event_progress.get(key,{})
 if key == "" or record.is_empty() or record.get("claimed",false) or record.get("missions",[]).size() < 2: return false
 record.claimed = true
 event_progress[key] = record
 petals += 10
 return true

func choose_story(mission: int, choice: int) -> bool:
 if mission < 0 or mission >= MISSIONS.size() or not available_mission(mission): return false
 var choices = MISSIONS[mission].get("choices",[])
 if choice < 0 or choice >= choices.size(): return false
 story_choices[MISSION_IDS[mission]] = choice
 return true

func gather(kind: String) -> bool:
 if energy < 2 or kind not in ["fabric","flowers"]:
  return false
 energy -= 2
 if kind == "fabric":
  fabric += 1
 else:
  flowers += 1
 return true

func claim_daily(now: int) -> bool:
 var day = int(now/86400)
 if day <= last_claim:
  return false
 last_claim = day
 coins += 20
 return true

# Daily resets use UTC days. Moving the clock backwards never grants another allowance.
func roll_quest(now: int):
 var day = int(now / 86400)
 if day > quest_day:
  quest_day = day
  quest_wins = 0
  quest_claimed = false

func claim_quest(now: int) -> bool:
 roll_quest(now)
 if quest_wins < 2 or quest_claimed: return false
 quest_claimed = true
 gems += ECONOMY.daily_gems
 return true

func arena_score(i: int, skills: Array = []) -> Dictionary:
 if i < 0 or i >= MISSIONS.size() or skills.size() > 2: return {}
 var used = []
 var bonus = 0
 var activations = []
 for id in skills:
  var found = false
  for skill in ARENA_SKILLS:
   if skill.id == id:
    if used.has(id): return {}
    used.append(id)
    found = true
    var matches = equipped.any(func(piece): return item(piece).get("tags",[]).has(skill.tag))
    if matches: bonus += int(skill.bonus)
    activations.append({"name":skill.name,"points":int(skill.bonus) if matches else 0})
    break
  if not found: return {}
 var base = score(i)
 var points = mini(100,base+bonus)
 var opponent = 60+(i*7)%23
 return {"points":points,"opponent":opponent,"won":points>=opponent,"bonus":bonus,"base":base,"activations":activations}

func arena(i: int, now: int, skills: Array = []) -> Dictionary:
 var day = int(now / 86400)
 if day > arena_day:
  arena_day = day
  arena_plays = 0
 if i < 0 or i >= MISSIONS.size() or arena_plays >= ECONOMY.arena_limit or energy < ECONOMY.arena_cost:
  return {"ok":false,"text":"Sem tentativas ou energia."}
 var duel = arena_score(i,skills)
 if duel.is_empty(): return {"ok":false,"text":"Habilidades inválidas."}
 energy -= ECONOMY.arena_cost
 arena_plays += 1
 var points = int(duel.points)
 if duel.won:
  seals += ECONOMY.arena_seals
  ribbons += ECONOMY.arena_ribbons
  duel.merge({"ok":true,"text":"Vitória · %d contra %d · +%d selos · +%d fitas." % [points,duel.opponent,ECONOMY.arena_seals,ECONOMY.arena_ribbons]})
 else:
  duel.merge({"ok":true,"text":"Derrota · %d contra %d. Ajuste o visual." % [points,duel.opponent]})
 return duel

func unlock_blueprint(id: String) -> bool:
 if not ECONOMY.blueprints.has(id) or blueprints.has(id) or owned.has(id): return false
 var cost = int(ECONOMY.blueprints[id])
 if seals < cost: return false
 seals -= cost
 blueprints.append(id)
 return true

# Offline schedules use UTC device time. Online events require server time in production.
func event_active(id: String, now: int) -> bool:
 if not EVENTS.has(id): return false
 var event = EVENTS[id]
 return now >= int(event.epoch) and (now-int(event.epoch)) % int(event.period) < int(event.duration)

func special_buy(id: String, currency: String) -> bool:
 var entry = item(id)
 if entry.is_empty() or owned.has(id): return false
 var cost = int(entry.price)
 if currency == "gems" and entry.source == "premium":
  if gems < cost: return false
  gems -= cost
 elif currency == "petals" and entry.source == "event":
  if not event_active(str(entry.get("eventId","")),int(Time.get_unix_time_from_system())): return false
  if petals < cost: return false
  petals -= cost
 elif currency == "ribbons" and ECONOMY.ribbon_shop.has(id):
  cost = int(ECONOMY.ribbon_shop[id])
  if ribbons < cost: return false
  ribbons -= cost
 else: return false
 owned.append(id)
 return true

const DYE_COLORS = [0.0, 0.17, 0.33, 0.50, 0.67, 0.83]

func toggle_favorite(id: String) -> bool:
 if not owned.has(id):
  return false
 if favorites.has(id):
  favorites.erase(id)
 else:
  favorites.append(id)
 return true

func save_look() -> bool:
 if looks.size() >= 10:
  return false
 looks.append(equipped.duplicate())
 return true

func load_look(index: int) -> bool:
 if index < 0 or index >= looks.size():
  return false
 var pieces = looks[index]
 if not valid_look(pieces):
  return false
 equipped = pieces.duplicate()
 remember_separates(equipped,separate_memory,owned)
 return true

func valid_look(pieces) -> bool:
 if not pieces is Array or pieces.size() != STYLE_SLOTS.size():
  return false
 for c in range(STYLE_SLOTS.size()):
  var entry = item(str(pieces[c]))
  if entry.is_empty() or entry.cat != c or not owned.has(pieces[c]):
   return false
 return true

func delete_look(index: int) -> bool:
 if index < 0 or index >= looks.size():
  return false
 looks.remove_at(index)
 return true

func dye(id: String, color_index: int) -> bool:
 var entry = item(id)
 if entry.is_empty() or not owned.has(id) or entry.cat not in [0,1,2,6,7,8] or entry.file == "" or color_index < 0 or color_index >= DYE_COLORS.size():
  return false
 var variants: Array = dyes.get(id, [])
 if variants.has(color_index) or coins < 15:
  return false
 coins -= 15
 variants.append(color_index)
 dyes[id] = variants
 dyes["active_"+id] = DYE_COLORS[color_index]
 return true

func item_hue(id: String) -> float:
 return float(item(id).get("hue",0)) + float(dyes.get("active_"+id,0))

func activate_dye(id: String, color_index: int) -> bool:
 if color_index == -1 and owned.has(id):
  dyes.erase("active_"+id)
  return true
 if not dyes.get(id,[]).has(color_index):
  return false
 dyes["active_"+id] = DYE_COLORS[color_index]
 return true

func home_item(id: String) -> Dictionary:
 for entry in HOME:
  if entry.id == id: return entry
 return {}

func home_apply(id: String) -> bool:
 var entry = home_item(id)
 if entry.is_empty(): return false
 if not home_owned.has(id):
  if coins < entry.price: return false
  coins -= entry.price
  home_owned.append(id)
 home_layout[entry.slot] = id
 return true

func home_position(slot: String) -> Vector2:
 var point = home_positions.get(slot,HomeLayout.default_position(slot))
 return HomeLayout.constrain(slot,point) if point is Vector2 else HomeLayout.default_position(slot)

func home_move(slot: String, point: Vector2) -> bool:
 if not home_layout.has(slot) or not HomeLayout.BOXES.has(slot) or not point.is_finite(): return false
 home_positions[slot] = HomeLayout.constrain(slot,point)
 return true

func home_remove(slot: String) -> void:
 home_layout.erase(slot)
 home_positions.erase(slot)

func to_config() -> ConfigFile:
 var cfg = ConfigFile.new()
 cfg.set_value("game","version",9)
 for key in ["gems","seals","ribbons","petals","blueprints","arena_day","arena_plays","quest_day","quest_wins","quest_claimed","coins","energy","fabric","flowers","owned","equipped","cleared","energy_time","last_claim","favorites","looks","dyes","home_owned","home_layout","home_positions","makeup_custom","event_progress","story_choices","separate_memory"]:
  cfg.set_value("game",key,get(key))
 var ids = unknown_mission_ids.duplicate()
 for i in cleared:
  if i >= 0 and i < MISSION_IDS.size() and not ids.has(MISSION_IDS[i]): ids.append(MISSION_IDS[i])
 cfg.set_value("game","cleared_ids",ids)
 cfg.set_value("game","owned",owned + unknown_owned)
 if not preserved_content.is_empty(): cfg.set_value("game","preserved_content",preserved_content)
 for key in extra_game:
  if not cfg.has_section_key("game",key): cfg.set_value("game",key,extra_game[key])
 return cfg

func save(path: String = SAVE_PATH) -> Error:
 return SaveStore.write(path,to_config())

func restore(path: String = SAVE_PATH) -> bool:
 var result = SaveStore.read(path)
 load_status = result.status
 if load_status not in ["ok","recovered","legacy"]: return false
 var cfg: ConfigFile = result.config
 rehydrate_preserved_content(cfg)
 home_owned = []
 home_layout = {}
 home_positions = {}
 var saved_home = cfg.get_value("game","home_owned",[])
 if saved_home is Array:
  for id in saved_home:
   if id is String and not home_item(id).is_empty() and not home_owned.has(id): home_owned.append(id)
 var layout = cfg.get_value("game","home_layout",{})
 if layout is Dictionary:
  for slot in ["wall","table","floor"]:
   var id = str(layout.get(slot,""))
   if home_owned.has(id) and home_item(id).get("slot","") == slot: home_layout[slot] = id
 var positions = cfg.get_value("game","home_positions",{})
 if positions is Dictionary:
  for slot in home_layout:
   var point = positions.get(slot)
   if point is Vector2 and point.is_finite(): home_positions[slot] = HomeLayout.constrain(slot,point)
 for key in ["gems","seals","ribbons","petals","arena_plays","quest_wins"]:
  set(key,maxi(0,int(cfg.get_value("game",key,0))))
 arena_plays = mini(arena_plays,ECONOMY.arena_limit)
 arena_day = int(cfg.get_value("game","arena_day",-1))
 quest_day = int(cfg.get_value("game","quest_day",-1))
 quest_claimed = bool(cfg.get_value("game","quest_claimed",false))
 blueprints = []
 var bp = cfg.get_value("game","blueprints",[])
 if bp is Array:
  for id in bp:
   if ECONOMY.blueprints.has(id) and not blueprints.has(id): blueprints.append(id)
 coins = maxi(0,int(cfg.get_value("game","coins",100)))
 energy = clampi(int(cfg.get_value("game","energy",30)),0,30)
 fabric = maxi(0,int(cfg.get_value("game","fabric",0)))
 flowers = maxi(0,int(cfg.get_value("game","flowers",0)))
 energy_time = int(cfg.get_value("game","energy_time",Time.get_unix_time_from_system()))
 last_claim = int(cfg.get_value("game","last_claim",-1))
 extra_game = {}
 var known = ["version","gems","seals","ribbons","petals","blueprints","arena_day","arena_plays","quest_day","quest_wins","quest_claimed","coins","energy","fabric","flowers","owned","equipped","cleared","cleared_ids","energy_time","last_claim","favorites","looks","dyes","home_owned","home_layout","home_positions","makeup_custom","event_progress","story_choices","separate_memory","preserved_content"]
 for key in cfg.get_section_keys("game"):
  if not known.has(key): extra_game[key] = cfg.get_value("game",key)
 unknown_owned = []
 owned = ["rose","lilac","classic","none_shoes","none","palace","empty","separates","none_top","none_bottom","none_outer","none_makeup","none_head","none_hosiery","none_hand","top_rose","bottom_rose"]
 for slot in range(13,STYLE_SLOTS.size()): owned.append(STYLE_SLOTS[slot].empty)
 var saved_owned = cfg.get_value("game","owned",[])
 if saved_owned is Array:
  for id in saved_owned:
   if not id is String: continue
   if not item(id).is_empty() and not owned.has(id):
    owned.append(id)
   elif item(id).is_empty() and not unknown_owned.has(id):
    unknown_owned.append(id)
 story_choices = {}
 var saved_choices = cfg.get_value("game","story_choices",{})
 if saved_choices is Dictionary:
  for id in saved_choices:
   var index = MISSION_IDS.find(id)
   var choice = saved_choices[id]
   if index >= 0 and choice is int and choice >= 0 and choice < MISSIONS[index].get("choices",[]).size():
    story_choices[id] = choice
 event_progress = {}
 var saved_events = cfg.get_value("game","event_progress",{})
 if saved_events is Dictionary:
  for key in saved_events:
   var parts = str(key).split(":")
   var record = saved_events[key]
   if parts.size() != 2 or not EVENTS.has(parts[0]) or not parts[1].is_valid_int() or not record is Dictionary or not record.get("missions") is Array: continue
   var missions = []
   for id in record.missions:
    if MISSION_IDS.has(id) and not missions.has(id): missions.append(id)
   event_progress[key] = {"missions":missions,"claimed":bool(record.get("claimed",false))}
 makeup_custom = {}
 var saved_makeup = cfg.get_value("game","makeup_custom",{})
 if saved_makeup is Dictionary:
  for id in saved_makeup:
   var m = saved_makeup[id]
   if id is String and m is Dictionary and m.get("lip") is Array and m.get("eye") is Array and (m.get("strength") is float or m.get("strength") is int):
    customize_makeup(id,m.lip,m.eye,float(m.strength),m)
 equipped = ["rose","lilac","classic","none","palace","empty","none_top","none_bottom","none_outer","none_makeup","none_head","none_hosiery","none_hand"]
 var saved_equipped = cfg.get_value("game","equipped",[])
 for slot in range(13,STYLE_SLOTS.size()): equipped.append(STYLE_SLOTS[slot].empty)
 if saved_equipped is Array and saved_equipped.size() in [5,6,13,STYLE_SLOTS.size()]:
  for c in range(saved_equipped.size()):
   var entry = item(str(saved_equipped[c]))
   if not entry.is_empty() and entry.cat == c and owned.has(entry.id):
    equipped[c] = entry.id
 separate_memory = {"top":"top_rose","bottom":"bottom_rose"}
 var saved_memory = cfg.get_value("game","separate_memory",{})
 if saved_memory is Dictionary:
  separate_memory["top"] = remembered_piece(saved_memory,"top",6,owned)
  separate_memory["bottom"] = remembered_piece(saved_memory,"bottom",7,owned)
 remember_separates(equipped,separate_memory,owned)
 cleared = []
 unknown_mission_ids = []
 var saved_ids = cfg.get_value("game","cleared_ids") if cfg.has_section_key("game","cleared_ids") else null
 if saved_ids is not Array:
  saved_ids = []
  var old = cfg.get_value("game","cleared",[])
  if old is Array:
   for i in old:
    if i is int and i >= 0 and i < LEGACY_MISSION_IDS.size(): saved_ids.append(LEGACY_MISSION_IDS[i])
 for id in saved_ids:
  if not id is String: continue
  var index = MISSION_IDS.find(id)
  if index >= 0 and not cleared.has(index): cleared.append(index)
  elif index < 0 and not unknown_mission_ids.has(id): unknown_mission_ids.append(id)
 favorites = []
 var sf = cfg.get_value("game","favorites",[])
 if sf is Array:
  for id in sf:
   if owned.has(id) and not favorites.has(id): favorites.append(id)
 looks = []
 var sl = cfg.get_value("game","looks",[])
 if sl is Array:
  for pieces in sl:
   if not pieces is Array: continue
   var migrated = pieces.duplicate()
   if migrated.size() in [5,6,13]:
    if migrated.size() == 5: migrated.append("empty")
    for c in range(migrated.size(),STYLE_SLOTS.size()): migrated.append(STYLE_SLOTS[c].empty)
   if looks.size() < 10 and valid_look(migrated): looks.append(migrated)
 dyes = {}
 var sd = cfg.get_value("game","dyes",{})
 if sd is Dictionary:
  for id in owned:
   var entry = item(id)
   if entry.cat not in [0,1,2,6,7,8] or entry.file == "": continue
   var variants = sd.get(id,[])
   if variants is Array:
    var clean = []
    for n in variants:
     if n is int and n >= 0 and n < DYE_COLORS.size() and not clean.has(n): clean.append(n)
    dyes[id] = clean
    var active = sd.get("active_"+id,-1)
    for n in clean:
     if is_equal_approx(float(active),DYE_COLORS[n]): dyes["active_"+id] = DYE_COLORS[n]
 capture_preserved_content(cfg)
 update_energy(int(Time.get_unix_time_from_system()))
 return true

# Keep data from an unrecognized catalog without equipping or granting it.
# The archive survives subsequent saves and can be inspected during recovery.
func capture_preserved_content(cfg: ConfigFile):
 var prior = cfg.get_value("game","preserved_content",{})
 preserved_content = prior.duplicate(true) if prior is Dictionary else {}
 for key in ["equipped","looks","favorites","blueprints","home_owned"]:
  var raw = cfg.get_value("game",key,[])
  if not raw is Array: continue
  var missing = []
  if key == "equipped":
   for id in raw:
    if id is String and item(id).is_empty(): missing = raw.duplicate(true); break
  elif key == "looks":
   for look in raw:
    if not look is Array: continue
    for id in look:
     if id is String and item(id).is_empty():
      missing.append(look.duplicate(true))
      break
  else:
   for id in raw:
    if id is String:
     var known = not item(id).is_empty() if key == "favorites" else (ECONOMY.blueprints.has(id) if key == "blueprints" else not home_item(id).is_empty())
     if not known: missing.append(id)
  if missing.is_empty(): continue
  var previous = preserved_content.get(key,[])
  var combined = previous.duplicate(true) if previous is Array else []
  if key == "equipped":
   if combined.is_empty(): combined = missing
  else:
   for value in missing:
    if not combined.has(value): combined.append(value)
  preserved_content[key] = combined
 for key in ["story_choices","event_progress","makeup_custom","dyes","home_layout","home_positions"]:
  var raw = cfg.get_value("game",key,{})
  if not raw is Dictionary: continue
  var unknown = {}
  for id in raw:
   if not id is String: continue
   var keep = false
   match key:
    "story_choices": keep = not MISSION_IDS.has(id)
    "event_progress":
     keep = not EVENTS.has(id.get_slice(":",0))
     if not keep and raw[id] is Dictionary and raw[id].get("missions") is Array:
      for mission in raw[id].missions:
       if mission is String and not MISSION_IDS.has(mission): keep = true
    "makeup_custom": keep = item(id).is_empty()
    "dyes": keep = item(id.trim_prefix("active_")).is_empty()
    "home_layout": keep = raw[id] is String and home_item(raw[id]).is_empty()
    "home_positions":
     var layouts = preserved_content.get("home_layout",{})
     keep = layouts is Dictionary and layouts.has(id)
   if keep: unknown[id] = raw[id]
  if unknown.is_empty(): continue
  var previous = preserved_content.get(key,{})
  var combined = previous.duplicate(true) if previous is Dictionary else {}
  combined.merge(unknown,true)
  preserved_content[key] = combined

func saved_owns(cfg: ConfigFile, id: String) -> bool:
 if item(id).is_empty(): return false
 var saved = cfg.get_value("game","owned",[])
 if saved is Array and saved.has(id): return true
 if id in ["rose","lilac","classic","none_shoes","none","palace","empty","separates","none_top","none_bottom","none_outer","none_makeup","none_head","none_hosiery","none_hand","top_rose","bottom_rose"]: return true
 for slot in STYLE_SLOTS:
  if slot.empty == id: return true
 return false

# Restore archived records once their content becomes available. Existing
# records take precedence, and the normal validators still inspect all values.
func rehydrate_preserved_content(cfg: ConfigFile):
 if not cfg.has_section_key("game","preserved_content"): return
 var source = cfg.get_value("game","preserved_content",{})
 if not source is Dictionary: return
 var archive = source.duplicate(true)
 for key in ["favorites","blueprints","home_owned","looks"]:
  var pending = archive.get(key,[])
  var current = cfg.get_value("game",key,[])
  if not pending is Array or not current is Array: continue
  var remaining = []
  for value in pending:
   var available = false
   if key == "looks" and value is Array:
    available = value.size() in [5,6,13,STYLE_SLOTS.size()]
    for slot in range(value.size()):
     var id = value[slot]
     if not id is String or not saved_owns(cfg,id) or item(id).get("cat",-1) != slot: available = false
    available = available and current.size() < 10
   elif value is String:
    if key == "favorites": available = saved_owns(cfg,value)
    elif key == "blueprints": available = ECONOMY.blueprints.has(value)
    elif key == "home_owned": available = not home_item(value).is_empty()
   if available:
    if not current.has(value): current.append(value)
   else: remaining.append(value)
  cfg.set_value("game",key,current)
  if remaining.is_empty(): archive.erase(key)
  else: archive[key] = remaining
 for key in ["story_choices","event_progress","makeup_custom","dyes","home_layout","home_positions"]:
  var pending = archive.get(key,{})
  var current = cfg.get_value("game",key,{})
  if not pending is Dictionary or not current is Dictionary: continue
  var remaining = {}
  for id in pending:
   if not id is String: remaining[id] = pending[id]; continue
   var available = false
   match key:
    "story_choices":
     var index = MISSION_IDS.find(id)
     available = index >= 0 and pending[id] is int and pending[id] >= 0 and pending[id] < MISSIONS[index].get("choices",[]).size()
    "event_progress": available = EVENTS.has(id.get_slice(":",0))
    "makeup_custom": available = saved_owns(cfg,id) and item(id).get("cat",-1) == 9
    "dyes": available = saved_owns(cfg,id.trim_prefix("active_"))
    "home_layout":
     var homes = cfg.get_value("game","home_owned",[])
     available = pending[id] is String and homes is Array and homes.has(pending[id]) and home_item(pending[id]).get("slot","") == id
    "home_positions":
     var layouts = cfg.get_value("game","home_layout",{})
     available = current.has(id) or (layouts is Dictionary and layouts.has(id))
   if not available:
    remaining[id] = pending[id]
   elif not current.has(id):
    current[id] = pending[id]
   elif key == "event_progress" and current[id] is Dictionary and pending[id] is Dictionary:
    var old_missions = pending[id].get("missions",[])
    var new_missions = current[id].get("missions",[])
    if old_missions is Array and new_missions is Array:
     for mission in old_missions:
      if MISSION_IDS.has(mission) and not new_missions.has(mission): new_missions.append(mission)
     current[id]["missions"] = new_missions
     for mission in old_missions:
      if not MISSION_IDS.has(mission): remaining[id] = pending[id]
  cfg.set_value("game",key,current)
  if remaining.is_empty(): archive.erase(key)
  else: archive[key] = remaining
 if archive.is_empty(): cfg.erase_section_key("game","preserved_content")
 else: cfg.set_value("game","preserved_content",archive)
