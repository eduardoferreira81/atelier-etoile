extends SceneTree
# Headless CPU and node-lifetime smoke test. GPU and Android timings require a device.
func _initialize():
 call_deferred("run")

func run():
 var scene = load("res://Main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 var normal = scene.style(Color("#423052"),Color("#a27e9f"))
 assert(normal == scene.style(Color("#423052"),Color("#a27e9f")))
 assert(normal != scene.style(Color("#67466d"),Color("#f5d5e7")))
 assert(normal != scene.style(Color("#423052"),Color("#a27e9f"),8))
 scene.open_wardrobe(-1)
 await process_frame
 await process_frame
 var orphan_start = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
 var times: Array = []
 for i in range(30):
  var start = Time.get_ticks_usec()
  scene.category = i % scene.State.CATEGORIES.size()
  scene.wardrobe_page = 0
  scene.wardrobe_view()
  times.append((Time.get_ticks_usec()-start)/1000.0)
  await process_frame
  await process_frame
 var orphan_end = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
 assert(scene.style_cache.size() < 100)
 times.sort()
 print("Wardrobe CPU build ms p50=",times[14]," p95=",times[28],
  " orphan nodes before=",orphan_start," after=",orphan_end,
  " static bytes=",int(Performance.get_monitor(Performance.MEMORY_STATIC)))
 assert(orphan_end <= orphan_start)
 scene.queue_free()
 await process_frame
 quit()
