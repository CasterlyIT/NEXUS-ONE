# NexusOne Navigation & IA Audit — Proposed Menu Hierarchy

Per your Step 10 process: this is the audit + proposed hierarchy only. **No code has been changed.** I'll wait for your approval (or edits) before touching anything.

## 1. What exists today (ground truth)

`nav-items.ts` — 15 real screens, 5 sections, all backed by real routes in `AppRoutes.tsx`:

- **Overview**: Dashboard
- **Operations**: Purchase Orders, Goods Receipts, Asset Workflow, Work Orders, Inventory Locations
- **Asset Lifecycle**: Assets, Certificates
- **Administration**: Companies, Employees, Suppliers, Manufacturers, Models (Device Models), Users (admin-only), Audit Log (admin/auditor)
- **Platform**: Copilot

Already built (some in this session, none of it needs rebuilding):

- Ctrl+K / Cmd+K global search (`GlobalSearch.tsx`) — searches nav items + Quick Actions.
- Breadcrumbs (`Breadcrumb.tsx`) — derived from URL path segments.
- Pinned pages and Quick Actions (Dashboard panel + command palette).
- Per-item role gating (`requiredRoles`) against the real 9-role backend model (`admin, procurement, intake, technician, data_wipe, qc, inventory, dispatch, auditor`).

## 2. Audit findings — problems with the current structure

- **Operations mixes two business domains**: buying (Purchase Orders) and refurbishment execution (Goods Receipts → Asset Workflow → Work Orders → Inventory Locations) sit in one bucket. Your requested split (Procurement vs. Refurbishment vs. Warehouse) genuinely fixes this.
- **Administration is overloaded**: 7 unrelated items (reference data, people, access, compliance) with no sub-grouping.
- **Asset Lifecycle is thin**: only 2 items, doesn't read as a real section.
- **"Asset Workflow" is a developer-sounding name.** It's actually one screen that does triage, data wipe, diagnostics, repair, QC, and grading actions all at once — there's no dedicated screen per stage. This is the biggest real gap behind your "Production Pipeline should feel real" complaint: the *dashboard* shows 8 stages, but the *navigation* only has one workspace behind all of them.
- **Several of your requested domains have zero matching screens today** — not a naming problem, a scope problem:
  - Warehouse: only Inventory Locations exists. No Stock Movement, Bin Management, Transfers, Shipping.
  - Reports & Analytics: no dedicated screens exist (Dashboard is the closest thing).
  - Atlas AI: only Copilot exists — no AI Search/Knowledge Base/Insights/Automation/Prompt Library.
  - System: nothing exists — no Notifications, Background Jobs, Integrations, or API Keys concept anywhere in the backend.
  - Customers: doesn't exist as an entity at all (only Companies, which are more like B2B accounts/suppliers-side).
  - Roles & Permissions as a standalone screen: doesn't exist — roles are a hardcoded 9-value enum, not admin-configurable. Users page is the closest analog.
- **Global search only indexes nav items, not records.** Searching an asset serial number, employee name, or PO number does nothing today — that needs a real backend `/search` endpoint, not a menu change.
- **Breadcrumbs can't go deeper than the current page** because there are no per-record routes — records open in a Dialog/Sheet over a list page, not their own URL. Real "GRN-1042" style crumbs would require adding detail routes.
- **Your brief asks for "Recently Visited" (Step 3).** You explicitly asked me to remove this exact feature earlier in this project ("remove Recently used section from the menu bar"). Flagging the contradiction rather than silently re-adding or silently dropping it — your call.
- **Contextual quick actions** like "Scan Barcode" / "Print Label" (Step 7) assume barcode scanning and label printing exist. Neither exists in the backend today.
- **A naming collision in your own brief**: "Receiving" (Operations) and "Goods Receipt" (Procurement) are the same real screen (Goods Receipts). It physically belongs to one domain, not two — see recommendation below.

## 3. Proposed hierarchy — Phase 1 (zero new screens, zero new routes, pure regroup)

This is what can be approved and shipped immediately as a nav-only change:

**Operations** (control tower)
- Dashboard

**Procurement**
- Purchase Orders
- Suppliers *(nav label only, could show as "Vendors" — same object, same API, cosmetic rename)*

**Refurbishment**
- Goods Receipts → renamed **"Receiving"**
- Asset Workflow → renamed **"Refurbishment Workflow"**
- Work Orders
- Certificates

**Warehouse**
- Inventory Locations → renamed **"Storage Locations"**

**Administration**
- Assets *(your own brief places Assets here too)*
- Companies
- Employees
- Manufacturers
- Models
- Users
- Audit Log

**Atlas AI**
- Copilot

Sections with **no real content yet** (Reports & Analytics, System) are left out of Phase 1 rather than added as empty shells — see Phase 2 below.

Two judgment calls I made and want your confirmation on:
1. Goods Receipts → Refurbishment (physical intake event), not Procurement (commercial paperwork) — avoids your brief's own Receiving/Goods-Receipt duplication.
2. No emoji in the actual sidebar labels (section text stays plain, matching the existing typography system and the enterprise tone of the reference products you cited — Fiori/Dynamics/ServiceNow don't use emoji in nav either). Emoji above are just my organizing labels for this document.

## 4. Phase 2 — requires new screens and/or backend work (not a nav change)

Flagging so you can decide scope, not proposing to build these now:

- Dedicated stage screens (Data Wipe, Diagnostics, QC, Grading, Packing, Dispatch) instead of one combined Asset Workflow screen — the single highest-value item, but real feature work, reusing existing lifecycle logic/components rather than new ones.
- Warehouse: Stock Movement, Bin Management, Transfers, Shipping — needs schema + endpoints.
- Reports & Analytics section — needs defined reports, not just a menu slot.
- Atlas AI expansion (AI Search, Insights, Automation, Prompt Library) — needs those features to exist first.
- System section (Notifications, Background Jobs, Integrations, API Keys) — none of these concepts exist in the backend today.
- Customers entity — doesn't exist.
- Roles & Permissions screen — roles are currently a fixed enum, not editable.
- Entity-level global search (assets/employees/work orders/POs by value) — needs a new `/search` backend endpoint.
- Deep breadcrumbs / per-record routes — architectural change (would introduce routed detail pages where today everything is Dialog/Sheet-based).
- Recent Searches — buildable with the same localStorage pattern as Pinned, but doesn't exist yet.
- Barcode/label contextual quick actions — needs those integrations first.

## 5. Affected routes / backward compatibility

**Zero routes change.** Every existing URL (`/assets`, `/refurbishment/work-orders`, etc.) stays exactly as-is. Only `nav-items.ts`'s `section` values and `NAV_SECTIONS` order change, plus four label renames (Goods Receipts→Receiving, Asset Workflow→Refurbishment Workflow, Inventory Locations→Storage Locations, optional Suppliers→Vendors). `ROUTE_TITLES` and `Breadcrumb.tsx` auto-update since they derive from the same source. No component is rebuilt — `AppSidebar.tsx`, `GlobalSearch.tsx`, `Breadcrumb.tsx` all keep consuming `nav-items.ts` as-is; only the data in that file changes.

---

**Open decisions before I write any code:**
1. Approve the Phase 1 grouping above (or tell me what to change)?
2. Re-add "Recently Visited" despite your earlier removal, or leave it out?
3. Rename Suppliers→Vendors, or keep Suppliers?
