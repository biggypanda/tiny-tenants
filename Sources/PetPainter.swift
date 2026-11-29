import AppKit

// MARK: - Pose

enum PoseKind: UInt8 { case stand, sit, lie, crouch, leap, fall, dangle, stretch, beg, groom, eat }
enum Eyes: UInt8 { case open, closed, happy, wide, dizzy, angry }
enum Mouth: UInt8 { case none, open, chew, tongue }

struct Pose: Hashable {
    var kind: PoseKind = .stand
    var frame: Int = 8          // 0...7 = walk cycle, 8 = still
    var eyes: Eyes = .open
    var mouth: Mouth = .none
    var tail: Int = 0           // -2...2 wag
    var bob: Int = 0
    var hat = false
    var blush = false
}

struct SpriteKey: Hashable {
    let s: Species
    let p: Pose
}

// MARK: - Painter

/// Draws one frame of a side-view quadruped, facing right, into a 36x28 canvas.
/// Everything species specific comes from `Look` traits.
struct PetPainter {
    let c: PixelCanvas
    let s: Species
    let p: Pose
    let L: Look
    let G: Double

    init(_ c: PixelCanvas, _ s: Species, _ p: Pose) {
        self.c = c
        self.s = s
        self.p = p
        L = s.look
        G = Double(Art.G)
    }

    /// Lizards, crocs and turtles carry their head low, in line with the body.
    var lowHead: Bool { [MuzzleKind.lizard, .croc, .beak].contains(L.muzzle) }

    func paint() {
        if L.serpent { serpent(); return }
        if lowHead {
            switch p.kind {
            case .sit, .groom, .stretch: stand(crouch: false, eat: false); return
            default: break
            }
        }
        switch p.kind {
        case .stand: stand(crouch: false, eat: false)
        case .crouch: stand(crouch: true, eat: false)
        case .eat: stand(crouch: false, eat: true)
        case .sit, .beg, .groom: sit()
        case .lie: lie()
        case .leap: leap()
        case .fall: fall()
        case .dangle: dangle()
        case .stretch: stretch()
        }
    }

    // MARK: limbs

    func legRect(_ x: Int, _ top: Int, _ bottom: Int, far: Bool) {
        guard bottom >= top else { return }
        c.rect(x, top, 2, bottom - top + 1, far ? L.legFar : L.leg)
        if let sock = far ? L.sockFar : L.sock {
            let st = max(top, bottom - L.sockLen + 1)
            c.rect(x, st, 2, bottom - st + 1, sock)
        }
    }

    func legLine(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, far: Bool) {
        c.line(x0, y0, x1, y1, far ? L.legFar : L.leg, thick: 2)
        if let sock = far ? L.sockFar : L.sock {
            let t0 = 0.6
            c.line(x0 + (x1 - x0) * t0, y0 + (y1 - y0) * t0, x1, y1, sock, thick: 2)
        }
    }

    // MARK: tail

    /// angle in degrees, math style: 180 = pointing left (backwards), 90 = up.
    func tail(_ bx: Double, _ by: Double, angle: Double, curl: Double) {
        let wag = Double(p.tail) * 7
        switch L.tail {
        case .thin:
            var x = bx, y = by, a = angle + wag
            let thin1 = L.tinyTail
            let every = L.ringEvery
            for i in 0..<L.tailLen {
                var col = L.tailColor
                if let r = L.tailRing, i % every == every - 1 { col = r }
                if thin1 { c.set(x, y, col) } else { c.rect(Int(floor(x)), Int(floor(y)), 2, 2, col) }
                let r = a * .pi / 180
                x += cos(r) * 1.1
                y -= sin(r) * 1.1
                a += curl * (thin1 ? 0.8 : 1)
            }
        case .bushy:
            let radii = [1.3, 1.8, 2.3, 2.6, 2.6, 2.3, 1.7]
            var x = bx, y = by, a = angle + wag
            for (i, r0) in radii.enumerated() {
                var col = L.tailColor
                if let r = L.tailRing, i % 2 == 1 { col = r }
                if let t = L.tailTip, i >= 5 { col = t }
                c.disc(x, y, r0, col)
                let r = a * .pi / 180
                x += cos(r) * 1.35
                y -= sin(r) * 1.35
                a += curl
            }
        case .tuft:
            var x = bx, y = by, a = angle + wag - 25
            for _ in 0..<max(L.tailLen - 2, 4) {
                c.rect(Int(floor(x)), Int(floor(y)), 1, 2, L.tailColor)
                let r = a * .pi / 180
                x += cos(r) * 1.1
                y -= sin(r) * 1.1
                a += curl * 0.6
            }
            c.disc(x, y + 0.5, 1.3, L.tailTip ?? L.dark)
        case .flat:
            c.ellipse(bx - 2.6, by + 1.6, 3.2, 1.4, L.tailColor)
            c.rect(Int(bx - 4.5), Int(by + 1.4), 4, 1, shade(L.tailColor, 0.8), only: L.tailColor)
        case .reptile:
            let n = max(L.tailLen, 2)
            var x = bx, y = by + 0.5
            for i in 0..<n {
                let t = Double(i) / Double(n - 1)
                var col = L.tailColor
                if let r = L.tailRing, i % L.ringEvery == L.ringEvery - 1 { col = r }
                c.disc(x, y - Double(p.tail) * 0.35 * t, 1.6 - 0.9 * t, col)
                x -= 1.1
                y = min(G - 1.0, y + 0.8)
            }
        case .spiral:
            var x = bx - 1.0, y = by, a = 180.0 + wag, step = 1.0
            for i in 0..<26 {
                if i < 6 { c.rect(Int(floor(x)), Int(floor(y)), 2, 2, L.tailColor) } else { c.set(x, y, L.tailColor) }
                let r = a * .pi / 180
                x += cos(r) * step
                y -= sin(r) * step
                a += 9 + Double(i) * 1.7
            }
        case .none:
            break
        case .stub:
            c.disc(bx - 0.5, by + 0.5, 1.7, L.body)
        case .puff:
            c.disc(bx - 0.3, by + 0.6, 2.1, L.belly)
        case .curly:
            var x = bx, y = by + 0.5, a = 110.0 + wag
            for _ in 0..<6 {
                c.rect(Int(floor(x)), Int(floor(y)), 2, 2, L.tailColor)
                let r = a * .pi / 180
                x += cos(r) * 1.1
                y -= sin(r) * 1.1
                a += 42
            }
        }
    }

