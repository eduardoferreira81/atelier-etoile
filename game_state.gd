extends RefCounted

const SaveStore = preload("res://save_store.gd")
var load_status: String = "missing"
const SAVE_PATH = "user://atelier_progress_v4.cfg"
const CATEGORIES = ["Roupa","Cabelo","Calçado","Joia","Cenário","Objeto"]
const ECONOMY = {"wallets":["gems","seals","ribbons","petals"],"arena_cost":2,"arena_limit":5,"arena_seals":3,"arena_ribbons":2,"blueprints":{"recipe_moon":12,"recipe_jade":18},"ribbon_shop":{"tiara_gem":12},"daily_gems":5}
const CATALOG = [{"id":"rose","name":"Aurora de Rosas","cat":0,"file":"dress_rose.png","source":"starter","price":0,"tags":["romântico","gala"]},{"id":"sapphire","name":"Mar de Cristal","cat":0,"file":"dress_sapphire.png","source":"shop","price":70,"tags":["celestial","gala"]},{"id":"emerald","name":"Jardim Esmeralda","cat":0,"file":"dress_emerald.png","source":"craft","price":0,"tags":["botânico","gala"]},{"id":"street","name":"Rua Lavanda","cat":0,"file":"outfit_street.png","source":"shop","price":65,"tags":["urbano","moderno"]},{"id":"tailored","name":"Alfaiataria Rubi","cat":0,"file":"outfit_tailored.png","source":"shop","price":75,"tags":["formal","clássico"]},{"id":"lilac","name":"Lavanda","cat":1,"file":"hair_lilac.png","source":"starter","price":0,"tags":["romântico","botânico"]},{"id":"midnight","name":"Meia-noite","cat":1,"file":"hair_blue.png","source":"shop","price":35,"tags":["celestial","gala"]},{"id":"classic","name":"Clássico","cat":2,"file":"","source":"starter","price":0,"tags":["clássico"]},{"id":"goldshoes","name":"Rosa de Ouro","cat":2,"file":"shoes_rose.png","source":"shop","price":25,"tags":["romântico"]},{"id":"blueshoes","name":"Safira","cat":2,"file":"shoes_sapphire.png","source":"shop","price":30,"tags":["celestial"]},{"id":"none","name":"Sem joia","cat":3,"file":"","source":"starter","price":0,"tags":["simples"]},{"id":"crown","name":"Coroa de Rosas","cat":3,"file":"tiara.png","source":"craft","price":0,"tags":["romântico","gala"]},{"id":"palace","name":"Palácio","cat":4,"file":"palace.png","source":"starter","price":0,"tags":["gala"]},{"id":"garden","name":"Jardim Lunar","cat":4,"file":"garden.png","source":"reward","price":0,"tags":["botânico","celestial"]},{"id":"gothic","name":"Noite de Ônix","cat":0,"file":"outfit_gothic.png","source":"shop","price":85,"tags":["gótico","gala"]},{"id":"tech","name":"Órbita Solar","cat":0,"file":"outfit_tech.png","source":"shop","price":90,"tags":["futurista","moderno"]},{"id":"winter","name":"Neve de Marfim","cat":0,"file":"outfit_winter.png","source":"shop","price":80,"tags":["inverno","clássico"]},{"id":"sport","name":"Verde Atlético","cat":0,"file":"outfit_sport.png","source":"shop","price":65,"tags":["esportivo","urbano"]},{"id":"crimson","name":"Pétalas Carmesim","cat":0,"file":"outfit_crimson.png","source":"shop","price":95,"tags":["histórico","romântico"]},{"id":"hair_0","name":"Pêssego","cat":1,"file":"hair_lilac.png","source":"shop","price":25,"tags":["romântico","botânico"],"hue":0.1},{"id":"hair_1","name":"Jade","cat":1,"file":"hair_lilac.png","source":"shop","price":27,"tags":["moderno","celestial"],"hue":0.32},{"id":"hair_2","name":"Safira Clara","cat":1,"file":"hair_lilac.png","source":"shop","price":29,"tags":["romântico","gala"],"hue":0.53},{"id":"hair_3","name":"Rosa Fria","cat":1,"file":"hair_lilac.png","source":"shop","price":31,"tags":["moderno","urbano"],"hue":0.78},{"id":"hair_4","name":"Violeta","cat":1,"file":"hair_blue.png","source":"shop","price":33,"tags":["romântico","botânico"],"hue":0.1},{"id":"hair_5","name":"Turquesa","cat":1,"file":"hair_blue.png","source":"shop","price":35,"tags":["moderno","celestial"],"hue":0.32},{"id":"hair_6","name":"Índigo","cat":1,"file":"hair_blue.png","source":"shop","price":37,"tags":["romântico","gala"],"hue":0.53},{"id":"hair_7","name":"Prata Lunar","cat":1,"file":"hair_blue.png","source":"shop","price":39,"tags":["moderno","urbano"],"hue":0.78},{"id":"shoe_0","name":"Pérola","cat":2,"file":"shoes_rose.png","source":"shop","price":20,"tags":["romântico"],"hue":0.1},{"id":"shoe_1","name":"Jade Dourado","cat":2,"file":"shoes_rose.png","source":"shop","price":22,"tags":["romântico"],"hue":0.32},{"id":"shoe_2","name":"Lavanda","cat":2,"file":"shoes_rose.png","source":"shop","price":24,"tags":["romântico"],"hue":0.53},{"id":"shoe_3","name":"Rubi","cat":2,"file":"shoes_rose.png","source":"shop","price":26,"tags":["romântico"],"hue":0.78},{"id":"shoe_4","name":"Azul Glacial","cat":2,"file":"shoes_sapphire.png","source":"shop","price":28,"tags":["celestial"],"hue":0.1},{"id":"shoe_5","name":"Turquesa","cat":2,"file":"shoes_sapphire.png","source":"shop","price":30,"tags":["celestial"],"hue":0.32},{"id":"shoe_6","name":"Ametista","cat":2,"file":"shoes_sapphire.png","source":"shop","price":32,"tags":["celestial"],"hue":0.53},{"id":"shoe_7","name":"Ouro Antigo","cat":2,"file":"shoes_sapphire.png","source":"shop","price":34,"tags":["celestial"],"hue":0.78},{"id":"jewel_0","name":"Lua de Prata","cat":3,"file":"jewels/jewel_00.png","source":"shop","price":25,"tags":["celestial"]},{"id":"jewel_1","name":"Folhas de Jade","cat":3,"file":"jewels/jewel_01.png","source":"shop","price":28,"tags":["botânico"]},{"id":"jewel_2","name":"Coroa Ônix","cat":3,"file":"jewels/jewel_02.png","source":"shop","price":31,"tags":["gótico"]},{"id":"jewel_3","name":"Faixa Órbita","cat":3,"file":"jewels/jewel_03.png","source":"shop","price":34,"tags":["futurista"]},{"id":"jewel_4","name":"Cristal de Neve","cat":3,"file":"jewels/jewel_04.png","source":"shop","price":37,"tags":["inverno"]},{"id":"jewel_5","name":"Pente Carmesim","cat":3,"file":"jewels/jewel_05.png","source":"shop","price":40,"tags":["histórico"]},{"id":"jewel_6","name":"Borboleta Lilás","cat":3,"file":"jewels/jewel_06.png","source":"shop","price":43,"tags":["romântico"]},{"id":"jewel_7","name":"Louro Antigo","cat":3,"file":"jewels/jewel_07.png","source":"shop","price":46,"tags":["clássico"]},{"id":"jewel_8","name":"Estrela Safira","cat":3,"file":"jewels/jewel_08.png","source":"shop","price":49,"tags":["celestial"]},{"id":"empty","name":"Sem objeto","cat":5,"file":"","source":"starter","price":0,"tags":["simples"]},{"id":"prop_0","name":"Sombrinha Rosa","cat":5,"file":"props/prop_00.png","source":"shop","price":20,"tags":["romântico"]},{"id":"prop_1","name":"Cetro Lunar","cat":5,"file":"props/prop_01.png","source":"shop","price":23,"tags":["celestial"]},{"id":"prop_2","name":"Bolsa Esmeralda","cat":5,"file":"props/prop_02.png","source":"shop","price":26,"tags":["botânico"]},{"id":"prop_3","name":"Leque Ônix","cat":5,"file":"props/prop_03.png","source":"shop","price":29,"tags":["gótico"]},{"id":"prop_4","name":"Tablet Holográfico","cat":5,"file":"props/prop_04.png","source":"shop","price":32,"tags":["futurista"]},{"id":"prop_5","name":"Mufla de Neve","cat":5,"file":"props/prop_05.png","source":"shop","price":35,"tags":["inverno"]},{"id":"prop_6","name":"Leque Carmesim","cat":5,"file":"props/prop_06.png","source":"shop","price":38,"tags":["histórico"]},{"id":"prop_7","name":"Relógio Antigo","cat":5,"file":"props/prop_07.png","source":"shop","price":41,"tags":["clássico"]},{"id":"prop_8","name":"Buquê Violeta","cat":5,"file":"props/prop_08.png","source":"shop","price":44,"tags":["romântico"]},{"id":"prop_9","name":"Clutch Safira","cat":5,"file":"props/prop_09.png","source":"shop","price":47,"tags":["gala"]},{"id":"rose_bloom","name":"Pétalas de Rosália","cat":0,"file":"outfit_crimson.png","source":"shop","price":60,"tags":["romântico","botânico"],"hue":0.88},{"id":"rose_mist","name":"Bruma do Jardim","cat":0,"file":"dress_emerald.png","source":"shop","price":70,"tags":["botânico","gala"],"hue":0.66},{"id":"jade_silk","name":"Seda de Jade","cat":0,"file":"outfit_crimson.png","source":"shop","price":75,"tags":["histórico","botânico"],"hue":0.36},{"id":"jade_dusk","name":"Crepúsculo de Jade","cat":0,"file":"outfit_tech.png","source":"shop","price":85,"tags":["histórico","celestial"],"hue":0.15},{"id":"aurora_gem","name":"Aurora Boreal","cat":0,"file":"dress_sapphire.png","source":"premium","price":100,"tags":["celestial","gala"],"hue":0.18},{"id":"tiara_gem","name":"Diadema Astral","cat":3,"file":"tiara.png","source":"premium","price":45,"tags":["celestial","gala"],"hue":0.32},{"id":"event_rose","name":"Rosário da Primavera","cat":0,"file":"dress_rose.png","source":"event","price":60,"tags":["romântico","botânico"],"hue":0.86},{"id":"event_shoes","name":"Sapatilhas de Pétalas","cat":2,"file":"shoes_rose.png","source":"event","price":25,"tags":["romântico"],"hue":0.12},{"id":"recipe_moon","name":"Manto Lunar","cat":0,"file":"outfit_gothic.png","source":"blueprint","price":0,"tags":["gótico","celestial"],"hue":0.65},{"id":"recipe_jade","name":"Seda da Aurora","cat":0,"file":"dress_emerald.png","source":"blueprint","price":0,"tags":["botânico","formal"],"hue":0.13},{"id":"store_solstice","name":"Traje Solstício","cat":0,"file":"outfit_tech.png","source":"online","price":0,"tags":["gala","celestial"],"hue":0.22},{"id":"store_velvet","name":"Veludo Eclipse","cat":0,"file":"outfit_gothic.png","source":"online","price":0,"tags":["gala","celestial"],"hue":0.12}]
const RECIPES = {
 "recipe_moon":{"coins":90,"fabric":3,"flowers":2,"seals":0},
 "recipe_jade":{"coins":110,"fabric":4,"flowers":3,"seals":0},
 "crown":{"coins":30,"fabric":1,"flowers":2},
 "emerald":{"coins":50,"fabric":3,"flowers":2}}
