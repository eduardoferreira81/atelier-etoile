extends SceneTree
# Export actual Godot Control geometry for CPU-only visual review.
# Run with --script and an isolated XDG_DATA_HOME. No game saves are written.
var commands: Array = []

func _initialize():
 root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
 root.size = Vector2i(720,1280)
 call_deferred("capture")

func rect_data(r: Rect2) -> Array:
 return [r.position.x,r.position.y,r.size.x,r.size.y]

func collect(node: Node, clip: Rect2):
 if node is Control:
  if not node.is_visible_in_tree(): return
  var r: Rect2 = node.get_global_transform_with_canvas() * Rect2(Vector2.ZERO,node.size)
  var visible = r.intersection(clip)
  if visible.has_area():
   var cmd = {"rect":rect_data(r),"clip":rect_data(clip)}
   if node is TextureRect and node.texture != null:
    cmd["type"] = "texture"
    if node.texture is AtlasTexture:
     cmd["path"] = node.texture.atlas.resource_path
     var region = node.texture.region
     cmd["region"] = rect_data(region)
    else: cmd["path"] = node.texture.resource_path
    cmd["stretch"] = node.stretch_mode
    if node.material is ShaderMaterial:
     var hue = node.material.get_shader_parameter("hue_shift")
     if hue != null:
      cmd["hue"] = hue
      cmd["mask"] = true
      var low = node.material.get_shader_parameter("slice_min")
      var high = node.material.get_shader_parameter("slice_max")
      cmd["slice"] = [0.0 if low == null else low,1.0 if high == null else high]
     var lip = node.material.get_shader_parameter("lip_color")
     if lip != null:
      cmd["makeup"] = {"lip":lip.to_html(false),"eye":node.material.get_shader_parameter("eye_color").to_html(false),"strength":node.material.get_shader_parameter("strength")}
   elif node is ScrollContainer or node is Panel:
    var panel = node.get_theme_stylebox("panel")
    if panel is StyleBoxFlat:
     cmd["type"] = "panel"
     cmd["bg"] = panel.bg_color.to_html()
     cmd["border"] = panel.border_color.to_html()
     cmd["radius"] = panel.corner_radius_top_left
     cmd["border_width"] = panel.border_width_top
   elif node is LineEdit:
    cmd["type"] = "input"
    cmd["text"] = node.text if node.text != "" else node.placeholder_text
    cmd["font_size"] = node.get_theme_font_size("font_size")
    cmd["color"] = node.get_theme_color("font_color" if node.text != "" else "font_placeholder_color").to_html()
    var box = node.get_theme_stylebox("normal")
    if box is StyleBoxFlat:
     cmd["bg"] = box.bg_color.to_html()
     cmd["border"] = box.border_color.to_html()
     cmd["radius"] = box.corner_radius_top_left
     cmd["border_width"] = box.border_width_top
    elif box is StyleBoxEmpty:
     cmd["bg"] = "00000000"
     cmd["border"] = "00000000"
     cmd["border_width"] = 0
    else: cmd["bg"] = "423052ff"
   elif node is Button:
    cmd["type"] = "button"
    cmd["text"] = node.text
    cmd["font_size"] = node.get_theme_font_size("font_size")
    cmd["color"] = node.get_theme_color("font_color").to_html()
    var box = node.get_theme_stylebox("disabled" if node.disabled else "normal")
    if box is StyleBoxFlat:
     cmd["bg"] = box.bg_color.to_html()
     cmd["border"] = box.border_color.to_html()
     cmd["radius"] = box.corner_radius_top_left
     cmd["border_width"] = box.border_width_top
    elif box is StyleBoxEmpty:
     cmd["bg"] = "00000000"
     cmd["border"] = "00000000"
     cmd["border_width"] = 0
    else: cmd["bg"] = "423052ff"
   elif node is Label:
    cmd["type"] = "label"
    cmd["text"] = node.text
    cmd["font_size"] = node.get_theme_font_size("font_size")
    cmd["color"] = node.get_theme_color("font_color").to_html()
    cmd["align"] = node.horizontal_alignment
    cmd["valign"] = node.vertical_alignment
    cmd["wrap"] = node.autowrap_mode != TextServer.AUTOWRAP_OFF
   elif node is ColorRect:
    cmd["type"] = "color"
    cmd["color"] = node.color.to_html()
   elif node.get_script() != null and node.get_script().resource_path == "res://slot_icon.gd":
    cmd["type"] = "slot"
    cmd["slot"] = node.slot
   elif node is ProgressBar:
    cmd["type"] = "progress"
    for key in ["background","fill"]:
     var box = node.get_theme_stylebox(key)
     if box is StyleBoxFlat:
      cmd[key] = box.bg_color.to_html()
      if key == "background": cmd["radius"] = box.corner_radius_top_left
    cmd["value"] = (node.value-node.min_value)/maxf(1,node.max_value-node.min_value)
   if cmd.has("type"): commands.append(cmd)
  if node.clip_contents or node is ScrollContainer: clip = clip.intersection(r)
 for child in node.get_children():
  if child is Window: continue
  collect(child,clip)

