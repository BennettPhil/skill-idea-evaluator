#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  echo "Usage: run.sh [--format text|json|markdown] [IDEA_TEXT]"
  echo ""
  echo "Evaluate an idea across multiple quality dimensions."
  echo ""
  echo "Options:"
  echo "  --format FORMAT   Output format: text (default), json, markdown"
  echo "  --help            Show this help"
  echo ""
  echo "Reads from stdin if no idea text is given."
}

FORMAT="text"
ARGS=()

while [ $# -gt 0 ]; do
  case "$1" in
    --help) usage; exit 0 ;;
    --format) FORMAT="$2"; shift 2 ;;
    *) ARGS+=("$1"); shift ;;
  esac
done

if [ ${#ARGS[@]} -gt 0 ]; then
  INPUT="${ARGS[*]}"
else
  INPUT=$(cat)
fi

echo "$INPUT" | "$SCRIPT_DIR/parse.sh" | "$SCRIPT_DIR/score.sh" | "$SCRIPT_DIR/format.sh" --format "$FORMAT"
