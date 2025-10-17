//
//  AppVersionManager.swift
//  GratiPet
//
//  Created by Ino Yang Popper on 9/16/25.
//

import Foundation

class AppVersionManager {
    private let userDefaults = UserDefaults.standard
    private let lastBuildKey = "lastBuildLaunched"
    
    // MARK: - Public Interface
    
    /// Call this method in your AppDelegate or SceneDelegate to handle version migrations
    func checkAndHandleVersionMigration() {
        let currentBuild = getCurrentBuildNumber()
        let lastBuild = getLastBuildLaunched()
        
        if lastBuild == 0 {
            // First launch
            handleFirstLaunch(currentBuild: currentBuild)
        } else if currentBuild > lastBuild {
            // App was updated
            handleAppUpdate(from: lastBuild, to: currentBuild)
        }
        
        // Update the stored build number
        saveCurrentBuildNumber(currentBuild)
    }
    
    // MARK: - Private Methods
    
    private func getCurrentBuildNumber() -> Int {
        guard let buildString = Bundle.main.infoDictionary?["CFBundleVersion"] as? String,
              let buildInteger = Int(buildString) else {
            print("⚠️ Warning: Could not retrieve build number from bundle")
            return 0
        }
        return buildInteger
    }
    
    private func getLastBuildLaunched() -> Int {
        return userDefaults.integer(forKey: lastBuildKey)
    }
    
    private func saveCurrentBuildNumber(_ buildNumber: Int) {
        userDefaults.set(buildNumber, forKey: lastBuildKey)
    }
    
    private func handleFirstLaunch(currentBuild: Int) {
        print("🎉 First app launch - Build \(currentBuild)")
        // Add any first-time setup code here
        performFirstLaunchSetup()
    }
    
    private func handleAppUpdate(from oldBuild: Int, to newBuild: Int) {
        print("🔄 App updated from build \(oldBuild) to \(newBuild)")
        
        // Perform migrations for each version increment
        for version in (oldBuild + 1)...newBuild {
            performMigration(toBuild: version, fromBuild: oldBuild)
        }
    }
    
    // MARK: - Migration Logic
    
    private func performMigration(toBuild: Int, fromBuild: Int) {
        print("📦 Migrating to build \(toBuild)")
        
        switch toBuild {
        case 2:
            migrateToVersion2(fromBuild: fromBuild)
        case 3:
            migrateToVersion3(fromBuild: fromBuild)
        case 4:
            migrateToVersion4(fromBuild: fromBuild)
        // Add more cases as needed for future versions
        default:
            print("No specific migration needed for build \(toBuild)")
        }
    }
    
    // MARK: - Specific Migration Methods
    
    private func performFirstLaunchSetup() {
        // Set default values for first-time users
        userDefaults.set(true, forKey: "hasSeenOnboarding")
        userDefaults.set("defaultTheme", forKey: "selectedTheme")
        // Add other first-launch setup here
    }
    
    private func migrateToVersion2(fromBuild: Int) {
        // Example: Migrate old preference format
        if let oldPreference = userDefaults.object(forKey: "oldPreferenceKey") as? String {
            // Convert old string format to new format
            let newValue = convertOldStringToNewFormat(oldPreference)
            userDefaults.set(newValue, forKey: "newPreferenceKey")
            userDefaults.removeObject(forKey: "oldPreferenceKey")
        }
    }
    
    private func migrateToVersion3(fromBuild: Int) {
        // Example: Update data structure
        if let oldArray = userDefaults.array(forKey: "oldDataArray") as? [String] {
            // Convert array of strings to array of dictionaries
            let newArray = oldArray.map { ["name": $0, "isActive": true] }
            userDefaults.set(newArray, forKey: "newDataArray")
            userDefaults.removeObject(forKey: "oldDataArray")
        }
    }
    
    private func migrateToVersion4(fromBuild: Int) {
        // Example: Migrate user settings
        if fromBuild < 4 {
            // Convert old boolean setting to new enum-based setting
            let oldSetting = userDefaults.bool(forKey: "isAdvancedMode")
            let newSetting = oldSetting ? "advanced" : "basic"
            userDefaults.set(newSetting, forKey: "userModePreference")
            userDefaults.removeObject(forKey: "isAdvancedMode")
        }
    }
    
    // MARK: - Helper Methods
    
    private func convertOldStringToNewFormat(_ oldString: String) -> [String: Any] {
        // Example conversion logic
        return [
            "value": oldString,
            "timestamp": Date().timeIntervalSince1970,
            "version": 2
        ]
    }
    
    // MARK: - Public Utility Methods
    
    /// Get the current app version for display purposes
    func getCurrentAppVersion() -> String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
        let build = getCurrentBuildNumber()
        return "\(version) (\(build))"
    }
    
    /// Check if this is a fresh install
    func isFirstLaunch() -> Bool {
        return getLastBuildLaunched() == 0
    }
    
    /// Check if the app was recently updated
    func wasRecentlyUpdated() -> Bool {
        let currentBuild = getCurrentBuildNumber()
        let lastBuild = getLastBuildLaunched()
        return currentBuild > lastBuild && lastBuild > 0
    }
}

// MARK: - Usage Example

/*
// In your AppDelegate.swift or SceneDelegate.swift:

import UIKit

class AppDelegate: UIResponder, UIApplicationDelegate {
    
    let versionManager = AppVersionManager()
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Handle version migration early in app launch
        versionManager.checkAndHandleVersionMigration()
        
        // Continue with other app setup...
        
        return true
    }
}

// Optional: Use in your main view controller to show update messages
class ViewController: UIViewController {
    
    let versionManager = AppVersionManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if versionManager.wasRecentlyUpdated() {
            showUpdateMessage()
        }
    }
    
    private func showUpdateMessage() {
        let alert = UIAlertController(
            title: "App Updated!",
            message: "Thanks for updating to version \(versionManager.getCurrentAppVersion()). Check out the new features!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
*/