    /// Tail lying around the body while asleep.
    func wrappedTail(_ bx: Double, _ rx: Double) {
        let g = Int(G)
        switch L.tail {
        case .thin:
            let n = min(L.tailLen + 1, 11)
            for i in 0..<n {
                var col = L.tailColor
                if let r = L.tailRing, i % L.ringEvery == L.ringEvery - 1 { col = r }
                c.rect(Int(bx - rx + 2) + i, g - 1, 1, L.tinyTail ? 1 : 2, col)
            }
        case .bushy:
            let radii = [1.6, 2.1, 2.3, 2.3, 2.0]
            for (i, r) in radii.enumerated() {
                var col = L.tailColor
                if let rc = L.tailRing, i % 2 == 1 { col = rc }
                if let t = L.tailTip, i >= 3 { col = t }
                c.disc(bx - rx + 2 + Double(i) * 2.0, G - 1.2, r, col)
            }
        case .reptile:
            let n = min(L.tailLen + 1, 11)
            for i in 0..<n {
                var col = L.tailColor
                if let r = L.tailRing, i % L.ringEvery == L.ringEvery - 1 { col = r }
                let thick = i < n / 2 ? 2 : 1
                c.rect(Int(bx - rx + 2) + i, g - thick, 1, thick, col)
            }
        default:
            break
        }
    }

    // MARK: body patterns

    func marks(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, vertical: Bool) {
        let B = L.body
        if L.hump && !vertical {
            c.disc(cx - rx * 0.15, cy - ry + 0.6, ry * 0.75, B)
        }
        let white = rgb(0xFFFFFF)
        switch L.pattern {
        case .zebra:
            if vertical {
                var yy = cy - ry + 1
                while yy < cy + ry { c.rect(Int(cx - rx), Int(yy), Int(rx * 2), 1, L.dark, only: B); yy += 2 }
            } else {
                var xx = cx - rx + 1.5
                while xx < cx + rx - 1 { c.rect(Int(xx), Int(cy - ry), 1, Int(ry * 1.6), L.dark, only: B); xx += 2 }
            }
        case .spots:
            let pts: [(Double, Double)] = [(-0.7, -0.45), (-0.3, 0.15), (0.05, -0.6), (0.4, -0.05), (-0.6, 0.45), (0.15, 0.5)]
            for (dx, dy) in pts {
                let x = vertical ? cx + dy * rx : cx + dx * rx
                let y = vertical ? cy + dx * ry : cy + dy * ry
                c.rect(Int(x), Int(y), 2, 2, L.dark, only: B)
            }
        case .patches:
            let blobs: [(Double, Double, Double, Double)] = [(-0.45, -0.35, 0.28, 0.45), (0.3, -0.25, 0.22, 0.4),
                                                              (-0.05, 0.45, 0.2, 0.3), (0.65, 0.4, 0.15, 0.3)]
            for (dx, dy, sx, sy) in blobs {
                let x = vertical ? cx + dy * rx : cx + dx * rx
                let y = vertical ? cy + dx * ry : cy + dy * ry
                c.ellipse(x, y, (vertical ? sy : sx) * rx, (vertical ? sx : sy) * ry, L.dark, only: B)
            }
        case .skunk:
            let stripe = luma(B) < 0.3 ? white : L.dark
            if vertical {
                c.ellipse(cx - rx + 1.2, cy, 1.2, ry * 0.85, stripe, only: B)
            } else {
                c.ellipse(cx, cy - ry + 1.2, rx * 0.85, 1.2, stripe, only: B)
            }
        case .chipmunk:
            if vertical {
                for (i, dx) in [1.0, 2.0, 3.0].enumerated() {
                    c.rect(Int(cx - rx + dx), Int(cy - ry * 0.7), 1, Int(ry * 1.4), i == 1 ? L.belly : L.dark, only: B)
                }
            } else {
                for (i, dy) in [1.0, 2.0, 3.0].enumerated() {
                    c.rect(Int(cx - rx * 0.7), Int(cy - ry + dy), Int(rx * 1.4), 1, i == 1 ? L.belly : L.dark, only: B)
                }
                c.ellipse(cx + 1, cy + ry * 0.62, rx * 0.65, ry * 0.42, L.belly, only: B)
            }
        case .spines:
            let tipC = shade(L.dark, 0.8)
            if vertical {
                var yy = cy - ry + 1
                while yy < cy + ry - 1 {
                    c.tri(cx - rx + 1, yy - 1, cx - rx + 1, yy + 1, cx - rx - 1.6, yy - 0.6, B)
                    c.set(cx - rx - 1.0, yy - 0.5, tipC)
                    yy += 2
                }
                c.ellipse(cx + rx * 0.45, cy + 0.5, rx * 0.5, ry * 0.7, L.belly, only: B)
            } else {
                var xx = cx - rx + 1
                while xx < cx + rx - 1 {
                    c.tri(xx - 1, cy - ry + 1, xx + 1, cy - ry + 1, xx - 0.6, cy - ry - 1.6, B)
                    c.set(xx - 0.5, cy - ry - 1.0, tipC)
                    xx += 2
                }
                c.ellipse(cx + 1, cy + ry * 0.75, rx * 0.75, ry * 0.35, L.belly, only: B)
                for i in 0..<5 { c.set(cx - rx * 0.6 + Double(i) * rx * 0.3, cy - ry * 0.2 + Double(i % 2), tipC, only: B) }
            }
        case .bands:
            if vertical {
                var yy = cy - ry + 1.5
                while yy < cy + ry { c.rect(Int(cx - rx), Int(yy), Int(rx * 2), 1, L.dark, only: B); yy += 2 }
            } else {
                var xx = cx - rx * 0.55
                while xx < cx + rx * 0.6 { c.rect(Int(xx), Int(cy - ry), 1, Int(ry * 1.5), L.dark, only: B); xx += 2 }
                c.ellipse(cx + 1, cy + ry * 0.8, rx * 0.8, ry * 0.3, L.belly, only: B)
            }
        case .scales:
            var row = 0
            var yy = cy - ry + 1
            while yy < cy + ry {
                var xx = cx - rx + 1 + (row % 2 == 0 ? 0 : 1.5)
                while xx < cx + rx { c.rect(Int(xx), Int(yy), 2, 1, L.dark, only: B); xx += 3 }
                yy += 2
                row += 1
            }
        case .saddle:
            if vertical {
                c.ellipse(cx, cy + ry * 0.35, rx + 0.5, ry * 0.45, L.inner, only: B)
            } else {
                c.ellipse(cx - rx * 0.3, cy - 0.3, rx * 0.55, ry + 0.5, L.inner, only: B)
            }
        case .shell:
            let seam = L.dark
            if vertical {
                c.ellipse(cx + rx * 0.35, cy, rx * 0.6, ry * 0.85, L.belly, only: B)
                for dy in [-0.4, 0.0, 0.4] {
                    c.rect(Int(cx), Int(cy + dy * ry), Int(rx) + 1, 1, shade(L.belly, 0.82), only: L.belly)
                }
            } else {
                let lite = shade(B, 1.18)
                for (dx, dy) in [(-0.5, -0.12), (0.0, -0.32), (0.5, -0.12)] {
                    c.disc(cx + dx * rx, cy + dy * ry, ry * 0.42, lite, only: B)
                }
                let rim = Int(floor(cy + ry * 0.45))
                c.rect(Int(cx - rx), rim, Int(rx * 2) + 1, 1, seam, only: B)
                c.rect(Int(cx - rx), rim + 1, Int(rx * 2) + 1, 3, L.belly, only: B)
            }
        case .ridge:
            if vertical {
                var yy = cy - ry + 1.5
                while yy < cy + ry - 1.5 {
                    let t = (yy - cy) / ry
                    c.set(cx - rx * (1 - t * t).squareRoot() - 0.6, yy, L.dark)
                    yy += 2
                }
                c.ellipse(cx + rx * 0.4, cy + 0.5, rx * 0.55, ry * 0.7, L.belly, only: B)
            } else {
                var xx = cx - rx + 1.5
                while xx < cx + rx - 1.5 {
                    let t = (xx - cx) / rx
                    c.set(xx, cy - ry * (1 - t * t).squareRoot() - 0.6, L.dark)
                    xx += 2
                }
                c.ellipse(cx + 1, cy + ry * 0.7, rx * 0.7, ry * 0.35, L.belly, only: B)
                for (dx, dy) in [(-0.55, -0.2), (-0.15, 0.1), (0.25, -0.3), (0.55, 0.05)] {
                    c.set(cx + dx * rx, cy + dy * ry, L.dark, only: B)
                }
            }
        case .badger, .mask:
            if vertical {
                c.ellipse(cx + rx * 0.4, cy + 0.5, rx * 0.55, ry * 0.7, L.belly, only: B)
            } else {
                c.ellipse(cx + 1, cy + ry * 0.62, rx * 0.65, ry * 0.42, L.belly, only: B)
            }
        case .panda:
            if vertical {
                c.ellipse(cx, cy - ry * 0.35, rx + 0.5, 2.3, L.dark, only: B)
                c.ellipse(cx, cy + ry * 0.62, rx + 0.5, 2.4, L.dark, only: B)
            } else {
                c.ellipse(cx + rx * 0.45, cy - 0.3, 2.4, ry + 1, L.dark, only: B)
                c.ellipse(cx - rx * 0.62, cy + ry * 0.55, 2.6, ry * 0.75, L.dark, only: B)
            }
        case .tabby, .tiger:
            let tiger = L.pattern == .tiger
            if vertical {
                for (i, dy) in [-0.55, -0.1, 0.35, 0.75].enumerated() where tiger || i < 3 {
                    c.rect(Int(cx - rx), Int(cy + ry * dy), Int(rx) + (tiger ? 1 : 0), 1, L.dark, only: B)
                }
                c.ellipse(cx + rx * 0.4, cy + 0.5, rx * 0.55, ry * 0.7, L.belly, only: B)
            } else {
                let xs: [Double] = tiger ? [-5.5, -3, -0.5, 2, 4.5] : [-4, -1, 2]
                for dx in xs {
                    let len = tiger ? Int(ry * 1.2) : 3
                    c.rect(Int(cx + dx * rx / 7.5), Int(cy - ry) + 1, 1, len, L.dark, only: B)
                }
                c.ellipse(cx + 1, cy + ry * 0.72, rx * 0.7, ry * 0.4, L.belly, only: B)
            }
        case .fox, .dog:
            if vertical {
                c.ellipse(cx + rx * 0.45, cy - 0.5, rx * 0.6, ry * 0.8, L.belly, only: B)
            } else {
                c.ellipse(cx + rx * 0.7, cy + 0.8, 2.6, 2.6, L.belly, only: B)
                c.ellipse(cx, cy + ry * 0.75, rx * 0.6, ry * 0.35, L.belly, only: B)
            }
        case .redPanda:
            if vertical {
                c.ellipse(cx + rx * 0.3, cy + ry * 0.35, rx * 0.7, ry * 0.6, L.dark, only: B)
            } else {
                c.ellipse(cx, cy + ry * 0.72, rx * 0.75, ry * 0.4, L.dark, only: B)
            }
        case .raccoon, .none:
            if vertical {
                c.ellipse(cx + rx * 0.4, cy + 0.5, rx * 0.55, ry * 0.7, L.belly, only: B)
            } else {
                c.ellipse(cx + 1, cy + ry * 0.62, rx * 0.65, ry * 0.42, L.belly, only: B)
            }
        case .sheep:
            if vertical {
                for i in 0..<Int(ry * 2 / 2.4) {
                    let yy = cy - ry + 1.2 + Double(i) * 2.4
                    c.disc(cx - rx + 0.4, yy, 1.5, B)
                    c.disc(cx + rx - 0.4, yy, 1.5, B)
                }
            } else {
                let n = Int(rx * 2 / 2.5)
                for i in 0...n {
                    c.disc(cx - rx + 1.2 + Double(i) * 2.5, cy - ry + 0.4, 1.5, B)
                }
                c.disc(cx - rx + 0.3, cy, 1.6, B)
                c.disc(cx + rx - 0.3, cy + 0.5, 1.5, B)
            }
        }
    }

