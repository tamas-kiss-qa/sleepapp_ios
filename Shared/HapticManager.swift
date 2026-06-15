import Foundation

#if os(watchOS)
import WatchKit
#else
import CoreHaptics
import UIKit
#endif

class HapticManager: ObservableObject {
    @Published var isPlaying = false
    @Published var beatTick = false

    private var heartbeatTimer: Timer?

    #if !os(watchOS)
    private var engine: CHHapticEngine?
    private let supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    #endif

    init() {
        #if !os(watchOS)
        guard supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            engine?.resetHandler = { [weak self] in try? self?.engine?.start() }
            try engine?.start()
        } catch {
            print("CHHapticEngine init: \(error)")
        }
        #endif
    }

    func start(bpm: Double) {
        guard !isPlaying else { return }
        isPlaying = true
        schedule(bpm: bpm)
    }

    func stop() {
        isPlaying = false
        heartbeatTimer?.invalidate()
        heartbeatTimer = nil
    }

    func updateBPM(_ bpm: Double) {
        guard isPlaying else { return }
        heartbeatTimer?.invalidate()
        schedule(bpm: bpm)
    }

    private func schedule(bpm: Double) {
        let interval = 60.0 / bpm
        beat()
        heartbeatTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.beat()
        }
    }

    private func beat() {
        DispatchQueue.main.async { self.beatTick.toggle() }

        #if os(watchOS)
        WKInterfaceDevice.current().play(.heartbeat)
        #else
        if supportsHaptics, let engine = engine {
            lubDub(engine: engine)
        } else {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        }
        #endif
    }

    #if !os(watchOS)
    private func lubDub(engine: CHHapticEngine) {
        do {
            let lub = CHHapticEvent(eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.90),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.60)
                ], relativeTime: 0, duration: 0.1)
            let dub = CHHapticEvent(eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.55),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.35)
                ], relativeTime: 0.14, duration: 0.1)
            let pattern = try CHHapticPattern(events: [lub, dub], parameters: [])
            try engine.makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
        } catch {
            print("Haptic play: \(error)")
        }
    }
    #endif
}
