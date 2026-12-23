extends Control

const State = preload("res://game_state.gd")
const LookRenderer = preload("res://look_renderer.gd")
const SlotIcon = preload("res://slot_icon.gd")
const CloudTransfer = preload("res://cloud_transfer.gd")
const OnlineLoadout = preload("res://online_loadout.gd")
const WardrobeIndex = preload("res://wardrobe_index.gd")
var wardrobe_index
var gallery_sessions: Dictionary = {}
var gallery_terms: Dictionary = {}
var gallery_mode = ""
var gallery_grid: GridContainer
var gallery_scroll: ScrollContainer
var gallery_search: LineEdit
var gallery_filter: OptionButton
var gallery_results: Array = []
var gallery_loaded = 0
var gallery_busy = false
const GALLERY_BATCH = 24
var online_loadout = OnlineLoadout.new()
var outfit_history = preload("res://outfit_history.gd").new()
const CHROME_BACKGROUND = preload("res://art/ui/chrome/background.png")
const STAGE_FRAME = preload("res://art/ui/chrome/stage-frame.png")
const SpriteShader = preload("res://style_sprite.gdshader")
const ROOT = "res://art/layers/"
var state = State.new()
var localizer = preload("res://localization/localizer.gd").new()
var play_store = preload("res://play_store.gd").new()
var page: Control
var dialog: AcceptDialog
var screen = "map"
var category = 0
var wardrobe_page = 0
var wardrobe_preview = ""
var wardrobe_query = ""
var wardrobe_sort = 0
var wardrobe_offsets: Dictionary = {}
var wardrobe_rendered_category = -1
var wardrobe_items_scroll: ScrollContainer
var wardrobe_tabs: Array = []
var wardrobe_tab_selected = -1
var wardrobe_icon_cache: Dictionary = {}
const THUMB_BOUNDS = preload("res://art/thumbnail_bounds.json")
var wardrobe_thumbnails: Dictionary = {}
const WARDROBE_ATLAS = preload("res://art/ui/wardrobe/categories.png")
const WARDROBE_TILE = preload("res://art/ui/wardrobe/tile.png")
const WARDROBE_TILE_SELECTED = preload("res://art/ui/wardrobe/tile-selected.png")
const WARDROBE_GROUPS = [
 ["Roupas",[0,6,7,8,11,2]],
 ["Cabelo e rosto",[1,13,9,16,14,10]],
 ["Acessórios",[15,3,17,12,18,19,5,20,4]]
]
var wardrobe_touch_layout = OS.has_feature("mobile")
var wardrobe_touch_items = false
var wardrobe_categories_scroll: ScrollContainer
var wardrobe_group_headings: Array = []
var wardrobe_grid: GridContainer
var wardrobe_category_offset = 0
var wardrobe_results: Array = []
var wardrobe_loaded = 0
var wardrobe_limits: Dictionary = {}
const WARDROBE_BATCH = 48
var home_slot = "wall"
var home_preview = ""
var home_show_preview = true
var home_draft_slot = ""
var home_draft_position = Vector2.ZERO
var home_drag_sprite: TextureRect
var home_dragging = false
var home_last_pointer = Vector2.ZERO
const HomeLayout = preload("res://home_layout.gd")
var association_data: Dictionary = {}
var online_dye_data: Dictionary = {}
var online_campaign_data: Dictionary = {}
var online_mission_id = ""
var online_dye_id = ""
var online_dye_color = -1
var online_dye_busy = false
var online_attempt_busy = false
var online_offer_busy = false
var campaign_offers = preload("res://campaign_offers.gd").new()
var online_gather_busy = false
var online_gather_requests: Dictionary = {}
var gather_pending = preload("res://gather_pending.gd").new()
var zoom_level = 1.8
var zoom_focus = Vector2(0.54,0.13)
var zoom_stage
var zoom_touches: Dictionary = {}
var hidden_layers: Dictionary = {}
var layers_stage
var makeup_id = ""
var makeup_draft: Dictionary = {}
var makeup_stage
var arena_skills: Array = []
var arena_rounds: Array = [null,null,null]
var arena_phase = 0
var arena_selected = -1
var arena_online = false
var wardrobe_return = ""
var detail_origin = "shop"
var detail_id = ""
var last_result: Dictionary = {}
var favorites_only = false
var dye_selected = "lilac"
var dye_color = -1
var active_mission = -1
var competition_data: Dictionary = {}
var competition_claim_busy = false
var competition_result_round: Variant = null
var competition_result_cursor: Dictionary = {}
var competition_results_generation = 0
var competition_entry: Dictionary = {}
var story_page = 0
var cloud_record: Dictionary = {}
var cloud_busy = false
var account_busy = false
const AccountVault = preload("res://account_vault.gd")
var account_vault = AccountVault.new()
var vault_thread: Thread
var nav_mission = 0
var nav_region = "lumen"
var nav_location = "palace"
var matte: ShaderMaterial
# Shared style resources are immutable after construction.
var style_cache: Dictionary = {}

func _ready():
 localizer.load_settings()
 wardrobe_index = WardrobeIndex.new(State.CATALOG,State.CATEGORIES,localizer)
 get_tree().quit_on_go_back = false
 state.restore()
 add_child(play_store)
 play_store.changed.connect(sync_online)
 play_store.notice.connect(func(t): notify(t))
 matte = ShaderMaterial.new()
 matte.shader = preload("res://matte.gdshader")
 dialog = AcceptDialog.new()
 add_child(dialog)
 dialog.title = "Atelier Étoile"
 map_view()
 if state.load_status == "recovered":
  notify("O progresso foi recuperado da cópia de segurança.","Progresso recuperado")
 elif state.load_status in ["corrupt","future"]:
  notify("O save foi preservado. Atualize o jogo ou restaure uma cópia antes de salvar.","Progresso indisponível")

func _exit_tree():
 if vault_thread != null and vault_thread.is_started(): vault_thread.wait_to_finish()

func _notification(what: int):
 if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
  navigate_back()
 if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready() and is_instance_valid(dialog):
  persist()

func _unhandled_input(event: InputEvent):
 if event.is_action_pressed("ui_cancel"):
  get_viewport().set_input_as_handled()
  navigate_back()

func navigate_back():
 if is_instance_valid(dialog) and dialog.visible:
  dialog.hide()
  return
 if get_viewport().gui_get_focus_owner() is LineEdit:
  get_viewport().gui_release_focus()
  return
 match screen:
  "world":
   var confirm = ConfirmationDialog.new()
   confirm.dialog_text = localizer.text("Sair do jogo?")
   add_child(confirm)
   confirm.confirmed.connect(func():
    persist()
    get_tree().quit())
   confirm.canceled.connect(confirm.queue_free)
   confirm.popup_centered()
  "map": map_view()
  "region": map_view()
  "location": lumen_view()
  "mission": location_view(State.MISSIONS[nav_mission].place)
  "story": mission_info(nav_mission)
  "story_choice":
   story_page = maxi(0,State.MISSIONS[nav_mission].dialogue.size()-1)
   story_view(nav_mission)
  "wardrobe":
   if wardrobe_touch_layout and wardrobe_touch_items: wardrobe_touch_categories()
   else: wardrobe_back()
  "detail": gallery_view(detail_origin)
  "makeup_editor", "compare": wardrobe_view()
  "zoom": wardrobe_view()
  "layers": wardrobe_view()
  "result_compare": result_view()
  "craft_preview": item_detail(detail_id,detail_origin)
  "dye_select", "dye_compare": dye_view()
  "online_dye": online_campaign()
  "online_dye_select", "online_dye_compare": online_dye_render()
  "home", "chapters", "events": economy_view()
  "association": economy_view()
  "saved_detail": looks_view()
  "set_detail": sets_view()
  "arena_preview":
   if arena_online: online_arena()
   else: arena_view()
  "online_mission", "online_arena": online_campaign()
  "competition_preview", "competition_results", "competition_leaderboard": competition_view()
  "competition_report": competition_preview(competition_entry)
  "competition_result_preview": competition_results()
  "account_setup": connect_online()
  "account_code": online_view()
  "connect": economy_view()
  "vault_unlock": connect_online()
  "vault_settings": online_view()
  "cloud", "online", "online_campaign", "competition", "arena", "daily": economy_view()
  "online_gather": online_campaign()
  "online_pending": online_campaign()
  "online_item": online_view()
  "online_offer": gallery_view("online_offers")
  "online_offers": online_campaign()
  "online_look_conflict": wardrobe_view()
  "cloud_compare": cloud_view()
  "result":
   if last_result.get("online_campaign",false): online_campaign()
   elif last_result.get("online_arena",false): online_arena()
   elif last_result.get("arena",false): arena_view()
   else: location_view(State.MISSIONS[int(last_result.mission)].place)
  _: map_view()

func style(bg: Color, edge: Color, radius: int = 16) -> StyleBoxFlat:
 var key = [bg,edge,radius]
 if style_cache.has(key): return style_cache[key]
 var s = StyleBoxFlat.new()
 s.bg_color = bg
 s.border_color = edge
 s.set_border_width_all(2)
 s.set_corner_radius_all(radius)
 style_cache[key] = s
 return s

func put(n: Control, pos: Vector2, extent: Vector2, parent: Node = null):
 (page if parent == null else parent).add_child(n)
 n.position = pos
 n.size = extent

func surface(pos: Vector2, extent: Vector2, bg: Color, edge: Color, radius: int = 12):
 var panel = Panel.new()
 panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
 panel.add_theme_stylebox_override("panel",style(bg,edge,radius))
 put(panel,pos,extent)
 return panel

func label_at(t: String, pos: Vector2, extent: Vector2, fs: int, color: Color = Color("#ffe3ed"), parent: Node = null) -> Label:
 var l = Label.new()
 l.text = localizer.text(t)
 l.add_theme_font_size_override("font_size",fs)
 l.add_theme_color_override("font_color",color)
 l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 put(l,pos,extent,parent)
 return l

func button(t: String, pos: Vector2, extent: Vector2, callback: Callable, parent: Node = null) -> Button:
 var b = Button.new()
 b.text = localizer.text(t)
 b.accessibility_name = b.text
 b.add_theme_font_size_override("font_size",20)
 b.add_theme_stylebox_override("normal",style(Color("#423052"),Color("#a27e9f")))
 b.add_theme_stylebox_override("hover",style(Color("#67466d"),Color("#f5d5e7")))
 b.add_theme_stylebox_override("pressed",style(Color("#835779"),Color("#f5d5e7")))
 if screen == "wardrobe":
  b.add_theme_color_override("font_color",Color("#513952"))
  b.add_theme_color_override("font_hover_color",Color("#38223a"))
  b.add_theme_color_override("font_pressed_color",Color("#38223a"))
  b.add_theme_stylebox_override("normal",style(Color("#f9f3e9"),Color("#c7adba")))
  b.add_theme_stylebox_override("hover",style(Color("#f2e0e8"),Color("#a57796")))
  b.add_theme_stylebox_override("pressed",style(Color("#e7cbdc"),Color("#946981")))
 put(b,pos,extent,parent)
 b.pressed.connect(callback)
 return b

func picture(path: String, pos: Vector2, extent: Vector2, parent: Node = null, mask: bool = false) -> TextureRect:
 var t = TextureRect.new()
 t.texture = load(path) if path != "" else null
 t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 t.mouse_filter = Control.MOUSE_FILTER_IGNORE
 if mask:
  t.material = matte
 put(t,pos,extent,parent)
 return t

func thumbnail(file: String) -> String:
 if file == "":
  return ""
 var path = "res://art/thumbs/" + file.replace("/","_")
 return path if ResourceLoader.exists(path) else ROOT+file

func tint(t: TextureRect, hue: float):
 if hue == 0:
  return
 var material = ShaderMaterial.new()
 material.shader = matte.shader
 material.set_shader_parameter("hue_shift",hue)
 t.material = material

func begin_view(name: String, title: String, subtitle: String):
 if screen == "wardrobe" and name != "wardrobe": wardrobe_remember_scroll()
 if name != "wardrobe" and is_instance_valid(wardrobe_categories_scroll): wardrobe_categories_scroll.hide()
 screen = name
 if is_instance_valid(page):
  page.hide()
  page.queue_free()
 page = Control.new()
 page.size = Vector2(720,1280)
 page.mouse_filter = Control.MOUSE_FILTER_IGNORE
 add_child(page)
 move_child(page,0)
 state.update_energy(int(Time.get_unix_time_from_system()))
 label_at(title,Vector2(28,8),Vector2(360,48),26 if title.length() > 15 else 32)
 label_at(subtitle,Vector2(30,53),Vector2(660,32),18,Color("#d9b8d5"))
 label_at("%d M · %d E · %d D" % [state.coins,state.energy,state.gems],Vector2(390,12),Vector2(320,40),18,Color("#ffe1a0"))
 # Keep the modal above every page.
 move_child(dialog,get_child_count()-1)

func notify(message: String, title: String = "Atelier Étoile"):
 dialog.title = localizer.text(title)
 dialog.get_ok_button().text = "OK"
 dialog.dialog_text = localizer.text(message)
 dialog.popup_centered(Vector2i(570,380))

func persist():
 if state.save() != OK:
  notify("O save existente foi preservado ou o armazenamento está indisponível. Não desinstale o jogo.","Falha ao salvar")

func map_view():
 active_mission = -1
 begin_view("world","MUNDO","Regiões de Atelier Étoile")
 var map = picture("res://art/world/world.webp",Vector2(20,90),Vector2(680,890))
 map.stretch_mode = TextureRect.STRETCH_SCALE
 for region in State.REGIONS:
  var id = region.id
  var box = region.world_button
  button(region.name,Vector2(box[0],box[1]),Vector2(box[2],box[3]),func():
   if id == "lumen": lumen_view()
   else: region_view(id))
 button("Provador",Vector2(20,990),Vector2(218,70),func(): open_wardrobe(-1))
 button("Oficina",Vector2(250,990),Vector2(218,70),workshop_view)
 button("Inventário",Vector2(480,990),Vector2(218,70),inventory_view)
 button("Loja",Vector2(20,1072),Vector2(218,70),shop_view)
 button("Conjuntos",Vector2(250,1072),Vector2(218,70),sets_view)
 button("Economia",Vector2(480,1072),Vector2(218,70),economy_view)
 button("Language · English" if localizer.locale == "en" else "Idioma · Português brasileiro",Vector2(20,1154),Vector2(340,60),func():
  var next = "pt-BR" if localizer.locale == "en" else "en"
  localizer.set_locale(next)
  map_view())

func region_background(place_name: String) -> String:
 var region = state.region(place_name)
 if not region.is_empty(): return "res://"+region.art
 return ROOT+("palace.png" if place_name == "palace" else "garden.png")

func region_view(place_name: String):
 nav_region = place_name
 var region = state.region(place_name)
 if region.is_empty(): return
 var unlocked = state.region_available(place_name)
 begin_view("region",region.name,region.subtitle)
 var art = picture(region_background(place_name),Vector2(30,95),Vector2(660,410))
 art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 var scroll = ScrollContainer.new()
 put(scroll,Vector2(30,520),Vector2(660,300))
 var list = VBoxContainer.new()
 list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.add_child(list)
 for i in range(State.MISSIONS.size()):
  if State.MISSIONS[i].place != place_name: continue
  var index = i
  var title = ("✓ " if state.cleared.has(i) else "")+State.MISSIONS[i].name
  var b = Button.new()
  b.text = localizer.text(title)
  b.custom_minimum_size = Vector2(630,64)
  b.disabled = not unlocked or not state.available_mission(i)
  list.add_child(b)
  b.pressed.connect(func(): mission_info(index))
 if not unlocked:
  label_at("Requisitos da região: "+", ".join(region.requires),Vector2(40,824),Vector2(640,45),18,Color("#ffe1a0"))
 button("Coletar flores",Vector2(40,875),Vector2(310,62),func(): gather_region("flowers",place_name)).disabled = not unlocked
 button("Coletar tecido",Vector2(365,875),Vector2(315,62),func(): gather_region("fabric",place_name)).disabled = not unlocked
 button("Coleção regional",Vector2(40,955),Vector2(640,65),func(): region_collection(place_name)).disabled = not unlocked
 button("Mapa do mundo",Vector2(30,1170),Vector2(660,66),map_view)

func gather_region(kind: String, place_name: String):
 state.update_energy(int(Time.get_unix_time_from_system()))
 var ok = state.gather(kind)
 if ok: persist()
 region_view(place_name)
 notify("Material coletado." if ok else "Energia insuficiente.")

func region_collection(place_name: String):
 gallery_view("region:"+place_name)

func lumen_view():
 active_mission = -1
 begin_view("map","LÚMEN","Mapa da região  ·  %d/10 provas concluídas" % state.cleared.size())
 var map = picture("res://art/world/lumen.png",Vector2(20,90),Vector2(680,890))
 map.stretch_mode = TextureRect.STRETCH_SCALE
 button("Palácio",Vector2(385,270),Vector2(170,54),func(): location_view("palace"))
 button("Mercado",Vector2(75,495),Vector2(170,54),func(): location_view("market"))
 button("Jardim",Vector2(435,725),Vector2(170,54),func(): location_view("garden"))
 button("Provador",Vector2(20,990),Vector2(218,70),func(): open_wardrobe(-1))
 button("Oficina",Vector2(250,990),Vector2(218,70),workshop_view)
 button("Inventário",Vector2(480,990),Vector2(218,70),inventory_view)
 button("Tarefas e recompensas",Vector2(20,1072),Vector2(330,70),daily_view)
 button("Loja",Vector2(365,1072),Vector2(333,70),shop_view)
 button("Mapa do mundo",Vector2(20,1154),Vector2(680,70),map_view)

func location_view(place_name: String):
 nav_location = place_name
 if not state.region(place_name).is_empty():
  region_view(place_name)
  return
 var location_title = "Palácio de Lúmen" if place_name == "palace" else ("Jardim Lunar" if place_name == "garden" else "Mercado de Tecidos")
 begin_view("location",location_title,"Locais de Lúmen")
 if place_name == "market":
  picture("res://art/world/lumen.png",Vector2(90,100),Vector2(540,500))
  button("Abrir loja",Vector2(80,640),Vector2(560,75),shop_view)
  button("Oficina de criação",Vector2(80,735),Vector2(560,75),workshop_view)
 else:
  var bg = ROOT+("palace.png" if place_name == "palace" else "garden.png")
  picture(bg,Vector2(30,96),Vector2(660,420))
  var y = 526
  for i in range(State.MISSIONS.size()):
   if State.MISSIONS[i].place != place_name:
    continue
   var index = i
   var title = State.MISSIONS[i].name
   if state.cleared.has(i):
    title = "✓ " + title
   elif not state.available_mission(i):
    title = "Bloqueada · " + title
   var b = button(title,Vector2(40,y),Vector2(640,64),func(): mission_info(index))
   b.disabled = not state.available_mission(i)
   y += 72
  if place_name == "garden":
   button("Coletar flores · 2 energia",Vector2(40,y+5),Vector2(310,62),func(): gather("flowers"))
   button("Coletar tecido · 2 energia",Vector2(360,y+5),Vector2(320,62),func(): gather("fabric"))
 button("Voltar ao mapa",Vector2(30,1180),Vector2(660,66),map_view)

