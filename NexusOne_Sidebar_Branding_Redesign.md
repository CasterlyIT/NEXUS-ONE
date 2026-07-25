# NEXUS One — Sidebar Branding Redesign

Scope: the logo + wordmark area at the top of the left sidebar only. Nothing else in the sidebar (navigation, pin/collapse behavior, colors elsewhere in the app) is touched by this document. No code has been changed in the app yet — the CSS/Tailwind/React sections below are the recommendation, ready to drop in once you sign off, exactly like every other spec produced this project.

---

## 1. Overall Branding Review

The current header does two things right and one thing generically: right — it's a permanently-dark navy surface (Casterly's own brand color, not a borrowed gray), and it's already correctly constrained to a fixed 64px height so it lines up seam-to-seam with the topbar next to it (that alignment was broken and re-fixed twice earlier in this project — it is the one hard constraint every option below has to respect). Generic — the wordmark itself is one flat white string with no internal hierarchy, no color logic, and tracking/weight values that were tuned reactively (to stop the text from truncating) rather than deliberately designed. That's the actual gap: not the surface, not the layout, the typography treatment of the four characters "NEXUS" and the three characters "One."

## 2. Typography Recommendation

Treat "NEXUS" and "One" as two different typographic voices inside one lockup, not one string with one style. "NEXUS" is the company-forward, load-bearing word — full weight, tightest tracking, brightest color (white). "One" is the product-line qualifier — same family, one step lighter in weight, and carries the brand's accent color instead of white. This is the same logic GitHub uses for "GitHub" vs. "Enterprise," and Microsoft uses for "Microsoft" vs. "Azure" / "Intune" / "Teams" — the parent identity is heaviest and whitest, the product qualifier is a shade quieter and often colored, so a user's eye reads "company, then product" in that order without needing two different sizes to do it.

## 3. Best Font Choice

**Recommendation: keep Inter. Do not add a second UI font for the wordmark.**

Here's the reasoning, weighed against the six candidates you listed:

Inter is already this platform's one governed typeface — every screen, every heading, every button, and the whole typographic scale in the Visual Identity Guide (Display/Headline/Title/Body/Eyebrow) is built on it. Manrope, Plus Jakarta Sans, Sora, and Space Grotesk are all genuinely good, characterful faces, and any one of them would make the wordmark itself look more "designed." But every one of them would also make NEXUS One the kind of product that has two different typefaces visible on screen at the same time for no functional reason — which is a specific, recognizable tell of a template that was assembled rather than designed by one hand. Linear, Vercel, and GitHub's own product chrome all make the same call: they don't have a bespoke display face for their logotype either. They get a distinctive wordmark out of exacting weight/tracking/size choices within their one system font, not out of importing a second one. That restraint is itself the premium signal — it says "every pixel here was considered," not "we picked whichever font looked best in isolation."

IBM Plex Sans is the one candidate worth naming as a real alternative rather than dismissing outright — it has a slightly more technical, engineered character that would suit a refurbishment/ITAD platform's actual subject matter. It is not recommended here because swapping the platform's entire type system is a much bigger decision than a sidebar header, and nothing about the current Inter implementation is broken — it would be solving a problem that doesn't exist at the cost of one that does (font-loading weight, a second variable-font file, and inconsistency with fourteen other screens).

If, after seeing this, you still want a distinct display face reserved *exclusively* for the four characters "NEXUS" (never used anywhere else in the app), Space Grotesk is the one to reach for — its squared apertures and geometric proportions suit an all-caps technical wordmark better than the other four candidates. That's flagged as an optional upgrade path in Section 9, not the primary recommendation.

## 4. Font Sizes

