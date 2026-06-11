import Foundation
import SwiftData

/// Migrate a legacy Photok vault to the current v2 AES-CBC format.
///
/// On Android this is triggered by `LegacyEncryptionMigrator` after the user
/// unlocks. On iOS we expose a one-shot entry point that, given the
/// password, decrypts all `.photok` files and re-encrypts them with VMK.
@MainActor
final class LegacyMigrationService {
    static let shared = LegacyMigrationService()
    private let storage = VaultFileStorage.shared

    private var vaultDirectory: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return appSupport.appendingPathComponent("vault", isDirectory: true)
    }

    /// Returns the number of files migrated. Files that fail decryption are skipped.
    func migrateLegacyFiles(password: String, vmk: Data) throws -> Int {
        let fm = FileManager.default
        let vaultURL = vaultDirectory
        guard fm.fileExists(atPath: vaultURL.path) else { return 0 }

        let legacyFiles = try fm.contentsOfDirectory(at: vaultURL, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "photok" }

        var count = 0
        for fileURL in legacyFiles {
            do {
                let legacyData = try Data(contentsOf: fileURL)
                let plain = try LegacyCryptoEngine.decrypt(data: legacyData, password: password)
                var iv = Data(count: CryptoConstants.ivSize)
                _ = iv.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, CryptoConstants.ivSize, $0.baseAddress!) }
                let encrypted = try AESCBC.encrypt(data: plain, key: vmk, iv: iv)
                let newName = fileURL.deletingPathExtension().lastPathComponent + CryptoConstants.cryptExtension
                try encrypted.write(to: storage.fileURL(for: newName), options: [.completeFileProtection])
                try fm.removeItem(at: fileURL)
                count += 1
            } catch {
                continue
            }
        }
        return count
    }

    /// Check if the vault contains any legacy `.photok` files.
    func hasLegacyFiles() -> Bool {
        let fm = FileManager.default
        guard let contents = try? fm.contentsOfDirectory(at: vaultDirectory, includingPropertiesForKeys: nil) else {
            return false
        }
        return contents.contains { $0.pathExtension == "photok" }
    }
}
