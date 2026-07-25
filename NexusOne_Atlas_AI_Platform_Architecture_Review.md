# Atlas AI Platform — Architecture Review

**NexusOne Enterprise Refurbishment ERP + MES**
Prepared as Phase 1 (Audit) + Phase 2 (Design & Roadmap) of the Atlas AI enhancement initiative.
**Status: Awaiting approval. No code has been changed as part of this document.**

---

## 0. Executive Summary

Atlas AI exists today as a single working feature — a stateless, RBAC-open, keyword-driven Q&A endpoint over the Asset table, wrapped in a full-page chat screen — plus one unused piece of embedding infrastructure that was clearly built with a bigger future in mind but never wired up. There is no knowledge base, no prompt management, no automation framework, no agents, no document intelligence, no vision, no voice, and no AI-specific analytics or administration anywhere in the codebase. Nothing was found to be broken or actively harmful, with one exception worth fixing regardless of this roadmap: Copilot's answers are not scoped by role, so every one of the platform's nine roles — including the least-privileged — can ask Copilot for fields like `sale_price` that aren't otherwise surfaced to them.

The good news is that almost everything "Enterprise AI Platform" work needs is either already present in embryonic form or already has an established platform pattern to extend rather than invent: a real (if currently write-only) embedding table with a documented pgvector migration path, a deterministic retrieval engine that generalizes cleanly to more entities, an existing workflow/event system (`app/core/workflows.py`) that automation should ride on rather than duplicate, and a consistent RBAC/audit/state-machine convention used everywhere else in the app that AI features should simply plug into. This review treats all thirteen requested modules as points on a single continuum from "extend what's there" to "build net-new," and prioritizes accordingly.

Nothing below has been implemented. This document is the artifact for your review and approval gate before any implementation begins.

---

## 1. Phase 1 — Architecture Audit

### 1.1 What exists today, in one table

| Area | Status | Evidence |
|---|---|---|
| Conversational Q&A | **Exists**, Asset-only, stateless | `api/app/core/copilot.py`, `POST /api/v1/copilot/query` |
| Context awareness (auto page/record) | **Does not exist** — manual only | `?q=` prefill in `CopilotPage.tsx`, no structured context passed |
| Conversation history / persistence | **Does not exist** | No `Conversation`/`Message` model anywhere |
| Streaming responses | **Does not exist** | Single blocking `await` call, no SSE/websocket |
| Floating/dockable assistant | **Does not exist** | Full-page route only, no shell-level launcher |
| Citations / sources | **Partially exists** | Matched asset IDs shown as chips; not document-style citations |
| Feedback (thumbs up/down) | **Does not exist** | No UI, no backend field |
| Command execution / navigation | **Does not exist** | Copilot only answers; cannot act |
| Semantic / vector search | **Does not exist (infra present, unused)** | `atlas_embedding` table is write-only; no read path anywhere |
| Exact / entity search | **Exists** | `app/core/search.py`, `GET /search`, `GlobalSearch.tsx` (Ctrl+K) |
| Knowledge base | **Does not exist** | No model, no table, no endpoint |
| AI Insights / recommendations narrative | **Does not exist (data exists)** | `app/core/reports.py` computes real trends; no narrative/recommendation layer |
| Automation framework | **Does not exist** | No AI↔`workflows.py` intersection at all |
| Prompt library / versioning | **Does not exist** | One hardcoded Python string (`_SYSTEM_PROMPT`) |
| AI Agents (domain-scoped) | **Does not exist** | Single general-purpose Copilot only |
| Document intelligence / OCR | **Does not exist** | No file storage service exists at all (documented gap) |
| Vision AI | **Does not exist** | Zero image-analysis code anywhere |
| Voice assistant | **Does not exist** | Zero speech code anywhere |
| AI usage analytics | **Does not exist** | No logging of any Copilot call today |
| AI administration console | **Does not exist** | Model/provider choice is a `.env` var, no UI |
| Per-user AI settings | **Does not exist** | No user-preference persistence of any kind (even theme is client-only) |
| Pulse hardware lookup | **Exists, unrelated to AI** | `app/core/pulse.py` — third-party Supabase bridge, no LLM/embeddings involved |

