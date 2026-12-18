#!/usr/bin/env node
/**
 * Cross-Platform Dual-Engine Liquid Lyrics Cover Renderer (Zero npm dependencies).
 *
 * Supports 6 layouts, 12 luminous backdrops (+ custom wallpaper), 10 one-shot style bundles,
 * 3 feather presets + 5 continuous feather parameters, and 4 aspect ratios.
 *
 * - On macOS 26+ with GUI & Screen Recording permission: defaults to native SwiftUI
 *   .glassEffect(.clear) via scripts/render.sh (true WindowServer optical refraction).
 * - On Windows, Linux, macOS <26, headless CI, or when --engine web / --html is used:
 *   renders via WebGL2 continuous squircle meniscus refraction shader in headless Chrome/Edge/Chromium.
 */

import { spawn, spawnSync } from "node:child_process";
import crypto from "node:crypto";
import fs from "node:fs";
import net from "node:net";
import os from "node:os";
import path from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const SKILL_DIR = path.resolve(__dirname, "..");
const TEMPLATE_HTML = path.join(SKILL_DIR, "templates", "liquid-lyrics-web.html");
const NATIVE_SH = path.join(__dirname, "render.sh");

const ASPECT_DIMS = {
  "1:1":  { w: 600, h: 600 },
  "3:4":  { w: 540, h: 720 },
  "9:16": { w: 450, h: 800 },
  "16:9": { w: 800, h: 450 }
};

const STYLE_PRESETS = {
  "apple-classic":    { layout: "classic",     backdrop: "obsidian-beam",  preset: "default",     aspect: "1:1",  label: "经典黑曜液态玻璃" },
  "after-hours":      { layout: "classic",     backdrop: "crimson-noir",   preset: "translucent", aspect: "1:1",  label: "暗夜绯红高透" },
  "editorial-poster": { layout: "poster",      backdrop: "monochrome-ink", preset: "default",     aspect: "3:4",  label: "杂志黑白银盐竖版海报" },
  "vinyl-lounge":     { layout: "vinyl",       backdrop: "warm-amber",     preset: "default",     aspect: "1:1",  label: "复古黑胶琥珀沙龙" },
  "cinema-wide":      { layout: "cinema",      backdrop: "aurora-indigo",  preset: "default",     aspect: "16:9", label: "宽屏影院极光横卡" },
  "gallery-minimal":  { layout: "minimal",     backdrop: "pearl-frost",    preset: "translucent", aspect: "1:1",  label: "极简无控冰川画廊" },
  "cover-hero":       { layout: "split-glass", backdrop: "album-bloom",    preset: "default",     aspect: "3:4",  label: "全画幅封面融玻璃大片" },
  "cyber-prism":      { layout: "classic",     backdrop: "cyber-neon",     preset: "translucent", aspect: "1:1",  label: "赛博青粉双色棱镜" },
  "velvet-ballad":    { layout: "poster",      backdrop: "rose-velvet",    preset: "default",     aspect: "3:4",  label: "玫瑰丝绒浪漫竖版情歌" },
  "citypop-dusk":     { layout: "vinyl",       backdrop: "sunset-vapor",   preset: "translucent", aspect: "1:1",  label: "落日橘紫城市流行黑胶" }
};

const VALID_LAYOUTS = ["classic", "poster", "vinyl", "cinema", "minimal", "split-glass"];
const VALID_BACKDROPS = [
  "obsidian-beam", "album-prism", "album-bloom", "crimson-noir", "aurora-indigo",
  "emerald-silk", "warm-amber", "cyber-neon", "pearl-frost", "rose-velvet",
  "sunset-vapor", "monochrome-ink"
];

function getCacheDir() {
  const base = process.platform === "win32"
    ? (process.env.LOCALAPPDATA || os.tmpdir())
    : (process.env.XDG_CACHE_HOME || path.join(os.homedir(), ".cache"));
  const dir = path.join(base, "liquid-lyrics-cover");
  fs.mkdirSync(dir, { recursive: true });
  return dir;
}

function decodeEscapes(str) {
  return String(str).replace(/\\n/g, "\n");
}

