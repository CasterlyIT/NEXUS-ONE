# NexusOne Enterprise Design System Specification (v2)

**Subtitle:** Industrial Precision Refinement — elevating the existing platform, not redesigning it
**Scope:** Presentation layer only. No routes, APIs, business logic, permissions, or workflows change as a result of this document or its implementation.
**Status:** Audited against real code. Quick wins below are implemented and verified (tsc/eslint/vite build clean). Medium/long-term items are a roadmap, not a claim of completion.

---

## 0. Framing: what this document is and isn't

Nexus One already has a shipped design language from prior rounds — codenamed "Aurora" internally (`NexusOne_Visual_Identity_Guide.md`) — with a typography scale, an elevation ladder, CVA card variants, atmosphere backgrounds, and a motion system. This document does not replace that work. It audits it against the specific enterprise-MES brief given (precision, speed, trust, industrial workflow, simplicity — explicitly *not* flashy consumer UI), reconciles the two, and closes the real gaps found.

One honest tension surfaced by the audit and worth stating up front: Aurora's "glass," "executive," and "ai" card variants and the ambient background glow lean toward the premium-consumer-SaaS register (think Linear/Vercel marketing pages) more than the Fiori/Dynamics/ServiceNow register this brief asks for. The background glow is already tuned conservatively (3–6% opacity, explicitly documented as "if you have to squint to notice it, that's correct") so it isn't recommended for removal. The recommendation is narrower: reserve `glass`/`executive`/`ai` card treatments for the few surfaces that earn them (login, the Copilot panel, one hero moment per page at most) rather than defaulting every KPI tile to a gradient — which, per the existing Dashboard work, is already the direction the app has been moving (the KPI row today uses the plain `default` card variant, not `executive`).

---

## 1. Layout

**Already standardized (verified across Dashboard, Assets, Work Orders):**
- Every page's root render wraps in `<div className="space-y-6">` — identical vertical rhythm platform-wide.
- Outer container padding/max-width is supplied once, by `AppShell`, not per-page (`p-4 sm:p-6 lg:p-8`, `max-w-7xl` on the content column) — no page can drift from this.
- Dialog/form internals use a secondary, tighter rhythm: `space-y-4`.
- Grid system: Tailwind's standard 12-column responsive grid via `grid-cols-*` breakpoint variants (`sm:`, `lg:`), used consistently for KPI rows and analytics layouts.

**Standard (codified, not changed):**

| Token | Value | Where |
|---|---|---|
| Page max width | `max-w-7xl` | `AppShell` main column |
| Page outer padding | `p-4` / `sm:p-6` / `lg:p-8` | `AppShell` |
| Page-level vertical rhythm | `space-y-6` (24px) | every page root |
| Form/dialog vertical rhythm | `space-y-4` (16px) | every Dialog/Sheet form |
| Card internal padding | `p-5` header/content, `p-5 pt-4` footer | `card.tsx` |
| KPI/analytics grid gap | `gap-4` (16px) | Dashboard, list-page toolbars |
| Section separation | `border-b` + `pb-5` under `PageHeader` | every page |

No changes needed here — this is the strongest, most consistent layer of the existing system and should be left alone.

---

## 2. Typography

Already defined in `index.css` and already meets enterprise-accessibility norms (no size below 11px, no weight below 400 used for body text, tabular-nums on every numeric KPI). Reconfirmed exact values:

| Style | Size | Line-height | Weight | Letter-spacing | Use |
|---|---|---|---|---|---|
| Display | 44px | 1.05 | 700 | -2.5% | Reserved, not yet used on a page (available for a hero metric) |
| Headline | 24px | 1.25 | 700 | -2% | Page title (`PageHeader`) |
| Title | 15px | 1.4 | 600 | -0.6% | Card title |
| Eyebrow | 11px | 1.0 | 600 | +9%, uppercase | Section labels, "Pinned" nav label |
| Numeric | inherits size | — | — | tabular-nums only | Every KPI value, table numeric column |
| Mono-ID | inherits size | — | — | monospace, tabular-nums | Reserved for asset tags/serials/lot numbers/CLY numbers/certificate numbers — defined but **not yet wired into any page** |

