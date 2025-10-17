//
//  ThunderOverlay.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/12/25.
//

import SwiftUI
import Vortex

struct ThunderOverlay: View {
    let trigger: Int

    @State private var flashLevel = 0.0
    @State private var dimLevel   = 0.0

    var body: some View {
        ZStack {
            // Background dim so the flash pop
            Rectangle()
                .fill(.black)
                .opacity(dimLevel)
                .blendMode(.multiply)
                .ignoresSafeArea()

            // Screen flash
            Rectangle()
                .fill(.white)
                .opacity(flashLevel)
                .blendMode(.screen)
                .ignoresSafeArea()
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onChange(of: trigger) { flash() }
    }

    private func flash() {
        withAnimation(.easeIn(duration: 0.04)) {
            dimLevel = 0.22
            flashLevel = 0.95
        }
        withAnimation(.easeOut(duration: 0.6)) {
            dimLevel = 0.0
            flashLevel = 0.0
        }
    }
}

#Preview {
    ThunderOverlay(trigger: 1)
}
