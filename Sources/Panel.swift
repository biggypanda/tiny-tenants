import SwiftUI
import AppKit

// MARK: - Retro theme

/// Y2K desktop look: pastel title bars, cream window bodies, thin ink outlines, hard shadows.
enum Retro {
    static let bg = Color(hex: 0xD98FCB)
    static let bgDeep = Color(hex: 0xC97BBB)
    static let ink = Color(hex: 0x2B2540)
    static let cream = Color(hex: 0xF4EFE6)
    static let paper = Color(hex: 0xFFFDF8)
    static let yellow = Color(hex: 0xFBE38E)
    static let cyan = Color(hex: 0x7FD6F2)
    static let green = Color(hex: 0x8FD694)
    static let pink = Color(hex: 0xF7A6C8)
    static let lilac = Color(hex: 0xC9B6F2)
    static let red = Color(hex: 0xE9574F)
    static let mono = Font.system(size: 12, weight: .bold, design: .monospaced)
    static let monoSmall = Font.system(size: 10, weight: .bold, design: .monospaced)
    static let body = Font.system(size: 13, weight: .medium, design: .rounded)
    static let caption = Font.system(size: 11, weight: .medium, design: .rounded)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

/// A retro "program window": colored title bar with _ + × boxes, cream body.
struct RetroWindow<Content: View>: View {
    let title: String
    var color: Color = Retro.yellow
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Text(title.uppercased()).font(Retro.mono).foregroundStyle(Retro.ink).tracking(1.2)
                Spacer()
                ForEach(["minus", "plus", "xmark"], id: \.self) { s in
                    Image(systemName: s)
                        .font(.system(size: 8, weight: .heavy))
                        .foregroundStyle(Retro.ink)
                        .frame(width: 16, height: 14)
                        .background(Retro.cream)
                        .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.2))
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 26)
            .background(color)
            Rectangle().fill(Retro.ink).frame(height: 1.5)
            VStack(alignment: .leading, spacing: 10) { content }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Retro.cream)
        }
        .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.5))
        .background(Rectangle().fill(Retro.ink).offset(x: 4, y: 4))
    }
}

struct RetroButtonStyle: ButtonStyle {
    var color: Color = Retro.paper
    func makeBody(configuration: Configuration) -> some View {
        let down = configuration.isPressed
        configuration.label
            .font(Retro.body)
            .foregroundStyle(Retro.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color)
            .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.3))
            .background(Rectangle().fill(Retro.ink).offset(x: down ? 0 : 2, y: down ? 0 : 2))
            .offset(x: down ? 2 : 0, y: down ? 2 : 0)
    }
}

/// Square checkbox toggle.
struct RetroToggle: View {
    let title: String
    @Binding var isOn: Bool
    var body: some View {
        Button { isOn.toggle() } label: {
            HStack(spacing: 8) {
                ZStack {
                    Rectangle().fill(isOn ? Retro.green : Retro.paper)
                    if isOn { Image(systemName: "checkmark").font(.system(size: 10, weight: .black)).foregroundStyle(Retro.ink) }
                }
                .frame(width: 16, height: 16)
                .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.3))
                Text(title).font(Retro.body).foregroundStyle(Retro.ink)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// On/off pill switch.
struct RetroSwitch: View {
    @Binding var isOn: Bool
    var body: some View {
        Button { isOn.toggle() } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Rectangle().fill(isOn ? Retro.green : Retro.paper).frame(width: 40, height: 18)
                Rectangle().fill(isOn ? Retro.ink : Retro.pink).frame(width: 14, height: 12).padding(.horizontal, 3)
            }
            .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.3))
            .animation(.easeOut(duration: 0.12), value: isOn)
        }
        .buttonStyle(.plain)
    }
}

