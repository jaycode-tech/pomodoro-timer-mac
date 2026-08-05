import SwiftUI
import Cocoa

/// Dedicated minimalist separate popup view shown when the timer reaches 00:00.
struct CompletionView: View {
    @ObservedObject var timerManager = TimerManager.shared
    @Environment(\.colorScheme) var colorScheme

    var onStopAlarm: () -> Void

    private var isDark: Bool {
        colorScheme == .dark
    }

    var body: some View {
        HStack(spacing: 14) {
            // Done Bell Icon
            ZStack {
                Circle()
                    .fill(primaryTextColor.opacity(0.12))
                    .frame(width: 36, height: 36)
                
                Image(systemName: "bell.fill")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(primaryTextColor)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Done 🔔")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(primaryTextColor)
                
                Text("Focus session completed")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(secondaryTextColor)
            }
            
            Spacer()
            
            // Prominent Stop Alarm Button
            Button(action: {
                timerManager.stopRinging()
                onStopAlarm()
            }) {
                Text("Stop Alarm")
                    .font(.system(size: 12, weight: .bold))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(primaryTextColor)
                    .foregroundColor(isDark ? .black : .white)
                    .clipShape(Capsule())
                    .shadow(color: primaryTextColor.opacity(0.2), radius: 4, x: 0, y: 2)
            }
            .buttonStyle(.plain)
            .focusable(false)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(width: 280, height: 74)
        .background(
            ZStack {
                VisualEffectBlur(
                    material: isDark ? .hudWindow : .headerView,
                    blendingMode: .withinWindow
                )
                glassTintColor
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isDark ? 0.4 : 0.6),
                            Color.white.opacity(isDark ? 0.1 : 0.2),
                            Color.black.opacity(isDark ? 0.2 : 0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.2
                )
        )
        .shadow(color: isDark ? Color.black.opacity(0.5) : Color.black.opacity(0.15), radius: 16, x: 0, y: 8)
    }

    private var glassTintColor: Color {
        isDark ? Color.black.opacity(0.25) : Color.white.opacity(0.35)
    }

    private var primaryTextColor: Color {
        isDark ? Color(white: 0.96) : Color(white: 0.1)
    }

    private var secondaryTextColor: Color {
        isDark ? Color(white: 0.6) : Color(white: 0.45)
    }
}