const MISSIONS = [{"name":"O convite","place":"palace","text":"A curadora recebe Lina no baile de abertura. Prepare um visual romântico para a recepção.","target":["rose","lilac","classic","none","palace","empty"],"reward":35,"fabric":1,"flowers":0},{"name":"A noite de safira","place":"palace","text":"A corte celebra as estrelas. A curadora pede um visual celestial; a loja vende o vestido safira.","target":["sapphire","midnight","blueshoes","none","palace","empty"],"reward":45,"fabric":1,"flowers":1},{"name":"O jardim secreto","place":"palace","text":"O desfile homenageia as flores. Crie o vestido esmeralda na oficina e escolha um cenário botânico.","target":["emerald","lilac","classic","none","garden","empty"],"reward":55,"fabric":2,"flowers":1},{"name":"A coroa de rosas","place":"garden","text":"Prepare a coroa na oficina para a apresentação da primavera.","target":["rose","lilac","goldshoes","crown","garden","empty"],"reward":50,"fabric":1,"flowers":2},{"name":"A grande passarela","place":"garden","text":"A última apresentação mistura a moda das ruas com o Jardim Lunar. A curadora pede um visual urbano com cabelos escuros.","target":["street","midnight","classic","none","garden","empty"],"reward":70,"fabric":2,"flowers":2},{"name":"A noite de ônix","place":"palace","text":"Uma apresentação gótica pede veludo escuro e detalhes de ônix.","target":["gothic","midnight","classic","jewel_2","garden","prop_3"],"reward":80,"fabric":2,"flowers":2},{"name":"Órbita em desfile","place":"palace","text":"A passarela tecnológica recebe a coleção futurista de Lúmen.","target":["tech","midnight","classic","jewel_3","garden","prop_4"],"reward":90,"fabric":2,"flowers":2},{"name":"Festival da neve","place":"garden","text":"A curadora prepara um festival de inverno com tecidos claros.","target":["winter","midnight","classic","jewel_4","garden","prop_5"],"reward":100,"fabric":2,"flowers":2},{"name":"Circuito esportivo","place":"garden","text":"Uma apresentação esportiva celebra a energia das ruas.","target":["sport","midnight","classic","none","garden","empty"],"reward":110,"fabric":2,"flowers":2},{"name":"Pétalas de Jade","place":"garden","text":"A corte encerra a jornada com seda carmesim e bordados históricos.","target":["crimson","midnight","classic","jewel_5","garden","prop_6"],"reward":120,"fabric":2,"flowers":2},{"name":"O convite das rosas","place":"rosalia","text":"A botânica Amélia convida você para a abertura da estufa. Escolha um visual delicado.","target":["rose","lilac","classic","none","garden","empty"],"reward":110,"fabric":2,"flowers":2},{"name":"Pétalas ao amanhecer","place":"rosalia","text":"Amélia pede um visual botânico para o desfile entre roseiras.","target":["rose_bloom","lilac","goldshoes","crown","garden","prop_0"],"reward":115,"fabric":2,"flowers":2},{"name":"Baile da estufa","place":"rosalia","text":"A curadora Celeste prepara uma apresentação floral com detalhes luminosos.","target":["rose_mist","hair_1","shoe_1","jewel_1","garden","prop_2"],"reward":120,"fabric":2,"flowers":2},{"name":"A ponte de jade","place":"jade","text":"A artesã Mei recebe você na ponte e pede uma composição de inspiração histórica.","target":["crimson","lilac","classic","none","palace","empty"],"reward":125,"fabric":2,"flowers":2},{"name":"Seda ao vento","place":"jade","text":"Mei apresenta os teares do vale. Escolha uma peça de seda para a oficina.","target":["jade_silk","midnight","classic","jewel_1","palace","prop_1"],"reward":130,"fabric":2,"flowers":2},{"name":"Festival das lanternas","place":"jade","text":"O mestre Tao reúne os estilistas para uma apresentação noturna.","target":["jade_dusk","hair_6","shoe_4","jewel_5","garden","prop_6"],"reward":135,"fabric":2,"flowers":2}]
const REQUIRED = ["rose","sapphire","emerald","crown","street","gothic","tech","winter","sport","crimson","rose","rose_bloom","rose_mist","crimson","jade_silk","jade_dusk"]
const SETS = [
{"name":"Aurora de Rosas","items":["rose","lilac","goldshoes","crown","palace","prop_0"]},
{"name":"Mar de Cristal","items":["sapphire","midnight","blueshoes","jewel_8","palace","prop_1"]},
{"name":"Jardim Esmeralda","items":["emerald","hair_1","shoe_1","jewel_1","garden","prop_2"]},
{"name":"Rua Lavanda","items":["street","hair_0","shoe_0","jewel_6","garden","prop_3"]},
{"name":"Alfaiataria Rubi","items":["tailored","hair_2","shoe_2","jewel_7","garden","prop_4"]},
{"name":"Noite de Ônix","items":["gothic","hair_4","shoe_3","jewel_2","garden","prop_5"]},
{"name":"Órbita Solar","items":["tech","hair_5","shoe_4","jewel_3","garden","prop_6"]},
{"name":"Neve de Marfim","items":["winter","hair_6","shoe_5","jewel_4","garden","prop_7"]},
{"name":"Verde Atlético","items":["sport","hair_7","shoe_6","jewel_0","garden","prop_8"]},
{"name":"Pétalas Carmesim","items":["crimson","hair_3","shoe_7","jewel_5","garden","prop_9"]}
]
const LEGACY_MISSION_IDS = ["invitation","sapphire_night","secret_garden","rose_crown","grand_runway","onyx_night","solar_orbit","snow_festival","street_circuit","jade_petals","rose_invitation","dawn_petals","greenhouse_ball","jade_bridge","silk_wind","lantern_festival"]
const MISSION_IDS = ["invitation","sapphire_night","secret_garden","rose_crown","grand_runway","onyx_night","solar_orbit","snow_festival","street_circuit","jade_petals","rose_invitation","dawn_petals","greenhouse_ball","jade_bridge","silk_wind","lantern_festival"]
var unknown_mission_ids: Array = []
var unknown_owned: Array = []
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
var owned = ["rose","lilac","classic","none","palace","empty"]
var equipped = ["rose","lilac","classic","none","palace","empty"]
var cleared: Array = []
var favorites: Array = []
var looks: Array = []
var dyes: Dictionary = {}
var energy_time: int = 0
var last_claim: int = -1

