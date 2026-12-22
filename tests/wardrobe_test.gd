extends SceneTree
const State = preload("res://game_state.gd")
func _initialize():
 call_deferred("run")

func run():
 var s = State.new()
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
