import XCTest
@testable import Tippi

/// Fragezeichen-/Doppelpunkt-Regel (`DictationPunctuation`). Grundlage sind die 30 Sätze des
/// Satzzeichen-Prüfstands (`scripts/satzzeichen-pruefstand/saetze.txt`), so „flach“ gemacht,
/// wie Parakeet sie bei freiem Sprechen liefert: „?“ als Punkt oder gar nichts, „:“ als Punkt,
/// Komma oder gar nichts. Die Regel muss daraus wieder die Referenz machen — und Aussagen
/// unverändert lassen.
final class DictationPunctuationTests: XCTestCase {

    static let questions = [
        "Kommst du morgen mit ins Kino?",
        "Hast du die Datei schon bekommen?",
        "Wann fängt die Vorstellung an?",
        "Wie viele Karten brauchst du?",
        "Passt dir Donnerstag um 18 Uhr?",
        "Wer kümmert sich um das Plakat?",
        "Das klingt gut, oder?",
        "Ist das Programm schon online?",
        "Warum ist der Trailer so leise?",
        "Kannst du mich kurz zurückrufen?",
        "Kannst du mir bis morgen Mittag die Liste mit den Vorstellungen für nächste Woche schicken?",
        "Hast du schon mit dem Kinobetreiber gesprochen, ob wir den Familienfilm am Wochenende zeigen dürfen?",
        "Wie viele Besucher hatten wir am Samstag in der Spätvorstellung, und lohnt sich das noch?",
        "Ich habe die Datei überarbeitet. Kannst du sie dir heute noch anschauen?",
        "Wäre es möglich, das Plakat noch einmal in einer helleren Version zu bekommen?",
        "Wo finde ich in den Einstellungen die Option für die Vorschau?",
        "Was hältst du davon, wenn wir die Aktion auf Instagram und Facebook gleichzeitig starten?",
        "Danke für die schnelle Rückmeldung. Weißt du schon, wann die neuen Bilder kommen?",
        "Sollen wir den Termin auf Donnerstag verschieben oder lieber gleich absagen?",
        "Warum funktioniert der Link im Newsletter nicht, obwohl er gestern noch ging?",
    ]
    static let colons = [
        "Für nächste Woche brauchen wir drei Dinge: ein Plakat, ein paar Bilder und einen kurzen Text.",
        "Wichtig: Die Vorstellung am Freitag beginnt eine halbe Stunde später.",
        "Meine Frage an dich: Wer übernimmt den Newsletter, solange ich im Urlaub bin?",
        "Zur Erinnerung: Die Abrechnung muss bis Monatsende beim Verleih sein.",
        "Folgendes ist mir aufgefallen: Der Trailer läuft auf der Startseite ohne Ton.",
    ]
    /// Aussagen, die die Regel nicht anfassen darf — Prüfstand-Gegenprobe plus typische Fallen.
    static let statements = [
        "Ich frage mich, ob wir das Programm nicht früher veröffentlichen sollten.",
        "Sag mir bitte Bescheid, wann du die Liste fertig hast.",
        "Ich weiß nicht, wie viele Karten noch übrig sind.",
        "Er hat gefragt, ob die Vorstellung ausverkauft ist.",
        "Schick mir einfach kurz, was du davon hältst.",
        "Schick das Plakat bitte heute noch raus.",
        "Mach das bitte bis morgen.",
        "Gib mir kurz Bescheid.",
        "Ruf mich an, wenn du da bist.",
        "Lass uns morgen telefonieren.",
        "Wie gesagt, ich komme etwas später.",
        "Was du sagst, stimmt.",
        "Kommt er nicht, gehen wir allein.",
        "Damit du das weißt, ich bin morgen weg.",
        "Weiß ich nicht.",
        "Mach ich gleich.",
        "Hab ich schon erledigt.",
        "Wichtig ist, dass wir pünktlich sind.",
        "Hallo du, schön von dir zu hören.",
        "Danke dir für die Hilfe.",
        "Wir brauchen drei Dinge.",
    ]

    /// „?“ → „.“ bzw. weg; „: X“ → „. X“, „, x“ bzw. „ x“.
    static func flatVariants(_ reference: String) -> [String] {
        func colon(_ text: String, mark: String, lowerNext: Bool) -> String {
            guard let r = text.range(of: ": ") else { return text }
            var tail = String(text[r.upperBound...])
            if lowerNext, let f = tail.first { tail = f.lowercased() + tail.dropFirst() }
            if !lowerNext, let f = tail.first { tail = f.uppercased() + tail.dropFirst() }
            return String(text[..<r.lowerBound]) + mark + " " + tail
        }
        let dot = reference.replacingOccurrences(of: "?", with: ".")
        let none = reference.hasSuffix("?") ? String(reference.dropLast()).replacingOccurrences(of: "?", with: ".") : dot
        return [
            colon(dot, mark: ".", lowerNext: false),
            colon(dot, mark: ",", lowerNext: true),
            colon(none, mark: "", lowerNext: true),
        ]
    }

    func testQuestionsGetQuestionMark() {
        for reference in Self.questions {
            for flat in Self.flatVariants(reference) {
                XCTAssertEqual(DictationPunctuation.apply(flat), reference, "aus: \(flat)")
            }
        }
    }

    func testAnnouncementsAndListsGetColon() {
        for reference in Self.colons {
            for flat in Self.flatVariants(reference) {
                XCTAssertEqual(DictationPunctuation.apply(flat), reference, "aus: \(flat)")
            }
        }
    }

    func testStatementsStayUntouched() {
        for statement in Self.statements {
            XCTAssertEqual(DictationPunctuation.apply(statement), statement)
        }
    }

    func testAlreadyCorrectTextStaysUntouched() {
        for reference in Self.questions + Self.colons {
            XCTAssertEqual(DictationPunctuation.apply(reference), reference)
        }
    }

    /// Am Satzanfang großgeschriebene Verben, die der Tagger als Substantiv liest.
    func testCapitalizedVerbAtStart() {
        XCTAssertEqual(DictationPunctuation.apply("Passt der Donnerstag um 18 Uhr."), "Passt der Donnerstag um 18 Uhr?")
        XCTAssertEqual(DictationPunctuation.apply("Text der Mail ist fertig."), "Text der Mail ist fertig.")
        XCTAssertEqual(DictationPunctuation.apply("Termin der Vorstellung steht."), "Termin der Vorstellung steht.")
    }

    func testOnlyGerman() {
        XCTAssertEqual(DictationPunctuation.applyIfWanted("Kannst du mich anrufen.", languageSetting: "en"),
                       "Kannst du mich anrufen.")
        XCTAssertEqual(DictationPunctuation.applyIfWanted("Kannst du mich morgen früh kurz anrufen.", languageSetting: "de"),
                       "Kannst du mich morgen früh kurz anrufen?")
    }
}
