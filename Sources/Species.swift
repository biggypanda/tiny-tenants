import AppKit

enum EarKind { case pointy, bigPointy, round, long, floppy, mouse }
enum TailKind { case thin, bushy, stub, puff, curly }
enum MuzzleKind { case small, long, round, pig, dog }
enum Pattern { case none, panda, tabby, tiger, fox, raccoon, redPanda, sheep, dog }

enum Species: String, CaseIterable, Codable {
    case panda, cat, fox, bunny, dog, raccoon, redPanda, tiger, pig, sheep, mouse

    var title: String {
        switch self {
        case .panda: return "Panda"
        case .cat: return "Cat"
        case .fox: return "Fox"
        case .bunny: return "Bunny"
        case .dog: return "Dog"
        case .raccoon: return "Raccoon"
        case .redPanda: return "Red Panda"
        case .tiger: return "Tiger"
        case .pig: return "Pig"
        case .sheep: return "Sheep"
        case .mouse: return "Mouse"
        }
    }

    var emoji: String {
        switch self {
        case .panda: return "🐼"
        case .cat: return "🐱"
        case .fox: return "🦊"
        case .bunny: return "🐰"
        case .dog: return "🐶"
        case .raccoon: return "🦝"
        case .redPanda: return "🍁"
        case .tiger: return "🐯"
        case .pig: return "🐷"
        case .sheep: return "🐑"
        case .mouse: return "🐭"
        }
    }

    var favorite: ItemKind {
        switch self {
        case .panda, .redPanda, .sheep: return .bamboo
        case .cat, .raccoon: return .fish
        case .fox, .dog, .tiger: return .drumstick
        case .bunny, .pig, .mouse: return .carrot
        }
    }

    /// System sound used as this animal's "voice".
    var voice: String {
        switch self {
        case .panda, .redPanda: return "Bottle"
        case .cat, .raccoon: return "Tink"
        case .fox, .mouse: return "Ping"
        case .bunny, .pig: return "Frog"
        case .dog: return "Pop"
        case .tiger: return "Funk"
        case .sheep: return "Sosumi"
        }
    }

    var walkSpeed: CGFloat {
        switch self {
        case .panda, .sheep: return 46
        case .pig: return 52
        case .cat, .raccoon, .redPanda: return 66
        case .fox, .dog, .tiger: return 76
        case .bunny: return 70
        case .mouse: return 84
        }
    }

    var hops: Bool { self == .bunny }
}

struct Look {
    var body: UInt32, belly: UInt32, dark: UInt32, nose: UInt32, inner: UInt32, eye: UInt32
    var head: UInt32
    var leg: UInt32, legFar: UInt32, sock: UInt32?, sockFar: UInt32?, sockLen: Int
    var bodyRx: Double, bodyRy: Double, legLen: Int, headRx: Double, headRy: Double
    var ears: EarKind, tail: TailKind, muzzle: MuzzleKind, pattern: Pattern
    var earColor: UInt32
    var tailColor: UInt32, tailRing: UInt32?, tailTip: UInt32?, tailLen: Int
}

