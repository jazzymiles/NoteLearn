# NoteLearn

NoteLearn is a music sight-reading, chord, and ear-training app for macOS and iOS. Practice reading single notes and chords on the staff, playing from chord symbols, identifying chords, and recognizing pitches by ear using the on-screen piano or a USB/Bluetooth MIDI keyboard.

![Single-note practice in D major with F-sharp above a zoomed on-screen piano and octave bar](docs/screenshots/practice.png)

<p>
  <img src="docs/screenshots/chords.png" width="49%" alt="Seventh chord on the staff in the Night theme with held piano keys highlighted" />
  <img src="docs/screenshots/chord-quiz-metronome.png" width="49%" alt="Chord quiz in the Dark Rose theme with the 108 BPM metronome popover open" />
</p>

<p>
  <img src="docs/screenshots/practice-dark.png" width="49%" alt="Key-signature feedback in the Night theme with all 88 piano keys visible" />
  <img src="docs/screenshots/exercise.png" width="49%" alt="Exercise configuration showing six formats, four clefs, 15 key signatures, and a live preview" />
</p>

![iOS screens showing single notes, slash-chord symbols, and the mobile chord quiz deck](docs/screenshots/mobile.png)

## Install on Mac

Runs on Apple Silicon Macs with macOS 12 or later. Download the Developer ID signed and Apple-notarized macOS arm64 ZIP from the [latest release](https://github.com/jazzymiles/NoteLearn/releases/latest).

Unzip the archive in Finder, drag **NoteLearn.app** into **Applications**, and open it. Play directly on the on-screen piano, or connect a MIDI controller and select it in **Instrument**.

## Features

- **Six practice modes.** Switch between **Single notes**, **Chords · Staff**, **Chords · Symbols** (with slash-bass inversions), **Quiz** (4 chord choices), **Ear training: notes**, and **Ear training: chords** from **Exercise** or directly above the staff.
- **Clefs, key signatures, and octaves.** Combine treble, bass, alto, and tenor clefs across all 15 key signatures (`7♭`–`7♯`). Toggle active octaves (`A0–C7`) directly below the piano, or enable **Fit 88** to display the full 88-key range.
- **Chord library and voicings.** Practice 19 chord qualities—triads, sixths, sevenths, and ninths—in root position and inversions, with any-voicing, slash-bass, or exact staff-voicing validation. Hold chords simultaneously via MIDI or latch notes on the on-screen keyboard.
- **MIDI and audio.** CoreMIDI USB and Bluetooth MIDI input on macOS and iOS with live note/velocity monitoring. Built-in upright piano SoundFont playback with independent toggles for master sound, prompt playback, and answer playback.
- **Metronome.** Sample-accurate `40–208 BPM` metronome with tap tempo, visual beat pulse, and `Off`, `2/4`, `3/4`, or `4/4` downbeat accents.
- **Notation, themes, and languages.** Choose English (`C D E`), German (`C D E … H / B`), Solfège (`Do Re Mi`), Russian (`До Ре Ми`), or Numeric (`1–7`) note names; key labels (`All`, `C only`, `Off`); and four themes (**Paper**, **Night**, **Dark Rose**, **Graphite**). Localized in English, Russian, German, Spanish, French, and Italian.

## Run from Source

Install Flutter (Dart `^3.10.0`) and Xcode, then run:

```sh
flutter pub get
flutter run -d macos
```

Both macOS and iOS targets use CoreMIDI for MIDI input and `AVAudioEngine` (`AVAudioUnitSampler` + `AVAudioPlayerNode`) for SoundFont and metronome playback.

## Test & Build

```sh
flutter analyze
flutter test
flutter build macos --release
```

## Bundled Assets

- **Bravura** (`assets/fonts/Bravura.otf`) — [SIL Open Font License 1.1](assets/fonts/Bravura-LICENSE.txt)
- **Upright Piano KW** (`assets/soundfonts/UprightPianoKW.sf2`) — [CC0 1.0 Public Domain](assets/soundfonts/UprightPianoKW-LICENSE.txt)