/// Chunky progress-bar slider, like a loading bar.
struct RetroSlider: View {
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...1
    var fill: Color = Retro.pink
    var body: some View {
        GeometryReader { g in
            let t = (value - range.lowerBound) / (range.upperBound - range.lowerBound)
            let w = g.size.width
            ZStack(alignment: .leading) {
                Rectangle().fill(Retro.paper)
                // striped fill
                HStack(spacing: 2) {
                    ForEach(0..<max(1, Int(w * t / 6)), id: \.self) { _ in Rectangle().fill(fill).frame(width: 4) }
                }
                .padding(.horizontal, 3)
                .frame(width: max(0, w * t), alignment: .leading)
                .clipped()
                Rectangle().fill(Retro.ink).frame(width: 6, height: 20).offset(x: max(0, min(w - 6, w * t - 3)))
            }
            .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.3))
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { v in
                let f = min(max(v.location.x / w, 0), 1)
                value = range.lowerBound + f * (range.upperBound - range.lowerBound)
            })
        }
        .frame(height: 16)
    }
}

/// Row of chips that acts like a segmented picker.
struct RetroChips<T: Hashable>: View {
    let options: [(String, T)]
    @Binding var selection: T
    var color: Color = Retro.cyan
    var body: some View {
        HStack(spacing: 6) {
            ForEach(options.indices, id: \.self) { i in
                let (label, v) = options[i]
                Button(label) { selection = v }
                    .buttonStyle(RetroButtonStyle(color: selection == v ? color : Retro.paper))
            }
        }
    }
}

struct RetroField: View {
    let placeholder: String
    @Binding var text: String
    var onSubmit: () -> Void = {}
    var body: some View {
        TextField(placeholder, text: $text)
            .textFieldStyle(.plain)
            .font(Retro.body)
            .foregroundStyle(Retro.ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(Retro.paper)
            .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.3))
            .onSubmit(onSubmit)
    }
}

struct LabelRow: View {
    let title: String
    let value: String
    var body: some View {
        HStack {
            Text(title).font(Retro.body).foregroundStyle(Retro.ink)
            Spacer()
            Text(value).font(Retro.monoSmall).foregroundStyle(Retro.ink.opacity(0.7))
        }
    }
}

