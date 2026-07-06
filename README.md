# Tap Animals 🐶🐱🦁

A delightful toddler app — 20 full-screen animal cards that play sounds, bounce, and vibrate when tapped. Swipe to go to the next animal.

**No ads. No paywalls. Just animals.**

---

## Quick Start

### Prerequisites
- macOS 13+
- Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

### 1 — Generate the Xcode project

```bash
cd path/to/TapAnimals
xcodegen generate
open TapAnimals.xcodeproj
```

### 2 — Animal sounds

All 20 animal sounds are already bundled as `.wav` files inside `TapAnimals/Sounds/`. The app will play them out of the box — no extra downloads needed.

**Replacing or upgrading sounds**

If you want higher-quality or different sounds, drop a replacement file into `TapAnimals/Sounds/` using the same base name. The `SoundManager` probes extensions in this order: `.wav → .mp3 → .aiff → .caf`, so a `dog.mp3` will be found before `dog.wav` if both are present.

**Where to find free sounds (CC0 / royalty-free)**

| Site | Notes |
|------|-------|
| [freesound.org](https://freesound.org) | Search e.g. "dog bark", filter by CC0 |
| [soundsnap.com](https://www.soundsnap.com) | Free tier with credits |
| [mixkit.co](https://mixkit.co/free-sound-effects/animals/) | Free, no sign-up |

**Expected filenames** (without extension) in `TapAnimals/Sounds/`:

```
bear  bee  cat  chicken  cow  dog  duck  elephant
fish  frog  horse  lion  monkey  owl  penguin
pig  rabbit  sheep  snake  tiger
```

If no file is found for an animal, `SoundManager` automatically falls back to Text-to-Speech so the app still works during development.

### 3 — App Icon

Replace the placeholder in `TapAnimals/Assets.xcassets/AppIcon.appiconset/` with a 1024×1024 PNG. A simple colourful animal emoji on a pastel background works great.

---

## Project Structure

```
TapAnimals/
├── project.yml                 ← XcodeGen config
└── TapAnimals/
    ├── TapAnimalsApp.swift     ← @main entry point
    ├── ContentView.swift       ← horizontal paging TabView (20 cards)
    ├── AnimalCardView.swift    ← full-screen card: emoji + bounce + sound label
    ├── AnimalData.swift        ← Animal model + static array of 20 animals
    ├── SoundManager.swift      ← AVAudioPlayer + TTS fallback
    ├── HapticManager.swift     ← UIImpactFeedbackGenerator wrapper
    ├── Sounds/                 ← 20 bundled .wav files (replaceable)
    ├── Assets.xcassets/
    │   ├── AppIcon.appiconset/
    │   └── AccentColor.colorset/
    └── Info.plist
```

---

## Customising Animals

All animal data lives in `AnimalData.swift`. Each `Animal` has:

| Field | Type | Purpose |
|-------|------|---------|
| `name` | `String` | Display name, e.g. `"Dog"` |
| `emoji` | `String` | The big emoji on the card |
| `soundFile` | `String` | Filename without extension |
| `soundLabel` | `String` | Fun text shown on tap, e.g. `"Woof!"` |
| `topColor` / `bottomColor` | `Color` | Card gradient |

To add a new animal, append another `Animal(...)` entry to `Animal.all`.

---

## App Store Notes

- **Bundle ID:** `com.tapanimals.app` — change to your own in `project.yml`
- **Deployment target:** iOS 16 — covers ~99 % of active devices
- **Pricing suggestion:** one-time paid ($0.99 – $1.99), no IAP, no ads
- **Category:** Education → Kids
- **Age rating:** 4+ (no objectionable content)
- Set `DEVELOPMENT_TEAM` in `project.yml` before archiving
- Privacy manifest (`PrivacyInfo.xcprivacy`) is not required for iOS 16 if no required-reason APIs are used; add one if you integrate analytics

---

## Architecture

```
TapAnimalsApp
    └── ContentView (TabView .page)
            └── AnimalCardView ×20
                    ├── SoundManager.play()  →  AVAudioPlayer / AVSpeechSynthesizer
                    └── HapticManager.impact()  →  UIImpactFeedbackGenerator
```

State is kept local to each card (`@State`) so cards never interfere with each other.  
`@AppStorage("lastAnimalIndex")` in `ContentView` remembers the last-viewed card across launches.

---

## License

MIT — do whatever you like with the code.  
The bundled `.wav` sound files were sourced from royalty-free libraries; verify their individual licenses before commercial distribution.
