#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: parse.sh [IDEA_TEXT]"
  echo "Extract and normalize idea text from input."
  echo "Reads from stdin if no argument given."
  echo "Outputs cleaned, single-line idea text to stdout."
}

if [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

if [ $# -ge 1 ] && [ "$1" != "-" ]; then
  INPUT="$*"
else
  INPUT=$(cat)
fi

# Normalize: trim whitespace, collapse newlines, remove leading bullets/numbers
echo "$INPUT" | python3 -c "
import sys, re
text = sys.stdin.read().strip()
# Remove markdown bullet points or numbered list prefixes
text = re.sub(r'^[\s]*[-*>]\s+', '', text, flags=re.MULTILINE)
text = re.sub(r'^[\s]*\d+\.\s+', '', text, flags=re.MULTILINE)
# Collapse whitespace
text = ' '.join(text.split())
print(text)
"
