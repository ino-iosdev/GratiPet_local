//
//  TombstoneView.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/24/25.
//

import SwiftUI

struct TombstoneView: View {
    var body: some View {
        GeometryReader { g in
            let s = min(g.size.width, g.size.height)        // base size
            let stoneSize = s * 0.6                         // tombstone emoji size
            let itemSize  = s * 0.18                        // flowers/candles size
            let rowOffset = s * 0.30                        // how far down the bottom items sit

            ZStack {
                // Tombstone
                Text("🪦")
                    .font(.system(size: stoneSize))
                    .shadow(radius: s * 0.02)

                // Candles: left & right (symmetrical)
                HStack {
                    Text("🕯️").font(.system(size: itemSize))
                    Spacer()
                    Text("🕯️").font(.system(size: itemSize))
                }
                .padding(.horizontal, s * 0.10)
                .offset(y: rowOffset * 0.9)

                // 3 flowers in one row
                HStack(spacing: s * 0.03) {
                    Text("💐"); Text("💐"); Text("💐")
                }
                .font(.system(size: itemSize))
                .offset(y: rowOffset * 1.3)
            }
            .frame(width: g.size.width, height: g.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

#Preview {
    TombstoneView()
}
