import SwiftUI
import AppKit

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

struct PanelView: View {
    @EnvironmentObject var cfg: Config
    var body: some View {
        TabView {
            AnimalsTab().tabItem { Label("Pets", systemImage: "pawprint.fill") }
            MotionTab().tabItem { Label("Motion", systemImage: "figure.run") }
            SpeechTab().tabItem { Label("Speech", systemImage: "bubble.left.fill") }
        }
        .padding(14)
        .frame(minWidth: 560, minHeight: 620)
    }
}

// MARK: - Pets

struct AnimalsTab: View {
    @EnvironmentObject var cfg: Config
    private let cols = [GridItem(.adaptive(minimum: 92), spacing: 10)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Add a pet").font(.headline)
            LazyVGrid(columns: cols, spacing: 10) {
                ForEach(Species.allCases, id: \.self) { s in
                    Button {
                        cfg.add(s)
                    } label: {
                        VStack(spacing: 4) {
                            PixelImage(image: spriteImage(s), height: 46)
                            Text(s.title).font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                    }
                    .buttonStyle(.bordered)
                    .help("Add a \(s.title) (arrives by parachute)")
                }
            }

            HStack {
                Text("My pets (\(cfg.roster.filter { $0.enabled }.count)/\(cfg.roster.count) on)").font(.headline)
                Spacer()
                Button("Turn all on") { cfg.setAll(true) }
                Button("Turn all off") { cfg.setAll(false) }
            }

            if cfg.roster.isEmpty {
                Text("No pets yet. Pick one above.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 80)
            } else {
                List {
                    ForEach($cfg.roster) { $e in
                        HStack(spacing: 10) {
                            PixelImage(image: spriteImage(e.species, e.enabled ? .stand : .lie, eyes: e.enabled ? .open : .closed), height: 32)
                                .opacity(e.enabled ? 1 : 0.45)
                                .frame(width: 44)
                            VStack(alignment: .leading, spacing: 2) {
                                TextField("Name", text: $e.name)
                                    .textFieldStyle(.plain)
                                    .font(.body.weight(.medium))
                                Text(e.species.title).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                cfg.world?.sayNow(Lines.clickLines(e.species, name: e.name).randomElement()!, to: e.id)
                            } label: { Image(systemName: "bubble.left") }
                                .buttonStyle(.borderless)
                                .disabled(!e.enabled)
                                .help("Say something")
                            Toggle("", isOn: $e.enabled).toggleStyle(.switch).labelsHidden()
                            Button(role: .destructive) {
                                cfg.remove(e.id)
                            } label: { Image(systemName: "trash") }
                                .buttonStyle(.borderless)
                                .help("Remove from list")
                        }
                        .padding(.vertical, 2)
                    }
                }
                .listStyle(.inset(alternatesRowBackgrounds: true))
            }
        }
    }
}

// MARK: - Motion

struct MotionTab: View {
    @EnvironmentObject var cfg: Config

    var activityLabel: String {
        switch cfg.activity {
        case ..<0.2: return "Sleepy 😴"
        case ..<0.45: return "Calm"
        case ..<0.7: return "Normal"
        case ..<0.9: return "Energetic"
        default: return "Wild 🤪"
        }
    }

