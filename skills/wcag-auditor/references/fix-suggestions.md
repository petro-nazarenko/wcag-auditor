# Automated Fix Suggestions

Each fix includes: problem description, WCAG criterion, before code, after code, and verification step.

---

## Fix 1: Missing Alt Text

**Problem:** `<img>` without `alt` attribute is announced as filename by screen readers.
**WCAG:** 1.1.1 Non-text Content (Level A)
**Severity:** Critical

```jsx
// BEFORE
<img src="/logo.png" />
<img src="/hero-banner.jpg" />
<img src="/decorative-wave.svg" />

// AFTER — informative image
<img src="/logo.png" alt="Acme Corp" />

// AFTER — complex image
<img
  src="/chart.png"
  alt="Bar chart showing Q4 revenue at $2.3M, up 15% from Q3"
/>
// Or for very complex images:
<figure>
  <img src="/org-chart.png" alt="Organization chart — see description below" />
  <figcaption>
    CEO at top, with three direct reports: CTO, CFO, COO...
  </figcaption>
</figure>

// AFTER — decorative image (screen readers skip)
<img src="/decorative-wave.svg" alt="" role="presentation" />
```

**Verify:** `grep -rn '<img' src/ | grep -v 'alt='`

---

## Fix 2: onClick on Non-Interactive Element

**Problem:** `<div>` and `<span>` with `onClick` are not keyboard accessible and not announced as interactive.
**WCAG:** 2.1.1 Keyboard (Level A), 4.1.2 Name, Role, Value (Level A)
**Severity:** Critical

```jsx
// BEFORE
<div className="card" onClick={() => navigate('/product/1')}>
  Product Card
</div>

<span onClick={toggleDropdown}>Menu</span>

// AFTER — Option A: convert to native element (preferred)
<button
  type="button"
  className="card"
  onClick={() => navigate('/product/1')}
>
  Product Card
</button>

// For navigation:
<a href="/product/1" className="card">Product Card</a>

// AFTER — Option B: add ARIA + keyboard (when HTML structure can't change)
<div
  className="card"
  role="button"
  tabIndex={0}
  onClick={() => navigate('/product/1')}
  onKeyDown={(e) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      navigate('/product/1')
    }
  }}
>
  Product Card
</div>
```

**Verify:** `grep -rn '<div.*onClick\|<span.*onClick' src/`

---

## Fix 3: Missing Form Label

**Problem:** Input without associated label — screen reader users don't know what the field is for.
**WCAG:** 1.3.1 Info and Relationships (Level A), 3.3.2 Labels or Instructions (Level A)
**Severity:** High

```jsx
// BEFORE
<input type="text" placeholder="Enter your name" />
<input type="email" name="email" />

// AFTER — Option A: visible label with htmlFor (preferred)
<div>
  <label htmlFor="name">Full name</label>
  <input
    id="name"
    type="text"
    name="name"
    placeholder="e.g. Jane Smith"
    autocomplete="name"
  />
</div>

// AFTER — Option B: aria-label (when space is limited)
<input
  type="search"
  aria-label="Search products"
  placeholder="Search..."
/>

// AFTER — Option C: aria-labelledby (reference existing text)
<div>
  <span id="qty-label">Quantity</span>
  <input
    type="number"
    aria-labelledby="qty-label"
    min="1"
    max="99"
  />
</div>
```

**Verify:** `grep -rn '<input' src/ | grep -v 'aria-label\|id=\|type="hidden"\|type="submit"\|type="button"'`

---

## Fix 4: Icon Button Without Accessible Name

**Problem:** Buttons containing only icons have no text — announced as "button" with no context.
**WCAG:** 4.1.2 Name, Role, Value (Level A)
**Severity:** High

```jsx
// BEFORE
<button onClick={handleClose}>
  <XIcon />
</button>

<button onClick={handleSearch}>
  <SearchIcon />
</button>

// AFTER — Option A: aria-label
<button aria-label="Close dialog" onClick={handleClose}>
  <XIcon aria-hidden="true" />
</button>

// AFTER — Option B: visually hidden text (appears in search/indexing too)
<button onClick={handleSearch}>
  <SearchIcon aria-hidden="true" />
  <span className="sr-only">Search</span>
</button>

// SR-only CSS utility:
.sr-only {
  position: absolute;
  width: 1px;
  height: 1px;
  padding: 0;
  margin: -1px;
  overflow: hidden;
  clip: rect(0, 0, 0, 0);
  white-space: nowrap;
  border-width: 0;
}
```

**Verify:** `grep -rn '<button' src/ | grep -v 'aria-label\|aria-labelledby'` then check if they contain only icons.

---

## Fix 5: Color-Only Error Indication

**Problem:** Error state shown only by red color — users with color blindness cannot distinguish it.
**WCAG:** 1.4.1 Use of Color (Level A), 3.3.1 Error Identification (Level A)
**Severity:** High

