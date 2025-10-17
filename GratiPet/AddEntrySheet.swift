//
//  AddEntrySheet.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/6/25.
//

import SwiftUI

struct AddEntrySheet: View {
    let type: EntryType
    var onSave: (String) -> Void

    @State private var text: String = ""
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool
    
    private var placeholder: String {
            type == .gratitude ? "I'm grateful for…" : "I'm frustrated by…"
        }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(type == .gratitude ? "New Gratitude" : "New Complaint",
                  systemImage: type == .gratitude ? "heart.fill" : "cloud.rain.fill")
                .font(.headline)
                .padding(.top)
                .accessibilityHidden(true)

            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .font(.body)
                    .focused($isFocused)
                    .frame(minHeight: 140)
                    .padding(8)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(.secondary.opacity(0.25), lineWidth: 1)
                    )
                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(placeholder)
                        .foregroundStyle(.secondary)
                        .padding(.top, 14)
                        .padding(.leading, 14)
                        .allowsHitTesting(false)
                }
            }
            .accessibilityLabel(placeholder)
            .accessibilityHint("Type your \(type.rawValue) here.")
        }
        .padding()
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isFocused = true
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Save") { save() }
                    .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private func save() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let fallback = ( type == .gratitude ? "Small win today." : "Needed to vent.")
        onSave(trimmed.isEmpty ? fallback : trimmed)
        dismiss()
    }
}

#Preview {
    AddEntrySheet(type: .gratitude) { text in
        print("Preview saved with: \(text)")
    }
}
