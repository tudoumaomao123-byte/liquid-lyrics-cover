import AppKit
import CoreGraphics
import Foundation
import SwiftUI

// MARK: - Presets, Layouts, Backdrops & Style Bundles (Duoasa/Liquid-Glass-Design-Spec)

enum FeatherPreset: String, CaseIterable {
    case translucent = "translucent" // 偏透
    case `default` = "default"       // 默认
    case deep = "deep"               // 偏黑

    var displayName: String {
        switch self {
        case .translucent: return "偏透 (Translucent)"
        case .default: return "默认 (Default)"
        case .deep: return "偏黑 (Deep)"
        }
    }

    var config: FeatherConfig {
        switch self {
        case .translucent:
            return FeatherConfig(startOpacity: 1.0, floorOpacity: 0.18, anchorRatio: 0.06, featherRatio: 0.62, curvePower: 2.0)
        case .default:
            return FeatherConfig(startOpacity: 1.0, floorOpacity: 0.18, anchorRatio: 0.369, featherRatio: 0.486, curvePower: 1.65)
        case .deep:
            return FeatherConfig(startOpacity: 1.0, floorOpacity: 0.18, anchorRatio: 0.70, featherRatio: 0.28, curvePower: 1.40)
        }
    }
}

struct FeatherConfig {
    var startOpacity: Double
    var floorOpacity: Double
    var anchorRatio: Double
    var featherRatio: Double
    var curvePower: Double

    /// Hermite smoothstep + power decay (liquid-glass.md §2.4), smoothly sampled to prevent banding.
    func gradientStops(samples: Int = 36) -> [Gradient.Stop] {
        let start = min(max(startOpacity, 0.0), 1.0)
        let floor = min(max(floorOpacity, 0.0), 0.55)
        let anchor = min(max(anchorRatio, 0.0), 1.0)
        let feather = min(max(featherRatio, 0.0), max(0.0, 1.0 - anchor))
        let power = max(0.2, curvePower)

        var stops: [Gradient.Stop] = [
            .init(color: .black.opacity(start), location: 0.0)
        ]
        if anchor > 0.001 {
            stops.append(.init(color: .black.opacity(start), location: anchor))
        }
        if feather > 0.001 {
            for i in 1...samples {
                let t = Double(i) / Double(samples)
                let smooth = t * t * (3.0 - 2.0 * t)
                let decay = pow(max(0.0, 1.0 - smooth), power)
                let opacity = floor + (start - floor) * decay
                let loc = min(1.0, anchor + feather * t)
                stops.append(.init(color: .black.opacity(opacity), location: loc))
            }
        }
        if anchor + feather < 0.999 {
            stops.append(.init(color: .black.opacity(floor), location: 1.0))
        }
        return stops
    }
}

enum CardLayout: String, CaseIterable {
    case classic = "classic"         // 经典方形苹果音乐卡
    case poster = "poster"           // 竖版全画幅诗意歌词海报
    case vinyl = "vinyl"             // 复古黑胶唱片露出卡
    case cinema = "cinema"           // 宽屏影院横卡
    case minimal = "minimal"         // 极简无控画廊卡
    case splitGlass = "split-glass"  // 上半全出血封面 + 下半液态玻璃

    var displayName: String {
        switch self {
        case .classic: return "经典方形 (Classic)"
        case .poster: return "竖版海报 (Poster)"
        case .vinyl: return "复古黑胶 (Vinyl)"
        case .cinema: return "宽屏影院 (Cinema)"
        case .minimal: return "极简无控 (Minimal)"
        case .splitGlass: return "全画幅封面 (Split Glass)"
        }
    }

    func defaultCardSize(for aspect: AspectRatioPreset, isDesktop: Bool) -> CGSize {
        if isDesktop {
            switch self {
            case .classic:    return CGSize(width: 356, height: 356)
            case .vinyl:      return CGSize(width: 364, height: 364)
            case .minimal:    return CGSize(width: 356, height: 356)
            case .poster:     return CGSize(width: 348, height: 496)
            case .cinema:     return CGSize(width: 484, height: 252)
            case .splitGlass: return CGSize(width: 352, height: 480)
            }
        }
        switch (self, aspect) {
        case (.classic, .square):        return CGSize(width: 356, height: 356)
        case (.classic, .portrait34):    return CGSize(width: 364, height: 364)
        case (.classic, .story916):      return CGSize(width: 332, height: 332)
        case (.classic, .wide169):       return CGSize(width: 316, height: 316)

        case (.vinyl, .square):          return CGSize(width: 364, height: 364)
        case (.vinyl, .portrait34):      return CGSize(width: 368, height: 368)
        case (.vinyl, .story916):        return CGSize(width: 336, height: 336)
        case (.vinyl, .wide169):         return CGSize(width: 320, height: 320)

        case (.minimal, .square):        return CGSize(width: 356, height: 356)
        case (.minimal, .portrait34):    return CGSize(width: 364, height: 436)
        case (.minimal, .story916):      return CGSize(width: 336, height: 456)
        case (.minimal, .wide169):       return CGSize(width: 368, height: 316)

        case (.poster, .square):         return CGSize(width: 328, height: 456)
        case (.poster, .portrait34):     return CGSize(width: 352, height: 504)
        case (.poster, .story916):       return CGSize(width: 332, height: 512)
        case (.poster, .wide169):        return CGSize(width: 286, height: 376)

        case (.cinema, .square):         return CGSize(width: 476, height: 248)
        case (.cinema, .portrait34):     return CGSize(width: 456, height: 242)
        case (.cinema, .story916):       return CGSize(width: 396, height: 226)
        case (.cinema, .wide169):        return CGSize(width: 512, height: 262)

        case (.splitGlass, .square):     return CGSize(width: 340, height: 448)
        case (.splitGlass, .portrait34): return CGSize(width: 358, height: 492)
        case (.splitGlass, .story916):   return CGSize(width: 334, height: 498)
        case (.splitGlass, .wide169):    return CGSize(width: 292, height: 374)
        }
    }
}

enum BackdropPreset: String, CaseIterable {
    case obsidianBeam = "obsidian-beam"
    case albumPrism = "album-prism"
    case crimsonNoir = "crimson-noir"
    case auroraIndigo = "aurora-indigo"
    case emeraldSilk = "emerald-silk"
    case warmAmber = "warm-amber"
    case cyberNeon = "cyber-neon"
    case pearlFrost = "pearl-frost"
    case roseVelvet = "rose-velvet"
    case sunsetVapor = "sunset-vapor"
    case monochromeInk = "monochrome-ink"
    case albumBloom = "album-bloom"
}

enum StylePreset: String, CaseIterable {
    case appleClassic = "apple-classic"
    case afterHours = "after-hours"
    case editorialPoster = "editorial-poster"
    case vinylLounge = "vinyl-lounge"
    case cinemaWide = "cinema-wide"
    case galleryMinimal = "gallery-minimal"
    case coverHero = "cover-hero"
    case cyberPrism = "cyber-prism"
    case velvetBallad = "velvet-ballad"
    case citypopDusk = "citypop-dusk"

    struct Spec {
        let layout: CardLayout
        let backdrop: BackdropPreset
        let feather: FeatherPreset
        let defaultAspect: AspectRatioPreset
    }

    var spec: Spec {
        switch self {
        case .appleClassic:
            return Spec(layout: .classic, backdrop: .obsidianBeam, feather: .default, defaultAspect: .square)
        case .afterHours:
            return Spec(layout: .classic, backdrop: .crimsonNoir, feather: .translucent, defaultAspect: .square)
        case .editorialPoster:
            return Spec(layout: .poster, backdrop: .monochromeInk, feather: .default, defaultAspect: .portrait34)
        case .vinylLounge:
            return Spec(layout: .vinyl, backdrop: .warmAmber, feather: .default, defaultAspect: .square)
        case .cinemaWide:
            return Spec(layout: .cinema, backdrop: .auroraIndigo, feather: .default, defaultAspect: .wide169)
        case .galleryMinimal:
            return Spec(layout: .minimal, backdrop: .pearlFrost, feather: .translucent, defaultAspect: .square)
        case .coverHero:
            return Spec(layout: .splitGlass, backdrop: .albumBloom, feather: .default, defaultAspect: .portrait34)
        case .cyberPrism:
            return Spec(layout: .classic, backdrop: .cyberNeon, feather: .translucent, defaultAspect: .square)
        case .velvetBallad:
            return Spec(layout: .poster, backdrop: .roseVelvet, feather: .default, defaultAspect: .portrait34)
        case .citypopDusk:
            return Spec(layout: .vinyl, backdrop: .sunsetVapor, feather: .translucent, defaultAspect: .square)
        }
    }
}

enum AspectRatioPreset: String {
    case square = "1:1"
    case portrait34 = "3:4"
    case story916 = "9:16"
    case wide169 = "16:9"

