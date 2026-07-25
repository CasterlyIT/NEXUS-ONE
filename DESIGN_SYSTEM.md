# Nexus One 2026 Enterprise Design System

Status: implemented (decision 2026-07-23, full-app rebrand pass). This document is the source of truth for Nexus One's own visual identity — an original design language, not a copy of SAP/Dynamics/Odoo/Oracle/ServiceNow. For the theme engine (light/dark, persistence, CSS variables) see `THEME_GUIDE.md`. Backend, APIs, database, auth, and business logic were not touched by this pass — see each phase's own scope note below.

## Brand

Nexus One's interactive language is built on three original hues, distinct from Casterly's own logo colors (which remain reserved for literal brand-mark surfaces — the Login panel lockup, sidebar wordmark — and are untouched by this pass):

| Role | Hue | Base | Used for |
|---|---|---|---|
| Primary | Deep Enterprise Blue | `#1f49d6` | Buttons, links, active nav, focus rings, form required-indicators |
| Secondary | Slate Indigo | `#52449e` | AI/Copilot surfaces, secondary emphasis, the "this came from AI" glow signal |
| Accent | Electric Cyan | `#06b6d4` | The `accent` button/badge variant, accent glow, atmosphere gradient |
| Success | Emerald | `#059669` | Unchanged — already matched the brief |
| Warning | Amber | `#d97706` | Unchanged — already matched the brief |
| Danger | Ruby | `#e11d48` | Destructive actions, error states, failing/negative status chips (was plain red) |

Brand personality: professional, innovative, reliable, modern, minimal, intelligent. Avoid: outdated admin-template chrome, Bootstrap defaults, generic ERP look, flat corporate UI, over-coloring, clutter.

## Design Tokens

All tokens live in `frontend/src/index.css`'s `@theme` block (Tailwind v4, CSS-first — there is no `tailwind.config.js`). Every token is a real CSS custom property, so both a literal Tailwind utility (`bg-primary-600`) and an arbitrary-value reference (`var(--color-primary-600)`) work.

**Color scales** (each a full 50–950 ramp unless noted): `--color-primary-*`, `--color-secondary-*`, `--color-accent-*` (50–900), `--color-ruby-*` (50–900), plus the pre-existing `--color-brand-*` (Casterly navy, untouched) and Tailwind's own `emerald`/`amber`/`blue`/`slate`/`gray` scales for Success/Warning/Info/Neutral.

**Semantic aliases** (tint/solid/text triplets, for call sites that want "the danger color" without picking a specific shade number): `--color-primary-tint/-solid/-text`, `--color-success-*`, `--color-warning-*`, `--color-danger-*` (now aliased to the Ruby scale), `--color-info-*`, `--color-neutral-*`.