    // MARK: head

    func head(_ hx: Double, _ hy: Double, earsBack: Bool = false) {
        let rx = L.headRx, ry = L.headRy
        let top = hy - ry
        let farEar = shade(L.earColor, 0.85)
        let lean = earsBack ? -1.4 : 0.0
        let H = L.head

        if L.mane == .lion {
            let mr = max(rx, ry) + 2.0
            c.disc(hx - 1.0, hy + 0.4, mr, L.maneColor)
            for a in stride(from: 40.0, through: 320.0, by: 40.0) {
                let r = a * .pi / 180
                c.disc(hx - 1.0 + cos(r) * mr * 0.9, hy + 0.4 - sin(r) * mr * 0.9, 1.3, shade(L.maneColor, 0.85))
            }
        }
        if L.ears == .floppy && L.pattern != .sheep && L.muzzle != .pig {
            c.ellipse(hx - 3.4, hy + 0.8, 1.3, 2.6, farEar)
        }

        switch L.ears {
        case .giant:
            c.tri(hx - 5.2, top + 2.2, hx - 0.8, top + 0.6, hx - 4.6 + lean, top - 6.2, farEar)
            c.tri(hx - 0.6, top + 0.6, hx + 3.6, top + 2.2, hx + 1.0 + lean, top - 6.8, L.earColor)
            c.tri(hx + 0.2, top + 1.0, hx + 2.6, top + 1.8, hx + 1.0 + lean, top - 4.6, L.inner)
        case .tiny:
            c.disc(hx - 2.4, top + 0.7, 1.1, farEar)
            c.disc(hx + 0.2, top + 0.4, 1.2, L.earColor)
        case .elephant, .none:
            break
        case .frill:
            let fr = ry + 2.6
            c.disc(hx - 1.6, hy + 0.6, fr, L.earColor)
            for a in stride(from: 90.0, through: 270.0, by: 45.0) {
                let r = a * .pi / 180
                c.line(hx - 1.6, hy + 0.6, hx - 1.6 + cos(r) * fr, hy + 0.6 - sin(r) * fr, shade(L.earColor, 0.75))
            }
        case .hood:
            if p.kind != .lie {
                c.ellipse(hx - 1.2, hy + 2.2, rx + 0.8, ry + 2.6, L.earColor)
                c.ellipse(hx - 1.4, hy + 2.8, 1.2, 1.5, L.inner)
            }
        case .beard:
            for i in 0..<4 {
                let x = hx - 2.4 + Double(i) * 1.5
                c.tri(x - 0.8, hy + ry - 1.0, x + 0.8, hy + ry - 1.0, x - 0.2, hy + ry + 1.8, L.earColor)
            }
        case .pointy:
            c.tri(hx - 3.9, top + 1.9, hx - 0.6, top + 1.0, hx - 3.0 + lean, top - 2.6, farEar)
            c.tri(hx - 0.3, top + 1.0, hx + 3.0, top + 1.9, hx + 1.3 + lean, top - 2.9, L.earColor)
            c.set(hx + 1.2 + lean * 0.5, top - 0.4, L.inner)
            c.set(hx + 1.2 + lean * 0.5, top + 0.6, L.inner)
        case .bigPointy:
            c.tri(hx - 4.3, top + 2.0, hx - 0.8, top + 0.8, hx - 3.4 + lean, top - 3.7, farEar)
            c.tri(hx - 0.5, top + 0.8, hx + 3.1, top + 1.9, hx + 1.2 + lean, top - 3.9, L.earColor)
            c.tri(hx + 0.4, top + 1.2, hx + 2.2, top + 1.6, hx + 1.2 + lean, top - 1.8, L.inner)
            c.disc(hx - 3.4 + lean, top - 2.9, 0.9, L.dark, only: farEar)
            c.disc(hx + 1.2 + lean, top - 3.1, 0.9, L.dark, only: L.earColor)
        case .round:
            c.disc(hx - 3.0, top + 0.9, 1.9, farEar == shade(L.dark, 0.85) ? L.dark : farEar)
            c.disc(hx + 1.6, top + 0.5, 1.9, L.earColor)
            if L.pattern != .panda { c.set(hx + 1.6, top + 0.3, L.inner) }
        case .long:
            if earsBack {
                c.line(hx - 2.4, top + 1.5, hx - 8.0, top - 3.5, farEar, thick: 2.8)
                c.line(hx - 0.6, top + 1.5, hx - 6.0, top - 4.8, L.earColor, thick: 2.8)
                c.line(hx - 1.2, top + 0.3, hx - 5.6, top - 3.8, L.inner, thick: 1)
            } else {
                c.line(hx - 2.4, top + 1.5, hx - 4.6, top - 6.5, farEar, thick: 2.8)
                c.line(hx - 0.6, top + 1.5, hx - 1.8, top - 7.5, L.earColor, thick: 2.8)
                c.line(hx - 0.9, top + 0.0, hx - 1.8, top - 6.2, L.inner, thick: 1)
            }
        case .mouse:
            c.disc(hx - 2.6, top + 0.4, 2.4, farEar)
            c.disc(hx + 0.6, top - 0.2, 2.5, L.earColor)
            c.disc(hx + 0.6, top - 0.1, 1.3, L.inner)
        case .floppy:
            if L.pattern == .sheep {
                c.ellipse(hx - 3.8, hy - 0.6 + (earsBack ? -1 : 0), 2.3, 1.1, farEar)
            }
        }

        c.ellipse(hx, hy, rx, ry, H)

        if L.ears == .elephant {
            c.ellipse(hx - 1.8, hy + 0.4, 2.7, 3.6, shade(L.body, 0.88))
            c.ellipse(hx - 1.6, hy + 0.6, 1.6, 2.4, L.inner)
        }
        if L.ears == .floppy && L.pattern != .sheep && L.muzzle != .pig {
            c.ellipse(hx - 1.6, hy + 0.9, 1.4, 2.8, L.earColor)
        }
        if L.mane == .neck {
            c.line(hx - rx * 0.2, top + 0.2, hx - rx - 1.2, hy + ry + 0.8, L.maneColor, thick: 1.6)
        }
        if let horn = L.horns { horns(horn, hx, top) }

        // Muzzle and nose.
        let ink = rgb(0x2A1F2D)
        switch L.muzzle {
        case .horse:
            let tipC = L.nose == ink ? shade(H, 0.82) : L.nose
            c.ellipse(hx + rx + 0.4, hy + 1.0, 2.6, 2.0, H)
            c.ellipse(hx + rx + 1.6, hy + 1.6, 1.7, 1.5, tipC)
            c.set(hx + rx + 2.4, hy + 0.9, shade(tipC, 0.6))
            if L.horns == .nose {
                c.tri(hx + rx + 0.2, hy - 0.4, hx + rx + 2.6, hy - 0.2, hx + rx + 2.2, hy - 4.0, L.hornColor)
                c.tri(hx + rx - 1.6, hy - 1.2, hx + rx - 0.2, hy - 1.0, hx + rx - 0.6, hy - 2.8, L.hornColor)
            }
        case .trunk:
            c.ellipse(hx + rx - 0.2, hy + 1.0, 1.8, 1.8, H)
            c.line(hx + rx + 0.4, hy + 1.2, hx + rx + 1.6, hy + 4.0, H, thick: 2.0)
            c.line(hx + rx + 1.6, hy + 4.0, hx + rx + 2.8, hy + 4.4 + Double(p.frame % 2), H, thick: 1.8)
            if L.chunky { c.rect(Int(hx + rx - 0.6), Int(hy + 2.4), 2, 1, rgb(0xFFFBF0)) }
        case .snout:
            c.line(hx + rx - 1.0, hy + 0.6, hx + rx + 4.6, hy + 2.6, H, thick: 1.8)
            c.set(hx + rx + 4.6, hy + 2.4, L.nose)
        case .hippo:
            c.ellipse(hx + rx - 0.2, hy + 1.2, 3.0, 2.8, H)
            c.ellipse(hx + rx + 0.2, hy + 2.6, 2.6, 1.2, L.belly, only: H)
            c.set(hx + rx + 1.2, hy - 0.8, L.nose)
            c.set(hx + rx - 0.6, hy - 0.8, L.nose)
        case .bill:
            c.ellipse(hx + rx + 1.6, hy + 1.0, 3.2, 1.2, L.nose)
            c.set(hx + rx + 3.4, hy + 0.6, shade(L.nose, 0.6))
        case .koala:
            c.ellipse(hx + rx - 0.4, hy + 0.9, 1.4, 1.9, L.nose)
        case .lizard:
            c.ellipse(hx + rx + 0.2, hy + 0.7, 2.4, 1.7, H)
            c.ellipse(hx + 1.0, hy + 2.0, rx + 0.8, 0.8, L.belly, only: H)
            c.set(hx + rx + 1.6, hy - 0.1, L.nose)
            c.set(hx + rx + 0.8, hy + 1.6, shade(H, 0.6))
        case .croc:
            let x0 = Int(floor(hx + rx - 1)), y0 = Int(floor(hy - 0.3)), w = 6
            c.rect(x0, y0, w, 2, H)
            c.rect(x0, y0 + 2, w, 1, L.belly)
            for i in stride(from: 1, to: w, by: 2) { c.set(x0 + i, y0 + 2, rgb(0xFFFBF0)) }
            c.rect(x0 + w - 2, y0 - 1, 2, 1, H)
            c.set(x0 + w - 1, y0 - 1, L.nose)
        case .beak:
            c.ellipse(hx + rx - 0.2, hy + 0.6, 1.6, 1.5, H)
            c.set(hx + rx + 1.0, hy - 0.2, L.nose)
            c.set(hx + rx + 0.4, hy + 1.4, shade(H, 0.6))
        case .small:
            if s == .mouse {
                c.ellipse(hx + rx - 0.2, hy + 0.9, 1.6, 1.1, H)
                c.ellipse(hx + 2.2, hy + 1.5, 1.4, 1.0, L.belly)
                c.set(hx + rx + 1.2, hy + 0.5, L.nose)
            } else {
                c.ellipse(hx + rx * 0.58, hy + 1.4, 1.9, 1.3, L.belly)
                c.set(hx + rx - 0.3, hy + 0.2, L.nose)
            }
        case .long:
            c.ellipse(hx + rx + 0.3, hy + 1.1, 2.6, 1.4, H)
            c.ellipse(hx + 1.0, hy + 2.0, 3.6, 1.5, L.belly, only: H)
            c.ellipse(hx + rx + 0.6, hy + 1.9, 2.0, 0.7, L.belly, only: H)
            c.set(hx + rx + 2.6, hy + 0.6, L.nose)
        case .round:
            if L.pattern != .sheep { c.ellipse(hx + rx - 0.8, hy + 1.3, 1.9, 1.5, L.belly) }
            c.set(hx + rx + 0.2, hy + 0.4, L.nose)
            c.set(hx + rx - 0.8, hy + 0.4, L.nose)
        case .pig:
            let snout = shade(L.body, 0.9)
            c.ellipse(hx + rx + 0.2, hy + 1.0, 1.4, 1.8, snout)
            c.set(hx + rx + 0.6, hy + 0.3, L.dark)
            c.set(hx + rx + 0.6, hy + 1.6, L.dark)
        case .dog:
            c.ellipse(hx + rx + 0.4, hy + 1.3, 2.2, 1.4, L.belly)
            c.ellipse(hx + 1.0, hy + 2.2, 3.0, 1.3, L.belly, only: H)
            c.set(hx + rx + 2.0, hy + 0.5, rgb(0x2A1F2D))
            c.set(hx + rx + 1.0, hy + 0.5, rgb(0x2A1F2D))
        }

        if L.teeth && L.muzzle != .croc { c.rect(Int(hx + rx - 0.8), Int(hy + 2.4), 2, 2, rgb(0xFFFBF0)) }

        let ex = Int(floor(hx + rx * 0.3)), ey = Int(floor(hy - 1.0))

        // Face patterns.
        switch L.pattern {
        case .tabby:
            c.rect(Int(hx - 1), Int(top) + 1, 1, 2, L.dark, only: H)
            c.rect(Int(hx - 3), Int(top) + 2, 1, 2, L.dark, only: H)
        case .tiger:
            c.rect(Int(hx - 1), Int(top) + 1, 1, 2, L.dark, only: H)
            c.rect(Int(hx - 3), Int(top) + 1, 1, 3, L.dark, only: H)
            c.rect(Int(hx + 1), Int(top) + 1, 1, 1, L.dark, only: H)
            c.rect(Int(hx - 2), Int(hy + 1), 2, 1, L.dark, only: H)
        case .raccoon:
            c.rect(ex - 3, ey - 1, 6, 1, L.belly, only: H)
            c.rect(ex - 3, ey, 6, 2, L.dark, only: H)
        case .redPanda:
            c.ellipse(hx + 1.2, hy + 2.0, 2.8, 1.4, L.belly, only: H)
            c.set(ex, ey - 2, L.belly)
            c.set(ex + 1, ey - 2, L.belly)
            c.rect(ex - 1, ey + 2, 1, 2, L.dark)
        case .dog:
            c.set(ex, ey - 2, L.belly)
        case .zebra:
            c.rect(Int(hx - 2), Int(top) + 1, 1, Int(ry * 1.4), L.dark, only: H)
            c.rect(Int(hx), Int(top) + 1, 1, 2, L.dark, only: H)
        case .spots:
            c.set(Int(hx - 2), Int(top) + 2, L.dark, only: H)
            c.set(Int(hx), Int(top) + 1, L.dark, only: H)
        case .badger:
            c.line(hx - rx, hy - 2.2, hx + rx + 0.5, hy + 0.2, L.dark, thick: 1.6, only: H)
        case .mask:
            c.ellipse(Double(ex) + 0.6, Double(ey) + 0.8, 1.8, 1.6, L.dark, only: H)
        default:
            break
        }

        // Pig ears flop forward over the head.
        if L.ears == .floppy && L.muzzle == .pig {
            c.tri(hx - 2.6, top + 0.5, hx + 0.2, top + 0.1, hx + 0.4 + lean, top + 2.8, L.earColor)
            c.tri(hx - 3.8, top + 1.4, hx - 1.6, top + 0.8, hx - 3.6 + lean, top - 0.8, farEar)
        }

        // Eyes.
        let white = rgb(0xFFFFFF)
        let darkPatch = [Pattern.panda, .raccoon, .mask, .badger].contains(L.pattern)
        let colored = L.eye != ink
        let onDark = !colored && (darkPatch || luma(H) < 0.35)
        if L.pattern == .panda { c.ellipse(Double(ex) + 1.0, Double(ey) + 1.3, 1.8, 2.1, L.dark) }
        let eyeInk = onDark || luma(H) < 0.35 ? (colored ? L.eye : white) : L.eye
        let grey = rgb(0x8A8494)
        switch p.eyes {
        case .open where colored:
            c.rect(ex, ey, 2, 2, L.eye)
            c.set(ex + 1, ey + 1, eyeInk)
            c.set(ex, ey, white)
        case .open:
            if onDark {
                c.set(ex + 1, ey, white)
                c.set(ex, ey + 1, grey)
                if L.pattern != .panda { c.set(ex, ey, white) }
            } else {
                c.rect(ex, ey, 2, 2, L.eye)
                c.set(ex, ey, white)
            }
        case .closed:
            c.rect(ex, ey + 1, 2, 1, onDark ? grey : (luma(H) < 0.35 ? eyeInk : L.eye))
        case .happy:
            c.set(ex - 1, ey + 1, eyeInk)
            c.set(ex, ey, eyeInk)
            c.set(ex + 1, ey, eyeInk)
            c.set(ex + 2, ey + 1, eyeInk)
        case .wide:
            if onDark {
                c.rect(ex, ey - 1, 2, 3, white)
                c.set(ex + 1, ey, L.eye)
            } else {
                c.rect(ex, ey - 1, 2, 3, L.eye)
                c.set(ex, ey - 1, white)
            }
        case .dizzy:
            c.set(ex - 1, ey - 1, eyeInk)
            c.set(ex + 1, ey - 1, eyeInk)
            c.set(ex, ey, eyeInk)
            c.set(ex - 1, ey + 1, eyeInk)
            c.set(ex + 1, ey + 1, eyeInk)
        case .angry:
            c.rect(ex, ey + 1, 2, 1, eyeInk)
            c.set(ex - 1, ey - 1, eyeInk)
            c.set(ex, ey, eyeInk)
        }

        if p.blush { c.rect(ex - 2, ey + 2, 2, 1, rgb(0xFF9DB0)) }

        // Mouth.
        let fwd = L.muzzle == .long || L.muzzle == .dog
        let mx = Int(floor(hx + rx - (fwd ? -0.4 : 1.6))), my = Int(floor(hy + 2.2))
        let mouthDark = rgb(0x5A1F2A), tongue = rgb(0xFF7A8A)
        switch p.mouth {
        case .none: break
        case .open:
            c.rect(mx, my, 2, 2, mouthDark)
            c.set(mx, my + 1, tongue)
        case .chew:
            if p.frame % 2 == 0 { c.rect(mx, my, 2, 1, mouthDark) } else { c.rect(mx, my, 1, 2, mouthDark) }
        case .tongue:
            c.set(mx + 1, my + 1, tongue)
            c.set(mx + 1, my + 2, tongue)
        }

        if p.hat { hat(hx, top) }
    }

