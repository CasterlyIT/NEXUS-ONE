# Scope: Add Backend `q` Search Param to the Remaining List Endpoints

Status: **scoping only — not implemented.** Written in response to the ui-ux-pro-max search/filter rollout, which found 9 list screens whose backend endpoints accept only `skip`/`limit` and therefore couldn't honestly be given a search box without fabricating an unsupported query param.

## Why this is a backend change, not a UI change

Every other list screen's search box works because its backend endpoint already accepts a `q` param and filters with SQL `ILIKE` before paginating (see `assets.py` and `customers.py` — the two existing reference implementations). The 9 resources below have no such param on the backend today, so no amount of frontend work can add real search to them without first adding it server-side.

## Finding: no shared base CRUD router exists

The frontend has one generic `createResourceClient()` factory that several "simple" api clients reuse. There is **no backend equivalent** — each endpoint below is its own hand-written `list_x()` function, sharing only the generic `Pagination` dependency (`skip`/`limit`, capped at 200). That means adding `q` is a **per-endpoint change**, not a one-place fix — 8 backend functions across 6 files, not 1.

## Per-resource scope

| Resource | Backend endpoint | Model : search column(s) | Frontend client | Frontend work |
|---|---|---|---|---|
| Users | `endpoints/users.py :: list_users` | `User.email` | `usersApi` (`createResourceClient`) | Widen `list()` params to add `q` |
| Companies | `endpoints/companies.py :: list_companies` | `Company.name` | `companiesApi` (`createResourceClient`) | same |
| Employees | `endpoints/employees.py :: list_employees` | `Employee.full_name`, `Employee.email` | `employeesApi` (`createResourceClient`) | same |
| Suppliers | `endpoints/suppliers.py :: list_suppliers` | `Supplier.name` | `suppliersApi` (`createResourceClient`) | same |
| Manufacturers | `endpoints/manufacturers.py :: list_manufacturers` | `Manufacturer.name` | `manufacturersApi` (`createResourceClient`) | same |
| Device Models | `endpoints/device_models.py :: list_device_models` | `DeviceModel.name` | `deviceModelsApi` (`createResourceClient`) | same |
| Inventory Locations | `modules/refurbishment/router.py :: list_inventory_locations` | `InventoryLocation.name` (already has a `status` field too — could add `status_filter` alongside `q` the way Assets does) | `inventoryLocationsApi` | Widen `list()` params |
| Certificates | `modules/refurbishment/router.py :: list_certificates` | `Certificate.certificate_no`; certificates have no other own text field, so a join-search against `Asset.asset_tag`/`cly_number` would be more useful in practice than `certificate_no` alone | `certificatesApi` (bespoke inline type, not `createResourceClient`) | Add a bespoke `q` field to its own params type |
| Purchase Orders | `modules/procurement/router.py :: list_purchase_orders` | `PurchaseOrder.po_number`; a join-search against `Supplier.name` would likely matter more to users than the PO number itself | `purchaseOrdersApi` (`createResourceClient`, with extra approve/upload actions layered on) | Widen `list()` params |

No schema or migration work is needed anywhere in this list — every candidate search column already exists on its model.

## Proposed implementation pattern

Follow the existing `assets.py`/`customers.py` precedent exactly, rather than inventing a new one:

```python
q: str | None = Query(default=None, min_length=1, max_length=200)
...
if q:
    pattern = f"%{q}%"
    query = query.filter(or_(Model.col1.ilike(pattern), Model.col2.ilike(pattern)))
```

Both existing call sites inline this rather than sharing a helper. Given this change touches 8 endpoints, it's worth extracting a small `apply_text_search(query, q, *columns)` helper (a natural home would be alongside the existing `app/core/masters.py` / `app/core/validation.py` shared helpers) so the new call sites don't re-duplicate the `or_`/`ilike` boilerplate eight times. This is a judgment call, not a requirement — the codebase's own existing precedent didn't bother for 2 endpoints; it's more clearly worth it at 8.

## Work items, in sequence

1. **Backend**: add the `q` param + filter to each of the 8 `list_*` functions above (6 files + 2 module-router functions). Optionally extract the shared helper first if going that route.
2. **Frontend api clients**: widen each of the affected clients' `list()` signature to accept `q` (and, for Inventory Locations, optionally `status`) the same way `assetsApi`/`customersApi` already do locally — either a small params-type override on top of `createResourceClient`, or (for Certificates) an addition to its existing bespoke inline type.
3. **Frontend screens**: wire the new `q` (and any new filter dropdown) into each screen's already-built `SearchFilterBar` UI slot the same way Triage/QC/Grading/Data Wipe already do — this part is fast, since the UI-side search box, debounce, and state wiring were already added in the presentation-only pass and are just waiting on a live param to call.

## Out of scope / explicitly not proposed here

- No change to any existing API contract, response shape, or field — this only *adds* an optional query param.
- No RBAC/permission changes.
- No change to Purchase Orders' or Certificates' existing create/update/approve endpoints — list-only.
