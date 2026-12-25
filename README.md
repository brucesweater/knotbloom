# Knotbloom · 结花

**[Get it free on the App Store](https://apps.apple.com/us/app/knotbloom/id6832156715)**

*Untangle the knot. Watch it bloom.* — 解开结，看它慢慢开花。

An offline, calm, easy-to-learn iOS puzzle game. Each level is a tangle of dots and threads.
Drag the dots until no threads cross; the moment the last tangle comes free, the dots glide
into place and the knot **blooms into a picture** — a koi, a fox, a paper lantern, a snowman —
which then lives on that world's map and in the gallery.

- **One rule:** drag the dots so no threads cross. No timer, no lives, no fail state.
- **8 worlds, 8 art styles, 64 hand-made pictures:** Dawn Meadow (watercolor), Lantern Town
  (paper-cut), Coral Deep (bioluminescence), Ink Mountains (ink wash), Starlight
  (constellations), Autumn Wood (stained glass), Neon Rain (neon), Snow Cabin (frost).
- **Daily Bloom:** one symmetrical flower-knot per day, the same for everyone; finished days
  fill a calendar with their flowers, and there is a streak.
- **Zen:** endless generated mosaics in four sizes (8–22 dots).
- **Feel:** threads twang like plucked strings when they come free, each freed crossing rings a
  note on the world's scale, soft haptics, generative music per world (music box, plucked
  strings, a lone flute over a drone, lo-fi electric piano with soft drums…).
- **Kind tools:** undo (the last 60 moves), start over, and a hint that makes one good move (it never adds
  a crossing; when no single move helps, it points at a tangled dot instead).
- **A 30-second beginner guide** on first launch: untangle one real five-dot knot, watch it bloom,
  meet Undo / Hint / Start over. Reopen it any time from Settings → How to Play.
- **English and 简体中文**, following the system language (or chosen in Settings).
- **Reduce Motion** (in Settings or the system setting) stills the backdrops, floating and breathing
  loops and particle bursts.
- Everything — pictures, backdrops, sounds and music — is generated on the device. No assets,
  no network, no ads, no tracking. iOS 17+, iPhone only for 1.0 (iPads run the iPhone version).

## Run it

Open `Knotbloom.xcodeproj` in Xcode 26 and run the **Knotbloom** scheme. Choose your own team under
*Signing & Capabilities* first.

From the terminal (always silent):

```bash
Tools/run.sh                      # build, install, launch on the iPhone 17 Pro Max simulator
Tools/run.sh -level koi           # jump straight into a picture
SIM=<udid> Tools/run.sh           # another simulator
```

### Debug launch arguments

All of these are compiled into Debug builds only (`#if DEBUG`); a Release / App Store build ignores
them. `Tools/run.sh` builds Debug, so they work there.

| Argument | Effect |
|---|---|
| `-sound NO` | Starts muted (wins over the saved setting). |
| `-level <id>` | Opens a picture's puzzle, e.g. `-level fox`. |
| `-world <0-7>` | Opens a world's map. |
| `-screen guide\|home\|gallery\|daily\|zen` | Opens a screen (skips the opening). |
| `-autosolve YES` | Solves the puzzle 1.4 s after it opens, to see the bloom. |
| `-unlockAll YES` | Every world and level open. |
| `-demoProgress YES` | A believable mid-game save for screenshots. |
| `-resetProgress YES` | Wipes the save on launch, so the full opening and the guide show again. |
| `-lang en\|zh` | Forces a language. |
| `-noOpening YES` | Skips the opening, landing where it would have handed off. |
| `-opening full\|short\|off` | Forces the first-launch film, the short fade, or none. |
| `-openingAt <seconds>` | Holds the opening at one moment, for screenshots. |

## Tools

```bash
Tools/validate.sh      # checks all 64 pictures are planar + solvable, renders Tools/out/sheet*.png
Tools/make-icon.sh     # regenerates the light / dark / tinted app icons from the tulip picture
Tools/check-audio.sh   # renders every world's music offline, prints peak/RMS/clipping, writes WAVs
```

Run `Tools/validate.sh` after touching any picture. It fails loudly on crossings, dots resting on
threads, self-intersecting faces or disconnected graphs, and it also exercises the Daily and Zen
generators.