**Elevation**: `--shadow-xs/-md/-soft/-soft-lg/-float/-card` (the resting → raised → overlay scale), aliased as `--shadow-tier-resting/-raised/-overlay`; plus signal glows `--shadow-glow-primary`, `--shadow-glow-accent`, `--shadow-glow-secondary`, `--shadow-glow-amber`, `--shadow-glow-ruby` (each has a deprecated `-teal`/`-lime`/`-violet`/`-red` alias for call sites that haven't been renamed, so nothing broke when the underlying hues changed).

**Radius**: `--radius-sm` (0.375rem) / `-md` (0.5rem) / `-lg` (0.75rem) / `-xl` (1rem) / `-2xl` (1.25rem) — documents the corner radii already in use (`rounded-lg`/`rounded-xl` are the component library's de facto default).

**Motion**: `--ease-premium` (the one easing curve every hover-lift/panel-slide/entrance animation uses) and a duration scale `--duration-fast` (120ms) / `-base` (180ms) / `-slow` (280ms), documenting the timings already baked into `.hover-lift`/`.enter-fade-up`.

**Typography**: `--font-sans` (Inter stack), `--font-mono` (native OS monospace, for machine identifiers only — `.text-mono-id`), a tracking scale (`--tracking-display/-headline/-title/-eyebrow`), and typographic utility classes `.text-display` / `.text-headline` / `.text-title` / `.text-eyebrow` / `.text-numeric` / `.text-mono-id`.

## Component Library

All shared components live under `frontend/src/design-system/components/`. Retheming the primitives below cascades the new identity across the entire app automatically, since every page composes these rather than hand-rolling styles (CLAUDE.md's reuse mandate) — no page-by-page visual rewrite was needed for color.

- **Button** (`ui/button.tsx`) — `default` (primary blue), `secondary`, `outline`, `ghost`, `destructive` (ruby), `link` (primary), `success` (emerald), `info` (blue, semantic — intentionally not rebranded), `accent` (cyan). Sizes `sm`/`default`/`lg`/`icon`.
- **Badge** (`ui/badge.tsx`) — `default` (primary), `slate`, `success`, `warning`, `destructive` (ruby), `info`, `outline`; plus `StatusBadge`/`RoleBadge`, a single color map covering every status string on the platform (Goods Receipt, Work Order, Purchase Order, Asset, etc.) so a status reads the same color everywhere it appears.
- **Card** (`ui/card.tsx`) — 10 families: `default`, `executive` (Casterly-navy gradient hero), `analytics` (primary accent bar), `workspace`, `glass`, `floating` (hover-lift), `inspector` (primary left rail), `timeline`, `alert` (amber left rail), `ai` (accent→secondary gradient + glow — the "this came from AI" signal).
- **Input / LabeledInput / LabeledSelect / LabeledTextarea / LabeledDate / LabeledCheckbox** (`ui/input.tsx`, `ui/labeled-field.tsx`) — primary-blue focus rings, primary required-field asterisk, `error`/`hint` slots, compact `GridInput`/`GridSelect` variants for spreadsheet-style editable tables.
- **EnterpriseTable** (`data/EnterpriseTable.tsx`) — the platform's one data-table component (~30 screens): sticky header (always on), opt-in frozen leading column (`sticky`/`stickyWidth` per column), opt-in bounded height + dual scrollbars (`maxBodyHeight`), density toggle, column visibility toggle (persisted per table), row selection + bulk actions, sortable columns, loading skeletons, empty states, row-selection highlight now in primary blue (was teal).
- **Navigation shell** (`shell/AppShell.tsx`, `AppSidebar.tsx`, `Topbar.tsx`, `ProfileMenu.tsx`, `GlobalSearch.tsx`, `NotificationsMenu.tsx`, `AtlasWidget.tsx`, `Breadcrumb.tsx`) — active nav state, global search, notifications, profile menu, and the Atlas Copilot widget all now key off primary blue instead of teal.
- **PageHeader** (`shell/PageHeader.tsx`) — the reusable page-title/icon-badge/description/actions header every screen uses; its 13-color `iconColor` palette (brand/indigo/blue/amber/orange/green/emerald/teal/cyan/purple/red/slate/accent) is a deliberate multi-hue system for grouping screens by business area (Operations = blue, Master Data = indigo, Platform = purple) and was intentionally left as-is — those named colors are distinct design choices, not stand-ins for the app's primary accent.
- **Forms** — the Smart Form framework (`smart-form/`): sectioned, collapsible, with a progress indicator, autosave (edit mode), and discard-confirmation built in; every `Labeled*` field supports inline on-blur validation via its `error` prop.
- **Reporting** — `EnterpriseReportViewer`/`EnterpriseFilterBar`/`EnterpriseReportToolbar`/`EnterpriseExportDialog`/`EnterpriseDateRangePicker`, the shared framework behind every report page (search, status/company/date filters, column visibility, CSV/PDF export, applied-filters summary).
- **Feedback** — `Alert`, `Toast` (via `ToastContext`), `EmptyState`, loading skeletons, `useUndoableAction` (optimistic delete + Undo toast, replacing `window.confirm()`).

## Table Experience

Every `EnterpriseTable`-based screen supports: search (where the backend accepts a `q` param — see the "Known gaps" section for the few that don't yet), status/type filters where the resource has one, sorting, pagination, column density toggle, column visibility toggle, row selection + bulk actions, CSV export respecting current filters, sticky header, opt-in frozen leading column, opt-in bounded height with always-visible scrollbars, loading skeletons, and empty states with contextual messaging (different copy for "no records" vs. "no search matches").

## Accessibility

Required-field indicators are visual, not just a native browser tooltip on submit. Every icon-only row action (`RowActionButton`) has a label visible on hover and keyboard focus (not hover-only). Reduced-motion is respected platform-wide from one place (`@media (prefers-reduced-motion: reduce)` in `index.css`) rather than a per-component opt-out. Focus-visible rings are never removed, only recolored to match the new primary hue.

## Known, deliberate gaps

Being carried forward honestly rather than silently claimed as done:

- **Danger/Ruby is not yet swept into every inline usage.** The shared `Button`/`Badge`/`StatusBadge` components (used by the large majority of destructive actions and failing-status chips) are fully rebranded to Ruby. A handful of page-level components that expose their own named-color palette (`StatCard.tsx`, `Timeline.tsx`, `KanbanBoard.tsx`, `PageHeader.tsx`'s `iconColor` map) still have a literal `red`/`teal` option in their own palette by design — those are intentional multi-color choices for grouping/tone, not the app's single primary/danger accent, so they were left alone rather than force-migrated.
- **No resizable columns or column grouping in `EnterpriseTable` yet** — density/visibility/sort/sticky/bounded-height are built; drag-to-resize and multi-level grouping are not.
- **No "Saved Views" (named, shareable filter presets) yet** — `SavedFilters.tsx` exists as a component but isn't wired into every list screen.
- **Search is real everywhere it exists, but a few resources still have no backend search param at all** (Companies/Employees/Suppliers/Manufacturers/Device Models/Users now do, as of the 2026-07-23 search rollout — see `Backend_Search_Param_Scope.md` for the resources that were in scope for that pass).