extension Species {
    var look: Look {
        func make(body: UInt32, belly: UInt32, dark: UInt32, nose: UInt32 = rgb(0x2A1F2D), inner: UInt32,
                  head: UInt32? = nil, leg: UInt32? = nil, sock: UInt32? = nil, sockLen: Int = 3,
                  rx: Double, ry: Double, legLen: Int, hrx: Double, hry: Double,
                  ears: EarKind, tail: TailKind, muzzle: MuzzleKind, pattern: Pattern,
                  earColor: UInt32? = nil, tailColor: UInt32? = nil, ring: UInt32? = nil, tip: UInt32? = nil, tailLen: Int = 8) -> Look {
            let lg = leg ?? body
            return Look(body: body, belly: belly, dark: dark, nose: nose, inner: inner, eye: rgb(0x2A1F2D),
                        head: head ?? body, leg: lg, legFar: shade(lg, lg == dark ? 0.75 : 0.82),
                        sock: sock, sockFar: sock.map { shade($0, 0.75) }, sockLen: sockLen,
                        bodyRx: rx, bodyRy: ry, legLen: legLen, headRx: hrx, headRy: hry,
                        ears: ears, tail: tail, muzzle: muzzle, pattern: pattern,
                        earColor: earColor ?? (head ?? body), tailColor: tailColor ?? body,
                        tailRing: ring, tailTip: tip, tailLen: tailLen)
        }
        switch self {
        case .panda:
            let dark = rgb(0x37323F)
            return make(body: rgb(0xF8F4EE), belly: rgb(0xFFFFFF), dark: dark, nose: dark, inner: dark, leg: dark,
                        rx: 8, ry: 5, legLen: 4, hrx: 5, hry: 4.5, ears: .round, tail: .stub, muzzle: .round, pattern: .panda,
                        earColor: dark)
        case .cat:
            return make(body: rgb(0xF5A94A), belly: rgb(0xFFE7C4), dark: rgb(0xCB6F27), nose: rgb(0xFF8DA1), inner: rgb(0xFFA9BA),
                        rx: 7.5, ry: 4, legLen: 5, hrx: 4.5, hry: 4, ears: .pointy, tail: .thin, muzzle: .small, pattern: .tabby,
                        ring: rgb(0xCB6F27))
        case .fox:
            let dark = rgb(0x3D2A22)
            return make(body: rgb(0xF07C30), belly: rgb(0xFFF6EC), dark: dark, inner: rgb(0xFFE2CC), sock: dark,
                        rx: 7.5, ry: 3.8, legLen: 6, hrx: 4.3, hry: 3.7, ears: .bigPointy, tail: .bushy, muzzle: .long, pattern: .fox,
                        tip: rgb(0xFFF6EC))
        case .bunny:
            return make(body: rgb(0xDDB792), belly: rgb(0xFFF5E9), dark: rgb(0xB58D66), nose: rgb(0xFF8DA1), inner: rgb(0xFFB5C4),
                        rx: 6.5, ry: 4.6, legLen: 3, hrx: 4.4, hry: 4, ears: .long, tail: .puff, muzzle: .small, pattern: .none)
        case .dog:
            return make(body: rgb(0xE39B4F), belly: rgb(0xFFF1DC), dark: rgb(0xB8702F), inner: rgb(0xFFF1DC),
                        rx: 7.5, ry: 4.2, legLen: 5, hrx: 4.6, hry: 4, ears: .pointy, tail: .curly, muzzle: .dog, pattern: .dog)
        case .raccoon:
            let dark = rgb(0x3A3742)
            return make(body: rgb(0x9C9AA8), belly: rgb(0xDCDAE2), dark: dark, inner: rgb(0xDCDAE2), sock: dark,
                        rx: 7.5, ry: 4.4, legLen: 4, hrx: 4.6, hry: 4, ears: .round, tail: .bushy, muzzle: .long, pattern: .raccoon,
                        ring: dark, tip: dark)
        case .redPanda:
            let dark = rgb(0x3B241E)
            return make(body: rgb(0xCB552B), belly: rgb(0xFFF2E6), dark: dark, inner: rgb(0xFFF2E6), leg: dark,
                        rx: 7.5, ry: 4.3, legLen: 4, hrx: 4.6, hry: 4.1, ears: .pointy, tail: .bushy, muzzle: .round, pattern: .redPanda,
                        ring: rgb(0xE9A36B))
        case .tiger:
            let dark = rgb(0x2A1F2D)
            return make(body: rgb(0xF59A3A), belly: rgb(0xFFF6EA), dark: dark, inner: rgb(0xFFF6EA),
                        rx: 8.5, ry: 4.6, legLen: 5, hrx: 5, hry: 4.3, ears: .round, tail: .thin, muzzle: .small, pattern: .tiger,
                        ring: dark, tailLen: 9)
        case .pig:
            return make(body: rgb(0xF7B3C2), belly: rgb(0xFFD3DC), dark: rgb(0xE07F98), nose: rgb(0xE07F98), inner: rgb(0xE07F98),
                        rx: 7.5, ry: 5, legLen: 3, hrx: 4.6, hry: 4.1, ears: .floppy, tail: .curly, muzzle: .pig, pattern: .none,
                        earColor: rgb(0xF29AAE))
        case .sheep:
            let face = rgb(0x4A4250)
            return make(body: rgb(0xF7F4EC), belly: rgb(0xFFFFFF), dark: face, nose: rgb(0x2A1F2D), inner: rgb(0xF3A9B7),
                        head: face, leg: face, rx: 7.5, ry: 4.8, legLen: 4, hrx: 4.0, hry: 3.6,
                        ears: .floppy, tail: .stub, muzzle: .round, pattern: .sheep, earColor: face)
        case .mouse:
            return make(body: rgb(0xB9B3C4), belly: rgb(0xEEE9F3), dark: rgb(0x8E879B), nose: rgb(0xFF8DA1), inner: rgb(0xFFB5C4),
                        rx: 6, ry: 3.6, legLen: 2, hrx: 3.9, hry: 3.5, ears: .mouse, tail: .thin, muzzle: .small, pattern: .none,
                        tailColor: rgb(0xF2A3B3), tailLen: 11)
        }
    }
}