/// Scattered sparkles behind the windows.
struct Sparkles: View {
    private let stars: [(CGFloat, CGFloat, CGFloat, Color)] = [
        (0.06, 0.05, 18, Retro.yellow), (0.93, 0.08, 14, Retro.cyan), (0.04, 0.42, 12, Retro.cyan),
        (0.96, 0.38, 20, Retro.yellow), (0.08, 0.78, 16, Retro.red), (0.92, 0.72, 12, Retro.ink),
        (0.5, 0.97, 14, Retro.yellow), (0.97, 0.95, 18, Retro.pink)]
    var body: some View {
        GeometryReader { g in
            ForEach(stars.indices, id: \.self) { i in
                let s = stars[i]
                Image(systemName: "sparkle")
                    .font(.system(size: s.2, weight: .bold))
                    .foregroundStyle(s.3)
                    .position(x: g.size.width * s.0, y: g.size.height * s.1)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Sprites

/// Pixel sprite preview for SwiftUI.
@MainActor
func spriteImage(_ s: Species, _ kind: PoseKind = .sit, eyes: Eyes = .open) -> NSImage {
    var p = Pose()
    p.kind = kind
    p.eyes = eyes
    let img = Art.pet(s, p).image
    return NSImage(cgImage: Art.upscale(img, 4), size: NSSize(width: img.width * 2, height: img.height * 2))
}

struct PixelImage: View {
    let image: NSImage
    var height: CGFloat = 44
    var body: some View {
        Image(nsImage: image)
            .interpolation(.none)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: height)
    }
}

// MARK: - Root

enum PanelTab: String, CaseIterable { case pets = "Pets", motion = "Motion", speech = "Speech" }

struct PanelView: View {
    @EnvironmentObject var cfg: Config
    @State private var tab: PanelTab = .pets

    var body: some View {
        ZStack {
            Retro.bg.ignoresSafeArea()
            Sparkles()
            ScrollView {
                VStack(spacing: 18) {
                    header
                    switch tab {
                    case .pets: AnimalsTab()
                    case .motion: MotionTab()
                    case .speech: SpeechTab()
                    }
                }
                .padding(.horizontal, 26)
                .padding(.top, 34)
                .padding(.bottom, 26)
            }
            .scrollIndicators(.never)
        }
        .frame(minWidth: 600, minHeight: 640)
        .environment(\.colorScheme, .light)
    }

    private var header: some View {
        RetroWindow(title: "tiny_tenants.exe", color: Retro.yellow) {
            HStack(spacing: 14) {
                PixelImage(image: spriteImage(cfg.roster.first(where: { $0.enabled })?.species ?? .panda, .stand, eyes: .happy), height: 54)
                VStack(alignment: .leading, spacing: 4) {
                    Text("HEY, CUTE!").font(.system(size: 22, weight: .heavy, design: .monospaced)).foregroundStyle(Retro.ink)
                    Text("\(cfg.roster.filter { $0.enabled }.count) tiny tenants live on your screen")
                        .font(Retro.caption).foregroundStyle(Retro.ink.opacity(0.75))
                }
                Spacer()
            }
            HStack(spacing: 8) {
                ForEach(PanelTab.allCases, id: \.self) { t in
                    Button(t.rawValue.uppercased()) { tab = t }
                        .buttonStyle(RetroButtonStyle(color: tab == t ? Retro.pink : Retro.paper))
                }
                Spacer()
            }
        }
    }
}

// MARK: - Pets

struct AnimalsTab: View {
    @EnvironmentObject var cfg: Config
    @State private var query = ""
    @State private var category: Category? = nil
    private let cols = [GridItem(.adaptive(minimum: 84), spacing: 8)]

    private var shown: [Species] {
        Species.allCases.filter { s in
            (category == nil || s.category == category) &&
            (query.isEmpty || s.title.localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            RetroWindow(title: "add_a_pet.exe  (\(Species.allCases.count) species)", color: Retro.cyan) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Retro.ink)
                    RetroField(placeholder: "Search pets…", text: $query)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        Button("ALL") { category = nil }
                            .buttonStyle(RetroButtonStyle(color: category == nil ? Retro.yellow : Retro.paper))
                        ForEach(Category.allCases, id: \.self) { c in
                            Button(c.rawValue.uppercased()) { category = c }
                                .buttonStyle(RetroButtonStyle(color: category == c ? Retro.yellow : Retro.paper))
                        }
                    }
                    .padding(.bottom, 3).padding(.trailing, 3)
                }
                ScrollView {
                    LazyVGrid(columns: cols, spacing: 8) {
                        ForEach(shown, id: \.self) { s in
                            Button { cfg.add(s) } label: {
                                VStack(spacing: 2) {
                                    PixelImage(image: spriteImage(s), height: 40)
                                    Text(s.title).font(Retro.caption).foregroundStyle(Retro.ink).lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .background(Retro.paper)
                                .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.2))
                            }
                            .buttonStyle(.plain)
                            .help("Add a \(s.title) (arrives by parachute)")
                        }
                    }
                    .padding(2)
                }
                .frame(height: 250)
                if shown.isEmpty {
                    Text("No pet matches that. Try another word!").font(Retro.caption).foregroundStyle(Retro.ink)
                }
            }

            RetroWindow(title: "my_pets  \(cfg.roster.filter { $0.enabled }.count)/\(cfg.roster.count) on", color: Retro.green) {
                HStack {
                    Button("Turn all on") { cfg.setAll(true) }.buttonStyle(RetroButtonStyle())
                    Button("Turn all off") { cfg.setAll(false) }.buttonStyle(RetroButtonStyle())
                    Spacer()
                }
                if cfg.roster.isEmpty {
                    Text("No pets yet. Pick one above!").font(Retro.body).foregroundStyle(Retro.ink)
                        .frame(maxWidth: .infinity, minHeight: 60)
                } else {
                    VStack(spacing: 6) {
                        ForEach($cfg.roster) { $e in
                            PetRow(entry: $e)
                        }
                    }
                }
            }
        }
    }
}