    var body: some View {
        Form {
            Section("Animation") {
                VStack(alignment: .leading) {
                    HStack { Text("Activity level"); Spacer(); Text(activityLabel).foregroundStyle(.secondary) }
                    Slider(value: $cfg.activity, in: 0...1) {
                        EmptyView()
                    } minimumValueLabel: { Image(systemName: "tortoise") } maximumValueLabel: { Image(systemName: "hare") }
                    Text("Low: they sit and nap more. High: they run, jump, flip and hunt more often.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading) {
                    HStack { Text("Effects"); Spacer(); Text("\(Int(cfg.effects * 100))%").foregroundStyle(.secondary) }
                    Slider(value: $cfg.effects, in: 0...1)
                    Text("Amount of hearts, stars, dust, confetti and snowflakes.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Picker("Pet size", selection: $cfg.petScale) {
                    Text("Extra small").tag(1.0)
                    Text("Small").tag(2.0)
                    Text("Medium").tag(3.0)
                    Text("Large").tag(4.0)
                }
                .pickerStyle(.segmented)
            }
            Section("Modes") {
                Toggle("🔴  Laser mode", isOn: $cfg.laserOn)
                Toggle("🪩  Party mode", isOn: $cfg.partyOn)
                Toggle("❄️  Snow", isOn: $cfg.snowOn)
                Toggle("🎅  Santa hats", isOn: $cfg.hatsOn)
                Toggle("🔊  Sounds", isOn: $cfg.sound)
            }
            Section("Do it now") {
                HStack {
                    Button("🍣 Rain food") { cfg.world?.rainFood() }
                    Button("⚽ Throw ball") { cfg.world?.throwBall() }
                    Button("🧹 Clear balls") { cfg.world?.clearBalls() }
                }
                HStack {
                    Button("🤸 Flip show") { cfg.world?.flipShow() }
                    Button("💤 Nap time") { cfg.world?.everyoneSleep() }
                }
            }
            Section {
                Toggle("Show this panel when the app starts", isOn: $cfg.showPanelOnLaunch)
            }
        }
        .formStyle(.grouped)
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
        if cfg.chatterRate < 0.01 { return "Off" }
        if cfg.chatterRate < 0.4 { return "Sometimes" }
        if cfg.chatterRate < 0.75 { return "Often" }
        return "A lot"
    }

    var body: some View {
        Form {
            Section("Speech") {
                Toggle("Pets can talk", isOn: $cfg.speechOn)
                VStack(alignment: .leading) {
                    HStack { Text("Random chatter"); Spacer(); Text(chatterLabel).foregroundStyle(.secondary) }
                    Slider(value: $cfg.chatterRate, in: 0...1)
                }
                .disabled(!cfg.speechOn)
                VStack(alignment: .leading) {
                    HStack { Text("Bubble duration"); Spacer(); Text(String(format: "%.1f s", cfg.bubbleSeconds)).foregroundStyle(.secondary) }
                    Slider(value: $cfg.bubbleSeconds, in: 1...8)
                }
                .disabled(!cfg.speechOn)
            }

            Section("Bubble size") {
                Picker("Size", selection: $cfg.bubbleScale) {
                    Text("Tiny").tag(1.0)
                    Text("Small").tag(1.5)
                    Text("Medium").tag(2.0)
                    Text("Large").tag(3.0)
                    Text("Huge").tag(4.0)
                }
                .pickerStyle(.segmented)
                HStack {
                    Spacer()
                    let img = Art.bubble(previewText)
                    Image(nsImage: NSImage(cgImage: img, size: NSSize(width: img.width, height: img.height)))
                        .interpolation(.none)
                        .resizable()
                        .frame(width: CGFloat(img.width) * cfg.bubbleScale / 2, height: CGFloat(img.height) * cfg.bubbleScale / 2)
                    Spacer()
                }
                .frame(minHeight: 40)
                Text("Preview is half size. On screen it appears twice as big.").font(.caption).foregroundStyle(.secondary)
            }

            Section("My lines") {
                HStack {
                    TextField("Write something for your pets to say…", text: $newLine)
                        .onSubmit(addLine)
                    Button("Add", action: addLine).disabled(newLine.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                if cfg.customLines.isEmpty {
                    Text("Your pets will say these on their own and when you click them.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                ForEach(Array(cfg.customLines.enumerated()), id: \.offset) { i, line in
                    HStack {
                        Text(line)
                        Spacer()
                        Button {
                            cfg.world?.sayNow(line, to: nil)
                        } label: { Image(systemName: "play.fill") }
                            .buttonStyle(.borderless)
                            .help("Say it now")
                        Button(role: .destructive) {
                            if i < cfg.customLines.count { cfg.customLines.remove(at: i) }
                        } label: { Image(systemName: "trash") }
                            .buttonStyle(.borderless)
                    }
                }
                Toggle("Only say my lines", isOn: $cfg.onlyCustom)
                    .disabled(cfg.customLines.isEmpty)
            }

            Section("Say it now") {
                Picker("Who says it", selection: $target) {
                    Text("Someone random").tag(UUID?.none)
                    ForEach(cfg.roster.filter { $0.enabled }) { e in
                        Text("\(e.species.emoji) \(e.name)").tag(UUID?.some(e.id))
                    }
                }
                HStack {
                    TextField("What should they say?", text: $sayText)
                        .onSubmit(sayNow)
                    Button("Say", action: sayNow).disabled(sayText.trimmingCharacters(in: .whitespaces).isEmpty)
                    Button("Everyone says it") {
                        let t = sayText.trimmingCharacters(in: .whitespaces)
                        guard !t.isEmpty else { return }
                        cfg.world?.sayAll(t)
                    }
                    .disabled(sayText.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .formStyle(.grouped)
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
            w.styleMask = [.titled, .closable, .miniaturizable, .resizable]
            w.setContentSize(NSSize(width: 600, height: 680))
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
