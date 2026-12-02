import SwiftUI

/// Note list with new/delete. Deletion always confirms first — permanent,
/// no trash in v1 (agreed feature scope, 2026-09-13).
struct NotesListView: View {
    @ObservedObject var store: NotesStore
    @Binding var selectedNoteID: UUID?
    @State private var noteToDelete: Note?
    // Mirrors `NotesPreferences.favoriteIDs` locally so toggling a star
    // re-renders immediately — the preference itself isn't `@Published`.
    @State private var favoriteIDs: Set<UUID> = NotesPreferences.favoriteIDs
    // Same mirror pattern: tabs behind the menu bar icon (max. 3).
    @State private var quickNoteIDs: [UUID] = NotesPreferences.quickNoteIDs
    // Gleiches Muster wie `favoriteIDs`: lokale Spiegel, damit ein Wechsel sofort neu sortiert.
    @State private var sortOrder: NoteSortOrder = NotesPreferences.sortOrder
    @State private var sortReversed: Bool = NotesPreferences.sortReversed
    @State private var fileTasks: PorterFileTasks.State?
    /// Volltextsuche (Michael, 2026-11-26), Logik in `NoteSearch`.
    @State private var searchText = ""
    /// Ordner, geteilt mit TippAI (Michael, 2026-12-02), Logik in `NoteFolderStore`.
    /// Von außen setzbar nur für die Demo-Ansicht der Bild-Testkopie (`DebugBridge.notesFoldersWindow`).
    @ObservedObject var folderStore = NoteFolderStore.shared
    @AppStorage("notes.selectedFolderID") private var selectedFolderRaw = ""
    @State private var folderPrompt: NotesFolderPrompt?

    /// `nil` = „Alle Notizen“, auch wenn der gemerkte Ordner inzwischen gelöscht wurde.
    private var selectedFolder: NoteFolder? {
        folderStore.folders.first { $0.id.uuidString == selectedFolderRaw }
    }

    private var searchTerms: [String] { NoteSearch.terms(searchText) }
    private var isSearching: Bool { !searchTerms.isEmpty }

    private func reloadFileTasks() async {
        fileTasks = await Task.detached(priority: .utility) {
            PorterFileTasks.isRelevant() ? PorterFileTasks.load() : nil
        }.value
    }

    private var sortedNotes: [Note] {
        let terms = searchTerms
        var notes = terms.isEmpty ? store.notes : store.notes.filter { NoteSearch.matches($0.content, terms: terms) }
        if let folderID = selectedFolder?.id {
            notes = notes.filter { folderStore.folderID(for: $0.id) == folderID }
        }
        return NoteSortOrder.sorted(notes, by: sortOrder, reversed: sortReversed)
    }

    private var favoriteNotes: [Note] {
        sortedNotes.filter { favoriteIDs.contains($0.id) }
    }

    private var otherNotes: [Note] {
        sortedNotes.filter { !favoriteIDs.contains($0.id) }
    }