function parseCli(argv) {
  const opts = {
    engine: "auto",
    mode: null,
    out: null,
    html: null,
    configPath: null,
    title: null,
    artist: null,
    artwork: null,
    autoArtwork: false,
    prevLyric: null,
    lyric: null,
    nextLyric: null,
    slides: null,
    elapsed: null,
    duration: null,
    playing: null,
    style: null,
    layout: null,
    preset: null,
    startOpacity: null,
    floorOpacity: null,
    anchorRatio: null,
    featherRatio: null,
    curvePower: null,
    backdrop: null,
    backdropImage: null,
    aspect: null,
    cardSize: null,
    liquidGlassEnabled: true,
    captureDelay: null,
    chromePath: null
  };

  const args = argv.slice(2);
  for (let i = 0; i < args.length; i++) {
    const a = args[i];
    const next = () => args[++i];
    switch (a) {
      case "--list-styles":
        console.log(JSON.stringify({
          styles: STYLE_PRESETS,
          layouts: VALID_LAYOUTS,
          backdrops: VALID_BACKDROPS,
          featherPresets: ["translucent", "default", "deep"],
          aspects: Object.keys(ASPECT_DIMS)
        }, null, 2));
        process.exit(0);
      case "--engine": opts.engine = next(); break;
      case "--mode": opts.mode = next(); break;
      case "--out": opts.out = next(); break;
      case "--html": opts.html = next(); break;
      case "--config": opts.configPath = next(); break;
      case "--title": opts.title = next(); break;
      case "--artist": opts.artist = next(); break;
      case "--artwork": opts.artwork = next(); break;
      case "--auto-artwork": opts.autoArtwork = true; break;
      case "--prev-lyric": opts.prevLyric = decodeEscapes(next()); break;
      case "--lyric": opts.lyric = decodeEscapes(next()); break;
      case "--next-lyric": opts.nextLyric = decodeEscapes(next()); break;
      case "--elapsed": opts.elapsed = Number(next()); break;
      case "--duration": opts.duration = Number(next()); break;
      case "--playing": {
        const v = String(next()).toLowerCase();
        opts.playing = v === "true" || v === "1";
        break;
      }
      case "--style": opts.style = next(); break;
      case "--layout": opts.layout = next(); break;
      case "--preset": opts.preset = next(); break;
      case "--start-opacity": opts.startOpacity = Number(next()); break;
      case "--floor-opacity": opts.floorOpacity = Number(next()); break;
      case "--anchor-ratio": opts.anchorRatio = Number(next()); break;
      case "--feather-ratio": opts.featherRatio = Number(next()); break;
      case "--curve-power": opts.curvePower = Number(next()); break;
      case "--backdrop": opts.backdrop = next(); break;
      case "--backdrop-image": opts.backdropImage = next(); break;
      case "--aspect": opts.aspect = next(); break;
      case "--card-size": opts.cardSize = Number(next()); break;
      case "--capture-delay": opts.captureDelay = Number(next()); break;
      case "--chrome": opts.chromePath = next(); break;
      case "--no-liquid-glass": opts.liquidGlassEnabled = false; break;
      case "--help":
      case "-h":
        printUsage();
        process.exit(0);
    }
  }

  // Merge JSON config (CLI flags win over JSON)
  if (opts.configPath && fs.existsSync(opts.configPath)) {
    const cfg = JSON.parse(fs.readFileSync(opts.configPath, "utf8"));
    const pick = (cur, val) => (cur !== null && cur !== undefined ? cur : val);
    opts.mode = pick(opts.mode, cfg.mode);
    opts.out = pick(opts.out, cfg.out);
    opts.html = pick(opts.html, cfg.html);
    opts.title = pick(opts.title, cfg.title);
    opts.artist = pick(opts.artist, cfg.artist);
    opts.artwork = pick(opts.artwork, cfg.artwork);
    opts.prevLyric = pick(opts.prevLyric, cfg.prevLyric != null ? decodeEscapes(cfg.prevLyric) : null);
    opts.lyric = pick(opts.lyric, cfg.lyric != null ? decodeEscapes(cfg.lyric) : null);
    opts.nextLyric = pick(opts.nextLyric, cfg.nextLyric != null ? decodeEscapes(cfg.nextLyric) : null);
    opts.slides = pick(opts.slides, cfg.slides);
    opts.elapsed = pick(opts.elapsed, cfg.elapsed);
    opts.duration = pick(opts.duration, cfg.duration);
    opts.playing = pick(opts.playing, cfg.playing);
    opts.style = pick(opts.style, cfg.style);
    opts.layout = pick(opts.layout, cfg.layout);
    opts.preset = pick(opts.preset, cfg.preset);
    opts.startOpacity = pick(opts.startOpacity, cfg.startOpacity);
    opts.floorOpacity = pick(opts.floorOpacity, cfg.floorOpacity);
    opts.anchorRatio = pick(opts.anchorRatio, cfg.anchorRatio);
    opts.featherRatio = pick(opts.featherRatio, cfg.featherRatio);
    opts.curvePower = pick(opts.curvePower, cfg.curvePower);
    opts.backdrop = pick(opts.backdrop, cfg.backdrop);
    opts.backdropImage = pick(opts.backdropImage, cfg.backdropImage);
    opts.aspect = pick(opts.aspect, cfg.aspect);
    opts.cardSize = pick(opts.cardSize, cfg.cardSize);
    if (cfg.liquidGlassEnabled === false) opts.liquidGlassEnabled = false;
  }

  // Expand --style defaults (explicit layout/backdrop/preset/aspect always win)
  const stSpec = opts.style && STYLE_PRESETS[opts.style] ? STYLE_PRESETS[opts.style] : null;
  if (!opts.layout) opts.layout = stSpec ? stSpec.layout : "classic";
  if (!opts.backdrop) opts.backdrop = stSpec ? stSpec.backdrop : "obsidian-beam";
  if (!opts.preset) opts.preset = stSpec ? stSpec.preset : "default";
  if (!opts.aspect) opts.aspect = stSpec ? stSpec.aspect : "1:1";
  if (!ASPECT_DIMS[opts.aspect]) opts.aspect = "1:1";

  // General defaults (original copyright-free demo placeholders)
  if (!opts.mode) opts.mode = (opts.out || opts.html) ? "export" : "desktop";
  if (opts.title === null) opts.title = "Midnight Glass";
  if (opts.artist === null) opts.artist = "Nocturne Lab";
  if (opts.prevLyric === null && opts.lyric === null && !opts.slides) {
    opts.prevLyric = "Through quiet neon rain,";
    opts.lyric = "Every beam of light\nbends like crystal";
  } else {
    if (opts.prevLyric === null) opts.prevLyric = "";
    if (opts.lyric === null) opts.lyric = "";
  }
  if (opts.nextLyric === null) opts.nextLyric = "";
  if (opts.elapsed === null || Number.isNaN(opts.elapsed)) opts.elapsed = 53;
  if (opts.playing === null) opts.playing = false;

  return opts;
}