### 1.2 How the pieces actually fit together today

Three systems currently share the "AI-ish" label in this codebase, and part of this audit's job is separating them clearly so the platform doesn't accidentally build overlapping capability under different names:

- **`app/core/atlas.py`** — a write-only knowledge graph. Every Asset create/update fires a background task that embeds the asset's text via Ollama and upserts a row into `atlas_embedding`. Nothing reads this table back. It was clearly designed with retrieval in mind (the table schema, the migration's own docstring, and the module's naming all anticipate it), but the read side was never built.
- **`app/core/copilot.py`** — the actual Q&A engine. It does **not** use `atlas_embedding` at all. It deterministically parses the question with regex/alias dictionaries into real SQL filters against the live `Asset` table (plus small joins), and only hands the LLM the matched rows to turn into prose. This is a deliberate, documented design choice ("retrieval is deterministic, not LLM-driven") and it's a reasonable one for correctness — but it means Copilot cannot answer anything outside Assets today, and it means the "Atlas" and "Copilot" names don't actually describe the same system, which will confuse anyone reading the code cold.
- **`app/core/pulse.py`** — not part of Atlas AI at all. It's a hardware-diagnostics data bridge to a separate desktop application's Supabase project, used purely to auto-fill spec fields during Register & Tag. It shares only a coding *convention* (best-effort, kill-switch-gated, never-throws) with Atlas/Copilot, not any actual code path.

**Recommendation folded into the design below**: keep "Atlas AI" as the platform brand (matches the nav section already named this), but be precise internally — Atlas Knowledge Graph (embeddings/retrieval), Atlas Copilot (conversational layer), and Pulse (hardware lookup, explicitly *not* part of Atlas) should be named and documented as three distinct things so this doesn't calcify into duplicate or confused functionality as the platform grows.

### 1.3 Security concern to flag independent of this roadmap

`POST /copilot/query` requires only `require_role(*ALL_ROLES)` — every one of the platform's nine roles can call it — and the query construction in `copilot.py` applies **no per-role data filtering at all**. Every field of every matched asset, including `sale_price`, `supplier_id`, and full QC/work-order/certificate history, is returned to whichever role asked. Assets aren't role-partitioned elsewhere in the platform either, so this may be consistent with existing behavior rather than a Copilot-specific regression — but as Atlas AI expands to more entities and more powerful capabilities (automation, agents, document access), an unscoped retrieval layer becomes a much bigger liability than it is today. This is called out again in Section 6 (Security) as a near-term fix, independent of whether any other part of this roadmap is approved.

### 1.4 Technical debt / gaps worth naming

