#!/usr/bin/env bash
set -euo pipefail
godot="${GODOT:-godot}"
temporary="$(mktemp -d)"
trap 'rm -rf "$temporary"' EXIT
for test in account_vault_test experience_test region_test save_store_test style_test cloud_test navigation_test performance_test wardrobe_test wardrobe_index_test play_session_test purchase_preview_test gallery_test progression_simulation gather_pending_test campaign_offers_test; do
  log="$temporary/$test.log"
  echo "Godot: $test"
  if ! XDG_DATA_HOME="$temporary/$test" timeout 120 "$godot" --headless --script "res://tests/$test.gd" >"$log" 2>&1; then
    cat "$log"
    exit 1
  fi
  cat "$log"
  if grep -Eq 'SCRIPT ERROR:|ERROR:|Assertion failed' "$log"; then
    exit 1
  fi
done
