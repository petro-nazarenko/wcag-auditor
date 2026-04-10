# Screen Reader Compatibility Reference

## Screen Reader + Browser Combinations

| Screen Reader | Primary Browser | Platform | Market Share |
|--------------|----------------|----------|-------------|
| **NVDA** | Firefox (or Chrome) | Windows (free) | ~40% desktop |
| **JAWS** | Chrome (enterprise) | Windows (paid) | ~30% desktop |
| **VoiceOver** | Safari | macOS / iOS | macOS: ~10%, iOS: dominant |
| **TalkBack** | Chrome | Android | Dominant on Android |
| **Narrator** | Edge | Windows (built-in) | Growing |
| **Orca** | Firefox | Linux | Linux accessibility |

**Testing priority:** NVDA+Firefox → VoiceOver+Safari → JAWS+Chrome → TalkBack+Chrome

---

## ARIA Live Regions

Live regions announce dynamic content changes to screen readers without requiring focus.

### aria-live values
```jsx
// polite — waits for user to be idle (use for most updates)
<div aria-live="polite" aria-atomic="true">
  {statusMessage}
</div>

// assertive — interrupts immediately (use for errors/warnings only)
<div aria-live="assertive" aria-atomic="true">
  {errorMessage}
</div>

// off — default, no announcements
```

### aria-atomic
- `true`: announce the entire region as one unit
- `false`: announce only the changed part (can be confusing)

### aria-relevant (use sparingly)
```jsx
// Default: additions text (new text added)
// Options: additions, removals, text, all
<div aria-live="polite" aria-relevant="additions text">
  {log}
</div>
```

### Common patterns
```jsx
// Success message after form submit
function FormSuccess({ submitted }) {
  return (
    <div role="status" aria-live="polite" aria-atomic="true">
      {submitted && "Your message has been sent successfully."}
    </div>
  )
}

// Error alert
function ErrorAlert({ error }) {
  return (
    <div role="alert" aria-live="assertive" aria-atomic="true">
      {error}
    </div>
  )
}

// Loading indicator
function LoadingStatus({ loading }) {
  return (
    <div aria-live="polite" aria-busy={loading}>
      {loading ? "Loading results..." : ""}
    </div>
  )
}
```

---

## Focus Management

### After modal open/close
```jsx
function Modal({ isOpen, onClose, children }) {
  const firstFocusableRef = useRef(null)
  const triggerRef = useRef(null)  // passed from parent

  useEffect(() => {
    if (isOpen) {
      // Move focus into modal when it opens
      firstFocusableRef.current?.focus()
    }
  }, [isOpen])

  const handleClose = () => {
    onClose()
    // Return focus to trigger element
    triggerRef.current?.focus()
  }

  if (!isOpen) return null

  return (
    <div role="dialog" aria-modal="true" aria-labelledby="modal-title">
      <button ref={firstFocusableRef} onClick={handleClose}>Close</button>
      <h2 id="modal-title">Dialog Title</h2>
      {children}
    </div>
  )
}
```

### After route change (SPA)
```jsx
// React Router — announce page changes
function PageTitle({ title }) {
  const location = useLocation()

  useEffect(() => {
    // Update document title
    document.title = title

    // Announce route change to screen readers
    const announcement = document.getElementById('route-announcement')
    if (announcement) {
      announcement.textContent = `Navigated to ${title}`
    }
  }, [location, title])

  return <h1>{title}</h1>
}

// Add to app root:
<div
  id="route-announcement"
  aria-live="polite"
  aria-atomic="true"
  style={{ position: 'absolute', left: '-10000px' }}
/>
```

### After dynamic content load
```jsx
function SearchResults({ results, loading }) {
  const resultsRef = useRef(null)

  useEffect(() => {
    if (!loading && results.length > 0) {
      // Move focus to results heading after load
      resultsRef.current?.focus()
    }
  }, [loading, results])

  return (
    <section>
      <h2 tabIndex={-1} ref={resultsRef}>
        {results.length} results found
      </h2>
      {results.map(r => <ResultItem key={r.id} {...r} />)}
    </section>
  )
}
```

---

## Announcements

### Role status vs role alert
```jsx
// role="status" — polite announcement (success, info)
<p role="status">Profile saved successfully</p>

// role="alert" — assertive announcement (errors, warnings)
<p role="alert">Error: Card number is invalid</p>

// For toast notifications (prefer these over role="alert" for non-critical):
<div aria-live="polite" role="status" aria-atomic="true">
  {toastMessage}
</div>
```

### Announcing count/progress
```jsx
// Item count in lists
<h2 id="results-heading">
  Search results <span aria-label={`${count} results`}>({count})</span>
</h2>

// Progress
<div role="progressbar" aria-valuenow={75} aria-valuemin={0} aria-valuemax={100} aria-label="Upload progress">
  <div style={{width: '75%'}} />
</div>
```

---

## Skip Links

Skip links allow keyboard and screen reader users to bypass repeated navigation.

```jsx
// Implementation
function SkipLink() {
  return (
    <a
      href="#main-content"
      className="skip-link"
    >
      Skip to main content
    </a>
  )
}

// Target
<main id="main-content" tabIndex={-1}>
  {/* tabIndex={-1} allows programmatic focus without being in tab order */}
```

