#!/usr/bin/env bash
# Manual validation only. Does not deploy, purchase, or schedule anything.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
out="${ATELIER_VALIDATION_DIR:-$(mktemp -d)}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
printf 'Resultados em %s\n' "$out"
run_check() {
  local name="$1"
  shift
  printf 'Verificando %s\n' "$name"
  if "$@" >"$out/$name.log" 2>&1; then
    printf 'OK %s\n' "$name"
  else
    printf 'FALHOU %s\n' "$name" >&2
    tail -40 "$out/$name.log" >&2
    return 1
  fi
}
run_check content python3 tools/build_content.py --check
run_check localization python3 tools/check_localization.py
run_check sprites python3 tools/check_sprite_frames.py
run_check hands python3 tools/build_hand_overlays.py --check
run_check thumbnails python3 tools/build_thumbnail_bounds.py --check
run_check godot bash tools/test_godot.sh
run_check server node --test server/*.test.mjs
run_check http node tools/test_http_integration.mjs
run_check web-build python3 web/build.py "$out/atelier.html"
run_check web node tests/web_test.js "$out/atelier.html"
run_check web-save node tests/save_store_test.js
printf 'Validação automatizada concluída. Android e revisão visual exigem verificações próprias.\n'
