//
//  Visuals.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/6/25.
//

import AVFoundation
import SwiftUI
import Vortex

// MARK: - Weather background

struct WeatherBackground: View {
    let state: Metrics.Weather
    var topOffset: CGFloat = -40
    
    @State private var flash = false
    
    var body: some View {
        ZStack {
            switch state {
            case .rainy:
                ZStack {
                    ThunderStormBackground(intense: false)
                    CloudsLayer(state: .cloudy, topOffset: topOffset)
                }
                
            case .thunder:
                ThunderStormBackground(intense: true)
                CloudsLayer(state: .cloudy, topOffset: topOffset)
            default:
                LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                if state == .sunny || state == .mostlySunny || state == .cloudy {
                    CloudsLayer(state: state, topOffset: topOffset)
                }
            }
        }
        .animation(.easeInOut, value: state)
    }
    
    private var gradient: [Color] {
        switch state {
        case .rainbow:      return [.red, .orange, .yellow, .green, .blue, .indigo, .purple]
        case .sunny:        return [.yellow, .orange]
        case .mostlySunny:  return [.orange.opacity(0.85), .blue.opacity(0.6)]
        case .cloudy:       return [.gray.opacity(0.5), .blue.opacity(0.4)]
        case .rainy:        return [.blue.opacity(0.3), .black.opacity(0.4)]
        case .thunder:      return [.indigo.opacity(0.9), .black.opacity(0.9)]
        }
    }
}

private struct CloudsLayer: View {
    let state: Metrics.Weather
    var topOffset: CGFloat = -40
    private let period: Double = 12  // seconds to cross the screen
    
    private var symbolName: String {
        switch state {
        case .sunny:        return "sun.max.fill"
        case .mostlySunny:  return "cloud.sun.fill"
        case .cloudy:       return "cloud.fill"
        default:            return "cloud.fill"   // fallback; not used for rainy/thunder
        }
    }
    
    private var tint: Color {
        switch state {
        case .sunny:        return .red.opacity(0.95)
        case .mostlySunny:  return .white.opacity(0.85)
        case .cloudy:       return .white.opacity(0.6)
        default:            return .white.opacity(0.6)
        }
    }
    
    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { timeline in
                let yBase = max(16, 85 + topOffset)
                let span  = geo.size.width + 200.0   // from -100 to width+100
                let t     = timeline.date.timeIntervalSinceReferenceDate
                let phase = (t / period).truncatingRemainder(dividingBy: 1.0)
                let x     = -100.0 + span * phase
                
                Image(systemName: symbolName)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 60)
                    .foregroundStyle(.white.opacity(0.6))
                    .position(x: x, y: yBase)
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }
}

// MARK: - Blob pet

struct BlobPet: View {
    let mood: Metrics.Mood
    @State private var jiggle = false
    @State private var start = Date()          // reference time for continuous phase
    @State private var justTapped = false
    
    // wobble speed (radians per second)
    private var speed: CGFloat {
        (mood == .happy || mood == .superHappy) ? (.pi / 1.8) : (.pi / 3.0)
    }
    