```jsx
// BEFORE
<input
  style={{ borderColor: hasError ? 'red' : '#ccc' }}
  value={value}
  onChange={onChange}
/>

// AFTER — color + icon + text message
<div>
  <input
    id="email-input"
    type="email"
    style={{
      borderColor: hasError ? '#dc2626' : '#6b7280',
      borderWidth: hasError ? '2px' : '1px'
    }}
    aria-invalid={hasError ? 'true' : 'false'}
    aria-describedby={hasError ? 'email-error' : undefined}
    value={value}
    onChange={onChange}
  />
  {hasError && (
    <p id="email-error" role="alert" style={{ color: '#dc2626' }}>
      ⚠ Please enter a valid email address
    </p>
  )}
</div>
```

---

## Fix 6: Missing lang Attribute

**Problem:** Screen readers use wrong language/voice if `lang` not set on `<html>`.
**WCAG:** 3.1.1 Language of Page (Level A)
**Severity:** High

```html
<!-- BEFORE -->
<html>
  <head>...</head>
</html>

<!-- AFTER -->
<html lang="en">
  <head>...</head>
</html>

<!-- For multilingual content: -->
<html lang="en">
  <body>
    <p>English text</p>
    <p lang="fr">Texte en français</p>
    <p lang="de">Deutscher Text</p>
  </body>
</html>
```

**Verify:** `grep -rn '<html' public/ src/ | grep -v 'lang='`

---

## Fix 7: Placeholder as Label

**Problem:** Placeholder disappears when user types — users lose context. Placeholder text often has insufficient contrast.
**WCAG:** 1.3.1 (Level A), 3.3.2 Labels or Instructions (Level A)
**Severity:** High

```jsx
// BEFORE — placeholder used as the only label
<input type="text" placeholder="First name" />
<input type="email" placeholder="Email address" />

// AFTER — visible label + placeholder as hint only
<div className="form-field">
  <label htmlFor="firstName">First name</label>
  <input
    id="firstName"
    type="text"
    placeholder="e.g. Jane"  // Optional hint, not the label
    autocomplete="given-name"
  />
</div>

<div className="form-field">
  <label htmlFor="email">Email address</label>
  <input
    id="email"
    type="email"
    placeholder="jane@example.com"
    autocomplete="email"
  />
</div>
```

---

## Fix 8: Auto-playing Media

**Problem:** Auto-playing video/audio distracts screen reader users and users with cognitive disabilities.
**WCAG:** 1.4.2 Audio Control (Level A), 2.2.2 Pause, Stop, Hide (Level A)
**Severity:** Critical (if audio auto-plays > 3 seconds)

```html
<!-- BEFORE -->
<video src="promo.mp4" autoplay loop>

<!-- AFTER — muted autoplay allowed, with pause mechanism -->
<video
  src="promo.mp4"
  autoplay
  loop
  muted
  controls
  aria-label="Product demo video"
>
  <track kind="captions" src="captions.vtt" srclang="en" label="English" />
  Your browser doesn't support HTML5 video.
</video>

<!-- OR: don't autoplay, use poster + play button -->
<video
  src="promo.mp4"
  poster="thumbnail.jpg"
  controls
  aria-label="Product demo video"
>
  <track kind="captions" src="captions.vtt" srclang="en" label="English" />
</video>
```

---

## Fix 9: Infinite Scroll (No Keyboard Alternative)

**Problem:** Infinite scroll is inaccessible to keyboard users — they can't reach content beyond viewport.
**WCAG:** 2.1.1 Keyboard (Level A)
**Severity:** High

```jsx
// BEFORE — pure infinite scroll
function Feed() {
  useInfiniteScroll(() => loadMore())
  return <div>{items.map(renderItem)}</div>
}

// AFTER — offer both infinite scroll AND "Load more" button
function Feed() {
  const [items, setItems] = useState(initialItems)
  const [loading, setLoading] = useState(false)
  const [hasMore, setHasMore] = useState(true)

  // Keep intersection observer for mouse users
  useInfiniteScroll(loadMore)

  return (
    <section>
      <ul aria-label="Feed items">
        {items.map(item => <li key={item.id}>{renderItem(item)}</li>)}
      </ul>
      {hasMore && (
        <button
          onClick={loadMore}
          disabled={loading}
          aria-busy={loading}
        >
          {loading ? 'Loading...' : 'Load more'}
        </button>
      )}
      <div aria-live="polite" className="sr-only">
        {loading ? 'Loading more items' : ''}
      </div>
    </section>
  )
}
```

---

## Fix 10: Toast Notifications (Not Announced)

**Problem:** Toasts appear visually but aren't announced by screen readers.
**WCAG:** 4.1.3 Status Messages (Level AA)
**Severity:** High

