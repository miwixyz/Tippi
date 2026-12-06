import Foundation
import NaturalLanguage

/// Fragezeichen und Doppelpunkt nach Regeln, direkt nach der Spracherkennung (2026-12-06).
///
/// Anlass: Michael, „Fragezeichen wird so gut wie nie gemacht, obwohl es eindeutig eine Frage
/// ist“. Gemessen mit `scripts/satzzeichen-pruefstand.py`: Vorgelesen setzen Parakeet und Apple
/// das „?“ fast immer (18–19 von 19) — sie hören es an der steigenden Stimme. Beim freien
/// Sprechen fehlt die oft, und die KI-Glättung ergänzt ein fehlendes „?“ nie (Gemma E2B,
/// Qwen3.5-4B), Diktate unter 50 Zeichen werden ohnehin nicht geglättet. Deshalb eine Regel
/// am Satzbau, ohne KI, ohne Wartezeit, für alle Diktate:
///
/// - Verb vorn + Subjekt („Kannst du …“, „Ist das Programm …“, „Passt dir …“) → „?“.
///   Befehle („Sag mir …“, „Schick das …“) bleiben: Verb in Befehlsform ohne -t-Endung.
/// - Fragewort + Verb („Wann fängt …“, „Wo finde ich …“) → „?“; „Was du sagst …“,
///   „Wie gesagt …“ bleiben.
/// - Nachgestelltes „…, oder“, „…, ne“, „…, gell“, „…, nicht wahr“ → „?“.
/// - Ankündigung am Satzanfang („Zur Erinnerung“, „Wichtig“, „Meine Frage an dich“,
///   „Folgendes ist mir aufgefallen“) und Aufzählung („drei Dinge, ein Plakat, …“) → „:“.
///
/// Nur Deutsch, nur Sätze ohne „?“/„!“, nur das Satzende bzw. die Stelle nach der Ankündigung
/// ändert sich. Wortarten über `NLTagger` (gemessen: deutsche Verben und Pronomen zuverlässig,
/// auch ohne Satzzeichen).
enum DictationPunctuation {

    static let store: UserDefaults = .standard
    private static let enabledKey = "dictation.punctuationRules.enabled.v1"

    /// Ab Werk an: die Regel ändert nur Satzzeichen, nie ein Wort.
    static var isEnabled: Bool {
        get { store.object(forKey: enabledKey) as? Bool ?? true }
        set { store.set(newValue, forKey: enabledKey) }
    }

    /// Im Diktatablauf direkt nach der Erkennung, vor der KI-Nachbearbeitung: ergänzt
    /// „?“ und „:“, die die Erkennung bei flachem Sprechen weglässt (Prüfstand 2026-12-06).
    static func forDictation(_ raw: String) -> String {
        applyIfWanted(raw, languageSetting: WhisperConfig.language)
    }

    /// Sprache aus den Einstellungen, bei „auto“ erkannt.
    static func applyIfWanted(_ text: String, languageSetting: String) -> String {
        guard isEnabled else { return text }
        let german: Bool
        switch languageSetting {
        case "de": german = true
        case "auto", "": german = NLLanguageRecognizer.dominantLanguage(for: text) == .german
        default: german = false
        }
        return german ? apply(text) : text
    }

    /// Reine Funktion, testbar.
    static func apply(_ text: String) -> String {
        guard !text.isEmpty else { return text }
        var result = colonsAfterAnnouncements(text)
        result = colonsBeforeLists(result)
        result = questionMarks(result)
        return result
    }

    // MARK: - Fragezeichen

