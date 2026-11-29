import AppKit

enum Goal {
    case wander, flee, item(Item), ball(Item), laser, cursor, friend(Pet), chase(Pet)
}

@MainActor
final class Pet {
    enum St { case idle, walk, sit, groom, sleep, stretch, eat, happy, dizzy, hunt, prep, air, dragged, parachute, dance, leaving }
    enum Air { case leap, fall, hop, thrown, flip, pounce }

    let id: UUID
    let species: Species
    var name: String
    /// 0 calm ... 1 wild, from the control panel.
    var act: Double { Config.shared.activity }
    let layer = pixelLayer()
    let shadow = pixelLayer()
    let gear = pixelLayer()
    var sprite: Sprite?

    var x: CGFloat = 0, y: CGFloat = 0, vx: CGFloat = 0, vy: CGFloat = 0
    var facing: CGFloat = 1
    var st: St = .idle
    var t: Double = 0, dur: Double = 2
    var anim = Double.random(in: 0...10)
    var win: Int? = 0
    var goal: Goal = .wander
    var goalTime: Double = 0
    var targetX: CGFloat = 0
    var walkOff = false
    var running = false
    var air: Air = .fall
    var rot: CGFloat = 0, spinRate: CGFloat = 0
    var squash: CGFloat = 0
    var hopVis: CGFloat = 0
    var walkFrame: Double = 0
    var blinkT = Double.random(in: 1...4), blinking: Double = 0
    var petMeter: Double = 0, hoverOff: Double = 10
    var heartT: Double = 0, fxT: Double = 0
    var clicks: [Double] = []
    var huntCD: Double = 4, jumpCD: Double = 0, thinkT: Double = 0
    var maxFall: CGFloat = 0, bounced = false, dizzyOnLand = false
    var pending = CGVector.zero, pendingAir: Air = .leap
    var hunger = Double.random(in: 0.1...0.4)
    var angryUntil: Double = -1
    var bubble: Bubble?
    var gone = false
    var greet = true
    var stuckT: Double = 0
    var flipDelay: Double = -1
    var chaseRounds = 0

    init(id: UUID, species: Species, name: String, world w: World) {
        self.id = id
        self.species = species
        self.name = name
        layer.anchorPoint = CGPoint(x: 0.5, y: 0.4)
        layer.zPosition = 3
        shadow.zPosition = 1
        gear.zPosition = 2
        shadow.contents = Art.shadow
        gear.isHidden = true
        w.root.addSublayer(shadow)
        w.root.addSublayer(gear)
        w.root.addSublayer(layer)
    }

    func removeLayers() {
        layer.removeFromSuperlayer()
        shadow.removeFromSuperlayer()
        gear.removeFromSuperlayer()
        bubble?.layer.removeFromSuperlayer()
    }

    var grounded: Bool {
        switch st {
        case .air, .dragged, .parachute, .leaving: return false
        default: return win != nil
        }
    }

    var calm: Bool {
        switch st {
        case .idle, .sit, .groom, .stretch: return true
        case .walk: if case .wander = goal { return true }; return false
        default: return false
        }
    }

    func enter(_ s: St, _ d: Double = 0) {
        st = s
        t = 0
        dur = d
        if s != .walk { hopVis = 0 }
    }

    // MARK: speech

    func say(_ w: World, _ text: String, dur: Double? = nil, force: Bool = false) {
        guard force || Config.shared.speechOn else { return }
        bubble?.layer.removeFromSuperlayer()
        let base = Config.shared.bubbleSeconds
        let life = max(dur ?? base, base * 0.5) + Double(text.count) * 0.04
        let b = Bubble(life: life)
        let img = Art.bubble(text)
        let bs = CGFloat(Config.shared.bubbleScale)
        b.layer.contents = img
        b.layer.anchorPoint = .zero
        b.layer.bounds = CGRect(x: 0, y: 0, width: CGFloat(img.width) * bs, height: CGFloat(img.height) * bs)
        b.layer.zPosition = 10
        w.root.addSublayer(b.layer)
        bubble = b
        placeBubble(w)
    }

    private func placeBubble(_ w: World) {
        guard let b = bubble else { return }
        let s = w.scale
        let sz = b.layer.bounds.size
        var bx = x + facing * 6 * s - 6 * CGFloat(Config.shared.bubbleScale)
        var by = y + hopVis + CGFloat(Art.H - 3) * s
        if st == .sleep { by = y + 14 * s }
        bx = min(max(4, bx), w.size.width - sz.width - 4)
        by = min(by, w.size.height - w.menuBarH - sz.height - 2)
        b.layer.position = CGPoint(x: bx.rounded(), y: by.rounded())
    }

    // MARK: update

