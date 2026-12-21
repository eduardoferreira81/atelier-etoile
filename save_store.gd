extends RefCounted
# The game schema and the storage envelope are versioned independently.
const FORMAT = 1
const GAME_VERSION = 4
const DEFAULT_PATH = "user://atelier_progress_v4.cfg"
const LEGACY_PATH = "user://atelier_region_v1.cfg"

static func inspect(path: String) -> Dictionary:
 if not FileAccess.file_exists(path): return {"status":"missing"}
 var outer = ConfigFile.new()
 if outer.load(path) != OK: return {"status":"corrupt"}
 var cfg = outer
 if outer.has_section("storage"):
  var format = outer.get_value("storage","format",0)
  if not format is int: return {"status":"corrupt"}
  if format > FORMAT: return {"status":"future"}
  if format != FORMAT: return {"status":"corrupt"}
  var payload = outer.get_value("storage","payload","")
  var checksum = outer.get_value("storage","sha256","")
  if not payload is String or not checksum is String or payload.sha256_text() != checksum:
   return {"status":"corrupt"}
  cfg = ConfigFile.new()
  if cfg.parse(payload) != OK: return {"status":"corrupt"}
 if not cfg.has_section("game"): return {"status":"corrupt"}
 var version = cfg.get_value("game","version",0)
 if not version is int: return {"status":"corrupt"}
 if version > GAME_VERSION: return {"status":"future"}
 if version < 1: return {"status":"corrupt"}
 return {"status":"ok","config":cfg}

static func read(path: String, legacy_path: String = "") -> Dictionary:
 var primary = inspect(path)
 if primary.status in ["ok","future"]:
  primary["source"] = "primary"
  return primary
 var backup = inspect(path+".bak")
 if backup.status == "future": return {"status":"future","source":"backup"}
 if backup.status == "ok":
  backup["status"] = "recovered"
  backup["source"] = "backup"
  return backup
 if primary.status == "missing" and backup.status == "missing":
  if legacy_path.is_empty() and path == DEFAULT_PATH: legacy_path = LEGACY_PATH
  if not legacy_path.is_empty():
   var legacy = inspect(legacy_path)
   if legacy.status == "ok":
    legacy["status"] = "legacy"
    return legacy
   if legacy.status != "missing": return legacy
  return {"status":"missing"}
 return {"status":"corrupt"}

static func write(path: String, cfg: ConfigFile) -> Error:
 var current = read(path)
 if current.status in ["future","corrupt"]: return ERR_FILE_CORRUPT
 var payload = cfg.encode_to_text()
 var envelope = ConfigFile.new()
 envelope.set_value("storage","format",FORMAT)
 envelope.set_value("storage","payload",payload)
 envelope.set_value("storage","sha256",payload.sha256_text())
 var temp = path+".tmp"
 var err = envelope.save(temp)
 if err != OK: return err
 if inspect(temp).status != "ok": return ERR_FILE_CORRUPT
 var absolute = func(p: String): return ProjectSettings.globalize_path(p)
 if current.status == "ok":
  # Copy and validate before touching either committed generation.
  var staging = path+".bak.tmp"
  err = DirAccess.copy_absolute(absolute.call(path),absolute.call(staging))
  if err != OK: return err
  if inspect(staging).status != "ok": return ERR_FILE_CORRUPT
  if FileAccess.file_exists(path+".bak"):
   err = DirAccess.remove_absolute(absolute.call(path+".bak"))
   if err != OK: return err
  err = DirAccess.rename_absolute(absolute.call(staging),absolute.call(path+".bak"))
  if err != OK: return err
 if FileAccess.file_exists(path):
  # Preserve damaged input for support when recovering from a backup.
  if current.status == "recovered":
   var damaged = path+".damaged."+str(Time.get_ticks_usec())
   err = DirAccess.copy_absolute(absolute.call(path),absolute.call(damaged))
   if err != OK: return err
  err = DirAccess.remove_absolute(absolute.call(path))
  if err != OK: return err
 err = DirAccess.rename_absolute(absolute.call(temp),absolute.call(path))
 if err != OK and not FileAccess.file_exists(path) and FileAccess.file_exists(path+".bak"):
  DirAccess.copy_absolute(absolute.call(path+".bak"),absolute.call(path))
 return err
