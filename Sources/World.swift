import AppKit

/// A surface pets can stand on. win 0 = floor, otherwise a CGWindow number.
struct Seg {
    let win: Int
    var y: CGFloat
    var x0: CGFloat
    var x1: CGFloat
    func contains(_ x: CGFloat, pad: CGFloat = 0) -> Bool { x >= x0 - pad && x <= x1 + pad }
}

@MainActor
func pixelLayer() -> CALayer {
    let l = CALayer()
    l.magnificationFilter = .nearest
    l.minificationFilter = .nearest
    let none = NSNull()
    l.actions = ["contents": none, "position": none, "bounds": none, "transform": none,
                 "opacity": none, "hidden": none, "anchorPoint": none]
    return l
}

@MainActor
final class Particle {
    let layer = pixelLayer()
    var x: CGFloat, y: CGFloat, vx: CGFloat, vy: CGFloat
    var life: Double, maxLife: Double
    var g: CGFloat = 0
    var spin: CGFloat = 0, rot: CGFloat = 0
    var wobble: CGFloat = 0
    var phase = Double.random(in: 0...6.28)
    var drag: CGFloat = 0
    var grow: CGFloat = 0
    var killY: CGFloat?
    weak var orbitPet: Pet?
    var orbitA: CGFloat = 0

    init(x: CGFloat, y: CGFloat, vx: CGFloat, vy: CGFloat, life: Double) {
        self.x = x; self.y = y; self.vx = vx; self.vy = vy
        self.life = life; maxLife = life
    }
}

@MainActor
final class Bubble {
    let layer = pixelLayer()
    var life: Double
    init(life: Double) { self.life = life }
}

@MainActor
final class Item {
    let kind: ItemKind
    let layer = pixelLayer()
    var x: CGFloat, y: CGFloat, vx: CGFloat = 0, vy: CGFloat = 0
    var rot: CGFloat = 0
    var win: Int?
    var alive = true
    var bites = 3
    weak var eater: Pet?
    var age: Double = 0
    var held = false

    init(kind: ItemKind, x: CGFloat, y: CGFloat) {
        self.kind = kind; self.x = x; self.y = y
        layer.contents = Art.item(kind)
        layer.zPosition = 2
    }

    var isFood: Bool { kind != .ball }
    func size(_ s: CGFloat) -> CGSize {
        let img = Art.item(kind)
        return CGSize(width: CGFloat(img.width) * s, height: CGFloat(img.height) * s)
    }
    func hit(_ p: CGPoint, _ w: World) -> Bool {
        let sz = size(w.scale)
        return abs(p.x - x) < sz.width / 2 + 4 && p.y >= y - 4 && p.y <= y + sz.height + 4
    }
}

@MainActor
final class World {
    let root: CALayer
    var size = CGSize(width: 1280, height: 800)
    var floorY: CGFloat = 0
    var menuBarH: CGFloat = 30
    var origin = CGPoint.zero
    var mainHeight: CGFloat = 800
    var scale: CGFloat { CGFloat(Config.shared.petScale) }
    var k: CGFloat { scale / 3 }
    var g: CGFloat { 2400 * k }
    var margin: CGFloat { 13 * scale }

    var segs: [Seg] = []
    var winRects: [Int: CGRect] = [:]
    var winDelta: [Int: CGVector] = [:]
    var pets: [Pet] = []
    var items: [Item] = []
    var particles: [Particle] = []

    var mouse = CGPoint.zero
    var mouseVel = CGVector.zero
    var mouseSpeed: CGFloat = 0
    var time: Double = 0
    var frame = 0

    var laserOn: Bool { Config.shared.laserOn }
    var partyOn: Bool { Config.shared.partyOn }
    var snowOn: Bool { Config.shared.snowOn }
    var hatsOn: Bool { Config.shared.hatsOn }
    let laserLayer = pixelLayer()

