import AppKit
import SwiftUI

/// Split view: note list on the left, editor for the selected note on the
/// right. Refreshes the store on appear — the "refresh on open, not live"
/// sync model agreed for v1 (see `NotesStore`).
struct NotesRootView: View {
    @ObservedObject private var store = NotesStore.shared
    /// Mehrfachauswahl seit den Ordnern (2026-12-02); der Editor zeigt nur bei genau einer Notiz etwas.
    @State private var selection: Set<UUID> = []
    @State private var isPinned: Bool = NotesPreferences.isPinned
    @State private var columnVisibility: NavigationSplitViewVisibility =
        NotesSettings.isSidebarVisible ? .all : .detailOnly

    /// Applies the actual AppKit-level pin (window level + collection
    /// behavior) — this view only owns the toolbar icon's on/off state.
    var onTogglePin: () -> Void = {}

    /// Note to select next — set before the window is shown, read on appear
    /// (new window) or on `.selectNote` (window already open).
    static var requestedNoteID: UUID?

    static func requestSelection(of id: UUID) {
        requestedNoteID = id
        NotificationCenter.default.post(name: .selectNote, object: nil)
    }

    var body: some View {
        NavigationSplitView(columnVisibility: $columnVisibility) {
            NotesListView(store: store, selection: $selection)
                .navigationSplitViewColumnWidth(min: 180, ideal: 220, max: 320)
        } detail: {
            // Markierte Ordner (Rechtsklick-Ziel) zählen hier nicht mit.
            let notes = store.notes.filter { selection.contains($0.id) }
            if notes.count == 1, let note = notes.first {
                NotesEditorView(store: store, note: note)
                    .id(note.id) // forces the editor's @State to reset when switching notes
            } else if notes.count > 1 {
                ContentUnavailableView(
                    String(format: String(localized: "notes.selection.count"), notes.count),
                    systemImage: "square.stack",
                    description: Text(String(localized: "notes.selection.subtitle"))
                )
            } else {
                ContentUnavailableView(
                    String(localized: "notes.empty.title"),
                    systemImage: "note.text",
                    description: Text(String(localized: "notes.empty.subtitle"))
                )
            }
        }
        .onAppear {
            store.refresh()
            if let requested = Self.requestedNoteID {
                selection = [requested]
                Self.requestedNoteID = nil
            } else if selection.isEmpty, let first = store.notes.first?.id {
                selection = [first]
            }
        }
        // „Im Notizfenster öffnen“ from the quick-notes popover while this window already exists.
        .onReceive(NotificationCenter.default.publisher(for: .selectNote)) { _ in
            if let requested = Self.requestedNoteID {
                selection = [requested]
                Self.requestedNoteID = nil
            }
        }
        .frame(minWidth: 480, minHeight: 320)
        // Also catches collapsing the list by dragging the divider.
        .onChange(of: columnVisibility) { _, visibility in
            NotesSettings.isSidebarVisible = visibility != .detailOnly
        }
        .onReceive(NotificationCenter.default.publisher(for: .toggleNotesSidebar)) { _ in
            toggleSidebar()
        }
        // Our own button below carries the tooltip; the automatic one would be a second.
        .toolbar(removing: .sidebarToggle)
        // Without this the toolbar paints its own opaque strip across the full
        // window width, which sits visibly on top of the glass below it — the
        // "seam" seen on 2026-09-13. Hiding the titlebar chrome alone (see
        // NotesWindowController) is only half the fix; the toolbar backdrop has
        // to go with it, otherwise the edge just moves down a few points.
        .toolbarBackground(.hidden, for: .windowToolbar)
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button {
                    toggleSidebar()
                } label: {
                    Label(String(localized: "notes.sidebar.toggle"), systemImage: "sidebar.left")
                }
                .help(String(localized: "notes.sidebar.toggle.help"))
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    // `changeFont(_:)` only reaches the text view via the
                    // responder chain if it's already first responder at the
                    // moment a font gets picked in the panel. Clicking this
                    // toolbar button is very often the very first thing a
                    // user does after opening a note — the editor was never
                    // clicked into, so it was never first responder, and the
                    // font choice silently went nowhere. Real bug report,
                    // 2026-09-13: "Die Schriftarten werden nicht übernommen."
                    // Forcing focus onto the editor's text view here, right
                    // before the panel opens, makes it work regardless of
                    // whatever had focus a moment ago.
                    if let window = NSApp.keyWindow,
                       let textView = window.contentView?.firstDescendant(ofType: PlainTextEditor.PasteAwareTextView.self) {
                        window.makeFirstResponder(textView)
                    }
                    NSFontManager.shared.orderFrontFontPanel(nil)
                } label: {
                    Label(String(localized: "notes.font.choose"), systemImage: "textformat")
                }
                .help(String(localized: "notes.font.choose"))
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isPinned.toggle()
                    onTogglePin()
                } label: {
                    Label(pinLabel, systemImage: isPinned ? "pin.fill" : "pin")
                }
                .help(pinLabel)
            }
        }
    }

    private func toggleSidebar() {
        withAnimation {
            columnVisibility = columnVisibility == .detailOnly ? .all : .detailOnly
        }
    }

    private var pinLabel: String {
        String(localized: isPinned ? "notes.pin.unpin" : "notes.pin.pin")
    }
}
