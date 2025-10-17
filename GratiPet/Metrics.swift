//
//  Metrics.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/5/25.
//

import Foundation

struct Metrics {
    let points: Int
    let streakDays: Int
    let mood: Mood
    let weather: Weather
    
    enum Mood: CustomStringConvertible {
        case ecstatic, superHappy, happy, neutral, sad, superSad, zombie
        
        var description: String {
            switch self {
            case .ecstatic:   return "🥳 Ecstatic"
            case .superHappy: return "🤩 Super Happy"
            case .happy:      return "😊 Happy"
            case .neutral:    return "😐 Neutral"
            case .sad:        return "😢 Sad"
            case .superSad:   return "😭 Super Sad"
            case .zombie:     return "👻 Zombie"
            }
        }
    }
    
    enum Weather: CustomStringConvertible {
        case rainbow, sunny, mostlySunny, cloudy, rainy, thunder
        
        var description: String {
            switch self {
            case .rainbow:     return "🌈 Rainbow"
            case .sunny:       return "☀️ Sunny"
            case .mostlySunny: return "🌤️ Mostly Sunny"
            case .cloudy:      return "☁️ Cloudy"
            case .rainy:       return "🌧️ Rainy"
            case .thunder:     return "⛈️ Thunderstorm"
            }
        }
    }
    
    enum PetStatus: String {
        case toxicPositivity = "👼 Your Pet is happily drowned in toxic positivity" // points >= 3
        case amazingSpirit = "🌟 Your Pet is in amazing spirit"      // points = 2
        case doingFine     = "🙂 Your Pet is fine but could be better"           // points = 1
        case hangry        = "🍜 Your Pet is hangry"              // points = 0
        case needsLove     = "💛 Your Pet needs a little love"    // points = -1
        case barelyHanging = "💔 Your poor Pet is barely breathing" // points = -2
        case dead          = "🪦 RIP...Your was a good Pet — resurrect with gratitude" // points <= -3
    }
    
    var petStatus: PetStatus {
        switch points {
        case 3...:  return .toxicPositivity
        case 2:     return .amazingSpirit
        case 1:     return .doingFine
        case 0:     return .hangry
        case -1:    return .needsLove
        case -2:    return .barelyHanging
        default:    return .dead
        }
    }
    
    static func compute(from entries: [Entry]) -> Metrics {
        // Calculate points
        var totalPoints = 0
        for entry in entries {
            totalPoints = totalPoints + entry.type.points
        }
        let points = totalPoints
        
        // Streak (consecutive days with >=1 gratitude starting today)
        let groupedByDay = Dictionary(grouping: entries) {
            Calendar.current.startOfDay(for: $0.createdDate)
        }
        
        func hadGratitude(on day: Date) -> Bool {
            (groupedByDay[day] ?? []).contains { $0.type == .gratitude }
        }
        
        var streak = 0
        let today = Calendar.current.startOfDay(for: Date())
        
        for i in 0..<30 {
            guard let day = Calendar.current.date(byAdding: .day, value: -i, to: today) else { break }
            
            if hadGratitude(on: day) {
                streak += 1
            } else {
                break
            }
        }
        
        // Mood and Weather thresholds
        let mood: Mood
        let weather: Weather
        switch points {
        case 3...:  mood = .ecstatic;   weather = .rainbow
        case 2:     mood = .superHappy; weather = .sunny
        case 1:     mood = .happy;      weather = .mostlySunny
        case 0:     mood = .neutral;    weather = .cloudy
        case -1:    mood = .sad;        weather = .rainy
        case -2:    mood = .superSad;   weather = .thunder
        default:    mood = .zombie;     weather = .thunder
        }
        
        return Metrics(points: points, streakDays: streak, mood: mood, weather: weather)
    }
}

extension Metrics {
    func withOverriddenPoints(_ p: Int) -> Metrics {
        let mood: Mood
        let weather: Weather
        switch p {
        case 3...: mood = .ecstatic;   weather = .rainbow
        case 2:    mood = .superHappy; weather = .sunny
        case 1:    mood = .happy;      weather = .mostlySunny
        case 0:    mood = .neutral;    weather = .cloudy
        case -1:   mood = .sad;        weather = .rainy
        case -2:   mood = .superSad;   weather = .thunder
        default:   mood = .zombie;     weather = .thunder
        }
        return Metrics(points: p, streakDays: streakDays, mood: mood, weather: weather)
    }
}
