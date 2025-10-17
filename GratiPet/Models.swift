//
//  Models.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/5/25.
//

import SwiftData
import Foundation

enum EntryType: String, Codable, CaseIterable, Identifiable {
    case gratitude, complaint
    var id: String { rawValue }

    var points: Int {
        switch self {
        case .gratitude:
            return 1
        case .complaint:
            return -2
        }
    }
    
    var label: String {
        switch self {
        case .gratitude: return "Gratitude"
        case .complaint: return "Complaint"
        }
    }
    
    var systemImage: String {
        switch self {
        case .gratitude: return "heart.fill"
        case .complaint: return "cloud.rain.fill"
        }
    }
}

@Model
final class Entry {
    @Attribute(.unique) var id: UUID
    var createdDate: Date
    var type: EntryType
    var text: String
    
    init(
        id: UUID = UUID(),
        createdDate: Date = .now,
        type: EntryType,
        text: String
    ) {
        self.id = id
        self.createdDate = createdDate
        self.type = type
        self.text = text
    }
}
