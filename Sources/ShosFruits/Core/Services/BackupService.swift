import Foundation

enum BackupServiceError: Error {
    case encodingFailed
    case decodingFailed
    case writeFailed
    case readFailed
}

enum BackupService {
    static func backupsDirectory() -> URL {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Backups", isDirectory: true)
        if !FileManager.default.fileExists(atPath: directory.path) {
            try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        }
        return directory
    }

    static func exportSnapshot(_ snapshot: BackupSnapshot) throws -> URL {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(snapshot) else {
            throw BackupServiceError.encodingFailed
        }

        let fileName = "ShosFruits-Backup-\(snapshot.id.uuidString).json"
        let destination = backupsDirectory().appendingPathComponent(fileName)
        do {
            try data.write(to: destination, options: .atomic)
            return destination
        } catch {
            throw BackupServiceError.writeFailed
        }
    }

    static func importSnapshot(from url: URL) throws -> BackupSnapshot {
        guard let data = try? Data(contentsOf: url) else {
            throw BackupServiceError.readFailed
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let snapshot = try? decoder.decode(BackupSnapshot.self, from: data) else {
            throw BackupServiceError.decodingFailed
        }
        return snapshot
    }

    static func listBackups() -> [AppFileEntry] {
        StorageService.listAppFiles(in: backupsDirectory())
    }
}
