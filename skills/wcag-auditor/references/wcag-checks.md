# WCAG 2.2 Code Checks Reference

## 1.1.1 Non-text Content (Level A)

**What to check:** All `<img>`, `<svg>`, `<canvas>`, `<video>` elements have meaningful alt text; decorative images use `alt=""`.

**Grep pattern:**
```bash
grep -rn '<img' src/ --include='*.tsx' --include='*.jsx' --include='*.html' | grep -v 'alt='
grep -rn 'alt=""' src/ --include='*.tsx' --include='*.jsx'
grep -rn '<svg' src/ --include='*.tsx' | grep -v 'aria-label\|aria-hidden\|role="img"'
```

**Fix example:**
```jsx
// Before
<img src="logo.png" />
<img src="decorative-bg.png" />

// After
<img src="logo.png" alt="Company Logo" />
<img src="decorative-bg.png" alt="" role="presentation" />
```

---

## 1.3.1 Info and Relationships (Level A)

**What to check:** Visual structure conveyed via semantic HTML (headings, lists, tables, landmarks). No fake headings styled with CSS only.

**Grep pattern:**
```bash
grep -rn 'fontSize.*24\|fontSize.*28\|fontSize.*32' src/ --include='*.tsx' --include='*.css'
grep -rn '<div.*heading\|<span.*title' src/ --include='*.tsx' --include='*.jsx'
grep -rn '<table' src/ --include='*.tsx' | head -20
```

**Fix example:**
```jsx
// Before
<div style={{fontSize: '24px', fontWeight: 'bold'}}>Section Title</div>

// After
<h2>Section Title</h2>
```

---

## 1.3.5 Identify Input Purpose (Level AA)

**What to check:** Form inputs for personal data use `autocomplete` attributes.

**Grep pattern:**
```bash
grep -rn 'type="email"\|type="tel"\|name=".*name\|name=".*phone' src/ --include='*.tsx' | grep -v 'autocomplete'
```

**Fix example:**
```jsx
// Before
<input type="email" name="email" />

// After
<input type="email" name="email" autocomplete="email" />
<input type="text" name="firstName" autocomplete="given-name" />
```

---

## 1.4.1 Use of Color (Level A)

**What to check:** Color is not the only means of conveying information (errors, required fields, links).

**Grep pattern:**
```bash
grep -rn 'color.*red\|color.*error\|border.*red' src/ --include='*.css' --include='*.tsx'
grep -rn 'required.*style\|error.*color' src/ --include='*.tsx'
```

**Fix example:**
```jsx
// Before — error shown only by red border
<input style={{borderColor: hasError ? 'red' : 'gray'}} />

// After — error shown by color + icon + text
<input
  style={{borderColor: hasError ? 'red' : 'gray'}}
  aria-invalid={hasError}
  aria-describedby={hasError ? 'error-msg' : undefined}
/>
{hasError && <span id="error-msg" role="alert">⚠ This field is required</span>}
```

---

## 1.4.3 Contrast Minimum (Level AA)

**What to check:** Normal text: 4.5:1 ratio. Large text (18pt/14pt bold): 3:1 ratio.

**Grep pattern:**
```bash
grep -rn 'color:.*#[0-9a-fA-F]\|color:.*rgb' src/ --include='*.css' --include='*.tsx'
grep -rn 'className.*text-gray-[3-5]00\|className.*text-slate-[3-5]00' src/ --include='*.tsx'
```

**Common failing combos:**
- `#767676` on white: 4.48:1 (FAILS AA for normal text)
- `#9CA3AF` (Tailwind gray-400) on white: 2.85:1 (FAILS)
- `#6B7280` (Tailwind gray-500) on white: 4.63:1 (PASSES)
- Light blue `#93C5FD` on white: 2.2:1 (FAILS)

**Fix example:**
```css
/* Before */
.subtitle { color: #9CA3AF; }  /* gray-400, 2.85:1 — FAIL */

/* After */
.subtitle { color: #4B5563; }  /* gray-600, 7.07:1 — PASS AAA */
```

---

## 1.4.4 Resize Text (Level AA)

**What to check:** Text can be resized up to 200% without loss of content. Use relative units (rem/em), not px for font sizes.

