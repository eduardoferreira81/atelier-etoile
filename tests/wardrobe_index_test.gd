extends SceneTree
const Index = preload("res://wardrobe_index.gd")

class Translator:
 var locale = "en"
 func text(value: String) -> String:
  if locale == "en":
   return {"Saia":"Skirt","Rosa":"Rose","Blusa":"Blouse"}.get(value,value)
  return value

func _initialize():
 call_deferred("run")

func run():
 var language = Translator.new()
 var entries = [
  {"id":"z","cat":0,"name":"Rosa","tags":["romântico"]},
  {"id":"a","cat":0,"name":"Saia","tags":["clássico"]},
  {"id":"b","cat":1,"name":"Blusa","tags":[]}]
 var index = Index.new(entries,["Saia","Blusa"],language)
 var owned = ["z","a","b"]
 assert(index.search(0,"romantico",owned,[],false,false)[0].id == "z")
 assert(index.search(0,"skirt",owned,[],false,false).size() == 2)
 assert(index.search(0,"",owned,["a"],true,false)[0].id == "a")
 assert(index.search(0,"",owned,[],false,true)[0].id == "z")
 assert(index.search(0,"",owned,[],false,false)[0].id == "z")
 owned.erase("z")
 assert(index.search(0,"",owned,[],false,false).size() == 1)
 language.locale = "pt-BR"
 assert(index.search(0,"skirt",owned,[],false,false).is_empty())
 assert(index.search(0,"saia",owned,[],false,false).size() == 1)
 language.locale = "en"
 assert(index.indexes.size() == 2)
 var large: Array = []
 var ids: Array = []
 for i in range(5000):
  var id = "item_%d" % i
  large.append({"id":id,"cat":i%5,"name":"Piece %d" % i,"tags":["sample"]})
  ids.append(id)
 var large_index = Index.new(large,["A","B","C","D","E"],language)
 var start = Time.get_ticks_usec()
 large_index.index_for_locale()
 var build_ms = (Time.get_ticks_usec()-start)/1000.0
 start = Time.get_ticks_usec()
 for i in range(30):
  assert(large_index.search(0,"sample",ids,[],false,true).size() == 1000)
 print("Wardrobe index 5000 items: build ms=",build_ms," 30 queries ms=",(Time.get_ticks_usec()-start)/1000.0)
 print("Wardrobe index tests passed")
 quit()
