import AppKit
import Combine

struct PetEntry: Codable, Identifiable, Equatable {
    var id = UUID()
    var species: Species
    var name: String
    var enabled = true
}

/// Single source of truth for every user setting. The control panel edits it,
/// the world reads it every frame. Saved to UserDefaults on each change.
@MainActor
final class Config: ObservableObject {
    static let shared = Config()

    @Published var roster: [PetEntry] = [] { didSet { saveRoster(); world?.applyRoster() } }

    // motion
    @Published var activity: Double = 0.5 { didSet { save("activity", activity) } }       // 0 calm ... 1 wild
    @Published var effects: Double = 1.0 { didSet { save("effects", effects) } }          // particle amount
    @Published var petScale: Double = 3 { didSet { save("scale", petScale) } }
    @Published var sound = true { didSet { save("sound", sound) } }
    @Published var hatsOn = false { didSet { save("hats", hatsOn) } }

    // speech
    @Published var speechOn = true { didSet { save("speechOn", speechOn) } }
    @Published var chatterRate: Double = 0.5 { didSet { save("chatterRate", chatterRate) } }   // 0 = never
    @Published var bubbleScale: Double = 2 { didSet { save("bubbleScale", bubbleScale) } }
    @Published var bubbleSeconds: Double = 2.6 { didSet { save("bubbleSeconds", bubbleSeconds) } }
    @Published var customLines: [String] = [] { didSet { save("customLines", customLines) } }
    @Published var onlyCustom = false { didSet { save("onlyCustom", onlyCustom) } }

    // modes (not saved)
    @Published var laserOn = false
    @Published var partyOn = false
    @Published var snowOn = false

    @Published var showPanelOnLaunch = true { didSet { save("showPanel", showPanelOnLaunch) } }

    weak var world: World?
    private let d = UserDefaults.standard
    private var loading = false

    private init() {
        loading = true
        defer { loading = false }
        if let v = d.object(forKey: "activity") as? Double { activity = v }
        if let v = d.object(forKey: "effects") as? Double { effects = v }
        if let v = d.object(forKey: "scale") as? Double { petScale = v }
        if let v = d.object(forKey: "sound") as? Bool { sound = v }
        if let v = d.object(forKey: "speechOn") as? Bool { speechOn = v }
        if let v = d.object(forKey: "chatterRate") as? Double { chatterRate = v }
        if let v = d.object(forKey: "bubbleScale") as? Double { bubbleScale = v }
        if let v = d.object(forKey: "bubbleSeconds") as? Double { bubbleSeconds = v }
        if let v = d.stringArray(forKey: "customLines") { customLines = v }
        if let v = d.object(forKey: "onlyCustom") as? Bool { onlyCustom = v }
        if let v = d.object(forKey: "showPanel") as? Bool { showPanelOnLaunch = v }
        if let v = d.object(forKey: "hats") as? Bool {
            hatsOn = v
        } else {
            let c = Calendar.current.dateComponents([.month, .day], from: Date())
            hatsOn = c.month == 12 || (c.month == 1 && (c.day ?? 99) <= 6)
        }

        if let data = d.data(forKey: "roster"), let r = try? JSONDecoder().decode([PetEntry].self, from: data) {
            roster = r
        } else if let old = d.array(forKey: "pets") as? [[String: String]], !old.isEmpty {
            roster = old.compactMap { e in
                Species(rawValue: e["s"] ?? "").map { PetEntry(species: $0, name: e["n"] ?? $0.title) }
            }
        } else {
            roster = [PetEntry(species: .panda, name: "Mochi"), PetEntry(species: .cat, name: "Biscuit")]
        }
    }

    private func save(_ key: String, _ v: Any) {
        guard !loading else { return }
        d.set(v, forKey: key)
    }

    private func saveRoster() {
        guard !loading, let data = try? JSONEncoder().encode(roster) else { return }
        d.set(data, forKey: "roster")
    }

    // MARK: roster helpers

    func freshName() -> String {
        let used = Set(roster.map { $0.name })
        return Lines.names.filter { !used.contains($0) }.randomElement() ?? Lines.names.randomElement()!
    }

    func add(_ s: Species) {
        roster.append(PetEntry(species: s, name: freshName()))
    }

    func setEnabled(_ id: UUID, _ on: Bool) {
        guard let i = roster.firstIndex(where: { $0.id == id }) else { return }
        roster[i].enabled = on
    }

    func setAll(_ on: Bool) {
        var r = roster
        for i in r.indices { r[i].enabled = on }
        roster = r
    }

    func remove(_ id: UUID) {
        roster.removeAll { $0.id == id }
    }

    func entry(_ id: UUID) -> PetEntry? { roster.first { $0.id == id } }
}
