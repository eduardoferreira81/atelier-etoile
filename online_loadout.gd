extends RefCounted
# Online equipment is scoped to the authenticated account and never grants items.
const State = preload("res://game_state.gd")
var account = ""
var owned: Array = []
var look: Array = []
var revision = 0
var dirty = false

func expand(candidate: Array) -> Array:
 var result = candidate.duplicate()
 if result.size() == 13:
  for slot in range(13,State.STYLE_SLOTS.size()): result.append(State.STYLE_SLOTS[slot].empty)
 return result

func update(account_id: String, verified: Array, local_look: Array, remote_look: Variant = null, remote_revision: int = 0) -> bool:
 if remote_look is Array: remote_look = expand(remote_look)
 local_look = expand(local_look)
 if account_id.is_empty() or verified.is_empty():
  clear()
  return false
 if account != account_id:
  clear()
  account = account_id
 owned = verified.duplicate()
 if not dirty: revision = remote_revision
 if not dirty and remote_look is Array and valid(remote_look): look = remote_look.duplicate()
 if not valid(look):
  if remote_look is Array and valid(remote_look): look = remote_look.duplicate()
  elif valid(local_look): look = local_look.duplicate()
  else: look = State.new().equipped.duplicate()
 if not valid(look):
  clear()
  return false
 return true

func valid(candidate: Array) -> bool:
 if candidate.size() != State.STYLE_SLOTS.size(): return false
 var catalog = {}
 for item in State.CATALOG: catalog[item.id] = item
 for slot in range(candidate.size()):
  if not owned.has(candidate[slot]) or not catalog.has(candidate[slot]) or int(catalog[candidate[slot]].cat) != slot: return false
 return (candidate[6] != "none_top" and candidate[7] != "none_bottom") if candidate[0] == "separates" else (candidate[6] == "none_top" and candidate[7] == "none_bottom")

func equip(id: String, state) -> bool:
 if not owned.has(id): return false
 var candidate = state.outfit_with(id,look)
 if not valid(candidate): return false
 look = candidate
 dirty = true
 return true

func clear():
 revision = 0
 dirty = false
 account = ""
 owned = []
 look = []
