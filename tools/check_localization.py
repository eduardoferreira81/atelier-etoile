"""Check English coverage for catalog IDs, story lines and choices."""
import json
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
print(f"Localization validated: {len(items)} items, {len(story)} stories, {len(ui)} UI entries")
