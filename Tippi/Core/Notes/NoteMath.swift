import Foundation

/// Rechnen in Notizen (Vorbild Antinote, Michael 2026-12-03): Wer eine Rechnung tippt und mit `=`
/// abschließt, bekommt das Ergebnis dahinter geschrieben — `12 * 4 =` wird `12 * 4 = 48`.
///
/// Variablen aus früheren Zeilen derselben Notiz gelten mit:
///
///     Miete = 1.200
///     Nebenkosten = 250
///     Miete + Nebenkosten = 1.450
///
/// Bewusst eigener kleiner Rechner statt `NSExpression`: Der stürzt bei kaputter Eingabe ab und kann
/// Funktionen aufrufen. Hier gibt es nur Zahlen, Namen, `+ - * / × ÷ ^ %` und Klammern. Was nicht
/// eindeutig eine Rechnung ist, ergibt `nil` — dann bleibt es ein normales `=`.
///
/// Reine Textlogik, ohne Textfeld testbar; `PlainTextEditor` entscheidet nur, *wann* gerechnet wird.
enum NoteMath {

    /// Längere Zeilen sind Prosa, keine Rechnung — und begrenzen die Rekursionstiefe.
    static let maxExpressionLength = 200

    /// Ergebnis für die Zeile vor dem gerade getippten `=`, schon formatiert (`"1.450"`), oder `nil`.
    /// - Parameters:
    ///   - line: Zeilentext links vom Cursor, ohne das neue `=`.
    ///   - textBefore: Notiztext vor dieser Zeile (für Variablen).
    static func result(forLine line: String, textBefore: String) -> String? {
        var expression = line
        if let item = NoteListEditing.parse(line) { expression = item.content }
        // „Gesamt = Miete + Nebenkosten =“: gerechnet wird, was nach dem letzten `=` steht.
        if let lastEquals = expression.lastIndex(of: "=") {
            expression = String(expression[expression.index(after: lastEquals)...])
        }
        expression = expression.trimmingCharacters(in: .whitespaces)
        guard !expression.isEmpty, expression.count <= maxExpressionLength else { return nil }
        let variables = self.variables(in: textBefore)
        guard let tokens = tokenize(expression), isCalculation(tokens),
              let value = evaluate(tokens, variables: variables) else { return nil }
        return format(value)
    }

    // MARK: Variablen

    /// `name = Wert` aus früheren Zeilen; gilt der Wert, der zuletzt hinter einem `=` steht.
    /// Spätere Zeilen überschreiben frühere, wie beim Nachrechnen auf Papier.
    static func variables(in text: String) -> [String: Double] {
        var result: [String: Double] = [:]
        for rawLine in text.split(separator: "\n", omittingEmptySubsequences: true) {
            var line = String(rawLine)
            if let item = NoteListEditing.parse(line) { line = item.content }
            let parts = line.components(separatedBy: "=")
            guard parts.count >= 2 else { continue }
            let name = parts[0].trimmingCharacters(in: .whitespaces)
            guard isName(name), let last = parts.last?.trimmingCharacters(in: .whitespaces),
                  !last.isEmpty, last.count <= maxExpressionLength,
                  let tokens = tokenize(last), let value = evaluate(tokens, variables: result) else { continue }
            result[name.lowercased()] = value
        }
        return result
    }

    static func isName(_ text: String) -> Bool {
        guard let first = text.first, first.isLetter, text.count <= 40 else { return false }
        return text.allSatisfy { $0.isLetter || $0.isNumber || $0 == "_" }
    }

    // MARK: Zerlegen

    enum Token: Equatable {
        case number(Double)
        case name(String)
        case op(Character)
        case open, close
    }

    static func tokenize(_ text: String) -> [Token]? {
        var tokens: [Token] = []
        var index = text.startIndex
        while index < text.endIndex {
            let char = text[index]
            if char == " " || char == "\t" {
                index = text.index(after: index)
            } else if char.isNumber {
                var end = index
                while end < text.endIndex, text[end].isNumber || text[end] == "." || text[end] == "," {
                    end = text.index(after: end)
                }
                guard let value = parseNumber(String(text[index..<end])) else { return nil }
                tokens.append(.number(value))
                index = end
            } else if char.isLetter {
                var end = index
                while end < text.endIndex, text[end].isLetter || text[end].isNumber || text[end] == "_" {
                    end = text.index(after: end)
                }
                tokens.append(.name(String(text[index..<end]).lowercased()))
                index = end
            } else if "+-*/^%".contains(char) {
                tokens.append(.op(char)); index = text.index(after: index)
            } else if char == "×" || char == "·" {
                tokens.append(.op("*")); index = text.index(after: index)
            } else if char == "÷" {
                tokens.append(.op("/")); index = text.index(after: index)
            } else if char == "−" || char == "–" {
                tokens.append(.op("-")); index = text.index(after: index)
            } else if char == "(" {
                tokens.append(.open); index = text.index(after: index)
            } else if char == ")" {
                tokens.append(.close); index = text.index(after: index)
            } else if char == "€" || char == "$" {
                index = text.index(after: index)          // Währungszeichen stören nicht
            } else {
                return nil
            }
        }
        return tokens
    }

