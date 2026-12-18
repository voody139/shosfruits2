import Foundation

enum FileManagerServiceError: Error {
    case alreadyExists
    case operationFailed
}

enum FileManagerService {
    static func createFolder(named name: String, in directory: URL) throws {
        let destination = directory.appendingPathComponent(name, isDirectory: true)
        guard !FileManager.default.fileExists(atPath: destination.path) else {
            throw FileManagerServiceError.alreadyExists
        }
        try FileManager.default.createDirectory(at: destination, withIntermediateDirectories: false)
    }

    static func rename(_ url: URL, to newName: String) throws {
        let destination = url.deletingLastPathComponent().appendingPathComponent(newName)
        try FileManager.default.moveItem(at: url, to: destination)
    }

    static func delete(_ url: URL) throws {
        try FileManager.default.removeItem(at: url)
    }

    static func copy(_ url: URL, to directory: URL) throws {
        let destination = directory.appendingPathComponent(url.lastPathComponent)
        try FileManager.default.copyItem(at: url, to: destination)
    }

    static func move(_ url: URL, to directory: URL) throws {
        let destination = directory.appendingPathComponent(url.lastPathComponent)
        try FileManager.default.moveItem(at: url, to: destination)
    }

    static func importFile(from sourceURL: URL, into directory: URL) throws {
        guard sourceURL.startAccessingSecurityScopedResource() else {
            throw FileManagerServiceError.operationFailed
        }
        defer { sourceURL.stopAccessingSecurityScopedResource() }
        let destination = directory.appendingPathComponent(sourceURL.lastPathComponent)
        if FileManager.default.fileExists(atPath: destination.path) {
            try FileManager.default.removeItem(at: destination)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destination)
    }
}