```jsx
// BEFORE
function Toast({ message, type }) {
  return (
    <div className={`toast toast-${type}`}>
      {message}
    </div>
  )
}

// AFTER
function Toast({ message, type }) {
  // type: 'success' | 'error' | 'warning' | 'info'
  const isError = type === 'error' || type === 'warning'

  return (
    <div
      className={`toast toast-${type}`}
      role={isError ? 'alert' : 'status'}
      aria-live={isError ? 'assertive' : 'polite'}
      aria-atomic="true"
    >
      {message}
    </div>
  )
}

// OR: global announcement region (cleaner architecture)
function AnnouncementRegion() {
  const { announcement } = useAnnouncements()
  return (
    <>
      <div
        aria-live="polite"
        aria-atomic="true"
        role="status"
        className="sr-only"
      >
        {announcement.polite}
      </div>
      <div
        aria-live="assertive"
        aria-atomic="true"
        role="alert"
        className="sr-only"
      >
        {announcement.assertive}
      </div>
    </>
  )
}
```

---

## Fix 11: Modal Without Focus Trap

**Problem:** Focus escapes modal — screen reader users can interact with background content.
**WCAG:** 2.1.2 No Keyboard Trap (Level A — intentional trap is required for modals!)
**Severity:** Critical

```jsx
// BEFORE — modal with no focus management
function Modal({ isOpen, onClose, children }) {
  if (!isOpen) return null
  return (
    <div className="modal-overlay">
      <div className="modal">
        <button onClick={onClose}>Close</button>
        {children}
      </div>
    </div>
  )
}

// AFTER — with focus trap, Escape key, and focus restoration
import { useEffect, useRef, useCallback } from 'react'

function Modal({ isOpen, onClose, title, children }) {
  const modalRef = useRef(null)
  const previousFocusRef = useRef(null)

  useEffect(() => {
    if (isOpen) {
      previousFocusRef.current = document.activeElement
      // Small delay to ensure modal is rendered
      setTimeout(() => modalRef.current?.focus(), 0)
    } else {
      previousFocusRef.current?.focus()
    }
  }, [isOpen])

  const handleKeyDown = useCallback((e) => {
    if (e.key === 'Escape') {
      onClose()
      return
    }

    if (e.key !== 'Tab') return

    const modal = modalRef.current
    const focusableSelectors = 'button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])'
    const focusable = [...modal.querySelectorAll(focusableSelectors)]
    const first = focusable[0]
    const last = focusable[focusable.length - 1]

    if (e.shiftKey && document.activeElement === first) {
      last.focus()
      e.preventDefault()
    } else if (!e.shiftKey && document.activeElement === last) {
      first.focus()
      e.preventDefault()
    }
  }, [onClose])

  if (!isOpen) return null

  return (
    <div className="modal-overlay" onClick={onClose}>
      <div
        ref={modalRef}
        role="dialog"
        aria-modal="true"
        aria-labelledby="modal-title"
        className="modal"
        tabIndex={-1}
        onClick={e => e.stopPropagation()}
        onKeyDown={handleKeyDown}
      >
        <h2 id="modal-title">{title}</h2>
        {children}
        <button onClick={onClose}>Close</button>
      </div>
    </div>
  )
}
```

---

## Fix 12: Tab Panels (Full ARIA Pattern)

**Problem:** Custom tab interface lacks proper ARIA roles, keyboard navigation.
**WCAG:** 4.1.2 Name, Role, Value (Level A), 2.1.1 Keyboard (Level A)
**Severity:** High

```jsx
// AFTER — Full ARIA tabs with arrow key navigation
function Tabs({ tabs }) {
  const [activeIndex, setActiveIndex] = useState(0)
  const tabRefs = useRef([])

  const handleKeyDown = (e, index) => {
    let newIndex = index

    if (e.key === 'ArrowRight') {
      newIndex = (index + 1) % tabs.length
    } else if (e.key === 'ArrowLeft') {
      newIndex = (index - 1 + tabs.length) % tabs.length
    } else if (e.key === 'Home') {
      newIndex = 0
    } else if (e.key === 'End') {
      newIndex = tabs.length - 1
    } else {
      return
    }

    e.preventDefault()
    setActiveIndex(newIndex)
    tabRefs.current[newIndex]?.focus()
  }

  return (
    <div>
      <div role="tablist" aria-label="Content sections">
        {tabs.map((tab, index) => (
          <button
            key={tab.id}
            ref={el => tabRefs.current[index] = el}
            role="tab"
            id={`tab-${tab.id}`}
            aria-controls={`panel-${tab.id}`}
            aria-selected={activeIndex === index}
            tabIndex={activeIndex === index ? 0 : -1}
            onClick={() => setActiveIndex(index)}
            onKeyDown={(e) => handleKeyDown(e, index)}
          >
            {tab.label}
          </button>
        ))}
      </div>
      {tabs.map((tab, index) => (
        <div
          key={tab.id}
          role="tabpanel"
          id={`panel-${tab.id}`}
          aria-labelledby={`tab-${tab.id}`}
          hidden={activeIndex !== index}
          tabIndex={0}
        >
          {tab.content}
        </div>
      ))}
    </div>
  )
}
```
