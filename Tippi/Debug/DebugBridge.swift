#if DEBUG
import AppKit
import ApplicationServices
import AVFoundation
import IOKit.hid
import OSLog
import ScreenCaptureKit
import Security
import SwiftUI

/// Befehlskanal der Bild-Testkopie (docs/SECURE-DESIGN-befehlskanal.md), nur Debug-Build und nur mit Kennung
/// `dev.mwlr.tippi.bild`. Befehle kommen über `debug.sock` (`DebugSocketServer`: Audit-Token gegen
/// `DebugCommand.ctlRequirement` vor dem ersten Byte). Antworten liegen als `Antworten/<id>.json`, Bilder als
/// `Bilder/<id>-<fenster>.png` im eigenen Ordner `~/Library/Application Support/Tippi Bild` (0700).
///
/// Für ein Bild öffnet die Kopie ein eigenes Einstellungsfenster, in dem genau EIN Reiter geladen ist (B5) –
/// das normale Fenster lädt alle Reiter gleichzeitig, auch Anbieter, Snippets und Verlauf.
@MainActor
final class DebugBridge {
    private static let log = Logger(subsystem: "com.tippi.app", category: "debug")
    private static var current: DebugBridge?

    private let directory: URL
    private var server: DebugSocketServer?
    private var windows: [String: NSWindow] = [:]

    private init(directory: URL) {
        self.directory = directory
    }