    var callHold: Double = 0
    var calling = false
    var hovered: Pet?
    var hoveredItem: Item?
    var grabbedPet: Pet?
    var grabbedItem: Item?
    var dragging = false
    var downPoint = CGPoint.zero
    var suppressClick = false
    var dragSamples: [(Double, CGPoint)] = []
    var shakeCount = 0
    var lastShakeDir: CGFloat = 0

    var confettiT: Double = 0, snowT: Double = 0
    var chatterT: Double = 45
    var pendingSpawns: [(Double, PetEntry)] = []
    let myPID = getpid()

    init(root: CALayer) {
        self.root = root
        laserLayer.contents = Art.laser
        laserLayer.zPosition = 20
        laserLayer.isHidden = true
        root.addSublayer(laserLayer)
    }

    func configure(_ screen: NSScreen) {
        size = screen.frame.size
        origin = screen.frame.origin
        floorY = screen.visibleFrame.minY - screen.frame.minY
        menuBarH = screen.frame.maxY - screen.visibleFrame.maxY
        mainHeight = NSScreen.screens.first?.frame.height ?? size.height
    }

    var floorSeg: Seg { Seg(win: 0, y: floorY, x0: 0, x1: size.width) }
    var balls: [Item] { items.filter { $0.alive && $0.kind == .ball } }
    var wantsMouse: Bool { hovered != nil || hoveredItem != nil || grabbedPet != nil || grabbedItem != nil }

    // MARK: windows as platforms

    func refreshWindows() {
        winDelta = [:]
        guard let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else { return }
        var rects: [(Int, CGRect)] = []
        for w in info {
            guard (w[kCGWindowLayer as String] as? Int) == 0 else { continue }
            guard let pid = w[kCGWindowOwnerPID as String] as? Int32, pid != myPID else { continue }
            if let a = w[kCGWindowAlpha as String] as? Double, a < 0.1 { continue }
            guard let bd = w[kCGWindowBounds as String] as? NSDictionary,
                  let r = CGRect(dictionaryRepresentation: bd as CFDictionary) else { continue }
            guard r.width > 140, r.height > 80 else { continue }
            let num = w[kCGWindowNumber as String] as? Int ?? 0
            let ns = CGRect(x: r.minX - origin.x, y: mainHeight - r.maxY - origin.y, width: r.width, height: r.height)
            rects.append((num, ns))
        }
        var fresh: [Int: CGRect] = [:]
        for (n, r) in rects {
            fresh[n] = r
            if let o = winRects[n], o.minX != r.minX || o.maxY != r.maxY {
                winDelta[n] = CGVector(dx: r.minX - o.minX, dy: r.maxY - o.maxY)
            }
        }
        winRects = fresh

        var out: [Seg] = []
        let petH = CGFloat(Art.H) * scale
        let maxTop = size.height - menuBarH - petH * 0.9
        for (i, (n, r)) in rects.enumerated() {
            let y = r.maxY
            guard y < maxTop, y > floorY + 40 else { continue }
            var ranges: [(CGFloat, CGFloat)] = [(max(0, r.minX + 8), min(size.width, r.maxX - 8))]
            for j in 0..<i {
                let o = rects[j].1
                if o.minY < y + 50 * k && o.maxY > y - 4 {
                    ranges = subtract(ranges, o.minX - 6, o.maxX + 6)
                }
            }
            for rg in ranges where rg.1 - rg.0 > 50 * k {
                out.append(Seg(win: n, y: y, x0: rg.0, x1: rg.1))
            }
        }
        segs = out
    }

    private func subtract(_ rs: [(CGFloat, CGFloat)], _ a: CGFloat, _ b: CGFloat) -> [(CGFloat, CGFloat)] {
        var out: [(CGFloat, CGFloat)] = []
        for (x0, x1) in rs {
            if b <= x0 || a >= x1 { out.append((x0, x1)); continue }
            if a > x0 { out.append((x0, a)) }
            if b < x1 { out.append((b, x1)) }
        }
        return out
    }

