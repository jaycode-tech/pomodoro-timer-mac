import SwiftUI
import Cocoa

@main
struct PomodoroTimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    static weak var shared: AppDelegate?
    
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var completionPopover: NSPopover!
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        AppDelegate.shared = self
        
        // 1. Create Main Dynamic Island NSPopover
        let popover = NSPopover()
        popover.contentSize = NSSize(width: 320, height: 460)
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(rootView: DynamicIslandView())
        self.popover = popover
        
        // 2. Create Dedicated Separate Completion Popup NSPopover (Only Done 🔔 & Stop Alarm)
        let completionPopover = NSPopover()
        completionPopover.contentSize = NSSize(width: 280, height: 74)
        completionPopover.behavior = .transient
        completionPopover.animates = true
        completionPopover.contentViewController = NSHostingController(
            rootView: CompletionView(onStopAlarm: { [weak completionPopover] in
                completionPopover?.performClose(nil)
            })
        )
        self.completionPopover = completionPopover
        
        // Apply saved theme appearance initially
        updateAppearanceFromSavedTheme()
        
        // 3. Create Status Item in macOS Menu Bar with ONLY Tomato Icon
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.isVisible = true
        
        if let button = statusItem.button {
            button.title = ""
            button.image = createTomatoMenuIcon()
            button.imagePosition = .imageOnly
            button.target = self
            button.action = #selector(togglePopover(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
        
        // 4. Keep menu bar item minimal (only tomato icon)
        TimerManager.shared.onStateOrTimeChange = { [weak self] in
            DispatchQueue.main.async {
                guard let self = self, let button = self.statusItem.button else { return }
                button.title = ""
            }
        }
        
        // 5. Automatically pop open the SEPARATE completion popup window when timer reaches 00:00
        TimerManager.shared.onTimerCompleted = { [weak self] in
            DispatchQueue.main.async {
                self?.showCompletionPopover()
            }
        }
        
        // 6. Observe System Dark/Light Theme changes dynamically
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(systemThemeChanged),
            name: Notification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil
        )
    }
    
    @objc func systemThemeChanged() {
        DispatchQueue.main.async {
            self.updateAppearanceFromSavedTheme()
        }
    }
    
    func updateAppearanceFromSavedTheme() {
        let rawTheme = UserDefaults.standard.string(forKey: "selectedAppTheme") ?? "Auto"
        switch rawTheme {
        case "Dark":
            popover?.appearance = NSAppearance(named: .darkAqua)
            completionPopover?.appearance = NSAppearance(named: .darkAqua)
        case "Light":
            popover?.appearance = NSAppearance(named: .aqua)
            completionPopover?.appearance = NSAppearance(named: .aqua)
        default: // Auto
            popover?.appearance = nil
            completionPopover?.appearance = nil
        }
    }
    
    func showCompletionPopover() {
        guard let button = statusItem.button else { return }
        updateAppearanceFromSavedTheme()
        
        // Close main popover if open and show dedicated completion popup window
        if popover.isShown {
            popover.performClose(nil)
        }
        
        if !completionPopover.isShown {
            completionPopover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
        completionPopover.contentViewController?.view.window?.makeKey()
        NSApp.activate(ignoringOtherApps: true)
    }
    
    func showPopover() {
        guard let button = statusItem.button else { return }
        updateAppearanceFromSavedTheme()
        
        if completionPopover.isShown {
            completionPopover.performClose(nil)
        }
        
        if !popover.isShown {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        }
        popover.contentViewController?.view.window?.makeKey()
        NSApp.activate(ignoringOtherApps: true)
    }
    
    @objc func togglePopover(_ sender: AnyObject?) {
        if completionPopover.isShown {
            completionPopover.performClose(sender)
        } else if popover.isShown {
            popover.performClose(sender)
        } else {
            showPopover()
        }
    }
    
    /// Generates a crisp minimalist Tomato icon for the macOS menu bar.
    private func createTomatoMenuIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { rect in
            // Red Tomato Body
            let tomatoPath = NSBezierPath(ovalIn: NSRect(x: 2, y: 1, width: 14, height: 13))
            NSColor(red: 0.95, green: 0.26, blue: 0.22, alpha: 1.0).setFill()
            tomatoPath.fill()
            
            // Green Stem
            let stemPath = NSBezierPath()
            stemPath.move(to: NSPoint(x: 9, y: 13))
            stemPath.line(to: NSPoint(x: 9, y: 16))
            NSColor(red: 0.2, green: 0.78, blue: 0.35, alpha: 1.0).setStroke()
            stemPath.lineWidth = 1.5
            stemPath.stroke()
            
            // Leaves
            let leaf1 = NSBezierPath()
            leaf1.move(to: NSPoint(x: 9, y: 14))
            leaf1.curve(to: NSPoint(x: 5, y: 15), controlPoint1: NSPoint(x: 7, y: 15.5), controlPoint2: NSPoint(x: 6, y: 15.5))
            NSColor(red: 0.2, green: 0.78, blue: 0.35, alpha: 1.0).setStroke()
            leaf1.lineWidth = 1.3
            leaf1.stroke()

            let leaf2 = NSBezierPath()
            leaf2.move(to: NSPoint(x: 9, y: 14))
            leaf2.curve(to: NSPoint(x: 13, y: 15), controlPoint1: NSPoint(x: 11, y: 15.5), controlPoint2: NSPoint(x: 12, y: 15.5))
            NSColor(red: 0.2, green: 0.78, blue: 0.35, alpha: 1.0).setStroke()
            leaf2.lineWidth = 1.3
            leaf2.stroke()
            
            return true
        }
        image.isTemplate = false
        return image
    }
}