struct PetRow: View {
    @EnvironmentObject var cfg: Config
    @Binding var entry: PetEntry
    var body: some View {
        HStack(spacing: 10) {
            PixelImage(image: spriteImage(entry.species, entry.enabled ? .stand : .lie, eyes: entry.enabled ? .open : .closed), height: 30)
                .opacity(entry.enabled ? 1 : 0.45)
                .frame(width: 44)
            VStack(alignment: .leading, spacing: 1) {
                TextField("Name", text: $entry.name)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(Retro.ink)
                Text(entry.species.title.uppercased()).font(Retro.monoSmall).foregroundStyle(Retro.ink.opacity(0.6))
            }
            Spacer()
            Button {
                cfg.world?.sayNow(Lines.clickLines(entry.species, name: entry.name).randomElement()!, to: entry.id)
            } label: { Image(systemName: "bubble.left.fill") }
                .buttonStyle(RetroButtonStyle())
                .disabled(!entry.enabled)
                .help("Say something")
            RetroSwitch(isOn: $entry.enabled)
            Button { cfg.remove(entry.id) } label: { Image(systemName: "trash.fill") }
                .buttonStyle(RetroButtonStyle(color: Retro.pink))
                .help("Remove from list")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Retro.paper)
        .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.2))
    }
}

// MARK: - Motion

struct MotionTab: View {
    @EnvironmentObject var cfg: Config

    var activityLabel: String {
        switch cfg.activity {
        case ..<0.2: return "SLEEPY"
        case ..<0.45: return "CALM"
        case ..<0.7: return "NORMAL"
        case ..<0.9: return "ENERGETIC"
        default: return "WILD!!"
        }
    }

    var body: some View {
        VStack(spacing: 18) {
            RetroWindow(title: "animation.cfg", color: Retro.cyan) {
                LabelRow(title: "Activity level", value: activityLabel)
                HStack(spacing: 8) {
                    Image(systemName: "tortoise.fill").foregroundStyle(Retro.ink)
                    RetroSlider(value: $cfg.activity, fill: Retro.pink)
                    Image(systemName: "hare.fill").foregroundStyle(Retro.ink)
                }
                Text("Low: they sit and nap more. High: they run, jump, flip and hunt more often.")
                    .font(Retro.caption).foregroundStyle(Retro.ink.opacity(0.7))
                LabelRow(title: "Effects", value: "\(Int(cfg.effects * 100))%")
                RetroSlider(value: $cfg.effects, fill: Retro.yellow)
                Text("Hearts, stars, dust, confetti and snowflakes.").font(Retro.caption).foregroundStyle(Retro.ink.opacity(0.7))
                LabelRow(title: "Pet size", value: "")
                RetroChips(options: [("XS", 1.0), ("Small", 2.0), ("Medium", 3.0), ("Large", 4.0)], selection: $cfg.petScale)
            }
            RetroWindow(title: "modes", color: Retro.pink) {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 10) {
                    RetroToggle(title: "Laser mode", isOn: $cfg.laserOn)
                    RetroToggle(title: "Party mode", isOn: $cfg.partyOn)
                    RetroToggle(title: "Snow", isOn: $cfg.snowOn)
                    RetroToggle(title: "Santa hats", isOn: $cfg.hatsOn)
                    RetroToggle(title: "Sounds", isOn: $cfg.sound)
                    RetroToggle(title: "Show panel at start", isOn: $cfg.showPanelOnLaunch)
                }
            }
            RetroWindow(title: "do_it_now.bat", color: Retro.green) {
                HStack(spacing: 8) {
                    Button("🍣 Rain food") { cfg.world?.rainFood() }.buttonStyle(RetroButtonStyle(color: Retro.yellow))
                    Button("⚽ Throw ball") { cfg.world?.throwBall() }.buttonStyle(RetroButtonStyle(color: Retro.cyan))
                    Button("🧹 Clear balls") { cfg.world?.clearBalls() }.buttonStyle(RetroButtonStyle())
                }
                HStack(spacing: 8) {
                    Button("🤸 Flip show") { cfg.world?.flipShow() }.buttonStyle(RetroButtonStyle(color: Retro.pink))
                    Button("💤 Nap time") { cfg.world?.everyoneSleep() }.buttonStyle(RetroButtonStyle(color: Retro.lilac))
                    Button("🎁 Surprise!") {
                        guard let w = cfg.world else { return }
                        w.sayNow(w.surprise(), to: nil)
                    }.buttonStyle(RetroButtonStyle(color: Retro.green))
                }
            }
        }
    }
}

