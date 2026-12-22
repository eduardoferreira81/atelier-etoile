extends SceneTree
func _initialize():
 call_deferred("run")

func run():
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.gallery_view("shop")
 assert(scene.gallery_loaded == 24 and scene.gallery_results.size() > 24)
 scene.gallery_search.text = "Rose Pleated Skirt"
 scene.gallery_changed()
 assert(scene.gallery_results.size() == 1 and scene.gallery_results[0].id == "skirt_rose")
 scene.gallery_filter.select(1)
 scene.gallery_changed()
 assert(scene.gallery_results.is_empty())
 scene.gallery_view("workshop")
 assert(scene.gallery_sessions.has("shop") and scene.gallery_sessions.has("workshop"))
 scene.gallery_view("shop")
 assert(scene.gallery_search.text == "Rose Pleated Skirt" and scene.gallery_results.is_empty())
 scene.gallery_search.text = "saia rosa"
 scene.gallery_filter.select(8)
 scene.gallery_changed()
 assert(scene.gallery_results.size() == 1)
 scene.gallery_save_scroll()
 scene.queue_free()
 await process_frame
 print("Gallery browsing tests passed")
 quit()
