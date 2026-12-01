import XCTest
@testable import Tippi

/// Bausteinsuche (⌥⌘B): Sortierung, Filter und die Sicherheitsregel, dass
/// freigegebene Shell-Importe nicht über die Liste auslösbar sind
/// (docs/SECURE-DESIGN-bausteinsuche.md). Gleiche Isolation wie SnippetStoreTests.
@MainActor
final class SnippetSearchTests: XCTestCase {
    private var tempDir: URL!
    private var keychainService: String!
    private let suites = ThrowawayDefaults()

    override func setUpWithError() throws {
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        keychainService = "com.tippi.app.test.snippet-search.\(UUID().uuidString)"
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDir)
        SnippetApprovalSigner.revokeAllApprovals(service: keychainService)
        suites.removeAll()
    }

    private func makeStore() -> SnippetStore {
        let store = SnippetStore(appSupportRoot: tempDir, userDefaults: suites.make(), keychainService: keychainService)
        store.matchDirectory = tempDir
        store.isEnabled = true
        return store
    }

    private func row(_ trigger: String, _ title: String, _ text: String) -> SearchableSnippet {
        SearchableSnippet(trigger: trigger, title: title, text: text)
    }

    // MARK: - rank

    func testTitleMatchBeatsTriggerAndText() {
        let rows = [
            row(":x", "", "Die Rechnung kommt morgen"),
            row(":rech", "", "Anbei"),
            row(":ra", "Rechnung im Anhang", "Anbei die Rechnung."),
        ]
        let ranked = SnippetSearch.rank(query: "rech", in: rows).map(\.trigger)
        XCTAssertEqual(ranked, [":ra", ":rech", ":x"])
    }

    func testMatchingIgnoresCaseAndUmlautAccents() {
        let rows = [row(":df", "Danke für die Anfrage", "Vielen Dank …")]
        XCTAssertEqual(SnippetSearch.rank(query: "FUR", in: rows).count, 1)
        XCTAssertEqual(SnippetSearch.rank(query: "danke anfrage", in: rows).count, 1, "alle Wörter, Reihenfolge egal")
        XCTAssertTrue(SnippetSearch.rank(query: "danke termin", in: rows).isEmpty, "jedes Wort muss vorkommen")
    }

    func testEmptyQueryListsTitledFirstAlphabetically() {
        let rows = [row(":z", "", "z"), row(":t", "Terminvorschlag", "t"), row(":d", "Danke", "d")]
        XCTAssertEqual(SnippetSearch.rank(query: "  ", in: rows).map(\.trigger), [":d", ":t", ":z"])
    }

    func testSnippetWithoutTitleShowsTrigger() {
        XCTAssertEqual(row(":mlg", "", "Liebe Grüße").displayTitle, ":mlg")
        XCTAssertEqual(row(":mlg", "Gruß", "Liebe Grüße").displayTitle, "Gruß")
    }

    func testPreviewDropsCursorMarkerAndFoldsLines() {
        XCTAssertEqual(row(":a", "", "Hallo $|$\nWelt").preview, "Hallo  ⏎ Welt")
    }

    // MARK: - store

    func testOwnSnippetsAreSearchableWithTitle() {
        let store = makeStore()
        store.addSnippet(shortcut: ":ra", replacement: "Anbei die Rechnung.", title: "  Rechnung im Anhang ")
        XCTAssertEqual(store.searchableSnippets(), [row(":ra", "Rechnung im Anhang", "Anbei die Rechnung.")])
    }

    func testDisabledStoreHasNothingToSearch() {
        let store = makeStore()
        store.addSnippet(shortcut: ":ra", replacement: "x")
        store.isEnabled = false
        XCTAssertTrue(store.searchableSnippets().isEmpty)
    }

    func testApprovedShellImportIsNotSearchable() throws {
        let yaml = """
        matches:
          - trigger: ":t"
            replace: "{{x}}"
            vars:
              - name: x
                type: shell
                params:
                  cmd: "echo hi"
          - trigger: ":plain"
            replace: "nur Text"
        """
        try yaml.write(to: tempDir.appendingPathComponent("shell.yml"), atomically: true, encoding: .utf8)
        let store = makeStore()
        store.importFile(store.espansoFiles[0])
        store.approveShellSnippet(try XCTUnwrap(store.pendingShellApproval))
        XCTAssertNotNil(store.action(forTrigger: ":t"), "ausgeschriebenes Kürzel läuft weiter")
        XCTAssertEqual(store.searchableSnippets().map(\.trigger), [":plain"])
    }

    func testOldJSONWithoutTitleStillDecodes() throws {
        let json = #"{"id":"\#(UUID().uuidString)","trigger":":a","replacement":"b","vars":[]}"#
        let snippet = try JSONDecoder().decode(AppSnippet.self, from: Data(json.utf8))
        XCTAssertEqual(snippet.title, "")
    }

    func testTitleSurvivesSaveAndReload() {
        let store = makeStore()
        store.addSnippet(shortcut: ":t", replacement: "x", title: "Terminvorschlag")
        let reloaded = SnippetStore(appSupportRoot: tempDir, userDefaults: suites.make(), keychainService: keychainService)
        XCTAssertEqual(reloaded.appSnippets.first?.title, "Terminvorschlag")
    }
}

