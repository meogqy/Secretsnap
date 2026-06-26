import XCTest
@testable import SecretSnap

@MainActor
final class VaultFunctionalTests: XCTestCase {
    private let password = "VaultTest99!"

    override func setUp() async throws {
        VaultService.shared.resetAll()
        VaultFileStorage.shared.deleteAll(scope: .primary)
        VaultFileStorage.shared.deleteAll(scope: .decoy)
    }

    func testCreateAndUnlockPrimaryVault() async throws {
        XCTAssertFalse(VaultService.shared.canUnlock())
        try await VaultService.shared.create(request: .password(password))
        XCTAssertTrue(VaultService.shared.canUnlock())

        let (session, scope) = try await VaultService.shared.unlock(request: .password(password))
        XCTAssertEqual(scope, .primary)
        XCTAssertEqual(session.vmk.count, 32)
    }

    func testWrongPasswordRejected() async throws {
        try await VaultService.shared.create(request: .password(password))
        do {
            _ = try await VaultService.shared.unlock(request: .password("bad-password"))
            XCTFail("Expected invalid password")
        } catch {
            XCTAssertTrue(error is CryptoError)
        }
    }

    func testDecoyPasswordUsesSeparateScope() async throws {
        try await VaultService.shared.create(request: .password(password))
        try await VaultService.shared.create(request: .decoyPassword("DecoyPass88!"))

        let (_, primaryScope) = try await VaultService.shared.unlock(request: .password(password))
        XCTAssertEqual(primaryScope, .primary)

        let (_, decoyScope) = try await VaultService.shared.unlock(request: .password("DecoyPass88!"))
        XCTAssertEqual(decoyScope, .decoy)
    }
}