function printUsage() {
  console.log(`Usage: node render.mjs [options]

Catalog:
  --list-styles              Print JSON list of all 10 styles, 6 layouts, 12 backdrops

Style & Layout:
  --style <name>             ${Object.keys(STYLE_PRESETS).join(" | ")}
  --layout <name>            ${VALID_LAYOUTS.join(" | ")}
  --backdrop <name>          ${VALID_BACKDROPS.join(" | ")}
  --backdrop-image <path>    Custom wallpaper image path
  --preset <name>            translucent | default | deep
  --aspect <ratio>           1:1 | 3:4 | 9:16 | 16:9

Content & Output:
  --engine auto|native|web   Engine selection (default: auto)
  --mode export|desktop      Export PNG/HTML or open macOS desktop floating card
  --out <path.png>           Output high-res Retina PNG path
  --html <path.html>         Output standalone interactive WebGL2 HTML file
  --config <path.json>       JSON config file (CLI flags override JSON)
  --title / --artist         Track title and artist name
  --prev-lyric / --lyric / --next-lyric
  --artwork <path> | --auto-artwork
  --elapsed <sec> --duration <sec> --playing true|false
  --start-opacity / --floor-opacity / --anchor-ratio / --feather-ratio / --curve-power
  --card-size <pt> --no-liquid-glass --chrome <path>`);
}

function isMacOS26Plus() {
  if (process.platform !== "darwin") return false;
  try {
    const res = spawnSync("sw_vers", ["-productVersion"], { encoding: "utf8" });
    const major = parseInt((res.stdout || "").trim().split(".")[0], 10);
    return Number.isFinite(major) && major >= 26;
  } catch {
    return false;
  }
}