func mission_info(i: int):
 nav_mission = i
 if not state.available_mission(i):
  return
 var m = State.MISSIONS[i]
 begin_view("mission",m.name,"Prova regional")
 picture(region_background(m.place),Vector2(30,100),Vector2(660,560))
 var story = label_at(m.text,Vector2(40,680),Vector2(640,160),24)
 story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 var required_id = state.required_item(i)
 var required_name = state.item(required_id).get("name","Livre")
 label_at("Vestido do tema ou peças separadas compatíveis" if State.MISSIONS[i].get("allow_separates",false) else "Peça exigida: %s" % required_name,Vector2(40,830),Vector2(640,45),20,Color("#ffe1a0"))
 label_at("Entrada: 3 energia · Primeira vitória: %d moedas" % m.reward,Vector2(40,875),Vector2(640,45),19,Color("#d9b8d5"))
 button("Ler história",Vector2(40,950),Vector2(310,75),func(): story_page = 0; story_view(i))
 button("Montar visual",Vector2(365,950),Vector2(315,75),func(): open_wardrobe(i))
 button("Voltar ao local",Vector2(30,1170),Vector2(660,66),func(): location_view(m.place))

func story_view(i: int):
 nav_mission = i
 var m = State.MISSIONS[i]
 var lines = m.get("dialogue",[{"speaker":"Curadora","text":m.text}]).duplicate(true)
 var choices = m.get("choices",[])
 var choice = int(state.story_choices.get(State.MISSION_IDS[i],-1))
 if choice >= 0 and choice < choices.size():
  lines.append({"speaker":"Lina","text":str(choices[choice].response)})
 if lines.is_empty(): lines = [{"speaker":"Curadora","text":m.text}]
 story_page = clampi(story_page,0,lines.size()-1)
 begin_view("story",m.name,"História · %d / %d" % [story_page+1,lines.size()])
 picture(region_background(m.place),Vector2(30,100),Vector2(660,650))
 var panel = Panel.new()
 panel.add_theme_stylebox_override("panel",style(Color("#342443"),Color("#a27e9f")))
 put(panel,Vector2(30,755),Vector2(660,310))
 label_at(str(lines[story_page].speaker),Vector2(20,12),Vector2(610,45),24,Color("#ffe1a0"),panel)
 var text = label_at(str(lines[story_page].text),Vector2(20,65),Vector2(610,225),23,Color("#ffe3ed"),panel)
 text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 button("Anterior",Vector2(30,1100),Vector2(210,65),func(): story_page -= 1; story_view(i)).disabled = story_page == 0
 var needs_choice = not choices.is_empty() and choice < 0
 if choice >= 0 and story_page == lines.size()-1:
  button("Alterar escolha",Vector2(30,1065),Vector2(660,32),func(): story_choice_view(i))
 button("Próxima" if story_page < lines.size()-1 else ("Escolher" if needs_choice else "Montar visual"),Vector2(250,1100),Vector2(440,65),func():
  if story_page < lines.size()-1:
   story_page += 1
   story_view(i)
  elif needs_choice: story_choice_view(i)
  else: open_wardrobe(i))
 button("Voltar à prova",Vector2(30,1180),Vector2(660,60),func(): mission_info(i))

func story_choice_view(i: int):
 nav_mission = i
 begin_view("story_choice","ESCOLHA","Sua resposta altera a próxima fala")
 var choices = State.MISSIONS[i].get("choices",[])
 for n in range(choices.size()):
  var index = n
  button(str(choices[n].text),Vector2(30,260+n*100),Vector2(660,75),func():
   if state.choose_story(i,index): persist()
   story_page = State.MISSIONS[i].dialogue.size()
   story_view(i))
 button("Voltar à história",Vector2(30,1170),Vector2(660,66),func():
  story_page = maxi(0,State.MISSIONS[i].dialogue.size()-1)
  story_view(i))

func open_wardrobe(mission: int, return_to: String = ""):
 active_mission = mission
 wardrobe_return = return_to
 category = 0
 wardrobe_page = 0
 wardrobe_preview = ""
 wardrobe_query = ""
 wardrobe_offsets = {}
 wardrobe_category_offset = 0
 wardrobe_limits = {}
 wardrobe_rendered_category = -1
 wardrobe_touch_items = false
 wardrobe_view()

func wardrobe_back():
 if wardrobe_return == "arena":
  arena_preview(arena_selected,arena_online)
 elif wardrobe_return == "online_mission": online_mission(online_mission_id)
 elif wardrobe_return == "online_campaign": online_campaign()
 elif wardrobe_return == "competition": competition_view()
 elif active_mission >= 0: mission_info(active_mission)
 else: map_view()

func look_stage(pos: Vector2, extent: Vector2, look: Array, parent: Control = null, hues: Dictionary = {}, makeup: Dictionary = {}, canonical: bool = false):
 var stage = LookRenderer.new()
 stage.hue_override = hues
 stage.makeup_override = makeup
 stage.use_catalog_makeup = canonical
 put(stage,pos,extent,parent)
 stage.setup(state,look)
 return stage

func slot_icon(slot: int, pos: Vector2, extent: Vector2, parent: Control = null):
 var icon = SlotIcon.new()
 icon.slot = slot
 put(icon,pos,extent,parent)

func wardrobe_is_online() -> bool:
 return wardrobe_return in ["online_mission","online_campaign","competition"] or (wardrobe_return == "arena" and arena_online)

func wardrobe_base() -> Array:
 return online_loadout.look if wardrobe_is_online() and not online_loadout.look.is_empty() else state.equipped

func wardrobe_outfit(id: String, base: Array) -> Array:
 if wardrobe_is_online():
  return state.outfit_with(id,base,online_loadout.separate_memory,online_loadout.owned)
 return state.outfit_with(id,base)

func wardrobe_history_snapshot() -> Dictionary:
 outfit_history.select_scope("online:"+online_loadout.account if wardrobe_is_online() else "local")
 return {"look":wardrobe_base().duplicate(),"memory":(online_loadout.separate_memory if wardrobe_is_online() else state.separate_memory).duplicate(true)}

func wardrobe_wear(id: String) -> bool:
 var before = wardrobe_history_snapshot()
 var ok = online_loadout.equip(id,state) if wardrobe_is_online() else state.equip(id)
 if ok:
  outfit_history.record(before,wardrobe_history_snapshot())
  if not wardrobe_is_online(): persist()
 return ok

func wardrobe_history_step(redo: bool):
 if wardrobe_is_online() and online_look_busy: return
 var current = wardrobe_history_snapshot()
 var snapshot = outfit_history.redo(current) if redo else outfit_history.undo(current)
 if snapshot.is_empty(): return
 if wardrobe_is_online():
  if not online_loadout.valid(snapshot.look):
   outfit_history.select_scope("")
   return
  online_loadout.look = snapshot.look.duplicate()
  online_loadout.separate_memory = snapshot.memory.duplicate(true)
  online_loadout.dirty = true
 else:
  if not state.valid_look(snapshot.look):
   outfit_history.select_scope("")
   return
  state.equipped = snapshot.look.duplicate()
  state.separate_memory = snapshot.memory.duplicate(true)
  persist()
 wardrobe_preview = ""
 wardrobe_view()

var online_look_busy = false
var online_conflict_data: Dictionary = {}

func save_online_look():
 if online_look_busy or online_loadout.look.is_empty(): return
 online_look_busy = true
 var account = online_loadout.account
 var submitted = online_loadout.look.duplicate()
 var submitted_memory = online_loadout.separate_memory.duplicate()
 var result = await play_store.request_api("/api/campaign/look",{"look":submitted,"revision":online_loadout.revision,"separateMemory":submitted_memory})
 online_look_busy = false
 if screen == "wardrobe" and account == online_loadout.account:
  if result.get("conflict",false):
   await online_look_conflict(account)
  elif result.is_empty(): notify("Não foi possível salvar o visual online.")
  else:
   online_loadout.revision = int(result.revision)
   online_loadout.dirty = submitted != online_loadout.look or submitted_memory != online_loadout.separate_memory
   if online_loadout.dirty: notify("Versão anterior salva. Salve novamente para enviar as alterações.")
   else: notify("Visual salvo na conta.")

func online_look_conflict(account: String):
 var data = await play_store.request_api("/api/campaign")
 if screen != "wardrobe" or account != online_loadout.account: return
 var remote = data.get("loadout")
 if not remote is Array or not online_loadout.valid(remote):
  notify("Não foi possível consultar o visual da conta. Tente novamente.")
  return
 online_conflict_data = {"look":remote,"memory":data.get("separateMemory"),"revision":int(data.get("loadoutRevision",0)),"account":account}
 begin_view("online_look_conflict","CONFLITO DE VISUAL","Escolha qual versão preservar")
 label_at("Sua prévia",Vector2(30,115),Vector2(320,50),22)
 label_at("Conta",Vector2(370,115),Vector2(320,50),22)
 var hues = competition_hues(data.get("activeDyes",{}))
 look_stage(Vector2(20,170),Vector2(330,660),online_loadout.look,null,hues,{},true)
 look_stage(Vector2(370,170),Vector2(330,660),remote,null,hues,{},true)
 button("Manter minha prévia",Vector2(30,870),Vector2(660,65),func():
  if online_conflict_data.account != online_loadout.account: return
  online_loadout.revision = online_conflict_data.revision
  wardrobe_view()
  save_online_look())
 button("Usar visual da conta",Vector2(30,945),Vector2(660,65),func():
  if online_conflict_data.account != online_loadout.account: return
  online_loadout.look = online_conflict_data.look.duplicate()
  online_loadout.apply_memory(online_conflict_data.memory)
  online_loadout.revision = online_conflict_data.revision
  online_loadout.dirty = false
  wardrobe_view())
 button("Cancelar",Vector2(30,1170),Vector2(660,66),wardrobe_view)

func wardrobe_normalize(value: String) -> String:
 return WardrobeIndex.normalize(value)

func wardrobe_filtered_items() -> Array:
 var online = wardrobe_is_online()
 var owned = online_loadout.owned if online else state.owned
 return wardrobe_index.search(category,wardrobe_query,owned,state.favorites,favorites_only and not online,wardrobe_sort == 1)

func wardrobe_remember_scroll():
 if is_instance_valid(wardrobe_items_scroll) and wardrobe_rendered_category >= 0:
  wardrobe_offsets[wardrobe_rendered_category] = wardrobe_items_scroll.scroll_vertical
  wardrobe_limits[wardrobe_rendered_category] = wardrobe_loaded
 if is_instance_valid(wardrobe_categories_scroll):
  wardrobe_category_offset = wardrobe_categories_scroll.scroll_vertical

func wardrobe_fill():
 if not is_instance_valid(wardrobe_grid): return
 for child in wardrobe_grid.get_children():
  wardrobe_grid.remove_child(child)
  child.queue_free()
 var online = wardrobe_is_online()
 var base = wardrobe_base()
 wardrobe_results = wardrobe_filtered_items()
 wardrobe_loaded = 0
 wardrobe_append(maxi(WARDROBE_BATCH,int(wardrobe_limits.get(category,0))))
 if wardrobe_results.is_empty():
  var empty = Label.new()
  empty.text = localizer.text("ui.no_results")
  empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  wardrobe_grid.add_child(empty)

func wardrobe_thumbnail(file: String) -> Texture2D:
 if wardrobe_thumbnails.has(file): return wardrobe_thumbnails[file]
 var path = thumbnail(file)
 var source = load(path) as Texture2D
 var name = file.replace("/","_")
 var bounds = THUMB_BOUNDS.data.get(name,[])
 if source == null: return null
 if bounds.size() != 4: return source
 var atlas = AtlasTexture.new()
 atlas.atlas = source
 atlas.region = Rect2(bounds[0],bounds[1],bounds[2],bounds[3])
 atlas.filter_clip = true
 if wardrobe_thumbnails.size() >= 128: wardrobe_thumbnails.erase(wardrobe_thumbnails.keys()[0])
 wardrobe_thumbnails[file] = atlas
 return atlas

func wardrobe_append(amount: int):
 if not is_instance_valid(wardrobe_grid): return
 var online = wardrobe_is_online()
 var base = wardrobe_base()
 var end = mini(wardrobe_loaded+amount,wardrobe_results.size())
 for index in range(wardrobe_loaded,end):
  var entry = wardrobe_results[index]
  var id = str(entry.id)
  var card_width = 316 if wardrobe_touch_layout else 194
  var card = button("",Vector2.ZERO,Vector2(card_width,118),func():
   wardrobe_preview = id
   wardrobe_view(),wardrobe_grid)
  card.custom_minimum_size = Vector2(card_width,118)
  card.accessibility_name = localizer.text(str(entry.name))
  if wardrobe_preview == id: card.add_theme_stylebox_override("normal",style(Color("#e7c8da"),Color("#996787")))
  elif base[category] == id: card.add_theme_stylebox_override("normal",style(Color("#eee0e8"),Color("#a8809b")))
  if entry.file != "":
   var icon = picture("",Vector2(6,8),Vector2(72,100),card,true)
   icon.texture = wardrobe_thumbnail(str(entry.file))
   tint(icon,float(competition_hues(online_campaign_data.get("activeDyes",{})).get(id,state.item(id).get("hue",0))) if online else state.item_hue(id))
  else: wardrobe_icon_view(category,Vector2(15,38),Vector2(50,50),card)
  var title = label_at(str(entry.name),Vector2(83,12),Vector2(card_width-90,66),20 if wardrobe_touch_layout else 18,Color("#513952"),card)
  title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
  title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
  title.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var status = "Prévia" if wardrobe_preview == id else "Em uso" if base[category] == id else "★" if state.favorites.has(id) and not online else ""
  var badge = label_at(status,Vector2(83,78),Vector2(card_width-90,28),15,Color("#765268"),card)
  badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
 wardrobe_loaded = end

func wardrobe_scroll_changed(_value: float, source: ScrollContainer):
 if source != wardrobe_items_scroll or not is_instance_valid(source): return
 if wardrobe_loaded >= wardrobe_results.size(): return
 var bar = source.get_v_scroll_bar()
 if bar.value + bar.page >= bar.max_value - 300:
  wardrobe_append(WARDROBE_BATCH)

func wardrobe_search_changed(value: String):
 wardrobe_query = value
 wardrobe_limits.erase(category)
 if is_instance_valid(wardrobe_items_scroll): wardrobe_items_scroll.scroll_vertical = 0
 wardrobe_fill()

func wardrobe_change_category(c: int):
 if c < 0 or c >= State.CATEGORIES.size(): return
 wardrobe_remember_scroll()
 category = c
 wardrobe_preview = ""
 wardrobe_query = ""
 wardrobe_page = 0
 wardrobe_view()

func wardrobe_icon(slot: int) -> Texture2D:
 if not wardrobe_icon_cache.has(slot):
  var icon = AtlasTexture.new()
  icon.atlas = WARDROBE_ATLAS
  icon.region = Rect2((slot%5)*150,int(slot/5)*150,150,150)
  icon.filter_clip = true
  wardrobe_icon_cache[slot] = icon
 return wardrobe_icon_cache[slot]

func wardrobe_icon_view(slot: int, pos: Vector2, extent: Vector2, parent: Control):
 var icon = TextureRect.new()
 icon.texture = wardrobe_icon(slot)
 icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
 put(icon,pos,extent,parent)

func wardrobe_select_tile(slot: int, selected: bool):
 var tab: Button = wardrobe_tabs[slot]
 var tile: TextureRect = tab.get_node("Tile")
 tile.texture = WARDROBE_TILE_SELECTED if selected else WARDROBE_TILE
 var caption: Label = tab.get_node("Caption")
 caption.add_theme_color_override("font_color",Color("#365635") if selected else Color("#594b4b"))

func wardrobe_group_for(slot: int) -> int:
 for i in range(WARDROBE_GROUPS.size()):
  if WARDROBE_GROUPS[i][1].has(slot): return i
 return 0

func wardrobe_jump_group(index: int):
 if index < 0 or index >= WARDROBE_GROUPS.size(): return
 wardrobe_change_category(int(WARDROBE_GROUPS[index][1][0]))
 if is_instance_valid(wardrobe_categories_scroll) and index < wardrobe_group_headings.size():
  wardrobe_categories_scroll.call_deferred("ensure_control_visible",wardrobe_group_headings[index])

func wardrobe_touch_categories():
 wardrobe_touch_items = false
 wardrobe_preview = ""
 wardrobe_query = ""
 wardrobe_view()

func wardrobe_touch_select(c: int):
 wardrobe_touch_items = true
 wardrobe_change_category(c)

func wardrobe_touch_panel():
 if wardrobe_touch_items:
  button("ui.categories",Vector2(370,92),Vector2(326,45),wardrobe_touch_categories)
  button("Nome" if wardrobe_sort == 1 else "Padrão",Vector2(370,150),Vector2(158,50),func():
   wardrobe_sort = 1-wardrobe_sort
   wardrobe_view())
  var filter = button("★ Todos" if favorites_only else "★ Filtrar",Vector2(538,150),Vector2(158,50),func():
   favorites_only = not favorites_only
   wardrobe_offsets[category] = 0
   wardrobe_limits.erase(category)
   wardrobe_view())
  filter.disabled = wardrobe_is_online()
  return
 var picker = OptionButton.new()
 picker.add_theme_font_size_override("font_size",20)
 picker.add_theme_color_override("font_color",Color("#513952"))
 picker.add_theme_stylebox_override("normal",style(Color("#f9f3e9"),Color("#c7adba"),12))
 for group in WARDROBE_GROUPS:
  picker.add_item(localizer.text(str(group[0])))
 picker.select(wardrobe_group_for(category))
 put(picker,Vector2(370,92),Vector2(326,45))
 picker.item_selected.connect(func(index: int):
  if index < 0 or index >= WARDROBE_GROUPS.size(): return
  category = int(WARDROBE_GROUPS[index][1][0])
  wardrobe_preview = ""
  wardrobe_query = ""
  wardrobe_view())
 var scroll = ScrollContainer.new()
 scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 put(scroll,Vector2(370,150),Vector2(326,700))
 var list = VBoxContainer.new()
 list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 list.add_theme_constant_override("separation",8)
 scroll.add_child(list)
 for c in WARDROBE_GROUPS[wardrobe_group_for(category)][1]:
  var tab = button("",Vector2.ZERO,Vector2(316,72),func(): wardrobe_touch_select(c),list)
  tab.custom_minimum_size = Vector2(316,72)
  tab.accessibility_name = localizer.text(State.CATEGORIES[c])
  var tile = TextureRect.new()
  tile.texture = WARDROBE_TILE_SELECTED if c == category else WARDROBE_TILE
  tile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
  tile.stretch_mode = TextureRect.STRETCH_SCALE
  tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
  put(tile,Vector2.ZERO,Vector2(316,72),tab)
  wardrobe_icon_view(c,Vector2(12,10),Vector2(52,52),tab)
  var caption = label_at(State.CATEGORIES[c],Vector2(78,6),Vector2(225,60),22,Color("#594b4b"),tab)
  caption.mouse_filter = Control.MOUSE_FILTER_IGNORE

