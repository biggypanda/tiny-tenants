import AppKit

/// `--shots dir` renders the Mac App Store screenshots (2880x1800) from the real sprites.
/// Run it from the project folder: shot 3 reads docs/panel.png.
extension Export {
    static let shotW = 2880, shotH = 1800

    static func shots(_ dir: String) {
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        shot { ctx in screenLife(ctx) }.map { savePNG($0, dir + "/1-pets.png") }
        shot { ctx in speciesGrid(ctx) }.map { savePNG($0, dir + "/2-species.png") }
        shot { ctx in panelShot(ctx) }.map { savePNG($0, dir + "/3-panel.png") }
    }

    // MARK: drawing helpers (top-left origin)

    private static func shot(_ draw: (CGContext) -> Void) -> CGImage? {
        guard let ctx = CGContext(data: nil, width: shotW, height: shotH, bitsPerComponent: 8, bytesPerRow: 0, space: sRGB,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        ctx.translateBy(x: 0, y: CGFloat(shotH))
        ctx.scaleBy(x: 1, y: -1)
        ctx.interpolationQuality = .none
        ctx.setFillColor(color(0xD98FCB))
        ctx.fill(CGRect(x: 0, y: 0, width: shotW, height: shotH))
        sparkles(ctx)
        draw(ctx)
        return ctx.makeImage()
    }

    private static func color(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
        CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255, alpha: a)
    }

    /// Draws a CGImage with its top-left corner at (x, y) in the flipped context.
    private static func put(_ ctx: CGContext, _ img: CGImage, _ x: CGFloat, _ y: CGFloat, scale: CGFloat) {
        let w = CGFloat(img.width) * scale, h = CGFloat(img.height) * scale
        ctx.saveGState()
        ctx.translateBy(x: x, y: y + h)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
        ctx.restoreGState()
    }

    /// A pet whose feet (ground row) touch `groundY`.
    private static func pet(_ ctx: CGContext, _ s: Species, _ kind: PoseKind, x: CGFloat, groundY: CGFloat, scale: CGFloat,
                            frame: Int = 8, eyes: Eyes = .open, mouth: Mouth = .none, flip: Bool = false) {
        var p = Pose()
        p.kind = kind; p.frame = frame; p.eyes = eyes; p.mouth = mouth
        let img = Art.pet(s, p).image
        let top = groundY - CGFloat(Art.G + 1) * scale
        if flip {
            ctx.saveGState()
            ctx.translateBy(x: x + CGFloat(img.width) * scale, y: 0)
            ctx.scaleBy(x: -1, y: 1)
            put(ctx, img, 0, top, scale: scale)
            ctx.restoreGState()
        } else {
            put(ctx, img, x, top, scale: scale)
        }
    }