| Element | Size | Weight | Tracking | Line height |
|---|---|---|---|---|
| "NEXUS" | 18px | 700 (Bold) | -0.02em (the platform's own `--tracking-headline` token) | 1 (none) |
| "One" | 18px | 600 (Semibold) | -0.02em | 1 (none) |

Both words stay the same size, deliberately — this is not a two-size hierarchy (that reads as "heading + subtitle," which implies "One" is secondary/optional information, when it's actually part of the product's name). The hierarchy is carried by weight and color instead, which is a quieter, more confident signal, the same way "Microsoft Azure" or "Google Cloud" don't shrink their second word.

18px is not an arbitrary choice — it's the largest size that was actually verified to fit without truncating in this sidebar's real available width (256px rail, 16px padding each side, a ~23–40px logo depending on which asset is in use, 12px gap) two rounds ago, after 28px genuinely did truncate to "NEXUS …" in production. Any redesign that pushes this back above ~20px needs to be re-verified against that same constraint, not assumed.

## 5. Font Colors

| Element | Color | Hex | Rationale |
|---|---|---|---|
| "NEXUS" | White | `#FFFFFF` | Maximum contrast against brand-950; this is the primary, load-bearing word |
| "One" | Signal Lime (accent-400) | `#C3D05B` | The platform's own brand-energy accent color (Visual Identity Guide Sec. 2.4), sampled from the logo mark itself — ties the wordmark's color directly back to the logo sitting right next to it, rather than an arbitrary new color |
| Sidebar surface | Meridian Navy (brand-950) | `#0D0A1D` | Unchanged — already the platform's structural identity color |
| Divider (below header) | White at 10% | `rgba(255,255,255,0.10)` | Unchanged |

Yes — "One" should take the accent color, not stay white. The Visual Identity Guide's rule for Signal Lime is "glow and highlight only, never a fill," and a handful of colored letters in a wordmark is exactly that register (a highlight, not a background fill), so this doesn't violate the restraint principle already established elsewhere in this project — it extends it correctly. Full branding palette (for reference, unchanged from the existing system, not reproposed here): Meridian Navy `#2B2459` family, Signal Lime `#C3D05B`, and the five signal colors (teal `#14B8A6` active, emerald `#10B981` healthy, amber `#F59E0B` attention, red `#EF4444` critical, violet `#8B5CF6` AI-generated) — none of which belong in the wordmark itself, only in status UI elsewhere.

## 6. Spacing

| Property | Value | Why |
|---|---|---|
| Header height | 64px (fixed) | Must stay locked to Topbar's own 64px — this is the one non-negotiable constraint (see Sec. 1) |
| Horizontal padding | 16px (`px-4`) | Matches the padding every other sidebar section (nav, footer) already uses |
| Logo → wordmark gap | 12px (`gap-3`) | Tight enough to read as one lockup, loose enough that the logo doesn't crowd the text |
| Logo size | 40px tall, width auto (preserves the asset's real aspect ratio — never force a square box on a non-square mark) | The largest size that fits 64px height with visual breathing room above/below |
| Vertical alignment | Center (`items-center`) | Both logo and text vertically centered against each other and against the 64px row |
| Collapsed-rail logo size | 36px tall | One step down, still legible in the 72px icon-only rail |

## 7. Sidebar Branding Layout

Logo left, wordmark right, single row, vertically centered — unchanged from the current structural approach, and deliberately so. A stacked layout (logo above, text below) would need roughly double the vertical space to avoid looking cramped, which breaks the 64px Topbar-alignment constraint from Section 1; a horizontal lockup is the only shape that fits a persistent 64px rail header cleanly. Sidebar width itself (256px expanded / 72px collapsed) is left unchanged — widening the rail is a layout decision affecting every screen's content width, not a branding decision, and is out of scope here.

## 8. Five Branding Concepts

**Option A — Stacked (Logo above, NEXUS / One below).** Rejected: needs ~96–110px of header height to avoid feeling cramped, which breaks Topbar seam alignment (Section 1) — this exact height mismatch was already shipped once and had to be reverted.

**Option B — Horizontal, single line (`[Logo] NEXUS One`).** **Recommended.** Fits the fixed 64px row, reads as one lockup, matches Azure/GitHub Enterprise/ServiceNow's own top-left chrome convention (small mark + wordmark, one line, persistent).

**Option C — Logo + tagline (`[Logo]` / `NEXUS` / `Enterprise Platform`).** Rejected for the persistent sidebar: a tagline is marketing copy, appropriate for the Login screen's brand panel (which already carries a longer description) but not for a rail a user sees in every glance, all day — it would age quickly and add height for no operational value.

**Option D — Large logo + version number.** Rejected: no version-number concept exists anywhere else in the product yet, and introducing one here first would be backwards — this is a UI decision masquerading as a release-process decision.

**Option E — Compact `NX` monogram.** This is not a rejected option — it's the correct treatment for one specific state that already exists and doesn't yet have a dedicated wordmark: the collapsed 72px icon-only rail. Today that state only shows the logo mark with no text at all (correct, there's no room for "NEXUS One"). A two-letter monogram isn't needed on top of the logo mark itself, since the mark already carries the brand at that size — Option E is effectively already satisfied by the existing collapsed-state behavior, not a new concept to add.

## 9. Professional Recommendation

Option B, with the two-tone color treatment from Section 5, at the sizes in Section 4, is the recommendation — it's the only option of the five that fits the platform's one hard structural constraint (64px header height) while still giving the wordmark a real, considered hierarchy instead of one flat white string. The optional upgrade path, if you want more visual distinction later: reserve Space Grotesk exclusively for the word "NEXUS" (keeping "One" in Inter, keeping every other screen in Inter) — a small, contained experiment rather than a platform-wide type change, and one that's easy to try and revert since it touches exactly one component.

## 10. CSS Style Guide

```css
/* Sidebar branding wordmark -- two-tone treatment (NEXUS / One) */
.brand-wordmark {
  display: flex;
  align-items: center;
  line-height: 1;
}

.brand-wordmark__nexus {
  font-family: var(--font-sans); /* Inter -- see Sec. 3 */
  font-size: 18px;
  font-weight: 700;
  letter-spacing: var(--tracking-headline); /* -0.02em, already defined */
  color: #ffffff;
}

.brand-wordmark__one {
  font-family: var(--font-sans);
  font-size: 18px;
  font-weight: 600;
  letter-spacing: var(--tracking-headline);
  color: var(--color-accent-400); /* #C3D05B, already defined */
  margin-left: 0.3em; /* a natural word-space, not a hard gap */
}
```

## 11. Tailwind CSS Classes

```html
<!-- Header row -->
<div class="relative flex h-16 items-center gap-3 border-b border-white/10 px-4">
  <img src="/casterly_logo.png" alt="Casterly" class="h-10 w-auto shrink-0 object-contain" />
  <p class="truncate text-[18px] leading-none tracking-[-0.02em]">
    <span class="font-bold text-white">NEXUS</span>
    <span class="font-semibold text-accent-400">One</span>
  </p>
</div>
```

## 12. React Component Example

```tsx
// BrandMark.tsx -- the sidebar's logo + two-tone wordmark, extracted as its
// own small component so AppSidebar/AppSidebarMobile both render the exact
// same lockup instead of hand-rolling the two-<span> markup twice.
interface BrandMarkProps {
  collapsed?: boolean;
}

export function BrandMark({ collapsed = false }: BrandMarkProps) {
  return (
    <div className={collapsed ? "flex items-center justify-center" : "flex items-center gap-3"}>
      <img
        src="/casterly_logo.png"
        alt="Casterly"
        className={collapsed ? "h-9 w-auto shrink-0 object-contain" : "h-10 w-auto shrink-0 object-contain"}
      />
      {!collapsed && (
        <p className="truncate text-[18px] leading-none tracking-[-0.02em]">
          <span className="font-bold text-white">NEXUS</span>{" "}
          <span className="font-semibold text-accent-400">One</span>
        </p>
      )}
    </div>
  );
}
```

Drop-in note: this would replace the inline `<img>` + `<span>` pair currently duplicated in both `AppSidebar` and `AppSidebarMobile` in `AppSidebar.tsx` — same visual result, one shared component instead of two copies that can drift.

## 13. Accessibility Considerations

The `<img>` keeps its existing `alt="Casterly"` — the adjacent text already spells out "NEXUS One" for screen readers, so the alt text shouldn't duplicate it. Word-level color (white vs. lime) carries no meaning on its own (it's a decorative brand distinction, not a status signal), so no `aria-label` or role change is needed — a screen reader reads "NEXUS One" as plain text regardless of the two `<span>` colors, which is the correct behavior here. Contrast check: white-on-navy (`#FFFFFF` on `#0D0A1D`) and lime-on-navy (`#C3D05B` on `#0D0A1D`) both clear WCAG AA for text at this size by a wide margin — navy is dark enough that both foreground colors sit well above the 4.5:1 threshold.

## 14. Final Recommendation

Ship Option B (Section 7) with the two-tone Inter treatment (Sections 3–5) and the `BrandMark` component (Section 12) — it's the one option that respects the platform's real structural constraint (64px header, verified against the real logo asset and real sidebar width) while giving "NEXUS" and "One" an actual designed relationship instead of one flat string. No new font, no new dependency, no risk of re-breaking the truncation issue that was already fixed twice. The Space Grotesk wordmark-only upgrade (Section 9) is worth a follow-up round if you want more visual distinction later, but shouldn't block this smaller, lower-risk version from shipping first.

No code has been changed yet — say the word and I'll apply this exactly as specified above, verified the same way as every other round (`tsc` / `eslint` / `vite build`).
