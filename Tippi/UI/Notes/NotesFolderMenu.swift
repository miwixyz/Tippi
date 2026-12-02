import SwiftUI
import UniformTypeIdentifiers

/// Offene Rückfrage zu Ordnern: neuen Ordner benennen oder einen Ordner löschen.
enum NotesFolderPrompt: Identifiable, Equatable {
    /// `movingNotes`: Notizen, die nach dem Anlegen in den neuen Ordner wandern.
    case create(movingNotes: [UUID])
    case delete(NoteFolder)

    var id: String {
        switch self {
        case .create(let notes): "create-\(notes.map(\.uuidString).joined(separator: ","))"
        case .delete(let folder): "delete-\(folder.id.uuidString)"
        }
    }
}

extension UTType {
    /// Eigener Typ (Info.plist `UTExportedTypeDeclarations`): gezogene Notizen landen nie als Text in anderen Apps.
    static let tippiNoteIDs = UTType(exportedAs: "dev.mwlr.tippi.note-ids")
}

/// Was beim Ziehen aus der Notizliste unterwegs ist: nur Kennungen, kein Inhalt.
struct NoteDragItem: Codable, Transferable {
    let ids: [UUID]

    static var transferRepresentation: some TransferRepresentation {
        CodableRepresentation(contentType: .tippiNoteIDs)
    }

    /// Gezogen wird die ganze Auswahl, wenn die gegriffene Notiz dazugehört, sonst nur sie (wie im Finder).
    static func dragging(_ id: UUID, selection: Set<UUID>, order: [UUID]) -> NoteDragItem {
        guard selection.contains(id), selection.count > 1 else { return NoteDragItem(ids: [id]) }
        return NoteDragItem(ids: order.filter(selection.contains))
    }

    /// Nur Kennungen, die es als Notiz gibt, jede einmal.
    static func noteIDs(in items: [NoteDragItem], existing: Set<UUID>) -> [UUID] {
        var seen = Set<UUID>()
        return items.flatMap(\.ids).filter { existing.contains($0) && seen.insert($0).inserted }
    }
}

/// Ordner als Zeile in der Seitenleiste und Ziel zum Ablegen. Das Rechtsklick-Menü kommt aus der Liste
/// (`NotesListView.selectionMenu`): Ein eigenes `.contextMenu` an der Zeile überdeckt die Liste und blieb leer
/// (Michaels Test 02.12.).
struct NotesFolderRow: View {
    let folder: NoteFolder
    let count: Int
    let drop: ([NoteDragItem]) -> Bool
    @State private var isTargeted = false

    var body: some View {
        HStack(spacing: 6) {
            Label(folder.name, systemImage: isTargeted ? "folder.fill" : "folder")
                .font(FamilyTheme.font(.callout))
                .lineLimit(1)
            Spacer(minLength: 4)
            Text("\(count)")
                .font(FamilyTheme.font(.caption))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
        .contentShape(Rectangle())
        .padding(.vertical, 1)
        .background(RoundedRectangle(cornerRadius: 5).fill(Color.accentColor.opacity(isTargeted ? 0.2 : 0)))
        .dropDestination(for: NoteDragItem.self) { items, _ in drop(items) } isTargeted: { isTargeted = $0 }
        .accessibilityLabel(Text(String(format: String(localized: "notes.folders.rowLabel"), folder.name, count)))
    }
}

/// Zeile „Ohne Ordner“: Hier abgelegte Notizen verlassen ihren Ordner. Eine echte Zeile wie die Ordner,
/// keine Abschnitts-Überschrift — Überschriften der Seitenleiste nehmen kein Ablegen an (Michaels Test 02.12.).
struct NotesUnfiledRow: View {
    let count: Int
    let drop: ([NoteDragItem]) -> Bool
    @State private var isTargeted = false