    func landing(x: CGFloat, from py: CGFloat, to ny: CGFloat) -> Seg? {
        var best: Seg?
        for s in segs where s.contains(x) && py >= s.y - 0.5 && ny <= s.y {
            if best == nil || s.y > best!.y { best = s }
        }
        if best == nil && ny <= floorY { return floorSeg }
        return best
    }

    func surface(below x: CGFloat, _ y: CGFloat) -> CGFloat {
        var best = floorY
        for s in segs where s.contains(x) && s.y <= y + 1 && s.y > best { best = s.y }
        return best
    }

    func seg(win: Int?, x: CGFloat) -> Seg? {
        guard let win else { return nil }
        if win == 0 { return floorSeg }
        return segs.first { $0.win == win && $0.contains(x, pad: 4) }
    }

    func jumpTarget(for p: Pet) -> CGPoint? {
        var c: [CGPoint] = []
        for s in segs + [floorSeg] where s.win != p.win {
            let dy = s.y - p.y
            guard dy < 420 * k, dy > -700 * k else { continue }
            let lo = max(s.x0 + 25 * k, p.x - 600 * k), hi = min(s.x1 - 25 * k, p.x + 600 * k)
            guard hi > lo else { continue }
            c.append(CGPoint(x: CGFloat.random(in: lo...hi), y: s.y))
        }
        return c.randomElement()
    }

    func nearestFood(_ p: Pet) -> Item? {
        items.filter { $0.alive && $0.isFood && !$0.held && ($0.eater == nil || $0.eater === p) }
            .min { hypot($0.x - p.x, $0.y - p.y) < hypot($1.x - p.x, $1.y - p.y) }
    }

    // MARK: spawning

    /// Makes the live pets match Config.roster: spawns enabled entries, sends disabled ones away.
    func applyRoster() {
        let roster = Config.shared.roster
        let live = pets.filter { !$0.gone && $0.st != .leaving }
        var delay = 0.3
        for e in roster where e.enabled {
            if let p = live.first(where: { $0.id == e.id }) {
                if p.name != e.name { p.name = e.name; p.say(self, "Call me \(e.name) now!") }
                continue
            }
            if pendingSpawns.contains(where: { $0.1.id == e.id }) { continue }
            pendingSpawns.append((time + delay, e))
            delay += 0.6
        }
        let enabledIDs = Set(roster.filter { $0.enabled }.map { $0.id })
        for p in live where !enabledIDs.contains(p.id) { p.leave(self) }
        pendingSpawns.removeAll { !enabledIDs.contains($0.1.id) }
    }

    private func doSpawn(_ e: PetEntry) {
        let p = Pet(id: e.id, species: e.species, name: e.name, world: self)
        p.x = CGFloat.random(in: (size.width * 0.15)...(size.width * 0.85))
        p.y = size.height + 20
        p.st = .parachute
        p.win = nil
        pets.append(p)
    }

    func addItem(_ kind: ItemKind, x: CGFloat, y: CGFloat, vx: CGFloat = 0, vy: CGFloat = 0) {
        let it = Item(kind: kind, x: x, y: y)
        it.vx = vx; it.vy = vy
        root.addSublayer(it.layer)
        items.append(it)
    }

    func rainFood() {
        for i in 0..<7 {
            let kind = ItemKind.foods.randomElement()!
            addItem(kind, x: CGFloat.random(in: 80...(size.width - 80)), y: size.height + CGFloat(i) * 90 * k)
        }
        for p in pets { p.hunger = max(p.hunger, 0.8) }
        Sfx.play("Bottle", 0.6)
    }

    func throwBall() {
        if balls.count >= 3, let old = balls.first { removeItem(old) }
        let left = Bool.random()
        addItem(.ball, x: left ? 60 : size.width - 60, y: size.height * 0.6,
                vx: (left ? 1 : -1) * CGFloat.random(in: 500...800) * k, vy: 400 * k)
        Sfx.play("Pop")
    }