## Adding or editing a picture

Pictures live in `Knotbloom/Data/Pictures<N><World>.swift` in a small line format
(see `PictureParser` in `Knotbloom/Model/Picture.swift`):

```
@ koi | Koi | 锦鲤 | swim | A flash of red beneath the lily pads — luck swims by. | 睡莲下一抹红——好运游过来了。
p h 94 50            // a dot, in a 0…100 box, y down
f E8573F h t1 b1     // a face: its sides become the threads
c 82 46 2 2B2B2B     // decor: dot (C = behind faces); also o ring, l line, q curve, g shape
```

The order of pictures in each world is the level order; keep node counts rising gently.
Animations: `still sway swim flap bob breathe pulse spin twinkle hop pendulum scuttle waddle`.

## How it's built

| Folder | What lives there |
|---|---|
| `Model/` | Platform-neutral core (also compiled by the tools): colours, geometry, the picture format and parser, planar face finding, the ring scrambler, Daily/Zen generators, worlds. |
| `Data/` | The 64 authored pictures. |
| `Game/PuzzleEngine.swift` | Dragging, crossing detection, plucked-string feedback, hint search, undo, the bloom reveal. |
| `Render/` | SwiftUI `Canvas` drawing: the eight animated backdrops, the per-style picture renderer, threads/nodes, particles. |
| `Audio/` | A real-time synth (FM bells, Karplus–Strong plucks, pads, lo-fi drums) with a generative sequencer per world, plus the game's sound and haptic cues. |
| `UI/` | Opening film, beginner guide, home carousel, world maps, play screen, gallery, Daily Bloom, Zen, settings. |
| `App/` | App entry, the save/progress/navigation model and bilingual text. |

Progress is a small JSON blob in `UserDefaults` (`kb.save.v1`). Every field of `SaveData` and
`Settings` decodes on its own with a default (`decodeIfPresent`), so a save from an older or newer
version always loads: add new fields with a default and they fill in. A save that cannot be read
at all is copied to `kb.save.v1.unreadable` before anything replaces it. `guideSeen` lives in the
save; older saves that already have progress count as having seen the guide, and Settings → Reset
progress keeps it. The opening's own first-launch flag is `kb.openingSeen`. Worlds open after 6 of the
previous world's 8 pictures bloom; inside a world the first unsolved knot and the one after it are always open, so
nobody gets stuck on one.

## Testing notes

- In the Simulator, automated taps sometimes register only when the next input arrives while
  animations are running (the input injector waits for the app to go idle). It doesn't affect
  real touches; when scripting, follow a tap with a harmless tap on empty space.
- Keep test runs silent: `Tools/run.sh` always passes `-sound NO`.

## App Store basics

- **Beginner guide:** `UI/GuideView.swift`. The knot is a real `PuzzleEngine` with a fixed start
  (`GuideKnot.start`: five dots, one pulled below the rest so two threads cross; it blooms into a tulip); it is drawn in the opening's
  ink, ivory and cinnabar rather than a world style. Finishing or skipping sets `guideSeen`.
  The first story level now shows a one-line reminder instead of the old tutorial card.
- **Links:** Settings → Help has How to Play, Support and Privacy Policy. The two URLs live in
  `AppLinks` (`UI/ModesViews.swift`).
- **Privacy manifest:** `Knotbloom/PrivacyInfo.xcprivacy` (no tracking, no collected data,
  `UserDefaults` with reason `CA92.1`, the only required-reason API the app uses).
- **iPhone only:** `TARGETED_DEVICE_FAMILY = 1` for 1.0. Adding iPad later is fine; removing it
  after shipping is not allowed.
- **Languages:** `CFBundleLocalizations` (en, zh-Hans) in `Knotbloom-Info.plist`, so the store
  lists both.
- Release build check:
  `xcodebuild -project Knotbloom.xcodeproj -scheme Knotbloom -configuration Release -destination generic/platform=iOS -derivedDataPath build/DeviceDD build | grep -E "error:|BUILD (SUCCEEDED|FAILED)"`

## Made with

Built with [Claude Code](https://claude.com/claude-code), an AI coding tool, from my ideas and direction.

## License

The code is under the [GNU GPL v3](LICENSE). The app's name and icon aren't part of that license, so please use your own if you publish a version.
