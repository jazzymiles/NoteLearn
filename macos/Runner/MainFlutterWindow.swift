import Cocoa
import CoreMIDI
import FlutterMacOS
import AVFoundation
import AudioToolbox

class MainFlutterWindow: NSWindow {
  private var midiBridge: MidiBridgePlugin?
  private var appChannel: FlutterMethodChannel?
  private var audioChannel: FlutterMethodChannel?
  private let soundFontPlayer = SoundFontPlayer()

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController
    self.titleVisibility = .hidden
    self.titlebarAppearsTransparent = true
    self.styleMask.insert(.fullSizeContentView)
    self.minSize = NSSize(width: 1050, height: 680)
    self.setContentSize(NSSize(width: 1360, height: 820))
    self.center()

    RegisterGeneratedPlugins(registry: flutterViewController)
    let messenger = flutterViewController.engine.binaryMessenger
    appChannel = FlutterMethodChannel(name: "notelearn/app/methods", binaryMessenger: messenger)
    midiBridge = MidiBridgePlugin(messenger: messenger)
    registerAudioChannel(messenger: messenger)

    super.awakeFromNib()
  }

  func openPreferences() {
    makeKeyAndOrderFront(nil)
    appChannel?.invokeMethod("openSettings", arguments: nil)
  }

  private func registerAudioChannel(messenger: FlutterBinaryMessenger) {
    audioChannel = FlutterMethodChannel(
      name: "notelearn/audio/methods",
      binaryMessenger: messenger
    )
    audioChannel?.setMethodCallHandler { [weak self] call, result in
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
          NSLog("NoteLearn audio: soundfont initialized (muted: \(muted))")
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
  }
}

private final class SoundFontPlayer {
  private let engine = AVAudioEngine()
  private let sampler = AVAudioUnitSampler()
  private var loadedAsset: String?
  private var loadedURL: URL?
  private var muted = false
  private var needsGraphRebuild = false
  private var configObserver: NSObjectProtocol?

  init() {
    engine.attach(sampler)
    engine.connect(sampler, to: engine.mainMixerNode, format: nil)
    engine.prepare()
    configObserver = NotificationCenter.default.addObserver(
      forName: .AVAudioEngineConfigurationChange,
      object: engine,
      queue: .main
    ) { [weak self] _ in
      self?.needsGraphRebuild = true
    }
  }

  deinit {
    if let configObserver {
      NotificationCenter.default.removeObserver(configObserver)
    }
  }

  func initialize(asset: String, muted: Bool) throws {
    self.muted = muted
    sampler.volume = muted ? 0 : 1

    if loadedAsset != asset {
      let url = try soundFontURL(for: asset)
      try loadInstrument(at: url)
      loadedAsset = asset
      loadedURL = url
    }

    try ensureEngineRunning()
  }

  func setMuted(_ muted: Bool) {
    self.muted = muted
    sampler.volume = muted ? 0 : 1
    if muted {
      allNotesOff()
    }
  }

  func noteOn(note: Int, velocity: Int) throws {
    guard !muted, loadedAsset != nil else { return }
    try ensureEngineRunning()
    sampler.startNote(
      UInt8(clamping: note),
      withVelocity: UInt8(clamping: velocity),
      onChannel: 0
    )
  }

  func noteOff(note: Int) {
    sampler.stopNote(UInt8(clamping: note), onChannel: 0)
  }

  func allNotesOff() {
    sampler.sendController(123, withValue: 0, onChannel: 0)
  }

  private func loadInstrument(at url: URL) throws {
    try sampler.loadSoundBankInstrument(
      at: url,
      program: 0,
      bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
      bankLSB: UInt8(kAUSampler_DefaultBankLSB)
    )
  }

  private func ensureEngineRunning() throws {
    if needsGraphRebuild {
      engine.stop()
      engine.disconnectNodeOutput(sampler)
      engine.connect(sampler, to: engine.mainMixerNode, format: nil)
      if let url = loadedURL {
        try loadInstrument(at: url)
      }
      sampler.volume = muted ? 0 : 1
      engine.prepare()
      needsGraphRebuild = false
    }
    if !engine.isRunning {
      try engine.start()
    }
  }

