extends RefCounted
const Store = preload("res://save_store.gd")
const State = preload("res://game_state.gd")
const STAGING = "user://atelier_cloud_staging.cfg"
const MAX_BYTES = 1048576

static func snapshot(path: String = State.SAVE_PATH) -> Dictionary:
 if Store.inspect(path).status != "ok": return {}
 var text = FileAccess.get_file_as_string(path)
 if text.to_utf8_buffer().size() > MAX_BYTES: return {}
 return {"snapshot":text,"digest":text.sha256_text()}

static func local_fingerprint(path: String = State.SAVE_PATH) -> String:
 var parts = []
 for suffix in ["",".bak"]:
  var file = path+suffix
  parts.append(FileAccess.get_sha256(file) if FileAccess.file_exists(file) else "missing")
 return "|".join(parts)

# Explicit recovery only. Preserve both unreadable generations before replacing them.
static func save_over_damaged(candidate, path: String) -> bool:
 if Store.read(path).status != "corrupt": return false
 var moved = []
 var stamp = str(Time.get_ticks_usec())
 for suffix in ["",".bak"]:
  var source = path+suffix
  if not FileAccess.file_exists(source): continue
  var archive = source+".damaged."+stamp
  if FileAccess.file_exists(archive) or DirAccess.rename_absolute(ProjectSettings.globalize_path(source),ProjectSettings.globalize_path(archive)) != OK:
   for pair in moved:
    DirAccess.rename_absolute(ProjectSettings.globalize_path(pair[1]),ProjectSettings.globalize_path(pair[0]))
   return false
  moved.append([source,archive])
 if candidate.save(path) == OK: return true
 for pair in moved:
  if FileAccess.file_exists(pair[0]): DirAccess.remove_absolute(ProjectSettings.globalize_path(pair[0]))
  DirAccess.rename_absolute(ProjectSettings.globalize_path(pair[1]),ProjectSettings.globalize_path(pair[0]))
 return false

# Validate the downloaded envelope and migrate into a separate state first.
# Store.write retains the previous local generation before replacing it.
static func restore_snapshot(text: String, digest: String, path: String = State.SAVE_PATH, staging: String = STAGING, allow_damaged: bool = false) -> bool:
 if text.to_utf8_buffer().size() > MAX_BYTES or text.sha256_text() != digest: return false
 var f = FileAccess.open(staging,FileAccess.WRITE)
 if f == null: return false
 f.store_string(text)
 f.close()
 var result = false
 if Store.inspect(staging).status == "ok":
  var candidate = State.new()
  if candidate.restore(staging):
   if allow_damaged and Store.read(path).status == "corrupt":
    result = save_over_damaged(candidate,path)
   else:
    result = candidate.save(path) == OK
 if FileAccess.file_exists(staging): DirAccess.remove_absolute(ProjectSettings.globalize_path(staging))
 return result
