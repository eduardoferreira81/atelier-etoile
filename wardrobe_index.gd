extends RefCounted
# Content is immutable during a session. Ownership and favorites remain live.
var catalog: Array
var categories: Array
var translator
var indexes: Dictionary = {}

func _init(entries: Array, labels: Array, localizer):
 catalog = entries
 categories = labels
 translator = localizer

static func normalize(value: String) -> String:
 var result = value.to_lower().strip_edges()
 for pair in [["áàâãä","a"],["éèêë","e"],["íìîï","i"],["óòôõö","o"],["úùûü","u"],["ç","c"]]:
  for letter in pair[0]: result = result.replace(letter,pair[1])
 return result

func index_for_locale() -> Array:
 var locale = str(translator.locale)
 if indexes.has(locale): return indexes[locale]
 var groups: Array = []
 for _category in categories: groups.append([])
 for entry in catalog:
  var category = int(entry.cat)
  if category < 0 or category >= groups.size(): continue
  var name = translator.text(str(entry.name))
  var terms = [str(entry.name),name,translator.text(str(categories[category]))]
  for tag in entry.get("tags",[]):
   terms.append(str(tag))
   terms.append(translator.text(str(tag)))
  groups[category].append({"entry":entry,"name":normalize(name),"terms":normalize(" ".join(terms))})
 var sorted_groups: Array = []
 for group in groups:
  var named = group.duplicate()
  named.sort_custom(func(a,b):
   var comparison = str(a.name).naturalnocasecmp_to(str(b.name))
   return comparison < 0 if comparison != 0 else str(a.entry.id) < str(b.entry.id))
  sorted_groups.append({"catalog":group,"name":named})
 indexes[locale] = sorted_groups
 return sorted_groups

func search(category: int, query: String, owned: Array, favorites: Array, only_favorites: bool, by_name: bool) -> Array:
 if category < 0 or category >= categories.size(): return []
 var groups = index_for_locale()
 var rows: Array = groups[category].name if by_name else groups[category].catalog
 var ownership = {}
 var saved = {}
 for id in owned: ownership[id] = true
 if only_favorites:
  for id in favorites: saved[id] = true
 var needle = normalize(query)
 var result: Array = []
 for row in rows:
  var id = row.entry.id
  if not ownership.has(id) or (only_favorites and not saved.has(id)): continue
  if not needle.is_empty() and not str(row.terms).contains(needle): continue
  result.append(row.entry)
 return result
