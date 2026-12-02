import SwiftUI

/// Note list with new/delete. Deletion always confirms first — permanent,
/// no trash in v1 (agreed feature scope, 2026-09-13).
///
/// Ordner (Michael, 2026-12-02): als aufklappbare Gruppen in der Seitenleiste, geteilt mit TippAI
/// (`NoteFolderStore`). Mehrere Notizen markierbar (⌘/⇧-Klick), per Ziehen in einen Ordner oder in
/// „Ohne Ordner“ zurück; Rechtsklick wirkt auf die ganze Auswahl.
struct NotesListView: View {
    @ObservedObject var store: NotesStore
    @Binding var selection: Set<UUID>
    /// Von außen setzbar nur für die Demo-Ansicht der Bild-Testkopie (`DebugBridge.notesFoldersWindow`).
    @ObservedObject var folderStore = NoteFolderStore.shared
    @State private var notesToDelete: [Note] = []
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
    /// Zugeklappte Ordner, kommagetrennte Kennungen. Neue Ordner sind aufgeklappt.
    @AppStorage("notes.collapsedFolderIDs") private var collapsedRaw = ""
    @State private var folderPrompt: NotesFolderPrompt?

    private var searchTerms: [String] { NoteSearch.terms(searchText) }
    private var isSearching: Bool { !searchTerms.isEmpty }

    private func reloadFileTasks() async {
        fileTasks = await Task.detached(priority: .utility) {
            PorterFileTasks.isRelevant() ? PorterFileTasks.load() : nil
        }.value
    }

    private var sortedNotes: [Note] {
        let terms = searchTerms
        let notes = terms.isEmpty ? store.notes : store.notes.filter { NoteSearch.matches($0.content, terms: terms) }
        return NoteSortOrder.sorted(notes, by: sortOrder, reversed: sortReversed)
    }

    private var favoriteNotes: [Note] { sortedNotes.filter { favoriteIDs.contains($0.id) } }
    private var otherNotes: [Note] { sortedNotes.filter { !favoriteIDs.contains($0.id) } }

    /// Ordnerbaum nur ohne Suche: Treffer stehen wie bisher flach untereinander.
    private var showsFolders: Bool { !isSearching && !folderStore.folders.isEmpty }

    private func notes(in folder: NoteFolder) -> [Note] {
        sortedNotes.filter { folderStore.folderID(for: $0.id) == folder.id }
    }

    /// Ohne Ordner; Favoriten stehen oben schon in ihrem eigenen Abschnitt.
    /// Schlüssel für „Ohne Ordner“ in `collapsedRaw` (kein Ordner kann so heißen, Ordner haben UUIDs).
    private static let unfiledKey = "ohne-ordner"

    /// Markierte Notizen ohne markierte Ordner.
    private var selectedNoteIDs: Set<UUID> {
        selection.intersection(store.notes.map(\.id))
    }

    private var unfiledNotes: [Note] {
        otherNotes.filter { folderStore.folderID(for: $0.id) == nil }
    }