    static let questionWords: Set<String> = [
        "wer", "wen", "wem", "wessen", "was", "wann", "wo", "woher", "wohin", "warum", "wieso",
        "weshalb", "weswegen", "wie", "wozu", "womit", "wofür", "worüber", "worauf", "wodurch",
        "woran", "worum", "wovon",
    ]
    static let whichWords: Set<String> = ["welche", "welcher", "welches", "welchen", "welchem"]
    /// „Wie viele …“, „Wie lange …“: Fragewort + Maßwort ist immer eine Frage.
    static let howMuchWords: Set<String> = [
        "viel", "viele", "lange", "oft", "spät", "früh", "weit", "groß", "teuer", "alt", "schnell", "genau",
    ]
    /// „Wie gesagt“, „Wie besprochen“: Fragewort + Partizip ist eine Floskel.
    static let phraseParticiples: Set<String> = [
        "gesagt", "besprochen", "versprochen", "erwähnt", "vereinbart", "angekündigt", "gewohnt",
        "gewünscht", "abgesprochen", "gesehen", "geschrieben", "erwartet", "befürchtet", "immer",
    ]
    /// Subjekt im Nominativ nach dem Verb: „Kannst du“, „Gibt es“, „Ist das“.
    static let subjectPronouns: Set<String> = [
        "du", "sie", "ihr", "wir", "er", "es", "man", "ich", "das", "dies", "jemand", "einer", "irgendwer",
    ]
    /// Dativ/Akkusativ nach dem Verb: Frage nur bei -t-Form („Passt dir“), nicht bei
    /// Befehlsform („Sag mir“, „Schick mir“).
    static let objectPronouns: Set<String> = ["dir", "mir", "euch", "uns", "ihm", "ihnen", "dich", "mich"]
    /// Hilfs- und Modalverben in Fragen mit Nomen als Subjekt („Ist das Programm …“).
    static let questionVerbs: Set<String> = [
        "ist", "sind", "war", "waren", "hat", "haben", "hatte", "hatten", "kann", "können", "konnte",
        "muss", "müssen", "soll", "sollen", "darf", "dürfen", "will", "wollen", "wird", "werden", "mag",
        "gibt", "gab", "würde", "würden", "könnte", "könnten", "sollte", "sollten", "wäre", "wären",
        "hätte", "hätten", "möchte", "möchten", "bist", "seid",
    ]
    static let modalVerbs: Set<String> = [
        "kann", "soll", "darf", "muss", "könnte", "sollte", "dürfte", "müsste", "würde", "möchte", "will",
    ]
    /// Nachgestellte Frageanhängsel („Das klingt gut, oder“).
    static let tagQuestions: [String] = [", oder", ", oder nicht", ", ne", ", nicht", ", gell", ", nicht wahr", ", oder wie", ", oder was"]

    private static func questionMarks(_ text: String) -> String {
        var result = text
        // Rückwärts, damit frühere Bereiche gültig bleiben.
        for range in sentenceRanges(in: text).reversed() {
            let sentence = String(text[range])
            let trimmed = sentence.trimmingCharacters(in: .whitespacesAndNewlines)
            // „Meine Frage an dich: Wer übernimmt …“ — gefragt wird nach dem Doppelpunkt.
            let asked = trimmed.range(of: ": ", options: .backwards).map { String(trimmed[$0.upperBound...]) } ?? trimmed
            guard let last = trimmed.last, !"?!:;".contains(last), isQuestion(asked) else { continue }
            guard let end = sentence.lastIndex(where: { !$0.isWhitespace && !$0.isNewline }) else { continue }
            let offset = sentence.distance(from: sentence.startIndex, to: end)
            let absolute = result.index(range.lowerBound, offsetBy: offset)
            if result[absolute] == "." || result[absolute] == "," {
                result.replaceSubrange(absolute...absolute, with: "?")
            } else if result[absolute].isLetter || result[absolute].isNumber {
                result.insert("?", at: result.index(after: absolute))
            }
        }
        return result
    }

