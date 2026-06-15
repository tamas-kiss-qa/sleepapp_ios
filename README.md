# SleepApp 🌙

A calming sleep aid app for iPhone and Apple Watch. Uses heartbeat-style haptic vibrations to help you fall asleep naturally.

---

## Features

- **Starry night scene** — animated twinkling stars, crescent moon, and three sheep jumping over a fence
- **Heartbeat vibration** — choose between 20–110 BPM (default: 48 BPM), delivered as a gentle lub-dub pattern via CoreHaptics
- **Sleep timer** — automatically stops vibration after 5, 10, 15, 20, or 30 minutes
- **Apple Watch support** — control BPM with the Digital Crown, watch vibrates with built-in heartbeat haptic
- **Dark, eye-friendly UI** — deep blue night sky, minimal brightness, designed for bedtime use

---

## Screenshots

> Add your screenshots here

---

## Requirements

- iOS 16.0+
- watchOS 8.0+ (optional)
- Xcode 14+
- Swift 5.7+

---

## Setup

1. Clone or download this repository
2. Open Xcode → **File → New → Project → iOS → App**
   - Product Name: `SleepApp`
   - Interface: SwiftUI
   - Language: Swift
   - Storage: None
3. Delete the template `ContentView.swift` and `SleepAppApp.swift`
4. Add files from:
   - `iOS/` → iOS target
   - `Shared/HapticManager.swift` → iOS target (+ watchOS if needed)
   - `watchOS/` → watchOS target (optional)
5. Set Deployment Target: iOS 16.0
6. Add `AppIcon_1024.png` to Assets.xcassets → AppIcon
7. Build & Run (`⌘R`)

See `TELEPITES_HU.txt` for Hungarian setup instructions.

---

## Project Structure

```
SleepApp/
├── iOS/
│   ├── SleepAppApp.swift       # App entry point
│   └── ContentView.swift       # Main UI (stars, sheep, BPM control, sleep timer)
├── Shared/
│   └── HapticManager.swift     # CoreHaptics engine (iOS) / WKHaptic (watchOS)
├── watchOS/
│   ├── WatchApp.swift          # Watch app entry point
│   └── WatchContentView.swift  # Watch UI with Digital Crown BPM control
└── AppIcon_1024.png            # App icon (1024×1024)
```

---

## How It Works

The app uses Apple's **CoreHaptics** framework to generate a precise lub-dub vibration pattern that mimics a calm heartbeat. The BPM slider controls the interval between beats. When a sleep timer is set, a `Timer` counts down in the background and stops the haptic engine when it reaches zero.

---

## License

MIT License — free to use, modify, and distribute.
