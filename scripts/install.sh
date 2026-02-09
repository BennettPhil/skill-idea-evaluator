#!/usr/bin/env bash
set -euo pipefail

echo "Checking dependencies for idea-evaluator..."

MISSING=0

check_cmd() {
  if command -v "$1" &>/dev/null; then
    echo "  [OK] $1"
  else
    echo "  [MISSING] $1 — $2"
    MISSING=1
  fi
}

check_cmd python3 "Required for text analysis. Install via your package manager."
check_cmd jq "Required for JSON output. Install: brew install jq / apt install jq"

if [ "$MISSING" -eq 1 ]; then
  echo ""
  echo "Some dependencies are missing. Install them and re-run this script."
  exit 1
fi

echo ""
echo "All dependencies satisfied."
