import AppKit
import ApplicationServices
import AVFoundation
import IOKit
import IOKit.hid
import UserNotifications

@MainActor
final class PermissionsManager: ObservableObject {
    @Published private(set) var accessibilityGranted: Bool = false
    /// macOS 27.3: Die Freigabe lässt sich auf ausgewählte Apps beschränken. `AXIsProcessTrusted`
    /// sagt dann trotzdem „ja“, aber der globale Tastenbeobachter bekommt keine Tasten mehr
    /// (Kürzel, Textbausteine, Pop-up still tot, gemessen 16.12.2026). Erkannt daran, dass Dock
    /// oder Finder `apiDisabled` melden: Bei voller Freigabe antworten beide.
    @Published private(set) var accessibilityRestricted: Bool = false
    @Published private(set) var inputMonitoringGranted: Bool = false
    @Published private(set) var microphoneGranted: Bool = false
    /// Bildschirmaufnahme — nur für „Text aus Bildschirmausschnitt“ (ScreenCaptureKit).
    /// Vorher nirgends geprüft: Die fehlende Berechtigung fiel erst beim Auslösen auf.
    @Published private(set) var screenRecordingGranted: Bool = false
    /// Mitteilungen: `nil` = noch nie gefragt, sonst erlaubt/abgelehnt.
    @Published private(set) var notificationsAllowed: Bool?

    init() {
        // Bild-Testkopie: `checkInputMonitoring` erzeugt zur Prüfung einen Event-Tap (10× beim Start) — die
        // Kopie startet keinen (docs/SECURE-DESIGN-befehlskanal.md B3, gemessen 2026-10-29).
        guard !BildKopie.isActive else { return }
        refresh()
        beginStartupPoll()
        observeActivation()
    }

    /// The startup poll stops after 15 s. Granting Accessibility in System
    /// Settings takes longer than that, and nothing re-checked afterwards — so
    /// the permission was live while Tippi still believed it was missing, and
    /// the only way out was restarting the app. Re-checking whenever Tippi
    /// comes back to the front covers exactly that trip to System Settings.
    private func observeActivation() {
        NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    /// Polls permissions every 1.5 s for up to 15 s after launch.
    /// Handles the common case where macOS hasn't finished loading the TCC
    /// database by the time the app launches at login.
    private func beginStartupPoll() {
        Task { @MainActor [weak self] in
            for _ in 0..<10 {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                guard let self else { return }
                self.refresh()
                if self.accessibilityGranted && self.inputMonitoringGranted { return }
            }
        }
    }

    func refresh() {
        accessibilityGranted = AXIsProcessTrusted()
        accessibilityRestricted = accessibilityGranted && Self.isAccessibilityRestricted()
        inputMonitoringGranted = checkInputMonitoring()
        microphoneGranted = AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
        // Preflight fragt nicht nach, es liest nur den Stand.
        screenRecordingGranted = CGPreflightScreenCaptureAccess()
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            let allowed: Bool? = switch settings.authorizationStatus {
            case .notDetermined: nil
            case .denied: false
            default: true   // authorized, provisional, ephemeral
            }
            Task { @MainActor in self?.notificationsAllowed = allowed }
        }
    }

    /// Eine Anfrage je Systemprozess, 0,25 s Zeitlimit. Nur Lage der Antwort, keine Inhalte.
    static func isAccessibilityRestricted() -> Bool {
        ["com.apple.dock", "com.apple.finder"].contains { bundleID in
            guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first
            else { return false }
            let element = AXUIElementCreateApplication(app.processIdentifier)
            AXUIElementSetMessagingTimeout(element, 0.25)
            var value: CFTypeRef?
            return AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &value) == .apiDisabled
        }
    }

    /// Erster Aufruf zeigt den Systemdialog; danach öffnet macOS ihn nicht mehr —
    /// dann führt nur der Weg über die Systemeinstellungen weiter.
    func requestScreenRecording() {
        if !CGRequestScreenCaptureAccess() { openScreenRecordingSettings() }
        refresh()
    }

    func openScreenRecordingSettings() {
        NSWorkspace.shared.open(URL(string:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!)
    }

    func requestNotifications() {
        if notificationsAllowed == nil {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { [weak self] _, _ in
                Task { @MainActor in self?.refresh() }
            }
        } else {
            openNotificationSettings()
        }
    }

    func openNotificationSettings() {
        let id = Bundle.main.bundleIdentifier ?? "com.tippi.app"
        NSWorkspace.shared.open(URL(string:
            "x-apple.systempreferences:com.apple.Notifications-Settings.extension?id=\(id)")!)
    }

    func requestMicrophonePermission() {
        AVCaptureDevice.requestAccess(for: .audio) { [weak self] _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    func openMicrophoneSettings() {
        let url = URL(string:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone"
        )!
        NSWorkspace.shared.open(url)
    }

    /// Triggers macOS's native Accessibility consent prompt the first time it is called,
    /// otherwise no-op. The user must still flip the toggle in System Settings.
    func requestAccessibilityPrompt() {
        let key = "AXTrustedCheckOptionPrompt" as CFString
        let options = [key: kCFBooleanTrue!] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    /// Triggers the Input Monitoring TCC prompt on the first call.
    /// On subsequent calls (after the user has decided), returns immediately.
    func requestInputMonitoringPrompt() {
        _ = IOHIDRequestAccess(kIOHIDRequestTypeListenEvent)
        refresh()
    }

    func openAccessibilitySettings() {
        let url = URL(string:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
        )!
        NSWorkspace.shared.open(url)
    }

    func openInputMonitoringSettings() {
        let url = URL(string:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent"
        )!
        NSWorkspace.shared.open(url)
    }

    /// Probe the actual capability rather than just asking TCC.
    /// `IOHIDCheckAccess` can return "denied" even when `CGEvent.tapCreate` succeeds —
    /// especially for ad-hoc signed binaries right after permission was flipped.
    private func checkInputMonitoring() -> Bool {
        let mask: CGEventMask = 1 << CGEventType.flagsChanged.rawValue
        let callback: CGEventTapCallBack = { _, _, event, _ in
            Unmanaged.passUnretained(event)
        }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: nil
        ) else {
            // Real fallback: maybe TCC says yes even if tap creation fails
            return IOHIDCheckAccess(kIOHIDRequestTypeListenEvent) == kIOHIDAccessTypeGranted
        }
        // Tap created — Input Monitoring works. Clean up immediately.
        // tapCreate returns a CFMachPort; disabling alone doesn't free it —
        // invalidate it too, or each probe (10× during startup poll + on every
        // permission change) leaks a Mach port.
        CGEvent.tapEnable(tap: tap, enable: false)
        CFMachPortInvalidate(tap)
        return true
    }
}
