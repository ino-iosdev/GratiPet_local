//
//  GratiPetApp.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/5/25.
//

import SwiftUI
import SwiftData

@main
struct GratiPetApp: App {
    init() {
        // Put the version tracking code here
        if let buildString = Bundle.main.infoDictionary?["CFBundleVersion"] as? String,
           let currentBuild = Int(buildString) {
            
            let lastBuild = UserDefaults.standard.integer(forKey: "lastBuildLaunched")
            
            if lastBuild > 0 && currentBuild > lastBuild {
                // User updated from older version - do migration here
                print("Updated from build \(lastBuild) to \(currentBuild)")
                
                // Add your migration code here:
                // if lastBuild < 5 { /* migrate old data */ }
            }
            
            // Save current build for next time
            UserDefaults.standard.set(currentBuild, forKey: "lastBuildLaunched")
        }
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Entry.self)
    }
}
