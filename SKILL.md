---
name: liquid-lyrics-cover
description: >-
  Generate Liquid Glass music lyrics cover cards (PNG + standalone interactive HTML) and
  floating macOS desktop widgets across 6 layouts (classic, poster, vinyl, cinema, minimal,
  split-glass), 12 luminous backdrops (plus custom wallpaper), and 10 curated style presets
  following Duoasa/Liquid-Glass-Design-Spec (.glassEffect(.clear) + adjustable top-black to
  bottom-clear feathered gradient, concentric continuous squircle corners, Apple Music–style
  lyrics typography, progress bar, and borderless playback icons). Cross-platform dual-engine
  architecture with zero npm dependencies: uses native macOS 26+ SwiftUI WindowServer
  refraction when available, and automatically falls back to a physically matched WebGL2
  meniscus-lens refraction shader + headless Chrome/Edge CDP on Windows, Linux, macOS 14–15,
  or headless/CI agents (also exports standalone interactive HTML with live Studio HUD).
  Includes automatic Apple Music 1000x1000 artwork fetching. Use whenever the user asks for
  液态歌词封面, 液态玻璃歌词卡片, 液态玻璃音乐播放卡片, 歌词封面生成, 黑胶歌词封面,
  竖版歌词海报, 宽屏歌词卡, 全画幅封面歌词, Blinding Lights 风格卡片, Apple Music 液态玻璃封面,
  Liquid Glass lyrics cover, or a floating Liquid Glass music card.
---

# Liquid Lyrics Cover