    /// Deutsche Schreibweise zuerst: `1.200,50` = 1200,5. Ohne Komma ist ein Punkt vor genau drei Ziffern
    /// ein Tausenderpunkt (`1.200`), sonst ein Dezimalpunkt (`1.5`).
    static func parseNumber(_ raw: String) -> Double? {
        var text = raw
        if text.contains(",") {
            text = text.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        } else if text.contains(".") {
            let groups = text.split(separator: ".", omittingEmptySubsequences: false)
            if groups.count > 1, groups.dropFirst().allSatisfy({ $0.count == 3 }), !groups[0].isEmpty {
                text = groups.joined()
            }
        }
        guard text.filter({ $0 == "." }).count <= 1, let value = Double(text), value.isFinite else { return nil }
        return value
    }

    /// Eine Rechnung hat mindestens einen Rechenschritt. `5 =` oder ein Name allein bleiben Text: Wer
    /// `Miete =` tippt, will meist einen neuen Wert eintragen, nicht den alten eingesetzt bekommen.
    static func isCalculation(_ tokens: [Token]) -> Bool {
        tokens.dropFirst().contains { if case .op = $0 { return true } else { return false } }
    }

    // MARK: Rechnen (rekursiver Abstieg)

    static func evaluate(_ tokens: [Token], variables: [String: Double]) -> Double? {
        var parser = Parser(tokens: tokens, variables: variables)
        guard let value = parser.expression(), parser.atEnd, value.isFinite else { return nil }
        return value
    }

    private struct Parser {
        let tokens: [Token]
        let variables: [String: Double]
        var position = 0
        var depth = 0

        var atEnd: Bool { position == tokens.count }

        init(tokens: [Token], variables: [String: Double]) {
            self.tokens = tokens
            self.variables = variables
        }

        private var current: Token? { position < tokens.count ? tokens[position] : nil }

        mutating func expression() -> Double? {
            guard var value = term() else { return nil }
            while case .op(let op)? = current, op == "+" || op == "-" {
                position += 1
                guard var rhs = term() else { return nil }
                // „200 + 19 %“ heißt 200 plus 19 Prozent davon, wie auf dem Taschenrechner.
                if case .op("%")? = current { position += 1; rhs = value * rhs / 100 }
                value = op == "+" ? value + rhs : value - rhs
            }
            return value
        }

        mutating func term() -> Double? {
            guard var value = power() else { return nil }
            while case .op(let op)? = current, op == "*" || op == "/" {
                position += 1
                guard var rhs = power() else { return nil }
                if case .op("%")? = current { position += 1; rhs /= 100 }
                if op == "*" { value *= rhs } else {
                    guard rhs != 0 else { return nil }
                    value /= rhs
                }
            }
            return value
        }

        mutating func power() -> Double? {
            guard let base = unary() else { return nil }
            if case .op("^")? = current {
                position += 1
                guard let exponent = power(), abs(exponent) <= 64 else { return nil }
                return pow(base, exponent)
            }
            return base
        }

        mutating func unary() -> Double? {
            if case .op("-")? = current { position += 1; return unary().map { -$0 } }
            if case .op("+")? = current { position += 1; return unary() }
            return primary()
        }

        mutating func primary() -> Double? {
            depth += 1
            defer { depth -= 1 }
            guard depth <= 50, let token = current else { return nil }
            position += 1
            switch token {
            case .number(let value): return value
            case .name(let name): return variables[name]
            case .open:
                guard let value = expression(), current == .close else { return nil }
                position += 1
                return value
            case .op, .close: return nil
            }
        }
    }

    // MARK: Ausgabe

    static func format(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 6
        formatter.usesGroupingSeparator = true
        // Runden nur, wo es nicht überläuft: Bei sehr großen Zahlen ergäbe value * 1e6 „∞“.
        let rounded = abs(value) < 1e12 ? (value * 1_000_000).rounded() / 1_000_000 : value
        return formatter.string(from: NSNumber(value: rounded == 0 ? 0 : rounded)) ?? String(value)
    }
}
