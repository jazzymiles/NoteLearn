import AVFoundation
import AudioToolbox
import CoreMIDI
import FlutterMacOS
import XCTest
@testable import NoteLearn

class RunnerTests: XCTestCase {
  func testDecodesRunningStatusAcrossPacketsAndCallbacks() {
    var decoder = MidiByteStreamDecoder()
    XCTAssertEqual(decoder.consume([0x92, 60]), [])
    XCTAssertEqual(decoder.consume([100, 64, 90, 67]), [
      MidiNoteOn(note: 60, velocity: 100, channel: 2),
      MidiNoteOn(note: 64, velocity: 90, channel: 2),
    ])
    XCTAssertEqual(decoder.consume([80]), [
      MidiNoteOn(note: 67, velocity: 80, channel: 2),
    ])
  }

  func testRealTimeMessagesDoNotDropOrCorruptNotes() {
    var decoder = MidiByteStreamDecoder()
    XCTAssertEqual(decoder.consume([0xF8, 0x90, 60, 0xFE, 100, 0xFA, 64, 0xFC, 90]), [
      MidiNoteOn(note: 60, velocity: 100, channel: 0),
      MidiNoteOn(note: 64, velocity: 90, channel: 0),
    ])
  }

  func testSystemMessagesCancelRunningStatusAndPermitFollowingNotes() {
    var decoder = MidiByteStreamDecoder()
    XCTAssertEqual(decoder.consume([
      0x90, 60, 100, 0xF1, 0x01, 64, 90,
      0xF0, 0x7D, 0x01, 0xF8, 0x02, 0xF7,
      0x93, 67, 110,
    ]), [
      MidiNoteOn(note: 60, velocity: 100, channel: 0),
      MidiNoteOn(note: 67, velocity: 110, channel: 3),
    ])
  }

  func testOtherChannelMessagesAndNoteOffDoNotBecomeAnswers() {
    var decoder = MidiByteStreamDecoder()
    XCTAssertEqual(decoder.consume([
      0x90, 60, 0, 0x80, 60, 100, 0xB0, 64, 127, 0xC0, 4, 5,
      0xD0, 50, 0xA0, 60, 60, 0xE0, 0, 64, 0x9F, 72, 127,
    ]), [MidiNoteOn(note: 72, velocity: 127, channel: 15)])
  }

  func testNewStatusRecoversFromAnIncompleteMessage() {
    var decoder = MidiByteStreamDecoder()
    XCTAssertEqual(decoder.consume([64, 100, 0x90, 60, 0x91, 65, 95]), [
      MidiNoteOn(note: 65, velocity: 95, channel: 1),
    ])
  }

  func testReadsEveryPacketIncludingPayloadLargerThanInlineTuple() {
    let capacity = 4096
    let storage = UnsafeMutableRawPointer.allocate(
      byteCount: capacity, alignment: MemoryLayout<MIDIPacketList>.alignment
    )
    defer { storage.deallocate() }
    let list = storage.bindMemory(to: MIDIPacketList.self, capacity: 1)
    var packet = MIDIPacketListInit(list)
    let expected: [[UInt8]] = [
      [0x90, 60, 100], [0x90, 64, 90], Array(repeating: 0xF8, count: 300)
    ]
    for (index, bytes) in expected.enumerated() {
      packet = bytes.withUnsafeBufferPointer { buffer in
        MIDIPacketListAdd(
          list, capacity, packet, MIDITimeStamp(index + 1), bytes.count, buffer.baseAddress!
        )
      }
    }
    XCTAssertEqual(list.pointee.numPackets, 3)
    XCTAssertEqual(midiPacketBytes(UnsafePointer(list)), expected)
  }

  func testReadsFourByteAlignedPacketListNotEightByteAligned() {
    let capacity = 2048
    let raw = UnsafeMutableRawPointer.allocate(byteCount: capacity + 16, alignment: 16)
    defer { raw.deallocate() }
    // Offset +4 is 4-byte aligned for CoreMIDI on ARM64, but not 8-byte aligned for UInt64.
    let shifted = raw.advanced(by: 4)
    let list = shifted.assumingMemoryBound(to: MIDIPacketList.self)
    var packet = MIDIPacketListInit(list)
    let expected: [[UInt8]] = [
      [0xF8], [0x90, 60, 100], [0xC0, 5], [0x90, 64, 95],
    ]
    for (index, bytes) in expected.enumerated() {
      packet = bytes.withUnsafeBufferPointer { buffer in
        MIDIPacketListAdd(
          list, capacity, packet, MIDITimeStamp(index + 1), bytes.count, buffer.baseAddress!
        )
      }
    }
    XCTAssertEqual(midiPacketBytes(UnsafePointer(list)), expected)
  }

  func testBundledPianoSoundFontLoadsAndRendersFull88KeyEndpoints() throws {
    let sf2URL = try resolveSoundFontURL(for: "assets/soundfonts/UprightPianoKW.sf2")

    let engine = AVAudioEngine()
    let sampler = AVAudioUnitSampler()
    engine.attach(sampler)
    let format = try XCTUnwrap(AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 2))
    engine.connect(sampler, to: engine.mainMixerNode, format: format)
    try engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 4096)
    try sampler.loadSoundBankInstrument(
      at: sf2URL,
      program: 0,
      bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
      bankLSB: UInt8(kAUSampler_DefaultBankLSB)
    )
    try engine.start()
    defer { engine.stop() }

    let buffer = try XCTUnwrap(AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: 4096))
    for note: UInt8 in [21, 60, 108] {
      sampler.startNote(note, withVelocity: 100, onChannel: 0)
      var peak: Float = 0
      for _ in 0..<6 {
        let status = try engine.renderOffline(4096, to: buffer)
        guard status == .success, let channel = buffer.floatChannelData?[0] else { break }
        for i in 0..<Int(buffer.frameLength) {
          peak = max(peak, abs(channel[i]))
        }
      }
      sampler.stopNote(note, onChannel: 0)
      XCTAssertGreaterThan(peak, 0.001, "Expected audible output for MIDI note \(note)")
    }
  }
}
