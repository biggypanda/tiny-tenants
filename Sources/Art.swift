import AppKit

// MARK: - Items & sprites

enum ItemKind: CaseIterable {
    case fish, bamboo, carrot, drumstick, ball

    var crumb: UInt32 {
        switch self {
        case .fish: return rgb(0x7EC8E3)
        case .bamboo: return rgb(0x79C257)
        case .carrot: return rgb(0xFF8A2B)
        case .drumstick: return rgb(0xC9743A)
        case .ball: return rgb(0xFFFFFF)
        }
    }

    static var foods: [ItemKind] { [.fish, .bamboo, .carrot, .drumstick] }
}

@MainActor
enum Art {
    nonisolated static let W = 36, H = 28, G = 26

    private static var petCache: [SpriteKey: Sprite] = [:]
    private static var imgCache: [String: CGImage] = [:]

    static func pet(_ s: Species, _ p: Pose) -> Sprite {
        let key = SpriteKey(s: s, p: p)
        if let sp = petCache[key] { return sp }
        let c = PixelCanvas(W, H)
        PetPainter(c, s, p).paint()
        c.outline()
        let sp = Sprite(c)
        petCache[key] = sp
        return sp
    }

    static func cached(_ key: String, _ build: () -> PixelCanvas) -> CGImage {
        if let i = imgCache[key] { return i }
        let i = build().makeImage()
        imgCache[key] = i
        return i
    }

    static func item(_ k: ItemKind) -> CGImage {
        cached("item.\(k)") {
            switch k {
            case .fish:
                let c = PixelCanvas(17, 11)
                let blue = rgb(0x7EC8E3), dark = rgb(0x4F9EC4)
                c.tri(11.5, 5.5, 15.5, 2.0, 15.5, 9.0, dark)
                c.tri(6.0, 2.8, 9.0, 2.8, 8.5, 1.0, dark)
                c.ellipse(7.5, 5.5, 5.2, 3.0, blue)
                c.ellipse(7.5, 7.0, 4.2, 1.3, rgb(0xD6F1FA), only: blue)
                c.set(4, 4, OUTLINE)
                c.set(10, 5, dark)
                c.set(9, 4, dark)
                c.outline()
                return c
            case .bamboo:
                let c = PixelCanvas(17, 9)
                let g = rgb(0x79C257), leaf = rgb(0x5DB04A), joint = rgb(0x4E8A39)
                c.tri(9, 4.5, 15.5, 0.8, 13, 4.5, leaf)
                c.tri(6, 4.5, 3, 1.0, 7.5, 3.8, leaf)
                c.rect(1, 4, 15, 3, g)
                c.rect(1, 4, 15, 1, rgb(0xA9E58A))
                c.rect(1, 6, 15, 1, rgb(0x5C9E44))
                c.rect(5, 4, 1, 3, joint)
                c.rect(11, 4, 1, 3, joint)
                c.outline()
                return c
            case .carrot:
                let c = PixelCanvas(16, 9)
                let o = rgb(0xFF8A2B), dk = rgb(0xD9661A), gr = rgb(0x67C14E)
                c.tri(11.5, 4.5, 15.5, 0.8, 13.5, 4.5, gr)
                c.tri(11.5, 4.5, 15.5, 8.2, 13.5, 4.5, gr)
                c.tri(1.5, 4.5, 11.5, 1.8, 11.5, 7.2, o)
                c.ellipse(11, 4.5, 1.6, 2.6, o)
                c.set(5, 4, dk)
                c.set(8, 3, dk)
                c.set(9, 5, dk)
                c.outline()
                return c
            case .drumstick:
                let c = PixelCanvas(16, 10)
                let meat = rgb(0xC9743A), bone = rgb(0xF6EDDF)
                c.rect(8, 4, 4, 2, bone)
                c.disc(12.6, 3.6, 1.3, bone)
                c.disc(12.6, 6.0, 1.3, bone)
                c.ellipse(5.5, 5, 4.2, 3.4, meat)
                c.ellipse(4.5, 4, 2.2, 1.4, rgb(0xE8A06A), only: meat)
                c.outline()
                return c
            case .ball:
                let c = PixelCanvas(14, 14)
                let cols = [rgb(0xFF5A5A), rgb(0xFFFFFF), rgb(0x4FA3FF), rgb(0xFFD34F)]
                for y in 0..<14 {
                    for x in 0..<14 {
                        let dx = Double(x) + 0.5 - 7, dy = Double(y) + 0.5 - 7
                        if dx * dx + dy * dy <= 5.6 * 5.6 {
                            let a = atan2(dy, dx) + .pi
                            let i = Int(a / (.pi / 2)) % 4
                            c.set(x, y, cols[i])
                        }
                    }
                }
                c.disc(7, 7, 1.3, rgb(0xFFFFFF))
                c.set(4, 4, rgb(0xFFFFFF))
                c.set(5, 3, rgb(0xFFFFFF))
                c.outline()
                return c
            }
        }
    }