    func horns(_ k: HornKind, _ hx: Double, _ top: Double) {
        let hc = L.hornColor, far = shade(L.hornColor, 0.82)
        switch k {
        case .short:
            c.line(hx - 2.0, top + 0.8, hx - 3.0, top - 1.4, far, thick: 1.4)
            c.line(hx + 0.6, top + 0.6, hx + 1.4, top - 1.6, hc, thick: 1.4)
        case .curved:
            c.line(hx - 0.8, top + 0.6, hx - 2.4, top - 2.2, hc, thick: 1.5)
            c.line(hx - 2.4, top - 2.2, hx - 4.4, top - 1.6, hc, thick: 1.3)
        case .antlers:
            for (off, col) in [(-2.2, far), (0.0, hc)] {
                let bx = hx - 0.2 + off
                c.line(bx, top + 0.6, bx - 2.0, top - 4.6, col)
                c.line(bx - 0.8, top - 1.4, bx + 1.2, top - 3.6, col)
                c.line(bx - 1.5, top - 3.2, bx - 0.2, top - 5.8, col)
                c.line(bx - 2.0, top - 4.6, bx - 4.0, top - 5.4, col)
            }
        case .palm:
            for (off, col) in [(-2.4, far), (0.0, hc)] {
                let bx = hx - 0.4 + off
                c.line(bx, top + 0.6, bx - 1.0, top - 1.4, col, thick: 1.4)
                c.ellipse(bx - 2.2, top - 2.4, 2.6, 1.3, col)
                c.set(bx - 4.2, top - 3.8, col); c.set(bx - 2.4, top - 4.0, col); c.set(bx - 0.6, top - 3.6, col)
            }
        case .ossicones:
            c.line(hx - 2.0, top + 0.6, hx - 2.4, top - 2.0, far, thick: 1.2)
            c.disc(hx - 2.4, top - 2.3, 0.9, L.dark)
            c.line(hx + 0.4, top + 0.4, hx + 0.4, top - 2.2, hc, thick: 1.2)
            c.disc(hx + 0.4, top - 2.5, 0.9, L.dark)
        case .nose:
            break
        }
    }

