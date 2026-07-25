# NexusOne Visual Identity Guide

### Codename: Aurora

No code changes accompany this document. It is a creative-direction spec, submitted for approval before any implementation resumes.

---

## 0. The Problem, Stated Precisely

NexusOne currently looks like a very well-executed instance of the most common enterprise dashboard template in the industry: a slate-50 canvas, white cards with one soft shadow, teal as the primary accent, Inter at default tracking. That combination — teal on slate, one shadow, one card shape — is not a coincidence. It is the default palette nearly every shadcn/Tailwind admin dashboard reaches for, because it is safe and it works. It is also, for exactly that reason, the least distinctive palette available. A screenshot of NexusOne today is a screenshot of a good version of a template thousands of other products also use.

The fix is not more polish on the current direction. It's a different direction — one built from what is actually unique to NexusOne: a real brand mark (Casterly's navy-and-lime logo, currently reduced to a 99×110px icon in a sidebar corner) and a real, specific domain (physical laptops, serial numbers, diagnostic states, warehouse racks, repair benches) that no generic dashboard template is built around. Everything below is built from those two things.

---

## 1. Design Principles

These are the rules everything else in this document answers to.

**Color is earned, not decorative.** Every color in the palette has a job. If a color doesn't communicate brand identity or system state, it doesn't appear. This is the opposite of the current approach, where teal was chosen because it's a pleasant default, not because it means anything.

**Depth has meaning.** Every elevation level corresponds to a real interface role — canvas, shell, surface, floating tile, overlay, dialog, inspector, command palette — never depth for decoration's own sake. If two things are at the same visual elevation, they should be the same kind of thing.

**Motion explains state, it doesn't perform.** An animation exists because something happened: a page arrived, a panel was summoned, a value updated. Nothing moves just to look alive.

**Identifiers are monospace, everywhere, without exception.** Anything that is literally a machine-readable identifier in this domain — an asset serial number, a lot number, a certificate ID, a work order number — renders in a monospace face. This is a single, cheap, consistent rule that makes the product feel like it was built by people who understand physical inventory, not just people who understand CRUD forms.

**Every workspace shares a system but not a mood.** The Dashboard, the Technician Workspace, a future QC workspace, and a future Warehouse workspace all use the same tokens (the same shadow scale, the same motion curve, the same type scale) but each has its own atmosphere — the way a hospital and a photography studio can use the same architect's structural language and still feel completely different when you're standing in each one.

**The Blueprint is untouched.** This is a skin over an unchanged skeleton. No API, no database operation, no permission, no business rule changes as a result of anything in this document.

---

## 2. Color System

### 2.1 Why navy and lime, not teal

Casterly's actual brand mark is a deep navy chevron with a lime-green accent. NexusOne's current interior uses neither as its primary color — it uses teal, introduced during the design-system build as a "safe SaaS blue-family" choice, with navy demoted to sidebar-only and lime demoted to a rarely-used tertiary. That's backwards. The one palette no competitor can legally or credibly use is Casterly's own; the one palette every competitor already uses is teal-on-slate. Aurora reclaims navy and lime as the dominant identity story, with a small, meaningful set of semantic colors doing the state-communication work teal used to do alone.

### 2.2 Graphite — the neutral scale

Not Tailwind slate. A neutral scale with the brand navy's hue baked in at very low saturation, so "neutral" still reads as *NexusOne's* neutral rather than a generic gray borrowed from any other product.

| Token | Hex | Role |
|---|---|---|
| graphite-25 | `#f9fafb` | Lightest surface (rarely used — see Sec. 5) |
| graphite-50 | `#f4f5f8` | Canvas base, light mode |
| graphite-100 | `#e8e9f0` | Hairline borders, light mode |
| graphite-400 | `#8b8da3` | Secondary text |
| graphite-600 | `#5a5c72` | Primary body text, light mode |
| graphite-800 | `#26273a` | Primary Surface, dark mode |
| graphite-900 | `#181926` | Workspace Shell, dark mode |
| graphite-950 | `#0d0e17` | Canvas base, dark mode |

### 2.3 Meridian Navy — structural identity

