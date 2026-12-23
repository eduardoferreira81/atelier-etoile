extends Control
# The same compositor is used by the wardrobe, previews, results and collections.
const SpriteShader = preload("res://style_sprite.gdshader")
const MakeupShader = preload("res://makeup.gdshader")
const ROOT = "res://art/layers/"
var hue_override: Dictionary = {}
var makeup_override: Dictionary = {}
var use_catalog_makeup = false
var makeup_material: ShaderMaterial
var figure: Control
var figure_zoom = 1.0
var figure_focus = Vector2(0.5,0.5)
var figure_origin = Vector2.ZERO
var figure_extent = Vector2.ZERO
var layer_nodes: Dictionary = {}
var hand_overlays: Array = []

func set_slot_visible(slot: int, enabled: bool):
 if layer_nodes.has(slot) and is_instance_valid(layer_nodes[slot]):
  layer_nodes[slot].visible = enabled

func set_zoom_focus(zoom: float, focus: Vector2):
 figure_zoom = clampf(zoom,1.0,3.5)
 figure_focus = focus.clamp(Vector2.ZERO,Vector2.ONE)
 if not is_instance_valid(figure): return
 figure.scale = Vector2.ONE * figure_zoom
 figure.position = Vector2.ZERO if figure_zoom == 1.0 else size*0.5 - (figure_origin + figure_extent*figure_focus)*figure_zoom

func update_makeup(makeup: Dictionary):
 if makeup_material == null or makeup.is_empty(): return
 var lip = makeup.lip
 var eye = makeup.eye
 makeup_material.set_shader_parameter("lip_color",Color(lip[0],lip[1],lip[2]))
 makeup_material.set_shader_parameter("eye_color",Color(eye[0],eye[1],eye[2]))
 var blush = makeup.get("blush",[0.78,0.29,0.38])
 makeup_material.set_shader_parameter("blush_color",Color(blush[0],blush[1],blush[2]))
 makeup_material.set_shader_parameter("lip_strength",float(makeup.get("lip_strength",makeup.strength)))
 makeup_material.set_shader_parameter("eye_strength",float(makeup.get("eye_strength",makeup.strength)))
 makeup_material.set_shader_parameter("blush_strength",float(makeup.get("blush_strength",0)))

func tex(path: String, pos: Vector2, extent: Vector2, parent: Control, cover := false) -> TextureRect:
 var t = TextureRect.new()
 t.texture = load(path)
 t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if cover else TextureRect.STRETCH_SCALE
 t.mouse_filter = Control.MOUSE_FILTER_IGNORE
 parent.add_child(t)
 t.position = pos
 t.size = extent
 return t

func sprite(entry: Dictionary, pos: Vector2, extent: Vector2, state):
 if entry.is_empty() or entry.file == "": return
 var t = tex(ROOT+entry.file,pos,extent,figure)
 if entry.cat in [3,5,10,12] or entry.get("fit","") == "contain":
  t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 var mat = ShaderMaterial.new()
 mat.shader = SpriteShader
 mat.set_shader_parameter("hue_shift",float(hue_override.get(entry.id,float(entry.get("hue",0)) if use_catalog_makeup else state.item_hue(entry.id))))
 var cut = entry.get("slice",[0.0,1.0])
 mat.set_shader_parameter("slice_min",float(cut[0]))
 mat.set_shader_parameter("slice_max",float(cut[1]))
 t.material = mat
 return t

func foreground_hands(origin: Vector2, extent: Vector2):
 var unit = extent / Vector2(1024,1536)
 for spec in [
  ["figure/hand_screen_left.png",Rect2(175,540,115,125)],
  ["figure/hand_screen_right.png",Rect2(788,540,122,125)]
 ]:
  var frame: Rect2 = spec[1]
  hand_overlays.append(tex(ROOT+str(spec[0]),origin+unit*frame.position,unit*frame.size,figure))

func setup(state, look: Array):
 clip_contents = true
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 accessibility_name = "Visual"
 var names = PackedStringArray()
 for id in look:
  var entry = state.item(str(id))
  if not entry.is_empty(): names.append(str(entry.name))
 accessibility_description = ", ".join(names)
 if look.size() < 13 or size.x <= 0 or size.y <= 0: return
 var background = state.item(look[4])
 if not background.is_empty() and background.file != "":
  tex(ROOT+background.file,Vector2.ZERO,size,self,true)
 var h = minf(size.y * 0.985,size.x * 1.47)
 var extent = Vector2(h*2.0/3.0,h)
 var origin = Vector2((size.x-extent.x)/2.0,(size.y-h)/2.0)
 figure_origin = origin
 figure_extent = extent
 figure = Control.new()
 figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(figure)
 figure.size = size
 var body = tex(ROOT+"base.png",origin,extent,figure)
 var makeup = makeup_override if not makeup_override.is_empty() else (state.item(look[9]).get("makeup",{}) if use_catalog_makeup else state.makeup_for(look[9]))
 if not makeup.is_empty():
  var mat = ShaderMaterial.new()
  mat.shader = MakeupShader
  makeup_material = mat
  var lip = makeup.lip
  var eye = makeup.eye
  mat.set_shader_parameter("lip_color",Color(lip[0],lip[1],lip[2]))
  mat.set_shader_parameter("eye_color",Color(eye[0],eye[1],eye[2]))
  body.material = mat
  update_makeup(makeup)
 var anchors = {
  3:[0.426,0.006,0.16,0.069],
  10:[0.426,0.006,0.16,0.069],
  12:[0.79,0.315,0.20,0.17],
  5:[0.79,0.315,0.20,0.17]
 }
 var slots = []
 for slot in range(look.size()):
  if slot not in [4,9]: slots.append(slot)
 slots.sort_custom(func(a,b): return state.STYLE_SLOTS[a].layer < state.STYLE_SLOTS[b].layer)
 var hands_added = false
 for slot in slots:
  if not hands_added and state.STYLE_SLOTS[slot].layer >= 60:
   foreground_hands(origin,extent)
   hands_added = true
  var entry = state.item(look[slot])
  if entry.has("frame"):
   var frame = entry.frame
   var unit = extent / Vector2(1024,1536)
   layer_nodes[slot] = sprite(entry,origin+unit*Vector2(frame[0],frame[1]),unit*Vector2(frame[2],frame[3]),state)
  elif anchors.has(slot) or (slot >= 13 and not entry.is_empty()):
   var fallback = anchors.get(slot,state.STYLE_SLOTS[slot].get("anchor",[0,0,1,1]))
   var a = entry.get("anchor",fallback)
   layer_nodes[slot] = sprite(entry,origin+extent*Vector2(a[0],a[1]),extent*Vector2(a[2],a[3]),state)
  else:
   layer_nodes[slot] = sprite(entry,origin,extent,state)
  if slot == 20 and is_instance_valid(layer_nodes.get(slot)):
   figure.move_child(layer_nodes[slot],0)
 if not hands_added: foreground_hands(origin,extent)
 set_zoom_focus(figure_zoom,figure_focus)
