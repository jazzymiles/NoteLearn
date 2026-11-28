# NoteLearn

Music sight-reading trainer for macOS built with Flutter, CoreMIDI, and `AVAudioUnitSampler`.

![Practice screen](docs/screenshots/practice.png)

<p>
  <img src="docs/screenshots/practice-dark.png" width="49%" alt="Practice in dark theme with 88-key view" />
  <img src="docs/screenshots/exercise.png" width="49%" alt="Exercise configuration" />
</p>

## Features

- **Clefs & Keys** — Treble, bass, alto, and tenor clefs; all 15 key signatures (`7♭` to `7♯`); simultaneous multi-clef and multi-key selection; independent ledger-line bounds (`-3…0` below, `0…+3` above); three built-in starter presets.
- **Notation Systems** — English (`C D E`), German (`C D E … H`), Solfège (`Do Re Mi`), Russian (`До Ре Ми`), and numeric degrees.
- **MIDI & Keyboard** — Native macOS CoreMIDI input (USB and Bluetooth), per-device validation modes (`Any octave`, `Exact`, and two-step `Calibrated range`), plus an 88-key (`A0–C8`) on-screen keyboard with 3-octave viewport and `Fit 88` full-range toggle.
- **Practice Flow** — Manual progression or configurable auto-advance (`0–2000 ms`), ghost-note rendering for incorrect input, and live MIDI monitor.
- **Audio & UI** — Bundled SoundFont piano playback via `AVAudioUnitSampler`, four color themes, and localization in English, Russian, Spanish, German, French, and Italian.

## Run

Requires Flutter (`Dart ^3.10.0`) and Xcode on macOS 12.0+.

```sh
flutter pub get
flutter run -d macos
```

> Native MIDI input and SoundFont audio channels are implemented for macOS.

## Test & Build

```sh
flutter analyze
flutter test
flutter build macos --release
```

## Bundled Assets

- **Bravura** (`assets/fonts/Bravura.otf`) — [SIL Open Font License 1.1](assets/fonts/Bravura-LICENSE.txt)
- **Upright Piano KW** (`assets/soundfonts/UprightPianoKW.sf2`) — [CC0 1.0 Public Domain](assets/soundfonts/UprightPianoKW-LICENSE.txt)
