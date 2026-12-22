extends SceneTree
const State = preload("res://game_state.gd")
const Transfer = preload("res://cloud_transfer.gd")
const SOURCE = "user://cloud_test_source.cfg"
const TARGET = "user://cloud_test_target.cfg"
const STAGE = "user://cloud_test_stage.cfg"
func _initialize():
 call_deferred("run")
func clean():
 for base in [SOURCE,TARGET,STAGE]:
  for suffix in ["",".bak",".tmp",".bak.tmp"]:
   var path = ProjectSettings.globalize_path(base+suffix)
   if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
func run():
 clean()
 var source = State.new()
 assert(source.home_apply("portrait"))
 assert(source.home_move("wall",Vector2(0.5,0.4)))
 source.coins = 781
 source.gems = 29
 assert(source.save(SOURCE)==OK)
 var snapshot = Transfer.snapshot(SOURCE)
 assert(not snapshot.is_empty() and snapshot.snapshot.begins_with("[storage]"))
 var summary = Transfer.preview_snapshot(snapshot.snapshot,snapshot.digest)
 assert(summary.coins == 781)
 var local = State.new()
 local.coins = 123
 local.owned.append("sapphire")
 var difference = Transfer.compare_snapshot(snapshot.snapshot,snapshot.digest,local.to_config())
 assert(difference.balances.any(func(b): return b.key == "coins" and b.local == 123 and b.remote == 781))
 assert(difference.differences.owned.local.has("sapphire"))
 assert(difference.changed.has("home_positions"))
 assert(Transfer.compare_snapshot(snapshot.snapshot,"invalid",local.to_config()).is_empty())
 assert(Transfer.preview_snapshot(snapshot.snapshot,"invalid").is_empty())
 var target = State.new()
 target.coins = 123
 assert(target.save(TARGET)==OK)
 assert(not Transfer.restore_snapshot(snapshot.snapshot,"bad",TARGET,STAGE))
 var check = State.new()
 assert(check.restore(TARGET) and check.coins==123)
 assert(Transfer.restore_snapshot(snapshot.snapshot,snapshot.digest,TARGET,STAGE))
 assert(check.restore(TARGET) and check.coins==781 and check.gems==29)
 assert(check.home_position("wall").is_equal_approx(Vector2(0.5,0.4)))
 assert(check.restore(TARGET+".bak") and check.coins==123)
 assert(not Transfer.restore_snapshot("broken","broken".sha256_text(),TARGET,STAGE))
 assert(check.restore(TARGET) and check.coins==781)
 var broken = FileAccess.open(TARGET,FileAccess.WRITE)
 broken.store_string("damaged primary")
 broken.close()
 var broken_backup = FileAccess.open(TARGET+".bak",FileAccess.WRITE)
 broken_backup.store_string("damaged backup")
 broken_backup.close()
 assert(not Transfer.restore_snapshot(snapshot.snapshot,snapshot.digest,TARGET,STAGE))
 assert(Transfer.restore_snapshot(snapshot.snapshot,snapshot.digest,TARGET,STAGE,true))
 assert(check.restore(TARGET) and check.coins==781)
 clean()
 print("Cloud transfer tests passed")
 quit()
