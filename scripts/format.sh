#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: format.sh [--format text|json|markdown] [FILE]"
  echo "Format evaluation results for display."
  echo "Reads JSON score data from stdin if no file given."
}

FORMAT="text"
FILE=""

while [ $# -gt 0 ]; do
  case "$1" in
    --help) usage; exit 0 ;;
    --format) FORMAT="$2"; shift 2 ;;
    *) FILE="$1"; shift ;;
  esac
done

if [ -n "$FILE" ] && [ "$FILE" != "-" ]; then
  INPUT=$(cat "$FILE")
else
  INPUT=$(cat)
fi

echo "$INPUT" | python3 -c "
import sys, json

fmt = '$FORMAT'
data = json.loads(sys.stdin.read())
scores = data['scores']
total = data['total']
idea = data.get('idea', '')

def bar(val, width=20):
    filled = int(val * width)
    return '#' * filled + '-' * (width - filled)

def grade(val):
    if val >= 0.8: return 'Excellent'
    if val >= 0.6: return 'Good'
    if val >= 0.4: return 'Fair'
    if val >= 0.2: return 'Weak'
    return 'Poor'

if fmt == 'json':
    print(json.dumps(data, indent=2))

elif fmt == 'markdown':
    print(f'## Idea Evaluation')
    print(f'')
    print(f'> {idea}')
    print(f'')
    print(f'| Dimension | Score | Rating |')
    print(f'|-----------|-------|--------|')
    for dim, val in scores.items():
        print(f'| {dim.capitalize():12s} | {val:.2f} | {grade(val)} |')
    print(f'')
    print(f'**Overall Score: {total:.2f} ({grade(total)})**')

elif fmt == 'text':
    print(f'Idea: {idea}')
    print(f'')
    for dim, val in scores.items():
        print(f'  {dim.capitalize():12s} [{bar(val)}] {val:.2f} ({grade(val)})')
    print(f'')
    print(f'  Overall: {total:.2f} ({grade(total)})')

else:
    print(f'Error: unknown format: {fmt}', file=sys.stderr)
    sys.exit(1)
"
