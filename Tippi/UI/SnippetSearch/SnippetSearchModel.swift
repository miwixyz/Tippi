import Foundation

/// Shared state between `SnippetSearchPanel` (keyboard, insertion, AI calls)
/// and `SnippetSearchView` (rendering). Separate object for the same reason as
/// `EmojiPickerModel`: arrow keys live in the panel's NSEvent monitor.
@MainActor
final class SnippetSearchModel: ObservableObject {
    enum Phase: Equatable {
        /// Searching and picking.
        case list
        /// Waiting for the provider to rewrite `trigger`.
        case rewriting(tone: SnippetTone, provider: String)
        /// The rewritten text, shown before anything is inserted.
        case rewritten(text: String, tone: SnippetTone, provider: String)
        /// Rewrite failed; the original stays insertable with Return.
        case failed(message: String)
    }

    @Published var query: String = "" {
        didSet {
            guard query != oldValue else { return }
            refresh()
        }
    }
    @Published private(set) var results: [SearchableSnippet] = []
    @Published var selectedIndex: Int = 0
    /// Bumped only by keyboard navigation, so hover never scrolls the list
    /// under the pointer (same lesson as the emoji grid, audit 2026-09-27).
    @Published private(set) var keyboardScrollRequest = 0
    @Published var phase: Phase = .list

    let snippets: [SearchableSnippet]

    init(snippets: [SearchableSnippet]) {
        self.snippets = snippets
        refresh()
    }

    var selected: SearchableSnippet? {
        results.indices.contains(selectedIndex) ? results[selectedIndex] : nil
    }

    var isRewriting: Bool {
        if case .rewriting = phase { return true }
        return false
    }

    func refresh() {
        results = SnippetSearch.rank(query: query, in: snippets)
        selectedIndex = 0
    }

    func moveSelection(by delta: Int) {
        guard phase == .list, !results.isEmpty else { return }
        selectedIndex = min(max(selectedIndex + delta, 0), results.count - 1)
        keyboardScrollRequest += 1
    }
}
