extends SceneTree
const State = preload("res://game_state.gd")
func _initialize():
 call_deferred("run")

func run():
 var language = preload("res://localization/localizer.gd").new()
 assert(language.locale == "en")
 assert(language.text("Provador") == "Wardrobe")
 assert(language.text("Nota S · 100/100") == "Grade S · 100/100")
 assert(language.text("100/100 pontos. +35 moedas, +1 tecido, +0 flores. Jardim desbloqueado.") == "100/100 points. +35 coins, +1 fabric, +0 flowers. Garden unlocked.")
 assert(language.text("Sua posição · 2º · 35 pontos") == "Your rank · 2 · 35 points")
 assert(language.text("Aurora de Rosas") == "Rose Dawn")
 assert(language.text("Brincos Safira") == "Sapphire Earrings")
 assert(language.text("Peça exigida: Aurora de Rosas") == "Required item: Rose Dawn")
 assert(language.text("100 M · 30 E · 0 D") == "100 C · 30 E · 0 G")
 assert(language.text("100/100 pontos. +35 moedas, +1 tecido, +0 flores.") == "100/100 points. +35 coins, +1 fabric, +0 flowers.")
 assert(language.text(State.MISSIONS[0].name) == "The Invitation")
 assert(language.set_locale("pt-BR") and language.text("Provador") == "Provador")
 var language_restored = preload("res://localization/localizer.gd").new()
 language_restored.load_settings()
 assert(language_restored.locale == "pt-BR")
 assert(not language_restored.set_locale("invalid"))
 var settings = ProjectSettings.globalize_path("user://atelier_settings.cfg")
 if FileAccess.file_exists(settings): DirAccess.remove_absolute(settings)
 var s = State.new()
 s.coins = 1000
 var scoring = State.new()
 assert(scoring.equip("separates") and scoring.score(0) == 100)
 assert(scoring.required_satisfied(0,scoring.equipped))
 scoring.owned.append("top_sapphire")
 assert(scoring.equip("top_sapphire") and scoring.score(0) == 91)
 assert(not scoring.required_satisfied(0,scoring.equipped))
 assert(s.equipped.size() == State.STYLE_SLOTS.size())
 # Synthetic entries exercise independent slots without adding production art or purchases.
 var earrings = {"id":"test_earrings","cat":14,"name":"Brincos","file":"","tags":[]}
 var necklace = {"id":"test_neck","cat":15,"name":"Colar","file":"","tags":[]}
 for entry in [earrings,necklace]:
  s.item_index[entry.id] = entry
  s.owned.append(entry.id)
 assert(s.equip("test_earrings") and s.equip("test_neck"))
 assert(s.equipped[14] == "test_earrings" and s.equipped[15] == "test_neck")
 assert(s.valid_look(s.equipped))
 for id in ["blouse_teal","trousers_ivory","shorts_sapphire","stockings_sapphire"]:
  assert(s.buy(id) and s.equip(id))
 assert(s.equipped[6] == "blouse_teal" and s.equipped[7] == "shorts_sapphire" and s.equipped[11] == "stockings_sapphire")
 for id in ["barrette_rose","earrings_sapphire","belt_rose","bracelet_left","bracelet_right","wings_moon","mask_rose","fan_sapphire"]:
  assert(s.buy(id))
  assert(s.equip(id))
 assert(s.valid_look(s.equipped))
 # Switching to a dress must not erase the chosen separates or mutate on preview.
 for id in ["top_sapphire","bottom_sapphire"]: s.owned.append(id)
 assert(s.equip("top_sapphire") and s.equip("bottom_sapphire"))
 assert(s.equip("rose"))
 var memory_before = s.separate_memory.duplicate()
 var preview = s.outfit_with("separates")
 assert(preview[6] == "top_sapphire" and preview[7] == "bottom_sapphire")
 assert(s.separate_memory == memory_before and s.equipped[0] == "rose")
 var memory_path = "user://wardrobe_memory_test.cfg"
 assert(s.save(memory_path) == OK)
 var restored = State.new()
 assert(restored.restore(memory_path))
 assert(restored.equip("separates") and restored.equipped[6] == "top_sapphire" and restored.equipped[7] == "bottom_sapphire")
 restored.separate_memory = {"top":"rose","bottom":"missing"}
 var safe = restored.outfit_with("rose")
 assert(safe[6] == "none_top" and safe[7] == "none_bottom")
 var online = preload("res://online_loadout.gd").new()
 assert(online.update("account-a",s.owned,s.equipped))
 assert(online.equip("separates",s) and online.equip("top_sapphire",s) and online.equip("bottom_sapphire",s))
 assert(online.equip("rose",s) and online.equip("separates",s))
 assert(online.look[6] == "top_sapphire" and online.look[7] == "bottom_sapphire")
 assert(online.update("account-b",State.new().owned,State.new().equipped))
 assert(online.separate_memory.top == "top_rose")
 assert(online.update("account-a",s.owned,s.equipped,s.equipped,3,{"top":"top_sapphire","bottom":"bottom_sapphire"}))
 assert(online.equip("separates",s))
 assert(online.look[6] == "top_sapphire" and online.look[7] == "bottom_sapphire")
 for suffix in ["",".bak",".tmp",".bak.tmp"]:
  var file = ProjectSettings.globalize_path(memory_path+suffix)
  if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
 var old = ConfigFile.new()
 old.set_value("game","version",5)
 old.set_value("game","coins",321)
 old.set_value("game","owned",s.owned.filter(func(id): return not str(id).begins_with("test_")))
 old.set_value("game","equipped",State.new().equipped.slice(0,13))
 old.set_value("game","looks",[State.new().equipped.slice(0,13)])
 var path = "user://wardrobe_migration_test.cfg"
 assert(old.save(path) == OK)
 var migrated = State.new()
 assert(migrated.restore(path) and migrated.coins == 321)
 assert(migrated.equipped.size() == State.STYLE_SLOTS.size())
 assert(migrated.looks.size() == 1 and migrated.valid_look(migrated.looks[0]))
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.open_wardrobe(-1)
 scene.wardrobe_change_category(6)
 scene.wardrobe_search_changed("blusa")
 assert(scene.wardrobe_results.size() > 0)
 scene.wardrobe_search_changed("inexistente")
 assert(scene.wardrobe_results.is_empty())
 assert(scene.wardrobe_normalize("Coração") == "coracao")
 scene.wardrobe_search_changed("")
 var sample = scene.wardrobe_filtered_items()[0]
 scene.wardrobe_results = []
 for i in range(150): scene.wardrobe_results.append(sample)
 for child in scene.wardrobe_grid.get_children():
  scene.wardrobe_grid.remove_child(child)
  child.queue_free()
 scene.wardrobe_loaded = 0
 scene.wardrobe_append(48)
 assert(scene.wardrobe_loaded == 48)
 scene.wardrobe_append(48)
 assert(scene.wardrobe_loaded == 96)
 scene.wardrobe_append(100)
 assert(scene.wardrobe_loaded == 150)
 scene.queue_free()
 await process_frame
 print("Wardrobe structure tests passed")
 quit()
