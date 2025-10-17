//
//  ThunderStormBackground.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/12/25.
//

import SwiftUI
import Vortex

struct ThunderStormBackground: View {
    var intense: Bool   // false = rainy, true = thunder
    @State private var flash = false
    
    private static let lightRain: VortexSystem = {
        var system = VortexSystem.rain.makeUniqueCopy()
        system.speed = 0.6       // slower
        system.birthRate = 50      // fewer drops
        system.lifespan = 2.2
        system.stretchFactor = 2
        return system
    }()
    
    private static let heavyRain: VortexSystem = {
        var system = VortexSystem.rain.makeUniqueCopy()
        system.speed = 0.8         // faster
        system.birthRate = 80     // denser
        system.lifespan = 2.2
        system.stretchFactor = 12
        return system
    }()
    
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(colors: [.indigo.opacity(0.9), .black.opacity(0.9)],
                           startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            
            // Rain layer
            VortexView(intense ? Self.heavyRain : Self.lightRain) {
                Capsule()
                    .fill(.white)
                    .frame(width: 7)
                    .tag("circle") //
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .opacity(intense ? 0.55 : 0.60)
            
            // Occasional screen flash
            Color.white
                .opacity(intense && flash ? 0.55 : 0)
                .blendMode(.screen)
                .ignoresSafeArea()
        }
        .onAppear { if intense { scheduleFlash() } }
        .onChange(of: intense, initial: true) {oldValue, newValue in
            if newValue {
                scheduleFlash()
            } else {
                flash = false
            }
        }
    }
    
    private func scheduleFlash() {
        guard intense else { return }
        let wait = [2.0, 4.0, 6.0].randomElement()!
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) {
            // check if it's thunder condition
            guard intense else { return }
            // ramp up - rise
            withAnimation(.easeIn(duration: 0.02)) { flash = true }
            // hold
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                // ramp down - fall
                withAnimation(.easeOut(duration: 0.15)) { flash = false }
                scheduleFlash() // queue the next one
            }
        }
    }
}


#Preview("Rain") {
    ThunderStormBackground(intense: false)
}

#Preview("Thunder") {
    ThunderStormBackground(intense: true)
}
