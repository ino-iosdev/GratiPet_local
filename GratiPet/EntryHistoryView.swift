//
//  EntryHistoryView.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/6/25.
//

import SwiftUI
import SwiftData

struct EntryHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Entry.createdDate, order: .reverse) private var entries: [Entry]
    
    enum Sort: String, CaseIterable, Identifiable {
        case dateNewest = "Date (Newest)"
        case dateOldest = "Date (Oldest)"
        case gratitudeFirst = "Gratitude First"
        case complaintFirst = "Complaint First"
        var id: String { rawValue }
    }
    
    @State private var sort: Sort = .dateNewest
    @Environment(\.modelContext) private var modelContext
    @State private var editMode: EditMode = .inactive
    @State private var selection = Set<UUID>()
    
    private var isEditing: Bool { editMode == .active }
    
    private var sorted: [Entry] {
        switch sort {
        case .dateNewest:
            return entries.sorted { $0.createdDate > $1.createdDate }
        case .dateOldest:
            return entries.sorted { $0.createdDate < $1.createdDate }
        case .gratitudeFirst:
            return entries.sorted {
                ($0.type == .gratitude ? 0 : 1, $0.createdDate) <
                    ($1.type == .gratitude ? 0 : 1, $1.createdDate)
            }
        case .complaintFirst:
            return entries.sorted {
                ($0.type == .complaint ? 0 : 1, $0.createdDate) <
                    ($1.type == .complaint ? 0 : 1, $1.createdDate)
            }
        }
    }
    
    var body: some View {
            VStack {
                Menu {
                    ForEach(Sort.allCases) { option in
                        Button(action: { sort = option }) {
                            Text(option.rawValue)
                            if sort == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text("Sort: \(sort.rawValue)")
                            .lineLimit(1)
                            .truncationMode(.tail)
                        Image(systemName: "chevron.down")
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial)
                    .cornerRadius(8)
                }
                .padding(.horizontal)
                .padding(.top)
                .accessibilityLabel("Sort Options")
                .accessibilityHint("Current sorting is by \(sort.rawValue). Tap to change.")
                
                List(selection: $selection) {
                    ForEach(sorted) { e in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Image(systemName: e.type == .gratitude ? "heart.fill" : "cloud.rain.fill")
                                    .foregroundStyle(e.type == .gratitude ? .pink : .blue)
                                Text(e.type == .gratitude ? "Gratitude" : "Complaint")
                                    .font(.headline)
                                Spacer()
                                Text(e.createdDate.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(e.text)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(e.type.rawValue). \(e.text). On \(e.createdDate.formatted(date: .abbreviated, time: .shortened))")
                        .tag(e.id)
                    }
                    .onDelete(perform: deleteEntries)
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("History")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(isEditing ? "Done" : "Edit") {
                        if isEditing {
                            editMode = .inactive
                            dismiss()
                        } else {
                            editMode = .active
                        }
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                        if isEditing && !selection.isEmpty {
                            Button(role: .destructive) {
                                deleteSelected()
                            } label: {
                                Label("Delete (\(selection.count))", systemImage: "trash")
                            }
                            .accessibilityLabel("Delete \(selection.count) selected item\(selection.count == 1 ? "" : "s")")
                        }
                    }
                }
            .toolbarRole(.editor)
            .environment(\.editMode, $editMode)
    }

private func deleteEntries(at offsets: IndexSet) {
    for index in offsets {
        let entry = sorted[index]
        modelContext.delete(entry)
    }
    try? modelContext.save()
}

private func deleteSelected() {
    guard !selection.isEmpty else { return }
    
    for entry in entries where selection.contains(entry.id) {
        modelContext.delete(entry)
    }
    try? modelContext.save()
    selection.removeAll()
}

}

#Preview {
    do {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Entry.self, configurations: config)
        
        let ctx = container.mainContext
        ctx.insert(Entry(type: .gratitude, text: "Coffee with a friend"))
        ctx.insert(Entry(type: .complaint, text: "Bus was late"))
        ctx.insert(Entry(type: .gratitude, text: "Sunset walk"))
        try? ctx.save()
        
        return EntryHistoryView()
            .modelContainer(container)
    } catch {
        // Fallback so the preview still builds if something goes wrong
        return EntryHistoryView()
            .modelContainer(for: Entry.self, inMemory: true)
    }
}