    static func isQuestion(_ sentence: String) -> Bool {
        let body = sentence.trimmingCharacters(in: CharacterSet(charactersIn: ". ,\n"))
        let lower = body.lowercased()
        if tagQuestions.contains(where: { lower.hasSuffix($0) }) { return true }

        let words = taggedWords(body)
        guard words.count >= 2 else { return false }
        let first = words[0].0
        // Großgeschrieben am Satzanfang hält der Tagger „Passt der Termin“ für ein
        // Substantiv; klein geschrieben erkennt er das Verb, echte Substantive nicht.
        let firstTag = words[0].1 == .verb ? .verb
            : taggedWords(first + body.dropFirst(first.count)).first?.1
        let (second, secondTag) = words[1]

        // Fragewort vorn
        if questionWords.contains(first) {
            if first == "wie", howMuchWords.contains(second) { return true }
            if phraseParticiples.contains(second) { return false }
            return secondTag == .verb && !hasConditionalComma(words)
        }
        if whichWords.contains(first) {
            return words.count >= 3 && words[2].1 == .verb
        }

        // Verb vorn
        guard firstTag == .verb, !hasConditionalComma(words) else { return false }
        // „Weiß ich nicht“, „Mach ich“, „Hab ich schon“: Aussage mit weggelassenem Objekt.
        // Mit „ich“ nur Modalverb in einem längeren Satz („Soll ich dich abholen“).
        if second == "ich" { return modalVerbs.contains(first) && words.count >= 4 }
        // „Ist das …“, „Passt das …“ — aber „Mach das bitte …“ ist ein Imperativ.
        if second == "das" || second == "dies" {
            return questionVerbs.contains(first) || (first.hasSuffix("t") && first.count > 3)
        }
        if subjectPronouns.contains(second) { return true }
        if objectPronouns.contains(second) { return first.hasSuffix("t") && !first.hasSuffix("tt") }
        if secondTag == .determiner || secondTag == .noun || secondTag == .personalName {
            return questionVerbs.contains(first) || (first.hasSuffix("t") && first.count > 3)
        }
        return false
    }

    /// „Kommt er nicht, gehen wir allein.“ — Verb direkt nach dem Komma: Bedingungssatz, keine Frage.
    private static func hasConditionalComma(_ words: [(String, NLTag?)]) -> Bool {
        words.indices.dropFirst().contains { i in words[i].0 == "," && i + 1 < words.count && words[i + 1].1 == .verb }
    }

    /// Kleingeschriebene Wörter mit Wortart; Kommas bleiben als eigenes Element stehen.
    private static func taggedWords(_ text: String) -> [(String, NLTag?)] {
        let tagger = NLTagger(tagSchemes: [.lexicalClass])
        tagger.string = text
        tagger.setLanguage(.german, range: text.startIndex..<text.endIndex)
        var out: [(String, NLTag?)] = []
        tagger.enumerateTags(in: text.startIndex..<text.endIndex, unit: .word, scheme: .lexicalClass,
                             options: [.omitWhitespace]) { tag, range in
            let word = String(text[range]).lowercased()
            if tag == .punctuation || tag == .openQuote || tag == .closeQuote {
                if word == "," { out.append((",", tag)) }
            } else {
                out.append((word, tag))
            }
            return true
        }
        return out
    }

    private static func sentenceRanges(in text: String) -> [Range<String.Index>] {
        let tokenizer = NLTokenizer(unit: .sentence)
        tokenizer.string = text
        tokenizer.setLanguage(.german)
        return tokenizer.tokens(for: text.startIndex..<text.endIndex)
    }

    // MARK: - Doppelpunkt

    /// Ankündigungen am Satzanfang. Einwortige nur mit Satzzeichen danach („Wichtig, …“),
    /// damit „Wichtig ist, dass …“ bleibt.
    /// Kurze Hinweiswörter, die auch ohne Komma vor einem Satzanfang stehen dürfen.
    static let shortAlerts: Set<String> = ["wichtig", "achtung", "hinweis"]
    static let sentenceStarters: Set<String> = [
        "die", "der", "das", "den", "dem", "ein", "eine", "einen", "wir", "ich", "du", "ihr", "sie", "er",
        "bitte", "morgen", "heute", "ab", "am",
    ]

