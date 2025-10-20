#!/usr/bin/env bash
set -euo pipefail

# Build script for Theos rootless tweak package
# - Checks for Theos environment
# - Builds a rootless .deb into packages/

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"/.. && pwd)"
cd "$PROJECT_ROOT"

if [[ -z "${THEOS:-}" ]]; then
  if [[ -d "$HOME/theos" ]]; then
    export THEOS="$HOME/theos"
    echo "[info] THEOS not set. Using $THEOS"
  else
    echo "[error] THEOS not found. Please install Theos and set THEOS environment variable (e.g., export THEOS=\"$HOME/theos\")." >&2
    echo "        Installation guide: https://theos.dev/docs/installation" >&2
    exit 1
  fi
fi

export THEOS_PACKAGE_SCHEME=rootless

echo "[info] Cleaning previous build artifacts..."
make clean >/dev/null || true

echo "[info] Building package (rootless)..."
make package

if compgen -G "packages/*.deb" > /dev/null; then
  echo "[success] Build finished. Generated packages:"
  ls -1 packages/*.deb
else
  echo "[error] Build did not produce a .deb in packages/." >&2
  exit 2
fi