  private func soundFontURL(for asset: String) throws -> URL {
    try resolveSoundFontURL(for: asset)
  }
}

func resolveSoundFontURL(for asset: String, bundleURL: URL = Bundle.main.bundleURL) throws -> URL {
  let assetKey = FlutterDartProject.lookupKey(forAsset: asset)
  let resourceRoots = [
    bundleURL.appendingPathComponent("Contents/Resources"),
    bundleURL.appendingPathComponent("Contents/Frameworks/App.framework/Resources"),
    bundleURL.appendingPathComponent("Contents/Frameworks/App.framework/Versions/A/Resources"),
  ]
  let assetKeys = [assetKey, asset]
  var candidates: [URL] = []

  for root in resourceRoots {
    for key in assetKeys {
      candidates.append(root.appendingPathComponent(key))
      candidates.append(
        root.appendingPathComponent("flutter_assets").appendingPathComponent(key)
      )
    }
  }

  if let url = candidates.first(where: { FileManager.default.fileExists(atPath: $0.path) }) {
    return url
  }

  throw NSError(
    domain: "NoteLearnSoundFont",
    code: 1,
    userInfo: [
      NSLocalizedDescriptionKey:
        "SoundFont asset was not found: \(asset). Resolved key: \(assetKey)"
    ]
  )
}

private final class MidiBridgePlugin: NSObject, FlutterStreamHandler {
  private let methodChannel: FlutterMethodChannel
  private let eventChannel: FlutterEventChannel

  private var eventSink: FlutterEventSink?
  private var midiClient = MIDIClientRef()
  private var inputPort = MIDIPortRef()
  private var selectedSource = MIDIEndpointRef()
  private var selectedSourceId: MIDIUniqueID?
  private var selectedSourceName: String?
  private var nextConnectionToken: UInt = 0
  private var selectedConnectionToken: UInt?
  private var decoder = MidiByteStreamDecoder()

  init(messenger: FlutterBinaryMessenger) {
    methodChannel = FlutterMethodChannel(
      name: "notelearn/midi/methods",
      binaryMessenger: messenger
    )
    eventChannel = FlutterEventChannel(
      name: "notelearn/midi/events",
      binaryMessenger: messenger
    )

    super.init()

    eventChannel.setStreamHandler(self)
    methodChannel.setMethodCallHandler(handleMethodCall)
    setupMidiClient()
  }

  deinit {
    disconnectSelectedSource()

    if inputPort != 0 {
      MIDIPortDispose(inputPort)
    }

    if midiClient != 0 {
      MIDIClientDispose(midiClient)
    }
  }

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    eventSink = events
    emitSourcesChanged()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  private func setupMidiClient() {
    let clientStatus = MIDIClientCreateWithBlock(
      "NoteLearn MIDI Client" as CFString,
      &midiClient
    ) { [weak self] _ in
      self?.emitSourcesChanged()
    }

    guard clientStatus == noErr else {
      NSLog("NoteLearn: MIDIClientCreateWithBlock failed with status \(clientStatus)")
      return
    }

    let portStatus = MIDIInputPortCreateWithBlock(
      midiClient,
      "NoteLearn MIDI Input" as CFString,
      &inputPort
    ) { [weak self] packetList, sourceConnectionRefCon in
      self?.handlePacketList(packetList, sourceConnectionRefCon: sourceConnectionRefCon)
    }

    guard portStatus == noErr else {
      NSLog("NoteLearn: MIDIInputPortCreateWithBlock failed with status \(portStatus)")
      return
    }
  }

  private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getSources":
      result(fetchSources())
    case "selectSource":
      guard
        let arguments = call.arguments as? [String: Any],
        let rawId = arguments["id"] as? Int,
        let uniqueId = MIDIUniqueID(exactly: rawId)
      else {
        result(
          FlutterError(
            code: "bad_args",
            message: "Source id is missing or outside the MIDI identifier range.",
            details: nil
          )
        )
        return
      }