    func hat(_ hx: Double, _ top: Double) {
        let red = rgb(0xE23B4A), white = rgb(0xFFFFFF)
        let hb = top + 0.4
        c.tri(hx - 3.6, hb + 0.5, hx + 3.0, hb + 0.5, hx - 1.6, hb - 4.6, red)
        c.tri(hx - 1.6, hb - 4.6, hx - 0.4, hb - 2.6, hx - 5.2, hb - 3.4, red)
        c.rect(Int(hx - 4), Int(hb), 8, 2, white)
        c.disc(hx - 5.3, hb - 3.4, 1.3, white)
    }

    // MARK: poses

    func stand(crouch: Bool, eat: Bool) {
        let legLen = crouch ? min(2.0, Double(L.legLen)) : Double(L.legLen)
        let bx = 16.0
        let by = G - legLen - L.bodyRy + 1 + Double(p.bob)
        let moving = p.frame < 8 && !crouch && !eat
        let ph = Double(p.frame) / 8 * 2 * .pi
        let backX = Int(floor(bx - L.bodyRx + 1.5)), frontX = Int(floor(bx + L.bodyRx - 4))
        let top = Int(floor(by))
        let g = Int(G)
        func gait(_ phase: Double) -> (Int, Int) {
            guard moving else { return (0, 0) }
            return (Int((1.5 * sin(phase)).rounded()), cos(phase) > 0.3 ? 1 : 0)
        }
        let g1 = gait(ph), g2 = gait(ph + .pi)
        legRect(backX + 2 + g2.0, top, g - g2.1, far: true)
        legRect(frontX + 2 + g1.0, top, g - g1.1, far: true)
        legRect(backX + g1.0, top, g - g1.1, far: false)
        legRect(frontX + g2.0, top, g - g2.1, far: false)

        let tailAngle = crouch ? 182.0 : (eat ? 140.0 : 145.0)
        let tailCurl = crouch ? -2.0 : -11.0
        tail(bx - L.bodyRx + 1.2, by - L.bodyRy * 0.5, angle: tailAngle, curl: tailCurl)

        c.ellipse(bx, by, L.bodyRx, L.bodyRy, L.body)
        if crouch {
            c.ellipse(bx - L.bodyRx * 0.45, by - 1.0 - Double(p.frame % 2), L.bodyRx * 0.55, L.bodyRy, L.body)
        }
        marks(bx, by, L.bodyRx, L.bodyRy, vertical: false)

        let hx: Double, hy: Double
        if eat {
            hx = bx + L.bodyRx + 2.0
            hy = G - L.headRy + 0.3
            c.ellipse(bx + L.bodyRx - 1.0, by - 0.5, 2.8, 2.8, L.body)
            c.ellipse((bx + L.bodyRx + hx) / 2, (by + hy) / 2, 2.6, 2.6, L.head)
        } else if crouch {
            hx = bx + L.bodyRx + 1.8
            hy = by - 1.2
        } else if lowHead {
            hx = bx + L.bodyRx + L.headRx * 0.55
            hy = by - (L.muzzle == .beak ? 0.2 : 1.0)
            c.ellipse(bx + L.bodyRx - 0.8, by - 0.2, 2.2, min(2.4, L.bodyRy * 0.8), L.head)
        } else if L.neck > 0 {
            hx = bx + L.bodyRx + 1.2 + L.neck * 0.5
            hy = by - L.bodyRy - 0.6 - L.neck
            c.line(bx + L.bodyRx - 2.2, by - L.bodyRy + 2.0, hx - 1.0, hy + 1.2, L.body, thick: 3.4)
            if L.pattern == .patches || L.pattern == .spots {
                c.rect(Int(hx - 2), Int(hy + 3), 1, 1, L.dark, only: L.body)
                c.rect(Int(hx - 3), Int(hy + 5), 2, 1, L.dark, only: L.body)
            }
        } else {
            hx = bx + L.bodyRx + 1.2
            hy = by - L.bodyRy - 0.6
            c.ellipse(bx + L.bodyRx - 1.8, by - L.bodyRy + 1.6, 2.6, 2.6, L.body)
        }
        head(hx, hy)
    }

