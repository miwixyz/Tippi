import Foundation
import os

private let folderLog = Logger(subsystem: "com.tippi.app", category: "note-folders")

/// Ordner für Notizen, geteilt mit TippAI (Michael, 2026-12-02).
///
/// Die Ordner sind virtuell: Notizdateien bleiben, wo sie sind, eine Datei
/// `.tippai-folders.json` im gemeinsamen Notizordner hält Ordner und Zuordnungen.
/// Gleiche Datei, gleiches Format wie `TippAI/Storage/FolderStore.swift` —
/// Änderungen am Format in beiden Apps nachziehen.
struct NoteFolder: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    var name: String
    let createdAt: Date

    init(id: UUID = UUID(), name: String, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.createdAt = createdAt
    }
}

/// Inhalt der Ordnerdatei. `favorites` gehört TippAI (Tippi hat eigene Favoriten),
/// Tippi reicht es beim Schreiben unverändert weiter.
struct NoteFolderDocument: Codable, Equatable, Sendable {
    var version = 1
    var folders: [NoteFolder]
    var assignments: [String: String]
    var favorites: [String]?

    static let empty = NoteFolderDocument(folders: [], assignments: [:], favorites: nil)
}

enum NoteFolderChange: Equatable, Sendable {
    case create(NoteFolder)
    case delete(UUID)
    /// Mehrere Notizen in einem Schreibvorgang (Ziehen und Ablegen, Mehrfachauswahl).
    case move(notes: [UUID], folder: UUID?)
}

/// Lesen und Schreiben der Ordnerdatei, ohne Zustand — testbar ohne iCloud.
enum NoteFolderFile {
    static let filename = ".tippai-folders.json"
    /// Grenzen wie in TippAI: eine größere Datei liest dort niemand, also schreibt Tippi sie nie.
    static let maximumSize = 1_048_576
    static let maximumFolderCount = 500
    static let maximumAssignmentCount = 20_000

    enum ReadResult: Equatable {
        case missing
        /// Liegt nur in iCloud, nicht auf diesem Mac. Als „leer“ gelesen, würde das
        /// nächste Speichern TippAIs Ordner überschreiben — deshalb ein eigener Fall.
        case notDownloaded
        /// Kaputt, zu groß oder fremde Version: nie überschreiben.
        case invalid
        case document(NoteFolderDocument)
    }

    enum UpdateError: Error, Equatable {
        case notDownloaded, invalid, writeFailed
    }

    static func url(in directory: URL) -> URL {
        directory.appendingPathComponent(filename)
    }

    static func decode(_ data: Data) -> NoteFolderDocument? {
        guard data.count <= maximumSize,
              let document = try? JSONDecoder().decode(NoteFolderDocument.self, from: data),
              document.version == 1,
              document.folders.count <= maximumFolderCount,
              document.assignments.count <= maximumAssignmentCount else { return nil }
        return document
    }

