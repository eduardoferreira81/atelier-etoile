extends Control

const State = preload("res://game_state.gd")
const ROOT = "res://art/layers/"
var state = State.new()
var play_store = preload("res://play_store.gd").new()
var page: Control
var dialog: AcceptDialog
var screen = "map"
var category = 0
var wardrobe_page = 0
var favorites_only = false
var dye_selected = "lilac"
var active_mission = -1
var matte: ShaderMaterial

func _ready():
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

func _notification(what: int):
 if what == NOTIFICATION_APPLICATION_PAUSED and is_node_ready() and is_instance_valid(dialog):
  persist()

func style(bg: Color, edge: Color, radius: int = 16) -> StyleBoxFlat:
 var s = StyleBoxFlat.new()
 s.bg_color = bg
 s.border_color = edge
 s.set_border_width_all(2)
 s.set_corner_radius_all(radius)
 return s

func put(n: Control, pos: Vector2, extent: Vector2, parent: Node = null):
 (page if parent == null else parent).add_child(n)
 n.position = pos
 n.size = extent

func label_at(t: String, pos: Vector2, extent: Vector2, fs: int, color: Color = Color("#ffe3ed"), parent: Node = null) -> Label:
 var l = Label.new()
 l.text = t
 l.add_theme_font_size_override("font_size",fs)
 l.add_theme_color_override("font_color",color)
 l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 put(l,pos,extent,parent)
 return l

func button(t: String, pos: Vector2, extent: Vector2, callback: Callable, parent: Node = null) -> Button:
 var b = Button.new()
 b.text = t
 b.add_theme_font_size_override("font_size",20)
 b.add_theme_stylebox_override("normal",style(Color("#423052"),Color("#a27e9f")))
 b.add_theme_stylebox_override("hover",style(Color("#67466d"),Color("#f5d5e7")))
 b.add_theme_stylebox_override("pressed",style(Color("#835779"),Color("#f5d5e7")))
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
 dialog.title = title
 dialog.get_ok_button().text = "OK"
 dialog.dialog_text = message
 dialog.popup_centered(Vector2i(570,380))

func persist():
 if state.save() != OK:
  notify("O save existente foi preservado ou o armazenamento está indisponível. Não desinstale o jogo.","Falha ao salvar")

func map_view():
 active_mission = -1
 begin_view("world","MUNDO","Regiões de Atelier Étoile")
 var map = picture("res://art/world/world.webp",Vector2(20,90),Vector2(680,890))
 map.stretch_mode = TextureRect.STRETCH_SCALE
 button("Vale de Jade",Vector2(35,260),Vector2(190,54),func(): region_view("jade"))
 button("Rosália",Vector2(480,260),Vector2(170,54),func(): region_view("rosalia"))
 button("Lúmen",Vector2(100,690),Vector2(170,54),lumen_view)
 button("Provador",Vector2(20,990),Vector2(218,70),func(): open_wardrobe(-1))
 button("Oficina",Vector2(250,990),Vector2(218,70),workshop_view)
 button("Inventário",Vector2(480,990),Vector2(218,70),inventory_view)
 button("Loja",Vector2(20,1072),Vector2(218,70),shop_view)
 button("Conjuntos",Vector2(250,1072),Vector2(218,70),sets_view)
 button("Economia",Vector2(480,1072),Vector2(218,70),economy_view)

func region_background(place_name: String) -> String:
 if place_name == "rosalia": return "res://art/world/region-0.webp"
 if place_name == "jade": return "res://art/world/region-1.webp"
 return ROOT+("palace.png" if place_name == "palace" else "garden.png")

func region_view(place_name: String):
 var unlocked = state.available_mission(10 if place_name == "rosalia" else 13)
 var title = "Rosália" if place_name == "rosalia" else "Vale de Jade"
 var npc = "Amélia e Celeste · Estufa e baile floral" if place_name == "rosalia" else "Mei e Tao · Tecelagem e festival"
 begin_view("region",title,npc)
 var art = picture(region_background(place_name),Vector2(30,95),Vector2(660,475))
 art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 var y = 580
 for i in range(10,State.MISSIONS.size()):
  if State.MISSIONS[i].place != place_name: continue
  var index = i
  var b = button(("✓ " if state.cleared.has(i) else "")+State.MISSIONS[i].name,Vector2(40,y),Vector2(640,60),func(): mission_info(index))
  b.disabled = not state.available_mission(i)
  y += 65
 if not unlocked:
  label_at("Conclua a prova de Lúmen indicada para liberar a região.",Vector2(40,790),Vector2(640,60),18)
 var flowers_button = button("Coletar flores",Vector2(40,850),Vector2(310,60),func(): gather_region("flowers",place_name))
 flowers_button.disabled = not unlocked
 var fabric_button = button("Coletar tecido",Vector2(365,850),Vector2(315,60),func(): gather_region("fabric",place_name))
 fabric_button.disabled = not unlocked
 var collection_button = button("Coleção regional",Vector2(40,925),Vector2(640,65),func(): region_collection(place_name))
 collection_button.disabled = not unlocked
 button("Mapa do mundo",Vector2(30,1170),Vector2(660,66),map_view)

