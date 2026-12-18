import Foundation

enum AppConfiguration {
    static let appName = "ShosFruits"
    static let developerHandle = "t.me/voodynn"
    static let appGroupIdentifier = SharedAppGroup.identifier

    static var marketingVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0"
    }

    static var buildNumber: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }
}