    func sit() {
        let hry = L.ears == .long ? 5.0 : 4.4
        let hrx = L.chunky ? 5.0 : 4.4
        let hcX = 12.5, hcY = G - hry + 1
        let trx = L.bodyRy + (L.chunky ? 0.4 : 0)
        let tryy = L.bodyRx * 0.72
        let tx = 16.0
        let tcy = G - 2.5 - tryy + Double(p.bob)
        let g = Int(G)

        switch L.tail {
        case .thin: tail(hcX - 3.0, G - 1.2, angle: 185, curl: -16)
        case .bushy: tail(hcX - 2.5, G - 2.0, angle: 178, curl: -8)
        case .curly: tail(hcX - hrx + 1, hcY - 1.5, angle: 110, curl: 0)
        default: tail(hcX - hrx + 1, hcY + 0.5, angle: 180, curl: 0)
        }

        let flx = Int(floor(tx + trx - 2.6))
        if p.kind != .beg { legRect(flx - 1, Int(tcy), g, far: true) }

        c.ellipse(hcX, hcY, hrx, hry, L.body)
        c.ellipse(tx, tcy, trx, tryy, L.body)
        marks(tx, tcy, trx, tryy, vertical: true)
        if L.pattern == .panda {
            c.ellipse(hcX + 0.5, hcY + 1, hrx * 0.75, hry * 0.8, L.dark, only: L.body)
        } else if L.pattern == .tabby || L.pattern == .tiger || L.pattern == .zebra {
            c.rect(Int(hcX - 2), Int(hcY - 3), 1, 3, L.dark, only: L.body)
            c.rect(Int(hcX + 0.5), Int(hcY - 4), 1, 3, L.dark, only: L.body)
        } else if L.pattern == .sheep {
            c.disc(hcX - hrx + 0.5, hcY - 1, 1.6, L.body)
            c.disc(hcX - 1, hcY - hry + 0.4, 1.6, L.body)
        }

        // Back paw on the ground.
        c.rect(Int(hcX - 1), g - 1, 4, 2, L.leg)
        if let sock = L.sock { c.rect(Int(hcX - 1), g - 1, 4, 2, sock) }

        switch p.kind {
        case .sit:
            legRect(flx + 1, Int(tcy), g, far: false)
        case .beg:
            let up = p.frame % 2 == 0
            legLine(tx + 1.0, tcy - 1.0, tx + (up ? 4.5 : 3.5), tcy - (up ? 6.5 : 2.5), far: true)
            legLine(tx + 2.0, tcy - 0.5, tx + (up ? 4.0 : 5.5), tcy - (up ? 2.0 : 6.5), far: false)
        default:
            break
        }

        let hx = tx + 2.6
        let hy = tcy - tryy - L.headRy + 3.2 + (p.kind == .groom ? 1 : 0)
        head(hx, hy)
        if p.kind == .groom {
            legLine(tx + 1.5, tcy + 0.5, hx + 1.8, hy + 2.8 - Double(p.frame % 2), far: false)
        }
    }

