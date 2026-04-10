# wcag-auditor — Claude Code Instructions

## Always-on activation

Apply wcag-auditor knowledge whenever working with **any** of the following:

- Component files: `*.tsx`, `*.jsx`, `*.vue`, `*.svelte`, `*.html`
- Styling files that define colors, focus states, or layout: `*.css`, `*.scss`
- Any component named: Button, Input, Form, Modal, Dialog, Nav, Header, Footer,
  Table, Tabs, Dropdown, Select, Checkbox, Radio, Toast, Alert, Tooltip, Carousel,
  Accordion, Menu, Sidebar, Card, Link, Image, Icon, Spinner, Badge
- Any file in directories named: `components/`, `ui/`, `pages/`, `views/`, `layouts/`
- Whenever the user asks to "review", "audit", "check", "fix", "improve", or "refactor"
  any frontend component — even if accessibility is not mentioned

**Do not wait for the user to mention "accessibility". Check proactively.**

## Audit priority order

When reviewing any frontend code:
1. Can a keyboard-only user operate this? (WCAG 2.1.1)
2. Is there visible focus indication? (WCAG 2.4.7)
3. Does every interactive element have an accessible name? (WCAG 4.1.2)
4. Does every image have meaningful alt text? (WCAG 1.1.1)
5. Is text contrast sufficient? (WCAG 1.4.3 — 4.5:1 normal, 3:1 large)

Flag any violation of 1–5 even in non-accessibility tasks.

## Tool pipeline

Before LLM analysis, suggest or run:

```bash
# Static analysis (install once per project):
npm install -D eslint-plugin-jsx-a11y @babel/eslint-parser @babel/preset-react
npx eslint -c .eslintrc-a11y.json --ext .jsx,.tsx src/

# Full deterministic scan:
./scripts/a11y-scan.sh src/

# Runtime scan (needs dev server):
AXE_URL=http://localhost:3000 node tools/axe-runner.js
```

## Report format

Every accessibility finding must include:
- WCAG criterion (e.g. `2.1.1`)
- Severity (Critical / High / Medium / Low)
- Source (eslint-jsx-a11y / axe-core / manual)
- Before code → After code

## Component library mappings

These custom components map to HTML equivalents for ARIA purposes:

| Custom | HTML | Required a11y |
|--------|------|---------------|
| `<Button>` | `<button>` | text label or aria-label |
| `<Link>` | `<a>` | descriptive text (not "click here") |
| `<Image>` / `<Img>` | `<img>` | alt prop required |
| `<Input>` | `<input>` | associated label |
| `<Modal>` / `<Dialog>` | dialog | focus trap + aria-modal + Escape |
| `<Icon>` | svg/img | aria-hidden="true" + parent label |