    var body: some View {
        List(selection: $selectedNoteID) {
            // No section headers at all while nothing is starred yet — the
            // common case on first use should look exactly like before.
            if favoriteNotes.isEmpty {
                ForEach(sortedNotes) { row(for: $0) }
            } else {
                Section(String(localized: "notes.section.favorites")) {
                    ForEach(favoriteNotes) { row(for: $0) }
                }
                Section(String(localized: "notes.section.all")) {
                    ForEach(otherNotes) { row(for: $0) }
                }
            }
            if let fileTasks, !isSearching {
                FileTasksSection(state: fileTasks)
            }
        }
        .scrollContentBackground(.hidden)
        .searchable(text: $searchText, placement: .sidebar, prompt: Text(String(localized: "notes.search.prompt")))
        .safeAreaInset(edge: .top, spacing: 0) {
            NotesFolderMenu(
                folders: folderStore.folders,
                selected: selectedFolder,
                select: { selectedFolderRaw = $0?.id.uuidString ?? "" },
                prompt: { folderPrompt = $0 }
            )
        }
        .overlay {
            if isSearching && sortedNotes.isEmpty {
                ContentUnavailableView(
                    String(localized: "notes.search.empty.title"),
                    systemImage: "magnifyingglass",
                    description: Text(String(localized: "notes.search.empty.subtitle"))
                )
            } else if selectedFolder != nil && sortedNotes.isEmpty {
                ContentUnavailableView(
                    String(localized: "notes.folders.empty.title"),
                    systemImage: "folder",
                    description: Text(String(localized: "notes.folders.empty.subtitle"))
                )
            }
        }
        .notesFolderPrompts(
            prompt: $folderPrompt,
            store: folderStore,
            didCreate: { folder, noteID in
                if let noteID {
                    folderStore.move(noteID: noteID, to: folder.id)
                } else {
                    selectedFolderRaw = folder.id.uuidString
                }
            }
        )
        // Ordner können in TippAI geändert worden sein: wie die Notizen neu lesen.
        .onChange(of: store.hasLoaded, initial: true) { _, loaded in
            if loaded { folderStore.refresh(in: store.currentDirectory) }
        }
        // iCloud an/aus wechselt den Notizordner und damit die Ordnerdatei.
        .onChange(of: store.isUsingiCloud) { _, _ in
            if store.hasLoaded { folderStore.refresh(in: store.currentDirectory) }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            if store.hasLoaded { folderStore.refresh(in: store.currentDirectory) }
        }
        // Datei-Aufgaben: beim Öffnen und beim Zurückkehren zu Tippi neu lesen, abseits des
        // Hauptthreads (koordiniertes Lesen kann auf iCloud warten). `nil` = Bereich ausblenden.
        .task { await reloadFileTasks() }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            Task { await reloadFileTasks() }
        }
        // Re-reads on the same trigger `NotesRootView` already refreshes note
        // content on (window appear) — a star set on another Mac shouldn't
        // need a full app relaunch here to catch up, any more than a note's
        // content itself would.
        .onAppear {
            favoriteIDs = NotesPreferences.favoriteIDs
            quickNoteIDs = NotesPreferences.quickNoteIDs
            sortOrder = NotesPreferences.sortOrder
            sortReversed = NotesPreferences.sortReversed
        }
        .onChange(of: sortOrder) { _, value in NotesPreferences.sortOrder = value }
        .onChange(of: sortReversed) { _, value in NotesPreferences.sortReversed = value }
        .toolbar {
            ToolbarItem {
                Menu {
                    Picker(String(localized: "notes.sort.by"), selection: $sortOrder) {
                        ForEach(NoteSortOrder.allCases) { order in
                            Text(order.label).tag(order)
                        }
                    }
                    .pickerStyle(.inline)
                    Toggle(String(localized: "notes.sort.reversed"), isOn: $sortReversed)
                } label: {
                    Label(String(localized: "notes.sort"), systemImage: "arrow.up.arrow.down")
                }
                .help(String(localized: "notes.sort.help"))
            }
            ToolbarItem {
                Button {
                    let note = store.create()
                    // Neue Notiz landet im gewählten Ordner, sonst wäre sie sofort unsichtbar.
                    if let folderID = selectedFolder?.id {
                        folderStore.move(noteID: note.id, to: folderID)
                    }
                    selectedNoteID = note.id
                } label: {
                    Label(String(localized: "notes.new"), systemImage: "square.and.pencil")
                }
                .help(String(localized: "notes.new.help"))
            }
        }
        .alert(
            String(localized: "notes.delete.confirm.title"),
            isPresented: Binding(
                get: { noteToDelete != nil },
                set: { isPresented in if !isPresented { noteToDelete = nil } }
            )
        ) {
            Button(String(localized: "notes.delete.confirm.cancel"), role: .cancel) {
                noteToDelete = nil
            }
            Button(String(localized: "notes.delete.confirm.ok"), role: .destructive) {
                if let note = noteToDelete {
                    if selectedNoteID == note.id { selectedNoteID = nil }
                    store.delete(note)
                }
                noteToDelete = nil
            }
        } message: {
            Text(String(localized: "notes.delete.confirm.body"))
        }
    }

    @ViewBuilder
    private func row(for note: Note) -> some View {
        let isFavorite = favoriteIDs.contains(note.id)
        let isQuickNote = quickNoteIDs.contains(note.id)
        let quickNotesFull = NotesPreferences.quickNotes(ids: quickNoteIDs, in: store.notes).count
            >= NotesPreferences.maxQuickNotes
        HStack(alignment: .top, spacing: 4) {
            VStack(alignment: .leading, spacing: 2) {
                Text(NoteSearch.highlighted(note.title, terms: searchTerms))
                    .font(FamilyTheme.font(.callout))
                    .lineLimit(1)
                // Nur während der Suche: Ausschnitt ab dem ersten Treffer im Text unter dem Titel.
                if isSearching {
                    let body = note.content
                        .split(separator: "\n", omittingEmptySubsequences: true)
                        .dropFirst()
                        .joined(separator: " ")
                    if !body.isEmpty {
                        Text(NoteSearch.highlighted(NoteSearch.excerpt(body, terms: searchTerms), terms: searchTerms))
                            .font(FamilyTheme.font(.caption))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }
                Group {
                    if sortOrder == .created {
                        Text(String(format: String(localized: "notes.sort.createdDate"),
                                    note.createdAt.formatted(.relative(presentation: .numeric))))
                    } else {
                        Text(note.modifiedAt, format: .relative(presentation: .numeric))
                    }
                }
                    .font(FamilyTheme.font(.caption2))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            if isQuickNote {
                Image(systemName: "menubar.rectangle")
                    .foregroundStyle(.secondary)
                    .help(String(localized: "notes.quick.badge"))
                    .accessibilityLabel(Text(String(localized: "notes.quick.badge")))
            }
            Button {
                toggleFavorite(note)
            } label: {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .foregroundStyle(isFavorite ? Color.yellow : Color.secondary.opacity(0.5))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(String(localized: isFavorite ? "notes.unfavorite" : "notes.favorite")))
            .help(String(localized: isFavorite ? "notes.unfavorite" : "notes.favorite"))
        }
        .tag(note.id)
        .contextMenu {
            Button {
                toggleFavorite(note)
            } label: {
                Label(
                    String(localized: isFavorite ? "notes.unfavorite" : "notes.favorite"),
                    systemImage: isFavorite ? "star.slash" : "star"
                )
            }
            Button {
                toggleQuickNote(note)
            } label: {
                Label(
                    String(localized: isQuickNote ? "notes.quick.remove"
                           : quickNotesFull ? "notes.quick.full" : "notes.quick.add"),
                    systemImage: "menubar.rectangle"
                )
            }
            .disabled(!isQuickNote && quickNotesFull)
            moveToFolderMenu(for: note)
            Button(role: .destructive) {
                noteToDelete = note
            } label: {
                Label(String(localized: "notes.delete"), systemImage: "trash")
            }
        }
    }

    private func moveToFolderMenu(for note: Note) -> some View {
        NotesMoveToFolderMenu(
            folders: folderStore.folders,
            current: folderStore.folderID(for: note.id),
            move: { folderStore.move(noteID: note.id, to: $0) },
            newFolder: { folderPrompt = .create(movingNote: note.id) }
        )
    }

    private func toggleQuickNote(_ note: Note) {
        NotesPreferences.toggleQuickNote(note.id, existing: Set(store.notes.map(\.id)))
        quickNoteIDs = NotesPreferences.quickNoteIDs
    }

    private func toggleFavorite(_ note: Note) {
        NotesPreferences.toggleFavorite(note.id)
        favoriteIDs = NotesPreferences.favoriteIDs
    }
}