function scoreTrack(item, title, artist) {
  const tq = (title || "").trim().toLowerCase();
  const aq = (artist || "").trim().toLowerCase();
  const ti = (item.trackName || "").trim().toLowerCase();
  const ai = (item.artistName || "").trim().toLowerCase();
  let score = 0;
  if (tq) {
    if (ti === tq) score += 100;
    else if (ti.startsWith(tq)) score += 70;
    else if (ti.includes(tq)) score += 45;
    for (const kw of ["remix", "karaoke", "tribute", "instrumental", "live", "cover", "sped up", "slowed", "8-bit"]) {
      if (ti.includes(kw) && !tq.includes(kw)) score -= 35;
    }
  }
  if (aq) {
    if (ai === aq) score += 80;
    else if (ai.includes(aq) || aq.includes(ai)) score += 55;
  }
  return score;
}

async function fetchArtworkIfNeeded(opts) {
  if (!opts.autoArtwork || opts.artwork) return;
  const query = `${opts.title || ""} ${opts.artist || ""}`.trim();
  if (!query) return;

  const cacheDir = getCacheDir();
  const key = crypto.createHash("sha256").update(`${opts.title}|${opts.artist}`).digest("hex").slice(0, 12);
  const artPath = path.join(cacheDir, `artwork-${key}.jpg`);
  const metaPath = path.join(cacheDir, `artwork-${key}.json`);

  if (fs.existsSync(artPath) && fs.statSync(artPath).size > 0 && (opts.duration !== null || fs.existsSync(metaPath))) {
    opts.artwork = artPath;
    if (opts.duration === null && fs.existsSync(metaPath)) {
      try {
        const meta = JSON.parse(fs.readFileSync(metaPath, "utf8"));
        if (meta.durationSeconds) opts.duration = meta.durationSeconds;
      } catch {}
    }
    return;
  }

  const hasKana = /[\u3040-\u30ff]/.test(query);
  const hasHangul = /[\uac00-\ud7af]/.test(query);
  const hasCJK = /[\u4e00-\u9fff]/.test(query);
  const countries = hasKana ? ["JP", "US"] : hasHangul ? ["KR", "US"] : hasCJK ? ["CN", "TW", "HK", "US"] : ["US", "GB", "CN"];

  let best = null;
  for (const country of countries) {
    try {
      const url = `https://itunes.apple.com/search?${new URLSearchParams({
        term: query, entity: "song", country, limit: "10"
      })}`;
      const res = await fetch(url, { headers: { "User-Agent": "LiquidLyricsCover/1.0" }, signal: AbortSignal.timeout(10000) });
      if (!res.ok) continue;
      const data = await res.json();
      const results = data.results || [];
      if (!results.length) continue;
      results.sort((a, b) => scoreTrack(b, opts.title, opts.artist) - scoreTrack(a, opts.title, opts.artist));
      best = results[0];
      break;
    } catch { continue; }
  }

  if (!best) return;
  const artUrl = (best.artworkUrl100 || best.artworkUrl60 || "")
    .replace("100x100bb", "1000x1000bb")
    .replace("60x60bb", "1000x1000bb");
  if (!artUrl) return;

  try {
    const imgRes = await fetch(artUrl, { headers: { "User-Agent": "LiquidLyricsCover/1.0" }, signal: AbortSignal.timeout(15000) });
    if (!imgRes.ok) return;
    fs.writeFileSync(artPath, Buffer.from(await imgRes.arrayBuffer()));
    const dur = Math.round((best.trackTimeMillis || 200000) / 1000);
    fs.writeFileSync(metaPath, JSON.stringify({
      trackName: best.trackName, artistName: best.artistName, durationSeconds: dur, artworkUrl: artUrl
    }));
    opts.artwork = artPath;
    if (opts.duration === null) opts.duration = dur;
  } catch {}
}

function fileToDataUrl(filePath) {
  if (!filePath || !fs.existsSync(filePath)) return "";
  const ext = path.extname(filePath).toLowerCase();
  const mime = ext === ".png" ? "image/png" : ext === ".webp" ? "image/webp" : ext === ".gif" ? "image/gif" : ext === ".svg" ? "image/svg+xml" : "image/jpeg";
  return `data:${mime};base64,${fs.readFileSync(filePath).toString("base64")}`;
}

