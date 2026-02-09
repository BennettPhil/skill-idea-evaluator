---
name: idea-evaluator
description: Score and critique ideas across multiple dimensions like feasibility, originality, impact, and clarity.
version: 0.1.0
license: Apache-2.0
---

# Idea Evaluator

A composable set of shell scripts that evaluate ideas across multiple quality dimensions, producing structured scores and actionable feedback.

## Purpose

Not all ideas are created equal. This skill helps assess ideas systematically by scoring them on feasibility, originality, impact, clarity, and scope. It produces both a numeric score and written feedback, making it useful for prioritizing backlogs, filtering brainstorming output, or improving idea descriptions before submission.

## Scripts Overview

| Script | Description |
|--------|-------------|
| `scripts/run.sh` | Main entry point — evaluates an idea and outputs a full report |
| `scripts/parse.sh` | Extracts and normalizes idea text from various input formats |
| `scripts/score.sh` | Computes dimension scores using heuristic analysis |
| `scripts/format.sh` | Formats evaluation results as text, JSON, or markdown |
| `scripts/install.sh` | Checks for required dependencies |
| `scripts/test.sh` | Validates with sample ideas |

## Pipeline Examples

```bash
# Evaluate a single idea
echo "A tool that generates .gitignore files" | ./scripts/run.sh

# Get JSON output
echo "Build a REST API generator" | ./scripts/run.sh --format json

# Score only (no feedback)
echo "Add dark mode to the app" | ./scripts/score.sh

# Pipeline: parse from file, score, format as markdown
cat ideas.txt | ./scripts/parse.sh | ./scripts/score.sh | ./scripts/format.sh --format markdown
```

## Inputs and Outputs

All scripts read from stdin or accept text as arguments. Output goes to stdout. The `--format` flag controls output format (text, json, markdown).

## Scoring Dimensions

| Dimension | Description | Weight |
|-----------|-------------|--------|
| Clarity | How well-defined and understandable is the idea? | 25% |
| Feasibility | Can this realistically be built? | 25% |
| Originality | Does this bring something new? | 20% |
| Impact | How useful would this be if built? | 20% |
| Scope | Is the scope appropriate (not too big, not trivial)? | 10% |
