extends RefCounted
# Session-only history. Snapshots include the separate garment memory.
const LIMIT = 32
var scope = ""
var past: Array = []
var future: Array = []

func select_scope(value: String):
 if scope == value: return
 scope = value
 past.clear()
 future.clear()

func record(before: Dictionary, after: Dictionary):
 if before == after: return
 if not past.is_empty() and past.back().after != before: past.clear()
 past.append({"before":before.duplicate(true),"after":after.duplicate(true)})
 if past.size() > LIMIT: past.pop_front()
 future.clear()

func can_undo(current: Dictionary) -> bool:
 return not past.is_empty() and past.back().after == current

func can_redo(current: Dictionary) -> bool:
 return not future.is_empty() and future.back().before == current

func undo(current: Dictionary) -> Dictionary:
 if not can_undo(current): return {}
 var entry = past.pop_back()
 future.append(entry)
 return entry.before.duplicate(true)

func redo(current: Dictionary) -> Dictionary:
 if not can_redo(current): return {}
 var entry = future.pop_back()
 past.append(entry)
 return entry.after.duplicate(true)