    static var parachute: CGImage {
        cached("parachute") {
            let c = PixelCanvas(24, 14)
            for y in 1...8 {
                for x in 0..<24 {
                    let dx = (Double(x) + 0.5 - 12) / 10.5, dy = (Double(y) + 0.5 - 8.5) / 7.5
                    if dx * dx + dy * dy <= 1 && y <= 8 {
                        c.set(x, y, ((x - 1) / 4) % 2 == 0 ? rgb(0xFF5A6E) : rgb(0xFFF4EC))
                    }
                }
            }
            c.outline()
            let str = rgb(0x6B5A6E)
            for sx in [2.5, 7.5, 16.5, 21.5] { c.line(sx, 9.5, 12, 13.5, str) }
            return c
        }
    }

    static var balloon: CGImage {
        cached("balloon") {
            let c = PixelCanvas(12, 20)
            let red = rgb(0xFF4D6D)
            c.ellipse(6, 6.5, 4.6, 5.6, red)
            c.tri(4.8, 11.5, 7.2, 11.5, 6, 13.2, red)
            c.rect(3, 3, 1, 2, rgb(0xFFC2CF))
            c.set(4, 2, rgb(0xFFC2CF))
            c.outline()
            let str = rgb(0x6B5A6E)
            for (x, y) in [(6, 14), (7, 15), (6, 16), (5, 17), (6, 18), (6, 19)] { c.set(x, y, str) }
            return c
        }
    }

    static var laser: CGImage {
        cached("laser") {
            let c = PixelCanvas(9, 9)
            c.disc(4.5, 4.5, 4.4, rgba(0xFF2A3A, 60))
            c.disc(4.5, 4.5, 3.0, rgba(0xFF2A3A, 140))
            c.rect(3, 3, 3, 3, rgb(0xFF2A3A))
            c.set(4, 4, rgb(0xFFE6E6))
            return c
        }
    }

    static var shadow: CGImage {
        cached("shadow") {
            let c = PixelCanvas(26, 6)
            c.ellipse(13, 3, 12, 2.4, rgba(0x1A1020, 60))
            return c
        }
    }

    static var heart: CGImage {
        cached("heart") {
            let c = PixelCanvas(9, 8)
            c.stamp([
                ".XX.XX.",
                "XHXXXXX",
                "XXXXXXX",
                ".XXXXX.",
                "..XXX..",
                "...X...",
            ], 1, 1, ["X": rgb(0xFF5C8D), "H": rgb(0xFFFFFF)])
            c.outline()
            return c
        }
    }

    static var star: CGImage {
        cached("star") {
            let c = PixelCanvas(9, 9)
            c.stamp([
                "...Y...",
                "..YYY..",
                "YYYWYYY",
                ".YYYYY.",
                "..YYY..",
                ".YY.YY.",
                ".Y...Y.",
            ], 1, 1, ["Y": rgb(0xFFD84D), "W": rgb(0xFFFBE0)])
            c.outline()
            return c
        }
    }

    static var zzz: CGImage {
        cached("zzz") {
            let c = PixelCanvas(6, 6)
            c.stamp(["ZZZZ", "..Z.", ".Z..", "ZZZZ"], 1, 1, ["Z": rgb(0xCFE2FF)])
            c.outline(rgb(0x4A5A86))
            return c
        }
    }

    static func note(_ i: Int) -> CGImage {
        let cols: [UInt32] = [0xFF6FA3, 0x6FC3FF, 0xFFD34F, 0x8BE07A]
        let col = cols[i % cols.count]
        return cached("note\(i % cols.count)") {
            let c = PixelCanvas(7, 7)
            c.stamp(["..NNN", "..N.N", "..N..", "NNN..", "NNN.."], 1, 1, ["N": rgb(col)])
            c.outline()
            return c
        }
    }

    static var sparkle: CGImage {
        cached("sparkle") {
            let c = PixelCanvas(5, 5)
            c.stamp(["..Y..", "..W..", "YWWWY", "..W..", "..Y.."], 0, 0, ["Y": rgb(0xFFD84D), "W": rgb(0xFFFFFF)])
            return c
        }
    }

    static var dust: CGImage {
        cached("dust") {
            let c = PixelCanvas(6, 5)
            c.stamp([".DD.", "DDDD", ".DD."], 1, 1, ["D": rgb(0xF2ECE4)])
            c.outline(rgb(0xBDB2A8))
            return c
        }
    }