/// ⌥⌘B darf kein anderes Tippi-Kürzel ab Werk treffen, und die anderen sehen es als belegt.
@MainActor
final class SnippetSearchHotkeyTests: XCTestCase {
    func testDefaultComboCollidesWithNoOtherTippiHotkey() {
        let own = String(localized: "hotkeyName.snippetSearch")
        let taken = MailDictationSettings.takenCombos().filter { $0.name != own }
        XCTAssertNil(MailDictationSettings.conflict(of: .snippetSearchDefault, in: taken))
    }

    func testOtherHotkeysSeeTheNewOneAsTaken() {
        XCTAssertTrue(MailDictationSettings.takenCombos().map(\.name).contains(String(localized: "hotkeyName.snippetSearch")))
    }
}

/// Name für importierte Bausteine: reine Tippi-Angabe, kostet keine Freigabe,
/// zählt nicht als Bearbeitung und übersteht einen erneuten Import.
@MainActor
final class ImportedSnippetTitleTests: XCTestCase {
    private var tempDir: URL!
    private var keychainService: String!
    private let suites = ThrowawayDefaults()

    override func setUpWithError() throws {
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        keychainService = "com.tippi.app.test.snippet-title.\(UUID().uuidString)"
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDir)
        SnippetApprovalSigner.revokeAllApprovals(service: keychainService)
        suites.removeAll()
    }

    private var sourceID = ""

    private func makeStore(yaml: String) throws -> SnippetStore {
        try yaml.write(to: tempDir.appendingPathComponent("m.yml"), atomically: true, encoding: .utf8)
        let store = SnippetStore(appSupportRoot: tempDir, userDefaults: suites.make(), keychainService: keychainService)
        store.matchDirectory = tempDir
        store.isEnabled = true
        sourceID = store.espansoFiles[0].id
        store.importFile(store.espansoFiles[0])
        return store
    }

    func testTitleOnlyEditKeepsApprovalAndIsNoLocalEdit() throws {
        let store = try makeStore(yaml: """
        matches:
          - trigger: ":t"
            replace: "{{x}}"
            vars:
              - name: x
                type: shell
                params:
                  cmd: "echo hi"
        """)
        store.approveShellSnippet(try XCTUnwrap(store.pendingShellApproval))
        let snippet = try XCTUnwrap(store.importedSnippets.first)
        store.updateImportedSnippet(snippet, triggers: snippet.triggers, replace: snippet.replace, title: " Kinowoche ")
        let updated = try XCTUnwrap(store.importedSnippets.first)
        XCTAssertEqual(updated.title, "Kinowoche")
        XCTAssertFalse(updated.isLocallyEdited)
        XCTAssertNotNil(store.action(forTrigger: ":t"), "Freigabe bleibt")
    }

    func testTitleIsSearchableAndEmptyClearsIt() throws {
        let store = try makeStore(yaml: """
        matches:
          - trigger: ":mlg"
            replace: "Liebe Grüße"
        """)
        let snippet = try XCTUnwrap(store.importedSnippets.first)
        store.updateImportedSnippet(snippet, triggers: snippet.triggers, replace: snippet.replace, title: "Gruß privat")
        XCTAssertEqual(store.searchableSnippets().first?.title, "Gruß privat")
        store.updateImportedSnippet(try XCTUnwrap(store.importedSnippets.first), triggers: [":mlg"], replace: "Liebe Grüße", title: "  ")
        XCTAssertNil(store.importedSnippets.first?.title)
    }

    func testReimportWithChangedTextKeepsTitle() throws {
        let store = try makeStore(yaml: """
        matches:
          - trigger: ":mlg"
            replace: "Liebe Grüße"
        """)
        let snippet = try XCTUnwrap(store.importedSnippets.first)
        store.updateImportedSnippet(snippet, triggers: snippet.triggers, replace: snippet.replace, title: "Gruß")
        // Same file id as the first import (see SnippetStoreTests: a different path is another source).
        store.importFile(LoadedEspansoFile(
            id: sourceID, url: tempDir.appendingPathComponent("m.yml"),
            matchFile: try EspansoYAMLParser.parse("""
            matches:
              - trigger: ":mlg"
                replace: "Viele Grüße"
            """),
            containsShellVars: false))
        XCTAssertEqual(store.importedSnippets.first?.replace, "Viele Grüße")
        XCTAssertEqual(store.importedSnippets.first?.title, "Gruß")
    }

    func testOldImportedStoreWithoutTitleStillDecodes() throws {
        let json = #"{"id":"\#(UUID().uuidString)","trigger":":a","triggers":[":a"],"replace":"b","vars":[]}"#
        XCTAssertNil(try JSONDecoder().decode(ImportedSnippet.self, from: Data(json.utf8)).title)
    }
}

