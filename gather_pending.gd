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

func write(account: String, kind: String, request_id: String, path: String = PATH) -> bool:
 if account.is_empty() or kind not in ["flowers","fabric"]: return false
 var config = load_config(path)
 if config == null: return false
 if request_id.is_empty():
  if config.has_section_key(account,kind): config.erase_section_key(account,kind)
 else:
  config.set_value(account,kind,request_id)
 var temp = path+".tmp"
 if config.save(temp) != OK: return false
 return DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(path)) == OK