Font family: system-native stack (no webfont dependency — Inter-equivalent metrics via `-apple-system, Segoe UI, ...`), confirmed appropriate and already the recommendation from the prior Sidebar Branding round (switching fonts was explicitly rejected then; nothing here changes that).

**Gap identified, not yet closed (medium-term):** `.text-mono-id` exists but no page uses it. Every asset tag, serial number, lot number, CLY number, work order number, and certificate number currently renders in the default proportional font. Wiring this in is a real, valuable, low-risk change — but it touches every list/detail screen's table-column render function, so it's scoped as medium-term below rather than done silently in this pass.

---

## 3. Color System

**Semantic roles, as they exist today (not invented — read directly from `badge.tsx`, `button.tsx`, `alert.tsx`, `ToastContext.tsx`):**

| Role | Color | Background | Text | Used for |
|---|---|---|---|---|
| Primary | Teal | `bg-teal-600` (solid) / `bg-teal-50` (tint) | white / `text-teal-700` | Primary actions, active nav state, "healthy/in-progress" |
| Secondary | Slate/Navy | bordered white or `bg-brand-950` (sidebar) | `text-slate-700` | Secondary actions, chrome |
| Success | Emerald | `bg-emerald-50` | `text-emerald-700` | Completed, approved, certified, registered |
| Warning | Amber | `bg-amber-50` | `text-amber-700` | Pending, in-progress, needs-attention states |
| Error/Danger | Red | `bg-red-50` | `text-red-700` | Failed, rejected, scrapped, cancelled |
| Info | Blue | `bg-blue-50` | `text-blue-700` | **Gap — Badge had no Info tone; added this pass (Section 15).** |
| Neutral | Slate | `bg-slate-100` | `text-slate-700` | Draft, received, open, not-yet-actioned |
| AI signal | Violet | `shadow-glow-violet` | `text-violet-*` | Reserved exclusively for AI-generated/AI-powered surfaces (Copilot) — never a generic accent |

Every color has exactly one job, per the existing Visual Identity Guide's own rule — this pass didn't change that rule, it closed the one place a real status value had no color at all (Section 15).

**Not yet tokenized (medium-term):** these semantic roles are expressed as literal Tailwind classes at each component (`bg-emerald-50`, `bg-red-50`, etc.), not as named CSS custom properties (`--color-success`, `--color-warning`, etc.) the way brand/accent colors already are in `@theme`. Promoting them to real tokens is a mechanical, low-risk refactor — but it touches five components at once and needs a visual pass across dark mode, so it's scoped as medium-term, not done blind in this pass.

---

## 4. Elevation

**Current state (audited):** 11 distinct shadow values exist (`shadow-card`, `shadow-soft`, `shadow-soft-lg`, `shadow-float`, `shadow-xs`, `shadow-md`, plus five `shadow-glow-*` variants). The brief asks for 3–4 tiers. Recommendation — a 4-tier model, reusing existing tokens rather than inventing new ones:

| Tier | Token | Use |
|---|---|---|
| 1 — Resting | `shadow-xs` / `shadow-soft` | Cards, table rows, default state |
| 2 — Raised | `shadow-md` | Hover state, sticky table header |
| 3 — Overlay | `shadow-float` / `shadow-soft-lg` | Dialog, Sheet, Popover, Dropdown, Tooltip |
| 4 — Signal (not a real elevation tier) | `shadow-glow-*` | Reserved strictly for the AI/status accent use already documented — never a stand-in for tier 1–3 |

**Not changed this pass (medium-term):** collapsing `shadow-card`/`shadow-soft` into one token and `shadow-float`/`shadow-soft-lg` into one token would require grep-verifying every one of their consuming files individually before removing either name — real work, not risky-but-fast. Documented here as the target state; not executed blind.

---

## 5. Border Radius

**Audited usage:** `rounded-full` (42 occurrences), `rounded-lg` (44), `rounded-md` (43), `rounded-xl` (10), `rounded-2xl` (9) — heavily used but not tiered by a written rule, even though the *de facto* pattern across primitives is already fairly consistent:

| Tier | Radius | Applies to (today) |
|---|---|---|
| Controls | `rounded-lg` | Buttons (default), Inputs, Menus |
| Small controls | `rounded-md` | Button `sm` size, Tooltip, Skeleton |
| Surfaces | `rounded-xl` | Card (all variants) |
| Large surfaces | `rounded-2xl` | Dialog, Sheet, Popover |
| Pills | `rounded-full` | Badge, Chip, Avatar |

**Not changed this pass (medium-term):** this table documents the rule the codebase is already mostly following; a few outlier usages exist but a blind find-and-replace across 40+ files without visual verification per screen is exactly the kind of "looks fine in a diff, breaks a screen" risk not worth taking without a browser to check each result. Flagged as a mechanical sweep for a future round with visual QA.

---

## 6. Icons

- **Library:** `lucide-react` — already the only icon library in use platform-wide (confirmed, no mixed libraries).
- **Sizing (already consistent by convention, now documented as the rule rather than left implicit):**

| Size | Class | Use |
|---|---|---|
| Inline/dense | `h-3.5 w-3.5` | Table row actions, chip icons, dismiss buttons |
| Standard | `h-4 w-4` | Buttons, form fields, most icons |
| Section/header | `h-5 w-5` | PageHeader icon, empty-state icon (scaled up to `h-7 w-7` specifically for empty states) |

- **Status icons:** `CheckCircle2` (success), `AlertTriangle` (warning/error), `Info` (info) — consistent across Alert and Toast already.
- **Manufacturing/workflow icons:** `Workflow`, `ClipboardList`, `ClipboardCheck`, `Truck`, `PackagePlus`, `FileClock` — already in active use on the Dashboard KPI row; no new icon vocabulary needed, reuse this set for any new manufacturing-stage indicator rather than introducing new icons per screen.

---

## 7. Buttons

**Existing variants (verified in `button.tsx`):** `default` (primary, teal), `secondary`, `outline`, `ghost`, `destructive`, `link`, `success`, `info`, `accent`. Sizes: `default` (h-9), `sm` (h-8), `lg` (h-10), `icon` (h-9 w-9, square). Loading state exists (`isLoading` prop, spinner + auto-disable). Disabled state exists (`disabled:opacity-50 disabled:pointer-events-none`). Focus-visible ring exists (`ring-2 ring-teal-500/40 ring-offset-2`).

**One deliberate recommendation against the brief's own list:** the brief asks to standardize a "Floating" (FAB) button. This is a Material Design / consumer-app pattern almost never seen in SAP Fiori, Dynamics 365, ServiceNow, or Jira — the same reference products the brief opens with — because a persistent floating button competes with dense toolbars and table actions for attention, which directly contradicts the brief's own "avoid flashy consumer UI" instruction. **Recommendation: do not add a floating variant.** Every primary action in an enterprise data screen already has a fixed, always-visible home (PageHeader action slot, table toolbar) — a FAB would be redundant, not additive. Flagging this rather than silently adding or silently dropping it.

**Already sufficient, no change needed:** Primary/Secondary/Outline/Ghost/Danger/Icon/Loading/Disabled are all covered today.

---

## 8. Cards

**Existing CVA variants (verified in `card.tsx`):** `default`, `executive`, `analytics`, `workspace`, `glass`, `floating`, `inspector`, `timeline`, `alert`, `ai`. Padding is already standardized (`p-5` header/content, `p-5 pt-4` footer) across every variant.

**Recommendation (usage discipline, not a code change):** map the brief's requested categories onto what already exists rather than adding new variants:

| Brief's category | Use this existing variant |
|---|---|
| KPI card | `default` (StatCard already wraps this) |
| Summary card | `default` or `analytics` (top accent bar) |
| Detail card | `default` |
| Dashboard card | `default` / `analytics` |
| List card (table wrapper) | `default` |
| Empty state card | N/A — `EmptyState` renders inside any card's `CardContent`, not its own card variant |

`executive`, `glass`, and `ai` are reserved for the few surfaces that earn a premium treatment (login, Copilot) — not a default choice for ordinary content, consistent with the Section 0 framing.

---

## 9. Status Indicators — the largest real gap found, and the one fixed this pass

