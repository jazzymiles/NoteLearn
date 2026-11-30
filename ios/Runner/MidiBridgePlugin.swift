import CoreAudioKit
import CoreMIDI
import Flutter
import Foundation
import UIKit

final class MidiBridgePlugin: NSObject, FlutterStreamHandler {
  private struct ConnectedSource {
    let endpoint: MIDIEndpointRef
    let uniqueId: MIDIUniqueID
    let name: String
    var decoder = MidiByteStreamDecoder()
  }

  private let methodChannel: FlutterMethodChannel
  private let eventChannel: FlutterEventChannel

  private var eventSink: FlutterEventSink?
  private var midiClient = MIDIClientRef()
  private var inputPort = MIDIPortRef()
  private var nextConnectionToken: UInt = 0
  private var connectedSources: [UInt: ConnectedSource] = [:]
  private weak var presentedBluetoothNav: UINavigationController?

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
    disconnectAllSources()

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
    case "selectAllSources":
      selectAllSources(result: result)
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
      disconnectAllSources()
      result(nil)
    case "openBluetoothMidi":
      openBluetoothMidiPicker(result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func openBluetoothMidiPicker(result: @escaping FlutterResult) {
    #if targetEnvironment(simulator)
      result(false)
    #else
      DispatchQueue.main.async { [weak self] in
        guard let self, let presenter = self.topViewController() else {
          result(false)
          return
        }
        if self.presentedBluetoothNav != nil {
          result(true)
          return
        }
        let btController = CABTMIDICentralViewController()
        btController.navigationItem.rightBarButtonItem = UIBarButtonItem(
          barButtonSystemItem: .done,
          target: self,
          action: #selector(self.dismissBluetoothMidiPicker)
        )
        let navController = UINavigationController(rootViewController: btController)
        navController.modalPresentationStyle =
          UIDevice.current.userInterfaceIdiom == .pad ? .formSheet : .pageSheet
        self.presentedBluetoothNav = navController
        presenter.present(navController, animated: true) {
          result(true)
        }
      }
    #endif
  }

  @objc private func dismissBluetoothMidiPicker() {
    presentedBluetoothNav?.dismiss(animated: true) { [weak self] in
      self?.presentedBluetoothNav = nil
      self?.emitSourcesChanged()
    }
  }

  private func topViewController() -> UIViewController? {
    let activeScenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter {
        $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive
      }
    let window =
      activeScenes.flatMap(\.windows).first(where: \.isKeyWindow)
      ?? activeScenes.flatMap(\.windows).first
    var controller = window?.rootViewController
    while let presented = controller?.presentedViewController {
      controller = presented
    }
    return controller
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

  private func allocateConnectionToken() -> UInt {
    nextConnectionToken &+= 1
    if nextConnectionToken == 0 { nextConnectionToken = 1 }
    return nextConnectionToken
  }

  private func selectAllSources(result: @escaping FlutterResult) {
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

    disconnectAllSources()

    var availableCount = 0
    var lastError: OSStatus = noErr
    for index in 0 ..< MIDIGetNumberOfSources() {
      let source = MIDIGetSource(index)
      guard source != 0 else { continue }
      availableCount += 1
      let token = allocateConnectionToken()
      let status = MIDIPortConnectSource(
        inputPort, source, UnsafeMutableRawPointer(bitPattern: token)
      )
      if status == noErr {
        connectedSources[token] = ConnectedSource(
          endpoint: source,
          uniqueId: uniqueIdForSource(source),
          name: nameForSource(source)
        )
      } else {
        lastError = status
      }
    }

    if availableCount > 0 && connectedSources.isEmpty {
      result(
        FlutterError(
          code: "connect_failed",
          message: "Unable to connect to MIDI sources.",
          details: Int(lastError)
        )
      )
      return
    }

    result(nil)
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

    disconnectAllSources()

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

    let token = allocateConnectionToken()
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

    connectedSources[token] = ConnectedSource(
      endpoint: source,
      uniqueId: uniqueId,
      name: nameForSource(source)
    )
    result(nil)
  }

  private func disconnectAllSources() {
    for (_, connected) in connectedSources where connected.endpoint != 0 {
      MIDIPortDisconnectSource(inputPort, connected.endpoint)
    }
    connectedSources.removeAll()
  }

  private func handlePacketList(
    _ packetList: UnsafePointer<MIDIPacketList>,
    sourceConnectionRefCon: UnsafeMutableRawPointer?
  ) {
    let packets = midiPacketBytes(packetList)
    let token = UInt(bitPattern: sourceConnectionRefCon)
    DispatchQueue.main.async { [weak self] in
      guard let self, var connected = self.connectedSources[token] else { return }
      var decodedMessages: [MidiChannelMessage] = []
      for bytes in packets {
        decodedMessages.append(contentsOf: connected.decoder.consumeMessages(bytes))
      }
      self.connectedSources[token] = connected
      for message in decodedMessages {
        switch message {
        case .noteOn(let note):
          self.emitNoteOn(
            note: note.note,
            velocity: note.velocity,
            channel: note.channel,
            sourceId: connected.uniqueId,
            sourceName: connected.name
          )
        case .noteOff(let note):
          self.emitNoteOff(
            note: note.note,
            channel: note.channel,
            sourceId: connected.uniqueId,
            sourceName: connected.name
          )
        case .allNotesOff(let channel):
          self.emitAllNotesOff(
            channel: channel,
            sourceId: connected.uniqueId,
            sourceName: connected.name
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

  private func emitNoteOff(
    note: Int,
    channel: Int,
    sourceId: MIDIUniqueID?,
    sourceName: String?
  ) {
    guard let sink = eventSink else { return }

    var payload: [String: Any] = [
      "type": "noteOff",
      "note": note,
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

  private func emitAllNotesOff(
    channel: Int,
    sourceId: MIDIUniqueID?,
    sourceName: String?
  ) {
    guard let sink = eventSink else { return }

    var payload: [String: Any] = [
      "type": "allNotesOff",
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

struct MidiNoteOff: Equatable {
  let note: Int
  let channel: Int
}

enum MidiChannelMessage: Equatable {
  case noteOn(MidiNoteOn)
  case noteOff(MidiNoteOff)
  case allNotesOff(channel: Int)
}

struct MidiByteStreamDecoder {
  private var status: UInt8?
  private var data: [UInt8] = []

  mutating func consumeMessages(_ bytes: [UInt8]) -> [MidiChannelMessage] {
    var messages: [MidiChannelMessage] = []
    for byte in bytes {
      if byte >= 0xF8 { continue }
      if byte >= 0x80 {
        data.removeAll(keepingCapacity: true)
        status = byte < 0xF0 ? byte : nil
        continue
      }
      guard let status else { continue }
      data.append(byte)
      let type = status & 0xF0
      let expectedCount = type == 0xC0 || type == 0xD0 ? 1 : 2
      if data.count == expectedCount {
        let channel = Int(status & 0x0F)
        if type == 0x90 {
          if data[1] > 0 {
            messages.append(.noteOn(MidiNoteOn(
              note: Int(data[0]), velocity: Int(data[1]), channel: channel
            )))
          } else {
            messages.append(.noteOff(MidiNoteOff(note: Int(data[0]), channel: channel)))
          }
        } else if type == 0x80 {
          messages.append(.noteOff(MidiNoteOff(note: Int(data[0]), channel: channel)))
        } else if type == 0xB0, (data[0] == 120 || data[0] == 123) {
          messages.append(.allNotesOff(channel: channel))
        }
        data.removeAll(keepingCapacity: true)
      }
    }
    return messages
  }
}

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
