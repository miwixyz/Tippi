import AppKit
import Carbon

/// Bausteinsuche (⌥⌘B): hot key and menu wiring. Panel: `SnippetSearchPanel`,
/// settings: `SnippetSearchSettings`, design: docs/SECURE-DESIGN-bausteinsuche.md.
extension AppDelegate {
    /// (Re)registers the snippet search hot key. Call after the setting changes.
    /// No readiness gate, like the emoji picker — the switch alone decides.
    func restartSnippetSearchHotkey() {
        snippetSearchHotkeyManager.stop()
        guard SnippetSearchSettings.isEnabled else {
            snippetSearchPanel.close()
            NSLog("Tippi: snippet search hot key inactive (disabled in settings)")
            return
        }
        let combo = SnippetSearchSettings.combo
        let own = String(localized: "hotkeyName.snippetSearch")
        if let taken = MailDictationSettings.conflict(of: combo, in: MailDictationSettings.takenCombos().filter { $0.name != own }) {
            NSLog("Tippi: snippet search hot key not registered — \(combo.displayString) already used by \(taken)")
            return
        }
        var flags: UInt32 = 0
        let m = combo.modifiers
        if m.contains(.command) { flags |= UInt32(cmdKey) }
        if m.contains(.option) { flags |= UInt32(optionKey) }
        if m.contains(.control) { flags |= UInt32(controlKey) }
        if m.contains(.shift) { flags |= UInt32(shiftKey) }
        snippetSearchHotkeyManager.update(trigger: .combo(keyCode: UInt32(combo.keyCode), carbonModifierFlags: flags))
        snippetSearchHotkeyManager.start { [weak self] in
            self?.snippetSearchPanel.toggle()
        }
        NSLog("Tippi: snippet search hot key registered (\(combo.displayString))")
    }

    /// Opens the snippet search without a key press — menu bar entry and the
    /// "test" button in Settings, so a hot key that never registered can be told
    /// apart from a broken feature.
    @objc func triggerSnippetSearch() {
        Task { @MainActor in
            snippetSearchPanel.toggle()
        }
    }
}
