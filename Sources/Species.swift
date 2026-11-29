import AppKit

enum EarKind { case pointy, bigPointy, giant, round, tiny, long, floppy, mouse, elephant, frill, hood, beard, none }
enum TailKind { case thin, bushy, stub, puff, curly, tuft, flat, reptile, spiral, none }
enum MuzzleKind { case small, long, round, pig, dog, horse, trunk, snout, hippo, bill, koala, lizard, croc, beak }
enum Pattern { case none, panda, tabby, tiger, zebra, fox, raccoon, redPanda, sheep, dog, spots, patches,
                   skunk, chipmunk, spines, bands, scales, badger, saddle, mask, shell, ridge }
enum HornKind { case short, curved, antlers, palm, ossicones, nose }
enum ManeKind { case lion, neck }

enum Category: String, CaseIterable {
    case home = "Home", farm = "Farm", forest = "Forest", wild = "Wild", exotic = "Exotic", reptile = "Reptiles"
}

enum Species: String, CaseIterable, Codable {
    // originals (raw values are saved, never rename them)
    case panda, cat, fox, bunny, dog, raccoon, redPanda, tiger, pig, sheep, mouse
    // home
    case hamster, guineaPig, chinchilla, ferret, rat, dalmatian, corgi, husky, blackCat
    // farm
    case cow, horse, donkey, goat, llama, alpaca, camel
    // forest
    case wolf, brownBear, deer, moose, reindeer, squirrel, chipmunk, hedgehog, skunk, beaver, otter,
         badger, lynx, possum, porcupine, arcticFox, polarBear
    // wild
    case lion, leopard, cheetah, snowLeopard, panther, hyena, elephant, rhino, hippo, zebra, giraffe, meerkat, fennec
    // exotic
    case koala, kangaroo, quokka, wombat, platypus, capybara, tapir, okapi, anteater, armadillo, lemur, pangolin, sloth
    // reptiles
    case turtle, tortoise, gecko, leopardGecko, iguana, chameleon, beardedDragon, frilledLizard, komodo, gilaMonster,
         crocodile, alligator, snake, python, cobra
}

/// Everything about a species except how it is drawn.
struct SpeciesInfo {
    let title: String
    let emoji: String
    let category: Category
    let favorite: ItemKind
    let voice: String
    let speed: CGFloat
    var hops = false
    let lines: [String]
}

extension Species {
    var title: String { info.title }
    var emoji: String { info.emoji }
    var category: Category { info.category }
    var favorite: ItemKind { info.favorite }
    var voice: String { info.voice }
    var walkSpeed: CGFloat { info.speed }
    var hops: Bool { info.hops }

