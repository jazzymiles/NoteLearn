import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var midiBridge: MidiBridgePlugin?
  private var audioChannel: FlutterMethodChannel?
  private let soundFontPlayer = SoundFontPlayer()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let messenger = engineBridge.applicationRegistrar.messenger()
    midiBridge = MidiBridgePlugin(messenger: messenger)
    registerAudioChannel(messenger: messenger)
  }

  private func registerAudioChannel(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "notelearn/audio/methods",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(
          FlutterError(
            code: "audio_unavailable",
            message: "The audio player is no longer available.",
            details: nil
          )
        )
        return
      }
      let arguments = call.arguments as? [String: Any] ?? [:]

      do {
        switch call.method {
        case "initialize":
          let asset = arguments["asset"] as? String ?? "assets/soundfonts/UprightPianoKW.sf2"
          let muted = arguments["muted"] as? Bool ?? false
          try self.soundFontPlayer.initialize(asset: asset, muted: muted)
          result(nil)
        case "setMuted":
          self.soundFontPlayer.setMuted(arguments["muted"] as? Bool ?? false)
          result(nil)
        case "noteOn":
          try self.soundFontPlayer.noteOn(
            note: arguments["note"] as? Int ?? 60,
            velocity: arguments["velocity"] as? Int ?? 100
          )
          result(nil)
        case "noteOff":
          self.soundFontPlayer.noteOff(note: arguments["note"] as? Int ?? 60)
          result(nil)
        case "allNotesOff":
          self.soundFontPlayer.allNotesOff()
          result(nil)
        case "metronomeClick":
          let accent = arguments["accent"] as? Bool ?? false
          try self.soundFontPlayer.playMetronomeClick(accent: accent)
          result(nil)
        case "startMetronome":
          let bpm = arguments["bpm"] as? Int ?? 80
          let beatsPerBar = arguments["beatsPerBar"] as? Int ?? 4
          try self.soundFontPlayer.startMetronomeLoop(bpm: bpm, beatsPerBar: beatsPerBar)
          result(nil)
        case "stopMetronome":
          self.soundFontPlayer.stopMetronomeLoop()
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      } catch {
        result(
          FlutterError(
            code: "soundfont_error",
            message: error.localizedDescription,
            details: nil
          )
        )
      }
    }
    audioChannel = channel
  }
}