function buildHtmlContent(opts, captureMode) {
  const tpl = fs.readFileSync(TEMPLATE_HTML, "utf8");
  const payload = {
    captureMode,
    title: opts.title,
    artist: opts.artist,
    artworkDataUrl: fileToDataUrl(opts.artwork),
    backdropDataUrl: fileToDataUrl(opts.backdropImage),
    prevLyric: opts.prevLyric,
    lyric: opts.lyric,
    nextLyric: opts.nextLyric,
    slides: opts.slides || undefined,
    elapsed: opts.elapsed,
    duration: opts.duration ?? 200,
    playing: opts.playing,
    style: opts.style || undefined,
    layout: opts.layout,
    preset: opts.preset,
    backdrop: opts.backdrop,
    aspect: opts.aspect,
    liquidGlassEnabled: opts.liquidGlassEnabled
  };
  if (opts.startOpacity !== null) payload.startOpacity = opts.startOpacity;
  if (opts.floorOpacity !== null) payload.floorOpacity = opts.floorOpacity;
  if (opts.anchorRatio !== null) payload.anchorRatio = opts.anchorRatio;
  if (opts.featherRatio !== null) payload.featherRatio = opts.featherRatio;
  if (opts.curvePower !== null) payload.curvePower = opts.curvePower;
  if (opts.cardSize !== null) payload.cardSize = opts.cardSize;

  const jsonLiteral = JSON.stringify(payload).replace(/<\/script>/gi, "<\\/script>");
  return tpl.replace(
    /\/\* __INJECTED_CONFIG_START__ \*\/[\s\S]*?\/\* __INJECTED_CONFIG_END__ \*\//,
    `const INJECTED_CONFIG = ${jsonLiteral};`
  );
}

function findChrome(explicitPath) {
  const candidates = [];
  if (explicitPath) candidates.push(explicitPath);
  if (process.env.CHROME_PATH) candidates.push(process.env.CHROME_PATH);
  if (process.env.PUPPETEER_EXECUTABLE_PATH) candidates.push(process.env.PUPPETEER_EXECUTABLE_PATH);

  if (process.platform === "darwin") {
    candidates.push(
      "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",
      "/Applications/Google Chrome Canary.app/Contents/MacOS/Google Chrome Canary",
      "/Applications/Chromium.app/Contents/MacOS/Chromium",
      "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge",
      "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser",
      "/Applications/Arc.app/Contents/MacOS/Arc"
    );
  } else if (process.platform === "win32") {
    const pf = process.env["ProgramFiles"] || "C:\\Program Files";
    const pf86 = process.env["ProgramFiles(x86)"] || "C:\\Program Files (x86)";
    const local = process.env.LOCALAPPDATA || "";
    candidates.push(
      path.join(pf, "Google", "Chrome", "Application", "chrome.exe"),
      path.join(pf86, "Google", "Chrome", "Application", "chrome.exe"),
      path.join(local, "Google", "Chrome", "Application", "chrome.exe"),
      path.join(pf, "Microsoft", "Edge", "Application", "msedge.exe"),
      path.join(pf86, "Microsoft", "Edge", "Application", "msedge.exe"),
      path.join(pf, "BraveSoftware", "Brave-Browser", "Application", "brave.exe")
    );
  } else {
    candidates.push(
      "/usr/bin/google-chrome", "/usr/bin/google-chrome-stable",
      "/usr/bin/chromium", "/usr/bin/chromium-browser",
      "/snap/bin/chromium", "/usr/bin/microsoft-edge"
    );
  }

  for (const p of candidates) {
    if (p && fs.existsSync(p)) return p;
  }

  const bins = process.platform === "win32"
    ? ["chrome.exe", "msedge.exe"]
    : ["google-chrome", "google-chrome-stable", "chromium", "chromium-browser", "microsoft-edge"];
  const finder = process.platform === "win32" ? "where" : "which";
  for (const b of bins) {
    const res = spawnSync(finder, [b], { encoding: "utf8" });
    if (res.status === 0 && res.stdout) {
      const first = res.stdout.trim().split(/\r?\n/)[0];
      if (first && fs.existsSync(first)) return first;
    }
  }
  return null;
}

