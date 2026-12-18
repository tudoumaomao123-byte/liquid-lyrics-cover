# Style, Layout & Backdrop Catalog

Every combination below renders with **1:1 visual parity** across both the **macOS 26+ native SwiftUI `.glassEffect(.clear)` engine** and the **cross-platform WebGL2 meniscus-lens engine** (`--engine web` / `--html`).

---

## 1. One-Shot Style Recipes (`--style`)

Pass `--style <name>` to apply a curated bundle of layout, backdrop, feather curve, and recommended aspect ratio. Any explicit flag (`--layout`, `--backdrop`, `--preset`, `--aspect`) overrides that individual piece of the bundle.

| `--style` | 中文名 | Layout | Backdrop | Feather | Default Aspect | Best For / Vibe |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `apple-classic` | 经典黑曜玻璃 | `classic` | `obsidian-beam` | `default` | `1:1` | 标志性上黑下透方形液态玻璃播放卡 |
| `after-hours` | 暗夜绯红高透 | `classic` | `crimson-noir` | `translucent` | `1:1` | 深夜氛围、红黑高透棱镜折射 |
| `editorial-poster` | 杂志黑白银盐海报 | `poster` | `monochrome-ink` | `default` | `3:4` | 小红书竖版、黑白建筑光影、长句诗意歌词 |
| `vinyl-lounge` | 复古黑胶琥珀沙龙 | `vinyl` | `warm-amber` | `default` | `1:1` | 华语经典、民谣、爵士、复古唱片质感 |
| `cinema-wide` | 宽屏影院极光横卡 | `cinema` | `aurora-indigo` | `default` | `16:9` | B站/YouTube 封面、桌面壁纸、横条歌词浮窗 |
| `gallery-minimal` | 极简无控冰川画廊 | `minimal` | `pearl-frost` | `translucent` | `1:1` | 去进度条与按钮，纯玻璃折射与文字雕塑感 |
| `cover-hero` | 全画幅封面融玻璃 | `split-glass` | `album-bloom` | `default` | `3:4` | 高颜值专辑封面 / 人像照片全幅无缝融玻璃 |
| `cyber-prism` | 赛博青粉双色棱镜 | `classic` | `cyber-neon` | `translucent` | `1:1` | 未来电子、嘻哈、强烈双色激光棱镜折射 |
| `velvet-ballad` | 玫瑰丝绒浪漫情歌 | `poster` | `rose-velvet` | `default` | `3:4` | 浪漫抒情、温柔晚风、粉紫丝绒高级感 |
| `citypop-dusk` | 落日橘紫城市黑胶 | `vinyl` | `sunset-vapor` | `translucent` | `1:1` | City Pop、日系复古、落日余晖唱片卡 |

---

## 2. Structural Layouts (`--layout`)

All 6 layouts strictly use a single native `RoundedRectangle(cornerRadius: 26, style: .continuous)` glass shell (zero glass-on-glass) and dynamically align the backdrop's primary specular light beam to `cardHeight * 0.36` so every card catches vivid optical refraction along its lower glass bevel.

| `--layout` | 中文名 | Composition | Default Card Size (`1:1` / `3:4` / `16:9`) |
| :--- | :--- | :--- | :--- |
| `classic` | 经典方形 | Upper-left square cover + upper-right lyrics; left-aligned title/artist below cover; bottom progress bar & 3 borderless icons | `356×356` / `364×364` / `316×316` |
| `poster` | 竖版海报 | Compact top header (54pt cover + title/artist) → oversized multi-line editorial hero lyrics → bottom clear glass dock | `328×456` / `352×504` / `286×376` |
| `vinyl` | 复古黑胶 | Upper-left album sleeve with grooved matte vinyl disc (album-tinted center label) peeking right + title/artist → full-width middle lyrics → bottom glass dock | `364×364` / `368×368` / `320×320` |
| `cinema` | 宽屏影院 | Horizontal split: left 148pt cover + title/artist; right spacious widescreen lyrics above compact bottom glass dock | `476×248` / `456×242` / `512×262` |
| `minimal` | 极简无控 | Zero progress bar, zero playback buttons; quiet top cover/title + large poetic lyrics hovering over a wide uninterrupted clear glass refraction band | `356×356` / `364×436` / `368×316` |
| `split-glass` | 全画幅封面 | Top 56% full-bleed edge-to-edge album artwork dissolving smoothly via dark velvet feather into bottom 44% crystal-clear Liquid Glass with title, lyric, and playback dock | `340×448` / `358×492` / `292×374` |

---

## 3. Luminous Backdrops (`--backdrop` / `--backdrop-image`)

| `--backdrop` | Palette & Optical Character |
| :--- | :--- |
| `obsidian-beam` | Classic macOS 26 dark slate-indigo + razor silver-lavender architectural ribbons |
| `album-prism` | Automatically extracts the dominant vibrant hue from the album artwork into obsidian prism ribbons |
| `album-bloom` | Apple Music Live Lyrics–style saturated bloomed artwork atmosphere + soft screen-blended specular caustic ribbons |
| `crimson-noir` | Velvet obsidian-crimson + warm ruby-rose specular rays |
| `aurora-indigo` | `tokens.json` deep sapphire-indigo + luminous ice-cyan & violet ribbons |
| `emerald-silk` | Deep forest-teal obsidian + jade-mint glass caustics |
| `warm-amber` | Espresso-bronze twilight + golden-peach specular folds |
| `cyber-neon` | Midnight void sliced by dual-tone electric cyan + hot magenta laser ribbons |
| `pearl-frost` | Cool arctic graphite-slate + platinum-white glacier light arcs |
| `rose-velvet` | Plum-burgundy velvet + champagne-blush rose-gold silk folds |
| `sunset-vapor` | Twilight indigo-plum + dual-tone tangerine-coral & lavender dusk beams |
| `monochrome-ink` | Pure architectural Leica silver-gelatin charcoal + crisp white light shafts |
| `--backdrop-image <path>` | Any user-supplied wallpaper or photo (un-dimmed so glass refraction stays vivid) |

---

## 4. Feather Presets (`--preset`) & Aspect Ratios (`--aspect`)

- **Feather**: `translucent` (偏透: `anchor 0.06, feather 0.62, power 2.0`), `default` (默认: `anchor 0.369, feather 0.486, power 1.65`), `deep` (偏黑: `anchor 0.70, feather 0.28, power 1.40`) — plus independent overrides `--start-opacity`, `--floor-opacity`, `--anchor-ratio`, `--feather-ratio`, `--curve-power`.
- **Aspect**: `1:1` (`1200×1200`), `3:4` (`1080×1440`), `9:16` (`900×1600`), `16:9` (`1600×900`).
