extends SceneTree
const State = preload("res://game_state.gd")
func _initialize():
 call_deferred("run")
func run():
 var Loadout = preload("res://online_loadout.gd")
 var loadout = Loadout.new()
 var a = State.new()
 var local_look = a.equipped.duplicate()
 var starter = a.owned.duplicate()
 var account_a = starter.duplicate()
 account_a.append("sapphire")
 assert(loadout.update("account_a",account_a,local_look))
 assert(loadout.equip("sapphire",a))
 assert(loadout.look[0] == "sapphire" and a.equipped == local_look and not a.owned.has("sapphire"))
 assert(loadout.update("account_a",account_a,local_look,local_look,3))
 assert(loadout.look[0] == "sapphire" and loadout.revision == 0 and loadout.dirty)
 assert(loadout.update("account_b",starter,local_look,loadout.look))
 assert(loadout.look == local_look and not loadout.equip("sapphire",a))
 assert(not loadout.update("",starter,local_look) and loadout.look.is_empty())
 var s = State.new()
 var initial = s.coins
 assert(s.home_apply("portrait") and s.coins == initial-25)
 assert(s.home_apply("moon") and s.home_layout.wall == "moon")
 assert(s.home_apply("portrait") and s.coins == initial-60)
 s.home_remove("wall")
 assert(not s.home_layout.has("wall"))
 assert(s.home_apply("vase"))
 assert(s.home_move("table",Vector2(0.7,0.55)))
 assert(s.home_position("table").is_equal_approx(Vector2(0.7,0.55)))
 assert(not s.home_move("wall",Vector2.ONE))
 assert(not s.home_move("table",Vector2(INF,0)))
 assert(s.home_move("table",Vector2(10,-10)))
 assert(s.home_position("table").is_equal_approx(Vector2(0.88,0.31)))
 assert(s.home_move("table",Vector2(0.7,0.55)))
 s.coins = 100
 assert(s.dye("rose",2))
 assert(s.buy("makeup_coral"))
 assert(not s.customize_makeup("none_makeup",[1,0,0],[0,0,0],0.5))
 assert(not s.customize_makeup("makeup_coral",[2,0,0],[0,0,0],0.5))
 assert(not s.customize_makeup("makeup_coral",[1,0,0],[0,0,1],0.4,{"blush":[0,2,0]}))
 assert(not s.customize_makeup("makeup_coral",[1,0,0],[0,0,1],0.4,{"eye_strength":INF}))
 assert(s.customize_makeup("makeup_coral",[1,0,0],[0,0,1],0.4,{"lip_strength":0.2,"eye_strength":0.8,"blush":[1,0.5,0.4],"blush_strength":0.6}))
 var event = State.EVENTS.petal_festival
 var now = int(event.epoch)
 s.record_event_win(0,now)
 s.record_event_win(0,now)
 assert(not s.claim_event("petal_festival",now))
 s.record_event_win(1,now)
 assert(s.claim_event("petal_festival",now) and not s.claim_event("petal_festival",now))
 assert(s.choose_story(0,1) and not s.choose_story(0,99))
 for i in range(State.MISSIONS.size()):
  var breakdown = s.score_breakdown(i,s.equipped)
  assert(breakdown.size() == 6)
  var earned = 0
  for row in breakdown:
   assert(int(row.earned) >= 0 and int(row.earned) <= int(row.possible))
   earned += int(row.earned)
  assert(earned == s.score(i))
 var duel = s.arena_score(0,["focus","spark"])
 assert(duel.won and duel.base == s.score(0) and duel.activations.size() == 2)
 assert(duel.bonus == int(duel.activations[0].points)+int(duel.activations[1].points))
 assert(duel.points == mini(100,duel.base+duel.bonus))
 assert(s.arena_score(0,["focus","focus"]).is_empty())
 var path = "user://experience_test.cfg"
 assert(s.save(path) == OK)
 var restored = State.new()
 assert(restored.restore(path))
 assert(restored.makeup_for("makeup_coral").lip == [1,0,0])
 assert(is_equal_approx(restored.makeup_for("makeup_coral").eye_strength,0.8))
 assert(restored.makeup_for("makeup_coral").blush == [1,0.5,0.4])
 assert(restored.event_progress == s.event_progress)
 assert(restored.story_choices == s.story_choices)
 assert(restored.home_owned.has("portrait") and restored.home_layout.table == "vase")
 assert(restored.home_position("table").is_equal_approx(Vector2(0.7,0.55)))
 restored.home_remove("table")
 assert(not restored.home_positions.has("table"))
 assert(is_equal_approx(restored.item_hue("rose"),0.33))
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.state.owned.append("makeup_coral")
 scene.makeup_open()
 assert(scene.screen == "makeup_editor")
 scene.makeup_draft.blush_strength = 0.7
 scene.makeup_draft.eye_strength = 0.2
 scene.makeup_stage.update_makeup(scene.makeup_draft)
 assert(is_equal_approx(float(scene.makeup_stage.makeup_material.get_shader_parameter("blush_strength")),0.7))
 assert(is_equal_approx(float(scene.makeup_stage.makeup_material.get_shader_parameter("eye_strength")),0.2))
 await process_frame
 scene.layers_open()
 await process_frame
 scene.layers_stage.set_slot_visible(0,false)
 assert(not scene.layers_stage.layer_nodes[0].visible)
 scene.zoom_open()
 await process_frame
 scene.zoom_stage.set_zoom_focus(2.5,Vector2(0.5,0.4))
 assert(is_equal_approx(scene.zoom_stage.figure.scale.x,2.5))
 assert(scene.competition_hues({"rose":2}).has("rose"))
 assert(scene.competition_entry_makeup({"makeup":null}).is_empty())
 scene.home_open()
 await process_frame
 var original_position = scene.home_draft_position
 var press = InputEventMouseButton.new()
 press.button_index = MOUSE_BUTTON_LEFT
 press.pressed = true
 press.position = Vector2(100,100)
 scene.home_drag_input(press)
 var motion = InputEventMouseMotion.new()
 motion.position = Vector2(70,110)
 scene.home_drag_input(motion)
 assert(scene.home_draft_position != original_position)
 assert(scene.state.home_positions.is_empty())
 press.pressed = false
 press.position = motion.position
 scene.home_drag_input(press)
 scene.chapters_view()
 await process_frame
 scene.open_wardrobe(-1)
 for entry in State.CATALOG:
  if entry.cat == 0 and not scene.state.owned.has(entry.id): scene.state.owned.append(entry.id)
 scene.wardrobe_page = 1
 scene.wardrobe_view()
 assert(scene.screen == "wardrobe" and scene.wardrobe_page == 1)
 var stages = scene.page.find_children("*","Control",true,false)
 var found_portrait = false
 for stage in stages:
  if stage.get_script() != null and stage.get_script().resource_path == "res://look_renderer.gd":
   found_portrait = true
   assert(stage.figure_extent.x <= stage.size.x and stage.figure_extent.y <= stage.size.y)
   assert(stage.figure_origin.x >= 0 and stage.figure_origin.y >= 0)
 assert(found_portrait)
 scene.wardrobe_page = 0
 scene.wardrobe_preview = "rose"
 scene.wardrobe_view()
 await process_frame
 scene.craft_preview("emerald_cape","workshop")
 await process_frame
 scene.dye_compare()
 await process_frame
 scene.arena_preview(0)
 await process_frame
 assert(scene.arena_phase == 0 and scene.arena_rounds == [null,null,null])
 for b in scene.find_children("*","Button",true,false):
  if b.text.begins_with(scene.localizer.text("Foco")):
   b.pressed.emit()
   break
 assert(scene.arena_skills == ["focus"])
 for b in scene.find_children("*","Button",true,false):
  if b.text == scene.localizer.text("Próxima etapa"):
   b.pressed.emit()
   break
 assert(scene.arena_phase == 1)
 await process_frame
 scene.shop_view()
 await process_frame
 scene.last_result = {"points":100,"mission":0,"text":"Vitória"}
 scene.result_view()
 scene.result_compare()
 await process_frame
 scene.last_result = {"points":duel.points,"mission":0,"arena":true,"look":s.equipped.duplicate(),"base":duel.base,"opponent":duel.opponent,"won":duel.won,"activations":duel.activations}
 scene.result_view()
 assert(scene.screen == "result")
 await process_frame
 scene.queue_free()
 await process_frame
 print("Experience tests passed")
 quit()