    var info: SpeciesInfo {
        typealias I = SpeciesInfo
        switch self {
        case .panda: return I(title: "Panda", emoji: "🐼", category: .wild, favorite: .bamboo, voice: "Bottle", speed: 46,
                              lines: ["Got any bamboo?", "Fluffiest panda here!", "Hug time?", "Panda power!"])
        case .cat: return I(title: "Cat", emoji: "🐱", category: .home, favorite: .fish, voice: "Tink", speed: 66,
                            lines: ["Meow!", "Mrrp?", "Don't touch me. Okay, touch me.", "I'm napping on your keyboard."])
        case .fox: return I(title: "Fox", emoji: "🦊", category: .forest, favorite: .drumstick, voice: "Ping", speed: 76,
                            lines: ["What are you looking at?", "Shh, I'm sneaky.", "Catch me if you can!", "Classic fox move."])
        case .bunny: return I(title: "Bunny", emoji: "🐰", category: .home, favorite: .carrot, voice: "Frog", speed: 70, hops: true,
                              lines: ["Carrot?!", "Hop hop!", "My ears hear everything.", "Boing!"])
        case .dog: return I(title: "Dog", emoji: "🐶", category: .home, favorite: .drumstick, voice: "Pop", speed: 76,
                            lines: ["Woof woof!", "Throw the ball?", "I love you so much!", "My tail won't stop!"])
        case .raccoon: return I(title: "Raccoon", emoji: "🦝", category: .forest, favorite: .fish, voice: "Tink", speed: 66,
                                lines: ["Can I dig through your trash?", "Masked hero!", "I didn't take that."])
        case .redPanda: return I(title: "Red Panda", emoji: "🍁", category: .exotic, favorite: .bamboo, voice: "Bottle", speed: 66,
                                 lines: ["I'm a panda too!", "Check out my stripy tail!", "Climb a tree with me?"])
        case .tiger: return I(title: "Tiger", emoji: "🐯", category: .wild, favorite: .drumstick, voice: "Funk", speed: 76,
                              lines: ["Grrr!", "I'm just a big cat.", "Count my stripes!"])
        case .pig: return I(title: "Pig", emoji: "🐷", category: .farm, favorite: .carrot, voice: "Frog", speed: 52,
                            lines: ["Oink!", "Got any mud?", "Pink and happy!"])
        case .sheep: return I(title: "Sheep", emoji: "🐑", category: .farm, favorite: .bamboo, voice: "Sosumi", speed: 46,
                              lines: ["Baaa!", "My wool is super soft.", "Want to count sheep?"])
        case .mouse: return I(title: "Mouse", emoji: "🐭", category: .home, favorite: .carrot, voice: "Ping", speed: 84,
                              lines: ["Cheese?!", "Squeak squeak!", "Have you seen the cat?"])

        case .hamster: return I(title: "Hamster", emoji: "🐹", category: .home, favorite: .carrot, voice: "Ping", speed: 70,
                                lines: ["My cheeks are full!", "Wheel time!", "Tiny but mighty!"])
        case .guineaPig: return I(title: "Guinea Pig", emoji: "🐹", category: .home, favorite: .carrot, voice: "Pop", speed: 54,
                                  lines: ["Wheek wheek!", "Popcorning!", "Lettuce, please!"])
        case .chinchilla: return I(title: "Chinchilla", emoji: "🐭", category: .home, favorite: .carrot, voice: "Ping", speed: 76, hops: true,
                                   lines: ["Dust bath time!", "Softest fur ever.", "Boing boing!"])
        case .ferret: return I(title: "Ferret", emoji: "🦦", category: .home, favorite: .drumstick, voice: "Tink", speed: 84,
                               lines: ["Dook dook!", "War dance!", "I stole your sock."])
        case .rat: return I(title: "Rat", emoji: "🐀", category: .home, favorite: .carrot, voice: "Ping", speed: 84,
                            lines: ["I'm a great chef.", "Squeak!", "Smart and proud!"])
        case .dalmatian: return I(title: "Dalmatian", emoji: "🐕", category: .home, favorite: .drumstick, voice: "Pop", speed: 80,
                                  lines: ["Count my spots!", "Woof!", "Firetruck ride?"])
        case .corgi: return I(title: "Corgi", emoji: "🐕", category: .home, favorite: .drumstick, voice: "Pop", speed: 70,
                              lines: ["Short legs, big heart!", "Look at my loaf!", "Zoomies!"])
        case .husky: return I(title: "Husky", emoji: "🐺", category: .home, favorite: .drumstick, voice: "Funk", speed: 82,
                              lines: ["Awoo-woo!", "Is it snowing yet?", "I have opinions!"])
        case .blackCat: return I(title: "Black Cat", emoji: "🐈‍⬛", category: .home, favorite: .fish, voice: "Tink", speed: 68,
                                 lines: ["Lucky me!", "I blend into the night.", "Mrrrow."])

        case .cow: return I(title: "Cow", emoji: "🐮", category: .farm, favorite: .bamboo, voice: "Basso", speed: 40,
                            lines: ["Moo!", "Got milk?", "Grass is life."])
        case .horse: return I(title: "Horse", emoji: "🐴", category: .farm, favorite: .carrot, voice: "Hero", speed: 92,
                              lines: ["Neigh!", "Giddy up!", "Carrot please!"])
        case .donkey: return I(title: "Donkey", emoji: "🫏", category: .farm, favorite: .carrot, voice: "Basso", speed: 56,
                               lines: ["Hee-haw!", "I'm not stubborn.", "Are we there yet?"])
        case .goat: return I(title: "Goat", emoji: "🐐", category: .farm, favorite: .bamboo, voice: "Sosumi", speed: 70,
                             lines: ["Meeeh!", "I'll eat anything.", "I can climb that!"])
        case .llama: return I(title: "Llama", emoji: "🦙", category: .farm, favorite: .bamboo, voice: "Blow", speed: 60,
                              lines: ["No drama, llama.", "I might spit.", "Fluffy and fabulous!"])
        case .alpaca: return I(title: "Alpaca", emoji: "🦙", category: .farm, favorite: .bamboo, voice: "Blow", speed: 56,
                               lines: ["Hmmmm!", "Alpaca my bags.", "Softest hugs!"])
        case .camel: return I(title: "Camel", emoji: "🐫", category: .wild, favorite: .bamboo, voice: "Basso", speed: 54,
                              lines: ["Water? Not needed.", "Hump day!", "Desert vibes."])

        case .wolf: return I(title: "Wolf", emoji: "🐺", category: .forest, favorite: .drumstick, voice: "Funk", speed: 84,
                             lines: ["Awooo!", "Where's my pack?", "Full moon tonight?"])
        case .brownBear: return I(title: "Brown Bear", emoji: "🐻", category: .forest, favorite: .fish, voice: "Basso", speed: 48,
                                  lines: ["Honey?", "Bear hug!", "Time to hibernate..."])
        case .deer: return I(title: "Deer", emoji: "🦌", category: .forest, favorite: .carrot, voice: "Glass", speed: 86,
                             lines: ["Oh deer!", "Very shy.", "Bambi who?"])
        case .moose: return I(title: "Moose", emoji: "🫎", category: .forest, favorite: .bamboo, voice: "Basso", speed: 56,
                              lines: ["Moose on the loose!", "Big antlers, big heart.", "Hello, eh!"])
        case .reindeer: return I(title: "Reindeer", emoji: "🦌", category: .forest, favorite: .carrot, voice: "Glass", speed: 80,
                                 lines: ["Sleigh ride?", "My nose glows!", "Ho ho ho!"])
        case .squirrel: return I(title: "Squirrel", emoji: "🐿️", category: .forest, favorite: .carrot, voice: "Ping", speed: 92, hops: true,
                                 lines: ["Nuts!", "Where did I bury it?", "Squirrel!"])
        case .chipmunk: return I(title: "Chipmunk", emoji: "🐿️", category: .forest, favorite: .carrot, voice: "Ping", speed: 90,
                                 lines: ["Cheeks full!", "Chip chip!", "Tiny stripes, big plans."])
        case .hedgehog: return I(title: "Hedgehog", emoji: "🦔", category: .forest, favorite: .fish, voice: "Pop", speed: 58,
                                 lines: ["Careful, I'm spiky!", "Snuffle snuffle.", "Roll into a ball!"])
        case .skunk: return I(title: "Skunk", emoji: "🦨", category: .forest, favorite: .fish, voice: "Tink", speed: 60,
                              lines: ["Don't scare me...", "I smell lovely, thanks.", "Stripe squad!"])
        case .beaver: return I(title: "Beaver", emoji: "🦫", category: .forest, favorite: .bamboo, voice: "Pop", speed: 54,
                               lines: ["Dam it!", "Need wood?", "Busy as a beaver."])
        case .otter: return I(title: "Otter", emoji: "🦦", category: .forest, favorite: .fish, voice: "Bottle", speed: 72,
                              lines: ["Hold my paw?", "Fish!", "I have a favorite rock."])
        case .badger: return I(title: "Badger", emoji: "🦡", category: .forest, favorite: .drumstick, voice: "Funk", speed: 60,
                               lines: ["Don't badger me!", "Dig dig dig.", "Honey badger don't care."])
        case .lynx: return I(title: "Lynx", emoji: "🐈", category: .forest, favorite: .fish, voice: "Tink", speed: 78,
                             lines: ["Check out my ear tufts.", "Silent paws.", "Snow is my thing."])
        case .possum: return I(title: "Possum", emoji: "🐀", category: .forest, favorite: .carrot, voice: "Ping", speed: 56,
                               lines: ["Playing dead...", "Hiss!", "Night shift!"])
        case .porcupine: return I(title: "Porcupine", emoji: "🦔", category: .forest, favorite: .carrot, voice: "Pop", speed: 50,
                                  lines: ["No hugs, sorry.", "Quill power!", "Pointy but polite."])
        case .arcticFox: return I(title: "Arctic Fox", emoji: "🦊", category: .forest, favorite: .fish, voice: "Ping", speed: 78,
                                  lines: ["Snow camouflage!", "Brrr? Not me.", "Fluffy and frosty!"])
        case .polarBear: return I(title: "Polar Bear", emoji: "🐻‍❄️", category: .wild, favorite: .fish, voice: "Basso", speed: 48,
                                  lines: ["Cold drink?", "Ice ice baby.", "Seal of approval."])

        case .lion: return I(title: "Lion", emoji: "🦁", category: .wild, favorite: .drumstick, voice: "Funk", speed: 72,
                             lines: ["ROAR!", "King of the desk!", "Bow to the mane."])
        case .leopard: return I(title: "Leopard", emoji: "🐆", category: .wild, favorite: .drumstick, voice: "Funk", speed: 82,
                                lines: ["Spots never change.", "Tree nap time.", "Stealth mode."])
        case .cheetah: return I(title: "Cheetah", emoji: "🐆", category: .wild, favorite: .drumstick, voice: "Funk", speed: 110,
                                lines: ["Zoom!", "Fastest on the desk!", "Race me!"])
        case .snowLeopard: return I(title: "Snow Leopard", emoji: "🐆", category: .wild, favorite: .drumstick, voice: "Funk", speed: 78,
                                    lines: ["Mountain cat!", "My tail is my scarf.", "Shh, snow."])
        case .panther: return I(title: "Panther", emoji: "🐈‍⬛", category: .wild, favorite: .drumstick, voice: "Funk", speed: 82,
                                lines: ["Pure shadow.", "Prrr...", "Night hunter."])
        case .hyena: return I(title: "Hyena", emoji: "🐕", category: .wild, favorite: .drumstick, voice: "Pop", speed: 74,
                              lines: ["Hahaha!", "That's hilarious!", "Snack?"])
        case .elephant: return I(title: "Elephant", emoji: "🐘", category: .wild, favorite: .bamboo, voice: "Hero", speed: 40,
                                 lines: ["Pawoo!", "I never forget.", "Big hugs only."])
        case .rhino: return I(title: "Rhino", emoji: "🦏", category: .wild, favorite: .bamboo, voice: "Basso", speed: 50,
                              lines: ["Horn power!", "Charge!", "Gentle giant."])
        case .hippo: return I(title: "Hippo", emoji: "🦛", category: .wild, favorite: .bamboo, voice: "Basso", speed: 42,
                              lines: ["Big yawn!", "Bath time?", "Hippo-potamus!"])
        case .zebra: return I(title: "Zebra", emoji: "🦓", category: .wild, favorite: .bamboo, voice: "Hero", speed: 88,
                              lines: ["Black or white?", "Stripes!", "Barcode buddy."])
        case .giraffe: return I(title: "Giraffe", emoji: "🦒", category: .wild, favorite: .bamboo, voice: "Glass", speed: 64,
                                lines: ["Nice view up here!", "Leaves?", "Long neck, long story."])
        case .meerkat: return I(title: "Meerkat", emoji: "🦦", category: .wild, favorite: .drumstick, voice: "Ping", speed: 80,
                                lines: ["On lookout!", "All clear!", "Simples."])
        case .fennec: return I(title: "Fennec Fox", emoji: "🦊", category: .wild, favorite: .drumstick, voice: "Ping", speed: 84,
                               lines: ["Look at my ears!", "Desert cutie!", "Yip yip!"])

        case .koala: return I(title: "Koala", emoji: "🐨", category: .exotic, favorite: .bamboo, voice: "Bottle", speed: 40,
                              lines: ["Eucalyptus?", "Sleepy...", "Tree hugger."])
        case .kangaroo: return I(title: "Kangaroo", emoji: "🦘", category: .exotic, favorite: .carrot, voice: "Pop", speed: 80, hops: true,
                                 lines: ["G'day!", "Pocket full of snacks.", "Boxing match?"])
        case .quokka: return I(title: "Quokka", emoji: "🦘", category: .exotic, favorite: .carrot, voice: "Pop", speed: 66, hops: true,
                               lines: ["Selfie?", "Happiest animal!", "Smile!"])
        case .wombat: return I(title: "Wombat", emoji: "🐻", category: .exotic, favorite: .carrot, voice: "Bottle", speed: 50,
                               lines: ["Cube poops, ask me how.", "Dig dig!", "Chonky and proud."])
        case .platypus: return I(title: "Platypus", emoji: "🦆", category: .exotic, favorite: .fish, voice: "Bottle", speed: 58,
                                 lines: ["I'm a mammal. Really.", "Quack? No.", "Nature's remix!"])
        case .capybara: return I(title: "Capybara", emoji: "🦫", category: .exotic, favorite: .carrot, voice: "Bottle", speed: 46,
                                 lines: ["Okay I pull up.", "Chill vibes only.", "Everyone is my friend."])
        case .tapir: return I(title: "Tapir", emoji: "🐗", category: .exotic, favorite: .carrot, voice: "Blow", speed: 52,
                              lines: ["Snoot boop!", "Two-tone fashion.", "Fruit please!"])
        case .okapi: return I(title: "Okapi", emoji: "🦓", category: .exotic, favorite: .bamboo, voice: "Glass", speed: 70,
                              lines: ["Zebra legs, giraffe face!", "Forest ghost.", "Rare and cute."])
        case .anteater: return I(title: "Anteater", emoji: "🐜", category: .exotic, favorite: .bamboo, voice: "Blow", speed: 54,
                                 lines: ["Ants?", "Long tongue!", "Slurp."])
        case .armadillo: return I(title: "Armadillo", emoji: "🛡️", category: .exotic, favorite: .fish, voice: "Pop", speed: 60,
                                  lines: ["Armored and adorable.", "Roll up!", "Tank mode."])
        case .lemur: return I(title: "Lemur", emoji: "🐒", category: .exotic, favorite: .carrot, voice: "Ping", speed: 80, hops: true,
                              lines: ["Move it move it!", "Sunbathing!", "Ringed tail!"])
        case .pangolin: return I(title: "Pangolin", emoji: "🦎", category: .exotic, favorite: .fish, voice: "Pop", speed: 48,
                                 lines: ["Walking artichoke.", "Scales are cool.", "Curl up!"])
        case .sloth: return I(title: "Sloth", emoji: "🦥", category: .exotic, favorite: .bamboo, voice: "Bottle", speed: 22,
                              lines: ["Hiiii...", "Slow... and... steady...", "Nap first."])

        case .turtle: return I(title: "Turtle", emoji: "🐢", category: .reptile, favorite: .fish, voice: "Bottle", speed: 26,
                               lines: ["Shell yeah!", "No rush.", "I brought my house."])
        case .tortoise: return I(title: "Tortoise", emoji: "🐢", category: .reptile, favorite: .carrot, voice: "Basso", speed: 18,
                                 lines: ["I am 150 years old.", "Slow wins.", "Snack o'clock."])
        case .gecko: return I(title: "Gecko", emoji: "🦎", category: .reptile, favorite: .fish, voice: "Ping", speed: 88,
                              lines: ["Sticky feet!", "I can walk on glass.", "Lick my eyeball? Fine."])
        case .leopardGecko: return I(title: "Leopard Gecko", emoji: "🦎", category: .reptile, favorite: .fish, voice: "Ping", speed: 64,
                                     lines: ["Always smiling.", "Spotty and proud.", "Bug please?"])
        case .iguana: return I(title: "Iguana", emoji: "🦎", category: .reptile, favorite: .carrot, voice: "Pop", speed: 50,
                               lines: ["Sunbathing.", "Salad only.", "Spiky but chill."])
        case .chameleon: return I(title: "Chameleon", emoji: "🦎", category: .reptile, favorite: .fish, voice: "Glass", speed: 30,
                                  lines: ["You can't see me.", "One eye on you.", "Color mood: happy."])
        case .beardedDragon: return I(title: "Bearded Dragon", emoji: "🐉", category: .reptile, favorite: .carrot, voice: "Funk", speed: 54,
                                      lines: ["Nice beard, right?", "*arm wave*", "Basking time."])
        case .frilledLizard: return I(title: "Frilled Lizard", emoji: "🦎", category: .reptile, favorite: .fish, voice: "Funk", speed: 90,
                                      lines: ["FRILL MODE!", "Boo!", "Run on two legs!"])
        case .komodo: return I(title: "Komodo Dragon", emoji: "🐉", category: .reptile, favorite: .drumstick, voice: "Basso", speed: 52,
                               lines: ["Biggest lizard here.", "Dragon. Real one.", "Hungry."])
        case .gilaMonster: return I(title: "Gila Monster", emoji: "🦎", category: .reptile, favorite: .drumstick, voice: "Funk", speed: 36,
                                    lines: ["Monster? Rude.", "Beady and cute.", "Desert vibes."])
        case .crocodile: return I(title: "Crocodile", emoji: "🐊", category: .reptile, favorite: .fish, voice: "Basso", speed: 44,
                                  lines: ["Smile!", "Snap snap.", "See you later!"])
        case .alligator: return I(title: "Alligator", emoji: "🐊", category: .reptile, favorite: .fish, voice: "Basso", speed: 42,
                                  lines: ["In a while!", "Swamp life.", "Chomp?"])
        case .snake: return I(title: "Snake", emoji: "🐍", category: .reptile, favorite: .drumstick, voice: "Blow", speed: 58,
                              lines: ["Sssup?", "Hisss.", "No legs, no problem."])
        case .python: return I(title: "Python", emoji: "🐍", category: .reptile, favorite: .drumstick, voice: "Blow", speed: 40,
                               lines: ["Hug time.", "import cuddles", "Sssqueeze."])
        case .cobra: return I(title: "Cobra", emoji: "🐍", category: .reptile, favorite: .drumstick, voice: "Blow", speed: 52,
                              lines: ["Hood up!", "Dance with me.", "Sss... hi."])
        }
    }
}

