#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation

// Renders upgraded Light, Dark, and Tinted 1024x1024 opaque PNG app icons for CountCraft
// (2x2 precision mental-math tiles: + cobalt, × slate, lightning amber, ✓ emerald).

struct Palette {
    let bgTop: NSColor
    let bgBottom: NSColor
    let grid: NSColor
    let plusTileTop: NSColor
    let plusTileBot: NSColor
    let multTileTop: NSColor
    let multTileBot: NSColor
    let boltTileTop: NSColor
    let boltTileBot: NSColor
    let checkTileTop: NSColor
    let checkTileBot: NSColor
    let glyphLight: NSColor
    let glyphCheck: NSColor
    let shadow: NSColor
}

func hex(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> NSColor {
    NSColor(srgbRed: r / 255.0, green: g / 255.0, blue: b / 255.0, alpha: a)
}

let lightPalette = Palette(
    bgTop: hex(248, 250, 253),
    bgBottom: hex(232, 238, 247),
    grid: hex(156, 172, 198, 0.22),
    plusTileTop: hex(58, 138, 255),
    plusTileBot: hex(32, 102, 232),
    multTileTop: hex(44, 54, 70),
    multTileBot: hex(24, 30, 42),
    boltTileTop: hex(255, 176, 36),
    boltTileBot: hex(235, 128, 14),
    checkTileTop: hex(44, 206, 122),
    checkTileBot: hex(22, 168, 92),
    glyphLight: hex(255, 255, 255),
    glyphCheck: hex(255, 255, 255),
    shadow: hex(20, 32, 54, 0.18)
)

let darkPalette = Palette(
    bgTop: hex(22, 27, 38),
    bgBottom: hex(12, 15, 22),
    grid: hex(86, 104, 134, 0.18),
    plusTileTop: hex(68, 148, 255),
    plusTileBot: hex(38, 108, 235),
    multTileTop: hex(62, 74, 96),
    multTileBot: hex(38, 46, 62),
    boltTileTop: hex(255, 186, 52),
    boltTileBot: hex(236, 134, 20),
    checkTileTop: hex(52, 218, 132),
    checkTileBot: hex(26, 176, 98),
    glyphLight: hex(255, 255, 255),
    glyphCheck: hex(255, 255, 255),
    shadow: hex(0, 0, 0, 0.48)
)

let tintedPalette = Palette(
    bgTop: hex(34, 34, 36),
    bgBottom: hex(16, 16, 18),
    grid: hex(255, 255, 255, 0.08),
    plusTileTop: hex(255, 255, 255, 0.30),
    plusTileBot: hex(255, 255, 255, 0.22),
    multTileTop: hex(255, 255, 255, 0.20),
    multTileBot: hex(255, 255, 255, 0.14),
    boltTileTop: hex(255, 255, 255, 0.26),
    boltTileBot: hex(255, 255, 255, 0.18),
    checkTileTop: hex(255, 255, 255, 0.88),
    checkTileBot: hex(255, 255, 255, 0.72),
    glyphLight: hex(255, 255, 255),
    glyphCheck: hex(20, 20, 22),
    shadow: hex(0, 0, 0, 0.30)
)

func drawTile(ctx: CGContext, cs: CGColorSpace, rect: CGRect, top: NSColor, bot: NSColor, shadow: NSColor) {
    let path = CGPath(roundedRect: rect, cornerWidth: 80, cornerHeight: 80, transform: nil)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 28, color: shadow.cgColor)
    ctx.addPath(path)
    ctx.setFillColor(bot.cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    if let grad = CGGradient(colorsSpace: cs, colors: [top.cgColor, bot.cgColor] as CFArray, locations: [0, 1]) {
        ctx.drawLinearGradient(grad, start: CGPoint(x: rect.midX, y: rect.maxY), end: CGPoint(x: rect.midX, y: rect.minY), options: [])
    }
    // Crisp top bevel rim highlight
    let inner = CGPath(roundedRect: rect.insetBy(dx: 3, dy: 3), cornerWidth: 77, cornerHeight: 77, transform: nil)
    ctx.addPath(inner)
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.24).cgColor)
    ctx.setLineWidth(6)
    ctx.strokePath()
    ctx.restoreGState()
}

