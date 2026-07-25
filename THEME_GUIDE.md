# Nexus One Theme Guide

Companion to `DESIGN_SYSTEM.md`. This document covers the theme engine specifically: how light/dark mode works, how to extend it, and the exact tokens each surface consumes.

## Theme Engine

- **Provider**: `frontend/src/context/ThemeContext.tsx` — `ThemeProvider`/`useTheme()`, wraps the whole app in `frontend/src/main.tsx`.
- **Mechanism**: a `.dark` class is toggled on `<html>` (`document.documentElement`). Tailwind v4's CSS-first dark mode is wired to that exact class via `@custom-variant dark (&:where(.dark, .dark *));` in `index.css` — every `dark:` utility class in the codebase is keyed off this one class, not `prefers-color-scheme` directly.
- **Initial value**: on first-ever visit (no stored preference), falls back to the OS's `prefers-color-scheme: dark`. Once the user toggles explicitly, that choice is remembered (see Persistence below) and OS preference is no longer consulted.
- **Persistence** (added 2026-07-23 — previously missing): the explicit choice is stored in `localStorage` under the key `nexusone.theme` (`"light"` or `"dark"`), written every time `theme` changes, and read back on mount before OS preference is even checked. Reloading, closing the tab, or opening a new tab preserves the last explicit choice.
- **Toggle UI**: two entry points call `toggleTheme()` — the icon button in `shell/Topbar.tsx` and the menu item in `shell/ProfileMenu.tsx`. Both are optional/redundant on purpose (quick access from the top bar, discoverable access from the profile menu) — there's exactly one source of truth (`ThemeContext`) behind both.

### Using it in a new component

```tsx
import { useTheme } from "@/context/ThemeContext";

function MyComponent() {
  const { theme, toggleTheme } = useTheme();
  // theme is "light" | "dark" if you need to branch in JS (rare —
  // prefer Tailwind's dark: variant for anything visual).
}
```

For anything visual, don't branch on `theme` in JS — use Tailwind's `dark:` variant, exactly like every existing component does (`className="bg-white dark:bg-gray-900"`).

## Light Theme

Elegant workspace: generous whitespace, soft multi-layer shadows (`--shadow-soft`/`--shadow-soft-lg`/`--shadow-float`, deliberately more diffuse than a default Tailwind shadow), professional contrast (slate-900 text on white/slate-50 surfaces, never pure black). Base canvas is `--color-atmosphere-base: #f8fafc` with three whisper-quiet (3–6% opacity) radial gradients in Primary Blue / Accent Cyan / Secondary Indigo — never competing with foreground content.

## Dark Theme

Not an inversion — a deliberately separate palette. Surfaces are `gray-900`/`gray-950`, not pure black, so elevation still reads (a raised card is visibly lighter than the canvas behind it, the way it is in light mode). The same three-color atmosphere gradient runs at slightly higher opacity (up to 6%) against a near-black `#0a0e17` base, since dark surfaces need slightly more signal to read as "lit" rather than flat. Every semantic color has a `dark:` variant tuned for contrast (e.g. `text-primary-400` on dark instead of `text-primary-700` on light) rather than the same hex at reduced opacity.

## Token Reference (theme-relevant subset)

| Token | Light | Dark |
|---|---|---|
| `--color-atmosphere-base` | `#f8fafc` | `#0a0e17` |
| `--color-atmosphere-glow-a` (primary) | `rgb(31 73 214 / 0.045)` | `rgb(31 73 214 / 0.06)` |
| `--color-atmosphere-glow-b` (accent) | `rgb(6 182 212 / 0.045)` | `rgb(6 182 212 / 0.06)` |
| `--color-atmosphere-glow-c` (secondary) | `rgb(82 68 158 / 0.035)` | `rgb(82 68 158 / 0.05)` |

Every other color token (`--color-primary-*`, `--color-secondary-*`, `--color-accent-*`, `--color-ruby-*`, semantic aliases) is theme-agnostic at the token level — components pair a light-mode Tailwind class with its own `dark:` variant at the call site (e.g. `bg-primary-600 dark:bg-primary-500`), rather than the token itself changing value under `.dark`. Only the atmosphere gradient and glass-surface tint (`.glass-surface` / `.dark .glass-surface` in `index.css`) redefine custom properties per-theme, since those two are canvas-level effects rather than component colors.

## Extending the palette

To add a new semantic color (e.g. a new status tone):
1. Add a full numbered scale to `@theme` in `index.css` if it needs direct utility classes (`bg-yourcolor-600`), following the exact 50→900/950 pattern used for `primary`/`secondary`/`ruby`.
2. Add a 3-step tint/solid/text semantic alias if call sites should reach for "the X color" without picking a shade number.
3. Pair every usage with a `dark:` variant at the call site — tokens don't redefine themselves under `.dark` (see above), the component does.
4. If it needs a glow (AI-signal-style), add `--shadow-glow-yourcolor` next to the existing glow tokens.

## Known gap

Theme choice is per-browser (`localStorage`), not per-user-account — switching devices or browsers resets to OS preference. Making it a `User` preference synced through the backend would be a real, separate feature (a schema/API change), not a presentation-layer fix, so it's out of scope for this pass and flagged here rather than silently left unstated.
