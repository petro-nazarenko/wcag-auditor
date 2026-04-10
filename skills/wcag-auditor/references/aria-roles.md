# ARIA Roles Reference

> **First rule of ARIA:** No ARIA is better than bad ARIA. Use native HTML elements whenever possible.

---

## Landmark Roles

Landmarks provide navigation regions for screen reader users. Each page should have one `main`.

| Role | HTML Equivalent | Usage |
|------|----------------|-------|
| `banner` | `<header>` | Site-wide header (once per page) |
| `navigation` | `<nav>` | Navigation menus — add `aria-label` if multiple |
| `main` | `<main>` | Primary content (once per page) |
| `complementary` | `<aside>` | Supporting content |
| `contentinfo` | `<footer>` | Site-wide footer (once per page) |
| `search` | `<search>` | Search widget |
| `form` | `<form>` | Add `aria-label` or `aria-labelledby` |
| `region` | `<section>` | Must have accessible name via `aria-labelledby` |

**React example:**
```jsx
<header role="banner">
  <nav aria-label="Primary navigation">...</nav>
  <nav aria-label="Breadcrumb">...</nav>
</header>
<main>
  <section aria-labelledby="features-heading">
    <h2 id="features-heading">Features</h2>
  </section>
</main>
<aside aria-label="Related articles">...</aside>
<footer role="contentinfo">...</footer>
```

---

## Widget Roles

### button
```jsx
// Prefer native:
<button type="button" onClick={handleClick}>Save</button>

// If div/span needed:
<div
  role="button"
  tabIndex={0}
  onClick={handleClick}
  onKeyDown={(e) => ['Enter', ' '].includes(e.key) && handleClick()}
  aria-pressed={isToggled}  // for toggle buttons
>
  Save
</div>
```

### checkbox
```jsx
// Native (preferred):
<input type="checkbox" id="terms" />
<label htmlFor="terms">Accept terms</label>

// Custom:
<div
  role="checkbox"
  aria-checked={isChecked}
  tabIndex={0}
  onKeyDown={(e) => e.key === ' ' && toggle()}
  onClick={toggle}
>
  Accept terms
</div>
```

### dialog
```jsx
<div
  role="dialog"
  aria-modal="true"
  aria-labelledby="dialog-title"
  aria-describedby="dialog-desc"
>
  <h2 id="dialog-title">Confirm Delete</h2>
  <p id="dialog-desc">This action cannot be undone.</p>
  <button onClick={onClose}>Cancel</button>
  <button onClick={onConfirm}>Delete</button>
</div>
```

### listbox / option
```jsx
<ul role="listbox" aria-label="Select country" aria-activedescendant={activeId}>
  {countries.map(c => (
    <li
      key={c.id}
      id={c.id}
      role="option"
      aria-selected={selected === c.id}
      onClick={() => setSelected(c.id)}
    >
      {c.name}
    </li>
  ))}
</ul>
```

### menu / menuitem
```jsx
<ul role="menu" aria-label="File menu">
  <li role="menuitem" tabIndex={-1} onClick={handleNew}>New File</li>
  <li role="menuitem" tabIndex={-1} onClick={handleOpen}>Open...</li>
  <li role="separator" />
  <li role="menuitem" tabIndex={-1} onClick={handleSave}>Save</li>
</ul>
```

### radio (group)
```jsx
<fieldset>
  <legend>Preferred contact method</legend>
  <div role="radiogroup" aria-labelledby="contact-legend">
    <input type="radio" id="email" name="contact" value="email" />
    <label htmlFor="email">Email</label>
    <input type="radio" id="phone" name="contact" value="phone" />
    <label htmlFor="phone">Phone</label>
  </div>
</fieldset>
```

### slider
```jsx
<div
  role="slider"
  aria-valuemin={0}
  aria-valuemax={100}
  aria-valuenow={value}
  aria-valuetext={`${value} percent`}
  aria-label="Volume"
  tabIndex={0}
  onKeyDown={handleArrowKeys}
>
  <div className="thumb" style={{left: `${value}%`}} />
</div>
```

### tab / tabpanel
```jsx
<div>
  <div role="tablist" aria-label="Account settings">
    <button
      role="tab"
      id="tab-profile"
      aria-controls="panel-profile"
      aria-selected={active === 'profile'}
      tabIndex={active === 'profile' ? 0 : -1}
      onClick={() => setActive('profile')}
    >
      Profile
    </button>
    <button
      role="tab"
      id="tab-security"
      aria-controls="panel-security"
      aria-selected={active === 'security'}
      tabIndex={active === 'security' ? 0 : -1}
      onClick={() => setActive('security')}
    >
      Security
    </button>
  </div>
  <div
    role="tabpanel"
    id="panel-profile"
    aria-labelledby="tab-profile"
    hidden={active !== 'profile'}
  >
    Profile content
  </div>
  <div
    role="tabpanel"
    id="panel-security"
    aria-labelledby="tab-security"
    hidden={active !== 'security'}
  >
    Security content
  </div>
</div>
```