    func update(_ w: World, _ dt: Double) {
        t += dt
        anim += dt
        goalTime += dt
        jumpCD -= dt
        huntCD -= dt
        thinkT -= dt
        hunger = min(1, hunger + dt / 300)
        squash = max(0, squash - CGFloat(dt) * 2.5)
        blinkT -= dt
        blinking -= dt
        if blinkT <= 0 { blinkT = Double.random(in: 2.5...5.5); blinking = 0.13 }

        switch st {
        case .dragged: dragTick(w, dt)
        case .air: airTick(w, dt)
        case .parachute: chuteTick(w, dt)
        case .leaving: leaveTick(w, dt)
        default: groundTick(w, dt)
        }

        if let b = bubble {
            b.life -= dt
            b.layer.opacity = Float(min(1, b.life * 4))
            if b.life <= 0 { b.layer.removeFromSuperlayer(); bubble = nil } else { placeBubble(w) }
        }
        render(w)
    }

    private func groundTick(_ w: World, _ dt: Double) {
        if st != .walk && st != .dance { hopVis = 0 }
        rot = 0
        guard follow(w) else { return }
        if flipDelay >= 0 {
            flipDelay -= dt
            if flipDelay < 0 { doFlip(w); return }
        }
        petting(w, dt)
        stimuli(w, dt)
        let k = w.k

        switch st {
        case .idle:
            lookAtCursor(w)
            if t > dur { decide(w) }
        case .walk:
            walkTick(w, dt)
        case .sit, .groom, .stretch:
            if st == .sit { lookAtCursor(w) }
            if t > dur {
                if st == .stretch { enter(.sit, Double.random(in: 2...4)) } else { decide(w) }
            }
        case .sleep:
            fxT -= dt
            if fxT <= 0 {
                fxT = 1.3
                let p = w.emit(Art.zzz, x: x + facing * 12 * k, y: y + 34 * k, vx: facing * 14 * k, vy: 34 * k, life: 2.2)
                p.wobble = 18 * k
                p.grow = 0.7
            }
            if t > dur {
                enter(.stretch, 1.8)
                let h = Calendar.current.component(.hour, from: Date())
                if h >= 6 && h < 11 { say(w, "Good morning!") }
            }
        case .eat:
            eatTick(w, dt)
        case .happy:
            if hoverOff > 1.3 && t > max(1.2, dur) { enter(.sit, Double.random(in: 2...4)) }
        case .dizzy:
            if t > dur { enter(.idle, 1) }
        case .hunt:
            facing = w.mouse.x >= x ? 1 : -1
            if t > dur { pounceAtCursor(w) }
        case .prep:
            if t > dur { launch(pending, pendingAir, w) }
        case .dance:
            danceTick(w, dt)
        default:
            break
        }
    }

    /// Keeps the pet glued to its window / floor. Returns false if it started falling.
    private func follow(_ w: World) -> Bool {
        guard let id = win else { fall(w); return false }
        if id == 0 {
            y = w.floorY
            x = min(max(x, w.margin), w.size.width - w.margin)
            return true
        }
        if let d = w.winDelta[id] { x += d.dx; y += d.dy }
        if let s = w.segs.first(where: { $0.win == id && $0.contains(x, pad: 4) }) {
            y = s.y
            return true
        }
        fall(w)
        return false
    }

    private func fall(_ w: World) {
        st = .air
        air = .fall
        win = nil
        vy = min(vy, 0)
        maxFall = 0
        bounced = false
        t = 0
    }

    private func lookAtCursor(_ w: World) {
        let dx = w.mouse.x - x
        if abs(dx) < 260 * w.k && abs(w.mouse.y - y) < 260 * w.k && abs(dx) > 10 { facing = dx > 0 ? 1 : -1 }
    }

    // MARK: stimuli

    private func petting(_ w: World, _ dt: Double) {
        let k = w.k
        let hov = w.hovered === self && w.grabbedPet == nil
        if hov {
            hoverOff = 0
            if w.mouseSpeed > 80 * k { petMeter = min(2.5, petMeter + dt * 2.4) }
        } else {
            hoverOff += dt
            petMeter = max(0, petMeter - dt * 0.7)
        }
        guard petMeter > 0.75 && hov && w.mouseSpeed > 50 * k else { return }
        switch st {
        case .idle, .sit, .groom, .stretch, .dizzy:
            enter(.happy, 1.5)
            if Bool.random() { say(w, Lines.petted.randomElement()!) }
        case .walk:
            guard case .wander = goal else { return }
            enter(.happy, 1.5)
        case .happy, .sleep:
            break
        default:
            return
        }
        heartT -= dt
        if heartT <= 0 {
            heartT = 0.3
            w.heart(x + facing * 8 * k, y + (st == .sleep ? 40 : 64) * k)
        }
        Sfx.play("Purr", 0.7, gap: 2.6)
    }

