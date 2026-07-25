# NEXUS One — UX Audit & Navigation/Dashboard Redesign Spec

A note before the audit itself: no screenshot actually came through with this request — the message referenced "the attached screenshot" but the turn contained text only. Everything below is assessed against the real, current source (I've built and rebuilt this dashboard and sidebar several times over this project), not a guess at what the screenshot might show. Where that matters for a specific finding, it's called out explicitly. This is a spec document — no code changes accompany it, matching how the Visual Identity Guide and EOS Roadmap were handled earlier in this project.

---

## 1. Complete UX Audit

NEXUS One today is a genuinely well-built CRUD application wearing progressively nicer clothes. Across this project it has gone through a real design system (tokens, primitives, EnterpriseTable, InspectorPanel, KanbanBoard), a structural redesign (grouped nav, richer PageHeader), a "premium" pass (glass surfaces, bento grids, an Aurora visual identity with its own atmosphere and card families), and one flagship workspace rebuild (Work Orders → Technician Workspace). What it has not had is an information-architecture rethink: the sidebar is still sixteen items in four labeled groups with no collapse behavior, and only two of eighteen screens (Dashboard, Work Orders) have been rebuilt as a purpose-built workspace rather than a table-plus-modal CRUD screen. The visual language has outpaced the structure underneath it — Aurora makes the app look premium, but clicking past the dashboard still mostly lands you in a card-and-table pattern from three rebuilds ago.

That gap is exactly the right thing to fix next, and it's a structural problem, not a visual one — more gradients won't touch it.

---

## 2. Problems Found

Assessed against the actual current implementation, not assumed:

1. **The sidebar has its own internal scroll region** (`AppSidebar.tsx`'s nav wrapper is `overflow-y-auto` independent of the page's own scroll), with default browser scrollbar styling — no auto-hide-until-hover treatment exists. Real, unfixed.
2. **All sixteen nav items render at once**, grouped into four labeled sections (Overview / Operations / Master Data / Platform) but with no collapse/expand per group, no icon-only mode toggle exposed at the group level (only the whole-rail collapse does that), and no pin/unpin. Real, unfixed.
3. **"Navigation looks like an old admin template"** — partially fixed, partially not. The sidebar is Casterly-navy with grouped sections and a left accent-bar active indicator (not the generic "full-row blue highlight" AdminLTE pattern), so it's already a step past a stock template. What it's missing is exactly what's in Section 5 below: collapsible trees, pin/unpin, a scalable pattern for the 100+ modules the platform will eventually carry.
4. **"Dashboard starts with a huge welcome banner that wastes valuable space"** — this was true four rebuilds ago and no longer is. The current Dashboard opens with an "Executive Command Center" hero (a compact gradient band with identity + quick actions, not a full-height welcome banner) followed immediately by a KPI bento grid. If what's rendering for you still shows a large banner, that's almost certainly a stale dev server or browser cache, not the current source — worth checking before this gets "fixed" a second time.
5. **"Dashboard cards are generic and don't provide operational insights"** — true, and the more important finding here. The bento grid's KPI tiles are Total Assets, Open Work Orders, Awaiting Parts, and a general Attention tile — reasonable counts, but none of them are refurbishment-pipeline metrics (nothing about QC pass rate, turnaround time, or where devices are stuck). Section 8 addresses this directly.
6. **"Dashboard does not reflect a refurbishment workflow"** — correct and unaddressed. There is no visual representation anywhere in the app of a device's stage-by-stage journey (Received → Diagnostics → QC → Repair → Certification → Ready → Dispatched). The 14-state `ASSET_STATUSES` enum exists in the data model and drives a donut chart on the dashboard today, but a donut chart is a distribution view, not a pipeline view — it tells you "how many are in each state," not "here is the flow and here is where it's backing up."
7. **No visual identity signaling "asset refurbishment platform"** — mostly fixed by the Aurora Visual Identity pass (navy/lime brand identity, a monospace token reserved for serial/lot/certificate/work-order numbers, workspace-specific moods planned for Technician/QC/Warehouse). Not yet extended past the shell and two workspaces, so most screens still don't feel domain-specific yet — this is a rollout gap, not a design gap.
8. **Weak information hierarchy** — real, and it's a navigation-and-content problem more than a typography problem (Aurora already fixed the type-scale side of this). The flat nav gives every screen equal visual weight regardless of how often it's used; there's no "recently used" or "pinned" mechanism to let frequency establish its own hierarchy.
9. **"Everything feels like CRUD screens"** — accurate for sixteen of eighteen screens. Two (Dashboard, Work Orders) are real workspaces with Inspector panels, Kanban views, and domain-specific heroes. The other fourteen — Assets (partially: it has an Inspector panel now), Companies, Employees, Suppliers, Manufacturers, Device Models, Users, Audit Log, Goods Receipts, Asset Workflow, Certificates, Inventory Locations, Purchase Orders, Copilot — are table + create/edit-modal patterns.
10. **Lacks a modern design language** — this is the one finding I'd push back on hardest. NEXUS One has a documented design language (the Aurora Visual Identity Guide: color system, elevation ladder, card families, motion system, typography scale) that most enterprise SaaS products this size don't bother writing down at all. The real problem isn't the absence of a design language — it's that the language exists in the shell and two screens and hasn't reached the other fourteen. Calling that "lacks a design language" undersells the work and would lead to solving the wrong problem (inventing a second language instead of finishing the rollout of the first).

---

## 3. Why These Are Problematic

The sidebar and hierarchy problems (1, 2, 8) compound as the platform grows. Sixteen items across four flat groups is already borderline — the request itself says this needs to scale to 100+ modules across HR, CRM, Finance, and Procurement per the platform's own charter (One Platform, not sixteen standalone apps). A flat list that's already a little crowded at sixteen becomes unusable at sixty. This is the one category in this audit that isn't a matter of polish; a navigation model that doesn't scale will eventually block the platform's own stated growth plan, which is a business risk, not a cosmetic one.

The dashboard content problem (5, 6) is a trust problem more than a visual one. An operations dashboard that shows "how many assets exist" instead of "where is the backlog right now" doesn't help a warehouse manager make a decision at 8am — they still have to click into Work Orders and Asset Workflow to find out what actually needs attention today. A dashboard that requires navigating away to answer its own implied question isn't doing its job.

The CRUD-screen problem (9) is a consistency-of-experience problem. A user who spends their whole shift in Work Orders (a real workspace) and then opens Purchase Orders (a table-and-modal) experiences two different products stitched together. That inconsistency reads as "unfinished," which undercuts the credibility of the two screens that are genuinely well-built.

---

## 4. Proposed Information Architecture

Grouped by the physical flow of a device through the business, per the request's structure — mapped honestly against what exists today. Bold items are real, live screens. Items marked *(role exists, no screen yet)* have a backend permission already defined (`ALLOWED_ROLES` includes `qc` and `dispatch`) but no dedicated page — meaning the platform is backend-ready for these workspaces and frontend-behind, not that they're being invented from nothing. Items marked *(no backend concept yet)* would need a real architectural decision before a screen could be built, not just a UI exercise.

**Overview**
- **Dashboard**

**Operations**
- Procurement → **Purchase Orders**, **Suppliers**
- Refurbishment → **Goods Receipts** (intake), **Asset Workflow** (diagnostics + triage)
- Repair → **Work Orders** (already the Technician Workspace)
- Inventory → **Inventory Locations**

**Asset Lifecycle**
- Diagnostics → currently a stage inside **Asset Workflow**, not a separate screen. Promoting it to its own workspace is reasonable given how much the diagnostics stage differs in job from triage, but it's a scope decision, not a given — flagged for your call.
- QC → *(role exists, no screen yet)*. `qc` is a defined role in the backend's `ALLOWED_ROLES`, and `qc_pending`/`qc_failed`/`certified` are real asset statuses, but there is no dedicated QC workspace today — QC actions currently happen wherever Asset Workflow exposes them. This is the single highest-value net-new workspace to build, precisely because the backend is already waiting for it.
- Certification → **Certificates**
- Dispatch → *(role exists, no screen yet)*. `dispatch` is a defined role, but there's no asset status literally named "dispatched" — the closest terminal states are `packed` and `in_stock`. Building a Dispatch workspace either means introducing a real `dispatched` status (a schema change, needs sign-off) or building the workspace around the existing `packed → in_stock` transition. Flagged, not decided here.

**Administration**
- Master Data → **Companies**, **Employees**, **Suppliers**, **Manufacturers**, **Device Models**
- **Users**
- Audit Log → currently grouped under "Platform," reasonable to move here
- Settings → *(no backend concept yet)*. No settings/configuration entity or page exists in the platform today. Worth naming as a placeholder in the nav tree so its eventual home is decided now rather than bolted on awkwardly later, but there's nothing to link to yet.

**Platform** (kept as a group rather than folded away — Copilot and cross-cutting AI tools don't belong inside any single device-lifecycle stage)
- **Copilot**

This mapping surfaces something worth saying plainly: your proposed IA is right, and two of its module names (QC, Dispatch) are pointing at a genuine, real gap between what the backend already permits and what the frontend has built. That's a strong signal for where to spend the next real workspace-building effort, not just a navigation relabeling exercise.

---

## 5. New Navigation Structure

Structural replacement for the current flat `NavList` (`nav-items.ts` + `AppSidebar.tsx`):

- **Collapsible module groups.** Each of the five groups above becomes an expand/collapse tree node (chevron + label), not just a static section header. Default state: Overview and whichever group contains the user's most-used screen (see "recently used" below) expanded; the rest collapsed. State persists per-user in the same `localStorage` pattern already used for the whole-rail collapse (`nexusone.sidebar.collapsed`).
- **Icon-only rail mode** already exists (the 72px collapsed rail) — extend it so collapsed groups still show their icon stack in a flyout on hover, the way VS Code's Activity Bar or Linear's collapsed sidebar behaves, so icon-only mode doesn't just hide navigation, it compresses it.
- **Pin/unpin.** A small pin affordance per leaf item, promoting pinned items into a new "Pinned" pseudo-group at the top of the rail, above Overview — this is the direct mechanism for letting usage frequency, not org-chart logic, drive visual priority (Section 2, finding 8).
- **Recently used.** A lightweight client-side ring buffer (last 5 visited routes, keyed by user) rendered as a second pseudo-group under Pinned. No backend change required — this can read the existing route history from `react-router`.
- **Auto-hide scrollbar until hover.** A CSS-only fix (`scrollbar-gutter` + opacity-on-hover thumb styling, or an overlay-scrollbar utility) applied to the same nav wrapper that already scrolls independently — this directly answers finding 1 without restructuring anything else.
- **Scalability to 100+ modules.** The combination above (collapsed-by-default groups + pinned + recently used + a global command palette per Section 12) is what actually solves this, not a taller sidebar. At 100 modules, nobody scans a list — they search, or they use their five pinned items. The nav tree is there for discovery and orientation, not as the primary daily-use mechanism once the module count grows.

---

## 6. Dashboard Wireframe

```
┌──────────────────────────────────────────────────────────────────┐
│  Aurora hero band (compact, not full-height)                     │
│  Good afternoon, Nandeesh          [Quick Add ▾]  [Command ⌘K]   │
├──────────────────────────────────────────────────────────────────┤
│  KPI strip — 5 tiles, horizontally scrollable on narrow widths   │
│  [Today's  ][Diag-  ][QC     ][Repair ][Ready to]                │
│  [Inward   ][nostics][Passed ][Queue  ][Dispatch]                │
├──────────────────────────────────────────────────────────────────┤
│  Workflow Pipeline (full width, see Section 8)                   │
│  Received → Diagnostics → QC → Repair → Certification → Ready →  │
│  Dispatched   (each node shows a live count + tap-to-filter)      │
├───────────────────────────────┬────────────────────────────────┤
│  Secondary KPIs (4-tile grid) │  Attention / Action panel        │
│  Revenue Today* Inventory     │  SLA breaches, awaiting parts,   │
│  Health  Pending POs  Eng.    │  QC failures needing re-work     │
│  Efficiency*                  │                                  │
├───────────────────────────────┴────────────────────────────────┤
│  Recent Activity (Timeline)   │  Top Failure Reasons (chart)     │
└──────────────────────────────────────────────────────────────────┘
```
`*` = KPI not yet computable from current data — see Section 8.

---

## 7. Dashboard Layout

A CSS Grid, extending the existing bento pattern rather than replacing it:

- **Row 1 — Hero**, full width, the same compact gradient band already built, kept as-is structurally (identity + quick actions), re-themed with pipeline framing in its copy rather than generic "welcome."
- **Row 2 — Primary KPI strip**, five Executive/Analytics-family cards (Section 9), `grid-cols-5` on desktop collapsing to a horizontally-scrollable row under 1024px rather than wrapping to multiple lines, since five KPIs wrapping to 2+3 breaks the "read left to right, in pipeline order" intent.
- **Row 3 — Workflow Pipeline**, full width, its own component (Section 8), the single biggest structural addition this spec proposes.
- **Row 4 — a two-column split**: secondary KPIs (Summary-family cards, denser) on the left at roughly 60% width, an Action-family "Attention" panel on the right at 40%.
- **Row 5 — a two-column split**: Recent Activity (Timeline-family, already exists as a component) and Top Failure Reasons (a new chart, needs a `failure_reason` field on Work Orders or Asset Workflow if one doesn't already exist — flagged, not assumed).

This is a direct extension of the bento grid already in `DashboardPage.tsx`, not a rebuild — the hero, StatCard, and Card-family primitives already support this; the net-new pieces are the Workflow Pipeline component and the KPI data behind it.

---

## 8. KPI Recommendations

Split honestly into what the current schema already supports and what would need a new field or aggregation endpoint first — this list should not silently promise numbers the backend can't produce yet.

**Computable today** (from `ASSET_STATUSES`, Work Order status/timestamps, Goods Receipt records, Purchase Order records — all real fields already in the schema):

| KPI | Source |
|---|---|
| Today's Inward | Goods Receipts created today |
| Assets in Diagnostics | Assets where status is `triaged` / `data_wipe_pending` / `data_wiped` |
| QC Passed (today) | Assets transitioned to `certified` today |
| QC Failed (today) | Assets transitioned to `qc_failed` today |
| Repair Queue | Work Orders with status `awaiting_parts` or open/in-progress |
| Ready to Dispatch | Assets in `packed` / `in_stock` |
| Pending Purchase Orders | Purchase Orders not yet fully received |
| Inventory Health | A rollup over Inventory Locations' current occupancy vs. capacity, if capacity is tracked — needs verifying the field exists |
| Average Turnaround Time | Work Order `created_at` → `completed_at` delta, averaged |

**Not computable without a schema or process decision** (named honestly rather than hand-waved):

- **Revenue Today** — there is no Sales/Invoice entity anywhere in the current canonical object list (Company, Employee, Customer, Supplier, Asset, Purchase Order, Goods Receipt, Work Order, Certificate, Inventory Location, Workflow Instance). Refurbishment revenue would come from a sale, and Sales isn't a module yet. This needs a real product decision (is Sales in scope for NEXUS One itself, or does revenue come from an external system NEXUS One would integrate with?) before it can be a dashboard tile, not just a query.
- **Engineer Productivity / Engineer Efficiency** — would need per-technician throughput tracked against time (Work Orders already have an assigned technician and timestamps, so this is close, but "productivity" implies a target/benchmark to compare against, which doesn't exist yet). Buildable, but define the benchmark first so the number means something rather than being a raw count dressed up as a KPI.
- **SLA Breaches** — there is no SLA/target-duration field on Work Orders or Asset Workflow today. This is a real, useful KPI, but it requires deciding what the SLA actually is (e.g., "repair must complete within 5 business days of intake") and storing that as data, not just displaying a red number with no defined threshold behind it.
- **Top Failure Reasons** — depends on whether QC failures or repair diagnoses currently capture a structured reason code anywhere, versus a free-text note. Worth checking the actual field before promising a ranked chart.

Recommendation: ship the "computable today" tiles first, and treat the four flagged KPIs as inputs to a short, separate data-model conversation — not blockers to shipping the rest of this dashboard.

---

## 9. Design System

Not proposed fresh — NEXUS One already has one (the Aurora Visual Identity Guide, delivered and partially implemented this project). Restated here in the request's own category order so this document is self-contained, with status against each:

- **Spacing** — 4px base unit via Tailwind's default scale, no changes needed.
- **Typography** — defined: Display (44px/700), Headline (24px/700), Title (15px/600), Body (14px), Eyebrow (11px, uppercase), and a dedicated monospace token for serial/lot/certificate/work-order numbers. Implemented in PageHeader and StatCard; not yet in the other fourteen screens.
- **Grid** — CSS Grid bento pattern established on Dashboard, reusable for any KPI-forward screen.
- **Card styles** — eleven families defined (Executive, Analytics, Workspace, Glass, Floating, Inspector, Timeline, Alert/Status, Action, AI, Summary), each with one job, implemented as CVA variants on the shared `Card` primitive.
- **Button styles** — exist as a ShadCN-pattern `Button` with variants; not part of the Aurora pass, lower priority than the sidebar/dashboard work above.
- **Tables** — `EnterpriseTable`: sticky header, skeleton loading states, column visibility toggle, sticky first column, row click → Inspector pattern (built on Assets, not yet everywhere).
- **Forms** — `FormField`/`FormSection`/`LabeledInput` primitives exist and are used platform-wide already.
- **Dialogs** — Dialog and Sheet primitives exist, deliberately kept opaque (not glass) per the elevation system below, for legibility on dense forms.
- **Icons** — Lucide, used consistently; no custom icon set built (would require actual asset production, flagged honestly rather than claimed).
- **Charts** — Recharts-based trend/category/donut components exist; a genuine pipeline/funnel visualization (Section 8's Workflow Pipeline) does not yet.
- **Badges** — exist, colored by the signal-color system below.
- **Status colors** — teal (active), emerald (healthy/complete), amber (attention), red (critical), violet (AI-generated) — one job each, not decorative.
- **Alert colors** — the Alert/Status card family, same signal-color mapping.
- **Dark mode / light mode** — both implemented app-wide via a `.dark` class toggle; every token above resolves correctly in both.

---

## 10. Color Palette

Deliberately not reinvented here — a second, competing palette introduced in this document would directly contradict the Aurora identity already approved and partially shipped. Restated for reference:

- **Meridian Navy** (`#2B2459` family) — structural identity, Casterly's own brand color.
- **Signal Lime** (`#C3D05B`) — brand energy accent, glow/highlight only, never a fill.
- **Five signal colors**, one job each: teal (active), emerald (healthy), amber (attention), red (critical), violet (AI-generated).
- **Graphite** — a brand-tinted neutral scale, not generic Tailwind slate.

If this palette feels insufficiently "premium enterprise" compared to Azure/Atlassian/Linear, that's worth naming directly rather than working around silently: those products all use a single blue-family accent precisely because they have no distinctive brand color of their own to protect. NEXUS One does (Casterly's navy and lime), and leaning into it is the more defensible long-term choice — a competitor can copy "clean SaaS blue," they can't copy Casterly's own mark.

---

## 11. Typography

Also already specified (Section 9) — Inter for interface text with a real tracking/weight scale (tight at large sizes, loose at small caps, the SF Pro convention), plus a system-monospace token reserved exclusively for machine identifiers (serial numbers, lot numbers, certificate numbers, work order numbers). This is a genuinely distinctive choice for this specific domain and is worth finishing the rollout of before introducing any different typographic idea.

---

## 12. UX Improvements

Assessed against what exists today, not assumed built:

- **Command Palette** — does not exist. `GlobalSearch` exists but is a single search input, not a `⌘K`-style command palette with actions (navigate, create, run a report). This is the highest-leverage addition in this entire list given the platform's own 100+-module growth plan (Section 5) — build it once, and it becomes the primary navigation mechanism at scale, not a nice-to-have.
- **Keyboard shortcuts** — none exist beyond browser defaults. Worth scoping to a small, real set (⌘K for command palette, `g` then a letter for go-to-screen, `n` for new-record on list screens) rather than a large shortcut surface nobody will memorize.
- **Global Search** — exists, but only as a text input; doesn't yet search across entity types (an asset by serial number, a work order by number, a company by name) in one box. Worth verifying/extending its actual query scope.
- **Pinned Favorites** — does not exist; proposed in Section 5.
- **Recently Used** — does not exist; proposed in Section 5.
- **Quick Actions** — partially exists (Dashboard has a "Quick Add" menu); worth extending into the command palette rather than keeping it as a separate, dashboard-only affordance.
- **Smart Notifications** — a `NotificationsMenu` component exists in the Topbar; whether it's wired to real backend events or still a static/demo list needs verifying before calling this "done."

---

## 13. Enterprise Features

Already real, worth stating so they don't get rebuilt by accident: RBAC (nine defined roles: admin, procurement, intake, technician, data_wipe, qc, inventory, dispatch, auditor), audit logging (a dedicated Audit Log screen, permission-gated to admin/auditor), full dark/light mode, accessible skip-links and keyboard-navigable nav (from an earlier accessibility pass), reversible-delete/undo on several CRUD screens, and column-visibility/export/bulk-actions on list screens. This is a genuinely more complete enterprise feature set than the "everything feels like CRUD" framing in the original request gives it credit for — the gap is workspace personality and navigation scale, not RBAC/audit/accessibility fundamentals.

---

## 14. AI Features

Already scoped in detail in a prior deliverable (`NexusOne_EOS_Roadmap_v2_v5.md`) rather than re-specified here: AI Quality Inspector, Pricing Advisor, Device Health/Failure Prediction, Inventory Recommendations, Purchase Suggestions, Technician Guidance, and Workflow Optimization, all designed around the platform's existing AI Standards (human approval before writing business data, prompt versioning, evaluation, feature flags, never fabricate) and surfaced via the "AI" card family's violet signal color so a user always knows what's AI-generated versus verified. That roadmap remains the source of truth for AI scope; this document doesn't duplicate it.

---

## 15. Future Scalability

The platform's own charter (One Platform, One Database, One Identity, One Workflow Engine) already commits to eventually carrying HR, CRM, Finance, Procurement, Inventory, Logistics, and more inside this same shell. The navigation model in Section 5 (collapsible groups + pinned + recently used + command palette) is specifically chosen because it's the one pattern in this document that doesn't degrade as module count grows — a flat list degrades immediately past ~20 items, a two-level collapsible tree degrades past ~50, but "search or use your five pinned items" doesn't degrade at all. Any navigation redesign that doesn't hold up at 100+ modules should be considered a false economy, even if it looks cleaner at 16.

---

## 16. Responsive Design Strategy

Largely already built and worth preserving rather than restarting: a collapsible desktop rail (256px ↔ 72px) plus a separate mobile drawer (`AppSidebarMobile`, shown via a Sheet under `md` breakpoint) sharing one `NavList` so the two can't drift out of sync. The changes in Section 5 (collapsible groups, pin/unpin, recently used) extend into both variants without needing separate mobile logic, since they operate on the same shared component. The one gap: the KPI bento grid and the proposed Workflow Pipeline both need an explicit narrow-viewport strategy (horizontal scroll for the KPI strip, a vertical stacked version of the pipeline under `sm`) rather than letting CSS Grid's auto-wrap decide for them, since a 7-stage pipeline wrapping unpredictably would undercut the "read left to right" point of building it at all.

---

## 17. Final Visual Direction

Two workstreams, not one, and they shouldn't be conflated: **(1) finish rolling out Aurora** — the visual identity already exists and is proven on the shell, Dashboard, and Work Orders; the work left is applying it to the other fourteen screens, not inventing a new look. **(2) Fix the structural gaps this audit actually found** — a scalable navigation model (Section 5), a real pipeline visualization and honest KPI set on the dashboard (Sections 6–8), and the command-palette/pinned/recently-used layer that makes both of those hold up as the platform grows (Sections 12, 15). The visual polish this request asks for (glassmorphism, soft shadows, premium typography) is mostly already specified and partially shipped; the navigation and dashboard-content work is genuinely new and is where the next implementation round should focus.

No code changes accompany this document. As with the Visual Identity Guide, implementation proceeds on your sign-off — tell me which of Sections 5–8 to start with and I'll build it the same way every prior round in this project has been built: verified against `tsc`/`eslint`/`vite build` at each step.