Generate authentic **Liquid Glass** music lyrics cover images (`PNG`), shareable interactive single-file WebGL2 Studio previews (`HTML`), and live floating macOS desktop widgets across **6 structural layouts**, **12 luminous backdrops**, and **10 curated style recipes**, grounded in [Duoasa/Liquid-Glass-Design-Spec](https://github.com/Duoasa/Liquid-Glass-Design-Spec) (see [style-catalog.md](./references/style-catalog.md), [design-spec.md](./references/design-spec.md), and [tokens.json](./references/tokens.json)).

## Dual-Engine Cross-Platform Architecture (Zero `npm install`)

Use [render.mjs](./scripts/render.mjs) as the universal entry point across **macOS, Windows, Linux, and any coding agent**:

- **macOS 26+ (`--engine auto`, default)**: Uses native SwiftUI `.glassEffect(.clear)` ([liquid_lyrics_card.swift](./scripts/liquid_lyrics_card.swift)) with dual-window Active-Window Readiness Gate for genuine Apple WindowServer optical lensing, plus `--mode desktop` interactive floating desktop widgets (right-click to switch layouts & feather presets live).
- **Windows / Linux / macOS <26 / no Screen Recording / CI (`--engine auto` fallback or `--engine web`)**: Uses the 1:1 matched WebGL2 continuous squircle meniscus-lens refraction shader ([liquid-lyrics-web.html](./templates/liquid-lyrics-web.html)) via headless Chrome/Edge/Chromium CDP.
- **Standalone Interactive Studio (`--html <out.html>`)**: Exports a single offline `.html` with embedded artwork and a live Studio HUD (switch all 10 styles, 6 layouts, 12 backdrops, 3 feather presets, sliders, lyrics, and drag the card over the wallpaper to watch live refraction).

## Catalog Quick Reference

Run `node "$SKILL/scripts/render.mjs" --list-styles` or read [style-catalog.md](./references/style-catalog.md) for full details:

- **10 One-Shot Styles (`--style`)**: `apple-classic` (经典黑曜), `after-hours` (暗夜绯红), `editorial-poster` (杂志黑白竖版), `vinyl-lounge` (复古黑胶琥珀), `cinema-wide` (宽屏影院极光), `gallery-minimal` (极简无控冰川), `cover-hero` (全幅封面融玻璃), `cyber-prism` (赛博青粉棱镜), `velvet-ballad` (玫瑰丝绒情歌), `citypop-dusk` (落日橘紫黑胶).
- **6 Layouts (`--layout`)**: `classic` (经典方形), `poster` (竖版大字海报), `vinyl` (复古黑胶露出), `cinema` (宽屏影院横卡), `minimal` (极简无控画廊), `split-glass` (上半全出血封面融下半玻璃).
- **12 Backdrops (`--backdrop`)**: `obsidian-beam`, `album-prism`, `album-bloom`, `crimson-noir`, `aurora-indigo`, `emerald-silk`, `warm-amber`, `cyber-neon`, `pearl-frost`, `rose-velvet`, `sunset-vapor`, `monochrome-ink`, plus `--backdrop-image <path>`.
- **Feather Presets (`--preset`)**: `translucent` (偏透), `default` (默认), `deep` (偏黑) + 5 independent overrides (`--start-opacity`, `--floor-opacity`, `--anchor-ratio`, `--feather-ratio`, `--curve-power`).
- **Aspect Ratios (`--aspect`)**: `1:1` (`1200×1200`), `3:4` (`1080×1440`), `9:16` (`900×1600`), `16:9` (`1600×900`).

---

## Workflow

Let `SKILL` be the directory containing this `SKILL.md` file.

### 1. Gather Inputs & Choose Style / Layout

Extract exact wording, language, capitalization, and line breaks from the user:
- **Track**: `--title`, `--artist`, `--prev-lyric` *(optional)*, `--lyric` *(hero lyric, `\n` for line breaks)*, `--next-lyric` *(optional)*.
- **Artwork**: Local image (`--artwork /abs/path`) or automatic official `1000×1000` Apple Music lookup (`--auto-artwork`, also fills track `--duration`).
- **Style & Layout Selection**:
  - If the user asks to browse options, consult [style-catalog.md](./references/style-catalog.md) and present the 10 styles / 6 layouts clearly.
  - Otherwise pick the best matching `--style` (or mix `--layout` + `--backdrop` + `--preset` + `--aspect` freely — explicit flags always override `--style`).
  - Default to PNG export (`--out`); add `--html` when interactive preview/editing is helpful; use `--mode desktop` when the user wants a live floating macOS desktop card.

### 2. Render Cover PNG / Interactive HTML / Desktop Card

#### Quick One-Shot Style Recipes

```bash
# 1) Classic square obsidian card 1:1 (default style, using your own cover photo)
node "$SKILL/scripts/render.mjs" --style apple-classic \
  --title "Midnight Glass" --artist "Nocturne Lab" \
  --prev-lyric "Through quiet neon rain," --lyric "Every beam of light\nbends like crystal" \
  --elapsed 53 --duration 200 --artwork ./my-cover.jpg --out ./midnight-glass.png

# 2) Full-bleed cover melting into bottom liquid glass (3:4 portrait)
node "$SKILL/scripts/render.mjs" --style cover-hero \
  --title "Midnight Glass" --artist "Nocturne Lab" \
  --prev-lyric "Through quiet neon rain," --lyric "Every beam of light bends like crystal" \
  --elapsed 53 --duration 200 --artwork ./my-cover.jpg --out ./cover-hero-3x4.png

# 3) Retro vinyl sleeve + peeking disc + warm amber refraction (Chinese CJK example)
node "$SKILL/scripts/render.mjs" --style vinyl-lounge \
  --title "海风里的黑胶" --artist "晚风电台" \
  --prev-lyric "路灯把潮汐拉得很长" --lyric "夏夜的唱片\n轻轻转过十一点" \
  --elapsed 42 --duration 240 --artwork ./my-cover.jpg --out ./vinyl-lounge.png

# 4) Editorial monochrome vertical poster (3:4 Xiaohongshu)
node "$SKILL/scripts/render.mjs" --style editorial-poster \
  --title "夜色折光" --artist "白噪摄影集" \
  --prev-lyric "玻璃把远处的灯火弯成一条河" --lyric "留白的地方\n刚刚好放下整段旋律" --next-lyric "慢一点 听完这一首" \
  --elapsed 34 --duration 230 --artwork ./my-cover.jpg --out ./editorial-poster.png

# 5) Widescreen 16:9 cinema bar + interactive Studio HTML (works on any OS)
node "$SKILL/scripts/render.mjs" --style cinema-wide \
  --title "Midnight Glass" --artist "Nocturne Lab" \
  --prev-lyric "Through quiet neon rain," --lyric "Every beam of light bends like crystal" \
  --elapsed 53 --duration 200 --artwork ./my-cover.jpg --out ./cinema-16x9.png --html ./studio.html

# 6) Mix-and-match any layout + backdrop + custom feather + aspect (optional personal preview artwork lookup)
node "$SKILL/scripts/render.mjs" \
  --layout minimal --backdrop cyber-neon --preset translucent --aspect 3:4 \
  --title "Your Track" --artist "Your Artist" --prev-lyric "Previous line" --lyric "Hero lyric line" \
  --auto-artwork --out ./custom-minimal.png

# 7) Live interactive floating macOS desktop card (right-click to switch layout & feather live)
node "$SKILL/scripts/render.mjs" --mode desktop --layout vinyl \
  --title "海风里的黑胶" --artist "晚风电台" \
  --prev-lyric "路灯把潮汐拉得很长" --lyric "夏夜的唱片\n轻轻转过十一点" \
  --elapsed 42 --duration 240
```

*(When launching `--mode desktop` from an agent shell, run it detached / `IsDaemon: true`. For multi-verse slides or complex Unicode text, pass `--config card.json`.)*

### 3. Mandatory Visual Verification (Export Mode)

Inspect every rendered PNG via `read_file` and check stdout JSON:

1. **Refraction Check**: Confirm `"activeGlass": true` (`native-macos26`) or crisp meniscus bezel bending (`web-webgl2`) across the lower glass zone.
2. **Layout & Typography Check**: Verify zero text overflow/clipping across CJK/Latin lyrics, clean concentric cover rounding (`26pt` / `10pt`), crisp vinyl disc / full-bleed split transition (when used), and legible timestamps/controls over refracted light beams.
3. **Feather Balance**: Verify upper typography sits cleanly on dark backing while lower controls/glass remain vividly transparent.

### 4. Deliver to the User

- Provide clickable links to the exported PNG (and optional `--html` interactive studio, or confirm desktop widget is live).
- Summarize style/layout/backdrop/aspect/engine used and offer easy follow-up swaps (e.g., try another `--style`, switch `--layout`, toggle `偏透/默认/偏黑`, or export `--html` / `3:4` / `16:9`).

---

## Rights, Attribution & Compliance

- **Open-Source License & Attribution**: Licensed under MIT ([LICENSE](./LICENSE)). Design tokens (`references/tokens.json`) and Liquid Glass optical specification follow [Duoasa/Liquid-Glass-Design-Spec](https://github.com/Duoasa/Liquid-Glass-Design-Spec) (MIT © 2026 Duoasa); full third-party notices are preserved in [NOTICE](./NOTICE).
- **Independence**: Independent tool, not affiliated with or endorsed by Apple Inc. The cross-platform WebGL2 template uses only host OS system fonts and original inline SVG paths (no proprietary Apple font or icon assets bundled).
- **Content Copyright Notice**: Optional `--auto-artwork` (Apple iTunes Search API) is intended for **personal preview and non-commercial reference only**. When publishing publicly or using outputs commercially, supply your own original or properly licensed imagery (`--artwork`, `--backdrop-image`) and original/licensed text.

---

## Troubleshooting

- **Other OS / Other Agents**: Copy `liquid-lyrics-cover/` to `~/.claude/skills/`, `~/.codex/skills/`, or `.agents/skills/`. Requires only **Node.js ≥ 18** + Chrome/Edge/Chromium for PNG export (zero `npm install`), or Node.js alone for `--html`.
- **Custom Chrome binary**: Pass `--chrome /path/to/chrome` or set `CHROME_PATH`.
- **macOS Screen Recording denied**: `render.mjs --engine auto` falls back seamlessly to `web-webgl2`.
- **Wrong cover fetched**: Pass `--artwork /path/to/cover.jpg`, or run `python3 "$SKILL/scripts/fetch_artwork.py" --query "<exact album + song>" --country CN --out cover.jpg` first.