class MiniCDP {
  constructor(wsUrl) {
    this.wsUrl = wsUrl;
    this.nextId = 1;
    this.pending = new Map();
    this.ws = null;
    this.socket = null;
  }
  async connect() {
    if (typeof globalThis.WebSocket === "function") {
      await new Promise((resolve, reject) => {
        const ws = new globalThis.WebSocket(this.wsUrl);
        this.ws = ws;
        ws.addEventListener("open", () => resolve());
        ws.addEventListener("error", (err) => reject(err));
        ws.addEventListener("message", (ev) => this._onMessage(String(ev.data)));
      });
      return;
    }
    const u = new URL(this.wsUrl);
    const key = crypto.randomBytes(16).toString("base64");
    await new Promise((resolve, reject) => {
      const sock = net.createConnection({ host: u.hostname, port: Number(u.port) }, () => {
        sock.write([
          `GET ${u.pathname}${u.search} HTTP/1.1`,
          `Host: ${u.host}`, "Upgrade: websocket", "Connection: Upgrade",
          `Sec-WebSocket-Key: ${key}`, "Sec-WebSocket-Version: 13", "", ""
        ].join("\r\n"));
      });
      this.socket = sock;
      let buf = Buffer.alloc(0), upgraded = false;
      sock.on("error", reject);
      sock.on("data", (chunk) => {
        buf = Buffer.concat([buf, chunk]);
        if (!upgraded) {
          const idx = buf.indexOf("\r\n\r\n");
          if (idx === -1) return;
          upgraded = true; buf = buf.subarray(idx + 4); resolve();
        }
        while (buf.length >= 2) {
          const b0 = buf[0], b1 = buf[1];
          let len = b1 & 0x7f, off = 2;
          if (len === 126) { if (buf.length < 4) break; len = buf.readUInt16BE(2); off = 4; }
          else if (len === 127) { if (buf.length < 10) break; len = Number(buf.readBigUInt64BE(2)); off = 10; }
          if (buf.length < off + len) break;
          const payload = buf.subarray(off, off + len);
          buf = buf.subarray(off + len);
          if ((b0 & 0x0f) === 1) this._onMessage(payload.toString("utf8"));
        }
      });
    });
  }
  _sendFrame(text) {
    if (this.ws) { this.ws.send(text); return; }
    const payload = Buffer.from(text, "utf8");
    const mask = crypto.randomBytes(4);
    let header;
    if (payload.length < 126) header = Buffer.from([0x81, 0x80 | payload.length]);
    else if (payload.length < 65536) { header = Buffer.alloc(4); header[0] = 0x81; header[1] = 0x80 | 126; header.writeUInt16BE(payload.length, 2); }
    else { header = Buffer.alloc(10); header[0] = 0x81; header[1] = 0x80 | 127; header.writeBigUInt64BE(BigInt(payload.length), 2); }
    const masked = Buffer.alloc(payload.length);
    for (let i = 0; i < payload.length; i++) masked[i] = payload[i] ^ mask[i & 3];
    this.socket.write(Buffer.concat([header, mask, masked]));
  }
  _onMessage(raw) {
    let msg; try { msg = JSON.parse(raw); } catch { return; }
    if (msg.id && this.pending.has(msg.id)) {
      const { resolve, reject } = this.pending.get(msg.id);
      this.pending.delete(msg.id);
      if (msg.error) reject(new Error(msg.error.message || JSON.stringify(msg.error)));
      else resolve(msg.result);
    }
  }
  send(method, params = {}) {
    const id = this.nextId++;
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      this._sendFrame(JSON.stringify({ id, method, params }));
    });
  }
  close() {
    try { if (this.ws) this.ws.close(); } catch {}
    try { if (this.socket) this.socket.destroy(); } catch {}
  }
}

