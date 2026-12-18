<p align="center"><strong>English</strong> · <a href="README.zh-CN.md">简体中文</a></p>

<h1 align="center">liquid-lyrics-cover</h1>

<p align="center">
  An <strong>Agent Skill</strong> and zero-dependency dual-engine renderer (<strong>macOS 26+ Native SwiftUI Liquid Glass</strong> + <strong>Cross-Platform WebGL2 Meniscus Lens Shader</strong>) for creating Liquid Glass music lyrics cover cards, standalone interactive Studio previews, and floating desktop widgets across <strong>6 layouts</strong>, <strong>12 luminous backdrops</strong>, and <strong>10 curated style presets</strong>.
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
  <img src="https://img.shields.io/badge/macOS_26%2B-Native_.glassEffect-111111" alt="macOS 26+ Native Liquid Glass" />
  <img src="https://img.shields.io/badge/Windows_%7C_Linux-WebGL2_Engine-5C94FA" alt="Cross-Platform WebGL2" />
  <img src="https://img.shields.io/badge/npm_install-Zero_Dependencies-4CDB90" alt="Zero npm Dependencies" />
</p>

> Grounded in [Duoasa/Liquid-Glass-Design-Spec](https://github.com/Duoasa/Liquid-Glass-Design-Spec) (MIT © 2026 Duoasa): clear `.glassEffect(.clear)` optical glass, adjustable 5-parameter top-black to bottom-clear Hermite feathering, concentric Apple `.continuous` squircle geometry, refined typography, and zero glass-on-glass.

| `apple-classic` — Classic Square (1:1) | `cover-hero` — Full-Bleed Split Glass (3:4) |
| :---: | :---: |
| ![Classic Square Liquid Glass](./assets/hero-classic.jpg) | ![Full-Bleed Cover Hero Split Glass](./assets/hero-cover-hero.jpg) |
| **`vinyl-lounge` — Retro Vinyl Disc (1:1)** | **`cyber-prism` — Dual-Tone Laser (1:1)** |
| ![Retro Vinyl Lounge](./assets/hero-vinyl-lounge.jpg) | ![Cyber Prism Dual Laser](./assets/hero-cyber-prism.jpg) |

---

## 6 Structural Layouts (`--layout`)

Every layout uses a single continuous squircle glass shell (`radius: 26pt`, concentric inner cover `10pt`) and dynamically anchors the backdrop's primary specular ribbon to `cardHeight × 0.36` so every proportion—tall portrait, square, or widescreen—catches vivid lower-bevel refraction.

<p align="center">
  <img src="./assets/layouts-showcase.jpg" alt="6 Structural Layouts Showcase" width="880" />
</p>

| Layout (`--layout`) | Composition | Best For |
| :--- | :--- | :--- |
| **`classic`** *(default)* | Top-left square cover + top-right hierarchical lyrics, title/artist below cover, clear bottom playback dock | Iconic square music widget, `1:1` social posts |
| **`poster`** | Compact 54pt header + oversized multi-line editorial hero lyrics + clear bottom glass dock | `3:4` Xiaohongshu / Instagram lyric posters |
| **`vinyl`** | Album sleeve with grooved matte vinyl disc (album-tinted center label) peeking right + full-width middle lyrics | Nostalgic vinyl aesthetic, folk, jazz, city-pop |
| **`cinema`** | Widescreen horizontal split: left 148pt cover/meta, right generous lyrics + compact glass dock | `16:9` YouTube/Bilibili covers, desktop wallpaper, horizontal widgets |
| **`minimal`** | Zero progress bar, zero playback buttons—pure editorial typography over a wide uninterrupted crystal refraction band | Minimalist art prints, quote cards, wallpaper posters |
| **`split-glass`** | Top 56% full-bleed edge-to-edge cover dissolving seamlessly into bottom 44% crystal-clear refracting Liquid Glass | Iconic album art, personal portraits, travel photos |

---

## 10 One-Shot Style Presets (`--style`) & 12 Backdrops (`--backdrop`)

Switch layout, backdrop lighting, feather curve, and recommended aspect ratio in a single `--style <preset>` flag—or freely remix any `--layout`, `--backdrop`, `--preset`, `--aspect`, and `--backdrop-image`:

<p align="center">
  <img src="./assets/styles-showcase.jpg" alt="Style Presets Showcase" width="880" />
</p>

| Preset (`--style`) | Layout | Backdrop | Feather | Aspect | Vibe |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`apple-classic`** | `classic` | `obsidian-beam` | `default` | `1:1` | Signature obsidian slate + silver-lavender diagonal prism |
| **`after-hours`** | `classic` | `crimson-noir` | `translucent` | `1:1` | Velvet black-crimson with luminous ruby-rose rays |
| **`editorial-poster`** | `poster` | `monochrome-ink` | `default` | `3:4` | Fine-art silver-gelatin charcoal + crisp architectural white shafts |
| **`vinyl-lounge`** | `vinyl` | `warm-amber` | `default` | `1:1` | Grooved matte vinyl peeking over warm twilight amber silk |
| **`cinema-wide`** | `cinema` | `aurora-indigo` | `default` | `16:9` | Widescreen sapphire-indigo aurora bar |
| **`gallery-minimal`** | `minimal` | `pearl-frost` | `translucent` | `1:1` | Control-free glacial platinum crystal gallery |
| **`cover-hero`** | `split-glass` | `album-bloom` | `default` | `3:4` | Full-bleed artwork melting into bloomed glass refraction |
| **`cyber-prism`** | `classic` | `cyber-neon` | `translucent` | `1:1` | Dual-tone electric cyan & magenta laser refraction |
| **`velvet-ballad`** | `poster` | `rose-velvet` | `default` | `3:4` | Plum-burgundy velvet + champagne rose-gold silk folds |
| **`citypop-dusk`** | `vinyl` | `sunset-vapor` | `translucent` | `1:1` | Tangerine-coral & lavender twilight vinyl card |

All 12 built-in backdrops (`--backdrop`): `obsidian-beam` · `album-prism` *(auto-extracts dominant album color)* · `album-bloom` *(saturated blurred cover + caustic ribbons)* · `crimson-noir` · `aurora-indigo` · `emerald-silk` · `warm-amber` · `cyber-neon` · `pearl-frost` · `rose-velvet` · `sunset-vapor` · `monochrome-ink` · plus `--backdrop-image <path>`.

---

## Dual-Engine Architecture (macOS 26 Native + Cross-Platform WebGL2)

`scripts/render.mjs` runs with **zero `npm install`** on **macOS, Windows, and Linux** and automatically picks the optimal engine (`--engine auto|native|web`):

- **macOS 26+ (`native-macos26`)**: Compiles & caches a native SwiftUI + AppKit binary (`scripts/liquid_lyrics_card.swift`) using genuine `.glassEffect(.clear, in: RoundedRectangle(cornerRadius: 26, style: .continuous))` with a dual-window Active-Window Readiness Gate for true Apple WindowServer lensing—plus `--mode desktop` for a real draggable floating desktop widget (right-click to switch all 6 layouts & 3 feather presets live).
- **Windows / Linux / macOS <26 / Headless CI (`web-webgl2`)**: Automatically renders via a custom WebGL2 continuous squircle SDF ($L_{2.55}$) meniscus-lens refraction shader (`templates/liquid-lyrics-web.html`) + raw Chrome/Edge/Chromium CDP at `@2x` Retina.
- **Standalone Interactive HTML (`--html`)**: Exports a single offline HTML file (try opening [`examples/demo-studio.html`](./examples/demo-studio.html) directly in your browser!) where you can **drag the Liquid Glass card live over the light beams** and tweak all 10 styles, 6 layouts, 12 backdrops, feather sliders, and lyrics in real time.

<p align="center">
  <img src="./assets/engines-parity.jpg" alt="macOS 26 Native vs Cross-Platform WebGL2 Parity" width="840" />
</p>

---

## Installation

Install the full repository folder into your agent's skills directory (keep `scripts/`, `templates/`, and `references/` intact alongside `SKILL.md`):

```bash
# Via skills CLI (cross-agent)
npx skills add tudoumaomao123-byte/liquid-lyrics-cover

# Antigravity (global)
git clone https://github.com/tudoumaomao123-byte/liquid-lyrics-cover.git ~/.gemini/config/skills/liquid-lyrics-cover

# Claude Code / Codex / .agents standard
git clone https://github.com/tudoumaomao123-byte/liquid-lyrics-cover.git ~/.agents/skills/liquid-lyrics-cover
```

### Requirements

- **PNG Export (Windows / Linux / macOS)**: **Node.js ≥ 18** + **Chrome / Chromium / Edge** (zero `npm install`).
- **Native macOS 26+ WindowServer Engine & Floating Desktop Widget**: **macOS 26+** with Xcode or Command Line Tools (`swiftc`). *(PNG export via native engine requires Screen Recording permission; otherwise `render.mjs` automatically falls back to WebGL2.)*
- **Interactive HTML (`--html`)**: **Node.js ≥ 18** + any modern browser.

---

## Usage

### With an AI Agent

Prompt naturally after installing:
- *"Use `liquid-lyrics-cover` to generate a `3:4` `cover-hero` card from `./photo.jpg` with lyrics `...`."*
- *"用 `liquid-lyrics-cover` 做一个复古黑胶风格（`vinyl-lounge`）的液态玻璃歌词封面，顺便导出可交互 HTML。"*
- *"直接在桌面上跑一个 `cinema` 横版液态玻璃歌词卡片。"*

### Direct CLI

```bash
# List all 10 styles, 6 layouts, 12 backdrops, and presets
node scripts/render.mjs --list-styles

# 1. Classic 1:1 cover using your own photo
node scripts/render.mjs --style apple-classic \
  --title "Midnight Glass" --artist "Nocturne Lab" \
  --prev-lyric "Through quiet neon rain," --lyric "Every beam of light\nbends like crystal" \
  --elapsed 53 --duration 200 --artwork ./my-cover.jpg \
  --out ./cover.png --html ./interactive-studio.html

# 2. 3:4 full-bleed cover melting into bottom liquid glass
node scripts/render.mjs --style cover-hero \
  --title "Midnight Glass" --artist "Nocturne Lab" \
  --prev-lyric "Through quiet neon rain," --lyric "Every beam of light\nbends like crystal" \
  --artwork ./my-cover.jpg --out ./cover-hero-3x4.png

# 3. Mix-and-match any layout + backdrop + feather parameters (Hermite smoothstep curve)
node scripts/render.mjs --engine web \
  --layout poster --backdrop cyber-neon --aspect 3:4 \
  --start-opacity 1.0 --floor-opacity 0.14 --anchor-ratio 0.25 --feather-ratio 0.55 --curve-power 1.8 \
  --title "Neon Horizon" --artist "Kuro Synth" \
  --lyric "Split the signal\nthrough prism glass" \
  --out ./custom.png

# 4. Launch live draggable macOS floating desktop widget (Esc / Cmd+W to close, right-click to switch layouts)
node scripts/render.mjs --mode desktop --layout vinyl \
  --title "Midnight Glass" --artist "Nocturne Lab" \
  --prev-lyric "Through quiet neon rain," --lyric "Every beam of light\nbends like crystal" \
  --artwork ./my-cover.jpg
```

---

## Rights, Attribution & License

- **License**: [MIT](./LICENSE).
- **Upstream Design Specification**: Tokens (`references/tokens.json`) and Liquid Glass optical principles follow [Duoasa/Liquid-Glass-Design-Spec](https://github.com/Duoasa/Liquid-Glass-Design-Spec) (MIT © 2026 Duoasa). Full attribution and third-party notices are in [NOTICE](./NOTICE).
- **Independence**: Independent open-source project, not affiliated with or endorsed by Apple Inc.
- **Content Notice**: All sample artwork and lyrics in this repository are 100% original. Optional `--auto-artwork` (Apple iTunes Search API) is intended strictly for personal preview and non-commercial reference; supply owned or licensed imagery (`--artwork`) and text for public publishing or commercial use.