func _init():
 energy_time = int(Time.get_unix_time_from_system())

func item(id: String) -> Dictionary:
 for entry in CATALOG:
  if entry.id == id:
   return entry
 return {}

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
 if i == 0: return true
 if i == 10: return cleared.has(1)
 if i == 13: return cleared.has(3)
 return cleared.has(i-1)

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

func equip(id: String) -> bool:
 var entry = item(id)
 if entry.is_empty() or not owned.has(id):
  return false
 equipped[entry.cat] = id
 return true

func score(i: int) -> int:
 var points = 0
 var weights = [25,15,15,15,15,15]
 for c in range(6):
  var target_id: String = MISSIONS[i].target[c]
  if equipped[c] == target_id:
   points += weights[c]
  else:
   var actual = item(equipped[c])
   var target = item(target_id)
   var matches = 0
   for tag in actual.tags:
    if target.tags.has(tag):
     matches += 1
   if matches > 0:
    points += int(weights[c] * 0.65)
 return points

func score_details(i: int) -> String:
 var parts = PackedStringArray()
 for c in range(6):
  var actual = item(equipped[c])
  var target = item(MISSIONS[i].target[c])
  var shared = false
  for tag in actual.tags:
   if target.tags.has(tag):
    shared = true
  var fit = "ideal" if equipped[c] == target.id else ("parcial" if shared else "sem bônus")
  parts.append(CATEGORIES[c] + ": " + fit)
 return "\n".join(parts)