    private func stimuli(_ w: World, _ dt: Double) {
        let k = w.k
        let busy: Bool = { switch st { case .eat, .prep, .hunt, .dizzy: return true; default: return false } }()

        if w.partyOn {
            if st != .dance && !busy && !(st == .walk && isSeeking) { goal = .wander; running = false; enter(.dance) }
            return
        }
        if w.laserOn {
            if case .laser = goal { return }
            if busy { return }
            if st == .sleep && Double.random(in: 0...1) > dt * 1.5 { return }
            goal = .laser
            running = true
            goalTime = 0
            enter(.walk)
            if Double.random(in: 0...1) < 0.3 { say(w, "Laser!!", dur: 1.2) }
            return
        } else if case .laser = goal {
            goal = .wander; running = false; enter(.idle, 0.5)
        }

        if calm && huntCD <= 0 && w.mouseSpeed > 650 * k && w.hovered !== self && w.grabbedPet == nil {
            let dx = w.mouse.x - x, dy = w.mouse.y - y
            if abs(dx) < 380 * k && dy > -10 * k && dy < 160 * k {
                huntCD = Double.random(in: 5...10) * (1.6 - act)
                if Double.random(in: 0...1) < 0.25 + 0.6 * act {
                    facing = dx >= 0 ? 1 : -1
                    goal = .wander
                    enter(.hunt, Double.random(in: 0.6...1.2))
                    return
                }
            }
        }

        guard thinkT <= 0 else { return }
        thinkT = 0.4
        if hunger > 0.3 && (calm || st == .sleep || st == .happy), let f = w.nearestFood(self) {
            if st == .sleep { say(w, "Did someone say food?!") }
            goal = .item(f)
            running = true
            goalTime = 0
            enter(.walk)
            return
        }
        if calm, let b = w.balls.first(where: { abs($0.x - x) < 520 * k }), Double.random(in: 0...1) < 0.3 {
            goal = .ball(b)
            running = true
            goalTime = 0
            enter(.walk)
            if Bool.random() { say(w, "Ball!", dur: 1.2) }
        }
    }

    private var isSeeking: Bool {
        if case .wander = goal { return false }
        return true
    }

    // MARK: decisions

    func decide(_ w: World) {
        let k = w.k
        goal = .wander
        running = false
        walkOff = false
        goalTime = 0
        stuckT = 0
        let hour = Calendar.current.component(.hour, from: Date())
        let night = hour >= 23 || hour < 7
        let s = w.seg(win: win, x: x)
        let lo = (s?.x0 ?? 0) + 12 * k, hi = (s?.x1 ?? w.size.width) - 12 * k
        var opts: [(Double, () -> Void)] = []
        let aHi = act, aLo = 1 - act
        let slow = 1.6 - act

        opts.append((30 * (0.5 + aHi), {
            var tx = self.x + CGFloat.random(in: 80...380) * k * (Bool.random() ? 1 : -1)
            if self.win != 0 && Double.random(in: 0...1) < 0.12 {
                self.walkOff = true
            } else {
                tx = min(max(tx, lo), max(lo, hi))
            }
            self.targetX = min(max(tx, w.margin), w.size.width - w.margin)
            self.enter(.walk)
        }))
        opts.append((14 * (0.5 + aLo * 1.2), { self.enter(.sit, Double.random(in: 3...7) * slow) }))
        opts.append((8 * (0.6 + aLo), { self.enter(.groom, Double.random(in: 2.5...4.5)) }))
        opts.append(((night ? 45 : 5) * (0.4 + aLo * 1.4), { self.fxT = 0.5; self.enter(.sleep, Double.random(in: 12...30)) }))
        opts.append((4, { self.enter(.stretch, 1.8) }))
        opts.append((8 * (0.4 + aLo * 1.5), { self.enter(.idle, Double.random(in: 1.2...3) * slow) }))
        if let target = w.jumpTarget(for: self) { opts.append((14 * (0.2 + aHi * 1.8), { self.jump(to: target, w) })) }
        opts.append((5 * (0.1 + aHi * 2.5), {
            self.targetX = CGFloat.random(in: max(w.margin, lo)...min(w.size.width - w.margin, max(lo + 1, hi)))
            self.running = true
            self.enter(.walk)
        }))
        opts.append((4, { self.say(w, (Lines.species(self.species) + Lines.chatter()).randomElement()!); self.enter(.sit, 3) }))
        if let f = w.pets.filter({ $0 !== self && $0.grounded }).randomElement() {
            opts.append((7 * (0.4 + aHi), { self.goal = .friend(f); self.enter(.walk) }))
        }
        if let b = w.balls.first {
            opts.append((35, { self.goal = .ball(b); self.running = true; self.enter(.walk) }))
        }
        opts.append((2 * (0.05 + aHi * 3), { self.doFlip(w) }))

        let total = opts.reduce(0) { $0 + $1.0 }
        var r = Double.random(in: 0..<total)
        for (wt, f) in opts {
            if r < wt { f(); return }
            r -= wt
        }
        enter(.idle, 1)
    }

    private func endGoal(_ w: World) {
        goal = .wander
        running = false
        walkOff = false
        enter(.idle, Double.random(in: 0.5...1.5))
    }