    var body: some View {
        List(selection: $selection) {
            if !favoriteNotes.isEmpty {
                Section(String(localized: "notes.section.favorites")) { rows(favoriteNotes) }
            }
            if showsFolders {
                Section(String(localized: "notes.folders.section")) {
                    ForEach(folderStore.folders) { folder in
                        DisclosureGroup(isExpanded: expanded(folder.id.uuidString)) {
                            rows(notes(in: folder))
                        } label: {
                            // Auswählbar wie im Finder: so erreicht der Rechtsklick das Listenmenü.
                            NotesFolderRow(folder: folder, count: notes(in: folder).count,
                                           drop: { drop($0, into: folder.id) })
                                .tag(folder.id)
                        }
                    }
                    DisclosureGroup(isExpanded: expanded(Self.unfiledKey)) {
                        rows(unfiledNotes)
                    } label: {
                        NotesUnfiledRow(count: unfiledNotes.count, drop: { drop($0, into: nil) })
                    }
                }
            } else if favoriteNotes.isEmpty {
                // No section headers at all while nothing is starred and there are no
                // folders — the common case on first use should look exactly like before.
                rows(sortedNotes)
            } else {
                Section(String(localized: "notes.section.all")) { rows(otherNotes) }
            }
            if let fileTasks, !isSearching {
                FileTasksSection(state: fileTasks)
            }
        }
        .scrollContentBackground(.hidden)
        .searchable(text: $searchText, placement: .sidebar, prompt: Text(String(localized: "notes.search.prompt")))
        .contextMenu(forSelectionType: UUID.self) { ids in selectionMenu(for: ids) }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            HStack {
                Button {
                    folderPrompt = .create(movingNotes: [])
                } label: {
                    Label(String(localized: "notes.folders.newButton"), systemImage: "folder.badge.plus")
                        .font(FamilyTheme.font(.callout))
                }
                .buttonStyle(.borderless)
                .help(String(localized: "notes.folders.newButton.help"))
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .overlay {
            if isSearching && sortedNotes.isEmpty {
                ContentUnavailableView(
                    String(localized: "notes.search.empty.title"),
                    systemImage: "magnifyingglass",
                    description: Text(String(localized: "notes.search.empty.subtitle"))
                )
            }
        }
        .notesFolderPrompts(
            prompt: $folderPrompt,
            store: folderStore,
            didCreate: { folder, noteIDs in
                if !noteIDs.isEmpty { folderStore.move(noteIDs: noteIDs, to: folder.id) }
                setExpanded(folder.id, true)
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
        .toolbar { toolbarContent }
        .alert(
            deleteTitle,
            isPresented: Binding(
                get: { !notesToDelete.isEmpty },
                set: { isPresented in if !isPresented { notesToDelete = [] } }
            )
        ) {
            Button(String(localized: "notes.delete.confirm.cancel"), role: .cancel) {
                notesToDelete = []
            }
            Button(String(localized: "notes.delete.confirm.ok"), role: .destructive) {
                for note in notesToDelete {
                    selection.remove(note.id)
                    store.delete(note)
                }
                notesToDelete = []
            }
        } message: {
            Text(String(localized: "notes.delete.confirm.body"))
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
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
                // Markierter Ordner oder Ordner der markierten Notiz. Sonst ohne Ordner.
                createNote(in: selection.count == 1 ? selection.first.flatMap(folderForNewNote) : nil)
            } label: {
                Label(String(localized: "notes.new"), systemImage: "square.and.pencil")
            }
            .help(String(localized: "notes.new.help"))
        }
    }

    private var deleteTitle: String {
        notesToDelete.count > 1
            ? String(format: String(localized: "notes.delete.confirm.titleMany"), notesToDelete.count)
            : String(localized: "notes.delete.confirm.title")
    }

    private func rows(_ notes: [Note]) -> some View {
        let order = sortedNotes.map(\.id)
        return ForEach(notes) { note in
            NoteRowView(
                note: note,
                searchTerms: searchTerms,
                sortOrder: sortOrder,
                isFavorite: favoriteIDs.contains(note.id),
                isQuickNote: quickNoteIDs.contains(note.id),
                toggleFavorite: { toggleFavorites([note.id]) }
            )
            .tag(note.id)
            .draggable(NoteDragItem.dragging(note.id, selection: selection, order: order)) {
                Label(dragTitle(for: note), systemImage: "note.text")
                    .padding(6)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 6))
            }
        }
    }

    private func dragTitle(for note: Note) -> String {
        let count = selectedNoteIDs.count
        guard selectedNoteIDs.contains(note.id), count > 1 else { return note.title }
        return String(format: String(localized: "notes.selection.count"), count)
    }

    // MARK: - Rechtsklick auf eine oder mehrere Notizen