    func canvasPoints(maxVisibleHeight: CGFloat) -> CGSize {
        let base: CGSize
        switch self {
        case .square:     base = CGSize(width: 600, height: 600)
        case .portrait34: base = CGSize(width: 540, height: 720)
        case .story916:   base = CGSize(width: 450, height: 800)
        case .wide169:    base = CGSize(width: 800, height: 450)
        }
        let safeH = max(400, maxVisibleHeight - 40)
        if base.height > safeH {
            let ratio = safeH / base.height
            return CGSize(width: floor(base.width * ratio), height: floor(base.height * ratio))
        }
        return base
    }
}

struct LyricSlide: Codable {
    var prev: String?
    var active: String
    var next: String?
    var elapsed: Double?
}

struct CardConfigFile: Codable {
    var title: String?
    var artist: String?
    var artwork: String?
    var prevLyric: String?
    var lyric: String?
    var nextLyric: String?
    var slides: [LyricSlide]?
    var elapsed: Double?
    var duration: Double?
    var playing: Bool?
    var style: String?
    var layout: String?
    var preset: String?
    var startOpacity: Double?
    var floorOpacity: Double?
    var anchorRatio: Double?
    var featherRatio: Double?
    var curvePower: Double?
    var backdrop: String?
    var backdropImage: String?
    var aspect: String?
    var cardSize: Double?
    var mode: String?
    var out: String?
    var liquidGlassEnabled: Bool?
}

struct AppConfig {
    var mode: String = "desktop" // "desktop" or "export"
    var outPath: String? = nil
    var title: String = "Midnight Glass"
    var artist: String = "Nocturne Lab"
    var artworkPath: String? = nil
    var prevLyric: String = "Through quiet neon rain,"
    var lyric: String = "Every beam of light\nbends like crystal"
    var nextLyric: String = ""
    var slides: [LyricSlide] = []
    var elapsed: Double = 53
    var duration: Double = 200
    var playing: Bool = false
    var style: StylePreset? = nil
    var layout: CardLayout = .classic
    var preset: FeatherPreset = .default
    var feather: FeatherConfig = FeatherPreset.default.config
    var backdrop: BackdropPreset = .obsidianBeam
    var backdropImagePath: String? = nil
    var aspect: AspectRatioPreset = .square
    var cardSizeOverride: CGFloat? = nil
    var liquidGlassEnabled: Bool = true
    var captureDelay: Double = 0.65
}

// MARK: - Palette System (12 Curated Worlds + Dynamic Album Extraction)

struct ExtractedPalette {
    let baseTop: Color
    let baseMid: Color
    let baseDeep: Color
    let ribbonGlow: Color
    let ribbonCore: Color
    let ribbonAmbient: Color
    let secondaryGlow: Color?     // Dual-tone accents (cyber-neon, sunset-vapor)
    let secondaryCore: Color?
    let vinylAccent: Color

    init(
        baseTop: Color,
        baseMid: Color,
        baseDeep: Color,
        ribbonGlow: Color,
        ribbonCore: Color,
        ribbonAmbient: Color,
        secondaryGlow: Color? = nil,
        secondaryCore: Color? = nil,
        vinylAccent: Color? = nil
    ) {
        self.baseTop = baseTop
        self.baseMid = baseMid
        self.baseDeep = baseDeep
        self.ribbonGlow = ribbonGlow
        self.ribbonCore = ribbonCore
        self.ribbonAmbient = ribbonAmbient
        self.secondaryGlow = secondaryGlow
        self.secondaryCore = secondaryCore
        self.vinylAccent = vinylAccent ?? ribbonGlow
    }

    static func from(image: NSImage?) -> ExtractedPalette {
        guard let image,
              let tiff = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiff),
              let cgImage = bitmap.cgImage else {
            return .obsidianDefault
        }

        let sampleSize = 28
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        var pixels = [UInt8](repeating: 0, count: sampleSize * sampleSize * 4)
        guard let ctx = CGContext(
            data: &pixels,
            width: sampleSize,
            height: sampleSize,
            bitsPerComponent: 8,
            bytesPerRow: sampleSize * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return .obsidianDefault
        }
        ctx.interpolationQuality = .low
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: sampleSize, height: sampleSize))

        var bestHue: Double = 0.65
        var bestSat: Double = 0.45
        var bestScore: Double = -1

        for i in stride(from: 0, to: pixels.count, by: 4) {
            let r = Double(pixels[i]) / 255.0
            let g = Double(pixels[i + 1]) / 255.0
            let b = Double(pixels[i + 2]) / 255.0
            let maxC = max(r, g, b)
            let minC = min(r, g, b)
            let delta = maxC - minC
            let lum = (maxC + minC) * 0.5
            let sat = delta == 0 ? 0 : delta / (1.0 - abs(2.0 * lum - 1.0))

            if lum > 0.14 && lum < 0.85 && sat > 0.18 {
                let score = sat * (1.0 - abs(lum - 0.52))
                if score > bestScore {
                    bestScore = score
                    var h = 0.0
                    if delta > 0 {
                        if maxC == r {
                            h = ((g - b) / delta).truncatingRemainder(dividingBy: 6.0)
                        } else if maxC == g {
                            h = ((b - r) / delta) + 2.0
                        } else {
                            h = ((r - g) / delta) + 4.0
                        }
                        h /= 6.0
                        if h < 0 { h += 1.0 }
                    }
                    bestHue = h
                    bestSat = min(max(sat, 0.35), 0.85)
                }
            }
        }

        if bestScore < 0.12 {
            return .obsidianDefault
        }

        let secondaryHue = (bestHue + 0.08).truncatingRemainder(dividingBy: 1.0)
        return ExtractedPalette(
            baseTop: Color(hue: bestHue, saturation: bestSat * 0.48, brightness: 0.24),
            baseMid: Color(hue: secondaryHue, saturation: bestSat * 0.54, brightness: 0.13),
            baseDeep: Color(hue: bestHue, saturation: bestSat * 0.58, brightness: 0.06),
            ribbonGlow: Color(hue: bestHue, saturation: min(0.75, bestSat * 0.72), brightness: 0.94),
            ribbonCore: Color(hue: bestHue, saturation: 0.18, brightness: 1.0),
            ribbonAmbient: Color(hue: secondaryHue, saturation: bestSat * 0.65, brightness: 0.55)
        )
    }

    static let obsidianDefault = ExtractedPalette(
        baseTop: Color(red: 0.18, green: 0.19, blue: 0.31),
        baseMid: Color(red: 0.09, green: 0.10, blue: 0.20),
        baseDeep: Color(red: 0.035, green: 0.04, blue: 0.095),
        ribbonGlow: Color(red: 0.64, green: 0.67, blue: 0.98),
        ribbonCore: Color(red: 0.93, green: 0.94, blue: 1.00),
        ribbonAmbient: Color(red: 0.38, green: 0.40, blue: 0.76)
    )

    static let crimsonNoir = ExtractedPalette(
        baseTop: Color(red: 0.24, green: 0.07, blue: 0.11),
        baseMid: Color(red: 0.12, green: 0.035, blue: 0.06),
        baseDeep: Color(red: 0.045, green: 0.015, blue: 0.025),
        ribbonGlow: Color(red: 0.98, green: 0.38, blue: 0.44),
        ribbonCore: Color(red: 1.00, green: 0.88, blue: 0.86),
        ribbonAmbient: Color(red: 0.72, green: 0.18, blue: 0.26)
    )

    static let auroraIndigo = ExtractedPalette(
        baseTop: Color(red: 0.11, green: 0.16, blue: 0.34),
        baseMid: Color(red: 0.06, green: 0.09, blue: 0.22),
        baseDeep: Color(red: 0.025, green: 0.04, blue: 0.11),
        ribbonGlow: Color(red: 0.36, green: 0.68, blue: 0.98),
        ribbonCore: Color(red: 0.86, green: 0.95, blue: 1.00),
        ribbonAmbient: Color(red: 0.38, green: 0.34, blue: 0.92)
    )

    static let emeraldSilk = ExtractedPalette(
        baseTop: Color(red: 0.05, green: 0.21, blue: 0.18),
        baseMid: Color(red: 0.025, green: 0.12, blue: 0.12),
        baseDeep: Color(red: 0.01, green: 0.055, blue: 0.065),
        ribbonGlow: Color(red: 0.28, green: 0.86, blue: 0.62),
        ribbonCore: Color(red: 0.84, green: 1.00, blue: 0.94),
        ribbonAmbient: Color(red: 0.08, green: 0.56, blue: 0.66)
    )

    static let warmAmber = ExtractedPalette(
        baseTop: Color(red: 0.24, green: 0.14, blue: 0.09),
        baseMid: Color(red: 0.13, green: 0.075, blue: 0.05),
        baseDeep: Color(red: 0.05, green: 0.028, blue: 0.02),
        ribbonGlow: Color(red: 0.98, green: 0.68, blue: 0.34),
        ribbonCore: Color(red: 1.00, green: 0.94, blue: 0.84),
        ribbonAmbient: Color(red: 0.76, green: 0.32, blue: 0.18)
    )

    static let cyberNeon = ExtractedPalette(
        baseTop: Color(red: 0.09, green: 0.06, blue: 0.22),
        baseMid: Color(red: 0.05, green: 0.04, blue: 0.13),
        baseDeep: Color(red: 0.02, green: 0.02, blue: 0.06),
        ribbonGlow: Color(red: 0.18, green: 0.90, blue: 1.00),
        ribbonCore: Color(red: 0.88, green: 0.99, blue: 1.00),
        ribbonAmbient: Color(red: 0.95, green: 0.22, blue: 0.64),
        secondaryGlow: Color(red: 1.00, green: 0.24, blue: 0.62),
        secondaryCore: Color(red: 1.00, green: 0.86, blue: 0.95)
    )

    static let pearlFrost = ExtractedPalette(
        baseTop: Color(red: 0.22, green: 0.25, blue: 0.31),
        baseMid: Color(red: 0.12, green: 0.14, blue: 0.19),
        baseDeep: Color(red: 0.055, green: 0.068, blue: 0.095),
        ribbonGlow: Color(red: 0.76, green: 0.86, blue: 0.98),
        ribbonCore: Color(red: 0.98, green: 0.99, blue: 1.00),
        ribbonAmbient: Color(red: 0.52, green: 0.62, blue: 0.78)
    )

    static let roseVelvet = ExtractedPalette(
        baseTop: Color(red: 0.24, green: 0.11, blue: 0.19),
        baseMid: Color(red: 0.13, green: 0.055, blue: 0.11),
        baseDeep: Color(red: 0.05, green: 0.022, blue: 0.048),
        ribbonGlow: Color(red: 0.98, green: 0.64, blue: 0.78),
        ribbonCore: Color(red: 1.00, green: 0.93, blue: 0.95),
        ribbonAmbient: Color(red: 0.74, green: 0.32, blue: 0.54)
    )

    static let sunsetVapor = ExtractedPalette(
        baseTop: Color(red: 0.20, green: 0.11, blue: 0.28),
        baseMid: Color(red: 0.12, green: 0.065, blue: 0.17),
        baseDeep: Color(red: 0.045, green: 0.028, blue: 0.085),
        ribbonGlow: Color(red: 1.00, green: 0.52, blue: 0.34),
        ribbonCore: Color(red: 1.00, green: 0.92, blue: 0.84),
        ribbonAmbient: Color(red: 0.68, green: 0.34, blue: 0.92),
        secondaryGlow: Color(red: 0.74, green: 0.44, blue: 1.00),
        secondaryCore: Color(red: 0.95, green: 0.88, blue: 1.00)
    )

    static let monochromeInk = ExtractedPalette(
        baseTop: Color(red: 0.17, green: 0.17, blue: 0.18),
        baseMid: Color(red: 0.09, green: 0.09, blue: 0.10),
        baseDeep: Color(red: 0.032, green: 0.032, blue: 0.035),
        ribbonGlow: Color(red: 0.76, green: 0.77, blue: 0.79),
        ribbonCore: Color(red: 0.98, green: 0.98, blue: 0.99),
        ribbonAmbient: Color(red: 0.42, green: 0.42, blue: 0.45)
    )
}