    private func goalPoint(_ w: World) -> CGPoint? {
        let k = w.k
        switch goal {
        case .wander, .flee:
            return CGPoint(x: targetX, y: y)
        case .item(let it), .ball(let it):
            guard it.alive, !it.held else { return nil }
            return CGPoint(x: it.x, y: it.win != nil ? it.y : w.surface(below: it.x, it.y))
        case .laser:
            guard w.laserOn else { return nil }
            return CGPoint(x: w.mouse.x, y: w.surface(below: w.mouse.x, w.mouse.y + 4))
        case .cursor:
            return CGPoint(x: w.mouse.x, y: w.surface(below: w.mouse.x, w.mouse.y + 4))
        case .friend(let f), .chase(let f):
            guard !f.gone, f.win != nil else { return nil }
            return CGPoint(x: f.x - (f.x > x ? 46 : -46) * k, y: f.y)
        }
    }

    private func arriveDist(_ k: CGFloat) -> CGFloat {
        switch goal {
        case .wander, .flee: return 4
        case .item: return 22 * k
        case .ball: return 26 * k
        case .laser: return 18 * k
        case .cursor: return 36 * k
        case .friend: return 12 * k
        case .chase: return 34 * k
        }
    }

    private var goalLimit: Double {
        switch goal {
        case .ball: return 14
        case .chase: return 6
        case .laser: return 1e9
        default: return 20
        }
    }

    private func walkTick(_ w: World, _ dt: Double) {
        let k = w.k
        guard let tp = goalPoint(w) else { endGoal(w); return }
        let dx = tp.x - x, dy = tp.y - y
        let level = abs(dy) < 12 * k
        if level && abs(dx) < arriveDist(k) { arrive(w); return }
        if goalTime > goalLimit { endGoal(w); return }

        if !level && jumpCD <= 0 {
            if dy > 0 && dy < 430 * k && abs(dx) < 520 * k { jump(to: tp, w, prep: running ? 0.12 : 0.22); return }
            if dy < 0 && abs(dx) < 280 * k { jump(to: tp, w, prep: 0.15); return }
        }

        let speed = (running ? 2.7 : 1.0) * species.walkSpeed * k * CGFloat(0.6 + 0.9 * act)
        if abs(dx) > 2 { facing = dx >= 0 ? 1 : -1 }
        let d = CGFloat(dt)
        let mul: CGFloat
        if species.hops {
            let cycle = running ? 0.36 : 0.5
            walkFrame += dt / cycle
            let u = walkFrame.truncatingRemainder(dividingBy: 1)
            let airborne = u > 0.15 && u < 0.85
            hopVis = airborne ? CGFloat(sin((u - 0.15) / 0.7 * .pi)) * (running ? 18 : 12) * k : 0
            mul = airborne ? 1.45 : 0
        } else {
            walkFrame += dt * Double(speed / (5.5 * k))
            mul = 1
        }
        var nx = x + facing * speed * mul * d
        if level && abs(dx) < speed * mul * d { nx = tp.x }
        let allowOff = walkOff || dy < -12 * k
        if !allowOff, let s = w.seg(win: win, x: x) {
            let lo = s.x0 + 8 * k, hi = s.x1 - 8 * k
            if nx < lo || nx > hi {
                nx = min(max(nx, lo), hi)
                stuckT += dt
                if stuckT > 1.0 { stuckT = 0; endGoal(w); return }
            }
        }
        x = min(max(nx, w.margin), w.size.width - w.margin)
    }

    private func arrive(_ w: World) {
        let k = w.k
        switch goal {
        case .wander:
            enter(Double.random(in: 0...1) < 0.35 ? .sit : .idle, Double.random(in: 0.6...2.5))
        case .flee:
            goal = .wander
            running = false
            enter(.sit, 2)
        case .item(let it):
            if it.alive && (it.eater == nil || it.eater === self) {
                it.eater = self
                facing = it.x >= x ? 1 : -1
                if it.kind == species.favorite && it.bites == 3 { say(w, "My favorite!") } else if Double.random(in: 0...1) < 0.4 { say(w, "Nom nom!") }
                enter(.eat, 1.7)
                fxT = 0
            } else {
                say(w, "Hmph!", dur: 1.2)
                endGoal(w)
            }
        case .ball(let b):
            kick(b, w)
        case .laser:
            launch(CGVector(dx: facing * 150 * k, dy: 430 * k), .pounce, w)
            if Double.random(in: 0...1) < 0.2 { say(w, Lines.caught.randomElement()!, dur: 1.2) }
        case .cursor:
            goal = .wander
            running = false
            facing = w.mouse.x >= x ? 1 : -1
            enter(.happy, 2.5)
            w.heart(x, y + 60 * k)
        case .friend(let f):
            meet(f, w)
        case .chase(let f):
            say(w, Lines.caught.randomElement()!, dur: 1.4)
            w.heart((x + f.x) / 2, y + 50 * k)
            chaseRounds += 1
            if chaseRounds < 3 && f.grounded && Bool.random() {
                f.say(w, "Tag, you're it!", dur: 1.4)
                goal = .flee
                targetX = fleeX(w, from: f.x)
                running = true
                goalTime = 0
                f.goal = .chase(self)
                f.running = true
                f.goalTime = 0
                f.enter(.walk)
            } else {
                chaseRounds = 0
                goal = .wander
                running = false
                enter(.sit, 2.5)
            }
        }
    }

