//
//  Quote.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/7/25.
//

import Foundation

struct Quote: Decodable {
    let quoteText: String
    let author: String
    
    enum CodingKeys: String, CodingKey {
        case quoteText = "q"
        case author = "a"
    }
    
    static func fetch() async -> Quote? {
        do {
            let url = URL(string: "https://zenquotes.io/api/random")!
            let (data, _) = try await URLSession.shared.data(from: url)
            let downloadedQuotes = try JSONDecoder().decode([Quote].self, from: data)
            return downloadedQuotes.first
        } catch {
            print("Download failed")
            return nil
        }
    }
}