// MARK: - Speech

struct SpeechTab: View {
    @EnvironmentObject var cfg: Config
    @State private var newLine = ""
    @State private var sayText = ""
    @State private var target: UUID? = nil

    var previewText: String { newLine.isEmpty ? "Hi! I'm \(cfg.roster.first?.name ?? "Mochi")!" : newLine }

    var chatterLabel: String {
        if cfg.chatterRate < 0.01 { return "OFF" }
        if cfg.chatterRate < 0.4 { return "SOMETIMES" }
        if cfg.chatterRate < 0.75 { return "OFTEN" }
        return "A LOT"
    }

    var targetName: String {
        guard let t = target, let e = cfg.entry(t) else { return "Someone random" }
        return "\(e.species.emoji) \(e.name)"
    }

    var body: some View {
        VStack(spacing: 18) {
            RetroWindow(title: "speech.cfg", color: Retro.yellow) {
                HStack {
                    Text("Pets can talk").font(Retro.body).foregroundStyle(Retro.ink)
                    Spacer()
                    RetroSwitch(isOn: $cfg.speechOn)
                }
                Group {
                    LabelRow(title: "Random chatter", value: chatterLabel)
                    RetroSlider(value: $cfg.chatterRate, fill: Retro.cyan)
                    LabelRow(title: "Bubble duration", value: String(format: "%.1f s", cfg.bubbleSeconds))
                    RetroSlider(value: $cfg.bubbleSeconds, range: 1...8, fill: Retro.green)
                }
                .opacity(cfg.speechOn ? 1 : 0.4)
                .disabled(!cfg.speechOn)
            }

            RetroWindow(title: "bubble_size", color: Retro.cyan) {
                RetroChips(options: [("Tiny", 1.0), ("Small", 1.5), ("Medium", 2.0), ("Large", 3.0), ("Huge", 4.0)],
                           selection: $cfg.bubbleScale, color: Retro.pink)
                HStack {
                    Spacer()
                    let img = Art.bubble(previewText)
                    Image(nsImage: NSImage(cgImage: img, size: NSSize(width: img.width, height: img.height)))
                        .interpolation(.none)
                        .resizable()
                        .frame(width: CGFloat(img.width) * cfg.bubbleScale / 2, height: CGFloat(img.height) * cfg.bubbleScale / 2)
                    Spacer()
                }
                .frame(minHeight: 44)
                .padding(.vertical, 6)
                .background(Retro.lilac.opacity(0.35))
                .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.2))
                Text("Preview is half size. On screen it is twice as big.").font(Retro.caption).foregroundStyle(Retro.ink.opacity(0.7))
            }