    static func read(in directory: URL) -> ReadResult {
        let url = url(in: directory)
        if isOnlyInCloud(url) {
            try? FileManager.default.startDownloadingUbiquitousItem(at: url)
            return .notDownloaded
        }
        guard FileManager.default.fileExists(atPath: url.path) else { return .missing }
        if let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size > maximumSize {
            return .invalid
        }
        var coordinatorError: NSError?
        var data: Data?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &coordinatorError) { coordinatedURL in
            data = try? Data(contentsOf: coordinatedURL, options: .mappedIfSafe)
        }
        guard coordinatorError == nil, let data else { return .invalid }
        return decode(data).map(ReadResult.document) ?? .invalid
    }

    /// Liest, ändert und schreibt in **einem** koordinierten Schreibvorgang. TippAI
    /// schreibt die ganze Datei aus seinem Speicherstand; liest Tippi direkt davor neu,
    /// gehen dort gemachte Änderungen (Ordner, Favoriten) nicht verloren.
    static func update(in directory: URL, applying change: NoteFolderChange) -> Result<NoteFolderDocument, UpdateError> {
        let url = url(in: directory)
        if isOnlyInCloud(url) {
            try? FileManager.default.startDownloadingUbiquitousItem(at: url)
            return .failure(.notDownloaded)
        }
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var coordinatorError: NSError?
        var result: Result<NoteFolderDocument, UpdateError> = .failure(.writeFailed)
        NSFileCoordinator().coordinate(writingItemAt: url, options: .forMerging, error: &coordinatorError) { coordinatedURL in
            var document = NoteFolderDocument.empty
            if FileManager.default.fileExists(atPath: coordinatedURL.path) {
                guard let data = try? Data(contentsOf: coordinatedURL), let decoded = decode(data) else {
                    result = .failure(.invalid)
                    return
                }
                document = decoded
            }
            apply(change, to: &document)
            do {
                let data = try JSONEncoder().encode(document)
                guard data.count <= maximumSize else { result = .failure(.writeFailed); return }
                try data.write(to: coordinatedURL, options: .atomic)
                result = .success(document)
            } catch {
                folderLog.error("folder file write failed: \(error.localizedDescription, privacy: .public)")
                result = .failure(.writeFailed)
            }
        }
        if let coordinatorError {
            folderLog.error("folder file coordination failed: \(coordinatorError.localizedDescription, privacy: .public)")
            return .failure(.writeFailed)
        }
        return result
    }

    /// Wirkt auf den Stand von der Platte, nicht auf Tippis Kopie: Wurde ein Ordner
    /// inzwischen in TippAI gelöscht, landet keine Notiz in einem Ordner, den es nicht gibt.
    static func apply(_ change: NoteFolderChange, to document: inout NoteFolderDocument) {
        switch change {
        case .create(let folder):
            let taken = document.folders.contains {
                $0.id == folder.id || $0.name.localizedCaseInsensitiveCompare(folder.name) == .orderedSame
            }
            if !taken { document.folders.append(folder) }
        case .delete(let id):
            document.folders.removeAll { $0.id == id }
            document.assignments = document.assignments.filter { $0.value != id.uuidString }
        case .move(let notes, let folder):
            let exists = folder.map { id in document.folders.contains { $0.id == id } } ?? false
            for note in notes {
                if let folder, exists {
                    document.assignments[note.uuidString] = folder.uuidString
                } else {
                    document.assignments.removeValue(forKey: note.uuidString)
                }
            }
        }
    }

    /// Bereinigte Sicht für die Oberfläche, gleiche Regeln wie TippAI beim Lesen.
    static func visible(_ document: NoteFolderDocument) -> (folders: [NoteFolder], assignments: [UUID: UUID]) {
        var seen = Set<UUID>()
        let folders = document.folders.compactMap { folder -> NoteFolder? in
            let name = validatedName(folder.name)
            guard !name.isEmpty, seen.insert(folder.id).inserted else { return nil }
            return NoteFolder(id: folder.id, name: name, createdAt: folder.createdAt)
        }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        var assignments: [UUID: UUID] = [:]
        for (note, folder) in document.assignments {
            guard let noteID = UUID(uuidString: note), let folderID = UUID(uuidString: folder),
                  seen.contains(folderID) else { continue }
            assignments[noteID] = folderID
        }
        return (folders, assignments)
    }

    static func validatedName(_ raw: String) -> String {
        let singleLine = raw.components(separatedBy: .controlCharacters).joined(separator: " ")
        return String(singleLine.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
    }

    private static func isOnlyInCloud(_ url: URL) -> Bool {
        let placeholder = url.deletingLastPathComponent().appendingPathComponent(".\(url.lastPathComponent).icloud")
        if FileManager.default.fileExists(atPath: placeholder.path) { return true }
        guard let values = try? url.resourceValues(forKeys: [.isUbiquitousItemKey, .ubiquitousItemDownloadingStatusKey]),
              values.isUbiquitousItem == true else { return false }
        return values.ubiquitousItemDownloadingStatus == .notDownloaded
    }
}

@MainActor
final class NoteFolderStore: ObservableObject {
    static let shared = NoteFolderStore()