func wardrobe_view():
 if wardrobe_touch_layout and is_instance_valid(wardrobe_categories_scroll): wardrobe_categories_scroll.hide()
 var reuse_rail = not wardrobe_touch_layout and is_instance_valid(wardrobe_categories_scroll)
 if screen == "wardrobe": wardrobe_remember_scroll()
 begin_view("wardrobe","PROVADOR","Visual livre" if active_mission < 0 else State.MISSIONS[active_mission].name)
 surface(Vector2(15,90),Vector2(690,1120),Color("#eee5df"),Color("#b99eaa"))
 surface(Vector2(15,140),Vector2(340,660) if wardrobe_touch_layout else Vector2(330,660),Color("#e4d7d6"),Color("#b496a5"))
 surface(Vector2(362,140) if wardrobe_touch_layout else Vector2(492,140),Vector2(342,716) if wardrobe_touch_layout else Vector2(212,716),Color("#f4ece5"),Color("#c7adba"))
 surface(Vector2(15,856),Vector2(690,354),Color("#f4ece5"),Color("#c7adba"))
 wardrobe_rendered_category = category
 var preview = wardrobe_preview if not wardrobe_preview.is_empty() and state.item(wardrobe_preview).get("cat",-1) == category else ""
 var online = wardrobe_is_online()
 var base = wardrobe_base()
 var look = wardrobe_outfit(preview,base) if preview != "" else base
 var makeup = state.makeup_custom.get(str(look[9]),{}) if online else {}
 look_stage(Vector2(20,145),Vector2(335,650) if wardrobe_touch_layout else Vector2(320,650),look,null,competition_hues(online_campaign_data.get("activeDyes",{})) if online else {},makeup,online)
 var frame = TextureRect.new()
 frame.texture = STAGE_FRAME
 frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 frame.stretch_mode = TextureRect.STRETCH_SCALE
 frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
 put(frame,Vector2(20,145),Vector2(335,650) if wardrobe_touch_layout else Vector2(320,650))
 var search = LineEdit.new()
 search.placeholder_text = localizer.text("ui.search_category")
 search.text = wardrobe_query
 search.add_theme_stylebox_override("normal",style(Color("#faf5ec"),Color("#c7adba"),12))
 search.add_theme_color_override("font_color",Color("#513952"))
 search.add_theme_color_override("font_placeholder_color",Color("#765e70"))
 put(search,Vector2(20,92),Vector2(320,45))
 search.text_changed.connect(wardrobe_search_changed)
 if wardrobe_touch_layout and not wardrobe_touch_items:
  search.hide()
  label_at(localizer.text("ui.categories"),Vector2(20,92),Vector2(320,45),22,Color("#68435e"))
 if wardrobe_touch_layout:
  wardrobe_touch_panel()
 else:
  var categories: ScrollContainer
  if reuse_rail:
   categories = wardrobe_categories_scroll
   categories.show()
  else:
   categories = ScrollContainer.new()
   categories.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
   put(categories,Vector2(346,145),Vector2(148,707),self)
   categories.add_theme_stylebox_override("panel",style(Color("#f4f0e5"),Color("#b9b5a0"),14))
   wardrobe_categories_scroll = categories
   wardrobe_tabs.resize(State.CATEGORIES.size())
   var rail = VBoxContainer.new()
   rail.add_theme_constant_override("separation",5)
   rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
   categories.add_child(rail)
   wardrobe_group_headings = []
   for group in WARDROBE_GROUPS:
    var heading = Label.new()
    heading.text = localizer.text(str(group[0])).to_upper()
    heading.add_theme_font_size_override("font_size",12)
    heading.add_theme_color_override("font_color",Color("#587451"))
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.custom_minimum_size = Vector2(132,26)
    rail.add_child(heading)
    wardrobe_group_headings.append(heading)
    for c in group[1]:
     var tab = button("",Vector2.ZERO,Vector2(132,56),func(): wardrobe_change_category(c),rail)
     tab.custom_minimum_size = Vector2(132,56)
     tab.accessibility_name = localizer.text(State.CATEGORIES[c])
     var flat = StyleBoxEmpty.new()
     for state_name in ["normal","hover","pressed","disabled"]:
      tab.add_theme_stylebox_override(state_name,flat)
     var tile = TextureRect.new()
     tile.name = "Tile"
     tile.texture = WARDROBE_TILE
     tile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
     tile.stretch_mode = TextureRect.STRETCH_SCALE
     tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
     put(tile,Vector2.ZERO,Vector2(132,56),tab)
     wardrobe_icon_view(c,Vector2(7,9),Vector2(36,36),tab)
     var caption = label_at(State.CATEGORIES[c],Vector2(46,4),Vector2(82,48),17 if State.CATEGORIES[c].length() < 14 else 15,Color("#594b4b"),tab)
     caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
     caption.name = "Caption"
     caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
     caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
     wardrobe_tabs[c] = tab
   wardrobe_tab_selected = -1
  var group_picker = OptionButton.new()
  group_picker.add_theme_font_size_override("font_size",15)
  group_picker.add_theme_color_override("font_color",Color("#513952"))
  group_picker.add_theme_stylebox_override("normal",style(Color("#f9f3e9"),Color("#c7adba"),12))
  group_picker.add_theme_stylebox_override("hover",style(Color("#f2e0e8"),Color("#a57796"),12))
  for group in WARDROBE_GROUPS:
   group_picker.add_item(localizer.text(str(group[0])))
  group_picker.select(wardrobe_group_for(category))
  group_picker.accessibility_name = localizer.text("CATEGORIAS")
  put(group_picker,Vector2(346,92),Vector2(148,45))
  group_picker.item_selected.connect(wardrobe_jump_group)
  if wardrobe_tab_selected != category:
   if wardrobe_tab_selected >= 0 and wardrobe_tab_selected < wardrobe_tabs.size():
    wardrobe_select_tile(wardrobe_tab_selected,false)
   wardrobe_select_tile(category,true)
   wardrobe_tab_selected = category
  categories.set_deferred("scroll_vertical",wardrobe_category_offset)
  button("Nome" if wardrobe_sort == 1 else "Padrão",Vector2(496,92),Vector2(96,45),func():
   wardrobe_sort = 1-wardrobe_sort
   wardrobe_view())
  button("★ Todos" if favorites_only else "★ Filtrar",Vector2(596,92),Vector2(104,45),func():
   favorites_only = not favorites_only
   wardrobe_offsets[category] = 0
   wardrobe_limits.erase(category)
   if is_instance_valid(wardrobe_items_scroll): wardrobe_items_scroll.scroll_vertical = 0
   wardrobe_view()).disabled = online
 var items_scroll = ScrollContainer.new()
 items_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 if wardrobe_touch_layout:
  put(items_scroll,Vector2(370,210),Vector2(326,640))
  items_scroll.visible = wardrobe_touch_items
 else:
  put(items_scroll,Vector2(496,145),Vector2(204,707))
 wardrobe_items_scroll = items_scroll
 wardrobe_grid = GridContainer.new()
 wardrobe_grid.columns = 1
 wardrobe_grid.add_theme_constant_override("h_separation",4)
 wardrobe_grid.add_theme_constant_override("v_separation",6)
 wardrobe_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 items_scroll.add_child(wardrobe_grid)
 wardrobe_fill()
 items_scroll.get_v_scroll_bar().value_changed.connect(func(v): wardrobe_scroll_changed(v,items_scroll))
 items_scroll.set_deferred("scroll_vertical",int(wardrobe_offsets.get(category,0)))
 button("Ampliar",Vector2(20,805),Vector2(155,48),zoom_open)
 button("Camadas",Vector2(185,805),Vector2(155,48),layers_open)
 label_at(localizer.text("ui.pieces")+" · "+localizer.text(State.CATEGORIES[category])+" · %d" % wardrobe_results.size(),Vector2(20,858),Vector2(660,45),18,Color("#68435e"))
 var selected_id = preview if preview != "" else str(base[category])
 var selected = state.item(selected_id)
 var status = "Prévia" if preview != "" else "Em uso"
 label_at(localizer.text(status)+" · "+localizer.text(str(selected.get("name",""))),Vector2(30,900),Vector2(660,42),20,Color("#684d62"))
 if preview != "":
  var wear = button("Vestir",Vector2(28,950),Vector2(325,62),func():
   if not wardrobe_wear(preview): notify("Peça indisponível nesta conta.")
   wardrobe_preview = ""
   wardrobe_view())
  wear.add_theme_stylebox_override("normal",style(Color("#805472"),Color("#69405d")))
  wear.add_theme_color_override("font_color",Color("#fff4e8"))
  button("Cancelar prévia",Vector2(365,950),Vector2(325,62),func():
   wardrobe_preview = ""
   wardrobe_view())
 elif online:
  label_at("Visual atual",Vector2(28,950),Vector2(660,62),20,Color("#684d62"))
 else:
  button("Salvar",Vector2(28,950),Vector2(325,62),func():
   var ok = state.save_look()
   if ok: persist()
   notify("Visual salvo." if ok else "Limite de 10 visuais."))
  button("Visuais",Vector2(365,950),Vector2(325,62),looks_view)
 if not online:
  var fav = button("★ Remover favorito" if state.favorites.has(selected_id) else "★ Favoritar prévia" if preview != "" else "Favorito",Vector2(28,1020),Vector2(325,55),func():
   state.toggle_favorite(selected_id)
   persist()
   wardrobe_view())
  fav.add_theme_font_size_override("font_size",18)
 if preview != "":
  button("Comparar visuais",Vector2(365,1020),Vector2(325,55),compare_view)
 var history_current = wardrobe_history_snapshot()
 var history_busy = online and online_look_busy
 var compact_history = category == 9 and not online
 var history_width = 210 if compact_history else 325
 var undo_button = button("Desfazer",Vector2(28,1080),Vector2(history_width,45),func(): wardrobe_history_step(false))
 undo_button.disabled = history_busy or not outfit_history.can_undo(history_current)
 var redo_button = button("Refazer",Vector2(38+history_width,1080),Vector2(history_width,45),func(): wardrobe_history_step(true))
 redo_button.disabled = history_busy or not outfit_history.can_redo(history_current)
 if compact_history:
  button("Editar maquiagem",Vector2(48+history_width*2,1080),Vector2(212,45),open_makeup_editor)
 button("Duelo" if wardrobe_return == "arena" else ("Prova" if active_mission >= 0 or wardrobe_return == "online_mission" else "Mapa"),Vector2(28,1130),Vector2(180,70),wardrobe_back)
 if online:
  button("Salvar na conta",Vector2(220,1130),Vector2(470,70),save_online_look)
 elif active_mission >= 0:
  button("Avaliar visual",Vector2(220,1130),Vector2(470,70),evaluate)
 else:
  button("Inventário",Vector2(220,1130),Vector2(220,70),inventory_view)
  button("Loja",Vector2(452,1130),Vector2(238,70),shop_view)


func layers_open():
 begin_view("layers","CAMADAS","Oculte peças temporariamente para inspecionar a composição")
 var look = wardrobe_outfit(wardrobe_preview,wardrobe_base()) if wardrobe_preview != "" else wardrobe_base()
 layers_stage = look_stage(Vector2(20,90),Vector2(680,510),look,null,competition_hues(online_campaign_data.get("activeDyes",{})) if wardrobe_is_online() else {},state.makeup_custom.get(str(look[9]),{}) if wardrobe_is_online() else {},wardrobe_is_online())
 for slot in hidden_layers:
  if hidden_layers[slot]: layers_stage.set_slot_visible(int(slot),false)
 var scroll = ScrollContainer.new()
 put(scroll,Vector2(20,615),Vector2(680,500))
 var list = VBoxContainer.new()
 list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.add_child(list)
 for slot in range(State.STYLE_SLOTS.size()):
  var entry = state.item(look[slot])
  if entry.get("file","") == "": continue
  var index = int(slot)
  var check = CheckButton.new()
  check.text = localizer.text(State.CATEGORIES[index])+" · "+str(entry.name)
  check.button_pressed = not hidden_layers.get(index,false)
  check.toggled.connect(func(enabled: bool):
   hidden_layers[index] = not enabled
   layers_stage.set_slot_visible(index,enabled))
  list.add_child(check)
 button("Mostrar todas",Vector2(20,1120),Vector2(325,60),func():
  hidden_layers.clear()
  layers_open())
 button("Voltar",Vector2(355,1120),Vector2(345,60),wardrobe_view)

func zoom_open():
 zoom_touches.clear()
 begin_view("zoom","DETALHE","Arraste para explorar o visual")
 var preview = wardrobe_preview if wardrobe_preview != "" else ""
 var look = wardrobe_outfit(preview,wardrobe_base()) if preview != "" else wardrobe_base()
 zoom_stage = look_stage(Vector2(20,100),Vector2(680,850),look,null,competition_hues(online_campaign_data.get("activeDyes",{})) if wardrobe_is_online() else {},state.makeup_custom.get(str(look[9]),{}) if wardrobe_is_online() else {},wardrobe_is_online())
 zoom_stage.set_zoom_focus(zoom_level,zoom_focus)
 zoom_stage.mouse_filter = Control.MOUSE_FILTER_STOP
 zoom_stage.gui_input.connect(zoom_input)
 for n in range(3):
  var focus = [Vector2(0.54,0.13),Vector2(0.53,0.45),Vector2(0.53,0.89)][n]
  button(["Rosto","Cintura","Calçados"][n],Vector2(20+n*227,965),Vector2(210,60),func():
   zoom_focus = focus
   zoom_level = 2.0
   zoom_stage.set_zoom_focus(zoom_level,zoom_focus))
 button("−",Vector2(20,1040),Vector2(95,65),func():
  zoom_level = maxf(1.0,zoom_level-0.4)
  zoom_stage.set_zoom_focus(zoom_level,zoom_focus))
 button("+",Vector2(125,1040),Vector2(95,65),func():
  zoom_level = minf(3.5,zoom_level+0.4)
  zoom_stage.set_zoom_focus(zoom_level,zoom_focus))
 button("Visual inteiro",Vector2(235,1040),Vector2(465,65),func():
  zoom_level = 1.0
  zoom_stage.set_zoom_focus(zoom_level,zoom_focus))
 button("Voltar ao provador",Vector2(20,1170),Vector2(680,66),wardrobe_view)

