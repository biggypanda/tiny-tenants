import AppKit

/// Tiny wrapper around macOS system sounds, rate limited.
@MainActor
enum Sfx {
    static var enabled: Bool { Config.shared.sound }
    static var volume: Float = 0.22
    private static var bases: [String: NSSound] = [:]
    private static var live: [NSSound] = []
    private static var last: [String: Double] = [:]

    static func play(_ name: String, _ vol: Float = 1, gap: Double = 0.07) {
        guard enabled else { return }
        let now = CACurrentMediaTime()
        if let l = last[name], now - l < gap { return }
        last[name] = now
        if bases[name] == nil { bases[name] = NSSound(named: NSSound.Name(name)) }
        guard let base = bases[name] else { return }
        live.removeAll { !$0.isPlaying }
        guard live.count < 6, let s = base.copy() as? NSSound else { return }
        s.volume = volume * vol
        s.play()
        live.append(s)
    }
}

@MainActor
enum Lines {
    static let click = ["Hey!", "Yes?", "Did you call me?", "Hehe!", "That tickles!", "Hi there!", "What's up?"]
    static func species(_ s: Species) -> [String] {
        switch s {
        case .panda: return ["Got any bamboo?", "Fluffiest panda here!", "Hug time?", "Panda power!"]
        case .cat: return ["Meow!", "Mrrp?", "Don't touch me. Okay, touch me.", "I'm napping on your keyboard."]
        case .fox: return ["What are you looking at?", "Shh, I'm sneaky.", "Catch me if you can!", "Classic fox move."]
        case .bunny: return ["Carrot?!", "Hop hop!", "My ears hear everything.", "Boing!"]
        case .dog: return ["Woof woof!", "Throw the ball?", "I love you so much!", "My tail won't stop!"]
        case .raccoon: return ["Can I dig through your trash?", "Masked hero!", "I didn't take that."]
        case .redPanda: return ["I'm a panda too!", "Check out my stripy tail!", "Climb a tree with me?"]
        case .tiger: return ["Grrr!", "I'm just a big cat.", "Count my stripes!"]
        case .pig: return ["Oink!", "Got any mud?", "Pink and happy!"]
        case .sheep: return ["Baaa!", "My wool is super soft.", "Want to count sheep?"]
        case .mouse: return ["Cheese?!", "Squeak squeak!", "Have you seen the cat?"]
        }
    }
    static let drag = ["Put me down!", "I'm flying!", "Wheee!", "I'm scared of heights!", "Where are we going?!"]
    static let dizzy = ["The world is spinning...", "Never do that again!", "Where am I?", "@_@"]
    static let wake = ["I was sleeping!", "What happened?!", "Five more minutes..."]
    static let petted = ["Purrr...", "More, more!", "So happy!", "That's the spot!"]
    static let angry = ["ENOUGH!", "Hmph! Not talking to you.", "Leave me alone!"]
    static let caught = ["Got it!", "Ha!", "Mine!"]
    static let landed = ["Phew...", "Safe and sound!", "Perfect ten!"]
    static let friend = ["Hi friend!", "Wanna play?", "I missed you!"]
    static let flip = ["Flip!", "Ta-da!", "Applause please!"]
    static let bye = ["See you!", "Bye bye!", "I'll be back!"]

    static func builtinChatter() -> [String] {
        let h = Calendar.current.component(.hour, from: Date())
        var l = ["Take a break!", "Drank some water?", "You're doing great today!", "You code, I watch.",
                 "I think I saw a bug...", "Nice window. Can I sit on it?", "I'm bored... throw a ball?",
                 "Pet me!", "I'm hungry.", "Is it snack time yet?", "Stretch your legs!"]
        if h >= 6 && h < 11 { l += ["Good morning!", "Had your coffee?"] }
        if h >= 23 || h < 5 { l += ["It's way past bedtime!", "Still awake?", "Tomorrow is another day..."] }
        return l
    }

    /// Spontaneous lines: the user's own texts mixed in (or only those).
    static func chatter() -> [String] {
        let cfg = Config.shared
        let custom = cfg.customLines.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if cfg.onlyCustom && !custom.isEmpty { return custom }
        // custom lines are weighted so they actually show up often
        return builtinChatter() + custom + custom + custom
    }

    /// Lines for a click: user texts can show up here too.
    static func clickLines(_ s: Species, name: String) -> [String] {
        let cfg = Config.shared
        let custom = cfg.customLines.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if cfg.onlyCustom && !custom.isEmpty { return custom }
        return click + species(s) + ["I'm \(name)!"] + custom + custom
    }

    static let names = ["Mochi", "Biscuit", "Pickle", "Noodle", "Peanut", "Waffle", "Pudding", "Bean", "Muffin",
                        "Olive", "Ziggy", "Pebble", "Maple", "Cookie", "Dumpling", "Pretzel", "Nugget", "Toast",
                        "Caramel", "Pepper", "Sprout", "Button", "Marble", "Taco", "Bagel", "Pip"]
}
