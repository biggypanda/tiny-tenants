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

    /// 64x64 pixel-art icon in the retro Y2K window style, scaled with nearest-neighbour to each size.
    static func iconCanvas() -> CGImage {
        let n = 64
        let c = PixelCanvas(n, n)
        let ink = rgb(0x2B2540), cream = rgb(0xF4EFE6), pinkBG = rgb(0xD98FCB)
        func inside(_ x: Int, _ y: Int) -> Bool {
            let dx = abs(Double(x) + 0.5 - 32) / 28, dy = abs(Double(y) + 0.5 - 32) / 28
            return pow(dx, 5) + pow(dy, 5) <= 1
        }
        for y in 0..<n { for x in 0..<n where inside(x, y) { c.set(x, y, pinkBG) } }

        // sparkles: 4-point stars
        func star(_ x: Int, _ y: Int, _ r: Int, _ col: UInt32) {
            for d in -r...r {
                c.set(x + d, y, col)
                c.set(x, y + d, col)
            }
            c.set(x, y, rgb(0xFFFFFF))
        }
        star(10, 10, 3, rgb(0xFBE38E))
        star(55, 9, 2, rgb(0x7FD6F2))
        star(7, 33, 2, rgb(0x7FD6F2))
        star(57, 56, 3, rgb(0xFBE38E))
        star(9, 55, 2, rgb(0xE9574F))

        // retro window with a hard shadow
        let x0 = 12, y0 = 13, w = 42, h = 38
        c.rect(x0 + 3, y0 + 3, w, h, ink)
        c.rect(x0, y0, w, h, ink)
        c.rect(x0 + 1, y0 + 1, w - 2, 7, rgb(0xFBE38E))
        c.rect(x0 + 1, y0 + 8, w - 2, 1, ink)
        c.rect(x0 + 1, y0 + 9, w - 2, h - 10, cream)
        // title bar boxes
        for bx in [x0 + w - 19, x0 + w - 13, x0 + w - 7] {
            c.rect(bx, y0 + 2, 5, 5, ink)
            c.rect(bx + 1, y0 + 3, 3, 3, cream)
        }
        // a little "title" dash
        c.rect(x0 + 3, y0 + 4, 9, 1, ink)

        // pet inside the window
        var p = Pose()
        p.kind = .sit; p.eyes = .happy; p.blush = true
        let pet = PixelCanvas(Art.W, Art.H)
        PetPainter(pet, .cat, p).paint()
        pet.outline()
        let ox = x0 + 1, oy = y0 + h - 2 - Art.G - 1
        for y in 0..<Art.H {
            for x in 0..<Art.W {
                let v = pet.get(x, y)
                if v != 0 && oy + y > y0 + 8 && oy + y < y0 + h - 1 && ox + x < x0 + w - 1 { c.set(ox + x, oy + y, v) }
            }
        }
        // heart
        let heart = PixelCanvas(9, 8)
        heart.stamp([".XX.XX.", "XHXXXXX", "XXXXXXX", ".XXXXX.", "..XXX..", "...X..."], 1, 1, ["X": rgb(0xE9574F), "H": rgb(0xFFFFFF)])
        heart.outline()
        for y in 0..<8 { for x in 0..<9 { let v = heart.get(x, y); if v != 0 { c.set(x0 + w - 13 + x, y0 + 12 + y, v) } } }
        // loading bar
        let lx = x0 + w - 17, ly = y0 + 24
        c.rect(lx, ly, 14, 4, ink)
        c.rect(lx + 1, ly + 1, 12, 2, cream)
        for i in stride(from: 0, to: 8, by: 2) { c.rect(lx + 1 + i, ly + 1, 1, 2, rgb(0xF7A6C8)) }
        // OK button
        c.rect(lx + 1, ly + 7, 12, 6, ink)
        c.rect(lx + 2, ly + 8, 10, 4, rgb(0x7FD6F2))

        // squircle outline
        let src = c.px
        for y in 0..<n {
            for x in 0..<n where src[y * n + x] == 0 {
                let nb = [(1, 0), (-1, 0), (0, 1), (0, -1)].contains { (dx, dy) in
                    let xx = x + dx, yy = y + dy
                    return xx >= 0 && yy >= 0 && xx < n && yy < n && src[yy * n + xx] != 0
                }
                if nb { c.set(x, y, ink) }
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
