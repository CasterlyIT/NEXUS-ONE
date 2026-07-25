# The NexusOne Design Language

*Enterprise Design System — Foundation for every current and future NexusOne screen*

This document specifies the design system itself, not an implementation. It is the reference every future screen — in Refurbishment, or in HR, CRM, Finance, Procurement, Inventory, Logistics, or any module Nexus One grows into — should be built against. Where a decision has already been proven in the shipped product, that real value is recorded here as the standard; where a section formalizes a rule that was previously implicit, that is noted as new.

Four principles govern every decision below: **clarity over decoration** (an enterprise user reads this screen for eight hours a day — nothing may cost them attention without earning it), **one system, not per-screen invention** (every screen composes the same primitives; a new screen should require zero new visual decisions), **quiet until it matters** (color, motion, and weight are reserved for status, action, and hierarchy — never used decoratively), and **platform, not app** (every token and pattern here is module-agnostic; nothing is named or scoped to "Refurbishment").

---

## 1. Color System

NexusOne's palette has three tiers: **brand** (identity), **semantic** (meaning), and **categorical** (differentiation). No other color may enter a screen.

**Brand — Casterly Navy** (sampled from the company mark): an 11-step scale from `brand-50` (#f1f0fa) to `brand-950` (#0d0a1d, near-black navy). `brand-950` is reserved exclusively for the sidebar surface — it is a fixed structural anchor, not a "dark mode" color, and never appears anywhere else in the UI.

**Brand — Casterly Lime/Accent**: a 9-step scale from `accent-50` (#f9fbf0) to `accent-900` (#3d4816), core `accent-400` #c3d05b. Reserved for the small set of actions that are explicitly "secondary brand emphasis" (e.g. the Upload action) — used sparingly, never as a primary interactive color.

**Interactive — Teal**: the platform's one primary interactive color. Every default button, active nav item, focus ring, link, checked state, and selected table row uses teal. Nothing else competes with it for attention — a screen with two different "primary-looking" colors is a design defect, not a stylistic choice.

**Semantic** (meaning is fixed platform-wide, never reassigned per screen):
| Meaning | Color | Used for |
|---|---|---|
| Success / Positive | Emerald | Completed, Approved, Registered, positive KPI trend |
| Danger / Blocking | Red | Failed, Scrapped, destructive actions, negative KPI trend |
| Warning / Needs Action | Amber | Awaiting Parts, Pending, Degraded |
| Informational | Blue | Info callouts, Download actions, neutral system messages |
| Neutral | Slate/Gray | Everything with no status meaning: labels, borders, disabled states |

**Categorical** (differentiation, not meaning): each business module's screens carry one fixed icon-badge color drawn from a 13-hue set (cyan, indigo, amber, blue, slate, emerald, teal, green, orange, purple, red, accent, brand) purely so a user builds spatial/color muscle memory for "which module am I in" — Assets is always cyan, Work Orders is always orange, regardless of theme. A new module picks an unused hue from the set; it never borrows another module's color, and it is never used to encode status.

**Surfaces**: white / `gray-900` (dark) for cards and content; `slate-50` / `gray-950` (dark) for the page canvas; `brand-950` fixed for the sidebar in both modes. Borders are always `slate-200` (light) / `gray-800` (dark) — one border color, everywhere, no exceptions.

---

## 2. Typography Scale

One typeface, Inter, platform-wide (falls back to the OS system UI font stack) — no display/serif face is ever introduced, including in marketing-adjacent screens like Login.

| Role | Size / Weight | Usage |
|---|---|---|
| Page Title | 24px (2xl) / Bold, tight tracking | The one `<h1>` per screen, in the page header |
| Section Title | 14px (sm) / Semibold | Card headers, form section captions |
| Body | 14px (sm) / Regular | Table cells, form values, descriptions, paragraph copy |
| Body Emphasis | 14px (sm) / Medium–Semibold | Primary column (e.g. Asset Tag), field labels |
| Caption / Meta | 12px (xs) / Regular–Medium | Timestamps, helper text, badge labels, toolbar counts |
| Micro Label | 10px / Semibold, uppercase, wide tracking | Section eyebrows ("OPERATIONS", "LINE ITEMS"), table column headers |
| KPI Value | 24px (2xl) / Semibold | The number inside a StatCard |
| Data-Dense (mono) | 12–13px monospace | Serial numbers, asset IDs, lot numbers — anything meant to be scanned character-by-character |

Rule: never more than three weights on one screen (Regular / Medium / Semibold or Bold). Never introduce a font size outside this scale — if a screen seems to need one, it's a sign the layout needs a rethink, not a new size.

---

## 3. The 8px Grid System

Every spacing value on the platform is a multiple of 4px, with 8px as the primary rhythm unit. This is what makes unrelated screens feel like one product without a shared layout component enforcing it.

| Token | Value | Used for |
|---|---|---|
| `space-1` | 4px | Icon-to-label gaps, tight inline spacing |
| `space-2` | 8px | Compact-density table cell padding, small gaps |
| `space-3` | 12px | Default table cell padding, form-field internal padding |
| `space-4` | 16px | Standard gap between form fields, card internal padding (compact) |
| `space-5` | 20px | Card internal padding (standard), section internal spacing |
| `space-6` | 24px | Gap between major page sections (the page's outer rhythm) |
| `space-8` | 32px | Card padding on hero/command surfaces, generous section breaks |

Component sizing follows the same 8px logic: interactive targets are 32px (compact controls), 36px (default inputs/buttons), or 40px (large/primary actions and icon badges) — every size a multiple of 4px, never an arbitrary value like 33px or 38px.

---

## 4. Component Library

The library is organized in three layers, and a new screen is never allowed to invent a fourth:

1. **Primitives** — Button, Input, Textarea, Select, Checkbox, Badge, Card, Avatar, Tooltip, Separator, Skeleton, Tabs. One visual definition each, used everywhere.
2. **Patterns** — composed from primitives, own their own behavior: EnterpriseTable, SearchFilterBar, SavedFilters, Pagination, BulkActionBar, PageHeader, FormSection, LabeledInput/Select/Textarea/Date, Dialog, Sheet, SimpleDialog, DropdownMenu, Command Palette, Toast.
3. **Compositions** — screen-level assemblies built only from Patterns and Primitives: StatCard, KPI band, Timeline, ActivityFeed, chart cards, the Command Bar, the bento analytics grid.

Rule for every future screen: if what you need looks like an existing Pattern with a different label, it is that Pattern — do not create a near-duplicate. If it's genuinely new, it graduates into the shared library before a second screen needs it, not after three screens have each hand-rolled their own version.

---

## 5. Button System

One scale, one meaning per variant, never mixed:

| Variant | Meaning | Visual |
|---|---|---|
| Primary (default) | The one primary action on a screen/dialog | Solid teal, white text |
| Secondary | Common alternate action | White/outline, slate text |
| Outline | Lower-emphasis alternate | Transparent, bordered |
| Ghost | Lowest-emphasis, icon-adjacent actions | No border, text-only until hover |
| Destructive | Irreversible/deleting actions | Solid red |
| Success | Domain actions that complete/approve a workflow step | Solid emerald |
| Info | Informational/export actions (e.g. Download) | Soft blue tint |
| Accent | Secondary-brand emphasis (e.g. Upload) | Soft lime tint |
| Link | Inline, text-level actions | Teal text, underline on hover |

Sizes: Small (32px, compact toolbars/table rows), Default (36px, the standard everywhere), Large (40px, primary form-submission and hero actions), Icon (36px square, icon-only controls). Every button in a loading state shows a spinner in place of — never in addition to — its icon, and disables itself; there is exactly one loading affordance for buttons platform-wide.

Rule: a screen never has two Primary-variant buttons visible at once. If two actions compete for attention, one is Primary and the other is Secondary or Outline — that hierarchy decision is mandatory, not optional.

---

## 6. Form System

Every field: label above input, teal asterisk if required (visible before submission, not only after a failed one), optional helper text below in caption size, inline validation message replacing the helper text on error (red, same position — never a separate toast for field-level validation).

Structure: fields group into **Form Sections** — a micro-label caption, optional one-line description, then the fields — whenever a form exceeds roughly five fields or covers more than one logical concern (e.g. "Order Details" vs. "Charges & Totals"). A form under five fields with one concern does not need sectioning — adding it there would be noise, not clarity.

Layout: single column on narrow forms; two-column grid for short, related pairs (Manufacturer/Model, PO Date/Expected Date) — never more than two columns, and never mix column counts within the same section. Compact "grid" variants of inputs (no visible label, no border shadow) exist only for spreadsheet-style inline-editable rows (line items, register-and-tag grids) where the table's own column header already serves as the label.

Every create/edit surface lives in one of two containers: a **Dialog** for short forms (under ~6 fields), a **full-page or Drawer** for long/multi-section forms. Long forms keep their title pinned while the body scrolls; the submit/cancel actions stay inside the scrolling body directly below the last field, never floating separately from the fields they act on.

---

## 7. Data Table System

Every data table on the platform is one component with one behavior set — a screen never rolls its own `<table>`:

- **Header**: sticky on scroll, uppercase micro-label column headers, sortable columns show a direction arrow, unsortable columns (e.g. an Actions column) show no sort affordance at all.
- **Density**: Comfortable (default, 12px vertical cell padding) or Compact (6px), a per-browser preference, not a per-screen one — a user who prefers compact tables gets it everywhere.
- **Column visibility**: available whenever a table has more than three columns, letting a user hide what they don't need that session; at least one column always stays visible.
- **Row states**: default, hover (subtle surface tint), selected (teal tint + a checkbox), never more than one selection-adjacent color in play at once.
- **Toolbar**: row count on the left, density/column controls on the right — one bar, always in that position.
- **Loading**: skeleton rows shaped like real data (never a spinner) — six rows, matching the real column count.
- **Empty**: centered icon + one-line message, phrased differently for "no data exists" vs. "no data matches your filter."
- **Error**: centered icon + the actual error message, same layout position as the empty state so the eye doesn't have to relearn where to look.
- **Selection & bulk actions**: a checkbox column when the screen supports multi-row actions; selecting any row reveals a Bulk Action Bar directly above the table, which disappears when the selection clears.
- **Pagination**: a footer showing the exact range and total (`Showing 1–20 of 143`) plus previous/next — a numbered page-jump control is added only once a table's typical volume makes prev/next alone too slow, not by default.

---

## 8. KPI Cards

One StatCard shape platform-wide: a label (top), an icon badge in a semantic or brand accent color (top-right), the value in large semibold type (center), and an optional trend indicator (an arrow + percentage + comparison label, bottom) shown **only** when a real prior-period value exists to compare against — a KPI never fabricates a trend it can't support with real data. Four StatCards is the standard row width on a dashboard; beyond four, group into a second row rather than shrinking the cards.

---

## 9. Dashboard Widgets

A dashboard is not a uniform grid of equal-weight boxes — it has a reading order:

1. **Command Bar** (top, full width): identity/welcome, the one primary action, quick navigational shortcuts to the module's most common next steps, and a single consolidated "Needs Attention" strip combining every blocking/pending signal the page has — one container, not a stack of separate boxes for each concern.
2. **KPI band**: the three-to-five numbers that answer "how are we doing" in the first five seconds.
3. **Bento analytics grid**: an asymmetric layout — a wide main column (roughly two-thirds) carrying the primary operational-health visuals (trend, status breakdown), a narrower side column (roughly one-third) carrying supporting context (recent activity, team/composition breakdowns). Never two uniform half-width columns of equal-weight charts — that flattens hierarchy the reading order depends on.
4. **Activity/audit feed** (bottom, full width): the detailed, scrollable log for when a user wants to dig in, not something that competes with the glance-able content above it.

Every widget on a dashboard must be backed by real, already-available data. A widget that would need fabricated or estimated numbers to look complete does not ship — it's either wired to a real endpoint or left out.

---

## 10. Navigation

Primary navigation is the sidebar (see §11); the Topbar carries only cross-cutting, always-available actions — breadcrumb (current location), global search / command palette, notifications, theme toggle, and account menu. Screen-specific actions never live in the Topbar — they live in the PageHeader's action slot instead, so "where do I find X" always has one answer per action type.

Navigation items are grouped by business meaning, not alphabetically and not by when they were built: **Overview**, **Operations** (the physical/process flow of the core business, ordered the way work actually happens), **Master Data** (the reference data operational screens point back to), **Platform** (cross-cutting, role-gated utilities). A new module's screens are placed into whichever group they conceptually belong to, or become a new group if they don't fit any existing one — never bolted onto an unrelated group for convenience.

---

## 11. Sidebar

Fixed-width (256px expanded / 72px collapsed, collapse state remembered per browser), a permanently-dark navy surface in both light and dark content modes — the one part of the UI that does not follow the light/dark toggle, giving the platform a stable structural anchor. Active item: a left accent bar plus a soft teal tint (not a full-row solid fill, which reads heavier than the signal deserves). Collapsed state shows icons only, with tooltips on hover; section groupings collapse to a hairline divider rather than disappearing. The logo and product name sit in a fixed header at the top of the rail; a collapse/expand toggle sits in a fixed footer at the bottom — both never scroll with the nav list.

---

## 12. Header

Two headers exist, with distinct, non-overlapping jobs. **Topbar** (global, one per app): breadcrumb, search, notifications, theme, account — see §10. **PageHeader** (per-screen): an icon badge in the module's categorical color, the page title (bold, 24px), an optional one-line description, and a right-aligned actions slot for the screen's own primary/secondary buttons. The PageHeader always closes with a hairline bottom border and its own bottom padding, giving every screen a consistent "identity zone" clearly separated from the content below it — a screen's content never runs directly up against its own title with no boundary.

---

## 13. Dialogs

Used for focused, single-task interactions that don't need the full page: create/edit forms under ~6 fields, confirmations, and detail drill-downs. Centered, fixed max-width by content type (narrow for simple forms, wide for multi-column forms and embedded tables), soft elevated shadow, scale+fade transition on open/close. The title stays pinned at the top of the dialog even when the body scrolls (long forms), with the dialog itself capped at 85% of viewport height so it never runs off-screen. Every dialog gets an explicit close affordance (top-right X) in addition to Escape and overlay-click — three ways out, always.

---

## 14. Drawers

The Sheet pattern — content anchored to a screen edge (right, by default) rather than centered, used for detail views that benefit from staying visually connected to the row/item that opened them (e.g. a Goods Receipt's detail) rather than fully interrupting the screen the way a centered Dialog does. Slides in/out (not fade), same focus-trap and Escape/overlay-close behavior as Dialogs — the two share one underlying accessible implementation so they never drift into two different interaction models.

---

## 15. Notifications

Two distinct channels, never merged: **Inline Alerts** (banner-style, embedded in the page or dialog, for validation errors and persistent warnings that belong next to the thing that caused them) and **Toasts** (transient, corner-anchored, for confirming the outcome of an action that might otherwise scroll out of view — "Asset created," "Export ready"). Toasts auto-dismiss (success/info faster, errors held longer since they're more likely to need a second read), are dismissible manually, and are success/confirmation-oriented by convention — a destructive or blocking failure gets an inline Alert, not a toast, since the user must not be able to miss it by looking away for a moment.

---

## 16. Empty States

Every list, table, or feed that can be empty gets: a centered icon (never just blank whitespace), a one-line message, and — where the emptiness is due to a filter rather than a true absence of data — different copy that tells the user their filter, not the dataset, is the reason nothing appears. An empty state is a moment to orient the user, not an error to apologize for — no exclamation points, no red.

---

## 17. Loading States

Skeleton placeholders shaped like the real content, everywhere content loads asynchronously — never a bare spinner as the default. A spinner is reserved for in-place button-level "action in progress" feedback (submit, export) where there's no layout to preserve. Skeletons match the real content's approximate shape and count (table: skeleton rows matching real columns; chart: a rectangle matching the chart's real footprint; KPI: a shimmer block matching the value's position) so the transition from loading to loaded never causes a layout jump.

---

## 18. Error States

Same visual grammar everywhere an operation fails: a warning-toned icon, the actual server-provided error message (never a generic "Something went wrong" when a real message exists), and — where relevant — a way to retry without reloading the whole screen. Table/list-level errors render in the same visual position the empty state would occupy, so a user's eye doesn't have to relearn where to look depending on what went wrong. Field-level validation errors render inline at the field, in red, replacing the field's helper text rather than stacking below it.

---

## 19. Success Messages

Confirmations are toasts by default (§15) — brief, corner-anchored, auto-dismissing. A success state is never expressed with the same visual weight as a warning or error (no borrowing amber/red iconography "to be safe") — emerald and a checkmark, consistently, is the only success signature on the platform.

---

## 20. Icons

One icon set platform-wide (Lucide) — mixing icon families is not permitted, even for a single one-off screen, since inconsistent stroke weight/corner radius between icon sets is one of the fastest ways an interface starts to look assembled rather than designed. Icons are always paired with a text label in navigation and buttons (icon-only controls are reserved for dense toolbars and always carry an accessible label + tooltip). Icon sizing follows a fixed scale — 14px inline with text, 16px in buttons/table cells, 20px in badges/headers — never an arbitrary size chosen per screen.

---

## 21. Motion Guidelines

Motion communicates state; it never entertains. Standard timing: **150–200ms** for hover/focus feedback and simple fades (dropdowns, tooltips), **300–500ms** for larger surface transitions (dialogs, drawers, sidebar collapse). Easing is a standard ease-in/ease-out — no bounce, no overshoot, anywhere on the platform; those read as playful, which is the wrong register for software used eight hours a day. Every animated state (loading, opening, closing) must have a static equivalent that still communicates correctly if the user has "reduce motion" enabled at the OS level.

---

## 22. Responsive Rules

Breakpoints: **640px** (sm), **768px** (md), **1024px** (lg), **1280px** (xl) — the platform is designed mobile-aware but desktop-first, since the primary usage context is a warehouse/back-office workstation, not a phone. Below `md`, the sidebar collapses into a drawer triggered from the Topbar rather than staying docked; StatCard/KPI rows reflow from four columns to two to one; the bento analytics grid collapses from its 2/3+1/3 split to a single stacked column, in reading-priority order (primary content first, supporting context after); tables gain horizontal scroll rather than silently truncating columns. Nothing below `md` may rely on hover-only interaction — every hover affordance (row actions, tooltips) needs a tap-accessible equivalent.

---

## 23. Accessibility

Every interactive element is reachable and operable by keyboard alone, in a logical tab order matching visual layout. Every icon-only control carries an accessible label. Focus states are always visible (a 2px teal ring with offset) and never suppressed for aesthetic reasons. Color is never the only signal for status — a status badge always carries a text label alongside its color, so the platform remains usable for color-blind users and in monochrome printouts/screenshots. Text and interactive-element contrast meets WCAG AA at minimum against both the light and dark surface colors. Every dialog and drawer traps focus while open and returns it to the triggering element on close. Motion respects `prefers-reduced-motion`. Touch targets are never smaller than 32px, with 36–40px as the default for primary actions.

---

## 24. Enterprise Design Tokens

The consolidated reference. Every value below is a token, not a one-off — a new screen consumes these, it never hard-codes an equivalent value.

**Color**
| Token | Value |
|---|---|
| `brand-950` (sidebar surface) | #0d0a1d |
| `brand-700` (brand panel surface, e.g. Login) | #2b2459 |
| `accent-400` (Casterly lime core) | #c3d05b |
| `teal-600` / `teal-500` (primary, light/dark) | Interactive primary |
| `emerald-600` | Success semantic |
| `red-600` | Danger semantic |
| `amber-500` | Warning semantic |
| `blue-600` | Informational semantic |
| `slate-200` / `gray-800` | Border, light/dark |
| `slate-50` / `gray-950` | Page canvas, light/dark |

**Radius**
| Token | Value | Used for |
|---|---|---|
| `radius-md` | 6px | Compact controls, dropdown items |
| `radius-lg` | 8px | Buttons, inputs, table containers |
| `radius-xl` | 12px | Cards, icon badges |
| `radius-2xl` | 16px | Dialogs, drawers, hero/command surfaces |
| `radius-full` | 9999px | Badges, avatars, pills |

**Elevation**
| Token | Use |
|---|---|
| `shadow-card` | Minimal resting elevation |
| `shadow-soft` | Standard card/button elevation (the platform default) |
| `shadow-soft-lg` | Dialogs, drawers, popovers — anything floating above the page |

**Spacing** — see §3 (4px base unit, 8px primary rhythm).

**Typography** — see §2 (Inter, fixed 8-step scale).

**Motion** — see §21 (150–200ms micro, 300–500ms macro, standard easing only).

**Breakpoints** — see §22 (640 / 768 / 1024 / 1280).

---

This document is the foundation. Every future screen — regardless of business module — is designed by composing these tokens and patterns, never by introducing a new color, spacing value, font size, motion curve, or one-off component. Where a genuinely new need arises that this system doesn't cover, the answer is to extend this document first, then build the screen — never the reverse.
