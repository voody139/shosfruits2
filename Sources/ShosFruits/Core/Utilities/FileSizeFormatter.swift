import Foundation

enum FileSizeFormatter {
    private static let formatter: ByteCountFormatter = {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useAll]
        formatter.countStyle = .file
        return formatter
    }()

    static func string(fromBytes bytes: Int64) -> String {
        formatter.string(fromByteCount: bytes)
    }
}
