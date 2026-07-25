# NEXUS One — Nexus Core Foundation

Enterprise Laptop Refurbishment & Asset Lifecycle Management Platform.

This is the **Nexus Core Foundation**: the Foundation Platform and Identity
Service (Blueprint Section 4 / Section 27) that every future domain module
(Refurbishment, Inventory, QA, Shipping, Analytics, ...) builds on top of. It
intentionally contains no business-domain tables yet — only the canonical
Foundation objects every module depends on.

Built per the **Nexus One Engineering Blueprint v3.0** (see
`Nexus_One_Engineering_Blueprint_v3.0_final_bold.docx` in this folder — the
project's engineering constitution). Where this README and the Blueprint
disagree, the Blueprint governs.

> **Stack note:** an earlier pass at this Core Foundation was built in .NET
> 9 / ASP.NET Core. That has been replaced. Python (FastAPI) is now the
> committed backend stack, per Blueprint Section 13 and the reference
> implementation in Section 27.

## Overview

Purpose: stand up a production-quality, secure, modular Nexus Core so
subsequent modules — starting with Refurbishment — can be built against a
stable API instead of re-litigating identity, RBAC, or schema conventions.

What's included: a FastAPI backend with JWT authentication and role-based
authorization (RBAC), a PostgreSQL Foundation schema managed by Alembic
migrations, an automatic Audit Service, n8n Workflow Service wiring, an
Atlas knowledge graph + Copilot natural-language query surface backed by
a locally-hosted Ollama instance, a pytest suite (104/104 green), a React +
TypeScript + Vite + Tailwind frontend shell, and a Docker Compose stack
(Postgres + API + n8n + frontend).

Nexus Core Foundation itself deliberately contains no business-domain
tables — those belong to modules built against its API, never against a
private database of their own (Section 7). The Procurement stub and the
Refurbishment module — Goods Receipt, Data Wipe Certificate, Work Order
(Repair only), Clean & Restore, QC Record, Certificate, Grading Record,
Inventory Location, all driven off the Asset's own Guide-defined status
machine (decision `2026-07-16a`, Phase 1) — are the two modules built
against it so far; see `docs/modules/` for each module's PRD and
`docs/module-registry.md` for the full registry.

## Architecture

The backend follows the Blueprint's own reference implementation
(Section 27.1) exactly:

```
api/
├── Dockerfile
├── requirements.txt
├── alembic.ini
└── app/
    ├── main.py                # FastAPI entrypoint + IntegrityError -> 409 handler
    ├── core/
    │   ├── config.py          # env-driven settings (Section 14)
    │   ├── security.py        # Identity Service: hashing, JWT
    │   ├── audit.py           # automatic before_flush audit capture (Sprint 2)
    │   ├── workflows.py       # Workflow Service dispatch to n8n (Section 9, Sprint 3)
    │   ├── atlas.py           # Atlas knowledge graph write-back via Ollama (Sprint 4)
    │   └── copilot.py         # natural-language query surface over Assets (Sprint 4)
    ├── db/
    │   ├── base.py            # shared SQLAlchemy declarative base
    │   └── session.py         # engine + get_db dependency
    ├── models/models.py       # canonical domain model (Section 7) + AuditLog + AtlasEmbedding
    ├── schemas/schemas.py      # Pydantic request/response models + Page[T]
    └── api/
        ├── deps.py             # get_current_user, require_role, Pagination
        └── v1/
            ├── router.py
            └── endpoints/       # health, auth, users, companies, employees, suppliers, assets, audit_log, copilot
├── migrations/versions/0001_initial_foundation_schema.py
├── migrations/versions/0002_add_audit_log.py
├── migrations/versions/0003_add_atlas_embedding.py
├── scripts/seed.py            # creates Casterly + a default admin user
├── scripts/seed_atlas.py      # backfills Atlas embeddings for pre-existing assets
├── scripts/create_pulse_sync_service_user.py  # least-privilege 'intake' account for n8n's scheduled PULSE sync
└── tests/                     # pytest — login, RBAC, CRUD, audit trail, pagination, workflows, Atlas, Copilot — all green

n8n/workflows/employee-onboarding-notification.json   # importable n8n workflow (Sprint 3)
n8n/workflows/pulse-lot-grn-sync.json                  # importable n8n workflow (decision 2026-07-22b)
```

The frontend is a standalone Vite SPA (`AuthContext`, `ProtectedRoute`,
`DashboardLayout`), per the Blueprint's committed React frontend stack.
Its API client is re-pointed at the FastAPI base path (`/api/v1`) and its
token flow simplified to match Nexus Core's single, non-rotating access
token (there is no refresh-token rotation in this pass — see Future
Enhancements). Every canonical object shipped so far has a screen: Goods
Receipts, Work Orders (with the Data Wipe/Repair/Restore/Packing task
gate), Certificates, Inventory Locations, Companies, Employees, Suppliers,
Assets, Users, Audit Log, Copilot, Purchase Orders, and a live Executive
Dashboard — built with a shared resource-client/table/form toolkit
(`frontend/src/api/resourceClient.ts`, `frontend/src/components/ui/`) so
each screen is a thin layer over the same conventions. `npx tsc -b
--noEmit` is clean; `vite build` itself has not been run in this sandbox
(a Linux-vs-Windows native-binary gap in `node_modules/@rollup`, not a
code defect) and should be verified on a real machine before shipping.

## Database Changes

New tables (Blueprint Section 27.2 — the Quarter 1 Foundation schema,
applied via Alembic migration `0001_initial_foundation_schema`):

| Table | Purpose |
|---|---|
| `companies` | Casterly and any other company records (Section 2 "One Company") |
| `users` | Identity Service — one login for every module (Section 2 "One Identity") |
| `employees` | Company employees |
| `suppliers` | Refurbishment/procurement supplier records |
| `assets` | The spine object (Section 8 Digital Twin) — Identity + State facets only in this migration |
| `audit_log` | Immutable audit trail (Section 10 Audit Service), added in migration `0002_add_audit_log` |
| `atlas_embedding` | Atlas knowledge graph (Section 11 bar 3 / Section 12), added in migration `0003_add_atlas_embedding` |

Every table uses a `VARCHAR(36)` UUID primary key generated in application
code (`uuid.uuid4()`), per the Blueprint's own reference schema — not a
database-side default. This migration is intentionally narrow: Timeline,
Financials, Relationships, Documents, Media, Audit, Search Metadata, Tags,
Attachments, and the AI Memory Layer are added as their own versioned tables
when the Refurbishment module is built, so Foundation's schema stays a
stable dependency (Section 27.2).

`scripts/seed.py` creates **Casterly Private Limited** and a bootstrap
`admin@casterly.com` / `ChangeMe123!` user — **rotate this password before
any non-local use.**

## API Design

Base path: `/api/v1`.

| Method | Route | Auth | Description |
|---|---|---|---|
| POST | `/auth/login` | Anonymous | Authenticate, receive a JWT access token |
| POST / GET / GET `/{id}` / PUT `/{id}` / DELETE `/{id}` | `/users` | admin (mutation); admin only for read too | Full Identity Service CRUD — `DELETE` deactivates, never hard-deletes (see Business Rules) |
| POST / GET / GET `/{id}` / PUT `/{id}` / DELETE `/{id}` | `/companies` | admin (write); all roles (read) | Full CRUD |
| POST / GET / GET `/{id}` / PUT `/{id}` / DELETE `/{id}` | `/employees` | admin only (write); every role (read) | Full CRUD |
| POST / GET / GET `/{id}` / PUT `/{id}` / DELETE `/{id}` | `/suppliers` | admin, procurement (write); every role (read) | Full CRUD |
| POST / GET / GET `/{id}` / PUT `/{id}` / DELETE `/{id}` | `/assets` | admin, intake (create/update); admin only (delete); every role (read) | Full CRUD on the spine object |
| GET | `/audit-log` | admin, auditor | Paginated, filterable by `object_type`/`object_id` (Section 10 Audit Service) |
| POST | `/copilot/query` | every role | Natural-language query over Assets (Section 11 bar 1) |
| GET | `/dashboard/summary` | every role | Executive Dashboard KPIs — companies/employees/suppliers/assets totals, assets by status, users by role (Section 2, Sprint 5). Foundation-scoped only; no knowledge of any module built on top |
| POST / GET / GET `/{id}` / PUT `/{id}` / DELETE `/{id}` / POST `/{id}/approve` | `/procurement/purchase-orders` | admin, procurement (write/approve); every role (read) | **Procurement stub module** (`app/modules/procurement/`, Sprint 5) — proves Foundation pluggability. See `docs/modules/procurement-purchase-orders.md` for the full Section 16 module PRD |
| GET `/line-items-upload-template` / POST `/parse-line-items-upload` | `/procurement/purchase-orders` | admin, procurement | **Procurement module** — decision `2026-07-16d`: downloadable `.xlsx` template + bulk-upload parser for the line-items grid; parse-only, never creates/updates a Purchase Order itself — the caller submits the returned `line_items` through the create/update endpoints above |
| POST / GET / GET `/{id}` / POST `/{id}/inspect` / POST `/{id}/register` | `/refurbishment/goods-receipts` | admin, intake (write); every role (read) | **Refurbishment module** (`app/modules/refurbishment/`) — Received → Inspected → Registered, Guide Section 2.2 steps 3–4; `register` creates real Foundation Asset rows + Atlas write-back. See `docs/modules/refurbishment.md` |
| GET `/asset-upload-template` / POST `/parse-asset-upload` | `/refurbishment/goods-receipts` | admin, intake | **Refurbishment module** — decision `2026-07-16d`: downloadable `.xlsx` template + bulk-upload parser for Register & Tag; parse-only, never creates an Asset itself — the caller submits the returned `rows` through `.../register` above |
| POST `/{id}/triage` | `/refurbishment/assets` | admin, intake | **Refurbishment module** — Guide step 4's decision branch: `refurbish` → `triaged`; `harvest`/`scrap` → `scrapped` |
| GET `/{id}/status-history` | `/assets` | every role | Every Asset status transition, written automatically by `app/core/asset_lifecycle.py`'s `before_flush` listener |
| POST / GET | `/refurbishment/data-wipe-certificates` | admin, data_wipe (issue); every role (read) | **Refurbishment module** — Guide step 5; issued, immutable; advances the Asset to `data_wiped` |
| POST / GET / PUT `/{id}` | `/refurbishment/spare-parts` | admin, inventory (write); every role (read) | **Refurbishment module** — stock record consumed by Work Order Repair (Guide Section 4.2.4) |
| POST / GET / GET `/{id}` / PUT `/{id}` / POST `/{id}/mark-awaiting-parts` / POST `/{id}/resume` / POST `/{id}/complete` / POST `/{id}/cancel` + `/{id}/part-consumptions` | `/refurbishment/work-orders` | admin, technician (write); admin only (cancel); every role (read) | **Refurbishment module** — Guide step 6, Repair only (`open ⇄ awaiting_parts`, `open → completed/cancelled`); requires the Asset to already be `data_wiped`; `complete` advances the Asset to `in_refurbishment` |
| POST | `/refurbishment/assets/{id}/clean-and-restore` | admin, technician | **Refurbishment module** — Guide step 7; valid from `in_refurbishment` or `qc_failed` (the rework loop); advances the Asset to `qc_pending` |
| POST / GET | `/refurbishment/qc-records` | admin, qc (issue); every role (read) | **Refurbishment module** — Guide step 8; a fail routes the Asset back to `qc_failed` (Clean & Restore rework loop); a pass alone does not certify |
| POST | `/refurbishment/assets/{id}/certify` | admin, qc, inventory | **Refurbishment module** — Guide step 9; grades, prices, and issues a `Certificate` in one action; guarded — requires an existing passing `QCRecord` |
| GET / GET `/{id}` | `/refurbishment/certificates` | every role | **Refurbishment module** — Issued, immutable, tied to `asset_id` |
| GET | `/refurbishment/grading-records` | every role | **Refurbishment module** — immutable grading snapshot written by `certify` |
| POST | `/refurbishment/assets/{id}/pack` | admin, dispatch | **Refurbishment module** — Guide step 10; requires the Asset to be `certified`; advances it to `packed` |
| POST / GET / GET `/{id}` / PUT `/{id}` / POST `/{id}/reorganise` / POST `/{id}/retire` / POST `/{id}/stock-in` / GET `/{id}/assignments` | `/refurbishment/inventory-locations` | admin, inventory (write); + dispatch (stock-in); every role (read) | **Refurbishment module** — Active → Reorganised → Retired; `stock-in` (Guide step 11) requires the Asset to be `packed`, is guarded on an existing certificate + sale price, and advances the Asset to `in_stock` |
| GET | `/health` | Anonymous | Liveness/readiness incl. Postgres check |

Interactive docs at `/docs` (Swagger UI) when the API is running. RBAC is
enforced by one shared dependency, `require_role(*roles)` (Section 27.3) —
no endpoint hand-rolls its own permission check.

**Pagination (Section 12 — "one pagination convention ... inherited by
every module").** Every list endpoint accepts `?skip=&limit=` (default
`skip=0`, `limit=50`, capped at `200`) and returns the same envelope:
`{"items": [...], "total": N, "skip": ..., "limit": ...}`.

**Error format.** FastAPI's native `{"detail": ...}` shape is the one error
format across the API — `401`/`403` from RBAC, `404` from a missing
resource, `422` from Pydantic validation, and `409` from a database
constraint violation (companies.name, assets.asset_tag, etc. are unique —
see `app/main.py`'s `IntegrityError` handler).

## Validation Rules

Pydantic schemas validate every request body: email format (`EmailStr`),
required fields, string length bounds matching the database column sizes.
FastAPI returns `422` with a field-level error body on validation failure
automatically — no controller calls a validator manually.

## Business Rules

A user must be `is_active` to log in or to pass `get_current_user` on any
subsequent request — deactivating a user immediately invalidates any token
they present, since every request re-checks the database, not just the
token's signature. Company names and asset tags are unique; duplicate
inserts return `409 Conflict`.

`DELETE /users/{id}` deactivates (`is_active = false`) rather than deleting
the row — deliberately, and differently from every other Foundation
object's `DELETE`, which hard-deletes. Identity records are never hard-
deleted because a JWT already issued for that user must still resolve to
a (now-inactive, therefore rejected) row for `get_current_user` to work;
hard-deleting the row would turn "revoke access" into "every request 500s."

## Workflow Service (Section 9, Sprint 3)

n8n is the one Workflow Engine for Quarter 1. Nexus Core's side of the
contract is narrow and deliberate: an endpoint decides *that* a canonical
transition happened and calls `dispatch_event(event_name, payload)`
(`app/core/workflows.py`) — everything downstream (notifications, tasks,
logging) belongs to n8n, never to the Foundation API.

`POST /employees` is the first wire-up: creating an Employee fires an
`EmployeeCreated` event to n8n's `employee-created` webhook, via FastAPI's
`BackgroundTasks` so the dispatch happens *after* the response is already
sent — n8n being slow, misconfigured, or completely down can never turn a
successful employee creation into a failed request (verified by
`test_creating_employee_succeeds_even_if_n8n_is_unreachable`). Every
workflow is declared in `WORKFLOW_REGISTRY` with its own name, owner,
version, and independent enable flag (Section 9's rollback path — disable
one workflow without touching any other), plus a `WORKFLOWS_ENABLED`
global kill switch.

The importable workflow itself lives at
`n8n/workflows/employee-onboarding-notification.json`: a webhook trigger
→ a node that formats the onboarding message → a stub "send notification"
node with a comment marking where to wire in a real Slack/Email/Teams
node once a channel is chosen. **This has not been run end to end against
a live n8n instance** — Docker isn't available in the sandbox this was
built in (the same limitation the Blueprint's own Section 27.1 reference
implementation notes about its own environment). What *is* verified: the
FastAPI side correctly posts the right payload to the right webhook path
(`test_workflows.py`), and correctly degrades when n8n is unreachable.
Importing the workflow JSON into a running n8n and creating an Employee
through the API is the remaining step to see the full round trip.

**Scheduled automation (decision `2026-07-22b`):** n8n also owns *calling
into* Foundation on a timer, not just reacting to Foundation's own events.
`n8n/workflows/pulse-lot-grn-sync.json` is a Schedule Trigger (every 15
minutes by default) that logs in as a dedicated, least-privilege `intake`
service account and calls `POST .../goods-receipts/generate-from-pulse-lots`
with no `lot_number`, turning every new PULSE lot into a GRN automatically.
Create the service account once with `make create-pulse-sync-user`, paste
the printed `PULSE_SYNC_SERVICE_EMAIL`/`PULSE_SYNC_SERVICE_PASSWORD` into
`.env`, restart the `n8n` service, then import and activate the workflow —
it's imported inactive by default, same as the onboarding workflow above.
Safe to run as often as you like: `generate-from-pulse-lots` is idempotent
per lot, so a lot that already has a GRN is just returned as-is.

## AI & Knowledge Platform (Section 11, Sprint 4)

Backed by a **locally-hosted Ollama instance** — no external API key, no
per-query cost, per an explicit decision to use your own Ollama models
(GPT-OSS / MiniMax) rather than a paid LLM API or a bundled local
embedding model. Set `OLLAMA_BASE_URL`, `OLLAMA_CHAT_MODEL`, and
`OLLAMA_EMBEDDING_MODEL` in `.env` to your exact `ollama list` tags — the
defaults in `.env.example` are placeholders, not guaranteed to exist on
your install.

**Atlas write-back (bar 3 — "every create/update of a canonical object
writes into Atlas").** `POST`/`PUT /assets` push the asset into
`atlas_embedding` via a `BackgroundTasks` call to `upsert_object()`
(`app/core/atlas.py`) — same non-blocking, resilient pattern as the
Workflow Service. `embedding` is stored as JSON-encoded text, not a native
pgvector `vector` column: this keeps the schema portable across the
SQLite test suite and Postgres, with similarity search computed in
Python. Migrating to a native `vector` column with an ivfflat/hnsw index
is the documented follow-up once this runs against real Postgres with
pgvector/pgvectorscale installed (Section 13) — not done here because it
can't be exercised or verified against SQLite in this sandbox.
`scripts/seed_atlas.py` backfills embeddings for assets that existed
before this wiring went in.

**Copilot (bar 1 — natural-language query, no hand-built report).**
`POST /copilot/query` (`app/core/copilot.py`) answers questions like
*"Show assets with status registered"*. Retrieval is deterministic — a
regex extracts a `status` filter and runs it as a real SQL query — rather
than trusting an LLM's own recall of which rows exist; grounding *what
data exists* in SQL is the more important integrity property here
(Section 11's caution against unverifiable AI claims). The LLM is used
only to turn the matched rows into natural-language prose. If Ollama's
chat endpoint is unreachable, a deterministic, still-correct fallback
answer is returned instead of an error (e.g. *"Found 2 asset(s) matching
your query: NXO-0001, NXO-0002."*) — an AI dependency being unavailable
must never mean the platform simply fails.

Both `embed_text()` and `_call_ollama_chat()` catch a deliberately broad
`Exception`, not just `httpx.HTTPError` — this was a real bug caught
during verification: a SOCKS-proxy misconfiguration in the test sandbox
raised a plain `ImportError`, which an `httpx.HTTPError`-only `except`
clause let straight through a `BackgroundTask` and would have broken
asset creation in production under the same misconfiguration.

`ATLAS_ENABLED` and `COPILOT_ENABLED` are independent kill switches
(Section 11 AI change management: "a kill switch per feature," "from the
first AI feature, not just major ones").

**Not yet run against a live Ollama instance** — this sandbox has no
network path to the Ollama server on your machine, the same limitation
noted for n8n below. What's verified: `embed_text()`/`_call_ollama_chat()`
POST the correct payload to the correct Ollama endpoint
(`test_atlas.py`/`test_copilot.py`), the deterministic fallback answer is
correct when Ollama is unreachable, and Atlas upsert semantics (create
then update-in-place, not duplicate) are correct. Pointing `.env` at your
running Ollama instance and asking the Copilot a real question is the
remaining step to see the full round trip — same as the n8n workflow.

## Permissions

RBAC in this pass is a single `role` string column on `users` — nine
function-specific roles (`admin`, `procurement`, `intake`, `technician`,
`data_wipe`, `qc`, `inventory`, `dispatch`, `auditor`), matching the
Refurbishment Guide's `app_role` enum (decision `2026-07-16a`, superseding
the Blueprint's original four-role reference implementation of `admin`,
`module_owner`, `operator`, `read_only`), not the two-tiered
Role/Permission-table model from the earlier .NET pass. Each endpoint
declares its allowed roles inline via `require_role(...)`. A future module
needing finer-grained permissions than a single role string raises that as
a decision record (Section 23) rather than silently forking the Identity
Service.

## Audit Requirements

Implemented in **Sprint 2**. Every insert, update, and delete of a
canonical Foundation object (Company, User, Employee, Supplier, Asset)
writes an `audit_log` row automatically — actor, action
(`created`/`updated`/`deleted`), object type + id, timestamp, and
before/after state as JSON — via a SQLAlchemy `before_flush` event
listener (`app/core/audit.py`), not a call any endpoint has to remember to
make. The actor is attributed through a `contextvars.ContextVar` set once
in `get_current_user`; both that dependency and `require_role`'s checker
are `async def` specifically so the mutation is visible by the time the
(sync) endpoint runs — see the comment in `app/api/deps.py` for why this
matters (FastAPI runs sync dependencies in their own threadpool context
copies, which would otherwise silently drop the actor id). Query it via
`GET /audit-log` (admin-only).

## Security & RBAC Review (Section 14, Sprint 5)

A pass against Blueprint Section 14 (Security and Access Control), done
honestly rather than as a rubber stamp:

- [x] **Secrets are environment-based, never committed.** `.env` is
  gitignored (confirmed); `.env.example` documents every variable with no
  real values. `.gitignore` was missing Python-specific entries
  (`__pycache__/`, `*.pyc`, `.pytest_cache/`, `.venv/`, etc.) — fixed in
  this pass.
- [ ] **`SECRET_KEY` and `DATABASE_URL` ship with working-but-insecure
  defaults** (`"change-me-in-env"`, `nexus:nexus`) in `app/core/config.py`,
  so the app runs out of the box in dev. Nothing currently stops it from
  also *starting* in production with those defaults — there's no startup
  check that refuses to boot if `SECRET_KEY` is still the placeholder.
  Flagging as a real gap, not fixing silently: adding that check changes
  what counts as a valid deployment, which is a decision record, not a
  one-line patch.
- [x] **Passwords are never stored or logged in plaintext.** bcrypt via
  passlib (`app/core/security.py`); hashed_password is excluded from every
  response schema (`UserOut`).
- [x] **RBAC coverage is complete on every mutation.** Every `POST`/`PUT`/
  `DELETE` across every router (Foundation and the Procurement stub alike)
  declares an explicit `require_role(...)` — none fall through to an
  unauthenticated or unrestricted default. Read endpoints are open to all
  four roles except `/users` and `/audit-log` (admin-only, since both
  expose account/PII-adjacent data).
- [ ] **No rate limiting on `/auth/login`.** The Blueprint's own API
  Standards section calls for rate limiting platform-wide; this pass has
  none, so the login endpoint is unprotected against credential
  brute-forcing. Flagged as a Sprint 6+ item, not silently deferred.
- [ ] **Refresh tokens are not implemented.** Only a single, non-rotating
  access token is issued (`ACCESS_TOKEN_EXPIRE_MINUTES`, default 60). The
  Blueprint's Authentication section lists refresh tokens as part of the
  standard; this pass issues access tokens only. Noted in Future
  Enhancements below.
- [ ] **Reads of PII are not audited.** `app/core/audit.py` captures every
  create/update/delete, by design (Section 10) — but a `GET /users/{id}`
  or `GET /employees/{id}` that discloses an email address leaves no trail
  today. Whether read-access logging is required for PII fields is a
  genuine open question for Section 14/23 governance, not something to
  resolve by assumption here.
- [ ] **Backup/DR is committed at the Blueprint level but not implemented
  in this repo.** Section 14 states the Quarter 1 target plainly — RPO of
  24 hours, best-effort RTO, via daily backups plus continuous WAL
  archiving — but neither this repo's `docker-compose.yml` nor any script
  here actually configures backups or WAL archiving, and no restore
  procedure has been tested. The target is documented; the mechanism
  isn't built. That's a real gap for Sprint 6 (Quarter 1 close), not
  something to claim as done because the number exists on paper.
- [x] **AI Action Gate is not yet a live concern.** Both AI features built
  so far (Atlas write-back, Copilot query) are read/derive-only — Copilot
  never mutates a canonical object, it only answers questions about
  existing rows. A gate that requires human approval before an AI-driven
  *action* executes only becomes necessary once an AI feature can write —
  which hasn't happened yet in this Foundation.

## Testing Checklist

- [x] `test_auth.py` — login success/failure, unknown email, inactive user, missing-token 401
- [x] `test_rbac.py` — `auditor` denied `POST /companies` (403), `admin` allowed
- [x] `test_companies.py` — create/list/get/update/delete, duplicate name → 409, unknown id → 404
- [x] `test_assets.py` — create/list/get/update/delete, RBAC denial on update/delete
- [x] `test_users.py` — create/list, invalid role → 422, non-admin denied, deactivate blocks future login
- [x] `test_audit.py` — created/updated/deleted entries carry correct actor, before, and after state; `auditor` (decision `2026-07-16a`) can read, a non-admin/non-auditor role is denied
- [x] `test_pagination.py` — skip/limit paging returns disjoint pages; limit is capped at 200
- [x] `test_workflows.py` — dispatch posts to the correct webhook with the right payload; unknown/disabled events and a global kill switch are no-ops; employee creation triggers dispatch; n8n unreachable never fails the request
- [x] `test_atlas.py` — embeddings stored/updated in place (not duplicated); null embedding stored gracefully when Ollama is unreachable; asset creation triggers the Atlas upsert
- [x] `test_copilot.py` — deterministic status-filter answer is correct with or without a live LLM; LLM answer used when available; disabled flag returns a plain message; every role can query
- [x] `test_dashboard.py` — requires auth; correct counts and status/role breakdowns; accessible to every role; empty-database case returns zeroes, not an error
- [x] `test_procurement_module.py` — the Sprint 5 pluggability proof: create/list/get/update/delete, unknown-supplier rejection, RBAC denial + read access for `auditor`, approve dispatches `PurchaseOrderApproved`, double-approve → 409, and PurchaseOrder creation is captured by the audit trail with zero Procurement-specific code in `app/core/audit.py`
- [x] `test_refurbishment_module.py` — Goods Receipt (`received→inspected→registered`) full happy-path lifecycle, out-of-order transitions → 409, unknown supplier/asset/employee ids → 422, RBAC, and `register()`'s real Asset creation + Atlas write-back
- [x] `test_refurbishment_slice2.py` — Inventory Location `active→reorganised→retired` incl. stock-in/move history via `AssetLocationAssignment`, retained unchanged from Slice 2 since Phase 1 did not touch Inventory Location's own lifecycle
- [x] Phase 1 additions (decision `2026-07-16a`) covering the Guide's full Intake-to-Dispatch flow — Triage's `refurbish`/`harvest`/`scrap` branches, Data Wipe Certificate issuance, Work Order Repair-only lifecycle incl. `mark-awaiting-parts`/`resume`/`cancel` and part-consumption stock guards, Clean & Restore incl. the `qc_failed` rework-loop entry point, QC Record pass/fail incl. the rework loop back to Clean & Restore, Certify & Price's guarded `certified` transition (requires a passing QC record) and Grading Record, Packing, and Stock-in's guarded `in_stock` transition (requires a certificate + sale price) — plus full `AssetStatusHistory` coverage for every transition above
- [ ] End-to-end verification against a real, running n8n instance and a real, running Ollama instance (blocked on Docker/network access not being available in this sandbox — see Workflow Service and AI & Knowledge Platform sections above)
- [ ] Integration tests against a real Postgres instance (current suite runs against in-memory SQLite)
- [ ] Load/performance test on list endpoints with a large seeded dataset
- [ ] Security review: OWASP Top 10 pass, `pip-audit` / `npm audit`

104/104 tests passing. Run the suite: `cd api && pytest -q` (or `make test`
once the Docker stack is up).

## Known Documentation Conflict (flagged, not resolved)

Blueprint Section 21 states "camelCase for JSON API fields" as a fixed,
platform-wide convention. Section 27.3's own reference implementation —
the actual tested code this Foundation is built from — returns snake_case
JSON keys (`is_internal`, `created_at`, etc.), and this Foundation has
followed Section 27.3 literally throughout, for internal consistency. This
is a genuine conflict between two sections of the Blueprint itself, not a
gap in this implementation. Per Section 23 (Governance), this should be
raised as a decision record rather than resolved unilaterally — worth a
call with Ravikiran N. or whoever owns Blueprint revisions, since it
affects every future module's API shape, not just this one.

## Future Enhancements

Per Blueprint Section 27.4's sprint plan: **Sprint 0–6 are complete —
Quarter 1 is closed.** Sprints 0–4 built the Foundation schema/Identity,
full CRUD + Audit Service + shared pagination/error format, n8n Workflow
Service wiring for `EmployeeCreated`, and Atlas knowledge graph write-back
+ Copilot NL query over Assets. Sprint 5 added the Executive Dashboard KPI
endpoint, a Section 14 security/RBAC review, and a stub Procurement module
proving pluggability against the Module Blueprint Template (see
`docs/modules/procurement-purchase-orders.md`). **Sprint 6** walked
Section 19's platform-wide Definition of Done layer by layer against the
whole Foundation and the Procurement stub
(`docs/sprint6-definition-of-done-review.md`): 5 of 9 DoD items fully met,
2 partially met (Logged, AI Indexed), and 2 not met at all (Observable,
Searchable — both platform-wide shared-service gaps, not module-specific
misses). Four deviations were logged as decision records, proposed but not
yet ratified per Section 23's two-of-three approval bar
(`docs/decisions/DECISION_LOG.md`), a module registry was created
(`docs/module-registry.md`), and Q2 priorities were set
(`docs/sprint6-q2-priorities.md`), topped by building the Search Service
and resolving the Section 21/27.3 JSON-casing conflict.

**Refurbishment — Phase 1** (decision `2026-07-16a`) is complete and
tested — `docs/modules/refurbishment.md`. The module was restructured off
Slice 1/2's generic Work-Order-task-gate model onto the actual
Refurbishment Guide's (`Nexus-Refurbishment_Guide_v1.11.docx`) own
eleven-step Intake-to-Dispatch flow (Section 2.2), with the Asset's own
14-value status column (`received → registered → triaged →
data_wipe_pending → data_wiped → awaiting_parts → in_repair →
in_refurbishment → qc_pending → qc_failed → certified → packed →
in_stock`, or `scrapped` from Triage) as the backbone instead of a
generic Work Order lifecycle. Every transition is guarded and logged
automatically by `app/core/asset_lifecycle.py` (`AssetStatusHistory`,
mirroring `app/core/audit.py`'s own `before_flush` pattern), including the
two prerequisite checks the Guide's own database triggers describe:
`certified` requires an existing passing `QCRecord`; `in_stock` requires
a `Certificate` and a `sale_price`. `WorkOrder` is now scoped to Repair
only; `WorkOrderTask` no longer exists — Data Wipe, Clean & Restore, and
Packing are direct Asset-status actions. `Certificate` is now tied to
`asset_id` rather than `work_order_id`, and a `GradingRecord`,
`DataWipeCertificate`, `SparePart`/`PartConsumption`, and `QCRecord`
(with a real fail → rework-loop-back-to-Clean-&-Restore path) were added.
RBAC now mirrors the Guide's own nine-role process ownership (`intake`,
`data_wipe`, `technician`, `qc`, `inventory`, `dispatch`, plus `admin`)
rather than a generic admin/operator split. The full platform suite is
green at 104/104 with zero regressions, verified in an isolated
reconstruction split across multiple pytest invocations. The frontend was
updated to match — a new `AssetWorkflowPage` walks one Asset through
every step of the flow in a single console (Triage → Data Wipe →
Repair/Work Order → Clean & Restore → QC → Certify & Price → Pack →
Stock-in), and `npx tsc -b --noEmit --force` passes with zero errors.

Refurbishment's own module PRD picks up from here, written against the
API, RBAC roles, and Workflow Service wiring this Foundation delivers —
not restarting the work.

**Refurbishment — Phase 2** (decision `2026-07-16b`) closed the gap
between Phase 1's flow/status-machine restructuring and the Guide's own
Section 2.2 field list — every screen now captures/displays every field
the Guide's Step-by-Step table names, not just the ones needed to drive
the status machine (`cly_number`, `accessories_checklist`, `grn_number`,
`hologram_applied`, `location_bin`/`available_from`/`listing_ref`, and a
full `PurchaseOrder` expansion with a real line-items grid and computed
`grand_total`). Verified backend (92/92) and frontend (`tsc` clean) in
isolated reconstructions.

**Copilot's deterministic layer** (decision `2026-07-16c`) was expanded
from a single `"status is X"` regex into a small intent-recognition layer
covering status aliases, category, grade, triage, supplier, manufacturer,
exact asset-tag lookup, and "how many"-style count phrasing — so the
platform's natural-language query screen answers a wide range of
questions correctly with zero live Ollama connectivity required. Verified
12/12 Copilot-specific tests plus the full 92/92 suite.

**Bulk Excel upload** (decision `2026-07-16d`) added a downloadable
`.xlsx` template plus an upload-and-parse endpoint for the two highest
manual-entry-volume screens: Goods Receipts' Register & Tag step and
Purchase Orders' line-items grid. Both are parse-only — the caller
reviews the parsed rows in the UI, then submits them through the same
pre-existing create/register endpoints a hand-typed entry would use, so
there is no second validation/persistence path to keep in sync. Verified
via 14 new tests (`tests/test_bulk_upload.py`) plus the full 106/106
suite, zero regressions.

Also pending: running the n8n workflow and the Copilot end to end against
live instances (needs Docker/network access, unavailable in this
sandbox), migrating `atlas_embedding.embedding` to a native pgvector
`vector` column with an ivfflat/hnsw index once real Postgres +
pgvector/pgvectorscale is available, extending Atlas write-back to
Company/Employee/Supplier (Sprint 4 scoped it to Assets, matching the
Blueprint's own Sprint 4 description and DoD example), refresh-token
rotation (this pass issues a single non-rotating access token, unlike the
earlier .NET pass), moving secrets to a real secret manager before any
shared deployment, resolving the Section 21/27.3 JSON-casing
conflict above, rate limiting on `/auth/login`, authoring the n8n workflow
JSON for Refurbishment's (now ten events, Phase 1) and Procurement's
remaining canonical events (only `EmployeeCreated` has one today),
building the Search Service (no
implementation exists anywhere in the platform yet), and actually
implementing the backup/WAL-archiving mechanism Section 14 commits to on
paper (see Security & RBAC Review above). The Procurement stub itself has
its own documented gaps (AI-native bars, Section 7's five-state PO
lifecycle, Search Service wiring) — see its module PRD rather than duplicating the
list here.

## Getting Started

Prerequisites: Python 3.12, Node.js 20+, Docker (optional, for the full
stack including Postgres and n8n).

**Backend**

```bash
cd api
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
cp ../.env.example ../.env   # fill in SECRET_KEY, POSTGRES_PASSWORD, etc.
alembic upgrade head          # requires a reachable Postgres instance
python scripts/seed.py
uvicorn app.main:app --reload
```

**Frontend**

```bash
cd frontend
cp .env.example .env
npm install
npm run dev
```

**Full stack via Docker**

```bash
cp .env.example .env   # fill in POSTGRES_PASSWORD, SECRET_KEY, N8N_BASIC_AUTH_PASSWORD,
                        # and OLLAMA_CHAT_MODEL/OLLAMA_EMBEDDING_MODEL to match your
                        # locally-running `ollama list` tags
make up
make migrate
make seed
make seed-atlas   # optional — backfills Atlas embeddings for any pre-existing assets
```

API: `http://localhost:8000` (docs at `/docs`) · Frontend:
`http://localhost:5173` · n8n: `http://localhost:5678` · Health check:
`http://localhost:8000/api/v1/health`. Ollama itself is not part of this
Compose stack — run it on your host machine (`ollama serve`) and the API
container reaches it via `host.docker.internal` (see docker-compose.yml's
`extra_hosts`).

## Configuration

All secrets (`SECRET_KEY`, database password, n8n credentials) are
placeholders in `.env.example` and **must** be overridden via a real `.env`
file or a secret manager before any shared deployment — never commit real
secrets (Section 14).

## Deployment Notes

`api/Dockerfile` is a slim Python 3.12 image, runs as a non-root user, and
exposes a `HEALTHCHECK` against `/api/v1/health` via `curl` on
`127.0.0.1` (not `localhost`, to avoid the IPv6-resolution healthcheck bug
hit during the earlier .NET pass). `docker-compose.yml` wires Postgres, the
API, n8n, and the frontend together for local/staging use, per the
Blueprint's committed Quarter 1 hosting model — a single Ubuntu VPS,
containerised services (Section 13). A production deployment should still
move to managed Postgres backups/WAL archiving discipline (Section 14) and
a real reverse proxy/TLS termination in front of the frontend and API.

## UI Design

Unchanged from the earlier pass — see the Slate & Indigo theme convention,
semantic stat-icon colors, and other frontend conventions documented in the
frontend's own components. These are backend-stack-independent.