    static var anger: CGImage {
        cached("anger") {
            let c = PixelCanvas(5, 5)
            c.stamp([".R.R.", "RR.RR", ".....", "RR.RR", ".R.R."], 0, 0, ["R": rgb(0xFF3B3B)])
            return c
        }
    }

    static var snow: CGImage {
        cached("snow") {
            let c = PixelCanvas(3, 3)
            c.stamp([".W.", "WWW", ".W."], 0, 0, ["W": rgba(0xFFFFFF, 235)])
            return c
        }
    }

    static func confetti(_ i: Int) -> CGImage {
        let cols: [UInt32] = [0xFF5C8D, 0x4FA3FF, 0xFFD34F, 0x8BE07A, 0xB57BFF, 0xFF9A3D]
        let col = cols[i % cols.count]
        return cached("confetti\(i % cols.count)") {
            let c = PixelCanvas(2, 3)
            c.rect(0, 0, 2, 3, rgb(col))
            return c
        }
    }

    static func crumb(_ col: UInt32) -> CGImage {
        cached("crumb\(col)") {
            let c = PixelCanvas(1, 1)
            c.set(0, 0, col)
            return c
        }
    }

    // MARK: speech bubble with crisp non-antialiased text

    static func bubble(_ text: String) -> CGImage {
        let font = NSFont(name: "Monaco", size: 10) ?? NSFont(name: "Geneva", size: 10) ?? NSFont.systemFont(ofSize: 10)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: NSColor(srgbRed: 0.17, green: 0.12, blue: 0.19, alpha: 1),
        ]
        let str = NSAttributedString(string: wrap(text, 26), attributes: attrs)
        let sz = str.size()
        let tw = Int(ceil(sz.width)), th = Int(ceil(sz.height))
        let bw = tw + 8, bh = th + 3
        let W = bw + 2, H = bh + 6
        let c = PixelCanvas(W, H)
        let white = rgb(0xFFFFFF)
        c.rect(1, 1, bw, bh, white)
        for (x, y) in [(1, 1), (bw, 1), (1, bh), (bw, bh)] { c.set(x, y, 0) }
        c.rect(5, bh + 1, 4, 1, white)
        c.rect(5, bh + 2, 3, 1, white)
        c.rect(5, bh + 3, 2, 1, white)
        c.set(5, bh + 4, white)
        c.outline()
        c.rect(2, bh, bw - 2, 1, rgb(0xE4DCEB), only: white)

        guard let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8, bytesPerRow: 0, space: sRGB,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return c.makeImage() }
        ctx.draw(c.makeImage(), in: CGRect(x: 0, y: 0, width: W, height: H))
        ctx.setShouldAntialias(false)
        ctx.setAllowsAntialiasing(false)
        ctx.setShouldSmoothFonts(false)
        ctx.setAllowsFontSmoothing(false)
        ctx.setShouldSubpixelPositionFonts(false)
        ctx.setAllowsFontSubpixelPositioning(false)
        ctx.setShouldSubpixelQuantizeFonts(false)
        ctx.setAllowsFontSubpixelQuantization(false)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        str.draw(at: NSPoint(x: 5, y: Double(H - 1 - bh) + 1.5 - font.descender * 0.2))
        NSGraphicsContext.restoreGraphicsState()
        return ctx.makeImage() ?? c.makeImage()
    }

    static func wrap(_ text: String, _ width: Int) -> String {
        var lines: [String] = []
        var cur = ""
        for word in text.split(separator: " ", omittingEmptySubsequences: false) {
            let w = String(word)
            if cur.isEmpty { cur = w }
            else if cur.count + 1 + w.count <= width { cur += " " + w }
            else { lines.append(cur); cur = w }
            while cur.count > width {
                lines.append(String(cur.prefix(width)))
                cur = String(cur.dropFirst(width))
            }
        }
        if !cur.isEmpty { lines.append(cur) }
        return lines.prefix(6).joined(separator: "\n")
    }

    // MARK: menu bar paw

    static var pawIcon: NSImage {
        let c = PixelCanvas(18, 18)
        let k = rgb(0x000000)
        c.ellipse(9, 12, 4.4, 3.6, k)
        c.disc(3.8, 7.6, 1.8, k)
        c.disc(7.2, 4.6, 1.8, k)
        c.disc(10.8, 4.6, 1.8, k)
        c.disc(14.2, 7.6, 1.8, k)
        let img = upscale(c.makeImage(), 2)
        let ns = NSImage(cgImage: img, size: NSSize(width: 18, height: 18))
        ns.isTemplate = true
        return ns
    }

    static func upscale(_ img: CGImage, _ f: Int) -> CGImage {
        let w = img.width * f, h = img.height * f
        guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0, space: sRGB,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return img }
        ctx.interpolationQuality = .none
        ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
        return ctx.makeImage() ?? img
    }
}
