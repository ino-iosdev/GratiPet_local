//
//  QuoteView.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/7/25.
//

import SwiftUI

struct QuoteView: View {
    let quote: Quote
    
    var body: some View {
        VStack(spacing: 8) {
            Text("“\(quote.quoteText)”")
                .font(.body)
                .italic()
                .minimumScaleFactor(0.8)
                .multilineTextAlignment(.leading)

            HStack {
                Spacer()
                Text("— \(quote.author)")
                    .font(.footnote)
                    .fontWeight(.bold)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}

#Preview {
    QuoteView(quote: Quote(quoteText: "The only way to do great work is to love what you do.", author: "Steve Jobs"))
        .padding()
}
