extends RefCounted
# Password-protected, opt-in local account recovery. The server remains authoritative.
const PATH = "user://account_vault.json"
const ROUNDS = 600000
const SHA = HashingContext.HASH_SHA256
var crypto = Crypto.new()

func derive(password: String, salt: PackedByteArray, rounds: int = ROUNDS) -> PackedByteArray:
 var key = password.to_utf8_buffer()
 var block = salt.duplicate()
 block.append_array(PackedByteArray([0,0,0,1]))
 var u = crypto.hmac_digest(SHA,key,block)
 var result = u.duplicate()
 for i in range(1,rounds):
  u = crypto.hmac_digest(SHA,key,u)
  for j in range(result.size()): result[j] = result[j] ^ u[j]
 return result

func keys(password: String, salt: PackedByteArray) -> Array:
 var master = derive(password,salt)
 return [crypto.hmac_digest(SHA,master,"atelier-encryption-v1".to_utf8_buffer()),
  crypto.hmac_digest(SHA,master,"atelier-authentication-v1".to_utf8_buffer())]

func seal(address: String, token: String, password: String) -> Dictionary:
 if password.length() < 12 or not address.begins_with("https://") or token.is_empty(): return {}
 var salt = crypto.generate_random_bytes(16)
 var iv = crypto.generate_random_bytes(16)
 var derived = keys(password,salt)
 var plain = JSON.stringify({"address":address,"token":token}).to_utf8_buffer()
 var padding = 16 - plain.size() % 16
 for i in range(padding): plain.append(padding)
 var aes = AESContext.new()
 if aes.start(AESContext.MODE_CBC_ENCRYPT,derived[0],iv) != OK: return {}
 var cipher = aes.update(plain)
 aes.finish()
 var signed = salt.duplicate()
 signed.append_array(iv)
 signed.append_array(cipher)
 var mac = crypto.hmac_digest(SHA,derived[1],signed)
 return {"version":1,"salt":Marshalls.raw_to_base64(salt),"iv":Marshalls.raw_to_base64(iv),
  "cipher":Marshalls.raw_to_base64(cipher),"mac":Marshalls.raw_to_base64(mac)}

func unseal(record: Dictionary, password: String) -> Dictionary:
 if int(record.get("version",0)) != 1 or password.length() < 12: return {}
 var salt = Marshalls.base64_to_raw(str(record.get("salt","")))
 var iv = Marshalls.base64_to_raw(str(record.get("iv","")))
 var cipher = Marshalls.base64_to_raw(str(record.get("cipher","")))
 var mac = Marshalls.base64_to_raw(str(record.get("mac","")))
 if salt.size() != 16 or iv.size() != 16 or mac.size() != 32 or cipher.is_empty() or cipher.size() > 8192 or cipher.size()%16 != 0: return {}
 var derived = keys(password,salt)
 var signed = salt.duplicate()
 signed.append_array(iv)
 signed.append_array(cipher)
 if not crypto.constant_time_compare(mac,crypto.hmac_digest(SHA,derived[1],signed)): return {}
 var aes = AESContext.new()
 if aes.start(AESContext.MODE_CBC_DECRYPT,derived[0],iv) != OK: return {}
 var plain = aes.update(cipher)
 aes.finish()
 if plain.is_empty(): return {}
 var padding = int(plain[plain.size()-1])
 if padding < 1 or padding > 16: return {}
 for i in range(plain.size()-padding,plain.size()):
  if plain[i] != padding: return {}
 var data = JSON.parse_string(plain.slice(0,plain.size()-padding).get_string_from_utf8())
 if not data is Dictionary or not str(data.get("address","")).begins_with("https://") or str(data.get("token","")).is_empty(): return {}
 return data

func write_record(record: Dictionary, path: String = PATH) -> bool:
 if record.is_empty(): return false
 var f = FileAccess.open(path+".tmp",FileAccess.WRITE)
 if f == null: return false
 f.store_string(JSON.stringify(record))
 f.close()
 return DirAccess.rename_absolute(ProjectSettings.globalize_path(path+".tmp"),ProjectSettings.globalize_path(path)) == OK

func read_record(path: String = PATH) -> Dictionary:
 var f = FileAccess.open(path,FileAccess.READ)
 if f == null or f.get_length() > 16384: return {}
 var record = JSON.parse_string(f.get_as_text())
 return record if record is Dictionary else {}

func exists() -> bool:
 return FileAccess.file_exists(PATH)

func erase() -> bool:
 if not exists(): return true
 return DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH)) == OK