    func lie() {
        let rx = L.bodyRx + 1.5
        let ry = L.bodyRy * 0.85 + (p.frame % 2 == 1 ? 0.45 : 0)
        let bx = 15.0, by = G - ry + 1.0
        let g = Int(G)
        switch L.tail {
        case .stub, .puff, .curly, .spiral: tail(bx - rx + 0.8, by - 0.5, angle: 180, curl: 0)
        default: break
        }
        c.ellipse(bx, by, rx, ry, L.body)
        marks(bx, by, rx, ry, vertical: false)
        let hx = bx + rx - 1.0, hy = G + 0.6 - L.headRy
        head(hx, hy)
        let pawX = Int(hx + L.headRx - 2.5)
        c.rect(pawX, g - 1, 3, 2, L.leg)
        if let sock = L.sock { c.rect(pawX, g - 1, 3, 2, sock) }
        wrappedTail(bx, rx)
    }

    func leap() {
        let bx = 16.0, by = G - 11.0
        let rx = L.bodyRx + 1.0, ry = L.bodyRy - 0.4
        legLine(bx - rx + 4, by + 0.5, bx - rx - 1.5, by + 5.5, far: true)
        legLine(bx + rx - 4, by + 0.5, bx + rx + 1.5, by + 4.5, far: true)
        tail(bx - rx + 1.2, by - ry * 0.4, angle: 172, curl: -3)
        c.ellipse(bx, by, rx, ry, L.body)
        marks(bx, by, rx, ry, vertical: false)
        legLine(bx - rx + 3, by + 1.0, bx - rx - 2.5, by + 4.0, far: false)
        legLine(bx + rx - 3, by + 1.0, bx + rx + 2.8, by + 3.0, far: false)
        let hx = bx + rx + 1.6, hy = by - ry + 0.2
        c.ellipse(bx + rx - 1.2, by - ry + 1.4, 2.4, 2.4, L.body)
        head(hx, hy)
    }

    func fall() {
        let bx = 16.0, by = G - 10.0 + Double(p.bob)
        let rx = L.bodyRx, ry = L.bodyRy
        let f = Double(p.frame % 2)
        legLine(bx - rx + 4.5, by + 1, bx - rx + 3.5 - f, by + 6.5, far: true)
        legLine(bx + rx - 4.5, by + 1, bx + rx - 3.5 + f, by + 6.5, far: true)
        tail(bx - rx + 1.2, by - ry * 0.5, angle: 120, curl: -6)
        c.ellipse(bx, by, rx, ry, L.body)
        marks(bx, by, rx, ry, vertical: false)
        legLine(bx - rx + 2.5, by + 1.5, bx - rx - 0.5 + f, by + 6.0, far: false)
        legLine(bx + rx - 2.5, by + 1.5, bx + rx + 0.5 - f, by + 6.0, far: false)
        let hx = bx + rx + 1.0, hy = by - ry - 0.8
        c.ellipse(bx + rx - 1.8, by - ry + 1.6, 2.6, 2.6, L.body)
        head(hx, hy, earsBack: true)
    }

