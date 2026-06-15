import SwiftUI
import Combine

// MARK: - Star data

private struct StarData {
    let x, y, size: CGFloat
    let speed, phase: Double
}

private let allStars: [StarData] = (0..<58).map { _ in
    StarData(
        x:     .random(in: 0.01...0.99),
        y:     .random(in: 0.01...0.62),
        size:  .random(in: 1.0...3.6),
        speed: .random(in: 1.1...3.4),
        phase: .random(in: 0...(2 * .pi))
    )
}

// MARK: - Sheep

struct SheepView: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height

            for rect in [
                CGRect(x: w*0.28, y: h*0.16, width: w*0.54, height: h*0.48),
                CGRect(x: w*0.20, y: h*0.26, width: w*0.40, height: h*0.36),
                CGRect(x: w*0.58, y: h*0.18, width: w*0.44, height: h*0.42),
                CGRect(x: w*0.38, y: h*0.10, width: w*0.36, height: h*0.34)
            ] {
                ctx.fill(Path(ellipseIn: rect), with: .color(Color(white: 0.93)))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.01, y: h*0.08, width: w*0.32, height: h*0.40)),
                     with: .color(Color(white: 0.86)))
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.16, y: h*0.00, width: w*0.12, height: h*0.18)),
                     with: .color(Color(white: 0.78)))
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.07, y: h*0.17, width: w*0.07, height: h*0.09)),
                     with: .color(.black))
            for lx in [w*0.28, w*0.40, w*0.57, w*0.70] {
                ctx.fill(
                    Path(roundedRect: CGRect(x: lx, y: h*0.64, width: w*0.08, height: h*0.36), cornerRadius: 2),
                    with: .color(Color(white: 0.25))
                )
            }
            ctx.fill(Path(ellipseIn: CGRect(x: w*0.86, y: h*0.22, width: w*0.14, height: h*0.24)),
                     with: .color(Color(white: 0.88)))
        }
    }
}

// MARK: - Content view

struct ContentView: View {
    @StateObject private var haptics = HapticManager()
    @State private var bpm: Double = 48
    @State private var time: Double = 0
    @State private var ringScale: CGFloat  = 1.0
    @State private var ringOpacity: Double = 0.0

    // Sleep timer
    @State private var sleepTimerSeconds: Int  = 0
    @State private var showTimerPicker: Bool   = false