func zoom_input(event: InputEvent):
 if event is InputEventScreenTouch:
  if event.pressed: zoom_touches[event.index] = event.position
  else: zoom_touches.erase(event.index)
 elif event is InputEventScreenDrag:
  if zoom_touches.size() == 2 and zoom_touches.has(event.index):
   var other = Vector2.ZERO
   for index in zoom_touches:
    if index != event.index: other = zoom_touches[index]
   var before = Vector2(zoom_touches[event.index]).distance_to(other)
   var after = event.position.distance_to(other)
   if before > 0: zoom_level = clampf(zoom_level*after/before,1.0,3.5)
  elif zoom_level > 1.0:
   zoom_focus = (zoom_focus-event.relative/(zoom_stage.figure_extent*zoom_level)).clamp(Vector2.ZERO,Vector2.ONE)
  zoom_touches[event.index] = event.position
 elif event is InputEventMouseMotion and zoom_touches.is_empty() and (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
  if zoom_level > 1.0:
   zoom_focus = (zoom_focus-event.relative/(zoom_stage.figure_extent*zoom_level)).clamp(Vector2.ZERO,Vector2.ONE)
 elif event is InputEventMagnifyGesture:
  zoom_level = clampf(zoom_level*event.factor,1.0,3.5)
 elif event is InputEventMouseButton and event.pressed:
  if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom_level = minf(3.5,zoom_level+0.2)
  elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom_level = maxf(1.0,zoom_level-0.2)
 if is_instance_valid(zoom_stage): zoom_stage.set_zoom_focus(zoom_level,zoom_focus)

func compare_view():
 if wardrobe_preview == "":
  wardrobe_view()
  return
 begin_view("compare","COMPARAR","Visual atual e prévia")
 label_at("Atual",Vector2(30,110),Vector2(320,50),22)
 label_at("Prévia",Vector2(370,110),Vector2(320,50),22)
 var base = wardrobe_base()
 var preview = wardrobe_outfit(wardrobe_preview,base)
 var hues = competition_hues(online_campaign_data.get("activeDyes",{})) if wardrobe_is_online() else {}
 look_stage(Vector2(20,165),Vector2(330,680),base,null,hues,state.makeup_custom.get(str(base[9]),{}) if wardrobe_is_online() else {},wardrobe_is_online())
 look_stage(Vector2(370,165),Vector2(330,680),preview,null,hues,state.makeup_custom.get(str(preview[9]),{}) if wardrobe_is_online() else {},wardrobe_is_online())
 label_at(str(state.item(wardrobe_preview).name),Vector2(30,865),Vector2(660,70),24,Color("#ffe1a0"))
 button("Vestir prévia",Vector2(30,955),Vector2(660,70),func():
  wardrobe_wear(wardrobe_preview)
  wardrobe_preview = ""
  wardrobe_view())
 button("Voltar ao provador",Vector2(30,1170),Vector2(660,66),wardrobe_view)

func open_makeup_editor():
 makeup_id = wardrobe_preview if state.item(wardrobe_preview).has("makeup") else str(state.equipped[9])
 makeup_open()

func makeup_open(reset: bool = false):
 var ids = []
 for entry in State.CATALOG:
  if entry.cat == 9 and entry.has("makeup") and state.owned.has(entry.id): ids.append(entry.id)
 if ids.is_empty():
  notify("Adquira uma maquiagem na loja para personalizá-la.")
  return
 if not ids.has(makeup_id):
  makeup_id = wardrobe_preview if ids.has(wardrobe_preview) else ids[0]
 makeup_draft = state.item(makeup_id).makeup.duplicate(true) if reset else state.makeup_for(makeup_id)
 for key in ["lip_strength","eye_strength"]:
  if not makeup_draft.has(key): makeup_draft[key] = makeup_draft.strength
 if not makeup_draft.has("blush"): makeup_draft.blush = [0.78,0.29,0.38]
 if not makeup_draft.has("blush_strength"): makeup_draft.blush_strength = 0.0
 begin_view("makeup_editor","MAQUIAGEM","Cores independentes · personalização local")
 makeup_stage = look_stage(Vector2(20,90),Vector2(680,425),state.outfit_with(makeup_id),null,{},makeup_draft)
 var index = ids.find(makeup_id)
 button("‹",Vector2(30,525),Vector2(75,55),func():
  makeup_id = ids[posmod(index-1,ids.size())]
  makeup_open())
 label_at(str(state.item(makeup_id).name),Vector2(115,525),Vector2(490,55),22,Color("#ffe1a0"))
 button("›",Vector2(615,525),Vector2(75,55),func():
  makeup_id = ids[(index+1)%ids.size()]
  makeup_open())
 var colors = ["lip","eye","blush"]
 var labels = ["Lábios","Olhos","Blush"]
 var accessible = ["Cor dos lábios","Cor dos olhos","Cor do blush"]
 for n in range(3):
  var key = colors[n]
  var rgb = makeup_draft[key]
  label_at(labels[n],Vector2(30,590+n*64),Vector2(200,55),20)
  var picker = ColorPickerButton.new()
  picker.color = Color(rgb[0],rgb[1],rgb[2])
  picker.edit_alpha = false
  picker.accessibility_name = localizer.text(accessible[n])
  put(picker,Vector2(240,590+n*64),Vector2(450,55))
  picker.color_changed.connect(func(color: Color):
   makeup_draft[key] = [color.r,color.g,color.b]
   makeup_stage.update_makeup(makeup_draft))
 var strengths = ["lip_strength","eye_strength","blush_strength"]
 var strength_labels = ["Intensidade dos lábios","Intensidade dos olhos","Intensidade do blush"]
 for n in range(3):
  var key = strengths[n]
  label_at(strength_labels[n],Vector2(30,785+n*62),Vector2(205,55),17)
  var slider = HSlider.new()
  slider.min_value = 0
  slider.max_value = 1
  slider.step = 0.01
  slider.value = float(makeup_draft[key])
  slider.accessibility_name = localizer.text(strength_labels[n])
  put(slider,Vector2(245,785+n*62),Vector2(440,55))
  slider.value_changed.connect(func(value: float):
   makeup_draft[key] = value
   makeup_stage.update_makeup(makeup_draft))
 button("Restaurar preset",Vector2(30,990),Vector2(320,65),func():
  makeup_open(true))
 button("Aplicar",Vector2(370,990),Vector2(320,65),func():
  if state.customize_makeup(makeup_id,makeup_draft.lip,makeup_draft.eye,float(makeup_draft.strength),makeup_draft):
   state.equip(makeup_id)
   persist()
  wardrobe_view())
 button("Cancelar",Vector2(30,1170),Vector2(660,66),wardrobe_view)

func evaluate():
 state.update_energy(int(Time.get_unix_time_from_system()))
 var mission = active_mission
 var result = state.play(mission)
 if not result.ok:
  notify(result.text,"Prova indisponível")
  return
 persist()
 last_result = {"text":result.text,"points":state.score(mission),"mission":mission,"detail":state.score_details(mission),"look":state.equipped.duplicate(),"breakdown":state.score_breakdown(mission,state.equipped),"arena":false}
 result_view()

func result_meter(pos: Vector2, extent: Vector2, value: float, maximum: float, accent: Color):
 var bar = ProgressBar.new()
 bar.max_value = maxf(1,maximum)
 bar.value = clampf(value,0,bar.max_value)
 bar.show_percentage = false
 bar.add_theme_stylebox_override("background",style(Color("#261b32"),Color("#775a76"),9))
 bar.add_theme_stylebox_override("fill",style(accent,Color("#e3be9b"),9))
 put(bar,pos,extent)
 return bar

func result_view():
 begin_view("result","RESULTADO","Arena" if last_result.get("arena",false) else "Prova de estilo")
 var online = bool(last_result.get("online_arena",false) or last_result.get("online_campaign",false))
 var hues = competition_hues(online_campaign_data.get("activeDyes",{})) if online else {}
 var result_look = last_result.get("look",state.equipped)
 look_stage(Vector2(20,90),Vector2(680,435),result_look,null,hues,competition_local_makeup() if online else {},online)
 var points = int(last_result.get("points",0))
 var grade = "S" if points >= 90 else ("A" if points >= 75 else ("B" if points >= 60 else "C"))
 surface(Vector2(15,528),Vector2(690,55),Color("#493453"),Color("#bd947f"))
 surface(Vector2(15,590),Vector2(690,330),Color("#35263f"),Color("#805f7a"))
 label_at("Nota %s · %d/100" % [grade,points],Vector2(35,530),Vector2(650,55),28,Color("#ffe1a0"))
 if last_result.get("arena",false):
  arena_result_details()
  return
 var mission = int(last_result.get("mission",0))
 var rows = last_result.get("breakdown",state.score_breakdown(mission,result_look))
 for n in range(mini(rows.size(),6)):
  var r = rows[n]
  var name = localizer.text(str(State.CATEGORIES[int(r.slot)]))
  if not str(r.get("tag","")).is_empty(): name += " · " + localizer.text(str(r.tag))
  label_at(name,Vector2(35,590+n*55),Vector2(300,48),18)
  result_meter(Vector2(340,600+n*55),Vector2(230,25),float(r.earned),float(r.possible),Color("#b77da3"))
  label_at("%d / %d" % [int(r.earned),int(r.possible)],Vector2(575,590+n*55),Vector2(115,48),17)
 var info = label_at(str(last_result.get("text","")),Vector2(35,935),Vector2(650,160),20)
 info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 button("Comparar com o tema",Vector2(30,1095),Vector2(660,60),result_compare)
 button("Continuar",Vector2(30,1170),Vector2(660,66),func():
  if last_result.get("online_campaign",false): online_campaign()
  elif last_result.get("online_arena",false): online_arena()
  elif last_result.get("arena",false): arena_view()
  else:
   var m = int(last_result.mission)
   location_view(State.MISSIONS[m].place))

func arena_result_details():
 var won = bool(last_result.get("won",false))
 label_at("Vitória" if won else "Derrota",Vector2(35,588),Vector2(650,48),24,Color("#ffe1a0"))
 var rows = [["Visual",int(last_result.get("base",0))],["Oponente",int(last_result.get("opponent",0))]]
 for skill in last_result.get("activations",[]):
  rows.append([localizer.text(str(skill.name)),int(skill.points)])
 for n in range(rows.size()):
  var r = rows[n]
  label_at("%s · %d" % [r[0],r[1]],Vector2(35,645+n*55),Vector2(330,48),20)
  result_meter(Vector2(385,657+n*55),Vector2(295,25),float(r[1]),100 if n < 2 else 4,Color("#89a897") if n == 1 else Color("#b77da3"))
 label_at("As habilidades ativam quando o visual possui a característica exigida.",Vector2(35,935),Vector2(650,85),20).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 button("Comparar com o tema",Vector2(30,1095),Vector2(660,60),result_compare)
 button("Continuar",Vector2(30,1170),Vector2(660,66),func():
  if last_result.get("online_arena",false): online_arena()
  else: arena_view())

func result_compare():
 var mission = int(last_result.get("mission",0))
 var target = state.equipped.duplicate()
 for c in range(6): target[c] = State.MISSIONS[mission].target[c]
 for c in range(6,target.size()): target[c] = State.STYLE_SLOTS[c].empty
 begin_view("result_compare","COMPARAÇÃO","Visual apresentado e referência do tema")
 label_at("Seu visual",Vector2(30,115),Vector2(320,50),22)
 label_at("Referência",Vector2(370,115),Vector2(320,50),22)
 var online = bool(last_result.get("online_arena",false) or last_result.get("online_campaign",false))
 look_stage(Vector2(20,170),Vector2(330,670),last_result.get("look",state.equipped),null,competition_hues(online_campaign_data.get("activeDyes",{})) if online else {},competition_local_makeup() if online else {},online)
 look_stage(Vector2(370,170),Vector2(330,670),target)
 label_at("A referência mostra as peças do tema. Tags semelhantes também pontuam.",Vector2(30,875),Vector2(660,110),21).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 button("Voltar ao resultado",Vector2(30,1170),Vector2(660,66),result_view)

func scroll_list() -> Control:
 var scroll = ScrollContainer.new()
 put(scroll,Vector2(20,100),Vector2(680,1040))
 var list = VBoxContainer.new()
 list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 list.add_theme_constant_override("separation",12)
 scroll.add_child(list)
 return list

func row(list: Control, text: String, action_text: String = "", callback: Callable = Callable(), file: String = "", hue: float = 0.0):
 var panel = Panel.new()
 panel.add_theme_stylebox_override("panel",style(Color("#342443"),Color("#725580")))
 panel.custom_minimum_size = Vector2(640,122)
 list.add_child(panel)
 if file != "":
  var thumb = picture(thumbnail(file),Vector2(8,7),Vector2(75,108),panel,true)
  tint(thumb,hue)
 var offset = 90 if file != "" else 15
 var detail = label_at(text,Vector2(offset,8),Vector2(430-offset,105),18,Color("#ffe3ed"),panel)
 detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 if action_text != "":
  var action = button(action_text,Vector2(465,30),Vector2(160,60),callback,panel)
  action.accessibility_name = action_text+" · "+text

func footer():
 button("Voltar ao mapa",Vector2(30,1170),Vector2(660,70),map_view)

func gallery_terms_for_locale() -> Dictionary:
 var locale = localizer.locale
 if gallery_terms.has(locale): return gallery_terms[locale]
 var terms = {}
 for group in wardrobe_index.index_for_locale():
  for row_data in group.catalog: terms[row_data.entry.id] = row_data.terms
 gallery_terms[locale] = terms
 return terms

func gallery_matches(mode: String, query: String, category_filter: int) -> Array:
 var region = state.region(mode.trim_prefix("region:")) if mode.begins_with("region:") else {}
 var terms = gallery_terms_for_locale()
 var needle = WardrobeIndex.normalize(query)
 var result: Array = []
 var owned_ids = {}
 if mode == "inventory":
  for id in state.owned: owned_ids[id] = true
 for entry in State.CATALOG:
  var id = str(entry.id)
  var include = (mode == "shop" and entry.source == "shop") or (mode == "workshop" and State.RECIPES.has(id)) or (mode == "special" and (entry.source in ["premium","event"] or State.ECONOMY.ribbon_shop.has(id))) or (mode == "inventory" and owned_ids.has(id) and not id.begins_with("none_") and id != "separates")
  if mode == "online_offers": include = not campaign_offers.offers(entry,online_campaign_data).is_empty()
  if not region.is_empty() and region.collection.has(id): include = true
  if not include or (category_filter >= 0 and entry.cat != category_filter): continue
  if needle != "" and not str(terms.get(id,"")).contains(needle): continue
  result.append(entry)
 return result

func gallery_save_scroll():
 if is_instance_valid(gallery_scroll) and gallery_mode != "":
  gallery_sessions[gallery_mode].offset = gallery_scroll.scroll_vertical
  gallery_sessions[gallery_mode].loaded = gallery_loaded

func gallery_append(amount: int):
 if not is_instance_valid(gallery_grid): return
 var end = mini(gallery_loaded+amount,gallery_results.size())
 var mode = gallery_mode
 for index in range(gallery_loaded,end):
  var entry = gallery_results[index]
  var id = str(entry.id)
  var card = Button.new()
  card.accessibility_name = localizer.text(str(entry.name))
  card.custom_minimum_size = Vector2(325,295)
  card.add_theme_stylebox_override("normal",style(Color("#342443"),Color("#725580")))
  card.add_theme_stylebox_override("hover",style(Color("#67466d"),Color("#f5d5e7")))
  gallery_grid.add_child(card)
  card.pressed.connect(func():
   gallery_save_scroll()
   if mode == "online_offers": online_offer_detail(id)
   else: item_detail(id,mode))
  if entry.file != "":
   var art = picture(thumbnail(entry.file),Vector2(55,8),Vector2(215,205),card,true)
   tint(art,state.item_hue(id))
  elif entry.has("makeup"):
   slot_icon(entry.cat,Vector2(118,35),Vector2(90,100),card)
   for k in range(2):
    var color_data = entry.makeup.lip if k == 0 else entry.makeup.eye
    var swatch = ColorRect.new()
    swatch.color = Color(color_data[0],color_data[1],color_data[2])
    swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
    put(swatch,Vector2(105+k*60,155),Vector2(48,35),card)
  else:
   slot_icon(entry.cat,Vector2(118,35),Vector2(90,135),card)
  var title = label_at(str(entry.name),Vector2(8,216),Vector2(309,35),19,Color("#ffe3ed"),card)
  title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  title.mouse_filter = Control.MOUSE_FILTER_IGNORE
  var status = "Adquirido" if state.owned.has(id) else item_cost(id)
  if mode == "online_offers":
   var offers = campaign_offers.offers(entry,online_campaign_data)
   status = str(offers[0].cost) if not offers.is_empty() else "Indisponível"
  var price = label_at(status,Vector2(8,252),Vector2(309,35),16,Color("#ffe1a0"),card)
  price.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  price.mouse_filter = Control.MOUSE_FILTER_IGNORE
 gallery_loaded = end

func gallery_changed():
 if gallery_busy or not is_instance_valid(gallery_grid): return
 var session = gallery_sessions[gallery_mode]
 session.query = gallery_search.text
 session.category = gallery_filter.selected-1
 session.offset = 0
 session.loaded = GALLERY_BATCH
 gallery_fill(GALLERY_BATCH)

func gallery_fill(amount: int):
 gallery_busy = true
 for child in gallery_grid.get_children():
  gallery_grid.remove_child(child)
  child.queue_free()
 var session = gallery_sessions[gallery_mode]
 gallery_results = gallery_matches(gallery_mode,str(session.query),int(session.category))
 gallery_loaded = 0
 gallery_append(amount)
 if gallery_results.is_empty():
  var empty = Label.new()
  empty.text = localizer.text("ui.no_results")
  gallery_grid.add_child(empty)
 gallery_scroll.scroll_vertical = 0
 gallery_busy = false

func gallery_scrolled(_value: float, source: ScrollContainer):
 if gallery_busy or source != gallery_scroll or not is_instance_valid(source): return
 var bar = source.get_v_scroll_bar()
 if gallery_loaded < gallery_results.size() and bar.value+bar.page >= bar.max_value-400:
  gallery_append(GALLERY_BATCH)

func gallery_view(mode: String):
 detail_origin = mode
 gallery_mode = mode
 if not gallery_sessions.has(mode):
  gallery_sessions[mode] = {"query":"","category":-1,"offset":0,"loaded":GALLERY_BATCH}
 var session = gallery_sessions[mode]
 var titles = {"shop":"MERCADO","workshop":"OFICINA","special":"MERCADOS ESPECIAIS","inventory":"INVENTÁRIO","online_offers":"OFERTAS ONLINE"}
 var region_id = mode.trim_prefix("region:") if mode.begins_with("region:") else ""
 var region = state.region(region_id) if region_id != "" else {}
 begin_view(mode,region.get("name",titles.get(mode,"COLEÇÃO")),"Selecione uma peça para ver a prévia")
 gallery_search = LineEdit.new()
 gallery_search.placeholder_text = localizer.text("Buscar peça")
 gallery_search.accessibility_name = localizer.text("Buscar peça")
 gallery_search.text = str(session.query)
 put(gallery_search,Vector2(20,98),Vector2(430,60))
 gallery_filter = OptionButton.new()
 gallery_filter.add_item(localizer.text("Todas as categorias"))
 for cat in State.CATEGORIES: gallery_filter.add_item(localizer.text(str(cat)))
 gallery_filter.select(int(session.category)+1)
 gallery_filter.accessibility_name = localizer.text("Filtrar categoria")
 put(gallery_filter,Vector2(460,98),Vector2(240,60))
 gallery_scroll = ScrollContainer.new()
 gallery_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 put(gallery_scroll,Vector2(20,170),Vector2(680,965))
 gallery_grid = GridContainer.new()
 gallery_grid.columns = 2
 gallery_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 gallery_grid.add_theme_constant_override("h_separation",12)
 gallery_grid.add_theme_constant_override("v_separation",12)
 gallery_scroll.add_child(gallery_grid)
 gallery_fill(maxi(GALLERY_BATCH,int(session.loaded)))
 gallery_search.text_changed.connect(func(_text): gallery_changed())
 gallery_filter.item_selected.connect(func(_index): gallery_changed())
 var scroll_source = gallery_scroll
 gallery_scroll.get_v_scroll_bar().value_changed.connect(func(v): gallery_scrolled(v,scroll_source))
 gallery_scroll.set_deferred("scroll_vertical",int(session.offset))
 if mode == "online_offers":
  button("Campanha online",Vector2(30,1170),Vector2(660,66),online_campaign)
  return
 if not region.is_empty():
  button("Voltar à região",Vector2(30,1170),Vector2(660,66),func(): region_view(region_id))
  return
 button("Voltar ao mapa",Vector2(30,1170),Vector2(320,66),map_view)
 if mode == "workshop":
  button("Tinturaria",Vector2(365,1170),Vector2(325,66),dye_view)
 else:
  button("Provador",Vector2(365,1170),Vector2(325,66),func(): open_wardrobe(-1))

func item_cost(id: String) -> String:
 var entry = state.item(id)
 if State.RECIPES.has(id): return "Receita de criação"
 if entry.source == "premium": return "%d diamantes" % entry.price
 if entry.source == "event":
  if not state.event_active(str(entry.get("eventId","")),int(Time.get_unix_time_from_system())): return "Evento indisponível · consulte o calendário"
  return "%d pétalas" % entry.price
 return "%d moedas" % entry.price

func confirm_spend(item_name: String, cost: String, action: Callable):
 var prompt = ConfirmationDialog.new()
 prompt.title = localizer.text("Confirmar aquisição")
 prompt.dialog_text = localizer.text(item_name)+"\n"+localizer.text(cost)
 prompt.get_ok_button().text = localizer.text("Confirmar")
 prompt.get_cancel_button().text = localizer.text("Cancelar")
 add_child(prompt)
 prompt.confirmed.connect(func():
  prompt.hide()
  prompt.queue_free()
  action.call())
 prompt.canceled.connect(prompt.queue_free)
 prompt.popup_centered(Vector2i(540,230))

func detail_request(id: String, origin: String):
 var entry = state.item(id)
 if state.owned.has(id) or (State.RECIPES.has(id) and (not State.ECONOMY.blueprints.has(id) or state.blueprints.has(id))):
  detail_action(id,origin)
  return
 var cost = item_cost(id)
 if State.ECONOMY.blueprints.has(id) and not state.blueprints.has(id):
  cost = "%d selos" % int(State.ECONOMY.blueprints[id])
 confirm_spend(str(entry.name),cost,func(): detail_action(id,origin))

func ribbon_request(id: String, origin: String):
 if not State.ECONOMY.ribbon_shop.has(id): return
 var cost = "%d fitas" % int(State.ECONOMY.ribbon_shop[id])
 confirm_spend(str(state.item(id).name),cost,func():
  var ok = state.special_buy(id,"ribbons")
  if ok: persist()
  item_detail(id,origin)
  notify("Troca concluída." if ok else "Fitas insuficientes."))

func item_detail(id: String, origin: String):
 detail_id = id
 detail_origin = origin
 var entry = state.item(id)
 begin_view("detail",entry.name,"Prévia · "+State.CATEGORIES[entry.cat])
 look_stage(Vector2(20,90),Vector2(680,610),state.outfit_with(id))
 label_at(item_cost(id),Vector2(30,710),Vector2(650,50),22,Color("#ffe1a0"))
 if State.RECIPES.has(id):
  var recipe = State.RECIPES[id]
  label_at("Moedas %d/%d · Tecidos %d/%d · Flores %d/%d" % [state.coins,recipe.coins,state.fabric,recipe.fabric,state.flowers,recipe.flowers],Vector2(30,765),Vector2(650,50),20)
  if State.ECONOMY.blueprints.has(id) and not state.blueprints.has(id):
   label_at("Projeto · %d selos" % State.ECONOMY.blueprints[id],Vector2(30,815),Vector2(650,50),20)
 var action = "Vestir" if state.owned.has(id) else ("Criar" if State.RECIPES.has(id) else "Adquirir")
 if State.ECONOMY.blueprints.has(id) and not state.blueprints.has(id) and not state.owned.has(id): action = "Liberar projeto"
 var action_button = button(action,Vector2(30,945),Vector2(660,75),func(): detail_request(id,origin))
 if entry.source == "event" and not state.owned.has(id):
  action_button.disabled = not state.event_active(str(entry.get("eventId","")),int(Time.get_unix_time_from_system()))
 if State.ECONOMY.ribbon_shop.has(id) and not state.owned.has(id):
  button("Trocar por fitas",Vector2(30,1030),Vector2(660,65),func(): ribbon_request(id,origin))
 button("Voltar à coleção",Vector2(30,1170),Vector2(660,66),func(): gallery_view(origin))

func detail_action(id: String, origin: String):
 if state.owned.has(id):
  state.equip(id)
  persist()
  open_wardrobe(-1)
  return
 var ok = false
 var entry = state.item(id)
 if State.RECIPES.has(id):
  if State.ECONOMY.blueprints.has(id) and not state.blueprints.has(id):
   ok = state.unlock_blueprint(id)
  else:
   craft_preview(id,origin)
   return
 elif entry.source == "shop": ok = state.buy(id)
 elif entry.source == "premium": ok = state.special_buy(id,"gems")
 elif entry.source == "event": ok = state.special_buy(id,"petals")
 elif State.ECONOMY.ribbon_shop.has(id): ok = state.special_buy(id,"ribbons")
 if ok: persist()
 item_detail(id,origin)
 notify("Operação concluída." if ok else "Recursos insuficientes.")

func craft_preview(id: String, origin: String):
 detail_id = id
 detail_origin = origin
 var recipe = State.RECIPES[id]
 begin_view("craft_preview","MONTAGEM",str(state.item(id).name))
 look_stage(Vector2(20,90),Vector2(680,485),state.outfit_with(id))
 var requirements = [
  ["Moedas",state.coins,int(recipe.coins)],
  ["Tecidos",state.fabric,int(recipe.fabric)],
  ["Flores",state.flowers,int(recipe.flowers)]]
 var ready = true
 for n in range(requirements.size()):
  var r = requirements[n]
  var enough = int(r[1]) >= int(r[2])
  ready = ready and enough
  label_at(str(r[0])+" · %d/%d" % [r[1],r[2]],Vector2(30,590+n*85),Vector2(640,42),21,Color("#ffe1a0") if enough else Color("#ff9a9a"))
  var progress = ProgressBar.new()
  progress.max_value = maxi(1,int(r[2]))
  progress.value = mini(int(r[1]),int(r[2]))
  progress.show_percentage = false
  put(progress,Vector2(30,633+n*85),Vector2(660,18))
 label_at("Os materiais serão usados ao confirmar.",Vector2(30,865),Vector2(660,60),20)
 button("Confirmar montagem",Vector2(30,955),Vector2(660,75),func():
  var ok = state.craft(id)
  if ok: persist()
  item_detail(id,origin)
  notify("Peça criada." if ok else "Recursos insuficientes.")).disabled = not ready
 button("Voltar à receita",Vector2(30,1170),Vector2(660,66),func(): item_detail(id,origin))

func shop_view():
 gallery_view("shop")

func workshop_view():
 gallery_view("workshop")

func looks_view():
 begin_view("looks","VISUAIS SALVOS","Até 10 combinações")
 var scroll = ScrollContainer.new()
 put(scroll,Vector2(20,100),Vector2(680,1035))
 var grid = GridContainer.new()
 grid.columns = 2
 grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.add_child(grid)
 for i in range(state.looks.size()):
  var index = i
  var card = Button.new()
  card.text = ""
  card.custom_minimum_size = Vector2(330,390)
  grid.add_child(card)
  card.pressed.connect(func(): saved_look_detail(index))
  look_stage(Vector2(8,8),Vector2(314,320),state.looks[i],card)
  var title = label_at("Visual %d" % (i+1),Vector2(10,335),Vector2(310,45),20,Color("#ffe1a0"),card)
  title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  title.mouse_filter = Control.MOUSE_FILTER_IGNORE
 if state.looks.is_empty(): label_at("Salve um visual no provador para vê-lo aqui.",Vector2(30,150),Vector2(650,80),21)
 button("Provador",Vector2(30,1170),Vector2(660,66),wardrobe_view)

func saved_look_detail(index: int):
 if index < 0 or index >= state.looks.size(): return
 begin_view("saved_detail","VISUAL %d" % (index+1),"Combinação salva")
 look_stage(Vector2(20,100),Vector2(680,760),state.looks[index])
 button("Vestir",Vector2(30,880),Vector2(320,70),func():
  if state.load_look(index): persist()
  open_wardrobe(-1))
 button("Excluir",Vector2(370,880),Vector2(320,70),func():
  var confirm = ConfirmationDialog.new()
  confirm.dialog_text = localizer.text("Excluir este visual salvo?")
  add_child(confirm)
  confirm.confirmed.connect(func():
   state.delete_look(index)
   persist()
   looks_view()
   confirm.queue_free())
  confirm.canceled.connect(confirm.queue_free)
  confirm.popup_centered())
 button("Visuais salvos",Vector2(30,1170),Vector2(660,66),looks_view)

func dye_view():
 begin_view("dye","TINTURARIA","Prévia de cores · 15 moedas por cor")
 var choices = []
 for entry in State.CATALOG:
  if entry.cat in [0,1,2,6,7,8] and entry.file != "" and state.owned.has(entry.id): choices.append(entry.id)
 if not choices.has(dye_selected): dye_selected = choices[0] if not choices.is_empty() else ""
 if not choices.is_empty():
  var look = state.outfit_with(dye_selected)
  var hue = float(state.item(dye_selected).get("hue",0))
  if dye_color >= 0: hue += State.DYE_COLORS[dye_color]
  look_stage(Vector2(20,95),Vector2(680,600),look,null,{dye_selected:hue})
  var idx = choices.find(dye_selected)
  button("‹",Vector2(30,710),Vector2(80,65),func():
   dye_selected = choices[posmod(idx-1,choices.size())]
   dye_color = -1
   dye_view())
  var title = label_at(state.item(dye_selected).name,Vector2(115,710),Vector2(490,65),21)
  title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  button("›",Vector2(610,710),Vector2(80,65),func():
   dye_selected = choices[posmod(idx+1,choices.size())]
   dye_color = -1
   dye_view())
  var colors = [Color("#d78c70"),Color("#d3b753"),Color("#65ac65"),Color("#62a9b9"),Color("#687ec1"),Color("#ad70b8")]
  button("Base",Vector2(20,800),Vector2(90,65),func(): dye_color = -1; dye_view())
  for n in range(6):
   var index = n
   var swatch = button("✓" if dye_color == n else "",Vector2(120+n*95,800),Vector2(80,65),func(): dye_color = index; dye_view())
   swatch.add_theme_stylebox_override("normal",style(colors[n],Color("#f5d5e7")))
  var unlocked = dye_color < 0 or state.dyes.get(dye_selected,[]).has(dye_color)
  button("Aplicar cor" if unlocked else "Liberar por 15 moedas",Vector2(30,920),Vector2(660,75),func():
   var ok = state.activate_dye(dye_selected,dye_color) if unlocked else state.dye(dye_selected,dye_color)
   if ok: persist()
   dye_view()
   if not ok: notify("Moedas insuficientes."))
  button("Escolher peça",Vector2(30,1010),Vector2(320,65),dye_select)
  button("Comparar cores",Vector2(370,1010),Vector2(320,65),dye_compare)
 button("Oficina",Vector2(30,1170),Vector2(660,66),workshop_view)

func dye_select():
 begin_view("dye_select","PEÇAS","Selecione uma peça para tingir")
 var list = scroll_list()
 for entry in State.CATALOG:
  if entry.cat not in [0,1,2,6,7,8] or entry.file == "" or not state.owned.has(entry.id): continue
  var id = str(entry.id)
  row(list,entry.name,"Selecionar",func():
   dye_selected = id
   dye_color = -1
   dye_view(),entry.file,state.item_hue(id))
 button("Tinturaria",Vector2(30,1170),Vector2(660,66),dye_view)

func dye_compare():
 begin_view("dye_compare","COMPARAR CORES","Prévia sem alterar a peça")
 var look = state.outfit_with(dye_selected)
 var base_hue = float(state.item(dye_selected).get("hue",0))
 var next_hue = base_hue + (State.DYE_COLORS[dye_color] if dye_color >= 0 else 0.0)
 label_at("Cor base",Vector2(30,115),Vector2(320,50),22)
 label_at("Prévia",Vector2(370,115),Vector2(320,50),22)
 look_stage(Vector2(20,170),Vector2(330,670),look,null,{dye_selected:base_hue})
 look_stage(Vector2(370,170),Vector2(330,670),look,null,{dye_selected:next_hue})
 button("Voltar à tinturaria",Vector2(30,1170),Vector2(660,66),dye_view)

func inventory_view():
 gallery_view("inventory")

func set_preview(i: int) -> Array:
 var look = state.equipped.duplicate()
 for id in State.SETS[i].items:
  look = state.outfit_with(id,look)
 return look

func sets_view():
 begin_view("sets","CONJUNTOS","Combinações sugeridas de Lúmen")
 var scroll = ScrollContainer.new()
 put(scroll,Vector2(20,100),Vector2(680,1035))
 var grid = GridContainer.new()
 grid.columns = 2
 grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 scroll.add_child(grid)
 for i in range(State.SETS.size()):
  var index = i
  var card = Button.new()
  card.custom_minimum_size = Vector2(330,390)
  grid.add_child(card)
  card.pressed.connect(func(): set_detail(index))
  look_stage(Vector2(8,8),Vector2(314,310),set_preview(i),card)
  var title = label_at(State.SETS[i].name,Vector2(8,323),Vector2(314,60),18,Color("#ffe1a0"),card)
  title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  title.mouse_filter = Control.MOUSE_FILTER_IGNORE
 footer()

func set_detail(i: int):
 var data = State.SETS[i]
 var missing = []
 for id in data.items:
  if not state.owned.has(id): missing.append(state.item(id).name)
 begin_view("set_detail",data.name,"Prévia do conjunto")
 look_stage(Vector2(20,100),Vector2(680,720),set_preview(i))
 var desc = label_at("Completo" if missing.is_empty() else "Faltam: "+", ".join(missing),Vector2(30,825),Vector2(660,105),20)
 desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 button("Vestir conjunto",Vector2(30,950),Vector2(660,70),func():
  for id in data.items: state.equip(id)
  persist()
  open_wardrobe(-1)).disabled = not missing.is_empty()
 button("Conjuntos",Vector2(30,1170),Vector2(660,66),sets_view)

func gather(kind: String):
 state.update_energy(int(Time.get_unix_time_from_system()))
 var ok = state.gather(kind)
 if ok: persist()
 location_view("garden")
 notify(("Flor coletada." if kind == "flowers" else "Tecido coletado.") if ok else "Energia insuficiente.")

func sync_online():
 var id = str(play_store.wallet.get("accountId",""))
 if id != online_loadout.account:
  online_loadout.clear()
  online_campaign_data = {}
  online_gather_requests = gather_pending.read(id) if not id.is_empty() else {}
 if screen == "online": online_view()

func set_online_inventory(data: Dictionary) -> bool:
 return online_loadout.update(str(play_store.wallet.get("accountId","")),data.get("owned",[]),state.equipped,data.get("loadout"),int(data.get("loadoutRevision",0)),data.get("separateMemory"))


func connect_online():
 begin_view("connect","CONTA ONLINE","Conexão com o servidor de compras")
 var url = LineEdit.new()
 url.placeholder_text = localizer.text("https://servidor.exemplo")
 put(url,Vector2(30,160),Vector2(660,70))
 var credential = LineEdit.new()
 credential.placeholder_text = localizer.text("Credencial da conta")
 credential.secret = true
 put(credential,Vector2(30,250),Vector2(660,70))
 button("Conectar",Vector2(30,350),Vector2(660,70),func():
  var address = url.text.strip_edges()
  var key = credential.text.strip_edges()
  if await play_store.configure(address,key): online_view())
 button("Criar conta",Vector2(30,450),Vector2(660,70),func(): account_setup(url.text.strip_edges(),false))
 button("Recuperar conta",Vector2(30,530),Vector2(660,70),func(): account_setup(url.text.strip_edges(),true))
 if account_vault.exists():
  button("Desbloquear conta salva",Vector2(30,610),Vector2(660,70),vault_unlock)
 button("Voltar",Vector2(30,1170),Vector2(660,66),economy_view)

func vault_work(work: Callable):
 if vault_thread != null: return null
 vault_thread = Thread.new()
 if vault_thread.start(work) != OK:
  vault_thread = null
  return null
 while vault_thread.is_alive(): await get_tree().process_frame
 var result = vault_thread.wait_to_finish()
 vault_thread = null
 return result

func vault_unlock():
 begin_view("vault_unlock","DESBLOQUEAR CONTA","Digite a senha do acesso salvo neste aparelho.")
 var password = LineEdit.new()
 password.secret = true
 password.placeholder_text = localizer.text("Senha")
 put(password,Vector2(30,200),Vector2(660,70))
 var submit = button("Desbloquear",Vector2(30,300),Vector2(660,70),func():
  if vault_thread != null: return
  var secret = password.text
  password.clear()
  var record = account_vault.read_record()
  var progress = label_at("Protegendo acesso…",Vector2(30,390),Vector2(660,60),20)
  var data = await vault_work(func(): return account_vault.unseal(record,secret))
  if is_instance_valid(progress): progress.queue_free()
  if screen != "vault_unlock": return
  if not data is Dictionary or data.is_empty():
   notify("Senha incorreta ou acesso salvo inválido.")
   return
  if await play_store.configure(str(data.address),str(data.token)):
   if screen == "vault_unlock": online_view()
  elif screen == "vault_unlock": notify("Não foi possível conectar à conta salva."))
 password.text_submitted.connect(func(_text): submit.pressed.emit())
 button("Voltar",Vector2(30,1170),Vector2(660,66),connect_online)

func vault_settings():
 begin_view("vault_settings","ACESSO SALVO","Proteja o acesso com uma senha de pelo menos 12 caracteres.")
 if play_store.wallet.is_empty():
  button("Conectar",Vector2(30,200),Vector2(660,70),connect_online)
 else:
  var password = LineEdit.new()
  password.secret = true
  password.placeholder_text = localizer.text("Senha")
  put(password,Vector2(30,210),Vector2(660,70))
  var repeat = LineEdit.new()
  repeat.secret = true
  repeat.placeholder_text = localizer.text("Confirmar senha")
  put(repeat,Vector2(30,300),Vector2(660,70))
  button("Salvar acesso protegido",Vector2(30,400),Vector2(660,70),func():
   if vault_thread != null: return
   var secret = password.text
   if secret.length() < 12 or secret != repeat.text:
    notify("Use uma senha de pelo menos 12 caracteres e confirme a senha.")
    return
   var address = play_store.endpoint
   var token = play_store.token
   password.clear()
   repeat.clear()
   var progress = label_at("Protegendo acesso…",Vector2(30,480),Vector2(660,50),20)
   var record = await vault_work(func(): return account_vault.seal(address,token,secret))
   if is_instance_valid(progress): progress.queue_free()
   if address != play_store.endpoint or token != play_store.token: return
   if screen != "vault_settings": return
   if record is Dictionary and account_vault.write_record(record): notify("Acesso protegido salvo.")
   else: notify("Não foi possível salvar o acesso."))
 if account_vault.exists():
  button("Remover acesso salvo",Vector2(30,510),Vector2(660,70),func():
   if account_vault.erase():
    vault_settings()
    notify("Acesso salvo removido.")
   else: notify("Não foi possível remover o acesso salvo."))
 button("Voltar",Vector2(30,1170),Vector2(660,66),online_view)

func account_setup(url: String, recovering: bool):
 if not url.begins_with("https://"):
  notify("Informe a URL HTTPS do servidor.")
  return
 begin_view("account_setup","RECUPERAR CONTA" if recovering else "CRIAR CONTA","Conta online")
 var code = LineEdit.new()
 code.secret = true
 code.placeholder_text = localizer.text("Código de recuperação")
 put(code,Vector2(30,180),Vector2(660,70))
 code.visible = recovering
 if not recovering:
  label_at("Guarde o código de recuperação em local seguro após criar a conta.",Vector2(30,180),Vector2(660,110),22).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 var submit = button("Recuperar" if recovering else "Criar conta",Vector2(30,330),Vector2(660,70),func():
  if recovering and code.text.strip_edges().is_empty():
   notify("Informe o código de recuperação.")
   return
  if account_busy: return
  account_busy = true
  var result = await play_store.account_request(url,code.text.strip_edges() if recovering else "")
  account_busy = false
  if result.is_empty():
   if screen == "account_setup": notify("Operação indisponível ou código inválido.")
   return
  account_recovery_display(str(result.recovery))
  await play_store.configure(url,str(result.token)))
 button("Voltar",Vector2(30,1170),Vector2(660,66),connect_online)

func account_recovery_display(recovery: String):
 begin_view("account_code","CÓDIGO DE RECUPERAÇÃO","Guarde este código em local seguro")
 var field = LineEdit.new()
 field.text = recovery
 field.editable = false
 put(field,Vector2(30,220),Vector2(660,70))
 label_at("O código anterior deixa de funcionar após a recuperação.",Vector2(30,310),Vector2(660,95),20).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 button("Copiar código",Vector2(30,430),Vector2(660,70),func():
  DisplayServer.clipboard_set(recovery)
  notify("Código copiado."))
 button("Continuar",Vector2(30,1170),Vector2(660,66),online_view)

func online_view():
 begin_view("online","LOJA ONLINE","Compras verificadas pelo servidor")
 var list = scroll_list()
 if play_store.wallet.is_empty():
  row(list,"Conecte sua conta para acessar compras.","Conectar",connect_online)
 else:
  row(list,"Saldo online · %d diamantes" % int(play_store.wallet.get("balance",0)),"Atualizar",func():
   await play_store.refresh()
   online_view())
  var debt = int(play_store.wallet.get("debt",0))
  if debt > 0:
   row(list,"Estorno pendente · %d diamantes. Novos créditos compensam este valor." % debt)
  for sku in play_store.prices:
   var offer = play_store.prices[sku]
   if debt == 0:
    row(list,str(sku)+" · "+str(offer.get("formatted_price","")),"Comprar",func(): play_store.purchase(sku))
  if play_store.prices.is_empty(): row(list,"Google Play indisponível neste dispositivo ou build.")
  row(list,"Inventário da conta","Provador",online_campaign)
  var prices = play_store.wallet.get("storePrices",{})
  for entry in State.CATALOG:
   if entry.source != "online": continue
   var id = entry.id
   var cost = int(prices.get(id,-1))
   var status = "Adquirido" if play_store.wallet.get("items",[]).has(id) else ("%d diamantes online" % cost if cost >= 0 else "Preço indisponível")
   row(list,localizer.text(str(entry.name))+" · "+localizer.text(status),"Prévia",func(): online_item_detail(id),entry.file,float(entry.hue))
 button("Acesso salvo",Vector2(30,1090),Vector2(660,66),vault_settings)
 button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)