func gather_region(kind: String, place_name: String):
 state.update_energy(int(Time.get_unix_time_from_system()))
 var ok = state.gather(kind)
 if ok: persist()
 region_view(place_name)
 notify("Material coletado." if ok else "Energia insuficiente.")

func region_collection(place_name: String):
 begin_view("region_collection","COLEÇÃO","Rosália" if place_name == "rosalia" else "Vale de Jade")
 var list = scroll_list()
 var ids = ["rose_bloom","rose_mist"] if place_name == "rosalia" else ["jade_silk","jade_dusk"]
 for id in ids:
  var entry = state.item(id)
  if state.owned.has(id):
   row(list,entry.name+" · Adquirido","Vestir",func():
    state.equip(id)
    persist()
    open_wardrobe(-1),entry.file,state.item_hue(id))
  else:
   row(list,entry.name+" · %d moedas" % entry.price,"Comprar",func():
    var ok = state.buy(id)
    if ok: persist()
    region_collection(place_name)
    if not ok: notify("Moedas insuficientes."),entry.file,state.item_hue(id))
 button("Voltar à região",Vector2(30,1170),Vector2(660,66),func(): region_view(place_name))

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
 if place_name in ["rosalia","jade"]:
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
 if not state.available_mission(i):
  return
 var m = State.MISSIONS[i]
 begin_view("mission",m.name,"Prova regional")
 picture(region_background(m.place),Vector2(30,100),Vector2(660,560))
 var story = label_at(m.text,Vector2(40,680),Vector2(640,160),24)
 story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 var required = state.item(State.REQUIRED[i])
 label_at("Peça exigida: %s" % required.name,Vector2(40,830),Vector2(640,45),20,Color("#ffe1a0"))
 label_at("Entrada: 3 energia · Primeira vitória: %d moedas" % m.reward,Vector2(40,875),Vector2(640,45),19,Color("#d9b8d5"))
 button("Montar visual",Vector2(40,960),Vector2(640,75),func(): open_wardrobe(i))
 button("Voltar ao local",Vector2(30,1170),Vector2(660,66),func(): location_view(m.place))

func open_wardrobe(mission: int):
 active_mission = mission
 category = 0
 wardrobe_page = 0
 wardrobe_view()

