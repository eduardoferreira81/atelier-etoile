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

# Validate the downloaded envelope and migrate into a separate state first.
# Store.write retains the previous local generation before replacing it.
static func restore_snapshot(text: String, digest: String, path: String = State.SAVE_PATH, staging: String = STAGING) -> bool:
 if text.to_utf8_buffer().size() > MAX_BYTES or text.sha256_text() != digest: return false
 var f = FileAccess.open(staging,FileAccess.WRITE)
 if f == null: return false
 f.store_string(text)
 f.close()
 var result = false
 if Store.inspect(staging).status == "ok":
  var candidate = State.new()
  if candidate.restore(staging):
   result = candidate.save(path) == OK
 if FileAccess.file_exists(staging): DirAccess.remove_absolute(ProjectSettings.globalize_path(staging))
 return result
