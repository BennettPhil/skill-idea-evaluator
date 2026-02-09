#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: score.sh [IDEA_TEXT]"
  echo "Score an idea across multiple dimensions."
  echo "Reads from stdin if no argument given."
  echo "Outputs JSON with dimension scores."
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

echo "$INPUT" | python3 -c "
import sys, json, re, math

text = sys.stdin.read().strip()
words = text.split()
word_count = len(words)
sentences = [s.strip() for s in re.split(r'[.!?]+', text) if s.strip()]
sentence_count = max(len(sentences), 1)

# Clarity: based on length, sentence structure, specificity
clarity = 0.0
if word_count >= 5:
    clarity += 0.3
if word_count >= 10:
    clarity += 0.2
if word_count >= 20:
    clarity += 0.1
# Penalize very short ideas
if word_count < 3:
    clarity = 0.1
# Bonus for specific technical terms
tech_terms = ['api', 'tool', 'generate', 'convert', 'parse', 'analyze', 'validate',
              'format', 'build', 'create', 'automate', 'detect', 'transform', 'monitor',
              'deploy', 'test', 'debug', 'optimize', 'integrate', 'compile']
matches = sum(1 for w in words if w.lower() in tech_terms)
clarity += min(matches * 0.1, 0.3)
clarity = min(clarity, 1.0)

# Feasibility: ideas that mention concrete actions/tools score higher
feasibility = 0.5  # baseline
action_words = ['convert', 'generate', 'parse', 'validate', 'format', 'translate',
                'build', 'create', 'check', 'lint', 'scan', 'extract', 'transform']
if any(w.lower() in action_words for w in words):
    feasibility += 0.3
if word_count > 5 and sentence_count >= 1:
    feasibility += 0.1
# Penalize extremely ambitious ideas
ambitious = ['ai', 'machine learning', 'blockchain', 'real-time', 'distributed']
if any(term in text.lower() for term in ambitious):
    feasibility -= 0.1
feasibility = max(0.1, min(feasibility, 1.0))

# Originality: harder to measure heuristically, use variety of vocab
unique_words = len(set(w.lower() for w in words))
vocab_ratio = unique_words / max(word_count, 1)
originality = min(vocab_ratio + 0.2, 1.0)
# Generic ideas score lower
generic = ['todo', 'hello world', 'calculator', 'weather app', 'best idea']
if any(g in text.lower() for g in generic):
    originality = max(originality - 0.3, 0.1)

# Impact: based on practical utility signals
impact = 0.4  # baseline
utility_words = ['save', 'automate', 'reduce', 'improve', 'faster', 'easier',
                 'prevent', 'detect', 'fix', 'help', 'simplify', 'streamline']
if any(w.lower() in utility_words for w in words):
    impact += 0.3
if word_count >= 15:
    impact += 0.1
impact = min(impact, 1.0)

# Scope: penalize too short (trivial) or too long (overscoped)
scope = 0.5
if 10 <= word_count <= 50:
    scope = 0.8
elif 5 <= word_count < 10:
    scope = 0.6
elif word_count > 50:
    scope = 0.5  # might be overscoped
elif word_count < 5:
    scope = 0.3  # too vague

# Weighted total
total = (clarity * 0.25 + feasibility * 0.25 + originality * 0.20 +
         impact * 0.20 + scope * 0.10)

result = {
    'scores': {
        'clarity': round(clarity, 2),
        'feasibility': round(feasibility, 2),
        'originality': round(originality, 2),
        'impact': round(impact, 2),
        'scope': round(scope, 2)
    },
    'total': round(total, 2),
    'word_count': word_count,
    'idea': text
}

print(json.dumps(result, indent=2))
"
