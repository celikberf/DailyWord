import AVFoundation

final class SoundPlayer {
    static let shared = SoundPlayer()
    private var winPlayer: AVAudioPlayer?

    private init() {
        // Sessiz modda diğer uygulamalarla karışmadan çalsın (istersen .playback yapabilirsin)
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])

        if let url = Bundle.main.url(forResource: "win", withExtension: "mp4") {
            winPlayer = try? AVAudioPlayer(contentsOf: url)
            winPlayer?.prepareToPlay()
        }
    }

    func playWin() {
        winPlayer?.currentTime = 0
        winPlayer?.play()
    }
}