    /// Put all balls away (pets stop chasing them).
    func clearBalls() {
        let bs = balls
        for b in bs { removeItem(b) }
        if !bs.isEmpty {
            Sfx.play("Pop")
            pets.filter { !$0.gone }.randomElement()?.say(self, "But we were playing!", dur: 1.6)
        }
    }

    func removeItem(_ it: Item) {
        it.alive = false
        it.layer.removeFromSuperlayer()
        dust(it.x, it.y, n: 4)
    }

    // MARK: update

    func update(_ dt: Double) {
        time += dt
        frame += 1

        let m = NSEvent.mouseLocation
        let local = CGPoint(x: m.x - origin.x, y: m.y - origin.y)
        let d = CGFloat(max(dt, 0.001))
        let v = CGVector(dx: (local.x - mouse.x) / d, dy: (local.y - mouse.y) / d)
        mouseVel = CGVector(dx: mouseVel.dx * 0.7 + v.dx * 0.3, dy: mouseVel.dy * 0.7 + v.dy * 0.3)
        mouseSpeed = hypot(mouseVel.dx, mouseVel.dy)
        mouse = local

        let flags = NSEvent.modifierFlags
        if flags.contains(.control) && flags.contains(.option) { callHold += dt } else { callHold = 0; calling = false }
        if callHold > 0.35 && !calling {
            calling = true
            for p in pets { p.callToCursor(self) }
        }

        for s in pendingSpawns where s.0 <= time { doSpawn(s.1) }
        pendingSpawns.removeAll { $0.0 <= time }

        if frame % 2 == 0 { refreshWindows() } else { winDelta = [:] }

        hovered = grabbedPet == nil ? pets.last { $0.hit(mouse, self) } : nil
        hoveredItem = hovered == nil ? items.last { $0.alive && $0.hit(mouse, self) } : nil

        for p in pets { p.update(self, dt) }
        let gone = pets.filter { $0.gone }
        if !gone.isEmpty {
            for p in gone { p.removeLayers() }
            pets.removeAll { $0.gone }
        }

        updateItems(dt)
        ambient(dt)
        updateParticles(dt)

        laserLayer.isHidden = !laserOn
        if laserOn {
            let ls = scale * (1 + 0.15 * CGFloat(sin(time * 12)))
            laserLayer.bounds = CGRect(x: 0, y: 0, width: 9 * ls, height: 9 * ls)
            laserLayer.position = mouse
        }
    }

    private func updateItems(_ dt: Double) {
        let d = CGFloat(dt)
        for it in items where it.alive {
            it.age += dt
            let sz = it.size(scale)
            if it.held {
                it.x = mouse.x
                it.y = mouse.y - sz.height / 2
                it.win = nil
            } else {
                if let id = it.win {
                    if id != 0 {
                        if let dd = winDelta[id] { it.x += dd.dx; it.y += dd.dy }
                        if let s = segs.first(where: { $0.win == id && $0.contains(it.x) }) { it.y = s.y } else { it.win = nil }
                    } else {
                        it.y = floorY
                    }
                    if it.kind == .ball && it.win != nil {
                        it.vx *= pow(0.4, d)
                        if abs(it.vx) < 4 { it.vx = 0 }
                        it.x += it.vx * d
                        it.rot -= it.vx * d / (sz.width / 2)
                        if let id = it.win, id != 0, !segs.contains(where: { $0.win == id && $0.contains(it.x) }) { it.win = nil; it.vy = 0 }
                    }
                }
                if it.win == nil {
                    let py = it.y
                    it.vy -= g * d
                    it.x += it.vx * d
                    it.y += it.vy * d
                    if it.kind == .ball { it.rot -= it.vx * d / (sz.width / 2) } else { it.rot += it.vx * d * 0.01 }
                    if it.vy <= 0, let s = landing(x: it.x, from: py, to: it.y) {
                        it.y = s.y
                        let impact = -it.vy
                        if it.kind == .ball && impact > 160 * k {
                            it.vy = impact * 0.62
                            it.vx *= 0.92
                            if impact > 600 * k { Sfx.play("Pop", 0.3, gap: 0.15) }
                        } else {
                            it.vy = 0
                            it.win = s.win
                            if it.kind != .ball { it.vx = 0; it.rot = 0 }
                        }
                    }
                }
                let half = sz.width / 2
                if it.x < half { it.x = half; it.vx = abs(it.vx) * 0.7 }
                if it.x > size.width - half { it.x = size.width - half; it.vx = -abs(it.vx) * 0.7 }
                if it.kind == .ball && it.age > 45 { removeItem(it); continue }
            }
            it.layer.bounds = CGRect(origin: .zero, size: sz)
            it.layer.position = CGPoint(x: it.x.rounded(), y: (it.y + sz.height / 2).rounded())
            it.layer.transform = CATransform3DMakeRotation(it.rot, 0, 0, 1)
            if it.isFood {
                let sc = 0.55 + 0.15 * CGFloat(it.bites)
                it.layer.transform = CATransform3DScale(it.layer.transform, sc, sc, 1)
            }
        }
        items.removeAll { !$0.alive }
    }