func play(i: int) -> Dictionary:
 if not available_mission(i) or energy < 3:
  return {"ok":false,"text":"Missão bloqueada ou energia insuficiente."}
 if not equipped.has(REQUIRED[i]):
  return {"ok":false,"text":"Equipe %s para esta prova." % item(REQUIRED[i]).name}
 energy -= 3
 var points = score(i)
 if points < 60:
  return {"ok":true,"text":"%d/100 pontos. Ajuste o visual e tente novamente." % points}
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

func arena(i: int, now: int) -> Dictionary:
 var day = int(now / 86400)
 if day > arena_day:
  arena_day = day
  arena_plays = 0
 if i < 0 or i >= MISSIONS.size() or arena_plays >= ECONOMY.arena_limit or energy < ECONOMY.arena_cost:
  return {"ok":false,"text":"Sem tentativas ou energia."}
 energy -= ECONOMY.arena_cost
 arena_plays += 1
 var points = score(i)
 if points >= 60:
  seals += ECONOMY.arena_seals
  ribbons += ECONOMY.arena_ribbons
  return {"ok":true,"text":"%d/100 · +%d selos · +%d fitas." % [points,ECONOMY.arena_seals,ECONOMY.arena_ribbons]}
 return {"ok":true,"text":"%d/100 · Ajuste o visual para obter recompensas." % points}

