extends RefCounted

const State = preload("res://game_state.gd")

func offers(entry: Dictionary, data: Dictionary) -> Array:
 var id = str(entry.id)
 if data.get("owned",[]).has(id): return []
 if State.ECONOMY.blueprints.has(id) and not data.get("blueprints",[]).has(id):
  var cost = int(State.ECONOMY.blueprints[id])
  return [{"action":"blueprint","currency":"","cost":"%d selos" % cost,"ready":int(data.get("seals",0)) >= cost}]
 if State.RECIPES.has(id):
  var recipe = State.RECIPES[id]
  var cost = "%d moedas · %d tecidos · %d flores" % [recipe.coins,recipe.fabric,recipe.flowers]
  var ready = int(data.get("coins",0)) >= int(recipe.coins) and int(data.get("fabric",0)) >= int(recipe.fabric) and int(data.get("flowers",0)) >= int(recipe.flowers)
  return [{"action":"acquire","currency":"","cost":cost,"ready":ready}]
 if entry.source == "shop":
  return [{"action":"acquire","currency":"","cost":"%d moedas" % entry.price,"ready":int(data.get("coins",0)) >= int(entry.price)}]
 var result = []
 if entry.source == "premium":
  result.append({"action":"special","currency":"gems","cost":"%d diamantes" % entry.price,"ready":int(data.get("gems",0)) >= int(entry.price)})
 if State.ECONOMY.ribbon_shop.has(id):
  var cost = int(State.ECONOMY.ribbon_shop[id])
  result.append({"action":"special","currency":"ribbons","cost":"%d fitas" % cost,"ready":int(data.get("ribbons",0)) >= cost})
 if entry.source == "event" and data.get("events",{}).get(str(entry.get("eventId","")),false):
  result.append({"action":"special","currency":"petals","cost":"%d pétalas" % entry.price,"ready":int(data.get("petals",0)) >= int(entry.price)})
 return result