    private func ambient(_ dt: Double) {
        if partyOn {
            confettiT -= dt
            while confettiT <= 0 {
                confettiT += 0.05 / max(0.15, Config.shared.effects)
                let p = emit(Art.confetti(Int.random(in: 0..<6)), x: CGFloat.random(in: 0...size.width), y: size.height,
                             vx: CGFloat.random(in: -40...40) * k, vy: -CGFloat.random(in: 60...150) * k, life: 9)
                p.wobble = 30 * k
                p.spin = CGFloat.random(in: -8...8)
                p.killY = floorY
            }
        }
        if snowOn {
            snowT -= dt
            while snowT <= 0 {
                snowT += 0.06
                let p = emit(Art.snow, x: CGFloat.random(in: 0...size.width), y: size.height,
                             vx: 0, vy: -CGFloat.random(in: 30...75) * k, life: 30, pixel: scale * CGFloat.random(in: 0.5...1))
                p.wobble = 18 * k
                p.killY = surface(below: p.x, size.height)
            }
        }
        let rate = Config.shared.chatterRate
        chatterT -= dt * (rate <= 0.01 ? 0 : 1)
        if chatterT <= 0 {
            let base = 150 - 138 * rate   // 150s ... 12s
            chatterT = Double.random(in: (base * 0.6)...(base * 1.4))
            if let p = pets.filter({ $0.calm }).randomElement() {
                p.say(self, Lines.chatter().randomElement()!)
            }
        }
    }

    // MARK: particles

    @discardableResult
    func emit(_ img: CGImage, x: CGFloat, y: CGFloat, vx: CGFloat = 0, vy: CGFloat = 0, life: Double, pixel: CGFloat? = nil) -> Particle {
        if particles.count > 420, let old = particles.first {
            old.layer.removeFromSuperlayer()
            particles.removeFirst()
        }
        let p = Particle(x: x, y: y, vx: vx, vy: vy, life: life)
        // Fewer effects: silently drop part of the particles (caller can still configure the object).
        if Double.random(in: 0..<1) >= Config.shared.effects { p.life = 0; return p }
        let s = pixel ?? scale
        p.layer.contents = img
        p.layer.bounds = CGRect(x: 0, y: 0, width: CGFloat(img.width) * s, height: CGFloat(img.height) * s)
        p.layer.zPosition = 5
        p.layer.position = CGPoint(x: x, y: y)
        root.addSublayer(p.layer)
        particles.append(p)
        return p
    }

