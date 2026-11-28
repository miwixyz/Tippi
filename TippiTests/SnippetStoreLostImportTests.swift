import XCTest
@testable import Tippi

/// Imports whose data is gone. Kept apart from `SnippetStoreTests` only for
/// file length; same isolation: temp directory, throwaway defaults suite and
/// throwaway Keychain service, never Michael's real installation.
@MainActor
final class SnippetStoreLostImportTests: XCTestCase {
    private var tempDir: URL!
    private var keychainService: String!
    private let suites = ThrowawayDefaults()

    override func setUpWithError() throws {
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        keychainService = "com.tippi.app.test.snippet-approval.\(UUID().uuidString)"
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDir)
        SnippetApprovalSigner.revokeAllApprovals(service: keychainService)
        suites.removeAll()
    }

    /// Real 2026-11-28 (MacBook): ImportedSnippets.json was gone while
    /// `importedFilePaths` still listed both Espanso files. Tippi knew no
    /// trigger at all, the files were hidden from import, and every ":" word
    /// offered emojis only — with nothing on screen saying why.
    func testMissingImportedFileReleasesSourceFilesAndSaysSo() throws {
        try """
        matches:
          - trigger: ":a"
            replace: "A"
        """.write(to: tempDir.appendingPathComponent("a.yml"), atomically: true, encoding: .utf8)
        let defaults = suites.make()
        let store = SnippetStore(appSupportRoot: tempDir, userDefaults: defaults, keychainService: keychainService)
        store.isEnabled = true
        store.matchDirectory = tempDir
        store.importFile(store.espansoFiles[0])
        XCTAssertTrue(store.espansoFiles.isEmpty)
        XCTAssertTrue(store.lostImportPaths.isEmpty, "a normal import must not raise the hint")

        try FileManager.default.removeItem(at: tempDir.appendingPathComponent("Tippi/ImportedSnippets.json"))

        let relaunched = SnippetStore(appSupportRoot: tempDir, userDefaults: defaults, keychainService: keychainService)
        relaunched.isEnabled = true
        relaunched.matchDirectory = tempDir
        XCTAssertEqual(relaunched.espansoFiles.map { $0.url.lastPathComponent }, ["a.yml"],
                       "the file must be offered for import again, not stay hidden")
        XCTAssertEqual(relaunched.lostImportPaths.map { URL(fileURLWithPath: $0).lastPathComponent }, ["a.yml"],
                       "the loss must be shown, not only fixed silently")

        relaunched.importFile(relaunched.espansoFiles[0])
        XCTAssertTrue(relaunched.lostImportPaths.isEmpty, "re-importing clears the hint")
        XCTAssertEqual(relaunched.activeTriggers(), [":a"])
    }

    /// Deleting every imported snippet leaves an empty file, not a missing one —
    /// that is a choice, not a loss, and must not raise the hint.
    func testEmptyImportedFileIsNotReportedAsLost() throws {
        try """
        matches:
          - trigger: ":a"
            replace: "A"
        """.write(to: tempDir.appendingPathComponent("a.yml"), atomically: true, encoding: .utf8)
        let defaults = suites.make()
        let store = SnippetStore(appSupportRoot: tempDir, userDefaults: defaults, keychainService: keychainService)
        store.matchDirectory = tempDir
        store.importFile(store.espansoFiles[0])
        store.removeImportedSnippet(store.importedSnippets[0])

        let relaunched = SnippetStore(appSupportRoot: tempDir, userDefaults: defaults, keychainService: keychainService)
        XCTAssertTrue(relaunched.lostImportPaths.isEmpty)
    }
}