func online_item_detail(id: String):
 var entry = state.item(id)
 if entry.is_empty() or entry.source != "online": return
 begin_view("online_item","LOJA ONLINE",str(entry.name))
 look_stage(Vector2(20,90),Vector2(680,690),state.outfit_with(id),null,{}, {},true)
 var wallet = play_store.wallet
 var cost = int(wallet.get("storePrices",{}).get(id,-1))
 var owned = wallet.get("items",[]).has(id)
 label_at("Saldo online · %d diamantes" % int(wallet.get("balance",0)),Vector2(30,790),Vector2(660,55),22)
 label_at("Adquirido" if owned else ("%d diamantes online" % cost if cost >= 0 else "Preço indisponível"),Vector2(30,850),Vector2(660,55),22,Color("#ffe1a0"))
 if not owned and cost >= 0:
  button("Comprar",Vector2(30,945),Vector2(660,75),func():
   var account = str(play_store.wallet.get("accountId",""))
   confirm_spend(str(entry.name),"%d diamantes online" % cost,func():
    if account != str(play_store.wallet.get("accountId","")): return
    await play_store.buy_item(id)
    if screen == "online_item": online_item_detail(id)))
 button("Voltar à coleção",Vector2(30,1170),Vector2(660,66),online_view)

func economy_view():
 begin_view("economy","ECONOMIA","Carteira e atividades")
 var list = scroll_list()
 row(list,"%d diamantes · %d selos\n%d fitas · %d pétalas" % [state.gems,state.seals,state.ribbons,state.petals])
 row(list,"Arena de estilo\n5 tentativas por dia","Abrir",arena_view)
 row(list,"Campanha online · inventário verificado","Abrir",online_campaign)
 row(list,"Progresso na nuvem","Abrir",cloud_view)
 row(list,"Competição online","Abrir",competition_view)
 row(list,"Mercados especiais","Abrir",special_view)
 row(list,"Eventos · calendário","Abrir",events_view)
 row(list,"Loja online · Google Play","Abrir",online_view)
 row(list,"Recompensas e missão diária","Abrir",daily_view)
 row(list,"Oficina de criação","Abrir",workshop_view)
 row(list,"Associação · cooperação online","Abrir",association_open)
 row(list,"Casa personalizável · estúdio privado","Abrir",home_open)
 row(list,"História · capítulos e progresso","Abrir",chapters_view)
 footer()

