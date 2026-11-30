import AVFoundation
import AudioToolbox
import Flutter
import Foundation

final class SoundFontPlayer {
  private let engine = AVAudioEngine()
  private let sampler = AVAudioUnitSampler()
  private let clickPlayer = AVAudioPlayerNode()
  private let clickFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!
  private lazy var accentClickBuffer: AVAudioPCMBuffer = Self.makeClickBuffer(
    format: clickFormat,
    fundamentalHz: 1180,
    overtoneHz: 1770,
    decay: 150,
    amplitude: 0.52
  )
  private lazy var regularClickBuffer: AVAudioPCMBuffer = Self.makeClickBuffer(
    format: clickFormat,
    fundamentalHz: 840,
    overtoneHz: 1260,
    decay: 175,
    amplitude: 0.36
  )

  private var loadedAsset: String?
  private var loadedURL: URL?
  private var muted = false
  private var metronomeLoopParams: (bpm: Int, beatsPerBar: Int)?
  private var audioSessionConfigured = false
  private var needsGraphRebuild = false
  private var configObserver: NSObjectProtocol?
  private var interruptionObserver: NSObjectProtocol?

  init() {
    engine.attach(sampler)
    engine.attach(clickPlayer)
    engine.connect(sampler, to: engine.mainMixerNode, format: nil)
    engine.connect(clickPlayer, to: engine.mainMixerNode, format: clickFormat)
    engine.prepare()

    configObserver = NotificationCenter.default.addObserver(
      forName: .AVAudioEngineConfigurationChange,
      object: engine,
      queue: .main
    ) { [weak self] _ in
      self?.needsGraphRebuild = true
    }

    interruptionObserver = NotificationCenter.default.addObserver(
      forName: AVAudioSession.interruptionNotification,
      object: AVAudioSession.sharedInstance(),
      queue: .main
    ) { [weak self] notification in
      guard
        let self,
        let info = notification.userInfo,
        let rawType = info[AVAudioSessionInterruptionTypeKey] as? UInt,
        let type = AVAudioSession.InterruptionType(rawValue: rawType)
      else { return }
      if type == .began {
        self.audioSessionConfigured = false
      } else if type == .ended {
        self.audioSessionConfigured = false
        self.needsGraphRebuild = true
        if let params = self.metronomeLoopParams {
          try? self.startMetronomeLoop(bpm: params.bpm, beatsPerBar: params.beatsPerBar)
        }
      }
    }
  }

  deinit {
    if let configObserver {
      NotificationCenter.default.removeObserver(configObserver)
    }
    if let interruptionObserver {
      NotificationCenter.default.removeObserver(interruptionObserver)
    }
  }

