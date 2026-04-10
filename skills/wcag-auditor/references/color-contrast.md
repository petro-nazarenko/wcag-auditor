# Color Contrast Reference

## WCAG Contrast Requirements

### Level AA (Legal Minimum)
| Text Type | Minimum Ratio |
|-----------|--------------|
| Normal text (< 18pt / < 14pt bold) | **4.5:1** |
| Large text (≥ 18pt OR ≥ 14pt bold) | **3:1** |
| UI components (buttons, inputs, icons) | **3:1** |
| Graphical objects (charts, icons) | **3:1** |

> 18pt = 24px. 14pt bold = ~18.67px bold.

### Level AAA (Best Practice)
| Text Type | Minimum Ratio |
|-----------|--------------|
| Normal text | **7:1** |
| Large text | **4.5:1** |

### Exemptions (no requirement)
- Disabled/inactive UI components
- Purely decorative content
- Logotypes / brand marks

---

## Luminance Formula

Relative luminance L = 0.2126 × R + 0.7152 × G + 0.0722 × B

Where for each channel value (0–1):
- If val ≤ 0.04045: channel = val / 12.92
- Else: channel = ((val + 0.055) / 1.055) ^ 2.4

Contrast ratio = (L1 + 0.05) / (L2 + 0.05) where L1 is the lighter color.

**Quick JS implementation:**
```javascript
function getLuminance(hex) {
  const rgb = parseInt(hex.slice(1), 16)
  const r = (rgb >> 16) & 0xff
  const g = (rgb >> 8) & 0xff
  const b = (rgb >> 0) & 0xff
  const toLinear = c => {
    const s = c / 255
    return s <= 0.04045 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4)
  }
  return 0.2126 * toLinear(r) + 0.7152 * toLinear(g) + 0.0722 * toLinear(b)
}

function getContrastRatio(hex1, hex2) {
  const l1 = getLuminance(hex1)
  const l2 = getLuminance(hex2)
  const lighter = Math.max(l1, l2)
  const darker = Math.min(l1, l2)
  return (lighter + 0.05) / (darker + 0.05)
}

// Example:
getContrastRatio('#767676', '#ffffff')  // → 4.48 (FAILS AA normal text)
getContrastRatio('#595959', '#ffffff')  // → 7.0 (PASSES AAA)
```

---

## Common Failing Color Combinations

### Gray on White (very common fail)
| Color | Hex | Ratio on White | AA Normal | AA Large |
|-------|-----|---------------|-----------|----------|
| gray-300 | `#D1D5DB` | 1.61:1 | FAIL | FAIL |
| gray-400 | `#9CA3AF` | 2.85:1 | FAIL | FAIL |
| gray-500 | `#6B7280` | 4.63:1 | PASS | PASS |
| gray-600 | `#4B5563` | 7.07:1 | PASS AAA | PASS AAA |
| gray-700 | `#374151` | 10.68:1 | PASS AAA | PASS AAA |

### Tailwind Colors That Commonly Fail on White
```
text-gray-400     → 2.85:1  FAIL
text-gray-300     → 1.61:1  FAIL
text-blue-400     → 3.24:1  FAIL (normal), PASS (large)
text-blue-300     → 2.08:1  FAIL
text-green-400    → 2.52:1  FAIL
text-yellow-400   → 1.73:1  FAIL
text-red-400      → 3.10:1  FAIL (normal), PASS (large)
text-orange-400   → 2.39:1  FAIL
text-purple-400   → 3.73:1  FAIL (normal), PASS (large)
text-pink-400     → 3.01:1  FAIL (normal), PASS (large)

SAFE on white:
text-gray-600+    → 7.07:1+  PASS AA
text-blue-700     → 6.26:1   PASS AA
text-blue-800     → 9.18:1   PASS AAA
text-green-700    → 6.14:1   PASS AA
text-red-700      → 5.91:1   PASS AA
```

