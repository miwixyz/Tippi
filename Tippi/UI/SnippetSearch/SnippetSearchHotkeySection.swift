import SwiftUI

/// Settings → Hotkeys: switch and key combo of the snippet search (⌥⌘B).
/// Own file like `ReplySettingsSection`, so SettingsView.swift does not grow.
struct SnippetSearchHotkeySection: View {
    @ObservedObject private var manager: HotkeyManager
    @State private var enabled = SnippetSearchSettings.isEnabled
    @State private var combo = SnippetSearchSettings.combo

    init() {
        // Detached fallback only if the delegate is missing (cannot happen while Settings is open).
        _manager = ObservedObject(wrappedValue: AppDelegate.shared?.snippetSearchHotkeyManager ?? HotkeyManager(id: 912))
    }

    private var conflict: String? {
        let own = String(localized: "hotkeyName.snippetSearch")
        return MailDictationSettings.conflict(of: combo, in: MailDictationSettings.takenCombos().filter { $0.name != own })
    }

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 10) {
                Toggle(isOn: $enabled) {
                    Text(String(localized: "settings.hotkeys.snippetSearch.header"))
                        .font(FamilyTheme.font(.headline))
                }
                .onChange(of: enabled) { _, new in
                    SnippetSearchSettings.isEnabled = new
                    AppDelegate.shared?.restartSnippetSearchHotkey()
                }

                Text(String(localized: "settings.hotkeys.snippetSearch.intro"))
                    .font(FamilyTheme.font(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                if enabled {
                    HotkeyRecorderField(combo: $combo)
                        .onChange(of: combo) { _, new in
                            SnippetSearchSettings.combo = new
                            AppDelegate.shared?.restartSnippetSearchHotkey()
                        }
                    if let conflict {
                        Label(String(format: String(localized: "settings.voice.dictation.mail.conflict"), conflict),
                              systemImage: "exclamationmark.triangle.fill")
                            .font(FamilyTheme.font(.caption))
                            .foregroundStyle(.orange)
                    }
                    HStack {
                        Button(String(localized: "settings.hotkeys.reset.generic")) { combo = .snippetSearchDefault }
                            .buttonStyle(.bordered)
                        Button(String(localized: "settings.hotkeys.testTrigger")) {
                            AppDelegate.shared?.triggerSnippetSearch()
                        }
                        .buttonStyle(.borderedProminent).tint(FamilyTheme.accentFill)
                        Spacer()
                    }
                    if !manager.isActive {
                        Text(manager.lastError ?? String(localized: "settings.hotkeys.inactive.combo"))
                            .font(FamilyTheme.font(.caption))
                            .foregroundStyle(.orange)
                    }
                }
            }
            .padding(6)
        }
    }
}
