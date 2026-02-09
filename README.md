# Idea Evaluator

Score and critique ideas across multiple dimensions: clarity, feasibility, originality, impact, and scope.

## Prerequisites

- Python 3.6+
- jq

## Install

```bash
./scripts/install.sh
```

## Usage

```bash
# Evaluate an idea
echo "A tool that generates .gitignore files" | ./scripts/run.sh

# JSON output
echo "Build a REST API generator" | ./scripts/run.sh --format json

# Markdown report
echo "Automate database migrations" | ./scripts/run.sh --format markdown

# Pipeline individual scripts
echo "My idea" | ./scripts/parse.sh | ./scripts/score.sh | ./scripts/format.sh --format text
```

## Test

```bash
./scripts/test.sh
```