// MARK: - Architectural Luminous Backdrop (12 Worlds + Dynamic Card-Aligned Refraction Beams)

struct ArchitecturalBackdropView: View {
    let preset: BackdropPreset
    let customImage: NSImage?
    let albumImage: NSImage?
    let canvasSize: CGSize
    let cardSize: CGSize

    private var palette: ExtractedPalette {
        switch preset {
        case .obsidianBeam:  return .obsidianDefault
        case .albumPrism:    return ExtractedPalette.from(image: albumImage)
        case .albumBloom:    return ExtractedPalette.from(image: albumImage)
        case .crimsonNoir:   return .crimsonNoir
        case .auroraIndigo:  return .auroraIndigo
        case .emeraldSilk:   return .emeraldSilk
        case .warmAmber:     return .warmAmber
        case .cyberNeon:     return .cyberNeon
        case .pearlFrost:    return .pearlFrost
        case .roseVelvet:    return .roseVelvet
        case .sunsetVapor:   return .sunsetVapor
        case .monochromeInk: return .monochromeInk
        }
    }

    var body: some View {
        ZStack {
            if let customImage {
                Image(nsImage: customImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: canvasSize.width, height: canvasSize.height)
                    .clipped()
            } else if preset == .albumBloom {
                albumBloomBackdrop
            } else {
                proceduralArchitecturalWallpaper
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
        .clipped()
    }

    /// Apple Music–inspired saturated bloomed artwork atmosphere + crisp specular caustic ribbons
    /// aligned to the card's lower glass bevel so WindowServer refraction stays vividly dramatic.
    private var albumBloomBackdrop: some View {
        let p = palette
        let w = canvasSize.width
        let h = canvasSize.height
        let diag = hypot(w, h) * 1.45
        let primaryY = cardSize.height * 0.36
        let secondaryY = primaryY + min(w, h) * 0.165

        return ZStack {
            if let albumImage {
                Image(nsImage: albumImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: w * 1.25, height: h * 1.25)
                    .saturation(1.38)
                    .blur(radius: max(w, h) * 0.065)
                    .overlay(
                        LinearGradient(
                            colors: [p.baseDeep.opacity(0.45), p.baseMid.opacity(0.28), p.baseDeep.opacity(0.58)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            } else {
                LinearGradient(colors: [p.baseTop, p.baseMid, p.baseDeep], startPoint: .topLeading, endPoint: .bottomTrailing)
            }

            // Soft crisp specular prism ribbons overlaid delicately so clear glass bends bright light lines
            foldedArchitecturalRibbon(
                width: diag, thickness: max(w, h) * 0.12,
                baseTop: p.baseTop, baseDeep: p.baseDeep,
                ambient: p.ribbonAmbient, glow: p.ribbonGlow, core: p.ribbonCore,
                coreOpacity: 0.78, glowOpacity: 0.56
            )
            .rotationEffect(.degrees(-21.5))
            .offset(x: 0, y: primaryY)
            .blendMode(.screen)

            foldedArchitecturalRibbon(
                width: diag, thickness: max(w, h) * 0.10,
                baseTop: p.baseTop, baseDeep: p.baseDeep,
                ambient: p.ribbonAmbient, glow: p.ribbonGlow, core: p.ribbonCore,
                coreOpacity: 0.62, glowOpacity: 0.44
            )
            .rotationEffect(.degrees(-21.5))
            .offset(x: w * 0.04, y: secondaryY)
            .blendMode(.screen)
        }
    }

    private var proceduralArchitecturalWallpaper: some View {
        let p = palette
        let w = canvasSize.width
        let h = canvasSize.height
        let diag = hypot(w, h) * 1.45
        // Anchor primary refraction ribbon dynamically to the card's bottom clear glass third!
        let primaryY = cardSize.height * 0.36
        let secondaryY = primaryY + min(w, h) * 0.165
        let secGlow = p.secondaryGlow ?? p.ribbonGlow
        let secCore = p.secondaryCore ?? p.ribbonCore

        return ZStack {
            // 1. Deep velvet directional atmosphere
            LinearGradient(
                stops: [
                    .init(color: p.baseTop, location: 0.0),
                    .init(color: p.baseMid, location: 0.48),
                    .init(color: p.baseDeep, location: 1.0)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // 2. Soft ambient glow pools
            RadialGradient(
                colors: [p.ribbonAmbient.opacity(0.34), .clear],
                center: UnitPoint(x: 0.82, y: 0.18),
                startRadius: 10,
                endRadius: max(w, h) * 0.65
            )
            RadialGradient(
                colors: [secGlow.opacity(0.22), .clear],
                center: UnitPoint(x: 0.22, y: 0.85),
                startRadius: 10,
                endRadius: max(w, h) * 0.55
            )

            // 3. Sculptural peripheral curved metallic ring
            Circle()
                .strokeBorder(
                    AngularGradient(
                        stops: [
                            .init(color: p.ribbonGlow.opacity(0.04), location: 0.0),
                            .init(color: p.ribbonCore.opacity(0.88), location: 0.12),
                            .init(color: p.ribbonGlow.opacity(0.42), location: 0.28),
                            .init(color: p.baseDeep.opacity(0.08), location: 0.55),
                            .init(color: p.ribbonGlow.opacity(0.04), location: 1.0)
                        ],
                        center: .center,
                        angle: .degrees(-26)
                    ),
                    lineWidth: max(w, h) * 0.020
                )
                .frame(width: min(w, h) * 0.80, height: min(w, h) * 0.80)
                .blur(radius: 1.0)
                .offset(x: -w * 0.64, y: -h * 0.30)
                .opacity(0.82)

            // 4. Primary architectural folded ribbon slicing directly across the lower clear glass zone
            foldedArchitecturalRibbon(
                width: diag, thickness: max(w, h) * 0.16,
                baseTop: p.baseTop, baseDeep: p.baseDeep,
                ambient: p.ribbonAmbient, glow: p.ribbonGlow, core: p.ribbonCore,
                coreOpacity: 0.98, glowOpacity: 0.78
            )
            .rotationEffect(.degrees(-21.5))
            .offset(x: 0, y: primaryY)

            // 5. Secondary crisp lower metallic crease catching the bottom-right rim bevel
            foldedArchitecturalRibbon(
                width: diag, thickness: max(w, h) * 0.13,
                baseTop: p.baseTop, baseDeep: p.baseDeep,
                ambient: p.ribbonAmbient, glow: secGlow, core: secCore,
                coreOpacity: 0.90, glowOpacity: 0.66
            )
            .rotationEffect(.degrees(-21.5))
            .offset(x: w * 0.05, y: secondaryY)

            // 6. Subtle upper-right counter-sheen plane
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, p.ribbonGlow.opacity(0.11), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: diag, height: max(w, h) * 0.24)
                .rotationEffect(.degrees(-21.5))
                .offset(x: w * 0.08, y: -h * 0.24)
        }
    }

    private func foldedArchitecturalRibbon(
        width: CGFloat,
        thickness: CGFloat,
        baseTop: Color,
        baseDeep: Color,
        ambient: Color,
        glow: Color,
        core: Color,
        coreOpacity: Double,
        glowOpacity: Double
    ) -> some View {
        ZStack {
            Rectangle()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.0),
                            .init(color: baseTop.opacity(0.68), location: 0.22),
                            .init(color: ambient.opacity(0.50), location: 0.42),
                            .init(color: glow.opacity(glowOpacity), location: 0.485),
                            .init(color: core.opacity(coreOpacity), location: 0.50),
                            .init(color: baseDeep.opacity(0.92), location: 0.545),
                            .init(color: baseDeep.opacity(0.55), location: 0.74),
                            .init(color: .clear, location: 1.0)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: thickness)
                .blur(radius: 1.2)

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [.clear, glow.opacity(0.75), core.opacity(coreOpacity), glow.opacity(0.55), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: width, height: 6.5)
                .blur(radius: 1.0)
        }
    }
}

// MARK: - Interactive Playback State

@MainActor
final class LyricsCardModel: ObservableObject {
    @Published var title: String
    @Published var artist: String
    @Published var artwork: NSImage?
    @Published var slides: [LyricSlide]
    @Published var slideIndex: Int = 0
    @Published var elapsed: Double
    @Published var duration: Double
    @Published var isPlaying: Bool
    @Published var layout: CardLayout
    @Published var preset: FeatherPreset
    @Published var feather: FeatherConfig
    @Published var liquidGlassEnabled: Bool

    let albumAccent: Color
    private var timer: Timer?

    init(config: AppConfig, artwork: NSImage?) {
        self.title = config.title
        self.artist = config.artist
        self.artwork = artwork
        self.albumAccent = ExtractedPalette.from(image: artwork).vinylAccent
        if !config.slides.isEmpty {
            self.slides = config.slides
        } else {
            self.slides = [
                LyricSlide(
                    prev: config.prevLyric.isEmpty ? nil : config.prevLyric,
                    active: config.lyric,
                    next: config.nextLyric.isEmpty ? nil : config.nextLyric,
                    elapsed: config.elapsed
                )
            ]
        }
        self.elapsed = max(0, min(config.elapsed, max(1, config.duration)))
        self.duration = max(1, config.duration)
        self.isPlaying = config.playing
        self.layout = config.layout
        self.preset = config.preset
        self.feather = config.feather
        self.liquidGlassEnabled = config.liquidGlassEnabled
    }

    var currentSlide: LyricSlide {
        slides[min(max(slideIndex, 0), max(0, slides.count - 1))]
    }

    var progress: Double {
        min(max(elapsed / max(1, duration), 0), 1)
    }

    func togglePlay() {
        isPlaying.toggle()
        syncTimer()
    }

    func stepSlide(_ delta: Int) {
        if slides.count > 1 {
            slideIndex = (slideIndex + delta + slides.count) % slides.count
            if let slideElapsed = slides[slideIndex].elapsed {
                elapsed = min(max(0, slideElapsed), duration)
            }
        } else {
            elapsed = min(max(0, elapsed + Double(delta) * 15.0), duration)
        }
    }

    func applyPreset(_ newPreset: FeatherPreset) {
        preset = newPreset
        feather = newPreset.config
    }

    func startLiveTimerIfNeeded() {
        syncTimer()
    }

    private func syncTimer() {
        timer?.invalidate()
        timer = nil
        guard isPlaying else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isPlaying else { return }
                self.elapsed += 0.5
                if self.elapsed >= self.duration {
                    self.elapsed = 0
                }
                if self.slides.count > 1 {
                    let indexed = self.slides.enumerated().compactMap { idx, s -> (Int, Double)? in
                        guard let e = s.elapsed else { return nil }
                        return (idx, e)
                    }
                    if !indexed.isEmpty, let activeIdx = indexed.last(where: { $0.1 <= self.elapsed })?.0 {
                        self.slideIndex = activeIdx
                    }
                }
            }
        }
    }
}

// MARK: - Multi-Layout Liquid Glass Card View

struct LiquidLyricsCardView: View {
    @ObservedObject var model: LyricsCardModel
    let cardSize: CGSize
    let interactive: Bool
    var onLayoutChange: ((CardLayout) -> Void)? = nil
    var onRequestClose: (() -> Void)? = nil

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var colorSchemeContrast

    private var scale: CGFloat {
        switch model.layout {
        case .cinema:
            return min(cardSize.width / 480.0, cardSize.height / 250.0)
        case .poster, .splitGlass:
            return min(cardSize.width / 352.0, cardSize.height / 492.0)
        default:
            return min(cardSize.width, cardSize.height) / 356.0
        }
    }

    private var outerRadius: CGFloat { 26.0 * scale }
    private var innerPadding: CGFloat { 16.0 * scale }
    private var concentricRadius: CGFloat { max(0, outerRadius - innerPadding) } // exact 10pt * scale

    private var useNativeGlass: Bool {
        model.liquidGlassEnabled && !reduceTransparency
    }

    private var textShadowColor: Color {
        useNativeGlass ? Color.black.opacity(0.32) : .clear
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: outerRadius, style: .continuous)

        ZStack {
            // Layer 1: Native macOS 26 .glassEffect(.clear) + 4-state fallback
            glassBaseLayer(shape: shape)

            if model.layout == .splitGlass {
                splitGlassBackgroundAndContent(shape: shape)
            } else {
                // Layer 2: Top-black to bottom-clear feathered dark gradient
                LinearGradient(
                    stops: model.feather.gradientStops(samples: 36),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .clipShape(shape)
                .allowsHitTesting(false)

                // Layer 3: Layout-specific content
                Group {
                    switch model.layout {
                    case .classic:    classicContent
                    case .poster:     posterContent
                    case .vinyl:      vinylContent
                    case .cinema:     cinemaContent
                    case .minimal:    minimalContent
                    case .splitGlass: EmptyView()
                    }
                }
            }

            // High-contrast / Reduced-transparency border per liquid-glass.md §3
            if !useNativeGlass {
                shape
                    .strokeBorder(Color.white.opacity(reduceTransparency ? 0.30 : 0.12), lineWidth: 0.5)
                    .allowsHitTesting(false)
            } else if colorSchemeContrast == .increased {
                shape
                    .strokeBorder(Color.white.opacity(0.30), lineWidth: 0.5)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: cardSize.width, height: cardSize.height)
        .clipShape(shape)
        .contextMenu {
            if interactive {
                Menu("排版模式 / Layout") {
                    ForEach(CardLayout.allCases, id: \.self) { l in
                        Button(l.displayName) {
                            model.layout = l
                            onLayoutChange?(l)
                        }
                    }
                }
                Menu("羽化预设 / Feather") {
                    ForEach(FeatherPreset.allCases, id: \.self) { p in
                        Button(p.displayName) { model.applyPreset(p) }
                    }
                }
                Divider()
                Button(model.liquidGlassEnabled ? "切换为实心降级模式" : "开启原生液态玻璃") {
                    model.liquidGlassEnabled.toggle()
                }
                if let onRequestClose {
                    Divider()
                    Button("关闭卡片 (⌘W)") { onRequestClose() }
                }
            }
        }
    }

    @ViewBuilder
    private func glassBaseLayer(shape: RoundedRectangle) -> some View {
        if useNativeGlass {
            if #available(macOS 26.0, *) {
                Color.clear.glassEffect(.clear, in: shape)
            } else {
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(shape.strokeBorder(Color.white.opacity(0.24), lineWidth: 0.5))
            }
        } else {
            shape.fill(Color(white: 0.08).opacity(0.98))
        }
    }

    // MARK: Layout 1 — Classic Square Card
    private var classicContent: some View {
        let artSize = 126.0 * scale
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 16.0 * scale) {
                artworkBox(size: artSize, radius: concentricRadius)
                lyricsBlock(baseSize: 19.5, prevSize: 13.5, nextSize: 13.0, minHeight: artSize)
            }
            trackMetaBlock(titleSize: 18.5, artistSize: 13.5)
                .padding(.top, 13.0 * scale)
            Spacer(minLength: 12.0 * scale)
            progressBarSection(compact: false)
            playbackControlsRow(sideSize: 20.0, centerSize: 28.5)
                .padding(.top, 14.0 * scale)
                .padding(.bottom, 4.0 * scale)
        }
        .padding(innerPadding)
    }

