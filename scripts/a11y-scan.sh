#!/usr/bin/env bash
# a11y-scan.sh — deterministic accessibility scanner
# Runs real tools when available, falls back to enhanced grep patterns
# Output: structured report to stdout, exit 1 if issues found
#
# Usage:
#   ./scripts/a11y-scan.sh [src_dir] [--json] [--fix]
#   ./scripts/a11y-scan.sh src/
#   ./scripts/a11y-scan.sh src/ --json > report.json

set -euo pipefail

SRC="${1:-src}"
OUTPUT_JSON=false
ISSUES=0
declare -a REPORT=()

for arg in "$@"; do
  [[ "$arg" == "--json" ]] && OUTPUT_JSON=true
done

# ─── Helpers ──────────────────────────────────────────────────────────────────

log()  { [[ "$OUTPUT_JSON" == false ]] && echo "$@"; }
warn() { [[ "$OUTPUT_JSON" == false ]] && echo "  [WARN] $*"; }

add_issue() {
  local severity="$1" wcag="$2" file="$3" line="$4" message="$5" source="$6"
  ISSUES=$((ISSUES + 1))
  REPORT+=("{\"severity\":\"$severity\",\"wcag\":\"$wcag\",\"file\":\"$file\",\"line\":\"$line\",\"message\":\"$message\",\"source\":\"$source\"}")
}

check_cmd() { command -v "$1" &>/dev/null; }

# ─── Phase 1A: eslint-plugin-jsx-a11y ─────────────────────────────────────────