**What the audit found:** `StatusBadge`'s color map (`STATUS_BADGE_COLORS` in `badge.tsx`) covered generic action-log words (`draft`, `submitted`, `approved`, `active`, ...) but **did not contain a single one of the real Asset status enum values** except `registered`. That means every Asset status chip on the platform — `triaged`, `data_wipe_pending`, `data_wiped`, `awaiting_parts`, `in_repair`, `in_refurbishment`, `qc_pending`, `qc_failed`, `certified`, `packed`, `in_stock`, `scrapped` — was silently rendering as the same flat grey fallback. A QC failure and a healthy in-stock unit looked identical in a status chip. This is now fixed (Section 15).

**Standardized mapping (implemented, not proposed):**

| Status family | Color | Real values |
|---|---|---|
| Neutral | Slate | `received`, `draft`, `open`, `created`, `pending` |
| Needs action / in motion | Amber | `triaged`, `data_wipe_pending`, `awaiting_parts`, `in_repair`, `in_refurbishment`, `qc_pending`, `submitted`, `inspected`, `assigned`, `in_progress` |
| Healthy / complete | Emerald | `registered`, `certified`, `packed`, `active`, `approved`, `completed`, `closed` |
| Informational state | Blue *(new — see Section 15)* | `data_wiped`, `in_stock` |
| Failed / stopped | Red | `qc_failed`, `scrapped`, `cancelled`, `rejected`, `retired`, `skipped`, `inactive` |

Colors are copied 1:1 from `DashboardPage.tsx`'s own `STATUS_HEX` chart-color map and `ATTENTION_STATUSES` tone list — a status now reads the same color on a badge as it does on the Dashboard's donut chart. One decision, reused everywhere, not redecided per screen.

---

## 10. Animation

**Standard, enforced this pass: every duration must be ≤ 200ms** (brief said "below 250ms"; 200ms was chosen as a clean, comfortably-under number rather than sitting right at the edge). Found and fixed:

| Element | Was | Now |
|---|---|---|
| Page-enter fade (`.enter-fade-up`) | 450ms | 200ms |
| Card/tile hover-lift | 250ms (at the ceiling) | 180ms |
| Sheet/Drawer open+close | 500ms open / 300ms close | 200ms both |
| Inspector panel slide | 300ms | 200ms |
| Toast slide-in | 300ms | 200ms |

Dialog, Dropdown, Select, Popover, and Tooltip use Radix's default `animate-in`/`animate-out` utilities with no explicit override — already under the ceiling, left untouched.

---

## 11. Empty States

`EmptyState` already existed with icon/title/description/action support. This pass adds **six named, opt-in presets** matching the brief's exact list — `variant="no-data" | "search" | "permission-denied" | "offline" | "error" | "coming-soon"` — each with a sensible default icon and tone (amber for permission-denied, red for error, teal for coming-soon, slate for the rest). `variant` is strictly additive: every existing call site that doesn't pass it renders exactly as before. Screens can now write `<EmptyState variant="permission-denied" description="..." />` instead of hand-picking an icon.

---

## 12. Notifications

