import XCTest
@testable import Tippi

/// „förmlicher“ / „lockerer“ der Bausteinsuche, ohne echten Anbieter: Der
/// Abschluss ist ein Fake, geprüft wird, was hineingeht und was zurückkommt.
@MainActor
final class SnippetRewriterTests: XCTestCase {
    private func result(_ text: String) -> CompletionResult {
        CompletionResult(text: text, providerDisplay: "Fake", duration: 0.1, providerID: "fake", model: "m")
    }

    func testSendsTextWithoutCursorMarkerToTheTonesPrompt() async throws {
        var seen: (id: String, system: String, user: String)?
        let out = try await SnippetRewriter.rewrite("Hallo $|$Welt", tone: .formal, appName: "Mail") { id, system, user in
            seen = (id, system, user)
            return self.result("  Sehr geehrte Welt  ")
        }
        XCTAssertEqual(seen?.id, "makeFormal")
        XCTAssertEqual(seen?.user, "Hallo Welt")
        XCTAssertFalse(seen?.system.isEmpty ?? true)
        XCTAssertEqual(out.text, "Sehr geehrte Welt", "Ergebnis getrimmt")
    }

    func testCasualUsesCasualPrompt() async throws {
        var id: String?
        _ = try await SnippetRewriter.rewrite("Text", tone: .casual, appName: "Mail") { promptID, _, _ in
            id = promptID
            return self.result("text")
        }
        XCTAssertEqual(id, "makeCasual")
    }

    func testEmptyAnswerIsAnError() async {
        do {
            _ = try await SnippetRewriter.rewrite("Text", tone: .formal, appName: "Mail") { _, _, _ in self.result(" \n ") }
            XCTFail("leere Antwort darf kein Ergebnis sein")
        } catch LLMError.emptyResult {
        } catch {
            XCTFail("falscher Fehler: \(error)")
        }
    }

    func testEmptySnippetNeverReachesTheProvider() async {
        var called = false
        do {
            _ = try await SnippetRewriter.rewrite("$|$ ", tone: .formal, appName: "Mail") { _, _, _ in
                called = true
                return self.result("x")
            }
            XCTFail("leerer Baustein muss scheitern")
        } catch {}
        XCTAssertFalse(called)
    }

    func testProviderErrorIsPassedThrough() async {
        do {
            _ = try await SnippetRewriter.rewrite("Text", tone: .formal, appName: "Mail") { _, _, _ in
                throw LLMError.noProviderConfigured
            }
            XCTFail("Fehler muss durchkommen")
        } catch LLMError.noProviderConfigured {
        } catch {
            XCTFail("falscher Fehler: \(error)")
        }
    }

    func testSlowProviderHitsTheDeadline() async {
        do {
            _ = try await SnippetRewriter.rewrite("Text", tone: .formal, appName: "Mail", deadline: 0.05) { _, _, _ in
                try await Task.sleep(nanoseconds: 2_000_000_000)
                return self.result("zu spät")
            }
            XCTFail("Zeitüberschreitung erwartet")
        } catch is SnippetRewriter.Timeout {
        } catch {
            XCTFail("falscher Fehler: \(error)")
        }
    }
}
