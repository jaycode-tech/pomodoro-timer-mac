import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case system = "Auto"
    case dark = "Dark"
    case light = "Light"
    
    var id: String { self.rawValue }
}

struct DynamicIslandView: View {
    @ObservedObject var timerManager = TimerManager.shared
    @AppStorage("selectedAppTheme") private var selectedTheme: AppTheme = .system
    @Environment(\.colorScheme) var colorScheme
    @State private var isHoveringQuit = false

    private let presets = [5, 15, 25, 45, 55]

    /// Preferred color scheme for SwiftUI override: nil for Auto (system), or explicit .dark / .light
    private var preferredColorScheme: ColorScheme? {
        switch selectedTheme {
        case .system: return nil
        case .dark: return .dark
        case .light: return .light
        }
    }

    /// Effective appearance mode for dynamic glass styling
    private var isDark: Bool {
        switch selectedTheme {
        case .system: return colorScheme == .dark
        case .dark: return true
        case .light: return false
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            // MARK: - 1. Liquid Glass Header & Theme Switcher
            headerView
            
            // MARK: - 2. Presets Section
            presetsSectionView
            
            // MARK: - 3. Primary Action Controls (Start Focus & Reset)
            controlButtonsView
            
            Divider()
                .background(dividerColor)
            
            // MARK: - 4. Minimalist Digital Timer Display
            timerDisplayView
            
            Divider()
                .background(dividerColor)
            
            // MARK: - 5. Custom Slider Section (1 - 12 Hours)
            sliderSectionView
            
            Divider()
                .background(dividerColor)
            
            // MARK: - 6. Footer (Quit App)
            footerView
        }
        .padding(20)
        .frame(width: 320)
        .background(
            ZStack {
                VisualEffectBlur(
                    material: isDark ? .hudWindow : .headerView,
                    blendingMode: .withinWindow
                )
                glassTintColor
            }
        )
        .preferredColorScheme(preferredColorScheme)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isDark ? 0.35 : 0.6),
                            Color.white.opacity(isDark ? 0.1 : 0.2),
                            Color.black.opacity(isDark ? 0.2 : 0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: isDark ? Color.black.opacity(0.45) : Color.black.opacity(0.1), radius: 20, x: 0, y: 10)
    }

    // MARK: - Subviews

    private var headerView: some View {
        HStack(spacing: 8) {
            // Monochromatic Logo Indicator
            ZStack {
                Circle()
                    .fill(primaryTextColor.opacity(0.12))
                    .frame(width: 22, height: 22)
                Circle()
                    .fill(primaryTextColor.opacity(timerManager.state == .running ? 0.9 : 0.5))
                    .frame(width: 8, height: 8)
            }
            
            Text("POMODORO")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(primaryTextColor)
                .tracking(1.2)
            
            Spacer()
            
            // Custom Clean Segmented Glass Theme Switcher
            HStack(spacing: 2) {
                ForEach(AppTheme.allCases) { theme in
                    let isSelected = selectedTheme == theme
                    Text(theme.rawValue)
                        .font(.system(size: 10, weight: isSelected ? .bold : .medium))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(
                            Group {
                                if isSelected {
                                    primaryTextColor
                                } else {
                                    Color.clear
                                }
                            }
                        )
                        .foregroundColor(isSelected ? (isDark ? .black : .white) : secondaryTextColor)
                        .clipShape(Capsule())
                        .fixedSize(horizontal: true, vertical: true)
                        .focusable(false)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                selectedTheme = theme
                                AppDelegate.shared?.updateAppearanceFromSavedTheme()
                            }
                        }
                }
            }
            .padding(3)
            .background(glassSurfaceColor)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(glassBorderColor, lineWidth: 1))
            .focusable(false)
        }
    }

    private var presetsSectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("PRESETS")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(secondaryTextColor)
                Spacer()
                Text("Default: 25m")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(secondaryTextColor.opacity(0.7))
            }
            
            HStack(spacing: 6) {
                ForEach(presets, id: \.self) { min in
                    let isSelected = timerManager.selectedPreset == min
                    Button(action: {
                        timerManager.selectPresetAndStart(min)
                    }) {
                        Text("\(min)m")
                            .font(.system(size: 12, weight: isSelected ? .bold : .medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(isSelected ? primaryTextColor : glassSurfaceColor)
                            .foregroundColor(isSelected ? (isDark ? .black : .white) : primaryTextColor)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(isSelected ? primaryTextColor : glassBorderColor, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .focusable(false)
                }
            }
        }
    }

    private var controlButtonsView: some View {
        HStack(spacing: 12) {
            Button(action: {
                timerManager.togglePlayPause()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: playPauseIcon)
                        .font(.system(size: 13, weight: .bold))
                    Text(playPauseLabel)
                        .font(.system(size: 13, weight: .semibold))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(primaryTextColor)
                .foregroundColor(isDark ? .black : .white)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .shadow(color: primaryTextColor.opacity(0.2), radius: 6, x: 0, y: 3)
            }
            .buttonStyle(.plain)
            .focusable(false)

            Button(action: {
                timerManager.reset()
            }) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 13, weight: .bold))
                    .frame(width: 38, height: 36)
                    .background(glassSurfaceColor)
                    .foregroundColor(primaryTextColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(glassBorderColor, lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .focusable(false)
        }
    }

    private var timerDisplayView: some View {
        ZStack {
            Circle()
                .stroke(glassTrackColor, lineWidth: 6)
                .frame(width: 140, height: 140)
            
            Circle()
                .trim(from: 0, to: progressValue)
                .stroke(
                    primaryTextColor,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: 140, height: 140)
                .animation(.easeInOut(duration: 0.3), value: progressValue)
            
            VStack(spacing: 2) {
                Text(timerManager.formatTime(timerManager.remainingSeconds))
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(primaryTextColor)
                    .monospacedDigit()
                
                Text(statusSubtitle)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(secondaryTextColor)
            }
        }
        .padding(.vertical, 2)
    }

    private var sliderSectionView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("CUSTOM SLIDER")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundColor(secondaryTextColor)
                Spacer()
                Text(timerManager.formattedSliderDuration())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(primaryTextColor)
            }
            
            Slider(
                value: Binding(
                    get: { timerManager.sliderHours },
                    set: { timerManager.sliderHours = $0 }
                ),
                in: 1.0...12.0,
                step: 0.25
            )
            .accentColor(primaryTextColor)
            .focusable(false)
            
            HStack {
                Text("1 Hour")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(secondaryTextColor.opacity(0.6))
                Spacer()
                Text("12 Hours")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundColor(secondaryTextColor.opacity(0.6))
            }
        }
    }

    private var footerView: some View {
        HStack {
            Spacer()
            Button(action: {
                NSApplication.shared.terminate(nil)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "power")
                    Text("Quit App")
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(isHoveringQuit ? .red : secondaryTextColor)
            }
            .buttonStyle(.plain)
            .focusable(false)
            .onHover { hovering in
                isHoveringQuit = hovering
            }
        }
    }

    // MARK: - Liquid Glass & Minimalist Style Helpers

    private var glassTintColor: Color {
        isDark ? Color.black.opacity(0.25) : Color.white.opacity(0.35)
    }

    private var glassSurfaceColor: Color {
        isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.05)
    }

    private var primaryTextColor: Color {
        isDark ? Color(white: 0.96) : Color(white: 0.1)
    }

    private var secondaryTextColor: Color {
        isDark ? Color(white: 0.6) : Color(white: 0.45)
    }

    private var glassTrackColor: Color {
        isDark ? Color.white.opacity(0.08) : Color.black.opacity(0.08)
    }

    private var glassBorderColor: Color {
        isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.08)
    }

    private var dividerColor: Color {
        isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.1)
    }

    private var progressValue: Double {
        guard timerManager.totalDurationSeconds > 0 else { return 0 }
        return Double(timerManager.remainingSeconds) / Double(timerManager.totalDurationSeconds)
    }

    private var statusSubtitle: String {
        switch timerManager.state {
        case .idle: return "Target: \(timerManager.totalDurationSeconds / 60) min"
        case .running: return "Focusing..."
        case .paused: return "Paused"
        case .ringing: return "Time's up!"
        }
    }

    private var playPauseIcon: String {
        switch timerManager.state {
        case .running: return "pause.fill"
        case .ringing: return "bell.slash.fill"
        default: return "play.fill"
        }
    }

    private var playPauseLabel: String {
        switch timerManager.state {
        case .running: return "Pause"
        case .ringing: return "Stop Alarm"
        default: return "Start Focus"
        }
    }
}
