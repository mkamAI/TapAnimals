import AVFoundation

@MainActor
final class SoundManager {

    static let shared = SoundManager()
    private init() {
        configureAudioSession()
    }

    private var player: AVAudioPlayer?
    private let synthesiser = AVSpeechSynthesizer()

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(
                .playback, mode: .default, options: [.mixWithOthers]
            )
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("SoundManager: audio session setup failed — \(error)")
        }
    }

    private static let audioExtensions = ["wav", "mp3", "aiff", "caf"]

    func play(_ soundFile: String, animalName: String) {
        for ext in Self.audioExtensions {
            if let url = Bundle.main.url(forResource: soundFile,
                                         withExtension: ext,
                                         subdirectory: "Sounds") {
                playURL(url)
                return
            }
        }
        speakFallback(animalName)
    }

    private func playURL(_ url: URL) {
        do {
            player?.stop()
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            player?.play()
        } catch {
            print("SoundManager: failed to play \(url.lastPathComponent) — \(error)")
        }
    }

    private func speakFallback(_ text: String) {
        synthesiser.stopSpeaking(at: .immediate)
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85
        utterance.pitchMultiplier = 1.3
        utterance.volume = 1.0
        synthesiser.speak(utterance)
    }

    /// Stops any playing sound and cancels any pending TTS — call when navigating away from a card.
    func stopAll() {
        player?.stop()
        player = nil
        synthesiser.stopSpeaking(at: .immediate)
    }

    /// Speaks a word or phrase — used for educational name announcements.
    func speak(_ text: String) {
        synthesiser.stopSpeaking(at: .word)
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.78
        utterance.pitchMultiplier = 1.25
        utterance.volume = 1.0
        synthesiser.speak(utterance)
    }
}