func chapters_view():
 begin_view("chapters","HISTÓRIA","%d / %d provas concluídas" % [state.cleared.size(),State.MISSIONS.size()])
 var list = scroll_list()
 for i in range(State.MISSIONS.size()):
  var n = i
  var m = State.MISSIONS[i]
  var status = "Concluído" if state.cleared.has(i) else ("Disponível" if state.available_mission(i) else "Bloqueado")
  row(list,"%02d · %s\n%s" % [i+1,m.name,status],"Ler" if state.available_mission(i) else "",func(): story_page = 0; story_view(n))
 button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)

func home_adjust(delta: Vector2):
 home_show_preview = true
 home_draft_position = HomeLayout.constrain(home_slot,home_draft_position+delta)
 home_open()

func home_drag_input(event: InputEvent):
 if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != -1:
  home_dragging = event.pressed and is_instance_valid(home_drag_sprite)
  home_last_pointer = event.position
  if not event.pressed and is_instance_valid(home_drag_sprite) and home_show_preview: home_open()
 elif event is InputEventScreenTouch:
  home_dragging = event.pressed and is_instance_valid(home_drag_sprite)
  home_last_pointer = event.position
  if not event.pressed and is_instance_valid(home_drag_sprite) and home_show_preview: home_open()
 elif home_dragging and (event is InputEventMouseMotion or event is InputEventScreenDrag):
  var delta: Vector2 = event.position-home_last_pointer
  home_last_pointer = event.position
  home_show_preview = true
  home_draft_position = HomeLayout.constrain(home_slot,home_draft_position+delta/Vector2(680,770))
  var box = HomeLayout.rect(home_slot,home_draft_position,Rect2(20,100,680,770))
  home_drag_sprite.position = box.position

func home_open():
 if screen != "home" or home_draft_slot != home_slot:
  home_draft_slot = home_slot
  home_draft_position = state.home_position(home_slot)
  home_dragging = false
 if home_preview == "":
  for entry in State.HOME:
   if entry.slot == home_slot:
    home_preview = str(state.home_layout.get(home_slot,entry.id))
    break
 begin_view("home","CASA","Estúdio privado · arraste ou use as setas")
 var bg = picture("res://art/world/private-atelier.webp",Vector2(20,100),Vector2(680,770))
 bg.stretch_mode = TextureRect.STRETCH_SCALE
 home_drag_sprite = null
 for slot in ["floor","wall","table"]:
  var id = home_preview if home_show_preview and home_slot == slot and home_preview != "" else str(state.home_layout.get(slot,""))
  var entry = state.home_item(id)
  if entry.is_empty(): continue
  var center = home_draft_position if home_slot == slot else state.home_position(slot)
  var box = HomeLayout.rect(slot,center,Rect2(20,100,680,770))
  var sprite = picture("res://"+str(entry.art),box.position,box.size)
  if slot == home_slot: home_drag_sprite = sprite
 var surface = Control.new()
 put(surface,Vector2(20,100),Vector2(680,770))
 surface.mouse_filter = Control.MOUSE_FILTER_STOP
 surface.gui_input.connect(home_drag_input)
 var slots = ["wall","table","floor"]
 for n in range(3):
  var slot = slots[n]
  var names = ["Parede","Mesa","Piso"]
  var b = button(names[n],Vector2(20+n*227,880),Vector2(210,55),func():
   home_slot = slot
   home_show_preview = true
   home_preview = ""
   home_open())
  if slot == home_slot: b.add_theme_stylebox_override("normal",style(Color("#e7c8da"),Color("#996787")))
 var choices = []
 for entry in State.HOME:
  if entry.slot == home_slot: choices.append(entry.id)
 if not choices.has(home_preview): home_preview = str(state.home_layout.get(home_slot,choices[0]))
 var idx = choices.find(home_preview)
 button("‹",Vector2(20,945),Vector2(75,65),func():
  home_show_preview = true
  home_preview = choices[posmod(idx-1,choices.size())]
  home_open())
 var selected = state.home_item(home_preview)
 var caption = label_at(str(selected.name),Vector2(100,945),Vector2(520,65),22)
 caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 button("›",Vector2(625,945),Vector2(75,65),func():
  home_show_preview = true
  home_preview = choices[(idx+1)%choices.size()]
  home_open())
 button("Colocar" if state.home_owned.has(home_preview) else "Comprar · %d moedas" % selected.price,Vector2(20,1020),Vector2(440,65),func():
  var ok = state.home_apply(home_preview)
  if ok:
   state.home_move(home_slot,home_draft_position)
   home_show_preview = false
   persist()
  home_open()
  if not ok: notify("Moedas insuficientes."))
 button("Retirar",Vector2(470,1020),Vector2(230,65),func():
  state.home_remove(home_slot)
  home_show_preview = false
  home_draft_slot = ""
  persist()
  home_open())
 for n in range(4):
  var deltas = [Vector2(-0.02,0),Vector2(0,-0.02),Vector2(0,0.02),Vector2(0.02,0)]
  var arrows = ["←","↑","↓","→"]
  var names = ["Mover à esquerda","Mover para cima","Mover para baixo","Mover à direita"]
  var arrow = button(arrows[n],Vector2(20+n*137,1095),Vector2(125,55),func(): home_adjust(deltas[n]))
  arrow.accessibility_name = localizer.text(names[n])
 button("Centralizar",Vector2(568,1095),Vector2(132,55),func():
  home_show_preview = true
  home_draft_position = HomeLayout.default_position(home_slot)
  home_open())
 button("Economia",Vector2(20,1170),Vector2(680,66),economy_view)

func association_open():
 begin_view("association","ASSOCIAÇÃO","Cooperação online · progresso semanal")
 label_at("Carregando associação…",Vector2(30,150),Vector2(640,70),22)
 var result = await play_store.request_api("/api/association")
 if screen != "association": return
 if result.is_empty():
  begin_view("association","ASSOCIAÇÃO","Conexão necessária")
  label_at("Conecte sua conta para participar.",Vector2(30,150),Vector2(640,70),22)
  button("Conectar",Vector2(30,250),Vector2(660,70),connect_online)
  button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)
  return
 association_data = result
 association_render()

func association_render():
 begin_view("association","ASSOCIAÇÃO","Cooperação online · progresso semanal")
 if not association_data.get("member",false):
  var input = LineEdit.new()
  input.placeholder_text = localizer.text("Nome da associação")
  input.max_length = 24
  put(input,Vector2(30,170),Vector2(660,70))
  button("Criar associação",Vector2(30,255),Vector2(660,70),func(): association_change("create",input.text))
  var invite = LineEdit.new()
  invite.placeholder_text = localizer.text("Código de convite")
  invite.max_length = 16
  put(invite,Vector2(30,390),Vector2(660,70))
  button("Entrar",Vector2(30,475),Vector2(660,70),func(): association_change("join",invite.text))
 else:
  label_at(str(association_data.name),Vector2(30,110),Vector2(660,60),28,Color("#ffe1a0"))
  label_at("Vitórias · %d/%d · %d participantes" % [association_data.progress,association_data.goal,association_data.contributors],Vector2(30,175),Vector2(660,55),21)
  var bar = ProgressBar.new()
  bar.max_value = association_data.goal
  bar.value = mini(int(association_data.progress),int(association_data.goal))
  bar.show_percentage = false
  put(bar,Vector2(30,235),Vector2(660,24))
  if association_data.get("leader",false):
   button("Copiar convite",Vector2(30,280),Vector2(390,65),func():
    DisplayServer.clipboard_set(str(association_data.invite))
    notify("Convite copiado."))
   button("Renovar",Vector2(430,280),Vector2(260,65),func(): association_change("rotate",""))
  var scroll = ScrollContainer.new()
  put(scroll,Vector2(30,365),Vector2(660,620))
  var list = VBoxContainer.new()
  list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
  scroll.add_child(list)
  for member in association_data.members:
   row(list,str(member.name)+(" · líder" if member.leader else "")+(" · você" if member.you else ""))
  button("Resgatar recompensa · 3 fitas",Vector2(30,995),Vector2(660,65),func(): association_change("claim","")).disabled = not association_data.canClaim
  button("Sair da associação",Vector2(30,1070),Vector2(660,65),func():
   var confirm = ConfirmationDialog.new()
   confirm.dialog_text = localizer.text("Sair da associação?")
   add_child(confirm)
   confirm.confirmed.connect(func(): association_change("leave",""))
   confirm.canceled.connect(confirm.queue_free)
   confirm.confirmed.connect(confirm.queue_free)
   confirm.popup_centered())
 button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)

func association_change(action: String, value: String):
 var result = await play_store.request_api("/api/association",{"action":action,"value":value})
 if screen != "association": return
 if result.is_empty():
  notify("Operação recusada. Confira o nome, convite e a conexão.")
 else:
  association_data = result
  association_render()

func online_campaign():
 begin_view("online_campaign","CAMPANHA ONLINE","Progresso verificado pelo servidor")
 if play_store.wallet.is_empty():
  button("Conectar conta",Vector2(30,180),Vector2(660,75),connect_online)
  button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)
  return
 var account = str(play_store.wallet.get("accountId",""))
 var data = await play_store.request_api("/api/campaign")
 if screen != "online_campaign" or account != str(play_store.wallet.get("accountId","")): return
 online_campaign_data = data
 var list = scroll_list()
 if data.is_empty(): row(list,"Servidor indisponível.","Tentar",online_campaign)
 else:
  row(list,"%d moedas · %d energia · %d tecidos · %d flores" % [int(data.coins),int(data.energy),int(data.fabric),int(data.flowers)])
  if not set_online_inventory(data):
   row(list,"Inventário online indisponível.")
   return
  row(list,"Peças desta conta no provador online.","Provador",func(): open_wardrobe(-1,"online_campaign"))
  row(list,"%d diamantes · %d selos · %d fitas · %d pétalas" % [int(data.gems),int(data.seals),int(data.ribbons),int(data.petals)])
  row(list,"Coleta · materiais online","Abrir",online_gather_view)
  var pending = gather_pending.read_attempts(account)
  if not pending.is_empty():
   row(list,"Tentativas pendentes · %d" % pending.size(),"Recuperar",online_pending_view)
  if data.dailyAvailable:
   row(list,"Presente diário · 20 moedas","Resgatar",func(): online_reward("daily"))
  for event_id in data.get("eventChallenges",{}):
   var challenge = data.eventChallenges[event_id]
   var id = str(event_id)
   row(list,str(State.EVENTS[id].name)+" · %d/2 vitórias distintas" % int(challenge.wins),"Resgatar" if challenge.wins >= 2 and not challenge.claimed else "",func(): online_reward("event",id))
  row(list,"Tinturaria online · moedas verificadas","Abrir",online_dye_open)
  row(list,"Arena · %d tentativas restantes" % int(data.arenaRemaining),"Abrir",online_arena)
  row(list,"Missões disponíveis")
  for i in range(State.MISSIONS.size()):
   var id = State.MISSION_IDS[i]
   var gates = State.MISSIONS[i].get("requires",State.MISSION_GATES.get(id,[]))
   var unlocked = gates.all(func(g): return data.cleared.has(g))
   if not unlocked: continue
   var mission_id = id
   row(list,State.MISSIONS[i].name+(" · concluída" if data.cleared.has(id) else ""),"Jogar",func(): online_mission(mission_id))
  row(list,"Peças para adquirir","Ver coleção",func(): gallery_view("online_offers"))

 button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)

func competition_hues(colors: Variant) -> Dictionary:
 var hues = {}
 if not colors is Dictionary: return hues
 for id in colors:
  var entry = state.item(str(id))
  var color = int(colors[id])
  if not entry.is_empty() and color >= 0 and color < State.DYE_COLORS.size():
   hues[id] = float(entry.get("hue",0))+State.DYE_COLORS[color]
 return hues

func online_dye_open():
 begin_view("online_dye","TINTURARIA ONLINE","Consultando inventário")
 var data = await play_store.request_api("/api/campaign")
 if screen != "online_dye": return
 if not set_online_inventory(data): data = {}
 online_campaign_data = data
 online_dye_data = data
 online_dye_render()

func online_dye_render():
 begin_view("online_dye","TINTURARIA ONLINE","15 moedas online por cor nova")
 if online_dye_data.is_empty():
  label_at("Servidor indisponível.",Vector2(30,160),Vector2(660,70),22)
  button("Tentar novamente",Vector2(30,250),Vector2(660,70),online_dye_open)
  button("Campanha",Vector2(30,1170),Vector2(660,66),online_campaign)
  return
 var choices = []
 for entry in State.CATALOG:
  if entry.cat in [0,1,2,6,7,8] and entry.file != "" and online_dye_data.owned.has(entry.id): choices.append(entry.id)
 if choices.is_empty(): return
 if not choices.has(online_dye_id):
  online_dye_id = choices[0]
  online_dye_color = int(online_dye_data.get("activeDyes",{}).get(online_dye_id,-1))
 var hues = competition_hues(online_dye_data.get("activeDyes",{}))
 var base = float(state.item(online_dye_id).get("hue",0))
 hues[online_dye_id] = base + (State.DYE_COLORS[online_dye_color] if online_dye_color >= 0 else 0.0)
 look_stage(Vector2(20,90),Vector2(680,550),state.outfit_with(online_dye_id,online_loadout.look),null,hues,{},true)
 var index = choices.find(online_dye_id)
 button("‹",Vector2(30,650),Vector2(75,60),func():
  online_dye_id = choices[posmod(index-1,choices.size())]
  online_dye_color = int(online_dye_data.get("activeDyes",{}).get(online_dye_id,-1))
  online_dye_render())
 var title = label_at(str(state.item(online_dye_id).name),Vector2(110,650),Vector2(500,60),22,Color("#ffe1a0"))
 title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 button("›",Vector2(615,650),Vector2(75,60),func():
  online_dye_id = choices[(index+1)%choices.size()]
  online_dye_color = int(online_dye_data.get("activeDyes",{}).get(online_dye_id,-1))
  online_dye_render())
 button("Base" + (" ✓" if online_dye_color < 0 else ""),Vector2(20,730),Vector2(90,65),func(): online_dye_color = -1; online_dye_render())
 var colors = [Color("#d78c70"),Color("#d3b753"),Color("#65ac65"),Color("#62a9b9"),Color("#687ec1"),Color("#ad70b8")]
 for n in range(6):
  var color_index = n
  var b = button("✓" if online_dye_color == n else "",Vector2(120+n*95,730),Vector2(80,65),func():
   online_dye_color = color_index
   online_dye_render())
  b.add_theme_stylebox_override("normal",style(colors[n],Color("#f5d5e7")))
  b.accessibility_name = "Cor %d" % (n+1)
 var unlocked = online_dye_color < 0 or online_dye_data.get("dyes",{}).get(online_dye_id,[]).any(func(c): return int(c) == online_dye_color)
 label_at("%d moedas online" % int(online_dye_data.coins),Vector2(30,815),Vector2(660,55),20)
 button("Aplicar" if unlocked else "Liberar · 15 moedas",Vector2(30,880),Vector2(660,75),online_dye_apply).disabled = online_dye_busy
 button("Escolher peça",Vector2(30,970),Vector2(320,65),online_dye_select)
 button("Comparar",Vector2(370,970),Vector2(320,65),online_dye_compare)
 button("Campanha online",Vector2(30,1170),Vector2(660,66),online_campaign)

func online_dye_select():
 begin_view("online_dye_select","PEÇAS ONLINE","Inventário verificado")
 var list = scroll_list()
 for entry in State.CATALOG:
  if entry.cat not in [0,1,2,6,7,8] or entry.file == "" or not online_dye_data.owned.has(entry.id): continue
  var id = str(entry.id)
  row(list,entry.name,"Selecionar",func():
   online_dye_id = id
   online_dye_color = int(online_dye_data.get("activeDyes",{}).get(id,-1))
   online_dye_render(),entry.file)
 button("Tinturaria",Vector2(30,1170),Vector2(660,66),online_dye_render)

func online_dye_compare():
 begin_view("online_dye_compare","COMPARAR","Prévia online sem consumo")
 var look = state.outfit_with(online_dye_id,online_loadout.look)
 var base = float(state.item(online_dye_id).get("hue",0))
 var colors = competition_hues(online_dye_data.get("activeDyes",{}))
 var original = colors.duplicate()
 original[online_dye_id] = base
 colors[online_dye_id] = base+(State.DYE_COLORS[online_dye_color] if online_dye_color >= 0 else 0.0)
 label_at("Base",Vector2(30,115),Vector2(320,50),22)
 label_at("Prévia",Vector2(370,115),Vector2(320,50),22)
 look_stage(Vector2(20,170),Vector2(330,670),look,null,original,{},true)
 look_stage(Vector2(370,170),Vector2(330,670),look,null,colors,{},true)
 button("Tinturaria",Vector2(30,1170),Vector2(660,66),online_dye_render)

