<img src="docs/icon.png" width="128" alt="Tiny Tenants icon">

# Tiny Tenants 🐾

Tiny pixel-art pets that move in to your Mac. They parachute onto your Dock, climb on top of
your windows, ride along when you drag a window, chase your cursor, play ball, nap, and chat in
little speech bubbles.

Free and open source.

![Sprites](docs/sprites.png)

## Download

- **GitHub:** grab the latest `TinyTenants-x.y.z.dmg` from [Releases](../../releases), open it and
  drag **Tiny Tenants** into **Applications**.
- **Mac App Store:** coming soon.

Requires macOS 14 Sonoma or later. Runs natively on Apple silicon and Intel.

## Features

- 70 species across Home, Farm, Forest, Wild and Exotic: cats, dogs, hamsters, cows, horses, llamas,
  wolves, bears, deer, moose, hedgehogs, lions, elephants, giraffes, zebras, koalas, capybaras,
  platypuses, pangolins, sloths and many more. Add as many as you like, name them, and switch each
  one on or off.
- Pets walk on the Dock and on top of your windows, and hop between them.
- Click, double-click, drag and fling, pet them by hovering, or hold ⌃ Control + ⌥ Option to
  call everyone to your cursor.
- Food rain, ball games, laser mode, party mode, snow and Santa hats.
- A retro, Y2K-style control panel:
  - **Pets:** search and browse by category, add, rename, turn on or off, remove.
  - **Motion:** activity level from sleepy to wild, effect amount, pet size from extra small to large.
  - **Speech:** turn talking on or off, chatter frequency, bubble size and duration, your own
    custom lines, and "say it now" for any pet.

Open the control panel from the paw icon in the menu bar, or by opening the app again.

## Build from source

You only need the Xcode command line tools.

```bash
./build.sh
open "build/Tiny Tenants.app"
```

To make a signed, notarized DMG:

```bash
SIGN_ID="Developer ID Application: Your Name (TEAMID)" NOTARY_PROFILE=your-profile ./make-dmg.sh
```

Everything is drawn in code: no image assets. The sprites are generated pixel by pixel in
`Sources/PetPainter.swift`.

| File | What it does |
| --- | --- |
| `Sources/App.swift` | App delegate, transparent overlay window, menus |
| `Sources/World.swift` | Physics, windows as platforms, items, particles |
| `Sources/Pet.swift` | Pet behavior and state machine |
| `Sources/PetPainter.swift` | Procedural pixel-art pets |
| `Sources/Species.swift` | Species traits and colors |
| `Sources/Panel.swift` | SwiftUI control panel |
| `Sources/Config.swift` | Settings, saved to UserDefaults |
| `Sources/Sound.swift` | Sounds and speech lines |

## Privacy

Tiny Tenants collects no data and makes no network connections. It reads only the positions of
on-screen windows so the pets can stand on them.

## License

MIT. See [LICENSE](LICENSE).