Unchanged from the existing brand scale (`--color-brand-*`, sampled from the logo, anchored at `#2B2459`). Its role expands: it becomes the default color of Executive-family cards, primary buttons in dark contexts, the Workspace Shell, and the dominant hue of the Aurora hero atmosphere — not just the sidebar fill it is today.

### 2.4 Signal Lime — energy accent

Unchanged from the existing accent scale (`#C3D05B`). Its role is disciplined, not expanded: in the brand mark itself, lime is a small bracket accent against a navy field, never a fill. Aurora keeps that discipline — lime appears as glow, as a single highlight stroke, as the "most important number on the screen" accent — never as a background or a large fill. This restraint is what keeps it feeling premium instead of loud.

### 2.5 Signal colors — the control-room layer

Five colors, each with exactly one meaning, styled after instrument-panel indicator lights rather than decorative UI color:

| Signal | Color | Means |
|---|---|---|
| Teal | `#14b8a6` | Active / in progress |
| Emerald | `#10b981` | Healthy / complete / passed |
| Amber | `#f59e0b` | Awaiting / attention needed |
| Red | `#ef4444` | Blocked / critical / failed |
| Violet | `#8b5cf6` | AI-generated content |

Violet is new and deliberate. Lime is "this is NexusOne, this is brand energy." Violet is "this specific thing was surfaced by AI, not verified by a human" — a direct, honest visual answer to the platform's own AI Standard ("clearly identify uncertainty," "never fabricate"). A user should be able to tell *what generated this content* from its color before reading a disclaimer.

---

## 3. Background & Atmosphere System

### 3.1 The Aurora metaphor

The canvas is not a flat fill. It's read as a night sky — deep graphite-navy — with faint aurora ribbons of lime, teal, and violet drifting at the extreme edges. The metaphor is chosen deliberately, not decoratively: aurora light is atmospheric without being a light source anyone stares at directly, it's naturally colored in exactly this app's palette (green/blue/violet bands), and "data lives in the dark, illuminated by activity" is an honest metaphor for an operations platform that runs 24/7 in the background of a business.

### 3.2 Two intensities

**Ambient** — the whole-app canvas treatment. Three large, soft radial gradients (2–5% opacity) anchored at the canvas corners, plus a whisper of grain, exactly as thin as something you'd stop noticing after five seconds. This layer must never compete with content and must stay quiet under dense tables — no ribbon crosses a data-heavy zone at meaningful opacity.

**Aurora Hero** — reserved for the top band of flagship workspace screens only (Dashboard, Technician Workspace, and future workspace heroes). A stronger, single gradient band — still soft, but confidently visible — that fades into the quiet Ambient layer within the first 200–300px of scroll. This is the "you've arrived somewhere" signal at the top of a workspace, distinct from the "you're always inside NexusOne" signal of the Ambient layer everywhere else.

### 3.3 Rule: atmosphere never touches data

No gradient, glow, or texture ever sits behind a table row, a form field, or body text at an opacity that affects contrast or legibility. Atmosphere is a canvas-and-hero-band treatment exclusively.

---

## 4. Typography System

### 4.1 Two voices, not one

**Inter** (variable weight) remains the interface and prose voice — it's a strong, quiet, highly legible face and changing it would be change for its own sake. What changes is discipline: a real tracking scale (tight at display sizes, loose at small caps/eyebrow sizes — the SF Pro convention NexusOne currently ignores, using one flat `tracking-tight` everywhere or nothing at all) and a real weight hierarchy (700 for display/headline, 600 for titles, 500 for emphasis, 400 for body — not 600/700 used interchangeably by whichever screen was built that week).

**A monospace face** (IBM Plex Mono or JetBrains Mono — both open, both pair cleanly with Inter) is introduced for exactly one purpose: rendering machine identifiers. Asset serial numbers, lot numbers, certificate numbers, work order numbers, SKUs. This is the single most ownable typographic decision available, because it's not decoration — it's true to the domain. No refurbishment or ITAD competitor does this deliberately; it will read, correctly, as "built by people who understand physical inventory."

### 4.2 Scale

