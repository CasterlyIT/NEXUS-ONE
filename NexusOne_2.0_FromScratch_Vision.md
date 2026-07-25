# NexusOne 2.0 — A From-Scratch Vision Brief

*Prepared as if commissioned jointly by Apple (clarity of interaction), Microsoft (density and power for professionals who live in the tool all day), and McKinsey (process rigor and measurable ROI). No constraint from the existing UI. The only constants preserved are the ones the business itself requires: the data model, the APIs, the permissions, the audit trail.*

---

## 0. The mandate, restated honestly

Every prior round of this project asked "how do we make this screen better." That is the wrong question for this document. The right question is: **a person sits in front of NexusOne for 8–10 hours a day, five days a week. What does the software have to be for that person to get meaningfully more work done, with less fatigue, by Friday?**

That question has a different answer than "redesign the CRUD pages." A CRUD app optimizes for *correctness of data entry*. A power tool optimizes for *throughput of decisions*. NexusOne today is well-built CRUD. It is not yet a power tool. Everything below is about closing that gap.

---

## 1. The fundamental reframe: stop organizing around database tables

**The problem.** The current IA is a sidebar of nouns: Purchase Orders, Goods Receipts, Asset Workflow, Work Orders, Certificates, Inventory Locations, Companies, Employees, Suppliers, Manufacturers, Models. That list is a faithful map of the database schema. It is not a map of anyone's job. A technician does not wake up thinking "I should look at the Work Orders table." They think "what needs my hands today." An intake clerk does not think "let me open Goods Receipts." They think "what shipments arrived that I haven't processed."

Organizing navigation around tables forces every user, on every task, to mentally translate "what I need to do" into "which table has that." That translation tax is paid hundreds of times a day, forever, by every employee.

**The redesign.** Replace entity-based navigation with **job-based navigation**. The primary nav is not a list of tables; it's a list of queues, one per role, each answering "what does this person act on right now":

- **Intake**: shipments awaiting receipt, receipts awaiting inspection, assets awaiting registration.
- **Technician**: work orders open or awaiting parts, assigned to me first.
- **QC**: assets awaiting grading.
- **Dispatch**: assets ready to ship, certificates awaiting hologram application.
- **Procurement**: draft/submitted POs awaiting approval, suppliers with open orders.
- **Manager/Admin**: the cross-cutting views (all of the above, plus Master Data and Platform admin) — nothing is removed, it's promoted to its own persona rather than being the default for everyone.

The underlying tables (Assets, Work Orders, etc.) don't disappear — they become the *All Records* views, one level down, for when someone genuinely needs to browse or search everything. But the first thing every role sees on login is **their queue**, not a dashboard of charts and not a flat entity list.

**Why this is a productivity claim, not a taste claim.** Today, an 8-hour user's day is: open Dashboard → mentally note 2–3 numbers → navigate to Work Orders → apply a filter for "assigned to me" (if that filter even exists) → work the list → repeat for the next entity that might need attention. That's 3–5 navigations and filter-applications *before any actual work happens*, repeated every time the user needs to reorient (realistically 10–20 times/day for someone juggling multiple queues). If a job-based queue removes that reorientation to zero clicks — the queue *is* the login screen — a conservative 15 seconds saved per reorientation × 15 reorientations/day × 240 working days is roughly **15 hours per employee per year** given back, before touching a single form or table.

---

## 2. The command bar becomes the primary interface, not a hidden shortcut

**The problem.** ⌘K exists today as global search — a nice-to-have most users will never discover (confirmed in the last review: the hint itself is invisible below a certain screen width, and nothing in onboarding teaches it). Meanwhile every action in the app requires: find the right nav item → find the right button → possibly find the right row → click.

**The redesign.** Make the command bar the *primary* interaction model, the way it is in Linear, Superhuman, and increasingly the Microsoft 365 "Tell me" bar — because the target user is a daily power user, not an occasional visitor who needs visual hand-holding. Concretely:

- Every creation action is a command: "New Work Order," "Approve PO-1042," "Register asset," "Print certificate for CERT-0093" — typed and executed without ever touching the mouse.
- Commands accept partial, fuzzy, human phrasing ("approve 1042" resolves to the PO), not exact IDs.
- Recently/frequently used commands surface first, personalized per user — the software learns that a Technician runs "consume part" 40 times a day and a Procurement user runs "approve PO" 10 times a day, and ranks accordingly.
- The bar is always one keystroke away (not a click into a search field), and — critically — **it's advertised**, not hidden: first-run coach marks, a persistent low-contrast hint, not a `kbd` tag that vanishes on small screens.