func wardrobe_view():
 begin_view("wardrobe","PROVADOR","Visual livre" if active_mission < 0 else State.MISSIONS[active_mission].name)
 var origin = Vector2(143,95)
 var stage = Vector2(434,651)
 var bg = picture(ROOT+state.item(state.equipped[4]).file,Vector2(20,90),Vector2(680,660))
 bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 picture(ROOT+"base.png",origin,stage)
 var hair = state.item(state.equipped[1])
 var hair_tex = picture(ROOT+hair.file,origin,stage,page,true)
 tint(hair_tex,state.item_hue(hair.id))
 var outfit = state.item(state.equipped[0])
 var outfit_tex = picture(ROOT+outfit.file,origin,stage,page,true)
 tint(outfit_tex,state.item_hue(outfit.id))
 var shoe = state.item(state.equipped[2])
 if shoe.file != "":
  var shoe_tex = picture(ROOT+shoe.file,origin,stage,page,true)
  tint(shoe_tex,state.item_hue(shoe.id))
 var jewel = state.item(state.equipped[3])
 if jewel.file != "":
  picture(ROOT+jewel.file,origin+Vector2(185,4),Vector2(70,45),page,true)
 var prop = state.item(state.equipped[5])
 if prop.file != "":
  picture(ROOT+prop.file,origin+Vector2(345,205),Vector2(85,110),page,true)
 for i in range(State.CATEGORIES.size()):
  var index = i
  button(State.CATEGORIES[i],Vector2(20+i*114,762),Vector2(110,50),func(): category = index; wardrobe_page = 0; wardrobe_view())
 var x = 28
 var visible_items = []
 for entry in State.CATALOG:
  if entry.cat == category and state.owned.has(entry.id) and (not favorites_only or state.favorites.has(entry.id)):
   visible_items.append(entry)
 for entry in visible_items.slice(wardrobe_page*3,wardrobe_page*3+3):
  if entry.cat != category or not state.owned.has(entry.id):
   continue
  var id = entry.id
  var b = button("",Vector2(x,825),Vector2(212,170),func():
   state.equip(id)
   persist()
   wardrobe_view())
  var file = entry.file
  if file != "":
   var icon = picture(thumbnail(file),Vector2(40,4),Vector2(132,126),b,true)
   tint(icon,state.item_hue(id))
  var l = label_at(("✓ " if state.equipped[category] == id else "")+("★ " if state.favorites.has(id) else "")+entry.name,Vector2(0,130),Vector2(212,35),17,Color("#ffe3ed"),b)
  l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  l.mouse_filter = Control.MOUSE_FILTER_IGNORE
  x += 224
 label_at("%s · Página %d" % [State.CATEGORIES[category],wardrobe_page+1],Vector2(30,1000),Vector2(360,60),19)
 if wardrobe_page > 0:
  button("‹",Vector2(450,1000),Vector2(100,58),func(): wardrobe_page -= 1; wardrobe_view())
 if (wardrobe_page+1)*3 < visible_items.size():
  button("›",Vector2(570,1000),Vector2(100,58),func(): wardrobe_page += 1; wardrobe_view())
 button("Favorito",Vector2(28,1065),Vector2(155,55),func():
  state.toggle_favorite(state.equipped[category])
  persist()
  wardrobe_view())
 button("Todos ★" if favorites_only else "Só ★",Vector2(192,1065),Vector2(145,55),func():
  favorites_only = not favorites_only
  wardrobe_page = 0
  wardrobe_view())
 button("Salvar",Vector2(345,1065),Vector2(155,55),func():
  var ok = state.save_look()
  if ok: persist()
  notify("Visual salvo." if ok else "Limite de 10 visuais."))
 button("Visuais",Vector2(510,1065),Vector2(180,55),looks_view)
 button("Mapa",Vector2(28,1130),Vector2(180,70),map_view)
 if active_mission >= 0:
  button("Avaliar visual",Vector2(220,1130),Vector2(470,70),evaluate)
 else:
  button("Inventário",Vector2(220,1130),Vector2(220,70),inventory_view)
  button("Loja",Vector2(452,1130),Vector2(238,70),shop_view)

func evaluate():
 state.update_energy(int(Time.get_unix_time_from_system()))
 var result = state.play(active_mission)
 persist()
 wardrobe_view()
 var detail = ""
 if result.ok:
  detail = "\n" + state.score_details(active_mission)
 notify(result.text + detail,"Resultado")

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
  button(action_text,Vector2(465,30),Vector2(160,60),callback,panel)

func footer():
 button("Voltar ao mapa",Vector2(30,1170),Vector2(660,70),map_view)

func shop_view():
 begin_view("shop","MERCADO","Compre peças com moedas do jogo.")
 var list = scroll_list()
 for entry in State.CATALOG:
  if entry.source != "shop":
   continue
  var id = entry.id
  if state.owned.has(id):
   row(list,entry.name+"\nAdquirido","",Callable(),entry.file,float(entry.get("hue",0)))
  else:
   row(list,entry.name+"\n%d moedas" % entry.price,"Comprar",func():
    var ok = state.buy(id)
    if ok: persist()
    shop_view()
    notify("Peça adquirida." if ok else "Moedas insuficientes."),entry.file,float(entry.get("hue",0)))
 footer()

func workshop_view():
 begin_view("workshop","OFICINA","Crie peças com materiais coletados.")
 var list = scroll_list()
 label_at("Materiais: %d tecidos · %d flores" % [state.fabric,state.flowers],Vector2(10,0),Vector2(620,40),20,Color("#ffe1a0"),list)
 for id in State.RECIPES:
  var recipe = State.RECIPES[id]
  var entry = state.item(id)
  var desc = "%s\n%d moedas · %d tecido · %d flores" % [entry.name,recipe.coins,recipe.fabric,recipe.flowers]
  if State.ECONOMY.blueprints.has(id) and not state.blueprints.has(id):
   row(list,entry.name+"\nProjeto · %d selos" % State.ECONOMY.blueprints[id],"Liberar",func():
    var ok = state.unlock_blueprint(id)
    if ok: persist()
    workshop_view()
    notify("Projeto liberado." if ok else "Selos insuficientes."))
  elif state.owned.has(id):
   row(list,desc+"\nCriado")
  else:
   row(list,desc,"Criar",func():
    var ok = state.craft(id)
    if ok: persist()
    workshop_view()
    notify("Peça criada." if ok else "Faltam moedas ou materiais."),entry.file,float(entry.get("hue",0)))
 button("Voltar ao mapa",Vector2(30,1170),Vector2(320,66),map_view)
 button("Tinturaria",Vector2(365,1170),Vector2(325,66),dye_view)

