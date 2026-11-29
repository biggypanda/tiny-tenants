<p align="center">
  <img src="docs/icon.png" width="128" alt="Tiny Tenants icon">
</p>

<h1 align="center">Tiny Tenants</h1>

<p align="center">
  Tiny pixel-art pets that move in to your Mac.<br>
  They parachute onto your Dock, climb on top of your windows, chase your cursor, play ball, nap and chat in little speech bubbles.
</p>

<p align="center">
  <a href="https://github.com/biggypanda/tiny-tenants/releases/latest"><b>Download for macOS</b></a> ·
  Free and open source · macOS 14+ · Apple silicon and Intel
</p>

<p align="center">
  <img src="docs/panel.png" width="560" alt="The Tiny Tenants control panel">
</p>

## Install

1. Download `TinyTenants-x.y.z.dmg` from the [latest release](https://github.com/biggypanda/tiny-tenants/releases/latest).
2. Open it and drag **Tiny Tenants** into **Applications**.
3. Launch it. A paw icon appears in the menu bar and your first two tenants parachute in.

The app is signed and notarized by Apple. A Mac App Store version is on the way.

## What they do

- **Live on your desktop.** They walk along the Dock and on top of your windows, jump between windows, and ride along when you drag a window around.
- **Play with you.** Click them to make them hop and talk, double-click for a flip, drag them by the scruff and fling them, hover to pet them, or wiggle the cursor near them and they will pounce.
- **Hold ⌃ Control + ⌥ Option** and everyone runs to your cursor.
- **Food, toys and modes.** Food rain, balls, laser pointer, party mode, snow and Santa hats.

## 85 species

| Category | Species |
| --- | --- |
| Home | Cat, Black Cat, Dog, Dalmatian, Corgi, Husky, Bunny, Mouse, Rat, Hamster, Guinea Pig, Chinchilla, Ferret |
| Farm | Pig, Sheep, Cow, Horse, Donkey, Goat, Llama, Alpaca |
| Forest | Fox, Arctic Fox, Raccoon, Wolf, Brown Bear, Deer, Moose, Reindeer, Squirrel, Chipmunk, Hedgehog, Skunk, Beaver, Otter, Badger, Lynx, Possum, Porcupine |
| Wild | Panda, Tiger, Lion, Leopard, Cheetah, Snow Leopard, Panther, Hyena, Elephant, Rhino, Hippo, Zebra, Giraffe, Camel, Meerkat, Fennec Fox, Polar Bear |
| Exotic | Red Panda, Koala, Kangaroo, Quokka, Wombat, Platypus, Capybara, Tapir, Okapi, Anteater, Armadillo, Lemur, Pangolin, Sloth |
| Reptiles | Turtle, Tortoise, Gecko, Leopard Gecko, Iguana, Chameleon, Bearded Dragon, Frilled Lizard, Komodo Dragon, Gila Monster, Crocodile, Alligator, Snake, Python, Cobra |

Every sprite is drawn pixel by pixel in code from a small set of traits: ears, tails, muzzles, horns, manes, patterns and so on. There are no image files.

<p align="center">
  <img src="docs/sprites.png" width="720" alt="All species in all poses">
</p>

## Control panel

Open it from the paw icon in the menu bar, or by opening the app again.

- **Pets:** search and browse by category, add as many as you like, rename them, switch each one on or off.
- **Motion:** activity level from sleepy to wild, amount of effects, pet size from extra small to large, modes and quick actions.
- **Speech:** turn talking on or off, chatter frequency, speech bubble size and duration, your own custom lines, and "say it now" for any pet.

## Build from source

You only need the Xcode command line tools. No Xcode project.

```bash
git clone https://github.com/biggypanda/tiny-tenants.git
cd tiny-tenants
./build.sh
open "build/Tiny Tenants.app"
```

`./build.sh` makes a universal (Apple silicon + Intel) app, ad-hoc signed for local use.

To build a signed and notarized DMG for distribution:

```bash
SIGN_ID="Developer ID Application: Your Name (TEAMID)" NOTARY_PROFILE=your-profile ./make-dmg.sh
```

### Project layout

| File | What it does |
| --- | --- |
| `Sources/App.swift` | App delegate, transparent overlay window, menus |
| `Sources/World.swift` | Physics, windows as platforms, items, particles |
| `Sources/Pet.swift` | Pet behavior and state machine |
| `Sources/PetPainter.swift` | Procedural pixel-art painter |
| `Sources/Species.swift` | Species list, traits, colors and lines |
| `Sources/Panel.swift` | Retro SwiftUI control panel |
| `Sources/Config.swift` | Settings, saved to UserDefaults |
| `Sources/Sound.swift` | Sounds and speech lines |
| `Sources/Export.swift` | Sprite sheet and app icon renderer |

Render every sprite to a PNG with:

```bash
build/arm64/TinyTenants --sheet sprites.png
```

## Contributing

New species, poses, toys and translations are very welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Privacy

Tiny Tenants collects no data and makes no network connections. See [PRIVACY.md](PRIVACY.md).

## License

[MIT](LICENSE). Free forever.
