"""Check English coverage for catalog IDs, story lines and choices."""
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
def read(path):
    return json.loads((root / path).read_text())

content = read("content/game.json")
items = read("localization/catalog.en.json")
story = read("localization/story.en.json")
ui = read("localization/ui.json")
assert set(items) == {item["id"] for item in content["CATALOG"]}, "Catalog translation IDs differ"
assert all(isinstance(s, str) and s.strip() for s in items.values())
assert set(story) == set(content["MISSION_IDS"]), "Story translation IDs differ"
for id, mission in zip(content["MISSION_IDS"], content["MISSIONS"]):
    en = story[id]
    assert en["name"].strip() and en["text"].strip(), id
    assert len(en["dialogue"]) == len(mission["dialogue"]), id
    assert all(line.strip() for line in en["dialogue"]), id
    assert len(en.get("choices", [])) == len(mission.get("choices", [])), id
    assert all(len(choice) == 2 and all(v.strip() for v in choice)
               for choice in en.get("choices", [])), id
for key, entry in ui.items():
    assert all(isinstance(entry.get(locale), str) and entry[locale].strip()
               for locale in ("en", "pt-BR", "legacy")), key
formats = read("localization/formats.json")
for rule in formats:
    assert re.findall(r"%[ds]", rule["pt"]) == re.findall(r"%[ds]", rule["en"]), rule
world = read("localization/world.en.json")
for group, source in [("regions", content["REGIONS"]), ("home", content["HOME"]),
                      ("skills", content["ARENA_SKILLS"])]:
    assert {item["id"] for item in source} == set(world[group]), group
assert set(content["EVENTS"]) == set(world["events"])
assert {item["items"][0] for item in content["SETS"]} == set(world["sets"])
# Check literal UI labels. Interpolated text and content names have separate checks.
source = (root / "main.gd").read_text()
known = {entry["legacy"].casefold() for entry in ui.values()}
known.update(rule["pt"].casefold() for rule in formats)
patterns = [
    r'\b(?:button|label_at|notify)\(\s*"([^"\\]*)"\s*[,)]',
    r'\brow\(\s*\w+\s*,\s*"([^"\\]*)"\s*[,)]',
    r'\bbegin_view\(\s*"[^"]*"\s*,\s*"([^"\\]*)"\s*,\s*"([^"\\]*)"\s*\)',
]
missing = sorted({label for pattern in patterns for match in re.finditer(pattern, source)
                  for label in match.groups()
                  if len(label) > 2 and not label.startswith("ui.") and label.casefold() not in known})
assert not missing, f"Untranslated literal UI labels: {missing}"
print(f"Localization validated: {len(items)} items, {len(story)} stories, {len(ui)} UI entries")
