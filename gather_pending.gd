extends RefCounted

const PATH = "user://atelier_gather_pending.cfg"

func load_config(path: String) -> ConfigFile:
 var config = ConfigFile.new()
 var err = config.load(path)
 if err != OK and err != ERR_FILE_NOT_FOUND: return null
 return config

func read(account: String, path: String = PATH) -> Dictionary:
 var config = load_config(path)
 var result = {}
 if config == null or not config.has_section(account): return result
 for kind in ["flowers","fabric"]:
  if config.has_section_key(account,kind):
   result[kind] = str(config.get_value(account,kind))
 return result

func valid_key(kind: String) -> bool:
 if kind in ["flowers","fabric"]: return true
 if not kind.begins_with("attempt_") or kind.length() != 72: return false
 return kind.trim_prefix("attempt_").is_valid_hex_number(false)

func read_key(account: String, kind: String, path: String = PATH) -> String:
 var config = load_config(path)
 if config == null or not valid_key(kind): return ""
 return str(config.get_value(account,kind,""))

func read_attempts(account: String, path: String = PATH) -> Array:
 var config = load_config(path)
 var result = []
 if config == null or not config.has_section(account): return result
 for key in config.get_section_keys(account):
  if not valid_key(key) or not key.begins_with("attempt_"): continue
  var value = JSON.parse_string(str(config.get_value(account,key,"")))
  if value is Dictionary and value.has("id") and value.has("path") and value.get("body") is Dictionary:
   result.append(value)
 return result

func write(account: String, kind: String, request_id: String, path: String = PATH) -> bool:
 if account.is_empty() or not valid_key(kind): return false
 var config = load_config(path)
 if config == null: return false
 if request_id.is_empty():
  if config.has_section_key(account,kind): config.erase_section_key(account,kind)
 else:
  config.set_value(account,kind,request_id)
 var temp = path+".tmp"
 if config.save(temp) != OK: return false
 return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path)) == OK
