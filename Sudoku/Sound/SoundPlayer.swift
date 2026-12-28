import AVFAudio

/// Plays the short sounds that answer the player's taps.
///
/// The sounds are synthesized once at launch, so the app ships no audio files. They
/// mix with whatever else is playing and follow the device's silent setting. If audio
/// can't be set up, playing does nothing: the game never depends on sound.
@MainActor
final class SoundPlayer {
  /// What the player just did.
  enum Sound: CaseIterable {
    /// Focused another cell.
    case select
    /// Placed a digit.
    case place
    /// Added or removed a note.
    case note
    /// Cleared a cell.
    case erase
    /// Was shown a digit by the game.
    case reveal
    /// Watched the game fill one more cell of the solution.
    case fill

    /// The tone to synthesize for this sound.
    fileprivate var tone: Tone {
      switch self {
      case .select: Tone(from: 1400, to: 1400, duration: 0.035, gain: 0.15)
      case .place: Tone(from: 700, to: 500, duration: 0.09, gain: 0.35)
      case .note: Tone(from: 1050, to: 1050, duration: 0.05, gain: 0.2)
      case .erase: Tone(from: 400, to: 260, duration: 0.09, gain: 0.3)
      case .reveal: Tone(from: 620, to: 930, duration: 0.12, gain: 0.3)
      case .fill: Tone(from: 900, to: 900, duration: 0.04, gain: 0.15)
      }
    }
  }

  /// The player used by the whole app.
  static let shared = SoundPlayer()

  private let engine = AVAudioEngine()
  private let player = AVAudioPlayerNode()
  private var buffers: [Sound: AVAudioPCMBuffer] = [:]

  private init() {
    guard let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1) else {
      return
    }

    // Ambient: mixes with other audio and stays quiet when the device is silenced.
    try? AVAudioSession.sharedInstance().setCategory(.ambient)

    engine.attach(player)
    engine.connect(player, to: engine.mainMixerNode, format: format)

    for sound in Sound.allCases {
      buffers[sound] = sound.tone.buffer(format: format)
    }

    // Started now so the first sound isn't late.
    try? engine.start()
  }

  /// Plays `sound` now, cutting off one still playing.
  func play(_ sound: Sound) {
    guard let buffer = buffers[sound] else { return }

    // The system stops the engine on interruptions (a call, the app in the background).
    if engine.isRunning == false {
      try? engine.start()
    }

    guard engine.isRunning else { return }

    player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)

    if player.isPlaying == false {
      player.play()
    }
  }
}

/// A sine tone that glides from one pitch to another and fades out.
private struct Tone {
  /// The pitch at the start, in hertz.
  let from: Double
  /// The pitch at the end, in hertz.
  let to: Double
  /// The length, in seconds.
  let duration: Double
  /// The loudness at the peak, from 0 to 1.
  let gain: Double

  /// The tone as samples in `format`, or `nil` if the buffer can't be allocated.
  func buffer(format: AVAudioFormat) -> AVAudioPCMBuffer? {
    let sampleRate = format.sampleRate
    let frameCount = AVAudioFrameCount(duration * sampleRate)

    guard
      let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
      let samples = buffer.floatChannelData?[0]
    else { return nil }

    // A fast attack and a short release keep the ends from clicking; in between the
    // tone decays to about a thousandth of its peak.
    let attack = 0.002
    let release = 0.004
    let decay = 6.9 / duration
    var phase = 0.0

    for frame in 0..<Int(frameCount) {
      let time = Double(frame) / sampleRate
      let progress = time / duration

      let envelope =
        min(1, time / attack) * exp(-decay * time) * min(1, (duration - time) / release)
      samples[frame] = Float(sin(phase) * envelope * gain)

      let frequency = from + (to - from) * progress
      phase += 2 * .pi * frequency / sampleRate
    }

    buffer.frameLength = frameCount

    return buffer
  }
}
