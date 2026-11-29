import AppKit

final class OverlayPanel: NSPanel {
    init(frame: NSRect) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
        ignoresMouseEvents = true
        isFloatingPanel = true
        hidesOnDeactivate = false
        becomesKeyOnlyIfNeeded = true
        isMovable = false
    }
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
}

final class OverlayView: NSView {
    weak var app: AppDelegate?
    var world: World? { app?.world }

    override var isFlipped: Bool { false }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    private func pt(_ e: NSEvent) -> CGPoint { convert(e.locationInWindow, from: nil) }
    override func mouseDown(with e: NSEvent) { world?.mouseDown(pt(e), clickCount: e.clickCount) }
    override func mouseDragged(with e: NSEvent) { world?.mouseDragged(pt(e)) }
    override func mouseUp(with e: NSEvent) { world?.mouseUp(pt(e)) }
    override func rightMouseDown(with e: NSEvent) {
        if let menu = app?.contextMenu(at: pt(e)) { NSMenu.popUpContextMenu(menu, with: e, for: self) }
    }
}

final class ActionItem: NSMenuItem {
    private var handler: (() -> Void)?
    init(_ title: String, key: String = "", _ handler: @escaping () -> Void) {
        self.handler = handler
        super.init(title: title, action: #selector(fire), keyEquivalent: key)
        target = self
    }
    required init(coder: NSCoder) { fatalError() }
    @objc private func fire() { handler?() }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    var panel: OverlayPanel!
    var view: OverlayView!
    var world: World!
    var statusItem: NSStatusItem!
    var timer: Timer?
    var last = CACurrentMediaTime()
    var activity: NSObjectProtocol?
    let control = PanelController()
    let cfg = Config.shared
    private var checks: [(NSMenuItem, () -> Bool)] = []

    func applicationDidFinishLaunching(_ n: Notification) {
        let screen = NSScreen.screens.first!
        panel = OverlayPanel(frame: screen.frame)
        view = OverlayView(frame: CGRect(origin: .zero, size: screen.frame.size))
        let root = CALayer()
        view.layer = root
        view.wantsLayer = true
        view.app = self
        panel.contentView = view
        world = World(root: root)
        world.configure(screen)
        panel.orderFrontRegardless()

        cfg.world = world
        buildMenu()
        world.applyRoster()

        let tm = Timer(timeInterval: 1.0 / 60.0, target: self, selector: #selector(tick), userInfo: nil, repeats: true)
        RunLoop.main.add(tm, forMode: .common)
        timer = tm
        activity = ProcessInfo.processInfo.beginActivity(options: [.userInitiatedAllowingIdleSystemSleep], reason: "Tiny Tenants")
        NotificationCenter.default.addObserver(self, selector: #selector(screensChanged),
                                               name: NSApplication.didChangeScreenParametersNotification, object: nil)
        if cfg.showPanelOnLaunch {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in self?.control.show() }
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        control.show()
        return false
    }

    @objc func tick() {
        let now = CACurrentMediaTime()
        let dt = min(0.05, now - last)
        last = now
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        world.update(dt)
        CATransaction.commit()
        let want = world.wantsMouse
        if panel.ignoresMouseEvents == want { panel.ignoresMouseEvents = !want }
    }

    @objc func screensChanged() {
        guard let screen = NSScreen.screens.first else { return }
        panel.setFrame(screen.frame, display: true)
        view.frame = CGRect(origin: .zero, size: screen.frame.size)
        world.configure(screen)
    }

    // MARK: menus

    func buildMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = Art.pawIcon
        statusItem.button?.toolTip = "Tiny Tenants"
        let m = NSMenu()
        m.delegate = self
        m.addItem(ActionItem("⚙️  Control Panel…", key: ",") { [weak self] in self?.control.show() })
        m.addItem(.separator())

        let add = NSMenu()
        for cat in Category.allCases {
            let sub = NSMenu()
            for s in Species.allCases where s.category == cat {
                sub.addItem(ActionItem("\(s.emoji)  \(s.title)") { [weak self] in self?.cfg.add(s) })
            }
            let it = NSMenuItem(title: cat.rawValue, action: nil, keyEquivalent: "")
            it.submenu = sub
            add.addItem(it)
        }
        let addRoot = NSMenuItem(title: "➕  Add a pet", action: nil, keyEquivalent: "")
        addRoot.submenu = add
        m.addItem(addRoot)
        m.addItem(ActionItem("🎁  Surprise!") { [weak self] in
            guard let w = self?.world else { return }
            let msg = w.surprise()
            w.sayNow(msg, to: nil)
        })
        m.addItem(.separator())
        m.addItem(ActionItem("🍣  Rain food") { [weak self] in self?.world.rainFood() })
        m.addItem(ActionItem("⚽  Throw ball") { [weak self] in self?.world.throwBall() })
        m.addItem(ActionItem("🧹  Clear balls") { [weak self] in self?.world.clearBalls() })
        toggle(m, "🔴  Laser mode", { $0.laserOn }) { c, v in c.laserOn = v }
        toggle(m, "🪩  Party mode", { $0.partyOn }) { [weak self] c, v in
            c.partyOn = v
            if v { Sfx.play("Hero", 0.6); self?.world.sayNow("Partyyy!", to: nil) }
        }
        toggle(m, "❄️  Snow", { $0.snowOn }) { [weak self] c, v in
            c.snowOn = v
            if v { self?.world.sayNow("It's snowing!", to: nil) }
        }
        toggle(m, "🎅  Santa hats", { $0.hatsOn }) { c, v in c.hatsOn = v }
        toggle(m, "💬  Pets can talk", { $0.speechOn }) { c, v in c.speechOn = v }
        m.addItem(ActionItem("💤  Nap time") { [weak self] in self?.world.everyoneSleep() })
        m.addItem(ActionItem("🤸  Flip show") { [weak self] in self?.world.flipShow() })
        m.addItem(.separator())

        let sizeMenu = NSMenu()
        for (title, sc) in [("Extra small", 1.0), ("Small", 2.0), ("Medium", 3.0), ("Large", 4.0)] {
            let it = ActionItem(title) { [weak self] in self?.cfg.petScale = sc }
            checks.append((it, { [weak self] in self?.cfg.petScale == sc }))
            sizeMenu.addItem(it)
        }
        let sizeRoot = NSMenuItem(title: "📏  Size", action: nil, keyEquivalent: "")
        sizeRoot.submenu = sizeMenu
        m.addItem(sizeRoot)
        toggle(m, "🔊  Sounds", { $0.sound }) { c, v in c.sound = v }

        m.addItem(ActionItem("🎈  Send everyone home") { [weak self] in self?.cfg.setAll(false) })
        m.addItem(ActionItem("❓  How to play") { [weak self] in self?.showHelp() })
        m.addItem(.separator())
        m.addItem(ActionItem("Quit Tiny Tenants", key: "q") { NSApp.terminate(nil) })
        statusItem.menu = m
        refreshChecks()
    }

    func menuWillOpen(_ menu: NSMenu) { refreshChecks() }

    private func refreshChecks() {
        for (it, get) in checks { it.state = get() ? .on : .off }
    }

    private func toggle(_ m: NSMenu, _ title: String, _ get: @escaping (Config) -> Bool,
                        _ set: @escaping (Config, Bool) -> Void) {
        let c = cfg
        let it = ActionItem(title) { [weak self] in
            set(c, !get(c))
            self?.refreshChecks()
        }
        checks.append((it, { get(c) }))
        m.addItem(it)
    }

    func contextMenu(at p: CGPoint) -> NSMenu? {
        guard let w = world, let pet = w.pets.last(where: { $0.hit(p, w) }) else { return nil }
        let m = NSMenu()
        let head = NSMenuItem(title: "\(pet.species.emoji)  \(pet.name) (\(pet.species.title))", action: nil, keyEquivalent: "")
        head.isEnabled = false
        m.addItem(head)
        m.addItem(ActionItem("🍽  Feed") {
            w.addItem(pet.species.favorite, x: pet.x + pet.facing * 60 * w.k, y: pet.y + 160 * w.k)
            pet.hunger = 1
        })
        m.addItem(ActionItem("💕  Pet") {
            guard pet.grounded else { return }
            pet.goal = .wander
            pet.enter(.happy, 3)
            w.burst(pet.x, pet.y + 60 * w.k, img: Art.heart, n: 8)
            Sfx.play("Purr", 0.7)
        })
        m.addItem(ActionItem("🤸  Do a flip") { pet.doFlip(w) })
        m.addItem(ActionItem("💤  Sleep") {
            guard pet.grounded else { return }
            pet.goal = .wander
            pet.enter(.sleep, 30)
        })
        m.addItem(ActionItem("✏️  Rename…") { [weak self] in self?.rename(pet) })
        m.addItem(ActionItem("⚙️  Control Panel…") { [weak self] in self?.control.show() })
        m.addItem(.separator())
        m.addItem(ActionItem("🎈  Goodbye") { [weak self] in self?.cfg.setEnabled(pet.id, false) })
        return m
    }

    private func rename(_ pet: Pet) {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.messageText = "\(pet.species.emoji) New name"
        a.informativeText = "What should \(pet.name) be called?"
        let tf = NSTextField(frame: NSRect(x: 0, y: 0, width: 220, height: 24))
        tf.stringValue = pet.name
        a.accessoryView = tf
        a.addButton(withTitle: "OK")
        a.addButton(withTitle: "Cancel")
        a.window.initialFirstResponder = tf
        if a.runModal() == .alertFirstButtonReturn {
            let n = String(tf.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).prefix(20))
            if !n.isEmpty, let i = cfg.roster.firstIndex(where: { $0.id == pet.id }) {
                cfg.roster[i].name = n
                pet.say(world, "Call me \(n) now!", force: true)
            }
        }
    }

    private func showHelp() {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.messageText = "Tiny Tenants 🐾"
        a.informativeText = """
        • Click: they hop and talk
        • Double-click: they do a flip
        • Click and drag: pick them up by the scruff, then fling!
        • Shake while dragging: they get dizzy
        • Hover over them: they get petted and purr
        • Wiggle the cursor near them: they hunt and pounce
        • Hold ⌃ Control + ⌥ Option: everyone runs to your cursor
        • They climb onto window tops and ride along when you move the window
        • Right-click a pet: its own menu
        • Paw icon in the menu bar ➜ Control Panel: pets, motion and speech settings
        """
        a.addButton(withTitle: "Got it")
        a.runModal()
    }
}
