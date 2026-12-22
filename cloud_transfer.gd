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

static func snapshot_config(text: String, digest: String) -> ConfigFile:
 if text.to_utf8_buffer().size() > MAX_BYTES or text.sha256_text() != digest: return null
 var envelope = ConfigFile.new()
 if envelope.parse(text) != OK or not envelope.has_section("storage"): return null
 var payload = envelope.get_value("storage","payload","")
 if envelope.get_value("storage","format",0) != Store.FORMAT: return null
 if not payload is String or payload.sha256_text() != envelope.get_value("storage","sha256",""): return null
 var cfg = ConfigFile.new()
 if cfg.parse(payload) != OK or not cfg.has_section("game"): return null
 var version = cfg.get_value("game","version",0)
 if not version is int or version < 1 or version > Store.GAME_VERSION: return null
 return cfg

static func preview_snapshot(text: String, digest: String) -> Dictionary:
 var cfg = snapshot_config(text,digest)
 if cfg == null: return {}
 var cleared = cfg.get_value("game","cleared_ids",cfg.get_value("game","cleared",[]))
 var owned = cfg.get_value("game","owned",[])
 var coins = cfg.get_value("game","coins",0)
 if not owned is Array or not coins is int: return {}
 return {"coins":coins,"items":owned.size(),
  "missions":cleared.size() if cleared is Array else 0}

# Compare private progress without merging balances or granting inventory.
static func compare_snapshot(text: String, digest: String, local: ConfigFile) -> Dictionary:
 var remote = snapshot_config(text,digest)
 if remote == null or not local.has_section("game"): return {}
 var balances = []
 for key in ["coins","gems","seals","ribbons","petals","energy","fabric","flowers"]:
  var a = local.get_value("game",key,0)
  var b = remote.get_value("game",key,0)
  if not a is int or not b is int: return {}
  if a != b: balances.append({"key":key,"local":a,"remote":b})
 var differences = {}
 for key in ["owned","cleared_ids"]:
  var a = local.get_value("game",key,[])
  var b = remote.get_value("game",key,[])
  if key == "cleared_ids" and not remote.has_section_key("game","cleared_ids"):
   var legacy = remote.get_value("game","cleared",[])
   if not legacy is Array: return {}
   b = []
   for index in legacy:
    if index is int and index >= 0 and index < State.LEGACY_MISSION_IDS.size(): b.append(State.LEGACY_MISSION_IDS[index])
  if not a is Array or not b is Array: return {}
  var only_local = []
  var only_remote = []
  for id in a:
   if id is String and not b.has(id): only_local.append(id)
  for id in b:
   if id is String and not a.has(id): only_remote.append(id)
  differences[key] = {"local":only_local,"remote":only_remote}
 var changed = []
 for key in ["equipped","looks","favorites","dyes","makeup_custom","home_owned","home_layout","home_positions","event_progress","story_choices","blueprints"]:
  if local.get_value("game",key,null) != remote.get_value("game",key,null): changed.append(key)
 return {"balances":balances,"differences":differences,"changed":changed}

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