struct Look {
    var body: UInt32, belly: UInt32, dark: UInt32, nose: UInt32, inner: UInt32, eye: UInt32
    var head: UInt32
    var leg: UInt32, legFar: UInt32, sock: UInt32?, sockFar: UInt32?, sockLen: Int
    var bodyRx: Double, bodyRy: Double, legLen: Int, headRx: Double, headRy: Double
    var ears: EarKind, tail: TailKind, muzzle: MuzzleKind, pattern: Pattern
    var earColor: UInt32
    var tailColor: UInt32, tailRing: UInt32?, tailTip: UInt32?, tailLen: Int
    var horns: HornKind?, hornColor: UInt32
    var mane: ManeKind?, maneColor: UInt32
    var hump = false, neck = 0.0, teeth = false
    var tinyTail = false, ringEvery = 3, chunky = false
    /// Legless: drawn as a slithering chain instead of a quadruped.
    var serpent = false
}

/// Perceived brightness 0...1.
func luma(_ c: UInt32) -> Double {
    let r = Double((c >> 24) & 0xFF), g = Double((c >> 16) & 0xFF), b = Double((c >> 8) & 0xFF)
    return (0.299 * r + 0.587 * g + 0.114 * b) / 255
}

extension Species {
    var look: Look {
        func make(body: UInt32, belly: UInt32, dark: UInt32, nose: UInt32 = rgb(0x2A1F2D), inner: UInt32? = nil,
                  head: UInt32? = nil, leg: UInt32? = nil, sock: UInt32? = nil, sockLen: Int = 3, eye: UInt32 = rgb(0x2A1F2D),
                  rx: Double, ry: Double, legLen: Int, hrx: Double, hry: Double,
                  ears: EarKind, tail: TailKind, muzzle: MuzzleKind, pattern: Pattern = .none,
                  earColor: UInt32? = nil, tailColor: UInt32? = nil, ring: UInt32? = nil, tip: UInt32? = nil, tailLen: Int = 8,
                  horns: HornKind? = nil, hornColor: UInt32 = rgb(0xEDE3C8), mane: ManeKind? = nil, maneColor: UInt32? = nil,
                  hump: Bool = false, neck: Double = 0, teeth: Bool = false,
                  tinyTail: Bool = false, ringEvery: Int = 3, chunky: Bool = false, serpent: Bool = false) -> Look {
            let lg = leg ?? body
            return Look(body: body, belly: belly, dark: dark, nose: nose, inner: inner ?? belly, eye: eye,
                        head: head ?? body, leg: lg, legFar: shade(lg, lg == dark ? 0.75 : 0.82),
                        sock: sock, sockFar: sock.map { shade($0, 0.75) }, sockLen: sockLen,
                        bodyRx: rx, bodyRy: ry, legLen: legLen, headRx: hrx, headRy: hry,
                        ears: ears, tail: tail, muzzle: muzzle, pattern: pattern,
                        earColor: earColor ?? (head ?? body), tailColor: tailColor ?? body,
                        tailRing: ring, tailTip: tip, tailLen: tailLen,
                        horns: horns, hornColor: hornColor, mane: mane, maneColor: maneColor ?? dark,
                        hump: hump, neck: neck, teeth: teeth, tinyTail: tinyTail, ringEvery: ringEvery, chunky: chunky, serpent: serpent)
        }
        let ink = rgb(0x2A1F2D)
        switch self {
        case .panda:
            let dark = rgb(0x37323F)
            return make(body: rgb(0xF8F4EE), belly: rgb(0xFFFFFF), dark: dark, nose: dark, inner: dark, leg: dark,
                        rx: 8, ry: 5, legLen: 4, hrx: 5, hry: 4.5, ears: .round, tail: .stub, muzzle: .round, pattern: .panda,
                        earColor: dark, chunky: true)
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
                        rx: 6.5, ry: 4.6, legLen: 3, hrx: 4.4, hry: 4, ears: .long, tail: .puff, muzzle: .small)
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
            return make(body: rgb(0xF59A3A), belly: rgb(0xFFF6EA), dark: ink, inner: rgb(0xFFF6EA),
                        rx: 8.5, ry: 4.6, legLen: 5, hrx: 5, hry: 4.3, ears: .round, tail: .thin, muzzle: .small, pattern: .tiger,
                        ring: ink, tailLen: 9, ringEvery: 2)
        case .pig:
            return make(body: rgb(0xF7B3C2), belly: rgb(0xFFD3DC), dark: rgb(0xE07F98), nose: rgb(0xE07F98), inner: rgb(0xE07F98),
                        rx: 7.5, ry: 5, legLen: 3, hrx: 4.6, hry: 4.1, ears: .floppy, tail: .curly, muzzle: .pig,
                        earColor: rgb(0xF29AAE))
        case .sheep:
            let face = rgb(0x4A4250)
            return make(body: rgb(0xF7F4EC), belly: rgb(0xFFFFFF), dark: face, inner: rgb(0xF3A9B7),
                        head: face, leg: face, rx: 7.5, ry: 4.8, legLen: 4, hrx: 4.0, hry: 3.6,
                        ears: .floppy, tail: .stub, muzzle: .round, pattern: .sheep, earColor: face)
        case .mouse:
            return make(body: rgb(0xB9B3C4), belly: rgb(0xEEE9F3), dark: rgb(0x8E879B), nose: rgb(0xFF8DA1), inner: rgb(0xFFB5C4),
                        rx: 6, ry: 3.6, legLen: 2, hrx: 3.9, hry: 3.5, ears: .mouse, tail: .thin, muzzle: .small,
                        tailColor: rgb(0xF2A3B3), tailLen: 11, tinyTail: true)

        // MARK: home
        case .hamster:
            return make(body: rgb(0xE8A866), belly: rgb(0xFFF3E0), dark: rgb(0xB8783E), nose: rgb(0xFF8DA1), inner: rgb(0xFFB5C4),
                        rx: 6, ry: 4.4, legLen: 2, hrx: 4.4, hry: 4, ears: .round, tail: .none, muzzle: .small, pattern: .fox)
        case .guineaPig:
            return make(body: rgb(0xF4EFE6), belly: rgb(0xFFFFFF), dark: rgb(0xA8683A), nose: rgb(0xFF8DA1), inner: rgb(0xFFB5C4),
                        head: rgb(0xA8683A), rx: 7, ry: 4.6, legLen: 2, hrx: 4.3, hry: 3.8, ears: .tiny, tail: .none,
                        muzzle: .round, pattern: .patches)
        case .chinchilla:
            return make(body: rgb(0xB4B2BE), belly: rgb(0xEDEBF2), dark: rgb(0x85838F), nose: rgb(0xFF8DA1), inner: rgb(0xF3C4CF),
                        rx: 6.2, ry: 4.6, legLen: 2, hrx: 4.3, hry: 4, ears: .mouse, tail: .bushy, muzzle: .small)
        case .ferret:
            let dark = rgb(0x5E4C40)
            return make(body: rgb(0xEADCC6), belly: rgb(0xFFF7EA), dark: dark, nose: rgb(0xFF8DA1), sock: dark, sockLen: 3,
                        rx: 8.6, ry: 3.2, legLen: 2, hrx: 4.0, hry: 3.3, ears: .tiny, tail: .thin, muzzle: .long, pattern: .mask,
                        tailColor: dark, tailLen: 8)
        case .rat:
            return make(body: rgb(0x8D8592), belly: rgb(0xD9D3DD), dark: rgb(0x625B68), nose: rgb(0xFF8DA1), inner: rgb(0xFFB5C4),
                        rx: 7, ry: 3.8, legLen: 2, hrx: 4.0, hry: 3.4, ears: .mouse, tail: .thin, muzzle: .small,
                        tailColor: rgb(0xF2A3B3), tailLen: 13, tinyTail: true)
        case .dalmatian:
            return make(body: rgb(0xFBFAF7), belly: rgb(0xFFFFFF), dark: ink, inner: rgb(0xFFFFFF),
                        rx: 7.8, ry: 4.0, legLen: 6, hrx: 4.5, hry: 3.9, ears: .floppy, tail: .thin, muzzle: .dog, pattern: .spots,
                        earColor: ink, tailLen: 8)
        case .corgi:
            return make(body: rgb(0xE8954A), belly: rgb(0xFFF6EA), dark: rgb(0xB8702F), inner: rgb(0xFFD8B8), sock: rgb(0xFFF6EA), sockLen: 2,
                        rx: 8, ry: 4.2, legLen: 2, hrx: 4.6, hry: 4, ears: .bigPointy, tail: .stub, muzzle: .dog, pattern: .dog)
        case .husky:
            return make(body: rgb(0x6D7080), belly: rgb(0xFFFFFF), dark: rgb(0x40434F), inner: rgb(0xF3D9E0), sock: rgb(0xFFFFFF),
                        eye: rgb(0x3C9DE0), rx: 7.8, ry: 4.2, legLen: 5, hrx: 4.6, hry: 4, ears: .pointy, tail: .bushy,
                        muzzle: .dog, pattern: .fox, tip: rgb(0xFFFFFF))
        case .blackCat:
            let b = rgb(0x2F2B38)
            return make(body: b, belly: rgb(0x3B3646), dark: rgb(0x221F29), nose: rgb(0xFF8DA1), inner: rgb(0xFF9DB0),
                        eye: rgb(0xF5D04A), rx: 7.5, ry: 4, legLen: 5, hrx: 4.5, hry: 4, ears: .pointy, tail: .thin, muzzle: .small)

        // MARK: farm
        case .cow:
            return make(body: rgb(0xF7F5F1), belly: rgb(0xFFFFFF), dark: rgb(0x3A3238), nose: rgb(0xE88FA3), inner: rgb(0xF3B3C2),
                        rx: 9, ry: 5, legLen: 5, hrx: 4.2, hry: 3.8, ears: .tiny, tail: .tuft, muzzle: .horse, pattern: .patches,
                        tailLen: 9, horns: .short)
        case .horse:
            let dark = rgb(0x3B2A22)
            return make(body: rgb(0x9A5B34), belly: rgb(0xB8774E), dark: dark, inner: rgb(0x6E3E22), sock: rgb(0xF5EFE6), sockLen: 2,
                        rx: 8.4, ry: 4.4, legLen: 7, hrx: 3.8, hry: 3.2, ears: .pointy, tail: .bushy, muzzle: .horse,
                        tailColor: dark, mane: .neck, maneColor: dark, neck: 2)
        case .donkey:
            return make(body: rgb(0x9E9CA6), belly: rgb(0xE9E7EC), dark: rgb(0x4E4C56), inner: rgb(0xE9E7EC),
                        rx: 7.8, ry: 4.4, legLen: 5, hrx: 3.8, hry: 3.3, ears: .long, tail: .tuft, muzzle: .horse,
                        mane: .neck, neck: 1)
        case .goat:
            return make(body: rgb(0xEFE8DC), belly: rgb(0xFFFFFF), dark: rgb(0x8B7B68), nose: rgb(0xD9A0AC), inner: rgb(0xF3C4CF),
                        rx: 7.2, ry: 4.2, legLen: 5, hrx: 3.8, hry: 3.3, ears: .floppy, tail: .stub, muzzle: .horse,
                        earColor: rgb(0xD8CDBB), horns: .curved, hornColor: rgb(0x9A8A76))
        case .llama:
            return make(body: rgb(0xF3E8D5), belly: rgb(0xFFFFFF), dark: rgb(0x8C7B66), inner: rgb(0xE5C9AE),
                        rx: 7.5, ry: 4.4, legLen: 6, hrx: 3.6, hry: 3.2, ears: .bigPointy, tail: .stub, muzzle: .horse,
                        pattern: .sheep, neck: 3)
        case .alpaca:
            return make(body: rgb(0xDDB78E), belly: rgb(0xF2DCC2), dark: rgb(0x8A6A4C), inner: rgb(0xF2DCC2),
                        rx: 7.5, ry: 4.8, legLen: 5, hrx: 3.9, hry: 3.5, ears: .pointy, tail: .stub, muzzle: .round,
                        pattern: .sheep, neck: 2)
        case .camel:
            return make(body: rgb(0xD6AE74), belly: rgb(0xEAD0A6), dark: rgb(0x9C7444), inner: rgb(0xB88E58),
                        rx: 8.4, ry: 4.2, legLen: 7, hrx: 3.8, hry: 3.2, ears: .tiny, tail: .tuft, muzzle: .horse,
                        hump: true, neck: 2)

        // MARK: forest
        case .wolf:
            return make(body: rgb(0x8E8A98), belly: rgb(0xE9E6EC), dark: rgb(0x4E4A57), inner: rgb(0xD9D4DE),
                        eye: rgb(0xC9922A), rx: 8, ry: 4.1, legLen: 6, hrx: 4.4, hry: 3.8, ears: .pointy, tail: .bushy,
                        muzzle: .long, pattern: .fox, tip: rgb(0x4E4A57))
        case .brownBear:
            return make(body: rgb(0x8A5A3B), belly: rgb(0xB68862), dark: rgb(0x5A3824), inner: rgb(0x5A3824),
                        rx: 9, ry: 5.2, legLen: 4, hrx: 5, hry: 4.4, ears: .round, tail: .stub, muzzle: .round, chunky: true)
        case .deer:
            return make(body: rgb(0xB8784A), belly: rgb(0xF5E6D2), dark: rgb(0xFBF3E6), inner: rgb(0xF5E6D2),
                        rx: 7.6, ry: 4, legLen: 7, hrx: 3.8, hry: 3.3, ears: .pointy, tail: .puff, muzzle: .horse, pattern: .spots,
                        horns: .antlers, hornColor: rgb(0x8A6A4A), neck: 1)
        case .moose:
            return make(body: rgb(0x5E4636), belly: rgb(0x7A5E4A), dark: rgb(0x3A2A20), inner: rgb(0x7A5E4A), leg: rgb(0x7A6656),
                        rx: 8.8, ry: 4.8, legLen: 7, hrx: 4.2, hry: 3.4, ears: .pointy, tail: .stub, muzzle: .horse,
                        horns: .palm, hornColor: rgb(0xD2BC94), hump: true)
        case .reindeer:
            return make(body: rgb(0x9A7A5E), belly: rgb(0xEDE3D2), dark: rgb(0x5E4636), nose: rgb(0xE23B4A), inner: rgb(0xEDE3D2),
                        rx: 7.8, ry: 4.2, legLen: 6, hrx: 3.9, hry: 3.3, ears: .pointy, tail: .puff, muzzle: .horse,
                        horns: .antlers, hornColor: rgb(0xC9A97E), neck: 1)
        case .squirrel:
            return make(body: rgb(0xC6713A), belly: rgb(0xF7E4CD), dark: rgb(0x8A4A22), inner: rgb(0xF7E4CD),
                        rx: 6, ry: 3.8, legLen: 2, hrx: 4.0, hry: 3.6, ears: .pointy, tail: .bushy, muzzle: .small, pattern: .fox,
                        ring: rgb(0xD98A4E))
        case .chipmunk:
            return make(body: rgb(0xC9935A), belly: rgb(0xF7E8D2), dark: rgb(0x4A3426), nose: rgb(0xFF8DA1), inner: rgb(0xF3C4CF),
                        rx: 6, ry: 3.8, legLen: 2, hrx: 4.0, hry: 3.6, ears: .round, tail: .bushy, muzzle: .small, pattern: .chipmunk,
                        ring: rgb(0x8A5E3A))
        case .hedgehog:
            return make(body: rgb(0x8C6E52), belly: rgb(0xE9D2B4), dark: rgb(0x4E3A2A), inner: rgb(0xE9D2B4),
                        head: rgb(0xE9D2B4), leg: rgb(0xC8A882), rx: 7, ry: 4.6, legLen: 2, hrx: 3.6, hry: 3.2,
                        ears: .tiny, tail: .none, muzzle: .long, pattern: .spines)
        case .skunk:
            let b = rgb(0x2E2A34)
            return make(body: b, belly: b, dark: rgb(0x221E27), nose: ink, inner: rgb(0x4A4452), eye: rgb(0x2A1F2D),
                        rx: 7.4, ry: 4.4, legLen: 3, hrx: 4.3, hry: 3.8, ears: .round, tail: .bushy, muzzle: .small, pattern: .skunk,
                        ring: rgb(0xFFFFFF), tip: rgb(0xFFFFFF))
        case .beaver:
            return make(body: rgb(0x8A5A36), belly: rgb(0xB0805A), dark: rgb(0x5A3A22), inner: rgb(0x5A3A22),
                        rx: 7.6, ry: 4.6, legLen: 2, hrx: 4.4, hry: 3.9, ears: .tiny, tail: .flat, muzzle: .round,
                        tailColor: rgb(0x4F3E36), teeth: true)
        case .otter:
            return make(body: rgb(0x7A5238), belly: rgb(0xD2B08C), dark: rgb(0x4E3424), inner: rgb(0x4E3424),
                        rx: 8, ry: 3.6, legLen: 2, hrx: 4.2, hry: 3.6, ears: .tiny, tail: .thin, muzzle: .round, pattern: .fox,
                        tailLen: 8)
        case .badger:
            let dark = rgb(0x2E2A34)
            return make(body: rgb(0x8E8C96), belly: rgb(0x5A5862), dark: dark, inner: rgb(0xFFFFFF), head: rgb(0xFFFFFF), leg: dark,
                        rx: 8, ry: 4.2, legLen: 2, hrx: 4.2, hry: 3.6, ears: .tiny, tail: .stub, muzzle: .long, pattern: .badger)
        case .lynx:
            return make(body: rgb(0xC9A27A), belly: rgb(0xF3E6D5), dark: rgb(0x4A382C), nose: rgb(0xE88FA3), inner: rgb(0xF3E6D5),
                        rx: 7.6, ry: 4.2, legLen: 6, hrx: 4.6, hry: 4, ears: .bigPointy, tail: .stub, muzzle: .small, pattern: .spots)
        case .possum:
            return make(body: rgb(0xB9B5BE), belly: rgb(0xE9E6EC), dark: rgb(0x3A3742), nose: rgb(0xFF8DA1), inner: rgb(0xFFB5C4),
                        head: rgb(0xF7F5F8), leg: rgb(0x3A3742), rx: 7, ry: 4.2, legLen: 3, hrx: 4.0, hry: 3.5,
                        ears: .round, tail: .thin, muzzle: .long, earColor: rgb(0x3A3742), tailColor: rgb(0xF2C4CF), tailLen: 10, tinyTail: true)
        case .porcupine:
            return make(body: rgb(0x5E4A3C), belly: rgb(0x8A7262), dark: rgb(0x3A2C22), inner: rgb(0x8A7262),
                        head: rgb(0x6E5848), rx: 7.6, ry: 4.8, legLen: 2, hrx: 3.8, hry: 3.3, ears: .tiny, tail: .stub,
                        muzzle: .round, pattern: .spines, tailColor: rgb(0x3A2C22))
        case .arcticFox:
            return make(body: rgb(0xF7F7FB), belly: rgb(0xFFFFFF), dark: rgb(0xA8B0C2), nose: ink, inner: rgb(0xE6E8F0),
                        rx: 7.5, ry: 4.0, legLen: 5, hrx: 4.3, hry: 3.7, ears: .round, tail: .bushy, muzzle: .long)
        case .polarBear:
            return make(body: rgb(0xF5F2E8), belly: rgb(0xFFFFFF), dark: rgb(0xC9C3B5), nose: ink, inner: rgb(0xC9C3B5),
                        rx: 9, ry: 5.2, legLen: 4, hrx: 4.8, hry: 4.2, ears: .round, tail: .stub, muzzle: .round, chunky: true)

        // MARK: wild
        case .lion:
            return make(body: rgb(0xE6AE5A), belly: rgb(0xF7DFB4), dark: rgb(0x8A5428), nose: rgb(0x9A4A3A), inner: rgb(0x8A5428),
                        rx: 8.6, ry: 4.6, legLen: 5, hrx: 4.6, hry: 4.0, ears: .round, tail: .tuft, muzzle: .small,
                        tip: rgb(0x7A3E1E), tailLen: 10, mane: .lion, maneColor: rgb(0xA4562A))
        case .leopard:
            return make(body: rgb(0xF2B85A), belly: rgb(0xFFF1D6), dark: rgb(0x3B2A22), nose: rgb(0xE88FA3),
                        rx: 8.2, ry: 4.2, legLen: 5, hrx: 4.6, hry: 4, ears: .round, tail: .thin, muzzle: .small, pattern: .spots,
                        ring: rgb(0x3B2A22), tailLen: 10)
        case .cheetah:
            return make(body: rgb(0xF0C474), belly: rgb(0xFFF4DE), dark: ink, nose: ink,
                        rx: 8, ry: 3.7, legLen: 7, hrx: 4.2, hry: 3.7, ears: .round, tail: .thin, muzzle: .small, pattern: .spots,
                        ring: ink, tailLen: 10, ringEvery: 2)
        case .snowLeopard:
            return make(body: rgb(0xE8E6E2), belly: rgb(0xFFFFFF), dark: rgb(0x55505C), nose: rgb(0xE88FA3),
                        rx: 8, ry: 4.3, legLen: 5, hrx: 4.6, hry: 4, ears: .round, tail: .bushy, muzzle: .small, pattern: .spots,
                        ring: rgb(0xBDB8C2))
        case .panther:
            return make(body: rgb(0x2C2833), belly: rgb(0x36323F), dark: rgb(0x1E1B24), nose: rgb(0x4A4452), inner: rgb(0x4A4452),
                        eye: rgb(0x9BE07A), rx: 8.4, ry: 4.4, legLen: 5, hrx: 4.6, hry: 4, ears: .round, tail: .thin,
                        muzzle: .small, tailLen: 10)
        case .hyena:
            return make(body: rgb(0xC8AE80), belly: rgb(0xE6D6B6), dark: rgb(0x4E3E2E), inner: rgb(0x4E3E2E),
                        rx: 7.8, ry: 4.4, legLen: 6, hrx: 4.4, hry: 3.8, ears: .round, tail: .tuft, muzzle: .dog, pattern: .spots,
                        mane: .neck)
        case .elephant:
            return make(body: rgb(0xA19EAD), belly: rgb(0xB9B6C4), dark: rgb(0x6E6B7A), nose: rgb(0x6E6B7A), inner: rgb(0xD9B3C2),
                        rx: 9.6, ry: 6, legLen: 5, hrx: 4.8, hry: 4.6, ears: .elephant, tail: .tuft, muzzle: .trunk, chunky: true)
        case .rhino:
            return make(body: rgb(0x9C99A6), belly: rgb(0xB4B1BE), dark: rgb(0x66636F), inner: rgb(0xD0C4CC),
                        rx: 9.6, ry: 5.4, legLen: 4, hrx: 4.6, hry: 3.8, ears: .pointy, tail: .tuft, muzzle: .horse,
                        horns: .nose, hornColor: rgb(0xD9D2C4), chunky: true)
        case .hippo:
            return make(body: rgb(0x9A8AA2), belly: rgb(0xD8A9B8), dark: rgb(0x6A5A74), nose: rgb(0x5A4A62), inner: rgb(0xE8A9BA),
                        rx: 9.6, ry: 5.8, legLen: 3, hrx: 4.8, hry: 4.2, ears: .tiny, tail: .stub, muzzle: .hippo, chunky: true)
        case .zebra:
            return make(body: rgb(0xFBFAF8), belly: rgb(0xFFFFFF), dark: ink, nose: ink, inner: rgb(0xD9D4DE),
                        rx: 8.2, ry: 4.4, legLen: 6, hrx: 3.8, hry: 3.2, ears: .pointy, tail: .tuft, muzzle: .horse, pattern: .zebra,
                        mane: .neck, maneColor: ink, neck: 2)
        case .giraffe:
            return make(body: rgb(0xF2C468), belly: rgb(0xFBE3B0), dark: rgb(0x9A5A2E), inner: rgb(0xFBE3B0),
                        rx: 7.4, ry: 3.8, legLen: 7, hrx: 3.6, hry: 3.1, ears: .pointy, tail: .tuft, muzzle: .horse, pattern: .patches,
                        horns: .ossicones, hornColor: rgb(0x8A5A2E), mane: .neck, maneColor: rgb(0x9A5A2E), neck: 4)
        case .meerkat:
            return make(body: rgb(0xD8B88A), belly: rgb(0xF2E2C6), dark: rgb(0x5A4632), nose: ink, inner: rgb(0x5A4632),
                        rx: 6.6, ry: 3.6, legLen: 4, hrx: 3.8, hry: 3.3, ears: .tiny, tail: .thin, muzzle: .long, pattern: .mask,
                        tip: rgb(0x3A2C22), tailLen: 8)
        case .fennec:
            return make(body: rgb(0xF3D3A0), belly: rgb(0xFFF6E8), dark: rgb(0xB0885A), inner: rgb(0xFFD9C8),
                        rx: 6.6, ry: 3.8, legLen: 4, hrx: 4.0, hry: 3.6, ears: .giant, tail: .bushy, muzzle: .long, pattern: .fox,
                        tip: rgb(0x4A3426))

        // MARK: exotic
        case .koala:
            return make(body: rgb(0xA3A2AE), belly: rgb(0xEDEAF2), dark: rgb(0x5E5D6A), nose: rgb(0x3A3742), inner: rgb(0xF3F1F6),
                        rx: 7.4, ry: 4.8, legLen: 3, hrx: 4.8, hry: 4.2, ears: .mouse, tail: .none, muzzle: .koala, chunky: true)
        case .kangaroo:
            return make(body: rgb(0xC98A5A), belly: rgb(0xEFD2B2), dark: rgb(0x8A5A36), inner: rgb(0xEFD2B2),
                        rx: 7.6, ry: 4.6, legLen: 4, hrx: 3.8, hry: 3.3, ears: .bigPointy, tail: .thin, muzzle: .horse, pattern: .fox,
                        tailLen: 10, neck: 1)
        case .quokka:
            return make(body: rgb(0xA0805E), belly: rgb(0xD8BE9C), dark: rgb(0x6A5038), inner: rgb(0x6A5038),
                        rx: 6.6, ry: 4.4, legLen: 2, hrx: 4.4, hry: 3.9, ears: .round, tail: .thin, muzzle: .round, pattern: .fox,
                        tailLen: 6)
        case .wombat:
            return make(body: rgb(0x8C7764), belly: rgb(0xA8927E), dark: rgb(0x5A4A3C), nose: rgb(0x3A2C22), inner: rgb(0x5A4A3C),
                        rx: 8.2, ry: 5, legLen: 2, hrx: 4.6, hry: 4, ears: .tiny, tail: .none, muzzle: .round, chunky: true)
        case .platypus:
            return make(body: rgb(0x7A5A44), belly: rgb(0xA88466), dark: rgb(0x4E3A2C), nose: rgb(0x3A3742), inner: rgb(0x4E3A2C),
                        rx: 7.6, ry: 3.6, legLen: 2, hrx: 3.8, hry: 3.3, ears: .none, tail: .flat, muzzle: .bill,
                        tailColor: rgb(0x6A4E3A))
        case .capybara:
            return make(body: rgb(0xA87850), belly: rgb(0xB88A62), dark: rgb(0x6E4A2E), nose: rgb(0x3A2C22), inner: rgb(0x6E4A2E),
                        rx: 8.6, ry: 5, legLen: 3, hrx: 4.4, hry: 3.6, ears: .tiny, tail: .none, muzzle: .horse, chunky: true)
        case .tapir:
            let dark = rgb(0x2E2A34)
            return make(body: dark, belly: dark, dark: rgb(0x1E1B24), nose: rgb(0x1E1B24), inner: rgb(0xF2F0F4),
                        rx: 8.8, ry: 5, legLen: 4, hrx: 4.2, hry: 3.6, ears: .round, tail: .stub, muzzle: .trunk, pattern: .saddle,
                        earColor: dark)
        case .okapi:
            let dark = rgb(0x4A2E28)
            return make(body: dark, belly: rgb(0x5E3C34), dark: rgb(0xFBF6EE), nose: ink, inner: rgb(0xFBF6EE),
                        head: rgb(0xE9D8C2), leg: rgb(0xFBF6EE), rx: 7.8, ry: 4.2, legLen: 6, hrx: 3.8, hry: 3.2,
                        ears: .bigPointy, tail: .tuft, muzzle: .horse, pattern: .zebra, earColor: dark, neck: 2)
        case .anteater:
            return make(body: rgb(0x9A8A78), belly: rgb(0xC8B8A4), dark: rgb(0x2E2A34), nose: ink, inner: rgb(0x2E2A34),
                        leg: rgb(0xEDE6DC), rx: 8.4, ry: 4.4, legLen: 4, hrx: 3.2, hry: 2.9, ears: .tiny, tail: .bushy,
                        muzzle: .snout, pattern: .skunk, tailColor: rgb(0x7A6A58))
        case .armadillo:
            return make(body: rgb(0xB8A48C), belly: rgb(0xE6D7C4), dark: rgb(0x8A765E), nose: rgb(0xE88FA3), inner: rgb(0xE6D7C4),
                        head: rgb(0xC8B49C), leg: rgb(0xE6D7C4), rx: 7.6, ry: 4.6, legLen: 2, hrx: 3.6, hry: 3.1,
                        ears: .pointy, tail: .thin, muzzle: .long, pattern: .bands, tailLen: 7)
        case .lemur:
            let dark = rgb(0x2E2A34)
            return make(body: rgb(0xA8A4B0), belly: rgb(0xF5F3F7), dark: dark, nose: ink, inner: rgb(0xF5F3F7),
                        head: rgb(0xF5F3F7), eye: rgb(0xE89A2A), rx: 7, ry: 4, legLen: 4, hrx: 4.0, hry: 3.6,
                        ears: .pointy, tail: .thin, muzzle: .long, pattern: .mask, tailColor: rgb(0xF5F3F7), ring: dark,
                        tailLen: 13, ringEvery: 2)
        case .pangolin:
            return make(body: rgb(0xA67C52), belly: rgb(0xD9BC98), dark: rgb(0x6E4E30), nose: ink, inner: rgb(0xD9BC98),
                        head: rgb(0xC8A47C), leg: rgb(0xC8A47C), rx: 8, ry: 4.6, legLen: 2, hrx: 3.4, hry: 3,
                        ears: .none, tail: .bushy, muzzle: .long, pattern: .scales, tailColor: rgb(0x8E6642))
        case .sloth:
            return make(body: rgb(0xA89070), belly: rgb(0xD8C4A6), dark: rgb(0x4A3A2C), nose: rgb(0x3A2C22), inner: rgb(0xD8C4A6),
                        head: rgb(0xE6D6BC), rx: 7.6, ry: 4.6, legLen: 3, hrx: 4.2, hry: 3.8, ears: .none, tail: .none,
                        muzzle: .round, pattern: .mask)

        // MARK: reptiles
        case .turtle:
            let skin = rgb(0x8CC46A)
            return make(body: rgb(0x4E8A4A), belly: rgb(0xE9D98A), dark: rgb(0x2F5E34), nose: ink, inner: skin,
                        head: skin, leg: skin, rx: 7.4, ry: 4.8, legLen: 2, hrx: 3.2, hry: 2.8, ears: .none,
                        tail: .reptile, muzzle: .beak, pattern: .shell, tailColor: skin, tailLen: 3)
        case .tortoise:
            let skin = rgb(0xB8A27E)
            return make(body: rgb(0xA0703E), belly: rgb(0xE6C98E), dark: rgb(0x5E3E22), nose: ink, inner: skin,
                        head: skin, leg: skin, rx: 8, ry: 5.6, legLen: 3, hrx: 3.2, hry: 2.8, ears: .none,
                        tail: .reptile, muzzle: .beak, pattern: .shell, tailColor: skin, tailLen: 3, chunky: true)
        case .gecko:
            return make(body: rgb(0x7ED67A), belly: rgb(0xD8F2B8), dark: rgb(0x3E9A52), nose: rgb(0x3E9A52), inner: rgb(0xD8F2B8),
                        eye: rgb(0xE8A52A), rx: 6, ry: 2.6, legLen: 2, hrx: 3.4, hry: 2.6, ears: .none, tail: .reptile,
                        muzzle: .lizard, pattern: .spots, tailLen: 10)
        case .leopardGecko:
            return make(body: rgb(0xF2CF5A), belly: rgb(0xFFF4D2), dark: rgb(0x4A3A2E), nose: rgb(0x4A3A2E), inner: rgb(0xFFF4D2),
                        rx: 6.2, ry: 2.8, legLen: 2, hrx: 3.6, hry: 2.8, ears: .none, tail: .reptile, muzzle: .lizard,
                        pattern: .spots, ring: rgb(0xE8E2D6), tailLen: 8, ringEvery: 2)
        case .iguana:
            return make(body: rgb(0x6CB85A), belly: rgb(0xBFE29A), dark: rgb(0x3E7A3A), nose: rgb(0x3E7A3A), inner: rgb(0xBFE29A),
                        eye: rgb(0xD98A2A), rx: 7.2, ry: 3.2, legLen: 3, hrx: 3.6, hry: 3, ears: .none, tail: .reptile,
                        muzzle: .lizard, pattern: .ridge, ring: rgb(0x4E9246), tailLen: 11)
        case .chameleon:
            return make(body: rgb(0x5ED0B0), belly: rgb(0xF2E86A), dark: rgb(0x2E9A86), nose: rgb(0x2E9A86), inner: rgb(0xF2E86A),
                        eye: rgb(0xF29A4A), rx: 6.6, ry: 3.2, legLen: 3, hrx: 3.4, hry: 3.0, ears: .none, tail: .spiral,
                        muzzle: .lizard, pattern: .ridge, tailColor: rgb(0x3A9E86))
        case .beardedDragon:
            return make(body: rgb(0xD8A866), belly: rgb(0xF2DDB4), dark: rgb(0x9A6A36), nose: rgb(0x7A5228), inner: rgb(0xF2DDB4),
                        rx: 7, ry: 3.4, legLen: 2, hrx: 3.8, hry: 3.2, ears: .beard, tail: .reptile, muzzle: .lizard,
                        pattern: .ridge, earColor: rgb(0xB8844A), tailLen: 9)
        case .frilledLizard:
            return make(body: rgb(0xA8875E), belly: rgb(0xE6D2B0), dark: rgb(0x6A4E32), nose: rgb(0x6A4E32), inner: rgb(0xF29A4A),
                        rx: 6.2, ry: 3, legLen: 4, hrx: 3.4, hry: 2.8, ears: .frill, tail: .reptile, muzzle: .lizard,
                        earColor: rgb(0xE8743A), tailLen: 10)
        case .komodo:
            return make(body: rgb(0x8A8270), belly: rgb(0xB0A890), dark: rgb(0x5E5848), nose: rgb(0x4E4838), inner: rgb(0xB0A890),
                        eye: rgb(0xD9A43A), rx: 8.4, ry: 3.6, legLen: 3, hrx: 3.8, hry: 3, ears: .none, tail: .reptile,
                        muzzle: .lizard, pattern: .scales, tailLen: 10)
        case .gilaMonster:
            return make(body: rgb(0xF29A5A), belly: rgb(0xF7C8A0), dark: rgb(0x2E2A34), nose: rgb(0x2E2A34), inner: rgb(0xF7C8A0),
                        head: rgb(0x2E2A34), rx: 7, ry: 3.2, legLen: 2, hrx: 3.6, hry: 2.9, ears: .none, tail: .reptile,
                        muzzle: .lizard, pattern: .bands, ring: rgb(0x2E2A34), tailLen: 7, ringEvery: 2, chunky: true)
        case .crocodile:
            return make(body: rgb(0x5E8A4A), belly: rgb(0xD2D69A), dark: rgb(0x3A5E30), nose: rgb(0x2E4A26), inner: rgb(0xD2D69A),
                        eye: rgb(0xE8C23A), rx: 8.4, ry: 3.4, legLen: 2, hrx: 3.4, hry: 2.8, ears: .none, tail: .reptile,
                        muzzle: .croc, pattern: .ridge, ring: rgb(0x4A7440), tailLen: 10, teeth: true)
        case .alligator:
            return make(body: rgb(0x4A5A42), belly: rgb(0xC8C49A), dark: rgb(0x2E3A2A), nose: rgb(0x2A3226), inner: rgb(0xC8C49A),
                        eye: rgb(0xC9D63A), rx: 8.4, ry: 3.6, legLen: 2, hrx: 3.6, hry: 2.9, ears: .none, tail: .reptile,
                        muzzle: .croc, pattern: .ridge, tailLen: 10)
        case .snake:
            return make(body: rgb(0x7CCB5E), belly: rgb(0xE8F0A0), dark: rgb(0x4E9A40), nose: rgb(0x4E9A40), inner: rgb(0xE8F0A0),
                        eye: rgb(0xE8C23A), rx: 9, ry: 1.8, legLen: 0, hrx: 3.2, hry: 2.6, ears: .none, tail: .none,
                        muzzle: .lizard, ring: rgb(0x5EAE48), serpent: true)
        case .python:
            return make(body: rgb(0xD8B878), belly: rgb(0xF2E6C2), dark: rgb(0x6A4A2A), nose: rgb(0x6A4A2A), inner: rgb(0xF2E6C2),
                        rx: 9, ry: 2.2, legLen: 0, hrx: 3.4, hry: 2.8, ears: .none, tail: .none,
                        muzzle: .lizard, ring: rgb(0x8A6238), serpent: true)
        case .cobra:
            return make(body: rgb(0x8A7A5A), belly: rgb(0xE6D6A6), dark: rgb(0x4A3E2A), nose: rgb(0x4A3E2A), inner: rgb(0x4A3E2A),
                        eye: rgb(0xD9A43A), rx: 9, ry: 1.9, legLen: 0, hrx: 3, hry: 2.6, ears: .hood, tail: .none,
                        muzzle: .lizard, earColor: rgb(0xB8A274), ring: rgb(0x6A5C40), serpent: true)
        }
    }
}
