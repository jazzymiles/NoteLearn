# NoteLearn

NoteLearn is a sight-reading trainer for Mac. Read a note on the staff, then play it on the on-screen piano or a MIDI keyboard. Start with five notes in treble clef, or mix clefs and key signatures for a harder exercise.

![Treble-clef D5 in G major above a zoomed-in on-screen piano](docs/screenshots/practice.png)

<p>
  <img src="docs/screenshots/practice-dark.png" width="49%" alt="Correct answer in the Night theme with all 88 piano keys visible" />
  <img src="docs/screenshots/exercise.png" width="49%" alt="Exercise settings with treble and bass clefs, two keys selected, and a bass staff preview" />
</p>

## Install on Mac

The downloadable app runs on Macs with Apple Silicon and macOS 12 or later. Download the macOS arm64 ZIP from the [latest release](https://github.com/jazzymiles/NoteLearn/releases/latest).

Double-click the ZIP in Finder, drag **NoteLearn.app** into **Applications**, and open it. In **Practice**, click the piano key that matches the note on the staff. To use a MIDI keyboard, select it in **Instrument**.

## Features

- **Exercise selection.** Choose one of three presets, or mix treble, bass, alto, and tenor clefs with any of the 15 key signatures from seven flats to seven sharps. Set up to three ledger lines independently above and below the staff.
- **Practice and feedback.** Reveal a note name when you need a hint. A missed note appears on the staff, with feedback about the octave or key signature when applicable. Advance manually or set a delay of up to two seconds after a correct answer.
- **On-screen piano.** Play across three octaves at a time or select **Fit 88** to see the full A0–C8 range. The bundled upright piano SoundFont supplies the sound.
- **MIDI input.** Select a USB or Bluetooth MIDI source and see incoming notes in the live monitor. Each device can accept any octave, require the written octave, or limit exercises to the range you set by playing its lowest and highest keys.
- **Note names and appearance.** Choose English (C D E), German (H for B natural), solfège (Do Re Mi), Russian (До Ре Ми), or numeric labels (1–7). Four color themes are available. The interface supports English, Russian, Spanish, German, French, and Italian.

## Run from source

Install Flutter (Dart `^3.10.0`) and Xcode. From the project directory, run the following commands.

```sh
flutter pub get
flutter run -d macos
```

The macOS build uses CoreMIDI for MIDI input and `AVAudioUnitSampler` for SoundFont playback.

## Test & Build

```sh
flutter analyze
flutter test
flutter build macos --release
```

## Bundled Assets

- **Bravura** (`assets/fonts/Bravura.otf`) — [SIL Open Font License 1.1](assets/fonts/Bravura-LICENSE.txt)
- **Upright Piano KW** (`assets/soundfonts/UprightPianoKW.sf2`) — [CC0 1.0 Public Domain](assets/soundfonts/UprightPianoKW-LICENSE.txt)