    func dangle() {
        let k = [0.0, 1.0, 0.0, -1.0][p.frame % 4]
        let tx = 16.0
        let ty = 15.5 + (L.ears == .long ? 2.0 : 0)
        let trx = L.bodyRy + 0.2, tryy = L.bodyRx * 0.78
        legLine(tx - 1.5, ty + tryy - 1.5, tx - 2.5 + k, G - 0.5, far: true)
        legLine(tx + 1.5, ty - tryy + 3, tx + 3.0 - k, ty - tryy + 8.5, far: true)
        switch L.tail {
        case .thin:
            var yy = ty + tryy - 2
            for i in 0..<min(L.tailLen - 2, 8) {
                let xx = tx - trx + 1.0 + (Double(i) / 5) * (-1.5 + k)
                var col = L.tailColor
                if let r = L.tailRing, i % 3 == 2 { col = r }
                if L.tinyTail { c.set(xx, yy, col) } else { c.rect(Int(floor(xx)), Int(floor(yy)), 2, 2, col) }
                yy += 1.1
            }
        case .bushy:
            let radii = [1.4, 2.0, 2.4, 2.4, 2.0]
            for (i, r) in radii.enumerated() {
                var col = L.tailColor
                if let rc = L.tailRing, i % 2 == 1 { col = rc }
                if let t = L.tailTip, i >= 3 { col = t }
                c.disc(tx - trx + 0.5 + k * Double(i) * 0.3, ty + tryy - 2.5 + Double(i) * 1.4, r, col)
            }
        default:
            tail(tx - trx + 1.2, ty + tryy - 2.5, angle: 180, curl: 0)
        }
        c.ellipse(tx, ty, trx, tryy, L.body)
        marks(tx, ty, trx, tryy, vertical: true)
        legLine(tx + 0.5, ty + tryy - 1.5, tx + 1.5 - k, G - 0.5, far: false)
        legLine(tx + 2.5, ty - tryy + 3.5, tx + 4.0 + k, ty - tryy + 9, far: false)
        head(tx + 1.5, ty - tryy - L.headRy + 2.5, earsBack: true)
    }

    func stretch() {
        let backX = 11.0, backY = G - 9.0, frontX = 20.0, frontY = G - 5.0
        let r = L.bodyRy
        let g = Int(G)
        legRect(Int(backX) + 1, Int(backY), g, far: true)
        c.rect(Int(frontX) - 1, g - 2, 9, 1, L.legFar)
        tail(backX - r + 1.5, backY - r * 0.6, angle: 100, curl: -8)
        for i in 0...4 {
            let t = Double(i) / 4
            c.ellipse(backX + (frontX - backX) * t, backY + (frontY - backY) * t, r + 0.4, r - 0.2 + t * 0.2, L.body)
        }
        switch L.pattern {
        case .panda:
            c.ellipse(frontX, frontY, 2.5, r, L.dark, only: L.body)
            c.ellipse(backX - 1, backY + 1.5, 2.5, 2.5, L.dark, only: L.body)
        case .tabby, .tiger, .zebra:
            for dx in [0.0, 3.0, 6.0] {
                c.rect(Int(backX + dx), Int(backY - r + dx * 0.4) + 1, 1, 3, L.dark, only: L.body)
            }
        case .sheep:
            for i in 0...4 { c.disc(backX + Double(i) * 2.3, backY - r + 0.5 + Double(i) * 1.0, 1.5, L.body) }
        case .redPanda:
            c.ellipse(frontX - 1, frontY + 1.5, 3, 1.8, L.dark, only: L.body)
        default:
            c.ellipse(frontX, frontY + 1.5, 2.5, 1.8, L.belly, only: L.body)
        }
        legRect(Int(backX) - 1, Int(backY), g, far: false)
        c.rect(Int(frontX), g - 1, 10, 2, L.leg)
        if let sock = L.sock { c.rect(Int(frontX) + 6, g - 1, 4, 2, sock) }
        head(25.5, G - 6.5)
    }

    // MARK: snakes

    /// Legless body: slithers along the ground, coils up to sit or sleep.
    func serpent() {
        let r0 = L.bodyRy
        let belly = L.belly
        func blob(_ x: Double, _ y: Double, _ r: Double, _ i: Int) {
            var col = L.body
            if let ring = L.tailRing, i % 6 < 2 { col = ring }
            c.disc(x, y, r, col)
            c.disc(x, y + r * 0.55, r * 0.5, belly, only: col)
        }
        switch p.kind {
        case .sit, .beg, .groom, .lie:
            let asleep = p.kind == .lie
            let cx = 14.0
            let rings: [(Double, Double)] = asleep ? [(7.5, 0), (5.5, 1)] : [(7.5, 0), (6.0, 1), (4.5, 2)]
            var topY = G
            for (i, (rx, lvl)) in rings.enumerated() {
                let cy = G - r0 - 0.4 - lvl * (r0 * 1.6) + (i == rings.count - 1 ? Double(p.bob) : 0)
                c.ellipse(cx + lvl * 0.6, cy + 0.6, rx, r0 + 0.6, shade(L.body, 0.8))
                c.ellipse(cx + lvl * 0.6, cy, rx, r0 + 0.4, L.body)
                c.ellipse(cx + lvl * 0.6, cy + r0 * 0.6, rx - 1, 0.6, belly, only: L.body)
                if let ring = L.tailRing {
                    for dx in stride(from: -rx + 2, to: rx - 1, by: 3.0) {
                        c.rect(Int(cx + lvl * 0.6 + dx), Int(cy - r0), 1, Int(r0 * 1.4) + 1, ring, only: L.body)
                    }
                }
                topY = cy
            }
            if asleep {
                head(cx + 8.0, G - L.headRy + 0.4)
            } else {
                let sway = p.kind == .beg ? Double(p.frame % 2) : 0
                let nx = cx + 3.0, ny = topY - 0.5
                let hx = cx + 6.0 + sway, hy = topY - 6.0
                c.line(nx, ny, hx - 1.2, hy + 1.5, L.body, thick: r0 * 2)
                c.line(nx + 0.8, ny, hx - 0.4, hy + 2.0, belly, thick: 1, only: L.body)
                head(hx, hy)
            }
        case .dangle:
            let k = [0.0, 1.0, 0.0, -1.0][p.frame % 4]
            let n = 16
            for i in (0..<n).reversed() {
                let t = Double(i) / Double(n - 1)
                let x = 16 + 1.6 * sin(t * 3 * .pi + k)
                blob(x, 9 + t * 16, r0 * (0.4 + 0.6 * (1 - t)), i)
            }
            head(17, 6, earsBack: true)
        default:
            let lift: Double
            switch p.kind {
            case .leap: lift = 8
            case .fall: lift = 6
            default: lift = 0
            }
            let moving = p.frame < 8
            let ph = moving ? Double(p.frame) / 8 * 2 * .pi : 0
            let amp = p.kind == .crouch ? 0.6 : (moving ? 1.8 : 1.0)
            let baseY = G - r0 + 0.5 - lift + Double(p.bob)
            let x0 = 3.0, x1 = 26.0
            let n = 26
            var hx = x1, hy = baseY
            for i in 0..<n {
                let t = Double(i) / Double(n - 1)
                let x = x0 + (x1 - x0) * t
                let hump = max(0, sin(t * 2.4 * 2 * .pi - ph)) * amp * (0.4 + 0.6 * t)
                let y = baseY - hump
                let r = r0 * (0.35 + 0.65 * min(1, t * 2.2))
                blob(x, y, r, n - i)
                hx = x; hy = y
            }
            let eat = p.kind == .eat
            head(hx + 2.4, eat ? G - L.headRy + 0.3 : hy - 1.6)
        }
    }
}