### textbox
```jsx
// Always prefer native <input> or <textarea>
<input type="text" aria-label="Search" role="searchbox" />
<textarea aria-label="Comments" aria-multiline="true" />

// Rich text editor:
<div
  role="textbox"
  contentEditable
  aria-multiline="true"
  aria-label="Rich text editor"
  aria-describedby="editor-instructions"
/>
```

### tooltip
```jsx
const [visible, setVisible] = useState(false)
const tooltipId = useId()

<div>
  <button
    aria-describedby={visible ? tooltipId : undefined}
    onMouseEnter={() => setVisible(true)}
    onMouseLeave={() => setVisible(false)}
    onFocus={() => setVisible(true)}
    onBlur={() => setVisible(false)}
  >
    Save
  </button>
  {visible && (
    <div role="tooltip" id={tooltipId}>
      Ctrl+S
    </div>
  )}
</div>
```

---

## Document Structure Roles

| Role | Usage |
|------|-------|
| `article` | Self-contained content (blog post, tweet) |
| `definition` | Definition of a term |
| `figure` | `<figure>` element, add `aria-label` |
| `heading` | `<h1>`–`<h6>` (prefer native) |
| `img` | Group of content representing an image |
| `list` / `listitem` | `<ul>/<ol>` and `<li>` (prefer native) |
| `note` | Supplementary info (tip, warning) |
| `presentation` / `none` | Removes semantics — use for decorative elements |

---

## Common ARIA Mistakes

### 1. role="button" on div without keyboard handler
```jsx
// WRONG
<div role="button" onClick={handler}>Click</div>

// RIGHT
<div
  role="button"
  tabIndex={0}
  onClick={handler}
  onKeyDown={(e) => ['Enter', ' '].includes(e.key) && handler()}
>
  Click
</div>
```

### 2. Missing aria-label on icon-only buttons
```jsx
// WRONG
<button><SearchIcon /></button>

// RIGHT
<button aria-label="Search"><SearchIcon aria-hidden="true" /></button>
```

### 3. aria-hidden on focusable elements
```jsx
// WRONG — focus can still reach hidden element
<button aria-hidden="true">Submit</button>

// RIGHT
<button aria-hidden="true" tabIndex={-1}>Submit</button>
// OR just don't use aria-hidden on interactive elements
```

### 4. Duplicate landmark roles without labels
```jsx
// WRONG — two navs with no distinction
<nav>...</nav>
<nav>...</nav>

// RIGHT
<nav aria-label="Primary">...</nav>
<nav aria-label="Footer">...</nav>
```

### 5. Nested interactive roles
```jsx
// WRONG — button inside button
<button>
  <button>Nested</button>
</button>

// WRONG — interactive inside link
<a href="/">
  <button>Click</button>
</a>
```

### 6. Using aria-label when visible text exists
```jsx
// WRONG — visible label doesn't match aria-label (violates 2.5.3)
<button aria-label="Close dialog">X</button>

// RIGHT
<button aria-label="Close">
  <span aria-hidden="true">X</span>
</button>
// OR better:
<button>
  <span aria-hidden="true">✕</span>
  <span className="sr-only">Close dialog</span>
</button>
```

---

## Required ARIA Properties by Role

| Role | Required Properties |
|------|-------------------|
| `checkbox` | `aria-checked` |
| `combobox` | `aria-expanded`, `aria-controls` |
| `heading` | `aria-level` |
| `listbox` | (none required but `aria-label` recommended) |
| `meter` | `aria-valuenow`, `aria-valuemin`, `aria-valuemax` |
| `option` | `aria-selected` |
| `progressbar` | `aria-valuenow` (if determinate) |
| `radio` | `aria-checked` |
| `scrollbar` | `aria-controls`, `aria-valuenow`, `aria-valuemin`, `aria-valuemax` |
| `separator` (focusable) | `aria-valuenow` |
| `slider` | `aria-valuenow`, `aria-valuemin`, `aria-valuemax` |
| `spinbutton` | `aria-valuenow` |
| `switch` | `aria-checked` |
| `tab` | `aria-selected` |

---

## Framework-Specific Patterns

### React
```jsx
// Accessible toggle button pattern
function ToggleButton({ label, children }) {
  const [pressed, setPressed] = useState(false)
  return (
    <button
      aria-pressed={pressed}
      onClick={() => setPressed(p => !p)}
    >
      {children}
    </button>
  )
}

// Screen-reader-only text
const srOnly = {
  position: 'absolute',
  width: '1px',
  height: '1px',
  padding: 0,
  margin: '-1px',
  overflow: 'hidden',
  clip: 'rect(0,0,0,0)',
  whiteSpace: 'nowrap',
  border: 0,
}
<span style={srOnly}>Additional context for screen readers</span>
```

### Vue
```vue
<template>
  <button :aria-pressed="isPressed" @click="toggle">
    <slot />
  </button>
</template>
```

### Angular
```typescript
@Component({
  template: `
    <button [attr.aria-expanded]="isOpen" (click)="toggle()">
      Menu <span class="sr-only">{{isOpen ? 'expanded' : 'collapsed'}}</span>
    </button>
  `
})
```