func looks_view():
 begin_view("looks","VISUAIS SALVOS","Até 10 combinações")
 var list = scroll_list()
 for i in range(state.looks.size()):
  var index = i
  var pieces = state.looks[i]
  row(list,"Visual %d · %s" % [i+1,state.item(pieces[0]).name],"Vestir",func():
   if state.load_look(index): persist()
   open_wardrobe(active_mission))
  row(list,"Visual %d" % (i+1),"Excluir",func():
   var confirm = ConfirmationDialog.new()
   confirm.dialog_text = "Excluir este visual salvo?"
   add_child(confirm)
   confirm.confirmed.connect(func():
    state.delete_look(index)
    persist()
    looks_view()
    confirm.queue_free())
   confirm.canceled.connect(confirm.queue_free)
   confirm.popup_centered())
 button("Provador",Vector2(30,1170),Vector2(660,66),wardrobe_view)

func dye_view():
 begin_view("dye","TINTURARIA","15 moedas por cor permanente")
 var list = scroll_list()
 for entry in State.CATALOG:
  if entry.cat not in [1,2] or not state.owned.has(entry.id): continue
  var id = entry.id
  row(list,entry.name + (" · selecionado" if dye_selected == id else ""),"Escolher",func():
   dye_selected = id
   dye_view(),entry.file,state.item_hue(id))
 if state.owned.has(dye_selected):
  row(list,"Cor original","Equipar",func():
   state.activate_dye(dye_selected,-1)
   persist()
   dye_view())
  for n in range(State.DYE_COLORS.size()):
   var index = n
   var unlocked = state.dyes.get(dye_selected,[]).has(n)
   row(list,"Cor %d · %s" % [n+1,"Liberada" if unlocked else "15 moedas"],"Equipar" if unlocked else "Criar",func():
    var ok = state.activate_dye(dye_selected,index) if state.dyes.get(dye_selected,[]).has(index) else state.dye(dye_selected,index)
    if ok: persist()
    dye_view()
    if not ok: notify("Moedas insuficientes."))
 button("Oficina",Vector2(30,1170),Vector2(660,66),workshop_view)

func inventory_view():
 begin_view("inventory","INVENTÁRIO","%d itens adquiridos" % state.owned.size())
 var list = scroll_list()
 for id in state.owned:
  var entry = state.item(id)
  row(list,entry.name+"\n"+State.CATEGORIES[entry.cat],"Vestir",func():
   state.equip(id)
   persist()
   active_mission = -1
   category = entry.cat
   wardrobe_page = 0
   wardrobe_view(),entry.file,float(entry.get("hue",0)))
 footer()

func sets_view():
 begin_view("sets","CONJUNTOS","Combinações sugeridas de Lúmen")
 var list = scroll_list()
 for set_data in State.SETS:
  var pieces = set_data.items
  var missing: Array = []
  for id in pieces:
   if not state.owned.has(id):
    missing.append(state.item(id).name)
  var desc = set_data.name + ("\nCompleto" if missing.is_empty() else "\nFaltam %d peças" % missing.size())
  row(list,desc,"Ver conjunto",func():
   if not missing.is_empty():
    notify("Adquira: " + ", ".join(missing),"Peças faltantes")
    return
   for id in pieces:
    state.equip(id)
   persist()
   open_wardrobe(-1),state.item(pieces[0]).file)
 footer()

func gather(kind: String):
 state.update_energy(int(Time.get_unix_time_from_system()))
 var ok = state.gather(kind)
 if ok: persist()
 location_view("garden")
 notify(("Flor coletada." if kind == "flowers" else "Tecido coletado.") if ok else "Energia insuficiente.")

func sync_online():
 for id in play_store.wallet.get("items",[]):
  if State.CATALOG.any(func(e): return e.id == id and e.source == "online") and not state.owned.has(id):
   state.owned.append(id)
 persist()
 if screen == "online": online_view()