func capture():
 var args = OS.get_cmdline_user_args()
 if args.is_empty():
  push_error("Pass output directory after --")
  quit(1)
  return
 var out = args[0]
 DirAccess.make_dir_recursive_absolute(out)
 var scene = load("res://Main.tscn").instantiate()
 var initial_owned = scene.state.owned.duplicate()
 var initial_look = scene.state.equipped.duplicate()
 root.add_child(scene)
 await process_frame
 for name in ["world","wardrobe","wardrobe_touch_categories","wardrobe_touch_items","wardrobe_catalog","wardrobe_separates","wardrobe_variety","wardrobe_skort","wardrobe_puff","wardrobe_waistcoat","wardrobe_bolero","shop","workshop","arena","arena_result"]:
  match name:
   "world": scene.map_view()
   "wardrobe":
    scene.open_wardrobe(-1)
    scene.wardrobe_preview = "rose"
    scene.wardrobe_view()
   "wardrobe_touch_categories":
    scene.wardrobe_touch_layout = true
    scene.open_wardrobe(-1)
   "wardrobe_touch_items":
    if not scene.state.owned.has("knit_ivory"): scene.state.owned.append("knit_ivory")
    scene.wardrobe_touch_select(6)
    scene.wardrobe_preview = "knit_ivory"
    scene.wardrobe_view()
   "wardrobe_catalog":
    scene.wardrobe_touch_layout = false
    for entry in scene.State.CATALOG:
     if entry.cat == 0 and not scene.state.owned.has(entry.id): scene.state.owned.append(entry.id)
    scene.wardrobe_page = 0
    scene.wardrobe_preview = "sapphire"
    scene.wardrobe_view()
   "wardrobe_separates":
    scene.state.equip("top_rose")
    scene.state.equip("bottom_rose")
    scene.open_wardrobe(-1)
    scene.wardrobe_change_category(6)
   "wardrobe_variety":
    for id in ["knit_ivory","blouse_teal","trousers_herbarium","skirt_rose"]:
     if not scene.state.owned.has(id): scene.state.owned.append(id)
    scene.open_wardrobe(-1)
    scene.wardrobe_change_category(6)
    scene.wardrobe_preview = "knit_ivory"
    scene.wardrobe_view()
   "wardrobe_skort":
    for id in ["skort_midnight","knit_ivory"]:
     if not scene.state.owned.has(id): scene.state.owned.append(id)
    scene.state.equip("knit_ivory")
    scene.open_wardrobe(-1)
    scene.wardrobe_touch_layout = true
    scene.wardrobe_touch_select(7)
    scene.wardrobe_preview = "skort_midnight"
    scene.wardrobe_view()
   "wardrobe_puff":
    for id in ["skort_midnight","blouse_rose_puff"]:
     if not scene.state.owned.has(id): scene.state.owned.append(id)
    scene.state.equip("skort_midnight")
    scene.state.equip("blouse_rose_puff")
    scene.open_wardrobe(-1)
    scene.wardrobe_touch_layout = true
    scene.wardrobe_touch_select(6)
    scene.wardrobe_preview = "blouse_rose_puff"
    scene.wardrobe_view()
   "wardrobe_waistcoat":
    for id in ["waistcoat_teal","trousers_herbarium","chestnut_bob","boots_ivory"]:
     if not scene.state.owned.has(id): scene.state.owned.append(id)
     scene.state.equip(id)
    scene.open_wardrobe(-1)
    scene.wardrobe_change_category(6)
    scene.wardrobe_preview = "waistcoat_teal"
    scene.wardrobe_view()
   "wardrobe_bolero":
    for id in ["waistcoat_teal","trousers_herbarium","outer_ruby","chestnut_bob","boots_ivory"]:
     if not scene.state.owned.has(id): scene.state.owned.append(id)
     scene.state.equip(id)
    scene.open_wardrobe(-1)
    scene.wardrobe_change_category(8)
    scene.wardrobe_preview = "outer_ruby"
    scene.wardrobe_view()
   "shop": scene.shop_view()
   "workshop": scene.workshop_view()
   "arena": scene.arena_preview(0)
   "arena_result":
    var duel = scene.state.arena_score(0,["focus","spark"])
    scene.last_result = {"points":duel.points,"mission":0,"arena":true,"look":scene.state.equipped.duplicate(),"base":duel.base,"opponent":duel.opponent,"won":duel.won,"activations":duel.activations}
    scene.result_view()
  await process_frame
  await process_frame
  commands = []
  collect(scene.page,Rect2(0,0,720,1280))
  if scene.screen == "wardrobe" and is_instance_valid(scene.wardrobe_categories_scroll):
   collect(scene.wardrobe_categories_scroll,Rect2(0,0,720,1280))
  var f = FileAccess.open(out.path_join(name+".json"),FileAccess.WRITE)
  f.store_string(JSON.stringify(commands))
  f.close()
  print(name,": ",commands.size()," controls")
  if name in ["wardrobe_catalog","wardrobe_touch_items"]: scene.state.owned = initial_owned
  if name == "wardrobe_separates": scene.state.equipped = initial_look
  if name in ["wardrobe_skort","wardrobe_puff"]:
   scene.wardrobe_touch_layout = false
  if name in ["wardrobe_variety","wardrobe_skort","wardrobe_puff","wardrobe_waistcoat","wardrobe_bolero"]:
   scene.state.owned = initial_owned
   scene.state.equipped = initial_look
 quit()
