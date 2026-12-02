#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

SKIP_VALIDATION=false
if [[ "${1:-}" == "--skip-validation" ]]; then
  SKIP_VALIDATION=true
elif [[ $# -gt 0 ]]; then
  echo "Uso: ./tool/build_apk.sh [--skip-validation]" >&2
  exit 64
fi

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter não encontrado. Instale o SDK e tente novamente." >&2
  exit 127
fi

if [[ ! -f android/app/build.gradle.kts ]]; then
  echo "Projeto Android ausente. Consulte docs/android.md." >&2
  exit 1
fi

VERSION="$(sed -n 's/^version:[[:space:]]*//p' pubspec.yaml | head -n 1)"
if [[ -z "$VERSION" ]]; then
  echo "Não foi possível ler a versão em pubspec.yaml." >&2
  exit 1
fi

flutter pub get

if [[ "$SKIP_VALIDATION" == false ]]; then
  dart analyze
  flutter test
fi

flutter build apk --release

SAFE_VERSION="${VERSION//+/-}"
OUTPUT_DIR="build/distribution"
APK_NAME="qmath-${SAFE_VERSION}-universal.apk"
mkdir -p "$OUTPUT_DIR"
cp build/app/outputs/flutter-apk/app-release.apk "$OUTPUT_DIR/$APK_NAME"

(
  cd "$OUTPUT_DIR"
  sha256sum "$APK_NAME" > "$APK_NAME.sha256"
)

printf '\nAPK gerado com sucesso:\n%s\n' "$ROOT_DIR/$OUTPUT_DIR/$APK_NAME"
printf 'SHA-256: %s\n' "$ROOT_DIR/$OUTPUT_DIR/$APK_NAME.sha256"