            RetroWindow(title: "my_lines.txt", color: Retro.pink) {
                HStack(spacing: 8) {
                    RetroField(placeholder: "Write something for your pets to say…", text: $newLine, onSubmit: addLine)
                    Button("Add", action: addLine)
                        .buttonStyle(RetroButtonStyle(color: Retro.green))
                        .disabled(newLine.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                if cfg.customLines.isEmpty {
                    Text("Your pets will say these on their own and when you click them.")
                        .font(Retro.caption).foregroundStyle(Retro.ink.opacity(0.7))
                }
                ForEach(Array(cfg.customLines.enumerated()), id: \.offset) { i, line in
                    HStack {
                        Text("“\(line)”").font(Retro.body).foregroundStyle(Retro.ink)
                        Spacer()
                        Button { cfg.world?.sayNow(line, to: nil) } label: { Image(systemName: "play.fill") }
                            .buttonStyle(RetroButtonStyle(color: Retro.cyan))
                            .help("Say it now")
                        Button { if i < cfg.customLines.count { cfg.customLines.remove(at: i) } } label: { Image(systemName: "trash.fill") }
                            .buttonStyle(RetroButtonStyle(color: Retro.pink))
                    }
                    .padding(6)
                    .background(Retro.paper)
                    .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.2))
                }
                RetroToggle(title: "Only say my lines", isOn: $cfg.onlyCustom)
                    .disabled(cfg.customLines.isEmpty)
                    .opacity(cfg.customLines.isEmpty ? 0.4 : 1)
            }

            RetroWindow(title: "say_it_now", color: Retro.green) {
                HStack(spacing: 8) {
                    Text("Who:").font(Retro.body).foregroundStyle(Retro.ink)
                    Menu {
                        Button("Someone random") { target = nil }
                        ForEach(cfg.roster.filter { $0.enabled }) { e in
                            Button("\(e.species.emoji) \(e.name)") { target = e.id }
                        }
                    } label: {
                        Text(targetName + "  ▾").font(Retro.body).foregroundStyle(Retro.ink)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Retro.paper)
                    .overlay(Rectangle().stroke(Retro.ink, lineWidth: 1.3))
                    Spacer()
                }
                HStack(spacing: 8) {
                    RetroField(placeholder: "What should they say?", text: $sayText, onSubmit: sayNow)
                    Button("Say", action: sayNow).buttonStyle(RetroButtonStyle(color: Retro.yellow))
                    Button("Everyone") {
                        let t = sayText.trimmingCharacters(in: .whitespaces)
                        if !t.isEmpty { cfg.world?.sayAll(t) }
                    }.buttonStyle(RetroButtonStyle(color: Retro.cyan))
                }
            }
        }
    }

    private func addLine() {
        let t = newLine.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        cfg.customLines.append(t)
        newLine = ""
    }

    private func sayNow() {
        let t = sayText.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return }
        cfg.world?.sayNow(t, to: target)
    }
}

// MARK: - Window

@MainActor
final class PanelController: NSObject, NSWindowDelegate {
    private var window: NSWindow?

    func show() {
        if window == nil {
            let host = NSHostingController(rootView: PanelView().environmentObject(Config.shared))
            let w = NSWindow(contentViewController: host)
            w.title = "Tiny Tenants"
            w.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
            w.titlebarAppearsTransparent = true
            w.titleVisibility = .hidden
            w.appearance = NSAppearance(named: .aqua)
            w.backgroundColor = NSColor(red: 0xD9 / 255, green: 0x8F / 255, blue: 0xCB / 255, alpha: 1)
            w.setContentSize(NSSize(width: 640, height: 760))
            w.isReleasedWhenClosed = false
            w.delegate = self
            w.center()
            window = w
        }
        // Show a Dock icon while the panel is open so it can't get lost behind other windows.
        NSApp.setActivationPolicy(.regular)
        // macOS 14+ may refuse to activate an app that was launched in the background,
        // so order the window front regardless and then ask for activation.
        window?.orderFrontRegardless()
        window?.makeKey()
        NSApp.activate()
    }

    func windowWillClose(_ notification: Notification) {
        DispatchQueue.main.async { NSApp.setActivationPolicy(.accessory) }
    }
}
