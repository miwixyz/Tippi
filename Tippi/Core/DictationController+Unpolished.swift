import Foundation

/// Verlauf für Diktate, die ohne Glättung eingefügt wurden.
extension DictationController {

    /// Why a dictation went in without cleanup. The raw value is stored in the
    /// history's `provider` column, so keep it stable (exports and later counts
    /// rely on it).
    enum UnpolishedReason: String {
        case off, tooShort = "too-short", failed, empty, conversational
    }

    /// Every "keep the raw transcript" exit of the cleanup: records the
    /// dictation (when `reason` is set) and returns the raw text with the notice.
    /// `reason == nil` for a cancelled dictation — nothing went in, nothing to log.
    nonisolated static func keepRaw(_ raw: String, _ reason: UnpolishedReason?,
                                    notice: String? = nil) -> (text: String, notice: String?) {
        if let reason {
            recordUnpolished(raw.trimmingCharacters(in: .whitespacesAndNewlines), reason: reason)
        }
        return (raw, notice)
    }

    /// Writes a dictation that went in *unpolished* to the history (no-op when
    /// history is off), so every dictation can be compared later — not only the
    /// polished ones. Input and output are the same text: the transcript before
    /// the insertion adjustments (spacing, case, remembered corrections).
    /// Skipped for empty text and cancelled dictations (nothing went in).
    nonisolated static func recordUnpolished(_ text: String, reason: UnpolishedReason) {
        guard !text.isEmpty, !Task.isCancelled else { return }
        do {
            try HistoryStore.shared.append(
                appName: "Dictation",
                promptTitle: "Dictation unpolished",
                provider: reason.rawValue,
                model: nil,
                language: nil,
                latencyMs: 0,
                input: text,
                output: text,
                capture: DictationCapture.current
            )
        } catch {
            dictationLog.error("history append failed — \(error.localizedDescription, privacy: .private)")
        }
    }
}