async function renderWebPNG(opts, outPath, fallbackReason = null) {
  const chrome = findChrome(opts.chromePath);
  if (!chrome) {
    throw new Error("Could not find Chrome, Chromium, or Microsoft Edge. Pass --chrome <path> or use --html.");
  }

  const dims = ASPECT_DIMS[opts.aspect] || ASPECT_DIMS["1:1"];
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "liquid-lyrics-cdp-"));
  const tmpHtml = path.join(tmpDir, "render.html");
  fs.writeFileSync(tmpHtml, buildHtmlContent(opts, true), "utf8");

  const chromeArgs = [
    "--headless=new", "--remote-debugging-port=0",
    `--user-data-dir=${path.join(tmpDir, "profile")}`,
    "--no-first-run", "--no-default-browser-check",
    "--disable-background-networking", "--disable-extensions", "--disable-sync",
    "--hide-scrollbars", "--mute-audio", "--force-color-profile=srgb",
    "--enable-webgl", "--ignore-gpu-blocklist", "--enable-unsafe-swiftshader",
    `--window-size=${dims.w},${dims.h}`, "about:blank"
  ];
  if (process.platform === "linux") chromeArgs.push("--no-sandbox", "--disable-dev-shm-usage");

  const proc = spawn(chrome, chromeArgs, { stdio: ["ignore", "pipe", "pipe"] });
  let cdp = null;

  try {
    const browserWsUrl = await new Promise((resolve, reject) => {
      let stderr = "";
      const timer = setTimeout(() => reject(new Error(`Timed out starting Chrome. stderr: ${stderr.slice(-400)}`)), 15000);
      proc.stderr.on("data", (chunk) => {
        stderr += chunk.toString("utf8");
        const m = stderr.match(/DevTools listening on (ws:\/\/[^\s]+)/);
        if (m) { clearTimeout(timer); resolve(m[1]); }
      });
      proc.on("exit", (code) => { clearTimeout(timer); reject(new Error(`Chrome exited early (${code}).`)); });
    });

    const u = new URL(browserWsUrl);
    const listUrl = `http://${u.hostname}:${u.port}/json/list`;
    let pageWs = null;
    for (let attempt = 0; attempt < 20; attempt++) {
      const targets = await (await fetch(listUrl)).json();
      const page = targets.find((t) => t.type === "page" && t.webSocketDebuggerUrl);
      if (page) { pageWs = page.webSocketDebuggerUrl; break; }
      await new Promise((r) => setTimeout(r, 100));
    }
    if (!pageWs) throw new Error("Failed to locate Chrome page target.");

    cdp = new MiniCDP(pageWs);
    await cdp.connect();
    await cdp.send("Page.enable");
    await cdp.send("Runtime.enable");
    await cdp.send("Emulation.setDeviceMetricsOverride", {
      width: dims.w, height: dims.h, deviceScaleFactor: 2, mobile: false
    });
    await cdp.send("Page.navigate", { url: pathToFileURL(tmpHtml).href });

    let readyMeta = null;
    for (let attempt = 0; attempt < 100; attempt++) {
      const ev = await cdp.send("Runtime.evaluate", {
        expression: `window.__LIQUID_READY__?.ok ? JSON.stringify(window.__LIQUID_READY__) : null`,
        returnByValue: true
      });
      if (ev?.result?.value) { readyMeta = JSON.parse(ev.result.value); break; }
      await new Promise((r) => setTimeout(r, 60));
    }
    if (!readyMeta) throw new Error("WebGL2 renderer did not become ready in time.");

    await cdp.send("Runtime.evaluate", {
      expression: `new Promise(r => document.fonts.ready.then(() => requestAnimationFrame(() => requestAnimationFrame(r))))`,
      awaitPromise: true
    });

    const shot = await cdp.send("Page.captureScreenshot", { format: "png", fromSurface: true });
    const absOut = path.resolve(outPath);
    fs.mkdirSync(path.dirname(absOut), { recursive: true });
    fs.writeFileSync(absOut, Buffer.from(shot.data, "base64"));

    const result = {
      ok: true,
      engine: `web-${readyMeta.engine}`,
      out: absOut,
      width: readyMeta.width,
      height: readyMeta.height,
      aspect: readyMeta.aspect,
      layout: readyMeta.layout,
      preset: readyMeta.preset,
      backdrop: readyMeta.backdrop,
      cardWidthPt: readyMeta.cardWidthPt,
      cardHeightPt: readyMeta.cardHeightPt
    };
    if (readyMeta.style) result.style = readyMeta.style;
    if (fallbackReason) result.fallbackReason = fallbackReason;
    return result;
  } finally {
    if (cdp) cdp.close();
    try { proc.kill("SIGTERM"); } catch {}
    setTimeout(() => { try { proc.kill("SIGKILL"); } catch {} }, 400).unref();
    try { fs.rmSync(tmpDir, { recursive: true, force: true }); } catch {}
  }
}