    private func fleeX(_ w: World, from fx: CGFloat) -> CGFloat {
        let dir: CGFloat = fx > x ? -1 : 1
        let s = w.seg(win: win, x: x)
        let lo = (s?.x0 ?? 0) + 20 * w.k, hi = (s?.x1 ?? w.size.width) - 20 * w.k
        return min(max(x + dir * CGFloat.random(in: 200...420) * w.k, max(lo, w.margin)), min(hi, w.size.width - w.margin))
    }

    private func meet(_ f: Pet, _ w: World) {
        let k = w.k
        facing = f.x > x ? 1 : -1
        w.heart((x + f.x) / 2, y + 50 * k)
        goal = .wander
        if f.calm || f.st == .sleep {
            f.facing = -facing
            f.goal = .wander
            f.enter(.sit, 2.5)
        }
        if Double.random(in: 0...1) < 0.45 && f.grounded && f.win == win {
            say(w, "Tag!", dur: 1.5)
            goal = .flee
            targetX = fleeX(w, from: f.x)
            running = true
            goalTime = 0
            enter(.walk)
            f.goal = .chase(self)
            f.running = true
            f.goalTime = 0
            f.enter(.walk)
        } else {
            say(w, Lines.friend.randomElement()!)
            enter(.sit, 2.5)
        }
    }

    private func kick(_ b: Item, _ w: World) {
        let k = w.k
        b.vx = facing * CGFloat.random(in: 380...700) * k
        b.vy = CGFloat.random(in: 380...760) * k
        b.win = nil
        Sfx.play("Pop", 0.8)
        w.dust(b.x, b.y, n: 3)
        if Double.random(in: 0...1) < 0.15 { say(w, "Goooal!", dur: 1.2) }
        launch(CGVector(dx: 0, dy: 320 * k), .hop, w)
    }

    private func eatTick(_ w: World, _ dt: Double) {
        let k = w.k
        guard case .item(let it) = goal, it.alive else { goal = .wander; enter(.idle, 0.5); return }
        fxT -= dt
        if fxT <= 0 {
            fxT = 0.16
            let p = w.emit(Art.crumb(it.kind.crumb), x: x + facing * 24 * k, y: y + 6 * k,
                           vx: CGFloat.random(in: -70...70) * k, vy: CGFloat.random(in: 80...170) * k, life: 0.6)
            p.g = 900 * k
        }
        guard t > dur else { return }
        it.bites -= 1
        hunger = max(0, hunger - 0.35)
        Sfx.play("Pop", 0.4)
        if it.bites <= 0 {
            it.eater = nil
            w.removeItem(it)
            if hunger < 0.2 {
                say(w, "So full!")
                goal = .wander
                enter(.happy, 2)
            } else if let next = w.nearestFood(self) {
                goal = .item(next)
                goalTime = 0
                enter(.walk)
            } else {
                goal = .wander
                enter(.happy, 1.5)
            }
        } else {
            enter(.eat, 1.7)
        }
    }

    private func danceTick(_ w: World, _ dt: Double) {
        let k = w.k
        if !w.partyOn { hopVis = 0; enter(.idle, 0.5); return }
        let beat = w.time / 0.42
        hopVis = CGFloat(abs(sin(beat * .pi))) * 9 * k
        facing = Int(beat / 4) % 2 == 0 ? 1 : -1
        fxT -= dt
        if fxT <= 0 {
            fxT = Double.random(in: 0.6...1.3)
            let p = w.emit(Art.note(Int.random(in: 0..<4)), x: x + CGFloat.random(in: -20...20) * k, y: y + 75 * k,
                           vx: CGFloat.random(in: -30...30) * k, vy: 80 * k, life: 1.6)
            p.wobble = 25 * k
        }
        if Double.random(in: 0...1) < dt * 0.16 * act { doFlip(w) }
    }

    // MARK: jumping & air

    private func ballistic(to p: CGPoint, _ w: World, extra: CGFloat) -> CGVector {
        let apex = max(y, p.y) + extra
        let vy0 = sqrt(2 * w.g * (apex - y))
        let t1 = vy0 / w.g
        let t2 = sqrt(max(0, 2 * (apex - p.y) / w.g))
        return CGVector(dx: (p.x - x) / max(0.2, t1 + t2), dy: vy0)
    }

    func jump(to p: CGPoint, _ w: World, prep: Double = 0.22) {
        let dx = p.x - x
        pending = ballistic(to: p, w, extra: 50 * w.k + abs(dx) * 0.12)
        pendingAir = .leap
        if abs(dx) > 2 { facing = dx >= 0 ? 1 : -1 }
        jumpCD = 1.2
        enter(.prep, prep)
    }

    private func pounceAtCursor(_ w: World) {
        let k = w.k
        let dx = w.mouse.x - x, dy = w.mouse.y - y
        if abs(dx) < 460 * k && dy > -30 * k && dy < 320 * k {
            pending = ballistic(to: CGPoint(x: w.mouse.x, y: y), w, extra: max(30 * k, dy + 10 * k))
            pendingAir = .pounce
            enter(.prep, 0.08)
        } else {
            enter(.sit, 2)
            say(w, "?", dur: 1)
        }
    }