| Token | Size | Weight | Tracking | Use |
|---|---|---|---|---|
| Display | 44px | 700 | −2.5% | Hero KPI numbers |
| Headline | 24px | 700 | −2% | Page titles |
| Title | 15px | 600 | −0.6% | Card/section titles |
| Body | 14px | 400–500 | 0 | Everything else |
| Eyebrow | 11px | 600 | +9%, uppercase | Section labels, kickers |
| Mono | 13px | 500 | 0, tabular | Identifiers only |

---

## 5. Surface & Elevation System

Eight levels. Each has a name because each has a distinct job — this is the "depth should have meaning" principle made concrete.

| Level | Name | Treatment | Today |
|---|---|---|---|
| 0 | Canvas | Aurora atmosphere, whole-app | Built |
| 1 | Workspace Shell | Sidebar + Topbar, near-opaque graphite-900 | Built (sidebar); Topbar needs the glass treatment below |
| 2 | Primary Surface | Executive / Workspace / Analytics card families | Built as token, not yet applied per-workspace |
| 3 | Secondary Surface | Nested panel inside a Primary Surface (e.g. a sub-section within a card) | Not yet named or coded — currently just a border/divider |
| 4 | Floating Surface | Kanban cards, hover-lift tiles — visually detached, real drop shadow | Built |
| 5 | Overlay | Translucent scrim behind a Sheet/Dialog | Exists via Radix defaults, not yet styled to this language |
| 6 | Dialog | Modal surface, strongest opaque shadow | Exists, not yet restyled |
| 7 | Inspector | Docked glass panel — permanent, not modal | Built |
| 8 | Command Palette | Topmost, heaviest blur — reserved for global search/command bar | Not yet built as a real command palette (GlobalSearch exists as a simpler input today) |

Being honest about the "Today" column matters: roughly half this ladder is real, the other half is spec waiting on implementation sign-off.

---

## 6. Lighting System

Three light sources, used consistently instead of ad hoc shadows per component:

**Ambient light** — the Aurora atmosphere itself (Sec. 3), a soft, directionless glow that establishes the whole canvas is lit from within rather than flat-filled.

**Key light** — a single implied light source from the upper-left, expressed as every shadow token leaning slightly down-and-right (already true of `--shadow-soft`/`--shadow-float`) and as a soft top-edge highlight on Executive-family cards (a 1px near-white line at 8% opacity along the top border) — the "light catching the top edge of an anodized panel" cue, applied consistently rather than per-component invention.

**Accent glow** — colored light (`--shadow-glow-teal`, `--shadow-glow-lime`, `--shadow-glow-amber`, `--shadow-glow-red`, and a new `--shadow-glow-violet` for AI surfaces) used exclusively as a halo around a surface that is actively signaling state, never as generic decoration on a surface with nothing to say.

---

## 7. Motion System

**Principle: physical weight.** Deeper, heavier layers move slower and with more resistance; shallow, light elements move quickly and snap into place. A Floating card lifting 2px on hover should feel instant; an Inspector panel sliding into its dock should feel like it has real mass.

| Interaction | Duration | Character |
|---|---|---|
| Hover-lift (Floating surfaces) | 150–200ms | Quick, minimal travel — already built |
| Page entrance (route change) | 400–450ms | Fade + 8px rise — already built |
| Panel slide (Inspector, Sheet) | 350ms | Larger travel, 0.98→1 scale — a "settling into place" feel, not yet built |
| Dialog / Command Palette | 200ms | Scale 0.96→1 + fade — reserved for the two topmost layers only, so summoning one feels distinct and special |
| KPI value count-up | ~600ms on mount | Numbers animate from 0 to final value — reinforces "live operations," ties directly into Sec. 9's chart storytelling goal |

One easing curve for all of it: the existing `--ease-premium` (`cubic-bezier(0.16, 1, 0.3, 1)`). Consistency of curve, not duration, is what makes a product's motion feel authored rather than accidental.

---

## 8. Card Families

Eleven families, each with a distinct job. (Executive/Analytics/Workspace/Glass/Floating/Inspector/Timeline/Alert/AI already exist as a first-pass token layer from before this document; Status, Action, and Summary below are new, requested additions that refine what "Alert" was trying to cover into more precise roles.)