    @Published private(set) var folders: [NoteFolder] = []
    @Published private(set) var assignments: [UUID: UUID] = [:]
    @Published var errorMessage: String?

    private var directory: URL?
    private var pendingWrite: Task<Void, Never>?
    /// Jede eigene Änderung und jedes Neulesen zählt hoch; ein älteres Leseergebnis
    /// überschreibt so nie eine neuere eigene Änderung.
    private var revision = 0

    init(directory: URL? = nil) {
        self.directory = directory
    }

    func folderID(for noteID: UUID) -> UUID? { assignments[noteID] }

    /// Neu lesen — beim Öffnen des Notizfensters und wenn Tippi wieder nach vorn kommt,
    /// wie die Notizen selbst.
    func refresh(in directory: URL) {
        self.directory = directory
        revision += 1
        let request = revision
        let previous = pendingWrite
        Task.detached(priority: .utility) { [weak self] in
            await previous?.value
            let result = NoteFolderFile.read(in: directory)
            await MainActor.run {
                guard let self, self.revision == request else { return }
                switch result {
                case .document(let document): self.show(document)
                case .missing: self.show(.empty)
                case .notDownloaded, .invalid: break // Anzeige behalten, nichts verwerfen
                }
            }
        }
    }

    @discardableResult
    func createFolder(named proposedName: String) -> NoteFolder? {
        let name = NoteFolderFile.validatedName(proposedName)
        guard !name.isEmpty,
              !folders.contains(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) else {
            errorMessage = String(localized: "notes.folders.error.name")
            return nil
        }
        let folder = NoteFolder(name: name)
        perform(.create(folder))
        return folder
    }

    func deleteFolder(_ folder: NoteFolder) {
        perform(.delete(folder.id))
    }

    func move(noteID: UUID, to folderID: UUID?) {
        move(noteIDs: [noteID], to: folderID)
    }

    func move(noteIDs: [UUID], to folderID: UUID?) {
        let changing = noteIDs.filter { assignments[$0] != folderID }
        guard !changing.isEmpty else { return }
        perform(.move(notes: changing, folder: folderID))
    }

    func waitForPendingWrites() async {
        await pendingWrite?.value
    }

    private func perform(_ change: NoteFolderChange) {
        guard let directory else {
            // Notizen noch nicht geladen: nie still verwerfen.
            errorMessage = String(localized: "notes.folders.error.save")
            return
        }
        // Sofort anzeigen, dann gegen den aktuellen Stand der Datei schreiben.
        var local = currentDocument
        NoteFolderFile.apply(change, to: &local)
        show(local)
        revision += 1
        let request = revision
        let previous = pendingWrite
        pendingWrite = Task.detached(priority: .utility) { [weak self] in
            await previous?.value
            let outcome = NoteFolderFile.update(in: directory, applying: change)
            await MainActor.run {
                guard let self else { return }
                switch outcome {
                case .success(let document):
                    self.errorMessage = nil
                    if self.revision == request { self.show(document) }
                case .failure(let error):
                    self.errorMessage = Self.message(for: error)
                    // Anzeige auf den Stand der Datei zurücksetzen.
                    if self.revision == request { self.refresh(in: directory) }
                }
            }
        }
    }

    private var currentDocument: NoteFolderDocument {
        NoteFolderDocument(
            folders: folders,
            assignments: Dictionary(uniqueKeysWithValues: assignments.map { ($0.key.uuidString, $0.value.uuidString) }),
            favorites: nil
        )
    }

    private func show(_ document: NoteFolderDocument) {
        let visible = NoteFolderFile.visible(document)
        if folders != visible.folders { folders = visible.folders }
        if assignments != visible.assignments { assignments = visible.assignments }
    }

    private static func message(for error: NoteFolderFile.UpdateError) -> String {
        switch error {
        case .notDownloaded: String(localized: "notes.folders.error.notDownloaded")
        case .invalid: String(localized: "notes.folders.error.invalid")
        case .writeFailed: String(localized: "notes.folders.error.save")
        }
    }
}
