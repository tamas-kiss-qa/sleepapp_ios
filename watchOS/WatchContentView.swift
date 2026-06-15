import SwiftUI
import Combine

// MARK: - Watch star data

private struct WatchStar {
    let x, y, size: CGFloat
    let speed, phase: Double
}

private let watchStars: [WatchStar] = (0..<16).map { _ in
    WatchStar(
        x:     .random(in: 0.03...0.97),
        y:     .random(in: 0.03...0.52),
        size:  .random(in: 0.8...2.1),
        speed: .random(in: 1.1...3.0),
        phase: .random(in: 0...(2 * .pi))
    )
}

// MARK: - Animated scene strip (stars + fence + sheep)

struct WatchSceneView: View {
    let time: Double

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let fenceY   = h * 0.80
            let fenceX   = w * 0.50
            let jumpZone: CGFloat = 30

            ZStack {
                // Twinkling stars
                ForEach(Array(watchStars.enumerated()), id: \.offset) { _, s in
                    let op = 0.28 + 0.72 * (sin(time * s.speed + s.phase) * 0.5 + 0.5)
                    Circle()
                        .fill(Color.white.opacity(op))
                        .frame(width: s.size, height: s.size)
                        .position(x: s.x * w, y: s.y * h)
                }

                // Small crescent moon
                ZStack {
                    Circle()
                        .fill(Color(red: 0.97, green: 0.97, blue: 0.83))
                        .frame(width: 11, height: 11)
                    Circle()
                        .fill(Color(red: 0.03, green: 0.05, blue: 0.18))
                        .frame(width: 9, height: 9)
                        .offset(x: 4, y: -2)
                }
                .position(x: w * 0.88, y: h * 0.14)

                // Fence (Canvas for performance)
                Canvas { ctx, size in
                    let fy  = fenceY
                    let fw  = size.width
                    let rail = GraphicsContext.Shading.color(Color(red: 0.44, green: 0.30, blue: 0.16))
                    let post = GraphicsContext.Shading.color(Color(red: 0.33, green: 0.21, blue: 0.10))

                    for offset: CGFloat in [-7, -16] {
                        var r = Path()
                        r.move(to: CGPoint(x: 0,  y: fy + offset))
                        r.addLine(to: CGPoint(x: fw, y: fy + offset))
                        ctx.stroke(r, with: rail, lineWidth: 2)
                    }
                    let spacing = fw / 9
                    for i in 0..<10 {
                        let px = spacing * CGFloat(i) + spacing * 0.5
                        var p = Path()
                        p.move(to:    CGPoint(x: px, y: fy - 20))
                        p.addLine(to: CGPoint(x: px, y: fy))
                        ctx.stroke(p, with: post, lineWidth: 3.5)
                    }
                }

                // Three sheep jumping over fence
                ForEach(0..<3, id: \.self) { i in
                    let t  = (time + Double(i) * 1.85).truncatingRemainder(dividingBy: 4.8) / 4.8
                    let sx = CGFloat(t) * (w + 46) - 23
                    let dist = abs(sx - fenceX)
                    let jy: CGFloat = dist < jumpZone
                        ? -sin(((sx - (fenceX - jumpZone)) / (2 * jumpZone)) * .pi) * h * 0.65
                        : 0

                    Text("🐑")
                        .font(.system(size: 13))
                        .position(x: sx, y: fenceY - 4 + jy)
                }
            }
        }
    }
}

// MARK: - Main watch view

struct WatchContentView: View {
    @StateObject private var haptics = HapticManager()
    @State private var bpm: Double   = 48
    @State private var ringScale: CGFloat = 1.0
    @State private var ringOpacity: Double = 0.0
    @State private var time: Double  = 0

    private let clock = Timer.publish(every: 0.04, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            // Night sky
            LinearGradient(stops: [
                .init(color: Color(red: 0.01, green: 0.02, blue: 0.10), location: 0),
                .init(color: Color(red: 0.03, green: 0.06, blue: 0.20), location: 1)
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Scene strip
                WatchSceneView(time: time)
                    .frame(height: 54)
                    .clipped()

                Spacer(minLength: 2)

                // BPM + pulse ring
                ZStack {
                    Circle()
                        .stroke(Color(red: 0.55, green: 0.40, blue: 0.85).opacity(ringOpacity), lineWidth: 2)
                        .frame(width: 68, height: 68)
                        .scaleEffect(ringScale)

                    VStack(spacing: 0) {
                        Text("\(Int(bpm))")
                            .font(.system(size: 46, weight: .ultraLight, design: .rounded))
                            .foregroundColor(.white)
                            .monospacedDigit()
                            .contentTransition(.numericText())

                        Text("BPM")
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundColor(Color(white: 0.40))
                            .kerning(4)
                    }
                }

                Spacer(minLength: 2)

                // Play / Stop
                Button(action: { haptics.isPlaying ? haptics.stop() : haptics.start(bpm: bpm) }) {
                    Label(
                        haptics.isPlaying ? "Pause" : "Start",
                        systemImage: haptics.isPlaying ? "pause.fill" : "play.fill"
                    )
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color(red: 0.18, green: 0.10, blue: 0.38)))
                }
                .buttonStyle(.plain)
                .padding(.bottom, 2)
            }
            .padding(.horizontal, 8)
        }
        // Digital Crown → BPM (20–110)
        .focusable()
        .digitalCrownRotation($bpm, from: 20, through: 110, by: 1,
                               sensitivity: .medium,
                               isContinuous: false,
                               isHapticFeedbackEnabled: false)
        .onReceive(clock)           { _ in time += 0.04 }
        .onChange(of: bpm)          { v in haptics.updateBPM(v) }
        .onChange(of: haptics.beatTick) { _ in pulse() }
    }

    private func pulse() {
        ringScale   = 1.0
        ringOpacity = 0.95
        withAnimation(.easeOut(duration: 0.50)) {
            ringScale   = 1.65
            ringOpacity = 0.0
        }
    }
}

#Preview {
    WatchContentView()
}