    private func updateParticles(_ dt: Double) {
        let d = CGFloat(dt)
        for p in particles {
            p.life -= dt
            p.phase += dt * 3
            if let pet = p.orbitPet {
                p.orbitA += 5 * d
                let hx = pet.x + pet.facing * 6 * scale
                let hy = pet.y + CGFloat(Art.H) * scale * 0.72
                p.x = hx + cos(p.orbitA) * 9 * scale
                p.y = hy + sin(p.orbitA) * 3 * scale
                if pet.gone || pet.st != .dizzy { p.life = min(p.life, 0.15) }
            } else {
                p.vy -= p.g * d
                if p.drag > 0 { p.vx *= max(0, 1 - p.drag * d); p.vy *= max(0, 1 - p.drag * d) }
                p.x += p.vx * d + CGFloat(cos(p.phase)) * p.wobble * d
                p.y += p.vy * d
                if let ky = p.killY, p.y < ky { p.life = min(p.life, 0.4); p.vy = 0; p.vx = 0; p.wobble = 0; p.g = 0; p.y = ky }
            }
            p.rot += p.spin * d
            let frac = CGFloat(max(0, p.life / p.maxLife))
            p.layer.opacity = Float(min(1, frac * 3))
            let sc = 1 + p.grow * (1 - frac)
            var tr = CATransform3DMakeRotation(p.rot, 0, 0, 1)
            tr = CATransform3DScale(tr, sc, sc, 1)
            p.layer.transform = tr
            p.layer.position = CGPoint(x: p.x.rounded(), y: p.y.rounded())
        }
        for p in particles where p.life <= 0 { p.layer.removeFromSuperlayer() }
        particles.removeAll { $0.life <= 0 }
    }

    func heart(_ x: CGFloat, _ y: CGFloat) {
        let p = emit(Art.heart, x: x + CGFloat.random(in: -10...10) * k, y: y,
                     vx: CGFloat.random(in: -25...25) * k, vy: CGFloat.random(in: 60...100) * k, life: 1.3)
        p.wobble = 20 * k
    }

    func dust(_ x: CGFloat, _ y: CGFloat, n: Int) {
        for _ in 0..<n {
            let p = emit(Art.dust, x: x + CGFloat.random(in: -14...14) * k, y: y + 4 * k,
                         vx: CGFloat.random(in: -140...140) * k, vy: CGFloat.random(in: 20...90) * k, life: 0.55)
            p.drag = 4
            p.grow = 0.6
        }
    }

    func burst(_ x: CGFloat, _ y: CGFloat, img: CGImage? = nil, n: Int = 8) {
        for i in 0..<n {
            let a = CGFloat(i) / CGFloat(n) * .pi * 2
            let sp = CGFloat.random(in: 160...260) * k
            let p = emit(img ?? (i % 2 == 0 ? Art.star : Art.sparkle), x: x, y: y, vx: cos(a) * sp, vy: sin(a) * sp, life: 0.7)
            p.drag = 3
            p.spin = CGFloat.random(in: -6...6)
        }
    }

    func orbitStars(_ pet: Pet) {
        for i in 0..<3 {
            let p = emit(Art.star, x: pet.x, y: pet.y, life: 2.8, pixel: scale * 0.8)
            p.orbitPet = pet
            p.orbitA = CGFloat(i) * 2.1
        }
    }

    // MARK: mouse

    func mouseDown(_ p: CGPoint, clickCount: Int) {
        downPoint = p
        dragging = false
        suppressClick = false
        dragSamples = [(CACurrentMediaTime(), p)]
        if let pet = pets.last(where: { $0.hit(p, self) }) {
            grabbedPet = pet
            if clickCount >= 2 {
                pet.doubleClicked(self)
                suppressClick = true
            }
        } else if let it = items.last(where: { $0.alive && $0.hit(p, self) }) {
            grabbedItem = it
        }
    }

