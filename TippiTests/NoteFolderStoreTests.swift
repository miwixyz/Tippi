import XCTest
@testable import Tippi

/// Ordnerdatei `.tippai-folders.json`, geteilt mit TippAI (`TippAI/Storage/FolderStore.swift`).
/// Die Rohdaten unten sind genau das, was TippAIs `JSONEncoder` schreibt.
final class NoteFolderStoreTests: XCTestCase {
    private let folderA = UUID(uuidString: "00000000-0000-0000-0000-0000000000F1")!
    private let folderB = UUID(uuidString: "00000000-0000-0000-0000-0000000000F2")!
    private let note1 = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    private let note2 = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!
    private var directory: URL!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent("NoteFolderTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: directory)
    }

    /// So schreibt TippAI die Datei (Datum als Sekunden seit 2001, Favoriten von TippAI).
    private func writeTippAIFile() throws {
        let json = """
        {"version":1,"folders":[{"id":"\(folderA.uuidString)","name":"Arbeit","createdAt":786000000},\
        {"id":"\(folderB.uuidString)","name":"Privat","createdAt":786000100}],\
        "assignments":{"\(note1.uuidString)":"\(folderA.uuidString)"},\
        "favorites":["\(note2.uuidString)"]}
        """
        try Data(json.utf8).write(to: NoteFolderFile.url(in: directory))
    }

    func testReadsTippAIFile() throws {
        try writeTippAIFile()
        guard case .document(let document) = NoteFolderFile.read(in: directory) else {
            return XCTFail("TippAI-Datei nicht gelesen")
        }
        let visible = NoteFolderFile.visible(document)
        XCTAssertEqual(visible.folders.map(\.name), ["Arbeit", "Privat"])
        XCTAssertEqual(visible.assignments, [note1: folderA])
    }

    func testUpdateKeepsTippAIFavoritesAndFolders() throws {
        try writeTippAIFile()
        let result = NoteFolderFile.update(in: directory, applying: .move(notes: [note2], folder: folderB))
        guard case .success = result else { return XCTFail("Schreiben gescheitert: \(result)") }

        // Gegenprobe mit dem rohen JSON, unabhängig von Tippis Decoder.
        let data = try Data(contentsOf: NoteFolderFile.url(in: directory))
        let raw = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        XCTAssertEqual(raw["version"] as? Int, 1)
        XCTAssertEqual(raw["favorites"] as? [String], [note2.uuidString])
        XCTAssertEqual((raw["folders"] as? [[String: Any]])?.count, 2)
        XCTAssertEqual(raw["assignments"] as? [String: String], [
            note1.uuidString: folderA.uuidString,
            note2.uuidString: folderB.uuidString,
        ])
    }

    func testCreateInEmptyDirectoryWritesVersion1() throws {
        let folder = NoteFolder(name: "Neu")
        guard case .success(let document) = NoteFolderFile.update(in: directory, applying: .create(folder)) else {
            return XCTFail("Anlegen gescheitert")
        }
        XCTAssertEqual(document.folders, [folder])
        guard case .document(let reread) = NoteFolderFile.read(in: directory) else { return XCTFail("nicht lesbar") }
        XCTAssertEqual(reread.folders.first?.name, "Neu")
        XCTAssertEqual(reread.version, 1)
    }

    func testCorruptFileIsNeverOverwritten() throws {
        let url = NoteFolderFile.url(in: directory)
        try Data("{kaputt".utf8).write(to: url)
        XCTAssertEqual(NoteFolderFile.read(in: directory), .invalid)
        XCTAssertEqual(NoteFolderFile.update(in: directory, applying: .create(NoteFolder(name: "X"))), .failure(.invalid))
        XCTAssertEqual(try String(contentsOf: url, encoding: .utf8), "{kaputt")
    }

    func testMissingFileIsMissing() {
        XCTAssertEqual(NoteFolderFile.read(in: directory), .missing)
    }

    func testDeleteRemovesFolderAndItsAssignmentsOnly() {
        var document = NoteFolderDocument(
            folders: [NoteFolder(id: folderA, name: "A"), NoteFolder(id: folderB, name: "B")],
            assignments: [note1.uuidString: folderA.uuidString, note2.uuidString: folderB.uuidString],
            favorites: [note1.uuidString]
        )
        NoteFolderFile.apply(.delete(folderA), to: &document)
        XCTAssertEqual(document.folders.map(\.id), [folderB])
        XCTAssertEqual(document.assignments, [note2.uuidString: folderB.uuidString])
        XCTAssertEqual(document.favorites, [note1.uuidString])
    }

    func testMoveIntoFolderDeletedElsewhereLeavesNoteWithoutFolder() {
        var document = NoteFolderDocument(folders: [], assignments: [note1.uuidString: folderA.uuidString], favorites: nil)
        NoteFolderFile.apply(.move(notes: [note1], folder: folderA), to: &document)
        XCTAssertEqual(document.assignments, [:])
    }

    func testMoveSeveralNotesAtOnce() {
        var document = NoteFolderDocument(
            folders: [NoteFolder(id: folderA, name: "A")],
            assignments: [note2.uuidString: folderA.uuidString], favorites: nil
        )
        NoteFolderFile.apply(.move(notes: [note1, note2], folder: folderA), to: &document)
        XCTAssertEqual(document.assignments, [note1.uuidString: folderA.uuidString, note2.uuidString: folderA.uuidString])
        NoteFolderFile.apply(.move(notes: [note1, note2], folder: nil), to: &document)
        XCTAssertEqual(document.assignments, [:])
    }

    func testCreateWithTakenNameIsIgnored() {
        var document = NoteFolderDocument(folders: [NoteFolder(id: folderA, name: "Arbeit")], assignments: [:], favorites: nil)
        NoteFolderFile.apply(.create(NoteFolder(name: "arbeit")), to: &document)
        XCTAssertEqual(document.folders.map(\.id), [folderA])
    }

    func testValidatedNameMatchesTippAI() {
        XCTAssertEqual(NoteFolderFile.validatedName("  Ein\nOrdner  "), "Ein Ordner")
        XCTAssertEqual(NoteFolderFile.validatedName(String(repeating: "x", count: 100)).count, 80)
        XCTAssertEqual(NoteFolderFile.validatedName("   "), "")
    }

    // MARK: - Ziehen und Ablegen

    func testDragTakesWholeSelectionOnlyWhenGrabbedNoteIsSelected() {
        let order = [note2, note1, folderA]
        XCTAssertEqual(NoteDragItem.dragging(note1, selection: [note1, note2], order: order).ids, [note2, note1])
        XCTAssertEqual(NoteDragItem.dragging(folderA, selection: [note1, note2], order: order).ids, [folderA])
        XCTAssertEqual(NoteDragItem.dragging(note1, selection: [note1], order: order).ids, [note1])
    }

    func testDropKeepsOnlyExistingNotesOnce() {
        let items = [NoteDragItem(ids: [note1, UUID(), note1]), NoteDragItem(ids: [note2])]
        XCTAssertEqual(NoteDragItem.noteIDs(in: items, existing: [note1, note2]), [note1, note2])
        XCTAssertEqual(NoteDragItem.noteIDs(in: items, existing: []), [])
    }
}
