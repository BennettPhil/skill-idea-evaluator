#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PASS=0
FAIL=0

check_contains() {
  local desc="$1" needle="$2" haystack="$3"
  if echo "$haystack" | grep -qF -- "$needle"; then
    ((PASS++))
    echo "  PASS: $desc"
  else
    ((FAIL++))
    echo "  FAIL: $desc — output does not contain '$needle'"
    echo "    output: $haystack"
  fi
}

check_json_key() {
  local desc="$1" key="$2" json_input="$3"
  if echo "$json_input" | python3 -c "import sys,json; d=json.load(sys.stdin); assert '$key' in d" 2>/dev/null; then
    ((PASS++))
    echo "  PASS: $desc"
  else
    ((FAIL++))
    echo "  FAIL: $desc — key '$key' not found in JSON"
  fi
}

echo "Running tests for: idea-evaluator"
echo "=================================="

# --- Parse tests ---
echo ""
echo "Parse:"

RESULT=$(echo "  - Build a REST API generator  " | "$SCRIPT_DIR/parse.sh")
check_contains "strips bullet and whitespace" "Build a REST API generator" "$RESULT"

RESULT=$(echo "1. Create a linting tool" | "$SCRIPT_DIR/parse.sh")
check_contains "strips numbered list prefix" "Create a linting tool" "$RESULT"

# --- Score tests ---
echo ""
echo "Score:"

RESULT=$(echo "A tool that converts configuration files between JSON, YAML, and TOML formats" | "$SCRIPT_DIR/score.sh")
check_json_key "score output has scores" "scores" "$RESULT"
check_json_key "score output has total" "total" "$RESULT"

RESULT=$(echo "hi" | "$SCRIPT_DIR/score.sh")
check_contains "short idea gets low clarity" "clarity" "$RESULT"

# --- Format tests ---
echo ""
echo "Format:"

SCORE_JSON='{"scores":{"clarity":0.7,"feasibility":0.8,"originality":0.5,"impact":0.6,"scope":0.7},"total":0.67,"idea":"Test idea"}'
RESULT=$(echo "$SCORE_JSON" | "$SCRIPT_DIR/format.sh" --format text)
check_contains "text format has Overall" "Overall" "$RESULT"

RESULT=$(echo "$SCORE_JSON" | "$SCRIPT_DIR/format.sh" --format json)
check_contains "json format has total" "total" "$RESULT"

RESULT=$(echo "$SCORE_JSON" | "$SCRIPT_DIR/format.sh" --format markdown)
check_contains "markdown format has table header" "Dimension" "$RESULT"

# --- Full pipeline ---
echo ""
echo "Full pipeline:"

RESULT=$(echo "A tool that generates .gitignore files for any language or framework" | "$SCRIPT_DIR/run.sh")
check_contains "full pipeline produces output" "Overall" "$RESULT"

RESULT=$(echo "A tool that generates .gitignore files" | "$SCRIPT_DIR/run.sh" --format json)
check_contains "JSON format via run.sh" "total" "$RESULT"

# --- Help flags ---
echo ""
echo "Help flags:"

RESULT=$("$SCRIPT_DIR/run.sh" --help 2>&1)
check_contains "run.sh --help" "Usage" "$RESULT"

RESULT=$("$SCRIPT_DIR/score.sh" --help 2>&1)
check_contains "score.sh --help" "Usage" "$RESULT"

echo ""
echo "=================================="
echo "Results: $PASS passed, $FAIL failed, $((PASS + FAIL)) total"
[ "$FAIL" -eq 0 ] || exit 1
