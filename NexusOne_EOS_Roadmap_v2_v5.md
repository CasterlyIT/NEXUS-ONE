# NexusOne EOS — Product Roadmap v2.0 → v5.0

*From enterprise application to Enterprise Operating System (EOS) for the refurbishment industry.*

---

## 0. Framing: what "Operating System" means here, concretely

An application automates tasks a user already knows to perform. An operating system for an industry does three things an application doesn't: it holds the single source of truth every other tool and person in the business reads from and writes to (already true of NexusOne per its own "One Platform / One Database" principle); it runs processes on its own initiative rather than waiting to be clicked (the gap this roadmap closes, via the workflow engine and automation sections below); and it gets smarter about the business over time instead of staying static (the gap AI and analytics close). Nothing in this roadmap proposes replacing NEXUS One's existing architecture — Python/FastAPI, SQLAlchemy, PostgreSQL, pgvector/pgai, the Atlas Knowledge Graph, n8n, Docker Compose — every capability below is built as new modules and services *on* that foundation, consuming the event stream (`AssetRegistered`, `WorkOrderClosed`, etc.) the platform already emits, per the Blueprint's own Event-Driven Design and Platform Principles sections.

### 0.1 One architectural decision this roadmap cannot silently make

"The entire refurbishment industry" implies NexusOne eventually runs for companies other than Casterly. The current Blueprint's platform principles are explicitly **One Company** and **One Database** — written for a single-tenant deployment. Extending NexusOne to other refurbishment businesses can go two ways, and they are not the same decision:

**Path A — Licensed single-tenant deployments** (recommended default for this roadmap). Each customer runs their own instance: own database, own n8n, own AI Memory, deployed the same way Casterly's is today. NexusOne becomes an *industry platform* in the sense of "the operating system every refurbishment company runs," without touching the One Company/One Database principle at all — each deployment is still exactly one company, one database. This is the path every capability below assumes unless stated otherwise.