- **Executive** — dark navy gradient, white text, top light-edge highlight. The "this number matters most" surface. Hero KPI tiles only.
- **Analytics** — plain surface, hairline teal top accent. Holds a chart or metric, nothing heavier.
- **Workspace** — soft top-to-bottom wash, no accent. The quiet "you're inside a workspace shell" section wrapper.
- **Glass** — translucent, blurred. Anything meant to float above the canvas rather than sit on it.
- **Floating** — opaque, elevated, hover-lift built in. Clickable summary tiles.
- **Inspector** — glass + teal left rail. The docked detail-panel surface specifically.
- **Timeline** — quietest family, no card chrome beyond a hairline border, designed so a stream of them reads as one continuous log, not a stack of separate boxes.
- **Status** — small, pill-shaped, colored by signal (Sec. 2.5) — replaces ad hoc colored badges with one governed family.
- **Action** — a card whose entire surface is a single primary call-to-action (e.g., "3 certificates awaiting your signature") — bolder border, a single button, deliberately impossible to miss.
- **AI** — teal-to-violet gradient wash + glow (updated from the teal-to-lime version in the first-pass tokens, to keep violet as the dedicated "AI" signal from Sec. 2.5 and free lime for pure brand-energy use). Reserved for AI-surfaced insight content, per the honesty principle in Sec. 2.5.
- **Summary** — a compact, information-dense card for rollups (e.g., "42 assets · 3 locations · $12,400 value") — tighter padding, smaller type, built for scanning many at once rather than one hero number.

---

## 9. Charts as Storytelling

Currently, charts render values. Aurora asks them to render context:

- Gradient area fills (navy-to-transparent or the relevant signal color-to-transparent) instead of flat single-color fills.
- A visible, labeled target or benchmark line where one exists (e.g., a turnaround-time SLA line on a processing-time chart), so a value is never shown without something to measure it against.
- A dotted forecast extension past the last real data point where trend projection is meaningful, clearly distinguished (dotted, lower opacity) from actual recorded data — never presented as fact.
- Values animate in on mount (Sec. 7) rather than appearing instantly, consistent with "nothing should suddenly appear."

---

## 10. Workspace Concepts

Aurora is one system, expressed with a different mood per workspace — grounded in NexusOne's real modules, not invented ones.

**Dashboard → Executive Command Center.** The fullest expression of Aurora Hero: navy-to-lime-to-violet gradient band at the top, Executive cards for the top KPIs, Analytics cards for trends below, calm and confident rather than busy.

**Work Orders → Technician Workspace.** Warmer, amber-leaning, industrial. Less atmosphere, more focus — a technician mid-shift needs speed and clarity, not ambient lighting. Work order numbers render in mono. Status cards replace generic colored badges on the Kanban board.

**Asset Workflow / a future QC workspace.** The one place Aurora atmosphere recedes almost entirely — a "clean room" mode: near-white, high-contrast, minimal color except the pass/fail signal colors (emerald/red) at full strength. Inspection is a precision task; the environment should get out of its way.

**Inventory Locations → a future Warehouse Command Center.** Spatial and structured — a literal faint grid-line texture instead of aurora ribbons, evoking racking and floor plans. Summary cards for per-location capacity rollups.

**A future Reports/Analytics workspace.** Editorial — the most generous whitespace in the product, larger Analytics cards, chart-first layout. This is where Sec. 9's storytelling techniques matter most.

---

## 11. Inspiration & Material Language

Named honestly as quality bars to measure against, not sources to copy:

- **Stripe** — restraint. Color appears only where it's earned; most of the interface is quiet so the moments of color mean something.
- **Linear** — motion discipline. One curve, used everywhere, so animation feels authored rather than assembled from defaults.
- **Arc Browser** — atmosphere over flat fill in chrome that most products treat as pure utility.
- **Notion** — typography-first hierarchy; structure communicated through type weight and whitespace before color or borders.
- **Apple (Human Interface / SF Pro)** — tracking and weight discipline at every type size, not just the large ones.

Material references, translated into this domain's own language rather than borrowed wholesale: an anodized aluminum panel's top-edge light catch (Executive cards, Sec. 6); frosted glass (Inspector panel); a matte graphite desk mat (the Canvas); warm workshop light through a window (Technician Workspace); clean lab lighting (QC workspace).

---

## 12. Mood Board — Honest Scope Note

