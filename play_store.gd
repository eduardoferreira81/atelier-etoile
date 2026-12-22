extends Node
signal changed
signal notice(message: String)
const Client = preload("res://addons/GodotGooglePlayBilling/BillingClient.gd")
const SKUS = ["gems_100","gems_300","gems_700","gems_1500"]
var client
var endpoint = ""
var token = ""
var wallet: Dictionary = {}
var prices: Dictionary = {}
var busy = false

func configure(url: String, credential: String):
 if not url.begins_with("https://") or credential.length() < 20:
  notice.emit("Informe uma URL HTTPS e uma credencial válida.")
  return
 endpoint = url.trim_suffix("/")
 token = credential
 await refresh()
 if wallet.is_empty(): return
 if Engine.has_singleton("GodotGooglePlayBilling") and client == null:
  client = Client.new()
  add_child(client)
  client.connected.connect(_connected)
  client.on_purchase_updated.connect(_purchases)
  client.query_purchases_response.connect(_purchases)
  client.connect_error.connect(func(_code, _message): notice.emit("Google Play indisponível."))
  client.start_connection()

func _connected():
 client.set_obfuscated_account_id(str(wallet.accountId))
 client.query_product_details_response.connect(_details)
 client.query_product_details(PackedStringArray(SKUS),0)
 client.query_purchases(0)

func _details(response: Dictionary):
 prices.clear()
 for p in response.get("product_details",[]):
  var offers = p.get("one_time_purchase_offer_details_list",[])
  if offers != null and offers.size() > 0:
   prices[p.product_id] = offers[0]
 changed.emit()

func request_api(path: String, body: Variant = null) -> Dictionary:
 if endpoint.is_empty() or token.is_empty(): return {}
 var http = HTTPRequest.new()
 http.timeout = 25
 http.max_redirects = 0
 add_child(http)
 var headers = PackedStringArray(["Authorization: Bearer "+token,"Content-Type: application/json"])
 var err = http.request(endpoint+path,headers,HTTPClient.METHOD_GET if body == null else HTTPClient.METHOD_POST,"" if body == null else JSON.stringify(body))
 if err != OK:
  http.queue_free()
  return {}
 var response = await http.request_completed
 http.queue_free()
 if response[0] != HTTPRequest.RESULT_SUCCESS: return {}
 if response[1] != 200 and not (response[1] == 409 and (path.begins_with("/api/cloud-save") or path == "/api/campaign/look")): return {}
 var data = JSON.parse_string(response[3].get_string_from_utf8())
 return data if data is Dictionary else {}

func account_request(url: String, recovery: String = "") -> Dictionary:
 if not url.begins_with("https://"): return {}
 var http = HTTPRequest.new()
 http.timeout = 25
 http.max_redirects = 0
 add_child(http)
 var path = "/api/account/register" if recovery.is_empty() else "/api/account/recover"
 var err = http.request(url.trim_suffix("/")+path,PackedStringArray(["Content-Type: application/json"]),HTTPClient.METHOD_POST,JSON.stringify({"recovery":recovery}))
 if err != OK:
  http.queue_free()
  return {}
 var response = await http.request_completed
 http.queue_free()
 if response[0] != HTTPRequest.RESULT_SUCCESS or response[1] != 200: return {}
 var data = JSON.parse_string(response[3].get_string_from_utf8())
 return data if data is Dictionary else {}

func refresh():
 var result = await request_api("/api/wallet")
 if result.is_empty():
  wallet = {}
  notice.emit("Não foi possível consultar a carteira online.")
 else: wallet = result
 changed.emit()

func purchase(sku: String):
 if client == null or not client.is_ready() or not prices.has(sku):
  notice.emit("Produto indisponível no Google Play.")
  return
 var offer = prices[sku]
 var result = client.purchase(sku,str(offer.get("purchase_option_id","")),str(offer.get("offer_id","")))
 if result.get("response_code",-1) != 0:
  notice.emit("Não foi possível iniciar a compra.")

func _purchases(response: Dictionary):
 if response.get("response_code",-1) != 0: return
 for p in response.get("purchases",[]):
  if p.get("purchase_state",0) != 1: continue
  var ids = p.get("product_ids",[])
  if ids.size() != 1 or not SKUS.has(ids[0]): continue
  var result = await request_api("/api/purchases/verify",{"sku":ids[0],"token":p.get("purchase_token","")})
  if result.is_empty():
   notice.emit("Compra aguardando verificação. Reconecte para tentar novamente.")
  else:
   wallet = result
   changed.emit()
   notice.emit("Compra verificada pelo servidor.")

func buy_item(id: String):
 if busy: return
 busy = true
 var result = await request_api("/api/store/buy",{"item":id})
 busy = false
 if result.is_empty(): notice.emit("Compra não concluída. Confira seu saldo online.")
 else:
  wallet = result
  changed.emit()