run_eslint() {
  log ""
  log "━━━ Phase 1A: eslint-plugin-jsx-a11y ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  if ! check_cmd npx; then
    warn "npx not found — skipping eslint phase"
    return
  fi

  # Check if plugin is installed in project
  if [[ ! -d "node_modules/eslint-plugin-jsx-a11y" ]]; then
    warn "eslint-plugin-jsx-a11y not installed"
    warn "Install: npm install -D eslint-plugin-jsx-a11y @babel/eslint-parser @babel/preset-react"
    warn "Or add .eslintrc-a11y.json from this plugin and run: npx eslint -c .eslintrc-a11y.json --ext .jsx,.tsx $SRC"
    return
  fi

  local tmpconfig
  tmpconfig=$(mktemp /tmp/eslint-a11y-XXXXXX.json)
  cat > "$tmpconfig" <<'ESLINTEOF'
{
  "plugins": ["jsx-a11y"],
  "extends": ["plugin:jsx-a11y/recommended"],
  "parser": "@babel/eslint-parser",
  "parserOptions": {
    "requireConfigFile": false,
    "babelOptions": { "presets": ["@babel/preset-react"] }
  }
}
ESLINTEOF

  log "Running eslint-plugin-jsx-a11y on $SRC ..."
  local eslint_out
  eslint_out=$(npx eslint --no-eslintrc -c "$tmpconfig" --ext .jsx,.tsx "$SRC" --format json 2>/dev/null) || true
  rm -f "$tmpconfig"

  if [[ -z "$eslint_out" ]] || [[ "$eslint_out" == "[]" ]]; then
    log "  No jsx-a11y violations found."
    return
  fi

  # Parse JSON output
  echo "$eslint_out" | python3 -c "
import json, sys
data = json.load(sys.stdin)
for file_result in data:
    for msg in file_result.get('messages', []):
        if 'jsx-a11y' in msg.get('ruleId', ''):
            print(f\"{file_result['filePath']}:{msg['line']}:{msg['severity']}:{msg['ruleId']}:{msg['message']}\")
" 2>/dev/null | while IFS=: read -r file line sev rule message; do
    severity=$([[ "$sev" == "2" ]] && echo "High" || echo "Medium")
    log "  [$severity] $file:$line — $rule"
    log "    $message"
    add_issue "$severity" "4.1.2" "$file" "$line" "$rule: $message" "eslint-jsx-a11y"
  done

  log ""
}

# ─── Phase 1B: axe-cli ────────────────────────────────────────────────────────

run_axe() {
  local url="${AXE_URL:-}"
  log "━━━ Phase 1B: axe-core ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  if [[ -z "$url" ]]; then
    warn "Set AXE_URL to run axe-core: AXE_URL=http://localhost:3000 ./scripts/a11y-scan.sh"
    warn "Or run manually: npx axe http://localhost:3000 --reporter json"
    return
  fi

  if ! check_cmd npx; then
    warn "npx not found — skipping axe phase"
    return
  fi

  log "Running axe-core against $url ..."
  local axe_out
  axe_out=$(npx axe "$url" --reporter json 2>/dev/null) || true

  if [[ -z "$axe_out" ]]; then
    warn "axe-core returned no output (is the dev server running at $url?)"
    return
  fi

  echo "$axe_out" | python3 -c "
import json, sys
data = json.load(sys.stdin)
violations = data.get('violations', [])
for v in violations:
    impact = v.get('impact', 'unknown')
    severity = {'critical': 'Critical', 'serious': 'High', 'moderate': 'Medium', 'minor': 'Low'}.get(impact, 'Medium')
    wcag_tags = [t for t in v.get('tags', []) if t.startswith('wcag')]
    wcag = ', '.join(wcag_tags[:2]) if wcag_tags else 'WCAG'
    for node in v.get('nodes', []):
        selector = node.get('target', ['unknown'])[0]
        print(f\"{severity}|{wcag}|{selector}|{v['id']}|{v['description']}\")
" 2>/dev/null | while IFS='|' read -r severity wcag selector rule desc; do
    log "  [$severity] $wcag — $rule"
    log "    Element: $selector"
    log "    $desc"
    add_issue "$severity" "$wcag" "DOM:$selector" "-" "$rule: $desc" "axe-core"
  done

  log ""
}

# ─── Phase 1C: Enhanced grep (high S/N patterns only) ─────────────────────────

run_grep_scan() {
  log "━━━ Phase 1C: Static grep scan ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

  local extensions=(-name '*.tsx' -o -name '*.jsx' -o -name '*.html' -o -name '*.vue')
  local src_files
  src_files=$(find "$SRC" \( "${extensions[@]}" \) 2>/dev/null)

  if [[ -z "$src_files" ]]; then
    warn "No .tsx/.jsx/.html/.vue files found in $SRC"
    return
  fi

  # Pattern 1: img without alt (exclude comments and self-closing with alt)
  log "  Checking: <img> without alt attribute..."
  while IFS=: read -r file line content; do
    [[ -z "$file" ]] && continue
    # Skip lines that are comments
    [[ "$content" =~ ^[[:space:]]*/[/*] ]] && continue
    log "    [Critical] 1.1.1 — $file:$line"
    log "      $content"
    add_issue "Critical" "1.1.1" "$file" "$line" "img without alt attribute" "grep"
  done < <(grep -rn '<img' "$SRC" --include='*.tsx' --include='*.jsx' --include='*.html' --include='*.vue' 2>/dev/null \
    | grep -v 'alt=' | grep -v '^\s*//' || true)

  # Pattern 2: interactive div/span (more precise: has onClick but no role)
  log "  Checking: interactive <div>/<span> without role..."
  while IFS=: read -r file line content; do
    [[ -z "$file" ]] && continue
    # Skip if has role= on same line
    [[ "$content" =~ role= ]] && continue
    log "    [Critical] 2.1.1 — $file:$line"
    log "      $content"
    add_issue "Critical" "2.1.1" "$file" "$line" "onClick on div/span without role — not keyboard accessible" "grep"
  done < <(grep -rn 'onClick' "$SRC" --include='*.tsx' --include='*.jsx' 2>/dev/null \
    | grep -E '<(div|span)[^>]*onClick' | grep -v '^\s*//' || true)

  # Pattern 3: inputs without any label mechanism
  log "  Checking: inputs without label..."
  while IFS=: read -r file line content; do
    [[ -z "$file" ]] && continue
    [[ "$content" =~ type=\"hidden\"|type=\"submit\"|type=\"button\"|type=\"reset\" ]] && continue
    [[ "$content" =~ aria-label|aria-labelledby|id= ]] && continue
    log "    [High] 1.3.1 — $file:$line"
    log "      $content"
    add_issue "High" "1.3.1" "$file" "$line" "input without label association (no id=, aria-label, aria-labelledby)" "grep"
  done < <(grep -rn '<input' "$SRC" --include='*.tsx' --include='*.jsx' --include='*.html' 2>/dev/null \
    | grep -v '^\s*//' || true)

  # Pattern 4: outline:none/0 without :focus-visible replacement
  log "  Checking: outline:none without replacement..."
  while IFS=: read -r file line content; do
    [[ -z "$file" ]] && continue
    log "    [High] 2.4.7 — $file:$line"
    log "      $content"
    add_issue "High" "2.4.7" "$file" "$line" "outline removed — keyboard focus indicator lost" "grep"
  done < <(grep -rn 'outline\s*:\s*none\|outline\s*:\s*0\b' "$SRC" \
    --include='*.css' --include='*.scss' --include='*.tsx' --include='*.jsx' 2>/dev/null \
    | grep -v 'focus-visible\|^\s*//' | grep ':focus' || true)

  # Pattern 5: Missing lang on html element
  log "  Checking: <html> without lang..."
  while IFS=: read -r file line content; do
    [[ -z "$file" ]] && continue
    log "    [High] 3.1.1 — $file:$line"
    add_issue "High" "3.1.1" "$file" "$line" "<html> element missing lang attribute" "grep"
  done < <(grep -rn '<html' . --include='*.html' 2>/dev/null | grep -v 'lang=' || true)

  # Pattern 6: aria-hidden on focusable element
  log "  Checking: aria-hidden on interactive elements..."
  while IFS=: read -r file line content; do
    [[ -z "$file" ]] && continue
    [[ "$content" =~ tabIndex=\"-1\"|tabIndex=\{-1\} ]] && continue  # intentionally hidden
    log "    [Critical] 4.1.2 — $file:$line"
    log "      $content"
    add_issue "Critical" "4.1.2" "$file" "$line" "aria-hidden on focusable element — screen reader trap" "grep"
  done < <(grep -rn 'aria-hidden' "$SRC" --include='*.tsx' --include='*.jsx' 2>/dev/null \
    | grep -E '<(button|a|input|select|textarea)[^>]*aria-hidden' | grep -v 'true.*tabIndex.*-1\|^\s*//' || true)

  # Pattern 7: Positive tabIndex (breaks focus order)
  log "  Checking: positive tabIndex values..."
  while IFS=: read -r file line content; do
    [[ -z "$file" ]] && continue
    log "    [Medium] 2.4.3 — $file:$line"
    log "      $content"
    add_issue "Medium" "2.4.3" "$file" "$line" "positive tabIndex breaks natural focus order" "grep"
  done < <(grep -rn 'tabIndex=[{"].[1-9]' "$SRC" --include='*.tsx' --include='*.jsx' 2>/dev/null \
    | grep -v '^\s*//' || true)

  log ""
}

# ─── Run all phases ────────────────────────────────────────────────────────────

log "╔══════════════════════════════════════════════════════════════════════════╗"
log "║  wcag-auditor — deterministic scan                                      ║"
log "╚══════════════════════════════════════════════════════════════════════════╝"
log "  Source: $SRC"
log "  Date:   $(date '+%Y-%m-%d %H:%M')"
log ""

run_eslint
run_axe
run_grep_scan

# ─── Summary ──────────────────────────────────────────────────────────────────

log "━━━ Summary ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log "  Issues found: $ISSUES"
log "  Tool coverage: ~35% of all accessibility issues"
log "  Remaining:    Run wcag-auditor LLM analysis for context-dependent checks"
log ""

# ─── JSON output ──────────────────────────────────────────────────────────────

if [[ "$OUTPUT_JSON" == true ]]; then
  echo "{"
  echo "  \"scan_date\": \"$(date -u '+%Y-%m-%dT%H:%M:%SZ')\","
  echo "  \"source\": \"$SRC\","
  echo "  \"total_issues\": $ISSUES,"
  echo "  \"issues\": ["
  local sep=""
  for item in "${REPORT[@]}"; do
    echo "    $sep$item"
    sep=","
  done
  echo "  ]"
  echo "}"
fi

[[ $ISSUES -gt 0 ]] && exit 1 || exit 0
