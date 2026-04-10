---
name: wcag-auditor
description: >
  Use this skill for ANY accessibility or WCAG task. Triggers on: WCAG 2.2 AA/AAA compliance checks,
  ARIA roles audit, color contrast ratio detection, screen reader compatibility, keyboard navigation,
  focus management, alt text audit, semantic HTML review, accessibility fix suggestions, a11y code review,
  enterprise frontend audit, government tech compliance, e-commerce accessibility, or any mention of
  "accessibility", "a11y", "WCAG", "ARIA", "screen reader", "color contrast", "tab order", or "ADA compliance".
  Always use this skill when the user wants to audit, fix, or improve accessibility in any frontend codebase.
---

# WCAG Auditor Skill

## Quick Decision Tree

1. **Full codebase audit?** → Run grep patterns from references/audit-checklist.md
2. **ARIA roles issue?** → references/aria-roles.md
3. **Color contrast?** → references/color-contrast.md
4. **Screen reader?** → references/screen-reader.md
5. **Auto-fix suggestions?** → references/fix-suggestions.md

## Audit Workflow

### Step 1 — Detect scope
```bash
# Scan for accessibility issues
grep -r 'onClick' src/ --include='*.tsx' --include='*.jsx' -l | head -20
grep -rn 'alt=""' src/ --include='*.tsx' --include='*.jsx'
grep -rn 'role=' src/ --include='*.tsx' --include='*.jsx'
grep -rn 'aria-' src/ --include='*.tsx' --include='*.jsx' | wc -l
find src/ -name '*.tsx' -o -name '*.jsx' | xargs grep -l 'tabIndex' 2>/dev/null
```

### Step 2 — Read relevant reference
Based on the issue type, read the appropriate file from references/.

### Step 3 — Deliver structured report
Format: **Issue → WCAG criterion → Severity → Fix**

### Severity levels
- **Critical** (WCAG A): blocks screen reader users entirely
- **High** (WCAG AA): fails legal compliance threshold
- **Medium** (WCAG AA): degraded experience
- **Low** (WCAG AAA): best practice improvement

### Step 4 — Provide fixes
Always include: before code → after code → WCAG criterion reference.