    func launch(_ v: CGVector, _ a: Air, _ w: World) {
        if win != nil && a != .hop { w.dust(x, y, n: 3) }
        vx = v.dx
        vy = v.dy
        air = a
        win = nil
        maxFall = 0
        bounced = false
        st = .air
        t = 0
        hopVis = 0
        if a == .flip {
            spinRate = 2 * .pi / max(0.3, 2 * vy / w.g)
        } else if a != .thrown {
            spinRate = 0
            rot = 0
        }
    }

    private func airTick(_ w: World, _ dt: Double) {
        let k = w.k, d = CGFloat(dt)
        let py = y
        vy -= w.g * d
        if air == .thrown || air == .fall { vx *= (1 - 0.35 * d) }
        x += vx * d
        y += vy * d
        maxFall = max(maxFall, -vy)
        rot += spinRate * d
        let m = w.margin
        if x < m { x = m; vx = abs(vx) * 0.55; bonk(w) }
        if x > w.size.width - m { x = w.size.width - m; vx = -abs(vx) * 0.55; bonk(w) }
        if y > w.size.height + 200 * k { vy = min(vy, 0) }
        if vy <= 0, let s = w.landing(x: x, from: py, to: y) { land(s, w) }
    }

    private func bonk(_ w: World) {
        if abs(vx) > 500 * w.k {
            Sfx.play("Pop", 0.6)
            w.burst(x, y + 40 * w.k, n: 4)
        }
    }

    private func land(_ s: Seg, _ w: World) {
        let k = w.k
        let impact = -vy
        y = s.y
        if (air == .thrown || air == .fall) && impact > 950 * k && !bounced {
            bounced = true
            vy = impact * 0.3
            vx *= 0.6
            squash = 0.35
            y += 1
            w.dust(x, y, n: 6)
            Sfx.play("Pop", 0.6)
            return
        }
        win = s.win
        vx = 0
        vy = 0
        rot = 0
        spinRate = 0
        squash = min(0.38, impact / (2600 * k))
        if impact > 380 * k { w.dust(x, y, n: impact > 900 * k ? 8 : 4) }

        if dizzyOnLand || maxFall > 1700 * k {
            dizzyOnLand = false
            goal = .wander
            enter(.dizzy, 2.6)
            w.orbitStars(self)
            say(w, Lines.dizzy.randomElement()!)
            Sfx.play("Pop")
            return
        }
        if w.partyOn { enter(.dance); return }
        switch air {
        case .pounce:
            if case .laser = goal { enter(.walk); return }
            if hypot(w.mouse.x - x, w.mouse.y - (y + 20 * k)) < 90 * k {
                say(w, Lines.caught.randomElement()!, dur: 1.5)
                w.burst(x + facing * 20 * k, y + 20 * k)
            }
            enter(.sit, 2)
        case .thrown, .fall:
            goal = .wander
            if impact > 700 * k {
                enter(.sit, 1.5)
                if Double.random(in: 0...1) < 0.4 { say(w, Lines.landed.randomElement()!) }
            } else {
                enter(.idle, 0.5)
            }
        default:
            if isSeeking { enter(.walk) } else { enter(Double.random(in: 0...1) < 0.4 ? .sit : .idle, Double.random(in: 0.8...3)) }
        }
    }

    private func chuteTick(_ w: World, _ dt: Double) {
        let k = w.k, d = CGFloat(dt)
        let py = y
        y -= 85 * k * d
        x += CGFloat(cos(anim * 1.4)) * 22 * k * d
        x = min(max(x, w.margin), w.size.width - w.margin)
        rot = CGFloat(sin(anim * 1.4)) * 0.1
        guard y < w.size.height - w.menuBarH - 40 * k else { return }
        if let s = w.landing(x: x, from: py, to: y) {
            win = s.win
            y = s.y
            rot = 0
            let p = w.emit(Art.parachute, x: gear.position.x, y: gear.position.y, vx: -facing * 50 * k, vy: 20 * k, life: 1.2)
            p.g = 150 * k
            p.spin = 0.8
            squash = 0.2
            Sfx.play("Glass", 0.5)
            enter(.idle, 1.4)
            if greet { greet = false; say(w, "Hi! I'm \(name)!") }
        }
    }

    private func leaveTick(_ w: World, _ dt: Double) {
        let k = w.k, d = CGFloat(dt)
        y += 95 * k * d
        x += CGFloat(cos(anim * 1.3)) * 20 * k * d
        rot = CGFloat(sin(anim * 1.3)) * 0.08
        if y > w.size.height + 80 * k { gone = true }
    }

    private func dragTick(_ w: World, _ dt: Double) {
        let s = w.scale
        x = w.mouse.x - (16.5 - CGFloat(Art.W) / 2) * s * facing
        y = w.mouse.y - (CGFloat(Art.H) - 4) * s
        rot = min(max(-w.mouseVel.dx / 4000, -0.35), 0.35)
    }

    // MARK: interactions