      selectSource(uniqueId: uniqueId, result: result)
    case "disconnect":
      disconnectSelectedSource()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func fetchSources() -> [[String: Any]] {
    var sources: [[String: Any]] = []

    for index in 0 ..< MIDIGetNumberOfSources() {
      let source = MIDIGetSource(index)
      guard source != 0 else {
        continue
      }

      let uniqueId = uniqueIdForSource(source)
      let name = nameForSource(source)

      sources.append([
        "id": Int(uniqueId),
        "name": name,
      ])
    }

    return sources.sorted {
      ($0["name"] as? String ?? "") < ($1["name"] as? String ?? "")
    }
  }

  private func selectSource(uniqueId: MIDIUniqueID, result: @escaping FlutterResult) {
    guard inputPort != 0 else {
      result(
        FlutterError(
          code: "midi_unavailable",
          message: "MIDI input port is not available.",
          details: nil
        )
      )
      return
    }

    disconnectSelectedSource()

    guard let source = sourceForUniqueId(uniqueId) else {
      result(
        FlutterError(
          code: "source_missing",
          message: "Requested MIDI source is not available.",
          details: nil
        )
      )
      return
    }

    nextConnectionToken &+= 1
    if nextConnectionToken == 0 { nextConnectionToken = 1 }
    let token = nextConnectionToken
    let status = MIDIPortConnectSource(
      inputPort, source, UnsafeMutableRawPointer(bitPattern: token)
    )

    guard status == noErr else {
      result(
        FlutterError(
          code: "connect_failed",
          message: "Unable to connect to MIDI source.",
          details: Int(status)
        )
      )
      return
    }

    selectedSource = source
    selectedSourceId = uniqueId
    selectedSourceName = nameForSource(source)
    selectedConnectionToken = token
    result(nil)
  }

  private func disconnectSelectedSource() {
    selectedConnectionToken = nil
    decoder = MidiByteStreamDecoder()
    guard selectedSource != 0 else {
      return
    }

    MIDIPortDisconnectSource(inputPort, selectedSource)
    selectedSource = MIDIEndpointRef()
    selectedSourceId = nil
    selectedSourceName = nil
  }

  private func handlePacketList(
    _ packetList: UnsafePointer<MIDIPacketList>,
    sourceConnectionRefCon: UnsafeMutableRawPointer?
  ) {
    // CoreMIDI owns this buffer and calls us from its input thread. Copy before
    // returning, then access connection/decoder/UI state only on the main queue.
    let packets = midiPacketBytes(packetList)
    let token = UInt(bitPattern: sourceConnectionRefCon)
    DispatchQueue.main.async { [weak self] in
      guard let self, self.selectedConnectionToken == token else { return }
      for bytes in packets {
        for note in self.decoder.consume(bytes) {
          self.emitNoteOn(
            note: note.note,
            velocity: note.velocity,
            channel: note.channel,
            sourceId: self.selectedSourceId,
            sourceName: self.selectedSourceName
          )
        }
      }
    }
  }

  private func emitNoteOn(
    note: Int,
    velocity: Int,
    channel: Int,
    sourceId: MIDIUniqueID?,
    sourceName: String?
  ) {
    guard let sink = eventSink else { return }

    var payload: [String: Any] = [
      "type": "noteOn",
      "note": note,
      "velocity": velocity,
      "channel": channel,
    ]

    if let sourceId {
      payload["sourceId"] = Int(sourceId)
    }

    if let sourceName {
      payload["sourceName"] = sourceName
    }

    sink(payload)
  }

  private func emitSourcesChanged() {
    DispatchQueue.main.async { [weak self] in
      guard let sink = self?.eventSink else {
        return
      }

      sink([
        "type": "sourcesChanged",
      ])
    }
  }

  private func sourceForUniqueId(_ uniqueId: MIDIUniqueID) -> MIDIEndpointRef? {
    for index in 0 ..< MIDIGetNumberOfSources() {
      let source = MIDIGetSource(index)
      guard source != 0 else {
        continue
      }

      if uniqueIdForSource(source) == uniqueId {
        return source
      }
    }

    return nil
  }

