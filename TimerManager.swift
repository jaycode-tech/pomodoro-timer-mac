import Foundation
import Combine

enum TimerState {
    case idle
    case running
    case paused
    case ringing
}

final class TimerManager: ObservableObject {
    static let shared = TimerManager()
    
    // MARK: - Published Properties
    @Published private(set) var state: TimerState = .idle
    @Published private(set) var remainingSeconds: Int = 25 * 60
    @Published private(set) var totalDurationSeconds: Int = 25 * 60
    
    /// Selected preset in minutes (5, 15, 25, 45, 55). Nil if custom slider selected.
    @Published var selectedPreset: Int? = 25 {
        didSet {
            if let preset = selectedPreset, isSettingPresetInternal == false {
                setDuration(minutes: preset)
            }
        }
    }
    
    /// Continuous slider value from 1 to 12 hours.
    @Published var sliderHours: Double = 1.0 {
        didSet {
            if isSettingSliderInternal == false {
                let totalMins = Int(round(sliderHours * 60.0))
                setDuration(minutes: totalMins, isPreset: false)
            }
        }
    }
    
    /// Menu bar button title display
    @Published private(set) var menuBarText: String = ""
    
    // MARK: - Private Properties
    private var timer: Timer?
    private var ringingAutoStopTimer: Timer?
    private var ringingElapsedSeconds: Int = 0
    
    private var isSettingPresetInternal = false
    private var isSettingSliderInternal = false
    
    /// Menu bar update closure callback
    var onStateOrTimeChange: (() -> Void)?
    
    /// Triggered when timer reaches 00:00 to pop open the menu bar indication
    var onTimerCompleted: (() -> Void)?
    
    private init() {
        updateMenuBarText()
    }
    
    // MARK: - Public Actions
    
    /// Toggles play/pause state.
    func togglePlayPause() {
        if state == .ringing {
            stopRinging()
            return
        }
        
        if state == .running {
            pause()
        } else {
            start()
        }
    }
    
    func start() {
        guard remainingSeconds > 0 else { return }
        
        if state == .ringing {
            stopRinging()
        }
        
        state = .running
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.tick()
        }
        updateMenuBarText()
    }
    
    func pause() {
        timer?.invalidate()
        timer = nil
        state = .paused
        updateMenuBarText()
    }
    
    func reset() {
        stopRinging()
        timer?.invalidate()
        timer = nil
        state = .idle
        remainingSeconds = totalDurationSeconds
        updateMenuBarText()
    }
    
    /// Interrupts any running timer and sets new duration in minutes.
    func setDuration(minutes: Int, isPreset: Bool = true) {
        let newDuration = max(1, minutes) * 60
        
        // Interrupt current timer state
        stopRinging()
        timer?.invalidate()
        timer = nil
        
        totalDurationSeconds = newDuration
        remainingSeconds = newDuration
        state = .idle
        
        if isPreset {
            isSettingPresetInternal = true
            selectedPreset = minutes
            isSettingPresetInternal = false
            
            // Sync slider if preset corresponds to hours range
            isSettingSliderInternal = true
            sliderHours = max(1.0, min(12.0, Double(minutes) / 60.0))
            isSettingSliderInternal = false
        } else {
            isSettingPresetInternal = true
            // Clear preset highlight if duration isn't one of the standard presets
            let standardPresets = [5, 15, 25, 45, 55]
            selectedPreset = standardPresets.contains(minutes) ? minutes : nil
            isSettingPresetInternal = false
        }
        
        updateMenuBarText()
    }
    
    /// Selects a specific preset (5, 15, 25, 45, 55 min) and starts automatically.
    func selectPresetAndStart(_ minutes: Int) {
        setDuration(minutes: minutes, isPreset: true)
        start()
    }
    
    /// Stops the alarm ringing tone and resets.
    func stopRinging() {
        if state == .ringing {
            SoundManager.shared.stopTone()
            ringingAutoStopTimer?.invalidate()
            ringingAutoStopTimer = nil
            state = .idle
            remainingSeconds = totalDurationSeconds
            updateMenuBarText()
        }
    }
    
    // MARK: - Internal Timer Logic
    
    private func tick() {
        guard remainingSeconds > 0 else {
            timerFinished()
            return
        }
        remainingSeconds -= 1
        updateMenuBarText()
        
        if remainingSeconds == 0 {
            timerFinished()
        }
    }
    
    private func timerFinished() {
        timer?.invalidate()
        timer = nil
        state = .ringing
        remainingSeconds = 0
        updateMenuBarText()
        
        // Start playing soothing tone continuously until interrupted or for up to 5 minutes (300 sec)
        SoundManager.shared.startSoothingTone()
        
        // Notify delegate to pop open menu bar popover indication
        DispatchQueue.main.async { [weak self] in
            self?.onTimerCompleted?()
        }
        
        ringingElapsedSeconds = 0
        ringingAutoStopTimer?.invalidate()
        ringingAutoStopTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.ringingElapsedSeconds += 1
            if self.ringingElapsedSeconds >= 300 { // 5 minutes max
                self.stopRinging()
            }
        }
    }
    
    private func updateMenuBarText() {
        menuBarText = "" // Keep menu bar icon-only
        onStateOrTimeChange?()
    }
    
    // MARK: - Helpers
    
    func formatTime(_ totalSeconds: Int) -> String {
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    func formattedSliderDuration() -> String {
        let totalMins = Int(round(sliderHours * 60.0))
        let hrs = totalMins / 60
        let mins = totalMins % 60
        
        if hrs > 0 && mins > 0 {
            return "\(hrs)h \(mins)m"
        } else if hrs > 0 {
            return "\(hrs) hr\(hrs > 1 ? "s" : "")"
        } else {
            return "\(mins) min"
        }
    }
}