    // MARK: Layout 2 — Editorial Vertical Poster
    private var posterContent: some View {
        let thumb = 54.0 * scale
        return VStack(alignment: .leading, spacing: 0) {
            // Compact Apple Music top header
            HStack(alignment: .center, spacing: 12.0 * scale) {
                artworkBox(size: thumb, radius: concentricRadius)
                VStack(alignment: .leading, spacing: 2.5 * scale) {
                    Text(model.title)
                        .font(.system(size: 16.5 * scale, weight: .bold))
                        .tracking(containsCJK(model.title) ? 0.0 : -0.25 * scale)
                        .foregroundStyle(Color.white.opacity(0.96))
                        .lineLimit(1)
                        .minimumScaleFactor(0.80)
                    Text(model.artist)
                        .font(.system(size: 13.0 * scale, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.62))
                        .lineLimit(1)
                        .minimumScaleFactor(0.84)
                }
                Spacer(minLength: 0)
            }

            Spacer(minLength: 18.0 * scale)

            // Oversized editorial hero lyrics block
            lyricsBlock(baseSize: 25.5, prevSize: 15.5, nextSize: 14.5, minHeight: 0, spacing: 9.0)
                .padding(.horizontal, 4.0 * scale)

            Spacer(minLength: 24.0 * scale)

            // Bottom crystal clear Liquid Glass dock
            progressBarSection(compact: false)
            playbackControlsRow(sideSize: 21.0, centerSize: 30.0)
                .padding(.top, 16.0 * scale)
                .padding(.bottom, 4.0 * scale)
        }
        .padding(innerPadding)
    }

