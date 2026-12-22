extends SceneTree
func _initialize():
 call_deferred("run")

func current_prompt(scene) -> ConfirmationDialog:
 for child in scene.get_children():
  if child is ConfirmationDialog and not child.is_queued_for_deletion(): return child
 return null

func run():
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.state.coins = 500
 scene.item_detail("skirt_rose","shop")
 scene.detail_request("skirt_rose","shop")
 var prompt = current_prompt(scene)
 assert(prompt != null)
 assert(scene.state.coins == 500 and not scene.state.owned.has("skirt_rose"))
 prompt.hide()
 prompt.canceled.emit()
 assert(scene.state.coins == 500 and not scene.state.owned.has("skirt_rose"))
 scene.detail_request("skirt_rose","shop")
 prompt = current_prompt(scene)
 assert(prompt != null)
 prompt.hide()
 prompt.confirmed.emit()
 assert(scene.state.coins == 435 and scene.state.owned.has("skirt_rose"))
 scene.queue_free()
 await process_frame
 print("Purchase preview tests passed")
 quit()