    func clicked(_ w: World) {
        let k = w.k
        clicks = clicks.filter { w.time - $0 < 4 } + [w.time]
        if clicks.count >= 7 {
            clicks = []
            getAngry(w)
            return
        }
        switch st {
        case .air, .dragged, .parachute, .leaving:
            return
        case .sleep:
            say(w, Lines.wake.randomElement()!)
            goal = .wander
            launch(CGVector(dx: 0, dy: 520 * k), .hop, w)
        default:
            say(w, Lines.clickLines(species, name: name).randomElement()!)
            launch(CGVector(dx: 0, dy: 620 * k), .hop, w)
            for _ in 0..<3 {
                let p = w.emit(Art.sparkle, x: x + CGFloat.random(in: -30...30) * k, y: y + CGFloat.random(in: 20...70) * k,
                               vy: 40 * k, life: 0.6)
                p.grow = 0.5
            }
        }
        Sfx.play(species.voice, 0.8)
    }

    func doubleClicked(_ w: World) {
        guard st != .dragged && st != .parachute && st != .leaving else { return }
        doFlip(w)
    }

    func doFlip(_ w: World) {
        let k = w.k
        if st == .air {
            vy = max(vy, 760 * k)
            spinRate = 2 * .pi / max(0.3, 2 * vy / w.g)
            air = .flip
        } else {
            goal = .wander
            launch(CGVector(dx: facing * 40 * k, dy: 900 * k), .flip, w)
        }
        if Bool.random() { say(w, Lines.flip.randomElement()!, dur: 1.4) }
        w.burst(x, y + 30 * k, img: Art.sparkle, n: 6)
        Sfx.play("Pop", 0.7)
    }

    private func getAngry(_ w: World) {
        let k = w.k
        angryUntil = w.time + 5
        say(w, Lines.angry.randomElement()!)
        Sfx.play("Funk", 0.6)
        for _ in 0..<4 {
            let p = w.emit(Art.anger, x: x + facing * 10 * k + CGFloat.random(in: -15...15) * k, y: y + 70 * k,
                           vy: 30 * k, life: 0.9)
            p.grow = 0.8
        }
        guard grounded else { return }
        goal = .flee
        targetX = fleeX(w, from: w.mouse.x)
        running = true
        goalTime = 0
        enter(.walk)
    }

    func pickUp(_ w: World) {
        guard st != .leaving else { return }
        if st == .parachute {
            greet = false
            gear.isHidden = true
        }
        if case .item(let it) = goal, it.eater === self { it.eater = nil }
        goal = .wander
        running = false
        st = .dragged
        t = 0
        win = nil
        hopVis = 0
        if Double.random(in: 0...1) < 0.5 { say(w, Lines.drag.randomElement()!) }
        Sfx.play(species.voice, 0.6)
    }

    func release(_ w: World, _ v: CGVector) {
        guard st == .dragged else { return }
        let k = w.k
        launch(v, .thrown, w)
        let sp = hypot(v.dx, v.dy)
        if sp > 1400 * k {
            spinRate = (v.dx >= 0 ? -1 : 1) * min(16, sp / 220)
            Sfx.play("Blow", 0.5)
        } else {
            spinRate = 0
        }
        if sp > 2400 * k { dizzyOnLand = true }
    }

    func callToCursor(_ w: World) {
        guard grounded, st != .eat else { return }
        goal = .cursor
        running = true
        goalTime = 0
        enter(.walk)
        if Double.random(in: 0...1) < 0.5 { say(w, "Coming!", dur: 1.4) }
    }

    func leave(_ w: World) {
        guard st != .leaving else { return }
        if case .item(let it) = goal, it.eater === self { it.eater = nil }
        say(w, Lines.bye.randomElement()!)
        goal = .wander
        st = .leaving
        win = nil
        t = 0
        hopVis = 0
        Sfx.play("Glass", 0.5)
    }

    // MARK: rendering

    func hit(_ p: CGPoint, _ w: World) -> Bool {
        guard let sp = sprite, !gone else { return false }
        let s = w.scale
        let left = x - CGFloat(Art.W) * s / 2
        let bottom = y + hopVis
        var cx = (p.x - left) / s
        let cy = (p.y - bottom) / s
        if facing < 0 { cx = CGFloat(Art.W) - cx }
        let ix = Int(floor(cx)), iy = Art.H - 1 - Int(floor(cy))
        for dy in -1...1 {
            for dx in -1...1 where sp.hit(ix + dx, iy + dy) { return true }
        }
        return false
    }