func unlock_blueprint(id: String) -> bool:
 if not ECONOMY.blueprints.has(id) or blueprints.has(id) or owned.has(id): return false
 var cost = int(ECONOMY.blueprints[id])
 if seals < cost: return false
 seals -= cost
 blueprints.append(id)
 return true

func special_buy(id: String, currency: String) -> bool:
 var entry = item(id)
 if entry.is_empty() or owned.has(id): return false
 var cost = int(entry.price)
 if currency == "gems" and entry.source == "premium":
  if gems < cost: return false
  gems -= cost
 elif currency == "petals" and entry.source == "event":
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
 return true

func valid_look(pieces) -> bool:
 if not pieces is Array or pieces.size() != 6:
  return false
 for c in range(6):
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
 if entry.is_empty() or not owned.has(id) or entry.cat not in [1,2] or color_index < 0 or color_index >= DYE_COLORS.size():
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

func save(path: String = SAVE_PATH) -> Error:
 var cfg = ConfigFile.new()
 cfg.set_value("game","version",4)
 for key in ["gems","seals","ribbons","petals","blueprints","arena_day","arena_plays","quest_day","quest_wins","quest_claimed","coins","energy","fabric","flowers","owned","equipped","cleared","energy_time","last_claim","favorites","looks","dyes"]:
  cfg.set_value("game",key,get(key))
 var ids = unknown_mission_ids.duplicate()
 for i in cleared:
  if i >= 0 and i < MISSION_IDS.size() and not ids.has(MISSION_IDS[i]): ids.append(MISSION_IDS[i])
 cfg.set_value("game","cleared_ids",ids)
 cfg.set_value("game","owned",owned + unknown_owned)
 for key in extra_game:
  if not cfg.has_section_key("game",key): cfg.set_value("game",key,extra_game[key])
 return SaveStore.write(path,cfg)