**Measurable claim.** A single command-bar action ("approve 1042") replaces: locate Purchase Orders in nav (1 click) → wait for list load → scroll/search for PO-1042 (5–15 seconds) → click Approve → confirm (1 click). Call it 10–20 seconds and 3 clicks per action, versus roughly 3 seconds and 0 clicks via command bar. For a Procurement user approving 15 POs/day, that's **~4 minutes/day, ~16 hours/year**, for one action type, for one role. Multiply by every action type in the app and the aggregate is the single largest productivity lever available — bigger than any visual redesign could ever be, because it's attacking the *number of interactions*, not their appearance.

---

## 3. Kill the modal as the default editing surface; replace it with detail pages and a split view

**The problem.** Every record in NexusOne today is edited in a modal dialog layered on top of a list. This has three compounding costs for an 8-hour user: (1) a modal is inherently single-tasking — you cannot glance at the list, another record, or reference data while editing; (2) closing the modal drops you back at page 1 of the list, having lost your place (a real, observed cost — nothing in the current pagination preserves scroll/selection state across a dialog close); (3) there is *no detail page at all* for any entity — no permanent, linkable, bookmarkable URL for "Asset NX-04821" that shows its full history, related Work Orders, Certificates, and location moves in one place. Today that context is scattered: you'd have to separately open Assets, Work Orders (filtered manually, since there's no saved cross-link), Certificates, and Inventory History, in four different screens, to reconstruct one asset's story.

**The redesign.** Two changes, structurally:

1. **A real detail page per canonical entity** (Asset, Work Order, Purchase Order, Goods Receipt, Certificate), at its own URL (`/assets/NX-04821`), with tabs: Overview, Timeline (every status change / event, sourced straight from the existing audit log and the event-driven `AssetRegistered`/`AssetMoved`/etc. events the platform already emits), Related Records (its Work Orders, its Certificate, its current Location — pulled automatically because these are already foreign-keyed relationships in the data model, just never surfaced), Documents.
2. **A split-pane list+detail layout** for the day-to-day queues (à la Gmail, Linear, Superhuman): the queue list stays visible on the left, the selected record's detail renders in a docked pane on the right. Selecting the next row is `j`/`↓`; the detail pane updates in place. No modal, no navigation-away, no lost scroll position. Editing happens inline in that same pane.

**Why this is not just "nicer," it's faster.** Today, working through 40 Work Orders in a shift means: open modal (1), edit (n), save (1, closes modal), re-find your place in the list (visually rescan or re-paginate), repeat. In a split-pane model, the loop is: click/`j` to next row → detail already showing → edit → save-in-place → row auto-advances. Conservatively, that removes 2 discrete UI actions (open, refind-position) per record. At 40 records and a generous 8 seconds saved each, that's over **5 minutes per shift per technician**, compounding across every role that works a queue all day (Intake, QC, Dispatch, Procurement) — this is the single highest-frequency interaction in the entire product, so even a small per-record saving is large in aggregate.

---

## 4. Make the actual business process visible: a pipeline view, not six disconnected tables

**The problem.** The real unit of value in this business is a physical device moving through six stages (PO → Goods Receipt → Asset Workflow → Work Order → Certificate → Inventory/Dispatch), and NexusOne represents that as six *completely separate* flat tables with no visual connection between them — confirmed in the last review's cross-linking audit: a Goods Receipt didn't even show which PO it came from as a clickable reference, only as inert text (since fixed for individual links, but the *systemic* view is still missing). A manager cannot look at NexusOne today and answer "where is stage 3 backing up?" without opening five screens and doing the arithmetic by hand.

**The redesign.** A **pipeline board** (Kanban-style, one column per stage of the actual physical process, same visual language as a manufacturing execution system or a supply-chain control tower) as an alternate, first-class view of the exact same underlying records — no new data, purely a different lens on data that already exists: `Ordered → Received → Inspected → In Repair → In QC → Certified → In Stock → Shipped`. Cards carry the asset tag, age-in-stage, and a color signal when a card has sat in a stage past its SLA. Drilling into a card opens the same detail page from Section 3.

