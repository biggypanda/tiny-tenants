import AppKit
import ImageIO

/// Command line helpers: `--sheet out.png` renders every pose for review,
/// `--iconset dir` renders the app icon PNGs for iconutil.
@MainActor
enum Export {
    static func savePNG(_ img: CGImage, _ path: String) {
        let url = URL(fileURLWithPath: path) as CFURL
        guard let dest = CGImageDestinationCreateWithURL(url, "public.png" as CFString, 1, nil) else { return }
        CGImageDestinationAddImage(dest, img, nil)
        CGImageDestinationFinalize(dest)
    }

    static func sheet(_ path: String) {
        var poses: [Pose] = []
        func add(_ k: PoseKind, _ f: Int = 8, _ e: Eyes = .open, _ m: Mouth = .none, hat: Bool = false, blush: Bool = false) {
            var p = Pose()
            p.kind = k; p.frame = f; p.eyes = e; p.mouth = m; p.hat = hat; p.blush = blush
            poses.append(p)
        }
        add(.stand)
        add(.stand, 0); add(.stand, 2); add(.stand, 4); add(.stand, 6)
        add(.sit); add(.sit, 8, .happy, .none, blush: true); add(.sit, 8, .dizzy, .tongue)
        add(.groom, 0, .closed, .tongue)
        add(.lie, 0, .closed)
        add(.crouch, 0, .wide); add(.crouch, 1, .wide)
        add(.leap); add(.fall, 0, .wide, .open)
        add(.dangle, 1, .wide); add(.dangle, 3, .wide, .open)
        add(.stretch, 8, .closed, .open)
        add(.beg, 0, .happy, .open); add(.beg, 1, .happy, .open)
        add(.eat, 0, .happy, .chew)
        add(.stand, 8, .angry)
        add(.sit, 8, .open, hat: true)

        let cell = 4
        let cw = Art.W * cell, ch = Art.H * cell
        let rows = Species.allCases.count + 1
        let W = poses.count * cw, H = rows * ch
        guard let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: sRGB,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
        ctx.interpolationQuality = .none
        for r in 0..<rows {
            for col in 0..<poses.count {
                let even = (r + col) % 2 == 0
                ctx.setFillColor(even ? CGColor(srgbRed: 0.86, green: 0.9, blue: 0.94, alpha: 1) : CGColor(srgbRed: 0.8, green: 0.85, blue: 0.9, alpha: 1))
                ctx.fill(CGRect(x: col * cw, y: (rows - 1 - r) * ch, width: cw, height: ch))
            }
        }
        for (r, s) in Species.allCases.enumerated() {
            for (col, p) in poses.enumerated() {
                let img = Art.pet(s, p).image
                ctx.draw(img, in: CGRect(x: col * cw, y: (rows - 1 - r) * ch, width: cw, height: ch))
            }
        }
        var misc: [CGImage] = ItemKind.allCases.map { Art.item($0) }
        misc += [Art.heart, Art.star, Art.zzz, Art.note(0), Art.sparkle, Art.dust, Art.anger, Art.parachute, Art.balloon, Art.laser]
        var x = 0
        for img in misc {
            ctx.draw(img, in: CGRect(x: x, y: 8, width: img.width * cell, height: img.height * cell))
            x += img.width * cell + 8
        }
        let b = Art.bubble("Hi! I'm Biscuit! Nice to meet you.")
        ctx.draw(b, in: CGRect(x: x, y: 8, width: b.width * 3, height: b.height * 3))
        if let out = ctx.makeImage() { savePNG(out, path) }
    }

    /// 64x64 pixel-art icon, scaled with nearest-neighbour to each size.
    static func iconCanvas() -> CGImage {
        let n = 64
        let c = PixelCanvas(n, n)
        let top = (0xFF, 0xD6, 0xE8), bot = (0xB9, 0xE4, 0xFF)
        func inside(_ x: Int, _ y: Int) -> Bool {
            let dx = abs(Double(x) + 0.5 - 32) / 26, dy = abs(Double(y) + 0.5 - 32) / 26
            return pow(dx, 5) + pow(dy, 5) <= 1
        }
        for y in 0..<n {
            let band = Double((y / 4) * 4) / Double(n)
            let r = UInt32(Double(top.0) + Double(bot.0 - top.0) * band)
            let g = UInt32(Double(top.1) + Double(bot.1 - top.1) * band)
            let b = UInt32(Double(top.2) + Double(bot.2 - top.2) * band)
            for x in 0..<n where inside(x, y) {
                var col = rgb((r << 16) | (g << 8) | b)
                if y >= 47 { col = y == 47 ? rgb(0xB5EB9A) : rgb(0x8BD17C) }
                c.set(x, y, col)
            }
        }
        // a few background sparkles
        for (x, y) in [(15, 14), (49, 20), (12, 33)] {
            c.set(x, y, rgb(0xFFFFFF)); c.set(x - 1, y, rgb(0xFFF6B0)); c.set(x + 1, y, rgb(0xFFF6B0))
            c.set(x, y - 1, rgb(0xFFF6B0)); c.set(x, y + 1, rgb(0xFFF6B0))
        }
        var p = Pose()
        p.kind = .sit; p.eyes = .happy; p.blush = true
        let pet = PixelCanvas(Art.W, Art.H)
        PetPainter(pet, .panda, p).paint()
        pet.outline()
        let ox = 15, oy = 47 - Art.G - 1
        for y in 0..<Art.H {
            for x in 0..<Art.W {
                let v = pet.get(x, y)
                if v != 0 { c.set(ox + x, oy + y, v) }
            }
        }
        let heart = PixelCanvas(9, 8)
        heart.stamp([".XX.XX.", "XHXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."], 1, 1, ["X": rgb(0xFF5C8D), "H": rgb(0xFFFFFF)])
        heart.outline()
        for y in 0..<8 { for x in 0..<9 { let v = heart.get(x, y); if v != 0 { c.set(41 + x, 10 + y, v) } } }
        // squircle outline
        let src = c.px
        for y in 0..<n {
            for x in 0..<n where src[y * n + x] == 0 {
                let nb = [(1, 0), (-1, 0), (0, 1), (0, -1)].contains { (dx, dy) in
                    let xx = x + dx, yy = y + dy
                    return xx >= 0 && yy >= 0 && xx < n && yy < n && src[yy * n + xx] != 0
                }
                if nb { c.set(x, y, OUTLINE) }
            }
        }
        return c.makeImage()
    }

    static func iconset(_ dir: String) {
        try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        let base = iconCanvas()
        let specs: [(String, Int)] = [
            ("icon_16x16", 16), ("icon_16x16@2x", 32), ("icon_32x32", 32), ("icon_32x32@2x", 64),
            ("icon_128x128", 128), ("icon_128x128@2x", 256), ("icon_256x256", 256), ("icon_256x256@2x", 512),
            ("icon_512x512", 512), ("icon_512x512@2x", 1024),
        ]
        for (name, size) in specs {
            guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: sRGB,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { continue }
            ctx.interpolationQuality = size >= 64 ? .none : .medium
            ctx.draw(base, in: CGRect(x: 0, y: 0, width: size, height: size))
            if let img = ctx.makeImage() { savePNG(img, "\(dir)/\(name).png") }
        }
    }
}