  private func sourceNameForUniqueId(_ uniqueId: MIDIUniqueID) -> String? {
    guard let source = sourceForUniqueId(uniqueId) else {
      return nil
    }

    return nameForSource(source)
  }

  private func uniqueIdForSource(_ source: MIDIEndpointRef) -> MIDIUniqueID {
    var uniqueId: MIDIUniqueID = 0
    MIDIObjectGetIntegerProperty(source, kMIDIPropertyUniqueID, &uniqueId)
    return uniqueId
  }

  private func nameForSource(_ source: MIDIEndpointRef) -> String {
    var displayName: Unmanaged<CFString>?
    let displayStatus = MIDIObjectGetStringProperty(
      source,
      kMIDIPropertyDisplayName,
      &displayName
    )

    if displayStatus == noErr, let displayName {
      return displayName.takeRetainedValue() as String
    }

    var name: Unmanaged<CFString>?
    let nameStatus = MIDIObjectGetStringProperty(source, kMIDIPropertyName, &name)
    if nameStatus == noErr, let name {
      return name.takeRetainedValue() as String
    }

    return "MIDI Source"
  }
}

struct MidiNoteOn: Equatable {
  let note: Int
  let velocity: Int
  let channel: Int
}

// MIDI is a byte stream: real-time bytes can occur inside any message, and a
// channel status remains active for subsequent data pairs (running status).
struct MidiByteStreamDecoder {
  private var status: UInt8?
  private var data: [UInt8] = []

  mutating func consume(_ bytes: [UInt8]) -> [MidiNoteOn] {
    var notes: [MidiNoteOn] = []
    for byte in bytes {
      // Clock, active sensing and the other real-time messages never interrupt
      // a partially received message or change its running status.
      if byte >= 0xF8 { continue }
      if byte >= 0x80 {
        data.removeAll(keepingCapacity: true)
        // System-common and SysEx messages cancel channel running status.
        // Ignore their data until a new channel status arrives.
        status = byte < 0xF0 ? byte : nil
        continue
      }
      guard let status else { continue }
      data.append(byte)
      let type = status & 0xF0
      let expectedCount = type == 0xC0 || type == 0xD0 ? 1 : 2
      if data.count == expectedCount {
        if type == 0x90, data[1] > 0 {
          notes.append(MidiNoteOn(
            note: Int(data[0]), velocity: Int(data[1]), channel: Int(status & 0x0F)
          ))
        }
        data.removeAll(keepingCapacity: true)
      }
    }
    return notes
  }
}

// MIDIPacket has 8-byte Swift alignment (MIDITimeStamp = UInt64), whereas CoreMIDI
// aligns packets to 4 bytes on ARM and 1 byte on x86_64. Avoid binding MIDIPacket
// or dereferencing .pointee; use unaligned scalar loads and byte-offset stepping.
func midiPacketBytes(_ packetList: UnsafePointer<MIDIPacketList>) -> [[UInt8]] {
  let rawList = UnsafeRawPointer(packetList)
  let numPackets = rawList.loadUnaligned(as: UInt32.self)
  let packetOffset = MemoryLayout<MIDIPacketList>.offset(of: \.packet)!
  let lengthOffset = MemoryLayout<MIDIPacket>.offset(of: \.length)!
  let dataOffset = MemoryLayout<MIDIPacket>.offset(of: \.data)!
  var packet = rawList.advanced(by: packetOffset)
  var result: [[UInt8]] = []
  result.reserveCapacity(Int(numPackets))
  for _ in 0 ..< numPackets {
    let length = Int(packet.loadUnaligned(fromByteOffset: lengthOffset, as: UInt16.self))
    let data = packet.advanced(by: dataOffset).assumingMemoryBound(to: UInt8.self)
    result.append(Array(UnsafeBufferPointer(start: data, count: length)))
    #if arch(arm) || arch(arm64)
      let rawNext = Int(bitPattern: packet) + dataOffset + length
      packet = UnsafeRawPointer(bitPattern: (rawNext + 3) & ~3)!
    #else
      packet = packet.advanced(by: dataOffset + length)
    #endif
  }
  return result
}