**Grep pattern:**
```bash
grep -rn 'font-size:.*px\|fontSize:.*[0-9]px' src/ --include='*.css' --include='*.tsx' | grep -v '1px\|2px'
```

**Fix example:**
```css
/* Before */
body { font-size: 16px; }
h1 { font-size: 32px; }

/* After */
body { font-size: 1rem; }
h1 { font-size: 2rem; }
```

---

## 1.4.10 Reflow (Level AA)

**What to check:** Content reflows at 320px width (400% zoom on 1280px screen) without horizontal scrolling.

**Grep pattern:**
```bash
grep -rn 'overflow.*hidden\|white-space.*nowrap\|min-width.*[3-9][0-9][0-9]px' src/ --include='*.css'
grep -rn 'width.*[5-9][0-9][0-9]px\|width.*[0-9][0-9][0-9][0-9]px' src/ --include='*.css'
```

**Fix example:**
```css
/* Before */
.container { min-width: 800px; }

/* After */
.container { min-width: 0; width: 100%; max-width: 800px; }
```

---

## 1.4.11 Non-text Contrast (Level AA)

**What to check:** UI components (buttons, inputs, icons) and graphical objects have 3:1 contrast against adjacent colors.

**Grep pattern:**
```bash
grep -rn 'border.*#[0-9a-fA-F]\|outline.*#[0-9a-fA-F]' src/ --include='*.css'
grep -rn 'className.*border-gray-[1-3]00' src/ --include='*.tsx'
```

**Fix example:**
```css
/* Before */
input { border: 1px solid #D1D5DB; }  /* gray-300 on white: 1.61:1 — FAIL */

/* After */
input { border: 1px solid #6B7280; }  /* gray-500 on white: 4.63:1 — PASS */
```

---

## 1.4.12 Text Spacing (Level AA)

**What to check:** No loss of content when: line-height ≥1.5, letter-spacing ≥0.12em, word-spacing ≥0.16em, paragraph spacing ≥2em.

**Grep pattern:**
```bash
grep -rn 'line-height:.*[01]\.' src/ --include='*.css' | grep -v '1\.[5-9]'
grep -rn 'overflow.*hidden' src/ --include='*.css'
```

---

## 2.1.1 Keyboard (Level A)

**What to check:** All interactive functionality operable via keyboard. No mouse-only event handlers.

**Grep pattern:**
```bash
grep -rn 'onClick' src/ --include='*.tsx' --include='*.jsx' -l
grep -rn 'onMouseEnter\|onMouseOver\|onMouseDown' src/ --include='*.tsx' | grep -v 'onFocus\|onKeyDown'
grep -rn '<div.*onClick\|<span.*onClick' src/ --include='*.tsx' --include='*.jsx'
```

**Fix example:**
```jsx
// Before — mouse-only
<div onClick={handleClick}>Click me</div>

// After — keyboard accessible
<button onClick={handleClick}>Click me</button>

// OR if must stay div:
<div
  role="button"
  tabIndex={0}
  onClick={handleClick}
  onKeyDown={(e) => (e.key === 'Enter' || e.key === ' ') && handleClick(e)}
>
  Click me
</div>
```

---

## 2.1.2 No Keyboard Trap (Level A)

**What to check:** Keyboard focus is never trapped in a component (except modals/dialogs where trap is intentional and Escape exits).

**Grep pattern:**
```bash
grep -rn 'tabIndex.*-1\|tabindex.*-1' src/ --include='*.tsx' --include='*.html'
grep -rn 'keydown\|keypress' src/ --include='*.tsx' | grep -v 'Escape\|Tab'
```

---

## 2.4.3 Focus Order (Level A)

**What to check:** Focus order follows logical reading/operation order. Avoid positive tabIndex values.

**Grep pattern:**
```bash
grep -rn 'tabIndex=[^{-]' src/ --include='*.tsx' | grep -v 'tabIndex={0}\|tabIndex={-1}'
grep -rn 'tabindex="[^0-]' src/ --include='*.html'
```

**Fix example:**
```jsx
// Before — breaks natural focus order
<button tabIndex={3}>Third</button>
<button tabIndex={1}>First</button>
<button tabIndex={2}>Second</button>

// After — use DOM order, rely on tabIndex=0
<button>First</button>
<button>Second</button>
<button>Third</button>
```