    static let announcements: [(phrase: String, needsMark: Bool)] = [
        ("zur erinnerung", false), ("nur zur erinnerung", false), ("kurze erinnerung", false),
        ("meine frage an dich", false), ("meine frage an euch", false), ("meine frage an sie", false),
        ("kurze frage", true), ("eine frage", true), ("folgendes ist mir aufgefallen", false),
        ("mir ist folgendes aufgefallen", false), ("zur info", false), ("nur zur info", false),
        ("kurze info", false), ("wichtig", true), ("achtung", true), ("hinweis", true), ("fazit", true),
    ]

    private static func colonsAfterAnnouncements(_ text: String) -> String {
        var result = text
        for range in sentenceStarts(in: result).reversed() {
            let rest = result[range...]
            let lower = rest.lowercased()
            for (phrase, needsMark) in announcements.sorted(by: { $0.phrase.count > $1.phrase.count })
            where lower.hasPrefix(phrase) {
                let afterIndex = rest.index(rest.startIndex, offsetBy: phrase.count)
                let tail = rest[afterIndex...]
                guard let next = tail.first else { break }
                var cut = afterIndex
                if next == "," || next == "." {
                    cut = rest.index(after: afterIndex)
                } else if !next.isWhitespace {
                    break
                } else if needsMark {
                    // „Wichtig die Vorstellung …“ ja, „Wichtig für uns ist …“ nein.
                    let nextWord = tail.split(separator: " ").first.map { $0.lowercased() } ?? ""
                    guard shortAlerts.contains(phrase), sentenceStarters.contains(nextWord) else { break }
                }
                if next == ":" { break }
                let remainder = result[cut...].drop { $0 == " " }
                guard let firstLetter = remainder.first, firstLetter.isLetter else { break }
                let capitalized = firstLetter.uppercased() + remainder.dropFirst()
                result = String(result[..<afterIndex]) + ": " + capitalized
                break
            }
        }
        return result
    }

    /// „drei Dinge, ein Plakat, ein paar Bilder und …“ → „drei Dinge: ein Plakat, …“.
    private static let listPattern = try! NSRegularExpression(  // swiftlint:disable:this force_try
        pattern: #"\b((?:zwei|drei|vier|fünf|sechs|ein paar|einige|mehrere|folgende) "#
            + #"(?:Dinge|Punkte|Sachen|Fragen|Themen|Wünsche|Änderungen|Fehler|Ideen))[.,]?\s+"#
            + #"(?=(?:[Ee]in|[Ee]ine|[Ee]inen|[Dd]er|[Dd]ie|[Dd]as|[Ee]rstens)\b[^.?!:]*(?:,| und ))"#,
        options: [.caseInsensitive])

    private static func colonsBeforeLists(_ text: String) -> String {
        let ns = text as NSString
        var result = text
        for match in listPattern.matches(in: text, range: NSRange(location: 0, length: ns.length)).reversed() {
            guard let whole = Range(match.range, in: result), let head = Range(match.range(at: 1), in: result) else { continue }
            let afterIdx = whole.upperBound
            // Erstes Wort der Liste klein: „Ein Plakat“ (nach Punkt) → „ein Plakat“.
            var tail = String(result[afterIdx...])
            if let f = tail.first, f.isUppercase, !tail.hasPrefix("Erstens") {
                tail = f.lowercased() + tail.dropFirst()
            }
            result = String(result[..<head.upperBound]) + ": " + tail
        }
        return result
    }

    /// Anfang des Textes und jede Stelle nach Satzende oder Zeilenumbruch.
    private static func sentenceStarts(in text: String) -> [String.Index] {
        var starts: [String.Index] = [text.startIndex]
        var i = text.startIndex
        while i < text.endIndex {
            let c = text[i]
            if ".!?\n".contains(c) {
                var j = text.index(after: i)
                while j < text.endIndex, text[j] == " " || text[j] == "\n" { j = text.index(after: j) }
                if j < text.endIndex { starts.append(j) }
            }
            i = text.index(after: i)
        }
        return starts
    }
}
