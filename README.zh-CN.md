<p align="center"><a href="README.md">English</a> · <strong>简体中文</strong></p>

<h1 align="center">liquid-lyrics-cover</h1>

<p align="center">
  零依赖双引擎<strong>液态玻璃歌词封面生成 Skill</strong>（<strong>macOS 26+ 原生 SwiftUI Liquid Glass</strong> + <strong>跨平台 WebGL2 光学透镜折射着色器</strong>），内置 <strong>6 种排版结构</strong>、<strong>12 种光学背景</strong>与 <strong>10 套一键风格预设</strong>，支持高清 PNG 导出、单文件交互式 Studio HTML 预览与 macOS 桌面可拖拽浮窗。
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="MIT License" /></a>
  <img src="https://img.shields.io/badge/macOS_26%2B-原生_.glassEffect-111111" alt="macOS 26+ 原生液态玻璃" />
  <img src="https://img.shields.io/badge/Windows_%7C_Linux-WebGL2_双引擎-5C94FA" alt="跨平台 WebGL2" />
  <img src="https://img.shields.io/badge/零依赖-无需_npm_install-4CDB90" alt="零依赖" />
</p>

> 基于开源规范 [Duoasa/Liquid-Glass-Design-Spec](https://github.com/Duoasa/Liquid-Glass-Design-Spec)（MIT © 2026 Duoasa）构建：`.glassEffect(.clear)` 清透折射底层、5 参数可调上黑下透 Hermite 羽化渐变、同心连续曲率圆角（`26pt` / `10pt`）、精细音乐排版与零玻璃叠玻璃。

| `apple-classic` · 经典方形（1:1） | `cover-hero` · 全画幅封面融玻璃（3:4） |
| :---: | :---: |
| ![经典方形液态玻璃](./assets/hero-classic.jpg) | ![全画幅封面融玻璃](./assets/hero-cover-hero.jpg) |
| **`vinyl-lounge` · 复古黑胶沙龙（1:1）** | **`cyber-prism` · 赛博青粉棱镜（1:1）** |
| ![复古黑胶沙龙](./assets/hero-vinyl-lounge.jpg) | ![赛博青粉棱镜](./assets/hero-cyber-prism.jpg) |

---

## 6 种排版结构（`--layout`）

所有排版均采用单一连续曲率圆角玻璃壳体，并根据卡片高度动态锁定主折射光带位置（`cardHeight × 0.36`），无论方卡、竖版海报还是宽屏横卡，底部通透玻璃都能稳定折射出凌厉弯曲的高光棱镜。

<p align="center">
  <img src="./assets/layouts-showcase.jpg" alt="6 种排版结构总览" width="880" />
</p>

| 排版参数 | 中文名 | 构图亮点 | 适用场景 |
| :--- | :--- | :--- | :--- |
| **`classic`** *(默认)* | 经典方形 | 左上封面 + 右上分层歌词，封面下方曲名歌手，底部通透玻璃进度条与三无底图标 | 经典音乐播放卡、1:1 社交封面 |
| **`poster`** | 竖版大字海报 | 顶部紧凑 54pt 小封面与曲名 + 中部超大字号诗意多行歌词 + 底部玻璃控台 | 小红书 `3:4`、长句诗意歌词海报 |
| **`vinyl`** | 复古黑胶唱片 | 专辑封套右侧半露出带沟槽磨砂黑胶碟（专辑色中心标签）+ 中部通栏歌词 | 华语经典、民谣、爵士、City Pop |
| **`cinema`** | 宽屏影院横卡 | 左右横排：左侧 148pt 大封面与曲名，右侧宽幅歌词 + 紧凑底部玻璃控台 | `16:9` 视频封面、桌面壁纸、横条浮窗 |
| **`minimal`** | 极简无控画廊 | 去除进度条与播放按钮，仅留精致封面、大号歌词与底部大片纯净折射玻璃 | 极简图文海报、情绪金句、壁纸 |
| **`split-glass`** | 全画幅封面融玻璃 | 上半 56% 全出血大图丝滑羽化融入下半 44% 通透折射液态玻璃 | 高颜值封面、个人人像、旅行摄影 |

---

## 10 套一键风格（`--style`）与 12 种光学背景（`--backdrop`）

<p align="center">
  <img src="./assets/styles-showcase.jpg" alt="多风格展示" width="880" />
</p>

- **10 套一键预设（`--style`）**：`apple-classic`（经典黑曜）、`after-hours`（暗夜绯红）、`editorial-poster`（杂志黑白竖版）、`vinyl-lounge`（复古黑胶琥珀）、`cinema-wide`（宽屏影院极光）、`gallery-minimal`（极简无控冰川）、`cover-hero`（全幅封面融玻璃）、`cyber-prism`（赛博青粉棱镜）、`velvet-ballad`（玫瑰丝绒情歌）、`citypop-dusk`（落日橘紫黑胶）。
- **12 种背景光场（`--backdrop`）**：`obsidian-beam`、`album-prism`（自动提取封面主色调）、`album-bloom`（专辑柔焦光场 + 棱镜高光）、`crimson-noir`、`aurora-indigo`、`emerald-silk`、`warm-amber`、`cyber-neon`、`pearl-frost`、`rose-velvet`、`sunset-vapor`、`monochrome-ink`，外加 `--backdrop-image <路径>` 自定义壁纸。
- **羽化预设（`--preset`）**：`translucent`（偏透）、`default`（默认）、`deep`（偏黑），并支持 5 参数独立细调。

---

## 双引擎跨平台架构（macOS 原生 + 全平台 WebGL2）

`scripts/render.mjs` 无需 `npm install`，自动识别运行环境（`--engine auto|native|web`）：

- **macOS 26+（`native-macos26`）**：原生 SwiftUI `.glassEffect(.clear)` + 双独立窗口激活门控，真实调用苹果 WindowServer 光学折射；支持 `--mode desktop` 直接在桌面运行可拖拽实时浮窗（右键实时切换全部 6 种排版与 3 档羽化）。
- **Windows / Linux / 老版 macOS / 无录屏权限（`web-webgl2`）**：自动切至零依赖 WebGL2 连续曲率超椭圆透镜折射着色器，像素级对齐 macOS 26 原生折射质感。
- **单文件离线交互版（`--html`）**：可直接双击浏览器打开仓库里的 [`examples/demo-studio.html`](./examples/demo-studio.html)，**用鼠标拖拽玻璃卡片实时观察光带弯曲折射**，右上角 `Studio HUD` 可在线切换全部风格/排版/背景并编辑歌词。

<p align="center">
  <img src="./assets/engines-parity.jpg" alt="macOS 26 原生引擎与跨平台 WebGL2 效果对比" width="840" />
</p>

---

## 安装与使用

```bash
# 推荐：skills CLI 跨 Agent 一键安装
npx skills add tudoumaomao123-byte/liquid-lyrics-cover

# Antigravity 全局安装
git clone https://github.com/tudoumaomao123-byte/liquid-lyrics-cover.git ~/.gemini/config/skills/liquid-lyrics-cover

# Claude Code / Codex / .agents 标准目录
git clone https://github.com/tudoumaomao123-byte/liquid-lyrics-cover.git ~/.agents/skills/liquid-lyrics-cover
```

命令行快速示例：

```bash
# 查看全部风格、排版与背景列表
node scripts/render.mjs --list-styles

# 使用自有图片生成经典 1:1 液态玻璃封面 + 浏览器交互页
node scripts/render.mjs --style apple-classic \
  --title "Midnight Glass" --artist "Nocturne Lab" \
  --prev-lyric "Through quiet neon rain," --lyric "Every beam of light\nbends like crystal" \
  --elapsed 53 --duration 200 --artwork ./my-cover.jpg \
  --out ./cover.png --html ./studio.html

# 在 macOS 桌面直接启动实时交互浮窗（Esc / ⌘W 关闭，右键切排版与羽化）
node scripts/render.mjs --mode desktop --layout vinyl \
  --title "海风里的黑胶" --artist "晚风电台" \
  --prev-lyric "路灯把潮汐拉得很长" --lyric "夏夜的唱片\n轻轻转过十一点"
```

---

## 协议、署名与合规说明

- 本项目采用 [MIT License](./LICENSE)。
- 设计 Token（`references/tokens.json`）与液态玻璃光学规范遵循 [Duoasa/Liquid-Glass-Design-Spec](https://github.com/Duoasa/Liquid-Glass-Design-Spec)（MIT © 2026 Duoasa），完整第三方声明见 [NOTICE](./NOTICE)。
- 本工具为独立开源项目，与 Apple Inc. 无隶属关系；仓库中所有示例图与文案均为 100% 原创。可选的 `--auto-artwork`（iTunes Search API）仅用于个人预览，公开发布或商用请传入自有或已授权素材。