    private static func text(_ ctx: CGContext, _ s: String, x: CGFloat, y: CGFloat, size: CGFloat,
                             weight: NSFont.Weight = .heavy, hex: UInt32 = 0x2B2540, mono: Bool = true, center: Bool = false) {
        var font = NSFont.systemFont(ofSize: size, weight: weight)
        if mono, let d = font.fontDescriptor.withDesign(.monospaced) { font = NSFont(descriptor: d, size: size) ?? font }
        let attr = NSAttributedString(string: s, attributes: [.font: font, .foregroundColor: NSColor(cgColor: color(hex))!])
        let w = attr.size().width
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)
        attr.draw(at: NSPoint(x: center ? x - w / 2 : x, y: y))
        NSGraphicsContext.restoreGraphicsState()
    }

    private static func sparkles(_ ctx: CGContext) {
        let pts: [(CGFloat, CGFloat, CGFloat, UInt32)] = [(160, 140, 26, 0xFBE38E), (2700, 220, 30, 0x7FD6F2), (2560, 1540, 22, 0xFFFDF8),
                                                          (220, 1600, 24, 0x7FD6F2), (1400, 90, 18, 0xFFFDF8), (90, 820, 16, 0xFBE38E),
                                                          (2790, 960, 18, 0xF7A6C8)]
        for (x, y, r, c) in pts {
            ctx.setFillColor(color(c))
            ctx.fill(CGRect(x: x - r / 4, y: y - r, width: r / 2, height: r * 2))
            ctx.fill(CGRect(x: x - r, y: y - r / 4, width: r * 2, height: r / 2))
        }
    }

    /// Retro window: ink border, hard shadow, colored title bar with three boxes.
    private static func window(_ ctx: CGContext, _ r: CGRect, title: String, bar: UInt32) {
        let ink = color(0x2B2540)
        ctx.setFillColor(ink)
        ctx.fill(r.offsetBy(dx: 18, dy: 18))
        ctx.fill(r)
        ctx.setFillColor(color(0xF4EFE6))
        ctx.fill(r.insetBy(dx: 6, dy: 6))
        let barR = CGRect(x: r.minX + 6, y: r.minY + 6, width: r.width - 12, height: 84)
        ctx.setFillColor(color(bar))
        ctx.fill(barR)
        ctx.setFillColor(ink)
        ctx.fill(CGRect(x: r.minX, y: barR.maxY, width: r.width, height: 6))
        text(ctx, title, x: barR.minX + 30, y: barR.minY + 18, size: 40)
        for i in 0..<3 {
            let b = CGRect(x: barR.maxX - 70 - CGFloat(i) * 70, y: barR.minY + 18, width: 48, height: 48)
            ctx.setFillColor(ink); ctx.fill(b)
            ctx.setFillColor(color(0xFFFDF8)); ctx.fill(b.insetBy(dx: 5, dy: 5))
        }
    }

    // MARK: screenshots

    private static func screenLife(_ ctx: CGContext) {
        text(ctx, "Tiny pets live on your screen", x: CGFloat(shotW) / 2, y: 110, size: 120, center: true)
        text(ctx, "They walk on your Dock, climb your windows, nap and chat.", x: CGFloat(shotW) / 2, y: 270, size: 56,
             weight: .semibold, mono: false, center: true)

        let win = CGRect(x: 760, y: 960, width: 1360, height: 500)
        window(ctx, win, title: "my_desktop.txt", bar: 0xFBE38E)
        text(ctx, "Working hard.", x: win.minX + 60, y: win.minY + 160, size: 54, weight: .bold, mono: false)
        text(ctx, "Pets have other plans.", x: win.minX + 60, y: win.minY + 240, size: 54, weight: .regular, mono: false)

        // Pets on top of the window.
        let s: CGFloat = 12
        pet(ctx, .cat, .sit, x: win.minX + 40, groundY: win.minY, scale: s, eyes: .happy)
        pet(ctx, .redPanda, .stand, x: win.minX + 480, groundY: win.minY, scale: s, frame: 2)
        pet(ctx, .bunny, .beg, x: win.maxX - 470, groundY: win.minY, scale: s, eyes: .happy, mouth: .open)
        let bubble = Art.bubble("Hi! I'm Mochi!")
        put(ctx, bubble, win.minX + 150, win.minY - 520, scale: 6)

        // Dock.
        let dock = CGRect(x: 260, y: 1630, width: 2360, height: 130)
        let path = CGPath(roundedRect: dock, cornerWidth: 40, cornerHeight: 40, transform: nil)
        ctx.addPath(path); ctx.setFillColor(color(0xFFFFFF, 0.45)); ctx.fillPath()
        let dockPets: [(Species, PoseKind, Int, Eyes)] = [(.panda, .stand, 0, .open), (.corgi, .stand, 4, .open),
                                                          (.turtle, .stand, 2, .open), (.fox, .lie, 0, .closed),
                                                          (.capybara, .sit, 8, .happy), (.snake, .stand, 2, .open)]
        for (i, (sp, k, f, e)) in dockPets.enumerated() {
            pet(ctx, sp, k, x: 300 + CGFloat(i) * 390, groundY: dock.minY + 8, scale: 11, frame: f, eyes: e)
        }
        put(ctx, Art.item(.ball), 2290, 1370, scale: 9)
        put(ctx, Art.heart, 1180, 780, scale: 10)
        put(ctx, Art.zzz, 1560, 1440, scale: 9)
    }

    private static func speciesGrid(_ ctx: CGContext) {
        text(ctx, "85 species to adopt", x: CGFloat(shotW) / 2, y: 100, size: 120, center: true)
        text(ctx, "Home, farm, forest, wild, exotic and reptiles. Turn on as many as you like.", x: CGFloat(shotW) / 2,
             y: 260, size: 52, weight: .semibold, mono: false, center: true)
        let cols = 15, scale: CGFloat = 5
        let cw = CGFloat(Art.W) * scale, ch = CGFloat(Art.H) * scale + 60
        let all = Species.allCases
        let rows = (all.count + cols - 1) / cols
        let x0 = (CGFloat(shotW) - CGFloat(cols) * cw) / 2, y0: CGFloat = 420
        let panel = CGRect(x: x0 - 50, y: y0 - 40, width: CGFloat(cols) * cw + 100, height: CGFloat(rows) * ch + 80)
        ctx.setFillColor(color(0x2B2540)); ctx.fill(panel.offsetBy(dx: 18, dy: 18)); ctx.fill(panel)
        ctx.setFillColor(color(0xFFFDF8)); ctx.fill(panel.insetBy(dx: 6, dy: 6))
        for (i, sp) in all.enumerated() {
            let c = i % cols, r = i / cols
            let isReptile = sp.category == .reptile
            pet(ctx, sp, isReptile ? .stand : .sit, x: x0 + CGFloat(c) * cw, groundY: y0 + CGFloat(r + 1) * ch - 6, scale: scale,
                eyes: i % 7 == 0 ? .happy : .open)
        }
    }

    private static func panelShot(_ ctx: CGContext) {
        text(ctx, "Make them", x: 180, y: 300, size: 120)
        text(ctx, "yours", x: 180, y: 440, size: 120)
        let lines = ["Turn any pet on or off", "Five sizes, down to mouse-sized", "Set how lively they are",
                     "Write their speech bubbles", "Food, balls, lasers, parties"]
        for (i, l) in lines.enumerated() {
            ctx.setFillColor(color(0x2B2540))
            ctx.fill(CGRect(x: 190, y: 680 + CGFloat(i) * 120, width: 26, height: 26))
            text(ctx, l, x: 250, y: 660 + CGFloat(i) * 120, size: 54, weight: .semibold, mono: false)
        }
        pet(ctx, .chameleon, .stand, x: 160, groundY: 1700, scale: 11, frame: 2)
        pet(ctx, .cat, .sit, x: 620, groundY: 1700, scale: 11, eyes: .happy)

        guard let src = NSImage(contentsOfFile: "docs/panel.png")?.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return }
        let h: CGFloat = 1640
        let w = h * CGFloat(src.width) / CGFloat(src.height)
        let r = CGRect(x: CGFloat(shotW) - w - 140, y: 80, width: w, height: h)
        ctx.interpolationQuality = .high
        ctx.saveGState()
        ctx.translateBy(x: r.minX, y: r.maxY)
        ctx.scaleBy(x: 1, y: -1)
        ctx.draw(src, in: CGRect(x: 0, y: 0, width: w, height: h))
        ctx.restoreGState()
        ctx.interpolationQuality = .none
    }
}