- No conversation persistence means every Copilot interaction disappears on refresh — this blocks history, feedback, analytics, and multi-turn context all at once, so it's a natural first dependency for several later modules.
- No object/file storage service exists anywhere in the platform (already a known gap — `CleanAndRestoreRequest`'s before/after photo fields accept a URL rather than a native upload). Document Intelligence and Vision AI both depend on this being solved first; it is not an Atlas-specific problem, but Atlas is the first place it becomes a hard blocker rather than a nice-to-have.
- The one piece of vector infrastructure that exists (`atlas_embedding`) stores embeddings as JSON-encoded text, not a native vector type, and its own migration docstring already documents the intended path to pgvector. Building semantic search should follow that already-documented path rather than introduce a second embedding store.
- No rate limiting exists anywhere in the backend (not Atlas-specific, but relevant once agents/automation can take actions rather than just answer questions).

---

## 2. Phase 2 — Target Platform Architecture

### 2.1 Design principles applied throughout

- **One retrieval engine, many callers.** Copilot's deterministic keyword→SQL layer is sound; it should be generalized to more entities and reused by AI Search, AI Agents, and AI Insights rather than each module inventing its own retrieval.
- **One automation substrate.** Every "AI does something" capability (auto-assign, generate certificate, predict grade) executes through the existing `app/core/asset_lifecycle.py` guarded transitions and `app/core/workflows.py` event registry — never a parallel action path that bypasses the guards and audit trail the rest of the platform already relies on.
- **One conversation store, one context engine, many surfaces.** The floating widget, the full Copilot page, and future in-context "explain this screen" panels are all thin UI layers over the same backend conversation/context APIs — not three separate chat implementations.
- **Extend, don't replace.** `CopilotPage.tsx`, `copilotApi.ts`, `GlobalSearch.tsx`, `app/core/reports.py`, and the `atlas_embedding` table are all kept and built on top of, not rewritten.

### 2.2 Module-by-module design

#### 1. Atlas Copilot
**Reuse:** `POST /copilot/query`, `_SYSTEM_PROMPT`/Ollama chat integration, deterministic retrieval layer, `CopilotPage.tsx`, `?q=` prefill convention.
**Extend:**
- Generalize retrieval beyond Assets to WorkOrders, Certificates, Purchase Orders, Inventory (same pattern as the recent entity-search work, applied inside `copilot.py`'s retrieval layer instead of a second implementation).
- Add `Conversation`/`Message` tables so history persists, and expose it as a left rail in the Copilot experience (both full-page and floating).
- Replace the plain-text `?q=` convention with a structured context object (current route, module, record type/id, selected filters) passed alongside the question — additive, so existing `?q=` links keep working.
- Add streaming (SSE) so answers appear token-by-token instead of after a full round trip.
- Add a lightweight feedback affordance (thumbs up/down) writing to the new usage-analytics table (Module 11).
- Fix the RBAC data-scoping gap (Section 1.3) as part of this work, not deferred.

#### 2. AI Search
**Reuse:** `GET /search`, `search.py`'s ILIKE layer as the always-available fallback, `GlobalSearch.tsx` as the UI shell.
**Extend:** Add a semantic layer that reads `atlas_embedding` back out (the missing read path) for natural-language, non-exact queries, following the pgvector migration path the table's own migration docstring already lays out. Keep exact/ILIKE as the fast path for tag/serial/number lookups — semantic search augments rather than replaces it. Saved searches and filters build on the existing `SearchFilterBar` pattern already used across list screens.

#### 3. Knowledge Base
**Net new.** No existing capability to build on. Design: `KnowledgeArticle` model/table (categories, tags, version history, status field reusing the platform's existing state-machine convention — draft → in review → approved → published — the same shape as GoodsReceipt/InventoryLocation transitions), file attachments deferred until the object-storage gap (Section 1.4) is resolved, and an "Ask Atlas about this article" affordance that reuses Copilot's LLM-narration call rather than a separate integration.

#### 4. AI Insights
**Reuse:** `app/core/reports.py`'s four existing trend computations (turnaround, SLA breach, technician throughput, yield/scrap) and the Dashboard's existing SLA metrics endpoint.
**Extend:** A narrative/recommendation layer that takes the already-correct computed numbers and asks the LLM to describe what's notable and suggest an action — the same "compute deterministically, narrate with the LLM" pattern Copilot already uses, applied to metrics instead of asset rows. This is one of the cheapest modules to build because the hard part (correct numbers) already exists.

#### 5. AI Automation
**Net new orchestration, zero net-new execution paths.** Every automation (auto-assign work order, predict grade, generate certificate draft, generate customer email) must call the same guarded functions the UI already calls (`transition_asset_status`, the certify/QC/pack endpoints) and publish through `WORKFLOW_REGISTRY`/`dispatch_event` exactly like every other business event in the platform. Every automation requires an approval step before it writes anything (configurable per automation), and every execution is a normal audited write, so `app/core/audit.py`'s existing `before_flush` listener captures it for free — no new audit mechanism needed.

#### 6. Prompt Library
**Net new.** `Prompt` model with name/description/category/variables/version/status/author/tags/owner/usage-count, following the same admin-managed-reference-data pattern as SpareParts or DeviceModels. Existing hardcoded prompts (Copilot's system prompt, the future Insights narrator prompt) migrate into this table as the first two library entries rather than staying as string literals.

#### 7. AI Agents
**Reuse:** the same deterministic-retrieval + LLM-narration engine Copilot already runs, scoped per domain.
**Extend:** each agent (Diagnostics, Repair, QC, Inventory, Procurement, Warehouse, Reporting, Customer Support) is a thin configuration — which entities it can retrieve, which prompt from the library it uses, which role(s) can invoke it — not a separate engine per agent. This keeps eight agents from becoming eight codebases.

#### 8. Document Intelligence
**Blocked on the object-storage gap.** Design proceeds in two steps: first, add a real file-storage service (the platform doesn't have one at all today, needed independent of AI); second, layer OCR/extraction on top for invoices, diagnostic reports, and warranty documents. Sequenced into the Long-term column below because of this dependency, not because the AI part itself is especially hard.

#### 9. Vision AI
**Net new, and the least precedented module in this platform.** Depends on the same storage gap as Document Intelligence, plus a real image-model integration (damage detection, cosmetic grading, sticker/barcode/QR reading) that has no existing analog anywhere in the codebase to extend. Treated as Long-term/exploratory rather than committed scope.

#### 10. Voice Assistant
**Net new**, layered on top of Atlas Copilot's existing question-answering pipeline once it exists as a proper API rather than a one-shot form post — voice is a front-end input/output mode on the same backend, not a separate assistant.

#### 11. AI Analytics
**Net new**, but modeled directly on the existing `AuditLog` pattern already used platform-wide, tracking prompt usage, latency, model, token counts, and feedback per call. This becomes possible once Module 1's conversation persistence lands, since there's currently nothing to measure.

#### 12. AI Administration
**Net new console**, reusing the existing Admin-only, RBAC-gated CRUD screen pattern (Users page) for managing providers/models/rate limits/prompt approval, rather than a bespoke settings UI.

#### 13. AI Settings
**Net new**, small per-user preference table (language, preferred model, response length, creativity) — also the first real precedent for *any* persisted user preference in this platform (today even light/dark mode is client-only), so this module quietly fixes a small gap in the user-settings story too.

---

## 3. Phase 3 — Context Engine

Today, "context" is a single plain-text string a caller screen can inject into Copilot's textbox via `?q=`. The target design replaces this with a structured `AtlasContext` object, built once at the app-shell level and made available to every AI surface (floating widget, full page, future inline panels) without each screen needing its own plumbing:

- Current route/module (derived from the router, already centrally known)
- Current record type + id (asset, work order, etc. — populated by screens that already load a single record, e.g. the Asset Master-Detail view)
- Current user, role, and permissions (already available via `AuthContext`)
- Selected filters (already held in each list screen's own state — exposed, not duplicated)
- Recent activity (derived from `AuditLog`, already captures this — read, not re-invented)
- Conversation history (new, per Module 1)

The `?q=` convention is kept as a valid, simpler fallback for ad hoc deep links — this is additive, not a breaking change.

---

## 4. Phase 4 — Global AI Experience

Reused: `CopilotPage.tsx` as the "full" experience, `GlobalSearch.tsx`'s Ctrl+K shell as a model for keyboard-driven access, the existing `ToastContext` for feedback confirmations, the existing `SimpleDialog`/`Card` primitives for any new surfaces.

Net new, additive to the shell:
- A floating launcher (bottom-right, matching the existing toast-anchor corner convention already used by `ToastProvider`) that opens a dockable panel — same backend, same conversation, whether opened from the launcher or the full `/copilot` page.
- Command palette gains an "Ask Atlas: <your typed text>" entry so search and conversation share one entry point.
- Suggested prompts become context-aware (today's three hardcoded samples become dynamic based on current module/role).

See wireframe concepts below (Section 5) for the floating experience specifically — it's the highest-leverage, lowest-risk visual change in this entire roadmap.

---

## 5. Wireframe Concepts

Two of the highest-priority surfaces are mocked up as interactive concepts alongside this document (shown in the conversation, not embedded in this file): the **Global AI floating assistant** (collapsed launcher → expanded panel, with context chip, streaming answer, citations, and feedback) and an **AI Insights recommendation card** for the Dashboard (existing metric + new narrative/recommendation layer). The remaining modules are sketched below as structural concepts rather than pixel mockups, since they depend on approval of the underlying data model first:

- **AI Search**: existing Ctrl+K palette, unchanged shell, with a new "Suggested" section above exact matches when the query looks like natural language rather than a tag/serial number.
- **Knowledge Base**: a new list screen following the exact same shape as every other module list screen in this app (`PageHeader` + `EnterpriseTable` + `Pagination`), with a status badge (draft/in review/approved/published) and a detail view reusing `InspectorPanel`.
- **Prompt Library / AI Administration**: Users-page-style CRUD tables, RBAC-gated to admin.
- **AI Agents**: a picker (which agent) feeding into the same chat panel as Atlas Copilot, just scoped.

---

## 6. Phase 5 — Security

- **RBAC**: every new AI endpoint follows the existing `require_role(...)` convention; Copilot's data-scoping gap (Section 1.3) is fixed as part of Module 1, not deferred.
- **Audit**: every AI-driven write goes through existing guarded transition functions, so `app/core/audit.py`'s existing listener captures it automatically — no new audit mechanism.
- **Prompt/response logging**: new, additive (Module 11), off by default per-conversation retention settings to be confirmed with you before implementation.
- **PII masking**: none exists today anywhere in the platform; if required, this is a cross-cutting platform decision, not an Atlas-only one, and should be scoped explicitly rather than assumed.
- **Tenant isolation**: not applicable — this platform is single-tenant per deployment today; flagging only so it isn't silently assumed multi-tenant by any future automation/agent design.

---

## 7. Roadmap & Prioritization

### Quick Wins (small, low-risk, reuse-heavy)
1. Fix Copilot's RBAC data-scoping gap (security fix, independent of everything else).
2. Floating/dockable Atlas launcher available platform-wide (pure frontend, reuses the existing Copilot backend as-is).
3. Structured context passing to replace manual `?q=` (keeps `?q=` working, adds automatic context).
4. Conversation persistence + history rail (unlocks feedback, analytics, and multi-turn later).
5. AI Insights narrative layer over the already-correct `reports.py` data.
6. Generalize Copilot's retrieval beyond Assets to WorkOrders/Certificates/Purchase Orders/Inventory.

### Medium-term Enhancements
7. Semantic search read-path over `atlas_embedding` (following its own documented pgvector migration path).
8. Prompt Library (migrate the one existing hardcoded prompt in as its first entry).
9. AI Automation framework riding on existing `workflows.py`/lifecycle guards.
10. AI Agents as scoped configurations over the existing engine.
11. AI Analytics + AI Administration consoles.
12. Knowledge Base (schema + CRUD + approval workflow; file attachments once storage exists).
13. AI Settings (also closes the platform's existing "no persisted user preferences" gap).

### Long-term Vision
14. Object/file storage service (platform-wide dependency, not Atlas-specific, but blocking).
15. Document Intelligence (OCR/extraction), once storage exists.
16. Vision AI (damage/cosmetic-grade detection, sticker/barcode/QR reading) — exploratory, no existing precedent in this codebase.
17. Voice Assistant, once Copilot exists as a proper streaming API rather than a one-shot form.

---

## 8. Approval Checkpoint

This document is Phase 1 (Audit) and Phase 2 (Design + Roadmap) only. No code has been written or changed. Before any implementation begins, please confirm:

1. Do you agree with the Quick Wins list and its order, or would you like the RBAC fix (Item 1) treated as an out-of-band hotfix regardless of the rest of the roadmap?
2. Should Knowledge Base and Document Intelligence wait on a proper file-storage service being built first, or would you like a scoped, storage-light version of Knowledge Base (text-only articles, no attachments) pulled forward into Medium-term?
3. Any of the thirteen modules you'd like removed from scope entirely, or reprioritized ahead of what's proposed here?

Once you confirm, implementation proceeds incrementally, one Quick Win at a time, with the same verification discipline (tests, tsc, eslint, build) used throughout this project.