```css
/* Skip link styling — visible only on focus */
.skip-link {
  position: absolute;
  left: -10000px;
  top: auto;
  width: 1px;
  height: 1px;
  overflow: hidden;
}

.skip-link:focus {
  position: fixed;
  top: 0;
  left: 0;
  width: auto;
  height: auto;
  padding: 8px 16px;
  background: #000;
  color: #fff;
  z-index: 9999;
  font-size: 1rem;
  text-decoration: none;
  outline: 3px solid #ffdd00;
}
```

---

## Table Accessibility

```jsx
// Basic accessible table
<table>
  <caption>Quarterly Sales Data</caption>
  <thead>
    <tr>
      <th scope="col">Product</th>
      <th scope="col">Q1</th>
      <th scope="col">Q2</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th scope="row">Widget A</th>
      <td>$1,200</td>
      <td>$1,450</td>
    </tr>
  </tbody>
</table>

// Complex table with headers
<table>
  <caption>Staff Schedule</caption>
  <thead>
    <tr>
      <th id="staff">Staff</th>
      <th id="mon">Monday</th>
      <th id="tue">Tuesday</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th id="alice" headers="staff">Alice</th>
      <td headers="alice mon">9:00–17:00</td>
      <td headers="alice tue">Off</td>
    </tr>
  </tbody>
</table>
```

---

## Form Patterns

### Label association
```jsx
// Method 1: htmlFor + id (preferred)
<label htmlFor="email">Email address</label>
<input id="email" type="email" name="email" />

// Method 2: aria-label (when no visible label)
<input type="search" aria-label="Search products" />

// Method 3: aria-labelledby (reference visible text)
<span id="qty-label">Quantity</span>
<input type="number" aria-labelledby="qty-label" />
```

### Error announcement
```jsx
function FormField({ id, label, error, ...props }) {
  const errorId = `${id}-error`
  return (
    <div>
      <label htmlFor={id}>{label}</label>
      <input
        id={id}
        aria-invalid={!!error}
        aria-describedby={error ? errorId : undefined}
        {...props}
      />
      {error && (
        <span id={errorId} role="alert" aria-live="assertive">
          {error}
        </span>
      )}
    </div>
  )
}
```

### Fieldset for grouped inputs
```jsx
<fieldset>
  <legend>Shipping address</legend>
  <label htmlFor="street">Street</label>
  <input id="street" type="text" autocomplete="street-address" />
  <label htmlFor="city">City</label>
  <input id="city" type="text" autocomplete="address-level2" />
</fieldset>
```

---

## React-Specific Patterns

### Focus trap for modals
```jsx
import { useEffect, useRef } from 'react'

function useFocusTrap(isActive) {
  const containerRef = useRef(null)

  useEffect(() => {
    if (!isActive) return

    const container = containerRef.current
    const focusableSelectors = [
      'a[href]', 'button:not([disabled])', 'input:not([disabled])',
      'textarea:not([disabled])', 'select:not([disabled])',
      '[tabindex]:not([tabindex="-1"])'
    ].join(', ')

    const focusableElements = container.querySelectorAll(focusableSelectors)
    const firstElement = focusableElements[0]
    const lastElement = focusableElements[focusableElements.length - 1]

    const handleKeyDown = (e) => {
      if (e.key !== 'Tab') return

      if (e.shiftKey) {
        if (document.activeElement === firstElement) {
          lastElement.focus()
          e.preventDefault()
        }
      } else {
        if (document.activeElement === lastElement) {
          firstElement.focus()
          e.preventDefault()
        }
      }
    }

    container.addEventListener('keydown', handleKeyDown)
    firstElement?.focus()

    return () => container.removeEventListener('keydown', handleKeyDown)
  }, [isActive])

  return containerRef
}

// Usage:
function Dialog({ isOpen, onClose }) {
  const containerRef = useFocusTrap(isOpen)

  useEffect(() => {
    const handleEscape = (e) => e.key === 'Escape' && onClose()
    document.addEventListener('keydown', handleEscape)
    return () => document.removeEventListener('keydown', handleEscape)
  }, [onClose])

  if (!isOpen) return null

  return (
    <div ref={containerRef} role="dialog" aria-modal="true">
      {/* content */}
    </div>
  )
}
```

### react-aria library (Adobe)
```jsx
// Best-in-class accessible component primitives
import { useButton } from '@react-aria/button'
import { useDialog } from '@react-aria/dialog'
import { FocusScope } from '@react-aria/focus'
import { OverlayContainer } from '@react-aria/overlays'

// Handles all keyboard, focus, and ARIA automatically
function AccessibleModal({ isOpen, onClose, title, children }) {
  const { dialogProps, titleProps } = useDialog({}, ref)

  return isOpen ? (
    <OverlayContainer>
      <FocusScope contain restoreFocus autoFocus>
        <div {...dialogProps}>
          <h2 {...titleProps}>{title}</h2>
          {children}
        </div>
      </FocusScope>
    </OverlayContainer>
  ) : null
}
```

### useRef for imperative focus
```jsx
function AutoFocusExample() {
  const headingRef = useRef(null)

  useEffect(() => {
    headingRef.current?.focus()
  }, [])

  return (
    <h1 ref={headingRef} tabIndex={-1}>
      Page Title
    </h1>
  )
}
```