    private func pose(_ w: World) -> Pose {
        var p = Pose()
        p.hat = w.hatsOn
        let blink = blinking > 0
        let slowTail = Int((sin(anim * 2.0) * 1.6).rounded())
        switch st {
        case .idle:
            p.eyes = blink ? .closed : .open
            p.tail = slowTail
        case .walk:
            if species.hops {
                let u = walkFrame.truncatingRemainder(dividingBy: 1)
                p.kind = u < 0.15 ? .crouch : (u < 0.85 ? .leap : .stand)
            } else {
                p.frame = Int(walkFrame) % 8
                if running { p.bob = (p.frame / 2) % 2 }
            }
            p.eyes = blink ? .closed : .open
            p.tail = running ? 2 : slowTail
        case .sit:
            p.kind = .sit
            p.eyes = blink ? .closed : .open
            p.tail = slowTail
        case .groom:
            p.kind = .groom
            p.frame = Int(anim * 5) % 2
            p.eyes = .closed
            p.mouth = .tongue
        case .sleep:
            p.kind = .lie
            p.frame = Int(anim * 0.9) % 2
            p.eyes = .closed
            p.blush = petMeter > 0.5
        case .stretch:
            p.kind = .stretch
            p.eyes = .closed
            p.mouth = (t > 0.4 && t < 1.5) ? .open : .none
            p.tail = slowTail
        case .eat:
            p.kind = .eat
            p.frame = Int(anim * 7) % 2
            p.mouth = .chew
            p.eyes = .happy
        case .happy:
            p.kind = .sit
            p.eyes = .happy
            p.blush = true
            p.tail = Int(anim * 9) % 2 == 0 ? 2 : -2
        case .dizzy:
            p.kind = .sit
            p.eyes = .dizzy
            p.mouth = .tongue
        case .hunt:
            p.kind = .crouch
            p.frame = Int(anim * 8) % 2
            p.eyes = .wide
            p.tail = Int(anim * 10) % 2 == 0 ? 1 : -1
        case .prep:
            p.kind = .crouch
            p.eyes = .wide
        case .air:
            switch air {
            case .leap, .pounce, .flip:
                p.kind = (vy > -150 * w.k || air == .flip) ? .leap : .fall
                p.eyes = air == .pounce ? .wide : .open
            case .hop:
                p.kind = vy > 0 ? .leap : .stand
                p.eyes = .happy
            case .thrown, .fall:
                p.kind = .fall
                p.frame = Int(anim * 10) % 2
                p.eyes = .wide
                p.mouth = .open
            }
        case .dragged:
            p.kind = .dangle
            p.frame = Int(anim * 9) % 4
            p.eyes = dizzyOnLand ? .dizzy : .wide
            p.mouth = Int(anim * 2) % 3 == 0 ? .open : .none
        case .parachute:
            p.kind = .dangle
            p.frame = Int(anim * 2.5) % 4
            p.eyes = blink ? .closed : .happy
        case .leaving:
            p.kind = .dangle
            p.frame = Int(anim * 2) % 4
            p.eyes = .happy
        case .dance:
            p.kind = .beg
            p.frame = Int(w.time / 0.42) % 2
            p.eyes = .happy
            p.mouth = .open
            p.tail = p.frame == 0 ? 2 : -2
        }
        if w.time < angryUntil && (p.eyes == .open || p.eyes == .closed) { p.eyes = .angry }
        return p
    }

    private func render(_ w: World) {
        let s = w.scale
        let sp = Art.pet(species, pose(w))
        if sp !== sprite {
            layer.contents = sp.image
            sprite = sp
        }
        let pw = CGFloat(Art.W) * s, ph = CGFloat(Art.H) * s
        layer.bounds = CGRect(x: 0, y: 0, width: pw, height: ph)
        let onGround = win != nil
        let sq = onGround ? squash : 0
        let sy = 1 - sq, sx = 1 + sq * 0.7
        layer.position = CGPoint(x: x.rounded(), y: (y + hopVis + 0.4 * ph * sy).rounded())
        var tr = CATransform3DMakeScale(facing * sx, sy, 1)
        if rot != 0 { tr = CATransform3DRotate(tr, rot, 0, 0, 1) }
        layer.transform = tr

        // shadow on the surface below
        let surf = win != nil ? y : w.surface(below: x, y)
        let height = max(0, y + hopVis - surf)
        let f = max(0.35, 1 - height / (500 * w.k))
        shadow.bounds = CGRect(x: 0, y: 0, width: 26 * s * f, height: 6 * s * f)
        shadow.position = CGPoint(x: x.rounded(), y: (surf + 1.5 * s).rounded())
        shadow.opacity = Float(f)
        shadow.isHidden = st == .sleep && false

        // parachute / balloon
        switch st {
        case .parachute:
            gear.isHidden = false
            gear.contents = Art.parachute
            gear.bounds = CGRect(x: 0, y: 0, width: 24 * s, height: 14 * s)
            gear.position = CGPoint(x: x.rounded(), y: (y + CGFloat(Art.H - 9) * s + 7 * s).rounded())
            gear.transform = CATransform3DMakeRotation(rot, 0, 0, 1)
        case .leaving:
            gear.isHidden = false
            gear.contents = Art.balloon
            gear.bounds = CGRect(x: 0, y: 0, width: 12 * s, height: 20 * s)
            gear.position = CGPoint(x: (x + facing * 2 * s).rounded(), y: (y + CGFloat(Art.H - 6) * s + 10 * s).rounded())
            gear.transform = CATransform3DMakeRotation(rot, 0, 0, 1)
        default:
            gear.isHidden = true
        }
    }
}
