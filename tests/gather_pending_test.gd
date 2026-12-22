extends SceneTree

func _initialize():
 var pending = preload("res://gather_pending.gd").new()
 var path = "user://test_gather_pending.cfg"
 assert(pending.write("account_a","flowers","abc",path))
 assert(pending.write("account_b","fabric","def",path))
 assert(pending.read("account_a",path).flowers == "abc")
 assert(pending.write("account_a","flowers","",path))
 assert(pending.read("account_a",path).is_empty())
 assert(pending.read("account_b",path).fabric == "def")
 assert(not pending.write("","flowers","abc",path))
 DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
 print("Gather pending persistence OK")
 quit()
