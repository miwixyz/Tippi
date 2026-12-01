import SwiftUI

/// Spotlight-style snippet search: type to filter, ↑/↓ to move, Return to
/// insert, ⌘1/⌘2 to rewrite the selected snippet more formally / more casually
/// first. Plain and light on purpose — it should appear and get out of the way.
struct SnippetSearchView: View {
    @ObservedObject var model: SnippetSearchModel
    let onInsert: () -> Void
    let onRewrite: (SnippetTone) -> Void

    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            searchField
            Divider()
            switch model.phase {
            case .list:
                if model.results.isEmpty { emptyState } else { list }
            case .rewriting(let tone, let provider):
                rewriting(tone: tone, provider: provider)
            case .rewritten(let text, let tone, let provider):
                rewritten(text: text, tone: tone, provider: provider)
            case .failed(let message):
                failed(message)
            }
            Divider()
            footer
        }
        .frame(width: 480)
        .floatingPanel()
        .onAppear { isSearchFocused = true }
        // The field is disabled outside the list; Escape back from a rewrite must
        // hand it the focus again, or typing goes nowhere (audit 2026-12-01).
        .onChange(of: model.phase) { _, phase in
            if phase == .list { isSearchFocused = true }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "text.badge.plus")
                .foregroundStyle(FamilyTheme.textSecondary)
            TextField(String(localized: "snippetSearch.placeholder"), text: $model.query)
                .textFieldStyle(.plain)
                .font(FamilyTheme.font(15, weight: .medium))
                .focused($isSearchFocused)
                .disabled(model.phase != .list)
                // Return is handled by the panel's key monitor; this keeps the field from beeping.
                .onSubmit { onInsert() }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    private var list: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 2) {
                    ForEach(Array(model.results.enumerated()), id: \.element.id) { index, snippet in
                        row(snippet, isSelected: index == model.selectedIndex)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                model.selectedIndex = index
                                onInsert()
                            }
                            .onHover { if $0 { model.selectedIndex = index } }
                            .id(snippet.id)
                    }
                }
                .padding(6)
            }
            .frame(height: 260)
            .onChange(of: model.keyboardScrollRequest) { _, _ in
                guard let id = model.selected?.id else { return }
                withAnimation(.easeOut(duration: 0.12)) { proxy.scrollTo(id, anchor: .center) }
            }
        }
    }

    private func row(_ snippet: SearchableSnippet, isSelected: Bool) -> some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(snippet.displayTitle)
                        .font(FamilyTheme.font(13, weight: .semibold))
                        .lineLimit(1)
                    if !snippet.title.isEmpty {
                        Text(snippet.trigger)
                            .font(FamilyTheme.font(11, relativeTo: .caption2))
                            .foregroundStyle(FamilyTheme.textSecondary)
                            .lineLimit(1)
                    }
                }
                Text(snippet.preview)
                    .font(FamilyTheme.font(12, relativeTo: .footnote))
                    .foregroundStyle(FamilyTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if isSelected {
                toneButton(.formal)
                toneButton(.casual)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isSelected ? FamilyTheme.accent.opacity(0.14) : Color.clear)
        )
    }

    private func toneButton(_ tone: SnippetTone) -> some View {
        Button { onRewrite(tone) } label: {
            Text(Self.label(for: tone))
                .font(FamilyTheme.font(11, weight: .medium, relativeTo: .caption2))
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .help(Self.shortcutHelp(for: tone))
    }

    private func rewriting(tone: SnippetTone, provider: String) -> some View {
        VStack(spacing: 10) {
            ProgressView().controlSize(.small)
            Text(String(format: String(localized: "snippetSearch.rewriting"), Self.label(for: tone), provider))
                .font(FamilyTheme.font(12, relativeTo: .footnote))
                .foregroundStyle(FamilyTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(height: 260)
        .frame(maxWidth: .infinity)
    }

    private func rewritten(text: String, tone: SnippetTone, provider: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(String(format: String(localized: "snippetSearch.rewritten.header"), Self.label(for: tone), provider))
                .font(FamilyTheme.font(11, weight: .medium, relativeTo: .caption2))
                .foregroundStyle(FamilyTheme.textSecondary)
            ScrollView {
                Text(text)
                    .font(FamilyTheme.font(13, relativeTo: .body))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .frame(height: 260)
    }

    private func failed(_ message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
            Text(message)
                .font(FamilyTheme.font(12, relativeTo: .footnote))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(height: 260)
        .frame(maxWidth: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 6) {
            Image(systemName: "text.badge.plus")
                .font(.system(size: 22))
                .foregroundStyle(.tertiary)
            Text(String(localized: model.snippets.isEmpty ? "snippetSearch.empty.none" : "snippetSearch.empty.noMatch"))
                .font(FamilyTheme.font(13, relativeTo: .footnote))
                .foregroundStyle(FamilyTheme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .frame(height: 260)
        .frame(maxWidth: .infinity)
    }

    private var footer: some View {
        HStack {
            Spacer()
            Text(String(localized: footerKey))
                .font(FamilyTheme.font(10, relativeTo: .caption2))
                .foregroundStyle(FamilyTheme.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
    }

    private var footerKey: String.LocalizationValue {
        switch model.phase {
        case .list: return "snippetSearch.footer.list"
        case .rewriting: return "snippetSearch.footer.rewriting"
        case .rewritten: return "snippetSearch.footer.rewritten"
        case .failed: return "snippetSearch.footer.failed"
        }
    }

    static func label(for tone: SnippetTone) -> String {
        switch tone {
        case .formal: return String(localized: "snippetSearch.tone.formal")
        case .casual: return String(localized: "snippetSearch.tone.casual")
        }
    }

    private static func shortcutHelp(for tone: SnippetTone) -> String {
        switch tone {
        case .formal: return String(localized: "snippetSearch.tone.formal.help")
        case .casual: return String(localized: "snippetSearch.tone.casual.help")
        }
    }
}
