import XCTest
import SwiftData
@testable import SecretSnap

/// Verifies the time-based self-destruct pipeline:
///   1. `AppConfig.expiresAt` math is correct (importedAt + days × 86_400_000 ms)
///   2. `PhotoItem.isExpired` flips to true at the right boundary
///   3. `ContentExpirationService.purgeExpired` deletes only expired items
///
/// Use `AppConfig.minCaptureValidityDays` (= 1) to validate the
/// minimum setting; the test does not need to sleep a real day.
@MainActor
final class ContentExpirationTests: XCTestCase {
    private var modelContainer: ModelContainer!
    private var modelContext: ModelContext!

    override func setUp() async throws {
        let schema = Schema([PhotoItem.self, AlbumItem.self, AlbumPhotoRef.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        modelContainer = try ModelContainer(for: schema, configurations: [config])
        modelContext = ModelContext(modelContainer)
    }

    override func tearDown() async throws {
        modelContainer = nil
        modelContext = nil
    }

    // MARK: - Layer 1.1: pure date math

    func testExpiresAt_AddsDaysInMilliseconds() {
        let now: TimeInterval = 1_700_000_000_000 // 2023-11-14 in ms
        let oneDay = AppConfig.expiresAt(importedAtMs: now, validityDays: 1)!
        XCTAssertEqual(oneDay - now, 86_400_000, accuracy: 0.001)

        let sevenDays = AppConfig.expiresAt(importedAtMs: now, validityDays: 7)!
        XCTAssertEqual(sevenDays - now, 7 * 86_400_000, accuracy: 0.001)
    }

    func testExpiresAt_PermanentReturnsNil() {
        let now: TimeInterval = 1_700_000_000_000
        XCTAssertNil(AppConfig.expiresAt(importedAtMs: now, validityDays: AppConfig.permanentCaptureValidityDays))
    }

    func testExpiresAt_ClampsToAllowedRange() {
        let now: TimeInterval = 1_700_000_000_000
        // Below minimum (non-zero) → clamped up to 1 day
        let below = AppConfig.expiresAt(importedAtMs: now, validityDays: -5)!
        XCTAssertEqual(below - now, 86_400_000, accuracy: 0.001)
        // Above maximum → clamped down to 720 days
        let above = AppConfig.expiresAt(importedAtMs: now, validityDays: 10_000)!
        XCTAssertEqual(above - now, 720 * 86_400_000, accuracy: 0.001)
    }

    func testClampCaptureValidityDays_AllowsPermanentSentinel() {
        XCTAssertEqual(AppConfig.clampCaptureValidityDays(AppConfig.permanentCaptureValidityDays), 0)
    }

    // MARK: - Layer 1.2: isExpired boundary

    func testPhotoItem_IsExpired_FalseWhenNotSet() {
        let photo = PhotoItem(
            uuid: "p1", fileName: "f.jpg",
            importedAt: 0, type: .jpeg,
            size: 0, lastModified: nil,
            expiresAt: nil
        )
        XCTAssertFalse(photo.isExpired)
    }

    func testPhotoItem_IsExpired_FalseWhenInFuture() {
        let future: TimeInterval = Date().timeIntervalSince1970 * 1000 + 60_000 // +60s
        let photo = PhotoItem(
            uuid: "p2", fileName: "f.jpg",
            importedAt: 0, type: .jpeg,
            size: 0, lastModified: nil,
            expiresAt: future
        )
        XCTAssertFalse(photo.isExpired)
    }

    func testPhotoItem_IsExpired_TrueAtBoundary() {
        let past: TimeInterval = Date().timeIntervalSince1970 * 1000 - 1 // -1ms
        let photo = PhotoItem(
            uuid: "p3", fileName: "f.jpg",
            importedAt: 0, type: .jpeg,
            size: 0, lastModified: nil,
            expiresAt: past
        )
        XCTAssertTrue(photo.isExpired, "Boundary should flip isExpired")
    }

    // MARK: - Layer 1.3: purgeExpired deletes only expired

    func testPurgeExpired_RemovesOnlyExpiredItems() throws {
        let now = Date().timeIntervalSince1970 * 1000

        // 3 photos: 1 expired, 1 fresh, 1 no-expiry
        try makePhoto(uuid: "fresh", expiresAt: now + 86_400_000)
        try makePhoto(uuid: "none", expiresAt: nil)
        try makePhoto(uuid: "stale", expiresAt: now - 1)

        let deleted = try ContentExpirationService.purgeExpired(modelContext: modelContext)
        XCTAssertEqual(deleted, 1)

        let remaining = try modelContext.fetch(FetchDescriptor<PhotoItem>())
            .map(\.uuid)
            .sorted()
        XCTAssertEqual(remaining, ["fresh", "none"], "Only the expired item should be deleted")
    }

    func testPurgeExpired_ReturnsZeroWhenNothingExpires() throws {
        let now = Date().timeIntervalSince1970 * 1000
        try makePhoto(uuid: "a", expiresAt: now + 60_000)
        try makePhoto(uuid: "b", expiresAt: nil)
        let deleted = try ContentExpirationService.purgeExpired(modelContext: modelContext)
        XCTAssertEqual(deleted, 0)
    }

    // MARK: - Helpers

    private func makePhoto(uuid: String, expiresAt: TimeInterval?) throws {
        let photo = PhotoItem(
            uuid: uuid, fileName: "\(uuid).jpg",
            importedAt: 0, type: .jpeg,
            size: 0, lastModified: nil,
            expiresAt: expiresAt
        )
        modelContext.insert(photo)
        try modelContext.save()
    }
}