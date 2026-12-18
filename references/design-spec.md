# Liquid Glass Lyrics Cover — Design & Engineering Spec

Distilled from [Duoasa/Liquid-Glass-Design-Spec](https://github.com/Duoasa/Liquid-Glass-Design-Spec) (`tokens.json`, `liquid-glass.md`, `components.md`, `surfaces.md`) and adapted specifically for music lyrics cover cards on **macOS 26+**.

---

## 1. Core Optical Architecture

Every card uses three strictly ordered layers inside a single native `RoundedRectangle(cornerRadius: 26, style: .continuous)` (`radius.4xl`):

1. **Clear Native Liquid Glass Base** — `Color.clear.glassEffect(.clear, in: shape)` on macOS 26+. Never substitute frosted blur (`.regularMaterial` / `.ultraThinMaterial`) when macOS 26 native Liquid Glass is available, and never pass custom Bezier `Path` shapes into `.glassEffect`.
2. **Top-to-Bottom Dark Feathered Gradient** — Sits directly on top of the clear glass layer (`allowsHitTesting(false)`). Provides deep obsidian ink legibility behind the album cover, lyrics, and song title/artist while smoothly feathering into crystal-clear refracting glass behind the progress bar and playback controls.
3. **Typography & Controls Layer** — Upper-left square cover + upper-right hierarchical lyrics; left-aligned title/artist under the cover spine; lower Apple Music–style capsule progress bar + monospaced timestamps + 3 borderless SF Symbol playback icons (`backward.fill`, `play.fill`/`pause.fill`, `forward.fill`). No extra clutter, no pill backdrops behind playback icons, no glass-on-glass.

---

## 2. Concentric Geometry & Converged Tokens (`tokens.json`)

| Element | Token / Formula | Default (`356 pt` card) |
| --- | --- | --- |
| Card outer corner radius | `radius.4xl` (`.continuous`) | `26 pt` |
| Card inner padding | `space.4` | `16 pt` |
| Album cover corner radius | $R_{\text{inner}} = \max(0, R_{\text{outer}} - \text{inset})$ = `radius.sm` | `10 pt` (`26 - 16`) |
| Album cover size | Square + `0.5 pt` `white 0.14` hairline rim | `126 × 126 pt` |
| Cover-to-lyrics gap | `space.4` | `16 pt` |
| Title ink / Artist ink | `darkInk.primary` (`white 0.96`) / `darkInk.secondary` (`white 0.62`) | `18.5 pt bold` / `13.5 pt medium` |
| Lyrics hierarchy | Prev `white 0.54` · Active `white 0.98` (bold + soft bloom) · Next `white 0.36` | Auto-scales `15.5–19.5 pt` for CJK & Latin |
| Timestamps | `font.caption` (`11 pt medium`), `.monospacedDigit()` | `white 0.68` |
| Glass text shadow | `glass.textShadow.dark` (`rgba(0,0,0,0.32)`, `radius: 2, y: 0.5`) | Cleared automatically in solid/reduced-transparency fallback |
| Icon hover / press motion | `motion.iconHover` (`1.04`, `0.12s`) / `motion.iconPress` (`0.96`, `0.08s`) | Locked to `1.0` when `reduceMotion == true` |

---

## 3. Adjustable Top-to-Bottom Feather Curve (`liquid-glass.md §2.4`)

All 5 parameters are independently tunable via CLI flags or JSON config (never hardcoded):

| Parameter | CLI Flag | Range | Role |
| --- | --- | --- | --- |
| `startOpacity` | `--start-opacity` | `0.0...1.0` | Top black opacity behind cover & lyrics (default `1.0`) |
| `floorOpacity` | `--floor-opacity` | `0.0...0.55` | Residual dark tint at bottom clear glass for legibility on bright wallpapers (default `0.18`) |
| `anchorRatio` | `--anchor-ratio` | `0.0...1.0` | Fraction of card height held at `startOpacity` from top |
| `featherRatio` | `--feather-ratio` | `0.0...1.0` | Fraction of card height smoothly transitioning to `floorOpacity` (`anchor + feather <= 1.0`) |
| `curvePower` | `--curve-power` | `0.2...5.0` | Hermite smoothstep decay exponent: $s = 3t^2 - 2t^3,\; \alpha = \alpha_{\text{floor}} + (\alpha_{\text{start}} - \alpha_{\text{floor}})(1 - s)^p$ |

Sampled across **36 smooth stops** to eliminate color banding.

### Reference Presets (`--preset`)

| Preset | Chinese | `start` | `floor` | `anchor` | `feather` | `power` | Visual Character |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `translucent` | 偏透 | `1.0` | `0.18` | `0.06` | `0.62` | `2.00` | Thin dark top cap; mostly crystal-clear glass |
| `default` | 默认 | `1.0` | `0.18` | `0.369` | `0.486` | `1.65` | Upper half deep black, silky mid feather, clear bottom glass |
| `deep` | 偏黑 | `1.0` | `0.18` | `0.70` | `0.28` | `1.40` | Predominantly black, narrow glass strip along bottom |

---

## 4. macOS 26 WindowServer Refraction Engineering Notes

1. **Dual-Window Architecture for PNG Export**: Inside a single SwiftUI window, `.glassEffect(.clear)` produces soft blur rather than full optical bevel lensing. Placing an opaque Backdrop `NSWindow` (`.floating`) behind an independent transparent keyable Card `NSWindow` (`.statusBar`, `isOpaque = false`, `backgroundColor = .clear`, `hasShadow = false`, **never** attached via `addChildWindow`) engages genuine macOS 26 WindowServer prism refraction.
2. **Active-Window Readiness Gate**: Borderless `NSWindow` must override `canBecomeKey` and `canBecomeMain` to `true`, and the process must activate with `.regular` policy and wait until `NSApp.isActive && cardWin.isKeyWindow` before capturing; otherwise WindowServer leaves `.glassEffect` in its dim inactive frosted state.
3. **Never Dim the Wallpaper**: Keep backdrop ribbons and custom wallpapers crisp and un-dimmed (`liquid-glass.md` §5 Anti-Pattern #1) so the bottom clear glass has high-contrast specular geometry to refract.

---

## 5. Cross-Platform WebGL2 Meniscus Lens Engine (`templates/liquid-lyrics-web.html`)

When running on Windows, Linux, macOS 14–15, headless CI, or without macOS Screen Recording permission (`--engine web` or automatic fallback in `scripts/render.mjs`), a zero-dependency WebGL2 fragment shader reproduces the macOS 26 WindowServer optical behavior:

- **Apple `.continuous` Squircle SDF**: $L_p$ corner norm ($p = 2.55$, effective corner shoulder $r_e = 1.12 r$) matches Apple's continuous curvature silhouette and gives analytical smooth outward normals $\vec{n} = \nabla d$.
- **Convex Meniscus Edge Refraction**: Within the outer optical bevel ($h < 34 \cdot \text{scale}$), rays displace inward along $-\vec{n}$ via a convex meniscus slope $\frac{t^{2.25}}{\sqrt{\max(0.045, 1 - 0.945 t^2)}}$ plus subtle slab thickness magnification, accurately reproducing both the right-edge downward hook and the bottom-rim horizontal caustic wrap observed on macOS 26 WindowServer.
- **Micro-Dispersion & Rim Fresnel**: Subtle RGB channel dispersion (`1.022 / 1.000 / 0.978`), compact 9-tap optical clear-glass micro-softening (`1.4–2.5 px`), and backlit Fresnel rim illumination modulated by `1 - 0.90 * featherOpacity`.
- **Exact Feather & Typography Parity**: Evaluates the identical 5-parameter Hermite smoothstep + power feather equation per-pixel (zero banding), paired with 1:1 DOM/SVG typography at `@2x` DPR via raw Chrome DevTools Protocol (CDP) or offline Canvas2D PNG export inside standalone `--html` files.

---

## 6. Four-State Accessibility & OS Fallback Matrix

| Priority | Condition | Rendering |
| --- | --- | --- |
| 1. Native Liquid Glass | `macOS 26+` ∧ `liquidGlassEnabled` ∧ `!reduceTransparency` | `.glassEffect(.clear, in: shape)`; adds `0.5pt white 0.30` border when `colorSchemeContrast == .increased` |
| 2. Legacy macOS Fallback | `macOS 14–15` ∧ `liquidGlassEnabled` ∧ `!reduceTransparency` | `.ultraThinMaterial` + `0.5pt white 0.24` border |
| 3. Reduced Transparency / Solid | `reduceTransparency` ∨ `--no-liquid-glass` | Solid `Color(white: 0.08).opacity(0.98)` + `0.5pt white 0.30` border; text shadow disabled |
| 4. Reduced Motion | `reduceMotion == true` | Hover/press icon scale locked to `1.0`; transition animations disabled |
