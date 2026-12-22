extends SceneTree
const State = preload("res://game_state.gd")

func _initialize():
 call_deferred("run_checks")

func run_checks():
 var s = State.new()
 var counts = []
 counts.resize(State.STYLE_SLOTS.size())
 counts.fill(0)
 for entry in State.CATALOG:
  if entry.file != "":
   assert(ResourceLoader.exists("res://art/layers/"+entry.file))
  counts[entry.cat] += 1
 assert(counts[0] >= 20 and counts[1] >= 11 and counts[3] >= 13 and counts[5] >= 11)
 assert(State.SETS.size() == 10 and State.MISSIONS.size() == 16 and State.REQUIRED.size() == 16)
 assert(not s.buy("emerald") and not s.craft("crown") and not s.equip("sapphire"))
 assert(not s.available_mission(1))
 assert(s.play(0).ok and s.cleared.has(0) and s.coins == 135)
 assert(s.buy("sapphire") and not s.buy("sapphire"))
 assert(not s.play(1).ok)
 assert(s.equip("sapphire") and s.play(1).ok and s.owned.has("garden"))
 for i in range(5):
  assert(s.gather("flowers"))
 for i in range(5):
  assert(s.gather("fabric"))
 s.update_energy(s.energy_time+1800)
 assert(s.craft("emerald") and s.craft("crown"))
 assert(s.equip("emerald") and s.equip("garden"))
 assert(s.play(2).ok and s.cleared.has(2))
 assert(s.equip("crown") and s.play(3).ok and s.cleared.has(3))
 assert(s.buy("street") and s.equip("street") and s.play(4).ok and s.cleared.has(4))
 # Exercise each catalog entry and every remaining mission with ample test funds.
 s.coins = 10000
 s.fabric = 100
 s.flowers = 100
 for entry in State.CATALOG:
  if not s.owned.has(entry.id):
   if entry.source == "shop":
    assert(s.buy(entry.id))
   elif entry.source == "craft":
    assert(s.craft(entry.id))
 for i in range(5,16):
  s.update_energy(s.energy_time+1800)
  for id in State.MISSIONS[i].target:
   assert(s.equip(id))
  assert(s.score(i) == 100)
  assert(s.play(i).ok and s.cleared.has(i))
 for outfit in State.SETS:
  assert(outfit.items.size() == 6)
  for id in outfit.items:
   assert(not s.item(id).is_empty())
 assert(s.toggle_favorite("rose") and s.favorites.has("rose"))
 assert(not s.toggle_favorite("missing"))
 assert(s.save_look() and s.load_look(0))
 assert(not s.load_look(99))
 var balance = s.coins
 assert(s.dye("lilac",2) and s.coins == balance-15)
 assert(not s.dye("lilac",2) and not s.dye("none",1))
 assert(s.activate_dye("lilac",-1) and s.activate_dye("lilac",2))
 assert(is_equal_approx(s.item_hue("lilac"),0.33))
 var e = State.new()
 assert(e.arena(0,86400).ok and e.seals == 3 and e.ribbons == 2)
 for n in range(4): assert(e.arena(0,86400).ok)
 assert(not e.arena(0,86400).ok and e.arena(0,172800).ok)
 e.seals = 0
 assert(not e.unlock_blueprint("recipe_moon"))
 e.seals = 12
 assert(e.unlock_blueprint("recipe_moon"))
 e.coins = 100; e.fabric = 3; e.flowers = 2
 assert(e.craft("recipe_moon"))
 e.gems = 100
 assert(e.special_buy("aurora_gem","gems") and e.gems == 0)
 assert(not e.special_buy("aurora_gem","gems"))
 var path = "user://region_test.cfg"
 assert(s.save(path) == OK)
 var restored = State.new()
 assert(restored.restore(path) and restored.cleared.size() == 16)
 assert(restored.favorites.has("rose") and restored.looks.size() == 1 and restored.dyes.get("lilac",[]).has(2))
 assert(restored.delete_look(0))
 assert(restored.claim_daily(86400*100) and not restored.claim_daily(86400*100))
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 for view in ["economy_view","arena_view","special_view","online_view","connect_online","shop_view","workshop_view","inventory_view","daily_view","sets_view","looks_view","dye_view","map_view"]:
  scene.call(view)
  await process_frame
 for place in ["palace","garden","market"]:
  scene.location_view(place)
  await process_frame
 scene.region_view("rosalia")
 await process_frame
 scene.region_view("jade")
 await process_frame
 scene.region_collection("jade")
 await process_frame
 scene.mission_info(0)
 scene.open_wardrobe(0)
 for i in range(6):
  scene.category = i
  scene.wardrobe_view()
  await process_frame
 scene.queue_free()
 print("Passed: catalog, 10 sets, 16 missions, economy, save and views")
 quit()