func renderIcon(palette: Palette, outputURL: URL) throws {
    let size = 1024
    let cs = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: cs,
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
    )!

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    if let grad = CGGradient(colorsSpace: cs, colors: [palette.bgTop.cgColor, palette.bgBottom.cgColor] as CFArray, locations: [0, 1]) {
        ctx.drawLinearGradient(grad, start: CGPoint(x: 512, y: 1024), end: CGPoint(x: 512, y: 0), options: [])
    }

    // Subtle precision grid
    ctx.saveGState()
    ctx.setStrokeColor(palette.grid.cgColor)
    ctx.setLineWidth(2)
    var p: CGFloat = 64
    while p < 1024 {
        ctx.move(to: CGPoint(x: p, y: 0)); ctx.addLine(to: CGPoint(x: p, y: 1024))
        ctx.move(to: CGPoint(x: 0, y: p)); ctx.addLine(to: CGPoint(x: 1024, y: p))
        p += 112
    }
    ctx.strokePath()
    ctx.restoreGState()

    let tileSize: CGFloat = 358
    let gap: CGFloat = 52
    let margin = (1024 - tileSize * 2 - gap) * 0.5

    // CoreGraphics Y goes upward: top row has higher Y
    let topY = margin + tileSize + gap
    let botY = margin
    let leftX = margin
    let rightX = margin + tileSize + gap

    let tl = CGRect(x: leftX, y: topY, width: tileSize, height: tileSize)
    let tr = CGRect(x: rightX, y: topY, width: tileSize, height: tileSize)
    let bl = CGRect(x: leftX, y: botY, width: tileSize, height: tileSize)
    let br = CGRect(x: rightX, y: botY, width: tileSize, height: tileSize)

    drawTile(ctx: ctx, cs: cs, rect: tl, top: palette.plusTileTop, bot: palette.plusTileBot, shadow: palette.shadow)
    drawTile(ctx: ctx, cs: cs, rect: tr, top: palette.multTileTop, bot: palette.multTileBot, shadow: palette.shadow)
    drawTile(ctx: ctx, cs: cs, rect: bl, top: palette.boltTileTop, bot: palette.boltTileBot, shadow: palette.shadow)
    drawTile(ctx: ctx, cs: cs, rect: br, top: palette.checkTileTop, bot: palette.checkTileBot, shadow: palette.shadow)

    // 1. Plus (+) on Top-Left
    ctx.saveGState()
    ctx.setStrokeColor(palette.glyphLight.cgColor)
    ctx.setLineWidth(40)
    ctx.setLineCap(.round)
    let plusR: CGFloat = 86
    ctx.move(to: CGPoint(x: tl.midX - plusR, y: tl.midY))
    ctx.addLine(to: CGPoint(x: tl.midX + plusR, y: tl.midY))
    ctx.move(to: CGPoint(x: tl.midX, y: tl.midY - plusR))
    ctx.addLine(to: CGPoint(x: tl.midX, y: tl.midY + plusR))
    ctx.strokePath()
    ctx.restoreGState()

    // 2. Multiply (×) on Top-Right
    ctx.saveGState()
    ctx.setStrokeColor(palette.glyphLight.cgColor)
    ctx.setLineWidth(40)
    ctx.setLineCap(.round)
    let multR: CGFloat = 68
    ctx.move(to: CGPoint(x: tr.midX - multR, y: tr.midY - multR))
    ctx.addLine(to: CGPoint(x: tr.midX + multR, y: tr.midY + multR))
    ctx.move(to: CGPoint(x: tr.midX - multR, y: tr.midY + multR))
    ctx.addLine(to: CGPoint(x: tr.midX + multR, y: tr.midY - multR))
    ctx.strokePath()
    ctx.restoreGState()

    // 3. Crisp Lightning Bolt on Bottom-Left (CountCraft Lightning Speed Rounds!)
    ctx.saveGState()
    let bolt = CGMutablePath()
    let cx = bl.midX
    let cy = bl.midY
    bolt.move(to: CGPoint(x: cx + 18, y: cy + 104))
    bolt.addLine(to: CGPoint(x: cx - 64, y: cy - 8))
    bolt.addLine(to: CGPoint(x: cx + 4, y: cy - 8))
    bolt.addLine(to: CGPoint(x: cx - 22, y: cy - 106))
    bolt.addLine(to: CGPoint(x: cx + 66, y: cy + 14))
    bolt.addLine(to: CGPoint(x: cx - 4, y: cy + 14))
    bolt.closeSubpath()
    ctx.addPath(bolt)
    ctx.setFillColor(palette.glyphLight.cgColor)
    ctx.fillPath()
    ctx.restoreGState()

    // 4. Mastery Checkmark (✓) on Bottom-Right
    ctx.saveGState()
    ctx.setStrokeColor(palette.glyphCheck.cgColor)
    ctx.setLineWidth(42)
    ctx.setLineCap(.round)
    ctx.setLineJoin(.round)
    ctx.move(to: CGPoint(x: br.midX - 82, y: br.midY - 6))
    ctx.addLine(to: CGPoint(x: br.midX - 22, y: br.midY - 68))
    ctx.addLine(to: CGPoint(x: br.midX + 86, y: br.midY + 64))
    ctx.strokePath()
    ctx.restoreGState()

    guard let cgImage = ctx.makeImage(),
          let png = NSBitmapImageRep(cgImage: cgImage).representation(using: .png, properties: [:]) else {
        fatalError("PNG encoding failed")
    }
    try png.write(to: outputURL)
    print("CountCraft: wrote \(outputURL.lastPathComponent) (\(cgImage.width)x\(cgImage.height))")
}

let iconDir = URL(fileURLWithPath: "/Users/michaelschwab/1 Projects/CountCraft/CountCraft/CountCraft/Assets.xcassets/AppIcon.appiconset")
try renderIcon(palette: lightPalette, outputURL: iconDir.appendingPathComponent("AppIcon-Light.png"))
try renderIcon(palette: darkPalette, outputURL: iconDir.appendingPathComponent("AppIcon-Dark.png"))
try renderIcon(palette: tintedPalette, outputURL: iconDir.appendingPathComponent("AppIcon-Tinted.png"))