**Path B — True multi-tenant SaaS** (a v5.0+ candidate, not assumed). Shared infrastructure, `tenant_id`-partitioned tables, shared AI models fine-tuned across customers (with real data-isolation and competitive-sensitivity implications — two refurbishment companies sharing a pricing model trained partly on each other's transaction data is a business decision, not just an engineering one). This would require revisiting the One Company/One Database principle at the Blueprint level, needs explicit leadership sign-off, and is flagged here rather than assumed — this roadmap does not silently choose it.

### 0.2 Persona set used throughout this document

Grounded in the platform's own existing roles (`ALLOWED_ROLES`), not invented: **Admin**, **Procurement**, **Intake**, **Technician**, **Data Wipe**, **QC**, **Inventory**, **Dispatch**, **Auditor** — plus two personas the platform doesn't yet formally model but this roadmap's capabilities require: **Executive/Owner** (cross-role, analytics- and reporting-heavy, currently served ad hoc by `admin`) and **External Partner** (a supplier or logistics partner with a narrow, read/limited-write view — new in this roadmap, see Integrations).

---

## 1. Version themes at a glance

| Version | Theme | What becomes true that wasn't before |
|---|---|---|
| **2.0** | Contextual AI + Workflow Engine Foundation | Every workspace surfaces relevant AI insight inline, without opening Copilot. n8n moves from "notifications and approvals" to a first-class, admin-visible workflow definition layer. |
| **3.0** | Digital Twin + Predictive Intelligence | Every asset has a real Digital Twin (per the Blueprint's own model) with AI Memory. Device Health and Failure Prediction move from reactive (QC catches problems) to proactive (the system flags risk before QC). |
| **4.0** | Collaboration + Mobile + Integrations | Multiple people work the same record simultaneously with visible presence. Technicians, QC, and Dispatch get a real mobile app, not a shrunk browser tab. NexusOne talks to the outside world — suppliers, carriers, marketplaces, accounting — instead of being an island. |
| **5.0** | Extensibility + Platform Ecosystem | A public API and plugin architecture let a customer (or a partner) build on NexusOne without forking it. This is also the version where Path A vs Path B (0.1) has to be decided for real. |

Each theme is cumulative — v3.0 assumes everything in v2.0 shipped, and so on.

---

## 2. The Contextual AI Layer (cross-cutting — read this before the version-by-version detail)

### 2.1 Business value
Every one of the eight requested AI capabilities is either a decision-support tool or a pattern-recognition tool over data NexusOne already collects. The value isn't "the app has AI" — it's the same value McKinsey would size for any decision-support rollout: fewer bad calls (wrong price, wrong grade, missed failing device) and less time spent reasoning manually through data a model can pre-digest. Concretely: a Pricing Advisor that's right 80% of the time still saves a pricing analyst from starting every listing at zero; a Failure Predictor that flags 1 in 20 "good-looking" devices as high-risk, and is right half the time, still prevents real returns/warranty cost.

### 2.2 The eight capabilities, mapped to what data already exists to build them on

- **AI Quality Inspector** — assists QC by cross-referencing a device's Work Order/repair history, part consumption, and (once mobile ships, v4.0) photo capture against prior QC outcomes for similar devices, surfacing "devices with this repair history failed QC 30% more often" rather than a black-box pass/fail.
- **AI Pricing Advisor** — suggests a grade-and-condition-adjusted price band from the platform's own historical Certificate/grade/sale data (no external market-data dependency required for v1; a v3.0+ enhancement can blend in supplier cost and marketplace comps once Integrations, Section 8, ships).
- **AI Device Health Prediction** — a per-asset score derived from its Digital Twin's Timeline (repair frequency, parts consumed, time-in-stage) — "this device class has needed 2.3x the average parts spend."
- **AI Failure Prediction** — the QC-facing counterpart to Device Health: flags assets *before* QC that share failure-history patterns with previously QC-failed devices of the same manufacturer/model/lot.
- **AI Inventory Recommendations** — reorder-point and stocking suggestions per Inventory Location, from real stock-movement history already captured by `AssetMoved`/stock-in events.
- **AI Purchase Suggestions** — the Procurement-facing counterpart: which suppliers/models to prioritize on the next PO based on sell-through velocity and margin history.
- **AI Technician Guidance** — surfaces the most common successful repair path for a given fault pattern, from aggregated (anonymized within the deployment) Work Order labour notes and parts-consumption sequences.
- **AI Workflow Optimization** — analyzes the platform's own event timestamps (Section 5's workflow engine) to recommend where a manual approval step is a bottleneck versus where it's catching real errors — a meta-capability that gets better as more of the business runs through the formal workflow engine.

### 2.3 The one UX pattern that replaces "open Copilot"

Every screen redesigned so far in this project (the Executive Command Center, the Assets and Technician Workspaces) already has a Digital-Twin-facing surface: the **Inspector Panel**. This is deliberately the one place contextual AI insight lives, rather than a new floating widget competing for attention: the Inspector Panel gains a new, optional, dismissible **AI Insight** slot — a single card, never more than one at a time per panel, labeled by which of the eight capabilities produced it, with a confidence indicator and a one-click "Ask Copilot to explain" escape hatch into the full conversational tool for anyone who wants to dig deeper. This is additive to the `InspectorPanel` component built this project (a new optional `aiInsight` prop), not a redesign of it — every existing consumer (Assets, Work Orders) is unaffected until a workspace explicitly wires a model's output into that slot.

Critically, per the Blueprint's own AI Standards, every one of these eight capabilities is **advisory only**: no AI output ever writes to business data without an explicit human action (a Pricing Advisor suggestion requires a click to apply; an Inventory Recommendation requires a click to generate a PO). Every capability supports prompt versioning, an evaluation harness, and a feature flag, and every surfaced insight visibly states its confidence and data recency rather than presenting a number as fact.

### 2.4 Architecture impact
A new **AI Insight Service** (Python/FastAPI, alongside the existing modules, not replacing Copilot's existing Ollama-backed NL-query path) responsible for: (a) a **Prompt Registry** table (versioned prompts per capability, so an insight can be traced to exactly which prompt/model version produced it), (b) an **Insight Cache** (`ai_insights` table — see 2.5) so a workspace's Inspector Panel reads a pre-computed, timestamped insight rather than invoking a model on every page load, and (c) a scheduled/event-triggered **Insight Generation Worker** that reacts to the same event stream every other module already publishes to (e.g., `WorkOrderClosed` triggers a Device Health recompute for that asset). pgvector/pgai (already in the stack) backs the similarity-search components (failure-pattern matching, repair-path matching); the Atlas Knowledge Graph is the natural home for the cross-entity relationships (asset ↔ manufacturer ↔ common-fault ↔ successful-repair-path) several of these capabilities need to reason over.

### 2.5 Database changes (illustrative, Alembic-migrated, snake_case, singular names — per the Blueprint's own Database Standards)
`ai_insight` (id, capability, object_type, object_id, prompt_version, model_used, confidence, payload jsonb, generated_at, expires_at), `ai_prompt_version` (id, capability, version, template, is_active, created_at), `ai_feedback` (id, ai_insight_id, user_id, was_helpful, applied, created_at — the human-approval/feedback loop the AI Standards require). No existing table is altered; every insight references an existing object by `object_type`/`object_id`, the same pattern the audit log already uses.

### 2.6 Reusable components
`InspectorPanel`'s new `aiInsight` slot (extends the component built this project); a new `AIInsightCard` primitive (capability label, confidence badge, "why" expandable detail, feedback thumbs-up/down wired to `ai_feedback`); a new `ConfidenceBadge` atom shared across all eight capabilities so confidence is always presented the same way, everywhere.

### 2.7 APIs (REST, kebab-case, resource-oriented, per the Blueprint's API Standards)
`GET /ai/insights?object_type=work_order&object_id={id}`, `POST /ai/insights/{id}/feedback`, `GET /ai/prompt-versions` (admin-only, for the prompt-versioning/evaluation requirement), `POST /ai/pricing-suggestions`, `POST /ai/purchase-suggestions` — each capability gets its own resource-oriented endpoint rather than one generic "ask AI" catch-all, so each can carry its own request shape, versioning, and evaluation metrics independently.

### 2.8 UX principles
Never show a number without its confidence. Never auto-apply an AI suggestion to business data. Always offer the "why" (which data the insight is based on) in one click, not buried. Always offer "ask Copilot to go deeper" so the contextual insight and the conversational tool feel like one system, not two competing AI surfaces. Insights that would repeat information already visible elsewhere on the same screen (e.g., a status the user can already see) are suppressed — an insight earns its place by adding something the screen doesn't already show.

---

## 3. Automation

**Business value.** Every manual "and then someone has to remember to..." step is a place work silently stalls. Automation's value is measured in things that now happen without a person remembering to do them — the same argument already proven internally by this project's own Undo-toast and suggested-next-action patterns, generalized.

**Personas.** Every operational role benefits passively; **Admin** is who configures automations.

**Architecture impact.** n8n already owns notifications/approvals/task creation/automation/external integrations per the Blueprint's Workflow Rules — this is expansion of n8n usage, not a new engine. New: an **Automation Rule Registry** (versioned, auditable, so "why did this PO auto-approve" is always answerable) surfaced in-app rather than only configured inside n8n's own UI, closing the gap between "n8n can do this" and "a business user can see/adjust it without touching n8n directly."

**Reusable components.** A new `AutomationRuleList` + `AutomationRuleEditor` (condition/action builder, deliberately simple — if/then, not a general-purpose scripting surface) in the Administration Center (v2.0's renamed Settings, per the "every module is a workspace" mandate from the prior round).

**APIs.** `GET/POST /automation-rules`, `POST /automation-rules/{id}/toggle`, all backed by n8n webhooks under the hood.

**Database changes.** `automation_rule` (id, name, trigger_event, condition jsonb, action jsonb, is_enabled, created_by, created_at).

**Phases.** v2.0: automation rules for the highest-frequency suggested-next-actions already identified (Goods-Receipt-inspected → Register-and-Tag, Work-Order-parts-consumed → notify Procurement if stock low). v3.0: AI Workflow Optimization (Section 2.2) feeds rule *suggestions* rather than users hand-authoring every rule.

**UX principles.** Automations are always visible and toggleable by an Admin, never invisible magic; every automated action is logged to the audit trail exactly like a human-initiated one, per the Blueprint's Security standard.

---

## 4. Analytics

**Business value.** The gap between the Executive Command Center (today: KPIs, trends — see Part 9 of the transformation audit) and true analytics is depth and time range: an owner needs to ask "why did QC failure rate rise last quarter" not just "what is it right now."

**Personas.** **Executive/Owner** primarily; **Admin**/**Auditor** for compliance-flavored reporting.

**Architecture impact.** A dedicated **Reporting & Analytics Service** (already referenced as a future dependency in this project's own Dashboard code comments — this roadmap is where it actually gets built), likely a read-replica-backed or materialized-view-backed query layer so heavy analytical queries never compete with operational transaction load — a real architectural boundary, not just a new page.

**Reusable components.** New chart primitives beyond the existing Trend/Donut/Category charts: a comparative time-range picker, a drill-down breadcrumb-in-chart pattern (click a bar, see the underlying `EnterpriseTable` rows — reusing the existing table component, not inventing a new grid).

**APIs.** `GET /analytics/trends?metric=qc_failure_rate&range=...`, all read-only, all additive — no existing dashboard endpoint changes shape.

**Database changes.** Materialized views (`mv_qc_outcomes_weekly`, etc.), refreshed on a schedule — explicitly *not* new source-of-truth tables, per One Database.

**Phases.** v2.0: extend today's Dashboard trend charts to real date-range selection. v3.0: cross-entity analytics (margin by supplier, turnaround by technician) once the Digital Twin's Timeline data is rich enough to aggregate meaningfully. v4.0: exportable/schedulable reports (see Section 7).

**UX principles.** Every chart answers "compared to what" (a prior period, a target) — a number alone is not analytics. Every analytics view offers a path back to the operational record it's built from.

---

## 5. Workflow Engine

**Business value.** The Blueprint already mandates one workflow engine (n8n); the gap is *visibility*. Today a business user can't see the actual approval/notification graph without opening n8n directly. Making the real workflow graph visible in-app is what turns "we have a workflow engine" into "the business can reason about and improve its own workflow" — directly enabling the AI Workflow Optimization capability (2.2) and the Automation Rule Registry (Section 3).

**Personas.** **Admin** configures; every role is a participant.

**Architecture impact.** A read-only **Workflow Visualizer** reading n8n's own workflow definitions via its API — not a competing workflow engine, a window into the existing one, keeping "One Workflow Engine" intact.

**Reusable components.** A new `WorkflowGraph` view (nodes = steps, edges = transitions) — a genuinely new visual primitive (a mini flowchart), reused later for the Digital Twin's own state-machine views.

**APIs.** Proxied read endpoints against n8n's API (`GET /workflows`, `GET /workflows/{id}/runs`) — no new source of truth.

**Database changes.** None required for v2.0's read-only visualizer; a `workflow_run_annotation` table (v3.0) if business users need to attach notes to a specific run for audit purposes.

**Phases.** v2.0: read-only visualizer + run history. v3.0: AI-suggested optimizations (bottleneck detection, per 2.2) surfaced directly on the graph.

**UX principles.** The graph must never contradict what n8n itself would show — this is a mirror, not a second source of truth, so staleness or drift would be actively harmful; refresh-on-view rather than a cached snapshot.

---

## 6. Digital Twin

**Business value.** This is the highest-leverage single capability in the whole roadmap, because it's the substrate the AI layer, analytics, and mobile capture all read from. The Blueprint already specifies the model (Identity, State, Timeline, Relationships, Documents, Media, Financials, AI Memory, Audit, Search Metadata, Tags, Attachments) and one hard rule this roadmap fully honors: **AI Memory is always generated, never manually edited.**

**Personas.** Every role reads it; no role manually writes to AI Memory specifically (write access to the underlying business fields is unchanged — the Digital Twin is a *view* over existing Asset/Work Order/Certificate/Location data plus the new AI Memory layer, not a new place business data lives).

**Architecture impact.** The Assets Master-Detail workspace's Inspector Panel (built this project) is the literal seed of the Digital Twin UI — this roadmap formalizes it: the panel's existing read-only field rows become "Identity" and "State," Work Orders' new real Timeline (built this project, permission-honest, no audit-log dependency) becomes "Timeline," and "AI Memory" is a new, clearly-labeled, non-editable section populated by the Insight Service (Section 2).

**Reusable components.** `InspectorPanel` gains formal "sections" (Identity/State always shown; Timeline, Documents, Media, Financials, AI Memory as tabs or expandable regions) — an evolution of the exact component this project already shipped, not a replacement.

**APIs.** `GET /digital-twin/{object_type}/{object_id}` — a single aggregating endpoint the Inspector Panel calls instead of the current pattern of several parallel fetches (assets + work orders + certificates + location history), reducing the very "context switching" the earlier UX work in this project was already fighting.

**Database changes.** `digital_twin_media` (photos/documents attached to any object_type/object_id — the Media dimension), `digital_twin_ai_memory` (system-generated only, enforced at the API layer, never exposed through a write endpoint).

**Phases.** v3.0 flagship. v4.0 extends Media capture via the mobile app (Section 9) — a technician photographing a device *is* populating the Digital Twin's Media dimension in real time.

**UX principles.** AI Memory is always visually distinguished from human-entered data (so no one mistakes a generated summary for a fact someone typed in) and is always regenerable/refreshable but never hand-editable, per the Blueprint's explicit rule.

---

## 7. Collaboration

**Business value.** Refurbishment is physically collaborative already (intake hands off to technician hands off to QC); the software should reflect that multiple people are often reasoning about the same asset the same day, and today has no way to show that.

**Personas.** All operational roles; most valuable for **Technician**/**QC**/**Dispatch** handoffs.

**Architecture impact.** A lightweight **Presence Service** (WebSocket-backed, likely via the existing FastAPI stack + a pub/sub layer) — genuinely new infrastructure, scoped deliberately small (presence + comments, not full operational-transform co-editing, which is a much larger and lower-value investment for a mostly-sequential-not-simultaneous-editing workflow like this one).

**Reusable components.** A new `PresenceAvatars` strip (who else is viewing this record right now) surfaced in the Inspector Panel header; a `RecordComments` thread (per-object, reusing the `object_type`/`object_id` pattern already established by the audit log and AI insights).

**APIs.** WebSocket channel per `object_type`/`object_id`; `GET/POST /comments?object_type=...&object_id=...`.

**Database changes.** `record_comment` (id, object_type, object_id, author_id, body, created_at).

**Phases.** v4.0.

**UX principles.** Presence is informational, never blocking (no record locking — this is a business where sequential handoff is the norm, not simultaneous editing, so the UX should never prevent a second person from acting, only inform them someone else is also looking).

---

## 8. Integrations

**Business value.** NexusOne today is an island: suppliers, shipping carriers, marketplaces, and accounting systems are all manual re-entry. Every integration removes a re-typing step and a transcription-error risk.

**Personas.** **Procurement** (supplier integrations), **Dispatch** (carrier integrations), **Admin**/**Executive** (accounting).

**Architecture impact.** n8n already owns "external integrations" per the Blueprint's Workflow Rules — this section is largely about which integrations to build on that existing capability, not new infrastructure. A new **Integration Directory** (in-app, in the Administration Center) lists configured integrations and their health/last-sync status, so a broken carrier integration is visible in-app instead of silently failing inside n8n.

**Reusable components.** `IntegrationCard` (status, last sync, configure action) grid in the Administration Center.

**APIs.** Per-integration webhook endpoints (`POST /integrations/{provider}/webhook`), all n8n-fronted.

**Database changes.** `integration_config` (provider, credentials reference — never raw secrets in the DB, per the Blueprint's Security standards, only a reference to a secrets manager), `integration_sync_log`.

**Phases.** v4.0: shipping carriers (label generation, tracking) and one major marketplace (listing sync) as the two highest-value, most mechanical integrations. v5.0: accounting (QuickBooks/Xero-class) once the extensibility platform (Section 10) makes third-party integration development possible without every integration being hand-built by the core team.

**UX principles.** Every integration surfaces its own health status prominently — a silently-broken integration is worse than no integration, so "last successful sync: 3 days ago" must be impossible to miss.

---

## 9. Mobile

**Business value.** Technicians, QC, and Dispatch work on the shop floor, not at a desk. A real mobile app (not a shrunk browser tab) is the single biggest unlock for Digital Twin Media capture (photographing a device in the moment) and for the Technician Workspace's real-world usefulness.

**Personas.** **Technician**, **QC**, **Intake**, **Dispatch** — the four roles whose work is physically on the floor, not at a desk.

**Architecture impact.** A React Native (reusing the existing React component logic/patterns where feasible) or PWA-first approach — PWA is the lower-risk v4.0 starting point (installable, offline-capable for the core Kanban/Inspector flows already built, no app-store review cycle blocking iteration), with a native shell as a v5.0 option once usage patterns are proven.

**Reusable components.** The Kanban board and Inspector Panel (both already generic components in this project's design system) are the natural mobile-first views — a technician's mobile home screen *is* their Technician Workspace's Kanban board, touch-optimized.

**APIs.** No new APIs required — mobile consumes the same REST API every web workspace already does; the only new backend need is background-sync-friendly endpoints for offline photo capture (queue-and-retry upload).

**Database changes.** None beyond Digital Twin Media (Section 6), which mobile populates.

**Phases.** v4.0: PWA covering Technician/QC/Intake/Dispatch's core flows (status actions, photo capture, barcode/asset-tag scanning via device camera). v5.0: native shell if usage justifies it.

**UX principles.** Offline-first for the shop floor (spotty warehouse Wi-Fi is a real constraint) — every action queues and syncs rather than failing outright; large touch targets, camera-first data entry (photograph a serial number instead of typing it) wherever OCR/Pulse-style lookup can replace typing.

---

## 10. Extensibility

**Business value.** This is what makes v5.0 a platform rather than a very good application: a customer or partner can add a capability NexusOne's own team didn't build, without forking the codebase.

**Personas.** **Admin** (installs/configures extensions), external developers/partners (build them).

**Architecture impact.** A plugin architecture: versioned public API (Section 10.1) + a webhook/event subscription model (third parties subscribe to the same event stream — `AssetRegistered`, `WorkOrderClosed`, etc. — that internal automation already consumes) + a sandboxed UI-extension point (a defined slot in the Inspector Panel or workspace shell where a third-party widget can render, deliberately constrained rather than arbitrary code injection, for security).

**Reusable components.** An `ExtensionSlot` primitive (a controlled, sandboxed render target) — the natural generalization of the AI Insight slot (Section 2.3) once it's proven internally.

**APIs.** A versioned, documented public REST API (OpenAPI spec generated from the existing FastAPI app, already close to free given FastAPI's built-in OpenAPI support) plus a webhook subscription API (`POST /webhooks/subscriptions`).

**Database changes.** `api_key` (scoped, revocable, per-integration), `webhook_subscription`, `installed_extension`.

**Phases.** v5.0 in full; the public API's *foundation* (OpenAPI documentation, API key scoping) is worth starting as early as v3.0 since FastAPI produces most of it nearly for free and every later integration (Section 8) benefits from it existing early.

**UX principles.** Every extension is visibly labeled as third-party (never indistinguishable from core NexusOne functionality), sandboxed so a broken extension can't take down a core workspace, and revocable with one click from the Administration Center.

---

## 11. Cross-cutting reusable component ledger

A deliberately short list, because the whole point of this project's component-first strategy (proven across the Design System, EnterpriseTable, InspectorPanel, and KanbanBoard work already shipped) is that most new capability should extend existing primitives rather than invent new ones:

`InspectorPanel` (extended with AI Insight slot, Digital Twin sections, presence avatars, extension slot — one component, four roadmap items), `KanbanBoard` (reused for every future pipeline workspace and, potentially, the Workflow Visualizer), `EnterpriseTable` (analytics drill-down target), `PageHeader`/workspace hero pattern (every new workspace this roadmap implies — an Executive Analytics Center, an Administration Center — inherits the same purpose-built-workspace visual language already established), `ToastContext`/`useUndoableAction` (automation actions get the same reversible-by-default treatment destructive actions already have).

---

## 12. Flagged decisions this roadmap does not make unilaterally

1. **Multi-tenancy (0.1)** — Path A (licensed single-tenant) assumed throughout; Path B (shared multi-tenant SaaS) requires explicit leadership sign-off and a Blueprint amendment to "One Company/One Database," not something this document decides.
2. **Native vs. PWA mobile (Section 9)** — PWA recommended as the lower-risk v4.0 start; committing to native earlier is a real cost/timeline trade-off for whoever owns the roadmap budget.
3. **Shared vs. per-deployment AI model training (Section 2)** — under Path A, each deployment's AI Memory and pricing/failure models train only on that company's own data by default; blending data across deployments (even anonymized) for better model performance is a business/competitive decision, not an engineering default, and is explicitly out of scope unless separately approved.

---

## 13. Success metrics per version (illustrative, to be replaced with real targets once baseline data exists)

**v2.0** — % of workspace page-views where a surfaced AI insight is acted on (not ignored); reduction in manual "what do I do next" navigation (measurable the same way the from-scratch vision brief estimated command-bar savings). **v3.0** — Device Health/Failure Prediction precision against actual QC outcomes (the model must be measured against reality, not assumed useful). **v4.0** — % of technician actions performed on mobile vs. desktop; integration sync-failure rate. **v5.0** — number of active third-party extensions/API integrations as the actual platform-adoption signal.