function buildNativeArgs(opts) {
  const args = [];
  if (opts.configPath) args.push("--config", opts.configPath);
  if (opts.mode) args.push("--mode", opts.mode);
  if (opts.out) args.push("--out", opts.out);
  if (opts.title !== null) args.push("--title", opts.title);
  if (opts.artist !== null) args.push("--artist", opts.artist);
  if (opts.artwork) args.push("--artwork", opts.artwork);
  if (opts.prevLyric !== null) args.push("--prev-lyric", opts.prevLyric);
  if (opts.lyric !== null) args.push("--lyric", opts.lyric);
  if (opts.nextLyric !== null) args.push("--next-lyric", opts.nextLyric);
  if (opts.elapsed !== null) args.push("--elapsed", String(opts.elapsed));
  if (opts.duration !== null) args.push("--duration", String(opts.duration));
  args.push("--playing", opts.playing ? "true" : "false");
  if (opts.style) args.push("--style", opts.style);
  if (opts.layout) args.push("--layout", opts.layout);
  if (opts.preset) args.push("--preset", opts.preset);
  if (opts.startOpacity !== null) args.push("--start-opacity", String(opts.startOpacity));
  if (opts.floorOpacity !== null) args.push("--floor-opacity", String(opts.floorOpacity));
  if (opts.anchorRatio !== null) args.push("--anchor-ratio", String(opts.anchorRatio));
  if (opts.featherRatio !== null) args.push("--feather-ratio", String(opts.featherRatio));
  if (opts.curvePower !== null) args.push("--curve-power", String(opts.curvePower));
  if (opts.backdrop) args.push("--backdrop", opts.backdrop);
  if (opts.backdropImage) args.push("--backdrop-image", opts.backdropImage);
  if (opts.aspect) args.push("--aspect", opts.aspect);
  if (opts.cardSize !== null) args.push("--card-size", String(opts.cardSize));
  if (opts.captureDelay !== null) args.push("--capture-delay", String(opts.captureDelay));
  if (!opts.liquidGlassEnabled) args.push("--no-liquid-glass");
  return args;
}

async function main() {
  const opts = parseCli(process.argv);
  await fetchArtworkIfNeeded(opts);
  if (opts.duration === null) opts.duration = 200;

  let htmlResult = null;
  if (opts.html) {
    const absHtml = path.resolve(opts.html);
    fs.mkdirSync(path.dirname(absHtml), { recursive: true });
    fs.writeFileSync(absHtml, buildHtmlContent(opts, false), "utf8");
    htmlResult = absHtml;
    if (!opts.out && opts.mode !== "desktop") {
      console.log(JSON.stringify({
        ok: true, engine: "web-webgl2-html", html: absHtml,
        layout: opts.layout, style: opts.style || undefined,
        aspect: opts.aspect, preset: opts.preset,
        backdrop: opts.backdropImage ? "custom" : opts.backdrop
      }));
      return;
    }
  }

  if (opts.mode === "desktop" && opts.engine !== "web") {
    if (process.platform !== "darwin") {
      console.error(JSON.stringify({
        ok: false,
        error: "Desktop floating widget mode requires macOS. On Windows/Linux, use --html <file.html> or --out <file.png>."
      }));
      process.exit(1);
    }
    const child = spawn(NATIVE_SH, buildNativeArgs(opts), { stdio: "inherit" });
    child.on("exit", (code) => process.exit(code ?? 0));
    return;
  }

  const canTryNative = opts.engine === "native" || (opts.engine === "auto" && isMacOS26Plus() && fs.existsSync(NATIVE_SH));

  if (canTryNative) {
    const res = spawnSync(NATIVE_SH, buildNativeArgs(opts), { encoding: "utf8" });
    if (res.status === 0 && res.stdout.trim()) {
      try {
        const parsed = JSON.parse(res.stdout.trim().split(/\r?\n/).pop());
        parsed.engine = "native-macos26";
        if (htmlResult) parsed.html = htmlResult;
        console.log(JSON.stringify(parsed));
        return;
      } catch {
        process.stdout.write(res.stdout);
        return;
      }
    }
    if (opts.engine === "native") {
      if (res.stderr) process.stderr.write(res.stderr);
      process.exit(res.status || 1);
    }
    const reason = (res.stderr || res.stdout || "native macOS 26 capture unavailable").trim().slice(0, 220);
    const webRes = await renderWebPNG(opts, opts.out, reason);
    if (htmlResult) webRes.html = htmlResult;
    console.log(JSON.stringify(webRes));
    return;
  }

  if (!opts.out) {
    console.error(JSON.stringify({ ok: false, error: "Provide --out <file.png> or --html <file.html>." }));
    process.exit(1);
  }

  const webRes = await renderWebPNG(opts, opts.out);
  if (htmlResult) webRes.html = htmlResult;
  console.log(JSON.stringify(webRes));
}

main().catch((err) => {
  console.error(JSON.stringify({ ok: false, error: err?.message || String(err) }));
  process.exit(1);
});