func online_dye_apply():
 if online_dye_busy: return
 online_dye_busy = true
 var result = await play_store.request_api("/api/campaign/dye",{"item":online_dye_id,"color":online_dye_color})
 online_dye_busy = false
 if screen != "online_dye": return
 if not result.is_empty(): online_dye_data = result
 online_dye_render()
 notify("Cor online aplicada." if not result.is_empty() else "Operação recusada. Confira o saldo e a peça.")

func online_gather_view():
 begin_view("online_gather","COLETA","Materiais da campanha online")
 if online_campaign_data.is_empty():
  button("Campanha online",Vector2(30,1170),Vector2(660,66),online_campaign)
  return
 var data = online_campaign_data
 label_at("%d energia · %d tecidos · %d flores" % [int(data.energy),int(data.fabric),int(data.flowers)],Vector2(30,130),Vector2(660,70),22,Color("#ffe1a0"))
 for n in range(2):
  var kind = "flowers" if n == 0 else "fabric"
  var b = button("Coletar flores · 2 energia" if n == 0 else "Coletar tecido · 2 energia",Vector2(30,240+n*90),Vector2(660,75),func(): online_gather(kind))
  b.disabled = online_gather_busy or int(data.energy) < 2
 button("Atualizar",Vector2(30,430),Vector2(660,70),online_gather_refresh).disabled = online_gather_busy
 button("Campanha online",Vector2(30,1170),Vector2(660,66),online_campaign)

func online_gather_refresh():
 if online_gather_busy: return
 online_gather_busy = true
 var account = str(play_store.wallet.get("accountId",""))
 var result = await play_store.request_api("/api/campaign")
 online_gather_busy = false
 if screen != "online_gather" or account != str(play_store.wallet.get("accountId","")): return
 if not result.is_empty(): online_campaign_data = result
 else: notify("Operação recusada. Confira recursos e conexão.")
 online_gather_view()

func online_gather(kind: String):
 if online_gather_busy or kind not in ["flowers","fabric"]: return
 online_gather_busy = true
 var account = str(play_store.wallet.get("accountId",""))
 if not online_gather_requests.has(kind):
  var new_id = Crypto.new().generate_random_bytes(16).hex_encode()
  if not gather_pending.write(account,kind,new_id):
   online_gather_busy = false
   notify("Não foi possível salvar a solicitação. Tente novamente.")
   return
  online_gather_requests[kind] = new_id
 var request_id = str(online_gather_requests[kind])
 var result = await play_store.request_api("/api/campaign/reward",{"action":"gather","item":kind,"currency":"","requestId":request_id})
 online_gather_busy = false
 if account != str(play_store.wallet.get("accountId","")): return
 if not result.is_empty() and online_gather_requests.get(kind) == request_id:
  if gather_pending.write(account,kind,""): online_gather_requests.erase(kind)
 if screen != "online_gather": return
 if result.is_empty():
  notify("Operação recusada. Confira recursos e conexão.")
 else:
  online_campaign_data = result
 online_gather_view()

func online_offer_detail(id: String):
 var entry = state.item(id)
 if entry.is_empty() or online_campaign_data.is_empty(): return
 begin_view("online_offer","OFERTA ONLINE",str(entry.name))
 var preview = state.outfit_with(id,online_loadout.look,online_loadout.separate_memory,online_loadout.owned)
 look_stage(Vector2(20,90),Vector2(680,650),preview,null,competition_hues(online_campaign_data.get("activeDyes",{})),competition_local_makeup(),true)
 var offers = campaign_offers.offers(entry,online_campaign_data)
 for n in range(offers.size()):
  var offer = offers[n]
  label_at(str(offer.cost),Vector2(30,745+n*155),Vector2(660,45),20,Color("#ffe1a0"))
  var b = button("Liberar projeto" if offer.action == "blueprint" else "Confirmar aquisição",Vector2(30,795+n*155),Vector2(660,65),func(): online_offer_confirm(id,offer))
  b.disabled = not offer.ready or online_offer_busy
 if offers.is_empty(): label_at("Indisponível",Vector2(30,760),Vector2(660,60),22)
 button("Voltar à coleção",Vector2(30,1170),Vector2(660,66),func(): gallery_view("online_offers"))

func online_offer_confirm(id: String, offer: Dictionary):
 if online_offer_busy: return
 var account = str(play_store.wallet.get("accountId",""))
 confirm_spend(str(state.item(id).name),str(offer.cost),func():
  if online_offer_busy or account.is_empty() or account != str(play_store.wallet.get("accountId","")): return
  online_offer_busy = true
  var result: Dictionary
  if offer.action == "acquire":
   result = await play_store.request_api("/api/campaign/acquire",{"item":id})
  else:
   result = await play_store.request_api("/api/campaign/reward",{"action":offer.action,"item":id,"currency":offer.currency})
  online_offer_busy = false
  if account != str(play_store.wallet.get("accountId","")): return
  if not result.is_empty(): online_campaign_data = result
  if screen == "online_offer":
   online_offer_detail(id)
   notify("Operação concluída." if not result.is_empty() else "Aquisição recusada. Confira seus recursos."))

func online_reward(action: String, item_id: String = "", currency: String = ""):
 var result = await play_store.request_api("/api/campaign/reward",{"action":action,"item":item_id,"currency":currency})
 if screen != "online_campaign": return
 online_campaign()
 notify("Recompensa atualizada." if not result.is_empty() else "Operação recusada. Confira recursos e período do evento.")

func online_arena():
 begin_view("online_arena","ARENA ONLINE","Escolha um tema para o visual atual")
 var list = scroll_list()
 for i in range(State.MISSIONS.size()):
  var n = i
  row(list,State.MISSIONS[i].name,"Ver duelo",func(): arena_preview(n,true))
 button("Campanha online",Vector2(30,1170),Vector2(660,66),online_campaign)

func online_pending_view():
 begin_view("online_pending","TENTATIVAS PENDENTES","Recupere uma prova ou duelo interrompido")
 var account = str(play_store.wallet.get("accountId",""))
 var list = scroll_list()
 var pending = gather_pending.read_attempts(account)
 if pending.is_empty(): row(list,"Nenhuma tentativa pendente.")
 for record in pending:
  var mission = str(record.body.get("mission",""))
  var kind = "Duelo" if record.path == "/api/campaign/arena" else "Prova"
  row(list,kind+" · "+mission,"Retomar",func(): online_pending_resume(record))
 button("Campanha online",Vector2(30,1170),Vector2(660,66),online_campaign)

func online_pending_resume(record: Dictionary):
 if online_attempt_busy: return
 var path = str(record.path)
 if path not in ["/api/campaign/play","/api/campaign/arena"]: return
 var account = str(play_store.wallet.get("accountId",""))
 var result = await online_attempt_request(path,record.body)
 if account != str(play_store.wallet.get("accountId","")) or screen != "online_pending": return
 if result.is_empty():
  notify("Não foi possível recuperar a tentativa.")
  return
 online_campaign_data = result.state
 set_online_inventory(result.state)
 var mission = str(record.body.mission)
 var arena = path == "/api/campaign/arena"
 last_result = {"points":int(result.points),"mission":State.MISSION_IDS.find(mission),"look":record.body.look,
  "online_campaign":not arena,"online_arena":arena,"arena":arena,"breakdown":result.get("breakdown",[]),
  "text":"Prova online · %d/100 pontos" % int(result.points)}
 if arena:
  last_result.merge({"text":"%s · %d contra %d" % ["Vitória" if result.won else "Derrota",int(result.points),int(result.opponent)],
   "base":result.base,"opponent":result.opponent,"won":result.won,"activations":result.get("activations",[])},true)
 result_view()

func online_attempt_request(path: String, body: Dictionary) -> Dictionary:
 if online_attempt_busy: return {}
 var account = str(play_store.wallet.get("accountId",""))
 if account.is_empty(): return {}
 var key = "attempt_"+(path+JSON.stringify(body)).sha256_text()
 var raw_record = gather_pending.read_key(account,key)
 var stored = JSON.parse_string(raw_record) if not raw_record.is_empty() else null
 var request_id = str(stored.get("id","")) if stored is Dictionary else ""
 if request_id.is_empty():
  request_id = Crypto.new().generate_random_bytes(16).hex_encode()
  var record = JSON.stringify({"id":request_id,"path":path,"body":body})
  if not gather_pending.write(account,key,record):
   notify("Não foi possível salvar a solicitação. Tente novamente.")
   return {}
 online_attempt_busy = true
 var request = body.duplicate(true)
 request.requestId = request_id
 var result = await play_store.request_api(path,request)
 online_attempt_busy = false
 if not result.is_empty(): gather_pending.write(account,key,"")
 return result

func online_arena_play(id: String):
 if online_attempt_busy: return
 var look = online_loadout.look.duplicate()
 var account = str(play_store.wallet.get("accountId",""))
 var result = await online_attempt_request("/api/campaign/arena",{"mission":id,"look":look,"skills":arena_skills.duplicate(),"rounds":arena_rounds.duplicate()})
 if account != str(play_store.wallet.get("accountId","")): return
 if screen != "arena_preview": return
 arena_online = false
 if result.is_empty():
  online_arena()
  notify("Disputa recusada. Confira energia, tentativas e peças.")
  return
 online_campaign_data = result.state
 set_online_inventory(result.state)
 last_result = {"points":int(result.points),"mission":State.MISSION_IDS.find(id),"arena":true,"online_arena":true,
  "text":"%s · %d contra %d" % ["Vitória" if result.won else "Derrota",int(result.points),int(result.opponent)],
  "look":look,"breakdown":result.get("breakdown",[]),"base":result.get("base",int(result.points)-int(result.bonus)),"opponent":result.opponent,"won":result.won,"activations":result.get("activations",[])}
 result_view()

func online_mission(id: String):
 online_mission_id = id
 begin_view("online_mission","PROVA ONLINE",id)
 look_stage(Vector2(20,100),Vector2(680,820),online_loadout.look,null,competition_hues(online_campaign_data.get("activeDyes",{})),competition_local_makeup(),true)
 label_at("Usa o visual atual e 3 de energia online.",Vector2(30,930),Vector2(660,55),20)
 button("Ajustar visual",Vector2(30,995),Vector2(320,70),func(): open_wardrobe(-1,"online_mission"))
 button("Jogar",Vector2(370,995),Vector2(320,70),func(): online_play(id))
 button("Campanha online",Vector2(30,1170),Vector2(660,66),online_campaign)

func online_play(id: String):
 if online_attempt_busy: return
 var look = online_loadout.look.duplicate()
 var account = str(play_store.wallet.get("accountId",""))
 var result = await online_attempt_request("/api/campaign/play",{"mission":id,"look":look})
 if account != str(play_store.wallet.get("accountId","")): return
 if screen != "online_mission": return
 if result.is_empty():
  notify("Prova recusada. Confira energia, requisitos e peças online.")
  return
 online_campaign_data = result.state
 set_online_inventory(result.state)
 last_result = {"points":int(result.points),"mission":State.MISSION_IDS.find(id),"online_campaign":true,"look":look,"breakdown":result.get("breakdown",[]),
  "text":"Prova online · %d/100 pontos" % int(result.points)}
 result_view()

func cloud_view():
 begin_view("cloud","PROGRESSO NA NUVEM","Cópia privada da conta conectada")
 if play_store.wallet.is_empty():
  button("Conectar conta",Vector2(30,180),Vector2(660,75),connect_online)
 else:
  label_at("Consultando a cópia online…",Vector2(30,150),Vector2(660,70),22)
  var record = await play_store.request_api("/api/cloud-save")
  if screen != "cloud": return
  cloud_record = record
  if record.is_empty():
   label_at("Não foi possível consultar o servidor.",Vector2(30,160),Vector2(660,70),22)
   button("Tentar novamente",Vector2(30,250),Vector2(660,70),cloud_view)
  elif record.get("damaged",false):
   var warning = label_at("A cópia online está danificada. A geração anterior pode estar disponível.",Vector2(30,180),Vector2(660,120),22)
   warning.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
   if record.get("previousAvailable",false):
    button("Recuperar geração anterior na nuvem",Vector2(30,350),Vector2(660,75),cloud_recover_confirm)
   else:
    label_at("Sem geração anterior válida. Preserve o save local e procure suporte.",Vector2(30,350),Vector2(660,100),22)
  else:
   var revision = int(record.get("revision",0))
   label_at("Versão online · %d" % revision,Vector2(30,150),Vector2(660,70),24,Color("#ffe1a0"))
   var desc = label_at("Local · %d moedas · %d peças · %d provas" % [state.coins,state.owned.size(),state.cleared.size()],Vector2(30,225),Vector2(660,60),20)
   desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
   var summary = CloudTransfer.preview_snapshot(str(record.get("snapshot","")),str(record.get("digest","")))
   if not summary.is_empty():
    label_at("Online · %d moedas · %d peças · %d provas" % [summary.coins,summary.items,summary.missions],Vector2(30,285),Vector2(660,60),20)
   label_at("Escolha qual progresso preservar. A geração anterior fica guardada.",Vector2(30,350),Vector2(660,90),20).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
   button("Enviar progresso deste aparelho",Vector2(30,465),Vector2(660,75),func(): cloud_confirm(true))
   button("Restaurar cópia online",Vector2(30,555),Vector2(660,75),func(): cloud_confirm(false)).disabled = revision == 0
   button("Comparar diferenças",Vector2(30,645),Vector2(660,75),cloud_compare).disabled = summary.is_empty()
 button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)

func cloud_compare():
 var diff = CloudTransfer.compare_snapshot(str(cloud_record.get("snapshot","")),str(cloud_record.get("digest","")),state.to_config())
 begin_view("cloud_compare","COMPARAR PROGRESSO","Diferenças entre este aparelho e a cópia online")
 var list = scroll_list()
 if diff.is_empty():
  row(list,"Não foi possível comparar esta versão da cópia.")
 else:
  var names = {"coins":"Moedas","gems":"Diamantes","seals":"Selos","ribbons":"Fitas","petals":"Pétalas","energy":"Energia","fabric":"Tecidos","flowers":"Flores"}
  for balance in diff.balances:
   row(list,"%s · local %d · online %d" % [names[balance.key],balance.local,balance.remote])
  for key in ["owned","cleared_ids"]:
   var d = diff.differences[key]
   var title = "Peças" if key == "owned" else "Provas"
   for side in ["local","remote"]:
    var ids = d[side]
    row(list,"%s · somente %s · %d" % [title,"local" if side == "local" else "online",ids.size()])
    for id in ids:
     var name = str(state.item(id).get("name",id)) if key == "owned" else str(State.MISSIONS[State.MISSION_IDS.find(id)].name) if State.MISSION_IDS.has(id) else str(id)
     row(list,name)
  var fields = {"equipped":"Visual equipado","looks":"Visuais salvos","favorites":"Favoritos","dyes":"Tinturas","makeup_custom":"Maquiagem","home_owned":"Objetos da casa","home_layout":"Decoração","home_positions":"Posição da decoração","event_progress":"Eventos","story_choices":"Escolhas da história","blueprints":"Projetos"}
  for key in diff.changed: row(list,str(fields[key])+" · versões diferentes")
  if diff.changed.is_empty() and diff.balances.is_empty() and diff.differences.owned.local.is_empty() and diff.differences.owned.remote.is_empty() and diff.differences.cleared_ids.local.is_empty() and diff.differences.cleared_ids.remote.is_empty():
   row(list,"Saldos, peças e provas coincidem.")
 button("Voltar à nuvem",Vector2(30,1170),Vector2(660,66),cloud_view)

func cloud_recover_confirm():
 if cloud_busy: return
 var confirm = ConfirmationDialog.new()
 confirm.dialog_text = localizer.text("Recuperar a geração anterior na nuvem? O save deste aparelho permanecerá intacto.")
 add_child(confirm)
 confirm.confirmed.connect(func():
  confirm.queue_free()
  cloud_recover())
 confirm.canceled.connect(confirm.queue_free)
 confirm.popup_centered()

func cloud_recover():
 if cloud_busy: return
 cloud_busy = true
 var result = await play_store.request_api("/api/cloud-save/recover",{"revision":int(cloud_record.get("revision",0))})
 cloud_busy = false
 if screen == "cloud":
  cloud_view()
  notify("Geração anterior recuperada na nuvem." if not result.is_empty() and not result.get("conflict",false) else "Recuperação recusada. Consulte a versão online novamente.")

func cloud_confirm(upload: bool):
 if cloud_busy: return
 var confirm = ConfirmationDialog.new()
 confirm.dialog_text = localizer.text("Substituir a cópia online pela deste aparelho?") if upload else "Restaurar a cópia online neste aparelho? A geração local anterior será preservada."
 add_child(confirm)
 confirm.confirmed.connect(func():
  confirm.queue_free()
  cloud_transfer(upload))
 confirm.canceled.connect(confirm.queue_free)
 confirm.popup_centered()

func cloud_transfer(upload: bool):
 if cloud_busy: return
 cloud_busy = true
 var ok = false
 if upload:
  if state.save() == OK:
   var local = CloudTransfer.snapshot()
   if not local.is_empty():
    var response = await play_store.request_api("/api/cloud-save",{"revision":int(cloud_record.get("revision",0)),"snapshot":local.snapshot})
    ok = not response.is_empty() and not response.get("conflict",false)
    if response.get("conflict",false):
     cloud_busy = false
     if screen == "cloud":
      cloud_view()
      notify("Outro aparelho alterou a cópia online. Compare as versões antes de escolher novamente.")
     return
 else:
  var before = state.to_config().encode_to_text().sha256_text()
  var fingerprint = CloudTransfer.local_fingerprint()
  var damaged = state.load_status == "corrupt"
  var remote = await play_store.request_api("/api/cloud-save")
  var unchanged = before == state.to_config().encode_to_text().sha256_text() and fingerprint == CloudTransfer.local_fingerprint()
  if unchanged and not remote.is_empty() and remote.get("revision",0) == cloud_record.get("revision",0):
   ok = CloudTransfer.restore_snapshot(str(remote.get("snapshot","")),str(remote.get("digest","")),State.SAVE_PATH,CloudTransfer.STAGING,damaged)
   if ok:
    var restored = State.new()
    if restored.restore(): state = restored
 cloud_busy = false
 if screen == "cloud":
  cloud_view()
  notify("Progresso sincronizado." if ok else "Operação não concluída. Confira a conexão e a versão da cópia.")