func connect_online():
 begin_view("connect","CONTA ONLINE","Conexão com o servidor de compras")
 var url = LineEdit.new()
 url.placeholder_text = "https://servidor.exemplo"
 put(url,Vector2(30,160),Vector2(660,70))
 var credential = LineEdit.new()
 credential.placeholder_text = "Credencial da conta"
 credential.secret = true
 put(credential,Vector2(30,250),Vector2(660,70))
 button("Conectar",Vector2(30,350),Vector2(660,70),func():
  var address = url.text.strip_edges()
  var key = credential.text.strip_edges()
  await play_store.configure(address,key)
  if not play_store.wallet.is_empty(): online_view())
 button("Voltar",Vector2(30,1170),Vector2(660,66),economy_view)

func online_view():
 begin_view("online","LOJA ONLINE","Compras verificadas pelo servidor")
 var list = scroll_list()
 if play_store.wallet.is_empty():
  row(list,"Conecte sua conta para acessar compras.","Conectar",connect_online)
 else:
  row(list,"Saldo online · %d diamantes" % int(play_store.wallet.get("balance",0)),"Atualizar",func():
   await play_store.refresh()
   online_view())
  for sku in play_store.prices:
   var offer = play_store.prices[sku]
   row(list,str(sku)+" · "+str(offer.get("formatted_price","")),"Comprar",func(): play_store.purchase(sku))
  if play_store.prices.is_empty(): row(list,"Google Play indisponível neste dispositivo ou build.")
  for entry in State.CATALOG:
   if entry.source != "online": continue
   var id = entry.id
   var cost = 180 if id == "store_solstice" else 240
   if state.owned.has(id): row(list,entry.name+" · adquirido","",Callable(),entry.file,float(entry.hue))
   else: row(list,entry.name+" · %d diamantes online" % cost,"Comprar",func(): await play_store.buy_item(id),entry.file,float(entry.hue))
 button("Economia",Vector2(30,1170),Vector2(660,66),economy_view)

func economy_view():
 begin_view("economy","ECONOMIA","Carteira e atividades")
 var list = scroll_list()
 row(list,"%d diamantes · %d selos\n%d fitas · %d pétalas" % [state.gems,state.seals,state.ribbons,state.petals])
 row(list,"Arena de estilo\n5 tentativas por dia","Abrir",arena_view)
 row(list,"Mercados especiais","Abrir",special_view)
 row(list,"Loja online · Google Play","Abrir",online_view)
 row(list,"Recompensas e missão diária","Abrir",daily_view)
 row(list,"Oficina de criação","Abrir",workshop_view)
 footer()

func arena_view():
 begin_view("arena","ARENA","Escolha um tema e avalie seu visual atual.")
 var list = scroll_list()
 row(list,"2 energia por tentativa · 60 pontos para prêmio\n3 selos e 2 fitas por vitória")
 for i in range(State.MISSIONS.size()):
  var n = i
  row(list,State.MISSIONS[i].name,"Disputar",func():
   state.update_energy(int(Time.get_unix_time_from_system()))
   var result = state.arena(n,int(Time.get_unix_time_from_system()))
   if result.ok: persist()
   arena_view()
   notify(result.text))
 button("Provador",Vector2(20,1170),Vector2(330,66),func(): open_wardrobe(-1))
 button("Economia",Vector2(370,1170),Vector2(330,66),economy_view)

func special_view():
 begin_view("special","MERCADOS","Diamantes, pétalas e fitas")
 var list = scroll_list()
 for entry in State.CATALOG:
  if entry.source not in ["premium","event"] and not State.ECONOMY.ribbon_shop.has(entry.id): continue
  var id = entry.id
  var currencies = []
  if entry.source == "premium": currencies.append("gems")
  if entry.source == "event": currencies.append("petals")
  if State.ECONOMY.ribbon_shop.has(id): currencies.append("ribbons")
  for currency in currencies:
   var cost = State.ECONOMY.ribbon_shop[id] if currency == "ribbons" else entry.price
   var unit = {"gems":"diamantes","petals":"pétalas","ribbons":"fitas"}[currency]
   if state.owned.has(id):
    row(list,entry.name+" · adquirido","",Callable(),entry.file,float(entry.get("hue",0)))
   else:
    row(list,entry.name+"\n%d %s" % [cost,unit],"Comprar",func():
     var ok = state.special_buy(id,currency)
     if ok: persist()
     special_view()
     notify("Peça adquirida." if ok else "Recursos insuficientes."),entry.file,float(entry.get("hue",0)))
 footer()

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
 draw_rect(Rect2(0,0,720,1280),Color("#21162e"))