    static var directory: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Tippi Bild", isDirectory: true)
    }

    /// Erlaubte Fenster → einziger geladener Reiter.
    private static func tab(for window: String) -> SettingsTab? {
        switch window {
        case DebugCommand.settingsWindow: return .general
        case DebugCommand.helpWindow: return .help
        case DebugCommand.aboutWindow: return .about
        default: return nil
        }
    }

    static func start() {
        let dir = directory
        guard BildKopie.isActive, current == nil, DebugSocketServer.prepareDirectory(dir) else {
            log.error("Befehlskanal aus: Ordner")
            return
        }
        var req: SecRequirement?
        guard SecRequirementCreateWithString(DebugCommand.ctlRequirement as CFString, [], &req) == errSecSuccess,
              let req else {
            log.error("Befehlskanal aus: Anforderung ungültig")
            return
        }
        let bridge = DebugBridge(directory: dir)
        let server = DebugSocketServer(socketPath: dir.appendingPathComponent("debug.sock").path, requirement: req) { command in
            Task { @MainActor in await bridge.handle(command) }
        }
        do {
            try server.start()
            bridge.server = server
            current = bridge
            log.notice("Befehlskanal bereit")
        } catch {
            log.error("Befehlskanal aus: \(String(describing: error), privacy: .public)")
        }
    }

    private func handle(_ command: DebugCommand) async {
        var answer: [String: Any] = ["v": 1, "id": command.id]
        switch command.kind {
        case .status:
            answer["status"] = status()
        case .appearance(let mode):
            AppearanceSettings.mode = AppearanceSettings.Mode(rawValue: mode) ?? .system
            // Der Reiter Allgemein liest die Darstellung beim Aufbau – neu aufbauen, damit das Bild passt.
            windows.values.forEach { $0.close() }
            windows.removeAll()
            answer["ok"] = true
        case .snapshot(let window):
            answer.merge(await snapshot(window: window, id: command.id)) { $1 }
        case .selftest:
            let steps = await SelfTest.run(windowFor: { [self] id in Self.tab(for: id).map { window(id, tab: $0) } })
            answer.merge(SelfTest.answer(steps)) { $1 }
        }
        write(answer, id: command.id)
    }

    /// Nur Zahlen und Kennungen – keine Titel, keine Inhalte.
    private func status() -> [String: Any] {
        let info = Bundle.main.infoDictionary ?? [:]
        let open = NSApp.windows.filter(\.isVisible).compactMap { win -> [String: Any]? in
            guard let id = win.identifier?.rawValue, DebugCommand.snapshotWindows.contains(id) else { return nil }
            return ["id": id, "breite": Int(win.frame.width), "hoehe": Int(win.frame.height)]
        }
        let isDark = NSApp.effectiveAppearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
        return ["version": info["CFBundleShortVersionString"] as? String ?? "?",
                "kennung": Bundle.main.bundleIdentifier ?? "?",
                "bildschirmaufnahme": CGPreflightScreenCaptureAccess(),
                "bedienungshilfen": AXIsProcessTrusted(),
                "eingabeueberwachung": IOHIDCheckAccess(kIOHIDRequestTypeListenEvent) == kIOHIDAccessTypeGranted,
                "mikrofon": AVCaptureDevice.authorizationStatus(for: .audio).rawValue,
                "modus": AppearanceSettings.mode.rawValue,
                "darstellung": isDark ? "dark" : "light",
                "fenster": open]
    }

    /// Eigenes Einstellungsfenster mit genau einem geladenen Reiter, gleiche Größe und Umgebung wie das echte.
    private func window(_ id: String, tab: SettingsTab) -> NSWindow {
        if let win = windows[id] { return win }
        var view = AnyView(SettingsView(mountedTabs: [tab], initialTab: tab))
        if let app = AppDelegate.shared {
            view = AnyView(SettingsView(mountedTabs: [tab], initialTab: tab)
                .environmentObject(app.permissions)
                .environmentObject(app.hotkeyManager)
                .environmentObject(app.keyMonitor)
                .environmentObject(app.snippetStore))
        }
        let controller = NSHostingController(rootView: view)
        let win = NSWindow(contentViewController: controller)
        win.styleMask = [.titled, .closable, .resizable]
        win.title = String(localized: "settings.window.title")
        win.identifier = NSUserInterfaceItemIdentifier(id)
        win.isReleasedWhenClosed = false
        win.setContentSize(NSSize(width: 860, height: 640))
        win.center()
        windows[id] = win
        return win
    }

    /// Inhalt des Schnellnotiz-Popovers mit drei festen Demo-Notizen. Eigener `NotesStore` in einem Unterordner
    /// der Kopie — nie `NotesStore.shared`, damit das Bild keinen echten Inhalt zeigen kann (B5).
    private func quickNotesWindow() -> NSWindow {
        let id = DebugCommand.quickNotesWindow
        if let win = windows[id] { return win }
        let store = NotesStore(directory: directory.appendingPathComponent("Schnellnotizen-Demo", isDirectory: true),
                               refreshOnInit: false)
        let texts = ["Einkauf\n- Milch\n- Brot\n- Kaffee",
                     "Ideen für den Newsletter\nKinostarts im Dezember",
                     "Telefonnummern Handwerker\nElektriker: 089 000000"]
        let ids = texts.map { text -> UUID in
            var note = store.create()
            note.content = text
            store.save(note)
            return note.id
        }
        let view = QuickNotesView(store: store, noteIDs: ids, onOpenInNotes: { _ in }, onShowMenu: {})
        let win = NSWindow(contentViewController: NSHostingController(rootView: view))
        // Borderless + clear like the real panel, so the glass in the picture is the real glass.
        win.styleMask = [.borderless]
        win.backgroundColor = .clear
        win.isOpaque = false
        win.hasShadow = true
        win.identifier = NSUserInterfaceItemIdentifier(id)
        win.isReleasedWhenClosed = false
        win.center()
        windows[id] = win
        return win
    }

    /// Das Prompt-Popup wie im echten Betrieb (gleiche View, randlos, durchsichtig, Schatten), aber nur mit den eingebauten
    /// Prompts – nie `DemoPrompt.all` (enthält eigene Prompts des Nutzers, B5) – und ohne jede Aktion. Feste Zeichenzahl.
    private func popupWindow(_ id: String = DebugCommand.popupWindow) -> NSWindow {
        if let win = windows[id] { return win }
        let view = PromptPopupView(
            prompts: DemoPrompt.builtIn,
            // Ohne den Schnellaktionen-Block (Einstellung „Lokale Schnellaktionen“ aus): so steht die Prompt-Liste im Bild
            // oben statt unter dem Raster der Textwerkzeuge.
            localActions: id == DebugCommand.popupFullWindow ? LocalTextAction.all : [],
            localActionsReady: true,
            selectedCharacterCount: 104,
            onSelect: { _ in },
            onDismiss: {}
        )
        return surfaceWindow(id, AnyView(view), minSize: NSSize(width: 290, height: 100))
    }

    /// Fenster einer schwebenden Oberfläche mit festen Demo-Inhalten (`DebugSurfaces`).
    private func surfaceWindow(_ id: String, _ view: AnyView) -> NSWindow {
        if let win = windows[id] { return win }
        return surfaceWindow(id, view, minSize: NSSize(width: 20, height: 20))
    }

    private func surfaceWindow(_ id: String, _ view: AnyView, minSize: NSSize) -> NSWindow {
        // Größe wie im echten Betrieb messen, dann doppelt so groß zeichnen: Die Kopie läuft auf 1×-Bildschirmen, das Bild
        // soll auf Retina-Seiten scharf sein. SwiftUI skaliert Schrift und Formen vektoriell, nicht als Pixelbild.
        let measure = NSHostingController(rootView: view)
        measure.sizingOptions = [.intrinsicContentSize]
        measure.view.layoutSubtreeIfNeeded()
        let fitting = measure.view.fittingSize
        let size = NSSize(width: max(fitting.width, minSize.width), height: max(fitting.height, minSize.height))
        let scale: CGFloat = 2
        let big = NSHostingController(rootView: view
            .frame(width: size.width, height: size.height)
            .scaleEffect(scale, anchor: .topLeading)
            .frame(width: size.width * scale, height: size.height * scale, alignment: .topLeading))
        let win = NSWindow(contentViewController: big)
        win.styleMask = [.borderless]
        win.backgroundColor = .clear
        win.isOpaque = false
        win.hasShadow = true
        win.identifier = NSUserInterfaceItemIdentifier(id)
        win.isReleasedWhenClosed = false
        win.setContentSize(NSSize(width: size.width * scale, height: size.height * scale))
        win.center()
        windows[id] = win
        return win
    }

    /// Abschnitt „Datei-Aufgaben“ mit festen Demo-Zeilen (links) und dem Leer-Zustand (rechts). Liest nie Porters
    /// Liste — das Bild kann keinen echten Pfad und keinen echten Notiztext zeigen (B5).
    private func fileTasksWindow() -> NSWindow {
        let id = DebugCommand.fileTasksWindow
        if let win = windows[id] { return win }
        let now = Date()
        let demo: [PorterFileTasks.Item] = [
            .init(key: "~/Desktop/Angebot Kino.pdf", url: URL(filePath: "/Users/demo/Desktop/Angebot Kino.pdf"),
                  text: "Angebot prüfen\nbis Freitag", modified: now),
            .init(key: "~/Projekte", url: URL(filePath: "/Users/demo/Projekte"), text: "Ordner aufräumen",
                  modified: now.addingTimeInterval(-3600)),
            .init(key: "/Volumes/Daten/Trailer_final_v3_mit_Untertiteln.mov",
                  url: URL(filePath: "/Volumes/Daten/Trailer_final_v3_mit_Untertiteln.mov"), text: "",
                  modified: now.addingTimeInterval(-7200))
        ]
        let view = HStack(spacing: 0) {
            List { FileTasksSection(state: .tasks(demo)) }
            List { FileTasksSection(state: .empty) }
            List { FileTasksSection(state: .unreadable) }
        }
        .listStyle(.sidebar)
        .frame(width: 720, height: 220)
        let win = NSWindow(contentViewController: NSHostingController(rootView: view))
        win.styleMask = [.titled, .closable]
        win.title = String(localized: "fileTasks.section")
        win.identifier = NSUserInterfaceItemIdentifier(id)
        win.isReleasedWhenClosed = false
        win.center()
        windows[id] = win
        return win
    }

    /// Notizliste mit Ordnerauswahl: drei Demo-Notizen, zwei Demo-Ordner, „Arbeit“ gewählt. Eigene Speicher in
    /// einem Unterordner der Kopie — nie die geteilten, damit das Bild keinen echten Inhalt zeigen kann (B5).
    private func notesFoldersWindow() -> NSWindow {
        let id = DebugCommand.notesFoldersWindow
        if let win = windows[id] { return win }
        // Je Aufbau ein frischer Unterordner: `appearance` baut die Fenster neu, ein zweiter Lauf im selben
        // Ordner legte „Arbeit“ ein zweites Mal an (gemessen 2026-12-02).
        let demo = directory.appendingPathComponent("Ordner-Demo/\(UUID().uuidString)", isDirectory: true)
        let store = NotesStore(directory: demo, refreshOnInit: false)
        let folders = NoteFolderStore(directory: demo)
        let work = folders.folders.first { $0.name == "Arbeit" } ?? folders.createFolder(named: "Arbeit")
        if !folders.folders.contains(where: { $0.name == "Privat" }) { folders.createFolder(named: "Privat") }
        for (text, inWork) in [("Kinostarts Dezember\nListe für den Newsletter", true),
                               ("Einkauf\n- Milch\n- Brot", false),
                               ("Besprechung Montag\nAgenda", true)] {
            var note = store.create()
            note.content = text
            store.save(note)
            if inWork, let work { folders.move(noteID: note.id, to: work.id) }
        }
        if let work { UserDefaults.standard.set(work.id.uuidString, forKey: "notes.selectedFolderID") }
        let view = NotesListView(store: store, selectedNoteID: .constant(nil), folderStore: folders)
            .frame(width: 280, height: 420)
        let win = NSWindow(contentViewController: NSHostingController(rootView: view))
        win.identifier = NSUserInterfaceItemIdentifier(id)
        win.isReleasedWhenClosed = false
        win.center()
        windows[id] = win
        return win
    }

    /// Öffnet das eigene Fenster, wartet kurz und nimmt NUR dieses Fenster per ScreenCaptureKit auf. Das Fenster
    /// öffnet auch ohne Freigabe – `status` zeigt dann, dass es sich ohne Absturz aufbaut.
    private func snapshot(window id: String, id answerID: String) async -> [String: Any] {
        let win: NSWindow
        if id == DebugCommand.quickNotesWindow {
            win = quickNotesWindow()
        } else if id == DebugCommand.fileTasksWindow {
            win = fileTasksWindow()
        } else if id == DebugCommand.notesFoldersWindow {
            win = notesFoldersWindow()
        } else if id == DebugCommand.popupWindow || id == DebugCommand.popupFullWindow {
            win = popupWindow(id)
        } else if let surface = DebugSurfaces.view(for: id) {
            win = surfaceWindow(id, surface)
        } else if let tab = Self.tab(for: id) {
            win = window(id, tab: tab)
        } else {
            return ["ok": false, "fehler": "Fenster nicht erlaubt"]
        }
        NSApp.activate()
        win.makeKeyAndOrderFront(nil)
        win.orderFrontRegardless()
        try? await Task.sleep(for: .milliseconds(900))
        guard CGPreflightScreenCaptureAccess() else {
            // Trägt „Tippi Bild“ in die Liste der Systemeinstellungen ein (einmalig mit Systemdialog).
            CGRequestScreenCaptureAccess()
            return ["ok": false, "fenster_offen": win.isVisible,
                    "fehler": "Bildschirmaufnahme nicht freigegeben – in den Systemeinstellungen erlauben, App neu starten"]
        }
        let windowID = CGWindowID(win.windowNumber)
        let scale = win.backingScaleFactor
        let size = win.frame.size
        do {
            let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
            guard let scWindow = content.windows.first(where: { $0.windowID == windowID }) else {
                return ["ok": false, "fehler": "Fenster nicht in ScreenCaptureKit"]
            }
            let config = SCStreamConfiguration()
            config.width = Int(size.width * scale)
            config.height = Int(size.height * scale)
            config.showsCursor = false
            let image = try await SCScreenshotManager.captureImage(
                contentFilter: SCContentFilter(desktopIndependentWindow: scWindow), configuration: config)
            let folder = directory.appendingPathComponent("Bilder", isDirectory: true)
            guard DebugSocketServer.prepareDirectory(folder),
                  let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
                return ["ok": false, "fehler": "Bild nicht gespeichert"]
            }
            let file = folder.appendingPathComponent("\(answerID)-\(id).png")
            try png.write(to: file, options: .atomic)
            return ["ok": true, "datei": file.path, "breite": image.width, "hoehe": image.height]
        } catch {
            return ["ok": false, "fehler": "Aufnahme: \(error.localizedDescription)"]
        }
    }

    private func write(_ answer: [String: Any], id: String) {
        let folder = directory.appendingPathComponent("Antworten", isDirectory: true)
        guard DebugSocketServer.prepareDirectory(folder),
              let data = try? JSONSerialization.data(withJSONObject: answer, options: [.sortedKeys]) else {
            Self.log.error("Antwort nicht geschrieben")
            return
        }
        do {
            try data.write(to: folder.appendingPathComponent("\(id).json"), options: .atomic)
        } catch {
            Self.log.error("Antwort nicht geschrieben: \(error.localizedDescription, privacy: .public)")
        }
        Self.log.notice("Befehl ausgeführt")
    }
}
#endif