    private let clock         = Timer.publish(every: 0.033, on: .main, in: .common).autoconnect()
    private let secondTicker  = Timer.publish(every: 1.0,   on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                nightSky
                stars(w: w, h: h)
                moon.position(x: w * 0.80, y: h * 0.11)
                hills(w: w, h: h)
                fence(w: w, h: h)
                sheep(w: w, h: h)
                panel(w: w, h: h)
                sleepTimerButton(w: w, h: h)

                if showTimerPicker {
                    // Dim background tap to dismiss
                    Color.black.opacity(0.01)
                        .ignoresSafeArea()
                        .onTapGesture { withAnimation(.easeOut(duration: 0.2)) { showTimerPicker = false } }
                    timerPickerOverlay(w: w, h: h)
                        .transition(.opacity.combined(with: .scale(scale: 0.95, anchor: .bottom)))
                }
            }
        }
        .ignoresSafeArea()
        .onReceive(clock)        { _ in time += 0.033 }
        .onReceive(secondTicker) { _ in tickCountdown() }
        .onChange(of: haptics.beatTick) { _, _ in pulse() }
    }

    // MARK: - Sky

    private var nightSky: some View {
        LinearGradient(stops: [
            .init(color: Color(red: 0.01, green: 0.02, blue: 0.10), location: 0.0),
            .init(color: Color(red: 0.03, green: 0.05, blue: 0.18), location: 0.5),
            .init(color: Color(red: 0.05, green: 0.09, blue: 0.24), location: 1.0)
        ], startPoint: .top, endPoint: .bottom)
        .ignoresSafeArea()
    }

    // MARK: - Stars

    private func stars(w: CGFloat, h: CGFloat) -> some View {
        ForEach(Array(allStars.enumerated()), id: \.offset) { _, s in
            let op = 0.30 + 0.70 * (sin(time * s.speed + s.phase) * 0.5 + 0.5)
            Circle()
                .fill(Color.white.opacity(op))
                .frame(width: s.size, height: s.size)
                .position(x: s.x * w, y: s.y * h)
        }
    }

    // MARK: - Moon

    private var moon: some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.97, green: 0.97, blue: 0.84))
                .frame(width: 54, height: 54)
                .shadow(color: Color(red: 0.97, green: 0.97, blue: 0.75).opacity(0.45), radius: 18)
            Circle()
                .fill(Color(red: 0.03, green: 0.05, blue: 0.18))
                .frame(width: 44, height: 44)
                .offset(x: 16, y: -7)
        }
    }

    // MARK: - Hills

    private func hills(w: CGFloat, h: CGFloat) -> some View {
        Path { p in
            p.move(to: CGPoint(x: 0, y: h * 0.75))
            p.addCurve(to: CGPoint(x: w * 0.50, y: h * 0.64),
                       control1: CGPoint(x: w * 0.12, y: h * 0.59),
                       control2: CGPoint(x: w * 0.33, y: h * 0.55))
            p.addCurve(to: CGPoint(x: w, y: h * 0.72),
                       control1: CGPoint(x: w * 0.65, y: h * 0.69),
                       control2: CGPoint(x: w * 0.84, y: h * 0.63))
            p.addLine(to: CGPoint(x: w, y: h))
            p.addLine(to: CGPoint(x: 0, y: h))
            p.closeSubpath()
        }
        .fill(Color(red: 0.04, green: 0.11, blue: 0.07))
    }

    // MARK: - Fence

    private func fence(w: CGFloat, h: CGFloat) -> some View {
        let fy = h * 0.74
        let postH: CGFloat = 38
        return ZStack {
            ForEach([0.32, 0.65] as [CGFloat], id: \.self) { frac in
                Rectangle()
                    .fill(Color(red: 0.42, green: 0.29, blue: 0.15))
                    .frame(width: w, height: 4.5)
                    .position(x: w / 2, y: fy - postH * frac)
            }
            ForEach(0..<10) { i in
                let spacing = w / 10
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color(red: 0.34, green: 0.22, blue: 0.11))
                    .frame(width: 7, height: postH)
                    .position(x: spacing * CGFloat(i) + spacing * 0.5, y: fy - postH * 0.5)
            }
        }
    }

    // MARK: - Sheep

    private func sheep(w: CGFloat, h: CGFloat) -> some View {
        let groundY  = h * 0.71
        let fenceX   = w * 0.50
        let jumpZone: CGFloat = 58
        let jumpH:    CGFloat = 65

        return ForEach(0..<3, id: \.self) { i in
            let t  = (time + Double(i) * 3.1).truncatingRemainder(dividingBy: 6.5) / 6.5
            let sx = CGFloat(t) * (w + 130) - 65
            let dist = abs(sx - fenceX)
            let jy: CGFloat = dist < jumpZone
                ? -sin(((sx - (fenceX - jumpZone)) / (2 * jumpZone)) * .pi) * jumpH
                : 0
            let rot: Double = dist < jumpZone
                ? cos(Double((sx - (fenceX - jumpZone)) / (2 * jumpZone)) * .pi) * -14
                : 0

            SheepView()
                .frame(width: 58, height: 44)
                .scaleEffect(x: -1, y: 1)
                .rotationEffect(.degrees(rot))
                .shadow(color: .black.opacity(0.30), radius: 4, x: 2, y: 3)
                .position(x: sx, y: groundY + jy)
        }
    }

    // MARK: - BPM control panel

    private func panel(w: CGFloat, h: CGFloat) -> some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .stroke(Color(red: 0.55, green: 0.40, blue: 0.85).opacity(ringOpacity), lineWidth: 2)
                    .frame(width: 72, height: 72)
                    .scaleEffect(ringScale)
                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 0.82, green: 0.75, blue: 1.0),
                                     Color(red: 0.50, green: 0.38, blue: 0.90)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
            }
            .padding(.bottom, 10)

            Text("\(Int(bpm))")
                .font(.system(size: 80, weight: .ultraLight, design: .rounded))
                .foregroundColor(Color(white: 0.92))
                .monospacedDigit()
                .contentTransition(.numericText())

            Text("BPM")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(Color(white: 0.38))
                .kerning(5)
                .padding(.bottom, 18)

            HStack(spacing: 14) {
                bpmButton(icon: "minus") { bpm = max(20, bpm - 1) }
                Slider(value: $bpm, in: 20...110, step: 1)
                    .tint(Color(red: 0.48, green: 0.36, blue: 0.85))
                    .onChange(of: bpm) { _, v in haptics.updateBPM(v) }
                bpmButton(icon: "plus")  { bpm = min(110, bpm + 1) }
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 20)

            Button(action: { haptics.isPlaying ? haptics.stop() : haptics.start(bpm: bpm) }) {
                Label(
                    haptics.isPlaying ? "Pause" : "Start",
                    systemImage: haptics.isPlaying ? "pause.fill" : "play.fill"
                )
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .padding(.horizontal, 44)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(Color(red: 0.20, green: 0.12, blue: 0.40))
                        .overlay(Capsule()
                            .stroke(Color(red: 0.48, green: 0.36, blue: 0.78).opacity(0.55), lineWidth: 1))
                )
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color(red: 0.03, green: 0.04, blue: 0.14).opacity(0.85))
                .overlay(RoundedRectangle(cornerRadius: 28)
                    .stroke(Color(white: 0.18).opacity(0.45), lineWidth: 1))
        )
        .padding(.horizontal, 28)
        .position(x: w / 2, y: h * 0.40)
    }

    private func bpmButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "\(icon).circle.fill")
                .font(.system(size: 26))
                .foregroundColor(Color(white: 0.44))
        }
    }

    // MARK: - Sleep timer button (in the grass)

    private func sleepTimerButton(w: CGFloat, h: CGFloat) -> some View {
        Button(action: {
            if sleepTimerSeconds > 0 {
                sleepTimerSeconds = 0
            } else {
                withAnimation(.spring(response: 0.3)) { showTimerPicker = true }
            }
        }) {
            HStack(spacing: 6) {
                Image(systemName: sleepTimerSeconds > 0 ? "timer" : "bed.double.fill")
                    .font(.system(size: 12))

                if sleepTimerSeconds > 0 {
                    Text(timeString(sleepTimerSeconds))
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(Color(white: 0.55))
                } else {
                    Text("Sleep Timer")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                }
            }
            .foregroundColor(sleepTimerSeconds > 0
                ? Color(red: 0.75, green: 0.90, blue: 0.78)
                : Color(white: 0.72))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color(red: 0.03, green: 0.10, blue: 0.06).opacity(0.90))
                    .overlay(Capsule()
                        .stroke(
                            sleepTimerSeconds > 0
                                ? Color(red: 0.30, green: 0.65, blue: 0.40).opacity(0.50)
                                : Color(white: 0.22).opacity(0.40),
                            lineWidth: 1)
                    )
            )
        }
        .position(x: w / 2, y: h * 0.88)
    }

    // MARK: - Timer picker overlay

    private func timerPickerOverlay(w: CGFloat, h: CGFloat) -> some View {
        VStack(spacing: 14) {
            Text("When should vibration stop?")
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundColor(Color(white: 0.85))

            HStack(spacing: 10) {
                ForEach([5, 10, 15, 20, 30], id: \.self) { min in
                    Button(action: { setTimer(minutes: min) }) {
                        VStack(spacing: 2) {
                            Text("\(min)")
                                .font(.system(size: 22, weight: .light, design: .rounded))
                            Text("min")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(Color(white: 0.45))
                        }
                        .foregroundColor(.white)
                        .frame(width: 52, height: 52)
                        .background(Circle()
                            .fill(Color(red: 0.18, green: 0.10, blue: 0.38))
                            .overlay(Circle()
                                .stroke(Color(red: 0.40, green: 0.30, blue: 0.70).opacity(0.45), lineWidth: 1))
                        )
                    }
                }
            }

            Button(action: { withAnimation(.easeOut(duration: 0.2)) { showTimerPicker = false } }) {
                Text("Cancel")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundColor(Color(white: 0.40))
                    .padding(.top, 2)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(red: 0.03, green: 0.04, blue: 0.14).opacity(0.96))
                .overlay(RoundedRectangle(cornerRadius: 24)
                    .stroke(Color(white: 0.18).opacity(0.50), lineWidth: 1))
        )
        .padding(.horizontal, 30)
        .position(x: w / 2, y: h * 0.80)
    }

    // MARK: - Helpers

    private func setTimer(minutes: Int) {
        sleepTimerSeconds = minutes * 60
        withAnimation(.easeOut(duration: 0.2)) { showTimerPicker = false }
        if !haptics.isPlaying { haptics.start(bpm: bpm) }
    }

    private func tickCountdown() {
        guard sleepTimerSeconds > 0 else { return }
        sleepTimerSeconds -= 1
        if sleepTimerSeconds == 0 { haptics.stop() }
    }

    private func timeString(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    private func pulse() {
        ringScale   = 1.0
        ringOpacity = 0.90
        withAnimation(.easeOut(duration: 0.50)) {
            ringScale   = 1.60
            ringOpacity = 0.0
        }
    }
}

#Preview {
    ContentView()
}
