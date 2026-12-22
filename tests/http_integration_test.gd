extends SceneTree

func _initialize():
 call_deferred("run")

func run():
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 scene.play_store.endpoint = OS.get_environment("ATELIER_TEST_ENDPOINT")
 scene.play_store.token = OS.get_environment("ATELIER_TEST_TOKEN")
 await scene.play_store.refresh()
 assert(not scene.play_store.wallet.is_empty())
 var data = await scene.play_store.request_api("/api/campaign")
 assert(not data.is_empty() and int(data.energy) == 30)
 assert(scene.set_online_inventory(data))
 var body = {"mission":"invitation","look":scene.online_loadout.look.duplicate()}
 var path = "/api/campaign/play"
 var account = str(scene.play_store.wallet.accountId)
 var request_id = "a".repeat(32)
 var key = "attempt_"+(path+JSON.stringify(body)).sha256_text()
 var record = {"id":request_id,"path":path,"body":body}
 assert(scene.gather_pending.write(account,key,JSON.stringify(record)))
 var sent = body.duplicate(true)
 sent.requestId = request_id
 var first = await scene.play_store.request_api(path,sent)
 assert(not first.is_empty() and int(first.state.energy) == 27)
 scene.online_pending_view()
 await scene.online_pending_resume(record)
 assert(scene.screen == "result" and scene.last_result.online_campaign)
 assert(scene.gather_pending.read_attempts(account).is_empty())
 var recovered = await scene.play_store.request_api("/api/campaign")
 assert(int(recovered.energy) == 27 and recovered.coins == first.state.coins)
 var gather = {"action":"gather","item":"flowers","requestId":"b".repeat(32)}
 var collected = await scene.play_store.request_api("/api/campaign/reward",gather)
 var repeated = await scene.play_store.request_api("/api/campaign/reward",gather)
 assert(not collected.is_empty() and collected.energy == repeated.energy and collected.flowers == repeated.flowers)
 var duel = await scene.online_attempt_request("/api/campaign/arena",{"mission":"invitation","look":body.look,"skills":[],"rounds":[null,null,null]})
 assert(not duel.is_empty() and int(duel.state.energy) == 23)
 assert(scene.gather_pending.read_attempts(account).is_empty())
 var arena_path = "/api/campaign/arena"
 var arena_body = {"mission":"invitation","look":body.look,"skills":[],"rounds":[null,null,null]}
 var arena_record = {"id":"c".repeat(32),"path":arena_path,"body":arena_body}
 var arena_key = "attempt_"+(arena_path+JSON.stringify(arena_body)).sha256_text()
 assert(scene.gather_pending.write(account,arena_key,JSON.stringify(arena_record)))
 var arena_sent = arena_body.duplicate(true)
 arena_sent.requestId = arena_record.id
 var arena_first = await scene.play_store.request_api(arena_path,arena_sent)
 assert(int(arena_first.state.energy) == 21)
 scene.online_pending_view()
 await scene.online_pending_resume(arena_record)
 assert(scene.screen == "result" and scene.last_result.online_arena)
 var arena_recovered = await scene.play_store.request_api("/api/campaign")
 assert(int(arena_recovered.energy) == 21 and arena_recovered.seals == arena_first.state.seals)
 scene.queue_free()
 await process_frame
 print("Godot HTTP recovery integration passed")
 quit()
