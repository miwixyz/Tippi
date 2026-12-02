import SwiftUI

/// Eine Zeile der Notizliste: Titel, Suchausschnitt, Datum, Schnellnotiz-Zeichen, Stern.
/// Aus `NotesListView` herausgelöst, als die Liste Ordner bekam (2026-12-02).
struct NoteRowView: View {
    let note: Note
    let searchTerms: [String]
    let sortOrder: NoteSortOrder
    let isFavorite: Bool
    let isQuickNote: Bool
    let toggleFavorite: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 4) {
            VStack(alignment: .leading, spacing: 2) {
                Text(NoteSearch.highlighted(note.title, terms: searchTerms))
                    .font(FamilyTheme.font(.callout))
                    .lineLimit(1)
                // Nur während der Suche: Ausschnitt ab dem ersten Treffer im Text unter dem Titel.
                if !searchTerms.isEmpty {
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
            Button(action: toggleFavorite) {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .foregroundStyle(isFavorite ? Color.yellow : Color.secondary.opacity(0.5))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(String(localized: isFavorite ? "notes.unfavorite" : "notes.favorite")))
            .help(String(localized: isFavorite ? "notes.unfavorite" : "notes.favorite"))
        }
    }
}
