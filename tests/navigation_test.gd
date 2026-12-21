extends SceneTree

func _initialize():
 call_deferred("run")

func run():
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.map_view()
 scene.navigate_back()
 assert(scene.screen == "world")
 scene.lumen_view()
 scene.navigate_back()
 assert(scene.screen == "world")
 scene.mission_info(0)
 scene.open_wardrobe(0)
 scene.navigate_back()
 assert(scene.screen == "mission")
 scene.story_view(0)
 scene.navigate_back()
 assert(scene.screen == "mission")
 scene.competition_preview({"id":1,"look":scene.state.equipped,"mine":false})
 scene.competition_report_view()
 scene.navigate_back()
 assert(scene.screen == "competition_preview")
 scene.online_campaign()
 # An unconnected account remains on the campaign connection screen.
 scene.navigate_back()
 assert(scene.screen == "economy")
 scene.queue_free()
 await process_frame
 print("Navigation tests passed")
 quit()
