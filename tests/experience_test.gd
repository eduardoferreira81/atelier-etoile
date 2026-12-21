extends SceneTree
const State = preload("res://game_state.gd")
func _initialize():
 call_deferred("run")
func run():
 var s = State.new()
 var initial = s.coins
 assert(s.home_apply("portrait") and s.coins == initial-25)
 assert(s.home_apply("moon") and s.home_layout.wall == "moon")
 assert(s.home_apply("portrait") and s.coins == initial-60)
 s.home_remove("wall")
 assert(not s.home_layout.has("wall"))
 assert(s.home_apply("vase"))
 s.coins = 100
 assert(s.dye("rose",2))
 var path = "user://experience_test.cfg"
 assert(s.save(path) == OK)
 var restored = State.new()
 assert(restored.restore(path))
 assert(restored.home_owned.has("portrait") and restored.home_layout.table == "vase")
 assert(is_equal_approx(restored.item_hue("rose"),0.33))
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.home_open()
 await process_frame
 scene.chapters_view()
 await process_frame
 scene.open_wardrobe(-1)
 scene.wardrobe_preview = "rose"
 scene.wardrobe_view()
 await process_frame
 scene.shop_view()
 await process_frame
 scene.last_result = {"points":100,"mission":0,"text":"Vitória"}
 scene.result_view()
 await process_frame
 scene.queue_free()
 await process_frame
 print("Experience tests passed")
 quit()
