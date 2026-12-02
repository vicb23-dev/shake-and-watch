import Foundation
import AVFoundation
import AudioToolbox

final class AudioManager {
    static let shared = AudioManager()
    private var player: AVAudioPlayer?

    func playRouletteSound() {
        // Busca primero un archivo local llamado "claqueta.mp3" o "claqueta.wav"
        if let url = Bundle.main.url(forResource: "claqueta", withExtension: "mp3") ??
                     Bundle.main.url(forResource: "claqueta", withExtension: "wav") {
            do {
                try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
                try AVAudioSession.sharedInstance().setActive(true)
                player = try AVAudioPlayer(contentsOf: url)
                player?.play()
                return
            } catch {
                print("Error reproduciendo audio local: \(error.localizedDescription)")
            }
        }
        // Respaldo garantizado: sonido nativo de iOS si no se agregó archivo externo
        AudioServicesPlaySystemSound(1104)
    }
}