    @ViewBuilder
    private func selectionMenu(for ids: Set<UUID>) -> some View {
        let notes = store.notes.filter { ids.contains($0.id) }
        let folders = folderStore.folders.filter { ids.contains($0.id) }
        if notes.isEmpty, let folder = folders.first {
            Button(String(format: String(localized: "notes.folders.newNoteIn"), folder.name)) {
                createNote(in: folder.id)
            }
            Button(String(localized: "notes.folders.new")) { folderPrompt = .create(movingNotes: []) }
            Divider()
            Button(String(localized: "notes.folders.deleteShort"), role: .destructive) {
                folderPrompt = .delete(folder)
            }
        } else if notes.isEmpty {
            Button(String(localized: "notes.folders.new")) { folderPrompt = .create(movingNotes: []) }
        } else {
            let allFavorite = notes.allSatisfy { favoriteIDs.contains($0.id) }
            Button {
                toggleFavorites(notes.map(\.id), makeFavorite: !allFavorite)
            } label: {
                Label(String(localized: allFavorite ? "notes.unfavorite" : "notes.favorite"),
                      systemImage: allFavorite ? "star.slash" : "star")
            }
            if let note = notes.first, notes.count == 1 {
                quickNoteButton(for: note)
            }
            let current = Set(notes.map { folderStore.folderID(for: $0.id) })
            NotesMoveToFolderMenu(
                folders: folderStore.folders,
                current: current.count == 1 ? .some(current.first ?? nil) : .none,
                move: { folderStore.move(noteIDs: notes.map(\.id), to: $0) },
                newFolder: { folderPrompt = .create(movingNotes: notes.map(\.id)) }
            )
            Button(role: .destructive) {
                notesToDelete = notes
            } label: {
                Label(notes.count == 1 ? String(localized: "notes.delete")
                      : String(format: String(localized: "notes.deleteMany"), notes.count),
                      systemImage: "trash")
            }
        }
    }

    private func quickNoteButton(for note: Note) -> some View {
        let isQuickNote = quickNoteIDs.contains(note.id)
        let quickNotesFull = NotesPreferences.quickNotes(ids: quickNoteIDs, in: store.notes).count
            >= NotesPreferences.maxQuickNotes
        return Button {
            NotesPreferences.toggleQuickNote(note.id, existing: Set(store.notes.map(\.id)))
            quickNoteIDs = NotesPreferences.quickNoteIDs
        } label: {
            Label(
                String(localized: isQuickNote ? "notes.quick.remove"
                       : quickNotesFull ? "notes.quick.full" : "notes.quick.add"),
                systemImage: "menubar.rectangle"
            )
        }
        .disabled(!isQuickNote && quickNotesFull)
    }

    // MARK: - Aktionen

    /// Eine markierte Zeile ist ein Ordner (dann dieser) oder eine Notiz (dann ihr Ordner).
    private func folderForNewNote(_ id: UUID) -> UUID? {
        folderStore.folders.contains { $0.id == id } ? id : folderStore.folderID(for: id)
    }

    private func createNote(in folderID: UUID?) {
        let note = store.create()
        if let folderID {
            folderStore.move(noteID: note.id, to: folderID)
            setExpanded(folderID, true)
        }
        selection = [note.id]
    }

    /// Ablegen auf einem Ordner (oder `nil` = „Ohne Ordner“). Nur Kennungen bestehender Notizen zählen.
    private func drop(_ items: [NoteDragItem], into folderID: UUID?) -> Bool {
        let ids = NoteDragItem.noteIDs(in: items, existing: Set(store.notes.map(\.id)))
        guard !ids.isEmpty else { return false }
        folderStore.move(noteIDs: ids, to: folderID)
        if let folderID { setExpanded(folderID, true) }
        return true
    }

    /// Ein Stern schaltet um; im Rechtsklick-Menü für mehrere gilt „alle an“ bzw. „alle aus“.
    private func toggleFavorites(_ ids: [UUID], makeFavorite: Bool? = nil) {
        for id in ids where makeFavorite.map({ $0 != favoriteIDs.contains(id) }) ?? true {
            NotesPreferences.toggleFavorite(id)
        }
        favoriteIDs = NotesPreferences.favoriteIDs
    }

    // MARK: - Auf- und Zuklappen

    private var collapsed: Set<String> {
        Set(collapsedRaw.split(separator: ",").map(String.init))
    }

    private func expanded(_ key: String) -> Binding<Bool> {
        Binding(
            get: { !collapsed.contains(key) },
            set: { setExpanded(key, $0) }
        )
    }

    private func setExpanded(_ id: UUID, _ isExpanded: Bool) {
        setExpanded(id.uuidString, isExpanded)
    }

    private func setExpanded(_ key: String, _ isExpanded: Bool) {
        var set = collapsed
        if isExpanded { set.remove(key) } else { set.insert(key) }
        // Nur Ordner, die es noch gibt — gelöschte fallen beim nächsten Umschalten heraus.
        let known = Set(folderStore.folders.map(\.id.uuidString) + [Self.unfiledKey])
        collapsedRaw = set.filter(known.contains).sorted().joined(separator: ",")
    }
}
