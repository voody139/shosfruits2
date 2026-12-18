import Foundation
import CryptoKit

enum HashAlgorithm: String, CaseIterable, Identifiable {
    case sha256 = "SHA-256"
    case sha384 = "SHA-384"
    case sha512 = "SHA-512"
    case md5 = "MD5 (legacy)"

    var id: String { rawValue }
}

enum HashService {
    static func hash(_ text: String, algorithm: HashAlgorithm) -> String {
        let data = Data(text.utf8)
        switch algorithm {
        case .sha256:
            return SHA256.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        case .sha384:
            return SHA384.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        case .sha512:
            return SHA512.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        case .md5:
            return Insecure.MD5.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        }
    }

    static func hash(fileAt url: URL, algorithm: HashAlgorithm) -> String? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        switch algorithm {
        case .sha256:
            return SHA256.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        case .sha384:
            return SHA384.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        case .sha512:
            return SHA512.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        case .md5:
            return Insecure.MD5.hash(data: data).compactMap { String(format: "%02x", $0) }.joined()
        }
    }
}
