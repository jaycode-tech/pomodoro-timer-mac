import Foundation
import AVFoundation

/// Manages soothing audio alerts when the Pomodoro timer completes.
final class SoundManager: NSObject {
    static let shared = SoundManager()
    
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var soundTimer: Timer?
    private var isPlaying = false
    
    override private init() {
        super.init()
    }
    
    /// Starts playing a peaceful, ambient chime chord repeatedly.
    func startSoothingTone() {
        stopTone()
        
        isPlaying = true
        let engine = AVAudioEngine()
        let player = AVAudioPlayerNode()
        
        engine.attach(player)
        let mainMixer = engine.mainMixerNode
        
        // Audio format: 44.1kHz stereo
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44100.0, channels: 2) else { return }
        engine.connect(player, to: mainMixer, format: format)
        
        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
            return
        }
        
        self.audioEngine = engine
        self.playerNode = player
        
        // Play peaceful chime loop every 3.5 seconds
        playChime(player: player, format: format)
        
        soundTimer = Timer.scheduledTimer(withTimeInterval: 3.5, repeats: true) { [weak self] _ in
            guard let self = self, self.isPlaying, let p = self.playerNode else { return }
            self.playChime(player: p, format: format)
        }
    }
    
    /// Stops any playing audio immediately.
    func stopTone() {
        isPlaying = false
        soundTimer?.invalidate()
        soundTimer = nil
        
        playerNode?.stop()
        audioEngine?.stop()
        
        playerNode = nil
        audioEngine = nil
    }
    
    /// Synthesizes a soothing bell/chime chord in memory (E4, G#4, B4, E5 - E major 7th gentle aura).
    private func playChime(player: AVAudioPlayerNode, format: AVAudioFormat) {
        let sampleRate = Float(format.sampleRate)
        let duration: Float = 2.8 // seconds sound duration per chime
        let frameCount = UInt32(sampleRate * duration)
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount
        
        guard let leftChannel = buffer.floatChannelData?[0],
              let rightChannel = buffer.floatChannelData?[1] else { return }
        
        // Soothing Frequencies (E4, G#4, B4, D#5 - E Maj7 chord)
        let frequencies: [Float] = [329.63, 415.30, 493.88, 622.25]
        
        for frame in 0..<Int(frameCount) {
            let time = Float(frame) / sampleRate
            
            // Soft bell envelope with exponential decay
            let attack: Float = 0.05
            let envelope: Float
            if time < attack {
                envelope = time / attack
            } else {
                envelope = exp(-1.8 * (time - attack))
            }
            
            var sample: Float = 0.0
            for freq in frequencies {
                sample += sin(2.0 * .pi * freq * time) * 0.25
            }
            
            let finalValue = sample * envelope * 0.35 // Comfortable volume
            leftChannel[frame] = finalValue
            rightChannel[frame] = finalValue
        }
        
        player.play()
        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
    }
}
