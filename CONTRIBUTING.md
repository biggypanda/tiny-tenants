# Contributing to Tiny Tenants

Thanks for wanting to help! Bug reports, ideas and pull requests are all welcome.

## Getting started

1. Install the Xcode command line tools: `xcode-select --install`.
2. Clone the repo and run `./build.sh`.
3. Run `open "build/Tiny Tenants.app"`.

## Adding a species

1. Add a case to `enum Species` in `Sources/Species.swift`. Never rename existing cases: their raw values are saved in users' settings.
2. Add its `SpeciesInfo` (title, emoji, category, favorite food, voice, walk speed, lines).
3. Add its `Look` (colors, body and head size, ears, tail, muzzle, pattern, horns and so on).
4. Render the sprite sheet and check every pose:

   ```bash
   build/arm64/TinyTenants --sheet sprites.png
   ```

If a species needs a new trait (a new ear shape, pattern, tail), add it to the enums in `Species.swift` and draw it in `Sources/PetPainter.swift`.

## Pull requests

- Keep each pull request focused on one thing.
- Include a screenshot or sprite sheet crop for visual changes.
- Make sure `./build.sh` succeeds without warnings you introduced.

## Code of conduct

Be kind. This is a project about cute animals.
