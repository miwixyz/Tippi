import Foundation

/// One row of the snippet search (⌥⌘B). Carries no `SnippetAction` on purpose:
/// the panel looks the action up again via `SnippetStore.action(forTrigger:)`
/// right before resolving, so a snippet revoked while the panel is open does
/// not run (docs/SECURE-DESIGN-bausteinsuche.md).
struct SearchableSnippet: Equatable, Identifiable {
    let trigger: String
    /// Empty when the snippet has no name — the view shows the trigger then.
    let title: String
    /// Unresolved template text (variables as `{{name}}`), for matching and preview.
    let text: String

    var id: String { trigger }

    var displayTitle: String { title.isEmpty ? trigger : title }

    /// One line, at most 80 characters — line breaks shown as ⏎ like the „:“ list.
    var preview: String {
        let oneLine = SnippetCursorHint.split(text).text.replacingOccurrences(of: "\n", with: " ⏎ ")
        return oneLine.count > 80 ? String(oneLine.prefix(80)) + "…" : oneLine
    }
}

/// Filtering and ordering for the snippet search. Pure, so it is unit-tested
/// without a panel or a store.
enum SnippetSearch {
    /// Empty query: all snippets, titled ones first, each group alphabetical.
    /// Otherwise every query word must occur somewhere (title, trigger or text,
    /// case- and diacritic-insensitive); rows rank by where the first word hits:
    /// title start, title, trigger, text.
    static func rank(query: String, in snippets: [SearchableSnippet]) -> [SearchableSnippet] {
        let words = query
            .split(whereSeparator: \.isWhitespace)
            .map { normalize(String($0)) }
            .filter { !$0.isEmpty }

        guard !words.isEmpty else {
            return snippets.sorted {
                ($0.title.isEmpty ? 1 : 0, normalize($0.displayTitle)) < ($1.title.isEmpty ? 1 : 0, normalize($1.displayTitle))
            }
        }

        let scored: [(snippet: SearchableSnippet, score: Int)] = snippets.compactMap { snippet in
            let title = normalize(snippet.title)
            let trigger = normalize(snippet.trigger)
            let text = normalize(snippet.text)
            let haystack = title + " " + trigger + " " + text
            guard words.allSatisfy(haystack.contains) else { return nil }
            let first = words[0]
            let score: Int
            if title.hasPrefix(first) || title.contains(" " + first) {
                score = 0
            } else if title.contains(first) {
                score = 1
            } else if trigger.contains(first) {
                score = 2
            } else {
                score = 3
            }
            return (snippet, score)
        }
        return scored
            .sorted { ($0.score, normalize($0.snippet.displayTitle)) < ($1.score, normalize($1.snippet.displayTitle)) }
            .map(\.snippet)
    }

    static func normalize(_ string: String) -> String {
        string.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}

/// Switch and key combo of the snippet search. On by default, ⌥⌘B — an explicit
/// key combo has no ambient side effects.
@MainActor
enum SnippetSearchSettings {
    /// `.standard` in the app, a throwaway suite in tests (never `.standard` there).
    static var store: UserDefaults = .standard
    private static let enabledKey = "snippetSearch.enabled.v1"
    private static let comboKey = "snippetSearch.hotkeyCombo.v1"

    static var isEnabled: Bool {
        get { store.object(forKey: enabledKey) as? Bool ?? true }
        set { store.set(newValue, forKey: enabledKey) }
    }

    static var combo: KeyCombo {
        get {
            guard let data = store.data(forKey: comboKey),
                  let combo = try? JSONDecoder().decode(KeyCombo.self, from: data) else { return .snippetSearchDefault }
            return combo
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) { store.set(data, forKey: comboKey) }
        }
    }
}