    var body: some View {
        HStack(spacing: 6) {
            Label(String(localized: "notes.folders.unfiled"), systemImage: isTargeted ? "tray.fill" : "tray")
                .font(FamilyTheme.font(.callout))
                .lineLimit(1)
            Spacer(minLength: 4)
            Text("\(count)")
                .font(FamilyTheme.font(.caption))
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
            .contentShape(Rectangle())
            .padding(.vertical, 1)
            .background(RoundedRectangle(cornerRadius: 5).fill(Color.accentColor.opacity(isTargeted ? 0.2 : 0)))
            .dropDestination(for: NoteDragItem.self) { items, _ in drop(items) } isTargeted: { isTargeted = $0 }
    }
}

/// „In Ordner bewegen“ im Kontextmenü, für eine oder mehrere Notizen.
struct NotesMoveToFolderMenu: View {
    let folders: [NoteFolder]
    /// Gemeinsamer Ordner aller betroffenen Notizen; `nil` = ohne Ordner. Uneinheitlich → kein Häkchen.
    let current: UUID??
    let move: (UUID?) -> Void
    let newFolder: () -> Void

    var body: some View {
        Menu {
            item(String(localized: "notes.folders.none"), id: nil)
            if !folders.isEmpty { Divider() }
            ForEach(folders) { folder in item(folder.name, id: folder.id) }
            Divider()
            Button(String(localized: "notes.folders.new"), action: newFolder)
        } label: {
            Label(String(localized: "notes.folders.move"), systemImage: "folder")
        }
    }

    @ViewBuilder
    private func item(_ title: String, id: UUID?) -> some View {
        Button {
            move(id)
        } label: {
            if case .some(let common) = current, common == id {
                Label(title, systemImage: "checkmark")
            } else {
                Text(title)
            }
        }
    }
}

private struct NotesFolderPrompts: ViewModifier {
    @Binding var prompt: NotesFolderPrompt?
    @ObservedObject var store: NoteFolderStore
    let didCreate: (NoteFolder, [UUID]) -> Void
    @State private var newName = ""

    private var isCreating: Binding<Bool> {
        Binding(
            get: { if case .create = prompt { true } else { false } },
            set: { if !$0 { prompt = nil; newName = "" } }
        )
    }

    private var folderToDelete: NoteFolder? {
        if case .delete(let folder) = prompt { folder } else { nil }
    }

    func body(content: Content) -> some View {
        content
            .alert(String(localized: "notes.folders.new.title"), isPresented: isCreating) {
                TextField(String(localized: "notes.folders.new.placeholder"), text: $newName)
                Button(String(localized: "notes.folders.new.create")) {
                    if case .create(let noteIDs) = prompt, let folder = store.createFolder(named: newName) {
                        didCreate(folder, noteIDs)
                    }
                    prompt = nil
                    newName = ""
                }
                Button(String(localized: "notes.folders.cancel"), role: .cancel) {
                    prompt = nil
                    newName = ""
                }
            } message: {
                Text(String(localized: "notes.folders.new.message"))
            }
            .alert(
                String(localized: "notes.folders.delete.title"),
                isPresented: Binding(get: { folderToDelete != nil }, set: { if !$0 { prompt = nil } }),
                presenting: folderToDelete
            ) { folder in
                Button(String(localized: "notes.folders.delete.ok"), role: .destructive) {
                    store.deleteFolder(folder)
                    prompt = nil
                }
                Button(String(localized: "notes.folders.cancel"), role: .cancel) { prompt = nil }
            } message: { folder in
                Text(String(format: String(localized: "notes.folders.delete.body"), folder.name))
            }
            .alert(
                String(localized: "notes.folders.error.title"),
                isPresented: Binding(get: { store.errorMessage != nil }, set: { if !$0 { store.errorMessage = nil } })
            ) {
                Button(String(localized: "notes.folders.error.ok"), role: .cancel) { store.errorMessage = nil }
            } message: {
                Text(store.errorMessage ?? "")
            }
    }
}

extension View {
    func notesFolderPrompts(
        prompt: Binding<NotesFolderPrompt?>,
        store: NoteFolderStore,
        didCreate: @escaping (NoteFolder, [UUID]) -> Void
    ) -> some View {
        modifier(NotesFolderPrompts(prompt: prompt, store: store, didCreate: didCreate))
    }
}
