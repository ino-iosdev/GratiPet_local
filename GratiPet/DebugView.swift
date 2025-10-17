//
//  DebugView.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/13/25.
//

import SwiftUI
import UIKit

struct DebugView: View {
    let metrics: Metrics
    let entries: [Entry]

    // Everything testers need in one pasteable blob
    private var debugDump: String {
        let header = "GratiPet Debug — " +
        Date().formatted(date: .numeric, time: .shortened)

        let lines: [String] =
        [
            header,
            "mood: \(metrics.mood.description)",
            "weather: \(metrics.weather.description)",
            "points: \(metrics.points)",
            "petStatus: \(metrics.petStatus.rawValue)",
            "entries: \(entries.count)",
            "streakDays: \(metrics.streakDays)",
            "",
            "Recent entries:"
        ]
        + entries.prefix(10).map {
            "\($0.createdDate.formatted(date: .abbreviated, time: .shortened)) • \($0.type.rawValue): \($0.text)"
        }

        return lines.joined(separator: "\n")
    }

    var body: some View {
        ScrollView {
            Text(debugDump)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle("Debug")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button("Copy") {
                    UIPasteboard.general.string = debugDump
                }
                ShareLink(item: debugDump) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
    }
}

#Preview("Sample Debug Panel") {
    // Sample data for the preview (no SwiftData container needed here)
    let sampleEntries = [
        Entry(type: .gratitude, text: "Coffee with a friend"),
        Entry(type: .complaint, text: "Bus was late"),
        Entry(type: .gratitude, text: "Sunset walk")
    ]
    let sampleMetrics = Metrics.compute(from: sampleEntries)

    return NavigationStack {
        DebugView(metrics: sampleMetrics, entries: sampleEntries)
    }
}