This session has no image-generation tool available, so there is no photographic mood-board collage to attach here — producing one would require either an external design tool or a connected image-generation capability, neither of which is present. In its place, an interactive reference widget accompanies this document, built from the real coded values described above (palette swatches, the type scale, the elevation ladder, and a gallery of the card families) rather than aspirational stock imagery. It's less pretty than a curated Pinterest board and more useful than one: everything in it is a real, working value, not a placeholder.

---

## 13. Example Screen Mockups

Structural description of what the two most-built workspaces would look like under Aurora, ahead of any code:

**Dashboard.** Aurora Hero band across the full width at the top (navy base, faint lime and violet ribbons at the corners), a single Executive card spanning two columns holding the "Total Assets" headline number in Display type with a count-up animation, three Analytics cards beside it for secondary KPIs, an Action card below for anything awaiting the user's direct action, and a quiet Ambient canvas underneath everything else — tables and lists render on plain Primary Surfaces with no atmosphere behind them.

**Technician Workspace.** A narrower, amber-tinted hero (no aurora ribbons here — this workspace deliberately opts out of the ambient identity layer in favor of focus), a KPI strip using the compact Summary card family, and a Kanban board where each card is the new Status family — a colored left rail keyed to the work order's signal state, work order numbers rendered in mono, everything scannable at a glance during a shift.

The reference widget includes a static rendering of both.

---

## 14. What This Does Not Change

Per the Blueprint's own constraint, restated here explicitly: no API, no database schema, no permission, no business rule, no navigation structure, and no component's functional behavior changes as a result of this document or its eventual implementation. Every change described above is a `className`/token-level change to shared, already-existing primitives (Card, index.css tokens, AppShell, Topbar, Sidebar) — the same category of change already made and verified clean (tsc/eslint/vite build) in every prior round of this project.

---

## 15. Status & Next Step

Approved and implemented, this round:

- **Atmosphere** (`index.css` `.app-atmosphere`) recolored from its placeholder mix to the actual Aurora ribbons — lime, teal, and violet, keyed to the identity colors in Sec. 2, not an arbitrary blend.
- **AI card family** corrected to teal-to-violet with a new `--shadow-glow-violet` token, so violet — not lime — is the one consistent "this came from AI" signal, freeing lime for pure brand energy as Sec. 2.4 specifies.
- **Monospace identifier token** (`--font-mono`, `.text-mono-id`) added, using each OS's native monospace rather than a webfont to avoid an external dependency on a client-hosted VPS. Not yet wired into any page — the next natural step is Assets/Certificates/Work Orders' serial/lot/certificate/work-order numbers.
- **Workspace Shell depth**: both Sidebar variants (desktop rail, mobile drawer) gained the ambient top glow described in Sec. 6, replacing the flat navy fill.
- **Topbar and all menus** (DropdownMenuContent/SubContent) moved onto `.glass-surface` + `shadow-float`, so the floating-chrome language from the Inspector panel now runs through the whole Elevation 1/8 tier, not just one panel.
- **Dialog and Sheet** bumped to `shadow-float` while deliberately staying opaque — per the Elevation ladder in Sec. 5, Level 6 (Dialog) is not glass; translucency was reserved for Level 7/8 only, and Sheet's real usage (dense forms) would lose legibility as glass.
- **Typography scale** wired into `PageHeader` (`.text-headline`), `StatCard` (`.text-numeric` + tighter tracking), and both Sidebar brand-text instances (`.text-title`).
- Verified clean: `tsc -b --noEmit --force`, `eslint .` (0 errors, the same 6 pre-existing warnings), `vite build` (succeeded).

Deliberately not done this round, and still open for a future pass: Secondary Surface and Command Palette (Sec. 5 — currently spec-only), the mono identifier token isn't yet applied to any real serial/lot/work-order number on any page, per-workspace atmosphere variants (QC's "clean room" mode, Warehouse's grid texture, Reports' editorial layout — Sec. 10) haven't been built since only Dashboard and Work Orders exist as flagship workspaces so far, and — the largest deliberately-deferred item — no sweep was made to demote every button/link/focus-ring's teal from "primary interactive color" to "one signal among five" across the ~20 individual pages; that is a page-by-page change, not a shell/token change, and stays out of scope for this identity-layer round.
