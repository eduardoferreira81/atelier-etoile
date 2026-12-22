#!/usr/bin/env bash
# Read-only checks for a local Godot Android debug export.
set -u
missing=0
check() {
  if "$@"; then
    return 0
  fi
  printf 'PENDENTE %s\n' "$description"
  missing=$((missing+1))
}
description="Godot disponível"
check test -x "$(command -v "${GODOT:-godot}" || true)"
version="${GODOT_VERSION:-4.8}"
templates="${GODOT_EXPORT_TEMPLATES:-${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${version}.stable}"
description="Template Android em $templates"
check test -f "$templates/android_source.zip"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
description="Android SDK com platform-tools"
check test -n "$sdk" -a -x "$sdk/platform-tools/adb"
description="Android SDK com plataformas instaladas"
check test -d "$sdk/platforms"
description="Android SDK com build-tools"
check test -d "$sdk/build-tools"
description="JDK com javac"
if [[ -n "${JAVA_HOME:-}" ]]; then
  check test -x "$JAVA_HOME/bin/javac"
else
  check test -x "$(command -v javac || true)"
fi
description="Keystore de depuração configurado"
check test -f "${ATELIER_DEBUG_KEYSTORE:-$HOME/.android/debug.keystore}"
if ((missing)); then
  printf '%d pré-requisitos pendentes. Configure também os caminhos no editor Godot.\n' "$missing"
  exit 1
fi
printf 'Pré-requisitos encontrados. A configuração do editor ainda será validada na exportação.\n'
