extends SceneTree

func _initialize():
 call_deferred("run")

func run():
 var state = preload("res://game_state.gd").new()
 var offers = preload("res://campaign_offers.gd").new()
 var rich = {"coins":9999,"fabric":99,"flowers":99,"gems":999,"seals":99,"ribbons":99,"petals":99,"owned":[],"blueprints":[],"events":{}}
 var poor = {"owned":[],"blueprints":[],"events":{}}
 var seen = {}
 for entry in state.CATALOG:
  var items = offers.offers(entry,rich)
  if entry.source == "starter": continue
  if not items.is_empty():
   seen[entry.source] = true
   assert(items[0].ready)
   assert(not offers.offers(entry,{"owned":[entry.id]}).size())
   var unavailable = offers.offers(entry,poor)
   if not unavailable.is_empty(): assert(not unavailable[0].ready)
 assert(seen.has("shop") and seen.has("craft") and seen.has("premium") and seen.has("blueprint"))
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.online_campaign_data = rich
 scene.gallery_view("online_offers")
 assert(scene.screen == "online_offers" and scene.gallery_loaded > 0)
 scene.gallery_search.text = "rose"
 scene.gallery_changed()
 assert(scene.gallery_results.size() > 0)
 scene.gallery_save_scroll()
 scene.online_loadout.update("test",state.owned,state.equipped)
 var item = state.CATALOG.filter(func(e): return e.source == "shop")[0]
 scene.online_offer_detail(item.id)
 assert(scene.screen == "online_offer")
 scene.online_offer_confirm(item.id,offers.offers(item,rich)[0])
 var found = false
 for child in scene.get_children():
  if child is ConfirmationDialog:
   found = true
   child.hide()
   child.canceled.emit()
 assert(found and not rich.owned.has(item.id))
 scene.queue_free()
 await process_frame
 print("Campaign offers and confirmation passed")
 quit()
