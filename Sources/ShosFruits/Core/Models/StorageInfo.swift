import Foundation

struct StorageInfo {
    let totalBytes: Int64
    let freeBytes: Int64

    var usedBytes: Int64 {
        max(totalBytes - freeBytes, 0)
    }

    var usedFraction: Double {
        guard totalBytes > 0 else { return 0 }
        return Double(usedBytes) / Double(totalBytes)
    }
}

struct AppFileEntry: Identifiable {
    let id: String
    let name: String
    let url: URL
    let sizeBytes: Int64
    let isDirectory: Bool
    let modifiedAt: Date
}
