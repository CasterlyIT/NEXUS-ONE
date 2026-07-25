# Warehouse Expansion — Design Doc (Stock Movement / Bin Management / Warehouse Transfers)

Per the earlier scoping discussion: this is the one Phase 2 item that needs new schema and real business decisions before any code gets written. No Warehouse code has been changed. This doc grounds the proposal in what already exists, flags what's genuinely new, and asks the specific questions I can't answer for you.

## What already exists (found during this review — better than expected)

`AssetLocationAssignment` (the table behind Storage Locations) already tracks one row per stay of an asset at a location, with `assigned_at`/`unassigned_at`, a free-text `location_bin`, and `available_from`/`listing_ref`. The Stock-In step already closes the asset's current assignment and opens a new one, and already publishes an `AssetMoved` event. A `GET .../assignments` endpoint already lists every assignment for a location — that's real movement history, already there.

The gap: today, closing one assignment and opening another only happens as part of the Packed → In Stock lifecycle transition (Guide step 11). There's no way to move an asset that's already `in_stock` from one location or bin to another — the existing endpoint hard-requires `status == "packed"`.

## Proposed: Stock Movement (low risk, ready to build once approved)

Add one new endpoint, `POST /refurbishment/inventory-locations/{location_id}/move`, requiring the asset to currently be `in_stock` (no status change — the asset stays `in_stock`, only its location assignment changes), reusing the exact same close-old/open-new `AssetLocationAssignment` pattern and the same `AssetMoved` event. Frontend: a "Move" action on the Storage Locations screen (or a small dedicated Stock Movement screen listing recent moves). This is genuinely low-effort — it's almost entirely wiring an existing pattern to a new trigger, not new architecture.

## Proposed: Bin Management — needs a decision

Today a "bin" is just a free-text string on an assignment, not a real entity. Two honest options:

**Option A — Keep it simple (recommended default).** Leave `location_bin` as free text. Just surface it better: show it as a column/filter on Storage Locations and in the new Stock Movement view. Zero schema change.

**Option B — Real Bin entity.** New `Bin` table (id, inventory_location_id, code, capacity, status), with assignments pointing at a `bin_id` instead of a free string. This lets you enforce bin capacity, list bins independently of assets, and report on utilization per bin — but it's a real migration, and needs you to define what a Bin actually needs to enforce (a hard capacity limit? reserved bins per category?) before I build it, since that's a business rule I can't invent.

## Proposed: Warehouse Transfers — a genuinely new capability

This isn't a schema tweak — it's a new document type, the same size as Purchase Order or Goods Receipt: something like a `WarehouseTransfer` header (transfer number, from-location, to-location, status, requested-by) plus line items (which assets). Before I can design this for real, I need decisions only you can make:

- Does a transfer require approval before it takes effect, or does it execute immediately (mirroring how Stock Movement above would work)?
- Single-asset moves only, or a batch of many assets moved together as one transfer document?
- Any role restriction beyond the existing `inventory`/`dispatch` roles already used for location actions?

## Recommendation

Build Stock Movement now (it's ready, low-risk, and closes the most obvious real gap). Decide Bin Management's scope (A or B) before touching schema. Treat Warehouse Transfers as its own follow-up scoping conversation — it's too large and too undefined today to design responsibly in this pass.
