import AppKit
import Carbon.HIToolbox
import os
import SwiftUI

private let searchLog = Logger(subsystem: "com.tippi.app", category: "snippet-search")

/// Key-capable because it owns a real search field (CLAUDE.md anti-footgun:
/// panels with a text field must be key, button-only bars must not).
private final class NonActivatingKeyPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    override var acceptsFirstResponder: Bool { true }
}

/// Bausteinsuche (⌥⌘B): floating search over the user's snippets. Built like
/// `EmojiPickerPanel`; security rules in docs/SECURE-DESIGN-bausteinsuche.md.
@MainActor
final class SnippetSearchPanel {
    private let store: SnippetStore
    private var panel: NSPanel?
    private var model: SnippetSearchModel?
    private var keyMonitor: Any?
    private var globalMouseMonitor: Any?
    private var appearanceObserver: NSObjectProtocol?
    private var resignKeyObserver: NSObjectProtocol?
    private var rewriteTask: Task<Void, Never>?
    /// The snippet a rewrite belongs to — fixed when the rewrite starts.
    private var rewriteTrigger: String?

    /// The app in front when the panel opened — text goes back there.
    private var targetApp: NSRunningApplication?

    init(store: SnippetStore) {
        self.store = store
    }

    var isOpen: Bool { panel != nil }

    func toggle() {
        if isOpen { close() } else { show() }
    }

    private func show() {
        guard panel == nil else { return }
        guard !IsSecureEventInputEnabled() else {
            ToastWindowController.shared.show(message: String(localized: "snippetSearch.toast.secure"))
            return
        }
        targetApp = NSWorkspace.shared.frontmostApplication

        let model = SnippetSearchModel(snippets: store.searchableSnippets())
        self.model = model

        let view = SnippetSearchView(
            model: model,
            onInsert: { [weak self] in self?.handleReturn() },
            onRewrite: { [weak self] tone in self?.rewrite(tone) }
        )
        let hosting = NSHostingController(rootView: view)
        hosting.sizingOptions = [.intrinsicContentSize]

        let panel = NonActivatingKeyPanel(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 340),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.contentViewController = hosting
        panel.isFloatingPanel = true
        panel.becomesKeyOnlyIfNeeded = false
        panel.level = .popUpMenu
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.worksWhenModal = true
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = true

        // Upper third, centred — same spot as the emoji picker and Spotlight.
        if let screen = NSScreen.main {
            let frame = screen.visibleFrame
            let x = frame.midX - panel.frame.width / 2
            let y = frame.maxY - frame.height * 0.32 - panel.frame.height
            panel.setFrameOrigin(NSPoint(x: x, y: y))
        } else {
            panel.center()
        }

        self.panel = panel
        installKeyMonitor(model: model)

        globalMouseMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            Task { @MainActor in self?.close() }
        }

        panel.appearance = AppearanceSettings.panelAppearance()
        appearanceObserver = DistributedNotificationCenter.default().addObserver(
            forName: Notification.Name("AppleInterfaceThemeChangedNotification"),
            object: nil,
            queue: .main
        ) { [weak panel] _ in
            Task { @MainActor in panel?.appearance = AppearanceSettings.panelAppearance() }
        }