    var body: some View {
        TimelineView(.animation) { timeline in
            // continuous phase from time – never restarts, no jumps
            let t = CGFloat(timeline.date.timeIntervalSince(start))
            let phase = t * speed
            
            ZStack {
                JellyBlob(wobble: 0.8, phase: phase)
                    .fill(
                        LinearGradient(colors: [baseColor.opacity(0.95), baseColor.opacity(0.7)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .overlay(
                        JellyBlob(wobble: 0.8, phase: phase)
                            .stroke(.white.opacity(0.18), lineWidth: 3)
                    )
                    .shadow(color: .black.opacity(0.25), radius: 18, y: 8)
                    .scaleEffect(jiggle ? 1.05 : 1.0)
                    .animation(
                        .spring(response: 0.45, dampingFraction: 0.45)
                        .repeatForever(autoreverses: true),
                        value: jiggle
                    )
                
                face
            }
            .padding()
            .scaleEffect(justTapped ? 1.06 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.6), value: justTapped)
            .onTapGesture {
                justTapped = false
                    DispatchQueue.main.async {
                        justTapped = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                            if justTapped { justTapped = false }
                        }
                    }
                BlobSoundPlayer.shared.stop()
                BlobSoundPlayer.shared.play(volume: 0.9, loop: false)
            }
            .overlay(
                SparkleBurstCustom(trigger: justTapped)
            )
            .accessibilityLabel(Text(accessibleDescription))
            .onAppear {
                // start the jiggle only for happy moods
                jiggle = (mood == .happy || mood == .superHappy)
            }
        }
    }
    
    private var baseColor: Color {
        switch mood {
        case .ecstatic:   return .pink.opacity(0.7)
        case .superHappy: return .yellow
        case .happy:      return .mint
        case .neutral:    return .gray.opacity(0.55)
        case .sad:        return .blue.opacity(0.6)
        case .superSad:   return .indigo.opacity(0.7)
        case .zombie:     return .red.opacity(0.8)
        }
    }
    
    // face
    @ViewBuilder private var face: some View {
        VStack(spacing: 16) {
            if justTapped {
                HStack(spacing: 24) { Text("❤️"); Text("❤️") }
                    .font(.system(size: 32))
            } else {
                HStack(spacing: 24) { eye; eye }
            }
            
            if justTapped {
                BigSmileMouth()  // <- NEW
            } else {
                switch mood {
                case .ecstatic, .superHappy, .happy:
                    Mouth(happy: true)
                case .neutral:
                    RoundedRectangle(cornerRadius: 8)
                        .frame(width: 42, height: 8)
                case .zombie, .sad, .superSad:
                    Mouth(happy: false)
                }
            }
        }
        .foregroundStyle(.black.opacity(0.85))
    }
    
    // eyes
    private var eye: some View { Circle().frame(width: 40, height: 14) }
    
    // arc shape
    struct Arc: Shape {
        var startAngle: Angle
        var endAngle: Angle
        var clockwise: Bool = true
        
        func path(in rect: CGRect) -> Path {
            var p = Path()
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let radius = min(rect.width, rect.height) / 2
            p.addArc(center: center, radius: radius,
                     startAngle: startAngle, endAngle: endAngle, clockwise: clockwise)
            return p
        }
    }
    
    // Smile/Frown with rounded ends
    struct Mouth: View {
        var happy: Bool
        
        var body: some View {
            Arc(startAngle: .degrees(180), endAngle: .degrees(360))   // a nice smile arc
                .stroke(style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .frame(width: 48, height: 24)
                .rotationEffect(.degrees(happy ? 0 : 180))            // flip for frown
        }
    }
    
    // A bold, wide U-shaped arc (i.e. a "D" rotated into a big smile)
    struct BigSmileMouth: View {
        var body: some View {
            Text("D")
                .font(.system(size: 40, weight: .medium, design: .rounded))
                .rotationEffect(.degrees(-270))   // clockwise
                .offset(y: -20)                   // nudge up under the eyes
                .accessibilityLabel("Big D smile")
        }
    }
    
    struct JellyBlob: Shape {
        var wobble: CGFloat   // 0...1
        var phase: CGFloat
        
        var animatableData: AnimatablePair<CGFloat, CGFloat> {
            get { .init(wobble, phase) }
            set { wobble = newValue.first; phase = newValue.second }
        }
        
        func path(in rect: CGRect) -> Path {
            let c = CGPoint(x: rect.midX, y: rect.midY)
            let baseR = min(rect.width, rect.height) * 0.48
            let n = 14
            var pts: [CGPoint] = []
            for i in 0..<n {
                let t = CGFloat(i) / CGFloat(n) * .pi * 2
                // Irregular radius with a few harmonics
                let bump = 1
                + 0.12 * wobble * sin(t * 2 + phase)
                + 0.08 * wobble * cos(t * 3 - phase * 0.8)
                + 0.05 * wobble * sin(t * 5 + phase * 1.3)
                
                let r = baseR * bump
                pts.append(CGPoint(x: c.x + r * cos(t), y: c.y + r * sin(t)))
            }
            
            func cpline(_ p0: CGPoint, _ p1: CGPoint, _ p2: CGPoint, _ p3: CGPoint) -> (CGPoint, CGPoint) {
                let c1 = CGPoint(x: p1.x + (p2.x - p0.x) / 6.0,
                                 y: p1.y + (p2.y - p0.y) / 6.0)
                let c2 = CGPoint(x: p2.x - (p3.x - p1.x) / 6.0,
                                 y: p2.y - (p3.y - p1.y) / 6.0)
                return (c1, c2)
            }
            
            var path = Path()
            if let first = pts.first {
                path.move(to: first)
                for i in 0..<n {
                    let p0 = pts[(i - 1 + n) % n]
                    let p1 = pts[i]
                    let p2 = pts[(i + 1) % n]
                    let p3 = pts[(i + 2) % n]
                    let (c1, c2) = cpline(p0, p1, p2, p3)
                    path.addCurve(to: p2, control1: c1, control2: c2)
                }
                path.closeSubpath()
            }
            return path
        }
    }
    
    struct SparkleBurstCustom: View {
        var trigger: Bool
        
        private let holdSeconds: Double = 0.45   // time fully visible after burst
        private let fadeSeconds: Double = 0.30   // fade-out duration
        
        private static let system: VortexSystem = {
            var s = VortexSystem(tags: ["spark"])
            s.burstCount = 24
            s.lifespan = 0.75
            s.speed = 0.9
            s.speedVariation = 0.4
            s.angleRange = .degrees(360)
            s.size = 0.6
            return s
        }()
        
        @State private var visible = false
        @State private var generation = 0
        
        var body: some View {
            VortexViewReader { proxy in
                VortexView(BlobPet.SparkleBurstCustom.system) {
                    Text("✨")
                        .font(.system(size: 16))
                        .tag("spark")
                }
                .allowsHitTesting(false)
                .opacity(visible ? 1 : 0)
                .animation(.easeOut(duration: fadeSeconds), value: visible)
                .onChange(of: trigger) { _, isOn in
                    guard isOn else { return }
                    generation += 1
                    let current = generation
                    
                    visible = true
                    proxy.burst()
                    // hold, then fade out (and ignore if a newer burst happened)
                    DispatchQueue.main.asyncAfter(deadline: .now() + holdSeconds) {
                        guard current == generation else { return }
                        withAnimation(.easeOut(duration: fadeSeconds)) {
                            visible = false
                        }
                    }
                }
            }
        }
    }
    
    private var accessibleDescription: String {
        switch mood {
        case .ecstatic:   return "Ecstatic blob"
        case .superHappy: return "Very happy blob"
        case .happy:      return "Happy blob"
        case .neutral:    return "Neutral blob"
        case .sad:        return "Sad blob"
        case .superSad:   return "Very sad blob"
        case .zombie:     return "Zombie blob"
        }
    }
}

#Preview("Rainbow + Ecstatic") {
    ZStack {
        WeatherBackground(state: .rainbow)
        BlobPet(mood: .ecstatic)
    }
}

#Preview("Sunny + SuperHappy") {
    ZStack {
        WeatherBackground(state: .sunny)
        BlobPet(mood: .superHappy)
    }
}

#Preview("Rainy + Sad") {
    ZStack {
        WeatherBackground(state: .rainy)
        BlobPet(mood: .sad)
    }
}

#Preview("Cloudy + Neutral") {
    ZStack {
        WeatherBackground(state: .cloudy)
        BlobPet(mood: .neutral)
    }
}

#Preview("MostlySunny + Happy") {
    ZStack {
        WeatherBackground(state: .mostlySunny)
        BlobPet(mood: .happy)
    }
}

#Preview("Thunder + SuperSad") {
    ZStack {
        WeatherBackground(state: .thunder)
        BlobPet(mood: .superSad)
    }
}

#Preview("Windy + Zombie") {
    ZStack {
        WeatherBackground(state: .thunder)
        BlobPet(mood: .zombie)
    }
}
