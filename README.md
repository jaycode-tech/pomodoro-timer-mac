# 🍅 Pomodoro Timer for macOS

[![Download macOS DMG](https://img.shields.io/badge/Download-Pomodoro__Timer.dmg-007AFF?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/jaycode-tech/pomodoro-timer-mac/raw/main/Pomodoro%20Timer.dmg)

> ### ⚡ **Quick Download & Installation**
> Download the pre-built **[Pomodoro Timer.dmg](https://github.com/jaycode-tech/pomodoro-timer-mac/raw/main/Pomodoro%20Timer.dmg)** directly to get started immediately!
> 
> 1. Click **[Download Pomodoro Timer.dmg](https://github.com/jaycode-tech/pomodoro-timer-mac/raw/main/Pomodoro%20Timer.dmg)**
> 2. Double-click the downloaded DMG file.
> 3. Drag **Pomodoro Timer** into your **Applications** folder.
> 
> > ⚠️ **macOS Security Note ("App cannot be opened")**  
> > Because this open-source app is downloaded from the internet and isn't signed with an expensive Apple Developer ID certificate, macOS Gatekeeper attaches a **quarantine flag** (`com.apple.quarantine`) and prevents it from launching with an *"App cannot be opened"* error.  
> >  
> > To clear the quarantine attribute after copying the app to **Applications**, run this command in **Terminal**:  
> > ```bash  
> > sudo xattr -rd com.apple.quarantine "/Applications/Pomodoro Timer.app"  
> > ```  
> > Once executed, launch **Pomodoro Timer** from your Applications folder or Spotlight (`Cmd + Space`)!

A sleek, native macOS Menu Bar Pomodoro Timer application built with **SwiftUI**, **AppKit**, and **AVFoundation**, featuring a modern **Dynamic Island** liquid glass interface, customizable presets, an extended 1–12 hour custom slider, and gentle synthesized audio alerts.

Developed by **Mate Apps**.

---

## 🌟 Key Features

- 🍅 **Icon-Only Menu Bar Presence**: Stays active in the macOS Menu Bar across all apps, desktops, and full-screen spaces without cluttering your Dock (`LSUIElement`).
- 🏝 **Dynamic Island UI**: Dynamic popover anchored to the menu bar icon with continuous smooth curves (`RoundedRectangle`) and native macOS liquid glass translucency (`NSVisualEffectView`).
- ⚡ **Quick Presets**: Immediate preset buttons for `5m`, `15m`, `25m`, `45m`, and `55m`. Default selection is set to **25 minutes**.
- 🎛 **1 to 12 Hour Custom Slider**: Continuous slider allowing target focus duration adjustments from 1 hour up to 12 hours.
- 🔔 **Dedicated Completion Popup Window**: Once the timer completes (`00:00`), a separate Liquid Glass window pops open automatically from the menu bar displaying a **Done 🔔** badge and a prominent **Stop Alarm** button.
- 🎵 **Soothing Ambient Alarm**: Synthesizes a gentle E-Major 7th chime chord using `AVFoundation` (`AVAudioEngine`), looping peacefully for up to 5 minutes or until stopped.
- 🔄 **Smart Interruption Handling**: Selecting a new preset or moving the slider anytime mid-timer immediately interrupts the active session and starts the timer with the newly chosen duration.
- 🌗 **Liquid Glass & Minimalist Themes**: Supports system **`Auto`** (syncs dynamically with macOS Light/Dark mode changes), **`Dark`** (Obsidian), and **`Light`** (Porcelain) themes with zero blue focus rings (`.focusable(false)`).
- 📦 **Standalone DMG Installer**: Complete build system generating **`Pomodoro Timer.dmg`** with a drag-and-drop `/Applications` shortcut.

---

## 🛠 Tech Stack

- **Language**: Swift 6 (native compiled binary)
- **UI Framework**: SwiftUI + AppKit (`NSStatusItem`, `NSPopover`, `NSVisualEffectView`)
- **Audio Engine**: AVFoundation (`AVAudioEngine`, `AVAudioPCMBuffer`, `AVAudioPlayerNode`)
- **Graphics & Icons**: Quartz / Cocoa Graphics Drawing (`NSBezierPath`, `NSGradient`, `iconutil`)
- **Target OS**: macOS 13.0 (Ventura) or higher (Apple Silicon & Intel)

---

## 📁 Repository Structure

```
Pomodoro Timer Mac/
├── PomodoroTimerApp.swift    # App entry point, NSApplicationDelegate, and NSPopover controllers
├── TimerManager.swift        # Observable timer state machine, preset selection & slider binding
├── DynamicIslandView.swift   # Main SwiftUI Dynamic Island liquid glass interface
├── CompletionView.swift      # Separate completion popup window (Done 🔔 & Stop Alarm)
├── SoundManager.swift        # AVFoundation audio synthesizer (E-Major 7th gentle chime chord)
├── VisualEffectBlur.swift    # Translucent NSVisualEffectView representable wrapper
├── generate_app_icon.swift   # Script generating multi-resolution macOS AppIcon.icns
├── build_app.sh              # Compilation & executable bundling script (.app)
├── create_dmg.sh             # Installer DMG image builder script (.dmg)
├── Info.plist                # App bundle properties, LSUIElement agent flag & copyright
└── README.md                 # Project documentation
```

---

## 📋 Prerequisites

Before building or running the project, ensure you have:

- A Mac running **macOS 13.0 (Ventura)** or later.
- **Xcode Command Line Tools** installed:
  ```bash
  xcode-select --install
  ```

---

## 🚀 Building & Running Locally

### 1. Clone the Repository

```bash
git clone https://github.com/jaycode-tech/pomodoro-timer-mac.git
cd pomodoro-timer-mac
```

### 2. Build the macOS App Bundle

Run the included build script to compile the Swift source files into `Pomodoro Timer.app`:

```bash
chmod +x build_app.sh
./build_app.sh
```

### 3. Launch the Application

```bash
open "Pomodoro Timer.app"
```

You will see the **Tomato icon (`🍅`)** appear in your top-right macOS Menu Bar!

---

## 📦 Packaging & Creating the DMG

To generate the standalone **`Pomodoro Timer.dmg`** installer package for distribution:

```bash
chmod +x create_dmg.sh
./create_dmg.sh
```

This generates `Pomodoro Timer.dmg` in the project root directory featuring:
- `Pomodoro Timer.app`
- A drag-and-drop shortcut to `/Applications`
- Custom volume title: `Pomodoro Timer by Mate Apps`

---

## 📲 Installation to `/Applications`

To install the app directly into your Mac's `/Applications` directory:

```bash
cp -R "Pomodoro Timer.app" /Applications/
open "/Applications/Pomodoro Timer.app"
```

Once installed, **Pomodoro Timer** will be available in **Spotlight** (`Cmd + Space`), **Launchpad**, and your **Applications** folder.

---

## 🎯 Usage Guide

1. **Open Popover**: Click the **Tomato icon (`🍅`)** in your top-right menu bar to toggle the Dynamic Island interface.
2. **Select Preset**: Click `5m`, `15m`, `25m`, `45m`, or `55m` to set a focus duration and start immediately.
3. **Set Custom Duration**: Use the **Custom Slider** below to choose any duration between `1` and `12` hours.
4. **Pause / Reset**: Click **Pause** or the **Reset** button to manage your session.
5. **Theme Selection**: Toggle between **Auto**, **Dark**, and **Light** in the header.
6. **Alarm Completion**: When the timer reaches `00:00`, a separate window pops open displaying **Done 🔔** and a **Stop Alarm** button to silence the ambient tone.

---

## 📄 License & Credits

Copyright © 2026 **Mate Apps**. All rights reserved.

Designed & Developed with ❤️ for macOS.