**Measurable claim.** This is a McKinsey-style "management by exception" argument: today, finding "which assets have been stuck in QC for more than 3 days" requires exporting or manually cross-referencing timestamps across screens — effectively not done in practice, meaning bottlenecks are invisible until someone complains. A pipeline view with visible SLA aging makes that bottleneck detection *free and continuous* instead of a manual investigation that currently probably doesn't happen at all. The productivity win here isn't measured in clicks saved on an existing task — it's a task that doesn't get done today, being made possible, which is a category of ROI process consultancies specifically look for (waste elimination and bottleneck surfacing, not just speed-up of existing steps).

---

## 5. The dashboard's job changes from "report" to "worklist"

**The problem.** The current Dashboard — even after several rounds of improvement — is fundamentally a reporting surface: KPIs, trend charts, a recent-activity feed. That's valuable for a weekly business review. It is close to useless for the daily 8-hour user, who doesn't need to be told "there are 42 open work orders" in a stat card; they need to be told **which ones are theirs and which one to do next.**

**The redesign.** Split what is today one "Dashboard" into two distinct surfaces:

- **"My Work"** (the new default landing screen, per Section 1's job-based nav): a single ranked worklist — not a grid of cards — combining everything actionable across every entity the user has permission to touch, ranked by urgency (SLA breach risk first, then age, then a manual priority flag). One list. One reading order. No hunting across six tables.
- **"Insights"** (opt-in, one click away): the charts, trends, and KPIs that exist today, preserved wholesale — this content wasn't wrong, it was just wrongly placed as the *first* thing every user sees regardless of role or need.

**Measurable claim.** Today's Dashboard requires a user to *notice* a stat card is elevated, then *navigate* to investigate, then *filter* to find their own items. A ranked worklist collapses noticing + navigating + filtering into zero steps — the highest-priority actionable item is the first thing on screen, every login. For a workforce logging in ~3 times/day (morning, post-lunch, end-of-day check), removing even one navigation+filter cycle each time is a small saving per instance but happens at the highest frequency of any interaction in the product (every login, every role, every day) — this is the compounding-interest argument: small, unglamorous savings at very high frequency beat large savings at low frequency.

---

## 6. Tables become editable surfaces, not read-only grids with an edit-icon escape hatch

**The problem.** Every table today follows the same pattern: render data, put a pencil icon in the last column, click it, a modal opens, edit one record, close, repeat. For a bulk-data-entry business like refurbishment intake (which already, tellingly, has an Excel-upload escape hatch for Register & Tag — a clear signal that the team *itself* knows spreadsheet-speed data entry matters), forcing single-record modal round-trips for routine field updates (a status, a note, a quantity) is friction the current design tacitly admits is a problem by having built a bulk-upload workaround for exactly one screen.

**The redesign.** Bring spreadsheet interaction patterns natively into every operational table: click a cell to edit in place (no modal), Tab/Enter to move to the next cell, arrow-key navigation, and — since the team already trusts Excel enough to build an upload flow — native copy/paste from Excel directly into a table's editable cells, not just as a separate "upload a file" ritual. Bulk selection (already partly built) becomes the default expectation for every list, not an add-on: select 50 rows, apply one status change, done — not 50 individual modal round-trips.

**Measurable claim.** The existing Excel-upload feature for Register & Tag already validates this: if pasting into a spreadsheet-like grid weren't dramatically faster than one-record-at-a-time, that feature wouldn't have been built in the first place. Extending the same principle to every table converts, for example, a 30-row inventory reconciliation from 30 modal-open/edit/save cycles (call it 20 seconds each = 10 minutes) into one paste-and-review pass (well under 2 minutes) — a **5x reduction** on that specific task, and reconciliation-style batch corrections are common in any operations team's day.

---

## 7. Forms become non-blocking panels with autosave, not blocking modals

**The problem.** The longest forms in the app (Purchase Orders, Register & Tag) are full, multi-section forms trapped inside a modal dialog. A modal is, by definition, blocking — a user 80% through a long Purchase Order who gets pulled away (a phone call, a shipment arriving that needs urgent registration) either loses their in-progress work or has to leave the dialog open and mentally "hold" it, unable to do anything else in the app in the meantime.

**The redesign.** Long forms move to a **side panel** that can be minimized, not closed — the same interaction model as Gmail's compose window or a Linear issue draft: the in-progress Purchase Order collapses to a small persistent tab at the bottom of the screen, the user goes and handles the urgent shipment in the main window, and returns to finish the PO exactly where they left off. Paired with autosave-as-draft (no data loss ever, no "are you sure you want to discard changes" dialogs — a McKinsey-grade elimination of anxiety-driven friction).

**Measurable claim.** This doesn't save clicks on the happy path — the win is eliminating *rework*. Every abandoned or accidentally-closed long form today means re-entering every field from scratch. If even 5% of long-form sessions are currently interrupted and lost (a conservative estimate for a busy floor operation), autosave-and-resume eliminates that entire category of wasted work — potentially minutes to tens of minutes recovered per incident, at zero cost to the sessions that would have completed normally anyway.

---

## 8. The system proposes the next action instead of waiting to be told

**The problem.** The platform already tracks a well-defined state machine (Goods Receipt → inspected → registered; Work Order → open → closed; PO → draft → submitted → approved), but the UI treats every transition as something the user must remember to go initiate themselves, in a different screen, from scratch. The system knows what almost always happens next; it just doesn't say so.

**The redesign.** After any state-changing action, surface the *likely next step* as a single one-click suggestion, inline, at the moment of completion — "Goods Receipt inspected. Register these 12 assets now?" — rather than requiring the user to navigate away and rediscover the next screen themselves. This is not new business logic and does not touch permissions or workflow rules (n8n/the business services still own every transition and validation, exactly as the platform principles require) — it's purely a UI-layer suggestion of a link the user was going to click anyway 90% of the time.

**Measurable claim.** This targets the same "reorientation tax" as Section 1, but at the micro level of a single workflow instead of the whole day: every time a suggested-next-action shortcut is taken instead of a manual navigate-search-click sequence, it saves the same 10–20 seconds estimated in Section 2's command-bar math. Given that Goods-Receipt-to-Register-and-Tag and Work-Order-Consume-Part-to-Close are two of the highest-frequency transitions in the whole system, this is a small change with an outsized frequency-weighted payoff.

---

## 9. What explicitly does *not* change

Consistent with every prior round of this project, and non-negotiable regardless of how aggressively the front end is rethought:

- **Every API, every database table, every permission check, every workflow validation rule stays exactly as it is.** This document is a UI/UX and information-architecture rebuild, not a backend rewrite. The pipeline board, the "My Work" queue, the command bar — all of them are new *views* over data and actions that already exist; none require a new endpoint, a new column, or a new role.
- **The event-driven backbone** (`AssetRegistered`, `WorkOrderClosed`, etc.) is not just preserved, it's leaned on harder — the Timeline tab on every detail page and the pipeline board's stage transitions are read directly from events and audit log entries that are already being written today, just never surfaced as a coherent story.
- **n8n keeps owning orchestration.** Suggested-next-action prompts (Section 8) are UI affordances pointing at flows that already exist; they do not move any approval or notification logic into the frontend.

---

## 10. Honest scope acknowledgment

This is a genuinely different product surface from what exists today — new navigation model, new default landing experience, a pane-based record view replacing modals as the default, a pipeline board that doesn't exist at all currently, and a command bar promoted from hidden feature to primary interface. That is by design, per the brief: "forget the current implementation."

It is also, in engineering terms, roughly an order of magnitude larger than any single round completed so far in this project (which have each been targeted, contained, verifiable-in-one-sitting changes). A McKinsey-style delivery plan would sequence this in phases, each independently shippable and independently valuable, rather than one big-bang rewrite:

1. **Phase 1 (highest ROI, lowest risk):** command bar promoted to primary + advertised; suggested-next-action prompts. Both are additive, don't touch layout, ship incrementally per-workflow.
2. **Phase 2:** detail pages + split-pane view for the two or three highest-traffic entities (Assets, Work Orders) as a proof of concept, list-view modals retained elsewhere until proven.
3. **Phase 3:** job-based "My Work" queue as an additional, opt-in home screen alongside the existing Dashboard, validated with real usage before making it the default.
4. **Phase 4:** the pipeline board, spreadsheet-style inline table editing, and non-blocking form panels — the largest structural changes, sequenced last precisely because they're the highest-value *and* highest-effort items, and should be built once the earlier phases have validated the new interaction patterns with real users.

---

### The one-sentence version

Stop building a database viewer with nice colors, and start building a queue-driven, keyboard-first, process-aware workspace — because the person who lives in this software for 8 hours a day doesn't need it to look like an enterprise app; they need it to get out of their way.
