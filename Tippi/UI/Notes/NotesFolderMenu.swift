import SwiftUI

/// Offene Rückfrage zu Ordnern: neuen Ordner benennen oder einen Ordner löschen.
enum NotesFolderPrompt: Identifiable, Equatable {
    /// `movingNote`: Notiz, die nach dem Anlegen in den neuen Ordner wandert.
    case create(movingNote: UUID?)
    case delete(NoteFolder)

    var id: String {
        switch self {
        case .create(let note): "create-\(note?.uuidString ?? "")"
        case .delete(let folder): "delete-\(folder.id.uuidString)"
        }
    }
}

/// Ordnerauswahl über der Notizliste (geteilt mit TippAI).
struct NotesFolderMenu: View {
    let folders: [NoteFolder]
    let selected: NoteFolder?
    let select: (NoteFolder?) -> Void
    let prompt: (NotesFolderPrompt) -> Void

    var body: some View {
        Menu {
            Button {
                select(nil)
            } label: {
                checkLabel(String(localized: "notes.folders.all"), isOn: selected == nil)
            }
            if !folders.isEmpty {
                Divider()
                ForEach(folders) { folder in
                    Button {
                        select(folder)
                    } label: {
                        checkLabel(folder.name, isOn: selected?.id == folder.id)
                    }
                }
            }
            Divider()
            Button(String(localized: "notes.folders.new")) {
                prompt(.create(movingNote: nil))
            }
            if let selected {
                Button(String(format: String(localized: "notes.folders.delete"), selected.name), role: .destructive) {
                    prompt(.delete(selected))
                }
            }
        } label: {
            Label(selected?.name ?? String(localized: "notes.folders.all"),
                  systemImage: selected == nil ? "tray.full" : "folder")
                .font(FamilyTheme.font(.callout))
                .lineLimit(1)
        }
        .menuStyle(.borderlessButton)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .help(String(localized: "notes.folders.help"))
    }

    @ViewBuilder
    private func checkLabel(_ title: String, isOn: Bool) -> some View {
        if isOn {
            Label(title, systemImage: "checkmark")
        } else {
            Text(title)
        }
    }
}

/// „In Ordner bewegen“ im Kontextmenü einer Notiz.
struct NotesMoveToFolderMenu: View {
    let folders: [NoteFolder]
    let current: UUID?
    let move: (UUID?) -> Void
    let newFolder: () -> Void

    var body: some View {
        Menu {
            Button {
                move(nil)
            } label: {
                if current == nil {
                    Label(String(localized: "notes.folders.none"), systemImage: "checkmark")
                } else {
                    Text(String(localized: "notes.folders.none"))
                }
            }
            if !folders.isEmpty { Divider() }
            ForEach(folders) { folder in
                Button {
                    move(folder.id)
                } label: {
                    if current == folder.id {
                        Label(folder.name, systemImage: "checkmark")
                    } else {
                        Text(folder.name)
                    }
                }
            }
            Divider()
            Button(String(localized: "notes.folders.new"), action: newFolder)
        } label: {
            Label(String(localized: "notes.folders.move"), systemImage: "folder")
        }
    }
}

private struct NotesFolderPrompts: ViewModifier {
    @Binding var prompt: NotesFolderPrompt?
    @ObservedObject var store: NoteFolderStore
    let didCreate: (NoteFolder, UUID?) -> Void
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
                    if case .create(let noteID) = prompt, let folder = store.createFolder(named: newName) {
                        didCreate(folder, noteID)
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
        didCreate: @escaping (NoteFolder, UUID?) -> Void
    ) -> some View {
        modifier(NotesFolderPrompts(prompt: prompt, store: store, didCreate: didCreate))
    }
}