  func initialize(asset: String, muted: Bool) throws {
    self.muted = muted
    configureAudioSessionIfNeeded()
    sampler.volume = muted ? 0 : 1

    if loadedAsset != asset {
      let url = try resolveSoundFontURL(for: asset)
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
    configureAudioSessionIfNeeded()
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

  func playMetronomeClick(accent: Bool) throws {
    configureAudioSessionIfNeeded()
    try ensureEngineRunning()
    let buffer = accent ? accentClickBuffer : regularClickBuffer
    clickPlayer.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
    if !clickPlayer.isPlaying {
      clickPlayer.play()
    }
  }

  func startMetronomeLoop(bpm: Int, beatsPerBar: Int) throws {
    let clampedBpm = max(40, min(208, bpm))
    let normalizedBeats = [0, 2, 3, 4].contains(beatsPerBar) ? beatsPerBar : 4
    metronomeLoopParams = (bpm: clampedBpm, beatsPerBar: normalizedBeats)
    configureAudioSessionIfNeeded()
    try ensureEngineRunning()
    let loopBuffer = makeBarLoopBuffer(bpm: clampedBpm, beatsPerBar: normalizedBeats)
    clickPlayer.stop()
    clickPlayer.scheduleBuffer(
      loopBuffer,
      at: nil,
      options: [.loops, .interrupts],
      completionHandler: nil
    )
    clickPlayer.play()
  }

  func stopMetronomeLoop() {
    metronomeLoopParams = nil
    if clickPlayer.isPlaying {
      clickPlayer.stop()
    }
  }

  private func makeBarLoopBuffer(bpm: Int, beatsPerBar: Int) -> AVAudioPCMBuffer {
    let beats = beatsPerBar > 0 ? beatsPerBar : 1
    let framesPerBeat = max(1, Int((clickFormat.sampleRate * 60.0 / Double(bpm)).rounded()))
    let totalFrames = AVAudioFrameCount(framesPerBeat * beats)
    let barBuffer = AVAudioPCMBuffer(pcmFormat: clickFormat, frameCapacity: totalFrames)!
    barBuffer.frameLength = totalFrames

    guard let dstChannels = barBuffer.floatChannelData else { return barBuffer }
    let channelCount = Int(clickFormat.channelCount)
    for ch in 0 ..< channelCount {
      dstChannels[ch].initialize(repeating: 0, count: Int(totalFrames))
    }

    for beat in 0 ..< beats {
      let source = (beatsPerBar > 0 && beat == 0) ? accentClickBuffer : regularClickBuffer
      guard let srcChannels = source.floatChannelData else { continue }
      let startFrame = beat * framesPerBeat
      let copyCount = min(Int(source.frameLength), framesPerBeat)
      for ch in 0 ..< channelCount {
        dstChannels[ch].advanced(by: startFrame).update(from: srcChannels[ch], count: copyCount)
      }
    }
    return barBuffer
  }

  private func configureAudioSessionIfNeeded() {
    guard !audioSessionConfigured else { return }
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
      try session.setActive(true)
      audioSessionConfigured = true
    } catch {
      NSLog("NoteLearn iOS audio session setup failed: \(error)")
    }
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
      engine.disconnectNodeOutput(clickPlayer)
      engine.connect(sampler, to: engine.mainMixerNode, format: nil)
      engine.connect(clickPlayer, to: engine.mainMixerNode, format: clickFormat)
      if let url = loadedURL {
        try loadInstrument(at: url)
      }
      sampler.volume = muted ? 0 : 1
      engine.prepare()
      needsGraphRebuild = false
      if !engine.isRunning {
        try engine.start()
      }
      if let params = metronomeLoopParams {
        let loopBuffer = makeBarLoopBuffer(bpm: params.bpm, beatsPerBar: params.beatsPerBar)
        clickPlayer.stop()
        clickPlayer.scheduleBuffer(
          loopBuffer,
          at: nil,
          options: [.loops, .interrupts],
          completionHandler: nil
        )
        clickPlayer.play()
      }
      return
    }
    if !engine.isRunning {
      try engine.start()
    }
  }

  private static func makeClickBuffer(
    format: AVAudioFormat,
    fundamentalHz: Double,
    overtoneHz: Double,
    decay: Double,
    amplitude: Float
  ) -> AVAudioPCMBuffer {
    let sampleRate = format.sampleRate
    let frameCount = AVAudioFrameCount(sampleRate * 0.036)
    let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
    buffer.frameLength = frameCount
    let attackFrames = max(1.0, sampleRate * 0.0018)
    guard let channelData = buffer.floatChannelData else { return buffer }

    for frame in 0 ..< Int(frameCount) {
      let t = Double(frame) / sampleRate
      let attack = min(1.0, Double(frame) / attackFrames)
      let envelope = attack * exp(-t * decay)
      let body = sin(2.0 * .pi * fundamentalHz * t)
      let overtone = 0.42 * sin(2.0 * .pi * overtoneHz * t)
      let transient = 0.25 * sin(2.0 * .pi * (fundamentalHz * 2.9) * t) * exp(-t * 420)
      let sample = Float((body + overtone + transient) * envelope) * amplitude
      for channel in 0 ..< Int(format.channelCount) {
        channelData[channel][frame] = sample
      }
    }
    return buffer
  }
}

func resolveSoundFontURL(for asset: String, bundle: Bundle = .main) throws -> URL {
  let assetKey = FlutterDartProject.lookupKey(forAsset: asset)
  if let path = bundle.path(forResource: assetKey, ofType: nil) {
    return URL(fileURLWithPath: path)
  }

  let bundleURL = bundle.bundleURL
  let candidates: [URL] = [
    bundleURL.appendingPathComponent(assetKey),
    bundleURL.appendingPathComponent("flutter_assets").appendingPathComponent(asset),
    bundleURL.appendingPathComponent("Frameworks/App.framework").appendingPathComponent(assetKey),
    bundleURL
      .appendingPathComponent("Frameworks/App.framework/flutter_assets")
      .appendingPathComponent(asset),
  ]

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