        panel.makeKeyAndOrderFront(nil)
        resignKeyObserver = NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification, object: panel, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.close() }
        }
    }

    /// Local monitor (never a CGEvent tap): sees only events routed to Tippi,
    /// and only this panel's — a focused TextField would swallow ↑/↓ itself.
    private func installKeyMonitor(model: SnippetSearchModel) {
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self, self.isOpen, event.window === self.panel else { return event }
            let command = event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command

            switch Int(event.keyCode) {
            case kVK_Escape:
                if model.phase == .list { self.close() } else { self.backToList() }
                return nil
            case kVK_Return, kVK_ANSI_KeypadEnter:
                self.handleReturn()
                return nil
            case kVK_DownArrow:
                model.moveSelection(by: 1)
                return nil
            case kVK_UpArrow:
                model.moveSelection(by: -1)
                return nil
            case kVK_ANSI_1 where command:
                self.rewrite(.formal)
                return nil
            case kVK_ANSI_2 where command:
                self.rewrite(.casual)
                return nil
            default:
                return event
            }
        }
    }

    // MARK: - Actions

    private func handleReturn() {
        guard let model else { return }
        switch model.phase {
        case .list, .failed:
            guard let trigger = rewriteTrigger ?? model.selected?.trigger else { return }
            insertOriginal(trigger: trigger)
        case .rewritten(let text, _, _):
            insertRewritten(text)
        case .rewriting:
            return
        }
    }

    private func backToList() {
        rewriteTask?.cancel()
        rewriteTask = nil
        rewriteTrigger = nil
        model?.phase = .list
    }

    private func rewrite(_ tone: SnippetTone) {
        guard let model, model.phase == .list, let trigger = model.selected?.trigger else { return }
        rewriteTrigger = trigger
        model.phase = .rewriting(tone: tone, provider: SnippetRewriter.providerName(for: tone))
        let appName = targetApp?.localizedName ?? ""
        rewriteTask = Task { @MainActor [weak self] in
            guard let self else { return }
            // Same gate as typing the trigger, checked again now — not when the list was built.
            guard let action = self.store.action(forTrigger: trigger) else {
                model.phase = .failed(message: String(localized: "snippetSearch.error.gone"))
                return
            }
            let resolved = await self.store.resolve(action)
            do {
                let result = try await SnippetRewriter.rewrite(resolved, tone: tone, appName: appName)
                guard !Task.isCancelled, self.model === model else { return }
                model.phase = .rewritten(text: result.text, tone: tone, provider: result.providerDisplay)
                self.logToHistory(result, tone: tone, input: resolved, appName: appName)
            } catch {
                guard !Task.isCancelled, self.model === model else { return }
                searchLog.error("snippet rewrite failed — \(LLMError.logSummary(error), privacy: .public)")
                model.phase = .failed(message: Self.message(for: error))
            }
        }
    }

    private func insertOriginal(trigger: String) {
        let app = targetApp
        close()
        Task { @MainActor in
            guard !IsSecureEventInputEnabled() else {
                ToastWindowController.shared.show(message: String(localized: "snippetSearch.toast.secure"))
                return
            }
            // Re-checked right before running: a snippet revoked or changed
            // while the panel was open must not expand.
            guard let action = store.action(forTrigger: trigger) else {
                ToastWindowController.shared.show(message: String(localized: "snippetSearch.error.gone"))
                return
            }
            let text = await store.resolve(action)
            await SnippetTextInjector.insert(text, into: app)
        }
    }

    private func insertRewritten(_ text: String) {
        let app = targetApp
        close()
        Task { @MainActor in
            guard !IsSecureEventInputEnabled() else {
                ToastWindowController.shared.show(message: String(localized: "snippetSearch.toast.secure"))
                return
            }
            // AI output into a terminal goes in as one line: a newline there would run a command.
            let isCommandTarget = app?.bundleIdentifier.map(DictationSettings.commandCapableBundleIDs.contains) ?? false
            await TextInsertion.insertViaClipboard(isCommandTarget ? DictationController.singleLine(text) : text, into: app)
        }
    }

    private func logToHistory(_ result: CompletionResult, tone: SnippetTone, input: String, appName: String) {
        do {
            try HistoryStore.shared.append(
                appName: appName, promptTitle: SnippetSearchView.label(for: tone), provider: result.providerID,
                model: result.model, language: nil, latencyMs: Int((result.duration * 1000).rounded()),
                input: SnippetCursorHint.split(input).text, output: result.text)
        } catch {
            searchLog.error("history append failed — \(error.localizedDescription, privacy: .private)")
        }
    }

    private static func message(for error: Error) -> String {
        switch error {
        case LLMError.noProviderConfigured, LLMError.noAPIKey:
            return String(localized: "snippetSearch.error.noProvider")
        default:
            return error.localizedDescription
        }
    }

    func close() {
        rewriteTask?.cancel()
        rewriteTask = nil
        rewriteTrigger = nil
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
        if let monitor = globalMouseMonitor {
            NSEvent.removeMonitor(monitor)
            globalMouseMonitor = nil
        }
        if let observer = appearanceObserver {
            DistributedNotificationCenter.default().removeObserver(observer)
            appearanceObserver = nil
        }
        if let observer = resignKeyObserver {
            NotificationCenter.default.removeObserver(observer)
            resignKeyObserver = nil
        }
        panel?.orderOut(nil)
        panel = nil
        model = nil
        targetApp = nil
    }
}
