import Foundation

/// Name der Liste in Systemeinstellungen → Datenschutz & Sicherheit, in der Tippi freigegeben wird.
/// macOS 27 hat sie umbenannt: „Bedienungshilfen“ → „Gerätesteuerung und Datenzugriff“
/// (gemessen in SecurityPrivacyExtension.appex, Schlüssel ACCESSIBILITY). Tippi läuft ab macOS 15,
/// deshalb wird der Name zur Laufzeit gewählt. Der Einstellungsbereich „Bedienungshilfen“
/// (Anzeige, Gesprochene Inhalte) heißt weiter so und ist hier nicht gemeint.
enum AccessibilityListName {
    /// macOS 27.3 hat die Liste aufgeteilt; Tippi steht seitdem unter „Umgehen von Schutzfunktionen
    /// für System und Apps“ (gemessen 16.12.2026 auf 27.3, Build 26C62).
    static func name(majorVersion: Int = ProcessInfo.processInfo.operatingSystemVersion.majorVersion,
                     minorVersion: Int = ProcessInfo.processInfo.operatingSystemVersion.minorVersion) -> String {
        if majorVersion > 27 || (majorVersion == 27 && minorVersion >= 3) {
            return String(localized: "permissions.accessibilityList.v27_3")
        }
        return majorVersion >= 27
            ? String(localized: "permissions.accessibilityList.current")
            : String(localized: "permissions.accessibilityList.legacy")
    }

    /// Lokalisierter Text mit dem Listennamen an der Stelle von `%@`.
    static func text(_ key: String.LocalizationValue) -> String {
        String(format: String(localized: key), name())
    }
}