---

## 2.4.7 Focus Visible (Level AA)

**What to check:** Keyboard focus indicator is visible on all interactive elements. Never `outline: none` without replacement.

**Grep pattern:**
```bash
grep -rn 'outline.*none\|outline.*0' src/ --include='*.css' --include='*.tsx'
grep -rn ':focus.*outline' src/ --include='*.css'
```

**Fix example:**
```css
/* Before */
button:focus { outline: none; }

/* After */
button:focus-visible {
  outline: 3px solid #005FCC;
  outline-offset: 2px;
}
```

---

## 2.4.11 Focus Appearance (Level AA — WCAG 2.2 NEW)

**What to check:** Focus indicator has minimum area (perimeter × 2px), contrast ratio 3:1 between focused/unfocused states.

**Fix example:**
```css
/* WCAG 2.2 compliant focus style */
:focus-visible {
  outline: 3px solid #005FCC;     /* 3px × perimeter = large enough area */
  outline-offset: 2px;            /* Ensures visibility on dark backgrounds */
}
```

---

## 2.5.3 Label in Name (Level A)

**What to check:** Accessible name of control contains its visible text label.

**Grep pattern:**
```bash
grep -rn 'aria-label' src/ --include='*.tsx' | head -30
```

**Fix example:**
```jsx
// Before — aria-label doesn't match visible text
<button aria-label="Submit form">Send</button>

// After — aria-label contains visible text
<button aria-label="Send message">Send</button>
// OR simply:
<button>Send</button>
```

---

## 2.5.8 Target Size Minimum (Level AA — WCAG 2.2 NEW)

**What to check:** Interactive targets are at least 24×24 CSS pixels. Exception: inline text links, spacing compensates.

**Grep pattern:**
```bash
grep -rn 'width.*1[0-9]px\|height.*1[0-9]px' src/ --include='*.css' | grep -i 'button\|icon\|btn'
grep -rn 'className.*p-0\|className.*p-1\b' src/ --include='*.tsx' | grep -i 'button\|btn'
```

**Fix example:**
```css
/* Before */
.icon-btn { width: 16px; height: 16px; }

/* After */
.icon-btn {
  width: 24px;
  height: 24px;
  min-width: 24px;
  min-height: 24px;
}
```

---

## 3.2.1 On Focus (Level A)

**What to check:** Focus alone doesn't trigger context change (no auto-submit, no unexpected navigation).

**Grep pattern:**
```bash
grep -rn 'onFocus.*navigate\|onFocus.*submit\|onFocus.*window.location' src/ --include='*.tsx'
```

---

## 3.3.1 Error Identification (Level A)

**What to check:** Input errors are identified in text and described to the user.

**Grep pattern:**
```bash
grep -rn 'error\|invalid\|validation' src/ --include='*.tsx' | grep -v 'aria-invalid\|aria-describedby' | head -20
```

**Fix example:**
```jsx
// Before
<input className={hasError ? 'error' : ''} />

// After
<input
  aria-invalid={hasError ? 'true' : 'false'}
  aria-describedby={hasError ? 'email-error' : undefined}
/>
{hasError && (
  <span id="email-error" role="alert">
    Please enter a valid email address
  </span>
)}
```

---

## 4.1.2 Name, Role, Value (Level A)

**What to check:** All UI components have accessible name, role, and state/value information.

**Grep pattern:**
```bash
grep -rn '<div.*onClick\|<span.*onClick' src/ --include='*.tsx'
grep -rn 'aria-expanded\|aria-selected\|aria-checked' src/ --include='*.tsx'
grep -rn '<input' src/ --include='*.tsx' | grep -v 'aria-label\|id=' | head -20
```

---

## 4.1.3 Status Messages (Level AA)

**What to check:** Status messages (success, error, loading) programmatically determined via role or aria-live.

**Grep pattern:**
```bash
grep -rn 'toast\|snackbar\|notification\|alert\|success.*message' src/ --include='*.tsx' | grep -v 'role=\|aria-live'
```

**Fix example:**
```jsx
// Before
<div className="toast">{message}</div>

// After
<div className="toast" role="status" aria-live="polite" aria-atomic="true">
  {message}
</div>
```