### Brand Colors That Typically Fail
- Yellow (#FFD700) on white: 1.28:1 — always fails
- Light blue (#93C5FD) on white: 2.20:1 — fails
- Mint green (#6EE7B7) on white: 1.87:1 — fails
- Light purple (#C4B5FD) on white: 2.09:1 — fails

---

## CSS Audit Patterns

### Custom property audit
```bash
# Find all CSS custom property color usages
grep -rn 'color:.*var(--' src/ --include='*.css' --include='*.scss'
grep -rn '--color-\|--text-\|--fg-\|--bg-' src/ --include='*.css' | head -30

# Find potential contrast issues in design tokens
grep -rn 'gray\|muted\|subtle\|placeholder\|disabled' src/ --include='*.css' --include='*.ts'
```

### Tailwind config audit
```bash
# Check custom colors in tailwind config
cat tailwind.config.js | grep -A 100 'colors:'
# Test each custom color against its background
```

### Inline style audit
```bash
grep -rn 'style=.*color\|style={{.*color' src/ --include='*.tsx' --include='*.jsx'
```

---

## Tools for Contrast Checking

| Tool | Platform | How to use |
|------|----------|-----------|
| **axe DevTools** | Browser extension | Run on any page, catches contrast fails automatically |
| **Colour Contrast Analyser** | Desktop app | Eyedropper to sample any pixel on screen |
| **Chrome DevTools** | Browser | Inspect element → Accessibility → contrast ratio in color picker |
| **Firefox Accessibility Inspector** | Browser | Flags all contrast issues in a page scan |
| **Stark** | Figma/Sketch plugin | Check contrast in design phase |
| **WebAIM Contrast Checker** | Web | webaim.org/resources/contrastchecker |

---

## Fix Patterns

### Pattern 1: Darken the text color
```css
/* Before */
.subtitle { color: #9CA3AF; }  /* 2.85:1 — FAIL */

/* After */
.subtitle { color: #4B5563; }  /* 7.07:1 — PASS AAA */
```

### Pattern 2: Increase font size to qualify as "large text"
```css
/* Before — fails at 4.48:1 for normal text */
.note {
  color: #767676;
  font-size: 14px;
}

/* After — qualifies as large text at 18px bold, 3:1 passes */
.note {
  color: #767676;
  font-size: 18px;
  /* OR */
  font-size: 14px;
  font-weight: bold;
}
```

### Pattern 3: Add background color to increase contrast
```css
/* Before */
.badge { color: #9CA3AF; background: white; }

/* After */
.badge { color: #374151; background: #F3F4F6; }
```

### Pattern 4: Use text shadow for colored text on gradients
```css
/* Gradient backgrounds make contrast verification tricky */
.hero-text {
  color: white;
  text-shadow: 0 1px 3px rgba(0, 0, 0, 0.8);  /* Ensures readability on any gradient point */
}
```

### Pattern 5: CSS custom property swap
```css
:root {
  /* Audit these values: */
  --color-muted: #9CA3AF;      /* 2.85:1 — FAIL */

  /* Replace with: */
  --color-muted: #6B7280;      /* 4.63:1 — PASS AA */
}
```

---

## Dark Mode Contrast

Dark mode introduces different failure patterns:

```css
/* Light mode: fine */
.text { color: #374151; }  /* on white: 10.68:1 PASS */

/* Dark mode: check separately */
@media (prefers-color-scheme: dark) {
  .text { color: #D1D5DB; }  /* on #111827: 13.78:1 PASS */
  /* NOT: color: #6B7280 — on dark bg may fail */
}
```

**Grep for dark mode contrast issues:**
```bash
grep -rn 'prefers-color-scheme.*dark\|dark:text-\|dark:bg-' src/ --include='*.css' --include='*.tsx'
```

---

## Reporting Contrast Issues

When reporting, always include:
1. Element and selector
2. Foreground color (hex)
3. Background color (hex)
4. Calculated ratio
5. Required ratio (AA or AAA)
6. PASS/FAIL verdict
7. Suggested fix color + new ratio
