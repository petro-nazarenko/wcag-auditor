#!/bin/bash
PLUGIN_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PASS=0; FAIL=0
echo "=================================================="
echo "  WCAG Auditor — Skill Evals"
echo "=================================================="
CASES=$(jq -c '.[]' "$PLUGIN_DIR/tests/evals.json")
while IFS= read -r case; do
  ID=$(echo "$case" | jq -r '.id')
  PROMPT=$(echo "$case" | jq -r '.prompt')
  echo -n "[$ID] "
  OUTPUT=$(claude --plugin-dir "$PLUGIN_DIR" -p "$PROMPT" --allowedTools Read 2>/dev/null)
  ALL_PASS=true
  while IFS= read -r assertion; do
    if ! echo "$OUTPUT" | grep -qi "$assertion"; then
      ALL_PASS=false
      echo "FAIL: missing '$assertion'"
    fi
  done < <(echo "$case" | jq -r '.assertions[]')
  if $ALL_PASS; then echo "PASS"; ((PASS++)); else ((FAIL++)); fi
done <<< "$CASES"
echo "--------------------------------------------------"
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ] && exit 0 || exit 1
