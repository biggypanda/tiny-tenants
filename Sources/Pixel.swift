import AppKit
import CoreGraphics

// Colors are stored as 0xRRGGBBAA. 0 means transparent.
@inline(__always) func rgb(_ hex: UInt32) -> UInt32 { (hex << 8) | 0xFF }
@inline(__always) func rgba(_ hex: UInt32, _ a: UInt32) -> UInt32 { (hex << 8) | (a & 0xFF) }

func shade(_ c: UInt32, _ f: Double) -> UInt32 {
    func ch(_ s: UInt32) -> UInt32 {
        let v = Double((c >> s) & 0xFF) * f
        return UInt32(max(0, min(255, v.rounded())))
    }
    return (ch(24) << 24) | (ch(16) << 16) | (ch(8) << 8) | (c & 0xFF)
}

let OUTLINE = rgb(0x2A1F2D)
let sRGB = CGColorSpace(name: CGColorSpace.sRGB)!

/// A tiny raster we paint pixel art into, then turn into a CGImage.
final class PixelCanvas {
    let w: Int
    let h: Int
    var px: [UInt32]

    init(_ w: Int, _ h: Int) {
        self.w = w
        self.h = h
        px = [UInt32](repeating: 0, count: w * h)
    }

    @inline(__always) func inside(_ x: Int, _ y: Int) -> Bool { x >= 0 && y >= 0 && x < w && y < h }
    @inline(__always) func get(_ x: Int, _ y: Int) -> UInt32 { inside(x, y) ? px[y * w + x] : 0 }

    func set(_ x: Int, _ y: Int, _ c: UInt32, only: UInt32? = nil) {
        guard inside(x, y) else { return }
        if let o = only, px[y * w + x] != o { return }
        px[y * w + x] = c
    }

    func set(_ x: Double, _ y: Double, _ c: UInt32, only: UInt32? = nil) {
        set(Int(floor(x)), Int(floor(y)), c, only: only)
    }

    func rect(_ x: Int, _ y: Int, _ rw: Int, _ rh: Int, _ c: UInt32, only: UInt32? = nil) {
        guard rw > 0, rh > 0 else { return }
        for yy in y..<(y + rh) {
            for xx in x..<(x + rw) { set(xx, yy, c, only: only) }
        }
    }

    func ellipse(_ cx: Double, _ cy: Double, _ rx: Double, _ ry: Double, _ c: UInt32, only: UInt32? = nil) {
        guard rx > 0, ry > 0 else { return }
        let x0 = Int(floor(cx - rx)), x1 = Int(ceil(cx + rx))
        let y0 = Int(floor(cy - ry)), y1 = Int(ceil(cy + ry))
        for y in y0...y1 {
            for x in x0...x1 {
                let dx = (Double(x) + 0.5 - cx) / rx
                let dy = (Double(y) + 0.5 - cy) / ry
                if dx * dx + dy * dy <= 1.0 { set(x, y, c, only: only) }
            }
        }
    }

    func disc(_ cx: Double, _ cy: Double, _ r: Double, _ c: UInt32, only: UInt32? = nil) {
        ellipse(cx, cy, r, r, c, only: only)
    }

    func line(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ c: UInt32, thick: Double = 1, only: UInt32? = nil) {
        let steps = max(1, Int(ceil(max(abs(x1 - x0), abs(y1 - y0)) * 2)))
        for i in 0...steps {
            let t = Double(i) / Double(steps)
            let x = x0 + (x1 - x0) * t
            let y = y0 + (y1 - y0) * t
            if thick <= 1.01 {
                set(x, y, c, only: only)
            } else if thick <= 2.01 {
                rect(Int(floor(x - 0.5)), Int(floor(y - 0.5)), 2, 2, c, only: only)
            } else {
                disc(x, y, thick / 2, c, only: only)
            }
        }
    }

    func tri(_ ax: Double, _ ay: Double, _ bx: Double, _ by: Double, _ cx: Double, _ cy: Double, _ c: UInt32, only: UInt32? = nil) {
        let minX = Int(floor(min(ax, bx, cx))), maxX = Int(ceil(max(ax, bx, cx)))
        let minY = Int(floor(min(ay, by, cy))), maxY = Int(ceil(max(ay, by, cy)))
        func edge(_ px: Double, _ py: Double, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) -> Double {
            (x1 - x0) * (py - y0) - (y1 - y0) * (px - x0)
        }
        for y in minY...maxY {
            for x in minX...maxX {
                let px = Double(x) + 0.5, py = Double(y) + 0.5
                let e0 = edge(px, py, ax, ay, bx, by)
                let e1 = edge(px, py, bx, by, cx, cy)
                let e2 = edge(px, py, cx, cy, ax, ay)
                if (e0 >= 0 && e1 >= 0 && e2 >= 0) || (e0 <= 0 && e1 <= 0 && e2 <= 0) {
                    set(x, y, c, only: only)
                }
            }
        }
    }

    /// Paint from ASCII rows. Characters missing from the palette are skipped.
    func stamp(_ rows: [String], _ ox: Int, _ oy: Int, _ pal: [Character: UInt32]) {
        for (j, row) in rows.enumerated() {
            for (i, ch) in row.enumerated() {
                if let c = pal[ch] { set(ox + i, oy + j, c) }
            }
        }
    }

    /// Adds a 1px outline around every painted pixel (4-neighbourhood).
    func outline(_ c: UInt32 = OUTLINE) {
        let src = px
        for y in 0..<h {
            for x in 0..<w where src[y * w + x] == 0 {
                var near = false
                if x > 0, src[y * w + x - 1] & 0xFF > 0x80 { near = true }
                else if x < w - 1, src[y * w + x + 1] & 0xFF > 0x80 { near = true }
                else if y > 0, src[(y - 1) * w + x] & 0xFF > 0x80 { near = true }
                else if y < h - 1, src[(y + 1) * w + x] & 0xFF > 0x80 { near = true }
                if near { px[y * w + x] = c }
            }
        }
    }

    func makeImage() -> CGImage {
        var bytes = [UInt8](repeating: 0, count: w * h * 4)
        for i in 0..<(w * h) {
            let c = px[i]
            let a = c & 0xFF
            if a == 0 { continue }
            let r = (c >> 24) & 0xFF, g = (c >> 16) & 0xFF, b = (c >> 8) & 0xFF
            bytes[i * 4] = UInt8(r * a / 255)
            bytes[i * 4 + 1] = UInt8(g * a / 255)
            bytes[i * 4 + 2] = UInt8(b * a / 255)
            bytes[i * 4 + 3] = UInt8(a)
        }
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        return CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: w * 4,
                       space: sRGB,
                       bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                       provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    }
}

/// Hit-testable sprite: image plus an opacity mask.
final class Sprite {
    let image: CGImage
    let mask: [Bool]
    let w: Int
    let h: Int

    init(_ c: PixelCanvas) {
        image = c.makeImage()
        mask = c.px.map { $0 & 0xFF > 0x40 }
        w = c.w
        h = c.h
    }

    func hit(_ x: Int, _ y: Int) -> Bool {
        x >= 0 && y >= 0 && x < w && y < h && mask[y * w + x]
    }
}