    // MARK: Layout 3 — Vinyl Sleeve & Peeking Record Card
    private var vinylContent: some View {
        let sleeve = 104.0 * scale
        let disc = 96.0 * scale
        let peek = 34.0 * scale

        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 14.0 * scale) {
                // Album sleeve + realistic grooved matte vinyl peeking out right
                ZStack(alignment: .leading) {
                    vinylDiscView(diameter: disc)
                        .offset(x: sleeve - disc + peek)
                    artworkBox(size: sleeve, radius: concentricRadius)
                }
                .frame(width: sleeve + peek, height: sleeve, alignment: .leading)

                VStack(alignment: .leading, spacing: 4.0 * scale) {
                    Text(model.title)
                        .font(.system(size: 18.0 * scale, weight: .bold))
                        .tracking(containsCJK(model.title) ? 0.0 : -0.28 * scale)
                        .foregroundStyle(Color.white.opacity(0.96))
                        .lineLimit(2)
                        .minimumScaleFactor(0.78)
                    Text(model.artist)
                        .font(.system(size: 13.0 * scale, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.62))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: 14.0 * scale)

            // Full-width spacious middle lyrics band
            lyricsBlock(baseSize: 21.0, prevSize: 13.5, nextSize: 13.0, minHeight: 0, spacing: 6.0)
                .padding(.horizontal, 2.0 * scale)

            Spacer(minLength: 14.0 * scale)

            progressBarSection(compact: false)
            playbackControlsRow(sideSize: 20.0, centerSize: 28.0)
                .padding(.top, 12.0 * scale)
                .padding(.bottom, 3.0 * scale)
        }
        .padding(innerPadding)
    }

    // MARK: Layout 4 — Widescreen Cinema Horizontal Card
    private var cinemaContent: some View {
        let artSize = 148.0 * scale
        return HStack(alignment: .top, spacing: 20.0 * scale) {
            VStack(alignment: .leading, spacing: 0) {
                artworkBox(size: artSize, radius: concentricRadius)
                trackMetaBlock(titleSize: 16.5, artistSize: 12.5)
                    .padding(.top, 11.0 * scale)
                Spacer(minLength: 0)
            }
            .frame(width: artSize)

            VStack(alignment: .leading, spacing: 0) {
                lyricsBlock(baseSize: 21.5, prevSize: 13.5, nextSize: 13.0, minHeight: 0, spacing: 6.0)
                    .padding(.top, 4.0 * scale)
                Spacer(minLength: 10.0 * scale)
                progressBarSection(compact: true)
                playbackControlsRow(sideSize: 18.0, centerSize: 25.0)
                    .padding(.top, 9.0 * scale)
                    .padding(.bottom, 2.0 * scale)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(innerPadding)
    }

    // MARK: Layout 5 — Minimalist Gallery Card (Zero Controls)
    private var minimalContent: some View {
        let thumb = 56.0 * scale
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 12.0 * scale) {
                artworkBox(size: thumb, radius: concentricRadius)
                VStack(alignment: .leading, spacing: 2.5 * scale) {
                    Text(model.title)
                        .font(.system(size: 16.0 * scale, weight: .semibold))
                        .tracking(containsCJK(model.title) ? 0.0 : -0.22 * scale)
                        .foregroundStyle(Color.white.opacity(0.95))
                        .lineLimit(1)
                    Text(model.artist)
                        .font(.system(size: 12.8 * scale, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.58))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }

            Spacer(minLength: 18.0 * scale)

            lyricsBlock(baseSize: 24.5, prevSize: 15.0, nextSize: 14.0, minHeight: 0, spacing: 8.5)
                .padding(.horizontal, 4.0 * scale)

            // Leave generous pure refracting Liquid Glass breathing zone along the bottom
            Spacer(minLength: cardSize.height * 0.24)
        }
        .padding(innerPadding + 2.0 * scale)
    }

    // MARK: Layout 6 — Split Glass (Full-Bleed Top Artwork Melting Into Bottom Liquid Glass)
    private func splitGlassBackgroundAndContent(shape: RoundedRectangle) -> some View {
        let heroH = cardSize.height * 0.56
        // Adjust dark feather band so upper artwork stays vivid, mid horizon cradles text cleanly,
        // and lower 32% stays crystal-clear refracting Liquid Glass.
        let floorOp = min(max(model.feather.floorOpacity, 0.0), 0.55)
        let startOp = min(max(model.feather.startOpacity, 0.0), 1.0)

        return ZStack(alignment: .top) {
            // Full-bleed edge-to-edge top artwork softly dissolving into the glass
            Group {
                if let img = model.artwork {
                    Image(nsImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    LinearGradient(
                        colors: [Color(white: 0.22), Color(white: 0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
            }
            .frame(width: cardSize.width, height: heroH)
            .clipped()
            .mask(
                LinearGradient(
                    stops: [
                        .init(color: .white, location: 0.0),
                        .init(color: .white, location: 0.62),
                        .init(color: .white.opacity(0.45), location: 0.82),
                        .init(color: .clear, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .allowsHitTesting(false)

            // Mid-horizon dark velvet feather transitioning cleanly down to clear glass floorOpacity
            LinearGradient(
                stops: [
                    .init(color: .black.opacity(0.0), location: 0.0),
                    .init(color: .black.opacity(0.05), location: 0.28),
                    .init(color: .black.opacity(0.68 * startOp), location: 0.46),
                    .init(color: .black.opacity(0.88 * startOp), location: 0.56),
                    .init(color: .black.opacity(0.48 * startOp), location: 0.70),
                    .init(color: .black.opacity(floorOp), location: 0.86),
                    .init(color: .black.opacity(floorOp), location: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .clipShape(shape)
            .allowsHitTesting(false)

            // Foreground Typography & Controls over the lower half
            VStack(alignment: .leading, spacing: 0) {
                Spacer(minLength: cardSize.height * 0.43)

                VStack(alignment: .leading, spacing: 2.0 * scale) {
                    Text(model.title)
                        .font(.system(size: 16.5 * scale, weight: .bold))
                        .tracking(containsCJK(model.title) ? 0.0 : -0.25 * scale)
                        .foregroundStyle(Color.white.opacity(0.96))
                        .shadow(color: .black.opacity(0.42), radius: 3, y: 1)
                        .lineLimit(1)
                    Text(model.artist)
                        .font(.system(size: 12.5 * scale, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.68))
                        .shadow(color: .black.opacity(0.35), radius: 2, y: 0.5)
                        .lineLimit(1)
                }

                lyricsBlock(baseSize: 20.5, prevSize: 13.0, nextSize: 12.5, minHeight: 0, spacing: 5.0)
                    .padding(.top, 12.0 * scale)

                Spacer(minLength: 14.0 * scale)

                progressBarSection(compact: false)
                playbackControlsRow(sideSize: 20.0, centerSize: 28.0)
                    .padding(.top, 14.0 * scale)
                    .padding(.bottom, 4.0 * scale)
            }
            .padding(innerPadding)
        }
    }

    // MARK: Shared Subviews

    private func artworkBox(size: CGFloat, radius: CGFloat) -> some View {
        let artShape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return Group {
            if let img = model.artwork {
                Image(nsImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                ZStack {
                    LinearGradient(
                        colors: [Color(white: 0.18), Color(white: 0.07)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Circle()
                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                        .frame(width: size * 0.72, height: size * 0.72)
                    Circle()
                        .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                        .frame(width: size * 0.46, height: size * 0.46)
                    Image(systemName: "music.note")
                        .font(.system(size: size * 0.28, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.55))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(artShape)
        .overlay(artShape.strokeBorder(Color.white.opacity(0.14), lineWidth: 0.5))
        .shadow(color: .black.opacity(0.42), radius: 8 * scale, y: 4 * scale)
    }

    private func vinylDiscView(diameter: CGFloat) -> some View {
        ZStack {
            // Matte black vinyl body
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(white: 0.12), Color(white: 0.045), Color(white: 0.08)],
                        center: .center,
                        startRadius: diameter * 0.12,
                        endRadius: diameter * 0.5
                    )
                )
            // Classic vinyl specular bow-tie reflection
            Circle()
                .fill(
                    AngularGradient(
                        stops: [
                            .init(color: .white.opacity(0.00), location: 0.00),
                            .init(color: .white.opacity(0.16), location: 0.11),
                            .init(color: .white.opacity(0.00), location: 0.24),
                            .init(color: .white.opacity(0.00), location: 0.50),
                            .init(color: .white.opacity(0.14), location: 0.61),
                            .init(color: .white.opacity(0.00), location: 0.74),
                            .init(color: .white.opacity(0.00), location: 1.00)
                        ],
                        center: .center,
                        angle: .degrees(-28)
                    )
                )
            // Subtle concentric vinyl micro-grooves
            ForEach([0.92, 0.80, 0.68, 0.56], id: \.self) { ratio in
                Circle()
                    .strokeBorder(Color.white.opacity(0.075), lineWidth: 0.6)
                    .frame(width: diameter * ratio, height: diameter * ratio)
            }
            // Center label tinted from album accent + spindle hole
            Circle()
                .fill(model.albumAccent.opacity(0.85))
                .frame(width: diameter * 0.34, height: diameter * 0.34)
                .overlay(Circle().strokeBorder(Color.white.opacity(0.20), lineWidth: 0.5))
            Circle()
                .fill(Color.black.opacity(0.90))
                .frame(width: diameter * 0.09, height: diameter * 0.09)
            // Outer rim catchlight
            Circle()
                .strokeBorder(Color.white.opacity(0.18), lineWidth: 0.6)
        }
        .frame(width: diameter, height: diameter)
        .shadow(color: .black.opacity(0.55), radius: 8 * scale, x: 3 * scale, y: 2 * scale)
    }

    private func trackMetaBlock(titleSize: CGFloat, artistSize: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2.5 * scale) {
            Text(model.title)
                .font(.system(size: titleSize * scale, weight: .bold))
                .tracking(containsCJK(model.title) ? 0.0 : -0.32 * scale)
                .foregroundStyle(Color.white.opacity(0.96))
                .lineLimit(1)
                .minimumScaleFactor(0.76)
                .allowsTightening(true)

            Text(model.artist)
                .font(.system(size: artistSize * scale, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.62))
                .lineLimit(1)
                .minimumScaleFactor(0.82)
                .allowsTightening(true)
        }
    }

    private func lyricsBlock(
        baseSize: CGFloat,
        prevSize: CGFloat,
        nextSize: CGFloat,
        minHeight: CGFloat,
        spacing: CGFloat = 5.5
    ) -> some View {
        let slide = model.currentSlide
        let activeText = slide.active
        let activeFontSize = adaptiveLyricFontSize(for: activeText, base: baseSize) * scale
        let isCJK = containsCJK(activeText)

        return VStack(alignment: .leading, spacing: spacing * scale) {
            if let prev = slide.prev, !prev.isEmpty {
                Text(prev)
                    .font(.system(size: prevSize * scale, weight: .medium))
                    .tracking(containsCJK(prev) ? 0.1 * scale : -0.1 * scale)
                    .lineSpacing(2.0 * scale)
                    .foregroundStyle(Color.white.opacity(0.54))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Text(activeText)
                .font(.system(size: activeFontSize, weight: .bold))
                .tracking(isCJK ? 0.15 * scale : -0.35 * scale)
                .lineSpacing((isCJK ? 4.2 : 3.0) * scale)
                .foregroundStyle(Color.white.opacity(0.98))
                .shadow(color: .white.opacity(0.11), radius: 5 * scale, y: 0)
                .shadow(color: textShadowColor, radius: 2, y: 0.5)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            if let next = slide.next, !next.isEmpty {
                Text(next)
                    .font(.system(size: nextSize * scale, weight: .medium))
                    .tracking(containsCJK(next) ? 0.1 * scale : -0.1 * scale)
                    .lineSpacing(2.0 * scale)
                    .foregroundStyle(Color.white.opacity(0.36))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, minHeight: minHeight, alignment: .leading)
        .offset(y: minHeight > 0 ? -1.5 * scale : 0)
    }

    private func progressBarSection(compact: Bool) -> some View {
        VStack(spacing: (compact ? 4.5 : 6.5) * scale) {
            GeometryReader { geo in
                let trackH = (compact ? 4.5 : 5.0) * scale
                let fillW = max(trackH, geo.size.width * model.progress)
                ZStack(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(0.24))
                        .frame(height: trackH)
                        .shadow(color: textShadowColor.opacity(0.75), radius: 1.5, y: 0.5)

                    Capsule(style: .continuous)
                        .fill(Color.white.opacity(0.90))
                        .frame(width: fillW, height: trackH)
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard interactive else { return }
                            let ratio = min(max(0, value.location.x / max(1, geo.size.width)), 1)
                            model.elapsed = ratio * model.duration
                        }
                )
            }
            .frame(height: (compact ? 11.0 : 14.0) * scale)

            HStack {
                Text(formatTime(model.elapsed))
                Spacer()
                Text("-\(formatTime(max(0, model.duration - model.elapsed)))")
            }
            .font(.system(size: (compact ? 10.5 : 11.0) * scale, weight: .medium).monospacedDigit())
            .foregroundStyle(Color.white.opacity(0.68))
            .shadow(color: textShadowColor, radius: 2, y: 0.5)
        }
    }

    private func playbackControlsRow(sideSize: CGFloat, centerSize: CGFloat) -> some View {
        HStack(spacing: 0) {
            PlaybackSymbolButton(
                systemName: "backward.fill",
                size: sideSize * scale,
                interactive: interactive,
                reduceMotion: reduceMotion,
                shadowColor: textShadowColor
            ) { model.stepSlide(-1) }
            .frame(maxWidth: .infinity)

            PlaybackSymbolButton(
                systemName: model.isPlaying ? "pause.fill" : "play.fill",
                size: centerSize * scale,
                interactive: interactive,
                reduceMotion: reduceMotion,
                shadowColor: textShadowColor
            ) { model.togglePlay() }
            .frame(maxWidth: .infinity)

            PlaybackSymbolButton(
                systemName: "forward.fill",
                size: sideSize * scale,
                interactive: interactive,
                reduceMotion: reduceMotion,
                shadowColor: textShadowColor
            ) { model.stepSlide(1) }
            .frame(maxWidth: .infinity)
        }
    }

    private func adaptiveLyricFontSize(for text: String, base: CGFloat) -> CGFloat {
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false)
        let maxLineWeight = lines.map { weightedLength(String($0)) }.max() ?? 0
        let totalWeight = weightedLength(text.replacingOccurrences(of: "\n", with: ""))
        if lines.count >= 4 || totalWeight > 48 || maxLineWeight > 23 {
            return max(14.5, base * 0.78)
        } else if lines.count == 3 || totalWeight > 32 || maxLineWeight > 17 {
            return max(16.0, base * 0.89)
        } else {
            return base
        }
    }

    private func weightedLength(_ s: String) -> Double {
        var total = 0.0
        for scalar in s.unicodeScalars {
            if (0x4E00...0x9FFF).contains(scalar.value)
                || (0x3040...0x30FF).contains(scalar.value)
                || (0xAC00...0xD7AF).contains(scalar.value) {
                total += 1.65
            } else {
                total += 1.0
            }
        }
        return total
    }

    private func containsCJK(_ s: String) -> Bool {
        s.unicodeScalars.contains {
            (0x4E00...0x9FFF).contains($0.value)
                || (0x3040...0x30FF).contains($0.value)
                || (0xAC00...0xD7AF).contains($0.value)
        }
    }

    private func formatTime(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

private struct PlaybackSymbolButton: View {
    let systemName: String
    let size: CGFloat
    let interactive: Bool
    let reduceMotion: Bool
    let shadowColor: Color
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: {
            if interactive { action() }
        }) {
            Image(systemName: systemName)
                .font(.system(size: size, weight: .semibold))
                .foregroundStyle(Color.white.opacity(isHovered ? 1.0 : 0.94))
                .shadow(color: shadowColor, radius: 2, y: 0.5)
                .frame(minWidth: 40, minHeight: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(LiquidIconButtonStyle(reduceMotion: reduceMotion, isHovered: isHovered))
        .onHover { hovering in
            guard interactive else { return }
            if reduceMotion {
                isHovered = hovering
            } else {
                withAnimation(.easeOut(duration: 0.12)) { isHovered = hovering }
            }
        }
    }
}

private struct LiquidIconButtonStyle: ButtonStyle {
    let reduceMotion: Bool
    let isHovered: Bool

    func makeBody(configuration: Configuration) -> some View {
        let scale: CGFloat = reduceMotion ? 1.0 : (configuration.isPressed ? 0.96 : (isHovered ? 1.04 : 1.0))
        configuration.label
            .scaleEffect(scale)
            .opacity(configuration.isPressed ? 0.80 : 1.0)
            .animation(reduceMotion ? nil : .easeOut(duration: configuration.isPressed ? 0.08 : 0.12), value: configuration.isPressed)
    }
}

// MARK: - AppKit Transparent Keyable Window

final class TransparentGlassWindow: NSWindow {
    var onCloseShortcut: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    override func keyDown(with event: NSEvent) {
        if event.keyCode == 53 || (event.modifierFlags.contains(.command) && event.charactersIgnoringModifiers?.lowercased() == "w") {
            onCloseShortcut?()
            return
        }
        super.keyDown(with: event)
    }
}

// MARK: - Application Delegate

@MainActor
final class LiquidLyricsAppDelegate: NSObject, NSApplicationDelegate {
    let config: AppConfig
    var backdropWindow: NSWindow?
    var cardWindow: TransparentGlassWindow?
    var model: LyricsCardModel!

    init(config: AppConfig) {
        self.config = config
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        let artworkImg = config.artworkPath.flatMap { NSImage(contentsOfFile: $0) }
        let customBackdropImg = config.backdropImagePath.flatMap { NSImage(contentsOfFile: $0) }
        model = LyricsCardModel(config: config, artwork: artworkImg)

        if config.mode == "export" {
            runDualWindowExport(artworkImg: artworkImg, customBackdropImg: customBackdropImg)
        } else {
            runDesktopLiveWidget()
        }
    }

    private func computeCardSize(for layout: CardLayout, canvas: CGSize?, isDesktop: Bool) -> CGSize {
        var base = layout.defaultCardSize(for: config.aspect, isDesktop: isDesktop)
        if let ov = config.cardSizeOverride, ov > 120 {
            let ratio = base.height / max(1, base.width)
            base = CGSize(width: ov, height: (ov * ratio).rounded())
        }
        if let canvas {
            let maxW = canvas.width * 0.86
            let maxH = canvas.height * 0.84
            let fit = min(1.0, min(maxW / base.width, maxH / base.height))
            base = CGSize(width: floor(base.width * fit), height: floor(base.height * fit))
        }
        return base
    }

    private func runDesktopLiveWidget() {
        let initialSize = computeCardSize(for: model.layout, canvas: nil, isDesktop: true)
        let screen = NSScreen.main ?? NSScreen.screens.first!
        let visible = screen.visibleFrame
        let origin = NSPoint(
            x: visible.midX - initialSize.width / 2,
            y: visible.midY - initialSize.height / 2
        )

        let win = TransparentGlassWindow(
            contentRect: NSRect(origin: origin, size: initialSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.isMovableByWindowBackground = true
        win.level = .floating
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        win.onCloseShortcut = { NSApp.terminate(nil) }

        func installContent(size: CGSize) {
            let rootView = LiquidLyricsCardView(
                model: model,
                cardSize: size,
                interactive: true,
                onLayoutChange: { [weak self, weak win] newLayout in
                    guard let self, let win else { return }
                    let newSize = self.computeCardSize(for: newLayout, canvas: nil, isDesktop: true)
                    let center = NSPoint(x: win.frame.midX, y: win.frame.midY)
                    let newRect = NSRect(
                        x: floor(center.x - newSize.width / 2),
                        y: floor(center.y - newSize.height / 2),
                        width: newSize.width,
                        height: newSize.height
                    )
                    win.setFrame(newRect, display: true, animate: false)
                    installContent(size: newSize)
                },
                onRequestClose: { NSApp.terminate(nil) }
            )
            .environment(\.colorScheme, .dark)
            win.contentViewController = NSHostingController(rootView: rootView)
        }

        installContent(size: initialSize)
        self.cardWindow = win

        model.startLiveTimerIfNeeded()
        win.makeKeyAndOrderFront(nil)
        NSRunningApplication.current.activate(options: [.activateAllWindows])
        NSApp.activate(ignoringOtherApps: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { [weak win] in
            NSRunningApplication.current.activate(options: [.activateAllWindows])
            NSApp.activate(ignoringOtherApps: true)
            win?.makeKeyAndOrderFront(nil)
        }
    }

    private func runDualWindowExport(artworkImg: NSImage?, customBackdropImg: NSImage?) {
        guard let outPath = config.outPath else {
            fputs("{\"ok\":false,\"error\":\"Missing --out path in export mode\"}\n", stderr)
            NSApp.terminate(nil)
            return
        }

        let targetScreen = NSScreen.main ?? NSScreen.screens.first!
        let primaryScreen = NSScreen.screens.first!
        let visible = targetScreen.visibleFrame

        let canvasSize = config.aspect.canvasPoints(maxVisibleHeight: visible.height)
        let cardSize = computeCardSize(for: config.layout, canvas: canvasSize, isDesktop: false)

        let bgOrigin = NSPoint(
            x: floor(visible.midX - canvasSize.width / 2),
            y: floor(visible.midY - canvasSize.height / 2)
        )
        let bgRect = NSRect(origin: bgOrigin, size: canvasSize)

        let bgWin = NSWindow(
            contentRect: bgRect,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        bgWin.isOpaque = true
        bgWin.backgroundColor = .black
        bgWin.hasShadow = false
        bgWin.level = .floating
        bgWin.contentViewController = NSHostingController(
            rootView: ArchitecturalBackdropView(
                preset: config.backdrop,
                customImage: customBackdropImg,
                albumImage: artworkImg,
                canvasSize: canvasSize,
                cardSize: cardSize
            )
            .environment(\.colorScheme, .dark)
        )
        self.backdropWindow = bgWin

        let cardRect = NSRect(
            x: floor(bgRect.midX - cardSize.width / 2),
            y: floor(bgRect.midY - cardSize.height / 2),
            width: cardSize.width,
            height: cardSize.height
        )
        let cardWin = TransparentGlassWindow(
            contentRect: cardRect,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        cardWin.isOpaque = false
        cardWin.backgroundColor = .clear
        cardWin.hasShadow = false
        cardWin.level = .statusBar
        cardWin.contentViewController = NSHostingController(
            rootView: LiquidLyricsCardView(
                model: model,
                cardSize: cardSize,
                interactive: false
            )
            .environment(\.colorScheme, .dark)
        )
        self.cardWindow = cardWin

        bgWin.orderFront(nil)
        cardWin.makeKeyAndOrderFront(nil)
        NSRunningApplication.current.activate(options: [.activateAllWindows])
        NSApp.activate(ignoringOtherApps: true)

        let outURL = URL(fileURLWithPath: outPath)
        try? FileManager.default.createDirectory(at: outURL.deletingLastPathComponent(), withIntermediateDirectories: true)

        let deadline = Date().addingTimeInterval(2.5)
        func waitForActiveGlassAndCapture(attempt: Int) {
            if !NSApp.isActive || !cardWin.isKeyWindow {
                NSRunningApplication.current.activate(options: [.activateAllWindows])
                NSApp.activate(ignoringOtherApps: true)
                cardWin.makeKeyAndOrderFront(nil)
                if Date() < deadline {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                        waitForActiveGlassAndCapture(attempt: attempt + 1)
                    }
                    return
                }
            }

            let settleDelay = max(0.35, self.config.captureDelay - 0.25)
            DispatchQueue.main.asyncAfter(deadline: .now() + settleDelay) {
                let primaryTop = primaryScreen.frame.origin.y + primaryScreen.frame.size.height
                let cgX = Int(bgWin.frame.origin.x.rounded())
                let cgY = Int((primaryTop - (bgWin.frame.origin.y + bgWin.frame.size.height)).rounded())
                let cgW = Int(bgWin.frame.size.width.rounded())
                let cgH = Int(bgWin.frame.size.height.rounded())
                let rectArg = "\(cgX),\(cgY),\(cgW),\(cgH)"

                let proc = Process()
                proc.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
                proc.arguments = ["-R", rectArg, "-x", outPath]
                do {
                    try proc.run()
                    proc.waitUntilExit()
                } catch {
                    fputs("{\"ok\":false,\"error\":\"Failed to run screencapture: \(error.localizedDescription)\"}\n", stderr)
                    exit(1)
                }

                guard proc.terminationStatus == 0, FileManager.default.fileExists(atPath: outPath) else {
                    fputs("{\"ok\":false,\"error\":\"screencapture exited with status \(proc.terminationStatus).\"}\n", stderr)
                    exit(2)
                }

                var pxW = cgW * 2
                var pxH = cgH * 2
                if let rep = NSBitmapImageRep(data: (try? Data(contentsOf: outURL)) ?? Data()) {
                    pxW = rep.pixelsWide
                    pxH = rep.pixelsHigh
                }

                var meta: [String: Any] = [
                    "ok": true,
                    "out": outURL.path,
                    "width": pxW,
                    "height": pxH,
                    "aspect": self.config.aspect.rawValue,
                    "layout": self.config.layout.rawValue,
                    "preset": self.config.preset.rawValue,
                    "backdrop": self.config.backdropImagePath != nil ? "custom" : self.config.backdrop.rawValue,
                    "cardWidthPt": Int(cardSize.width),
                    "cardHeightPt": Int(cardSize.height),
                    "activeGlass": NSApp.isActive && cardWin.isKeyWindow
                ]
                if let st = self.config.style { meta["style"] = st.rawValue }
                if let data = try? JSONSerialization.data(withJSONObject: meta),
                   let jsonStr = String(data: data, encoding: .utf8) {
                    print(jsonStr)
                    fflush(stdout)
                }
                NSApp.terminate(nil)
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            waitForActiveGlassAndCapture(attempt: 0)
        }
    }
}

// MARK: - CLI Argument Parsing (Style Bundle First, Explicit Overrides Always Win)

func decodeEscapes(_ raw: String) -> String {
    raw.replacingOccurrences(of: "\\n", with: "\n")
}

func parseConfig(args: [String]) -> AppConfig {
    var cfg = AppConfig()
    var i = 1
    var overrides: [String: String] = [:]
    var boolFlags: Set<String> = []

    while i < args.count {
        let arg = args[i]
        if arg == "--no-liquid-glass" {
            boolFlags.insert(arg)
            i += 1
        } else if arg.hasPrefix("--"), i + 1 < args.count {
            overrides[arg] = args[i + 1]
            i += 2
        } else {
            i += 1
        }
    }

    var fileCfg: CardConfigFile? = nil
    if let jsonPath = overrides["--config"],
       let data = try? Data(contentsOf: URL(fileURLWithPath: jsonPath)) {
        fileCfg = try? JSONDecoder().decode(CardConfigFile.self, from: data)
    }

    // 1. Apply Style Bundle first (CLI --style wins over JSON style)
    let styleName = overrides["--style"] ?? fileCfg?.style
    if let styleName, let st = StylePreset(rawValue: styleName) {
        cfg.style = st
        cfg.layout = st.spec.layout
        cfg.backdrop = st.spec.backdrop
        cfg.preset = st.spec.feather
        cfg.feather = st.spec.feather.config
        cfg.aspect = st.spec.defaultAspect
    }

    // 2. Apply JSON config fields
    if let f = fileCfg {
        if let v = f.mode { cfg.mode = v }
        if let v = f.out { cfg.outPath = v }
        if let v = f.title { cfg.title = v }
        if let v = f.artist { cfg.artist = v }
        if let v = f.artwork { cfg.artworkPath = v }
        if let v = f.prevLyric { cfg.prevLyric = decodeEscapes(v) }
        if let v = f.lyric { cfg.lyric = decodeEscapes(v) }
        if let v = f.nextLyric { cfg.nextLyric = decodeEscapes(v) }
        if let v = f.slides { cfg.slides = v }
        if let v = f.elapsed { cfg.elapsed = v }
        if let v = f.duration { cfg.duration = v }
        if let v = f.playing { cfg.playing = v }
        if let v = f.layout, let l = CardLayout(rawValue: v) { cfg.layout = l }
        if let v = f.preset, let p = FeatherPreset(rawValue: v) {
            cfg.preset = p
            cfg.feather = p.config
        }
        if let v = f.startOpacity { cfg.feather.startOpacity = v }
        if let v = f.floorOpacity { cfg.feather.floorOpacity = v }
        if let v = f.anchorRatio { cfg.feather.anchorRatio = v }
        if let v = f.featherRatio { cfg.feather.featherRatio = v }
        if let v = f.curvePower { cfg.feather.curvePower = v }
        if let v = f.backdrop, let b = BackdropPreset(rawValue: v) { cfg.backdrop = b }
        if let v = f.backdropImage { cfg.backdropImagePath = v }
        if let v = f.aspect, let a = AspectRatioPreset(rawValue: v) { cfg.aspect = a }
        if let v = f.cardSize { cfg.cardSizeOverride = CGFloat(v) }
        if let v = f.liquidGlassEnabled { cfg.liquidGlassEnabled = v }
    }

    // 3. Apply explicit CLI overrides
    if let v = overrides["--out"] {
        cfg.outPath = v
        if overrides["--mode"] == nil { cfg.mode = "export" }
    }
    if let v = overrides["--mode"] { cfg.mode = v }
    if let v = overrides["--title"] { cfg.title = v }
    if let v = overrides["--artist"] { cfg.artist = v }
    if let v = overrides["--artwork"] { cfg.artworkPath = v }
    if let v = overrides["--prev-lyric"] { cfg.prevLyric = decodeEscapes(v) }
    if let v = overrides["--lyric"] { cfg.lyric = decodeEscapes(v) }
    if let v = overrides["--next-lyric"] { cfg.nextLyric = decodeEscapes(v) }
    if let v = overrides["--elapsed"], let d = Double(v) { cfg.elapsed = d }
    if let v = overrides["--duration"], let d = Double(v) { cfg.duration = d }
    if let v = overrides["--playing"] { cfg.playing = (v.lowercased() == "true" || v == "1") }
    if let v = overrides["--layout"], let l = CardLayout(rawValue: v) { cfg.layout = l }
    if let v = overrides["--preset"], let p = FeatherPreset(rawValue: v) {
        cfg.preset = p
        cfg.feather = p.config
    }
    if let v = overrides["--start-opacity"], let d = Double(v) { cfg.feather.startOpacity = d }
    if let v = overrides["--floor-opacity"], let d = Double(v) { cfg.feather.floorOpacity = d }
    if let v = overrides["--anchor-ratio"], let d = Double(v) { cfg.feather.anchorRatio = d }
    if let v = overrides["--feather-ratio"], let d = Double(v) { cfg.feather.featherRatio = d }
    if let v = overrides["--curve-power"], let d = Double(v) { cfg.feather.curvePower = d }
    if let v = overrides["--backdrop"], let b = BackdropPreset(rawValue: v) { cfg.backdrop = b }
    if let v = overrides["--backdrop-image"] { cfg.backdropImagePath = v }
    if let v = overrides["--aspect"], let a = AspectRatioPreset(rawValue: v) { cfg.aspect = a }
    if let v = overrides["--card-size"], let d = Double(v) { cfg.cardSizeOverride = CGFloat(d) }
    if let v = overrides["--capture-delay"], let d = Double(v) { cfg.captureDelay = max(0.2, d) }
    if boolFlags.contains("--no-liquid-glass") { cfg.liquidGlassEnabled = false }

    return cfg
}

// MARK: - Entry Point

let appConfig = parseConfig(args: CommandLine.arguments)
MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.regular)
    let delegate = LiquidLyricsAppDelegate(config: appConfig)
    app.delegate = delegate
    app.run()
}