    func mouseDragged(_ p: CGPoint) {
        let now = CACurrentMediaTime()
        if let last = dragSamples.last {
            let dx = p.x - last.1.x
            let dt = now - last.0
            if dt > 0 {
                let vx = dx / CGFloat(dt)
                let dir: CGFloat = vx > 0 ? 1 : -1
                if abs(vx) > 900 * k && dir != lastShakeDir {
                    lastShakeDir = dir
                    shakeCount += 1
                    if shakeCount == 7, let pet = grabbedPet {
                        pet.dizzyOnLand = true
                        pet.say(self, "I'm so dizzy!")
                    }
                }
            }
        }
        dragSamples.append((now, p))
        if dragSamples.count > 10 { dragSamples.removeFirst() }
        if let pet = grabbedPet {
            if !dragging && hypot(p.x - downPoint.x, p.y - downPoint.y) > 5 {
                dragging = true
                shakeCount = 0
                pet.pickUp(self)
            }
        } else if let it = grabbedItem {
            dragging = true
            it.held = true
        }
    }

    func mouseUp(_ p: CGPoint) {
        let v = releaseVelocity()
        if let pet = grabbedPet {
            if dragging { pet.release(self, v) } else if !suppressClick { pet.clicked(self) }
        }
        if let it = grabbedItem {
            it.held = false
            it.win = nil
            it.vx = v.dx
            it.vy = v.dy
        }
        grabbedPet = nil
        grabbedItem = nil
        dragging = false
    }

    private func releaseVelocity() -> CGVector {
        guard let last = dragSamples.last else { return .zero }
        let old = dragSamples.last { last.0 - $0.0 >= 0.05 } ?? dragSamples.first!
        let dt = CGFloat(last.0 - old.0)
        guard dt > 0.001, CACurrentMediaTime() - last.0 < 0.12 else { return .zero }
        var v = CGVector(dx: (last.1.x - old.1.x) / dt, dy: (last.1.y - old.1.y) / dt)
        let sp = hypot(v.dx, v.dy), cap = 3200 * k
        if sp > cap { v = CGVector(dx: v.dx / sp * cap, dy: v.dy / sp * cap) }
        return v
    }

    // MARK: group actions

    func everyoneSleep() {
        for p in pets where p.grounded {
            p.goal = .wander
            p.enter(.sleep, Double.random(in: 20...40))
        }
        pets.randomElement()?.say(self, "Good night!")
    }

    func flipShow() {
        for (i, p) in pets.enumerated() where p.grounded {
            p.flipDelay = Double(i) * 0.25
        }
    }

    private var talkers: [Pet] { pets.filter { !$0.gone && $0.st != .leaving } }

    /// Make one pet (or a random one) say a text right now, ignoring the speech toggle.
    func sayNow(_ text: String, to id: UUID?) {
        let p = id.flatMap { i in talkers.first { $0.id == i } } ?? talkers.randomElement()
        p?.say(self, text, force: true)
    }

    func sayAll(_ text: String) {
        for (i, p) in talkers.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.15) { [weak self] in
                guard let self else { return }
                p.say(self, text, force: true)
            }
        }
    }

    func sendAllAway() {
        Config.shared.setAll(false)
    }

    func surprise() -> String {
        switch Int.random(in: 0..<6) {
        case 0: rainFood(); return "Food rain!"
        case 1: throwBall(); throwBall(); return "Ball show!"
        case 2: flipShow(); return "Flip show!"
        case 3: Config.shared.add(Species.allCases.randomElement()!); return "New friend!"
        case 4:
            burst(size.width / 2, size.height / 2, img: Art.heart, n: 16)
            for p in pets { p.say(self, Lines.friend.randomElement()!) }
            return "Love burst!"
        default:
            for _ in 0..<60 {
                let p = emit(Art.confetti(Int.random(in: 0..<6)), x: CGFloat.random(in: 0...size.width), y: size.height,
                             vx: CGFloat.random(in: -60...60) * k, vy: -CGFloat.random(in: 50...200) * k, life: 8)
                p.wobble = 30 * k; p.spin = 6; p.killY = floorY
            }
            flipShow()
            return "Confetti!"
        }
    }
}
