import AppKit
import XCTest
@testable import Tippi

/// Rechnen in Notizen (2026-12-03): reine Logik in `NoteMath`, Anschluss in `PasteAwareTextView`.
final class NoteMathTests: XCTestCase {

    private func calc(_ line: String, before: String = "") -> String? {
        NoteMath.result(forLine: line, textBefore: before)
    }

    func testBasicArithmeticAndPrecedence() {
        XCTAssertEqual(calc("12 * 4 "), "48")
        XCTAssertEqual(calc("2 + 3 * 4"), "14")
        XCTAssertEqual(calc("(2 + 3) * 4"), "20")
        XCTAssertEqual(calc("10 / 4"), "2,5")
        XCTAssertEqual(calc("2 ^ 10"), "1.024")
        XCTAssertEqual(calc("-3 + 5"), "2")
        XCTAssertEqual(calc("3 × 4 ÷ 2 − 1"), "5")
    }

    func testGermanNumbersAndCurrency() {
        XCTAssertEqual(calc("1.200 + 250"), "1.450")
        XCTAssertEqual(calc("3,5 * 2"), "7")
        XCTAssertEqual(calc("1.200,50 + 0,5"), "1.201")
        XCTAssertEqual(calc("1.5 * 2"), "3")
        XCTAssertEqual(calc("12 € * 3"), "36")
    }

    func testPercent() {
        XCTAssertEqual(calc("200 + 19 %"), "238")
        XCTAssertEqual(calc("200 - 10%"), "180")
        XCTAssertEqual(calc("200 * 19%"), "38")
    }

    func testVariablesFromEarlierLines() {
        let before = "Miete = 1.200\nNebenkosten = 250\n- Strom = 40 * 2 = 80\n"
        XCTAssertEqual(calc("Miete + Nebenkosten", before: before), "1.450")
        XCTAssertEqual(calc("Gesamt = Miete + Nebenkosten + strom", before: before), "1.530")
        // Spätere Zeile überschreibt frühere.
        XCTAssertEqual(calc("Miete * 1", before: before + "Miete = 1.300\n"), "1.300")
        // Ein Name allein ist keine Rechnung: „Miete =“ soll einen neuen Wert eintragen lassen.
        XCTAssertNil(calc("Miete", before: before))
    }

    func testNotACalculationStaysText() {
        XCTAssertNil(calc("5"))                       // keine Rechnung
        XCTAssertNil(calc("a"))                       // unbekannter Name
        XCTAssertNil(calc("Wenn a"))                  // Prosa
        XCTAssertNil(calc("12 * 4 = 48"))             // schon gerechnet
        XCTAssertNil(calc("1 / 0"))                   // durch null
        XCTAssertNil(calc("2 +"))                     // unvollständig
        XCTAssertNil(calc("(((1)"))                   // Klammern offen
        XCTAssertNil(calc("Uhr 12:30 + 5"))           // Doppelpunkt ist kein Rechenzeichen
        XCTAssertNil(calc(""))
        XCTAssertNil(calc("1e5 * 2"))                 // „e“ ist ein unbekannter Name, keine Hochzahl
        let huge = calc("10 ^ 60 * 10 ^ 60")       // sehr große Zahl: Ergebnis, kein „∞“
        XCTAssertNotNil(huge)
        XCTAssertFalse(huge?.contains("∞") ?? true)
        XCTAssertNil(calc(String(repeating: "1+", count: 150) + "1"))
        XCTAssertNil(calc(String(repeating: "(", count: 80) + "1" + String(repeating: ")", count: 80)))
    }

    func testListPrefixIsIgnored() {
        XCTAssertEqual(calc("- 3 * 3"), "9")
        XCTAssertEqual(calc("- [ ] 2 + 2"), "4")
    }

    // MARK: Anschluss im Textfeld

    @MainActor
    private func makeView(_ text: String) -> PlainTextEditor.PasteAwareTextView {
        let view = PlainTextEditor.PasteAwareTextView(frame: NSRect(x: 0, y: 0, width: 400, height: 200))
        view.isRichText = false
        view.allowsUndo = true
        view.string = text
        view.setSelectedRange(NSRange(location: (text as NSString).length, length: 0))
        return view
    }

    @MainActor
    func testTypingEqualsAppendsResult() {
        let view = makeView("Miete = 1.200\nMiete * 12 ")
        view.insertText("=", replacementRange: NSRange(location: NSNotFound, length: 0))
        XCTAssertEqual(view.string, "Miete = 1.200\nMiete * 12 = 14.400")

        let noSpace = makeView("2+2")
        noSpace.insertText("=", replacementRange: NSRange(location: NSNotFound, length: 0))
        XCTAssertEqual(noSpace.string, "2+2 = 4")
    }

    /// Der echte Tastenweg (keyDown → interpretKeyEvents → insertText), nicht nur der direkte Aufruf.
    @MainActor
    func testRealKeyDownReachesTheMathPath() throws {
        let view = makeView("3 * 3 ")
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 400, height: 200),
                              styleMask: [.titled], backing: .buffered, defer: true)
        window.contentView = view
        window.makeFirstResponder(view)
        let event = try XCTUnwrap(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
                                                   timestamp: 0, windowNumber: window.windowNumber, context: nil,
                                                   characters: "=", charactersIgnoringModifiers: "=",
                                                   isARepeat: false, keyCode: 24))
        view.keyDown(with: event)
        XCTAssertEqual(view.string, "3 * 3 = 9")
    }

    @MainActor
    func testEqualsElsewhereIsPlain() {
        let prose = makeView("a ")
        prose.insertText("=", replacementRange: NSRange(location: NSNotFound, length: 0))
        XCTAssertEqual(prose.string, "a =")

        let middle = makeView("2+2 Rest")
        middle.setSelectedRange(NSRange(location: 3, length: 0))
        middle.insertText("=", replacementRange: NSRange(location: NSNotFound, length: 0))
        XCTAssertEqual(middle.string, "2+2= Rest")
    }
}