- **Toast:** `success` / `error` / `info` existed; **`warning` added this pass** (amber, matching the existing inline Alert's warning tone) — a background job finishing with partial results now has a correct tone to use instead of being forced into `error` or `info`.
- **Alert (inline):** `error` / `success` / `warning` already existed, unchanged.
- **Confirmation dialogs:** already handled via the existing `Dialog` primitive — no separate confirmation component exists or is needed; every destructive action already routes through a Dialog + the Undo-toast pattern (`useUndoableAction`).
- **Background jobs / progress notifications:** no long-running-job UI exists today (there are no long-running async jobs in the current API surface to report on) — flagged as not applicable rather than built speculatively.

---

## 13. Loading Experience

- **Skeleton:** was a single bare rectangle; **this pass adds a `variant` prop** (`rect` default / `text` / `circle`) so text-line and avatar placeholders reuse one component instead of each call site hand-rolling height/rounding. `rect` is byte-identical to the prior-only behavior.
- **Spinners:** `Loader2` (lucide) already used consistently for button loading state and route-transition fallback — not a mix of libraries.
- **Upload/processing progress:** no file-upload or long-running processing flow exists in the current app (Register & Tag, Quick Add, etc. are all synchronous request/response) — flagged as not applicable rather than built speculatively.

---

## 14. Accessibility

**Already in place:** WCAG-conscious color contrast on every semantic tint/text pairing audited (e.g., `text-teal-700` on `bg-teal-50` clears AA for normal text), keyboard-navigable Radix primitives throughout (Dialog/Dropdown/Select/Tooltip all trap/return focus correctly out of the box), visible focus rings on Button (`ring-2 ring-teal-500/40 ring-offset-2`) and form inputs, a skip-to-content link (`AppShell`), and a screen-reader-friendly toast (`role="status"`).

**Gap found and fixed this pass:** `prefers-reduced-motion` previously only disabled `.enter-fade-up`; `.hover-lift`'s transform/shadow transition and every Radix `animate-in`/`animate-out` (Dialog, Sheet, Dropdown, Select, Popover, Tooltip) kept animating regardless of the user's OS-level preference. Now covered platform-wide from one CSS rule.

**Not verified this pass (medium-term):** a full automated a11y sweep (axe-core or similar) across all ~18 screens, and manual touch-target sizing verification on the mobile sidebar drawer — recommended as a dedicated round rather than a side effect of this one.

---

## 15. What was actually changed in code this pass (quick wins, implemented and verified)

1. **`badge.tsx`** — added an `info` (blue) badge variant, and extended `STATUS_BADGE_COLORS` with every real Asset/Work-Order/Goods-Receipt/Purchase-Order status value (Section 9). Highest-value fix in this pass: it corrects what users see on the Assets/Work Orders/Purchase Orders screens every single day.
2. **`ToastContext.tsx`** — added a `warning` variant; tightened the toast slide-in animation from 300ms to 200ms.
3. **`skeleton.tsx`** — added `variant: "rect" | "text" | "circle"`, additive and backward-compatible.
4. **`EmptyState.tsx`** — added six opt-in `variant` presets (Section 11), strictly backward-compatible.
5. **`sheet.tsx`** (Drawer) — animation duration 500ms/300ms → 200ms/200ms.
6. **`inspector-panel.tsx`** — animation duration 300ms → 200ms.
7. **`index.css`** — `.enter-fade-up` 450ms → 200ms; `.hover-lift` 250ms → 180ms; `prefers-reduced-motion` broadened to cover `.hover-lift` and every Radix animate-in/out, not just the page-enter fade.

Verified: `tsc -b --noEmit --force` (0 errors), `eslint .` (0 errors, same 6 pre-existing warnings as every prior round), `vite build` (succeeds, same known chunk-size notice).

**Deliberately not done in this pass (see each section above for why):** shadow-token consolidation (needs a per-file usage audit before removing any name), border-radius mechanical sweep (needs visual QA per screen), semantic color tokenization (touches 5 components + dark mode, needs a visual pass), `.text-mono-id` rollout to asset/serial/lot/certificate numbers (touches every list/detail screen's render function), automated accessibility audit, and adding a Floating button variant (recommended against, Section 7).

---

## 16. Roadmap

**Quick wins (done this pass):** Sections 9, 10, 11, 12, 13, 14's `prefers-reduced-motion` fix — all listed in Section 15.

**Medium-term (safe, mechanical, but needs visual verification per screen — not done blind):**
- Roll `.text-mono-id` onto every asset tag / serial / lot / CLY / certificate / work-order number column.
- Tokenize success/warning/error/info/neutral as real `@theme` custom properties instead of literal Tailwind classes at each component.
- Consolidate the 11 shadow tokens down to the documented 4-tier model (Section 4), one file at a time.
- Sweep border-radius usage to the documented tier table (Section 5) with a before/after screenshot per page.

**Long-term (real feature work, not a presentation-layer tweak):**
- A background-job/progress-notification system, once any actual long-running async operation exists in the API (none does today).
- A dedicated automated accessibility audit (axe-core in CI) across all ~18 screens.
- Promoting `executive`/`glass`/`ai` card variants from "available" to "used" on the specific 2–3 surfaces recommended in Section 0/8, with design review before each.