/// Ein Kürzel aus einem Zeichen („:“) löst bei jedem Tippen aus — darf nicht entstehen (real 2026-12-01).
@MainActor
final class SnippetTriggerLengthTests: XCTestCase {
    private let suites = ThrowawayDefaults()
    private var tempDir: URL!

    override func setUpWithError() throws {
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: tempDir)
        suites.removeAll()
    }

    func testUsableTrigger() {
        XCTAssertFalse(SnippetStore.isUsableTrigger(":"))
        XCTAssertFalse(SnippetStore.isUsableTrigger(" : "))
        XCTAssertTrue(SnippetStore.isUsableTrigger(":a"))
    }

    func testBarePrefixIsNotSaved() {
        let store = SnippetStore(appSupportRoot: tempDir, userDefaults: suites.make(),
                                 keychainService: "com.tippi.app.test.trigger-length.\(UUID().uuidString)")
        store.matchDirectory = tempDir
        store.addSnippet(shortcut: ":", replacement: "bei uns im Kino!", title: "ik")
        XCTAssertTrue(store.appSnippets.isEmpty)
        store.addSnippet(shortcut: "ik", replacement: "bei uns im Kino!")
        let saved = store.appSnippets
        XCTAssertEqual(saved.map(\.trigger), [store.defaultPrefix + "ik"])
        var edited = saved[0]
        edited.trigger = ":"
        store.updateSnippet(edited)
        XCTAssertEqual(store.appSnippets.first?.trigger, store.defaultPrefix + "ik", "Bearbeiten auf „:“ wird verweigert")
    }
}