func competition_view(after: int = 0, card_page: int = 0):
 begin_view("competition","COMPETIÇÃO ONLINE","Rodada semanal · UTC")
 if play_store.wallet.is_empty():
  button("Conectar conta",Vector2(30,180),Vector2(660,75),connect_online)
  button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)
  return
 var result = await play_store.request_api("/api/competition")
 if screen != "competition": return
 if result.is_empty():
  label_at("Servidor indisponível.",Vector2(30,160),Vector2(650,60),22)
  button("Tentar novamente",Vector2(30,245),Vector2(660,70),competition_view)
 else:
  if after > 0 and result.phase == "vote":
   var page = await play_store.request_api("/api/competition/entries?round=%d&after=%d" % [int(result.id),after])
   if screen != "competition": return
   if page.is_empty():
    button("Voltar à primeira página",Vector2(30,1000),Vector2(660,65),competition_view)
    notify("Não foi possível carregar a página.")
    return
   result.entries = page.entries
   result.nextAfter = page.nextAfter
  if result.phase == "submit":
   var account = str(play_store.wallet.get("accountId",""))
   var inventory = await play_store.request_api("/api/campaign")
   if screen != "competition" or account != str(play_store.wallet.get("accountId","")): return
   if not set_online_inventory(inventory):
    label_at("Inventário online indisponível.",Vector2(30,180),Vector2(660,70),22)
    button("Tentar novamente",Vector2(30,260),Vector2(660,70),competition_view)
    return
   online_campaign_data = inventory
  competition_data = result
  label_at(localizer.text(str(result.theme)),Vector2(30,100),Vector2(650,60),26,Color("#ffe1a0"))
  var phase = "Envio de visuais" if result.phase == "submit" else "Votação"
  label_at(phase+" · até "+Time.get_datetime_string_from_unix_time(int(result.endsAt/1000))+" UTC",Vector2(30,155),Vector2(650,55),18)
  if not result.get("eligible",true):
   label_at("Conclua duas provas online para participar.",Vector2(30,205),Vector2(660,45),18,Color("#ffe1a0"))
  if result.phase == "submit":
   label_at("Use peças online. Suas cores de maquiagem serão enviadas.",Vector2(30,250),Vector2(650,55),18).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
   look_stage(Vector2(30,305),Vector2(660,500),online_loadout.look,null,competition_hues(result.get("activeDyes",{})),competition_local_makeup(),true)
   button("Atualizar envio" if result.submitted else "Enviar visual atual",Vector2(30,825),Vector2(660,70),competition_submit).disabled = not result.get("eligible",true)
   button("Ajustar visual",Vector2(30,910),Vector2(660,70),func(): open_wardrobe(-1,"competition"))
  else:
   var list = ScrollContainer.new()
   put(list,Vector2(25,250),Vector2(670,740))
   var grid = GridContainer.new()
   grid.columns = 2
   grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
   grid.add_theme_constant_override("h_separation",12)
   grid.add_theme_constant_override("v_separation",12)
   list.add_child(grid)
   var start = card_page*6
   for n in range(start,mini(start+6,result.entries.size())):
    var e = result.entries[n]
    var card = Button.new()
    card.custom_minimum_size = Vector2(322,350)
    card.accessibility_name = "Visual #"+str(e.id)
    grid.add_child(card)
    card.pressed.connect(func(): competition_preview(e))
    look_stage(Vector2(8,8),Vector2(306,285),e.look,card,competition_hues(e.get("dyes",{})),competition_entry_makeup(e),true)
    var caption = label_at("#%d%s" % [int(e.id)," · seu envio" if e.mine else ""],Vector2(8,295),Vector2(306,48),18,Color("#ffe1a0"),card)
    caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
    caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
   if result.entries.is_empty(): label_at("Nenhum visual disponível.",Vector2(30,260),Vector2(640,70),22)
   if card_page > 0:
    button("Anterior",Vector2(30,995),Vector2(200,65),func(): competition_view(after,card_page-1))
   if start+6 < result.entries.size():
    button("Próximos visuais",Vector2(240,995),Vector2(240,65),func(): competition_view(after,card_page+1))
   elif result.get("nextAfter") != null:
    var cursor = int(result.nextAfter)
    button("Próxima página",Vector2(240,995),Vector2(240,65),func(): competition_view(cursor))
   if after > 0:
    button("Início",Vector2(490,995),Vector2(200,65),competition_view)
 button("Resultados anteriores",Vector2(30,1080),Vector2(320,70),competition_results)
 button("Classificação",Vector2(370,1080),Vector2(320,70),competition_leaderboard)
 button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)

func competition_leaderboard(cursor: Dictionary = {}):
 begin_view("competition_leaderboard","CLASSIFICAÇÃO","Pontos de rodadas encerradas")
 var path = "/api/competition/leaderboard"
 if not cursor.is_empty():
  path += "?points=%d&key=%s" % [int(cursor.points),str(cursor.key)]
 var data = await play_store.request_api(path)
 if screen != "competition_leaderboard": return
 var list = scroll_list()
 list.get_parent().size.y = 850
 if data.is_empty(): row(list,"Servidor indisponível.")
 elif data.get("entries",[]).is_empty(): row(list,"Nenhuma rodada concluída.")
 else:
  for entry in data.entries:
   row(list,"%dº · %s · %d pontos%s" % [int(entry.rank),str(entry.name),int(entry.points)," · você" if entry.mine else ""])
  var mine = data.get("mine")
  if mine is Dictionary: row(list,"Sua posição · %dº · %d pontos" % [int(mine.rank),int(mine.points)])
 if not cursor.is_empty():
  button("Voltar à primeira página",Vector2(30,995),Vector2(320,65),competition_leaderboard)
 if data.get("next") is Dictionary:
  var next = data.next
  button("Próxima página",Vector2(370,995),Vector2(320,65),func(): competition_leaderboard(next))
 button("Competição",Vector2(30,1170),Vector2(660,66),competition_view)

func competition_results(round_id: Variant = null, cursor: Dictionary = {}):
 competition_results_generation += 1
 var generation = competition_results_generation
 if round_id == null:
  round_id = competition_result_round
  cursor = competition_result_cursor
 begin_view("competition_results","RESULTADOS","Rodadas encerradas")
 var data = await play_store.request_api("/api/competition/results")
 if screen != "competition_results" or generation != competition_results_generation: return
 var rounds = data.get("rounds",[])
 if rounds.is_empty():
  label_at("Nenhuma rodada encerrada disponível." if not data.is_empty() else "Servidor indisponível.",Vector2(30,170),Vector2(660,70),22)
  button("Competição",Vector2(30,1170),Vector2(660,66),competition_view)
  return
 var selected = 0
 for i in range(rounds.size()):
  if round_id != null and int(rounds[i].round) == int(round_id): selected = i
 if round_id == null or int(rounds[selected].round) != int(round_id): cursor = {}
 var page = rounds[selected]
 if not cursor.is_empty():
  var query = "/api/competition/results?round=%d&rank=%d&id=%d" % [int(page.round),int(cursor.rank),int(cursor.id)]
  page = await play_store.request_api(query)
  if screen != "competition_results" or generation != competition_results_generation: return
  if page.is_empty():
   button("Voltar à primeira página",Vector2(30,200),Vector2(660,70),func(): competition_results(rounds[selected].round,{}))
   button("Competição",Vector2(30,1170),Vector2(660,66),competition_view)
   return
 competition_result_round = page.round
 competition_result_cursor = cursor.duplicate()
 var picker = OptionButton.new()
 picker.accessibility_name = localizer.text("Rodada")
 for r in rounds:
  picker.add_item(localizer.text("Rodada")+" "+str(r.round)+" · "+localizer.text(str(r.theme)))
 picker.select(selected)
 put(picker,Vector2(30,100),Vector2(660,60))
 picker.item_selected.connect(func(index): competition_results(rounds[index].round,{}))
 var list = scroll_list()
 list.get_parent().position.y = 170
 list.get_parent().size.y = 800
 for entry in page.entries:
  var e = entry
  row(list,"#%d · %dº · %d votos · %d pontos%s" % [int(e.id),int(e.rank),int(e.votes),int(e.award)," · seu visual" if e.mine else ""],"Ver",func(): competition_result_preview(e))
 if not cursor.is_empty():
  button("Voltar à primeira página",Vector2(30,995),Vector2(320,65),func(): competition_results(page.round,{}))
 if page.get("next") is Dictionary:
  var next = page.next
  button("Próxima página",Vector2(370,995),Vector2(320,65),func(): competition_results(page.round,next))
 button("Resgatar recompensas",Vector2(30,1090),Vector2(660,66),competition_claim)
 button("Competição",Vector2(30,1170),Vector2(660,66),competition_view)

func competition_claim():
 if competition_claim_busy: return
 var account = str(play_store.wallet.get("accountId",""))
 competition_claim_busy = true
 var result = await play_store.request_api("/api/competition/claim",{})
 competition_claim_busy = false
 if screen != "competition_results" or account != str(play_store.wallet.get("accountId","")): return
 if result.is_empty():
  notify("Não foi possível resgatar a recompensa.")
  return
 online_campaign_data = result.state
 set_online_inventory(result.state)
 competition_results()
 notify("Selos recebidos · %d" % int(result.seals) if int(result.seals) > 0 else "Nenhuma recompensa disponível.")

func competition_result_preview(entry: Dictionary):
 begin_view("competition_result_preview","VISUAL #"+str(entry.id),"Resultado da rodada")
 look_stage(Vector2(20,100),Vector2(680,860),entry.look,null,competition_hues(entry.get("dyes",{})),competition_entry_makeup(entry),true)
 label_at("%dº lugar · %d votos" % [int(entry.rank),int(entry.votes)],Vector2(30,975),Vector2(660,70),24,Color("#ffe1a0"))
 button("Resultados",Vector2(30,1170),Vector2(660,66),competition_results)

func competition_local_makeup() -> Dictionary:
 return state.makeup_custom.get(str(online_loadout.look[9]),{}) if online_loadout.look.size() > 9 else {}

func competition_entry_makeup(entry: Dictionary) -> Dictionary:
 var makeup = entry.get("makeup")
 return makeup if makeup is Dictionary else {}

func competition_submit():
 var makeup = competition_local_makeup()
 var result = await play_store.request_api("/api/competition/submit",{"look":online_loadout.look,"makeup":makeup if not makeup.is_empty() else null})
 if screen != "competition": return
 competition_view()
 notify("Visual enviado." if not result.is_empty() else "Envio recusado. Verifique as peças elegíveis e a fase da rodada.")

func competition_preview(entry: Dictionary):
 competition_entry = entry
 begin_view("competition_preview","VOTAÇÃO","Visual #"+str(entry.id))
 look_stage(Vector2(20,100),Vector2(680,790),entry.look,null,competition_hues(entry.get("dyes",{})),competition_entry_makeup(entry),true)
 if not entry.mine:
  if not competition_data.get("voted",false) and competition_data.get("eligible",true):
   button("Votar neste visual",Vector2(30,920),Vector2(660,70),func(): competition_vote(int(entry.id)))
  button("Denunciar visual",Vector2(30,1000),Vector2(660,65),competition_report_view)
 button("Voltar à votação",Vector2(30,1170),Vector2(660,66),competition_view)

func competition_report_view():
 begin_view("competition_report","DENUNCIAR VISUAL","Selecione o motivo para enviar à moderação")
 button("Conteúdo inadequado",Vector2(30,200),Vector2(660,70),func(): competition_report("inappropriate"))
 button("Abuso ou fraude",Vector2(30,290),Vector2(660,70),func(): competition_report("abuse"))
 button("Outro motivo",Vector2(30,380),Vector2(660,70),func(): competition_report("other"))
 button("Cancelar",Vector2(30,1170),Vector2(660,66),func(): competition_preview(competition_entry))

func competition_report(reason: String):
 var result = await play_store.request_api("/api/competition/report",{"entry":int(competition_entry.id),"reason":reason})
 if screen != "competition_report": return
 competition_preview(competition_entry)
 notify("Denúncia registrada para revisão." if not result.is_empty() else "Não foi possível registrar a denúncia.")

func competition_vote(id: int):
 var result = await play_store.request_api("/api/competition/vote",{"entry":id})
 if screen != "competition_preview": return
 competition_view()
 notify("Voto registrado." if not result.is_empty() else "Voto recusado ou rodada encerrada.")

func arena_view():
 begin_view("arena","ARENA","Escolha um tema para a disputa")
 var list = scroll_list()
 var day = int(Time.get_unix_time_from_system()/86400)
 var remaining = State.ECONOMY.arena_limit - (state.arena_plays if state.arena_day == day else 0)
 row(list,"%d tentativas restantes · 2 energia por disputa" % remaining)
 for i in range(State.MISSIONS.size()):
  var n = i
  row(list,State.MISSIONS[i].name,"Ver tema",func(): arena_preview(n),str(state.item(State.MISSIONS[i].target[0]).file))
 button("Provador",Vector2(20,1170),Vector2(330,66),func(): open_wardrobe(-1))
 button("Economia",Vector2(370,1170),Vector2(330,66),economy_view)

func arena_preview(i: int, online: bool = false):
 if arena_selected != i or arena_online != online:
  arena_skills = []
  arena_rounds = [null,null,null]
  arena_phase = 0
  arena_selected = i
 arena_online = online
 var mission = State.MISSIONS[i]
 begin_view("arena_preview","DUELO","Oponente de treino")
 var duel_look = online_loadout.look if online and not online_loadout.look.is_empty() else state.equipped
 var opponent = duel_look.duplicate()
 for c in range(6):
  if c < mission.get("target",[]).size(): opponent[c] = mission.target[c]
 for c in range(6,opponent.size()): opponent[c] = State.STYLE_SLOTS[c].empty
 look_stage(Vector2(20,140),Vector2(330,470),duel_look,null,competition_hues(online_campaign_data.get("activeDyes",{})) if online else {},competition_local_makeup() if online else {},online)
 look_stage(Vector2(370,140),Vector2(330,470),opponent)
 label_at("Seu visual",Vector2(30,100),Vector2(320,40),20)
 label_at("Treino · tema",Vector2(380,100),Vector2(320,40),20)
 label_at(mission.name,Vector2(30,625),Vector2(650,60),26,Color("#ffe1a0"))
 label_at("Oponente: %d pontos · etapa %d/3" % [60+(i*7)%23,arena_phase+1],Vector2(30,685),Vector2(660,45),20)
 var names = ["Preparação","Apresentação","Finalização"]
 label_at(localizer.text(names[arena_phase])+" · "+localizer.text("Escolha uma habilidade ou avance sem usar."),Vector2(30,730),Vector2(660,48),18)
 var n = 0
 for skill in State.ARENA_SKILLS:
  if int(skill.phase) != arena_phase: continue
  var id = str(skill.id)
  var b = button(("%s%s · %s +%d" % ["✓ " if arena_rounds[arena_phase] == id else "",localizer.text(str(skill.name)),localizer.text(str(skill.tag)),skill.bonus]),Vector2(30+n*335,785),Vector2(320,65),func():
   if arena_rounds[arena_phase] == id: arena_rounds[arena_phase] = null
   elif arena_rounds.count(null) > 1 or arena_rounds[arena_phase] != null: arena_rounds[arena_phase] = id
   else: notify("Escolha até duas habilidades.")
   arena_skills = arena_rounds.filter(func(x): return x != null)
   arena_preview(i,online))
  b.tooltip_text = localizer.text("Bonus for the required attribute")+": "+localizer.text(str(skill.tag)) if localizer.locale == "en" else "Bônus se o visual tiver a característica "+str(skill.tag)
  if arena_rounds[arena_phase] == id: b.add_theme_stylebox_override("normal",style(Color("#e7c8da"),Color("#996787")))
  n += 1
 button("Etapa anterior",Vector2(30,865),Vector2(320,65),func(): arena_phase -= 1; arena_preview(i,online)).disabled = arena_phase == 0
 if arena_phase < 2:
  button("Próxima etapa",Vector2(365,865),Vector2(325,65),func(): arena_phase += 1; arena_preview(i,online))
 var bonus = 0
 for skill in State.ARENA_SKILLS:
  if arena_skills.has(skill.id) and duel_look.any(func(id): return state.item(id).get("tags",[]).has(skill.tag)): bonus += int(skill.bonus)
 label_at("Habilidades · %d/2 · bônus previsto +%d" % [arena_skills.size(),bonus],Vector2(30,1025),Vector2(660,55),20,Color("#ffe1a0"))
 button("Ajustar visual",Vector2(30,945),Vector2(320,70),func(): open_wardrobe(-1,"arena"))
 button("Disputar",Vector2(365,945),Vector2(325,70),func():
  if arena_phase != 2:
   notify("Avance até a finalização para disputar.")
   return
  if online:
   online_arena_play(State.MISSION_IDS[i])
   return
  state.update_energy(int(Time.get_unix_time_from_system()))
  var result = state.arena(i,int(Time.get_unix_time_from_system()),arena_skills)
  if not result.ok:
   notify(result.text)
   return
  persist()
  last_result = {"text":result.text,"points":result.points,"mission":i,"detail":state.score_details(i),"arena":true,
   "look":state.equipped.duplicate(),"base":result.base,"opponent":result.opponent,"won":result.won,"activations":result.activations}
  result_view())
 button("Voltar à arena",Vector2(30,1170),Vector2(660,66),online_arena if online else arena_view)

func events_view():
 begin_view("events","EVENTOS","Calendário semanal · horário UTC")
 var list = scroll_list()
 var now = int(Time.get_unix_time_from_system())
 for id in State.EVENTS:
  var event = State.EVENTS[id]
  var elapsed = posmod(now-int(event.epoch),int(event.period))
  var active = state.event_active(id,now)
  var seconds = maxi(0,int(event.epoch)-now) if now < int(event.epoch) else (int(event.duration)-elapsed if active else int(event.period)-elapsed)
  var status = "Ativo" if active else "Próximo início"
  row(list,str(event.name)+"\n"+status+" · %d h %d min" % [int(seconds/3600),int(seconds%3600/60)],"Mercado",special_view)
  if active:
   var key = state.event_key(id,now)
   var record = state.event_progress.get(key,{"missions":[],"claimed":false})
   var event_id = str(id)
   var can_claim = record.missions.size() >= 2 and not record.claimed
   row(list,"Desafio · %d/2 provas distintas · 10 pétalas" % record.missions.size(),"Resgatar" if can_claim else "",func():
    var ok = state.claim_event(event_id,int(Time.get_unix_time_from_system()))
    if ok: persist()
    events_view()
    if ok: notify("10 pétalas recebidas."))
 button("Mercados especiais",Vector2(30,1170),Vector2(660,66),special_view)

func special_view():
 gallery_view("special")

func daily_view():
 begin_view("daily","RECOMPENSAS","Tarefas e progresso de Lúmen")
 var list = scroll_list()
 row(list,"Presente diário\n20 moedas","Resgatar",func():
  var ok = state.claim_daily(int(Time.get_unix_time_from_system()))
  if ok: persist()
  daily_view()
  notify("Você recebeu 20 moedas." if ok else "Presente já resgatado hoje (UTC)."))
 row(list,"Missão diária · vencer 2 provas\n5 diamantes","Resgatar",func():
  var ok = state.claim_quest(int(Time.get_unix_time_from_system()))
  if ok: persist()
  daily_view()
  notify("Diamantes recebidos." if ok else "Missão incompleta ou já resgatada."))
 row(list,"Provas concluídas\n%d / 10" % state.cleared.size())
 row(list,"Energia recupera 1 ponto a cada 5 minutos, até 30.")
 button("Economia",Vector2(30,1170),Vector2(660,70),economy_view)

func _draw():
 draw_texture_rect(CHROME_BACKGROUND,Rect2(0,0,720,1280),false)