func restore(path: String = SAVE_PATH) -> bool:
 var result = SaveStore.read(path)
 load_status = result.status
 if load_status not in ["ok","recovered","legacy"]: return false
 var cfg: ConfigFile = result.config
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
 var known = ["version","gems","seals","ribbons","petals","blueprints","arena_day","arena_plays","quest_day","quest_wins","quest_claimed","coins","energy","fabric","flowers","owned","equipped","cleared","cleared_ids","energy_time","last_claim","favorites","looks","dyes"]
 for key in cfg.get_section_keys("game"):
  if not known.has(key): extra_game[key] = cfg.get_value("game",key)
 unknown_owned = []
 owned = ["rose","lilac","classic","none","palace","empty"]
 var saved_owned = cfg.get_value("game","owned",[])
 if saved_owned is Array:
  for id in saved_owned:
   if not id is String: continue
   if not item(id).is_empty() and not owned.has(id):
    owned.append(id)
   elif item(id).is_empty() and not unknown_owned.has(id):
    unknown_owned.append(id)
 equipped = ["rose","lilac","classic","none","palace","empty"]
 var saved_equipped = cfg.get_value("game","equipped",[])
 if saved_equipped is Array and saved_equipped.size() in [5,6]:
  for c in range(saved_equipped.size()):
   var entry = item(str(saved_equipped[c]))
   if not entry.is_empty() and entry.cat == c and owned.has(entry.id):
    equipped[c] = entry.id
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
   if looks.size() < 10 and valid_look(pieces): looks.append(pieces)
 dyes = {}
 var sd = cfg.get_value("game","dyes",{})
 if sd is Dictionary:
  for id in owned:
   var entry = item(id)
   if entry.cat not in [1,2]: continue
   var variants = sd.get(id,[])
   if variants is Array:
    var clean = []
    for n in variants:
     if n is int and n >= 0 and n < DYE_COLORS.size() and not clean.has(n): clean.append(n)
    dyes[id] = clean
    var active = sd.get("active_"+id,-1)
    for n in clean:
     if is_equal_approx(float(active),DYE_COLORS[n]): dyes["active_"+id] = DYE_COLORS[n]
 update_energy(int(Time.get_unix_time_from_system()))
 return true
