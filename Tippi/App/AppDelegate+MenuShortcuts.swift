import AppKit

/// Every function with a global hot key can also be reached from the menu bar
/// menu, and the menu shows the hot key that is set right now (Michael
/// 2026-12-06: „oft weiß ich die Kurzbefehle nicht"). The shortcut column is
/// refreshed each time the menu opens, so a remapped key in Settings shows up
/// immediately — before, „Tippi auslösen" showed a fixed ⇧⌘T while the real
/// hot key was ⌥⌘T.
///
/// A key equivalent on a status menu item only fires while that menu is open,
/// so showing it here registers nothing new system-wide.
extension AppDelegate {

    /// The menu entries added here (the older ones are found by their action).
    private enum ShortcutEntry: String {
        case dictation = "menu.shortcut.dictation"
        case lastDictation = "menu.shortcut.lastDictation"
        case mailDictation = "menu.shortcut.mailDictation"
        case reply = "menu.shortcut.reply"
        case voiceNote = "menu.shortcut.voiceNote"
        case emoji = "menu.shortcut.emoji"
        case screenOCR = "menu.shortcut.screenOCR"

        var identifier: NSUserInterfaceItemIdentifier { .init(rawValue) }
    }

    /// Dictation block, placed right above „Diktat-Sprache".
    func addDictationShortcutItems(to menu: NSMenu) {
        menu.addItem(shortcutItem(.dictation, action: #selector(startDictationFromMenu), symbol: "mic"))
        menu.addItem(shortcutItem(.lastDictation, action: #selector(insertLastDictationFromMenu),
                                  symbol: "arrow.uturn.backward.circle"))
        menu.addItem(shortcutItem(.mailDictation, action: #selector(startMailDictationFromMenu), symbol: "envelope"))
        menu.addItem(shortcutItem(.reply, action: #selector(startReplyFromMenu), symbol: "arrowshape.turn.up.left"))
        menu.addItem(shortcutItem(.voiceNote, action: #selector(startVoiceNoteFromMenu), symbol: "mic.badge.plus"))
    }

    /// Emoji picker and screen text, placed with the other text tools.
    func addTextShortcutItems(to menu: NSMenu) {
        menu.addItem(shortcutItem(.emoji, action: #selector(triggerEmojiPicker), symbol: "face.smiling"))
        menu.addItem(shortcutItem(.screenOCR, action: #selector(beginScreenOCRFromMenu), symbol: "text.viewfinder"))
    }

    private func shortcutItem(_ entry: ShortcutEntry, action: Selector, symbol: String) -> NSMenuItem {
        let item = NSMenuItem(title: String(localized: String.LocalizationValue(entry.rawValue)),
                              action: action, keyEquivalent: "")
        item.identifier = entry.identifier
        item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: nil)
        item.target = self
        return item
    }

    /// Called right before the menu opens: current hot keys, visibility of
    /// features that are switched off, and „Diktat beenden" while recording.
    func refreshMenuShortcuts(in menu: NSMenu) {
        func item(_ entry: ShortcutEntry) -> NSMenuItem? {
            menu.items.first { $0.identifier == entry.identifier }
        }
        func item(action: Selector) -> NSMenuItem? {
            menu.items.first { $0.action == action }
        }

        // Older entries, always visible.
        show(item(action: #selector(triggerManually)), combo: KeyComboStore.load())
        show(item(action: #selector(triggerTranslatePanel)),
             combo: TranslateSettings.isEnabled ? TranslateSettings.combo : nil)
        show(item(action: #selector(triggerSnippetSearch)),
             combo: SnippetSearchSettings.isEnabled ? SnippetSearchSettings.combo : nil)
        show(item(action: #selector(showNotesWindow)),
             combo: NotesSettings.isEnabled ? NotesSettings.combo : nil)

        // Dictation: only while dictation is switched on in Settings.
        let dictationOn = DictationSettings.isEnabled
        let recording: Bool = {
            if case .recording = dictationController.state { return true }
            return false
        }()
        if let dictationItem = item(.dictation) {
            dictationItem.title = String(localized: recording ? "menu.shortcut.dictation.stop" : "menu.shortcut.dictation")
            if DictationSettings.mode == .tapOrHold {
                show(dictationItem, combo: nil, visible: dictationOn)
                dictationItem.subtitle = String(format: String(localized: "menu.shortcut.tapOrHold"),
                                                Self.modifierLabel(DictationSettings.tapOrHoldModifier))
            } else {
                show(dictationItem, combo: DictationSettings.combo, visible: dictationOn)
            }
        }
        show(item(.lastDictation), combo: LastDictationSettings.isEnabled ? LastDictationSettings.combo : nil,
             visible: dictationOn)
        show(item(.mailDictation), combo: MailDictationSettings.combo,
             visible: dictationOn && MailDictationSettings.isEnabled)
        show(item(.reply), combo: ReplySettings.hotkeyEnabled ? ReplySettings.combo : nil,
             visible: dictationOn && ReplySettings.isEnabled)
        show(item(.voiceNote), combo: NotesSettings.voiceCombo,
             visible: dictationOn && NotesSettings.isVoiceEnabled)

        show(item(.emoji), combo: EmojiSettings.isPickerEnabled ? EmojiSettings.combo : nil)
        // Screen text needs the screen recording permission; the entry only
        // exists while the user has switched the feature on.
        show(item(.screenOCR), combo: ScreenOCRSettings.combo, visible: ScreenOCRSettings.isEnabled)
    }

    private func show(_ item: NSMenuItem?, combo: KeyCombo?, visible: Bool = true) {
        guard let item else { return }
        item.isHidden = !visible
        item.subtitle = nil
        if let combo, let key = Self.keyEquivalent(for: combo.keyCode) {
            item.keyEquivalent = key
            item.keyEquivalentModifierMask = combo.modifiers
        } else {
            item.keyEquivalent = ""
            item.keyEquivalentModifierMask = []
            // Keys AppKit cannot show as a key equivalent (F-keys, space …)
            // still get named, as a second line.
            if let combo { item.subtitle = combo.displayString }
        }
    }

    /// The character AppKit needs for a key equivalent, or nil for keys that
    /// have none (function keys, space, arrows) — those go into the subtitle.
    static func keyEquivalent(for keyCode: UInt16) -> String? {
        let name = KeyCombo.keyName(for: keyCode)
        guard name.count == 1, let scalar = name.unicodeScalars.first,
              scalar.isASCII, scalar.properties.isAlphabetic || CharacterSet.decimalDigits.contains(scalar)
                || ",.-=;'/\\[]`".unicodeScalars.contains(scalar) else { return nil }
        return name.lowercased()
    }

    /// „rechte option-Taste" — key named by its label, as on the keyboard.
    static func modifierLabel(_ key: ModifierKey) -> String {
        let (side, name): (String, String) = {
            switch key {
            case .leftShift: return ("left", "shift")
            case .rightShift: return ("right", "shift")
            case .leftControl: return ("left", "control")
            case .rightControl: return ("right", "control")
            case .leftOption: return ("left", "option")
            case .rightOption: return ("right", "option")
            case .leftCommand: return ("left", "command")
            case .rightCommand: return ("right", "command")
            }
        }()
        return String(format: String(localized: String.LocalizationValue("menu.shortcut.side.\(side)")), name)
    }

    // MARK: - Actions

    /// Dictation needs a ready speech model; without one the hot key is not
    /// registered either. Said, not swallowed.
    private func speechReadyOrSay() -> Bool {
        guard SpeechEngine.isCurrentEngineReady else {
            ToastWindowController.shared.show(message: String(localized: "menu.shortcut.speechNotReady"))
            return false
        }
        return true
    }

    @objc func startDictationFromMenu() {
        guard speechReadyOrSay() else { return }
        Task { @MainActor in
            await dictationController.toggle(targetApp: resolvedSourceAppForCapture(), notesTextView: nil)
        }
    }

    @objc func startMailDictationFromMenu() {
        guard speechReadyOrSay() else { return }
        Task { @MainActor in
            await dictationController.toggle(targetApp: resolvedSourceAppForCapture(), notesTextView: nil, source: .mail)
        }
    }

    @objc func startReplyFromMenu() {
        guard speechReadyOrSay() else { return }
        Task { @MainActor in
            await dictationController.toggle(targetApp: resolvedSourceAppForCapture(), source: .reply)
        }
    }

    @objc func startVoiceNoteFromMenu() {
        guard speechReadyOrSay() else { return }
        Task { @MainActor in await handleVoiceNoteHotkey() }
    }

    /// Works from the menu even when the hot key for it is switched off: the
    /// text sits in memory either way. The short wait lets the menu close and
    /// the previous app take the keyboard again before the paste goes out.
    @objc func insertLastDictationFromMenu() {
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(150))
            await insertLastDictation()
        }
    }

    @objc func beginScreenOCRFromMenu() {
        beginScreenOCR()
    }
}
