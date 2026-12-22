extends SceneTree
const State = preload("res://game_state.gd")
var state = State.new()
var clock = int(Time.get_unix_time_from_system())
var replays = 0
var gathers = 0

func _initialize():
 call_deferred("run")

func energy_for(cost: int):
 if state.energy >= cost: return
 clock += 300*30
 state.update_energy(clock)

func equip_intro():
 for id in State.MISSIONS[0].target:
  assert(state.equip(id))

func earn_coins(amount: int):
 var previous = state.equipped.duplicate()
 while state.coins < amount:
  assert(state.cleared.has(0))
  energy_for(3)
  equip_intro()
  var result = state.play(0)
  assert(result.ok and state.score(0) >= 60)
  replays += 1
 state.equipped = previous

func collect(kind: String, amount: int):
 while (state.fabric if kind == "fabric" else state.flowers) < amount:
  energy_for(2)
  assert(state.gather(kind))
  gathers += 1

func acquire(id: String):
 if state.owned.has(id): return
 var entry = state.item(id)
 assert(not entry.is_empty())
 if entry.source == "shop":
  earn_coins(int(entry.price))
  assert(state.buy(id))
 elif State.RECIPES.has(id):
  var recipe = State.RECIPES[id]
  assert(not State.ECONOMY.blueprints.has(id))
  earn_coins(int(recipe.coins))
  collect("fabric",int(recipe.fabric))
  collect("flowers",int(recipe.flowers))
  assert(state.craft(id))
 else:
  assert(false, "Unavailable progression item: "+id)

func run():
 var path = "user://progression_simulation.cfg"
 for i in range(State.MISSIONS.size()):
  assert(state.available_mission(i))
  var target = State.MISSIONS[i].target
  for id in target: acquire(str(id))
  for id in target: assert(state.equip(str(id)))
  assert(state.required_satisfied(i,state.equipped))
  assert(state.score(i) == 100)
  energy_for(3)
  var result = state.play(i)
  assert(result.ok and state.cleared.has(i))
  if i == 7:
   assert(state.save(path) == OK)
   var restored = State.new()
   assert(restored.restore(path))
   assert(restored.coins == state.coins and restored.owned == state.owned and restored.cleared == state.cleared)
   state = restored
 assert(state.cleared.size() == State.MISSIONS.size())
 print("Progression simulation: ",state.cleared.size()," challenges, ",replays," repeat wins, ",gathers," gathers, coins=",state.coins)
 for suffix in ["",".bak",".tmp",".bak.tmp"]:
  var file = ProjectSettings.globalize_path(path+suffix)
  if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
 print("Free progression simulation passed")
 quit()
