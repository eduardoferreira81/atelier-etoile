extends Control
# The same compositor is used by the wardrobe, previews, results and collections.
const SpriteShader = preload("res://style_sprite.gdshader")
const MakeupShader = preload("res://makeup.gdshader")
const ROOT = "res://art/layers/"
var hue_override: Dictionary = {}
var makeup_override: Dictionary = {}
var use_catalog_makeup = false
var makeup_material: ShaderMaterial

func update_makeup(makeup: Dictionary):
 if makeup_material == null or makeup.is_empty(): return
 var lip = makeup.lip
 var eye = makeup.eye
 makeup_material.set_shader_parameter("lip_color",Color(lip[0],lip[1],lip[2]))
 makeup_material.set_shader_parameter("eye_color",Color(eye[0],eye[1],eye[2]))
 makeup_material.set_shader_parameter("strength",float(makeup.strength))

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
 var t = tex(ROOT+entry.file,pos,extent,self)
 if entry.cat in [3,5,10,12]: t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 var mat = ShaderMaterial.new()
 mat.shader = SpriteShader
 mat.set_shader_parameter("hue_shift",float(hue_override.get(entry.id,state.item_hue(entry.id))))
 var cut = entry.get("slice",[0.0,1.0])
 mat.set_shader_parameter("slice_min",float(cut[0]))
 mat.set_shader_parameter("slice_max",float(cut[1]))
 t.material = mat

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
 var h = size.y * 0.985
 var extent = Vector2(h*2.0/3.0,h)
 var origin = Vector2((size.x-extent.x)/2.0,(size.y-h)/2.0)
 var body = tex(ROOT+"base.png",origin,extent,self)
 var makeup = state.item(look[9]).get("makeup",{}) if use_catalog_makeup else (makeup_override if not makeup_override.is_empty() else state.makeup_for(look[9]))
 if not makeup.is_empty():
  var mat = ShaderMaterial.new()
  mat.shader = MakeupShader
  makeup_material = mat
  var lip = makeup.lip
  var eye = makeup.eye
  mat.set_shader_parameter("lip_color",Color(lip[0],lip[1],lip[2]))
  mat.set_shader_parameter("eye_color",Color(eye[0],eye[1],eye[2]))
  mat.set_shader_parameter("strength",float(makeup.strength))
  body.material = mat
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
 for slot in slots:
  var entry = state.item(look[slot])
  if anchors.has(slot):
   var a = entry.get("anchor",anchors[slot])
   sprite(entry,origin+extent*Vector2(a[0],a[1]),extent*Vector2(a[2],a[3]),state)
  else:
   sprite(entry,origin,extent,state)
