extends SceneTree

class Gate:
 extends RefCounted
 signal done(result: Dictionary)

class FakeStore:
 extends "res://play_store.gd"
 var gates: Dictionary = {}
 func request_http(base_url: String, _credential: String, path: String, _body: Variant) -> Dictionary:
  var gate = Gate.new()
  gates[base_url+path] = gate
  return await gate.done

func _initialize():
 call_deferred("run")

func run():
 var store = FakeStore.new()
 root.add_child(store)
 store.configure("https://a.example","a".repeat(24))
 var first = store.gates["https://a.example/api/wallet"]
 store.configure("https://b.example","b".repeat(24))
 var second = store.gates["https://b.example/api/wallet"]
 second.done.emit({"accountId":"b","balance":20})
 assert(store.wallet.accountId == "b")
 first.done.emit({"accountId":"a","balance":999})
 assert(store.wallet.accountId == "b" and store.wallet.balance == 20)
 store.buy_item("item")
 var purchase = store.gates["https://b.example/api/store/buy"]
 assert(store.busy)
 store.configure("https://c.example","c".repeat(24))
 assert(store.wallet.is_empty() and not store.busy)
 store.gates["https://c.example/api/wallet"].done.emit({"accountId":"c","balance":30})
 purchase.done.emit({"accountId":"b","balance":1})
 assert(store.wallet.accountId == "c" and store.wallet.balance == 30 and not store.busy)
 store.refresh()
 var old_refresh = store.gates["https://c.example/api/wallet"]
 store.buy_item("item")
 var newer = store.gates["https://c.example/api/store/buy"]
 newer.done.emit({"accountId":"c","balance":10,"revision":2})
 old_refresh.done.emit({"accountId":"c","balance":30,"revision":1})
 assert(store.wallet.balance == 10 and store.wallet.revision == 2)
 assert(not store.apply_wallet({"accountId":"other","balance":99,"revision":99}))
 store.queue_free()
 await process_frame
 print("Account session race tests passed")
 quit()
