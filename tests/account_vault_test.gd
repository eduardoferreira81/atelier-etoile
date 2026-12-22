extends SceneTree
const Vault = preload("res://account_vault.gd")
class FastVault extends "res://account_vault.gd":
 func keys(password: String, salt: PackedByteArray) -> Array:
  var master = derive(password,salt,2)
  return [crypto.hmac_digest(SHA,master,"atelier-encryption-v1".to_utf8_buffer()),
   crypto.hmac_digest(SHA,master,"atelier-authentication-v1".to_utf8_buffer())]
func _initialize():
 call_deferred("run")
func run():
 var vault = FastVault.new()
 assert(Vault.ROUNDS == 600000)
 var production = Vault.new()
 assert(production.derive("password","salt".to_utf8_buffer()).hex_encode() == "669cfe52482116fda1aa2cbe409b2f56c8e4563752b7a28f6eaab614ee005178")
 var salt = "salt".to_utf8_buffer()
 assert(vault.derive("password",salt,1).hex_encode() == "120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b")
 assert(vault.derive("password",salt,2).hex_encode() == "ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43")
 assert(vault.seal("https://example.com","secret","short").is_empty())
 var record = vault.seal("https://example.com","secret","long test passphrase")
 assert(not record.is_empty())
 assert(vault.unseal(record,"long test passphrase").token == "secret")
 assert(vault.unseal(record,"wrong test passphrase").is_empty())
 var altered = record.duplicate()
 var bytes = Marshalls.base64_to_raw(altered.cipher)
 bytes[0] = bytes[0] ^ 1
 altered.cipher = Marshalls.raw_to_base64(bytes)
 assert(vault.unseal(altered,"long test passphrase").is_empty())
 var path = "user://vault_test.json"
 assert(vault.write_record(record,path))
 assert(vault.read_record(path).get("cipher") == record.cipher)
 DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 assert(await scene.vault_work(func(): return 42) == 42)
 scene.vault_settings()
 assert(scene.screen == "vault_settings")
 scene.vault_unlock()
 assert(scene.screen == "vault_unlock")
 scene.queue_free()
 await process_frame
 print("Account vault tests passed")
 quit()
