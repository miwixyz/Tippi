import Foundation
import os

private let rewriterLog = Logger(subsystem: "com.tippi.app", category: "snippet-rewrite")

/// „förmlicher“ / „lockerer“ in der Bausteinsuche (⌥⌘B).
enum SnippetTone: CaseIterable {
    case formal, casual

    /// The built-in prompt that does the work — the same one the popup offers,
    /// including any provider override the user set for it.
    var promptID: String {
        switch self {
        case .formal: return "makeFormal"
        case .casual: return "makeCasual"
        }
    }
}

/// Rewrites an already resolved snippet text with the built-in formal/casual
/// prompt. Never falls back to the prompt's offline `transform` — that would
/// insert „[Formal] … [local demo]“ into a real mail. Errors go to the caller,
/// which shows them and keeps the original text insertable.
@MainActor
enum SnippetRewriter {
    typealias Complete = @MainActor (_ promptID: String, _ systemPrompt: String, _ userText: String) async throws -> CompletionResult

    struct Timeout: LocalizedError {
        var errorDescription: String? { String(localized: "snippetSearch.error.timeout") }
    }

    struct PromptMissing: LocalizedError {
        var errorDescription: String? { String(localized: "snippetSearch.error.promptMissing") }
    }

    /// The provider this tone would go to, for the panel's „läuft über …“ line.
    static func providerName(for tone: SnippetTone) -> String {
        let id = PromptProviderOverride.effectiveProviderID(for: tone.promptID)
        return LLMRouter.providerDisplayName(forID: id) ?? id
    }

    static func rewrite(
        _ resolvedText: String,
        tone: SnippetTone,
        appName: String,
        deadline: TimeInterval = 30, // same ceiling as dictation cleanup and modes
        complete: @escaping Complete = { try await PromptProviderOverride.complete(promptID: $0, systemPrompt: $1, userText: $2) }
    ) async throws -> CompletionResult {
        // The `$|$` caret marker means nothing to a model and would come back
        // misplaced or mangled; the rewritten text is inserted without one.
        let text = SnippetCursorHint.split(resolvedText).text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw LLMError.emptyResult }
        guard let prompt = DemoPrompt.resolve(id: tone.promptID)
                ?? DemoPrompt.builtIn.first(where: { $0.id == tone.promptID }) else { throw PromptMissing() }
        let systemPrompt = PromptVariableResolver.resolve(
            template: prompt.systemPrompt,
            context: PromptVariableResolver.Context(selectedText: text, appName: appName))

        let result = try await withDeadline(deadline) {
            try await complete(tone.promptID, systemPrompt, text)
        }
        let output = try LLMError.nonEmpty(result.text)
        rewriterLog.notice("snippet rewrite '\(tone.promptID, privacy: .public)' via \(result.providerDisplay, privacy: .public) in \(String(format: "%.2f", result.duration), privacy: .public)s")
        return CompletionResult(text: output, providerDisplay: result.providerDisplay, duration: result.duration,
                                providerID: result.providerID, model: result.model)
    }

    private static func withDeadline(
        _ seconds: TimeInterval,
        _ operation: @escaping @MainActor () async throws -> CompletionResult
    ) async throws -> CompletionResult {
        try await withThrowingTaskGroup(of: CompletionResult.self) { group in
            group.addTask { try await operation() }
            group.addTask {
                try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                throw Timeout()
            }
            guard let first = try await group.next() else { throw LLMError.cancelled }
            group.cancelAll()
            return first
        }
    }
}
